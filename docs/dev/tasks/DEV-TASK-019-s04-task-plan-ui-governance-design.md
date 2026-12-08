# DEV-TASK-019 — S04 Task Plan UI Governance Actions Design

- Task ID: `DEV-TASK-019`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: `DESIGN`
- Status: **In Review**
- Authorization: **Authorized** — design and documentation closure only; no source/API/UI/test implementation, PR merge, deployment or release
- Last Updated: `2026-12-09`
- Execution Links: [S04 governance design V1](../../designs/S04-TASK-PLAN-UI-GOVERNANCE-DESIGN-V1.md); [S01–S05 traceability audit](../../capabilities/audits/S01-S05-FRONTEND-E2E-TRACEABILITY-2026-12-07.md)
- Priority: P1 (workflow completeness; not a product-severity classification)
- Created: 2026-12-07
- Source baseline: `ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`
- Related audit: [S01–S05 Frontend and E2E Traceability](../../capabilities/audits/S01-S05-FRONTEND-E2E-TRACEABILITY-2026-12-07.md)

## Objective

Design the missing S04 Task Plan UI governance actions so that users can deliberately perform backend-supported planning transitions from the UI, while preserving human approval gates and the distinction between Task Plan, Task, dependency graph and execution readiness.

## Observed baseline

- Task Plan backend supports revision, AI decomposition, human approval and idempotent materialization into existing Task records.
- Human-only Task ready transition is a separate governance action.
- Task Breakdown UI is currently read-only for approval/materialization.
- Dependency Graph UI is currently read-only. Follow-up source verification found task-scoped dependency GET/POST/DELETE endpoints and frontend wrappers; the project graph view does not wire them, and the remove wrapper omits the backend-mandatory reason parameter.
- Execution Readiness UI presents A–F readiness facts but does not expose resolve/waive or S05 handoff actions.
- Timeline is different: schedule changes are written through the task schedule endpoint.
- P0-05 covers plan materialization at service/API level; it is not browser acceptance for the S04 planning screens.

## Scope

1. Map each S04 user action to the authoritative Task Plan / Task / dependency / readiness command and state transition.
2. Separate actions already supported by backend from actions requiring new API/domain design.
3. Design approval and materialization confirmation UX, including idempotency, stale revision, duplicate submission and partial failure behavior.
4. Design dependency editing only if the product contract requires it; do not invent a write API or allow client-side graph mutation to become authoritative.
5. Design readiness remediation and explicit handoff semantics; preserve human-only Ready and execution-start gates.
6. Define loading, empty, conflict, permission-denied, stale-data and success states.
7. Define audit evidence, actor attribution and E2E acceptance scenarios.
8. Produce a route/component/API/state-transition traceability matrix.

## Non-goals

- No AI-PM source, API, migration, UI or test changes.
- No automatic approval, automatic materialization, automatic Ready transition or execution handoff.
- No product decision to permit dependency editing unless separately approved.
- No redesign of Task Plan aggregate semantics or replacement of the existing Task domain.
- No PR merge, deployment or release.

## Cognition loading

Before design work, load all three indexes and the relevant objects:
- KB: `docs/cognition/kb.md`, relevant published workflow/security decisions and the S04 audit evidence.
- ProjC: `docs/cognition/project-cognition.md`; inspect current `ai-pm` frontend/router, Task Plan, Task, readiness and API modules at the exact target commit.
- PC: `docs/cognition/product-cognition.md`; identify the Task Planning, Task Management, Execution Readiness and human approval capabilities/scenarios.
- Also load [Cognition Loading Policy](../../cognition/loading-policy.md), related Requirements/Design/ADR and this Task's audit report.

If any domain cannot be loaded, record the missing context and do not present the design as complete.

## Deliverables

1. S04 action/state-transition matrix.
2. UI interaction design and route/component/API contract.
3. Human approval, idempotency and conflict-handling rules.
4. Explicit list of backend gaps versus frontend wiring gaps.
5. Browser E2E acceptance matrix with negative authorization cases.
6. Open product decisions requiring Owner approval.

## Acceptance criteria

- Every proposed UI action maps to an existing or explicitly proposed backend command.
- Human approval and Ready transitions cannot be initiated by an AI-only principal.
- Task Plan approval is not conflated with Task Ready or Run dispatch.
- Materialization is idempotent and stale revision behavior is specified.
- Dependency graph remains a backend-derived read model unless an authorized write contract is approved.
- Readiness blockers link to remediation without bypassing gates.
- Design distinguishes current implementation from proposed work and includes route-level E2E cases.

## Dependencies

- DEV-TASK-018 — S01–S05 frontend/API/E2E audit.
- Existing Requirements/Design/Task Plan audit in DEV-TASK-018.
- Current AI-PM source baseline and relevant PC/ProjC/KB cognition objects.

## Authorization and execution boundary

This Task record authorizes design/documentation planning only. It does not authorize implementation, source edits, migrations, API changes, UI work, test changes, PR creation, merge, deployment or release. A separate explicit implementation authorization is required after Owner review of the design.

## Initial status

Proposed. No implementation agent assigned. No source changes performed.


## Design progress — 2026-12-07

- Loaded KB, PC and ProjC indexes plus the cognition loading policy and S01–S05 audit.
- Re-inspected AI-PM Task Plan REST/service, Task Dependency REST/API wrappers, Task Readiness and mark-ready/handoff surfaces at `c966f7ca421691e0676ccd965f38b81b46a35fa5`.
- Corrected the S01–S05 audit: task dependency add/remove endpoints exist; the graph page does not wire them. The frontend remove helper also omits the mandatory reason parameter.
- Drafted [S04 Task Plan UI Governance Design V1](../../designs/S04-TASK-PLAN-UI-GOVERNANCE-DESIGN-V1.md).
- Design draft identifies separate governance stages: plan approval request, human approval decision, idempotent materialization, human Task Ready transition and read-only handoff eligibility preview.
- Dependency editing, readiness-page Mark Ready and handoff preview are explicitly marked as Owner decisions; no product approval is inferred.

Design state: draft complete for review; no source code or tests changed or run. Implementation remains unauthorized.


## Owner decision update — 2026-12-07

- **D-019-01 approved:** dependency edge management belongs in the selected Task detail/Inspector; the project Dependency Graph canvas remains read-only. See [§9.1 of the S04 governance design](../../designs/S04-TASK-PLAN-UI-GOVERNANCE-DESIGN-V1.md#91-owner-decision-recorded--d-019-01-2026-12-07).
- **D-019-03 approved:** Execution Readiness may expose an explicit human-only Mark Ready action for selected eligible draft Tasks; confirmation must disclose the formal state transition and possible TaskReady execution enqueue.
- **D-019-04 approved:** S04 may expose a read-only Handoff Preview using the existing GET eligibility/context endpoint; it must not create a Run or dispatch a Runner.
- Approval is limited to the product interaction decision; no AI-PM implementation is authorized.


## Owner decision update — 2026-12-07 (D-019-03 / D-019-04)

- **D-019-03 approved:** Readiness-page Mark Ready is permitted as an explicit human-only command for selected eligible draft Tasks, with per-Task readiness/blocker display and a confirmation that discloses the formal transition and possible TaskReady enqueue.
- **D-019-04 approved:** Handoff Preview is permitted as a read-only eligibility/context preview. It must not create a Run, dispatch a Runner or mutate execution state.
- Together with D-019-01, the three recorded S04 product interaction decisions are now approved.
- The design remains subject to independent review and closure. Approval is limited to product design; AI-PM implementation, source/API/UI/test changes, PR creation, merge, deployment and release remain unauthorized.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **In Review** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
