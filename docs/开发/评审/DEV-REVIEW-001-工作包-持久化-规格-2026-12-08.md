# DEV-REVIEW-001 — WorkPackage Persistence Specification Independent Review

- Review date: 2026-12-08
- Review type: hostile technical/design review (read-only source and migration inspection)
- Specification reviewed: [DEV-PLAN-002 — WorkPackage Persistence and Migration Specification](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md)
- Specification version reviewed: 1.0
- Source repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Exact source baseline: [`1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d) (`master`)
- Documentation repository baseline: `Idevance/dev-ai-om` `main @ 8b42abe87645006485325af7352e46b180db83f3`
- Scope: persistence model, migration sequencing, PostgreSQL invariants, Task producer coverage, Milestone acceptance integration and WorkObjectEntry compatibility.
- Method: inspected the current migration tree and relevant SQL/Rust source files; cross-checked the proposed specification and its authority boundaries. No source writes, database execution, migration rehearsal or test execution was performed.

## Context loaded and evidence provenance

- Repository policy: `AGENTS.md` and `docs/governance/feature-development-workflow.md` from `dev-ai-om/main @ 8b42abe87645006485325af7352e46b180db83f3`.
- Cognition context: `docs/cognition/README.md`, `loading-policy.md`, `kb.md`, `project-cognition.md`, `product-cognition.md` and `authoring-standard.md`. These documents cite an older AI-PM context baseline (`c966f7ca421691e0676ccd965f38b81b46a35fa5`); they were used only for domain-boundary orientation, not as evidence of current code behavior.
- Domain decision and existing producer inventory: `docs/dev/decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md` §17 and §19–20, read at the same `dev-ai-om/main` baseline. The Owner-confirmed model remains authoritative; this review does not reopen it.
- Current implementation evidence was re-read at `ai-pm/master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d`. The current migration chain consists of the squashed `0001_baseline.sql` plus follow-up migrations `0002`–`0062`.

### Source evidence index

- [Migration baseline](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql) — Requirement, Task, Milestone, principal and existing key/FK definitions.
- [WorkObjectEntry migration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0051_pa05_work_item.sql) — current `core.work_item` target-type CHECK.
- [Task command executor](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/command_executor/executor.rs) — single/batch command paths and `sign_acceptance` transaction.
- [TaskPlan materialization](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/task_plan.rs) — direct Task INSERT and current `PlanTaskDraft` contract.
- [Shared Task creation service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pm_write/task.rs) — REST/Discovery shared create path.
- [Repository import proposal](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/project_import/proposal.rs) — proposal/approval creation; no direct `delivery.*` writes, approved Task creation converges on `CreateTasks`.
- [SignAcceptance red-line tests](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/tests/command_executor.rs) — AI actor rejection and trusted human approval path.

## Executive conclusion

**DEV-PLAN-002 V1.0 is not ready to be approved as an implementation specification.** The overall domain decomposition is coherent and the proposed additive-first rollout is directionally sound, but several database invariants could be bypassed, and two existing implementation boundaries are not fully accounted for.

The findings below require specification-level corrections before Owner approval. They do not invalidate the Owner-confirmed Domain Model V1.0 in DEV-DECISION-003 §17.

## Findings

### F-01 — P1: Deferred Primary WorkPackage invariant can be bypassed by changing the assignment table

**Evidence**

- Current `delivery.task` is a separate aggregate table with project/tenant scope and no WorkPackage assignment.
- DEV-PLAN-002 §4.8 proposes a deferred constraint trigger on Task insert/classification changes.
- The proposed invariant is also affected by INSERT/UPDATE/DELETE on `delivery.work_package_task`.

**Problem**

A deferred trigger attached only to `delivery.task` does not run when an existing delivery Task's assignment row is deleted or moved. Such a transaction could commit a delivery Task with zero Primary WorkPackages while the Task row itself was untouched.

**Required specification correction**

- Attach deferred constraint triggers to both `delivery.task` and `delivery.work_package_task`.
- On assignment INSERT/UPDATE/DELETE, validate both affected Task IDs at transaction end.
- Serialize validation/mutation using the Task row lock or one documented shared write protocol.
- Reject new Task inserts classified as `legacy_unclassified`; that value is reserved for rows present before enforcement.
- Test deletion, reassignment, classification change, multi-statement same-transaction insertion, and rollback.

### F-02 — P1: Accountable Owner uniqueness does not enforce the required existence invariant

**Evidence**

- Existing `core.principal.kind` distinguishes `human`, `dev_agent`, `ai_pm` and `service`.
- Existing Requirement lifecycle uses `delivery.requirement.lifecycle_status`.
- DEV-PLAN-002 §4.9 proposes partial unique indexes for current Accountable Owner rows.

**Problem**

A partial unique index enforces *at most one* current owner; it does not ensure *at least one* owner for every Requirement/WorkPackage. The Owner-confirmed Domain Model V1.0 says each object has one current Accountable Owner; the persistence design must not create an ownerless draft exception by default. The human-principal rule also cannot be enforced by a simple FK to `core.principal(id)`.

**Required specification correction**

- Define the eligible active lifecycle states that require an Accountable Owner.
- Add deferred checks covering parent INSERT/status changes and responsibility assignment INSERT/UPDATE/DELETE; require one current owner from object creation throughout its lifecycle unless the Owner separately changes the domain decision.
- Lock the parent row while replacing an owner; validate exactly one current owner at commit.
- Enforce `core.principal.kind = 'human'` and `is_active = true` at the database boundary (trigger or constrained write function), not only in a best-effort UI check. Also prevent a currently assigned Owner principal from being deactivated or changed to a non-human kind until a valid replacement is committed.
- Test owner deletion, owner replacement, concurrent replacement, non-human/inactive principal, and activation without an owner.

### F-03 — P1: Milestone acceptance extension must be integrated with the actual SignAcceptance implementation

**Evidence**

- Current `delivery.milestone` contains `id/project_id/name/planned_at/status/revision/tenant_id`; no revisioned acceptance baseline, criterion set or formal acceptance record exists in the inspected baseline.
- `ProjectCommand::SignAcceptance` carries `project_id`, `milestone_id` and `expected_revision`.
- Current `PgCommandExecutor::sign_acceptance` locks the Milestone, checks the optimistic revision, sets `status = 'accepted'`, increments revision and writes an audit row. It does not inspect acceptance criteria/evidence or insert a durable acceptance record.
- The existing red-line test rejects AI actors and allows a human through `CommandSource::RedlineApproval`.

**Problem**

The proposed acceptance tables are not sufficient by themselves. Unless the existing command's transaction is explicitly extended, the system can continue accepting a Milestone without checking the new approved baseline or required evidence. The current command also has no explicit idempotency key in its payload.

**Required specification correction**

- Make the existing SignAcceptance transaction the single formal acceptance write path; no parallel endpoint or bypass.
- Under the Milestone row lock, verify the current approved acceptance revision, all required criteria and evidence, and the expected Milestone revision.
- Persist `accepted_by`, `accepted_at`, the exact acceptance revision and immutable evidence links in the same transaction as the status/revision update and audit.
- Define idempotency against the trusted RedlineApproval identity (or another stable approval identity); repeated delivery must return the original result rather than create another acceptance.
- Ensure a new acceptance baseline changes the Milestone optimistic revision so a previously prepared approval cannot sign a different baseline.
- Preserve the existing human-only red-line gate. Add tests for missing evidence, stale baseline, AI/service actor, duplicate approval delivery and atomic rollback.

### F-04 — P1: Optional WorkObjectEntry registration requires an existing CHECK constraint migration

**Evidence**

- `migrations/0051_pa05_work_item.sql` defines `core.work_item.ck_work_item_target` with only `task`, `requirement` and `adr`.
- `core.work_item` is the registry/activity projection, not the WorkPackage aggregate.

**Problem**

DEV-PLAN-002 §6 M2 proposes optional WorkObjectEntry registration for WorkPackage creation, but does not explicitly update the existing target-type CHECK constraint. A WorkPackage registration using `target_type = 'work_package'` would fail against the current schema.

**Required specification correction**

If WorkObjectEntry registration is retained, explicitly include a forward migration to extend `ck_work_item_target` with `work_package`, preserve the existing unique target identity, and create the registry entry/activity in the same transaction as WorkPackage creation. If registration is deferred, state that it is out of scope for the first implementation slice.

### F-05 — P1: TaskPlan materialization lacks a stable WorkPackage identity in its approved revision contract

**Evidence**

- `PlanTaskDraft` currently carries task key/title/description/acceptance criteria/dependencies/repository IDs/priority/change; it has no Primary WorkPackage identity.
- `task_plan::materialize_plan` inserts directly into `delivery.task` in its own transaction and does not call the shared `pm_write::create_task` path.
- The command executor also has distinct single-Task and batch-Task command handlers; Discovery and human REST currently converge on `pm_write::create_task`.

**Problem**

The requirement that every newly materialized delivery Task has exactly one Primary WorkPackage cannot be met by merely adding a generic assignment service to the REST path. The approved TaskPlan revision itself must carry or resolve an immutable, stable WorkPackage identity, and materialization must create the Task and assignment atomically.

**Required specification correction**

- Define the exact TaskPlan revision field/representation for the Primary WorkPackage reference.
- Validate that the referenced WorkPackage belongs to the same tenant/project and is in an eligible lifecycle state.
- Include the WorkPackage identity in the approved plan revision hash/baseline; do not infer it from Task title, Requirement or repository.
- Update TaskPlan materialization to insert the Primary assignment in the same transaction as the Task, criteria, dependencies and revision snapshot.
- Add a TaskPlan idempotency test proving repeated materialization creates neither duplicate Tasks nor duplicate assignments.

### F-06 — P2: Task classification exception is missing a concrete persisted reason field

**Problem**

The specification requires an administrative Task to carry a non-empty classification reason, but §4.8 does not name the physical column or audit record that stores it. The existing nullable `delivery.task.task_type` is not a safe substitute for a classification/exception reason.

**Required specification correction**

Name the classification and reason columns (or an equivalent append-only classification record), define who may classify a Task as administrative, and test that changing the classification preserves actor/reason history. Do not infer administrative status from Task type, title or missing links.

### F-07 — P2: Task producer inventory needs symbol-level provenance and a conditional status for unverified paths

**Problem**

The producer list must distinguish Task-originating workflows from independent SQL writers. Current source evidence shows `project_import::propose_import` writes proposal/approval records and emits `CreateTasks` commands; it does not directly write `delivery.task`. The approved import therefore converges on the existing batch command-executor writer. REST and Discovery share `pm_write::create_task`, while TaskPlan has a direct SQL insertion path.

**Required specification correction**

Add a producer matrix with exact source symbol, whether it creates a Task or only a proposal, transaction owner, assignment insertion point and test location. Carry WorkPackage identity through the import proposal into the approved `CreateTasks` command; do not treat import as an independent SQL writer. Do not count REST and Discovery's shared service twice. Keep future MCP writers conditional until an independent Task-write path exists.

## Review of the principal design choices

- **WorkPackage decomposition DAG:** the project-scoped transaction lock + recursive reachability check + database guard is the correct direction. The executable DDL must put lock acquisition before cycle traversal in the trigger/write function and ensure every edge mutation uses the same protocol. Opposite-edge concurrency tests are mandatory.
- **Tenant/project integrity:** the existing schema has a mix of `(tenant_id,id)`, `(project_id,id)` and relationship-specific composite keys. The implementation DDL must use actual unique FK targets and may need additional unique indexes; a prose statement that every table is scoped is not itself enforcement.
- **Requirement revision pinning:** existing `delivery.requirement_revision` has `UNIQUE(requirement_id,id)`; current `delivery.requirement.current_revision_id` and `task_requirement` already use revision-anchored keys. The proposed WorkPackage link should reuse this ownership anchor and preserve explicit re-baselining.
- **Markdown + Git authority:** the specification correctly avoids a second authoritative WorkPackage body in PostgreSQL. The concrete document adapter remains an implementation-time dependency.
- **Outbox:** not adding WorkPackage events in this specification is appropriate. No event should be introduced until producer, consumer, version, replay and idempotency contracts are separately complete.

## Review disposition and required follow-up

1. DEV-PLAN-002 V1.0: **NOT READY FOR IMPLEMENTATION APPROVAL**.
2. Apply the corrections in F-01 through F-07 to a revised proposed specification.
3. V1.1 was subsequently approved by the Owner as the implementation design baseline on 2026-12-08. Before implementation, complete executable DDL/FK and exact-head compatibility review, then create and explicitly activate a separately scoped implementation Task.
4. Keep DEV-TASK-028 Proposed/inactive.
5. No AI-PM source, schema, migration, API, MCP, UI or Outbox runtime change is authorized by this review.

This report is an independent design review record, not Owner approval, implementation authorization, final acceptance or release approval.
