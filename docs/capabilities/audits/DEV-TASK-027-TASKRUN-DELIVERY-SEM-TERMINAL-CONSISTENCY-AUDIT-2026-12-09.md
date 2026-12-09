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


## 8. MCP accepted-submission → Delivery Run terminalization (2026-12-09 follow-up)

**Disposition: static source finding strengthened; runtime reproduction NOT VERIFIED.** This follow-up applies the Owner-confirmed architecture boundary: MCP decides whether a Harness result is accepted under the AI-PM Delivery contract. SEM is not the Delivery-success authority.

### Evidence chain

1. **MCP acceptance is explicit.** `pm_submit_result` delegates to `delivery::submit_delivery_with` and returns `outcome: "accepted"` or `"rejected"`. On `Accepted`, the MCP tool only serializes the accepted manifest; it performs no additional Run terminalization or SEM release.
2. **D4 persists Delivery acceptance but leaves Run active.** `delivery::persist_accepted` inserts `task_repository_commit` rows, updates only `integration_status` and `request_fingerprint` on the Run, transitions Task to `submitted`, writes `delivery.submitted` audit and appends `DeliverySubmitted` Outbox in the same transaction. It does not set Run `status/outcome` to `succeeded`, set `finished_at`, or request SEM release.
3. **Current Run executor has no successful terminal writer.** `run_executor.rs` explicitly says the local-process execution half was removed during SEM channel migration. The remaining `record_termination` path handles cancellation/timeout/failure and emits `RunCompleted`; no success counterpart exists in the inspected module.
4. **SEM synchronization has no success action.** `SemSyncAction` contains only `NoOp`, `MarkClaimed`, `MarkRunning`, and `MarkFailed`. The classifier maps Bound/Delivering/Starting to claimed, Running to running, and DeliveryFailed/StartFailed/Released to failed. No SEM state maps to successful Delivery completion.
5. **D5 does not close the Delivery Run.** `advance_after_review` transitions the Task to `changes_requested` or `completed`; it does not terminalize the associated Delivery Run. Reviewer Run success is a separate `run_kind='review'` path.
6. **The tests expose the active-run consequence.** In `review.rs::c99_c131_active_review_does_not_block_delivery_and_is_unique_per_task`, the fixture's Delivery Run is manually changed to `status='succeeded', outcome='succeeded'` before a second Delivery Run is inserted; the comment explicitly says the first Run must be terminal or it itself blocks the new row. Conversely, C111 asserts that a Review Run failure does not mutate its Delivery Run, but its fixture leaves that Delivery Run `running` / `outcome=NULL`. These are test setup/expectations, not proof of production success handling.

### Finding DLV-SEM-01 — refined

**P1 candidate: accepted MCP Delivery submission has no observed production path that terminalizes its Delivery Run successfully.**

The issue is not that SEM fails to decide success. The missing transition is at the **MCP accepted result → AI-PM Delivery/Run persistence** boundary. Given the Owner-confirmed contract, an MCP-accepted result is the accepted Delivery submission fact; AI-PM should persist the corresponding Run completion and release consequences without waiting for SEM to infer business acceptance. Human review remains a later, separate decision and must not be conflated with Run success.

Potential business consequences supported by static structure:
- The Delivery Run can remain in an active status after MCP has returned `accepted`.
- The active Delivery Run uniqueness guard can prevent creation of the next Delivery Run after D5 returns `changes_requested`, unless some other explicit transition closes the previous Run.
- The normal failure judge only handles failed/timed_out Delivery Runs; an accepted-but-still-running Run is not a normal retry candidate.
- The terminal SEM release sweep only scans terminal Runs, so the accepted-but-still-active Run is not discovered by that compensation path.

These consequences are static deductions from the inspected paths and index/sweep predicates. No live stuck Run, failed retry or SEM resource leak is claimed without runtime reproduction.

### Required independent verification

1. Execute the real MCP `pm_submit_result` path against disposable PostgreSQL with a deterministic SEM port. Immediately after MCP returns `accepted`, inspect Delivery Run `status/outcome/finished_at`, lease fields, Run events, audit, Outbox and `sem_released_at`.
2. Confirm the accepted-submission transaction either terminalizes the Delivery Run successfully or emits a durable follow-up that does so exactly once. Verify transaction rollback cannot leave Task submitted while Run completion is lost.
3. After D5 `changes_requested`, exercise the real Task rework path and attempt to create/dispatch the next Delivery Run. Verify the previous accepted Run is historical and does not block the new attempt.
4. Verify SEM release is requested only after AI-PM has committed the accepted-submission/Run terminal facts; test transient release failure and `release_terminal_round` recovery.
5. Submit the same accepted request again (same idempotency fingerprint) and verify no duplicate Run completion, event, release or delivery side effect.
6. Preserve the invariant that Reviewer Run failure/retry never mutates or retries the Delivery Run.
7. Report static source facts and disposable-database results separately. No source fix, migration, PR, merge, release or deployment is authorized.

### DLV-SEM-02 review scope refinement

SEM Bound/Running are execution telemetry and need not automatically become AI-PM business events. Independently establish the minimal AI-PM Run timeline required for diagnosis and recovery, and verify that accepted MCP submission and any AI-PM terminal transition have durable event/audit records. Do not require SEM to write AI-PM `RunCompleted` business events.


### Rework path confirmation

The Project source also confirms the relevant rework path is real, not hypothetical:

- `pm-domain::task_transition::allowed_edges` explicitly permits `ChangesRequested → Ready`.
- The `TaskReadyHandler` creates a new queued Delivery Run only after checking for an existing active Delivery Run (`queued/claimed/running`); if one exists, it consumes the event without creating a new Run.
- The active Run predicate is intentionally limited to Delivery Runs and matches the partial unique index.

Therefore, if MCP acceptance leaves the prior Delivery Run in `running`, a later `changes_requested → ready` transition can emit/consume TaskReady while the handler sees the old active Delivery Run and skips creating the next attempt. This is a statically derived lifecycle blockage. The exact event production/consumption and resulting database state still require disposable-PostgreSQL reproduction.


## 9. SEM terminal failure → Failure Judge interaction

**Disposition: P1 candidate; static source evidence only, runtime reproduction NOT VERIFIED.**

### Finding DLV-SEM-03 — pre-existing SEM failure row causes the Failure Judge to skip retry processing

Evidence chain:

1. In `run_dispatch/sem_dispatch.rs::classify_sem_state`, SEM `DeliveryFailed` and `StartFailed` map to `MarkFailed(..., false)`; externally `Released` maps to `MarkFailed(..., true)`.
2. `apply_sem_sync_action::MarkFailed` transitions the Delivery Run to `failed`, sets `outcome='failed'` and `finished_at`, then inserts `delivery.task_run_failure` with `category='infrastructure'` and **`retryable=true`**. It writes audit but does not create a replacement Delivery Run or transition the Task.
3. `review/failure.rs::judge_delivery_failures` selects failed/timed_out Delivery Runs whose Task remains `running`. After claiming a candidate, it checks whether a `task_run_failure` row already exists; if so, it commits and `continue`s, based on the assumption that the row proves the Run was already judged.
4. Therefore the SEM failure row is present before the Failure Judge sees the Run, and the judge skips the retry/exhaustion logic despite the row being marked retryable. No replacement Run or Task failure transition is produced by the inspected SEM path.

**Likely consequence:** a SEM `DeliveryFailed` / `StartFailed` can leave Task `running` with a terminal failed Delivery Run and a retryable failure record, but without a new attempt. This is a business lifecycle gap, not a Runner security issue.

The terminal SEM release sweep may still release the failed execution because the Run is terminal; release does not itself schedule a replacement Run. Do not conflate successful resource release with successful retry recovery.

### Required independent verification

1. Use a deterministic SEM port to drive a Delivery Run through `Bound → Running → DeliveryFailed` and separately `StartFailed`.
2. Inspect Run terminal state, failure row (`retryable=true`), Task status/counters, attempt count and SEM release fields.
3. Run `judge_delivery_failures` after the SEM sync and verify whether it skips the existing failure row without creating a new Delivery Run or transitioning Task.
4. Compare with a failed Delivery Run that has no pre-existing `task_run_failure` row; verify the ordinary judge retry path and exhaustion behavior.
5. Verify whether any other production worker owns SEM failure retry processing. If none, report DLV-SEM-03 as FAIL after runtime reproduction.
6. Keep the immutable failure evidence; do not propose deleting or rewriting it as a shortcut. No implementation change is authorized by this audit.


**Rescan nuance:** the judge's pre-check conditional UPDATE advances `finished_at` to `now()` before it sees the existing failure row. Because the candidate query uses a five-second age threshold, the same Run can become eligible again after that delay and be skipped again. This is not a one-time permanent dequeue; it is repeated no-op judging/scan churn without retry progress.

## MCP actor attribution evidence boundary (DEV-TASK-038 related work)

DEV-TASK-038-SECURITY-05 reports a branch-level change at `d8f5c474f506e845737ef4f3dc9a1fc2da26fc4b` (PR #55, unmerged at report time): MCP now distinguishes interactive-human requests from client-credential/CPK requests for protected confirm/veto operations, while ordinary proposal/document submission remains available to machine callers. The report also states that CPK principal resolution can identify the credential owner, but does not make the request an interactive human action; caller-supplied actor fields are ignored as identity evidence.

This is relevant to Delivery actor attribution but does not answer it. The DEV-TASK-027 audit must still inspect the pinned baseline's accepted MCP Delivery submission path and determine which actor is persisted, whether channel provenance survives beyond request context, and whether submission is cleanly separated from review/human acceptance. Do not treat DEV-TASK-038's branch tests as tests of the pinned baseline, and do not infer that the unmerged branch behavior is available in production.

## Delivery actor attribution — pinned-baseline static trace

**Baseline:** `Idevance/ai-pm@1e85c77d75cf145838f1068f3c1850fe07261f3d`.

The source trace establishes the following:

1. In `apps/pm-api/src/auth.rs`, a valid CPK request is represented as a `HumanActor` with `principal_id = owner_principal_id`, `identity_id = None`, `client = "cpk"`, and `auth_mode = "client_credential"`. The server also injects a `ClientChannel` and validated `DeviceClaim` for the device.
2. `pm-mcp/src/caller.rs::authorize` checks Project membership using the caller principal, but sets `AuditActor.principal_id` to the Project executor principal (`dev_agent`). It copies the caller's `identity_id`, `client`, `auth_mode` and claimed device ID. The `ClientChannel` itself is not copied into `AuditActor`.
3. `pm-mcp/src/tools.rs::submit_result_with` passes this actor into `SubmitResultRequest.caller`.
4. `pm-application/src/delivery/mod.rs::persist_accepted` calls `audit_delivery` in the same transaction as commit rows, Run integration facts, Task transition and DeliverySubmitted Outbox append. The rejected path also calls `audit_delivery`.
5. `audit_delivery` persists `actor_id`, `actor_identity_id`, `actor_client`, `actor_auth_mode` and `claimed_device_id` in `governance.audit_log`.

**Conclusion (static):** CPK Delivery audit rows attribute the action to the Project's `dev_agent` execution principal, identify the machine channel through `client="cpk"` and `auth_mode="client_credential"`, and record the stable device ID. They do not directly persist the CPK owner's principal ID; `actor_identity_id` is NULL for CPK. Interactive requests retain the authenticated identity ID and auth mode alongside the same Project executor actor.

This is not an observed loss of all attribution: the machine channel and device are durably recorded. The unresolved semantic question is whether the Delivery audit contract requires the credential owner's principal to be historically durable, or whether executor principal + client/channel + device ID is the intended attribution model. Do not classify this as a defect until that contract is decided and independently reviewed. This is static source evidence, not runtime database evidence.

## Protected MCP decision-channel gap at the pinned baseline

A bounded static trace confirms that the pinned baseline's MCP protected-decision tools do not apply an interactive-channel gate:

- `confirm_document_proposal` and `veto_document_revision` perform `ensure_member` and pass `caller.human.principal_id` to the application service; they do not test `auth_mode` or `client_channel`.
- The CPK branch in `apps/pm-api/src/auth.rs` creates `HumanActor.principal_id` from the credential owner's principal and labels the channel `client_credential` (with no identity row).
- Therefore a CPK owned by a human can reach the service with that human principal. A downstream check that only requires `principal.kind='human'` cannot distinguish the CPK call from an interactive human request.

This matches the gap described in DEV-TASK-038-SECURITY-05. It is a static source finding, not a runtime reproduction. The branch-level fix reported by DEV-TASK-038 must not be treated as present in this pinned baseline while PR #55 remains unmerged. This finding concerns the protected decision-channel boundary; it does not imply ordinary MCP Delivery submission should be blocked for machine callers.

## Runtime reproduction specification — SEM failure / Failure Judge interaction

The source trace is now specific enough to define a deterministic regression test. At the pinned baseline:

- `sem_dispatch.rs::apply_sem_sync_action(MarkFailed)` transitions the Delivery Run to failed and inserts `task_run_failure(category='infrastructure', retryable=true)` with `ON CONFLICT DO NOTHING`.
- `review/failure.rs::judge_delivery_failures` selects failed/timed_out Delivery Runs whose Task remains running, advances `finished_at` by a conditional UPDATE, then treats **any existing** `task_run_failure` row as proof that the failure was already judged and skips retry/exhaustion processing.
- Consequently, the SEM-created infrastructure failure row is indistinguishable from a Failure-Judge-created row. The first eligible judge scan can skip the retry path; because the row remains and the Run remains failed while the Task remains running, the scan can revisit it after each five-second threshold. This is a concrete static control-flow conflict, not merely a missing event.

**Required disposable-PostgreSQL reproduction:**
1. Create a valid Project, Task in `running`, and Delivery Run in `failed` with `finished_at` older than five seconds; set a non-exhausted attempt count.
2. Insert the same failure evidence shape as SEM sync: `category='infrastructure'`, `retryable=true`, a SEM reason code, and the matching tenant/project/run IDs.
3. Invoke `judge_delivery_failures` once.
4. Observe whether the Task's consecutive failure count changes and whether a replacement Delivery Run with `attempt_no + 1` and `supersedes_run_id` is created.
5. Invoke the judge again after the scan threshold and observe whether it repeatedly claims/skips the same run without progress.
6. Control case: repeat with no pre-existing failure row; confirm the judge inserts evidence and creates a retry (or exhausts the Task at the configured threshold).
7. Verify no cross-Project fixture reuse and no shared/development database is touched.

**Expected business behavior:** an infrastructure failure reported by SEM must enter the same retry/exhaustion decision process as other retryable Delivery failures. The presence of the SEM observation row must not be mistaken for proof that the Failure Judge has already made its business decision. A fix, if confirmed, should distinguish infrastructure observation from judge disposition or make the SEM failure path explicitly invoke the shared retry decision; the independent reviewer should not prescribe a schema change before checking existing event/evidence contracts.

**Current status:** P1 candidate, static source trace confirmed; runtime reproduction and independent review pending. No source changes authorized.

## Runtime reproduction specification — accepted MCP Delivery terminalization

The owner-confirmed execution boundary distinguishes (1) Harness process exit, (2) MCP accepted/rejected result submission, and (3) AI-PM review/human acceptance. These are separate facts. Under that contract, an accepted Delivery submission is an execution result accepted by MCP and persisted by AI-PM; it should close the corresponding execution Run without implying that the Task has passed review or human acceptance.

**Required disposable-PostgreSQL integration scenario:**
1. Create a valid Project, Task, and active SEM-backed Delivery Run in `running` state with the corresponding `executor_kind='sem'` and SEM request identity.
2. Submit a valid result through the actual MCP `pm_submit_result` tool path, not by directly calling the application persistence helper.
3. Verify one atomic accepted outcome: Delivery repository-commit facts are persisted; Task transitions to `submitted`; `DeliverySubmitted` Outbox/audit facts are written; the matching Run reaches the documented successful terminal state with `finished_at` and terminal outcome recorded.
4. Verify the accepted result does **not** transition the Task to `completed`, create a human approval, or imply review acceptance.
5. Verify the SEM execution is released/compensated after the AI-PM Run reaches terminal state, including retry behavior if the first release request fails.
6. Run the rework path: reviewer requests changes; Task returns to Ready; a new Delivery Run can be created without the old accepted Run blocking the active-run uniqueness guard. Verify the old Run remains terminal and the new attempt links to it as appropriate.
7. Include an MCP rejected-submission control and document its intended Run/Task state separately; do not treat rejection as human review.

**Static source observation remains:** the pinned baseline's accepted persistence updates Run integration fields but does not set Run `status='succeeded'`, `outcome='succeeded'`, or `finished_at`; the SEM sync action set has no success action; terminal release compensation scans only terminal Runs. Runtime testing must establish the resulting persisted state and whether another supported writer closes it. If no such writer exists, classify the business lifecycle gap. The expected distinction is Run execution success vs Task review/human acceptance—not a conflation of the two.

Static trace confirmed; runtime reproduction and independent review pending. No source change authorized.
