# ProjC `implements` — WP-6 Dynamic PostgreSQL Verification Result

- Date: 2026-12-16
- Governing repository: `Idevance/dev-ai-om`
- Source repository: `Idevance/ai-pm`
- Evidence type: dynamic test execution (L2/L4 per WP-6 §2) — real PostgreSQL, multi-connection, explicit barriers
- Status: **EXECUTED — OVERALL DISPOSITION: FAIL (implementation defects demonstrated); implementation readiness remains BLOCKED**
- Test implementation authorization: Owner dispatch 2026-12-16 (WP-6 acceptance verification; test-only scope)
- Authoritative baseline: WP-6 acceptance test design V1; WP-5 transaction contract V1 (both Owner-approved 2026-12-16)

## 1. Environment

| Item | Value |
|---|---|
| Source SHA (expected baseline) | `f040e94126f29132b48e8d1fde293a328c12ec42` |
| Source SHA verification | `ai-pm` `master` HEAD equaled the expected baseline exactly at branch time (no intervening commits; no newer work overwritten) |
| Branch | `wp6-dynamic-pg-verification-2026-12-16` — commits `c6c37c74` (Batch A), `575ec7a5` (Batch B), `5fc029a3` (Batch C) |
| Draft PR | [Idevance/ai-pm#62](https://github.com/Idevance/ai-pm/pull/62) — **Draft, not merged**; test-only diff (no `src/`, no `migrations/`, no CI-workflow changes) |
| PostgreSQL | 16.16 (Debian 16.16-1.pgdg13+1) — local docker `postgres:16` and CI service container `postgres:16` (same major image as CI) |
| Extension inventory | `plpgsql` only (both environments) |
| Migration head | `0066_fixture_team_lockdown` (all 66 migrations applied per test via `#[sqlx::test(migrations = "../../migrations")]`) |
| Rust | `rustc 1.100.0 (0ef1bc386 2026-11-09)`; `cargo 1.100.0 (3acc79c0 2026-11-05)`; cargo-nextest |
| Test command (WP-6 suite) | `cargo nextest run -p pm-application --locked --no-fail-fast --test-threads 2 --no-capture --test wp6_pub12_pub13 --test wp6_con14_con15 --test wp6_con13` |
| Test command (regression) | same invocation over `projc_formal_chain task_traceability q10_race_closure projc_model projc_mirror_guards run_start_gates task_product_acceptance` → **28/28 PASS** |
| CI workflow | `.github/workflows/ci.yml` (workflow display name **"CI Tiered"**). Divergence note: the dispatch referenced `ci-tiered.yml`; the actual workflow file at the verified baseline is `ci.yml` carrying the tiered model described by the dispatch. PostgreSQL 16 service container, `DATABASE_URL=postgres://postgres:postgres@127.0.0.1:5432/postgres`, `--test-threads 2`, `--no-fail-fast` reused unchanged. |
| CI run (PR) | [run 49716344040](https://github.com/Idevance/ai-pm/actions/runs/49716344040) — change-impact triage escalated to **tier 2** (full workspace gate). **Completed `failure` exactly as designed**: 2,106 tests run, 2,100 passed, 6 failed across four shards (shard 1: 550/2, shard 2: 535/1, shard 3: 503/0, shard 4: 515/3). The 6 failures are **exactly** the six contract-target WP-6 cases in §2 — zero unexpected failures anywhere in the workspace suite; all 7 passing WP-6 cases passed in CI too. `WP6-EVIDENCE` diagnostics for every FAIL are retained in the shard logs (pub12 in shard 2, con14a in shard 1, con13d/con14b/con15a in shard 4, pub13c in shard 1). All other tier-2 jobs (public-registry-build, windows-mirror-lock, workspace doctests, test-archive) succeeded. |
| Local evidence log | 38 `WP6-EVIDENCE` diagnostic lines (timestamps, `pg_stat_activity`/`pg_locks` snapshots, receipts); identical output class retained in the CI run log |

## 2. Test result matrix

Thirteen test functions cover the five required WP-6 IDs; per-ID result:

| WP-6 ID | Test functions | Result | Evidence |
|---|---|---|---|
| PUB-12 | `pub12_confirmed_at_reflects_post_lock_wait_clock_timestamp` | **FAIL** — production defect | CI run 49716344040 log + local log; timestamp values in §3.1 |
| PUB-13 | `pub13_completed_replay_after_link_withdrawal_returns_original_receipt` | **PASS** | replayed receipt, versions/audits/outbox unchanged (1/1/1) |
| PUB-13 | `pub13_completed_replay_after_product_lifecycle_change_returns_original_receipt` | **PASS** | same receipt after `suspended`; history readable |
| PUB-13 | `pub13_new_operation_against_withdrawn_link_is_rejected` | **FAIL** — production defect | new publication succeeded (versions 1→2) |
| CON-14 | `con14_publication_must_serialize_behind_product_row_lock` | **FAIL** — production defect | publish completed while Product lock held (timestamps in §3.3) |
| CON-14 | `con14_publication_rejects_new_assertion_when_product_not_normal` | **FAIL** — production defect | new assertion published on `suspended` Product |
| CON-14 | `con14_historical_assertion_immutable_and_readable_after_lifecycle_change` | **PASS** | history readable; `version_member` UPDATE/DELETE and `cognition_version` anchor mutation rejected by DB guards |
| CON-15 | `con15_draft_edit_must_preflight_product_link_locks_before_proposal_lock` | **FAIL** — production defect | `FOR UPDATE NOWAIT` probes on Product and Link rows succeeded while the edit was blocked on the proposal lock (§3.5) |
| CON-15 | `con15_member_set_after_approval_is_anchored_at_db_level` | **PASS** | approved-proposal member INSERT/UPDATE/DELETE all rejected: "members are anchored by proposal_content_hash" |
| CON-13 | `con13a_uncommitted_unique_entry_blocks_second_insert_until_commit` | **PASS** | unique-index wait proven; commit → `DO NOTHING` skip; uniqueness holds |
| CON-13 | `con13b_uncommitted_unique_entry_blocks_second_insert_until_abort` | **PASS** | abort → second insert proceeds; uniqueness holds |
| CON-13 | `con13c_duplicate_link_creation_serializes_on_product_row_lock` | **PASS** | one winner + stable `link_already_exists`; no deadlock |
| CON-13 | `con13d_publication_must_serialize_behind_link_creation_transaction` | **FAIL** — production defect | publication completed while the link-creation transaction held the Product lock and an uncommitted active-link entry (§3.6) |

Per-ID disposition (worst-case over the ID's cases):

| Test | Result |
|---|---|
| PUB-12 | **FAIL** |
| PUB-13 | **FAIL** (replay semantics PASS; new-operation eligibility FAIL) |
| CON-14 | **FAIL** (historical face PASS; both serialization outcomes FAIL) |
| CON-15 | **FAIL** (member anchoring PASS; preflight ordering FAIL) |
| CON-13 | **FAIL** (unique-index primitives and creation-race PASS; publication serialization FAIL) |

**CI confirmation (run 49716344040):** the full tier-2 workspace gate produced the identical failure set — only the six contract-target cases above failed; the seven PASS cases and every other workspace test passed (2,100/2,106). Local and CI results agree test-for-test.

No result is reported as PASS without retained evidence; the 6 FAILs are preserved failing tests in Draft PR #62 (per WP-6 §4 defect-handling path).

## 3. Failure analysis (each FAIL)

### 3.1 PUB-12 — `confirmed_at` captured before locks with `now()`

- **Source**: `crates/pm-application/src/projc/publish.rs:105-110` — `SELECT now()` executes before `ensure_formal_authorized` (`:113`), before the transaction (`:115`), and before the Project advisory lock (`:118-121`). Confirms the WP-7 §9 static divergence dynamically.
- **Reproduction**: hold `pg_advisory_xact_lock(hashtext('projc_publish:' || project_id))` on an independent connection; start publication; barrier-confirms the publisher in `pg_stat_activity` `wait_event_type='Lock', wait_event='advisory'`; read `clock_timestamp()`; release; compare `projc.cognition_version.confirmed_at`.
- **Lock evidence**: waiter pid observed in advisory lock wait; `confirmed_at = 2026-12-16T03:52:23.679035Z` **<** `t_release = 2026-12-16T03:52:23.718931Z` (≈40 ms pre-release — the timestamp was fixed at transaction-start semantics before the wait, not captured after locks).
- **Classification**: production defect (approved-contract divergence; WP-5 §4.5 not implemented).
- **Next action**: implement WP-5 §4.5 — capture `confirmed_at` via PostgreSQL `clock_timestamp()` after all Product/Link/aggregate locks and final endpoint/hash revalidation, immediately before the publication writes. The preserved test is the acceptance test for that correction.

### 3.2 PUB-13 — new/non-completed operation against withdrawn Link publishes

- **Source**: `crates/pm-application/src/projc/publish.rs` (whole `publish_inner`) — no Product/Link row access and no `withdrawn_at` / lifecycle eligibility step exists anywhere in the publication path (WP-5 §4.2/§4.3 steps 2–4 absent).
- **Reproduction**: publish implements assertion; withdraw the exact Product–Project Link (`product::end_product_link`); submit+approve a second, different-fingerprint implements proposal; publish → **succeeds**, creating a second version.
- **Lock evidence**: not lock-related — absence of eligibility step; versions count 1→2, different `version_id` from the original receipt (original receipt not incorrectly reused).
- **Classification**: production defect (DEC-3 second clause / WP-5 §4.3 step 4 unimplemented). The replay half (DEC-3 first clause) **passes**: completed same-fingerprint replay returns the original receipt after both Link withdrawal and Product `suspend`, with no new version/audit/outbox.
- **Next action**: implement WP-5 §4.2 Product/Link barrier + §4.3 step 4 current-eligibility checks (`withdrawn_at IS NULL`, Product `normal`) for new/non-completed operations; keep the completed-replay short-circuit ahead of those checks.

### 3.3 CON-14 outcome 1 — publication does not serialize behind the Product row lock

- **Source**: `crates/pm-application/src/projc/publish.rs` — publication acquires no `core.product` row lock (WP-5 §4.2 step 2 absent).
- **Reproduction**: independent transaction holds `SELECT … FOR UPDATE` on `core.product`; race publication against it with a completion/waiter `select!` barrier.
- **Lock evidence**: publication completed while the lock was still held: `t_publish_done = 03:55:47.240820Z` < `t_lock_release = 03:55:47.241982Z`.
- **Classification**: production defect (WP-5 §4.2 unimplemented).
- **Next action**: implement the sorted-Product lock phase; the preserved test passes once publication waits and then commits after lock release.

### 3.4 CON-14 outcome 2 — new assertion publishes on non-`normal` Product (DEC-1 unimplemented)

- **Source**: same as 3.3 — no lifecycle eligibility check.
- **Reproduction**: `product::set_product_lifecycle` suspend (committed) → publish a new implements proposal → succeeds.
- **Lock evidence**: `core.product.status = 'suspended'` verified immediately before the publication call; publication returned `Ok`.
- **Classification**: production defect (DEC-1 / WP-5 §4.3 step 4 unimplemented).
- **Next action**: same implementation step as 3.2.

### 3.5 CON-15 — draft edit performs no Product/Link preflight before proposal lock (DEC-2 unimplemented)

- **Source**: `crates/pm-application/src/projc/proposal.rs:1325-1357` — `update_proposal_draft` takes the proposal row `FOR UPDATE` first; no Product/Link lock exists on the path.
- **Reproduction**: hold the proposal row lock on an independent connection; start a legal draft edit; barrier-confirms the editor blocked on the proposal lock (`pg_locks`: `transactionid granted=false`); probe Product and Link rows with `FOR UPDATE NOWAIT` while the editor is still blocked.
- **Lock evidence**: both NOWAIT probes **succeeded** → the blocked editor holds no Product/Link row locks; `pg_stat_activity`/`pg_locks` snapshot retained (relation/virtualxid/transactionid/tuple rows, `transactionid granted=false`).
- **Classification**: production defect (DEC-2 proposal-edit ordering unimplemented).
- **Next action**: preflight candidate Product/Link IDs and acquire sorted Product→Link locks before the proposal `FOR UPDATE`; revalidate the candidate set under the proposal lock. The full "changed set → bounded retry" semantics additionally requires WP-3 provenance anchors (design-only at this baseline) — recorded as a remaining dynamic-evidence dependency, not silently weakened.
- **Positive dynamic finding**: the approved-proposal member set is already **DB-anchored** — `trg_projc_proposal_member_anchored` rejects member INSERT/UPDATE/DELETE with "proposal … is approved; members are anchored by proposal_content_hash". The approval→publication member-set race is structurally prevented at the database layer at this baseline; the publish-time hash recompute remains as defense-in-depth.

### 3.6 CON-13 — publication has no serialization against Link creation

- **Source**: `crates/pm-application/src/projc/publish.rs` (no Product/Link access) versus `crates/pm-application/src/product.rs:995-1085` (`create_product_link`: Product `FOR UPDATE` at `:1005-1009`, partial-unique insert at `:1058-1061`).
- **Reproduction**: transaction T1 executes the production two-step sequence (Product `FOR UPDATE` → active-link insert, uncommitted); race publication against T1 with a completion/waiter barrier; commit T1; verify final state.
- **Lock evidence**: publication completed while T1 held the Product lock and the uncommitted active-link entry (`t_publish_done = 04:02:08.978135Z` < `t_t1_commit = 04:02:08.979290Z`); both transactions terminated normally; no PostgreSQL deadlock; active-link uniqueness invariant held (exactly one active row).
- **Classification**: production defect (WP-5 §4.2 barrier absent) — publication currently cannot participate in any wait cycle because it takes no Product/Link locks at all; that same absence is the defect.
- **Next action**: implement the WP-5 §4.2 barrier; the preserved test passes once publication waits for the link-creation transaction.

### 3.7 CON-13 partial-unique-index behavior — open WP-5 question answered (positive evidence)

- PostgreSQL 16 `INSERT … ON CONFLICT (product_id, project_id) WHERE withdrawn_at IS NULL DO NOTHING` **waits** on an uncommitted conflicting active-link entry: barrier-confirmed `wait_event_type='Lock', wait_event='transactionid'` from the second inserter; independently pre-verified with a standalone psql probe where `lock_timeout='2s'` fired exactly at "while inserting index tuple". Holder commit → the waiter skips (`DO NOTHING`, no row); holder abort → the waiter inserts successfully.
- Duplicate `create_product_link` (production service paths) **serializes on the Product row lock** before either reaches the index step: exactly one winner, the other returns stable `Conflict("link_already_exists")`; no deadlock in any run.
- Consequence for the WP-5 target order: because the target contract locks Product rows first, duplicate creation serializes at the Product step before the unique index — **no reverse wait cycle is reachable** on the Product→Link order. WP-5 §3's suspicion of an index-level deadlock is **ruled out** for the target contract by deterministic evidence (not inferred from a single run; commit and abort arms both covered).

## 4. Overall disposition

**FAIL — implementation defects demonstrated.**

The dynamic evidence demonstrates that the approved WP-5 transaction contract is not yet implemented in the pinned baseline `f040e94126f29132b48e8d1fde293a328c12ec42`:

1. `confirmed_at` is captured before locks with `now()` (PUB-12);
2. the publication path acquires no Product/Link locks and no current-eligibility checks (CON-13d, CON-14 outcomes 1–2, PUB-13 new-operation);
3. `update_proposal_draft` performs no Product/Link preflight (CON-15).

Passing evidence: PUB-13 completed-replay semantics; CON-14 historical immutability; CON-15 DB-level member anchoring; CON-13 unique-index wait semantics, both resolution arms, and duplicate-creation serialization. Relevant existing regression suites pass (28/28).

Per WP-6 §4 and the dispatch authorization: the six failing tests are preserved (Draft PR #62), no production implementation was modified, and **implementation readiness remains BLOCKED** until the WP-5 contract is implemented and this suite passes on real PostgreSQL. A passing run of this suite is necessary but not sufficient for readiness; WP-7 must additionally reconfirm the source baseline, the full mixed-transaction lock-path inventory, and all release gates.

## 5. Test engineering conformance

- Real PostgreSQL 16 multi-connection tests; no mocks for lock behavior.
- Explicit synchronization: bounded polling of `pg_stat_activity`/`pg_locks` wait states (observation gating, ≤30 s deadline) and `FOR UPDATE NOWAIT` probes; no sleep-based ordering proofs; no timing thresholds.
- All wall-clock readings from PostgreSQL `clock_timestamp()` (single clock domain).
- Isolated per-test databases (`#[sqlx::test]`), isolated tenants/fixtures; safe under CI parallel execution (CI `--test-threads 2`).
- Production statements under test mirrored verbatim from source (`publish.rs` advisory key; `product.rs:1058-1061` link insert).
- Tests are future-proof: the target-contract tests use completion/waiter race structures so they neither hang nor weaken once the WP-5 contract is implemented.
- No production code, SQL, DDL, migrations, API contracts, CI workflow, or deployment was changed by the test implementation.

## 6. Provenance

- Test code: `Idevance/ai-pm` Draft PR #62, commits `c6c37c74`, `575ec7a5`, `5fc029a3` on `wp6-dynamic-pg-verification-2026-12-16`.
- Production facts cited: pinned baseline `f040e94126f29132b48e8d1fde293a328c12ec42` (`publish.rs`, `proposal.rs`, `product.rs`, migrations 0026/0030/0047/0066).
- CI: run [49716344040](https://github.com/Idevance/ai-pm/actions/runs/49716344040) (workflow `ci.yml` "CI Tiered", tier-2 full gate, PostgreSQL 16 service container).
