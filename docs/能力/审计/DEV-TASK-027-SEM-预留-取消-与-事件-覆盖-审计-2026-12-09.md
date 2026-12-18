# DEV-TASK-027 — SEM Reservation Cancellation and Run Event Coverage Audit

- Date: 2026-12-09
- Task: DEV-TASK-027 (read-only source audit)
- Source repository: `Idevance/ai-pm`
- Pinned source baseline: `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Scope: SEM submit reservation lifecycle, cancellation/release compensation, and TaskRun event-ledger coverage
- Changes: documentation only; no AI-PM source, schema, runtime, or deployment changes

## 1. Executive summary

This tranche distinguishes one already-remediated race from a separate remaining lifecycle gap:

1. **SEM submit / Model A-B claim race — fixed in the pinned baseline.** DEV-TASK-016's PR #42 merged as `cfb75f644133ad30f137cf4ea00bd1893d0e25b1`. A commit comparison confirms this merge commit is an ancestor of pinned baseline `1e85c77d`. The pinned `run_dispatch/claim.rs` contains all four `sem_request_id IS NULL` fences. DEV-TASK-016's report records local PostgreSQL validation: `sem_dispatch` 6/6 and `run_dispatch` 33/33, plus a negative control with the fences removed. GitHub Actions PostgreSQL shards were skipped due to the pre-existing CI dependency/infrastructure failure; no CI pass is claimed. Do not reopen the original claim race as an outstanding defect.

2. **Cancellation of an uncertain SEM reservation — unresolved candidate.** The submit path persists `sem_request_id` and commits before the network request. On a transport error it deliberately retains the idempotency reservation because remote acceptance may be ambiguous. However, `run_executor::cancel_run` only considers a queued Run cancellable when `executor_kind='sem'`; it does not treat a queued Run with a non-null `sem_request_id` and null `executor_kind` as cancellable. The REST cancellation handler delegates to this function and returns 409 when it returns false. The terminal release sweep also scans only `executor_kind='sem'` Runs. Consequently, a request whose remote outcome is ambiguous can remain reserved but cannot be cancelled through the Run cancellation endpoint; if SEM accepted but the response was lost, the local row may never become SEM-owned and the release sweep will not discover it. This is a static lifecycle finding; no external SEM orphan was reproduced.

3. **SEM status synchronization is missing from the Run event ledger.** `sync_round` advances Run status for SEM states (Bound → claimed, Running → running, terminal failures → failed) and writes audit rows, but the inspected SEM synchronization branches do not call `record_run_event`. The SEM submit path writes only `run_stage_changed/sem_submitted`. Existing `sem_dispatch` integration coverage asserts status transitions and release compensation but does not assert `run_claimed`, `run_started`, or `run_finished` events for SEM synchronization. This creates an observability gap against the eight-event Run timeline contract; it does not by itself invalidate the Run status.

## 2. Evidence

| Concern | Source evidence | Assessment |
|---|---|---|
| Prior claim race remediation | PR #42 merged at `cfb75f6`; pinned baseline descends from merge; pinned `claim.rs` has four `sem_request_id IS NULL` predicates | Closed at pinned baseline |
| Reservation before remote submit | `run_dispatch/sem_dispatch.rs::prepare_and_submit`: persists request id in transaction, commits, then calls `submit_execution`; errors retain the id for retry | Intended idempotency reservation |
| Cancellation predicate | `run_executor.rs::cancel_run`: reads status/executor_kind/session; permits `claimed/running` or `queued && executor_kind == sem`; does not read `sem_request_id` | Queued reserved-but-unconfirmed Run is not cancellable through this path |
| REST result | `apps/pm-api/src/project_lifecycle.rs::cancel_run_handler` maps `Ok(false)` to HTTP 409 `NOT_CANCELLABLE` | User-visible cancellation failure |
| Release compensation | `run_dispatch/sem_dispatch.rs::release_terminal_round` selects terminal Runs only when `executor_kind='sem'` and `sem_released_at IS NULL` | Ambiguous accepted request with no SEM marker is not swept |
| Existing cancellation test | `sem_dispatch.rs::cancel_run_cancels_queued_sem_run_and_sweep_sends_unbound_release` first completes SEM submit, then cancels queued + SEM-owned Run | Does not cover cancellation during blocked submit or after ambiguous submit error |
| SEM event writes | `sem_dispatch.rs`: event write exists for `sem_submitted`; `apply_sem_sync_action` writes audit rows but no Run events | SEM claim/start/failure timeline entries absent |
| Event contract | `run_events.rs`, migration `0013_task_run_event.sql`, S05 monitoring report define eight event types; tests cover claim/progress/cancel paths | SEM sync path not covered by equivalent event assertions |

## 3. Lifecycle interpretation

The key distinction is between:
- `sem_request_id IS NULL`: no SEM reservation exists; another executor may claim the Run.
- `sem_request_id IS NOT NULL AND executor_kind IS NULL`: request is reserved, but SEM acceptance is not yet durably recorded. This includes both an in-flight submit and an ambiguous transport failure.
- `executor_kind='sem'`: SEM ownership is durably recorded; sync and terminal release sweep can manage the Run.

DEV-TASK-016 correctly protects the second state from competing Model A/B claims. The remaining issue is that cancellation and release compensation do not consistently recognize that same intermediate state.

## 4. Recommended follow-up boundary

Do not duplicate DEV-TASK-016 or reopen its already-merged claim-fence fix. Create a separate bounded follow-up only if implementation is authorized, with acceptance criteria covering:

1. Deterministic cancellation while `submit_execution` is blocked after reservation commit.
2. Cancellation after a simulated ambiguous submit failure while the request id remains reserved.
3. Correct reconciliation/release behavior if SEM accepted but the response was lost.
4. Preservation of the same idempotency key and no competing Model A/B claim.
5. Run event assertions for SEM Bound/Running/terminal transitions, or an explicit documented decision that audit rows alone are the intended monitoring surface.

No production fix is authorized by this audit. The cancellation/release gap should be prioritized as a business-lifecycle issue; the event-ledger gap is a monitoring/traceability issue.

## 5. Limitations

- Static source inspection at the pinned baseline; no runtime reproduction of the ambiguous external-acceptance scenario.
- DEV-TASK-016's local PostgreSQL validation is cited from its existing report, not rerun in this tranche.
- No claim is made that SEM currently has a live orphaned execution.
- This report is one bounded TaskRun lifecycle tranche, not full TaskRun or all-domain closure.
