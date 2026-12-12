# DEV-TASK-057 — WS-1 AI-PM Cleanup Authorization Authority and Reservation Ledger

- Task ID: `DEV-TASK-057`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW
- Status: **Proposed**
- Authorization: **Not Authorized** — task registration and design approval do not authorize execution
- Last Updated: `2026-12-12`
- Owner: Idevance Owner (decision authority); coordinating role TBD
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-057/` — create only when durable execution artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: `DEV-REQ-002`, `DEV-WI-002`, `DEV-TASK-013`, `DEV-TASK-014`, `DEV-PLAN-007`
- Source baseline: AI-PM `master@515e2d1c30dd61e7642d45058529b6fb6e503d34`; `workspace_reclamation.rs@f430ed9e`; `run_cleanup.rs@b3b7815b`; `migrations/0054@513b809d`; V1.3.1 Owner-approved exact text blob `f9b794eee70b30f8a0b8626cf28002c702072ea7` (current record blob `f96b8b4fb41ffeeda0f286bdb6f951b26736de12`); DEV-DECISION-PACKAGE-006/-007

## 1. Objective

Implement the AI-PM business authority for cleanup resources, reservations, opaque online authorization handles, atomic consume/revocation and auditable reconciliation strictly against the exact WS-0 contract revision confirmed by the single Idevance Owner.

## 2. Scope

- Implement canonical resource_id/resource_generation ownership and uniqueness constraints.
- Implement transactional exclusive reservation and opaque online handle lookup/scope validation/expiry/revocation/atomic consume.
- Implement durable reservation/claim lifecycle, cleanup fencing, evidence-driven terminalization and reconciliation states.
- Preserve metadata-only legacy reclamation inventory; prevent repository mirrors/caches from entering V1 destructive eligibility.
- Add audit and failure/restart/idempotency coverage.

## 3. Non-goals

- No SEM or Runner implementation except approved contract integration points.
- No physical cleanup, production/shared DB operation or host access.
- No protocol/schema change before unified Owner confirmation of the exact WS-0 contract and separate protocol/schema implementation authorization.
- No auto-release based only on lease expiry or uncertain state.

## 4. Inputs and constraints

- Cognition context: `docs/cognition/README.md`, `docs/cognition/loading-policy.md`, `docs/cognition/kb.md`, `docs/cognition/project-cognition.md` (ProjC), and `docs/cognition/product-cognition.md` (PC). Load relevant domain objects and target-repository ProjC evidence before execution; record exact revisions.
- Governing design: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md` (exact blob above); lifecycle design `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md`.
- Owner decisions: `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md` and `docs/dev/decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md`.
- Cross-repository baseline and evidence: `docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md`, `docs/dev/reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md`, unified response aid and component evidence matrix.
- The approved design is a target contract, not proof that current implementations satisfy it. Current platform assessment states V1.3 cleanup is NOT DEMONSTRATED.
- Current targeted source evidence: the legacy `workspace_reclamation` row is a metadata inventory, not canonical `resource_id/resource_generation`; legacy `task_run_cleanup.claim_token` is a separate process-cleanup claim, not OR-02 `cleanup_fencing_token`; candidate staging still includes `repository_mirror`, and no V1 cleanup reservation/authorization/consume authority was observed in the inspected paths. See [DEV-TASK-056 evidence report §9](../reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md).
- V1 resource scope is Run Worktrees and Runner execution directories only. Repository caches and mirrors are excluded.
- All unknown or unsupported cases fail closed; retain the resource.

## 5. Deliverables

1. AI-PM implementation PR(s) with migrations only after separately approved schema contract.
2. Transactional invariants and test evidence for issuance, reservation, consume, revoke, fencing and reconciliation.
3. Updated AI-PM ProjC evidence and result archive.

## 6. Acceptance criteria

- [ ] WS-0 exact contract revision confirmed by the single Owner and protocol/schema implementation separately authorized before coding.
- [ ] Duplicate reservations are transactionally prevented; consume has one linearization point; replay/conflict semantics are deterministic.
- [ ] Unknown/uncertain states fail closed and do not release reservations automatically.
- [ ] Legacy mirrors/caches remain excluded at candidate, authorization and enforcement boundaries.
- [ ] Exact-head tests and independent review satisfy task gates.
- [ ] Evidence is linked to exact commits, PRs, test runs, documents or other durable artifacts.
- [ ] Residual unknowns, limitations and follow-up work are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-056; DEV-TASK-013; WS-0 Owner-confirmed identity/event contract; separate Owner implementation and schema authorization.
- Risks / blockers: unified Owner contract confirmation, platform feasibility, data-preservation gaps and authorization boundaries; see stop conditions below.

## 8. Authorization boundary

- Authorized actions: Task registration only. No execution actions are currently authorized.
- Prohibited actions: implementation, source changes, API/DB schema changes or migrations, tests that mutate filesystems, host operations, physical cleanup, protocol freeze, external notifications, agent assignment/dispatch, PR merge, release and deployment unless separately authorized in writing.
- Authorization source: Owner statement on 2026-12-12 that V1.3/WS-0 decisions may serve as the formal implementation design baseline and that follow-up Tasks should be created. This authorizes registration only, not execution.
- Stop conditions: No atomic issuer-side consume; identity/generation ambiguity; legacy mirror can become destructive candidate; unresolved uncertain state can free reservation.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Coordinating assistant | Registered as Proposed / Not Authorized; no dispatch or implementation | This Task record; DEV-PLAN-007 |

## 10. Status log

- 2026-12-12: Created as **Proposed / Not Authorized**. Owner approved the design baseline and requested Task registration; no implementation, test, protocol freeze or host-operation authorization was granted.

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and required Owner acceptance is recorded. For WS-7, independent reviewer identity and exact reviewed commit set are mandatory.

- 2026-12-12: Refreshed AI-PM evidence at `master@515e2d1c`; the legacy workspace ledger and process-cleanup ledger are distinct and neither establishes the V1 canonical resource/reservation/authorization contract. Repository mirrors remain in legacy candidate staging and must be excluded from every V1 destructive layer. Task remains Proposed / Not Authorized.
