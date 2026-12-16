# WP-8 — ProjC `implements` Production Correction — Implementation Report

- Date: 2026-12-16
- Governing repository: `Idevance/dev-ai-om`
- Implementation repository: `Idevance/ai-pm`
- Authorization: Owner WP-8 dispatch 2026-12-16 (production correction within the WP-5 contract; Draft PR; no merge/deploy)
- Source baseline: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42` (fetched and re-verified at WP-8 start; no intervening commits)
- Implementation branch: `wp8-production-correction-2026-12-16` — head `743364d9`
- Draft PR: [Idevance/ai-pm#63](https://github.com/Idevance/ai-pm/pull/63) — **Draft, not merged** (base `master`)
- WP-6 test branch / PR #62: **unchanged** (`5fc029a3`, OPEN/Draft); its three test commits (`c6c37c74`, `575ec7a5`, `5fc029a3`) are included byte-identical so the original acceptance suite runs in CI
- Environment (local evidence): PostgreSQL 16.16 (`postgres:16`, docker `wp6-pg16`, extensions `plpgsql` only), migration head `0066_fixture_team_lockdown`, Rust 1.100.0, `cargo nextest`, `--test-threads 2`

## 1. Outcome summary

| WP-8 item | Result |
|---|---|
| WP-8.0 baseline & dependency audit | Complete; baseline unchanged; PR #62 intact; full lock-path inventory recorded ([WP8-LOCK-PATH-INVENTORY.md](WP8-LOCK-PATH-INVENTORY.md)) |
| Critical dependency gate | **Triggered.** 5 of 6 failing tests require WP-3 physical artifacts that do not exist at this baseline; stopped per dispatch; migration proposal produced ([PROJC-IMPLEMENTS-WP3-PHYSICAL-MIGRATION-PROPOSAL-V1-PROPOSED-2026-12-16](../../docs/designs/PROJC-IMPLEMENTS-WP3-PHYSICAL-MIGRATION-PROPOSAL-V1-PROPOSED-2026-12-16.md)) |
| WP-8.1 publication correction | **Partial:** PUB-12 (WP-5 §4.5 `confirmed_at` post-lock `clock_timestamp()`) implemented and verified; §4.1–§4.4 association barrier/eligibility blocked by the gate |
| WP-8.2 proposal member-edit correction | **Blocked by the gate** (preflight requires persisted anchors); no workaround implemented |
| WP-8.3 acceptance tests | WP-6 suite re-run unweakened: 13 run, **8 passed / 5 failed**; `pub12…` **PASS**; the 5 failures are exactly the gate-blocked set. Regression 28/28 + 15/15. CI tier-2 run [49723945012](https://github.com/Idevance/ai-pm/actions/runs/49723945012) completed `failure` exactly by design: 2,109 run, 2,104 passed, 5 failed — only the gate-blocked five; `pub12…` PASS in CI (shard 2) |
| WP-8.4 defect & evidence accounting | §4 below (two views) |
| WP-8.5 deliverables | Branch + Draft PR + this report + lock-path inventory + migration proposal; WP-7 remains **BLOCKED** |

## 2. Critical dependency gate — evidence and disposition

Verified at the pinned baseline (exact sources in the migration proposal §1–§2):

1. `target_product_id` / `product_project_link_id` do not exist anywhere (migrations 0026–0066; all of `crates/`); no `pcprod.*` schema.
2. The draft resolver persists `implements` targets as free-text external `pc` quadruples with channel validation only (`relationship.rs:186-189`) — no Product/Link resolution, no existence probe.
3. Therefore the publication/edit paths cannot know **which** Product owner rows and Link rows an `implements` member pins. The exact WP-5 §4.1–§4.4/§6/§8 implementation requires the WP-3 columns.

Per the dispatch: no migration implemented, no pair-lookup/Project-wide-link substitute introduced, no historical provenance inferred; a separate migration proposal was produced and the blocked implementation path was stopped. PUB-12 was the one correction exactly implementable without bypassing the gate (its capture point composes with the future barrier, which will precede the advisory lock).

## 3. PUB-12 correction (implemented)

- File: `crates/pm-application/src/projc/publish.rs` (single file; +18/−7; commit `743364d9`).
- Removed the pre-authorization/pre-transaction/pre-lock `SELECT now()` capture (was lines 105-110; WP-7 §9 statically confirmed, WP-6 dynamically confirmed).
- `confirmed_at` is now captured **inside** the transaction, after all currently required locks (advisory(project) → write_operation → proposal `FOR UPDATE` → approval `FOR UPDATE`) and after the proposal-hash/approval-anchor/CAS-baseline/L3-freeze checks pass, immediately before the publication writes (version + member INSERTs), using PostgreSQL `clock_timestamp()`.
- `created_at` keeps its insertion default (transaction-start `now()`) as the publication-effective carrier; the two semantics remain separated.
- No behavior change for non-`implements` publications beyond the capture point itself; no additional locks introduced.
- Composition: when the WP-3-gated Product/Link barrier is implemented, it slots **before** the advisory lock (WP-5 §3), strictly widening the wait window covered by the timestamp — no rework of this change is required.

## 4. Defect and evidence accounting (WP-8.4)

### View A — per failing WP-6 test function

| # | Test function (WP-6 ID) | Defect mechanism | Exact source location (baseline) | Fix commit | Local PostgreSQL evidence | CI evidence |
|---|---|---|---|---|---|---|
| 1 | `pub12_confirmed_at_reflects_post_lock_wait_clock_timestamp` (PUB-12) | `confirmed_at` read via `SELECT now()` before authorization/transaction/locks (transaction-start semantics) | `crates/pm-application/src/projc/publish.rs:105-110` | **`743364d9`** — capture moved post-lock/post-revalidation, `clock_timestamp()` | **PASS** after fix: `confirmed_at=05:02:55.006332Z` > `t_release=05:02:54.994612Z` (waiter barrier-confirmed at `wait_event='advisory'`) | **PASS** — run 49723945012, shard 2/4 |
| 2 | `pub13_new_operation_against_withdrawn_link_is_rejected` (PUB-13 new-op) | no Product/Link access, no `withdrawn_at IS NULL` / Product-`normal` eligibility for new/non-completed operations | `publish.rs` whole `publish_inner` (WP-5 §4.2/§4.3 steps 2–4 absent) | **gated** (WP-3 anchors required) | FAIL reproduced (versions 1→2) — preserved unweakened | **FAIL** — run 49723945012, shard 1/4 (`pub13c` diagnostic retained) |
| 3 | `con14_publication_must_serialize_behind_product_row_lock` (CON-14 outcome 1) | publication acquires no `core.product` row lock | `publish.rs` (WP-5 §4.2 step 2 absent) | **gated** | FAIL reproduced (publish completed while lock held) — preserved | **FAIL** — run 49723945012, shard 1/4 |
| 4 | `con14_publication_rejects_new_assertion_when_product_not_normal` (CON-14 outcome 2) | no lifecycle eligibility check (DEC-1 unimplemented) | `publish.rs` (WP-5 §4.3 step 4 absent) | **gated** | FAIL reproduced (publish on `suspended`) — preserved | **FAIL** — run 49723945012, shard 4/4 |
| 5 | `con15_draft_edit_must_preflight_product_link_locks_before_proposal_lock` (CON-15) | `update_proposal_draft` takes proposal `FOR UPDATE` first; no Product/Link preflight (DEC-2 unimplemented) | `crates/pm-application/src/projc/proposal.rs:1347-1357` | **gated** | FAIL reproduced (NOWAIT probes succeeded while editor blocked) — preserved | **FAIL** — run 49723945012, shard 4/4 |
| 6 | `con13d_publication_must_serialize_behind_link_creation_transaction` (CON-13) | publication takes no Product/Link lock → no serialization vs link-creation transaction | `publish.rs` vs `product.rs:995-1085` | **gated** | FAIL reproduced (publish completed while T1 held Product lock + uncommitted link) — preserved | **FAIL** — run 49723945012, shard 4/4 |

### View B — root-cause groups

| Root cause | Manifestations | Disposition |
|---|---|---|
| **RC-1** — publication lacks the association barrier + eligibility phase (WP-5 §4.2/§4.3); requires WP-3 persisted anchors | PUB-13c, CON-14a, CON-14b, CON-13d (four test functions; one missing transaction-contract implementation) | Blocked at gate; WP-3 migration proposal awaiting Owner decisions D1–D5 |
| **RC-2** — `confirmed_at` captured pre-lock with transaction-start semantics (WP-5 §4.5) | PUB-12 | **Fixed** and verified PASS |
| **RC-3** — proposal draft edit lacks Product/Link preflight (WP-5 §8); requires WP-3 persisted anchors | CON-15a | Blocked at gate (same migration proposal) |
| **RC-4** — draft resolver lacks typed Product PC resolution + provenance persistence (WP-2/WP-3) | upstream of RC-1/RC-3 | Design-only; outside WP-8 scope |

RC-1 and RC-3 are manifestations of the same underlying dependency (no persisted association provenance), not four/seven independent defects. No test is reported PASS except against the corrected production implementation (only `pub12…` changed disposition, on real PostgreSQL evidence).

## 5. Test evidence

### 5.1 Local (PostgreSQL 16.16, `wp6-pg16`, migration head 0066, `--test-threads 2`)

- WP-6 suite (`wp6_pub12_pub13`, `wp6_con14_con15`, `wp6_con13`): **13 run, 8 passed, 5 failed**.
  - PASS: `pub12…` (the fix), `pub13a`, `pub13b`, `con13a`, `con13b`, `con13c`, `con14c`, `con15b`.
  - FAIL (gate-blocked set, unchanged mechanisms): `pub13c`, `con14a`, `con14b`, `con13d`, `con15a`.
  - PUB-12 evidence lines: `t_release=05:02:54.994612Z`; `confirmed_at=05:02:55.006332Z`; waiter barrier `wait_event_type=Lock, wait_event=advisory`.
- Regression (dispatch-named suites): `projc_formal_chain task_traceability q10_race_closure projc_model projc_mirror_guards run_start_gates task_product_acceptance` → **28/28 PASS**.
- Additional ProjC-adjacent: `analysis_ledger_idempotency` + `pc_proposal` → **15/15 PASS**.
- `cargo check`/`clippy -p pm-application`: clean; warning count unchanged vs baseline (36 = 36). `cargo fmt -p pm-application` clean.

### 5.2 CI

- Tier-2 full gate: [run 49723945012](https://github.com/Idevance/ai-pm/actions/runs/49723945012) on PR #63 (`ci.yml` "CI Tiered"; change-impact triage escalated to tier 2 because `src/` changed). Overall conclusion `failure` **exactly by design**: the five preserved gate-blocked acceptance tests fail the gate; zero unexpected failures.
- Shard tally: shard 1/4 — 552 run, 550 passed, 2 failed; shard 2/4 — 536 run, 536 passed; shard 3/4 — 503 run, 503 passed; shard 4/4 — 518 run, 515 passed, 3 failed. **Total: 2,109 run, 2,104 passed, 5 failed.**
- The 5 CI failures are exactly the gate-blocked set: shard 1 (`con14_publication_must_serialize_behind_product_row_lock`, `pub13_new_operation_against_withdrawn_link_is_rejected`), shard 4 (`con13d_publication_must_serialize_behind_link_creation_transaction`, `con14_publication_rejects_new_assertion_when_product_not_normal`, `con15_draft_edit_must_preflight_product_link_locks_before_proposal_lock`) — same disposition class as PR #62's run 49716344040.
- `pub12_confirmed_at_reflects_post_lock_wait_clock_timestamp` **PASSED in CI** (shard 2/4, 0.885s) — CI confirms the PUB-12 correction. All seven previously passing WP-6 cases also passed in CI (`con13a/b/c`, `con13d` excepted as gated, `con14c`, `con15b`, `pub13a/b`).
- Infrastructure jobs (public-registry-build, Linux workspace doctests, windows-mirror-lock, linux-test-archive) all succeeded.

## 6. Remaining dependencies (WP-8.5)

1. **WP-3 physical implementation approval** — decisions D1–D5 in [WP-3 Physical Migration Proposal V1 (PROPOSED)](../../docs/designs/PROJC-IMPLEMENTS-WP3-PHYSICAL-MIGRATION-PROPOSAL-V1-PROPOSED-2026-12-16.md), including the WP-1 (`pcprod.*`) and WP-2 (typed resolver) prerequisite implementations.
2. After WP-3: implement WP-5 §4.1–§4.4/§6/§8 (RC-1/RC-3), then re-run the full WP-6 suite to PASS all six, then reconfirm the mixed-transaction lock graph (the inventory §3 states the post-fix cycle-risk profile).
3. **WP-7 readiness remains BLOCKED** — no readiness claim is made by this report; readiness requires all WP-6 tests passing, the complete lock-path inventory reconfirmed against the corrected baseline, and all release gates.

## 7. Boundary compliance

- No PR merged (PR #62 and PR #63 both remain Draft/open). No deploy. No production data touched. No API/business semantics changed outside WP-5 §4.5. No DDL/migrations executed or committed. No schema change of any kind. WP-6 tests preserved byte-identical (no weakening, deletion, skip or rewrite). No Project-wide-link/pair-lookup substitute introduced. All claims above are tied to retained evidence (local run logs, CI run 49723945012, exact commits).
