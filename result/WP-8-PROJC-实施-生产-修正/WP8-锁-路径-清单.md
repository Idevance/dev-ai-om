# WP-8 — Mixed-Transaction Lock-Path Inventory (WP-8.0)

- Date: 2026-12-16
- Source baseline: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42` (re-fetched 2026-12-16; unchanged)
- Scope: every production transaction path that touches Product lifecycle state, `core.product_project_link`, or ProjC aggregate locks; call graph, transaction boundaries, current vs required lock order, test coverage.
- Verification: direct source inspection of the working tree at the pinned SHA; blob SHAs recorded per file.

## 1. Target global lock order (WP-5 §3, DEC-2 approved)

```text
1. Product owner rows (distinct Product UUIDs, ascending UUID order) FOR UPDATE
2. Product–Project Link rows (distinct Link UUIDs, ascending UUID order) FOR UPDATE
3. Project advisory lock  pg_advisory_xact_lock(hashtext('projc_publish:' || project_id))
4. Write-operation / idempotency row (projc.write_operation, ON CONFLICT + select)
5. ProjC proposal row FOR UPDATE
6. ProjC approval row FOR UPDATE
7. Remaining ProjC aggregates, audit and outbox writes
```

Link withdrawal remains Link-only (first lock = exact Link row; never adds Product after it).

## 2. Path matrix

| # | Path (file:lines at baseline) | Transaction boundary | Current lock order | Required order (WP-5) | Gap | Test coverage |
|---|---|---|---|---|---|---|
| 1 | `projc::publish_inner` — `crates/pm-application/src/projc/publish.rs:89-729` (blob `346a2a1c…`) | single pool transaction (`tx`), commit at :721 | advisory(project) :118 → write_operation :124-208 → proposal FOR UPDATE :214-224 → approval FOR UPDATE :232-242 → members/hash/CAS/L3 → version/members :485-532 → closure assertion → audit :570 → outbox :609 → proposal applied :629 → ledger completed :643 | For `implements` members: preflight (read-only, no locks) → Product rows sorted → Link rows sorted → then existing sequence; eligibility (`withdrawn_at IS NULL`, Product `normal`) after completed-replay short-circuit; `confirmed_at` via `clock_timestamp()` after all locks + final revalidation, immediately before publication writes | **GAP-A** (no Product/Link phase; requires WP-3 anchors — gated); **GAP-B** (no eligibility checks; gated); PUB-12 capture point **FIXED** in WP-8 commit `743364d9` | PUB-12 **PASS** (fixed); PUB-13c/CON-13d/CON-14a/CON-14b FAIL (gated) |
| 2 | `product::end_product_link` — `product.rs:1088-1151` | single tx :1095 | Link row `FOR UPDATE` :1096-1103 → validation → `withdrawn_at` update :1128 → audit → commit | Link-only: keep exact Link row as first lock; never add Product/Project/ProjC locks after | **none** (conformant) | PUB-13a/13b fixtures; `task_traceability::product_link_withdraw_is_soft_and_relinkable` PASS |
| 3 | `product::create_product_link` — `product.rs:995-1085` | single tx :1003 | Product row `FOR UPDATE` :1005-1009 → checks → active-link insert under partial unique index `ON CONFLICT DO NOTHING` :1058-1061 → audit | Product→Link (source-aligned; conformant). Unique-index wait semantics proven by WP-6: blocks on uncommitted entry; commit → skip, abort → insert; duplicate creation serializes on the Product row — no reverse wait cycle reachable on the target order | **none** (conformant) | CON-13a/b **PASS**, CON-13c **PASS**; CON-13d (publication side) FAIL — gated (GAP-A) |
| 4 | `product::set_product_lifecycle` — `product.rs:850-955` | single tx :872 | Product row `FOR UPDATE` :882-888 → owner check → status transition :927 → audit | Product-only, Product-first (conformant; publication must serialize behind this row — gated GAP-A) | **none** on this path | CON-14c **PASS** (history immutable); CON-14a/b (publication side) FAIL — gated |
| 5 | `product::apply_member_change` — `product.rs:506-…` | single tx :506 | Product row `FOR UPDATE` :510 → member rows `FOR UPDATE` :527/:535 | Product-first (conformant) | **none** | `team_authority_scope.rs` regression PASS |
| 6 | `product::assert_product_active` — `product.rs:964-979` | runs inside caller tx | Product row `FOR UPDATE` :968-969 | Product-first (conformant) | **none** | `run_start_gates`, `task_product_acceptance` PASS |
| 7 | `task_products::add_task_product` — `task_products.rs:127-…` | single tx :127 | Product row FOR UPDATE (via gate) :136 → insert → audit; Run claim order Project → Run → Task → Product (task_products.rs:249-268, `FOR UPDATE OF p`) | Product-first; ProjC publication takes no Run/Task row locks → no cycle | **none** | `run_start_gates` / `task_product_acceptance` PASS |
| 8 | `projc::update_proposal_draft` — `proposal.rs:1325-1458` | single tx :1338 | proposal `FOR UPDATE` :1347-1357 → normalize members → delete/reinsert `proposal_member` :1411-1432 | For `implements` members: preflight candidate Product/Link IDs (read-only) → sorted Product→Link locks → proposal `FOR UPDATE` → revalidate candidate set; changed set → rollback + bounded retry | **GAP-C** (no preflight; requires WP-3 anchors — gated) | CON-15a FAIL (gated); CON-15b **PASS** (approved-proposal members DB-anchored by `trg_projc_proposal_member_anchored`) |
| 9 | `projc::submit_proposal` — `proposal.rs:738-…` (:771 FOR UPDATE) | single tx | proposal row FOR UPDATE only | preserve (no Product/Link rows touched) | **none** | `projc_formal_chain` PASS |
| 10 | `projc::approve/reject/decide/withdraw/expire` — `proposal.rs:891-1323` | single tx each | proposal/approval FOR UPDATE (:969, :1020, :1178, :1263) | preserve | **none** | `projc_formal_chain` PASS |
| 11 | `analysis_report::close_report` — `analysis_report.rs:804-…` | **outer tx** holds report row `FOR UPDATE` :825; calls `crate::projc::publish_version(pool, …)` :955 — **separate pool transaction**; later pending-proposal `FOR UPDATE` :1004 in the outer tx | outer: report row → (inner publish tx: advisory → write-op → proposal → approval) → outer: pending proposal FOR UPDATE | Preserve the cross-transaction boundary in deadlock review; no reverse Product/Link acquisition found in the inspected path; publication side gains Product/Link phase only via GAP-A | **none on this path** (publish-side gaps tracked as GAP-A) | `analysis_ledger_idempotency` 15-test file PASS; `q10_race_closure` PASS |
| 12 | `classify_projc_after_publish_err` — `analysis_report.rs:671-704` | short read-only tx | ProjC publish advisory lock only | preserve advisory identity if publish path changes | **none** | `analysis_ledger_idempotency` PASS |
| 13 | `projc::create_relationship_draft` — `relationship.rs:214-405` | single tx :227 | dup-check SELECT (no FOR UPDATE) → inserts; **no Product/Link locks** | Target contract: typed resolver (WP-2) → lock Product row → lock exact active Link row → revalidate tuple + Link activity → insert identity/revision with anchors | **GAP-D** (requires WP-1/WP-2/WP-3 — outside WP-8 scope, design-only) | WP-6 fixture-level exercise only |
| 14 | `product::create_product` — `product.rs:211-…` | single tx :224 | team row FOR UPDATE :228 | Product-independent creation path | **none** | regression PASS |

## 3. Reverse-order analysis (WP-8.0 step 6)

- No production path acquires a ProjC aggregate lock and **then** a Product or Link row: `publish_inner` (path 1) touches no Product/Link rows at all; `close_report`'s inner publish call is the same path 1; paths 2–7 never touch ProjC aggregates. Therefore **no existing reverse-order cycle exists today** — the defect class at this baseline is *absence* of the barrier (paths cannot participate in serialization), not lock inversion.
- Once GAP-A is implemented (post-WP-3), the cycle risk shifts to the WP-5 §7 matrix rows; the WP-6 race suite (both lock-winner orders) is the acceptance evidence for that future state.

## 4. Root-cause grouping (WP-8.4 view B)

| Root cause | Manifestations | Status |
|---|---|---|
| RC-1: publication lacks the association barrier + eligibility phase (WP-5 §4.2/§4.3) — requires WP-3 anchors | PUB-13c, CON-14a, CON-14b, CON-13d | **Blocked at WP-8 dependency gate**; migration proposal recorded |
| RC-2: `confirmed_at` captured pre-lock with transaction-start semantics (WP-5 §4.5) | PUB-12 | **Fixed** (`743364d9`); test PASS |
| RC-3: proposal draft edit lacks Product/Link preflight (WP-5 §8) — requires WP-3 anchors | CON-15a | **Blocked at WP-8 dependency gate** |
| RC-4: draft resolver lacks typed Product PC resolution + provenance persistence (WP-2/WP-3) | WP-8.0 finding; upstream of RC-1/RC-3 | Design-only (WP-1/WP-2/WP-3); not an WP-8 item |
