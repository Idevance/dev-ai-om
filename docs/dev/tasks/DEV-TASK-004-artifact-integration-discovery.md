# DEV-TASK-004 — Artifact 集成与交付链调查

- Goal: DEV-GOAL-001
- Type: DISCOVERY
- Status: Active
- Priority: P1 (integration planning prerequisite)
- Created: 2026-12-07
- Execution mode: AI-led, read-only
- Agent Role: AI Project Manager / AI Planner
- Evidence report: [SEM / Artifact / Runner / LMMS integration audit](../../capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md) + [2026-12-08 ecosystem evidence refresh](../reports/ecosystem-evidence-inventory-2026-12-08.md)

## Objective

核实 Artifact Service 的正式 API/SDK、版本与文件存储边界，以及 AI-PM 中 Artifact、Task Delivery、Review 和人类 Acceptance 的真实连接情况。

## Scope

1. 核对 smark-artifact-service 默认分支、Open PR、CI、release workflow 和版本。
2. 核对 Artifact metadata/version、generation job、文件正文存储与 LMMS File Service/RustFS 的边界。
3. 核对 AI-PM artifact client 的实际调用点、配置、鉴权和租户隔离。
4. 追踪 Artifact 到 Delivery、Review、Acceptance 的对象关系与证据要求。
5. 核对非 Git 交付、内容哈希、不可变版本、失败重试和外部交付边界。
6. 检查 tag/release workflow 的副作用；只读审查，不触发发布。

## Non-goals

不修改代码、迁移、配置、workflow、release 或部署；不触发 tag、package/image publish；不批准任何交付或验收。

## Deliverables

- Artifact/LMMS/AI-PM API 与版本矩阵。
- Artifact → File Service → Delivery → Review → Acceptance 流程图及证据缺口。
- 鉴权、租户、不可变版本和非 Git 交付风险清单。
- 后续 bounded Task 候选，不自动授权。

## Acceptance criteria

- 区分默认分支实现、Draft PR、CI、release 和部署证据。
- 重要结论链接到源码/API/测试/workflow。
- 明确 Artifact ready 不等于 Task delivered 或 accepted。
- 只读执行，无仓库变更。

## Authorization

仅授权跨仓只读调查、分析和文档化；不授权实现、合并、发布、部署或人类 Acceptance。

## Initial evidence

- Artifact README defines an independent artifact infrastructure boundary: Artifact owns metadata and immutable versions; platform File Service / RustFS owns file bodies.
- AI-PM manifest declares cognivance-artifact-client 0.1.0 from the internal registry; actual locked/published/deployed alignment and call sites require verification.
- Artifact plan records an internal release path and warns that a v* tag workflow may publish images and mutable latest.
- Two Open Draft PRs were observed: worker heartbeat abort handling and complexity-boundary documentation.

## Dependencies

- DEV-TASK-005 — LMMS File Service / SDK contracts.
- DEV-TASK-006 — MCP result submission and delegated authorization boundary.


## Source evidence

- Artifact Service default-branch source and documentation: [luqizheng/smark-artifact-service](https://github.com/luqizheng/smark-artifact-service).
- AI-PM declared Artifact SDK and integration plan: [Cargo.toml](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/Cargo.toml), [Cargo.lock](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/Cargo.lock), [plan.md](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/plan.md).
- AI-PM Artifact adapter call sites: [artifact_gateway.rs](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/crates/pm-infrastructure/src/artifact_gateway.rs), [artifact_publisher.rs](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/crates/pm-infrastructure/src/artifact_publisher.rs).
- Artifact PR inventory and release-workflow risk remain to be revalidated directly against the current repository before implementation or release authorization.


## 2026-12-07 capability-audit reconciliation

The current cross-repository audit confirms:

- AI-PM resolves Artifact SDK 0.1.0 from internal Kellnr; `pm-api` wires the `DelegatingArtifactPublisher` through environment configuration, exposes AI-PM JWKS and uses LMMS File Service for source/output object bytes.
- Artifact Service main contains API/worker/SeeCode and immutable version infrastructure.
- The current AI-PM signer path is pure signing and does not persist delegation issuance identifiers/JTI/expiry/revocation state. This is a concrete security-hardening design gap, not an already implemented ledger.
- Artifact Service main's exact-head fmt job failed while build/test/clippy and Docker jobs passed; open Draft PR #30/#33 have no exact-head CI evidence in the audit.
- Artifact ready, delivery submitted, review verdict and human acceptance remain separate lifecycle facts.

Detailed evidence: [SEM, Artifact, Runner and LMMS Integration — Current-State Audit](../../capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md).

This Task remains read-only discovery. The separate Artifact delegation persistence design task is planning-only and does not authorize implementation, signing-key changes, package publication or deployment.


## 2026-12-08 release and integration refresh

- Rechecked Artifact Service main README, release plan, AI-PM SDK integration guide, current source config and delegation verifier.
- Rechecked AI-PM main `artifact_gateway.rs` / `artifact_publisher.rs`: current assembly remains pure RS256 signing without durable `delegation_id → jti/exp` issuance/revocation persistence. DEV-TASK-020 already owns the design gap.
- Confirmed Artifact main distribution remains internal Kellnr + Harbor and current service qualification remains DEV / CONTROLLED INTEGRATION ONLY.
- Rechecked Artifact PR #34 latest head `8350337fc85ed7a214e28721728f45929b154650`: exact-head CI run [47978774310](https://github.com/luqizheng/smark-artifact-service/actions/runs/47978774310) completed successfully; the PR remains Draft and the recorded GitHub reviews are COMMENTED-only (no APPROVED review). No package/image/tag/Release was published.
- PR #34's public release workflow is manual-dispatch and requires the external `release-public` Environment, required reviewers/allowed refs, `CRATES` secret and GHCR permissions/package protection. The PR explicitly did not change these repository settings; their effective configuration remains UNKNOWN.
- Reconciled AI-PM full-dev Compose: `ARTIFACT_ALLOW_INTERNAL_HTTP=true` explicitly permits internal plaintext JWKS and LMMS File Service URLs. This is not TLS and must remain a controlled private-network-only posture.
- AI-PM `.image.env` pins Harbor image tags, but the current `plan.md` still leaves target-host deployment and five-chain E2E acceptance unchecked. Image references are not proof of registry presence or runtime deployment.
- Artifact readiness, task delivery, review and human acceptance remain separate states; no full business acceptance chain was established by this refresh.

The task remains Active pending independent review and reproducible integration/acceptance evidence. No source, release, deployment or authorization state was changed.


## 2026-12-08 Artifact SDK / File Service call-site and test refresh

Rechecked AI-PM `master@c966f7ca421691e0676ccd965f38b81b46a35fa5`:

- `cognivance-artifact-client 0.1.0` is declared in root Cargo.toml from Kellnr and locked at 0.1.0 from the internal sparse Kellnr source.
- `crates/pm-infrastructure/src/artifact_gateway.rs` constructs `DelegatingClient` with `Rs256Signer`; the module explicitly says this signer has no durable issuance record.
- `crates/pm-infrastructure/src/artifact_publisher.rs` implements the application ArtifactPublisher port. It creates Artifact/version sessions, commits and selects versions, requests SeeCode generation, reads source/output objects through the injected FileServiceStore and maps SDK errors.
- `apps/pm-api/src/routes.rs` wires `DelegatingArtifactPublisher::from_env()`, exposes the AI-PM JWKS route and attaches `FileProxy` / `FileServiceStore` from environment. Missing Artifact configuration fails closed; the object store is enabled only when the LMMS bootstrap-file configuration is present.
- Business authorization claims (AI-PM tenant UUID, project UUID and principal subject) are passed into the Artifact Grant. The LMMS numeric tenant identifier is a separate trace/routing value; it must not be substituted for the AI-PM tenant UUID.
- The source-object path uses File Service for file bytes; Artifact Service owns metadata and immutable versions. Artifact ready, AI-PM local approval state, Task Delivery, Review and human Acceptance remain separate lifecycle facts.

### Test evidence boundary

- `crates/pm-infrastructure/tests/artifact_publisher.rs` exercises the Artifact adapter's HTTP contract with WireMock and a test object-store substitute; it is not a live Artifact Service or File Service test.
- `crates/pm-application/tests/viz_artifact_service.rs` tests local lifecycle/approval behavior with MockPublisher.
- `apps/pm-api/tests/artifacts.rs` covers the AI-PM artifact-list/read model, not the external Artifact API or File Service.
- `crates/pm-application/tests/docproc_pipeline.rs` uses MemoryStore, not the production FileServiceStore adapter.
- No test in this source pass proves the full AI-PM → Artifact Service → LMMS File Service → Delivery → Review → human Acceptance chain.

### Remaining discovery gaps

The adapter call-site map is now recorded in the [M0 Capability Evidence Matrix](../reports/M0-capability-evidence-matrix-2026-12-08.md) §3.3. Remaining work is a focused contract/authority map for Artifact metadata/version/file-byte APIs, Grant authorization and tenant scoping, retry/idempotency/hash/immutability behavior, cross-service orphan/partial-commit recovery, and the downstream Delivery/Review/Acceptance provenance chain. The durable delegation issuance/revocation ledger remains separately owned by DEV-TASK-020. No source implementation, migration, signing-key change, package publication, deployment or human acceptance is authorized by this discovery addendum.


## 2026-12-08 Artifact Service PR lifecycle refresh

This addendum supersedes earlier PR #30/#33 observations where their state has changed. It is a GitHub-source snapshot, not a deployment or release acceptance.

- **PR #33** (fix/worker-heartbeat-abort-on-drop) was merged to Artifact Service main at d7c5421ba3947a7dc968057ab59a6fb3ca10493a. Its exact PR head was cbd1738d42675ab59a428660cb071e1710dfa3b3; CI run [47871439328](https://github.com/luqizheng/smark-artifact-service/actions/runs/47871439328) passed all three jobs: fmt, Clippy/build/unit+integration+contract+invariant tests with PostgreSQL 16, and Docker/Compose. The change adds an abort-on-drop owner for the heartbeat JoinHandle; it does not change lease, cancellation, retry or recovery semantics. This merge does not imply deployment.
- **PR #30** (feat/as-simplify-01) was synchronized with the new main after #33. Its current head is 4a169e249ffcc759e95690929dadfb52da455c2a, based on main@d7c5421ba3947a7dc968057ab59a6fb3ca10493a; compare reports 16 commits ahead / 0 behind and the current mergeability check is true. The synchronization merge commit is 4a169e249ffcc759e95690929dadfb52da455c2a. The current diff contains only the AS-01 removal and its decision record; the #33 heartbeat change is already inherited from main. CI run [47639438333](https://github.com/luqizheng/smark-artifact-service/actions/runs/47639438333) passed on the previous head 50e1e5e27e6142fb34a0e8b2408c574de0606c6c, but no workflow run or status was observed for the synchronized head 4a169e2. Therefore #30 remains Draft and is not merge-ready until exact-head CI passes.
- **PR #34** (chore/github-native-public-release-2026-12-08) remains Draft at 87bf83d46cb4bb3cfcb2e757416d697fb2b7cb87. Exact-head CI run [47981184404](https://github.com/luqizheng/smark-artifact-service/actions/runs/47981184404) passed. Its submitted reviews are COMMENTED, not APPROVED; both inline review threads are resolved. No crate, image, tag or GitHub Release was published. The public-release workflow and package creation remain separate actions requiring explicit release authorization.

No Artifact runtime, external registry/package permissions, deployed image or production service was inspected in this refresh. No release or deployment action was performed.


## API authorization, operation binding and cross-service boundary audit

Source baseline: Artifact Service main at d7c5421ba3947a7dc968057ab59a6fb3ca10493a. This is static source inspection; deployment issuer configuration and live behavior remain Unknown.

### Positive source evidence

- `apps/artifact-api/src/auth.rs`: `Authed` requires a Bearer delegation and calls the configured verifier. `Scoped` takes tenant UUID only from the verified delegation and project UUID from `X-Project-Id`; it constructs `TenantScope` from those values. The create-artifact route instead takes the project locator from the request DTO, but `ArtifactService::create_artifact` calls `Delegation::require`, which requires exact tenant/project equality before persistence. `Delegation::require` also requires the exact action. Repository methods receive `(tenant_id, project_id)` scope predicates.
- `crates/artifact-infrastructure/src/delegation/ai_pm.rs`: when explicitly configured, the candidate verifier enforces RS256, kid-strict JWKS lookup, trusted issuer, fixed audience `artifact-service`, purpose `delegation`, expiry/nbf/iat and maximum 300-second TTL, action whitelist/no duplicates, UUID jti, and mandatory caller_request_id for any write action. With no trusted issuer configured, `AppState` uses `ClosedDelegationVerifier` and all business APIs deny by default.
- `apps/artifact-api/src/routes/artifacts.rs` plus `crates/artifact-application/src/service/operation_binding.rs`: write handlers collect method, instantiated path and raw JSON body; v1 rejects query strings. Service write methods call `enforce_write_binding` after action/scope authorization and before their side effects. The service checks caller_request_id, recomputed request_hash and any artifact_id binding; operation_id is currently compared only for GenerationJob cancellation because other operation identity syntax was not frozen (D1). This is real service-layer wiring; comments in `delegation_request.rs` that say V10 has no production call point are stale and should be corrected in a future doc/code cleanup.
- `keyed_create.rs`, `unkeyed_create.rs` and `keyed_job_create.rs` define dedicated transactional create boundaries. The generic IdempotencyStore removed by PR #30 is not the live mechanism. Artifact table/idempotency rows and the dedicated transaction paths remain. Unkeyed Artifact creation without an Idempotency-Key is explicitly non-idempotent; retries may create duplicates. GenerationJob caller_request_id is the durable caller identity and its dedicated path handles resolution.

### Security / integration gaps

- **Delegation revocation is not wired.** The application port `DelegationRevocationChecker` and `FailClosedRevocationChecker` type exist, but neither `AppState` nor `ArtifactService` has a revocation-checker dependency, and `AiPmDelegationVerifier::verify` validates/parses jti without querying a revocation source. Therefore the documented online revocation check for write actions is not enforced by the current request path. If a trusted issuer is configured, a revoked token can remain usable until its short expiry (maximum TTL 300 seconds). The empty-issuer default remains deny-all, but that does not make the configured-issuer path revocation-safe. Treat this as a blocking security gap before enabling a production issuer/write path; no deployed issuer configuration was inspected.
- **LMMS object protocol remains approximate.** API callers upload source objects directly to file-service before creating a pending Version session. AS checks object existence/size, then on commit downloads and recalculates SHA-256 before DB commit. LMMS does not provide upload-intent, checksum attestation or finalize; `copy_or_finalize_object` is a no-op returning the same object ID. This is not a cross-service atomic transaction. Caller-owned source objects are intentionally not deleted by AS on failure; orphan cleanup/ownership remains an explicit operational gap.
- **Audit is best-effort in the application service.** `audit_allowed` logs a warning if the audit sink fails but does not fail the successful business request. Confirm whether this is acceptable for the required audit guarantee; current source does not prove atomic business-write + audit-write.
- **Operation identity is only partially frozen.** `operation_id` exact comparison is implemented for cancellation (`generation_job:{job_id}`); other write routes deliberately do not compare it until a stable syntax is specified. Do not describe all operation IDs as fully bound.

These findings refine the remaining DEV-TASK-004 work: the source-level tenant/action and request-binding controls are mapped, but online revocation, LMMS object protocol completion, cross-service orphan recovery, audit durability and live deployment evidence remain open. This addendum does not authorize code, schema, signing-key, permission, deployment or release changes.
