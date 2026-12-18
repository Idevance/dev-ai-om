# DEV-TASK-034 — Project Cognition Domain and Bootstrap Design

- Status: **Proposed**
- Type: ANALYSIS + DESIGN + REVIEW + DOCUMENTATION
- Goal: DEV-GOAL-001
- Priority: P1
- Repository: Idevance/dev-ai-om; source audit Idevance/ai-pm
- Dependencies: DEV-TASK-031 accepted; DEV-TASK-027 closed; DEV-TASK-028 remains inactive until Owner reactivation
- Authorization: **Not Authorized** — proposed design Task; no source implementation or schema change, and does not activate DEV-TASK-028
- Last Updated: `2026-12-09`
- Execution Links: None — dependent on DEV-TASK-031 and DEV-TASK-027 closure

## Objective

Finalize Project Cognition (ProjC) as a Project-scoped technical-reality domain and design its bootstrap/read-model/intake recovery boundaries against the finalized Domain Object and WorkPackage model. This Task designs; it does not activate DEV-TASK-028.

## Scope

1. Reconcile docs/cognition/project-cognition.md, current projc schema, services, proposal/publication flows, relationships and tests. Treat ProjC as an existing implemented Project-scoped domain; focus on integrity, evidence freshness, bootstrap/read-model and intake-recovery gaps rather than recreating its object model. Explicitly map legacy Project Cognition references that used the abbreviation PC (including S01-04 / `ai.cognition_*` / `ai.project_knowledge`) to their actual semantics; do not reclassify them as Product Cognition from the abbreviation alone. Use the [PC / ProjC / KB Implementation Baseline](../../capabilities/audits/IDEVANCE-PC-PROJC-KB-IMPLEMENTATION-BASELINE-2026-12-09.md) as initial evidence and refresh at activation.
2. Define repository, tech_stack and repository_module identity, evidence, confidence, freshness and revision lifecycle.
3. Preserve distinction between ProjC repository_module and PC feature_module.
4. Specify typed implements relationship: Project/ProjC owns the assertion; Product/PC endpoint remains independently governed.
5. Define observed remote HEAD vs selected/confirmed analysis commit, multi-repository state and stale/unknown semantics.
6. Design additive, independently degradable Command Center projection for PC/ProjC/KB without changing existing InitItem keys/states/required semantics.
7. Design Verify-to-Intake failure evidence and exact-commit retry, including idempotency, permission, open-report guard and durable-failure limitations.
8. Audit existing ProjC immutability/integrity gaps and define remediation options without modifying source.
9. Define Team human access/confirmation policy while keeping Agent/Runner access explicit Project-bound.
10. Map all decisions and deliverables required before DEV-TASK-028 can be reconsidered.

## Non-goals

- Does not activate DEV-TASK-028.
- No Command Center implementation, retry endpoint, schema migration, backfill or dual-write.
- No automatic Repository binding or placeholder cognition objects.
- No bulk-copy of Requirements/Tasks into KB.
- No PC Product-scope implementation.
- No Team-shared KB storage migration.

## Deliverables

- ProjC domain/lifecycle and evidence specification.
- Repository/commit freshness and multi-repository read-model contract.
- PC–ProjC typed relationship contract.
- Command Center additive read-model design.
- Verify-to-Intake exact-commit recovery design.
- Integrity gap register and migration/API impact map.
- DEV-TASK-028 reactivation readiness checklist (not activation).
- Independent review.

## Acceptance criteria

- ProjC remains Project-scoped and distinct from PC and KB.
- Repository/module evidence is commit-pinned and freshness-aware.
- Project-specific implementation facts cannot silently publish or mutate Product PC.
- Existing InitItem semantics are preserved.
- Retry can only target the exact failed commit and cannot bypass human adoption or idempotency guards.
- Read-model path is strictly read-only and independently degradable.
- DEV-TASK-028 remains Proposed/inactive unless separately reactivated by Owner.

## Conflict policy

This Task owns ProjC design artifacts. Do not modify PC or KB canonical design files; cross-domain decisions are submitted to DEV-TASK-031 integration owner.

## Authorization boundary

Design only. Implementation, migrations, API/UX changes, PR, merge, deployment and release require separate explicit authorization.

## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
