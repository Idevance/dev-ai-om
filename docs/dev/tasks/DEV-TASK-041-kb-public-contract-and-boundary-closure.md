# DEV-TASK-041 — KB Public Contract and Boundary Closure

- Task ID: `DEV-TASK-041`
- Goal: `DEV-GOAL-001`
- Type: ANALYSIS + DESIGN + REVIEW
- Status: **Proposed**
- Authorization: **Not Authorized** — registration is not dispatch authorization
- Last Updated: `2026-12-09`
- Owner: KB architecture
- Execution Links: None
- Result Directory: `result/DEV-TASK-041/`
- Related: DEV-TASK-035, DEV-TASK-031, DEV-TASK-027, DEV-TASK-030, DEV-TASK-036, DEV-TASK-040
- Source baseline: dev-ai-om main `ab74e25dd49b9293fe4303752f405fa9a1654a4f`

## 1. Objective

Close the public API, event, identity, authorization, retrieval, error and typed-reference contracts required for an independently deployable KB service.

## 2. Scope

- Reconcile accepted KB authority/Team-sharing decisions and cross-domain object contracts.
- Define stable public asset/revision IDs, request/response envelopes, pagination and errors.
- Define human vs Agent/Runner caller identity and Team/Tenant/Project scope validation.
- Define KB-only retrieval/evidence contract and how AI-PM's unified retrieval facade consumes it.
- Define durable events, schema versioning, idempotency, replay and reconciliation semantics.
- Define API compatibility/versioning and contract test fixtures.

## 3. Non-goals

- No service implementation or repository creation.
- No schema migration, data movement, credential provisioning or deployment.
- No changes to PC/ProjC domain ownership.

## 4. Inputs and constraints

- DEV-TASK-035 accepted outputs are required for KB lifecycle and Team sharing.
- DEV-TASK-031/036 cross-domain and repository contracts must be reconciled.
- Existing API paths and RetrievalPort are evidence, not automatically the target contract.
- Fail closed on unknown domains, wrong Team/Tenant, unsupported revision or caller scope.

## 5. Deliverables

1. Versioned OpenAPI specification and event schema set.
2. Stable ID and typed KB reference specification.
3. Authorization and caller-context contract.
4. Retrieval/evidence and failure/degraded-mode contract.
5. Independent review report and acceptance mapping.

## 6. Acceptance criteria

- [ ] No consumer requires direct access to KB tables or internal crates.
- [ ] Exact revision and provenance survive all public responses.
- [ ] Team-wide human access and Agent Project isolation are testable from contract fixtures.
- [ ] Events are replayable hints; direct source reads remain the correctness path.
- [ ] Cross-domain refs preserve owner domain and do not grant access.
- [ ] DEV-TASK-035/031/036 dependencies are explicitly reconciled.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-035; DEV-TASK-031; DEV-TASK-027/030; DEV-TASK-036.
- Risk: upstream tasks may change contracts; do not freeze incompatible assumptions.

## 8. Authorization boundary

- Authorized actions: None until activated.
- Prohibited: source changes, repository creation, schema/data operations, merge/release/deployment.
- Activation requires explicit Owner authorization after dependencies are accepted or formally dispositioned.

## 9. Execution and evidence

None — not dispatched.

## 10. Status log

- 2026-12-09: Created **Proposed / Not Authorized**.

## 11. Completion / closure

Requires independent review and Owner acceptance.
