# DEV-TASK-058 — WS-2 SEM Cleanup Relay and Release-Completion Evidence

- Task ID: `DEV-TASK-058`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW
- Status: **Proposed**
- Authorization: **Not Authorized** — task registration and design approval do not authorize execution
- Last Updated: `2026-12-12`
- Owner: Idevance Owner (decision authority); coordinating role TBD
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-058/` — create only when durable execution artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: `DEV-REQ-002`, `DEV-WI-002`, `DEV-TASK-013`, `DEV-TASK-014`, `DEV-PLAN-007`
- Source baseline: dev-ai-om/main@2a379f72da9cc8f5c6347e034c455655225faf4d (2026-12-12); DEV-PLAN-007 at blob `8b4049477e93e2cebf5c1e17c5013c4f53336054`; DEV-DECISION-PACKAGE-006 and -007; DEV-TASK-014 V1.3 design blob `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`

## 1. Objective

Implement SEM's opaque cleanup relay and authoritative bound/unbound release-completion evidence projection without transferring cleanup authorization authority from AI-PM.

## 2. Scope

- Implement transport-neutral cleanup event relay with exact correlation identifiers and durable delivery/replay semantics.
- Represent release request accepted, in progress, uncertain, terminal success and terminal failure as distinct states.
- For bound release, correlate exact release_id, execution_id and binding_epoch with authenticated Runner process/containment-empty evidence.
- For unbound release, require exact unbound_release_applied evidence correlated to dispatch_fence_id.
- Enforce durable receiver inbox before ACK, producer-scoped ordering, deduplication and conflict handling.

## 3. Non-goals

- SEM must not issue, widen, consume or decide AI-PM cleanup authorization.
- HTTP 202, transport ACK, NotFound or request acceptance must not count as release completion.
- No filesystem inspection or cleanup execution in SEM.
- No protocol/schema/code change before unified Owner confirmation of the exact WS-0 contract and separate authorization.

## 4. Inputs and constraints

- Cognition context: `docs/cognition/README.md`, `docs/cognition/loading-policy.md`, `docs/cognition/kb.md`, `docs/cognition/project-cognition.md` (ProjC), and `docs/cognition/product-cognition.md` (PC). Load relevant domain objects and target-repository ProjC evidence before execution; record exact revisions.
- Governing design: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md` (exact blob above); lifecycle design `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md`.
- Owner decisions: `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md` and `docs/dev/decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md`.
- Cross-repository baseline and evidence: `docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md`, `docs/dev/reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md`, unified response aid and component evidence matrix.
- The approved design is a target contract, not proof that current implementations satisfy it. Current platform assessment states V1.3 cleanup is NOT DEMONSTRATED.
- V1 resource scope is Run Worktrees and Runner execution directories only. Repository caches and mirrors are excluded.
- All unknown or unsupported cases fail closed; retain the resource.

## 5. Deliverables

1. SEM relay/release state implementation and contract docs.
2. Durable replay/ordering/idempotency tests and bound/unbound release evidence tests.
3. Exact source/CI evidence and result archive.

## 6. Acceptance criteria

- [ ] WS-0 exact event and release-proof contract confirmed by the single Owner; separate implementation/schema authorization exists.
- [ ] Bound and unbound completion predicates match exact approved identities and authenticated evidence.
- [ ] Request acceptance, uncertain, stale and failure outcomes cannot satisfy completion.
- [ ] SEM remains opaque relay and does not become cleanup authorization authority.
- [ ] Exact-head integration tests and independent review pass.
- [ ] Evidence is linked to exact commits, PRs, test runs, documents or other durable artifacts.
- [ ] Residual unknowns, limitations and follow-up work are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-056; WS-1 shared contract; unified Owner confirmation of AI-PM/SEM/Runner event and release-proof semantics; separate Owner implementation authorization.
- Risks / blockers: unified Owner contract confirmation, OR-03 release-completion implementation/evidence, and authorization boundaries; see stop conditions below.

## 8. Authorization boundary

- Authorized actions: Task registration only. No execution actions are currently authorized.
- Prohibited actions: implementation, source changes, API/DB schema changes or migrations, tests that mutate filesystems, host operations, physical cleanup, protocol freeze, external notifications, agent assignment/dispatch, PR merge, release and deployment unless separately authorized in writing.
- Authorization source: Owner statement on 2026-12-12 that V1.3/WS-0 decisions may serve as the formal implementation design baseline and that follow-up Tasks should be created. This authorizes registration only, not execution.
- Stop conditions: No exact release correlation; process-empty evidence missing or unauthenticated; ACK conflated with completion; relay loses issuer identity.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Coordinating assistant | Registered as Proposed / Not Authorized; no dispatch or implementation | This Task record; DEV-PLAN-007 |

## 10. Status log

- 2026-12-12: Created as **Proposed / Not Authorized**. Owner approved the design baseline and requested Task registration; no implementation, test, protocol freeze or host-operation authorization was granted.

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and required Owner acceptance is recorded. For WS-7, independent reviewer identity and exact reviewed commit set are mandatory.


- 2026-12-12: OR-03 is Owner-approved. Legacy `sem_released_at` remains release-request disposition only; this Task must deliver distinct authoritative bound/unbound release-completion evidence before cleanup eligibility may consume it. HTTP 202, API Ok/NotFound and transport ACK are not completion proof.
