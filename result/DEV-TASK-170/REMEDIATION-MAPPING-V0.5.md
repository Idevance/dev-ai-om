# DEV-TASK-170 — Independent Review Remediation Mapping (V0.5)

**Task:** [DEV-TASK-170 / Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Review outcome being remediated:** REJECTED — REWORK AND RESUBMIT (independent targeted review of candidate `9da30898ec9946d84fc336c4f40c6615e099edaf`)
**Revision branch:** `docs/dev-task-170-auth-session-remediation` (baseline `eb61a72d871a412434fffe181346572c380b6ce6`; prior design branch stays intact)
**Current candidate commit (sole Round 4 target):** `a6f63c56648c867dfab0094a0d792157c32f6d9f`
**Status:** **READY_FOR_INDEPENDENT_REVIEW** (documentation remediation complete; design not accepted; gates remain open; executor does not decide Owner items)
**Date:** 2026-12-27

---

## 1. Revision deliverables index

| Document | Change | Location |
|---|---|---|
| Authentication & Session Security Design | **New V0.5** (V0.1/V0.2 preserved unchanged as historical) | [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md) |
| IAM API Contract Evidence Matrix | Updated V1.1 → **V1.2** (correction + V-02/V-09/V-11 + runtime §6 + config parity §7 + refresh mechanics §8 + forgot/reset scope §9) | [IAM-API-CONTRACT-EVIDENCE-MATRIX.md](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) |
| Security Risks and Decisions Register | Updated V1.1 → **V1.2** (owner/closure condition/verification evidence per risk; gates OPEN; Owner decisions pending) | [SECURITY-RISKS-AND-DECISIONS-REGISTER.md](SECURITY-RISKS-AND-DECISIONS-REGISTER.md) |
| React Authentication Implementation Plan | Updated V1.1 → **V1.2** (work packages split current-capable vs backend-dependent; REV-01/02 protocol tests; recovery gating) | [REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md](REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md) |
| Independent Targeted Review Brief | Updated V2.1 → **V3.0** (new target pin, REV/V/N checks, verdict options, gate/Owner constraints) | [INDEPENDENT-TARGETED-REVIEW-BRIEF.md](INDEPENDENT-TARGETED-REVIEW-BRIEF.md) |
| Remediation Mapping | New V0.5 successor (V0.4 preserved unchanged) | [REMEDIATION-MAPPING-V0.5.md](REMEDIATION-MAPPING-V0.5.md) |
| Index | Updated pin/links | [README.md](README.md) |

---

## 2. REV-170-01 — Refresh concurrency & failure recovery protocol

| Required item | V0.2 state | V0.5 remediation | Evidence location | Status |
|---|---|---|---|---|
| Re-design based on real backend | S4–S8 not analyzed; relied on single-flight + Web Locks + rotation persistence | Full non-transactional S1–S9 sequence documented; all consequences derived | Matrix §8; V0.5 §4.1 | **ADDRESSED** |
| Two tabs refresh simultaneously | Mentioned single-flight only within tab | Scenario S-A: both consume race → loser revoke-all; winner token survival nondeterministic; other devices logged out; never retry; require re-login; not supportable without backend | V0.5 §4.2 S-A; Register R-02 | **ADDRESSED — backend gap G-01/G-02/G-03** |
| Duplicate tab shares initial `sessionStorage` | Not analyzed | Scenario S-B: copied token → second tab replay → revoke-all incl. successor; duplicate detection unreliable; `sessionStorage` sharing rejected in baseline | V0.5 §4.2 S-B, §4.7; Register R-09/D-03/D-11 | **ADDRESSED — backend gap** |
| Web Locks serializes but cannot sync new token | Presented as mitigation | Scenario S-C: serializing with per-tab JSON storage guarantees replay; Web Locks cannot transfer tokens; only meaningful in Cookie shared-jar mode | V0.5 §4.2 S-C, §4.6; Register R-10/D-07 | **ADDRESSED** |
| Refresh request timeout | Not analyzed | Scenario S-D: unknown outcome; timeout/abort after dispatch → forbid retry old token → `refreshing_uncertain` → re-login | V0.5 §4.2 S-D, §4.3 | **ADDRESSED — backend gap G-02** |
| Server consumed old but response lost | Not analyzed | Scenario S-E: orphan active `R_{n+1}` up to 30 days; forbid retry (would revoke-all); honest residual + guidance | V0.5 §4.2 S-E; Register R-04/R-30 | **ADDRESSED — backend gap G-01/G-02/G-03** |
| Server consumed old then later operation fails | Not analyzed | Scenario S-F: S5–S8 failures all mapped 401 with old consumed; retry triggers all-device revoke; treat 401 terminal | V0.5 §4.2 S-F; Matrix §8 | **ADDRESSED — backend gap G-01/G-07** |
| 5xx, network interruption, browser close | Not analyzed | Scenario S-G: post-dispatch 5xx/network = ambiguous; journal marker contract if persistent mode ever used; boot with in-flight marker forbids refresh; memory baseline tab death = anonymous | V0.5 §4.2 S-G, §4.4 | **ADDRESSED — backend gap G-01/G-02** |
| Web Locks unavailable | Assumed available | Scenario S-H + §4.6: secure-context only (current HTTP LAN deployment lacks it); feature detect; never rely; if absent disallow shared-token auto-refresh; no unsafe polyfill | V0.5 §4.2 S-H, §4.6; Register R-10/D-07 | **ADDRESSED** |
| Logout concurrent with Refresh | Not analyzed | Scenario S-I + §5.4: client logout priority, epoch quarantine; server race allows orphan successor after logout 204 → backend gap G-04; honest status | V0.5 §4.2 S-I, §5.4; Matrix §8; Register R-06/R-30 | **ADDRESSED — backend gap G-04** |
| Which errors retryable | Implicit | Explicit table: only validated 200 proceeds; proven pre-dispatch offline may retry once; 401/4xx terminal; timeout/network/5xx after dispatch = uncertain/no retry | V0.5 §4.3 | **ADDRESSED** |
| States forbidding old Refresh Token reuse | Unstated | Any dispatched refresh without validated 200 forbids old token thereafter; 401/4xx and uncertain all forbid; old token quarantined | V0.5 §4.3 hard rule | **ADDRESSED** |
| Cross-tab sharing allowed? | Implied yes via shared storage | **Conclusion: NO in baseline**; BroadcastChannel only non-secret `session-ended`; shared path requires Cookie+HTTPS+Web Locks or backend rotation protocol + Owner acceptance | V0.5 §4.7; Register D-03/D-11 | **ADDRESSED — pending review/Owner** |
| Re-login required? | Not stated | Yes when outcome uncertain or terminal; explicit UX consequences table | V0.5 §4.2/§4.7 | **ADDRESSED** |
| Must backend change for desired UX? | Claimed frontend could reliably refresh | List G-01…G-09; consequences table marks reload/cross-tab/recovery/guaranteed logout unsupported without backend | V0.5 §4.5, §4.7 | **ADDRESSED — backend gaps OPEN** |
| Web Locks boundary | Overstated | Dedicated §4.6 (secure context, same-origin cooperating only, crash release, no token transfer, no atomicity, no recovery, current HTTP unavailable) | V0.5 §4.6 | **ADDRESSED** |
| No fake security | — | No claim that Web Locks/single-flight solves concurrency; no persistence shipped | V0.5 §4–§5; Plan WP-05/06 | **ADDRESSED** |

---

## 3. REV-170-02 — Logout credential lifecycle

| Required item | V0.4 historical remediation | Evidence location | Status |
|---|---|---|---|
| Immediately hide protected UI | `signOut()` synchronously `epoch++`, state `signing_out`, protected boundary renders no protected UI | V0.5 §5.1, §5.3 step 1; Plan WP-06/07 | **ADDRESSED** |
| Immediately clear public auth state & user caches | Public `user/profile` null; `QueryClient.clear()`/domain caches; storage refresh removed; epoch increment | V0.5 §5.1/§5.5; Plan WP-06 | **ADDRESSED** |
| Temp credentials not destroyed prematurely | Snapshot `{A?, R?}` into private one-shot `LogoutTransaction` before clearing; not reachable from context/DOM/storage/logs | V0.5 §5.1(2), §5.2 | **ADDRESSED** |
| Temp credentials only for this logout flow | One-shot `revokeAllOnce()`; own fetch path (no auto retry/401 interceptor/session write-back) | V0.5 §5.2/§5.3 | **ADDRESSED** |
| Refresh ↔ Logout mutex | Same-tab gate blocks new refresh; logout priority; in-flight awaited/aborted and result quarantined (never installed/persisted; usable only within transaction); cross-tab broadcast stops refresh | V0.5 §5.4; Register D-06/R-35 | **ADDRESSED** |
| All temp credentials cleaned | `finally dispose()` on every path; rapid clicks coalesced; redacted errors | V0.5 §5.5; Plan WP-06 tests | **ADDRESSED** |
| Honest remote revocation status | 204 returns `logout_response_204`; row operation is `completed`; global refresh credential state remains `unconfirmed` because a concurrent Refresh may create a successor; Access JWT invalidation remains `unconfirmed`; other devices' JWTs may remain valid until expiry | V0.5 §5.3 UI copy; Register R-26/D-20 | **ADDRESSED** |
| Access expired / refresh exists / refresh fails / logout fails cases | Full 7-row case matrix incl. 204 response lost, missing tokens, refresh 401/network/5xx, logout 401/500/network; no retry loops; expired access -> single in-transaction refresh then logout (no state install) | V0.5 §5.3 case matrix; Plan WP-06 test enumeration | **ADDRESSED** |
| Backend gap disclosure | G-04 (no fencing) + G-05 (logout requires valid access); residual orphan-successor risk R-30/R-06 OPEN | V0.5 §5.4; Register R-06/R-07/R-30 | **ADDRESSED — backend gaps OPEN** |

---

## 4. REV-170-03 — JSON Refresh vs Cookie Refresh contract separation

| Required item | V0.4 remediation | Evidence location | Status |
|---|---|---|---|
| No shared ambiguous `refresh(refreshToken)` | Two distinct interfaces `JsonRefreshStrategy` and `CookieRefreshStrategy`; no generic refresh method; config selects one strategy; cookie not exported/enabled | V0.5 §6; Plan WP-02/03 | **ADDRESSED** |
| JSON contract explicit token | `refresh({refreshToken})` explicit; exact wire `{refresh_token}` JSON body → LoginResponse with NEW refresh; logout Bearer only; errors plain text; honest storage/concurrency limitations | V0.5 §6.1; Matrix §2/§3 | **ADDRESSED** |
| Cookie contract JS never touches token | HttpOnly cookie; request `credentials:"include"`; server Set-Cookie rotates/clears; body only access/user (+CSRF contract) | V0.5 §6.2 | **ADDRESSED (FUTURE — NOT AVAILABLE)** |
| Cookie attributes/CSRF/Origin/CORS/logout/backend capabilities | Checklist: HttpOnly/Secure/SameSite=Strict (Lax documented only), host-only, narrow Path, bounded Max-Age, rotation, clear on terminal/replay/password change; CSRF token + Origin/Referer; CORS allowlist/Vary/no wildcard; cookie-authenticated idempotent logout; cookie-only refresh endpoint; plus G-01/G-02/G-04 still required | V0.5 §6.2; Register D-19/R-29 | **ADDRESSED (BACKEND GAP G-06 OPEN)** |
| Current backend reality honored | Backend has zero cookie/CORS/Origin/CSRF code; runtime OPTIONS 405/no CORS; cookie-only refresh 422 | Matrix §3, §6 R4–R7; V0.5 §2 item 1 | **VERIFIED** |
| Comparison & migration decision | Comparison table JSON vs Cookie; B-01 remains OPEN; both modes not conflated | V0.5 §6.3; Register B-01 | **ADDRESSED** |

---

## 5. REV-170-04 — Forgot / Reset Password scope

| Required item | V0.4 remediation | Evidence location | Status |
|---|---|---|---|
| Reset API currently available? | Yes in source (`POST /v1/iam/auth/reset-password`, 204/400; single-use 30min; revokes all sessions); runtime valid-token E2E NOT executed; no integration tests | Matrix §9; V0.5 §7.1 | **VERIFIED (SOURCE) / runtime E2E UNKNOWN** |
| Reset token acquisition mechanism | Only via Forgot Password email link; no admin/self-service token endpoint; invitation tokens separate flow | Matrix §9; S1 `self_service.rs` grep | **VERIFIED** |
| Mail sending normal? | Documented deployment: no SMTP env/mount, default `smtp.host=""`, default `public.base_url=http://127.0.0.1:8848` → not configured; runtime env UNKNOWN; delivery fail 502 | Matrix §9, §7; V0.5 §7.1 | **NOT CONFIGURED (CONFIG) / runtime UNKNOWN** |
| Forgot page safe to launch? | **NO** while B-04 OPEN: 500 IAM_EXT_9201 / 502 vs 204 enumeration; timing; OpenAPI documents 500; keep hidden/contact admin | V0.5 §7.1; Register R-11/D-08; OD-AUTH-05 pending | **ADDRESSED — BLOCKED B-04** |
| Reset page independently launchable? | Implementable but **disabled/unlinked** behind flag; neutral invalid-link if direct; not advertised as recovery available; token stripped if ever enabled | V0.5 §7.1; Plan WP-10; Register D-09 | **ADDRESSED — BLOCKED B-04/B-07** |
| Allowed status before B-04 closes | Forgot hidden or contact-admin; Reset disabled/unlinked; API presence ≠ usable flow | V0.5 §7.1; Plan WP-10 | **ADDRESSED** |
| Reset token TTL/single-use/invalid rules | 30 min, nanoid64 SHA-256 stored, previous unconsumed invalidated on reissue, conditional consume single-use, delivery failure consumes, non-transactional, revoke-all + `perm_epoch` on success | Matrix §9; V0.5 §7 | **VERIFIED (SOURCE)** |

---

## 6. Required new evidence — V-02, V-09, V-11, runtime vs deployment

| Item | New re-check result | Evidence class | Location | Status |
|---|---|---|---|---|
| **V-02** IAM/gateway cookie/CORS/Origin/CSRF | `rg` 0 matches for `set-cookie|httponly|samesite|csrf|xsrf|access-control` in both services; unused workspace `tower-http cors` feature; no CorsLayer/AllowOrigin/OPTIONS handler/Origin validation. Runtime: OPTIONS 405 no `Access-Control-*`, cookie-only refresh 422, no security headers | SOURCE + RUNTIME | Matrix §3, §6 R1–R9 | **VERIFIED — capability absent** |
| **V-09** `iam-services@1.10.1` tarball/content/integrity | Registry reachable; tarball 17,592 B; SHA-1 `25378378…98bd` = `dist.shasum`; SHA-512 base64 `V/mbUuo…tivg==` = `dist.integrity`; 34 files incl. tokens/types/dist; README/types/dist falsely state no IAM refresh rotation (conflict C-01 vs backend); license UNLICENSED; registry gitHead `c8299d17…` ≠ tarball tree (0.1.0, missing tokens.ts); latest tag infra v1.9.0; main SDK `@idevance/iam-services` 1.9.0; S2 dependency `iam-services:1.10.1`, `.npmrc` HTTP, lockfile no integrity | ARTIFACT + SOURCE | Matrix §4; Register R-22 | **HASHES VERIFIED / build provenance UNKNOWN** |
| **V-11** IAM and ai-pm tenant model & boundary | IAM `iam_tenants` BIGINT seeded id=1 slug default; `iam_users.tenant_id FK`; **V1.0 correction:** V003 drops global username unique and creates `uk_tenant_username(tenant_id, username)` → username per-tenant unique; login tenant_slug default; JWT `tid`/`ct` (tenant 1 + platform_admin only). ai-pm verifies JWT requires `tid`, maps `provider='lmms'` + tid string 1:1 to `core.tenant` UUID auto-provision; principal per `(provider,tenant,subject)` inactive by default; first admin via env; roles from DB `tenant_member` (D5); Project/Team/Product/ProductMember/ProductProjectLink all tenant_id UUID scoped; Product membership explicit; no switch endpoint | SOURCE | Matrix §5; V0.5 §2 item 7; Register R-24 | **VERIFIED (V0.2 correction applied)** |
| Deployment config vs actual runtime | Config vs runtime parity table: topology/same-origin `/gw`/no TLS/no security headers/no CORS/JSON-only/cookie ignored match; **differences/discrepancies:** runtime serves Vue/Pinia build while deploy docs show `520c7f7` vs commit message `9211a61`; images `f7343c5` vs `2f5057a`; container env SMTP/public URL/image digest/commit UNKNOWN (SSH denied) | CONFIG vs RUNTIME separated; UNKNOWN explicit | Matrix §6, §7, §10 U-01…U-10 | **MIXED — discrepancies recorded, container state UNKNOWN** |

Runtime probe timing/scope: 2026-12-27 00:31–00:32 UTC (08:31–08:32 CST) from local host against `10.1.1.20` ports 8092 and 3000, read-only/state-free requests only.

---

## 7. Cross-document consistency verification

| Fact / rule | V0.5 | Matrix V1.2 | Register V1.2 | Plan V1.2 | Brief V3.0 | Consistent? |
|---|---|---|---|---|---|---|
| Backend pin `2f5057a6304d24be6f190429f03da6c644a07299`; S2/S3/S4/S5 pins | §2 | §1 | §6 | preamble | target/pins | YES |
| JSON-only refresh; cookie/CORS/Origin/CSRF absent; runtime confirms | §2, §6 | §2, §3, §6 | R-01/R-14/R-29 | §0 item 2 | required checks | YES |
| Refresh S1–S9 non-transactional; service-level IAM failures map to 401; pre-handler extraction/parse failures may return 422; replay revokes all; no grace/idempotency/fencing | §4.1/§4.2 | §8 | R-02…R-08/R-30 | WP-04/05/06 | required checks | YES |
| Retry policy & uncertain → re-login; old token never reused after dispatch | §4.3 | §8 | D-04 | WP-05 | verdict scope | YES |
| Baseline memory-only single-tab; no localStorage/sessionStorage sharing; cross-tab non-secret broadcast only | §3, §4.7 | — | D-02/D-03/D-11 | WP-05/11 | gates/checks | YES |
| Web Locks boundary: secure context only, unavailable on current HTTP, cannot sync tokens | §4.6 | §6 R1 | R-10/D-07 | WP-05 | required checks | YES |
| LogoutTransaction immediate hide/cleanup, one-shot temp, mutex, split refresh-credential/access-token result; 204 confirms receipt and completion of the refresh-row revocation operation only; global final credential state remains unconfirmed | §5 | §2 API-03/§8 | R-26/D-05/D-06/D-20 | WP-06/07 | required checks | YES |
| Two independent strategies: JSON current vs Cookie future (not available); no generic refresh(refreshToken) | §6 | §3/§4 | D-01/D-19/R-29 | WP-02/03 | required checks | YES |
| Forgot enumeration; reset token only via mail; SMTP unset/default localhost; Forgot not safe; Reset disabled/unlinked; API existence ≠ recovery | §7 | §9 | R-11/R-12/R-13/D-08/D-09 | WP-10 | required checks | YES |
| `iam_users.username` unique per tenant (V1.0 error fixed); ai-pm `tid` 1:1 mirror; Product/Project tenant scoped; no tenant switch | §2 item 7, §9 | §5 | R-24/D-10 | WP-01/07 | required checks | YES |
| SDK 1.10.1 hashes verified; non-rotation doc conflict; provenance UNKNOWN; no runtime dependency | §2 item 8 | §4 | R-22/D-17 | §0 item 5 | required checks | YES |
| Runtime 10.1.1.20: plain HTTP nginx Vue build no security headers; gateway 3000 direct; OPTIONS 405; `?token=`; container UNKNOWN | §2 item 9 | §6/§7 | R-15/R-16/R-17/R-31/R-32 | WP-12 | required checks | YES |
| Gates B-01…B-08 all OPEN | §10 | — | §2 | status | explicit | YES |
| Owner OD-AUTH-01…05 PENDING, not decided | §10 | — | §5 | status | explicit | YES |
| Status `READY_FOR_INDEPENDENT_REVIEW` | §11 | header | §6 | §7 | final | YES |
| UNKNOWN never shown as VERIFIED (U-01…U-10 carried) | §2/§10 refs | §10 | R-17/R-31 | §0 | required checks | YES |

---

## 8. Gate management attestation

| Gate | Status in this remediation | Evidence |
|---|---|---|
| B-01 Cookie Refresh / CSRF / Origin / CORS or Owner interim acceptance | **OPEN** (unchanged) | Register §2; V0.5 §6.2 |
| B-02 TLS + security headers + exposure | **OPEN** (unchanged; runtime reinforces) | Register §2; Matrix §6/§7 |
| B-03 Refresh concurrency/recovery protocol acceptance + backend gaps | **OPEN**; G-04/G-05/G-07 mandatory for every Production Pilot regardless of tab mode; G-01/G-02/G-03 block persistent/multi-tab session modes | Register §2; V0.5 §4.5/§10 |
| B-04 Forgot/Reset hardening | **OPEN** (expanded uniform mail/tests/public URL) | Register §2; V0.5 §7.2 |
| B-05 React Shell + IAM adapter/SDK | **OPEN** | Register §2; Plan §0.5 |
| B-06 Dependency registry integrity/license/provenance | **OPEN** (V-09 confirms risks) | Register §2, R-22 |
| B-07 Runtime conformance verification (config vs live) | **OPEN** (new runtime evidence, container UNKNOWN) | Register §2, R-17/R-31 |
| B-08 Owner decisions | **OPEN** | Register §5 |

## 9. Owner decisions attestation (not decided by executor)

`OD-AUTH-01` (refresh storage interim vs cookie), `OD-AUTH-02` (logout all-device semantics + unconfirmed wording), `OD-AUTH-03` (V1 single default tenant), `OD-AUTH-04` (V1 exclusions), `OD-AUTH-05` (Forgot page while B-04 OPEN) — all **PENDING** in Register §5 with options and executor recommendation only. No option is recorded as chosen.

## 10. Compliance / prohibition attestation

- No production code, schema, database migration, deployment config, IAM, `Idevance/frontend`, `Idevance/ai-pm-frontend`, `Idevance/infra`, `Idevance/deploy` repos modified.
- No implementation branch/PR created; no Connected Authentication started; no merge/release/deploy.
- No gate closed; no acceptance declared; no Owner decision made.
- This remediation is delivered on independent branch `docs/dev-task-170-auth-session-remediation`; next independent reviewer must use the exact candidate SHA pinned in Brief V3.0 as the sole review target.

**Final status:** **READY_FOR_INDEPENDENT_REVIEW**. Design not accepted; gates remain open.

## 3.1 Remediation Round 2 — R2-01/R2-02/R2-03

| Finding | Correction | Evidence | Required regression proof | Status |
|---|---|---|---|---|
| R2-01 Logout | Separate refresh-row revocation from Access Token invalidation. 204 confirms refresh rows only; current JTI blacklist is best-effort; other devices' JWTs may remain valid until expiry; no logout `perm_epoch` stamp. | Design V0.5 §5.1–§5.5; Register R-20/R-26/R-30/D-20/OD-AUTH-02; Plan WP-06 | 204 returns `logout_response_204` with row operation `completed`, global state `unconfirmed`, current Access JWT invalidation `unconfirmed`, and other-device JWT validity `may_remain_valid_until_expiry`; test Redis failure, successor race, other-device JWT and lost response; no `perm_epoch` assumption. | Documentation addressed; implementation tests pending |
| R2-02 B-03 | All six gates tracked. G-04/G-05/G-07 mandatory for every Production Pilot regardless of tab mode; G-01/G-02/G-03 remain blockers for persistent/multi-tab session modes. No silent closure. | Design V0.5 §10; Register §2; Mapping §8; Brief §7 | Reviewer confirms identical scope and all B-01…B-08 OPEN. | Documentation addressed; B-03 OPEN |
| R2-03 Refresh errors | Service-level IAM errors map to 401; extraction/malformed/missing input may fail before handler including 422; content-type may be 415. | Design V0.5 §6.1; API Matrix API-02; Plan WP-02/WP-06 | Adapter preserves 401 vs 422/415. | Documentation addressed |


## 11. Remediation Round 3 — R3-01 through R3-04

| Finding | Correction | Exact files / sections | Validation | Status |
|---|---|---|---|---|
| R3-01 Review Brief | Pin exact immutable candidate after candidate commit; fix links/versions; checklist covers Design V0.5, Matrix V1.2, Register V1.2, Plan V1.2 and Mapping V0.5. | Brief V3.0 §§1,5,7–11 | Brief sole target equals Mapping and both READMEs. | Addressed; final pin in handoff commit |
| R3-02 Mapping/README | V0.5 mapping successor; distinguish historical candidates; align SHAs/links; preserve V0.4 mapping. | Mapping V0.5 §§1,7–11; task README; root README | All indexes point to same candidate. | Addressed; final pin in handoff commit |
| R3-03 Logout semantics | Narrow machine-readable fields; separately show HTTP 204, row operation, successor uncertainty, current Access JWT uncertainty and other-device JWT validity. | Design V0.5 §§5.2–5.5; Register V1.2 Round 3; Plan V1.2 WP-06; Matrix V1.2 §12 | No field/copy claims global session invalidation. | Addressed |
| R3-04 B-03 boundary | Separate feasibility from production Pilot safety/authorization; analyze G-04/G-05/G-07; define local/internal/production conditions. | Design V0.5 §§4.5,5.5,10.1; Register V1.2 §§2/Round 3; Plan V1.2 §§0,0.1; Matrix V1.2 §12; Brief V3.0 §10 | G-04/G-05/G-07 mandatory for production Pilot; sequencing is not backend fencing; B-03 OPEN. | Addressed |

### R3 validation checklist

- [x] V0.4 Design and Mapping retained unchanged; V0.5 successors created.
- [x] Logout result reports only response and operation; global credential state remains unconfirmed.
- [x] Concurrent Refresh successor possibility and Access JWT limitations explicit.
- [x] G-04/G-05/G-07 remain mandatory for production Pilot; no frontend-only workaround is represented as backend security.
- [x] Local development/testing, controlled internal evaluation and Production Pilot separated using identical definitions.
- [x] B-01…B-08 OPEN; OD-AUTH-01…05 PENDING; Connected Authentication BLOCKED.
- [x] No implementation, merge, release or deployment authorized.


## 12. Remediation Round 4 — R4-01 through R4-03

| Finding | Correction | Evidence location | Validation required | Status |
|---|---|---|---|---|
| R4-01 Candidate provenance and evidence integrity | Identify `387637bd7a3523fc6aabfd1d707fa16d53efc559` as historical V0.5 candidate; distinguish ancestor `45f0ff509c692da945561233a5968e575fc99393` and handoff child `99086fede7eb60c95936ef097754864d9cfd683f`; preserve Round 3 report and add versioned correction; separate historical and Round 4 manifests. | Round 3 correction addendum; Round 4 report; Round 4 manifest; task README | Recompute blob SHA-1 and content SHA-256 for exact snapshots; one immutable R4 target pinned consistently. | Addressed — provenance and both snapshot-specific manifests verified |
| R4-02 B-03 terminology and Pilot boundary | Define Local development/testing, Controlled internal evaluation and Production Pilot identically. G-04/G-05/G-07 are mandatory Production Pilot prerequisites irrespective of tab mode; G-01/G-02/G-03 remain OPEN blockers for persistent/multi-tab modes. | Design §10.1; Register §2/Round 3; Plan §§0/0.1; Matrix §12; Brief §12; READMEs | Search all current docs for legacy single-tab pilot wording and verify all category definitions and gate conditions. | Addressed — canonical definitions and gate conditions verified across current documents |
| R4-03 Design version history | Replace stale V0.2-only summary with V0.1–V0.5 lineage and revision-specific changes; preserve all historical design files and review outcomes. | Design §0; task README | Verify historical artifacts unchanged and version lineage is consistent. | Documentation revised; validation pending |

The sole Round 4 review target is `a6f63c56648c867dfab0094a0d792157c32f6d9f`. The historical Round 3 report is not overwritten. Round 4 does not change architecture, close gates, approve Owner decisions, authorize implementation or accept the design.


### R4-02 canonical environment definitions

The following exact definitions are normative across the Design, Register, Plan, Matrix, Brief, Mapping and both READMEs:

- **Local development/testing:** mocks or isolated non-production IAM; synthetic accounts/data only; client state-machine implementation and testing; no claim of production safety.
- **Controlled internal evaluation:** isolated non-production infrastructure; synthetic/non-sensitive accounts; explicit written risk acceptance; named operators, manual monitoring and a documented stop procedure; no production tenant/data and no external users. This is **NOT a production Pilot**.
- **Production Pilot:** prohibited until G-04 server-side fencing, G-05 refresh-authenticated or equivalent expired-access-safe Logout, and G-07 distinct refresh error codes are implemented and independently verified; B-02 and all other applicable security gates are satisfied; and explicit Owner authorization is recorded.

G-04/G-05/G-07 are mandatory Production Pilot prerequisites regardless of one-tab or multi-tab frontend mode. G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. Client mutexes, request ordering, auth epochs, aborts and BroadcastChannel do not replace server-side fencing.
