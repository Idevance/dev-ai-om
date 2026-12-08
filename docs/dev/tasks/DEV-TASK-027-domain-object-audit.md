# DEV-TASK-027 — AI-PM Domain Object Inventory and Cross-Repository Sharing Audit

- Task ID: `DEV-TASK-027`
- Goal: [DEV-GOAL-001 — 持续开发与完善 AI-PM](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Milestone: [M0 — Evidence baseline and governance control](../milestones/DEV-GOAL-001-milestones.md#m0--evidence-baseline-and-governance-control) — contributing Task; M0 remains Proposed and is not activated by this Task
- WorkPackage: **Not created** — this is one cohesive audit Task with no separate outcome-oriented work aggregate to coordinate. This does not imply that WorkPackages cannot organize Tasks; see DEV-DECISION-003.
- Type: `DISCOVERY + ANALYSIS + DOCUMENTATION`
- Status: **In progress**
- Owner: AI-PM architecture / domain governance
- Created: 2026-12-08
- Source baselines:
  - `Idevance/ai-pm` `master` @ `3354921c992171343e7c285043942ee856327588`
  - `Idevance/sem` `main` @ `4c4bce7038d1d67b49fdea13e74bf94ce85810a9`
  - `Idevance/artifact-service` `main` @ `7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`

## Objective

Inventory the Domain Objects already implemented in AI-PM and assess whether any types or mechanisms should be shared across AI-PM, SEM and Artifact. Prevent duplicate domain models and premature creation of a generic Domain SDK.

## Scope

1. Inventory AI-PM domain-bearing layers: `pm-domain`, `pm-application`, `kb-pc-contracts`, `pm-ai`, `pm-infrastructure`, API/MCP adapters and database migrations.
2. Classify objects as Entity/Aggregate, Value Object, State Machine, Cross-Service Contract, Application DTO/Read Model, Persistence Adapter or Derived Projection.
3. Trace domain ownership, lifecycle, revision/version, human approval authority, tenant/project scope and content authority.
4. Compare relevant models in SEM and Artifact.
5. Recommend what remains private, what may be shared as a technical mechanism, and what could become a versioned public contract.
6. Record evidence gaps and follow-up audit work.

## Non-goals

- No business-code, schema or migration changes in AI-PM, SEM or Artifact.
- No SDK renaming, relocation, publication or dependency changes.
- No new generic `idevance-domain-sdk` crate.
- No merging of PC and ProjC domains or their object taxonomies, lifecycle, dictionaries, approval authority or content authority.
- No claim that inspected tests passed; this is a source/document audit unless a named CI/runtime result is separately recorded.

## Cognition context loaded

- `docs/cognition/README.md`
- `docs/cognition/loading-policy.md`
- `docs/cognition/kb.md`
- `docs/cognition/project-cognition.md`
- `docs/cognition/product-cognition.md`
- `docs/cognition/authoring-standard.md`
- `docs/governance/feature-development-workflow.md`

The cognition documents were consulted as existing architecture context. Their cited AI-PM source baseline is `c966f7ca...`, older than the current audit baseline; this audit records that staleness rather than silently treating the older SHA as current.

## Deliverables

- [AI-PM / SEM / Artifact Domain Object Inventory](../../capabilities/audits/IDEVANCE-DOMAIN-OBJECT-INVENTORY-2026-12-08.md)
- [Cross-Repository Domain Sharing Analysis](../../capabilities/audits/IDEVANCE-DOMAIN-OBJECT-SHARING-ANALYSIS-2026-12-08.md)

## Dogfooding objective — validate the development-management method

This Task is also a controlled trial of the dev-ai-om operating model. The work must use the existing Goal / Milestone / Task semantics rather than inventing a parallel hierarchy.

Record at closeout:
- Traceability: Goal → M0 → Task → evidence/report → independent review → human acceptance.
- Context loading: exact cognition documents and source revisions actually consulted; stale or missing context disclosed.
- Planning quality: whether scope, non-goals, authorization, dependencies, risks and acceptance criteria were sufficient to proceed without repeated owner intervention.
- Semantic precision: whether dev-ai-om Goal Milestone, AI-PM project Milestone, WorkPackage aggregate and WorkObjectEntry registry were kept distinct.
- Execution quality: source evidence coverage, cross-repository consistency, change-scope compliance and reproducibility.
- Governance quality: whether human decision points were raised only where necessary and no approval was inferred.
- Overhead: unnecessary records, duplicated documentation, manual coordination and avoidable tool calls.
- Gaps: workflow steps that required unsupported runtime behavior and were therefore simulated manually.

Do not create a WorkPackage merely to complete a diagram. Create one when there is a distinct delivery outcome requiring ongoing coordination across Tasks, human inputs, dependencies, risks and evidence.

## Acceptance criteria

- [x] Current default-branch SHAs recorded for all three repositories.
- [x] AI-PM domain-bearing crates and major application domains inventoried at module level.
- [x] Existing KB / PC / ProjC authority boundaries and key lifecycle rules inspected.
- [x] SEM and Artifact domain ownership boundaries and representative model types inspected.
- [x] Preliminary sharing recommendations and explicit no-go boundaries documented.
- [x] Enumerate and statically inspect all 62 migration files (0001–0062); record newly introduced schemas and major domain table families.
- [ ] Complete per-table/column/CHECK/trigger/FK to Rust type, write-path, lifecycle and authority reconciliation.
- [ ] Complete public API / SDK DTO and event-contract duplication analysis (module-level REST/MCP/contract surfaces and representative SDK exports inspected; full schema compatibility comparison remains open).
- [x] Validate PR diff scope: all changed files are development/audit Markdown in dev-ai-om only.
- [x] Check all relative Markdown links in the seven changed documents against the branch tree; no broken relative targets found.
- [ ] Independent review of the inventory and sharing recommendations.
- [ ] Final extraction/no-extraction decision package.
- [ ] Dogfooding closeout records method effectiveness, friction, governance gaps and concrete improvements to dev-ai-om.

## Allowed actions

Read repository trees, source files, migrations, architecture documents, tests, current default-branch metadata and relevant PR/CI metadata. Write audit documentation and task records in `dev-ai-om` only.

## Forbidden actions

Do not modify implementation repositories, create or change domain crates, change SDK dependencies, publish packages, change APIs/wire formats, alter database schemas, or merge PRs as part of this task.

## Initial findings

- AI-PM already has a dedicated `pm-domain` crate, a cross-service `kb-pc-contracts` crate, and extensive domain/application models in `pm-application`.
- PC and ProjC deliberately own separate business objects and governance authority even though their technical lifecycle mechanisms are structurally similar.
- SEM owns Runner/computer/session-side identity and execution protocol concepts; Platform business entities remain outside SEM.
- Artifact owns artifact/job/version/reference lifecycle concepts and intentionally does not interpret AI-PM business-owner semantics.
- A generic cross-repository business Domain SDK is not justified by the evidence so far.

## Method trial — initial operating decisions

- Goal: DEV-GOAL-001 (already Active under human initiation).
- Milestone: M0 (Proposed; this Task contributes evidence but does not activate the Milestone).
- WorkPackage: none for this audit; one cohesive Task does not require a separate outcome aggregate. The existing AI-PM `core.work_item` registry (WorkObjectEntry) and `delivery.milestone` remain distinct from the proposed product WorkPackage aggregate and dev-ai-om Goal Milestone.
- Task: DEV-TASK-027 (In progress; authorized discovery/analysis/documentation only).
- Execution mode: AI Planner / AI Project Manager responsibilities are simulated in this conversation; no claim of AI-PM runtime orchestration.
- Review: independent review is a separate acceptance step; the authoring agent's self-check is not independent review.
- Human gate: final acceptance and any future architecture/extraction decision remain with the Goal Owner.

## Status discipline

This task is an active audit, not implementation authorization. The first inventory and sharing analysis are written as preliminary evidence-backed findings. Remaining schema reconciliation and independent review must be completed before treating the audit as closed.


## Additional scope — AI-native Requirement / WorkPackage / Milestone model (2026-12-08)

Owner-confirmed product principles are recorded in [DEV-DECISION-003](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md). This is a domain-model reassessment, not implementation authorization.

Audit the following before recommending schema/API changes:

- Distinguish the product WorkPackage aggregate (outcome-oriented, AI-maintained work graph) from the existing `core.work_item` registry/activity entry, conceptually named WorkObjectEntry.
- Trace `delivery.milestone` table constraints, state transitions, commands/write paths, permission checks, audit, Task linkage and all consumers.
- Verify Requirement Owner representation separately from creator, Project Owner/Lead, Approver, Contributor and Task assignee across schema, application, REST/MCP, UI and authorization.
- Assess Requirement-to-WorkPackage, WorkPackage-to-WorkPackage, WorkPackage-to-Milestone and Task-to-Milestone relationship semantics, cardinality, direction, cycle/integrity rules and lifecycle effects.
- Assess evidence-based WorkPackage progress and Milestone acceptance; do not assume completed Task count or manually maintained percentage is authoritative.
- Recommend compatibility and migration strategy, including whether current registry remains, is conceptually renamed, is extended, or a distinct WorkPackage aggregate is introduced.

Acceptance additions:

- [ ] Requirement Owner and confirmation authority are distinguished with complete source evidence.
- [ ] Milestone schema/state/write-path/consumer trace is complete.
- [x] Existing WorkObjectEntry registry and proposed WorkPackage aggregate are explicitly reconciled at the conceptual/implementation-boundary level; detailed schema/API design remains open.
- [ ] Relationship vocabulary/cardinality and progress/acceptance derivation are recommended with evidence.
- [x] DEV-DECISION-003 is updated with source-backed findings and explicit unresolved decisions; this does not authorize implementation.


### Naming clarification — WorkPackage / WorkObjectEntry

The owner approved the terminology direction for audit purposes:

- WorkPackage: the new outcome-oriented delivery aggregate.
- WorkObjectEntry: conceptual name for the existing `core.work_item` registry/activity entry.
- Keep physical `core.work_item` schema and PA-05 behavior unchanged pending explicit implementation/migration authorization.
- Audit whether a WorkPackage can be represented by a WorkObjectEntry reference without duplicating state or lifecycle.

## Targeted audit progress — WorkPackage / WorkObjectEntry / Requirement / Milestone

Inspected current `Idevance/ai-pm` `master` HEAD: `3354921c992171343e7c285043942ee856327588` (verified via GitHub default-branch commit listing on 2026-12-08).

- [x] PA-05 registry DDL, target allowlist, relation vocabulary, Activity/read-state separation and Rust registration/status mapping inspected.
- [x] Milestone base DDL, Task FK/cardinality, UI read contract, SignAcceptance command and executor transaction/row-lock/revision/audit path inspected.
- [x] Requirement base row, RequirementEntry/CreateRequirementRequest, confirmation record, acceptance criteria and Lead/Approver governance path inspected.
- [ ] Exhaustive all-consumer trace across REST/MCP/UI, migrations/triggers and tests remains open.
- [ ] Exhaustive external Requirement ownership relation search remains open; no owner field found in inspected core schema/application paths.
- [ ] Final relationship integrity rules, cycle prevention and revision pinning need a dedicated design recommendation.
- [ ] Public API/MCP/event contract impact and open PR sweep remain open.

Current evidence supports a separate WorkPackage aggregate and a non-owning WorkObjectEntry registry/projection. This is a recommendation only; no AI-PM implementation or migration is authorized.
### Open PR impact sweep

- [x] Enumerate open PRs in AI-PM, SEM and Artifact Service.
- [x] Inspect directly relevant AI-PM proposals #23 (PDO-01), #29 (external Agent orchestration), #36 (Product Function) and #48 (trusted-human/MCP permissions) at diff level.
- [ ] Full branch-vs-master source reconciliation for the relevant PRs remains open and must be repeated before implementation.
- [ ] Update Product Function PR #36 terminology to WorkObjectEntry before its merge, or explicitly record the owner decision in that PR.
### REST / MCP contract sweep

- [x] Inspect current REST route surfaces for Requirement, Milestone, WorkObjectEntry and Activity/Feed.
- [x] Inspect MCP tool registration and Task context read model for WorkPackage exposure.
- [ ] Full request/response DTO and event schema compatibility comparison remains open.
- [ ] Decide whether Task context needs a read-only WorkPackage summary; do not add MCP mutation authority without a separate permission decision.
### Relationship model audit — first-pass recommendation complete

- [x] Compare Task→Requirement revision pinning and identify the current PK deviation from S02 target.
- [x] Inspect Task dependency graph semantics, cycle prevention, project lock and conditional readiness.
- [x] Distinguish Task, Requirement and Milestone acceptance layers.
- [x] Define proposed WorkPackage↔Requirement / WorkPackage / Milestone / Task cardinalities and relationship semantics.
- [x] Record Requirement Owner search result and distinguish creator, confirmer, Project Owner/Lead and Approver.
- [ ] Exhaustive scan of all ownership/assignment tables, public DTOs and event schemas remains open.
- [ ] Human decision still needed on WorkPackage formal acceptance semantics, child package sharing policy and responsibility-table shape.
- [ ] No AI-PM implementation, schema migration, API change or PR merge is authorized by this recommendation.
### Serialized contract audit — first pass

- [x] Inspect ProjectCommand serialized shape and existing Task/Requirement/Milestone command variants.
- [x] Inspect TaskContextRow serialization and its SQL projection.
- [x] Inspect WorkObjectEntry REST detail DTO and legacy route compatibility boundary.
- [x] Identify Task→Requirement multiple pinned revision vs TaskContext latest-only projection mismatch.
- [ ] Enumerate every event producer/consumer and outbox payload schema before implementation.
- [ ] Contract tests and full consumer sweep remain open.
### Outbox/event catalog audit — first pass

- [x] Inspect OutboxAppend transaction and idempotency contract.
- [x] Inspect runtime event catalog and fail-closed behavior.
- [x] Verify Requirement event family is registered but not currently enabled/handled.
- [x] Verify no WorkPackage event family is currently registered.
- [ ] Trace all current producer/consumer handlers and event payload versions for complete cross-domain impact remains open.
### Recommended defaults recorded

- [x] Propose WorkPackage `outcome_achieved` separately from optional formal human `accepted` decision; Milestone remains the normal formal phase acceptance boundary.
- [x] Recommend DAG child-package sharing with deduplicated evidence aggregation.
- [x] Recommend typed Requirement / WorkPackage responsibility-assignment tables with one active accountable Owner and historical assignments.
- [x] Recommend one primary WorkPackage per delivery Task; legacy/administrative Tasks may remain unassigned.
- [x] Recommend Milestone-owned revisioned acceptance criteria/evidence while preserving human red-line sign-off.
- [ ] Owner confirmation of these defaults remains pending; they are design recommendations, not implementation authorization.