# DEV-TASK-059 — WS-3 Windows Runner Resource Boundary and Cleanup Journal

- Task ID: `DEV-TASK-059`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW
- Status: **Proposed**
- Authorization: **Not Authorized** — task registration and design approval do not authorize execution
- Last Updated: `2026-12-12`
- Owner: Idevance Owner (decision authority); coordinating role TBD
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-059/` — create only when durable execution artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: `DEV-REQ-002`, `DEV-WI-002`, `DEV-TASK-013`, `DEV-TASK-014`, `DEV-PLAN-007`
- Source baseline: dev-ai-om/main@2a379f72da9cc8f5c6347e034c455655225faf4d (2026-12-12); DEV-PLAN-007 at blob `8b4049477e93e2cebf5c1e17c5013c4f53336054`; DEV-DECISION-PACKAGE-006 and -007; DEV-TASK-014 V1.3 design blob `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`

## 1. Objective

Implement a Windows-specific V1.3 cleanup boundary capable of proving exact resource identity, mutation exclusion, handle non-escape, safe inventory, hard-link accounting and crash-safe deletion; otherwise fail closed.

## 2. Scope

- Bind cleanup to canonical resource_id/resource_generation and exact local materialization identity.
- Establish per-resource writer-admission closure and process/helper/broker containment.
- Prove writable-handle non-escape including inheritance, duplication and transfer; defend reparse points and path substitution.
- Implement stable file identity, hard-link inventory/link-count validation and handle-relative/no-follow traversal.
- Implement frozen-manifest revalidation and durable per-entry unlink intent/completion journal with deterministic crash recovery.
- Explicitly refuse unsupported filesystems or unprovable boundary conditions.

## 3. Non-goals

- No use of Directory.Delete(recursive) as the V1.3 safety mechanism.
- No real user data, production workspaces or live-host destructive tests without separate environment authorization.
- No assumption that Job Object process-empty alone proves filesystem safety.
- No implementation before WS-0/1/2/5 contracts and Windows capability review.

## 4. Inputs and constraints

- Cognition context: `docs/cognition/README.md`, `docs/cognition/loading-policy.md`, `docs/cognition/kb.md`, `docs/cognition/project-cognition.md` (ProjC), and `docs/cognition/product-cognition.md` (PC). Load relevant domain objects and target-repository ProjC evidence before execution; record exact revisions.
- Governing design: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md` (exact blob above); lifecycle design `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md`.
- Owner decisions: `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md` and `docs/dev/decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md`.
- Cross-repository baseline and evidence: `docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md`, `docs/dev/reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md`, unified response aid and component evidence matrix.
- The approved design is a target contract, not proof that current implementations satisfy it. Current platform assessment states V1.3 cleanup is NOT DEMONSTRATED.
- V1 resource scope is Run Worktrees and Runner execution directories only. Repository caches and mirrors are excluded.
- All unknown or unsupported cases fail closed; retain the resource.

## 5. Deliverables

1. Windows capability design and implementation PR(s).
2. Adversarial tests for handle escape, reparse/path substitution, hard links, concurrent mutation and journal crash points.
3. Platform support/refusal matrix and exact-head evidence.

## 6. Acceptance criteria

- [ ] WS-0 unified contract confirmed by the single Owner; WS-1/2/5 integration contracts are reconciled; a separately reviewed Windows capability specification proves mutation exclusion and handle non-escape; separate implementation authorization exists.
- [ ] Every resource mutation is identity-bound and fenced; no unaccounted writable handle can escape.
- [ ] Inventory is complete and stable; hard-link accounting covers aliases outside the resource boundary.
- [ ] Per-entry deletion is journaled and crash-recoverable; unsupported cases refuse safely.
- [ ] Independent Windows capability/security review passes.
- [ ] Evidence is linked to exact commits, PRs, test runs, documents or other durable artifacts.
- [ ] Residual unknowns, limitations and follow-up work are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-056, DEV-TASK-057, DEV-TASK-058, DEV-TASK-061; Windows platform capability review.
- Risks / blockers: unified Owner contract confirmation, R-2 Windows capability evidence, data-preservation gaps and authorization boundaries; see stop conditions below.

## 8. Authorization boundary

- Authorized actions: Task registration only. No execution actions are currently authorized.
- Prohibited actions: implementation, source changes, API/DB schema changes or migrations, tests that mutate filesystems, host operations, physical cleanup, protocol freeze, external notifications, agent assignment/dispatch, PR merge, release and deployment unless separately authorized in writing.
- Authorization source: Owner statement on 2026-12-12 that V1.3/WS-0 decisions may serve as the formal implementation design baseline and that follow-up Tasks should be created. This authorizes registration only, not execution.
- Stop conditions: Any handle/descriptor escape, unaccounted writer, incomplete inventory, unsupported filesystem semantics, or non-deterministic crash recovery.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Coordinating assistant | Registered as Proposed / Not Authorized; no dispatch or implementation | This Task record; DEV-PLAN-007 |

## 10. Status log

- 2026-12-12: Created as **Proposed / Not Authorized**. Owner approved the design baseline and requested Task registration; no implementation, test, protocol freeze or host-operation authorization was granted.

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and required Owner acceptance is recorded. For WS-7, independent reviewer identity and exact reviewed commit set are mandatory.


- 2026-12-12: DEV-REVIEW-023 R-2 explicitly blocks destructive Windows enforcement until a separately reviewed capability specification and evidence prove per-resource mutation exclusion and writable-handle non-escape. Non-destructive capability analysis may proceed under its own scope; do not relax the provisioning boundary.

- 2026-12-12: Non-destructive capability evidence preparation is documented in [DEV-PLAN-007-R2 Windows/Linux Platform Capability Evidence Plan](../plans/DEV-PLAN-007-R2-windows-linux-platform-capability-evidence-plan.md). This is a documentation artifact only; Windows probes/tests, service/ACL changes, host operations and destructive enforcement remain unauthorized. R-2 requires independent Windows evidence for mutation exclusion and writable-handle non-escape.
