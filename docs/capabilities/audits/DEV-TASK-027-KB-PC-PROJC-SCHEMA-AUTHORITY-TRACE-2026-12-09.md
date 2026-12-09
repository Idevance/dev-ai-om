# DEV-TASK-027 KB / PC / ProjC Schema Integrity and Authority Trace

- Task: [DEV-TASK-027](../../dev/tasks/DEV-TASK-027-domain-object-audit.md)
- Observation date: 2026-12-09
- Source baseline: [Idevance/ai-pm 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Scope: KB, PC and ProjC schema constraints, DB guards, application write paths, lifecycle/authority and canonical-content alignment.
- Status: **Bounded source reconciliation completed; API-wide, adversarial and operational verification remains open.**
- Change scope: documentation only in dev-ai-om; no AI-PM source, migration, DB, PR or runtime changes.

## 1. Executive findings

1. **The older ProjC “zero PK / zero FK” statement is stale for this source baseline.** Migrations 0030, 0035, 0036 and 0037 add revision/version immutability, 18 primary keys, business/reference unique constraints and 79 foreign keys. The current test inventory explicitly expects 18 PKs and 19 UNIQUE constraints. ProjC must not be described as still having zero PK/FK.
2. **PC and ProjC are structurally close, but not identical by accident.** The ProjC trigger inventory is compared against PC by projc_mirror_guards.rs; four PC-only relationship guards are explicitly registered as D-3 exceptions, not untracked omissions. The code comments say not to add them until relationship revision mutation/append paths are opened.
3. **KB Source is already tenant/Team-level and many-to-many associated to Projects.** KB Document and Memory remain project-bound in the current schema, which is a known gap against the approved Team-owned reusable-asset target.
4. **KB, PC and ProjC content bodies are still persisted in PostgreSQL.** This is a known implementation-to-target gap: Markdown + Git is the intended sole content authority; PostgreSQL must remain auxiliary projection/state/index infrastructure.
5. **Some KB cross-row scope invariants are application-enforced rather than fully composite-FK-enforced.** Examples include DocumentRevision tenant binding to Document, MemoryRef project binding to its Memory revision, and derived index row scope. Current service paths validate their context, but direct SQL does not receive the same full structural guarantee.
6. **The migration ledger and task's former migration-count statement need reconciliation.** The source contains a squashed 0001_baseline.sql and post-baseline migration files including 0025_projc_domain_bootstrap.sql and 0037_projc_foreign_keys.sql; the migration ledger's current-directory table only enumerates through 0022, while the old task text says “62 migrations 0001–0062”. Neither old statement is an accurate current migration-directory inventory. Use the exact source tree and sqlx::migrate! input as authority, then reconcile the ledger.

## 2. KB schema / ownership / write-path matrix

| Object | Persistence / DB protection | Application write and authority | Finding |
|---|---|---|---|
| kb.source | Tenant-scoped identity; XOR uri/inline_content; content hash and source-kind/size/title checks; unique (tenant_id,content_hash); registered-principal FK; immutable trigger | kb_service::source::register_source normalizes content, deduplicates within tenant, and appends a kb.source_project association in the same transaction | Correct tenant-level Source pool with many-Project associations. URI content is not fetched/rehashed at registration; that is a separate ingestion-stage limitation. |
| kb.source_project | PK (source_id,project_id); composite (tenant_id,source_id) FK to Source; (tenant_id,project_id) FK to Project; linked_by principal FK | Registration appends a project association; reads filter through the association | Project association is visibility/context, not ownership transfer. Association alone must not become a KB permission grant. |
| kb.document | PK; unique (tenant_id,project_id,doc_key); tenant+project FK; doc-key/type CHECK | Ingest path scopes lookup/create by tenant + project + doc_key | Current row is project-bound, not reusable Team-level Document. |
| kb.document_revision | PK; unique (document_id,revision_no); document FK is by document_id only; revision/status/analysis-mode checks; confirm consistency CHECK; confirmed_by principal FK; source-ref/checksum fields | Ingest creates draft content; confirm_revision requires interactive human context, human principal and project membership, validates revision/document/tenant/project by JOIN, rechecks docproc artifact checksum, then atomically publishes + audits + emits outbox | Strong human publication gate and content/status DB guard, but tenant/project binding to parent Document is application-checked rather than a composite FK. Body is stored in PostgreSQL; Git-canonical write-back is not established by this path. |
| kb.memory | PK; tenant+project FK; creator principal FK | propose_create creates project-scoped identity + first pending revision | Project-bound, not Team-owned reusable Memory. |
| kb.memory_revision | PK; unique (memory_id,revision_no); tenant+memory FK; tenant+base-revision FK; status/action/version/content checks; guard_memory_revision rejects DELETE, requires PENDING_REVIEW on INSERT, freezes content, makes review decision final, and allows only defined version transitions | propose_create/propose_change append pending candidates; review requires human principal, locks the Memory, checks pending revision and base/current revision CAS, supersedes prior current, assigns version, audits and emits approval event | Substantive human-gated Memory lifecycle, not a Task/Delivery status authority. Body remains in PostgreSQL; auto-extraction from source/document to Memory remains incomplete. |
| kb.memory_ref | PK; immutable trigger; ref-role and revision-missing CHECK; unique revision+role+target identity; FK (tenant_id,revision_id) to MemoryRevision; separate (tenant_id,project_id) FK to Project | Memory service validates KB source association and non-KB target existence/tenant before insert; Memory lock verifies the supplied Memory belongs to the current project | DB does not bind memory_ref.project_id to the project owning the referenced Memory revision (MemoryRevision has no project_id); same-project correctness depends on service transaction and caller path. |
| kb.document_section_index / kb.document_index_state | PK, provider/revision uniqueness and status/section CHECKs; no FKs to Document/Revision/Project | Indexer rebuilds section rows and state in one transaction; retrieval treats them as rebuildable derived indexes | Correctly classified as derived/rebuildable, not KB body authority. Without FKs, orphan/scope consistency depends on indexer and rebuild/cleanup discipline. |

### KB-specific implications

- The Source → Project relation is implemented; Source → Document provenance is not a first-class FK/link in this schema. source_ref/source_checksum is currently a Document Processing artifact reference, not a general KB Source relation.
- kb.document_revision.content and kb.memory_revision.body are content-bearing PostgreSQL columns. The target Markdown + Git authority rule remains unfulfilled for these new KB tables.
- Document and Memory Project scope is a known transition shape, not evidence that the approved Team ownership target has been reversed. Do not create Team/Project access from source_project alone.

## 3. PC schema / formal authority

### 3.1 Persistence and DB guard coverage

The PC baseline contains the principal identity, revision, relationship, proposal, approval, version, source, evidence, document and write-operation families. Its DB contract includes:

- PKs and project/tenant composite FK/reference keys across cognition objects, revisions, documents, relationships, proposals, approvals, versions, members, sources and evidence.
- Object lifecycle CHECK + trigger; current-revision composite FK; same-project supersession FK.
- Append-only cognition revision; append-only relationship revision; relationship revision endpoint-match trigger; relationship identity anchor/update and identity-delete guards.
- Version member XOR CHECK, same-project/object/revision FKs, deferred endpoint-closure constraint trigger and immutable UPDATE/DELETE trigger.
- Proposal-member XOR/change-kind CHECKs, anchored-member constraint triggers, immutable proposal content anchors, proposal status transition guard and approval immutability.
- Version immutable anchor columns/status transition guard plus version DELETE protection.
- PC document revision guard from migration 0009: content/document/revision/tenant/project/author columns cannot be changed or deleted; derived search_tsv may be updated by the indexer.

### 3.2 Application write paths and authority

- pc::upsert_object_draft writes object identity, PC document, document revision and cognition revision within one transaction; it uses content-hash deduplication, row locking, revision numbering and current-revision CAS.
- pc::create_relationship_draft resolves endpoints in the project/tenant scope, validates relation type and endpoint kinds, checks active identity uniqueness, writes identity + revision 1, then sets the current-revision pointer.
- Proposal submission/decision is a separate governance layer. Formal approval requires human + A3 authorization; publish rechecks proposal/approval anchors, applies L3 freeze checks, constructs canonical members, calculates snapshot hash, writes version + members, audits, emits event and advances proposal/lifecycle in one transactional chain.
- PC remains Product Cognition authority; its similar technical shape to ProjC does not make their object taxonomies or decision authority interchangeable.

### 3.3 PC target gaps retained

- PC's current identity rows are project_id scoped; the target Product-level ownership model is not fully implemented.
- PC document bodies remain in PostgreSQL. The inspected write helper writes Markdown into pc.document_revision.content; Git-canonical content authority is not established.
- FTS search_tsv is a derived projection, not a substitute for canonical content or semantic/vector retrieval.

## 4. ProjC schema / formal authority

### 4.1 Current final migration state — correction to older audit statements

The ProjC migration sequence at the pinned baseline is:

| Migration | Effect |
|---|---|
| 0025_projc_domain_bootstrap.sql | Creates the initial ProjC object/document/revision/version/proposal/approval/source/evidence/write-operation schema, lifecycle/anchor/immutability guards and seeds the ProjC-specific object dictionary |
| 0026_projc_formal_chain.sql | Adds ProjC relationship/type/revision and conflict tables; adds deferred version-member endpoint closure; fixes the proposal-member trigger from a BEFORE row trigger (which would silently suppress INSERT because the function returns NULL) to AFTER constraint triggers; adds the write-operation idempotency unique key |
| 0030_projc_mirror_guards.sql | Adds cognition-revision and version-member immutable UPDATE/DELETE guards |
| 0034_proposal_transition_guard.sql | Adds DB proposal transition allowlist guard in both PC and ProjC |
| 0035_projc_version_delete_guard.sql | Adds ProjC version DELETE immutability |
| 0036_projc_pk_business_unique.sql | Adds PK to all 18 ProjC tables and 7 business identity UNIQUE constraints |
| 0037_projc_foreign_keys.sql | Adds 12 FK-reference UNIQUE keys and 79 FK edges mirroring PC |

The ProjC test projc_mirror_guards.rs explicitly asserts 18 PKs, 19 UNIQUE constraints (7 business identity + 12 FK reference), and the exact complete trigger inventory. This directly supersedes old reports claiming zero ProjC PK/FK. The 0037 migration header and the test fixture both identify the 79-FK surface.

### 4.2 Intentional PC / ProjC trigger differences

The exact trigger-inventory test classifies four PC-only relationship guards as D-3 exceptions:
- trg_pc_rel_revision_endpoint_match
- trg_pc_rel_revision_immutable
- trg_pc_relationship_anchors
- trg_pc_relationship_delete

The test comments explicitly record: **do not add these to ProjC until relationship revision mutation/append paths are opened**. ProjC currently creates relationship identity + revision 1 only; there is no application UPDATE/DELETE or revision-append path in the inspected projc/relationship.rs. Therefore this is an intentional, documented asymmetry with a future precondition, not an untracked defect. If a future task opens relationship mutation, D-3 must be revisited before implementation.

Other ProjC protections now present include cognition revision immutability, version-member immutability, version-member endpoint closure, proposal-member anchoring, proposal content anchors, approval immutability, proposal transition guard, version anchor/status and DELETE guards, object lifecycle/delete guards and document revision immutability.

### 4.3 ProjC application and authority

- projc::upsert_object_draft mirrors PC's hash dedupe / row-lock / revision append / CAS behavior, but writes only ProjC-owned tables and object dictionary.
- projc::create_relationship_draft validates ProjC relation dictionary, endpoint scope and types; implements uses an explicit external PC reference key, not cross-domain ownership or write permission.
- ProjC proposal approval/publish is a separate project-cognition governance path. Formal publish is human + A3 gated, rechecks proposal/approval anchors and conflicts, then creates immutable version/member snapshot and audit/outbox records.
- ProjC remains project-scoped technical cognition. Its relationship owner_domain='project_cognition' is authority metadata; the external target endpoint may point to PC without transferring authority.

### 4.4 Content authority gap

ProjC document_revision.content is PostgreSQL text and the current object writer inserts Markdown into that column. The existence of a git_commit_sha column does not establish Git as the sole authority; the inspected write helper does not create a canonical Git commit or prove Git/PG reconciliation. This remains a known target mismatch.

## 5. Cross-domain integrity findings and recommendations

| ID | Finding | Current protection | Recommendation / disposition |
|---|---|---|---|
| KB-DB-01 | DocumentRevision tenant_id is not composite-bound to the parent Document; FK is by document_id only | Ingest scopes Document lookup by tenant/project; confirm joins Revision + Document and checks both tenant/project | Consider composite (tenant_id,document_id) FK after adding a matching unique key, or explicitly retain and test service-only boundary. |
| KB-DB-02 | MemoryRef project scope is not structurally tied to the Memory owning its revision | lock_memory_tx verifies Memory belongs to project before proposal/review; references are inserted in same transaction | If DB-level guarantee is required, carry project_id through MemoryRevision or add a project-binding relation and composite FK. |
| KB-DB-03 | Derived KB section index/state rows have no document/revision FKs | Single indexer write primitive, scoped query and rebuildable projections | Keep derived/rebuildable semantics explicit; add cleanup/rebuild integrity tests, and decide whether FK cascade/NO ACTION is appropriate before changing schema. |
| PC-PROJC-01 | ProjC early no-PK/no-FK reports are stale | Migrations 0036/0037 and current exact trigger/PK test close the historical structural gap | Correct references in active audit/docs; do not recreate a nonexistent gap. |
| PC-PROJC-02 | Four PC-only relationship guards are absent from ProjC | Explicit D-3 exception in projc_mirror_guards.rs; no ProjC relationship mutation path | Retain exception until a revision-append/update/delete writer is proposed; make guard design a mandatory dependency of that future task. |
| CONTENT-01 | KB/PC/ProjC content still stored in PostgreSQL | Append-only/hash/CAS/human publication guards protect current DB content | A separate Git-canonical content convergence task must define Git commit/ref authority, atomicity/recovery, DB projections, reconciliation and cutover before extraction/deployment. |
| SCOPE-01 | KB Document/Memory and PC Product Cognition remain project-bound | Current project_id NOT NULL schemas and project-scoped services | Align to approved Team-owned KB assets and Product-scoped PC through a separately authorized ownership/migration design; Project association must not be conflated with authorization. |

## 6. Migration inventory reconciliation — open documentation discrepancy

At the pinned source baseline:
- migrations/0001_baseline.sql identifies itself as the squash of the old migration chain 0001–0065.
- The current source also contains post-baseline migration files including 0025_projc_domain_bootstrap.sql, 0030_projc_mirror_guards.sql, 0034_proposal_transition_guard.sql, 0035_projc_version_delete_guard.sql, 0036_projc_pk_business_unique.sql, and 0037_projc_foreign_keys.sql.
- docs/reference/ai-pm-migration-ledger.md §0.2 lists the current-directory table through 0022 but does not list the above ProjC migrations.
- The older DEV-TASK-027 checklist's “62 migration files 0001–0062” predates the squash/reset and must not be repeated as the current migration inventory.

This report does not claim to have independently enumerated every current post-baseline migration file. The exact directory enumeration and ledger reconciliation remain an open task item. The migration source itself, not the old 62-file count or an incomplete ledger table, must be the basis of the next exhaustive pass.

## 7. Evidence links

All source links are pinned to 1e85c77d75cf145838f1068f3c1850fe07261f3d:

- [Squashed baseline schema](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql)
- [KB document publication gate](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0006_kb_revision_confirm_columns.sql)
- [KB derived section indexes](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0008_kb_section_index.sql)
- [PC FTS / document revision guard](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0009_pc_revision_fts.sql)
- [ProjC initial schema](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0025_projc_domain_bootstrap.sql)
- [ProjC relationship / conflict formal chain](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0026_projc_formal_chain.sql)
- [ProjC immutable guards](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0030_projc_mirror_guards.sql)
- [PC / ProjC proposal transition guard](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0034_proposal_transition_guard.sql)
- [ProjC version DELETE guard](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0035_projc_version_delete_guard.sql)
- [ProjC 18 PK + business UNIQUE](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0036_projc_pk_business_unique.sql)
- [ProjC 79 FK + reference UNIQUE](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0037_projc_foreign_keys.sql)
- [KB Document write/publication service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/document.rs)
- [KB Memory write/review service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/memory.rs)
- [KB Source team pool and Project association](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/source.rs)
- [KB indexer](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/kb_service/indexer.rs)
- [PC object write path](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pc/object.rs)
- [PC relationship write path](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pc/relationship.rs)
- [PC formal publication](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pc/publish.rs)
- [ProjC relationship write path](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/projc/relationship.rs)
- [ProjC formal publication](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/projc/publish.rs)
- [ProjC exact trigger / PK / UNIQUE inventory tests](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/tests/projc_mirror_guards.rs)

No runtime test was executed as part of this tranche. Source/test-file inspection is not a claim that the tests pass at the pinned baseline.
