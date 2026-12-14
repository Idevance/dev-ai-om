# DEV-TASK-027 — TaskPlan Current-Baseline Revalidation

- Date: 2026-12-14
- Audit type: **Read-only source and migration revalidation**
- AI-PM baseline: `44bd2be64838032f409708d817d80c7959c0ded3`
- Prior report: [Design / ADR / TaskPlan Schema Integrity and Authority Audit](DEV-TASK-027-DESIGN-PLAN-SCHEMA-AUTHORITY-AUDIT-2026-12-09.md), pinned to older AI-PM `1e85c77d`.
- Runtime / tests: **NOT EXECUTED**. Test source only.
- Authorization: Existing DEV-TASK-027 read-only audit; documentation writes in `dev-ai-om` only.

## 1. Result

The three material TaskPlan findings from the 2026-12-09 audit remain present at the current AI-PM baseline:

| ID | Finding | Current result |
|---|---|---|
| TP-CUR-01 | Superseded / non-frozen Implementation Baseline can enter TaskPlan and be materialized | **Confirmed** |
| TP-CUR-02 | Partial materialization can silently omit a declared prerequisite edge | **Confirmed** |
| TP-CUR-03 | TaskPlan decision and DesignApproval finalization span two transactions | **Confirmed** |
| TP-CUR-04 | 10 Design + 2 Plan tables still have no PK/FK declarations in their introducing migrations | **Confirmed from migration DDL** |

No evidence was found that these findings were fixed between the prior baseline and `44bd2be6`.

## 2. TP-CUR-01 — Baseline frozen gate is not enforced on the TaskPlan path

The AI decomposition path has a strict admission gate:
- Baseline must exist.
- Baseline must belong to the requested Project.
- Baseline status must equal `frozen`.
- The Readiness Gate is re-evaluated for the baseline's DesignRevision set.

However, the direct TaskPlan path is less strict:

1. REST `POST /v1/pm/projects/{project_id}/task-plans` checks Project visibility and calls `task_plan::create_plan` directly.
2. `create_plan` checks that a supplied `source_baseline_id` belongs to the same Project and tenant, but does not check `status='frozen'`.
3. `request_plan_approval` locks Plan and Revision and binds the content hash; it does not revalidate the baseline.
4. `materialize_plan` checks Plan approved + Revision approved, but does not re-read or validate the Plan's source baseline status.
5. Task insertion copies `source_baseline_id` from `plan.task_plan` into `delivery.task.implementation_baseline_id`.

The direct `pm_write::create_task` path, by contrast, explicitly checks that the referenced Implementation Baseline belongs to the target Project and remains `frozen`.

A baseline that was already superseded when the Plan is created, or is superseded after Plan creation but before materialization, can therefore pass through the TaskPlan materialization path. The AI decomposition gate does not protect the separate public create/approve/materialize service path.

Evidence at AI-PM `44bd2be6`:
- `crates/pm-application/src/task_plan.rs` — blob `2f97f26628025cc7e4198e79628eb57c2a31bd3f`: `create_plan` lines 369–397; `request_plan_approval` lines 653–706; `materialize_plan` lines 891–985.
- `apps/pm-api/src/pm_plans.rs` — blob `69cc493290293c8064e59edb4f8cde2c7b2bbbdf`: direct REST create path lines 58–77; materialize path lines 220–240.
- `crates/pm-ai/src/plan_decomposition.rs` — blob `989acf8e8ce3f2adab373cab2ba94b703ea48cca`: frozen + readiness admission lines 58–114.
- `crates/pm-application/src/pm_write/task.rs` — blob `d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a`: direct Task creation baseline guard.
- `crates/pm-domain/src/plan.rs` — blob `d25de03b0349df9f513fa4b1368b21907075aab1`: TaskPlan status state machine.

Test-source coverage:
- `crates/pm-ai/tests/plan_decomposition.rs` — blob `54541a62de92d04d5aaf3a3c8adff5be4e74ef12`, `decomposition_requires_frozen_baseline` around lines 838–920 checks no-baseline rejection and a cross-project request. The test comment mentions supersession, but the actual second case is a cross-project Plan/request mismatch; it does not create a superseded baseline and exercise direct create → approval → materialize.
- No inspected test covers a same-project superseded baseline through the public TaskPlan path.

## 3. TP-CUR-02 — Partial materialization can omit prerequisite edges

`MaterializeRequest.task_keys` is an optional subset selector. `materialize_plan`:
1. Loads already materialized Task IDs for every key in the approved revision.
2. Creates only the selected tasks.
3. Inserts a dependency edge only when `key_to_task.get(dep)` succeeds.
4. Does not reject a selected Task whose declared prerequisite is neither already materialized nor in the selected subset.

Example: approved revision has `T002 depends_on T001`; neither Task is materialized; request selects only `T002`. `key_to_task` has no `T001`, so the dependency loop skips the edge and still commits `T002`.

The handoff and progress readers inspect persisted `delivery.task_dependency` edges; they do not reconstruct the missing edge from the immutable approved Plan revision. The resulting Task graph can therefore differ from the approved Plan.

Evidence:
- `task_plan.rs` blob `2f97f26628025cc7e4198e79628eb57c2a31bd3f`: `MaterializeRequest.task_keys` definition; subset selection lines 924–938; existing-task lookup lines 942–958; dependency insertion lines 1020–1045; `prepare_handoff` reads persisted dependency rows.
- `crates/pm-ai/tests/plan_decomposition.rs` blob `54541a62de92d04d5aaf3a3c8adff5be4e74ef12`: materialization test cases pass `task_keys: None`; no dependent-only subset case was found.

This is not a claim that the full-materialization path drops edges. The defect candidate is specifically the supported subset-materialization path.

## 4. TP-CUR-03 — Approval transaction boundary remains split

`design::decide_approval` opens transaction T1 and locks the DesignApproval row. For `kind='task_plan'`, it calls `task_plan::apply_plan_decision(pool, ...)`, which opens and commits its own transaction T2. Only after T2 returns does T1 call `finalize_approval` and commit.

If T2 commits but approval finalization or T1 commit fails:
- Plan and PlanRevision can be `approved` (or rejected) while DesignApproval remains `pending`.
- A retry can re-enter the Plan transition against an already-decided Plan/Revision and fail the state-machine check rather than reconciling the pending approval row.

Evidence:
- `crates/pm-application/src/design/approval.rs` — blob `dfaf1aef4828511a90db9dd90a075bf3dfc817e6`: TaskPlan branch calls `apply_plan_decision` before `finalize_approval` and outer commit, around lines 601–625.
- `crates/pm-application/src/task_plan.rs` — blob `2f97f26628025cc7e4198e79628eb57c2a31bd3f`: `apply_plan_decision` creates and commits its own transaction, lines 711–800.
- `crates/pm-domain/src/plan.rs` — blob `d25de03b0349df9f513fa4b1368b21907075aab1`: approved/rejected transition matrix.

No fault-injection test for “T2 committed, T1 finalization/commit failed” was found in the inspected test source. No such failure was induced.

## 5. TP-CUR-04 — Migration-level identity / referential-integrity gap remains

The current pinned migration DDL was re-fetched:

| Migration | Tables created | PRIMARY KEY declarations | FOREIGN KEY declarations |
|---|---:|---:|---:|
| `0010_design_domain.sql` | 10 | 0 | 0 |
| `0011_task_plan_domain.sql` | 2 | 0 | 0 |
| **Total** | **12** | **0** | **0** |

The migrations do contain UNIQUE, CHECK and immutability-trigger declarations; the finding is specifically the absence of PK/FK constraints for these 12 tables, not the absence of all constraints. Identity, owner-pointer and cross-object relationship integrity therefore remains dependent on application writers for these objects.

Evidence:
- `migrations/0010_design_domain.sql` — blob `6345eb367ef317da333754f1dba8fd5c268383a9`.
- `migrations/0011_task_plan_domain.sql` — blob `002a4b00c3acf1283bbdfe3f54d3825a84a13726`.

This is migration-source evidence. No live database catalog was queried.

## 6. Reconciled disposition

1. TP-CUR-01 remains a frozen-baseline invariant bypass candidate in the direct TaskPlan path.
2. TP-CUR-02 remains a partial-materialization graph-integrity defect candidate; the full materialization path is not implicated.
3. TP-CUR-03 remains a cross-aggregate transaction atomicity gap.
4. TP-CUR-04 remains a migration-level PK/FK absence for the 12 Design/Plan tables; whether to add constraints is a separate schema-design decision.
5. These findings require a separate independent adversarial review and, if authorized later, bounded runtime reproduction. They are not implementation instructions.
6. No code, schema, migration, API, test, branch or PR was changed. No tests or database operations were run. DEV-TASK-027 remains **In Progress / Authorized** for read-only audit and documentation only.
