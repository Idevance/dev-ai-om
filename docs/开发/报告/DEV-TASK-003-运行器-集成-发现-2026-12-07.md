# DEV-TASK-003 — Windows / Linux Runner 集成现状调查报告

- Goal: DEV-GOAL-001
- Task: DEV-TASK-003
- Observed: 2026-12-07
- Status: Discovery evidence refreshed; host integration and real E2E remain downstream blockers
- Repositories: luqizheng/smark-window-runner, luqizheng/smark-linux-runner, luqizheng/smark-sem
- Coverage: default branch HEADs, selected feature branches, README/plan/architecture docs, source tree and review artifacts. Not a fresh-clone build or real machine execution test.

## 1. Executive result

Both Runner repositories have meaningful protocol-independent local process/supervision work and identity-client implementation branches. However, the identity branches are not merged, and neither platform has a Data Channel HTTP V1 client. Windows identity is not wired into the Desktop Agent; Linux has no daemon and its identity client is not wired into a resident process. Therefore neither Runner currently provides a complete SEM-managed execution path on its default branch.

## 2. Branch baselines

| Repository | Default branch HEAD | Identity R2 branch HEAD | PR state |
|---|---|---|---|
| Windows Runner | main @ 1203a07472177485f56e3d086225e2fc8f06b460 | feat/windows-sem-identity-r2 @ da5e49b4f38572e6824af274d584396508597ea0 | No Open PR; R2 branch has no PR |
| Linux Runner | main @ 0e135683adf4744a845b8d80a33857c07287e264 | feat/linux-sem-identity-r2 @ 7d90146a6a59dfe15725462db3d51c875b648891 | No Open PR; R2 branch has no PR |

SEM PR #28 records that Runner PR creation was blocked by the connected token's missing Pull requests write permission. This explains the absence of PRs but does not imply review or approval.

## 3. Windows Runner

### 3.1 Default branch

- Product implementation is C#/.NET 10 + WPF.
- README reports REWRITE-01 complete and 232 deterministic/real-machine tests green (reported by repository; not reproduced in this investigation).
- Core Supervisor has a single active/uncertain execution gate, two-phase launch (prepare suspended → persist → resume), timeout handling and fail-closed uncertainty quarantine.
- Windows adapter uses Job Objects, process identity, local durable execution journal/state store, resource telemetry and a desktop/tray control surface.
- The default branch contains no WindowRunner.Sem source project; Supervisor's connection placeholder says SEM WSS is not implemented.
- Main-branch docs/architecture/SEM-INTEGRATION.md is stale: it still describes WSS and predates the current HTTP Data Channel direction.

### 3.2 Identity R2 branch

The R2 branch contains WindowRunner.Sem identity library and shared fixture conformance. The SEM review report records 351 local tests green at the R2 baseline, but this was not independently reproduced here.

The Windows R2 security review explicitly records WIN-R2-01: the identity library is not referenced by Core, Windows adapter, Desktop host or a Rust host; only the test project references it. This blocks product-driven real-machine enrollment/authentication/rotation and host integration. The branch has no Data Channel client.

## 4. Linux Runner

### 4.1 Default branch

- README describes a Linux Headless Runner Supervisor, but explicitly says the standalone process core is not production-ready by itself.
- Process core has structured argv, bounded output capture/redaction, exit observation and /proc PID starttime identity evidence.
- Process groups are only a signaling aid; slot release requires verified systemd scope/cgroup emptiness and restart reconciliation.
- The main plan marks SEM dispatch LNX-06 blocked on a separate execution protocol.
- LNX-07 has cgroup manager/journal foundations and a launch-before-exec barrier design, but the trusted helper/launch integration and real delegated cgroup v2 acceptance remain incomplete.
- Main branch tree has no src/sem_identity module and no daemon entry point implementing SEM Data Channel consumption.

### 4.2 Identity R2 branch

The branch feat/linux-sem-identity-r2 contains the identity client and fixes from the R2 cross-platform review. The SEM cross-repository report records shared identity fixture parity and origin/transport policy parity with Windows.

However:
- The identity client is not wired to a daemon; the R2 report explicitly says no daemon exists.
- It implements identity only, not heartbeat, resource reporting, execution poll, receipt, observation or release.
- The Data Channel client remains absent.
- Linux R2 branch CI run 47535796118 (Linux process core) completed successfully. This run is evidence for that workflow only; it is not SEM Data Channel E2E.

## 5. Cross-platform protocol alignment

The R2 cross-repository report records the same identity fixtures and byte-level fixture hashes across SEM/Linux/Windows, and matching origin grammar / HTTP-only transport behavior on the identity R2 branches.

The Data Channel HTTP V1 is a separate protocol. Its client-side shared fixtures are currently present only in SEM; neither Runner consumes the Data Session crypto fixture. WSS is a stale Windows main-branch document and must not be treated as the active V1 data-channel contract.

## 6. Execution authority and recovery matrix

| Capability | Windows main | Windows identity R2 | Linux main | Linux identity R2 |
|---|---|---|---|---|
| Local single-execution gate | Implemented | Implemented | Process core/supervisor foundations | Same plus identity library |
| Process containment | Job Object implementation | Same | cgroup manager foundations; launch barrier incomplete | Same |
| Durable local execution evidence | Journal/state store | Same | cgroup/journal foundations | Same |
| SEM identity library | Absent | Present, test-integrated only | Absent | Present, not daemon-wired |
| Host/daemon identity wiring | Absent | Absent | No daemon | No daemon |
| SEM Data Channel client | Absent | Absent | Absent | Absent |
| Heartbeat/resource reporting to SEM | Absent | Absent | Absent | Absent |
| Delivery poll/receipt/observation/release | Absent | Absent | Absent | Absent |
| Real SEM → Harness E2E | Not established | Not established | Not established | Not established |

## 7. Blocking findings

### RNR-01 — No Data Channel client on either Runner

Neither platform can consume the current SEM HTTP Data Channel. This is the primary bilateral integration blocker.

### RNR-02 — Identity client branches not integrated into host processes

Windows identity library is test-only; Linux identity library has no daemon host. Enrollment/rotation libraries alone do not make an operational Runner.

### RNR-03 — Linux containment/recovery incomplete

The launch-before-exec helper, verified cgroup v2 attachment, durable journal recovery and real systemd/cgroup acceptance are prerequisites before enabling SEM dispatch.

### RNR-04 — Windows main integration document is stale

It still describes WSS and must be reconciled to the current HTTP identity/Data Channel split before implementation is planned.

### RNR-05 — No real bilateral E2E

Existing identity fixtures, mock tests, local machine tests and SEM server-side socket tests are separate evidence classes. None proves the full real Runner Data Channel + Harness process lifecycle across both platforms.

## 8. Recommended sequence

1. Complete SEM PR #28 R3 independent review and freeze the Data Channel contract.
2. Open/authorize review PRs for the Windows/Linux identity R2 branches; resolve host integration and independent review status.
3. Implement Data Channel client libraries from SEM's frozen OpenAPI/JSON Schema/crypto fixtures.
4. Wire Windows identity/data clients into the Desktop Agent and Linux clients into a daemon.
5. Complete Linux launch-before-exec + cgroup v2/systemd containment/recovery.
6. Add bilateral tests for one Computer slot, duplicate delivery, receipts, session rotation/revocation, cancellation, process exit, uncertain state and restart recovery.
7. Only then run end-to-end Harness dispatch from AI-PM through SEM to each Runner.

## 9. Authorization and limitations

Read-only investigation only. No Runner source, branches, PRs, CI or deployments were changed. Reported test counts are attributed to repository reports; this investigation did not reproduce the builds/tests or access physical Windows/Linux machines. This report does not certify security, production readiness or end-to-end execution.

## 2026-12-08 discovery evidence refresh

The current default-branch anchors were rechecked and remain:

- Windows Runner main: `1203a07472177485f56e3d086225e2fc8f06b460`.
- Linux Runner main: `0e135683adf4744a845b8d80a33857c07287e264`.
- SEM main: `4c4bce7038d1d67b49fdea13e74bf94ce85810a9`.
- Windows identity R2 branch: `adc5174b4fe42fb3c7c63629fae1ea6aec9af507` (not merged; no PR; latest commit adds cross-device enrollment-code support to a live-test fixture). Neither the Windows nor Linux identity R2 branch has a submitted PR or independent review record in the checked GitHub evidence.
- Linux identity R2 branch: `7d90146a6a59dfe15725462db3d51c875b648891` (not merged; no PR).
- SEM PR #28 Data Channel server implementation remains Open / Draft / unmerged at exact head `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`; its R3 concurrency review and exact-head CI passed, but this does not create Runner clients.

The source/test evidence remains deliberately separated by OS:

- Windows main contains the .NET 10/WPF Supervisor, Job Object containment, durable journal and resource telemetry. The README reports 232 tests; this discovery did not execute them. Representative source-level tests are linked in the [M0 Capability Evidence Matrix](M0-capability-evidence-matrix-2026-12-08.md).
- Linux main contains the local process/cgroup supervision foundation and launch-before-exec work. Main exact-head Actions run [47534706206](https://github.com/luqizheng/smark-linux-runner/actions/runs/47534706206) succeeded; the earlier identity R2 branch run [47535796118](https://github.com/luqizheng/smark-linux-runner/actions/runs/47535796118) is branch-only evidence and does not prove daemon integration.
- Neither OS has a Data Channel client or an operational SEM identity host/daemon integration path on main. Neither has a real SEM → Runner → Harness process lifecycle E2E.

### Discovery completion boundary — Owner-approved 2026-12-08

The Owner approved the distinction between **Discovery Complete** and **Integration Accepted**. For this read-only Task, Discovery Complete requires exact main/proposal branch baselines, OS-by-OS evidence for identity/Data Channel/host wiring/process supervision/cancellation/recovery/execution ownership, compatibility and test/CI/review references, and explicit unknowns for single-Computer exclusivity, process exit, uncertainty/quarantine and restart recovery.

Reviewed host/daemon integration, ratified Data Channel clients, verified single-executor/process lifecycle behavior and real success/failure/recovery E2E belong to separately authorized downstream implementation/validation work. They are not prerequisites for closing a completed discovery. This addendum does not change Task status or authorize any integration action.


## 2026-12-09 live baseline refresh

This addendum supersedes the Linux Runner mainline and LNX-07 state above where they conflict.

- Windows Runner `main` remains at `1203a07472177485f56e3d086225e2fc8f06b460`; no newer default-branch commit was observed.
- Linux Runner `main` is now `59380b34a1fdeb2d187099718250fb8d8927a37e`.
- Linux Runner PR #19 (`Fix/lnx 07 real cgroup acceptance`) is **merged** to `main`; exact PR head `e1f839086847dbf74f97375476d16013fae78e88`; merge commit `59380b34a1fdeb2d187099718250fb8d8927a37e`.
- The merge commit has a successful Linux process-core Actions run `47988729595`.
- This closes the earlier mainline evidence gap for the LNX-07 real cgroup acceptance work. It does not establish an operational SEM Data Channel client, a Linux daemon consuming SEM, Windows host identity/Data Channel integration, or real SEM → Runner → Harness E2E.
- The SEM PR #28 remains Open/Draft at `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`; neither OS has a proven mainline Data Channel client.
- No Runner source, credentials, physical machine, deployment or PR state was changed by this refresh.

The OS-specific integration gaps and Discovery Complete vs Integration Accepted boundary remain as recorded above.

## 2026-12-11 Workspace capability follow-up

This addendum is a read-only source refresh under DEV-TASK-003. It supplements (does not replace) the cross-platform Workspace audit at [IDEVANCE-WINDOWS-LINUX-RUNNER-WORKSPACE-GAP-AUDIT-2026-12-11](../../cognition/research/IDEVANCE-WINDOWS-LINUX-RUNNER-WORKSPACE-GAP-AUDIT-2026-12-11.md).

### Pinned source state

- Windows Runner `main`: `1203a07472177485f56e3d086225e2fc8f06b460`.
- Windows Runner PR #12: OPEN / unmerged, head `cdc3ced4ed5f099aec293b554f8f470103e0ecb8`; exact-head CI run `48735410333` SUCCESS. This is a proposal branch, not mainline capability.
- Linux Runner `main`: `59380b34a1fdeb2d187099718250fb8d8927a37e`; no newer default-branch commit was found in the live commit query.

### Linux source-level finding

Reviewed the current Linux mainline `src/execution.rs`, `src/cgroup.rs`, `tests/execution_orchestration.rs`, README, plan and CLI Agent architecture:

- `ExecutionParams.evidence_dir` is documented as the absolute directory for identity evidence and captured output logs. It is an evidence destination, not a Workspace identity or Workspace provisioning abstraction.
- `ExecutionContainment` and `ExecutionCgroup` manage per-execution process containment. The cgroup module explicitly limits itself to child cgroups beneath a delegated Runner subtree; it does not launch processes and does not claim containment until the separate launch barrier verifies attachment.
- The current execution core has durable containment journal/reconciliation and real cgroup v2 acceptance evidence. These are process/containment capabilities and must not be represented as Workspace creation, retention or deletion.
- In the inspected Linux `src/` and `tests/` tree, no profile/delivery Workspace manager, Workspace ownership/claim, replay reuse, Workspace cleanup/retry journal, or Git clone/checkout/worktree lifecycle was found.
- The execution launch working directory/evidence directory must not be conflated with a Runner-managed, identity-bearing Workspace. A caller-supplied working directory alone does not prove that Runner created, owns, isolates, or may delete it.

### Cross-platform disposition

| Concern | Windows Runner | Linux Runner |
|---|---|---|
| Process containment lifecycle | Implemented; Job Object based | Implemented in process core; cgroup v2 acceptance merged |
| Local Workspace provisioning | Basic profile/delivery directory preparer on main | Not found in inspected mainline |
| Failed pre-admission Workspace rollback | Unsafe behavior removed in PR #12 proposal; PR not merged | No corresponding Workspace rollback path found |
| Workspace ownership/claim and replay contract | Not established | Not found |
| Git clone/checkout/worktree lifecycle | Not found | Not found |
| Durable Workspace journal/reconciliation | Not found | Not found |

### Engineering conclusion

1. Keep process/containment, Workspace, and Evidence/journal as separate lifecycle objects. Releasing a verified-empty process slot does not imply that a Workspace is deletable; an evidence directory is not automatically a Workspace.
2. Do not copy Windows' current directory reuse behavior into Linux as a cross-platform contract. Linux has no matching Workspace implementation, and Windows PR #12 is still unmerged.
3. Do not start Linux Workspace implementation by inventing a parallel policy. First obtain an Owner-approved cross-platform semantic contract covering identity, create/reuse/replay, ownership/claim, partial preparation failure, retention holds, deletion authorization, retry/quarantine, and evidence separation.
4. Keep Git clone/worktree, base commit/branch, dirty-state evidence, multi-repository layout, TTL, automatic recursive cleanup, protocol/API/DB changes and same-Computer concurrency out of this discovery addendum.

### Evidence limits

This is a GitHub default-branch static source/documentation review. No Linux host build, test suite, systemd service acceptance, filesystem fault injection, or physical-host operation was run in this follow-up. The successful CI and real cgroup acceptance references above are existing repository evidence, not tests rerun by this addendum. No Runner source, branch, PR, CI configuration, credentials, daemon, deployment or runtime state was changed.
