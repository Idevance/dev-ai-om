# Product Cognition Context and Reference Contract V1

- Status: **Target context/reference baseline adopted by Owner delegation; implementation remains separate**
- Version: V1.1-draft
- Source baseline: AI-PM master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d
- Prepared: 2026-12-08
- Parent: [Idevance Product Cognition Architecture V1](IDEVANCE-PRODUCT-COGNITION-ARCHITECTURE-V1.md)
- Related: [Product-scoped PC Data Model V1](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md)
- Cross-domain relationship detail: [PC↔ProjC implements Endpoint Closure Contract V1](PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-CONTRACT-V1-PROPOSAL.md) (**Owner-approved design, 2026-12-16**)
- Owner decision record: [PC↔ProjC implements Endpoint Closure — Owner Decision Record](../governance/decisions/PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-OWNER-DECISION-RECORD-2026-12-16.md) (**D-1 through D-5 approved, 2026-12-16**)
- Physical/API readiness review: [PC↔ProjC implements Physical/API Contract — Design Readiness Review V1](PC-PROJC-IMPLEMENTS-PHYSICAL-API-CONTRACT-DESIGN-REVIEW-V1-2026-12-16.md) (**P-1 through P-5 approved design direction; physical/API specification still being finalized; implementation blocked**)
- Physical/API Owner decisions: [PC↔ProjC implements Physical/API Contract — Owner Decision Record](../governance/decisions/PC-PROJC-PHYSICAL-API-OWNER-DECISION-RECORD-2026-12-16.md) (**Owner-approved P-1 through P-5, 2026-12-16; design finalization only**)
- Consumer evidence: [PC-PROD Consumer Impact Inventory V1](../audit/PC-PROD-CONSUMER-IMPACT-INVENTORY-V1.md)
- Source baseline: AI-PM `1e85c77d75cf145838f1068f3c1850fe07261f3d`

> **Decision boundary:** This document defines the proposed request/context and reference-resolution contract against the pinned AI-PM source baseline. PC-PROD-01 and the historical PC-PROD-14A–14C decision are recorded. The later Team-wide collaboration baseline supersedes Product-Member-only access. PC-PROD-15A–15F below are design recommendations; the Team-wide access rule is now the target policy; this document does not authorize API, schema, service, retrieval, UI, event or authorization changes.

## 1. Problem statement

AI-PM currently has several Project-bound services that also read or write Product Cognition using `project_id`. That was consistent with the old Project-scoped PC model. It is not safe after PC becomes Product-scoped because:

- one Product can link to many Projects;
- one Project can link to many Products;
- Product membership is independent of Project membership;
- a Product–Project link records association, not Product PC ownership or implementation;
- a Project-bound AI session may not have a unique Product context.

The target contract must preserve the existing Project-bound execution model while adding a separate Product context for Product Cognition operations.

## 2. Verified current reference model

### 2.1 DomainRef

The existing `kb-pc-contracts::DomainRef` is a four-tuple:

- `target_domain`
- `target_type`
- `target_id`
- `target_revision_id`

This is a stable cross-domain identity/reference shape. It does not embed Product or Project ownership. The resolver must therefore load the target record and establish its actual owner scope before authorizing access.

### 2.2 Current target-resolution collision

At the pinned source baseline, `crates/pm-application/src/reference_targets.rs` maps:

- `TargetDomain::ProductCognition` → `pc.cognition_object`;
- `TargetDomain::ProjectCognition` → `ai.cognition_item` only for type `cognition_item`, otherwise `pc.cognition_object`;
- `pc.source.source_kind='project_cognition'` similarly falls back to `pc.cognition_object`;
- `pc.source.source_kind='product_cognition'` → `pc.cognition_object`.

This is ambiguous: the same physical PC object table currently represents both Product Cognition and some Project Cognition references. The Product-scoped model must eliminate this fallback.

### 2.3 ProjC is already a separate Project-owned schema

The pinned migrations establish:

- `projc.cognition_object` and its revisions/documents/versions/proposals/evidence are Project-scoped.
- `projc.relationship` and `projc.relationship_revision` are Project-scoped.
- `projc.relationship_type.implements` describes a ProjC `repository_module` implementing a PC `feature_module`.
- The `implements` assertion's confirmation authority is ProjC / Project authority, even though its target endpoint is Product PC.

Therefore the target resolver should map Project Cognition to ProjC for current formal objects, while retaining explicitly typed legacy `ai.cognition_item` references only where historical compatibility is required. It must not route Project Cognition to Product PC.

## 3. Recommended context contract

### 3.1 Three distinct identifiers

A command/query context must keep these fields separate:

| Field | Meaning | Authority |
|---|---|---|
| `tenant_id` | Authenticated tenant boundary | Authenticated principal/context |
| `product_id` | Selected Product whose PC is being read or changed | Explicit Product context; validated against `core.product` |
| `project_id` | Selected Project execution/repository context | Project-bound workspace/session |
| `origin_project_id` | Project that produced a particular source/evidence observation | Source/evidence provenance; nullable |

`product_id` must never be substituted into a field named `project_id`, and `project_id` must not be treated as a Product alias.

### 3.2 Project-bound AI session

Preserve the AI Collaboration Workspace rule that a V1 conversation is bound to a Project. Add an optional selected Product context:

- A Project-bound session may have no Product selected.
- If the session invokes Product PC retrieval, proposal creation, approval, publication or a Product PC tool, it must have a selected `product_id`.
- The UI may preselect a Product only when there is exactly one active Product link in the bound Project and it belongs to the same Team context. The request must still carry the resolved `product_id`; the server validates Team membership and does not authorize from a UI inference.
- If multiple accessible Products are linked to the Project, require explicit Product selection.
- If no Product is linked, Product PC actions are unavailable from that Project context; Project/ProjC workflows continue.
- If the Project is linked to a Product and the caller is an active human member of the Product's owning Team, Product PC is accessible. Product membership and Project membership are not required as additional gates.
- A Product workspace not anchored to a Project may be supported separately; it does not weaken the rule for Project-bound conversations.

### 3.3 Server-side validation

For a Product PC operation, the server must:

1. Resolve `tenant_id` from trusted authentication context.
2. Load `core.product` by `product_id` and tenant; fail closed if absent or tenant-mismatched.
3. Validate active human membership in the Product's owning Team for ordinary read/collaboration and formal human confirmation. Product membership is not required. Apply the Product lifecycle gate to lifecycle-sensitive operations.
4. Validate Product lifecycle state for the requested action.
5. If `project_id` is supplied as the active Project context, verify the Project exists in the tenant. If the operation claims Project-specific implementation/source provenance, validate the relevant Product–Project association under the policy below.
6. Keep the Product owner and origin Project distinct in every query, audit record, outbox event and reference-resolution result.

The application service must accept `product_id` as a required parameter for Product PC operations. It must not derive a Product from an arbitrary Project link.

## 4. Product–Project association policy

### 4.1 Association is a routing/context relationship, not semantic ownership

An active `core.product_project_link` may support:

- choosing a Product context for a Project-bound UI;
- navigating from a Product to its contributing Projects;
- allowing a Project-originated observation to be considered as Product evidence;
- validating a ProjC implementation relationship between a Project repository module and a Product PC object.

It does not prove:

- every PC object in that Project belongs to the Product;
- the Project implements every Product capability;
- Project Member status alone does not establish Product PC read or approval authority;
- a Project-local fact should be copied into Product PC.

### 4.2 Link validity and historical provenance

For a new Project-originated implementation/evidence assertion, require an active Product–Project link at the assertion time. In V1, Product and Project must belong to the same Team and Tenant. Any active human Team Member of that owning Team may create or withdraw the association; Product Owner ∩ Project Owner dual-authorization is superseded by the Team-wide collaboration baseline. The link remains auditable and historical; it is not an access grant.

For historical imported evidence:
- preserve the source Project and source event time;
- preserve whether the Product–Project link was active at that time if the historical evidence exists;
- do not use a current active link as proof of historical association;
- a later link withdrawal does not erase already published Product cognition or historical evidence, but it may make current implementation coverage stale or inactive.

The current link schema and withdrawal history must be checked against the exact pinned migrations before physical design; do not infer effective-time semantics from a boolean active link alone.

## 5. Domain reference resolution

### 5.1 Target registry separation

Proposed resolution matrix:

| DomainRef target domain | Canonical domain | Formal target/read port | Owner scope | Authorization boundary |
|---|---|---|---|---|
| `pc` | Product Cognition | Product PC read port (provisionally `pcprod.*`; never current project-scoped `pc.*`) | Product (`product_id`) | Product read/approval policy |
| `projc` | Project Cognition | `projc.cognition_object` | Project (`project_id`) | Project/ProjC policy |
| legacy `projc/cognition_item` | Project Cognition legacy object | `ai.cognition_item` | Project | Explicit type-restricted legacy policy only |
| `knowledge_base` | KB | KB-owned target tables | KB ownership policy | KB policy |
| `requirement` | Requirement | `delivery.requirement` / revision | Project | Requirement policy |
| `project_goal` | Project Goal | Project Goal document/aggregate | Project | Project policy |
| `design` / `adr` | Design / ADR | Design domain | Project or Design's canonical owner | Design policy |

The canonical Cognition DomainRef values are `pc` = Product Cognition and `projc` = Project Cognition. Neither domain may fall back to the other domain's store. The former `product_cognition` / `project_cognition` target labels are superseded as canonical DomainRef values by the [PC / ProjC Domain Naming Owner Decision Record](../governance/decisions/PC-PROJC-DOMAIN-NAMING-OWNER-DECISION-RECORD-2026-12-16.md).

### 5.2 Resolver output

The resolver should return a typed target result, not only a table name:

- target domain/type/ID/revision;
- owner kind (`product`, `project`, `team`, or explicitly external);
- owner ID (`product_id` or `project_id`);
- tenant ID;
- lifecycle/publication status;
- authority domain;
- origin metadata where available.

The resolver must reject owner-kind mismatches, cross-tenant references and wrong-domain type combinations before any write.

### 5.3 PC ↔ ProjC implementation relationship

The `implements` relationship remains ProjC-owned:

- source endpoint: Project-scoped ProjC `repository_module`;
- target endpoint: Product-scoped PC `feature_module`;
- relationship authority: ProjC / Project;
- Product semantic authority: PC / Product;
- evidence: repository, commit, code locator, test/build result and exact target PC revision;
- Product–Project association: required to claim the Project as a contributor to that Product.

A ProjC approver confirms the factual implementation assertion. That confirmation does not approve or modify the Product PC target. A Product PC approver can change the Product concept but cannot rewrite the Project's implementation fact.

## 6. Retrieval, AI context and visualization

### 6.1 Separate scope filters

- PC retrieval: `tenant_id + product_id`, with active human membership in the Product's owning Team.
- ProjC retrieval: `tenant_id + project_id`, with active human membership in the Project's owning Team.
- KB retrieval: follows KB ownership (target Team scope) and the owning Team's active human membership; current project-bound storage limitations remain an implementation gap.
- Project execution/Requirements/Tasks/Analysis: remain Project-scoped.

Cross-domain traversal must preserve both scopes and each hop's authority. A Project-to-Product link may make a Product candidate discoverable, but owning-Team membership/visibility must still be checked.

### 6.2 AI context assembly

For a Project-bound session with selected Product:

- load Product PC from the selected Product only;
- load Project ProjC from the bound Project only;
- load KB evidence under KB policy;
- label Product semantics, Project technical facts and KB evidence distinctly;
- retain source Project and exact revision/commit for every implementation assertion.

If the selected Product is missing or inaccessible, omit Product PC and return a clear context-unavailable state. Never substitute another linked Product.

### 6.3 Visualization and visibility

- Product PC nodes are visible to active human members of the Product's owning Team; Product Member status is not required.
- ProjC nodes are visible to active human members of the Project's owning Team; Project Member status is not required.
- A visualization edge crossing Product↔Project domains must validate both endpoints independently.
- Product membership does not grant access to all linked Projects; Project membership does not grant access to Product PC.
- Cross-domain visualization must not leak endpoint existence when either side is inaccessible.

## 7. Events and API implications

### 7.1 Product-addressed PC events

PC events such as proposal-created, conflict-detected and cognition-version-published must identify the Product aggregate as their owner. The current Project-oriented outbox envelope cannot continue to imply that a Product version belongs to an arbitrary Project.

Recommended event identity:
- required: tenant + Product reference/ID + aggregate type/ID;
- optional: origin Project reference/ID when the operation was initiated from a Project;
- optional: source/implementation evidence refs;
- versioned DomainRef for Product cognition object/revision/version/proposal.

Event schema changes must follow the event contract's additive/versioning policy and update all consumers.

### 7.2 API shape

Product PC routes/commands should use Product identity in the path or request context. A Project-origin operation may additionally carry `origin_project_id`. Do not retain a required `project_id` solely because the old PC route used it as the owner key.

The exact route layout is deferred to the API design. This document only establishes the owner/context semantics.

## 8. Required tests

At minimum, add or adapt tests for:

1. Project linked to zero Products: no Product PC context.
2. Project linked to exactly one same-Team Product: unique Product context may be preselected for a Team Member, regardless of Product/Project Member rows.
3. Team Member who is not a Project Member can read the Project's Product PC when the Product belongs to the same Team.
4. Project linked to multiple same-Team Products: no implicit Product selection or fan-out.
5. Team Member of Product A's owning Team can read Product A PC without Product Member status; a member of another Team cannot.
6. Project Member status alone does not grant Product PC access when the caller is not a member of the Product's owning Team.
7. Team Member of a Project's owning Team can read its ProjC without Project Member status; a person outside that Team cannot.
8. Product PC reference resolves only to `pc.cognition_object`.
9. Project Cognition reference resolves to ProjC or explicit legacy `ai.cognition_item`, never PC.
10. A ProjC `implements` edge cannot change Product PC or bypass Product approval.
11. A withdrawn Product–Project link blocks new implementation assertions but preserves historical evidence.
12. Cross-tenant Product/Project/DomainRef references fail closed.
13. Product-addressed outbox events identify Product and retain optional Project origin.
14. Retrieval and visualization never return sibling Product data.

## 9. Owner decisions required

The following is the recommended V1 policy package. These are proposals for Owner approval, not implementation instructions.

| ID | Decision | Recommendation | Status |
|---|---|---|---|
| PC-PROD-15A | Does every Project-bound PC action require explicit Product context? | Product PC actions require explicit product_id; non-PC Project actions do not. UI may preselect one uniquely linked active Product within the same Team; server validates it | **TARGET BASELINE — Owner delegation 2026-12-08** |
| PC-PROD-15B | What grants ordinary Product PC read access? | Active human membership in the Product's owning Team; no Product Member or Project Member grant required | **SUPERSEDED by Team-wide baseline 2026-12-08** |
| PC-PROD-15C | How to handle Project linked to multiple Products? | Require explicit selection among same-Team linked Products; never select first, merge, or fan out. If exactly one linked active Product is in the same Team context, UI may preselect it | **TARGET BASELINE — Owner delegation 2026-12-08** |
| PC-PROD-15D | What should ProjC resolve to? | DomainRef `projc` resolves to ProjC; legacy `ai.cognition_item` is explicit and type-restricted only; never fall back to Product PC | **TARGET BASELINE — Owner delegation 2026-12-08** |
| PC-PROD-15E | How should Product PC events identify ownership? | Product-addressed aggregate identity (tenant_id, product_id, aggregate type/ID); origin_project_id optional provenance, never owner | **TARGET BASELINE — Owner delegation 2026-12-08; event schema design still required** |
| PC-PROD-15F | Should active Product–Project link be required for all Product PC reads? | No. Team Members may read Product PC independently of a Project link. An active link is required for new Project-originated implementation/evidence assertions | **TARGET BASELINE — Owner delegation 2026-12-08** |

### 9.1 Recommended policy semantics

**Context selection**
- Keep V1 AI Collaboration Workspace conversations Project-bound.
- Product selection is a separate context dimension, not a replacement for the bound Project.
- Only Product PC operations require a selected Product. Ordinary Project tasks, Requirements, delivery and ProjC operations remain usable without one.
- A UI default is a convenience only. Every Product PC API/service call carries product_id, and the server derives tenant and principal from trusted authentication.

**Read and write authorization**
- V1 Product PC read and ordinary collaboration access is available to active human members of the Product's owning Team. Product Member and Project Member rows are not required.
- Team Owner and Team Member have equal ordinary knowledge collaboration and confirmation rights. Team Owner retains Team administration and protected-operation authority.
- Product/Project membership roles do not grant or restrict ordinary Team-member visibility; they remain responsibility/assignment/lifecycle metadata.
- Any active human Team Member may approve/reject and publish ordinary Product PC proposals; one human confirmation is sufficient, including author self-confirmation.
- AI retrieval must execute under the caller's validated Team/tenant context; an agent's service identity must not broaden visibility. Agent execution remains separately bound to its Project assignment.

**Multiple Product associations**
- A Project linked to multiple Products never causes implicit fan-out, cross-Product merging or “first link wins”.
- The user explicitly chooses one accessible Product for a Product PC operation.
- If exactly one active linked Product is accessible to the current human, the UI may preselect it; server validation remains mandatory.
- If zero same-Team Products are linked, Product PC is unavailable from that Project session. If multiple same-Team Products are linked, selection is required.
- A Product PC result set is always filtered to one tenant_id + product_id; sibling Product records are never included.

**Domain reference resolution**
- `pc` resolves only to Product-owned Product Cognition records through the Product PC read port.
- `projc` resolves only to Project-owned ProjC records through the ProjC read port.
- The historical ai.cognition_item path is a separate explicit legacy target, permitted only for the exact legacy target type and compatibility route. It is not a general fallback.
- Unknown domain/type combinations, wrong owner kinds, tenant mismatch, revision mismatch and missing targets fail closed. Resolver output includes typed owner kind/ID, tenant, lifecycle/publication status and authority domain.
- A ProjC implements edge is a Project-owned assertion from repository_module to Product PC feature_module. It cannot mutate or approve the Product endpoint.

**Product–Project link semantics**
- A Product–Project link is an association and a routing/context hint, not a grant, ownership transfer or proof that all Project facts belong to the Product.
- Product and Project must share the same owning Team in V1. A cross-Team legacy link is a reconciliation conflict, not an authorization bridge.
- Any active human Team Member of the shared owning Team may create or withdraw the link. The earlier P4-02 dual-owner write-authorization intersection is superseded for ordinary association maintenance; Team/Tenant integrity, Product lifecycle, active-link state, immutable history and audit remain.
- Product PC read access is Product-owned and does not require an active Project link.
- New Project-originated evidence or implements assertions require an active Product–Project link at assertion time.
- Link withdrawal blocks new contribution assertions through that link; it does not erase previously published Product cognition or historical evidence. Current coverage may be marked stale/inactive.
- Historical evidence migration must preserve source time and link history where available; a current link must not be projected backward as historical proof.

**Event identity**
- Product PC events are addressed to the Product aggregate: tenant, Product ID and cognition aggregate identity are required.
- origin_project_id is optional and describes where an action or evidence originated; it is never used as the Product aggregate owner.
- Event payloads carry typed/versioned DomainRefs for affected Product PC objects, revisions, proposals and versions.
- Consumers must authorize against the Product aggregate, not infer Product ownership from the origin Project. Event schema evolution remains additive/versioned and requires consumer inventory before implementation.

## 10. Explicit non-authorization

This proposal does not authorize:

- Changing `reference_targets.rs`, DomainRef, APIs, retrieval, AI context, visualization or outbox code.
- Changing Product–Project links or Product membership.
- Running a database query or data inventory.
- Migrating historical PC data or rewriting ProjC references.
- Publishing Product Cognition or approving implementation relationships.

The historical Product approval authority decision PC-PROD-14A–14C was approved under the earlier Product-Member-only model and is superseded as a target access rule by the Team-wide baseline. The PC-PROD-15A–15F context/reference recommendations have been adopted for target design under Owner delegation. The next design stage is the physical/API/event contract, still without implementation authorization.


## 11. Owner direction update — Team-wide context and access

The [Idevance AI Knowledge and Access Baseline V1.1](IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md) is the governing target access policy.

- Team is the ordinary collaboration boundary. An active human Team Member can read and collaborate across all Products and Projects owned by that Team.
- Product Member and Project Member membership are not prerequisites for ordinary PC/ProjC/KB reads or ordinary human collaboration.
- PC operations still require an explicit product_id so that the semantic owner is unambiguous. The server validates that the caller belongs to the Product's owning Team.
- A Project-bound AI session may preselect a Product only when exactly one active linked Product belongs to the same Team. Multiple Products require explicit selection; no fan-out or implicit merge.
- Product PC approval/publication is available to any active human Team Member of the owning Team. One human confirmation is enough; author self-confirmation is allowed. AI/service principals cannot perform formal human confirmation.
- Product–Project links remain association/provenance, not read grants or ownership. An active link is required for new Project-originated implementation/evidence assertions, not for Team Members to read Product PC.
- ProjC remains Project-owned. Team Members of that Project's owning Team can read it; Project roles do not create a second access barrier.
- KB's target owner scope is Team. Existing kb.document / kb.memory project-bound persistence and project-member visibility are implementation gaps to be addressed in the source audit.

### Superseded proposal items

PC-PROD-15B's Product-Member-only read restriction is superseded. The prior Product-Member qualification in 15A/15F is replaced by owning-Team membership. PC-PROD-15C multi-Product explicit selection, 15D typed domain resolution, 15E Product-addressed events and the association/evidence semantics of 15F remain valid target design constraints.


## 12. Owner direction record — PC-PROD-15 context/reference baseline

On 2026-12-08, the Owner delegated the detailed context/reference design to the recommended approach. The target policy is therefore adopted for design purposes:

- 15A: explicit Product identity for Product PC operations; Project-only operations remain usable without Product selection.
- 15B: Team-wide access baseline governs visibility; Product Member/Project Member are not ordinary read grants.
- 15C: multi-Product Projects require explicit Product selection; no first-link-wins, fan-out or cross-Product merge.
- 15D: Product Cognition resolves only to Product-owned PC; Project Cognition resolves to Project-owned ProjC; explicit typed legacy compatibility only, no fallback.
- 15E: Product PC events are Product-addressed; origin Project is provenance only.
- 15F: Product–Project links are association/provenance, not access grants; active link is required for new Project-originated implementation/evidence assertions, not for Team Members to read Product PC.

This is a target design baseline only. It supersedes the earlier P4-02 dual-owner write-authorization intersection for ordinary same-Team link maintenance, but retains the same-Team boundary and immutable link history. It does not authorize API/schema/event changes, database inventory, migration, source implementation, publication or deployment.
