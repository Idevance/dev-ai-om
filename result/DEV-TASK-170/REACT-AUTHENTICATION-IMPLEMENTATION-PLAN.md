# DEV-TASK-170 — React Authentication Implementation Plan

**Version:** V1.3 (Round 4 V4 design remediation: F-01 WP-12/B-07 ordering, F-03 WP-06 additions, status model)
**Status:** Execution plan — **NOT AUTHORIZED TO START**. Connected Authentication remains **BLOCKED** by B-01…B-08; independent re-review of the Round 4 V4 candidate pending; Owner decisions OD-AUTH-01…05 pending.
**Task:** [DEV-TASK-170 / Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Target repo:** `Idevance/frontend` (currently README-only @ `1943af3de255cc8d052484d6cfa2ec4a38880a7e`). **No implementation branch/PR is authorized by this document.**
**Date:** 2026-12-27
**Companions:** [Design V0.6](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.6.md) · [Matrix V1.3](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) · [Register V1.3](SECURITY-RISKS-AND-DECISIONS-REGISTER.md) · [Remediation Mapping V0.8](REMEDIATION-MAPPING-V0.8.md) · [Review Brief V3.3](INDEPENDENT-TARGETED-REVIEW-BRIEF.md)

---

## 0. Plan boundaries and preconditions

1. **No code in this task.** This plan becomes executable only after: (a) independent review of V0.5 passes; (b) Idevance Owner explicitly authorizes an implementation task; (c) decisions/conditions required for the chosen scope are recorded.
2. **Current backend capability boundary:** JSON Refresh only; no Cookie/CORS/CSRF; refresh non-transactional with all-user replay revocation and no grace/idempotency; logout requires valid access token; Forgot password enumeration under mail failure; documented deployment SMTP unset.
3. **Therefore plan work is split into:**
   - **A. Implementable now with current backend (if approved):** single-tab memory-only auth, JSON adapter, state machine, LogoutTransaction, React provider/guards/pages, change password, profile read, honest unconfirmed state, hidden/disabled Forgot/Reset. Technically implementable for local development/testing only; this is not a production-safety determination. See §0.1 for the three environment categories and the mandatory Production Pilot prerequisites. Subject to B-05, B-02, B-03 and OD-AUTH-01/02/03/04/05.
   - **B. Backend-dependent (blocked; requires backend design/implementation task):** Cookie Refresh, CSRF/Origin/CORS, transactional/idempotent refresh, grace, family revocation, logout/refresh fencing, refresh-authenticated logout, distinct error codes, Forgot/Reset hardening, TTL/cleanup.
4. **Prohibited in implementation follow-up unless separately authorized:** modifying `Idevance/frontend`, `Idevance/ai-pm-frontend`, `Idevance/infra`, `Idevance/deploy` during *this* task; Vue/Pinia migration; AI Chat/Streaming/Tool Calling/Human Gate.
5. **Dependency policy:** do not take a runtime dependency on published `iam-services@1.10.1` (conflicting non-rotation docs, HTTP private registry, missing lockfile integrity, UNKNOWN provenance — R-22/B-06). Implement a vendored typed `src/auth/api` adapter matching Matrix contracts; revisit SDK only after correction.

---

## 0.1 Pilot boundary — feasibility versus authorization

The single-tab memory-only client state machine, JSON adapter and local LogoutTransaction are technically implementable. This is a statement about client implementation/testability, not a finding that the current backend makes the flow safe for production.

### Environment categories and Pilot authorization

These categories are distinct and must not be conflated:

1. **Local development/testing** — mocks or isolated non-production IAM only; synthetic accounts/data only; client state-machine implementation and testing. Passing client tests makes no claim of production safety.
2. **Controlled internal evaluation** — isolated non-production infrastructure; synthetic/non-sensitive accounts; explicit written risk acceptance; named operators, manual monitoring and a documented stop procedure; no production tenant/data and no external users. This is **NOT a production Pilot**.
3. **Production Pilot** — prohibited until **all** of the following are satisfied: G-04 server-side fencing is implemented and independently verified; G-05 refresh-authenticated or equivalent expired-access-safe Logout is implemented and independently verified; G-07 distinct refresh error codes are implemented and independently verified; B-02 and all other applicable security gates are satisfied; and explicit Owner authorization is recorded.

G-04/G-05/G-07 are mandatory Production Pilot prerequisites regardless of whether the frontend uses one tab or multiple tabs. Client mutexes, request ordering, auth epochs, aborts and BroadcastChannel can coordinate client state only; they cannot replace server-side fencing or stop already-dispatched backend work. G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. No gate is waived or closed.

Local client tests must exercise concurrent Refresh/Logout interleavings and prove only that the client does not resurrect local state; they do not establish server-side safety.

Client-side sequencing does not resolve the backend race: mutex/epoch/abort/BroadcastChannel can control local state and request initiation, but cannot cancel or atomically order backend operations already in flight. The backend must enforce ordering/fencing.

## 1. Target module architecture (within `Idevance/frontend`, React)

```
src/auth/
  contracts/     types.ts, validators.ts, errors.ts (wire types, LoginResponse/UserResponse/UserInfo, strict runtime checks)
  api/           jsonIamStrategy.ts (CURRENT)
                 cookieIamStrategy.ts (FUTURE; not exported/enabled until B-01)
                 httpClient.ts (base URL /gw, JSON content-type, plain-text+JSON error normalization, no retry)
  session/       sessionMachine.ts (pure state machine)
                 sessionService.ts (epoch, coordinators, strict refresh protocol, quarantine)
                 logoutTransaction.ts (one-shot private credential holder)
                 storage.ts (MemoryTokenStore only in baseline; PersistentTokenStore NOT enabled; no localStorage)
                 broadcast.ts (non-secret session-ended events; guarded for unsupported env)
  state/         AuthProvider.tsx, AuthContext.ts, selectors
  routes/        RequireAuth.tsx, RequireAnonymous.tsx, redirect.ts, sessionNotice.ts
  pages/         LoginPage.tsx, SessionExpiredPage.tsx, ForgotPasswordPage.tsx (gated), ResetPasswordPage.tsx (gated), UnauthorizedPage.tsx
  index.ts       public barrel (components/hooks only; never tokens)
src/features/account/
  AccountMenu.tsx, ChangePasswordDialog.tsx, ProfileSummary.tsx
src/app/
  ProtectedAppBoundary.tsx (integrates existing DEV-TASK-169 App Shell; does not redesign Shell)
```

Scripts: `pnpm test` (Vitest + Testing Library), `pnpm typecheck`, `pnpm lint` as established by implementation task. No new state library; React context + reducer/internal coordinator.

---

## 2. Work packages

### WP-00 — Preconditions & contract freeze (no code)

- **Type:** Governance.
- **Entry:** Independent review accepts V0.5 remediation; Owner authorizes implementation task; B-05 Shell contract revision accepted; OD-AUTH-01…05 recorded (or explicitly deferred with chosen interim defaults).
- **Deliverables:** recorded decision links; frozen route map (`/login`, `/auth/session-expired`, `/auth/forgot-password` gated, `/auth/reset-password` gated, protected mount points).
- **Exit evidence:** decision record + review verdict link; no code before this.

### WP-01 — Contracts, errors, validators, HTTP client (current backend)

- **Type:** A (frontend-only, current backend).
- **REV coverage:** foundational for REV-170-01/03.
- **Tasks:**
  1. Define `LoginResponse`, `UserInfo`, `UserResponse`, error types.
  2. Strict `parseLoginResponse`: `access_token` non-empty string; `refresh_token` non-empty string; `token_type === "Bearer"`; `expires_in` integer 1–3600; `user` fields valid; reject malformed `200` as protocol error.
  3. `parseUserResponse` for `/iam/users/me` (id, username, email?, phone?, nickname?, avatar?, status, …). Handle `email: null`, `phone: null`, `last_login_at: null`, `email_verified` boolean.
  4. HTTP client: `credentials: "omit"`, explicit `Authorization` header, `Content-Type: application/json`; 15s timeout via `AbortController`; normalize `text/plain` error bodies (`invalid credentials`, `token expired`, `internal error`, `Failed to deserialize…`) and JSON `{code,message}`; classify `{kind, status, ambiguous}`; **no automatic retry**.
  5. Single-origin base `/gw`, no token query param ever.
- **Tests:** validator success/failure matrix; error normalization for 400/401/415/422/500 plain + JSON; timeout abort → ambiguous.

### WP-02 — JSON Refresh strategy adapter (current only)

- **Type:** A.
- **REV coverage:** REV-170-03 JSON contract; REV-170-01 inputs.
- **Interface:** `JsonRefreshStrategy` exactly as V0.5 §6.1 — separate methods, explicit `refresh({refreshToken})`; **no generic `refresh(refreshToken)` shared with cookie**.
- **Endpoints:**
  - `POST /gw/v1/iam/auth/login` `{username,password}` — no `tenant_slug` in V1 (OD-AUTH-03 default).
  - `POST /gw/v1/iam/auth/refresh` `{refresh_token}` → strict `LoginResponse` (new refresh required and `!== presented`; identical token → protocol violation).
  - `POST /gw/v1/iam/auth/logout` Bearer access only, no body → `204` confirms active refresh-token row revocation only; current-JTI blacklist is best-effort and other devices' existing Access JWTs may remain valid until expiry. Access Token invalidation is always `unconfirmed` under the current handler.
  - `GET /gw/v1/iam/users/me` Bearer.
  - `POST /gw/v1/iam/auth/password` (or `PUT`; use `POST`, verify in staging against gateway router) Bearer `{old_password,new_password}` → 200; 400/401/500 mapping.
- **Tests:** mock fetch assertions on exact paths/headers/bodies; refresh rejects missing/different/identical token cases; logout maps 204 to `kind: logout_response_204`, `iamLogoutResponse: http_204_received`, `refreshRowRevocationOperation: completed`, `globalRefreshCredentialState: unconfirmed`, `currentAccessJwtInvalidation: unconfirmed`, and `otherDeviceAccessJwtValidity: may_remain_valid_until_expiry`; non-204/network/lost response maps to `logout_response_unconfirmed` with row/global state unconfirmed.
- **Deliverable:** `src/auth/api/jsonIamStrategy.ts` + tests. No SDK runtime import.

### WP-03 — Cookie Refresh contract stub (future, disabled)

- **Type:** B (backend-dependent; contract only).
- **REV coverage:** REV-170-03 cookie contract.
- **Tasks:** define `CookieRefreshStrategy` interface matching V0.5 §6.2 (`refresh({csrfToken})`, `logout({csrfToken})`, `credentials:"include"` etc.) as types + documentation; adapter implementation **not enabled** and not exported to app; unit test only that app composition refuses cookie mode unless build flag + B-01 closure recorded.
- **Dependency:** backend Cookie/CSRF/Origin/CORS implementation + HTTPS + G-01/G-02/G-04; R-29.

### WP-04 — Auth state machine (pure)

- **Type:** A.
- **REV coverage:** REV-170-01 state outcomes; REV-170-02 signing_out; V0.5 §8.
- **States:** `initializing | anonymous | authenticating | authenticated | refreshing (internal flag) | reauth_required | signing_out | unavailable`.
- **Events:** `BOOT_COMPLETE`, `LOGIN_START`, `LOGIN_SUCCESS`, `LOGIN_FAILURE`, `LOGIN_UNAVAILABLE`, `REFRESH_START`, `REFRESH_SUCCESS`, `REFRESH_TERMINAL_401`, `REFRESH_UNCERTAIN`, `REFRESH_PREDISPATCH_FAIL`, `LOGOUT_START`, `LOGOUT_RESULT_REVOKED`, `LOGOUT_RESULT_UNCONFIRMED`, `CLEAR_NOTICE`, `BROADCAST_SESSION_ENDED`.
- **Guards:** epoch increments on every leaving-auth transition; `authenticated` requires fresh `LoginResponse`; `reauth_required` cannot enter `authenticated` without login; `signing_out` ignores refresh completions except quarantine token handoff flag; late async events tagged with epoch and dropped if stale.
- **Tests:** exhaustive transition table incl. illegal events ignored; epoch stale event drop; `LOGOUT_START` while `refreshing`; `REFRESH_UNCERTAIN` while `signing_out`; no path `reauth_required → authenticated` automatic.

### WP-05 — Token store & SessionService refresh protocol

- **Type:** A (memory-only baseline); persistent/cookie modes blocked (B-01/B-03/B-08).
- **REV coverage:** REV-170-01 all.
- **Tasks:**
  1. `MemoryTokenStore` closure only; tokens cleared by `dispose()`; no storage APIs referenced in code path; lint/test asserts `localStorage`/`sessionStorage`/`document.cookie`/IndexedDB not used by auth modules (baseline).
  2. Refresh trigger: before expiry (e.g., 60s) or on 401 from API call (max one wake-up). Single-flight per tab: concurrent callers await same promise. **Never a retry loop.**
  3. Precondition guard: state `authenticated`, not `loggingOut`, epoch unchanged; capture `epoch`, `oldRefresh`, `oldAccess`.
  4. Dispatch refresh exactly once; on `200` strict parse; check epoch unchanged and not logging-out → atomically replace tokens + user + epoch-bound auth state; else quarantine result (only for LogoutTransaction if waiting) and drop.
  5. On `401`/4xx: terminal — clear tokens/caches, increment epoch, broadcast `session-ended` non-secret (reason `expired`), state `reauth_required` (notice session expired), **never retry old or new token**; UI shows login.
  6. On timeout/abort/network error/5xx/429 after dispatch: `refreshing_uncertain` → clear public state/caches, increment epoch, broadcast; if an unexpired access token exists, queue optional single best-effort logout notice path (see LogoutTransaction) but never block; state `reauth_required` with reason `session_uncertain`; message explains need to sign in; include guidance that if account may have another active session user can change password after login; **do not retry refresh**.
  7. The only permitted retry: proven pre-dispatch offline (`navigator.onLine === false` observed before `fetch` is constructed and no request started) → transition `unavailable` with retry button; any subsequent attempt is a new user action, still uses captured refresh only if no dispatch ever occurred. Document that this branch cannot fire after dispatch.
  8. Journal hook interface `RefreshJournal` no-op in memory baseline; if persistent mode ever approved, implementation requires durable `in_flight` marker written before dispatch and cleared after validated 200/terminal cleanup; interface tests via fake journal; persistent implementation **not shipped**.
  9. API request wrapper: attaches access token from memory; on `401` once triggers single-flight refresh (guarded), then retries only if HTTP method replay-safe or caller provided idempotency key; max 1 replay; unsafe second 401 → terminal.
- **Tests:** state + adapter mocks: refresh 200 success installs; 401 clears and no second call; timeout causes no retry and `reauth_required`; 5xx same; epoch changed by logout before resolve drops token & no storage; concurrent callers single fetch; callback triggered after terminal gets session error without fetch; malformed 200 (missing/identical refresh) terminal.
- **Explicit statement in code comments/ADR:** Web Locks/`sessionStorage` cross-tab are not implemented for JSON mode; backend gaps G-01/G-02/G-03/G-04/G-05/G-07 remain OPEN.

### WP-06 — LogoutTransaction & logout coordinator

- **Type:** A.
- **REV coverage:** REV-170-02 all cases.
- **Tasks:**
  1. `beginLogout()` synchronous: epoch++, state `signing_out`, snapshot credentials into private `LogoutTransaction`, clear public user/profile, `queryClient.clear()`/domain caches, clear refresh token from store; protected boundary renders no protected UI.
  2. Gate: block new refresh; abort/wait in-flight refresh (bounded grace) and quarantine; single logout promise for repeated clicks.
  3. `LogoutTransaction.revokeAllOnce` implements V0.5 §5.2–§5.5 structured result: received 204 → `logout_response_204` with the complete V0.5 structured fields; non-204/network/lost response → `logout_response_unconfirmed`; never retry a dispatched refresh.
  4. `finally`: `dispose()` credentials; ensure store empty; broadcast `session-ended`; state `anonymous` with the complete `LogoutTransactionResult` notice (no global-revocation boolean or `refreshCredentials` field).
  5. UI notice components use V0.5 §5.4 wording: 204 means refresh credentials revoked, not Access Token invalidation; other devices' existing Access JWTs may remain valid until expiry.
- **Tests (V0.5 §5.3 matrix fully enumerated):**
  - valid access + refresh → single logout call 204 → `logout_response_204` + `refreshRowRevocationOperation: completed` + `globalRefreshCredentialState: unconfirmed` + `currentAccessJwtInvalidation: unconfirmed`, no refresh call.
  - access expired, refresh present, refresh 200, logout 204 → calls order refresh→logout; state never `authenticated`; tokens never in public state; result still says Access Token invalidation `unconfirmed`.
  - access expired, refresh 401 → no logout call; `unconfirmed`; no retry; tokens disposed.
  - access expired, refresh network error/5xx → no logout call; `unconfirmed`; no retry.
  - access valid, logout 500/network → `unconfirmed`; no auto retry.
  - access valid, logout 401 with refresh → one refresh + logout path per §5.3 (if refresh succeeds & logout 204 → logout_response_204 / global refresh state and Access JWT invalidation unconfirmed; if any fail → unconfirmed).
  - no tokens → `unconfirmed`.
  - logout 204 response lost (network reject after request) → `unconfirmed` for refresh-row revocation.
  - logout during in-flight refresh: refresh resolves 200 after logout start → not installed; not persisted; used only if transaction needs it; disposed; state remains signed out.
  - double click sign-out coalesces one transaction.

### WP-07 — AuthProvider, protected boundary, route guards, redirect

- **Type:** A.
- **Tasks:**
  1. `AuthProvider` wraps app; exposes `{status, user, notice, revocationNotice, signIn, signOut, refreshProfile, changePassword}`; no tokens; context state minimal (no profile caching in context? user profile allowed public but cleared).
  2. `RequireAuth`: only `authenticated` renders outlet; `initializing` renders neutral splash (in memory baseline initial is immediately anonymous); `signing_out` renders no protected UI; `reauth_required`/`anonymous` redirect `/login` with internal state reason; `unavailable` renders retry screen.
  3. `RequireAnonymous`: redirects authenticated to validated `from` or `/`; `signing_out` shows signing-out state.
  4. Internal redirect store; strict `validateReturnTo` same-origin path only; reject absolute URLs, `//`, backslashes, control/encoded, `/auth`, `/api`, `/gw`; default `/`.
  5. Route integration: `/login` public; protected Shell mount; `/auth/session-expired` optional guide page; Home/landing placeholder compatible with App Shell contract B-05; no Shell redesign.
  6. Profile fetch after login/refresh: GET `/iam/users/me`; failure non-auth (5xx) → show retry, keep session; 401 → single refresh path; 404 → treat as fatal identity → sign out local.
- **Tests:** guard rendering per state including signing_out hides protected child; malicious redirect matrix; login → validates returnTo → navigate; launch directly to protected URL preserves intended target; logout → protected redirects and no cached content.

### WP-08 — Login page

- **Type:** A.
- **Tasks:** centered shadcn-style card; username + password; client checks required only (username non-empty, password non-empty); submit disabled during request; **no retry**; on `401` show generic "用户名或密码错误" (also covers disabled/unknown tenant); `429` "请求过于频繁，请稍后再试"; network/5xx/other → "登录服务暂时不可用，请稍后重试"; 415/422 → unexpected-error generic with log code (no raw internals); success → `authenticating → authenticated` then render Shell; notice carrying prior session expired/uncertain if redirected; no password reset link as working recovery when B-04 OPEN (either absent or points to hidden contact-admin notice per OD-AUTH-05); no self-registration link; no tenant field.
- **Tests:** validation; pending disables; each error status message; double submit blocked; success calls login once and resets form password; session-expired notice from state; no autocomplete leakage (`autoComplete="username"`/`current-password`).

### WP-09 — Current user profile & Change Password dialog

- **Type:** A.
- **Tasks:**
  1. Profile display: username, nickname, email/phone (or fallback `—`), status; roles/permissions chips if present from last LoginResponse `UserInfo` as "权限信息（来自最近登录）" display-only; no authorization gate based on roles; no profile editing (OD-AUTH-04 recommendation) .
  2. `ChangePasswordDialog`: fields old/new/confirm; match; lengths new 8–128, old required 6–128 mirrored with messages; on submit disable; call API; outcomes:
     - `200`: clear session locally immediately without logout network call (server already revoked all refresh tokens + `perm_epoch`), broadcast `session-ended`, state `anonymous` notice "密码已修改，请使用新密码重新登录"; close dialog.
     - `400`: generic input/policy error (or map code if known) — keep session, allow correct.
     - `401`: `invalid credentials` means old password wrong → inline error; distinguish from expired access handled by wrapper (wrapper single refresh replay allowed for safe? change password is POST unsafe — do **not** auto-refresh replay; on 401 before handler may be wrong old password; if access expired 401 also same body? verify in staging; plan: if wrapper identifies expired token via proactive refresh before expiry then retry only once by fresh user click; no blind replay).
     - `500`: "修改失败，请稍后重试" keep session.
     - `503`: "服务暂时不可用（会话校验服务异常），请稍后重试" keep session, if access still valid.
     - network/timeout: keep session if no evidence token revoked; show retryable error; if access locally expired → session service handles uncertainty.
  3. On 200, all caches cleared; no auto-login.
- **Tests:** validation; success clears and forces login; 401 wrong old keeps session and inline error; 503 keeps session; no token logging.

### WP-10 — Forgot / Reset pages (gated per REV-170-04)

- **Type:** A (UI) with hard gates; core recovery B-04.
- **Tasks:**
  1. `ForgotPasswordPage`: default while B-04 OPEN/OD-AUTH-05 recommendation A = hidden/unlinked; direct URL renders "密码找回暂未开放，请联系管理员重置账号密码" neutral page; form code exists only behind compile-time flag `VITE_AUTH_RECOVERY_ENABLED=false` default; no submit to API when disabled.
     - When enabled later: submit email → disabled button → regardless of 204/500/502 show identical neutral confirmation; validation only for obvious malformed email local (avoid server-leak); no "email not found" copy; rate-limit 429 generic.
  2. `ResetPasswordPage`: implemented behind same flag; default disabled: direct URL renders neutral invalid-link message without ever reading token into state more than cleaning URL? Plan: strip token from URL immediately and do not call API; show "重置链接暂不可用"; no token persistence/logging.
     - When enabled: parse `token` once from `location.search`, immediately `history.replaceState` to remove; validate token & password (8–128) + confirm; submit once; `204` → navigate `/login` with notice "密码已重置，请使用新密码登录"; `400 IAM_AUTH_1009` → neutral "链接无效或已过期，请重新申请"; `400 IAM_SYS_9005` → input validation message; network/5xx → "服务暂时不可用，请稍后重试" (do not claim token invalid); no auto-login.
  3. B-04/B-07 blocking note in code (`AUTH_RECOVERY_ENABLED` requires recorded closure); tests assert flag false disables API calls.
- **Tests:** disabled mode no fetch + neutral content; URL token stripped; enabled-mode unit tests for uniform forgot responses and reset statuses.

### WP-11 — Multi-tab & cross-context behavior (baseline)

- **Type:** A for non-secret cleanup; B for shared sessions.
- **Tasks:** `BroadcastChannel('idevance-auth')` guarded (absent → no-op) posts `{type:'session-ended', reason, ts}` on logout/terminal expiry/uncertain/change-password success; never tokens/user PII; receiving tabs in authenticated state clear state/caches → anonymous notice; tabs in signing_out ignore idempotently; no shared tokens; document that duplicate tab cannot resume session (memory baseline requires login).
- **Tests:** mock channel clears other state; no secret field in payload; channel unavailable doesn't throw; cross-tab shared token not implemented by design (test asserts no storage writes).

### WP-12 — Security hardening checks, docs, staging verification (F-01 ordering clarified)

- **Type:** A (frontend checks) + B/deploy dependent (runtime).
- **F-01 — three-way distinction (mandatory reading before scheduling WP-12):**
  1. **Prerequisites for EXECUTING WP-12:** environment facts only — operator-provided staging runtime access, a staging deployment satisfying B-02 (HTTPS + security headers), and staging test accounts. **B-07 closure is NOT a prerequisite for executing WP-12**; requiring it would be circular, because WP-12's staging E2E is a primary input to the B-07 disposition.
  2. **Evidence PRODUCED by WP-12:** the staging E2E bundle — valid-token rotation/replay/logout E2E logs, network traces (redacted), timeout simulations, CSP check, screenshots, known limitations — plus the frontend hardening checks and CSP-compatibility review.
  3. **Evidence required to CLOSE B-07** (defined in Register V1.3 B-07 and consumed by the reviewer): the WP-12-produced staging E2E bundle PLUS container-level parity evidence (image digests/labels, env, effective IAM config) PLUS config-vs-deploy reconciliation (Matrix §7) — i.e. more than WP-12 alone supplies. B-07 remains **OPEN** until the reviewer disposes that full evidence set.
- **Tasks:**
  1. Code guards tests: tokens never in `localStorage`/`sessionStorage`/`document.cookie`/URL/console/analytics; context value has no tokens; error messages don't echo bodies.
  2. Content Security Policy compatibility: no inline scripts/eval/dangerouslySetInnerHTML; CSP report verification with Deploy.
  3. Staging E2E executed once the §F-01 execution prerequisites (1) are met: login success/failure, refresh rotation baseline (single tab), refresh ambiguity (simulate timeout in dev proxy → requires re-login, no retry), logout matrix (valid/expired access, failure simulated, combined failure per F-03), change password, forgot hidden, reset disabled, multi-tab baseline independent sessions.
  4. Evidence bundle: test logs, network traces (redacted), screenshots, known limitations.
- **Deliverables:** staging report + updated risk statuses (only reviewer closes; tests and their evidence do not close B-01…B-08 by themselves).

---

## 3. Current-frontend vs backend-dependent matrix

| Capability | Implement now? (if authorized) | Blocking items |
|---|---|---|
| JSON adapter (login/refresh/logout/me/change-password) | Yes — current backend | B-05/B-06 (no broken SDK); B-03 protocol accepted |
| Single-tab memory-only session | Yes | OD-AUTH-01 approval of interim; B-03 acceptance |
| Login / Logout / Expiry / Change Password / Profile | Yes | B-05 Shell route contract; logout notice semantics OD-AUTH-02 (refresh credentials vs Access Token invalidation) |
| LogoutTransaction + split refresh/access revocation result + honest unconfirmed + cleanup | Yes (client behavior) | Backend fencing G-04 cannot be closed by frontend (R-06/R-30 remain OPEN) |
| Reload survival / persistent session | **No** | B-01/B-03 + OD-AUTH-01 option C risk; backend G-01/G-02/G-03 |
| Cross-tab shared session / auto-refresh | **No** | Cookie mode + HTTPS + Web Locks OR backend grace/family + shared storage; G-01/G-02/G-03/G-06 |
| Automatic recovery from timeout/lost response | **No** | Backend G-01/G-02/G-03/G-07 |
| Guaranteed logout revocation with in-flight refresh | **No** | Backend G-04 |
| Logout with expired access without refresh workaround | Partial client workaround §5.3; full solution backend | G-05 |
| Cookie Refresh strategy implementation | **No** (stub types only) | Backend G-06/CSRF/CORS/Origin + B-01/B-02 |
| Forgot Password page live | **No** | B-04 (G-09), OD-AUTH-05 |
| Reset Password page live | **No** (disabled/unlinked only) | B-04 (token acquisition/mail), B-07 |
| `?token=` / query auth | Never used by client | Gateway cleanup B-07 |

---

## 4. Test & verification plan (summary)

- **Unit (WP-01/02/04/05/06/07/08/09/10/11):** response validators; error normalization; state transition exhaustive; refresh protocol single-flight/terminal/uncertain/no-retry; token-store no-storage assertions; LogoutTransaction full case matrix incl. race with refresh; guard rendering; redirect validator; login/change password messages; recovery flags; broadcast payload non-secret.
- **Component/integration (React Testing Library + mocked `fetch`):** login→protected content→profile; access 401→single refresh→replay safe; refresh 401→login redirect and protected hidden; refresh timeout→reauth_required and no retry; logout immediate hides protected UI before network resolves; logout unconfirmed copy; change password 200→login; forbidden cache leak between users (A logout → B login).
- **Runtime-dependent (after WP-12 execution prerequisites are met: staging runtime access + B-02-satisfying staging deployment — NOT B-07 closure; see WP-12 F-01):** staging valid-token rotation/replay/logout E2E and timeout simulation; multi-tab baseline; CSP header check.
- **Gates for verification:** tests do not close B-01…B-08; evidence goes to reviewer.

---

## 5. Definition of Done (for later implementation task, not this one)

- [ ] WP-00 prerequisites recorded (review verdict, Owner authorization, decisions).
- [ ] WP-01…WP-11 code + unit/component tests pass; lint/typecheck pass.
- [ ] No token in storage/URL/context/logs; no SDK `iam-services` runtime dependency; no Vue/Pinia; no AI Chat scope touched.
- [ ] Logout case matrix and refresh uncertain/terminal cases have executable tests mapped 1:1 to V0.5 §4.3/§5.3.
- [ ] Forgot hidden / Reset disabled without flag; no false "recovery available" copy.
- [ ] UI never claims all-device Access Token invalidation, including after 204; never retries refresh after dispatch.
- [ ] Staging verification evidence (produced by WP-12; feeds the B-07 disposition — B-07 itself stays OPEN until reviewer closure) attached.
- [ ] Risks/gates status updated only by independent reviewer/Owner; no self-closure.

---

## 6. Ordering and dependencies

`WP-00 → WP-01 → WP-02 → WP-04 → WP-05 → WP-06 → WP-07 → WP-08 → WP-09 → WP-10 → WP-11 → WP-12`; WP-03 only after WP-01/02 types and backend G-06/G-01/G-02/G-04. Parallelizable: WP-07/08/09/10 UI scaffolding after WP-04 contracts, but protocol WP-05/06 must land before wiring auth state to routes.

---

## 7. Prohibition checklist (unchanged)

No implementation branch/PR in this task; no changes to `Idevance/frontend`, `Idevance/ai-pm-frontend`, `Idevance/infra`, `Idevance/deploy`; no database migration; no deployment; no gate closure; no Owner decision substitution. Status: **Frozen Round 4 V4 candidate** — POST_FREEZE_HANDOFF_VERIFICATION_PENDING (the Issue #60 handoff for this candidate does not exist at freeze time and is not claimed as verified; final declaration, if all checks pass, only in the post-handoff attestation commit created after the handoff exists); design not accepted; implementation not authorized.

### WP-06 — R2 regression additions and V4 F-03 additions (required)

Map executable tests to Design V0.6 §5.3–§5.4:
- IAM logout returns 204: result is `logout_response_204`; refresh-row operation is `completed`; global refresh credential state and Access JWT invalidation remain `unconfirmed`; other devices' Access JWTs may remain valid until expiry.
- Current-device Redis blacklist failure is not represented as confirmed Access Token invalidation.
- Another device's pre-existing Access JWT remains explicitly potentially valid until expiry after 204; UI never says “all devices signed out”.
- Lost 204 response, 500, network error, and timeout: refresh-row revocation is `unconfirmed`.
- No `perm_epoch`/session-generation invalidation is assumed from current logout handler.
- Structured result exhaustiveness: no generic `revoked` state exists (JSON mode and, by contract, the future Cookie `CookieLogoutResult` — Design V0.6 §6.2 F-04: cookie-clearing response received / refresh-credential revocation confirmed / global refresh credential state confirmed / current Access JWT invalidation confirmed are independent facts).
- Malformed JSON/missing `refresh_token`/wrong content type preserves pre-handler 422/415 distinction; service-level IAM errors map to 401.

**F-03 additions (required regression tests — combined logout failure after in-transaction refresh):**
- Expired access + in-transaction refresh succeeds + Logout returns 500 / network error / timeout / lost response: every server-side result field is `unconfirmed`; the result explicitly surfaces that a **newly issued refresh credential may remain valid server-side** (orphan active credential) even though the client discarded it.
- The discarded in-transaction refresh credential is never retried, never stored, never logged, and never installed into session state (assert storage/context/logs remain empty after the combined failure).
- Observable client state after the combined failure: anonymous, protected UI hidden, zero held credentials, session ended locally — with UI copy that does NOT claim successful global revocation.
- `dispose()` runs on the combined-failure path (temp credentials cleaned in `finally`); repeated clicks coalesce.
- No client-side recovery is attempted or implied (no G-05 refresh-authenticated logout exists; no G-08 cleanup client-side); the result directs the user to re-login.

B-03 evidence must list G-01/G-02/G-03/G-04/G-05/G-07. G-04/G-05/G-07 are mandatory Production Pilot prerequisites regardless of tab mode; G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. Client coordination mechanisms do not replace server-side fencing. No gate is waived or closed.


**Current status attestation:** B-01…B-08 **OPEN**; OD-AUTH-01…05 **PENDING**; Connected Authentication **BLOCKED**. This is a planning document only and does not authorize implementation.
