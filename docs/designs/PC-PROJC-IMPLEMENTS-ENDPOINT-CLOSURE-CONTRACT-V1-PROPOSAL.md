# PC↔ProjC `implements` Endpoint Closure Contract V1

- Date: 2026-12-16
- Status: **OWNER-APPROVED DESIGN CONTRACT — approved 2026-12-16; implementation remains separately gated**
- Parent baseline: [Product Cognition Context and Reference Contract V1.1](PC-PROD-CONTEXT-AND-REFERENCE-CONTRACT-V1.md)
- Data model: [Product-scoped PC Data Model V1](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md)
- Triggering review: [PC-PROD-13 implements cross-domain closure review](../governance/reviews/PC-PROD-13-IMPLEMENTS-CROSS-DOMAIN-CLOSURE-REVIEW-2026-12-16.md)
- Reviewed source: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`
- Owner decision tracking: [PC↔ProjC implements Endpoint Closure — Owner Decision Record](../governance/decisions/PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-OWNER-DECISION-RECORD-2026-12-16.md) (**OWNER-APPROVED; D-1 through D-5 approved 2026-12-16**)

> This document defines the Owner-approved logical contract for closing the ProjC `implements` relationship against Product-scoped PC. D-1 through D-5 were explicitly approved on 2026-12-16 and are recorded in the linked Owner Decision Record. This approval does not authorize API/schema/service/migration changes, historical data migration, production backfill or cutover. Where physical names are not verified in the pinned source, this contract uses logical entity names rather than inventing table or column names.

## 1. Purpose and non-goals

Close the cross-domain assertion:

`Project.ProjC.repository_module` **implements** `Product.PC.feature_module@exact_revision`

The contract must prove that:
- the source object belongs to the relationship-owning Project;
- the target object belongs to exactly one Product;
- that Product is validly associated with the source Project at formal assertion time;
- the target revision belongs to that exact Product PC object and is eligible for formal reference;
- both endpoint scopes and the caller's authority are independently valid;
- the ProjC relationship authority cannot mutate or approve the Product PC endpoint.

Non-goals:
- Product–Project association does not imply that every Project object belongs to or implements the Product.
- The link is not an access grant.
- ProjC does not become owner of Product PC content.
- Product PC does not become owner of ProjC implementation observations.
- No implicit Product selection, fan-out or project-to-product identity substitution.
- This contract does not authorize migration of legacy Project-scoped PC references.

## 2. Authority model

| Concern | Owner | Authority |
|---|---|---|
| Source repository module | ProjC / Project | Project Cognition lifecycle and revision authority |
| Target feature module | PC / Product | Product Cognition lifecycle and revision authority |
| `implements` relationship and its revisions | ProjC / Project | ProjC relationship proposal/approval/publication lifecycle |
| Product–Project association | Core organization model | Same-Tenant, same-owning-Team association lifecycle |
| Repository evidence | Source Project / repository | Evidence provenance; does not grant target write authority |

The relationship type's `owner_domain` remains `project_cognition`. The target's owner kind remains `product`. These are separate dimensions and must never be collapsed into one Domain/owner field.

A ProjC human approver confirms the implementation assertion under ProjC governance. That actor does not thereby gain authority to edit, propose, approve, reject, publish or withdraw Product PC content. Product PC changes continue through the Product PC governance lifecycle. AI/service principals may prepare drafts only where the existing policy allows; they cannot cross the formal human approval gate.

## 3. Logical input and resolved result

### 3.1 Command input

A relationship draft command supplies:
- authenticated principal and trusted tenant context;
- owning `project_id` (from the ProjC aggregate context, not inferred from the target);
- source endpoint: ProjC `repository_module` object ID and exact source revision ID;
- target endpoint: Product PC `feature_module` object ID and **required exact target revision ID**;
- relationship type `implements`;
- evidence references and assertion metadata.

The command does not accept a caller-authoritative `product_id` as proof of target ownership. If a Product context is carried for routing or UI selection, it is only a consistency hint; the server derives the target Product from the loaded PC object and rejects mismatch.

### 3.2 Resolved endpoint result

Before relationship persistence, the resolver returns a typed, server-derived result for each endpoint:

| Field | Source endpoint | Target endpoint |
|---|---|---|
| domain | `project_cognition` | `product_cognition` |
| object type | `repository_module` | `feature_module` |
| object ID | loaded ProjC object | loaded PC object |
| exact revision ID | required and object-bound | required and object-bound |
| owner kind / ID | `project` / owning `project_id` | `product` / loaded `product_id` |
| tenant ID | loaded Project tenant | loaded Product tenant |
| owning Team ID | loaded Project Team | loaded Product Team |
| lifecycle state | ProjC object/revision state | PC object/revision publication state |
| authority | ProjC | Product PC |

Resolver output is server-derived and immutable for the duration of the transaction. A raw four-field DomainRef is an identifier request, not an authorization decision.

## 4. Resolution and validation algorithm

The logical sequence is normative for this proposal; physical query layout and function names remain implementation design.

1. **Authenticate.** Obtain principal, tenant and human/service classification from trusted auth context. Never trust caller-supplied tenant identity.
2. **Load source Project.** Resolve the relationship's owning Project in the authenticated tenant. Resolve source ProjC `repository_module` and exact revision; prove the revision belongs to that object and Project.
3. **Load target PC object.** Resolve only the Product Cognition registry path. The target type must be `feature_module`; do not use the legacy Project Cognition fallback or `ai.cognition_item` path.
4. **Derive Product ownership.** Load the target PC object's owner. Require owner kind `product`; derive `product_id` and tenant/team from the canonical Product aggregate. Reject missing owner, wrong owner kind, tenant mismatch, or inconsistent denormalized owner values.
5. **Resolve exact target revision.** Require a non-null revision ID. Prove that it belongs to the exact target PC object and derived Product. Require a formally published/immutable revision. A specifically identified historical published revision may be referenced; draft, proposal-only, rejected, withdrawn-before-publication or otherwise unpublished candidates are not formal implementation targets. A later published revision does not silently retarget this relationship.
6. **Validate association.** Require a current active Product–Project link between the derived Product and the source Project. Under the current V1 policy, both must belong to the same Tenant and same owning Team. A Project linked to multiple Products is not ambiguous here because the Product is derived from the explicit target object; never choose a Product from the Project's link list.
7. **Authorize both endpoints independently.** The principal must be an active human member of the owning Team under the Team-wide collaboration baseline. Check ProjC relationship authority for the source Project and the permitted operation; check Product PC visibility for the target Product. The association itself grants no visibility or approval rights. Service/AI identity cannot satisfy a human formal-confirmation gate.
8. **Persist relationship draft.** Store typed source and target references plus exact revisions and association provenance in the relationship revision snapshot. Do not mutate Product PC.
9. **Revalidate at formal publication.** Before ProjC formally publishes/confirms the relationship, repeat source/target lifecycle, exact revision and current association checks under the publication transaction. If the association has been withdrawn or either endpoint is no longer eligible/visible, publication fails closed. Drafts may remain as historical drafts but cannot be promoted using stale validation.
10. **Audit.** Record the resolved tenant, Project, Product, source/target object and revision identities, association identity, principal, decision time and result in the applicable ProjC audit/event envelope. Do not expose inaccessible target existence through error detail.

## 5. Revision and historical assertion semantics

### 5.1 Target revision eligibility

- The target revision is mandatory and exact.
- Only a published Product PC revision is eligible for a formal `implements` assertion.
- A historical published revision is allowed as an explicit immutable target; it represents the capability definition the Project asserted against at that time.
- Draft or proposal candidates are not formal target revisions.
- The assertion snapshot retains the exact target revision. It is never rewritten when the Product publishes a newer revision.
- If Product governance supersedes or withdraws the target revision, the historical assertion remains readable as history; current coverage may be marked stale/inactive by the read model. It must not silently point to the replacement revision.

### 5.2 Assertion time

The formal assertion time is the successful ProjC relationship publication/confirmation transaction time, not the initial draft creation time. Draft creation time and validation facts should also be retained for audit, but they do not establish a formal implementation claim.

At publication, the system must prove the Product–Project association is active at the serialized publication point. If the link was created after draft creation, publication may proceed only if the link is active at publication and all other checks pass. If the link is withdrawn before publication, publication is rejected.

### 5.3 Link withdrawal and re-link

- Withdrawal blocks new drafts and formal publication of existing drafts for that Product–Project pair.
- Withdrawal does not delete or rewrite already published ProjC relationship revisions, evidence, or Product PC revisions.
- A previously published relationship becomes **historical / association-inactive** for current coverage purposes once its association is withdrawn. The historical assertion remains true as an assertion made at its original time; it is not evidence of current association.
- Re-creating a Product–Project link does not automatically reactivate old implementation coverage. A new ProjC assertion/publication is required against the then-valid association and an explicit target revision.
- The read model must expose historical assertion and current coverage status separately. Do not mutate immutable relationship history to encode current status.

## 6. Transaction and concurrency contract

The physical implementation must make association validation serializable with link withdrawal. A check-then-write without a shared lock/serialization barrier is insufficient.

Proposed locking protocol:
1. Both relationship publication and Product–Project link withdrawal acquire a row-level lock on the same active association row.
2. Both use the same deterministic lock order: association row first, then ProjC relationship/aggregate rows. Any additional Product/Project rows must follow one documented global order.
3. Publication locks and verifies the active association row, then performs endpoint/revision validation and the ProjC publication write in the same transaction.
4. Withdrawal locks that same association row, marks it withdrawn using the existing soft-withdrawal semantics, and commits.
5. If publication obtains the lock first, it may commit the assertion while the link is active; withdrawal then commits afterward. If withdrawal obtains the lock first, publication observes no active link and fails.
6. If no active association row exists, no lockable active row can establish eligibility; fail closed. Re-link creates a distinct association lifecycle instance and does not reuse the withdrawn row as proof of continuity.

The final database design must verify that the actual constraints/indexes and transaction isolation make this protocol reliable. The contract does not prescribe an unverified physical table name or SQL lock clause as already implemented.

## 7. Current coverage projection

Keep immutable assertion history separate from derived current coverage.

Suggested logical states:
- `current`: published assertion, exact target revision remains eligible, and the same Product–Project association instance remains active;
- `association_inactive`: assertion was published, but its association has since been withdrawn;
- `target_superseded`: assertion references a historical published target revision that is no longer the current Product capability revision;
- `target_unavailable`: target is no longer formally readable/eligible under Product lifecycle policy;
- `historical_only`: assertion is valid history but no longer represents current implementation coverage;
- `unresolved_legacy`: old reference cannot be safely mapped to a Product target.

These are read-model interpretations, not new relationship lifecycle states and not a reason to rewrite immutable revisions. If multiple conditions apply, the projection should retain all reasons or define a deterministic precedence without losing the underlying facts.

## 8. Failure behavior and information disclosure

The API may expose stable error categories to an authorized caller:
- invalid endpoint type;
- source endpoint/revision invalid;
- target endpoint/revision invalid;
- target is not Product-owned;
- Product–Project association inactive;
- endpoint authorization denied;
- target revision not formally published;
- concurrent association withdrawal / stale validation.

For an unauthenticated or unauthorized caller, missing and inaccessible target outcomes must be externally indistinguishable where needed to avoid endpoint-existence disclosure. Detailed internal reason codes belong in protected audit logs. Error categories must be reconciled with the adopted DomainRef/R37 error contract before implementation.

## 9. Legacy migration rules

- A historical Project-scoped PC reference is not a Product PC reference.
- Never rewrite `project_id` to `product_id` by identifier substitution.
- Never fan out one historical relationship to every Product linked to its Project.
- Preserve original endpoint domain/type/id/revision and source Project provenance.
- A migration candidate requires explicit mapping to one Product PC feature module and one exact published Product PC revision, plus evidence that the relevant Product–Project association was valid at the historical assertion time.
- Current active link status cannot prove a historical association.
- Ambiguous, multi-Product, missing-revision or unverifiable cases remain `unresolved_legacy` and require human disposition; do not silently import them as formal Product-scoped assertions.
- Historical import remains prohibited until a separate explicit Owner decision supersedes PC-01A §6.7.

## 10. Minimum acceptance matrix

| Case | Expected result |
|---|---|
| ProjC source object is not a repository_module in the owning Project | Reject |
| Source revision does not belong to source object | Reject |
| Target is not Product PC feature_module | Reject |
| Target PC object is missing or not Product-owned | Reject / non-disclosing external error |
| Target revision missing or belongs to another object/Product | Reject |
| Target revision is draft/unpublished | Reject |
| Target revision is historical published and explicitly pinned | Allow, with historical target status retained |
| Product and Project differ in tenant or owning Team | Reject |
| No active Product–Project association | Reject |
| Project has multiple Product links but target object resolves to one Product | Validate only that Product's link; never fan out |
| Caller can access Project but not Product Team | Reject |
| Caller can access Product Team but not ProjC Project authority for this action | Reject |
| AI/service attempts formal relationship publication | Reject at human gate |
| ProjC approver attempts Product PC mutation through relationship path | Reject; no PC write path exists |
| Association withdrawn before formal publication | Reject publication |
| Publication wins shared association lock before withdrawal | Publish assertion; later withdrawal makes current coverage association-inactive |
| Withdrawal wins shared lock before publication | Publication fails |
| Link re-created after withdrawal | Old assertion stays inactive; new assertion required |
| Product publishes a newer feature revision | Old assertion remains pinned; coverage projection may report target_superseded |
| Old Project-scoped PC endpoint has no unambiguous Product/revision mapping | Keep unresolved legacy; no automatic import |

## 11. Open decisions for Owner review

The following decisions were explicitly approved by the Owner on 2026-12-16 and are normative for this logical design contract:
1. Approve historical **published** PC revisions as eligible exact targets (recommended: yes); draft/unpublished revisions remain prohibited.
2. Approve formal assertion time as ProjC relationship publication/confirmation time (recommended: yes), with active association revalidated then.
3. Approve the shared association-row lock protocol and global lock order (recommended: yes; exact SQL/constraints remain implementation design).
4. Approve the derived current-coverage states as read-model vocabulary (recommended: yes; no mutation of immutable history).
5. Confirm whether a newer current published revision should immediately mark the pinned older revision as `target_superseded` for current-coverage purposes (recommended: yes; the historical assertion remains pinned and valid as history).

These decisions are adopted for the logical design contract. Physical/API implementation design and implementation readiness remain separate gates and require their own evidence and authorization.

## 12. Physical/API design follow-up

The logical decisions D-1 through D-5 are Owner-approved. The subsequent source-backed physical/API readiness review is recorded in [PC↔ProjC implements Physical/API Contract — Design Readiness Review V1](PC-PROJC-IMPLEMENTS-PHYSICAL-API-CONTRACT-DESIGN-REVIEW-V1-2026-12-16.md). It identifies that the current AI-PM PC tables remain Project-scoped, Product PC's detailed physical model is not yet Owner-approved, and ProjC publication does not currently revalidate the external target or association. The physical/API review is design-only and blocks implementation until its upstream Owner gates are resolved.

## 13. Verification boundary

- This contract is derived from the central Product-scoped PC/context baselines, ProjC V1.3 addendum and the static source review recorded in the linked PC-PROD-13 review.
- No tests were executed for this proposal.
- No production database, runtime state or row inventory was inspected.
- No code, schema, migration, API, test or deployment was changed.
- No historical data migration or cutover was authorized.
