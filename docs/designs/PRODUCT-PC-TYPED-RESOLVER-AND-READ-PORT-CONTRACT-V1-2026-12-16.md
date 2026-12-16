# Product PC Typed Resolver and Read-Port Contract V1 (WP-2)

- Date: 2026-12-16
- Status: **WP-2 DESIGN-COMPLETE — 2026-12-16 (design only); implementation not authorized**
- Canonical domains: `pc` = Product Cognition; `projc` = Project Cognition
- Product PC physical namespace: `pcprod.*` (WP-1 design)
- ProjC physical namespace: `projc.*`
- Governing repository: `Idevance/dev-ai-om`
- Implementation baseline reviewed: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`

> Design only. This document does not authorize code, API, registry, resolver, SQL, schema, migration, test, database, frontend, MCP, runtime, deployment, PR or merge changes.

## 1. Purpose and scope

WP-2 freezes how a DomainRef is dispatched to the correct owning domain, how a caller is authorized against that domain's owner scope, how exact revisions and published-version membership are proven, and how safe errors are returned.

In scope:
- Domain registry semantics for Product PC and ProjC.
- Typed read-port boundary and domain-specific resolver inputs/outputs.
- Product/Project owner-context selection and authorization.
- Exact revision, published-history and latest-published-head semantics.
- Stable safe error mapping and non-disclosure.
- Legacy cognition isolation and resolver negative rules.

Out of scope:
- Product PC DDL, table implementation or Git/DB content retrieval implementation (WP-1).
- ProjC association provenance physical schema (WP-3).
- ProjC REST route schemas (WP-4).
- Transaction/lock execution changes (WP-5).
- Executable test implementation (WP-6).
- Code, migrations, API changes or implementation authorization.

## 2. Source baseline findings

Read-only review at the pinned AI-PM baseline found:

| Source | Blob SHA | Current fact | WP-2 consequence |
|---|---|---|---|
| `crates/kb-pc-contracts/src/registry.rs` | `fc7e1a43b49aaccde610bf0a85d34f466c7cc68e` | `ProductCognition.as_str() = "pc"`; `ProjectCognition.as_str() = "project_cognition"`; ProjectCognition channel is ReadOnly | Keep `pc`; change canonical ProjC wire value to `projc`; retain existing read-only channel semantics unless separately changed |
| `crates/kb-pc-contracts/src/domain_ref.rs` | `f8b22fd829c900fc6d4f7baeddd2872327289916` | Four-field DomainRef uses `target_revision_id`; no service field | Preserve exact four-field wire shape; do not add service/owner fields |
| `crates/pm-application/src/reference_targets.rs` | `3881df669926543ffcab0cbba0e3fd382fc91ed9` | `pc` and most `project_cognition` targets map to project-scoped `pc.cognition_object`; legacy `cognition_item` maps to `ai.cognition_item` | Current generic physical mapping is unsafe for the new two-domain model; replace with typed ports, not table-name patching |
| `crates/pm-application/src/product.rs` | `a52a749c68914810737f39af366c625cf2eab757` | Product profile read requires TrustedHuman and active human membership in owning Team; Product Member roster is separate responsibility data | Reuse Team membership as ordinary Product read boundary; Product Member role is not an ACL |
| `crates/pm-application/src/authz.rs` | `c81b9ea379d9add8febee82551625d5dc6ebfa8a` | Shared active-human-Team-member predicate; project visibility has TrustedHuman/ExplicitGrant distinctions | Reuse owner-domain authorization semantics, but do not reuse Project authorization for Product |
| `apps/pm-api/src/knowledge_services.rs` | `370c77fd10f167a002f44f8929c87960e8282778` | Existing `/v1/pc/objects` and `/v1/pc/proposals` require `project_id`; ProjC object routes require `project_id` | Existing PC routes are project-scoped legacy surfaces; Product PC requires explicit Product context in its future API contract |
| `crates/pm-infrastructure/src/repo_kb_pc_query.rs` | `23bc6bf65dff6a9bd00f22aa17fc7afc5acdac42` | Current PC queries read `pc.*` by `tenant_id + project_id`; ProjC queries read `projc.*` by `tenant_id + project_id` | Do not reuse legacy PC query functions for Product PC |
| `crates/pm-application/src/projc/relationship.rs` | `23bfcda9d696fac01fa10eac6612c01939adee0f` | ProjC relationship endpoint resolution directly probes shared schemas and currently has a cross-domain endpoint path | Cross-domain endpoint resolution should depend on typed owner-domain read ports; preserve ProjC confirmation authority |
| `crates/pm-application/src/pc/publish.rs` | `f82d3f8f773a6b973d7c620478e2f4344bf01359` | Existing PC publication is project-keyed and uses `pc.cognition_version` | Existing publication implementation is not the Product PC read authority |

This is static source review only. No database was queried and no code/test/runtime was changed.

## 3. Canonical DomainRef and registry contract

### 3.1 Wire shape

Preserve exactly:

```json
{
  "target_domain": "pc",
  "target_type": "feature_module",
  "target_id": "<stable-object-id>",
  "target_revision_id": "<exact-revision-id-or-null>"
}
```

No `service`, `product_id`, `project_id`, `tenant_id`, schema name, table name, or authorization claim is added to DomainRef. Owner context and caller identity are resolver inputs, not reference payload fields.

### 3.2 Domain dispatch

| Wire value | Domain | Owning service/read port | Owner scope | Physical authority |
|---|---|---|---|---|
| `pc` | Product Cognition | Product PC typed read port | `tenant_id + product_id` | `pcprod.*` |
| `projc` | Project Cognition | ProjC typed read port | `tenant_id + project_id` | `projc.*` |
| `knowledge_base` | Knowledge Base | Existing KB read port | KB's existing approved owner scope | `kb.*` / approved KB port |

Other already-registered non-Cognition domains retain their existing registry entries and behavior. WP-2 does not silently rename or redesign unrelated domains.

**KB wire-value boundary:** the pinned code uses `knowledge_base`, while some newer central prose abbreviates the domain as `kb`. This WP-2 package preserves the existing `knowledge_base` wire value. Any change to the KB wire identifier requires a separate explicit Owner decision and synchronized contract update; it is not bundled into PC/ProjC naming.

### 3.3 Type registry

- Product PC accepts only the 14 stable Product type keys approved in WP-1: `product_profile`, `product_vision`, `business_domain`, `business_capability`, `feature_module`, `feature`, `actor`, `scenario`, `business_process`, `page`, `interaction`, `domain_object`, `business_rule`, `product_decision`.
- ProjC accepts only its registered Project cognition type keys. Current baseline types include `repository`, `tech_stack`, and `repository_module`; additions require a central registry change.
- KB accepts only types declared by the existing KB registry/read port.
- A matching type string in another domain does not make the target valid. Unknown type is rejected; no default type mapping exists.
- Type metadata must declare revision requirement, allowed owner scope, formal-publication requirement by use case, and whether the type is eligible as a PC↔ProjC relationship endpoint.

### 3.4 Channel state

- `pc`: Open for authorized Product PC references.
- `projc`: ReadOnly for generic cross-domain DomainRef resolution, preserving the existing ProjectCognition channel capability. ProjC's own internal proposal/approval/publication commands remain governed by ProjC service authorization and are not disabled by this read-channel label.
- `knowledge_base`: retain current KB channel behavior.
- `project_cognition` is not a new alias for `projc`; after the canonical rename it is an unknown/retired wire value and must not be accepted as a fallback.

## 4. Typed read-port boundary

### 4.1 Dispatch rule

The resolver parses `target_domain` through the central registry and dispatches to a compile-time typed port:

- `pc` → `ProductCognitionReadPort`
- `projc` → `ProjectCognitionReadPort`
- `knowledge_base` → existing KB read port

The caller cannot choose a schema, table, SQL fragment, service name or physical backend. No dynamic SQL table selection is allowed for Cognition resolution. A port may use its own repository implementation internally.

### 4.2 Product PC read-port operations

The Product PC read port must expose typed operations equivalent to:

- `resolve_object(owner, object_id)`
- `resolve_exact_revision(owner, object_id, revision_id)`
- `resolve_object_revision(owner, object_id, revision_policy)`
- `get_latest_published_product_version(owner)`
- `resolve_object_member_in_version(owner, version_id, object_id)`
- `resolve_exact_published_revision(owner, object_id, revision_id)`

The `owner` value is a server-validated `ProductOwner { tenant_id, product_id }`, never caller-provided tenant identity. The port returns typed object/revision records and provenance, not arbitrary database rows.

### 4.3 ProjC read-port operations

The ProjC port has the analogous Project owner input:

`ProjectOwner { tenant_id, project_id }`

It resolves only `projc.*` records under the exact tenant/project composite owner. It never queries `pc.*`, `pcprod.*`, or `ai.cognition_item`.

ProjC endpoint resolution must not directly probe Product PC physical tables. For a PC endpoint, it calls Product PC's typed read port with a server-derived Product owner and applies the Product revision policy. The ProjC command remains the owner of the `implements` assertion and its formal approval/publication chain.

### 4.4 Typed request/result model (contract pseudocode)

The orchestration boundary receives an authenticated caller and an explicit owner context. It must not accept a caller-constructed `ProductOwner` as proof of authorization.

```rust
struct ProductOwner {
    tenant_id: Uuid, // copied from authenticated server context
    product_id: Uuid,
}

struct ProjectOwner {
    tenant_id: Uuid, // copied from authenticated server context
    project_id: Uuid,
}

enum RevisionPolicy {
    ObjectOnly,
    CurrentWorkingRevision,
    ExactRevision { revision_id: Uuid },
    ExactPublishedRevision { revision_id: Uuid },
    LatestPublishedObjectRevision,
    LatestPublishedProductVersion,
}

struct PublicationProof {
    version_id: Uuid,
    version_no: i64,
    snapshot_hash: String,
}

struct ResolvedPcObject {
    owner: ProductOwner,
    object_id: Uuid,
    object_type: String, // registry-validated
    lifecycle_state: String,
    current_revision_id: Option<Uuid>, // informational only; never formal proof
}

struct ResolvedPcRevision {
    owner: ProductOwner,
    object_id: Uuid,
    revision_id: Uuid,
    revision_no: i64,
    content_hash: String,
    git_commit_sha: String,
    canonical_path: String,
    publication_proofs: Vec<PublicationProof>,
}
```

Typed port operations (language-neutral async signatures; not implementation code):
- `ProductProjectAccessPort.authorize(caller, project_id, product_id) -> ProductOwner`: validates authenticated tenant and caller visibility in the active Project context, then verifies an active Product–Project association for the exact `(tenant_id, product_id, project_id)` tuple. Product PC read access is inherited by every actively associated Project; it is not restricted to Product Team human members.
- `ProductCognitionReadPort.resolve_object(owner, object_id) -> ResolvedPcObject`.
- `ProductCognitionReadPort.resolve_revision(owner, object_id, revision_policy) -> ResolvedPcRevision`.
- `ProductCognitionReadPort.latest_published_product_version(owner) -> PublicationProof`.
- `ProjectAccessPort.authorize(caller, project_id) -> ProjectOwner`: applies the existing Project visibility policy.
- `ProjectCognitionReadPort.resolve_object(owner, object_id) -> ResolvedProjCObject`.
- `ProjectCognitionReadPort.resolve_revision(owner, object_id, revision_policy) -> ResolvedProjCRevision`.

The orchestrator performs authorization before target lookup. The data read port rechecks the owner composite key on every query; it does not trust a prior unscoped lookup. Internal return types carry owner anchors and provenance, but DomainRef remains the four-field wire type.

### 4.5 Service ownership and read-channel separation

- The registry owner service for `projc` remains Platform in V1, matching the current `ProjectCognition` registry and the current `pm-application::projc` module. This WP does not create a new deployable ProjC service boundary.
- The `projc` DomainRef channel remains ReadOnly for generic cross-domain reference consumers. That flag governs what an external reference consumer may do; it does not disable ProjC's own internal proposal/approval/publication commands. Those commands continue to use ProjC's human approval and publication gates.
- The registry channel flag must not be used as a substitute for caller authorization or command-level write authorization.

### 4.6 No generic cross-domain resolver

A generic orchestration layer may dispatch to typed ports, but it must not:
- accept a physical table/schema from a caller;
- construct SQL from `target_type` or any other reference string;
- infer the domain from UUID shape or type-name similarity;
- fall back from a failed PC lookup to ProjC, old `pc.*`, or `ai.cognition_item`;
- treat Product–Project association as a read grant.

## 5. Owner context and authorization

### 5.1 Product PC

A Product PC resolution request carries:
- authenticated principal ID;
- authenticated tenant ID and server-derived caller scope/auth mode;
- explicit Product ID from the active Product context or a trusted persisted owner anchor;
- DomainRef.

Authorization:
1. Require an explicit, authenticated Project context and apply the existing Project visibility policy to the caller, including AI/service callers under their own authenticated identity and grants.
2. Resolve the Project within the authenticated tenant.
3. Verify an active Product–Project association for the explicitly selected Product and Project; the association must belong to the same tenant.
4. Confirm the Product owner anchor is exactly `(tenant_id, product_id)`.
5. Only then resolve the target object/revision under that Product. Every Project with an active association receives the same Product PC read access; no per-Project Product PC ACL is introduced.

Product Member role (`owner` / `member`) remains responsibility/roster metadata and is not the read ACL. Under this Owner direction, an active Product–Project association grants the Project access to that Product's PC read surface. This grant is at Project scope: an individual caller must still be authorized to access the Project under the existing Project visibility policy.

If a Project is associated with multiple Products, a PC operation originating from that Project must supply an explicit Product selection. Do not choose the first Product, fan out to every Product, or merge Product contexts. A withdrawn/inactive association does not grant access.

### 5.2 ProjC

ProjC resolution carries authenticated principal, tenant, caller scope and explicit Project ID. It applies the existing Project visibility policy (`require_project_visible`) and then resolves only the exact `(tenant_id, project_id)` owner scope.

Product Team membership does not imply visibility into a Project. Product PC read access through a Project requires both caller authorization for that Project and an active association to the selected Product. ProjC continues to use Project visibility independently.

### 5.3 Trusted persisted owner anchors

For a persisted ProjC `implements` assertion, `target_product_id` and `product_project_link_id` are server-derived provenance anchors under the approved P-3 direction. A consumer may use these persisted anchors as resolver context only after it has independently authorized the Project assertion and then independently verified the caller's Project visibility and the exact Product–Project association. For ordinary Product PC reads, the association must be active; formal historical assertion handling follows the separately specified D/P decisions.

No client-supplied Product ID or association ID is authoritative for relationship publication.

### 5.4 Non-disclosure

For Product or Project owner scopes, inaccessible and nonexistent owner resources must be indistinguishable to callers who are not authorized for that owner. The public result is the same NotFound outcome. Internal audit/diagnostics may retain a reason code without returning cross-owner existence information.

## 6. Revision and publication semantics

The resolver must not collapse object identity, current draft revision and formal published history into one implicit lookup.

### 6.1 Explicit revision policies

Every read-port call chooses one of these policies:

| Policy | Meaning | Eligibility |
|---|---|---|
| `ObjectOnly` | Resolve stable object identity only | No revision is implied or substituted |
| `CurrentWorkingRevision` | Resolve the object's current working revision | Requires an authorized owner context; not valid as formal evidence |
| `ExactRevision` | Resolve exactly the supplied revision ID | Must belong to the same object and owner; no substitution |
| `ExactPublishedRevision` | Resolve the exact supplied revision and prove it is a member of at least one committed published Product version | Historical published revisions are eligible |
| `LatestPublishedObjectRevision` | Resolve the object's revision from the highest-numbered committed published Product version that contains that object | Does not read the mutable current-revision pointer |
| `LatestPublishedProductVersion` | Resolve the Product's highest-numbered committed published version snapshot | Returns the exact version ID, version number and snapshot hash |

A caller that requires formal history must explicitly request `ExactPublishedRevision` or a version-member operation. A bare object DomainRef does not prove publication.

### 6.2 Exact historical revision

For `ExactPublishedRevision`, the read port must prove all of:
- revision belongs to the requested object;
- object and revision share the exact `(tenant_id, product_id)` owner;
- revision is included in a committed published Product version's immutable member set;
- the membership points to that exact revision ID.

A matching revision number, Git commit, current pointer or draft status is not publication proof.

### 6.3 Latest published head

Keep two concepts distinct:
- **Latest Product version:** the highest `version_no` committed published snapshot for the Product.
- **Latest published revision of an object:** the member revision for that object in the highest-numbered committed published Product version that contains it.

If an object is absent from the latest Product snapshot, it is not a member of that latest snapshot. The resolver must not silently use its previous version membership when the caller explicitly asks for membership in the latest Product version.

### 6.4 Superseded history

A newer Product revision does not rewrite an older version member or ProjC assertion. The old exact revision remains resolvable as historical published evidence. Current coverage may classify it as `target_superseded` under D-5, but the resolver never retargets it.

### 6.5 ProjC revision eligibility

ProjC revision eligibility follows ProjC's own published-version membership and owner scope. A ProjC `implements` source endpoint must be a valid Project-owned ProjC revision; its target endpoint must be an exact historically published Product PC revision. Neither side's publication state substitutes for the other.

PCGIT read behavior for a resolved exact Product revision:
- Read `git_commit_sha`, `canonical_path` and `content_hash` from the immutable PostgreSQL document-revision metadata row.
- Fetch the blob at that exact commit and path from the dedicated PCGIT root; do not resolve the mutable branch head.
- Compute SHA-256 over the exact returned bytes and compare with the stored `content_hash`.
- A missing commit/path, unavailable repository or hash mismatch returns an internal content-integrity error; it must not fall back to PostgreSQL body bytes, a newer commit, or another revision.
- Publication eligibility is still proven by Product version membership; successful Git content retrieval alone is not publication proof.

## 7. Stable error contract

Internal typed errors and public HTTP mappings:

| Internal outcome | Meaning | Public HTTP mapping | Non-disclosure rule |
|---|---|---|---|
| `InvalidDomainRef` | Missing/empty required field or malformed wire value | 400 | No storage lookup |
| `UnknownDomain` | Domain not in registry, including retired `project_cognition` | 400 | No fallback |
| `UnknownTargetType` | Type is not registered under the specified domain | 400 | Do not try another domain |
| `DomainChannelClosed` | Registered domain is not open for this reference operation | 403 or stable domain-disabled response | Do not probe target table |
| `OwnerNotFoundOrDenied` | Product/Project absent, cross-tenant, or caller not authorized | 404 | Same public response for inaccessible and nonexistent owner |
| `InvalidContext` | Caller is authorized for the Project, but the Project is associated with multiple Products and the request omits an explicit Product selection | Internal typed outcome; public HTTP status/code deferred to WP-4 | Reject before target lookup; do not choose a Product, fan out, merge contexts, or disclose Product target existence |
| `TargetNotFoundOrOutsideOwner` | Object/revision absent or belongs to another owner | 404 | Same public response; no cross-owner existence leak |
| `RevisionNotPublished` | Exact revision exists in authorized owner scope but is not in any committed published version where formal history is required | 409 | Only returned after owner authorization |
| `NotInRequestedVersion` | Object/revision is not a member of the explicitly requested version | 404 | Does not disclose other versions |
| `PortNotWired` | Typed port not implemented/configured | 501 during staged development; never fallback | Alert internally |
| `Internal` | Storage or unexpected failure | 500 | No SQL/storage detail in response |

The public API must use stable machine-readable error codes even if the human-readable message changes. Existing generic API errors may be reused only if they preserve these semantics. `InvalidContext` is a distinct internal typed outcome, not `OwnerNotFoundOrDenied`: it applies only after the caller is authorized for the Project and the request lacks an explicit Product selection where multiple active Product associations exist. Detect it while validating the owner context, before any target object/revision lookup. It does not authorize implicit first-match selection, fan-out, or context merging. The final public HTTP status/code and exact JSON envelope for `InvalidContext`, and whether channel-closed maps to 403 or a separate 404/409 code, remain WP-4/API-contract dependencies; the internal resolver taxonomy is frozen here.

## 8. Legacy and retired paths

- `ai.cognition_item` and `/v1/pm/projects/{id}/cognition*` remain a distinct legacy Project cognition workflow until separately retired/replaced.
- They are not aliases for `pc` or `projc`.
- `pc` never resolves to legacy `pc.*` or `ai.cognition_item`.
- `projc` resolves only to `projc.*`; it does not fallback to `ai.cognition_item` for missing types.
- The existing project-scoped `pc.*` implementation is legacy/cleanup scope; it is not the target Product PC implementation and is not silently promoted to ProjC.
- Because the system is unreleased and has no historical business data requiring compatibility, the target implementation need not preserve old DomainRef wire aliases. Retiring old endpoints and removing old schema are separate explicit implementation packages.

## 9. Resolver acceptance matrix (design-level)

| Case | Expected result |
|---|---|
| `pc` + registered Product type + authorized Product + exact object | Resolve only from Product PC port |
| `pc` + same UUID exists only in old `pc.*` | NotFound; never fallback |
| `pc` + same UUID exists only in `projc.*` | NotFound; never fallback |
| `projc` + registered ProjC type + authorized Project | Resolve only from ProjC port |
| `projc` + same UUID exists only in `pcprod.*` | NotFound; never fallback |
| `projc` + `cognition_item` with only legacy `ai.cognition_item` row | NotFound; no legacy fallback |
| retired `project_cognition` wire value | UnknownDomain; no alias |
| unknown type under `pc` | UnknownTargetType; no table lookup |
| caller authorized for Project with active Product association, regardless of Product Team membership | Product PC read allowed; Product Team membership is not the read ACL |
| caller has Project access and active Product association but no Product Team membership | Product PC read allowed |
| caller has Product Team membership but lacks visibility to the Project context | Product PC via that Project is NotFound; Project PC is NotFound |
| Project linked to multiple Products, no explicit Product selection | InvalidContext; no arbitrary selection |
| exact revision exists but is draft and formal evidence is required | RevisionNotPublished |
| exact historical revision is in an older published version | Resolve exact historical revision |
| object absent from latest Product version | NotInRequestedVersion for latest Product version membership |
| newer published revision supersedes older pinned revision | Old revision remains historically resolvable; no retarget |
| Product–Project link exists but no `implements` assertion | No implementation edge inferred |
| caller supplies schema/table name | Request shape has no such field; reject extra unsupported input at boundary |

## 10. Open items and dependencies

| ID | Item | Status |
|---|---|---|
| R2-01 | Product/ProjC typed port method signatures and shared typed result model | **CLOSED at design level:** §4.4 defines owner contexts, revision policy, result provenance and typed port operations. |
| R2-02 | Exact registry ownership/service labels for ProjC after canonical rename | **CLOSED:** retain Platform ownership in V1; no new deployable service boundary is implied. |
| R2-03 | `projc` ReadOnly channel vs internal ProjC command authorization | **CLOSED:** registry ReadOnly controls generic cross-domain reference use; internal ProjC commands retain their own human approval/publication gates. |
| R2-04 | KB wire identifier prose inconsistency (`kb` shorthand vs existing `knowledge_base`) | **CLOSED:** central WP-0 logical contract corrected; preserve existing `knowledge_base` wire value unless separately changed by Owner. |
| R2-05 | Exact public error envelope and channel-closed HTTP status | **SPECIFIED IN WP-4 DRAFT; Owner review pending for WP-4:** the internal resolver taxonomy is fixed; the public envelope and HTTP mapping are now defined in the REST wire draft and remain subject to that draft's approval. |
| R2-06 | Retirement of legacy cognition endpoints and schema | **CLOSED as a boundary:** no alias/fallback/compatibility runtime; endpoint/schema retirement is a separately scoped implementation cleanup after consumer inventory, not a WP-2 resolver behavior. |
| R2-07 | ProjC cross-domain read-port integration and authorization handoff | **CLOSED at contract level:** ProjC calls Product PC typed read port with server-derived Product anchor and independently authorizes both owners; implementation sequencing remains WP-3…WP-5. |
| R2-08 | Git content retrieval from PCGIT for exact Product revision | **CLOSED at contract level:** Product read port resolves metadata and fetches bytes by immutable Git commit/path, verifies SHA-256 against the stored content hash, and fails closed on missing/mismatched content; no PostgreSQL body fallback. |
| R2-09 | Multi-Product context error is referenced by the acceptance matrix but absent from the stable internal error taxonomy | **CLOSED at design-contract level:** §7 defines a distinct typed `InvalidContext` outcome for an authorized Project with multiple active Product associations and no explicit Product selection. It is raised during owner-context validation before target lookup; no implicit selection/fan-out/merge. Public HTTP status/code and JSON envelope are specified in the WP-4 draft, pending WP-4 Owner review. |
| R2-10 | Product PC read policy for non-human AI/service callers | **CLOSED by Owner direction (2026-12-16):** every Project with an active Product–Project association can access that Product's PC read surface. Human and AI/service callers inherit access through an authenticated, authorized Project context; the caller must pass the existing Project visibility policy and the association must be active. This does not grant approval/publication authority; existing human-only gates remain unchanged. |

WP-2 resolver/read-port contract design is complete: R2-01…R2-04 and R2-06…R2-10 are closed at design-contract level; R2-05's public envelope and HTTP mappings are specified by the WP-4 draft and await that work package's Owner review. This is not implementation authorization.

## 11. Source evidence and verification boundary

All source facts above were read from `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`. Relevant exact blobs are listed in §2.

No database was queried. No SQL was executed. No code, API, registry, resolver, schema, migration, test, frontend, MCP, event handler, runtime, deployment, PR or merge was changed.

## 12. Next work package

WP-2 is design-complete. WP-3 association provenance is Owner-approved design-only. WP-4 REST wire, WP-5 publication/withdrawal transaction and WP-6 acceptance-test design are drafted and await Owner review. WP-7 remains the independent implementation-readiness review, including exhaustive lock-path inventory and evidence verification. No implementation is authorized.

No implementation is authorized by this design document.
