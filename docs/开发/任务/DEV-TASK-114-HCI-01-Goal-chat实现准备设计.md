# DEV-TASK-114 — HCI-01 Goal-chat 1.0 Alpha 实现准备设计

- Task ID: `DEV-TASK-114`
- Goal: HCI-01 Goal-chat 1.0 Alpha
- Type: **DISCOVERY + SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION**
- Status: **In Review — V0.2 Owner Accepted With Conditions; implementation separately gated**
- Authorization: **Authorized — Owner “go” 2026-12-21；仅限 AI-PM 只读源码/迁移约定核验与 dev-ai-om 实现准备设计文档**
- Last Updated: 2026-12-21
- Owner disposition: **Design V0.2 accepted with conditions** (Owner message “go”, 2026-12-21); V0.1 independent review **FAIL WITH CONDITIONS**; V0.2 independent re-review **PASS WITH CONDITIONS**; implementation authorization remains separate and has not been granted.
- Owner: AI-PM / Goal-chat Owner；协调角色 Team Lead
- Repositories: `Idevance/ai-pm`（只读源码与迁移核验）；`Idevance/dev-ai-om`（任务/设计文档）
- Execution Links: None — design preparation only; no code branch or PR
- Result Directory: `result/DEV-TASK-114/` — create when durable design/audit artifacts are delivered
- Related: DEV-TASK-111；HCI-01 Goal-chat 1.0 Alpha；DEV-TASK-093；Candidate Intake Protocol Draft 0.2.7
- Source baseline: AI-PM current default-branch latest commit verified 2026-12-21 as `82529535f1356e0e9e5e7954f738a1336a89ca5c`, identical to DEV-TASK-111 observation; file-level blob SHAs recorded in the DEV-TASK-114 source audit.

## 1. Objective

在 DEV-TASK-111 的架构边界和 G-1…G-6 决策基础上，完成 Goal-chat 1.0 Alpha 的实现准备设计：把仍未冻结的物理持久化、Output provenance、durable Execution 状态机/并发保护及 Candidate Handoff 契约收敛为最小、可审查、可分阶段实现的设计候选，并补齐 G-1/G-2 实现验收矩阵。

目标是为后续独立实现 Task 提供清晰输入；本 Task 不实施这些设计。

## 2. Scope

1. **G-3 — Physical persistence design**
   - 核验 AI-PM 现有 PostgreSQL migration、命名、tenant/FK/index、事务和唯一约束惯例。
   - 为 GoalChat、Subject、Message、Execution、Output、CandidatePackage 等 Alpha 所需持久化对象提出最小表/列/主外键设计。
   - 明确 tenant composite constraints、同一 GoalChat 内关联约束、消息序号/并发追加策略、Execution 状态与 claim generation、最终 team reply 唯一性、必要索引及 migration 顺序。
   - 标明数据库可表达的约束与只能由应用事务保证的约束；不创建 migration。

2. **G-5 — Output provenance physical constraints**
   - 明确 Output 的源 GoalChat / Subject / Message 关联及跨租户防护。
   - 设计 source visibility / retention eligibility 的验证边界。
   - 明确 Output 编辑时 provenance 保留、不可变来源字段和允许变更字段。
   - 避免把 Subject Message 可见性等同于 retained Output 可发现性。

3. **G-4 — Durable Execution implementation preflight**
   - 给出最小 Execution 状态机、合法转换和终态。
   - 设计 claim generation/token fencing，覆盖 claim、heartbeat/renewal、completion、failure、cancellation interaction；旧 Worker 的 stale write 必须被拒绝。
   - 对齐 provider whole-request timeout 与 lease/heartbeat。
   - 定义 retry 分类，尤其 provider 已成功但 DB final commit 前崩溃的不确定窗口；保证 at-most-one persisted final reply，不宣称 exactly-once provider invocation/billing。
   - 明确取消语义、模型 orchestration role key、独立且默认关闭的 Goal-chat worker activation gate。
   - 只复核既有 worker/job-queue/LLM/HTTP adapter 模式，不复制其未 fencing 的 completion/failure 语义。

4. **G-6 — Candidate Handoff acceptance contract**
   - 明确 stable handoff identity、CandidatePackage content binding/version/hash 的最小规则。
   - 明确 Candidate Intake Receipt idempotency key、重复请求、内容冲突和 Receipt 已存在时的处理。
   - 明确跨模块调用边界、单模块事务责任及 atomic audit 证据；不引入跨域分布式事务。
   - 保持 Candidate Intake 拥有 Receipt、AI-PM Core 拥有 CUT/Task 的权威边界。

5. **G-1/G-2 implementation acceptance matrix**
   - 列出每个 Goal-chat read/write command/query 的 trusted principal + exact OwnerScope 授权检查要求。
   - 列出 cross-Goal-chat discovery 与 detail re-read 的授权前置、Public Output eligibility、tenant/deleted-resource/channel/error fail-closed 与 non-disclosure 场景。
   - 将正常、拒绝、边界、并发和数据库错误场景映射到可验证的验收条件；仅设计矩阵，不新增或运行测试。

6. 给出依赖顺序、实现切片建议、未决事项和需要 Owner 决策的项目；保持 HCI-01 Alpha 的最小范围。

## 3. Non-goals

- 不修改 `Idevance/ai-pm` 的任何源码、migration、schema、API/DTO、测试、配置或运行时行为。
- 不创建数据库、执行 migration、修改共享/生产数据或运行会产生副作用的探针。
- 不创建代码分支、PR，不提交实现代码，不运行或声称通过实现测试。
- 不激活/启动 Goal-chat Worker，不调用模型，不产生 provider 费用。
- 不实现 Goal-chat，不实现 Candidate Intake，不改变 CUT/Task 生命周期。
- 不新建微服务、worker binary、generic job framework、broker、通用 workflow 或额外持久化 job entity。
- 不把本 Task 的设计交付视为 schema/API freeze、实现授权或实现验收。

## 4. Inputs and constraints

1. DEV-TASK-111 架构设计：`docs/设计/HCI-01-Goal-chat-1.0-Alpha-实现前架构设计-V0.1.md`。
2. DEV-TASK-111 源码核验记录：`result/DEV-TASK-111/实现前架构设计与源码核验记录-2026-12-21.md`。
3. HCI-01 baseline V0.1、DEV-TASK-093 及 DEV-TASK-101–110 已确认的领域边界。
4. Candidate Intake Protocol Draft 0.2.7。
5. 当前 AI-PM 源码与 migration 约定；所有具体结论必须记录核验时的 branch/ref、repository HEAD、文件路径及 blob SHA。若当前源与 DEV-TASK-111 观察快照不同，明确说明差异及其对设计的影响。
6. Alpha 优先：采用现有基础设施和惯例，只引入满足已批准行为所必需的表、约束和状态；不为未来扩展预建框架。

## 5. Deliverables

1. [**Goal-chat 1.0 Alpha 实现准备设计 V0.1（历史审查对象）**](../../设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.1.md)。
2. [**Goal-chat 1.0 Alpha 实现准备设计 V0.2（修订候选，待复审）**](../../设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md)：补齐 Goal 持久化、Message submit idempotency、Worker claim 锁序、current_subject 同域 FK/初始化保证及审批状态。
3. [**AI-PM 源码与 migration 约定核验记录**](../../../result/DEV-TASK-114/实现准备设计与源码核验记录-2026-12-21.md)：精确源版本、文件级 SHA、适用惯例、证据和未知项。
4. [**Independent adversarial review V0.1**](../../../result/DEV-TASK-114/独立对抗性审查-2026-12-21.md)：FAIL WITH CONDITIONS；3 项 P1、2 项 P2。
5. [**Independent re-review V0.2**](../../../result/DEV-TASK-114/独立复审-V0.2-2026-12-21.md)：PASS WITH CONDITIONS；F-114-01…05 在设计/治理文档层面关闭，等待 Owner 对 V0.2 作出处置。
6. [**Evidence archive index**](../../../result/DEV-TASK-114/README.md)。
7. 更新本 Task 与 Task Register / Status Board 的交付链接和状态。

## 6. Verification baseline

- **Source baseline**：`Idevance/ai-pm`；先读取当前默认分支 HEAD，再针对 migration、领域持久化、tenant/FK、worker、job queue、LLM catalog、HTTP adapter、Candidate Intake / Receipt 相关实现逐项记录 blob SHA。DEV-TASK-111 的观察快照仅作比较基线。
- **Design baseline**：DEV-TASK-111 §9–11 的 G-1…G-6 当前状态与约束；如发现冲突，先记录并解释，不自行改变 Owner 已确认的领域决策。
- **Behavior/contract invariants**：
  - Goal-chat 是 AI-PM 内部领域模块；不复用旧 `ai_conversations` 领域语义。
  - Message 与 queued Execution 原子接受；worker 上下文由持久化 source IDs 固定。
  - durable Execution worker 位于现有 `ai-pm-worker` 进程，专属 loop，activation 独立且默认关闭。
  - 所有 worker-owned transition 使用 claim-generation/token fencing。
  - final reply append 与 Execution Completed 原子提交；只保证 at-most-one persisted final reply。
  - Subject Message visibility 与 retained Output eligibility 分离。
  - G-2 discovery 先在查询层授权和 eligibility 过滤；detail read 重新授权；失败关闭且不泄露存在性。
  - Candidate Intake 拥有 Receipt；AI-PM Core 拥有 CUT/Task；不引入跨域分布式事务。
- **Coverage matrix**：必须覆盖 schema integrity / tenant isolation / sequence concurrency / duplicate final reply / stale worker fencing / lease expiry / timeout / retry uncertainty / cancellation / provenance preservation / handoff idempotency and conflict / OwnerScope authorization / cross-context non-disclosure。每项标注数据库约束、应用事务规则、后续实现测试或 N/A 理由。
- **Exit criteria**：设计内部一致、引用精确、关键状态/约束可检验、未决决策显式列出；不存在把设计推断伪装成源码事实的情况。
- **Provenance**：所有源码事实附仓库、ref/HEAD、路径、blob SHA 和核验日期；设计建议与已确认事实明确区分。

本 Task 不执行构建、测试、migration 或运行时验证；这些属于后续实现/验证 Task。

## 7. Acceptance criteria

- [ ] AC-114-01：G-3 最小物理模型明确到表/列职责、PK/FK、tenant composite constraints、唯一约束、索引及 migration 顺序；数据库与应用层保证边界清楚。
- [ ] AC-114-02：G-5 provenance 的 source binding、tenant/GoalChat 一致性、source visibility/retention eligibility、edit preservation 规则可检验。
- [ ] AC-114-03：G-4 状态机、claim-generation fencing、heartbeat/lease/timeout、retry/crash uncertainty、cancellation、model role key 和默认关闭 gate 完整且无 stale-write 缺口。
- [ ] AC-114-04：G-6 stable identity、content binding、Receipt 幂等/冲突、事务与 audit 责任边界明确。
- [ ] AC-114-05：G-1/G-2 覆盖授权入口、tenant/deleted-resource/channel/error fail-closed、detail re-check 和 non-disclosure 的验收矩阵完整。
- [ ] AC-114-06：设计与 DEV-TASK-111 / HCI-01 baseline / Candidate Intake 既有决策一致；任何冲突、假设和 Owner decision required 项明确标记。
- [ ] AC-114-07：保持 Alpha 最小实现，不新增服务、通用框架、broker 或第二套 job entity。
- [ ] AC-114-08：所有源码事实具有可复核的精确版本和文件级证据；设计文档不宣称 schema/API freeze。
- [ ] Evidence is linked to exact documents, source refs and blob SHAs.
- [ ] Residual unknowns, limitations and follow-up implementation gates are explicit.

## 8. Dependencies and risks

- Dependencies: DEV-TASK-111 architecture candidate; HCI-01 baseline V0.1; Candidate Intake Protocol Draft 0.2.7.
- Risks:
  - AI-PM mainline may have moved since DEV-TASK-111; stale source assumptions must not be carried forward.
  - Existing persistence patterns may not provide tenant-composite or claim-fencing guarantees required by Goal-chat; do not infer guarantees from naming or nearby code.
  - Provider invocation cannot be made exactly-once by a local DB transaction; retry/billing uncertainty must remain explicit.
  - Candidate Intake idempotency/content binding must match its current contract rather than invent a parallel receipt protocol.
  - Scope creep into generic infrastructure would delay Alpha and violate the established architecture boundary.

## 9. Authorization boundary

- **Authorized actions**:
  - Read-only inspection of `Idevance/ai-pm` source, migrations, tests and repository documentation.
  - Create/update design, source-audit and task-governance documents in `Idevance/dev-ai-om`.
  - Create a result index and archive the design/audit report under `result/DEV-TASK-114/`.
- **Prohibited actions**:
  - Any write to `Idevance/ai-pm`; source/schema/API/DTO/test/config/migration changes.
  - Runtime execution that starts Goal-chat work, calls a model/provider, mutates data or incurs provider cost.
  - Branch/commit/PR creation in AI-PM; merge, release, deployment or production/shared DB operation.
  - Treating this design as authorization for a subsequent implementation Task.
- **Authorization source**: Owner “go” in the conversation on 2026-12-21, scoped to the previously proposed independent implementation-preparation design Task.
- **Stop conditions**: missing/contradictory source contract; need to change accepted domain ownership or visibility semantics; requirement for new service/framework/job system; any operation that would modify AI-PM or incur runtime/provider cost. Record the issue and request Owner decision rather than expanding scope.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-21 | Coordinating assistant | Registered and activated bounded design-preparation Task after Owner “go”; no AI-PM implementation actions | Task registration commit `dbafad91a13ac1a3b6876d056661168070891768` |
| 2026-12-21 | Coordinating assistant | Re-verified current AI-PM default-branch latest commit; completed G-3/G-5/G-4/G-6 source and contract audit; delivered design candidate and evidence archive | [Design V0.1](../../设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.1.md); [source audit](../../../result/DEV-TASK-114/实现准备设计与源码核验记录-2026-12-21.md); [archive](../../../result/DEV-TASK-114/README.md)

## 11. Status log

Append-only.

- 2026-12-21: Created as **In Progress / Authorized**. Owner “go” authorizes the bounded read-only source/migration audit and dev-ai-om design/documentation scope only; implementation remains separately gated.
- 2026-12-21: **In Review / Authorized** — source audit and V0.1 design candidate delivered; all deliverables linked; Owner accepted the design candidate with conditions. Independent adversarial review and closure of residual conditions remain pending. No AI-PM implementation or runtime action performed.
- 2026-12-21: **Owner acceptance recorded** — Owner “接受” applies to the V0.1 design candidate only, with the previously stated conditions; it does not constitute independent-review PASS, schema/API freeze, implementation Task activation, or authorization for AI-PM code/schema/API/test/runtime changes, PR, merge, release or deployment.
- 2026-12-21: **Independent adversarial review FAIL WITH CONDITIONS** — 3 P1 blockers (Goal persistence omitted; Message submit idempotency identity unspecified; Execution claim/lifecycle lock order not executable/closed) and 2 P2 issues (current_subject_id same-domain FK/cardinality guarantee; stale Owner-acceptance status in design document). Review report: [独立对抗性审查](../../../result/DEV-TASK-114/独立对抗性审查-2026-12-21.md). V0.1 must be retained as history and remediated in V0.2 before re-review; no implementation authorized.

## 12. Completion / closure

Do not mark **Completed** until AC-114-01…08 are satisfied, all findings in the independent adversarial review are closed and re-reviewed, and all acceptance conditions are dispositioned. Owner acceptance of the design candidate does not by itself close this Task. A completed design-preparation Task does not authorize implementation, schema/API freeze, tests, PR, merge, release or deployment.

- 2026-12-21: **V0.2 remediation candidate prepared** — addressed F-114-01…05 in a new document while retaining V0.1 unchanged as historical review target. V0.2 was accepted by Owner on 2026-12-21 with the independent re-review conditions; no schema/API freeze or implementation authorization. No AI-PM implementation/runtime action performed.

- 2026-12-21: **V0.2 independent re-review PASS WITH CONDITIONS** — F-114-01…05 closed in design/governance documentation. Task awaited Owner disposition; no schema/API freeze or implementation authorization.
- 2026-12-21: **Owner ACCEPTED V0.2 WITH CONDITIONS** — Owner message “go” accepts the V0.2 design candidate and the conditions recorded by the independent re-review. Status remains In Review because acceptance conditions and implementation-readiness gates are not yet discharged. This is not schema/API freeze, implementation Task activation, or authorization for AI-PM source/schema/API/test/runtime changes, PR, merge, release or deployment.
