# DEV-TASK-176 — Backend Source Preflight

- **Date:** 2026-12-27
- **Task:** DEV-TASK-176 / [Issue #72](https://github.com/Idevance/dev-ai-om/issues/72)
- **Repository:** [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- **Verified master:** `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- **Implementation branch:** `feat/dev-task-176-hci01-v04-backend`
- **Branch base / current head:** `05cbe10f7d5f5ba563361345653bb682d8cdc5db` (created; no implementation commits yet)

## 1. Baseline and migration inventory

- Repository default branch is `master`.
- Current `master` resolves to `05cbe10f7d5f5ba563361345653bb682d8cdc5db`, identical to the historical source-audit baseline pinned in DEV-TASK-174. No drift at preflight.
- `migrations/` contains sequential migration files through **0083**. Highest Goal-chat migration is `0083_goal_chat_member_collaboration.sql`. Neither 0084 nor 0085 exists on this base.
- Existing Goal-chat migration family:
  - `0076_goal_chat.sql`
  - `0077_goal_chat_cognition_digest.sql`
  - `0078_goal_chat_domain_context.sql`
  - `0083_goal_chat_member_collaboration.sql`
- The exact migration inventory was read from the GitHub tree at the pinned commit; it is not inferred from the prior design report.

## 2. Existing implementation surface

- Application modules under `crates/pm-application/src/goal_chat/`: `activation.rs`, `cognition.rs`, `discovery.rs`, `domain_object.rs`, `execution.rs`, `fingerprint.rs`, `lifecycle.rs`, `member.rs`, `mod.rs`, `ops.rs`, `orchestration.rs`, `refresh.rs`, `workspace.rs`.
- HTTP provider: `apps/pm-api/src/pm_goal_chat.rs`.
- Existing worker integration: `apps/ai-pm-worker/src/main.rs`; current Goal-chat worker loop is configured with 1500ms polling and concurrency limit 3 (source comment identifies DEV-TASK-168).
- Existing focused tests at this commit:
  - API: `apps/pm-api/tests/pm_goal_chat.rs`, `pm_goal_chat_domain_context.rs`, `pm_goal_chat_s3.rs`, `pm_goal_chat_s45.rs`.
  - Application: `crates/pm-application/tests/goal_chat_cognition_refresh.rs`, `goal_chat_domain_context.rs`, `goal_chat_execution.rs`, `goal_chat_member_team.rs`.
- The current API module still contains the older Subject-message read shape; it is an implementation surface to be reconciled to the accepted timeline API, not a contract authority.

## 3. Open PR / protected work

- PR #82 remains OPEN: `feat/goal-chat-alpha-subject-adjustments` → `feat/goal-chat-alpha-s1-foundation`, head `8c22f543fd294fd4e29680a9c8bde59bd81fae5f`.
- DEV-TASK-176 explicitly prohibits touching PR #82 or its branch. It is recorded only as a separate existing artifact.

## 4. Repository policy conflict and Owner-specific resolution

- `AGENTS.md` §1 and `docs/architecture/engineering-lifecycle-policy.md` default to Greenfield: no historical production data and no unnecessary migration/compatibility work for never-released behavior.
- The Owner explicitly accepted U-5 Option A for this Task: preserve/map the existing Alpha/local GoalChat dataset, with inventory + backup and explicit per-row Owner triage for every legacy inactive Subject.
- DEV-TASK-176 therefore records a **narrow task-specific exception** only for the identified Owner-approved Alpha/local dataset. It does not authorize production data access, broad compatibility layers, dual writes, or migration of unrelated legacy behavior.
- The actual Alpha/local dataset identity, location, owner, access boundary, row inventory and backup are **not yet verified**. Do not connect to or mutate any Alpha/production DB. Before any data-specific migration rehearsal, identify the permitted isolated test source/fixture and stop if the Owner-approved dataset boundary is ambiguous.

## 5. Verification classification

| Item | Result |
|---|---|
| Master baseline read | PASS — exact SHA recorded |
| Migration inventory | PASS — max 0083; 0084/0085 absent |
| Branch creation | PASS — branch exists at exact base |
| PR #82 boundary | PASS — read-only status confirmed; untouched |
| PostgreSQL connection / migration execution | NOT RUN |
| Test suite / CI | NOT RUN |
| Alpha/local data inventory / backup | NOT RUN — environment not identified/authorized for access |

No migration or test is claimed to have passed. This report is a source preflight only.
