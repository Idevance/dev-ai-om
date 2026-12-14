# DEV-TASK-027 — TaskPlan Materialization / Work Item Projection Audit

- Date: 2026-12-14
- Audit type: **Read-only source and test-source trace**
- AI-PM baseline: 44bd2be64838032f409708d817d80c7959c0ded3 (verified current master tip)
- Runtime / tests: **NOT EXECUTED**. Test source only.
- Authorization: Existing DEV-TASK-027 read-only audit; documentation writes in dev-ai-om only.
- Relationship to prior work: follows the completed TaskPlan current-baseline revalidation and DEV-REVIEW-015 §44. This is a distinct Task creation-side-effect / Work Item projection trace, not a duplicate of TP-CUR-01…04.

## 1. Result

**Finding TP-WI-01 — confirmed at source level:** TaskPlan materialization creates delivery.task rows directly but does not perform the Task creation side effects used by the ordinary Task creation service:

1. no core.work_item registration for each materialized Task;
2. no per-Task core.work_item_activity(activity_type='created') entry;
3. no per-Task governance.audit_log(action='task.create') record.

The Plan service writes one Plan-level task_plan.materialized audit record containing revision ID and created/existing counts. That record is not a substitute for registering each Task in the Work Item registry or writing each Task's creation activity.

This leaves Tasks created through the approved Plan path absent from the Work Item / Activity Timeline projection until another write path happens to self-heal the registration. No such automatic repair occurs on TaskPlan materialization itself.

## 2. Ordinary Task creation contract

At AI-PM 44bd2be6, crates/pm-application/src/pm_write/task.rs (blob d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a) create_task performs the following in one transaction:

- inserts the Task row;
- inserts the initial immutable Task Revision via task_revision::snapshot_and_insert;
- appends task.create audit;
- calls work_item::ensure_work_item with target type task, target ID, project, title and semantic status draft;
- calls work_item::record_activity with activity_type='created';
- commits all of these together.

The Work Item registration/activity block is at approximately lines 138–166; the Task Revision snapshot is created immediately before the audit and registry writes.

The shared Work Item migration states that core.work_item is the cross-domain registry and that each domain object retains its own aggregate/state machine. migrations/0051_pa05_work_item.sql (blob 448622a7f0c20d7db038f84a3916e746edd33c20) creates the registry, its unique target index and Activity Timeline tables. migrations/0052_issue_risk_blocker.sql (blob d24fc6b9f070cbe2851387286ec0129943f298ce) expands the registry target allowlist to include Task, Requirement, ADR, Issue, Risk and Blocker. Neither migration installs an INSERT trigger on delivery.task to create Work Items.

## 3. TaskPlan materialization path

crates/pm-application/src/task_plan.rs (blob 2f97f26628025cc7e4198e79628eb57c2a31bd3f) exposes materialize_plan at lines 891–1080. Its selected-task creation loop:

1. directly executes INSERT INTO delivery.task at lines 967–985;
2. writes acceptance criteria at lines 986–1000;
3. conditionally binds verified Project repositories at lines 1001–1030;
4. inserts dependency edges at lines 1033–1051;
5. creates the initial Task Revision via task_revision::snapshot_and_insert at lines 1052–1060;
6. registers the key in the local idempotency map and records the Task ID in the response.

After the loop it appends only one Plan-level audit action, task_plan.materialized, at lines 1064–1078. That audit payload includes revision_id, created count and existing count; it does not write a per-Task task.create action.

A complete-file scan of this pinned task_plan.rs found no reference to work_item, ensure_work_item or record_activity. The path therefore bypasses the ordinary Task creation registry/activity block.

## 4. Why this is not repaired by a database trigger or the known self-heal helper

- Migration 0051 creates the Work Item tables, constraints and indexes; it does not define a Task INSERT trigger.
- Migration 0052 only expands the target-type CHECK for the new Issue/Risk/Blocker domain objects; it does not add a Task registration trigger.
- Repository code search for Task INSERT triggers found tg_task_fill_code in migrations/0050_task_code.sql, which fills a Task code only; no trigger writes core.work_item.
- work_item::ensure_work_item_for_target is an application helper that queries the domain object's title and calls ensure_work_item; it is not a database trigger and it is not called by task_plan.rs.
- The ordinary create_task path explicitly calls ensure_work_item and record_activity; the TaskPlan materialization path does not.
- A separate Task Product linking path can self-heal registration when invoked, but this is contingent on a later unrelated write and does not establish registration at materialization time. No read-side self-heal was found in the inspected paths.

## 5. Test-source coverage

Test source only; nothing was executed.

- crates/pm-ai/tests/plan_decomposition.rs (blob 54541a62de92d04d5aaf3a3c8adff5be4e74ef12), full_chain_plan_approve_materialize_ready_handoff around lines 335–500, verifies materialized Task rows, plan traceability, baseline inheritance, acceptance criteria, dependency edges, idempotent rematerialization, ready/handoff gates and Plan progress.
- That test does not query core.work_item, core.work_item_activity or governance.audit_log for per-Task creation records.
- REST e2e FLOW-09 in apps/pm-api/tests/e2e_flow.rs (blob 50f548476e7c71ae6907f2d649554af377289ddf), around lines 960–975, checks that materialization returns two created Tasks. Its later delivery rollup assertion checks the Tasks are present in the Project delivery projection; it does not assert Work Item registry or Activity Timeline rows.
- No inspected TaskPlan test asserts that every materialized Task has exactly one core.work_item row and a corresponding created activity, nor that a per-Task task.create audit exists.

## 6. Impact and boundaries

- **Read / feed impact:** materialized Tasks are not registered in the canonical Work Item target registry by this path. Work Item lists, relation surfaces and Activity Timeline consumers that source from core.work_item / core.work_item_activity cannot discover the Task through those projections until a later registration path runs.
- **Consistency impact:** ordinary Task creation and Plan-based Task creation produce different cross-domain side effects despite creating the same delivery.task aggregate.
- **Audit impact:** a Plan-level materialization record exists, but individual Task creation actions/activities are absent. The Plan audit is not misrepresented as absent.
- **No Task lifecycle claim:** this finding does not assert that Task state transitions are broken. The prior Work Item Status Projection Audit found Task transition synchronization through on_task_transition; this finding concerns initial registration at Plan materialization time.
- **No runtime claim:** all conclusions are source-level reachable paths. Runtime feed visibility, any uninspected consumer-side fallback, and production row counts were not queried or reproduced.

## 7. Disposition

TP-WI-01 is a confirmed source-level cross-domain projection gap and requires independent adversarial review. If independently confirmed, a future implementation decision should choose one shared Task creation primitive or make Plan materialization reproduce the same Task creation side effects transactionally. This audit does not choose the implementation design and does not authorize remediation.

No implementation repository, schema, migration, API, test, branch or PR was modified. No tests, services or database operations were run. DEV-TASK-027 remains **In Progress / Authorized** for read-only audit and documentation only.
