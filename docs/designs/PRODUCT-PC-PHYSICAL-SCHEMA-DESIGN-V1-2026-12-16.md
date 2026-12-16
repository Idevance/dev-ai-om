# Product PC Physical Schema Design V1 (WP-1)

- Date: 2026-12-16
- Status: **WP-1 PHYSICAL DESIGN PROPOSAL — Owner direction accepted; detailed physical contract pending review**
- Canonical domain: Product Cognition (`pc`)
- Proposed physical namespace: `pcprod.*` (per approved P-1 direction; reaffirmed in this work)
- Owner anchor: `(tenant_id, product_id)`
- Governing repository: `Idevance/dev-ai-om`
- Implementation repository: `Idevance/ai-pm`
- Prerequisite: [Product PC Logical Model and DomainRef Contract V1](PRODUCT-PC-LOGICAL-MODEL-AND-DOMAINREF-CONTRACT-V1-2026-12-16.md)

> Design only. This document does not authorize DDL, migrations, database inspection, code/API changes, tests, data movement, cutover or deployment. Table/column names below are proposed physical contract names, not claims about an existing database.

## 1. Owner direction accepted in this iteration

The Owner's “go” on 2026-12-16 accepts the eight WP-0 recommendation directions:

| ID | Accepted direction | Physical design consequence |
|---|---|---|
| O-1 | Product PC namespace remains `pcprod.*`; existing project-scoped `pc.*` is not Product PC | Product PC objects and all lifecycle tables are designed under `pcprod`; no resolver route to `pc.*` |
| O-2 | Old project-scoped `pc.*` is an implementation legacy to be retired/replaced by canonical ProjC | No new Product PC dependency on old `pc.*`; cleanup is a separate implementation work package |
| O-3 | `page`, `interaction`, `domain_object` belong to PC only when they describe Product/customer semantics | Type registry classifies semantic owner; engineering/project-local UI and code structures stay ProjC |
| O-4 | Product-wide deterministic version ordering; published membership is proof | Version has Product-scoped monotonic sequence and immutable publication timestamp/receipt; head is derived from published versions |
| O-5 | Product archive/delete must not cascade-delete published PC history | Product lifecycle is referenced by FK with RESTRICT/soft lifecycle semantics, never destructive cascade over published records |
| O-6 | A Project linked to multiple Products requires explicit Product selection | Product context is explicit; no arbitrary first link, fan-out or implicit merge |
| O-7 | `ai.cognition_item` and `/v1/pm/projects/{id}/cognition*` are legacy Project cognition, not PC/ProjC aliases | No DomainRef fallback; replacement/retirement is a separately sequenced API cleanup |
| O-8 | Team is ordinary collaboration boundary; Tenant is hard isolation; AI cannot human-confirm | Product Team is derived through Product ownership; every read/write checks tenant + Product + active Team membership as applicable; human-only approval gate |

The accepted directions do not mean all implementation details are already decided. Open physical details are listed in §12.

## 2. Physical design principles

1. **One Product owner anchor:** every Product PC aggregate row is tenant/Product-scoped.
2. **Composite integrity:** child rows use composite keys/FKs that prove tenant and Product equality, not only UUID references.
3. **Immutable history:** revisions, published versions, version members, approval decisions and publication receipts are append-only.
4. **No polymorphic FK escape hatch:** object and relationship membership use separate typed member tables; external cross-domain references are typed and validated by owning read ports.
5. **No Product/Project scope conflation:** Product PC never stores a required anchor `project_id`; optional origin Project is provenance only.
6. **No authority duplication:** ProjC `implements` assertions remain in ProjC.
7. **No hard-delete cascade:** published semantic history survives Product archival/deletion requests according to retention policy.
8. **No schema-name inference from wire domain:** `target_domain='pc'` routes to Product PC read port; it does not mean SQL schema `pc`.

## 3. Proposed table inventory

All table names are proposals under `pcprod`. Unless otherwise stated, each table carries `tenant_id`, and Product-owned tables have a composite owner FK to `core.product(tenant_id, id)` (exact referenced column names must be checked against the pinned core schema during implementation design review).

### 3.1 Object identity and immutable revisions

| Table | Purpose | Key / important constraints |
|---|---|---|
| `pcprod.cognition_object` | Stable Product cognition object identity and current lifecycle metadata | PK `(tenant_id, product_id, id)`; unique Product-scoped stable key; FK to Product; type/status checks |
| `pcprod.object_revision` | Immutable content/semantic revision | PK `(tenant_id, product_id, id)`; FK `(tenant_id, product_id, object_id)`; unique object-local revision number; content hash and creator provenance |
| `pcprod.object_document` | Stable document identity and storage binding, if PC document content is represented as a separate resource | PK Product-scoped; unique object/document relationship; no cross-Product binding |
| `pcprod.object_document_revision` | Immutable document revision metadata and content locator/hash | FK to document and object revision; unique exact revision mapping; content hash mandatory |

Object identity should include `object_type`, stable `object_key`, lifecycle state and creation/update metadata. Mutable title/description/content must be revisioned; a mutable display cache is not authority.

An object revision should include:
- `object_id`, object-local `revision_no`;
- canonical content hash and schema/type version;
- optional document revision binding;
- provenance/source summary;
- creator kind and creator identity;
- immutable creation timestamp.

No Product PC table stores `project_id` as part of its ownership key. If an object was discovered through a Project, store that Project only as an optional provenance reference with its own authorization and tenant validation.

### 3.2 Product-wide versions and complete snapshots

| Table | Purpose | Key / important constraints |
|---|---|---|
| `pcprod.cognition_version` | Product-wide published snapshot | PK Product-scoped; unique `(tenant_id, product_id, version_no)`; publication receipt/hash |
| `pcprod.version_object_member` | Object revision membership in a version | FK to version and exact object revision; unique `(tenant_id, product_id, version_id, object_id)` |
| `pcprod.version_relationship_member` | PC-to-PC relationship revision membership | FK to version and exact relationship revision; unique relationship per version |

A version is a complete snapshot, not a delta. Each version member pins an exact revision. The same object may have only one selected revision in a given version. Relationship endpoint closure must prove that each endpoint revision is also a member of that same Product version.

Recommended version ordering:
- allocate `version_no` monotonically within `(tenant_id, product_id)` while holding the Product publication serialization lock;
- never reuse a committed version number;
- record `published_at` from the successful publication transaction;
- derive current head as the highest successfully published `version_no`, not a draft pointer or client timestamp;
- keep archived Product versions in history and eligible for exact historical lookup;
- Product publication is allowed only while `core.product.status='normal'` under the current Product lifecycle contract. `suspended`, `resuming` and `archived` are non-normal; the current Product service treats `archived` as having no ordinary restore path. Product archival prevents new publication but does not invalidate already published versions.

A published version row and its member rows are immutable. Corrections produce a new version.

### 3.3 Product-owned relationships

| Table | Purpose | Key / important constraints |
|---|---|---|
| `pcprod.cognition_relationship` | Stable PC-to-PC relationship identity | PK Product-scoped; FK to same Product; type/identity constraints |
| `pcprod.relationship_revision` | Immutable relationship revision | FK to relationship; source and target object/revision references are same-Product composite FKs |

V1 permits Product PC-to-PC relationships only within one Product. The relationship revision pins both endpoint object identities and exact endpoint revisions. Publication requires both endpoint revisions to be members of the same Product version.

Cross-Product PC relationships are not supported by this V1 design. PC-to-ProjC `implements` is not stored here.

### 3.4 Proposal, approval and publication

| Table | Purpose | Key / important constraints |
|---|---|---|
| `pcprod.proposal` | Proposal aggregate anchored to expected Product version | Product-scoped PK; immutable submitted hash; expected version; proposer and state |
| `pcprod.proposal_object_member` | Exact proposed object revision set | FK to proposal and object revision; one member per object |
| `pcprod.proposal_relationship_member` | Exact proposed PC relationship revision set | FK to proposal and relationship revision |
| `pcprod.approval_decision` | Immutable human approval/rejection of exact proposal hash | Product-scoped PK; FK to proposal; human actor identity; decision and timestamp; unique decision idempotency |
| `pcprod.publication_receipt` | Durable result of publication attempt | Product-scoped PK; unique idempotency key; proposal/hash/version linkage; committed result |

Proposal submission freezes the member set and canonical hash. Approval is tied to that exact hash and expected Product version. A changed proposal requires a new submission/approval. Publication performs compare-and-swap against the current published Product version; stale proposals fail without partial publication.

A single eligible active human Team Member may approve and publish ordinary Product PC, including self-confirmation. AI/service principals may draft/propose but cannot create a valid human approval decision or publication authorization. The database should persist actor kind and actor identity so that service identities cannot be represented as humans by caller-supplied flags.

### 3.5 Sources and evidence

| Table | Purpose | Key / important constraints |
|---|---|---|
| `pcprod.source_reference` | Typed reference to source material in another domain/system | Product-scoped; stores canonical source domain/type/id/revision, locator and optional hash |
| `pcprod.object_revision_source` | Associates source references with an object revision | FK to exact object revision and source reference |
| `pcprod.relationship_revision_source` | Associates source references with a relationship revision | FK to exact relationship revision and source reference |
| `pcprod.evidence_assessment` | Evidence assessment and verification status | Product-scoped; exact subject/source references; verified/refuted/conflicted/unverified |

A source reference is not authority over its target. KB evidence pins an exact KB revision. ProjC evidence pins exact technical evidence/commit/revision where available. Cross-domain targets are resolved through their owning read ports; no cross-schema cascade FK is assumed.

Evidence verification status is independent from proposal approval and publication status.

### 3.6 Idempotency, audit and outbox

| Table / mechanism | Purpose | Constraint |
|---|---|---|
| `pcprod.write_operation` | Idempotent command ledger for draft/proposal/publication operations | Unique Product-scoped idempotency key; request hash; actor and final outcome |
| `pcprod.publication_receipt` | Publication replay result | One durable receipt per accepted idempotency key |
| Platform audit event | Immutable actor/action/target/outcome record | Same transaction as the state transition |
| Product PC outbox event | Product-addressed integration event | Same transaction as successful publication; versioned event schema |

If audit/outbox are shared platform facilities, PC uses those facilities rather than creating duplicate global tables. The exact physical owner/schema of shared audit/outbox is not changed by this design.

## 4. Keys and referential integrity

### 4.1 Owner anchor

Every Product-owned table must be provably attached to one Product:
- Product owner key: `(tenant_id, product_id)`;
- FK to the Product aggregate with tenant included;
- child FK includes `tenant_id, product_id` as well as parent identity;
- unique keys and partial indexes include tenant/Product where the business invariant is Product-local.

Source review at the pinned AI-PM baseline confirms `core.product.id` is the primary key and migration 0063 adds `UNIQUE (tenant_id, id)`. Therefore Product PC owner FKs can use the exact composite target `(tenant_id, product_id) → core.product(tenant_id, id)`. Do not use `key` as an FK: migration 0049 defines it as a stable business identifier for display/reference, while all entity associations use `id`.

### 4.2 Exact revision references

Use composite references such as:
- `(tenant_id, product_id, object_id)` → object;
- `(tenant_id, product_id, object_id, object_revision_id)` → exact object revision;
- `(tenant_id, product_id, version_id)` → version;
- `(tenant_id, product_id, relationship_id, relationship_revision_id)` → exact relationship revision.

For any referenced composite tuple, the parent must expose a matching unique/candidate key. A UUID-only FK is insufficient to prove same-Product ownership.

### 4.3 Membership constraints

- `version_object_member`: one object per version; exact revision must belong to that object/Product.
- `version_relationship_member`: one relationship per version; exact revision must belong to that relationship/Product.
- `proposal_object_member`: one proposed revision per object per proposal.
- `proposal_relationship_member`: one proposed revision per relationship per proposal.
- No relationship revision may enter a published version unless both endpoint revisions are included in that same version.
- Duplicate membership is rejected by unique constraints, not silently deduplicated by application code.

### 4.4 Delete and retention

- Product FK behavior for all PC history is RESTRICT/NO ACTION, not ON DELETE CASCADE.
- Product archival is a lifecycle state transition, not row deletion.
- Published versions, members, revisions, approvals, receipts and audit history are append-only.
- Draft cleanup, if supported, is explicit and cannot delete any object/revision referenced by a proposal, approval, evidence record or published version.
- Physical retention/purge rules for legally required deletion remain a separate policy decision; no purge mechanism is introduced here.

## 5. Index design baseline

Candidate indexes (exact names and predicates are WP-1 review items):
- `cognition_object(tenant_id, product_id, object_type, lifecycle_state)`;
- unique `cognition_object(tenant_id, product_id, object_key)`;
- `object_revision(tenant_id, product_id, object_id, revision_no DESC)`;
- unique `cognition_version(tenant_id, product_id, version_no)`;
- `cognition_version(tenant_id, product_id, published_at DESC)`;
- unique `version_object_member(tenant_id, product_id, version_id, object_id)`;
- unique `version_relationship_member(tenant_id, product_id, version_id, relationship_id)`;
- `proposal(tenant_id, product_id, state, created_at DESC)`;
- unique `write_operation(tenant_id, product_id, idempotency_key)`;
- unique `publication_receipt(tenant_id, product_id, idempotency_key)`;
- source/evidence reverse lookup indexes by source domain/type/id/revision and subject identity.

Every index must be justified by a concrete query or uniqueness invariant. No speculative GIN/trigram/vector index is included in this WP-1 relational baseline.

## 6. Transaction and concurrency contract

### 6.1 Product publication

Product PC publication serializes by Product owner anchor. The transaction must:
1. Begin transaction and acquire the Product-scoped publication serialization lock.
2. Lock the idempotency/write-operation row or reserve its unique key.
3. Lock proposal and approval rows in a documented stable order.
4. Recompute the submitted proposal hash and verify immutable members.
5. Read/lock the latest published Product version and compare the proposal's expected version.
6. Validate every object/relationship revision, same-Product ownership and relationship endpoint closure.
7. Verify the approving actor is an active human Team Member of the Product's owning Team; reject service/AI identities regardless of caller-supplied role claims.
8. Allocate the next Product version number.
9. Insert version, complete member sets, receipt, audit and outbox facts atomically.
10. Commit; only committed publication creates formal history.

Exact PostgreSQL lock primitive, isolation level and ordering relative to shared Team/Product lifecycle locks must be finalized in transaction review. All operations that touch both Product lifecycle and PC publication must use one global lock order.

### 6.2 Product/Team membership races

Human approval and publication must revalidate active Team membership at the authorization point inside the publication transaction or through a concurrency-safe authorization snapshot. Team membership removal racing with publication must have a deterministic winner. The exact Team membership row lock/epoch strategy is an open WP-1/WP-5 detail; do not claim solved until reviewed.

### 6.3 Product–Project association

PC publication does not lock or mutate Product–Project associations. Association locking and withdrawal races belong to the ProjC `implements` publication protocol already approved under P-5. Product PC cannot publish an `implements` edge.

## 7. Product document/content storage decision boundary

The relational PC database is authoritative for Product ownership, object/revision identity, publication membership, approvals, references, idempotency and audit linkage.

Document body storage must be selected consistently with the existing PCGIT/PostgreSQL content authority and reconciliation contract. This WP-1 proposal deliberately does not invent a new Git authority or move content between Git and PostgreSQL. Before physical schema freeze, the design review must state:
- which store is authoritative for revision bytes;
- how content hash, Git commit/path and database revision identity reconcile;
- whether object revision references a KB document revision or a PC-owned document revision;
- how failed Git/DB partial writes are recovered without exposing unpublished content as published.

Until this is closed, `object_document` and `object_document_revision` are proposed metadata tables, not an approved content-store implementation.

## 8. Resolver and read-port physical contract

The `pc` DomainRef resolver calls a typed Product PC read port. It must not interpolate a caller-provided schema/table name.

Required resolver inputs:
- DomainRef `target_type`, `target_id`, optional `target_revision_id`;
- authorized Product context or a server-resolved Product owner anchor;
- authenticated caller identity and capabilities.

Resolution sequence:
1. Resolve the stable object ID within an authorized Product owner scope.
2. Verify the object belongs to that Product and tenant.
3. If an exact revision is requested, resolve that revision under the same composite owner key.
4. If the consumer requires formal history, prove exact object/revision membership in a committed published Product version.
5. Return typed owner, object/revision identity, publication status and provenance.
6. Apply non-disclosure behavior for inaccessible vs nonexistent Product targets.

No implicit Product selection from a Project association is allowed when multiple Products are linked. No fallback to `pc.*`, `projc.*` or `ai.cognition_item`.

## 9. Product type registry and semantic ownership

The Product PC registry contains only Product semantic types. Initial candidate families:
- Product identity/strategy: Product Profile, Product Vision, Product Goal;
- business semantics: Business Domain, Business Capability, Business Process, Business Rule;
- product structure: Feature Module, Product Scenario, Product Actor;
- customer-facing experience: Page, Interaction, Domain Object only when their meaning is Product/customer-facing.

The ProjC registry owns repository, source, technology, code/module, build/test/runtime and project-local engineering structures. Identically named type strings in different domains are not interchangeable.

Every type registry entry must declare owner domain, allowed scope, revision policy, relationship eligibility and whether it may be a version member. Exact canonical type key inventory is a taxonomy review deliverable, not inferred from table names.

## 10. Derived coverage and read models

Product-wide implementation coverage is a derived read model assembled from:
- current/historical published PC versions;
- ProjC-published `implements` assertions;
- exact Product–Project association instance state;
- source/evidence verification facts.

It is not a writable PC relationship table and does not change ProjC confirmation authority. The read model must distinguish:
- currently covered;
- historically asserted but association inactive;
- target revision superseded;
- evidence conflicted/unverified;
- no published implementation assertion.

The read model's refresh/consistency model and storage location are deferred to retrieval/read-model design. It is not a prerequisite for Product PC base-table ownership.

## 11. WP-1 acceptance checklist

- [ ] All Product PC tables use Product owner anchor and tenant-composite integrity.
- [ ] No Product PC table requires a Project anchor.
- [ ] All child references prove same tenant/Product.
- [ ] Object and relationship revisions are immutable.
- [ ] Product versions are ordered, immutable complete snapshots.
- [ ] Version membership proves exact historical publication.
- [ ] PC-to-PC endpoint closure is enforceable and same-version.
- [ ] Proposal and approval bind immutable member hash and expected version.
- [ ] Human Team membership and AI/service denial are enforced at publication.
- [ ] Product deletion cannot cascade-delete published history.
- [ ] Idempotency, receipt, audit and outbox are transactionally coherent.
- [ ] Content-store authority and Git/DB reconciliation are closed.
- [ ] Candidate indexes map to concrete query/uniqueness requirements.
- [ ] Product PC resolver cannot reach project-scoped `pc.*`.
- [ ] No Product PC implementation edge duplicates ProjC `implements`.

This checklist is a design review list; no DDL or executable test has been run.

## 12. Open physical decisions before WP-1 exit

| ID | Open item | Required closure |
|---|---|---|
| P1-01 | Exact `core.product` PK/candidate key and tenant composite FK | **CLOSED by source review:** `core.product.id` is PK; migration 0063 adds `uq_product_tenant_id UNIQUE (tenant_id, id)`. Use `(tenant_id, product_id) → core.product(tenant_id, id)` for Product owner FKs. Source: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`, `migrations/0063_team_project_ownership.sql` blob `9aa154f7efa2ee980b3b0c63d05494199dc0bb8c`. |
| P1-02 | Product publication lock and lock order | Choose Product row/advisory lock strategy and reconcile Team/Product lifecycle locks |
| P1-03 | Team membership race barrier | Define membership revocation vs approval/publication serialization |
| P1-04 | Git/PostgreSQL content authority | Reconcile existing PCGIT content authority and failure recovery; no assumption that DB/Git is authoritative |
| P1-05 | Exact object type registry | Approve stable type keys, singleton constraints and page/interaction/domain_object classifications |
| P1-06 | Product lifecycle states | **Partially closed by source contract:** Product states are `normal`, `suspended`, `resuming`, `archived`; archived has no ordinary restore path. Product PC publication must be blocked unless Product is `normal`; history remains readable and immutable when archived. No physical Product delete/purge is specified here; retention/purge remains a separate policy. Source: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`, migration `0044_run_start_gates.sql` blob `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` and `crates/pm-application/src/product.rs` blob `a52a749c68914810737f39af366c625cf2eab757`. |
| P1-07 | Approval and publication receipt cardinality | Define resubmission/rejection cycles, retry/idempotency scope and uniqueness |
| P1-08 | Index/query plan | Map indexes to actual resolver, latest-version, member expansion, proposal and retrieval queries |
| P1-09 | Shared audit/outbox owner | Identify existing platform event tables/ports and transactional insertion contract |
| P1-10 | Document table necessity | Decide whether document metadata tables are needed or object revisions directly bind the authoritative content store |

## 14. Source evidence reviewed\n\nRead-only source review at `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`:\n\n| Source | Blob SHA | Physical fact used |\n|---|---|---|\n| `migrations/0038_org_model_phase1.sql` | `2c02b885dcaa2437b038c453e1dc238985e31837` | `core.product.id` primary key; Product has `tenant_id` and owning `team_id` |\n| `migrations/0040_product_membership.sql` | `9c35fe4d1f5e99d3e2ac4752e567792c4beadc19` | Product membership is separate; Product status lifecycle introduced |\n| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` | Product lifecycle states are `normal/suspended/resuming/archived` |\n| `migrations/0047_product_link_withdraw.sql` | `0307fc96b553151bdeb91098cd2f03927f988121` | Product–Project link uses `withdrawn_at` history and active partial uniqueness |\n| `migrations/0049_product_key.sql` | `a255f425eac8ce2d6e1ea9059bf5da251a007b90` | Product `key` is immutable business identifier; `id` remains FK identity |\n| `migrations/0063_team_project_ownership.sql` | `9aa154f7efa2ee980b3b0c63d05494199dc0bb8c` | Adds `uq_product_tenant_id UNIQUE (tenant_id, id)` and tenant-composite Product↔Team/Project links |\n| `crates/pm-application/src/product.rs` | `a52a749c68914810737f39af366c625cf2eab757` | Product lifecycle transition and Team-wide active-human membership checks |\n\nThis is static repository evidence only. No database was queried and no source code was modified.\n\n## 14. Work package boundary and next step

WP-1 is not complete until P1-01…P1-10 are resolved, the composite key/FK matrix is reviewed against the authoritative schema, and the physical contract is internally consistent.

After WP-1 approval, WP-2 can freeze typed Product PC resolver/read-port behavior and safe error mapping. ProjC association provenance and REST work remain separately ordered under the existing readiness plan.

No code, API implementation, schema, DDL, migration, database operation, test, backfill, compatibility runtime, cutover, deployment or PR merge is authorized by this document.
