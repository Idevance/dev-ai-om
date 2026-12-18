# DEV-REVIEW-069 — DEV-TASK-069 (SJA-02) Independent Exact-Head Review Request

- Date: 2026-12-18
- Requested by: Project Control Session (coordinating assistant; implementation author)
- Authorization: Phase D dispatch authorized by the Owner's instruction 「好的，请执行」 (2026-12-18) following delivery of Phases A–C; no reviewer named, so the dispatch branch was taken
- Review target: [Idevance/infra Draft PR #76](https://github.com/Idevance/infra/pull/76) — branch `feat/sja-02-service-jwt-background-renewal`, exact head `aea1049542cb978b4211813a91e896dd6490bba1`, base `main@e57c35308f4fb43164ac19f1d964ecd7101f82a1`
- Reviewer: dispatched independent session (fresh context, not the implementation author). Provenance limitation recorded up front: reviewer independence is established by dispatched-session separation only, not by GitHub account metadata; the Owner may re-dispatch a human reviewer if stronger independence is required
- Result record: `DEV-REVIEW-069-dev-task-069-sja-02-independent-review-result-2026-12-18.md` (to be archived by the coordinator when the verdict is returned)
- Status: **Dispatched** — verdict pending

## 1. Governing material the reviewer must read first (audit-first rule)

| Material | Location | Role |
|---|---|---|
| DEV-TASK-069 task contract | `result/开发/任务/DEV-TASK-069-sja-02-background-service-jwt-renewal.md` (dev-ai-om `main`) | Governing Task: scope, OD-1…OD-8 decided values (§8), acceptance criteria (§7), authorization boundary (§9) |
| Phase A audit report | `result/DEV-TASK-069/SJA02-PHASE-A-AUDIT-2026-12-18.md` | Establishes the audited facts (C-1…C-11), findings N-1/N-2, harness evidence A1–A9 at `main@e57c3530` |
| SJA-01 prior spec | `Idevance/infra @ e57c3530` `result/superpowers/specs/2026-12-17-service-jwt-singleflight-design.md` | Prior audit trail: singleflight behaviour that must regress-test clean; 2.0.0 release gate (§4.1) |
| Design under review | `Idevance/infra @ aea10495` `result/superpowers/specs/2026-12-18-service-jwt-background-renewal-design.md` (commit `e3d5cbf2`) | Phase B design the implementation must conform to |
| Protocol baseline | `Idevance/dev-ai-om` `protocol/IVP-LMMS-TOKEN-001.md` | Wire contract that must remain untouched |

## 2. Review criteria (verdict per criterion)

- **A — Design conformance:** the implementation matches the design spec §2.2/§2.3 exactly (five library behaviours + both services' wiring); any undocumented deviation is a finding.
- **B — N-1 fix:** `spawn_refresh_loop` exits on channel closure (`changed()` error or `true`) with a logged warning; no spin path remains; explicit `send(true)` semantics preserved.
- **C — Observability:** returns `JoinHandle<()>`; the duplicate-start branch returns an immediately-completed handle; no consumer exists today whose behaviour changes (C-2 audit fact).
- **D — Zero-skew guard:** interval clamped to 1 s floor with warning; construction behaviour unchanged (no panic).
- **E — Single-start guard:** `AtomicBool` swap is sound for the usage (single-threaded arbitration; SeqCst ordering adequate); the restart-requires-new-instance limitation is documented.
- **F — Logging (OD-7/OD-8):** success `debug`, transient failure `warn`, `AuthFailed` `error` with SJA-04 pointer; **no bootstrap-token or token values appear in any log statement or test output**.
- **G — OD-1 preserved:** `get` / `get_for_tenant` / `refresh` / `try_get_cached` / singleflight `mint` semantics byte-unchanged in the diff.
- **H — Wiring:** both services subscribe from `jwks_shutdown`; sender held until process shutdown; `iam-service` comment now matches the actual shutdown sequence; the `notification-service` `exit(0)` in-flight-mint note is present in code.
- **I — Tests:** 11 in-crate loop tests + 2 service wiring tests are deterministic (no sleep-based wait-guessing; margins justified), cover T-1…T-10, and pass locally at the exact head.
- **J — Regression:** the full `digua_common_jwt` suite passes; the SJA-01 singleflight implementation and its tests are untouched by the diff.
- **K — Boundaries:** no wire-contract/claims/TTL/grant change; token-service, `JWKSCache`, api-gateway and all other services untouched; no version bump, no CHANGELOG change, no release artifacts.
- **L — Public API:** the only public-surface change is the `spawn_refresh_loop` return type; correctly framed as joining the already-activated 2.0.0 Major delta; no `#[non_exhaustive]` or other API change.

## 3. Required verification at the exact head (`aea10495`, clean worktree)

1. `git rev-parse HEAD` == `aea1049542cb978b4211813a91e896dd6490bba1`, `git status` clean; `git diff --stat e57c3530..HEAD` touches exactly 5 files (spec + `service_jwt.rs` + 4 service files).
2. Read the full diff against the criteria above.
3. Run locally (host MSVC, `CARGO_TARGET_DIR=target`): `cargo test -p digua_common_jwt` (expected 40 passed / 0 failed / 1 ignored), `cargo test -p iam_service --lib` (37), `cargo test -p notification_service --lib` (30), `cargo fmt --check --all`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo check -p iam_service -p notification_service`.
4. Confirm CI: the five PR workflows reported SUCCESS on `aea10495` (runs `50194236175`, `50194236199`, `50194235936`, `50194235989`, `50194236151`) — cross-check via `gh run list` read-back.

## 4. Reviewer constraints

- Read-only plus local test execution. Prohibited: approving, commenting on, merging or re-titling PR #76; pushing/amending any branch; modifying any file in either repository; releasing or publishing anything; changing version numbers.
- Verdict scale: **PASS** / **PASS WITH CONDITIONS** / **CHANGES_REQUIRED**; findings classified P0 (blocker) / P1 / P2 / P3 (note).
- Record exactly which documents and commits were read, commands run, and their results. If a required source cannot be accessed, disclose it and do not claim a complete review.
