# DEV-TASK-069 (SJA-02) — Phase A Bounded Audit Report

- Date: 2026-12-18
- Author: Project Control Session (coordinating assistant; not an implementation author)
- Task: [DEV-TASK-069 — SJA-02 Background Service JWT Renewal Integration](../../docs/dev/tasks/DEV-TASK-069-sja-02-background-service-jwt-renewal.md)
- Audit target: `Idevance/infra` `main` @ `e57c35308f4fb43164ac19f1d964ecd7101f82a1` (re-pinned at Phase A start; `git fetch` on 2026-12-18 showed no movement, and `git diff --stat e57c3530..origin/main` over `libs/common-jwt`, `services/iam-service`, `services/notification-service`, `services/token-service`, `scripts/test-logic.js`, `.github/workflows` was empty — no drift in scope)
- Method: (1) static source reading of the pinned tree (facts C-1…C-11, observations O-1…O-9 from the registration); (2) an executable evidence harness (`phase-a-evidence/`) that exercises the library through its public API against a raw-TCP mock origin — 9 tests, run 4 consecutive rounds, all green (9 passed / 0 failed each round, ~1.93 s per round).
- Authorization: Phase A only (Owner "go", 2026-12-18). Read-only on `Idevance/infra`; the harness lives outside the repository and consumes `libs/common-jwt` via a path dependency. The working-tree `libs/common-jwt` used by the harness was verified byte-identical to `e57c3530` (`git diff --stat e57c3530 -- libs/common-jwt` empty).

## 1. Verdict summary

| ID | Registration-time statement | Verdict | Evidence |
|---|---|---|---|
| C-1…C-11 | Static facts recorded at registration | **Maintained** (no drift since `e57c3530`) | §2 below; reading at pinned commit |
| O-1 | Dropped sender ⇒ loop expected not to exit and to spin | **Confirmed — and worse than predicted** (N-1) | A4 |
| O-2 | Loop exit unobservable (`JoinHandle` discarded) | **Confirmed** (structural) | signature `service_jwt.rs:478`; A4/A9 show no external observation channel exists |
| O-3 | No configuration guard; `refresh_skew = 0` ⇒ zero interval | **Confirmed** | A5 |
| O-4 | Sequential key renewal; shutdown latency bounded by tick body | **Confirmed** (reading + A9 latency observation) | A9: single-key stop ≈ one tick (≤ ~300 ms) |
| O-5 | Uniform failure handling: next retry = next tick; no backoff; no transient/permanent distinction | **Confirmed** | A6 (tick-cadence delta 1–12 per 500 ms; recovery on next tick) |
| O-6 | Inside the window a still-valid token is not served when renewal fails | **Confirmed** | A6 (`get()` mints and propagates the failure) |
| O-7 | Key set never shrinks; loop renews every `params` key forever | **Confirmed** (reading; only insert path is `cache_put`) | `service_jwt.rs:410-425`; C-9 (both in-scope services use one fixed key) |
| O-8 | Comment/key-format drift, no functional effect | **Confirmed** (loop reads `params`, never parses keys) | `service_jwt.rs:41-44,214-222` vs `refresh_by_key:462-476` |
| O-9 | No pre-warm; first mint stays lazy | **Confirmed** | A1 |

New findings raised by Phase A (not in the registration):

- **N-1 (significant)** — A dropped shutdown sender does not just "spin": it **silently stops all renewals** while the task keeps spinning at full CPU. Mechanism (analysis, consistent with A4's zero-mint observation): after the drop, `shutdown.changed()` is immediately ready with `Err` on every iteration, so `tokio::select!` always takes that arm; the `tokio::time::sleep(interval)` future is created fresh, polled once, and dropped before its deadline every iteration, so the tick arm is starved forever. Exit requires `*shutdown.borrow() == true`, which never happens. Net effect: proactive renewal dies silently, the loop cannot be detected dead from outside (O-2), and the task burns CPU. In the two in-scope services today the sender is held by the shutdown future, so the drop path is not currently reachable in production — it becomes reachable the moment wiring (Phase C) mishandles the sender, which is exactly why OD-4 must fix the semantics before wiring.
- **N-2** — A5 shows the unguarded loop mints back-to-back (bounded only by per-mint HTTP latency, ~19 mints / 300 ms on loopback) when `refresh_skew = 0` and the mock returns `expires_in: 0`. Harmless under the current 60 s production configuration, but it proves there is no interval floor and motivates the O-3 guard in OD-4.

## 2. Static facts re-confirmation (C-1…C-11)

All registration-time facts re-read at `e57c3530` (no drift): `spawn_refresh_loop` definition and its discarded handle (C-1); zero production call sites (C-2); `iam-service` cache construction with `refresh_skew` 60 s and the `jwks_shutdown`-only stop path (C-3); `notification-service` construction, spawned shutdown task ending in `std::process::exit(0)` (C-4); token TTL 3600 s and `expires_in` (C-5); lazy window semantics of `try_get_cached` (C-6); loop tick = `refresh_skew / 2` = 30 s, per-key `refresh_by_key`, warn-and-continue (C-7); structural same-key coordination via the SJA-01 singleflight `mint()` entry (C-8); the two fixed-audience call sites (C-9); no test touches the loop (C-10); CI allowlist mechanics in `scripts/test-logic.js` (C-11). Additionally, the existing library suites were re-run at the same tree during registration (29 passed / 0 failed / 1 ignored) and the harness build re-compiled the pinned crate cleanly.

## 3. Executable evidence (A1…A9 → acceptance scenarios)

Harness: `phase-a-evidence/` (scratch crate outside any repository; raw-TCP mock origin counts mints and can fail per-audience; the library is exercised only through its public API: `new`, `get`, `get_for_tenant`, `prime_cache`, `spawn_refresh_loop`). Run: `cargo test` ×4, 9 passed / 0 failed each round, ~1.93 s per round, Windows host, 2026-12-18.

| Test | Scenario | Observed result |
|---|---|---|
| A1 | O-9 / no pre-warm | 6 ticks with an empty cache minted nothing; the first `get()` minted exactly once (`jwt-1`) |
| A2 | T-3 / no mint outside the window | 6 ticks with a fresh 10 s token minted nothing; `get()` was a cache hit, zero mints |
| A3 | T-2 + T-4 / in-window renewal, cache update | one background mint inside the window; `get()` then returned the NEW token (`jwt-1`) with no further mint |
| A4 | O-1 / dropped sender | mints frozen at the pre-drop count for the whole 900 ms observation (9 would-be ticks): renewals silently stop (N-1) |
| A5 | O-3 / zero skew | >15 back-to-back mints in 500 ms with `refresh_skew = 0` — no interval floor (N-2) |
| A6 | T-5 + O-5 + O-6 / failure and recovery | failing origin: tick-cadence retries (delta 1–12 per 500 ms, no tight loop); in-window token not served (`get()` minted once and propagated the error); after recovery the next tick renewed and the cache served the new token |
| A7 | T-8 / singleflight interplay | 1 background renewal + 20 concurrent `get()` on the same key ⇒ exactly 1 mint, all 20 callers received the same renewed token |
| A8 | T-6 / two keys, one failing | failing `svc-a` did not disturb `svc-b` (renewed and served); `svc-a` recovered on a later tick once its endpoint recovered |
| A9 | T-9 / explicit shutdown | `send(true)` stopped minting within ~one tick; counts flat across the following 300 ms window |

Prototype coverage vs the §7 acceptance set: T-2, T-3, T-4, T-5, T-6, T-8, T-9 have passing library-level prototypes. T-1 (real service startup wiring), T-7 (per-tenant loop keys; mint-level isolation is already covered by SJA-01's `singleflight_different_tenants_are_isolated`), and T-10 (duplicate-start guard) cannot exist before Phase C implements the wiring and must be delivered as in-repo tests then. Any Phase C test may reuse this harness's design (mock origin + mint counting + deterministic sleeps at 100 ms ticks), but must live in `libs/common-jwt/tests/` and be added to the `scripts/test-logic.js` allowlist, or use in-crate `#[cfg(test)]` tests which CI runs automatically.

## 4. Token-service load quantification

In-scope today: 2 services × 1 fixed key each (C-9). TTL 3600 s, tick 30 s, window 60 s ⇒ renewal fires once per ~3540–3570 s per key ⇒ **≈ 2 background mints per hour** plus their `/tokens/service-jwt` audit rows, replacing the same number of request-path mints that happen today when a business call lands inside the window. With both services active, the steady-state request volume to token-service is essentially unchanged; only its timing becomes regular and its failure mode becomes retryable instead of request-blocking. No per-tenant consumer may enable the loop until OD-6 is resolved (O-7).

## 5. Input to the Phase B design (recommendations, not decisions)

These are the coordinator's evidence-backed recommendations for the Owner's OD-1…OD-8 decisions; every decision remains the Owner's.

- **OD-1 (validity semantics on failed renewal)** — A6/O-6 confirm the request path fails inside the window during a token-service outage even though the cached token is technically unexpired. Recommendation: keep today's semantics (smallest change; changing `try_get_cached` would alter `get()` for every consumer, including AI-PM). If the Owner wants outage tolerance, scope it explicitly in the design.
- **OD-2 (shutdown signal source)** — Recommendation: subscribe a receiver from the existing `jwks_shutdown` watch sender in each service (no new channel). Also reconcile the `iam-service` comment/code mismatch (`main.rs:116-123`: comment says in-flight handlers drain before background refresh stops; code sends at signal receipt). A9/A4 show the loop honours an explicit `true` but silently stalls on a dropped sender — the wiring must keep the sender alive for the process lifetime.
- **OD-3 (single-start enforcement)** — Recommendation: construction-site discipline (start once in `main`) plus a test that documents it; an in-library idempotent guard would change the public API (joins the 2.0.0 delta) for a problem the current call sites do not have.
- **OD-4 (library edits under "integrate, do not rewrite")** — Recommendation: fix exactly three things, all small: (a) N-1 sender-drop semantics — treat the closed channel as an exit (loop logs and returns), which also fixes the hot spin; (b) O-2 observability — return the `JoinHandle` (public API change, joins the already-active 2.0.0 delta) or at minimum log loop exit; (c) O-3 guard — validate `refresh_skew > 0` at construction. Each is a few lines inside the existing loop/constructor and passes the repo's complexity gate.
- **OD-5 (startup pre-warm)** — A1 confirms the first mint is lazy. Recommendation: keep it lazy (smallest change; both services touch the cache early in their request paths). The 2026-07-07 draft's startup refresh is not required for SJA-02's problem list.
- **OD-6 (per-tenant key growth)** — O-7 confirmed; both in-scope services are fixed-key (C-9). Recommendation: defer idle-key eviction to SJA-07, and state in the design that the loop must not be enabled for a per-tenant consumer (AI-PM's `get_for_tenant` usage per DEV-TASK-005) until that is resolved.
- **OD-7 (observability)** — Recommendation: structured logs — renewal success at `debug`, failure at `warn` with key + error classification, loop exit at `warn` (pairing with OD-4b); no new metric infrastructure in this Task.
- **OD-8 (permanent 401 before SJA-04)** — A6/O-5 show a rejected bootstrap token is retried at tick cadence (~2 warns/min/key) with no distinction from transient failures. Recommendation: keep tick-cadence retry (SJA-04 will replace the credential) but log `AuthFailed` at `error` level so it is not mistaken for a transient outage. Backoff is optional; the Owner decides.

## 6. Limitations

- Library-level evidence only: nothing was wired into either service; no deployed runtime was exercised. T-1/T-10 remain open by construction.
- The mock origin is a raw-TCP stand-in, not wiremock; tests use real time with 100 ms ticks (all rounds stable on this Windows host; Phase C's in-repo tests should keep margins or adopt tokio paused time).
- `expires_in` granularity in the mock is whole seconds (the library parses seconds), so "immediately in-window" tokens use `expires_in: 0`.
- CPU-spin of N-1 is established by the mechanism analysis plus the zero-mint observation; no CPU profiler was attached.
- No kellnr/registry reachability was needed for Phase A; the release-gate facts stand as recorded at registration (SJA-01 spec §4.1).

## 7. Provenance

- Audit target: `Idevance/infra` `main` @ `e57c35308f4fb43164ac19f1d964ecd7101f82a1` (unchanged on `origin/main` throughout Phase A; scope diff empty).
- Harness sources: [phase-a-evidence/Cargo.toml](phase-a-evidence/Cargo.toml), [phase-a-evidence/harness_main.rs](phase-a-evidence/harness_main.rs) (copies of the scratch crate at `C:\Users\Administrator\AppData\Local\Temp\sja02-phase-a\`; the scratch crate consumes `D:/projects/infra/libs/common-jwt` read-only).
- Run log: [phase-a-evidence/RUN-LOG-2026-12-18.md](phase-a-evidence/RUN-LOG-2026-12-18.md).
- Library suites baseline: `cargo test -p digua_common_jwt` = 29 passed / 0 failed / 1 ignored at the same tree (recorded at registration, 2026-12-18).
