# DEV-TASK-188 — 通知系统接入（AI-PM 事件桥接 notify + Vue 前端通知增强，全链路）

- Task ID: `DEV-TASK-188`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + DOCUMENTATION`
- Status: **Phase 1 实现与测试完成并已合并（infra PR #99 `bcc22cc1e`、ai-pm PR #99 `75f6c64f9`、ai-pm-frontend `1d673b5` 快进 main）；未部署；待设计/协议评审确认与 alpha 运行态验证（B-1）**
- Authorization: **Authorized（规划/设计/协议 + 经确认后的分阶段实现；本轮仅交付 Phase 0，无实现仓库改动、无 push/PR/合并/部署）** — Owner 2027-01-02 会话「notify 开始接入。通知系统」并选定范围：全链路端到端（AI-PM 事件桥接 notify、Vue 前端通知增强、含协议/设计文档、实现与验证）
- Last Updated: `2027-01-02`
- Owner: Idevance Project Owner
- Target repositories: `Idevance/ai-pm`（outbox 桥接 + SSE）、`Idevance/ai-pm-frontend`（Vue 通知中心增强）、`Idevance/infra`（notification-service 内部投递端点 + 网关隔离）；设计/协议/证据归 `Idevance/dev-ai-om`
- Execution Links: 设计候选 [通知系统接入-设计候选-V0.1](../../设计/通知系统接入-设计候选-V0.1.md)；协议草案 [IVP-AI-PM-NOTIFICATION-001](../../../protocol/IVP-AI-PM-NOTIFICATION-001.md)；实现合并：infra PR [#99](https://github.com/Idevance/infra/pull/99)（feature `feat/dev-task-188-notification-ingress@3bae487a`，merge `bcc22cc1e`）、ai-pm PR [#99](https://github.com/Idevance/ai-pm/pull/99)（feature `feat/dev-task-188-notify-bridge@6be2fd01e` = `4b4c2907f` WP-3 + `73ea09e55` WP-4 + `6be2fd01e` rustfmt，merge `75f6c64f9`）、ai-pm-frontend `feat/dev-task-188-notify-center@1d673b5`（快进 main）；证据见 `result/DEV-TASK-188/README.md`
- Result Directory: `result/DEV-TASK-188/`（见 [README](../../../result/DEV-TASK-188/README.md)）
- Source baseline（2027-01-02 实读）：
  - `Idevance/dev-ai-om` `origin/main@73008e63`
  - `Idevance/ai-pm` `origin/master@be1395db2`
  - `Idevance/ai-pm-frontend` `origin/main@2585017`
  - `Idevance/infra` `origin/main@2f5057a6`（本地审查树 `chore/rust-builder-1.100.1-v4@e60c2012`；所审 notification-service / api-gateway / jwt-ctx 与 origin/main 仅 Dockerfile builder tag 差异）
  - `Idevance/deploy` `origin/main@751a5bfc`
  - 运行态探测：`GET http://10.1.1.20:3000/v1/notification/health` → **503**；同刻 `/v1/iam/health` 200、`/v1/pm/health` 200、`/v1/audit/health`、`/v1/file/health` 正常。

## 1. Objective

打通「AI-PM 业务事件 → LMMS notification-service（notify）→ 用户侧通知中心」全链路：AI-PM 以服务身份把已记录业务事件投递为租户内用户的站内通知；notification-service 成为通知投递/未读/已读权威；Vue 前端通知中心展示并以近实时方式刷新；协议、设计、实现与验证证据齐备。

## 2. Scope

- **Phase 0（本轮已交付）**：现状核查（三仓库 + 运行态探测）、设计候选 V0.1、新增协议草案 `IVP-AI-PM-NOTIFICATION-001` 并登记协议目录、任务契约与证据索引。
- **Phase 1（实现，待设计确认/评审后启动）**：
  1. WP-2 `notification-service`：`POST /notification/internal/notifications` 内部投递端点（service-jwt `aud=notification-service`；单事务幂等：公告 + user recipients + deliveries + `NotificationAnnouncementPublished` outbox 事件；200/201 幂等语义；网关拒绝 `/v1/notification/internal/*`）；OpenAPI 同步。
  2. WP-3 `ai-pm`：outbox 侧 `NotificationBridge`（`ServiceJwtCache` 出站，`NOTIFICATION_SERVICE_URL`，缺配置降级不阻塞）；接入 `RunCompletedHandler`（首批 `run_completed`）；收件人解析（owning team 活跃 human → `principal_identity(provider='lmms').subject`）；标题/正文模板；测试。
  3. WP-4 `ai-pm`（pm-api）：通知 SSE 信号端点（复用 `audit_stream` PG NOTIFY + broadcast + SSE；auth 放行 `?access_token=` 仅限该路径；bridge 投递成功后触发）；测试。
  4. WP-5 `ai-pm-frontend`：通知 SSE 刷新联动 + 轮询兜底；系统通知来源展示（按 OD-3）；测试。
- 运行态前置清单（不直接部署）：`notification-service` 纳入 alpha 部署并健康；RabbitMQ/WS 推送前置（仅 WS 通道需要）。

## 3. Non-goals

- 不改 `integration.notification` 语义、不迁移历史通知、不删除既有项目通知 feed。
- 不实现 `api-gateway` WebSocket 双向 Upgrade 代理（S2 另立项；V1 实时用 SSE 刷新信号）。
- 不做邮件/短信/IM 外发；v0.1 不支持公告更新/撤回系统通知；不出 role/dept 范围投递。
- 不改 React 前端 `Idevance/frontend`（DEV-决策-031 暂停）。
- 本轮不执行 push/PR/合并/部署/生产数据库操作。

## 4. Inputs and constraints

- 设计候选：[通知系统接入-设计候选-V0.1](../../设计/通知系统接入-设计候选-V0.1.md)（§2 现状核查、§4 目标架构、§8 风险与 OD）。
- 协议草案：[IVP-AI-PM-NOTIFICATION-001](../../../protocol/IVP-AI-PM-NOTIFICATION-001.md)（Draft 0.1.0）。
- 既有契约：`IVP-LMMS-NOTIFICATION-001`（公告/未读/已读/WS 现状）；`IVP-LMMS-TOKEN-001`（service-jwt）；`IVP-AI-PM-HTTP-001`（AI-PM BFF 路由清单）。
- 关键约束：网关 `ws=true` 仅单向流式，不能承载浏览器 WebSocket（`api-gateway/src/router.rs`）；notification-service 写面仅管理员用户令牌，无服务入口；alpha 运行态 503；网关 `/v1/notification/{rest}` 通配会暴露内部端点。
- 开放决策待确认：OD-1 实时通道（推荐 SSE 刷新信号 + 轮询兜底）、OD-2 事件目录（推荐首批仅 `run_completed`）、OD-3 系统通知来源展示、OD-4 收件人集合、OD-5 端点/错误码词表。

## 5. Deliverables

1. `docs/设计/通知系统接入-设计候选-V0.1.md`（DRAFT，待独立评审与 Owner 批准）。
2. `protocol/IVP-AI-PM-NOTIFICATION-001.md`（Draft 0.1.0）+ 协议目录登记。
3. 本任务契约 + `result/DEV-TASK-188/README.md` 证据索引（含运行态 503 探测记录）。
4. Phase 1（经确认/授权后）：`infra`/`ai-pm`/`ai-pm-frontend` 实现分支/提交、测试与验证证据。

## 6. Verification baseline

- Source baseline：见页首五个仓库精确 SHA；`infra` 审查树与 origin/main 差异已核对（仅 Dockerfile builder tag）。
- Behavior/contract baseline：
  - 现状：Vue 通知中心仅消费公告（`/gw/v1/notification/announcements`）；AI-PM `integration.notification` 仅落库/项目 feed，不进入 notify；notification-service 无服务投递端点；网关无 WS 隧道；alpha 通知服务 503。
  - 不变量：既有公告用户面/管理面语义不变；AI-PM 审计/通知幂等锚点不变；outbox 投递失败不丢事件；不接受用户令牌调用内部端点；跨租户拒绝。
- Test baseline（现状，2027-01-02 未运行）：实现阶段需执行各仓库现有相关测试 + 新增测试；AI-PM 既有 outbox/RunCompleted 测试位置见 `crates/pm-infrastructure/src/outbox_handlers.rs` 与 `apps/pm-api/tests/*`；Vue 通知相关测试见 `apps/web/src/stores/notifications.test.ts`（若存在）、`views/settings` 相关测试；notification-service 单元/集成测试在其 `tests/` 与 `src/*` 内。具体命令在实现启动时从各仓库 CI/package 脚本核实后登记。
- Coverage matrix：
  - 正常路径：AI-PM 事件 → 公告落库 → 未读数 +1 → Vue 展示/已读；Applicable（Phase 1）。
  - 幂等/重试：outbox 重复投递、同 `dedupe_key` 重复调用、409 冲突；Applicable。
  - 鉴权：service-jwt 成功、用户令牌 401/403、跨租户 403、缺失/错误 aud 拒绝、网关/浏览器不可达内部端点；Applicable。
  - 边界：空收件人、无 `lmms` 身份映射、超长字段、多收件人去重；Applicable。
  - 失败/降级：notification-service 不可用（503/超时）下 outbox 行为与告警；未配置 URL 时跳过；Applicable。
  - 实时：SSE 鉴权白名单、刷新触发、断线兜底轮询；Applicable。
  - 回归：现有通知中心/管理公告、AI-PM 既有 outbox 处理、网关既有路由；Applicable。
  - 部署/运行态：alpha 通知服务健康（当前 503）；Blocked（需部署授权）。
- Exit criteria：设计/协议获评审与 Owner 确认；各 WP 测试全过并有证据；端到端在可用环境验证（alpha 或隔离环境）；证据归档。
- Baseline provenance：2027-01-02 实读源码与运行态 HTTP 探测；未运行测试/数据库验证；`ai-pm` 本地工作区为他人脏树，未使用其未提交内容。

## 7. Acceptance criteria

- [ ] Phase 0：设计候选、协议草案与目录登记、任务契约、证据索引（含 503 运行态证据）已提交 dev-ai-om main。
- [ ] Phase 1：notification-service 内部投递端点可用且有鉴权/幂等/事务测试证据；网关隔离内部路径。
- [ ] Phase 1：AI-PM `run_completed` 事件经 outbox 投递为公告，重复事件只产生一条；失败/降级语义有测试证据。
- [ ] Phase 1：Vue 通知中心可展示 AI-PM 通知、未读徽标正确、已读正常，SSE 刷新与轮询兜底有测试证据。
- [ ] 协议/OpenAPI/路由清单与实现一致；残留限制（WS 直推未实现、alpha 部署前置）明确记录。
- [ ] 证据链接到精确提交/测试输出/文档；独立评审与 Owner 验收记录（如需）。

## 8. Dependencies and risks

- Dependencies：Owner 对设计/OD 的确认；`infra` notification-service 变更归属与部署协调；`ai-pm` 实现基线（`origin/master@be1395db2` 及激活时刷新）。
- Risks / blockers：
  - B-1 alpha `notification-service` 503（通知中心当前不可用），运行态端到端需部署面恢复；
  - B-2 网关无 WS 双向代理（V1 用 SSE 替代，不得宣称 WS 直推）；
  - B-3 `/v1/notification/{rest}` 通配会暴露内部端点，必须同步网关隔离；
  - R-1 公告表复用导致管理端出现系统通知（OD-3）；R-2 dev-off 缺身份映射（降级）；R-3 SSE 与公告落库竞态；R-4 RunCompletedHandler 引入出站 HTTP 的失败语义。

## 9. Authorization boundary

- Authorized actions：Phase 0 文档/协议/目录/证据登记（dev-ai-om main 小提交）；上述范围内的后续实现需在设计确认后于独立 worktree/分支进行（不触碰他人脏树）。
- Prohibited actions：部署、发布、合并、生产数据库操作；向 `ai-pm`/`frontend` 之外未列明仓库实施改动；将设计候选称“已批准”。
- Authorization source：Owner 2027-01-02 会话「notify 开始接入。通知系统」+ 范围多选（AI-PM 事件桥接 notify、Vue 前端通知增强、全链路端到端）。
- Stop conditions：需要变更已确认边界（例如修改 AI-PM 通知语义为标准）、网关 WS 立项、部署授权、跨团队 `infra` API 契约未达成一致时。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2027-01-02 | Owner | 启动通知系统接入，选定全链路范围（AI-PM 事件桥接 notify、Vue 前端通知增强、协议/设计/实现/验证） | Owner 会话指令与多选确认 |
| 2027-01-02 | 控制会话 | 现状核查（infra notification-service / api-gateway / ai-pm / ai-pm-frontend / deploy + alpha 探测 503）；交付设计候选 V0.1、协议草案 IVP-AI-PM-NOTIFICATION-001 并登记目录；登记任务契约 | 设计候选、协议草案、本文件、`result/DEV-TASK-188/README.md`、dev-ai-om main 提交（见证据索引） |
| 2027-01-02 | Owner | 确认 Phase 1 口径（全链路多选；实时=S1 SSE+轮询兜底；V1 仅 `run_completed`；系统通知按 `created_by` 区分且管理端只读；数据库优先 PostgreSQL）并授权 WP-2~WP-5 本地实现与测试（不 push/PR/合并/部署） | Owner 会话确认与「go」/「支持PG就可以」/「优先支持pgsql」 |
| 2027-01-02 | 控制会话（实现） | WP-2 infra `3bae487a`、WP-3 ai-pm `4b4c2907f`、WP-4 ai-pm `73ea09e55`、WP-5 ai-pm-frontend `1d673b5` 本地完成并提交；本地测试/静态检查见证据索引；回写本文件、设计候选 §10、协议 §15 与证据索引 | `result/DEV-TASK-188/README.md`、各仓库本地提交 |
| 2027-01-02 | Owner / 控制会话 | Owner 回「go」授权 push/PR/合并与推送 dev-ai-om main。infra PR #99 合并 `bcc22cc1e`、ai-pm PR #99 合并 `75f6c64f9`（含 routes.rs rustfmt 提交 `6be2fd01e` 修复 changed-file format gate）、ai-pm-frontend `1d673b5` 快进 main（PAT 无该仓库 PR 写权限）；dev-ai-om main 推送 `7f62a8a9` 及回写提交。CI 未通过项均为存量问题（infra iam-service 权限契约/rustfmt；ai-pm `apps/pm-api/tests/repositories.rs` 2 例） | GitHub PR #99（infra/ai-pm）、各仓库 main/master 提交、`result/DEV-TASK-188/README.md` |

## 11. Status log

- 2027-01-02: Created / In Progress。Owner 启动「通知系统接入」并选定全链路范围；控制会话完成现状核查、设计候选 V0.1（DRAFT）与协议草案登记；Phase 0 交付完成，Phase 1 实现待设计确认后启动。Actor：控制会话。
- 2027-01-02: Phase 1 实现完成（待评审/授权合并与部署）。WP-2 notification-service 内部投递端点 + 网关隔离（PG/MySQL 双库 10/10 集成测试）；WP-3 AI-PM outbox `NotificationBridge`（8/8 集成测试，含幂等/降级/失败重试/信号）；WP-4 pm-api SSE 通知刷新信号（4/4 集成测试 + pg_notify 链路）；WP-5 Vue SSE 去抖刷新 + 60s 轮询兜底 + 系统通知来源标签/管理端只读（13 files / 80 tests + typecheck/eslint/prettier/i18n 对齐）。实现口径与偏差（`created_by=system:pm`、4xx 经 outbox 有限重试后死信、保留自研 V005 双 dialect 幂等表并 PG 优先）记录于设计候选 §10 与协议 §15，仍待评审确认。Actor：控制会话。
- 2027-01-02: Phase 1 合并完成，未部署。infra PR #99 → `bcc22cc1e`；ai-pm PR #99 → `75f6c64f9`；ai-pm-frontend `1d673b5` → main 快进；dev-ai-om main 推送回写。CI 余留失败均为存量问题，与本任务改动无关。alpha 部署与实机端到端仍待 B-1 解除及另行授权。Actor：控制会话。

## 12. Completion / closure

未完成。Phase 0 与 Phase 1 实现/测试/合并已交付；设计/协议评审确认、alpha 部署与实机端到端验证、最终验收均未完成；本文件不宣告任务完成。
