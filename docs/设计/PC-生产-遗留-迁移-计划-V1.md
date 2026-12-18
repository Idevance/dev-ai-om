# Product-scoped PC Legacy Data Migration Plan V1

- Status: **Proposed migration strategy — design only; not approved for execution**
- Version: V1.0-draft
- Parent: [Product-scoped PC Data Model V1](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md)
- Architecture: [Idevance Product Cognition Architecture V1](IDEVANCE-PRODUCT-COGNITION-ARCHITECTURE-V1.md)
- Static schema audit: [PC-PROD Static Schema Inventory V1](../audit/PC-PROD-STATIC-SCHEMA-INVENTORY-V1.md)
- Documentation authority: `Idevance/dev-ai-om`
- Implementation authority: `Idevance/ai-pm`
- Prepared: 2026-12-08
- Owner decision: PC-PROD-13 option B — reopen historical migration design; no migration execution authorized

> **Hard boundary:** This document authorizes design and planning only. It does not authorize production or development database reads, data export, data writes, SQL migrations, backfills, dual writes, compatibility deployment, publication, or cutover. The PC-01A §6.7 zero-history-migration decision remains in force until the Owner explicitly approves a superseding decision.

## 1. Purpose and context

The Owner approved PC's canonical ownership as Product-scoped (`product_id`), while ProjC remains Project-scoped (`project_id`) and KB remains independent. The current PC implementation and PC-01B design are Project-scoped. PC-01A §6.7 previously prohibited historical migration, conversion, backfill, compatibility and dual-write design.

On 2026-12-08, the Owner selected PC-PROD-13 option B: **reconsider the migration boundary and design a migration plan first**. This reopens the design question; it does not repeal the existing prohibition or authorize execution.

The goal is to preserve valid historical cognition and its provenance where safely possible, while creating one canonical Product-owned cognition model without silently combining conflicting project interpretations.

## 2. Verified constraints and unknowns

### 2.1 Constraints

1. Product identity comes only from `core.product`; Project association comes from `core.product_project_link`.
2. A Product can be associated with multiple Projects. Association alone does not prove that every PC record in a Project belongs to that Product.
3. A Project may be associated with multiple Products; therefore a Project-only PC record cannot be assigned to a Product by guessing.
4. ProjC facts remain Project-owned. A Product PC migration must not absorb repository modules, technology stacks or technical observations into PC.
5. PC history is append-only and versioned. Object identity, Object Revision, Relationship Revision, Cognition Version, Proposal and Approval history must remain distinguishable.
6. Historical Project-level versions are not automatically equivalent to a Product-wide version. A migration must not claim that records from several Projects were historically one coherent Product snapshot.
7. KB remains an independent source/evidence domain. Migrating a PC reference must not duplicate or re-own KB documents.
8. Existing human approval and publication gates remain mandatory. Migration tooling or AI must not approve or publish imported content.

### 2.2 Unknowns requiring read-only inventory before any execution proposal

- Whether production contains PC objects, revisions, versions, proposals, approvals, documents, sources, evidence and relationships, and their actual counts/statuses.
- Which Projects are currently linked to which Products, including association lifecycle and effective dates.
- Whether any Project has multiple Product links and whether the relevant PC records are Product-specific, shared, or Project-local.
- Whether existing records contain orphaned references, duplicate semantic objects, stale endpoint references or tenant inconsistencies.
- Whether PC document/revision content and content hashes are internally consistent; the pinned source audit reports `git_commit_sha` as always NULL, so PC Git provenance is not available in the current implementation.
- Whether any existing PC records are already consumed by Requirements, retrieval, AI agents, UI, external integrations or reports.
- Whether any existing PC data is synthetic/test data versus owner-confirmed business cognition.

No production data assumptions may be inferred from schema presence or source code alone.

### 2.3 Source-code consumer inventory (static search, pinned source baseline)

A static search of AI-PM source at `1e85c77d75cf145838f1068f3c1850fe07261f3d` confirms that changing the PC owner key is not isolated to the PC write service. The following consumer families must be included in any future cutover matrix:

| Consumer family | Source evidence | Migration impact |
|---|---|---|
| PC object/revision/relationship/evidence/proposal services | `crates/pm-application/src/pc/{object,relationship,evidence,proposal,publish}.rs` | All tenant/project predicates, endpoint validation, CAS, proposal membership and publication transactions require Product-scope redesign |
| Capability projection / AI context | `crates/pm-ai/src/capability_projection.rs`, `crates/pm-ai/src/discovery_context.rs` | Context assembly and project-scoped filters must become Product-aware without leaking across Products |
| Retrieval channels and traversal | `crates/pm-application/src/retrieval/{channels,traversal}.rs` | Query anchors, filtering, traversal and evidence provenance need Product scope |
| KB indexing of PC content | `crates/pm-application/src/kb_service/indexer.rs` | Indexing predicates and re-index/reconciliation semantics must follow Product-owned PC |
| Repository/KB/PC cross-query | `crates/pm-infrastructure/src/repo_kb_pc_query.rs` | Evidence lookup must preserve source Project while resolving target Product PC |
| Identity and analysis report projection | `crates/pm-application/src/identity.rs`, `crates/pm-application/src/analysis_report.rs` | Analysis report → PC revision/object joins and Project-local report boundaries need explicit mapping |
| Reference target validation | `crates/pm-application/src/reference_targets.rs` | Domain target resolution must distinguish Product-owned PC from Project-owned ProjC |
| Visualization and UI-facing projections | `crates/pm-application/src/visualization/resolver.rs`, `crates/pm-ai/src/capability_projection.rs` | Existing project context and visualization ownership assumptions must be updated |
| Tests, E2E and scripts | PC application tests, `scripts/checkpoint1-e2e.sh`, acceptance fixtures | Fixtures, tenant isolation tests, migration idempotency and consumer contract tests must be revised |

This is a source search inventory, not an exhaustive proof that every consumer has been found. Before physical design, run a complete symbol/table/reference search at a newly pinned AI-PM commit and have each owning module reviewed.

### 2.4 Historical runtime evidence — not current production state

The repository contains a dated audit artifact, `docs/audit/four-domain-2026-11-15/00_evidence_baseline.md`, which reported zero rows at that audit snapshot for core formal PC tables (including cognition objects/revisions/versions, proposals, approvals, evidence and relationships), while reporting one `pc.source` row. A separate checkpoint acceptance record documents eight draft PC objects and eight draft revisions in its test/acceptance context.

These are **historical, context-specific observations**. They do not establish current production counts, do not establish that the current runtime database matches the audit database, and do not authorize reading any database now. Any execution proposal must obtain a fresh, separately authorized, environment-identified read-only inventory and distinguish production, staging, development and test data.

### 2.5 Static schema inventory (repository-only)

A static review at the same pinned AI-PM source baseline has now catalogued 18 PC tables and one derived view: two global type dictionaries plus 16 Project-scoped operational tables. The inventory covers object/revision/document, relationship/revision, version/member, proposal/member/approval, conflict/conflict_object, source/evidence and write_operation.

The review identified three design-critical issues:

1. Product ownership migration must re-key the complete PC relational graph, not just cognition objects and revisions.
2. The target model must separate canonical `product_id` ownership from Project-origin provenance. In particular, evidence and PC↔ProjC implementation links may refer to a specific Project even when their subject is Product-owned.
3. PC-01B's table-count statements (17 vs the 18 named tables) require migration-by-migration reconciliation. The taxonomy counts are explained: 18 object types = 14 canonical + 4 snapshot; 20 relationship types = 17 PC-authority + 3 KB-authority. The four snapshot types must be excluded from Product semantics, and KB-owned relations must remain outside PC authority.
4. PCGIT is not wired at the pinned source baseline: PostgreSQL `pc.document_revision.content` is the body authority and `git_commit_sha` is NULL. Historical import must preserve database content/hash and must not invent Git commits.
5. The physical baseline/catalog marks `pc.evidence.object_revision_id` NOT NULL, while PC-01B's logical DDL permits relationship-revision-only Evidence through an XOR. This mismatch must be resolved before physical target design; do not assume both evidence subject branches are supported today.

See [PC-PROD Static Schema Inventory V1](../audit/PC-PROD-STATIC-SCHEMA-INVENTORY-V1.md) for the table-by-table treatment, invariant inventory and discrepancy register. This remains static evidence only; no runtime database was accessed.

### 2.6 PC body authority and migration baseline

The pinned AI-PM source identifies `migrations/0001_baseline.sql` as a 2026-11-09 squash snapshot of the old migration chain 0001–0065; the post-squash chain restarts at 0002. The old PC formal-model migration was absorbed into that baseline, and its fresh-schema DDL assertions remain in `crates/pm-infrastructure/tests/migration_0064.rs`.

The PC body-authority audit is also material: at the pinned source baseline, `pc.document_revision.content` in PostgreSQL is authoritative, `git_commit_sha` is always NULL, and PCGIT is not wired. Consequently, legacy PC migration must preserve the exact PostgreSQL body/revision content and hash. It must not assume a PC Git repository or synthesize historical commit provenance. See the [static schema inventory](../audit/PC-PROD-STATIC-SCHEMA-INVENTORY-V1.md).

Detailed physical dependency and table treatment: [PC-PROD Table Migration Mapping V1](../audit/PC-PROD-TABLE-MIGRATION-MAPPING-V1.md). It records the 18-table disposition, 79-FK dependency graph, unique constraints, trigger invariants and proposed target build order.

Source consumer impact: [PC-PROD Consumer Impact Inventory V1](../audit/PC-PROD-CONSUMER-IMPACT-INVENTORY-V1.md). It identifies the Project-bound service, retrieval, AI-context, visibility and event-contract paths that must be Product-aware.

Cross-domain request and reference resolution: [PC-PROD Context and Reference Contract V1](PC-PROD-CONTEXT-AND-REFERENCE-CONTRACT-V1.md). It proposes explicit Product context, split PC/ProjC target resolution, independent Product/Project visibility and Product-addressed events.

## 3. Migration strategy alternatives

| Strategy | Description | Advantages | Risks / costs | Assessment |
|---|---|---|---|---|
| A. Preserve legacy, clean Product start | Leave all Project-scoped PC history untouched; create new Product PC with no imported history | Lowest data risk; honors current baseline | Re-author important cognition; historical context remains fragmented | Safe fallback |
| B. Controlled in-place conversion | Re-key existing PC records from `project_id` to `product_id` | Less duplicate storage; can preserve identities | Ambiguous multi-Product ownership; high FK and version semantics risk; hard rollback | Not recommended |
| C. Staged import into new Product PC with provenance | Keep legacy PC immutable/read-only; create new Product-scoped records as explicitly marked imported candidates, retaining source Project/object/revision/version provenance; human reconcile and publish | Preserves legacy source; avoids destructive rewrite; supports conflict resolution and audit | Requires mapping, duplicate resolution, review workload and a temporary dual-read/reference period | **Recommended for detailed design** |

### 3.1 Recommended direction: staged, provenance-preserving import

Use Strategy C as the planning baseline, subject to detailed design and Owner approval. Do not mutate the source Project-scoped PC rows or their Git history. Create new Product-scoped identities and revisions in the target model only after mapping and conflict decisions have been approved.

The target import must preserve provenance at field/claim level where feasible, not merely store a single source Project pointer. Imported content starts as an untrusted migration candidate; it is not automatically formal Product cognition.

If a record cannot be assigned unambiguously to one Product, leave it unmigrated and report it for human disposition. Do not duplicate it into every linked Product.

## 4. Ownership mapping and classification

Every source object must receive exactly one disposition:

- `product_candidate`: clear evidence that it expresses Product-level meaning for exactly one Product.
- `project_local`: describes a Project's own plan, implementation, architecture or repository context; retain in its owning Project domain (usually ProjC or the relevant Project domain).
- `shared_candidate`: potentially applies to more than one Product; requires explicit Product-by-Product human decisions and separate target identities if approved.
- `unassigned`: no reliable Product association or evidence; preserve in legacy and do not import.
- `excluded`: test, duplicate, invalid, superseded or out-of-scope content; retain an auditable exclusion reason.

### 4.1 Product assignment rules

A source record may be assigned to a Product only when all applicable conditions hold:

1. Its source Project has an active or historically valid Product–Project association at the relevant time, or an explicit human-approved mapping exists.
2. The record's semantic content describes the Product rather than merely the Project.
3. No conflicting Product assignment is implied by another link or by the record's evidence.
4. Its tenant matches the target Product tenant.
5. The source identity and revision chain are internally consistent.

A current Product–Project link must not be projected backwards as proof that the Product owned every historical PC record in that Project at the time the record was created.

### 4.2 Object type classification

Use the Product-scoped taxonomy proposed in the Product-scoped PC Data Model. In particular:

- Product Vision, Business Domain, Business Capability, Product Feature Module, Feature, Actor, Scenario, Business Process, Business Rule and Product Decision are Product candidates when their content is truly Product-semantic.
- `page`, `interaction` and `domain_object` require semantic review. Customer-facing Product UX/business concepts may qualify; internal project tooling, code-level UI behavior, database tables and programming-language structs do not automatically qualify.
- Repository Module, Technology Stack, repository facts and implementation observations remain ProjC-owned. They may become evidence or endpoints of a governed PC↔ProjC relationship, not migrated PC objects.

## 5. Identity, revision and version preservation

### 5.1 Stable identities

Do not reuse a legacy Project-scoped object ID as the new Product-scoped object ID by default. The target should receive a new Product-owned identity and store an immutable migration-origin mapping:

- source domain and source table/type
- source tenant ID and source Project ID
- source object ID and stable object key
- source revision IDs and revision numbers
- source cognition version IDs and version numbers
- source PC document key/path, document/revision IDs and content hash; source Git SHA only if a populated evidence anchor actually exists (the current PC write path leaves `git_commit_sha` NULL)
- target Product ID and target object ID
- migration batch ID, mapping decision, reviewer and decision timestamp

The exact physical representation belongs to the later schema design. The mapping must be unique and auditable.

### 5.2 Revisions

For every imported revision, preserve the original source revision identity and ordering as provenance. Do not rewrite historical timestamps or claim the imported target revision was authored at the original time. The target revision should record an import event/time and point to the source revision.

Where the target's content differs after normalization, record both source content hash and target content hash plus a deterministic transformation version. Any semantic edit becomes a new target revision, not a rewrite of the imported source snapshot.

### 5.3 Cognition Versions

Do not combine several Project cognition versions into one purported historical Product version. A target Product version assembled from imported candidates is a **newly curated Product snapshot**, created at the actual approval/publication time. It may cite several legacy Project versions as sources, but must not backdate or impersonate them.

### 5.4 Proposals and approvals

Legacy proposal/approval records remain immutable source history. They do not automatically count as Product-level approvals because their authority and scope were Project-scoped. Target Product publication requires a new Product-scoped proposal and eligible human approval under the newly approved Product authorization model.

## 6. Relationship and evidence migration

1. Migrate a PC↔PC relationship only when both endpoints are accepted into the same target Product and the relationship meaning remains valid.
2. Preserve relationship identity/revision provenance and original endpoint IDs.
3. If only one endpoint is imported, retain the relationship as an unresolved migration candidate; do not publish a dangling edge.
4. PC↔ProjC implementation relationships must reference the actual Project-owned ProjC endpoint and retain ProjC as the authority for the implementation assertion.
5. Evidence from a repository must retain Project, repository, commit and locator provenance. A commit reference is evidence, not proof of Product ownership.
6. KB evidence remains KB-owned and is referenced through stable KB identifiers/revisions. Do not copy KB body content into PC as a substitute for a KB reference.
7. A relationship whose endpoints map to different Products is excluded from ordinary Product-internal relationships unless a separately governed cross-Product relationship type is approved.

## 7. Conflict resolution and human review

The migration must never silently merge two source objects because their names or text are similar.

For each Product candidate, perform:

1. Exact identity and provenance checks.
2. Semantic duplicate detection (candidate generation only; AI cannot decide).
3. Contradiction detection across source Projects and revisions.
4. Dependency and relationship endpoint closure checks.
5. Evidence freshness and source validity checks.
6. Human decision: accept as one Product concept, keep separate concepts, rewrite as a new concept with explicit lineage, or reject/exclude.

For high-impact objects (Product Vision, Business Domain, Business Capability, Product Feature Module, Business Rule and Product Decision), require explicit Product authority approval. Lower-risk objects still require the publication gate defined by the Product governance policy. No AI self-approval.

## 8. Proposed migration phases

| Phase | Work | Output / exit gate | Execution status |
|---|---|---|---|
| M0 — Policy reconciliation | Explicitly supersede or retain PC-01A §6.7; approve target strategy, authority and no-auto-publication rules | Owner decision record | **Not approved** |
| M1 — Read-only inventory design/run | Define exact queries, scope, privacy, consistency snapshot and evidence capture; after separate authorization, run read-only inventory | Signed source inventory and data-quality report | **Not started; no access authorized here** |
| M2 — Mapping and classification | Map Projects to Products; classify objects, revisions, versions, documents, relations and evidence | Reviewed mapping ledger; unresolved set | **Not started** |
| M3 — Conflict and target design | Resolve duplicates/conflicts; finalize source-to-target identity mapping and transformation rules | Approved mapping specification and physical/API design | **Not started** |
| M4 — Dry-run import | Run deterministic import in isolated non-production environment using a frozen snapshot | Dry-run report, reconciliation metrics, rollback proof | **Not started** |
| M5 — Human review and publication | Product authorities review candidate objects and proposals; publish only through normal PC gates | Approved Product cognition versions | **Not started** |
| M6 — Consumer cutover | Migrate consumers to Product-scoped reads; maintain explicit legacy references during a bounded transition | Consumer acceptance and cutover sign-off | **Not started** |
| M7 — Legacy retirement decision | Decide whether legacy PC remains read-only archival or is retired after retention review | Separate Owner decision | **Not started** |

No phase is authorized by this document. M1 itself requires a separate read-only inventory authorization. M4–M7 require explicit execution approvals.

## 9. Safety, rollback and integrity requirements

Before any future dry run or execution, the implementation plan must provide:

- Immutable, verified backup of source PostgreSQL state, including exact PC document/revision content and hashes. Preserve any separately verified Git evidence references, but do not assume PC-owned Git history exists (PCGIT is not wired at the pinned baseline).
- Frozen source snapshot and deterministic migration batch identifier.
- Idempotent import operations with resumability and duplicate-run protection.
- No source-row updates/deletes and no source Git history rewrite.
- Target isolation and tenant-scoped composite integrity constraints.
- Full dry-run report before any production write.
- Reconciliation counts by table/type/status/tenant/Project/Product.
- Hash verification for every imported document/revision.
- Referential closure verification for relationships, version members, proposals and evidence.
- Retrieval parity and consumer regression tests.
- Rollback plan that removes or quarantines only target import artifacts and never rewrites source history.
- Audit trail of every mapping, exception, reviewer and approval.
- Explicit stop conditions for ambiguity, tenant mismatch, missing source document/revision content, hash mismatch, or missing externally referenced Git objects where a populated Git evidence anchor exists, orphan endpoints, unexpected count drift or unapproved target writes.

## 10. Acceptance criteria for the migration design

The design is ready for Owner review only when:

1. The current physical schema and every PC-related consumer have been inventoried from a pinned source baseline, including reconciliation of known schema/design mismatches such as Evidence subject nullability.
2. The production data inventory method is defined separately from execution authorization.
3. Project-to-Product mapping rules cover many-to-many associations and historical link validity.
4. Every PC object type has an explicit disposition rule.
5. Stable identity, revision, version, relationship, evidence and document provenance are preserved.
6. Product-wide versions are not fabricated from Project-level snapshots.
7. Conflict detection and human adjudication workflows are specified.
8. Product authorization and approval quorum are decided.
9. Import is deterministic, idempotent, testable and reversible without source mutation.
10. A consumer cutover and legacy retention plan is complete.
11. PC-01A §6.7 is explicitly superseded by an Owner decision before any migration execution.
12. Separate implementation and execution tasks are approved.

## 11. Owner decisions required later

| ID | Decision | Current recommendation | Status |
|---|---|---|---|
| PC-PROD-13A | Whether to supersede PC-01A §6.7 for a controlled historical import | Permit only a staged, provenance-preserving import after detailed approval | **Pending Owner approval** |
| PC-PROD-13B | Target migration strategy | Strategy C; immutable legacy source + Product-scoped imported candidates | **Recommended, not approved** |
| PC-PROD-13C | Unassigned/shared records | Keep unmigrated until explicit Product-by-Product human mapping | **Recommended** |
| PC-PROD-13D | Product version construction | New curated Product version; never synthesize historical Product snapshots | **Recommended** |
| PC-PROD-13E | Legacy retention | Keep legacy records read-only until consumer cutover and retention review | **Recommended** |
| PC-PROD-14 | Product approval authority and legacy Q-PC-08 reconciliation | Active Product Member authority proposed; Project Lead does not inherit Product approval rights | **Pending Owner decision** |

## 12. Explicit non-authorization

This plan does not authorize:

- Production or development database access or inventory execution.
- Any SQL migration, DDL, DML, backfill, conversion or import.
- Any dual-write, compatibility API, view or deployment.
- Any change to AI-PM code, API, retrieval or authorization.
- Any Product–Project link change.
- Any Product cognition approval or publication.
- Any modification or deletion of legacy PC data or Git history.
- Any cutover, release or deployment.

The next safe work item is to complete the logical mapping and consumer inventory **from source code and schema only**, then present a separate request for read-only runtime inventory authorization. No migration execution should begin until PC-PROD-13A and the detailed migration design are explicitly approved by the Owner.
