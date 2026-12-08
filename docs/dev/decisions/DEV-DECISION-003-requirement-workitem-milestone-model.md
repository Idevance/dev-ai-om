# DEV-DECISION-003 — Requirement, WorkItem and Milestone Model

- Status: **Working architecture baseline — owner-confirmed concepts; implementation mapping pending audit**
- Date: 2026-12-08
- Context: DEV-TASK-027 domain-object audit and owner discussion
- Scope: AI-PM product/domain model; this document does not authorize implementation or migration changes.

## 1. Problem

The term WorkItem currently refers to two different concepts:

1. The product/domain concept discussed here: a durable work aggregate with an outcome, scope and acceptance conditions. AI-PM continuously organizes and adjusts its work graph, including Tasks, dependencies, human-input requests, risks, decisions and evidence.
2. The existing `core.work_item` implementation: a registry/activity entry for selected existing domain objects, keyed by `target_type + target_id`. It is not a work aggregate and is not a Task parent.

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
- A Requirement may exist without a WorkItem. Internal technical work may exist without a Requirement.

### 2.3 WorkItem (product concept)

A WorkItem is a durable work aggregate with an intended delivery outcome. It organizes the work graph needed to achieve that outcome and exposes its overall delivery state.

- A WorkItem may link to multiple Requirements; a Requirement may link to multiple WorkItems.
- A WorkItem may organize other WorkItems. The organization relation is many-to-many-capable, not a mandatory single-parent tree.
- Each child WorkItem retains its own outcome, lifecycle, Tasks and acceptance conditions.
- A WorkItem may have Tasks, dependencies, human-input requests, risks, decisions, blockers and evidence.
- AI-PM continuously maintains the work graph. The graph may change as discovery and execution produce new evidence.
- WorkItem status and progress are derived from required outcomes, work state, blockers and evidence; do not equate completion with completed-Task count.
- WorkItem is not a replacement for Requirement, Task, Milestone, ADR, Issue, Risk or Blocker.

### 2.4 Milestone

A Milestone represents a meaningful outcome checkpoint or acceptance boundary, not merely a date or a grouping of Tasks.

- A Milestone may be associated with multiple WorkItems; a WorkItem may contribute to multiple Milestones.
- A Milestone has its own outcome/acceptance criteria and, where appropriate, an acceptance authority.
- Tasks may contribute evidence to a Milestone, but Task-to-Milestone links should not force exclusive ownership.
- A Milestone is optional. Create one when a meaningful checkpoint, staged acceptance, external deadline or governance boundary exists.
- A Milestone is not inherently a WorkItem. If a Milestone itself requires a substantial independently managed body of work, that work may be represented by a WorkItem linked to the Milestone.
- Milestone completion must be supported by evidence and required acceptance, not inferred solely from dates or task counts.

## 3. Relationship model

Use typed graph relationships rather than a fixed hierarchy:

| From | To | Cardinality | Meaning |
|---|---|---|---|
| Requirement | WorkItem | many-to-many | work realizes/contributes to requirement |
| WorkItem | WorkItem | many-to-many | work organizes/decomposes into related work |
| WorkItem | Milestone | many-to-many | work contributes to a checkpoint outcome |
| Task | WorkItem | many-to-one as default; exceptions require explicit modeling | task is an execution unit of work |
| Task | Milestone | optional many-to-many | task output contributes evidence to a checkpoint |
| Requirement | Milestone | optional many-to-many | checkpoint verifies a requirement outcome |

Do not introduce all relation types blindly. Exact vocabulary, direction, cardinality, cycle rules, authority and lifecycle effects must be audited before schema design.

## 4. Responsibility model

| Role | Accountability |
|---|---|
| Requirement Owner | business meaning, material requirement changes and confirmed requirement baseline |
| Contributor | supplies information, samples, analysis and recommendations |
| Domain Reviewer | confirms facts within an assigned business/technical domain |
| WorkItem Delivery Owner | accountable for coordinating the work outcome; may be human or governed role assignment |
| Task Assignee | executes a specific Task; may be human or Agent/Harness |
| Milestone Acceptance Authority | confirms checkpoint outcome when formal acceptance is required |
| AI-PM | analyzes, plans, coordinates, tracks evidence and proposes changes; cannot assume human business authority |

A single person may hold multiple roles, but the responsibilities remain distinct.

## 5. Requirement revision and execution basis

- Preserve immutable original input and revision history.
- Keep evolving AI analysis distinct from confirmed requirement baseline.
- A WorkItem records the Requirement revision/baseline it was planned against.
- When a confirmed Requirement baseline changes, AI-PM identifies affected WorkItems, Tasks, Milestones and evidence, then proposes impact/replanning.
- Do not silently rewrite the basis of in-flight or completed work.

## 6. Current implementation evidence and gaps (ai-pm/master @ 3354921c)

- PA-05 and migration 0051 implement `core.work_item` as a registry for selected target objects, not as the WorkItem aggregate described above.
- `core.work_item_relation` has six current relation types: `implements`, `supports`, `affects`, `blocks`, `derived_from`, `references`. None explicitly captures WorkItem decomposition or contribution to a Milestone.
- The inspected architecture DDL defines `delivery.milestone(id, project_id, name, planned_at, status, revision)` with project-scoped uniqueness. `delivery.task.milestone_id` is nullable and protected by a same-project composite FK. Thus the current schema permits each Task to reference at most one Milestone; it does not model a Task contributing to several Milestones.
- The inspected baseline DDL for `delivery.requirement` contains identity/title/lifecycle/current-revision fields but no Requirement Owner column. The current `RequirementEntry`/`RequirementRow` and `CreateRequirementRequest` also expose no owner field. Requirement revision confirmation records a human confirmer; lifecycle governance currently refers to project Lead / explicit Approver. No first-class Requirement Owner was observed in these inspected paths. Continue searching for an external ownership relation before declaring the absence exhaustive.
- Existing Requirement confirmation authority and Requirement Owner are different concepts. A Project Owner/Lead, revision confirmer or Approver must not be silently treated as the Requirement Owner.
- The current Milestone read model exposes only `id`, `project_id`, `name`, `planned_at`, `status`, `revision`. Command executor exposes create, adjust planned date and sign acceptance paths. The acceptance command is a protected/red-line operation; this means Milestone currently has a real lifecycle/acceptance role, although its base schema is much thinner than the proposed outcome-checkpoint model.

## 7. Audit actions before implementation decisions

DEV-TASK-027 must:
1. Complete the Milestone schema, state transition, command/write-path, permission, audit and consumer trace.
2. Complete Requirement owner/approver/creator/assignee distinction across DB, API, MCP, UI and authorization.
3. Reconcile current `core.work_item` registry against the proposed WorkItem aggregate; assess whether to retain, rename conceptually, extend or introduce a separate aggregate.
4. Define relation vocabulary and integrity rules only after use cases are mapped.
5. Assess derived progress and acceptance evidence without introducing a manually maintained percentage as authority.
6. Compare migration compatibility and data migration implications; no implementation changes are authorized by this decision note.

## 8. Decision status

The product-level principles in Sections 2–5 reflect owner-confirmed discussion as of 2026-12-08. The concrete database model, API contracts, migration strategy, UI and implementation mapping remain **proposed pending DEV-TASK-027 evidence and a separate implementation authorization**.
