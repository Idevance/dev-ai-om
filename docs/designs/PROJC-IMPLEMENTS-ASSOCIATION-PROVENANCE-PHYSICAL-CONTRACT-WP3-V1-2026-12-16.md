# ProjC `implements` Association Provenance Physical Contract V1 (WP-3)

- Date: 2026-12-16
- Status: **WP-3 DESIGN DRAFT — source-backed physical proposal; Owner review pending**
- Governing repository: `Idevance/dev-ai-om`
- Implementation repository: `Idevance/ai-pm`
- AI-PM source baseline: `master@f040e94126f29132b48e8d1fde293a328c12ec42`
- Depends on: approved D-1…D-5, P-1…P-5; WP-0 and WP-1 design approvals; WP-2 resolver design completion.

> Design only. This document does not authorize Rust code, DDL, migrations, database operations, tests, historical data migration, backfill, deployment, PR creation or merge.

## 1. Purpose and scope

WP-3 defines how a ProjC `implements` assertion durably pins the exact Product–Project association instance that was valid for the assertion, while retaining the exact Product PC target identity and revision.

In scope:
- association-instance provenance on ProjC relationship identity and immutable relationship revision;
- tenant/Project/Product/link composite integrity;
- `implements`-specific shape checks and re-link-safe active identity uniqueness;
- relationship-revision hash inclusion and database immutability;
- query/index requirements and physical acceptance probes.

Out of scope:
- Product PC schema design (WP-1);
- typed resolver behavior (WP-2);
- REST request/response contract (WP-4);
- publication/withdrawal transaction and global lock review (WP-5);
- executable test implementation (WP-6);
- code, SQL or migration implementation.

## 2. Source-backed current physical baseline

The following facts were checked by static fetch of the pinned AI-PM source baseline; no database was queried.

| Source | Blob SHA | Verified fact | WP-3 consequence |
|---|---|---|---|
| `migrations/0026_projc_formal_chain.sql` | `b878e59aa8a8fd6f8f6f818ca7a2fced7c303851` | `projc.relationship` and `projc.relationship_revision` persist external target domain/type/id/revision as text; no Product or association-instance anchor exists. | Add typed UUID provenance anchors; do not overload the text DomainRef fields. |
| `migrations/0037_projc_foreign_keys.sql` | `5fba2f217d420a8f5dfadbca5abc9ef181c1bc62` | ProjC has tenant/Project composite FKs and candidate keys for relationship and relationship revision; external Product target/link has no FK. | Extend existing composite-key discipline for the Product–Project link and relationship snapshot. |
| `migrations/0047_product_link_withdraw.sql` | `0307fc96b553151bdeb91098cd2f03927f988121` | Link withdrawal is soft history via `withdrawn_at`; active pair uniqueness is partial; re-link creates a new row/ID. | Pin `core.product_project_link.id`, not only Product/Project pair. |
| `migrations/0063_team_project_ownership.sql` | `9aa154f7efa2ee980b3b0c63d05494199dc0bb8c` | Product–Project link has same-tenant composite FKs to Product and Project; Product has `UNIQUE (tenant_id,id)`. | Composite provenance FK can prove same Tenant, Project, Product and exact link row. |
| `crates/pm-application/src/projc/relationship.rs` | `23bfcda9d696fac01fa10eac6612c01939adee0f` | Relationship revision hash is SHA-256 over a canonical string containing type, directionality, endpoint identity pins, local endpoint revision IDs, source external revision ID and properties; the external target revision ID is not included by the current serializer. Insert writes identity and revision separately. | Extend the canonical hash input with both provenance anchors in fixed positions. |
| `crates/pm-application/src/projc/publish.rs` | `346a2a1ca659ddd5ae4eb838fc66bab82944a114` | Publication consumes proposal member pins and follows the existing Project advisory → write-operation → proposal → approval sequence; it does not re-resolve the external Product target/link. | WP-5 must add association-first locking and under-lock endpoint revalidation; this document only defines the durable anchors. |

## 3. Owner-approved invariants carried into WP-3

The following are already approved design directions, not reopened here:

1. **D-1:** only an exact formally published Product PC revision is eligible; historical published revisions may be pinned.
2. **D-2:** formal assertion time is successful ProjC publication/confirmation transaction time, after association and endpoint revalidation.
3. **D-3:** publication and link withdrawal serialize on the same association row, using one global association-first lock order.
4. **D-4:** immutable assertion history and current coverage are separate; coverage is derived.
5. **D-5:** a newer published revision of the same Product PC object makes an older pin `target_superseded` for current coverage; never retarget history.
6. **P-1:** Product PC is a separate Product-owned namespace (`pcprod.*)); current `pc.*` remains Project-scoped legacy and is not Product authority.
7. **P-2:** publication proof comes from published Product-version membership.
8. **P-3:** `target_product_id` and `product_project_link_id` are server-derived, persisted provenance anchors; both relationship identity and revision carry them; tenant/Project/Product/link integrity, identity uniqueness and immutable revision protection are required.
9. **P-4:** relationship routes remain Project-scoped and use the existing ProjC human approval/publication lifecycle.
10. **P-5:** all exact association rows are locked first in sorted UUID order, then the existing ProjC lock sequence; final validation and confirmation timestamp occur inside the transaction after locks.

## 4. Proposed physical fields

Add the following nullable UUID columns to both `projc.relationship` and `projc.relationship_revision`:

| Column | Nullability | Meaning |
|---|---|---|
| `target_product_id` | nullable; required for `implements` | Server-derived Product owner of the exact Product PC target object. |
| `product_project_link_id` | nullable; required for `implements` | Exact `core.product_project_link.id` association instance joining this ProjC Project to the target Product. |

Rules:
- For `implements`, both fields are NOT NULL.
- For every non-`implements` relationship type, both fields are NULL.
- The values are derived by the typed resolver from the loaded Product PC target and the exact active link row. Client-supplied values are never authoritative.
- The pair `(tenant_id, project_id, target_product_id, product_project_link_id)` is the association provenance tuple.
- The existing `target_ext_domain/type/id/revision_id` fields remain the typed external endpoint locator and exact target revision pin. They are not replaced by the provenance fields.
- The target DomainRef value is canonical `pc`; target type for this relationship is `feature_module`. Existing `owner_domain='project_cognition'` on `projc.relationship_type` continues to identify the relationship confirmation authority and is not changed by this WP.

## 5. Composite key and foreign-key contract

### 5.1 Product–Project link candidate key

Add a candidate key to `core.product_project_link`:

```sql
UNIQUE (tenant_id, project_id, product_id, id)
```

The key exists to support an exact composite FK. Although `id` is already the association row identity, a UUID-only FK would not prove that the row belongs to the same Tenant, Project and Product asserted by ProjC.

### 5.2 ProjC identity anchors

For `projc.relationship`:

- FK `(tenant_id, target_product_id) → core.product(tenant_id, id)`.
- FK `(tenant_id, project_id, target_product_id, product_project_link_id) → core.product_project_link(tenant_id, project_id, product_id, id)`.
- Add a candidate key `UNIQUE (tenant_id, project_id, id, target_product_id, product_project_link_id)` so the revision can prove it snapshots the same identity anchors.

For `projc.relationship_revision`:

- FK `(tenant_id, project_id, relationship_id, target_product_id, product_project_link_id)` to the matching candidate key on `projc.relationship`.
- This FK proves the revision's provenance tuple exactly matches its relationship identity; it prevents a revision from switching Product or association instance.
- Keep existing relationship/revision owner FKs and endpoint FKs. The new FK supplements rather than weakens them.

All new FKs use **NO ACTION / RESTRICT semantics**. Never cascade-delete a Product–Project link, Product, Project or ProjC history through these provenance references. The current link lifecycle is soft withdrawal; a historical row remains addressable.

The nullable anchor pair uses ordinary MATCH SIMPLE FK behavior for unrelated relationship types, with CHECK constraints below ensuring the two anchors are either both populated or both absent.

## 6. CHECK constraints and relationship shape

The database must enforce these invariants on both `projc.relationship` and `projc.relationship_revision`:

1. `target_product_id IS NOT NULL` iff `product_project_link_id IS NOT NULL`.
2. If `relationship_type_key = 'implements'`:
   - `source_object_id IS NOT NULL`;
   - `target_object_id IS NULL`;
   - `target_ext_domain = 'pc'`;
   - `target_ext_type = 'feature_module'`;
   - `target_ext_id IS NOT NULL`;
   - `target_ext_revision_id IS NOT NULL`;
   - both provenance anchors are non-null.
3. If `relationship_type_key <> 'implements'`, both provenance anchors are NULL.

For relationship revisions, additionally preserve the existing requirement that a local source object has an exact `source_object_revision_id`. The Product target revision remains external and is validated through the Product PC typed read port; it is not given a fake FK into a non-existent shared cognition table.

The CHECKs validate shape, not mutable lifecycle facts. They do not prove that a link is currently active or that a Product PC revision is published; those are application resolver and WP-5 transaction checks.

## 7. Re-link-safe active identity uniqueness

The current `uq_projc_relationship_identity` key includes tenant, Project, relationship type and endpoint identity, but excludes association-instance identity. That prevents a new assertion for the same endpoints after a withdrawn link is recreated.

Replace its semantics with two partial unique indexes:

- **`implements` active identity:** tenant, Project, relationship type, source endpoint identity, target endpoint identity, and `product_project_link_id`; predicate includes active identity lifecycle values and `relationship_type_key = 'implements'`.
- **non-`implements` active identity:** preserve the existing tenant, Project, relationship type, source endpoint identity and target endpoint identity key; predicate includes active identity lifecycle values and `relationship_type_key <> 'implements'`.

Endpoint identity expressions retain the current `COALESCE(local_uuid, external_domain:type:id)` semantics. The new `implements` index includes the association ID as a distinct key, so:
- the old assertion remains attached to the withdrawn link ID;
- a re-created link has a new ID and permits a new relationship identity;
- re-link never reactivates or rewrites the old assertion;
- duplicate assertions against the same active association and same endpoints remain rejected.

The physical implementation must verify the existing index name and exact predicate against the migration chain before writing replacement DDL. This document specifies index semantics, not a migration script.

## 8. Canonical relationship revision hash

The current relationship revision hash is SHA-256 over a canonical string with a fixed field order. Static source inspection found that `endpoint_pin` includes only external domain/type/id, and the current serializer includes `source.ext_revision_id` but omits `target.ext_revision_id`. For an `implements` assertion this means the exact external Product PC revision is not currently bound by the relationship revision hash. WP-3 must close this integrity gap by extending the canonical input with, in fixed positions:
1. the normalized exact `target_ext_revision_id`;
2. the normalized UUID string for `target_product_id`;
3. the normalized UUID string for `product_project_link_id`.

For non-`implements` relationships, encode the absent target revision and both absent anchors using the same explicit empty representation used by the canonical serializer. For `implements`, all three values must be present. UUID formatting is canonical lowercase hyphenated form. Do not hash a client-supplied Product ID or a pair lookup result without the persisted link ID.

The hash must bind both the exact external target revision and the immutable association instance, not just the Product/Project pair. Therefore changing the target revision or re-linking the same endpoints necessarily produces a different relationship revision hash. This is a source-backed correctness gap closure, not merely a hash-format extension.

The exact serialization change must be versioned in the implementation plan and covered by golden test vectors in WP-6. No historical hash rewrite or backfill is authorized by this design.

## 9. Database immutability protections

### 9.1 Relationship revision

Add a database guard that rejects every UPDATE and DELETE of `projc.relationship_revision` rows. Revisions are append-only snapshots; corrections create a new revision under the applicable lifecycle rules, never mutate a published or draft snapshot in place.

The guard must reject changes to all columns, not only the two new anchors. A privileged maintenance bypass, if ever required, needs a separate audited Owner-approved mechanism and is not part of V1.

### 9.2 Relationship identity anchors

Add a database guard on `projc.relationship` that prevents changing `target_product_id` or `product_project_link_id` after insertion. Existing mutable lifecycle/current-revision fields remain governed by their current lifecycle commands. The guard must also prevent changing the external target identity fields for an `implements` row in a way that would detach them from the pinned Product/association provenance.

The guard must not prevent legitimate lifecycle transitions or current-revision pointer updates. Its scope is immutable identity/provenance, not the entire relationship row.

### 9.3 Negative probes

WP-6 must prove that:
- UPDATE of any relationship-revision column is rejected;
- DELETE of a relationship revision is rejected;
- changing either identity anchor is rejected;
- changing an `implements` target endpoint identity after insertion is rejected;
- normal lifecycle/current-revision updates remain possible through the approved service path.

## 10. Index and query requirements

| Query / invariant | Required access path or uniqueness |
|---|---|
| Resolve association provenance for a relationship | FK-backed exact lookup by `(tenant_id, project_id, target_product_id, product_project_link_id)` |
| Lock all associations for a proposal | Fetch distinct `product_project_link_id` values from immutable relationship revisions; sort UUIDs in application; lock exact rows by primary key, then revalidate full tuple |
| Find ProjC assertions for an association | B-tree on `(tenant_id, project_id, product_project_link_id)` on relationship and revision as justified by list/coverage queries |
| Enforce `implements` identity uniqueness | Partial unique index including association ID |
| Enforce non-`implements` identity uniqueness | Partial unique index preserving existing endpoint identity semantics |
| Protect Product/Project/link ownership | Composite candidate keys and FKs in §5 |

Do not add speculative GIN, trigram, vector or unrelated retrieval indexes in WP-3. Retrieval indexes are outside this work package.

## 11. Physical acceptance matrix (design-level)

| Case | Required result |
|---|---|
| `implements` relationship has no Product anchor | CHECK rejects |
| `implements` relationship has no association ID | CHECK rejects |
| Only one of the two provenance anchors is present | CHECK rejects |
| Link belongs to another Tenant | Composite FK rejects |
| Link belongs to another Project | Composite FK rejects |
| Link belongs to another Product than `target_product_id` | Composite FK rejects |
| Relationship revision anchors differ from identity anchors | Composite FK rejects |
| Non-`implements` relationship supplies Product/link anchors | CHECK rejects |
| `implements` target domain/type is not canonical `pc/feature_module` | CHECK rejects |
| `implements` target revision ID is absent | CHECK rejects |
| Link is withdrawn after publication | Historical row/FK remains; current coverage derives association inactive |
| Link is withdrawn and recreated | New link ID permits a new assertion; old assertion remains pinned to old ID |
| Duplicate `implements` endpoints on the same link | Unique index rejects |
| Same endpoints on a newly created link ID | New identity is permitted |
| UPDATE/DELETE of relationship revision | Immutability guard rejects |
| Change relationship identity anchors after insert | Immutability guard rejects |

## 12. Open questions / explicit dependencies

1. **Source-object type enforcement:** CHECK constraints cannot safely prove that `source_object_id` is a `repository_module` without a cross-table trigger. The typed ProjC resolver/service must enforce it; WP-6 must include wrong-source-type negative tests. Do not add a trigger solely to duplicate typed application validation unless schema review finds a concrete bypass.
2. **External Product revision FK:** there is no shared FK target for Product PC revision in the current ProjC schema. The Product PC typed read port proves exact object/revision ownership and published-version membership. Do not add an FK to legacy `pc.*` or assume Product PC table names beyond the approved `pcprod.*` boundary.
3. **Anchor history for non-implements relationships:** anchors are null for all non-`implements` relationship types. This keeps the schema additive and avoids conflating ProjC relationship ownership with Product association provenance.
4. **Current link status:** FK existence proves historical identity only. Active status must be rechecked at draft validation and under the shared row lock at formal publication (WP-5).
5. **Hash versioning:** exact canonical serializer compatibility and golden vectors are WP-6 acceptance items; no legacy rows are to be backfilled.

## 13. Work boundary and next step

WP-3 design drafting is based on static source review of the pinned AI-PM commit and approved central decisions. It does not claim DDL, database behavior, immutability triggers, race handling or tests have been implemented.

**Next:** review this physical proposal against the approved P-3 direction, then freeze WP-4 REST wire contract and WP-5 publication/withdrawal transaction contract. WP-3 requires Owner review before it can be marked design-complete. Implementation remains separately gated by WP-7 and explicit Owner authorization.
