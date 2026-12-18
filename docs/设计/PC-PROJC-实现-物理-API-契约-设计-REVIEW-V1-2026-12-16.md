# PC↔ProjC `implements` Physical/API Contract — Design Readiness Review V1

- Date: 2026-12-16
- Status: **OWNER-APPROVED DESIGN DIRECTION — physical/API contract finalization in progress; implementation remains blocked**
- Logical contract: Owner-approved D-1 through D-5 (2026-12-16)
- Source repository: `Idevance/ai-pm`
- Source baseline: `master@f040e94126f29132b48e8d1fde293a328c12ec42`
- Documentation authority: `Idevance/dev-ai-om`
- Implementation authority: `Idevance/ai-pm`

> This document advances the approved logical contract into physical/API design analysis. It is not a final DDL/API specification and does not authorize code, schema, migration, test, backfill, historical migration, cutover or deployment. It records verified source facts, approved design direction, remaining design dependencies and the implementation boundary.

## 1. Executive result

**Result: P-1 through P-5 approved; design direction accepted. The detailed physical/API specification still has explicit upstream model and protocol dependencies, so implementation remains blocked.**

The central logical contract is coherent, but the current AI-PM physical model does not yet contain a Product-scoped PC target that the resolver can safely load:

1. In the pinned current AI-PM migration chain, `pc.cognition_object`, `pc.cognition_revision` and `pc.cognition_version` are Project-scoped with `project_id`; there is no Product-scoped PC object table or `product_id` owner anchor in the current PC schema.
2. Owner decision P-1 now selects the separate Product PC physical namespace direction (F1; provisionally `pcprod.*`), while keeping existing Project-scoped `pc.*` as PC-J/legacy data. The exact schema/table layout and detailed PC-P model remain to be finalized. P4-03's broader DR-02 protocol-domain choice (PC-P vs PC-J DomainRef routing) is a separate unresolved decision and must not be inferred from P-1.
3. The existing ProjC `implements` service validates the ProjC source endpoint but does not resolve the Product PC target or active Product–Project association.
4. ProjC relationship draft creation exists as an application service, but no REST relationship-create/list/detail route is present in the current ProjC router; the exposed ProjC REST surface is object browsing plus proposal decision.
5. The ProjC publish transaction consumes approved proposal members but does not re-resolve external PC endpoints or revalidate Product–Project association at formal publication.

Therefore, **do not point the new resolver at the existing `pc.cognition_object` table**: that table is Project-owned in this baseline. Doing so would reintroduce the exact Project-ID/Product-ID substitution and multi-Product ambiguity prohibited by the approved logical contract.

## 2. Verified current-source facts

All source facts below were checked against `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`, which was confirmed as the repository `master` HEAD during this review.

### 2.1 Product PC is not physically Product-scoped yet

- `migrations/0001_baseline.sql`: `pc.cognition_object`, `pc.cognition_revision` and `pc.cognition_version` contain `project_id`; `pc.cognition_object` has no `product_id`.
- The repository's prior P4-03 code-evidence audit records a full migration grep with zero `product_id` columns in the existing `pc.*` schema and describes current PC scope as Project-only.
- The central [Product-scoped PC Data Model V1](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md) is a proposed logical model. Its header states: **PC-PROD-01 scope boundary approved; detailed model not yet Owner-approved**. It explicitly says it is not physical DDL, API contract, migration or implementation authorization.
- AI-PM's P4-03 ownership-boundary design previously compared F1 (separate Product PC schema, e.g. `pcprod.*`) and F2 (add a mutually exclusive `product_id` owner anchor to existing `pc.*` tables), with F1 marked as the preference in that draft. This is not an approved physical choice.

**Design consequence:** the Product PC physical namespace and owner-key design must be finalized before any executable Product target query or FK can be specified. The resolver must depend on a typed Product PC read port/adapter, not hard-code the legacy Project-scoped `pc.*` tables as the Product authority.

### 2.2 Product–Project association is already a durable lifecycle row

Verified current physical/service behavior:

- `migrations/0038_org_model_phase1.sql` creates `core.product_project_link` with stable `id`, `product_id`, `project_id`, `tenant_id`, `created_by`, `created_at`.
- `migrations/0047_product_link_withdraw.sql` adds `withdrawn_by` and `withdrawn_at`, replacing pair uniqueness with partial unique index `uq_product_project_link_active(product_id, project_id) WHERE withdrawn_at IS NULL`. A re-link after withdrawal creates a new row/ID.
- `migrations/0063_team_project_ownership.sql` adds composite tenant FKs from the link to both `core.product(tenant_id,id)` and `core.project(tenant_id,id)`.
- `product::end_product_link` selects the link row `FOR UPDATE`, checks trusted-human/team authority, updates `withdrawn_at/withdrawn_by`, writes audit and commits in one transaction.
- `product::create_product_link` locks the Product row, requires a same-tenant/same-owning-Team Project, requires a trusted human active Team Member, then inserts the new link row. The link is explicitly not an authorization grant.

**Design consequence:** the link row's `id` is the association-instance identity. Pair `(product_id, project_id)` alone is insufficient for historical provenance because it can be withdrawn and recreated.

### 2.3 Existing ProjC relationship persistence and resolver

- `migrations/0026_projc_formal_chain.sql` defines `projc.relationship` and `projc.relationship_revision`. Cross-domain endpoints are stored as `ext_domain/type/id/revision_id` text fields. `migrations/0037_projc_foreign_keys.sql` later adds 79 FK edges, including ProjC-to-`core.*` ownership/principal references and ProjC-internal object/revision closure; it does not add an FK for the external Product PC endpoint or Product–Project association.
- The seeded `implements` relationship is directed from `repository_module` to `pc.feature_module`, with `owner_domain='project_cognition'`. The relationship authority and endpoint owner are separate concepts.
- `uq_projc_relationship_identity` currently keys active identity by tenant, Project, type and source/target endpoint identity; it does not include a Product–Project association instance.
- `projc::create_relationship_draft` resolves ProjC-local objects and revisions. For external targets, it checks the domain channel and enforces revision presence only for selected domains; it has no Product PC branch and no Product–Project link check.
- The current external `pc` target therefore passes only the channel/type layer. It is not proven to be a Product-owned object or a published Product revision.

### 2.4 Formal publication does not currently close the external endpoint

- `projc::publish_version` publishes an approved ProjC proposal as a complete Project-scoped cognition version.
- Its current lock order is documented in code as Project advisory lock → write-operation/idempotency → proposal `FOR UPDATE` → approval `FOR UPDATE` and hash revalidation → human/A3 gate → member/snapshot build → version/member writes → closure checks → audit/outbox.
- The publish implementation reads relationship identity/revision member IDs, but does not call `resolve_endpoint` and contains no `target_ext_*` lookup. Thus the Product PC target and association are not revalidated at the formal publication boundary.
- The current `confirmed_at` is fetched before the authorization call and before the publish transaction begins. It is not a reliable implementation of the newly approved assertion-time rule where lock waits and final validation must be included.

### 2.5 Current REST surface

- `apps/pm-api/src/knowledge_services.rs` exposes `GET /v1/projc/objects`, `GET /v1/projc/objects/{object_id}`, and `POST /v1/pm/projc/proposals/{proposal_id}/decide` (with `project_id` query context).
- No ProjC REST route currently creates, lists or reads relationship records. The application-level `create_relationship_draft` service is not a public HTTP route in this baseline.
- Product link routes already exist: `GET/POST /v1/pm/products/{product_id}/links` and `POST /v1/pm/product-links/{link_id}/end`.

## 3. Required logical-to-physical mapping

The following mapping direction is approved at the boundary level by P-1 through P-5. Exact table names, constraints, Product PC version-member schema and protocol-domain routing remain design dependencies; do not treat these logical port names as implemented symbols.

| Logical concept | Physical source / target | Requirement |
|---|---|---|
| ProjC source | `projc.cognition_object` + `projc.cognition_revision` | Resolve in the owning Project; require `repository_module`; exact revision belongs to exact object and Project |
| Product PC target | **Future approved Product-scoped PC store/read port** | Must resolve exact `feature_module`; derive `product_id` from the loaded object; never accept caller-supplied Product ID as proof |
| Product revision publication | Future Product PC published-version membership | Exact target revision must be a member of at least one formally published Product version |
| Product–Project association | `core.product_project_link` | Require active row at draft validation and again at formal publication; same tenant and owning Team |
| Association provenance | Stable `core.product_project_link.id` | Pin the exact association instance in the ProjC assertion revision |
| Formal assertion time | First published ProjC version containing the exact relationship revision | Derive from the earliest successful published ProjC version membership; retain draft creation separately |

The resolver should be expressed as a domain-facing Product PC read port, for example:

- `resolve_product_feature_module(tenant_id, object_id)` → server-derived Product owner, object type, lifecycle and owning Team.
- `resolve_published_product_revision(tenant_id, product_id, object_id, revision_id)` → exact object-bound Product revision plus proof that it belongs to a published Product version.
- `current_published_product_revision(tenant_id, product_id, object_id)` → current published head used by coverage projection.

These are logical port contracts, not approved Rust names or current implementations.

## 4. Recommended ProjC assertion storage changes

### 4.1 Pin the association instance, not only the Product/Project pair

Recommended nullable typed field on both the ProjC relationship identity and immutable relationship-revision snapshot:

- `product_project_link_id` (UUID; required for `implements`, null for unrelated ProjC relationship types).

Rationale:

1. It identifies the exact association instance that was active when the assertion was formally published.
2. Withdrawal followed by re-link produces a different ID; old assertions remain attached to the withdrawn association and cannot become current merely because the pair is linked again.
3. It gives publication a concrete row ID to lock, rather than relying on a pair lookup that could bind to a replacement link.
4. It allows the active relationship identity uniqueness rule for `implements` to include the association instance, so a new assertion can be created after re-link without rewriting the old relationship's historical revision.
5. The relationship revision hash must include this association ID. The current ProjC migrations do not establish a dedicated immutable trigger for `projc.relationship_revision` (the implemented GAP-37 guards cover `cognition_revision` and `version_member`; relationship guard work was explicitly outside that batch). Although the current service path only inserts revision 1 and has no update/delete writer, the new association snapshot must not be treated as tamper-proof until an explicit database immutability guard and negative UPDATE/DELETE probes are included in the implementation acceptance.

ProjC is not a zero-FK schema: migration 0037 establishes an existing pattern of tenant-safe FKs to `core.*` and internal ProjC aggregates. The external Product PC endpoint remains text-backed and has no target FK. A narrow FK from the new association provenance to `core.product_project_link` is therefore a viable physical option, not a novel cross-schema convention; the final design must decide whether to add a composite candidate key such as `(tenant_id, project_id, product_id, id)` on the link and a matching composite FK from the ProjC assertion. Any such FK must be NO ACTION/RESTRICT (never cascade-delete historical ProjC assertions). Independently of FK choice, the application resolver must verify tenant, Product, Project and exact link ID together and revalidate `withdrawn_at IS NULL` under the shared row lock.

### 4.2 Identity uniqueness after re-link

The current `uq_projc_relationship_identity` excludes association ID and treats an active `implements` assertion for the same endpoints as the same identity. Because withdrawal must not rewrite old published relationship history, re-link needs a new assertion identity.

Recommended index semantics:

- `implements`: active uniqueness key includes `product_project_link_id` in addition to tenant, Project, relationship type, source identity and target Product PC identity.
- Non-`implements` relationship types retain their existing identity semantics.
- The old relationship remains historically queryable and remains pinned to the old association ID.
- The new link instance permits a new assertion; it does not reactivate the old assertion.

Exact partial-index DDL, expression form and duplicate policy remain subject to schema review.

## 5. Draft creation and formal publication protocol

### 5.1 Draft creation

1. Authenticate caller and derive tenant from trusted context.
2. Resolve owning Project and require Project visibility/ProjC write authority.
3. Resolve source `repository_module` and exact source revision.
4. Resolve Product PC target using the approved Product PC read port; require target type `feature_module`.
5. Derive Product ID, tenant and owning Team from the loaded PC object/Product aggregate.
6. Resolve exactly one active `core.product_project_link` row for the derived Product + source Project; verify tenant and owning Team.
7. Store `product_project_link_id` and exact target PC revision in the ProjC relationship identity/revision snapshot.
8. Do not mutate Product PC and do not grant visibility from the link.
9. Draft-time validation is advisory for formalization: publication must repeat all mutable eligibility checks.

### 5.2 Formal ProjC publication

The approved D-2/D-3 decisions require association validation and withdrawal to serialize at the formal publication boundary.

Recommended lock protocol:

1. Begin the ProjC publication transaction.
2. Read the approved proposal's immutable member/revision set sufficiently to discover all `implements` association IDs. Treat this as a preflight read only; do not rely on it as validation.
3. Sort distinct association IDs deterministically and lock each exact active `core.product_project_link` row `FOR UPDATE`. Require each row to match the expected tenant, Product and Project and `withdrawn_at IS NULL`. Missing, withdrawn or mismatched rows fail closed.
4. Only after association locks are acquired, take the existing Project advisory lock, then continue the established ProjC write-operation → proposal → approval lock sequence.
5. Under the locked proposal, recompute its hash and verify the relationship-revision set and association IDs are identical to the preflight set. Any difference aborts.
6. Re-resolve every ProjC source and Product PC target revision. Require exact object/revision ownership and Product publication proof. Recheck the association row while holding its lock.
7. Apply the existing ProjC human/A3 approval gate and publish the ProjC version atomically with version members, audit and outbox.
8. Capture the formal decision timestamp **after all association locks and endpoint validations have succeeded**, inside the transaction, immediately before the publication writes. Do not capture it before transaction start or before lock waits.
9. Commit. Only a committed ProjC version establishes the formal assertion.

The existing Product link withdrawal path already locks the same link row `FOR UPDATE` before setting `withdrawn_at`. The missing half is ProjC publication acquiring that same row first. With this shared row lock:

- Publication wins first → it may commit while the link is active; subsequent withdrawal makes the current coverage projection association-inactive.
- Withdrawal wins first → publication waits, then observes the withdrawn row and fails.
- Re-link creates a new association ID and does not revive assertions pinned to the old ID.

**Global lock order:** association rows (sorted by UUID) → Project advisory lock → write-operation/idempotency → proposal row → approval row → remaining aggregate rows. Every future path that touches both the association and ProjC publication aggregate must follow this order. The final implementation must be checked for hidden reverse-order locks and transaction-boundary violations.

### 5.3 Assertion time and D-2 interpretation

A ProjC version can publish multiple relationship revisions at once. The formal assertion time for a particular relationship revision is therefore:

- the `confirmed_at` of the earliest successfully published ProjC cognition version whose `version_member` pins that exact relationship revision;
- draft creation time is not assertion time;
- a failed/rolled-back publication creates no assertion;
- subsequent versions carrying the same revision do not change its original assertion time.

The implementation should set the version's confirmation timestamp after locks and final validation, within the transaction. If the business later requires a database commit timestamp rather than the in-transaction confirmation decision time, that is a separate timestamp-semantics decision; do not label a pre-transaction timestamp as commit time.

## 6. Current coverage projection

Coverage remains a derived read model; do not mutate published ProjC relationship revisions.

For each published `implements` relationship revision, derive:

- `assertion_at`: earliest published ProjC version confirmation time containing the revision;
- `association_status`: whether the exact pinned `product_project_link_id` is still active;
- `target_revision_status`: whether the exact Product PC revision remains published/readable;
- `target_is_current`: whether the exact revision equals the current published revision of the same Product PC object;
- `coverage_state`: `current`, `association_inactive`, `target_superseded`, `target_unavailable`, `historical_only`, or `unresolved_legacy`;
- `coverage_reasons[]`: preserve multiple simultaneous reasons.

For D-5, **do not use a mutable draft pointer such as `current_revision_id` as the current published head unless the Product PC physical model explicitly guarantees that it points only to a published revision**. Prefer the latest published Product version membership for the exact object, or a separately defined Product PC published-head projection.

## 7. Proposed HTTP surface (not yet implemented)

Keep existing Project-context conventions and endpoint authorization. Proposed routes:

| Method | Route | Purpose |
|---|---|---|
| POST | `/v1/projc/relationships?project_id={id}` | Create an `implements` or other permitted ProjC relationship draft |
| GET | `/v1/projc/relationships?project_id={id}` | List relationships for the Project; current/historical coverage fields are derived |
| GET | `/v1/projc/relationships/{relationship_id}?project_id={id}` | Read relationship identity, revision history, exact target pin and coverage projection |
| POST | Existing ProjC proposal/decision workflow | Include relationship identity + exact relationship revision as a proposal member; approval and publication remain the existing ProjC human-gated lifecycle |

Proposed `implements` request shape (illustrative logical JSON, not frozen wire schema):

```json
{
  "relationship_type": "implements",
  "source": {
    "domain": "project_cognition",
    "type": "repository_module",
    "id": "source-object-uuid",
    "revision_id": "source-revision-uuid"
  },
  "target": {
    "domain": "product_cognition",
    "type": "feature_module",
    "id": "product-pc-object-uuid",
    "revision_id": "published-product-pc-revision-uuid"
  },
  "properties": {},
  "change_summary": "..."
}
```

The server derives `product_id` and `product_project_link_id`; neither is accepted as caller authority. If supplied for optimistic hints, they must be ignored or compared against server-derived values, never trusted.

Response should return relationship ID, relationship revision ID, draft lifecycle, exact source/target pins and association provenance identifier only to an authorized caller. Formal assertion status/time must not be returned until the revision is present in a committed ProjC published version.

### API authorization and error behavior

- Project visibility and ProjC relationship write authority are checked independently.
- Product PC target visibility is checked independently under the Product owning Team policy.
- Product–Project link is not an access grant.
- AI/service may draft only if the existing ProjC draft policy allows; it cannot pass the formal human/A3 publication gate.
- Do not expose whether a Product PC object exists to a caller who lacks Product visibility. Use non-disclosing 404/403 mapping consistent with existing API policy.
- Inactive association, stale endpoint/revision, non-published target and concurrent withdrawal map to stable conflict/validation categories; detailed internal causes go to protected audit.

## 8. Minimum physical/API acceptance matrix

| Scenario | Required result |
|---|---|
| Current legacy Project-scoped `pc.cognition_object` is supplied as Product PC target | Reject; no Project→Product substitution |
| Target Product PC object is absent, wrong type or not Product-owned | Reject without leaking inaccessible existence |
| Target revision belongs to another object/Product | Reject |
| Target revision is draft/unpublished | Reject |
| Exact historical published target revision | Accept if association and authorization are valid |
| Project is linked to multiple Products; target resolves to one Product | Check only the derived Product's link; no fan-out |
| Caller supplies a Product ID inconsistent with target object owner | Ignore/reject; server-derived owner wins |
| Product and Project tenant or owning Team differ | Reject |
| Association withdrawn before draft | Reject draft |
| Association withdrawn after draft but before formal publication | Reject publication |
| Publication acquires association lock first | Publish; later withdrawal yields `association_inactive` coverage |
| Withdrawal acquires association lock first | Publication fails after waiting |
| Association is withdrawn and recreated | New association ID; old assertion remains inactive; new assertion required |
| Newer Product PC revision becomes current published head | Old pin remains immutable and is `target_superseded` in current coverage |
| Proposal includes multiple `implements` relationships | Lock all distinct association IDs in deterministic order |
| Same endpoints are reasserted after re-link | New relationship identity is permitted for new association ID |
| AI/service attempts formal ProjC publication | Existing human/A3 gate rejects |
| ProjC approver attempts to edit or publish Product PC | No Product PC write path is exposed |

## 9. Approved decisions and remaining design dependencies

Owner decisions P-1 through P-5 are now approved. The remaining work is to turn those decisions into exact physical/API contracts and reconcile adjacent PC architecture decisions:

1. **PC-P model and schema detail (P-1):** separate Product PC namespace is approved; exact schema/table names, Product ownership FKs, indexes, lifecycle tables and migration sequencing remain to be specified. Existing `pc.*` stays Project-scoped PC-J/legacy and must not be silently repurposed. The central Product-scoped PC logical model still needs a complete, internally consistent physical mapping.
2. **DomainRef protocol routing:** P4-03 DR-02 separately distinguishes business domain, protocol domain identifier and physical schema. P-1 chooses the physical separation direction but does not decide whether PC-P uses a separate protocol domain value or a scoped discriminator. Reconcile before freezing resolver/API wire contracts.
3. **Published-version query detail (P-2):** specify Product version ordering, publication status, member uniqueness, missing-member semantics and archive behavior. Exact historical eligibility and current-head resolution must use published-version membership, never a draft pointer.
4. **Association provenance DDL detail (P-3):** specify candidate key and composite FK on `core.product_project_link`, relationship/revision columns, CHECK and partial unique-index predicates, canonical hash fields, NO ACTION/RESTRICT behavior and DB immutability trigger. The approved design requires UPDATE/DELETE rejection probes for relationship revisions.
5. **REST wire contract (P-4):** freeze exact request/response schemas, pagination, error categories, non-disclosure behavior and relationship draft workflow integration. Formalization remains the existing human/A3-gated ProjC proposal/publication chain.
6. **Transaction implementation contract (P-5):** finalize SQL lock sequence, preflight/under-lock set comparison, all multi-link ordering and full deadlock analysis. Timestamp is captured only after association locks and endpoint revalidation, inside the publication transaction.
7. **Compatibility reconciliation:** align Product PC domain registry, PC-P/PC-J terminology, retrieval/read ports and consumer references with the approved separate physical namespace. No old Project-scoped PC rows may be auto-promoted or migrated under this approval.

## 10. Work boundary and next safe step

Completed in this review:
- current source and migration inspection;
- physical mismatch and missing revalidation identified;
- association-instance provenance and re-link uniqueness consequences identified;
- draft/publish/API contract shape proposed;
- acceptance matrix and upstream Owner gates recorded.

Not performed:
- no Rust code changes;
- no SQL migration or schema changes;
- no database or runtime queries;
- no tests or CI runs;
- no PR creation or merge;
- no legacy data migration or backfill.

**Next safe step:** finalize the PC-P/PC-J physical and DomainRef protocol mapping against P4-03, then produce the exact Product PC published-version read contract, ProjC association DDL contract, REST wire contract and transaction/lock specification. Only after independent review of those artifacts should this document be upgraded to implementation-ready. P-1 through P-5 approval does not authorize implementation.
