# DEV-TASK-069 — SJA-02 Background Service JWT Renewal Integration

- Task ID: `DEV-TASK-069`
- Series label: `SJA-02` — the Owner's service-JWT follow-up series `SJA-01` … `SJA-07`; this file is the central Task record for `SJA-02`
- Goal: `DEV-GOAL-001` (umbrella development Goal; `Idevance/infra` is the LMMS shared-platform project registered under it in [docs/dev/projects](../projects/README.md)). The work itself is platform hardening inside `Idevance/infra`, not an AI-PM feature.
- Type: `DISCOVERY + ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION` — executed as gated phases A–D (§2); authorization for one phase never carries into the next
- Status: **Completed** — Owner accepted DEV-TASK-069 on 2026-12-18 after DEV-REVIEW-069 exact-head verdict **PASS**; F-01/F-02 were accepted as non-blocking P3 notes. [infra PR #76](https://github.com/Idevance/infra/pull/76) was marked Ready and squash-merged at `879a267c781fff4a4c4678f64ff36c8047c5b8f1` from exact head `aea1049542cb978b4211813a91e896dd6490bba1`. No release, version bump or deployment was performed.
- Authorization: **Authorized (Phases A–D; bounded to this Task)** — Owner authorized Phases A–C on 2026-12-18 and subsequently authorized independent review. On 2026-12-18 the Owner accepted the review findings and explicitly authorized Task completion and PR #76 Ready/squash merge. Release, publication, version bump and deployment remain unauthorized.
- Last Updated: `2026-12-18`
- Owner: Idevance Owner / Project Control Session
- Priority: P1 (Owner-stated)
- Implementation repository: `Idevance/infra` (formerly `luqizheng/lmms`; the old URL redirects)
- Documentation authority: `Idevance/dev-ai-om`
- Execution Links: [infra PR #76](https://github.com/Idevance/infra/pull/76) (CLOSED / MERGED; squash merge `879a267c781fff4a4c4678f64ff36c8047c5b8f1`; reviewed head `aea1049542cb978b4211813a91e896dd6490bba1`; base `main@e57c3530`); design spec at infra `e3d5cbf2` `docs/superpowers/specs/2026-12-18-service-jwt-background-renewal-design.md`; [Phase A audit](../../result/DEV-TASK-069/SJA02-PHASE-A-AUDIT-2026-12-18.md), [result index](../../result/DEV-TASK-069/README.md), and [DEV-REVIEW-069 result](../reviews/DEV-REVIEW-069-dev-task-069-sja-02-independent-review-result-2026-12-18.md).
- Result Directory: `result/DEV-TASK-069/` — create/populate only when authorized work produces durable artifacts and the handoff explicitly authorizes that path; see [Task result archive rule](README.md#task-result-and-evidence-archive)
- Related Requirements / Work Items / Milestones / WorkPackages: none registered. Related records: `SJA-01` (predecessor; [infra PR #75](https://github.com/Idevance/infra/pull/75), not registered as a dev-ai-om Task), [DEV-TASK-005](DEV-TASK-005-lmms-integration-discovery.md) (AI-PM consumes the same crate), Protocol [`IVP-LMMS-TOKEN-001`](../../../protocol/IVP-LMMS-TOKEN-001.md)
- Source baseline: `Idevance/infra` `main` @ `e57c35308f4fb43164ac19f1d964ecd7101f82a1` (SJA-01 squash merge; fetched and read back through `gh pr view 75` on 2026-12-18: `MERGED`, head `fd8f81925bfa7bfe8141e8e32a3ec554197d0694`, mergedAt `2026-12-17T16:18:44Z`). `Idevance/dev-ai-om` `origin/main` @ `c1b642a2306d342984be71086488c3d560482e30` at registration (local `main` additionally carried five unpushed documentation commits, tip `b77fd1318b74f5cf5bca5002270bca8f7df86b2a`, immediately before this Task's commit).

## 1. Objective

Make service-to-service JWT renewal proactive instead of request-driven for the two services that hold a `ServiceJwtCache` (`iam-service`, `notification-service`). When accepted: each cache runs exactly one supervised background renewal loop for the whole service lifetime; a token is renewed inside the pre-expiry window without waiting for a business request; the loop survives token-service outages without losing or cross-contaminating other cached tokens; and it stops cleanly at service shutdown.

The Owner's direction is **integrate, do not rewrite**: keep `ServiceJwtCache` as it is after SJA-01 and change only what the audit proves necessary to wire the existing `spawn_refresh_loop()` into both services' startup and shutdown paths with sound lifecycle and failure recovery.

## 2. Scope — problems SJA-02 must solve

Phases. Each phase ends at a gate; a later phase is never authorized by an earlier one.

| Phase | Content | Gate |
|---|---|---|
| A — Bounded audit | Read-only audit of the existing loop, both services' startup/shutdown structure, existing tests, CI and prior audits. Confirm or refute every registration-time observation in §4.3 with executable evidence. | Audit report archived under `result/DEV-TASK-069/`, pinned to an exact commit |
| B — Minimal-change design | Candidate design with alternatives, answers to Owner decisions OD-1…OD-8, test plan mapped to §7 | Owner confirms the design and decides OD-1…OD-8 |
| C — Implementation | Branch and Draft PR in `Idevance/infra` implementing only the confirmed design | PR submitted at an exact head |
| D — Validation and review | Local and exact-head CI evidence, independent exact-head review, Owner acceptance | DEV-REVIEW verdict dispositioned; Owner acceptance recorded |

Problem list (Owner-provided 2026-12-18; this is the scope definition):

- **P-1 — Background renewal is not wired into service startup.** `spawn_refresh_loop()` exists but neither `iam-service` nor `notification-service` calls it, so no service runs proactive renewal today. Required: start the loop from both services' startup paths; every service that holds a Service-JWT cache runs a renewal loop for it; never more than one loop per cache.
- **P-2 — Renewal timing and expiry boundary.** Renew before expiry once a token is inside the pre-expiry window (60 s in both services); do not mint while outside the window; never use an expired JWT as a valid cached credential; renewal for one audience or tenant must not affect another.
- **P-3 — Recovery after failed renewal.** A token-service outage must not terminate the loop. A still-valid JWT follows the confirmed validity semantics. A failure must get a later retry; a later success must update the cache; one key's failure must not clear other keys' valid entries. Retry and logging behaviour must be reviewed so that there is neither a tight retry loop nor silent failure.
- **P-4 — Background-task lifecycle.** Define how the loop is created at startup and stopped at shutdown. No loop may outlive its cache or the service; no accidental duplicate loops; abnormal loop exit must be observable.
- **P-5 — Manual and background refresh concurrency.** A manual `refresh()`, a request-path cache update and a background renewal on the same key must share one mint (reuse the SJA-01 singleflight). Different keys stay independently concurrent. Background renewal must not introduce a global lock or serialize all JWT requests.
- **P-6 — Test coverage.** The ten acceptance scenarios in §7 are the validation set.

## 3. Non-goals

- No rewrite or redesign of `ServiceJwtCache`; no new production dependency; no change to the SJA-01 singleflight mechanism beyond what the confirmed design requires.
- HTTP 401 one-time recovery on the request path — `SJA-03`.
- Bootstrap credential rotation — `SJA-04`. A rejected bootstrap token remains a renewal failure that is logged and retried under the policy decided in OD-8.
- JWT provider abstraction — `SJA-05`. HTTP client integration — `SJA-06`. Migration of other services or external consumers — `SJA-07`. None of SJA-03…SJA-07 is started or activated by this registration.
- No change to the `POST /tokens/service-jwt` wire contract, JWT claims, grant semantics or the 3600 s token TTL. If the design turns out to need one, stop: that is a central protocol change (`IVP-LMMS-TOKEN-001`) with its own authorization.
- No crate release and no version bump. `digua_common_jwt` stays at its workspace version; the SJA-01 release gate applies unchanged (§4.4).
- No change to `JWKSCache` or its refresh loop, token-service, api-gateway, or services other than the two named.
- No production or shared-environment operation, deployment, secret or credential change.
- PR merge, release and deployment are separate Owner decisions and are never implied by this Task.

## 4. Inputs and constraints

### 4.1 Cognition and context loading record

| Domain | Material actually loaded | Revision | Relevance and gaps |
|---|---|---|---|
| KB | [docs/cognition/kb.md](../../cognition/kb.md) | dev-ai-om `c1b642a` | The KB index describes the AI-PM knowledge domain and holds no published KB object about LMMS service-JWT renewal. Nearest knowledge records are reports, not formally published revisions: [M0 capability evidence matrix](../reports/M0-capability-evidence-matrix-2026-12-08.md) (`digua_common_jwt` usage in AI-PM) and [ecosystem evidence inventory](../reports/ecosystem-evidence-inventory-2026-12-08.md). KB is therefore not a governing source for this Task; this is the justification for not retrieving further KB objects. |
| ProjC | [docs/cognition/project-cognition.md](../../cognition/project-cognition.md), [docs/dev/projects/lmms.md](../projects/lmms.md), [docs/dev/projects/README.md](../projects/README.md) | dev-ai-om `c1b642a` | No published `repository` / `tech_stack` / `repository_module` objects exist for `Idevance/infra`. Repository facts in §4.3 come from direct source inspection at the pinned commit instead. Gap G-1 below. |
| PC | [docs/cognition/product-cognition.md](../../cognition/product-cognition.md) | dev-ai-om `c1b642a` | PC covers AI-PM product cognition. Background JWT renewal in `Idevance/infra` changes no PC object, capability, actor or scenario, so no PC publication is required. Indirect relevance only: AI-PM's outbound File Service calls depend on the same crate ([DEV-TASK-005](DEV-TASK-005-lmms-integration-discovery.md), source map at L86). |
| Governance | [AGENTS.md](../../../AGENTS.md) §1.1–§1.3 (including §1.2 design-first and audit-first, commit `310df3b`), [loading policy](../../cognition/loading-policy.md), [feature workflow](../../governance/feature-development-workflow.md), [adaptive change analysis](../../governance/adaptive-change-analysis-and-harness-dispatch.md), [Task status model](README.md#task-status-model), [TASK-TEMPLATE.md](TASK-TEMPLATE.md) | dev-ai-om `c1b642a` | Registration-time assessment by the coordinating assistant, not an Owner classification: a Level 2 change (one component's lifecycle behaviour, bounded and directly analysable impact). Because the component handles service credentials, the independent review should include a security angle. |
| Protocol | [protocol/README.md](../../../protocol/README.md), [protocol catalog](../../../protocol/catalog/README.md), [IVP-LMMS-TOKEN-001](../../../protocol/IVP-LMMS-TOKEN-001.md), [IVP-LMMS-SERVICE-APIS-001](../../../protocol/IVP-LMMS-SERVICE-APIS-001.md) | dev-ai-om `c1b642a` | See §4.4. |
| Existing business objects | [DEV-TASK-005](DEV-TASK-005-lmms-integration-discovery.md) (LMMS integration discovery, In Progress); [DEV-TASK-051](DEV-TASK-051-run-execution-authorization-channel-fix.md) (precedent for a P1 remediation with independent exact-head review) | dev-ai-om `c1b642a` | No Requirement, Work Item, Milestone or ADR covers service-JWT renewal. |

Prior audit and design trail read first, per the audit-first rule (all in `Idevance/infra` at `e57c3530`):

- [`docs/superpowers/specs/2026-12-17-service-jwt-singleflight-design.md`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/docs/superpowers/specs/2026-12-17-service-jwt-singleflight-design.md) — SJA-01 design, current-state analysis (§1), compatibility decision and release gate (§4.1), deterministic-test method (§4.2).
- [`docs/security/WP-LMMS-SERVICE-JWT-AUDIENCE-01/AUDIT-AND-DESIGN-BASELINE.md`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/docs/security/WP-LMMS-SERVICE-JWT-AUDIENCE-01/AUDIT-AND-DESIGN-BASELINE.md) — 2026-11-26, audit base `55e379ff`, status "AUDIT CONFIRMED / DESIGN PROPOSAL — NOT IMPLEMENTED". Covers bootstrap-owner → audience authorization for `POST /tokens/service-jwt` and inventories the two `ServiceJwtCache` call sites (L79–80). Does not cover renewal.
- [`WP-LMMS-SERVICE-JWT-AUDIENCE-02/IMPLEMENTATION-TASK.md`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/docs/security/WP-LMMS-SERVICE-JWT-AUDIENCE-02/IMPLEMENTATION-TASK.md) (DRAFT) and [`WP-LMMS-HARDEN-01-R1/JWT-JWKS-ANALYSIS.md`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/docs/security/WP-LMMS-HARDEN-01-R1/JWT-JWKS-ANALYSIS.md) (2026-11-26, user-JWT `aud`/`tid` analysis). Neither covers renewal.
- [`docs/superpowers/specs/2026-07-07-phase5b-jwt-signature-and-service-jwt-design.md`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/docs/superpowers/specs/2026-07-07-phase5b-jwt-signature-and-service-jwt-design.md) §3.4.3 — draft dated 2026-07-07, status "草案待评审" (pending review). It is the only renewal design on record and it was never wired into the services (O-9).
- [`AGENTS.md`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/AGENTS.md) of `Idevance/infra` — central-authority section, spec-before-code rule, branch and commit rules, engineering principles.
- Source, test and CI files listed in §4.3 and §6.

Gaps and conflicts (disclosed, not resolved by this registration):

- **G-1 — ProjC project record is stale.** [docs/dev/projects/lmms.md](../projects/lmms.md) and the project index still point at `luqizheng/lmms` with an ai-context snapshot dated 2026-10-30. The repository now lives at `Idevance/infra` (the old URL redirects; verified through `gh repo view` on 2026-12-18) and its public identity was aligned in infra commit `7a410270`. This Task does not update those records; reconciling them is a separate documentation change for the Owner to approve.
- **G-2 — No Owner-confirmed central design exists for service-JWT background renewal.** `IVP-LMMS-TOKEN-001` is an inventory whose central behavior review is pending, and the only renewal design is the 2026-07-07 local draft. Under the design-first rule this is why Phase B and an Owner confirmation precede implementation.
- **G-3 — The audit that defined `SJA-01`…`SJA-07` is not registered centrally and is not on `infra` `main`.** The `SJA` labels appear only in the SJA-01 spec. The series scope in §3 and the series order in §8 are taken from the Owner's statement of 2026-12-18. `SJA-01` likewise has no central Task record. The Owner may wish to register the series; this Task does not do so.
- **G-4 — No prior audit covers background renewal lifecycle or failure recovery.** The audits above cover mint authorization, audience grants and user-JWT claims. Phase A is therefore the bounded discovery that the audit-first rule requires before any review verdict.

### 4.2 Governing constraints

- Design-first and audit-first (dev-ai-om `AGENTS.md` §1.2): the Phase A audit precedes any design verdict; the Owner-confirmed Phase B design precedes implementation. Record in the PR and review report exactly which documents, audits and commits were read.
- `Idevance/infra` `AGENTS.md`: a spec under `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md` must exist before code changes; work on a task branch from `main`; no amend, no force-push; commit messages in the repository's convention.
- `Idevance/infra` engineering principles: low-concurrency-first and implementation simplicity. Any new concurrency mechanism must state the concrete problem it solves, why ordinary means are insufficient, its benefit and its maintenance cost and failure modes.
- Lessons carried over from SJA-01 (spec §4.2): concurrency tests must be deterministic, with no sleep-based timing guesses; test-only hooks are compiled out of production builds; tests use a mock HTTP origin, never a real token service; no token or bootstrap-token value in logs or test output.

### 4.3 Implementation reality at registration

Static source inspection of `Idevance/infra` `main` @ `e57c3530` on 2026-12-18. Facts C-1…C-11 were read from source; they are not runtime evidence. Phase A must re-verify them at its own pinned baseline.

| ID | Fact | Evidence at `e57c3530` |
|---|---|---|
| C-1 | `ServiceJwtCache::spawn_refresh_loop(self: Arc<Self>, shutdown: watch::Receiver<bool>)` exists and returns `()`. It `tokio::spawn`s the loop and discards the `JoinHandle`. | [`service_jwt.rs:478-501`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/libs/common-jwt/src/service_jwt.rs#L478-L501) |
| C-2 | No production code calls it. A repository-wide search for `spawn_refresh_loop` returns the definition, the same-named `JWKSCache` method and its one caller, and design/plan documents only. | `git grep spawn_refresh_loop` at `e57c3530`; `cache.rs:202`, `cache.rs:288` |
| C-3 | `iam-service` builds the cache with `refresh_skew` 60 s and `request_timeout` 5 s and never starts the loop. Its only background-refresh stop channel is `jwks_shutdown`. Shutdown: signal → `jwks_shutdown.send(true)` inside the graceful-shutdown future → HTTP drain → consul deregistration. | [`services/iam-service/src/main.rs:62-81`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/services/iam-service/src/main.rs#L62-L81) (L73–74), L59–61, L119–130, L133 |
| C-4 | `notification-service` builds the cache with `refresh_skew` 60 s and `request_timeout` 5 s and never starts the loop. Shutdown is a spawned task: signal → `jwks_shutdown.send(true)` → consul deregistration → `std::process::exit(0)`. Its HTTP server has no graceful shutdown. | [`services/notification-service/src/main.rs:74-90`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/services/notification-service/src/main.rs#L74-L90) (L85–86), L71–73, L210–218, L222 |
| C-5 | Token Service issues service JWTs with a fixed 3600 s TTL and reports `expires_in: 3600`. The client computes expiry from `expires_in`. | [`routes/service_jwt.rs:41`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/services/token-service/src/routes/service_jwt.rs#L41), L145; `service_jwt.rs:403` |
| C-6 | Today renewal is purely lazy. `try_get_cached` serves a cached token only while more than `refresh_skew` remains; otherwise `get()` and `get_for_tenant()` fall through to `mint()` on the request path. | [`service_jwt.rs:196-205`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/libs/common-jwt/src/service_jwt.rs#L196-L205), L185–194, L231–242 |
| C-7 | Loop behaviour as written: tick interval `refresh_skew / 2` (30 s). Each tick iterates the keys in `params` and calls `refresh_by_key` for every key that `try_get_cached` does not serve; a failure logs `tracing::warn!` and the loop continues with the next key. Read literally, the renewal lead is therefore between roughly 30 s and 60 s before expiry, and no mint happens outside the window. | `service_jwt.rs:480-494`, `service_jwt.rs:462-476` |
| C-8 | Same-key coordination is structural: `refresh_by_key` calls the SJA-01 `mint()` entry, so a background renewal and a request-path or manual refresh on one key would share one flight while different keys mint independently. This interplay is untested (C-10). | `service_jwt.rs:475`, `service_jwt.rs:256-358` |
| C-9 | Each service uses one fixed-audience key: `iam-service` calls `get("token-service")`, `notification-service` calls `get("iam-service")`. Neither uses per-tenant keys. | `services/iam-service/src/service/token_forward.rs:60`, `.../service/bootstrap/token_steps.rs:111,128`, `services/notification-service/src/iam_client.rs:131-132,159-160` |
| C-10 | No test references `spawn_refresh_loop`. Existing suites: `tests/service_jwt_test.rs` (10 tests, 6 from SJA-01), in-crate tests in `service_jwt.rs` (L504 onward: classification and deterministic singleflight failure/cancellation tests), `cache_test`, `verify_test`, `kid_on_demand_refresh_test`. | `git grep spawn_refresh_loop` restricted to tests returns nothing; test run in §6 |
| C-11 | Pull requests to `main` run five GitHub workflows. "Logic Tests (no infra)" runs `cargo test --workspace --lib` and then per-package integration tests from an explicit allowlist that includes `digua_common_jwt` → `cache_test`, `verify_test`, `service_jwt_test`, `kid_on_demand_refresh_test`. "Public Release" runs `cargo fmt --check --all`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo test --workspace --lib`, SDK integration tests and the repository gates. | [`scripts/test-logic.js:61`](https://github.com/Idevance/infra/blob/e57c35308f4fb43164ac19f1d964ecd7101f82a1/scripts/test-logic.js#L61), L309, L317; `.github/workflows/logic-tests.yml`, `public-release.yml` |

Static-analysis observations about the loop. These are hypotheses from reading `service_jwt.rs:478-501`; none has been executed. Phase A must confirm or refute each one with a test.

- **O-1 — Shutdown only on an explicit `true`.** The shutdown branch exits only when the watched value is `true`. If the sender is dropped without sending `true`, `shutdown.changed()` resolves with an error and the value stays `false`, so the loop is expected not to exit and to spin. The `JWKSCache` loop uses the same pattern (`cache.rs:212-214`) and is out of scope.
- **O-2 — Loop exit is unobservable.** The `JoinHandle` is discarded: nothing joins, supervises, restarts or logs the loop's exit. A loop that dies (for example on a panic in the tick body) silently stops proactive renewal and the service falls back to today's lazy behaviour.
- **O-3 — No configuration guard.** `interval = refresh_skew / 2` becomes a zero-duration sleep when `refresh_skew` is 0, and `ServiceJwtConfig` has no validation. Both services configure 60 s.
- **O-4 — Shutdown latency is bounded by the tick body.** Keys are renewed sequentially, each awaiting a mint of up to `request_timeout`, and shutdown is observed only between ticks. With one key per service the bound is roughly 30 s + 5 s; it grows with the key count.
- **O-5 — Failure handling is uniform.** A failed renewal leaves every cache entry untouched, and the next retry is the next tick (about 30 s), so there is no tight retry loop. There is also no backoff and no distinction between transient failures (`TokenServiceUnavailable*`, `ParseFailed`) and the permanent `AuthFailed` (HTTP 401, "bootstrap rejected", L395–397). Each failed tick logs one warning per key, so a rejected bootstrap token would log about twice a minute per key until restart.
- **O-6 — Semantics inside the window are unchanged by the loop.** After a failed renewal the previous token stays cached with its old expiry, but `try_get_cached` will not serve it inside the skew window, so request-path callers get a mint attempt and its error while the old token is technically unexpired. This is today's behaviour as well; background renewal narrows the window only in the success case. Whether to change it is OD-1.
- **O-7 — The key set never shrinks.** `params` entries are only ever inserted, and the loop renews every key in it. For the two in-scope services this is harmless (C-9). A consumer that uses per-tenant keys through `get_for_tenant` would have every tenant key renewed indefinitely once it enables the loop. AI-PM is such a consumer per DEV-TASK-005.
- **O-8 — Comment/code drift on the key format.** Comments at L41–44 and L214–215 say the fixed-tenant key is the plain `target`; `tenant_key` returns `"{target}:{tid}"`. No functional effect was found on reading, because every path goes through `tenant_key` and the loop uses stored parameters rather than parsing keys.
- **O-9 — No renewal before first use.** The loop only knows keys that were minted at least once, so a key's first mint still happens lazily on the first request. The 2026-07-07 draft intended a startup refresh followed by the loop; neither was wired. Whether to add a startup pre-warm is OD-5.

### 4.4 Contracts and release constraints

- **Protocol.** `IVP-LMMS-TOKEN-001` (Token Service; status "Existing OpenAPI contract; central behavior review pending") is the protocol under which `ServiceJwtCache` calls `POST /tokens/service-jwt`. SJA-02 changes when and how often that existing operation is called, not its contract. Expected steady-state effect: about one background mint per key per hour per service instead of on-request mints, which adds token-service audit rows. Phase A must quantify this and the design must state it. Any need to change the request, response, claims, error semantics or TTL stops the Task (§9).
- **Release gate.** The Owner ruling recorded in the SJA-01 spec §4.1: the next release of `digua_common_jwt` that contains the new public enum variant `ServiceJwtError::TokenServiceUnavailableMessage` must be a **2.0.0 Major** release with migration notes, not `1.10.0` or any other 1.x. Any SJA-02 change to the crate's public API, such as the `spawn_refresh_loop` signature or return type, joins the same unreleased delta and stays under this gate. SJA-02 does not release or bump versions.

## 5. Deliverables

Phase A:

1. Audit report under `result/DEV-TASK-069/` (index `README.md` plus the report), pinned to an exact `infra` commit. For each of C-1…C-11 and O-1…O-9 it states confirmed, refuted or modified, with executable evidence. It also inventories both services' startup and shutdown paths, records the test and CI baseline, and quantifies the token-service load effect.

Phase B:

2. Design spec at `Idevance/infra` `docs/superpowers/specs/<date>-service-jwt-background-renewal-design.md` (Proposed): at least two alternatives, the recommended minimal change, an explicit answer to each of OD-1…OD-8, a test plan mapped to §7, a per-file change list, and the token-service load statement.
3. An Owner decision record for the design and for OD-1…OD-8, recorded centrally in `Idevance/dev-ai-om`.

Phase C:

4. A branch and Draft PR in `Idevance/infra` at a recorded exact head, implementing only the confirmed design, with tests for every scenario in §7.

Phase D:

5. Local verification evidence and exact-head CI results; an independent exact-head review request and result (DEV-REVIEW record); an updated Task file, status board and register; recorded Owner acceptance.

## 6. Verification baseline

**Source baseline**

- `Idevance/infra` `main` @ `e57c35308f4fb43164ac19f1d964ecd7101f82a1` for the registration-time facts. Phase A re-pins `main` at its start and records any drift.
- SJA-01 is fully merged. PR #75 head `fd8f8192` has the same tree as the squash merge `e57c3530` (verified with `git diff --stat` on 2026-12-18), so no branch-only work carries over.
- Host: Windows with the native MSVC toolchain (`Idevance/infra` `AGENTS.md`). The `kellnr` registry was unreachable from this environment during SJA-01 (spec §4.1); check reachability before relying on it.
- PR #75 CI at head `fd8f8192`: 5 of 5 workflows succeeded. Push CI on `e57c3530`: 4 of 4 workflows succeeded (read back with `gh run list` on 2026-12-18).

**Behaviour and contract baseline** (invariants to preserve)

- SJA-01 behaviour: same-key concurrent mints share one flight; different keys mint in parallel; a failed flight is shared with the same error classification and is retryable; a cancelled leader leaves no permanent block.
- `get()` and `get_for_tenant()` do not return a cached token within `refresh_skew` of expiry (C-6). A change here is a design decision (OD-1), never an incidental edit.
- Mint request, claims, grant semantics and TTL are unchanged. No bootstrap-token value appears in logs.
- Both services keep their current startup ordering: the JWKS initial refresh (blocking, up to 30 s) precedes serving. The design states whether the renewal loop adds any startup delay (OD-5).

**Test baseline**

- Commands: `cargo fmt --check --all`; `cargo test -p digua_common_jwt`; `cargo clippy -p digua_common_jwt --all-targets --all-features -- -D warnings`; `cargo check -p iam_service` and `cargo check -p notification_service`; the test suites of any service crate that is touched.
- `cargo test -p digua_common_jwt` at `e57c3530` (run 2026-12-18 on sources byte-identical to `main`): **29 passed, 0 failed, 1 ignored** (an ignored doc-test). Breakdown: lib 10, `cache_test` 3, `kid_on_demand_refresh_test` 1, `service_jwt_test` 10, `verify_test` 5. None exercises the background loop (C-10).
- CI: the five PR workflows in C-11. A new common-jwt integration test file must be added to the package allowlist in `scripts/test-logic.js`, or CI will not run it; in-crate `#[cfg(test)]` tests run through `cargo test --workspace --lib` automatically. GitLab CI is paused by the `LMMS_CI_ENABLED` gate (`Idevance/infra` `AGENTS.md`), so GitHub Actions is the effective CI.

**Coverage matrix**

| Area | Applicability | Covered by |
|---|---|---|
| Normal paths: renewal inside the window; no mint outside it; successful renewal updates the cache | Applicable | T-2, T-3, T-4 |
| Error paths: transport failure, 5xx, malformed response, 401 | Applicable | T-5; policy in OD-8 |
| Boundaries: the skew edge itself; an already-expired token; TTL not greater than the skew; `expires_in ≤ 0`; `refresh_skew = 0` | Applicable | T-2, T-3; O-3 |
| State transitions: loop start, loop stop, sender dropped without `true`, loop panic | Applicable | T-1, T-9, T-10; O-1, O-2 |
| Concurrency: background against request path and manual refresh; different keys | Applicable | T-8, T-6, T-7 |
| Security: audience and tenant isolation; no credential material in logs | Applicable | T-6, T-7 |
| Integration: both services' real startup path | Applicable | T-1 |
| Build and release checks: fmt, clippy with `-D warnings`, service `cargo check`, OpenAPI drift, repository gates | Applicable | PR workflows |
| Database or schema migration | N/A — no database or schema change | — |
| Wire contract or protocol conformance | N/A unless the design changes the mint call, which stops the Task | — |
| Deployment and runtime evidence (Compose, staging) | N/A unless the Owner adds a runtime-evidence requirement; recorded as a residual risk | — |

**Exit criteria**

- T-1…T-10 pass deterministically at the exact PR head, locally and in the five PR workflows.
- The independent exact-head review returns PASS, or returns PASS WITH CONDITIONS with every condition dispositioned by the Owner. No P1 or P2 finding is open.
- Residual risks are recorded.

**Baseline provenance**

- §4.3 facts: source reading at `e57c3530`, 2026-12-18 (static, not executed).
- CI state: `gh` read-back on 2026-12-18.
- Test counts: local run on 2026-12-18.
- Observations O-1…O-9 are unconfirmed hypotheses until Phase A proves them.

## 7. Acceptance criteria

Acceptance scenarios (the Owner's validation set for SJA-02):

| ID | Scenario | Acceptance requirement |
|---|---|---|
| T-1 | Loop started by service startup | The production startup path of `iam-service` and of `notification-service` starts the renewal loop. Proven by a test that exercises the same code path `main` calls, not by a library unit test alone. |
| T-2 | Pre-expiry renewal | Once a key's token enters the pre-expiry window (60 s), the loop mints a new token with no business request involved. |
| T-3 | Outside the window | While the cached token is outside the window, no mint happens: the mint count stays constant across ticks. |
| T-4 | Successful renewal | The new JWT replaces the cached token and its expiry for that key, and a later `get()` returns the new token from cache. |
| T-5 | Failed renewal | On a mint failure the loop stays alive, other keys' entries are unchanged, and a later successful mint updates the cache. The retry interval has a stated lower bound, and every failure is observable in logs without credential material. |
| T-6 | Multiple audiences | Two audiences' cache entries and renewals are independent: a failure or a renewal of one leaves the other's token intact. |
| T-7 | Multiple tenants | Per-tenant keys do not contaminate each other or the fixed-tenant key. |
| T-8 | Manual and background concurrency | A manual `refresh()` and a background renewal overlapping on the same key produce exactly one mint request. Different keys still mint in parallel, and no global serialization is introduced. |
| T-9 | Service shutdown | Sending shutdown stops the loop within the latency bound stated by the design, and no task remains afterwards. |
| T-10 | Duplicate start | Starting the loop twice for the same cache does not result in two running renewal loops. |

Checklist:

- [x] Phase A audit report is archived and pinned; every observation in §4.3 is confirmed or refuted with evidence (executable harness A1–A9 plus reading-level confirmation where marked).
- [x] Phase B design is recorded; OD-1…OD-8 are decided (Owner instruction 2026-12-18, §8) — the design spec in infra `e3d5cbf2` carries the design detail; independent design review happens as part of the PR review.
- [x] T-1…T-10 pass at the exact PR head; local evidence recorded (40/0 ×4 rounds + 37 + 30 lib suites); exact-head CI: all 5 PR workflows SUCCESS at `aea10495` (runs `50194236175`, `50194236199`, `50194235936`, `50194235989`, `50194236151`). T-1 is covered by per-service wiring tests exercising the same helper `main` calls; T-7 by the tenant-key loop test; T-10 by the duplicate-start test. Timing tests use real-time 100 ms ticks and wall-clock sleeps as explicitly allowed by the accepted design; F-02 records the residual runner-stall flake surface.
- [x] The SJA-01 singleflight tests pass unchanged (all 6 `service_jwt_test.rs` tests + 7 in-crate singleflight tests green in every round).
- [x] No token or bootstrap-token value appears in logs or test output (mock origins issue synthetic `jwt-<seq>` tokens; bootstrap value is the literal `"test-bootstrap"`; log statements print keys and error classification only).
- [x] Public API change is recorded: `spawn_refresh_loop` now returns `JoinHandle<()>`; this is a SemVer Major change included in the `digua_common_jwt` **2.0.0** release gate. No version bump, tag or release was performed.
- [x] `IVP-LMMS-TOKEN-001` is unchanged; the independent review confirms no wire-contract, claims, grant or TTL change.
- [x] Independent exact-head review completed: [DEV-REVIEW-069 verdict **PASS**](../reviews/DEV-REVIEW-069-dev-task-069-sja-02-independent-review-result-2026-12-18.md) at `aea10495`; no P0/P1/P2. Owner disposition: accept F-01 (tenant `tid` assertion strength) and F-02 (real-time test margins) as non-blocking P3 follow-up notes; no remediation required for this Task.
- [x] Residual risks/follow-ups are explicit: per-tenant cache-key growth/eviction remains deferred to SJA-07 (OD-6); rejected bootstrap rotation remains SJA-04 (OD-8); unknown external crate consumers remain R-6 and the 2.0.0 gate; `JWKSCache` loop behavior remains outside SJA-02 scope and is not represented as fixed by this Task. F-01/F-02 remain non-blocking test-quality notes.
- [x] Evidence is linked to exact commits, PR #76, review result, and all five exact-head CI runs.

## 8. Dependencies, Owner decisions and risks

**Dependencies**

- SJA-01, merged at `e57c3530`. No dependency on SJA-03…SJA-07.
- Series order stated by the Owner: SJA-01 (merged) → SJA-02 (this Task) → SJA-03 one-time 401 recovery → SJA-04 bootstrap rotation → SJA-05 provider abstraction → SJA-06 HTTP client integration → SJA-07 service migration.

**Owner decisions** (decided 2026-12-18 by Owner instruction 「按照你的推荐进行修复」, adopting the Phase A report §5 recommendations; deviations recorded inline)

- **OD-1 — Validity semantics when renewal fails inside the window.** DECIDED: keep today's behaviour — a token inside the skew window is not served even when renewal fails (evidence A6/O-6); no fallback path. Changing `try_get_cached` semantics would alter `get()` for every consumer and is out of SJA-02 scope.
- **OD-2 — Shutdown signal source.** DECIDED: subscribe the renewal loop's receiver from the existing `jwks_shutdown` watch sender in each service (no new channel). The `iam-service` comment/code mismatch is resolved by correcting the comment to match the actual sequence (background refresh stops at signal receipt, then axum drains, then consul deregistration); the code timing is unchanged.
- **OD-3 — Where single-start is enforced.** DECIDED with deviation: an in-library idempotent single-start guard (`AtomicBool` swap in `spawn_refresh_loop`; a duplicate call logs a warning and returns a completed handle). This deviates from the Phase A recommendation (construction-site discipline) because the Owner's acceptance scenario T-10 requires a hard guarantee that no duplicate renewal loop can run; the guard is ~5 lines and is not a rewrite. Restart after a deliberate stop requires a new cache instance, which matches the service lifetime model.
- **OD-4 — Library edits under "integrate, do not rewrite".** DECIDED: fix exactly three things: (a) N-1 sender-drop semantics — a closed shutdown channel now exits the loop (with a warn log) instead of silently stalling and spinning; (b) O-2 observability — `spawn_refresh_loop` returns the `tokio::task::JoinHandle<()>` so callers can observe/await loop exit (public API change, joins the already-active 2.0.0 Major release delta; no release is performed by this Task); (c) O-3 guard — a zero `refresh_skew` no longer produces a zero tick interval; the loop clamps the interval to a 1-second floor with a warning. Construction behaviour is unchanged (no panic), so consumers that construct with `refresh_skew = 0` but never run the loop are unaffected.
- **OD-5 — Startup pre-warm.** DECIDED: keep the first mint lazy (evidence A1); no startup refresh.
- **OD-6 — Per-tenant key growth (O-7).** DECIDED: idle-key eviction is deferred to SJA-07. The loop may be enabled only for caches whose key set is fixed (both in-scope services, per C-9); per-tenant consumers (AI-PM's `get_for_tenant` usage) must not enable the loop until SJA-07 resolves eviction. Library tests still prove per-tenant key renewal independence (T-7) so a later enablement is safe by construction.
- **OD-7 — Observability level.** DECIDED: structured log events only — renewal success at `debug` (key), transient failure at `warn` (key + error classification via Display), permanent auth failure at `error` (see OD-8), loop start/stop logged. No new metric or health infrastructure in this Task.
- **OD-8 — Permanent auth failure (401).** DECIDED: keep tick-cadence retry until SJA-04 (bootstrap rotation) exists; log `ServiceJwtError::AuthFailed` at `error` level (distinct from transient `warn`) so a rejected bootstrap token is not mistaken for an outage. No backoff in this Task.

**Risks**

- R-1: Wiring the loop turns dormant library code into running production code. O-1, O-2 and O-3 are latent today precisely because nothing calls the loop. Phase A proofs must precede wiring.
- R-2: `notification-service` exits through `std::process::exit(0)` without draining. A mint in flight (up to 5 s) at that moment is abandoned. This is expected to be harmless, but the design must say so.
- R-3: The behaviour change for token-service is a small, predictable background load (about one mint per key per hour per service). The design must confirm that no per-tenant consumer is in scope (O-7).
- R-4: A public API change would join the 2.0.0 release gate and affect consumers such as AI-PM. Prefer an unchanged public surface.
- R-5: Deterministic tests of a time-driven loop need paused tokio time or an injected clock. The tokio `test-util` feature may have to be added as a dev-dependency; confirm the workspace policy. No production dependency may be added.
- R-6: Unknown external consumers of the crate remain a risk because `kellnr` could not be queried (SJA-01 spec §4.1). Unchanged by this Task.

## 9. Authorization boundary

Proposed shape, effective only after the Owner activates the Task and names the phases.

- Authorized actions:
  - Phase A: read-only inspection of `Idevance/infra` at a pinned commit; write the audit report and its index to `result/DEV-TASK-069/` in `Idevance/dev-ai-om`; update this Task file.
  - Phase B: create the design spec on a task branch and Draft PR in `Idevance/infra` containing documentation only; record the Owner's decisions centrally.
  - Phases C–D: on a task branch from `main`, change `libs/common-jwt/src/service_jwt.rs` and its tests, dev-dependencies in `libs/common-jwt/Cargo.toml`, the test allowlist in `scripts/test-logic.js`, `services/iam-service/src/main.rs` and `services/notification-service/src/main.rs` with the minimal lib-level wiring each needs, and directly related documentation; run local tests and CI; open or update the Draft PR; request an independent review.
- Prohibited actions: approving or merging the PR; releasing, publishing or bumping a version; changing token-service, `JWKSCache`, the wire contract, claims, grants or the TTL; work in the scope of SJA-03…SJA-07; touching secrets or credentials; operating production or shared environments; amending or force-pushing; modifying other Tasks' records.
- Authorization source: Owner instruction "go" on 2026-12-18, authorizing Phases A–B per the coordinator's recommendation; Phases C–D require separate authorization.
- Stop conditions: the design needs a wire-contract, claims or TTL change; it needs a rewrite of `ServiceJwtCache` or of the singleflight mechanism; it needs a new production dependency or a concurrency mechanism that does not pass the complexity gate; the audit shows the loop cannot be made safe without a redesign; a per-tenant consumer turns out to be in scope; a public API break exceeds what the Owner accepted; bootstrap-rotation handling would be required (SJA-04).

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-18 | Project Control Session (coordinating assistant) | Registered as Proposed / Not Authorized. Loaded cognition and governance context; inspected `Idevance/infra` `main` @ `e57c3530`; read back PR #75 merge state and CI; ran the existing `digua_common_jwt` tests (29 passed, 0 failed, 1 ignored). No code, PR or release action; SJA-02 not started. | this file; infra PR #75; CI runs `50097365923`, `50097365921`, `50097365880`, `50097365874`, `50097365877` (PR head) |
| 2026-12-18 | Owner | Authorized Phases A–B ("go" endorsing the coordinator's recommendation); Phases C–D remain Not Authorized | Project Control Session record; status log in this file |
| 2026-12-18 | Project Control Session | Phase A executed: re-pinned infra `main` (no drift at `e57c3530`); built and ran the 9-test executable harness A1–A9 outside the repository (public API only, raw-TCP mock origin) — 9 passed / 0 failed across 4 consecutive rounds; verdicts recorded for O-1…O-9 (all confirmed, O-1 stronger than predicted) and new findings N-1 (dropped sender silently stalls renewals + hot spin) and N-2 (zero-skew unguarded back-to-back minting); token-service load quantified (≈2 background mints/hour in scope); OD-1…OD-8 recommendations drafted | [Phase A audit report](../../result/DEV-TASK-069/SJA02-PHASE-A-AUDIT-2026-12-18.md); [result index](../../result/DEV-TASK-069/README.md) |
| 2026-12-18 | Project Control Session | Phase B delivered: design spec created in `Idevance/infra` (spec-before-code rule) on the task branch; records the selected minimal-change design, the OD-1…OD-8 resolutions (including the OD-3 deviation rationale) and the test plan mapped to T-1…T-10 | infra commit `e3d5cbf2` — `docs/superpowers/specs/2026-12-18-service-jwt-background-renewal-design.md` (Chinese, per repo rules) |
| 2026-12-18 | Project Control Session | Phase C implemented on branch `feat/sja-02-service-jwt-background-renewal` (base `main@e57c3530`): library fixes (N-1 exit-on-closure, JoinHandle return, zero-skew 1 s floor, single-start guard, OD-7/OD-8 logging) in `libs/common-jwt/src/service_jwt.rs`; wiring helpers + `main.rs` calls in both services; `iam-service` shutdown comment corrected (OD-2). 11 new in-crate loop tests (T-2…T-10) + 2 service T-1 wiring tests | infra commit `aea1049542cb978b4211813a91e896dd6490bba1` |
| 2026-12-18 | Project Control Session | Local validation at `aea10495`: `cargo test -p digua_common_jwt` **40 passed / 0 failed ×4 consecutive rounds** (was 29; +11 loop tests; existing SJA-01 suites unchanged); `cargo test -p iam_service --lib` 37 passed (incl. T-1); `cargo test -p notification_service --lib` 30 passed (incl. T-1); `cargo fmt --check --all` clean; `cargo clippy --workspace --all-targets -- -D warnings` clean; `cargo check -p iam_service -p notification_service` clean | local run logs, this record |
| 2026-12-18 | Project Control Session | Phase D dispatched per Owner instruction 「好的，请执行」: review request [DEV-REVIEW-069](../reviews/DEV-REVIEW-069-dev-task-069-sja-02-independent-review-request-2026-12-18.md) archived (dev-ai-om `58e4a17`) and an independent dispatched session (fresh context, not the implementation author) executed the exact-head review | DEV-REVIEW-069 request; dispatch record in this file |
| 2026-12-18 | Independent reviewer (dispatched session) | Exact-head review at `aea10495` per the request: baseline check passed (clean tree, 6-file diff); criteria A–L all **PASS**; local verification reproduced (40/0/1, 37, 30, fmt, clippy -D warnings, cargo check all green); CI 5/5 SUCCESS confirmed with headSha cross-check; independent concurrency re-derivation found no spin path and no guard bypass; **verdict PASS** — no P0/P1/P2, two P3 notes (F-01 tid-assertion strength, F-02 real-time test margins as documented trade-off); read-only respected, no PR action | [DEV-REVIEW-069 result](../reviews/DEV-REVIEW-069-dev-task-069-sja-02-independent-review-result-2026-12-18.md) |
| 2026-12-18 | GitHub Actions | Exact-head CI on PR #76 head `aea1049542cb978b4211813a91e896dd6490bba1`: **all 5 PR workflows SUCCESS** — Public Release `50194235936` (fmt --check --all, clippy --workspace --all-targets -D warnings, workspace lib tests), Logic Tests (no infra) `50194235989` (incl. the per-package `digua_common_jwt` integration suite with the new loop tests via in-crate `#[cfg(test)]`), Database Dialect Matrix `50194236151`, Core Rust Crate Tests `50194236175`, OpenAPI Generation Validation `50194236199` | `gh run list` / `gh run watch --exit-status` read-back, 2026-12-18; independently re-confirmed by the DEV-REVIEW-069 reviewer with headSha cross-check |
| 2026-12-18 | Project Control Session | Submitted for review: Draft [PR #76](https://github.com/Idevance/infra/pull/76) opened (head `aea10495`, DRAFT); the five PR workflows started on the exact head; In Progress → **In Review**. Independent review, Owner disposition, merge and release remain separate gates | PR #76; CI runs `50194236175`, `50194236199`, `50194235936`, `50194235989`, `50194236151` — all SUCCESS |
| 2026-12-18 | Owner / Project Control Session | Owner disposition and closure: accepted F-01/F-02 as non-blocking P3 notes; accepted DEV-TASK-069 as **Completed**; PR #76 moved Draft → Ready and squash-merged using `expected_head_sha=aea1049542cb978b4211813a91e896dd6490bba1`. No release, publication, version bump or deployment. | DEV-REVIEW-069 PASS; PR #76 merge commit `879a267c781fff4a4c4678f64ff36c8047c5b8f1`; five exact-head CI workflows SUCCESS |

## 11. Status log

Append-only.

- 2026-12-18: Created as **Proposed / Not Authorized**. Source: the Owner's SJA-02 problem list and SJA-01 merge facts, given in the Project Control Session on 2026-12-18. Registration is not dispatch authorization; SJA-02 is not started.
- 2026-12-18: Proposed / Not Authorized → **In Progress / Authorized (Phases A–B only)**. Owner instruction "go" endorsed the coordinator's recommendation to authorize the Phase A audit and the Phase B design first; Phase C (implementation) and Phase D (validation/review) require separate authorization.
- 2026-12-18: Authorized (Phases A–B) → **Authorized (Phases A–C)**. Owner instruction 「按照你的推荐进行修复」 adopted the Phase A §5 recommendations as the OD-1…OD-8 decisions (one recorded deviation: OD-3 takes an in-library single-start guard to satisfy T-10) and authorized Phase B design + Phase C implementation on a Draft PR in `Idevance/infra`. Phase D independent review, Owner acceptance, PR merge and release remain separate gates.
- 2026-12-18: In Progress / Authorized (Phases A–C) → **In Review / Authorized (Phases A–C)**. Phase B spec (infra `e3d5cbf2`) and Phase C implementation (infra `aea10495`) delivered; local validation green; deliverable submitted as Draft [PR #76](https://github.com/Idevance/infra/pull/76). Awaiting independent exact-head review and Owner disposition; PR merge, release and deployment remain unauthorized.
- 2026-12-18: Independent exact-head review delivered: **PASS** ([DEV-REVIEW-069 result](../reviews/DEV-REVIEW-069-dev-task-069-sja-02-independent-review-result-2026-12-18.md)) — criteria A–L all pass, no P0/P1/P2 findings; Owner accepted F-01/F-02 as non-blocking P3 notes.
- 2026-12-18: **In Review → Completed** — Owner accepted the Task; PR #76 was marked Ready and squash-merged at `879a267c781fff4a4c4678f64ff36c8047c5b8f1` from exact reviewed head `aea1049542cb978b4211813a91e896dd6490bba1`; all five exact-head CI workflows were SUCCESS. Release/version bump/publication/deployment were not authorized.

## 12. Completion / closure

**Completed — Owner acceptance recorded 2026-12-18.** All §7 acceptance criteria are checked with evidence above. DEV-REVIEW-069 returned PASS at exact head `aea1049542cb978b4211813a91e896dd6490bba1`; Owner accepted F-01/F-02 as non-blocking P3 notes. PR #76 is squash-merged as `879a267c781fff4a4c4678f64ff36c8047c5b8f1`. The `digua_common_jwt` 2.0.0 Major release gate remains active; no version bump, tag, publication or deployment occurred.
