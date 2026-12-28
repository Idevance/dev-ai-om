# IVP-AI-PM-HTTP-001 — AI-PM Backend HTTP API and Frontend Consumer Contract

- Status: **Existing implementation inventory / full route-level extraction pending**
- Provider: AI-PM backend (Idevance/ai-pm)
- Consumer: AI-PM Frontend (Idevance/ai-pm-frontend), MCP Gateway and explicitly authorized platform integrations
- Implementation source: https://github.com/Idevance/ai-pm
- Frontend boundary: https://github.com/Idevance/ai-pm-frontend/blob/main/README.md
- Related upstream inventory: https://github.com/Idevance/mcp/blob/main/result/架构/smark-mcp-upstream-contracts-v1.md

## 1. Ownership

AI-PM owns its REST API behavior, business authorization, Projects, Requirements, Tasks, Runs, approvals, delivery/review/acceptance and business audit. The frontend owns only presentation and client-side interaction; it consumes backend APIs and generated contract artifacts. MCP is another API consumer and must not bypass backend service boundaries or access databases directly.

The frontend repository explicitly states that API/error/permission/OpenAPI contract source and code generation are backend-owned; generated frontend contract packages are checked into its packages directory. The frontend must not import backend source files or maintain competing endpoint schemas.

## 2. Known API surface

Current source documentation and MCP upstream inventory identify these API families:

| API family | Known route(s) | Consumer use |
|---|---|---|
| Inbound events | POST /api/v1/events | Idempotent event submission; README documents 202 accepted, 200 duplicate, 409 idempotency conflict, 404 unknown project/actor, 500 internal |
| Project discovery | GET /v1/pm/projects | Project list |
| Task discovery/detail | GET /v1/pm/tasks; GET /v1/pm/tasks/{task_id} and revisions | Task list/detail |
| Unified retrieval | POST /v1/retrieval/query | KB/PC/ProjC and project knowledge retrieval |
| Document read | GET /v1/pm/documents; GET /v1/pm/documents/{id}; GET /v1/pm/documents/search?q= | KB document listing/current body/search |
| Project goal | GET /v1/pm/projects/{id}/goal | Project context |
| Knowledge proposal | GET/POST /v1/pm/documents/proposals and decision faces | Human-governed knowledge proposal lifecycle |
| Discovery | /v1/pm/projects/{id}/discovery/sessions… | Human-directed discovery |
| Task Runs | GET /v1/pm/task-runs; GET /v1/pm/task-runs/{run_id} | Run status visibility |
| Delivery manifest | GET /v1/pm/tasks/{task_id}/delivery; GET /v1/pm/projects/{project_id}/delivery | Delivery evidence projection; delivered is not accepted |

This is a partial route inventory from current README and MCP source-contract audit, not a complete OpenAPI contract. Exact request/response schemas, authentication headers, all error codes, pagination and concurrency semantics must be extracted from the implementation routes/handlers and generated frontend contracts before this protocol is marked Approved.

## 3. Authentication and authorization

Backend authorization is authoritative. Frontend identity/session handling and MCP credential pass-through must follow the backend's current authentication contract. A caller-provided Project, Task, Run or document identifier is a selector, never proof of visibility or mutation authority. Do not add gateway or frontend authorization that diverges from backend decisions.

The MCP upstream contract records the V1 preference for credential pass-through, with AI-PM performing token verification, activation, membership and executor resolution. That MCP design remains subject to its own approval gates.

## 4. Known idempotency example

AI-PM README documents POST /api/v1/events with body fields:
- project_id
- actor_id
- source
- event_type
- idempotency_key
- payload

Idempotency scope is (project_id, source, idempotency_key). Documented outcomes:
- 202: first accepted, returning event_id and processing_status=queued.
- 200: same key and same payload replay, returning duplicate outcome.
- 409: same key with different payload, idempotency_conflict.
- 404: unknown_project.
- 500: internal.

This example must not be generalized to unrelated write APIs without route-level evidence.

## 5. Missing canonicalization

The repository does not expose a single root OpenAPI file in the current inventory. Before the contract can be marked fully documented:
1. inventory all mounted routers and handlers;
2. reconcile backend-owned error/permission schema with frontend generated package;
3. map frontend API client calls to exact backend operations;
4. capture required fields, nullability, pagination, idempotency, conditional updates and status codes;
5. generate or maintain a machine-readable API description from backend-owned source;
6. add provider/consumer contract tests.

## 6. Change rule

Backend owns the contract. Any externally observable API change must update backend-owned schema/source and consumer-generated artifacts in a coordinated change. Frontend may propose but must not redefine backend semantics.

## 7. DEV-TASK-140 Alpha delta（2026-12-25，ai-pm PR #86，base master @ 277ff0b1）

DEV-TASK-140 Alpha（Product-owned WorkPackage，V0.15 blob `d4489ad0…` Owner Accepted WITH CONDITIONS + 实现规划 blob `7b9d0067…`）的对外可观察 REST 变更，随实现 PR 同步登记（AGENTS.md §1.3）：

**新增路由（Product 面）：**

| Method & Path | 授权 | 语义摘要 |
|---|---|---|
| `POST /v1/pm/products/{product_id}/tasks` | Product 成员 | 创建 Product-owned Task（owner 由路由推导；可选 `execution_project_id` 创建即绑定——active Product–Project link 锁内核验 + Project 侧授权）；code=PT 段 |
| `GET /v1/pm/products/{product_id}/tasks` | Product 成员 | owner 维度列表（ProductTaskRow 列集；`project_id: null` = unbound） |
| `POST /v1/pm/products/{product_id}/tasks/{task_id}/execution-binding` | Product 成员 + Project 成员（双侧） | unbound Task 绑定执行 Project；link 撤回后 404 拒绝新绑定；同 Project 幂等；已绑其它 409 |
| `POST /v1/pm/products/{product_id}/work-packages` | Product 成员 | 创建 Product-owned WorkPackage |
| `GET /v1/pm/products/{product_id}/work-packages` | Product 成员 | WorkPackage 列表（`product_id` 字段） |
| `DELETE /v1/pm/work-packages/{work_package_id}/tasks/{task_id}` | Product 成员 | 移除 membership（204/404；Task 本体不动） |

**行为变更：**

- task 键路由（detail/revisions/schedule/PATCH/transitions/product-acceptances/products 链接）授权按任务归属分流：Product-owned（含 unbound）→ Product 成员闸（失败 404）；Project-owned → 既有 Project 谓词不变。
- `PATCH /v1/pm/tasks/{task_id}` 对 Product-owned 任务不接受 `status` 变更（生命周期迁移仅走 Project 执行面）；unbound Task 一切迁移拒绝（Ready/Run/完成等，显式 409/404）。
- `POST /v1/pm/tasks/{task_id}/product-acceptances`：`task_revision_id` 必填（缺省 422）；非当前 Revision → 409；验收人身份由认证主体派生（`accepted_by` 输入通道移除）；每 Revision 每 Product 一票（409 重复）；人类 Product Member 专属。
- schedule PATCH 对 unbound Product-owned Task → 409。
- WorkPackage 路由授权从 Project 可见性改为 Product 成员闸；membership 跨 Project 合法（每 Task 全局至多一个 WP）。
- `GET /v1/pm/tasks` 支持 `owner_product_id` 查询分面（Product 闸）。

**退役：**

- `POST /v1/pm/projects/{project_id}/work-packages`（WP 创建迁移 Product 面）。
- `GET /v1/pm/products/{product_id}/tasks` 旧「task_product 受益反查」语义（新 schema 下运行期破损）→ owner-owned 列表替代。

**不变式（消费方不得绕过）**：Product membership 不授予任何 Project 执行面；binding 双侧授权；正式 Product Acceptance 仅认证人类 Product Member、绑定精确当前 Task Revision；Owner（XOR）一经创建不可变。MCP 面（`IVP-AI-PM-MCP-001`）零变化：26 工具不变，unbound Task 结构不可达。

消费方行动：ai-pm-frontend 需迁移 WP 创建入口与 product tasks 读取；本节为 Existing-implementation inventory 增量，仍受 §5 路由级提取待办约束。

## 8. DEV-TASK-168 Goal-chat 成员协作 delta（2026-12-26；已合并 master `05cbe10f`（PR #87，2026-12-27），原分支 feat/dev-task-168-t0-t1 @ 7f55136f，base master @ a226774d）

Goal-chat 多 LLM 成员协作（设计 V0.1 修订轮 3 blob `b85067b4…`，DEV-决策-030 OD-1…6）对外可观察 REST 增量：

**新增路由（Goal-chat 面，均经既有 ensure_scope_access 授权链）：**

| Method & Path | 授权 | 语义摘要 |
|---|---|---|
| `GET /v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}` | OwnerScope（Project/Product 闸不变；D19-2 已批准补齐） | Execution 详情安全子集：status/attempt_count/时间戳 + collaboration_mode（报当前值；in-flight 按 claim 值走完）+ failure_code/detail + deadline_at；跨租户/越权 404 同口径 |
| `GET /v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}/assignments` | OwnerScope | 成员参与视图（OD-2 安全子集）：seq_no/member_key/display_name/status/failure_code + summary（result_findings 前 240 Unicode 字符截断加「…」；执行中 null）；无 instruction/result_payload/plan 原文 |
| `POST /v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}/cancel` | OwnerScope + active human | Execution 级取消（OD-3）：fenced 仅 queued/running；非终态 member_assignment 同事务 cancelled+finished_at；终态执行 409 `goal_chat_execution_not_active`；聚合终态 409 `goal_chat_not_active`；审计 `goal_chat_execution_cancelled` |
| `PATCH /v1/pm/goal-chats/{goal_chat_id}/collaboration-mode` | OwnerScope | body `{"mode":"single_lead"\|"member_team"}`；任意时刻可切、影响下一次 Execution（in-flight 按 claim 值走完）；非法值 400 `invalid_collaboration_mode`；聚合终态 409 `goal_chat_not_active` |

**行为变更：**

- `POST /v1/pm/goal-chats`（create）body 增可选 `collaboration_mode`（缺省 `single_lead` = 现状行为不变；非法值 400）。
- member_team 模式（Goal-chat 内部编排：plan→members→synthesis 三段）对 REST 契约的唯一可观察变化 = 上述读/取消/切换端点 + append 响应不变（ExecutionView 5 字段维持现状；详情走 GET 端点——实现精化偏差已登记）。
- member_team 全程零 `goal_chat` schema 外写；成员结果为非权威中间产物；单条 team_reply 不变式保留。

**不变式（消费方不得绕过）**：成员输出永不进 MainConversation（除 synthesis 的 participation 元数据注入，服务端计算）；execution 读取/取消授权与既有 Goal-chat OwnerScope 谓词完全一致（IV-ACCESS-001）；取消不等于 Goal-chat 生命周期取消。本节为 Existing-implementation inventory 增量（PR #87 已合并入 master `05cbe10f`，2026-12-27；分支态登记转为合并事实），仍受 §5 路由级提取待办约束。
