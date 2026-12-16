# Product PC Physical Schema Design V1 (WP-1)

- Date: 2026-12-16
- Status: **OWNER-APPROVED DESIGN ONLY — WP-1 physical design package accepted 2026-12-16; implementation not authorized**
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
| `pcprod.document` | Stable Product-scoped document identity and canonical Git path binding | PK Product-scoped; unique Product-scoped doc_key and canonical_path; no cross-Product binding |
| `pcprod.document_revision` | Immutable document revision metadata and exact Git commit/path/content hash locator | FK to document; unique exact revision mapping; content hash mandatory |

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

The relational PC database is authoritative for Product ownership, object/revision identity, publication membership, approvals, references, idempotency and audit linkage. Markdown body bytes are Git-authoritative under the already-approved PC-D-02 / ADR-06a PCGIT direction; PostgreSQL stores document identity, immutable revision metadata, content hash, Git commit/path reference and governance projections. The Product-scoped path and Git/DB recovery contract are specified in §15.8. The current project-scoped PC implementation's PostgreSQL content body is a recorded implementation deviation, not the target authority for the new Product PC model.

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
| P1-02 | Product publication lock and lock order | **CLOSED — design contract:** owning Team row shared membership barrier, then Product row per-Product publication/lifecycle mutex; no Product advisory lock required. See §15.1. |
| P1-03 | Team membership race barrier | **CLOSED — design contract:** publication locks core.team FOR SHARE and approving core.team_member / core.principal FOR SHARE; managed membership changes lock Team FOR UPDATE, principal activation changes update the principal row. See §15.1. |
| P1-04 | Git/PostgreSQL content authority | **CLOSED — existing PC-D-02 / ADR-06a direction reaffirmed:** Git is Product PC Markdown body authority; PostgreSQL stores immutable revision metadata, hash, commit reference and governance projection. PCGIT uses its own Git root and three-state write ledger/reconciliation protocol. See §15.8. |
| P1-05 | Exact object type registry | **CLOSED — initial V1 registry:** preserve the 14 Product semantic type keys and governance defaults; Product Profile and Product Vision are Product singletons. Customer-facing page / interaction / domain_object belong to PC; project implementation structures belong to ProjC. See §15.3. |
| P1-06 | Product lifecycle states | **CLOSED — V1 lifecycle contract:** Product states are `normal`, `suspended`, `resuming`, `archived`; publication requires `normal`; archived is terminal for ordinary restore and PC history remains readable/immutable. V1 has no physical Product delete or PC-history purge path; owner FKs use RESTRICT/NO ACTION. Any future legal purge requires a separate Owner-approved retention/purge design. Source: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`, migration `0044_run_start_gates.sql` blob `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` and `crates/pm-application/src/product.rs` blob `a52a749c68914810737f39af366c625cf2eab757`. |
| P1-07 | Approval and publication receipt cardinality | **CLOSED — design contract:** one terminal approval decision per submitted proposal; rejection/withdrawal/expiry is terminal and retry requires a new proposal; at most one successful version/receipt per proposal; server-derived idempotency key and request fingerprint. See §15.2. |
| P1-08 | Index/query plan | **CLOSED — relational V1 index baseline:** each candidate index is mapped to an explicit read path and uniqueness invariant in §15.5. Retrieval GIN/vector indexes remain WP-3 scope. |
| P1-09 | Shared audit/outbox owner | **CLOSED — design ownership only; runtime implementation remains mandatory:** reuse tenant audit/outbox with projectless Product events; generalize worker event envelope to nullable project_id + explicit tenant_id and use a Product-aware handler without Project notification. Product publication events must remain disabled until the worker adaptation and end-to-end evidence pass. See §15.4. |
| P1-10 | Document table necessity | **CLOSED — physical boundary:** retain Product-scoped document identity and immutable revision metadata; cognition_revision pins the exact document revision. Git commit/path/hash fields follow PCGIT. See §§15.6/15.8. |

## 13. Source evidence reviewed

Read-only source review at `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`:

| Source | Blob SHA | Physical fact used |
|---|---|---|
| `migrations/0038_org_model_phase1.sql` | `2c02b885dcaa2437b038c453e1dc238985e31837` | `core.product.id` primary key; Product has `tenant_id` and owning `team_id` |
| `migrations/0040_product_membership.sql` | `9c35fe4d1f5e99d3e2ac4752e567792c4beadc19` | Product membership is separate; Product status lifecycle introduced |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` | Product lifecycle states are `normal/suspended/resuming/archived` |
| `migrations/0047_product_link_withdraw.sql` | `0307fc96b553151bdeb91098cd2f03927f988121` | Product–Project link uses `withdrawn_at` history and active partial uniqueness |
| `migrations/0049_product_key.sql` | `a255f425eac8ce2d6e1ea9059bf5da251a007b90` | Product `key` is immutable business identifier; `id` remains FK identity |
| `migrations/0063_team_project_ownership.sql` | `9aa154f7efa2ee980b3b0c63d05494199dc0bb8c` | Adds `uq_product_tenant_id UNIQUE (tenant_id, id)` and tenant-composite Product↔Team/Project links |
| `crates/pm-application/src/product.rs` | `a52a749c68914810737f39af366c625cf2eab757` | Product lifecycle transition and Team-wide active-human membership checks |

This is static repository evidence only. No database was queried and no source code was modified.

## 15. WP-1 evidence-backed closure pass (2026-12-16)

This section records the physical design contract after read-only review of the pinned AI-PM baseline. It supersedes earlier open-ended wording in §§6 and 12 where the same subjects are addressed. It does not authorize implementation.

### 15.1 Product publication and Team-membership concurrency

**Chosen lock strategy: row locks, not a Product advisory lock.**

Global lock order:
1. Owning core.team row FOR SHARE.
2. Approving core.team_member and core.principal rows FOR SHARE.
3. Product core.product row FOR UPDATE.
4. Product write-operation/idempotency row.
5. Proposal row FOR UPDATE.
6. Approval row FOR UPDATE.
7. Version/member rows, then audit and outbox inserts.

Rationale and evidence:
- repo_team_members.rs locks the owning core.team row FOR UPDATE before adding, changing or removing Team Member rows. Product PC publication's FOR SHARE on that same Team row is compatible with other Product publications, but conflicts with membership changes. It creates a deterministic membership revocation barrier without serializing unrelated Products in the same Team.
- repo_platform_ops.rs::set_principal_active updates core.principal.is_active. Publication locks the approving principal row FOR SHARE, so a concurrent deactivation has a deterministic winner.
- product.rs::set_product_lifecycle already locks core.product FOR UPDATE. Product PC publication uses the same Product row as the per-Product serialization mutex, so publication and Product lifecycle transitions cannot pass each other.
- After the initial Product lookup identifies its Team, publication locks Team → membership/principal → Product, then rechecks the Product (tenant_id, team_id) anchor and status='normal' under the Product row lock.
- If membership revocation wins the Team lock first, publication observes the member as absent and rejects. If publication wins the Team share lock first, revocation waits until publication commits. Principal deactivation follows the same rule through the principal row lock.
- Product lifecycle transitions lock Product but do not subsequently acquire Team, so they do not introduce a reverse Product → Team lock cycle. Product membership operations lock Product and only read Team membership; they do not lock the Team row.
- The existing Product team_id has no transfer API in the pinned baseline. If a Product-Team transfer command is introduced later, it must use the same Team → Product lock order and revalidate ownership.

This is a design-level closure for P1-02/P1-03. It is not a claim that Product PC code, transaction isolation, or concurrency tests have been implemented. The contract assumes all managed Team membership mutations continue to take the Team-row FOR UPDATE lock; direct out-of-band DML is not an authorized write path.

### 15.2 Approval, proposal and publication cardinality

V1 cardinality:
- Submission freezes proposal member rows, canonical content hash and expected Product version.
- Each submitted proposal has exactly one approval-decision row, unique on (tenant_id, product_id, proposal_id).
- Approval is one-way: pending → approved | rejected. Replaying the same decision is idempotent; attempting the opposite decision after a terminal decision returns conflict.
- rejected, withdrawn and expired proposals are terminal. Changed content or a new attempt after rejection requires a new proposal and a new approval row.
- A proposal can produce at most one successful Product version. Add unique constraints for (tenant_id, product_id, source_proposal_id) on the successful version/receipt relationship.
- The publication idempotency key is server-derived as pcprod-publish:{proposal_id}; the caller cannot choose it. The write-operation row binds the key to a canonical request fingerprint containing proposal hash and expected Product version.
- Same key + same fingerprint + completed result returns the original receipt. Same key + different fingerprint returns 409 Conflict.
- A deterministic stale-version failure is committed as a terminal failed proposal/operation outcome; retry requires a new proposal. A transient database/connection failure rolls back the transaction and can be retried with the same key.
- A publication receipt is unique by (tenant_id, product_id, proposal_id) and (tenant_id, product_id, idempotency_key), and references exactly one committed version.

This closes P1-07 as a physical design contract. Exact SQL constraints and state-machine triggers remain DDL work for a separately authorized implementation phase.

### 15.3 Initial Product PC object type registry

Preserve the existing Product Cognition 14-key taxonomy as the initial pcprod.object_type registry. The current source taxonomy provides the governance defaults below; the Product aggregate replaces the former per-Project singleton scope.

| Layer | Stable type key(s) | Default governance | Singleton |
|---|---|---|---|
| L1 Product identity/direction | product_profile | L1 | Yes — one active object per Product |
| L1 Product identity/direction | product_vision | L2 | Yes — one active object per Product |
| L2 Product structure | business_domain, business_capability, feature_module, feature | L1; deprecate/merge requires L2 | No |
| L3 Product use and behavior | actor, scenario, business_process, page, interaction | L1; business_process lifecycle/state transitions require L2 | No |
| L4 Product business semantics | domain_object, business_rule | L1; business_rule lifecycle requires L2 | No |
| L5 Product decisions | product_decision | L2 | No |

Classification rule:
- page, interaction and domain_object are Product PC only when they describe the customer-facing/product semantic model.
- Repository pages, source files, code routes, UI implementation components and other project-local engineering artifacts belong to ProjC. Similar display names do not make them PC objects.
- Existing ProjC type keys remain a separate registry: repository, tech_stack, repository_module. ProjC remains project-keyed and has no Product Profile/Vision singleton.
- The type dictionary is a controlled schema registry, not a user-extensible runtime taxonomy. Additions or semantic reclassification require a central design change and synchronized type/constraint review.

This closes P1-05 for the initial V1 registry. It does not freeze future type additions or the full PC-to-PC relationship type catalogue.

### 15.4 Audit and outbox ownership

**Audit:** reuse governance.tenant_audit_log in the Product publication transaction. It already carries tenant_id, actor identity, action, target_type and target_id. Product PC audit rows use a Product PC target type and include product_id, proposal/version IDs and content hash in structured data. Do not create a duplicate Product PC audit table.

**Outbox physical capacity:** migration 0016_docproc_domain.sql made integration.outbox_event.project_id nullable for projectless Team-level events. pm-application::outbox::append_team inserts project_id=NULL with explicit tenant_id; the existing table's (tenant_id, idempotency_key) uniqueness is suitable for tenant-isolated event deduplication.

**Current runtime blocker:** pm-infrastructure::outbox::ClaimedOutboxEvent.project_id is currently a non-null Uuid, and claim() decodes the nullable database column as a non-null UUID. The current PcVersionPublishedHandler also passes event.project_id to a Project-scoped notification helper. Thus the existing database can store a projectless Product event, but the current worker cannot safely claim and consume it.

Required future runtime adaptation before Product PC events are enabled:
- represent ClaimedOutboxEvent.project_id as Option<Uuid> and carry tenant_id explicitly;
- provide a Product-aware/tenant-scoped append adapter using the Product's server-resolved tenant anchor (do not infer a Project);
- consume Product version events using product_id, version DomainRef and snapshot hash;
- do not create a Project notification for a Product event. If Product notifications are required, design a Product-scoped notification contract separately;
- keep event append atomic with version, members, receipt and audit; consumer idempotency is keyed by immutable version ID.

P1-09 is therefore partially closed, not fully closed: physical table/audit ownership is identified, but worker/runtime event adaptation remains a required dependency. No new outbox table or second audit ledger is proposed.

### 15.5 Document identity and revision metadata

Retain separate Product-scoped document identity and immutable document-revision metadata tables, following the established Cognition model rather than embedding document body directly into cognition_object:
- pcprod.document is the stable document identity, anchored by (tenant_id, product_id, document_id), with a Product-scoped doc_key and canonical locator/path if the selected content authority needs one.
- pcprod.document_revision is immutable revision metadata, anchored by (tenant_id, product_id, document_id, document_revision_id), with revision_no, content_hash, creator and creation timestamp.
- pcprod.cognition_revision pins exactly one (document_id, document_revision_id) and repeats content_hash as the integrity/provenance check; the referenced document revision must belong to the same Product.
- Do not add a second object_document join table unless one cognition object genuinely needs multiple independent documents. V1 default is one primary document revision per cognition revision.
- P1-04 determines whether document_revision stores content bytes in PostgreSQL or a Git commit/path locator. The identity/revision separation is retained; Git is the only Markdown body authority and no dual authority or best-effort dual-write is allowed.

This closes P1-10's table-boundary question. Exact content and locator columns remain blocked on P1-04.

### 15.6 Relational query-to-index matrix (P1-08)

| Read/write path | Query shape / invariant | V1 index or constraint |
|---|---|---|
| Resolve Product object by DomainRef | Exact object lookup within tenant + Product | PK/unique key (tenant_id, product_id, id); object_key unique (tenant_id, product_id, object_key) |
| List Product objects by type/state | tenant + product + object_type + lifecycle_state, ordered by updated_at DESC | B-tree (tenant_id, product_id, object_type, lifecycle_state, updated_at DESC, id) |
| Product Profile/Vision singleton | At most one nonterminal instance of each singleton type per Product | Partial unique (tenant_id, product_id, object_type) WHERE type in {product_profile, product_vision} AND lifecycle_state NOT IN {deprecated, superseded} |
| Load an object's latest revision | tenant + product + object_id, highest revision_no | Unique B-tree (tenant_id, product_id, object_id, revision_no DESC) |
| Resolve latest published Product version | tenant + product, highest version_no | Unique B-tree (tenant_id, product_id, version_no); descending index scan, no duplicate published_at index required |
| Resolve a version's object members | tenant + product + version_id; unique object per version | Unique B-tree (tenant_id, product_id, version_id, object_id) |
| Resolve a version's relationship members | tenant + product + version_id; unique relationship per version | Unique B-tree (tenant_id, product_id, version_id, relationship_id) |
| Find versions containing an object/revision | tenant + product + object_id, newest version first | B-tree (tenant_id, product_id, object_id, version_id DESC) |
| Product proposal inbox | tenant + product + state, newest first | B-tree (tenant_id, product_id, state, created_at DESC, id) |
| Resolve approval for proposal | Exact proposal and immutable decision | Unique (tenant_id, product_id, proposal_id); no separate pending index required if one decision row per proposal |
| Reverse lookup source/evidence | tenant + product + source DomainRef tuple | B-tree (tenant_id, product_id, source_domain, source_type, source_id, source_revision_id) |
| Find evidence for a subject | tenant + product + subject type/id + verification status | B-tree (tenant_id, product_id, subject_type, subject_id, verification_status) |
| Idempotent command replay | tenant + product + server-derived idempotency key | Unique (tenant_id, product_id, idempotency_key) |
| Publication receipt replay | tenant + product + proposal or idempotency key | Unique (tenant_id, product_id, proposal_id) and unique (tenant_id, product_id, idempotency_key) |

Index discipline:
- Every unique index above is an integrity invariant, not merely a performance optimization.
- Every non-unique B-tree corresponds to a named resolver/list/expansion query. Confirm column order and selectivity against the final SQL during implementation review.
- Do not add duplicate indexes where the primary/unique index already supports the access path.
- Do not add GIN, trigram, or vector indexes in this relational WP-1 baseline. Product PC full-text/vector retrieval belongs to WP-3 and must be based on the approved retrieval channel design and actual PostgreSQL capabilities.

This closes P1-08 at relational V1 design level. It does not claim query plans, EXPLAIN results or index performance have been tested.

### 15.7 PCGIT content authority and Git/PostgreSQL recovery contract (P1-04)

This is not a new authority choice. It reaffirms the existing PC-D-02 / ADR-06a direction: **Git is the authoritative store for Product PC Markdown bodies; PostgreSQL is the authoritative store for identity, immutable revision metadata, publication membership, approvals, audit and indexes/projections.** The current PC implementation's PostgreSQL content column with nullable/unused git_commit_sha is an acknowledged PCGIT implementation deviation. Because the system is unreleased and has no historical business data requiring preservation, the new Product PC implementation follows the approved Git target directly; it does not migrate old PostgreSQL bodies or build a runtime compatibility layer.

Physical boundary:
- Use the dedicated PCGIT root, independent from the old ai Knowledge Git root. Do not reuse the ai-pm-knowledge repository as Product PC authority.
- One Product Cognition object maps to one Markdown document; one cognition_revision maps to exactly one document_revision. Relationship Markdown remains optional.
- Product-scoped canonical path includes immutable Tenant and Product UUIDs to avoid collisions: tenants/{tenant_id}/products/{product_id}/pc/{object_type}/{object_key}.md. Do not use mutable Product display name or Product key as the ownership anchor in the path.
- pcprod.document stores stable document identity (doc_key and canonical_path). pcprod.document_revision stores immutable revision_no, git_commit_sha, content_hash, creator and timestamp; it does not store authoritative Markdown body bytes.
- pcprod.cognition_revision pins exactly one document_id/document_revision_id and the same content_hash. The document revision must belong to the same (tenant_id, product_id).
- content_hash is SHA-256 of the exact committed Markdown bytes. Git commit SHA is provenance/locator metadata and is not folded into proposal_content_hash or snapshot_hash. Snapshot hash remains a deterministic hash of the complete version member pins, independent of Git commit IDs.
- Product Profile and Product Vision templates live in Git; PostgreSQL stores only approved, bounded projection fields needed for filtering/list display, never a competing body copy.

Write and recovery protocol:
1. Reserve a Product-scoped write_operation row in pending state with a server-derived operation_id, request fingerprint, expected object revision pointer and actor. Unique key: (tenant_id, product_id, operation_id).
2. Serialize Git repository writes through the PCGIT write coordinator. A single shared Git worktree/index must never be concurrently mutated by independent writers; use a repository-wide write lock or isolated worktrees with an atomic ref-update protocol. Per-Product database locks alone do not protect a shared Git index.
3. Commit the Markdown change to the dedicated PCGIT root. The commit message includes stable trailers: PC-Operation-Id, PC-Product-Id and PC-Content-Hash. Record the exact commit SHA and canonical path.
4. Advance the write_operation ledger to git_committed and persist git_commit_sha. If the process crashes after Git commit but before this update, reconcile by searching the PCGIT commit trailer for the operation_id and verifying Product ID, path and content hash.
5. In a PostgreSQL transaction, insert document_revision metadata and cognition_revision, apply the object current_revision pointer CAS, append audit, and advance write_operation to completed. A database failure leaves the Git commit and git_committed ledger available for idempotent replay/reconciliation; it must not create a second Git commit or a second revision.
6. If a crash occurs after Git commit but before the ledger reaches git_committed, the reconciler discovers the commit by trailer and repairs the ledger. If the Git commit exists but its content hash/path/Product anchor does not match the operation fingerprint, fail closed and record drift; do not expose the revision as a valid current or published revision.
7. A revision is not formally published merely because its Git commit exists or its document_revision metadata exists. Formal authority still requires the approved proposal and committed Product cognition_version/version_member membership.
8. Never rewrite or delete committed Git history to compensate for a failed database transaction. A failed or abandoned operation remains auditable; any correction is a new operation/commit. Reconcile is idempotent and never silently retargets a published version.

This closes P1-04 at architecture/physical design level. Exact Git root provisioning, credential isolation, repository-wide concurrency implementation and failure-injection tests remain implementation readiness tasks; they do not reopen the approved Git-vs-PostgreSQL authority decision.

Read-only source evidence at Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42:
| Source | Blob SHA | Authority fact |
|---|---|---|
| docs/architecture/product-cognition/pc-01b/pc-01b-00-overview-and-decisions-v1.1.md | a44222b2142e4818b60c809ecd5de7f022ce3705 | PC-D-02: independent PCGIT root, one Object/one document, Git-authoritative Markdown, exact document revision pin |
| docs/architecture/four-domain/KB-02-git-content-authority.md | 5f271ef6f4f5f06b7718b365b838f67d9bb23003 | Existing PC PostgreSQL body is an acknowledged deviation; Git commit trailer/replay/reconciliation patterns are identified |
| docs/architecture/knowledge-services/knowledge-processing-runtime-and-content-authority-v1.md | e5b957062c64b34318526fe1396e0640d62cf039 | Explicitly distinguishes current PostgreSQL implementation from approved PCGIT target |
| docs/architecture/product-cognition/pc-01b/pc-01b-06-constraints-and-implementation-v1.1.md | 704a0d8280b1d4a5af2a6e0fc91185df180404d4 | write_operation pending → git_committed → completed/failed/abandoned; commit trailer reconciliation and Git-PG recovery protocol |

### 15.8 Additional source facts and remaining open items

- Existing Product membership is a separate responsibility roster (core.product_member); Team-wide access is determined by active human Team membership, not Product Member membership. Product Member roles must not become a PC read/approval ACL.
- The existing project-scoped PC implementation stores document revision content in PostgreSQL; `git_commit_sha` is nullable and the current publish code documents PCGIT as deferred/postponed. This is an implementation fact and a recorded deviation, not the Product PC V1 target. Product PC V1 content authority is **closed by P1-04**: Git is authoritative for Markdown bodies; PostgreSQL owns identity, immutable revision metadata, publication membership, approvals, audit and projections. The Git/DB recovery contract is specified in §15.7; provisioning, concurrency implementation and failure-injection evidence remain implementation-readiness work.
- P1-06 is closed for V1: Product publication requires status='normal'; archived history remains immutable/readable; no physical Product delete or PC-history purge path exists in V1. Any future legal purge requires a separate Owner-approved policy.
- P1-08 is closed at relational V1 design level by the query/index matrix in §15.5; FTS/vector indexes remain WP-3 scope.
- P1-10 is closed at model-boundary level in §15.6; the body/locator authority and Git-backed revision metadata are specified by the approved P1-04 contract in §15.7.

Read-only evidence at Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42:
| Source | Blob SHA | Evidence used |
|---|---|---|
| crates/pm-infrastructure/src/repo_team_members.rs | cbd9fcc0db01438aa3818623c695bc181feaea01 | Team row FOR UPDATE serializes managed membership changes |
| crates/pm-infrastructure/src/repo_platform_ops.rs | ddff79a5f089d2dc2095f43aa52146fb33bc10aa | Principal activation/deactivation updates core.principal.is_active |
| crates/pm-application/src/product.rs | a52a749c68914810737f39af366c625cf2eab757 | Product lifecycle uses core.product FOR UPDATE; Product/Team access semantics |
| crates/pm-application/src/pc/publish.rs | f82d3f8f773a6b973d7c620478e2f4344bf01359 | Existing proposal publication idempotency and publish transaction pattern |
| crates/pm-application/src/pc/proposal.rs | 601eb717b1ada84d892eba529f50543d7cc75b97 | Existing one-pending-approval and terminal decision pattern |
| crates/pm-application/src/outbox.rs | e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e | append_team, explicit tenant-scoped projectless outbox append |
| crates/pm-infrastructure/src/outbox.rs | b15f9e990ec9eab658734da0bed72ff208954375 | Claimed event currently requires non-null project_id; claim decoder has non-null UUID |
| crates/pm-infrastructure/src/kb_pc_handlers.rs | ae876d861d3c4481ecb84ef5ec759e4fe102a1d5 | Current PC version handler uses project-scoped notification |
| migrations/0016_docproc_domain.sql | 5a1691b3f3d52c18c619b8f70e2112f8f3d189a9 | integration.outbox_event.project_id made nullable |
| docs/architecture/product-cognition/pc-01b/pc-01b-01-domain-model-and-lifecycle-v1.1.md | 4d72ba17808e1f64d825ae5e86f2bedc59cd43db | 14 Product type keys, layers, governance defaults and singleton semantics |
| migrations/0025_projc_domain_bootstrap.sql | c7bd67fadc21efe49bd4ff8456425021d553e591 | ProjC initial type registry is repository/tech_stack/repository_module |

This evidence is static repository content only. No database was queried; no code, schema, migration, test or runtime was changed.

## 16. Work package boundary and next step

WP-1 design drafting is complete: P1-01…P1-10 have explicit design dispositions, source-backed evidence where applicable, and implementation boundaries. The Owner accepted the WP-1 physical design package on 2026-12-16 after it was presented for approval. This approval freezes the design direction only; it does not authorize implementation.

WP-1 physical design is Owner-approved as a design direction, and WP-2 typed resolver/read-port design is separately design-complete. Neither approval authorizes implementation. The next step is the separately gated WP-1/WP-2 implementation task package and its explicit Owner authorization. Product PC publication events remain blocked until the Product-aware outbox worker is implemented and verified. ProjC association provenance (WP-3), dependent WP-5 corrections, WP-6 dynamic acceptance and WP-7 readiness remain separately ordered under the central readiness plan.

No code, API implementation, schema, DDL, migration, database operation, test, backfill, compatibility runtime, cutover, deployment or PR merge is authorized by this document.
