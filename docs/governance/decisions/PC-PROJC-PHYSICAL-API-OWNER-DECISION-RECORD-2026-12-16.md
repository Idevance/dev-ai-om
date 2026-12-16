# PC↔ProjC `implements` Physical/API Contract — Owner Decision Record

- Date: 2026-12-16
- Status: **OWNER-APPROVED — P-1 through P-5 approved on 2026-12-16**
- Scope: physical-model and API design decisions only
- Parent analysis: [PC↔ProjC implements Physical/API Contract — Design Readiness Review V1](../../designs/PC-PROJC-IMPLEMENTS-PHYSICAL-API-CONTRACT-DESIGN-REVIEW-V1-2026-12-16.md)
- Logical decisions: [PC↔ProjC implements Endpoint Closure Owner Decision Record](PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-OWNER-DECISION-RECORD-2026-12-16.md)

> This record proposes five upstream decisions needed to finish the physical/API contract. The Owner explicitly approved all five recommendations (P-1 through P-5) on 2026-12-16 by the instruction “go” in the project conversation. This approval adopts the recommendations and authorizes design finalization only; code, schema, migration, tests, historical data migration, backfill, cutover and deployment remain separately gated.

## Decision summary

| ID | Question | Recommendation | Current status |
|---|---|---|---|
| P-1 | Where should Product-scoped PC live physically? | Use a separate Product PC schema/namespace (e.g. `pcprod.*`); keep existing Project-scoped `pc.*` as legacy/transition data, not as Product authority. Reconcile the central logical mapping to this physical choice. | APPROVED |
| P-2 | What proves a Product PC revision is published/current? | Exact historical eligibility = membership in at least one published Product PC version; current head = the object's revision in the latest published Product PC version. Never use a draft pointer as published head. | APPROVED |
| P-3 | How should association provenance be stored and protected? | Add server-derived `target_product_id` and `product_project_link_id` to ProjC relationship identity and revision; add tenant/project/product/link composite FK integrity; include association ID in the implements identity key and revision hash; protect immutable revision/anchor fields at DB level. | APPROVED |
| P-4 | What REST surface creates and reads ProjC relationships? | Add Project-scoped relationship list/create/detail routes under `/v1/projc/relationships`, retaining existing ProjC proposal approval/publication lifecycle. | APPROVED |
| P-5 | What is the publication/withdrawal lock and timestamp protocol? | Lock all exact association rows first in sorted UUID order, then existing Project advisory → write-operation → proposal → approval sequence; revalidate endpoints under lock and capture confirmation time inside the transaction after locks/validation. | APPROVED |

## P-1 — Product PC physical namespace and ownership

### Recommendation

Adopt a **separate Product PC physical schema/namespace**, provisionally named `pcprod.*`, rather than adding a second mutually exclusive owner key to the existing Project-scoped `pc.*` tables.

- Existing `pc.*` tables remain Project-scoped legacy/transition data and must not be used as Product PC authority.
- New Product PC objects are owned by `product_id`, with tenant integrity anchored to `core.product`.
- ProjC remains Project-scoped and resolves Product PC through a typed Product PC read port.
- The Product Cognition domain registry must resolve to the Product PC namespace; the old Project-scoped PC store must not remain an implicit fallback.
- Revise the central logical-to-physical mapping so that `pc.cognition_object` etc. are logical aggregate names, not an assertion that the existing `pc.*` physical tables will be repurposed.
- No automatic migration, promotion, merge or copy of existing Project-scoped PC rows is included. PC-01A §6.7 historical migration prohibition remains effective.

### Rationale

The current `pc.*` physical model is Project-scoped. AI-PM P4-03 previously compared F1 (separate Product PC schema) and F2 (dual owner anchor in existing `pc.*`) and marked F1 as the draft preference. The central Product-scoped PC logical model has not yet had its detailed physical model approved. A separate namespace avoids mixing Project and Product identity keys and avoids treating a Project-owned PC row as Product meaning.

### Consequences if approved

- The Product PC model, migrations, registry mapping, authorization, retrieval and consumer inventory must all consistently target the new Product namespace.
- Existing `pc.*` is not renamed or repurposed by this decision alone.
- Exact schema name, table names, constraints and rollout plan are finalized in the physical design, not frozen by this recommendation.

## P-2 — Published revision proof and current head

### Recommendation

Use Product Cognition version membership as the authoritative publication proof:

1. An exact target revision is eligible if the exact Product PC object/revision pair is a member of at least one successfully published Product PC version for the same Product.
2. Historical published revisions remain eligible as exact immutable targets (per approved logical D-1).
3. The current published head for an object is the revision pinned for that object in the latest published Product PC version containing it, under the Product-wide version sequence.
4. Do not treat a mutable draft pointer such as `current_revision_id` as a published-head indicator unless the approved Product PC schema explicitly guarantees that semantic.
5. A newer current published revision makes the older pinned revision `target_superseded` for current coverage (per approved logical D-5), without rewriting the old ProjC assertion.

The Product PC physical contract must define how a Product version is ordered, how a missing object member is interpreted, and how archived Product versions participate in “latest published” selection.

## P-3 — Association-instance provenance and integrity

### Recommendation

For `implements` only, store both values as server-derived typed fields on `projc.relationship` and `projc.relationship_revision`:

- `target_product_id`
- `product_project_link_id`

The server derives `target_product_id` from the resolved Product PC object and obtains `product_project_link_id` from the exact active `core.product_project_link` row matching that Product and the source Project.

Recommended integrity semantics:

- Add a candidate unique key on `core.product_project_link` over `(tenant_id, project_id, product_id, id)`.
- Add a matching composite FK from the ProjC relationship identity and relationship-revision snapshot to the exact association row. Use NO ACTION/RESTRICT; never cascade-delete ProjC history.
- Add CHECK semantics: `implements` requires both Product/link fields; unrelated ProjC relationship types leave them null.
- Include `product_project_link_id` in the `implements` active-identity uniqueness key, so a new association instance can receive a new assertion after re-link without rewriting the old assertion.
- Include both Product ID and association ID in the relationship revision canonical hash.
- Treat Product ID, association ID, and endpoint identity fields as immutable identity anchors after relationship creation.
- Add/verify database immutability protection for `projc.relationship_revision`. Current source has no dedicated relationship-revision immutable trigger; the existing GAP-37 guards cover cognition revisions and version members, not this table. The implementation must include UPDATE/DELETE rejection probes.
- Do not add ON DELETE CASCADE. Product–Project links are soft-withdrawn and retained; ProjC assertions must remain historically queryable.

This recommendation uses an existing pattern: migration 0037 already adds ProjC FK edges to `core.*` and ProjC aggregates. It is not a proposal to remove ProjC's existing integrity strategy.

## P-4 — ProjC relationship REST surface

### Recommendation

Add the following Project-context routes, matching the existing `/v1/projc/objects` and `project_id` query convention:

| Method | Route | Purpose |
|---|---|---|
| POST | `/v1/projc/relationships?project_id={id}` | Create a relationship draft, including `implements` |
| GET | `/v1/projc/relationships?project_id={id}` | List relationship identities and derived coverage |
| GET | `/v1/projc/relationships/{relationship_id}?project_id={id}` | Read relationship and immutable revision history |

The `implements` body carries source Project Cognition object/revision and target Product Cognition object/revision. It does **not** grant authority to provide Product ID or link ID. The server resolves both.

- Draft creation calls the existing application-level relationship service after its endpoint resolver is replaced with the approved typed Product PC read port.
- The relationship is formalized only through the existing ProjC proposal → human approval → ProjC version publication chain.
- Do not add a direct “publish relationship” endpoint that bypasses proposal approval, version snapshot, audit or outbox.
- Keep the existing `POST /v1/pm/projc/proposals/{proposal_id}/decide` human/A3 gate.
- Error mapping must avoid disclosing inaccessible Product PC target existence; inactive link or stale revision should return stable conflict/validation categories with detailed reasons restricted to audit.

Exact JSON schema, pagination, filters and response envelope are to be frozen in the final API specification after this route decision is approved.

## P-5 — Association-first publication lock and assertion timestamp

### Recommendation

Use one shared association-row serialization barrier for ProjC formal publication and Product–Project link withdrawal.

Publication protocol:

1. Begin the ProjC publication transaction.
2. Pre-read the approved proposal's immutable relationship revision set only to discover the association IDs that need locking.
3. Sort distinct association UUIDs and lock each exact active `core.product_project_link` row `FOR UPDATE`; verify tenant, Product, Project and `withdrawn_at IS NULL`.
4. Then take the existing Project advisory lock, followed by the existing write-operation/idempotency, proposal `FOR UPDATE`, approval `FOR UPDATE` and hash-revalidation sequence.
5. Recompute the proposal hash under lock and prove the preflight association set exactly matches the locked proposal members. Re-resolve source and target objects/revisions and Product publication proof.
6. Apply the existing ProjC human/A3 formal gate and write version members, audit and outbox in the same transaction.
7. Capture the confirmation decision timestamp inside the transaction after all association locks and final endpoint checks, immediately before the publication writes. Do not capture it before transaction start or before lock waits.
8. Commit. Only a committed ProjC version creates a formal assertion.

The Product link withdrawal path already selects the link row `FOR UPDATE` before writing `withdrawn_at`; it is the publication-side lock that is missing. If publication wins the lock, it may commit and a later withdrawal changes derived coverage to `association_inactive`. If withdrawal wins, publication waits and then fails. A re-link has a new ID and cannot revive the old assertion.

Global lock order:

`association rows (sorted UUID) → Project advisory lock → write-operation/idempotency → proposal → approval → remaining aggregate rows`.

The final implementation review must inspect every transaction path touching both association and ProjC aggregates for reverse-order locks and deadlocks.

Assertion time for one relationship revision is the `confirmed_at` of the earliest committed published ProjC version whose `version_member` pins that exact relationship revision. Draft time is not assertion time; failed/rolled-back publications create no assertion.

## Non-decisions / preserved constraints

- The logical decisions D-1 through D-5 are already Owner-approved and remain unchanged.
- `owner_domain='project_cognition'` continues to mean ProjC relationship confirmation authority; it does not redefine the target endpoint owner.
- **Subsequent Owner clarification (2026-12-16; supersedes the preceding access-boundary sentence only):** every Project with an active Product–Project association inherits read access to that Product's Product PC read surface for callers who independently pass the existing Project visibility policy. No separate Product Team membership is required for this read. The association alone does not authorize a caller who cannot access the Project, and it does not grant Product administration, approval or publication authority. Human-only approval/publication gates remain unchanged.
- Product PC and ProjC remain separate ownership domains.
- AI/service cannot pass the protected human formalization gate.
- No Project ID to Product ID substitution or Product fan-out.
- No legacy Project-scoped PC data migration, auto-promotion or backfill.
- This record does not authorize Rust code, DDL, migrations, tests, PRs, deployment or cutover.

## Approval

**OWNER APPROVAL RECORDED — 2026-12-16.** The Owner approved all five recommendations P-1 through P-5 with the instruction “go”. No exceptions or modifications were specified.

This approval authorizes completion and formalization of the physical/API design contract only. It does not authorize Rust code, API implementation, DDL, schema changes, migrations, tests, historical data migration, backfill, cutover, PR merge, deployment or production operations. Those remain separately gated.

## Verification boundary

This record is an Owner-approved design decision artifact derived from the source-backed Physical/API readiness review. Approval was recorded from the Owner's explicit “go” instruction on 2026-12-16. No tests, runtime checks or database operations were performed for this record.
