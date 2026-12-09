# DEV-TASK-027-FOLLOWUP-05 — Rework TaskReady Re-Dispatch and Next Attempt Creation

- Task ID: `DEV-TASK-027-FOLLOWUP-05`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + REVIEW`
- Status: **Proposed**
- Authorization: **Not Authorized** — registration only
- Last Updated: `2026-12-09`
- Owner: AI-PM task orchestration
- Execution Links: None — not yet dispatched
- Related Task: [DEV-TASK-027](DEV-TASK-027-domain-object-audit.md)
- Dependency: FOLLOWUP-03 (approved lifecycle contract)

## 1. Objective

Ensure a valid `changes_requested → ready` rework transition durably schedules the next Delivery attempt, without relying on manual Run cancellation or an event that is never re-emitted.

## 2. Scope

- Trace the supported Task state transition and determine the correct authoritative point for TaskReady re-dispatch.
- Implement the approved durable outbox/event or equivalent scheduling mechanism.
- Ensure the handler can distinguish an active prior Run from a terminal historical Run and does not silently consume the only readiness signal.
- Ensure duplicate readiness signals and worker retries are idempotent.
- Verify attempt number and `supersedes_run_id` relationships across rework cycles.
- Preserve cancellation, failure, retry exhaustion and Review Run separation.

## 3. Non-goals

- Does not implement accepted Delivery Run terminalization (FOLLOWUP-04).
- No unrelated Task state-machine redesign.
- No SEM/Runner feature work.
- No merge, release or deployment unless separately authorized.

## 4. Inputs and constraints

- Approved lifecycle contract from FOLLOWUP-03.
- RUNTIME-02 scenario C: after changes_requested → ready, no TaskReady re-emission was observed; after manual cancellation of the stale Run, no attempt 2 was created.
- Rework dispatch must remain correct whether FOLLOWUP-04 has already landed or is tested in an isolated combined branch.

## 5. Deliverables

1. Minimal implementation diff in `Idevance/ai-pm`.
2. Regression tests for rework with active, terminal, cancelled and missing prior Run conditions.
3. Evidence for idempotent TaskReady publication/consumption and attempt lineage.

## 6. Acceptance criteria

- [ ] A supported `changes_requested → ready` transition durably schedules work.
- [ ] The next attempt is created when eligible, with correct attempt number and supersedes link.
- [ ] A duplicate event or retry cannot create duplicate active Runs.
- [ ] A stale active Run cannot silently consume the only readiness signal; a durable recovery path exists.
- [ ] Manual SQL or manual cancellation is not required for normal rework.
- [ ] Review Run lifecycle remains independent.
- [ ] Targeted tests, CI and independent review pass.

## 7. Dependencies and risks

- Dependencies: FOLLOWUP-03; FOLLOWUP-01; FOLLOWUP-04 may be developed in parallel after contract approval, but combined regression is required.
- Risk: solving only the stale Run leaves the missing TaskReady publication defect; both conditions must be tested independently.

## 8. Authorization boundary

- Authorized actions: None. Proposed implementation task only.
- Prohibited actions: all source edits until explicit Owner activation; schema/migration changes, shared/production DB use, merge, release and deployment require separate authority.
- Authorization source: None; Proposed / Not Authorized.
- Stop conditions: approved contract does not identify the authoritative rework dispatch trigger or required persistence.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-09 | Coordinator | Registered candidate implementation slice | RUNTIME-02 report |

## 10. Status log

- 2026-12-09: Created as **Proposed / Not Authorized**.

## 11. Completion / closure

Requires exact-head independent review, CI evidence and Owner acceptance. Merge/release/deployment remain separate decisions.
