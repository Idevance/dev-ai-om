# DEV-TASK-043 — PR #55 Exact-Head Independent Final Review

- Task ID: `DEV-TASK-043`
- Type: `REVIEW + VALIDATION + DOCUMENTATION`
- Status: **In Progress**
- Authorization: **Authorized** — read-only independent review and task-scoped documentation only; no code edits, PR review submission, approval, merge, deployment or release
- Last Updated: `2026-12-09`
- Priority: P1 (required before DEV-TASK-038 acceptance / merge decision)
- Related: DEV-TASK-038, DEV-TASK-030, DEV-TASK-040, DEV-TASK-041, DEV-TASK-042
- Execution Links:
  - PR: [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55)
  - Review baseline HEAD: `413d2fffcf568a8e51d43f077c7b198f08b134cc`
  - Base: `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`

## Objective

Perform an independent, exact-HEAD review of the full TEAM-COLLAB-GREENFIELD implementation in PR #55, separate from implementer reports and CI status. Determine whether the implementation satisfies the approved Team ownership, Team-wide human collaboration, explicit machine-grant, tenant-isolation and governance contracts, and whether any P0/P1 issue blocks Owner acceptance.

## Review plan

1. **Data model and migrations** — Project owning-Team NOT NULL/FKs, tenant composite anchors, Product/Team relationships, migration ordering, Greenfield assumptions, fixture anchors and 0066 execution lockdown.
2. **Authorization primitives** — TrustedHuman vs ExplicitGrant routing, active membership, tenant scoping, soft-delete/archive behavior, Team owner/lifecycle authority, and default-deny behavior.
3. **REST coverage** — enumerate changed handlers and SQL read/write paths; verify no project-ID-only bypass, cross-tenant leakage, missing owning-Team checks, or actor spoofing.
4. **MCP / execution boundaries** — authentication principal provenance, client credentials, device claims, permission gates, human-decision channels, and ordinary Agent write/read grants.
5. **Governance domains** — requirements, PC, ProjC, interaction and knowledge confirmation consistency; record unresolved design questions in DEV-TASK-041/042 rather than silently expanding scope.
6. **Frontend contract** — Project Team selection, Product creation/ownership, member responsibility semantics, settings and API shape alignment.
7. **Tests and CI** — exact-head checks, meaningful negative cases, regression coverage and discrepancies between reported and actual coverage.
8. **Final result** — findings ranked P0/P1/P2/P3 with file/line evidence, residual risks, acceptance recommendation, and explicit Owner decision gates.

## Review rules

- Review the exact HEAD above; if PR head changes, stop and re-baseline before continuing.
- Treat source and tests as untrusted evidence; independently inspect critical implementation paths.
- Do not infer correctness from CI green or PR mergeability.
- Do not modify source or tests. Findings that require changes must first be registered as a DEV-TASK and designed before any Fix.
- Do not submit an approving GitHub review. This is an advisory independent review for the Owner.
- Do not approve or merge PR #55.

## Acceptance criteria

- [ ] All review-plan areas inspected or explicitly marked not reviewed with reason.
- [ ] Findings include exact file/line references and impact.
- [ ] P0/P1 findings either absent or tracked through separately authorized Tasks.
- [ ] CI and frontend queued status reconciled at exact HEAD.
- [ ] Final recommendation clearly distinguishes code review, Task acceptance and merge authorization.
- [ ] Owner receives the final report and retains merge decision.

## Status log

- 2026-12-09: Registered and activated read-only exact-head review after Owner instruction to continue. No code write or PR lifecycle action authorized.
