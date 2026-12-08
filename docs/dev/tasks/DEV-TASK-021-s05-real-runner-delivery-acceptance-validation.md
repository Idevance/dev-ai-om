# DEV-TASK-021 — S05 Real Runner Delivery and Human Acceptance Validation

- Task ID: `DEV-TASK-021`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: `VALIDATION`
- Status: **Proposed**
- Authorization: **Not Authorized** — validation planning only; actual host execution, credential use, environment mutation, Runner installation, deployment or production-like testing requires separate authorization
- Last Updated: `2026-12-09`
- Execution Links: None — validation has not been dispatched or executed
- Priority: P0 (end-to-end execution acceptance prerequisite; not a severity classification)
- Created: 2026-12-07
- Source baseline: `ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`
- Related audits:
  - [S01–S05 Frontend and E2E Traceability](../../capabilities/audits/S01-S05-FRONTEND-E2E-TRACEABILITY-2026-12-07.md)
  - [SEM, Artifact, Runner and LMMS Integration](../../capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md)

## Objective

Define and, only after prerequisite approval and environment authorization, validate the real S05 lifecycle from AI-PM Run dispatch through SEM and a real Linux or Windows Runner, process exit/observation, Delivery submission, Review and human Acceptance.

This Task is intended to close the evidence gap left by the existing fake-executor P0-05 E2E. It must not treat a successful mock run as real Runner acceptance.

## Observed baseline

- AI-PM owns Run control-plane records, claim/lease/fencing and dispatch integration.
- AI-PM's SEM SDK consumer is wired for dispatch/sync/release.
- SEM main has the signed Platform API and Runner identity service.
- SEM Runner Data Channel V1 remains Draft/review-gated; Runner host/data-channel clients are not integrated on both default branches.
- Linux and Windows main have local process-supervision foundations, but SEM enrollment/Data Channel remains gated.
- P0-05 uses `AI_PM_RUN_EXECUTOR=mock` and service-layer Delivery submission; its source explicitly says the MCP delivery-result callback is NOT_IMPLEMENTED.
- No current evidence establishes a complete real SEM → Runner → Harness → process-exit → Delivery → Review → human Acceptance round trip.

## Scope

1. Define prerequisites and explicit gates for SEM Data Channel R3 review, cross-repository G1 review, default-branch integration and Runner identity/client readiness.
2. Define a safe test environment, isolated test tenant/project, non-production credentials and cleanup ownership.
3. Define one bounded Linux and one bounded Windows execution scenario, including dispatch, claim, heartbeat, resource/session state, process launch, cancellation, exit observation, result receipt and release.
4. Define lost-connection, duplicate submit/receipt, stale lease, uncertain outcome, Runner restart and process orphan scenarios.
5. Trace the delivery result path into AI-PM Delivery, Artifact/manifest evidence, Review verdict and human Acceptance.
6. Verify that only an authorized human can perform formal acceptance; Agent/Runner completion reports are evidence, not approval.
7. Define browser/API/host-level evidence collection and exact commit/build/environment provenance.
8. Separate test-plan readiness from actual test execution and record each OS result independently.

## Non-goals

- No Data Channel implementation or protocol freeze.
- No Runner client/daemon/service implementation.
- No live host access, service installation, process execution, credentials or deployment in this planning phase.
- No automatic Delivery acceptance or bypass of human approval.
- No source changes, PR merge, release or production operation.

## Cognition loading

Before validation planning/execution, load all three indexes and relevant objects:
- KB: `docs/cognition/kb.md`; published execution safety, process isolation, delivery evidence, incident and acceptance rules.
- ProjC: `docs/cognition/project-cognition.md`; current AI-PM, SEM, Linux Runner and Windows Runner repository/module facts and exact default-branch commits.
- PC: `docs/cognition/product-cognition.md`; Run, Agent collaboration, Delivery, Review, Acceptance actors, states and business rules.
- Also load [Cognition Loading Policy](../../cognition/loading-policy.md), DEV-TASK-002/003/004/006, the S05 audit and relevant approved Requirements/Design/ADR records.

If any domain, approval rule or environment boundary cannot be verified, do not execute validation; report the missing prerequisite.

## Deliverables

1. Prerequisite gate checklist with owner and evidence links.
2. Linux and Windows test plans and scenario matrices.
3. End-to-end state/evidence correlation map (Run, SEM session, Runner process, Delivery, Review, Acceptance).
4. Negative/fault-injection test matrix and cleanup/recovery plan.
5. Exact commit/image/config/environment evidence template.
6. Per-platform result reports; if not executed, clearly retain NOT_RUN.
7. Final gap list with bounded follow-up implementation candidates.

## Acceptance criteria

- The plan distinguishes AI-PM control-plane success from actual Runner process execution.
- A real Runner identity and Data Channel client on the default branch is a prerequisite, not inferred from feature branches.
- Process exit, cancellation and orphan cleanup have observable evidence.
- Delivery is correlated to the originating Run and immutable result/manifest evidence.
- Review and human Acceptance are distinct; no Agent/Runner identity can perform human acceptance.
- Linux and Windows results are reported independently.
- Every executed test records exact source commits, image digests, environment and test evidence.
- Tests not run are marked NOT_RUN; no success is inferred from test definitions.
- Production/release readiness is not claimed by this validation alone.

## Dependencies

- DEV-TASK-002 — SEM Data Channel protocol/review and Platform contract.
- DEV-TASK-003 — Linux/Windows Runner host and Data Channel integration.
- DEV-TASK-004 — Artifact and Delivery evidence chain.
- DEV-TASK-006 — MCP result submission and delegated authorization.
- DEV-TASK-018 — S05 frontend/E2E and cross-repository capability audit.

## Authorization and execution boundary

This Task record authorizes validation planning and evidence-template preparation only. Actual host execution, credential use, environment mutation, Runner installation, deployment or production-like testing requires separate explicit authorization after all prerequisite gates are satisfied. No implementation is authorized.

## Initial status

Proposed. Validation has not been executed. No implementation agent assigned. No host or service was operated.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
