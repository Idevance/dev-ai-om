# SEM D-1 Production Rollout Readiness Audit — 2026-12-15

- Status: **Source-level review completed; production readiness NOT established; rollout blocked pending environment evidence and separate authorization.**
- Scope: Read-only review of `Idevance/sem` main after D-1 merge `89cb8d0beff937d55977da7e83818dfdd466ee04`.
- Reviewed sources: `migrations/0009_execution_allocation_outbox.sql`, `apps/sem-server/src/main.rs`, `crates/sem-infrastructure/src/http.rs`, `crates/sem-infrastructure/src/allocator.rs`, `docs/operations/SEM-D1-ALLOCATION-OUTBOX-RUNBOOK.md`, `docker/sem-server.Dockerfile`, repository README and PR #39.
- This is a source/configuration audit only. No production database, deployment environment, secrets, ingress, or live metrics were accessed. No migration, deployment, or configuration change was performed.

## 1. Executive decision

**Do not apply migration 0009 or enable D-1 in production yet.**

Three independent rollout gates remain open:

1. Migration lock/duration risk cannot be quantified until production row counts, table sizes, long-running transactions, write rate, and a representative staging rehearsal are supplied.
2. Allocator startup is coupled to Runner channel mode: `crates/sem-infrastructure/src/http.rs` starts the worker only when `runner_state.mode != ChannelMode::Disabled`. The mode defaults to `disabled`; an otherwise healthy SEM process can therefore accept Platform requests without running allocation.
3. Runner transport is not production-ready from the repository evidence. README states there is no in-process TLS termination and the HTTPS mode is an ingress declaration/token gate. Existing context also records that trusted TLS ingress has not been deployed/verified. Do not use plaintext `internal-http` across an untrusted network merely to start the allocator.

## 2. Migration 0009 static review

Source: `migrations/0009_execution_allocation_outbox.sql`.

| Change | Static finding | Rollout implication |
|---|---|---|
| `ALTER TABLE inbox ADD COLUMN payload_hash BYTEA CHECK (...)` | Adds nullable column with a CHECK constraint; existing rows are NULL and satisfy it. Constraint validation/lock acquisition still needs production-scale rehearsal. | Measure Inbox size and inspect long transactions before scheduling. |
| Create `execution_allocation_outbox` | New table with FK to execution and state/lease/completion checks. | Confirm migration owner privileges, disk headroom, and backup coverage. |
| Three ordinary `CREATE INDEX` statements | Not `CONCURRENTLY`; indexes cover outbox pending/retry, expired leases, and accepted unbound execution candidates. | Index builds take table locks that block writes to indexed tables; schedule a maintenance window sized from staging measurements. |
| Backfill accepted executions | Reads accepted, unbound, unreleased executions and checks for active deliveries; inserts one outbox row per qualifying execution. | Runtime depends on execution cardinality and active-delivery lookup plan. Measure candidate count and EXPLAIN plan on a production-like clone. |
| Grants/revokes | Applies `sem_app` runtime DML and removes PUBLIC write privileges for the new table. | Validate migration-owner privileges and post-migration runtime-role boundary assertion. |

The migration has no explicit non-transactional directive. Treat the migration as a single migration unit and verify the actual SQLx migration execution behavior/version in the release rehearsal. Do not split or hand-edit production statements outside a reviewed migration.

### Required pre-migration evidence

- [ ] Exact production PostgreSQL version and topology (primary/replicas, failover behavior).
- [ ] Approximate and exact row counts/table sizes for `inbox`, `execution`, `execution_delivery`; accepted/unbound/unreleased candidate count.
- [ ] Long-running transaction/idle-in-transaction inventory and peak write rate.
- [ ] Disk/WAL headroom and replica lag budget during index builds/backfill.
- [ ] Staging rehearsal against a production-like snapshot, recording total duration, lock waits, WAL growth, replica lag, and application write impact.
- [ ] Backup/PITR restore point verified before migration; documented stop/abort and recovery decision.
- [ ] Post-migration checks: migration checksum/version, outbox backfill counts, active-delivery duplicate exclusion, FK/check constraints, and `sem_verify_runtime_role_boundary`.

## 3. Allocator startup and runtime configuration

Verified in source:

- `SEM_RUNNER_CHANNEL_MODE` defaults to `disabled` in `main.rs`.
- `http.rs` spawns `spawn_allocator_worker` only when mode is not `disabled`.
- Worker is process-local, loops reconciliation + allocation, and sleeps 500 ms when idle.
- Worker errors are emitted through tracing; there is no dedicated exporter/metrics endpoint in the reviewed path.
- `/health/live` returns only `{"status":"alive"}`; it does not establish allocator health, queue progress, or database readiness.
- `SEM_MIGRATE_ON_START=false` plus `SEM_RUNTIME_ROLE_POLICY=restricted` is the documented production role split. Migration must run separately as migration owner; runtime starts with `sem_app` and verifies applied migration checksums/role boundary.

### Required pre-enable evidence

- [ ] Actual deployment manifest/service configuration showing the intended channel mode and all required environment variables (no deployment manifest was present in the repository root reviewed; only a Dockerfile was found).
- [ ] Worker-start log observed after startup, and a safe synthetic outbox item successfully progresses through allocation in staging.
- [ ] At least one supported Runner/Computer is eligible under heartbeat, supervisor, resource freshness, drain/admission, and slot predicates.
- [ ] Alerting for oldest pending/retry age, leased expiry, dead-letter count, worker restart/absence, repeated allocation errors, and accepted executions without outbox.
- [ ] Operator procedure for dead-letter retry is approved, access-controlled, audited, and rehearsed. Current runbook contains a SQL template, not an authenticated operator retry command.
- [ ] Graceful shutdown/restart behavior and multi-replica allocator behavior tested in the actual deployment topology.

## 4. Transport/security gate

Repository README says Runner channel TLS is not terminated inside SEM; `https` relies on a trusted TLS ingress and ingress token gate. The repository does not prove that production ingress exists or has been verified.

- [ ] TLS ingress terminates and enforces HTTPS end-to-end to SEM's trusted ingress boundary.
- [ ] Trusted ingress token, canonical public authority, Host preservation, certificate renewal, and ingress health are tested.
- [ ] Runner identity trust bootstrap is completed and service identity key is persisted; production uses `SEM_SERVICE_KEY_MUST_EXIST=true`.
- [ ] No public/untrusted exposure of `internal-http`; no enrollment proof or credential traverses plaintext networks.

Until this gate is evidenced, do not enable Runner channel in production.

## 5. Observability and operations gaps

| Gap | Current state | Classification |
|---|---|---|
| Dedicated metrics/exporter | Follow-up; current tracing + SQL inspection | Must resolve before production traffic or explicitly accept with external DB/log monitoring and alert thresholds |
| Authenticated operator retry endpoint/command | Not implemented; runbook SQL template only | Must remain manual, separately authorized and audited; do not improvise |
| Backlog/dead-letter alerting | Not evidenced | Production gate |
| Allocator-specific readiness/health | Liveness only | Production gate |
| Capability/supervision-mode matching | Explicitly deferred by D-1 scope | Owner acceptance required before workloads depend on it |
| GET execution snapshot `delivery_id` and binding-established callback | Bilateral follow-up | Integration gate for consumers that need these signals |

## 6. Rollback boundary

- Stop/disable allocator through reviewed service configuration first.
- Preserve Inbox, execution, outbox, delivery, release-fence, and observation records.
- Do not delete committed deliveries, reset binding fields, decrement epochs, or reverse release fences.
- Application rollback is conditional on proving the old binary tolerates the additive schema and new outbox table/privileges.
- No destructive schema rollback is authorized by this audit. Any schema rollback requires a separate reviewed migration and recovery plan.

## 7. Audit checklist

- [x] Confirmed merged D-1 baseline and inspected migration 0009.
- [x] Inspected allocator worker start condition and default Runner channel mode.
- [x] Inspected liveness route, Dockerfile, and operator runbook.
- [x] Identified source-level migration and transport blockers.
- [ ] Production database sizing/lock rehearsal.
- [ ] Deployment manifest and environment verification.
- [ ] TLS ingress and Runner trust verification.
- [ ] Monitoring/alerting and operator recovery rehearsal.
- [ ] Owner approval of rollout plan and explicit migration/deployment authorization.

**Disposition:** Source review is recorded; production rollout remains blocked. This report does not authorize migration, deployment, or channel enablement.
