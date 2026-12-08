# DEV-PLAN-003 — WorkPackage Executable DDL Package (Design Candidate 0.2)

- Status: **HISTORICAL PROPOSED TECHNICAL PACKAGE — SUPERSEDED BY V0.3 — NOT EXECUTABLE DDL**
- Version: 0.2
- Date: 2026-12-08
- Parent baseline: [DEV-PLAN-002 V1.1](DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md) — Owner-approved domain/persistence design
- Domain decisions: [DEV-DECISION-003 §17 and §23](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md)
- Reviews: [DEV-REVIEW-001](../reviews/DEV-REVIEW-001-workpackage-persistence-spec-2026-12-08.md), [DEV-REVIEW-002](../reviews/DEV-REVIEW-002-workpackage-ddl-execution-review-2026-12-08.md), [DEV-REVIEW-003](../reviews/DEV-REVIEW-003-workpackage-ddl-follow-up-2026-12-08.md), [DEV-REVIEW-004](../reviews/DEV-REVIEW-004-workpackage-exact-head-compatibility-2026-12-08.md)
- Source evidence baseline (rechecked): [Idevance/ai-pm master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Repository workflow: `dev-ai-om/mainline-only`
- Scope: consolidate the executable-DDL design contracts, key graph, deferred invariants, transaction protocols, migration ordering and test gates.

> **Historical-use notice:** This document records the original 14-table technical proposal. Its table inventory and earlier Evidence/Outcome model are superseded by Owner-approved DEV-PLAN-006 V0.2 and current DEV-PLAN-004 V0.4 / DEV-PLAN-003 V0.3. Do not use the 14-table inventory as the current implementation input. Individual source findings may be reused only after revalidation against the exact current source and the current approved design chain.
- Authority: this is a technical proposal derived from the approved V1.1 logical model. It does not amend V1.1, authorize implementation, reserve a migration number, or authorize a production operation.

> **Important:** SQL fragments in this package are constraint patterns / pseudocode, not a runnable migration. Exact current catalog definitions, FK target keys, migration directory contents, SQLx runner behavior and staging operational budgets must be revalidated against the exact implementation HEAD before this package can be frozen.

## 1. Executive architecture

### 1.1 Business ownership and document authority

- `delivery.work_package` is a delivery aggregate; `design.design` / `design.design_revision` are the technical-design business domain; Requirement and ADR retain their own business identities and lifecycle.
- Markdown in Git is the authoritative body. PostgreSQL stores typed identity, lifecycle, revision references, responsibility, approval, audit and provenance.
- Reuse the existing AI-PM Git-backed document ledger and KnowledgeWriteCoordinator. Do not create a second generic document store.
- Each typed aggregate has one stable Git document identity. Each typed revision pins exactly one immutable Git document revision using `document_id + document_revision_id`.
- KB indexes and retrieves the content; PC means Product Cognition; ProjC means Project Cognition. They may link cognition/evidence to typed business revisions, but they do not own Design / Requirement / WorkPackage lifecycle or become competing body stores.
- External source documents (including documents in `dev-ai-om`) require explicit import provenance and target-project binding. Import does not silently transfer source authority.

### 1.2 WorkPackage V1.1 logical table inventory

The approved logical inventory remains exactly these 14 tables:

1. `delivery.work_package`
2. `delivery.work_package_revision`
3. `delivery.work_package_outcome_criterion`
4. `delivery.work_package_evidence`
5. `delivery.work_package_requirement`
6. `delivery.work_package_decomposition`
7. `delivery.work_package_milestone`
8. `delivery.work_package_task`
9. `delivery.requirement_responsibility`
10. `delivery.work_package_responsibility`
11. `delivery.milestone_acceptance_revision`
12. `delivery.milestone_acceptance_criterion`
13. `delivery.milestone_acceptance`
14. `delivery.milestone_acceptance_evidence`

Do not merge typed responsibility tables or typed business relationships into a generic polymorphic relation table. A future physical consolidation requires a separate proof that all scope, type, history and cardinality invariants remain database-enforced.

## 2. Common key and FK design

### 2.1 Scope key convention

Every new project-owned table carries `tenant_id` and `project_id`. Each aggregate root must expose exact referenced unique keys, even where its UUID primary key is globally unique:

```sql
-- On each project-owned aggregate root (illustrative):
PRIMARY KEY (id),
UNIQUE (tenant_id, id),
UNIQUE (tenant_id, project_id, id)
```

The project anchor is:

```sql
FOREIGN KEY (tenant_id, project_id)
  REFERENCES core.project (tenant_id, id)
  ON DELETE RESTRICT
```

Before using this exact anchor, the migration author MUST verify that the current `core.project` definition exposes `UNIQUE (tenant_id, id)`. If it does not, add the unique anchor only after proving there are no duplicate/null pairs. Do not substitute a project-only FK.

For every relationship between two project-owned objects, carry and constrain the full tuple `(tenant_id, project_id, source_id, target_id)`. A plain UUID FK is insufficient.

### 2.2 Revision ownership key convention

Each revision table exposes:

```sql
UNIQUE (tenant_id, project_id, aggregate_id, id)
UNIQUE (tenant_id, project_id, aggregate_id, revision_no)
FOREIGN KEY (tenant_id, project_id, aggregate_id)
  REFERENCES owning_aggregate (tenant_id, project_id, id)
  ON DELETE RESTRICT
```

An aggregate current-revision pointer must reference the same aggregate:

```sql
FOREIGN KEY (tenant_id, project_id, id, current_revision_id)
  REFERENCES aggregate_revision
    (tenant_id, project_id, aggregate_id, id)
  DEFERRABLE INITIALLY DEFERRED
```

The exact column order and target unique index must match PostgreSQL's FK requirements. Circular root↔revision references are installed after both tables exist; initial aggregate creation and first revision insertion occur in one transaction.

### 2.3 Cross-domain revision pins

A WorkPackage realization row pins an approved Requirement revision. A typed design revision pins its Git document revision. A Milestone acceptance pins its exact acceptance-baseline revision. These FKs must include the owning aggregate identity, not just a revision UUID.

Where an FK crosses into a global principal table, reference `core.principal(id)`; enforce human/active eligibility in a race-safe database/service protocol described below.

### 2.4 Delete policy

- Durable domain relations use `ON DELETE RESTRICT`.
- No broad cascade from Task, Milestone, Requirement, Design or WorkPackage.
- Aggregate lifecycle uses state transitions, not physical deletion.
- Cascades are permitted only for truly owned ephemeral rows if the owning lifecycle and evidence retention policy explicitly require it; none is assumed by this package.

## 3. Responsibility and exactly-one Owner invariants

### 3.1 Typed tables

`requirement_responsibility` and `work_package_responsibility` remain separate typed tables. Minimum fields:

- `id, tenant_id, project_id, aggregate_id, principal_id`
- `role` in `accountable_owner / contributor / domain_reviewer`
- `valid_from, valid_to, assigned_by, assignment_reason, created_at`

A current row is `valid_to IS NULL`. Preserve every historical row.

### 3.2 At-most-one and no-overlap

```sql
CREATE UNIQUE INDEX ..._one_current_owner
ON ... (tenant_id, project_id, aggregate_id)
WHERE role = 'accountable_owner'
  AND valid_to IS NULL;
```

For all responsibility types, prevent overlapping validity periods for the same aggregate/principal/type with a PostgreSQL exclusion constraint over a `tstzrange(valid_from, valid_to, '[)')` (GiST; use `btree_gist` where required), or an equivalent trigger protected by a parent-row lock. Exact extension availability must be checked in the target PostgreSQL environment. Do not rely on an unlocked application pre-check.

### 3.3 At-least-one at commit

A deferred constraint trigger must validate the final transaction state for both:
- INSERT/UPDATE of Requirement or WorkPackage aggregate root;
- INSERT/UPDATE/DELETE of the corresponding responsibility rows.

At COMMIT, exactly one current `accountable_owner` must exist. This intentionally rejects ownerless drafts. Aggregate creation and its initial active-human Owner assignment are one transaction.

The deferred check should re-read the parent by its complete scope key and count current Owner rows. It must be safe for parent deletion/lifecycle changes; hard delete remains RESTRICT/soft-state.

### 3.4 Race-safe human eligibility

A FK to `core.principal` proves existence only. Assignment must serialize against principal deactivation or kind changes:

1. Lock the principal row `FOR KEY SHARE` / `FOR UPDATE` according to the final lock-order analysis.
2. Verify `is_active = true` and `kind = 'human'`.
3. Lock the owning Requirement/WorkPackage root.
4. Close the previous Owner interval and insert the replacement in one transaction.
5. A principal deactivation/kind-change path must lock the same principal row and reject while any current Owner assignment exists, unless it atomically replaces all affected Owners first.

Define one global lock order (principal before aggregate, or aggregate before principal) and use it in every assignment and principal-administration writer to avoid deadlocks. The final choice must be proven against existing identity/admin transaction paths.

## 4. WorkPackage-specific constraints

### 4.1 Revision and current pointer

- Revision rows are append-only and pin the exact Git artifact revision.
- A new revision does not silently replace the current revision; the root pointer advances by compare-and-swap after the new revision is committed/validated.
- The root's current revision must belong to that same WorkPackage, tenant and project.
- A revision's Markdown body is never duplicated as independently editable JSONB.

### 4.2 Outcome criteria and evidence

Each criterion is owned by one exact WorkPackage revision. Evidence references that exact tuple plus criterion identity. Require:
- same tenant/project/WorkPackage;
- same pinned WorkPackage revision;
- criterion belongs to that revision;
- evidence identity and source revision are present where the source domain supports revision identity;
- immutable evidence append and explicit retraction/supersession rather than overwrite.

The transition to `outcome_achieved` must be a single guarded command/DB function boundary that locks the WorkPackage, verifies the expected current revision and every required criterion has admissible evidence, then changes state and writes audit in the same transaction. Do not permit direct status UPDATE from generic CRUD paths.

### 4.3 Requirement realization

`work_package_requirement` means `realizes`. It pins one approved Requirement revision and preserves the original baseline when the Requirement later changes. Re-baselining is an explicit new relation version/event, never an implicit pointer rewrite.

### 4.4 Decomposition DAG

The decomposition relation allows multiple parents but forbids self-edges and cycles. A unique edge key prevents duplicate parent-child links. All graph writers use one project-scoped serialization primitive:

- transaction acquires `pg_advisory_xact_lock` derived from tenant+project, or locks a dedicated `delivery.work_package_graph_lock` row;
- after lock, recursive reachability checks whether proposed child already reaches proposed parent;
- insert/update occurs while lock is held;
- trigger or single stored write function rejects writes that bypass the serialization protocol.

The advisory-lock key derivation must be collision-safe enough for the chosen key width and documented. A dedicated lock row avoids hash collision ambiguity and is the safer default if the table is acceptable. Concurrency tests must prove two opposing edges cannot both commit.

## 5. Task Primary WorkPackage invariant

### 5.1 Classification

Task classification is explicit:
- `delivery`: exactly one Primary WorkPackage;
- `administrative`: no WorkPackage, with a non-empty reason;
- `legacy_unclassified`: historical row pending evidence-based classification; not eligible for new Task creation.

Do not infer WorkPackage from title, Requirement links, Milestone pointer, TaskPlan proximity or repository association.

### 5.2 Assignment uniqueness and deferred cross-table checks

`delivery.work_package_task` carries the full tenant/project/Task/WorkPackage identity and enforces:
- one row per Task (unique tenant/project/task);
- one Primary WorkPackage relation only;
- FK to same-scope Task and WorkPackage;
- no assignment to an administrative Task.

Deferred constraint triggers on BOTH `delivery.task` and `delivery.work_package_task` validate final transaction state:
- delivery Task has exactly one assignment;
- administrative Task has zero assignments and a reason;
- legacy_unclassified is allowed only for historical rows and cannot be created by normal application write APIs;
- deleting a Task as part of approved compensation does not require a surviving assignment at commit.

The deferred check must run after all writes in the transaction and must treat a missing Task as valid only for a transaction that is actually deleting it; it must not turn an ordinary assignment delete into a way to leave a live delivery Task unassigned.

### 5.3 Producer rollout

No hard enforcement until every real Task writer supplies classification and Primary WorkPackage identity:
- REST `pm_write::create_task`;
- AI Discovery shared funnel;
- Planner single and batch command executor;
- TaskPlan materialization direct SQL writer;
- Repository Import approved apply through batch command executor;
- any future MCP writer.

TaskPlan's approved revision content hash must include the stable `primary_work_package_id` for each delivery plan task. Materialization validates scope/lifecycle and inserts Task + assignment in the same transaction. No post-creation best-effort assignment.

### 5.4 Compensation

Keep ordinary Task assignment FK `ON DELETE RESTRICT`. Specialize the compensation-only delete path:
1. lock and verify the Task and compensation audit identity;
2. capture assignment in rollback audit evidence;
3. delete the Primary WorkPackage assignment;
4. delete the Task;
5. write compensation audit in the same transaction.

The deferred trigger evaluates final state; a deleted Task is not required to retain an assignment. Ordinary domain deletion remains blocked by RESTRICT. Tests cover idempotency, missing assignment, rollback atomicity, audit contents and interaction with concurrent Task updates.

## 6. Milestone acceptance aggregate

### 6.1 Baseline and criteria

- `milestone_acceptance_revision` is append-only and scoped to one Milestone.
- `milestone_acceptance_criterion` belongs to one exact baseline revision; key and ordinal are unique within that revision.
- Baseline status `legacy_unconfigured` is explicit, may represent historical Milestones, and is never acceptable for a new acceptance.
- Baseline lifecycle distinguishes at least `draft / pending_confirmation / approved / superseded / legacy_unconfigured`; exact transition constraints must match the existing Milestone lifecycle and approval service.

### 6.2 Immutable acceptance and evidence

Acceptance rows pin:
- exact tenant/project/Milestone;
- exact approved acceptance-baseline revision;
- trusted human approver and approval identity;
- accepted timestamp and immutable verdict/snapshot.

Evidence rows pin:
- exact acceptance identity;
- exact baseline revision;
- exact criterion identity;
- typed evidence source identity/revision and content hash.

Composite FKs must prove criterion belongs to the pinned baseline and baseline belongs to the same Milestone. Evidence rows must not be generic Milestone-level pointers.

### 6.3 Idempotency and re-acceptance

- Unique `approval_id` is the idempotency key for the formal acceptance command.
- Duplicate delivery is recognized and returns the existing immutable acceptance BEFORE stale expected-revision checks.
- Reopen does not mutate or delete an old acceptance record.
- Re-acceptance requires a new approved baseline revision and a new approval identity; each acceptance is an immutable event/snapshot.
- Existing `ProjectCommand::SignAcceptance` / `PgCommandExecutor::sign_acceptance` remains the only formal acceptance entry. No direct status-setting bypass is introduced.

The exact FK target for `approval_id` must be taken from the current trusted approval schema after exact-head inspection; do not invent a table or use a caller-supplied UUID without FK/authorization validation.

## 7. Canonical Git document integration

### 7.1 Existing infrastructure to reuse

The current source baseline contains:
- `ai.project_document` and `ai.document_revision` document identity/revision ledger;
- Git Commit SHA and content-hash fields on the document revision ledger;
- `pm-application::knowledge` Git read/write and coordination path;
- typed Design and ADR tables under `design`.

The current Design revision write path still writes `design.design_revision.content` JSONB. This is a compatibility gap; the target architecture remains Git-authoritative.

### 7.2 Required typed references

For each Design / ADR / WorkPackage aggregate:
- one stable `ai.project_document` identity;
- every typed Revision pins `document_id + document_revision_id`;
- FK proves the Git document revision belongs to that exact document, tenant and project;
- Git ledger provides commit SHA, path, content hash; typed revision does not independently writable-copy those values.

The generic Git ledger is an artifact locator and revision ledger, not the typed business lifecycle owner.

### 7.3 Non-atomic Git and PostgreSQL coordination

Git and PostgreSQL cannot share one atomic transaction. The application service must use:
- idempotent operation ID;
- expected base document revision / commit;
- write-ahead operation intent or durable pending state;
- retry and reconciliation for Git-success/DB-failure;
- compensating/orphan detection for DB-success/indexing failure;
- exact hash verification before marking the typed revision complete.

Do not claim a Git commit and SQL row are atomically committed. The coordinator must define the recoverable state machine and observability for partial failure.

### 7.4 Historical JSONB migration

Do not drop current Design JSONB content immediately:
1. Add document identity/revision references and exact composite anchors.
2. Route new Design writes through the canonical Git coordinator.
3. Deterministically serialize each historical JSONB revision to Markdown using a versioned serializer.
4. Preserve original JSONB and original hash as migration provenance; compute a separate Git blob hash.
5. Verify every migrated document revision by exact commit/path/blob hash.
6. Mark unresolved revisions explicitly and block read cutover/enforcement for them.
7. Switch reads to pinned Git revisions only after complete reconciliation.
8. Retire independent JSONB writes; retain JSONB only as a clearly named, rebuildable structured projection if still required.

### 7.5 External source provenance

When registering a document from `dev-ai-om` or another repository, record source repository identity, source path, source commit SHA, source content hash, import operation ID, target AI-PM project and resulting canonical document/revision IDs. Source authority remains external unless an explicit ownership transfer is approved.

## 8. WorkObjectEntry registry

`core.work_item` remains a registry/activity projection. If WorkPackage is registered:
- add `work_package` to the SQL `ck_work_item_target` constraint;
- add `work_package` to Rust target registry and title mapping;
- update read-model, authorization, event and test consumers;
- deploy SQL and Rust support compatibly before any registration writer emits the new target.

Do not register WorkPackage while SQL CHECK and Rust registry disagree. The registry entry is not a substitute for `delivery.work_package`.

## 9. Migration package and rollout order

Migration numbers are not reserved by this design. Before implementation, read the current migration ledger and directory and select the next number only at implementation time.

### M0 — Preflight and exact-head freeze
- verify exact `ai-pm/master` HEAD, source tree and all relevant migrations;
- inspect live/staging catalog, duplicate keys, nulls, FK targets, principal eligibility, Task producer inventory and existing Design document data;
- define data counts and immutable evidence snapshots;
- verify backup/restore and feature-flag controls.

### M1 — Additive schema and key anchors
- add required composite unique anchors;
- add 14 tables and indexes;
- add nullable Task classification and typed references;
- add document identity/revision reference columns;
- add triggers/functions disabled or not yet enforcing new producer invariants;
- add baseline status support including `legacy_unconfigured`.

### M2 — Application services
- implement shared Responsibility assignment service;
- implement DAG graph-lock service;
- implement Git document adapter integration for Design / WorkPackage;
- implement Milestone acceptance transaction extension;
- implement WorkPackage evidence/outcome transition;
- implement compensation-specific Task deletion.

### M3 — Task producer rollout
- upgrade every Task producer;
- TaskPlan hash/materialization change;
- administrative Task reason support;
- instrument missing assignment and invalid classifications.

### M4 — Evidence-based backfill
- backfill only from explicit source records or human decisions;
- classify unknown history as `legacy_unclassified`;
- never infer Owner from Project Owner, creator, Task Assignee, Approver Grant or revision confirmer;
- never infer WorkPackage from title, Requirement, Milestone or repository proximity;
- reconcile Design JSONB history to Git artifact pins with per-row provenance.

### M5 — Enforcement
- enable deferred exactly-one Owner constraints;
- enable DAG cycle guard and temporal overlap guard;
- enable Task Primary WorkPackage deferred checks only after every producer is upgraded and observed;
- enable criterion/evidence acceptance guards;
- prevent direct bypass writes.

### M6 — Stabilization
- verify metrics, audit, dead-letter/retry, restore and replay behavior;
- remove temporary dual-write/read compatibility only after reconciliation;
- preserve a forward-only repair path.

No destructive down migration. Recovery is forward repair / compensating record / feature flag. M5 enforcement rollback requires an explicit safety review and must not erase historical assignments or evidence.

## 10. Index and migration-runner strategy

- Ordinary DDL, FK additions, triggers and check constraints use transactional migrations where supported.
- SQLx 0.8.6 supports PostgreSQL non-transactional migrations with a `-- no-transaction` marker (feature documented in the SQLx 0.8 release notes). The parser recognizes the marker only when it begins at byte zero (`sql.starts_with`); therefore it must be the very first bytes in the migration file, with no BOM, blank line or preceding comment. Isolate each `CREATE INDEX CONCURRENTLY` operation in its own migration file. The exact embedded binary and staging deployment still require a rehearsal.
- Before retrying a failed concurrent build, inspect and drop only the invalid index created by that migration; never blindly drop an index with a valid constraint dependency.
- Validate FKs with `NOT VALID` then `VALIDATE CONSTRAINT` when appropriate and after checking lock behavior.
- Confirm exact SQLx version and migration embedding behavior from current Cargo.lock/build before using the marker.
- Stage on a production-sized restored copy and record index duration, lock waits, IO, replication lag, FK validation time, API startup behavior and recovery time.
- Because current PM API startup invokes embedded migrations, do not let an ordinary application binary rollout unexpectedly trigger an unreviewed long-running production migration. Migration deployment must have an explicit operator-controlled stage.

## 11. Required integration test matrix

| Invariant | Minimum adversarial tests |
|---|---|
| Tenant/project FKs | cross-tenant and cross-project insert/update rejected for every relationship |
| Revision ownership | current pointer cannot reference another aggregate's revision |
| Owner exactly one | ownerless creation fails at commit; two current Owners fail; atomic handover succeeds; history preserved |
| Owner eligibility | non-human/inactive assignment fails; concurrent deactivation vs assignment serializes safely |
| Temporal responsibility | overlapping intervals fail; adjacent half-open intervals succeed |
| DAG | self-edge rejected; cycle rejected; multi-parent accepted; concurrent opposite edges cannot both commit |
| Outcome | required evidence missing blocks outcome; stale revision conflicts; retraction does not erase history |
| Task assignment | delivery Task without assignment fails; two assignments fail; admin with assignment fails; legacy cannot be newly created |
| Task producers | each producer creates Task + assignment atomically; TaskPlan hash changes when package ID changes |
| Compensation | compensation deletes assignment + Task atomically; ordinary deletion restricted; failed compensation leaves both intact |
| Milestone acceptance | missing criterion evidence fails; cross-baseline evidence fails; legacy_unconfigured fails; stale baseline fails |
| Acceptance idempotency | duplicate approval returns same acceptance; new approval on new baseline creates new immutable record |
| Git document adapter | concurrent base revision conflict; Git-success/DB-failure retry; DB/index failure reconciliation; hash mismatch blocks completion |
| Historical reconciliation | every Design JSONB revision either maps to exact Git blob or remains explicitly unresolved |
| WorkObjectEntry | SQL CHECK and Rust registry parity; no writer before both deployed |
| Migration operations | failed concurrent index retry; FK validation lock rehearsal; restore and forward-repair drill |

## 12. Exact-head blockers before executable freeze

The package cannot be marked executable until all items below are evidenced against one exact current source HEAD and a staging catalog:

1. **Schema/key inventory:** exact `core.project`, `delivery.requirement`, `delivery.requirement_revision`, `delivery.task`, `delivery.milestone`, `core.principal`, `ai.project_document`, `ai.document_revision`, `design.design`, `design.design_revision` DDL and existing indexes/constraints.
2. **FK anchors:** all target unique keys exist or have a migration-safe additive path; no guessed target keys.
3. **Tenant model:** verify current tenant/project anchor semantics; older source documents are not authoritative where the squashed baseline differs.
4. **Owner principal locking:** exact `core.principal` active/kind columns and all deactivation/type-change writers; prove lock order.
5. **Approval identity:** exact trusted approval table/key and existing `SignAcceptance` flow.
6. **Task producers:** exact current writer inventory and whether any new writer appeared since baseline.
7. **Migration runtime:** exact SQLx version, embedded migration directory and startup invocation; staging rehearsal.
8. **Existing data:** actual staging/live catalog and data checks; no production database has been inspected in this design phase.
9. **DDL review:** independent review of complete executable SQL, triggers and rollback/recovery runbook.
10. **Authorization:** separate implementation Task created and explicitly activated by Owner. This package itself is not that authorization.

## 13. Decision and authority boundary

- DEV-PLAN-002 V1.1 remains the Owner-approved logical persistence baseline.
- DEV-PLAN-003 V0.1 is a technical design candidate for review only.
- It does not revise the V1.1 domain model or make any new product/architecture decision on the Owner's behalf.
- It does not authorize source code, SQL, migration, API, MCP, UI, Outbox, deployment, release or PR changes.
- No migration number is reserved.
- No implementation Task is created or activated.
- No SQL was executed; no live database was inspected; no tests were run.

**Disposition: PROPOSED TECHNICAL PACKAGE — NOT APPROVED — NOT EXECUTABLE DDL FREEZE.**


### 12.11 Migration directory / ledger reconciliation — resolved source-tree question

The earlier concern that `migrations/0006_knowledge_documents.sql` was missing and that `0010_design_domain.sql` might be a historical file is withdrawn.

At the exact source baseline:
- `migrations/0001_baseline.sql` is the consolidated pre-squash schema/data baseline and includes the earlier Knowledge document tables.
- The active post-baseline migration directory contains `0002` through `0062` (62 SQL files total including 0001).
- Current `0006` is `0006_kb_revision_confirm_columns.sql`; `0006_knowledge_documents.sql` is a historical filename folded into 0001.
- `0010_design_domain.sql` is present in the active post-baseline directory.
- `apps/pm-api/src/main.rs` invokes `sqlx::migrate!("../../migrations").run(&pool)`; the migration directory is embedded at build time.

The source-tree/migrator question is resolved; it is not an open P0 false-positive. The actual target database's `_sqlx_migrations`, checksums, deployed catalog drift and migration state remain unknown and must be checked during M0 preflight. Migration numbers must still be reconciled against the directory and ledger at implementation time.

## 12.12 Exact-head compatibility findings (V0.2)

Source inspection was performed against `ai-pm/master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d`. This is a source-tree review, not a live database catalog inspection.

### Migration chain correction

The earlier V0.1 §12.11 wording that suggested `0010_design_domain.sql` might be a duplicate of the old pre-baseline chain is withdrawn.

Verified repository state:
- `migrations/0001_baseline.sql` is the 2026-11-09 consolidated baseline.
- `migrations/0002_...` through `migrations/0062_...` are the post-baseline migration sequence: 62 files total including 0001, with 0002–0062 present.
- `0006` is `0006_kb_revision_confirm_columns.sql`; the earlier lookup used an incorrect filename.
- `0010_design_domain.sql` is a post-baseline S03 migration dated 2026-11-10 and is correctly present in the active migration directory.
- The ledger explicitly separates the old chain folded into 0001 from the new chain beginning at 0002. Its section I is historical audit, not an instruction to replay those files.

Therefore, no migration-chain duplicate is established. Remove the earlier duplicate-file concern. Migration number selection remains deferred until implementation, and the ledger plus directory must be checked again at that time.

### Runtime facts

- `apps/pm-api/src/main.rs` invokes `sqlx::migrate!("../../migrations").run(&pool)` during API startup.
- `Cargo.lock` pins SQLx `0.8.6`.
- Consequently, the migration set is embedded at build time and the API startup path automatically attempts pending migrations. A production deployment must treat migration execution as an explicit release operation; a new binary must not silently apply an unreviewed long-running migration merely because the service restarts.
- No live `_sqlx_migrations` table was inspected. The historical ledger's note about a prior environment's version 18 is not current environment evidence.

### Current composite-key inventory

The following is the source-defined baseline. "Missing" means the exact referenced tuple is not declared as a unique/primary key in the inspected source DDL; it must be added before the corresponding composite FK can be created.

| Table | Existing relevant keys | Required new anchor |
|---|---|---|
| `core.project` | PK(id); UNIQUE(tenant_id,id) | None for project scope FK |
| `core.principal` | PK(id); `kind`, `is_active` columns | No project composite key; use principal id plus race-safe active-human guard |
| `ai.project_document` | PK(id); UNIQUE(project_id,id); UNIQUE(tenant_id,id); UNIQUE(project_id,doc_key); UNIQUE(project_id,canonical_path) | UNIQUE(tenant_id,project_id,id); UNIQUE(tenant_id,project_id,id,doc_key) for WorkPackage root document pin |
| `ai.document_revision` | PK(id); UNIQUE(tenant_id,id); UNIQUE(document_id,id); UNIQUE(document_id,revision_no); FKs to document by (project_id,document_id) and project by (tenant_id,project_id) | UNIQUE(tenant_id,project_id,document_id,id); add the exact same-document composite FK after the parent anchor exists |
| `delivery.requirement` | PK(id); UNIQUE(project_id,id); UNIQUE(tenant_id,id); current revision FK (id,current_revision_id) → (requirement_id,id) | UNIQUE(tenant_id,project_id,id) |
| `delivery.requirement_revision` | PK(id); UNIQUE(requirement_id,id); UNIQUE(requirement_id,version); UNIQUE(tenant_id,id); FK to Requirement by (project_id,requirement_id) | UNIQUE(tenant_id,project_id,requirement_id,id); same-scope FK to Requirement |
| `delivery.task` | PK(id); UNIQUE(project_id,id); UNIQUE(tenant_id,id); FK to Project by (tenant_id,project_id) | UNIQUE(tenant_id,project_id,id) |
| `delivery.milestone` | PK(id); UNIQUE(project_id,id); UNIQUE(tenant_id,id); FK to Project by (tenant_id,project_id) | UNIQUE(tenant_id,project_id,id) |
| `ai.change_proposal` | PK(id); UNIQUE(tenant_id,id); project_id and tenant_id scope FKs | UNIQUE(tenant_id,project_id,id) before same-project approval FK |
| `governance.approval_request` | PK(id); UNIQUE(proposal_id); UNIQUE(tenant_id,id); FK (tenant_id,proposal_id) → change_proposal(tenant_id,id) | UNIQUE(tenant_id,project_id,id) plus same-project composite FK to change_proposal |
| `design.design` | PK(id); UNIQUE(tenant_id,project_id,code); current_revision_id column | Excluded from this WorkPackage migration; no direct typed FK in the 14-table graph |
| `design.design_revision` | PK(id); UNIQUE(design_id,version); JSONB content; no typed same-scope unique anchor in 0010 | Excluded from this WorkPackage migration; separate Design/Git authority follow-up |
| `design.adr` | PK(id); UNIQUE(tenant_id,project_id,code); current_revision_id column | Excluded from this WorkPackage migration; no direct typed FK in the 14-table graph |
| `design.adr_revision` | PK(id); UNIQUE(adr_id,version); JSONB content; no typed same-scope unique anchor in 0010 | Excluded from this WorkPackage migration; separate Design/ADR follow-up |

Do not treat `UNIQUE(tenant_id,id)` plus `UNIQUE(project_id,id)` as equivalent to `UNIQUE(tenant_id,project_id,id)`. PostgreSQL composite FK validation requires a unique/primary key on the exact referenced column tuple. The extra anchors are intentional, not redundant from the FK engine's perspective.

### Consequences for the proposed 14-table graph

1. Add exact root anchors before any new relation FK.
2. Add exact revision anchors before Requirement revision pins, WorkPackage revision pins and Milestone acceptance pins.
3. For `delivery.requirement_revision`, preserve the existing `(requirement_id,id)` key and add the tenant/project-scoped anchor; do not replace existing constraints.
4. Existing `core.project` already has the needed `(tenant_id,id)` anchor; do not add it again.
5. `core.principal` is global rather than tenant/project-owned. The Owner eligibility guard must check `is_active = true` and `kind = 'human'`, serialize with principal updates, and retain the simple FK to `core.principal(id)`.
6. Design/ADR migration 0010 creates typed tables but does not establish the full composite FK graph. No Design/ADR typed relation is part of the 14-table WorkPackage model, so those anchors are excluded from this migration package and remain a separate follow-up.
7. `core.work_item.ck_work_item_target` and Rust `TARGET_TYPES` currently permit six types: `task / requirement / adr / issue / risk / blocker` (0051 + 0052 and `work_item.rs`). WorkPackage registry support requires extending both the SQL CHECK and Rust registry/title/status mapping in one coordinated rollout described in §8.

### Design document authority correction

The current `ai.project_document.doc_type` CHECK permits `requirement / decision / architecture / knowledge` only. There is no `work_package` value. V0.2 must include an explicit doc-type compatibility migration and full consumer audit before WorkPackage documents are registered.

The current `ai.document_revision` already stores Git commit SHA and content hash, but its typed scope keys are insufficient for the exact four-column FK proposed in §7. Add the required composite unique anchor and same-document FK; do not assume the current simple/project-only keys are sufficient.

### SQLx non-transactional migration status

SQLx version is confirmed as 0.8.6 and the application uses the embedded migrator. The use of the `-- no-transaction` marker for concurrent index creation must be validated against the exact SQLx 0.8.6 migration parser/runner and a staging rehearsal before being treated as an approved implementation mechanism. V0.2 does not authorize a non-transactional migration or assume it has been exercised in this repository.

### Residual exact-head gates

The source DDL findings above are sufficiently concrete to update the key plan, but executable freeze remains blocked on:
- PostgreSQL catalog confirmation on the actual target DB (including existing constraints/indexes and any drift from repository migrations);
- exact full FK graph for all 14 tables and all referenced source objects;
- exact trusted approval identity FK and SignAcceptance transaction contract;
- principal lock-order proof across all active/kind update writers;
- TaskPlan/REST/Planner/Discovery/Import producer compatibility;
- DAG serialization implementation and write-path closure;
- SQLx 0.8.6 non-transactional marker proof or an alternative migration deployment strategy;
- staging rehearsal and independent review of runnable SQL and recovery procedure.


### 12.13 Milestone acceptance — exact existing approval identity and replay gap

The current approval flow provides a concrete approval identity:
- `CommandSource::RedlineApproval { approval_id }` is passed by `supervision::decide_approval` to the command executor.
- `audit_source(ctx)` persists this as `governance.audit_log.source_kind = 'redline_approval'` and `source_ref = approval_id`.
- `governance.approval_request` is keyed by `id`, has `UNIQUE(tenant_id,id)`, `UNIQUE(proposal_id)`, and an FK `(tenant_id,proposal_id) → ai.change_proposal(tenant_id,id)`. It does not currently expose `UNIQUE(tenant_id,project_id,id)`.
- `ProjectCommand::SignAcceptance` carries project, milestone and expected revision but no approval ID; the stable approval ID is available through `ExecutionContext.source`.

Therefore the acceptance row should persist the trusted `approval_id` obtained from the `RedlineApproval` execution context, not accept an independent caller-provided id. Add an exact `UNIQUE(tenant_id,project_id,id)` anchor to `governance.approval_request` if the acceptance FK is required to prove same-project scope. At execution, require the source variant to be `RedlineApproval`, validate that approval request is already approved and belongs to the same tenant/project, and insert the immutable acceptance with the approval ID in the same PostgreSQL transaction as Milestone state/audit changes.

Current gap:
- `PgCommandExecutor::sign_acceptance` currently locks the Milestone, checks expected revision, sets status to accepted and writes audit; it does not persist an acceptance record, criteria/evidence snapshot or approval ID.
- `supervision::decide_approval` transitions the approval request from pending to approved before executing the command. A repeated decision currently returns `AlreadyDecided`, even if the original acceptance command succeeded. Thus a unique key on acceptance alone is not sufficient to satisfy the approved baseline's "duplicate delivery returns the prior immutable acceptance before stale revision guard" requirement.
- The approval decision path must recognize an already-executed approved request with a corresponding immutable acceptance and return that prior acceptance/receipt. It must not rerun the stale revision check. If approval is approved but no acceptance exists because execution failed, the existing failed proposal state must remain distinguishable and must not be treated as a successful acceptance.

This is a required application-service + database transaction contract, not merely a DDL unique constraint.

### 12.14 Task producer exact-head inventory

The current source confirms four independent Task creation writers:
1. `pm_write::create_task` in `crates/pm-application/src/pm_write/task.rs` — direct INSERT; used by human REST and AI Discovery through the same service.
2. `PgCommandExecutor::create_task` in `command_executor/executor.rs` — single-task command writer.
3. `PgCommandExecutor::create_tasks` in `command_executor/executor.rs` — cold-start batch command writer.
4. `task_plan::materialize_plan` — direct SQL writer; currently materializes approved PlanTaskDrafts with plan revision/key and criteria, but has no Primary WorkPackage identity in its approved task payload.

Repository Import's approved apply path is a proposal producer that converges on `CreateTasks`; it is not a fifth independent Task SQL writer. Discovery converges on `pm_write::create_task`; it is not a separate writer.

The producer rollout gate must test all four actual writers, plus the two upstream producer integrations (Discovery and Repository Import) to prove they preserve the required identity through their shared writer. TaskPlan must pin `primary_work_package_id` in the approved revision content/hash and insert Task + Primary assignment in the same transaction.


### 12.15 Principal activation / deactivation writer inventory

The source search identified these production principal-state paths:
- `crates/pm-infrastructure/src/repo_platform_ops.rs::set_principal_active` updates `core.principal.is_active` directly through the pool. It excludes `kind='service'` and checks tenant membership, but it currently has no explicit transaction/row-lock protocol with Requirement/WorkPackage Owner assignments.
- `crates/pm-application/src/team_onboarding.rs` sets `is_active=true` in team creation, invitation acceptance and invitation-link redemption transactions.
- Authentication provisioning inserts new `core.principal` rows with `kind='human'` and an initial active flag; it does not convert an existing principal's kind in the inspected production path.
- No production `UPDATE core.principal SET kind=...` writer was found in the source search. A frontend E2E helper does mutate kind for test setup; database guards must still protect against direct SQL/test/admin changes.

Required protocol:
1. Every active-state or kind mutation must acquire the same principal-row lock used by Owner assignment.
2. A transition from active-human to inactive or non-human must fail while the principal owns any current Requirement or WorkPackage, unless the transaction atomically replaces all such Owners.
3. Owner assignment must lock the principal row, verify `is_active=true AND kind='human'`, then serialize with the aggregate root before inserting/replacing the responsibility.
4. The lock order must be identical across `repo_platform_ops`, team onboarding and responsibility services. Prefer principal row lock before aggregate lock, but validate against all existing paths and deadlock tests before freezing.
5. Move the current pool-level deactivation update to a transaction/service boundary that can enforce this protocol; a trigger that merely reads principal state without taking the shared row lock is insufficient.



### 12.16 SQLx 0.8.6 non-transactional migration capability verified

The source dependency is pinned to SQLx 0.8.6. The SQLx 0.8 release notes document the PostgreSQL `-- no-transaction` migration marker; the 0.8.6 release notes confirm the dependency version in use. The parser uses a starts-with check, so the marker must be at byte zero. References:
- [SQLx CHANGELOG (0.8.6 and no-transaction feature history)](https://github.com/transact-rs/sqlx/blob/main/CHANGELOG.md)
- [SQLx migration source parser](https://github.com/transact-rs/sqlx/blob/main/sqlx-core/src/migrate/source.rs)

This closes the capability question, not the operational rehearsal. The actual migration file must put the marker on line 1, isolate one concurrent index statement per file, and be included in the rebuilt embedded binary. Staging must rehearse execution, failure recovery and invalid-index cleanup.


### 12.17 Exact unique-anchor DDL skeleton (source-derived, not executable)

The following is the proposed anchor layer derived from the source inventory. It is intentionally separated from the complete migration: duplicate checks, table-size/lock planning, constraint names and live catalog drift must be validated first.

```sql
-- Existing core.project already has UNIQUE (tenant_id, id); do not recreate it.

ALTER TABLE ai.project_document
  ADD CONSTRAINT uq_project_document_tenant_project_id
  UNIQUE (tenant_id, project_id, id);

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

For the current-revision pointers and cross-domain pins, the intended target tuple is:

```sql
-- Requirement current revision
FOREIGN KEY (tenant_id, project_id, id, current_revision_id)
  REFERENCES delivery.requirement_revision
    (tenant_id, project_id, requirement_id, id)
  DEFERRABLE INITIALLY DEFERRED;

-- WorkPackage realizes a pinned Requirement revision
FOREIGN KEY (tenant_id, project_id, requirement_id, requirement_revision_id)
  REFERENCES delivery.requirement_revision
    (tenant_id, project_id, requirement_id, id);

-- Typed Design revision pins one Git revision of its own document
FOREIGN KEY (tenant_id, project_id, document_id, document_revision_id)
  REFERENCES ai.document_revision
    (tenant_id, project_id, document_id, id);
```

These fragments do not include all 14-table constraints and are not a migration. They document the exact target-key tuples needed by the next DDL review. PostgreSQL's FK target tuple must exactly match a declared unique/primary key; separate partial tuples are not sufficient.


### 12.18 Approval-request project scope anchor

The exact baseline DDL shows `governance.approval_request` has `project_id` and `tenant_id`, but its current proposal FK is only `(tenant_id, proposal_id) → ai.change_proposal(tenant_id,id)`. It does not prove that the duplicated `approval_request.project_id` matches the linked proposal's project.

Before using `approval_id` as a same-project Milestone acceptance FK:
- add `UNIQUE(tenant_id,project_id,id)` to `ai.change_proposal`;
- add `UNIQUE(tenant_id,project_id,id)` to `governance.approval_request`;
- add a composite FK `(tenant_id,project_id,proposal_id) → ai.change_proposal(tenant_id,project_id,id)`;
- retain existing simple/tenant FKs where other code depends on them;
- add a regression test proving mismatched approval-request project and proposal project cannot be committed.

This is an additional P1 anchor dependency for the trusted acceptance approval reference.


## 12.19 Table-level physical blueprint

The table-by-table physical contract and deferred-trigger requirements have been expanded in [DEV-PLAN-004 V0.2](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.2.md). That document covers all 14 approved logical tables, exact composite FK targets, owner/Task/DAG/acceptance commit-time invariants and M0–M6 order. It is a proposed blueprint, not executable SQL or implementation authorization.


### 12.20 Existing Task acceptance records are not Milestone acceptance

Exact-head source review identified:
- `delivery.task_acceptance_criterion`: criteria owned by a Task;
- `delivery.acceptance_criterion_verdict`: criterion verdicts scoped to a `review_run`;
- `governance.review_approval`: approval of a Task's Review/Delivery snapshot, with Task + review run + delivery run + manifest hash anchors.

These are Task delivery-review semantics, not Milestone acceptance baselines. They must not be reused as Milestone acceptance criteria, evidence or approval records. No Milestone-specific acceptance aggregate was identified in the inspected source. DEV-PLAN-004 keeps the Milestone acceptance tables separate.


### 12.21 Current implementation gap analysis and scope alignment

[DEV-REVIEW-005](../reviews/DEV-REVIEW-005-workpackage-current-implementation-gap-analysis-2026-12-08.md) provides the source-based Current Implementation vs Target Design matrix at this same exact source HEAD. It confirms the existing Requirement, Task, TaskPlan, Milestone, Design/ADR, Git document ledger, acceptance and WorkObject capabilities that must be reused or extended.

The WorkPackage 14-table FK graph has no direct typed Design/ADR relation. Design/ADR unique-anchor DDL and current-pointer FK fragments are therefore excluded from this WorkPackage package; retain the JSONB-to-Git document authority issue as a separate domain migration concern. See [DEV-PLAN-004 V0.2](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.2.md) for the revised table blueprint.

The existing `knowledge::create_document` path writes its initial revision as `published`. It must not be called unchanged to create a draft WorkPackage. The shared document adapter must support a draft/candidate Git-backed revision and explicit lifecycle coordination before executable DDL freeze.
