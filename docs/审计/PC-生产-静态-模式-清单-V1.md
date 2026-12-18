# PC-PROD Static Schema Inventory V1

- Status: **Static source/schema audit — design input only**
- Version: V1.0
- Prepared: 2026-12-08
- Target architecture: Product-scoped PC (`product_id`); ProjC remains Project-scoped (`project_id`)
- AI-PM source baseline: `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Parent: [PC-PROD Legacy Migration Plan V1](../designs/PC-PROD-LEGACY-MIGRATION-PLAN-V1.md)
- Related: [Product-scoped PC Data Model V1](../designs/PRODUCT-SCOPED-PC-DATA-MODEL-V1.md)

> **Authorization boundary:** This is a static review of repository migrations, design DDL, source references and dated audit artifacts only. No database was queried. It authorizes no runtime inventory, export, DDL/DML, backfill, migration, dual-write, deployment, publication or cutover. PC-01A §6.7 remains effective until separately superseded by the Owner.

Related detailed mapping: [PC-PROD Table Migration Mapping V1](PC-PROD-TABLE-MIGRATION-MAPPING-V1.md) — per-table disposition, all 39 PC-internal FK edges, external FK families, and target constraint/trigger requirements.

## 1. Executive findings

1. The Project-to-Product scope transition is a **whole-domain ownership migration**, not a `project_id` → `product_id` column rename.
2. The PC schema inventory represented by the pinned source/audit artifacts contains **18 tables and one derived view**. PC-01B V1.2 also contains older count statements ("15 → 17" / "17 new tables") that do not reconcile with the 18 named tables in its inventory matrix and the dated database inventory. Resolve this discrepancy against the complete migration chain before physical DDL is approved.
3. The inventory consists of **two platform-level type dictionaries and 16 tenant-owned operational tables**. The operational tables are Project-scoped in the current model; the dictionaries are global.
4. Product scoping must cover identity, revision, relationship, version/member, proposal/member, approval, conflict scope, document body, source/evidence and idempotency ledger together.
5. `project_id` must not simply disappear from every record. It remains important as **origin/implementation provenance** for evidence and cross-domain links produced by a particular Project. It must be distinguished from the canonical owner key.
6. The taxonomy counts are reconcilable: 18 object-type rows = 14 canonical semantic types + 4 retained snapshot types; 20 relationship-type rows = 17 PC-authority types + 3 KB-authority types. These are not count mismatches, but the Product/ProjC/KB authority split must be preserved.
7. Historical migration cannot safely assign every Project-scoped record to every Product linked to that Project. Assignment requires semantic ownership evidence and a time-aware Product–Project association review.

## 2. Static source basis and evidence quality

Reviewed at AI-PM commit `1e85c77d75cf145838f1068f3c1850fe07261f3d`:

- `migrations/0001_baseline.sql` — terminal schema snapshot produced by the 2026-11-09 squash of the old migration chain 0001–0065 (schema/data dump equivalence was recorded as zero diff); the post-squash migration chain starts again at 0002.
- `docs/reference/ai-pm-migration-ledger.md` — authority for the squash boundary and post-baseline migration numbering.
- `migrations/0007_relationship_owner_domain_seeds.sql` — post-baseline addition of `owner_domain` to `pc.relationship_type`, constrained to `pc|kb`.
- `migrations/0009_pc_revision_fts.sql` — post-baseline derived PostgreSQL full-text search column/index and document-revision guard replacement.
- `migrations/0029_cognition_revision_no_unique.sql`, `0031_proposal_expire_columns.sql`, `0032_write_operation_request_fingerprint.sql`, `0033_pc_propose_identity_command.sql`, `0034_proposal_transition_guard.sql` — post-baseline PC constraint/state/ledger evolution.
- `docs/acceptance/kp1-pc01b-acceptance-record-v1.md` and `crates/pm-infrastructure/tests/migration_0064.rs` — evidence that the historical PC formal-model migration was absorbed into the baseline and its DDL assertions remain in tests.
- `docs/architecture/product-cognition/pc-01b/` — PC-01B V1.2 logical DDL, isolation matrix, lifecycle, append-only and publication constraints.
- `docs/audit/kb-analysis-pc-2026-11-15/01_database_inventory.md` and `04_pc_domain_audit.md` — dated schema/runtime audit evidence.
- `docs/audit/four-domain-2026-11-15/00_evidence_baseline.md` — dated row-count evidence.
- Static code search across PC application services and consumers.

### 2.1 Post-squash PC DDL changes found

| Migration | Verified change | Product-scope impact |
|---|---|---|
| `0007_relationship_owner_domain_seeds.sql` | Adds `owner_domain` (`pc|kb`) and eight relation seeds; the resulting 20-entry catalogue is 17 PC-authority + 3 KB-authority types | Preserve authority ownership; do not import KB-owned relation types into Product PC |
| `0009_pc_revision_fts.sql` | Adds `pc.document_revision.search_tsv`, GIN index and a trigger that permits derived FTS updates while keeping body columns immutable | Rebuild this derived index after Product-scope cutover |
| `0029_cognition_revision_no_unique.sql` | Adds `(object_id, revision_no)` uniqueness for PC and ProjC cognition revisions | Re-key the PC uniqueness constraint by Product while retaining object-local revision numbering |
| `0031_proposal_expire_columns.sql` | Adds `expired_at` and `expired_reason` to PC/ProjC proposals | Preserve historical proposal terminal facts |
| `0032_write_operation_request_fingerprint.sql` | Adds `request_fingerprint` and expands the write-operation command CHECK | Product-scope idempotency ledger must retain request fingerprint and command compatibility semantics |
| `0033_pc_propose_identity_command.sql` | Adds `pc_propose_identity` to the PC write-operation command CHECK | Preserve identity-bootstrap idempotency semantics if the command remains in target design |
| `0034_proposal_transition_guard.sql` | Adds database trigger/function enforcing the PC proposal transition allowlist | Recreate the state guard under Product ownership; do not weaken transitions during import |

The old PC formal-model migration (`0064_pc_formal_model.sql`) is not a current incremental migration file: its schema was absorbed into the 2026-11-09 `0001_baseline.sql` squash. `migration_0064.rs` remains as fresh-schema DDL assertions, not as an active migration-chain step.

**Evidence distinction:** `0001_baseline.sql` is a squashed terminal snapshot of the pre-2026-11-09 chain, not the old incremental `0001` migration. The effective schema at the pinned source baseline is that snapshot plus post-squash migrations in the current chain. DDL documents and dated audit files describe design/schema history and a specific past environment/time; they do not establish current production row counts or current runtime state.

## 3. Table inventory and target treatment

### 3.1 Platform-level dictionaries (2)

| Current table | Current scope | Product-scope treatment |
|---|---|---|
| `pc.object_type` | Platform/global; no tenant or project owner | Remain global. The 18 rows are 14 canonical semantic types plus four retained `snapshot` types (`repository`, `tech_stack`, `delivery_activity`, `module`). The four snapshot types are Project/repository facts and must not be promoted into Product PC. |
| `pc.relationship_type` | Platform/global; includes `owner_domain` classification | Remain global only for genuinely global relation semantics. The 20 rows comprise 17 PC-authority and 3 KB-authority relation types (`owner_domain` distinguishes `pc|kb`). Project implementation relations remain ProjC-authoritative and must not be moved into the PC registry. |

### 3.2 PC identity, revision and body (4)

| Current table | Current owner key | Target design implication |
|---|---|---|
| `pc.cognition_object` | `tenant_id, project_id` | Add canonical `product_id`; re-key stable identity, object-key uniqueness, current-revision and supersession references by Product. Product Profile/Vision singleton uniqueness becomes Product-wide. |
| `pc.cognition_revision` | `tenant_id, project_id, object_id` | Add `product_id`; preserve append-only revision chain and content hash; re-key object and document composite FKs by Product. |
| `pc.document` | `tenant_id, project_id` | PC-owned body identity becomes Product-scoped. Preserve document key/path identity and map each source document explicitly. |
| `pc.document_revision` | `tenant_id, project_id, document_id` | Product-scope revision history. At the pinned source baseline, `content` in PostgreSQL is the actual body authority and `git_commit_sha` is recorded as always NULL (PCGIT is not wired); preserve exact content and content hash, do not invent Git provenance. Search vectors/FTS are derived and should be rebuilt. |

### 3.3 Relationships and version snapshots (4)

| Current table | Current owner key | Target design implication |
|---|---|---|
| `pc.relationship` | `tenant_id, project_id` | Product-scope PC-owned relationship identity. Keep Project-scoped ProjC endpoints as explicit external references; do not re-own ProjC facts. |
| `pc.relationship_revision` | `tenant_id, project_id, relationship_id` | Product-scope immutable relationship history. Preserve endpoint identity and endpoint revision snapshots, including external Project provenance. |
| `pc.cognition_version` | `tenant_id, project_id` | Product-wide version sequence and predecessor chain. Do not merge historical Project versions into a fabricated Product version. |
| `pc.version_member` | `tenant_id, project_id, version_id` | Product-scope member set; preserve object/relationship XOR, composite endpoint FKs, immutable membership and endpoint-closure validation. |

### 3.4 Governance and conflict (5)

| Current table | Current owner key | Target design implication |
|---|---|---|
| `pc.proposal` | `tenant_id, project_id` | Product-scoped proposal and expected-version CAS. Legacy approvals cannot be treated as Product approvals. |
| `pc.proposal_member` | `tenant_id, project_id, proposal_id` | Product-scoped target/member FKs; preserve exact change-kind and target revision semantics. |
| `pc.approval` | `tenant_id, project_id, proposal_id` | Product-scoped immutable approval fact. Re-evaluate authorized approver identity under Product authority; do not inherit Project Lead permissions automatically. |
| `pc.conflict` | `tenant_id, project_id` | Product-scoped semantic conflict. Preserve detection origin and source Project provenance. |
| `pc.conflict_object` | `tenant_id, project_id, conflict_id` | Product-scoped frozen target set; preserve object/relationship XOR and composite FK closure. |

### 3.5 Provenance and write ledger (3)

| Current table | Current owner key | Target design implication |
|---|---|---|
| `pc.source` | `tenant_id, project_id` | Source registration belongs to Product PC when it supports Product cognition, but its origin may remain a Project, KB, requirement or external domain. Separate Product owner from source-origin Project. |
| `pc.evidence` | `tenant_id, project_id` | Evidence attached to Product revisions needs Product scope plus explicit origin metadata (e.g. source Project, repository, commit, test run). Preserve evidence hash and verification state; verification is not formal Product approval. |
| `pc.write_operation` | `tenant_id, project_id, operation_id` | Idempotency ledger becomes Product-scoped. Preserve operation IDs, command, expected hash, commit SHA, output references and recovery state. |

### 3.6 Derived view (1)

- `pc.v_revision_versioned` derives whether a revision is present in a published version. Rebuild it against Product-scoped keys; it is not an independent migration source.

### 3.7 Physical-schema mismatch: evidence subject nullability

The PC-01B logical DDL declares both `object_revision_id` and `relationship_revision_id` nullable, with an XOR CHECK so Evidence may attach to either kind of revision. However, the squashed physical baseline and the dated `inv_columns.tsv` both report `pc.evidence.object_revision_id` as **NOT NULL**, while `relationship_revision_id` is nullable. The XOR CHECK therefore makes relationship-only Evidence impossible in that physical schema, despite the logical design and service shape exposing that branch.

This is a schema/design mismatch, not a runtime-data claim. Before Product physical DDL is approved, decide whether relationship-revision Evidence is a required supported capability. If yes, target schema must explicitly allow the intended XOR shape and tests must prove both branches; if no, narrow the logical contract and service API. Do not assume the old physical database already supports the full logical contract.

## 4. Current relational invariants that must survive

The PC-01B V1.2 model relies on composite ownership keys rather than application filters alone. The physical design review must preserve the invariant pattern while changing its owner dimension:

1. Current owner pair `(tenant_id, project_id)` references `core.project(tenant_id,id)`; PC rows expose `UNIQUE(tenant_id,project_id,id)` so same-scope composite FKs enforce isolation.
2. Product target should use `(tenant_id, product_id)` → `core.product(tenant_id,id)`, plus `UNIQUE(tenant_id,product_id,id)` on Product-owned entities.
3. Object current-revision and supersession pointers must remain same-Product references.
4. Cognition Revision must point to an Object and a Document Revision belonging to the same Product and same Document.
5. Relationship internal endpoints and endpoint revisions must be same-Product; external ProjC endpoints must be validated against Project/ProjC authority and retain source Project identity.
6. Version members must point to same-Product object/relationship revisions; preserve XOR and deferred endpoint-closure validation.
7. Proposal members and approvals must be anchored to same-Product proposal/revision/version state.
8. Conflict freeze targets must be same-Product PC objects/relationships.
9. Source/evidence references to KB or other domains remain service-boundary references (domain/type/id/revision); do not introduce cross-service foreign keys.
10. Append-only and immutable history protections remain in force for revisions, versions, members, approvals, sources and evidence as applicable.

A Product-scope implementation must not weaken these guarantees to make migration easier.

## 5. Important ownership distinction: owner Product vs origin Project

The current `project_id` performs more than one conceptual job because it is also the only PC owner scope. The target model must split those semantics:

- **Owner Product**: which Product's canonical meaning this PC object/revision/proposal/version belongs to.
- **Origin Project**: which Project, repository or execution environment produced a particular observation, source or evidence item.
- **Implementation Project**: which Project's ProjC records substantiate that a Product capability/module is implemented.

Recommended design direction (not approved physical schema):

- Product-owned PC roots carry `product_id`.
- Evidence/source rows may additionally carry nullable `origin_project_id` where provenance is Project-specific.
- PC↔ProjC relationships retain explicit external Project/ProjC identifiers and revision anchors.
- A Project being linked to a Product is not sufficient evidence to populate `origin_project_id` or assign all its historical PC objects to that Product.
- If one legacy source object was shared across several Products, create a human-reviewed shared-content disposition; do not duplicate it automatically.

## 6. Migration-sensitive type and semantic differences

### 6.1 Object taxonomy

PC-01B §3.3 defines 14 canonical semantic object types: `product_profile`, `product_vision`, `business_domain`, `business_capability`, `feature_module`, `feature`, `actor`, `scenario`, `business_process`, `page`, `interaction`, `domain_object`, `business_rule`, `product_decision`.

The dated 2026-11-15 inventory's 18 rows are explained by the KP-1 acceptance record: the 14 canonical types plus four retained `layer='snapshot'` types (`repository`, `tech_stack`, `delivery_activity`, `module`). The latter exist to support repository-analysis snapshots and are not Product semantics. They must be classified as Project/ProjC-owned or retired from the Product-scoped PC registry; do not copy them into Product PC simply because they are in the current dictionary.

### 6.2 Relationship taxonomy

PC-01B's 17 PC-authority relation types plus three KB-authority relation types explain the 20 rows in the dated inventory. Migration 0007 introduced `owner_domain` to make this authority distinction explicit (`pc` or `kb`). The Product-scoped PC target must retain only PC-authority relations; KB-authority relations remain KB-owned, while ProjC implementation relations remain ProjC-owned. Do not migrate a relation solely because both endpoints can be represented as UUIDs.

## 7. Known source/documentation discrepancies and follow-up

| ID | Finding | Why it matters | Required resolution |
|---|---|---|---|
| SCHEMA-01 | PC-01B overview says "15 → 17" tables and §14.2 says 17 new tables, while the named inventory and dated audit enumerate 18 PC tables | Physical table count and migration completeness could be understated | Reconcile all PC CREATE/ALTER/VIEW statements across the full migration chain and update the canonical inventory |
| SCHEMA-03 | `project_id` currently represents PC ownership, but some evidence/relationship facts are inherently Project-originated | Blind replacement would erase provenance or cause false Product ownership | Split owner Product and origin/implementation Project in the logical and physical model |
| SCHEMA-04 | The 2026-11-09 `0001_baseline.sql` is a squashed terminal snapshot, followed by a new post-squash migration chain from 0002 | Reading only the old migration numbers or treating the baseline as the entire current schema can miss post-squash changes | Reconstruct effective schema as baseline plus all post-squash migrations and compare with PC-01B and dated catalog artifacts |
| SCHEMA-05 | Product–Project links are many-to-many and withdrawable/relinkable | Current link does not prove historical ownership at the time a PC record was created | Require time-aware link evidence and semantic owner review for every assignment |
| SCHEMA-06 | PCGIT is not implemented at the pinned source baseline: `pc.document_revision.content` is PostgreSQL-authoritative and `git_commit_sha` is always NULL | A migration cannot assume Git commit provenance or use a nonexistent PC Git history as the source of truth | Preserve database content/hash as source evidence; mark Git provenance unavailable unless a concrete populated anchor is found in the separately authorized inventory |
| SCHEMA-07 | `pc.evidence.object_revision_id` is NOT NULL in the physical baseline/catalog, while PC-01B's logical DDL declares it nullable for an object-revision XOR relationship-revision subject | Relationship-revision-only Evidence cannot be inserted under the physical schema despite the logical/service contract | Resolve whether relationship Evidence is a required capability; align target DDL, service validation and tests before migration design is frozen |

### 7.1 PC body authority and PCGIT status

The 2026-11-15 storage-authority audit and KP-1 acceptance record explicitly state that `pc.document_revision.content` is the current PC body authority; `git_commit_sha` remains NULL and the PCGIT write path is not connected. The `pc.write_operation` schema includes commit-oriented commands/state fields, but the audited implementation uses it for publication idempotency and does not reach `git_committed`. Therefore:

- The legacy source of truth for PC Markdown is PostgreSQL content plus its recorded `content_hash`, not a PC Git repository.
- The migration backup requirement must include the exact PostgreSQL PC body/revision state. Do not require or assume a PC Git repository as a source artifact.
- A source Git SHA may be retained only where a concrete, populated source/evidence reference exists; otherwise record the provenance field as unavailable, not fabricated.
- Product-scoped PC may later implement Git authority as a separate design/implementation decision; it must not be backdated into imported legacy history.

## 8. Proposed next design steps (no runtime access)

1. Build a migration-by-migration PC DDL ledger from the pinned AI-PM source: every CREATE TABLE, ALTER TABLE, index, FK, CHECK, trigger, function, view and seed insert.
2. Compare the final static migration model against PC-01B V1.2 and the dated catalog inventory; record every mismatch.
3. Enumerate all object and relationship type keys from migrations and code constants, then classify Product / ProjC / KB / deprecated / manual.
4. Build a dependency graph for all PC FKs and triggers, identifying every owner-key composite that must become Product-scoped.
5. Extend the source-consumer inventory with table/column-level query references and API/DTO boundaries.
6. Design source-to-target mapping and provenance ledger only after steps 1–5 are complete.
7. Prepare a read-only runtime inventory request as a separate artifact, but do not execute it without separate Owner authorization.

## 9. Explicit non-authorization

This audit does not authorize:
- connecting to any database or executing read-only SQL;
- exporting or copying runtime data;
- schema DDL/DML, migration, backfill, repair or data deletion;
- dual-write, compatibility deployment, consumer cutover or release;
- changes to AI-PM source code, Git history or production PC/KB/ProjC data;
- Product publication or approval of imported cognition.

PC-PROD-13 option B reopens design only. PC-01A §6.7 remains effective pending a separate Owner decision.
