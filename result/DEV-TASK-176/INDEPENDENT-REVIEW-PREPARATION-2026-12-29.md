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

## Revalidation update — 2026-12-29, final candidate source inspection

This update revalidates the preparation record against GitHub at the pinned candidate; it does not convert this document into the independent review itself.

### Exact-head and change-scope recheck

- PR #95 remains OPEN / Draft / Unmerged; GitHub reports `mergeable=true`. Mergeability is not approval.
- PR head remains exactly `fe1697b5c8a2122b15d0322c524e5faf943bd258`.
- PR changed-file inventory: 22 files, all in the GoalChat application/API implementation and tests plus migration 0087. No frontend, RabbitMQ, or unrelated domain path appears in the changed-file inventory.
- Exact-head CI remains Run #106 / `52472911817`, completed / success. Combined commit status endpoint has no separate status entries; the Actions run is the available check evidence.
- No PR issue comments or review submissions were present at recheck.

### Additional source checks completed

- Re-read the complete migration 0087 and the core V0.4 service paths for GoalChat creation, Subject creation, message append, timeline paging, ContextReference creation, pointer updates, abolishment and worker finalization.
- The source implements the accepted core shape: one GoalDiscussion per GoalChat, one SubjectDiscussion per Subject, a single cross-kind timeline sequence, deferred timeline-child binding in the caller transaction, persistent ContextReference without a removal route, and execution anchoring to the source Discussion.
- Service entry points inspected call OwnerScope authorization, which checks an active human principal and applicable Project/Product membership before returning GoalChat data or allowing the operation.
- The cursor implementation binds the encoded cursor to GoalChat, Discussion and effective kind filter, validates version/UUID/sequence, and pages by sequence.
- The abolishment path checks queued/running executions, marks Subject abolished and its SubjectDiscussion archived, and clears only pointers on the direct parent. The corresponding service code uses the GoalChat-first transaction lock order.
- These are source-level observations, not a complete acceptance-matrix pass. The reviewer still needs to verify the full diff and the accepted HTTP/traceability artifacts, and inspect test adequacy for the concurrency and lifecycle claims.

### Confirmed blocker remains unchanged

The migration function remains a normal invoker-rights function with no restricted owner or explicit application-role ACL boundary. The migration does not revoke direct Timeline DML or sequence-state mutation from the application role. The API still executes SQLx migrations using its `DATABASE_URL` pool; the Worker also uses `DATABASE_URL`. Therefore the source does not prove AC-176-02 or the corresponding AC-176-05 catalog/ACL assertion. This is a substantive acceptance blocker, not a CI failure.

### Review handoff

The exact candidate is suitable for a full technical review only with this blocker explicitly disclosed. The next reviewer must issue findings against the full 22-file diff and pin every finding to the exact SHA. No approval, merge, deployment, production database action or overall Task acceptance is implied by this preparation update.
