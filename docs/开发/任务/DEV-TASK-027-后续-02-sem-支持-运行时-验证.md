# DEV-TASK-027-FOLLOWUP-02 — SEM-Backed Delivery Runtime Verification

- Task ID: `DEV-TASK-027-FOLLOWUP-02`
- Goal: `DEV-GOAL-001`
- Type: `VALIDATION + ANALYSIS + DOCUMENTATION`
- Status: **Proposed**
- Authorization: **Not Authorized** — registration only
- Last Updated: `2026-12-09`
- Owner: AI-PM / SEM integration
- Execution Links: None — not yet dispatched
- Related Task: [DEV-TASK-027](DEV-TASK-027-domain-object-audit.md)
- Source baselines: AI-PM `1e85c77d75cf145838f1068f3c1850fe07261f3d`; SEM baseline must be pinned at activation

## 1. Objective

Verify the delivery lifecycle with a real SEM service and a genuinely SEM-dispatched Run, closing the runtime evidence gap left by RUNTIME-02.

## 2. Scope

- Establish a disposable, isolated AI-PM + SEM + Runner/Harness test environment.
- Exercise SEM submission/acceptance, Runner/Harness execution, MCP result submission, AI-PM accepted Delivery persistence and SEM release/compensation.
- Inspect Run state, lease/fencing fields, SEM request/release identifiers, event ledger, audit, Outbox and cleanup/reconciliation state.
- Inject or deterministically simulate transient SEM release failure and verify durable retry/reconciliation.
- Verify cancellation and terminal failure behavior only where needed to establish the accepted-delivery/release lifecycle.

## 3. Non-goals

- No SEM↔Runner feature development; this task validates the currently implemented contract only.
- No changes to AI-PM or SEM source, protocol, schema or migrations.
- No shared/dev/production database use; no real credentials or production Runner.
- No assumption that SEM owns AI-PM Delivery acceptance or Task review.

## 4. Inputs and constraints

- Owner-confirmed [Execution Boundary](../../cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md).
- RUNTIME-02 report: SEM was not configured; all SEM-backed runtime and release conclusions remain INCONCLUSIVE.
- SEM manages Runner and SEM-side execution lifecycle; Runner starts/supervises Harness; Harness uses MCP; MCP accepts/rejects Delivery; AI-PM owns business persistence and review lifecycle.
- Pin exact AI-PM, SEM and Runner/Harness revisions before execution.

## 5. Deliverables

1. Reproducible runtime report with environment topology and exact revisions.
2. State/event/audit/Outbox evidence for accepted, rejected, release-success and release-retry paths.
3. Explicit PASS / FAIL / PARTIAL / NOT VERIFIED verdicts.

## 6. Acceptance criteria

- [ ] The tested Run is proven to be SEM-dispatched (not MCP-claimed).
- [ ] Accepted Delivery, Run terminalization and SEM release are observed as separate facts.
- [ ] Release retry/reconciliation is proven under a deterministic transient failure.
- [ ] Rejected Delivery does not incorrectly terminalize or release a still-retryable execution.
- [ ] All tests use disposable infrastructure and preserve exact source revisions.

## 7. Dependencies and risks

- Dependencies: environment availability; pinned SEM/Runner revisions; DEV-TASK-027-FOLLOWUP-01 review recommended first.
- Risk: current SEM↔Runner dispatch capability may constrain end-to-end coverage. If so, report the precise boundary rather than simulating an implemented feature.

## 8. Authorization boundary

- Authorized actions: None until separately activated. On activation, isolated disposable runtime validation only.
- Prohibited actions: implementation changes, schema changes, shared/production DB access, production credentials, PR merge, release and deployment.
- Authorization source: None; Proposed / Not Authorized.
- Stop conditions: unavailable SEM dispatch capability or any need to modify source to make the scenario run.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-09 | Coordinator | Registered SEM-backed verification gap | RUNTIME-02 report, § limitations |

## 10. Status log

- 2026-12-09: Created as **Proposed / Not Authorized**.

## 11. Completion / closure

Complete when the real SEM-backed lifecycle is verified or a precise, evidence-backed blocker is accepted by the Owner.
