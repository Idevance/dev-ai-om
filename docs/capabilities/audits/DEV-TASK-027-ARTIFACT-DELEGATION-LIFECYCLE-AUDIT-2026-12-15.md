# DEV-TASK-027 — Artifact Delegation (LMMS 授权凭证) Lifecycle Audit — 2026-12-15

- Task: DEV-TASK-027 Domain Object Audit (In Progress / Authorized read-only)
- Review registration: DEV-REVIEW-015 §50 (author-side source audit tranche; independent adversarial review NOT YET PERFORMED)
- Report status: author audit evidence only. This report is NOT independent review, NOT DEV-TASK-027 acceptance, and authorizes no implementation.
- Audit date: 2026-12-15

## 1. Objective and scope

Audit the complete lifecycle of the cross-service **Artifact Delegation** contract — the short-lived RS256 JWT that AI-PM mints as the sole delegation issuer (候选 B) and artifact-service verifies to authorize viz artifact write/read operations:

1. Enumerate every production delegation producer, the exact claims contract, and every consumption path on both sides.
2. Trace the designed lifecycle controls — issuance ledger (`pm_delegation`, "签发即写，写入失败即不签发"), online jti revocation (Q1), issuance audit, §3.0 issuance verification chain — against the implemented source.
3. Reconcile schema/migrations, tests, outbox/MCP/worker surfaces, and the SEM boundary.
4. Classify the contract per the DEV-TASK-027 sharing taxonomy (Cross-Service Contract implemented as a vendored client SDK).

Out of scope: LMMS token-service internals, artifact-service generation worker behavior, frontend viz consumption, any remediation.

## 2. Fixed source baselines

| Repository | Audit baseline | Observed remote tip at audit time | Drift |
|---|---|---|---|
| `Idevance/ai-pm` | `master @ 44bd2be64838032f409708d817d80c7959c0ded3` | `44bd2be6` (= origin/master) | none |
| `Idevance/artifact-service` | `main @ c83aa1c99b35cfb5490125ad7a2e18524fee8b1c` | `c83aa1c9` (= origin/main) | none |
| `Idevance/sem` | `main @ 73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` (task-pinned audit baseline) | `e242eee7` (= origin/main, PR #28 merge) | **recorded, not substituted** — `73e64369` is an ancestor of `e242eee7`; the task statement's `0ac63c8` is also an ancestor of `e242eee7`. SEM evidence below cites `73e64369` only |
| `Idevance/dev-ai-om` (this repo) | `d3134054c55c5715696cac524971fd15cb89a364` | `d3134054` | none |

All evidence below was read with `git show <baseline>:<path>` against these exact commits. No working-tree reads, no tests executed, no services or databases used.

## 3. Method and inspected files

Static source inspection only. Every file cited below was fetched at the pinned commit; blob SHAs recorded.

AI-PM @ `44bd2be6`:

| File | Blob |
|---|---|
| `crates/idevance-artifact-client/src/delegation.rs` | `3f001f47d19b2deab4778b00953066831e7066cf` |
| `crates/idevance-artifact-client/src/signer.rs` | `4cd06153aca6032926afaa5c87809e2a56f8a5e1` |
| `crates/idevance-artifact-client/src/delegating.rs` | `c4217bdda94c35627b8ce4ec6fa781b8c9f67e71` |
| `crates/idevance-artifact-client/src/canonical.rs` | `f1629f1e30a8af0d69fd110e1b62125d2822cb82` |
| `crates/idevance-artifact-client/src/lib.rs` | `ee7000b0f57cdba9a60cd444a143a2eaf045b505` |
| `crates/pm-infrastructure/src/artifact_gateway.rs` | `05b7d2a7a5c64c054b8ab1cc2ff3bbfc4aa807ea` |
| `crates/pm-infrastructure/src/artifact_publisher.rs` | `57934363f06f150c8894f8f958a1712d9cbc5b8a` |
| `crates/pm-application/src/visualization/artifact_service.rs` | `ab52e1a7b7ffb5edc639a47990a4b3581ec0b64d` |
| `apps/pm-api/src/routes.rs` | `8e9acbd505b4319feac18c89639fa7784958e193` |
| `apps/pm-api/src/viz_handlers.rs` | `230433ef9fc694739c1976bde364e28d9912929e` |
| `apps/pm-api/src/auth.rs` (aud check only) | file at `44bd2be6` |
| `crates/pm-infrastructure/tests/artifact_publisher.rs` | `52dd0b5cf9d3a8b1abe526591bf36ea3d50beb25` |
| `crates/pm-infrastructure/tests/integration_sdk_smoke.rs` | `74408f4252fe3eab33f65b477a7fea81d5466b74` |
| `docs/architecture/WP-LMMS-DELEGATION-01-AI-PM-INTEGRATION.md` | `131344e9e6cda47842ed5dbf87fa70ee0ba260bc` |
| `migrations/` (66 files, directory listing + grep) | — |

artifact-service @ `c83aa1c9`:

| File | Note |
|---|---|
| `crates/artifact-application/src/port/revocation.rs` | revocation port + `FailClosedRevocationChecker` |
| `crates/artifact-infrastructure/src/delegation/mod.rs` | `ClosedDelegationVerifier` deny-all default |
| `crates/artifact-infrastructure/src/delegation/ai_pm.rs` | real verifier (候选 B): RS256 kid-strict, aud/purpose constants, time rules |
| `crates/artifact-application/src/service/operation_binding.rs` | V10 write binding (W1–W9) |
| `apps/artifact-api/src/state.rs` + `config.rs` | verifier assembly by `ARTIFACT_API_DELEGATION_ISSUERS` |
| `apps/artifact-api/src/routes/mod.rs` | full route surface |
| `docs/security/WP-LMMS-DELEGATION-03/REMAINING-BLOCKERS.md` | AS-side own blocker register |

SEM @ `73e64369`: `git grep -i delegat` returns documentation-only hits (`docs/architecture/*draft*.md`); **zero SEM implementation** references delegation tokens. The delegation contract is AI-PM ↔ artifact-service only.

## 4. Production call chain (as implemented)

### 4.1 Issuance (write path)

1. viz REST write endpoints (`viz_handlers.rs`: create-draft ~L316, request-approval ~L368, decide-approval ~L397) gate with `require_project_visible` + `require_human_decision_context` (machine channels → 403).
2. `pm-application::visualization::artifact_service::create_draft` (blob `ab52e1a7`, ~L273–345): resolves `tenant_id` from `core.project` (DB), `lmms_tid` from `core.tenant.external_key`, and calls the `ArtifactPublisher` port with `subject = actor.principal_id` (the DB-authenticated principal, not a client-supplied identity). Port unconfigured → `VizError::ServiceNotConfigured` 503, fail-closed, no mock/degrade.
3. `pm-infrastructure::artifact_publisher::DelegatingArtifactPublisher` (blob `57934363`): builds a `Grant` per call with **`delegation_id = Uuid::new_v4()`** (`grant()` helper, "DEV 纯签名装配：delegation_id 每次新生成"), then `delegating.create_artifact` / `create_version_session` / `commit_version` / `set_current_version` / `request_generation`.
4. `idevance-artifact-client::DelegatingClient::send_write` (blob `c4217bdd`, ~L394–425): request bytes finalized first (`prepare_*` → `WriteBinding` with v1 canonical fingerprint), then `signer.write_claims(binding, grant)` (blob `3f001f47` `build_write_claims`) — single action from the binding (caller cannot supply actions; claims fields are private), target-binding matrix checked **before signing** (fail-closed), `caller_request_id` mandatory for writes, `jti = Uuid::new_v4()`, TTL from the signer (default 120s, ≤300s hard cap, `issuance_window`), `aud="artifact-service"`, `purpose="delegation"` (compile-time constants) — then `Rs256Signer::sign_claims` (blob `4cd06153`; RS256, kid header, ≥2048-bit key, `Debug` redacts key material).
5. HTTP bearer call to artifact-service. `Delegated<T>` returns the claims (`jti`/`exp`) "供调用方撤销或对账" — **no production consumer exists for this return value** (§5 DELG-01).

Production assembly: `routes.rs` (~L232–245) `VizPublisherWiring::FromEnv` → `DelegatingArtifactPublisher::from_env()` → `Self::new(ArtifactGatewayConfig{...})` = `Rs256Signer` pure-signing assembly. Env: `ARTIFACT_SERVICE_BASE_URL/_ISSUER/_SIGNING_KID/_PRIVATE_KEY_PEM`; any missing/invalid → publisher `None` → write paths 503 fail-closed. JWKS exported at `GET /.well-known/jwks.json` (routes.rs:292, handler ~L677) from the same signer.

### 4.2 Publish (approval path)

`decide_approval` (blob `ab52e1a7`, ~L470–560): one PostgreSQL transaction — approval row `FOR UPDATE`, pending check, target-hash/version drift checks, then (approve) service `publish_version` **inside the open transaction**, then local approval/artifact/audit writes. `publish_version` (blob `57934363`) performs `commit_version` then `set_current_version` — **two independent HTTP calls, each minting its own delegation** (fresh `delegation_id`/`jti`); `set_current_version` is called with `expected_current_version_id: None`.

### 4.3 Read path and byte plane

`fetch_spec` / `fetch_output` (blob `57934363`): mint one reusable `ReadAction::VersionRead` token per call (`authorize`, no request binding), call `get_version`/`list_versions`; **output/spec bytes are then downloaded directly from the LMMS file-service object store** (`store.get(tid, object_id)`), not through any artifact-service route.

### 4.4 Verification (artifact-service @ `c83aa1c9`)

- Assembly (`apps/artifact-api/src/state.rs`): `ARTIFACT_API_DELEGATION_ISSUERS` empty (default) → `ClosedDelegationVerifier` — **all business APIs deny-by-default**; non-empty → `AiPmDelegationVerifier`.
- `ai_pm.rs`: RS256 verify (alg pinned, kid-strict against fixed JWKS URL), `aud` compared against the compile-time constant (config cannot override, R2-F-06), `purpose=="delegation"`, actions ∈ AS action enum, tenant dual-claim discipline (P0-01: `tenant_id` UUID is the only authorization scope; `lmms_tid` trace-only), time rules (`validate_time_claims`: `exp>iat`, `exp-iat ≤ 300`, skew 60s, nbf ≤ exp). Error messages never contain the token.
- Write binding (`operation_binding.rs`, V10 wired at W1–W9): `caller_request_id` token-vs-request equality, v1 canonical fingerprint re-derived from method + instantiated path + caller + raw body bytes (never from caller-controlled headers), `artifact_id` exact match on target-addressed routes (claim present on W1 create / W9 cancel → literal reject, D2), `operation_id` exact compare only for `generation:cancel` (`generation_job:{job_id}`). Fail-closed → 403 `SCOPE_DENIED`.
- jti single-consumption arbitration is deliberately delegated to existing idempotency mechanisms (WP-03 O-5: AS adds no jti table).

## 5. Findings

### DELG-01 — Delegation issuance ledger and revocation lifecycle are absent on both sides — **P2 (CONFIRMED, source level)**

**Design intent** (`WP-LMMS-DELEGATION-01-AI-PM-INTEGRATION.md`, blob `131344e9`, DRAFT awaiting second-round independent security review; AS-side contract docs at `c83aa1c9`):

- Issuer requirement #2: "**签发即写 `pm_delegation` 记录（fail-closed）**；签发事件入审计".
- Issuer requirement #4 (Q1 adjudication, "P0 必做"): new migrations `pm_delegation` + `pm_delegation_revocation` (jti PK, status, reason, 7-day retention); internal endpoint `GET /internal/delegation-revocations/{jti}`; AS write paths query per request; AI-PM downtime = AS write plane fail-closed 503 (explicitly accepted); transaction-scoped batch revocation; admin emergency revocation.
- SDK contract (`signer.rs` module doc): issuance-record persistence belongs inside a wrapped `DelegationSigner::sign` — "签发即写，写入失败即不签发" (contract §5.1 fail-closed).

**Implementation at the pinned baselines:**

1. `git grep -i delegation` across all **66** active ai-pm migration files (0001_baseline + 0002–0066) returns **zero** matches. No `pm_delegation`, no revocation table exists.
2. `git grep jti` over ai-pm `apps/`, `crates/pm-application/`, `crates/pm-infrastructure/src/` returns exactly one hit: the `artifact_gateway.rs:7` comment describing the future "delegation_id → jti/exp 落库" implementation. No jti/exp is persisted anywhere in ai-pm.
3. `publisher.rs::grant()` mints `delegation_id = Uuid::new_v4()` per call; the `Grant.delegation_id` field's own doc comment says "AI-PM 侧签发记录 ID（`pm_delegation` 外键）" — **the referenced table does not exist**; the field is a random non-recoverable label.
4. No issuance audit event: `append_audit` calls exist for viz lifecycle (`viz.approval.decided`), none for delegation issuance; no outbox event family exists for delegation (consistent with the §43 outbox catalog — no such family is registered).
5. `Delegated<T>.delegation` claims are returned "供调用方撤销或对账" (`delegating.rs` ~L80): repository-wide search finds **no production consumer** of `into_parts()`/`claims()` outside the SDK tests.
6. artifact-service side: `DelegationRevocationChecker` port + `FailClosedRevocationChecker` exist (`port/revocation.rs`) — `git grep` shows `is_revoked`/`DelegationRevocationChecker` appear **nowhere** in `artifact-infrastructure/src/`, `artifact-api`, or `apps/` outside that port file and its unit test. The checker is not in AppState; no request path consults revocation. AS-side `REMAINING-BLOCKERS.md` records this as an open blocker ("未进入 AppState、无任何请求路径消费").
7. **Stale-doc contradiction inside AS source**: `port/revocation.rs` module doc claims "端点落地前，生产装配使用 [`FailClosedRevocationChecker`]：无条件不可用 = 写路径保持关闭（503）". This is **inverted relative to the actual assembly** (`state.rs` wires only the verifier; if the doc were true, every delegated write would 503 and the live viz channel — the only production wiring — would be dead). Same class of stale-comment defect as §43's WP-3 handler comment; do not cite the doc statement as runtime behavior.

**Consequence:** every delegated operation at this baseline is an untracked credential: after a token is minted, neither side can enumerate, reconcile, revoke, or audit it. The residual exposure window per token is bounded only by the enforced TTL (≤300s), and read tokens are explicitly reusable within TTL by design (Q1 accepted read residual). The kill switch required by the Q1 adjudication ("AI-PM 停机 = AS 写平面 fail-closed") does not exist — an AS deployment with `ARTIFACT_API_DELEGATION_ISSUERS` configured keeps accepting writes regardless of AI-PM health.

**Counter-evidence checked:** TTL cap is enforced at three independent layers (client `issuance_window`, signer `with_ttl`, AS `validate_time_claims`); AS default assembly is deny-all; claims are structurally single-action; jti replay is arbitrated by endpoint idempotency (AS-1/AS-2). None of these substitutes for a ledger/revocation path; they bound, not close, the gap.

### DELG-02 — Production wiring uses the DEV-grade pure-signing hook; the designed production injection point is dead code — **P2 (CONFIRMED, source level)**

- `artifact_gateway.rs` (blob `05b7d2a7`) labels `ArtifactGateway::new` "纯签名装配（签发记录不落库；联调/DEV 用）" and `with_shared_signer` as the production injection point ("生产：带签发记录持久化的 `DelegationSigner` 实现").
- The **only** production assembly path is `routes.rs` → `from_env()` → `Self::new` (pure signing). `ArtifactGateway` itself has **zero production callers** (only `artifact_publisher.rs` reuses its config struct; the gateway struct is constructed in tests only); `with_shared_signer` has **zero callers** anywhere.
- `DelegatingClient::with_signer` doc repeats the rule: "`Arc<Rs256Signer>` 可直接传入（纯签名，不持久化签发记录）；生产接入请传包装了签发记录的实现."
- Structural consequence: the fail-closed issuance invariant (§5.1) cannot be instantiated on the live path without code change — `from_env()` hardcodes `Self::new`.

Severity is calibrated P2 (not P1): the credential mechanics themselves are sound (single-action, request-bound, short TTL, kid-strict, deny-by-default); the missing piece is exactly the ledger/revocation lifecycle of DELG-01, and the viz channel is the only consumer. Runtime exploitability is NOT VERIFIED and not claimed.

### DELG-03 — §3.0 delegation-issuance verification chain gate not implemented; user-JWT audience validation still `None` — **P3 at this baseline (design-status mismatch, narrowed)**

- Design gate (F-25 / §2 item 0): the §3.0 chain (verify user JWT with `Some("coder-micro-services")` + purpose + ct/roles/human filters) must exist and pass tests **before the issuer is enabled**.
- Implementation: delegation minting is coupled to the viz REST path's existing gates (`require_project_visible` + `require_human_decision_context`), which do not re-verify the caller's user JWT audience; `apps/pm-api/src/auth.rs:289` still calls `verify_token(token, jwks, None)` — user-JWT `aud` is not validated at `44bd2be6` (P0-02 unchanged).
- **Narrowing (important):** the threat the §3.0 chain primarily addresses — caller-supplied `actions` / arbitrary claims — is structurally impossible on this path: `DelegationClaims` fields are private, `build_write_claims` derives the action exclusively from the SDK-finalized `WriteBinding`, and no ai-pm code path lets a client influence claims beyond the DB-verified project/tenant/actor triple. The unimplemented gate is therefore a documented-process violation (the doc says the issuer must not be enabled before the gate lands; the issuer *is* wired), not a demonstrated claims-forgery path. Runtime impact NOT VERIFIED.
- Provenance: the design doc pins baseline `d0e72fa6` (older than `44bd2be6`) and is marked DRAFT/WAITING FOR INDEPENDENT SECURITY REVIEW — the implementation exists despite the doc's own "第二轮独立安全评审通过前不得实现" gate. Recorded as governance/process observation; adjudication belongs to the Owner.

### DELG-04 — Output byte plane bypasses the delegation-authorized surface at both ends; 3 of 15 mintable actions have no AS route — **P3 (CONFIRMED, source level)**

- AS route surface (`routes/mod.rs:23–71`, full enumeration): health/ready/generators, artifacts CRUD, versions, commit, set-current, references, generation-jobs (request/get/by-caller/cancel). **No output download / archive / delete route exists** at `c83aa1c9`.
- Client vocabulary `Action::ALL` (15 actions, blob `3f001f47`) includes `output:download`, `artifact:archive`, `artifact:delete` — none has an AS route to consume it; `Action::OutputDownload` additionally has **no mint path** on the client (read tokens cover only `ReadAction::{ArtifactRead,VersionRead,GenerationRead}`; write methods never map to it). Dead vocabulary in a frozen 15-action contract.
- AI-PM `fetch_output`/`fetch_spec` download bytes via the LMMS `FileServiceStore` under the tenant `tid` (`store.get(tid, object_id)`), outside artifact-service authorization entirely; the minted `VersionRead` token authorizes only the AS metadata calls.
- Consequence: access control for artifact bytes rests entirely on the LMMS file-service trust boundary (design doc F-24: "链路未满足六条受信要求前保持 fail-closed" — the file-service link's current trust status is a separate audit item, NOT VERIFIED here). Corroborates the 0.5 normalization audit's byte-plane observation, now pinned at `c83aa1c9` with the route enumeration as evidence.

### DELG-05 — `publish_version` is a two-delegation, two-call sequence without CAS on the current-pointer switch — **P3 (CONFIRMED, partially by design)**

- `commit_version` and `set_current_version` are independent HTTP calls with independent delegations (fresh `delegation_id`/`jti` each); a failure between them leaves the version committed (`ready`) but not current. The local transaction rolls back (approval stays pending, retryable) — the residual window is **documented in the port module doc** ("服务成功而本地提交失败 → 服务版本已 ready 但本地仍 draft…重试会被服务端 pending→ready 幂等性拒绝，需人工对账").
- `set_current_version` is called with `expected_current_version_id: None` (`publisher.rs`): the AS optimistic-CAS anchor exists but is not exercised by the only ai-pm caller; concurrent `setCurrent` from another writer could interleave undetected.
- The service call executes while the local transaction holds the approval row lock (long-lived external HTTP inside a DB transaction) — latency/failure propagation is bounded by transport timeouts, not verified here.
- Disposition: partially intended (documented residual window + explicit ordering contract). The missing CAS anchor and the no-backfill reconciliation path are design-debt items requiring an Owner contract decision, not silent defects.

## 6. Confirmed strengths (PASS)

1. **Claims construction is caller-proof**: private fields; single exact action per token (15-action frozen matrix, 11W/4R, unit-tested `actions_mirror_the_contract_exactly`); wildcard parsing impossible (`Action::parse("*") == None`, tested); write tokens carry the v1 request fingerprint pair computed over SDK-finalized bytes, so "签发的" and "发送的" cannot diverge (V10).
2. **Target binding is fail-closed pre-signing**: narrowing mismatch, narrowed-on-targetless (create/cancel, D2), and cancel `operation_id` mismatch all reject before any signature or network call (tested).
3. **TTL discipline**: ≤300s inclusive enforced at `issuance_window`, at `Rs256Signer::with_ttl`, and server-side (`MAX_TOKEN_TTL_SECS=300`, `exp>iat`, skew 60s); recommended 120s default (tested).
4. **Audience/purpose are compile-time constants on both sides**; AS config cannot override the audience trust root (R2-F-06).
5. **Deny-by-default assembly**: empty issuer list → `ClosedDelegationVerifier` rejects everything; `kid`-strict JWKS with https trust root (loopback http dev-only).
6. **AS-side V10 binding is genuinely wired** at all nine write entries, re-deriving the fingerprint from method+path+caller+raw-body bytes, never from caller-controlled headers; fail-closed 403 semantics.
7. **Key hygiene**: ≥2048-bit enforcement, key material redacted in `Debug`, dedicated env injection, JWKS-only public export at `/.well-known/jwks.json`.
8. **SEM boundary clean**: no delegation implementation in SEM at `73e64369` (docs-only hits); AI-PM worker/outbox/MCP surfaces have zero delegation writers (grep across `apps/ai-pm-worker`, `crates/pm-infrastructure` worker modules, `pm-mcp` — the 26 registered MCP tools include no artifact/viz publish tool).

## 7. Schema / migration reconciliation

- Active ai-pm migrations at `44bd2be6`: **66 files** (`0001_baseline.sql` + `0002`–`0066`). Zero delegation-related DDL. Design-target tables `pm_delegation` / `pm_delegation_revocation` absent.
- `0061_viz_artifact_service_ref.sql` (blob `f1807e3a`) adds the local `viz.artifact` service-reference columns (`service_artifact_id`/`service_version_id`) — the only schema footprint of the artifact-service integration.
- artifact-service side is the contract authority for its own tables (out of this audit's AI-PM ledger scope; its WP-03 O-5 decision explicitly adds **no** jti table).
- No trigger/FK/CHECK surface exists for delegation on the ai-pm side (nothing to reconcile); this is the finding itself (DELG-01), not a separate gap.

## 8. Test-source coverage (inspected, NOT executed)

- AI-PM client crate: extensive unit coverage of claims/signing/binding/TTL (delegation.rs 8 tests, signer/canonical/client tests) — mechanics-level.
- `pm-infrastructure/tests/artifact_publisher.rs` (blob `52dd0b5c`): 4 adapter tests (commit→set-current order, service refs, fetch_spec manifest/None, object-store upload + seecode + SVG fetch) against local mock servers. None asserts delegation claims content, `delegation_id` provenance, issuance persistence, or revocation.
- `integration_sdk_smoke.rs` (blob `74408f42`): gateway construction error cases (short-key rejection).
- **Absent everywhere on the ai-pm side**: issuance-ledger write/fail-closed test, revocation flow, grant tenant/project provenance test at the publisher layer (adapter tests use synthetic tenant/project), token-leak hygiene test (log redaction is implemented but untested at the adapter level).
- AS side: `FailClosedRevocationChecker` port unit test ("never allows writes"); verifier/binding security matrix claimed by AS docs; revocation-path 403/503 integration evidence explicitly missing per AS `REMAINING-BLOCKERS.md`.
- Runtime behavior of either side, deployed AS configuration (`ARTIFACT_API_DELEGATION_ISSUERS`), and end-to-end viz publish flows: NOT VERIFIED.

## 9. NOT VERIFIED items (runtime / external)

1. Any runtime execution: no token was minted, no HTTP call made, no database consulted.
2. Whether deployed environments configure `ARTIFACT_API_DELEGATION_ISSUERS` (AS active verifier is config-dependent) and the ai-pm `ARTIFACT_SERVICE_*` env set.
3. LMMS file-service trust-boundary status (F-24 six-condition checklist) governing the byte plane (DELG-04).
4. LMMS token-service resource-token endpoint state (ART-02 P0s) — out of scope, referenced only as design provenance.
5. Frontend viz consumption behavior over the `fetch_output` proxy.

## 10. Disposition against prior records

| Prior record | Disposition |
|---|---|
| 12-08 Domain Object Inventory / Sharing Analysis (module-level mention of delegation Grant/Action/claims) | **NARROWED & EXTENDED**: the sharing-boundary classification stands; this audit adds the first lifecycle/production-chain evidence (ledger/revocation absence, dead production hook, stale AS doc contradiction, byte-plane, publish non-atomicity). |
| 0.5 artifact-service normalization audit (2026-12-14, chat-level, unpinned) | **CORROBORATED at pinned baselines** and sharpened: "AS `DelegationRevocationChecker` 死端口零调用 + AI-PM 纯签名无 pm_delegation/无撤销端点，残余窗口=完整 TTL≤300s" is confirmed byte-for-byte at `44bd2be6`+`c83aa1c9`; extensions: `with_shared_signer` dead-code proof, revocation.rs doc-vs-assembly inversion, §3.0 gate absent with structural-narrowing analysis, route-enumeration proof of the byte-plane split, two-delegation publish sequence. |
| §41–§49 | No overlap: no prior tranche touches the delegation contract (verified by reading the request sections and task file). §43's outbox catalog contains no delegation family (mutually consistent). |
| WP-LMMS-DELEGATION-01 contract docs (DRAFT, both repos) | Implementation-vs-design gap matrix recorded (DELG-01/02/03); the docs' own review gate ("第二轮独立安全评审通过前不得实现") is superseded in practice by merged code — governance observation for the Owner. |

No prior CONFIRMED finding is WITHDRAWN by this audit; none of this audit's findings has yet been independently reviewed.

## 11. Items requiring Owner decision (no action authorized by this report)

1. Whether to authorize a bounded implementation task for the Q1 revocation/ledger package (`pm_delegation` + revocation table + internal endpoint + wrapped signer + AS checker wiring + the AS-side stale `revocation.rs` doc correction). This audit's evidence is a ready input for the DEV-TASK-020-line planning; it authorizes nothing.
2. Whether the second-round independent security review of WP-LMMS-DELEGATION-01 must complete before the current viz-channel deployment posture is accepted, or a time-bounded exception is granted (DELG-03 governance observation).
3. Whether `expected_current_version_id` CAS becomes mandatory for viz publish (DELG-05) and who reconciles the documented service-committed/local-draft residual window.
4. Whether the byte plane (DELG-04) should converge onto artifact-service routes (requires AS routes + `output:download` semantics freeze) or remain an accepted LMMS-trust-boundary exception with the dead action vocabulary removed from the frozen contract.
5. Whether user-JWT audience validation (P0-02, `auth.rs:289`) is scheduled independently of the delegation work — it is a pre-existing auth-layer fact, not introduced by the delegation path.

## 12. Boundary statement

This report is an author-side static source audit within DEV-TASK-027's authorized read-only scope (evidence written to `dev-ai-om` only). It is not independent review (DEV-REVIEW-015 §50 review pending), not DEV-TASK-027 acceptance, not a severity verdict on any runtime exploit, and it authorizes no source, schema, migration, API, protocol, test-execution, PR, merge, release or deployment action in ai-pm, artifact-service, sem, or any other implementation repository. Severity labels are candidate calibrations for the independent reviewer and the Owner.
