# DEV-TASK-027-RUNTIME-02 — MCP Accepted Delivery / Run Terminalization Reproduction Report

- Report ID: `REPORT-DEV-TASK-027-RUNTIME-02-2026-12-09`
- Task: [DEV-TASK-027](../tasks/DEV-TASK-027-domain-object-audit.md) runtime follow-up (RUNTIME-02); status of the parent task remains **In Progress**
- Execution date: 2026-12-09
- Objective: on a pinned source baseline, drive the **real MCP `pm_submit_result` path** end-to-end and verify whether an accepted Delivery records delivery facts and terminalizes the corresponding Delivery Run, while the Task stays in the Review / Human Acceptance lifecycle. Reproduction and evidence collection only; **no source fixes were made or authorized**.
- Cognition context loaded: [cognition README](../../cognition/README.md), [loading policy](../../cognition/loading-policy.md) (KB / PC / ProjC domain indexes; no domain object was written).

## Verdict summary

| Scenario | Verdict |
|---|---|
| A — Accepted Delivery persistence + Run terminalization | **REPRODUCED** (facts persist atomically; the Delivery Run does **not** terminalize) |
| B — Idempotent duplicate submission | **REPRODUCED** (identical request = idempotent Accepted replay, zero duplicate rows; different fingerprint = 409 `submit_conflict`) |
| C — changes_requested → re-ready → next attempt | **REPRODUCED** (next attempt is **blocked by the stale active Run**; rework needs manual compensation and the rework loop has no TaskReady re-emission path) |
| D — Rejected submission control | **REPRODUCED** (clean business rejection, no accepted facts, audit distinguishable, Run stays retryable) |

Independent conclusion (§8): **DLV-SEM-01 is supported at runtime** — an MCP-accepted Delivery leaves the `run_kind='delivery'` Run in the active set indefinitely, with lease columns intact; this blocks the D5 rework / next-attempt cycle; SEM release convergence could not be exercised (no SEM service) and is reported **INCONCLUSIVE** with static cross-reference.

## 1. Method and boundaries observed

- Source baseline pinned exactly: `Idevance/ai-pm` `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`, detached `git worktree` at `C:\projects\tmp-ai-pm-027-runtime02`. `git rev-parse HEAD` verified equal before and after all runs; `git status` clean before and after. No Rust source, migration, schema or configuration file was created or modified in the checkout.
- Real processes, not test harnesses: the release binaries `pm-api.exe` (REST + embedded MCP server) and `ai-pm-worker.exe` (outbox dispatch, D5 review loop, D5 failure judge, SEM dispatch loop) were built from the pinned checkout and run against the disposable database. pm-api applied the baseline's 62 migrations itself at startup (`apps/pm-api/src/main.rs:28`) — the same migration path production uses.
- Real MCP path: JSON-RPC 2.0 `tools/call` over HTTP POST to pm-api's `/mcp` route (rmcp streamable HTTP, stateless JSON mode). Calls executed: `tools/list` (26 tools), `pm_claim_task`, `pm_report_progress`, `pm_submit_result`, `pm_get_run_context` (negative probe). Auth channel: `AI_PM_AUTH_MODE=off` (fixed `dev-off` human principal, `00000000-0000-0000-0000-0000000000ff`) — the documented local-development channel; the per-tool project-membership authorization (`authorize` → `require_project_member` + `resolve_project_executor`) executed for every call.
- Fixture/business paths: project (`POST /v1/pm/projects` bootstrap), repository registration (`POST /v1/pm/projects/{id}/repositories`, URL `ssh://git@127.0.0.1:2223/repo.git`), SSH key import + bind, repository verification (`POST /v1/pm/repositories/{id}/verify` — real `git ls-remote`, `status='verified'`, `head_commit_sha=35106c0e…`), task creation (`POST /v1/pm/tasks`), task↔repository binding (`POST /v1/pm/tasks/{id}/repositories`, `write_access=true`), mark-ready (`POST /v1/pm/projects/{id}/tasks/mark-ready` → `TaskReady` outbox event consumed by the real worker → queued delivery run), review decision (`POST /v1/pm/review-approvals/{id}/decision`), re-ready (`PATCH /v1/pm/tasks/{id}`), run cancel (`POST /v1/pm/task-runs/{id}/cancel`).
- Executor-side workspace preparation (cloning the fixture repo into the run workspace at the platform-derived path) was performed by the operator, standing in for the Runner/Harness — the platform's git verification reads that workspace; no AI-PM source path was bypassed by this.
- **No repair, no manual UPDATE of run/task state, no direct SQL writes.** All SQL in this report is read-only verification (`SELECT`); every state change went through a real API/MCP path. Direct SQL was used read-only for evidence and, once each, for: creating the disposable `runtime02` database itself and reading the id of the tenant-level dev_agent principal created by the project bootstrap.

## 2. Database isolation proof

- Dedicated disposable container created for this task: `aipm-runtime02-pg` (postgres:16, `127.0.0.1:16438`, PA-08-style tuning flags), database `runtime02`, user `postgres`.
- `template1` verified empty before use (0 non-system tables) — the known template-pollution failure mode from prior sessions was pre-checked.
- The AI-PM runtime stack (`ai-pm-uiux-r1-0-postgres-1`), the shared dev DB and the shared test container `aipm-teamwide-test-pg` (:16437) were never touched. The disposable git SSH server (`runtime02-gitssh`, port 2223) and the fixture git repos live in dedicated directories (`C:\projects\tmp-ai-pm-027-runtime02-fixtures`, workspace root `C:\projects\tmp-ai-pm-027-runtime02-ws`).

## 3. Runtime topology and configuration disclosure

- `pm-api` :18090, `AI_PM_AUTH_MODE=off`, `AI_PM_WORKSPACE_ROOT=C:/projects/tmp-ai-pm-027-runtime02-ws`, `AI_PM_SECRET_KEY` set (required for SSH-key encryption).
- `ai-pm-worker`: same DB; `SEM_BASE_URL` / signing keys **not configured** → the worker logged `SEM dispatch not configured … run dispatch disabled (fail-closed)`. The outbox dispatch, D5 review loop and D5 failure-judge loops ran for the whole session.
- Consequence for the "SEM-backed" premise: in this environment no run could be SEM-dispatched (`executor_kind='sem'`, `sem_request_id` set). The submission-capable active run is the MCP-claimed delivery run (claim stamps `executor_kind='mcp'`). This is a structural property of the baseline, not an environment accident: SEM-dispatched runs have `lease_token_hash` NULL and would fail `lock_lease` (Forbidden) — **a SEM-dispatched run cannot deliver through `pm_submit_result` at this baseline**. SEM-state checks below are therefore reported per that scope.

## 4. Scenario A — Accepted Delivery persistence + Run terminalization: REPRODUCED

Fixture: project `RUNTIME02` `f5d9f19f…`, repository `90ad12af…` (verified, head `35106c0e62b1f4fa5f50beaad835d41c246ca5cf`), task `84d4c580…` (draft → ready via mark-ready, assigned the bootstrap `developer` dev_agent `bb436418…`). Worker consumed `TaskReady` → delivery run `bf7f9dac-c82e-4679-98fe-4b5fbf444042` (`run_kind='delivery'`, `attempt_no=1`, `status='queued'`, `stage='dispatch'`, source event bound). Claimed via real MCP `pm_claim_task` → `status='claimed'`, plaintext lease token (64-hex, shown once), `lease_generation=1`, baseline snapshot written to `delivery.task_run_repository` (`base_commit=35106c0e…`, `workspace_path=repos/runtime02-src-90ad12af…`). Workspace cloned at baseline; `pm_report_progress stage='started'` → run `running`, task `running` (run event ledger: `run_claimed`, `run_started`). Delivery commit `6c22600e68108bb24a5344da9df8780560db5626` (1 changed file, descendant of baseline).

MCP `pm_submit_result` (`integration_status="not_run"`, 1 repo, 1 test):

```json
{"outcome":"accepted","run_id":"bf7f9dac…","task_id":"84d4c580…","commit_count":1,
 "repositories":[{"commit_sha":"6c22600e…","branch":"main","changed_files":1,
 "commit_author":"luqizheng","write_access":true, …}],"isError":false}
```

Post-acceptance persistence (verbatim, single query set):

```text
audit       | delivery.submitted | 1 | target=bf7f9dac
commit_rows | 1 | commit_sha=6c22600e6810 changed=1 | branch=main
outbox      | DeliverySubmitted | delivered | idem=delivery_submitted:bf7f9dac…
review_runs | review/succeeded  | 1 | -
run         | running | outcome:NULL integ:not_run fp:cce0942d44bf | finished_at:NULL terminated_at:NULL
run_events  | run_claimed 1, run_started 1     (no run_finished)
run_lease   | lease_owner=mcp:runtime02-probe:457eabe2 | lease_expires=2026-12-09 14:24:33 | token_hash=db6b499b | sem_released_at:NULL
task        | reviewing | 6
```

Findings:

1. **Atomic delivery facts**: `delivery.task_repository_commit` row, run `integration_status`+`request_fingerprint`, task `submitted` transition, `delivery.submitted` audit and the `DeliverySubmitted` outbox event all committed in one transaction (code: `persist_accepted`, `crates/pm-application/src/delivery/mod.rs:781-914`; runtime: no partial state observed, outbox `delivered` only after the worker consumed it). No partial-success state existed at any observed point.
2. **Run does NOT terminalize**: after acceptance the run stayed `status='running'`, `outcome=NULL`, `finished_at=NULL`, `terminated_at=NULL`; the lease columns (owner, token hash, expiry) stayed intact; no `run_finished` ledger event. The only run-level update in the whole accepted path is `UPDATE delivery.task_run SET integration_status = $2, request_fingerprint = $3` (`delivery/mod.rs:839-846`). The run state machine permits `claimed/running → succeeded` (`run_transition_guard.rs:105-117`) — terminalization is legal but never invoked by this path.
3. **Three-fact separation holds**: MCP acceptance moved the task `running → submitted → reviewing` (the latter by the real worker consuming `DeliverySubmitted` → `enqueue_review`, review run `e96b95a4…` created and deterministically evaluated). The task never became `completed` from MCP acceptance. Harness process exit is not a fact AI-PM records on this path (no process-evidence columns written by the MCP submission; that recording belongs to the Runner/SEM channel and was not exercised).

## 5. Scenario B — Idempotent duplicate submission: REPRODUCED

Identical re-submission (same fingerprint, `integration_status=not_run`, same repo facts) on the same run, immediately after Scenario A:

- MCP returned `outcome:"accepted"`, `commit_count:1`, `isError:false` — the contract's idempotent replay of the stored manifest (`delivery/mod.rs:412-430`; fingerprint = server-computed SHA-256 of `integration_status`+repositories, `request_fingerprint` at `delivery/mod.rs:248`). No client-side idempotency key exists in the frozen tool shape.
- Persistence after the duplicate: `task_repository_commit` rows **1** (unchanged), `DeliverySubmitted` outbox events **1** (unchanged), `delivery.submitted` audits **1** (unchanged — the idempotent branch writes no second audit by design), run terminal event count **0** (still no `run_finished`), run `finished_at` still NULL. The task status was **not** re-transitioned (it was `ready` at the time of the duplicate, after Scenario C's re-ready; the idempotent branch short-circuits before the task transition — it is not a new business action).
- Different-fingerprint resubmission (`changed_files=99`, everything else equal): MCP tool error, `isError:true`, `conflict: submit_conflict: run bf7f9dac… already has a submission with a different fingerprint` (409 semantics), and no second `delivery.rejected` audit either (the conflict path rolls back before audit).

## 6. Scenario C — changes_requested → re-ready → next attempt: REPRODUCED (rework blocked)

1. **Real review decision**: the deterministic review pipeline evaluated Scenario A's delivery (`integration_status=not_run`, no acceptance criteria → no blocker findings → `review_verdict='inconclusive'`) and degraded to a human decision: `governance.review_approval` row `6018d9d5…` `kind='manual_review' status='pending'` + `delivery.task_waiting(needs_approval)` (task stays `reviewing`). The decision was executed through the platform's human decision endpoint: `POST /v1/pm/review-approvals/6018d9d5…/decision {"decision":"rejected","reason":"…"}` → HTTP 200 `{"outcome":"changes_requested"}`; task `reviewing → changes_requested` (rev 7), decision reason recorded, audits `review.queued` / `review.completed` / `review.approval_decided` present.
2. **At decision time the delivery run was still active**: `status='running'`, `in_active_set:true`, outcome NULL, finished_at NULL — even though the reviewed delivery had just been rejected by the reviewer.
3. **Re-ready (normal business path)**: `PATCH /v1/pm/tasks/{id} {"status":"ready","revision":7,"title":…,"priority":"high"}` → HTTP 200, task `ready` rev 8. (Observation: PATCH wipes `assignee_id` when the field is omitted; restored via a second PATCH — rev 9.) `(ChangesRequested, Ready)` is a ruled edge (`task_transition.rs:36`); no `TaskReady` outbox event is emitted by this path (only the command channel emits `TaskReady`, and `mark-ready` accepts only `draft` tasks — verified: a second mark-ready call returned `already_ready` with no event).
4. **Next Delivery Run attempt blocked**: real MCP `pm_claim_task` on the re-readied task → tool error `conflict: the task already has an active run` (`RunAlreadyClaimed`). Mechanism verified at runtime against the candidate SQL (`claim.rs:445-460`): candidates are `queued`-due or `claimed`-with-**expired-lease**; the stale run was `running`, which is in neither candidate class, and the active-count fallback (`claim.rs:483-498`) reports `RunAlreadyClaimed`. The D5 failure judge cannot help either — its scan requires `r.status IN ('failed','timed_out') AND t.status='running'` (`review/failure.rs:59-66`), both false here. While the stale run stays active, `uq_task_run_active` (0001_baseline.sql:6336) and the `TaskReadyHandler` L0 pre-check (`outbox_handlers.rs:225-239`) would both block any second delivery run; no code path ever reached the index because no run creation was ever attempted.
5. **Manual compensation (the only exit)**: `POST /v1/pm/task-runs/bf7f9dac…/cancel` → HTTP 200 `status:"cancelled"`, and the run reached a terminal state: `status='failed'`, `outcome='failed'`, `finished_at`/`terminated_at` set, lease columns cleared, `run_finished` ledger event, `RunCompleted` outbox event delivered. (Detail: the REST cancel passes a free-text reason and `record_termination` maps every reason except `timeout`/`user_cancel`/heartbeat-loss to terminal `failed` — a "user cancel" via this endpoint with free-text reason lands as `failed`, not `cancelled`.) No SEM release was requested for it (cancel runs with `sem=None` on the REST path).
6. **After compensation the rework loop is still dead-locked**: `pm_claim_task` → `not found: no runnable run for the task (wait for the TaskReady event)`; mark-ready returns `already_ready` without emitting an event. **No business path at this baseline re-emits `TaskReady` for a changes_requested → ready rework**, so attempt 2 is never created: `attempt_no` stayed 1, `supersedes_run_id` was never set (that column is only written by the B3-2 lease-loss recovery and review-run retry paths, neither of which ran).
7. SEM compensation: nothing to release (`executor_kind='mcp'`, `sem_request_id` NULL, `sem_released_at` NULL). For a SEM-dispatched run the equivalent stale-active state would hold the SEM execution bound; the worker's `release_terminal_round` sweep only covers runs already in terminal status (`sem_dispatch.rs:564-636`), so a never-terminalized SEM-backed run would also never be swept — INCONCLUSIVE at runtime here (no SEM service), consistent with the static reading.

## 7. Scenario D — Rejected submission control: REPRODUCED

Second task `41fdff29…` on the same contract, own run `450c9097-5502-461d-9bd6-a8402af73ffe` (claim → B3-1 lease-expiry reclaim observed incidentally: same run, `attempt_no` unchanged, `lease_generation` 1→2, audit `reclaim_task_run`; the first claim's plaintext token had been discarded). Submission violating the Delivery contract (declared `commit_sha=1111…1111`, an object that does not exist in the workspace):

```json
{"outcome":"rejected","code":"commit_not_descendant",
 "message":"commit_not_descendant: 1111…1111 is not an existing commit object",
 "submitted_repository_count":1,"knowledge_proposal_count":0,"isError":false}
```

- MCP **rejected** (business rejection with HTTP-200 + `outcome:"rejected"`, not a tool error).
- No accepted facts: `task_repository_commit` rows for the run **0**; `request_fingerprint` NULL; run `integration_status` unchanged (`not_run`); no `DeliverySubmitted` outbox event; no review run.
- Task stayed in its pre-submission status (`claimed`); run stayed `claimed` with a live lease — **retryable** per current business rules.
- Audit distinguishes rejection from acceptance: `delivery.rejected` ×1 (code+message in `after_data`) vs `delivery.submitted` on accepted runs; both coexist on the same run after the retry below (`delivery.rejected` 1, `delivery.submitted` 1) — full attempt history.
- Retry on the same run: a corrected submission without `pm_report_progress stage='started'` first → tool error `conflict: transition_refused: … illegal transition: Claimed → Submitted` (E1: only `Running → Submitted` carries delivery facts). After `stage='started'` (task `running`), the corrected commit `b06ffb8a…` was **accepted** — confirming the rejected run remains retryable through the normal path.
- Post-acceptance, Scenario A's finding reproduced on this second run: `status='running'`, `outcome=NULL`, `finished_at=NULL`, lease intact, no terminalization. The review pipeline returned `review_verdict='approved'` (integration `passed`, no criteria) and opened `governance.review_approval kind='auto_accept_gate' status='pending'` — the task stayed `reviewing` awaiting a human decision. MCP acceptance and review approval both did **not** complete the task without the human gate.

## 8. Independent conclusions

1. **DLV-SEM-01 is supported at runtime.** An accepted MCP Delivery persists all delivery facts atomically (commit rows, run integration facts, task transition, audit, outbox) but **does not terminalize the Delivery Run**. On both accepted runs (A and D-retry) the run remained `running` with `outcome/finished_at/terminated_at` NULL and lease columns intact. This matches the static audit: the only run-level write on the accepted path is `integration_status`+`request_fingerprint` (`delivery/mod.rs:839-846`); terminalization exists only on cancel/timeout/heartbeat-loss (`run_executor.rs`) and review-run paths (`review/worker.rs`).
2. **Accepted Delivery → Run still active: yes, confirmed (REPRODUCED twice).** The active run persists across `submitted → reviewing → changes_requested → ready` (Scenario C) — it is not terminalized at any D5 step, and the review decision does not touch the delivery run either (`review/decide.rs:240-356`, `decide_review_approval` 506-653).
3. **D5 rework / next attempt impact: yes, blocked.** After changes_requested + re-ready, the next attempt is impossible through every business path: MCP claim returns `RunAlreadyClaimed` (the `running` run matches no claim candidate class and no automated recovery targets `running` runs), the failure judge excludes it (wrong run status, wrong task status), and after manual cancellation there is **no TaskReady re-emission path** for rework, so no `attempt_no=2` run is ever created and `supersedes_run_id` is never set. Recovery required a human cancel call (`POST /v1/pm/task-runs/{id}/cancel`) plus — for a true attempt 2 — infrastructure that does not exist at this baseline.
4. **SEM release convergence: INCONCLUSIVE at runtime** (no SEM service in the disposable environment; SEM dispatch fail-closed). Structurally consistent with the finding: `release_terminal_round` only releases runs already in terminal status, so a SEM-backed run that never terminalizes after acceptance would hold its SEM execution indefinitely and would additionally be unreachable by `pm_submit_result` (no lease token) — i.e. a SEM-dispatched accepted delivery would strand both the Run and the SEM execution with no MCP submission path at all. This sub-claim needs a SEM-integrated runtime pass to upgrade beyond static inference.
5. **Repair task: yes — recommend opening one.** Minimum scope suggested by the evidence (to be scoped by the owner; **no fix is implemented or authorized here**): (a) terminalize the delivery run on accepted submission (or at the D5 review decision) via the guarded transition (`claimed/running → succeeded` is a legal edge) with `finished_at` and lease-column clearing, keeping the three-fact separation; (b) define the rework re-entry: TaskReady re-emission for changes_requested → ready (or a claim-time recovery that terminalizes stale accepted runs and creates attempt 2 with `supersedes_run_id`); (c) the SEM release sweep follow-up for accepted SEM runs; (d) minor: REST cancel with free-text reason terminalizing as `failed` instead of `cancelled`.

## 9. Not covered / limitations

- cpk/device credential channel (`client:{device_id}` remote verification mode) and `pm_reacquire_lease` (requires the device channel) — not exercised; human channel only.
- SEM-dispatched runs end-to-end (no SEM service); concurrent duplicate `pm_submit_result` races; lease expiry mid-submission; multi-repository contracts; acceptance-criteria-driven review paths; `integration_status='failed'` review verdicts.
- The executor-side workspace preparation was performed by the operator in place of a Runner (the platform verifies the workspace either way); no Runner harness process lifecycle was driven, which is why the "Harness process exit" fact is reported as not-recorded-by-AI-PM rather than observed end-to-end.

## 10. Artifact index (transient local, verbatim excerpts above are the durable record)

- Pinned worktree `C:\projects\tmp-ai-pm-027-runtime02` (baseline `1e85c77d`, clean); disposable DB container `aipm-runtime02-pg` :16438 database `runtime02`; disposable git-SSH container `runtime02-gitssh` :2223; fixture root `C:\projects\tmp-ai-pm-027-runtime02-fixtures\` (01-project.json … 33-audit-delivery-rows.json/txt: every MCP/REST request/response and every SQL state snapshot quoted in §§4-7); workspace root `C:\projects\tmp-ai-pm-027-runtime02-ws\`.
- Static citations at `1e85c77d`: `crates/pm-application/src/delivery/mod.rs` (submit pipeline 400-661, persist 781-914), `run_context.rs` (lock_lease 180-195), `run_dispatch/claim.rs` (candidates 445-460, active fallback 483-498, B3 paths 618-681), `run_executor.rs` (terminalization 33-289), `review/queue.rs` (enqueue_review 148-288), `review/decide.rs` (240-356, 506-653), `review/failure.rs` (judge scan 59-66), `review/worker.rs` (review-run terminalization 252-263), `run_transition_guard.rs` (delivery edges 90-133), `pm-domain/src/task_transition.rs` (edges 32-69), `crates/pm-infrastructure/src/outbox_handlers.rs` (TaskReady L0 225-239, DeliverySubmitted 272-310), `migrations/0001_baseline.sql:6336` (`uq_task_run_active`).
