# DEV-TASK-031 — Domain Object Target Model Closure

- Status: **Proposed**
- Type: ANALYSIS + DESIGN + DOCUMENTATION + REVIEW
- Goal: DEV-GOAL-001
- Priority: P0 for downstream design; not implementation priority
- Management repository: Idevance/dev-ai-om
- Source repository: Idevance/ai-pm
- Dependencies: DEV-TASK-027 complete and independently reviewed; DEV-TASK-030 security closure accepted and Team model incorporated
- Authorization: **Not Authorized** — proposed design Task; registration only, no source implementation, migration, API change, PR, merge, deployment or release
- Last Updated: `2026-12-09`
- Execution Links: None — dependent on DEV-TASK-027 and DEV-TASK-030 acceptance

## Objective

Produce one current, internally consistent Domain Object target model for AI-PM. Reconcile existing architecture decisions, approved WorkPackage design assets, current source, the Team ownership model and branch-only proposals. This becomes the semantic baseline consumed by WorkPackage, PC, ProjC, KB and AI Collaboration design Tasks.

## Scope

1. Define ownership, identity, lifecycle, authority, revision and tenant/Team/project/product scope for Product, Project, Function, Goal, Requirement, Milestone, WorkPackage, Task, WorkObjectEntry, Evidence and Outcome.
2. Distinguish business aggregates from execution units, registries, read models, projections, transport DTOs and persistence adapters.
3. Reconcile Requirement accountable owner vs creator, confirmer, Project/Team owner, contributor and Task assignee.
4. Reconcile Project Milestone vs dev-ai-om Goal Milestone and WorkPackage vs WorkObjectEntry (the existing core.work_item registry).
5. Reconcile Product Function proposal (ai-pm PR #36) against current master and PC feature/module taxonomy; decide whether it remains a candidate, is adopted, or is superseded. Do not assume PR #36 is current or implemented.
6. Define relationship semantics, cardinality, direction, lifecycle effects, integrity and cycle rules.
7. Map each object to authoritative schema/table, Rust domain/application type, REST/MCP/event DTO and UI/read model where applicable.
8. Define Team ownership and human collaboration boundaries while preserving Tenant isolation and explicit machine/Agent grants.
9. Produce a decision log: confirmed decisions, recommendations, unresolved Owner decisions and rejected alternatives.

## Non-goals

- No source code, schema, migration, API, event or frontend changes.
- No generic cross-repository Domain SDK.
- No implementation of Product Function.
- No PC Product-scope or KB Team-owned storage migration.
- No activation of DEV-TASK-028 or other inactive Tasks.

## Required inputs

- DEV-TASK-027 and its inventory/sharing reports, including final independent review.
- DEV-TASK-030 and accepted Team security implementation evidence.
- DEV-DECISION-003 and current Goal/Milestone registers.
- DEV-PLAN-002 through DEV-PLAN-006, using only latest non-superseded versions.
- Current ai-pm master and relevant open PRs, re-audited at activation.
- Reconcile historical terminology: early Project Cognition used the abbreviation PC before Product Cognition existed; current `pc.*` means Product Cognition and `projc.*` means Project Cognition. Classify legacy `ai.cognition_*` / `ai.project_knowledge` by schema and workflow semantics, never by abbreviation alone; preserve a mapping rather than applying a blanket rename.
- [AI-PM PC / ProjC / KB Implementation Baseline](../../capabilities/audits/IDEVANCE-PC-PROJC-KB-IMPLEMENTATION-BASELINE-2026-12-09.md) as a pinned starting point; refresh all source evidence at activation.
- docs/cognition/kb.md, project-cognition.md and product-cognition.md.
- Current Product Function PR #36 diff and base divergence evidence.

## Deliverables

1. Domain Object target model and glossary.
2. Object ownership/lifecycle/authority matrix.
3. Typed relationship matrix with cardinality and invariants.
4. Source-to-model traceability matrix (schema, Rust, REST, MCP, events, UI).
5. Team/Tenant/machine identity authorization matrix.
6. Migration and rollout dependency map (design only).
7. Owner decision register and independent review report.

## Acceptance criteria

- Every in-scope object has one authoritative owner and explicit scope.
- WorkPackage, WorkObjectEntry, Task and Milestone semantics are unambiguous and non-overlapping.
- Requirement ownership and confirmation authority are independently represented.
- PC, ProjC and KB are not collapsed into one cognition domain.
- Current implementation is distinguished from approved target and branch-only proposal.
- Every material assertion cites current source/document evidence and exact SHA.
- No unresolved P0/P1 semantic contradiction remains; unresolved Owner choices are explicit decision requests.
- Independent reviewer validates the model and traceability before downstream design Tasks consume it.

## Parallelism and write ownership

One design owner controls this canonical model. Other domain audits may run read-only against pinned SHAs. Downstream Tasks submit proposed deltas here; they do not edit this model concurrently.

## Authorization boundary

Registration only. Activation, implementation, migrations, API/event changes, PR creation, merge, deployment and release require separate explicit authorization.

## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
## Owner decision input — Requirement persistence and delivery separation (2026-12-14)

DEV-DECISION-003 §32 is a required domain input for this Task.

The target model and glossary must explicitly record:

1. No standalone generic Baseline or Intent aggregate for the discussed flow. A durable business/product need is persisted as a Requirement; its confirmed Requirement Revision is the authoritative need version.
2. Requirement persistence is independent of delivery scheduling. A Requirement may have no WorkPackage or Task. WorkPackage creation is a separate delivery decision; Milestones are optional and the existing Milestone domain is retained.
3. Requirement revisions preserve history and may add, modify, remove, deprecate, merge or split content. A rejected candidate does not replace the current confirmed revision; reversal of confirmed content uses a later revision.
4. WorkPackage realization pins the exact confirmed Requirement Revision. A new revision triggers bounded impact analysis, not automatic cascade or repinning. Existing Task basis, Milestone history and evidence remain traceable.
5. WorkPackage Revision and Milestone Acceptance Revision are aggregate-owned versions, not generic Baseline entities. Document/design/source baseline labels remain governance/evidence terminology.
6. The model must distinguish confirmed Requirement content, evolving analysis/candidates and delivery authorization/scheduling. A persisted Requirement is not evidence that implementation is authorized.

Do not alter this Task's **Proposed / Not Authorized** status. This input does not activate implementation or authorize source, schema, migration, API, event or frontend changes.
