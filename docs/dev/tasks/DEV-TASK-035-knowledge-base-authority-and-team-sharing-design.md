# DEV-TASK-035 — Knowledge Base Authority and Team-Sharing Design

- Status: **Proposed**
- Type: ANALYSIS + DESIGN + REVIEW + DOCUMENTATION
- Goal: DEV-GOAL-001
- Priority: P1
- Repository: Idevance/dev-ai-om; source audit Idevance/ai-pm
- Dependencies: DEV-TASK-031 accepted; DEV-TASK-030 security baseline accepted; DEV-TASK-027 closed
- Authorization: **Not Authorized** — proposed design Task only; no source/schema/migration changes
- Last Updated: `2026-12-09`
- Execution Links: None — dependent on DEV-TASK-031, DEV-TASK-030 and DEV-TASK-027 acceptance

## Objective

Consolidate KB content authority, revision/publication governance, retrieval evidence and Team-sharing target into one implementation-ready design that does not conflate KB with PC or ProjC.

## Scope

1. Reconcile docs/cognition/kb.md, KB architecture and retrieval baselines, current kb schema/services and current source/tests. Treat `kb.*` as an existing implemented domain; focus on legacy/new system convergence, Team-owned storage and content-authority migration, review integration and retrieval gaps rather than creating another knowledge store. Use the [PC / ProjC / KB Implementation Baseline](../../capabilities/audits/IDEVANCE-PC-PROJC-KB-IMPLEMENTATION-BASELINE-2026-12-09.md) as initial evidence and refresh at activation.
2. Preserve Markdown + Git as authoritative requirement/knowledge body where designated; PostgreSQL stores identifiers, lifecycle state, version references, approval state, audit and events; PageIndex/search/vector indexes are rebuildable derived projections.
3. Define KB Source, Document, Revision and Memory ownership, lifecycle, provenance, immutable revision and publication authority.
4. Distinguish target Team-owned assets with optional Project associations from current schema where Document/Memory remain single-Project-bound.
5. Define Team-wide human read/collaboration/confirmation rules; AI/worker may prepare candidates but cannot formally confirm/publish.
6. Define KB-to-PC and KB-to-ProjC typed relationships without transferring ownership or authority.
7. Reconcile RetrievalPort plan/execute/expand/evidence, /v1/retrieval/query, authority values (current_published, historical_published, draft_candidate, superseded, speculative), RRF sources and bounded traversal.
8. Define index rebuild, freshness, failure/degradation, provenance and citation/evidence behavior.
9. Define current-to-target storage/API migration and rollout constraints, including whether existing data requires explicit owner-led migration. No automatic migration/backfill.
10. Separate existing implementation, partial implementation, gated/proposed capabilities and future design.

## Non-goals

- No KB Team-owned storage migration implementation.
- No automatic content copying or new dual-write.
- No embedding/vector activation unless separately approved.
- No changes to PC/ProjC ownership.
- No publication or confirmation by AI/service.
- No implementation or deployment.

## Deliverables

- KB authority and lifecycle specification.
- Ownership and Team-sharing matrix (target vs current).
- Markdown/Git/PostgreSQL/index authority matrix.
- Retrieval and evidence contract.
- PC/ProjC cross-domain reference contract.
- Migration/rollout and rebuild strategy.
- Capability status matrix with exact source evidence.
- Independent review.

## Acceptance criteria

- No ambiguity about authoritative content vs state vs derived index.
- Current Project-scoped Document/Memory implementation is not represented as Team-owned runtime.
- Draft candidates are excluded from formal retrieval unless an explicitly authorized draft-inspection mode is used.
- Every retrieval result retains domain, object identity, revision, authority and provenance.
- Human confirmation/publication hard gates remain intact.
- KB does not become a generic bucket for Requirements, Tasks or all business objects.
- Design is consistent with DEV-TASK-031 and accepted Team security policy.

## Conflict policy

KB owns its canonical design artifacts. Shared cross-domain semantics are proposed through DEV-TASK-031; do not allocate migrations shared with PC/ProjC/Team/WorkPackage independently.

## Authorization boundary

Design only. Source changes, migration, PR, merge, deployment, release and data operations require separate authorization.

## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
