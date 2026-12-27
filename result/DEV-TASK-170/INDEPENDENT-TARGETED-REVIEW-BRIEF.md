# DEV-TASK-170 — Independent Targeted Review Brief

**Status:** Review request V1.0 — submitted by design executor; **awaiting an independent reviewer not involved in authoring this candidate**
**Task:** [DEV-TASK-170 / Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Handoff branch:** `docs/dev-task-170-auth-session-design`
**Base commit:** `8ef4fd71e690bb6157f9d3315bb9d76a6260f7b6`
**Date:** 2026-12-27

> **Review target pin:** candidate documents commit **`9da30898ec9946d84fc336c4f40c6615e099edaf`** (child of base `8ef4fd71e690bb6157f9d3315bb9d76a6260f7b6`); blob SHAs are listed in [README.md — Review target pin](README.md#review-target-pin). The reviewer must verify those exact blobs at that commit; later commits must not silently change the reviewed content.
>
> Pinned blobs at `9da30898…`: V0.2 `cbaa543ac945a73d967c970d13c53c10eeee2842`; Evidence Matrix `391c6c5e1c2093ec47300c37392988b1f6ade269`; Risks & Decisions Register `a27fd4cfc9e64c69ab7be070212dc1149abdc469`; Implementation Plan `275b6c176721f00bc37058758bd8d245ace64694`; this Brief `a361825cefff54ab9e1b0435bea9c754e5c28590`; V0.1 (historical) `2e7896e5dc20ce1053581b0ba9db610117ec155b`. This Brief was updated only in this pin header and §9 after content freeze; its substantive sections are identical to blob `a361825cefff54ab9e1b0435bea9c754e5c28590`.

---

## 1. Purpose

Obtain an independent, targeted review of the DEV-TASK-170 design revision that:
1. Verifies the **authoritative-source claims** in the [IAM API Contract Evidence Matrix](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) against the pinned source repositories (not against the author's summary).
2. Judges whether the corrected design in [Authentication & Session Security Design V0.2](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md) is internally consistent with the verified backend, honestly discloses every limitation, and resolves the token-storage / refresh / session-lifecycle questions without inventing capabilities.
3. Judges whether [Security Risks and Decisions Register](SECURITY-RISKS-AND-DECISIONS-REGISTER.md) correctly separates verified facts, design decisions, Owner decisions and open blockers.
4. Judges whether the [React Authentication Implementation Plan](REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md) is compatible with the current React App Shell state (DEV-TASK-169 V0.2; `Idevance/frontend` bootstrap-only) and does not cross task boundaries (no Vue migration, no AI Chat/Streaming/Tool Calling/Human Gate, no backend changes).

The reviewer is **not** asked to approve Connected Authentication implementation, close security gates, or merge anything. This is a design-candidate review only.

---

## 2. Review inputs (immutable pins to reopen independently)

| Input | Pin | Notes |
|---|---|---|
| Candidate documents | `Idevance/dev-ai-om` @ review target commit in README pin; branch `docs/dev-task-170-auth-session-design` | Blob SHAs listed in README |
| IAM backend + gateway + shared libs + SDK source | `Idevance/infra` @ `2f5057a6304d24be6f190429f03da6c644a07299` | Authoritative source; reopen files/lines cited in Matrix §6 |
| Reference Vue client | `Idevance/ai-pm-frontend` @ `0d314bfbf97491f30b6f740fa915785c638d4109` | Frontend evidence only — not backend fact |
| IAM consumer (tenant mapping) | `Idevance/ai-pm` @ `05cbe10f7d5f5ba563361345653bb682d8cdc5db` | `apps/pm-api/src/auth.rs`, project tenant schema |
| Deployment scenario | `Idevance/deploy` @ `751a5bfc9d2b7274fd7ddc1b4d21248dd7cc518f` | `scenarios/single-node-all-in-one`; documented target, not live probe |
| React target repo | `Idevance/frontend` @ `1943af3de255cc8d052484d6cfa2ec4a38880a7e` | README-only bootstrap |
| Published SDK artifact | `iam-services@1.10.1`, tarball SHA-1 `25378378547c38ae7c61c560f00e4e72e8dc98bd`, registry `http://10.1.1.12:14873/iam-services` | Downloaded and inspected by author; reviewer should re-download or verify hash if registry reachable |
| Prior design baseline | `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md` | Superseded; kept for diff inspection |
| Architecture dependency | `result/DEV-TASK-169/REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.2.md`, `PRODUCT-PROJECT-ROUTING-ARCHITECTURE-V0.2.md` | OD-02=A and Shell context |

---

## 3. Mandatory reviewer verification tasks

The reviewer must independently reopen the source and attempt to **falsify** each central claim; do not accept the Matrix text at face value.

| # | Claim to verify | Where source must be checked |
|---|---|---|
| V-01 | Login route/DTO/response exactly `{username,password,tenant_slug?}` → `LoginResponse`; no tenant/email login; errors collapse to 401 plain text | `infra/.../routes/auth.rs`, `dto/auth.rs`, `service/auth_svc.rs` |
| V-02 | Refresh is JSON-only; no cookie read/write anywhere in iam-service or gateway; no CORS/OPTIONS/Origin/CSRF | `routes/auth.rs`, `dto/auth.rs`; repo search in `services/iam-service`, `services/api-gateway` |
| V-03 | Refresh rotates every time; replay revokes **all** user refresh tokens; no session family column; response `401 token expired` indistinguishable | `service/auth_svc.rs`, `migrations/postgres/V001__init.sql`, `tests/refresh_rotation_fix_e_test.rs` |
| V-04 | Effective refresh TTL is hard-coded 30 days sliding; config `refresh_token_ttl_days: 7` unused | `service/auth_svc.rs`, `config/config.default.yaml`, config struct |
| V-05 | Logout requires valid Bearer; revokes all user refresh tokens; blacklists current `jti` best-effort; expired access token → 401 and no revocation | `routes/auth.rs`, `service/auth_svc.rs`, `libs/jwt-ctx/src/principal.rs` |
| V-06 | Change password sets 90-day expiry, revokes all refresh tokens, stamps `perm_epoch`; gateway rejects old access tokens (fail-closed 503 on Redis error) | `service/auth_svc.rs`, `service/perm_change.rs`, gateway `middleware/mod.rs` |
| V-07 | Reset token TTL 30 min, single-use conditional consume, reissue consumes prior, revokes all refresh tokens, `perm_epoch`; reset link carries `?token=` | `service/self_service.rs` |
| V-08 | Forgot password returns 204 for unknown/disabled, 500 `IAM_EXT_9201` for existing when SMTP unconfigured, 502 `IAM_EXT_9202` on delivery failure; documented deployment lacks SMTP env/config mount and public base URL | `service/self_service.rs`, `error.rs`, `config/config.default.yaml`, `deploy/scenarios/single-node-all-in-one/docker-compose.lmms.yml`, `.env.example` |
| V-09 | Published SDK 1.10.1 README/types claim IAM refresh does not rotate (contradicts backend); package provenance: unscoped name, `UNLICENSED`, no v1.10.1 tag in infra, lockfile entry lacks integrity | Extract 1.10.1 tarball; `infra/sdk/iam-services/package.json`; `ai-pm-frontend/package.json`, `.npmrc`, `pnpm-lock.yaml` |
| V-10 | Gateway accepts `?token=` query access tokens; protected-route checks including blacklist/perm_epoch; gateways/nginx have no CSP/Referrer-Policy/HSTS; nginx serves plaintext 80 and proxies `/gw` same-origin | gateway `middleware/mod.rs`, `config/routes/*.toml`, `config/rate-limits.toml`; `ai-pm-frontend/docker/nginx.conf`; deploy compose |
| V-11 | Tenant identity model: IAM tenant BIGINT slug default seeded; JWT `tid`; ai-pm mirrors `tid` 1:1 to `core.tenant` and Project rows are tenant-scoped | `iam` migrations/service, `ai-pm` `apps/pm-api/src/auth.rs`, migrations |
| V-12 | `/iam/users/me` returns `UserResponse` without roles/permissions; login/refresh `UserInfo` has roles/permissions | `dto/user.rs`, `dto/auth.rs`, `routes/users.rs` |
| V-13 | Password policy server-side is length-only (old 6–128, new 8–128); Vue UI rule is not backend policy | `dto/auth.rs`, `routes/auth.rs`, `service/auth_svc.rs` |

---

## 4. Review questions (answer each explicitly)

1. Does every API/security statement in V0.2 map to a pinned source/test/config line, and is any statement promoted beyond evidence?
2. Are the corrected conclusions on **token storage** (memory-only access; HttpOnly cookie unavailable; no default browser-readable refresh persistence; Owner decision required) honest, complete and implementable?
3. Is the refresh protocol adequate for **rotation + user-wide replay revocation + multi-tab**? Are single-flight, cross-tab lock, rotation replacement, terminal-401 and no-retry rules sufficient, or is a backend session family/grace window required before any persistent mode?
4. Are logout / change-password / reset-password session-revocation semantics described consistently across V0.2, Register and Plan (no contradictory definitions)? Is the expired-access-token logout gap handled honestly?
5. Is the **Forgot Password** gate justified given the enumeration evidence? Is Reset Password token handling (query token, strip, neutral errors) adequate?
6. Are CORS/CSRF/Origin/TLS/security-header limitations correctly stated, and does the same-origin `/gw` constraint follow from evidence?
7. Is redirect safety stricter than the reference and correct (backslash/encoded/control/scheme attacks)?
8. Are tenant / Product / Project boundaries and cache isolation accurately derived without claiming multi-tenant UX that does not exist?
9. Does the React plan fit the current App Shell state (bootstrap-only, DEV-TASK-169 V0.2) without migration of Vue/Pinia and without mixing AI Chat/streaming/tool calling/human gate?
10. Are all unresolved items marked UNKNOWN/blocked with precise gate IDs (B-01…B-08), and are Owner decisions minimal and actually necessary?
11. Were any prohibited actions taken (source modifications in frontend/ai-pm-frontend/infra/deploy; implementation branch/PR; gate closure/self-approval; merge/publish/deploy)?
12. Is anything in the evidence conflict register (C-01…C-07) mis-resolved or missing?

---

## 5. Required finding format

Each finding must contain:
- **ID** (`REV-170-<nn>`)
- **Severity** (`blocker` / `major` / `minor` / `observation`)
- **Document & location** (file + section/line)
- **Claim under review**
- **Evidence** (pinned commit + file/line/test or reproduction command)
- **Impact**
- **Required correction** (or acceptance rationale)
- **Category** (`evidence-error`, `design-gap`, `scope-creep`, `process-violation`, `clarity`)

---

## 6. Verdict options and meaning

| Verdict | Meaning |
|---|---|
| `APPROVED_FOR_DESIGN_HANDOFF` | Candidate documents are accurate and internally complete for design handoff; open gates remain open and must still be closed by their owners before implementation. **Does not approve Connected Authentication implementation or close any security gate.** |
| `APPROVED_WITH_CONDITIONS` | Acceptable after listed corrections; conditions must be re-checked by reviewer. |
| `REJECTED` | Material evidence errors or design contradictions; rework and resubmit. |
| `INCOMPLETE` | Evidence insufficient to judge; specify missing verification. |

**Firewall:** Even with `APPROVED_FOR_DESIGN_HANDOFF`, Connected Authentication remains BLOCKED until B-01…B-08 are individually resolved with evidence and any backend/deployment changes are separately authorized. The design executor cannot self-approve; the reviewer must be independent of the authoring session.

---

## 7. Out-of-scope / prohibited reviewer-side actions

- Do not modify implementation repositories (`Idevance/frontend`, `Idevance/ai-pm-frontend`, `Idevance/infra`, `Idevance/deploy`) or backend API/schema/deploy configs.
- Do not create implementation branches/PRs or start Connected Authentication implementation.
- Do not merge/release/deploy or close security gates on behalf of the Owner.
- Review report goes to `result/DEV-TASK-170/` (new file, e.g. `INDEPENDENT-REVIEW-REPORT-V1.0.md`) via the approved repository workflow, and a summary comment on Issue #60.

---

## 8. Expected reviewer deliverable

1. Review report with verdict, finding table, per-question answers (§4), and a short "verified / contradicted / unverifiable" reconciliation table against V-01…V-13.
2. Explicit statement of which gates (if any) the evidence in this candidate **opens for Owner decision** vs still blocks (none should be closed by review alone unless Owner authority is separately recorded).
3. Issue #60 comment linking the report commit and listing any required corrections.

---

## 9. Handoff metadata

- Author role: design execution agent (not reviewer).
- Prepared artifacts: V0.2 design, Evidence Matrix, Risks & Decisions Register, React Implementation Plan, this Brief, README index.
- Review target: see [README.md — Review target pin](README.md#review-target-pin).
- Issue: https://github.com/Idevance/dev-ai-om/issues/60