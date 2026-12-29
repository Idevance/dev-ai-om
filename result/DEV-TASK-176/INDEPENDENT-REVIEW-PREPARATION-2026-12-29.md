# DEV-TASK-176 — Independent Review Preparation (2026-12-29)

## Status

**REVIEW PREPARATION ONLY — NOT AN INDEPENDENT REVIEW, NOT OWNER ACCEPTANCE.**

This note pins the review candidate and records the known review blocker from source inspection. It does not approve PR #95 or claim AC-176-02 is satisfied.

## Exact candidate

- Repository: `Idevance/ai-pm`
- PR: [#95](https://github.com/Idevance/ai-pm/pull/95)
- Branch: `feat/dev-task-176-v04-greenfield-20261229`
- Base: `master`
- Exact head: `fe1697b5c8a2122b15d0322c524e5faf943bd258`
- PR state at preparation: OPEN / Draft / Unmerged.
- Exact-head Actions run: [#106 / 52472911817](https://github.com/Idevance/ai-pm/actions/runs/52472911817), completed / success.
- Linux nextest evidence recorded for that SHA: 2,111 run / 2,111 passed / 0 failed. Four shard totals: 547, 523, 512, 529.
- Changed-file rustfmt CI gate and `git diff --check`: recorded passing.
- Local focused PostgreSQL 16 checks: 68 pm-application + 18 pm-api tests passed, as recorded in the execution report.

These are validation facts for the pinned SHA, not proof of every acceptance criterion.

## Source-confirmed review blocker

### AC-176-02 — Timeline database privilege boundary

1. `migrations/0087_goal_chat_v04_discussion_model.sql` creates `goal_chat.append_discussion_timeline_entry` as a normal PL/pgSQL function. The definition has no `SECURITY DEFINER`, no explicit function owner transfer, and no explicit `REVOKE` / `GRANT` policy.
2. The same migration creates `discussion_timeline_entry` and the sequence allocator function, but does not establish a runtime-role ACL that denies direct table writes.
3. `apps/pm-api/src/main.rs` reads `DATABASE_URL`, creates its pool, and executes `sqlx::migrate!("../../migrations").run(&pool)` on that pool before serving requests.
4. `apps/pm-worker/src/main.rs` also reads `DATABASE_URL` for its runtime pool. It does not run migrations.
5. Therefore, the current source does not demonstrate a separated migration credential and runtime DML credential. Merely changing function security mode or grants without first separating credentials would not prove that the application runtime cannot write as the migration/function owner.

**Conclusion:** AC-176-02 remains OPEN / NOT PROVEN. This review preparation did not connect to a database or run role-based ACL tests. Do not claim that direct INSERT is currently denied or that the append function is the only database write capability.

### Minimum closure evidence

- Separate migration/DDL credentials from pm-api and pm-worker runtime credentials.
- Ensure the runtime role has only required DML privileges and cannot directly INSERT/UPDATE/DELETE Timeline entries or manipulate the sequence allocator state; grant only the required function execution capability.
- Add a PostgreSQL integration test executed as the actual runtime role: direct Timeline INSERT and direct sequence-state mutation are denied, while the append function succeeds and produces the expected sequence.
- Capture effective role memberships, ownership, table/sequence ACLs, function EXECUTE ACLs, and exact test command/results.
- Re-run required CI on the resulting exact SHA and review that SHA, not the current pinned SHA.

Keep this narrow: do not add a multi-role governance framework, triage subsystem, RabbitMQ path, or migration-wide lock protocol.

## Independent review scope

The independent reviewer should inspect the full PR diff at the exact candidate SHA, not only the latest three commits, and assess at minimum:

- Accepted V0.4 model and migration 0087 correctness from an empty database.
- Timeline sequence allocation, deferred FK atomicity, append-only triggers, cross-type uniqueness, and rollback/no sequence-hole behavior.
- Subject creation/derivation, pointer invariants, abolishment, archived/read-only semantics, and naming confirmation.
- ContextReference persistence and source visibility; no removal path.
- Execution context snapshot boundary, claim/lease/fencing, worker finalization, and output provenance.
- Tenant and OwnerScope authorization, existence-leak prevention, idempotency, DTO/HTTP status/error contract.
- Existing GoalChat regressions and non-GoalChat scope containment.
- Test quality: ensure tests exercise real database roles and independent sessions where concurrency claims require them.

Do not treat skipped CI jobs as passing. Do not conflate green CI with the unresolved ACL acceptance criterion.

## Disposition

The candidate is suitable for an independent technical review of the implemented behavior **with the ACL gap explicitly disclosed**. It is not ready for merge or overall Task acceptance while AC-176-02 remains open. Any remediation must be reviewed again at its resulting exact SHA.

No merge, deployment, release, production database access, or production migration is authorized by this note.
