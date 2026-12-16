# Product-scoped Product Cognition Data Model V1

- Status: **Historical V1 draft input — its Product ownership principles remain relevant; current consolidated logical authority is the WP-0 contract linked below**
- Version: V1.0-draft
- Parent: [Idevance Product Cognition Architecture V1](IDEVANCE-PRODUCT-COGNITION-ARCHITECTURE-V1.md)
- Documentation authority: `Idevance/dev-ai-om`
- Implementation authority: `Idevance/ai-pm`
- Prepared: 2026-12-08
- Scope decision: PC-PROD-01 approved by Owner on 2026-12-08

> This document translates the approved Product ownership boundary into a proposed logical model. It is not a physical DDL, migration, API contract or implementation authorization. Existing PC-01B V1.2 design decisions are retained where compatible, but their Project-scoped assumptions must be re-evaluated.

Current consolidated contract: [Product PC Logical Model and DomainRef Contract V1 — WP-0](PRODUCT-PC-LOGICAL-MODEL-AND-DOMAINREF-CONTRACT-V1-2026-12-16.md). This document remains a historical detailed design input; where wording conflicts with the 2026-12-16 canonical two-domain direction or WP-0 contract, the newer Owner-directed contract controls.\n\nCompanion design inputs: [PC-PROD Table Migration Mapping V1](../audit/PC-PROD-TABLE-MIGRATION-MAPPING-V1.md), [PC-PROD Consumer Impact Inventory V1](../audit/PC-PROD-CONSUMER-IMPACT-INVENTORY-V1.md), [Product-scoped PC Governance and Approval V1](PC-PROD-GOVERNANCE-AND-APPROVAL-V1.md) and [PC-PROD Context and Reference Contract V1](PC-PROD-CONTEXT-AND-REFERENCE-CONTRACT-V1.md). All are design artifacts and none authorizes implementation.

## 1. Purpose and approved boundary

PC is **Product Cognition**. Its canonical owner is the existing Core Product aggregate, referenced by `product_id`.

| Domain | Canonical owner | Owns |
|---|---|---|
| Core Product | `core.product.id` | Product identity, stable key, Team ownership, membership and Product–Project associations |
| PC | `product_id` | Product meaning: vision, domains, capabilities, product modules, features, actors, scenarios, processes, UX semantics, rules and decisions |
| ProjC | `project_id` | Project/repository facts: repositories, technology stacks, repository modules and technical observations |
| KB | Independent knowledge domain | Documents, memories, revisions, source material and retrieval evidence |

The Owner-approved boundary is deliberately narrow:

- PC is Product-scoped, not Project-scoped.
- ProjC remains Project-scoped.
- KB remains independent.
- The existing `core.product` is the only Product identity authority.
- A Product may be associated with multiple Projects. A Project may be associated with multiple Products where explicitly allowed by Product policy.
- A Product–Project association does not itself assert that a Project implements a Product capability.

This approval does **not** approve the table design, permission model, data conversion, API, migration or implementation.

## 2. Modeling principles

1. **One canonical Product meaning.** A Product's Vision or Capability must not be copied into each linked Project as separate authoritative PC objects.
2. **Project facts stay local.** Repository and implementation observations belong to ProjC under their Project.
3. **References are not ownership.** A PC object may cite Project-specific ProjC evidence without becoming Project-owned.
4. **Version history is immutable.** Retain the PC-01B append-only revision and complete-version principles unless a separate review proves a necessary change.
5. **Approval authority follows the aggregate.** Product Cognition approval must be Product-scoped; Project roles alone do not grant Product decision authority.
6. **Evidence does not equal confirmation.** Code, tests, commits, KB sources and AI analysis can support a proposal, but do not approve Product semantics.
7. **No silent migration.** Do not auto-promote, merge, duplicate or publish legacy Project-scoped PC data during a scope transition.
8. **No anchor Project.** Never use one linked Project as a storage surrogate for Product-wide PC.

## 3. Product-scoped object model

### 3.1 Object taxonomy and scope disposition

The existing PC-01B taxonomy has 14 types. The following is the proposed Product-scope disposition; it is not a request to add a second Project-scoped PC.

| Existing type | Proposed owner | Scope notes |
|---|---|---|
| `product_profile` | PC | One canonical Product Profile per Product |
| `product_vision` | PC | One canonical Product Vision per Product; L2 governance retained |
| `business_domain` | PC | Product business domain taxonomy |
| `business_capability` | PC | Product capability model; may be realized by multiple Projects |
| `feature_module` | PC | Product Feature Module; not a code/repository module |
| `feature` | PC | Product feature semantics and lifecycle |
| `actor` | PC | Product actor/persona/system role semantics |
| `scenario` | PC | Product usage/business scenarios |
| `business_process` | PC | Product business process; L2 governance retained |
| `page` | PC, subject to boundary clarification | Product UX page/screen semantics. Internal project tooling pages must not be misclassified as Product UX |
| `interaction` | PC, subject to boundary clarification | Product UX interaction semantics, not code-level UI implementation details |
| `domain_object` | PC, subject to boundary clarification | Business/domain language object. Persistence schemas and code structs remain technical ProjC evidence |
| `business_rule` | PC | Product/business rule; L2 governance retained |
| `product_decision` | PC | Product decision record; ADR remains owned by the Design/ADR domain |

**Important distinction:** this table describes the semantic owner of an object, not where every observation is stored. For example, a Product Feature Module is a PC object; a Rust crate or repository module is a ProjC object. A Product Domain Object describes business meaning; a Rust struct or SQL table is technical evidence and does not automatically become a PC Domain Object.

The three marked types require a later taxonomy boundary review, but their proposed default remains PC when they describe customer/product semantics. A project-internal engineering UI or code-level interaction belongs to the relevant project/technical domain, not to Product Cognition.

### 3.2 No Project-owned PC overlay in V1

V1 should not introduce a parallel set of `project_id`-owned PC objects. Project-specific implementation facts are modeled in ProjC; project plans and execution facts remain in Project/Goal/Requirement/Task/WorkPackage domains.

If future use cases require project-specific interpretation of a Product concept, first model it as a contextual reference, evidence, or explicit Project-owned extension in the owning domain. Do not fork the canonical PC object or silently create a second authority.

## 4. Logical aggregate and table mapping

The current PC-01B V1.2 design has stable Cognition Object and Relationship identities, append-only revisions, complete published versions, proposal/approval governance, source/evidence records, PC documents and a Git/PostgreSQL write-operation ledger. Preserve these aggregate boundaries while changing their owner key from Project to Product.

| Current PC-01B entity | Proposed V1 logical owner | Key scope change |
|---|---|---|
| `pc.cognition_object` | Product | `project_id` → `product_id` |
| `pc.cognition_revision` | Product via Object | Revision identity is constrained to its Product-owned Object |
| `pc.relationship` | Product for PC↔PC relations | PC endpoints must belong to the same Product unless a separately governed cross-product relation is introduced |
| `pc.relationship_revision` | Product via Relationship | Immutable endpoint identity/revision snapshot retained |
| `pc.cognition_version` | Product | One Product-wide version sequence and complete snapshot |
| `pc.version_member` | Product via Version | Every object/relationship revision member must belong to the same Product |
| `pc.proposal` | Product | Expected version and approval anchor are Product-wide |
| `pc.proposal_member` | Product via Proposal | Proposed object/relationship members must belong to the same Product |
| `pc.approval` | Product via Proposal | Approver eligibility is evaluated in Product scope |
| `pc.conflict` / `pc.conflict_object` | Product | Freeze/conflict scope must not be Project-scoped |
| `pc.document` / `pc.document_revision` | Product | PCGIT document identity and revision are Product-namespaced |
| `pc.source` / `pc.evidence` | PC evidence attached to Product PC revisions | Source may originate from any linked Project or KB; provenance retains its actual origin |
| `pc.write_operation` | Product | Idempotency key and recovery ledger are Product-scoped |
| `pc.object_type` / `pc.relationship_type` | Platform-level registries | Remain global controlled registries, not Product-owned rows |

This is a logical mapping, not a literal instruction to rename columns. The detailed physical design must decide exact FK names, uniqueness, indexes, partitioning (if any), and compatibility views.

### 4.1 Product identity and tenant integrity

- `product_id` references `core.product.id`.
- Every tenant-owned PC row also carries `tenant_id` for explicit tenant isolation and audit filtering.
- The database must enforce that `tenant_id` matches the referenced Product's tenant. Do not rely only on application filtering.
- The inspected Product migration `0038_org_model_phase1.sql` defines `core.product.id` as its primary key and `tenant_id` separately; it does not add a `(tenant_id, id)` candidate key in that migration. The Product audit baseline expects this composite-key pattern for tenant-safe references, so the physical design must verify the complete current migration chain and add the candidate key if still absent.
- Do not rely on independent `tenant_id` and `product_id` foreign keys alone: the database must prove they identify the same Product tenant.
- Do not copy `team_id` into every PC row unless a demonstrated query or integrity need requires it; derive Team ownership from `core.product`.
- Product deletion/archival behavior must not cascade-delete published cognition history. Product lifecycle and PC retention need an explicit FK/delete policy.

### 4.2 Product-wide identity and singleton rules

- `product_profile` and `product_vision` are singleton object types per Product, not per Project.
- Their uniqueness key must be Product-scoped, e.g. a partial unique constraint over `(tenant_id, product_id, object_type)` for active/non-superseded singleton objects.
- Other object keys are unique within a Product, subject to the type's identity policy.
- Revision numbering is per stable object identity.
- Product version numbering is one sequence per Product.
- A Project link withdrawal does not delete, fork or rewrite Product Cognition.

### 4.3 Document and Git namespace

PC-01B V1.2 uses one Markdown document per Cognition Object, with Object Revision mapped 1:1 to document revision and Git as body authority. Preserve that contract, but namespace documents by stable Product key.

Proposed path shape:

```text
products/{product_key}/pc/{object_type}/{object_key}.md
```

Proposed document key:

```text
pc:{product_key}:{object_type}:{object_key}
```

The final path/key grammar must be reconciled with existing PCGIT path constraints and allowed characters before implementation. Product renames must not silently change stable Product keys or rewrite historical paths.

## 5. Product Cognition relationships

### 5.1 PC-to-PC relationships

PC-to-PC relationships are Product-owned. Both endpoint objects must belong to the same Product in V1. Their relationship revisions retain immutable endpoint identity and endpoint revision references, following PC-01B's endpoint-closure rules.

A cross-Product relationship is not implicitly allowed. If needed later, it requires a separate relationship class and explicit authorization across both Product owners.

### 5.2 PC-to-ProjC implementation relationships

Do not duplicate ProjC facts inside PC. Use the existing ProjC implementation relationship as the authoritative assertion for project implementation facts, with these semantics:

- PC endpoint: a Product-scoped PC object, normally a Product Feature Module or Business Capability.
- ProjC endpoint: a Project-scoped repository module.
- Relationship: `implements` (or a more precise registered subtype if later required).
- Confirmation authority: ProjC / Project authority for the factual claim that a repository module implements a Product concept.
- Product semantic authority: Product Owner / authorized Product approver for the meaning and lifecycle of the PC endpoint.
- Evidence: exact repository, commit, code location, test/build evidence and the referenced PC revision.
- Versioning: the ProjC relationship revision is immutable and tied to the exact PC endpoint identity/revision it asserts against.
- Withdrawal or replacement of a Project–Product link must not erase historical implementation evidence; it should make the current association inactive while preserving the audit trail.

This preserves the existing ProjC principle that `owner_domain='project_cognition'` controls confirmation of implementation facts. It does not grant a Project Lead authority to change Product Vision or approve a Product Capability.

The Product-level retrieval/read model may assemble implementation coverage across all linked Projects, but it is a derived view. It must not become a second writable relationship store.

### 5.3 Product–Project link is not an implementation edge

These are separate facts:

1. `core.product_project_link`: Project is associated with Product.
2. ProjC `implements` relationship: a specific repository module implements a specific Product PC object.

The first does not imply the second. A Product may link a Project before implementation begins; a Project may implement only part of a capability; and one capability may span several Projects.

## 6. Revision, version and publication model

Retain the PC-01B V1.2 invariants unless separately re-approved:

- Object and relationship revisions are append-only.
- One Object Revision maps to one PC document revision.
- Published Cognition Version is immutable.
- Version Member is a complete snapshot, not a delta.
- A Product Version includes the complete set of selected Product Object Revisions and Product-owned Relationship Revisions.
- Every relationship revision in a version must have endpoint revisions closed within that same Product version.
- External ProjC relationship revisions are not silently inserted as PC-owned version members. They are referenced as external evidence/coverage at their own domain/version boundary.
- Product version publication is atomic within the PC database transaction, with the existing Git/PostgreSQL idempotency and reconciliation protocol adapted to Product scope.

A Product Version therefore answers: “What was the formally published Product Cognition at this point?” It does not claim that every linked Project's code was at the same version. Technical implementation state is independently versioned by ProjC and source control.

## 7. Proposal, approval and authorization

### 7.1 Proposal lifecycle

Keep the PC-specific proposal/approval aggregate from PC-01B. A proposal is anchored to:

- `tenant_id`
- `product_id`
- expected Product Cognition version
- proposal content hash
- proposed object/relationship revision members
- source/evidence references
- proposer and timestamps

The approval decision is immutable and anchored to the proposal hash and expected Product version. A stale proposal must be rejected or rebased; it must not publish over a newer Product version.

### 7.2 Approval policy — Owner-approved V1 authority boundary

Current Owner-approved Team-wide collaboration baseline (2026-12-08 update; see [Product-scoped PC Governance and Approval V1](PC-PROD-GOVERNANCE-AND-APPROVAL-V1.md)):

- `core.product_member` has `owner` and `member` roles; Team membership does not automatically grant Product membership.
- Product Owner holds lifecycle and Owner-succession authority. Product Members hold ordinary Product management and business-decision authority; Owner and Member are peers for ordinary decisions.
- The current Owner-approved Team-wide collaboration baseline supersedes the earlier Product-Member-only policy: any active human Team Member in the Product's owning Team may approve/reject and publish ordinary Product PC, subject to the human-only decision context and Product lifecycle controls.
- Product Member rows are not required for ordinary Product PC read, collaboration or confirmation.
- Project Lead and Project Approver do not gain Product PC authority from their Project role or a Product–Project link.
- Team Owner recovery/initial-appointment authority does not automatically grant protected Product lifecycle authority.
- AI agents may draft and submit proposals where permitted; they cannot approve, reject or publish.
- Any active human Team Member of the owning Team may approve/reject a submitted Product PC proposal and publish an approved Product version; one human confirmation is sufficient and author self-confirmation is allowed.
- AI/service principals and Project-only roles cannot approve, reject or publish Product PC.

The Team-wide human confirmation boundary supersedes the earlier Product-Member-only PC-PROD-14A–14C rule. Remaining PC-PROD-14D–14F items and exact Product lifecycle states remain subject to their own review. The existing `core.approver_grant` is Project-scoped and must not be reused for Product PC.

### 7.3 Approval matrix to close

| Action | Proposed authority | Status |
|---|---|---|
| Create/edit draft proposal | Product Member or authorized AI proposer within explicit capability | Proposed |
| Submit proposal | Product Member or authorized AI proposer within explicit capability | Proposed |
| Approve/reject Product PC proposal (L1/L2) | Any active human Team Member of the Product's owning Team | **Owner-approved Team-wide baseline; author self-confirmation allowed** |
| Publish Product Cognition version | Any active human Team Member of the Product's owning Team after approved proposal | **Owner-approved Team-wide baseline; one confirmation sufficient** |
| Confirm ProjC `implements` fact | ProjC confirmation authority | Existing domain boundary; Product policy must not override it |

## 8. KB and evidence integration

KB remains independent and can provide evidence to PC:

- KB document revision or memory revision is referenced by stable identity plus exact revision.
- The source/evidence record records the originating domain, type, ID, revision, locator and content hash where available.
- A KB review approval is not a PC semantic approval.
- A PC proposal may cite KB evidence, but PC publication remains governed by PC approval.
- Project-specific code/test/commit evidence originates in ProjC or source-control evidence and is not re-owned by KB.
- Evidence verification status (verified/refuted/conflicted/unverified) is distinct from Product Cognition lifecycle status and proposal approval.

The KB Team-shared Document/Memory ownership gap remains a separate KB design issue. Product-scoped PC must not solve it by adding KB ownership columns or copying KB content into PC.

## 9. Retrieval and read-model implications

The retrieval contract should distinguish Product semantic scope from Project technical scope:

1. Product PC retrieval is filtered by `tenant_id + product_id`.
2. Project ProjC retrieval is filtered by `tenant_id + project_id`.
3. Product-to-Project traversal follows active `core.product_project_link` records, with historical links available only when explicitly requested.
4. PC↔ProjC traversal follows explicit, versioned relationship references; it must not infer implementation from mere Product–Project association.
5. Retrieval results preserve authority labels: current published, historical published, draft candidate, superseded or speculative.
6. Evidence and relationship paths must distinguish direct from indirect support.
7. Tenant isolation is enforced at every hop; a Product link must not permit retrieval of unrelated tenant records.
8. Product-wide coverage is a derived read model assembled from PC + linked ProjC + evidence. It is not a new domain authority.

## 10. Project scope transition and legacy data

This is a major implementation risk and must not be treated as a simple column rename.

Current PC-01B V1.2 schema and implementation are Project-scoped. The live database contents and the number/meaning of existing PC rows have not been established by this architecture work. Therefore:

- Do not assume there are no PC records.
- Do not assume every Project-scoped PC row can be assigned to exactly one Product.
- Do not auto-copy Product Profile/Vision/Capability objects from every linked Project into a new Product scope.
- Do not select an arbitrary anchor Project.
- Do not publish converted data automatically.
- Preserve legacy IDs and provenance if any transition is eventually approved.

Recommended transition sequence:

1. **Inventory:** inspect every existing PC table, row count, FK, document path, published version, proposal, evidence and runtime consumer. This must be performed against the target environment and pinned source commit.
2. **Classify:** identify records as Product-semantic, Project-specific, duplicate, obsolete, conflicting or unresolvable.
3. **Map:** assign a legacy record to a Product only when Product–Project association and semantic ownership are unambiguous and supported by evidence.
4. **Reconcile:** conflicting duplicates and ambiguous multi-Product ownership require human decisions. No AI auto-merge.
5. **Plan:** historical migration design has been reopened by Owner decision PC-PROD-13 option B on 2026-12-08. See [PC-PROD Legacy Migration Plan V1](PC-PROD-LEGACY-MIGRATION-PLAN-V1.md). The proposed direction is staged, provenance-preserving import into new Product-scoped candidates while leaving legacy Project-scoped rows and Git history immutable. This does **not** supersede PC-01A §6.7 or authorize inventory execution, migration, backfill, dual-write, publication or cutover. Superseding the zero-history-migration rule requires a separate explicit Owner approval.
6. **Execute:** only after an approved migration plan, backups, dry run, rollback plan, data invariants and acceptance tests exist.
7. **Verify:** prove object/revision/version counts, document hash continuity, relationship endpoint closure, proposal/approval history, tenant isolation and retrieval parity.

**No migration strategy is approved by this document.** The current PC-01B zero-history-migration boundary must be reconciled explicitly before any conversion work is authorized.

## 11. Open design decisions

| ID | Decision | Recommendation | Status |
|---|---|---|---|
| PC-PROD-01 | Canonical PC scope | Product `product_id`; ProjC `project_id`; KB independent | **APPROVED — Owner, 2026-12-08** |
| PC-PROD-02 | Product PC approval authority | Any active human Team Member in the Product's owning Team; one human confirmation, author may confirm | **APPROVED — Team-wide collaboration baseline supersedes the earlier Product-Member-only rule** |
| PC-PROD-03 | Multi-Product Project policy | Keep explicit many-to-many links; define cross-Product semantic isolation | Policy pending |
| PC-PROD-04 | Product Feature Module vs Repository Module | Keep distinct PC and ProjC types | Recommended; detailed contract pending |
| PC-PROD-05 | Product PC to Project Goal/Requirement | Explicit versioned references/evidence; no authority transfer | Design pending |
| PC-PROD-06 | Shared KB Document/Memory ownership | Separate KB decision | Out of scope |
| PC-PROD-07 | `page` / `interaction` / `domain_object` taxonomy | Keep Product-semantic defaults; clarify boundary with engineering/project-local artifacts | Design pending |
| PC-PROD-08 | PCGIT Product namespace | Stable Product-key namespacing | Design pending |
| PC-PROD-09 | Legacy Project-scoped PC transition | Inventory first; no blind migration or publication | Design pending |
| PC-PROD-10 | Product-scoped approver grant model | No separate grant in V1; revisit only if non-member reviewers are required | **Not needed for recommended V1; Owner decision pending** |
| PC-PROD-11 | Product version and external ProjC coverage snapshot | PC version owns PC objects/edges; ProjC references remain independently versioned | Design pending |
| PC-PROD-12 | Product PC approval quorum | One eligible Product Member approval in V1; no multi-member quorum | **APPROVED 2026-12-08 (PC-PROD-14C)** |
| PC-PROD-13 | Legacy PC migration policy | Reopened for design by Owner; staged provenance-preserving import is proposed, but PC-01A §6.7 remains effective until separately superseded | **Design in progress; execution prohibited** |
| PC-PROD-14 | Reconcile PC-01B Q-PC-08 with Product-scoped PC authorization | Apply Team-wide human collaboration baseline; preserve Product lifecycle and protected-operation controls | **Team-wide baseline supersedes 14A–14C; remaining 14D–14F require separate review where still applicable** |

## 12. Non-goals and implementation gate

This document does not authorize:

- Any SQL migration or schema modification.
- Any change to `ai-pm` application services, API routes, retrieval or authorization code.
- Any live database query or data mutation.
- Any Product/Project association change.
- Any automatic conversion, merge or publication of existing PC data.
- Any Product Cognition approval or KB publication.
- Any change to Task, WorkPackage, Milestone, Run, Delivery, Review or Acceptance semantics.

Before implementation, the Owner must approve the detailed logical model, Product authorization model, taxonomy dispositions, PC↔ProjC relationship contract, retrieval behavior and legacy transition plan. Then prepare a separate physical schema/API design and implementation task set.

## 13. Source baselines

This model is informed by the existing AI-PM implementation and PC-01B V1.2 design. The following canonical source documents must be read together before physical design:

- [PC-01B overview and decisions](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/product-cognition/pc-01b/pc-01b-00-overview-and-decisions-v1.1.md)
- [PC-01B domain model and lifecycle](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/product-cognition/pc-01b/pc-01b-01-domain-model-and-lifecycle-v1.1.md)
- [PC-01B core tables](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/product-cognition/pc-01b/pc-01b-02-core-tables-object-relationship-v1.1.md)
- [PC-01B version members and endpoint closure](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/product-cognition/pc-01b/pc-01b-03-version-member-and-closure-v1.1.md)
- [PC-01B governance and traceability](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/product-cognition/pc-01b/pc-01b-04-governance-traceability-v1.1.md)
- [PC-01B storage and cross-domain integration](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/product-cognition/pc-01b/pc-01b-05-storage-cross-domain-v1.1.md)
- [PC-01B constraints and implementation verification](https://github.com/Idevance/ai-pm/blob/master/docs/architecture/product-cognition/pc-01b/pc-01b-06-constraints-and-implementation-v1.1.md)
- [Product aggregate and Product–Project association — migration 0038](https://github.com/Idevance/ai-pm/blob/master/migrations/0038_org_model_phase1.sql)
- [Product membership — migration 0040](https://github.com/Idevance/ai-pm/blob/master/migrations/0040_product_membership.sql)
- [Product link withdrawal — migration 0047](https://github.com/Idevance/ai-pm/blob/master/migrations/0047_product_link_withdraw.sql)
- [Product stable key — migration 0049](https://github.com/Idevance/ai-pm/blob/master/migrations/0049_product_key.sql)




### 13.1 PC-01B V1.2 compatibility and supersession

The seven PC-01B source files were reviewed at `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`. Their source blobs are recorded in the central migration review. PC-01B remains a detailed historical design input, not the current target physical schema:

- **Superseded:** its Project-scoped `project_id` ownership for PC objects, revisions, relationships, versions, proposals, documents and write ledger. Owner decision PC-PROD-01 makes PC Product-scoped by `product_id`; ProjC remains Project-scoped.
- **Retained as compatible design principles:** stable object/relationship identity, append-only revisions, complete immutable published snapshots, endpoint closure, proposal/member anchoring, immutable approval facts, source/evidence separation, Git/PostgreSQL idempotency and reconciliation, same-transaction audit/outbox, deterministic CAS and tenant isolation.
- **Requires adaptation:** all composite keys/FKs and uniqueness scopes must be Product-scoped; PC↔ProjC relationships cross Product/Project scope and must validate the Product–Project association without transferring ownership; document/Git namespace must be Product-addressed.
- **Superseded governance assumption:** PC-01B's Project Lead/Approver gate is not carried forward. The current Team-wide collaboration baseline allows any active human Team Member in the owning Team to confirm and publish ordinary Product PC, including author self-confirmation; AI/service principals remain barred.
- **Not approved by migration:** PC-01B V1.2 itself records pending Product Owner final review and historical R1–R5 follow-up. Its DDL, migration sequence, table count and Project-scoped FK matrix are not adopted as Product-scoped implementation instructions.

The source baseline therefore remains a compatibility source with scope conflicts, not a source to mechanically port. Any physical schema, migration, API or consumer cutover requires a separately approved Product-scoped design and implementation authorization.

## 14. PC-PROD-13 migration design addendum

Owner selected PC-PROD-13 option B on 2026-12-08: reconsider historical migration and prepare a plan, without executing it. The detailed proposal is maintained separately in [PC-PROD Legacy Migration Plan V1](PC-PROD-LEGACY-MIGRATION-PLAN-V1.md). The recommended planning baseline is Strategy C: immutable legacy Project-scoped source plus provenance-preserving Product-scoped import candidates, followed by explicit human reconciliation and normal Product publication governance. This historical recommendation is superseded for current planning by the Owner's 2026-12-16 confirmation that the system is unreleased and has no historical business data requiring preservation. Do not execute its staged-import strategy unless new evidence is found and the Owner explicitly reopens the matter. No runtime inventory, database access, schema/code changes, migration, backfill, dual-write, publication or cutover is authorized by this historical document.
