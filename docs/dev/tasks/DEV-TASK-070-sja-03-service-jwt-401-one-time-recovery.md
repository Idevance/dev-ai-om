# DEV-TASK-070 — SJA-03 HTTP 401 One-Time Service JWT Recovery

- Task ID: `DEV-TASK-070`
- Series label: `SJA-03` — Owner's service-JWT hardening series; predecessor SJA-01 / SJA-02 completed
- Goal: `DEV-GOAL-001` (LMMS shared-platform hardening in `Idevance/infra`)
- Type: `DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION`
- Status: **In Review** — Phase A audit and Phase B design candidate delivered; Owner decisions and design disposition pending
- Authorization: **Authorized (Phases A–B only)** — read-only source audit plus documentation-only design candidate; no implementation authorization
- Last Updated: `2026-12-18`
- Owner: Idevance Owner / Project Control Session
- Priority: P1 (series context; implementation priority not independently re-ranked)
- Implementation repository: `Idevance/infra`
- Documentation authority: `Idevance/dev-ai-om`
- Execution Links: [infra Draft PR #77](https://github.com/Idevance/infra/pull/77), branch `docs/sja-03-service-jwt-401-recovery-design`, exact head `fb8004af89116a79dbb08d366837b92448b1b012`; base `main@879a267c781fff4a4c4678f64ff36c8047c5b8f1`
- Result Directory: `result/DEV-TASK-070/`
- Related protocols: [IVP-LMMS-IAM-001](../../../protocol/IVP-LMMS-IAM-001.md), [IVP-LMMS-TOKEN-001](../../../protocol/IVP-LMMS-TOKEN-001.md)
- Source baseline: `Idevance/infra main@879a267c781fff4a4c4678f64ff36c8047c5b8f1`; `Idevance/dev-ai-om main@470805b9ec3fa28a8470d685e3de8f0a8355b9ec` (2026-12-18)

## 1. Objective

Design a bounded, safe recovery path for a service-to-service request that receives HTTP 401 because its service JWT is rejected by a verified downstream authentication middleware. The original request may be replayed at most once after obtaining a replacement token. A second 401 is terminal.

The design must prevent a stale request's delayed 401 from invalidating a newer token, reuse SJA-01 per-key singleflight, preserve SJA-02 renewal, and strictly distinguish authentication failure (401) from authorization denial (403).

## 2. Scope

### Phase A — bounded source audit (completed)

- Re-pin `Idevance/infra/main` after SJA-02 merge.
- Inspect `ServiceJwtCache`, existing `refresh()`, `get()`, SJA-01 singleflight, and SJA-02 renewal interactions.
- Inspect the IAM and Token Service router middleware ordering and exact 401/403 sources.
- Inventory directly identified infra service-JWT request call paths and classify method, endpoint, handler side-effect / idempotency, and replay eligibility.
- Read central Protocol Catalog records IVP-LMMS-IAM-001 and IVP-LMMS-TOKEN-001; identify wire-contract changes as out of scope.

### Phase B — minimal-change design (candidate delivered)

- Compare unconditional refresh, ordinary get, conditional invalidation, and generic HTTP-client retry.
- Propose conditional invalidation keyed to the exact rejected token, followed by existing `get()` / singleflight.
- Define exact 401-only, one-replay behavior; 403 and all other statuses do not trigger recovery.
- Define endpoint-specific POST replay conditions, error propagation, concurrency tests and stop conditions.
- Record Owner decisions OD-1…OD-8 as pending, with recommended dispositions.

## 3. Non-goals

- No Rust production code, tests, Cargo manifest, generated artifact or configuration changes.
- No change to IAM / Token Service routes, middleware, OpenAPI, protocol schemas, error body, JWT claims, audience grants or token TTL.
- No change to generic `ResilientClient` retry policy.
- No bootstrap-token rotation (SJA-04), provider abstraction (SJA-05), generic HTTP Client integration (SJA-06), or external/per-tenant consumer migration (SJA-07).
- No crate version bump, tag, release, publication, deployment, production/shared-environment operation, or secret/credential mutation.
- No PR merge. Draft PR #77 is a design-review artifact only.

## 4. Inputs and constraints

- `Idevance/infra` SJA-02 merge baseline: `879a267c781fff4a4c4678f64ff36c8047c5b8f1`.
- SJA-01 design: `docs/superpowers/specs/2026-12-17-service-jwt-singleflight-design.md`.
- SJA-02 design: `docs/superpowers/specs/2026-12-18-service-jwt-background-renewal-design.md`.
- Service JWT implementation: `libs/common-jwt/src/service_jwt.rs`.
- Auth middleware: `libs/authz/src/verify_aud.rs`.
- IAM internal route registration: `services/iam-service/src/routes/mod.rs`.
- Token Service route registration: `services/token-service/src/main.rs`.
- Notification outbound calls: `services/notification-service/src/iam_client.rs`.
- IAM outbound calls: `services/iam-service/src/service/token_forward.rs`, `services/iam-service/src/service/bootstrap/token_steps.rs`.
- Central protocol records are inventory-level / central behavior review pending. The candidate uses existing source-verified status behavior and does not change wire contracts. A Draft spec does not approve those protocols or supersede provider authority.
- Infra engineering principle: low-concurrency-first; no second concurrency coordinator when SJA-01 singleflight suffices.
- Repository-wide call-site completeness must be rechecked at the implementation branch exact HEAD; GitHub code search was not sufficient to claim exhaustive search in this audit.

## 5. Deliverables

1. [Phase A audit report](../../result/DEV-TASK-070/SJA03-PHASE-A-AUDIT-2026-12-18.md), pinned to infra main `879a267c781fff4a4c4678f64ff36c8047c5b8f1`.
2. [Result archive index](../../result/DEV-TASK-070/README.md).
3. Documentation-only design candidate in infra [PR #77](https://github.com/Idevance/infra/pull/77), exact head `fb8004af89116a79dbb08d366837b92448b1b012).
4. Owner decision record OD-1…OD-8 and a separate Phase C authorization before any implementation.

## 6. Verification baseline

### Confirmed behavior

- `ServiceJwtCache::refresh(target)` unconditionally calls existing `mint()`; it is not safe for stale-401 handling because it can mint again after a newer token has already replaced the rejected token.
- `ServiceJwtCache::get(target)` returns a still-valid cached token; simply calling it after 401 can return the very token that was rejected.
- SJA-01 `mint()` provides per-key singleflight; SJA-02 background renewal also uses it.
- `verify_aud_principal_middleware` returns 401 before the handler for missing / invalid / expired / wrong-audience Bearer credentials.
- IAM tenant-scope and Token Service caller-allowlist denials are 403, not 401.
- `ResilientClient` does not currently retry 401; its 502/503/429 and transport retry behavior must remain unchanged.

### Directly identified call paths

| Call path | Method | Candidate |
|---|---:|---|
| notification-service IAM membership bootstrap | GET | 401 one-time recovery |
| notification-service legacy IAM by-role / by-dept fallback | GET | 401 one-time recovery |
| IAM Token Service bootstrap readiness | GET | 401 one-time recovery |
| IAM Token Service ensure-grants | POST | Only while middleware-before-handler proof and idempotency remain valid |
| IAM Token Service user-JWT issuance | POST | Only while middleware-before-handler proof and handler-count tests remain valid |

The audit does not claim these five paths are exhaustive across all consumers. Implementation preflight must perform a repository-wide source search at its own pinned base and classify every additional call site. External AI-PM/per-tenant consumers remain out of scope.

### Required test matrix

Conditional invalidation / delayed 401; concurrent same-key 401; independent keys; SJA-02 renewal parameter preservation; 401 → success; 403 no mint/no replay; second 401 terminal; recovery Mint failure no replay; exact request body/header preservation; POST handler not executed on first 401; ensure-grants effect once; no secret logging; existing SJA-01/SJA-02 tests unchanged.

## 7. Acceptance criteria

- [x] Source baseline re-pinned after SJA-02 merge.
- [x] Existing cache API, singleflight, renewal behavior and direct callers inspected.
- [x] IAM / Token Service 401 and 403 middleware semantics traced from source.
- [x] Directly identified call paths classified by method and replay safety.
- [x] Alternatives, recommended cache recovery primitive, one-replay bound, error handling and test matrix documented.
- [x] SJA-04…SJA-07, external consumer migration, generic HTTP retry and protocol changes excluded.
- [ ] Owner accepts or revises OD-1…OD-8.
- [ ] Design review disposition recorded.
- [ ] Any future Phase C implementation separately authorized by Owner.
- [x] Evidence pinned to exact source and design commits; no production code or tests changed.

## 8. Dependencies and risks

- Dependencies: SJA-01 and SJA-02 completed; central IAM and Token Service protocol inventory records.
- R-1: 401 is generic for auth failures including wrong audience; one replacement Mint may still fail, but replay is bounded to one.
- R-2: middleware ordering must remain before handler for POST replay safety.
- R-3: external consumers are not migrated and may have distinct cache key semantics.
- R-4: repository-wide call-site inventory must be refreshed before implementation.
- R-5: if any route returns 401 after handler side effects, that call path must be excluded from automatic POST replay.
- Stop if a protocol/wire change, new concurrency coordinator, external consumer migration, bootstrap credential change, or SJA-04…SJA-07 work becomes necessary.

## 9. Authorization boundary

- Authorized: read-only audit of infra at pinned HEAD; documentation-only design candidate on a new infra branch and Draft PR; this Task record, audit report and result index in dev-ai-om.
- Prohibited: production source/test/config/schema changes; protocol/OpenAPI edits; PR merge/approval; version bump/tag/release/publication; deployment or production/shared environment; secrets/credentials/grants; SJA-04…SJA-07.
- Authorization source: Owner instruction “go” on 2026-12-18, following the coordinator's explicit proposal to complete SJA-03 call-site audit and design candidate only.
- Phase C requires separate explicit Owner authorization after design decisions.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-18 | Project Control Session | Re-pinned infra main after SJA-02 merge and inspected ServiceJwtCache, IAM / Token Service route middleware, notification IAM client, IAM TokenForwardClient and BootstrapProvisioner; traced 401 vs 403 and POST handler ordering | infra `main@879a267c781fff4a4c4678f64ff36c8047c5b8f1`; [Phase A audit](../../result/DEV-TASK-070/SJA03-PHASE-A-AUDIT-2026-12-18.md) |
| 2026-12-18 | Owner | Authorized SJA-03 Phase A–B audit and documentation-only design candidate; implementation not authorized | Project Control Session instruction “go” |
| 2026-12-18 | Project Control Session | Phase B design candidate committed to infra task branch and submitted as Draft PR #77 | infra commit `fb8004af89116a79dbb08d366837b92448b1b012`; [PR #77](https://github.com/Idevance/infra/pull/77) |

## 11. Status log

Append-only.

- 2026-12-18: Created as **Proposed / Not Authorized**; SJA-03 remained unstarted pending explicit Owner dispatch.
- 2026-12-18: **Proposed / Not Authorized → In Progress / Authorized (Phases A–B only)** — Owner instruction “go” authorized the coordinator's stated next step: complete bounded call-site audit and design candidate; implementation remains prohibited.
- 2026-12-18: **In Progress → In Review** — Phase A audit and Phase B documentation-only candidate delivered; Draft PR #77 opened at exact head `fb8004af89116a79dbb08d366837b92448b1b012`; OD-1…OD-8 and design disposition await Owner.

## 12. Completion / closure

Not completed. Phase A–B deliverables are submitted for review. Owner decision and any later implementation are separate gates.
