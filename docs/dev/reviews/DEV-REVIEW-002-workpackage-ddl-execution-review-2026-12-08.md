# DEV-REVIEW-002 — WorkPackage Executable DDL and PostgreSQL Constraint Review

- Review date: 2026-12-08
- Review type: read-only executable-DDL / PostgreSQL integrity review
- Reviewed design: [DEV-PLAN-002 — WorkPackage Persistence and Migration Specification V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md)
- Domain authority: [DEV-DECISION-003 §17 — Domain Model V1.0](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md#17-owner-decision--domain-model-v10-baseline-confirmed-2026-12-08)
- Prior specification review: [DEV-REVIEW-001](DEV-REVIEW-001-workpackage-persistence-spec-2026-12-08.md)
- Source repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Exact source baseline: [`1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d) (`master`)
- Source tree: `80bde5890d476e05685a0ca53e7c1a3a454558a2`
- Documentation repository baseline: `Idevance/dev-ai-om main @ 08d327910bbfb5939d1f48afabaaf9428020530d`
- Scope: physical key/FK targets, PostgreSQL constraint mechanics, concurrency, deferred invariants, Task producer compatibility, TaskPlan hash binding, Milestone acceptance persistence, WorkObjectEntry registration, migration lock/rollback posture.
- Method: inspected current source branch metadata/tree, relevant baseline and follow-up migrations, Task producer code, TaskPlan materialization, command execution/compensation, WorkObjectEntry code, and the approved design/decision/review documents. No source write, migration execution, live database inspection, or test execution was performed.

## 1. Executive conclusion

**DEV-PLAN-002 V1.1 is a coherent approved design baseline, but it is not yet an executable DDL package.** The current source HEAD is unchanged from the approved specification's source baseline. The review identified DDL-level gaps and an Owner-cardinality conflict; the latter was explicitly resolved by the Project Owner's 2026-12-08 selection of exactly one current Accountable Owner, now recorded in DEV-DECISION-003 §23.

Disposition: **NOT READY FOR EXECUTABLE DDL FREEZE — TECHNICAL DDL CORRECTIONS REQUIRED.**

The Domain Model V1.0 decisions are not reopened. In particular, the WorkPackage DAG, typed Requirement/WorkPackage responsibilities, Primary WorkPackage rule for new delivery Tasks, Milestone-owned acceptance and human-only SignAcceptance boundary remain the governing direction.

This report is not a production migration, does not authorize implementation, and does not activate an implementation Task.

## 2. Baseline verification and context provenance

### 2.1 Exact-head verification

The current `ai-pm/master` branch endpoint resolves to:

`1e85c77d75cf145838f1068f3c1850fe07261f3d`

This is exactly the source SHA recorded by DEV-PLAN-002 V1.1 and DEV-REVIEW-001. The recursive source tree contains 4,284 entries and the migration chain remains `migrations/0001_baseline.sql` plus `migrations/0002` through `migrations/0062_project_lifecycle_deleted.sql`. No WorkPackage table or WorkPackage-specific migration exists in this source tree.

The latest `dev-ai-om/main` HEAD at review start was `08d327910bbfb5939d1f48afabaaf9428020530d`.

### 2.2 Governance and cognition context loaded

Read from `dev-ai-om/main`:

- `AGENTS.md` — repository authority, cognition-first loading, mainline-only workflow, approval boundary.
- `docs/governance/feature-development-workflow.md`.
- `docs/cognition/README.md`, `loading-policy.md`, `kb.md`, `project-cognition.md`, `product-cognition.md`, and `authoring-standard.md`.
- DEV-PLAN-002 V1.1, DEV-DECISION-003 §17–22, DEV-REVIEW-001, and the Plans/Reviews indexes.

Cognition context establishes the boundaries relevant to this review:

- KB owns reusable knowledge documents/revisions and retrieval evidence; published revision authority must be retained.
- PC means Product Cognition; ProjC means Project Cognition. Their formal publication/confirmation authority remains human-governed.
- WorkPackage evidence may reference KB/PC/ProjC, but must not take over those domains' content or confirmation authority.
- Cross-project and cross-tenant reads/writes remain deny-by-default.

The cognition documents cite an older source context baseline and were used for domain boundaries only. Current code claims below use the exact `ai-pm` HEAD above.

### 2.3 Primary source evidence

- [Baseline schema](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql)
- [TaskPlan domain migration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0011_task_plan_domain.sql)
- [WorkObjectEntry migration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0051_pa05_work_item.sql)
- [WorkObjectEntry target expansion](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0052_issue_risk_blocker.sql)
- [Task command executor](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/command_executor/executor.rs)
- [Task compensation path](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/command_executor/compensation.rs)
- [Execution context and command source](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/command_executor/mod.rs)
- [TaskPlan materialization](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/task_plan.rs)
- [Shared Task creation service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pm_write/task.rs)
- [WorkObjectEntry application registry](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/work_item.rs)
- [Repository import proposal path](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/project_import/proposal.rs)

## 3. Findings

### F-01 — P1 — RESOLVED BY OWNER: Accountable Owner cardinality

**Evidence and resolution**

- DEV-DECISION-003 §17.1 originally stated the upper bound: at most one current Accountable Owner.
- DEV-PLAN-002 V1.1 §4.9 specified exactly one current Accountable Owner from object creation.
- On 2026-12-08, the Project Owner explicitly selected option A: **exactly one current Accountable Owner from creation**. The clarification is recorded in DEV-DECISION-003 §23 and is now the controlling domain decision.

**Final invariant**

- Partial unique index/constraint: at most one current Accountable Owner.
- Deferred existence check: at least one current Accountable Owner at transaction commit.
- Aggregate creation and initial Owner assignment must commit atomically.
- Owner replacement closes the old assignment and inserts the new one in one transaction.
- Current Owner must be an active human principal; principal deactivation/type conversion is blocked until replacement.

**Disposition**

The authority conflict is resolved. The database implementation mechanics remain part of the DDL work and must be covered by deferred-trigger, parent-row serialization, owner-replacement race and principal-deactivation race tests. No further Owner choice is required for this invariant.

### F-02 — P1: Existing FK target keys do not satisfy the new tenant/project composite references

**Evidence**

The current baseline provides:

- `core.project`: `UNIQUE (tenant_id, id)` — sufficient for the project-scope FK.
- `delivery.requirement`: separate `UNIQUE (tenant_id, id)` and `UNIQUE (project_id, id)`, but no `UNIQUE (tenant_id, project_id, id)`.
- `delivery.requirement_revision`: `UNIQUE (tenant_id, id)` and `UNIQUE (requirement_id, id)`, but no four-column target including tenant, project and owning Requirement.
- `delivery.task`: separate tenant/id and project/id unique keys, but no tenant/project/id target.
- `delivery.milestone`: separate tenant/id and project/id unique keys, but no tenant/project/id target.

A primary key on `id` does not let a composite FK reference an arbitrary subset of that primary key plus other columns; PostgreSQL requires a matching unique/primary-key target for the referenced column list.

**Required DDL pattern**

Create exact unique anchors on existing referenced tables before adding the new FKs. Since `id` is already globally unique, these indexes should not find duplicate triples, but building them on populated tables still has operational lock/IO implications.

Illustrative pattern (names and migration numbers are placeholders; this is not an executable migration):

```sql
-- Each CREATE INDEX CONCURRENTLY must run outside a transaction block.
CREATE UNIQUE INDEX CONCURRENTLY uq_requirement_tenant_project_id_idx
    ON delivery.requirement (tenant_id, project_id, id);

ALTER TABLE delivery.requirement
    ADD CONSTRAINT uq_requirement_tenant_project_id
    UNIQUE USING INDEX uq_requirement_tenant_project_id_idx;

CREATE UNIQUE INDEX CONCURRENTLY uq_requirement_revision_scope_id_idx
    ON delivery.requirement_revision
       (tenant_id, project_id, requirement_id, id);

CREATE UNIQUE INDEX CONCURRENTLY uq_task_tenant_project_id_idx
    ON delivery.task (tenant_id, project_id, id);

CREATE UNIQUE INDEX CONCURRENTLY uq_milestone_tenant_project_id_idx
    ON delivery.milestone (tenant_id, project_id, id);
```

Attach corresponding unique constraints using the created indexes. New WorkPackage tables should declare their exact composite unique keys inline. Add cross-table FKs with `NOT VALID` only where existing-row validation could be disruptive, then run `VALIDATE CONSTRAINT` before enforcement. Do not leave any new FK permanently unvalidated.

The implementation migration runner's non-transactional migration support must be verified before choosing `CREATE INDEX CONCURRENTLY`; otherwise use an explicitly planned maintenance window and document the blocking behavior.

### F-03 — P1: Milestone acceptance evidence has no criterion identity, despite requiring criterion-scoped evidence

**Evidence**

DEV-PLAN-002 §4.10 requires SignAcceptance to verify that every required acceptance criterion has valid criterion-scoped evidence. However, the proposed `milestone_acceptance_evidence` columns include the acceptance record and evidence reference but no `acceptance_criterion_id`.

**Impact**

The proposed table can prove that an acceptance record has evidence rows, but cannot prove which required criterion each evidence row satisfies. A query cannot reliably detect a required criterion with no evidence or distinguish evidence that was attached to the wrong criterion.

**Required correction**

Add a criterion identity to the evidence mapping, or introduce a dedicated acceptance-criterion/evidence join table. The FK must prove that the criterion belongs to the exact `acceptance_revision_id` frozen by the acceptance record. A robust composite target shape is:

- acceptance: `(tenant_id, project_id, milestone_id, acceptance_revision_id, id)`;
- criterion: `(tenant_id, project_id, milestone_id, acceptance_revision_id, id)`;
- evidence row: both `acceptance_id` and `acceptance_criterion_id`, with composite FKs to the same Milestone and acceptance revision.

The SignAcceptance transaction must evaluate evidence per required criterion and freeze the selected evidence set atomically.

### F-04 — P1: `legacy_unconfigured` acceptance baseline conflicts with the proposed status CHECK

**Evidence**

DEV-PLAN-002 §4.10 says existing Milestones receive an initial `legacy_unconfigured` acceptance revision during backfill. The same section lists `baseline_status` as only `draft / approved / superseded`.

**Impact**

A backfill inserting `legacy_unconfigured` rows would violate the proposed CHECK constraint.

**Required correction**

Either include `legacy_unconfigured` explicitly in the status domain and ensure it can never satisfy the “approved current baseline” check, or model the legacy-unconfigured condition with a separate explicit field/state that is consistent across DDL, read model and SignAcceptance guard. Do not backfill it as `draft` unless that semantic change is explicitly accepted.

### F-05 — P1: Task compensation currently hard-deletes Task rows; a RESTRICT Primary assignment FK would break compensation

**Evidence**

- `PgCommandExecutor::create_task` creates a Task and records `CompensationSpec::Delete { table: Task, target_id }`.
- `command_executor/compensation.rs` executes the compensation as `DELETE FROM delivery.task WHERE id = $1`.
- The current Task revision snapshot is removed through its existing Task FK cascade.
- DEV-PLAN-002 §3.1 generally prefers `ON DELETE RESTRICT` for durable domain relations.

**Impact**

If `delivery.work_package_task` references `delivery.task` with RESTRICT, compensating a newly created Task that already has a Primary WorkPackage assignment will fail. If it cascades without an explicit exception, the relation may be silently removed by a Task hard-delete path.

**Required correction**

Specify the compensation behavior before selecting the FK action. Acceptable patterns include:
- extend the Task compensation transaction to explicitly remove the Primary assignment under a documented compensation-only path, with the compensation audit capturing the relation removal; or
- define a narrowly scoped cascade exception for this ephemeral Task-to-WorkPackage association, and prove that ordinary domain deletion remains prohibited.

Add a test that creates a Task plus assignment, executes compensation, and verifies the Task, Task revision, assignment and audit state are consistent. The deferred Task-assignment trigger must treat a compensated-away Task as absent, not as a delivery Task missing its assignment.

### F-06 — P1: WorkObjectEntry requires a seventh target type in both SQL and Rust

**Evidence**

- Migration 0051 initially allowed `task / requirement / adr`.
- Migration 0052 subsequently expanded `core.work_item.ck_work_item_target` to six types: `task / requirement / adr / issue / risk / blocker`.
- Current `work_item::TARGET_TYPES` and `target_title` likewise support those six types.
- Neither the current SQL CHECK nor the Rust registry includes `work_package`.

**Correction to prior review context**

The current constraint is not still the original three-value constraint from 0051; migration 0052 already expanded it to six. The WorkPackage registration extension must therefore preserve all six existing values and add `work_package` as the seventh.

**Required action**

If registration is in the first implementation slice:
- add a forward migration replacing the current six-value CHECK with the seven-value CHECK;
- add `work_package` to `TARGET_TYPES`;
- add a WorkPackage title resolver to `target_title`;
- ensure registry entry/activity creation shares the WorkPackage creation transaction.

If registration is deferred, defer all SQL and Rust registration changes together. Do not add only the CHECK.

### F-07 — P1: DAG acyclicity needs one database-enforced project serialization protocol

**Evidence**

DEV-PLAN-002 §4.6 correctly rejects application-only recursive checks because concurrent transactions can jointly create a cycle.

**Executable PostgreSQL design recommendation**

Use one project-scoped transaction lock shared by every active-edge INSERT/endpoint UPDATE/closure path. A dedicated `delivery.work_package_graph_lock(tenant_id, project_id)` row locked `FOR UPDATE` is the most explicit operational option. A transaction-scoped advisory lock keyed deterministically from tenant/project is also safe; hash collisions can cause harmless extra contention, not a missed lock for the same project.

After acquiring the lock, for proposed edge `parent → child`, recursively traverse active outgoing edges starting at `child`. Reject if `parent` is reachable. Use `UNION` (deduplicating visited nodes) rather than an unbounded `UNION ALL`. For UPDATE, exclude the old edge from the reachability query or, preferably, disallow endpoint mutation and model a change as closing the old edge plus inserting a new edge.

The guard must be a database trigger or a single privileged write function used by every writer. Keep the composite tenant/project FKs as the first isolation boundary. Add concurrent opposite-edge and longer-cycle integration tests against PostgreSQL; a unit test of the recursive query alone is insufficient.

### F-08 — P1: Deferred Primary WorkPackage enforcement must validate both sides and all producer paths

**Evidence**

DEV-PLAN-002 §4.8 and DEV-REVIEW-001 F-01 correctly require deferred constraint triggers on both `delivery.task` and `delivery.work_package_task`.

**Required implementation contract**

- Task INSERT/classification UPDATE schedules a final-state check at transaction commit.
- Assignment INSERT/UPDATE/DELETE schedules checks for every affected Task ID, including both OLD and NEW IDs when an endpoint changes.
- The deferred function queries final transaction state; it does not trust the event's OLD/NEW snapshot as the final assignment count.
- Delivery Task: exactly one assignment. Administrative Task: zero assignments and a non-empty reason. Legacy-unclassified: pre-enforcement rows only; reject new inserts after producer rollout.
- Keep a task-side unique constraint/primary key on the assignment table to enforce “at most one” immediately.
- Serialize validation against the Task row or a single documented equivalent protocol. Multi-Task writers should lock Task rows in deterministic order before inserting assignments to reduce deadlock risk.

The known writer inventory remains:
1. Human REST and AI Discovery share `pm_write::create_task`.
2. Planner single `ProjectCommand::CreateTask` uses `PgCommandExecutor::create_task`.
3. Cold-start batch `ProjectCommand::CreateTasks` uses `PgCommandExecutor::create_tasks`.
4. Approved TaskPlan materialization is a separate direct SQL writer.
5. Repository import writes proposals/approval records and converges on `CreateTasks`; it is not an independent SQL Task writer.
6. No independent MCP Task-creation writer was identified.

Do not enable the deferred trigger until every producer is upgraded and the M4 observation report is clean for new delivery Tasks.

### F-09 — P1: Owner eligibility needs a race-safe principal guard, not only a partial unique index

**Evidence**

The current `core.principal` has `kind` values `human / dev_agent / ai_pm / service` and an `is_active` flag. A normal FK to `core.principal(id)` does not prove that a current Accountable Owner is an active human.

**Required DDL/service protocol**

- Retain a partial unique index for at-most-one current Accountable Owner.
- On Owner assignment, lock the parent Requirement/WorkPackage row and read the principal `FOR SHARE`; require `kind='human' AND is_active=true` before inserting the current assignment.
- Add a database guard for changes to `core.principal.kind/is_active` that rejects deactivation or conversion while the principal remains a current Accountable Owner.
- Use a consistent lock order and test assignment-vs-deactivation races.
- Preserve closed assignment rows; replace an Owner by closing the old assignment and inserting the new one in one transaction.

The Owner has confirmed exactly one current Owner (DEV-DECISION-003 §23). The deferred check is therefore required: cover parent INSERT/status changes and assignment INSERT/UPDATE/DELETE, with parent-row serialization and final-state counting.

### F-10 — P1: TaskPlan identity must be part of the approved revision content and materialization transaction

**Evidence**

- Current `PlanTaskDraft` has key/title/description/acceptance criteria/dependencies/repository IDs/priority/change, but no WorkPackage identity.
- `task_plan` computes `content_hash_of(&content)` from the serialized revision content.
- `materialize_plan` directly inserts `delivery.task` and is a separate transactional Task writer.

**Required action**

Add a stable `primary_work_package_id` (or equivalent typed immutable reference) to every approved delivery TaskPlan entry. It must be serialized into the revision content before `content_hash_of` is computed, so approval pins the exact package identity. During materialization validate tenant, project and WorkPackage lifecycle, then insert the Task and Primary assignment in the same transaction. Repeated materialization must remain idempotent and must not silently rebind an existing Task to a different package.

### F-11 — P2: WorkPackage Markdown/Git document adapter is not yet physically selected

DEV-PLAN-002 correctly forbids a competing SQL body store and requires reuse of the canonical Markdown/Git document identity. It does not yet select the physical reference shape or exact FK target.

Before final DDL, select the existing canonical document/repository adapter and prove:
- repository identity is tenant/project scoped;
- document path/doc_key identity is stable;
- revision pins carry immutable commit SHA and content hash;
- the reference survives repository rename/move or documents how such changes create a new revision;
- no second generic document store is introduced.

This is an implementation-time technical gate already acknowledged by DEV-PLAN-002 §9; it is not permission to invent a parallel store.

### F-12 — P2: Milestone acceptance idempotency can reuse the trusted approval identity, but the transaction must check it before the revision guard

**Evidence**

`ExecutionContext` already carries `CommandSource::RedlineApproval { approval_id }`. Current `sign_acceptance` does not use that identity; it only locks the Milestone, checks expected revision, sets `status='accepted'`, increments revision and writes audit.

**Required action**

Persist the trusted `approval_id` on the immutable acceptance record with a unique constraint and a same-tenant/project reference to the approval request. On redelivery, look up the acceptance by approval identity before applying the expected-revision check; return the original acceptance result when the same approval has already succeeded. For a first delivery, lock the Milestone, verify the current approved acceptance revision and criterion evidence, then persist acceptance, evidence, status/revision and audit in one transaction. Preserve the existing human-only red-line guard.

A separate lifecycle/reopening rule is still needed to define whether the same acceptance baseline can be accepted again after a Milestone is reopened. Do not guess a uniqueness key that silently prevents a legitimate future lifecycle.

### F-13 — P2: Temporal relationship history needs explicit non-overlap rules

The partial unique indexes proposed for current Requirement realization and current Accountable Owner rows prevent duplicate current rows, but they do not by themselves prevent overlapping historical validity intervals.

Use a parent-row lock plus database trigger/write function to reject overlapping intervals for the same typed relationship/role. An exclusion constraint using range types and `btree_gist` is another option only if extension availability and migration ownership are verified. Prefer immutable history: close the old row and insert a new row; do not rewrite the old target revision/principal.

### F-14 — P2: WorkPackage outcome transition needs an explicit evidence guard boundary

The approved model defines `outcome_achieved` by required criteria and valid evidence. The table contract says the timestamp is set by a guarded transition, but the physical enforcement boundary is not fully specified.

Define one transition service/database function that locks the WorkPackage, pins the current revision, verifies all required criteria and acceptable evidence/authority, then updates status and timestamp with revision CAS and audit. Prevent alternate direct status writes from bypassing this guard. Do not treat a percentage or child Task completion count as authoritative outcome evidence.

## 4. Recommended physical constraint map

The following is the minimum physical-key map to carry into executable DDL:

| Object / relation | Required target key or invariant |
|---|---|
| `core.project` | Existing `(tenant_id, id)` |
| `delivery.requirement` | Add `(tenant_id, project_id, id)` unique anchor |
| `delivery.requirement_revision` | Add `(tenant_id, project_id, requirement_id, id)` unique anchor |
| `delivery.task` | Add `(tenant_id, project_id, id)` unique anchor |
| `delivery.milestone` | Add `(tenant_id, project_id, id)` unique anchor |
| `delivery.work_package` | PK `id`; unique `(tenant_id, id)`, `(tenant_id, project_id, id)`, and project-local code |
| `delivery.work_package_revision` | Unique `(tenant_id, project_id, work_package_id, id)` and `(tenant_id, project_id, work_package_id, revision_no)` |
| `work_package_requirement` | Composite FKs to WorkPackage and Requirement; revision FK includes the owning Requirement |
| `work_package_decomposition` | Two composite WorkPackage FKs + DB-enforced project DAG lock/cycle guard |
| `work_package_milestone` | Composite FKs to WorkPackage and Milestone |
| `work_package_task` | Task-side unique/PK assignment + composite FKs to Task and WorkPackage |
| Typed responsibility tables | Composite object FK, principal FK, partial unique current Owner index, active-human principal eligibility guard, and mandatory deferred exactly-one check |
| Milestone acceptance tables | Composite Milestone/revision/criterion/acceptance anchors; criterion-scoped evidence FK; approval-identity uniqueness |

All new project-owned relation rows must carry both `tenant_id` and `project_id`. Do not rely on an application-only project filter where a composite FK can enforce the boundary.

## 5. Migration and operational sequence

Retain DEV-PLAN-002's M0–M6 sequence. The executable DDL package should refine it as follows:

1. **M0 — Preflight:** re-read exact `master` and migration head immediately before implementation; inspect the deployed database for drift (this review did not inspect a live DB); verify SQLx migration transaction behavior, extensions, existing indexes, triggers, RLS and lock budgets.
2. **M1 — Additive foundation:** add unique target anchors to existing tables; create the 14 logical WorkPackage/relationship/responsibility/acceptance tables; add compatible nullable Task classification columns; add new FKs and checks. No Primary WorkPackage hard gate yet.
3. **M2 — Services:** implement WorkPackage root/revision, evidence, responsibility, DAG and Milestone acceptance services; decide the document adapter and WorkObjectEntry registration slice.
4. **M3 — Producer rollout:** update REST/Discovery shared service, Planner single/batch commands, TaskPlan materialization and Repository Import proposal propagation. Keep each Task and assignment in one transaction. Preserve the MCP no-writer finding unless a new writer is introduced.
5. **M4 — Evidence-based backfill/observation:** no inferred historical WorkPackage or Owner mappings. Produce a reproducible manifest and read-only invariant report. Owner backfill gate is governed by DEV-DECISION-003 §23: every persisted Requirement/WorkPackage must have exactly one evidence-backed or human-confirmed eligible Owner before enforcement.
6. **M5 — Enforcement:** only after all producers are deployed and observed clean, set new Task classification defaults, reject new legacy classification, activate deferred Task-assignment checks, DAG guard and the Owner rule selected by the Owner.
7. **M6 — Stabilization:** preserve history; remove compatibility paths only in separately reviewed changes.

Operational notes:
- `CREATE INDEX CONCURRENTLY` cannot run inside a transaction block. Verify the migration framework's explicit non-transactional migration support before using it.
- For existing populated tables, create unique target indexes before adding FKs that reference them. Add new FKs as `NOT VALID` only where needed to reduce initial validation impact, then validate before enforcement.
- Measure index build IO, lock acquisition time, FK validation duration and trigger overhead on a production-like copy.
- No destructive down migration; use forward repair, feature gates and compensating records.
- Backups and restore rehearsal are mandatory before production rollout.

## 6. Required test evidence before DDL freeze

At minimum, the implementation Task must require PostgreSQL integration tests for:

- cross-tenant and cross-project FK rejection for every relation;
- current-revision pointers that reference another aggregate's revision;
- approved Requirement revision pinning and explicit re-baseline;
- concurrent opposite-edge DAG insertion, longer cycles and valid multi-parent graphs;
- Task assignment insertion/deletion/reassignment with deferred checks on both tables;
- legacy Task retention, explicit administrative reason, and rejection of new legacy-classified Tasks;
- Owner replacement races, non-human/inactive principals and principal deactivation/type-change races;
- Milestone criterion-to-evidence coverage, stale baseline/revision, missing evidence, duplicate approval delivery and atomic rollback;
- TaskPlan hash changes when the WorkPackage identity changes;
- Task compensation after Task+assignment creation;
- WorkObjectEntry seven-value CHECK/application allowlist alignment if registration is included;
- backup/restore, migration retry and non-transactional index-build recovery.

## 7. Open gates and required Owner action

### Owner decision status

F-01 is resolved. The Project Owner selected **exactly one current Accountable Owner from creation**; see DEV-DECISION-003 §23. This rule is now the governing design invariant.

### Technical gates

The implementation design must also settle:
- the canonical WorkPackage Markdown/Git document adapter;
- criterion-scoped Milestone acceptance evidence storage;
- the legacy-unconfigured Milestone baseline representation;
- Task compensation cleanup/cascade behavior;
- Milestone reopen/re-accept uniqueness semantics;
- the exact non-transactional migration strategy and production lock budget.

## 8. Authorization and status

- DEV-PLAN-002 V1.1 remains the **Owner-approved design baseline**.
- DEV-REVIEW-002 is a DDL compatibility review, not a replacement domain decision.
- This report does not authorize AI-PM source edits, SQL migrations, database writes, API/MCP/UI/Outbox changes, PR merge, deployment or release.
- No implementation Task is created or activated by this review.
- No live database was inspected and no DDL or test was executed.
- After the remaining technical gates are resolved and executable DDL is frozen, a separately scoped implementation Task must be created and explicitly activated by the Owner before implementation begins.

**Final disposition: NOT READY FOR EXECUTABLE DDL FREEZE. F-01 OWNER DECISION RESOLVED; TECHNICAL DDL FINDINGS REMAIN OPEN.**


## 9. Technical disposition addendum — 2026-12-08

> This addendum refines the technical recommendations after inspecting the current `Idevance/ai-pm/master` at `1e85c77d75cf145838f1068f3c1850fe07261f3d`. It is a review recommendation, not an Owner decision, executable DDL approval, or implementation authorization.

### 9.1 F-03 — criterion-scoped acceptance evidence: recommended resolution

Make criterion identity mandatory on every acceptance-evidence association. The logical row must carry the full scope needed to prove that the evidence belongs to the same tenant, project, Milestone, acceptance revision, and criterion. Add a composite FK to the corresponding `milestone_acceptance_criterion` anchor, and a composite FK to the acceptance record. A criterion may have multiple evidence rows; one evidence item may support multiple criteria only through separate explicit association rows.

The acceptance transaction must verify that every required criterion in the pinned approved baseline has at least one admissible evidence association. A generic Milestone-level evidence pointer is insufficient. The immutable acceptance snapshot records the exact criterion/evidence pairs used for the verdict.

**Disposition:** design-level defect has a concrete resolution; carry the composite-key shape into the executable DDL package and integration tests.

### 9.2 F-04 — `legacy_unconfigured` baseline: recommended resolution

Keep `legacy_unconfigured` as an explicit baseline status. Do not coerce it to `draft`: an unconfigured historical Milestone is not equivalent to a newly authored baseline awaiting review.

The allowed status domain should include at least `legacy_unconfigured`, `draft`, `approved`, and `superseded`. The `SignAcceptance` guard must require the exact current baseline to be `approved`; `legacy_unconfigured` can never satisfy acceptance readiness. Transition out of the legacy state requires explicit criteria authoring and the normal human approval path.

**Disposition:** design-level defect has a concrete resolution; include CHECK constraints and negative acceptance tests in the executable DDL package.

### 9.3 F-05 — Task compensation: recommended resolution

Preserve RESTRICT semantics for ordinary domain deletion. Do not add a broad cascade from Task to WorkPackage assignment.

For the existing explicit `CompensationSpec::Delete { table: Task }` path, extend the compensation transaction to:
1. lock and capture any Primary WorkPackage assignment for the target Task;
2. delete that assignment through the compensation-only path;
3. delete the Task (allowing its existing Task revision cleanup behavior);
4. write one rollback audit record whose before/after payload explicitly includes the removed assignment and deleted Task.

All steps must occur in the same transaction. The deferred assignment constraint must evaluate final state and ignore the compensated-away Task because it no longer exists. Ordinary deletion remains blocked by RESTRICT. Add a PostgreSQL integration test for Task + assignment compensation, including audit contents and rollback atomicity.

**Disposition:** preferred resolution selected by this review; implement only under the separately activated WorkPackage implementation Task.

### 9.4 F-12 — Milestone reopen/re-accept idempotency: recommended resolution

Use the trusted approval identity as the delivery idempotency key, with a unique constraint on `approval_id`. The acceptance command must look up an already completed acceptance by `approval_id` before checking `expected_revision`; a redelivery returns the original result.

A single approved acceptance baseline revision can produce at most one formal acceptance. Reopening a Milestone and seeking a later acceptance requires a new acceptance-baseline revision, explicitly approved through the existing human-only gate. The new acceptance has a new approval identity and references that new baseline. Never mutate or reuse the old immutable acceptance record.

**Disposition:** lifecycle semantics are sufficiently specified for DDL drafting; confirm the precise FK target for the trusted approval record during exact-head DDL review.

### 9.5 F-11 — canonical document adapter: refined, still OPEN

The source inspection confirms that the AI-PM `design` domain already exists:
- `design.design` is the Technical Design identity;
- `design.design_revision` is its revision;
- `design.adr` / `design.adr_revision` own ADR identity and decision revisions;
- `design.design_approval` owns design/ADR approval semantics;
- `design.implementation_baseline` owns the frozen implementation snapshot.

Therefore, a design specification must remain a Design / Design Revision business object; it must not be reclassified as a WorkPackage, PC object, or ProjC object. WorkPackages and Tasks should pin the relevant Design Revision and ADR revisions as execution basis. KB may index and retrieve the design material; PC and ProjC may link product/project cognition to it.

However, the current physical content adapters are not interchangeable:
- `design.design_revision.content` is JSONB and has no Git commit reference in the current DDL;
- legacy `ai.project_document` / `ai.document_revision` is Git-backed, but is a shared compatibility container used by multiple Platform/knowledge paths;
- current `kb.document_revision` and `projc.document_revision` store Markdown content in PostgreSQL; their Git-backed forms are target-state designs, not implemented facts;
- PC's current document revision is likewise PostgreSQL-backed, with PCGIT recorded as a deferred target.

This exposes a cross-domain authority mismatch against the governing Markdown + Git body-authority principle. Do not solve it by adding another generic document table to WorkPackage, by pointing WorkPackage at PC/ProjC document tables, or by treating the current KB table as Git-backed.

Before F-11 can close, the design must select one canonical Git-backed document identity/revision adapter for Design / WorkPackage specifications, define how Design Revision metadata pins that immutable document revision (commit SHA + content hash + path/doc key), and define the migration/compatibility boundary with the legacy `ai.project_document` adapter and KB/PC/ProjC target states. The existing `design.design_revision` JSONB body must not remain a second editable authority if Git is selected as canonical.

**Preferred resolution proposed for Owner decision:**
1. Keep `design.design` / `design.design_revision` as the canonical business identity and lifecycle for technical design documents; keep `design.adr` / `design.adr_revision` as the canonical decision objects.
2. Make Markdown in the project's canonical Git document repository the sole authoritative body. Add immutable Git reference metadata to the typed revision records (document key/path, commit SHA, content hash); do not create a second generic document table under WorkPackage.
3. Treat `design.design_revision.content` JSONB only as a derived/structured projection during compatibility transition, never as a second independently editable body authority. The migration plan must define how current JSONB bodies are reconciled with the Git revision before enforcement.
4. Give `delivery.work_package_revision` its own typed Git document reference using the same repository adapter/protocol. It remains a WorkPackage revision, not a Design object.
5. KB indexes and retrieves these documents and stores explicit source/evidence references; PC and ProjC link relevant product/project cognition to the typed Design/ADR/WorkPackage revision identities. None of those cognition domains becomes the owner of the Design/WorkPackage business lifecycle.
6. The Git repository adapter may be shared infrastructure, but document ownership, revision identity, approval and lifecycle remain in their respective business domains. Do not make the legacy `ai.project_document` row a new shared business authority.

This design preserves the user's Markdown + Git body-authority principle while keeping Design, WorkPackage, KB, PC and ProjC ownership separate. It also avoids making WorkPackage DDL depend on the not-yet-Git-backed `kb.document_revision`, `pc.document_revision` or `projc.document_revision` tables.

**Owner direction:** confirmed in the current review conversation on 2026-12-08. The business-ownership contract in items 1–6 above is now the governing architecture direction. This confirmation does not approve a particular migration or authorize implementation.

**Physical adapter recommendation after exact source review:**
- Reuse the existing `ai.project_document` / `ai.document_revision` pair strictly as the current Git artifact locator/commit ledger, not as the business identity, lifecycle, approval authority, or editable body store for Design, ADR, or WorkPackage.
- Typed business identity and lifecycle remain in `design.design`, `design.adr`, and `delivery.work_package`; their typed Revision rows own their own business version and approval state.
- Each typed Revision pins the immutable Git artifact revision using both `document_id` and `document_revision_id`. The pair must be validated within the same `tenant_id, project_id`; the referenced Git ledger row supplies `git_commit_sha` and raw-Markdown `content_hash`, while the parent document supplies `doc_key` and `canonical_path`.
- The typed Revision must not duplicate `git_commit_sha` / `content_hash` as independently writable copies. If query performance requires denormalized copies, enforce equality with a database trigger or remove the copies; the FK pair remains the source of truth.
- For `design.design_revision.content`, either remove the JSONB body in a separately reviewed migration or retain only a deterministic structured projection. If retained, rename/redefine its hash as a projection hash (e.g. `projection_hash`); the typed revision's canonical `content_hash` must mean the exact Git Markdown bytes (SHA-256 under the existing LF / autocrlf=false policy). Never compare a JSONB serialization hash to a Git blob hash.
- Business `version` / `revision_no` and Git ledger `revision_no` are separate counters. The typed revision pins the exact Git revision ID; do not assume the counters remain equal.
- Add or verify a unique composite anchor on `ai.document_revision(tenant_id, project_id, document_id, id)`; add a corresponding FK to `ai.project_document(tenant_id, project_id, id)` if the current physical schema does not already guarantee it. A bare revision UUID or application-only join is insufficient.
- Add a typed aggregate-to-document identity anchor on each business aggregate, then require every Revision to reference that same document identity. For example, Design identity → one document identity; Design Revision → that document plus one exact Git document revision. Apply the same pattern to WorkPackage. ADR follows its own identity/revision tables.
- Extend the legacy `doc_type` allowlist only if needed for a WorkPackage document classification; do not overload `architecture` or `knowledge` to imply WorkPackage lifecycle. The doc type remains descriptive metadata, never the typed business discriminator.
- `ai.document_revision.status` must not be interpreted as Design/ADR/WorkPackage approval or publication status. The typed domain's own revision and approval state is authoritative.
- No FK from WorkPackage to KB/PC/ProjC document tables. Those domains index or cite the typed business revision via explicit domain references and evidence links.

**Physical key verification against current `master` migration source:** the inspection read `migrations/0001_baseline.sql` from AI-PM master (blob SHA `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`) and `migrations/0010_design_domain.sql` (blob SHA `6345eb367ef317da333754f1dba8fd5c268383a9`), with the schema inventory used as corroboration:
- `ai.project_document` has `UNIQUE(tenant_id,id)` and `UNIQUE(project_id,id)`, but no `UNIQUE(tenant_id,project_id,id)`.
- `ai.document_revision` has `UNIQUE(tenant_id,id)`, `UNIQUE(document_id,id)`, and `UNIQUE(document_id,revision_no)`, but no `UNIQUE(tenant_id,project_id,document_id,id)`.
- Its existing document FK is `(project_id,document_id) → ai.project_document(project_id,id)`; its tenant/project FK separately targets `core.project(tenant_id,id)`. The proposed direct typed FK still requires the exact four-column unique anchor.
- `ai.project_document.doc_type` currently allows only `requirement`, `decision`, `architecture`, and `knowledge`.
- `design.design` has project-local unique code but no `(tenant_id,project_id,id)` identity anchor; `design.design_revision` has only `UNIQUE(design_id,version)`, with no tenant/project/design/revision composite anchor. The migration does not declare a same-project FK from the revision to its Design identity.

Therefore, the typed WorkPackage/Design revision FK proposal is **not yet executable**. Before adding typed references, the DDL package must add/verify the composite unique anchors on both Git ledger tables, strengthen the Git ledger's document FK to include tenant and project, and add the required tenant/project/aggregate/revision anchors to Design and WorkPackage. Do not assume UUID-only or project-only keys provide tenant isolation.

For WorkPackage documents, either add an explicit `work_package` value to the `doc_type` CHECK or keep a deliberately generic descriptive category with no business semantics; the former is clearer. This CHECK change must be coordinated with all current document writers/readers and tests. For Design and ADR, existing `architecture` and `decision` values can remain descriptive labels.

This is a compatibility-first adapter selection, not a declaration that `ai.project_document` is the desired forever-facing domain API. It avoids a new generic document store and avoids introducing a cross-domain Content Service, which the current knowledge-processing architecture explicitly defers. A future extraction/rename of the Git artifact ledger requires its own design and migration; it must preserve the same immutable reference contract.

**Important authority nuance:** the user-facing `dev-ai-om` repository remains the current Git authority for its own governance documents. A document is not automatically registered in an AI-PM project's `ai.project_document` ledger merely because it exists in dev-ai-om. Registration/import must explicitly bind it to the intended AI-PM Project and preserve the source repository/commit provenance. Do not copy or mirror it into a second editable authority.

**Disposition:** ARCHITECTURE DIRECTION CONFIRMED; PHYSICAL ADAPTER RECOMMENDATION IDENTIFIED. F-11 remains technically open only for exact-head DDL key verification, doc_type compatibility, and a precise external-source/import provenance contract. This is not implementation authorization.

### 9.6 Migration execution and operational gate

Current source confirms that `apps/pm-api/src/main.rs` executes `sqlx::migrate!("../../migrations").run(&pool)` during API startup, and the workspace dependency is SQLx 0.8. Thus migrations are startup-coupled and fail-fast rather than a separately operated deployment step.

SQLx 0.8 supports PostgreSQL non-transactional migrations using the exact file-prefix marker `-- no-transaction` (the marker must be the first bytes of the migration file). This permits `CREATE INDEX CONCURRENTLY` in a dedicated non-transactional migration; it does not make concurrent index creation safe to combine with unrelated transactional DDL. Use one concurrent-index statement per such migration file, and define recovery for an interrupted/invalid index before retry. The feature was introduced in SQLx 0.8.0 and is PostgreSQL-specific; see the [SQLx 0.8 changelog](https://github.com/transact-rs/sqlx/blob/main/CHANGELOG.md) and [migration source parser](https://github.com/transact-rs/sqlx/blob/main/sqlx-core/src/migrate/source.rs).

Recommended strategy:
1. Keep ordinary additive schema, constraints and trigger migrations transactional.
2. Put each large-table concurrent index build in its own `-- no-transaction` migration, with an explicit operational runbook to inspect `pg_index.indisvalid`, drop an invalid index concurrently, and retry safely.
3. Keep the migration runner's default advisory locking enabled; do not permit parallel application startups to race migrations.
4. Ensure the binary is rebuilt with the new migration embedded before deployment; `sqlx::migrate!` resolves migration files at compile time.
5. Keep production lock budgets, table sizes, index build duration, FK validation duration and live schema drift as pre-deployment evidence gates.

The non-transactional mechanism is supported by the selected SQLx major version; however, the production rollout window and lock/IO budgets remain unverified because this review has not inspected a live database.

**Disposition:** PARTIALLY RESOLVED — the technical mechanism is identified; operational budgets, migration retry rehearsal and live schema compatibility remain OPEN.

### 9.7 Updated gate summary

| Finding | Updated disposition |
|---|---|
| F-01 Owner cardinality | RESOLVED BY OWNER — exactly one active human Accountable Owner from creation |
| F-03 criterion-scoped evidence | Design-level resolution specified; carry into executable DDL |
| F-04 legacy baseline state | Design-level resolution specified; carry into executable DDL |
| F-05 Task compensation | Preferred transaction-level resolution specified; implementation test required |
| F-07 DAG serialization | Database project-lock + recursive cycle guard remains mandatory |
| F-08 Task Primary assignment | Both-side deferred checks and all producer rollout remain mandatory |
| F-09 Owner eligibility | Race-safe active-human guard + deferred exactly-one check remain mandatory |
| F-10 TaskPlan identity | WorkPackage identity must be hashed and materialized atomically |
| F-11 canonical document adapter | Owner-confirmed business ownership; reuse `ai.document_revision` as Git artifact locator/commit ledger is recommended; exact composite keys and external-source provenance remain open |
| F-12 reopen/re-accept idempotency | Design-level lifecycle resolution specified; exact approval FK remains to verify |
| F-13 temporal overlap | Parent lock + database overlap guard remains mandatory |
| F-14 outcome evidence guard | Single guarded transition boundary remains mandatory |
| Migration strategy | PARTIALLY RESOLVED — SQLx 0.8 `-- no-transaction` identified; production lock/IO budgets and retry rehearsal remain open |

**Disposition remains: NOT READY FOR EXECUTABLE DDL FREEZE.** F-03/F-04/F-05/F-12 now have concrete review-level resolutions, but F-11 physical compatibility details and migration operational evidence remain blocking. No source code, SQL migration, live database or implementation Task was changed or created by this addendum.
