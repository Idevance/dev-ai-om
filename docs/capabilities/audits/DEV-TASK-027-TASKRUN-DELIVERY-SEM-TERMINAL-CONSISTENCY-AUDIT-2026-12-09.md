# DEV-TASK-027 — TaskRun / Delivery / SEM Terminal Consistency Audit

- Date: 2026-12-09
- Task: DEV-TASK-027 (read-only source audit)
- Source repository: `Idevance/ai-pm`
- Exact source baseline: `1e85c77d75cf145838f1068f3c1850fe07261f3d` (`master`, confirmed as current default-branch HEAD during this tranche)
- Scope: Delivery Run successful termination, delivery submission, D5 review transition, SEM status synchronization, Run event/outbox completion and SEM release eligibility
- Method: static source inspection and bounded code-search across the named producer/consumer paths; no runtime test or fault injection in this tranche
- Changes: documentation only in `Idevance/dev-ai-om`; no AI-PM/SEM source, schema, runtime, database, PR, release or deployment changes

## 1. Executive summary

This tranche found a significant gap in the current SEM-integrated Delivery Run lifecycle:

**No production writer was found that moves a successful `run_kind='delivery'` Run to `succeeded` after its delivery has been accepted.**

The source paths inspected show:
- SEM synchronization can move a Delivery Run to `claimed`, `running`, or `failed`, but has no successful terminal action.
- `submit_delivery_with` persists commit facts, integration status, Task `submitted`, audit and `DeliverySubmitted` in one transaction, but does not terminalize the Delivery Run.
- MCP `submit_result_with` only calls `submit_delivery_with` and serializes its result; it does not perform a follow-up Run transition.
- Current `run_executor.rs` contains cancellation/termination handling and `RunCompleted` emission, but no `finish_run` implementation.
- D5 review changes the Task to `changes_requested` or `completed`; the inspected review decision path does not terminalize the associated Delivery Run.
- The only current production `RunStatus::Succeeded` writer found is for `run_kind='review'` in `review/worker.rs`.

If no other success writer exists outside the inspected source tree, a successfully delivered Delivery Run can remain active. The active-Run uniqueness rule then blocks creation of a replacement Delivery Run for that Task; the terminal SEM release sweep also cannot select the still-active Run. This is a P1 business-lifecycle candidate, not merely an observability issue.

A second, narrower gap remains: SEM `sync_round` transitions do not write the corresponding Run lifecycle events. In particular, the SEM failure branch writes failure evidence and audit but not `run_finished` or the `RunCompleted` outbox event that the ordinary termination path emits.

## 2. Positive controls — delivery submission itself is atomic

The successful D4 submission path is materially sound within its own boundary:

1. `submit_delivery_with` starts one transaction.
2. It performs idempotency recognition before lease fencing.
3. It validates the Task repository contract and Run baseline, then verifies Git facts.
4. `persist_accepted` inserts per-repository commit rows and writes Run-level `integration_status` and request fingerprint.
5. It advances Task to `submitted` through the guarded Task transition path.
6. It writes `delivery.submitted` audit.
7. It appends `DeliverySubmitted` to Outbox in the same transaction.
8. The caller commits that transaction and returns `Accepted`.

This means the identified gap is not that delivery rows and the D5 trigger can be partially committed. It is the missing subsequent Delivery Run terminal transition and its SEM release/event consequences.

## 3. Findings

### DLV-SEM-01 — Successful Delivery Run has no production terminal-success writer

**Priority: P1 candidate**  
**Evidence confidence: high for the inspected current source; runtime reproduction not performed.**

Evidence:
- `crates/pm-application/src/run_dispatch/sem_dispatch.rs`: `SemSyncAction` contains only `NoOp`, `MarkClaimed`, `MarkRunning`, and `MarkFailed`. `classify_sem_state` maps Bound/Delivering/Starting to claimed, Running to running, DeliveryFailed/StartFailed/Released to failed. There is no successful terminal action.
- `crates/pm-application/src/delivery/mod.rs::persist_accepted`: writes commit facts, `integration_status`, Task `submitted`, audit and `DeliverySubmitted`; its Run update only sets `integration_status` and `request_fingerprint`, not `status='succeeded'` or `outcome='succeeded'`.
- `crates/pm-mcp/src/tools.rs::submit_result_with`: calls `submit_delivery_with`, then returns the accepted/rejected JSON result. No Run completion call follows.
- `crates/pm-application/src/run_executor.rs`: current file is 290 lines and exposes `cancel_run`, `record_termination` and `emit_run_completed`; it contains no `finish_run` function. The old local process-exit implementation is explicitly described as removed after the SEM channel switch.
- `crates/pm-application/src/review/decide.rs`: advances the Task to `changes_requested` or `completed`; it contains no Delivery Run update.
- `crates/pm-application/src/review/worker.rs`: the `RunStatus::Succeeded` transition and `status='succeeded'` update are explicitly scoped to `run_kind='review'`.
- `crates/pm-application/tests/review.rs::c99_c131_active_review_does_not_block_delivery_and_is_unique_per_task`: the test manually updates the Delivery Run to `succeeded` before creating a Reviewer Run. This is test setup, not a production success writer, and demonstrates that the test bypasses the missing production transition.

Impact if confirmed:
- A successful Delivery Run can remain in `queued/claimed/running` rather than leaving the active set.
- The partial unique active-Run index can reject a later Delivery Run for the same Task. This is especially material after D5 returns `changes_requested` and the Task is made ready for another execution attempt.
- `release_terminal_round` scans only terminal SEM Runs (`cancelled/failed/timed_out/succeeded`); an active Run is not eligible for terminal release compensation.
- Run success metrics and terminal event/notification projections undercount successful delivery executions.

Required independent verification:
1. Trace every production writer of `delivery.task_run.status/outcome` at the pinned baseline, not just the named modules; establish whether any path can terminalize a successful Delivery Run.
2. With a disposable PostgreSQL database, create a SEM-backed Delivery Run, submit a valid delivery, and inspect the Run status/outcome, active-run index eligibility, Run event ledger and Outbox.
3. Drive the Task through D5 `changes_requested`, make it eligible for another execution, and verify whether a new Delivery Run can be created without manually changing the old Run.
4. Verify whether SEM release is requested after a successful execution and whether the release sweep can discover the Run.
5. Determine the authoritative success moment: accepted delivery submission, confirmed Runner/Harness process exit, or another explicit Platform-owned business event. Do not infer this timing from the old local-process implementation.

### DLV-SEM-02 — SEM synchronization bypasses Run lifecycle event and terminal notification writes

**Priority: P2 candidate**  
**Evidence confidence: high for the inspected branches; no runtime event assertion executed.**

Evidence:
- `crates/pm-application/src/run_events.rs` defines the eight-event ledger, including `run_claimed`, `run_started`, `run_stage_changed`, and `run_finished`; it describes itself as the sole write entry point.
- SEM submission writes one `run_stage_changed` event with dedupe tag `sem_submitted`.
- `apply_sem_sync_action::MarkClaimed` and `MarkRunning` update Run state and write audit, but do not call `record_run_event`.
- `apply_sem_sync_action::MarkFailed` writes terminal Run state, `task_run_failure`, and audit in one transaction, but does not call `record_run_event(RUN_FINISHED)` or append `RunCompleted`.
- The ordinary `run_executor::record_termination` path does write `RUN_FINISHED` and calls `emit_run_completed` in the same terminal transaction.
- Existing SEM dispatch tests verify state mapping and release compensation, but do not assert the equivalent SEM-synchronized `run_claimed`, `run_started`, and `run_finished` event sequence.

Impact:
- SEM-backed Run timelines differ from the documented Run event contract.
- A SEM failure can be visible in the Run row, failure table and audit log while absent from the dedicated event timeline and `RunCompleted` notification stream.
- This is primarily traceability/monitoring incompleteness; it does not alone prove the status update failed.

Required independent verification:
1. Reproduce Bound → Running → DeliveryFailed using a deterministic SEM port and inspect all Run event, audit, failure and Outbox rows.
2. Compare the resulting event timeline with an equivalent Platform termination path.
3. Confirm whether the event contract intentionally excludes SEM-originated transitions. If so, update the contract and consumers explicitly rather than leaving the two paths inconsistent.

## 4. Related previously recorded finding — uncertain SEM reservation cancellation

The earlier [SEM Reservation Cancellation and Run Event Coverage Audit](DEV-TASK-027-SEM-RESERVATION-CANCELLATION-AND-EVENT-COVERAGE-AUDIT-2026-12-09.md) remains in scope:
- `queued + sem_request_id IS NOT NULL + executor_kind IS NULL` is protected from competing Model A/B claims but is not cancellable through the current `cancel_run` predicate.
- The terminal release sweep only selects `executor_kind='sem'` Runs.
- No remote orphan is claimed without runtime evidence.

This report does not duplicate that finding or reopen the already-fixed DEV-TASK-016 claim race.

## 5. Source evidence index

| Source | Relevant evidence |
|---|---|
| `crates/pm-application/src/run_dispatch/sem_dispatch.rs` | SEM state classification and sync actions; no success action; failure branch omits Run event and RunCompleted |
| `crates/pm-application/src/delivery/mod.rs` | D4 accepted submission transaction and `persist_accepted` |
| `crates/pm-mcp/src/tools.rs` | `submit_result_with` ends after `submit_delivery_with` result serialization |
| `crates/pm-application/src/run_executor.rs` | current termination path, `RUN_FINISHED`, `emit_run_completed`; no `finish_run` |
| `crates/pm-application/src/review/decide.rs` | D5 Task state transitions without Delivery Run terminalization |
| `crates/pm-application/src/review/worker.rs` | success terminalization scoped to Reviewer Run |
| `crates/pm-application/src/run_events.rs` | eight-event Run ledger and its single write entry point |
| `crates/pm-application/tests/review.rs` | test manually terminalizes Delivery Run before creating Reviewer Run |
| `docs/tasks/ai-pm-t061-outbox-events-v1.md` | historical contract still names `run_executor::finish_run` as the natural-exit terminal writer; this no longer matches current source |

## 6. Limitations and disposition

- Static source inspection only. No PostgreSQL runtime reproduction, fault injection, CI rerun or real SEM/Runner execution was performed.
- The exact source baseline is the current `Idevance/ai-pm` default branch HEAD observed during this tranche.
- The source confirms SEM Platform API integration exists; this report does not classify SEM as unimplemented.
- The absence finding should be independently checked against all production writers before implementation planning.
- No implementation fix, migration, PR, merge, release or deployment is authorized by this report.

DEV-TASK-027 remains **In Progress**.


## 7. Owner-confirmed architecture clarification (2026-12-09)

The Owner clarified the responsibility chain: **SEM manages Runner; Runner starts/supervises Harness; Harness obtains Task/context and submits results through MCP; MCP decides whether the result submission is accepted under the AI-PM Delivery contract.** AI-PM persists the accepted Delivery facts and governs Task/review/human acceptance.

See the canonical [Execution Boundary: SEM, Runner, Harness and MCP](../../cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md).

This changes the interpretation and review target of the findings:

- **DLV-SEM-01 remains a source-level candidate, but its owner attribution is corrected.** The absence of a successful Delivery Run terminal writer in the inspected code must be checked at the MCP accepted-submission → AI-PM Delivery/Run persistence boundary. It is not a requirement for SEM to decide or write Delivery success.
- **DLV-SEM-02 is not automatically a defect.** Independent review must establish which SEM/Runner execution lifecycle events are contractually required in AI-PM's Run event ledger and which belong to SEM/Runner telemetry. SEM state synchronization must not be conflated with AI-PM business completion.
- Harness process exit, MCP-accepted result submission and AI-PM review/human acceptance are distinct events. MCP acceptance does not imply human acceptance.
- The independent reviewer must inspect the actual MCP tool path and the AI-PM service transaction it invokes, then verify Run terminalization, event/outbox consequences and retry behavior against this boundary.

This is an Owner-confirmed architecture clarification, not runtime reproduction. No implementation, migration, PR merge, release or deployment is authorized.
