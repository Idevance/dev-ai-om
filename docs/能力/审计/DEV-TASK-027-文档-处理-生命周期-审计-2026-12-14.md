# DEV-TASK-027 — Document Processing Lifecycle / Worker / KB Handoff Audit

- Date: 2026-12-14
- Audit type: **Read-only migration / application / worker / API / test-source audit**
- AI-PM source baseline: `44bd2be64838032f409708d817d80c7959c0ded3`
- Scope: DocProc schema (0016/0017), Job claim/lease/terminalization, worker event emission, cancellation/retry, API visibility, and KB candidate handoff.
- Runtime / tests / database: **NOT EXECUTED / NOT QUERIED**.
- Authorization: Existing DEV-TASK-027 read-only source audit; documentation writes in `dev-ai-om` only.

## 1. Executive result

The DocProc domain has a clear separation between immutable source versions, processing jobs, immutable artifacts, and source mappings. The worker and KB handoff are substantially wired: jobs are claimed from the database queue, parser output is persisted as artifacts, Team-level outbox events are emitted, and KB ingestion creates a draft revision whose source checksum is revalidated at human confirmation.

The current source also exposes three lifecycle/concurrency gaps requiring separate review:

| ID | Finding | Source-level result |
|---|---|---|
| DP-LC-01 | Job terminal status and outbox event are not one atomic commit | **Confirmed** |
| DP-LC-02 | Cancellation racing an in-flight worker can leave artifacts and emit a contradictory terminal event | **Confirmed** |
| DP-LC-03 | Expired-lease reclamation has no worker fencing on finish/fail writes | **Confirmed reachable path; runtime timing NOT VERIFIED** |

These are not implementation instructions. No test was run and no failure was induced.

## 2. Domain and persistence map

### 2.1 Migration 0016 — DocProc domain

Migration `0016_docproc_domain.sql` blob `5a1691b3f3d52c18c619b8f70e2112f8f3d189a9` creates five tables:

- `docproc.document`: stable identity, tenant scope, optional Project association, current-version pointer and metadata.
- `docproc.document_version`: immutable uploaded source version; FK to Document, unique (document, version_number), append-only/immutability trigger.
- `docproc.processing_job`: processing type/status, config fingerprint, retry attempts, worker lease fields, errors and timestamps; FK to DocumentVersion, partial unique active-config index, status/type/progress checks.
- `docproc.artifact`: immutable output; FK to Job, unique (job, artifact_type, checksum), append-only/immutability trigger.
- `docproc.source_mapping`: source-to-output location mapping; FK to Artifact and mapping-type check.

The migration also makes `integration.outbox_event.project_id` nullable so Team-level DocProc events can be emitted without a Project.

Notable DDL boundary: `docproc.document.current_version_id` and optional `project_id` are not declared as foreign keys in this migration; the schema comments describe Project ownership as application-validated. This audit does not infer live-data integrity from the DDL alone.

### 2.2 Migration 0017 — KB provenance

Migration `0017_kb_docproc_source_ref.sql` blob `30aaa331e833478550d3990f3a297d6992c7bcbf` adds `kb.document_revision.source_ref` and `source_checksum`. The reference is `docproc:artifact:{uuid}`; the checksum is the confirmation-time integrity anchor.

### 2.3 Rust ownership and API surfaces

- `crates/pm-application/src/docproc_service.rs` blob `246b56ae40d1c9732e18271858dce4424d00bf9b`: Document/Version/Job/Artifact service operations, storage port, claim/finish/fail/cancel/retry and read models.
- `crates/pm-infrastructure/src/docproc_worker.rs` blob `fc66f9c9769ffb05fc37432f08bc6e43786f8eef`: parser/OCR/compare/export execution, artifacts, mappings and Team outbox events.
- `apps/pm-api/src/docproc.rs` blob `32987431859bfa57727304549e9f6da35efb50f6`: upload/process/compare/export/read/cancel/retry REST surface and parent-document visibility checks.
- `crates/pm-infrastructure/src/outbox_handlers.rs`: `DocprocJobCompleted` / `DocprocJobFailed` are registered to `DocprocSettleHandler`, which logs structured event metadata and returns success. The handler comment explicitly defers durable notification/subscription consumption to P1; this is a documented capability boundary, not counted as one of the three lifecycle findings below.

## 3. DP-LC-01 — Job terminalization and outbox emission are split across commits

### Evidence

`docproc_service.rs`:

- `finish_job` (lines 473–495) accepts a `PgPool`, performs its own UPDATE and commits independently through the pool. Its predicate is `WHERE id = $1 AND status = 'processing'`.
- `fail_job` (499–520) likewise performs an independent UPDATE through the pool.

`docproc_worker.rs`:

- Parse path (359–409) opens transaction `tx`, inserts source mappings through `tx`, then calls `finish_job(&self.pool, ...)` (369–378), which is outside `tx`; only afterward does it append the completion event using `tx` and commit (396–409).
- OCR path (201–218), compare path (476–490), and export path (551–572) call `finish_job(&self.pool, ...)` and then call `emit_completed`, which opens and commits a separate transaction (583–603).

### Reachable failure window

If the terminal status UPDATE succeeds but outbox append/commit fails afterward:

1. `processing_job.status` is already `completed` or `partial_success`.
2. The completion event is absent because its transaction failed/rolled back.
3. In the parse path, source mappings in the open transaction also roll back, while the already-committed Job status remains terminal.
4. The worker cannot recover through `fail_job`, because its predicate only accepts `status='processing'`.

This contradicts the parse-path comment claiming terminal status, mappings and event share one transaction. The OCR/compare/export paths make the two-commit sequence even more explicit.

### Coverage

`docproc_pipeline.rs` exercises successful completion and event creation (parse end-to-end around lines 192–280; compare/export around 433–525; OCR around 809–836), but no inspected test injects an outbox append/commit failure after `finish_job` succeeds. No failure was induced.

## 4. DP-LC-02 — In-flight cancellation is not consistently fenced at worker completion

### Evidence

- `cancel_job` (`docproc_service.rs:523–554`) changes both pending and processing jobs to `cancelled` and clears `lease_owner/locked_until`.
- `finish_job` (`:473–495`) returns a boolean and only updates a row still in `processing`.
- Parse path (`docproc_worker.rs:359–383`) checks the boolean, but it has already stored artifacts (lines 269–357) and inserted mappings into `tx`; when `finish_job` returns false, it commits that transaction (381–382), preserving mappings for a cancelled job while suppressing the completion event.
- OCR (`:187–218`), compare (`:462–490`) and export (`:537–572`) ignore the boolean returned by `finish_job` and proceed to emit a completion event even if cancellation changed the Job to `cancelled`.
- For non-DB parse/worker errors and timeout, `run_once` (`docproc_worker.rs:91–119`) interprets `fail_job == false` as terminal failure and emits `DocprocJobFailed`. But `fail_job` returns false both when it successfully transitions to terminal `failed` and when its UPDATE affects zero rows because the Job is no longer `processing`; a concurrent cancellation can therefore be followed by a failed event for a cancelled Job.

### Coverage

- `docproc_pipeline.rs` `cancel_pending_job_and_tenant_isolation` (395–420) cancels a pending Job; it does not cancel a Job after a worker has claimed it.
- `docproc_boundary.rs` `cancel_and_retry_require_parent_visibility` (605 onward) checks authorization and visibility; it does not execute a concurrent worker cancellation.
- No inspected test asserts that a cancelled Job cannot retain artifacts/mappings or emit completed/failed events.

## 5. DP-LC-03 — Expired lease reclaim has no stale-worker fencing

### Evidence

- `claim_job` (`docproc_service.rs:451–471`) reclaims either `pending` jobs or `processing` jobs whose `locked_until < now()`; it replaces `lease_owner` and `locked_until`.
- The returned `ClaimedJob` does not carry a lease generation/fencing token.
- `finish_job` (`:473–495`) and `fail_job` (`:499–520`) predicate only on `id` and `status='processing'`; neither verifies the current `lease_owner`, the expected `locked_until`, nor a monotonically increasing lease epoch.
- Therefore, if Worker A continues after its lease expires and Worker B reclaims the Job, Worker A can still update the same row while it remains `processing`; a stale failure can also clear the new worker's lease and return the Job to pending/failed.

The default lease is 300 seconds and default job timeout is 120 seconds, reducing exposure in the default configuration but not providing fencing: worker suspension, delayed scheduling, or configuration drift can outlive the lease. No heartbeat/lease-renewal path was found in the inspected worker.

### Coverage

`docproc_pipeline.rs` `job_idempotency_claim_and_lease` (158–189) verifies a second worker cannot claim during the first worker's unexpired 300-second lease. It does not advance time, reclaim an expired lease, or test whether the first worker can still finish/fail after Worker B takes ownership.

## 6. KB handoff — candidate provenance and human confirmation

`crates/pm-application/src/kb_service/document.rs`:

- `ingest_from_docproc` (297–383) reads the artifact Markdown and checksum, ensures the target Project is writable, creates a KB document/revision in `draft`, stores `source_ref=docproc:artifact:{id}` and `source_checksum`, and writes audit evidence.
- `confirm_revision` (124–164) parses the artifact reference, loads the artifact checksum under the same tenant, compares it to the recorded source checksum and fails closed on missing artifact or drift. The existing human confirmation gates then govern publication; conversion completion does not publish KB content.

Test source in `docproc_pipeline.rs`:

- `kb_candidate_from_docproc_then_confirm_with_checksum_recheck` (674 onward) covers draft ingestion and successful checksum recheck.
- `kb_confirm_rejects_checksum_drift` (740 onward) covers checksum mismatch rejection and verifies the revision remains draft.
- `docproc_failure_stays_draft_never_publishes_knowledge` (791 onward) covers the non-publication boundary.

This confirms the intended boundary: DocProc creates a candidate; KB remains the publication authority.

## 7. API visibility and authorization coverage

`apps/pm-api/tests/docproc_boundary.rs` blob `8297e1a1737353b00301ad6d7d16cc3fbf65ada0` contains source-level cases for:

- Team-scoped document listing and other-Team Project 404 behavior.
- Machine channel limited to explicit grants.
- Project-less document reads restricted to uploader.
- Parent visibility for Job/report/artifact reads and Job creation.
- Cross-Team cancel/retry returning 404, owning-Team member cancel allowed.
- Deleted Project explicit-grant channels remaining unable to access the document chain.

These tests were inspected, not run.

## 8. Reconciled disposition

1. DP-LC-01 is a transaction-atomicity gap between Job terminal state and completion event delivery.
2. DP-LC-02 is a cancellation/terminal-event consistency gap, including persisted artifacts/mappings after a parse Job is cancelled and contradictory terminal events on OCR/compare/export/error paths.
3. DP-LC-03 is a stale-worker fencing gap when an expired processing lease is reclaimed.
4. DocProc event handlers currently log and acknowledge events only; this is explicitly documented as P1 follow-up, not a newly inferred implementation defect.
5. KB provenance handoff is implemented as draft-only with confirmation-time checksum verification.
6. All findings are source-level reachable paths. Runtime scheduling, concurrent cancellation, outbox failure and stale-lease behavior remain **NOT VERIFIED at runtime**. No tests/services/database were executed.
7. No implementation repository was modified. DEV-TASK-027 remains **In Progress / Authorized** for read-only audit and documentation only; no remediation is authorized by this report.
