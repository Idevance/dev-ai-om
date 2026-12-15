# DEV-DECISION-008 — Multi-Task Parallel Execution on a Computer

- Date: 2026-12-16
- Scope: Idevance V1 execution admission, Runner Supervisor, SEM resource reservations, and per-Run Workspace isolation.
- Status: **Owner Accepted — Design Baseline**
- Authority: This decision supersedes the single-active-execution-slot-per-Computer constraint. It authorizes design/documentation reconciliation only; it does not authorize implementation, protocol freeze, migrations, tests, merge, release, deployment, or host operations.
- Governing context: DEV-DECISION-PACKAGE-006; DEV-TASK-013; DEV-PLAN-010; AI-PM ADR-SEM-26.

## 1. Owner decision

Idevance V1 supports multiple independent Task executions in parallel on the same Computer, using isolated Workspaces. A Computer is not limited to one active execution slot.

Each independently executing Run Attempt MUST have:
1. Its own Runner execution directory / execution Workspace identity.
2. Its own writable Git Worktree for each bound Repository, with its own branch and immutable base commit.
3. Its own Harness Session and supervised process-containment identity.
4. Its own durable delivery/process journal and execution-to-resource manifest.

Runner Supervisor owns local process supervision and admission enforcement. SEM coordinates dispatch and owns the authoritative per-Runner resource reservation lifecycle. AI-PM remains the business authority for Task/Run identity, repository bindings, retention, and cleanup authorization.

## 2. Admission and resource scheduling

- Multiple executions may be admitted concurrently when the Runner's current resource state and each Task's resource profile permit.
- Resource admission MUST account for CPU capacity/utilization, memory capacity/pressure, and free space on the actual Workspace volume.
- Reservations MUST be atomic and associated with the dispatch operation and Run+Generation before the business Run is claimed.
- Unknown, stale, invalid, duplicate, or out-of-order resource telemetry blocks NEW admissions; it MUST NOT terminate or invalidate already-running work.
- An uncertain Claim outcome retains its reservation and retries/reconciles using the same idempotency identity. A reservation is released only after a definitive rejection or safe terminal/termination handling.
- Capacity limits and thresholds are configuration/calibration outcomes, not invented fixed constants in this decision. Until calibrated, conservative admission is required.
- No preemption or automatic termination of active executions is introduced by this decision.

## 3. Workspace isolation and lifecycle

The accepted DEV-DECISION-PACKAGE-006 lifecycle rules remain in force:
- Each Run Attempt gets an independently identified Worktree and unique branch per attempt.
- Multi-repository execution is an aggregate container of independently identified child Worktrees.
- Different Tasks or Attempts MUST NOT share a writable Worktree or writable execution directory.
- Same-Task continuation remains an explicit handoff/new Run with a new Worktree identity; it is not implicit directory reuse.
- Dirty, untracked, ignored, unpushed, or uncertain work is preserved for human resolution; it is never silently discarded.
- Disk pressure may throttle new admissions and raise alerts; it does not authorize deletion.
- Cleanup remains subject to AI-PM authorization and Runner's local safety checks. Parallel execution does not weaken cleanup gates.

## 4. Superseded wording and reconciliation

The following older wording is superseded wherever it states or implies one active execution slot per Computer:
- DEV-PLAN-010 and the 2026-12-14 Idevance 0.5 Cross-Repository Execution Baseline.
- Repository and Task Workspace Lifecycle Design V1 §1 item 7.
- SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001 §2 item 10 and W3.
- SEM-RUNNER-LINUX-IMPLEMENTATION-TASK-001 §2 item 10.
- Any Windows/Linux Runner README, AGENTS guidance, implementation contract, test, or acceptance text that hard-codes a single active execution slot per Computer.

The single-active-execution-instance-per-Task default remains unchanged unless separately decided. This decision concerns concurrency across independent Tasks/Run Attempts on one Computer; it does not authorize two concurrent executions to write the same Task Attempt or Workspace.

AI-PM ADR-SEM-26 already establishes resource-aware same-Computer concurrent Run admission. This decision reaffirms that direction as the selected V1 behavior and requires its resource reservation model to be reconciled with the current HTTP data-channel protocol and Runner implementation tasks. It does not claim that the implementation or acceptance tests have passed.

## 5. Required design and acceptance work

1. Update the canonical Workspace Lifecycle Design and DEV-PLAN-010.
2. Reconcile the SEM resource report and atomic reservation contract with the current HTTP V1 protocol; do not assume the older WSS transport remains valid.
3. Update Windows and Linux Runner task contracts to support multiple independently supervised executions and concurrent durable journal entries.
4. Define admission fairness, resource-profile defaults, configurable thresholds, reservation expiry/reconciliation, and per-Workspace disk accounting.
5. Add tests for simultaneous independent deliveries, atomic reservation races, resource exhaustion/queueing, telemetry staleness, process crash/restart, journal replay, isolation, and no cross-Workspace mutation.
6. Publish a platform capability matrix. Windows and Linux support must be evidenced independently; a design statement is not implementation evidence.

## 6. Explicit non-authorization

This decision does NOT authorize:
- source-code changes or database migrations;
- protocol freeze or schema changes;
- automatic preemption/termination;
- cross-Task shared writable directories;
- automatic cleanup or data deletion;
- PR merge, release, deployment, or production/host operations.

Those actions require their existing task-specific authorization and acceptance gates.
