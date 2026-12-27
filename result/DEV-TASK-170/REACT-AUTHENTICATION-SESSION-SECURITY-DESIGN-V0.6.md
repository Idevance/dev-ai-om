# DEV-TASK-170 — React Authentication & Session Security Design

**Version:** V0.6 (Round 4 V4 design remediation successor of V0.5; V0.1–V0.5 retained unchanged)
**Status:** Design candidate — frozen in the Round 4 V4 candidate snapshot. `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`: the Issue #60 handoff comment for this candidate does not exist at freeze time and is not claimed as verified anywhere in this snapshot; publication, retrieval and verification are post-freeze steps recorded in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` (separate post-handoff commit). Not accepted; no gate closed; Connected Authentication remains **BLOCKED**.
**Task:** [DEV-TASK-170 / Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Design target:** `Idevance/frontend` (React; `1943af3de255cc8d052484d6cfa2ec4a38880a7e` — README-only bootstrap)
**Reference (evidence only):** `Idevance/ai-pm-frontend` @ `0d314bfbf97491f30b6f740fa915785c638d4109`
**Authoritative backend source:** `Idevance/infra` @ `2f5057a6304d24be6f190429f03da6c644a07299`
**Date:** 2026-12-27
**Companions:** [IAM API Contract Evidence Matrix V1.3](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) · [Security Risks and Decisions Register V1.3](SECURITY-RISKS-AND-DECISIONS-REGISTER.md) · [React Authentication Implementation Plan V1.3](REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md) · [Remediation Mapping V0.8](REMEDIATION-MAPPING-V0.8.md) · [Independent Targeted Review Brief V3.3](INDEPENDENT-TARGETED-REVIEW-BRIEF.md)

---

## 0. Revision history and V0.6 change summary

V0.6 is a successor design candidate built through successive review and remediation rounds. It is **not merely a correction to V0.2**. Each historical revision remains a distinct artifact; this section summarizes lineage without rewriting prior outcomes.

| Revision | Role and review history | Material change introduced |
|---|---|---|
| **V0.1** | Original design baseline. | Initial React authentication/session model and proposed integration boundary. |
| **V0.2** | First consolidated design candidate; submitted for independent review and rejected for rework. | Consolidated the initial token/session, refresh, logout, recovery and React integration proposal. The rejected review outcome remains historical. |
| **V0.3** | First remediation successor to V0.2. | Reworked refresh concurrency/failure analysis, logout credential lifecycle, JSON-versus-Cookie contract separation, and Forgot/Reset scope against the identified review findings. |
| **V0.4** | Subsequent remediation candidate (Round 2); retained as historical. | Continued remediation of the V0.3 design and its review findings; it is not the current candidate. |
| **V0.5** | Round 3/V3-era design successor; retained as historical (superseded by V0.6). | Carries the consolidated V0.3/V0.4 design work forward; adds refreshed V1.2 evidence alignment, corrected logout-result semantics, explicit environment boundaries, and the complete production-Pilot prerequisite statement. |
| **V0.6** | Current design successor (Round 4 V4 remediation of review findings F-01…F-04). | F-02: G-01 transactional-refresh wording corrected — database transaction scope covers consume+persist commit only; response delivery is not transactional and may be lost after commit, with G-02 idempotency governing retry/recovery. F-03: explicit logout combined-failure scenario added (in-transaction refresh succeeds, then Logout fails/times out/loses response → newly issued refresh credential may remain valid server-side). F-04: Cookie-mode logout result contract replaced — four independent facts (cookie-clearing response received; refresh-credential revocation confirmed; global refresh credential state confirmed; current Access JWT invalidation confirmed) instead of a single `revoked`. F-01 (WP-12/B-07 dependency) is corrected in Plan V1.3 / Register V1.3, cross-referenced from §10. |

The V0.1–V0.5 design files and their review outcomes are historical evidence and remain unchanged. V0.6 preserves the existing architecture and decision status; Round 4 does not authorize implementation, close security gates, or accept the design.

### Review and remediation round history (distinct items)

The design revision lineage above is distinct from the review/remediation round history. Both must not be conflated:

1. **Original design** — V0.1, commit `8ef4fd71e690bb6157f9d3315bb9d76a6260f7b6` on `docs/dev-task-170-auth-session-design`.
2. **Previously rejected candidates** — V0.2 candidate `9da30898ec9946d84fc336c4f40c6615e099edaf` was rejected by the first independent targeted review (verdict `REJECTED — REWORK AND RESUBMIT`, recorded in Issue #60). The V0.3 candidate `90c4fec96478fa9bb07cfe1118ad8889ff54379c` and V0.4 candidate `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808` were successive remediation candidates whose review findings (R2-01…03, R3-01…04) drove the next rounds; all are superseded historical artifacts.
3. **V0.4 remediation** — the Round 2 candidate `aaf7a5f8…` (design V0.4, mapping V0.4) remediating R2-01 logout semantics, R2-02 B-03 gate consistency and R3-03-class refresh error accuracy findings.
4. **V0.5 candidate (historical)** — the Round 3 candidate `387637bd7a3523fc6aabfd1d707fa16d53efc559` remediating R3-01…04, followed by handoff/index child `99086fede7eb60c95936ef097754864d9cfd683f` (pins metadata only). This commit is the **historical V0.5 candidate**. Commit `45f0ff509c692da945561233a5968e575fc99393` is its **ancestor by two commits and is NOT the V0.5 candidate** — the Round 3 handoff child briefly mislabeled it as such, corrected by [REMEDIATION-REPORT-ROUND-3-CORRECTION.md](REMEDIATION-REPORT-ROUND-3-CORRECTION.md).
5. **Round 3 independent review and rejection** — the independent review of the Round 3 candidate `387637bd…` rejected it (provenance mislabeling of `45f0ff…` inside the Round 3 handoff child, B-03 single-tab Pilot terminology, and an incomplete version-history description). The verdict was delivered through the task dispatch channel (Issue #60 orchestration); no standalone review-report commit exists in this repository — the observable repository evidence is the Round 4 remediation commit series that directly follows the Round 3 handoff child and addresses exactly those defects.
6. **Round 4 remediation attempts** — the Round 4 commit series on `docs/dev-task-170-auth-session-remediation` produced candidate `a6f63c56648c867dfab0094a0d792157c32f6d9f` (parent `d18d7f916359153f7a5481c3771ea9573d6e9f0a`, branch tip `f45545c573748e7c58336330254d4ff92c7e40d8`). That candidate is **withdrawn**: its frozen snapshot still contained placeholder snapshot values and a pending-validation final status, and its claimed final validation existed only in later handoff-child commits outside the snapshot. Its `READY_FOR_INDEPENDENT_REVIEW` declaration is withdrawn and must not be reused.
7. **Round 4 V2 candidate (superseded)** — `d8014644c44c4cf2cb947378c5bf987941a426dc` frozen on branch `docs/dev-task-170-auth-session-r4-recandidate` (parent `f45545c5…`), attested by child commit `c447f770f609461b497523755a4de3dae13eca5c` with handoff comment `8109122546`. Superseded after the evidence-ordering defect: its frozen R4-03 report claimed the Issue #60 handoff "PASS (verified after delivery)" although the handoff comment was published after the candidate and attestation. All V2 commits remain immutable historical records.
8. **Round 4 V3 candidate (evidence-verified, superseded by V4)** — frozen on branch `docs/dev-task-170-auth-session-r4-v3` (parent `c447f770…`, the preserved V2 chain tip) under the corrected evidence-ordering procedure: candidate freeze → snapshot verification → Issue #60 handoff publication → handoff retrieval/verification → post-handoff attestation. V3 (`d08b4479…`, attestation `d746925a…`, handoff comment `8109508581`) was SHA-256-verified 27/27 (evidence commit `fddf2e71…`) and is superseded as a review target by the V4 design remediation; all V3 commits and records remain immutable history.
9. **Round 4 V4 design remediation (current)** — a new independent design review of the V3-era documents produced findings F-01…F-04 (WP-12/B-07 dependency, G-01 atomicity wording, logout combined-failure scenario, Cookie logout result semantics), delivered via the task dispatch channel. V4 remediates them in Design V0.6 (this file), Matrix V1.3, Register V1.3, Plan V1.3, Brief V3.3 and Mapping V0.8, and freezes a new immutable candidate on branch `docs/dev-task-170-auth-session-r4-v4` under the same corrected evidence-ordering procedure. This frozen snapshot claims `POST_FREEZE_HANDOFF_VERIFICATION_PENDING` for its own handoff; the exact V4 candidate commit SHA is recorded only in the post-freeze snapshot-verification results (identified in the handoff) and in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` — never inside the snapshot itself.

### Review-finding coverage (updated through V0.6)

| Review finding | Earlier weakness / review concern | Successor design treatment |
|---|---|---|
| **REV-170-01** Refresh concurrency & failure recovery | Incomplete analysis of non-transactional refresh, ambiguous post-dispatch outcomes, duplicate-tab behavior and logout/refresh races. | §4 analyzes the real backend sequence, scenario matrix, retry prohibition, backend capability gaps and Web Locks boundary. |
| **REV-170-02** Logout credential lifecycle | Temporary revocation credentials and refresh/logout ordering were underspecified. | §5 defines the private one-shot LogoutTransaction, mutual exclusion, cleanup, result semantics and server-side race disclosure. |
| **REV-170-03** JSON vs Cookie refresh contracts | The original adapter abstraction conflated incompatible refresh mechanisms. | §6 defines independent current JSON and future Cookie contracts. |
| **REV-170-04** Forgot / Reset scope | Reset API existence was conflated with a usable recovery journey. | §7 separates API existence, mail delivery, page launch safety and B-04 closure evidence. |
| **V-02 / V-09 / V-11 / runtime** | Re-checks and evidence-class distinctions were required. | Matrix V1.3 records source, test, config, artifact, runtime and unknown evidence separately, including the per-tenant username uniqueness correction. |
| **R3-03 / R3-04** | Logout response semantics and the B-03 environment boundary required precision. | §5 records the structured logout result; §10.1 separates local testing, controlled internal evaluation and Production Pilot prerequisites. |

---

## 1. Executive decision

The React frontend authenticates against the existing IAM via the same-origin `/gw` api-gateway using the **JSON Refresh contract only** — the sole contract the backend currently supports. Cookie Refresh remains a **future backend capability** and is designed as a separate contract, not assumed.

**Technical implementation boundary with today's backend (not a production safety approval):**

- The **single-tab, memory-only client algorithm is technically implementable** against the current JSON Refresh contract: access and refresh tokens stay in memory; reload/tab close requires re-login; no cross-tab token sharing; refresh failure/ambiguity requires re-login. This describes client algorithm feasibility only. It does **not** establish that the current backend makes Logout safe against concurrent Refresh, provides reliable expired-access Logout, or supplies typed refresh failures. It is not sufficient authorization for a production Pilot. Local development/testing and tightly controlled non-production internal evaluation have separate restrictions in §10.1; production Pilot requires G-04/G-05/G-07 backend support and independent verification.
- **Persistent sessions, cross-tab shared sessions, duplicate-tab recovery, network-loss-safe refresh recovery, and server-side logout/refresh concurrency guarantees are NOT achievable with current backend behavior.** They require backend changes enumerated in §4.5 G-01…G-09. In particular, client-side sequencing cannot replace G-04 fencing or G-05 refresh-authenticated Logout. The frontend must not fabricate these guarantees.
- **Connected Authentication remains BLOCKED** by B-01…B-08. Owner decisions `OD-AUTH-01…05` remain pending and are not decided here.

---

## 2. Evidence baseline

Authoritative evidence is in the [Matrix V1.3](IAM-API-CONTRACT-EVIDENCE-MATRIX.md). Classes are kept distinct: `SOURCE` (pinned code), `TEST`, `CONFIG` (deployment files), `ARTIFACT` (published tarball), `RUNTIME` (black-box HTTP observed 2026-12-27 08:31–08:32 CST on 10.1.1.20), `UNKNOWN`.

Key verified facts used by this design:

1. **JSON-only refresh:** `POST /v1/iam/auth/refresh` reads JSON `{ refresh_token }`; no cookie read/write, no CORS/OPTIONS/Origin/CSRF code in iam-service or gateway; runtime OPTIONS = 405, cookie-only refresh = 422 missing field `refresh_token`. Zero `set-cookie|httponly|samesite|csrf|xsrf|access-control` matches in both services (only unused `tower-http` cors feature in workspace Cargo).
2. **Refresh sequence is non-transactional:** SELECT token → revoked? replay-revoke-all → expiry check → atomic UPDATE consume (`revoked=FALSE→TRUE`) → SELECT user → SELECT roles/permissions → external token-service JWT mint → INSERT new refresh token (30 days) → response. Any service-level IAM refresh error reaching the handler is mapped to `401 token expired`; request extraction / malformed JSON / missing required fields can be rejected before the handler, including `422`.
3. **Replay semantics:** reuse of a consumed/revoked token, or losing the consume race (`affected=0`), calls `revoke_all_user_sessions_and_stamp(user_id)` → revokes **all** active refresh tokens of the user (no session family) and stamps `perm_epoch`.
4. **Logout:** requires currently valid access token (expired → `401` before handler, no revocation). Handler revokes **all** user refresh tokens then best-effort Redis-blacks the caller `jti`. DB failure → `500`; Redis blacklist failure is swallowed (access token survives ≤15 min).
5. **Change password / reset password:** revoke all refresh tokens + stamp `perm_epoch`; gateway rejects old access tokens (fail-closed 503 on Redis error). Reset token: only from Forgot Password email, 30 min TTL, single-use conditional consume, non-transactional across consume/update/revoke.
6. **Forgot password:** unknown/disabled → `204`; existing active with mail unconfigured → `500 IAM_EXT_9201`; delivery failure → `502 IAM_EXT_9202`. Documented deployment has no SMTP env/config mount/public base URL (default `http://127.0.0.1:8848`).
7. **Tenant model (corrected):** IAM tenant `BIGINT` id, seeded id=1 slug `default`; `iam_users.username` unique **per tenant** `(tenant_id, username)`; login resolves tenant by `tenant_slug` (default `default`); JWT `tid` = tenant id, `ct` true only tenant 1 + `platform_admin`. ai-pm mirrors `tid` string 1:1 to `core.tenant` UUID (`provider='lmms'`, `external_key=tid`); Project/Team/Product/ProductMember/ProductProjectLink rows all carry tenant-scoped `tenant_id` UUID; Product membership explicit, not inherited from Team; no tenant switch within session.
8. **SDK `iam-services@1.10.1`:** tarball SHA-1/SHA-512 verified against registry metadata; README/types/dist comment claims IAM refresh **does not rotate** — contradicted by backend; package `UNLICENSED`, unscoped name, registry HTTP, lockfile lacks integrity, registry `gitHead c8299d17…` points to an infra commit whose package.json is version `0.1.0` and whose tree lacks `tokens.ts` present in the tarball → build provenance UNKNOWN. Must not follow the SDK's non-rotation note; dependency remains gated.
9. **Runtime vs config:** runtime at 8092 serves a Vue/Pinia build over plain HTTP nginx with no security headers/CSP/Referrer-Policy; gateway 3000 reachable directly; OPTIONS 405/no CORS; JSON-only refresh; `401` message confirms `?token=` support. Container digests/env/SMTP/exact deployed commits are UNKNOWN (SSH denied). Deployment docs themselves disagree (`520c7f7` vs `9211a61` for frontend; `f7343c5` vs `2f5057a` for IAM/gateway — see Matrix §7).
10. **React repo:** README-only; App Shell contract from DEV-TASK-169 remains dependency (B-05).

---

## 3. Session model summary

| Credential | Current backend mode (JSON) | Future Cookie mode (not available) |
|---|---|---|
| Access token (JWT 15 min default) | JavaScript memory inside SessionService closure only; never React context/state/DOM/storage/URL/logs | Same (memory only) |
| Refresh token (opaque, 30-day sliding) | Returned in JSON body; browser must hold it in JS if created. **V1 safe baseline: memory only, single tab.** No `localStorage`. `sessionStorage`/shared storage only under explicit Owner decision with residual risk (see §4.6/OD-AUTH-01); persistent cross-tab cannot be made safe without backend gaps closed | Never visible to JS: HttpOnly+Secure+SameSite cookie set/rotated/cleared by server; JS uses `credentials: include` + CSRF |
| User profile | Identity from `/iam/users/me`; `roles`/`permissions` display hints from last login/refresh `UserInfo`; never authorization | Same |
| Logout | Server revokes all user sessions; requires valid access token; exact behavior §5 | Server clears cookie + revokes session; exact behavior §6.3 |

**No security claim is made for any browser-readable persistent refresh token.** The only fully compliant target is future Cookie Refresh (B-01 + B-02 TLS), or a backend rotation-grace/family design if Owner chooses a non-cookie persistent path.

---

## 4. REV-170-01 — Refresh lifecycle redesign (against real backend behavior)

### 4.1 Backend sequence (SOURCE; non-transactional)

`S1` find row by `sha256(token)`; `S2` if revoked → `revoke_all_user_sessions_and_stamp(user_id)` → `401`; `S3` if expired → `401`; `S4` `UPDATE ... SET revoked=TRUE WHERE id=? AND revoked=FALSE`; `affected=0` → replay revoke-all → `401`; `S5` load user by id (missing/disabled → `401`, old already consumed); `S6` load roles/permissions (error → `401`, old consumed); `S7` token-service JWT mint (error → `401`, old consumed); `S8` insert new refresh token (error → `401`, old consumed; JWT may exist minted but unreturned); `S9` return `LoginResponse`. **No transaction, no idempotency key, no family id, no grace window, no fencing against logout/password changes.**

### 4.2 Required scenario analysis

Notation: `R_n` refresh token, `A_n` access token; "re-login" = user enters credentials and obtains a fresh login session; "uncertain" = outcome at server unknowable to client.

| Scenario | Server behavior | Client-observable | May retry old `R_n`? | New state / required action | Backend gap? |
|---|---|---|---|---|---|
| **S-A Two tabs refresh simultaneously** | Both may pass `S1/S3`; one `S4` affected=1, other affected=0 → loser calls revoke-all. Depending on ordering between loser's revoke-all and winner's `S8` insert, winner's `R_{n+1}` is revoked or survives orphaned; `perm_epoch` stamped invalidating old access tokens. Other devices' sessions revoked too. | One `200`, one `401` (or both `401`); unpredictable survival; other devices logged out. | **Never.** Winner's old `R_n` is consumed; loser's old `R_n` is consumed; any further use triggers replay revoke-all. | Even if one tab receives `200`, cross-tab state is inconsistent; global revocation occurred. Require **all tabs re-login**; do not auto-recover; do not share tokens across tabs in V1 (see §4.5). | **Yes:** no idempotency/grace; concurrent same-token requests destroy sessions. |
| **S-B Duplicate tab shares initial `sessionStorage`** | Browser copies `sessionStorage` on `window.open`/duplicate tab → tabs A/B both hold `R_n` (and `A_n`). First tab to refresh consumes `R_n`, stores `R_{n+1}` in its own tab storage only. Second tab later refreshes with copied `R_n` → revoked → replay revoke-all including `R_{n+1}`. | Both tabs eventually `401`; all user sessions revoked; deterministic logout on second tab's refresh. | **Never.** | `sessionStorage` copied tokens MUST be treated as invalid/untrusted; Web Locks cannot sync the new token across per-tab storages. V1 conclusion: do not use `sessionStorage` for shared-session expectation; memory-only per-tab sessions or require re-login when duplicate detected (cannot reliably detect) → **duplicate-tab safety is not achievable with current backend + per-tab storage**; requires cookie mode or backend grace/family + shared storage decision. | **Yes** for any persistent/copied storage. |
| **S-C Web Locks serialize but cannot sync new token** | Tab A acquires lock, refreshes `R_n→R_{n+1}` (stored only in A's memory/sessionStorage), releases lock. Tab B acquires lock, reads its own unchanged `R_n`, refreshes → replay reverts to S-B outcome. | Tab B `401` + revoke-all. | **Never.** | Web Locks only serializes callers; **cannot** propagate a token in another tab's private storage. With JSON mode + memory/sessionStorage: serializing worsens determinism (guarantees replay). With Cookie mode + shared cookie jar: serialization is meaningful because next request automatically carries current cookie (§6.3). | **Yes** for JSON per-tab storage. |
| **S-D Refresh request timeout** | Client aborts/times out; server may not have received, may be between S4 and S8, or may have completed S8 but response delayed/lost. | Client sees timeout/AbortError; holds `R_n` only. Unknown whether `R_n` consumed and whether `R_{n+1}` exists active. | **No — forbidden.** Retrying `R_n` when server consumed it triggers replay revoke-all; if server didn't receive it, retry would succeed but client cannot know. Safety requires not risking global revocation. | Transition to `refreshing_uncertain` → public state signed-out/`reauth_required`; clear UI/caches; **require re-login**. If an unexpired access token still exists (proactive refresh case), optionally attempt one logout with it to revoke any orphan successor; otherwise mark revocation unconfirmed. Never loop refresh. | **Yes:** no idempotency/grace/lookup-by-client-id. |
| **S-E Server consumed old, response lost** | S4 succeeded, S5–S8 may succeed; `R_{n+1}` active server-side; client never received it (only holds consumed `R_n`). | Network error/timeout or connection reset; same as S-D. | **No.** Reuse of consumed `R_n` triggers revoke-all (which would revoke `R_{n+1}` and every other device). | Same as S-D: `refreshing_uncertain`; require re-login; do not retry. Orphan `R_{n+1}` remains active server-side until expiry (30 days) unless user re-login then performs logout-all (revokes all incl. orphan) or changes password; disclose residual and recommend logout/re-login flow or password change when security-relevant. | **Yes:** orphan active session + lost-response non-recoverability. |
| **S-F Server consumed old, later step fails** (user disabled, role query, JWT mint, insert failure) | Route maps service-level IAM errors to `401 token expired`; request extraction / malformed JSON / missing fields may fail before handler (including `422`); `R_n` revoked; no `R_{n+1}` issued (or unknown if failure after S8 return). Other devices' sessions untouched at this moment. | `401` plain text. | **No.** A retry with `R_n` hits S2 → revoke-all → logs out all other devices too. | Treat `401` as terminal `anonymous`; clear state; re-login required. Do not interpret `401` as "just expired, retry once". | **Yes:** overlapping failure classes + non-transactional partial state. |
| **S-G 5xx / network interruption / browser close** | Network interruption same as S-D/S-E (uncertain). Gateway/proxy 5xx may occur before or after upstream processing → uncertain. Browser close during in-flight refresh: server may complete and orphan `R_{n+1}`; on next launch, persisted `R_n` (if any) is potentially consumed. | Timeout/error, or tab dies silently. | **No** if any refresh request was dispatched and outcome unrecorded; **no automatic boot refresh** with a token that may have been in flight. | If persistent storage is ever used, write a durable `refresh_in_flight` journal marker (including tab id + token generation) **before** dispatch; on boot, a present marker means "outcome uncertain" → do **not** call refresh; discard token; require re-login. Memory-only tab death loses token anyway → anonymous. 5xx from gateway/IAM: if request was dispatched, treat as uncertain (not auto-retry). | **Yes:** no refresh idempotency; client journal only prevents known harm. |
| **S-H Web Locks unavailable** | Behavior falls back to whatever coordination exists; without lock two contexts can race as S-A. Also Web Locks require **secure context**: unavailable on the current plaintext HTTP deployment (`http://10.1.1.20`), and on browsers/contexts without `navigator.locks`. | Concurrent calls possible; no serialization; no token sync. | **Never** on ambiguity; without lock, concurrency risk increases → must not enable cross-tab shared token mode. | Feature-detect `navigator.locks` + `window.isSecureContext`; if unavailable: **disallow** shared-storage/cookie multi-tab auto-refresh (or restrict to single-tab memory session where only one request can be in flight). No lock polyfill via `localStorage` timestamps is claimed safe (race/lease failure). Do not depend on Web Locks as primary safety; backend gaps remain. | **Yes** (environment currently HTTP). |
| **S-I Logout and refresh happen together** | Both can interleave server-side: refresh consumes `R_n`, logout `UPDATE ... WHERE revoked=FALSE` runs (sees no active rows or revokes others), then refresh `S8` inserts `R_{n+1}` **after** logout revocation → orphan active session survives a `204` logout. Same race applies to change-password/reset revoke-all. Client A1 may be blacklisted; A2 (if returned) valid depending on `perm_epoch` ordering. | Logout `204` and refresh `200` both possible; or `401`s; server state may contain active token client was told was revoked. | **Never** after logout requested. | Client: logout takes exclusive coordinator priority; mark epoch logged-out immediately; any in-flight refresh result is quarantined (used only inside logout transaction if needed, never installed); no new refresh allowed once logout requested; after logout completes discard all temp credentials. Cross-tab broadcast `session-ended`; other tabs drop in-flight results and do not store. **Client cannot eliminate server race** — declare backend gap. | **Yes:** no fencing/transaction between refresh insert and logout/revoke-all. |

### 4.3 Retry policy (explicit)

| Outcome of a refresh attempt | Server state known? | Automatic retry with same `R_n` | Automatic retry with new token | Transition |
|---|---|---|---|---|
| `200` valid `LoginResponse` (new non-empty refresh ≠ old, `token_type=Bearer`, `1 ≤ expires_in ≤ 3600`, user id/username) | Consumed `R_n`, `R_{n+1}` active | No | N/A (use `R_{n+1}`) | `authenticated` (install atomically before resolving waiters) |
| `401` any body (`token expired`) | Terminal/unknown cause; may be expiry, replay, disabled, internal error after consume | **FORBIDDEN** | none issued | `anonymous` (clear; re-login required); show session-expired notice, no retry |
| `400`/`422`/other 4xx (malformed request, client bug) | Handler may not have consumed | **FORBIDDEN** (do not risk partial state) | none | `anonymous` / defect telemetry (redacted); re-login |
| `5xx`, network error, timeout, abort, connection reset after dispatch | Unknown / ambiguous (may have consumed and orphaned) | **FORBIDDEN** | none known | `refreshing_uncertain` → `reauth_required`; clear public state; re-login; optional logout-if-valid-access |
| Pre-dispatch failure proven before any bytes sent (e.g., offline detected prior to fetch and no request ever created) | Not consumed | **One** retry allowed only when client can prove no request was dispatched (e.g., offline event before dispatch); otherwise treat as ambiguous | — | `unavailable` (retry UI) |

**Hard rule:** once a refresh request with `R_n` has been dispatched and the outcome is not a validated `200`, `R_n` is **never** used again by this client, and no automatic refresh is attempted without an explicit user login. Old tokens are quarantined/dropped, not retried.

### 4.4 Client protocol (state machine additions)

- States: `authenticated` includes `refreshing` sub-state; add `refreshing_uncertain` (terminal for the attempt; UI shows "会话需要重新登录" while logout/recovery notice shown) and `reauth_required` (equivalent public outcome to `anonymous` with reason `session_uncertain`). See §9.
- Preconditions for refresh: only one refresh owner per tab; only when `authenticated` + not `signing_out`; if persistent storage ever approved, journal marker `refresh_in_flight` must be written before dispatch and removed only after validated `200` (or terminal cleanup).
- Response validation strict (no defaults); new refresh token required and different from presented; if identical → protocol violation → terminal anonymous.
- Request retry after refresh: only replay-safe requests (GET/HEAD/OPTIONS) or requests carrying server-supported idempotency key; max 1 replay; second 401 terminates session. Unsafe requests return `session_expired` to caller rather than blind duplicate.
- `refreshing_uncertain` cleanup: clear access/profile/caches, increment epoch, broadcast `session-ended`, show re-login; never silently retry.
- Recovery after uncertain: require user re-login. If access token was still unexpired at time of uncertainty (rare), offer/attempt logout once with that access token to revoke orphan server state; otherwise mark revocation unconfirmed and recommend password change if user suspects compromise. No pretense of recovery.

### 4.5 Backend capability gaps (must be stated; backend work NOT authorized here)

| Gap | Missing capability | Why frontend cannot compensate | Needed for |
|---|---|---|---|
| G-01 | Transactional refresh — **database-transaction scope only**: consuming the old token (`UPDATE … SET revoked=TRUE`) and persisting the new token (`INSERT`) commit together or roll back together, so a failure before commit leaves the old token unconsumed. **The HTTP response is NOT part of any database transaction**: it is delivered after the commit and can be lost, time out, or never reach the client even though the commit succeeded. Post-commit response loss is therefore NOT an atomicity failure; it is a delivery ambiguity, and G-02 idempotency/rotation grace is the backend capability that makes a retry or recovery of that case safe. Client-side coordination (mutexes, request ordering, epochs, aborts) provides no server-side transaction guarantee and does not change this boundary. | Separate SQL statements today; failure after consume kills session and retry triggers revoke-all; response can be lost after a successful or failed write with no recovery path | Any trustworthy refresh |
| G-02 | Idempotent refresh / rotation grace: client sends idempotency key or server accepts recently-consumed token within grace returning same successor response; distinguishes lost-response retry from attacker replay | Lost response/timeout/crash indistinguishable to client | Reliable network-failure recovery |
| G-03 | Session family id; replay revokes only that family (not every session of user); optional absolute lifetime + max families | Current replay revokes all devices; one bug/race logs out everywhere | Multi-device safety |
| G-04 | Fencing/token generation: logout/change-password/reset must atomically invalidate refresh issuance so in-flight refresh cannot insert after revocation | No transaction/generation check; refresh insert can survive logout/revoke-all | Logout/password-change correctness |
| G-05 | Logout authenticated by refresh token (or idempotent logout supporting expired access) | Current logout requires valid access token; expired access → 401 no revocation | Reliable logout without refresh-then-logout hack |
| G-06 | HttpOnly cookie refresh + CSRF/Origin/CORS | Backend has no cookie/CORS/Origin/CSRF (§6.3) | Target credential model |
| G-07 | Distinct refresh error codes (expired/revoked/disabled/internal/rate-limited) | Route collapses all to `401 token expired`; client cannot distinguish retryable vs terminal | Correct error UX/retry decisions |
| G-08 | TTL config honored / absolute cap / pruning / max active sessions | Hard-coded 30-day sliding, config ignored, no cleanup found | Session governance |
| G-09 | Forgot-password uniformity + SMTP + public base URL | Enumeration when mail fails; no token acquisition otherwise | Password recovery (REV-170-04) |

### 4.6 Web Locks capability boundary (explicit)

- Only available in **secure contexts** (HTTPS or localhost) and supporting browsers (e.g., Chrome/Edge ≥69, Firefox ≥96, Safari ≥15.4); **current deployment is plain HTTP on LAN IP → `navigator.locks` is unavailable**. Must feature-detect (`window.isSecureContext && navigator.locks`).
- Same-origin cooperating contexts only; not across origins, browser profiles, or devices; lock released on tab close/crash; not durable.
- Serializes code that voluntarily takes the lock; does not block requests from other code, older bundles, extensions or non-cooperating tabs.
- **Does not transfer tokens** between tabs, does not persist anything, does not make server requests atomic, does not survive ambiguous network results, cannot convert a consumed token into a new one.
- Therefore Web Locks is only an optional serialization aid in **Cookie mode on HTTPS** (where the shared cookie jar is the single token source), never a standalone solution for JSON mode, `sessionStorage`, ambiguous failures, or current HTTP deployment.

### 4.7 Cross-tab sharing decision (conclusion)

**No cross-tab token sharing in the safe baseline.** Each tab either holds its own memory-only login session (re-login per tab) or is anonymous; the only cross-tab signal is non-secret `session-ended`/logout notification over `BroadcastChannel`. Shared cross-tab auth state is **not allowed** under current JSON backend:
- `sessionStorage` copies produce duplicate-token replay (S-B);
- `localStorage` is forbidden (XSS + still loses on response loss; Web Locks + re-read could serialize but cannot solve S-D/E/G, and XSS exposure unacceptable);
- Cookie mode (future) is the designed path for shared cross-tab state because the browser cookie jar is shared and auto-updated, combined with Web Locks on HTTPS — still requires backend gaps G-01/G-02/G-04/G-06 closed.

**Experience consequences with current backend (honest):**

| Desired UX | Supported today without backend changes? | Requirement |
|---|---|---|
| Single tab, stay signed in while tab open; reload = signed out | **Yes** (memory-only session, no silent failure retry; ambiguous refresh → re-login) | Frontend only |
| Survive page reload | **No** without browser-readable storage risk (Owner OD-AUTH-01); not safely supportable across tabs | Owner decision + risk acceptance; or Cookie mode |
| Multiple tabs signed in & refreshing concurrently | **No** | Cookie mode + HTTPS + Web Locks, or backend G-01/G-02/G-03/G-06 |
| Recover automatically from refresh timeout/lost response | **No** | Backend G-01/G-02/G-03/G-07 |
| Guaranteed logout revocation under in-flight refresh | **No** | Backend G-04/G-05 |
| Fix Forgot/Reset end-to-end | **No** | Backend/deploy G-09 + B-04 |

---

## 5. Logout credential lifecycle — corrected semantics (R2-01)

### 5.1 Required invariants

1. **Immediate local sign-out:** synchronously enter `signing_out`, hide protected UI, clear public user/profile and user-scoped caches, increment the local epoch, and block new authenticated UI requests.
2. **Private one-shot transaction:** capture any available access/refresh credentials into a private `LogoutTransaction` before clearing public state. Never expose them through React context, props, DOM, storage, telemetry or logs. Dispose in `finally`.
3. **No local resurrection:** logout takes priority over refresh; late refresh results are quarantined and never installed or persisted.
4. **Separate server outcomes:** the result MUST distinguish refresh-credential revocation from access-token invalidation. HTTP 204 is not proof of all-device Access Token invalidation.
5. **No false device-wide claim:** the current IAM handler revokes active refresh-token rows for the user and attempts to blacklist only the current request's access-token `jti`. Redis blacklist failure is swallowed. Other devices' existing access JWTs are not individually blacklisted by this handler and may remain usable until natural expiry. The current access token may also remain usable if the Redis blacklist write fails.
6. **No `perm_epoch` guarantee:** the logout handler does not stamp `perm_epoch`; do not imply that it invalidates existing access JWTs through an epoch change.

Authoritative source: `Idevance/infra` commit `2f5057a6304d24be6f190429f03da6c644a07299`, `services/iam-service/src/service/auth_svc.rs:432-463` and `services/api-gateway/src/middleware/mod.rs:309-365`.

### 5.2 LogoutTransaction result model

The machine-readable result reports only the HTTP response and the operation the handler completed. It does not claim that the account has no remaining refresh credential or that all Access JWTs are invalidated.

```ts
type LogoutTransactionResult =
  | {
      kind: "logout_response_204";
      iamLogoutResponse: "http_204_received";
      refreshRowRevocationOperation: "completed";
      globalRefreshCredentialState: "unconfirmed";
      currentAccessJwtInvalidation: "unconfirmed";
      otherDeviceAccessJwtValidity: "may_remain_valid_until_expiry";
      reason: "iam_204";
    }
  | {
      kind: "logout_response_unconfirmed";
      iamLogoutResponse: "no_http_204_received";
      refreshRowRevocationOperation: "unconfirmed";
      globalRefreshCredentialState: "unconfirmed";
      currentAccessJwtInvalidation: "unconfirmed";
      otherDeviceAccessJwtValidity: "may_remain_valid_until_expiry";
      reason: "request_failed" | "access_rejected" | "refresh_failed" | "response_lost" | "no_credentials";
    };
```

Field semantics:
- `iamLogoutResponse: "http_204_received"` means only that the client received the IAM Logout operation HTTP 204.
- `refreshRowRevocationOperation: "completed"` records that the handler completed its refresh-row revocation operation. It does not prove the account has no refresh credential after that operation.
- `globalRefreshCredentialState: "unconfirmed"` remains mandatory after 204 because a concurrent Refresh may create and persist a successor credential after the revocation operation (G-04).
- `currentAccessJwtInvalidation: "unconfirmed"` because the current request JTI blacklist is best-effort and can fail silently.
- `otherDeviceAccessJwtValidity: "may_remain_valid_until_expiry"` because this handler does not invalidate other devices’ already-issued Access JWTs.
- `logout_response_unconfirmed` means the client did not receive 204. The server may nevertheless have processed the request; the client cannot confirm whether the row operation completed.

The five facts must remain distinct in code and UI: (1) HTTP 204 received; (2) refresh-row revocation operation performed/completed; (3) concurrent Refresh may create a successor; (4) Access JWT invalidation remains unconfirmed; and (5) other devices’ Access JWTs may remain valid until natural expiry.

### 5.3 Logout algorithm and case matrix

Algorithm:
1. Synchronously invalidate local auth epoch, hide protected UI, clear public identity/caches, and snapshot credentials into the private transaction.
2. Acquire the logout coordinator gate; prevent new refresh. Quarantine any in-flight refresh result.
3. If a non-expired access token is available, call `POST /gw/v1/iam/auth/logout` once with Bearer access token.
4. If access is absent/expired/rejected with 401 and refresh is available, perform at most one refresh inside the transaction (never install the result), then call logout once with the resulting access token. This is a client workaround; the current endpoint itself requires a valid access token.
5. Interpret the result strictly:
   - received 204 → `logout_response_204`; refresh-row operation completed; global refresh credential state and Access JWT invalidation remain `unconfirmed`;
   - non-204, network error, timeout, or lost response → `unconfirmed`;
   - never retry a dispatched refresh with the old refresh token.
6. Dispose all temporary credentials, keep the local session anonymous, broadcast a non-secret session-ended notice, and return the structured result.

| Case | Server fact / client action | Transaction result |
|---|---|---|
| Valid access; logout returns 204 | HTTP 204 received; refresh-row revocation operation completed; concurrent Refresh may create a successor; current Access JWT invalidation unconfirmed | `logout_response_204`; global refresh credential state `unconfirmed`; current and other-device Access JWT status as declared in §5.2 |
| Access expired; one refresh succeeds; logout returns 204 | New access used only inside transaction; HTTP 204 received; refresh-row operation completed; concurrent Refresh may create successor | `logout_response_204`; global refresh credential state and Access JWT invalidation remain `unconfirmed` |
| **F-03 — Access expired; in-transaction refresh succeeds; the subsequent Logout fails (500 / network error / timeout), or its response is lost** | The in-transaction refresh **created a new refresh credential server-side** and consumed the old one; the Logout request then failed or its response was lost, so no logout 204 was received and **no revocation is confirmed**. The client **discards** the newly issued refresh credential (never installed into state, per the transaction contract), but that credential **may remain VALID server-side until TTL expiry (~30 days)** — an orphan active credential invisible to the user. The client cannot revoke it: it no longer holds it, and G-05 refresh-authenticated Logout is unavailable on the current backend. Server-side uncertainty is therefore real and unbounded by client action | Observable client state: anonymous, zero stored credentials, protected UI hidden, session ended locally. Server-side: newly issued refresh credential **possibly ACTIVE**; global refresh credential state `unconfirmed`; current Access JWT invalidation `unconfirmed`. Recovery limitations: no client-side recovery exists; cleanup requires backend TTL/pruning (G-08) or a user-wide revocation event (password change/reset). **No successful global revocation is claimed without server-side evidence.** Required WP-06 regression tests: see Plan V1.3 WP-06 (F-03 additions) — result fields all `unconfirmed`; orphan-credential possibility explicitly surfaced; no retry of the discarded credential; dispose still runs |
| Current-device Redis blacklist write fails but IAM returns 204 | Handler swallows Redis failure; current access JWT may remain usable until expiry | `logout_response_204`; access invalidation `unconfirmed` |
| Another device has an existing access JWT | Handler does not blacklist that device's JTI; token may remain usable until natural expiry | `logout_response_204`; access invalidation `unconfirmed` |
| Access rejected; refresh absent or refresh fails | No successful logout response | `unconfirmed` |
| Logout returns 500 / network error / timeout | Refresh-row revocation not confirmed to client | `unconfirmed` |
| Logout 204 response is lost | Server may have revoked refresh rows; client cannot confirm receipt | `unconfirmed` |
| No credentials | Local sign-out only | `unconfirmed` |
| Logout concurrent with in-flight refresh | Late result never re-installs local session; backend race remains G-04 | Result follows received logout response; no claim of fencing |

### 5.4 UI copy and product semantics

Use copy that describes exactly what is known:
- On received 204: **“已在此设备退出登录。服务器已完成本次刷新凭据行撤销操作；并发刷新可能产生后继凭据，整体刷新凭据状态尚未确认；其他设备上已签发的访问令牌可能仍可使用，直至自然过期。”**
- On no confirmed 204: **“已在此设备退出登录；服务器是否已撤销刷新凭据尚未确认。请在网络恢复后重新登录并再次退出，或修改密码；已签发的访问令牌仍可能在过期前有效。”**
- Do not say “所有设备已退出”, “所有会话已立即失效”, or equivalent after 204.
- If product requires immediate all-device access-token invalidation, this is a backend requirement, not a frontend inference. Required backend capability: (a) atomic or reliable user-wide access-token invalidation; (b) defined `perm_epoch` or session-generation semantics checked by every protected request; (c) explicit fail-closed / degraded behavior when Redis is unavailable; and (d) tests proving that other devices' already-issued access tokens are rejected after logout.

### 5.5 Refresh ↔ Logout mutual exclusion and cleanup

- Same tab: logout increments epoch, blocks new refresh, and quarantines late results. A bounded wait/abort does not prove the server did not process a request.
- Cross tab: non-secret BroadcastChannel notification asks other tabs to clear local state; it cannot cancel requests already sent or invalidate remote access JWTs.
- Server race: current revoke-all refresh update is not fenced against a concurrent refresh inserting a successor afterwards (G-04). A 204 does not prove no successor survived that race.
- Temporary tokens are never logged or persisted; `dispose()` always runs; repeated clicks coalesce into one transaction.
- These client controls prevent local resurrection only. They do not create server-side access-token invalidation or refresh fencing.

## 6. REV-170-03 — Separate refresh contracts: JSON vs Cookie

**Rule:** there is no generic `refresh(refreshToken)` API contract. The two contracts below have different request shapes, credential ownership, CSRF/CORS requirements and failure models. Each is a distinct strategy type; a feature flag/config selects exactly one (currently only JSON is available).

### 6.1 `JsonRefreshStrategy` — CURRENT, VERIFIED, ONLY AVAILABLE CONTRACT

```ts
interface JsonRefreshStrategy {
  readonly mode: "json-body-v1";
  login(input: { username: string; password: string }): Promise<LoginResponse>;
  refresh(input: { refreshToken: string }): Promise<LoginResponse>; // explicit token in JSON body
  logout(input: { accessToken: string }): Promise<204>;                  // 204 response; row-revocation operation completed; global state unconfirmed
  me(accessToken: string): Promise<UserResponse>;
  changePassword(accessToken: string, input: { old_password: string; new_password: string }): Promise<void>;
}
```

- Exact wire: `POST /gw/v1/iam/auth/login` `{username,password}` → `{access_token,refresh_token,token_type:"Bearer",expires_in,user}`; `POST /gw/v1/iam/auth/refresh` `{refresh_token}` → same shape **with new refresh_token**; `POST /gw/v1/iam/auth/logout` Bearer only, no body → `204`; errors are plain text for service-level errors; IAM service-level refresh errors map to `401 token expired`, while request extraction / malformed JSON / missing required fields can be rejected before the handler (including `422`).
- Token ownership: caller (SessionService) holds refresh token; JS-readable; storage must follow §3 (memory-only baseline; no `localStorage`).
- Concurrency hazards: §4 (rotation, replay all-revoke, non-transactional, duplicate copies, ambiguous loss, logout race).
- **Explicit limitations:** no HttpOnly protection; no cross-tab sharing safe; no recovery from ambiguous refresh; logout requires valid access token.

### 6.2 `CookieRefreshStrategy` — FUTURE BACKEND CAPABILITY (NOT AVAILABLE; B-01)

This contract does not exist in current IAM/gateway (verified V-02). Defined only as the target interface and backend requirements so implementation does not pretend it exists.

```ts
interface CookieRefreshStrategy {
  readonly mode: "http-only-cookie-v1"; // NOT IMPLEMENTED IN IAM
  login(input: { username: string; password: string }): Promise<CookieLoginResult>;
  // Request carries NO refresh token; browser sends HttpOnly cookie; requires CSRF header.
  refresh(input: { csrfToken: string }): Promise<CookieRefreshResult>;
  // Request uses credentials:"include"; server rotates cookie via Set-Cookie; body has access_token, expires_in, user.
  logout(input: { csrfToken: string }): Promise<CookieLogoutResult>; // credentials:"include"; server clears cookie; see CookieLogoutResult below (F-04)
  getCsrfToken(): Promise<string>; // or readable companion cookie contract, defined by backend
  me(accessToken: string): Promise<UserResponse>;
  changePassword(accessToken: string, input: { old_password: string; new_password: string }): Promise<void>;
}
```

**Backend must add (all absent today):**
1. **Cookie issuance/rotation/clear:** `Set-Cookie` on login/refresh with `HttpOnly; Secure; SameSite=Strict` (same-origin SPA; `Lax` only with documented rationale); host-only cookie (no `Domain`); narrow `Path` (e.g., `/v1/iam/auth` or dedicated refresh path); `Max-Age` bounded; rotate every refresh; expire (`Max-Age=0`) on logout/replay/password change/reset/disabled account; clear on terminal `401` refresh response so browser drops stale cookie.
2. **Refresh endpoint cookie input:** `POST /v1/iam/auth/refresh` reads refresh token from cookie only, no body token (or rejects body token); returns access token in body + rotated cookie; never returns refresh token in body.
3. **Logout behavior:** cookie-authenticated logout (with CSRF) clears the cookie and revokes the cookie-bound server session; accessible even when the access token is expired; idempotent; if an access token is also present, the backend may require consistency. **F-04 — the logout RESULT must not collapse independent server-side facts into a single `revoked`.** The Cookie-mode logout returns a structured `CookieLogoutResult` distinguishing four independent facts:
   - `cookieClearResponseReceived` — whether the HTTP response that clears the cookie was actually received by the browser (a lost response means the client cannot confirm even the cookie clearing);
   - `refreshCredentialRevocationConfirmed` — whether the response confirms revocation of the cookie-bound refresh credential/row (only what the response explicitly states; a lost or generic response is `unconfirmed`);
   - `globalRefreshCredentialState` — `confirmed`/`unconfirmed`: whether the GLOBAL refresh credential state (all devices/families) is confirmed; without an explicit server guarantee this remains `unconfirmed` — a concurrent Refresh may create a successor (G-04 applies equally in cookie mode);
   - `currentAccessJwtInvalidation` — `confirmed`/`unconfirmed`: whether invalidation of the already-issued current Access JWT is confirmed; on the current IAM a logout does not stamp `perm_epoch` and blacklists only the presented JTI best-effort, so this is `unconfirmed` unless the future cookie-mode backend adds an explicit guarantee.
   Each fact is reported independently; UI copy may never aggregate them into one blanket `revoked`, and no fact may be upgraded beyond what the server response actually states. The JSON-mode `LogoutTransactionResult` (§5.2) already follows this model; the Cookie mode is now aligned with it.
4. **CSRF:** Origin/Referer allowlist validation plus anti-CSRF token (synchronizer/double-submit) required for login/refresh/logout; `SameSite` defense-in-depth only; token acquisition contract defined by backend.
5. **CORS:** same-origin recommended; if cross-origin, explicit allowlist with `Access-Control-Allow-Credentials: true`, exact `Vary: Origin`, no wildcard; preflight support.
6. **Backend gaps G-01/G-02/G-04 still apply:** cookie mode fixes JS exposure and cross-tab token sharing (shared jar), but not logout/refresh fencing or lost-response rotation unless G-01/G-02 closed; Web Locks on HTTPS + shared cookie jar mitigates same-origin concurrent tab refresh, yet lost Set-Cookie still causes old cookie replay → requires grace/idempotency.

### 6.3 Contract comparison

| Aspect | JSON (current) | Cookie (future) |
|---|---|---|
| Refresh token in JS | Yes (explicit input) | **No** (HttpOnly) |
| Transport | JSON body `{refresh_token}` | Cookie header + `credentials:"include"` |
| CSRF | Not ambient (Bearer header), same-origin only | Ambient → CSRF + Origin validation mandatory |
| CORS | Absent in backend; same-origin `/gw` required | Same-origin preferred; explicit allowlist if cross-origin |
| Logout | Bearer access only; all-device revocation | Cookie (+CSRF) authenticated; clears cookie; still needs G-04 racing fix |
| Cross-tab | Unsafe (replay/duplicate) | Shared jar enables safe sharing with Web Locks + HTTPS, subject to G-01/G-02 |
| Current status | **VERIFIED AVAILABLE** | **NOT IMPLEMENTED — B-01** |

---

## 7. REV-170-04 — Forgot Password / Reset Password scope

### 7.1 Scope matrix

| Dimension | Verified status | Evidence (Matrix §9) | Launch status before B-04 closes |
|---|---|---|---|
| Reset Password **API** | Exists in source: `POST /v1/iam/auth/reset-password` `{token,new_password 8–128}` → `204` / `400 IAM_AUTH_1009`; single-use, 30-min TTL, revokes all sessions + `perm_epoch`; non-transactional; no integration test | S1 source | API present; valid-token runtime E2E UNKNOWN |
| Reset **Token acquisition** | Only via Forgot Password email link `{public.base_url}/auth/reset-password?token=…`; no admin/self-service token issuance endpoint; invitation tokens are separate flow | S1 `self_service.rs` | **NOT USABLE** while mail path blocked |
| **Email sending** | Documented deployment: no SMTP env / no `CONFIG_PATH` → default `smtp.host: ""`; `public.base_url` default `http://127.0.0.1:8848`; actual host env UNKNOWN | S1 config + S4 CONFIG; runtime UNKNOWN | **NOT CONFIGURED / UNVERIFIED** |
| **Forgot Password page** | Account enumeration when mail unconfigured/failing (`500`/`502` for existing vs `204` unknown); OpenAPI documents 500; rate limit 1/s burst 3 only | S1 self_service/error/openapi | **NOT SAFE TO LAUNCH** (keep hidden or "contact admin"; OD-AUTH-05) |
| **Reset Password page** | No account probing; token parsed from URL, strip via `history.replaceState`; neutral error on `400`; can be built independently as an inert route | Analysis | **CONDITIONAL:** may be implemented but **disabled/unlinked** (behind feature flag) until B-04 + B-07; not advertised as recovery available; direct-link route may render neutral invalid-link only |

**Explicit statement:** the existence of the Reset Password API does **not** mean the password recovery flow is usable. End-to-end recovery requires working Forgot Password + SMTP delivery + correct public base URL + token handling + Reset API + verification tests; all of B-04/B-07.

### 7.2 Required behavior (when enabled later)

- Forgot page: after B-04 fix, submit email → always same neutral confirmation regardless of known/unknown/disabled/mail outcome; malformed email inline validation only; no retry delays leaking.
- Reset page: on mount read `token` once, strip from URL before any network/analytics/render side effects, never store/log; password min 8 max 128; success → login page with notice, no auto-login; `400 IAM_AUTH_1009` → neutral invalid/expired; `5xx`/network → retryable unavailable (do not say link invalid).
- B-04 closure requirements: uniform status/body/timing across account existence and mail configuration/delivery outcomes; SMTP configured and verified; `IAM_PUBLIC_BASE_URL` pointing to HTTPS frontend origin; integration tests for forgot/reset/single-use/expiry/reissue/delivery-failure; deployment smoke.

---

## 8. Session state machine (updated)

| State | Meaning | Allowed transitions |
|---|---|---|
| `initializing` | boot check (current backend memory-only: immediately resolves anonymous; cookie/persistent mode: restore attempt) | `authenticated`, `anonymous`, `unavailable` |
| `anonymous` | no usable session; includes post-terminal reason (`expired`, `session_uncertain`) | `authenticating` |
| `authenticating` | login in flight | `authenticated`, `anonymous`, `unavailable` |
| `authenticated` | server-confirmed session in current epoch | `refreshing`, `signing_out`, `anonymous`, `unavailable` |
| `refreshing` | one refresh in flight (internal); on success stays `authenticated`, on invalid `200`/401 → `anonymous` (reason expired), on ambiguity → `reauth_required` | `authenticated`, `anonymous`, `reauth_required`, `unavailable` |
| `reauth_required` | refresh outcome uncertain or terminal; no valid tokens; protected UI blocked | `authenticating` (via login), `signing_out`? logout only with retained valid access (rare) else notice only |
| `signing_out` | public state cleared; LogoutTransaction running | `anonymous` (with structured logout result: refresh credentials `revoked`/`unconfirmed`; Access Token invalidation always `unconfirmed`) |
| `unavailable` | definite pre-dispatch/network unavailability; retry UI | `initializing`, `anonymous` (explicit) |

Rules: no cached user unlocks protected routes; every clearing transition `epoch++` + cache clear; stale async completions dropped; `signing_out` must not transition to `authenticated`; `reauth_required` never auto-retries refresh.

---

## 9. React integration design (unchanged boundaries, updated internals)

- Framework-native React; no Vue/Pinia migration; no AI Chat/Streaming/Tool Calling/Human Gate.
- Module boundaries: `src/auth/contracts` (separate `JsonRefreshStrategy`/`CookieRefreshStrategy` types + validators), `src/auth/api` (`jsonIamAdapter` current; future `cookieIamAdapter` separate), `src/auth/session` (SessionService, LogoutTransaction, coordinator/epoch, storage adapters memory-only default), `src/auth/state` (state machine/AuthProvider), `src/auth/routes` (RequireAuth/RequireAnonymous, redirect validator, session-expiry bridge), `src/pages/auth` (Login, Forgot (hidden), Reset (disabled flag), SessionExpired, Unauthorized), `src/features/account` (AccountMenu, ChangePasswordDialog), `src/app/ProtectedAppBoundary`.
- Provider context exposes `status`, `user`, notices, actions (`signIn`, `signOut`, `retry`, `refreshProfile`, `changePassword`); never tokens; sign-out returns the structured `LogoutTransactionResult` in §5.2; refresh-row revocation and access-token invalidation are separate fields.
- Profile: `/iam/users/me` identity + login/refresh roles hints; never authorization.
- Tenant/Product/Project: no tenant switch; cache isolation by epoch + tid + sub; Product/Project route switch ≠ auth; clear user caches on identity change; backend enforces tenant/Product membership.
- Routes compatible with DEV-TASK-169 V0.2 App Shell; `/auth/*` public routes; protected boundary wraps Shell; route path reconciliation with `/onboarding/*` remains Shell acceptance dependency B-05.
- Redirect safety same strict validator (same-origin, single `/`, reject `//`, backslash, encoded, control, scheme, `/auth`, `/api`, `/gw`).

Password change flow unchanged except: on `200`, clear all tokens/caches, broadcast, force re-login notice; `503` retryable; never auto re-login. Login flow: username+password, generic 401, no retry loop, no email login.

---

## 10. Gates and Owner decisions (all OPEN; Round 3 boundary clarification)

| Gate | Status | Updated closure scope |
|---|---|---|
| B-01 HttpOnly cookie refresh / CSRF / Origin / CORS or Owner `OD-AUTH-01` | **OPEN** | Backend implements §6.2 capabilities or Owner accepts memory-only/interim risk |
| B-02 TLS + security headers | **OPEN** | HTTPS + CSP/Referrer-Policy/nosniff/frame-ancestors/HSTS; runtime confirms absent today |
| B-03 Refresh concurrency & recovery protocol acceptance | **OPEN** | Independent review accepts §4–§5 and records the permitted environment. The single-tab memory-only algorithm is technically implementable as a client state machine, but this does not make it safe or authorized for Production Pilot. Local development/testing: mocks or isolated non-production IAM; synthetic accounts/data only; client state-machine implementation and testing; no claim of production safety. Controlled internal evaluation: isolated non-production infrastructure; synthetic/non-sensitive accounts; explicit written risk acceptance; named operators, manual monitoring and a documented stop procedure; no production tenant/data and no external users. This is NOT a production Pilot. Production Pilot: prohibited until G-04 server-side fencing, G-05 refresh-authenticated or equivalent expired-access-safe Logout, and G-07 distinct refresh error codes are implemented and independently verified; B-02 and all other applicable security gates are satisfied; and explicit Owner authorization is recorded. G-04/G-05/G-07 are mandatory for every Production Pilot regardless of frontend tab mode. G-01/G-02/G-03 remain OPEN and block persistent/multi-tab session modes. Client mutexes, request ordering, auth epochs, aborts and BroadcastChannel cannot replace server-side fencing. No gate is waived or closed. |
| B-04 Forgot/Reset recovery hardening | **OPEN** | §7.2 closure evidence; Forgot hidden; Reset disabled/unlinked until then |
| B-05 React Shell contract + SDK correction/vendoring | **OPEN** | Shell accepted; SDK rotation doc fixed or adapter vendored; provenance pinned |
| B-06 Dependency registry integrity/provenance | **OPEN** | HTTPS registry + integrity or vendored adapter; license clarified; V-09 provenance gap resolved |
| B-07 Runtime conformance verification | **OPEN** | Closure REQUIRES evidence, including the staging E2E produced by Plan WP-12 (container-level parity; valid-token E2E; runtime config vs deploy records reconciled). **F-01 ordering rule: B-07 is NOT a prerequisite for executing WP-12** — WP-12's execution prerequisites are only environment facts (operator-provided staging runtime access and an HTTPS/B-02-satisfying staging deployment, plus test accounts); executing WP-12 is precisely what PRODUCES the E2E evidence B-07 closure consumes. B-07 remains OPEN until the reviewer disposes that evidence (see Plan V1.3 WP-12 and Register V1.3 B-07 for the three-way distinction: execution prerequisites vs produced evidence vs closure evidence) |
| B-08 Owner product semantics decisions | **OPEN** | `OD-AUTH-02…05` decided; `OD-AUTH-01` decided |

### 10.1 B-03 deployment boundary — algorithm feasibility is not Pilot authorization

The client algorithm and the security authorization decision are separate:

| Environment | Allowed scope | Mandatory boundary |
|---|---|---|
| Local development/testing | Mocks or isolated non-production IAM; synthetic accounts/data only; client state-machine implementation and testing. | No claim of production safety. |
| Controlled internal evaluation | Isolated non-production infrastructure; synthetic/non-sensitive accounts. | Explicit written risk acceptance; named operators, manual monitoring and a documented stop procedure; no production tenant/data and no external users. This is NOT a production Pilot. |
| Production Pilot | Prohibited until all prerequisites are satisfied. | G-04 server-side fencing, G-05 refresh-authenticated or equivalent expired-access-safe Logout, and G-07 distinct refresh error codes are implemented and independently verified; B-02 and all other applicable security gates are satisfied; explicit Owner authorization is recorded. |

**G-04 — cross-device concurrent Refresh and Logout:** an in-flight Refresh may persist a successor refresh credential after Logout performs its refresh-row revocation. Without a backend generation/fencing check or equivalent atomic operation, the successor may survive.

**G-05 — client sequencing is not server fencing:** a same-tab mutex, auth epoch, request ordering, abort or BroadcastChannel controls local state and dispatch behavior only. It cannot cancel or roll back a request already accepted by the backend, prove server-side ordering of concurrent operations, or prevent a successor credential from being committed. Refresh-then-Logout is only a client workaround; current Logout requires a valid Access token.

**G-07 — client error interpretation:** a generic 401 cannot distinguish expired, revoked, disabled, replayed or internal refresh failures. Client logic cannot manufacture distinctions absent from the API response.

G-04/G-05/G-07 remain mandatory for production Pilot. Single-tab technical feasibility does not downgrade these conditions, close B-03, authorize production Pilot, or imply Connected Authentication readiness.

Owner decisions remain **PENDING** (not decided by executor): `OD-AUTH-01` refresh credential storage; `OD-AUTH-02` logout product promise and honest distinction between refresh-credential revocation and Access Token invalidation; `OD-AUTH-03` single tenant V1; `OD-AUTH-04` V1 exclusions; `OD-AUTH-05` Forgot page before B-04.

---

## 11. Final status

**Frozen Round 4 V4 candidate — `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`.** This frozen snapshot does not self-declare `READY_FOR_INDEPENDENT_REVIEW` and does not claim that its Issue #60 handoff has been published or verified; the declaration (if every post-freeze and post-handoff check passes) is recorded in the separate post-handoff validation attestation commit after the handoff comment exists and is verified. This is a review handoff only; the design is not accepted.

- Round 4 V4 review findings F-01…F-04 remediated: G-01 transactional-refresh semantics corrected (database-transaction scope only; response delivery not transactional; G-02 governs retry/recovery — F-02); logout combined-failure scenario (refresh succeeds, Logout fails/lost) added with observable state, server-side uncertainty, recovery limits and WP-06 tests (F-03); Cookie-mode logout result replaced with a four-fact structured contract (F-04); WP-12/B-07 execution-vs-evidence-vs-closure ordering clarified in Plan V1.3/Register V1.3 with §10 cross-reference (F-01).
- REV-170-01…04 addressed with redesigned sections §4–§7 and explicit backend capability gaps; no frontend-only fake guarantees.
- V-02/V-09/V-11 re-checked with fresh source/artifact/runtime evidence; one V1.0 factual error corrected (per-tenant username uniqueness); runtime evidence separated from deployment config; container-level runtime remains UNKNOWN.
- Seven companion documents and this V0.6 design are aligned; gates B-01…B-08 remain OPEN; Owner decisions pending; no implementation authorized.