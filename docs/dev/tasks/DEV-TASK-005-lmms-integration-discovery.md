# DEV-TASK-005 — LMMS SDK / 服务集成调查

- Goal: DEV-GOAL-001
- Type: DISCOVERY
- Status: **In Progress**
- Authorization: **Authorized** — read-only LMMS SDK/service and AI-PM integration discovery; no dependency upgrade, publication, credential operation or deployment
- Last Updated: `2026-12-09`
- Execution Links: [Artifact/LMMS/Runner integration audit](../../capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md); [ecosystem evidence refresh](../reports/ecosystem-evidence-inventory-2026-12-08.md)
- Priority: P1 (integration planning prerequisite)
- Created: 2026-12-07
- Execution mode: AI-led, read-only
- Agent Role: AI Project Manager / AI Planner
- Evidence report: [SEM / Artifact / Runner / LMMS integration audit](../../capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md) + [2026-12-08 ecosystem evidence refresh](../reports/ecosystem-evidence-inventory-2026-12-08.md)

## Objective

核实 AI-PM 对 LMMS SDK 与服务的实际依赖版本、调用方式、内部 Registry、Token Service、File Service、Consul 和部署配置，避免把 manifest/lockfile 版本误认为生产运行版本。

## Scope

1. 核对 LMMS 默认分支、tags/releases、Open PR、CI 和服务目录。
2. 对照 AI-PM Cargo.toml、Cargo.lock、Kellnr 可用包、容器镜像和部署配置。
3. 追踪 digua_common_jwt、digua_common_consul、digua_file_sdk 等 SDK 的实际调用点。
4. 核对 Token Service bootstrap/admin、JWT claims/JWKS、File Service upload/download 和 tenant identity。
5. 核对 AI-PM/Artifact 的文件正文存储链与凭据边界。
6. 识别 SDK 升级兼容性、安全审计和运行时配置未知项。

## Non-goals

不升级依赖、不发布包、不改部署、不轮换密钥、不操作生产服务。

## Deliverables

- manifest/lockfile/registry/release/deployed version 矩阵。
- SDK 实际调用点与服务契约图。
- Token/File/Consul 鉴权和租户边界清单。
- 后续 bounded Task 候选，不自动授权。

## Acceptance criteria

- 逐项核对 package name/version/source 和部署版本证据。
- 区分代码声明、锁文件、Registry 发布和运行时部署。
- 不暴露或读取敏感凭据值。
- 只读执行，无仓库变更。

## Authorization

仅授权跨仓只读调查、分析和文档化；不授权升级、发布、密钥操作或部署。

## Initial evidence

- AI-PM Cargo.toml declares digua_common_jwt, digua_common_consul and digua_file_sdk at 1.9.0 from Kellnr; Cargo.lock resolution has been confirmed in the linked-project landscape report.
- AI-PM plan.md records LMMS 1.9.0 integration, with some SDK/deployment steps still pending.
- LMMS ai-context snapshot is dated 2026-10-30, earlier than the AI-PM 1.9.0 integration record.
- Earlier 1.8.6 discussion is historical context and must not override current manifest/lockfile/registry/deployed evidence.

## Dependencies

- DEV-TASK-004 — Artifact File Service integration and delivery chain.


## Source evidence

- LMMS repository and service/SDK source: [luqizheng/lmms](https://github.com/luqizheng/lmms).
- AI-PM SDK package declarations: [Cargo.toml at observed master baseline](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/Cargo.toml).
- Resolved package versions and registry source: [Cargo.lock at observed master baseline](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/Cargo.lock).
- AI-PM File Service / JWT integration call sites: [apps/pm-api/src/files.rs](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/apps/pm-api/src/files.rs), [apps/pm-api/src/auth.rs](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/apps/pm-api/src/auth.rs).
- These source links establish code and lockfile declarations only; they do not establish registry availability or deployed service/image versions.


## 2026-12-08 version and publication refresh

- Rechecked LMMS `v1.9.0` annotated tag; it dereferences to merge commit `26256dfe9e8fc1020576b057ac2a8f0c5f0a7d6a`, which merges release PR #71. The v1.9.0 changelog/release notes are present.
- Rechecked AI-PM `Cargo.lock`: `digua_file_sdk 1.9.0` resolves from the internal Kellnr sparse registry; the existing integration audit also records `digua_common_jwt` and `digua_common_consul` at 1.9.0 from the same source.
- GitHub Releases API still lists v1.8.0 as the latest published Release object; `GET /releases/tags/v1.9.0` returns 404. This does not negate the Git tag or internal registry resolution; it means the public GitHub Release object is a separate, currently absent artifact.
- AI-PM full-dev `.image.env` references LMMS 1.9.0 service images, but a configuration reference does not prove that image tags exist in Harbor or are deployed. The AI-PM integration plan still has deployment and five-chain E2E acceptance unchecked.
- No credentials were inspected, no SDK was published, and no runtime service was queried.

The task remains Active pending authoritative registry/image inventory and runtime version evidence. No package, release or deployment was changed.


## 2026-12-08 SDK call-site and registry-source refresh

Rechecked AI-PM `master@c966f7ca421691e0676ccd965f38b81b46a35fa5` and mapped the actual consumers:

- `digua_common_jwt 1.9.0`: `apps/pm-api/src/main.rs` constructs JWKSCache; `apps/pm-api/src/auth.rs` verifies inbound tokens; `apps/pm-api/src/files.rs` and `crates/pm-infrastructure/src/docproc_store.rs` use ServiceJwtCache for outbound File Service service-JWTs.
- `digua_common_consul 1.9.0`: `apps/pm-api/src/main.rs` calls `consul_guard()`, waits for shutdown and deregisters. The source comment says unset `SERVICE_NAME` is a no-op; no live Consul registration was observed.
- `digua_file_sdk 1.9.0`: `apps/pm-api/src/files.rs` implements upload/list/info/download/presign; delete uses direct reqwest because no SDK delete method exists. `docproc_store.rs` implements ArtifactStore put/get/presign using FileClient.
- Tenant boundary: outgoing File Service token is minted with `get_for_tenant("file-service", tid, false)`, where `tid` comes from the authenticated LMMS tenant claim (dev-off maps to seeded tenant 1). User attribution is overwritten from the authenticated AI-PM principal; client-supplied tenant identity is not accepted in upload metadata.
- Bootstrap: `crates/pm-infrastructure/src/bootstrap_token.rs` reads the owner-specific token from `SERVICE_BOOTSTRAP_FILE`. Missing/unreadable/malformed configuration is fail-closed; FileProxy/FileServiceStore is disabled rather than silently falling back.
- `cognivance-artifact-client 0.1.0` call sites are also mapped because Artifact publishing depends on the same file/token path; see DEV-TASK-004 and the [M0 Capability Evidence Matrix](../reports/M0-capability-evidence-matrix-2026-12-08.md) §3.3.

### Registry-source discrepancy

At the same AI-PM source SHA, root [Cargo.toml](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/Cargo.toml#L80-L92) declares the Digua packages at 1.9.0 with `registry = "kellnr"`; [Cargo.lock](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/Cargo.lock#L630-L680) resolves 1.9.0 from the internal sparse Kellnr source; and [`.cargo/config.toml`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/.cargo/config.toml#L5-L14) defines that internal registry. The adjacent Cargo.toml comment calls these “public crates.io releases”, while PA08-01 claims crates.io 1.7.0 and no Kellnr registry. Those prose statements conflict with the executable manifest/lock/config at c966f7c and are recorded as stale/inconsistent pending documentation reconciliation. Do not infer current registry availability from the lockfile.

### Test boundary

- `apps/pm-api/src/files.rs` contains WireMock unit tests for per-tenant service-JWT upload, caller user_id attribution override and rejection of non-numeric tenant keys.
- `crates/pm-application/tests/docproc_pipeline.rs` uses MemoryStore; it validates the document-processing pipeline but not the real FileServiceStore/LMMS service.
- No live Token Service, Consul, File Service, Kellnr, Harbor or deployed runtime was queried. No secrets or bootstrap-file contents were read.

The call-site/source map is substantially complete for the current AI-PM source baseline. Remaining discovery gaps are authoritative registry availability without secret exposure, the exact Token Service seed/audience contract as published in LMMS v1.9.0, Consul deployment registration/health behavior, and deployed image/service versions. Keep this Task Active until those boundaries and unknowns receive focused review; this addendum does not authorize package publication, credential operations or deployment.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **In Progress** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
