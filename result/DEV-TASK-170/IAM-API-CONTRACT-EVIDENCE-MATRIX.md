# DEV-TASK-170 — IAM API Contract Evidence Matrix

**Version:** V1.3 (Round 4 V4 design remediation: F-02 transaction-scope note, F-03 logout note, S7 V4-chain pin)
**Status:** Evidence artifact — accompanies Authentication & Session Security Design V0.6 (candidate; V0.5 retained historical; independent re-review of the V4 candidate pending)
**Task:** [DEV-TASK-170 / Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Date:** 2026-12-27
**Rule:** every row cites pinned source, test, configuration, published artifact or runtime observation. Evidence class is explicit: `SOURCE` / `TEST` / `CONFIG` / `ARTIFACT` / `RUNTIME` / `UNKNOWN`. No inference is promoted to VERIFIED.

---

## 0. Revision note (V1.1 → V1.2)

1. **Correction to V1.0 SEC-Q22:** `iam_users.username` is **unique per tenant**, not globally unique. PostgreSQL migration V003 drops the V001 global `UNIQUE(username)` constraint (`iam_users_username_key`) and creates `uk_tenant_username (tenant_id, username)`; login queries `WHERE tenant_id = ? AND username = ?`. (Source: S1 `migrations/postgres/V003__tenants.sql:54-60`, `service/auth_svc.rs:31-59`.)
2. **New independent re-checks requested by review:** §3 (V-02 Cookie/CORS/Origin/CSRF), §4 (V-09 published `iam-services@1.10.1` tarball/content/integrity), §5 (V-11 IAM/ai-pm tenant model and boundaries).
3. **New runtime evidence class:** black-box read-only HTTP observations against `10.1.1.20` on 2026-12-27 08:31–08:32 CST are recorded separately in §6 and compared with deployment files in §7. Container-level inspection was not possible (SSH denied); those items remain UNKNOWN.
4. **Refresh failure and race mechanics** (§8) are added verbatim from source order-of-operations to support REV-170-01/02 remediation.
5. **Forgot / Reset scope matrix** (§9) separates Reset API existence, token acquisition, mail delivery and page launch safety.

---

## 1. Pinned authoritative sources

Accessed 2026-12-27. Remote HEAD re-checked 2026-12-27: all pins still current.

| ID | Repository / artifact | Exact revision | Evidence class | Used for |
|---|---|---|---|---|
| S1 | `Idevance/infra` | `2f5057a6304d24be6f190429f03da6c644a07299` (main HEAD, 2026-12-23) | SOURCE / TEST / CONFIG | `services/iam-service`, `services/api-gateway`, `libs/jwt-ctx`, `libs/common-error`, `sdk/iam-services`, `examples/docker-deploy-full` |
| S2 | `Idevance/ai-pm-frontend` | `0d314bfbf97491f30b6f740fa915785c638d4109` (main) | SOURCE (frontend evidence only) | Vue reference client, `docker/nginx.conf`, dependency declarations |
| S3 | `Idevance/ai-pm` | `05cbe10f7d5f5ba563361345653bb682d8cdc5db` (master) | SOURCE / CONFIG (migrations) | Tenant mirroring, Product/Project tenant scoping |
| S4 | `Idevance/deploy` | `751a5bfc9d2b7274fd7ddc1b4d21248dd7cc518f` (main) | CONFIG (documented deployment) | `scenarios/single-node-all-in-one` compose, env examples, README, deploy record |
| S5 | `Idevance/frontend` | `1943af3de255cc8d052484d6cfa2ec4a38880a7e` (main) | SOURCE | README-only bootstrap (no React app source) |
| S6 | Published package `iam-services@1.10.1` on private Verdaccio `http://10.1.1.12:14873/iam-services` | Tarball `iam-services-1.10.1.tgz`, 17,592 bytes, SHA-1 `25378378547c38ae7c61c560f00e4e72e8dc98bd`, SHA-512 integrity `sha512-V/mbUuoMpmfbDG60IWH8fP2TNhBLVs7Neb1opsguoOqtLtx0vVXvyzvCOJ6eXA9+SeH6JrRMSEvRxESUYgtivg==`; registry `gitHead` claim `c8299d17b5446c0dda675f5a5e909c4e868589ff` | ARTIFACT | Actual bytes consumed by S2 dependency |
| S7 | `Idevance/dev-ai-om` | Historical design branch base `8ef4fd71e690bb6157f9d3315bb9d76a6260f7b6`; Round 1 rejected candidate `9da30898ec9946d84fc336c4f40c6615e099edaf`; Round 2 base candidate `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808`; historical V0.5 (Round 3) candidate `387637bd7a3523fc6aabfd1d707fa16d53efc559` (predecessor `45f0ff509c692da945561233a5968e575fc99393` is NOT the V0.5 candidate; handoff child `99086fede7eb60c95936ef097754864d9cfd683f` pins metadata only); withdrawn Round 4 V1 candidate `a6f63c56648c867dfab0094a0d792157c32f6d9f`; evidence-verified V3 candidate `d08b4479cb9e7ff66afe29e217bf502977ec81fb` (attestation `d746925af5cc25f7ac309fc87b2c635fe9b77f47`, handoff comment `8109508581`, SHA-256 verification `fddf2e716a8dea303a78e1332696d46ea1b7b3e1`) — superseded as review target by V4 and retained immutable; superseded V2 candidate `d8014644c44c4cf2cb947378c5bf987941a426dc` (attestation `c447f770…`); **current Round 4 V4 candidate on branch `docs/dev-task-170-auth-session-r4-v4`** — exact commit SHA recorded post-freeze in the candidate snapshot-verification results (identified in the Issue #60 handoff) and in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md`, never inside the frozen snapshot. **V4 disclosure:** the frozen V3 snapshot's S7 row still named the V2 candidate "current" (a residual staleness missed by V3 sweeps); it is corrected here and documented in [REMEDIATION-REPORT-ROUND-4-V4.md](REMEDIATION-REPORT-ROUND-4-V4.md) §1 | GOVERNANCE | V0.1–V0.3 and companions |
| S8 | **Runtime black-box observation** on `10.1.1.20` (HTTP ports 8092 and 3000) | Observed 2026-12-27 08:31–08:32 CST (00:31–00:32 UTC) | RUNTIME | Exposed headers/status/behavior only; no container or SSH access |

**Runtime access limitation:** direct SSH to `10.1.1.20` failed (`luqiz@10.1.1.20: Permission denied (publickey,password)`) with batch mode on 2026-12-27. No Docker API or host shell was available. Therefore image labels/digests, container environment, mounted config, internal ports, SMTP, Redis and exact deployed commits remain `UNKNOWN` (§10).

---

## 2. API contract matrix (SOURCE-verified)

Client base: same-origin `/gw` via nginx; direct gateway `:3000` also reachable at runtime in documented deployment.

| # | Capability | Method/path (gateway → iam) | Auth | Request | Success | Errors | SOURCE evidence | TEST/CONFIG | Status |
|---|---|---|---|---|---|---|---|---|---|
| API-01 | Login | `POST /v1/iam/auth/login` → `/iam/auth/login` (public) | none | `{ username, password, tenant_slug? }`; `tenant_slug` default `"default"`; login SQL `WHERE tenant_id = ? AND username = ? AND deleted_at IS NULL`; email rejected (422) | `200 LoginResponse { access_token, refresh_token, token_type:"Bearer", expires_in, user: UserInfo }`; `UserInfo { id, username, nickname, email?, phone?, avatar?, roles[], permissions[] }` | all service errors → `401` plain text `invalid credentials`; wrong content type `415`; malformed JSON `422` | S1 `routes/auth.rs:24,65-80`, `dto/auth.rs:5-13,53-80`, `service/auth_svc.rs:25-198` | S1 service tests; S4 deploy record deviation #3 | VERIFIED |
| API-02 | Refresh | `POST /v1/iam/auth/refresh` → `/iam/auth/refresh` (public) | none (JSON body only) | `{ refresh_token: string }` only; missing field → `422` (runtime observed) | `200 LoginResponse` incl. **new** `refresh_token` | service-level IAM refresh errors map to `401` plain text `token expired`; request extraction / malformed JSON / missing required fields may be rejected before handler (including `422`); wrong content type may be `415` | S1 `routes/auth.rs:25,92-102`, `dto/auth.rs:15-19`, `service/auth_svc.rs:320-430` | S1 `tests/refresh_rotation_fix_e_test.rs:158-187`; S8 runtime | VERIFIED |
| API-03 | Logout | `POST /v1/iam/auth/logout` → `/iam/auth/logout` | Bearer valid access token required | no body | `204`; revokes all active user refresh-token rows; attempts best-effort Redis blacklist of only caller's access-token `jti` (Redis failure swallowed); no `perm_epoch` stamp; does not blacklist other devices' existing access JWTs | `401` before handler if token missing/expired; `500 internal error` on DB failure | S1 `routes/auth.rs:111-121`, `service/auth_svc.rs:432-463`, `libs/jwt-ctx/src/principal.rs:210-228` | No dedicated HTTP test found | VERIFIED (SOURCE) / TEST GAP |
| API-04 | Change password | `POST|PUT /v1/iam/auth/password` → `/iam/auth/password` | Bearer | `{ old_password (6–128), new_password (8–128) }` | `200` empty; sets `password_expired_at = now+90d`; revokes all refresh tokens; outbox `iam.permission.changed`; best-effort `perm_epoch` | `400 invalid request`; `401 invalid credentials`; `500 internal error` | S1 `routes/auth.rs:27-28,135-152`, `dto/auth.rs:21-27`, `service/auth_svc.rs:525-623` | S1 `tests/change_password_test.rs:13-47`, `refresh_rotation_fix_e_test.rs:189-254` | VERIFIED |
| API-05 | Current profile | `GET /v1/iam/users/me` → `/iam/users/me` | Bearer | — | `200 UserResponse { id, username, email, phone, nickname, avatar, status, email_verified, phone_verified, last_login_at, last_login_ip, created_at, updated_at }` — **no roles/permissions** | `401`; `404` | S1 `routes/users.rs:23,42-53`, `dto/user.rs:52-68` | S2 consumer | VERIFIED |
| API-06 | Update profile | `PUT /v1/iam/users/me` | Bearer | `{ nickname?, avatar? }` | `200 UserResponse` | `400`; `401` | S1 `routes/users.rs:66-91` | — | VERIFIED (out of V1) |
| API-07 | Forgot password | `POST /v1/iam/auth/forgot-password` → `/iam/auth/forgot-password` | none | `{ email }` (email validator → `400 IAM_SYS_9005`) | `204` empty for unknown/disabled **and** delivered mail | existing active + mail unconfigured → `500` JSON `IAM_EXT_9201`; delivery failure → `502` JSON `IAM_EXT_9202` | S1 `routes/auth.rs:293-304`, `service/self_service.rs:38-58,153-204`, `error.rs:114-130`, `openapi.yaml` (documents 500 "mail is not configured") | No integration test in snapshot | VERIFIED (SOURCE) — enumeration hazard R-11 |
| API-08 | Reset password | `POST /v1/iam/auth/reset-password` → `/iam/auth/reset-password` | none | `{ token, new_password (8–128) }` | `204`; consumes token, updates hash, clears `password_expired_at`, revokes all refresh tokens, stamps `perm_epoch`; **not transactional** across consume/update/revoke | `400` JSON `IAM_AUTH_1009` invalid/expired/used; `400 IAM_SYS_9005` validation | S1 `routes/auth.rs:316-327`, `service/self_service.rs:61-86,206-225` | No integration test in snapshot | VERIFIED (SOURCE) / TEST GAP |
| API-09 | List sessions | `GET /v1/iam/auth/sessions` | Bearer | — | `200 SessionInfo[]`, `is_current` hard-coded `false` | `401`; `500` | S1 `routes/auth.rs:161-185`, `service/auth_svc.rs:505-523` | — | VERIFIED (out of V1; unsuitable UI) |
| API-10 | Revoke session | `DELETE /v1/iam/auth/sessions/{id}` | Bearer | path id | `204` revokes one refresh row (no access-token blacklist) | `403`; `404`; `401` | S1 `routes/auth.rs:199-214`, `service/auth_svc.rs:465-503` | `tests/session_revoke_idor_test.rs:125-257` | VERIFIED (out of V1) |
| API-11 | Setup status | `GET /v1/iam/auth/setup-status` | none | — | `200 { setup_required, user_count }` | `500` | S1 `routes/auth.rs:268-282` | — | VERIFIED (out of V1) |
| API-12 | First-admin register | `POST /v1/iam/auth/register` | none | `CreateUserRequest` | `201 UserResponse` only while `user_count = 0` | `403`; `409`; `400` | S1 `routes/auth.rs:227-260` | S4 README §7 | VERIFIED (out of V1) |
| API-13 | Accept invitation | `POST /v1/iam/auth/invitations/accept` | none | `{ token, new_password, nickname? }` | `200 LoginResponse`; invitation token TTL 7 days | `400` | S1 `routes/auth.rs:339-352`, `service/self_service.rs:105-148` | — | VERIFIED (out of V1) |

Wire envelope: login/refresh/logout/password/sessions/register return plain text; AppError routes (forgot/reset/invitation/users) return JSON `{code,message}`.

---

## 3. V-02 independent re-check — Cookie / CORS / Origin / CSRF in IAM and Gateway

**Method (2026-12-27):** case-insensitive `rg` over S1 `services/iam-service` and `services/api-gateway` (source, tests, config), targeted `rg` over workspace Cargo manifests and runtime source, plus runtime black-box probes (§6).

| Check | Result | Evidence class / location |
|---|---|---|
| Cookie parsing / issuing (`cookie`, `Set-Cookie`, `HttpOnly`, `SameSite`) | **ABSENT.** 0 matches for `set-cookie|httponly|samesite|csrf|xsrf|access-control` across `services/iam-service` and `services/api-gateway`. Only `cookie`-word matches are the token `CookieJar`-unrelated substring in comments/config (e.g., `public.base_url` comment, `OpenOptions`, test identifiers). | SOURCE: `rg -i -g '!target' -e 'set-cookie' -e 'httponly' -e 'samesite' -e 'csrf' -e 'xsrf' -e 'access-control' services/iam-service services/api-gateway` → count 0 |
| CORS layer / headers | **ABSENT in runtime code.** Workspace `Cargo.toml:52` enables `tower-http` feature `cors` and both services depend on `tower-http`, but no `CorsLayer`, `tower_http::cors`, `AllowOrigin`, `AllowMethods` or `allow_origin` occurs in `services/` or `libs/`. Gateway `main.rs` applies only auth/gateway/path-sanitize middleware. | SOURCE: `Cargo.toml:52`; `services/api-gateway/Cargo.toml:32`; `services/iam-service/Cargo.toml:33`; `rg -i -e 'CorsLayer' -e 'tower_http::cors' -e 'AllowOrigin' -e 'allow_origin' -e 'AllowMethods' services libs` → 0 |
| OPTIONS / preflight handling | **ABSENT.** No OPTIONS route or preflight branch in gateway or IAM. Runtime OPTIONS returns `405` with `allow: GET,HEAD,POST,PUT,PATCH,DELETE`, no `Access-Control-*`. | SOURCE + RUNTIME §6 probes 1–2 |
| `Origin` / `Referer` validation | **ABSENT.** `origin` matches are only test helper struct `CountingOrigin` (`lib.rs:50-76`) and unrelated comments (`token_steps.rs`, `token_forward.rs`); no request `Origin`/`Referer` header inspection for auth or any route. | SOURCE: `rg -n -i -e 'origin' -e 'referer' services/iam-service/src services/api-gateway/src` |
| CSRF / XSRF token | **ABSENT.** No token generation/validation, no header names, no double-submit. | SOURCE: same searches |
| `Set-Cookie` / response header injection on auth responses | **ABSENT.** No header writes except gateway request header forwarding (`main.rs:425-446`) and rate-limit headers (`rate_limit.rs:149`); no response Set-Cookie. Runtime login/refresh malformed responses show no `Set-Cookie` and no CORS headers. | SOURCE + RUNTIME §6 probes 3, 6 |
| Cookie-only refresh input | **IGNORED.** Sending `Cookie: refresh_token=probe-not-a-token` with JSON `{}` still returns `422 Failed to deserialize ... missing field refresh_token`. | RUNTIME §6 probe 6 |
| Gateway query access token | **SUPPORTED.** Runtime unauthenticated `/gw/v1/iam/users/me` returns `401 Missing Authorization header or ?token= query`, confirming query-token transport exists. | SOURCE `middleware/mod.rs:240-263` + RUNTIME §6 probe 4 |

**V-02 conclusion:** current IAM/gateway have **no** Cookie, CORS, Origin or CSRF capability. The only browser-supported refresh contract is the JSON body `refresh_token`. This remains true at runtime (observed headers/OPTIONS/cookie-ignore). Cookie Refresh can only be a future backend capability (B-01).

---

## 4. V-09 independent re-check — `iam-services@1.10.1` tarball, content, integrity, provenance

**Method (2026-12-27):** queried registry metadata `http://10.1.1.12:14873/iam-services`, re-downloaded tarball to temp, computed hashes, extracted and enumerated contents; checked registry `gitHead` against S1 git history.

| Item | Observed value | Status |
|---|---|---|
| Registry reachability | Reachable (HTTP 200) from this host; `dist-tags.latest = 1.10.1`; versions present `1.7.0, 1.8.0, 1.9.0, 1.10.0, 1.10.1` | ARTIFACT |
| Tarball URL / size | `http://10.1.1.12:14873/iam-services/-/iam-services-1.10.1.tgz` / **17,592 bytes** | ARTIFACT |
| SHA-1 vs `dist.shasum` | computed `25378378547c38ae7c61c560f00e4e72e8dc98bd` = `dist.shasum` `25378378547c38ae7c61c560f00e4e72e8dc98bd` | VERIFIED match |
| SHA-512 / integrity | computed base64 `V/mbUuoMpmfbDG60IWH8fP2TNhBLVs7Neb1opsguoOqtLtx0vVXvyzvCOJ6eXA9+SeH6JrRMSEvRxESUYgtivg==` = `dist.integrity` `sha512-V/mbUuoMpmfbDG60IWH8fP2TNhBLVs7Neb1opsguoOqtLtx0vVXvyzvCOJ6eXA9+SeH6JrRMSEvRxESUYgtivg==` | VERIFIED match |
| Package manifest | `name: iam-services` (unscoped), `version: 1.10.1`, `license: UNLICENSED`, `main: ./dist/index.js`, `types: ./dist/index.d.ts`, `type: module`, description "lmms IAM SDK…", zero runtime deps? (dependencies field absent) | ARTIFACT |
| Registry metadata | `repository: null`, `maintainers: null`, `_npmUser: null`, `time['1.10.1'] = 2026-10-31 03:31:14` (registry-reported), `gitHead = c8299d17b5446c0dda675f5a5e909c4e868589ff` | ARTIFACT |
| Tarball contents | 34 files: `package.json`, `README.md`, `dist/{auth,errors,http,index,org-units,permissions,roles,tokens,types,users}.{js,d.ts,js.map/d.ts.map}`; includes `dist/tokens.js` (OAuth tokens client) although S2 uses IAM only | ARTIFACT (manifest enumerated) |
| Refresh-rotation statement in tarball | `README.md` clause "iam 登录链路的 refresh token 不轮换…不要用它覆盖已存储的 refresh token"; same claim in `dist/types.d.ts` (`LoginResponse` comment) and `dist/auth.js` comment. **Contradicts S1 backend `auth_svc.rs:320-430` + test `refresh_rotation_fix_e_test.rs:158-187` (rotation + replay all-revoke).** | VERIFIED conflict C-01 |
| `gitHead` claim vs repo | Commit `c8299d17…` exists in S1 (`chore(sdk): rebuild dist with bound default fetch`), but at that commit `sdk/iam-services/package.json` declares `"name": "iam-services", "version": "0.1.0", "license": "UNLICENSED"`; `git diff c8299d17..2f5057a6 -- sdk/iam-services` shows main adds `tokens.ts`, `types.ts`, `tokens.test.ts` and changes README/package/http; tarball 1.10.1 contains `dist/tokens.js` and a differently built `dist/auth.js`. S1 git tags top out at `v1.9.0`; no `v1.10.1` tag. | VERIFIED inconsistency |
| S1 main SDK source | `sdk/iam-services/package.json` declares scoped `@idevance/iam-services` version `1.9.0` (not matching published unscoped 1.10.1); main README carries same non-rotation claim; main source `src/auth.ts` does not mint tokens itself, `auth.refresh` posts JSON body and returns `LoginResponse`, so a consumer following only the README/types would keep the old token | SOURCE (S1) |
| S2 consumption | `package.json` depends on `iam-services: "1.10.1"`; `.npmrc` registry `http://10.1.1.12:14873/` (plain HTTP); `pnpm-lock.yaml` entry `iam-services@1.10.1: {}` has **no integrity/resolution**; installed `node_modules` not present in checkout | SOURCE (S2) |
| Exact build source commit of 1.10.1 | **UNKNOWN** — registry `gitHead` does not describe the tarball tree (version 0.1.0 and missing tokens files); no tag; publish actor metadata null | UNKNOWN |

**V-09 conclusion:** the tarball bytes are checksum-verifiable (`sha1`/`sha512` match registry), but provenance to a tagged source revision is **not established**; the package documentation is factually wrong about the backend refresh contract; the private registry is HTTP and lockfile lacks integrity. React must not follow the SDK's non-rotation note; dependency use remains gated by B-05/B-06.

---

## 5. V-11 independent re-check — IAM and ai-pm tenant model and boundaries

### 5.1 IAM (S1)

| Fact | Evidence |
|---|---|
| `iam_tenants`: `id BIGINT IDENTITY PK`, `slug VARCHAR(64)`, `display_name`, `status`, timestamps; unique `uk_tenant_slug (slug)`; seeded row `(id=1, slug='default', status='active')` | `migrations/postgres/V003__tenants.sql:27-46` |
| `iam_users.tenant_id BIGINT NOT NULL DEFAULT 1`, FK to `iam_tenants(id)`; V003 **drops global `iam_users_username_key`** and creates `uk_tenant_username (tenant_id, username)` → usernames unique **per tenant** | `V001__init.sql:23`; `V003__tenants.sql:48-60` |
| Login resolves active tenant by `tenant_slug.unwrap_or("default")`; user query `WHERE tenant_id = ? AND username = ? AND deleted_at IS NULL`; unknown tenant/wrong password/disabled/expired all collapse to `401 invalid credentials` | `service/auth_svc.rs:31-59`, `routes/auth.rs:65-80` |
| JWT claims from login/refresh: `tid = user.tenant_id` (i64), `ct = can_grant_cross_tenant(user.tenant_id, roles)`; `can_grant_cross_tenant` true only if `tenant_id == 1` and roles contain `platform_admin` | `service/auth_svc.rs:208-219,376-384`; `authz.rs:48-56` |
| Refresh reloads user by `token.user_id`; roles/permissions fetched scoped by `(user_id, tenant_id)`; `tid`/`ct` re-derived | `service/auth_svc.rs:360-384` |
| Sessions list/revoke enforce user + tenant ownership | `service/auth_svc.rs:465-523`; `tests/session_revoke_idor_test.rs` |
| First-admin bootstrap registration: creates user in resolved/default tenant; first user gets `tenant_admin` role (S4 README §7 context) | `routes/auth.rs:227-260`; S4 README §7 |
| No tenant-switch endpoint in auth routes; session is bound to one `tid` until re-login | `routes/auth.rs` route table |

### 5.2 ai-pm consumer (S3, master `05cbe10f`)

| Fact | Evidence |
|---|---|
| `pm-api` verifies JWT locally against JWKS, requires `tid`, builds `AuthenticatedIdentity` with `claims_tenant_key = tid as text`, `subject`, `roles`, `permissions`, `ct`, `username`, `nickname`; service/x API-key handling via `purpose`/`aud`; D5: tenant role read from DB `tenant_member.role`, token roles not used for authorization | `apps/pm-api/src/auth.rs:1-75,93-160` |
| `resolve_or_provision`: mirrors `tid` 1:1 into `core.tenant` via `ensure_tenant(provider="lmms", external_key=tid)`, auto-creates tenant on first sight; `core.tenant` is UUID PK with `UNIQUE(provider, external_key)`; UUID is therefore internal ai-pm tenant id, NOT IAM numeric id | `apps/pm-api/src/auth.rs:548-628`; `migrations/0001_baseline.sql:1300-1310,4150-4155` |
| Principal = `(provider, core.tenant UUID, subject)`; unknown principals provisioned **inactive** member; first admin env pair `AI_PM_FIRST_ADMIN_TENANT=1` / `AI_PM_FIRST_ADMIN_SUBJECT=<IAM user id>` activates `owner` | `apps/pm-api/src/auth.rs:77-90,560-610`; S4 `.env.example` |
| Domain rows are tenant-scoped: `core.project.tenant_id uuid`, unique `(tenant_id, code)`, indexes `(tenant_id, created_at)`; `core.team`, `core.team_member`, `core.product(team_id, tenant_id, status)`, `core.product_member`, `core.product_project_link` all carry `tenant_id uuid` FK `core.tenant(id)` | `migrations/0001_baseline.sql:1251,5986,6000`; `0038_org_model_phase1.sql:35-72`; `0040_product_membership.sql:8-40` |
| Product membership is explicit `core.product_member` (Team membership does not auto-grant Product access); Product↔Project link is many-to-many tenant-scoped | `0038_org_model_phase1.sql:49-60`; `0040_product_membership.sql:8-30` |

### 5.3 Boundary conclusion

- One IAM login session = one IAM tenant (`BIGINT tid`); ai-pm maps that to one internal UUID tenant (`provider='lmms'`, `external_key=tid`). Product/Project/Team are tenant-scoped domain objects inside that tenant. Switching Product/Project is not authentication and cannot change `tid`.
- **V1 React design:** no tenant selector/switcher, single default tenant login; cache isolation keyed by session epoch + tid + subject; client never infers tenant authorization from route state.
- Multi-tenant login UX / tenant switching is not evidenced as an existing capability outside explicit `tenant_slug` login parameter; requires Owner decision `OD-AUTH-03` (pending).

---

## 6. Runtime black-box evidence (observed, not container-inspected)

**Class:** RUNTIME (HTTP black-box). Host: `10.1.1.20`; time 2026-12-27 00:31–00:32 UTC. No credentials used; state-free requests only (OPTIONS, malformed JSON, HEAD/GET).

| # | Probe | Observed result | What it proves | What it does NOT prove |
|---|---|---|---|---|
| R1 | `GET http://10.1.1.20:8092/` | `200`, `Server: nginx/1.29.4`; HTML `<title>Idevance</title>`; script chunks include `pinia-*.js`, `_plugin-vue_export-helper-*.js`, `runtime-dom.esm-bundler-*.js`; `Last-Modified: Sat, 26 Dec 2026 08:04:17 GMT` | Frontend origin is plain HTTP nginx serving a Vue/Pinia build (not the React bootstrap repo) | Exact frontend image/commit; container config |
| R2 | Response headers `HEAD /` | Only `Server`, `Date`, `Content-Type`, `Content-Length`, `Last-Modified`, `Connection`, `ETag`, `Accept-Ranges`. **No** CSP, Referrer-Policy, X-Content-Type-Options, X-Frame-Options, HSTS, Set-Cookie, Access-Control-* | Runtime frontend lacks security headers; plain HTTP | Ingress/WAF outside host |
| R3 | `GET http://10.1.1.20:3000/health` and `/gw/health` | Both `200 {"status":"ok"}`; gateway response has only content-type/length/date; `/gw` adds nginx `Server`; no security/CORS headers | Gateway health reachable both directly on host port 3000 and through nginx `/gw`; no security headers | Internal routes, image version |
| R4 | `OPTIONS /gw/v1/iam/auth/login` with `Origin: http://evil.example` + `Access-Control-Request-Method: POST` | `405 Method Not Allowed`, `allow: GET,HEAD,POST,PUT,PATCH,DELETE`, no `Access-Control-*` | Preflight is not supported; browser cross-origin credentialed call would fail | — |
| R5 | Same OPTIONS directly on `:3000/v1/iam/auth/login` | Same `405`, `allow: GET,HEAD,POST,PUT,PATCH,DELETE`, no CORS headers | Gateway itself lacks CORS/OPTIONS | — |
| R6 | `POST /gw/v1/iam/auth/refresh` body `{}` | `422 Unprocessable Entity`, `Content-Type: text/plain; charset=utf-8`, body `Failed to deserialize the JSON body into the target type: missing field \`refresh_token\`…`; no Set-Cookie/CORS | Runtime refresh contract is JSON field `refresh_token`; error body is plain text | Valid token behavior (not exercised) |
| R7 | Same POST with `Cookie: refresh_token=probe-not-a-token` and body `{}` | Same `422 missing field refresh_token`; no Set-Cookie | Cookie is ignored by runtime refresh endpoint | — |
| R8 | `GET /gw/v1/iam/users/me` without auth | `401 Unauthorized`, text `Missing Authorization header or ?token= query` | Runtime gateway advertises `?token=` query access-token support in 401 message | Actual query-token acceptance path not exercised |
| R9 | `POST /gw/v1/iam/auth/login` with `Content-Type: text/plain` | `415 Unsupported Media Type` text `Expected request with \`Content-Type: application/json\`` | JSON content-type enforced | — |

---

## 7. Deployment configuration vs runtime — differences and unknowns

| Aspect | Documented deployment files (S4 CONFIG + S2 `docker/nginx.conf`) | Runtime observation (S8 RUNTIME) | Match / Difference / UNKNOWN |
|---|---|---|---|
| Exposure topology | Single-node compose: frontend host `8092:80`; gateway host `3000:3000`; iam-service no host port; nginx proxies same-origin `/gw/` and `/api/` → `api-gateway:3000`; `/api/mcp` → pm-api | 8092 nginx serves HTML; 3000 `/health` reachable directly; `/gw/health` reachable via nginx; iam port not probed | Match on exposed HTTP surface; exact compose project/container state UNKNOWN |
| Transport security | Plain HTTP; README explicitly excludes TLS/ingress | Plain HTTP on 8092/3000; no HSTS; probe reachable on LAN IP | Match |
| Frontend identity | Deploy record body lists `aipm/ai-pm-frontend:git-520c7f7`; deploy repo HEAD commit message says same-day third re-release with `iam 2f5057a + 前端 9211a61`; config repo has no runtime verification | Page is Vue/Pinia build, `Last-Modified 2026-12-26 08:04:17 GMT` | **Docs internal discrepancy** (520c7f7 vs 9211a61); actual deployed frontend commit UNKNOWN |
| IAM / gateway image | `.image.env.example`: `idevance/iam-service:git-f7343c5`, `idevance/api-gateway:git-f7343c5`; deploy record body maps to `f7343c5`; deploy HEAD commit message mentions re-release `iam 2f5057a` | Behaviour consistent with S1 `2f5057a` (e.g., `?token=` message, JSON refresh 422), but no version header | Doc example/record vs latest commit message discrepancy; exact running image digest/labels UNKNOWN (SSH denied) |
| Security headers | S2 `docker/nginx.conf` has no CSP/Referrer-Policy/X-Content-Type-Options/frame-ancestors; ai-pm-frontend image config expected | Runtime confirms none on 8092; gateway none | Match at probed endpoints; edge/proxy outside host UNKNOWN |
| CORS/OPTIONS | S1 no CORS layer | Runtime 405 no CORS on both 8092 `/gw` and 3000 | Match |
| Refresh wire | JSON only, cookie ignored | Runtime confirms JSON-only and cookie ignored | Match |
| IAM SMTP / public base URL | S4 compose has no SMTP env, no `CONFIG_PATH` mount, no `IAM_PUBLIC_BASE_URL`; S1 default `smtp.host: ""`, `public.base_url: http://127.0.0.1:8848` | Not probed (no valid email / no side-effect requests); container env inaccessible | **UNKNOWN at runtime**; documented configuration implies mail disabled |
| Internal iam/gateway internals | Not hosted externally for iam; gateway internal route config projected into compose volumes | Not observable via black-box | UNKNOWN |

**Requirement distinction:** source facts (§2–§5) are `SOURCE/TEST/ARTIFACT`; deployment expectations are `CONFIG`; live observations are `RUNTIME`; container states are `UNKNOWN`. No doc in this remediation merges them.

---

## 8. Refresh failure & race mechanics (SOURCE-verified for REV-170-01/02)

`AuthService::refresh` (`service/auth_svc.rs:320-430`) executes **without an explicit transaction**:

| Step | Operation | Failure / race effect |
|---|---|---|
| S1 | SELECT row by `sha256(token)` | missing → `TokenExpired` → route `401 token expired`; no state change |
| S2 | If `revoked` → `revoke_all_user_sessions_and_stamp(user_id, "refresh_token_replay")`; return `TokenRevoked` → `401` | Any reuse of a consumed/revoked token revokes **all** active refresh tokens of the user and stamps `perm_epoch` |
| S3 | If `expires_at < now` → `TokenExpired` → `401` | expired token is not revoked by this branch |
| S4 | `UPDATE iam_refresh_tokens SET revoked=TRUE ... WHERE id=? AND revoked=FALSE` | `affected == 0` → replay branch revokes all + `401` |
| S5 | SELECT user by `token.user_id` (`deleted_at IS NULL`) | missing/disabled → `401`; **old token already consumed**, no new token issued |
| S6 | SELECT roles + permissions | DB error → `401`; old consumed, no new token |
| S7 | `token_forward.issue_user_jwt(...)` external HTTP to token-service | failure → `401`; old consumed, no new token |
| S8 | INSERT new refresh token (30 days, copied ip/ua) | DB error → `401`; old consumed, no new token; JWT may have been minted but not returned |
| S9 | Return `LoginResponse` | response lost after S8 → server holds active new token the client never receives |

Consequences: (a) concurrent duplicate refresh can revoke all other sessions (and may or may not preserve winner depending on ordering between loser's revoke-all and winner's insert); (b) timeout/response loss leaves client with only a consumed token; replaying it triggers all-user revocation; (c) old-token reuse after any post-S4 failure triggers all-user revocation; (d) route collapses every failure (including internal DB/JWT errors after consume) to `401 token expired`.

**F-02 transaction-scope note (V1.3):** the sequence above executes **without an explicit database transaction** — S4 (consume) and S8 (insert new token) are separate statements that can commit independently, and the HTTP response (S9) is delivered after all database work with **no transactional coupling**: a response can be lost or time out even after a fully successful commit, and a crash between S4 and S8 leaves the old token consumed with no new one. Design V0.6 §4.5 G-01 requires the future backend to wrap consume+persist in one database transaction; **response delivery is not part of that transaction** and its loss remains a delivery ambiguity that only G-02 idempotency/rotation grace makes safe to retry. No client-side coordination provides a server-side transaction guarantee.

**F-03 logout-relevant consequence (V1.3):** when a logout flow performs an in-transaction refresh first (Design V0.6 §5.3), a **new refresh credential is created server-side at S8**; if the subsequent Logout call then fails (500/network/timeout) or its response is lost, that newly issued credential **may remain active server-side until TTL expiry (~30 days)** even though the client discarded it (Design V0.6 §5.3 F-03 row; Register V1.3 R-36; Plan V1.3 WP-06 F-03 tests).

`AuthService::logout` (`auth_svc.rs:432-463`): single `UPDATE ... WHERE user_id=? AND revoked=FALSE` (all user refresh rows), then best-effort Redis blacklist of caller `jti`; no transaction/fencing against concurrent refresh insert; DB error → route `500 internal error`; Redis failure swallowed. `change_password` / `reset_password` revoke-all similarly are not fenced against a concurrent refresh that inserts a new token after the revoke-all statement.

---

## 9. Forgot / Reset Password scope matrix (REV-170-04 evidence)

| Question | Verified answer | Evidence / class |
|---|---|---|
| Reset Password API currently available? | **Yes in source** (`POST /v1/iam/auth/reset-password`, JSON `{token,new_password 8–128}`, `204`, `400 IAM_AUTH_1009`); runtime route reachable through `/gw` but a valid-token E2E was NOT executed | S1 `routes/auth.rs:316-327`, `self_service.rs:61-86`; S8 route surface only |
| How is a Reset Token obtained? | **Only** via `forgot-password` → `request_password_reset(email)` → `issue_token_and_mail(KIND_PASSWORD_RESET, 30 min)` → email link `{public.base_url}/auth/reset-password?token=…`. No admin/self-service endpoint returns or triggers a reset token directly; invitation tokens (`KIND_INVITATION`, 7d) are a separate accept-invitation flow, not password reset | S1 `self_service.rs:38-58,88-148,153-257`; grep `issue_token_and_mail` shows only these two call sites |
| Mail sending normal? | **NOT CONFIGURED in documented deployment:** default `smtp.host: ""`; compose has no SMTP env and no `CONFIG_PATH` mount; `.env.example` has no SMTP vars. Runtime host SMTP status **UNKNOWN** (not probed; container inaccessible). Delivery path also returns `502 IAM_EXT_9202` on delivery failure | S1 `config.default.yaml:40`, `self_service.rs:153-204`, `error.rs:127-128`; S4 compose; S8 UNKNOWN |
| Forgot Password page safe to launch? | **NO while B-04 OPEN.** Unknown/disabled email → `204`; existing active email with mail unconfigured → `500 IAM_EXT_9201` (delivery failure → `502`); OpenAPI itself documents 500; timing differs when mail send occurs. Enumeration is possible | S1 `self_service.rs:38-58,153-204`; `openapi.yaml`; Matrix API-07 |
| Reset Password page independently launchable? | **Technically separable but not a usable end-to-end flow.** The page does not probe accounts and can be implemented behind a disabled flag; however without working Forgot Password/mail + correct `public.base_url`, users cannot legitimately obtain tokens. Allowed status before B-04 closes: **implemented but disabled/unlinked** (or direct-link-only with neutral invalid state) — NOT advertised, NOT counted as recovery availability | S1 self-service; D-08/D-15 |
| Are `public.base_url` links correct? | Default is `http://127.0.0.1:8848`; documented deployment sets no `IAM_PUBLIC_BASE_URL` → links would point to localhost if mail were enabled | S1 `config.default.yaml:48`, `config.rs:124-149`; S4 compose/.env.example |
| Reset Token lifecycle | `nanoid(64)`, SHA-256 stored, TTL 30 min, previous unconsumed reset tokens consumed on reissue, single-use conditional consume (`WHERE consumed_at IS NULL`), delivery failure consumes token; consume/update/revoke are separate statements (not transactional) | S1 `self_service.rs:22,61-86,153-225` |
| Reset success session effect | Revokes all user refresh tokens and stamps `perm_epoch`; clears `password_expired_at`; gateway rejects old access tokens (503 if Redis unavailable) | S1 `self_service.rs:75-85`; gateway `middleware/mod.rs:328-365` |

---

## 10. UNKNOWN list (updated)

| ID | Topic | Reason / what would resolve it |
|---|---|---|
| U-01 | Container-level runtime state on 10.1.1.20 (image digests/labels, env, mounts, internal ports, Redis health, SMTP) | SSH denied (`Permission denied (publickey,password)`); no Docker API; needs host operator or deploy evidence |
| U-02 | Any ingress/WAF/TLS proxy outside 10.1.1.20 ports probed | Out of repo and probe scope; deployment README excludes TLS/ingress |
| U-03 | Actual deployed frontend/i-am/gateway commit SHA vs doc discrepancy (`520c7f7` vs `9211a61`; `f7343c5` vs `2f5057a`) | Black-box headers lack version; container labels needed |
| U-04 | Host SMTP reachable / `IAM_PUBLIC_BASE_URL` value | Container env not accessible; not probed with real email |
| U-05 | Exact build source commit used to publish `iam-services@1.10.1` | Registry `gitHead` does not match tarball tree; no tag; `_npmUser/maintainers` null |
| U-06 | Valid-token runtime E2E for refresh rotation/replay/logout/reset | Not executed: requires real credentials/tokens and state-changing requests; design task is read-only |
| U-07 | Owner acceptance of interim storage (`OD-AUTH-01`), logout semantics (`OD-AUTH-02`), tenant scope (`OD-AUTH-03`), V1 exclusions (`OD-AUTH-04`), forgot UX (`OD-AUTH-05`) | Owner decisions pending |
| U-08 | Whether backend will implement cookie refresh, rotation grace/idempotency, family revocation, fencing, refresh-authenticated logout | Backend task not authorized in this scope |
| U-09 | React CI access to private Verdaccio and integrity policy | No React CI exists; frontend repo bootstrap only |
| U-10 | Refresh row cleanup / max active sessions per user | No logic found in auth service |

---

## 11. Evidence index (pinned file references)

Backend (S1 @ `2f5057a6304d24be6f190429f03da6c644a07299`):
- [`routes/auth.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/src/routes/auth.rs) · [`routes/users.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/src/routes/users.rs) · [`routes/mod.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/src/routes/mod.rs)
- [`dto/auth.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/src/dto/auth.rs) · [`dto/user.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/src/dto/user.rs)
- [`service/auth_svc.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/src/service/auth_svc.rs) · [`service/self_service.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/src/service/self_service.rs) · [`service/perm_change.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/src/service/perm_change.rs) · [`authz.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/src/authz.rs) · [`error.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/src/error.rs)
- [`config/config.default.yaml`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/config/config.default.yaml) · [`migrations/postgres/V001__init.sql`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/migrations/postgres/V001__init.sql) · [`V003__tenants.sql`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/migrations/postgres/V003__tenants.sql) · [`V010__iam_self_service.sql`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/migrations/postgres/V010__iam_self_service.sql) · [`openapi.yaml`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/openapi.yaml)
- Tests: [`refresh_rotation_fix_e_test.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/tests/refresh_rotation_fix_e_test.rs) · [`session_revoke_idor_test.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/tests/session_revoke_idor_test.rs) · [`change_password_test.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/iam-service/tests/change_password_test.rs)
- Gateway: [`middleware/mod.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/api-gateway/src/middleware/mod.rs) · [`main.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/api-gateway/src/main.rs) · [`config/routes/auth.router.toml`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/api-gateway/config/routes/auth.router.toml) · [`iam.router.toml`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/api-gateway/config/routes/iam.router.toml) · [`user.router.toml`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/api-gateway/config/routes/user.router.toml) · [`rate-limits.toml`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/services/api-gateway/config/rate-limits.toml)
- Libs / workspace: [`libs/jwt-ctx/src/principal.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/libs/jwt-ctx/src/principal.rs) · [`libs/common-error/src/lib.rs`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/libs/common-error/src/lib.rs) · [`Cargo.toml`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/Cargo.toml)
- SDK in S1: [`sdk/iam-services/package.json`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/sdk/iam-services/package.json) · [`src/auth.ts`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/sdk/iam-services/src/auth.ts) · [`README.md`](https://github.com/Idevance/infra/blob/2f5057a6304d24be6f190429f03da6c644a07299/sdk/iam-services/README.md)

Reference frontend (S2 @ `0d314bfbf97491f30b6f740fa915785c638d4109`): `src/api/auth.ts`, `src/api/base/iam.ts`, `src/api/base/session.ts`, `src/api/base/token-storage.ts`, `src/api/base/self-service.ts`, `src/router/auth.ts`, `src/router/session-guard.ts`, `src/stores/auth.ts`, `docker/nginx.conf`, `package.json`, `.npmrc`, `pnpm-lock.yaml` — links as in V1.0.

ai-pm (S3 @ `05cbe10f7d5f5ba563361345653bb682d8cdc5db`): [`apps/pm-api/src/auth.rs`](https://github.com/Idevance/ai-pm/blob/05cbe10f7d5f5ba563361345653bb682d8cdc5db/apps/pm-api/src/auth.rs) · [`migrations/0001_baseline.sql`](https://github.com/Idevance/ai-pm/blob/05cbe10f7d5f5ba563361345653bb682d8cdc5db/migrations/0001_baseline.sql) · [`migrations/0038_org_model_phase1.sql`](https://github.com/Idevance/ai-pm/blob/05cbe10f7d5f5ba563361345653bb682d8cdc5db/migrations/0038_org_model_phase1.sql) · [`migrations/0040_product_membership.sql`](https://github.com/Idevance/ai-pm/blob/05cbe10f7d5f5ba563361345653bb682d8cdc5db/migrations/0040_product_membership.sql)

Deployment (S4 @ `751a5bfc9d2b7274fd7ddc1b4d21248dd7cc518f`): `scenarios/single-node-all-in-one/{README.md,docker-compose.lmms.yml,docker-compose.apps.yml,.env.example,.image.env.example,records/DEPLOY-RECORD-2026-12-23.md}`.

React repo (S5 @ `1943af3de255cc8d052484d6cfa2ec4a38880a7e`): `README.md` only.

Published artifact S6: tarball URL/hash/integrity as in §4; registry metadata captured 2026-12-27; content manifest as in §4.

## 11. R2 logout and refresh error semantics

Pinned authority: `Idevance/infra` commit `2f5057a6304d24be6f190429f03da6c644a07299`.
- `services/iam-service/src/service/auth_svc.rs:432-463`: revokes all active refresh-token rows; attempts to blacklist only the current request's access-token `jti`; swallows Redis blacklist failure; does not stamp `perm_epoch`.
- `services/api-gateway/src/middleware/mod.rs:309-365`: gateway blacklist enforcement.
- 204 confirms refresh-row revocation only. Current access JWT may remain usable if Redis write fails; other devices' existing access JWTs may remain usable until natural expiry. No all-device immediate Access Token invalidation exists.
- Service-level IAM refresh errors map to 401. Request extraction, malformed JSON, missing required fields may fail before handler including 422; wrong content type may be 415. React adapter preserves the distinction.


## 12. Round 3 — logout concurrency and Pilot boundary

The source evidence in §8 establishes that Refresh and Logout are separate, non-transactional backend operations. A same-tab client mutex can serialize local dispatch decisions but cannot guarantee server-side order for already-dispatched requests. An in-flight Refresh may persist a successor credential after Logout's refresh-row revocation operation unless the backend adds atomic generation/fencing. HTTP 204 means the Logout response was received; it does not prove global refresh credential absence after concurrent Refresh, current Access JWT invalidation, or invalidation of other devices' Access JWTs.

### Environment categories and Pilot authorization

These categories are distinct and must not be conflated:

1. **Local development/testing** — mocks or isolated non-production IAM only; synthetic accounts/data only; client state-machine implementation and testing. Passing client tests makes no claim of production safety.
2. **Controlled internal evaluation** — isolated non-production infrastructure; synthetic/non-sensitive accounts; explicit written risk acceptance; named operators, manual monitoring and a documented stop procedure; no production tenant/data and no external users. This is **NOT a production Pilot**.
3. **Production Pilot** — prohibited until **all** of the following are satisfied: G-04 server-side fencing is implemented and independently verified; G-05 refresh-authenticated or equivalent expired-access-safe Logout is implemented and independently verified; G-07 distinct refresh error codes are implemented and independently verified; B-02 and all other applicable security gates are satisfied; and explicit Owner authorization is recorded.

G-04/G-05/G-07 are mandatory Production Pilot prerequisites regardless of whether the frontend uses one tab or multiple tabs. Client mutexes, request ordering, auth epochs, aborts and BroadcastChannel can coordinate client state only; they cannot replace server-side fencing or stop already-dispatched backend work. G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. No gate is waived or closed.

G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. Client mutexes, request ordering, auth epochs, aborts and BroadcastChannel do not replace server-side fencing. B-03 remains OPEN. This section records a design boundary, not new source evidence.
