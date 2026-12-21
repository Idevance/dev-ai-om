# DEV-TASK-115 — Goal-chat 1.0 Alpha 实现任务登记与前置核验

Date: 2026-12-21

## Result

**Task activated: In Progress — Authorized (2026-12-21).** Owner explicitly confirmed the summarized Goal-chat 1.0 Alpha implementation Task Candidate. Authorization covers DEV-TASK-115 S0–S5 implementation scope under its boundaries.

## Read-only preflight

| Check | Result | Evidence |
|---|---|---|
| AI-PM latest default-branch commit | `82529535f1356e0e9e5e7954f738a1336a89ca5c` | GitHub recent commit search; matches DEV-TASK-114 source audit |
| Goal-chat implementation branch | No matching branch returned | AI-PM branch search query `goal-chat` |
| DEV-TASK-115 identifier availability | Available | dev-ai-om code/file search returned no match |
| DEV-TASK-116 collision check | No match | dev-ai-om code/file search returned no match |
| V0.2 design disposition | Owner accepted with conditions | DEV-TASK-114 / V0.2 design document |
| Independent design review | PASS WITH CONDITIONS | DEV-TASK-114 V0.2 re-review report |

## Required implementation work

The Task is decomposed into:
- S0 exact source/migration baseline and physical contract;
- S1 persistence/domain foundation;
- S2 commands, queries and OwnerScope authorization;
- S3 durable Execution Worker with fencing;
- S4 Output provenance and sender-side Handoff;
- S5 verification and independent exact-HEAD review.

Candidate Intake receiver implementation is explicitly excluded until its protocol is separately Owner-accepted and implementation-ready. Worker activation/provider calls, migration execution, merge, release and deployment remain separately gated.

## Conditions inherited from DEV-TASK-114 V0.2 re-review

1. Exact PostgreSQL DDL for composite FKs, current_subject initialization, partial unique indexes and user submission identity constraints.
2. Real SQL and concurrency tests for claim/claim, claim/cancel, claim/finalize and lease expiry/reclaim.
3. Canonical request fingerprint serialization/version/hash and replay/unknown-commit tests.
4. Transactional proof of GoalChat/MainConversation/Root Subject/current_subject initialization.
5. Re-check the actual AI-PM default-branch HEAD and migration ledger at implementation start.

## Boundary

No AI-PM source, migration, schema, API/DTO, test, configuration or runtime was modified. No database migration, Worker activation, provider invocation, AI-PM branch/PR, merge, release or deployment was performed.

## Activation and remaining gates

Owner explicitly activated DEV-TASK-115 on 2026-12-21. Task status is **In Progress / Authorized**. Before implementation writes, refresh the exact AI-PM default-branch HEAD, migration ledger and related source contracts. Production/shared DB migration execution, Worker runtime activation/provider calls, Candidate Intake receiver implementation, PR merge, release and deployment remain separately gated.

No AI-PM source or migration change is claimed by this activation record.

## Post-activation source preflight — 2026-12-21

- Default branch: `master`.
- Exact HEAD: `82529535f1356e0e9e5e7954f738a1336a89ca5c` (reconfirmed as latest commit).
- Migration ledger: `docs/reference/ai-pm-migration-ledger.md`, blob `9b235f3b4b108d50b43bac982d1d11f4cb5d3a86`.
- Latest ledger entry: `0075_team_device_credential.sql`, blob `5efc652094ae6dbf4490b526738de8f06376e801`.
- Repository code search returned no `0076_` file; this is not a substitute for full tree reconciliation. Migration number must not be assigned until the actual `migrations/` tree and ledger are checked together.
- Created implementation branch [`feat/dev-task-115-goal-chat-alpha`](https://github.com/Idevance/ai-pm/tree/feat/dev-task-115-goal-chat-alpha) from the exact HEAD above.
- Physical PostgreSQL DDL, transaction/API contract and independent design review remain mandatory before implementation source writes.


## S0 physical contract candidate and review — 2026-12-21

- Candidate: [S0 physical contract candidate V0.1](S0-物理契约候选与阻塞项-V0.1.md).
- Adversarial review: [S0 physical contract candidate adversarial review V0.1](S0-物理契约候选对抗性复核-V0.1.md) — **FAIL WITH CONDITIONS** (4 P1, 3 P2).
- Initial P1 review findings: Product OwnerScope authorization predicate (Owner decision now recorded); reproducible submission fingerprint canonicalization; database-level cross-binding of Execution source Message/Subject/Conversation. Authorization TOCTOU/concurrency is OUT OF SCOPE by Owner decision.
- No AI-PM source/migration changes committed. Implementation branch remains at baseline until the physical contract review gate is closed.


## S0 physical contract candidate and review — V0.2 — 2026-12-21

- Owner closed the Product OwnerScope semantic decision: active human Product Member (Owner or Member) + Product `status = normal`; Team membership alone is insufficient; `suspended`/`resuming`/`archived` Product is inaccessible; machine channels default deny.
- [S0 physical contract candidate V0.2](S0-物理契约候选-V0.2.md) is retained as the prior technical candidate. [S0 physical contract candidate V0.3](S0-物理契约候选-V0.3.md) corrects retry-budget assumptions from source evidence, adds the RFC 8785 crate candidate and numeric guardrails, and closes the Handoff completion and Subject lineage wording gaps. V0.3 remains a technical candidate, not frozen.
- [S0 V0.3 source-alignment review](S0-物理契约候选源码对照复核-V0.3.md): Product/Project authorization mapping and Worker retry defaults are partially source-verified; JCS dependency, executable DDL, API/DTO, and Output lineage remain open. This is not an independent exact-content review and does not authorize DDL/API freeze.
- [S0 API/DTO contract candidate V0.1](S0-API-DTO契约候选-V0.1.md) proposes the `/v1/pm/goal-chats` route family and JSON DTO/error conventions. It is not frozen or independently reviewed.
- [S0 PostgreSQL DDL candidate V0.1](S0-postgresql-ddl-candidate-V0.1.sql) is a draft-only SQL artifact for review; it has not been executed and is not a migration.
- [S0 adversarial review V0.2](S0-物理契约候选对抗性复核-V0.2.md): **NOT READY FOR DDL/API FREEZE**. Owner explicitly removed concurrency control from DEV-TASK-115 Alpha scope. F-115-S0-04 is OUT OF SCOPE, not a blocker: Goal-chat performs ordinary request-time authorization checks and does not guarantee strict ordering against concurrent revoke/deactivation. No OwnerScope/principal authorization locks, revoke-vs-request race tests, or strict authorization ordering are required. Ordinary Goal-chat transaction ordering and Worker task-claim/lease correctness remain in scope. Other areas require exact source verification, DDL proof, dependency validation, or semantic refinement.
- Full `Idevance/ai-pm:migrations/` directory listing was inspected on master; latest migration is `0075_team_device_credential.sql`; `0076` is the next candidate only, subject to rechecking the latest implementation baseline before file creation.
- AI-PM implementation branch remains unchanged at baseline. No migration/API/domain implementation, DB execution, Worker activation, provider invocation, Candidate Intake receiver, merge, release or deployment has been performed.


## S0 semantic correction follow-up — 2026-12-21

- [Semantic alignment review and correction record](S0-V0.3-语义对齐补充审查.md): two P1 semantic ambiguities were identified against HCI-01 V0.2 and the accepted Subject visibility contract.
- Physical contract V0.3 corrected Output discovery eligibility: `retained_at IS NOT NULL` is the retention criterion; `draft | confirmed` remains independent maturity metadata and is not an access gate.
- API/DTO V0.1 corrected Message reads to a Subject-scoped route. The server resolves recursive Parent/Fork visibility first, then applies ascending sequence pagination. Raw MainConversation history must not be returned to a Subject-scoped caller.
- DDL candidate V0.1 documents that the retained index/query predicate must not add `maturity = 'confirmed'`.
- These are author-side corrections only. Independent exact-content review is still required; S0 remains NOT FROZEN. No AI-PM implementation writes have started.
- A third interaction-ordering gap was corrected: HCI-01 requires at most one queued/running Execution per Subject. Physical/API/DDL candidates now define a partial unique index and 409 for a new submission while that Subject is busy; idempotent replay is resolved first. This is ordinary interaction correctness, not permission concurrency.

- Owner's exclusion of permission-state-change concurrency remains unchanged and is not a blocker.


## S0 freeze and S1 implementation authorization — 2026-12-21

**Owner authorized the simplified path. S0 is FROZEN FOR GOAL-CHAT 1.0 ALPHA IMPLEMENTATION.** The V0.3 physical contract, API/DTO V0.1 and PostgreSQL DDL candidate are the implementation baseline. This freezes product semantics and structural constraints only; it does not claim that the DDL has been executed or that JCS has compiled/passed vectors.

- S1–S5 implementation is already authorized under DEV-TASK-115. Begin implementation without another design-review gate.
- Move PostgreSQL 16 migration execution/integration validation and JCS dependency lock/compile/RFC 8785 + project golden vectors into implementation CI.
- Perform independent exact-HEAD review against the completed implementation and tests, not as a prerequisite to the first source write.
- Product/Project OwnerScope is checked normally at request time. Permission-state concurrency/TOCTOU fencing and race tests remain OUT OF SCOPE by Owner decision.
- Keep data integrity and interaction correctness: transactionality, idempotency, Subject lineage visibility, one active Execution per Subject, and Worker claim/lease fencing.
- Retry policy: reuse existing configurable Run dispatch defaults initially where technically compatible; do not encode 3/5 as a Goal-chat database/business hard limit.
- Hard boundaries unchanged: no production/shared DB migration execution, no Worker runtime activation/provider calls, no Candidate Intake receiver, no merge/release/deployment.

Next action: implement S1 persistence/domain foundation on Idevance/ai-pm:feat/dev-task-115-goal-chat-alpha.


## S1 implementation started — 2026-12-21

- Reverified implementation branch head before write: `82529535f1356e0e9e5e7954f738a1336a89ca5c`.
- Reconciled the complete `migrations/` tree and migration ledger: latest applied migration was `0075_team_device_credential.sql`; selected `0076` as the next number.
- Created `Idevance/ai-pm:migrations/0076_goal_chat.sql` from the Owner-frozen S0 PostgreSQL DDL candidate, removing the design-only transaction wrapper so SQLx owns migration transaction handling.
- Updated AI-PM migration ledger with 0076 as implementation-in-progress. This does not mean the migration has been executed or validated.
- Migration commit: `b7025a70988497c4453646cc5af7065d8c4395d0`; ledger commit: `417ee5e3ff8be019418243e4732f6327c6a2268f`.
- Pending: PostgreSQL 16 execution/integration tests, Rust API/domain implementation, JCS dependency lock/compile/vector tests. No production/shared DB migration, Worker runtime activation/provider call, Candidate Intake receiver, merge, release or deployment.
