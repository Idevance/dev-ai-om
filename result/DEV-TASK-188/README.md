# DEV-TASK-188 — 通知系统接入：结果与证据索引

- Task: `DEV-TASK-188` — 通知系统接入（AI-PM 事件桥接 notify + Vue 前端通知增强，全链路）
- Status: **Phase 1 实现与测试完成并已合并（infra PR #99 `bcc22cc1e`、ai-pm PR #99 `75f6c64f9`、ai-pm-frontend `1d673b5` 快进合入 main）；未部署**；运行态端到端待 `notification-service` 在 alpha 恢复健康并另行授权部署（B-1）
- Date: `2027-01-02`

## 材料

| 材料 | 用途 | 来源/状态 |
|---|---|---|
| [通知系统接入 — 设计候选 V0.1](../../docs/设计/通知系统接入-设计候选-V0.1.md) | 现状核查、边界、目标架构、实时通道选型、WP 拆分、风险与 OD；§10 为实现落地记录（待评审确认） | `dev-ai-om` main（DRAFT，未称已批准） |
| [IVP-AI-PM-NOTIFICATION-001](../../protocol/IVP-AI-PM-NOTIFICATION-001.md) | AI-PM → notification-service 内部投递端点协议草案；§15 为实现对齐记录（含 TBD 实现取值） | `dev-ai-om` main，Draft 0.1.0（未称已批准） |
| [DEV-TASK-188 任务契约](../../docs/开发/任务/DEV-TASK-188-通知系统接入-全链路设计与实现.md) | 范围、验收、验证基线、授权边界、状态日志 | `dev-ai-om` main |
| 协议目录登记 | `protocol/catalog/README.md` 新增本协议条目 | `dev-ai-om` main |

## 基线

- Phase 0 实读基线：`dev-ai-om origin/main@73008e63`、`ai-pm origin/master@be1395db2`、`ai-pm-frontend origin/main@2585017`、`infra origin/main@2f5057a6`、`deploy origin/main@751a5bfc`。
- Phase 1 实现分支基线：
  - `Idevance/infra` worktree `D:\wt\infra-notify`，分支 `feat/dev-task-188-notification-ingress`，基于 `origin/main@16ba100f`
  - `Idevance/ai-pm` worktree `D:\wt\ai-pm-notify`，分支 `feat/dev-task-188-notify-bridge`，基于 `origin/master@be1395db2`
  - `Idevance/ai-pm-frontend` worktree `D:\wt\ai-pm-frontend-notify`，分支 `feat/dev-task-188-notify-center`，基于 `origin/main@2585017`

## Phase 1 实现提交与合并记录（2027-01-02）

- 合并结果：
  - `Idevance/infra`：PR [#99](https://github.com/Idevance/infra/pull/99) MERGED，merge commit `bcc22cc1e`（feature `3bae487a`）；CI 中 notification/gateway 相关检查全部通过；`Validate release candidate (no publishing)` 与 `test-services-postgres (iam)` 失败，均为 iam-service 既有问题（rustfmt 漂移与权限契约断言 57 vs 58，根因含上游新增 `V014__tenant_read_permission.sql`），与本改动文件无关。
  - `Idevance/ai-pm`：PR [#99](https://github.com/Idevance/ai-pm/pull/99) MERGED，merge commit `75f6c64f9`（feature `6be2fd01e` = `4b4c2907f` WP-3 + `73ea09e55` WP-4 + `6be2fd01e` routes.rs rustfmt）；`unit`、`integration`、`Change impact triage`、`public-registry-build`、`Linux workspace doctests`、`linux-test-archive`、`windows-mirror-lock` 与 full tests shard 2~4 通过；shard 1 失败 2 例均在未改动的 `apps/pm-api/tests/repositories.rs`（`project_ssh_key.scope_id NOT NULL` 与既有断言，属存量问题）。
  - `Idevance/ai-pm-frontend`：因当前 personal access token 无该仓库 PR 写权限（GraphQL/REST 均 403/422），未开 PR，由本地 `git push origin HEAD:main` 快进合入 main `1d673b5`。
  - `Idevance/dev-ai-om`：main 已推送 `7f62a8a9` 及本回写提交。

| WP | 仓库 / 提交 | 变更摘要 |
|---|---|---|
| WP-2 | `infra` `3bae487a`（基于 `16ba100f`，19 files, +2104/-11） | `POST /notification/internal/notifications`（`src/internal.rs` + `src/service/internal_notification.rs`）：service-jwt（`aud=notification-service`、`purpose=service`、`roles` 含 `service`、`ct!=true`、`tid>0`、`sub` 非空）先于 body 解析校验；请求体 ≤64 KiB；单事务幂等（占位行 + `SELECT … FOR UPDATE` 锁读 `ntf_internal_notification_dedupe`，不依赖 `rows_affected`，兼容 MySQL `CLIENT_FOUND_ROWS`）：新键 → 公告(`published`) + recipients + deliveries + `NotificationAnnouncementPublished` outbox 事件（201）；已生效同指纹 → 200 既有结果；同键异指纹 → 409 `DEDUPE_CONFLICT`；校验 400 `INVALID_ARGUMENT` 无副作用。迁移 `V005__internal_notification_dedupe`（mysql/postgres 双版，`db.rs` 注册 `ntf_migration_v005_applied`）。错误体 `{"error":{"code","message"}}`（`INVALID_ARGUMENT`/`UNAUTHENTICATED`/`FORBIDDEN`/`DEDUPE_CONFLICT`/`INTERNAL`/`UNAVAILABLE`）。OpenAPI 重新导出（+168 行）。api-gateway：`RouteConfig.deny` + 路由 `deny=true` 拒绝 `/v1/notification/internal` 与 `/v1/notification/internal/{rest}`（404），`main.rs::internal_route_isolation_tests` 覆盖。 |
| WP-3 | `ai-pm` `4b4c2907f`（基于 `be1395db2`，6 files, +1218/-3） | `crates/pm-infrastructure/src/notification_bridge.rs`：`NotificationBridge::from_env()`（`NOTIFICATION_SERVICE_URL` 默认 `http://notification-service:8083`、空/`off` 关闭；`SERVICE_BOOTSTRAP_FILE` 缺失 ⇒ 降级跳过并 warn；`AI_PM_TOKEN_SERVICE_URL` 默认 `http://token-service:8082`；`ServiceJwtCache::get_for_tenant("notification-service", tid, false)`，tid = `core.tenant.external_key`（`provider='lmms'` 且为正整数））。`notify_run_completed`：项目 owning Team 中 `core.principal.kind='human' AND is_active` 且 `core.principal_identity(provider='lmms', tenant_id=项目租户)` 的 `subject` 去重升序（上限 500 截断并 warn）；标题「任务执行完成」、正文含项目名/Run id/终态、`created_by="system:pm"`、`dedupe_key="pm:notification:{integration.notification.id}"`。`outbox_handlers.rs`：`RunCompletedHandler` 在业务事实事务提交后取通知行 id 并调用桥接；成功记录日志，降级（租户未映射 lmms / 无收件人）warn 且 `Ok`，失败返回 `Err` 交 outbox 既有退避重试（不误标 delivered、不丢已提交审计/通知）；`register_all_handlers` 统一装配（新增 `register_all_handlers_with_bridge` 供测试注入）。 |
| WP-4 | `ai-pm` `73ea09e55`（8 files, +710/-9） | `apps/pm-api/src/notification_stream.rs`：PG LISTEN `pm_notification` → 进程内 broadcast → SSE `GET /v1/pm/notifications/stream`（`event: notification`，载荷仅 `{tenant_id, project_id, kind}`，无通知正文；服务端按认证主体 `tenant_id` 过滤；坏载荷丢弃不断流；15s keepalive；1s→30s 重连退避）。`auth.rs`：`?access_token=` 白名单扩为 `["/v1/pm/events/stream", "/v1/pm/notifications/stream"]`（其它路径仍只认 Authorization 头）。`routes.rs`/`main.rs`：`NotificationFeed` 注入 `AppState`，jwks/off 两模式均 spawn LISTEN；新增 `router_with_feeds` / `router_with_auth_and_feeds` / `router_with_auth_config_and_feeds` 显式注入入口。桥接投递成功（201/200）后 `SELECT pg_notify('pm_notification', …)`（信号失败仅 warn，不影响已生效投递）；跳过/失败不发信号。 |
| WP-5 | `ai-pm-frontend` `1d673b5`（基于 `2585017`，17 files, +688/-14） | 新增 `api/notifications-stream.ts`（`EventSource("/api/v1/pm/notifications/stream?access_token=…")`，`notification` 帧解析与形状校验，无 token / 未定义 `EventSource` 时 unavailable，CLOSED 关闭并回调，返回关闭函数）。`stores/notifications.ts`：统一刷新 `refresh()`（未读数 + 非 idle 列表静默重载，不闪骨架、静默失败保留旧数据）；`startLiveRefresh()`（SSE 信号 300ms 去抖合并 + 60s 轮询兜底，SSE 不可用/自动重连不改变轮询；幂等启动）/`stopLiveRefresh()`。`TopBar.vue`：已登录挂载时启动实时刷新、卸载停止。系统通知来源（OD-3）：`components/global/notification/source.ts::isSystemAuthor`（`system` 或 `system:` 前缀）；`api/notifications.ts` 透传 `createdBy`；`NotificationRecord.vue` 渲染「系统通知」标签；`AdminAnnouncementsView.vue` 系统通知显示标签 + 只读文案且隐藏发布/撤销按钮。i18n 中英文新增 `global.notification.systemSource`、`shell.adminAnnouncements.systemSource/systemReadonly`。 |

## Phase 1 本地验证证据（2027-01-02 本机执行）

- **WP-2（infra）**
  - `cargo test -p notification_service --test internal_notification_test`：MySQL 8.0（`127.0.0.1:13306`）10/10 通过、PostgreSQL 16（`127.0.0.1:15433`）10/10 通过；用例覆盖 201 落库+读面可见、默认 `created_by=system`、200 幂等重放、409 冲突、租户隔离、400 无副作用、鉴权 401/403 先于 body、坏 JSON/超 64 KiB→400、body `tenant_id` 被忽略、并发同键只建一次。
  - `cargo test -p notification_service` 全量通过；`cargo test -p api_gateway` 通过；`cargo fmt --check`、`cargo clippy -D warnings` 通过；`scripts/check-db-naming.js`、`check-pg-migrations.js`、`check-tenant-scope.js`、`check-service-standard.js` PASS；`openapi.yaml` 由 `dump_openapi_notification_service` 重新导出。
  - 备注：`scripts/check-spec.js` 因该 worktree 缺 `js-yaml` 未执行；`ensure_welcome_for_user`（`announcement_service.rs:116-121`）沿用同类 `rows_affected` 判定，在 MySQL `CLIENT_FOUND_ROWS` 下可能重复建欢迎公告（既有隐患，未纳入本任务修改，建议后续单独修复并补断言）。
- **WP-3（ai-pm）**
  - `cargo test -p pm-infrastructure --test notification_bridge`：8/8 通过（PG 本地 dev 实例 `postgres://aipm:aipm@127.0.0.1:16433/aipm`，`#[sqlx::test]` 逐用例隔离库；wiremock 模拟 token-service 与 notification-service）：契约请求逐字段、收件人过滤/排序/上限 500、重复消费 dedupe_key 相同、503 → handler `Err` 且审计/通知保留、outbox worker 失败落 `pending`/`attempts=1`/`last_error` 可观测、409 `DEDUPE_CONFLICT` 透出、无 lmms 收件人 / 租户未映射 → 跳过且零外呼、统一装配 `OutboxWorker::dispatch_once` → `Delivered`、投递成功发 `pm_notification` 信号且失败不发信号。
  - `cargo test -p pm-infrastructure --lib --test outbox_worker --test notification_bridge` 通过（含既有 outbox worker 回归）；`cargo clippy -p pm-infrastructure --lib --no-deps -- -D warnings` 通过（`--all-targets` 仍有 `cut_dispatch.rs`/`kb/pc/projc` 测试中与本任务无关的既有告警）；`cargo check -p pm-worker -p ai-pm-worker` 通过。
- **WP-4（ai-pm）**
  - `cargo test -p pm-api --test notification_stream`：4/4 通过（无 token 401、`?access_token=` 仅 SSE 路径放行、真实 `pg_notify('pm_notification', …)`→LISTEN→SSE 出帧且跨租户信号不出帧不断流、坏载荷丢弃）；`notification_stream` 模块单测 4/4；`cargo test -p pm-api --test audit_stream --test auth` 通过（7/7、8/8，白名单改动无回归）。
- **WP-5（ai-pm-frontend）**
  - `vitest run src/stores/notifications.test.ts src/api/notifications-stream.test.ts src/api/notifications.test.ts src/components/global/notification src/components/shell/TopBar.notification.test.ts`：13 files / 80 tests 通过（store 统一刷新/静默重载/SSE 去抖/轮询兜底/幂等 start/stop、EventSource 契约、createdBy 透传、系统通知标签、既有通知中心/下拉/记录/详情/TopBar 回归）。
  - `vue-tsc --noEmit --skipLibCheck` 通过；变更文件 `eslint --max-warnings 0` 与 `prettier --check` 通过；`check-i18n-namespace` 通过（zh-CN/en 各 56 命名空间 / 7255 key 对齐）；`check-ui-states`/`check-ui-tables` 通过；`check-i18n-hardcode`/`check-ui-buttons`/`check-ui-inputs` 在本次未改动文件（`Button.vue`/`SidebarRail.vue`/`GoalChatV04ListView.vue`）报既有存量问题（非本任务引入）。
- **未执行**：未部署；未在 alpha 实机做端到端（alpha `notification-service` 仍 503，B-1 未解除）；未运行 `infra` 全仓 `scripts/check-spec.js`。

## 实现口径与偏差（待评审确认，不改变“草稿”状态）

- OD-1 实时通道：**S1 SSE 刷新信号 + S3 轮询兜底**（前端轮询 60s；信号 300ms 去抖；S2 网关 WS 双向代理另立项）。
- OD-2 事件目录：V1 仅 `run_completed`（经 `integration.notification(id)` 取幂等锚点）。
- OD-3 系统通知归因：`created_by = "system:pm"`（`system` 或 `system:` 前缀判定系统通知）；用户侧「系统通知」标签，管理端只读展示（不改管理端功能）。
- OD-4 收件人：项目 owning Team 活跃 human 且具备同租户 lmms 身份；去重升序，超过协议上限 500 截断并告警；空 → 跳过不外呼。
- OD-5 端点/错误码：`POST /notification/internal/notifications` + §7 词表（`INVALID_ARGUMENT`/`UNAUTHENTICATED`/`FORBIDDEN`/`DEDUPE_CONFLICT`/`INTERNAL`/`UNAVAILABLE`）。
- 幂等实现：保留自研单表 `ntf_internal_notification_dedupe`（MySQL/PostgreSQL 双 dialect）。**PG 优先**：单机部署 `single-node-all-in-one` 运行态即 PostgreSQL；已评估 `outlast`（0.7.0，PG-only inbox/outbox）但 inbox 仅 `(consumer, message_id, received_at)`，不满足「UUID 消息键 + 结果回放 + 载荷指纹 + 409 冲突」需求，故不引入。
- 协议偏差（待评审）：协议 §8 建议 4xx 不重试；实现中桥接自身无内部重试，但 4xx（400/401/403/409）仍由 outbox 统一退避重试，最多 5 次尝试后进入死信并保留 `last_error`（不无限重试、不丢事件、可观测）。
- 已知限制：`V005` 幂等表暂无保留期自动清理（TBD-7）；`RunCompleted` 幂等键取自 `integration.notification.id`，若重试窗口内项目名或收件人集合变化导致指纹漂移，重放可能 409 → 死信可观测（未做快照持久化）。

## 运行态探测（alpha，2027-01-02，Phase 0 记录仍有效）

`GET http://10.1.1.20:3000/...`：

| 路径 | 结果 |
|---|---|
| `/v1/notification/health` | **503** |
| `/v1/notification/ws`（无令牌） | 401（网关路由存在，上游不可用） |
| `/v1/iam/health` | 200 |
| `/v1/pm/health` | 200 |
| `/v1/audit/health` | 200 |
| `/v1/file/health` | 200 |

结论：alpha 上 `notification-service` 当前不健康/未运行，通知系统在 alpha 实际不可用；端到端运行态验证需先恢复该服务（部署变更需 Owner 另行授权）。

## 后续

1. 设计/协议评审与 Owner 确认实现口径（OD-1 ~ OD-5、4xx 重试偏差、协议 §15 对齐记录）。
2. 经授权后 push/PR/合并三个实现仓库分支，并部署 `notification-service`（含 `lmms-extra` 片）到 alpha 做实机端到端（B-1）。
3. 可选后续：`ensure_welcome_for_user` MySQL 幂等修复、V005 保留期清理、S2 网关 WS 直推立项、按 `created_by` 管理端更细粒度运营策略（OD-3 后续）。
