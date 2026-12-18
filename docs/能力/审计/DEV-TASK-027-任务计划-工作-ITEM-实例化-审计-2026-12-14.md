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

This leaves Tasks created through the approved Plan path initially absent from the Work Item registry. Independent §45 review calibrated this as PA-05-designed eventual registration rather than a violated creation-time invariant: the first `apply_task_transition` self-heals the registry row, and the designed materialize → mark-ready → handoff flow reaches that hook at mark-ready. However, because `draft` and `ready` both map to semantic `open`, that self-heal transition writes no Activity Timeline entry. The per-Task `created` activity and `task.create` audit remain permanently absent; no production backfill path was found.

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
- Two linking paths can self-heal registration when invoked: Requirement linking (`pm_write/task.rs:753/763`) and Task-Product linking (`task_products.rs:519`). These are later write paths, not read-side repair. The primary designed self-heal point is `apply_task_transition` → `on_task_transition`; no read-side self-heal was found.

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

## 7. Independent review reconciliation — DEV-REVIEW-015 §45

**Review status: COMPLETED.** Independent result: [DEV-REVIEW-015 §45 TaskPlan Work Item Materialization Independent Review Result](../../dev/reviews/DEV-REVIEW-015-dev-task-027-taskplan-work-item-materialization-independent-review-result-2026-12-14.md), result blob `faf95008a954be28d210f0cde86b6a75cd0334b3`. The review verified all 6 original report blob pins MATCH at AI-PM `44bd2be64838032f409708d817d80c7959c0ded3` and consulted additional service, API, transition, feed, migration and PA-05 decision blobs.

| Review check | Verdict | Reconciliation |
|---|---|---|
| Materialization write trace | **PASS** | Direct Task INSERT and initial Revision snapshot; no per-Task Work Item registration, `created` activity or `task.create` audit; only one Plan-level `task_plan.materialized` audit; no outbox event. |
| Ordinary Task creation atomicity | **PASS** | Task INSERT → Revision → per-Task audit → Work Item registration → created activity → commit are in one transaction. |
| Migration / trigger census | **PASS** | 49 `CREATE TRIGGER` statements; only `tg_task_fill_code` touches `delivery.task`, and it only fills the Task code. No DB-side Work Item registration trigger. |
| Application fallback / self-heal | **PASS** | `apply_task_transition` is the designed self-heal registration point; Requirement linking and Task-Product linking are additional self-heal paths. No read-side self-heal. |
| Intended contract and impact | **PARTIAL** | PA-05 batch-B wires create-time registration to five named write points and intentionally relies on transition-time self-heal for other producers. TaskPlan materialization is not a wired create-time point. Thus registry-row absence is transient-by-design, not a broken creation-time invariant. The `created` activity and per-Task `task.create` audit remain permanently absent, with no backfill path. |
| Test-source coverage | **PASS** | Both inspected TaskPlan test files contain no Work Item or audit parity assertions. No tests were executed. |

### Corrections and additions

1. The original report overstated registry absence as a general projection gap. In the designed flow, `prepare_handoff` requires ready and the mark-ready transition invokes `apply_task_transition`, which self-heals the registry row. This transient window may affect Work Item lookup/feed visibility before that transition; ordinary Task detail/list and delivery projections remain sourced from their own domain tables.
2. PA-05's batch-B wiring list is the authoritative intent record: `create_task` performs create-time registration/activity, while `apply_task_transition` is the self-heal registration point for other producers. Registering at TaskPlan materialization would be a PA-05 design change, not restoration of an existing invariant.
3. Requirement linking (`pm_write/task.rs:753/763`) is a second linking self-heal path in addition to Task-Product linking (`task_products.rs:519`).
4. The durable parity gaps are the missing per-Task `created` Activity Timeline entry and `task.create` governance audit. The mark-ready self-heal is a semantic no-op because both `draft` and `ready` map to `open`; no activity is written. The first Timeline activity is deferred until the first semantic-changing transition. No production path backfills the `created` activity or per-Task audit.
5. Severity is calibrated to **P2 cross-domain projection parity gap**, not a Task lifecycle, security, authorization or data-integrity defect. Runtime behavior and production row counts remain NOT VERIFIED.

## 8. Reconciled disposition

TP-WI-01's three source-level sub-claims remain confirmed, but their impact is bounded: Work Item registration is eventually self-healed by the PA-05-designed transition hook; created-activity and per-Task-audit parity remain permanently absent. Any future implementation proposal must first reconcile with PA-05's producer-wiring contract and decide whether the Plan producer should receive explicit activity/audit parity. This audit and its review do not authorize remediation.

No implementation repository, schema, migration, API, test, branch or PR was modified. No tests, services or database operations were run. DEV-TASK-027 remains **In Progress / Authorized** for read-only audit and documentation only.
