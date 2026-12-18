# DEV-PLAN-002 — WorkPackage Persistence and Migration Specification V1.1

- Status: **APPROVED DESIGN BASELINE — Owner-approved V1.1; implementation authorization remains separate**
- Version: **1.1**
- Date: 2026-12-08
- Goal: [DEV-GOAL-001 — AI-PM self-development](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Domain decision baseline: [DEV-DECISION-003 §17 — Domain Model V1.0 confirmed](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md#17-owner-decision--domain-model-v10-baseline-confirmed-2026-12-08)
- Readiness evidence: [Outbox Contract and Delivery Readiness Audit](../../capabilities/audits/IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md)
- AI-PM source evidence baseline: [`1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Independent review: [DEV-REVIEW-001](../reviews/DEV-REVIEW-001-workpackage-persistence-spec-2026-12-08.md) — V1.0 not ready; V1.1 incorporates the required specification-level corrections and was approved by the Project Owner on 2026-12-08.
- dev-ai-om context baseline: `main @ 1d625e667be585c5e6c29f72ee6063733e7c079a`

> This document translates the already-confirmed Domain Model V1.0 into the Owner-approved persistence and rollout design baseline. Approval establishes the technical design baseline only; it does not authorize AI-PM code/schema/migration/API/MCP/UI/Outbox changes, activate an implementation Task, or authorize production migration.

## 1. Purpose and design constraints

Define an additive-first database design for the first-class Delivery WorkPackage aggregate, typed relations, Requirement/WorkPackage responsibility, revisioned Milestone acceptance, and the Task Primary WorkPackage invariant.

The design MUST preserve these confirmed rules:

1. WorkPackage completion is evidence-based `outcome_achieved`; a separate formal `accepted` state is not required by default.
2. WorkPackage decomposition is a directed M:N DAG. Multiple parents are valid; self-edges and cycles are forbidden.
3. A Milestone can receive contributions from multiple WorkPackages. The relation is `contributes_to`; acceptance remains a separate protected decision.
4. Every newly created delivery Task has exactly one Primary WorkPackage. Historical Tasks and explicitly classified administrative Tasks may be unassigned.
5. Requirement and WorkPackage each have one current Accountable Owner, multiple Contributors/Domain Reviewers, typed assignment tables, and preserved history.

Additional architecture constraints:

- `delivery` owns WorkPackage, Requirement responsibility, Milestone acceptance and Task-to-WorkPackage delivery relations.
- `core.work_item` remains the WorkObjectEntry registry/activity projection. It is not the WorkPackage aggregate and does not own WorkPackage lifecycle.
- Task, TaskRun, TaskPlan, Task dependency, Harness Session and Conversation remain separate concepts.
- `delivery.task_requirement` remains the revision-pinned execution-basis relation. It is not WorkPackage coverage.
- Requirement content and WorkPackage content use the Markdown + Git authority model. PostgreSQL stores identity, lifecycle, revision references, typed links, assignments, acceptance, audit and outbox state; it must not become a competing authoritative JSONB body store.
- All business rows are tenant- and project-scoped. Same-project and same-tenant boundaries must be enforced by composite foreign keys, not only application filters.
- No WorkPackage Outbox event is introduced in this specification.

## 2. Persistence model overview

### 2.1 Proposed table inventory

| Table | Purpose | Mutability |
|---|---|---|
| `delivery.work_package` | Aggregate identity, lifecycle and current revision pointer | Controlled mutable root |
| `delivery.work_package_revision` | Immutable Git-pinned WorkPackage document/baseline revisions | Append-only |
| `delivery.work_package_outcome_criterion` | Revision-scoped measurable outcome criteria | Append-only per revision |
| `delivery.work_package_evidence` | Evidence references supporting criteria/outcome | Append-only |
| `delivery.work_package_requirement` | WorkPackage `realizes` an approved Requirement revision | Temporal typed relation |
| `delivery.work_package_decomposition` | Parent → child `decomposes_into` DAG edges | Controlled relation |
| `delivery.work_package_milestone` | WorkPackage `contributes_to` Milestone | Temporal typed relation |
| `delivery.work_package_task` | Task's unique Primary WorkPackage assignment | Controlled relation |
| `delivery.requirement_responsibility` | Typed Requirement responsibility history | Append-only history |
| `delivery.work_package_responsibility` | Typed WorkPackage responsibility history | Append-only history |
| `delivery.milestone_acceptance_revision` | Versioned acceptance baseline for a Milestone | Append-only |
| `delivery.milestone_acceptance_criterion` | Criteria belonging to a specific acceptance revision | Append-only |
| `delivery.milestone_acceptance` | Immutable formal acceptance decision pinned to a criteria revision | Append-only |
| `delivery.milestone_acceptance_evidence` | Evidence supporting a formal Milestone acceptance | Append-only |

The inventory is the approved V1.1 logical model. Exact physical decomposition may be simplified only if every invariant, history requirement and traceability guarantee remains intact and the simplification is separately reviewed.

### 2.2 Relationship map

```mermaid
erDiagram
  WORK_PACKAGE ||--o{ WORK_PACKAGE_REVISION : has
  WORK_PACKAGE_REVISION ||--o{ WORK_PACKAGE_OUTCOME_CRITERION : defines
  WORK_PACKAGE_OUTCOME_CRITERION ||--o{ WORK_PACKAGE_EVIDENCE : supported_by
  WORK_PACKAGE ||--o{ WORK_PACKAGE_REQUIREMENT : realizes
  REQUIREMENT ||--o{ WORK_PACKAGE_REQUIREMENT : covered_by
  WORK_PACKAGE ||--o{ WORK_PACKAGE_DECOMPOSITION : parent
  WORK_PACKAGE ||--o{ WORK_PACKAGE_DECOMPOSITION : child
  WORK_PACKAGE ||--o{ WORK_PACKAGE_MILESTONE : contributes
  MILESTONE ||--o{ WORK_PACKAGE_MILESTONE : receives
  WORK_PACKAGE ||--o{ WORK_PACKAGE_TASK : primary_work
  TASK ||--o| WORK_PACKAGE_TASK : primary_package
  REQUIREMENT ||--o{ REQUIREMENT_RESPONSIBILITY : responsibility
  WORK_PACKAGE ||--o{ WORK_PACKAGE_RESPONSIBILITY : responsibility
  MILESTONE ||--o{ MILESTONE_ACCEPTANCE_REVISION : acceptance_baseline
  MILESTONE_ACCEPTANCE_REVISION ||--o{ MILESTONE_ACCEPTANCE_CRITERION : defines
  MILESTONE_ACCEPTANCE_REVISION ||--o{ MILESTONE_ACCEPTANCE : accepted_revision
  MILESTONE_ACCEPTANCE ||--o{ MILESTONE_ACCEPTANCE_EVIDENCE : supported_by
```

This diagram is conceptual. It does not imply that every relation is a cascading ownership relation. Domain records are retained and soft lifecycle transitions are preferred over physical deletion.

## 3. Common database conventions

### 3.1 Identity and scope

- Use UUID primary keys generated by `gen_random_uuid()`, consistent with current Delivery tables.
- Every new project-owned table carries `tenant_id UUID NOT NULL` and `project_id UUID NOT NULL`.
- Add `UNIQUE (tenant_id, id)` and/or the exact composite unique keys required as FK targets.
- Add `FOREIGN KEY (tenant_id, project_id) REFERENCES core.project (tenant_id, id)`.
- Every relation between two project-owned records carries the same `tenant_id, project_id` on both sides and references both endpoints with composite FKs.
- Use `ON DELETE RESTRICT` for durable domain relations. Project lifecycle is soft-state; hard deletion must not silently cascade through delivery history.
- Global principal references use the existing `core.principal(id)` identity. The write service must verify the principal is eligible for the assigned responsibility role.

### 3.2 Audit and concurrency

All mutable aggregate roots use optimistic concurrency via an integer `revision` and compare-and-swap updates:

```sql
UPDATE delivery.work_package
   SET status = $new_status,
       revision = revision + 1,
       updated_at = now(),
       updated_by = $actor
 WHERE tenant_id = $tenant
   AND project_id = $project
   AND id = $id
   AND revision = $expected_revision;
```

Zero affected rows is a conflict, not a silent overwrite. Every material transition records actor, source, reason and timestamp in the existing governance/audit mechanism. Revision rows, evidence rows and formal acceptance rows are immutable after insertion.

### 3.3 Body and evidence authority

- WorkPackage revision records pin a Git repository/path/commit/content hash (or the canonical document reference abstraction selected by the existing Markdown authority implementation).
- Do not store the authoritative WorkPackage body in JSONB or a mutable SQL text column.
- Evidence rows store typed references, revision identity, provenance and content hash. They do not copy the source document body.
- A reference to KB, PC or ProjC does not transfer ownership of that domain's content or confirmation authority.

## 4. Table contracts

The following are logical column contracts, not executable DDL. Exact existing column names, constraint names and FK target keys must be revalidated against the implementation branch before authoring SQL.

### 4.1 `delivery.work_package`

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id`, `project_id` | uuid | Required scope; composite FK to project |
| `code` | text | Stable project-local identifier; unique within tenant/project |
| `status` | text | `draft / planned / in_progress / outcome_achieved / cancelled / superseded`; CHECK |
| `revision` | bigint | Optimistic concurrency version |
| `doc_key` | text | Stable Markdown document identity |
| `current_revision_id` | uuid | Nullable during initial creation; FK to this package's revision |
| `outcome_achieved_at` | timestamptz | Set only by guarded outcome transition |
| `created_by`, `updated_by` | uuid | Principal actor references |
| `created_at`, `updated_at` | timestamptz | Required timestamps |

Required constraints/indexes:

- `PRIMARY KEY (id)`, `UNIQUE (tenant_id, id)`, `UNIQUE (tenant_id, project_id, id)`.
- `UNIQUE (tenant_id, project_id, code)`.
- `FOREIGN KEY (tenant_id, project_id) → core.project(tenant_id, id)`.
- Current-revision composite FK must include tenant, project and WorkPackage identity so a revision from another package cannot be selected.
- Index `(tenant_id, project_id, status, updated_at DESC)`.

No `accepted` status or `accepted_by` column is added to WorkPackage in V1.0. Formal acceptance is optional only where a separately confirmed business/contract boundary requires it.

### 4.2 `delivery.work_package_revision`

Immutable baseline/document revision:

- `id, tenant_id, project_id, work_package_id, revision_no`
- `doc_key, repository_id/document_store_ref, document_path, git_commit_sha, content_hash`
- `change_reason, authored_by, created_at`

Constraints:

- Unique `(tenant_id, project_id, work_package_id, revision_no)`.
- Unique composite target key for the WorkPackage current-revision FK.
- FK to the WorkPackage on `(tenant_id, project_id, work_package_id)`.
- Reject UPDATE/DELETE of revision identity, Git pin, hash, author and creation time. Corrections create a new revision.

The repository/document reference representation must reuse the existing canonical Git/document identity contract; do not introduce a second generic document store.

### 4.3 `delivery.work_package_outcome_criterion`

Each criterion belongs to one immutable WorkPackage revision:

- `id, tenant_id, project_id, work_package_id, work_package_revision_id`
- `criterion_key, ordinal, required, criterion_ref`
- Optional structured measurement fields only when a concrete criterion type requires them.
- `created_at`

Unique `(tenant_id, project_id, work_package_revision_id, criterion_key)`; composite FK to the exact WorkPackage revision. Criterion meaning changes require a new WorkPackage revision and new criterion rows. Do not update an in-flight criterion in place.

### 4.4 `delivery.work_package_evidence`

Evidence is append-only and scoped to a WorkPackage criterion/revision:

- `id, tenant_id, project_id, work_package_id, work_package_revision_id, outcome_criterion_id`
- `evidence_domain, evidence_type, evidence_id, evidence_revision_id`
- `evidence_uri` (optional), `content_hash`, `authority_status`
- `recorded_by, recorded_at, rationale`

The evidence reference must be validated against the source domain's access policy and authority state at record time. A draft/speculative KB or cognition object must not be silently represented as published/confirmed evidence. Evidence rows are never overwritten; invalidation is an additional superseding/retraction record with actor and reason.

### 4.5 `delivery.work_package_requirement` — `realizes`

One row represents a WorkPackage's explicit realization of one approved Requirement revision:

- `id, tenant_id, project_id, work_package_id`
- `requirement_id, requirement_revision_id`
- `relation_type` CHECK fixed to `realizes` for V1.0 (or omit the column if the table itself is exclusively typed).
- `valid_from, valid_to`, `recorded_by, change_reason, created_at`

Constraints:

- Both endpoints have composite tenant/project FKs.
- The Requirement revision FK includes its owning Requirement identity; a revision from another Requirement cannot be attached.
- At most one active baseline link for the same `(tenant_id, project_id, work_package_id, requirement_id)`.
- Re-baselining closes the prior relation and inserts a new relation pinned to the new approved revision. Never rewrite the prior revision pointer.
- Requirement revision changes do not automatically update this relation.

A Requirement may have zero or many WorkPackages. A WorkPackage may realize zero or many Requirements.

### 4.6 `delivery.work_package_decomposition` — DAG

Fields:

- `id, tenant_id, project_id, parent_work_package_id, child_work_package_id`
- `valid_from, valid_to, recorded_by, change_reason, created_at`

Constraints:

- `CHECK (parent_work_package_id <> child_work_package_id)`.
- Unique active edge `(tenant_id, project_id, parent_work_package_id, child_work_package_id)`.
- Both endpoints have composite FKs to `delivery.work_package(tenant_id, project_id, id)`.
- Multiple distinct parents for one child are explicitly allowed.
- Do not add a single `parent_work_package_id` column to the aggregate root.
- Relation deletion/closure is audited; do not physically delete historical decomposition edges.

#### Required concurrency-safe cycle prevention

A preflight recursive query in application code alone is insufficient: two concurrent transactions can each observe an acyclic graph and jointly create a cycle.

V1.0 requires one project-scoped serialization mechanism shared by every insert/update/close path:

1. In the same transaction, acquire a transaction-scoped advisory lock keyed by `(tenant_id, project_id)` before checking or changing an edge. A dedicated per-project graph-lock row with `SELECT ... FOR UPDATE` is an acceptable alternative if the implementation avoids hash-lock key ambiguity.
2. For proposed edge `parent → child`, reject if a recursive traversal following active outgoing edges from `child` can already reach `parent`.
3. Perform the edge insert/update only after the lock and cycle check; commit releases the lock.
4. Enforce the same guard in a database trigger or a single privileged database write function so alternate writers cannot bypass the invariant.
5. All writers must use the same lock protocol. A transaction isolation level alone is not a substitute unless deterministic concurrent-cycle tests prove it.
6. Add tests for direct self-edge, two-node cycle, longer cycle, concurrent opposite-edge insertion, multi-parent valid DAG, edge closure and retry.

The graph is project-local. Cross-project decomposition is rejected by composite FKs before graph traversal.

### 4.7 `delivery.work_package_milestone` — `contributes_to`

Fields:

- `id, tenant_id, project_id, work_package_id, milestone_id`
- `contribution_ref` (optional typed reference), `valid_from, valid_to`
- `recorded_by, change_reason, created_at`

Both endpoints use composite FKs. Many WorkPackages may contribute to one Milestone and one WorkPackage may contribute to multiple Milestones. This relation does not mark a Milestone accepted and does not let WorkPackage status mutate Milestone status.

### 4.8 `delivery.work_package_task` — Primary WorkPackage

Fields:

- `tenant_id, project_id, task_id, work_package_id`
- `assigned_by, assigned_at, reason`

Use `PRIMARY KEY (tenant_id, project_id, task_id)` or an equivalent unique key to guarantee at most one Primary WorkPackage per Task. Both Task and WorkPackage are referenced with composite tenant/project FKs. A Task cannot be assigned to a WorkPackage in another project or tenant.

V1.0 models only the Primary assignment here. Do not add generic contributor/secondary Task relations without a concrete requirement.

#### Explicit Task classification and exception

Add a controlled classification to `delivery.task` during the staged rollout:

- `delivery`: normal delivery Task; must have exactly one Primary WorkPackage after enforcement.
- `administrative`: explicitly administrative Task; must have no Primary WorkPackage and must include a non-empty classification reason.
- `legacy_unclassified`: existing Task retained without inferred mapping during migration. This value is not permitted for new Task inserts after producer rollout.

Do not infer administrative classification from Task title, type label or missing Requirement link. A human-governed command/service must explicitly classify the Task and record the reason.

Persist the classification explicitly on `delivery.task` (for example, `work_classification` plus `work_classification_reason`); do not overload the existing nullable `task_type` field. The reason is required for `administrative` and must be retained in the audit history when classification changes.

After all Task producers are upgraded, add deferred constraint triggers on **both** `delivery.task` and `delivery.work_package_task`:

- Task INSERT or classification UPDATE schedules validation of that Task at transaction commit.
- Assignment INSERT/UPDATE/DELETE schedules validation of every affected Task ID (both OLD and NEW endpoints where applicable) at transaction commit.
- `delivery` → exactly one `work_package_task` row;
- `administrative` → zero assignment rows and non-empty classification reason;
- `legacy_unclassified` → only rows that existed before enforcement; all new Task INSERTs using this value are rejected.

The deferred checks must serialize against the Task row (or use one documented equivalent lock protocol) and query the final transaction state. A trigger on the Task table alone is insufficient because assignment-row deletion or reassignment would bypass it. The trigger is activated only in the enforcement phase, not during the compatibility window. This allows Task and its assignment to be inserted atomically in one transaction.

### 4.9 Typed responsibility assignments

Create separate tables `delivery.requirement_responsibility` and `delivery.work_package_responsibility`. Do not use a polymorphic `object_type/object_id` table.

Common columns:

- `id, tenant_id, project_id, object_id` (typed as `requirement_id` or `work_package_id`)
- `principal_id`
- `role` CHECK `accountable_owner / contributor / domain_reviewer`
- `valid_from, valid_to`
- `assigned_by, change_reason, created_at`

Constraints and write protocol:

- Object FK includes `tenant_id, project_id`.
- Principal FK references the existing `core.principal`; role eligibility is checked by the write service/trigger.
- Exactly one *current* Accountable Owner is required for every persisted Requirement and every WorkPackage from initial creation throughout its lifecycle. Do not introduce ownerless draft objects as a default exception. Use a partial unique index on the typed table: `UNIQUE (tenant_id, project_id, requirement_id) WHERE role='accountable_owner' AND valid_to IS NULL` (equivalent WorkPackage index).
- The partial unique index enforces at most one owner, not at least one. A deferred database check must enforce exactly one current owner. It must run for parent INSERT/status changes and responsibility assignment INSERT/UPDATE/DELETE; lock the parent row and validate the final transaction state at commit.
- Contributor and Domain Reviewer may have multiple current assignments. Prevent duplicate current assignment of the same principal/role with a partial unique index.
- Accountable Owner must resolve to an active `core.principal` with `kind = 'human'` and `is_active = true`. A simple FK to `core.principal(id)` does not enforce this eligibility; use a database trigger or constrained write function. Also guard updates to `core.principal.kind/is_active`: a principal currently assigned as Accountable Owner cannot be deactivated or changed to a non-human kind until the assignment is replaced in a transaction that preserves the one-owner invariant. Do not substitute Project Owner, Approver Grant, Task Assignee, revision confirmer or Milestone Acceptance Authority.
- The existence invariant is separate from the partial unique index: the index enforces at most one current owner, while a deferred database check enforces exactly one owner for every persisted Requirement and WorkPackage; no draft-stage or active-state exemption is implied.
- Lock the parent row while replacing an owner; close the prior assignment and insert its replacement in one transaction, then validate exactly one current owner at commit. Enforce active human principal eligibility in the database boundary.
- A WorkPackage and Requirement receive their Accountable Owner in the same transaction as creation. Terminal lifecycle transitions do not silently clear the current owner; any ownerless terminal-state exception requires a separate Owner decision.
- Do not update/delete historical assignment rows.
- Preserve `valid_from/valid_to` for historical reporting. Prevent overlapping Accountable intervals through the same parent-row lock and a database guard; the partial unique index alone only protects the current row.

For every newly created object, the service must create the Accountable Owner in the same transaction as object creation. No draft-stage ownerless exception is implied.

### 4.10 Milestone acceptance baseline and evidence

The current `delivery.milestone` row already has a revision used by optimistic concurrency, while current acceptance is a protected `SignAcceptance` operation that changes status and writes an audit record. V1.0 extends this boundary; it does not weaken or bypass it.

Add:

**Extend `delivery.milestone`**
- Add nullable `current_acceptance_revision_id` with a composite FK to a revision belonging to the same Milestone.
- Update this pointer with the Milestone optimistic revision/CAS in the same transaction that creates a new acceptance baseline.
- Existing Milestones receive an initial `legacy_unconfigured` acceptance revision during backfill; this is not an accepted baseline and cannot be used to sign acceptance until required criteria are explicitly authored and approved.

**`delivery.milestone_acceptance_revision`**
- `id, tenant_id, project_id, milestone_id, acceptance_revision_no`
- `baseline_status` (`draft / approved / superseded`), `change_reason, created_by, created_at, content_hash`
- immutable content; lifecycle metadata may transition only through a guarded, audited approval/supersession operation.
- unique per Milestone and revision number; the Milestone current pointer must reference a baseline in an eligible status.

**`delivery.milestone_acceptance_criterion`**
- `id, tenant_id, project_id, milestone_id, acceptance_revision_id`
- `criterion_key, ordinal, required, criterion_ref`
- immutable; composite FK to the exact acceptance revision.

**`delivery.milestone_acceptance`**
- `id, tenant_id, project_id, milestone_id, acceptance_revision_id`
- `accepted_by, accepted_at, expected_milestone_revision, decision_reason`
- immutable decision record; actor must pass the existing human-only SignAcceptance authorization boundary.
- Unique successful acceptance per Milestone lifecycle/revision as defined by the command contract; repeated requests must be idempotent.

**`delivery.milestone_acceptance_evidence`**
- `id, tenant_id, project_id, milestone_acceptance_id, evidence_domain, evidence_type, evidence_id, evidence_revision_id, evidence_uri, content_hash, recorded_by, recorded_at`
- append-only typed evidence references.

Acceptance integration with the existing command:

- The existing `ProjectCommand::SignAcceptance` / `PgCommandExecutor::sign_acceptance` transaction remains the **single formal acceptance write path**. Do not add a second route that can set Milestone status to accepted.
- Current implementation only locks the Milestone, checks `expected_revision`, updates `status = 'accepted'` and writes an audit row; it does not yet inspect criteria/evidence or persist an acceptance record. The implementation must extend this exact transaction.
- Under the Milestone row lock, verify the expected Milestone revision, that `current_acceptance_revision_id` still points to the approved baseline, and that every required criterion has valid criterion-scoped evidence and required human/domain review.
- Persist `accepted_by` from the trusted human execution context, `accepted_at`, the exact acceptance revision and the selected immutable evidence set in the same transaction as the status/revision update and audit row.
- A baseline creation/approval/supersession that changes `current_acceptance_revision_id` must also advance the Milestone optimistic revision in the same transaction. A previously prepared approval then fails its expected-revision guard rather than signing a different baseline.
- Bind idempotency to the trusted `CommandSource::RedlineApproval` approval identity (persist it with a unique constraint). Redelivery of the same approval returns the original acceptance result; it must not create a second acceptance record.
- Preserve the existing human-only red-line gate. AI/service actors cannot sign acceptance, even if they can prepare evidence or propose a baseline.
- Before executable DDL, specify how criterion-scoped evidence is made available to the command: either pre-registered candidate evidence pinned to the acceptance revision, or exact evidence references included in the trusted red-line proposal. The final acceptance record must freeze the exact selected evidence set; this transport choice is an implementation-time design gate, not permission to bypass evidence verification.

Do not make a WorkPackage completion automatically accept any Milestone. A Milestone may collect contributions from multiple WorkPackages and is accepted independently.

## 5. WorkPackage state and derived progress

- WorkPackage `outcome_achieved` means the required outcome criteria for its current baseline have evidence meeting their declared verification rules.
- It is not a proxy for formal acceptance. V1.0 has no default WorkPackage `accepted` state.
- Blocked state, readiness, risk and progress percentage should be derived read models from Tasks, blockers, child WorkPackages, human-input requests, evidence and criteria. Avoid a manually authoritative percent-complete field.
- Parent WorkPackage roll-up deduplicates child packages by stable WorkPackage identity. A child with multiple parents contributes once to each parent's view, not multiple times due to graph paths.
- Parent status must not blindly inherit child status. Parent outcome criteria remain independently evaluated.
- A Requirement is not satisfied merely because all linked WorkPackages report `outcome_achieved`. Requirement coverage, implementation state, evidence and human confirmation remain separate.
- A changed Requirement baseline does not mutate the pinned `work_package_requirement` link. AI-PM produces an impact assessment and proposes an explicit re-baseline.

## 6. Migration sequence

Migration numbers are deliberately not assigned here. The implementation owner must inspect the then-current `ai-pm/master` migration head and coordinate numbering with other approved work immediately before authoring SQL. Do not assume this specification's source SHA remains current.

### M0 — preflight and exact-head revalidation

- Re-read all migrations through current HEAD, including any migrations merged after `1e85c77...`.
- Revalidate existing composite unique keys and FKs for `core.project`, `core.principal`, Requirement, Requirement Revision, Task, Milestone and `core.work_item`.
- Inspect all triggers, RLS policies, task creation producers and SignAcceptance persistence again.
- Verify whether existing Milestone acceptance criteria/verdict tables can be extended without duplicating semantics.
- Produce an executable DDL review with lock estimates, indexes and migration transaction behavior.
- No schema write until the implementation Task is explicitly activated.

### M1 — additive schema foundation

Create the WorkPackage aggregate/revision/criteria/evidence tables, typed Requirement and Milestone relations, decomposition DAG table, typed responsibility tables, and Milestone acceptance revision/evidence tables. Add only nullable/compatible Task classification columns. Do not enforce the Primary WorkPackage invariant yet.

Requirements:
- Composite FKs and unique target keys are in the same migration set.
- Use `NOT VALID` then `VALIDATE CONSTRAINT` only where existing-row validation could cause disruptive locks; validate before the enforcement phase.
- Create large indexes concurrently where migration tooling supports non-transactional migrations; otherwise document expected locks and use a safe deployment window.
- No destructive rename/drop of `core.work_item` or current Requirement/Task tables.

### M2 — application services and read compatibility

- Add WorkPackage domain/application service, optimistic concurrency, authorization and read models.
- Add typed responsibility commands and history read model.
- Add revision-pinned Requirement realization and explicit re-baseline command.
- Add DAG mutation service and database cycle guard.
- Extend Milestone acceptance baseline/evidence and preserve SignAcceptance human-only hard gate.
- If WorkObjectEntry registration is included in this implementation slice, extend `core.work_item.ck_work_item_target` (currently permits only `task / requirement / adr`) to include `work_package`. Preserve the existing `(tenant_id, target_type, target_id)` unique identity and create the registry entry/activity in the same transaction as WorkPackage creation. If that additive CHECK migration is deferred, explicitly defer WorkObjectEntry registration too; do not attempt a write that the current CHECK rejects.
- Existing Task, TaskRun, TaskPlan, Task dependency and MCP execution contracts remain backward-compatible.

### M3 — Task producer rollout (all known producers)

One transaction-safe Primary WorkPackage assignment service must be used by every delivery Task creation path identified in the audit:

| Path | Current persistence funnel | Required WorkPackage handling |
|---|---|---|
| Human REST `POST /v1/pm/tasks` | `create_task_handler → pm_write::create_task` | Accept/validate Primary WorkPackage and insert assignment in the same transaction |
| AI Discovery decomposition | `DiscoveryWriteBack → pm_write::create_task` (shared funnel with REST; do not count as a second SQL writer) | Resolve a grounded WorkPackage before the shared create call; never infer from title |
| Planner single `ProjectCommand::CreateTask` | `PgCommandExecutor::create_task` | Carry and validate the stable WorkPackage identity; insert assignment in the command transaction |
| Cold-start batch `ProjectCommand::CreateTasks` | `PgCommandExecutor::create_tasks` | Each draft carries its own WorkPackage identity; Task and assignment commit atomically |
| Approved TaskPlan materialization | `task_plan::materialize_plan` (direct SQL Task INSERT; separate transaction path) | Approved TaskPlan revision must carry the stable WorkPackage identity per task; insert assignment in this transaction |
| Repository import | `project_import::propose_import` writes proposal/approval records and emits `CreateTasks`; approved apply converges on `PgCommandExecutor::create_tasks` | Carry stable WorkPackage identity through the import proposal into the approved command; this is an origin workflow, not an independent SQL Task writer |
| Future MCP writer | No independent Task writer established in the inspected inventory | Conditional future path; must call the same assignment service before it can create delivery Tasks |

The current TaskPlan draft contract (`PlanTaskDraft`) does not include a WorkPackage identity. Add a stable `primary_work_package_id` (or an equivalent immutable typed reference) to each approved plan task, include it in the revision content hash, and validate same-tenant/project ownership and eligible WorkPackage lifecycle during materialization. Do not derive it from Requirement, Milestone, Task title or repository.

Producer requirements:

- Resolve/create/reuse the WorkPackage before or atomically with the Task.
- Require stable package identity in TaskPlan revision and import/decomposition proposal materialization.
- Discovery writeback must only bind to a package grounded in accepted outcome/Requirement context.
- Repository import must preserve package grouping and stable refs across retries.
- Explicitly classify administrative Tasks and record reason.
- Retries are idempotent; no duplicate Primary assignment.
- Keep Task Assignee independent from WorkPackage Delivery Owner.

### M4 — evidence-based backfill and observation

- Backfill only when source records or explicit human decisions establish the package mapping.
- Backfill Requirement/WorkPackage Accountable Owners only from an explicit authoritative assignment or human confirmation; never infer from Project Owner, creator, Task Assignee, Approver Grant or revision confirmer.
- Do not enable M5 Owner enforcement until every persisted Requirement/WorkPackage has exactly one eligible current owner.
- Do not infer a WorkPackage from Task title, Task type, Requirement execution-basis link, Milestone pointer, Task dependency, TaskPlan proximity or shared repository alone.
- Ambiguous historical Tasks remain `legacy_unclassified` and unassigned.
- Record a reproducible backfill manifest: source query, selected IDs, mapping reason, actor/approval, row counts and checksums.
- Run a read-only invariant report for delivery Tasks without a Primary WorkPackage, administrative exceptions without reasons, duplicate assignments, cross-project references, missing Accountable Owners and DAG cycles.
- Observe producer coverage and violation counts for an agreed window before enforcement.

### M5 — enforcement

Only after all M3 producers are deployed and M4 reports are clean for the new-write population:

- Set `work_classification` NOT NULL with new-insert default `delivery`; require explicit `administrative` plus non-empty reason for exceptions.
- Reject new `legacy_unclassified` Task inserts; retain that value only on pre-enforcement legacy rows.
- Enable deferred constraint trigger enforcing exactly one Primary WorkPackage for delivery Tasks and none for administrative Tasks.
- Require exactly one current Accountable Owner for every persisted Requirement and WorkPackage; do not activate enforcement until existing Requirements have an evidence-backed/human-confirmed owner assignment.
- Make DAG cycle prevention mandatory at the database boundary.
- Keep historical unassigned Tasks readable and executable under an explicit legacy policy; do not bulk assign them merely to satisfy a constraint.

### M6 — stabilization and cleanup

- Keep compatibility projections and legacy reads until client adoption is verified.
- Remove transitional fallbacks only in a separately reviewed migration.
- Do not drop legacy Task/Requirement/Milestone columns or rename `core.work_item` in this project.
- Do not enable WorkPackage Outbox events until producer/consumer/schema/version/replay/idempotency gates in the Outbox audit are satisfied.

## 7. Rollback and recovery strategy

| Stage | Safe rollback | Data posture |
|---|---|---|
| M1 additive schema | Roll back application deploy; retain additive tables | Do not drop populated tables or revisions |
| M2 services/read models | Disable new write/read feature flags; retain old APIs | Preserve new records; hide only unsupported projections |
| M3 producer rollout | Revert an individual producer only while the Primary assignment gate is still disabled and the rollback cannot create invalid new records | Keep assignments; retry reconciliation after forward fix |
| M4 backfill/observation | Stop backfill; correct with audited compensating rows | Never erase source mapping evidence |
| M5 hard enforcement | Roll back only to code that understands the invariant, or explicitly disable the enforcement gate under controlled approval before reverting producers | Do not silently detach packages or demote delivery Tasks |
| M6 cleanup | Prefer forward repair; destructive schema rollback requires separate approval | Preserve revisions, responsibility history, acceptance and evidence |

Global rules:

- No destructive down migration after user/business data has been written.
- Do not physically delete WorkPackages, Requirement baselines, decomposition history, assignments, evidence or acceptance records to simulate rollback.
- Use explicit state transitions, relation closure, superseding revisions and compensating audit records.
- Before production migration, verify backup/restore and rehearse recovery on a production-like copy.
- Any rollback that weakens human approval, cross-tenant isolation or the Primary WorkPackage invariant requires explicit Owner authorization.

## 8. Acceptance and test matrix

| Area | Required tests |
|---|---|
| Tenant/project isolation | Cross-tenant and cross-project FK rejection for every relation endpoint |
| WorkPackage identity | Duplicate project-local code rejected; current revision must belong to same package |
| Revision immutability | UPDATE/DELETE of historical revision/criteria/evidence rejected |
| Requirement realization | Only approved revision accepted; re-baseline preserves old link; no auto-repin |
| DAG | Self-edge, direct/indirect cycle, concurrent opposite-edge race rejected; multiple parents accepted |
| Responsibility | Exactly one current Accountable Owner for every persisted Requirement/WorkPackage; parent and assignment mutations checked at commit; concurrent owner replacement serialized; active human principal enforced; history retained |
| Task assignment | Duplicate Primary assignment rejected; delivery Task without package rejected after M5; admin exception requires reason; legacy rows remain unmodified; deferred checks cover both Task and assignment mutations |
| Producer coverage | Tests for shared REST/Discovery funnel, command single/batch, TaskPlan materialization, and any repository-import/MCP writer only after its independent path is verified |
| Milestone | Multiple package contributions; revision-pinned criteria; criterion-scoped evidence; stale baseline/revision rejected; existing SignAcceptance transaction extended; approval-identity idempotency; human-only red line preserved |
| Progress | Child deduplication with multiple parents; no blind status inheritance; Requirement not auto-satisfied |
| Retry/idempotency | All producer paths and relation creation safely retry without duplicates |
| Security | Authorization checked on reads and writes; evidence references cannot leak cross-project KB/PC/ProjC content |
| Operations | Migration lock/latency, backup/restore rehearsal, rollback feature-flag test and invariant monitoring |

## 9. Decisions deliberately not made by this specification

These items need an implementation-time technical review or a separate Owner decision if they change product semantics:

1. Exact document repository/path adapter for WorkPackage Markdown, provided Git remains the content authority.
2. Whether Accountable Owner eligibility may ever include an organization/team principal instead of a human principal.
3. Exact WorkPackage lifecycle transition graph and reopening policy after `outcome_achieved`.
4. Whether a particular contractual WorkPackage requires a formal acceptance record distinct from Milestone acceptance.
5. Whether an existing Milestone criterion/verdict table can be safely generalized or must remain separate from the new revision-pinned acceptance model.
6. Exact lock implementation (advisory lock vs project graph-lock row), selected after concurrency test and DB operations review.
7. Exact SQL migration numbering and whether index creation needs a non-transactional migration.
8. The evidence intake transport for Milestone acceptance (criterion-scoped candidate evidence vs evidence references bound into the trusted red-line proposal); the selected design must freeze the exact evidence set at acceptance.

These are not permission to weaken the confirmed V1.0 invariants. Any conflict with a confirmed rule must be returned to the Owner as an explicit decision request.

## 10. Authorization boundary

This is a Proposed technical specification. It does not:

- authorize AI-PM code changes, SQL migrations, database writes or production deployment;
- activate an implementation Task or DEV-TASK-028;
- authorize changes to REST/MCP contracts, UI or Outbox runtime;
- approve any PR or release;
- supersede DEV-DECISION-003 §17.

Implementation may begin only after the approved design's executable DDL/FK details and exact-head compatibility are reviewed, all required technical decisions are resolved, and a separately scoped implementation Task is explicitly activated by the Owner. This approval alone does not activate such a Task.


## 11. Independent review disposition — 2026-12-08

- [DEV-REVIEW-001](../reviews/DEV-REVIEW-001-workpackage-persistence-spec-2026-12-08.md) reviewed V1.0 against `ai-pm/master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d`.
- V1.0 was **not ready for implementation approval**: five P1 and two P2 findings were recorded.
- V1.1 incorporates the specification-level corrections for Task assignment trigger coverage, Accountable Owner existence/eligibility, SignAcceptance integration and idempotency, WorkObjectEntry CHECK compatibility, TaskPlan WorkPackage identity, and producer inventory provenance.
- These amendments are design requirements only. No AI-PM implementation, database, migration, API, MCP, UI or Outbox runtime change has been made.
- Remaining implementation-time gates include exact DDL/FK target validation, executable concurrency tests, Milestone evidence-intake transport selection, and exact-head producer/source reconciliation.
- Status remains **Proposed technical specification — not approved for implementation** pending Owner approval.


## 12. Owner approval record — 2026-12-08

- The Project Owner explicitly approved DEV-PLAN-002 V1.1 as the WorkPackage persistence and migration **implementation design baseline** on 2026-12-08.
- Approval incorporates the independent-review disposition in DEV-REVIEW-001 and confirms V1.1 as the baseline for subsequent detailed DDL review and implementation planning.
- This is **not** authorization to modify AI-PM production code, database schema, migrations, REST/MCP contracts, UI or Outbox runtime; it does not authorize a production migration, merge, deployment or release.
- No implementation Task has been created or activated by this approval. A separately scoped Task and explicit activation are required before implementation work begins.
- The Owner-confirmed business/domain decisions in DEV-DECISION-003 §17 remain unchanged. Where the approved persistence specification makes an invariant explicit (including exactly one current Accountable Owner from object creation), implementation must preserve it; any conflict with the confirmed domain baseline must be raised rather than silently weakened.


## 13. Owner clarification — Accountable Owner cardinality (2026-12-08)

The Project Owner explicitly selected **exactly one current Accountable Owner from object creation** after DEV-PLAN-002 V1.1 approval. This is recorded as a formal clarification to the Domain Model V1.0 baseline in [DEV-DECISION-003 §23](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md#23-owner-clarification--exactly-one-current-accountable-owner-2026-12-08).

Implementation consequences already required by this specification's §4.9 and §6:

- Aggregate creation and its initial active-human Accountable Owner assignment must commit in one transaction.
- A partial unique index enforces at most one current Accountable Owner; a deferred existence check enforces at least one at commit.
- Owner replacement is atomic and preserves closed assignment history.
- A current Owner principal must remain active and `kind = 'human'`; deactivation/type conversion requires atomic Owner replacement first.
- Backfill/enforcement cannot proceed until every persisted Requirement and WorkPackage has an evidence-backed or human-confirmed eligible Owner.

This clarification resolves the cardinality ambiguity; it does not waive the remaining executable DDL review, exact-head compatibility, test, or authorization gates. DEV-PLAN-002 remains an approved design baseline, not an implementation authorization.
## 14. Owner domain clarification — Requirement Revision is the need version; no Baseline aggregate (2026-12-14)

Apply [DEV-DECISION-003 §32](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md#32-owner-decision--requirement-as-the-persistent-need-no-standalone-baseline-or-intent-aggregate-2026-12-14) as the governing domain clarification for this specification.

1. **No generic Baseline table or aggregate is added.** The persistent business/product need is the Requirement; the exact confirmed Requirement Revision is its authoritative version. The WorkPackage-to-Requirement relation continues to pin that exact revision.
2. A Requirement may be persisted and confirmed without a WorkPackage, Task or schedule. WorkPackage creation is a separate delivery-planning decision. Do not infer or auto-create a WorkPackage merely because a Requirement was saved.
3. Milestones remain optional checkpoint/acceptance objects. Keep the existing Milestone domain and SignAcceptance human-confirmation boundary; this clarification does not authorize a Milestone redesign or require one Milestone per Requirement/WorkPackage.
4. Requirement revisions may add, modify, remove, deprecate, merge or split requirement content. Preserve historical revisions. Rejected candidates do not replace the current confirmed revision; reversal of confirmed content requires a later revision.
5. A changed Requirement Revision does not automatically update work_package_requirement, Task execution-basis references, Milestone associations or evidence. Idevance must perform bounded impact analysis and explicitly decide whether affected delivery work remains valid, needs a new WorkPackage Revision/relation, must pause, or should be closed/superseded/revalidated.
6. WorkPackage Revision and Milestone Acceptance Revision remain their respective versioned domain content. Terms such as *design baseline*, *implementation baseline* or *source baseline* remain document/evidence governance labels only; none requires a generic Baseline domain object.

This addendum clarifies domain semantics without changing the approved 18-table direction, exact physical contract, or authorization boundary. It does not authorize DDL, migration, source/API/MCP/UI/event changes, implementation Task activation or deployment.
