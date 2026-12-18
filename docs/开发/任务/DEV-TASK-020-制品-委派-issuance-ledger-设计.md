# DEV-TASK-020 — Artifact Delegation Issuance Ledger Security Design

- Task ID: `DEV-TASK-020`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: `DESIGN`
- Status: **Proposed**
- Authorization: **Not Authorized** — design proposal registered; no implementation, migration, key operation, grant issuance, PR, publication or deployment
- Last Updated: `2026-12-09`
- Execution Links: None — design Task has not been activated or dispatched
- Priority: P0 (authorization/audit hardening prerequisite; not a severity classification)
- Created: 2026-12-07
- Source baseline: `ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`
- Related audit: [SEM, Artifact, Runner and LMMS Integration — Current-State Audit](../../capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md)

## Objective

Specify a durable, auditable lifecycle for Artifact delegation grants issued by AI-PM, replacing the current pure-signing-only issuance path with a design that can support idempotency, expiry, revocation, scope verification and incident investigation.

## Observed baseline

- AI-PM resolves Artifact SDK 0.1.0 from internal Kellnr.
- `pm-api` wires `DelegatingArtifactPublisher` from environment configuration and exposes AI-PM JWKS.
- Current delegation signing path is pure signing; the audit found no persisted issuance ledger for delegation ID/JTI/expiry/revocation.
- Artifact Service owns artifact metadata and immutable versions; LMMS File Service owns source/output object bytes.
- Artifact ready, Task Delivery, Review and human Acceptance are separate lifecycle stages.

## Scope

1. Trace current grant claims, signing, verification, JWKS publication, Artifact-side authorization and all call sites.
2. Define the grant identity and durable record fields (issuer, subject, tenant/project, Run/Task/Delivery binding, scope, audience, JTI, issued-at, expiry, key ID, status and provenance as appropriate).
3. Define issuance idempotency and replay behavior, including retry after uncertain outcomes.
4. Define revocation/disable semantics and verifier behavior for expired, revoked, unknown or mismatched grants.
5. Define tenant/project and object-level scope intersection; ensure grants cannot widen the initiating principal's authority.
6. Define key rotation/JWKS overlap, audit retention, privacy and secret-handling constraints.
7. Compare persistence options and transaction boundaries without prematurely choosing a schema.
8. Specify migration/backfill behavior for any already-issued but unrecorded grants.
9. Define threat model, negative tests and operational recovery.

## Non-goals

- No signing key generation, rotation or exposure.
- No grant issuance against live services.
- No source, schema, migration, SDK or configuration changes.
- No Artifact Service or AI-PM deployment.
- No package publication, PR merge or production acceptance.

## Cognition loading

Before design work, load all three indexes and relevant objects:
- KB: `docs/cognition/kb.md`; relevant published security, identity, authorization and key-management decisions.
- ProjC: `docs/cognition/project-cognition.md`; current AI-PM Artifact adapter, signer, auth/JWKS, migrations and Artifact Service modules at their exact default-branch commits.
- PC: `docs/cognition/product-cognition.md`; Artifact, Delivery, Review and Acceptance capabilities and actors.
- Also load [Cognition Loading Policy](../../cognition/loading-policy.md), DEV-TASK-004/005/006, the Artifact integration audit and current security/ADR records.

If any cognition domain or authoritative security decision is unavailable, fail closed and list the missing evidence.

## Deliverables

1. Current grant issuance/verification sequence and trust-boundary diagram.
2. Grant lifecycle state machine and persistence contract.
3. Scope intersection and tenant/project isolation rules.
4. Idempotency, replay, revocation and key-rotation design.
5. Migration/backfill and operational recovery proposal.
6. Threat model and negative test matrix.
7. Explicit decisions requiring human approval.

## Acceptance criteria

- Every grant can be correlated to a durable issuance record and a stable unique identifier.
- Duplicate issuance retries have deterministic idempotent behavior.
- Expired, revoked, wrong-audience, wrong-subject, wrong-project and over-scoped grants are rejected.
- Grant authority is an intersection/subset of the initiating principal's allowed authority; no privilege escalation.
- Key rotation and JWKS overlap behavior is explicit and testable.
- Audit data is sufficient to investigate issuance, use, expiry and revocation without storing bearer secrets.
- The design identifies transaction and consistency boundaries across AI-PM and Artifact Service.
- No implementation or production operation is implied by design acceptance.

## Dependencies

- DEV-TASK-004 — Artifact integration discovery.
- DEV-TASK-005 — LMMS File Service/JWT integration discovery.
- DEV-TASK-006 — MCP identity and delegated authorization boundary.
- DEV-TASK-018 — Artifact and delivery lifecycle capability audit.

## Authorization and execution boundary

This Task authorizes design/documentation only. It does not authorize implementation, migration, key operations, grant issuance, configuration changes, PR creation/merge, package publication, deployment or human acceptance. A separate explicit implementation authorization is required after security/design review.

## Initial status

Proposed. No implementation agent assigned. No source changes performed.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
