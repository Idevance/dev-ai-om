# DEV-TASK-046 — Integrate AI-PM as a KB Service Consumer

- Task ID: `DEV-TASK-046`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION
- Status: **Proposed**
- Authorization: **Not Authorized**
- Last Updated: `2026-12-09`
- Owner: AI-PM integration
- Execution Links: None
- Result Directory: `result/DEV-TASK-046/`
- Related: DEV-TASK-041, DEV-TASK-042, DEV-TASK-043, DEV-TASK-044, DEV-TASK-045, DEV-TASK-035, DEV-TASK-036
- Source baseline: to be refreshed at activation

## 1. Objective

Make AI-PM consume KB through its public API and remove direct coupling to KB persistence and application internals after verified cutover.

## 2. Scope

- Implement versioned KB client/adapter in AI-PM.
- Replace direct KB table/service access with API calls.
- Keep AI-PM unified retrieval facade while delegating KB-only retrieval to KB.
- Preserve Project session context and validate Team ownership/Project applicability.
- Preserve Memory freshness checks, direct authoritative-source reads and exact evidence references.
- Implement event consumer as an optimization; API reads remain correctness path.
- Add compatibility, E2E, cross-Team/Tenant denial and Agent Project-scope tests.
- Retire legacy direct paths only after consumer inventory and acceptance.

## 3. Non-goals

- No change to AI-PM Task/Delivery, PC or ProjC ownership.
- No widening Agent/Runner permissions.
- No deletion of legacy data or schema before verified migration.
- No production deployment without separate approval.

## 4. Inputs and constraints

- DEV-TASK-041–045 accepted or explicitly dispositioned.
- KB APIs and event contracts are versioned and contract-tested.
- Team-wide human collaboration is not equivalent to Agent access.
- Existing AI-PM cross-domain retrieval must remain explainable and evidence preserving.

## 5. Deliverables

1. AI-PM KB API client and adapter.
2. Unified retrieval integration and compatibility layer.
3. Direct database coupling removal report.
4. E2E/security/contract test evidence.

## 6. Acceptance criteria

- [ ] AI-PM has no direct read/write path to KB-owned tables after cutover.
- [ ] All KB access uses authenticated versioned APIs.
- [ ] PC/ProjC remain independently owned and resolvable.
- [ ] Current/historical citations and Memory freshness are preserved.
- [ ] Human Team-wide access and Agent Project isolation pass E2E tests.
- [ ] Degraded-mode and event replay behavior is tested.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-041–045 and DEV-TASK-035/036.
- Risk: shared transaction assumptions and RetrievalPort semantics may require compatibility staging.

## 8. Authorization boundary

- Authorized actions: None until activated.
- Prohibited: production deployment, schema deletion, data deletion, permission widening, merge/release unless separately authorized.

## 9. Execution and evidence

None — not dispatched.

## 10. Status log

- 2026-12-09: Created **Proposed / Not Authorized**.

## 11. Completion / closure

Requires exact-head independent review, E2E/security evidence and Owner acceptance.
