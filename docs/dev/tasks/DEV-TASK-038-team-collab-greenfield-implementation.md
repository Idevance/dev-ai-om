# DEV-TASK-038 — TEAM-COLLAB-GREENFIELD-001 Project-Team Ownership & Team-wide Collaboration

- Task ID: `DEV-TASK-038`
- Type: `IMPLEMENTATION + VALIDATION + DOCUMENTATION`
- Status: **In Progress**
- Authorization: **Authorized** — implementation, validation and task-scoped documentation already explicitly authorized by Owner; merge, deployment, release and shared/production database operations excluded
- Last Updated: `2026-12-09`
- Goal: implement Greenfield Project-Team ownership and Team-wide human collaboration in `Idevance/ai-pm`.
- Execution Links:
  - Implementation PR: [`Idevance/ai-pm#55`](https://github.com/Idevance/ai-pm/pull/55) — **Open / not merged / non-Draft**
  - Branch: `feat/team-wide-collaboration-greenfield`
  - Exact PR head: `f4c566b58ae984db8127e08d4e3b7b60a6552f1a`
  - Base: `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`
  - PR metadata snapshot: 29 commits; 309 changed files; mergeable=true, mergeable_state=unstable. Mergeability is not acceptance.
- Related security follow-up: [DEV-TASK-030](DEV-TASK-030-team-collab-security-boundary-closure.md), [ai-pm#56](https://github.com/Idevance/ai-pm/issues/56). DEV-TASK-030 is a separate Task and remains **Ready / Authorized** until its own security-fix implementation starts.
- Parent design / authority: Owner instruction for `TEAM-COLLAB-GREENFIELD-001`; PR #55 implementation contract and existing execution evidence.

## Objective

Implement the approved Greenfield model:

1. Every Project belongs to exactly one owning Team.
2. Active human members of the owning Team can read, discover and ordinarily collaborate across that Team's Products and Projects.
3. Product/Project member rows represent responsibility, assignment and reporting, not ordinary visibility grants.
4. Product/Project links express business relationships, not authorization.
5. Agent, Runner, API-key, client-credential and Service channels do not inherit human Team-wide access; they use explicit grants.
6. Tenant isolation remains strict.
7. Avoid legacy compatibility layers, object ACLs and unnecessary role matrices.

## Scope and evidence

The PR body records implementation across migrations 0063–0065, authorization primitives, Project creation/lifecycle, governance gates, Product/Link behavior, MCP/retrieval/visualization boundaries, REST and frontend.

The PR body reports:
- pm-api 505/505 targeted/full-suite results excluding three network-dependent `e2e_flow` cases;
- pm-application 670+ targeted tests and separate q10 18/18;
- pm-infrastructure / pm-mcp 13+ tests;
- frontend typecheck, Vitest 1440/1440, lint and production build/release-guard success.
These are implementer-reported evidence, not independent acceptance. Revalidate exact-head CI and review before acceptance. The PR reports three `e2e_flow` cases blocked by unavailable internal GitLab SSH; do not classify them as passing.

## Acceptance gates

- [ ] Exact-head independent review completed; all P0/P1 findings resolved.
- [ ] DEV-TASK-030 security closure accepted before merge recommendation.
- [ ] Migration 0063 existing-database operational precondition documented; no implicit reset/backfill.
- [ ] Current CI and test evidence reconciled against exact PR head.
- [ ] API, migration, authorization and frontend contracts match the approved model.
- [ ] Owner explicitly authorizes merge.
- [ ] After merge, verify master contains the accepted implementation and update this Task to In Review / Completed only after acceptance.

## Authorization boundaries

Allowed: source implementation, tests, isolated disposable local test databases, task-scoped documentation, commits and PR updates.

Not authorized: merge, production access, shared database DDL/DML, reset/recreation of existing databases, deployment, release, or changing credentials/secrets. Any such action requires separate explicit Owner authorization.

## Status log

- 2026-12-09: Registered the active implementation as DEV-TASK-038. PR #55 is Open, non-Draft and unmerged at exact head `f4c566b58ae984db8127e08d4e3b7b60a6552f1a`. Status set to **In Progress** because the implementation is actively executing. Security follow-up is tracked separately by DEV-TASK-030; no merge authority is implied.
