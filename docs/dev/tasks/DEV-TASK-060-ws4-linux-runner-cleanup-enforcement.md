# DEV-TASK-060 — WS-4 Linux Runner Resource Boundary and Cleanup Journal

- Task ID: `DEV-TASK-060`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW
- Status: **Proposed**
- Authorization: **Not Authorized** — task registration and design approval do not authorize execution
- Last Updated: `2026-12-12`
- Owner: Idevance Owner (decision authority); coordinating role TBD
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-060/` — create only when durable execution artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: `DEV-REQ-002`, `DEV-WI-002`, `DEV-TASK-013`, `DEV-TASK-014`, `DEV-PLAN-007`
- Source baseline: dev-ai-om/main@2a379f72da9cc8f5c6347e034c455655225faf4d (2026-12-12); DEV-PLAN-007 at blob `8b4049477e93e2cebf5c1e17c5013c4f53336054`; DEV-DECISION-PACKAGE-006 and -007; DEV-TASK-014 V1.3 design blob `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`

## 1. Objective

Implement a Linux-specific V1.3 filesystem cleanup boundary separate from cgroup process containment, proving descriptor non-escape, filesystem identity, complete inventory, hard-link accounting and crash-safe deletion.

## 2. Scope

- Bind cleanup to canonical resource_id/resource_generation and exact local materialization identity.
- Establish dedicated filesystem access boundary, mount-boundary handling and writer-admission closure.
- Prove descriptor non-escape including inheritance, duplication, IPC and SCM_RIGHTS transfer.
- Implement descriptor-relative/no-follow traversal and deletion with inode/device identity revalidation.
- Implement hard-link inventory/link-count validation and durable per-entry unlink journal/recovery.
- Refuse unsupported filesystems, mount arrangements or identity semantics.

## 3. Non-goals

- Do not treat cgroup v2 populated=0 as filesystem cleanup proof.
- No real user data, production workspaces or live-host destructive tests without separate environment authorization.
- No implementation before WS-0/1/2/5 contracts and Linux capability review.

## 4. Inputs and constraints

- Cognition context: `docs/cognition/README.md`, `docs/cognition/loading-policy.md`, `docs/cognition/kb.md`, `docs/cognition/project-cognition.md` (ProjC), and `docs/cognition/product-cognition.md` (PC). Load relevant domain objects and target-repository ProjC evidence before execution; record exact revisions.
- Governing design: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md` (exact blob above); lifecycle design `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md`.
- Owner decisions: `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md` and `docs/dev/decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md`.
- Cross-repository baseline and evidence: `docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md`, `docs/dev/reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md`, unified response aid and component evidence matrix.
- The approved design is a target contract, not proof that current implementations satisfy it. Current platform assessment states V1.3 cleanup is NOT DEMONSTRATED.
- V1 resource scope is Run Worktrees and Runner execution directories only. Repository caches and mirrors are excluded.
- All unknown or unsupported cases fail closed; retain the resource.

## 5. Deliverables

1. Linux capability design and implementation PR(s).
2. Adversarial descriptor-escape, mount-boundary, hard-link, concurrent mutation and crash-recovery tests.
3. Platform support/refusal matrix and exact-head evidence.

## 6. Acceptance criteria

- [ ] WS-0 unified contract confirmed by the single Owner; WS-1/2/5 integration contracts are reconciled; a separately reviewed Linux capability specification proves mutation exclusion and descriptor non-escape; separate implementation authorization exists.
- [ ] No unaccounted descriptor or writer can mutate the resource during cleanup.
- [ ] Traversal/deletion is descriptor-relative, no-follow and identity-revalidated.
- [ ] Hard-link accounting and journal recovery are deterministic.
- [ ] Independent Linux capability/security review passes.
- [ ] Evidence is linked to exact commits, PRs, test runs, documents or other durable artifacts.
- [ ] Residual unknowns, limitations and follow-up work are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-056, DEV-TASK-057, DEV-TASK-058, DEV-TASK-061; Linux platform capability review.
- Risks / blockers: unified Owner contract confirmation, R-2 Linux capability evidence, data-preservation gaps and authorization boundaries; see stop conditions below.

## 8. Authorization boundary

- Authorized actions: Task registration only. No execution actions are currently authorized.
- Prohibited actions: implementation, source changes, API/DB schema changes or migrations, tests that mutate filesystems, host operations, physical cleanup, protocol freeze, external notifications, agent assignment/dispatch, PR merge, release and deployment unless separately authorized in writing.
- Authorization source: Owner statement on 2026-12-12 that V1.3/WS-0 decisions may serve as the formal implementation design baseline and that follow-up Tasks should be created. This authorizes registration only, not execution.
- Stop conditions: Descriptor escape, unaccounted mount/writer, incomplete inventory, unsupported filesystem semantics, or non-deterministic crash recovery.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Coordinating assistant | Registered as Proposed / Not Authorized; no dispatch or implementation | This Task record; DEV-PLAN-007 |

## 10. Status log

- 2026-12-12: Created as **Proposed / Not Authorized**. Owner approved the design baseline and requested Task registration; no implementation, test, protocol freeze or host-operation authorization was granted.

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and required Owner acceptance is recorded. For WS-7, independent reviewer identity and exact reviewed commit set are mandatory.


- 2026-12-12: DEV-REVIEW-023 R-2 explicitly blocks destructive Linux enforcement until a separately reviewed capability specification and evidence prove per-resource mutation exclusion and writable-descriptor non-escape. Non-destructive capability analysis may proceed under its own scope; do not relax the cgroup/provisioning boundary.

- 2026-12-12: Non-destructive capability evidence preparation is documented in [DEV-PLAN-007-R2 Windows/Linux Platform Capability Evidence Plan](../plans/DEV-PLAN-007-R2-windows-linux-platform-capability-evidence-plan.md). This is a documentation artifact only; probes/tests, kernel/cgroup/host changes and destructive enforcement remain unauthorized. R-2 requires independent Linux evidence for mutation exclusion and writable-descriptor non-escape.
