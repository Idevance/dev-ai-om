# DEV-TASK-004 — Artifact 集成与交付链调查

- Goal: DEV-GOAL-001
- Type: DISCOVERY
- Status: **In Progress**
- Authorization: **Authorized** — read-only Artifact/LMMS/AI-PM integration discovery and documentation; no implementation, signing-key changes, publication, merge or deployment
- Last Updated: `2026-12-09`
- Execution Links: [Artifact/LMMS/Runner integration audit](../../capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md); [ecosystem evidence refresh](../reports/ecosystem-evidence-inventory-2026-12-08.md)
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
- Rechecked Artifact PR #34 latest head `87bf83d46cb4bb3cfcb2e757416d697fb2b7cb87`. The last full CI [47978774310](https://github.com/luqizheng/smark-artifact-service/actions/runs/47978774310) passed on the prior head `8350337fc85ed7a214e28721728f45929b154650`; latest HEAD has no CI run/status. The PR remains Draft and all recorded reviews are COMMENTED-only (no APPROVED review). No package/image/tag/Release was published.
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

The adapter call-site map is now recorded in the [M0 Capability Evidence Matrix](../reports/M0-capability-evidence-matrix-2026-12-08.md) §3.3 and the focused Artifact source trace below. The remaining discovery work is now narrower: reconcile the Grant contract's D1/D4 operation-binding decisions, verify the cross-service partial-commit/orphan recovery contract and Delivery/Review/Acceptance provenance, and obtain independent review. The durable delegation issuance/revocation ledger remains separately owned by DEV-TASK-020; online jti revocation is not wired by the Artifact WP-04 implementation. D-15 is a concrete Artifact `/v1/ready` reporting defect: the actual storage adapter remains fail-closed, but readiness reports the wrong mode. No source implementation, migration, signing-key change, package publication, deployment or human acceptance is authorized by this discovery addendum.


## 2026-12-08 Artifact API / Grant / version contract trace

Rechecked Artifact Service `main@972fd726c57ce314221af6f554cd957a37169ef0` source and integration tests.

### Grant authorization and tenant isolation

- `Authed` verifies the Bearer delegation; `Scoped` derives tenant UUID from the verified token and project UUID from `X-Project-Id`. Request-body tenant is not trusted.
- Application write methods call `Delegation::require(action, scope)`; repository queries consistently bind tenant + project. Cross-project and cross-tenant tests include non-disclosure behavior (cross-scope lookups return not found where specified).
- `enforce_write_binding` is now a real service-layer call on all nine write operations, after action/scope authorization and before side effects. It recomputes the frozen v1 fingerprint over method, instantiated path, caller and body; it does not trust a caller-supplied hash header.
- Bound `artifact_id` claims are checked when present. Missing artifact_id is not rejected (D4). `operation_id` is checked only for `generation_job:{job_id}` on cancel; other operation grammars remain unresolved (D1). These are explicit design boundaries, not evidence of complete four-axis binding.

### Idempotency, version immutability and storage

- Artifact create supports (a) durable `artifact_key`, (b) `Idempotency-Key` + request-hash replay, or (c) unkeyed/no-key direct insert, which is intentionally non-idempotent and can create duplicates on retry.
- Generation Job create has scoped `caller_request_id` resolution plus optional Idempotency-Key. The caller ID is a scoped idempotency/binding key, not a general token replay defense.
- Version-session create has no equivalent idempotent-create contract established by this source pass. Version commit only accepts Pending and duplicate commit returns 409 after Ready becomes terminal.
- Commit re-inspects the File Service object, recomputes SHA-256, rejects mismatch and empty content, invokes the current no-op finalize adapter, then records output metadata and transitions Pending→Ready in a PostgreSQL transaction. Tests cover upload→commit→set-current, hash mismatch, duplicate commit and storage unavailability.
- Object storage and PostgreSQL do not share a distributed transaction. The exact recovery/compensation guarantee for failures between external object operations and DB commit remains unproven; no cross-service orphan-cleanup E2E was identified.

### Explicitly open security / runtime boundaries

- V10 request binding is implemented. V11 online jti revocation is explicitly outside WP-LMMS-DELEGATION-04 and remains a DEV-TASK-020 blocker; do not report it as active. Empty trusted-issuer configuration remains deny-all; configured JWKS verification does not itself create a durable issuance/revocation ledger.
- **D-15:** `main.rs` obtains the real `storage_mode` from `storage_from_config`, but `app_state_with_storage` accepts only the storage adapter and hardcodes `file_service_adapter`. `/v1/ready` reports `AppState.storage_mode`. With missing or invalid File Service configuration, the actual adapter is `ProtocolBlockedStorage` but readiness falsely says `file_service_adapter`. The adapter still returns 503 for Version operations; the defect is the readiness claim and startup log/readiness disagreement. No source fix was made.
- Artifact `/v1/ready` only checks DB reachability plus the storage-mode label; it does not establish AI-PM ↔ Artifact ↔ LMMS live round-trip readiness.
- Artifact ready, AI-PM local approval, Task Delivery, Review verdict and human Acceptance are distinct records. The current source/test evidence does not prove their end-to-end provenance chain.

Source anchors:
- [Artifact auth/scope extractor](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/apps/artifact-api/src/auth.rs)
- [Service operation binding](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/crates/artifact-application/src/service/operation_binding.rs)
- [Route/idempotency matrix](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/docs/security/WP-LMMS-DELEGATION-04/ROUTE-IDEMPOTENCY-MATRIX.md)
- [Version commit/hash validation](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/crates/artifact-application/src/service/artifact.rs#L572-L650)
- [Artifact integration tests](https://github.com/luqizheng/smark-artifact-service/tree/972fd726c57ce314221af6f554cd957a37169ef0/tests/tests)
- [D-15 main/state/ready wiring](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/apps/artifact-api/src/main.rs#L44-L49)

This remains a read-only Discovery Task. No implementation, PR merge, Task status change, Milestone activation, release or deployment is included.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **In Progress** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.


### 2026-12-09 live evidence refresh

- Artifact Service `main`: `c83aa1c99b35cfb5490125ad7a2e18524fee8b1c`.
- Artifact PR #34 is merged to main (merge commit `7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`).
- D-15 readiness-reporting defect is fixed on main by `c83aa1c`; exact-head CI run `48107013835` succeeded.
- Remaining Grant D1/D4 operation binding, cross-service partial-commit/orphan recovery, delegation ledger and Delivery/Review/Acceptance provenance gaps remain open or separately owned.
- See the updated linked Artifact/Runner/LMMS audit. Status remains **In Progress / Authorized** pending independent review and reproducible integration/acceptance evidence.