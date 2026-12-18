# DEV-TASK-027 Design / ADR / TaskPlan Schema Integrity and Authority Audit

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-09
- Source baseline: [Idevance/ai-pm 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Scope: Design, ADR, Implementation Baseline and TaskPlan persistence, DB constraints, lifecycle/approval guards, application writers and Task materialization.
- Status: **Bounded static audit complete. Material TaskPlan baseline and partial-dependency integrity gaps plus an approval transaction-boundary gap are recorded for independent reproduction.**
- Change scope: dev-ai-om documentation only; no source, migration, database, test, PR or runtime changes.

## 1. Executive findings

1. **All 12 tables introduced by migrations 0010 and 0011 have no database primary key and no foreign key.** Their IDs are UUID NOT NULL columns but are not PK/UNIQUE constraints. The pinned constraint inventory confirms no PK/FK rows for these tables. Some business uniqueness and CHECK constraints exist, and application writers generate UUIDs and validate relationships, but direct SQL does not receive relational identity or referential-integrity guarantees.
2. **Several pointer and association invariants therefore depend entirely on application code:** Design.current_revision_id, ADR.current_revision_id, TaskPlan.current_revision_id, ImplementationBaseline.superseded_by_baseline_id, TaskPlan.source_baseline_id, Task.plan_revision_id, Task.implementation_baseline_id, and all Design/ADR link tables.
3. **A likely TaskPlan baseline gate bypass exists outside the AI decomposition path.** plan_decomposition::decomposition_admission rejects a non-frozen baseline. However task_plan::create_plan checks only that a supplied baseline belongs to the project, not that it is frozen; request_plan_approval does not recheck it; materialize_plan checks only Plan and Revision approved and copies source_baseline_id directly into delivery.task. The normal pm_write::create_task path rejects a non-frozen baseline. The plan materialization writer therefore appears to bypass that guard. This is a source-level finding, not a reproduced runtime exploit.
4. **TaskPlan approval is split across two database transactions.** design::decide_approval locks the approval row in one transaction, calls apply_plan_decision which commits a separate transaction, then finalizes the approval row in the original transaction. If finalization or outer commit fails after the Plan decision commits, Plan and approval state can diverge. A fault-injection test is absent from the inspected test suite.
5. **Partial TaskPlan materialization can silently omit prerequisite edges.** `MaterializeRequest.task_keys` explicitly supports subset materialization. `materialize_plan` builds `key_to_task` from already materialized tasks and tasks created in the current selection, but when a selected task depends on a task that is neither already materialized nor selected, the dependency loop simply skips the edge (`if let Some(dep_task)`). The selected Task is still committed without its declared prerequisite. This is a static source finding; no runtime test was run.
6. **Human approval and lifecycle guards are predominantly application-enforced.** DesignRevision, ADRRevision, TaskPlanRevision and ImplementationBaseline have DB immutability triggers; however Design/ADR/TaskPlan identity status transitions, DesignApproval decisions, Finding transitions and cross-object relationships have no DB trigger enforcing the full state machine.
7. **Markdown + Git canonical authority is not implemented in these domains.** DesignRevision, ADRRevision, ImplementationBaseline and TaskPlanRevision bodies/snapshots are stored in JSONB columns in PostgreSQL. This is a target-authority mismatch, not a claim that the current snapshots are corrupt.
8. The 0010 migration header says “nine tables + one column” but enumerates ten Design tables (items 1–10) plus the Task column. The actual schema is ten Design tables + one Task column; 0011 adds two Plan tables.

## 2. Database schema integrity matrix

The pinned source migration DDL and checked-in constraint inventory agree on the following shape:

| Table | Identity / uniqueness | DB CHECK / trigger | PK / FK status |
|---|---|---|---|
| design.design | UUID id; UNIQUE (tenant_id,project_id,code) | lifecycle/code/title CHECK | No PK; no FK |
| design.design_revision | UUID id; UNIQUE (design_id,version) | state/source/version/hash CHECK; append-only/content freeze trigger | No PK; no FK to Design; no same-Design current-pointer FK |
| design.design_requirement | UNIQUE (design_revision_id,requirement_id) | none beyond uniqueness | No PK; no FK to DesignRevision, Requirement or RequirementRevision |
| design.adr | UUID id; UNIQUE (tenant_id,project_id,code) | six-state status/code/title CHECK | No PK; no FK |
| design.adr_revision | UUID id; UNIQUE (adr_id,version) | state/version/hash CHECK; submitted-content freeze trigger | No PK; no FK to ADR; no same-ADR current-pointer FK |
| design.adr_design_revision | UNIQUE (adr_revision_id,design_revision_id) | none beyond uniqueness | No PK; no FK to ADRRevision or DesignRevision |
| design.adr_requirement | UNIQUE (adr_revision_id,requirement_id) | none beyond uniqueness | No PK; no FK to ADRRevision, Requirement or RequirementRevision |
| design.review_finding | UUID id; no unique ID constraint | kind/severity/status/body CHECK | No PK; no FK to Design/Revision |
| design.design_approval | UUID id; partial UNIQUE target_id WHERE pending | kind/status/target/hash CHECK | No PK; no FK to Design/ADR/Baseline/Plan or target_id |
| design.implementation_baseline | UUID id; UNIQUE (tenant_id,project_id,code) | status/code/hash CHECK; immutable frozen-content trigger | No PK; no FK to source Design/Requirement/ADR revisions; no self-FK for superseded_by |
| plan.task_plan | UUID id; UNIQUE (tenant_id,project_id,code) | status/code/title CHECK | No PK; no FK to source_baseline_id or current_revision_id |
| plan.task_plan_revision | UUID id; UNIQUE (plan_id,version) | state/source/version/hash CHECK; append-only/content freeze trigger | No PK; no FK to TaskPlan or same-Plan current pointer |

Additional Task columns:
- delivery.task.implementation_baseline_id is a nullable UUID with no FK to design.implementation_baseline.
- delivery.task.plan_revision_id is a nullable UUID with no FK to plan.task_plan_revision.
- uq_task_plan_revision_key enforces uniqueness of (plan_revision_id,plan_task_key) when plan_revision_id is non-null, but does not prove that the revision exists or belongs to the same tenant/project as the Task.

The source migration 0010 explicitly documents only design_requirement as “no FK, application validation”; the absence of PKs across all ten Design tables and the lack of FKs across the remaining tables are not equivalently called out as a deliberate policy in the migration header.

## 3. Application writer and lifecycle trace

### 3.1 Design

- create_design writes Design identity + first DesignRevision in one transaction; create_design_revision locks the Design, derives max(version)+1, records base_current_revision_id and inserts a draft.
- update_design_revision_draft permits edits only while draft; submit_design_revision moves draft → pending_confirmation and freezes content. DB trigger independently blocks content changes after submission and all DELETEs.
- link_design_requirement locks Design and Revision, requires draft state, validates Requirement tenant/project and approved RequirementRevision, then inserts the link. The relationship table itself has no FK, so this correctness is service-path dependent.
- unlink_design_requirement is draft-only and audited.
- Approval requests are separate rows with target hash. decide_approval requires a human principal, locks the approval row, rechecks current pointer/row revision/hash and blocker findings, then approves/rejects and advances current_revision_id in one transaction.
- review_finding add/resolve validates Design and Revision in application code and uses row locking + a legal transition table. There is no DB trigger enforcing finding status transitions.

### 3.2 ADR

- create_adr writes ADR identity + first ADRRevision in one transaction and registers the ADR as a Work Item.
- create_adr_revision appends a draft; submit_adr_revision freezes the content and advances the ADR current revision pointer.
- link_adr_design_revision validates that the DesignRevision belongs to the same project; link_adr_requirement validates same-project Requirement and approved RequirementRevision. Both link tables have uniqueness but no FK.
- supersede/deprecate/blocking state changes use explicit application service paths and human gates where specified.
- ADR acceptance is decided by the shared human-only DesignApproval service and verifies the approved content hash against the current ADRRevision.

### 3.3 Implementation Baseline

- freeze_baseline requires a human principal, evaluates the five-condition readiness gate, validates selected DesignRevision scope and repository membership, builds a snapshot of Design/Requirement/ADR revision IDs and hashes, writes content_hash + readiness + frozen_by, and records an approved baseline_freeze DesignApproval in the same transaction.
- DB trigger blocks DELETE and freezes content/hash/readiness/frozen_by/frozen_at/tenant/project/code; only explicit supersession metadata may change.
- supersede_baseline requires a human actor and validates successor project/status in application code.
- The immutable snapshot is still JSONB in PostgreSQL, not a Git-canonical Markdown snapshot.

### 3.4 TaskPlan

- create_plan validates task draft shape and, when source_baseline_id is supplied, checks that the baseline exists in the same project. It does **not** check baseline status is frozen.
- create_plan writes TaskPlan + initial TaskPlanRevision + current_revision_id in one transaction.
- create_plan_revision/update_plan_revision_draft/submit_plan_revision lock Plan and Revision; DB trigger freezes revision content after submission.
- request_plan_approval requires Plan in_review and binds the current revision content hash. The inspected function does not revalidate source_baseline_id or frozen status.
- apply_plan_decision requires a human actor and applies the Plan/Revision state transitions.
- materialize_plan requires Plan approved + selected Revision approved; it creates Tasks in draft and writes acceptance criteria, verified same-project repository bindings, dependency edges and initial TaskRevision in one transaction. The unique (plan_revision_id,plan_task_key) index provides idempotency.
- Task materialization copies (SELECT source_baseline_id FROM plan.task_plan) into delivery.task. It does not independently verify the baseline still exists, remains frozen, or belongs to the same project at materialization time.

## 4. TaskPlan baseline-gate bypass candidate

### Intended gate

crates/pm-ai/src/plan_decomposition.rs::decomposition_admission checks:
1. Baseline exists.
2. Baseline belongs to the requested Project.
3. Baseline status is frozen.
4. The Readiness Gate still passes for the baseline's DesignRevision set.

The existing test plan_decomposition::decomposition_requires_frozen_baseline exercises the no-baseline rejection and a cross-project case. It does not exercise the full public Plan API → approve → materialize path with a superseded baseline.

### Alternate public service path

1. task_plan::create_plan accepts a supplied baseline when it belongs to the Project, regardless of frozen/superseded status.
2. submit_plan_revision and request_plan_approval do not recheck baseline status.
3. Human approval can therefore approve a plan whose source_baseline_id points to a superseded baseline.
4. task_plan::materialize_plan checks only Plan.status == approved and Revision.state == approved, then copies source_baseline_id into Task.implementation_baseline_id.
5. By contrast, pm_write::create_task explicitly validates that a supplied ImplementationBaseline belongs to the target Project and has status frozen.

**Assessment:** likely bypass of the frozen-baseline invariant through the TaskPlan materialization writer. Requires independent reviewer reproduction and a focused adversarial integration test. No code or test was changed in this audit.

Recommended correction candidates, subject to separate authorization:
- Revalidate baseline existence, same tenant/project and frozen status inside the materialization transaction immediately before Task insertion.
- Decide whether a Plan with no source baseline may be approved/materialized at all; enforce the chosen rule in the shared service layer.
- Add an adversarial test: same-project superseded baseline → create Plan → submit → human approve → materialize must be rejected and must create zero Tasks.
- Add a cross-project/nonexistent baseline adversarial test at materialization, not only at plan creation/decomposition.

## 5. TaskPlan approval transaction boundary

design::decide_approval opens transaction T1 and locks design.design_approval with FOR UPDATE. In the task_plan branch it calls task_plan::apply_plan_decision, which opens and commits transaction T2 to update Plan + PlanRevision. It then calls finalize_approval in T1 and commits T1.

This is not atomic across the two aggregates:
- If T2 commits and T1's finalize_approval or commit fails, Plan/Revision are decided while DesignApproval remains pending.
- A retry re-enters apply_plan_decision against an already-approved Plan; TaskPlanStatus::can_transition_to(Approved,Approved) is false, so the retry may conflict rather than heal the pending approval.
- No fault-injection or recovery test for this split-commit window was found in the inspected test suite.

Recommendation: refactor the Plan decision application to accept the caller's transaction/connection, or make the decision idempotent with an explicit recoverable reconciliation state. Add a fault-injection test that forces approval finalization failure after the Plan state write and verifies a consistent, retryable outcome.

## 6. Partial materialization dependency integrity

`MaterializeRequest.task_keys` documents subset materialization as a supported partial-retry mode. The service first loads existing Task IDs for every key in the approved revision, then iterates only the selected keys to create missing Tasks. When writing dependencies, it uses:

- For each selected Task dependency key, look up the prerequisite in `key_to_task`.
- Insert the dependency only when that lookup succeeds.
- If the prerequisite has not already been materialized and is not in the selected subset, no edge is inserted and no error is returned.

Example: approved revision contains `T001` and `T002`, where `T002` depends on `T001`. Calling materialize with `task_keys=[T002]` before T001 exists can create T002 without the dependency edge. `prepare_handoff` later checks only persisted `task_dependency` rows, so it cannot detect the omitted declared dependency and may allow handoff once T002 is marked ready.

**Assessment:** this is a business-integrity defect candidate in the supported partial-materialization path. It can produce an executable Task graph that differs from the approved Plan. Required behavior should be explicit: either reject a subset whose prerequisite closure is not already materialized, or automatically include the prerequisite closure. Do not silently drop dependency edges. Add tests for dependent-only selection, prerequisite-first partial selection, and retry after the prerequisite has been materialized.

## 7. Findings and severity

| ID | Severity | Finding | Evidence / disposition |
|---|---|---|---|
| DESIGN-DB-01 | P1 | Ten Design tables + two Plan tables have no PK; none have FK constraints | 0010/0011 DDL + pinned inv_constraints.tsv. Application UUIDs and validation are not substitutes for database identity/referential integrity. |
| DESIGN-DB-02 | P1 | Design/ADR/Plan current-revision pointers and association tables are not DB-bound to their owning aggregate | Application guards exist on normal writers; direct SQL can create cross-aggregate/orphan references. |
| DESIGN-DB-03 | P1 | TaskPlan materialization can copy a same-project but superseded baseline into Task, bypassing the frozen check present in the AI decomposition path and direct Task create path | Static source trace; independent runtime reproduction required. |
| DESIGN-DB-04 | P2 | Plan decision and approval-row finalization commit in separate transactions | Fault between T2 commit and T1 commit can split Plan/Approval state; no fault-injection test found. |
| DESIGN-DB-06 | P1 | Partial TaskPlan materialization can create a selected Task while silently omitting a dependency whose prerequisite is neither selected nor previously materialized | `materialize_plan` only inserts an edge when `key_to_task.get(dep)` succeeds; no rejection/closure check exists. Static source finding; runtime reproduction pending. |
| DESIGN-DB-05 | P2 | DesignApproval, Plan status and Finding transitions are application-only; no DB state-transition triggers | Human-only services and transition validators exist, but direct SQL can bypass them. |
| DESIGN-CONTENT-01 | P1 | Design/ADR/Baseline/TaskPlan content remains PostgreSQL JSONB authority | Conflicts with Markdown + Git canonical body target; requires separate convergence design. |
| DESIGN-DOC-01 | P3 | Migration 0010 says nine tables but creates ten Design tables | Correct documentation count in future source docs; no runtime impact. |

## 8. Evidence links

Pinned to AI-PM 1e85c77d75cf145838f1068f3c1850fe07261f3d:

- [Design schema migration 0010](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0010_design_domain.sql)
- [TaskPlan schema migration 0011](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0011_task_plan_domain.sql)
- [Pinned raw constraint inventory](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/audit/four-domain-2026-11-15/raw/inv_constraints.tsv)
- [Design write paths](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/design/technical.rs)
- [ADR write paths](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/design/adr.rs)
- [Design review finding service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/design/finding.rs)
- [Design approval and decision service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/design/approval.rs)
- [Implementation Baseline service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/design/baseline.rs)
- [TaskPlan service and materialization](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/task_plan.rs)
- [Task direct-create baseline validation](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pm_write/task.rs)
- [AI Plan decomposition frozen-baseline admission](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-ai/src/plan_decomposition.rs)
- [Design S03 integration tests](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/tests/design_s03.rs)
- [TaskPlan decomposition integration tests](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-ai/tests/plan_decomposition.rs)

No runtime test was executed as part of this audit. Findings DESIGN-DB-03 and DESIGN-DB-04 require independent reproduction; no implementation authorization is implied.
