# DEV-TASK-170 — React Authentication & Session Security Design

**Status:** Design candidate v0.1 — pending independent security review  
**Task:** [DEV-TASK-170 / Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)  
**Design target:** `Idevance/frontend` (React)  
**Reference implementation:** `Idevance/ai-pm-frontend` (Vue; evidence only)  
**Architecture dependency:** DEV-TASK-169 / Issue #58, especially OD-02=A and CR-03  
**Date:** 2026-12-27

---

## 1. Executive decision

The React frontend should implement authentication as a framework-native application capability, using the existing IAM service as the identity authority and the `ai-pm-frontend` implementation as a source of behavioral/API clues. Vue components, Pinia stores and router code must not be copied.

**Connected Authentication is not yet approved for implementation.** The reference frontend demonstrates a working client integration pattern, but the inspected client code alone does not prove the server-side token lifecycle, cookie behavior, refresh-token rotation/reuse detection, revocation guarantees, CSRF protections, tenant isolation or deployment security. The backend IAM implementation and deployment configuration were not directly inspected during this design pass. Those items remain explicit evidence gates rather than assumed facts.

The current reference stores both access and refresh tokens in `localStorage`. This is a compatibility precedent, not a security recommendation. A browser script executing in the application origin can read both values. Do not reproduce that storage choice without an explicit security decision.

### 1.1 Recommended direction

1. Keep the existing IAM Bearer access-token API direction (OD-02=A) as the compatibility baseline.
2. Prefer a server-supported **HttpOnly, Secure, SameSite refresh-cookie** with short-lived access tokens held only in memory. This keeps refresh credentials out of JavaScript while retaining Bearer access tokens for API calls. This requires confirmation or backend work; the inspected current client instead posts `refresh_token` in JSON and therefore does **not** establish cookie-refresh support.
3. Until cookie refresh or another reviewed credential-storage design is available, do not silently ship persistent refresh credentials in `localStorage`. A memory-only session can be used for isolated UI development, but it does not survive a page reload. Any persistent browser-readable refresh token option requires a documented threat assessment and explicit Owner/security acceptance.
4. Centralize refresh, request retry and unauthorized handling in one framework-independent transport/session module. React components must never implement refresh logic themselves.
5. Treat all authorization decisions as server-side. Client route guards are UX/navigation controls only.

### 1.2 Decisions vs unresolved items

| Topic | Design position | Status |
|---|---|---|
| IAM authority and Bearer access API | Reuse existing IAM contract where verified | Direction accepted (OD-02=A); backend evidence pending |
| React implementation | Native React/TypeScript; no Vue/Pinia migration | Confirmed |
| Access token storage | Memory-only target | Recommended |
| Refresh credential storage | HttpOnly Secure SameSite cookie target | Backend capability unverified; blocker |
| Browser-readable refresh token | Do not adopt by default | Requires explicit risk acceptance |
| Refresh concurrency | Single-flight per JS runtime; cross-tab coordination additionally required | Design requirement |
| Authorization | Backend-enforced; client guards are not security controls | Required |
| Auth API details | Use only verified backend/SDK contract | Several details pending source verification |
| Connected Auth implementation | Blocked pending independent review and closure of security gates | Current status |

---

## 2. Evidence reviewed and provenance

The following files were fetched from the default branch of `Idevance/ai-pm-frontend` on 2026-12-27. These are **frontend implementation evidence**, not authoritative proof of backend behavior.

| Evidence | What it establishes | What it does not establish |
|---|---|---|
| [src/api/auth.ts](https://github.com/Idevance/ai-pm-frontend/blob/main/src/api/auth.ts) | Client calls `iam.auth.login()` / `iam.auth.logout()`; forgot/reset-password use `POST /v1/iam/auth/forgot-password` and `POST /v1/iam/auth/reset-password`; invitation accept path and payload; login response fields consumed by client | Server implementation, exact SDK serialization, server-side validation, token revocation guarantees |
| [src/api/base/iam.ts](https://github.com/Idevance/ai-pm-frontend/blob/main/src/api/base/iam.ts) | `iam-services` SDK is used; base URL defaults to `/gw`; fetch is wrapped by `sessionFetch`; private registry dependency is documented | Registry availability to the React CI/build environment; exact SDK package API beyond usage |
| [src/api/base/session.ts](https://github.com/Idevance/ai-pm-frontend/blob/main/src/api/base/session.ts) | JSON refresh request to `/v1/iam/auth/refresh`; module-local single-flight; one retry after 401; whitelist semantics; global local clear on terminal unauthorized | Rotation/reuse detection, refresh token expiry, cross-tab coordination, server revocation, CSRF/CORS guarantees |
| [src/api/base/token-storage.ts](https://github.com/Idevance/ai-pm-frontend/blob/main/src/api/base/token-storage.ts) | Access, refresh, expiry and user are stored in `localStorage`; keys are `prism_access_token`, `prism_refresh_token`, `prism_expires_at`, `prism_user` | That localStorage is approved by security or safe against XSS |
| [src/api/base/self-service.ts](https://github.com/Idevance/ai-pm-frontend/blob/main/src/api/base/self-service.ts) | Client uses `GET/PUT /v1/iam/users/me`, `POST /v1/iam/auth/password`, `GET /v1/iam/auth/sessions`, `DELETE /v1/iam/auth/sessions/{id}` | Whether all endpoints are deployed/enabled in the target environment or their server authorization/audit semantics |
| [src/router/session-guard.ts](https://github.com/Idevance/ai-pm-frontend/blob/main/src/router/session-guard.ts) | Redirect accepts only a single-slash site-relative path; auth/design layouts are exempt from session-expiry navigation | Complete open-redirect defense at every redirect sink |
| [src/router/auth.ts](https://github.com/Idevance/ai-pm-frontend/blob/main/src/router/auth.ts) | Existing route names: login, setup, forgot/reset password, invitation, signing-in, session-expired, unauthorized | That every route belongs in React V1 |
| [src/stores/auth.ts](https://github.com/Idevance/ai-pm-frontend/blob/main/src/stores/auth.ts) | Reference store initializes signed-in state from stored user; profile refresh; sign-in/reset/sign-out behavior | That stored user data is authoritative or a valid authentication proof |
| [src/api/setup.ts](https://github.com/Idevance/ai-pm-frontend/blob/main/src/api/setup.ts) | First-admin setup uses `GET /v1/iam/auth/setup-status` and `POST /v1/iam/auth/register`; registration is intended only for empty user store | Whether the deployment is currently uninitialized |
| [src/views/auth/LoginView.vue](https://github.com/Idevance/ai-pm-frontend/blob/main/src/views/auth/LoginView.vue) | Login accepts username/account and password; remember-account is distinct from remembering a session; SSO is presented as unavailable | Any SSO capability |
| [src/views/auth/ForgotPasswordView.vue](https://github.com/Idevance/ai-pm-frontend/blob/main/src/views/auth/ForgotPasswordView.vue) | UI presents a generic “check email” result after request | Whether the backend response is enumeration-safe |
| [src/views/auth/ResetPasswordView.vue](https://github.com/Idevance/ai-pm-frontend/blob/main/src/views/auth/ResetPasswordView.vue) | Reset token is read from query parameter; reference UI has a 12-character + complexity rule | Backend password policy; safe handling/logging of reset tokens |
| [src/components/global/usermenu/UserMenuChangePasswordDialog.vue](https://github.com/Idevance/ai-pm-frontend/blob/main/src/components/global/usermenu/UserMenuChangePasswordDialog.vue) | Current password + new password + confirmation; client submits trimmed values; UI currently checks minimum 8 characters | Server password policy and whether password change revokes other sessions |
| [package.json](https://github.com/Idevance/ai-pm-frontend/blob/main/package.json) | `iam-services@1.10.1`, `file-services@1.10.1`, `@idevance/http` workspace dependency; pnpm 11; Node >=22.22.1 | React repository registry credentials/configuration and lockfile reproducibility |
| [vite.config.ts](https://github.com/Idevance/ai-pm-frontend/blob/main/vite.config.ts) | Dev `/gw` proxy targets `LMMS_GATEWAY_URL` or `http://127.0.0.1:3000`; proxy strips prefix | Production reverse-proxy routing, TLS, cookie domain/path/SameSite behavior |

### 2.1 Evidence limitations

The following are **not verified** from the inspected source:
- IAM backend route handlers, OpenAPI/schema definitions, DTO validators and integration tests.
- Exact `iam-services` method signatures and wire-level request/response mapping for login/logout/setup-status/register.
- Access/refresh token TTLs, signing/key rotation, refresh rotation, reuse detection, family revocation and concurrent refresh semantics.
- Whether logout revokes only the current session or all sessions; whether password change revokes existing refresh sessions.
- Whether forgot-password responses are uniform in status/body/timing and whether reset tokens are single-use, short-lived and invalidated after password change.
- Production gateway TLS, trusted origins, cookie policy, CSP, CORS, CSRF controls and subdomain topology.
- Whether IAM sessions are tenant-scoped or user-global, and the authoritative tenant membership/authorization model.

Do not promote any of these unknowns to facts in implementation or user-facing UI.

---

## 3. Current client behavior and identified risks

### 3.1 Token persistence

Reference behavior:
- Access token, refresh token, expiry timestamp and user snapshot are written to `localStorage`.
- Auth store treats the existence of a stored user as initial `signed_in`.
- Router checks token presence, not validity; HTTP layer later attempts refresh.

Risk:
- Any successful same-origin script execution (including XSS or compromised third-party script) can read access and refresh credentials.
- A stored user snapshot is presentation data, not proof of a live server session.
- A failed refresh can leave application boot/routing behavior inconsistent if the UI trusts the stored user before server validation.
- `localStorage` persists beyond tab close and is shared by same-origin tabs.

**Required React correction:** startup state must be `initializing` / `unknown`, never authenticated solely because a cached user exists. Resolve the session with the server before protected application content is considered authenticated.

### 3.2 Refresh flow

Reference behavior:
1. Send original request.
2. On 401, skip refresh for listed auth endpoints.
3. If the request had no Authorization header, return 401 unchanged.
4. Otherwise call refresh endpoint using stored refresh token.
5. One promise is shared within this JS module instance.
6. Retry original request once with new access token.
7. If refresh fails or retry returns 401, clear local credentials and notify listeners.

Risks / gaps:
- Single-flight is per module/runtime only. Separate tabs can concurrently use a rotating refresh token.
- No demonstrated cross-tab lock or coordination.
- A retry of a non-idempotent request can duplicate a write if the server processed the original request but its response was transformed into 401 by an intermediary or if semantics are unusual. Retry policy must be explicit and endpoint-aware.
- Refresh result accepts missing `expires_in` as zero and missing refresh token as “keep old token”; these permissive defaults can conceal contract drift.
- Auth whitelist uses URL suffix matching; exact URL/path normalization should be used in React transport to avoid ambiguous path matches.
- Logout and password endpoints are whitelisted from refresh/unauthorized handling; exact behavior should be preserved only after verifying intended server semantics.

**Required React correction:** validate refresh response strictly; never invent a zero TTL or silently assume rotation behavior. Retry at most once and only where request replay is safe or where the transport can replay the exact request body without side effects. A second 401 is terminal. Use an exact origin + normalized pathname allowlist.

### 3.3 Session state and profile

Reference behavior:
- Stored user is used as initial signed-in snapshot.
- `GET /v1/iam/users/me` refreshes profile.
- If profile fetch fails, reference store keeps the snapshot and marks profile fresh.

Risks:
- The snapshot can be stale or tampered with and must not grant authorization.
- Profile failure should not silently convert an unverified startup into an authenticated session.
- Client roles/permissions are hints for UI only; all protected actions must be authorized by backend.

**Required React correction:** distinguish authentication state from profile-loading state. Authentication must be established by a successful server session validation/refresh; profile loading may fail independently with an explicit degraded state, but must not fabricate roles or permissions.

### 3.4 Logout and terminal unauthorized

Reference behavior:
- Logout calls IAM SDK, ignores remote failure, then clears local storage.
- Terminal unauthorized clears local credentials and notifies app consumers.
- Session-expiry redirect is suppressed on auth and design layouts.

Required behavior:
- Local credential clearing must happen immediately on user-initiated logout, even if remote revocation is unavailable.
- Remote logout/revocation must be attempted and its outcome recorded; UI must not imply remote revocation succeeded when it did not.
- A terminal unauthorized state clears local user/profile/context caches and returns to login with a validated redirect.
- Remote logout endpoint semantics and idempotency need backend confirmation.
- If logout fails offline, the local app still becomes signed out; document that server-side revocation may not have happened and rely on token expiry/revocation policy until connectivity returns.

---

## 4. Target security architecture

### 4.1 Preferred credential model

**Preferred target (requires backend capability confirmation/change):**
- Access token: short-lived, held in memory only; sent as `Authorization: Bearer <token>`.
- Refresh credential: Secure + HttpOnly + SameSite cookie scoped narrowly to the IAM refresh endpoint (or a same-origin BFF session cookie).
- Cookie-based refresh must be protected by strict Origin validation and an explicit CSRF defense appropriate to the deployment. SameSite is defense-in-depth, not the only CSRF control.
- TLS is mandatory end-to-end; production must not send credentials over plaintext HTTP.
- No token or password in URL, query string, fragment, browser history, analytics, telemetry or logs.

This model is **not proven available** by the current frontend source. The inspected implementation instead sends `{ refresh_token }` in a JSON body. The backend team must confirm whether cookie refresh can be supported without changing the existing access-token API. If not, present a separate documented option and threat assessment; do not quietly persist refresh tokens in localStorage.

### 4.2 Alternative if existing JSON refresh contract must remain

If the backend cannot provide an HttpOnly refresh cookie, security review must compare:
- Memory-only access + refresh token (best browser exposure profile, but no reload recovery).
- Per-tab `sessionStorage` refresh token (survives reload in that tab but remains JavaScript-readable and vulnerable to XSS; does not provide durable cross-tab sessions).
- `localStorage` refresh token (durable and cross-tab visible but the broadest persistence/XSS exposure; not recommended absent explicit risk acceptance).

No browser-readable option is “XSS safe”. If selected, require:
- Short refresh-token lifetime and server-side rotation/reuse detection, with family/session revocation.
- Strict CSP (prefer nonce/hash; avoid unsafe-inline/eval), Trusted Types where practical, dependency/script inventory and supply-chain controls.
- No third-party scripts on authenticated origins unless explicitly reviewed.
- TLS, secure deployment headers and safe error/logging behavior.
- Explicit Owner/security risk acceptance tied to the exact storage choice and residual exposure.
- Clear logout and password-change revocation semantics.
- Security tests proving refresh replay/reuse behavior and session invalidation.

### 4.3 Auth state machine

React Auth Provider must expose a finite state, not infer it from token presence:

| State | Meaning | Allowed transition |
|---|---|---|
| `initializing` | App is checking for an existing server session | `authenticated`, `anonymous`, `unavailable` |
| `anonymous` | No usable session; no protected user context | `authenticating` |
| `authenticating` | Login request in progress | `authenticated`, `anonymous`, `unavailable` |
| `authenticated` | Server has established/validated the session | `refreshing`, `signing_out`, `anonymous`, `unavailable` |
| `refreshing` | One refresh operation is in progress | `authenticated`, `anonymous`, `unavailable` |
| `signing_out` | Local sign-out committed; remote revocation attempt in progress | `anonymous` |
| `unavailable` | Cannot establish whether a session exists due to network/service failure | retry / explicit retry UI; never treat as authenticated |

Rules:
- Protected routes remain in a neutral loading boundary while `initializing`; do not flash protected content.
- `unavailable` is not `authenticated` and not necessarily `anonymous`; offer retry and safe sign-in navigation.
- A cached profile can be shown only as non-authoritative placeholder data if product UX requires it; it must not unlock protected routes or actions.
- All transitions that clear auth also clear user profile and any user-scoped caches.
- Prevent stale async login/refresh responses from restoring a session after logout; use an auth-generation/session epoch and ignore responses from older generations.

### 4.4 Refresh algorithm

1. Each API request obtains the current in-memory access token from one session service.
2. On an authenticated request's 401, check exact request origin/path against an explicit no-refresh endpoint set.
3. If refresh is already running in this runtime, await the same promise.
4. Otherwise acquire cross-tab coordination (Web Locks API where supported, with a safe fallback/limitations documented) and re-check whether another tab has refreshed the session.
5. Perform one refresh call using the approved cookie or JSON contract.
6. Validate the complete response schema, token type and expiry bounds. Reject malformed or incomplete responses; do not substitute defaults.
7. Replace access token atomically; if refresh credential rotation is part of the server contract, replace it atomically too.
8. Retry the original request at most once. Do not retry non-replayable bodies or unsafe operations unless the backend provides an idempotency guarantee and the request carries an idempotency key.
9. On refresh rejection/expiry/reuse detection, clear session state and all user-scoped caches, broadcast a non-secret “session ended” event to other tabs, and transition to `anonymous`.
10. On network failure, transition to `unavailable` (not automatically to `anonymous`) unless the server definitively rejects the refresh credential. Do not create refresh retry storms.

Cross-tab coordination must never broadcast tokens. Broadcast only non-secret state changes such as `session-updated` or `session-ended`. The server remains the source of truth.

### 4.5 CSRF, CORS and origin boundaries

- Bearer tokens manually attached in Authorization headers are not automatically ambient browser credentials; cookie-based refresh is ambient and needs CSRF protection.
- For cookie refresh: validate `Origin` against an explicit allowlist; use an anti-CSRF token or another reviewed mechanism; set `Secure`, `HttpOnly`, narrow `Path`, and an appropriate `SameSite` value; do not use wildcard credentialed CORS.
- Allow only known frontend origins; `Access-Control-Allow-Credentials: true` must be paired with exact origins, never `*`.
- Ensure gateway strips untrusted forwarded headers and only trusts configured proxy hops.
- Do not use `GET` for state-changing auth operations.
- Confirm whether `/gw` is same-origin in production; dev proxy behavior does not establish production behavior.

### 4.6 XSS and frontend supply chain

- Keep tokens out of DOM, React props rendered into HTML, error objects, logs, URL state, query strings, telemetry and crash reports.
- Avoid dangerouslySetInnerHTML for authenticated surfaces; sanitize any unavoidable rich content with a reviewed sanitizer.
- Apply CSP with nonce/hash strategy; avoid broad `unsafe-inline` and `unsafe-eval`.
- Use a strict dependency policy and lockfile; audit runtime dependencies and any third-party scripts.
- Do not persist passwords or reset/invitation tokens. Reset tokens in query strings must be removed from the address bar promptly after parsing (e.g. replaceState), never logged, and must not be sent as referrer data.
- Use `Referrer-Policy: no-referrer` on reset/invitation entry pages or equivalent route-level protection, and avoid loading third-party resources there.

### 4.7 Redirect safety

- Accept only a same-origin relative path beginning with exactly one `/`.
- Reject `//`, backslashes, control characters, encoded scheme/authority tricks, absolute URLs, protocol-relative URLs and paths that normalize outside the application base.
- Parse and normalize using the URL API against the current origin, then verify the resulting origin is unchanged and path is within the app base.
- Apply the same validation at login submit, route guard, post-login navigation and any server callback. Never pass arbitrary redirect values directly to `location.href`.
- Invalid or absent redirect falls back to the approved default workspace route.

### 4.8 Password and recovery

- Login: username/account + password; do not assume email login unless the backend contract confirms it.
- Change password: current password + new password + confirmation in UI; only current and new password are sent. Do not trim or transform passwords unless the IAM contract explicitly defines that behavior; whitespace may be a valid password character.
- Forgot password: email request; UI must always show the same generic acknowledgement regardless of whether the account exists. Backend must enforce equivalent response shape/status and avoid timing/account enumeration.
- Reset password: one-time, short-lived token; never store it. Parse from URL, remove it from history, submit token + new password in request body, then navigate to login. Backend must invalidate token after use and define session revocation.
- Password policy is server-authoritative. Reference client behavior is inconsistent: change-password UI checks >=8 characters, reset UI checks >=12 plus lower/upper/digit/symbol. Do not encode either as authoritative until backend policy is verified. Client validation mirrors the confirmed server policy.
- After password change/reset, backend must specify whether all refresh sessions are revoked. Recommended security behavior is revoke all sessions except an explicitly retained current session only if that is a deliberate product policy; otherwise force reauthentication everywhere.
- First-admin setup is not general self-registration. Existing reference says setup-status/register are intended only for an empty IAM user store. Do not add public sign-up.
- SSO is not part of this scope and the reference UI explicitly reports it unavailable.

---

## 5. IAM API inventory (frontend-observed; server verification pending)

| Capability | Client-observed method/path | Client-observed payload/response | Confidence / required action |
|---|---|---|---|
| Login | SDK `iam.auth.login()` (described as `/v1/iam/auth/login`) | `{ username, password }`; response consumed as `access_token, refresh_token, expires_in, user` | Frontend-observed only; inspect SDK and backend DTO |
| Refresh | `POST /v1/iam/auth/refresh` | `{ refresh_token }`; response consumed as `access_token`, optional `refresh_token`, optional `expires_in` | Frontend-observed only; rotation/TTL semantics unknown |
| Logout | SDK `iam.auth.logout()` (auth logout path whitelisted) | No payload visible in app code | Inspect SDK/backend; revocation scope unknown |
| Current profile | `GET /v1/iam/users/me` | `SelfProfile` fields: id, username, email, phone, nickname, avatar, status, verification flags, timestamps | Frontend-observed only; verify backend DTO |
| Update profile | `PUT /v1/iam/users/me` | `{ nickname?, avatar? }` | Not required for first authentication slice unless profile editing is explicitly included |
| Change password | `POST /v1/iam/auth/password` | `{ old_password, new_password }` | Frontend-observed only; verify policy and session revocation |
| Forgot password | `POST /v1/iam/auth/forgot-password` | `{ email }` | Frontend-observed only; verify anti-enumeration behavior |
| Reset password | `POST /v1/iam/auth/reset-password` | `{ token, new_password }` | Frontend-observed only; verify token lifecycle |
| List sessions | `GET /v1/iam/auth/sessions` | Array with id, user_id, client_ip, user_agent, created_at, expires_at, is_current | Existing client feature; not required for minimum V1 UI unless Owner adds it |
| Revoke session | `DELETE /v1/iam/auth/sessions/{id}` | No body | Existing client feature; verify authorization and current-session behavior |
| Setup status | SDK `iam.auth.setupStatus()` (described as `GET /v1/iam/auth/setup-status`) | `setup_required, user_count` | First-admin bootstrap only; verify public route and error behavior |
| First-admin registration | SDK `iam.auth.register()` (described as `POST /v1/iam/auth/register`) | `username,password,nickname,email?` | Bootstrap only; not self-service signup |
| Accept invitation | `POST /v1/iam/auth/invitations/accept` | `{ token, new_password, nickname? }`; response consumed as session | Not included in minimum first slice unless invitation flow is separately accepted |

**Contract rule:** the implementation team must not code directly from this table as if it were an OpenAPI specification. First obtain exact SDK type definitions and backend route/DTO evidence. Where those disagree with the app wrapper, record the discrepancy and stop for resolution.

---

## 6. React integration design

### 6.1 Module boundaries

Suggested framework-native structure (names illustrative; adapt to existing repository conventions):

- `src/auth/contracts/`: verified DTOs, error codes and schema validators.
- `src/auth/api/`: thin IAM adapter; one place for base URL and SDK integration.
- `src/auth/session/`: token/session service, refresh single-flight, cross-tab coordination, logout/unauthorized lifecycle.
- `src/auth/state/`: AuthProvider, reducer/state machine and typed hooks.
- `src/auth/routes/`: route metadata/guards and redirect validator.
- `src/pages/auth/`: Login, ForgotPassword, ResetPassword, SessionExpired, Unauthorized (only confirmed routes).
- `src/features/account/`: current-user display and change-password UI.
- `src/app/ProtectedAppBoundary.tsx`: blocks protected shell until auth state resolves.

Do not create a second independent token store in page components, API clients or the AI Chat feature. All authenticated HTTP clients must receive credentials through the same session service.

### 6.2 Provider contract

Illustrative public interface:

```ts
type AuthStatus =
  | "initializing"
  | "anonymous"
  | "authenticating"
  | "authenticated"
  | "refreshing"
  | "signing_out"
  | "unavailable";

interface AuthContextValue {
  status: AuthStatus;
  user: PublicUser | null;
  signIn(input: { account: string; password: string }): Promise<void>;
  signOut(): Promise<void>;
  retrySession(): Promise<void>;
  refreshProfile(): Promise<void>;
  changePassword(input: {
    currentPassword: string;
    newPassword: string;
  }): Promise<void>;
}
```

- Never expose raw refresh tokens through React context, props or hooks.
- Access token retrieval is an internal transport concern, not a UI API.
- `user` is populated from server-confirmed login/session data and refreshed profile data.
- Roles/permissions in the client are display hints only; backend authorization is mandatory.
- Do not include remembered account in the Auth Provider; it is a separate convenience preference and must not imply session persistence.

### 6.3 Route behavior

- Public: login, forgot password, reset password, session expired, unauthorized. First-admin setup is conditional on verified setup-status and separately scoped.
- Protected: Product/Project workspace, AI Chat, Goal-chat and all authenticated application routes.
- While `initializing`, render a neutral boot boundary; do not render protected page content.
- If `anonymous`, redirect to login with a validated internal redirect.
- If `unavailable`, show retry/network state; do not loop redirects.
- After login, validate redirect and navigate; otherwise go to default workspace.
- If a signed-in user visits login, navigate to default workspace only after session is server-confirmed.
- Route protection never replaces API authorization.

### 6.4 Integration with existing React Shell and domain

- Integrate at the application root around the existing App Shell; do not redesign the four-region Shell in this task.
- Preserve the current AI Chat Scope model. Authentication identity is separate from Product/Project OwnerScope.
- A Product/Project switch is not a login/logout operation. It must not silently mutate IAM identity.
- If backend authorization is tenant-scoped, every request must carry the server-defined tenant/context selector and the backend must validate membership. The client must clear user-scoped data when identity changes, but must not infer tenant authorization from route state.
- Goal-chat remains a separate domain entry. Do not reuse Goal-chat state as auth state.
- Context Panel Sources/Results/Actions and AI Chat messaging remain disconnected and out of scope.

---

## 7. User-facing behavior and V1 scope

### V1 authentication slice (after design acceptance)

1. Login page + real login API.
2. Auth Provider and explicit startup/session state.
3. Session restore using the approved server contract and credential-storage model.
4. Centralized refresh/retry/terminal unauthorized handling.
5. Protected routes and safe redirect.
6. Logout.
7. Current user profile retrieval/display.
8. Change password.
9. Forgot password and reset password, **only if backend contracts are verified and deployed**.

### Explicitly excluded unless separately authorized

- SSO / OAuth provider setup.
- Self-service registration (except a separately confirmed first-admin bootstrap requirement).
- Invitation acceptance workflow.
- Session management UI / revoke-other-session controls.
- Profile editing and avatar upload.
- AI Chat message API, streaming, Tool Calling and Human Gate.
- Backend IAM implementation changes, schema migrations, deployment and production cutover.

### UX states

- Login: idle, submitting, invalid credentials, network/service unavailable.
- App boot: restoring, authenticated, anonymous, service unavailable.
- Session: refreshing, expired, signed out.
- Forgot password: submitting, generic acknowledgement (same response for existing/non-existing account), retryable service error without account disclosure.
- Reset password: invalid/expired token, submitting, success, service error.
- Change password: client validation, submitting, success, incorrect current password, policy rejection, service error.
- Logout: local signed-out state immediately; remote revocation outcome must not be misrepresented.

---

## 8. Security gates and unresolved questions

These must be answered with authoritative backend/deployment evidence before Connected Authentication is unblocked.

| ID | Gate / question | Required evidence | Blocks |
|---|---|---|---|
| SEC-01 | Can IAM refresh use HttpOnly Secure SameSite cookie while retaining Bearer access tokens? If not, what credential storage is approved? | Backend handler/config/tests + security decision | Persistent session implementation |
| SEC-02 | Access/refresh TTLs, rotation, reuse detection, revocation family semantics? | IAM implementation, tests and config | Refresh/session restore |
| SEC-03 | Exact login/refresh/logout wire DTOs and SDK type/version | SDK declarations + backend DTO/OpenAPI/tests | IAM adapter |
| SEC-04 | Logout revokes which server session(s)? What happens when offline? | Backend implementation/tests | Logout completion claims |
| SEC-05 | Password change/reset revokes existing sessions? | Backend behavior/tests | Password flows |
| SEC-06 | Forgot-password anti-enumeration and reset-token expiry/single-use? | Backend handler/tests | Forgot/reset flows |
| SEC-07 | CSRF, CORS, Origin validation, cookie attributes and production gateway topology? | Deployment config + integration test | Cookie refresh |
| SEC-08 | CSP, Trusted Types, third-party scripts and production security headers? | Production config + browser verification | Browser-readable token risk acceptance |
| SEC-09 | Tenant/workspace membership model and cache isolation? | IAM/domain contract + API authorization tests | Protected workspace integration |
| SEC-10 | Multi-tab refresh coordination and refresh-token rotation race semantics? | Backend rotation contract + browser integration test | Persistent cross-tab session |
| SEC-11 | `iam-services` private registry access in frontend CI and reproducible lockfile? | CI secret/config proof + clean install | Build integration |
| SEC-12 | Actual IAM environment base URL and gateway routing in dev/staging/prod? | Deployment manifests and smoke tests | Environment connection |
| SEC-13 | Password policy and normalization rules? | Backend validator + tests | Client validation |
| SEC-14 | Setup-status/register public exposure and bootstrap closure behavior? | Backend route/guard tests | First-admin setup UI (if required) |

### Owner/security decisions required

1. Approve the credential-storage model after SEC-01/02/07 evidence. Recommended target is HttpOnly refresh cookie + memory-only access token.
2. If backend changes are not possible, explicitly choose whether to accept browser-readable refresh-token residual risk, with a precise storage choice and compensating controls. No default assumption.
3. Confirm whether V1 includes first-admin setup or only login for already-provisioned accounts.
4. Confirm whether session management (list/revoke sessions) is excluded from V1; this design excludes it by default.
5. Confirm password policy only after backend evidence; the two reference UI rules are inconsistent.

---

## 9. Implementation sequence after acceptance

**Do not begin until independent review passes and SEC-01/02/07/09/11/12 blockers have owners and approved dispositions.**

| Slice | Work | Exit evidence |
|---|---|---|
| A — Contract & dependency | Pin IAM SDK/API types, configure private registry safely, verify gateway environment | Clean CI install; contract tests; no secrets in repository |
| B — Session core | Auth state machine, credential storage adapter, refresh coordination, unauthorized lifecycle | Unit tests for state transitions, refresh single-flight, stale-response race, malformed response and logout |
| C — Login & routing | Login UI, startup restore, protected boundary, redirect validator, logout | Browser tests for cold start, valid/invalid login, reload, expired session, redirect attacks |
| D — Profile & password | /me display, change password, forgot/reset flows | API contract tests, form tests, enumeration-safe UI behavior |
| E — Hardening | CSP/security headers, CSRF/CORS, cross-tab, revocation, tenant/cache isolation | Security review, deployment verification and browser integration evidence |

### Required tests

- Auth state machine: all legal transitions; stale refresh/login response after logout cannot restore state.
- Refresh: one request per runtime under concurrent 401s; cross-tab race; malformed response; expired/reused refresh token; network outage; one retry maximum.
- Request replay: unsafe/non-replayable request is not replayed unless idempotency guarantees exist.
- Redirect: reject `//evil.example`, absolute URLs, backslash forms, encoded authority/scheme tricks, control characters and outside-base paths.
- Startup: cached profile alone never unlocks protected routes.
- Logout: local state/caches clear immediately; remote failure is accurately represented.
- Cross-context: switching Product/Project does not change identity; changing user clears user-scoped caches.
- Password: no password or reset token in logs, URLs after parsing, analytics or persisted storage.
- Forgot password: identical user-facing acknowledgement for known and unknown accounts.
- Accessibility: keyboard operation, labels, error announcements, focus handling and responsive layouts.
- CI: clean install from lockfile with required private registry access; no credential material committed.

---

## 10. Final status

**Design candidate v0.1 is ready for targeted independent review, not yet accepted.**

- The React-native integration model is defined.
- Frontend-observed API paths and payloads are inventoried with provenance.
- Current localStorage persistence is explicitly identified as a risk, not copied as an approved decision.
- Cookie-refresh support, backend token semantics, production security controls, tenant isolation and private SDK CI access remain unverified.
- Connected Authentication remains **BLOCKED** until the independent review passes and the security gates are resolved.
- No implementation repository, backend API/schema, dependency, deployment or production entrypoint is changed by this design.

