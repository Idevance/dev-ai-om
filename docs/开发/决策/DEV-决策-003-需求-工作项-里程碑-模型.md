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
## 13. Proposed relationship model V1 (audit recommendation; not an implementation authorization)

### 13.1 Canonical relationship semantics

| From | To | Cardinality | Canonical meaning | Authority / constraints |
|---|---|---:|---|---|
| WorkPackage | Requirement | M:N | `realizes` / addresses a Requirement outcome | Pin the exact approved Requirement revision that formed the delivery basis; one Requirement may require several WorkPackages and one WorkPackage may address several Requirements. A new Requirement revision does not silently rewrite the pin; AI-PM performs impact analysis and proposes an explicit re-baseline. |
| WorkPackage | WorkPackage | M:N directed | `decomposes_into` | A directed acyclic graph (DAG), not a strict tree: a child may have multiple parent packages when independently justified. Reject self-edge and cycles; parent progress is derived from its own outcome plus child evidence, never copied from child status. |
| WorkPackage | Milestone | M:N | `contributes_to` a checkpoint | A Milestone may collect outcomes from several WorkPackages; a WorkPackage may contribute to several Milestones. The edge records contribution scope/requiredness, not Task scheduling dependency. Milestone acceptance remains its own protected decision. |
| WorkPackage | Task | 1:N primary assignment | `contains` / execution member | A Task has at most one primary WorkPackage to prevent ambiguous delivery ownership and double-counted progress. A WorkPackage has zero or many Tasks. Do not add multi-package Task membership in V1 unless a concrete shared-execution case justifies explicit secondary contribution semantics. |
| Task | Task | M:N directed | `depends_on` | Remains exclusively `delivery.task_dependency`: execution ordering, condition evaluation, cycle prevention and unlock propagation. It is not a WorkPackage decomposition edge. |
| Task | Requirement | M:N revision-pinned execution basis | `implements` / execution basis | Keep the existing Task-to-approved-Requirement-revision link for exact execution traceability. It does not replace WorkPackage-level Requirement coverage. |

### 13.2 Direction, identity and revision rules

1. Keep relationship rows as first-class, typed Delivery-owned records. Every edge has stable identity, tenant/project scope, actor/source, reason, created/updated timestamps, revision or lifecycle, and audit provenance. Do not store these semantics only as PA-05 registry edges.
2. WorkPackage-to-Requirement edges must pin `requirement_id` and `requirement_revision_id` (and validate that the revision belongs to that Requirement and project). The pinned revision is the execution/coverage basis, not a live pointer. Re-baselining is an explicit audited operation.
3. WorkPackage decomposition edges are directed and acyclic. Use a project-scoped graph lock for concurrent edge writes, following the proven Task Dependency lock discipline; a recursive query alone without concurrency serialization is insufficient to guarantee acyclicity.
4. WorkPackage-to-Milestone edges express contribution, not containment. Preserve the current `delivery.task.milestone_id` field and read contract during compatibility transition; do not infer a unique WorkPackage/Milestone mapping from it. Any eventual deprecation requires consumer inventory, deterministic backfill, and compatibility window.
5. WorkPackage-to-Task primary assignment is unique per Task. A Task without a WorkPackage remains valid for legacy/administrative execution; a WorkPackage without Tasks is valid while discovery, human input, or planning is in progress.
6. Cross-project and cross-tenant edges are forbidden and must be guaranteed by composite foreign keys, not only application checks. Cross-domain links to PC/ProjC/KB use their owning domain's relationship/evidence contracts, not direct foreign keys into those schemas.

### 13.3 Three separate acceptance layers

- **Requirement acceptance criteria** define whether the requested business/product outcome is satisfied. They remain Requirement-owned and are already represented by `delivery.requirement_acceptance_criterion`; WorkPackage references the relevant Requirement revision and does not copy these criteria.
- **Task acceptance criteria** define whether one executable Task has delivered its contract. They remain Task-owned (`delivery.task_acceptance_criterion`) and are evaluated through Task review.
- **Milestone acceptance criteria** define whether a checkpoint has been reached across its contributing WorkPackages. The current Milestone schema does not yet provide structured criteria/evidence. A future additive model should attach criteria and evidence to the Milestone/checkpoint, then require an authorized human sign-off for the protected `accepted` transition.

Acceptance must not cascade: a Task passing review does not automatically accept a WorkPackage; a WorkPackage reaching its outcome does not automatically accept a Milestone; a Milestone being accepted does not rewrite Requirement acceptance. These decisions may consume each other's evidence, but retain distinct authority and audit records.

### 13.4 Requirement and WorkPackage responsibility

- Requirement: exactly one accountable human Requirement Owner for the current active responsibility assignment; zero or more Contributors and Domain Reviewers. Ownership transfer is explicit, effective-dated/audited and does not change revision authorship or confirmation history.
- WorkPackage: one Delivery Owner accountable for delivery coordination; zero or more Contributors. This role is distinct from Requirement Owner, Project Owner/Lead, Task Assignee and Milestone Acceptance Authority.
- Task: existing Assignee remains the execution responsibility for that Task; may be a human or permitted execution principal according to current policy.
- Milestone: acceptance authority is determined by the protected human approval policy, not inferred from WorkPackage Owner or Requirement Owner.
- AI-PM is the planner/coordinator and can propose/maintain assignments only within authority rules. It cannot become the accountable business owner merely because it created or decomposed an object.

### 13.5 Progress and derived state

WorkPackage progress is a derived read model, not a manually edited percentage. Inputs include its outcome/acceptance criteria, primary Tasks and their reviewed evidence, child WorkPackages, blockers, unresolved human inputs, pinned Requirement revisions and accepted Milestone contributions. The model must distinguish at least: not started, active, blocked, awaiting human input/decision, in review, outcome achieved, accepted/closed and cancelled. Exact lifecycle values and aggregation rules require a separate state-machine design. Child status is evidence, not a value blindly inherited by the parent.

### 13.6 Open design points before implementation

- Whether a WorkPackage can be formally accepted independently of a Milestone, or only marked outcome-achieved and then accepted by a human through a dedicated decision.
- Whether a WorkPackage decomposition child may be shared across parents in all cases, or whether some WorkPackage types require exclusive ownership. Proposed V1 permits multiple parents but counts child evidence only once in project-level rollups.
- Whether WorkPackage-to-Milestone contribution edges need a `required | optional | informational` contribution kind and milestone-specific outcome criteria.
- Whether Task primary assignment should be mandatory for all new executable Tasks after migration, while allowing legacy unassigned Tasks.
- Whether responsibility assignments are stored as direct owner columns plus assignment tables, or one typed responsibility table. The contract must preserve one accountable Requirement Owner while supporting contributors/reviewers and history.
## 14. Compatibility and serialized-contract findings

- The existing `ProjectCommand` is a Serde adjacently tagged enum (`kind` + `data`) and contains `CreateTask`, `UpdateTaskStatus`, Requirement revision approval, Milestone schedule adjustment and red-line `SignAcceptance`; it has no WorkPackage command variants. New WorkPackage operations should be additive commands with explicit project scope, expected aggregate revision and actor/authorization policy. Do not repurpose `CreateTasks` or `CreateMilestones` payloads.
- The existing `TaskContextRow` serializes `task_id`, `title`, `status`, `revision`, optional `requirement` and optional `milestone`. The SQL selects the most recently created linked Requirement revision across the Task's `task_requirement` rows, and reads the legacy `task.milestone_id`. It does not return the exact list of pinned Requirement basis rows and has no WorkPackage summary.
- `link_task_requirement` currently permits multiple `(task_id, revision_id)` rows, while the S02 target model documents one stable Task↔Requirement association with an optional pinned revision. `task_context` then chooses the latest linked revision. This is a compatibility/semantic gap: do not let a new WorkPackage read context repeat the ambiguous latest-revision selection. Return explicit Requirement identity + pinned revision references, and preserve multiple revisions only if they represent intentional historical execution bases.
- Existing REST `/v1/pm/work-items/{item_id}` serializes WorkObjectEntry detail, generic PA-05 relations and Activity. The route name and serialized `target_type`/`target_id` are legacy compatibility contracts; do not rename them in place. A WorkPackage API should be a separate resource and DTO.
- Existing Milestone list/read contracts are thin and do not expose acceptance criteria/evidence. Adding structured milestone outcome/evidence fields should be additive; avoid changing the meaning of existing `status='accepted'` or the current `SignAcceptance` red-line command in place.
- No new WorkPackage event schema was found in the inspected source. Prefer versioned, domain-specific outbox event types (`work_package.created`, `work_package.scope_changed`, `work_package.task_assigned`, `work_package.outcome_achieved`, etc.) carrying stable IDs and aggregate revision; do not overload TaskRun events, TaskReady, or PA-05 Activity as the authoritative event stream.
## 15. Event and audit integration boundary

- AI-PM already has a transactional Outbox port: append requires the caller's business transaction, uses a tenant-scoped idempotency key and is consumed at least once. New WorkPackage domain events must be appended in the same transaction as the authoritative WorkPackage change.
- `pm-application::outbox::CATALOG` is the single runtime registry for event type, version, producer, handler availability and default enablement. Existing Requirement event names are registered but currently `has_handler=false` and `enabled_by_default=false`; registration does not mean production is enabled. No WorkPackage event family is currently registered.
- New WorkPackage event types should be registered only with explicit event version, producer, consumer/handler and payload contract. Do not emit unhandled events. Use stable aggregate identity + revision + causation/correlation IDs and an idempotency key; do not rely on PA-05 Activity as the integration event stream.
- PA-05 Activity remains the user-facing timeline projection. Outbox is the integration delivery mechanism. TaskRun events remain execution telemetry. These three records serve different purposes and must not be merged.
### 13.7 Recommended defaults for the remaining design choices

1. **WorkPackage outcome vs formal acceptance:** V1 should distinguish `outcome_achieved` (evidence-backed delivery result) from `accepted` (a formal human decision). Do not require a separate human sign-off for every WorkPackage by default. Use formal WorkPackage acceptance only when a contract/customer/business boundary explicitly requires it; Milestone remains the normal phase-level formal acceptance boundary.
2. **Child package sharing:** retain the proposed directed DAG and permit a child WorkPackage to have multiple parents. Progress/read models must deduplicate by stable child identity and must never sum the same child evidence multiple times. If future package types require exclusive ownership, encode that as a package-type invariant rather than globally forcing a tree.
3. **Responsibility persistence:** prefer typed Delivery responsibility-assignment tables over one polymorphic `(object_type, object_id)` table. Requirement and WorkPackage assignments have different domain invariants and should retain real FKs. Each table should preserve assignment history and enforce at most one current `accountable_owner` per object (partial unique index or equivalent transactional guard); Contributors and Reviewers are many-valued roles. The existing Product `owner_principal_id` is a useful single-owner precedent, but does not provide the complete Requirement responsibility model.
4. **Task primary membership:** permit legacy and administrative Tasks without a WorkPackage. For a Task created as part of a WorkPackage delivery, require one primary WorkPackage association. V1 should not allow one Task to have multiple primary packages.
5. **Milestone acceptance evidence:** add a separate, revisioned checkpoint-criteria/evidence model. Keep evidence references immutable or append-only and preserve the existing human red-line SignAcceptance gate; do not let a passing WorkPackage or Task automatically set Milestone to accepted.

## 16. Source revalidation — Requirement responsibility, Outbox and related PRs (2026-12-08)

This section records an additional read-only pass against AI-PM master `3354921c992171343e7c285043942ee856327588`. It does not approve implementation or change the proposed relationship model in §§13–15.

### 16.1 Requirement Owner is still a distinct missing contract

Repository-wide indexed searches for `requirement_owner`, `accountable_owner`, `responsibility_assignment`, `owner_principal_id`, `owner_id` and Requirement/Owner combinations returned no Requirement-specific accountable-owner field or assignment contract. The concrete `owner_principal_id` hits correspond to Product, Device and Project/initialization ownership. Artifact Service `owner_type/owner_id` is a generic artifact reference, not a Requirement responsibility assignment. The inspected Requirement DTO/application paths expose creator/updater and revision-confirmation actor, not a current accountable Requirement Owner.

This supports the design gap stated above, but the search is not yet a literal exhaustive scan of every migration, trigger, relation table and legacy assignment representation. Therefore the correct finding is **no first-class Requirement Owner contract found in the inspected schema/application/API paths**, not an absolute claim that no indirect or legacy representation exists anywhere.

PR #48's correction that `approve_requirement_revision` is a red-line requiring `project_owner` is an approval-authority safeguard. It does not create a Requirement Owner. Requirement accountability and the authority to confirm a revision must remain separate roles.

### 16.2 Outbox runtime and wire-contract trace

The runtime `pm-application::outbox::CATALOG` contains 36 event types: 21 with handlers and 15 deliberately disabled because no handler exists. The disabled set comprises two Review events, eight Requirement events and five Design/ADR/Baseline events. In particular, the eight Requirement event names are registry placeholders, not active event flows; `has_handler=false` makes them non-producible regardless of environment configuration. No WorkPackage event family is registered.

The 21 active event registrations are assembled by `pm-infrastructure::outbox_handlers::register_all_handlers` plus `register_kb_pc_handlers`. The former wires TaskReady, DeliverySubmitted, RunCompleted and two Document Processing event types; the latter wires 16 KB/PC/ProjC/Intake/processing event types. Both `pm-worker` and `ai-pm-worker` call the same assembly and assert catalog consistency at startup because they share the same outbox table.

Producer paths inspected include Task readiness/dependency unlock, delivery submission, Run completion, Document Processing settlement, Intake receipt/dispatch, PC and ProjC proposal/publication, KB memory approval and KB document revision publication, plus KB/PC/ProjC result/failure events. Review event emission checks `event_is_enabled` and therefore does not emit the currently disabled Review event names. Cross-service wire declarations live in `kb-pc-contracts::events::CATALOG` (16 versioned event contracts); the application catalog is the runtime handler/enablement registry. Transactional append, tenant-scoped idempotency, at-least-once delivery, retry/dead-letter and idempotent consumer requirements remain the governing mechanics.

This is a source-level producer/consumer registration trace. Full field-by-field payload compatibility, replay behavior and integration tests remain implementation gates. The event model does not change the conclusion that WorkPackage needs its own future typed events and that PA-05 Activity / TaskRun telemetry are not substitutes.

### 16.3 Open PR branch comparison

All comparisons below use current master `3354921c992171343e7c285043942ee856327588` as the base:

| PR | Head | Ahead / behind | Change scope | Consequence |
|---|---|---:|---|---|
| #23 Planner | `df81405646b060a7a17acbb95d14537317e0a7a9` | 21 / 103 | Documentation only | Candidate architecture, not implementation; must rebase and reconcile with current master |
| #29 Agent orchestration | `85197ccecbc3360702590412ab6ef2f33af27c14` | 23 / 99 | Documentation only | Candidate architecture, not implementation; must rebase and reconcile |
| #36 Product Function | `c35191165a7923ceacaf8c2b5bff1d20437e74e2` | 5 / 97 | Documentation only | Candidate Product capability model; terminology should identify PA-05 as WorkObjectEntry |
| #48 trusted-human/MCP | `312618729a42d47b5115846f6b236496263b6050` | 39 / 1 | Code/tests/docs | Relevant security correction; currently not CI-green |

PR #48 latest observed workflow run fails because Linux and Windows jobs cannot resolve the legacy `cognivance-artifact-client` dependency from the private Kellnr registry (`192.168.2.12:16444` unreachable). The public-registry job also fails its Digua crates.io lockfile verification. This indicates dependency source/lockfile convergence work is required; it does not prove a source defect in the auth changes, but CI must be green before merge. No review submission was present in the queried review list.

These PR comparisons are compatibility evidence only. No PR was rebased, modified, approved or merged by this audit.

### 16.4 Implementation gates retained

1. Finish a literal migration/schema/trigger and assignment-table scan for Requirement ownership before finalizing its persistence shape.
2. Complete event payload compatibility and replay/integration coverage before adding WorkPackage events.
3. Reconcile PR #23/#29/#36 with current master before any merge decision; resolve PR #48 registry/lockfile failures and revalidate its latest head.
4. Keep all relationship cardinalities and responsibility persistence in §§13–15 as recommendations until the Owner explicitly confirms the remaining design defaults.
5. No schema, migration, REST/MCP command, UI, Outbox event or runtime implementation is authorized by this design audit.


## 17. Owner decision — Domain Model V1.0 baseline confirmed (2026-12-08)

**Status: CONFIRMED BY PROJECT OWNER.** The five recommended defaults in §§13–15 are now the approved Domain Model V1.0 design baseline. They are no longer unresolved alternatives. This approval is for the domain model and design constraints; it is not authorization to change AI-PM production code, database schema, migrations, REST/MCP contracts, UI, Outbox runtime or merge any implementation PR.

### 17.1 Confirmed defaults

1. **WorkPackage outcome vs formal acceptance:** keep `outcome_achieved` distinct from formal `accepted`. Do not require a separate formal acceptance for every WorkPackage by default; introduce it only where a contract or explicit business boundary requires it.
2. **WorkPackage decomposition:** allow a directed M:N `decomposes_into` DAG, including multiple parents for a child. Reject self-edges and cycles. Progress/read-model aggregation deduplicates children by stable WorkPackage identity.
3. **Responsibility model:** use separate typed `requirement_responsibility` and `work_package_responsibility` assignments. Each Requirement and WorkPackage has at most one current Accountable Owner; multiple Contributors and Domain Reviewers are allowed. Preserve assignment history and auditable changes.
4. **Task primary assignment:** every newly created delivery Task must have exactly one Primary WorkPackage. Existing/legacy Tasks and administrative Tasks may remain unassigned. This does not change Task execution ownership: Task Assignee remains the person/Agent/Harness responsible for execution.
5. **Milestone acceptance:** Milestone owns its own revisioned acceptance criteria and evidence. Formal Milestone acceptance remains a protected human decision through the existing SignAcceptance governance boundary.

### 17.2 Consequences for subsequent design

- Requirement Owner, WorkPackage Delivery Owner, Project Owner/Lead, Task Assignee and Milestone Acceptance Authority are distinct responsibility/authority concepts. No implicit role substitution is allowed.
- Typed responsibility records are the approved direction; polymorphic `object_type/object_id` ownership tables are not the V1.0 design.
- WorkPackage decomposition and Milestone contribution are domain relationships, not Task dependency edges.
- Requirement-to-WorkPackage links remain pinned to an approved Requirement revision. Re-baselining is explicit and auditable.
- The existing PA-05 `core.work_item` remains WorkObjectEntry registry/activity projection, not the WorkPackage aggregate.
- Implementation must preserve current Task, TaskRun, TaskPlan, Task Dependency and Harness Session boundaries.

### 17.3 Approval scope and remaining verification

This Owner decision establishes the V1.0 domain design baseline. It does **not** authorize schema/migration/API/MCP/UI/Outbox code changes, production rollout, or merge of any PR. Before implementation planning is finalized, complete the remaining exhaustive schema/migration/trigger scan for Requirement ownership and assignment patterns, field-level Outbox contract/replay audit, and current-master semantic reconciliation of related PR proposals. Any technical constraint that makes a confirmed rule unsafe or impossible must be raised as a new explicit decision request rather than silently weakening the baseline.


## 18. Exhaustive migration/schema responsibility scan — evidence and implementation implications (2026-12-08)

### 18.1 Scan scope and source pin

The current AI-PM `master` ref was re-read and pinned to `3354921c992171343e7c285043942ee856327588`. Its recursive Git tree contains 4,258 entries and **62 SQL migration files** (`0001_baseline.sql` through `0062_project_lifecycle_deleted.sql`). All 62 migration files were retrieved and searched for Requirement, Milestone, WorkPackage/WorkItem, owner, responsibility, assignment, assignee, principal, approval, confirmation and acceptance-criterion structures. The baseline table definitions, relevant constraints/FKs, and current Requirement request/read DTOs were also inspected.

### 18.2 Definitive Requirement ownership result

The baseline `delivery.requirement` columns include `created_by` and `updated_by`, but no accountable/owner principal. `delivery.requirement_revision` includes `created_by` and legacy `approved_by`; `delivery.requirement_confirmation` records `human_principal_id`, revision, action, reason and confirmation time. `delivery.requirement_acceptance_criterion` includes criterion verdict actor/time and creator. These are authorship, revision authorship, confirmation authority and criterion verdict facts; none represents a current Requirement Owner.

Current `CreateRequirementRequest` accepts code/title/description/type/priority/markdown and proposal-level finding IDs, but no owner. `RequirementEntry` exposes identity, lifecycle, revision and timestamps, but no owner. Searches of the current application/API source found no Requirement-specific responsibility command or read contract.

No migration in the 62-file chain creates a Requirement Owner or Requirement responsibility-assignment table. No relevant trigger or FK encodes such ownership. This closes the earlier qualification: **the inspected complete migration chain and current Requirement API/application DTOs contain no first-class Requirement Owner persistence or contract.**

### 18.3 Existing owner-like structures — not reusable as Requirement ownership

| Existing structure | Semantics | Why it is not Requirement responsibility |
|---|---|---|
| `core.project_member` role `owner` | Project governance membership | Project-level, not Requirement-level; multiple membership rows are allowed. |
| `core.approver_grant` | Project-scoped approval permission grant | Authorization to approve, not business accountability; revocable grant. |
| `core.team_member` role `owner` | Team membership; composite key (team, principal) | Organizational ownership; permits multiple owners. |
| `core.product_member` role `owner` | Product membership; composite key (product, principal) | Product ownership; permits multiple owners. |
| `devenv.device.owner_principal_id` | One device owner principal | Device lifecycle/security ownership; not a reusable domain assignment model. |
| `delivery.task.assignee_id` | Task execution assignee | Execution responsibility, not Requirement or WorkPackage accountability. |
| `requirement_confirmation.human_principal_id` / `requirement_revision.approved_by` | Revision confirmation actor / legacy approval column | Decision evidence, not ongoing responsibility. |
| `pc.relationship_type.owner_domain` | Domain authority allowed to confirm a relationship type | Domain-level relationship governance; not object ownership. |

No generic responsibility assignment table was found. This supports the confirmed decision to introduce typed `requirement_responsibility` and `work_package_responsibility` records rather than overloading any existing structure.

### 18.4 Related existing constraints and gaps

- `delivery.task.milestone_id` is nullable and references `delivery.milestone(project_id,id)`; a Task can point to at most one Milestone. This is not a Milestone↔WorkPackage contribution relation.
- `delivery.task_requirement` is revision-pinned and keyed by `(task_id, revision_id)`; it is Task execution-basis traceability, not WorkPackage Requirement coverage. Its project-scoped FK structure is a useful precedent, but its key shape should not be copied blindly.
- `delivery.task_dependency` is a separate Task execution graph. Its cycle/ordering semantics must not be reused as WorkPackage decomposition or Milestone contribution.
- Requirement and Task have separate acceptance-criterion tables. Milestone has no dedicated acceptance-criterion/evidence table in the migration chain; its current row is limited to identity/project/name/planned_at/status/revision/tenant.
- `core.work_item` / `core.work_item_relation` are PA-05 registry and generic Activity/relationship projection. They are not typed Delivery aggregates. Their generic relation rows do not provide the confirmed WorkPackage constraints (typed revision pins, same-project composite ownership, DAG cycle control, role cardinality, effective-dated responsibility).
- Existing task creation/read/command DTOs do not carry a WorkPackage identifier. The confirmed “new delivery Task must have one Primary WorkPackage” rule therefore requires a staged contract transition; it cannot be made a NOT NULL column immediately while historical Task rows and existing producers remain.

### 18.5 Implementation constraints derived from the confirmed baseline

1. Add Delivery-owned WorkPackage aggregate and typed relationship/assignment records additively; do not mutate `core.work_item` into the aggregate.
2. Use project- and tenant-scoped composite FK/unique anchors for typed links, following the stronger existing Delivery patterns. Cross-domain KB/PC/ProjC links remain through domain contracts/evidence, not cross-schema business FKs.
3. Enforce one current Accountable Owner per Requirement/WorkPackage with a transactional guard and partial uniqueness (or equivalent safe temporal model); preserve assignment history, actor, reason and effective interval. Contributors and Reviewers remain multi-valued.
4. Enforce WorkPackage decomposition DAG acyclicity transactionally under project-scoped serialization/locking; reject self-edge and cycles. Deduplicate child WorkPackages by stable identity in all aggregate progress queries.
5. Enforce at most one Primary WorkPackage per Task with a unique task-side constraint. New delivery Task creation must provide a valid same-project Primary WorkPackage after the new aggregate and API flow are deployed. Keep historical/administrative Task rows nullable and explicitly classify administrative creation paths.
6. Do not enforce the new Task requirement at the DB column level until backfill/classification and all Task creation producers are reconciled. Recommended rollout: schema additive + nullable relation; WorkPackage creation/read path; AI-PM planner creates package before or atomically with delivery Tasks; update REST/MCP and all internal producers; observe and repair unassigned new delivery Tasks; then enforce application-level hard gate and DB constraint only for classified delivery Tasks.
7. Add revisioned Milestone acceptance criteria/evidence and protected human acceptance command; preserve existing `SignAcceptance` revision guard and audit semantics.
8. Progress remains a derived read model; do not add a mutable manually maintained percentage as authority.

### 18.6 Status

The complete 62-migration scan closes the Requirement Owner schema-absence question for the current master baseline. The five Owner-confirmed Domain Model V1.0 defaults remain authoritative. Remaining implementation-readiness work is API/command producer inventory for staged Task enforcement, detailed constraint/index design, event payload/replay audit and implementation sequencing. This is still design/audit work; no code or database change is authorized.


## 19. Task creation producer inventory — Primary WorkPackage enforcement impact (2026-12-08)

The confirmed rule applies to **new delivery Tasks**, not every generic/administrative Task. The current master source has several distinct production write paths; they must be migrated together. A database-only constraint or REST-only update would leave bypasses.

| Producer | Current write path | Current behavior | Required V1.0 adaptation |
|---|---|---|---|
| Human REST create | `POST /v1/pm/tasks` → `pm_write::create_task` | Human-only REST gate; nullable milestone/assignee; no WorkPackage ID | Require a Primary WorkPackage for delivery intent; allow explicitly classified administrative Task without one. |
| AI Discovery decomposition | `pm-ai::discovery_writeback` → `pm_write::create_task` | AI may create draft Tasks in approved scope; currently no WorkPackage aggregate is created/linked in this path | Orchestrator must create/reuse a WorkPackage from the accepted outcome/Requirement context and attach each delivery Task before commit. Human remains the only actor who moves Task to ready. |
| AI Planner single command | `ProjectCommand::CreateTask` → `PgCommandExecutor::create_task` | Direct command insertion of one draft Task | Command payload must carry a valid WorkPackage ID or a typed administrative classification; validate same tenant/project in the transaction. |
| AI cold-start batch | `ProjectCommand::CreateTasks` → `PgCommandExecutor::create_tasks` | Resolves optional Requirement/Milestone/Assignee references and inserts batch Tasks; unresolved refs become findings | Each delivery TaskDraft must resolve to one Primary WorkPackage; batch must create/reuse WorkPackages first or carry stable package keys resolved inside the same transaction. |
| Repository import proposal | `project_import::propose_import` emits `CreateTasks` commands | Proposal/approval pipeline, then the same batch command executor | Import proposal must include delivery package grouping and stable package references; no task can silently remain unassigned after approved apply. |
| Approved TaskPlan materialization | `task_plan::materialize_plan` | AI can mechanically materialize approved TaskPlan revisions; inserts Task rows directly in one transaction | TaskPlan revision must bind to a WorkPackage or contain an explicit package key for each delivery Task; materialization validates and writes the primary assignment atomically. |
| MCP | Current MCP tool surface has no `pm_create_task` tool; MCP is primarily Task context/execution/reporting | No independent Task creation writer identified in the MCP tool registry search | Keep MCP execution tools from inventing package-less delivery Tasks; if future create-task tool is introduced, it must obey the same domain command and Primary WorkPackage guard. |

### 19.1 Critical sequencing consequence

There is no single existing Task creation funnel. The current application service `pm_write::create_task` is used by REST and Discovery, while ProjectCommand handlers and TaskPlan materialization contain their own transactional INSERT paths. Therefore the implementation must first centralize or share a transaction-safe WorkPackage assignment validator/writer, then wire every producer to it. A REST-only validation or nullable column alone does not satisfy the confirmed invariant.

### 19.2 Recommended rollout gates

1. Add WorkPackage aggregate and nullable typed Primary Task assignment with same-tenant/project composite constraints; do not backfill legacy Tasks by guessing package membership.
2. Add explicit WorkPackage binding to TaskPlan revisions and command DTOs; update discovery decomposition, single/batch commands, import proposal apply and human REST create.
3. Classify the small set of legitimate administrative Tasks explicitly; absence of WorkPackage must not become an undocumented generic bypass.
4. Run producer-level contract tests asserting: delivery Task without package rejected; package from another project/tenant rejected; duplicate primary assignment rejected; admin Task exception accepted only with explicit classification; retries remain idempotent.
5. Instrument and observe newly created delivery Tasks for missing Primary WorkPackage; only after every producer is deployed and clean should the DB/app hard gate be enabled.
6. Keep legacy Tasks nullable and expose unassigned legacy rows as migration debt, not silently auto-assign them.

No producer, command, API or database implementation was changed in this audit.


## 20. Outbox wire-contract compatibility findings — field-level pass (2026-12-08)

### 20.1 Runtime catalog is not equivalent to complete producer coverage

The 36-entry runtime catalog and 21 registered handlers establish that a consumer is wired; they do **not** prove every event has a fully implemented business producer. A source cross-check found:

- Real producers confirmed: Intake receipt/routing; repository-snapshot KB analysis and cognition signal; KB Memory approval; KB document revision publication; PC analysis NO_CHANGE result; PC analysis proposal; PC/ProjC cognition version publication; ProjC proposal; processing failure. The non-repository KB and no-document PC paths intentionally retain Phase 3 stub behavior.
- `PC_DECISION_SUBMITTED` has an Intake producer but its consumer is explicitly `PcDecisionSubmittedStub`, which emits a placeholder PC proposal ref. This is an acknowledged stub path, not a complete Product Decision domain flow.
- `PC_CONFLICT_DETECTED` and `PC_EVIDENCE_REQUESTED` have registered handlers and wire contracts, but no first-party business producer implementation was found in the inspected source references. The runtime catalog labels both producers as PC stubs. Keep them as registered-but-no-real-producer capabilities until proven otherwise; do not claim the whole 16-event family has production coverage.
- Runtime catalog producer labels for `KB_ANALYSIS_COMPLETED`, `KB_COGNITION_SIGNAL_EMITTED`, `KB_MEMORY_APPROVED` and `PC_CHANGE_PROPOSED` are stale relative to current producer implementations (respectively `kb_pc_analysis.rs`, `kb_pc_analysis.rs`, `kb_service/memory.rs`, and `pc/proposal.rs` plus the decision stub). Update catalog metadata during a future implementation PR.

### 20.2 Concrete payload schema drift: task_ref omitted from wire contracts

The runtime consumers call `task_id_of(event)`, which requires `payload.task_ref.target_id`, for at least these result events:

- `kb.analysis.completed` → `KbAnalysisCompletedHandler`
- `pc.analysis.completed` → `PcAnalysisCompletedHandler`
- `pc.change_proposed` → `PcChangeProposedHandler`
- `projc.change_proposed` → `ProjChangeProposedHandler`
- `pc.conflict.detected` → `PcConflictDetectedHandler`

Current producers inspected include `kb_pc_analysis.rs`, `pc/proposal.rs` and `projc/proposal.rs`, which do include `task_ref` in those payloads. However, the corresponding `kb-pc-contracts::events::CATALOG` field declarations omit `task_ref` for those result event contracts. The consumer requirement is therefore real but not fully represented in the declared wire schema. This is a contract defect to fix additively before relying on schema-generated clients or external consumers.

The `OutboxAppend` port accepts arbitrary event type/payload and `PgOutboxAppend` only performs the transactional insert plus tenant/idempotency-key deduplication. It does not validate the declared payload field set or check `event_is_enabled`. Producers must apply the runtime event gate; DomainRef validation is explicitly called by selected producers (e.g. KB Memory/Document), not enforced uniformly by the generic append adapter. The event contract catalog is therefore partly documentation/test authority, not a universal runtime schema validator.

### 20.3 Versioning and test implications

- All 16 cross-service contracts currently declare `event_version=1`; runtime `EventSpec` also declares 1. `OutboxEvent` has no version field; `integration.outbox_event.schema_version` defaults to 1 and the generic append adapter relies on that DB default. This is consistent for the current all-v1 catalog but must be made explicit before a v2 event is introduced.
- Existing contract tests assert catalog count/version/name syntax and DomainRef validation. Intake integration tests exercise event-family flow, but the inspected tests do not prove all producer payloads exactly satisfy each declared field schema or that every consumer-required field is declared.
- Outbox is at-least-once with transactionally appended rows and tenant-scoped idempotency; handler code must remain idempotent. The KB Memory consumer currently deduplicates notification by memory identity rather than memory revision identity, a previously recorded behavior gap; do not copy that pattern for WorkPackage event consumers.

### 20.4 WorkPackage event design gate

Before introducing WorkPackage events, define one contract source of truth that captures required producer and consumer fields (including consumer-only routing refs), validate the payload at the producer boundary, explicitly write the event version, and test: producer payload contract, consumer required-field contract, duplicate delivery, retry/replay, unknown version, and same-transaction rollback. Event names must not be enabled until real producer and consumer implementations both exist. This does not change the confirmed Domain Model V1.0 baseline; it adds an implementation quality gate.


## 21. Companion persistence and migration specification — Approved design baseline

The Owner-confirmed Domain Model V1.0 rules in §17 have been translated into a technical persistence proposal:

- [DEV-PLAN-002 — WorkPackage Persistence and Migration Specification V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md).

DEV-PLAN-002 specifies the proposed WorkPackage aggregate/revision model, typed relations, responsibility history, Task Primary WorkPackage enforcement, Milestone acceptance revisions/evidence, additive migration stages, backfill, rollout gates, rollback and test requirements.

**Status and authority:** The Project Owner approved DEV-PLAN-002 V1.1 as the WorkPackage persistence and migration implementation design baseline on 2026-12-08, following the independent review in [DEV-REVIEW-001](../reviews/DEV-REVIEW-001-workpackage-persistence-spec-2026-12-08.md). This approval does not amend or weaken §17, authorize schema/code/API/MCP/UI/Outbox changes, activate an implementation Task, or authorize production migration. The next stage is executable DDL/FK and exact-head compatibility review. A separately scoped implementation Task must be created and explicitly activated before implementation. If technical review finds a conflict with §17, return an explicit decision request; do not silently alter the confirmed domain rules.


## 22. Owner approval of DEV-PLAN-002 V1.1 — 2026-12-08

The Project Owner explicitly approved [DEV-PLAN-002 V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md) as the implementation design baseline. This records approval of the persistence/migration design, not permission to implement or deploy it. The existing Domain Model V1.0 decisions in §17 remain the business authority. No AI-PM implementation Task is activated by this approval.


## 23. Owner clarification — exactly one current Accountable Owner (2026-12-08)

**Status: CONFIRMED BY PROJECT OWNER.**

The Project Owner explicitly selected option **A** in the WorkPackage executable-DDL review on 2026-12-08:

> Every persisted Requirement and WorkPackage must have exactly one current Accountable Owner from object creation. An ownerless persisted Requirement or WorkPackage is not permitted.

This clarifies and strengthens the cardinality sentence in §17.1 item 3:

- “At most one” remains the upper-bound rule, enforced by a partial unique constraint/index over the current Accountable Owner assignment.
- “At least one” is also mandatory, enforced by a deferred database existence check over the parent aggregate and responsibility-assignment mutations.
- Object creation and creation of its initial Accountable Owner assignment must commit in the same transaction. A transaction may create the aggregate and its initial responsibility row in either order, but it must not commit an ownerless aggregate.
- Replacing an Owner must close the previous current assignment and insert the replacement in one transaction. The transaction must not expose an ownerless committed intermediate state.
- The current Accountable Owner must be an active `core.principal` with `kind = 'human'`. A principal cannot be deactivated or converted to a non-human kind while it remains a current Accountable Owner; replacement must occur atomically first.
- Contributor and Domain Reviewer assignments remain multi-valued and do not satisfy the Accountable Owner invariant.
- Project Owner/Lead, object creator, Task Assignee, Approver Grant holder and revision confirmer must not be inferred as the Accountable Owner.

This clarification resolves the cardinality conflict identified by DEV-REVIEW-002 F-01. It does not authorize source/schema/migration/API/MCP/UI/Outbox implementation, production migration, PR merge, deployment or release. The exact deferred-trigger and transaction design remains subject to executable DDL review and implementation tests.

## 24. Owner decision — WorkPackage outcome reopening semantics (2026-12-08)

**Status: CONFIRMED BY PROJECT OWNER.**

The Project Owner approved the proposed default rule for `outcome_achieved`:

1. `outcome_achieved` means the required outcomes for the current immutable WorkPackage Revision have been achieved with qualifying evidence.
2. The status cannot be directly changed back to `in_progress` or another active state.
3. Resuming work requires an explicit, authorized Reopen operation with a mandatory reason and an audit record. The operation must preserve the prior achieved outcome, its exact WorkPackage Revision pin and its evidence history.
4. If evidence is later found invalid or withdrawn, append an evidence invalidation/retraction record with provenance and reason. Do not delete or rewrite the historical evidence or silently erase the achieved outcome. Reopening is an explicit subsequent operation.
5. If the WorkPackage scope or expected result changes, create a new immutable WorkPackage Revision. Never edit the Revision that previously achieved the outcome; the new Revision has its own outcome criteria and evidence evaluation.
6. Reopen does not itself assert that the prior outcome was false; it records that work is explicitly resumed under the stated reason. The read model must show the previous achieved outcome and the later reopen as separate history.

This decision closes the business-semantics question for reopening an achieved WorkPackage. It does not yet define the complete lifecycle transition graph, exact evidence invalidation schema, permission grant names, or cancellation/supersession preconditions. Those remain technical contract gates. It does not approve DEV-PLAN-005, executable DDL, source changes, migrations, API/MCP/UI/Outbox changes, or implementation.


## 25. Owner decision — broad project-member authorization for responsibility changes (2026-12-08)

**Status: CONFIRMED BY PROJECT OWNER.**

The Project Owner clarified that Idevance targets small teams whose members share substantial product and project context, including through offline communication. Permission design must therefore favor low-friction collaboration and must not impose enterprise-style role/grant administration for ordinary project work.

For Requirement and WorkPackage Accountable Owner assignment:

1. Any active human member of the same project may create or replace the Accountable Owner assignment. Project membership is the authorization boundary; no dedicated Owner-management grant is required.
2. The current Accountable Owner does not have an exclusive veto or approval right over replacement. A separate project-lead/manager approval is not required.
3. No additional approval workflow or mandatory reason field is required for this ordinary responsibility change. The system still records actor, time, target aggregate, previous Owner and new Owner in the audit/history record; a reason may be supplied but is optional.
4. The assignment replacement remains atomic and revision/concurrency guarded. The exactly-one-current-active-human Owner invariant in §23 is unchanged.
5. Only an active human project member qualifies under this rule. Tenant/project isolation and membership validity are still enforced. This rule does not grant project access to non-members or turn an AI agent/service principal into a human Owner.

General authorization design principle: default to broad permissions for active project members for ordinary collaborative project operations; introduce extra grants, approval steps or role complexity only where a specific protected business boundary or explicit safety requirement justifies it. Existing hard gates for protected Milestone acceptance and other explicitly protected approvals are not silently removed by this decision; any broader change to those gates requires a separate explicit decision.

This decision resolves the Owner replacement authorization question in DEV-PLAN-005 §7. It does not authorize source/schema/migration/API/MCP/UI/Outbox implementation or deployment.

## 26. Owner decision — low-friction project-member collaboration authorization (2026-12-08)

**Status: CONFIRMED BY PROJECT OWNER.**

The Project Owner confirmed that Idevance is intended for small, highly collaborative teams. Members share substantial product and project context, including through offline communication. Ordinary project work must therefore be broadly accessible without enterprise-style role matrices, per-object ACLs, dedicated grants or routine permission requests.

For ordinary operations within a Project:

1. Any active human Project Member has broad read/write access to ordinary project-scoped business objects and workflows, including creating/editing Requirements, WorkPackages and Tasks; managing ordinary relationships and responsibility assignments; recording evidence; and preparing/revising drafts.
2. Project membership is the default authorization boundary. Owner, Contributor, Domain Reviewer and Task Assignee are accountability/participation labels, not access-control tiers. They do not restrict the ordinary rights of other active Project Members.
3. No per-object ACL, Owner-only edit restriction, Contributor-only read restriction, reviewer-specific grant, dedicated Owner-management grant or routine permission-request workflow should be introduced absent a concrete security or protected-business requirement.
4. AI Agents performing ordinary project operations act through the sponsoring active human Project Member's project-scoped authorization context. The Agent cannot exceed that member's tenant/project scope. Audit attribution preserves both Agent identity and sponsoring human identity. Agents cannot be assigned as human Accountable Owners or perform human-only protected approvals.
5. Tenant isolation, active project membership, principal validity, auditability and source-domain visibility remain mandatory. Membership in one Project does not imply access to another Project or to independently governed Product/KB scopes.
6. Additional approval gates are reserved for a short, explicit list of protected business boundaries, including formal Milestone baseline approval and Milestone acceptance, plus separately designated irreversible/security-sensitive operations. Ordinary CRUD and collaboration must not inherit these gates by default.

This decision establishes the authorization design principle and ordinary project-member rights. It does not by itself remove the existing protected Milestone approval/acceptance path, decide the exact eligible approver set for those protected operations, or authorize source/schema/API/MCP/UI implementation or deployment.

## 27. Owner decision — low-friction Milestone approval, acceptance and reopening (2026-12-08)

**Status: CONFIRMED BY PROJECT OWNER.**

The Owner confirms that Milestone governance must follow the same small-team, low-friction collaboration model as ordinary project work, while retaining a clear human confirmation record for formal acceptance.

For Milestone acceptance governance:

1. **Acceptance baseline approval:** any active human Project Member may approve a proposed, immutable Milestone acceptance baseline. One human approval is sufficient; no special approver role, separate grant, second approver or quorum is required.
2. **Formal Milestone acceptance:** any active human Project Member may confirm that the Milestone's current approved baseline has been met, provided the required evidence checks pass. One human confirmation is sufficient.
3. **Milestone reopening:** any active human Project Member may reopen an accepted Milestone. A reason is mandatory and must be recorded with actor, timestamp and the prior acceptance reference. No second approver or dedicated reopen permission is required.
4. **Reacceptance:** after reopening, any active human Project Member may perform a new formal acceptance when the current approved baseline and evidence checks pass. Each acceptance is a new immutable acceptance record with a new sequence number and approval/operation identity.
5. **History:** previous baseline approvals, acceptance records, evidence snapshots and reopen events remain immutable and visible. Reopening does not erase or retroactively invalidate a prior acceptance.
6. **AI boundary:** AI Agents may prepare baseline proposals, evidence summaries and recommendations, but cannot impersonate a human Project Member or perform the human confirmation for baseline approval, formal acceptance or reopening.
7. **Authorization simplicity:** project membership is sufficient. Do not introduce dedicated approver/reopener grants, role tiers, dual-control workflows or routine permission requests for these operations.

The protected approval transport may continue to provide a trusted, auditable operation identity and idempotency. That transport must not be confused with a separate authorization role hierarchy: the eligible human set is any active human Project Member.

This decision confirms the business authorization and cardinality rule. It does not authorize source/schema/API/MCP/UI implementation, database migration, production operation or deployment.

## 28. Owner decision — approve WorkPackage Application Service Contract V0.5 (2026-12-08)

**Status: CONFIRMED BY PROJECT OWNER.**

The Owner approves [DEV-PLAN-005 V0.5 — WorkPackage Application Service Contract](../plans/DEV-PLAN-005-workpackage-application-service-contract-v0.5.md) as the application-service design baseline, taking account of DEV-REVIEW-006 and DEV-REVIEW-007.

This approval confirms the service boundaries and transactional rules in V0.5, including low-friction active-human Project Member authorization, Agent sponsor attribution, evidence adapter outcomes, deterministic outcome evaluation, and atomic/idempotent protected Milestone operations.

This approval, as recorded at the time in §28, did **not** approve executable DDL, DEV-PLAN-004, additional physical tables beyond the then-current logical baseline, AI-PM source implementation, migration execution, implementation Task creation/activation, production operation, merge, release or deployment. The subsequent Owner decision in §29 explicitly approves the 14→18 logical inventory expansion and DEV-PLAN-006 V0.2 physical-model direction. The non-authorization of executable DDL, source implementation, migration and deployment remains unchanged.

## 29. Owner decision — approve WorkPackage Evidence / Outcome physical model V0.2 (2026-12-08)

**Status: CONFIRMED BY PROJECT OWNER.**

The Owner approves [DEV-PLAN-006 V0.2 — WorkPackage Evidence and Outcome Physical Model](../plans/DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.2.md), including the proposed expansion of the WorkPackage logical persistence inventory from **14 to 18 tables**.

The approval includes:
1. Append-only `work_package_evidence_invalidation` records, preserving the original evidence row and all historical evaluation snapshots.
2. Immutable `work_package_outcome_evaluation`, `work_package_outcome_evaluation_criterion` and `work_package_outcome_evaluation_evidence` records.
3. Typed opaque external source identity using `evidence_domain`, `evidence_type`, `source_object_key` and `source_revision_key`, with source hash/authority/adapter provenance as applicable; no UUID-only generic polymorphic evidence target.
4. Typed criterion verification projections pinned to the Git-authoritative WorkPackage Revision.
5. Two-phase evaluation: source-adapter validation receipts are obtained outside PostgreSQL transactions; the local transaction performs revision checks, shared WorkPackage→evidence locking, invalidation serialization, immutable evaluation persistence, lifecycle transition and audit atomically.
6. Separate Milestone acceptance evidence snapshots using the same typed opaque source identity envelope, without reusing WorkPackage evaluation tables or Task review verdict tables.

This decision approves the **logical inventory expansion and physical-model direction only**. It does not approve executable DDL freeze, migration numbering, AI-PM source implementation, implementation Task creation/activation, live database operations, production migration, merge, release or deployment. DEV-PLAN-004 must be updated and independently reviewed before any implementation authorization is considered.

## 30. Owner decision — require at least one required WorkPackage outcome criterion (2026-12-09)

**Status: CONFIRMED BY PROJECT OWNER.**

The Owner approves the rule that every immutable WorkPackage Revision must define **at least one required Outcome Criterion**.

1. A WorkPackage Revision with zero required Outcome Criteria is invalid and must not be eligible for outcome evaluation or transition to `outcome_achieved`.
2. An evaluation must cover every criterion defined by the exact pinned WorkPackage Revision. Every required criterion must pass; optional criteria may be recorded as passed, failed or not applicable according to their verification contract, but cannot compensate for a failed required criterion.
3. An empty required-criterion set must never be interpreted as a successful/vacuously passed evaluation.
4. The invariant applies independently to each immutable WorkPackage Revision. A new Revision must itself contain at least one required criterion; criteria from an earlier Revision cannot satisfy it.
5. Enforce this at the authoritative Git/Markdown revision validation boundary and again in the database evaluation/transition guard. A deferred database constraint/trigger must reject persistence of a WorkPackage Revision whose final criterion set contains no `required = true` row, including concurrent or direct-SQL write paths. Application pre-checks alone are insufficient.
6. The rule does not require every criterion to be required; optional criteria remain supported.

This decision closes the semantic ambiguity identified in DEV-PLAN-004 V0.4 §9.11 and DEV-REVIEW-012. It approves the business invariant only. Exact PostgreSQL trigger/function SQL, executable DDL freeze, migration numbering, source implementation, implementation Task creation/activation, database operations, merge, release and deployment remain separately gated and are not authorized by this decision.


## 31. Owner decision — require at least one required Milestone acceptance criterion (2026-12-09)

**Status: CONFIRMED BY PROJECT OWNER.**

The Owner confirms that every formal Milestone Acceptance Revision must define **at least one criterion with `required = true`**.

1. A Milestone Acceptance Revision with zero required criteria is invalid and must not be approved as a formal acceptance baseline.
2. A formal Milestone Acceptance must be evaluated against the exact approved baseline. Every required criterion must have valid evidence attached to that Acceptance; optional criteria may also be recorded but cannot compensate for a missing required criterion or missing required evidence.
3. An empty required-criterion set must never be interpreted as a successful or vacuously satisfied acceptance contract.
4. The rule applies independently to each Milestone Acceptance Revision. Criteria from an earlier, superseded or different baseline cannot satisfy the current baseline.
5. Enforce the rule at the authoritative Markdown/Git baseline validation boundary and again in the database baseline-approval and deferred acceptance guards. The database must reject approval/acceptance of a baseline whose final criterion set contains no `required = true` row, including concurrent or direct-SQL write paths. Application pre-checks alone are insufficient.
6. Optional criteria remain supported. This rule does not require every criterion to be required.

This is a separate Milestone business invariant. It does not retroactively broaden DEV-DECISION-003 §30, which governs immutable WorkPackage Revisions only. This decision confirms business semantics; exact PostgreSQL trigger/function SQL, executable DDL freeze, migration numbering, source implementation, implementation Task creation/activation, database operations, merge, release and deployment remain separately gated and are not authorized by this decision.
## 32. Owner decision — Requirement as the persistent need; no standalone Baseline or Intent aggregate (2026-12-14)

**Status: CONFIRMED BY PROJECT OWNER.**

This decision clarifies and supersedes any earlier wording in this document or companion WorkPackage designs that could be read as requiring a separate business-domain Baseline object.

### 32.1 No standalone Baseline domain object

1. Do not introduce a generic Baseline aggregate/entity to represent the project's requirements or the result of an Idevance discussion.
2. A **Requirement** is the persistent domain object for a business/product need that should be retained. Its immutable, confirmed **Requirement Revision** is the authoritative version of that need at the time of confirmation.
3. The project's overall normative state is represented by its applicable Requirements and other authoritative decisions/specifications (for example ADRs), not by one newly introduced global Baseline object.
4. The words *baseline* or *baseline version* may still be used as document-governance, source-commit, design-approval or comparison terminology. They do not imply a new business-domain aggregate.
5. A WorkPackage Revision remains a version of that WorkPackage's delivery scope/outcome definition. A Milestone Acceptance Revision remains a versioned acceptance definition for that Milestone. Neither is a generic Baseline object, and both retain their existing revision/history semantics.

### 32.2 Discussion, persistence and delivery are separate

1. Idevance and the Owner may discuss, clarify and refine an idea before it becomes a confirmed Requirement.
2. When the clarified need should be retained as a durable business/product condition, persist it as a Requirement with its revision and confirmation state. Do not create a separate persistent Intent aggregate for this flow.
3. Persisting a Requirement does **not** mean it is scheduled, authorized for implementation, or required to have a WorkPackage.
4. A Requirement may remain persisted indefinitely without a WorkPackage or Tasks. When the Owner later decides that delivery work should be organized, Idevance may create or associate the necessary WorkPackage(s) using the applicable confirmed Requirement Revision.
5. A WorkPackage is an outcome-oriented delivery aggregate, not an automatic child created for every Requirement. One Requirement may be realized by multiple WorkPackages; a WorkPackage may address multiple Requirements.
6. A Milestone is optional and is created/associated only when a meaningful checkpoint or acceptance boundary is needed. A Requirement or WorkPackage does not automatically produce a Milestone. Reuse the existing Milestone domain and lifecycle; this decision does not call for a Milestone redesign.
7. Tasks are execution contracts created through delivery planning when work is ready to be scheduled and assigned. A persisted Requirement alone does not create or schedule Tasks.

### 32.3 Requirement Revision lifecycle and historical execution basis

1. Requirement evolution is versioned, not cumulative-only. A later revision may add, modify, remove, deprecate, merge or split previously expressed requirement content. Historical revisions remain available for traceability.
2. A rejected or withdrawn candidate revision does not replace the current confirmed Requirement Revision. Withdrawal or reversal of previously confirmed content is represented by a subsequent confirmed revision; history is not rewritten.
3. A WorkPackage-to-Requirement realization records the exact confirmed Requirement Revision on which that delivery plan was based. Existing Tasks and evidence retain their own pinned execution basis.
4. A new or changed Requirement Revision must not silently retarget an existing WorkPackage relation or rewrite an in-flight/completed Task's historical basis.
5. On a confirmed Requirement Revision change, Idevance performs bounded impact analysis and decides which affected WorkPackages, Tasks, Milestones and evidence remain applicable. Depending on the result, work may continue, be revised, paused pending a prerequisite, revalidated, closed, deprecated or superseded. This is an explicit planning decision, not an automatic cascade.
6. A WorkPackage may evolve through its own revisions. Alternatively, it may be ended and a new WorkPackage created. Prior outcomes and evidence remain historical; reuse by a new WorkPackage requires an explicit applicability/revalidation decision.

### 32.4 Relationship to earlier terminology and authorization

- Earlier references to a Requirement "baseline" in §§2, 5, 10, 13 and companion plans mean the exact confirmed Requirement Revision, not a separate Baseline entity.
- References to WorkPackage/Milestone acceptance baselines mean their respective versioned content/acceptance definitions and remain valid where that precise meaning applies.
- "Domain Model V1.0 baseline", "design baseline", "implementation baseline" and source baseline remain document/decision/evidence version labels, not business-domain entities.
- This decision changes domain terminology and planning semantics only. It does not authorize schema, migration, source, API, MCP, UI, event, PR, deployment or release work. Existing implementation authorization gates remain in force.
