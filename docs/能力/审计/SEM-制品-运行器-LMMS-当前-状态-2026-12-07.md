# SEM, Artifact, Runner and LMMS Integration — Current-State Audit

- Observation date: 2026-12-07
- AI-PM baseline: [`master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)
- SEM baseline: [`main @ 4c4bce7038d1d67b49fdea13e74bf94ce85810a9`](https://github.com/luqizheng/smark-sem/commit/4c4bce7038d1d67b49fdea13e74bf94ce85810a9)
- Artifact Service baseline: [`main @ 972fd726c57ce314221af6f554cd957a37169ef0`](https://github.com/luqizheng/smark-artifact-service/commit/972fd726c57ce314221af6f554cd957a37169ef0)
- Linux Runner baseline: [`main @ 0e135683adf4744a845b8d80a33857c07287e264`](https://github.com/luqizheng/smark-linux-runner/commit/0e135683adf4744a845b8d80a33857c07287e264)
- Windows Runner baseline: [`main @ 1203a07472177485f56e3d086225e2fc8f06b460`](https://github.com/luqizheng/smark-window-runner/commit/1203a07472177485f56e3d086225e2fc8f06b460)
- LMMS baseline: [`main @ 5bfb5ada154feba07b3cd55aba4e191e56e7e508`](https://github.com/luqizheng/lmms/commit/5bfb5ada154feba07b3cd55aba4e191e56e7e508)
- Scope: source-level integration and authority audit across AI-PM, SEM, Artifact Service, Linux/Windows Runner and LMMS. No code, deployment or runtime data was changed.

## 1. Executive status

| Integration | Status | What is actually present | Main limitation |
|---|---|---|---|
| AI-PM ↔ SEM SDK | IMPLEMENTED at consumer/submit-control-plane level | AI-PM declares and locks SEM SDK/protocol 0.1.0 from internal Kellnr; infrastructure adapter implements `SemExecutionPort`; `ai-pm-worker` constructs it and runs dispatch, sync and terminal release loops | SEM's Runner Data Channel is not merged to SEM main; submit acceptance does not yet prove a Runner received or executed work |
| SEM service | PARTIALLY_IMPLEMENTED | Main has signed Platform↔SEM HTTP API (submit/get/release), Inbox idempotency, ETag read and signed responses; own PostgreSQL and Runner identity/enrollment service | Runner Data Channel V1 implementation remains Draft PR work; Linux/systemd lifecycle proof and bilateral callback/dispatch gates remain |
| AI-PM ↔ Artifact SDK | IMPLEMENTED at adapter/API level | AI-PM depends on `cognivance-artifact-client 0.1.0`; ArtifactPublisher adapter is wired from `pm-api` env and exposes AI-PM JWKS; object bytes use LMMS File Service | Current signer is explicitly pure-signing/no persisted delegation issuance record; production hardening and full Task→Delivery→Review→human Acceptance trace remain |
| Artifact Service | IMPLEMENTED core service / PARTIALLY_IMPLEMENTED integrated workflow | Separate API/worker, PostgreSQL metadata, immutable versions, generation jobs, SDK, file-service object body path, SeeCode worker | Main CI has a fmt failure (other build/test/docker jobs passed); current Draft PR #30/#33 unvalidated at exact heads; no complete end-to-end acceptance claimed here |
| Linux Runner | PARTIALLY_IMPLEMENTED host process core | Main contains gated process launch, cgroup containment abstractions, output redaction/capture, PID/starttime evidence and resource/profile support | README explicitly says SEM enrollment/transport/identity/dispatch/reporting are not implemented in main; real delegated cgroup-v2 acceptance remains a host gate |
| Windows Runner | PARTIALLY_IMPLEMENTED desktop supervisor | Main contains .NET 10/WPF desktop shell, Job Object containment, local journal, workspace prep, MCP bootstrap facts, resource telemetry and deterministic/real-machine test suite | SEM enrollment/WSS and AI-PM delegated-grant integration are gated; README says 232 tests but this audit did not run them |
| LMMS SDKs | IMPLEMENTED dependency integration | AI-PM manifest + lock resolve `digua_common_jwt`, `digua_common_consul`, `digua_file_sdk` at 1.9.0 from Kellnr; API uses JWT and File SDK surfaces | Internal registry was evidenced by AI-PM lock, not queried directly; GitHub Release listing still shows v1.8.0 although v1.9.0 tag and release notes exist |

## 2. AI-PM ↔ SEM

### 2.1 Dependency and adapter

AI-PM `Cargo.toml` declares:
- `cognivance-sem-sdk = 0.1` from registry `kellnr`
- `cognivance-sem-protocol = 0.1` from registry `kellnr`

AI-PM `Cargo.lock` resolves both to 0.1.0 from `sparse+http://192.168.2.12:16444/api/v1/crates/`. The package lock is stronger evidence of an actually resolved dependency than a manifest declaration alone.

`crates/pm-infrastructure/src/sem_sdk_adapter.rs` implements `pm_application::sem_execution::SemExecutionPort` using `cognivance_sem_sdk::SemClient`. It maps DTOs and SDK errors; request signing, response verification and transport security remain in the SDK. `apps/ai-pm-worker/src/main.rs` builds this adapter from `SEM_BASE_URL`, `SEM_PLATFORM_SIGNING_KEY_B64`, `SEM_PEER_KEY_B64` and `SEM_PEER_KEY_ID`. The current worker path explicitly chooses `InternalHttpAllowed` for an internal-network deployment; the adapter also has an HTTPS path for cross-network deployments. Missing configuration disables dispatch (fail-closed), rather than falling back to local process execution.

The worker starts dispatch, execution sync and terminal-release rounds. The old local process executor is retired. This establishes a real Platform-side integration path, but does not establish that a SEM main-branch Runner Data Channel can deliver the execution to a Runner.

Evidence:
- [AI-PM workspace dependencies](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/Cargo.toml)
- [AI-PM lockfile](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/Cargo.lock)
- [SEM SDK adapter](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-infrastructure/src/sem_sdk_adapter.rs)
- [AI-PM worker dispatch wiring](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/ai-pm-worker/src/main.rs)
- [SEM SDK source](https://github.com/luqizheng/smark-sem/blob/4c4bce7038d1d67b49fdea13e74bf94ce85810a9/sdks/rust/crates/cognivance-sem-sdk/src/lib.rs)

### 2.2 SEM main implementation and limits

SEM main contains a real Rust service workspace, private PostgreSQL migrations and an HTTP server. `crates/sem-infrastructure/src/execution_api.rs` exposes three Platform operations:
- `POST /internal/sem/v1/executions` — Inbox-idempotent submission
- `GET /internal/sem/v1/executions/{id}` — snapshot/ETag/conditional read
- `POST /internal/sem/v1/executions/{id}/release` — binding-fenced release

The API verifies signed requests before handlers and signs authenticated responses. The server uses its own database, separate from AI-PM. Main migrations currently list 0001–0005, including Runner identity and restricted runtime-role boundaries. SEM main exact-head Actions run [47534752971](https://github.com/luqizheng/smark-sem/actions/runs/47534752971) completed successfully.

The separate Rust SDK workspace is excluded from the service workspace and provides the three operations above. Its source documents no automatic retries, caller-owned request identities, signed response verification and no TLS-disable escape hatch. Its own module-level status still calls the API a draft skeleton / not yet ratified. AI-PM has nevertheless resolved and consumed version 0.1.0 from its internal registry. Keep “consumer integration exists” distinct from “bilateral protocol fully ratified”.

### 2.3 Runner Data Channel remains a PR-only dependency

SEM main does not yet include the Runner Data Channel V1 implementation. The implementation exists in Draft PR #24 and its R2 hardening follow-up Draft PR #28:
- [PR #24 — Runner Data Channel V1](https://github.com/luqizheng/smark-sem/pull/24), head `22a363a923d971adcde70854ae37a0d2041ed050`, exact-head contract CI [47489321364](https://github.com/luqizheng/smark-sem/actions/runs/47489321364) succeeded.
- [PR #28 — R2 hardening](https://github.com/luqizheng/smark-sem/pull/28), head `a62e728b2a810165597a652b5e84898d04159b14`, exact-head contract and Rust CI runs [47538727340](https://github.com/luqizheng/smark-sem/actions/runs/47538727340) and [47538727335](https://github.com/luqizheng/smark-sem/actions/runs/47538727335) succeeded.

PR #24 introduces sessions, heartbeat/resource reports, long-poll delivery claim, receipts, observations and release handout. PR #25's independent R1 review recorded CHANGES_REQUIRED with 3 P1 and 3 P2 findings; PR #28 says it addresses the R2 blockers and requests R3 independent review before merge. PR #26's cross-repository Runner identity review is also CHANGES_REQUIRED. These are useful branch evidence, not SEM main behavior.

The three mutual-key-rotation PRs are also merged into non-main feature/design branches, not the default branches: SEM #34 targets a design branch, Linux #17 targets `feat/linux-sem-identity-v1`, and Windows #9 targets `feat/windows-sem-identity-v1`. Do not report the cross-repository rotation as integrated on all three default branches.

## 3. AI-PM ↔ Artifact Service

### 3.1 Consumer integration

AI-PM declares `cognivance-artifact-client = 0.1` from Kellnr and locks 0.1.0 from the same internal registry URL. `pm-infrastructure` depends on this SDK and exposes:
- `artifact_gateway.rs`: SDK client/signing-key assembly and JWKS export.
- `artifact_publisher.rs`: implementation of the application `ArtifactPublisher` port.

The `pm-api` route assembly defaults to `VizPublisherWiring::FromEnv`, builds `DelegatingArtifactPublisher::from_env()`, and serves the signer public key at `GET /.well-known/jwks.json`. When configured, the publisher can use LMMS File Service as the object store, upload source VizSpec bytes, create Artifact/version metadata, request a SeeCode Generation Job and retrieve generated output bytes by object ID. If Artifact Service configuration is missing, viz write endpoints fail closed rather than silently creating a fake external artifact.

### 3.2 Important production gap

The current `ArtifactGateway` / `DelegatingArtifactPublisher` constructor uses `Rs256Signer` directly. Source comments explicitly state that this is a pure-signing/dev assembly without persisted `delegation_id → jti/exp` issuance records; production should inject a persistent `DelegationSigner`. The current publisher creates a new delegation UUID per write call. This is an explicit integration hardening gap and must not be hidden by describing the SDK adapter as fully production-hardened.

Evidence:
- [AI-PM Artifact gateway](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-infrastructure/src/artifact_gateway.rs)
- [AI-PM Artifact publisher](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-infrastructure/src/artifact_publisher.rs)
- [AI-PM pm-api wiring](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/routes.rs)
- [Artifact SDK](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/crates/cognivance-artifact-client/src/lib.rs)

### 3.3 Artifact Service status and validation

Artifact Service main at `972fd72` contains the API, worker, PostgreSQL metadata/migrations, SDK, SeeCode adapter, file-service adapter, contract/invariant/integration tests and Docker/Compose deployment. PR #29 merged the Node runtime and absolute SeeCode CLI path corrections. Its description reports a deployed SVG-generation check and 15/15 E2E tests on an internal host; this is recorded as repository-reported deployment evidence, not independently reproduced in this audit.

The exact main-head Actions run [46997813761](https://github.com/luqizheng/smark-artifact-service/actions/runs/46997813761) concluded failure because the `fmt` job failed. The same run's clippy/build/test job passed, including unit/integration/contract/invariant tests, release API and worker builds, migration immutability; Docker image/Compose checks also passed. Therefore the latest main head is not an all-green CI snapshot.

Two open Draft PRs are not part of main:
- [PR #30 — AS-SIMPLIFY-01](https://github.com/luqizheng/smark-artifact-service/pull/30), head `50e1e5e27e6142fb34a0e8b2408c574de0606c6c`; removes an unused generic idempotency adapter while retaining dedicated transactional creation ports. No exact-head Actions run was returned.
- [PR #33 — worker heartbeat abort-on-drop](https://github.com/luqizheng/smark-artifact-service/pull/33), head `81ad9572cb26ae5cb2f18a18384794f15f7db581`; adds task cancellation safety. No exact-head Actions run was returned.

## 4. Runner repositories

### 4.1 Linux Runner

Linux Runner main is a standalone Rust process-core repository. The production launch path enforces a launch-before-exec barrier, containment attachment/verification, bounded output capture/redaction, PID + /proc starttime identity and cgroup-empty proof before reporting completion. The README and process-core contract explicitly distinguish this from SEM transport or AI-PM business state.

The main README says SEM enrollment/transport/identity/dispatch/reporting are not implemented in the mainline; real delegated cgroup-v2 acceptance also remains a host-specific gate. Main exact-head Actions run [47534706206](https://github.com/luqizheng/smark-linux-runner/actions/runs/47534706206) succeeded. Linux mutual-key-rotation PR #17 was merged into `feat/linux-sem-identity-v1`, not main.

Evidence:
- [Linux Runner README](https://github.com/luqizheng/smark-linux-runner/blob/0e135683adf4744a845b8d80a33857c07287e264/README.md)
- [Linux process orchestration](https://github.com/luqizheng/smark-linux-runner/blob/0e135683adf4744a845b8d80a33857c07287e264/src/execution.rs)
- [Linux process core contract](https://github.com/luqizheng/smark-linux-runner/blob/0e135683adf4744a845b8d80a33857c07287e264/docs/architecture/LINUX-PROCESS-CORE-V0.1.md)

### 4.2 Windows Runner

Windows Runner main is a C#/.NET 10 + WPF Desktop Agent, not a Windows Service. It includes a single-execution Supervisor, two-phase launch, Job Object process containment, per-execution workspace preparation, local JSONL journal, system-tray lifecycle, operator controls and resource telemetry. The README reports 232 deterministic/real-machine tests green; tests were not run as part of this audit.

The same README explicitly states SEM enrollment/WSS and AI-PM delegated-grant integration remain gated on frozen contracts. Windows mutual-key-rotation PR #9 was merged into `feat/windows-sem-identity-v1`, not main. The rewrite PR #6 is merged to main; it does not imply SEM integration completion.

Evidence:
- [Windows Runner README](https://github.com/luqizheng/smark-window-runner/blob/1203a07472177485f56e3d086225e2fc8f06b460/README.md)
- [Windows Core](https://github.com/luqizheng/smark-window-runner/tree/1203a07472177485f56e3d086225e2fc8f06b460/src-csharp/WindowRunner.Core)
- [Windows process containment](https://github.com/luqizheng/smark-window-runner/tree/1203a07472177485f56e3d086225e2fc8f06b460/src-csharp/WindowRunner.Windows)

### 4.3 Cross-repository integration conclusion

AI-PM has a real SEM SDK submission/sync/release client path, and both Runner repositories have local process-supervision implementations. However, the SEM Runner Data Channel and the Runner-side SEM identity clients are not on their respective default branches. Therefore the four pieces do not yet form a default-branch, end-to-end execution path. A green CI run on the SEM PR branch does not remove that merge/review gate.

The Runner READMEs also describe direct Agent access to SMARK-MCP. SMARK-MCP PR #10 remains a Draft gateway shell without the MCP protocol route or business adapters, so this is another external integration dependency rather than an already complete production flow.

## 5. LMMS integration

AI-PM's workspace manifest declares `digua_common_jwt`, `digua_common_consul` and `digua_file_sdk` at 1.9.0 from Kellnr. AI-PM's lockfile confirms all three packages resolve to 1.9.0 from the internal sparse registry URL `192.168.2.12:16444`. Source use includes LMMS JWT verification and the File Service SDK in AI-PM file/object adapters.

LMMS PR #71 merged the v1.9.0 release line and created tag `v1.9.0` at commit `26256dfe9e8fc1020576b057ac2a8f0c5f0a7d6a`. The release notes document the breaking removal of `PM_*` business permission claims and the shift to business-local authorization; this matches AI-PM's current separation between trusted LMMS identity claims and AI-PM-owned project/member/device permissions. The LMMS current main head's four latest workflow runs (OpenAPI generation, database dialect matrix, logic tests and core Rust crate tests) all completed successfully.

Publication qualification: the v1.9.0 Git tag and release notes exist, and AI-PM's lockfile proves the 1.9.0 crates were resolved from the internal registry. The GitHub Releases API still lists v1.8.0 as the latest published GitHub Release and does not list a v1.9.0 Release entry. Do not conflate an internal Kellnr package release/tag with a published GitHub Release.

Evidence:
- [LMMS v1.9.0 release notes](https://github.com/luqizheng/lmms/blob/5bfb5ada154feba07b3cd55aba4e191e56e7e508/docs/releases/v1.9.0-release-notes.md)
- [LMMS v1.9.0 tag commit](https://github.com/luqizheng/lmms/commit/26256dfe9e8fc1020576b057ac2a8f0c5f0a7d6a)
- [AI-PM manifest](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/Cargo.toml)
- [AI-PM lockfile](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/Cargo.lock)

## 6. Required follow-up

1. Keep the AI-PM SEM adapter and outbox dispatch as the consumer contract; do not introduce a second hand-written Platform↔SEM HTTP implementation.
2. Complete SEM Runner Data Channel R3 independent review and cross-repository G1 review; only then consider merge/ratification and test real SEM↔Linux/Windows delivery.
3. Move the three-repository mutual-key-rotation feature branch line to each default branch only after cross-repository review and acceptance; current PR merge flags refer to feature/design branches, not main.
4. Add real delegated cgroup-v2 acceptance on Linux and real interactive-session/installed-agent acceptance on Windows.
5. Replace Artifact pure signer with persisted delegation issuance/revocation records before production security acceptance; verify JWKS rotation, delegated claim scope, file upload/version/output lifecycle and Task Delivery → Review → human Acceptance.
6. Resolve Artifact main fmt failure and require exact-head CI for PR #30/#33 before merging.
7. Keep LMMS version tracking on the exact internal registry package versions; verify public GitHub release separately from internal registry publication.
8. Re-audit SMARK-MCP gateway readiness before claiming Runner Agent connectivity is production-complete.

## 7. Validation boundary

- Source and documentation were inspected at the exact default-branch commits listed above.
- Exact CI evidence is linked per repository and branch. The Artifact main run is partially green but overall failed due fmt; SEM and Linux Runner main exact-head runs succeeded; LMMS current main's four reported runs succeeded.
- Artifact PR #30/#33 exact-head workflow queries returned no runs. SEM PR #24/#28 exact-head CI runs succeeded but remain Draft and review-gated.
- No local tests, real database tests, browser E2E, production host execution or deployment were run by this audit.
- Repository PR descriptions that report internal deployment or test results are attributed as repository-reported evidence, not independent reproduction.
- AI-PM source commit `c966f7c` had no exact-head Actions workflow run in the earlier audit; this report does not claim AI-PM CI passed.


## 2026-12-09 live Artifact / Runner baseline refresh

This addendum supersedes the older Artifact PR #34 and D-15 status, and Linux Runner mainline snapshot, where they conflict.

### Artifact Service

- Artifact Service `main` current observed HEAD: `c83aa1c99b35cfb5490125ad7a2e18524fee8b1c`.
- Artifact PR #34 is **closed / merged** to `main`; merge commit `7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`.
- The previously recorded D-15 readiness-reporting defect is fixed on main by `c83aa1c99b35cfb5490125ad7a2e18524fee8b1c`: production assembly now passes the actual storage mode into AppState, and tests cover configured File Service and invalid configuration modes.
- Exact-head CI for `c83aa1c` returned successful `ci` run `48107013835`.
- This resolves the readiness-reporting defect only. The separate Grant D1/D4 operation-binding semantics, object-store/PostgreSQL partial-commit recovery, durable delegation issuance/revocation ledger, and complete Task Delivery → Review → Human Acceptance provenance remain open or separately owned.

### Linux Runner

- Linux Runner `main` current observed HEAD: `59380b34a1fdeb2d187099718250fb8d8927a37e`; PR #19 LNX-07 real cgroup acceptance is merged and exact merge-commit CI run `47988729595` succeeded.
- This advances Linux process containment/recovery evidence; it does not prove SEM Data Channel or full Harness lifecycle integration.

No implementation, release, deployment, credential or environment changes were performed by this documentation refresh.