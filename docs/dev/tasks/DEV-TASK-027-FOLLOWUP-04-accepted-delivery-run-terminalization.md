# DEV-TASK-027-FOLLOWUP-04 — Accepted Delivery Run Terminalization

- Task ID: `DEV-TASK-027-FOLLOWUP-04`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + REVIEW`
- Status: **Proposed**
- Authorization: **Not Authorized** — registration only
- Last Updated: `2026-12-09`
- Owner: AI-PM delivery domain
- Execution Links: None — not yet dispatched
- Related Task: [DEV-TASK-027](DEV-TASK-027-domain-object-audit.md)
- Dependency: FOLLOWUP-03 (approved lifecycle contract)

## 1. Objective

Implement the approved AI-PM lifecycle contract so an accepted Delivery cannot leave its execution Run active without a durable, idempotent recovery path.

## 2. Scope

- Implement the approved success terminalization path at the contract-defined boundary.
- Ensure Delivery facts, Run terminal state, audit, event ledger and Outbox satisfy the approved transaction/recovery model.
- Ensure lease/fencing and SEM release requests are handled according to the approved durable compensation contract.
- Preserve rejected submission behavior and idempotent replay semantics.
- Keep Task in the submitted/review lifecycle; do not mark it completed or imply human approval.
- Cover concurrency and partial-failure windows with deterministic tests.

## 3. Non-goals

- No changes to rework TaskReady dispatch (owned by FOLLOWUP-05).
- No SEM/Runner feature work.
- No unrelated schema/domain refactoring.
- No merge, release or deployment unless separately authorized.

## 4. Inputs and constraints

- Approved contract from FOLLOWUP-03 is mandatory.
- Exact implementation baseline and branch/PR scope must be pinned at activation.
- Existing RUNTIME-02 observations are regression fixtures, not implementation authorization.
- Run terminalization must not be inferred from process exit alone.

## 5. Deliverables

1. Minimal implementation diff in `Idevance/ai-pm`.
2. Unit/integration tests for accepted, rejected, duplicate, conflict, concurrent and recovery paths.
3. CI and independent exact-head review evidence.

## 6. Acceptance criteria

- [ ] Accepted Delivery closes the corresponding Delivery Run exactly once under the approved contract.
- [ ] No active lease/Run is left stranded after accepted Delivery, including retry/recovery paths.
- [ ] Delivery facts, Run terminalization, event/audit/Outbox and SEM release intent obey the approved atomicity/compensation contract.
- [ ] Rejected submissions remain retryable and do not falsely close the Run.
- [ ] Task remains subject to Review/human acceptance.
- [ ] Targeted tests, CI and independent review pass.
- [ ] No unrelated changes are included.

## 7. Dependencies and risks

- Dependencies: FOLLOWUP-03; FOLLOWUP-01 review recommended; FOLLOWUP-02 informs SEM compensation.
- Risks: incorrect transaction boundaries can duplicate terminal events or strand SEM reservations.

## 8. Authorization boundary

- Authorized actions: None. This is a proposed implementation task only.
- Prohibited actions: all source edits until explicit Owner activation; migration, shared/production DB use, merge, release and deployment require separate authority.
- Authorization source: None; Proposed / Not Authorized.
- Stop conditions: contract ambiguity, SEM release behavior not specified, or required schema change outside approved design.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-09 | Coordinator | Registered candidate implementation slice | RUNTIME-02 report |

## 10. Status log

- 2026-12-09: Created as **Proposed / Not Authorized**. No source implementation is dispatched.

## 11. Completion / closure

Requires exact-head independent review, CI evidence and Owner acceptance. PR merge/release/deployment remain separate decisions.
