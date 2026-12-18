# DEV-TASK-049 — Remove Project Member Owner as a Project Administration Grant

- Task ID: `DEV-TASK-049`
- Parent: DEV-TASK-045
- Type: IMPLEMENTATION + TEST
- Status: **In Review**
- Authorization: **Authorized** — Owner explicitly activated DEV-TASK-046/047/049 on 2026-12-09; implementation sequencing and overlap review required
- Last Updated: 2026-12-09
- Execution Links: [ai-pm PR #55](https://github.com/Idevance/ai-pm/pull/55); implementation commit [`dde41297`](https://github.com/Idevance/ai-pm/commit/dde41297dbf7a2dae4e69a80bdc6e9a910e8d580)
- Priority: P2
- Baseline: ai-pm PR #55 final remediation head `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`

## Owner-approved rule

A human `project_member.role='owner'` row is responsibility/assignment data only. It does not grant AI Role, execution-policy, Team LLM project-policy or Project Member administration authority. Those settings are administered by the owning-Team Owner.

## Required implementation

- Remove Project Member Owner as a manager authorization fallback from `is_project_manager` and transaction-local `is_manager` where those helpers protect project administration.
- Make project-manager resolution explicitly target the Project's owning Team (join against `project.team_id`) rather than relying on Tenant-wide Team Owner lookup. Preserve and document the V1 one-Team-per-Tenant invariant; target-scoped logic must remain correct if multi-Team tenancy is introduced.
- Audit `principal.is_admin` bypasses in AI Role / AI Policy / Team LLM project handlers. Do not let an any-Team or Tenant-derived admin flag bypass target-Project ownership.
- Preserve responsibility records and non-administrative assignment/reporting behavior.
- Do not change Product Owner authority; DEV-TASK-044 governs it.
- No schema migration unless separately designed and approved.

## Execution closeout — 2026-12-10

- Implemented in ai-pm commit [`dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`](https://github.com/Idevance/ai-pm/commit/dde41297dbf7a2dae4e69a80bdc6e9a910e8d580), final HEAD of PR #55.
- `is_project_manager` and transaction-local `is_manager` now resolve authority through the target Project's `team_id` and an active human Owner membership in that Team. The Project Member Owner responsibility-row fallback and Tenant-wide any-Team Owner lookup are removed.
- AI Role, execution-policy, Team LLM project-policy and Project Member write routes now require TrustedHuman and owning-Team Owner authority; `principal.is_admin` no longer bypasses target-Project ownership. Cross-tenant checks remain first and preserve 404.
- Added 5 REST tests and 2 application tests. The REST cases cover owning-Team Owner without a Project Member row, responsibility-only Project Member Owner denial, machine-channel denial, ordinary member read-vs-admin behavior, and revoke/owner-transfer denial with no mutation. The application tests use a controlled two-Team fixture to prove target-Project scoping; this does not claim production multi-Team onboarding is enabled.
- Local validation on the dedicated test database: pm-api affected suites 154/154; service + repository 12/12; workspace library unit tests 333/333.
- Exact-head GitHub CI at PR #55 HEAD `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`: PA-07 SUCCESS (run 349); PA-08 SUCCESS (run 415); Frontend CI run 87 queued at last observation and non-blocking by Owner instruction.

## Acceptance

- [x] Owning-Team Owner can administer Project AI Role / execution policy / Project Member management.
- [x] Project Member Owner without owning-Team Owner membership cannot administer those settings.
- [x] Ordinary Project Member read/assignment behavior remains covered by the regression suite.
- [x] Manager helper is target-Project scoped and future-safe for multi-Team Tenants.
- [x] Negative and positive tests cover owning-Team and responsibility-only actors.
- [x] PA-07/PA-08 CI and focused local suites pass; Frontend queued status is disclosed and non-blocking by Owner instruction.

## Dependencies

DEV-TASK-045 Owner decision and design; DEV-TASK-044 channel boundary must be applied to relevant routes; explicit child activation (satisfied 2026-12-09). Coordinate with DEV-TASK-046 to avoid overlapping authorization-helper changes.

## Execution boundaries

Authorized for bounded implementation, tests, and documentation updates under this Task only. No PR approval/merge/deployment authorization.

## Status log

- 2026-12-09 — Proposed / Not Activated → Ready / Authorized. Owner explicitly activated this Task; implementation was sequenced after DEV-TASK-046 overlap analysis.
- 2026-12-10 — Ready → In Review. Implementation and tests committed at `dde41297`; 154 + 12 + 333 local tests passed. Exact-head PA-07/PA-08 pass; Frontend queued is non-blocking by Owner instruction. Awaiting Task acceptance; no PR approval/merge authority implied.
