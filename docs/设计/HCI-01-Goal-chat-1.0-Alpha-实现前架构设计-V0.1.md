# HCI-01 Goal-chat 1.0 Alpha 实现前架构设计 V0.1

- 日期：2026-12-21
- 状态：**DESIGN CANDIDATE — NOT IMPLEMENTATION AUTHORIZATION**
- Task：DEV-TASK-111
- 源码观察基线：`Idevance/ai-pm@82529535f1356e0e9e5e7954f738a1336a89ca5c`
- 适用：HCI-01 Goal-chat 1.0 Alpha

## 1. 结论

Goal-chat 应实现为 AI-PM 进程内的独立领域模块，位于现有 Rust workspace 的应用架构内。Alpha 不需要新微服务、新 crate，也不需要通用 Repository / Workflow 框架。

建议采用以下边界：

- **Goal-chat domain/application**：拥有 Goal-chat、MainConversation、Message、Subject、Goal、Execution、Context Manifest、Discussion Output 及其来源/引用关系。
- **AI-PM Core**：继续拥有正式 CUT、CUT 生命周期与确认、冻结、分发、Task 创建和调度。
- **Candidate Intake**：作为 AI-PM Core 内部窄应用模块，接收 Goal-chat 已获用户授权的候选材料，持久化不可变 Receipt；不把候选材料直接变成 CUT。
- **pm-api / composition adapter**：负责现有身份认证、请求入口、应用模块装配和错误映射；不得把 handler 变成领域逻辑容器。

Goal-chat 独立建模，不采用现有 `ai_conversations` 的领域或运行时语义。旧模块可作为代码组织/SQLx 使用方式的参考，但不能继承其属主隔离、线程级 ContextAnchor、消息角色或生命周期假设。

## 2. 源码事实与可复用边界

在观察提交 `82529535f1356e0e9e5e7954f738a1336a89ca5c` 中核验：

- 根 `Cargo.toml` 是 Rust workspace，members 为 `crates/*` 与 `apps/*`；SQLx/PostgreSQL、Tokio、Axum、Serde、UUID 等已经是工作区技术基础。
- `crates/pm-application/src/lib.rs` 暴露多个领域应用模块，包括 `ai_conversations`、`discovery`、`interaction`、`product`、`project_member` 等；当前模式允许在 `pm-application` 内增加聚焦领域模块。
- `pm-application::product` 直接使用 SQLx transaction，并在同一事务内写 Product 数据和 tenant audit；应用层直接使用 SQLx 是现有模式，不要求为 Goal-chat 引入统一 Repository abstraction。
- `apps/pm-api/src/support.rs` 提供 `require_human_decision_context`；其约束包含 interactive/off 通道和数据库核验的 human principal。该门不是一般读取授权，也不能替代具体 OwnerScope 业务资格验证。
- `pm-application::authz` 提供 CallerScope、Project visibility predicate、active human owning-Team membership 等现有授权原语。
- `apps/pm-api/src/auth.rs` 负责身份认证与 principal 解析；Goal-chat 不应自行解析 JWT 或信任请求体中的 actor/OwnerScope。
- `pm-application::ai_conversations` 是已有的最小对话记忆实现，按 principal 隔离，采用自身的消息角色和 ContextAnchor 语义；与 HCI-01 Goal-chat 的聚合、Subject 派生、消息唯一流、Execution、Manifest、Outputs 不同。

**可复用的是底层技术与经核验的授权/审计原语，不是旧 Conversation 的业务模型。**

## 3. 最小模块划分

建议在现有 `pm-application` 内建立单一聚焦模块边界 `goal_chat`，内部按职责拆分文件即可；不要拆成多个 crate。模块内部建议只分为：

1. **model / rules**：聚合与领域规则（GoalChat、Subject、Message、Goal、DiscussionOutput）。
2. **commands**：创建/推进讨论、消息接受、Subject 操作、Output 保留/修改、完成/取消。
3. **queries**：当前 Subject workspace、消息分页、Output 详情、受权成果发现。
4. **execution**：Execution 生命周期、上下文边界、Context Manifest、最终回复提交。
5. **handoff adapter**：把用户选定的候选材料调用到 AI-PM Candidate Intake；不持有 Receipt/CUT 的第二份权威状态。

上述是逻辑职责，不要求为每项建立独立类型层或 Repository。实现时可按代码量合并文件，避免过度拆分。

Candidate Intake 保持独立的 AI-PM Core 应用模块，沿用 DEV-TASK-103/104 的建议 `pm-application::candidate_intake`。Goal-chat 只能调用其应用入口，不得直接写 Receipt 表或审计表。

## 4. 领域对象权威与关系

| 对象 | 权威 owner | 最小职责 / 关系 |
|---|---|---|
| GoalChat | Goal-chat | 聚合根；OwnerScope、生命周期、CurrentSubjectId |
| MainConversation | Goal-chat | 每个 Goal-chat 唯一消息流容器 |
| Message | Goal-chat | 原始消息唯一存储；绑定 MainConversation、Sequence、Subject |
| Subject | Goal-chat | 讨论上下文；ParentSubjectId/ForkMessageId 表达派生 |
| Goal | Goal-chat | 内部目标理解；Pending/Confirmed |
| Execution | Goal-chat | 一条用户 Message 对应一次团队执行；记录最终回复/失败状态 |
| ModelExecution / ContextManifest | Goal-chat | 记录每次实际模型调用及其实际输入来源 |
| DiscussionOutput | Goal-chat | 用户明确保留的可独立理解成果；owner=GoalChat，source=Subject/Message |
| OutputReference | Goal-chat | 只记录引用关系，不复制正文、不转移 owner、不授权访问 |
| CandidatePackage | Goal-chat（提交侧） | 完成后由用户选择的候选材料快照及来源 |
| HandoffReceipt | AI-PM Candidate Intake | AI-PM 受理事实、不可变包快照、幂等身份与审计 |
| CUT / Task | AI-PM Core | 正式认知变更候选与工作项权威 |

GoalChat owner、Subject provenance、Workspace visibility 是三个不同概念。Output 归 GoalChat 所有不代表同 GoalChat 的所有 Subject 自动可见。当前 Subject 默认只显示自身 retained Outputs；其他 Subject/Goal-chat Outputs 必须经明确引用/提供流程，且每次 discover/read 都重新执行适用权限检查。

## 5. 持久化建议（逻辑级，不是 schema freeze）

Alpha 应先确保聚合边界和事务不变量，物理表可以在实现任务中结合 migration 习惯进一步确认。

- GoalChat、Subject、Message、Goal、Execution、ModelExecution/ContextManifest、DiscussionOutput 及 OutputReference 属于 Goal-chat 持久化边界。
- MainConversation 可作为 GoalChat 内部唯一消息流标识/容器；不必为了“一个且仅一个”额外造复杂聚合。
- Message 追加必须在同一权威边界内分配严格递增 Sequence；唯一性由数据库约束兜底。Subject fork 的历史可见性由 Parent/ForkMessage 边界计算，不能通过复制消息实现。
- DiscussionOutput 只在用户明确要求保留/确认时成为持久成果；未保留的 LLM 草稿不必进入 Output 列表。已保留 Output 的成熟度（Draft/Confirmed）不是采纳状态。
- Output 内容修改保留来源 Subject/Message 关系；Alpha 不要求版本历史 UI。引用另一 Output 只存来源引用，不复制原文。
- Execution 接受与源用户 Message 建立原子关系；重试不能重复接受同一消息。最终回复追加与 Completed 状态应原子化，保证每个 Execution 最多一条最终团队回复。
- Goal-chat 进入 Completed/Cancelled 后，终态 fencing 必须阻止在途 worker 再写入讨论历史。
- Candidate Intake 继续采用 DEV-TASK-104 的单一 Receipt aggregate 语义；Candidate package snapshot、Receipt、scope-specific audit 原子提交。不得把该 Receipt 与 Goal-chat Output 混成一个聚合。

## 6. 授权和可见性调用边界

### 6.1 请求入口

pm-api 认证层产生可信 principal。涉及用户明确确认/交接的命令，先经过既有 `require_human_decision_context`，再把服务端产生的 actor/context 传入应用服务。请求 DTO 不得自报 human identity、OwnerScope 资格或用户同意。

### 6.2 OwnerScope

创建 Goal-chat 时，默认 Product OwnerScope；只有主要目标明确属于唯一 Project 才归属 Project。每次读取/写入都要按当前可信 principal 和 GoalChat 的精确 OwnerScope 验证适用 owning-Team active-human membership。Product 授权不能误用 `product_member.role='owner'`；Project/Product 审计也不能混用。

DEV-TASK-103/104 已核验 Candidate Intake 的 Project/Product 资格与分离审计模式。Goal-chat 自身所有 CRUD 是否可直接复用同一授权函数，仍须逐个入口核对语义，不应机械套用“人工决策门”。

### 6.3 Subject Message 可见性

Message 查询、分页、上下文组装、恢复执行必须调用同一服务端可见性规则：当前 Subject 可见自身消息，以及按祖先 ForkMessageId（含）递归继承的历史；不可见 Parent 在 fork 后的消息。禁止只在 UI 做过滤。

### 6.4 Discussion Output 可见性

Output 可见性不能由 Message fork 规则推导。Workspace 默认列出当前 Subject 自身形成的 retained Outputs，以及通过既有授权流程明确提供/引用给当前 Subject 的 Outputs。不得因 GoalChat owner 相同自动列出其他 Subject Outputs。

跨 Subject 默认遵循 Public Output 规则。跨 Goal-chat 发现和读取必须经过权威权限检查，并且同时满足内容可见性规则；“找一下”只允许最小必要发现信息，查看详情/参考/比较/分析才按目的读取完整内容。引用、读取不产生持久访问许可，也不代表 Explicit Adoption。

**状态更新（G-2）：** 上述原始风险已由 §13 的源码核验与 OwnerScope 映射关闭。Product / Project 的权威资源可见性规则已明确，Alpha 不新增 Goal-chat ACL。跨 Goal-chat discover/read 的查询级强制执行、租户隔离、删除资源、通道不对称、DB 错误 fail-closed 与不披露测试仍是实现验收要求；这属于实现证明，不再是架构映射未决项。不得以 LLM 判断替代数据库授权。

## 7. Candidate Handoff 与 CUT/Task 边界

用户确认 Goal-chat Completed 并选择 Outputs 后，Goal-chat 形成候选包快照，通过进程内应用接口调用 AI-PM Candidate Intake。

- Goal-chat 负责来源事实、用户选择和稳定 handoff identity。
- Candidate Intake 负责重新验证可信人类上下文、精确 OwnerScope、handoff/content binding、幂等/冲突、Receipt 和 scope-specific audit。
- AI-PM Core 在 Receipt 持久化之后负责创建零个或多个正式 CUT 草案。
- CUT 确认、冻结、digest、分发及正式 Task 创建继续由 AI-PM Core 管理。
- Goal-chat 不直接创建 CUT/Task，不镜像 CUT 状态，也不等待 Cognition 消费完成。

协议 Draft 0.2.7 仍是 Draft / 未激活 / 未 implementation-ready；本设计不把它升级为已冻结 API 或 schema。

## 8. 最小实现顺序建议

未来单独授权实现时，建议按垂直切片推进：

1. **骨架与聚合持久化**：GoalChat、MainConversation、Subject、OwnerScope；建立最小迁移和应用服务，先完成创建/读取。
2. **消息与 Subject 规则**：Message Sequence、追加、分页、fork 可见性及服务端查询测试。
3. **Execution 闭环**：消息接受幂等、Execution 状态、固定 SourceSubject、Context Manifest、唯一最终回复、终态 fencing。
4. **Workspace 与 Goal**：Goal 提议/用户确认、Subject workspace 查询；不做完整编辑器。
5. **Discussion Output**：保留、修改、详情、当前 Subject 列表、来源引用；验证 Output visibility 独立于 Message visibility。
6. **跨上下文发现**：先完成权威授权映射和 fail-closed 证明，再开放最小元数据 discover / purpose-bound read；授权边界未证明前不得实现为“先搜再过滤”。
7. **Candidate Handoff**：调用已定义的 Candidate Intake，覆盖 Receipt 幂等/冲突与原子审计；不在 Goal-chat 中实现 CUT。

以上顺序允许把 1–3 作为可运行最小闭环，再增量完成 Outputs 与 handoff；不要求一次性实现全部领域。

## 9. 实现前必须关闭的事项

| ID | 事项 | 当前判断 | 实现前/实现阶段关闭方式 |
|---|---|---|---|
| G-1 | GoalChat OwnerScope 的创建/读取授权入口映射 | **架构原则明确；入口级实现核验待做** | 每个 CRUD/query/command 入口按可信 principal、精确 OwnerScope 与 owning-Team active-human 规则验证；不复用人工决策门替代资源授权 |
| G-2 | 跨 Goal-chat Output discover/read 权威权限 | **架构映射已关闭（§13）；实现强制执行待验收** | 查询层先授权再发现，详情读取重新授权；覆盖 tenant、deleted resource、channel asymmetry、DB fail-closed 与 non-disclosure |
| G-3 | Goal-chat 表/约束/索引与迁移布局 | **未冻结，留给独立实现设计** | 结合现有 migration、FK、tenant 复合约束、sequence uniqueness、Execution final-reply uniqueness 设计并评审 |
| G-4 | Execution worker / 模型调用运行时装配 | **架构决策已关闭（§14）；实现前置核验待做** | Durable background Execution；现有 worker host 内增加专属 off-by-default loop；实现 claim-generation fencing、timeout/lease、retry 与 crash-window 处理 |
| G-5 | Output 修改与来源 Message 约束 | **逻辑规则已明确；物理约束未冻结** | 实现时证明 source Message/Subject 属于同一 GoalChat 且满足来源可见性；修改保留 provenance；不要求 Alpha 版本历史 UI |
| G-6 | Candidate Intake 与 Goal-chat 事务边界 | **架构边界已关闭；实现契约/故障语义待验收** | Goal-chat 与 Candidate Intake 分开事务；Receipt 幂等处理跨模块重试；验证 handoff identity、content binding、audit 原子性与冲突结果 |

## 10. 不纳入 Alpha 的内容

不引入新微服务/新 crate、全局 Output Library、通用搜索平台、通用 ACL、通用审批或 workflow 引擎、消息总线、Outbox（除非未来具体证据证明必要）、自动 Output 分类/标签/版本管理、八个独立 Agent runtime、第二套 CUT 或 Task 状态机。

## 11. 本文状态

本文件是实现前架构设计候选，不是物理 schema、API/DTO、Migration、索引或运行时契约冻结。所有未证明的授权/运行时细节必须在实现 Task 前通过源码核验关闭。任何实现仍需单独任务和明确授权。


## 12. Runtime composition clarification (DEV-TASK-111 source follow-up)

Further read-only tracing of `apps/ai-pm-worker/src/main.rs` and the existing conversation/LLM modules established the runtime composition boundary:

- AI-PM already has an `ai-pm-worker` process with independently spawned loops. Its legacy Conversation loop is gated by `AI_PM_CONVERSATION_REPLY` (default off) and is coupled to legacy `ai_conversations`.
- The legacy loop is **not** a Goal-chat execution engine and must not be reused as Goal-chat business logic.
- Existing `pm-ai` model adapters and `pm-application::team_llm_catalog` provide transport/model-resolution patterns, but Goal-chat must define its own orchestration role key and persisted execution contract.
- **G-4 decision (superseding the earlier open question):** Alpha uses durable background Execution through one Goal-chat-specific loop hosted by the existing worker process. No new worker binary or generic job framework. The loop has a dedicated off-by-default activation gate.
- The Goal-chat Execution record is the durable work item. Claim/reclaim, generation fencing, timeout/lease coordination, retry classification, crash-after-provider-success handling and atomic final reply/Completed remain implementation preflight requirements detailed in §14.

This closes the worker-host and execution-mode architecture decisions. The selected path's concrete SQL/state transitions still require implementation design and validation; do not interpret this as implementation authorization.


## 13. G-2 authorization mapping decision (source-verified design)

### 13.1 Decision

**G-2 is closed at the architecture-mapping level, with implementation enforcement required.** Goal-chat does not need its own ACL, membership table, sharing grant model or permission service. Cross-Goal-chat access is authorized against the **source Goal-chat's immutable OwnerScope**, using the existing AI-PM resource visibility rules for that scope. Output visibility eligibility is an additional filter, not a substitute for OwnerScope authorization.

### 13.2 OwnerScope mapping

| Source Goal-chat OwnerScope | Existing authority | Required check for a trusted interactive human |
|---|---|---|
| Product | `pm_application::product::product_profile` access rule / owning Team | Resolve source Product in caller tenant; require caller to be an active human member of the Product's owning Team. Product Owner/Member rows are responsibility/lifecycle records, **not** the Product read ACL. |
| Project | `pm_application::authz::project_visibility_predicate(TrustedHuman, ...)` / `require_project_member` | Resolve source Project in caller tenant and require active human membership in its owning Team; deleted Project is invisible. |

For non-interactive / explicit-grant channels, preserve the existing asymmetry: Product profile has no Product-scope explicit-grant access and remains hidden; Project uses the existing explicit `core.project_member` grant rule. Goal-chat must not promote a machine caller to TrustedHuman. Principal kind and auth mode remain server-derived, and the human principal must be active in the database.

The source OwnerScope must be resolved from persisted Goal-chat data, never supplied by the search request as a claim. Tenant and source-resource joins must be part of the authorization-constrained query. Unknown scope, missing/deleted source resource, tenant mismatch, DB/authz error or unsupported channel fails closed and must not reveal Output existence.

### 13.3 Discovery and read query boundary

1. **Discover:** the database query first restricts source Goal-chats to OwnerScopes visible to the caller and Outputs eligible under the existing Public Output rule. Only then may it return minimum discovery fields (title, short summary, source Goal-chat/Subject and match evidence). Do not fetch full Output body for a “find/有没有” request.
2. **Read:** a separate detail read re-evaluates the source OwnerScope authorization and Output eligibility before loading full content. A prior discover result or OutputReference is not a reusable authorization token.
3. **Use/reference:** the current request's stated purpose scopes this read only after the same checks pass. It does not create a persistent grant or imply Explicit Adoption.
4. **Failure:** no post-filter-only design; no global unscoped search followed by LLM filtering. If an authorization predicate cannot be applied in the query, return no discoverable result / deny the read.

### 13.4 Public Output and maturity semantics

The current HCI-01 baseline distinguishes Public Outputs from Private Cognition, but does not define an Output-level visibility field or a separate Output ACL. Draft/Confirmed describes Output maturity and must not be reused as a privacy flag. For Alpha, keep the existing semantic boundary: a retained Discussion Output is the shareable/public artifact; unretained Subject working cognition and private discussion context are not part of the cross-Subject/Goal-chat discovery corpus. Do not add a new visibility enum or per-Output permission model in this task. If product requirements later demand private retained Outputs, that is a new design decision, not an implicit interpretation of Draft.

### 13.5 Evidence and remaining implementation proof

Read-only source evidence at AI-PM observation commit `82529535f1356e0e9e5e7954f738a1336a89ca5c`:

- `pm_application::product::product_profile` checks an active human member of `core.product.team_id`; `list_products` uses the same Team membership basis.
- Product source comments explicitly state Product Owner/Member is not read ACL; Product membership is responsibility/lifecycle data.
- `pm_application::authz::project_visibility_predicate` separates TrustedHuman Team-wide visibility from ExplicitGrant `core.project_member` visibility, with tenant pairing and deleted-project exclusion.
- `CallerScope::from_auth_mode` derives scope from server-authenticated `auth_mode`; unknown/machine channels do not inherit human Team-wide access.

This closes the architecture question without introducing a new authorization mechanism. The future implementation task must still prove query-level enforcement for both discovery and detail reads, including tenant isolation, deleted source resources, channel asymmetry, DB errors and non-disclosure. That is implementation validation, not an open design gap.


## 14. G-4 Execution mode decision — durable background for Alpha (design recommendation)

### 14.1 Decision

**Recommend durable background Execution for HCI-01 Alpha**, hosted by a Goal-chat-specific worker loop inside the existing `ai-pm-worker` process. Do not create a new worker binary, generic job framework, message broker or separate service.

The deciding requirement is not merely switching the visible Subject. A request-bound handler can preserve the accepted Message's source Subject if it captures immutable IDs before model invocation. However, it remains coupled to the HTTP request lifetime: browser navigation/refresh, network loss, API process restart or an upstream request deadline can interrupt the work before a durable final reply is committed. Durable Execution lets the user switch Subject or leave the page while the accepted execution continues and can be queried later.

### 14.2 Minimal shape

1. The API command validates the caller and current GoalChat/Subject, then atomically appends the user Message and creates one queued Execution bound to `GoalChatId + MainConversationId + SourceSubjectId + SourceMessageId`.
2. The command returns the accepted Execution identity; it does not wait for the model.
3. A Goal-chat-specific loop in existing `ai-pm-worker` claims queued/expired Executions using a short atomic database claim (concurrent workers must not claim the same Execution).
4. The worker loads context using the persisted SourceSubject and SourceMessage boundary only. It never reads a mutable UI CurrentSubject value.
5. Model provider resolution uses the existing Team LLM catalog/resolution path for the GoalChat OwnerScope's applicable project/tenant context. Persist the resolved model/provider identity and the actual Context Manifest for the call.
6. On success, one transaction appends the final team reply and marks Execution Completed. On failure, record a bounded failure state/reason; retry policy must distinguish safe pre-call failures from uncertain post-call outcomes.
7. Every terminal write is fenced by Execution identity/state and claim generation (or equivalent lease token). Completed/Cancelled Executions reject late worker writes.

### 14.3 Reuse boundaries

Source evidence at AI-PM observation commit `82529535f1356e0e9e5e7954f738a1336a89ca5c`:

- `apps/ai-pm-worker/src/main.rs` (blob `dddde6f067455766bbc69ca8d871ad19ea56afa7`) already hosts independent loops; a Goal-chat loop can be composed there without a new binary.
- `crates/pm-infrastructure/src/job_queue.rs` (blob `47760472c8bb79c12aac1dd76b0cc95aea25d4bf`) demonstrates atomic claim with `FOR UPDATE SKIP LOCKED`, lease expiry/reclaim, completion and exponential backoff. This is a pattern reference, not a mandate to put Goal-chat work into `integration.job` or reuse its project-AI gating.
- `crates/pm-ai/src/conversation_reply.rs` (blob `f4267e77add883c32eeb1aeff58cd514d2700700`) is not reusable as the Goal-chat worker: it scans legacy conversation messages, uses in-memory cooldowns, and its append semantics are tied to `ai_conversations`.
- `crates/pm-ai/src/conversation_model.rs` (blob `287a0883782008d779b587594aaee370ec72276c`) provides an OpenAI-compatible request adapter with provider-configured timeout and one retry for timeout/5xx. It can inform transport-level implementation, but it is not the Goal-chat orchestration contract.
- `crates/pm-application/src/team_llm_catalog.rs` (blob `c4b53e600d7e90358e5c6a8a53593d991af4d69f`) provides strict model resolution through Project override → Team role policy → Team general, with explicit configuration failure and no silent fallback. Goal-chat must define its role key and project/tenant context; it must not assume the existing analysis role is the team-orchestration role.

### 14.4 Alpha limits and implementation preflight

Keep this deliberately small:

- Use the Goal-chat Execution record itself as the durable work item; do not add a second generic job entity.
- One worker loop and one claim/reclaim path; no separate queue service, outbox or event bus.
- No parallel fan-out of multiple agents in Alpha. One accepted user Message creates one Execution.
- A worker restart may reclaim an expired lease, but model-call uncertainty must not create duplicate final replies. The final append + Completed transition must be atomic and uniquely constrained.
- Persist enough attempt/provider/model/latency/failure metadata to diagnose execution; do not introduce a generic observability subsystem.
- Provider timeout must be bounded against the lease strategy. If model timeout can exceed the lease, either renew the lease while working or choose a safe lease bound; do not allow a second worker to run the same live call.
- Cancellation semantics must be explicit: cancellation fences final writes, while provider cancellation/billing may not be guaranteed once the remote call has started.

The implementation task must still confirm the actual provider timeout bounds, transaction/claim SQL, lease renewal or maximum lease, retry classification, duplicate-call handling after a crash between provider success and database commit, and the exact Goal-chat model role policy. These are implementation preflight details, not reasons to add generic infrastructure now.

### 14.5 Current-source fencing clarification (2026-12-21)

A second read-only check against the current `Idevance/ai-pm` default branch confirmed the relevant files still have the following blob identities:

- `apps/ai-pm-worker/src/main.rs`: `dddde6f067455766bbc69ca8d871ad19ea56afa7` — multiple independent loops are hosted in this process; the legacy Conversation loop is separately gated and defaults off.
- `crates/pm-infrastructure/src/job_queue.rs`: `47760472c8bb79c12aac1dd76b0cc95aea25d4bf` — claim uses `FOR UPDATE SKIP LOCKED`, grants/reclaims a lease; however, `complete` and `fail` update by Job ID alone and do **not** predicate on current `lease_owner` or a claim generation/token.
- `crates/pm-application/src/team_llm_catalog.rs`: `c4b53e600d7e90358e5c6a8a53593d991af4d69f` — strict role-based provider/model resolution remains available.
- `crates/pm-ai/src/openai_adapter.rs`: `3109f3988772a096d3b8af3d2f9f1527eac019f1` — the HTTP client applies a whole-request timeout supplied by the caller; transport timeout is distinguished from unavailable/4xx output errors.

This narrows reuse further: the existing job queue is a **claim/reclaim pattern reference only**, not a safe copy-paste implementation for Goal-chat fencing. Goal-chat must make every worker-owned state transition conditional on the current claim generation/token and expected Execution state, including completion, failure, lease renewal and cancellation interaction. A stale worker must affect zero rows after a newer claim has been issued.

The model call is an external side effect and cannot generally be made exactly-once by a PostgreSQL transaction. If a worker receives provider success and crashes before committing the final reply, a later attempt may call the provider again. Alpha therefore promises **at-most-one persisted final team reply**, not exactly-once provider invocation or billing. Persist attempt identity and bounded call metadata; use atomic uniqueness + final append/Completed transaction to prevent duplicate conversation writes. Retry policy must explicitly classify the uncertain post-call window rather than pretending it is safely retryable.

The existing provider timeout is caller-configured and the HTTP adapter enforces it per request. The Goal-chat implementation must read the effective timeout from the resolved provider and prove it is bounded by the lease strategy, or renew the lease with a fenced heartbeat. It must not assume the current worker's one-hour lease is universally safe. The Goal-chat worker should have its own explicit off-by-default activation gate, matching the existing caution around billable conversation work.

### 14.6 G-4 disposition

**G-4 architecture decision: CLOSED WITH IMPLEMENTATION PREFLIGHT.** Existing worker host and model-resolution/HTTP adapter patterns are sufficient to support the recommended shape, but none of the legacy Conversation worker's domain logic is reused. The durable queue/claim/fencing implementation remains to be designed and validated in a separately authorized implementation task.

This recommendation does not authorize source changes, migrations, API implementation, tests, PRs, merges or deployment.
