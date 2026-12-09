# DEV-TASK-027-FOLLOWUP-03 — Delivery Run Terminalization and Rework Dispatch Contract

- Task ID: `DEV-TASK-027-FOLLOWUP-03`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **Proposed**
- Authorization: **Not Authorized** — registration only
- Last Updated: `2026-12-09`
- Owner: AI-PM architecture / domain governance
- Execution Links: None — not yet dispatched
- Related Task: [DEV-TASK-027](DEV-TASK-027-domain-object-audit.md)
- Inputs: FOLLOWUP-01; FOLLOWUP-02 where available; RUNTIME-02

## 1. Objective

Define and obtain approval for the authoritative lifecycle contract connecting Harness process exit, MCP accepted/rejected submission, AI-PM Delivery Run terminalization, SEM release and Task review/rework.

## 2. Scope

- Decide the exact business meaning and transaction boundary of MCP `accepted`.
- Define whether and when an accepted Delivery closes its Delivery Run, including status/outcome/finished timestamps and lease handling.
- Define the durable recovery contract if Run terminalization and SEM release cannot be completed atomically across services.
- Define event-ledger and Outbox responsibilities without conflating SEM telemetry with AI-PM business events.
- Define the supported `changes_requested → ready` rework transition and the durable TaskReady re-dispatch mechanism.
- Specify idempotency, duplicate/replay behavior, retry, compensation and failure recovery.
- Preserve independent Review Run lifecycle and human acceptance; MCP acceptance must not complete the Task or approve a review.

## 3. Non-goals

- No source implementation or migration.
- No redesign of SEM/Runner/Harness responsibilities beyond the already Owner-confirmed boundary.
- No broad security review or generic event-platform redesign.

## 4. Inputs and constraints

- Owner-confirmed execution authority boundary.
- RUNTIME-02 author-side runtime evidence and FOLLOWUP-01 independent verdicts.
- FOLLOWUP-02 SEM-backed evidence when available; absence must be documented, not fabricated.
- Existing DLV-SEM-01/02/03 findings and TaskRun/Delivery audit.

## 5. Deliverables

1. A versioned lifecycle/sequence specification in `dev-ai-om`.
2. State-transition and transaction/compensation tables for accepted, rejected, rework and failure paths.
3. A decision record listing unresolved Owner decisions explicitly.

## 6. Acceptance criteria

- [ ] Process exit, MCP acceptance, Run terminalization, SEM release and human acceptance have distinct definitions and owners.
- [ ] Accepted/rejected submission semantics and atomicity/recovery are unambiguous.
- [ ] Rework re-dispatch has a durable, idempotent trigger and recovery path.
- [ ] Event, Outbox, lease and retry behavior is specified.
- [ ] Independent design review is complete and Owner decisions are recorded.
- [ ] The design does not authorize implementation by itself.

## 7. Dependencies and risks

- Dependencies: FOLLOWUP-01; FOLLOWUP-02 (or explicit documented limitation); existing execution boundary.
- Risks: premature implementation could encode an unconfirmed success moment or create duplicate dispatch/release side effects.

## 8. Authorization boundary

- Authorized actions: None until separately activated. On activation, design/documentation/review only.
- Prohibited actions: source/schema changes, migrations, PR lifecycle, merge, release and deployment.
- Authorization source: None; Proposed / Not Authorized.
- Stop conditions: unresolved semantic choice requiring Owner adjudication.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-09 | Coordinator | Registered lifecycle contract design gate | RUNTIME-02 report; execution boundary |

## 10. Status log

- 2026-12-09: Created as **Proposed / Not Authorized**.

## 11. Completion / closure

Complete only after independent design review and explicit Owner approval of the lifecycle semantics.
