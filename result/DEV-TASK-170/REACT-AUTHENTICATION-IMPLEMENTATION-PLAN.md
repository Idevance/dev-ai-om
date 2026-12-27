# DEV-TASK-170 — React Authentication Implementation Plan

**Status:** Planning artifact V1.0 — **NOT authorized for implementation**; Connected Authentication is BLOCKED by gates B-01…B-08
**Companion:** [Authentication & Session Security Design V0.2](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md) · [Evidence Matrix](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) · [Risks & Decisions Register](SECURITY-RISKS-AND-DECISIONS-REGISTER.md)
**Target repository:** `Idevance/frontend` (currently bootstrap-only @ `1943af3de255cc8d052484d6cfa2ec4a38880a7e`)
**Reference (read-only evidence):** `Idevance/ai-pm-frontend` @ `0d314bfbf97491f30b6f740fa915785c638d4109`
**Date:** 2026-12-27

---

## 0. Preconditions (all must be satisfied before any slice starts)

| Precondition | Gate | Evidence required |
|---|---|---|
| HttpOnly cookie refresh backend/gateway design landed **or** Owner `OD-AUTH-01` decision recorded (default interim = memory-only; `sessionStorage` only if explicitly accepted; `localStorage` forbidden) | B-01 | Backend design/PR or signed Owner decision in dev-ai-om |
| TLS + security headers plan at ingress | B-02 | Deployment config + staging verification |
| Independent review accepts refresh protocol (rotation persistence, single-flight, cross-tab lock, terminal 401) | B-03 | Review report verdict |
| Forgot Password backend uniformity + SMTP + public base URL + tests (otherwise keep UI gated/hidden) | B-04 | Backend PR + tests + env evidence |
| React App Shell contract accepted (routing, providers, API client, error envelope, i18n, ProtectedAppBoundary slot) | B-05 | DEV-TASK-169 / Shell task acceptance |
| SDK dependency resolved: pinned tarball integrity + HTTPS registry **or** vendored minimal typed adapter | B-06 | Lockfile with integrity / vendored code reviewed |
| Staging smoke test of IAM/gateway/nginx behaviors passes | B-07 | Test report pinned to commits |
| Owner decisions `OD-AUTH-02..05` recorded | B-08 | Decision record |

Implementation must not start on unapproved assumptions. This plan is the work breakdown for the **post-acceptance** implementation; it contains no code changes to any repository.

---

## 1. Scope and non-goals

**In scope (V1 auth slice):**
1. Typed IAM API adapter + runtime response validation + error normalization.
2. Framework-native Auth state machine + AuthProvider + typed hooks.
3. SessionService: memory-only access token, rotation-aware refresh, single-flight + cross-tab lock, epoch guarding, terminal 401 handling, BroadcastChannel non-secret notifications.
4. Storage adapter per approved model (cookie when B-01 lands; memory; optional per-tab `sessionStorage` only if `OD-AUTH-01=C`).
5. Protected route boundary + redirect validator + session-expiry navigation.
6. Login page; Logout flow; SessionExpired/Unauthorized pages.
7. Current user profile display (`/iam/users/me` + login roles hints).
8. Change Password flow.
9. Reset Password flow; Forgot Password page only when B-04 closed (otherwise hidden/contact-admin).
10. Cache isolation on identity change (QueryClient + user-scoped stores).

**Explicit non-goals:** Vue/Pinia migration; AI Chat messaging/streaming; Tool Calling; Human Gate; Goal-chat runtime; tenant switching/admin; setup/first-admin registration; invitation acceptance; session management UI; profile editing; backend/IAM/gateway/schema/deployment modifications; SSO/OAuth.

---

## 2. Proposed module layout (adapt names to repo conventions at implementation time)

```
src/auth/
  contracts/
    dto.ts                 // LoginRequest, LoginResponse, RefreshRequest, UserInfo, UserResponse,
                           // ChangePasswordRequest, ForgotPasswordRequest, ResetPasswordRequest
    errors.ts              // AuthErrorKind, normalizeHttpError, plain-text vs JSON envelope handling
    validators.ts          // runtime guards: isLoginResponse, isRefreshResponse, isUserResponse
  api/
    iamAdapter.ts          // baseUrl '/gw'; auth.login/refresh/logout/changePassword/forgot/reset; users.me
    http.ts                // fetch wrapper: credentials per model, timeout, no token logging, redaction
  session/
    authMachine.ts         // pure reducer: states/events/guards
    sessionService.ts      // access token in closure, refresh single-flight, lock, epoch, listeners
    tokenStorage.ts        // StorageAdapter: MemoryStorage | SessionStorageAdapter | CookieMode(no-op JS token)
    crossTab.ts            // Web Locks helper + BroadcastChannel('idevance-auth')
    redact.ts              // log/error redaction helpers
  state/
    AuthProvider.tsx
    useAuth.ts
  routes/
    RequireAuth.tsx
    RequireAnonymous.tsx
    redirect.ts            // validateRedirectTarget
    SessionExpiryBridge.tsx
src/pages/auth/
  LoginPage.tsx
  ForgotPasswordPage.tsx   // hidden unless gate B-04 cleared
  ResetPasswordPage.tsx
  SessionExpiredPage.tsx
  UnauthorizedPage.tsx
src/features/account/
  AccountMenu.tsx
  ChangePasswordDialog.tsx
src/app/
  ProtectedAppBoundary.tsx
```

No other module may import `sessionService` internals; external modules use `useAuth()` for UI state and `authedFetch` from the API client layer.

---

## 3. Contracts (implementation-level, from verified backend)

### 3.1 DTOs (exact fields, verified)

```ts
interface LoginRequest { username: string; password: string /* tenant_slug omitted in V1 */ }

interface UserInfo {
  id: string; username: string; nickname: string;
  email?: string | null; phone?: string | null; avatar?: string | null;
  roles: string[]; permissions: string[];
}

interface LoginResponse {
  access_token: string; refresh_token: string;
  token_type: "Bearer"; expires_in: number; user: UserInfo;
}

interface RefreshRequest { refresh_token: string }
// Response = LoginResponse; refresh_token MUST be a new non-empty value.

interface UserResponse {
  id: string; username: string; email?: string | null; phone?: string | null;
  nickname: string; avatar?: string | null; status: string;
  email_verified: boolean; phone_verified: boolean;
  last_login_at?: string | null; last_login_ip?: string | null;
  created_at: string; updated_at: string;
}

interface ChangePasswordRequest { old_password: string; new_password: string }
interface ForgotPasswordRequest { email: string }
interface ResetPasswordRequest { token: string; new_password: string }
```

### 3.2 Validation rules

- `isLoginResponse`: `access_token` non-empty; `refresh_token` non-empty; `token_type === "Bearer"`; `expires_in` integer `> 0 && <= 3600`; `user.id`/`user.username` non-empty; `roles`/`permissions` string arrays (default `[]` only if absent? **No** — require arrays to detect drift).
- `isRefreshResponse`: as above **plus** `refresh_token !== presentedToken`; mixed rotation violates backend contract → terminal protocol error (do not accept silently). Exception path only if backend explicitly changes contract and design is revised.
- `isUserResponse`: `id`, `username`, `nickname`, `status` strings; booleans verified flags; timestamps strings.
- Never substitute `expires_in ?? 0` or keep old refresh token.
- HTTP error normalization:
  - `401` on login → `invalid_credentials`.
  - `401` on refresh → `session_terminated` (terminal; all causes indistinguishable).
  - `401` on protected API → trigger refresh flow once; else terminal.
  - `400`/JSON `{code:"IAM_AUTH_1009"}` on reset → `reset_token_invalid`.
  - `400` password change → `validation_error` (message generic).
  - `401` password change → `wrong_current_password`.
  - `500 IAM_EXT_9201` / `502 IAM_EXT_9202` on forgot → service error; UI must stay neutral/gated (B-04 issue).
  - `503` (gateway Redis fail-closed) / network / timeout → `unavailable`, retryable; never treated as signed-out.
  - Plain-text error bodies parsed only by status; JSON bodies by `code`.

### 3.3 Adapter surface

```ts
interface IamApiAdapter {
  login(input: LoginRequest): Promise<LoginResponse>;
  refresh(refreshToken: string): Promise<LoginResponse>;
  logout(accessToken: string): Promise<void>;            // 204 expected
  me(accessToken: string): Promise<UserResponse>;
  changePassword(accessToken: string, input: ChangePasswordRequest): Promise<void>;
  forgotPassword(input: ForgotPasswordRequest): Promise<void>;
  resetPassword(input: ResetPasswordRequest): Promise<void>;
}
```

Base URL fixed to same-origin `/gw`; no env override to absolute cross-origin URL in production builds (dev Vite proxy `/gw` → `http://127.0.0.1:3000` with prefix strip). If wrapping `iam-services@1.10.1`, adapter still owns validation and ignores the SDK's non-rotation comment; if provenance B-06 is unresolved, implement `fetch`-based adapter directly from the matrix contract.

---

## 4. State machine and event contract

```
Events: BOOT_REQUESTED | BOOT_RESOLVED(session,user) | BOOT_UNAVAILABLE
        LOGIN_SUBMITTED | LOGIN_SUCCEEDED(session,user) | LOGIN_FAILED(kind)
        REFRESH_STARTED | REFRESH_SUCCEEDED(session,user) | REFRESH_TERMINATED | REFRESH_UNAVAILABLE
        PROFILE_LOADED(profile) | PROFILE_FAILED
        LOGOUT_REQUESTED | LOGOUT_COMMITTED(revocation) | SESSION_ENDED(reason)
        PASSWORD_CHANGED | EP...
```

Transitions exactly as V0.2 §4.3. Implementation invariants (unit-tested):
- `initializing` renders no protected children.
- `authenticated` requires a server-validated session in current epoch (boot restore via refresh or login success); cached user alone never suffices.
- Every clearing transition: `epoch++`, clear tokens, profile, `queryClient.clear()`, broadcast `session-ended`, clear user-scoped stores.
- Async completions carry epoch; mismatch is dropped.
- `signing_out` clears locally first; `revocation` outcome stored for notice only.
- `unavailable` has no redirects; shows retry; `retrySession()` re-runs boot restore.
- Profile failure sets `profileStatus="degraded"` and retains authenticated status (profile is display, not auth proof).

---

## 5. SessionService responsibilities

1. **Memory token vault**: private variable access token + expiry monotonic deadline (`performance.now() + expires_in*1000 - skewMs(30s)`), never exposed via context/global; only `authedFetch` can read internally.
2. **Boot restore**: if approved storage holds refresh credential (cookie or sessionStorage) → single refresh call to establish session; no access-token storage. If memory-only model → `anonymous` immediately.
3. **Refresh**: V0.2 §4.4 steps exactly; single-flight promise + `navigator.locks.request('idevance-auth-refresh')`; re-check token generation inside lock; strict response validation; atomic install of both tokens before resolving.
4. **Request retry**: `authedFetch` attaches Bearer; on 401 (unless path in no-refresh exact allowlist) performs refresh once and replays request at most once only if request is replay-safe (GET/HEAD/OPTIONS), or has caller-supplied idempotency key; otherwise returns `AuthError{session_expired}` for caller decision (no blind duplicate POST/PATCH). A second 401 is terminal.
5. **Terminal handling**: clear all, broadcast, notify provider, navigate via SessionExpiryBridge (protected route only).
6. **Logout**: V0.2 §4.5; `finally` clears locally.
7. **Storage adapter**:
   - `CookieMode` (future B-01): JS never sees refresh token; `credentials:"include"` on `/v1/iam/auth/*`; CSRF header per backend design.
   - `MemoryStorage` (interim default): refresh token only in memory; reload → anonymous.
   - `SessionStorageAdapter` (only `OD-AUTH-01=C`): key `idevance.auth.refresh`; per-tab; cleared on logout/terminal; detects duplicated-tab ownership via exclusive Web Lock while refreshing only (documented limitation R-24).
   - `LocalStorage`: **not implemented / forbidden**.
8. **Cross-tab**: BroadcastChannel `'idevance-auth'` messages only `{type:'session-ended'}` and `{type:'logout-succeeded'}` — never tokens; listeners clear local state.
9. **Logging**: never log bodies/headers for auth endpoints; error telemetry redacts `access_token|refresh_token|password|new_password|token`.

---

## 6. Routing, guards, redirects

- Route metadata: `publicAuth: true` on `/auth/login`, `/auth/forgot-password`, `/auth/reset-password`, `/auth/session-expired`, `/auth/unauthorized`.
- `RequireAuth` wraps App Shell; uses state machine statuses; redirect logic in `redirect.ts`.
- `validateRedirectTarget(raw)` (unit-tested matrix): accept only same-origin pathname starting single `/`; reject: non-string, empty, length>1024, missing leading `/`, prefix `//`, contains `\` or `%5c` (case-insensitive), contains control chars 0x00–0x1F/0x7F, scheme-like `^[a-zA-Z][a-zA-Z0-9+.-]*:` after decoding, `/auth` prefix, `/api`/`/gw` prefix, `new URL` origin mismatch, path normalization escaping root (`..`). Return `/` fallback.
- Session-expiry bridge subscribes to SessionService `session-ended`; if current route protected and not exempt (`/auth/*` always exempt), navigate `/auth/login?redirect=<validated current fullPath>&notice=expired` (or `/auth/session-expired` per Shell route table).
- Logged-in visiting `/auth/login` → redirect safely to validated `redirect` or default workspace; no flash of login form during `initializing`.

---

## 7. Feature flows (acceptance behavior)

| Flow | Steps | Error states | Key rules |
|---|---|---|---|
| Login | submit `username`+`password` → adapter.login → store memory → load profile (best effort) → redirect validated | 401 generic; 5xx/network unavailable; validation empty | no email; no auto-retry; button disabled pending |
| Boot | `initializing` → (storage model?) refresh → authenticated/anonymous/unavailable | refresh 401 → clear anonymous (no error toast if never had session) | no cached-user unlock |
| Logout | local clear → if access expired & refresh exists refresh → logout → notice | 204 revoked; else unconfirmed | all-device copy; broadcast |
| Profile | merge `UserResponse` identity fields with login `roles/permissions` hints | `/me` failure → degraded chip, no logout | never infer roles from `/me` |
| Change Password | validate length (new 8–128, old 6–128) → POST → on 200 clear+broadcast → login notice | 401 wrong current; 400 generic validation; 503 unavailable | no trim; warn all sessions end |
| Reset Password | read+strip `?token=` → validate + length → POST `{token,new_password}` → login notice | 400 IAM_AUTH_1009 neutral invalid | never store/log token; no third-party scripts on page |
| Forgot Password | **gated until B-04**; afterward email → uniform ack | malformed email inline only | never reveal existence |
| Session expired | terminal refresh/401 → clear → notice + redirect | unavailable retry screen | no redirect loop |

---

## 8. Shell integration checklist (B-05 dependency)

- [ ] App Shell accepts an `AuthProvider` wrapper at root above router/QueryClient.
- [ ] Router exposes route metadata for public auth routes and a protected boundary slot.
- [ ] API client factory accepts a credential provider (from SessionService) without exposing tokens to callers.
- [ ] QueryClient instance accessible for `clear()` on identity change.
- [ ] i18n namespace + keys for auth pages/errors; locale switch does not remount SessionService.
- [ ] User menu slot in App Shell consumes `useAuth().user` + account actions (Profile, Change Password, Logout).
- [ ] No AI Chat, streaming, tool calling, Goal-chat state imported by auth modules.
- [ ] Product/Project route context untouched by auth transitions except cache clear on identity change.

---

## 9. Test plan (required evidence for implementation acceptance)

**Unit (Vitest/RTL or repo equivalent):**
- `authMachine`: every transition/event; illegal event ignored; clearing invariants; epoch guard.
- `validators`: accepted fixtures from verified backend shapes; rejected: missing `refresh_token`, same `refresh_token`, `token_type` wrong, `expires_in` 0/negative/non-int, malformed `user`; `UserResponse` shape.
- `redirect`: table of attacks (`//evil`, `/\evil`, `%5c`, `%2f%2f`, `https://x`, `javascript:`, control chars, `/auth/login`, `/api/...`, `..` traversal) and valid deep links.
- `SessionService`: single-flight concurrent 401; rotation replace-before-resolve; second refresh reuses new token; refresh 401 terminal no retry; 503/network `unavailable` no auto-loop; stale epoch response ignored; logout expired-access refresh-then-logout; logout failure unconfirmed; token never logged (spy logger).
- `StorageAdapter`: memory; sessionStorage (if approved) per-tab key, clear on terminal; assert no localStorage usage.
- `CrossTab`: mock BroadcastChannel + Web Locks; other tab session-ended clears state; no tokens in messages.

**Component:**
- Login states/messages; ProtectedAppBoundary boot hidden content; ChangePasswordDialog validation + success notice; ResetPasswordPage token stripping before effects; ForgotPassword gated/hidden until flag; AccountMenu logout copy.

**Browser E2E (Playwright against staging after B-07):**
- Cold login → reload (per storage option) → protected route; expired access token triggers one refresh with rotated token persisted; two tabs concurrent 401 do **not** trigger replay revocation (verify user remains signed in); forced server revocation (password change in other tab/device) → next request terminal → login notice; logout from one tab → other tab receives session-ended and clears; expired-access logout flow; password change re-login; reset flow with token strip; redirect attack URLs; no auth token in console/network logs captured.

**Security checks:**
- CSP/headers present (B-02); `Referrer-Policy: no-referrer` on `/auth/*`; no token in URL/history/localStorage; no `?token=` usage; dependency lockfile integrity; bundle has no test credentials.

---

## 10. Delivery slices & evidence gates

| Slice | Outputs | Exit evidence | Blocked by |
|---|---|---|---|
| 0 — Prerequisites record | Decisions + gate closure evidence appended to dev-ai-om task result | Owner decisions, backend PR links, staging report | B-01…B-08 |
| A — Contracts & adapter | `src/auth/contracts`, `src/auth/api`, fixture tests | CI unit tests; dependency integrity; independent review of adapter vs Matrix | B-05, B-06 |
| B — Session core | `authMachine`, `sessionService`, storage adapter, crossTab | Unit tests incl. rotation/race/terminal/stale-epoch | B-01/B-03 |
| C — Router & Login | guards, redirect, LoginPage, SessionExpired, boot boundary | Component + browser tests; redirect attack suite | B-05 |
| D — Account & recovery | AccountMenu, ChangePassword, ResetPassword, Forgot gated | Flow tests; token-strip test; neutral error tests | B-04 for Forgot only |
| E — Hardening & proof | Security tests, staging E2E, a11y, log redaction audit | E2E report with pinned commits, 2-tab proof, header scan, independent review request | B-02, B-07 |

Each slice PR must cite the verified Matrix rows it implements, link tests to acceptance criteria, and must not reintroduce `localStorage` tokens, SDK non-rotation assumptions, or suffix path whitelists.

---

## 11. Traceability to risks

| Plan element | Mitigates | Evidence link |
|---|---|---|
| Memory-only access token | R-01, R-09 | V0.2 §4.1; Register D-01 |
| Storage adapter decision & no localStorage | R-01, R-09, R-24 | Register D-02/OD-AUTH-01 |
| Rotation validation + terminal 401 + no retry | R-02, R-03 | V0.2 §4.4; Matrix C-01 |
| Web Locks + single-flight + BroadcastChannel non-secret | R-02, R-26 | V0.2 §4.4/D-05 |
| Logout refresh-then-logout + unconfirmed copy | R-07, R-08 | V0.2 §4.5 |
| Change/Reset re-login + 503 retryable | R-16, R-18 | V0.2 §4.6 |
| Forgot gate + reset token stripping | R-11, R-13 | V0.2 §4.7/§4.9 |
| Redirect validator | R-18 | V0.2 §4.9 |
| Cache clear + epoch + tenant note | R-18, R-25 | V0.2 §4.11 |
| Adapter from verified contract / provenance checks | R-03, R-04 | V0.2 §6.2/D-14 |
| Staging smoke + parity | R-21, R-22 | Register B-07 |