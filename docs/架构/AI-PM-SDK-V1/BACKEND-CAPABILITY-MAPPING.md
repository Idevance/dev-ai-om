# AI-PM SDK V1 — 后端能力映射

- 文档状态：**Accepted（Owner 2026-12-27 接受目标架构与 5 包边界；Phase 1+ 实施另行授权）**
- 日期：2026-12-27
- 方法：只读静态源码检查（未运行服务、未做完整安全审计）；状态标签仅描述在固定提交中观察到的代码/迁移/配置事实。
- 基线：
  - `Idevance/ai-pm` `origin/master` @ `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
  - `Idevance/infra` `main` @ `2f5057a6304d24be6f190429f03da6c644a07299`
  - `Idevance/ai-pm-frontend` `main` @ `70f01f4ecc8886e5177a449f2e7b295be2f65f21`
- 状态标签：`IMPLEMENTED` / `PARTIALLY_IMPLEMENTED` / `DESIGNED` / `PROPOSED` / `UNKNOWN` / `DEPRECATED`

> 重要限制：本文件证明"当前后端存在哪些路由与源码行为"，**不证明运行时可用、不证明所有字段/错误码已冻结、不证明已有正式公共 API 契约**。`ai-pm` 当前基线没有机器可读 OpenAPI/契约真源，`IVP-AI-PM-HTTP-001` 仍标注"待提取到路由级别"。

## 1. 结论摘要

1. **能力覆盖广但不是"SDK-ready"**：`pm-api` 路由大底稿含 363 条（Goal Chat 30 条），核心域（Project/Product/Team、Goal Chat、项目 Conversation/Context/Actions、Requirements/Designs/Tasks/Work Packages/Runs/Reviews/Approvals）都有 Rust 实现；但缺公开、稳定、可生成的 provider 契约。
2. **Goal Chat 是独立领域且在演进**：当前 `ai-pm` master 使用 `goal_chat.main_conversation` + subject 模型；V0.4 领域语义已由 Owner 于 2026-12-27 接受（accepted candidate blob `c7a42492…`，位于 `docs/dev-task-173-minor-remediation` 分支、尚未合入 main），Vue 3 UI 规范 V2.1 已 Owner-accepted 并合并入 main，DEV-TASK-174 Backend baseline 已接受且 DEV-TASK-176 已激活；Owner 已接受**修订轮 6 的 HTTP 契约 accepted baseline blob `ba3af590…`**（替换 `fae469d8…`；候选文档自身仍标 DRAFT），中央 `IVP-AI-PM-HTTP-001` 增量仍为 PROPOSAL/DRAFT、DEV-TASK-174 完整设计包未 COMPLETED、DEV-TASK-177 仍 Proposed/Not Authorized。Goal Chat SDK 应在中央 IVP 增量登记且 DEV-TASK-176 后端实现可验证前保持实验性，不冻结稳定 DTO。
3. **产品约束"使用记录触发冻结"未实现**：已实现"非 active 拒绝多数写入"；未实现"未产生 KB/PC/ProjC 或 Work Package/Task 使用记录才允许继续写入"的联动判定。
4. **目标示例中的 Conversation 关系不存在**：Goal Chat 不复用旧项目 `Conversation`，`GoalChatView` 也不暴露 `conversationId`。
5. **Human Gate 有真实后端强制点**：至少审批决定（`pm_writes::decide_handler`）、交互回复（`interaction.rs`）、Goal Chat 全部入口都存在 DB 核验的 human 校验；但不同路由的校验方式/错误码不统一，需要契约化。
6. **Infra 现有 SDK 可复用但版本/命名分裂，且 Owner 已决定迁移**：`infra/sdk` 为 `@idevance/*@1.9.0` 四包（iam/audit/notification/file）；前端依赖无 scope `*-services@1.10.1`；`config/prue` 无源；不存在独立 Org/Membership/Storage 服务。**Owner 2026-12-27 决定**：`@idevance/contracts@1.9.0` 废弃；Infra npm 包从 `Idevance/infra` 迁移到 `Idevance/ai-pm-frontend`，整合进 `infra-contracts` / `infra-sdk`（`@idevance/http` 合并为内部包），infra 仓库保留服务与契约真源。
7. **错误信封分裂**：`pm-api` 路由返回 `{"message": ...}`；infra 统一 `{code:"OK", message, data, request_id}`。SDK 必须兼容两种，不宜在未统一前强推单一 code 字段。

## 2. 能力总表（SDK 域 × 后端现实）

| SDK 能力域 | 后端真实实现（证据） | 成熟度 | SDK V1 决策 | 缺口 / 后端配合 |
|---|---|---|---|---|
| 身份 / 认证（login、refresh、用户、角色、权限、组织单元、token） | `infra` IAM：`services/iam-service/openapi.yaml`、`/iam/auth/*`、`/iam/users`、`/iam/users/me`、`/iam/users/simple`、`/iam/roles`、`/iam/permissions`、`/iam/org-units`、`/iam/tenants`、`/iam/internal/membership-bootstrap`；`sdk/iam-services` 1.9.0 | `IMPLEMENTED`（服务与 SDK 均有；Go/Rust 服务源码在 infra）；前端经 api-gateway `/gw/v1/iam/*` | 归 `infra-sdk.iam`，不放入 `ai-pm-sdk`；认证会话由宿主 `AuthProvider` 提供 | 统一包名/版本（见 §5）；`membership-bootstrap` 是内部投影，不对外；org-units ≠ Team/Product/Project membership |
| 审计（登录/操作日志、导出、保留） | `infra` `services/audit-service` + `sdk/audit-services` 1.9.0；前端 `audit-services@1.10.1` | `IMPLEMENTED` | 归 `infra-sdk.audit` | 与 `ai-pm` 的 `audit_stream`/`/audit-logs`（业务审计读面）边界需文档化，不混为同一 API |
| 通知（公告、未读数） | `infra` `services/notification-service` + `sdk/notification-services` 1.9.0；前端 `notification-services@1.10.1` | `IMPLEMENTED`（不含 WS） | 归 `infra-sdk.notifications` | AI-PM 的 `/v1/pm/notifications*` 若存在属于 AI-PM 域，需单独契约确认（基线未将其列入 V1） |
| 文件 / 存储 | `infra` `services/file-service` + `sdk/file-services` 1.9.0：仅 Node 22+、multipart/list/info/download/presign、只接受 `aud=file-service` service-jwt；网关不暴露 `/v1/file/*` | `IMPLEMENTED`（服务端内部 SDK） | 归 `infra-sdk/file` 子路径，仅服务端；**浏览器不直连** | 文件访问策略 TB-009（ai-pm 统一 `idevance_file_sdk`）；浏览器上传/下载需业务后端签发授权或短 TTL presigned URL，SDK 不绕过 |
| 配置 / PRUE | 前端依赖 `config-services@1.10.1`、`prue-services@1.10.1`；在 `infra/sdk` 未找到对应源码；infra 契约错误码含 `CFG_` 前缀，存在 `@idevance/config-services` 生成客户端证据于 `packages/contracts/src/sdk/config` | `UNKNOWN`（源/所有权不明） | Owner 决策（2026-12-27）：`config/prue` 先保持现状并查明归属，不纳入 V1 `infra-sdk` | 需确认 `config-services`/`prue-services` 的仓库归属、OpenAPI 与版本 |
| Team / Product / Project 管理 | `ai-pm` `pm-api`：`products.rs`、`project_info.rs`、`project_members.rs`、`team_members.rs`、`team_llm_*`、`pm_work_packages.rs`；路由如 `/v1/pm/teams...`、`/v1/pm/projects...`、`/v1/pm/products...` | `IMPLEMENTED`（路由级源码存在；无提交契约） | `ai-pm-sdk` V1 读能力（projects/products/teams 列表/详情/成员/关联项目等），写能力按 Phase 3 逐项纳入 | 缺 OpenAPI/JSON Schema 契约源；分页/错误信封按路由不完全一致 |
| Goal Chat 聚合与生命周期 | `pm-api/src/pm_goal_chat.rs` 30 条路由；`pm-application/src/goal_chat/{mod,lifecycle,workspace,execution,member,orchestration,activation,cognition,discovery,domain_object,fingerprint,ops,refresh}.rs`；迁移 `0076`–`0083` | `PARTIALLY_IMPLEMENTED` / 演进中：当前主线实现 GoalChat + MainConversation + Subject + Goals/Outputs/Handoff + 成员协作；V0.4 领域语义已 Owner-accepted candidate，但目标模型未合入 `ai-pm` master | `ai-pm-sdk` 提供 `goalChats` **实验性**子路径（中央协议增量登记且后端实现可验证前不冻结稳定契约） | `DEV-TASK-174` Backend baseline accepted、DEV-TASK-176 已激活；HTTP 契约修订轮 6 accepted baseline blob `ba3af590…`（文档仍标 DRAFT）；中央 IVP 增量仍 PROPOSAL/DRAFT；`DEV-TASK-174` 未 COMPLETED；`DEV-TASK-177` 仍 Proposed/Not Authorized |
| Goal Chat 只读/使用记录约束 | 多个写入口 `status != "active"` → 409 `goal_chat_not_active`；`complete/cancel` 仅 active→terminal；`create_handoff` 要求 completed；`mark_handoff_submitted` 仅改 handoff state；`retain_output` 仅拒 `cancelled`；未发现 Goal Chat 与 KB/PC/ProjC/WP/Task 使用记录联动 | `PARTIALLY_IMPLEMENTED`（仅"关闭只读"部分；"使用记录触发冻结"缺失） | SDK 只暴露服务端状态与错误，不实现本地冻结 | 需产品/后端任务补齐：使用记录判定来源、原子冻结语义、哪些入口受限、错误码契约 |
| Goal Chat 对话存储 vs 项目 Conversation | `0076_goal_chat.sql` 注释："Goal-chat 是 AI-PM 内部独立领域模块，独立建模；不采用旧 `ai.conversation` 业务实现"；每 Goal Chat 恰一个 `goal_chat.main_conversation` + Root Subject；`GoalChatView` 字段无 `conversation_id`；项目会话独立路由 `/v1/pm/projects/{project_id}/conversations*`（`ai_conversations.rs`） | `IMPLEMENTED`（两套对象并存） | SDK 分设 `goalChats` 与 `projectConversations`；不提供 `goalChats.conversationId` | 若产品希望统一调用体验，需 provider 契约明确是否暴露 Goal Chat 会话读模型（V0.4）；SDK 不自造 |
| Goal Chat 消息 / Subject / Goal / Workspace / Output / Handoff | `POST/GET /v1/pm/goal-chats`；`/{id}`；`subjects`；`goals`；`messages`；`workspace`；`outputs`（create/get/put/retain）；`discover`；`handoffs`（create/list/mark-submitted）；`executions/{eid}` 等（30 条，见 §3） | `IMPLEMENTED`（当前模型） | 实验性资源方法（见 `SDK-API-DESIGN.md` §3.3） | DTO 字段须等 provider 契约；V0.4 可能调整路径与 DTO |
| Domain Objects / Cognition（Goal Chat 内） | `/v1/pm/goal-chats/domain-objects`、`/domain-objects/{authority}/{type}/{id}`、`/activate`、`/deactivate`、`/activations`、`/cognition`、`/cognition/refresh` 等；`goal_chat/{domain_object,activation,cognition,discovery,refresh}.rs` | `PARTIALLY_IMPLEMENTED`（实验性，前端 Domain Context Tab 目前标注"未接通，不伪造数据"） | 不纳入 V1 稳定 API；如需仅 `/experimental` | V0.4 Context Manifest / Context Reference 将重构该面；需独立评审 |
| 项目 Conversation、消息、Handoff | `ai_conversations.rs`：`/v1/pm/projects/{project_id}/conversations` GET/POST；`/conversations/{cid}/messages` GET/POST（POST body 不收 role，role 恒 `user`）；`/conversations/{cid}/handoff/undo` POST；`/conversations/{cid}/messages/{mid}/interaction` POST | `IMPLEMENTED` | `projectConversations` V1 读+消息写（按契约确认后） | 与 Goal Chat 关系需产品明确；`principal_id`/`project_id` 归属模型要进契约 |
| Context Items / Context Candidates | `ai_context_items.rs`：`/conversations/{cid}/context-items` GET/POST；`/context-items/{iid}` DELETE；`/context-items/{iid}/lifecycle` PATCH；`/projects/{pid}/context-candidates` GET；`ai_context_items.rs:755` 等调用 `require_human(pool, actor)` | `IMPLEMENTED` | `contextItems` / `contextCandidates` 读+受控写（Phase 3 契约确认后） | 这些 Context Item 附着项目 Conversation，不是 Goal Chat Context；跨域无关联端点 |
| Interactions / Actions / History | `pm_interactions.rs`：`/conversations/{cid}/interactions` GET；`/v1/pm/interactions/{iid}/responses` POST；`interaction.rs::submit_interaction_response` 校验 `idempotency_key` 非空、 responder `kind='human'`、归属项目、状态机等 | `IMPLEMENTED` | `interactions.list/respond`（human-only 语义如实暴露） | 客户端不能替代 human 校验；幂等键必填 |
| Approvals / Reviews / Human Gate（决策） | `pm_writes.rs::decide_handler`（`/v1/pm/approvals/{id}/decide`）：404 → 项目可见性 404 → `require_human_decision_context` 403 → pending 409 → decision/reason；`pm_reviews` decision；design approvals `design-approvals/{id}/decide`；`require_human` / `require_human_conn` 判定 `core.principal.kind='human'`，多处调用（issue_risk、requirement_*、external_commit、ai_context_items、task/submit/transition/veto 等） | `IMPLEMENTED`（抽查源码；未逐一运行时验证） | `actions`/`approvals` 只暴露操作入口与错误；不做自动审批 | 各决策路由校验与错误码不统一；需在 provider 契约里统一错误模型；SDK 并非安全边界 |
| Requirements / Designs / ADRs / Tasks / Work Packages / Execution Runs / Reviews | 大量真实路由（requirements、designs、adrs、tasks、work-packages、runs、review-approvals、human-attention 等，含 revisions/submit/confirm/reject、execution authorization 等） | `IMPLEMENTED`（路由级；成熟度未逐条深审） | **不纳入 V1 SDK 首批稳定域**；留待后续按需扩展 | 领域面极广，应避免一次性把 363 条路由都 SDK 化；需按使用场景分批契约化 |
| MCP / AI Agent 接入 | `crates/pm-mcp`；内嵌 `/mcp`；`protocol/IVP-AI-PM-MCP-001` 草案 V0.2（27 工具，含 `PM_MCP_READ`/`PM_MCP_DOCUMENT_WRITE` 权限）；`pm-mcp` 未发现 Goal Chat 工具 | `PARTIALLY_IMPLEMENTED` / 设计草案 | SDK 面向 TS 消费者；AI Agent 经 SDK 可用的能力受 principal 限制 | 产品定位提到"AI Agent 通过 SDK 使用 AI-PM"，但 Goal Chat/人工决策接口当前仅允许 human；需 Owner 明确 agent 使用边界（或经 MCP/专门服务身份） |
| 事件/Webhook/流式 | 基线 `pm-api` 未发现通用公开事件订阅/SSE 流式接口（Goal Chat V0.4 UI 也明确"不引入未定义的 SSE/流式端点"）；infra 有 outbox/事件契约（`contracts/events.yaml`） | `UNKNOWN` / 部分 `DESIGNED` | V1 SDK 仅 HTTP 请求-响应；不虚构事件/流式 API | 若需要实时状态，先由后端定义契约 |

## 3. Goal Chat 路由与实现取证（`ai-pm` @ `05cbe10f`）

路由注册位于 `apps/pm-api/src/pm_goal_chat.rs`（`.route(...)` 共 30 条），应用实现位于 `crates/pm-application/src/goal_chat/`：

- 聚合与生命周期：`GET/POST /v1/pm/goal-chats`、`GET /v1/pm/goal-chats/{id}`、`POST .../{id}/complete`、`POST .../{id}/cancel`、`PATCH .../{id}/collaboration-mode`。
- Subject：`GET/POST .../{id}/subjects`、`POST .../{id}/subjects/{sid}/select`、`GET .../{id}/subjects/{sid}/messages`、`GET .../{id}/subjects/{sid}/workspace`。
- Goal：`GET/POST .../{id}/goals`、`PUT .../{id}/goals/{goal_id}`、`POST .../{id}/goals/{goal_id}/confirm`。
- 消息/执行：`POST .../{id}/messages`；`GET .../{id}/executions/{eid}`；`GET .../{id}/assignments`；`POST .../{id}/cancel`（执行取消）。
- Output：`POST .../{id}/outputs`、`GET .../{id}/outputs/{oid}`、`PUT .../{id}/outputs/{oid}`、`POST .../{id}/outputs/{oid}/retain`、`GET /v1/pm/goal-chat-outputs/discover`。
- Domain Objects / Cognition：`GET .../domain-objects`、`GET .../domain-objects/{authority}/{type}/{id}`、`POST .../domain-objects/activate|deactivate`、`GET .../activations`、`GET .../cognition`、`POST/GET .../cognition/refresh`、`GET .../cognition/refresh/{rid}`。
- Handoff：`POST/GET .../{id}/handoffs`、`POST .../{id}/handoffs/{hid}/mark-submitted`。

### 3.1 Goal Chat 创建与授权

- `CreateGoalChatRequest { owner_scope: OwnerScope, collaboration_mode?: Option<String> }`；**没有** `title`/`subject` 字段。
- `OwnerScope` 为 Project/Product 二选一（Rust enum；DB `goal_chat.goal_chat` 表 `owner_project_id` / `owner_product_id` 双列 + CHECK `(owner_project_id IS NOT NULL) <> (owner_product_id IS NOT NULL)`；唯一约束分别绑定 tenant+id+owner）。
- 入口授权（`goal_chat/mod.rs`）：
  - `is_active_human`：按 DB 查 `core.principal WHERE id = ? AND kind = 'human' AND is_active`，不信任 token 声明（与 `require_human_decision_context` 同口径）。
  - `ensure_scope_access`：Project-scoped 走既有 owning-Team/项目可见性判定；Product-scoped 仅允许交互人类通道 + active human + Product Member(owner|member)（代码注释及实现）。
  - 结论：Goal Chat HTTP 面当前不是给非人类服务/Agent 用的；SDK 对 agent 支持必须以后端契约为准。

### 3.2 只读与写入限制（产品约束对照）

| 产品约束 | 证据（源码行为） | 结论 |
|---|---|---|
| 已关闭 Goal Chat 为 read-only | `goal_chat/{lifecycle,mod,execution}.rs` 多处：`record.status != "active"` → `GoalChatError::Conflict("goal_chat_not_active")`；`lifecycle.rs` 的 `complete`/`cancel` 仅允许 active→终态 | `PARTIALLY_IMPLEMENTED`：多数变更入口被 active 守卫；`retain_output` 仅拒绝 `cancelled`（允许 `completed` 后保留输出）；`create_handoff` 要求 `completed`；不存在统一"已关闭"字段/中间状态（状态仅 `active/completed/cancelled`） |
| 尚未产生 KB、PC、ProjC 或开发管理使用记录（如 Work Package、Task）才可继续写入 | `mark_handoff_submitted` 仅 `UPDATE goal_chat.handoff SET state='submitted'`；`goal_chat` 模块外没有发现 Goal Chat 被 Work Package/Task/KB/PC/ProjC 引用或触发冻结的代码；`lifecycle.rs` 注释明确 Candidate Intake receiver 尚不存在；`IVP-AI-PM-CANDIDATE-INTAKE-001` 仍为 Draft/未启用 | **未实现 / 未接线**（产品或后端目标约束，不能宣称已实现）。需明确：由谁写入"使用记录"、判定发生在哪层、触发器/事务边界、拒绝错误码、已冻结后能否 retain/查看 |

### 3.3 目标示例 vs 实际 Conversation 模型

- 数据库迁移 `0076_goal_chat.sql` 文件头注释：Goal Chat 独立建模，**不采用旧 `ai.conversation` 业务实现，不迁移旧 Conversation 状态机**；一个 Goal-chat 聚合 = 恰好一个 `goal_chat.main_conversation` + 恰好一个 Root Subject；`message`/`execution` 通过 `(tenant_id, goal_chat_id, conversation_id)` 外键约束到该 MainConversation。
- `GoalChatView` 只暴露 `id, owner_scope, status, current_subject_id, collaboration_mode, revision, created_at, updated_at`；**无 conversation_id**；`MessagesPage` 游标是 MainConversation 内 `sequence`。
- 项目 Conversation（`ai_conversations.rs` + 前端 `src/api/conversations.ts`）：`/v1/pm/projects/{project_id}/conversations*`，每条会话 `project_id` 必填、归属创建 principal、含 `tenant_id/principal_id/context_anchor/discovery_session_id`；消息 POST role 恒 `user`；有独立 handoff undo 与 message interaction 路由。
- 前端 `src/api/goalchat.ts` 与 `src/api/conversations.ts` 是两套客户端；`GoalChatWorkbenchView.vue` 不调用 `conversations.get`；`ContextPanel.vue` 的 Context/Sources/Results/Actions/Graph 读的是 assistant/项目会话上下文（`assistantContext`、`contextItems`、`interactions` 等），不是 Goal Chat 专属上下文。
- **给产品的结论**：产品约束"Goal Chat 与 Conversation 不应被简单视为同一个业务对象"与当前独立建模一致；但"Conversation 用于对话存储；是否复用 Conversation"在当前主线答案是**不复用旧项目 Conversation**，Goal Chat 有自己的会话存储。若希望外部 SDK 只看到统一 Conversation 接口，需要后端在 V0.4 公共契约中显式提供，而不是由前端/SDK 映射。

### 3.4 Context / Sources / Results 关系（当前证据）

| 概念 | Goal Chat 域 | 项目 Conversation 域 |
|---|---|---|
| Context | `subjects` 分区；`workspace` 读面；V0.4 设计提出显式 Context Reference 与 Context Manifest（`0083` 已出现 `goal_chat.context_manifest` 表，功能仍在演进） | `context-items`（attach/detach/lifecycle/read_only，含版本引用与双轴状态）；`context-candidates`（服务端聚合候选）；`assistantContext`（web shell store 的线程作用域） |
| Sources | `Output.sources: string[]` 与 `source_subject_id`/`source_message_ids` 等 lineage 字段（`CreateOutputRequest` 要求 `source_subject_id`、可选 `source_message_ids`） | Context Item 的版本引用/来源对象；Discovery/Context Builder 相关设计（HCI-01 映射文档） |
| Results | `Outputs`（`maturity: draft\|confirmed`、`retained_at`、`retain`、discover）；`Goals`；`Handoffs` | Conversation messages 的 interaction 结果（`interactions` 读取，`responses` 提交）；`/v1/pm/interactions/{iid}/responses` |

结论：两域没有统一的 Context API 或交叉引用 API；V1 SDK 不设计跨域全局 Context 容器。V0.4 是否把 Goal Chat Context Manifest 建模为公开可读资源，需等待其 HTTP 契约接受。

### 3.5 Human Gate 与审批（当前证据）

- 单点判定：`crates/pm-application/src/requirement.rs::require_human` / `require_human_conn` 查询 `core.principal.kind`：`human` 通过；其他 kind 返回 `PmWriteError::Forbidden("confirmation and lifecycle commands require a human principal")`；principal 不存在返回 NotFound。调用点分布（按文件出现次数）：`issue_risk.rs`(8)、`requirement_traceability.rs`(6)、`requirement_acceptance.rs`(4)、`requirement.rs`(4)、`external_commit.rs`(2)、`ai_context_items.rs`(1)、`submit.rs`/`support.rs`/`task_products.rs`/`task.rs`/`transition.rs`/`veto.rs` 各 1（仅静态计数）。
- 审批决定：`pm_writes::decide_handler`（`/v1/pm/approvals/{id}/decide`）显式调用 `require_human_decision_context(&state.pool, &principal)`，注释说明与 `pm_reviews::decision_handler`、监督 `decide_handler` 同序；在状态检查与任何写入/审计前执行。
- 交互回复：`interaction.rs::submit_interaction_response` 要求 `idempotency_key` 非空；在 DB 查询 responder `kind='human'`，否则 Forbidden；此外 REST handler 层还有 `auth_mode` 的 API-key 门。
- 设计/评审审批：`design-approvals/{id}/decide`、`review-approvals/{id}/decision` 等路由存在；未逐条确认是否全部复用 `require_human_decision_context`，Phase 3 契约测试需逐项断言。
- 策略层：`ai_team_policies` 存在 `require_human_approval` 约束（只能收紧；为 true 时 auto_accept 强制 false）—— 属于后端策略配置，SDK 不解析或传播该策略为安全判断。
- **结论**：`AI 不能批准自己的 Proposal` 与 `Human Gate 必须由后端强制执行` 的方向有实现证据支撑（尤其审批决定与交互回复）；但覆盖面与错误码尚未统一。SDK 只做操作入口与状态/错误表达，不是安全边界。

## 4. Infra 能力映射（`infra` @ `2f5057a6`）

| 产品要求范围 | 实际服务/API | 成熟度 | 说明 / 缺口 |
|---|---|---|---|
| Identity | `iam-service`：`/iam/auth/login|refresh|logout|setup-status|register|change-password|sessions`，`/iam/users*`、`/iam/users/me`、`/iam/users/simple`；`sdk/iam-services@1.9.0` | `IMPLEMENTED` | 登录/刷新等已在前端 `src/api/base/iam.ts` 包装使用；SDK 不自刷新 |
| Organization | `iam-service`：`/iam/org-units`、`/iam/tenants`（departments/org-units 模型）；**无独立 Organization 服务** | `IMPLEMENTED`（作为 IAM 子域） | 组织单元不等于 AI-PM Team/Product；两者关系需产品确认（当前 AI-PM 自管 Team） |
| Membership | `iam-service`：`/iam/internal/membership-bootstrap`（内部投影，输出 user→{role_ids, dept_id}，tenant_id 来自 service-jwt），不对外；Team/Product/Project membership 在 `ai-pm` | `PARTIALLY_IMPLEMENTED`（仅内部投影；无公共通用 membership API） | 不要虚构独立 Membership 服务；infra-sdk 不暴露 internal 路由；AI-PM 成员由 `ai-pm-sdk` 负责 |
| Authorization | `iam-service`：roles、permissions、用户角色分配；JWT claims（前端 `StoredUser.roles/permissions`）；AI-PM 侧 `auth.rs` 解析 claims 与自管 `granted_permissions`（MCP `PM_MCP_READ` 等） | `IMPLEMENTED`（多来源，需统一契约） | 权限判定真实来源分散在 IAM 角色、AI-PM 资源授权（Team/Product 成员/Project 可见性）与 Goal Chat active human 校验；SDK 不做本地授权 |
| File / Storage | `file-service`（仅服务端内部服务）：multipart 上传/list/info/download/presign；`sdk/file-services@1.9.0` 仅 Node22+，只接受 `aud=file-service` service-jwt；网关不暴露 `/v1/file/*`；**无独立 Storage 服务** | `IMPLEMENTED`（内部） | 浏览器不能直连；公开 SDK 只能提供 Node 服务端子路径；对象存储语义不在 infra-sdk 虚构 |
| Audit | `audit-service`：登录/操作日志查询、导出（CSV/JSON）、保留策略/统计；`sdk/audit-services@1.9.0` | `IMPLEMENTED` | 与 AI-PM 业务审计读面分开 |
| Notification | `notification-service`：公告 list/create/get/publish/revoke/markRead、unread count；`sdk/notification-services@1.9.0` | `IMPLEMENTED`（无 WS） | 不含 AI-PM 通知业务 |
| Token / API Key | `iam-service` token 相关 + `token-service` 服务；`sdk/iam-services` 暴露 tokens/apiKeys | `IMPLEMENTED` | 服务间身份按 TB-002 Service JWT + audience；SDK 不签发服务 JWT |

其他 Infra 事实：

- 统一响应约定见 `contracts/http-conventions.md`：`{code:"OK", message, data, request_id}`，分页 `{items,total,page,size}`，时间 ISO8601 UTC，ID 字符串；与 `pm-api` 的 `{"message": ...}` 不同。
- Infra 契约真源位于仓库根 `contracts/`（`error-codes.yaml` 前缀 IAM/CFG/AUD/NTF/FILE/GW/SYS；`permissions.yaml`、`events.yaml`、`tool-codes.yaml` 与 `codegen`），`packages/contracts/src` 为其编译快照 `@idevance/contracts@1.9.0`（Owner 已决定废弃，TS 包由 `ai-pm-frontend` 的 `@idevance/infra-contracts` 承接）。
- Infra `sdk/` 下还有 `java/`、`rust/`、`openapi/{token-server.json,user-service.json}`、`scripts/`；`packages/cli`；`packages/http`（`@idevance/http@1.9.0`）。

## 5. 契约与包版本差距（阻塞 SDK 发布）

| 差距 | 证据 | 影响 | 需要谁处理 |
|---|---|---|---|
| AI-PM 无 provider 契约源 | `ai-pm` @ `05cbe10f` 根目录无 `contracts/`、无 `gen-ts`、无 OpenAPI；`protocol/IVP-AI-PM-HTTP-001` 标注"现有 API；待提取到路由级别" | `ai-pm-contracts` 无法生成/漂移检查，只能手写类型并承担漂移风险 | AI-PM 后端 + 项目控制会话（协议增量） |
| 前端 `@idevance/contracts@1.8.1` 过期且混域 | 前端包 README 仍指向 `ai-pm/contracts/error-codes.yaml`（基线不存在）；包内含 infra audit/config/file 类型 + PM 权限码；版本 1.8.1 | 作为公共契约会发布错误/过期类型；必须拆分重建并在新旧包替换后淘汰 | 前端 + infra/ai-pm 契约 owner |
| `@idevance/contracts` 同名冲突（**Owner 已决定废弃 1.9.0**） | 前端 `@idevance/contracts@1.8.1` 与 infra `packages/contracts` `@idevance/contracts@1.9.0` 同名不同内容；Owner 2026-12-27 决定废弃 `@idevance/contracts@1.9.0`，契约按域改为 `@idevance/ai-pm-contracts` / `@idevance/infra-contracts` | 冲突方向已定：不再向 `@idevance/contracts` 发布新版本；旧版本按发布流程标记 deprecated（实际 registry 操作未在本规划执行）；前端旧 1.8.1 快照需随之替换/清理 | 发布 owner 执行 registry deprecated 标记；前端/Phase 2 执行替换 |
| infra npm 包归属与版本漂移（**Owner 已决定迁入 `ai-pm-frontend`**） | `infra/sdk` 为 `@idevance/iam-services`、`audit-services`、`notification-services`、`file-services@1.9.0`、`packages/http` 为 `@idevance/http@1.9.0`、`packages/contracts` 为 `@idevance/contracts@1.9.0`；前端依赖无 scope `iam-services`、`audit-services`、`notification-services`、`file-services`、`config-services`、`prue-services@1.10.1`；Owner 决定 infra npm 包迁入 `ai-pm-frontend`、infra 不再发布 TS npm 包 | 迁移后目标 `infra-sdk` 需保留既有行为；1.10.1 与 1.9.0 行为差异未验证，直接合并可能造成前端回归；旧包名兼容策略未定 | Phase 4 迁移前 diff/契约测试；Infra owner 配合提供源与行为基线；Owner/发布 owner 确认旧包兼容/转发与 registry 策略 |
| `config-services`/`prue-services` 无源 | `infra/sdk` 无对应目录；仅前端依赖与 `packages/contracts/src/sdk/config` 类型 | 不能纳入 infra-sdk V1；迁移需保留现有适配；若其源属于 infra npm 包则需追加迁移范围 | Infra owner / 前端确认源与归属 |
| `@idevance/cli@0.0.0`（infra，private） | infra `packages/cli/package.json` 标记 `private: true` | Owner 2026-12-27 决定 infra 所有 npm package 全部迁入 `ai-pm-frontend`（保持 private，不发布）；其他 private workspace 包同属迁移范围 | 不进入公开 SDK 五包；落点实施阶段确定 |
| 错误信封不一致 | `pm-api` 返回 `{"message": ...}`；infra `{code,message,data,request_id}` | SDK 错误模型需双兼容；统一错误码需后端改造或契约层映射 | AI-PM 后端 + 契约设计 |
| Goal Chat 物理模型演进 | V0.4 领域语义 Owner-accepted candidate（2026-12-27；`docs/dev-task-173-minor-remediation` 分支，未合入 main）；Vue 3 UI V2.1 已 Owner-accepted 并合并入 main；`DEV-TASK-176` 已激活、`DEV-TASK-177` 仍 `Proposed/Not Authorized`；但 HTTP 契约修订轮 6 accepted baseline blob `ba3af590…` 已获 Owner 接受（文档仍标 DRAFT）、中央 IVP 增量仍 PROPOSAL/DRAFT 未接受/未登记；当前 `ai-pm` master 仍 MainConversation/Subject | Goal Chat SDK 若现在固化会返工；可能需双模型过渡或等中央增量登记与 V0.4 后端实现落地 | 项目控制会话（中央 IVP 增量整合）+ AI-PM 后端（DEV-TASK-176） |
| 产品约束"使用记录触发冻结"未实现 | 见 §3.2；Candidate Intake 协议仍 Draft 未启用 | SDK 无法向消费者承诺"产生使用记录后不可写" | 产品负责人裁决 + AI-PM 后端任务 |
| Agent 使用 SDK 与 human-only 冲突 | Goal Chat 所有入口 `is_active_human`；Product scope 需交互人类通道；审批/交互均 human；MCP 无 Goal Chat 工具 | 产品定位"AI Agent 通过 SDK 使用 AI-PM"目前只可能覆盖非 human-restricted 的域或未来新身份设计 | 产品负责人 + 后端安全/身份设计 |

## 6. 需要后端/其他仓库配合的事项（建议进入后续任务，不在本规划实施）

1. **AI-PM provider-owned HTTP 契约**：为 `pm-api` 选定机器可读格式（OpenAPI 3.1 或 JSON Schema + 路由清单），覆盖 V1 SDK 域（projects/products/teams/goalChats/projectConversations/contextItems/actions/approvals）；提供版本与漂移检查；同步更新 `protocol/IVP-AI-PM-HTTP-001` 路由级内容（由项目控制会话按治理流程处理，不在此任务改 `protocol/**`）。
2. **Goal Chat V0.4 HTTP 契约**：DEV-TASK-174 §2.5 要求的路由/DTO/错误码/幂等/并发/授权矩阵先完成修订契约的复核/接受与协议增量（当前领域语义已 Owner-accepted candidate、UI V2.1 已接受、Backend baseline accepted、HTTP 契约修订轮 6 accepted baseline blob `ba3af590…` 已获 Owner 接受但文档仍标 DRAFT，中央 IVP 增量仍 PROPOSAL/DRAFT 待整合登记），再允许 SDK 稳定导出 Goal Chat 域；同时跟踪 DEV-TASK-176 后端实施落地。
3. **产品约束补齐**：明确"使用记录触发只读"的权威判定来源（KB/PC/ProjC/Work Package/Task 哪些记录、以何事件/事务写入）、冻结行为（是否可 retain/只读浏览）、错误码，并由后端实现。
4. **契约中的错误信封统一或映射表**：至少为 AI-PM 输出稳定 `code` 与 `request_id`；否则 SDK 只能按 HTTP 状态 + message。
5. **Infra 契约/包迁移配合**：Owner 已决定废弃 `@idevance/contracts@1.9.0` 并将 infra npm 包迁入 `ai-pm-frontend`；仍需 infra/infra-owner 配合：提供现有 npm 源码迁移清单与行为基线、确认 `config-services`/`prue-services` 源与归属、确认 legacy `1.10.1` vs `1.9.0` 行为差异、由发布流程执行 `@idevance/contracts@1.9.0` 的 registry deprecated 标记；infra 保留 `contracts/*.yaml` 与 OpenAPI 作为 `infra-contracts` 生成真源。
6. **Agent 身份边界**：若 AI Agent 需要经 SDK 操作 Goal Chat 或提交决策，必须由后端定义非人类身份可用范围与审计，不在 SDK 侧绕过 human 校验。
7. **可选运行验证**：本文所有结论为静态检查；若需要"运行时证据"，需单独授权启动 `pm-api`/infra 测试环境并执行集成冒烟（本任务未执行）。

## 7. 明确未验证 / 不可推论的事项

- 未运行任何后端服务、未调用真实数据库/网关；所有 `IMPLEMENTED` 指源码/迁移/路由存在，不代表部署环境已启用或通过测试。
- 未逐一审计 363 条 `pm-api` 路由的 DTO、错误码与权限校验；未审计的域（requirements/designs/tasks/work packages/runs/reviews 等）不进入 V1 稳定 SDK。
- 未确认 `GoalChatError` 序列化后的精确 JSON 形状与 HTTP body 字段名；`goal_chat_not_active` 为源码错误构造字符串，是否需要成为公共 `code` 需契约明确。
- 未验证前端现用无 scope `*-services@1.10.1` 与 infra `@idevance/*@1.9.0` 的行为差异。
- 未检查 `Idevance/congition` 或其他仓库；协议目录说明 KB/PC/ProjC 独立服务端点尚未实现（遗留实现已于 2026-12-17 退役）。

**状态：Accepted（Owner 2026-12-27 接受目标架构与 5 包边界）；本映射作为架构规划证据底稿，不替代 Provider 正式契约或独立审计。**