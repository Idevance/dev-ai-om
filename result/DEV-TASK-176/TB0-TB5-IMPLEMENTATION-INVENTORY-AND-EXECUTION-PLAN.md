# DEV-TASK-176 — T-B0…T-B5 Implementation Inventory and Execution Plan

- **Date:** 2026-12-29 (GMT+8; latest status addendum below)
- **Repository:** `Idevance/ai-pm`
- **Implementation branch:** `feat/dev-task-176-hci01-v04-backend-sync-20261228`
- **PR:** [#94](https://github.com/Idevance/ai-pm/pull/94) (replaces superseded PR #89)
- **Exact PR HEAD inspected:** `07cfa5b244222bbc27ab29cd882e281bf7b847ef`
- **Base:** `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9`
- **Assessment type:** source/PR inventory and sequencing plan; not an independent review, runtime test, or Owner Acceptance.

## 1. Executive result

**T-B0 through T-B5 are not complete. PR #94 implements only a narrow part of T-B3's Domain Object activation guard and part of T-B5's PostgreSQL regression coverage.**

The inspected PR #94 diff contains exactly two files:
- `crates/pm-application/src/goal_chat/activation.rs`
- `crates/pm-application/tests/goal_chat_domain_context.rs`

The PR body explicitly excludes schema/migrations, HTTP API, frontend and central protocol changes. The source preflight at base `05cbe10f…` found migrations only through 0083 and no 0084/0085. The current PR diff still contains no migration or role/ODR implementation.

Repository code-search checks on the default branch returned no matches for these exact V0.4 implementation symbols/names:
- `0084_goal_chat_inactive_triage_prep`
- `0085_goal_chat_v04_discussion_model`
- `discussion_timeline_entry`
- `append_discussion_timeline_entry`
- `aipm_triage_verifier`
- `aipm_timeline_fn`
- `goal_chat_context_reference`

This is a bounded negative search, not proof that no equivalent or differently named code exists. The branch diff and source-pinned phase reports remain the stronger evidence for the current task state.

## 2. Work-package status matrix

| Work package | Current status | Evidence and remaining gap |
|---|---|---|
| **T-B0 — capability roles and trusted ODR verification** | **NOT IMPLEMENTED / NOT EVIDENCED** | No migration, role setup, trusted ODR verification service, provenance binding or app-principal derivation change in PR #94. Preflight records no 0084/0085 migration. Requires exact role attributes, memberships, ACLs and adversarial bypass tests. |
| **T-B1 — two-stage migration and per-row Owner triage** | **NOT IMPLEMENTED / NOT EVIDENCED** | No 0084/0085 SQL, triage ledger, snapshot digest, Owner runbook, legacy row inventory, backup/recovery package or isolated migration rehearsal in PR #94. Preflight explicitly says Alpha/local dataset identity, location, owner, row inventory and backup are not verified. No data access is authorized. |
| **T-B2 — Discussion timeline, message and context reference** | **NOT IMPLEMENTED / NOT EVIDENCED** | No Discussion timeline schema/function, cross-type sequence, append-only enforcement, opaque cursor, context-reference creation or V0.4 timeline route in PR #89. Phase 2K records that the inspected legacy router had no Discussion routes, no context-reference timeline entries and only an integer Subject-message cursor. |
| **T-B3 — Subject, pointers, abolish, naming and API guards** | **PARTIAL — activation guard only** | PR #89 fixes activate/deactivate serialization and rejects writes after GoalChat terminalization. It does not implement the full Subject ownership/visibility/derivation, pointer invariants, abolish guards, naming confirmation, idempotency or accepted V0.4 REST contract. Phase 2K/2L describe the legacy route inventory, not V0.4 conformance. |
| **T-B4 — Worker / Execution / Output anchoring** | **LEGACY IMPLEMENTATION EXISTS; V0.4 RE-ANCHOR NOT EVIDENCED** | Preflight confirms existing Goal-chat Worker integration and DEV-TASK-168 behavior. Phase 2O/2P/2Q are source-extraction reports of legacy execution, fencing, orchestration and assignment semantics. PR #89 does not change worker, Execution, Output or timeline anchoring code. |
| **T-B5 — test migration, concurrency, regression and evidence** | **PARTIAL — activation concurrency only** | Phase 2U adds public lifecycle-service interleavings in both lock orders and exact PostgreSQL blocker detection. Exact-HEAD Tier 2 CI passes, but 3 Tier 1 jobs are skipped. No evidence in this PR of the complete registered BT/CT matrix, 0084/0085 migration/rollback/restore/catalog/ACL suites, all required real-session concurrency cases, or full acceptance archive. |

## 3. Existing legacy evidence must not be mistaken for V0.4 implementation

The preflight records existing legacy implementation surfaces:
- Application modules under `crates/pm-application/src/goal_chat/`.
- Provider API `apps/pm-api/src/pm_goal_chat.rs`.
- Worker integration in `apps/ai-pm-worker/src/main.rs`.
- Existing API and application test files, including Goal-chat domain-context, execution, cognition-refresh and member-team tests.

The extraction phases 2K, 2L, 2O, 2P and 2Q are valuable source maps. They are not implementation or runtime evidence. In particular:
- Legacy Subject-message history and MainConversation sequence are not the accepted V0.4 Discussion timeline.
- Existing GoalChat-level `member_team` orchestration is not a Discussion membership/permission model.
- Existing activation and Worker fencing behavior must be preserved/reconciled where the accepted baseline requires it, not assumed to satisfy the new timeline and data model.
- The Phase 2R/2U activation change is a valid bounded fix, not a substitute for the rest of T-B0…T-B5.

## 4. Recommended implementation order and exit gates

### Gate 0 — Freeze exact implementation baseline and contract inputs
1. Re-fetch current `master`, PR branch and PR base/head; record exact SHAs and all migrations.
2. Re-fetch accepted DEV-TASK-174 artifacts and verify their blob SHAs, including physical model, migration SQL candidate, provider-owned HTTP contract and BT/CT traceability matrix.
3. Produce an object-level delta map from current 0076–0083 schema and legacy application code to accepted V0.4 entities and operations.
4. Do not edit central IVP, frontend repositories, PR #82 or unrelated domains.

**Exit:** baseline manifest and object/route/test traceability map approved for execution by Project Control; no implementation assumptions based solely on old phase reports.

### Gate 1 — T-B0 + T-B1 migration/security foundation
1. Implement the five capability roles and exact membership/ACL boundaries.
2. Implement trusted ODR verification bound to external repository/path, exact commit SHA, file SHA-256, verifier principal and verification time. Do not expose it through ordinary REST.
3. Implement 0084 as additive preparation and triage ledger only.
4. Produce an auditable per-row inventory and Owner-operated triage runbook. The implementation team must not choose legacy row outcomes.
5. Identify only an isolated, explicitly permitted fixture/test dataset. Prove backup/restore before migration rehearsal; do not access Alpha/production.
6. Implement 0085 as an atomic migration with full snapshot revalidation, root archival/mapping, S0–S12 and A1–A11 assertions.
7. Prove READ COMMITTED enforcement at every controlled write entry point, fail-closed behavior for other isolation levels, complete rollback and deterministic retry.

**Exit:** migration rehearsal, role/ACL/catalog assertions, snapshot/triage gate and rollback/restore evidence pass in isolated PostgreSQL. Owner data decisions remain separate and explicit.

### Gate 2 — T-B2 Discussion timeline foundation
1. Add the single cross-type timeline sequence and 1:1 anchoring constraints.
2. Implement the privileged append function and remove every app/worker direct-write route.
3. Enforce append-only and immutable fields at database level.
4. Implement opaque cursor validation and stable keyset pagination.
5. Implement idempotent message append and persistent context-reference creation; no reference removal path.

**Exit:** database constraints, function ACLs, append rollback, cross-type ordering, cursor tamper/staleness and stable-pagination tests pass.

### Gate 3 — T-B3 domain and provider API
1. Reconcile Subject ownership, visibility, derivation, current pointer and active-child invariants.
2. Implement abolish and reverse guards with the accepted lock order.
3. Enforce human-confirmed naming as a user-originated fact.
4. Implement provider-owned V0.4 routes, DTOs, status/error envelopes, auth matrix and idempotency exactly against the accepted contract.
5. Explicitly disposition every legacy route: retain with compatibility only where authorized, replace, or retire. No implicit contract drift.

**Exit:** route-by-route accepted HTTP contract matrix and domain invariants pass; no scope/existence leakage.

### Gate 4 — T-B4 worker and anchoring
1. Re-anchor existing Execution and Output relationships to accepted Discussion/Subject semantics.
2. Keep existing DEV-TASK-168 member_team behavior intact unless the accepted baseline explicitly changes it.
3. Route Worker final replies through the same privileged timeline append function.
4. Preserve write_epoch fencing, Output owner/provenance and source bindings.

**Exit:** Worker retries, stale claims, finalization, Output provenance and timeline sequence behavior pass with real database tests.

### Gate 5 — T-B5 complete evidence and regression
1. Map every BT/CT ID from the accepted traceability matrix to an executable test and exact result.
2. Run the full migration, rollback, restore, catalog, ACL and role tests.
3. Run all concurrency tests with independent PostgreSQL sessions; no mocks or serialized substitutes for required race proofs.
4. Run complete cargo nextest, tiered CI and required PA-08 shards; record skipped jobs separately.
5. Capture exact commands, DB version, roles, fixtures, exit codes, counts and exact tested SHA.
6. Re-review the final complete diff at the final SHA, then prepare the separate Owner Acceptance package.

**Exit:** no required BT/CT assertion left unexecuted or unclassified; no BLOCKER/MAJOR open; residual limitations explicitly disclosed; D5 remains a separate Owner decision.

## 5. Immediate next action

The next coding increment remains **T-B0/T-B1 design-to-executable migration foundation**, not additional activation-guard changes. Current source inspection at `ai-pm/master@99134509afce69afc7e01bebadf0f25c8b4d8500` confirms: `append_user_message` locks GoalChat before inserting queued Execution; refresh claim/finalize also locks GoalChat, but `request_cognition_refresh` inserts a refresh row without first locking GoalChat; member-assignment and Worker paths write their own state tables. Therefore G-1 must freeze the execution, refresh and assignment tables in addition to locking all GoalChat rows. Migration numbering is Owner-approved as 0087/0088; no migration file has yet been created. Before implementation, the proposed lock order must be proved with independent PostgreSQL sessions.

## 6. Safety and governance boundary

- DEV-TASK-176 remains In Progress.
- D5 overall technical Owner Acceptance remains DEFERRED.
- PR #94 remains OPEN / Draft / Unmerged.
- No production/Alpha DB connection or mutation, no production data triage, no deployment/release/merge, no frontend work and no DEV-TASK-177 start.
- PR HEAD changes require exact SHA re-pinning and changed-scope review.
- No legacy inactive Subject outcome, ODR provenance or Owner decision fact may be inferred or fabricated.

---
**Disposition:** `T-B0/T-B1 NOT STARTED; T-B2 NOT STARTED; T-B3 PARTIAL; T-B4 LEGACY ONLY; T-B5 PARTIAL`.


## 7. Latest execution update (2026-12-29)

- PR #94 is the active bounded activation candidate; PR #89 is closed as superseded.
- PR #94 exact HEAD `07cfa5b244222bbc27ab29cd882e281bf7b847ef` passed Tiered CI Run `52330776059`. Four Linux full-test shards, doctests, public-registry build/Clippy/migration uniqueness/formatting and Windows mirror-lock checks succeeded. Three affected-closure checks were skipped, not passed.
- PR #94 remains OPEN / Draft / Unmerged at exact HEAD `07cfa5b244222bbc27ab29cd882e281bf7b847ef`. Its body was refreshed to record Owner-approved 0087/0088 numbering and the unproven G0 lock candidate. The code change remains limited to activation guard + PostgreSQL interleaving tests.
- New master inventory shows DEV-TASK-181 PR #91 occupies migration 0086. Owner approved the replacement allocation on 2026-12-29: 0087 = inactive Subject triage preparation; 0088 = formal V0.4 migration. Migration 0086 remains DEV-TASK-181-owned and untouched.
- T-B0/T-B1 remain NOT STARTED. The executable SQL candidate now has a concrete proposed G0 lock order: Owner decision table SHARE → all triage batch rows FOR UPDATE → all Owner decision rows FOR UPDATE → GoalChat table SHARE ROW EXCLUSIVE + all GoalChat rows FOR UPDATE → execution/cognition_refresh/member_assignment tables SHARE → all inactive Subject rows FOR UPDATE. This follows the triage writer's batch→decision→GoalChat→Subject order and covers refresh request creation, which does not lock GoalChat. It is a design candidate only: G0-TOCTOU-01/02 remain OPEN until independent PostgreSQL sessions prove writer-first, migration-first, quiescence detection, and lock-timeout fail-closed behavior. Do not treat documentation or static lock reasoning as proof.
- No migration file has been created in `ai-pm/migrations`; no production/Alpha DB, deployment, merge, or RabbitMQ change was made.


## Owner correction — greenfield boundary (2026-12-29)

AI-PM is pre-production, has no users and has no historical data. This supersedes the earlier legacy-data preservation and inactive-Subject triage assumption for DEV-TASK-176. The 0087 triage-preparation migration is cancelled; there is no 0088 second stage. The formal V0.4 greenfield schema migration is 0087 (0086 remains DEV-TASK-181-owned and untouched). No historical inventory, backup/restore, per-row Owner triage, ODR triage verification, root archival/mapping, triage ledger, migration-wide lock protocol, or G0-TOCTOU-01/02 blocker is required. Keep normal runtime transaction integrity, execution fencing, tenant authorization and only business-required row locks. Implement and validate from an empty database.
