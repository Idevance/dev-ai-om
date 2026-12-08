# ProjC Candidate — Runner Project Repositories

- Status: **Draft candidate — source-pinned; formal review pending**
- Domain: Project Cognition (ProjC)
- Product: **Idevance**
- Project: **Runner**
- Repositories:
  - [Idevance/window-runner](https://github.com/Idevance/window-runner)
  - [Idevance/linux-runner](https://github.com/Idevance/linux-runner)
- Last verified: 2026-12-08

> Runner is one Project with two platform repositories. This document does not create two Project identities or claim end-to-end SEM integration.

## 1. Product and Project placement

Idevance is the Product. Runner is responsible for host-local Agent process launch, supervision, containment, lifecycle evidence, durable local execution journal and host resource telemetry.

## 2. Windows repository

- Repository: `Idevance/window-runner`
- Default branch: `main`
- Observed commit: [`1203a07472177485f56e3d086225e2fc8f06b460`](https://github.com/Idevance/window-runner/commit/1203a07472177485f56e3d086225e2fc8f06b460)
- Runtime: C# / .NET 10 + WPF.
- Main modules: `WindowRunner.Core`, `WindowRunner.Windows`, `WindowRunner.Desktop`.
- Platform mechanisms: Windows Job Objects, two-phase contained launch, scoped stdout/stderr capture, per-execution workspace, MCP bootstrap descriptor, JSONL journal, single-instance/session handling, tray UI and resource telemetry.

The repository's REWRITE-01 disposition reports 89 Core + 143 Windows tests passing. It explicitly leaves independent review and interactive real-machine click-through evidence pending. SEM enrollment/WSS and AI-PM delegated-grant integration are gated.

## 3. Linux repository

- Repository: `Idevance/linux-runner`
- Default branch: `main`
- Observed commit: [`59380b34a1fdeb2d187099718250fb8d8927a37e`](https://github.com/Idevance/linux-runner/commit/59380b34a1fdeb2d187099718250fb8d8927a37e)
- Runtime: Rust.
- Main modules include process launch/capture, execution orchestration, cgroup containment, durable journal and restart reconciliation.
- LNX-07 adds a launch-before-exec barrier and per-execution cgroup v2 containment; release eligibility requires independently verified cgroup emptiness.

The 2026-12-08 report records four real-kernel cgroup v2 acceptance tests passing and one successful Linux process-core workflow. The systemd `Delegate=yes` service-level acceptance remains unexecuted. The report is READY_FOR_INDEPENDENT_REVIEW, not approved.

## 4. Shared Project boundary

- SEM owns Runner identity, enrollment, dispatch/delivery coordination, infrastructure reservations and release protocol.
- Runner owns local process execution and OS lifecycle evidence.
- AI-PM owns business Task/Run authorization, Delivery, Review and human Acceptance.
- External CLI Agents/Harnesses are execution capabilities; Runner is not itself the specialist coding Agent.
- MCP is a communication interface, not an execution runtime.

The local Windows and Linux implementation evidence does not establish SEM-to-Runner dispatch E2E or AI-PM business completion.

## 5. Open gates

1. Ratified SEM Runner identity and Data Channel contracts.
2. Stable SEM-owned Computer identity and durable single-execution reservation/fencing.
3. Windows SEM client, secure identity storage and interactive operator evidence.
4. Linux systemd daemon deployment and delegated-cgroup service acceptance.
5. Cross-platform delivery replay, duplicate, disconnect/restart, cancellation, uncertainty and release tests.
6. AI-PM delegated grant integration without conflating SEM Runner identity and business authorization.

Detailed evidence: [Runner source audit — 2026-12-08](../../../audits/2026-12-08-runner-source-audit.md).

No ProjC object or relationship has been created or published by this document.
