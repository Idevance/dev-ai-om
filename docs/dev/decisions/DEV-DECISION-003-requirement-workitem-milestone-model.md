# DEV-DECISION-003 — Requirement, WorkPackage and Milestone Model

- Status: **Working architecture baseline — owner-confirmed concepts; implementation mapping pending audit**
- Date: 2026-12-08
- Context: DEV-TASK-027 domain-object audit and owner discussion
- Scope: AI-PM product/domain model; this document does not authorize implementation or migration changes.

## 1. Problem

The term WorkItem was previously used for two different concepts; this decision separates them:

1. **WorkPackage** (new product/domain concept): a durable outcome-oriented work aggregate with scope and acceptance conditions. AI-PM continuously organizes and adjusts its work graph, including Tasks, dependencies, human-input requests, risks, decisions and evidence.
2. **WorkObjectEntry** (conceptual name for the existing `core.work_item` implementation): a registry/activity entry for selected existing domain objects, keyed by `target_type + target_id`. It is not a work aggregate and is not a Task parent. The physical table name `core.work_item` remains unchanged for compatibility pending a separate migration decision.

These concepts must not be conflated. Existing implementation is evidence of a prior technical decision, not proof that the product concept is invalid.

## 2. Owner-confirmed product principles

### 2.1 AI-native work management

- A human states the intended outcome, business constraints and authorization boundaries.
- AI-PM analyzes project cognition (ProjC), product cognition (PC), KB, requirements, decisions and repositories.
- AI-PM continuously creates, decomposes, updates, blocks, reorders or proposes cancellation of work as evidence changes.
- Tasks remain independently dispatchable execution contracts for Harness or human assignees.
- AI may adjust the plan within the confirmed outcome and authorization boundary.
- AI must not silently change confirmed business goals, requirement meaning, protected scope, acceptance criteria or authority. Such changes require the responsible human confirmation.
- Completion is evidence- and acceptance-based; it is not a manually maintained percentage or a raw count of completed Tasks.

### 2.2 Requirement

- A Requirement records a human-originated business or product need and its accountable owner.
- A Requirement may evolve continuously. AI may add analysis, questions, assumptions, scenarios and candidate acceptance criteria.
- Preserve the original statement separately from evolving content and confirmed baselines.
- Distinguish AI analysis/inference, contributor input, domain-reviewed facts and owner-confirmed business commitments.
- One Requirement has one accountable Requirement Owner. Multiple Contributors and Domain Reviewers may participate.
- Material changes to business goal, scope, priority, constraints or acceptance baseline require the Requirement Owner's confirmation.
- Requirement Owner is not implicitly the Project Owner, Task assignee, AI-PM or a generic approver.
- A Requirement may exist without a WorkPackage. Internal technical work may exist without a Requirement.

### 2.3 WorkPackage (new product concept)

A WorkPackage is a durable work aggregate with an intended delivery outcome. It organizes the work graph needed to achieve that outcome and exposes its overall delivery state.

- A WorkPackage may link to multiple Requirements; a Requirement may link to multiple WorkPackages.
- A WorkPackage may organize other WorkPackages. The organization relation is many-to-many-capable, not a mandatory single-parent tree.
- Each child WorkPackage retains its own outcome, lifecycle, Tasks and acceptance conditions.
- A WorkPackage may have Tasks, dependencies, human-input requests, risks, decisions, blockers and evidence.
- AI-PM continuously maintains the work graph. The graph may change as discovery and execution produce new evidence.
- WorkPackage status and progress are derived from required outcomes, work state, blockers and evidence; do not equate completion with completed-Task count.
- WorkPackage is not a replacement for Requirement, Task, Milestone, ADR, Issue, Risk or Blocker.

### 2.4 Milestone

A Milestone represents a meaningful outcome checkpoint or acceptance boundary, not merely a date or a grouping of Tasks.

- A Milestone may be associated with multiple WorkPackages; a WorkPackage may contribute to multiple Milestones.
- A Milestone has its own outcome/acceptance criteria and, where appropriate, an acceptance authority.
- Tasks may contribute evidence to a Milestone, but Task-to-Milestone links should not force exclusive ownership.
- A Milestone is optional. Create one when a meaningful checkpoint, staged acceptance, external deadline or governance boundary exists.
- A Milestone is not inherently a WorkPackage. If a Milestone itself requires a substantial independently managed body of work, that work may be represented by a WorkPackage linked to the Milestone.
- Milestone completion must be supported by evidence and required acceptance, not inferred solely from dates or task counts.

## 3. Relationship model

Use typed graph relationships rather than a fixed hierarchy:

| From | To | Cardinality | Meaning |
|---|---|---|---|
| Requirement | WorkPackage | many-to-many | work realizes/contributes to requirement |
| WorkPackage | WorkPackage | many-to-many | work organizes/decomposes into related work |
| WorkPackage | Milestone | many-to-many | work contributes to a checkpoint outcome |
| Task | WorkPackage | many-to-one as default; exceptions require explicit modeling | task is an execution unit of work |
| Task | Milestone | optional many-to-many | task output contributes evidence to a checkpoint |
| Requirement | Milestone | optional many-to-many | checkpoint verifies a requirement outcome |

Do not introduce all relation types blindly. Exact vocabulary, direction, cardinality, cycle rules, authority and lifecycle effects must be audited before schema design.

## 4. Responsibility model

| Role | Accountability |
|---|---|
| Requirement Owner | business meaning, material requirement changes and confirmed requirement baseline |
| Contributor | supplies information, samples, analysis and recommendations |
| Domain Reviewer | confirms facts within an assigned business/technical domain |
| WorkPackage Delivery Owner | accountable for coordinating the work outcome; may be human or governed role assignment |
| Task Assignee | executes a specific Task; may be human or Agent/Harness |
| Milestone Acceptance Authority | confirms checkpoint outcome when formal acceptance is required |
| AI-PM | analyzes, plans, coordinates, tracks evidence and proposes changes; cannot assume human business authority |

A single person may hold multiple roles, but the responsibilities remain distinct.

## 5. Requirement revision and execution basis

- Preserve immutable original input and revision history.
- Keep evolving AI analysis distinct from confirmed requirement baseline.
- A WorkPackage records the Requirement revision/baseline it was planned against.
- When a confirmed Requirement baseline changes, AI-PM identifies affected WorkPackages, Tasks, Milestones and evidence, then proposes impact/replanning.
- Do not silently rewrite the basis of in-flight or completed work.

## 6. Current implementation evidence and gaps (ai-pm/master @ 3354921c)

- Migration 0051 and PA-05 implement `core.work_item` as a registry/projection for independently owned target objects, not as the proposed WorkPackage aggregate. The row stores `target_type`, `target_id`, `project_id`, `title` and normalized status. Current registered types are `task`, `requirement`, `adr`, `issue`, `risk`, `blocker` (0051 + 0052; `pm-application/src/work_item.rs`).
- `core.work_item_relation` links registry row IDs, not arbitrary domain IDs. Its six allowed types are `implements`, `supports`, `affects`, `blocks`, `derived_from`, `references`; it has no explicit decomposition/contains or Milestone-contribution semantics. It should not silently become the authoritative WorkPackage graph.
- The registry's normalized status is a cross-domain projection. Domain lifecycle remains authoritative in the target table and each type has an explicit semantic mapping in `work_item.rs`. Registration refreshes the title; status synchronization is a separate explicit write path. This is consistent with WorkObjectEntry, provided the boundary remains explicit.
- No first-class WorkPackage table/entity, aggregate lifecycle, delivery owner, outcome/acceptance model or WorkPackage-specific relation model was found in the inspected implementation. Recommendation: introduce WorkPackage as a distinct Delivery aggregate only after its invariants and relation model are finalized; optionally register each WorkPackage as a `work_package` WorkObjectEntry for cross-domain discovery/Activity. The registry entry must reference, not duplicate, authoritative WorkPackage state.
- The current baseline `delivery.milestone` row contains `id`, `project_id`, `name`, nullable `planned_at`, `status`, `revision` and `tenant_id`; it has no outcome, acceptance criteria, evidence references or explicit acceptance-authority column. The current UI read model exposes id/project/name/planned_at/status/revision. `delivery.task.milestone_id` is nullable and is a same-project FK, so one Task can currently point to at most one Milestone.
- `SignAcceptance` is a Milestone-level red-line command. The executor locks the Milestone row, checks expected revision, sets status to `accepted`, increments revision and writes an audit row in one transaction. The inspected command carries only project ID, milestone ID and expected revision; the audit before/after records status/revision, not structured acceptance evidence. Policy routes acceptance through pre-confirmation; this is not a general WorkPackage acceptance mechanism.
- Requirement's baseline row has `created_by` and `updated_by`, but no Requirement Owner. `RequirementEntry` and `CreateRequirementRequest` also lack owner fields. `requirement_confirmation.human_principal_id` records who confirmed/rejected a revision; `core.approver_grant` and project Lead authorization determine who may confirm/govern. Creator, Requirement Owner, Project Lead, Approver and confirmer are distinct roles. Code search did not find a `requirement_owner_id` symbol, but a complete scan of all possible external ownership relations remains open.
- The Requirement domain already has structured acceptance criteria and verdict fields. WorkPackage should link to the relevant Requirement revision/baseline and hold only delivery-specific outcomes/acceptance conditions rather than copying Requirement criteria.

## 7. Audit actions before implementation decisions

DEV-TASK-027 must:
1. Complete the Milestone schema, state transition, command/write-path, permission, audit and consumer trace.
2. Complete Requirement owner/approver/creator/assignee distinction across DB, API, MCP, UI and authorization.
3. Preserve the current `core.work_item` registry as WorkObjectEntry and assess the separate WorkPackage aggregate boundary, compatibility and relationship model.
4. Define relation vocabulary and integrity rules only after use cases are mapped.
5. Assess derived progress and acceptance evidence without introducing a manually maintained percentage as authority.
6. Compare migration compatibility and data migration implications; no implementation changes are authorized by this decision note.

## 8. Decision status

The product-level principles in Sections 2–5 reflect owner-confirmed discussion as of 2026-12-08. The concrete database model, API contracts, migration strategy, UI and implementation mapping remain **proposed pending DEV-TASK-027 evidence and a separate implementation authorization**.


## 9. Naming decision — WorkPackage and WorkObjectEntry

The owner-approved terminology direction is:

- **WorkPackage**: the new outcome-oriented aggregate that AI-PM continuously plans and coordinates. It owns the work graph and delivery-level view; it does not replace Requirement, Task or Milestone.
- **WorkObjectEntry**: the conceptual name for the existing `core.work_item` registry row. It provides a common registration/reference and Activity/relationship entry point for selected domain objects. It does not own their business state or lifecycle.
- **Physical compatibility**: keep the existing `core.work_item` table and PA-05 API semantics unchanged until a separately authorized compatibility/migration decision. WorkObjectEntry is initially a domain-language clarification, not a table rename.
- A WorkPackage may itself have a WorkObjectEntry so it can participate in common discovery, relationships and Activity. The entry is a reference/projection, not a second copy of WorkPackage state.
- Do not model WorkPackage as a subtype of WorkObjectEntry or place WorkPackage's Tasks, acceptance criteria, owner or lifecycle inside the registry row.

Relationship vocabulary must distinguish at least: WorkPackage decomposition/organization, WorkPackage-to-Requirement realization, WorkPackage contribution to Milestone, Task execution under WorkPackage, and generic WorkObjectEntry relationships. Reuse of existing PA-05 relation types must be justified semantically; do not overload `implements` or `supports` merely to avoid schema evolution.

## 10. Implementation-boundary recommendation (audit finding)

1. **WorkPackage is a new Delivery aggregate**, not a rename or extension of `core.work_item`. It needs an identity, project scope, outcome, scope/boundary, lifecycle/revision, delivery ownership, and a defined acceptance/evidence contract. Exact columns and state machine remain a design deliverable, not an approved migration.
2. **WorkObjectEntry remains a cross-domain registry/projection.** Keep the physical table and PA-05 behavior compatible. If WorkPackage needs Activity/Feed participation, register it with a new explicit target type only after the registry contract and target validation are updated. Do not use the registry row as the aggregate root.
3. **Keep authoritative typed relationships in the owning domain.** WorkPackage-to-Requirement (including the exact Requirement revision/baseline), WorkPackage-to-WorkPackage, WorkPackage-to-Milestone and Task-to-WorkPackage need explicit semantics and integrity. PA-05 generic relationships may supplement navigation/reference, but should not be overloaded to represent decomposition or acceptance contribution.
4. **Task is execution, not a second delivery aggregate.** Default one primary WorkPackage per Task is a reasonable initial invariant; if shared execution is a real use case, model it explicitly rather than silently permitting ambiguous ownership. Keep Task's independent execution contract and revision snapshots.
5. **Milestone remains a checkpoint/acceptance boundary.** Current Milestone is too thin to implement the owner-confirmed concept without additive schema and evidence design. Preserve the current red-line human acceptance gate; do not infer acceptance from WorkPackage or Task status.
6. **Requirement Owner needs a separate responsibility assignment model.** Do not reuse `created_by`, `updated_by`, `human_principal_id`, Project Lead or Approver as a shortcut. Determine whether a direct accountable-owner field plus contributor/reviewer assignments is sufficient, or whether a typed responsibility relation is needed.
7. Progress should be a derived read model over outcome criteria, Task results, blockers, linked evidence and acceptance decisions. Store snapshots only for reproducibility/cache if necessary; do not make a mutable percentage authoritative.
## 11. Distinguish adjacent planning and product concepts

| Concept | Answers | Does not replace |
|---|---|---|
| Project Goal / Project Goal document | What long-term project outcome and direction are intended? | WorkPackage delivery coordination or Requirement detail |
| Requirement | What business/product conditions, constraints and acceptance criteria must be satisfied? | WorkPackage or Task |
| Product Function | What durable capability does the Product provide or plan to provide? | A specific delivery effort or execution Task |
| WorkPackage | What outcome-oriented body of work is being coordinated, and what work graph is needed to deliver it? | Goal, Requirement, Product Function, Task, TaskPlan or Milestone |
| TaskPlan / Plan Revision | What is the current proposed/approved plan for organizing execution? | Durable delivery outcome identity or Task execution |
| Task | What independently dispatchable execution contract is assigned to a human or Harness? | The broader WorkPackage outcome |
| Milestone | What checkpoint or acceptance boundary marks meaningful progress? | A work container or Task group |
| WorkObjectEntry | How is an independently owned domain object registered for cross-domain discovery, normalized status and Activity? | The object's authoritative domain state/lifecycle |

WorkPackage should have a stable identity across plan revisions and Task changes. TaskPlan revisions may add/remove/reorder Tasks without changing the WorkPackage identity. WorkPackage must not duplicate TaskPlan revision history, Task execution/run data or Product Function identity.
## 12. REST, MCP and SDK boundary recommendation

- The existing REST `/v1/pm/work-items/{item_id}` resource is a read surface for WorkObjectEntry/PA-05, not a WorkPackage API. Keep it backward compatible while the registry concept is clarified.
- WorkPackage should be owned by AI-PM's native application layer. Its create/update/replan operations should use explicit project-scoped commands with revision checks, authorization, audit and event/outbox semantics.
- External MCP/Harness tools remain Task-centric. A WorkPackage summary may be included in a Task's read-only execution context if it materially improves execution, but Harness must not gain WorkPackage mutation authority by implication.
- No WorkPackage type belongs in the SEM or Artifact SDKs. They remain execution-protocol and artifact-service contracts, respectively. WorkPackage is AI-PM-owned business domain state.
- Milestone's existing REST list and command paths are not a complete resource API; any future richer outcome/evidence model must add read/write contracts deliberately rather than treating the current list DTO as the full entity.