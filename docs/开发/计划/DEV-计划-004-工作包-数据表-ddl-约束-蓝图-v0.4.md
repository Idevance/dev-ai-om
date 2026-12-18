# DEV-PLAN-004 — WorkPackage Table DDL and Constraint Blueprint V0.4

- Status: **PROPOSED FULL PHYSICAL BLUEPRINT — 18 TABLES — NOT APPROVED AS EXECUTABLE DDL — NOT IMPLEMENTATION AUTHORIZATION**
- Version: 0.4
- Date: 2026-12-08
- Parent logical baseline: [DEV-PLAN-002 V1.1](DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md) — original 14-table baseline, additively extended by [DEV-PLAN-006 V0.2](DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.2.md), Owner-approved under DEV-DECISION-003 §29
- Technical integration package: [DEV-PLAN-003 V0.3](DEV-PLAN-003-workpackage-18-table-technical-implementation-package-v0.3.md) — proposed, not executable DDL
- Implementation gap analysis: [DEV-REVIEW-005](../reviews/DEV-REVIEW-005-workpackage-current-implementation-gap-analysis-2026-12-08.md)
- Application Service Contract: [DEV-PLAN-005 V0.5](DEV-PLAN-005-workpackage-application-service-contract-v0.5.md) — Owner-approved under DEV-DECISION-003 §28
- Exact source inspected: [Idevance/ai-pm @ 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Source migration blob evidence:
  - `0001_baseline.sql`: `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`
  - `0010_design_domain.sql`: `6345eb367ef317da333754f1dba8fd5c268383a9`
  - `0051_pa05_work_item.sql`: `448622a7f0c20d7db038f84a3916e746edd33c20`
  - `0052_issue_risk_blocker.sql`: `d24fc6b9f070cbe2851387286ec0129943f298ce`
- Scope: table-by-table physical contract, exact key tuples, trigger obligations, and migration ordering for the 18-table WorkPackage model (14 original tables plus four approved Evidence/Outcome additions).

> This is a physical-schema design blueprint, not runnable migration SQL. It does not constitute executable DDL freeze, reserve a migration number, authorize implementation, or authorize a database operation. Every SQL fragment is a constraint pattern; exact types, constraint names, lock plans, SQL functions and runner behavior require final exact-head and staging validation.

## 1. Design rules and source facts

### 1.1 Non-negotiable rules inherited from DEV-PLAN-002 V1.1

1. WorkPackage content authority is Markdown + Git. PostgreSQL stores typed identity, lifecycle, immutable revision references, assignments, evidence, relations and audit.
2. Every persisted Requirement and WorkPackage has exactly one current Accountable Owner from creation through terminal lifecycle. No ownerless draft exception.
3. New delivery Tasks have exactly one Primary WorkPackage; administrative Tasks have none and require an explicit reason. Historical unclassified Tasks remain explicitly legacy.
4. WorkPackage decomposition is a project-local DAG with multiple parents allowed.
5. WorkPackage-to-Milestone is `contributes_to`; it does not accept a Milestone.
6. Milestone acceptance remains the single protected `SignAcceptance` path, human-only, immutable and idempotent.
7. Same-tenant and same-project relations are enforced by composite foreign keys, not application filters alone.
8. Historical rows and evidence are retained. No destructive cascade is introduced.

### 1.2 Exact source facts at the inspected commit

- `core.project` has `UNIQUE (tenant_id,id)`; that is the project-scope FK anchor.
- `core.principal` is global, has `kind` and `is_active`, and its kind CHECK permits `human / dev_agent / ai_pm / service`.
- `ai.project_document.doc_type` currently permits `requirement / decision / architecture / knowledge`; WorkPackage needs an additive value and consumer rollout.
- `ai.document_revision` stores `git_commit_sha`, `content_hash`, `status`, `created_by`, and tenant/project/document identity. Its current unique keys do not provide the full four-column WorkPackage FK anchor.
- Requirement, Requirement Revision, Task and Milestone lack the exact composite anchors needed by the proposed graph.
- Existing Requirement acceptance criteria, Task acceptance criteria/verdicts, TaskPlan and Task dependency models are distinct existing capabilities; WorkPackage must compose them without duplicating their aggregate ownership.
- Design/ADR roots and JSONB revisions exist, but no direct WorkPackage→Design/ADR relation is in the original 14-table graph as additively extended by DEV-PLAN-006 V0.2. Their same-scope key hardening is not part of this WorkPackage migration unless a typed relation is separately approved.
- `governance.approval_request` has a tenant-scoped proposal FK but does not enforce that its own `project_id` matches the proposal's project.
- WorkObjectEntry's SQL/Rust target set currently contains six values: `task / requirement / adr / issue / risk / blocker`; WorkPackage is not yet included.

The source inventory is not a live database catalog. Catalog drift, duplicate data and existing deployed constraints remain unknown until M0 preflight.

## 2. Shared physical conventions

### 2.1 Common columns

All new project-owned tables use:

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK, generated by `gen_random_uuid()`, except the Task assignment table whose task identity is the PK |
| `tenant_id` | uuid | NOT NULL |
| `project_id` | uuid | NOT NULL |
| `created_at` | timestamptz | NOT NULL DEFAULT now(), unless a domain-specific event timestamp is used |

Project-owned tables reference `core.project(tenant_id,id)`. Relations between project-owned aggregates carry both `tenant_id` and `project_id` on the relation row and include them in every endpoint FK.

All durable FKs default to `ON DELETE RESTRICT`. No `ON DELETE CASCADE` is permitted for the 18 tables. Actor columns (`created_by`, `updated_by`, `recorded_by`, `assigned_by`, `authored_by`, `accepted_by`) reference `core.principal(id)` unless a more specific existing actor contract is documented. Physical project deletion is outside this model.

### 2.2 Exact unique target anchors

The migration foundation must add these exact unique tuples before referencing FKs:

| Existing table | Required anchor |
|---|---|
| `ai.project_document` | UNIQUE (tenant_id, project_id, id); UNIQUE (tenant_id, project_id, id, doc_key) |
| `ai.document_revision` | UNIQUE (tenant_id, project_id, document_id, id) |
| `delivery.requirement` | UNIQUE (tenant_id, project_id, id) |
| `delivery.requirement_revision` | UNIQUE (tenant_id, project_id, requirement_id, id) |
| `delivery.task` | UNIQUE (tenant_id, project_id, id) |
| `delivery.milestone` | UNIQUE (tenant_id, project_id, id) |
| `ai.change_proposal` | UNIQUE (tenant_id, project_id, id) |
| `governance.approval_request` | UNIQUE (tenant_id, project_id, id) |

Do not add a duplicate project anchor to `core.project`; `UNIQUE(tenant_id,id)` already exists. Do not assume that two different two-column unique keys imply a three-column unique key. Design/ADR anchors are intentionally excluded from this WorkPackage migration foundation: no WorkPackage table references them through a typed FK. Evidence-domain references are validated by their source adapter. Reintroduce those anchors only with an approved typed relation and explicit scope change.

### 2.3 Revision and current-pointer convention

Every aggregate current pointer must identify a revision belonging to that same aggregate and project. Use a deferred composite FK from root to revision, and a matching FK from revision to root. The circular pair is initially deferred so aggregate root + first revision + current pointer can be created in one transaction.

A revision number is unique within its aggregate. It is not required to equal a Git document revision number; business revision and document revision are separate counters with an exact pinned identity pair.

## 3. Eighteen table contracts

### 3.1 `delivery.work_package` — aggregate root

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id, project_id` | uuid | NOT NULL, project scope |
| `code` | text | NOT NULL, stable project-local key |
| `status` | text | CHECK: draft, planned, in_progress, outcome_achieved, cancelled, superseded |
| `revision` | bigint | NOT NULL DEFAULT 1, optimistic concurrency |
| `doc_key` | text | NOT NULL, immutable canonical document key, must equal the linked project_document.doc_key |
| `document_id` | uuid | NOT NULL, stable canonical ai.project_document identity |
| `current_revision_id` | uuid | NOT NULL; deferred same-aggregate FK. Generate revision UUID before inserting the root, then insert root + revision in one transaction |
| `current_outcome_evaluation_id` | uuid | NULL unless status is `outcome_achieved`; deferred composite FK to a passed evaluation for this exact current revision |
| `outcome_achieved_at` | timestamptz | nullable; set only by evidence-guarded transition |
| `created_by, updated_by` | uuid | principal actor references |
| `created_at, updated_at` | timestamptz | NOT NULL |

Required keys:
- PK `(id)`; UNIQUE `(tenant_id,id)`; UNIQUE `(tenant_id,project_id,id)`; UNIQUE `(tenant_id,project_id,code)`; UNIQUE `(tenant_id,project_id,doc_key)`; UNIQUE `(tenant_id,project_id,id,document_id)`.
- FK `(tenant_id,project_id) → core.project(tenant_id,id)`.
- FK `(tenant_id,project_id,document_id,doc_key) → ai.project_document(tenant_id,project_id,id,doc_key)`.
- Deferred FK `(tenant_id,project_id,id,current_revision_id) → work_package_revision(tenant_id,project_id,work_package_id,id)`.
- Deferred FK `(tenant_id,project_id,id,current_revision_id,current_outcome_evaluation_id) → work_package_outcome_evaluation(tenant_id,project_id,work_package_id,work_package_revision_id,id)`; pointer is NULL outside `outcome_achieved`.
- CHECK status is `outcome_achieved` iff current evaluation pointer and `outcome_achieved_at` are both non-NULL; a deferred guard verifies the pointed evaluation passed.
- Index `(tenant_id,project_id,status,updated_at DESC)`.

A stable `doc_key` alone is not sufficient to prove that every WorkPackage revision uses the same canonical Git document. The root pins both `document_id` and `doc_key` through a composite FK to `ai.project_document`; each WorkPackage revision references that same root `document_id`.\n\nThe root must be inserted with its Accountable Owner and initial revision in one transaction. Generate the first revision UUID in the application/service before the root INSERT so `current_revision_id` is non-NULL from the first statement. The transaction must not commit with a missing revision or Owner.

### 3.2 `delivery.work_package_revision` — immutable Git-pinned revision

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id, project_id` | uuid | NOT NULL |
| `work_package_id` | uuid | NOT NULL |
| `revision_no` | integer | NOT NULL, > 0 |
| `document_id` | uuid | NOT NULL, canonical `ai.project_document` identity |
| `document_revision_id` | uuid | NOT NULL, exact Git-backed revision |
| `change_reason` | text | NOT NULL, non-empty |
| `authored_by` | uuid | NOT NULL |
| `criteria_sealed_at` | timestamptz | NULL only while the revision is being assembled inside its creating transaction; must be set exactly once before commit |
| `created_at` | timestamptz | NOT NULL |

Keys and FKs:
- UNIQUE `(tenant_id,project_id,work_package_id,revision_no)`.
- UNIQUE `(tenant_id,project_id,work_package_id,id)`.
- FK `(tenant_id,project_id,work_package_id,document_id) → work_package(tenant_id,project_id,id,document_id)` — every revision of one WorkPackage uses its one canonical document.
- FK `(tenant_id,project_id,document_id) → ai.project_document(tenant_id,project_id,id)`.
- FK `(tenant_id,project_id,document_id,document_revision_id) → ai.document_revision(tenant_id,project_id,document_id,id)`.

The document must have `doc_type='work_package'` after the coordinated document-type rollout. The exact Git commit and content hash remain stored in `ai.document_revision`; do not duplicate them as competing mutable fields.

**Criterion-set sealing invariant (added for DEV-DECISION-003 §30):** `criteria_sealed_at` is a one-way seal marker. A new revision is inserted unsealed, its complete criterion set is inserted in the same transaction, and the revision is sealed before commit. The only permitted logical change after INSERT is `criteria_sealed_at: NULL → transaction timestamp`, performed by the trusted `seal_work_package_revision` function; all identity, document pin, revision number, author, reason and creation fields are immutable from INSERT. Application roles have no direct UPDATE privilege on Revision. The deferred final-state guard rejects commit unless the revision is sealed and has at least one required criterion. A criterion may be inserted only while its parent revision is unsealed. Criterion UPDATE/DELETE is always rejected; changing a criterion requires a new WorkPackage Revision. No committed unsealed revision is valid.

The seal marker is database lifecycle metadata, not WorkPackage content authority. Markdown + Git remains authoritative for the criterion definitions and required flags; the relational rows are the integrity-enforced projection.

### 3.3 `delivery.work_package_outcome_criterion` — immutable revision-scoped criterion

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id, project_id` | uuid | NOT NULL |
| `work_package_id, work_package_revision_id` | uuid | NOT NULL |
| `criterion_key` | text | NOT NULL, stable within revision |
| `ordinal` | integer | NOT NULL, >= 0 |
| `required` | boolean | NOT NULL DEFAULT true |
| `criterion_ref` | text | NOT NULL, reference to criterion definition in pinned Markdown |
| `verification_kind` | text | NOT NULL; one of the six versioned operators defined in DEV-PLAN-006 |
| `verification_config` | jsonb | NOT NULL DEFAULT `{}`; validated operator parameter object; projection only |
| `verification_contract_version` | text | NOT NULL, non-empty |
| `criterion_definition_hash` | char(64) | NOT NULL, SHA-256 hex of canonical criterion definition in pinned Markdown |
| `created_at` | timestamptz | NOT NULL |

Keys:
- UNIQUE `(tenant_id,project_id,id)`.
- UNIQUE `(tenant_id,project_id,work_package_revision_id,criterion_key)`.
- UNIQUE `(tenant_id,project_id,work_package_id,work_package_revision_id,id)`.
- FK to exact WorkPackage revision by `(tenant_id,project_id,work_package_id,work_package_revision_id)`.
- CHECK non-empty criterion_key and criterion_ref; `verification_kind` in `human_confirmation / automated_check / artifact_integrity / review_verdict / numeric_threshold / source_authority`; `verification_config` must be a JSON object; non-empty contract version; definition hash must be 64 lowercase hex.

Criterion semantics are immutable for a given WorkPackage revision. A changed criterion requires a new WorkPackage revision and new criterion rows.

### 3.4 `delivery.work_package_evidence` — immutable criterion-scoped source reference

| Column | PostgreSQL type | Rule |
|---|---|---|
| `id` | uuid | PK, DEFAULT gen_random_uuid() |
| `tenant_id, project_id` | uuid | NOT NULL |
| `work_package_id, work_package_revision_id` | uuid | NOT NULL |
| `outcome_criterion_id` | uuid | NOT NULL |
| `evidence_domain, evidence_type` | varchar(64) | NOT NULL; lowercase adapter namespace and type |
| `source_object_key, source_revision_key` | varchar(512) | NOT NULL; canonical opaque keys, never UUID-coerced |
| `source_locator` | text | NULL; display/navigation only |
| `source_content_hash` | char(64) | NULL only where immutable source identity is sufficient |
| `source_authority_state` | varchar(64) | NOT NULL |
| `source_authority_ref` | varchar(512) | NULL |
| `adapter_contract_version` | varchar(64) | NOT NULL |
| `validated_at` | timestamptz | NOT NULL; trusted adapter validation time |
| `recorded_by` | uuid | NOT NULL, FK core.principal(id) |
| `recorded_at` | timestamptz | NOT NULL DEFAULT now() |
| `operation_id` | uuid | NOT NULL; project-scoped idempotency key |
| `request_payload_hash` | char(64) | NOT NULL; SHA-256 hex |
| `rationale` | text | NOT NULL, non-empty |

Keys and constraints:
- PK `(id)`; UNIQUE `(tenant_id,project_id,id)`.
- UNIQUE `(tenant_id,project_id,work_package_id,work_package_revision_id,outcome_criterion_id,id)`.
- UNIQUE `(tenant_id,project_id,work_package_id,work_package_revision_id,outcome_criterion_id,evidence_domain,evidence_type,source_object_key,source_revision_key)`.
- UNIQUE `(tenant_id,project_id,operation_id)`.
- FK `(tenant_id,project_id,work_package_id,work_package_revision_id) → work_package_revision(tenant_id,project_id,work_package_id,id)`.
- FK `(tenant_id,project_id,work_package_id,work_package_revision_id,outcome_criterion_id) → work_package_outcome_criterion(tenant_id,project_id,work_package_id,work_package_revision_id,id)`.
- FK `recorded_by → core.principal(id)`.
- ; source keys are trimmed/non-empty and within declared lengths; source hash is NULL or 64 lowercase hex; request hash is 64 lowercase hex.
- Index `(tenant_id,project_id,work_package_id,work_package_revision_id,outcome_criterion_id,recorded_at DESC,id)`.
- Index `(tenant_id,project_id,evidence_domain,evidence_type,source_object_key,source_revision_key)`.

Append-only. Source adapters validate identity, visibility, scope, revision, hash and authority before insertion. Caller-supplied references or URL alone never qualify. Same operation ID + same payload hash returns the original row; changed payload rejects. Reinstatement requires a new evidence row. No polymorphic FK is attempted; locator is not identity or authority.

### 3.5 `delivery.work_package_requirement` — `realizes`

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id, project_id` | uuid | NOT NULL |
| `work_package_id` | uuid | NOT NULL |
| `requirement_id, requirement_revision_id` | uuid | NOT NULL |
| `valid_from` | timestamptz | NOT NULL |
| `valid_to` | timestamptz | nullable; current iff NULL |
| `recorded_by` | uuid | NOT NULL |
| `change_reason` | text | NOT NULL |
| `created_at` | timestamptz | NOT NULL |

Keys/FKs:
- UNIQUE `(tenant_id,project_id,id)`.
- FK WorkPackage `(tenant_id,project_id,work_package_id)`.
- FK Requirement `(tenant_id,project_id,requirement_id)`.
- FK exact Requirement revision `(tenant_id,project_id,requirement_id,requirement_revision_id)`.
- Partial UNIQUE current link `(tenant_id,project_id,work_package_id,requirement_id) WHERE valid_to IS NULL`.
- CHECK `valid_to IS NULL OR valid_to > valid_from`.

Re-baseline closes the old row and inserts a new row in one transaction. Requirement revision changes never silently update this relation.

The relation's endpoint identity (`work_package_id`, `requirement_id`, `requirement_revision_id`) and `valid_from` are immutable after INSERT. The only permitted UPDATE is a one-way `valid_to: NULL → non-NULL` close; DELETE is rejected. Re-targeting always closes the old relation and inserts a new relation. The close operation locks WorkPackage and Requirement roots in the global stable root order before updating the relation row. Valid-time intervals use inclusive `valid_from` and exclusive `valid_to`; for the same WorkPackage/Requirement pair, any historical/current interval overlap is rejected under the two-root lock, not merely duplicate active rows.

### 3.6 `delivery.work_package_decomposition` — project-local DAG edge

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id, project_id` | uuid | NOT NULL |
| `parent_work_package_id, child_work_package_id` | uuid | NOT NULL |
| `valid_from` | timestamptz | NOT NULL |
| `valid_to` | timestamptz | nullable; current iff NULL |
| `recorded_by` | uuid | NOT NULL |
| `change_reason` | text | NOT NULL |
| `created_at` | timestamptz | NOT NULL |

Keys/FKs:
- UNIQUE `(tenant_id,project_id,id)`.
- FK both endpoints to WorkPackage by exact `(tenant_id,project_id,id)`.
- CHECK parent != child.
- Partial UNIQUE active directed edge `(tenant_id,project_id,parent_work_package_id,child_work_package_id) WHERE valid_to IS NULL`.
- CHECK valid interval.

Multiple parents per child are allowed. No unique constraint may restrict child to one parent.

Cycle guard contract:
1. Every edge insert or closure obtains the same transaction-scoped advisory lock derived from tenant + project. Endpoint UPDATE is forbidden; a retarget is close-old + insert-new.
2. Under the lock, adding parent → child is rejected if recursive traversal from child following active outgoing edges reaches parent.
3. The cycle check and edge mutation happen in the same transaction.
4. All writes are routed through one privileged DB function or a trigger-enforced protocol; direct alternate writers cannot skip the lock.
5. Concurrent opposite-edge and longer-cycle tests must prove serialization. Hash collisions may over-serialize projects but must never weaken correctness.
6. The active edge predicate is consistently `valid_to IS NULL`; history is retained. Endpoint identity and `valid_from` are immutable; the only permitted UPDATE is one-way closure of `valid_to`, under the same project advisory lock. Changing an endpoint is close-old + insert-new, never UPDATE of endpoint columns. Valid-time intervals use inclusive `valid_from` and exclusive `valid_to`; overlapping intervals for the same directed edge are rejected while holding the project advisory lock. Cycle detection remains over the active graph (`valid_to IS NULL`), not historical snapshots.

### 3.7 `delivery.work_package_milestone` — `contributes_to`

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id, project_id` | uuid | NOT NULL |
| `work_package_id, milestone_id` | uuid | NOT NULL |
| `contribution_ref` | text | optional typed reference |
| `valid_from, valid_to` | timestamptz | valid-time interval |
| `recorded_by` | uuid | NOT NULL |
| `change_reason` | text | NOT NULL |
| `created_at` | timestamptz | NOT NULL |

Keys/FKs:
- UNIQUE `(tenant_id,project_id,id)`.
- FK WorkPackage and Milestone using tenant/project composite keys.
- Partial UNIQUE active pair `(tenant_id,project_id,work_package_id,milestone_id) WHERE valid_to IS NULL`.
- CHECK valid interval.

No trigger may translate this relation into Milestone status or acceptance. Many WorkPackages may contribute to one Milestone. Endpoint identity and `valid_from` are immutable; only one-way `valid_to` closure is permitted. Retargeting closes the old edge and inserts a new one while locking WorkPackage and Milestone roots in global order. Valid-time intervals use inclusive `valid_from` and exclusive `valid_to`; overlapping intervals for the same WorkPackage/Milestone pair are rejected under the two-root lock.

### 3.8 `delivery.work_package_task` — unique Primary WorkPackage

| Column | Type | Rule |
|---|---|---|
| `tenant_id, project_id` | uuid | NOT NULL |
| `task_id` | uuid | NOT NULL |
| `work_package_id` | uuid | NOT NULL |
| `assigned_by` | uuid | NOT NULL |
| `assigned_at` | timestamptz | NOT NULL |
| `reason` | text | NOT NULL |

Keys/FKs:
- PK `(tenant_id,project_id,task_id)` — exactly one possible Primary assignment per Task.
- FK Task `(tenant_id,project_id,task_id) → delivery.task(tenant_id,project_id,id)`.
- FK WorkPackage `(tenant_id,project_id,work_package_id) → delivery.work_package(tenant_id,project_id,id)`.
- Index `(tenant_id,project_id,work_package_id,assigned_at)`.

Do not add secondary/contributor Task assignments in V1.

### 3.9 `delivery.requirement_responsibility` — typed Requirement responsibility history

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id, project_id` | uuid | NOT NULL |
| `requirement_id` | uuid | NOT NULL |
| `principal_id` | uuid | NOT NULL, FK core.principal(id) |
| `role` | text | accountable_owner / contributor / domain_reviewer |
| `valid_from, valid_to` | timestamptz | valid-time interval |
| `assigned_by` | uuid | NOT NULL |
| `change_reason` | text | NOT NULL |
| `created_at` | timestamptz | NOT NULL |

Keys/FKs:
- UNIQUE `(tenant_id,project_id,id)`.
- FK Requirement `(tenant_id,project_id,requirement_id)`.
- FK Principal `(principal_id) → core.principal(id)`.
- Partial UNIQUE current Accountable Owner `(tenant_id,project_id,requirement_id) WHERE role='accountable_owner' AND valid_to IS NULL`.
- Partial UNIQUE current duplicate role assignment `(tenant_id,project_id,requirement_id,principal_id,role) WHERE valid_to IS NULL`.
- CHECK role enum text and valid interval.

### 3.10 `delivery.work_package_responsibility` — typed WorkPackage responsibility history

Same structure as Requirement responsibility, with `work_package_id` replacing `requirement_id`; all keys and partial indexes are typed to WorkPackage identity. Do not introduce a polymorphic responsibility table.

#### Shared Owner invariants for 3.9 and 3.10

- The partial unique index enforces at most one current Owner.
- Deferred database validation enforces at least one current Owner for every committed Requirement and WorkPackage.
- The aggregate root insert and initial Owner insert are one transaction; commit with no current Owner is rejected.
- Owner principal must be `is_active=true AND kind='human'`.
- Principal deactivation or kind change is rejected while any current Owner assignment exists, unless all affected objects receive valid replacement Owners in the same transaction.
- Contributor and Domain Reviewer never satisfy the Owner invariant.
- No Owner is inferred from Project Owner, creator, Task Assignee, Approver Grant or revision confirmer.
- Assignment history is append-only except for one permitted close operation: reassignment sets `valid_to` once from NULL to non-NULL and inserts a new row. All identity, principal, role, assigned_by, valid_from and reason fields are immutable; DELETE is rejected.
- Overlapping historical Accountable intervals are rejected. Parent-level serialization and an overlap check are mandatory; partial unique current index alone is insufficient. For all responsibility roles, duplicate overlapping intervals for the same object/principal/role are rejected; interval endpoints use inclusive valid_from and exclusive valid_to.

#### Required lock order

For any Owner create/replace operation:
1. Lock all involved principal rows in stable UUID order (`FOR UPDATE`).
2. Verify every new Owner is active human.
3. Lock the Requirement/WorkPackage aggregate root.
4. Close the old assignment and insert the new assignment.
5. Deferred commit check confirms exactly one current Owner and no interval overlap.

Principal active/kind mutation follows the same order: lock principal first, then inspect/lock affected aggregate roots in stable order. If a principal owns multiple objects, all relevant object locks are acquired in deterministic order. Any alternative lock order must be proven with deadlock tests before freeze.

### 3.11 `delivery.milestone_acceptance_revision` — versioned acceptance baseline

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id, project_id` | uuid | NOT NULL |
| `milestone_id` | uuid | NOT NULL |
| `acceptance_revision_no` | integer | NOT NULL, > 0 |
| `baseline_status` | text | draft / approved / superseded / legacy_unconfigured |
| `change_reason` | text | NOT NULL |
| `created_by` | uuid | NOT NULL |
| `created_at` | timestamptz | NOT NULL |
| `content_hash` | text | NOT NULL |

Keys/FKs:
- UNIQUE `(tenant_id,project_id,milestone_id,acceptance_revision_no)`.
- UNIQUE `(tenant_id,project_id,milestone_id,id)`.
- FK Milestone `(tenant_id,project_id,milestone_id)`.
- CHECK status includes `legacy_unconfigured` for migration backfill.
- Immutable baseline content; lifecycle status changes only through guarded audited transitions.

Add `delivery.milestone.current_acceptance_revision_id` with a deferred composite FK to the exact Milestone acceptance revision. It may be nullable only during additive M1; after every existing Milestone has a `legacy_unconfigured` baseline pointer, make it NOT NULL. Creating/approving/superseding a baseline and changing the pointer must advance the Milestone optimistic `revision` in the same transaction.

### 3.12 `delivery.milestone_acceptance_criterion` — baseline-scoped criteria

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id, project_id` | uuid | NOT NULL |
| `milestone_id, acceptance_revision_id` | uuid | NOT NULL |
| `criterion_key` | text | NOT NULL |
| `ordinal` | integer | NOT NULL, >= 0 |
| `required` | boolean | NOT NULL DEFAULT true |
| `criterion_ref` | text | NOT NULL, reference to baseline definition |
| `created_at` | timestamptz | NOT NULL |

Keys/FKs:
- UNIQUE `(tenant_id,project_id,milestone_id,acceptance_revision_id,criterion_key)`.
- UNIQUE `(tenant_id,project_id,milestone_id,acceptance_revision_id,id)`.
- FK to exact acceptance revision.
- Criteria are immutable after baseline approval.

### 3.13 `delivery.milestone_acceptance` — immutable acceptance decision

| Column | Type | Rule |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id, project_id` | uuid | NOT NULL |
| `milestone_id, acceptance_revision_id` | uuid | NOT NULL |
| `acceptance_no` | integer | NOT NULL, monotonically allocated per Milestone |
| `approval_id` | uuid | NOT NULL, trusted RedlineApproval identity |
| `accepted_by` | uuid | NOT NULL, human principal |
| `accepted_at` | timestamptz | NOT NULL |
| `expected_milestone_revision` | bigint | NOT NULL |
| `decision_reason` | text | NOT NULL |

Keys/FKs:
- UNIQUE `(tenant_id,project_id,milestone_id,acceptance_no)`.
- UNIQUE `(tenant_id,project_id,approval_id)` — one immutable result per trusted approval.
- UNIQUE `(tenant_id,project_id,milestone_id,id)`.
- UNIQUE `(tenant_id,project_id,milestone_id,acceptance_revision_id,id)` — target key for criterion-scoped evidence FK.
- FK Milestone `(tenant_id,project_id,milestone_id)`.
- FK exact baseline `(tenant_id,project_id,milestone_id,acceptance_revision_id)`.
- FK trusted approval `(tenant_id,project_id,approval_id) → governance.approval_request(tenant_id,project_id,id)`.
- FK actor `accepted_by → core.principal(id)`; database guard verifies active human at decision time.

The acceptance record is immutable. The composite unique anchor including `acceptance_revision_id` is mandatory for the evidence table's same-baseline FK. The Milestone status transition, row revision increment, acceptance row, selected evidence rows and audit entry commit in one transaction.

Idempotency behavior:
- The trusted approval identity comes only from `ExecutionContext.source = RedlineApproval { approval_id }`; never accept an arbitrary caller-supplied approval ID.
- Before checking stale `expected_milestone_revision`, look up an existing acceptance by the same approval ID and return that exact prior result.
- If approval is marked approved but no acceptance exists, report the recorded execution failure; do not fabricate success and do not silently re-run the acceptance command.
- Reacceptance after a separately authorized reopen uses a new `acceptance_no` and a new approval ID. The same approval ID can never create a second result.

### 3.14 `delivery.milestone_acceptance_evidence` — criterion-scoped immutable source snapshot

| Column | PostgreSQL type | Rule |
|---|---|---|
| `id` | uuid | PK, DEFAULT gen_random_uuid() |
| `tenant_id, project_id` | uuid | NOT NULL |
| `milestone_id, acceptance_revision_id` | uuid | NOT NULL |
| `milestone_acceptance_id, acceptance_criterion_id` | uuid | NOT NULL |
| `evidence_domain, evidence_type` | varchar(64) | NOT NULL |
| `source_object_key, source_revision_key` | varchar(512) | NOT NULL; canonical opaque keys |
| `source_locator` | text | NULL; navigation only |
| `source_content_hash` | char(64) | NULL only when immutable identity is sufficient |
| `source_authority_state` | varchar(64) | NOT NULL |
| `source_authority_ref` | varchar(512) | NULL |
| `adapter_contract_version` | varchar(64) | NOT NULL |
| `validated_at, receipt_expires_at` | timestamptz | NOT NULL; receipt fresh at acceptance commit |
| `validation_receipt_hash` | char(64) | NOT NULL; SHA-256 of trusted canonical receipt |
| `recorded_by` | uuid | NOT NULL, FK core.principal(id) |
| `recorded_at` | timestamptz | NOT NULL DEFAULT now() |

Keys and FKs:
- PK `(id)`; UNIQUE `(tenant_id,project_id,id)`.
- UNIQUE `(tenant_id,project_id,milestone_acceptance_id,acceptance_criterion_id,evidence_domain,evidence_type,source_object_key,source_revision_key)`.
- FK acceptance `(tenant_id,project_id,milestone_id,acceptance_revision_id,milestone_acceptance_id) → milestone_acceptance(tenant_id,project_id,milestone_id,acceptance_revision_id,id)`.
- FK criterion `(tenant_id,project_id,milestone_id,acceptance_revision_id,acceptance_criterion_id) → milestone_acceptance_criterion(tenant_id,project_id,milestone_id,acceptance_revision_id,id)`.
- FK `recorded_by → core.principal(id)`.
- CHECK source keys/authority are non-empty and within declared lengths; hashes are 64 lowercase hex when present.
- Index `(tenant_id,project_id,milestone_acceptance_id,acceptance_criterion_id)`.

This is a separate immutable acceptance snapshot. It may cite a passed WorkPackage evaluation using its UUID as source_object_key and snapshot_hash as source_revision_key; it does not reuse WorkPackage evaluation mappings or Task review verdict tables. UPDATE/DELETE is rejected.

### 3.15 `delivery.work_package_evidence_invalidation` — append-only invalidation event

| Column | PostgreSQL type | Rule |
|---|---|---|
| `id` | uuid | PK, DEFAULT gen_random_uuid() |
| `tenant_id, project_id` | uuid | NOT NULL |
| `work_package_id, work_package_revision_id` | uuid | NOT NULL |
| `outcome_criterion_id, evidence_id` | uuid | NOT NULL; exact evidence/criterion identity |
| `invalidation_kind` | text | NOT NULL; controlled vocabulary below |
| `source_domain` | text | NOT NULL; source that emitted the authoritative invalidation |
| `source_event_key` | text | NULL for human-originated events; otherwise canonical opaque event key |
| `reason` | text | NOT NULL, non-empty |
| `source_event_hash` | text | NULL or SHA-256 hex of canonical source event payload |
| `recorded_by` | uuid | NOT NULL, FK core.principal(id) |
| `recorded_at` | timestamptz | NOT NULL DEFAULT now() |
| `operation_id` | uuid | NOT NULL; idempotency key |
| `request_payload_hash` | text | NOT NULL; SHA-256 hex |

Keys and constraints:
- PK `(id)`; UNIQUE `(tenant_id,project_id,id)`.
- UNIQUE `(tenant_id,project_id,work_package_id,work_package_revision_id,evidence_id,id)`.
- UNIQUE `(tenant_id,project_id,operation_id)`.
- Partial UNIQUE `(tenant_id,project_id,evidence_id,source_domain,source_event_key) WHERE source_event_key IS NOT NULL`.
- FK `(tenant_id,project_id,work_package_id,work_package_revision_id,outcome_criterion_id,evidence_id) → work_package_evidence(tenant_id,project_id,work_package_id,work_package_revision_id,outcome_criterion_id,id)`.
- FK `recorded_by → core.principal(id)`.
- CHECK `invalidation_kind IN ('source_retracted','authority_withdrawn','content_hash_mismatch','source_revision_declared_invalid','human_invalidated')`.
- CHECK source_domain and reason are non-empty; hash fields are NULL or lowercase 64-character SHA-256 hex.
- Index `(tenant_id,project_id,work_package_id,evidence_id,recorded_at DESC)`.

Write protocol:
- INSERT only through `delivery.invalidate_work_package_evidence(...)` (function contract in §3.19). That function locks WorkPackage root first, then target evidence row, then inserts the event. UPDATE/DELETE is rejected.
- Requester-specific access denial is not a global invalidation. It aborts the requesting operation without creating an invalidation event.
- Duplicate source event for the same evidence returns the original row. The same source event may invalidate different evidence rows.
- Invalidation never rewrites prior evaluation or Milestone acceptance snapshots. A new evidence row is required for any later reinstatement.

### 3.16 `delivery.work_package_outcome_evaluation` — immutable evaluation header

| Column | PostgreSQL type | Rule |
|---|---|---|
| `id` | uuid | PK, DEFAULT gen_random_uuid() |
| `tenant_id, project_id` | uuid | NOT NULL |
| `work_package_id, work_package_revision_id` | uuid | NOT NULL; exact evaluated revision |
| `evaluation_no` | bigint | NOT NULL, > 0; allocated under WorkPackage root lock |
| `result` | text | NOT NULL: passed / failed / indeterminate |
| `criteria_manifest_hash` | text | NOT NULL; SHA-256 hex |
| `evaluator_contract_version` | text | NOT NULL |
| `evidence_set_hash` | text | NOT NULL; SHA-256 hex |
| `snapshot_hash` | text | NOT NULL; SHA-256 hex |
| `evaluated_by` | uuid | NOT NULL, FK core.principal(id); Agent audit must also retain sponsor identity in audit context |
| `evaluated_at` | timestamptz | NOT NULL |
| `operation_id` | uuid | NOT NULL; project-scoped idempotency key |
| `request_payload_hash` | text | NOT NULL; SHA-256 hex |
| `summary` | text | NULL; explanatory only, not authoritative |

Keys and constraints:
- PK `(id)`; UNIQUE `(tenant_id,project_id,id)`.
- UNIQUE `(tenant_id,project_id,work_package_id,id)`.
- UNIQUE `(tenant_id,project_id,work_package_id,work_package_revision_id,id)` — exact current-evaluation pointer target.
- UNIQUE `(tenant_id,project_id,work_package_id,evaluation_no)`.
- UNIQUE `(tenant_id,project_id,operation_id)`.
- FK `(tenant_id,project_id,work_package_id,work_package_revision_id) → work_package_revision(tenant_id,project_id,work_package_id,id)`.
- FK `evaluated_by → core.principal(id)`.
- CHECK result in `passed / failed / indeterminate`; positive evaluation number; non-empty contract version; all hashes lowercase 64-character SHA-256 hex.
- Index `(tenant_id,project_id,work_package_id,evaluated_at DESC,evaluation_no DESC)`.
- Index `(tenant_id,project_id,work_package_revision_id,result)`.

Immutability:
- Header is INSERT-only. The evaluation function inserts it only after all Phase A receipts are available and Phase B has locked/validated local rows.
- Every explicit evaluation attempt is persisted only if Phase B can atomically persist a complete snapshot. Requester access denial aborts without a stored evaluation. Temporary source outage may persist an `indeterminate` evaluation. Database/transaction failure persists nothing.
- Same operation ID + same payload hash returns the original evaluation; same ID + different hash rejects. Replay lookup precedes expected-revision validation.

### 3.17 `delivery.work_package_outcome_evaluation_criterion` — immutable per-criterion result

| Column | PostgreSQL type | Rule |
|---|---|---|
| `id` | uuid | PK, DEFAULT gen_random_uuid() |
| `tenant_id, project_id` | uuid | NOT NULL |
| `work_package_id, work_package_revision_id` | uuid | NOT NULL |
| `evaluation_id, outcome_criterion_id` | uuid | NOT NULL |
| `criterion_key_snapshot` | text | NOT NULL; exact key from immutable criterion row |
| `criterion_definition_hash` | text | NOT NULL; copied exact definition hash |
| `required_snapshot` | boolean | NOT NULL |
| `verification_kind` | text | NOT NULL; exact operator kind |
| `verification_contract_version` | text | NOT NULL |
| `verdict` | text | NOT NULL: passed / failed / indeterminate / not_evaluated |
| `input_hash` | text | NOT NULL; SHA-256 hex of canonical typed operator inputs |
| `reason_code` | text | NULL only for passed; stable machine-readable result |
| `result_summary` | text | NULL; explanatory display text |
| `created_at` | timestamptz | NOT NULL DEFAULT now() |

Keys and constraints:
- PK `(id)`; UNIQUE `(tenant_id,project_id,id)`.
- UNIQUE `(tenant_id,project_id,evaluation_id,outcome_criterion_id)`.
- UNIQUE `(tenant_id,project_id,work_package_id,work_package_revision_id,evaluation_id,id,outcome_criterion_id)` — exact mapping target.
- FK `(tenant_id,project_id,work_package_id,work_package_revision_id,evaluation_id) → work_package_outcome_evaluation(tenant_id,project_id,work_package_id,work_package_revision_id,id)`.
- FK `(tenant_id,project_id,work_package_id,work_package_revision_id,outcome_criterion_id) → work_package_outcome_criterion(tenant_id,project_id,work_package_id,work_package_revision_id,id)`.
- CHECK verdict in declared set; required snapshots cannot be `not_evaluated`; failed/indeterminate/not_evaluated requires non-empty reason_code; hashes are lowercase 64-character SHA-256 hex.
- Index `(tenant_id,project_id,evaluation_id,verdict)`.
- One row is required for every criterion in the evaluated revision. Overall `passed` requires all required criterion rows to be `passed`; optional `not_evaluated` does not block pass. An overall `failed` requires at least one required `failed`; overall `indeterminate` applies when no definitive failure exists but at least one required criterion is indeterminate.
- INSERT-only; no UPDATE/DELETE. The parent evaluation trigger/deferred guard validates result aggregation and exact criterion-set coverage at commit.

### 3.18 `delivery.work_package_outcome_evaluation_evidence` — immutable criterion/evidence snapshot mapping

| Column | PostgreSQL type | Rule |
|---|---|---|
| `id` | uuid | PK, DEFAULT gen_random_uuid() |
| `tenant_id, project_id` | uuid | NOT NULL |
| `work_package_id, work_package_revision_id` | uuid | NOT NULL |
| `evaluation_id, evaluation_criterion_id, outcome_criterion_id, evidence_id` | uuid | NOT NULL; all endpoints same aggregate/revision/criterion |
| `disposition` | text | NOT NULL: supporting / rejected |
| `reason_code` | text | required for rejected; stable reason |
| `observed_source_revision_key` | text | NOT NULL; exact source revision returned by adapter |
| `observed_content_hash` | text | NULL only when adapter contract says source identity is sufficient |
| `observed_authority_state` | text | NOT NULL |
| `observed_authority_ref` | text | NULL |
| `adapter_contract_version` | text | NOT NULL |
| `validated_at` | timestamptz | NOT NULL |
| `receipt_expires_at` | timestamptz | NOT NULL; Phase B rejects expired receipts |
| `validation_receipt_hash` | text | NOT NULL; SHA-256 of trusted canonical receipt |
| `created_at` | timestamptz | NOT NULL DEFAULT now() |

Keys and constraints:
- PK `(id)`; UNIQUE `(tenant_id,project_id,id)`.
- UNIQUE `(tenant_id,project_id,evaluation_criterion_id,evidence_id)`; one disposition per exact evidence/result pair.
- FK `(tenant_id,project_id,work_package_id,work_package_revision_id,evaluation_id,evaluation_criterion_id,outcome_criterion_id) → work_package_outcome_evaluation_criterion(tenant_id,project_id,work_package_id,work_package_revision_id,evaluation_id,id,outcome_criterion_id)`.
- FK `(tenant_id,project_id,work_package_id,work_package_revision_id,outcome_criterion_id,evidence_id) → work_package_evidence(tenant_id,project_id,work_package_id,work_package_revision_id,outcome_criterion_id,id)`.
- CHECK disposition in `supporting / rejected`; rejected requires non-empty reason_code; hashes lowercase 64-character SHA-256 hex; expiry is after validation time.
- Index `(tenant_id,project_id,evaluation_id,evaluation_criterion_id)`.
- Index `(tenant_id,project_id,evidence_id,evaluation_id)`.
- Evidence mappings are INSERT-only. The evidence-set hash includes supporting mappings only; rejected mappings remain to explain failure but never support achievement.
- A trigger/deferred guard checks that `observed_source_revision_key` equals the evidence row's `source_revision_key`, the observed hash matches the persisted hash when required, and the validation receipt has not expired at commit. A later invalidation is a separate event and does not rewrite this snapshot.

### 3.19 Required database write-path, trigger and privilege contracts

This is a physical contract, not runnable SQL. Exact database role names and grants are finalized only after M0 exact-head/runtime-role inspection.

**Global cross-table lock order (applies to all 18 tables and existing parent aggregates)**

The per-feature lock orders above are subordinate to one global order. A transaction that writes more than one WorkPackage-related table MUST acquire locks in this order; it must never acquire a later class and then request an earlier class:

1. **Coordination locks**, when needed, before any row lock: acquire session-scoped project/document Git-coordination locks before opening the PostgreSQL transaction; acquire transaction-scoped DAG/project advisory locks as the first statements inside the transaction. If multiple coordination locks are needed, acquire them in a fixed namespace/key order. No remote Git or source-adapter call occurs while a PostgreSQL transaction/row lock is held.
2. **Principal rows**, for every actor/owner/assignee/approver identity whose eligibility or FK identity is part of the command, sorted by principal UUID. Acquire the strongest required row-lock mode up front; do not later upgrade a previously acquired weaker lock after aggregate locks. Owner eligibility/handover uses the explicit principal serialization required by §3.10.
3. **Authorization-scope rows**, including active Team membership and explicit Agent/Runner Project assignment/binding rows, sorted by stable typed key. The human command holds a lock mode that conflicts with membership revocation for the duration of the local transaction; Agent commands lock and validate only their explicit assignment/binding. Exact table names and lock modes depend on the merged TEAM-COLLAB-GREENFIELD-001 schema and must be reconciled at exact-head review.
4. **Aggregate roots**, sorted by stable typed key (schema/domain, tenant_id, project_id, aggregate_type, aggregate_id). This includes Tenant/Team/Project, WorkPackage, Requirement, Task, Milestone, Product and trusted Approval roots touched by one transaction. When only one WorkPackage is touched, this reduces to the WorkPackage root.
5. **Revision/baseline rows**, sorted by aggregate type and UUID: WorkPackage Revision, Requirement Revision, Milestone Acceptance Revision and their immutable criterion rows where row locks are needed.
6. **Evidence rows**, ascending UUID, after the WorkPackage root and exact Revision have been locked.
7. **Append-only child/event rows** and audit/outbox writes last. Deferred validators perform read-only final-state checks and must not introduce a new lock at commit.

**Why the global order is necessary:** Owner handover locks Principal rows before the WorkPackage/Requirement root (§3.10). Other operations also write actor FKs such as recorded_by, evaluated_by, authored_by or accepted_by. If one path locks a WorkPackage root and then waits on a Principal row while an Owner handover holds that Principal and waits on the root, PostgreSQL can deadlock. Therefore every command must identify and lock all relevant principal identities before acquiring aggregate roots. The transaction must not discover a new actor/owner requiring a stronger lock after step 3; it must abort and retry from the beginning if that occurs.

The same rule applies across multiple aggregates: sort and acquire all root locks before locking any revision/evidence/child row. For example, a transaction touching a Requirement and WorkPackage locks both roots in the canonical typed-key order before either revision or responsibility row. A transaction that cannot know its full lock set in advance must split into a preflight phase and a single deterministic local transaction, or use a separately reviewed retry protocol.

**No hidden late locks:** deferred constraint-trigger functions may SELECT final state but may not issue SELECT ... FOR UPDATE, take advisory locks, call remote adapters, or invoke command functions that acquire locks. Any trigger that must serialize a write does so in a BEFORE trigger or through the command function before the row mutation. Foreign-key checks still acquire their normal internal key-share locks; the global order must account for referenced parent rows and must not add explicit reverse-order locks in trigger code.

**Actor and authorization identity checks:** the common actor-FK convention in §2.1 applies to every `created_by`, `updated_by`, `recorded_by`, `assigned_by`, `authored_by`, `accepted_by`, `evaluated_by` and equivalent actor column, including responsibility assignment actors. Where a field is a principal identity, it must have an explicit FK to `core.principal(id)`; omission from an individual table's short FK list is not permission to omit the FK. A principal FK proves identity existence only, not tenant/team membership or active-human eligibility. The service must validate the correct Tenant/Team membership or explicit Agent assignment under the authorization-scope lock in step 3. This must be reconciled with the Team-collaboration schema before DDL freeze.

This is a design-level deadlock prevention contract. Exact row-lock modes, principal sets, advisory-lock namespaces and all cross-aggregate command paths require source-level inventory and two-session deadlock tests before executable DDL freeze.
| Write path | Required lock order | Allowed mutation | Required enforcement |
|---|---|---|---|
| Record evidence | WorkPackage root → exact revision/criterion validation | INSERT one evidence row | Single `record_work_package_evidence` function; direct table DML revoked |
| Invalidate evidence | WorkPackage root → evidence row | INSERT one invalidation row | Single `invalidate_work_package_evidence` function; trigger verifies parent/evidence lock protocol; direct table DML revoked |
| Evaluate outcome | WorkPackage root → candidate evidence rows in ascending UUID order | INSERT evaluation header/results/mappings; conditionally update root status/pointer | Single transaction-borrowing `evaluate_work_package_outcome_in_tx` function after external preflight; no remote calls in function |
| Reopen | WorkPackage root | UPDATE root status/pointer/revision/audit only | Existing guarded domain command path; clear pointer and require reason; no history deletion |
| Create/seal revision criteria | WorkPackage root → exact revision | INSERT new revision and its full criterion set; set one-way seal marker; update current revision pointer | One transaction; BEFORE triggers acquire root then revision locks; criterion INSERT allowed only while unsealed; criterion UPDATE/DELETE rejected; deferred final-state guard requires sealed revision and ≥1 required criterion |
| Milestone acceptance | Milestone root → acceptance baseline/criterion rows | INSERT acceptance and frozen evidence rows; update Milestone state/revision | `SignAcceptance` only, same PostgreSQL transaction; trusted approval identity and active-human Team membership enforced at service boundary |
| DAG decomposition | Coordination lock → principal/authorization scope → project-local DAG advisory lock → edge mutation | INSERT edge or close valid_to | One serialized recursive cycle check; endpoint columns immutable |
| Task Primary assignment | Principal/authorization scope → Task + WorkPackage roots in stable typed-key order | INSERT assignment; delete only through atomic Task compensation | Deferred classification guard enforces delivery exactly one / administrative zero; task and assignment mutation serialized across both roots; no alternate writer |
| Requirement realization | Principal/authorization scope → WorkPackage + Requirement roots (stable order) → exact Requirement Revision | INSERT relation; close prior current relation | One command; endpoint identity immutable; only one-way valid_to closure; deferred/partial-unique current-link invariant |
| WorkPackage decomposition | Coordination lock → actor/authorization rows → project roots as needed | INSERT edge; close edge | One project-scoped advisory lock serializes reachability check + mutation; endpoints immutable; cycle check in same transaction |
| Milestone contribution | Principal/authorization scope → WorkPackage + Milestone roots (stable order) | INSERT contribution; close prior contribution | Endpoint identity immutable; one-way valid_to closure; never changes Milestone acceptance/status |
| Owner responsibility | Principal rows sorted UUID → Requirement/WorkPackage roots sorted typed key | INSERT assignment; close prior assignment | Exactly-one current Owner deferred guard; active-human check; no direct history mutation/deletion except one-way close |
| Milestone baseline/criteria | Principal/authorization scope → Milestone root → exact Acceptance Revision | INSERT draft baseline/criteria; edit draft criteria only through guarded command; approve/seal or supersede baseline | All draft criterion mutations serialize on root→revision; direct table DML revoked; approved baseline/criteria immutable |


Database enforcement:
1. Revoke application-role direct INSERT/UPDATE/DELETE on the four new tables, evidence table, and Milestone acceptance evidence table. Grant EXECUTE only on approved command functions. Read access follows the existing source-domain policy and Team-wide human visibility baseline; Agent access remains explicitly Project-bound.
2. Functions use a fixed safe `search_path`, schema-qualified objects, no dynamic SQL from request values, and a narrowly scoped owner role. SECURITY DEFINER is used only where required to enforce the privilege boundary; the runtime role matrix is a required M0 artifact.
3. A BEFORE INSERT trigger on invalidation obtains/validates WorkPackage-root then evidence-row locks in that order, preventing a future alternate writer from bypassing serialization. It rejects an INSERT if the evidence row is outside the exact tenant/project/revision/criterion tuple.
4. Evaluation obtains the WorkPackage root lock first and locks all evidence rows by ascending UUID. It queries invalidations only after all evidence locks have been acquired. READ COMMITTED is required for the post-lock statement to see a concurrent invalidation committed while waiting.
5. Evidence, invalidation, evaluation header, evaluation criterion, evaluation evidence and Milestone acceptance evidence rows reject UPDATE and DELETE. No administrative bypass is exposed to ordinary app roles; controlled repair requires a separately audited migration/maintenance procedure.
6. Required-Criterion enforcement uses two distinct trigger layers; the deferred trigger is not treated as a concurrency lock. BEFORE ROW triggers on WorkPackage Revision INSERT and Outcome Criterion INSERT acquire `work_package` root `FOR UPDATE` first, then the exact Revision row `FOR UPDATE`; all revision/criterion writers use this root→revision order. Revision INSERT creates an unsealed revision; Criterion INSERT is allowed only while `criteria_sealed_at IS NULL`. A BEFORE UPDATE trigger on Revision permits only the one-way NULL→non-NULL seal-marker transition issued by the trusted seal function and rejects all other revision mutation; BEFORE UPDATE/DELETE on Criterion always rejects. The revision command inserts the revision, all criterion rows, seals it and advances the root pointer in one transaction. DEFERRABLE INITIALLY DEFERRED constraint triggers on Revision INSERT/seal and Criterion INSERT validate final transaction state at commit: the revision exists, is sealed, and has at least one `required=true` criterion. Thus an empty or unsealed revision cannot commit, and post-seal criterion changes are impossible through application roles or direct table DML. The Markdown/Git validator enforces the same rule before the revision is admitted. The deferred outcome guard independently rechecks that the exact evaluated/current revision is sealed and has ≥1 required criterion; status `outcome_achieved` iff the current pointer is non-NULL; pointer references a `passed` evaluation for the exact current revision; every required criterion has one passed result; and the evaluation contains the complete criterion set for that revision. For all other statuses, pointer is NULL and `outcome_achieved_at` is NULL. The BEFORE triggers provide serialization; deferred triggers provide commit-time final-state validation.
7. Root status/pointer/time/revision changes and audit record are one transaction. The evaluation function may not commit independently; it borrows the caller transaction. A failure rolls back the evaluation and root transition together.
8. All source adapters run before opening the PostgreSQL transaction. Receipt payloads are internal trusted values, never accepted from client JSON. Persist normalized receipt fields and a canonical receipt hash; do not persist an opaque unverified receipt blob as authority.
9. Invalidation does not auto-clear a current evaluation pointer or rewrite WorkPackage status. A later explicit Reopen is required under DEV-DECISION-003 §24.
10. Record-evidence and invalidate-evidence paths must use the same root-first serialization rule. Evaluation/revision/reopen paths must follow the lock order in this section. No alternate SQL writer may be introduced without extending this writer inventory and concurrency tests.

## 4. Canonical serialization and hash contract

All hash values are lowercase hexadecimal SHA-256 (64 characters). Canonicalization version is `idevance-canonical-json-v1`:
1. Build a typed JSON object from normalized database values and immutable source receipts; never hash raw request JSON.
2. Normalize all Unicode string values to NFC before serialization. Use RFC 8785 JSON Canonicalization Scheme for object-key ordering, escaping and scalar serialization after normalization.
3. Represent exact decimal quantities as normalized decimal strings with an explicit unit; do not use binary floating-point for business threshold inputs.
4. Sort criterion arrays by `criterion_key` (then immutable criterion UUID as tie-breaker); sort evidence mappings by evidence UUID; sort any other set-valued array by its stable typed key.
5. Include semantic fields only: WorkPackage revision ID, criterion definition hashes, required flags, operator kinds/versions/config hashes, verdicts/reason codes, evidence typed identity, observed source revision/hash/authority, adapter version and receipt hash.
6. Exclude evaluated/recorded timestamps, generated row UUIDs, actor display names, source locators, summaries and other non-semantic display text from semantic hashes. Operation IDs are included only in the request payload hash, not the outcome snapshot hash.
7. Domain-separate each digest with a UTF-8 prefix followed by NUL: `idevance.wp.criteria-manifest.v1`, `idevance.wp.evidence-set.v1`, `idevance.wp.evaluation-snapshot.v1`, `idevance.wp.operation-payload.v1`, `idevance.wp.validation-receipt.v1`. Hash = SHA-256(prefix || 0x00 || canonical_bytes).
8. `criteria_manifest_hash` covers all criteria and verification contracts in the exact WorkPackage revision. `evidence_set_hash` covers only supporting mappings plus the observed receipt snapshot. `snapshot_hash` covers the manifest hash, overall result, per-criterion snapshots and supporting evidence-set hash. Rejected evidence is retained in normalized rows and contributes to the failed evaluation's full snapshot hash, but never to the supporting evidence-set hash.

The canonicalization version and hash prefixes are immutable contract identifiers. Any semantic change requires a new version and conformance fixtures.



## 5. Required cross-domain FK foundation

The following anchors are additive prerequisites and must be installed before the 18 tables' referencing constraints:

```sql
-- Existing core.project UNIQUE (tenant_id,id) is reused.

ALTER TABLE ai.project_document
  ADD CONSTRAINT uq_project_document_tenant_project_id
  UNIQUE (tenant_id, project_id, id);

ALTER TABLE ai.project_document
  ADD CONSTRAINT uq_project_document_tenant_project_id_doc_key
  UNIQUE (tenant_id, project_id, id, doc_key);

ALTER TABLE ai.document_revision
  ADD CONSTRAINT uq_document_revision_tenant_project_document_id
  UNIQUE (tenant_id, project_id, document_id, id);

ALTER TABLE delivery.requirement
  ADD CONSTRAINT uq_requirement_tenant_project_id
  UNIQUE (tenant_id, project_id, id);

ALTER TABLE delivery.requirement_revision
  ADD CONSTRAINT uq_requirement_revision_tenant_project_requirement_id
  UNIQUE (tenant_id, project_id, requirement_id, id);

ALTER TABLE delivery.task
  ADD CONSTRAINT uq_task_tenant_project_id
  UNIQUE (tenant_id, project_id, id);

ALTER TABLE delivery.milestone
  ADD CONSTRAINT uq_milestone_tenant_project_id
  UNIQUE (tenant_id, project_id, id);

ALTER TABLE ai.change_proposal
  ADD CONSTRAINT uq_change_proposal_tenant_project_id
  UNIQUE (tenant_id, project_id, id);

ALTER TABLE governance.approval_request
  ADD CONSTRAINT uq_approval_request_tenant_project_id
  UNIQUE (tenant_id, project_id, id);

ALTER TABLE governance.approval_request
  ADD CONSTRAINT fk_approval_request_tenant_project_proposal
  FOREIGN KEY (tenant_id, project_id, proposal_id)
  REFERENCES ai.change_proposal (tenant_id, project_id, id);

```

This is an anchor inventory, not a ready-to-run migration. Existing duplicates, constraint names, index build strategy, validation order and catalog drift must be checked first. Each referenced tuple must exactly match the referenced unique key. Design/ADR same-scope anchors are excluded because the WorkPackage model has no direct typed relation to those aggregates.

## 6. Deferred constraint and trigger contracts

PostgreSQL `CHECK` constraints cannot express cross-row cardinality. The following invariants require deferred constraint triggers or a single privileged transactional write function plus defensive triggers. Per DEV-DECISION-003 §30, every immutable WorkPackage Revision must have at least one required Outcome Criterion; the Git/Markdown validator and deferred database guards must both enforce it.

### 6.1 Exactly-one Owner

Install deferred constraint triggers on:
- `delivery.requirement` INSERT/DELETE (and lifecycle changes if they affect persistence eligibility);
- `delivery.requirement_responsibility` INSERT/UPDATE/DELETE;
- `delivery.work_package` INSERT/DELETE;
- `delivery.work_package_responsibility` INSERT/UPDATE/DELETE.

At commit, validate every affected typed object:
- object exists (unless it was intentionally removed by a separately authorized transaction);
- exactly one current `accountable_owner` row exists;
- Owner principal is active and human;
- no overlapping Accountable Owner intervals exist.

For responsibility UPDATE, validate both OLD and NEW parent identities. For root INSERT, validate the newly inserted root. Root deletion is normally blocked by RESTRICT FKs and is not a supported lifecycle operation.

### 6.2 Principal eligibility serialization

Principal lifecycle triggers must reject deactivation or non-human kind change while current Owner assignments exist. The responsibility service and principal lifecycle service must use the shared principal-first lock order in §3.10. The existing `repo_platform_ops::set_principal_active` direct pool update must be moved behind this transaction boundary before Owner enforcement.

Do not rely on an eligibility SELECT without a row lock. Direct SQL must not bypass the principal trigger.

### 6.3 Task Primary assignment final-state guard

Install deferred constraint triggers on both:
- `delivery.task` INSERT/UPDATE of classification;
- `delivery.work_package_task` INSERT/UPDATE/DELETE.

For assignment UPDATE/DELETE validate both OLD and NEW task IDs. At commit, lock each affected Task row and query final transaction state:
- `delivery`: exactly one assignment;
- `administrative`: zero assignments and non-empty reason;
- `legacy_unclassified`: permitted only for pre-enforcement existing rows; new inserts are rejected by a separate immediate guard.

The Task row lock serializes final-state validation. Task and assignment must be inserted in one transaction. Task deletion remains RESTRICTed or must use a narrowly scoped compensation function that deletes the assignment and Task atomically after verifying no other durable references.

### 6.4 DAG cycle guard

Use a transaction-scoped project advisory lock derived from both tenant and project UUIDs. The database trigger/write function acquires the lock before recursive reachability check and mutation. All edge writers must use the same lock namespace. An application-only recursive query is not sufficient.

### 6.5 WorkPackage outcome transition guard

A transition to `outcome_achieved` must be driven only by a persisted immutable `work_package_outcome_evaluation` with `result='passed'` for the exact current WorkPackage Revision. The deferred guard verifies:
- the exact current WorkPackage Revision contains at least one `required = true` criterion (empty required set is invalid, never vacuously passed);
- current revision pointer and evaluation revision are identical;
- the evaluation criterion rows cover the exact criterion set for that revision;
- every required criterion has exactly one `passed` result;
- every supporting mapping points to evidence for the same tenant/project/WorkPackage/revision/criterion;
- the evidence rows had no committed invalidation when the evaluation acquired its locks;
- validation receipts match the persisted source revision/hash and were fresh at commit.

The evaluation rows, current evaluation pointer, `outcome_achieved_at`, WorkPackage status/revision and audit entry commit atomically. Reopen clears the pointer and timestamp but preserves every historical evaluation/evidence row. WorkPackage does not gain a formal accepted state.

### 6.6 Required Outcome Criterion cardinality and serialization (DEV-DECISION-003 §30)

This section makes the §3.19 summary executable as a precise trigger contract. PostgreSQL CHECK constraints cannot enforce a cross-row minimum. A deferred constraint trigger alone is insufficient for concurrency safety because its execution occurs at commit, after the transaction's earlier writes. The design therefore separates pre-write serialization from deferred final-state validation.

**A. Revision assembly and one-way seal**
1. Add nullable `criteria_sealed_at timestamptz` to `delivery.work_package_revision`. NULL means the revision is transaction-locally being assembled; non-NULL means its criterion set is immutable. A deferred guard makes it impossible to commit NULL.
2. The BEFORE INSERT guard locks the WorkPackage root first, then reads the current revision identity/number in a separate VOLATILE SPI command. For the initial revision, the root must point to NEW.id and NEW.revision_no must equal 1. For a successor, NEW.revision_no must equal the current revision_no + 1; no skipped, duplicate, stale or branch revision number is accepted. The root lock serializes this allocation.
3. The revision command runs one transaction: lock the WorkPackage root; insert the new revision unsealed; insert every criterion projection; call `seal_work_package_revision` (which locks root first, then the Revision row, before issuing its UPDATE); update `current_revision_id` and optimistic revision; write audit. No partially assembled revision is visible as committed state.
4. A revision BEFORE UPDATE trigger compares OLD and NEW and permits only `OLD.criteria_sealed_at IS NULL AND NEW.criteria_sealed_at IS NOT NULL`, with every other column byte/value-equivalent, and only when invoked under the trusted seal-function owner. It rejects a second seal, clearing the seal, or any content/identity mutation. Revision DELETE is rejected. The trigger itself MUST NOT acquire the WorkPackage root lock: PostgreSQL has already locked the target Revision row before invoking a row UPDATE trigger, so taking the root lock there would invert the required order. The trusted seal function must explicitly lock WorkPackage root → Revision row before issuing the UPDATE; app roles cannot issue that UPDATE directly.
5. Criterion BEFORE INSERT is the only allowed criterion mutation path. Criterion BEFORE UPDATE and BEFORE DELETE always raise an integrity exception. A changed/removed criterion requires a new WorkPackage Revision; no in-place edits or deletes are allowed.
6. Criterion INSERT rejects a sealed parent revision. It must match the exact tenant/project/WorkPackage/revision tuple. The trigger must not infer identity from caller-supplied project context.

**B. Mandatory pre-write lock protocol**
1. A BEFORE INSERT trigger on `work_package_revision` obtains `SELECT ... FROM delivery.work_package WHERE tenant_id/project_id/id match FOR UPDATE` before revision insertion. Root existence and scope are mandatory.
2. A BEFORE INSERT trigger on `work_package_outcome_criterion` obtains the same WorkPackage root `FOR UPDATE`, then the exact `work_package_revision` row `FOR UPDATE`, in that order. It verifies the revision remains unsealed before allowing insertion.
3. The `seal_work_package_revision` function explicitly locks WorkPackage root → Revision row before issuing the seal UPDATE. The BEFORE UPDATE trigger validates the one-way field-only transition and trusted function owner but acquires no additional locks: PostgreSQL locks the UPDATE target row before firing the trigger. This distinction is mandatory to avoid an actual Revision→root lock inversion. App roles have no direct UPDATE privilege.
4. All criterion/revision writers, including maintenance functions, must follow this lock order. Direct INSERT/UPDATE/DELETE on these tables by application roles is revoked; approved command functions are the only write interface. Defensive triggers remain installed. The seal function MUST be SECURITY DEFINER because application roles have no direct Revision UPDATE privilege; it is owned by the dedicated non-login least-privilege sealer role. The row-locking BEFORE trigger functions are also SECURITY DEFINER under the reviewed lock-trigger owner model. Superuser/trigger-disable operations are outside the application threat model and require separately controlled maintenance.
5. There is no OLD/NEW cross-revision move: criterion UPDATE is prohibited. A replacement criterion is represented only in a new revision. This avoids multi-root lock ordering and prevents identity transfer between revisions.
6. Evaluation uses READ COMMITTED and locks WorkPackage root `FOR UPDATE`, then exact current Revision `FOR UPDATE`, before reading the required criterion set and inserting the immutable evaluation. All revision/criterion writers acquire the root first, so evaluation cannot race a criterion writer. The required-count read occurs in a statement after acquiring the root lock; do not use REPEATABLE READ/SERIALIZABLE snapshots established before waiting on that lock without a separately proven protocol.

**C. Deferred final-state guards**
1. Install `DEFERRABLE INITIALLY DEFERRED` constraint triggers for Revision AFTER INSERT and AFTER UPDATE, and Criterion AFTER INSERT; the validator is a no-op for Revision UPDATE events that do not change the seal marker. Their shared validator resolves the exact revision identity from NEW and queries the transaction's final state.
2. At commit, require: parent WorkPackage exists; revision exists and is sealed; criterion set contains at least one row with `required IS TRUE`; all criterion rows belong to that exact revision; and the WorkPackage current pointer equals the newly inserted revision for a Revision INSERT event. The root-level deferred guard also requires `current_revision_id` to reference the highest `revision_no` for that WorkPackage, preventing pointer regression, orphan successor revisions and direct SQL rollback to an older revision.
3. A new revision and its full criteria must be created/sealed in one transaction. An insert without a required criterion fails at commit. An unsealed revision fails at commit. A criterion insert after sealing fails immediately.
4. Criterion UPDATE/DELETE do not need deferred OLD/NEW cardinality validation because the immediate immutability trigger rejects them. Any future exception to immutability requires a new reviewed lock/trigger design, including OLD and NEW identities.
5. The Git/Markdown validator must reject an immutable WorkPackage Revision with zero required criteria before the revision command is called. This is an earlier quality gate, not a replacement for database enforcement.

**D. Evaluation defense in depth**
1. Before evaluation rows are written, recheck that the exact requested revision is sealed and has at least one required criterion.
2. The deferred evaluation guard repeats the check for the exact evaluation revision and independently verifies complete criterion-result coverage, exactly one result per criterion, all required results passed for overall `passed`, and no empty required set.
3. A failed check aborts the whole transaction; it must never produce `outcome_achieved`, a passed evaluation or a current evaluation pointer.
4. The root status/pointer deferred guard also checks the current revision's required-criterion cardinality. This prevents a direct root UPDATE from bypassing evaluation-level validation.

**E. Required concurrency and adversarial tests**
- T1 creates revision R unsealed, inserts one required criterion, seals R and commits; T2 concurrently attempts to insert another criterion for R. T2 waits on root lock, then observes sealed R and fails.
- T1 creates R with only optional criteria and attempts to seal/commit; commit fails. A concurrent T2 attempting to add a required criterion cannot rescue T1's invalid transaction; after T1 rollback, T2 must fail because R does not exist.
- T1 inserts a required criterion while holding root lock; T2 attempts to seal or evaluate the same revision and blocks until T1 commits/rolls back. Final validation sees one serialized final state.
- Two transactions concurrently create successor revisions for the same WorkPackage. Root lock serializes them; optimistic expected-revision/CAS permits at most one successor to become current. Revision numbers must be exactly contiguous (current revision_no + 1), and a newly inserted revision must become current in that same transaction; gaps, orphan revisions and pointer regression fail.
- Direct SQL attempts to UPDATE/DELETE a criterion, change `required`, move a criterion to another revision, unseal a revision, reseal it, or change any immutable revision field all fail.
- Direct SQL attempts to insert a criterion after seal fail; attempts to commit an unsealed/zero-required revision fail.
- Evaluation racing revision creation/criterion assembly is serialized by root lock; it evaluates only the exact sealed current revision.
- Evaluation with zero required criteria, even if optional criteria all pass, fails before writes and again at deferred commit.
- Root-pointer mutation to an unsealed revision or a revision with zero required criteria fails at commit.
- Run each race in both commit/rollback order where applicable; assert final rows, root pointer/status, evaluation count and audit rows, not merely returned SQLSTATE.

**F. Trigger and function inventory (names are proposed identifiers, not frozen SQL names)**
- `delivery.guard_work_package_revision_insert()`: BEFORE INSERT root-first lock and scope check.
- `delivery.guard_work_package_revision_seal()`: BEFORE UPDATE/DELETE immutable-field comparison and one-way seal enforcement; validates the trusted function owner and acquires no locks.
- `delivery.guard_work_package_criterion_insert()`: BEFORE INSERT root→revision locks, unsealed check and exact scope check.
- `delivery.reject_work_package_criterion_mutation()`: BEFORE UPDATE/DELETE unconditional rejection.
- `delivery.validate_work_package_revision_criteria_final()`: deferred commit-time sealed + minimum-required check for affected revision.
- `delivery.validate_work_package_outcome_final()`: deferred evaluation/status/pointer recheck including non-empty required set.

**G. Trigger attachment map and PL/pgSQL control-flow contract (reviewable pseudocode; not migration SQL)**

The following attachment map removes ambiguity about which row events invoke which guard. Constraint triggers are row-level AFTER triggers and are DEFERRABLE INITIALLY DEFERRED; their functions inspect final transaction state and do not acquire new locks.

| Table | Timing/event | Function | Purpose |
|---|---|---|---|
| work_package_revision | BEFORE INSERT | guard_work_package_revision_insert | Lock exact root before the new revision row can be inserted; verify root tuple |
| work_package_revision | BEFORE UPDATE OR DELETE | guard_work_package_revision_seal | Permit only trusted one-way seal UPDATE; reject all other UPDATE/DELETE; take no locks |
| work_package_revision | AFTER INSERT OR UPDATE, deferred | validate_work_package_revision_criteria_final | Validate final sealed + minimum-required state; UPDATE event validates seal transition |
| work_package_outcome_criterion | BEFORE INSERT | guard_work_package_criterion_insert | Lock root then exact revision; require unsealed revision and matching tuple |
| work_package_outcome_criterion | BEFORE UPDATE OR DELETE | reject_work_package_criterion_mutation | Reject all criterion mutation |
| work_package_outcome_criterion | AFTER INSERT, deferred | validate_work_package_revision_criteria_final | Validate final sealed + minimum-required state |
| work_package_outcome_evaluation | AFTER INSERT, deferred | validate_work_package_outcome_final | Validate evaluation header, criterion coverage, required pass and current revision |
| work_package_outcome_evaluation_criterion | AFTER INSERT, deferred | validate_work_package_outcome_final | Validate exact criterion result set and aggregation |
| work_package_outcome_evaluation_evidence | AFTER INSERT, deferred | validate_work_package_outcome_final | Validate evidence mapping scope and receipt snapshot |
| work_package | AFTER INSERT OR UPDATE, deferred | validate_work_package_outcome_final | Validate status/current evaluation pointer/current revision relationship |

The evaluation validator is shared by the three evaluation child/header tables and root. It MUST branch on TG_TABLE_NAME/TG_OP to resolve the affected WorkPackage/evaluation identity; it must not assume every trigger row exposes the same column names. For an evaluation child event, resolve the parent evaluation by the exact tenant/project/work_package/evaluation tuple. For a root event, validate the root's current pointer and status. Repeated invocations at commit are acceptable; correctness is preferred over fragile event coalescing.

**Pre-write lock function pseudocode**

~~~sql
-- Pseudocode only: table/column tuple names follow §§3.1–3.3.
PERFORM 1
  FROM delivery.work_package wp
 WHERE wp.tenant_id = NEW.tenant_id
   AND wp.project_id = NEW.project_id
   AND wp.id = NEW.work_package_id
 FOR UPDATE;
IF NOT FOUND THEN
  RAISE EXCEPTION USING ERRCODE = '23503',
    MESSAGE = 'work package root does not exist in the supplied scope';
END IF;

-- Criterion INSERT only, after the root lock above:
PERFORM 1
  FROM delivery.work_package_revision r
 WHERE r.tenant_id = NEW.tenant_id
   AND r.project_id = NEW.project_id
   AND r.work_package_id = NEW.work_package_id
   AND r.id = NEW.work_package_revision_id
 FOR UPDATE;
IF NOT FOUND THEN
  RAISE EXCEPTION USING ERRCODE = '23503',
    MESSAGE = 'work package revision does not exist in the supplied scope';
END IF;
-- Then read criteria_sealed_at; reject when it IS NOT NULL.
~~~

The revision INSERT trigger performs only the root-lock portion because the Revision row does not exist yet. The criterion INSERT trigger performs both root and revision locks. Neither function may lock the Revision before the root.

**Seal function control flow**

~~~sql
-- Pseudocode only. Function owner/role names are deployment placeholders.
-- SECURITY DEFINER, fixed safe search_path, schema-qualified relations,
-- EXECUTE revoked from PUBLIC; grant only to the WorkPackage command role.
SELECT 1 FROM delivery.work_package
 WHERE tenant_id = p_tenant_id
   AND project_id = p_project_id
   AND id = p_work_package_id
 FOR UPDATE;

SELECT criteria_sealed_at
  FROM delivery.work_package_revision
 WHERE tenant_id = p_tenant_id
   AND project_id = p_project_id
   AND work_package_id = p_work_package_id
   AND id = p_revision_id
 FOR UPDATE;

-- Reject missing/already-sealed revision.
-- UPDATE only criteria_sealed_at = transaction_timestamp().
-- The BEFORE UPDATE trigger verifies current_user is the dedicated
-- non-login sealer function owner and every other column is unchanged.
~~~

The trigger's current_user check is valid only when the seal function is SECURITY DEFINER and owned by the dedicated non-login sealer role; the application login must not be a member of that role and must have no direct column UPDATE privilege. The trigger runs under the effective definer identity during the function's UPDATE. If deployment chooses a different privilege arrangement, it must supply an equally strong non-forgeable proof of invocation; a caller-settable custom GUC is not an authorization proof. Do not grant table ownership to the application role.

**Trigger execution privilege requirement:** every BEFORE trigger function that performs `SELECT ... FOR UPDATE` on WorkPackage root/Revision must itself be `SECURITY DEFINER` (or use an equivalently reviewed privilege arrangement), because ordinary application and trigger-probe roles intentionally lack table UPDATE privilege. Its owner is a dedicated non-login least-privilege role with only the SELECT/UPDATE privileges needed to lock the exact root/revision rows; it is not a table owner and cannot perform unrelated writes. Use a fixed safe `search_path`, schema-qualify every relation/function, revoke EXECUTE on callable helper functions from PUBLIC, and do not grant role membership to application/probe roles. The seal function and seal guard must use a compatible dedicated owner identity so the guard can distinguish the trusted seal operation without a caller-settable GUC. Deferred read-only validators may use a separate SELECT-only non-login owner. Exact role split and grants are an M0 artifact; no runtime role names are frozen here.

**Deferred validator control flow**

~~~sql
-- Pseudocode only; no FOR UPDATE at deferred/commit time.
-- Resolve (tenant_id, project_id, work_package_id, revision_id) from NEW.
SELECT criteria_sealed_at INTO v_sealed_at
  FROM delivery.work_package_revision
 WHERE exact_scope_and_revision_identity;

IF NOT FOUND OR v_sealed_at IS NULL THEN
  RAISE EXCEPTION USING ERRCODE = '23514',
    MESSAGE = 'work package revision criteria are not sealed';
END IF;

SELECT count(*) INTO v_required_count
  FROM delivery.work_package_outcome_criterion
 WHERE exact_scope_and_revision_identity
   AND required IS TRUE;

IF v_required_count < 1 THEN
  RAISE EXCEPTION USING ERRCODE = '23514',
    MESSAGE = 'work package revision requires at least one required outcome criterion';
END IF;
~~~

The validator must be NULL-safe and fail closed on missing parents. It does not silently skip a row because an endpoint was deleted; FK RESTRICT and explicit existence checks must make that a transaction failure. Use SQLSTATE 23514 for violated domain CHECK-like invariants and 23503 for missing scoped parents; exact message text is diagnostic, not an API contract.

**Trigger queue and commit behavior**
- The deferred Revision INSERT event and the later seal UPDATE event may both invoke the same validator. Both observe the final sealed row and full final criterion set; duplicate validation is harmless.
- Each Criterion INSERT queues its own deferred event. Each invocation checks the same final set. This is intentionally simple and avoids maintaining a mutable counter that could drift.
- A zero-row criterion set cannot queue a Criterion event, but Revision INSERT always queues the deferred Revision event, so the empty-set case is still rejected.
- If the creating transaction rolls back, no deferred check commits and no revision/criterion rows remain.
- The deferred function performs ordinary reads under the committing transaction; all relevant writes have already been serialized by root-first BEFORE triggers and the seal function. It must not attempt to acquire root/revision locks late in the transaction.
- Constraint triggers do not replace the ordinary composite FKs, immutable-row triggers, command-function privilege boundary or Git/Markdown validation.

**H. MVCC snapshot requirement for trigger functions**

The lock protocol depends on a fresh post-wait read. Every BEFORE-trigger function that locks the WorkPackage root and then checks the Revision seal MUST be declared VOLATILE explicitly (never STABLE or IMMUTABLE). In PL/pgSQL, perform the root SELECT ... FOR UPDATE and the subsequent Revision/seal SELECT as separate SPI SQL commands. Do not combine the lock and seal check into one SQL statement/CTE: a single statement snapshot cannot be assumed to include a concurrent transaction that committed while the row-lock operation was waiting.

At READ COMMITTED, SELECT FOR UPDATE waits for a concurrent updater/locker and returns the updated row version if the row still matches; a subsequent command gets a new command snapshot. VOLATILE functions obtain a fresh snapshot for each query they execute through SPI, whereas STABLE/IMMUTABLE functions use the calling query snapshot. Therefore:
- Revision/criterion command transactions must use READ COMMITTED.
- Root-lock trigger functions are explicitly VOLATILE.
- The root lock and post-lock seal read are separate SQL commands.
- The seal function itself is VOLATILE and performs root lock, Revision lock, and UPDATE as separate commands.
- A transaction running REPEATABLE READ/SERIALIZABLE is rejected by the command boundary unless a separately reviewed retry/snapshot protocol is designed; do not silently run this protocol under a pre-existing transaction snapshot.
- Evaluation's post-lock criterion/invalidation reads also occur in separate commands after acquiring root/evidence locks, consistent with §3.19.

This is a PostgreSQL MVCC requirement, not an optimization. References: [PostgreSQL 17 transaction isolation](https://www.postgresql.org/docs/17/transaction-iso.html), [PostgreSQL 17 SPI visibility rules](https://www.postgresql.org/docs/17/spi-visibility.html), [PostgreSQL 17 explicit row locking](https://www.postgresql.org/docs/17/explicit-locking.html). Reconfirm the supported PostgreSQL major version at exact-head M0; the cited semantics must be checked against that deployed/tested major.

**I. Two-session integration-test protocol**

These tests must run against a disposable PostgreSQL database initialized from the candidate migrations, with a fixture created through the approved test setup. Use two independent pool connections (A and B), each at READ COMMITTED. A test barrier controls ordering; use a bounded timeout to prove B blocks, not merely that it eventually errors.

| Case | Session A | Session B | Required assertion |
|---|---|---|---|
| Post-seal criterion insert | Begin; create unsealed Revision R; insert one required Criterion; call seal function; update root current pointer; hold transaction | Begin; attempt Criterion INSERT for R; verify it blocks on root lock | After A commits, B resumes and fails because R is sealed; no B criterion row exists |
| Empty required set | Begin; create R; insert zero required criteria (optional rows may exist); seal; commit | Concurrently attempt to insert a required criterion for R while A is open | A commit fails deferred validation; B cannot rescue A; after A rollback B fails because R does not exist |
| Criterion insertion wins | Begin; create R; insert required Criterion; hold root lock before seal | Begin; attempt seal/evaluation through command path | B blocks; after A seals/commits, B observes sealed R and cannot append; evaluation can read only the sealed committed set |
| Evaluation vs successor revision | Begin; acquire root and current Revision locks for evaluation; hold before criterion read | Begin; create successor Revision for same WorkPackage | Successor waits; evaluation snapshots old sealed revision; after evaluation commits, successor proceeds under expected-revision CAS |
| Competing successors | Begin; create successor R2 and hold root | Begin; attempt another successor using same expected root revision | B blocks; after A commits, B's CAS fails; only one successor becomes current |
| Rollback release | A obtains root lock then rolls back before sealing | B waits to insert criterion or create successor | B proceeds after rollback; no partial R or criterion rows from A remain |

For the post-seal case, the test harness should execute the actual BEFORE trigger path with two connections. The expected sequence is: A's revision/criterion triggers acquire root; B's criterion trigger waits on the same root; A seals and commits; B's root SELECT FOR UPDATE returns after the wait; the VOLATILE trigger's next SPI command reads the now-committed sealed Revision and raises the expected integrity error. Assert the observed wait using pg_stat_activity/pg_locks or a test-side barrier plus timeout; do not use arbitrary sleeps as the sole proof.

For each case assert persisted rows, current_revision_id, WorkPackage revision counter, evaluation count, status/current evaluation pointer, and audit rows. Also assert the expected SQLSTATE category (23514 for final-state invariant, 23503 for missing scoped parent, 42501 for privilege denial, 40001 only if an intentionally serializable variant is separately tested). A test that only asserts an exception without verifying the final database state is insufficient.

The test suite must distinguish the production application role from a deliberately constrained trigger-probe role; neither may be table owner or superuser.

As the ordinary application role, prove:
- direct Revision INSERT/UPDATE/DELETE and Criterion INSERT/UPDATE/DELETE are denied by privileges (42501); approved command functions remain callable only through granted EXECUTE;
- the app role cannot SET ROLE to the sealer/function owner or invoke an ungranted maintenance function;
- SECURITY DEFINER functions use a fixed safe search_path and cannot resolve attacker-controlled objects.

As a temporary non-owner trigger-probe role in the disposable test database, grant only the minimum INSERT privilege needed to exercise defensive BEFORE/constraint triggers (no UPDATE/DELETE, ownership, role membership or trigger-disable rights). Trigger functions must execute with their reviewed definer privileges, not probe-role privileges. Prove:
- Criterion INSERT against a sealed Revision blocks on the root lock when appropriate, then fails the trigger check after the competing transaction commits;
- Revision INSERT cannot commit unsealed or without a required criterion;
- malformed cross-scope INSERTs fail composite FKs/trigger validation.

The trigger-probe role is test-only and is not a production grant recommendation. This split proves both layers independently: ordinary app roles cannot bypass command functions, while database-side defensive triggers still reject a constrained SQL writer that has narrowly scoped INSERT rights.

No test is run or database touched by this documentation change. These are required candidate-DDL integration tests.

This control-flow contract is deliberately more specific than a generic checklist but still is not executable SQL: exact identifiers, trigger DDL, role names, function ownership, SQLx migration layout and PostgreSQL-version compatibility must be generated/reviewed against the eventual merged Team-collaboration schema and exact ai-pm source head.

These names are design placeholders. Exact PL/pgSQL bodies, event syntax, trigger names, SQLSTATEs, SECURITY DEFINER ownership, grants and SQLx migration packaging require exact-head DDL work and independent PostgreSQL review. This section is a trigger/function contract, not runnable SQL or implementation authorization.

### 6.7 Milestone acceptance guard

The following database-side trigger contract is required in addition to the SignAcceptance application command:

- BEFORE INSERT on `milestone_acceptance_criterion`: SECURITY DEFINER guard locks Milestone root → exact Acceptance Revision in separate VOLATILE SQL commands, verifies the revision belongs to that Milestone and remains draft, then allows the criterion insert.
- Draft criterion UPDATE/DELETE is available only through the privileged baseline-edit command. That command locks Milestone root → Acceptance Revision before issuing child-row DML. The row trigger validates draft state and trusted command owner but does not acquire parent locks after PostgreSQL has locked the criterion row.
- BEFORE UPDATE/DELETE on `milestone_acceptance_revision`: permit only reviewed lifecycle transitions (draft→approved, approved→superseded, and explicitly defined migration-only legacy transition); reject all baseline content/identity mutation and DELETE. The transition command locks Milestone root → Acceptance Revision before UPDATE; the trigger takes no locks.
- AFTER INSERT/UPDATE deferred guards validate current baseline pointer/status consistency. AFTER INSERT on Acceptance and Acceptance Evidence plus Milestone status/pointer UPDATE queue the final acceptance validator described below.
- The acceptance validator reads final transaction state without acquiring new locks. It validates exact Milestone/baseline/acceptance identity, active-human actor provenance (membership authorization remains service-side under the authorization-scope lock), and required-criterion evidence coverage. Every formal Acceptance Revision must contain at least one `required = true` criterion; every required criterion must have valid evidence attached to the exact Acceptance. It must not infer acceptance from WorkPackage Outcome or Task review.

The row-locking trigger functions use the reviewed SECURITY DEFINER least-privilege owner model in §6.6; they must not run SELECT FOR UPDATE under the ordinary application/probe role. Exact function/trigger SQL and role grants remain part of executable-DDL review.

The only writer of Milestone `status='accepted'` remains `PgCommandExecutor::sign_acceptance`, extended in place. Before locking the Milestone root, it acquires all actor and trusted-approval/authorization identity locks in the global order; then it locks Milestone root → exact Acceptance Revision → selected criterion/evidence rows. It must:
1. Require trusted `RedlineApproval` execution source and active human actor.
2. Return an existing acceptance for the same approval ID before stale revision validation.
3. Lock Milestone and validate expected revision.
4. Verify current acceptance baseline is `approved`, not `legacy_unconfigured`, draft or superseded.
5. Verify each required criterion in the exact baseline has selected valid evidence.
6. Insert immutable acceptance and criterion-scoped evidence.
7. Update Milestone status/revision and audit row.
8. Commit all effects atomically.

Approval decision replay must return the previously persisted acceptance receipt for successful prior execution. An approved approval request without an acceptance remains an execution failure, not success.

**Database final-state guard for Milestone baseline and acceptance**
- A deferred Milestone guard validates that a non-NULL current acceptance revision belongs to the same Tenant/Project/Milestone and has a lifecycle status compatible with being current (approved or explicitly legacy_unconfigured during the documented migration window); draft/superseded baselines cannot remain current.
- A deferred acceptance guard runs for Acceptance INSERT, Acceptance Evidence INSERT and Milestone status/baseline-pointer UPDATE. If Milestone status is accepted, require an immutable Acceptance record for that Milestone's exact current approved baseline; independently verify that the baseline contains at least one `required = true` criterion; and verify every required criterion has at least one evidence row attached to that exact Acceptance and criterion. Evidence for optional criteria may be recorded but cannot substitute for missing required-criterion evidence. The baseline-approval guard must also reject a zero-required baseline before it can become approved.
- If a baseline pointer changes away from the baseline of the latest acceptance, the same transaction must leave Milestone non-accepted; prior acceptance history remains immutable.
- Acceptance and evidence tables reject UPDATE/DELETE. Direct table DML is revoked; the deferred guards are defense in depth, not a substitute for the trusted SignAcceptance command.
- **Owner-confirmed by DEV-DECISION-003 §31:** every formal Milestone Acceptance Revision must contain at least one `required = true` criterion. Markdown/Git validation, baseline-approval guard and deferred acceptance guard enforce this independently; an empty required set is invalid and can never pass vacuously. This is a separate Milestone rule; WorkPackage §30 remains scoped to WorkPackage Revisions.

The Milestone root is locked before its exact current Acceptance Revision. Criterion INSERT and baseline approval/supersession must use the same Milestone-root → Acceptance-Revision lock order. Criterion INSERT is allowed only while the baseline is draft; approval seals the criterion set in the same transaction as the baseline status/pointer transition. The baseline transition command explicitly locks both rows before UPDATE; its BEFORE UPDATE guard validates the one-way lifecycle transition but acquires no reverse-order locks. Criterion UPDATE/DELETE and baseline content mutation are rejected. This prevents a concurrent criterion INSERT from racing baseline approval and appearing after the approved baseline was evaluated.

## 7. Migration ordering and deployment gates

| Stage | Schema / application action | Enforcement |
|---|---|---|
| M0 Preflight | Refresh exact source HEAD; inspect live catalog/data; audit triggers/RLS and migration runtime | No writes |
| M1A Key foundation | Add root/revision unique anchors and approval project-scope FK; validate existing rows | No new WorkPackage writes |
| M1B Domain tables | Create all 18 tables, baseline/current-evaluation pointer columns, typed document type compatibility | No Task/Owner hard enforcement yet |
| M1C Trigger primitives | Install immutable revision/evidence guards and deferred Owner/DAG/Task validation in disabled/compatibility mode | Feature flags off |
| M2 Services | Add transaction services, Git document adapter, read compatibility and SignAcceptance extension | New domain writes behind flags |
| M3 Producers | Upgrade all Task producers; TaskPlan hash includes Primary WorkPackage; REST/Planner/Discovery/Import integration | Observe-only invariant reports |
| M4 Backfill | Evidence-backed owner and Task mapping; legacy classification; DAG integrity report | No inferred assignments |
| M5 Enforcement | Enable deferred Owner exactly-one, Task exactly-one/zero, DAG guard and outcome/acceptance gates | New-write hard enforcement |
| M6 Stabilize | Observe, reconcile, verify backup/restore, remove transitional fallbacks only by separate review | No destructive cleanup |

### Migration operation notes

- Migration numbers are assigned only after exact-head M0 and must be sequentially reconciled with the active directory/ledger.
- SQLx 0.8.6 uses the embedded migration set; the PM API currently invokes migrations at startup. Production release must provide a controlled migration stage rather than relying on ordinary rolling restart.
- For `CREATE INDEX CONCURRENTLY`, SQLx `-- no-transaction` must be byte zero. Use one concurrent index statement per migration file; staging must rehearse failed-index cleanup/retry.
- Add FK constraints as `NOT VALID` only when the exact constraint supports it; validate after backfill and before enforcement.
- Do not put `CREATE INDEX CONCURRENTLY` inside a transaction.
- No destructive down migration after data writes. Recovery is forward repair / compensating records.
- Do not enable WorkPackage WorkObjectEntry registration until SQL CHECK and Rust registry both include `work_package`.

## 8. Adversarial acceptance test matrix

| Area | Required cases |
|---|---|
| Scope and FK | Cross-tenant/project WorkPackage, Requirement, Task, Milestone, Design, ADR and document revision references rejected |
| Revision pinning | Current pointer cannot reference another aggregate's revision; WorkPackage revision cannot pin another document's revision |
| Git authority | Missing doc type, wrong commit/hash, Git success + DB failure retry, stale base revision and reconciliation |
| Owner | Root without Owner fails at commit; two Owners fail; inactive/non-human Owner fails; deactivation race fails; multi-object replacement deadlock tests; overlapping historical intervals fail; duplicate overlapping Contributor/Reviewer intervals fail |
| Requirement realization | Revision from another Requirement fails; re-baseline closes old row and pins new approved revision; no silent auto-repin; endpoint UPDATE/DELETE rejected; overlapping valid-time intervals rejected |
| DAG | Self-edge, two-node/long cycle, concurrent opposite edges, valid multi-parent, endpoint UPDATE rejected, close/reopen and retries, overlapping historical intervals rejected |
| Milestone contribution | Cross-project edge fails; multiple contributors valid; contribution never mutates acceptance; endpoint UPDATE rejected; overlapping valid-time intervals rejected |
| Task classification | Delivery without assignment fails; administrative with assignment fails; admin without reason fails; legacy new insert fails |
| Task producer | REST, Planner single, cold-start batch, TaskPlan; Discovery and Repository Import integration; assignment is atomic and idempotent |
| Task compensation | Assignment + Task removed only through dedicated transaction; ordinary delete restricted |
| Outcome evidence | Missing criterion evidence, evidence from another revision, draft/speculative source, hash mismatch and retraction all block outcome |
| Acceptance | Legacy baseline cannot accept; stale revision fails; missing criterion evidence fails; wrong approval project fails; AI/service actor fails |
| Acceptance replay | Same approval returns same acceptance before stale revision check; approved-but-no-acceptance remains failed; new approval after reopen yields new acceptance number |
| Acceptance baseline concurrency | Criterion INSERT/edit/delete racing baseline approval; post-approval criterion mutation rejected; direct DML denied; competing baseline revisions serialize on Milestone root |
| WorkObjectEntry | SQL CHECK and Rust registry parity; no WorkPackage registry write before both deployed |
| Migration ops | Concurrent-index failure/retry, FK validation lock rehearsal, startup migration isolation, backup/restore and forward-repair drill |

## 9. Open implementation-time decisions (not Owner questions unless semantics change)

1. Exact source-domain evidence adapter contract for each evidence_domain/evidence_type.
2. **Resolved by DEV-PLAN-006 V0.2:** evidence invalidation uses a dedicated append-only `work_package_evidence_invalidation` table; do not collapse it into mutable evidence-row status or a generic event log.
3. Keep WorkPackage Outcome, Task delivery-review verdicts and Milestone acceptance as separate aggregates/tables. Inspect all existing tables before final DDL to ensure no existing Task verdict or generic approval table is reused with conflicting semantics.
4. Function/trigger responsibilities and lock order are specified in §3.19; exact runtime role names, grants and ownership must be verified during M0 preflight.
5. Whether all root/document identity writes can share the existing Git document coordination service without creating a second document store.
6. Exact advisory lock key derivation and concurrency benchmark.
7. Actual target DB catalog, data duplicates, table sizes, lock budget and RLS behavior.
8. SQLx embedded migration release strategy and staging rehearsal evidence.
9. Reopen/reaccept lifecycle mechanics for Milestones, including whether accepted status can transition back and under what human authority.
10. Exact WorkPackage doc_key generation format and doc_type consumer rollout.
11. **Resolved by DEV-DECISION-003 §30 (2026-12-09):** every immutable WorkPackage Revision must contain at least one `required = true` Outcome Criterion. A revision with zero required criteria is invalid and cannot be evaluated or transition to `outcome_achieved`; empty required sets must never pass vacuously. Enforce at both Git/Markdown revision validation and the database final-state/evaluation guard, including concurrent/direct-SQL paths. Optional criteria remain supported.
12. **Resolved by DEV-DECISION-003 §31 (2026-12-09):** every formal Milestone Acceptance Revision must contain at least one `required = true` criterion. A zero-required baseline cannot be approved or formally accepted, and empty required sets must never pass vacuously. Enforce at Git/Markdown validation, baseline approval and deferred acceptance guards, including concurrent/direct-SQL paths. Optional criteria remain supported. This is separate from §30 and does not extend its WorkPackage-only scope. Exact trigger/function SQL and adversarial tests remain executable-DDL gates.

If any item changes a confirmed domain semantic, stop and request Owner decision. Items 11 and 12 are resolved by DEV-DECISION-003 §§30–31; the physical enforcement contracts and adversarial tests must still be completed before executable DDL freeze. Other items may be resolved during implementation-task technical review.

## 10. Authority and readiness

- DEV-PLAN-002 V1.1 remains the original 14-table baseline; DEV-PLAN-006 V0.2 is the approved additive 14→18 extension.
- DEV-PLAN-003 V0.2 is retained as historical 14-table technical proposal; DEV-PLAN-003 V0.3 is the current 18-table technical integration package and remains proposed, not executable DDL.
- This DEV-PLAN-004 V0.4 is a proposed full 18-table physical blueprint only.
- No migration number is reserved.
- No implementation Task is created or activated.
- No AI-PM source code, SQL or database was changed.
- No live DB catalog, data, tests or staging environment was inspected.

**Disposition: PROPOSED 18-TABLE TABLE DDL BLUEPRINT — NOT APPROVED — NOT EXECUTABLE DDL FREEZE.**


## 11. Current implementation alignment (DEV-REVIEW-005)

The table blueprint must be implemented as an extension of existing AI-PM capabilities, not a parallel system:

- Reuse Requirement's existing `requirement_acceptance_criterion`; WorkPackage realizes a pinned Requirement revision and does not duplicate Requirement acceptance criteria.
- Keep Task acceptance criteria/verdicts scoped to Task delivery review. Keep Milestone acceptance as its own aggregate and extend the protected `SignAcceptance` path.
- Keep `delivery.task_requirement` as Task execution-basis traceability. It is not the WorkPackage `realizes` relation.
- Keep `delivery.task_dependency` as Task execution ordering. WorkPackage decomposition is a separate DAG with its own serialization protocol.
- Task creation compatibility must cover the four actual SQL writers: REST/Discovery shared writer, Planner single command writer, cold-start batch writer, and TaskPlan materialization. Repository Import converges on the batch writer.
- Add `work_package` to both `ai.project_document.doc_type` and `knowledge::DOC_TYPES`; the existing Knowledge create path publishes immediately and must be extended to support draft/candidate lifecycle.
- Extend both SQL `core.work_item` target CHECK and Rust `TARGET_TYPES` / title / status mapping. WorkObjectEntry remains a projection, not the WorkPackage aggregate.
- REST, MCP, frontend and Outbox contracts are separate application rollout work. MCP must call shared Application Services; no independent MCP writer is allowed.
- The current Milestone UI read model is minimal. WorkPackage and evidence-based Milestone acceptance UI are not implemented.

See [DEV-REVIEW-005](../reviews/DEV-REVIEW-005-workpackage-current-implementation-gap-analysis-2026-12-08.md) for the complete evidence-backed matrix.


## 12. Application Service dependency

The table blueprint must not be implemented as direct table-oriented CRUD. Its write paths depend on the proposed [DEV-PLAN-005 V0.5 — WorkPackage Application Service Contract](DEV-PLAN-005-workpackage-application-service-contract-v0.5.md), which defines Git/DB saga boundaries, broad low-friction project-member authorization, Agent sponsor-context delegation, Owner principal-first locking, Requirement re-baseline, the WorkPackage DAG lock, Task producer integration, evidence validation and the protected Milestone `SignAcceptance` extension.

DEV-PLAN-005 V0.5 is Owner-approved under DEV-DECISION-003 §28; implementation remains separately gated. Following DEV-REVIEW-006, it adds exact-project membership enforcement for Milestone decisions, recoverable approval-ID execution, explicit Agent sponsor authorization/audit attribution, typed baseline commands and typed evidence-adapter results. It preserves the Owner-confirmed broad project-member collaboration and Milestone one-human approval rules. Exact audit storage, transaction implementation, evidence physical modeling, constraints and operational gates remain open. The approved service contract is a design dependency, not implementation authorization. Executable DDL must be checked against the final approved service transaction contract after the open gates in DEV-PLAN-005 §11 are resolved.


## 13. DEV-PLAN-006 V0.2 approved Evidence / Outcome overlay — normative

This section incorporates the Owner-approved logical and physical-model direction from DEV-PLAN-006 V0.2 and supersedes conflicting earlier V0.2/V0.3-era statements in §§1–12. The 14 original table definitions remain in force except where this section explicitly extends or replaces them.

### 13.1 Approved 18-table inventory

The WorkPackage model now contains the original 14 logical tables plus these four approved additions:

15. `delivery.work_package_evidence_invalidation`
16. `delivery.work_package_outcome_evaluation`
17. `delivery.work_package_outcome_evaluation_criterion`
18. `delivery.work_package_outcome_evaluation_evidence`

The four additions are not generic workflow tables. They respectively preserve append-only evidence invalidation events, immutable evaluation headers, per-criterion results and exact criterion/evidence mappings. DEV-PLAN-006 V0.2 is the semantic authority for their complete field and lifecycle contract. This V0.4 translates that contract into physical keys, FKs, indexes, triggers and migration ordering.

### 13.2 Extension of `delivery.work_package_evidence` — consolidated in §3.4

The complete column/type/key/FK/index/immutability definition is now consolidated in §3.4. This normative overlay confirms that external source identity uses opaque typed `source_object_key` and `source_revision_key` text fields; there is no UUID-only polymorphic target and no generic cross-domain FK.

Source keys are canonical adapter-owned opaque identifiers. Repository commit SHA, Artifact version key, Knowledge revision key and human-confirmation operation identity need not share a UUID format. A URL/locator alone, caller-asserted source reference or LLM summary is not qualifying evidence.

### 13.3 Extension of `delivery.milestone_acceptance_evidence` — consolidated in §3.14

The complete Milestone evidence source identity and physical key contract is consolidated in §3.14. It remains a separate immutable acceptance snapshot, uses typed opaque source object/revision keys, and does not reuse WorkPackage evaluation rows or Task delivery-review verdict tables.

### 13.4 Outcome evaluation and lifecycle constraints

The transition guard in §6.5 is superseded and fully specified by this contract:
- A WorkPackage may enter `outcome_achieved` only when an immutable `work_package_outcome_evaluation` for the current exact WorkPackage Revision has overall result `passed`.
- Every required criterion in that revision has exactly one result row in the evaluation and has verdict `passed`.
- Every supporting evidence mapping references an exact evidence row for the same tenant/project/WorkPackage/Revision/criterion.
- No evidence row with a committed invalidation event may be used in a new evaluation.
- The WorkPackage current-evaluation pointer must reference that passed evaluation and the current revision. Status, pointer, `outcome_achieved_at`, root revision/CAS and audit change atomically.
- An explicit Reopen clears the current pointer and changes lifecycle state with a mandatory reason/audit, but never deletes or mutates prior evaluation/evidence history. Re-achievement creates a new evaluation.
- Invalidation is append-only and does not retroactively mutate a historical evaluation or acceptance snapshot.

### 13.5 Two-phase evaluation transaction protocol

No remote or cross-service adapter call is permitted while a PostgreSQL transaction or WorkPackage/evidence row lock is held.

**Preflight outside the transaction:**
1. Authorize the human/Agent sponsor for the Project and source-domain reads.
2. Resolve exact WorkPackage Revision, criterion manifest and candidate evidence references.
3. Obtain trusted adapter validation receipts binding domain/type, opaque object/revision keys, content hash where applicable, authority state/reference, adapter version, validation time and maximum-age/expiry policy.
4. Requester-specific access denial aborts without persisting an evaluation or revealing source existence/content. Temporary adapter outage yields an indeterminate result, not a false missing-evidence verdict.
5. Expired receipts require a fresh preflight; no remote refresh occurs under database locks.

**Local PostgreSQL transaction:**
1. Check idempotency replay before stale-revision validation.
2. Lock WorkPackage root and validate expected current revision/criterion manifest.
3. Lock candidate evidence rows in stable ascending UUID order.
4. Reconcile receipts with persisted opaque keys/hash and freshness policy.
5. Query invalidation rows after acquiring evidence locks.
6. Persist evaluation header, one criterion result per criterion, exact evidence mappings and canonical hashes.
7. Only an overall passed evaluation can set `outcome_achieved` and the current evaluation pointer.
8. Persist status/pointer/revision/audit atomically; rollback all effects on failure.

Evaluation and invalidation share the lock order WorkPackage root → evidence rows in ascending UUID order. Invalidation writers lock the WorkPackage root, then the target evidence row, before appending an invalidation. Under READ COMMITTED, the post-lock invalidation query observes an invalidation committed while the evaluator waited. If evaluation commits first, a later invalidation is a later event and cannot rewrite that evaluation. All writers must follow this lock order; bypass writers are prohibited.

### 13.6 Physical constraints and index obligations

The following are required before DDL freeze; exact names and SQL must be produced after exact-head/catalog preflight:
- Composite scope anchors for all four new tables, including tenant/project/WorkPackage/revision identity.
- Composite FK from invalidation to the exact evidence row, proving same scope and criterion.
- Composite FK from evaluation to exact WorkPackage Revision; unique evaluation number per WorkPackage and unique operation ID per project.
- Composite FK from criterion result to its evaluation and exact criterion in the same revision; unique criterion result per evaluation.
- Composite FK from evaluation-evidence mapping to criterion result and exact evidence/criterion in the same revision; unique mapping per evaluation/criterion/evidence/disposition.
- Composite current-evaluation FK from WorkPackage to its own evaluation, plus deferred invariant proving current pointer references a passed evaluation for the current revision whenever status is `outcome_achieved`.
- Append-only UPDATE/DELETE rejection for evidence, invalidation, evaluation header, criterion result, evaluation-evidence mapping and Milestone acceptance evidence.
- Unique external source event identity per exact evidence/source event; unique operation IDs for evidence, invalidation and evaluation writes.
- Indexes for current evaluation lookup, criterion result lookup, evidence history, invalidation lookup and idempotency lookup. Avoid speculative over-indexing; provide EXPLAIN-backed query paths during implementation review.
- No cascading deletion of evidence or evaluation history.

### 13.7 Verification operator projection

The structured verification projection on `work_package_outcome_criterion` must be pinned to the Git-authoritative WorkPackage Revision and its canonical criterion definition hash. The proposed fields are `verification_kind`, validated `verification_config` JSONB, `verification_contract_version` and `criterion_definition_hash`.

The initial operator family is deliberately small: `human_confirmation`, `automated_check`, `artifact_integrity`, `review_verdict`, `numeric_threshold` and `source_authority`. Unknown operator kinds or unsupported contract versions fail closed. JSONB is a validated machine-readable projection, not a competing source of criterion prose. Any semantic criterion/operator change requires a new WorkPackage Revision.

### 13.8 Migration sequence changes

The original M0 preflight remains mandatory. M1B now creates all 18 tables, including the four additions and the extended evidence source identity envelope. Add the current evaluation pointer and deferred status/revision/evaluation consistency guard before enabling outcome writes. M1C must install immutability and invalidation/evaluation lock-order primitives in compatibility mode. M2 must implement source adapters and preflight receipts outside DB transactions, plus the local atomic evaluation service. M5 enforcement must require a passed current-revision evaluation before `outcome_achieved`.

Migration numbers remain unallocated until exact-head M0. No live catalog or migration ledger was inspected for this document.

### 13.9 Required additional tests

Add to §7:
- Opaque Git SHA / Artifact version / Knowledge revision / human operation keys accepted without UUID coercion.
- URL-only, caller-asserted, cross-tenant/project and inaccessible source references rejected.
- Source adapter calls are provably outside DB transactions and locks.
- Receipt expiry, adapter temporary outage and requester-specific access denial produce distinct outcomes.
- Evaluation/invalidation concurrent races in both commit orders; lock-order deadlock tests.
- Same operation ID/same payload replay; same ID/different payload rejection for evidence, invalidation and evaluation.
- Evidence invalidation never mutates an old evaluation or Milestone acceptance snapshot.
- Required criterion without a passed result blocks outcome; indeterminate never produces achievement.
- Current evaluation pointer cannot reference another WorkPackage, revision or non-passed evaluation.
- Reopen clears current pointer but retains history; re-achievement creates a new immutable evaluation.
- Milestone acceptance external source identity uses opaque typed keys and remains independent from WorkPackage evaluation rows.

### 13.10 Readiness and authority

- DEV-PLAN-002 V1.1 is the original approved 14-table baseline.
- DEV-PLAN-006 V0.2 is the Owner-approved additive logical/physical-model direction expanding the inventory to 18 tables under DEV-DECISION-003 §29.
- DEV-PLAN-005 V0.5 is the Owner-approved application-service design baseline under DEV-DECISION-003 §28.
- DEV-PLAN-004 V0.4 consolidates the 18-table physical blueprint but remains proposed and not executable DDL.
- DEV-PLAN-003 V0.3 is the current consolidated 18-table technical integration package; it must remain consistent with this V0.4 and pass independent PostgreSQL review before executable DDL freeze.
- No migration number is reserved. No implementation Task is created or activated. No source code, SQL or database was changed or executed.
- Independent PostgreSQL DDL/constraint review, exact-head source compatibility review, live catalog preflight and implementation authorization remain separate gates.

**Disposition: PROPOSED 18-TABLE PHYSICAL BLUEPRINT — NOT APPROVED AS EXECUTABLE DDL — NOT IMPLEMENTATION AUTHORIZATION.**

## 14. Historical supersession note

DEV-PLAN-004 V0.3 superseded V0.2 as the consolidated 18-table design index. This V0.4 supersedes V0.3 as the current detailed physical blueprint.


## 15. Exact-head evidence and known limits

- AI-PM default-branch commit rechecked for this V0.4: `1e85c77d75cf145838f1068f3c1850fe07261f3d`.
- `migrations/0001_baseline.sql` blob: `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- `migrations/0010_design_domain.sql` blob: `6345eb367ef317da333754f1dba8fd5c268383a9`.
- `migrations/0051_pa05_work_item.sql` blob: `448622a7f0c20d7db038f84a3916e746edd33c20`.
- `migrations/0052_issue_risk_blocker.sql` blob: `d24fc6b9f070cbe2851387286ec0129943f298ce`.
- Source migration directory at this commit contains baseline `0001` plus `0002`–`0062` (62 files). This is repository content, not proof of a live database's applied migration ledger.
- `core.work_item` is a registry/projection and currently has a CHECK target set of task/requirement/adr; WorkPackage requires a coordinated seventh target value in SQL and Rust. It does not own WorkPackage lifecycle.
- KB, PC and ProjC are separate authority domains. Evidence adapters must use each source domain's own visibility and authority contract. Team-wide human visibility does not expand Agent scope. A PC/ProjC relationship or KB index alone does not make evidence authoritative.
- Exact runtime database role names, live catalog, applied migration checksums, RLS policies, grants, deployed triggers, duplicate data and SQLx migration rehearsal were not available from repository source inspection. These remain M0 gates.
- No migration number is reserved. No SQL was executed, no source file changed, no implementation Task was created or activated.

### 15.8 Team-wide Collaboration integration dependency

WorkPackage rows remain Project-owned and carry `tenant_id, project_id`; this design does not add a second Team ownership column to the 18 WorkPackage tables. Human read/collaboration authorization resolves the Project's single owning Team through the canonical Project→Team relation and requires active human membership in that Team. Project Member and Product Member rows are responsibility/assignment metadata, not ordinary WorkPackage read gates. Agent/Runner/service identities do not inherit human Team-wide visibility and remain restricted to explicit Project assignment/binding and tool capability. Tenant isolation remains strict.

The separate `TEAM-COLLAB-GREENFIELD-001` implementation is changing the Project/Team schema, composite FK anchors, authorization services and migration baseline. Therefore, the exact Project FK target tuple, migration ordering, database role grants and service authorization integration in this blueprint are provisional until that implementation is merged and its exact-head schema/API contracts are revalidated. Do not add `team_id` redundantly to WorkPackage rows or derive Project ownership from Product–Project links. This dependency does not change WorkPackage business semantics or §30.

## 16. V0.4 disposition

**PROPOSED FULL 18-TABLE PHYSICAL BLUEPRINT — NOT APPROVED AS EXECUTABLE DDL — NOT IMPLEMENTATION AUTHORIZATION.**

V0.4 consolidates all 18 table contracts, exact opaque evidence identity, four additional table definitions, current-evaluation pointer semantics, canonical hashing, source receipt persistence, lock order and database privilege/write-path obligations. It supersedes V0.3 as the current detailed proposal. It is not runnable migration SQL: exact constraint/trigger SQL, live catalog compatibility, role grants, migration operation budgets and SQLx failure/retry rehearsal remain to be reviewed.

## 17. Supersession

This V0.4 supersedes [DEV-PLAN-004 V0.3](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.3.md) as the current detailed 18-table physical blueprint. V0.3 remains historical context. The matching technical integration package is [DEV-PLAN-003 V0.3](DEV-PLAN-003-workpackage-18-table-technical-implementation-package-v0.3.md); it is a separate, non-executable companion document.
## Owner domain-alignment addendum — Requirement Revision and Baseline terminology (2026-12-14)

This blueprint must be interpreted under [DEV-DECISION-003 §32](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md#32-owner-decision--requirement-as-the-persistent-need-no-standalone-baseline-or-intent-aggregate-2026-12-14).

1. Do not add a generic Baseline aggregate/table. The exact confirmed delivery.requirement_revision is the versioned business requirement referenced by a WorkPackage realization.
2. The Requirement relation's requirement_revision_id remains an immutable endpoint. A later Requirement Revision requires an explicit close-and-new-link/re-baseline operation after impact analysis; no automatic repinning or historical rewrite is permitted.
3. Requirement may exist without WorkPackage/Task scheduling. WorkPackage and Task records are created only through delivery planning. Milestones remain optional.
4. milestone_acceptance_revision and its criteria continue to represent a Milestone-owned, immutable acceptance definition. The use of *baseline* in this specific context is retained as versioned acceptance terminology, not as a generic domain model. The same distinction applies to WorkPackage Revision and its outcome criteria.
5. Existing Milestone aggregate/lifecycle is not being redesigned by this clarification. Existing human approval/acceptance invariants and the physical design gates remain unchanged.

This addendum clarifies semantic interpretation only. It does not freeze executable DDL, reserve migration numbers, or authorize schema/source implementation or database operations.
