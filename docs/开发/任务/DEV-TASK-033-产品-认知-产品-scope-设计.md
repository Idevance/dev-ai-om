# DEV-TASK-033 — Product Cognition Product-Scope Design Closure

- Status: **Proposed**
- Type: ANALYSIS + DESIGN + REVIEW + DOCUMENTATION
- Goal: DEV-GOAL-001
- Priority: P1
- Repository: Idevance/dev-ai-om; source audit Idevance/ai-pm
- Dependencies: DEV-TASK-031 accepted; Team security baseline accepted
- Authorization: **Not Authorized** — proposed design Task; no schema/API/source changes
- Last Updated: `2026-12-09`
- Execution Links: None — dependent on DEV-TASK-031 acceptance

## Objective

Turn the Owner-approved PC-PROD-01 target into a complete, implementation-ready Product Cognition design. PC is Product Cognition, not Project Cognition. The target owner is Product; ProjC remains Project-scoped; KB remains independent. Current runtime remains Project-scoped until a separately authorized migration is implemented.

## Scope

1. Reconcile docs/cognition/product-cognition.md, Product Cognition Architecture V1, Product-scoped PC Data Model V1 and PC-PROD Context/Reference Contract V1.
2. Inspect current pc schema, services, proposal/approval/publication lifecycle, REST/MCP contracts and tests against current ai-pm master. Preserve the existing Project-scoped Product Cognition engine and formal lifecycle; this Task is a Product-scope ownership/migration closure, not a greenfield PC design. Historical references to PC meaning Project Cognition must not be conflated with this `pc.*` Product Cognition domain. Use the [PC / ProjC / KB Implementation Baseline](../../capabilities/audits/IDEVANCE-PC-PROJC-KB-IMPLEMENTATION-BASELINE-2026-12-09.md) as initial evidence and refresh at activation.
3. Define Product-owned identity, revisions, proposals, decisions, published snapshots, evidence and typed relationships.
4. Define Product–Project association semantics; association is not proof of implementation and not an ACL.
5. Define ProjC implements assertion ownership and confirmation semantics without allowing Project evidence to mutate/approve Product PC.
6. Align ordinary human Team-wide read/collaboration/confirmation policy with strict Tenant isolation and machine/Agent explicit grants.
7. Define migration from current required project_id to canonical product_id, including multiple Projects, provenance, uniqueness, backfill policy (if any), and rollback. No migration may be assumed safe for existing databases.
8. Define PC analysis, completeness/consistency checks, evidence freshness and publication gates.
9. Identify current PC APIs that are project-shaped and specify versioned API transition strategy.

## Non-goals

- No implementation or migration.
- No merger of PC and ProjC.
- No KB storage migration.
- No universal Cognition SDK.
- No automatic Product/Project association creation.

## Deliverables

- Product Cognition target domain and lifecycle specification.
- Product ownership and Team authorization matrix.
- Product–Project–ProjC relationship contract.
- Current-to-target schema/API migration map.
- Evidence, proposal, decision and publication acceptance matrix.
- Independent review and Owner decision list.

## Acceptance criteria

- Product is the sole canonical PC owner; no per-Project duplicate PC identity is introduced.
- Project-specific repository facts remain in ProjC and link to PC only through typed, evidence-bearing relations.
- Human confirmation authority and AI/service restrictions are explicit.
- Current Project-scoped runtime is not misreported as Product-scoped implementation.
- Migration and API compatibility choices are explicit and reviewed.
- No unresolved conflict with DEV-TASK-031 or accepted Team security policy.

## Conflict policy

PC owns its schema/API design. It may define references to Product/Project/ProjC but must not allocate shared migration numbers or edit ProjC/KB canonical documents. Shared contract changes go through the DEV-TASK-031 integration owner.

## Authorization boundary

Registration and design only. Implementation, migration, PR, merge, deployment and release require separate Owner activation/authorization.

## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
