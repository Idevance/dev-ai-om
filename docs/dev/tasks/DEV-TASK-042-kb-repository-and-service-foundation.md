# DEV-TASK-042 — KB Repository and Service Foundation

- Task ID: `DEV-TASK-042`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + DOCUMENTATION
- Status: **Proposed**
- Authorization: **Not Authorized**
- Last Updated: `2026-12-09`
- Owner: KB engineering
- Execution Links: None
- Result Directory: `result/DEV-TASK-042/`
- Related: DEV-TASK-040, DEV-TASK-041
- Source baseline: to be refreshed at activation

## 1. Objective

Create the dedicated `Idevance/kb` code repository and an independently buildable/testable/deployable modular KB service foundation.

## 2. Scope

- Create repository only after explicit activation; establish license, README, contribution/agent instructions and CI.
- Establish service build, test and packaging boundaries independent of AI-PM workspace.
- Add minimal API/worker entrypoints and health/readiness surfaces.
- Establish KB-owned migration directory and database connection boundary.
- Add contract-test harness and dependency policy.
- Document local development and deployment topology.

## 3. Non-goals

- No production deployment or DNS/routing.
- No real data migration or Git content corpus provisioning.
- No removal of AI-PM KB implementation.

## 4. Inputs and constraints

- DEV-TASK-041 accepted API contracts.
- One modular service first; no microservice decomposition.
- Code repository is distinct from Team content repositories.
- Do not copy AI-PM's full workspace or inherit its database coupling.

## 5. Deliverables

1. `Idevance/kb` repository with initial commit.
2. Buildable API/worker service skeleton and CI.
3. KB-owned migration and contract-test scaffolding.
4. Developer and operations bootstrap docs.

## 6. Acceptance criteria

- [ ] Clean checkout builds and tests without AI-PM workspace.
- [ ] CI runs required checks.
- [ ] No consumer-facing internal crate dependency is required.
- [ ] Service can run against an isolated non-production database.
- [ ] Repository permissions/secrets are least-privilege and documented.
- [ ] No production resources or data are changed.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-041 accepted; explicit Owner authorization to create `Idevance/kb`.
- Risk: premature repo creation can freeze unresolved ownership/contracts.

## 8. Authorization boundary

- Authorized actions: None until activated.
- Prohibited: production deployment, data migration, content repo provisioning, source changes in ai-pm.
- Repository creation requires explicit authorization.

## 9. Execution and evidence

None — not dispatched.

## 10. Status log

- 2026-12-09: Created **Proposed / Not Authorized**.

## 11. Completion / closure

Requires CI evidence and Owner acceptance.
