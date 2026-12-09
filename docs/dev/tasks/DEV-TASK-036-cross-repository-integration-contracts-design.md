# DEV-TASK-036 — Cross-Repository Integration Contracts Design

- Status: **Proposed**
- Type: DISCOVERY + ANALYSIS + DESIGN + REVIEW
- Goal: DEV-GOAL-001
- Priority: P1
- Repositories: ai-pm, sem, artifact-service, Runner client/daemon and MCP integration; design authority dev-ai-om
- Dependencies: DEV-TASK-002/003/004/006 refreshed against current default branches; SEM PR #28 protocol gates and Runner PR #35 acceptance state revalidated; DEV-TASK-031 domain boundaries accepted
- Authorization: **Not Authorized** — proposed discovery/design Task; read-only audits and design documentation only after activation
- Last Updated: `2026-12-09`
- Execution Links: None — dependent on refreshed DEV-TASK-002/003/004/006 baselines and DEV-TASK-031 acceptance

## Objective

Define stable, versioned integration contracts and responsibility boundaries across AI-PM, SEM, Runner, Artifact and MCP. Ensure platform business semantics remain in AI-PM, execution identity/protocol remains in SEM, artifact lifecycle remains in Artifact, and MCP remains a communication interface rather than an execution runtime.

## Scope

1. Refresh repository/default-branch/PR/SDK/release baselines and identify stacked PR dependencies. Reuse the existing AI-PM PC/ProjC/KB services and `kb-pc-contracts` boundaries; use the [PC / ProjC / KB Implementation Baseline](../../capabilities/audits/IDEVANCE-PC-PROJC-KB-IMPLEMENTATION-BASELINE-2026-12-09.md) as a starting map, not as a substitute for current source verification.
2. Define ownership of Task, Run, execution lease/claim, Runner identity, computer/session, artifact/version/job and external reference.
3. Define AI-PM↔SEM dispatch, claim, heartbeat, release, revoke and result/evidence flows.
4. Define Runner host/client/daemon responsibilities, credential lifecycle, re-enrollment and execution fencing as distinct contracts.
5. Define AI-PM↔Artifact delegation, issuance, artifact upload/reference, idempotency and authorization.
6. Define MCP bootstrap, task pull, context delivery, result synchronization and failure/retry semantics without moving execution runtime into MCP.
7. Define protocol versioning, compatibility, authentication, Tenant/Project scope, audit correlation, timeouts and idempotency.
8. Distinguish implemented server behavior, client acceptance, protocol draft/freeze, CI evidence and end-to-end acceptance.
9. Build a contract-to-test-to-PR matrix and a sequenced integration roadmap.

## Non-goals

- No SDK rename/publication or dependency changes.
- No SEM/Runner/Artifact source changes.
- No protocol freeze or PR merge.
- No credential issuance, deployment, production execution or release.
- No universal business Domain SDK.

## Deliverables

- Cross-repository context and ownership map.
- Sequence diagrams for dispatch/result, revoke/re-enroll, artifact delegation and MCP synchronization.
- Versioned API/event/SDK contract matrix.
- Authentication/authorization and failure semantics matrix.
- PR dependency and integration batch plan.
- Exact end-to-end acceptance matrix.
- Independent protocol/security review.

## Acceptance criteria

- Each state and identifier has one owning service.
- AI-PM owns business Task/Run semantics; SEM owns Runner identity and execution protocol; Artifact owns artifact lifecycle.
- MCP is explicitly communication/control interface, not execution runtime.
- Server implementation is not confused with Runner client or end-to-end acceptance.
- Stacked PR base semantics and release gates are explicit.
- No cross-repository contract is frozen without concrete consumer evidence and versioning policy.

## Conflict policy

Read-only across implementation repositories. All design changes land in dev-ai-om. Contract owners review their own domains; one integrator owns the cross-repository contract matrix.

## Authorization boundary

Discovery/design only. Source implementation, protocol freeze, SDK release, PR merge, credentials, deployment and production operations require separate authorization.

## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
