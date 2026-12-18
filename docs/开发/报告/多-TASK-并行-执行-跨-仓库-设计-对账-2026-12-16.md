# Multi-Task Parallel Execution — Cross-Repository Design Reconciliation

- Date: 2026-12-16
- Governing decision: [DEV-DECISION-008](../decisions/DEV-DECISION-008-multi-task-parallel-execution.md)
- Status: **Owner-accepted design direction; reconciliation and implementation evidence pending**
- Scope: design impact register for AI-PM, SEM, Windows Runner, Linux Runner, and Workspace lifecycle.
- This addendum is documentation only. It does not freeze a wire contract or authorize source changes.

## 1. Canonical behavior

A single Computer may run multiple independent Task executions concurrently. Each Run Attempt has an independent execution Workspace, per-repository Git Worktree/branch, Harness Session, process-containment identity, and durable journal. Runner Supervisor supervises all local executions and enforces admission. SEM performs resource-aware scheduling and atomic reservations. AI-PM remains business authority.

## 2. Supersession map

| Existing document/contract | Required disposition |
|---|---|
| DEV-DECISION-PACKAGE-006 | Retain all lifecycle/cleanup decisions; only its former one-slot assumption is superseded by DEV-DECISION-008. |
| REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1 §1 item 7 | Replace one-slot statement with multi-execution admission and per-Run isolation. |
| DEV-PLAN-010 §2 and §5 | Replace one-slot-per-Computer assumption; preserve one active execution per Task default and one Worktree per Run. |
| 2026-12-14 Cross-Repository Execution Baseline | Mark one-slot statement superseded; update capacity target only after resource-profile assumptions are documented. |
| Windows Runner implementation task §2/W3 | Remove single-slot restriction; require multi-execution supervisor, independent process trees, per-delivery journal and resource admission. |
| Linux Runner implementation task §2/L3 | Same behavioral contract; validate cgroup/process containment per execution and independent journal recovery. |
| AI-PM ADR-SEM-26 | Reaffirm resource-aware concurrent admission, but reconcile its historical WSS telemetry transport with the ratified HTTP POST/JSON + long-poll V1 transport. |
| SEM resource report/reservation contracts | Define exact HTTP V1 representation and atomic reservation lifecycle before protocol freeze. |

## 3. Required execution model

- One Runner Computer identity may own multiple active Run+Generation reservations.
- A reservation is unique per dispatch operation and Run+Generation; no double reservation or double claim.
- Each active execution maps to exactly one execution Workspace and one Harness Session.
- Multiple sessions may share a Harness runtime/server only if the Harness provider's concurrency behavior is verified; Session identity and writable Workspace remain isolated. Runtime sharing is not assumed.
- Resource usage is aggregated at Computer level and attributable to each execution where the platform can measure it.
- Release/termination of one execution must not release another execution's reservation or process containment.
- A process exit or uncertain state is scoped to its own execution identity; ambiguity quarantines that execution, not unrelated healthy executions.
- A computer reboot or supervisor restart reconciles every execution independently and never blindly respawns a duplicate.

## 4. Admission rules

Resource dimensions: CPU logical capacity/utilization, memory total/available/pressure, free bytes on the actual Workspace volume, plus a Task resource profile including CPU budget, peak memory budget, and expected Workspace growth.

Unknown or stale metrics block new admission. Resource pressure may queue/reject new work; it must not kill active work. Reservations are acquired atomically before AI-PM Claim. An ambiguous Claim retains the reservation and uses the same idempotency key for recovery. Reservations release only on definitive rejection or safe terminal handling.

No fixed parallelism number is selected here. Thresholds and profile defaults require evidence and calibration. Conservative defaults must avoid treating unknown resource requirements as zero-cost.

## 5. Required acceptance evidence

- Two or more independent Tasks admitted on one Computer without shared writable paths.
- Concurrent dispatch race proves atomic capacity reservation and exactly-once Claim behavior.
- CPU/memory/disk exhaustion queues or rejects new work without disturbing active executions.
- Stale/out-of-order telemetry blocks only new admissions.
- Crash/restart reconciles every execution journal independently; no duplicate Harness launch.
- One execution's failure, termination, release, or cleanup cannot affect another execution.
- Windows and Linux evidence is reported separately; no platform parity is inferred.
- Multi-repository Tasks retain independent child Worktree identity and cleanup eligibility.

## 6. Open design items (not silently decided)

1. Resource profile schema/version and conservative defaults.
2. Threshold calibration and admission fairness/starvation policy.
3. HTTP V1 resource telemetry and reservation message/schema alignment with SEM provider.
4. Per-execution process containment and Harness session concurrency evidence on each OS.
5. Reservation lease/reconciliation behavior across SEM restart and Runner offline periods.
6. Whether multiple sessions can safely share one Harness runtime/server for each supported Harness/version.

Until these are closed and reviewed, multi-Task parallelism is an accepted architecture direction, not proof that any Runner currently supports it.
