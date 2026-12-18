# DEV-PLAN-007 — Design-First Portfolio Planning and Batch Execution V1

- Status: **Active operating plan**
- Goal: [DEV-GOAL-001 — 持续开发与完善 AI-PM](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Created: 2026-12-09
- Authority: Owner instruction in the 2026-12-09 planning session
- Scope: Idevance engineering portfolio managed through `dev-ai-om`
- This plan governs planning and orchestration. It does not silently activate Proposed Tasks or grant implementation, merge, release, deployment, production, or shared-database authority.

## 1. Operating decision

Idevance development will use a **Design Batch → Execution Batch** model.

The portfolio is designed comprehensively in `dev-ai-om` before implementation is dispatched. Work is then executed in bounded batches selected from an explicit dependency and conflict graph. We do not continuously invent the next coding task in response to whichever PR happened to finish most recently.

The intent is to reduce architecture churn, duplicated discovery, overlapping source edits, migration-number collisions, unreviewed assumptions, and documentation drift.

## 2. Authority and sources of truth

- `dev-ai-om` is authoritative for development Goals, Requirements, Plans, Work Items, Task contracts, dependencies, batch assignment, execution status, reviews, and evidence links.
- Product and architecture decisions remain authoritative in the designated AI-PM product/architecture documents and approved decision records.
- Source code and migrations are authoritative for implemented behavior.
- Tests, exact-head CI, runtime observations, and independent reviews are authoritative for verification evidence.
- A design document or Task registration is not proof of implementation.
- A Task may be executed only when its status and explicit authorization permit it. This plan does not activate inactive Tasks.

## 3. Planning lifecycle

### Phase A — Portfolio discovery

1. Refresh repository, branch, PR, migration, CI, runtime, and document baselines.
2. Read relevant product/architecture decisions and capability documents before proposing new work.
3. Separate facts, assumptions, unknowns, and decisions still required.
4. Reconcile existing Tasks and PRs; do not create duplicate Tasks for work already represented.
5. Record implementation status as one of: merged/verified, implemented but unmerged, active, proposed/inactive, blocked, superseded, or not yet designed.

### Phase B — Design batch

For each capability area, produce the necessary Requirements, architecture/design decisions, technical plan, Task contracts, and acceptance/evidence plan.

Every implementation Task must define:
- objective and measurable acceptance criteria;
- repository and exact source baseline;
- included scope and explicit non-goals;
- files/modules/schema/API/event/contract surfaces expected to change;
- dependencies and predecessor gates;
- migration ownership and numbering strategy, where relevant;
- test matrix and required exact-head evidence;
- authorization source and prohibited operations;
- implementer, integrator, and independent reviewer responsibilities;
- rollback/recovery posture and unresolved Owner decisions.

Do not create implementation Tasks while essential domain semantics or security boundaries remain unresolved. Create a bounded discovery/design Task instead.

### Phase C — Dependency and conflict review

Before dispatch, build a task graph and classify conflicts:

- **Hard dependency:** a predecessor must complete and be accepted first.
- **Shared write surface:** Tasks touch the same source module, migration sequence, API contract, or authoritative document; serialize them or assign one integration owner.
- **Read/write conflict:** a read-only audit may run alongside implementation only if it does not edit the same files or rely on a moving baseline; pin its source SHA.
- **Independent:** separate repositories or disjoint write scopes with stable contracts may execute in parallel.
- **Human gate:** architecture approval, permission/security boundary decision, merge, release, production access, destructive action, or shared database operation requires the applicable explicit Owner authorization.

A parallel batch is valid only after every pair of Tasks has been checked for shared files, shared schema/migration ownership, API/event contract overlap, and dependency edges.

### Phase D — Execution batch

1. Select only Tasks whose prerequisites are satisfied and whose authorization is active.
2. Pin source base SHAs before implementation.
3. Assign one write owner per conflict domain. Other agents may perform read-only review or work on disjoint scopes.
4. Use independent branches and PRs for independent deliverables.
5. Do not merge stacked PRs out of order or change their base semantics without explicit reconciliation.
6. Stop a Task when it encounters an out-of-scope dependency or requires an Owner decision; do not improvise authority.

### Phase E — Verification and integration

- Verify the exact final commit, not an earlier green commit.
- Separate code/test failures from infrastructure/registry/environment failures.
- Require independent review for security-sensitive, cross-tenant, authorization, migration, and shared-contract changes.
- Record unresolved findings and exact acceptance evidence.
- Merge/release/deploy only under separate applicable authorization.

### Phase F — Portfolio reconciliation

After each batch:
- update Task, Work Item, Plan, PR, branch, and evidence links;
- record actual outcomes and deviations from design;
- update capability implementation status without claiming unmerged work as shipped;
- update dependency edges and the next batch proposal;
- retire duplicate or superseded Tasks with traceability.

## 4. Current portfolio baseline and immediate batch

The following is the planning baseline from the current `dev-ai-om` Task Register and linked execution records. Revalidate exact repository heads and PR state immediately before dispatch.

### Batch 0 — Close current blockers (serial ownership, limited safe parallelism)

| Work | Current record | Mode | Gate / conflict rule |
|---|---|---|---|
| Team-wide collaboration parent implementation | DEV-TASK-038; ai-pm PR #55 (`feat/team-wide-collaboration-greenfield`) | **In Progress / authorized; implementation submitted, PR unmerged** | Preserve PR #55 history. Reconcile exact-head evidence and independent review; no merge, deployment, shared DB mutation, reset, or release under this Task. |
| Team collaboration security follow-up | DEV-TASK-030; ai-pm issue #56 and isolated branch `fix/team-collab-security-boundary-closure` based on PR #55 HEAD `f4c566b58ae984db8127e08d4e3b7b60a6552f1a` | **Ready / authorized; not yet executing** | Own only F1–F3 and V1–V2 security closure surfaces. Start after explicit execution handoff and exact-base revalidation; do not rewrite PR #55 history. No merge, deployment, shared DB mutation, reset, or release under this Task. |
| Domain Object and Outbox audit completion | DEV-TASK-027 | **In progress; audit only** | Pin source SHA; read-only against ai-pm. Finish exact source/API/event reconciliation, Outbox runtime replay/unknown-version evidence, and the remaining independent inventory review. Do not implement schema/API changes. |
| SEM Data Channel integration gate | DEV-TASK-023 / SEM PR #28 | R3 remediation/review recorded complete; integration gates remain | Keep stacked PR/base semantics. Resolve protocol Owner, wire-freeze, and merge/integration gates as separate work; do not treat R3 PASS as merge authorization. |
| Runner revocation and re-enrollment | SEM PR #35 | Draft / gated | Keep isolated. Client acceptance, independent security review, and execution-fencing boundary remain separate gates. No opportunistic edits in the Data Channel branch. |

Batch 0 currently has DEV-TASK-038's submitted parent implementation and DEV-TASK-027's pinned, read-only audit. DEV-TASK-030 is separately Ready / Authorized but has not started; it may begin only after explicit execution handoff and exact-base revalidation. Keep its follow-up branch isolated from PR #55 and its documentation writes separate from DEV-TASK-027. SEM work is independent but remains gated; do not create cross-repository coupling merely to increase concurrency.

## 5. Next design batch — prepare before broad implementation

The following design work is the next portfolio target. It is not yet an implementation authorization.

| Design package | Required result | Dependency |
|---|---|---|
| Domain Object target model closure | One reconciled model for Product, Project, Function, Goal, Requirement, Milestone, WorkPackage, Task, Evidence, Outcome, and typed relationships; explicit ownership/lifecycle/authority and cross-repository sharing boundaries | DEV-TASK-027 complete; Team security model stable |
| WorkPackage implementation readiness | Reconcile approved DEV-PLAN-002/004/005/006 versions, the current 18-table model, exact DDL/trigger contracts, service paths, migration ordering, test gates, and unresolved Owner decisions into one implementation-ready package | Domain Object target model closure; current DB/schema baseline |
| Project Cognition (ProjC) | Define bootstrap, project context/read model, intake/recovery, proposal/evidence flow, and lifecycle boundaries against the finalized Project/WorkPackage model | Domain Object target model closure; DEV-TASK-028 remains inactive until explicitly reactivated |
| Product Cognition (PC) | Define product-level cognition ownership, decision/proposal lifecycle, evidence, authority, and cross-project visibility without conflating PC with KB publication | Domain Object and Team/Product ownership baselines |
| Knowledge Base (KB) | Define Markdown/Git authority, revision lifecycle, publication approval, retrieval indexing, evidence provenance, and KB-to-PC/ProjC boundaries | Existing KB audit and approved retrieval contract; no duplicate content authority |
| Event / Outbox contract closure | Complete producer/consumer payload matrix, task_ref/source_ref/error_detail declarations, versioning, enablement, idempotency, replay, dead-letter, and transaction evidence | DEV-TASK-027 Outbox audit completion |
| AI collaboration execution workflow | Align Task/WorkPackage execution, Agent assignment, permissions, run lifecycle, Context/Sources/Results/Actions, and human approval gates with the finalized domain model | Existing AI collaboration audit; Domain Object and WorkPackage decisions |
| Cross-repository integration contracts | Define stable contracts and responsibility boundaries among ai-pm, SEM, Runner, Artifact, and MCP; distinguish communication interface from execution runtime | SEM/Runner/Artifact current-state audits and accepted protocol gates |

Each package should be a coherent design deliverable. Split it into multiple Tasks only where ownership, dispatch, acceptance, or lifecycle is genuinely independent.

## 6. Candidate execution batches after design approval

These are sequencing proposals, not active implementation Tasks.

### Batch 1 — Core domain and persistence

- Complete DEV-TASK-038's exact-head review and DEV-TASK-030's security closure before recommending merge of the Team-wide collaboration implementation; merge remains a separate Owner-authorized action.
- Implement Domain Object / WorkPackage persistence only after the complete model and implementation package pass independent review and the Owner activates the implementation Tasks.
- Keep migration numbering under one integration owner. Do not let PC, ProjC, Team, and WorkPackage branches allocate overlapping migration ranges independently.

### Batch 2 — Cognition capabilities

- Implement Project Cognition against the finalized Project/WorkPackage model.
- Implement Product Cognition against explicit Product ownership and decision authority.
- Complete KB publication/retrieval integration with Markdown/Git as content authority and PostgreSQL as state/reference authority.
- These can be parallel only after shared contracts and schema ownership are frozen; otherwise serialize the shared persistence layer and parallelize disjoint adapters/tests.

### Batch 3 — Execution and ecosystem integration

- Complete SEM Data Channel protocol integration and Runner host/client acceptance.
- Complete Runner revocation/re-enrollment client acceptance and execution-fencing integration as separate contracts.
- Complete Artifact delegation and artifact lifecycle integration only after its design and authorization gates.
- Integrate MCP task retrieval/result synchronization as a communication interface, not an execution runtime.
- Validate end-to-end AI-PM task dispatch → external execution → evidence/result ingestion → human review/acceptance.

### Batch 4 — Productization and operational hardening

- Complete frontend build/delivery boundary only after DEV-TASK-026 is explicitly activated.
- Complete operational observability, auditability, backup/recovery, registry/build reproducibility, and deployment runbooks.
- Conduct cross-repository security, migration, and end-to-end acceptance review before release readiness.

## 7. Parallel execution policy

Default to **one writer per conflict domain**, not one Agent per repository.

Allowed parallel work:
- pinned read-only audits alongside implementation;
- independent repositories with no shared contract or release dependency;
- disjoint adapters/tests after interfaces are frozen;
- independent exact-head reviews after implementation is complete.

Must serialize:
- migrations sharing one sequence or schema;
- changes to the same authorization policy or shared service module;
- producer and consumer changes that require a coordinated event-contract version;
- changes to one authoritative plan/task file;
- stacked PR integration and branch-base changes.

The Integrator maintains a simple write-scope ledger for each batch: Task → repository → base SHA → permitted paths/modules → owner → reviewer. A Task may not expand its write scope without re-running conflict review.

## 8. Batch exit criteria

A batch is complete only when:
1. all activated Tasks have accepted deliverables or explicit blocked/superseded dispositions;
2. exact-head validation evidence is recorded;
3. required independent reviews are complete and findings resolved or explicitly accepted by the Owner;
4. implementation status is reconciled with merged mainline reality;
5. architecture/product documents and Task Register agree with the source;
6. the next batch has a dependency/conflict review and an explicit authorization proposal.

## 9. Immediate next action

Continue DEV-TASK-027 as a pinned read-only audit and reconcile DEV-TASK-038's submitted PR #55 against exact-head review evidence. DEV-TASK-030 remains Ready / Authorized, not In Progress; begin its isolated security implementation only after explicit execution handoff and exact-base revalidation. Do not start Domain Object, WorkPackage, PC, ProjC, or KB implementation yet. Prepare later design packages from existing audits and approved decisions; consolidate them into executable Task contracts only after the Domain Object and Team security baselines are stable.

## 10. Owner decision boundaries

Owner judgment is required before:
- changing approved product/domain semantics or permission boundaries;
- activating Proposed/inactive implementation Tasks;
- merging PRs where merge authority is not already explicitly granted;
- production/shared-database operations, destructive reset, deployment, or release;
- accepting material residual P0/P1 security findings or weakening acceptance criteria.

This plan records the Owner's design-first/batch-execution direction. It does not infer approval for any action outside the current Task-specific authorization.
