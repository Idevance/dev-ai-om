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


## 2026-12-08 Artifact delegation and cross-service lifecycle refresh

Rechecked Artifact Service `main@972fd726c57ce314221af6f554cd957a37169ef0` and AI-PM `master@c966f7ca421691e0676ccd965f38b81b46a35fa5`. This source refresh supersedes older WP-03/WP-04 prose where it conflicts with later mainline code.

### Delegation security

- Artifact V10 operation binding is wired in current main: `operation_binding.rs` recomputes request_hash v1 and validates caller/artifact binding; the nine write service methods call `enforce_write_binding`. WP-04 test evidence records mutation-sensitivity coverage. The older WP-03 statement that V10 has zero production call sites is stale.
- The `cognivance-artifact-client` source computes canonical request_hash v1 and signs per-operation claims. AI-PM locks package 0.1.0 from internal Kellnr and uses `DelegatingClient`; the actual registry archive/source correspondence is not independently verified.
- AI-PM source does have RS256 signer/JWKS route wiring. It constructs `DelegatingClient` directly with pure `Rs256Signer`; no durable issuance ledger persists delegation_id/JTI/expiry for revocation.
- Artifact defines a `DelegationRevocationChecker` port and fail-closed implementation, but current AppState does not contain it and the Auth extractor invokes only `DelegationVerifier`. V11 online revocation is therefore **not wired**. AI-PM has no persistent revocation ledger or internal revocation lookup endpoint in the audited source.
- Artifact's issuer allowlist defaults empty; the default verifier is `ClosedDelegationVerifier`, so an unconfigured production service rejects all requests. If an issuer is configured, current request auth still has no online revocation check.
- The operation-id binding syntax is exact for W9 cancel; W1–W8 operation-id behavior remains the WP-04 D1 contract decision. Do not mark V10 as incomplete, but do not mark the whole delegation security closure complete.

### Route/configuration and idempotency

- Artifact main calls `storage_from_config(config.file_service.as_ref())`. W3/W4 use a real FileServiceStorage only when File Service URL, Token Service URL and bootstrap file are all configured; if all are absent, the Version path stays 503 `PROTOCOL_BLOCKED`. Runtime config is unknown.
- Current main wires `PgKeyedGenerationJobCreator` and migration 0006 marks SeeCode available; the generation-request API can create/resolve keyed jobs. The route comment still states that Worker execution is separately configuration-gated and production gate remains closed. This is not live generation E2E.
- AI-PM's Artifact client sends an `Idempotency-Key` for W3 `create_version_session`. The current Artifact W3 route accepts no HeaderMap/idempotency key and calls the version insert directly. The client/server idempotency contract therefore does not match; repeated W3 requests can create multiple pending version sessions.
- The older WP-04 route-idempotency matrix says W3/W4 storage is unconditionally blocked and W8 generation is not wired. Current main shows storage is configuration-dependent and W8 keyed job creation is wired; the matrix needs a current-source refresh. Do not use the old matrix as current mainline truth.

### Cross-service partial-commit risks

- AI-PM `create_draft` invokes Artifact Service create-artifact, File Service source upload and Artifact version-session creation before inserting the local visualization artifact row. If a later external step or the local insert fails, earlier external artifacts/objects/version sessions are not compensated.
- AI-PM `publish_version` performs remote commit-version then set-current-version before committing the local approval/artifact transaction. There is no distributed transaction or outbox/reconciliation path.
- Artifact commit rejects a version that is no longer Pending. If remote commit succeeds but its response is lost or set-current/local commit subsequently fails, a retry can conflict while the remote version remains READY and local approval remains pending. Failure-injection/reconciliation evidence is absent.

### Remaining discovery work

The source/API map is now materially complete for current main. Remaining work is to review V11 issuance/revocation ownership, ratify W1–W8 operation-id semantics, reconcile the W3 idempotency contract, design cross-service compensation/reconciliation, and prove File Service/Artifact/Worker behavior in an authorized environment. DEV-TASK-004 remains Active. This addendum changes no implementation, signing key, permission, package, migration, deployment, release or acceptance state.
