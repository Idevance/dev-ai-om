# ProjC `implements` REST Wire Contract V1 (WP-4)

- Date: 2026-12-16
- Status: **OWNER-APPROVED DESIGN ONLY — 2026-12-16; implementation not authorized**
- Governing repository: `Idevance/dev-ai-om`
- Source baseline: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`
- Depends on: Owner-approved D-1…D-5, P-1…P-5; WP-0…WP-3 design contracts.

> Design only. No API implementation, Rust changes, OpenAPI generation, gateway route changes, tests, deployment or PR/merge is authorized.

## 1. Purpose and route boundary

This contract adds the Project-scoped ProjC relationship surface approved by P-4, under the existing `/v1/projc/relationships` namespace.

| Method | Route | Purpose |
|---|---|---|
| POST | `/v1/projc/relationships?project_id={uuid}` | Create a relationship draft; supports `implements` |
| GET | `/v1/projc/relationships?project_id={uuid}` | List Project relationships |
| GET | `/v1/projc/relationships/{relationship_id}?project_id={uuid}` | Read one relationship and its current revision |

No direct relationship publish, approve, reject, confirm, or version-commit endpoint is added. Formalization remains the existing ProjC proposal → human approval → ProjC version publication chain.

## 2. Context and authorization

### 2.1 Required Project context

All three routes require `project_id` as a UUID query parameter. Missing or malformed `project_id` returns `400 bad_request`. The handler must run the existing `require_project_visible` check before reading relationship rows or resolving any target. At the pinned source baseline, this helper deliberately returns `404 project not found` for an invisible or nonexistent Project; preserve that non-disclosure behavior rather than converting it to 403.

This contract retains the existing Project-context convention used by `/v1/projc/objects`. The request's authenticated caller identity is preserved; no TrustedHuman impersonation or service identity substitution is allowed.

### 2.2 Product selection for `implements`

For `implements` only, add optional query parameter `product_id={uuid}` as an explicit Product context selector:

- If the Project has exactly one active Product–Project association, omission may resolve that unique association.
- If it has multiple active Product associations, `product_id` is required; otherwise return `400 invalid_context`.
- If supplied, `product_id` must match exactly one active association for this Project and authenticated Tenant; otherwise return the same non-disclosing `404 target_not_found` response used for inaccessible/nonexistent target context.
- If no active association exists, return `404 target_not_found`.
- The server resolves and persists the exact `product_project_link_id`; clients never provide a link ID.
- The selector does not grant access by itself. Existing Project visibility plus exact active association checks are mandatory.
- For non-`implements` relationship types, `product_id` is invalid and returns `400 invalid_request`.

This makes the WP-2 `InvalidContext` outcome actionable at the REST boundary without selecting the first Product or fanning out.

### 2.3 Endpoint authorization

The source endpoint must resolve inside the authorized Project and be an eligible Project Cognition endpoint/revision. For `implements`, the target must resolve through the Product PC typed read port as `pc/feature_module` and an exact historically published Product PC revision. Product owner and tenant checks are independent of Project visibility. Do not query legacy project-scoped `pc.*` as a Product fallback.

AI/service callers may create drafts if their own authenticated Project authorization allows it. They cannot approve or publish; the existing human approval gate remains unchanged.

## 3. Create draft request

### 3.1 Query parameters

| Parameter | Required | Meaning |
|---|---:|---|
| `project_id` | Yes | Project owner context |
| `product_id` | Conditional | Explicit Product selector for `implements` when multiple active associations exist |

### 3.2 JSON body

```json
{
  "relationship_type": "implements",
  "source": {
    "target_domain": "projc",
    "target_type": "repository_module",
    "target_id": "00000000-0000-0000-0000-000000000001",
    "target_revision_id": "00000000-0000-0000-0000-000000000002"
  },
  "target": {
    "target_domain": "pc",
    "target_type": "feature_module",
    "target_id": "00000000-0000-0000-0000-000000000003",
    "target_revision_id": "00000000-0000-0000-0000-000000000004"
  },
  "properties": {},
  "change_summary": "Connect repository module to the published product capability."
}
```

Rules:
- `relationship_type` is required and must be an active ProjC relationship type.
- `source` and `target` are typed DomainRefs; all four fields are required for this V1 `implements` form.
- The source domain/type must be `projc/repository_module`; the target domain/type must be `pc/feature_module`.
- Both supplied revision IDs are exact pins, not “latest” aliases. The source revision must be valid in the Project's ProjC domain; the target revision must be a member of a committed published Product PC version.
- `properties` is an object; default is `{}`. V1 relationship-type-specific property schema validation remains a separate dictionary/schema concern; reject non-object values.
- `change_summary` is optional, nullable, and length-limited to 2,000 Unicode characters.
- Unknown top-level fields are rejected to prevent accidental acceptance of client-owned provenance fields.
- `target_product_id` and `product_project_link_id` are never accepted in the body. If present, reject with `400 invalid_request`.
- The server derives Product and exact association row from the resolved target + Project context; never trust caller-provided provenance.
- For non-`implements` types, use the existing ProjC endpoint semantics; Product selector and Product provenance anchors are forbidden.

## 4. Create draft response

Success returns `201 Created`:

```json
{
  "relationship": {
    "relationship_id": "00000000-0000-0000-0000-000000000010",
    "project_id": "00000000-0000-0000-0000-000000000020",
    "relationship_type": "implements",
    "lifecycle_status": "draft",
    "source": {
      "target_domain": "projc",
      "target_type": "repository_module",
      "target_id": "00000000-0000-0000-0000-000000000001",
      "target_revision_id": "00000000-0000-0000-0000-000000000002"
    },
    "target": {
      "target_domain": "pc",
      "target_type": "feature_module",
      "target_id": "00000000-0000-0000-0000-000000000003",
      "target_revision_id": "00000000-0000-0000-0000-000000000004"
    },
    "revision": {
      "revision_id": "00000000-0000-0000-0000-000000000030",
      "revision_no": 1,
      "content_hash": "sha256:<lowercase-hex>"
    },
    "created_at": "2026-12-16T00:00:00Z"
  }
}
```

The response does not expose internal association row IDs by default. Those IDs are server-side provenance anchors, not client-controlled relationship semantics. Administrative/debug views may expose them only under a separately approved policy.

## 5. List relationships

### 5.1 Query parameters

| Parameter | Required | Default / rule |
|---|---:|---|
| `project_id` | Yes | UUID; authorize before query |
| `relationship_type` | No | Exact type key filter |
| `lifecycle_status` | No | Comma-separated allowlisted values: `identity,draft,active,deprecated,superseded` |
| `source_object_id` | No | UUID filter |
| `target_domain` | No | Canonical domain filter, e.g. `pc` |
| `target_type` | No | Exact target type filter |
| `target_id` | No | Exact target object ID filter |
| `limit` | No | Default 50; min 1; max 100 |
| `cursor` | No | Opaque, URL-safe cursor from prior response |

Reject unknown query parameters and malformed filters with `400 invalid_request`. Do not allow Product-wide listing; all reads remain Project-scoped.

### 5.2 Stable ordering and cursor

Order by `created_at DESC, relationship_id DESC`. Cursor binds the last tuple, Project ID, normalized filters and cursor version. Cursor tampering, filter mismatch or invalid encoding returns `400 invalid_cursor`. A cursor is not an authorization token; every page re-runs Project visibility.

### 5.3 Response

```json
{
  "items": [
    {
      "relationship_id": "00000000-0000-0000-0000-000000000010",
      "relationship_type": "implements",
      "lifecycle_status": "active",
      "source": {"target_domain": "projc", "target_type": "repository_module", "target_id": "...", "target_revision_id": "..."},
      "target": {"target_domain": "pc", "target_type": "feature_module", "target_id": "...", "target_revision_id": "..."},
      "current_coverage_status": "covered",
      "created_at": "2026-12-16T00:00:00Z",
      "updated_at": "2026-12-16T00:00:00Z"
    }
  ],
  "page": {"limit": 50, "next_cursor": null}
}
```

`current_coverage_status` is a derived read-model field, not mutable relationship lifecycle state. V1 values for `implements` are:
- `covered`: association active and pinned target revision is current published revision;
- `association_inactive`: pinned association row is withdrawn;
- `target_superseded`: a newer revision of the same Product PC object is the current published revision;
- `target_unavailable`: exact target cannot currently be resolved in its owning Product PC scope, without rewriting the historical assertion.

If more than one condition applies, use precedence `association_inactive` → `target_unavailable` → `target_superseded` → `covered`; also return a `coverage_reasons` array containing every applicable reason. Historical assertion validity is not revoked by a coverage status.

## 6. Relationship detail

`GET /v1/projc/relationships/{relationship_id}?project_id={uuid}` returns the identity row, current revision snapshot, lifecycle state, proposal/publication references where available, and derived current coverage. It must not silently substitute the latest target revision. Missing, cross-Project or inaccessible relationship returns `404 relationship_not_found`.

## 7. Stable error envelope

All non-2xx responses use:

```json
{
  "error": {
    "code": "invalid_context",
    "message": "Select a Product context for this Project.",
    "request_id": "opaque-request-id"
  }
}
```

Do not expose SQL, table names, cross-tenant existence, inaccessible Product names, internal association IDs, or resolver/storage details.

| HTTP | Code | Meaning |
|---:|---|---|
| 400 | `bad_request` | Missing/malformed Project ID or malformed JSON |
| 400 | `invalid_request` | Unsupported field/filter, wrong endpoint shape, caller-supplied provenance |
| 400 | `invalid_context` | Authorized Project has multiple active Product associations and no Product selected |
| 400 | `invalid_cursor` | Cursor malformed, tampered or filter-mismatched |
| 401 | `unauthenticated` | Missing/invalid authentication |
| 403 | `forbidden` | An otherwise visible resource operation requires a human-only gate or another explicit authorization denial |
| 404 | `project_not_found` | Project absent or not visible to the caller; preserve `require_project_visible` non-disclosure semantics |
| 404 | `relationship_not_found` | Relationship absent or outside Project scope |
| 404 | `target_not_found` | Target/Product/association absent, inaccessible, cross-tenant or withdrawn where an active link is required |
| 409 | `revision_not_published` | Exact Product PC revision is not a member of a published Product version |
| 409 | `source_revision_unavailable` | Exact ProjC source revision is not valid in the Project scope |
| 409 | `relationship_conflict` | Active identity duplicate or incompatible lifecycle/CAS state |
| 409 | `association_changed` | Association changed while creating draft; retry after refreshing context |
| 422 | `validation_failed` | Well-formed request violates relationship type endpoint rules |
| 500 | `internal_error` | Unexpected failure; no internal details |

`invalid_context` is distinct from `target_not_found`: it is emitted only after the caller is authorized for the Project and before target lookup. For inaccessible Product/target contexts, retain the non-disclosing 404 behavior.

## 8. Idempotency and concurrency

- Draft creation is not implicitly idempotent. Duplicate active identity returns 409 `relationship_conflict`.
- Do not introduce a client-provided idempotency key unless the existing ProjC write-operation mechanism is explicitly reused and its scope is specified in WP-5/implementation design.
- A draft created while its association is active records the exact association ID. If the association is withdrawn later, the draft remains historical but cannot be formally published.
- A new link after withdrawal has a new ID; the old draft/relationship does not silently migrate to it.
- Draft creation must use a short transaction and revalidate the association before commit. Publication-time revalidation and serialization are specified by WP-5.

## 9. Security and audit

- Run Project visibility authorization before list/detail/create target resolution.
- Product ID is a context selector only; verify tenant and active association server-side.
- Never trust client-supplied Product or link provenance.
- Preserve authenticated caller and audit actor. Draft creation records the caller's true identity.
- AI/service callers may draft; only existing authorized human approval/publication flows may formalize.
- Do not add a Product-wide read API or change Product PC read ACL through these routes.

## 10. Source-backed compatibility notes

Static source review at the pinned baseline confirms:
- `apps/pm-api/src/support.rs::require_project_visible` maps both invisible and nonexistent Projects to `404 project not found`; the new stable envelope must preserve this behavior as `404 project_not_found` (not 403).
- `apps/pm-api/src/knowledge_services.rs` currently mounts `/v1/projc/objects` and detail only; it requires `project_id` and calls `require_project_visible`.
- Existing ProjC error mapping distinguishes NotFound, Forbidden, Invalid and Conflict, but currently returns text-style errors rather than the stable envelope defined here.
- Current list endpoints return `{items: [...]}` without pagination. Cursor pagination is a new contract requirement, not a claim about existing behavior.
- Existing `/v1/pm/projc/proposals/{proposal_id}/decide` remains a distinct decision route; this WP adds no substitute approval route.

## 11. Acceptance checklist

1. All routes require `project_id`; visibility denial happens before resource lookup.
2. Single active Product association resolves uniquely; multiple associations require explicit `product_id`.
3. Explicit Product selector is verified against the exact active same-Tenant Project link; link ID is always server-derived.
4. Request attempts to submit `target_product_id` or `product_project_link_id` are rejected.
5. `implements` source/target domains and types are exactly `projc/repository_module` and `pc/feature_module`.
6. Target revision must be exact and formally published; draft-only revision returns 409.
7. Create returns 201 and only creates a draft; it cannot publish or approve.
8. List pagination is stable, cursor-bound to Project and filters, and authorization repeats on every page.
9. Detail/list never retarget old target revisions; coverage status is derived.
10. Inaccessible and nonexistent target/Product contexts are indistinguishable 404s.
11. AI/service draft creation preserves caller identity; human approval gate remains.
12. All errors use the stable envelope and machine codes.

## 12. Work boundary

WP-4 is the Owner-approved REST wire design baseline. It does not change existing routes, implement cursor pagination, alter the error mapper, add gateway rules, or create tests. All implementation and test work remains separately gated.


## 13. Owner approval (2026-12-16)

The Owner approves WP-4 as the V1 REST wire design baseline, including Project visibility ordering and non-disclosure, explicit Product context selection, server-derived Product–Project link provenance, exact endpoint revision pins, cursor pagination, derived coverage, stable error envelope, and the existing human-only formalization boundary.

Approval is design-only. It does not authorize API/Rust/OpenAPI/gateway changes, tests, deployment, PR creation or merge. Any implementation discrepancy discovered against the pinned source baseline must be raised for reconciliation rather than silently changing this contract.
