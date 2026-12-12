# DEV-TASK-056 — WS-0 Cross-Repository Contract Ratification and Baseline Closure

- Task ID: `DEV-TASK-056`
- Goal: `DEV-GOAL-001`
- Type: REVIEW + ANALYSIS + DOCUMENTATION
- Status: **In Progress · Authorized (read-only analysis and documentation)**
- Authorization: **Authorized (bounded read-only analysis/documentation only)** — Owner replied `ok` on 2026-12-12 to the explicit recommendation to start DEV-TASK-056. This does not authorize external contact, assignment, implementation, schema/API changes, tests, host operations, filesystem mutation, protocol freeze or destructive action.
- Last Updated: `2026-12-12`
- Owner: Idevance Owner (decision authority); coordinating role TBD
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-056/` — create only when durable execution artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: `DEV-REQ-002`, `DEV-WI-002`, `DEV-TASK-013`, `DEV-TASK-014`, `DEV-PLAN-007`
- Source baseline: dev-ai-om/main@2a379f72da9cc8f5c6347e034c455655225faf4d (2026-12-12); DEV-PLAN-007 at blob `8b4049477e93e2cebf5c1e17c5013c4f53336054`; DEV-DECISION-PACKAGE-006 and -007; DEV-TASK-014 V1.3 design blob `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`

## 1. Objective

Close WS-0 by obtaining explicit contract-owner ratification for the exact cross-repository cleanup identity, lifecycle, release-proof, event, ordering and evidence contracts; reconcile accepted responses into one implementation-neutral conformance baseline. No protocol freeze is part of this Task.

## 2. Scope

- Obtain or record explicit ACCEPT / ACCEPT WITH CHANGES / REJECT responses for AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git capability boundaries.
- Resolve the current unassigned contract-owner roles through explicit Owner designation; do not infer authority from commit authorship or repository permissions.
- Reconcile OR-01…OR-09, DEV-TASK-013 lifecycle decisions, DEV-TASK-014 V1.3, exact source blobs and the response pack; update the owner-to-proof matrix and acceptance scenarios.
- Record unresolved capability gaps, exact source revisions, amendments, evidence requirements and any unsupported cases.

## 3. Non-goals

- No protocol/wire/API/DB freeze.
- No implementation, schema migration, code/test changes, host operations or filesystem mutation.
- No external notifications, GitHub issue assignment or PR creation without separate authorization.
- No claim of independent security review.

## 4. Inputs and constraints

- Cognition context: `docs/cognition/README.md`, `docs/cognition/loading-policy.md`, `docs/cognition/kb.md`, `docs/cognition/project-cognition.md` (ProjC), and `docs/cognition/product-cognition.md` (PC). Load relevant domain objects and target-repository ProjC evidence before execution; record exact revisions.
- Governing design: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md` (exact blob above); lifecycle design `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md`.
- Owner decisions: `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md` and `docs/dev/decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md`.
- Cross-repository baseline and evidence: `docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md`, `docs/dev/reports/DEV-PLAN-007-WS0-contract-owner-ratification-evidence-2026-12-12.md`, response pack and assignment matrix.
- The approved design is a target contract, not proof that current implementations satisfy it. Current platform assessment states V1.3 cleanup is NOT DEMONSTRATED.
- V1 resource scope is Run Worktrees and Runner execution directories only. Repository caches and mirrors are excluded.
- All unknown or unsupported cases fail closed; retain the resource.

## 5. Deliverables

1. Five-role ratification register with exact component/revision and response evidence.
2. Reconciled WS-0 conformance matrix mapping each invariant to authority, enforcing component, observable proof and acceptance scenario.
3. Updated WS-0 baseline, response pack, status board and result index if substantial evidence is produced.

## 6. Acceptance criteria

- [ ] All five contract-owner roles have explicit, attributable dispositions; any unassigned role remains an explicit blocker.
- [ ] Every accepted invariant maps to one authority, one enforcement point and observable evidence; conflicts are resolved or explicitly blocked.
- [ ] Exact source blob/commit references and amendments are recorded; no unsupported capability is described as implemented.
- [ ] WS-0 exit decision is documented separately from protocol freeze and implementation authorization.
- [ ] Evidence is linked to exact commits, PRs, test runs, documents or other durable artifacts.
- [ ] Residual unknowns, limitations and follow-up work are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-013, DEV-TASK-014, DEV-DECISION-PACKAGE-006, DEV-DECISION-PACKAGE-007; current WS-0 evidence and response pack.
- Risks / blockers: contract-owner ratification, platform feasibility, data-preservation gaps and authorization boundaries; see stop conditions below.

## 8. Authorization boundary

- Authorized actions: Read-only inspection of current repository contracts; reconcile source evidence; prepare/update WS-0 conformance and ratification records in `dev-ai-om` documentation. No external contact or assignment.
- Prohibited actions: implementation, source changes, API/DB schema changes or migrations, tests that mutate filesystems, host operations, physical cleanup, protocol freeze, external notifications, agent assignment/dispatch, PR merge, release and deployment unless separately authorized in writing.
- Authorization source: Owner statement on 2026-12-12 that V1.3/WS-0 decisions may serve as the formal implementation design baseline, followed by `ok` in response to the explicit recommendation to start DEV-TASK-056. Interpreted narrowly as read-only analysis/documentation for WS-0.
- Stop conditions: Any owner role lacks explicit designation; contract owners disagree on identity/event/proof semantics; platform capability is asserted without evidence; or resolution requires a new Owner decision.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Coordinating assistant | Registered as Proposed / Not Authorized; no dispatch or implementation | This Task record; DEV-PLAN-007 |

## 10. Status log

- 2026-12-12: Created as **Proposed / Not Authorized**. Owner approved the design baseline and requested Task registration; no implementation, test, protocol freeze or host-operation authorization was granted.
- 2026-12-12: Owner replied `ok` to starting WS-0. Status advanced to **In Progress · Authorized (read-only analysis/documentation)**. Five contract-owner designations and ratifications remain pending; no external notifications or assignments were made.
- 2026-12-12: Refreshed exact source evidence across AI-PM, SEM, Windows Runner and Linux Runner. Interim conclusion: current sources do not demonstrate V1.3 end-to-end filesystem cleanup capability; all five contract-owner roles remain unassigned and unratified. See [interim source reconciliation report](../reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md).

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and required Owner acceptance is recorded. For WS-7, independent reviewer identity and exact reviewed commit set are mandatory.
