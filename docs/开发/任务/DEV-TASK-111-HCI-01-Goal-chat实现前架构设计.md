# DEV-TASK-111 — HCI-01 Goal-chat 1.0 Alpha 实现前架构设计

- Task ID: `DEV-TASK-111`
- Goal: HCI-01 Goal-chat 1.0 Alpha
- Type: **DISCOVERY + SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION**
- Status: **In Progress**
- Authorization: **Authorized — Owner “go” 2026-12-21；仅限现有架构只读核验、模块边界设计及治理文档**
- Last Updated: 2026-12-21
- Owner: AI-PM / Goal-chat Owner；协调角色 Team Lead
- Repositories: `Idevance/ai-pm`（只读源码）；`Idevance/dev-ai-om`（设计/任务文档）
- Result Directory: `result/DEV-TASK-111/`
- Related: HCI-01 baseline V0.1；DEV-TASK-101–104、106–110；Candidate Intake Protocol Draft 0.2.7
- Source baseline: AI-PM observed source commit `82529535f1356e0e9e5e7954f738a1336a89ca5c`（文件级 blob SHA 见结果记录；本任务不推断 branch HEAD）

## 1. Objective

把 HCI-01 Goal-chat 1.0 Alpha 设计基线映射到 AI-PM 当前代码架构，给出最小模块边界、持久化职责、授权调用边界、执行/上下文边界和实现顺序，识别必须在实现任务前解决的未知项。

目标是可落地且尽量简单；不为 Goal-chat 引入新微服务、新 crate、通用 Repository、通用 Workflow 或全局知识库。

## 2. Scope

- 只读核验 AI-PM workspace、pm-application、pm-api、认证/授权、现有对话及领域模块组织。
- 明确 Goal-chat 与旧 ai_conversations、AI-PM Core、Candidate Intake、CUT/Task 的职责边界。
- 设计 Goal-chat 内部最小领域模块与持久化分区。
- 设计 Subject Message 可见性、Discussion Output owner/provenance、跨上下文发现/读取授权调用边界。
- 设计 Execution / Context Manifest 的最小应用服务边界和异步终态写入约束。
- 给出 Alpha 垂直切片顺序、实现前置条件及验收关注点。

## 3. Non-goals

- 不修改 `Idevance/ai-pm` 源码，不创建代码分支/PR，不写 API/DTO 实现。
- 不创建或修改数据库 migration、schema、索引、测试或配置。
- 不启动运行时探针、部署、发布或服务身份/凭据操作。
- 不重开 DEV-TASK-101–110 已确认的领域决策。
- 不把 Candidate Intake 设计扩展成通用 workflow；不设计 CUT 生命周期或 Cognition 消费端。

## 4. Normative inputs

1. HCI-01 baseline V0.1，尤其 §2.1–2.14、AC-35–37。
2. DEV-TASK-101：Goal-chat 是 AI-PM 内部独立领域模块，不是独立微服务。
3. DEV-TASK-102–104 / Candidate Intake Protocol Draft 0.2.7：进程内调用、真人授权、精确 OwnerScope、Receipt 幂等和原子审计。
4. DEV-TASK-106–110：Discussion Output 保留、Workspace、归属/生命周期、跨 Goal-chat 发现及整体一致性约束。
5. AI-PM 当前源码观察快照：`82529535f1356e0e9e5e7954f738a1336a89ca5c`。

## 5. Deliverables

- [HCI-01 Goal-chat 1.0 Alpha 实现前架构设计 V0.1](../../设计/HCI-01-Goal-chat-1.0-Alpha-实现前架构设计-V0.1.md)
- [Source audit and architecture decision record](../../../result/DEV-TASK-111/实现前架构设计与源码核验记录-2026-12-21.md)

## 6. Acceptance criteria

- AC-111-01：明确 Goal-chat 作为 AI-PM 内部独立领域模块，不复用旧 ai_conversations 领域语义。
- AC-111-02：所有关键领域对象的权威 owner、持久化职责及跨模块调用方向明确。
- AC-111-03：Subject 历史可见性与 Output 可见性分离，服务端查询/上下文组装执行同一规则。
- AC-111-04：跨 Goal-chat discover/read 必须通过权威授权；已完成 OwnerScope→Product/Project 权威可见性映射，查询级强制执行与安全测试列为实现验收要求。
- AC-111-05：Candidate Handoff 只进入 AI-PM Candidate Intake；Receipt/CUT/Task 权威仍属于 AI-PM Core。
- AC-111-06：实现顺序以最小垂直切片组织，未引入不必要服务、crate、框架或工作流。
- AC-111-07：清楚列出物理 schema、索引、并发/事务细节等仍需实现设计确认的事项；本文不被误读为 schema/API freeze。

## 7. Authorization boundary

授权仅覆盖本 Task §2 所列只读核验和文档工作。即使设计交付完成，也不授权 AI-PM / Goal-chat 代码、migration、schema、API、DTO、测试、PR、merge、release 或 deployment。实现必须另立 Task 并取得明确授权。

## 8. Status log

| Date | From → To | Reason / evidence |
|---|---|---|
| 2026-12-21 | Proposed → In Progress | Owner “go”；开始 HCI-01 实现前架构设计；源码只读、文档范围。 |\n| 2026-12-21 | In Progress → In Progress | 追加核验 ai-pm-worker、ConversationReplyWorker、Team LLM 与 context 模块；确认旧 Conversation worker 不可直接复用，G-4 收窄为 Execution 模式选择；G-2 权威授权映射仍未证明。 |
| 2026-12-21 | In Progress → In Progress | 后续 G-2 源码核验已关闭 OwnerScope→Product/Project 映射；G-4 已选择 durable background Execution；整体一致性检查 PASS WITH CONDITIONS。前一条中的“G-2 仍未证明”是当时状态，已被 §9–11 后续决策取代。 |


## 9. G-2 follow-up decision — 2026-12-21

- **Architecture mapping: CLOSED.** Product OwnerScope maps to Product owning-Team active-human read access; Project OwnerScope maps to the existing Project visibility predicate. Product Owner/Member is not read ACL.
- Discovery and detail reads must enforce source OwnerScope authorization and Public Output eligibility in the database query; detail reads re-check authorization. No LLM-side post-filter or persistent grant from OutputReference.
- Public Output is the retained Output artifact boundary; unretained Subject working cognition/private discussion context is excluded. Draft/Confirmed remains maturity, not privacy. No new visibility enum or ACL.
- Remaining implementation proof: query-level enforcement, tenant/deleted-resource/channel asymmetry, DB-error fail-closed and non-disclosure tests. This does not authorize implementation.


## 10. G-4 Execution mode decision — 2026-12-21

- **Architecture recommendation: durable background Execution for Alpha**, hosted as one Goal-chat-specific loop inside the existing `ai-pm-worker`; no new worker binary, generic job framework, broker or second job entity.
- Reason: accepted work should continue across Subject switching, navigation, refresh and network loss. Request-bound execution can pin SourceSubject but remains coupled to the HTTP request lifetime.
- Minimal flow: API atomically accepts user Message + queued Execution with immutable source IDs; returns Execution identity; worker claims/reclaims Execution; worker context is built only from persisted SourceSubject/SourceMessage; final reply append + Completed is atomic; terminal writes are fenced.
- Reuse is limited to existing worker process composition, claim/reclaim pattern, Team LLM catalog resolution and HTTP adapter patterns. Legacy `ConversationReplyWorker` and its `ai_conversations` semantics are not reused.
- **Current-source correction:** existing `job_queue::claim` is a useful atomic lease-claim pattern, but its `complete` / `fail` updates are keyed by Job ID only and do not check lease owner / claim generation. Goal-chat must implement claim-generation/token fencing on every worker-owned transition; do not copy those completion/failure functions as-is.
- **Provider call semantics:** guarantee at-most-one persisted final team reply, not exactly-once provider invocation/billing. A crash after provider success but before DB commit may cause another provider call. Retry policy must classify this uncertain window.
- **Timeout/lease:** use the resolved provider's actual whole-request timeout and either prove it fits the lease or renew the lease using a fenced heartbeat. Do not assume the current worker's one-hour lease is universally safe.
- Goal-chat worker activation must be explicitly gated and off by default to prevent accidental billable calls.
- G-4 status: **Architecture decision CLOSED WITH IMPLEMENTATION PREFLIGHT**.
- Remaining implementation preflight: claim-generation fencing, provider timeout vs lease/renewal, retry classification and uncertain post-call crash window, final append uniqueness/atomicity, cancellation fencing, and Goal-chat model role key.
- Authorization remains bounded to read-only source inspection and dev-ai-om documentation. No AI-PM code/schema/API/test/runtime changes or implementation authorization.


## 11. Overall architecture consistency review — 2026-12-21

The architecture document was reconciled after the G-2 and G-4 follow-ups. Earlier open-status text in §§6, 9 and 12 is superseded by the final decisions in §§13 and 14; the current status is:

| Gate | Architecture status | Remaining implementation proof |
|---|---|---|
| G-1 OwnerScope authorization | Mapping principles established; entry-by-entry review remains | Verify every Goal-chat read/write command/query against trusted principal and exact OwnerScope |
| G-2 cross-Goal-chat Output discover/read | **Architecture mapping CLOSED** | Query-level authorization before discovery; detail re-check; tenant/deleted-resource/channel/error/non-disclosure tests |
| G-3 physical persistence | **Not frozen by design** | Table/FK/tenant composite constraints/indexes/sequence and final-reply uniqueness in implementation design |
| G-4 Execution runtime | **Architecture decision CLOSED: durable background Execution** | Claim-generation fencing; timeout/lease; retry/crash window; cancellation; model role key; dedicated off-by-default worker gate |
| G-5 Output provenance | **Logical rule established; physical constraints open** | Same-GoalChat source binding and source visibility constraints; provenance preserved on edit |
| G-6 Candidate Handoff | **Ownership and transaction boundary CLOSED** | Verify stable handoff identity, content binding, Receipt idempotency/conflict and atomic audit in implementation |

Consistency conclusions:
1. The Goal-chat domain owns discussion/Output/Execution state; Candidate Intake owns Receipt; AI-PM Core owns CUT and Task. No duplicate authority is introduced.
2. Message visibility is Subject-fork based; Output visibility is a separate retained-artifact rule. Neither can be inferred from the other.
3. API acceptance binds Message and Execution atomically; durable worker context is pinned to persisted source IDs; final reply and Completed are atomic and fenced.
4. Handoff crosses application-module transaction boundaries through Candidate Intake and Receipt idempotency; no distributed/cross-domain transaction is required.
5. Vertical-slice order remains: aggregate + persistence → Message/Subject → Execution → Workspace/Goal → Outputs → authorized cross-context discovery → Candidate Handoff. G-3 physical design must precede the relevant migrations; G-2 query enforcement precedes cross-context discovery; G-4 runtime preflight precedes Execution worker activation.

This is a documentation consistency review, not an independent adversarial review or implementation acceptance. Task remains **In Progress — architecture candidate delivered; review/acceptance pending**. No AI-PM implementation is authorized.
