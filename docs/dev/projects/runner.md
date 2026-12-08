# Project: Runner

- Product: Idevance
- Project key: `runner`
- Repositories:
  - Windows: [Idevance/window-runner](https://github.com/Idevance/window-runner)
  - Linux: [Idevance/linux-runner](https://github.com/Idevance/linux-runner)
- Relationship: one cross-platform Project with two platform implementations

## Project boundary

Runner is one Idevance Project. Windows and Linux are separate implementation repositories, not separate business Projects.

## Responsibility

Runner owns host-local Agent process launch, supervision, containment, lifecycle evidence, local durable execution journal and host resource telemetry. It does not own AI-PM business Task/Run authorization, SEM infrastructure dispatch authority, or specialist coding Agent behavior.

## Integration boundary

- AI-PM owns business Task/Run, authorization, progress, delivery, review and acceptance.
- SEM owns Runner identity/enrollment, sessions, dispatch/delivery coordination, infrastructure reservations and release protocol.
- Runner owns host-local process execution and evidence.
- Codex, OpenCode, Claude Code and other Harnesses are external Agent capabilities launched/supervised by Runner.
- MCP is a communication interface, not an execution runtime.

## Current status — 2026-12-08

The platform implementations are at different maturity levels. See the source-pinned [Runner Source Audit](../../audits/2026-12-08-runner-source-audit.md).

- **Windows** — `main @ 1203a07472177485f56e3d086225e2fc8f06b460`. REWRITE-01 local Desktop Agent / Supervisor implementation is reported complete: C#/.NET 10 + WPF, Windows Job Objects, two-phase launch, per-execution workspace, stdout/stderr capture, MCP bootstrap descriptor, JSONL journal, tray/operator UI and resource telemetry. The implementation disposition reports 89 Core + 143 Windows tests passing. This is not independent review or latest-HEAD CI proof. SEM enrollment/WSS and AI-PM delegated-grant integration remain gated; interactive real-machine click-through evidence and independent review are pending in the disposition.
- **Linux** — `main @ 59380b34a1fdeb2d187099718250fb8d8927a37e`. Rust process supervision now includes launch-before-exec, verified per-execution cgroup v2 containment, durable journal, restart reconciliation and two-phase terminal cleanup. The 2026-12-08 report records four real-kernel cgroup v2 acceptance tests passing and one successful GitHub Actions workflow on the audited commit. The report is marked READY_FOR_INDEPENDENT_REVIEW, not approved. systemd `Delegate=yes` service-level acceptance remains unexecuted; SEM identity/dispatch and provider E2E remain gated.
- **Open PR snapshot** — no open PRs were returned for either Runner repository at audit time. This is a time-bounded metadata result.

## Integration gates

1. SEM Runner identity and execution Data Channel contracts must be ratified and implemented; Runner must not invent a parallel identity or dispatch protocol.
2. SEM must own durable Computer identity and single-execution reservation/fencing.
3. Windows must implement the approved SEM client and secure local identity storage.
4. Linux must package/deploy a systemd-managed daemon and pass actual delegated-cgroup service acceptance.
5. Both platforms must pass delivery replay, duplicate, disconnect/restart, cancellation, uncertainty and release tests.
6. AI-PM delegated grant integration must preserve the distinction between SEM Runner identity and AI-PM business authorization.

## Evidence

- [Runner source audit — 2026-12-08](../../audits/2026-12-08-runner-source-audit.md)
- [Windows README](https://github.com/Idevance/window-runner/blob/main/README.md)
- [Windows REWRITE-01 disposition](https://github.com/Idevance/window-runner/blob/main/docs/architecture/REWRITE-01-DISPOSITION.md)
- [Linux README](https://github.com/Idevance/linux-runner/blob/main/README.md)
- [Linux LNX-07 real cgroup v2 acceptance report](https://github.com/Idevance/linux-runner/blob/main/docs/architecture/LNX-07-REAL-CGROUP-ACCEPTANCE-REPORT.md)
