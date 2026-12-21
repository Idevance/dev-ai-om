# DEV-TASK-115 — HCI-01 Goal-chat 1.0 Alpha 实现

- Task ID: `DEV-TASK-115`
- Type: **IMPLEMENTATION + MIGRATION + API + WORKER + TESTS + VALIDATION**
- Status: **In Progress — Authorized**
- Design baseline: [HCI-01 Goal-chat 1.0 Alpha 实现准备设计 V0.2](../设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md)
- Design review: [DEV-TASK-114 V0.2 独立复审](../../../result/DEV-TASK-114/独立复审-V0.2-2026-12-21.md) — PASS WITH CONDITIONS
- Owner disposition: V0.2 **ACCEPTED WITH CONDITIONS** (2026-12-21)
- Implementation repository: `Idevance/ai-pm`
- Governance repository: `Idevance/dev-ai-om`
- Preflight observation (historical): AI-PM default-branch HEAD `82529535f1356e0e9e5e7954f738a1336a89ca5c` (2026-12-21); current exact baseline is recorded in §8 below.
- Authorization: **AUTHORIZED — Owner explicit confirmation of DEV-TASK-115 implementation Task Candidate (2026-12-21)**. Scope: execute S0–S5 within this Task's boundaries, including AI-PM source/migration/API/DTO/Worker implementation and tests. This does not authorize production/shared database migration execution, Worker runtime activation, provider calls/costs, Candidate Intake receiver implementation, PR merge, release or deployment.
- Last Updated: `2026-12-21`
- Execution Links: [AI-PM branch `feat/dev-task-115-goal-chat-alpha`](https://github.com/Idevance/ai-pm/tree/feat/dev-task-115-goal-chat-alpha), created from `master@82529535f1356e0e9e7954f738a1336a89ca5c`; no source commit yet. [S0 physical contract candidate V0.3](../../../result/DEV-TASK-115/S0-物理契约候选-V0.3.md); [V0.3 source-alignment review](../../../result/DEV-TASK-115/S0-物理契约候选源码对照复核-V0.3.md) — SOURCE ALIGNMENT PARTIAL; NOT READY FOR DDL/API FREEZE. [API/DTO contract candidate](../../../result/DEV-TASK-115/S0-API-DTO契约候选-V0.1.md) — candidate only, not frozen. [PostgreSQL DDL candidate](../../../result/DEV-TASK-115/S0-postgresql-ddl-candidate-V0.1.sql) — draft only, not executed.

## 1. Objective

在 AI-PM 现有单体应用/Worker 架构内，以最小垂直切片交付 Goal-chat 1.0 Alpha。严格落实 V0.2 设计和独立复审条件；不创建独立微服务、crate、worker binary、通用 Job/Workflow 框架或第二套 job entity。

本 Task 已由 Owner 明确授权启动实施。可按 S0–S5 范围创建 AI-PM 实现分支并修改实现代码；所有 Mandatory implementation gates 与独立的运行时/接收端/合并发布门槛仍然有效。

## 2. Scope

### S0 — Implementation baseline and exact contract

- 在实施授权后重新核验 AI-PM 默认分支 HEAD、migration ledger、实际 migration 目录、SQLx 状态/约定、相关 authz/Project/Product/Worker/LLM/HTTP adapter 文件。
- 将 V0.2 的逻辑约束转成精确 PostgreSQL DDL、API/DTO 契约、事务边界和状态转换表。
- 对每项 V0.2 条件记录实现位置、测试证据和独立审查证据。
- 任何与 V0.2 或已确认 HCI-01 语义冲突的发现均停止并提交 Owner 决策；不得自行弱化约束。

### S1 — Goal-chat persistence and domain foundation

- 新增独立 `goal_chat` schema 与最小领域表：GoalChat、Goal、MainConversation、Subject、Message、Execution、ContextManifest、Output、OutputSource、Handoff。
- 实现 tenant composite anchors/FKs、同域复合 FK、OwnerScope Project/Product XOR、current_subject 同域复合 FK、Root/MainConversation 初始化完整性。
- 实现 Message sequence 唯一性、用户 submission idempotency 部分唯一索引、source Message→Execution 唯一性、Execution→team reply 唯一性。
- 精确确定 migration 编号/顺序；不得依据旧 ledger 推测编号。

### S2 — Goal-chat commands, queries and authorization

- 实现创建 Goal-chat（原子创建唯一 MainConversation + Root Subject + current_subject）。
- 实现 Goal 的增改与 Pending/Confirmed 规则；LLM 建议不得替代用户确认。
- 实现 Subject/Message 读写、追加、幂等 replay 和 conflict。
- 每个入口按可信 principal、auth_mode、tenant、精确 OwnerScope 重新授权；不新增 Goal-chat ACL/membership。
- Cross-Goal-chat Output discovery 在查询层先授权过滤和 retained eligibility；详情读取重新授权；失败关闭且不泄露受限对象存在性。

### S3 — Durable Execution Worker

- 在现有 `ai-pm-worker` 进程增加独立 Goal-chat loop，activation gate 独立且默认关闭；不新增 binary。
- 实现候选 ID 预扫描、GoalChat→Execution 锁序、SKIP LOCKED、状态/lease recheck、claim_generation + token-hash fencing。
- 实现 heartbeat、lease expiry/reclaim、retry 分类、failure、cancellation、finalize。
- final team reply 与 Execution Completed 同事务；只保证 at-most-one persisted final reply，不声称 provider invocation/billing exactly-once。
- Provider timeout 与 lease/heartbeat 协调；所有 worker-owned write 验证 generation/token/state/lease。

### S4 — Output provenance and Candidate Handoff

- 实现 retained Output、source Subject/Message provenance、source lineage 可见性校验和内容编辑时 provenance 保留。
- 实现 Goal-chat 侧稳定 handoff identity 与不可变提交快照。
- Candidate Intake 接收侧只按已获 Owner 接受并激活的协议实现；当前 Protocol Draft 0.2.7 未激活/未 implementation-ready，不能因本 Task 自动纳入或实现。若无已批准接收契约，Handoff 仅完成 Goal-chat 侧持久化/边界，不实现接收端，另行登记 Task。

### S5 — Verification and independent review

- 单元/集成/数据库测试覆盖 DDL constraints、tenant isolation、GoalChat 初始化、sequence/idempotency、unknown commit replay、fingerprint mismatch、缺失 Execution fail-closed。
- Worker/数据事务并发与故障测试覆盖 claim/claim、claim/cancel、claim/finalize、lease expiry/reclaim、stale worker fencing、final reply uniqueness。权限撤销、principal deactivation、OwnerScope lifecycle/ownership 变化与在途请求之间的权限并发不在 Alpha 范围内。
- 授权测试覆盖 TrustedHuman/ExplicitGrant、Project/Product OwnerScope、deleted/tenant mismatch/unsupported channel/DB error、discovery/detail recheck/non-disclosure。测试验证请求处理时的授权结果；不覆盖撤权/停用/Product 生命周期变化与在途请求之间的竞态。
- provenance/handoff 测试覆盖 lineage、retained eligibility、edit preservation、Receipt binding/duplicate/conflict（仅在接收端另获授权后）。
- CI Debug/Release 及平台要求的完整门禁通过；独立审查针对精确 HEAD 进行，不由实现作者自审替代。

## 3. Non-goals

- 不创建微服务、crate、worker binary、generic job framework、broker、workflow engine、outbox 或第二套 job entity。
- 不复用旧 `ai_conversations` 领域语义或退役的旧 intake/Kb/Pc/ProjC 模型。
- 不新增 Goal-chat ACL、membership、sharing grant 或全局知识库。
- 不宣称 exactly-once provider invocation/billing。
- 不把 Candidate Intake Protocol Draft 0.2.7 视为已批准实现契约。
- 不在本 Task 中自动授权 PR merge、release、deployment、生产 migration 或 provider 计费验证。

## 4. Mandatory implementation gates

1. **Owner activation gate — SATISFIED (2026-12-21)**：Owner 已确认经 LLM 概括的 DEV-TASK-115 实施 Task Candidate；本 Task 已转为 In Progress / Authorized。V0.2 design acceptance 与本次实施授权分别记录。
2. **Exact baseline gate**：授权后重新核验 AI-PM HEAD、migration ledger、实际 migration 文件、SQLx 约定与相关源码；本登记时的 HEAD 仅为观察值。
3. **Physical contract gate — SATISFIED FOR IMPLEMENTATION START**：S0 V0.3 physical semantics + API/DTO V0.1 are frozen as the Alpha implementation baseline. DDL must be validated by PostgreSQL 16 migration integration tests and JCS by locked compile/vector tests during implementation; these are implementation acceptance checks, not pre-write design gates.
4. **Candidate Intake gate**：接收端实现需单独确认 Candidate Intake protocol 的 Owner acceptance、implementation readiness 与跨模块事务/audit 证据。
5. **Worker activation gate**：Goal-chat Worker 默认关闭；启用运行时 gate、接入真实 provider 或产生费用需单独明确授权。
6. **Review/merge/release gate**：精确 HEAD 独立审查 PASS，Owner acceptance、merge、release/deploy 均为独立决策，不因代码完成自动发生。

## 5. Acceptance criteria

- [ ] AC-115-01：所有持久化对象与同域/tenant FK、OwnerScope XOR、初始化完整性由精确 DDL 实现并验证。
- [ ] AC-115-02：Goal CRUD/确认语义与 HCI-01 baseline/V0.2 一致；用户确认是唯一确认权威。
- [ ] AC-115-03：Message append 原子创建 Execution；submission idempotency、fingerprint 绑定、冲突与未知 commit replay 正确。
- [ ] AC-115-04：每个 API/query 入口实施可信 principal + exact OwnerScope 授权；查询层 discovery 过滤、detail recheck 和 fail-closed/non-disclosure 完整。
- [ ] AC-115-05：Worker claim/lifecycle 锁序、generation/token/lease fencing、heartbeat/reclaim/retry/cancel/finalize 正确；旧 Worker stale write 被拒绝。
- [ ] AC-115-06：final reply 与 Completed 原子提交，持久化最终回复至多一条。
- [ ] AC-115-07：Output provenance/lineage/retained eligibility/edit preservation 正确。
- [ ] AC-115-08：Handoff 仅实现已批准的发送侧契约；未批准的 Candidate Intake 接收端不被隐式实现。
- [ ] AC-115-09：所有 targeted concurrency/fault/authz/provenance tests 与完整 CI 门禁通过，证据对应精确 HEAD。
- [ ] AC-115-10：独立精确 HEAD review PASS；所有 P1/P2 findings 关闭；Owner 单独接受实现结果。
- [ ] AC-115-11：默认关闭 Worker gate；无未授权 provider 调用、数据库副作用、merge/release/deployment。

## 6. Risks and stop conditions

- Migration ledger/SQLx state may change; recheck latest master and the full migrations directory immediately before assigning the migration number.
- Fingerprint uses the frozen RFC 8785/JCS envelope in S0 V0.3; lock a compatible Rust crate version, compile and run official RFC 8785 vectors plus project golden tests during implementation.
- PostgreSQL composite FKs, deferred initialization constraints, partial unique indexes and application transactions must be proven by PostgreSQL 16 migration/DB integration tests during S1.
- Worker lock order 在真实 SQL/事务隔离下可能暴露死锁或饥饿；不得仅以伪代码视为验证通过。
- Provider 成功但 DB final commit 未知的窗口无法保证 exactly-once 调用；必须保留不确定性与成本边界。
- Candidate Intake protocol 当前未激活；不可跨模块假定已有 Receipt 实现。
- 任何需要改变领域所有权、可见性、Goal 语义或 HCI-01 已接受行为的情况，立即停止并请求 Owner 决策。



## 6.1 Owner decision — permission concurrency excluded

Owner explicitly decided that DEV-TASK-115 1.0 Alpha does not need to handle concurrency between permission-state changes and in-flight Goal-chat requests. Therefore:
- No OwnerScope/principal/membership authorization locks or strict authorization ordering.
- No membership revoke-vs-write, principal deactivation-vs-request, or Product lifecycle-vs-request race tests.
- Each request performs ordinary request-time principal and OwnerScope authorization checks.
- A request that already passed its authorization check may finish if permissions or OwnerScope state change concurrently.
- This exclusion does not remove ordinary database transaction integrity or Worker claim/lease correctness. Worker/data concurrency tests remain in scope.

This is an explicit Alpha simplification, not an unresolved blocker. Revisit only if Owner changes this decision.

## 7. Authorization boundary

**当前授权：Owner 已授权 DEV-TASK-115 实施（2026-12-21）。**

允许的实施动作：
- 重新核验 AI-PM 当前 HEAD、migration ledger、SQLx 与相关源码；
- 创建 AI-PM 实现分支并实施本 Task S0–S5 范围内的源码、migration、schema、API/DTO、Worker loop（默认关闭）与测试；
- 在隔离/测试环境执行必要的 migration 与数据库/并发/故障验证；
- 在 `dev-ai-om` 更新 Task、设计实现映射和证据归档。

仍需单独授权或满足独立门槛：
- 生产/共享数据库 migration 或任何生产数据写入；
- Goal-chat Worker runtime activation、真实 provider 调用或产生费用；
- Candidate Intake 接收端实现（需已批准协议及独立 Task/授权）；
- PR merge、release、deployment。

## 8. Preflight observation — 2026-12-21

- AI-PM latest default-branch commit search returned `82529535f1356e0e9e5e7954f738a1336a89ca5c` (commit message: merge #80; timestamp 2026-12-20).
- This matches the exact source baseline recorded by DEV-TASK-114 and its source audit. No newer commit was observed at preflight.
- Branch search for `goal-chat` returned no matching branch in `Idevance/ai-pm`.
- DEV-TASK-115 and DEV-TASK-116 searches in `Idevance/dev-ai-om` returned no matches; DEV-TASK-115 is available for this registration.
- This is a read-only metadata preflight only. It does not verify current migration runtime state, compile compatibility, SQL correctness, DB behavior or test status.

## 9. Execution log

- 2026-12-21: Created as **Proposed / Not Authorized** after Owner accepted V0.2 with conditions. No AI-PM implementation action performed.
- 2026-12-21: **Owner activated DEV-TASK-115 — In Progress / Authorized.** Owner confirmed the Goal-chat 1.0 Alpha implementation Task Candidate after LLM summary. Authorization covers S0–S5 implementation scope (AI-PM source/migrations/schema/API/DTO/Worker implementation and tests) under this Task's boundaries. Production/shared DB migration execution, Worker runtime activation/provider calls, Candidate Intake receiver, merge, release and deployment remain separately gated.
- 2026-12-21: **Implementation preflight refreshed.** AI-PM `master@82529535f1356e0e9e5e7954f738a1336a89ca5c`; migration ledger blob `9b235f3b4b108d50b43bac982d1d11f4cb5d3a86`; latest observed migration `0075_team_device_credential.sql` blob `5efc652094ae6dbf4490b526738de8f06376e801`; no `0076_` match returned by code search. Created branch `feat/dev-task-115-goal-chat-alpha` from the exact HEAD.
- 2026-12-21: S0 V0.1/V0.2 candidates and reviews recorded as historical design evidence. Owner explicitly excluded permission-state TOCTOU/concurrency from Alpha; this is not a blocker. V0.3 source-alignment review partially verified OwnerScope and Worker retry defaults; JCS dependency, executable PostgreSQL DDL, API/DTO mapping and Output lineage remain open. No AI-PM source or migration change committed.
