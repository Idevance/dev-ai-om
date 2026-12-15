# DEV-TASK-027 — KB / PC / ProjC Schema-to-Rust Reconciliation, Slice 1

- Audit date: 2026-12-15
- Status: **PARTIAL — bounded source reconciliation; not exhaustive schema acceptance**
- Authorized scope: DEV-TASK-027 pinned read-only source audit; this report is written in `dev-ai-om` only.
- AI-PM source pin: `44bd2be64838032f409708d817d80c7959c0ded3`
- Pin verification: this is the fixed §41–§50 audit baseline; no replacement pin was inferred.
- No implementation repository, schema, migration, API, protocol, test, service or database was changed or executed.

## 1. Purpose and boundary

This first slice reconciles representative persistence authorities and Rust write paths for KB, Product Cognition (PC) and Project Cognition (ProjC). It does **not** claim a per-column inventory of every table, every CHECK/FK/trigger, or runtime correctness. It also does not authorize remediation.

Evidence labels:
- **PASS** — the cited source directly establishes the bounded statement.
- **PARTIAL** — a material part is established, but the full requested surface is not yet reconciled.
- **NOT VERIFIED** — requires broader source enumeration, runtime/database evidence, or a separate contract decision.

## 2. Pinned source evidence

| Source | Path | Blob SHA | Bounded use |
|---|---|---|---|
| AI-PM | `migrations/0001_baseline.sql` | `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566` | Squashed schema baseline; KB and PC base tables / constraints / trigger definitions |
| AI-PM | `migrations/0006_kb_revision_confirm_columns.sql` | `a150ad66e9f3a227281f179d75103582ef2c1834` | KB document-revision confirmation metadata and DB transition guard |
| AI-PM | `migrations/0007_relationship_owner_domain_seeds.sql` | `4c7cf94541f0191251dbf60e9c76e35ea4d780a7` | Relationship confirmation-authority ownership vocabulary and endpoint scope function |
| AI-PM | `migrations/0008_kb_section_index.sql` | `b26a3f6490bb94d575f964f2ed53bf14800cc29d` | Derived KB section/index-state persistence |
| AI-PM | `migrations/0025_projc_domain_bootstrap.sql` | fetched at fixed pin; exact blob to be captured in follow-up table-level pass | ProjC object/revision/version/proposal/approval/source/evidence base schema |
| AI-PM | `migrations/0026_projc_formal_chain.sql` | fetched at fixed pin; exact blob to be captured in follow-up table-level pass | ProjC formal-chain guards and anchored-member constraints |
| AI-PM | `migrations/0037_projc_foreign_keys.sql` | fetched at fixed pin; exact blob to be captured in follow-up table-level pass | ProjC later FK completion |
| AI-PM | `crates/pm-application/src/kb_service/document.rs` | `84ede9d19c370699dc0e0dce7c4e6577cf1468a7` | KB document confirmation application path |
| AI-PM | `crates/pm-application/src/kb_service/memory.rs` | `6117583c78467ef800272d21ca30159bda3a1e02` | KB Memory proposal/review/version write path |
| AI-PM | `crates/pm-application/src/pc/object.rs` | `ff734c3e30d0921a6a060ad893d02fd03d7636e2` | PC draft object/revision write path |
| AI-PM | `crates/pm-application/src/pc/proposal.rs` | `601eb717b1ada84d892eba529f50543d7cc75b97` | PC proposal/approval state transitions |
| AI-PM | `crates/pm-application/src/pc/publish.rs` | `f82d3f8f773a6b973d7c620478e2f4344bf01359` | PC publication transaction |
| AI-PM | `crates/pm-application/src/projc/object.rs` | `c59ecb740eb52784bfa6856c30ecfd7b3c55dfdc` | ProjC draft object/revision write path |
| AI-PM | `crates/pm-application/src/projc/proposal.rs` | `c0869270ee5fa2652e7decb97753b9ef0652a4df` | ProjC proposal/approval state transitions |
| AI-PM | `crates/pm-application/src/projc/publish.rs` | `346a2a1ca659ddd5ae4eb838fc66bab82944a114` | ProjC publication transaction |
| AI-PM | `docs/architecture/four-domain/lifecycle-matrix-v1.md` | `90c24df287e60d66ab24ec15b8296e463be6e8b2` | Existing lifecycle synthesis; used as a lead, not as a substitute for current source |
| AI-PM | `docs/audit/four-domain-2026-11-15/00_evidence_baseline.md` | `2e7c6977b2961afac726f962ea42994242a72736` | Historical runtime evidence provenance and limitations |

The ProjC migration files were fetched at the fixed source pin and inspected for their table families and FK completion. Their exact blob SHAs are intentionally not represented as verified in this report because the fetch response was not retained in the evidence ledger; they must be captured before a line-by-line DDL verdict.

## 3. Reconciliation findings

### 3.1 KB — document revision and structured memory

| Persistence object | Rust/application authority | Lifecycle / guard observed | Result |
|---|---|---|---|
| `kb.document` | `kb_service/document.rs` ingest paths | Document identity/upsert is distinct from immutable revision content | PARTIAL |
| `kb.document_revision` | `document.rs::confirm_revision`; ingest paths create drafts | DB migration 0006 adds `confirmed_by` + `published_at`, consistency CHECK, immutable-content guard, and one-way `draft → published`; migration 0023 later admits `draft → rejected` for report-close handling | PASS for bounded lifecycle |
| `kb.memory` / `kb.memory_revision` | `kb_service/memory.rs` proposal, revision and review functions | Content changes enter `PENDING_REVIEW`; human review creates immutable version state; DB `guard_memory_revision` provides a whitelist guard | PARTIAL |
| `kb.source` | `kb_service/source.rs` | Source registry is immutable at DB guard; it is provenance, not a content revision authority | PARTIAL |
| `kb.document_section_index` / `kb.document_index_state` | KB indexer | Derived/rebuildable search projection; not the canonical content authority | PASS for derived classification |

Important distinctions:
- Document publication uses `draft / published / rejected`; it must not be conflated with Memory's `PENDING_REVIEW / APPROVED / REJECTED / REVISION_REQUESTED` review vocabulary or its `CURRENT / SUPERSEDED / WITHDRAWN / MERGED` version vocabulary.
- `kb.document_revision` publication is a dedicated human confirmation path. The module documents a trusted interactive context, a human principal and active project membership; AI/service principals are not the confirmation authority.
- Memory is a separate governed object family. AI or human can propose content, but the reviewer is human; approval and `kb.memory.approved` outbox emission are described as one transaction in the application source.
- The KB section/index tables are derived projections. Their presence must not be interpreted as a second source of document truth.

### 3.2 PC — Product Cognition

| Persistence object family | Rust/application authority | Lifecycle / guard observed | Result |
|---|---|---|---|
| `pc.cognition_object` + `pc.cognition_revision` | `pc/object.rs::upsert_object_draft` | Stable identity plus append-only content revisions; draft writes are not formal publication | PARTIAL |
| `pc.proposal` + `pc.proposal_member` + `pc.approval` | `pc/proposal.rs` | Proposal carries intended changes and revision pins; approval is an immutable decision fact; approve/reject requires human governance authority | PASS for bounded lifecycle |
| `pc.cognition_version` + version members | `pc/publish.rs::publish_version` | Publication consumes approved proposal/approval, checks authorization and concurrency, creates immutable snapshot/member set, writes audit/outbox and advances proposal | PASS for bounded lifecycle |
| `pc.relationship*` | PC relationship services plus shared registry/endpoint contracts | Relationship storage/validation mechanisms are shared in shape, but relationship confirmation authority is assigned by `owner_domain`; PC does not acquire authority over KB-owned edges | PARTIAL |

PC is already a complete, separately governed business domain at the inspected source level. The fact that its service code shares mechanisms and shapes with ProjC does not make PC and ProjC one domain. The published PC target architecture describes Product-level ownership, but the inspected implementation baseline remains Project-scoped; that target/implementation difference is not resolved by this slice.

### 3.3 ProjC — Project Cognition

| Persistence object family | Rust/application authority | Lifecycle / guard observed | Result |
|---|---|---|---|
| `projc.cognition_object` + `projc.cognition_revision` | `projc/object.rs::upsert_object_draft` | Stable identity, content-addressed deduplication and append-only revisions; terminal objects reject draft revival | PARTIAL |
| `projc.proposal` + members + `projc.approval` | `projc/proposal.rs` | Same broad proposal/approval lifecycle pattern as PC, but separate tables, vocabulary and audit/event prefixes; human governance gate | PASS for bounded lifecycle |
| `projc.cognition_version` + members | `projc/publish.rs::publish_version` | Approved proposal publication with snapshot hash, member closure, audit and outbox | PASS for bounded lifecycle |
| `projc.source/evidence/relationship/conflict` | ProjC services and dedicated schema | Project technical-cognition provenance, relationships and conflict handling remain ProjC-owned | PARTIAL |

The base schema is introduced by migration 0025, formal-chain constraints by 0026 and FK completion by 0037. A full constraint-by-constraint reconciliation across those migrations is still open. The source demonstrates deliberate structural mirroring with PC, not a shared persistence model or shared approval authority.

## 4. Cross-domain authority boundary

Migration 0007 defines `relationship_type.owner_domain` as the confirmation-authority domain, not the service that happens to write or maintain a relationship. The allowed values at this point are `pc` and `kb`; KB-owned relationships must not be confirmed by routing them through PC proposal/publication. This is a key domain boundary and should be preserved in any future shared technical mechanism.

Current bounded classification:
- Shared technical mechanisms may include endpoint validation, relation-type registry shape, storage primitives, audit/outbox plumbing and generic transition helpers.
- Business authority remains domain-local: KB document confirmation and Memory review; PC proposal/approval/publication; ProjC proposal/approval/publication.
- A generic shared object/revision/proposal/approval aggregate would erase distinct authority, vocabulary, scope and lifecycle semantics and is not supported by this evidence.

## 5. Schema / evidence gaps and caveats

1. This report is not a full table-column catalogue. It does not enumerate every column, nullability, default, PK/UNIQUE/CHECK/FK, index or trigger for the listed families.
2. ProjC's base DDL is distributed across migrations 0025, 0026 and 0037. Exact blob SHAs and line-anchored evidence still need to be recorded before declaring its DDL reconciliation complete.
3. KB Memory's detailed DDL is in the squashed baseline and later migration history; a dedicated extraction of every CHECK/trigger and corresponding Rust validation is still required.
4. PC's DDL is largely in the squashed baseline, with later incremental constraints and guards. A complete object/revision/proposal/version/member constraint matrix is still required.
5. The historical 2026-11-15 evidence baseline reports a then-current database snapshot and test/development data counts. It is not live evidence for the 2026-12-15 source pin and does not establish current production row counts.
6. No tests, CI, database, service, runtime path, or deployed role configuration was executed or queried in this audit.

## 6. Disposition

- KB document confirmation lifecycle: **PASS** at bounded source level.
- KB Memory lifecycle and DDL-to-Rust mapping: **PARTIAL**.
- PC proposal/approval/publication authority path: **PASS** at bounded source level; full DDL inventory **PARTIAL**.
- ProjC proposal/approval/publication authority path: **PASS** at bounded source level; full DDL inventory **PARTIAL**.
- Cross-domain relationship confirmation authority boundary: **PASS** for the inspected owner-domain contract.
- Full KB/PC/ProjC per-table/per-column/CHECK/trigger/FK reconciliation: **NOT COMPLETE**.

No finding in this report authorizes implementation. No parent Task acceptance, Task activation, schema change, migration, API/protocol change, security-design activation or remediation is implied.
