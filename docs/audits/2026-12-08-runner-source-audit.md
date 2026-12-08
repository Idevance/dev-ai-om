# Runner Source Audit — 2026-12-08

- Status: **Source/documentation audit; not production acceptance**
- Product: **Idevance**
- Project: **Runner** (one Project, two platform repositories)
- Repositories: [Idevance/window-runner](https://github.com/Idevance/window-runner), [Idevance/linux-runner](https://github.com/Idevance/linux-runner)
- Audit date: 2026-12-08
- Scope: default-branch README, implementation disposition/architecture, plan, recent commit history, Open PR snapshot and available CI evidence

This report records evidence visible in the repositories on the audit date. README statements and implementation reports are attributed as repository-reported evidence; they are not silently upgraded to independent acceptance or deployed-production claims.

## 1. Executive result

Runner is one Idevance Project with two platform-specific implementations. The implementations are not at the same maturity:

- **Windows** has a substantially complete local Desktop Agent / Process Supervisor implementation (REWRITE-01), but no SEM protocol client and no AI-PM delegated-grant integration. Its own disposition explicitly says it is not yet independently reviewed and that interactive real-machine click-through evidence remains pending.
- **Linux** has progressed beyond the older “process core only” description. The current mainline evidence records a launch-before-exec barrier, durable containment journal, restart reconciliation, real cgroup v2 acceptance and multiple independent-review fix rounds. However, the systemd `Delegate=yes` service-level acceptance remains unexecuted, and SEM enrollment/dispatch integration is not implemented.
- Neither platform currently demonstrates a complete SEM-to-Runner dispatch and AI-PM business-delivery E2E path.

## 2. Evidence pins

| Repository | Default branch | Audited HEAD | Evidence |
|---|---|---|---|
| `Idevance/window-runner` | `main` | `1203a07472177485f56e3d086225e2fc8f06b460` | [commit](https://github.com/Idevance/window-runner/commit/1203a07472177485f56e3d086225e2fc8f06b460), [README](https://github.com/Idevance/window-runner/blob/main/README.md) |
| `Idevance/linux-runner` | `main` | `59380b34a1fdeb2d187099718250fb8d8927a37e` | [commit](https://github.com/Idevance/linux-runner/commit/59380b34a1fdeb2d187099718250fb8d8927a37e), [README](https://github.com/Idevance/linux-runner/blob/main/README.md) |

Open PR search on both Runner repositories returned no open PRs at the time of this audit. This is a point-in-time snapshot, not proof that no unpushed local work or closed PR follow-up exists.

## 3. Windows Runner

### 3.1 Implemented local capabilities

The current README and `docs/architecture/REWRITE-01-DISPOSITION.md` describe a C# / .NET 10 + WPF implementation. The earlier Rust prototype was removed.

The implementation is divided into:

- `WindowRunner.Core`: pure Supervisor, single-execution admission gate, two-phase launch, timeout handling, exit-kind recording and fail-closed uncertainty quarantine.
- `WindowRunner.Windows`: Windows Job Object containment, suspended/two-phase contained launch, stdout/stderr capture, per-execution workspace, MCP bootstrap descriptor writer, JSONL journal, single-instance guard, per-user startup, session handling, secret-redacting diagnostics and host resource telemetry.
- `WindowRunner.Desktop`: tray residence, hide-on-close, coordinated Exit and operator control panel for profiles, Launch/Stop, execution mode, quarantine clearance and diagnostics.

The Agent launches configured external CLI Agents (for example Codex, OpenCode or Claude Code). Those tools fetch and submit business Tasks themselves over the approved MCP path. The Runner does not carry Task content and is not itself the specialist coding Agent.

### 3.2 Test and review evidence

The REWRITE-01 disposition records:

- `dotnet build WindowRunner.Spike.sln`: 0 warnings / 0 errors with warnings treated as errors.
- Core tests: 89 passed.
- Windows adapter tests: 143 passed.
- Total: 232 tests, including deterministic Core tests and real-machine Windows adapter tests.

The report explicitly qualifies this as implementation evidence, not independent review. It records the following as pending:

- Interactive real-machine click-through evidence for the new operator UI and a real launched Agent CLI.
- Independent review outcome.
- SEM enrollment/WSS contract freeze and runtime.
- AI-PM delegated-grant contract.

The latest main commit is a documentation clarification commit. No successful GitHub Actions run or combined status was returned for that exact latest HEAD in this audit. Therefore the 232-test result is recorded as the repository's implementation report, **not** as a newly verified CI result for the latest main commit.

### 3.3 Integration gates

The Windows plan still marks the following incomplete:

1. SEM enrollment, private-key protection, authenticated outbound WSS, connection-generation fencing, heartbeat, durable delivery receipt, replay/reconciliation and release handling.
2. Stable Computer identity and durable Computer-level single-execution reservation in SEM.
3. AI-PM delegated grant consumption using the exact bilateral contract; SEM Runner identity must remain distinct from AI-PM business authorization.
4. Accessible operator status/error presentation, packaging, upgrade/uninstall and operational recovery evidence.

**Assessment:** local Windows Agent implementation is substantially implemented; SEM integration and end-to-end execution remain blocked/gated. Do not mark Windows Runner production-integrated.

## 4. Linux Runner

### 4.1 Current implementation

The current README and `plan.md` describe an independent Rust process-supervision implementation. The local process core provides structured argv launch, explicit environment, concurrent bounded stdout/stderr capture, byte-safe secret redaction, exit observation and PID plus `/proc/<pid>/stat` starttime identity evidence.

The newer LNX-07 work adds a stronger containment model:

- A separately exec'd trusted helper blocks behind a launch gate.
- The Supervisor obtains the helper PID, attaches it to a per-execution cgroup and verifies membership before releasing the gate to execute provider code.
- Launch payload is transferred over a bounded inherited descriptor, not argv or environment.
- Completion requires verified cgroup emptiness; direct-child exit is insufficient.
- Durable journal states and startup reconciliation preserve uncertain execution slots.
- Terminal cleanup uses a two-phase `Clearing` then `Empty` protocol so journal persistence and cgroup removal cannot silently diverge.
- Reappearing or unverifiable containment state is quarantined; uncertainty does not release the execution slot.

### 4.2 Verification evidence

The current LNX-07 Real cgroup v2 Acceptance Report records:

- `cargo fmt --all -- --check`: pass.
- `cargo clippy --all-targets -- -D warnings`: pass.
- Default suite: 67 library tests, 13 binary tests, 22 execution-gate behavior tests and 31 orchestration tests passed in the final-review round; 4 tests are ignored in the default run.
- Four ignored real-kernel cgroup v2 acceptance tests were executed in a dedicated cgroup v2 subtree and passed. The report records no leftover execution cgroups and removal of the temporary subtree.
- The acceptance report covers multiple hardening rounds: fail-closed termination, output-pump and journal-persistence failures, restart reconciliation, two-phase terminal cleanup, helper spawn error classification and file-descriptor reservation hardening.

GitHub Actions has one successful `Linux process core` workflow run associated with audited commit `59380b34a1fdeb2d187099718250fb8d8927a37e`.

The report explicitly states that **systemd `Delegate=yes` service-level acceptance was not executed** because the available acceptance environment was a container without systemd. No systemd deployment acceptance is claimed.

The report's status is `READY_FOR_INDEPENDENT_REVIEW`; it explicitly says no approval is claimed and re-review is pending.

### 4.3 Integration gates

The Linux plan and architecture docs continue to gate:

1. SEM Runner identity/enrollment protocol implementation until the protocol is reviewed and ratified.
2. SEM execution dispatch/delivery/ack/release integration; identity HTTP protocol alone is not dispatch.
3. A systemd-managed daemon with a writable delegated cgroup v2 subtree and actual `Delegate=yes` service-level acceptance.
4. Concrete CLI provider integration and full E2E tests.
5. Delivery replay, duplicate delivery, disconnect/restart, stale epoch, cancellation and uncertain-state operations.

**Assessment:** Linux process containment has strong local implementation and real-kernel evidence, but it is not yet a deployed systemd service and is not SEM-integrated.

## 5. Shared ownership contract

| Concern | Authority |
|---|---|
| Product, Project, Goal, Requirement, Task, Run, business authorization, Delivery, Review and human Acceptance | AI-PM |
| Runner identity, enrollment, WSS/Data Channel session, dispatch/delivery ledger, infrastructure reservation and release protocol | SEM |
| Host-local process launch, containment, lifecycle evidence, local journal and host telemetry | Runner |
| Coding/research execution | External Agent/Harness (Codex, OpenCode, Claude Code, etc.) |
| Artifact metadata, immutable versions and artifact lifecycle | Artifact |
| Shared model/token/file/platform services | LMMS |

The end-to-end target remains:

`AI-PM Task/Run → SEM dispatch → Runner supervision → external Agent → result/artifact → AI-PM Delivery/Review/Acceptance`

A local Runner test proves only its tested local boundary. It does not prove SEM dispatch, AI-PM business authorization, Artifact persistence or final human acceptance.

## 6. Required next work

| Priority | Work | Owner | Exit evidence |
|---|---|---|---|
| P0 | Freeze and implement SEM Runner identity + Data Channel contracts, including stable Computer identity and single-slot reservation | SEM | Ratified schemas/fixtures, implementation, independent review |
| P0 | Windows SEM client and secure Runner identity storage | Runner Windows + SEM | Shared contract fixtures, negative tests, real host E2E |
| P0 | Linux daemon/service deployment and systemd delegated-cgroup acceptance | Runner Linux | `Delegate=yes` service test, install/restart/recovery evidence |
| P0 | Linux SEM client and durable delivery/release lifecycle | Runner Linux + SEM | Shared fixtures, replay/fencing/uncertainty tests |
| P1 | AI-PM delegated grant bilateral integration | AI-PM + SEM + Runner | Authorization, expiry/revoke, scope and credential-separation tests |
| P1 | Cross-platform E2E and operational recovery drills | All | Windows/Linux execution, cancellation, restart, duplicate and uncertain-state evidence |

## 7. Naming and repository identity

The source repositories have been migrated to the Idevance Organization, but their README product headers still contain historical names (`smark-window-runner`, `smark-linux-runner`) and the Linux README still refers to the Cognivance ecosystem. This is a documentation/branding migration item. Repository names remain `window-runner` and `linux-runner`; no repository rename is implied by this report.

## 8. Audit limitations

- This is a source and documentation audit, not a security penetration test.
- No deployed SEM/Runner runtime was inspected.
- No actual Windows/Linux Runner host was connected to SEM during this audit.
- The Windows 232-test evidence comes from the repository's implementation disposition; a latest-HEAD CI result was not available in the connector snapshot.
- Linux systemd service-level acceptance remains explicitly open.
- No release or production-readiness approval is granted by this document.
