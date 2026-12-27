# DEV-TASK-170 — React Authentication & Session Security Design

**Version:** V0.2 candidate (supersedes [V0.1](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md); V0.1 kept as historical baseline)
**Status:** Design candidate — submitted for independent targeted review. **Not an approval; Connected Authentication remains BLOCKED.**
**Task:** [DEV-TASK-170 / Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Design target:** `Idevance/frontend` (React; commit `1943af3de255cc8d052484d6cfa2ec4a38880a7e` — bootstrap only)
**Reference implementation:** `Idevance/ai-pm-frontend` (Vue; commit `0d314bfbf97491f30b6f740fa915785c638d4109`) — evidence only, never backend authority
**Architecture dependency:** DEV-TASK-169 V0.2 (OD-02=A; Session-Auth Security Gate)
**Date:** 2026-12-27
**Companions:** [IAM API Contract Evidence Matrix](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) · [Security Risks and Decisions Register](SECURITY-RISKS-AND-DECISIONS-REGISTER.md) · [React Authentication Implementation Plan](REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md) · [Independent Targeted Review Brief](INDEPENDENT-TARGETED-REVIEW-BRIEF.md)

---

## 0. What changed from V0.1

V0.1 deliberately listed backend behavior as unverified. Phase 1 of this revision inspected the real IAM/gateway source, tests, deployment manifests and the published SDK. The following V0.1 assumptions are now **resolved or corrected**:

| Topic | V0.1 | V0.2 verified position | Evidence (Matrix) |
|---|---|---|---|
| HttpOnly refresh cookie | Target, capability unverified | **Not supported today.** IAM accepts/returns JSON refresh tokens only; gateway/iam have no cookie, CORS, CSRF or Origin handling | SEC-Q13..Q17 |
| Refresh rotation & replay | Unknown, "do not assume" | **Rotates every refresh; single-use; replay revokes ALL user refresh sessions (no family) and stamps `perm_epoch`** | SEC-Q04..Q06 |
| Refresh TTL | Unknown | **Hard-coded 30 days sliding**; config `refresh_token_ttl_days: 7` is dead config | SEC-Q03, C-02 |
| Logout | Unknown scope | **Revokes ALL user refresh tokens** (all devices) + blacklists caller `jti` best-effort; requires **currently valid access token**; expired access token → `401` with **no** revocation | SEC-Q07 |
| Change password | Unknown | Updates hash, sets `password_expired_at = now+90d`, revokes **all** refresh tokens, stamps `perm_epoch` (gateway rejects old access token; fail-closed 503 on Redis error) | SEC-Q08/Q09 |
| Reset password | Unknown | Token 30-min TTL, single-use conditional consume, prior tokens consumed on reissue, password reset, all refresh revoked, `perm_epoch` stamped | SEC-Q10 |
| Forgot password | Unknown | Unknown/disabled email → 204; existing email with mail unconfigured → **500 `IAM_EXT_9201`**, delivery failure → **502 `IAM_EXT_9202`** → enumeration hazard in current deployment (no SMTP env, no config mount, default `smtp.host: ""`) | SEC-Q11, R-11 |
| Login | Email/login details unclear | `POST /v1/iam/auth/login` JSON `{username, password, tenant_slug?}`; email login rejected; all credential/user/tenant failures collapse to `401` plain text `invalid credentials` | API-01 |
| CORS / topology | Unknown | No CORS/OPTIONS in gateway or IAM → **browser must call same-origin `/gw` reverse proxy**; documented deployment is **plaintext HTTP**, no security headers, no CSP/Referrer-Policy | SEC-Q14..Q17 |
| SDK | Exact types unknown | Published `iam-services@1.10.1` inspected; **its README/types claim IAM refresh does not rotate — contradicted by backend source + tests**; package provenance untagged, registry HTTP and lockfile lacks integrity | SEC-Q26/Q27, C-01/C-07 |
| Tenant | Unknown | One login = one IAM tenant (`tenant_slug` default `"default"`, JWT `tid`); ai-pm mirrors `tid` 1:1 into `core.tenant`; Product/Project are tenant-scoped; no tenant switch in session | SEC-Q22 |
| Profile | Unknown | `/iam/users/me` returns `UserResponse` **without** `roles`/`permissions`; roles/permissions only in login/refresh `UserInfo` | API-05, C-05 |
| Password policy | Unknown | Server enforces length only: new ≥8, old ≥6, max 128; no complexity rule; 90-day expiry on change | SEC-Q21, R-15 |

---

## 1. Executive decision

The React frontend implements authentication as a framework-native application capability on top of the existing IAM identity authority and api-gateway (`/gw`, same-origin reverse proxy). React code is written from the verified backend contract — **never** copied from Vue/Pinia, and **never** from the published SDK's inaccurate refresh documentation.

**Connected Authentication is NOT approved for implementation.** This revision closes the "backend unknown" evidence gap but exposes concrete blockers that are architectural, not merely documentary:

1. **B-01 — No HttpOnly refresh cookie and no CORS/CSRF/Origin controls exist in IAM/gateway.** The only server-supported refresh contract is a JSON body carrying the refresh token. There is no way for the browser to hold the refresh credential outside JavaScript today.
2. **B-02 — The documented deployment is HTTP-only, without TLS or security headers.** `Secure` cookies are impossible, and tokens/passwords travel in clear over the network.
3. **B-03 — Refresh rotation plus user-wide replay revocation makes naive multi-tab refresh destructive.** Any duplicate use of a consumed refresh token logs the user out on **all** devices. A strict single-flight/cross-tab protocol is mandatory, and a browser proof is required before enabling persistent sessions.
4. **B-04 — Forgot Password is account-enumerable in the current documented deployment** (500 for existing email vs 204 for unknown when mail is unconfigured/failing). The feature must stay hidden/disabled until the backend and deployment are fixed.
5. **B-05/B-06 — React App Shell does not exist yet and SDK provenance/documentation is defective** (untagged `1.10.1`, HTTP private registry, no lockfile integrity, wrong rotation note).
6. **B-07 — Runtime parity is unverified** (source equals documented image short SHA, but no live probe was run).

### 1.1 Decisions (summary; full rationale in the Register)

- **Access token:** memory only; never persisted, never in URL/logs; attached as `Authorization: Bearer`.
- **Refresh token:** the server gives only JSON. **Target architecture** is an HttpOnly + Secure + SameSite refresh cookie issued/rotated by IAM/gateway, with Origin/CSRF validation — requires backend and TLS work (B-01/B-02). **Until then, persistent browser-readable refresh storage is NOT approved by default.** Owner decision `OD-AUTH-01`: A) block persistent sessions until cookie+TLS; B) memory-only refresh (reload requires login); C) interim per-tab `sessionStorage` with rotation-safe protocol, strict locks and written risk acceptance. `localStorage` is rejected for React V1 regardless.
- **Refresh protocol:** capture the returned rotated `refresh_token` on every refresh and atomically replace the stored one; reject malformed responses; any refresh `401` is terminal anonymous (no retry with the same token); single-flight per tab + cross-tab lock (Web Locks) + BroadcastChannel for non-secret `session-ended` only.
- **Logout:** server revokes all sessions of the user; refresh first if access token is expired so the request can authenticate; report "revocation unconfirmed" if not 204; UI copy states all-device sign-out.
- **Change/Reset password:** ends all sessions; force re-login with explicit notice; never auto re-login.
- **Same-origin only** via `/gw`; never use `?token=` query transport; never cross-origin API base.
- **Forgot Password gated** until B-04 fixed; Reset page strips `?token=` via `history.replaceState` before any other work.
- **No Vue/Pinia migration; no AI Chat/Streaming/Tool Calling/Human Gate in this task.**

---

## 2. Authority and provenance

Authoritative implementation source: `Idevance/infra` @ `2f5057a6304d24be6f190429f03da6c644a07299` (`services/iam-service`, `services/api-gateway`, `libs/jwt-ctx`, `libs/common-error`, `sdk/iam-services`, `examples/docker-deploy-full`). Documented deployment: `Idevance/deploy` @ `751a5bfc9d2b7274fd7ddc1b4d21248dd7cc518f` (`scenarios/single-node-all-in-one`), whose latest deploy record identifies `iam-service:git-2f5057a` (short SHA match). Consumer: `Idevance/ai-pm` @ `05cbe10f7d5f5ba563361345653bb682d8cdc5db`. Reference client: `Idevance/ai-pm-frontend` @ `0d314bfbf97491f30b6f740fa915785c638d4109`. Published SDK: `iam-services@1.10.1` tarball SHA-1 `25378378547c38ae7c61c560f00e4e72e8dc98bd` from private registry `http://10.1.1.12:14873/`.

Full pinned URLs, line-level evidence, tests, conflict register (C-01..C-07) and UNKNOWN list (U-01..U-10) are in the [Evidence Matrix](IAM-API-CONTRACT-EVIDENCE-MATRIX.md). This design makes **no** runtime probe claim (U-01).

---

## 3. Verified backend and deployment baseline

### 3.1 Login

`POST /gw/v1/iam/auth/login` → gateway public route → `POST /iam/auth/login`.
Request `{ username, password, tenant_slug? }`; `tenant_slug` defaults `"default"`. Login accepts **only username** (email is a different field → 422 from serde; deployment record deviation #3). The handler does not call DTO validator; service matches tenant `status = 'active'` and username, verifies password hash, checks `password_expired_at < now`, loads roles/permissions. Any failure maps to `401` plain-text `invalid credentials` — good anti-enumeration, but UI cannot distinguish disabled/expired/tenant-unknown; must not try.
Response `200` JSON: `{ access_token, refresh_token, token_type: "Bearer", expires_in, user: { id, username, nickname, email?, phone?, avatar?, roles[], permissions[] } }`. Default `expires_in = 900` (15 min).

### 3.2 Access token

Short-lived JWT (default 15 min) verified by gateway via JWKS. Claims include `sub`, `jti`, `tid` (i64 tenant), `ct` (cross-tenant), `username`, `roles`, `permissions`. Gateway protected-route checks: signature/exp, non-refresh scope/purpose, audience isolation, `tid` presence, Redis blacklist (fail closed 503), `perm_epoch` freshness (fail closed 503). Gateway also accepts access tokens via `?token=` query parameter — React must **never** use it (R-12). iam-service's own `Principal` extractor checks signature/exp only; it is acceptable solely because iam-service is not published outside the gateway in the documented deployment (R-16 guardrail).

### 3.3 Refresh token — rotation, replay, lifetime, family

- Format: opaque `nanoid(64)`; DB stores only SHA-256 hash. Table `iam_refresh_tokens` has **no family/session-chain column**.
- Lifetime: **hard-coded 30 days** at issuance, sliding (every refresh issues a new 30-day token). Config `refresh_token_ttl_days: 7` is unused (C-02/R-06).
- Rotation: every refresh atomically revokes the presented row (`UPDATE ... WHERE revoked = FALSE`) and inserts a new token. `affected == 0` is treated as replay.
- Replay detection: replay of a revoked token (or losing a race) revokes **all** active refresh tokens of that user and stamps `perm_epoch`; response is `401` plain text `token expired` (indistinguishable from ordinary expiry/revocation). **There is no session family.**
- Refresh response is the full `LoginResponse` including a new `refresh_token` and fresh `user` (roles/permissions may change).
- **SDK conflict:** published `iam-services@1.10.1` README and `types.d.ts` tell consumers "IAM refresh token does not rotate; do not overwrite the stored value." This is factually wrong against backend source and `refresh_rotation_fix_e_test.rs`. React treats the backend as authority (C-01).

### 3.4 Logout

`POST /gw/v1/iam/auth/logout` requires Bearer (valid, unexpired access token). Handler revokes **all** non-revoked refresh tokens of the user ("all devices/browsers"), then best-effort blacklists the caller's access `jti` for the remaining access TTL. If the access token is expired, `Principal` rejects with `401` **before** the handler → no server revocation. Blacklist write failure is logged/swallowed → current access token can remain valid up to 15 min (gateway Redis read failures fail closed 503).

### 3.5 Change password

`POST`/`PUT /gw/v1/iam/auth/password` (Bearer), body `{ old_password, new_password }`; validation: old 6–128, new 8–128, no complexity rule. On success: new hash, `password_expired_at = now + 90 days`, **all user refresh tokens revoked**, `iam.permission.changed` outbox event, after commit best-effort Redis `perm_epoch` stamp. Old access tokens are then rejected by gateway (`401 permissions changed, re-authenticate`, or `503` if Redis unavailable). Current session is not preserved.

### 3.6 Sessions list/revoke (out of V1)

`GET /iam/auth/sessions` lists active refresh rows; `is_current` is hard-coded `false`. `DELETE /iam/auth/sessions/{id}` revokes one refresh row with owner/tenant checks (IDOR test exists) but does not blacklist its access token. Not suitable for V1 session-management UI (R-17, D-15).

### 3.7 Forgot password / Reset password

- `forgot-password`: body `{ email }` validated as email (400 otherwise). Unknown/disabled account returns `204` before mail check. Existing active account creates a hashed token (`nanoid(64)`, TTL 30 min, consumes any earlier unconsumed reset token for that user) and sends `{public.base_url}/auth/reset-password?token={token}`. If SMTP is not configured → `500 IAM_EXT_9201`; delivery failure → `502 IAM_EXT_9202`. **In the documented single-node deployment iam-service has no SMTP env and no `CONFIG_PATH` mount**, so the seeded default `smtp.host: ""` applies and `IAM_PUBLIC_BASE_URL` is not set (default `http://127.0.0.1:8848`): existing accounts produce 500, unknown produce 204 → **account enumeration**, and mail links would point to localhost even if enabled (R-11/R-16; U-03 runtime status not probed).
- `reset-password`: body `{ token, new_password (8–128) }`. Single-use enforced by conditional `UPDATE ... consumed_at IS NULL`; invalid/expired/used → `400` JSON `{code:"IAM_AUTH_1009", message:"invalid or expired token"}`. On success: update hash, clear `password_expired_at`, revoke all refresh tokens, stamp `perm_epoch`; responds `204`. No automated integration test exists in the infra snapshot (R-21).
- Reset/invitation tokens are carried in URL **query parameters** by backend design (R-13).

### 3.8 Cookies, CORS, CSRF, headers, TLS

- No cookie read/write, no `Set-Cookie`, no CORS headers, no OPTIONS/preflight handling, no `Origin`/`Referer` validation, no CSRF token anywhere in iam-service or api-gateway.
- Production nginx (`ai-pm-frontend/docker/nginx.conf`) serves SPA on port 80, proxies same-origin `/gw/` → `api-gateway:3000` and `/api/` → gateway (except `/api/mcp` → pm-api); it sets no CSP, Referrer-Policy, X-Content-Type-Options, frame-ancestors or HSTS.
- Single-node deployment publishes gateway host port `3000` and frontend `8092`; README explicitly excludes TLS/ingress. All HTTP.
- Login/forgot/reset/password routes have gateway rate limits (login 5 rps/burst 10; forgot 1/3; reset 3/5; password 3/5), keyed by user/IP (`X-Real-IP`). No per-account lockout in IAM.

### 3.9 Tenant / Workspace / Product / Project

- IAM identity is tenant-scoped: `iam_tenants(id BIGINT, slug UNIQUE)` seeded `default` (id 1); `iam_users.username` globally unique; login picks tenant by `tenant_slug` (default `"default"`); JWT carries `tid`.
- ai-pm verifies JWT locally (JWKS), requires `tid`, mirrors `"tid"` string 1:1 into `core.tenant`, provisions principal `(provider="lmms", tenant, subject)`, and uses `core.tenant.id` as `tenant_id` for all tenant data; `core.project` has `tenant_id` (UUID) with unique `(tenant_id, code)`. Product/Project are tenant-scoped domain objects.
- Product/Project switching is **not** authentication and never changes IAM identity or `tid`. There is no tenant-switch endpoint inside a session.
- Multi-application: since tokens are JSON body only (no shared cookie), each origin/app performs its own login; no cross-app SSO in V1.

---

## 4. Corrected token storage and session architecture

### 4.1 Credential model

| Credential | Where it lives | Rules |
|---|---|---|
| Access token (JWT, ≤15 min) | JavaScript memory inside SessionService closure only | Never in React context/props/state snapshots, storage, URL, logs, error objects, telemetry; attached only by transport; cleared synchronously on any terminal event |
| Refresh token (opaque, 30d sliding) | **Target:** HttpOnly+Secure+SameSite cookie (not available — B-01/B-02). **Interim default:** none persisted → memory-only. `sessionStorage` per-tab only if Owner `OD-AUTH-01=C`; `localStorage` rejected | Always replace with rotated value; never log; never broadcast; clear on logout/terminal 401 |
| User profile (`UserInfo`/`UserResponse`) | React state; optional non-authoritative cached display (never unlocks routes) | `roles`/`permissions` are display hints only |

### 4.2 Concrete consequence of "JSON-only refresh" (required disclosure)

Because IAM has no cookie mode:
- Any persistent login across reload/restart requires a browser-readable refresh token → exposed to XSS; current deployment also has no CSP and no TLS → strictly worse (R-01/R-09/R-10).
- A memory-only token gives the best exposure profile but loses session on reload; acceptable only if product accepts re-login on refresh (or Owner accepts option C risk).
- Therefore V0.2 **does not** adopt Vue's `localStorage` pattern and records `OD-AUTH-01` as an explicit Owner choice. Whatever is chosen, D-03/D-05/D-06/D-07 remain mandatory.

### 4.3 Auth state machine (unchanged core, tightened)

States: `initializing → {authenticated, anonymous, unavailable}`; `anonymous → authenticating → {authenticated, anonymous, unavailable}`; `authenticated → {refreshing, signing_out, anonymous(unavailable)}`; `refreshing → {authenticated, anonymous, unavailable}`; `signing_out → anonymous`; `unavailable → initializing/anonymous` (retry only, never authenticated).

Rules:
- Boot state is `initializing`, never inferred from a cached user.
- `unavailable` (network/5xx/503 Redis fail-closed) is a retryable state, not authenticated; refresh `401` is terminal `anonymous` and clears all user-scoped caches.
- Every state-clearing transition increments a session epoch; responses from older epochs are ignored (prevents stale login/refresh resurrecting a logged-out session).
- `signing_out` commits local clearing immediately; remote revocation result is tracked separately (`revoked | unconfirmed`) for messaging only.

### 4.4 Refresh algorithm (rotation-aware)

1. Transport requests use current in-memory access token; if absent and a refresh credential exists (option C or cookie), attempt one refresh first; otherwise anonymous.
2. On a protected request `401`: skip refresh for exact paths `/v1/iam/auth/login`, `/v1/iam/auth/refresh`, `/v1/iam/auth/logout`, `/v1/iam/auth/password`, `/v1/iam/auth/forgot-password`, `/v1/iam/auth/reset-password`, `/v1/iam/auth/setup-status`, `/v1/iam/auth/register`, `/v1/iam/auth/invitations/accept` (normalize URL against `location.origin`, compare pathname exactly; no suffix `endsWith`).
3. Single-flight within tab: share one refresh promise; concurrent 401s await it.
4. Cross-tab: acquire `navigator.locks.request('idevance-auth-refresh', ...)`; inside the lock, re-read the current refresh credential (if shared store) or verify the token this tab holds was not already rotated by this tab; if the credential changed while waiting, use the new credential and skip the network call. If Web Locks unavailable: do not allow concurrent refresh across tabs with a shared token; fall back to terminal-safe single-tab behavior and document limitation.
5. Call `POST /gw/v1/iam/auth/refresh` with `{ refresh_token }` (current contract; cookie variant when B-01 lands).
6. Validate response strictly: `access_token` non-empty string; `refresh_token` **non-empty new string** (if equal to presented token, accept only if server explicitly documents non-rotating mode — it does not; treat as protocol violation → terminal); `token_type === "Bearer"`; `expires_in` integer > 0 ≤ 3600; `user` object with `id`/`username`. No `?? 0` or "keep old token" defaults.
7. Atomically install new access token and new refresh credential **before** resolving waiters; update profile snapshot (roles may have changed).
8. Retry the original request **once**; a second 401 is terminal. Do not auto-retry non-idempotent requests whose outcome is ambiguous unless an idempotency key exists (whole-request replay only for safe methods or keyed operations).
9. On refresh `401` (any failure body) → terminal: clear tokens/profile/caches, increment epoch, broadcast `{type:'session-ended'}` on `BroadcastChannel('idevance-auth')`, transition `anonymous`; never retry with the consumed token. On `503`/network/5xx → `unavailable`; bounded backoff; never auto-loop refresh.
10. Never log request bodies containing `refresh_token`, `password`, `token`, or `new_password`; redact auth headers.

### 4.5 Logout

- Commit local clear immediately; block protected UI.
- If access token is missing/expired and a refresh credential exists: attempt one refresh, then `POST /v1/iam/auth/logout` with fresh Bearer.
- On `204`: `revoked`. Otherwise: `unconfirmed`.
- UI: "已退出登录，此账号在所有设备上的会话已撤销" on `revoked`; on `unconfirmed`: "已在此设备退出；服务器撤销未确认，请重新登录后再次退出或修改密码" (never claim success falsely).
- Broadcast `session-ended` to other tabs (they clear state without making further requests with revoked tokens).
- Copy must disclose all-device sign-out semantics.

### 4.6 Change Password / Reset Password

- Change password form: current password + new password + confirm; send raw values (do not trim); client mirrors server length rules (new ≥8 ≤128; old ≥6); helper text states minimum 8, max 128, and that **all sessions will be signed out**.
- On success: clear all tokens/profile/caches, broadcast `session-ended`, navigate `/auth/login?notice=password-changed`; show "密码已修改，请重新登录".
- On `401`: "当前密码不正确" (generic); on 400: validation message; on 503: retryable unavailable.
- Reset password page: parse `token` from query once at mount, strip it via `history.replaceState` before any render side effects/network; never store/log/analytics; submit `{ token, new_password }`; on 204 → login with success notice; on 400 `IAM_AUTH_1009` → neutral "链接无效或已过期，请重新申请"; new password ≥8 ≤128. Never auto-login.

### 4.7 Forgot Password (gated)

- Until B-04 fixed: hide or replace entry point with "请联系管理员重置密码" (`OD-AUTH-05`).
- After fix: uniform message for any valid email; still map 400 malformed email to inline validation only. Never reveal 204 vs error difference tied to account existence; if backend cannot guarantee uniformity, keep gate closed.

### 4.8 CSRF / CORS / origin / headers

- Current header-Bearer model has no ambient credential; same-origin `/gw` only; no CORS relaxation added client-side; preflights are not expected because same-origin.
- If cookie refresh lands (B-01), backend must add: `Set-Cookie` `HttpOnly; Secure; SameSite=Strict|Lax; Path=/v1/iam/auth` (or dedicated refresh path), rotate/clear on logout/password change/replay, Origin allowlist validation + synchronizer CSRF header/token on refresh/logout, strict CORS only if cross-origin deployment is intended.
- Nginx/edge must add CSP (no `unsafe-inline`/`unsafe-eval` where feasible), `Referrer-Policy: no-referrer` on `/auth/*` (or globally), `X-Content-Type-Options: nosniff`, `frame-ancestors 'none'`, HSTS after TLS (B-02). React assumes none exist today and does not depend on them; adds `<meta name="referrer" content="no-referrer">` on auth pages as defense in depth.

### 4.9 Redirect safety

Validate `redirect` query: single leading `/`; reject `//`, `\`, control chars, `%5c`/`%2f%2f` decoded forms, `:`/scheme, whitespace; `new URL(v, location.origin)` must keep origin and pathname not starting with `/auth/`; also reject `/api`, `/gw`; cap length; otherwise default `/`. Use router navigation only. Redirect is preserved on 401 expiry only when current route is protected and not exempt; login/auth pages never set redirect.

### 4.10 XSS / supply chain / secrets

- No `dangerouslySetInnerHTML` on authenticated surfaces; no third-party scripts on auth pages; strict CSP once B-02 lands.
- Tokens/passwords/reset tokens never in URL (except inbound reset `?token=` stripped immediately), storage (per option), logs, telemetry, Sentry breadcrumbs, React devtools-visible context.
- Dependency policy: do not install untagged/HTTP-registry SDK without pinned integrity (R-04/B-06); prefer a small internal typed adapter written from the verified contract if provenance unresolved.

### 4.11 Tenant, Product/Project scope and cache isolation

- V1 login sends no `tenant_slug` (default tenant); no tenant UI.
- Client may decode `tid`/`ct` from access token for **cache scoping only** (never authorization). Session cache scope key = `sessionEpoch + tid + sub`; Product/Project route contexts remain domain state.
- On identity change (login different user/logout/terminal/password): clear all query caches, AI Chat conversation selection, Project context, local UI stores keyed by user; increment `sessionEpoch`; close stale streams (out of scope in this task, but contract states flush).
- Backend remains authorization authority for tenant/Product/Project; client guards are navigation UX only.

---

## 5. IAM API inventory (verified; full details in Evidence Matrix)

| Capability | Method path (client) | Request | Response | V1 |
|---|---|---|---|---|
| Login | `POST /gw/v1/iam/auth/login` | `{username,password}` (`tenant_slug` omitted) | `LoginResponse` (see §3.1) | Yes |
| Refresh | `POST /gw/v1/iam/auth/refresh` | `{refresh_token}` | `LoginResponse` with **new** `refresh_token` | Yes |
| Logout | `POST /gw/v1/iam/auth/logout` | none, Bearer | `204` | Yes |
| Current user | `GET /gw/v1/iam/users/me` | Bearer | `UserResponse` (no roles/permissions) | Yes |
| Change password | `POST /gw/v1/iam/auth/password` | `{old_password,new_password}` | `200` empty | Yes |
| Forgot password | `POST /gw/v1/iam/auth/forgot-password` | `{email}` | `204` (gated by B-04) | Gated |
| Reset password | `POST /gw/v1/iam/auth/reset-password` | `{token,new_password}` | `204` | Yes (after B-04/UX gate) |
| Update profile | `PUT /gw/v1/iam/users/me` | `{nickname?,avatar?}` | `UserResponse` | No (excluded) |
| Sessions list/revoke | `GET/DELETE /gw/v1/iam/auth/sessions[/{id}]` | Bearer | Array / `204` | No (excluded; `is_current` false) |
| Setup status / register | `GET /gw/v1/iam/auth/setup-status`, `POST /v1/iam/auth/register` | — / `CreateUserRequest` | bootstrap only | No (excluded) |
| Invitation accept | `POST /gw/v1/iam/auth/invitations/accept` | `{token,new_password,nickname?}` | `LoginResponse` | No (excluded) |

Error envelopes: login/refresh/logout/password return plain text; AppError routes (`forgot`, `reset`, `users`) return JSON `{code,message}`. Adapter normalizes into typed `AuthError { kind, status, code?, message, retryable }`.

---

## 6. React integration design (compatible with React App Shell)

### 6.1 Repository and shell fit

`Idevance/frontend` is currently bootstrap-only (README). Integration is designed against DEV-TASK-169 V0.2: app root providers (`QueryClientProvider`, `I18nProvider`, `ThemeProvider`, `AuthProvider`), route tree separated into public auth routes and authenticated App Shell with Product URL `/products/:productId/*` and Project context `/project/*?project_id=`, lifecycle `/onboarding/*`, settings `/settings/*`, admin `/admin/*`. AuthProvider wraps the router/App Shell boundary; it does **not** own routing, data fetching or domain state.

Route paths for React auth (proposed, to reconcile with routing doc §6 `/onboarding/*` before implementation):
- `/auth/login`, `/auth/forgot-password`, `/auth/reset-password`, `/auth/session-expired`, `/auth/unauthorized` — public, `layout="auth"`, outside App Shell; legacy Vue deep links (`/auth/login`, `/auth/forgot-password`, `/auth/reset-password`) preserved verbatim; `/auth/setup` and `/auth/invitation` excluded in V1.
- Reconciliation note: DEV-TASK-169 routing candidate mentions `/onboarding/*` for lifecycle flows; auth pages are distinct from organization onboarding. Final path table is a Shell acceptance dependency (B-05), not an auth security decision.

### 6.2 Module boundaries (framework-native; names illustrative, adapt to repo conventions)

- `src/auth/contracts/` — verified DTO types, error codes, runtime schemas/validators (no `?? 0`, no optional refresh token).
- `src/auth/api/` — `IamApiAdapter`: single place for base URL (`/gw`), fetch wrapper, response parsing, error normalization; may wrap `iam-services` or implement directly from the verified contract (D-14).
- `src/auth/session/` — SessionService: token memory store, refresh single-flight + cross-tab lock, storage adapter (memory/cookie/sessionStorage per decision), epoch, logout/terminal handling, BroadcastChannel.
- `src/auth/state/` — reducer/state machine + `AuthProvider` + typed hooks.
- `src/auth/routes/` — `RequireAuth`, `RequireAnonymous`, redirect validator, session-expiry listener.
- `src/pages/auth/` — Login, ForgotPassword (gated), ResetPassword, SessionExpired, Unauthorized.
- `src/features/account/` — current-user menu/profile display, ChangePasswordDialog.
- `src/app/ProtectedAppBoundary.tsx` — neutral boot boundary while `initializing`; renders App Shell only when `authenticated`.

All API clients (PM, chat, future modules) obtain an `AuthedFetch` from SessionService; no module keeps its own token copy.

### 6.3 Provider contract (illustrative)

```ts
type AuthStatus = "initializing" | "anonymous" | "authenticating" | "authenticated" | "refreshing" | "signing_out" | "unavailable";

interface AuthContextValue {
  status: AuthStatus;
  user: PublicUser | null;              // merged profile + display hints; never tokens
  sessionNotice?: "password-changed" | "signed-out" | "revocation-unconfirmed";
  signIn(input: { username: string; password: string }): Promise<void>;
  signOut(): Promise<{ revocation: "revoked" | "unconfirmed" }>;
  retrySession(): Promise<void>;
  refreshProfile(): Promise<void>;
  changePassword(input: { currentPassword: string; newPassword: string }): Promise<void>;
}
```

- React context never exposes access/refresh tokens or raw SessionService.
- `signIn` sets `authenticating`; on success obtains session + merges profile; on 401 throws typed `invalid_credentials`; guards reject login-page redirect targets.
- Profile: `GET /iam/users/me` for identity fields; `roles`/`permissions` from login/refresh snapshot; `/me` failure keeps authenticated session with `profileStatus: "degraded"` (never fabricates).
- `rememberedAccount`: separate UI preference only; never auth proof.

### 6.4 Route behavior

- Public auth routes always accessible; if `authenticated` and visiting login/reset/forgot → replace to validated `redirect` or default workspace (only when session server-confirmed).
- Protected routes: `initializing` → neutral boot boundary; `anonymous` → replace `/auth/login?redirect=<encoded current path+query>` (only if safe redirect candidate); `unavailable` → retry screen, no redirect loop; `authenticated` → render Shell.
- 401 terminal from any request (via SessionService listener) → clear state; if current route is protected and not exempt, navigate `/auth/session-expired?redirect=...` or login with notice; auth pages and public design pages exempt.
- 403 stays in-page unauthorized state; not logout.
- Product/Project route params never influence auth state.

### 6.5 Login / Logout / Profile / Change Password / Forgot / Reset flows (UI contract)

- **Login:** fields username + password; submit disabled while pending; generic error on 401 ("用户名或密码错误"); service unavailable message on 5xx/network; no auto-retry of login; optional "记住用户名" local UI pref only.
- **Logout:** account menu action → immediate local clear + `signing_out` → remote attempt → notice on `/auth/login` if unconfirmed; all-device copy.
- **Profile:** account menu shows nickname/username/avatar/roles hints; refresh on menu open (throttled); no role editing.
- **Change Password:** modal/section with current/new/confirm; min 8 max 128; warning all sessions end; on success navigate login with notice.
- **Reset Password:** validates token presence; strips token; new password + confirm; neutral invalid state; on success login with notice.
- **Forgot Password:** gated; if later enabled: email field, submitting, uniform acknowledgment; never differentiate account existence.

### 6.6 Compatibility constraints with DEV-TASK-169

- AuthProvider sits above router and QueryClient as a provider; QueryClient cleared on identity change via `queryClient.clear()`.
- No change to four-region App Shell layout, AI Chat Scope model, Goal-chat domain state or streaming runtime.
- i18n keys for auth errors live under auth namespace; error mapping from typed `AuthError.kind`.
- Theme tokens reused; no bespoke visual system.
- The Shell must supply the `ProtectedAppBoundary` slot and route metadata for public/protected; until Shell contract is accepted, implementation is blocked (B-05).

---

## 7. V1 scope, UX states, exclusions

V1 after acceptance + gate closures: Login, AuthProvider/state machine, session restore per chosen storage, centralized refresh/retry/terminal handling, protected boundary + redirect validator, Logout (all-device semantics), Profile display, Change Password, Reset Password, Forgot Password **only when B-04 fixed**.

Excluded (unless separately authorized): SSO/OAuth, self-service registration/first-admin setup, invitations, session management UI, profile editing/avatar, tenant admin/switching, AI Chat APIs/streaming/tool calling/human gate, Vue/Pinia migration, any backend/IAM/schema/deployment change.

UX states matrix (required testable states): boot `restoring|authenticated|anonymous|unavailable`; login `idle|submitting|invalid_credentials|unavailable`; session `refreshing|expired|signed_out`; forgot `submitting|generic_ack|unavailable` (gated); reset `invalid_token|submitting|success|unavailable`; change password `idle|submitting|wrong_current|validation|success|unavailable`; logout `signing_out|revoked|unconfirmed`.

---

## 8. Security gates (all OPEN; see Register §3)

| Gate | Question / required resolution | Blocks |
|---|---|---|
| B-01 | HttpOnly cookie refresh + CSRF/Origin/CORS backend design **or** Owner `OD-AUTH-01` acceptance of interim option | Persistent session |
| B-02 | TLS termination + HTTPS + CSP/Referrer-Policy/nosniff/frame-ancestors/HSTS at ingress; no plaintext gateway for browser use | All Connected Auth |
| B-03 | Independent review accepts rotation-aware refresh protocol and/or backend adds session family/grace; two-tab staging proof | Refresh correctness |
| B-04 | Forgot-password uniform backend response/timing; SMTP + public base URL configured; integration tests | Forgot/Reset UI |
| B-05 | React Shell contract accepted + SDK rotation doc corrected or adapter vendored | Implementation |
| B-06 | Dependency registry HTTPS + lockfile integrity or vendored adapter; license clarified | Build/CI |
| B-07 | Staging runtime conformance smoke test (login/rotation/replay/logout/password/forgot/headers/routes/503) | Rollout |
| B-08 | Owner confirms logout wording, session lifetime, single tenant, exclusions (`OD-AUTH-02..05`) | UX/scope |

Previous V0.1 gate mapping: SEC-01→B-01, SEC-02→verified + B-03, SEC-03→verified except SDK provenance→B-05/B-06, SEC-04→verified + B-08, SEC-05→verified, SEC-06→verified + B-04, SEC-07→B-01/B-02, SEC-08→B-02, SEC-09→verified (single-tenant caveat), SEC-10→B-03/B-07, SEC-11→B-06, SEC-12→B-07, SEC-13→verified (length-only), SEC-14→out of V1.

---

## 9. Implementation sequence after acceptance (blocked)

| Slice | Work | Exit evidence |
|---|---|---|
| A — Adapter & contracts | Typed `IamApiAdapter` from verified matrix; runtime validators; error normalization; dependency provenance resolved | Contract tests against fixtures from verified shapes; clean CI install with integrity |
| B — Session core | Epoch + state machine + SessionService + rotation-safe refresh + locks + BroadcastChannel + storage adapter | Unit tests: rotation replacement, terminal 401, no retry, stale epoch ignored, single-flight, cross-tab lock, malformed response rejection, logout unconfirmed |
| C — Login & guards | Login page, RequireAuth/RequireAnonymous, redirect validator, boot boundary | Component + browser tests: cold start, reload per storage option, redirect attack matrix |
| D — Logout/Profile/Password | Logout flow, profile merge, change password, reset password; forgot gated | Flow tests: expired-token logout, all-device copy, re-login notice, token stripping, neutral errors |
| E — Hardening & proof | CSP/header checks (after B-02), multi-tab browser proof (rotation/replay), cache clearing, a11y, no-secret logging audit | Staging smoke evidence + security review request (separate independent review) |

Detailed work breakdown, file layout, test matrix, and evidence requirements are in the [React Authentication Implementation Plan](REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md).

---

## 10. Final status

**V0.2 candidate is submitted for independent targeted review; it is not accepted and closes no gate.**

- Backend/API/session behaviors previously unknown are now verified with pinned source, test, config and deployment evidence (Matrix §2–§3).
- Token storage conclusion: access token memory-only; refresh token target = HttpOnly cookie (unavailable); interim persistent browser-readable storage requires explicit Owner decision (`OD-AUTH-01`), default rejected; `localStorage` rejected.
- Refresh conclusion: single-use rotation + all-user replay revocation; client must persist rotated token, single-flight + cross-tab lock, treat any refresh 401 as terminal; SDK docs are wrong and cannot be followed.
- Session lifecycle: login/refresh/logout/change-password/reset/forgot fully specified and consistent with verified backend; no contradictory definitions remain in this candidate (the backend TTL config drift is recorded as a defect, effective TTL = 30 days sliding).
- Connected Authentication remains **BLOCKED** by B-01..B-08 (Register §3).
- No source in `Idevance/frontend`, `Idevance/ai-pm-frontend`, `Idevance/infra` or deployment was modified; no implementation branch/PR, merge, release or deployment was created.