# DEV-TASK-027 Outbox Runtime Evidence Collection — Execution Report

- Report ID: `REPORT-DEV-TASK-027-OUTBOX-RUNTIME-EVIDENCE-2026-12-09`
- Task: [DEV-TASK-027](../tasks/DEV-TASK-027-domain-object-audit.md) — status remains **In Progress** (this report supplies the runtime evidence the task's static audit said was missing; independent review and Owner acceptance remain open)
- Execution date: 2026-12-09
- Authorization basis: DEV-TASK-027 "Authorized — pinned read-only source audit; documentation writes in `dev-ai-om` only", extended by the 2026-12-09 execution handoff for read-only test execution against an isolated disposable test database. No source modifications, no migrations/schema changes, no shared/production database access or DML, no PR/merge/release/deployment.
- Cognition context loaded: [cognition README](../../cognition/README.md), [loading policy](../../cognition/loading-policy.md) (KB/PC/ProjC domain indexes; the task's existing cognition-loading section was re-confirmed).

## 1. Method and boundaries observed

- Source baseline pinned exactly: `Idevance/ai-pm` `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`, checked out via a detached `git worktree` (`C:\projects\tmp-ai-pm-027-outbox`) because local `ai-pm` master has moved past the baseline. `git status` in the worktree was clean before and after all runs; `git rev-parse HEAD` verified before and after. **No Rust source, migration, schema or configuration file was created or modified.**
- Tests only: the four existing integration test binaries were executed. No new tests were written; no assertion, fixture or catalog code was changed.
- Database: only the dedicated disposable-test container `aipm-teamwide-test-pg` (local, postgres:16, `127.0.0.1:16437`, PA-08-style tuning) was used. `#[sqlx::test(migrations = "../../migrations")]` creates an ephemeral `_sqlx_test_*` database per test, applies the 62 baseline migrations, and drops it on success. The AI-PM runtime stack (`ai-pm-uiux-r1-0-postgres-1`) is a different container with no host port mapping and was never touched. No DML outside ephemeral test databases.

## 2. Database isolation confirmation

Pre-run verification (all verbatim):

```text
aipm-teamwide-test-pg 127.0.0.1:16437->5432/tcp          # docker ps port map
/var/run/postgresql:5432 - accepting connections          # pg_isready
_sqlx_test% databases: 0 ; non-template databases: [postgres]
```

Environment fault found and repaired before the valid run (disclosed for reproducibility): the first run of all four suites failed instantly with `failed to apply migrations: VersionMissing(63)` in every `#[sqlx::test]`. Root cause: `template1` on the dedicated test container contained a stale `_sqlx_migrations` history of **66** versions (max version "fixture team lockdown", from earlier local runs of newer master); every fresh `CREATE DATABASE` clones `template1`, so each per-test DB was born with 66 applied migrations and the baseline's 62-file migrator rejected the first extra version. This container's `template1` is neither a shared nor a production database and held no project data — only erroneously applied migration schema. Repair: `DROP DATABASE template1; CREATE DATABASE template1 TEMPLATE template0;` (+ `datistemplate` flags), then verified `template1` non-system table count = 0, and dropped the 30 leftover failed-test databases from the invalid run. Post-repair and post-run state:

```text
databases: [postgres, template0, template1]
template1 non-system tables: 0
_sqlx_test% databases after valid run: 0     # successful tests self-clean
```

The invalid run produced no test results and is not counted anywhere below.

## 3. Exact source baseline and known-gap citations (static, at `1e85c77d`)

Confirmed present at the pinned baseline, unchanged, and **not fixed in this task** per instructions:

1. **Persisted `schema_version` is never validated at dispatch.** `crates/pm-infrastructure/src/outbox_worker.rs:113-148`: `dispatch_once` routes only via `self.handlers.get(event.event_type.as_str())` (line 117). The claimed row's `schema_version` travels through claim (`crates/pm-infrastructure/src/outbox.rs:157`) into `ClaimedOutboxEvent` but is never compared with `EventSpec.event_version` (`crates/pm-application/src/outbox.rs:93`; all 36 catalog entries are `event_version: 1`, 21 `has_handler: true`, 15 disabled). DDL: `migrations/0001_baseline.sql:2719` `schema_version integer DEFAULT 1 NOT NULL`. Consequence: a known event type persisted with an unsupported version would still reach its registered handler.
2. **`outbox::claim` converts SQL errors into idle.** `crates/pm-infrastructure/src/outbox.rs:164` uses `.fetch_optional(pool).await.ok()?`; `dispatch_once` (`outbox_worker.rs:114-116`) maps `None` to `Ok(DispatchOutcome::Idle)`, so a database failure surfaces neither as a dispatch error nor through the worker's error-warn backoff path (`outbox_worker.rs:160-167`) — it looks like idle polling.

File-name↔content note for reviewers (verified with `git show` at the pinned SHA): at this baseline `pm-infrastructure/tests/outbox_worker.rs` holds the 6-test T-061 worker-assembly/`RunCompletedHandler` suite (E-04/E-15/E-17/E-20/E-23), and `tests/outbox_handlers.rs` holds the 13-test `TaskReadyHandler` database-integration suite. Evidence below is attributed by executed test name, not by file-name expectation.

## 4. Exact commands executed and results

Executed in the pinned worktree with `DATABASE_URL='postgres://postgres:postgres@127.0.0.1:16437/postgres'` and a fresh dedicated `CARGO_TARGET_DIR`:

```text
cargo test --no-run -p pm-infrastructure --test outbox_worker --test outbox_handlers --test outbox   → exit 0
cargo test --no-run -p pm-application --test outbox_ops                                              → exit 0
cargo test -p pm-infrastructure --test outbox_worker      → exit 0
cargo test -p pm-infrastructure --test outbox_handlers    → exit 0
cargo test -p pm-application --test outbox_ops            → exit 0
cargo test -p pm-infrastructure --test outbox             → exit 0   (supplementary: retry-exhaustion/claim mechanics)
```

| Suite (executed tests verified by name) | Passed | Failed | Ignored |
|---|---:|---:|---:|
| `pm-infrastructure --test outbox_worker` (T-061 assembly/RunCompleted, E-04/E-15/E-17/E-20/E-23) | 6 | 0 | 0 |
| `pm-infrastructure --test outbox_handlers` (TaskReadyHandler DB integration) | 13 | 0 | 0 |
| `pm-application --test outbox_ops` (T-061 ops: dead-letter list/replay/stats) | 6 | 0 | 0 |
| `pm-infrastructure --test outbox` (append/claim/complete/fail/dead-letter mechanics, supplementary) | 7 | 0 | 0 |
| **Total** | **32** | **0** | **0** |

## 5. Evidence per dispatch item

1. **Replay of a dead-letter event — PASS.** `outbox_ops.rs::replay_requeues_the_dead_letter_and_does_not_wait_for_consumption` (E-06/E-09): a seeded `dead_letter` row (attempts=5, `last_error='boom'`) becomes `status='pending'`, `attempts=0`, `last_error` preserved for audit, `delivered_at IS NULL` — replay requeues only and does not consume. Underlying semantics: `outbox.rs::a_dead_lettered_event_can_be_parked_and_reclaimed` (parked dead letter is claimable again; attempts reset to 1 on claim). Post-replay consumption idempotency: `outbox_ops.rs::a_replayed_run_completed_event_does_not_duplicate_the_notification` (E-21) — after replay and re-consumption, exactly 1 audit + 1 notification.
2. **Replay rejection for cross-Project and missing event IDs — PASS.** `outbox_ops.rs::replay_refuses_cross_project_and_missing_events_alike` (E-07): cross-project replay and missing-ID replay both return `NotFound` (indistinguishable, anti-enumeration), and the foreign event is left untouched (`dead_letter`). `replay_refuses_a_live_event_of_the_same_project` (E-08): a non-dead-letter event returns `NotDeadLetter`. Mechanism: atomic `UPDATE … WHERE id=$1 AND project_id=$2 AND status='dead_letter'` (`crates/pm-application/src/outbox_ops.rs:170`).
3. **Duplicate and concurrent consumption idempotency — PASS.** `RunCompletedHandler`: `repeated_sequential_consumption_writes_one_audit_and_one_notification` (E-04) and `concurrent_duplicate_consumption_writes_one_audit_and_one_notification` (E-17, four parallel consumers; transaction-level advisory lock) each yield exactly 1 audit + 1 notification. `TaskReadyHandler`: `duplicate_consumption_creates_a_single_run`, `concurrent_consumption_creates_a_single_run`, `redelivery_does_not_create_a_second_run_after_claim` (claimed run collapses redelivery), `replayed_event_after_terminal_run_creates_no_new_run` (same-event replay after the run reached terminal state hits `uq_task_run_source_event` and degrades to idempotent success — not dead-lettered, `attempt_count` not bumped), and `no_qualified_executor_records_waiting_and_skips_run` (redelivery collapses waiting row + skip audit to one each).
4. **Dead-letter behavior after retry exhaustion — PASS.** `outbox.rs::fail_retries_with_backoff_until_the_ceiling`: first `fail` within budget → `Retried` (`status='pending'`, attempts incremented, `last_error` recorded); after backoff expiry the event is re-claimable (attempts=2) and the next `fail` at `attempts >= max_attempts` → `DeadLettered`. `dead_letter_is_listed_with_its_reason_and_can_be_replayed` shows the terminal row visible with its failure reason. Also evidenced: `claim_leases_the_event_and_bumps_attempts` + second-worker exclusion, `expired_lease_is_reclaimed_as_the_same_row` (at-least-once crash recovery), `append_is_visible_only_after_commit` (transactional append + idempotency-key dedup), `complete_marks_delivered`.
5. **Worker catalog/handler consistency — PASS.** `outbox_worker.rs::the_shared_assembly_covers_every_catalog_event_with_a_handler` (E-23): `register_all_handlers` registration set equals the runtime catalog's handler-backed set exactly (assert contains TaskReady/DeliverySubmitted/RunCompleted), and `assert_catalog_consistent()` passes without panic. Fail-fast both directions (E-15): `registering_a_type_outside_the_catalog_is_refused` and `omitting_a_catalog_handler_is_refused` panic with the expected messages. Baseline catalog: 36 EventSpecs, all v1; 21 handler-backed; 15 explicitly disabled — matching the task's static audit.
6. **Unsupported-version coverage — DOES NOT EXIST (negative finding).** A repository-wide search of both crates' integration tests found no outbox test constructing any event with `schema_version` other than 1 (all fixtures hardcode `schema_version: 1`; the only other `schema_version` test references are unrelated migration/ACP-receipt checks). Combined with §3 item 1, unsupported-version dispatch behavior has **no runtime coverage and no passing claim is made**.

Additional runtime semantics covered by the same suites (supplementary context): handler transaction atomicity on failure (`a_failed_notification_rolls_back_the_audit_written_in_the_same_transaction`, E-20 — a failed notification rolls back the audit written in the same transaction), archived-project suppression of `TaskReady` run creation with lock-order linearization, D-2=A auto-assign/audit, and `outbox_ops::stats` failure-rate semantics (pending excluded from failure rate).

## 6. Remaining gaps after this run

- Persisted `schema_version` is not validated against `EventSpec.event_version` at dispatch (§3.1) — confirmed at the pinned baseline, unchanged, and left unfixed per task instruction; no test covers the unsupported-version path (§5.6).
- `outbox::claim` maps SQL errors to `Idle` (§3.2) — confirmed, unchanged, left unfixed.
- No worker-level test drives `dispatch_once` end-to-end into the no-handler dead-letter branch; the path exists in source (`outbox_worker.rs:138-146`) and the dead-letter record/list/replay mechanics are tested at the `outbox`/`outbox_ops` level.
- Runtime evidence here covers the `TaskReady`/`RunCompleted` handler families plus the ops/mechanics layer; other producer families (DeliverySubmitted, docproc, KB/PC/ProjC) were not exercised by these suites (their registration/assembly consistency is covered by E-23).
- Static-audit open items of DEV-TASK-027 (field-by-field payload-vs-contract matrix, full consumer sweep, independent review, final extraction decision package) remain open; this report does not close them.

## 7. Documentation commit index

- This report: committed to `dev-ai-om` `main` (mainline-only workflow) — see the task-record update commit that follows it; exact SHAs are recorded in the [DEV-TASK-027 task record](../tasks/DEV-TASK-027-domain-object-audit.md) status log.
- Raw run logs are transient local files (`C:\projects\tmp-ai-pm-027-outbox-logs\`), not repository evidence; the verbatim excerpts in §2/§4 are the durable record. The pinned worktree and its throwaway target directory were removed after evidence collection.
