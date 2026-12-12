# DEV-TASK-061 — WS-5 Content Inventory and Git Preservation Capability

- Task ID: `DEV-TASK-061`
- Goal: `DEV-GOAL-001`
- Type: DESIGN + IMPLEMENTATION + VALIDATION + REVIEW
- Status: **Proposed**
- Authorization: **Not Authorized** — task registration and design approval do not authorize execution
- Last Updated: `2026-12-12`
- Owner: Idevance Owner (decision authority); coordinating role TBD
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-061/` — create only when durable execution artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: `DEV-REQ-002`, `DEV-WI-002`, `DEV-TASK-013`, `DEV-TASK-014`, `DEV-PLAN-007`
- Source baseline: dev-ai-om/main@2a379f72da9cc8f5c6347e034c455655225faf4d (2026-12-12); DEV-PLAN-007 at blob `8b4049477e93e2cebf5c1e17c5013c4f53336054`; DEV-DECISION-PACKAGE-006 and -007; DEV-TASK-014 V1.3 design blob `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`

## 1. Objective

Provide complete, evidence-backed content preservation classification for Run Worktrees and Runner execution directories so cleanup cannot destroy unaccepted or protected work.

## 2. Scope

- Define resource-kind-specific manifest and completeness proof.
- Cover tracked/staged, untracked/ignored, nested repositories, submodules, LFS, local unpushed commits, remote divergence, base/branch lineage, external artifacts and business holds.
- Define immutable worktree_id ownership and bind Git identity to AI-PM resource identity/generation without conflating path or branch names with identity.
- Define conservative preservation capability levels, evidence freshness, manifest digest, mutation detection and final revalidation.
- Provide cross-platform fixtures for links, nested repositories, inaccessible entries and changing trees.

## 3. Non-goals

- Do not classify unknown/unsupported content as safe to delete.
- No repository cache/mirror cleanup in V1.
- No implementation before WS-0 and DEV-TASK-013 lifecycle decisions are reconciled and separately authorized.

## 4. Inputs and constraints

- Cognition context: `docs/cognition/README.md`, `docs/cognition/loading-policy.md`, `docs/cognition/kb.md`, `docs/cognition/project-cognition.md` (ProjC), and `docs/cognition/product-cognition.md` (PC). Load relevant domain objects and target-repository ProjC evidence before execution; record exact revisions.
- Governing design: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md` (exact blob above); lifecycle design `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md`.
- Owner decisions: `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md` and `docs/dev/decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md`.
- Cross-repository baseline and evidence: `docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md`, `docs/dev/reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md`, unified response aid and component evidence matrix.
- The approved design is a target contract, not proof that current implementations satisfy it. Current platform assessment states V1.3 cleanup is NOT DEMONSTRATED.
- V1 resource scope is Run Worktrees and Runner execution directories only. Repository caches and mirrors are excluded.
- All unknown or unsupported cases fail closed; retain the resource.

## 5. Deliverables

1. Owner-confirmed Git/content preservation contract and capability matrix, including stash/reflog-only objects/in-progress Git operations and linked-worktree Git topology.
2. Manifest schema/implementation and cross-platform fixtures.
3. Evidence for content classes and conservative downgrade/refusal behavior.

## 6. Acceptance criteria

- [ ] Every content class in V1 scope has an authoritative inventory source and preservation disposition.
- [ ] Immutable worktree_id and Git lineage are evidenced; paths/branches are not substituted for identity.
- [ ] Unknown, inaccessible, changing or unsupported content makes the whole resource Held/NotEligible.
- [ ] Manifest freshness and mutation revalidation are deterministic.
- [ ] Independent review confirms no content-loss gap in the supported capability set.
- [ ] Evidence is linked to exact commits, PRs, test runs, documents or other durable artifacts.
- [ ] Residual unknowns, limitations and follow-up work are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-056; DEV-TASK-013; WS-1 resource identity contract; WS-3/4 platform enforcement boundaries; separate Owner authorization.
- Risks / blockers: R-1 Git internal-state/topology coverage, unified Owner confirmation, platform-specific capability limits and data-preservation evidence; see stop conditions below.

## 8. Authorization boundary

- Authorized actions: Task registration only. No execution actions are currently authorized.
- Prohibited actions: implementation, source changes, API/DB schema changes or migrations, tests that mutate filesystems, host operations, physical cleanup, protocol freeze, external notifications, agent assignment/dispatch, PR merge, release and deployment unless separately authorized in writing.
- Authorization source: Owner statement on 2026-12-12 that V1.3/WS-0 decisions may serve as the formal implementation design baseline and that follow-up Tasks should be created. This authorizes registration only, not execution.
- Stop conditions: Any content class cannot be inventoried/preserved reliably; worktree identity lacks authoritative owner; unsupported content is treated as safe.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Coordinating assistant | Registered as Proposed / Not Authorized; no dispatch or implementation | This Task record; DEV-PLAN-007 |

## 10. Status log

- 2026-12-12: Created as **Proposed / Not Authorized**. Owner approved the design baseline and requested Task registration; no implementation, test, protocol freeze or host-operation authorization was granted.

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and required Owner acceptance is recorded. For WS-7, independent reviewer identity and exact reviewed commit set are mandatory.


- 2026-12-12: DEV-REVIEW-023 R-1 adds mandatory coverage for stash entries/reflogs, reflog-only/dangling objects, in-progress Git operations, Worktree administration metadata and linked-worktree common Git directory/object-database/ref topology. Any undeclared Git internal state is Unknown and retained; clean `git status` is insufficient.
