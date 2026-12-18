# DEV-REVIEW-069 — DEV-TASK-069 (SJA-02) Independent Exact-Head Review Result

- Date: 2026-12-18
- Request: [DEV-REVIEW-069 review request](DEV-REVIEW-069-dev-task-069-sja-02-independent-review-request-2026-12-18.md)
- Review target: [Idevance/infra Draft PR #76](https://github.com/Idevance/infra/pull/76) @ exact head `aea1049542cb978b4211813a91e896dd6490bba1` (base `main@e57c3530`)
- Reviewer: dispatched independent session (fresh context, not the implementation author); ~30 tool invocations, ~9.2 minutes of wall time
- Verdict: **PASS** — no P0/P1/P2 findings; two P3 notes left for Owner disposition
- Status: **Verdict delivered** — Owner disposition (acceptance), PR lifecycle and release remain separate Owner gates

> Coordinator's archival note (2026-12-18): the report below is the reviewer's deliverable, archived verbatim in structure. The reviewing session ran with no access to the implementation conversation; its reading record and commands were verified against the pinned head. Reviewer independence is established by dispatched-session separation only, not by GitHub account metadata (disclosed in the request).

---

## 1. Provenance

Dispatched independent session, fresh context, not the implementation author. No prior exposure to this change. Review performed strictly against the pinned evidence trail. Baseline check **PASSED**: `D:/projects/infra` HEAD = `aea1049542cb978b4211813a91e896dd6490bba1`, branch `feat/sja-02-service-jwt-background-renewal`, `git status` clean before and after all verification runs. Note on the request's Step-0 wording: the diff touches exactly **6 files**, matching the 6 entries enumerated in the request itself (the "exactly 5 files" figure was contradicted by the request's own list; the list below is the authoritative one):

1. `docs/superpowers/specs/2026-12-18-service-jwt-background-renewal-design.md` (new)
2. `libs/common-jwt/src/service_jwt.rs` (+537/−9; production delta ≈ 60 lines, remainder tests)
3. `services/iam-service/src/lib.rs` (+137)
4. `services/iam-service/src/main.rs` (+11/−3)
5. `services/notification-service/src/lib.rs` (+137)
6. `services/notification-service/src/main.rs` (+7)

## 2. Reading record (documents and commits actually read)

- `D:/projects/dev-ai-om/docs/dev/tasks/DEV-TASK-069-sja-02-background-service-jwt-renewal.md` — full read (§7 acceptance T-1…T-10, §8 OD-1…OD-8, §9 authorization boundary)
- `D:/projects/dev-ai-om/result/DEV-TASK-069/SJA02-PHASE-A-AUDIT-2026-12-18.md` — full read (C-1…C-11, N-1/N-2, A1–A9)
- `D:/projects/dev-ai-om/docs/dev/reviews/DEV-REVIEW-069-…-review-request-2026-12-18.md` — full read (criteria A–L)
- infra `docs/superpowers/specs/2026-12-18-service-jwt-background-renewal-design.md` at HEAD (design under review)
- infra `git show e57c3530:docs/superpowers/specs/2026-12-17-service-jwt-singleflight-design.md` — full read (§4.1 2.0.0 gate, §2.2 singleflight, §4.2 determinism lessons)
- infra full diff `git diff e57c3530..HEAD` (all 6 files, complete)
- infra at HEAD: `services/iam-service/src/main.rs` (whole file, in context), `services/notification-service/src/main.rs` L60–229 (shutdown task + wiring in context), `libs/common-jwt/src/service_jwt.rs` L380–470 (`mint_http`, `cache_put`, `prime_cache`, `refresh_by_key`) and L485–570 (final `spawn_refresh_loop`), `libs/common-jwt/src/cache.rs` `init_with_refresh_loop` signature; base `git show e57c3530:services/iam-service/src/main.rs` L110–135 (pre-correction comment)

## 3. Criteria table (A–L)

| Criterion | Verdict | Evidence |
|---|---|---|
| A — Design conformance | **PASS** | All five §2.2 library behaviours and both §2.3 wiring items implemented exactly as specified; no undocumented deviation found |
| B — N-1 fix | **PASS** | `res = shutdown.changed()` → `if res.is_err() \|\| *shutdown.borrow() { break; }` (`service_jwt.rs:560-563`); stop logged warn (L566); explicit `true` still exits; test `loop_exits_when_shutdown_sender_dropped` awaits exit via JoinHandle |
| C — Observability | **PASS** | Returns `tokio::task::JoinHandle<()>`; duplicate branch `return tokio::spawn(async {})` = immediately-completed handle; audit C-2 confirms no pre-existing consumer |
| D — Zero-skew guard | **PASS** | `half.is_zero()` → warn + `Duration::from_secs(1)` (L503-513); constructor only adds `loop_started: AtomicBool::new(false)`, no panic/validation |
| E — Single-start guard | **PASS** | `loop_started.swap(true, SeqCst)` (L497-501) — atomic swap admits exactly one starter even under racing Arc clones; restart-requires-new-instance documented in doc comment and design §2.2(4) |
| F — Logging | **PASS** | Success `debug!` (key), transient `warn!` (key + Display), `AuthFailed` `error!` with SJA-04 pointer (L543-553); `AuthFailed` is constructed only with the fixed literal `"bootstrap rejected"` (L403) — no secret material; added-line grep for `eyJ`/`bearer`/`Authorization`/`password`/`secret` = zero matches; tests use synthetic `jwt-{n}` and literal `"test-bootstrap"` |
| G — OD-1 preserved | **PASS** | Diff hunks touch only imports, struct field, constructor, `spawn_refresh_loop`, tests; diff grep for `fn get/get_for_tenant/refresh/try_get_cached/mint`/`inflight`/`Flight` shows no modification |
| H — Wiring | **PASS** | Both `lib.rs` helpers `shutdown.subscribe()` → `spawn_refresh_loop`; both `main.rs` call once after `jwks_shutdown` + `service_jwt`, handle bound to `_service_jwt_loop` to end of `main`; iam comment (main.rs:122-124) now matches the real sequence (send at L129 → axum drain L132-137 → consul L140) vs the mismatched base comment; notification exit(0) in-flight-mint note present (main.rs:92-95); senders held: iam by the graceful-shutdown future, notification by the shutdown task until `exit(0)` |
| I — Tests | **PASS** | Exactly 11 in-crate loop tests (match design §3 table 1:1) + 2 service wiring tests; all pass locally at the exact head; equality assertions are window/singleflight-semantics grounded, floors generous (≥2 in windows yielding 4–6 ticks); margins justified — two P3 notes below |
| J — Regression | **PASS** | SJA-01 singleflight implementation and all its tests untouched; full suite green (40/0/1 incl. all 10 `service_jwt_test.rs` + in-crate singleflight tests) |
| K — Boundaries | **PASS** | No change to token-service, `cache.rs` (JWKSCache), api-gateway, other services, `scripts/test-logic.js`, `CHANGELOG.md`; `digua_common_jwt` version stays 1.9.0; no wire-contract/claims/TTL/grant change |
| L — Public API | **PASS** | Only removed pub line in the diff is the old `spawn_refresh_loop` signature; replacement return type framed as joining the 2.0.0 delta (design §2.2(2)/§4); no `#[non_exhaustive]`; new pub helpers in service crates are additive per design §2.3 |

## 4. Verification results (all run in `D:/projects/infra`, `CARGO_TARGET_DIR=target`, host MSVC)

| Command | Expected | Actual |
|---|---|---|
| `cargo test -p digua_common_jwt` | 40/0/1 ignored | **21 lib + 3 cache_test + 1 kid + 10 service_jwt_test + 5 verify_test = 40 passed, 0 failed, 1 ignored (doc-test)** — match |
| `cargo test -p iam_service --lib` | 37 | **37 passed, 0 failed** — match |
| `cargo test -p notification_service --lib` | 30 | **30 passed, 0 failed** — match |
| `cargo fmt --check --all` | clean | **exit 0** |
| `cargo clippy --workspace --all-targets -- -D warnings` | clean | **exit 0** |
| `cargo check -p iam_service -p notification_service` | clean | **exit 0** |

CI read-back (`gh run list --repo Idevance/infra --branch feat/sja-02-service-jwt-background-renewal`): all five workflows `status=completed, conclusion=success`, each with `headSha=aea1049542cb978b4211813a91e896dd6490bba1` — runs `50194236151` (Database Dialect Matrix), `50194235989` (Logic Tests (no infra)), `50194235936` (Public Release), `50194236175` (Core Rust Crate Tests), `50194236199` (OpenAPI Generation Validation). Cross-check `gh run view 50194235936`: `headSha=aea1049…`, `conclusion=success`. All match the claimed runs.

## 5. Findings

**F-01 (P3 — test-strength note)** — `libs/common-jwt/src/service_jwt.rs`, test `tenant_keys_renew_independently` (refresh_loop_tests): `seen_tids` records **every** mint including the two seed `get_for_tenant` calls, so the assertion `tids.contains(&1) && tids.contains(&2)` is satisfied by the seed mints alone and does not strictly discriminate the *renewal* mints' tid fidelity. The `mints > before` assertion does prove renewals occurred, and `refresh_by_key` provably re-mints from stored `params` (never parses keys, per audit O-8), so T-7's substance is covered; a stronger form would count ≥2 occurrences per tid. No action required for this PR.

**F-02 (P3 — accepted-trade-off observation)** — the loop tests use real-time 100 ms ticks with wall-clock sleeps (~2.5× margins) rather than tokio paused time. The design explicitly chose this (§3: reuse the Phase A fixture pattern, margins, multiple stable local rounds) and task §8 R-5 permitted either approach, so it is a documented decision, not an undocumented deviation. Residual risk: on a pathologically stalled runner the exact-count assertion in `loop_renews_within_window_and_updates_cache` (mints == 1 at 800 ms vs ~6 expected ticks) could observe 0 and flake; the equality assertions themselves are semantics-grounded (a 3600 s renewed token cannot re-enter the window; singleflight makes `loop_and_requests_share_one_flight`'s mints == 1 hold regardless of arrival order). Recorded as a residual-stability consideration, not a defect.

No P0/P1/P2 findings. Re-derived concurrency analysis (independently, from code): no spin path remains (closure → `changed()` Err → break; explicit `false` → loop re-arms both select arms, no busy iterate; `sleep` always re-created per iteration); the AtomicBool swap cannot be bypassed under concurrent Arc clones; JoinHandle drop detaches safely (senders outlive the loop in both services; early-`?` exits drop the sender, which now cleanly exits the loop — the N-1 defense).

## 6. Verdict

**PASS.** The implementation conforms to the Phase B design exactly on all five library behaviours and both service wirings; N-1/N-2/O-3 are fixed as specified; OD-1 semantics and the SJA-01 singleflight are untouched by the diff; the full local suite (40/0/1, 37, 30), fmt, clippy `-D warnings` and `cargo check` all pass at the exact head, and all five GitHub workflows show SUCCESS pinned to `aea1049`. The only public-surface change (`spawn_refresh_loop` return type) is correctly framed under the already-activated 2.0.0 Major gate with no release performed. The two P3 notes above are non-blocking and are left for Owner disposition. No review action was taken on the PR (read-only respected; no files modified in either repository).

## 7. Limitations

- Reviewer independence is established by dispatched-session separation only, not GitHub account metadata (as disclosed in the review request).
- The reviewer ran the local suite once at the exact head (40/0/1 green); the 4-consecutive-rounds stability protocol evidence is from the Task record, not independently re-run.
- Tests execute on this Windows host only; Linux/macOS were not verified by the reviewer. CI runs are GitHub metadata read-back, not the reviewer's own execution.
- No runtime/deployment evidence exercised (out of scope for this review; recorded as residual per the Task).
- The N-1 "CPU spin" mechanism is confirmed by code re-derivation and the passing exit test, not by attaching a profiler.
- kellnr registry reachability / unknown external crate consumers remain unverified (pre-existing risk R-6, unchanged by this Task).
