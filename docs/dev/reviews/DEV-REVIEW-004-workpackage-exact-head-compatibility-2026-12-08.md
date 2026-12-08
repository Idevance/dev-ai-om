# DEV-REVIEW-004 — WorkPackage Exact-Head Compatibility Review (2026-12-08)

- Status: **PARTIAL PASS — NOT READY FOR EXECUTABLE DDL FREEZE**
- Parent: DEV-REVIEW-002 / DEV-REVIEW-003
- Technical package: [DEV-PLAN-003 V0.2](../plans/DEV-PLAN-003-workpackage-executable-ddl-package-v0.2.md)
- Approved logical baseline: [DEV-PLAN-002 V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md)
- Source repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Exact source ref inspected: `master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Documentation ref before this report: `dev-ai-om/main @ d458f604380e8f46e45ad3a63b0d638e2fa91117`
- Method: read-only repository contents and source inspection. No live DB catalog, no SQL execution, no tests, no application build, no PR or source mutation.

## 1. Scope and conclusion

This review validates the migration directory/ledger relationship, embedded migration runner, SQLx version, and source-defined keys needed for the WorkPackage / Design / Requirement / Milestone composite-FK graph.

The migration-chain discrepancy raised in DEV-PLAN-003 V0.1 §12.11 is **CLOSED AS A FALSE POSITIVE**. The prior lookup used an incorrect 0006 filename and did not distinguish the old chain folded into 0001 from the post-baseline chain.

The review identifies concrete missing composite unique anchors in current source DDL. It also confirms that Design / ADR tables lack the required tenant/project-scoped FK graph, and the Git document type CHECK does not yet allow WorkPackage.

**Disposition: PARTIAL PASS for source inventory; NOT READY FOR EXECUTABLE DDL FREEZE.**

## 2. Migration chain reconciliation — CLOSED

Repository directory inspection confirms exactly 62 migration files:
- `0001_baseline.sql`
- `0002` through `0062`, with every numbered file present.

The actual file for version 0006 is `0006_kb_revision_confirm_columns.sql`. The earlier lookup for `0006_knowledge_documents.sql` used a non-existent filename.

The migration ledger explicitly states:
- the old migration chain was consolidated into `0001_baseline.sql` at the 2026-11-09 freeze point;
- the new active chain starts at 0002;
- old-chain entries in its historical section are retained for audit only;
- 0010 is a post-baseline S03 migration dated 2026-11-10.

The contents of `0010_design_domain.sql` match this: it creates the Design/ADR schema and is not a duplicate of objects already established by the 0001 baseline.

No duplicate or migration-order defect is established from the repository evidence. The earlier warning is withdrawn.

## 3. Migration runtime — confirmed with operational risk

Source facts:
- `apps/pm-api/src/main.rs` calls `sqlx::migrate!("../../migrations").run(&pool)` during process startup.
- `Cargo.lock` pins SQLx `0.8.6`.
- The migrator embeds the migration directory at build time.

Consequences:
- New migrations are not discovered dynamically from the server filesystem after build; the binary must be rebuilt to embed them.
- The PM API startup path automatically attempts pending migrations.
- Production release must explicitly control migration application, especially for long-running index builds, FK validation or data backfills.
- No current production/staging `_sqlx_migrations` state was queried. Historical ledger evidence from a previous environment is not proof of the current environment.

**Finding F-04 (P1 — migration deployment control):** The current application startup couples API availability to automatic migration execution. Before implementation, provide an operator-controlled migration stage or an explicit release runbook with verified lock/timeout/rollback behavior. Do not rely on an ordinary rolling restart to execute unreviewed DDL.

## 4. Source-defined composite key inventory

The exact source-defined key state is recorded in DEV-PLAN-003 V0.2 §12.12. Principal results:

| Table | Existing anchors | Missing anchor required by proposed graph |
|---|---|---|
| `core.project` | PK(id), UNIQUE(tenant_id,id) | None for project scope |
| `ai.project_document` | PK(id), UNIQUE(project_id,id), UNIQUE(tenant_id,id) | UNIQUE(tenant_id,project_id,id) |
| `ai.document_revision` | PK(id), UNIQUE(tenant_id,id), UNIQUE(document_id,id), UNIQUE(document_id,revision_no) | UNIQUE(tenant_id,project_id,document_id,id) |
| `delivery.requirement` | PK(id), UNIQUE(project_id,id), UNIQUE(tenant_id,id) | UNIQUE(tenant_id,project_id,id) |
| `delivery.requirement_revision` | PK(id), UNIQUE(requirement_id,id), UNIQUE(tenant_id,id) | UNIQUE(tenant_id,project_id,requirement_id,id) |
| `delivery.task` | PK(id), UNIQUE(project_id,id), UNIQUE(tenant_id,id) | UNIQUE(tenant_id,project_id,id) |
| `delivery.milestone` | PK(id), UNIQUE(project_id,id), UNIQUE(tenant_id,id) | UNIQUE(tenant_id,project_id,id) |
| `design.design` | PK(id), UNIQUE(tenant_id,project_id,code) | UNIQUE(tenant_id,project_id,id) |
| `design.design_revision` | PK(id), UNIQUE(design_id,version) | UNIQUE(tenant_id,project_id,design_id,id) and same-scope parent FK |
| `design.adr` | PK(id), UNIQUE(tenant_id,project_id,code) | UNIQUE(tenant_id,project_id,id) |
| `design.adr_revision` | PK(id), UNIQUE(adr_id,version) | UNIQUE(tenant_id,project_id,adr_id,id) and same-scope parent FK |

A key `UNIQUE(tenant_id,id)` and a separate key `UNIQUE(project_id,id)` do not create a PostgreSQL unique target on `(tenant_id,project_id,id)`. The exact tuple must be declared.

**Finding F-01 (P1 — aggregate root anchors):** Add exact `(tenant_id,project_id,id)` unique anchors to all project-owned roots required by the relationship graph. Do not add the anchor to `core.project`, where `UNIQUE(tenant_id,id)` already exists and is the correct Project FK target.

**Finding F-02 (P1 — revision anchors):** Add exact scope-aware revision anchors for Requirement, Git document revisions, Design/ADR revisions and the new WorkPackage/Milestone acceptance revisions before declaring cross-aggregate composite FKs.

## 5. Design / ADR source compatibility

The 0010 migration establishes typed Design and ADR entities and immutable-content triggers, but:
- `design.design_revision.content` and `design.adr_revision.content` remain JSONB;
- Design/ADR revisions have no tenant/project/aggregate/id unique anchors for composite FK references;
- the migration does not establish the complete same-scope FK graph from revision to aggregate and back from current-revision pointer to the exact same aggregate revision;
- current Design application writers directly INSERT/UPDATE the JSONB body.

**Finding F-03 (P1 — Design/ADR integrity and document authority):** Add explicit composite FK anchors and migrate the write/read path to Git-pinned document revisions. Historical JSONB must be reconciled and preserved as provenance before read cutover. The approved domain ownership model is unchanged.

## 6. Git document type compatibility

The baseline CHECK on `ai.project_document.doc_type` permits:
`requirement / decision / architecture / knowledge`.

It does not permit `work_package`. WorkPackage cannot safely register a typed document using the intended explicit type until the CHECK is migrated. The migration must audit all consumers (API validation, service types, templates, indexers, UI, tests and document readers) before enabling the value.

**Finding F-05 (P1 — document type rollout):** Add a coordinated additive doc-type migration and consumer rollout. Do not silently classify WorkPackage documents as `architecture` or `knowledge`.

## 7. WorkObjectEntry compatibility

Migration 0051 defines `core.work_item.ck_work_item_target` with `task / requirement / adr`. It does not include `work_package`. The Rust registry must be inspected and updated in the same rollout. Registration must remain disabled until SQL and Rust accept the same target set.

**Finding F-06 (P1 — registry target parity):** Add WorkPackage to both SQL CHECK and Rust target registry, then update all consumers and tests before any WorkPackage registry row is emitted.

## 8. Principal eligibility

The baseline `core.principal` contains `kind` and `is_active`; it is global and keyed by `id`. It does not carry tenant/project columns. The Owner FK should target `core.principal(id)`, while eligibility checks require `is_active = true` and `kind = 'human'`.

A trigger that merely reads these values without a lock is not sufficient against concurrent deactivation/type change. The final design must prove a shared row-lock protocol across assignment and every principal update path.

**Finding F-07 (P1 — principal race safety):** Exact update-writer inventory and lock-order proof remain open.

## 9. What remains unverified

This was repository source inspection only. It did not establish:
- actual production/staging catalog equality with migration source;
- presence of duplicate or invalid data that would block new unique anchors;
- exact approval identity FK and full SignAcceptance implementation contract;
- all current Task producer paths and whether every producer can supply Primary WorkPackage identity;
- DAG writer closure and lock protocol;
- SQLx 0.8.6 non-transactional migration marker behavior in the actual build/runtime and its retry procedure;
- staging performance, lock durations, backup/restore or recovery behavior.

These remain mandatory freeze gates, not assumptions.

## 10. Actions

1. DEV-PLAN-003 V0.2 records the corrected migration conclusion and exact source-key matrix.
2. Continue exact-head audit for the approval schema, all Task producers, Design/ADR FKs, document type consumers, WorkObjectEntry Rust registry and SQLx migration semantics.
3. Inspect actual target database catalogs and data before executable DDL review.
4. Prepare complete runnable SQL and an operational migration runbook for independent review.
5. Only after all gates pass, propose a separate implementation Task for Owner activation.

No AI-PM source code, SQL migration or database was changed. No implementation Task was created or activated.

**Final disposition: PARTIAL PASS — NOT READY FOR EXECUTABLE DDL FREEZE.**
