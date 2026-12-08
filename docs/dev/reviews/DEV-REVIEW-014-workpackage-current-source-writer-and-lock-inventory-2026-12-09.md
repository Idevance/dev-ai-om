# DEV-REVIEW-014 — WorkPackage Current Source Writer and Lock Inventory

- Date: 2026-12-09
- Review type: **Author-side static source audit; NOT INDEPENDENT**
- Source repository: `Idevance/ai-pm`
- Exact source baseline: `master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Design baseline: DEV-PLAN-003 V0.3, DEV-PLAN-004 V0.4, DEV-PLAN-005 V0.5, DEV-PLAN-006 V0.2, DEV-DECISION-003 §§17, 23–31
- Concurrent dependency: TEAM-COLLAB-GREENFIELD-001 is still in open PR [#55](https://github.com/Idevance/ai-pm/pull/55), head `f4c566b58ae984db8127e08d4e3b7b60a6552f1a`; this review does not treat its authorization-lock implementation as merged or final.
- Method: exact-head GitHub tree and source-file inspection of Task, TaskPlan, Discovery writeback, command executor, Task dependency and Milestone acceptance paths. No database was connected; no SQL/migration was run; no source code was modified.

## 1. Conclusion

The inspected source baseline contains no first-class WorkPackage aggregate or WorkPackage persistence writer. WorkPackage is still a proposed new Delivery aggregate, not an existing Task extension or `core.work_item` registry subtype.

The existing Task producer surface is materially multi-path. A future Primary WorkPackage assignment cannot be implemented only in the shared REST/Discovery Task helper: command-executor creation and TaskPlan materialization are separate direct-SQL writers. All producer paths must converge on one reviewed transactional contract or independently implement the same invariant and lock protocol.

**Disposition: useful source inventory; not ready for executable DDL or implementation.** The source head is a historical snapshot relative to the open Team-collaboration PR and the parallel live database audit.

## 2. Confirmed Task producer paths

| Producer | Source path | Current persistence behavior | WorkPackage implication |
|---|---|---|---|
| REST Task create / shared PM write | `crates/pm-application/src/pm_write/task.rs::create_task` | One transaction inserts Task, optional Task acceptance criteria, initial Task Revision, audit, WorkObjectEntry and Activity | Add the Primary WorkPackage assignment in this same transaction; do not add it in a later REST step |
| Discovery AI writeback | `crates/pm-ai/src/discovery_writeback.rs` | Calls shared `pm_write::create_task`, then separately calls `link_task_requirement`, then separately calls `task_dependency::add_dependency` for each edge | Task creation and WP assignment can be atomic together, but the entire generated batch and later Requirement/dependency links are not one transaction in this source baseline |
| Project command `create_task` | `crates/pm-application/src/command_executor/executor.rs::create_task` | Direct SQL transaction inserts Task, initial Task Revision and audit; does not call the shared PM write helper | Separate producer; must be upgraded or refactored explicitly |
| Project command `create_tasks` | `crates/pm-application/src/command_executor/executor.rs::create_tasks` | Direct SQL transaction resolves optional Milestone/Requirement/assignee, inserts Tasks and Task-Requirement links, initial Task Revisions and one batch audit | Every newly created delivery Task needs exactly one Primary WorkPackage; classification/assignment must be explicit in the command contract |
| Approved TaskPlan materialization | `crates/pm-application/src/task_plan.rs::materialize_plan` | Direct SQL transaction; locks TaskPlan head then approved Revision, materializes Tasks, acceptance criteria, repository bindings, dependency edges, initial Task Revisions and audit | Independent high-volume writer; must assign a Primary WorkPackage for each materialized delivery Task within the same transaction |
| Historical / administrative / maintenance paths | Requires a complete exact-head call-site and SQL-writer scan | Not fully enumerated by this focused review | Must not infer historical assignment; administrative Task exemption requires explicit classification and reason |

The AI Discovery writeback loop creates each Task through a separate service transaction and then writes Requirement/dependency relations through additional transactions. That is acceptable evidence about the current architecture, but it means a future WP invariant must be established at Task insertion rather than relying on a later best-effort assignment.

## 3. Existing lock behavior observed

### 3.1 Task and dependency writes

- `pm_write::update_task` takes the project dependency-graph advisory lock first only when the requested status unlocks downstream work, then locks the Task row `FOR UPDATE`. Ordinary non-terminal edits take the Task row lock without the graph lock.
- `task_plan::materialize_plan` locks the TaskPlan aggregate head and then its selected Revision. The inspected materialization body inserts Task and child rows without a separate Project root or Task root lock.
- `pm_write::link_task_requirement` starts a transaction and reads Task / Requirement Revision scope but does not acquire explicit `FOR UPDATE` locks in the inspected body.
- Discovery writeback's dependency edges use the existing project-scoped dependency graph service, but this does not constitute a WorkPackage decomposition-DAG lock.

### 3.2 Milestone acceptance

- `PgCommandExecutor::sign_acceptance` begins a transaction, locks the `delivery.milestone` row `FOR UPDATE`, checks expected revision, updates status/revision and writes audit in the same transaction.
- The command executor rejects non-human actors for red-line commands and documents the trusted `RedlineApproval` source boundary. The inspected `sign_acceptance` function itself does not acquire principal or Team-membership authorization locks before the Milestone row lock.
- This source snapshot has no first-class Milestone Acceptance Revision / criterion / immutable Acceptance persistence path corresponding to DEV-PLAN-004 §6.7. The proposed design must extend the existing SignAcceptance path rather than preserve the current status-only write as a parallel acceptance path.

### 3.3 TaskPlan locks

- `lock_plan` delegates to `lock_head_row` on `plan.task_plan`.
- `lock_plan_revision` delegates to `lock_revision_row` on `plan.task_plan_revision`.
- Materialization acquires TaskPlan head then Revision before writing Tasks. The eventual global order must explicitly reconcile these locks with coordination, principal, Team membership/authorization scope, Project/aggregate roots, Revision/baseline and evidence locks.

## 4. Findings and required design actions

### F-01 — Task producer convergence is mandatory — P1

A new Primary WorkPackage invariant cannot rely on a single Task creation helper. At minimum, the shared PM write path, command `create_task`, command `create_tasks` and TaskPlan materialization all create delivery Tasks independently.

**Action:** choose one canonical Task-creation/application service with transaction-borrowing APIs, or specify and test equivalent invariant enforcement in every producer. The database deferred guard remains necessary to reject direct-SQL or forgotten producer paths.

### F-02 — WorkPackage assignment must be atomic with Task creation — P1

Discovery writeback and TaskPlan materialization have multi-step write flows. A Task that commits before its Primary WorkPackage assignment would violate the approved exactly-one rule and create an observable invalid intermediate state.

**Action:** insert the Task and its Primary WorkPackage assignment in the same transaction. For batch materialization, insert each Task and assignment before commit; the deferred Task classification guard validates the complete final transaction state.

### F-03 — Existing TaskPlan lock cannot be treated as the future WorkPackage root lock — P1

TaskPlan materialization locks the TaskPlan aggregate, not a WorkPackage. TaskPlan identity and WorkPackage delivery identity are distinct by approved domain decision.

**Action:** the eventual writer must acquire the WorkPackage root lock under the global order and must not overload TaskPlan as a substitute aggregate root. If one batch materializes Tasks into multiple WorkPackages, acquire all relevant roots in deterministic typed-key order before child writes.

### F-04 — Existing Milestone acceptance writer is too thin for the approved contract — P1

The inspected SignAcceptance implementation only updates Milestone status/revision and audit. It does not persist immutable baseline criteria, Acceptance, criterion-specific evidence or evidence snapshots.

**Action:** extend the existing command and executor in place, retaining one transaction for trusted approval, baseline validation, Acceptance/evidence persistence, Milestone state and audit. The new §31 non-empty required-criterion rule must be enforced before baseline approval and again at deferred acceptance commit.

### F-05 — Team authorization locks remain an external dependency — P1

TEAM-COLLAB-GREENFIELD-001 PR #55 is open and changes the authorization model. This review's source baseline predates its head and cannot define final Team membership / Agent assignment lock acquisition, membership validity checks or authorization-scope ordering.

**Action:** after PR #55 is merged, re-fetch exact master HEAD and reconcile all principal/Team membership/Agent assignment locks with DEV-PLAN-004 §3.19. Do not freeze lock-trigger SQL against the pre-merge authorization implementation.

### F-06 — Source and database writer inventories are not yet complete — P2

This review focused on the high-signal Task, TaskPlan, Discovery, command and Milestone paths. It does not claim exhaustive coverage of every SQL statement, MCP adapter, import/apply path, background worker, trigger, maintenance function or database role.

**Action:** complete a repository-wide exact-head writer scan and compare it with the parallel live database catalog/audit. Any unclassified writer is a DDL freeze blocker.

## 5. Required next gates

1. Wait for or otherwise obtain the final TEAM-COLLAB-GREENFIELD-001 result; then re-run this source inventory against the merged exact master HEAD.
2. Reconcile the parallel database audit: actual schemas, migration ledger, FK/unique anchors, trigger inventory, grants, roles and existing writer functions.
3. Enumerate every Task producer and classify delivery vs administrative vs historical Task semantics.
4. Specify transaction-borrowing shared services and exact lock acquisition order for Task creation, Primary WorkPackage assignment, TaskPlan materialization and Discovery writeback.
5. Complete the same exact-head writer inventory for Requirement Owner, WorkPackage Owner, Milestone baseline/criterion/acceptance, evidence and invalidation.
6. Only then generate runnable PL/pgSQL, exact FK/unique/deferrability inventory and adversarial two-session tests for independent PostgreSQL review.

## 6. Authority and non-actions

- DEV-DECISION-003 §§17, 23–31 remain the Owner-confirmed business semantics.
- DEV-PLAN-005 V0.5 remains the Owner-approved application-service design baseline.
- DEV-PLAN-006 V0.2 remains the Owner-approved 14→18 physical-model direction.
- DEV-PLAN-003 V0.3 and DEV-PLAN-004 V0.4 remain proposed technical/physical designs, not executable DDL.
- This review does not authorize source changes, migration creation, SQL execution, database access or writes, implementation Task activation, merge, release or deployment.
- No database was connected or changed. No SQL or migration was executed.
