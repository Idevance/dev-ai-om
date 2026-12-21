# DEV-TASK-115 — Goal-chat 1.0 Alpha 开发交付文档归档

Date: 2026-12-21

## Result

**Developer handoff package prepared; DEV-TASK-115 is now documentation and acceptance only.**

Owner clarified that AI should not write implementation code. The AI-side responsibility is to consolidate the Goal-chat human-computer interaction requirements, product semantics, acceptance criteria and discussion decisions. The development team owns technical design choices, code, tests, runtime and implementation evidence.

## Primary deliverable

- [HCI-01 Goal-chat 1.0 Alpha — 开发交付要求与验收标准 V1.0](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md)

This is the developer-facing entry point. It contains:
- product goals and non-goals;
- natural-language-first interaction requirements;
- Goal, Subject, Chat/Workspace, Discussion Output and Handoff behavior;
- OwnerScope and authority boundaries;
- HCI-01 through HCI-24 observable acceptance scenarios;
- general quality and evidence requirements;
- developer technical autonomy and change-control rules.

## Supporting design and decision sources

- [HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md) — normative product baseline and original user journeys.
- [HCI-01 Goal-chat 1.0 Alpha 实现准备设计 V0.2](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md) — detailed domain and engineering design reference; Owner accepted with conditions.
- [S0 physical contract V0.3](S0-物理契约候选-V0.3.md) — technical reference for persistence and consistency discussion.
- [S0 API/DTO V0.1](S0-API-DTO契约候选-V0.1.md) — route and DTO technical reference.
- [S0 PostgreSQL DDL candidate](S0-postgresql-ddl-candidate-V0.1.sql) — illustrative DDL candidate only; not a migration and not executed.
- DEV-TASK-093–114 design records, reviews, decision register and Output/Subject interaction records — historical discussion and rationale.

## Owner-confirmed scope decisions

- Goal-chat is an independent domain module inside AI-PM, not a separately deployed microservice.
- Do not use the legacy AI-PM Conversation business implementation as the Goal-chat foundation.
- One unified LLM team interface; Chat + Subject Workspace; natural language first.
- User retains authority over Goal confirmation, Subject decisions, Output retention/adoption, Goal-chat completion/cancellation and Handoff.
- Subject fork visibility and message lineage are product requirements.
- Discussion Output retention is independent of maturity, adoption and handoff.
- AI-PM remains authoritative for Receipt, CUT and formal Task lifecycle.
- Product OwnerScope requires active human + Product Member Owner/Member + Product normal.
- Project OwnerScope interactive/off human access uses active owning-Team membership; other channels need explicit Project Member authorization.
- Permission-state concurrency/TOCTOU fencing is excluded by Owner decision. Ordinary request-time authorization checks remain required.
- Developer team chooses implementation details, as long as product behavior and acceptance criteria remain unchanged.

## Implementation branch cleanup

A draft migration `0076_goal_chat.sql` was briefly added to `Idevance/ai-pm:feat/dev-task-115-goal-chat-alpha` before Owner clarified that AI should not write code. The migration file and corresponding ledger row were subsequently deleted/reverted on that branch:
- migration ledger revert commit: `b3f5fc09a9f796d8187d625763bd0b9200d97db2`
- migration file deletion commit: `ae440892617d956725417d9771584a5f50cef674`

No database migration was executed. The branch is not an implementation deliverable and is not a request for AI to continue coding.

## Task status

- DEV-TASK-115: **In Review — Developer Handoff Ready**.
- Awaiting Owner acceptance of the documentation package.
- Development team implementation is separate and should be assigned/managed by the development team.
- No AI-side code implementation, production/shared DB operation, Worker activation, provider invocation, merge, release or deployment.
