# DEV-TASK-176 — Minimum Implementation Readiness

**Date:** 2026-12-28  
**Status:** Working execution direction; does not amend accepted V0.4 domain decisions or authorize migration/deployment.

## 1. Scope reduction

The purpose of Gate 0 is to prevent implementation against a contradictory contract or an unsafe migration. It is not to prove every theoretical lock interleaving or to produce a complete database architecture specification.

The following are the only remaining pre-implementation requirements:

1. Pin the exact V0.4 physical-model and migration inputs that are actually accepted. Where an R6 file differs only in revision wording, record the Owner-approved blob or obtain the narrow confirmation needed; do not reopen the whole design.
2. Confirm the minimum schema facts used by the new migration: affected tables, relevant unique/FK/check constraints, and the exact columns read or written by 0084/0085. Do not inventory unrelated columns or every index in the database.
3. Confirm the new/changed HTTP routes against the accepted HTTP contract: request/response DTOs, status/error mapping, route authorization, and message/reference idempotency. Do this for changed routes only.
4. Make the migration safe against concurrent writes using a bounded maintenance procedure and a small PostgreSQL concurrency test. Do not introduce a permanent database-wide write-gate subsystem unless the simpler procedure is shown insufficient.
5. Preserve existing Execution lease/fencing and member-assignment behavior. Do not redesign the worker or queue as part of this task.

## 2. RabbitMQ and existing asynchronous infrastructure

Repository evidence at `ai-pm/master@601d820522e7efffe94eda345f06b07d75a44882` confirms:

- RabbitMQ is already configured in the infrastructure compose/configuration.
- The repository has a PostgreSQL transactional outbox implementation (`integration.outbox_event`) and an Outbox Worker. The outbox event is written in the business transaction and later claimed from PostgreSQL.
- GoalChat Execution currently has its own PostgreSQL-backed claim/lease/fencing path in `crates/pm-application/src/goal_chat/execution.rs`.

The presence of RabbitMQ does not establish that GoalChat Execution currently publishes or consumes RabbitMQ messages. No new RabbitMQ integration is required for DEV-TASK-176 on the evidence currently available.

**Decision for this task:** retain the existing GoalChat PostgreSQL worker/lease model. Do not add another queue, duplicate the outbox, or move database consistency responsibilities into RabbitMQ. Revisit RabbitMQ only if a concrete cross-service delivery requirement appears.

## 3. Replace the proposed permanent maintenance gate with a bounded migration window

The earlier singleton gate + triggers proposal in Gate 0 §27 is withdrawn as the default solution. It is too large for the current need.

For the one-time 0085 migration, use this simpler approach:

1. Stop pm-api instances, GoalChat/refresh workers, and the trusted triage verifier/authorizer process that can write the affected data. Prevent new traffic from reaching them.
2. Allow in-flight requests and transactions to finish; verify those processes are stopped before migration.
3. At the start of the 0085 transaction, acquire write-blocking locks on the G-1/G-2 state tables before running either check: `goal_chat.goal_chat`, `goal_chat.subject`, `goal_chat.execution`, `goal_chat.cognition_refresh`, `goal_chat.member_assignment`, `goal_chat.subject_triage_owner_decision`, `goal_chat.subject_triage_authorization_revocation`, `goal_chat.subject_triage_decision_delegate`, `goal_chat.subject_triage_batch`, `goal_chat.subject_triage_batch_closure`, and `goal_chat.subject_legacy_triage`. Use one deterministic order and hold the complete lock set through commit.
4. Run G-1 and G-2 only after the complete lock set has been acquired. If any lock cannot be acquired within the bounded maintenance window, abort and retry; never proceed with a partial lock set.
5. Commit, deploy/start the compatible backend, then restore traffic.

This is a one-time operational maintenance window, not a permanent runtime gate. PostgreSQL table locks provide the final database-level exclusion during the migration; RabbitMQ is not the lock mechanism.

Before adopting this procedure, verify the exact table set against the actual 0085 SQL and all stage-A triage functions. If a relevant writer can modify state without touching a locked table, add that table to the lock set. Do not add triggers or a singleton gate by default.

## 4. Minimum PostgreSQL tests

Only the following focused tests are required for this migration protocol:

- **Writer first:** a test session holds a write transaction on a protected table; migration lock acquisition waits; after writer commit, migration acquires the lock and G-1/G-2 observe the committed state.
- **Migration first:** migration session acquires the complete lock set; a second session attempts a relevant write and is blocked until migration commits.
- **Fail-closed:** migration cannot continue to G-1/G-2 if any required lock is missing or times out.

These tests validate the actual PostgreSQL lock behavior. Do not build a large synthetic matrix for every application method if the table-lock boundary covers those methods.

## 5. Remaining implementation-ready checklist

| Area | Required before coding | Not required now |
|---|---|---|
| Accepted design | Pin accepted physical model + migration inputs | Re-review unchanged domain design |
| Schema | Exact affected-table/constraint facts for 0084/0085 | Full 0076–0083 column catalogue |
| HTTP | Changed-route DTO/auth/error/idempotency matrix | Re-document unchanged routes |
| Concurrency | Bounded migration lock protocol + focused PostgreSQL tests | Permanent singleton trigger gate; proof of global deadlock freedom |
| Async execution | Preserve current DB claim, lease and fencing | RabbitMQ migration or new queue abstraction |
| Evidence | Update concise implementation checklist and test evidence | Continue expanding the Gate 0 report indefinitely |

## 6. Boundaries

- Do not change accepted domain semantics.
- Do not modify PR #89 or treat its Phase 2U acceptance as overall DEV-TASK-176 acceptance.
- Do not execute migrations against Alpha/production or deploy.
- Do not start DEV-TASK-177.
- Implementation may proceed only after the exact accepted input versions and the focused migration protocol above are confirmed.

**Current disposition:** Gate 0 is narrowed to the checklist in §5. The permanent maintenance-gate proposal is not the chosen direction. No migration or application code has been changed by this document.
