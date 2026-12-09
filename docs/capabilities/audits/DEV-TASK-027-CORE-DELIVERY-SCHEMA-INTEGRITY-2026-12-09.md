# DEV-TASK-027 Core Delivery Schema Integrity and Guard Trace

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-09
- Source baseline: [AI-PM `1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Scope: static schema/constraint/trigger and application guard trace for Requirement, Requirement Revision, Requirement Confirmation, Requirement Acceptance Criterion, Milestone, Task, Task Requirement, Task Dependency, Task Revision and Work Item registry. Not a full 200+ table audit.
- Status: **Core WorkPackage-adjacent schema tranche completed; several invariants are application-enforced rather than database-enforced. Full domain-wide reconciliation remains open.**

## 1. Executive findings

1. Requirement current-revision integrity is comparatively strong: `(requirement.id, current_revision_id)` references `requirement_revision(requirement_id, id)`, ensuring the pointer cannot target another Requirement's revision.
2. Requirement Acceptance Criterion has no FK from `requirement_id` to `delivery.requirement`, and no FK from `established_in_revision_id` to `delivery.requirement_revision` in the inspected migration chain. The application service locks and validates the active Requirement and sets the established revision from its current pointer, but the database does not independently enforce either relationship.
3. Requirement Confirmation has composite Requirement and Revision FKs and `UNIQUE(revision_id, action)`. This permits one confirm row and one reject row for the same revision at the pure DB constraint level; the application lifecycle/row-lock path must enforce the single terminal decision semantics.
4. Task → Milestone is protected by a composite `(project_id, milestone_id)` FK; Milestone itself is tenant/project scoped. Milestone status has no DB CHECK vocabulary in the inspected schema; command/service logic owns transitions and human-only SignAcceptance.
5. Task Requirement is revision-pinned with project-scoped Task/Requirement FKs and a Requirement+Revision composite FK. Its PK is `(task_id, revision_id)`, not the approved target `(task_id, requirement_id)`; the application comment explicitly records this known cardinality deviation.
6. Task Revision immutability is enforced by “no UPDATE code path + tests”, not a database immutability trigger. Its `task_id` FK and `tenant_id` FK do not bind `project_id` to the Task/Project; `current_task_revision_id` and `task_run.task_revision_id` are simple ID FKs, not same-Task composite references.
7. Task Dependency has DB self-edge/uniqueness/project FKs, but no DB DAG-cycle constraint. The application layer uses a project advisory transaction lock and graph traversal before inserting edges.
8. Work Item is correctly a generic registry, not a replacement aggregate. Its polymorphic `target_type/target_id` relation cannot be enforced by a conventional FK; application allowlists and target lookups own that validation. Registry relation endpoints FK to Work Item IDs, while tenant consistency is guarded by application logic rather than composite endpoint FKs.

## 2. Table-level contract matrix

| Table | Key columns / identity | DB constraints observed | Application guard / remaining limitation |
|---|---|---|---|
| `delivery.requirement` | `id/project_id/tenant_id/code/title/lifecycle_status/current_revision_id/row_revision/requirement_type/priority/created_by/updated_by` | PK id; unique project+code, project+id, tenant+id; lifecycle/priority/type CHECK; tenant+project FK; composite current-revision FK `(id,current_revision_id) → requirement_revision(requirement_id,id)` | Requirement service manages CAS/lifecycle and revision pointer. No Owner/responsibility field or table. |
| `delivery.requirement_revision` | `id/requirement_id/project_id/tenant_id/version/content/state/content_hash/created_by/approved_by/base_current_revision_id/base_row_revision/markdown_version_ref/submitted_at` | PK id; unique Requirement+id, Requirement+version, tenant+id; state/version CHECK; tenant+project, project+Requirement and actor principal FKs | Content is still JSONB in this baseline despite Markdown+Git target authority. Revision transition/confirmation is service governed; no DB immutable trigger found in inspected chain. |
| `delivery.requirement_confirmation` | `id/project_id/tenant_id/requirement_id/revision_id/human_principal_id/identity_id/action/reason/source/confirmed_at` | PK id; unique `(revision_id,action)`; composite Requirement FK and composite Requirement+Revision FK; action CHECK | Service checks human/trusted actor and revision state. DB uniqueness allows confirm and reject rows separately; one-terminal-decision relies on service transaction/state guard. |
| `delivery.requirement_acceptance_criterion` | `id/tenant_id/project_id/requirement_id/position/statement/verification_kind/params/established_in_revision_id/verdict/verdict_by/verdict_at` | PK id; unique project+id; nonempty statement, verification-kind and verdict CHECK; tenant+project FK | `lock_active_requirement` validates Requirement and transactionally captures current revision. **No FK for requirement_id or established_in_revision_id**; integrity is application-only. |
| `delivery.milestone` | `id/project_id/tenant_id/name/planned_at/status/revision` | PK id; unique project+id and tenant+id; tenant+project FK; no status CHECK | List/read and adjustment use project scope/revision guard. `SignAcceptance` is human-only and sets accepted. No WorkPackage relation or acceptance criteria/evidence tables. |
| `delivery.task` | `id/project_id/tenant_id/milestone_id/title/status/priority/assignee_id/revision/goal/constraints/deliverables/ai_role_version_id/planned dates/current_task_revision_id` | PK id; unique project+id and tenant+id; task status/failure/schedule checks; tenant+project, project+Milestone, assignee principal, AI Role and supersession FKs | Multiple direct creation paths; no WorkPackage/Primary assignment column. Status changes funnel through guarded transition service but creation does not funnel through one writer. |
| `delivery.task_requirement` | `project_id/tenant_id/task_id/requirement_id/revision_id` | PK `(task_id,revision_id)`; project+Task and project+Requirement FKs; Requirement+Revision composite FK; tenant+project FK | `link_task_requirement` requires approved revision and same project. Same Task can structurally link multiple revisions of one Requirement; app comments record desired PK `(task_id,requirement_id)`. |
| `delivery.task_dependency` | `id/tenant_id/project_id/task_id/depends_on_task_id/required_condition/required_deliverable_ref` | PK id; unique endpoint pair; no-self CHECK; both project+Task FKs; tenant+project FK | Project-scoped advisory transaction lock + cycle detection and dependency condition validation. DB does not prevent longer cycles. |
| `delivery.task_revision` | `id/tenant_id/project_id/task_id/revision_no/goal/scope/acceptance_criteria/execution_contract/change_reason/created_by` | PK id; unique `(task_id,revision_no)`; Task FK `task_id → task.id`; tenant FK; Task.current pointer and TaskRun revision references are simple ID FKs | Snapshot is inserted from locked/queried Task state and pointer updated in same transaction. No project/tenant composite FK tying revision to its Task; no immutability trigger, only absence of UPDATE code path/tests. |
| `core.work_item` | `id/tenant_id/target_type/target_id/project_id/title/status/created_by` | PK id; unique `(tenant_id,target_type,target_id)`; target type/status CHECK; tenant FK | Polymorphic target resolved through Rust allowlist + target lookup. Not an ownership or lifecycle replacement for target aggregates. |
| `core.work_item_relation` | `id/tenant_id/source_item_id/target_item_id/relation_type/origin/reason` | PK id; unique endpoint+relation type; relation/origin/no-self CHECK; endpoint WorkItem FKs; tenant FK | App validates target WorkItems and tenant context. No composite FK proving both endpoints belong to row tenant. |
| `core.work_item_activity` | `id/tenant_id/item_id/project_id/product_id/activity_type/actor_type/actor_id/summary/detail/revision_ref` | PK id; actor type CHECK; item WorkItem FK; tenant FK | Append-only behavior is application write-path discipline; no UPDATE/DELETE trigger in this migration. |

## 3. Specific guard evidence

### 3.1 Requirement and confirmation

- `requirement_acceptance::lock_active_requirement` selects the Requirement by `id + tenant_id FOR UPDATE`, rejects non-active lifecycle, and returns the project. Add/update/verdict paths then require a human actor and project governance authorization.
- `add_criterion` reads `current_revision_id` and writes it as `established_in_revision_id`. This protects the normal application path, but does not replace a database FK.
- Requirement revision confirmation is a dedicated human/trusted REST/UI service path; ProjectCommand's legacy `ApproveRequirementRevision` is explicitly refused.

### 3.2 Task Requirement

- `link_task_requirement` reads Task project/tenant, validates the selected revision belongs to the named Requirement and tenant, requires the revision state to be `approved`, and checks Requirement project equals Task project before inserting.
- The write is idempotent on `(task_id,revision_id)`. The module explicitly records the target uniqueness deviation: one Task should have one execution basis per Requirement, but current PK still permits multiple revisions of that same Requirement.

### 3.3 Task Revision

- `snapshot_and_insert` reads Task execution contract fields, captures acceptance criteria, inserts the snapshot and updates `current_task_revision_id` in the caller's transaction.
- The module comment states no UPDATE path exists and immutability is guarded by code absence + tests, not a trigger.
- Migration 0042 only adds FK `task_revision.task_id → task.id`, `task_revision.tenant_id → core.tenant.id`, and unique `(task_id,revision_no)`; it does not add composite `(tenant_id,project_id,task_id)` ownership binding or same-task pointer/run FKs.

### 3.4 Task Dependency

- `task_dependency::acquire_project_graph_lock` takes a project-scoped transaction advisory lock before row locks.
- Application graph traversal validates no path from the proposed upstream back to downstream before inserting; DB only rejects self-edges and duplicate pairs.
- This is an acceptable layered guard only while every dependency writer uses this service/lock discipline. It is not a DB-level DAG guarantee.

### 3.5 Work Item

- Migration 0051 defines a polymorphic registry; migration 0052 extends target types to Task, Requirement, ADR, Issue, Risk and Blocker.
- `ensure_work_item_for_target` resolves title using an explicit Rust target allowlist and queries the owning aggregate before registration.
- Relations are WorkItem-to-WorkItem references; they do not transfer object ownership or create a parent/child containment hierarchy. The current \`add_relation\` helper inserts the caller-supplied tenant ID and endpoint IDs without loading/checking both endpoint tenant IDs; same-tenant correctness is therefore a caller precondition, not a guard enforced by this helper or composite DB FK.

## 4. Risks and design implications

1. **Criterion referential integrity:** consider adding composite FKs for `(project_id,requirement_id)` and `(requirement_id,established_in_revision_id)` (or equivalent tenant-safe constraints) in a separately authorized migration. Validate legacy rows first; do not assume none are orphaned.
2. **Task revision ownership:** consider composite unique keys and same-task FKs for Task Revision, current pointer and TaskRun pointer. Ensure existing run/revision data can satisfy the constraints before migration.
3. **Task Revision immutability:** decide whether DB-level UPDATE/DELETE guards are required by the authority model; application no-write-path alone is weaker against direct SQL/maintenance paths.
4. **Task Requirement cardinality:** align PK/unique index with approved semantics `(task_id,requirement_id)` after checking existing multiple-revision rows and any historical use cases.
5. **Confirmation one-decision invariant:** if one terminal decision per revision is a hard invariant, consider DB representation that enforces it rather than relying only on current service state.
6. **DAG integrity:** keep the advisory lock as a mandatory common application write path and test all writers; a conventional FK cannot enforce acyclicity.
7. **Work Item registry:** retain polymorphic validation in the application, but ensure all registration/relation writers share the tenant check. Do not use this registry for WorkPackage containment or ownership.

No schema or application changes are authorized by these findings. The above are audit risks and candidate design considerations, not implementation tasks.

## 5. Evidence links

Pinned to AI-PM `1e85c77d75cf145838f1068f3c1850fe07261f3d`:

- [Squashed baseline schema and constraints](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql)
- [Task Revision migration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0042_task_revision.sql)
- [Work Item registry migration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0051_pa05_work_item.sql)
- [Issue/Risk/Blocker target expansion](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0052_issue_risk_blocker.sql)
- [Requirement acceptance service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/requirement_acceptance.rs)
- [Task Requirement link service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pm_write/task.rs)
- [Task Revision snapshot writer](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pm_write/task_revision.rs)
- [Task Dependency graph service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/task_dependency.rs)
- [Work Item registry service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/work_item.rs)

This is a bounded schema integrity tranche, not the exhaustive 200+ table / 16-schema reconciliation. No database, source, migration, tests, runtime configuration or PR state was modified.
