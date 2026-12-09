# DEV-TASK-049 — Remove Project Member Owner as a Project Administration Grant

- Task ID: `DEV-TASK-049`
- Parent: DEV-TASK-045
- Type: IMPLEMENTATION + TEST
- Status: **Ready**
- Authorization: **Authorized** — Owner explicitly activated DEV-TASK-046/047/049 on 2026-12-09; implementation sequencing and overlap review required
- Last Updated: 2026-12-09
- Execution Links: ai-pm PR #55; baseline must be refreshed before source changes
- Priority: P2
- Baseline: ai-pm PR #55 HEAD `413d2fffcf568a8e51d43f077c7b198f08b134cc` (historical; refresh required)

## Owner-approved rule

A human `project_member.role='owner'` row is responsibility/assignment data only. It does not grant AI Role, execution-policy, Team LLM project-policy or Project Member administration authority. Those settings are administered by the owning-Team Owner.

## Required implementation

- Remove Project Member Owner as a manager authorization fallback from `is_project_manager` and transaction-local `is_manager` where those helpers protect project administration.
- Make project-manager resolution explicitly target the Project's owning Team (join against `project.team_id`) rather than relying on Tenant-wide Team Owner lookup. Preserve and document the V1 one-Team-per-Tenant invariant; target-scoped logic must remain correct if multi-Team tenancy is introduced.
- Audit `principal.is_admin` bypasses in AI Role / AI Policy / Team LLM project handlers. Do not let an any-Team or Tenant-derived admin flag bypass target-Project ownership.
- Preserve responsibility records and non-administrative assignment/reporting behavior.
- Do not change Product Owner authority; DEV-TASK-044 governs it.
- No schema migration unless separately designed and approved.

## Acceptance

- [ ] Owning-Team Owner can administer Project AI Role / execution policy / Project Member management.
- [ ] Project Member Owner without owning-Team Owner membership cannot administer those settings.
- [ ] Ordinary Project Member assignment/reporting behavior remains unchanged.
- [ ] Manager helper is target-Project scoped and future-safe for multi-Team Tenants.
- [ ] Negative and positive tests cover both owning-Team and responsibility-only actors.
- [ ] CI passes.

## Dependencies

DEV-TASK-045 Owner decision and design; DEV-TASK-044 channel boundary must be applied to relevant routes; explicit child activation (satisfied 2026-12-09). Coordinate with DEV-TASK-046 to avoid overlapping authorization-helper changes.

## Execution boundaries

Authorized for bounded implementation, tests, and documentation updates under this Task only. No PR approval/merge/deployment authorization.

## Status log

- 2026-12-09 — Proposed / Not Activated → Ready / Authorized. Owner explicitly instructed activation. Source changes are sequenced after DEV-TASK-046 inventory/overlap analysis to avoid conflicting edits to shared authorization paths.
