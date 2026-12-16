# Product Cognition (PC) Logical Model and DomainRef Contract V1

- Date: 2026-12-16
- Status: **WP-0 OWNER-APPROVED LOGICAL DESIGN — 2026-12-16; implementation not authorized**
- Canonical domains: `pc` = Product Cognition; `projc` = Project Cognition
- Documentation authority: `Idevance/dev-ai-om`
- Implementation authority: `Idevance/ai-pm`
- Inputs: PC / ProjC Domain Naming Owner Decision Record; Product-scoped PC Data Model V1; PC-PROD Governance and Approval V1; PC Context and Reference Contract V1; ProjC Data Model and Governance Baseline V1; PC↔ProjC D-1…D-5 and P-1…P-5 decisions.

> This document closes the WP-0 logical design proposal and packages remaining Owner choices. It does not authorize Rust/API/schema/DDL/migration/test/runtime changes, data migration, backfill, cutover, deployment or PR merge. Existing physical/API decisions P-1…P-5 remain design-only.

## 1. Canonical domain model

There are exactly two Cognition domains:

| Domain | DomainRef target_domain | Canonical owner | Owns |
|---|---|---|---|
| Product Cognition (PC) | `pc` | `(tenant_id, product_id)` | Product meaning, vision, business domains/capabilities, Product feature semantics, actors, scenarios, business processes/rules and Product decisions |
| Project Cognition (ProjC) | `projc` | `(tenant_id, project_id)` | Project/repository identity and technical reality: repositories, technology stacks, repository modules, technical observations and implementation assertions |

KB remains an independent Knowledge Base domain. Analysis coordinates discovery and evidence workflows but does not become a third Cognition authority. There is no PC-J domain. Historical labels may remain in historical records only; they are not valid canonical DomainRef values.

Domain identity and physical schema names are separate layers. The canonical wire value `pc` does not imply that existing project-scoped `pc.*` tables are Product-owned. P-1's separate Product namespace direction (provisionally `pcprod.*`) remains in force until a separate Owner decision changes it. Existing project-scoped `pc.*` is not Product PC and must not be used as its resolver fallback. The existing `projc.*` model is the canonical Project Cognition implementation direction.

## 2. Ownership and aggregate boundaries

### 2.1 Product PC aggregate

The Product aggregate owner anchor is `(tenant_id, product_id)`, with `product_id` resolving to the existing `core.product` identity. Product PC has no anchor Project and no per-Project overlay.

Every Product-owned PC lifecycle record is scoped to the same Product:
- cognition object identity;
- append-only object revisions;
- Product-wide cognition versions and complete version members;
- Product-owned PC-to-PC relationship identity and immutable relationship revisions;
- proposal and immutable proposal member set;
- approval/decision record and publication receipt;
- source and evidence associations;
- conflict/freeze records;
- document identity/revision content metadata;
- write-operation/idempotency and recovery ledger;
- audit and outbox events.

All tenant-owned rows carry tenant identity and must have database-enforced integrity to the same Product tenant. A standalone tenant filter plus a separate Product FK is insufficient if it cannot prove the tenant/Product pair. Team ownership is derived from the Product's owning Team; do not duplicate `team_id` on every PC row without a separately demonstrated integrity/query need.

Product deletion/archival must not cascade-delete published Cognition history. Product lifecycle and retention behavior remain governed by Product lifecycle policy.

### 2.2 ProjC aggregate

ProjC remains owned by `(tenant_id, project_id)`. Its object/revision, document, version/member, proposal/approval, source/evidence, relationship/revision, conflict and write-operation aggregates remain independent from PC.

The existing `pc.*` project-scoped implementation is a legacy implementation footprint, not a second canonical domain and not Product PC. The target ownership for project/repository cognition is ProjC. The already-existing `projc.*` model is the target canonical ProjC namespace. Any retirement, replacement or removal of old project-scoped `pc.*` code/schema must be separately sequenced and approved; do not silently rename tables or infer a data migration.

### 2.3 Analysis and KB

Analysis findings/reports/runs are workflow and evidence-producing records, not PC or ProjC aggregate members merely because they contain cognition-shaped findings. A finding becomes formal PC or ProjC truth only through that domain's own proposal, human decision and publication chain.

KB owns documents, memories, revisions and source material independently. PC/ProjC may cite exact KB revisions as evidence; KB publication does not approve PC/ProjC semantics, and PC/ProjC publication does not publish KB content.

## 3. Product PC lifecycle and invariants

### 3.1 Object and revision

- A PC object has a stable identity within one Product.
- Revisions are append-only and belong to exactly one object/Product.
- A revision is a candidate until included in a formally published Product version.
- Singleton constraints for Product Profile and Product Vision are Product-scoped, never Project-scoped.
- Object type taxonomy remains the Product semantic taxonomy. A Product `feature_module` is not a ProjC `repository_module`; business/domain language is not automatically code or database structure.
- `page`, `interaction` and `domain_object` remain Product-owned only when they describe customer/Product semantics; project-internal tooling UI and code-level structures remain in their owning technical domain. This taxonomy boundary still needs final classification before physical schema freeze.

### 3.2 Version and publication

- A Product Cognition version is one Product-wide ordered publication snapshot.
- A published version is immutable and contains a complete set of selected Product object revisions and Product-owned relationship revisions, not a delta.
- Each member must belong to the same tenant and Product as the version.
- Product PC-to-PC relationship endpoint closure is validated within the same Product publication snapshot.
- External ProjC relationships are not PC version members; they remain ProjC-owned facts and may be referenced by derived coverage/read models.
- A revision is historically published only when the exact object/revision pair is a member of at least one successfully published Product version (P-2).
- The current published head is derived from the latest published Product version under a deterministic Product-wide ordering. A mutable draft/current pointer is never publication proof.
- A newer published revision can make an older pinned target superseded for current coverage (D-5), but never rewrites the old ProjC assertion or changes its pinned revision.
- Product version ordering, archived-version participation, missing-member semantics and duplicate-member constraints remain physical-contract closure items.

### 3.3 Proposal, approval and publication

The Product PC formal path is:

1. Authorized human or AI/service caller creates or updates a draft candidate within its allowed execution capability.
2. A proposal captures Product identity, expected current Product version, immutable member set, canonical content hash, proposer and timestamps.
3. Submission freezes the proposal member set and approval anchor.
4. A human Team Member of the Product's owning Team approves or rejects the exact proposal hash and expected version.
5. Publication validates the approval, lifecycle gates, expected version/CAS, conflicts and immutable member set; it writes the complete published version, audit/outbox facts and idempotency receipt atomically.
6. Replays return the prior receipt; stale proposals fail rather than overwriting a newer Product version.

Governance baseline:
- Team is the ordinary collaboration boundary; Tenant is the hard isolation boundary.
- Any active human Team Member of the Product's owning Team may perform ordinary Product PC confirmation/publication. One human confirmation is sufficient; author self-confirmation is allowed.
- AI agents and service principals may draft/propose where explicitly permitted but cannot approve, reject or publish as a human.
- No per-object ACL, Product-Member-only ordinary read gate, approver quorum or second-person approval is introduced by this baseline.
- Protected Product lifecycle operations retain their separate lifecycle gates.
- Product–Project association is provenance/association, not a read grant or ownership transfer.

This follows the current Team-wide Knowledge and Access baseline and supersedes historical Product-Member-only approval wording. The source implementation is not presumed to match this target policy.

## 4. DomainRef wire contract

### 4.1 Canonical shape

DomainRef retains the existing four-field shape:

| Field | Meaning |
|---|---|
| `target_domain` | Canonical owning domain identifier |
| `target_type` | Type key registered by that domain |
| `target_id` | Stable object identity |
| `target_revision_id` | Optional exact immutable revision identity |

The two canonical Cognition domain identifiers are exactly `pc` and `projc`. Knowledge Base remains a separate registered domain; the pinned AI-PM registry currently uses the wire value `knowledge_base`, which is preserved unless a separate Owner decision changes it. Other non-Cognition registered domains retain their existing identifiers. Do not use `pc_product`, `project_cognition`, `product_cognition`, `pc-j` or `pc_j` as new canonical Cognition wire values.

A missing revision is explicit: a reference without `target_revision_id` identifies an object, not a historically published revision. A consumer requiring a published snapshot must require the exact revision and validate its publication proof. Do not invent or silently substitute a revision.

### 4.2 Registry and resolver rules

| target_domain | Registry owner/read port | Owner scope | Required resolution |
|---|---|---|---|
| `pc` | Product PC service/read port; physical namespace provisionally `pcprod.*` | `tenant_id + product_id` | Resolve only Product-owned PC object/revision; independently authorize Product visibility and verify exact Product ownership |
| `projc` | ProjC service/read port; canonical physical model `projc.*` | `tenant_id + project_id` | Resolve only Project-owned ProjC object/revision; independently authorize Project/Team visibility |
| `knowledge_base` | KB service/read port | KB's approved owner scope | Resolve only KB document/memory/source identity and exact revision under KB policy |

Mandatory negative rules:
- `pc` never resolves to existing project-scoped `pc.*`.
- `projc` never falls back to Product PC or legacy `ai.cognition_item`.
- No cross-domain fallback based on a matching UUID, type string or table name.
- No untyped generic SQL resolver that chooses a physical table from caller-supplied strings.
- Unknown domain/type, inaccessible owner, missing object, wrong owner and unpublished revision must produce stable safe outcomes; inaccessible and nonexistent targets must not leak Product existence to an unauthorized caller.
- A reference channel marked ReadOnly describes its write capability, not blanket permission to read every object or enable graph traversal.

### 4.3 Legacy cognition path

The legacy `ai.cognition_item` and `/v1/pm/projects/{id}/cognition*` workflow is not Product PC and must not become a fallback for `pc` or `projc`. It must be explicitly classified as legacy Project cognition, retired, or replaced by ProjC in a separately planned API/consumer change. Until then it is a distinct legacy path, not a canonical third Cognition domain.

### 4.4 Scope and identity validation

- DomainRef identifies the target owner; it does not itself grant access.
- Resolver derives owner scope from the persisted target and checks caller access against that owner.
- Product PC operations require explicit Product identity unless an already-defined context rule unambiguously selects exactly one eligible Product. A Project linked to multiple Products requires explicit selection; no first-link-wins, fan-out or implicit merge.
- A Product–Project link does not grant Product read access. Team membership at the owning Team is the ordinary read/collaboration boundary.
- Cross-domain relationship creation performs independent checks for both endpoints and any required association. Authorization to the source Project does not imply authorization to the target Product.
- Persisted references retain exact target identity and, when semantically required, exact revision identity. Resolution must not silently retarget to a newer revision.

## 5. PC↔ProjC implements boundary

The `implements` assertion is owned and formally confirmed by ProjC, because it asserts a Project/repository implementation fact. It references a Product-owned PC object; it does not become a PC-owned relationship.

- Source endpoint: Project-owned ProjC `repository_module` and exact eligible revision.
- Target endpoint: Product-owned PC object (normally `feature_module` or `business_capability`) and exact historically published Product revision.
- Confirmation authority: ProjC relationship authority and its existing proposal → human approval → version publication chain.
- Product semantic authority remains the PC publication chain; a ProjC confirmation cannot edit or publish Product PC.
- Product–Project association is required for a new Project-originated `implements` assertion, but is not itself an implementation edge or read grant.
- At draft and formal publication, the server derives `target_product_id` from the resolved PC endpoint and `product_project_link_id` from the exact active association row. Caller-supplied values are not authoritative.
- Publication revalidates the exact association and endpoints under the approved association-first lock protocol (P-5).
- The immutable ProjC assertion pins the exact PC revision and association instance. Link withdrawal changes current association status; it does not delete or rewrite historical assertion.
- A later Product revision can make the pinned target superseded for current coverage; it does not retarget the old assertion (D-5).
- Re-linking creates a new association instance; a new assertion is required for current coverage.

No second confirmation authority is created in PC. The Product PC read model may derive implementation coverage from published ProjC assertions, but it is read-only and derived.

## 6. Event, audit and retrieval boundaries

- Product PC events are Product-addressed and carry typed/versioned DomainRefs; Product ID is the aggregate owner anchor.
- An origin Project is optional provenance only and never substitutes for Product ownership or authorization.
- ProjC events are Project-addressed and retain ProjC relationship confirmation authority.
- KB events remain KB-addressed.
- Analysis may coordinate workflows and emit analysis lifecycle events but cannot publish on behalf of PC/ProjC.
- Retrieval preserves domain owner filters: PC by tenant + Product; ProjC by tenant + Project; KB by its own approved scope.
- Cross-domain traversal follows explicit typed references and authorized relationship edges. A Product–Project association alone must never imply an implements edge.
- Direct evidence, indirect traversal and derived coverage remain distinguishable; no resolver or retrieval result may erase authority/provenance.

## 7. Proposed acceptance invariants for WP-0

1. Exactly two Cognition domain identifiers exist: `pc` and `projc`.
2. Product PC owner anchor is tenant + Product; ProjC owner anchor is tenant + Project.
3. `pc` cannot resolve to project-scoped `pc.*`; `projc` cannot resolve to Product PC or legacy cognition.
4. Every resolver path enforces owner scope and authorization independently of DomainRef contents.
5. Exact historical Product revision eligibility is proven by published-version membership.
6. Product–Project association never grants read permission and never implies implementation.
7. ProjC alone confirms `implements`; Product PC publication remains independent.
8. AI/service principals cannot perform human approval or publication in either Cognition domain.
9. Historical assertions and revisions are immutable; no automatic retargeting on newer Product publication or link re-creation.
10. Legacy `ai.cognition_item` remains explicit and cannot be reached by generic fallback.
11. KB remains independent; Analysis remains a coordinator/evidence workflow, not a Cognition authority.
12. All cross-domain event and retrieval outputs preserve owner and provenance.

These are design acceptance criteria, not executed tests.

## 8. Owner decisions recorded — WP-0 approved

| ID | Decision required | Current proposal / constraint |
|---|---|---|
| O-1 | Confirm Product PC physical namespace | P-1 approved a separate namespace provisionally `pcprod.*`; confirm exact schema name or explicitly retain it as provisional through WP-1. Do not repurpose current project-scoped `pc.*`. |
| O-2 | Decide disposition of legacy project-scoped `pc.*` implementation | Target ownership is ProjC and canonical model is `projc.*`; choose a separately sequenced retirement/replacement plan. No data exists per Owner direction, but code/schema removal scope still needs explicit approval. |
| O-3 | Confirm Product PC taxonomy boundary | Confirm the conditional Product ownership of `page`, `interaction`, `domain_object` and any remaining taxonomy items before physical freeze. |
| O-4 | Confirm Product version ordering and archived-version semantics | Define total ordering, latest published selection, archive participation, missing object member behavior and uniqueness before WP-1/WP-2. |
| O-5 | Confirm Product lifecycle/delete/retention interaction | Product archival/deletion must not cascade-delete published cognition history; exact allowed state transitions and retention need Product lifecycle alignment. |
| O-6 | Confirm Product context selection behavior | Preserve explicit Product selection for multi-Product Project context; confirm exact UX/API behavior when zero or one eligible linked Product exists. |
| O-7 | Confirm legacy cognition API disposition | Classify `ai.cognition_item` and `/v1/pm/projects/{id}/cognition*` as legacy/retire/replace; never alias them to canonical `pc` or `projc`. |
| O-8 | Confirm exact Team/Tenant authorization application | Adopt Team-wide ordinary human collaboration and Tenant hard isolation; define how AI execution capability is scoped without granting AI human confirmation. |

**Owner approval:** On 2026-12-16, the Owner replied “go” to the eight recommendations in the preceding review. This records acceptance of O-1…O-8 in the recommendation direction shown above. Where an item requires exact physical or implementation mechanics (for example Product lifecycle states, Team-membership race serialization, or legacy API removal sequence), those mechanics remain design work items and are not implied to be implemented. Existing approved D-1…D-5, P-1…P-5 and Team-wide access direction remain unchanged.

## 9. WP-0 exit and next work

WP-0 is **OWNER-APPROVED** for the logical model and accepted O-1…O-8 directions as of 2026-12-16. The approval is design-only. Exact physical mechanics are handed to WP-1 and subsequent work packages.

After Owner approval:
- WP-1 freezes Product PC physical schema, owner FKs, uniqueness, indexes, immutable history and version-membership contract.
- WP-2 freezes typed Product PC resolver/read-port behavior and safe error mapping.
- WP-3 freezes ProjC association provenance constraints.
- WP-4 freezes exact ProjC REST wire schemas.
- WP-5 closes transaction/deadlock matrix.
- WP-6 defines executable acceptance tests.
- WP-7 independently reviews readiness and requests separate implementation authorization.

No implementation may begin merely because this WP-0 package is written.

## 10. Authorization boundary

This package authorizes documentation/design work only. It does not authorize:
- code, API, registry, resolver, retrieval, frontend, MCP or event implementation;
- SQL, schema, constraint, trigger or migration changes;
- database queries or mutation;
- data migration, backfill, dual-write, compatibility runtime, cutover or deployment;
- tests/CI requiring implementation changes;
- PR creation or merge.

All canonical cross-repository semantics remain owned by `Idevance/dev-ai-om`. Project repositories may retain implementation-specific instructions, but must point to this central authority rather than define competing Cognition contracts.
