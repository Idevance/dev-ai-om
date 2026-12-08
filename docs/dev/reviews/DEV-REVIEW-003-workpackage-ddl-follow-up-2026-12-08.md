# DEV-REVIEW-003 — WorkPackage DDL Follow-up: Canonical Document Adapter and Remaining Freeze Gates

- Review date: 2026-12-08
- Status: **FOLLOW-UP REVIEW — NOT READY FOR EXECUTABLE DDL FREEZE**
- Parent review: [DEV-REVIEW-002](DEV-REVIEW-002-workpackage-ddl-execution-review-2026-12-08.md)
- Approved domain baseline: [DEV-PLAN-002 V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md)
- Owner decisions: [DEV-DECISION-003 §17 and §23](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md)
- Source repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Source baseline: `ai-pm/master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Documentation workflow: `dev-ai-om/mainline-only`
- Scope: F-11 canonical document adapter, physical composite-key prerequisites, document import provenance, migration execution model, Task compensation, and remaining DDL-freeze gates.
- Method: read-only GitHub source inspection and documentation review. No source edits, SQL execution, live database inspection, test execution, PR operation, or implementation Task creation.

## 1. Executive disposition

The Owner-confirmed architecture direction is retained:

1. Design / Design Revision and ADR / ADR Revision remain typed business objects with their own lifecycle and approval semantics.
2. Markdown in Git is the authoritative document body.
3. PostgreSQL stores business identity, state, typed revision references, approval, responsibility, audit and exact Git artifact references.
4. KB indexes and retrieves; PC (Product Cognition) and ProjC (Project Cognition) link their own cognition objects to typed business revisions. None takes over Design or WorkPackage lifecycle.
5. WorkPackage remains a delivery aggregate, not a design-document container.

The source inspection confirms that AI-PM already has a Git-backed document ledger and Git file adapter. The correct direction is to reuse that infrastructure as an artifact locator/commit ledger while preserving typed domain ownership. This removes the need for a second generic document store.

**However, F-11 is not yet fully closed at the executable-DDL level.** Existing physical keys do not yet support the exact tenant/project/aggregate/revision composite FKs required by the typed Design and WorkPackage revision references. The current Design write path also still treats JSONB as editable body content. These are migration and application-compatibility gaps, not reasons to change the approved domain model.

No DDL freeze is declared by this report.

## 2. Context and source evidence

### 2.1 Governance and cognition context

Loaded:
- `AGENTS.md`
- `docs/cognition/README.md`
- `docs/cognition/loading-policy.md`
- `docs/cognition/kb.md`
- `docs/cognition/project-cognition.md`
- `docs/cognition/product-cognition.md`
- `docs/cognition/authoring-standard.md`
- DEV-PLAN-002 V1.1, DEV-DECISION-003, DEV-REVIEW-001 and DEV-REVIEW-002.

The Cognition baseline states that Requirements, Design, ADR, Tasks and execution records remain their own business domains. KB / PC / ProjC may link to them, but must not reclassify them. PC means Product Cognition; ProjC means Project Cognition.

### 2.2 Current source evidence inspected

- `migrations/0010_design_domain.sql` — blob `6345eb367ef317da333754f1dba8fd5c268383a9`
- `crates/pm-application/src/design/technical.rs` — blob `55048a32df609c1e0599620144e117d4427188ff`
- `crates/pm-application/src/knowledge.rs` — blob `fe952d12f0368208fdeedd8b1b2487f3ddd9fa6c`
- `crates/pm-application/src/command_executor/compensation.rs` — blob `58efa964c09ccf0e9ad08752367d89a7858e2ba8`
- `apps/pm-api/src/main.rs` — migration runner evidence previously recorded in DEV-REVIEW-002.
- `Cargo.toml` — SQLx 0.8 dependency, confirmed by source search.

The current source endpoint remains the same baseline used by DEV-REVIEW-002. This follow-up did not inspect a live database.

## 3. F-11 — canonical Git artifact adapter

### 3.1 Existing infrastructure

The existing AI-PM document path already provides:

- `ai.project_document`: project-scoped document identity, `doc_key`, `doc_type`, canonical path and lifecycle metadata.
- `ai.document_revision`: revision ledger including Git commit SHA, content hash, revision number and status.
- `pm-application::knowledge`: canonical path generation, Git-backed document creation/read, commit recording, hash verification, operation idempotency and project-level write coordination.
- Requirement documents already use a typed business identity plus a Git-backed document key pattern (`req-{requirement_uuid}`).

This is sufficient infrastructure to avoid creating another generic document table. The ledger is not to become the business identity or lifecycle authority for Design, ADR or WorkPackage.

### 3.2 Current Design mismatch

The existing `design.design` / `design.design_revision` domain is real and already has typed identity, revision, approval and baseline semantics. However:

- `design.design_revision.content` is JSONB and is directly inserted/updated by `create_design`, `create_design_revision` and `update_design_revision_draft`.
- The Design revision does not currently pin an `ai.project_document` identity and exact `ai.document_revision`.
- The Design writer does not route its Markdown through the existing Git document coordinator.

Therefore, the present runtime has two competing body paths for Design: a JSONB body and a Git-backed document mechanism. The target contract must eliminate independent editability of the JSONB body.

### 3.3 Recommended physical reference shape

Use one Git document identity per typed aggregate:

- `design.design` → one `ai.project_document` identity.
- `design.adr` → one `ai.project_document` identity.
- `delivery.work_package` → one `ai.project_document` identity.
- Each typed Revision pins one exact `ai.document_revision` belonging to that same document identity.

The typed business Revision owns its own version and state. The Git ledger revision number is an independent counter; do not assume the two version numbers are equal.

The typed Revision should store the exact pair `document_id` + `document_revision_id`. The ledger supplies `doc_key`, `canonical_path`, `git_commit_sha` and raw-Markdown `content_hash`. Do not maintain independently writable duplicate SHA/hash/path columns on the typed revision. If a read model needs denormalization, derive it or enforce equality in the database.

Illustrative key pattern (names are schematic, not a migration):

```sql
-- Git document identity anchor
UNIQUE (tenant_id, project_id, id)

-- Git revision anchor
UNIQUE (tenant_id, project_id, document_id, id)

-- Typed aggregate identity anchor
UNIQUE (tenant_id, project_id, id)

-- Typed revision anchor
UNIQUE (tenant_id, project_id, aggregate_id, id)

-- Typed revision must pin a revision of its aggregate's document
FOREIGN KEY (tenant_id, project_id, document_id)
  REFERENCES ai.project_document (tenant_id, project_id, id),

FOREIGN KEY (tenant_id, project_id, document_id, document_revision_id)
  REFERENCES ai.document_revision
    (tenant_id, project_id, document_id, id)
```

In addition, `ai.document_revision` must have a matching composite FK to `ai.project_document` on `(tenant_id, project_id, document_id)`. Existing project-only and tenant-only keys are not substitutes for the exact composite anchors.

### 3.4 JSONB compatibility and migration

Do not immediately drop `design.design_revision.content`. The migration must be staged:

1. Add typed aggregate document identity and exact Git revision reference columns.
2. Add the required unique anchors and composite FKs after checking exact current DDL and duplicate/null conditions.
3. Introduce one coordinated Design write service that writes Markdown through the existing Git coordinator and records the returned document/revision IDs in the same recoverable workflow.
4. Reconcile every existing Design JSONB revision to a deterministic Markdown representation. Preserve original JSONB and its original hash as historical provenance during transition; do not claim the JSONB serialization hash equals the Git blob hash.
5. Verify byte-level content hash and source commit for every mapped revision; unresolved rows remain explicitly unmigrated and block enforcement.
6. Switch reads to the pinned Git revision. JSONB may remain only as a deterministic structured projection, with a separately named projection hash, or be removed in a later migration.
7. Remove independent JSONB body writes only after all readers/writers and tests have migrated.

Git write and PostgreSQL transaction are not one atomic transaction. The adapter must retain idempotent operation IDs, base-revision checks, retry/reconciliation behavior and compensating handling for Git-success/DB-failure and DB-success/index-failure cases. The current KnowledgeWriteCoordinator is the existing coordination boundary to reuse, not bypass.

### 3.5 Document type and external source provenance

The current document type allowlist is descriptive metadata, not a business discriminator. Add a dedicated `work_package` classification only after auditing every writer, validator, reader, template, indexer and test that consumes the current allowlist. Do not overload `architecture` or `knowledge` to imply WorkPackage lifecycle.

A document in `dev-ai-om` is not automatically an AI-PM Project document. Import/registration must explicitly bind the source to a target AI-PM Project and record source repository identity, source path, source commit SHA, source content hash, import operation ID and the resulting canonical document/revision IDs. The source repository remains authoritative for the source document unless an explicit ownership transfer is approved. Never silently create two independently editable authorities.

**F-11 disposition:** Architecture direction confirmed; existing adapter identified; physical implementation remains OPEN pending composite-key DDL, doc-type consumer audit, import provenance contract, Design writer/read migration and historical reconciliation plan.

## 4. Task compensation compatibility

The current `CompensationSpec::Delete` implementation issues a direct `DELETE FROM delivery.task`. It does not provide a hook to remove a future WorkPackage assignment first.

Keep ordinary Task-to-WorkPackage assignment deletion restricted. Do not add a broad `ON DELETE CASCADE` to make compensation pass.

The compensation-only Task deletion must be specialized in one transaction:
1. Lock the Task and verify the compensation target.
2. Read and audit its Primary WorkPackage assignment.
3. Delete the assignment using the compensation-only path.
4. Delete the Task.
5. Write the rollback audit with both the removed assignment and Task deletion in its before/after evidence.

The deferred Primary WorkPackage invariant must evaluate the final transaction state and not reject the deleted Task. Ordinary domain deletion must remain blocked by RESTRICT. Add integration tests for success, missing assignment, rollback atomicity, audit completeness and idempotent replay.

**Disposition:** Review-level design is specified; code and integration test remain implementation work.

## 5. Milestone acceptance evidence

The existing `delivery.review_finding` and `delivery.acceptance_criterion_verdict` are Task/review-run evidence structures. They are not a Milestone acceptance aggregate and must not be repurposed as one.

The WorkPackage design's Milestone acceptance tables remain a distinct typed aggregate. Every evidence association must carry and constrain the complete identity of the tenant, project, Milestone, pinned acceptance-baseline revision, criterion and evidence item. A generic Milestone-level evidence pointer is insufficient.

The acceptance transaction must:
- lock the Milestone and current approved acceptance baseline;
- verify the baseline belongs to the same tenant/project/Milestone;
- require one admissible evidence association for each required criterion;
- create an immutable acceptance snapshot containing the exact criterion/evidence pairs;
- record trusted human approval identity and time;
- enforce unique `approval_id` for idempotent delivery;
- return the prior immutable acceptance on duplicate approval delivery before applying a stale expected-revision check.

Reopening does not mutate an old acceptance. A later acceptance requires a new approved baseline revision and a new approval identity. `legacy_unconfigured` remains an explicit non-acceptable baseline state and can never pass SignAcceptance.

**Disposition:** Logical contract specified; exact FK anchors and approval identity target must be finalized in the executable DDL package.

## 6. Migration execution and operational controls

The application currently runs embedded SQLx migrations during PM API startup. SQLx 0.8 supports PostgreSQL non-transactional migrations using the `-- no-transaction` marker. This is a mechanism, not an operational rollout plan.

Required controls:
- keep normal additive DDL and constraint/trigger creation transactional;
- isolate each `CREATE INDEX CONCURRENTLY` operation in its own non-transactional migration;
- document inspection and cleanup of invalid concurrent indexes before retry;
- preserve SQLx migration advisory locking and prohibit parallel migration runners;
- rebuild the binary so the migration files are embedded before deployment;
- measure table size, index build duration, lock waits, FK validation duration, IO headroom and rollback/recovery time against a live staging copy;
- do not run production migration automatically as an incidental consequence of an unreviewed API rollout.

**Disposition:** Mechanism identified; live operational budgets and retry rehearsal remain OPEN.

## 7. Remaining DDL-freeze gates

| Gate | Required evidence before freeze |
|---|---|
| Composite FK anchors | Exact DDL for Requirement, Task, Milestone, Design, Design Revision and Git document ledger; all referenced unique keys exist |
| Git adapter | Exact composite FK design, doc-type compatibility matrix, writer/read cutover and historical JSONB reconciliation |
| Source import | Explicit source-repository/commit/hash provenance and ownership rule |
| Milestone acceptance | Full criterion/evidence FK graph, approval FK, immutable snapshot and reopen/idempotency constraints |
| Task compensation | Exact compensation-only transaction and deferred-trigger interaction |
| DAG | Single project-scoped serialization protocol used by every writer plus concurrent cycle tests |
| Owner | Deferred exactly-one active-human check, parent-row serialization and principal deactivation/type-change race tests |
| Task assignment | All producers upgraded; TaskPlan hash pins primary WorkPackage; deferred checks cover both Task and assignment sides |
| WorkObjectEntry | SQL target CHECK and Rust target registry both include `work_package`; registration waits until both agree |
| Migration operations | Staging rehearsal, invalid-index recovery, FK validation and lock/IO budget evidence |
| Exact-head reconciliation | Re-run all DDL checks against the source HEAD immediately before implementation-task creation |

## 8. Authority boundary and next step

- DEV-PLAN-002 V1.1 remains the Owner-approved design baseline.
- The Owner-confirmed F-11 architecture direction is recorded here; this report does not approve a specific migration.
- This report does not authorize source edits, SQL migrations, database writes, API/MCP/UI/Outbox changes, deployment, release or PR merge.
- No implementation Task is created or activated.
- No live database was inspected and no DDL or test was executed.

The next design step is to produce the consolidated executable-DDL package with exact composite keys, FK ordering, deferred-trigger functions, index/migration split and acceptance/compensation transaction boundaries. Only after that package passes exact-head compatibility review should a separate implementation Task be proposed for Owner activation.

**Final disposition: NOT READY FOR EXECUTABLE DDL FREEZE.**
