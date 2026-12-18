# DEV-TASK-062 — WS-6 Cross-Platform Conformance, Fault Injection and Recovery

- Task ID: `DEV-TASK-062`
- Goal: `DEV-GOAL-001`
- Type: VALIDATION + REVIEW + DOCUMENTATION
- Status: **Proposed**
- Authorization: **Not Authorized** — task registration and design approval do not authorize execution
- Last Updated: `2026-12-12`
- Owner: Idevance Owner (decision authority); coordinating role TBD
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-062/` — create only when durable execution artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: `DEV-REQ-002`, `DEV-WI-002`, `DEV-TASK-013`, `DEV-TASK-014`, `DEV-PLAN-007`
- Source baseline: dev-ai-om/main@2a379f72da9cc8f5c6347e034c455655225faf4d (2026-12-12); DEV-PLAN-007 at blob `8b4049477e93e2cebf5c1e17c5013c4f53336054`; DEV-DECISION-PACKAGE-006 and -007; DEV-TASK-014 V1.3 design blob `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`

## 1. Objective

Demonstrate integrated V1.3 lifecycle correctness across AI-PM, SEM, Windows Runner, Linux Runner and Git preservation using reproducible exact-head conformance and failure-recovery evidence.

## 2. Scope

- Build shared protocol/state-machine conformance suite and Windows/Linux acceptance suites.
- Test races in issuance/reservation, claim fencing, consume/revoke, process exit, writer admission, manifest freeze, handle/descriptor escape, hard-link aliasing and concurrent mutation.
- Inject crashes at every durable journal boundary including each per-entry unlink.
- Test duplicate/reordered/lost SEM messages, issuer outage, Runner restart, stale generation and reconciliation.
- Prove fail-closed behavior for unsupported capabilities and incomplete evidence; archive exact commands, OS/filesystem config, raw results and checksums.

## 3. Non-goals

- No tests against live user data or production workspaces without separate explicit environment authorization.
- No test may perform destructive mutation outside isolated disposable fixtures.
- No substitute simulation for actual platform evidence unless explicitly labeled and accepted as such.

## 4. Inputs and constraints

- Cognition context: `docs/cognition/README.md`, `docs/cognition/loading-policy.md`, `docs/cognition/kb.md`, `docs/cognition/project-cognition.md` (ProjC), and `docs/cognition/product-cognition.md` (PC). Load relevant domain objects and target-repository ProjC evidence before execution; record exact revisions.
- Governing design: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md` (exact blob above); lifecycle design `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md`.
- Owner decisions: `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md` and `docs/dev/decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md`.
- Cross-repository baseline and evidence: `docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md`, `docs/dev/reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md`, unified response aid and component evidence matrix.
- The approved design is a target contract, not proof that current implementations satisfy it. Current platform assessment states V1.3 cleanup is NOT DEMONSTRATED.
- V1 resource scope is Run Worktrees and Runner execution directories only. Repository caches and mirrors are excluded.
- All unknown or unsupported cases fail closed; retain the resource.

## 5. Deliverables

1. Shared and platform-specific conformance suites.
2. Fault-injection and recovery evidence package with exact commits/configurations/results/checksums.
3. Gap matrix and reproducible run instructions.

## 6. Acceptance criteria

- [ ] WS-1 through WS-5 exact candidate commits are available and individually reviewed.
- [ ] All mandatory scenarios pass on supported OS/filesystem configurations; unsupported configurations fail closed.
- [ ] Crash/restart and duplicate/reordered message behavior is deterministic.
- [ ] Evidence is reproducible and tied to exact commits; all skips and environment failures are explained.
- [ ] No P0/P1/P2 defect remains unresolved before WS-7.
- [ ] Evidence is linked to exact commits, PRs, test runs, documents or other durable artifacts.
- [ ] Residual unknowns, limitations and follow-up work are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-057 through DEV-TASK-061; disposable isolated test environments; separate authorization for any host-level destructive test.
- Risks / blockers: unified Owner contract confirmation, platform capability sign-off, data-preservation gaps and separate destructive-test authorization; see stop conditions below.

## 8. Authorization boundary

- Authorized actions: Task registration only. No execution actions are currently authorized.
- Prohibited actions: implementation, source changes, API/DB schema changes or migrations, tests that mutate filesystems, host operations, physical cleanup, protocol freeze, external notifications, agent assignment/dispatch, PR merge, release and deployment unless separately authorized in writing.
- Authorization source: Owner statement on 2026-12-12 that V1.3/WS-0 decisions may serve as the formal implementation design baseline and that follow-up Tasks should be created. This authorizes registration only, not execution.
- Stop conditions: Tests require live user data, evidence is not reproducible, skip masks a required invariant, or platform configurations cannot be isolated.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Coordinating assistant | Registered as Proposed / Not Authorized; no dispatch or implementation | This Task record; DEV-PLAN-007 |

## 10. Status log

- 2026-12-12: Created as **Proposed / Not Authorized**. Owner approved the design baseline and requested Task registration; no implementation, test, protocol freeze or host-operation authorization was granted.

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and required Owner acceptance is recorded. For WS-7, independent reviewer identity and exact reviewed commit set are mandatory.
