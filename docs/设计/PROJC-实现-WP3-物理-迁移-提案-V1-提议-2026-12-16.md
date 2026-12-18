# ProjC `implements` Association Provenance — Physical Migration Proposal V1 (WP-3 implementation candidate)

- Date: 2026-12-16
- Status: **PROPOSED — awaiting explicit Owner approval. This document is not implementation authorization and contains no executed DDL.**
- Governing repository: `Idevance/dev-ai-om`
- Implementation repository: `Idevance/ai-pm`
- Source baseline verified: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42` (re-fetched and re-confirmed during WP-8 on 2026-12-16)
- Produced by: WP-8 production correction — critical dependency gate (WP-8.0)
- Trigger record: [WP-8 Implementation Report](../../result/WP-8-PROJC-IMPLEMENTS-PRODUCTION-CORRECTION/README.md)
- Design authority: [WP-3 Association Provenance Physical Contract V1](PROJC-IMPLEMENTS-ASSOCIATION-PROVENANCE-PHYSICAL-CONTRACT-WP3-V1-2026-12-16.md) (Owner-approved design only); [WP-5 Transaction Contract V1](PROJC-IMPLEMENTS-PUBLICATION-WITHDRAWAL-TRANSACTION-CONTRACT-WP5-V1-2026-12-16.md); [PC↔ProjC Physical/API Owner Decision Record](../governance/decisions/PC-PROJC-PHYSICAL-API-OWNER-DECISION-RECORD-2026-12-16.md) (P-3)

## 1. Why this proposal exists

The WP-8 dispatch stops at its critical dependency gate if the WP-5 transaction-contract implementation requires WP-3 physical artifacts (anchor columns, composite FKs, CHECK constraints, identity indexes, hash changes, immutability triggers). WP-8.0 verified at the pinned baseline:

| Verified fact (exact source) | Consequence |
|---|---|
| Zero occurrences of `target_product_id` / `product_project_link_id` in `migrations/0026…0066` and in all of `crates/` | No persisted association provenance exists |
| No `pcprod.*` schema in any migration; WP-1 is Owner-approved design only | No Product PC store exists to resolve a target to a Product |
| `crates/pm-application/src/projc/relationship.rs:186-189` — external `pc` targets take the `_ => {}` arm: channel validation only, no existence probe, target persisted as free text | An `implements` draft cannot be mapped to any Product or Link |
| Five of six WP-6 failing tests (PUB-13c, CON-14a, CON-14b, CON-13d, CON-15a) require the publication/edit paths to know **which** Product owner rows and Link rows an `implements` member pins | Exact WP-5 §4/§6 implementation is physically impossible without WP-3 artifacts; the only substitutes (Project-wide link enumeration / Product–Project pair lookup) are forbidden by the WP-8 dispatch |

Per the WP-8 dispatch, this separate proposal describes the exact DDL, migration order, source changes, rollback limitations, test requirements and impact, so the Owner can approve WP-3 implementation explicitly.

## 2. Verified physical baseline (exact schema facts)

| Fact | Source |
|---|---|
| `projc.relationship` / `projc.relationship_revision` persist external endpoints as text quadruples (`*_ext_domain/type/id/revision_id`); no Product/link anchors | migration 0025/0026; `relationship.rs` INSERT column lists |
| Active identity uniqueness: `uq_projc_relationship_identity` unique index on `(tenant_id, project_id, relationship_type_key, COALESCE(source_object_id::text, source domain:type:id), COALESCE(target_object_id::text, target domain:type:id)) WHERE lifecycle_status IN ('identity','draft','active')` | `migrations/0026_projc_formal_chain.sql:247` |
| `core.product` candidate key `uq_product_tenant_id UNIQUE (tenant_id, id)` | `migrations/0063_team_project_ownership.sql:23` |
| `core.product_project_link`: PK `id`; soft withdrawal `withdrawn_by/withdrawn_at` (0047); partial unique `uq_product_project_link_active (product_id, project_id) WHERE withdrawn_at IS NULL`; same-tenant composite FKs to Product and Project (0063:47-51) | migrations 0047, 0063 |
| No production code path executes `UPDATE projc.relationship_revision` or `DELETE FROM projc.relationship_revision` | code search across `crates/`, 2026-12-16 |
| `projc.cognition_version.confirmed_at` is written once at publication; UPDATE rejected by `trg_projc_cognition_version_immutable` | migration 0025:435; publish.rs |

## 3. Prerequisite dependency chain (ordering constraint)

WP-3's anchors are **server-derived** (P-3; WP-3 §4): `target_product_id` comes from the resolved Product PC target object; `product_project_link_id` comes from the exact active link row. Both require a Product PC store and a typed resolver that do not exist yet:

```text
WP-1 (pcprod.* physical schema, design-approved)   → must be implemented first
WP-2 (typed Product PC resolver + read port)       → second
WP-3 (this proposal: anchor DDL + resolver integration) → third
WP-4 (REST routes) and WP-5 (lock phases + eligibility) → follow
```

Consequence: **the anchor DDL alone cannot be fully enforced** — the `implements`-mandatory CHECK (WP-3 §6) would reject every new `implements` draft because the current resolver cannot populate anchors. Two implementation shapes are therefore offered in §8 (Owner decision D1).

## 4. Proposed migration (candidate `0067_projc_implements_provenance_anchors.sql`)

Single additive migration; all statements in one transaction except where noted (§4.7). **Draft DDL semantics — final script is produced only under implementation authorization, after §8 decisions.**

### 4.1 Association candidate key

```sql
ALTER TABLE core.product_project_link
    ADD CONSTRAINT uq_product_project_link_tenant_project_product_id
    UNIQUE (tenant_id, project_id, product_id, id);
```

Supports the exact composite FK below (proves the link row belongs to the same Tenant, Project and Product asserted by ProjC). Existing rows validate trivially (id is the PK); safe to enforce immediately.

### 4.2 Anchor columns (both tables, nullable)

```sql
ALTER TABLE projc.relationship
    ADD COLUMN target_product_id uuid,
    ADD COLUMN product_project_link_id uuid;
ALTER TABLE projc.relationship_revision
    ADD COLUMN target_product_id uuid,
    ADD COLUMN product_project_link_id uuid;
```

Client-supplied values are never authoritative (P-3); the API contract rejects them in bodies (WP-4 API-05/06).

### 4.3 Composite FKs — added `NOT VALID`

```sql
ALTER TABLE projc.relationship
    ADD CONSTRAINT fk_projc_relationship_target_product
        FOREIGN KEY (tenant_id, target_product_id)
        REFERENCES core.product (tenant_id, id) NOT VALID,
    ADD CONSTRAINT fk_projc_relationship_link_provenance
        FOREIGN KEY (tenant_id, project_id, target_product_id, product_project_link_id)
        REFERENCES core.product_project_link (tenant_id, project_id, product_id, id) NOT VALID;
ALTER TABLE projc.relationship_revision
    ADD CONSTRAINT fk_projc_rel_revision_link_provenance
        FOREIGN KEY (tenant_id, project_id, relationship_id, target_product_id, product_project_link_id)
        REFERENCES projc.relationship (tenant_id, project_id, id, target_product_id, product_project_link_id) NOT VALID;
```

Semantics: NO ACTION (never cascade — WP-3 §5); MATCH SIMPLE so unrelated relationship types (both anchors NULL) are exempt. `NOT VALID` enforces on new/updated rows without scanning existing rows (grandfathering, consistent with the no-backfill rule WP-3 §12.5). Optional later `VALIDATE CONSTRAINT` passes once legacy rows are dispositioned (§8 D2). The revision FK requires the identity candidate key in §4.5.

### 4.4 CHECK constraints — shape only, `NOT VALID`

On **both** `projc.relationship` and `projc.relationship_revision` (WP-3 §6):

```sql
ALTER TABLE projc.relationship ADD CONSTRAINT ck_projc_rel_anchor_pair NOT VALID CHECK (
    (target_product_id IS NULL) = (product_project_link_id IS NULL));
ALTER TABLE projc.relationship ADD CONSTRAINT ck_projc_rel_implements_shape NOT VALID CHECK (
    relationship_type_key <> 'implements'
    OR ( source_object_id IS NOT NULL AND target_object_id IS NULL
         AND target_ext_domain = 'pc' AND target_ext_type = 'feature_module'
         AND target_ext_id IS NOT NULL AND target_ext_revision_id IS NOT NULL
         AND target_product_id IS NOT NULL AND product_project_link_id IS NOT NULL ));
ALTER TABLE projc.relationship ADD CONSTRAINT ck_projc_rel_non_impl_anchors_empty NOT VALID CHECK (
    relationship_type_key = 'implements'
    OR (target_product_id IS NULL AND product_project_link_id IS NULL));
```

(mirror `ck_projc_rr_*` on `projc.relationship_revision`).

**Known NOT VALID limitation (explicit, not hidden):** a `NOT VALID` CHECK is still re-evaluated on any subsequent `UPDATE` of a legacy row. `projc.relationship` rows are updated by the current lifecycle (current-revision pointer, lifecycle status). After this migration, the next UPDATE of a legacy `implements` row (anchors NULL) would fail `ck_projc_rel_implements_shape`. Mitigations are Owner decision D2 (§8): legacy-row inventory probe + disposition (deprecate/rewrite), or a grandfather-predicate form of the CHECK (e.g., keyed on `created_at < <migration timestamp>` literal), or deferring the implements-shape CHECK to the WP-2-integration migration where the resolver populates anchors for new rows and legacy rows have been dispositioned. The anchor-pair and non-implements-empty CHECKs have no legacy-row interaction (all legacy rows satisfy both).

### 4.5 Identity candidate key and uniqueness split (WP-3 §7)

```sql
ALTER TABLE projc.relationship
    ADD CONSTRAINT uq_projc_relationship_anchors
    UNIQUE (tenant_id, project_id, id, target_product_id, product_project_link_id);
```

Identity-uniqueness replacement — drop `uq_projc_relationship_identity` and create two partial unique indexes with identical endpoint-pin expressions:

```sql
DROP INDEX IF EXISTS projc.uq_projc_relationship_identity;

CREATE UNIQUE INDEX uq_projc_relationship_identity_impl ON projc.relationship
    (tenant_id, project_id, relationship_type_key,
     COALESCE(source_object_id::text, source_ext_domain || ':' || source_ext_type || ':' || source_ext_id),
     COALESCE(target_object_id::text, target_ext_domain || ':' || target_ext_type || ':' || target_ext_id),
     product_project_link_id)
    NULLS NOT DISTINCT
    WHERE lifecycle_status IN ('identity','draft','active') AND relationship_type_key = 'implements';

CREATE UNIQUE INDEX uq_projc_relationship_identity_nonimpl ON projc.relationship
    (tenant_id, project_id, relationship_type_key,
     COALESCE(source_object_id::text, source_ext_domain || ':' || source_ext_type || ':' || source_ext_id),
     COALESCE(target_object_id::text, target_ext_domain || ':' || target_ext_type || ':' || target_ext_id))
    WHERE lifecycle_status IN ('identity','draft','active') AND relationship_type_key <> 'implements';
```

- `NULLS NOT DISTINCT` on the implements index prevents a behavioral relaxation during the window before anchors are populated: legacy-shape implements rows (NULL link ID) remain mutually exclusive exactly as under the current index. (PostgreSQL 15+; verified available on the project's PostgreSQL 16.)
- The non-implements index preserves today's semantics exactly.
- Re-link safety: a recreated link has a new `product_project_link_id`, so a new `implements` identity is permitted while the old assertion stays pinned to the old ID (WP-3 §7).
- Exact index name/predicate of the replaced index verified against migration 0026:247 (per WP-3 §7 requirement).

### 4.6 Immutability protections (WP-3 §9)

```sql
CREATE FUNCTION projc.forbid_relationship_revision_mutation() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'projc.relationship_revision rows are immutable (WP-3 §9.1)';
END; $$;

CREATE TRIGGER trg_projc_rel_revision_immutable
    BEFORE UPDATE OR DELETE ON projc.relationship_revision
    FOR EACH ROW EXECUTE FUNCTION projc.forbid_relationship_revision_mutation();

CREATE FUNCTION projc.forbid_relationship_anchor_change() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.target_product_id IS DISTINCT FROM OLD.target_product_id
       OR NEW.product_project_link_id IS DISTINCT FROM OLD.product_project_link_id THEN
        RAISE EXCEPTION 'projc.relationship provenance anchors are immutable (WP-3 §9.2)';
    END IF;
    IF OLD.relationship_type_key = 'implements'
       AND (NEW.target_ext_domain IS DISTINCT FROM OLD.target_ext_domain
         OR NEW.target_ext_type   IS DISTINCT FROM OLD.target_ext_type
         OR NEW.target_ext_id     IS DISTINCT FROM OLD.target_ext_id
         OR NEW.target_ext_revision_id IS DISTINCT FROM OLD.target_ext_revision_id) THEN
        RAISE EXCEPTION 'implements target endpoint identity is immutable (WP-3 §9.2)';
    END IF;
    RETURN NEW;
END; $$;

CREATE TRIGGER trg_projc_relationship_anchor_immutable
    BEFORE UPDATE ON projc.relationship
    FOR EACH ROW EXECUTE FUNCTION projc.forbid_relationship_anchor_change();
```

Safety verified: no production code path updates or deletes `projc.relationship_revision` rows, and no path mutates the external target identity fields of an existing relationship (code search 2026-12-16). Normal lifecycle/pointer updates remain permitted (trigger scope is anchors only). A privileged maintenance bypass is out of scope for V1 (WP-3 §9.1).

### 4.7 Operational considerations

- `sqlx` migrations run per-file inside a transaction; `CREATE INDEX CONCURRENTLY` is therefore unavailable. Plain index creation takes a SHARE lock (blocks writes) on `projc.relationship` for the build duration — acceptable at the current table scale; if production scale makes this unacceptable, the two identity indexes move to a separately scheduled maintenance window with the application halted (implementation-time operational note, not a design change).
- Migration head moves `0066_fixture_team_lockdown` → `0067…`; all test suites run with `#[sqlx::test(migrations = "../../migrations")]` pick it up automatically.
- Roll-forward only in this repository's workflow; no destructive backfill of any legacy row is included.

## 5. Required source changes (not DDL — separately scoped under implementation authorization)

| # | Change | Contract |
|---|---|---|
| S1 | Typed Product PC resolver replaces the `_ => {}` external-`pc` arm: resolves the exact Product PC object/revision through the WP-2 read port, derives `target_product_id` and the exact active `product_project_link_id` server-side; rejects ambiguous Product context (`invalid_context`) | WP-2 contract; P-3; WP-4 AUTH-06..09 |
| S2 | `create_relationship_draft` persists both anchors on identity + first revision, locks Product row then exact Link row, revalidates the tuple and Link activity before commit | WP-5 §6 |
| S3 | Canonical relationship-revision hash serializer extends its fixed field order with normalized `target_ext_revision_id`, `target_product_id`, `product_project_link_id` (absent triple encoded by the existing empty representation for non-`implements`) | WP-3 §8 |
| S4 | `publish_inner` preflight reads anchors from immutable relationship revisions; Product rows sorted → Link rows sorted → advisory → write-op → proposal → approval; current-eligibility checks (`withdrawn_at IS NULL`, Product `normal`) after the completed-replay short-circuit; final endpoint/hash revalidation | WP-5 §4; DEC-1..3 |
| S5 | `update_proposal_draft` preflights candidate Product/Link IDs and acquires sorted Product→Link locks before proposal `FOR UPDATE`; revalidates the candidate set under the proposal lock; bounded whole-transaction retry on change | WP-5 §8; DEC-2 |
| S6 | Golden hash vectors + serializer versioning | WP-3 §8; WP-6 §7 |

## 6. In-flight compatibility and serializer cut-over (Owner decision D3)

Today the relationship-revision `content_hash` is written once at draft creation and not re-derived by current publication code, so a serializer change alone does not break in-flight publications at the current baseline. Once WP-5 §4.4 publication revalidation lands (S4), every `implements` member's revision hash must match the extended serializer. Therefore the cut-over rule must be fixed before implementation; candidates:

- **C1 (recommended):** extended serializer activates in the same change set as S1/S2 (anchors are only written when the resolver exists); drafts/proposals created before the cut-over complete under the old serializer only if their publication path still skips the extended-anchor revalidation — in practice this requires a data cut-over check: any proposal still `draft`/`submitted`/`approved` at deploy time is explicitly re-proposed (human action), because no hash rewrite/backfill is authorized.
- **C2:** version-tagged canonical strings (e.g., `rr2:` prefix) so both formats are verifiable during a transition window; strictly larger change surface, rejected unless C1's re-propose burden proves unacceptable.

## 7. Rollback limitations

- Pure-DDL rollback (drop triggers/constraints/indexes/columns) is lossless **only before any anchor-bearing row is written**.
- After the resolver writes anchors: dropping the columns discards persisted provenance (relationships themselves remain; re-derivation is impossible for rows whose link was withdrawn in the interim). Rollback after cut-over additionally leaves new-format revision hashes that the reverted serializer does not produce.
- The `core.product_project_link` candidate key and the identity-index split can be rolled back independently and losslessly.
- These limitations are recorded per the WP-8 dispatch requirement ("rollback limitations").

## 8. Decisions requested from the Owner

| ID | Decision |
|---|---|
| D1 | Implementation shape: (i) full chain — authorize WP-1 (`pcprod.*`) and WP-2 (typed resolver) implementation first, then WP-3 anchors with full enforcement; or (ii) scaffolding-only subset — migrate §4.1/§4.2/§4.5/§4.6 (candidate key, nullable columns, identity split, immutability) without §4.4 implements-shape enforcement, accepting that anchors stay unpopulated until WP-1/WP-2 land. Option (ii) alone does **not** make any of the five gated WP-6 tests pass. |
| D2 | Legacy `implements` relationship/revision rows: run a read-only inventory probe first (no rows can exist in fresh environments; production inventory unknown from the repository); then either grandfather-predicate CHECKs, disposition (deprecate/rewrite) of legacy rows, or deferral of the implements-shape CHECK to the WP-2-integration migration. No backfill is authorized (WP-3 §12.5). |
| D3 | Serializer cut-over rule (§6 C1 recommended). |
| D4 | Confirm `NULLS NOT DISTINCT` on the implements identity index (recommended; prevents a transient uniqueness relaxation). |
| D5 | Confirm `NOT VALID` FK/CHECK strategy with optional post-disposition `VALIDATE` (recommended). |

## 9. Test requirements upon implementation

1. WP-6 §6 DB-01…DB-17 (CHECK/FK/immutability negative and positive probes) on real PostgreSQL 16 with migrations applied.
2. WP-6 §7 golden hash vectors (eight cases; digests generated and independently verified during implementation).
3. WP-3 §9.3 negative probes (revision UPDATE/DELETE rejection, anchor change rejection, implements target identity change rejection, normal lifecycle updates still possible).
4. WP-5 §10 / WP-6 §10 full race suite re-run (CON-01…CON-15 both lock-winner orders), turning the five WP-3-gated WP-6 cases PASS without weakening them.
5. Migration probes: legacy-row grandfathering behavior under `NOT VALID`; identity-index split equivalence for existing data; rollback rehearsal in a disposable environment.

## 10. Impact inventory

- **Writers of `projc.relationship*`:** draft creation (S2), publication lifecycle updates (unaffected), future WP-4 routes.
- **Readers:** AI context, retrieval, indexing, visualization consume relationship text endpoints; new columns are additive and NULL for non-`implements` — no consumer breakage expected; the WP-6 consumer-impact inventory discipline applies at implementation time.
- **`core.product_project_link`:** one additional candidate key; no behavioral change to link creation/withdrawal.
- **CI/runtime:** migration head advances to 0067; all suites re-run against it.
- **Out of scope here:** Product PC store (WP-1), typed resolver behavior (WP-2), REST routes (WP-4), publication lock phases (WP-5), coverage read model.

## 11. Boundary

This proposal is a planning artifact produced by the WP-8 dependency gate. It authorizes nothing: no DDL execution, no Rust changes, no test changes, no database operations. WP-7 implementation readiness remains **BLOCKED**. Approval of any §8 decision is a separate, explicit Owner act.
