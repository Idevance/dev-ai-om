# DEV-TASK-027 — RepoImport / Analysis Lifecycle Audit

- Date: 2026-12-14
- Audit type: **Read-only source audit**
- AI-PM baseline: `44bd2be64838032f409708d817d80c7959c0ded3`
- Scope: RepoImport status writers, Worker/cancel/approval/archive interactions, initialization-operation release, Analysis Run and Analysis Report lifecycle.
- Runtime / tests: **NOT EXECUTED**. Test sources were inspected only.
- Authorization: Existing DEV-TASK-027 read-only source inspection; documentation writes only in `Idevance/dev-ai-om`.

## 1. Executive result

The current source contains several lifecycle consistency gaps that are not captured by the old statement that `set_stage` terminal guards fully prevent cancellation resurrection.

| ID | Area | Source-level result | Confidence |
|---|---|---|---|
| RI-LIFE-01 | Worker cancellation | `run_import_job` checks cancellation only at entry; later draft/Attempt writes can still run, and final `draft_ready` UPDATE has no terminal-state predicate. | High |
| RI-LIFE-02 | Cross-writer CAS | cancel / propose / approval advancement perform pre-reads and/or unguarded status UPDATEs; delayed writers can overwrite terminal states. | High |
| RI-LIFE-03 | Initialization operation release | `advance_import_after_decision` does not release the active initialization-operation row on either `applied` or `rejected`; rejected also leaves Project `initializing`. | High |
| RI-LIFE-04 | Project close + proposed import | Archive finalization excludes `proposed`; closed projects remain visible and approval route has no active-project gate; successful late approval can call an advancement path that writes Project `planning` without a status guard. | High source-level path; runtime NOT VERIFIED |
| RI-LIFE-05 | Analysis Report gate error | `mark_analyzed` can hard-fail while leaving report `analyzing`; four event handlers log-and-swallow the error and return success, so the triggering event is acknowledged. | High |
| RI-LIFE-06 | Analysis Report cancelled | Schema permits `cancelled`, but no application status writer/cancellation path was found. | High source-search confidence |
| RI-LIFE-07 | Analysis Run vocabulary | `pm-ai` uses `completed/failed`; RepoImport inserts `succeeded`. No DB CHECK unifies the status vocabulary. | Confirmed; previously recorded architecture issue |
| RI-LIFE-08 | Client idempotency on cancellation | Cancel job lookup uses `import_id.to_string()`, while start uses a caller-supplied idempotency key when present. This repeats DEV-TASK-027 §41 F-API-02; UI-generated custom keys are affected. | Confirmed; cross-reference, not a new finding |

## 2. RepoImport writer inventory

At AI-PM `44bd2be6`, production status writes are distributed across the following paths:

| Path | Transition / responsibility | Guard observed |
|---|---|---|
| `project_import/lifecycle.rs::start_import` | Insert `queued`; create active initialization-operation row; Project `planning→initializing` | Project row locked; Project status UPDATE is conditional but affected-row count is not checked |
| `project_import/lifecycle.rs::set_stage` | Worker `cloning/reading/analyzing` stage progression | Rejects current terminal states `cancelled/failed/rejected/applied/proposed`; returns success even when zero rows updated |
| `project_import/lifecycle.rs::fail_import` | `failed` and release active initialization operation | Terminal-state predicate on Import UPDATE; operation release is conditional |
| `project_import/lifecycle.rs::cancel_import` | `cancelled`, cancel running Attempts, release operation, audit | Eligibility read occurs before transaction; Import UPDATE has no status predicate or rows-affected check |
| `project_import/lifecycle.rs::run_import_job` | Attempt success/failure; final `draft_ready` | Entry-only status check; final status write is unconditional |
| `project_import/proposal.rs::propose_import` | `draft_ready→proposed`, create Analysis Run + proposals + approval requests | Initial status read before transaction; no Import row lock/CAS; final status UPDATE is unconditional |
| `project_import/advance.rs::advance_import_after_decision` | `proposed→rejected/applied/partial(proposed)` | Reads proposal states, then updates Import by id only; no Import row lock or expected-state predicate |
| `archive.rs::finalize_imports_tx` | Project close/delete cancels in-flight imports | Cancels `queued/cloning/reading/analyzing/draft_ready`; excludes `proposed`; releases all active initialization-operation rows for the Project |

Evidence and pinned source blobs:
- `crates/pm-application/src/project_import/lifecycle.rs` — `ee92e94225da287610e3ce1dd5bf7014e1b8b677`.
- `crates/pm-application/src/project_import/proposal.rs` — `e118e5b018f2c46cb3eb3d2c9fe2bfddf362fbcb`.
- `crates/pm-application/src/project_import/advance.rs` — `c721b52190f3795a4c1793b3609709db0c227dc5`.
- `crates/pm-application/src/archive.rs` — `acd9d68cf4e5673694cec5b0e740177457e7ab3e`.
- `apps/ai-pm-worker/src/main.rs` — `f51b6aa0f433449e680e1be07ac605a58ef63829`.

## 3. RI-LIFE-01 — Worker can continue after mid-flight cancellation

`run_import_job` reads the Import status once at entry and returns early if it is already `cancelled` or otherwise not in progress. That protects the pre-start case only.

During a running job:
- `set_stage` uses a terminal-state predicate, but a zero-row update is returned as `Ok(())`; the caller does not stop the Worker.
- Per-source Attempt success/failure writes do not require the Attempt still be `running`.
- The final transaction inserts a draft version and executes `UPDATE integration.repo_import SET status = 'draft_ready' ... WHERE id = $1`, with no current-status predicate.

Therefore, if cancellation occurs after the entry check but before finalization, the Worker can continue processing and the final write can change `cancelled→draft_ready`. The Attempt row can similarly be changed from `cancelled` to `succeeded/failed` by a late Worker write.

Evidence:
- `lifecycle.rs:630–640`: entry status read and early return.
- `lifecycle.rs:530–550`: `set_stage` terminal guard but no zero-row cancellation signal.
- `lifecycle.rs:740–790`: Attempt success updates.
- `lifecycle.rs:867–889`: unconditional final `draft_ready` update and audit.
- Test source `apps/pm-api/tests/imports.rs:790–829` — blob `a51255e2107da5738af387b92a588a27faf0ef98`: cancellation happens **before** calling `run_import_job`; the Worker then exits at its entry check. It does not exercise cancellation during a running Worker.

This finding refines the old G-11 claim in `s01-code-facts-ledger-v1.md`: the `set_stage` guard is real, but it does not guard every Worker write or stop an already-running Worker.

## 4. RI-LIFE-02 — Import transitions lack a common expected-state guard

Three independently callable paths can race:

1. `cancel_import` reads status outside its transaction, checks cancellability, then unconditionally writes `cancelled` by Import id. A concurrent proposal/application transition can complete between the read and write.
2. `propose_import` reads `draft_ready` before its transaction, creates `ai.analysis_run`, `ai.change_proposal` and approval rows, then unconditionally writes `proposed`. A cancellation after the initial read can be overwritten.
3. `advance_import_after_decision` reads proposal statuses outside its write transaction and updates Import to `rejected`, `applied`, or partial `proposed` using only `WHERE id = $1`. A concurrent cancellation or archive can be overwritten.

The approval service calls `advance_import_after_decision` after rejection, successful execution and failed execution:
- `crates/pm-application/src/supervision/approval.rs` — `4b142b024a77dbf6367726ed4432fc3595ed5966`, lines 50–140.
- `advance.rs:29–107` — all three Import status writes lack expected-state predicates.

This is a source-level concurrency hazard. No runtime race was reproduced.

## 5. RI-LIFE-03 — Initialization-operation release is missing on approval terminal paths

`start_import` creates a `core.project_initialization_operation(status='active')` row in the same transaction as the Import. The source has explicit release logic in:
- `cancel_import` (`lifecycle.rs:463–472`);
- `fail_import` (`lifecycle.rs:580–588`);
- project archive finalization (`archive.rs:284–292`).

No corresponding operation-row UPDATE exists in `advance_import_after_decision`.

Consequences:
- **All proposals executed:** Import becomes `applied` and Project becomes `planning`, but the initialization-operation row remains `active`.
- **Any proposal vetoed:** Import becomes `rejected`, but Project remains `initializing` and the initialization-operation row remains `active`. `cancel_import` rejects `rejected` as non-cancellable, so the ordinary cancellation path cannot release it.
- **Partial execution failure:** Import remains `proposed` with `error_code='partial'`; retaining the active slot is consistent with the explicit `terminate_import` recovery path and is not classified as the same defect.

The active-operation partial unique index is the single-active-import guard referenced by the lifecycle code. The current approved-flow test asserts Import `applied` and Project `planning`, but does not assert the operation row is released. The failure-path test does assert release, which confirms the expected invariant exists on another path.

Evidence:
- `lifecycle.rs:170–215`: active operation row creation.
- `advance.rs:52–106`: rejected/applied/partial transitions; no operation release.
- `lifecycle.rs:580–588`: failure release.
- `apps/pm-api/tests/imports.rs:300–420`: approved flow; no active-operation assertion.
- `apps/pm-api/tests/imports.rs:920–940`: failed flow explicitly asserts active operation count is zero.

## 6. RI-LIFE-04 — Project close does not terminalize proposed Import

Project close/delete calls `archive::finalize_imports_tx`. That helper cancels only `queued`, `cloning`, `reading`, `analyzing` and `draft_ready`; it does not cancel `proposed`. It nevertheless releases active initialization-operation rows for the Project.

The approval path remains reachable for a closed Project:
- `apps/pm-api/src/pm_writes.rs` — blob `d4621c011e431d8cd61702d9430e9937ae58cc6f`: decision route checks project visibility and human decision context; no active-project status check appears in the inspected handler.
- `apps/pm-api/src/support.rs` — blob `a6ca2b9a847a1cf9c5809d212814b99b4d2bfaab`: project visibility explicitly excludes `deleted`; it does not exclude `closed`.
- `crates/pm-application/src/command_executor/executor.rs` — blob `35e80e932c3970ed4b6dc899bff981586ce22ced`: the inspected executor has no `project_gate` / `ensure_project_active` call.
- `advance.rs:62–76`: successful proposal completion writes Project status `planning` without checking its prior status.

Thus a pending proposed Import is not terminalized by close, and its human approval can still reach the successful advancement path that writes `planning`. This is a source-level path showing a closed Project can be reopened by a late approval; no runtime execution was performed.

Test-source gap:
- `apps/pm-api/tests/project_archive.rs` — blob `4bc80d49a66c47969c0257ea16d993d7f98f2eab`, lines 220–275: archive test seeds an `analyzing` Import, not a `proposed` Import.
- No inspected archive test covers pending proposals/approval requests on a Project being closed.

## 7. Existing idempotency mismatch — cross-reference only

The cancel path updates `integration.job` by looking up `integration.inbound_event.idempotency_key = import_id.to_string()` (`lifecycle.rs:488–493`). The start path persists the caller-provided idempotency key when supplied (`lifecycle.rs`, start transaction). Therefore custom-key imports do not match the cancellation job lookup.

This is already recorded as DEV-TASK-027 §41 finding F-API-02. The independent review confirmed both UI call sites pass `crypto.randomUUID()`; this report does not create a duplicate finding.

## 8. Analysis Run and Analysis Report lifecycle

### 8.1 Analysis Run status vocabulary has two writers

- `pm-ai::context::start_run` creates `analyzing`, reuses open `queued/analyzing`, treats `completed` as `AlreadyDone`, and retries `failed` by creating a new row.
- `finish_run` writes `completed`; `fail_run` writes `failed`.
- RepoImport `propose_import` directly inserts a terminal `ai.analysis_run(status='succeeded')` with a minimal result containing `import_id`.

Evidence:
- `crates/pm-ai/src/context.rs` — blob `7ac03f8079e89015ee379bb618a2639fb347fcd5`, lines 63–165 / 282–320.
- `crates/pm-application/src/project_import/proposal.rs` — blob `e118e5b018f2c46cb3eb3d2c9fe2bfddf362fbcb`, lines 300–322.

The two vocabularies are not enforced by a DB CHECK at this baseline. The status split is already recorded in the architecture decision/object registry; this audit reconfirms it without asserting an unproven cross-pipeline collision.

### 8.2 Analysis Report state machine and cancellation gap

Migration 0023 allows `analyzing/analyzed/closed/failed/cancelled`. Application writers found:
- `ensure_for_intake`: create `analyzing`, idempotent by `intake_id`;
- `mark_analyzed`: lock an `analyzing` report, register source links, then transition to `analyzed`;
- `mark_failed`: transition `analyzing|analyzed→failed`;
- `close_report`: interactive human-only `analyzed→closed`.

No application writer for `cancelled` or report cancellation endpoint was found.

Evidence:
- `migrations/0023_repo_analysis_report.sql` — blob `246a54bec2f2b51260c7bb99897ce08fd1b8ad4f`, lines 16–38.
- `crates/pm-application/src/analysis_report.rs` — blob `dc66277c4f93036541b24c7b9a18f58629359a2e`, `ensure_for_intake` lines 203–250; `mark_analyzed` 310–410; `mark_failed` 420–446; `close_report` 804–1110.

### 8.3 RI-LIFE-05 — ProjC hard gate error is swallowed by event handlers

When `mark_analyzed` cannot find the required ProjC source, it writes `analysis_report.analyze_gate_failed`, commits, returns `ProjcSourceMissing`, and leaves the report status `analyzing`. The test source explicitly asserts that state.

However, four handlers in `crates/pm-infrastructure/src/kb_pc_handlers.rs` call `mark_analyzed`, log a warning on error, and continue returning `Ok(())`:
- `PcAnalysisCompletedHandler` around lines 848–852;
- `PcChangeProposedHandler` around lines 881–893;
- `PcConflictDetectedHandler` around lines 919–923;
- `ProjChangeProposedHandler` around lines 951–963.

Thus an event that triggers the hard gate failure is acknowledged as successfully handled rather than retried. If no later handler invocation succeeds in registering the ProjC source and advancing the report, the report remains `analyzing`; the partial open-report index continues blocking another analysis for that repository. This is a source-level lifecycle gap, not a runtime reproduction.

Evidence:
- `crates/pm-infrastructure/src/kb_pc_handlers.rs` — blob `ae876d861d3c4481ecb84ef5ec759e4fe102a1d5`.
- `apps/pm-api/tests/analysis_reports.rs` — blob `55db0608bcc5393ee436c6038d0878cf772ec615`, `mark_analyzed_hard_fails_without_projc_source` around lines 1115–1198; test confirms status remains `analyzing` and audit exists, but does not exercise the handler's swallow-and-ack behavior.

### 8.4 Analysis Report ↔ Analysis Run linkage

The report row is keyed/idempotent by `intake_id` and has KB/PC/ProjC reference columns; it has no `analysis_run_id`. The API / Execution Contract audit §41 already recorded the mismatch between the frontend expectation and backend report model. This report retains that as a cross-reference rather than creating a duplicate finding.

## 9. Reconciled dispositions

1. **Lifecycle/concurrency gaps:** Worker can continue after mid-flight cancellation; final draft write and other status writers lack common expected-state guards; proposal/approval transitions can race with cancellation.
2. **Initialization release gap:** `applied` and `rejected` approval terminal paths do not release the active operation row; rejected also leaves Project `initializing`.
3. **Project close gap:** pending `proposed` Import is excluded from archive finalization and can still reach an approval advancement path that writes Project `planning`.
4. **Analysis Report gap:** cancelled is an allowed but unwritten state; ProjC hard-gate errors are swallowed by handlers after the report remains analyzing.
5. **Known cross-references:** client idempotency cancellation mismatch = F-API-02; Analysis Run status vocabulary split and Report ↔ Run linkage are already registered architecture/API findings.

No test, service, database or runtime operation was executed. No implementation repository, schema, migration, API, test, branch, PR or Task status was changed. DEV-TASK-027 remains **In Progress / Authorized** for read-only audit and documentation in `dev-ai-om` only. This report is not acceptance and grants no remediation, merge, release or deployment authorization.
