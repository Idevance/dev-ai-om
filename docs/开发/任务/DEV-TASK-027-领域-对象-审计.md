# DEV-TASK-027 — AI-PM Domain Object Inventory and Cross-Repository Sharing Audit

- Task ID: `DEV-TASK-027`
- Goal: [DEV-GOAL-001 — 持续开发与完善 AI-PM](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Milestone: [M0 — Evidence baseline and governance control](../milestones/DEV-GOAL-001-milestones.md#m0--evidence-baseline-and-governance-control) — contributing Task; M0 remains Proposed and is not activated by this Task
- WorkPackage: **Not created** — this is one cohesive audit Task with no separate outcome-oriented work aggregate to coordinate. This does not imply that WorkPackages cannot organize Tasks; see DEV-DECISION-003.
- Type: `DISCOVERY + ANALYSIS + DOCUMENTATION`
- Status: **In Progress**
- Authorization: **Authorized** — pinned read-only source audit; documentation writes in `dev-ai-om` only
- Last Updated: `2026-12-15`
- Execution Links: [WorkPackage plans DEV-PLAN-002–006](../plans/); [current source-writer/lock audit DEV-REVIEW-014](../reviews/DEV-REVIEW-014-workpackage-current-source-writer-and-lock-inventory-2026-12-09.md); exact source baselines are pinned below
- Owner: AI-PM architecture / domain governance
- Created: 2026-12-08
- Source baselines:
  - `Idevance/ai-pm` `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d` (refreshed exact source baseline for WorkPackage specification review)
  - `Idevance/sem` `main` @ `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` (refreshed 2026-12-09; protocol publication-preparation commit, Data Channel PR #28 remains separate)
  - `Idevance/artifact-service` `main` @ `c83aa1c99b35cfb5490125ad7a2e18524fee8b1c` (refreshed 2026-12-09; D-15 readiness reporting fix)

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
- [AI-PM PC / ProjC / KB Implementation Baseline](../../capabilities/audits/IDEVANCE-PC-PROJC-KB-IMPLEMENTATION-BASELINE-2026-12-09.md) — static baseline at ai-pm master `1e85c77d`; records implemented domains and target gaps without claiming E2E acceptance.
- [Requirement Owner and Milestone Consumer Audit](../../capabilities/audits/DEV-TASK-027-REQUIREMENT-MILESTONE-CONSUMER-AUDIT-2026-12-09.md) — pinned-baseline ownership and consumer trace.
- [API / Execution Contract Reconciliation](../../capabilities/audits/DEV-TASK-027-API-EXECUTION-CONTRACT-AUDIT-2026-12-14.md) — pinned to AI-PM `44bd2be6`; records Run Revision context bypass, RepoImport cancellation/idempotency mismatch, Analysis Run status-writer split, optional CAS tokens, Work Item projection gaps and Analysis Report linkage/revision decisions. Frontend parity for the inspected surfaces was subsequently verified by the independent review.
- [Outbox Producer / Wire Contract Refresh](../../capabilities/audits/DEV-TASK-027-OUTBOX-PRODUCER-WIRE-CONTRACT-REFRESH-2026-12-14.md) — revalidates all 16 KB/PC/ProjC events at AI-PM `44bd2be6`; reconciled with independent §43 review, including correction that the published-document handler performs WP-3 retrieval indexing and expanded validation/enablement/metadata findings.
- [DEV-REVIEW-015 §43 Outbox Wire Contract Independent Review Result](../reviews/DEV-REVIEW-015-dev-task-027-outbox-wire-contract-independent-review-result-2026-12-14.md) — independent source-level review; confirms the mismatch set and records the WP-3 handler correction. Not Task acceptance.
- [Work Item Status Projection Audit](../../capabilities/audits/DEV-TASK-027-WORK-ITEM-STATUS-PROJECTION-AUDIT-2026-12-14.md) — AI-PM `44bd2be6` source trace: Requirement/ADR lifecycle projections are missing; Task/Issue/Risk/Blocker paths are wired. No tests executed.
- [RepoImport / Analysis Lifecycle Audit](../../capabilities/audits/DEV-TASK-027-REPOIMPORT-ANALYSIS-LIFECYCLE-AUDIT-2026-12-14.md) — AI-PM `44bd2be6` source trace: mid-flight cancellation and cross-writer terminal-state races; initialization-operation release gaps; proposed-import/project-close interaction; Analysis Report gate-error swallowing and unwritten `cancelled` state. No tests executed.
- [TaskPlan Current-Baseline Revalidation](../../capabilities/audits/DEV-TASK-027-TASKPLAN-CURRENT-BASELINE-REVALIDATION-2026-12-14.md) — revalidates the TaskPlan baseline-gate bypass, partial dependency materialization and split approval transaction at AI-PM `44bd2be6`; also rechecks the 12-table migration PK/FK gap. Reconciled with completed independent §44 review (four findings PASS; test-coverage wording PARTIAL/corrected); no tests executed.
- [TEAM-COLLAB Migration 0063–0066 Delta Revalidation](../../capabilities/audits/DEV-TASK-027-TEAM-COLLAB-MIGRATION-DELTA-REVALIDATION-2026-12-14.md) — maps the four post-0062 migrations to current Team ownership, authorization/bootstrap paths and targeted test source; no tests or live DB queried.
- [Document Processing Lifecycle / Worker / KB Handoff Audit](../../capabilities/audits/DEV-TASK-027-DOCUMENT-PROCESSING-LIFECYCLE-AUDIT-2026-12-14.md) — AI-PM `44bd2be6` source trace of DocProc persistence, worker lease/terminalization, cancellation races, outbox delivery and KB draft provenance; independently reviewed in [DEV-REVIEW-015 §46 result](../reviews/DEV-REVIEW-015-dev-task-027-docproc-lifecycle-independent-review-result-2026-12-15.md): DP-LC-01/02/03 all CONFIRMED, each P2; runtime timing remains NOT VERIFIED; no tests executed.
- [Artifact Delegation Lifecycle Audit](../../capabilities/audits/DEV-TASK-027-ARTIFACT-DELEGATION-LIFECYCLE-AUDIT-2026-12-15.md) — AI-PM `44bd2be6` + artifact-service `c83aa1c9` source trace of the cross-service delegation contract: claims/signing/binding mechanics, production assembly, issuance-ledger and revocation lifecycle absence on both sides (DELG-01/02 P2), §3.0 gate status (DELG-03), byte-plane split (DELG-04), publish non-atomicity (DELG-05); registered for independent review as DEV-REVIEW-015 §50; no tests executed.
- [KB / PC / ProjC Schema-to-Rust Reconciliation — Slice 1](../../capabilities/audits/DEV-TASK-027-KB-PC-PROJC-SCHEMA-RUST-RECONCILIATION-SLICE-1-2026-12-15.md) — bounded source reconciliation at AI-PM `44bd2be6`; KB document confirmation and PC/ProjC formal authority paths traced; full column/constraint inventory remains open.
- [KB / PC / ProjC Schema-to-Rust Deep Audit (Phase 2)](../../capabilities/audits/DEV-TASK-027-KB-PC-PROJC-SCHEMA-TO-RUST-DEEP-AUDIT-2026-12-15.md) — completes Slice 1's three open items at the same fixed pin `44bd2be6` with per-table DDL↔Rust reconciliation across KB (7+2 tables), PC (18) and ProjC (18); independent §51 review completed (33/33 source blobs MATCH). Owner accepted SR-01/SR-02 P3 calibration, approved E-1–E-4 errata, and deferred all implementation; IR-C is held for joint design with SR-01/SR-02.
- [Frontend Callsite + Issue/Risk/Blocker Coverage — Slice 7](../../capabilities/audits/DEV-TASK-027-FRONTEND-CALLSITE-AND-ISSUE-RISK-BLOCKER-COVERAGE-SLICE-7-2026-12-15.md) — paired pins `44bd2be6` + frontend `26a0d913` (both equal to their remote HEADs at audit time); closes Slice 6 CF-03 (old Requirement exports proven zero-call dead exports, `approveRevision` targets the retired `/approve` route) and CF-09 (full-channel IRB consumer sweep); new findings FB-01 P2 (both routed risk sections filter `status === "open"` against the identified/mitigating/closed vocabulary — always render empty) and FB-02 P2 (Issue/Blocker zero frontend coverage; MCP zero IRB tools), plus FA-01/FA-02/FB-03..05 P3; static only, no tests executed.
- [Unified Frontend/Backend Contract Gap Matrix](../../capabilities/audits/DEV-TASK-027-UNIFIED-FRONTEND-BACKEND-CONTRACT-GAP-MATRIX-2026-12-15.md) — consolidates Slices 1–7 and the historical tranches into a fifteen-domain status matrix; updates CF-01..CF-10 states, preserves historical calibrations (IRBA-01 statically resolved at the current pin, §51 IR-A/SR narrowings), and separates resolved / persisting / NOT-VERIFIED items without re-copying the source reports.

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
- [x] Enumerate and fetch-verify all 62 active migration files at the pinned source baseline: 0001_baseline.sql (squashed historical baseline) + numbered migrations 0002–0062; record the exact file list in [DEV-TASK-027 Active Migration Inventory](../../capabilities/audits/DEV-TASK-027-ACTIVE-MIGRATION-INVENTORY-2026-12-09.md).
- [ ] Complete per-table/column/CHECK/trigger/FK to Rust type, write-path, lifecycle and authority reconciliation.
- [x] Independently adversarially review the DocProc lifecycle findings in DEV-REVIEW-015 §46; DP-LC-01/02/03 all CONFIRMED at source level, each P2; all nine pinned source blobs MATCH; runtime timing NOT VERIFIED and no tests/services/database were run.
- [x] Reconcile TEAM-COLLAB migrations 0063–0066 with the corresponding Rust authorization/bootstrap paths and targeted test source; runtime/deployed-role behavior remains unverified.
- [ ] Complete public API / SDK DTO and event-contract duplication analysis (module-level REST/MCP/contract surfaces and representative SDK exports inspected; full schema compatibility comparison remains open).
- [x] Validate PR diff scope: all changed files are development/audit Markdown in dev-ai-om only.
- [x] Check all relative Markdown links in the seven changed documents against the branch tree; no broken relative targets found.
- [x] Complete independent adversarial review of the TaskPlan current-baseline revalidation (§44); reconcile all four source findings and the test-coverage correction. Review is source-level only; runtime/live-catalog verification remains NOT VERIFIED.
- [ ] Independent review of the inventory and sharing recommendations.
- [ ] Final extraction/no-extraction decision package.
- [ ] Dogfooding closeout records method effectiveness, friction, governance gaps and concrete improvements to dev-ai-om.

## Allowed actions

Read repository trees, source files, migrations, architecture documents, tests, current default-branch metadata and relevant PR/CI metadata. Write audit documentation and task records in `dev-ai-om` only.

## Forbidden actions

Do not modify implementation repositories, create or change domain crates, change SDK dependencies, publish packages, change APIs/wire formats, or alter database schemas as part of this task. The documentation-only PR #27 merge is separately authorized by the Owner and does not authorize any implementation change.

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

Canonical lifecycle status: **In Progress**. Authorization: **Authorized** for the bounded read-only audit and `dev-ai-om` documentation scope only. This does not authorize implementation-repository changes.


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

- [x] Requirement Owner and confirmation authority are distinguished with complete source evidence; no first-class Requirement Owner exists at the pinned baseline.
- [x] Milestone schema/state/write-path/consumer trace is complete across REST list, Task association, ProjectCommand, executor, AI orchestration, MCP context and frontend DTOs.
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
- [x] Exhaustive migration/table/assignment scan completed; no Requirement Owner or typed responsibility assignment exists at the pinned baseline.
- [x] Bounded Requirement/Milestone consumer trace across REST, application, command executor, AI orchestration, MCP context and frontend DTOs recorded in [DEV-TASK-027 Requirement Owner and Milestone Consumer Audit](../../capabilities/audits/DEV-TASK-027-REQUIREMENT-MILESTONE-CONSUMER-AUDIT-2026-12-09.md).
- [ ] Final relationship integrity rules, cycle prevention and revision pinning need a dedicated design recommendation.
- [ ] Public API/MCP/event contract impact and open PR sweep remain open.

Current evidence supports a separate WorkPackage aggregate and a non-owning WorkObjectEntry registry/projection. This is a recommendation only; no AI-PM implementation or migration is authorized.
### Open PR impact sweep

- [x] Enumerate open PRs in AI-PM, SEM and Artifact Service.
- [x] Inspect directly relevant AI-PM proposals #23 (PDO-01), #29 (external Agent orchestration), #36 (Product Function) and #48 (trusted-human/MCP permissions) at diff level.
- [x] Compare relevant PR branch heads against current master and classify code/documentation scope; full semantic rebase/reconciliation remains open before implementation.
- [ ] Update Product Function PR #36 terminology to WorkObjectEntry before its merge, or explicitly record the owner decision in that PR.
### REST / MCP contract sweep

- [x] Inspect current REST route surfaces for Requirement, Milestone, WorkObjectEntry and Activity/Feed.
- [x] Inspect MCP tool registration and Task context read model for WorkPackage exposure.
- [ ] Full request/response DTO and event schema compatibility comparison remains open.
- [ ] Decide whether Task context needs a read-only WorkPackage/Requirement-responsibility summary; do not add MCP mutation authority without a separate permission decision.
### Relationship model audit — first-pass recommendation complete

- [x] Compare Task→Requirement revision pinning and identify the current PK deviation from S02 target.
- [x] Inspect Task dependency graph semantics, cycle prevention, project lock and conditional readiness.
- [x] Distinguish Task, Requirement and Milestone acceptance layers.
- [x] Define proposed WorkPackage↔Requirement / WorkPackage / Milestone / Task cardinalities and relationship semantics.
- [x] Record Requirement Owner search result and distinguish creator, confirmer, Project Owner/Lead and Approver.
- [x] Exhaustive Requirement ownership/assignment table scan and bounded public DTO trace completed; event schema and full request/response compatibility remain open.
- [ ] Human decision still needed on WorkPackage formal acceptance semantics, child package sharing policy and responsibility-table shape.
- [ ] No AI-PM implementation, schema migration, API change or PR merge is authorized by this recommendation.
### Serialized contract audit — first pass

- [x] Inspect ProjectCommand serialized shape and existing Task/Requirement/Milestone command variants.
- [x] Inspect TaskContextRow serialization and its SQL projection.
- [x] Inspect WorkObjectEntry REST detail DTO and legacy route compatibility boundary.
- [x] Identify Task→Requirement multiple pinned revision vs TaskContext latest-only projection mismatch.
- [x] Enumerate the runtime event catalog, all active handler registrations and producer families; field-by-field payload compatibility remains open.
- [ ] Contract tests and full consumer sweep remain open.
### Outbox/event catalog audit — first pass

- [x] Inspect OutboxAppend transaction and idempotency contract.
- [x] Inspect runtime event catalog and fail-closed behavior.
- [x] Verify Requirement event family is registered but not currently enabled/handled.
- [x] Verify no WorkPackage event family is currently registered.
- [x] Trace current producer families, runtime catalog and consumer handler registration; [ ] full payload/replay/integration contract audit remains open.
### Recommended defaults recorded

- [x] Propose WorkPackage `outcome_achieved` separately from optional formal human `accepted` decision; Milestone remains the normal formal phase acceptance boundary.
- [x] Recommend DAG child-package sharing with deduplicated evidence aggregation.
- [x] Recommend typed Requirement / WorkPackage responsibility-assignment tables with one active accountable Owner and historical assignments.
- [x] Recommend one primary WorkPackage per delivery Task; legacy/administrative Tasks may remain unassigned.
- [x] Recommend Milestone-owned revisioned acceptance criteria/evidence while preserving human red-line sign-off.
- [ ] Owner confirmation of these defaults remains pending; they are design recommendations, not implementation authorization.

## Targeted audit progress — Requirement responsibility, Outbox and PR reconciliation (2026-12-08)

### Requirement Owner search — second pass

- Re-ran repository-wide indexed searches for `requirement_owner`, `accountable_owner`, `responsibility_assignment`, `owner_principal_id`, `owner_id` and Requirement/Owner combinations against AI-PM master.
- No Requirement-specific accountable-owner field, assignment table/API DTO or application contract was returned by the searches. The `owner_principal_id` hits are for Product, Device and Project/initialization ownership; Artifact Service `owner_type/owner_id` is an external artifact reference, not Requirement responsibility.
- Requirement create/read DTOs and the inspected Requirement application model still expose creator/updater and revision-confirmation actor, not a distinct Requirement Owner. Project Owner/Lead and Approver remain governance roles, not substitutes for Requirement ownership.
- **Boundary:** this is a broad code-search and API/application-path cross-check, not yet a literal exhaustive scan of every migration/table/trigger and every assignment-like relation. Do not state that no possible legacy or indirect owner relation exists until that final schema-wide pass is completed.

### Outbox producer/consumer trace — source-level registration complete

- Runtime catalog at master `3354921c992171343e7c285043942ee856327588`: 36 registered event types; 21 declare a real handler and 15 are explicitly unhandled/disabled.
- The 15 disabled entries are: `ReviewCompleted`, `KnowledgeBaseWriteRequested`; eight Requirement events (`RequirementCreated`, `RequirementRevisionSubmitted`, `RequirementConfirmed`, `RequirementRevisionRejected`, `RequirementSuperseded`, `RequirementWithdrawn`, `RequirementArchived`, `RequirementBasisChanged`); and five Design/ADR/Baseline events (`DesignRevisionSubmitted`, `DesignApproved`, `AdrAccepted`, `AdrSuperseded`, `BaselineFrozen`). Registration is not proof of production: `has_handler=false` prevents production even if an environment switch is set.
- Active producer families traced: TaskReady from guarded Task-ready/dependency-unlock transitions; DeliverySubmitted from the delivery submission transaction; RunCompleted from Run terminal handling; Document Processing completion/failure; IntakeReceived and KB/PC dispatch from Intake; PC/ProjC proposal and publish events; KB memory approval and KB document revision publication; KB/PC/ProjC analysis result and failure events. Review event emission is guarded by `event_is_enabled`, so the currently unhandled Review events are not emitted.
- Active consumer assembly: `outbox_handlers::register_all_handlers` registers the Platform Task/Delivery/Run/Docproc handlers and delegates KB/PC/ProjC handlers to `register_kb_pc_handlers`. The 21 registered handler event types are checked against the runtime catalog at startup; both `pm-worker` and `ai-pm-worker` use the same assembly because they share one outbox table. A mismatch fails fast rather than letting a zero-handler worker consume and dead-letter another worker's events.
- Cross-service wire contract authority is `kb-pc-contracts::events::CATALOG` (16 event contracts, version 1 and payload-field declarations); `pm-application::outbox::CATALOG` is the runtime handler/enablement registry. Outbox delivery is at-least-once, tenant/idempotency-key deduplicated, transactionally appended with the business write, retried/dead-lettered by the worker. Handlers must be idempotent.
- No WorkPackage event family exists. The eight Requirement events are also not active. A future WorkPackage event family must be designed and registered with a real consumer path before it is emitted.
- Remaining: full field-by-field payload compatibility and replay/consumer contract tests for every event family; this source-level pass does not replace runtime integration validation.

### Relevant AI-PM PR reconciliation against current master

Comparison base: current AI-PM master `3354921c992171343e7c285043942ee856327588`.

| PR | Branch head | Ahead / behind master | Diff category | Audit disposition |
|---|---|---:|---|---|
| #23 PDO-01 Planner | `df81405646b060a7a17acbb95d14537317e0a7a9` | 21 / 103 | 10 documentation files only | Not implemented; heavily behind master; rebase and current-source reconciliation required before merge |
| #29 external Agent orchestration | `85197ccecbc3360702590412ab6ef2f33af27c14` | 23 / 99 | 4 documentation files only | Architecture proposal only; heavily behind master; rebase/reconciliation required |
| #36 Product Function | `c35191165a7923ceacaf8c2b5bff1d20437e74e2` | 5 / 97 | 2 documentation files only | Proposal only; heavily behind master; PA-05 wording should say WorkObjectEntry before merge |
| #48 trusted-human / MCP permissions | `312618729a42d47b5115846f6b236496263b6050` | 39 / 1 | 9 files, code/tests + S03 documentation | Relevant permission correction, not a Requirement Owner implementation; do not merge while CI is failing |

PR #48 currently fails its latest observed workflow run. Linux test archive and Linux doctests fail while Cargo cannot reach the private Kellnr registry at `192.168.2.12:16444` to resolve `cognivance-artifact-client`; Windows mirror-lock fails for the same registry connectivity reason. The public-registry verification job separately fails its check that the listed Digua crates resolve from crates.io. The logs do not isolate which individual Digua lockfile entry fails that check. These are dependency/registry validation blockers, not evidence of a failure in the trusted-human code itself; they still prevent treating the PR as CI-green.

PR #48 adds an explicit `interactive` auth-mode guard to KB red-line confirm/veto on MCP and REST, and corrects the Requirement approval policy fixture to require `project_owner`. It explicitly preserves S02 Requirement Confirmation as REST/UI-only. This is an important approval/auth boundary, but `project_owner` is not a first-class Requirement Owner and does not close the ownership gap.

### Updated completion status

- [x] Source-level Outbox runtime catalog and shared handler assembly enumerated.
- [x] Active producer families and disabled Requirement/Design/Review event families identified.
- [x] Relevant AI-PM PR branches compared with current master and categorized by code/documentation scope.
- [x] PR #48 latest CI failure causes inspected from job logs.
- [ ] Exhaustive migration/table/trigger scan for all Requirement ownership and assignment representations.
- [ ] Field-by-field payload contract and replay/integration test audit for all Outbox events.
- [ ] PR #23/#29/#36 rebase and current-master semantic reconciliation; PR #48 registry/lockfile repair and green CI.
- [ ] Final independent review and Owner decision on the proposed WorkPackage relationship/responsibility defaults.

No AI-PM code, migration, runtime configuration, or PR state was changed. PR #27 is a documentation-only audit change; its merge is separately authorized by the Owner and does not authorize implementation.


## Owner decision and next audit phase (2026-12-08)

The Project Owner has confirmed the five Domain Model V1.0 defaults recorded in `DEV-DECISION-003` §17:

1. WorkPackage outcome achievement is separate from optional formal acceptance.
2. WorkPackage decomposition is a multi-parent directed DAG; progress aggregation deduplicates stable child identities.
3. Requirement and WorkPackage use separate typed responsibility assignments, one current Accountable Owner each, multiple Contributors/Reviewers, with history.
4. Newly created delivery Tasks require exactly one Primary WorkPackage; legacy and administrative Tasks may remain unassigned.
5. Milestone has revisioned acceptance criteria/evidence and protected human SignAcceptance.

This is design-baseline approval only. No production implementation, migration, API/MCP/UI/Outbox change or PR merge is authorized by this confirmation.

### Next phase — implementation-readiness verification

- [ ] Exhaustively inspect all AI-PM migrations and schema definitions for Requirement ownership/responsibility fields, assignment tables, principal references, triggers, policies and legacy relations; report exact evidence and any indirect representation.
- [ ] Inspect all WorkPackage-adjacent schema constraints and transaction boundaries needed for M:N relationships, DAG cycle prevention, Task primary assignment, responsibility history and Milestone criteria/evidence revisioning.
- [ ] Complete Outbox payload field/version compatibility, replay/idempotency and integration-test coverage review before proposing WorkPackage events.
- [ ] Reconcile PR #23/#29/#36 documentation against current master semantics; do not merge stale proposals without rebasing/review.
- [ ] Produce a sequenced implementation plan with additive-first migration strategy, compatibility/read-model/API/MCP boundaries, backfill rules, rollback strategy and acceptance tests.
- [ ] Present only genuine technical conflicts or new business choices to the Owner; do not reopen the five confirmed defaults without concrete evidence.

No AI-PM code or database was changed. PR #27 contains documentation-only audit results; its merge is separately authorized by the Owner and does not authorize implementation.


## Exhaustive migration and responsibility scan — completed (2026-12-08)

- [x] Pin current AI-PM master: `3354921c992171343e7c285043942ee856327588`.
- [x] Enumerate the complete recursive repository tree (4,258 entries) and all 62 SQL migrations.
- [x] Retrieve/search all 62 migration files for Requirement/Milestone/WorkItem/owner/responsibility/assignment/assignee/principal/approval/confirmation/acceptance structures.
- [x] Inspect baseline table definitions and relevant primary/unique/FK constraints for Requirement, Requirement Revision/Confirmation/Criteria, Task, Task Requirement, Task Dependency, Milestone, project membership and approval grants.
- [x] Inspect current `CreateRequirementRequest`, `RequirementEntry` and REST route module; no Requirement Owner field, command or read DTO exists.
- [x] Identify and distinguish existing Project/Team/Product membership owners, project Approver grants, Device owner, Task assignee, revision confirmer and `relationship_type.owner_domain` authority.

### Confirmed schema findings

The full migration chain contains no Requirement Owner field, no typed Requirement responsibility table and no generic responsibility-assignment table. Requirement stores `created_by/updated_by`; revisions store `created_by/approved_by`; confirmation rows store `human_principal_id`; these are not ongoing accountability. The current create/read DTOs likewise expose no Requirement Owner contract.

Milestone currently has only id/project/name/planned_at/status/revision/tenant. Task has nullable `milestone_id` and nullable `assignee_id`; no WorkPackage reference exists. `task_requirement` is revision-pinned execution traceability; `task_dependency` remains the execution graph. PA-05 `core.work_item` remains a generic registry/activity projection.

### Implementation readiness consequences

- [x] The confirmed Domain Model V1.0 baseline is recorded in `DEV-DECISION-003` §17.
- [x] Typed responsibility tables are justified; do not overload Project Owner, Approver Grant, Task Assignee, Product/Team membership or PA-05 generic relations.
- [x] WorkPackage and relationship schema must be additive and project/tenant scoped.
- [x] New delivery Task → Primary WorkPackage enforcement requires a staged rollout because existing Task rows and creation DTOs have no WorkPackage field. Historical and administrative Task paths remain nullable; all new delivery producers must be upgraded before hard enforcement.
- [x] Complete API/REST/MCP/internal Task creation producer inventory and classify administrative vs delivery Task creation; no explicit administrative producer or exception discriminator exists in the pinned baseline.
- [x] Complete source-level field-by-field producer payload vs wire contract comparison for all 16 events; record `pc.decision.submitted` declared/actual payload mismatch and all undeclared producer/consumer fields.
- [ ] Complete runtime replay/idempotency coverage for every producer/consumer flow, unsupported-version rejection test, and worker-level no-handler dead-letter test.
- [ ] Produce implementation sequence, exact indexes/FKs/transactional guards, compatibility/backfill/rollback plan and acceptance tests.

No AI-PM code, migration, API, MCP, UI or runtime configuration was changed. PR #27 is a documentation-only audit change; its merge is separately authorized by the Owner and does not authorize implementation.


## Task creation producer inventory — completed (2026-12-08)

The confirmed “new delivery Task requires exactly one Primary WorkPackage” invariant affects multiple current writers. Source inventory:

| Producer | Current path | Current gap |
|---|---|---|
| Human REST | `POST /v1/pm/tasks` → `pm_write::create_task` | No WorkPackage field; nullable milestone/assignee |
| AI Discovery decomposition | `discovery_writeback` → `pm_write::create_task` | Creates draft Tasks without creating/linking WorkPackage |
| AI Planner single command | `ProjectCommand::CreateTask` → command executor direct INSERT | Command payload has no WorkPackage |
| AI cold-start batch | `ProjectCommand::CreateTasks` → command executor batch INSERT | Resolves Requirement/Milestone/Assignee only; no package mapping |
| Repository import | `project_import::propose_import` → approved `CreateTasks` command | Needs package grouping and stable package keys in proposal/apply |
| Approved TaskPlan | `task_plan::materialize_plan` direct transactional INSERT | TaskPlan revision has no WorkPackage binding |
| MCP | No `pm_create_task` tool found in current tool registry search | No independent MCP task creation writer identified; future tool must use same invariant |

**Important:** there is no single Task creation funnel. REST/Discovery share `pm_write::create_task`, but command executor single/batch and TaskPlan materialization write Task rows independently. Therefore a shared transaction-safe Primary WorkPackage assignment mechanism is needed across all producers. REST-only validation would leave bypasses.

Rollout must be additive: nullable typed assignment first; upgrade TaskPlan, Discovery, command batch/single, repository import and REST producers; explicitly classify administrative Tasks; validate all new delivery Task paths; observe missing assignments; then enable hard app/DB enforcement. Do not guess/backfill WorkPackage ownership for legacy Tasks. MCP remains an execution/reporting interface, not a second planning authority.

- [x] Enumerate REST, Discovery, ProjectCommand single/batch, repository import and TaskPlan materialization writers.
- [x] Check current MCP tool search for a separate task-create writer; none found.
- [ ] Complete Outbox payload/version/replay/integration audit.
- [ ] Produce detailed implementation sequence, migration/backfill/rollback and acceptance-test plan.


## Outbox wire-contract audit — field-level findings (2026-12-08)

The 16-event `kb-pc-contracts::events::CATALOG` and 21 runtime handlers were cross-checked against current producers and consumer code. **Handler registration does not equal complete producer coverage.**

Findings:

1. `PC_DECISION_SUBMITTED` has a real Intake producer but its consumer is explicitly `PcDecisionSubmittedStub`, which emits a placeholder proposal ref. It is not a complete Product Decision domain flow.
2. `PC_CONFLICT_DETECTED` and `PC_EVIDENCE_REQUESTED` have registered handlers/contracts, but no first-party business producer implementation was found in inspected source references; runtime metadata calls them PC stubs.
3. Runtime catalog producer metadata is stale for KB Analysis Completed / Cognition Signal, KB Memory Approved and PC Change Proposed: actual producers are in `kb_pc_analysis.rs`, `kb_service/memory.rs`, and `pc/proposal.rs` (with an additional PC decision stub).
4. Consumer helper `task_id_of(event)` requires `payload.task_ref.target_id` for `kb.analysis.completed`, `pc.analysis.completed`, `pc.change_proposed`, `projc.change_proposed` and `pc.conflict.detected`. Inspected producers include task_ref, but the corresponding wire contract field lists omit task_ref. This is a concrete contract schema defect.
5. `PgOutboxAppend` performs transactional insert and tenant/idempotency-key deduplication; it does not validate event schema or call `event_is_enabled`. Runtime gating and selected DomainRef validation are producer-side responsibilities, not a universal adapter guarantee.
6. All 16 wire events are v1; runtime EventSpec also says v1. `OutboxEvent` does not carry version and DB `schema_version` defaults to 1. This is consistent today but future versioning must be explicit.
7. Existing tests cover catalog count/version syntax, DomainRef validation and selected end-to-end event flows; they do not prove all producer payloads match declared fields or that every consumer-required field is declared.

- [x] Identify the difference between handler registration and real producer coverage.
- [x] Identify a concrete consumer-required field missing from wire declarations (`task_ref`).
- [x] Inspect generic Outbox append/version mechanics.
- [ ] Complete every event's exact payload-vs-contract matrix and replay/unknown-version tests.
- [ ] Update stale runtime producer metadata and wire schemas in a separately authorized implementation change.

No code or runtime configuration was changed. The WorkPackage event family must not be enabled until producer and consumer both exist, the full contract is declared and validated, event version is explicit, and replay/rollback tests pass.


## Refreshed source baseline, Outbox matrix and implementation readiness — 2026-12-08

### Source baseline refresh

- [x] Refresh AI-PM `master` after the prior audit; current source baseline is `1e85c77d75cf145838f1068f3c1850fe07261f3d`.
- [x] Re-read the mandatory dev-ai-om cognition context: KB, PC (Product Cognition) and ProjC (Project Cognition), plus the loading policy.
- [x] Re-check `AGENTS.md`, `README.md`, this Task and the current audit index before writing to dev-ai-om main.
- [x] Reconcile PR #23/#29/#36/#48 against the refreshed source commit; the previous comparison numbers based on `3354921c...` are superseded by the new report.
- [x] Record the detailed event matrix and implementation readiness plan in [IDEVANCE Outbox Contract and Delivery Readiness Audit](../../capabilities/audits/IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md).

### Outbox audit — current-source result

- [x] Wire contract: 16 events, all v1.
- [x] Runtime registry: 36 event types; 21 handler-backed; 15 intentionally unhandled/disabled (8 Requirement, 5 Design/ADR/Baseline, ReviewCompleted and KnowledgeBaseWriteRequested).
- [x] All 16 KB/PC/ProjC wire events have runtime handlers registered; registration is not treated as proof of a complete business flow.
- [x] Identified no first-party producer for `pc.conflict.detected` and `pc.evidence_requested`.
- [x] Identified `pc.decision.submitted` as an Intake-produced event whose consumer remains `PcDecisionSubmittedStub`, emitting a placeholder proposal reference.
- [x] Corrected the earlier handler characterization: `KbDocumentRevisionPublishedHandler` calls `indexer::index_published_revision`; WP-3 retrieval indexing is implemented at AI-PM `44bd2be6`. The “not landed / trace-only” comments are stale and inverted.
- [x] Identified five contracts whose consumer requires `task_ref` but whose wire field declaration omits it: `kb.analysis.completed`, `pc.analysis.completed`, `pc.change_proposed`, `pc.conflict.detected`, `projc.change_proposed`.
- [x] Identified additional undeclared producer fields: `source_ref` on real PC/ProjC proposal events and `error_detail` on `processing.failed`.
- [x] Confirmed `PgOutboxAppend` is transactional and tenant/idempotency-key deduplicated but does not universally validate schema, enablement or DomainRefs.
- [x] Identified a persisted-version enforcement gap: known event types with unsupported `schema_version` currently reach their registered handler because dispatch does not validate against the runtime/wire event version.
- [x] Traced persisted `integration.outbox_event.schema_version` through `claim` into `ClaimedOutboxEvent`; `OutboxWorker::dispatch_once` routes by `event_type` only and does not compare persisted `schema_version` with `EventSpec.event_version` / the wire catalog.
- [x] Inspected Outbox worker/handler integration fixtures: they use version 1 only; no unsupported/unknown-version dispatch test was found.
- [x] Traced Outbox claim error handling: `outbox::claim` converts SQL errors to `None`, and `dispatch_once` treats that as idle; a database failure is therefore not surfaced through the worker's dispatch-error warning path.
- [x] Runtime replay, unsupported-version, dead-letter and end-to-end idempotency evidence collected by execution (2026-12-09): 32/32 existing integration tests pass at the pinned baseline; unsupported-version coverage confirmed absent (negative finding); see "Outbox runtime evidence collection" below and [REPORT-DEV-TASK-027-OUTBOX-RUNTIME-EVIDENCE-2026-12-09](../reports/DEV-TASK-027-outbox-runtime-evidence-2026-12-09.md).

### PR reconciliation — refreshed current master

| PR | Head SHA | Ahead / behind | Result |
|---|---|---:|---|
| #23 | `df81405646b060a7a17acbb95d14537317e0a7a9` | 21 / 104 | Draft; docs-only; rebase and reconcile |
| #29 | `85197ccecbc3360702590412ab6ef2f33af27c14` | 23 / 100 | Draft; docs-only; rebase and reconcile |
| #36 | `c35191165a7923ceacaf8c2b5bff1d20437e74e2` | 5 / 98 | Draft; docs-only; change PA-05 terminology to WorkObjectEntry and reconcile |
| #48 | `312618729a42d47b5115846f6b236496263b6050` | 39 / 2 | Draft; code/tests/docs; four failing checks and one skipped; no merge |

No PR branch was rebased, changed, approved or merged.

### Implementation-readiness plan

- [x] Define additive-first WorkPackage schema/relation/responsibility/Milestone sequencing.
- [x] Define staged Task producer migration across REST, Discovery, ProjectCommand single/batch, repository import and TaskPlan.
- [x] Define historical/admin Task exceptions and no-guess backfill rule.
- [x] Define observe-before-enforce rollout, rollback posture and acceptance-test gates.
- [ ] Final independent review of this audit and runtime replay/integration evidence remain open.

No AI-PM implementation, database, migration, API/MCP/UI, runtime configuration or PR state was changed. The implementation sequence is a readiness recommendation, not implementation authorization. DEV-TASK-028 remains Proposed/inactive.


## WorkPackage persistence and migration specification — 2026-12-08

- [x] Translate the Owner-confirmed Domain Model V1.0 rules in DEV-DECISION-003 §17 into a proposed relational persistence model.
- [x] Specify WorkPackage aggregate identity, immutable Git-pinned revisions, outcome criteria and evidence references.
- [x] Specify Requirement `realizes` links pinned to approved Requirement revisions and explicit re-baseline history.
- [x] Specify multi-parent `decomposes_into` DAG constraints and transaction-safe project-scoped cycle prevention.
- [x] Specify `contributes_to` Milestone links and revision-pinned Milestone acceptance/evidence while preserving human-only SignAcceptance.
- [x] Specify typed Requirement / WorkPackage responsibility assignment histories and current Accountable Owner constraints.
- [x] Specify Primary WorkPackage Task assignment, explicit administrative exception, legacy Task treatment and deferred hard gate.
- [x] Specify all known Task producer rollout paths, additive migration stages, no-guess backfill, enforcement, rollback and acceptance tests.
- [x] Record implementation-time revalidation points and unresolved technical choices rather than inventing final decisions.

Deliverable: [DEV-PLAN-002 — WorkPackage Persistence and Migration Specification V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md).

### Independent review of the persistence specification

- [DEV-REVIEW-001 — WorkPackage persistence specification independent review](../reviews/DEV-REVIEW-001-workpackage-persistence-spec-2026-12-08.md) reviewed V1.0 and recorded five P1 plus two P2 findings.
- DEV-PLAN-002 V1.1 incorporates the specification-level corrections and was approved by the Owner as the implementation design baseline on 2026-12-08. This is not implementation authorization.
- This review covers the persistence/migration specification only. It does **not** close DEV-TASK-027's separate independent review of the Domain Object Inventory / Sharing Analysis, nor the Outbox runtime replay/unknown-version and final source/API reconciliation criteria.

**Status remains Proposed technical specification.** This document is not approved for implementation. DEV-TASK-027 remains In progress because independent review, runtime Outbox replay/unknown-version validation and final source/API reconciliation remain open. DEV-TASK-028 remains Proposed/inactive. No AI-PM source, schema, migration, database, API/MCP/UI, runtime configuration or PR was changed.


## Outbox runtime evidence collection — 2026-12-09

Executed under the execution handoff authorizing read-only test execution against an isolated disposable test database. Full detail in [REPORT-DEV-TASK-027-OUTBOX-RUNTIME-EVIDENCE-2026-12-09](../reports/DEV-TASK-027-outbox-runtime-evidence-2026-12-09.md).

- [x] Source pinned exactly: detached `git worktree` at `Idevance/ai-pm` `master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`; worktree clean before/after; zero source, migration or configuration changes.
- [x] Isolation confirmed: dedicated local test container `aipm-teamwide-test-pg` (`127.0.0.1:16437`) only; per-test ephemeral `_sqlx_test_*` databases dropped automatically; runtime stack container never touched; no DML outside ephemeral test databases. One-time repair disclosed in the report: the container's `template1` held a stale 66-version migration history from earlier newer-master runs (caused `VersionMissing(63)` on every test); recreated from pristine `template0` and verified vanilla before the valid run.
- [x] Commands and results (test names verified against executed output, not file-name expectations — note `tests/outbox_worker.rs` holds the 6-test T-061 assembly/RunCompleted suite and `tests/outbox_handlers.rs` the 13-test TaskReady suite at this baseline):
  - `cargo test -p pm-infrastructure --test outbox_worker` → 6 passed / 0 failed (E-04 sequential idempotency, E-15 fail-fast ×2, E-17 concurrent idempotency, E-20 failure rollback, E-23 assembly == catalog).
  - `cargo test -p pm-infrastructure --test outbox_handlers` → 13 passed / 0 failed (TaskReady duplicate/concurrent consumption, stale/malformed events, end-to-end `dispatch_once`, redelivery-after-claim, replay-after-terminal-run, archived-project suppression, auto-assign, no-executor waiting).
  - `cargo test -p pm-application --test outbox_ops` → 6 passed / 0 failed (dead-letter listing scoping, replay requeue E-06/E-09, replay rejection E-07/E-08, post-replay idempotency E-21, stats).
  - `cargo test -p pm-infrastructure --test outbox` (supplementary) → 7 passed / 0 failed (append visibility/dedup, claim lease + attempts, lease-expiry reclaim, complete/fail, retry exhaustion → `DeadLettered`).
  - Total: **32 passed, 0 failed, 0 ignored**.
- [x] Known implementation gaps re-confirmed at `1e85c77d` and left unfixed per task instruction: `OutboxWorker::dispatch_once` routes by `event_type` only and never compares persisted `schema_version` with `EventSpec.event_version` (`outbox_worker.rs:113-148`, `outbox.rs:157`, `pm-application/src/outbox.rs:93`); `outbox::claim` converts SQL errors to `None` → `Idle` (`outbox.rs:164`, `outbox_worker.rs:114-116`).
- [x] Unsupported-version finding recorded as a **negative result**: no test at the baseline constructs any outbox event with `schema_version` ≠ 1; no runtime coverage exists and no pass is claimed.
- [x] Remaining coverage notes: no worker-level end-to-end test drives `dispatch_once` into the no-handler dead-letter branch (path exists in source; mechanics tested at `outbox`/`outbox_ops` level); other producer families not exercised by these suites (registration consistency covered by E-23).
- Task remains **In Progress**; independent review, field-by-field payload contract matrix, and final extraction/no-extraction decision package remain open. This evidence collection authorizes no implementation change.

## Status log

- 2026-12-09: Canonical lifecycle state recorded as **In Progress** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
- 2026-12-09: Outbox runtime evidence collected by execution at pinned baseline `1e85c77d` (report committed `a36b22e`, task-record update follows this log entry): 32/32 integration tests pass; dead-letter replay, replay rejection, duplicate/concurrent idempotency, retry-exhaustion dead-letter and catalog/handler consistency all evidenced; unsupported-version coverage confirmed absent; two known implementation gaps confirmed unchanged. No AI-PM source, migration, schema, runtime configuration or PR state was changed.


### 2026-12-09 cross-repository baseline refresh

- AI-PM `master` remains `1e85c77d75cf145838f1068f3c1850fe07261f3d`, the current observed default-branch baseline.
- SEM `main` refreshed to `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`; SEM PR #28 remains Open/Draft at `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`.
- Artifact Service `main` refreshed to `c83aa1c99b35cfb5490125ad7a2e18524fee8b1c`; D-15 readiness reporting is fixed and exact-head CI passed (run `48107013835`).
- These refreshes affect cross-repository source anchors, not the audited ownership semantics or the open Outbox/API/review gates.


## Requirement Owner and Milestone consumer audit — 2026-12-09

- [x] Complete the pinned-baseline Requirement Owner distinction across migration tables, application models, REST DTOs, read projections, confirmation authority, Project Approver, Task assignee and association actors.
- [x] Complete the Milestone schema/lifecycle/write-path/consumer trace across REST list, application row DTO, Task association, ProjectCommand, command executor, AI orchestration, MCP Task context and frontend DTO.
- [x] Record the evidence and bounded conclusions in [DEV-TASK-027 Requirement Owner and Milestone Consumer Audit](../../capabilities/audits/DEV-TASK-027-REQUIREMENT-MILESTONE-CONSUMER-AUDIT-2026-12-09.md).
- [ ] Complete all public REST request/response and SDK contract compatibility comparisons; the current report is a focused domain/consumer trace, not a complete API schema audit.
- [ ] Complete independent review of the Domain Object Inventory, Sharing Analysis, WorkPackage persistence specification and Outbox runtime/source evidence.
- [ ] Produce the final extraction/no-extraction decision package and dogfooding closeout.

Audit conclusion: Requirement Accountable Owner is absent as a first-class concept at source baseline `1e85c77d`; creator/editor/confirmer/approver/Task assignee and association actors are distinct and must not be overloaded. Milestone remains a project phase/acceptance object; `SignAcceptance` is milestone-level and human-only. No implementation or schema change is authorized by these findings.


### 2026-12-09 Task producer and transport contract tranche

- [x] Enumerate the four physical Task-row creation implementations and five business producer paths: shared application writer (human REST + Discovery), ProjectCommand single, ProjectCommand batch (including repository import proposal/apply), and approved TaskPlan materialization.
- [x] Confirm no MCP Task creation tool is registered; MCP Task surface is read/list/claim/context/execution/reporting.
- [x] Classify all inspected production writers as delivery Task paths; no dedicated administrative Task producer or explicit administrative-purpose discriminator was found. Do not infer administrative exception from actor, assignee, Requirement, Milestone or repository absence.
- [x] Compare bounded Task/Requirement/Milestone REST serde DTOs, MCP tool args/read context, ProjectCommand/TaskDraft/PlanTaskDraft internal contracts and workspace SDK ownership.
- [x] Record the matrix in [DEV-TASK-027 Task Producer and Transport Contract Matrix](../../capabilities/audits/DEV-TASK-027-TASK-PRODUCER-AND-TRANSPORT-CONTRACT-MATRIX-2026-12-09.md).
- [ ] Complete exhaustive API-wide REST route/response and frontend TypeScript parity matrix; current report is bounded to the affected domain surfaces and Task producers.
- [ ] Complete per-table/column/FK/CHECK/trigger/Rust type/write-path reconciliation across all domain tables.
- [ ] Complete full per-event producer payload-vs-wire schema and replay/unknown-version test matrix (source mismatches are catalogued; runtime evidence has negative unknown-version coverage).
- [ ] Complete independent review of the full audit package and final extraction/no-extraction decision package.

Key finding: Task creation is not a single funnel. The shared `pm_write::create_task` covers REST and Discovery only; command single/batch and TaskPlan materialization directly insert `delivery.task`. A future Primary WorkPackage invariant must cover all writers through one shared transaction-safe application boundary or equivalent enforced port. No implementation change is authorized.


### 2026-12-09 Outbox producer payload matrix correction

- [x] Trace all 16 declared wire event types from `kb-pc-contracts::events::CATALOG` to actual producer JSON construction and registered consumer field access.
- [x] Record the complete matrix in [DEV-TASK-027 Outbox Producer Payload vs Wire Contract Matrix](../../capabilities/audits/DEV-TASK-027-OUTBOX-PRODUCER-PAYLOAD-MATRIX-2026-12-09.md).
- [x] Confirm an additional mismatch missed by the prior summary: `pc.decision.submitted` declares `decision`, but the generic Intake dispatcher actually emits `intake_ref/task_ref/source_ref`; the stub consumer ignores decision semantics and emits a placeholder proposal.
- [x] Confirm `task_ref` undeclared on KB/PC completion and PC/ProjC proposal events; `source_ref` undeclared on real PC/ProjC proposals; `error_detail` undeclared but consumed on `processing.failed`; optional `request_id` is consumed by `pc.evidence_requested` but absent from the declared schema.
- [ ] Runtime producer-payload schema tests, all-flow replay/idempotency tests, unsupported-version rejection, and no-handler worker-level dead-letter test remain open.
- [ ] Separately authorized implementation correction of wire schema/producer/consumer mismatches remains out of scope.

The source-level payload matrix is now complete; the Outbox runtime and implementation-correction gates are not. The 32/32 existing tests do not prove all event payloads match their wire declarations.


### 2026-12-09 bounded frontend DTO parity check

- [x] Compare Rust Task/Requirement/Milestone/TaskPlan DTOs with frontend TypeScript API types and request helpers at the pinned baseline.
- [x] Record the concrete omissions in the Task Producer and Transport Contract Matrix: Task create frontend type omits backend-supported `ai_role_version_id`, `implementation_baseline_id`, `acceptance_criteria`, `goal`, `deliverables`; Task read type omits `ai_role_version_id`; Requirement revision/confirmation frontend views omit `content`, `basis_finding_ids`, and `identity_id`; Milestone and TaskPlan draft fields align in the bounded comparison.
- [x] Record stale frontend `createTask` documentation claiming `backlog` while backend creates `draft`.
- [ ] Exhaustive API-wide REST response/frontend parity across all 69 pm-api source modules remains open; this bounded comparison does not close it.

These are DTO/type-surface gaps, not evidence that the optional backend fields fail at runtime. No frontend or backend source was modified.


### 2026-12-09 core delivery schema integrity tranche

- [x] Reconcile columns, PK/unique/CHECK/FK and application guard paths for Requirement, Requirement Revision, Requirement Confirmation, Requirement Acceptance Criterion, Milestone, Task, Task Requirement, Task Dependency, Task Revision and Work Item registry.
- [x] Record the bounded evidence and exact limitations in [DEV-TASK-027 Core Delivery Schema Integrity and Guard Trace](../../capabilities/audits/DEV-TASK-027-CORE-DELIVERY-SCHEMA-INTEGRITY-2026-12-09.md).
- [x] Identify the missing Requirement Acceptance Criterion → Requirement/Revision FKs; Task Revision's non-composite project/tenant/task ownership references and application-only immutability; Task Requirement cardinality mismatch; and Work Item relation tenant-consistency reliance on callers.
- [x] Complete the KB / PC / ProjC persistence, authority and application-write-path tranche; record the final ProjC PK/FK/trigger state and correct older zero-PK/zero-FK findings in [DEV-TASK-027 KB / PC / ProjC Schema Integrity and Authority Trace](../../capabilities/audits/DEV-TASK-027-KB-PC-PROJC-SCHEMA-AUTHORITY-TRACE-2026-12-09.md).
- [ ] Complete the equivalent column/constraint/trigger/Rust/write-path reconciliation for the remaining domain tables across all 16 schemas and later migrations.
- [ ] Verify every identified application-only guard has complete writer coverage and adversarial integration tests.
- [ ] Complete independent review and final extraction/no-extraction decision package.

This tranche is limited to the core WorkPackage-adjacent objects and does not close the full schema reconciliation requirement. Findings are read-only; no implementation authorization is implied.


### Independent review preparation — 2026-12-09

- [x] Prepare an independent hostile-review request with exact source baseline, document inventory, reproduction checklist, negative findings to preserve and review-output template: [DEV-REVIEW-015 — DEV-TASK-027 Domain Object Audit Independent Review Request](../reviews/DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md).
- [x] Independent reviewer completed DEV-REVIEW-015 §41 API / Execution Contract tranche and published a separate result: [DEV-REVIEW-015 API / Execution Contract Independent Review Result](../reviews/DEV-REVIEW-015-dev-task-027-api-execution-contract-independent-review-result-2026-12-14.md). F-API-01…06 confirmed at source level; frontend parity verified for bounded surfaces; runtime reproductions remain NOT VERIFIED. This closes only §41, not the full DEV-TASK-027 independent review or Task acceptance.
- [x] Independent reviewer completed DEV-REVIEW-015 §43 Outbox producer/wire contract tranche and published [the independent result](../reviews/DEV-REVIEW-015-dev-task-027-outbox-wire-contract-independent-review-result-2026-12-14.md). The review confirms the 16/36 catalog counts and mismatch set; corrects the WP-3 retrieval-index handler characterization; strengthens validation/enablement and producer-metadata findings; unsupported-version runtime behavior remains NOT VERIFIED. This closes §43 only, not DEV-TASK-027 or Task acceptance.


### 2026-12-09 KB / PC / ProjC schema and authority tranche

- [x] Reconcile KB Source/SourceProject, Document/Revision, Memory/Revision/Ref and derived index tables against DB constraints, triggers and Rust write paths.
- [x] Reconcile PC formal object/revision/relationship/proposal/approval/version/member guards and publication authority.
- [x] Reconcile ProjC migrations 0025/0026/0030/0034/0035/0036/0037 and current PK/FK/UNIQUE/trigger inventory.
- [x] Correct the stale historical ProjC “zero PK / zero FK” statement: current source has 18 PKs, 19 UNIQUE constraints and 79 FK edges; intentional four PC-only relationship guards are registered as D-3 exceptions.
- [x] Record current content-authority and Team/Project/Product scope mismatches.
- [x] Verify the active migration inventory is 62 files: squash baseline 0001 + incremental 0002–0062; the number is correct, but the old-chain interpretation is not.
- [ ] Reconcile docs/reference/ai-pm-migration-ledger.md §0.2 with active migration files 0023–0062 and verify SQLx compile-time migrator input against the exact inventory.
- [ ] Complete adversarial tests for KB application-only tenant/project scope guards and all remaining schema/write-path guards.
- [ ] Continue full remaining-domain table/column/constraint/trigger/write-path reconciliation across all 16 schemas.

This tranche is static source evidence only; no runtime tests were run here and no implementation was authorized.


### 2026-12-09 Design / ADR / TaskPlan schema and authority tranche

- [x] Reconcile migrations 0010/0011 and the 12 Design/Plan tables against the pinned DB constraint inventory and Rust writers.
- [x] Record that all 12 tables have UUID id columns but no DB primary keys or foreign keys; record the application-enforced relationship/pointer guards and immutable revision triggers.
- [x] Trace Design/ADR human approval, review findings, Implementation Baseline freeze/supersede, TaskPlan approval and Task materialization.
- [x] Identify the TaskPlan materialization frozen-baseline bypass candidate: create_plan validates project ownership but not baseline frozen status; plan approval does not recheck; materialize_plan copies source_baseline_id into Task without revalidation.
- [x] Identify the TaskPlan approval split-transaction boundary and its potential approval/Plan state divergence window.
- [x] Record Markdown + Git authority mismatch for Design/ADR/Baseline/TaskPlan JSONB content in [DEV-TASK-027 Design / ADR / TaskPlan Schema Integrity and Authority Audit](../../capabilities/audits/DEV-TASK-027-DESIGN-PLAN-SCHEMA-AUTHORITY-AUDIT-2026-12-09.md).
- [ ] Independent reviewer must reproduce or refute the baseline bypass and split-transaction failure window; add adversarial/fault-injection evidence before closure.
- [ ] Complete remaining domain-table reconciliation and REST/frontend/SDK contract parity.


### 2026-12-09 Team / Product / Project ownership and authorization tranche

- [x] Reconcile Team, TeamMember, Product, ProductMember and ProductProjectLink schema, lifecycle and service write paths.
- [x] Verify Product membership is separate from Team membership under accepted DR-PA-01; verify ProductProjectLink soft withdrawal and Team Owner OR Product Owner write authority.
- [x] Compare accepted DR-PA-04/05/06 with current source and record the implementation mismatch in [DEV-TASK-027 Team / Product / Project Ownership and Authorization Boundary Audit](../../capabilities/audits/DEV-TASK-027-TEAM-PRODUCT-PROJECT-AUTHORIZATION-AUDIT-2026-12-09.md).
- [x] Confirm active source still seeds core.project_member owner rows, exposes Project human membership grant/revoke/transfer, and uses core.project_member for REST/MCP/retrieval visibility despite DR-PA-04 ACCEPTED.
- [ ] Independently review P1 decision/implementation mismatch: Project human roles remain active and OPEN-6 shared Project access qualification is not fail-closed.
- [ ] Do not infer Product Member → Project read/KB access; OPEN-6 must be resolved by an authorized product decision before any implementation.
- [ ] Complete tenant-composite FK / one-Team-per-Tenant / Owner invariants review and adversarial tests in a separately authorized task.


### 2026-12-09 Repository Import / Discovery integrity and lifecycle tranche

- [x] Reconcile Integration RepoImport/Source/Attempt/DraftVersion and Discovery Session/Message/Finding/Question/Answer/Proposal/Evidence schema constraints and composite scope FKs.
- [x] Verify RepoImport proposal boundary: propose_import writes AI proposals + governance approvals only; Delivery rows remain zero until human-approved command execution.
- [x] Verify partial multi-repository failure behavior continues with successful sources retained; correct older first-failure-aborts statement.
- [x] Verify Discovery F3 semantics: direct human user_confirmed → CONFIRMED; Agent-relayed user_confirmed → PENDING; caller cannot supply verification_status.
- [x] Record current state and lifecycle evidence in [DEV-TASK-027 Repository Import / Discovery Domain Integrity and Lifecycle Audit](../../capabilities/audits/DEV-TASK-027-REPO-IMPORT-DISCOVERY-LIFECYCLE-AUDIT-2026-12-09.md).
- [ ] Independently reproduce the in-flight RepoImport cancellation race candidate: final draft_ready, proposed and post-approval applied/rejected updates are not all guarded against a concurrent cancelled state.
- [ ] Add deterministic race tests only after separate implementation authorization; current cancellation test covers cancel-before-worker-start, not cancellation after worker passes initial status check.
- [x] Reconcile Integration same-tenant cross-Project FK gaps (repo_import.analysis_run_id, job.event_id/project, repo_analysis_report repository/project) — source/DDL/write-path findings recorded in the 2026-12-14 tranche below; constraints remain gaps, not fixed.


### 2026-12-09 Issue / Risk / Blocker / Task Revision / Project Goal schema tranche

- [x] Cross-check migrations 0043–0062 for later repairs to the named Task Revision ownership FKs, Work Item relation tenant integrity and Issue/Risk/Blocker constraints; no such repair was found in this bounded migration range.
- [x] Trace Task Revision migration, snapshot writer, current pointer, Run pointer and history reader; record DB-vs-application guarantees.
- [x] Trace Issue/Risk/Blocker table CHECK/FK/index definitions and the named application create/transition/list paths.
- [x] Reconfirm Work Item relation endpoint tenant equality is not enforced by composite FK in migration 0051; named helper does not independently compare endpoint tenants. Full caller/writer enumeration remains open.
- [x] Trace Project Goal representation to `ai.project_document` + published `ai.document_revision`, with proposal/human-confirmation lifecycle tests.
- [x] Record bounded findings and limitations in [DEV-TASK-027 Issue / Risk / Blocker / Task Revision / Goal Schema Audit](../../capabilities/audits/DEV-TASK-027-ISSUE-RISK-BLOCKER-TASK-REVISION-GOAL-SCHEMA-AUDIT-2026-12-09.md).
- [x] Enumerate all production Task Revision and Work Item relation writers/callers — see 2026-12-14 source enumeration below.
- [x] Inspect all five Issue/Risk/Blocker ID-level write routes and their entity-owner → project-visibility → human-decision guard sequence.
- [ ] Inspect adversarial tenant/project tests for those routes and execute them on a disposable database.
- [ ] Continue remaining domain-table/schema reconciliation, API-wide frontend parity, runtime Outbox contract coverage and independent review.

The findings distinguish schema-level missing invariants from application-path validation. No cross-tenant exploit was demonstrated, and no implementation correction is authorized. DEV-TASK-027 remains In Progress.


### 2026-12-09 TaskRun / Delivery / Issue-Risk authorization tranche

- [x] Reconcile TaskRun PK/CHECK/FK/index invariants in the squashed baseline, including tenant/project, project/task, active-run uniqueness and attempt uniqueness.
- [x] Reconcile TaskRunRepository project/repository and Run references; identify missing composite Run+Project binding.
- [x] Reconcile TaskRepositoryCommit PK/UNIQUE/CHECK/FK and ON DELETE RESTRICT behavior; confirm strong project/run/repository/tenant binding and identify missing FK to the matching Run repository snapshot.
- [x] Inspect TaskRunFailure, Cleanup, ExecutionAuthorization and RunEvent persistence/immutability/reference boundaries.
- [x] Trace Delivery manifest view and REST project/task/run visibility guards.
- [x] Trace Issue/Risk/Blocker route handlers against application human/tenant guards; identify that ID-scoped transition handlers omit the Project visibility check used by create/list routes.
- [x] Record findings and limits in [DEV-TASK-027 TaskRun / Delivery / Issue-Risk Authorization Audit](../../capabilities/audits/DEV-TASK-027-TASKRUN-DELIVERY-ISSUERISK-AUTHORIZATION-AUDIT-2026-12-09.md).
- [ ] Independent adversarial API reproduction for same-Tenant human non-member mutating another Project's Issue/Risk/Blocker; test all transition routes.
- [ ] Separately authorized implementation correction and route-level regression tests remain outside this audit.
- [x] Complete source-level TaskRun lifecycle / Recovery / SEM synchronization and ACP-07 execution-authorization writer enumeration — see 2026-12-14 tranche below; runtime reproduction remains for independent review.
- [ ] Continue remaining 16-schema, API-wide DTO parity, Outbox runtime contract and independent-review work.

Important: IRBA-01 is a high-priority authorization guard gap supported by static route/service evidence, not yet a runtime exploit reproduction. DEV-TASK-027 remains In Progress and this audit does not authorize code changes.


- [x] Extend DEV-REVIEW-015 independent hostile-review package to include the new Issue/Risk/Blocker/Task Revision/Goal tranche and TaskRun/Delivery/Issue-Risk authorization tranche.
- [x] Add a mandatory adversarial review criterion for same-Tenant non-member human attempts to mutate another Project's Issue/Risk/Blocker; independent runtime reproduction remains pending.


### 2026-12-09 SEM reservation / cancellation / Run event tranche

- [x] Reconcile the SEM submit/Model A-B claim race against DEV-TASK-016 and the pinned source baseline. Confirm PR #42 merge `cfb75f6` is an ancestor of `1e85c77d`, and all four `sem_request_id IS NULL` claim fences are present; do not reopen the already-fixed race.
- [x] Verify DEV-TASK-016's recorded local PostgreSQL evidence (6/6 SEM dispatch + 33/33 Run dispatch, negative control); preserve the limitation that GitHub Actions PostgreSQL shards were skipped due to baseline CI infrastructure failures.
- [x] Trace the reserved-but-unconfirmed SEM state through submit, Run cancellation, REST response and terminal release sweep.
- [x] Identify unresolved cancellation gap: queued Run with non-null `sem_request_id` but null `executor_kind` is excluded by `cancel_run`'s cancellability predicate; ambiguous remote acceptance can therefore remain outside terminal SEM release compensation.
- [x] Compare SEM `sync_round` status transitions with the eight-event Run event ledger and tests; identify missing `run_claimed` / `run_started` / `run_finished` event writes/assertions on the SEM synchronization path.
- [x] Record evidence and limits in [DEV-TASK-027 SEM Reservation Cancellation and Run Event Coverage Audit](../../capabilities/audits/DEV-TASK-027-SEM-RESERVATION-CANCELLATION-AND-EVENT-COVERAGE-AUDIT-2026-12-09.md).
- [ ] Independent reviewer to verify the cancellation/release gap and event-ledger coverage; no external SEM orphan is claimed without runtime evidence.
- [ ] Any implementation correction requires a separate bounded implementation task/authorization; DEV-TASK-027 remains read-only.

## TaskPlan partial-materialization audit tranche (2026-12-09)

Pinned source: `Idevance/ai-pm@1e85c77d75cf145838f1068f3c1850fe07261f3d`.

- [x] Reconcile TaskPlan materialization with the approved revision's dependency graph.
- [x] Identify a partial-materialization gap: when a selected Task depends on a key that is neither already materialized nor included in the selected subset, `materialize_plan` silently skips the dependency edge rather than rejecting the selection or including prerequisite closure.
- [x] Record the issue as DESIGN-DB-06 in [Design / ADR / TaskPlan Schema Integrity and Authority Audit](../../capabilities/audits/DEV-TASK-027-DESIGN-PLAN-SCHEMA-AUTHORITY-AUDIT-2026-12-09.md).
- [x] Add independent review criterion to [DEV-REVIEW-015](../reviews/DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md).
- [ ] Independent reviewer to reproduce dependent-only partial materialization and verify whether the missing persisted edge can bypass `prepare_handoff`'s dependency check.
- [ ] No AI-PM source, migration, test, PR, runtime or deployment changes authorized or performed.


### 2026-12-09 TaskRun / Delivery / SEM terminal consistency tranche

- [x] Re-fetch the current `Idevance/ai-pm` default branch and confirm it remains at pinned source baseline `1e85c77d75cf145838f1068f3c1850fe07261f3d`.
- [x] Trace accepted Delivery submission through `delivery::submit_delivery_with`, MCP `submit_result_with`, D5 review decisions, SEM `sync_round`, Run terminal writers and terminal SEM release sweep.
- [x] Identify P1 candidate DLV-SEM-01: no production successful terminal writer was found for `run_kind='delivery'`; accepted D4 delivery updates Task and Outbox but not Run status/outcome; the only inspected `RunStatus::Succeeded` writer is scoped to Reviewer Run.
- [x] Record the active-Run / retry / SEM release consequences and the manual Delivery Run terminalization in the existing review test as evidence/limitation.
- [x] Identify P2 candidate DLV-SEM-02: SEM Bound/Running/Failed synchronization updates status and audit but does not write corresponding Run lifecycle events; SEM failure also omits `RUN_FINISHED` and `RunCompleted` emission used by the ordinary termination path.
- [x] Confirm positive control: D4 commit facts, integration status, Task `submitted`, audit and `DeliverySubmitted` Outbox event are committed atomically.
- [x] Record findings and independent reproduction requirements in [TaskRun / Delivery / SEM Terminal Consistency Audit](../../capabilities/audits/DEV-TASK-027-TASKRUN-DELIVERY-SEM-TERMINAL-CONSISTENCY-AUDIT-2026-12-09.md).
- [x] Extend DEV-REVIEW-015 with full production-writer enumeration, successful Delivery Run runtime reproduction, D5 changes-requested retry and SEM release checks.
- [ ] Independent reviewer must verify there is no successful Delivery Run writer outside the inspected modules and reproduce the lifecycle consequences on a disposable PostgreSQL database.
- [ ] Product/architecture semantics for the authoritative Run success moment must be confirmed from the existing contract before any correction is proposed.
- [ ] Any implementation correction remains outside DEV-TASK-027 and requires a separate authorized task.

This is static evidence only. It does not claim a reproduced stuck Run or live SEM resource leak. DEV-TASK-027 remains In Progress.


### 2026-12-09 Owner clarification — SEM / Runner / Harness / MCP authority boundary

The Owner confirmed that the execution chain is **AI-PM → SEM → Runner → Harness → MCP → AI-PM Delivery/Task records**:

- SEM manages Runner and the SEM-side execution lifecycle.
- Runner starts and supervises Harness.
- Harness obtains Task/context and submits results through MCP.
- MCP decides whether a submitted result is accepted under the AI-PM Delivery contract.
- AI-PM persists accepted Delivery facts and governs Task lifecycle, review and human acceptance.

Canonical cross-domain record: [Execution Boundary: SEM, Runner, Harness and MCP](../../cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md).

This corrects the framing of the preceding TaskRun / Delivery / SEM terminal-consistency tranche. DLV-SEM-01's source observation (no successful Delivery Run terminal writer found in the inspected paths) remains a candidate to verify, but SEM is not the expected owner of Delivery success. The correct investigation boundary is MCP accepted-submission → AI-PM Delivery/Run persistence. DLV-SEM-02 must determine which SEM/Runner execution facts belong in the AI-PM Run event ledger versus SEM/Runner telemetry; do not require SEM to emit AI-PM business completion events merely because its execution state changes.

Process exit, MCP-accepted submission and human review/acceptance are three distinct facts. This clarification changes audit interpretation and independent-review criteria; it does not claim runtime verification or authorize implementation.


### 2026-12-09 MCP accepted-submission / Delivery Run terminalization follow-up

- [x] Re-trace the actual `pm_submit_result` tool result and `submit_delivery_with` persistence transaction under the Owner-confirmed rule that MCP decides whether a submitted result is accepted.
- [x] Confirm statically that MCP returns `accepted`, D4 persists commits/integration facts/Task `submitted`/audit/`DeliverySubmitted` Outbox atomically, but the inspected path does not terminalize the Delivery Run.
- [x] Confirm the current SEM sync action set has no successful Delivery terminal action; SEM is not the authority expected to make that business decision.
- [x] Confirm D5 advances Task review state but does not terminalize the Delivery Run; identify C99's manual SQL terminalization before a second Delivery Run as a test-level signal of active-run uniqueness.
- [x] Refine DLV-SEM-01 in the [TaskRun / Delivery / SEM Terminal Consistency Audit](../../capabilities/audits/DEV-TASK-027-TASKRUN-DELIVERY-SEM-TERMINAL-CONSISTENCY-AUDIT-2026-12-09.md): the gap is MCP accepted-submission → AI-PM Run persistence, not SEM's business judgment.
- [x] Refine DEV-REVIEW-015 to require accepted MCP submission, Run terminal state, idempotent completion, D5 rework/new attempt and SEM release verification.
- [ ] Independent disposable-PostgreSQL reproduction of the actual MCP accepted path and the subsequent `changes_requested` rework/new-run path.
- [ ] Independent verification of the exact transaction/event/release behavior and whether any production success writer exists outside the inspected modules.
- [ ] No implementation correction is authorized by this audit; if confirmed, create a separate bounded implementation task.

This remains static evidence. The active-Run blockage and missing release are not claimed as runtime reproduced. DEV-TASK-027 remains In Progress.


### 2026-12-09 SEM failure / Failure Judge interaction tranche

- [x] Trace SEM `MarkFailed` writes against the D5 Failure Judge's candidate selection and idempotency check.
- [x] Identify DLV-SEM-03 candidate: SEM sync writes a retryable `task_run_failure` row before `judge_delivery_failures`; the judge treats any existing row as proof the Run was already judged and skips retry/exhaustion handling.
- [x] Record the static evidence and required deterministic SEM-port reproduction in the [TaskRun / Delivery / SEM Terminal Consistency Audit](../../capabilities/audits/DEV-TASK-027-TASKRUN-DELIVERY-SEM-TERMINAL-CONSISTENCY-AUDIT-2026-12-09.md).
- [x] Extend DEV-REVIEW-015 with DeliveryFailed / StartFailed and Failure Judge comparison cases.
- [ ] Independent disposable-PostgreSQL reproduction and enumeration of any alternative production retry worker for SEM failures.
- [ ] No implementation correction is authorized by DEV-TASK-027; any confirmed fix requires a separate bounded task.

### MCP actor attribution and protected-decision channel follow-up

Related evidence received from DEV-TASK-038-SECURITY-05 (branch commit `d8f5c474f506e845737ef4f3dc9a1fc2da26fc4b`, PR #55, reported unmerged):
- MCP's server-derived caller context distinguishes interactive JWT requests from client-credential/CPK requests.
- A CPK may resolve to its owner's principal; this must not be mistaken for an interactive human action.
- Machine callers must remain able to perform permitted task/context retrieval and ordinary result/proposal submission, while protected confirm/veto decisions require the interactive-human channel.
- Caller-supplied actor fields (including `confirmed_by` / `vetoed_by`) are not authoritative identity evidence.

**Audit follow-up (read-only):** At the pinned DEV-TASK-027 baseline, trace the real MCP result-submission path and record (a) which server-derived actor is persisted for the accepted Delivery, (b) whether credential/channel provenance is retained or can be reconstructed, and (c) whether any result-submission operation can reach human review/confirmation transitions. Compare this with REST and the DEV-TASK-038 branch implementation. Keep static source observations separate from runtime tests. Do not import the branch's passing tests as evidence for the pinned baseline; re-run only after the change is merged or against an explicitly identified branch checkout.

This follow-up does not authorize source changes, cherry-picking, PR merge, release or deployment. DEV-TASK-027 remains In Progress.

### Delivery actor attribution — pinned-baseline static result

**Static source trace at `Idevance/ai-pm@1e85c77d75cf145838f1068f3c1850fe07261f3d`:**

- `apps/pm-api/src/auth.rs` resolves a valid CPK into a `HumanActor` whose principal is the credential owner's principal, with `identity_id = None`, `client = "cpk"` and `auth_mode = "client_credential"`; it also injects `ClientChannel(device_id)` and a validated `DeviceClaim(device_id)`.
- `pm-mcp::caller::authorize` uses the caller principal for Project membership, resolves the Project's `dev_agent` executor, then constructs `AuditActor` with `principal_id = dev_agent`, caller `identity_id/client/auth_mode`, and claimed device ID. The credential owner's principal ID is not copied into this `AuditActor`.
- `pm-mcp::tools::submit_result_with` passes that `AuditActor` as `SubmitResultRequest.caller` to `submit_delivery_with`.
- The accepted and rejected Delivery paths both call `audit_delivery`; that helper persists `actor_id`, `actor_identity_id`, `actor_client`, `actor_auth_mode` and `claimed_device_id` into `governance.audit_log` in the same transaction as the Delivery business outcome.

**Observed attribution semantics:** for a CPK Delivery submission, the durable audit row identifies the Project execution principal (`dev_agent`) as `actor_id`, marks the channel as `client_credential` / `cpk`, and records the device ID. Because the CPK HumanActor has no identity row, `actor_identity_id` is NULL. The credential owner's principal ID is not directly persisted in this Delivery audit row. For an interactive JWT, the audit similarly records the Project execution principal as `actor_id`, with the authenticated human identity ID and auth mode as attribution columns.

This is a traceable machine-vs-interactive distinction, but it is not a durable owner-principal attribution for CPK submissions. Whether that is sufficient is a business/audit semantics question: the audit contract currently describes the execution principal as actor and the credential identity/channel as attribution. The independent reviewer should determine whether historical owner-principal attribution is required or whether stable device ID + channel is the intended contract. Static only; no runtime reproduction yet. No source change is authorized.

### Protected MCP decision channel — pinned-baseline gap

A further static check at the pinned baseline confirms the specific MCP gap described by DEV-TASK-038-SECURITY-05:

- `confirm_document_proposal` and `veto_document_revision` call `ensure_member`, then pass `caller.human.principal_id` to the knowledge proposal service. They do not inspect `caller.human.auth_mode` or require an interactive channel at the MCP tool boundary.
- The CPK authentication branch in `apps/pm-api/src/auth.rs` constructs that caller principal from `resolved.owner_principal_id`, with `auth_mode="client_credential"` and `identity_id=None`.
- Thus, at this pinned baseline, an owner CPK reaches the protected MCP decision service as the owner's principal; a domain-level `principal.kind='human'` check alone cannot distinguish it from the owner's interactive JWT.

This is a source-level gap, not a runtime reproduction. DEV-TASK-038 reports a branch-level channel gate for this path; PR #55 remains a separate, unmerged evidence line until verified otherwise. The gap is recorded for audit/review and is not authorized for implementation under DEV-TASK-027.

### Runtime verification tranche — SEM failure retry integration

Next runtime verification is the SEM failure / Failure Judge interaction. The pinned-baseline source trace shows SEM `MarkFailed` inserts a retryable infrastructure failure row, while Failure Judge treats any pre-existing failure row as already judged and skips retry/exhaustion. Reproduce this with disposable PostgreSQL, including the repeated five-second scan behavior and a no-preexisting-row control. See the detailed scenario and expected business outcome in the TaskRun/Delivery audit report and DEV-REVIEW-015. This remains a P1 candidate until runtime reproduction and independent review; no source implementation is authorized. DEV-TASK-027 remains In Progress.

### Runtime verification tranche — accepted MCP Delivery terminalization

Add a runtime integration test through the actual MCP result-submission path: accepted Delivery must persist its result and close the execution Run, while leaving the Task in the review lifecycle (`submitted`, not `completed`). Verify SEM release compensation and the changes-requested → Ready → next-attempt path. Keep process exit, MCP acceptance, Run terminalization and human acceptance as distinct facts. Detailed procedure is in the TaskRun/Delivery audit report and DEV-REVIEW-015. Static source trace currently finds no success terminalization writer; runtime verification and independent review remain pending. No source implementation authorized.

**Runtime result (2026-12-09, RUNTIME-02 executed):** scenarios A–D driven end-to-end on real processes (pm-api + ai-pm-worker + disposable PostgreSQL `aipm-runtime02-pg` :16438) at the pinned baseline `1e85c77d75cf145838f1068f3c1850fe07261f3d` via the real `/mcp` JSON-RPC path. Verdicts: A/B/C/D all **REPRODUCED** (A: delivery facts persist atomically but the delivery Run stays `running` — no terminalization, lease intact; B: identical duplicate is an idempotent Accepted replay with zero duplicate rows, different fingerprint → 409 `submit_conflict`; C: after changes_requested → ready the next attempt is blocked by the stale active Run (`RunAlreadyClaimed`), manual cancel is the only exit, and no business path re-emits `TaskReady` for rework, so attempt 2 is never created; D: contract-violating submission is cleanly rejected with distinguishable audit and the Run stays retryable). DLV-SEM-01 is runtime-supported; SEM release convergence INCONCLUSIVE (no SEM service; fail-closed). Full evidence, verdicts and repair-task recommendation: [RUNTIME-02 report](../reports/DEV-TASK-027-RUNTIME-02-mcp-delivery-terminalization-2026-12-09.md) (dev-ai-om `main` @ report commit 1364806, on baseline-verified evidence). Independent review and Owner acceptance remain open; no source implementation authorized.



## Delivery lifecycle follow-up series (2026-12-09)

RUNTIME-02 is now recorded as author-side runtime evidence. It reproduced the accepted MCP Delivery leaving its MCP-claimed Delivery Run active, and separately reproduced the missing rework TaskReady re-dispatch. SEM-backed execution/release remains **INCONCLUSIVE** because the SEM service was not configured. The report is [DEV-TASK-027 RUNTIME-02](../reports/DEV-TASK-027-RUNTIME-02-mcp-delivery-terminalization-2026-12-09.md), report commit `1364806`.

The following follow-up Tasks are registered as **Proposed / Not Authorized**. Registration creates a sequenced work plan only; it does not authorize source changes or dispatch:

1. [FOLLOWUP-01 — Independent review of RUNTIME-02](DEV-TASK-027-FOLLOWUP-01-runtime02-independent-review.md)
2. [FOLLOWUP-02 — SEM-backed runtime verification](DEV-TASK-027-FOLLOWUP-02-sem-backed-runtime-verification.md)
3. [FOLLOWUP-03 — Delivery Run terminalization and rework dispatch contract](DEV-TASK-027-FOLLOWUP-03-delivery-run-lifecycle-contract.md)
4. [FOLLOWUP-04 — Accepted Delivery Run terminalization implementation](DEV-TASK-027-FOLLOWUP-04-accepted-delivery-run-terminalization.md)
5. [FOLLOWUP-05 — Rework TaskReady re-dispatch implementation](DEV-TASK-027-FOLLOWUP-05-rework-taskready-redispatch.md)
6. [FOLLOWUP-06 — Delivery lifecycle regression and audit closeout](DEV-TASK-027-FOLLOWUP-06-delivery-lifecycle-regression-and-closeout.md)

Execution order: independent review and SEM verification inform the lifecycle contract; implementation Tasks FOLLOWUP-04/05 must wait for the approved contract; FOLLOWUP-06 validates the combined behavior. FOLLOWUP-04 and FOLLOWUP-05 address distinct defects and neither alone closes the rework lifecycle. The overall DEV-TASK-027 remains **In Progress**; its wider domain/schema/API audit, independent review and final extraction decision remain open.

## Source baseline refresh — Team ownership and security closure (2026-12-14)

The AI-PM source baseline was refreshed after the TEAM-COLLAB Greenfield implementation and DEV-TASK-030 security closure. The prior pinned SHAs above remain historical evidence for the audit work performed at that time; they must not be presented as current source state.

- Current inspected source: `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3` (2026-12-13).
- The commit includes TEAM-COLLAB Greenfield (#55) and the DEV-TASK-030 security closure (#57), as well as subsequent authority and feed-scope corrections. DEV-TASK-030 is recorded in dev-ai-om as Completed / Owner Accepted 2026-12-11; this closes the Task-030 dependency for DEV-TASK-031, subject to using the accepted Team model as a required input.
- Fetch-verified migrations at this source baseline:
  - `0063_team_project_ownership.sql`: Project has one required owning Team via `core.project.team_id NOT NULL` and a same-tenant composite FK; same-tenant composite integrity is added for Team/Product and related membership/link rows.
  - `0064_drop_approver_grant.sql`: removes `core.approver_grant`; formal knowledge confirmation is aligned to active human membership in the owning Team, rather than the former explicit Project Approver grant model.
  - `0065_system_team_fixture_anchor.sql`: adds a fixture-only Team anchor and `core.fixture_team_id(uuid)` helper for test/seed paths.
  - `0066_fixture_team_lockdown.sql`: revokes PUBLIC execution of the fixture helper and explicitly retains SECURITY INVOKER; the paired application change removes runtime bootstrap fallback to fixture Team creation.
- Fetch-verified application evidence at this source baseline:
  - `crates/pm-application/src/read.rs` still projects Task context using a LATERAL query over `delivery.task_requirement` and selects one linked Requirement Revision by creation time/version. This is a read projection, not evidence that all linked revision pins are exposed or that a WorkPackage realization relation exists.
  - `crates/pm-application/src/command_executor/executor.rs` retains distinct command paths for Requirement creation, Task creation, Milestone creation/plan adjustment and human SignAcceptance. The inspected excerpt does not establish a WorkPackage aggregate or its typed relationships.
- The refreshed baseline does not close the remaining DEV-TASK-027 gates: exhaustive Requirement responsibility/schema reconciliation, full REST/MCP/event DTO compatibility and replay-contract coverage, remaining relationship integrity/cycle/revision-pinning recommendation evidence, and independent review.
- No source, schema, migration, API or PR state was changed by this audit refresh. DEV-TASK-027 remains **In Progress / Authorized (read-only source audit and dev-ai-om documentation only)**. DEV-TASK-031 remains blocked on DEV-TASK-027 completion and independent review; DEV-TASK-030 is no longer the outstanding dependency.

### WorkPackage implementation-presence check at refreshed source baseline

At `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`, a targeted indexed source search for `delivery.work_package`, `work_package_requirement` and `work_package_milestone` returned no matches. The inspected current application read/write paths likewise expose Task, Requirement and Milestone commands/context, but no WorkPackage aggregate command or typed WorkPackage relationship path in the fetched files.

This corroborates the existing audit conclusion that the WorkPackage is still a target-domain design, not a verified implemented aggregate at this source baseline. The negative indexed search is supporting evidence only, not a proof over every repository file; final closeout must retain the explicit search scope and source SHA. The existing `delivery.task_requirement` relation pins a Task to a Requirement Revision, while the inspected Task context read model selects one linked revision for its summary projection. It must not be mistaken for a WorkPackage-to-Requirement realization relation.

No acceptance checkbox is marked complete by this check: the full relationship-integrity recommendation, serialized REST/MCP/event contract sweep, Outbox replay/consumer test audit and independent review remain outstanding.

### Requirement responsibility and contract refresh at current AI-PM source baseline (2026-12-14)

**Exact source:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`. This refresh is static source inspection; it does not replace the independent review or a fresh full migration/catalog audit.

- Fetch-verified `crates/pm-application/src/requirement.rs`: `RequirementEntry` exposes identity, project, code/title, type/priority, lifecycle, timestamps, row revision and current/latest Requirement Revision pointers. `RevisionView` exposes revision content/hash, base-current revision, author and legacy approval attribution. `ConfirmationView` records the human principal, action, source and confirmation time. None contains an accountable Requirement Owner or typed responsibility assignment.
- Fetch-verified `apps/pm-api/src/pm_requirements.rs`: REST adapts create/list/detail/draft/submit/confirm/reject/withdraw/restore/archive and acceptance/traceability operations. The adapter applies project visibility and trusted-human decision context; it does not assign Requirement ownership. The application module documents that formal Requirement confirmation/governance is restricted to a human principal who is an effective human member of the owning Team (one member's confirmation is sufficient; author-self-confirmation is allowed). This is confirmation authority, not per-Requirement accountability.
- Fetch-verified `crates/pm-application/src/requirement_read.rs`: `RequirementBaseline` / `RequirementBaselineRow` are a derived read model of the set of active Requirements' current approved revisions. They are not a persisted Baseline aggregate and do not create a separate lifecycle or authority. Keep this read-model name distinct from the rejected independent Baseline domain object.
- Current indexed searches for `requirement_owner`, `accountable_owner` and `responsibility_assignment` returned no source matches. This supports the earlier no-first-class-owner finding, but is not a substitute for the still-open exact-head full schema/assignment scan.
- Current indexed source search shows `delivery.task_requirement` remains the existing typed Task→Requirement Revision relation. It is consumed by Task context, Task detail, discussion-memory subject lookup, task knowledge-reference derivation and visualization. It does not supply Requirement ownership and must not be repurposed as WorkPackage→Requirement.
- Current source search did not find a first-class WorkPackage persistence/relationship implementation. Existing S01 planning documents use `work_package` as a local project-plan label and are not evidence of a platform WorkPackage aggregate.

**Current conclusion:** Requirement Owner remains a real target-model gap. The accepted Team ownership/security model defines who may perform protected human decisions at Project scope; it does not answer who is accountable for the content and evolution of an individual Requirement. DEV-TASK-031 must define a separate typed responsibility assignment without overloading creator, editor, confirmer, owning Team membership or Task assignee. Exact assignment cardinality/history/transfer rules remain a domain-design decision and must not be implemented by this audit.

**No acceptance criteria are closed by this refresh.** The schema-wide assignment scan, full REST/MCP/event contract compatibility comparison, event payload/replay contract audit, independent review and final extraction decision remain open. No implementation repository was modified.

### Requirement Outbox / event-contract refresh at current AI-PM source baseline (2026-12-14)

**Exact source:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`; source file `crates/pm-application/src/outbox.rs` was fetched at that revision.

- The runtime event catalog declares eight Requirement event types: `RequirementCreated`, `RequirementRevisionSubmitted`, `RequirementConfirmed`, `RequirementRevisionRejected`, `RequirementSuperseded`, `RequirementWithdrawn`, `RequirementArchived` and `RequirementBasisChanged`.
- All eight are catalog-only at this source baseline: `has_handler=false`, `enabled_by_default=false`; producer labels identify `requirement.rs` as a reserved/future producer. The catalog comments explicitly state that the events are not produced until consumers exist. Therefore they are not a currently active Requirement integration contract and must not be described as emitted domain events.
- No WorkPackage event family is present in the fetched catalog section or returned by the targeted indexed search. This is consistent with the absence of a WorkPackage aggregate, but does not establish the future event contract.
- The current Requirement REST adapter exposes request/response JSON wrappers around application DTOs; the application `RequirementEntry`, `RevisionView` and `ConfirmationView` are the concrete serialized read surfaces. This confirms the lack of an Owner field at the application DTO boundary, not a complete generated OpenAPI compatibility comparison.
- The current MCP tool module fetched at this baseline exposes Task context and knowledge/document tools; the inspected tool argument types do not define a Requirement Owner or WorkPackage mutation contract. This is a bounded module inspection, not a claim that no other MCP extension exists anywhere in the repository.

**Contract conclusion:** there is no enabled Requirement Outbox event contract for downstream consumers to rely on today. Future Requirement/WorkPackage event design must be specified together with consumers, payload versioning, replay/idempotency and enablement; a catalog entry alone is not a producer/consumer contract. Do not activate these reserved events as part of DEV-TASK-027.

Remaining open: field-by-field REST response / MCP schema / SDK export comparison, event consumer and replay test coverage, independent review. No implementation or event enablement is authorized.

### Delivery schema / write-path reconciliation — Requirement, Task and Milestone (2026-12-14)

**Source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`. The migration ledger states that historical migrations 0001–0065 were consolidated into the current `migrations/0001_baseline.sql`; old numbered migration files are historical audit entries, not current files. The following schema facts were extracted from the current baseline dump, not inferred from the older architecture-principles DDL example.

#### Requirement aggregate and revision basis

- `delivery.requirement` has identity, project/tenant scope, code/title, lifecycle status, `current_revision_id`, row revision, created/updated timestamps and creator/updater attribution. It has no accountable-owner column.
- `delivery.requirement_revision` has requirement/project/tenant scope, version, JSONB content, state, content hash, creator, legacy `approved_by`, base-current/base-row revision, Markdown version reference and submitted timestamp. States are `draft`, `pending_confirmation`, `approved`, `rejected`, `superseded`.
- The composite FK `(requirement.id, current_revision_id) → requirement_revision(requirement_id,id)` ensures the current revision belongs to that Requirement. Revision uniqueness includes `(requirement_id,version)` and `(requirement_id,id)`.
- `delivery.requirement_confirmation` is a separate immutable decision record with requirement/revision, authenticated human principal, optional identity, action, reason, source, content hash/Markdown ref and timestamp. It has one row per `(revision_id,action)` and FKs to both the Requirement and its exact Revision. It records who confirmed/rejected; it does not assign ongoing Requirement accountability.
- `delivery.requirement_acceptance_criterion` is a separate Requirement-level criterion/verdict surface. It must not be conflated with future WorkPackage delivery outcomes or Milestone acceptance.
- `RequirementEntry`, `RevisionView` and `ConfirmationView` in `pm-application/src/requirement.rs` align with the above separation. No Owner field or typed responsibility relation appears in these DTOs.

#### Task and Requirement Revision relationship

- `delivery.task_requirement` columns are `project_id, task_id, requirement_id, revision_id, tenant_id`; its primary key is `(task_id,revision_id)`.
- Its FKs enforce same-project Task and Requirement, and exact revision ownership via `(requirement_id,revision_id) → requirement_revision(requirement_id,id)`. Tenant/project scope is anchored to the Project.
- The primary key does **not** enforce one revision per Requirement per Task: the same Task can physically carry two revisions of the same Requirement. This may be intentional for explicit multi-version traceability, or it may be an integrity gap; DEV-TASK-031 must decide the target semantic before any schema change. Do not silently add a uniqueness rule in this audit.
- The current `create_tasks()` write path resolves a Requirement by project + code, reads its `current_revision_id`, and inserts that exact revision when present. A Requirement with no current confirmed revision is reported as unresolved/no formal execution basis; it is not silently pinned to a draft.
- The current `task_context()` read path uses a LATERAL query over all `task_requirement` rows and returns only the most recently created/highest-version linked revision as a single `requirement` JSON value. It does not expose the full set of pinned Requirement revisions. If multiple Requirement identities or multiple revisions are linked, this projection loses distinctions. That is a read-model limitation, not proof that the underlying relation has only one row.
- No inspected write path automatically repins existing Tasks when a Requirement's current revision changes. The exact historical relation remains in the database; downstream impact analysis/replanning is not implemented by this relation itself.

#### Milestone relationship

- `delivery.task.milestone_id` is nullable and protected by a same-project composite FK to `delivery.milestone(project_id,id)`. Thus the current physical relation is Task → zero-or-one Milestone, not the many-to-many Task/Milestone contribution model proposed in older design material.
- `delivery.milestone` currently contains id, project, name, planned date, status, revision and tenant scope. The existing create/adjust/sign-acceptance paths are separate from Requirement confirmation and Task assignment.
- This is recorded as current implementation shape only. It does not reopen the owner's decision to retain the existing Milestone domain and avoid redesign in this workstream. Any future expansion of Task/Milestone cardinality requires a separate explicit design decision.

#### Audit conclusion and design implications

1. Requirement identity, revision history, exact confirmation facts and Task-to-Requirement-revision pinning are already real implementation capabilities; they should be reused rather than recreated in WorkPackage.
2. Requirement accountability is not implemented by creator/updater/confirmation actor, Team membership or Task assignee. It remains a target-model gap for DEV-TASK-031.
3. WorkPackage realization must be a separate typed relation from Task→Requirement Revision. It should pin the exact confirmed Requirement Revision and must not reuse `delivery.task_requirement` or generic `core.work_item_relation` as a semantic shortcut.
4. The target model must decide whether a Task can link multiple Requirement identities and whether it may link multiple revisions of one Requirement. The current write path is narrower than the physical table; the current read projection is narrower still.
5. Current Task→Milestone cardinality is narrower than the previously proposed many-to-many model. Retain it as a known implementation fact; do not change Milestone or Task schema under this audit.

This is a static schema/write/read-path reconciliation at the pinned source baseline. It does not close the full database-wide ownership scan, all relation-integrity review, complete REST/MCP/SDK contract comparison, Outbox consumer/replay tests or independent review. No source or schema was changed.

### Requirement REST / MCP surface reconciliation (2026-12-14)

**Exact source:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`; fetched `apps/pm-api/src/pm_requirements.rs` (blob `6665cdd`) and `crates/pm-mcp/src/tools.rs` (blob `8c819a2`).

- REST is a thin adapter over `pm-application::requirement`. The verified route surface includes project-scoped list/create; Requirement detail; revision draft create/update, submit, confirm and reject; Requirement withdraw/restore/archive; source-input registration/link/unlink/list; finding link/unlink/list and basis materialization; acceptance-criteria list/create/update/delete and criterion verdict.
- Requirement detail serializes `requirement`, `revisions` and `confirmations` from application DTOs. None contains an accountable Requirement Owner or typed responsibility assignment.
- REST detail/write entrances resolve Requirement→Project and apply the shared Project visibility predicate. Confirm/reject and lifecycle transitions additionally require the trusted human decision context. Acceptance-criterion mutation/verdict endpoints also apply the human decision gate. This is the REST authority boundary; it must not be confused with Requirement Owner accountability.
- The adapter explicitly retires the former direct draft→approved / legacy approval path; the current lifecycle is draft → submit → human confirm/reject. This aligns with the human confirmation rule and the separate confirmation ledger.
- The fetched MCP `tools.rs` exposes Task context/list/claim/run and document/technical-design/discovery tools; no Requirement create/revision/confirm/Owner assignment or WorkPackage mutation tool is present in this module. Treat this as a bounded module finding, not an exhaustive scan of every MCP registration/transport file.
- No generated OpenAPI/SDK artifact or compatibility test matrix was inspected in this pass. Therefore this section records the concrete Rust REST adapter surface only; generated schema and downstream client compatibility remain open audit work.

**Conclusion:** Requirement's current authoritative write/read path is REST + application service, while MCP currently consumes selected Requirement-derived Task context rather than owning Requirement lifecycle. Any future Idevance orchestration or WorkPackage integration must call the authoritative application contract; it must not infer a Requirement Owner from the authenticated caller or manufacture an alternate confirmation path.

No acceptance criterion is marked complete by this bounded adapter inspection. Full registration/SDK compatibility, event consumer/replay coverage and independent review remain open. No API, MCP or source change was made.

### Outbox replay / worker contract verification — exact source and test coverage (2026-12-14)

**Source baseline refreshed:** Idevance/ai-pm master lookup returned 44bd2be64838032f409708d817d80c7959c0ded3 as the newest commit in the repository commit listing. Exact fetched blobs:
- crates/pm-infrastructure/src/outbox_worker.rs — 7578ec703144cbb16040f72ebf98ed85ff45ee94
- crates/pm-infrastructure/src/outbox.rs — b15f9e990ec9eab658734da0bed72ff208954375
- crates/pm-infrastructure/src/outbox_handlers.rs — d6f5c0b2379d078c3a8b4ab42333cdc21c4a2477
- crates/pm-infrastructure/tests/outbox_worker.rs — d8c70e1f2cdb5ad90e32fc7f87eee94e4c1d0afc
- crates/pm-infrastructure/tests/outbox_handlers.rs — 5e00695cfea5ef13cbc28962b096cae13b3726d6
- crates/pm-application/tests/outbox_ops.rs — c8bb790eaab401fa788493af7a84c72386246d9d
- apps/pm-api/tests/outbox_ops.rs — 7a3c3518c3f6b9e7bf803c57a11ab800612f46cc

#### Verified positive coverage

- Outbox append uses tenant-scoped idempotency_key uniqueness; worker delivery is explicitly at-least-once and reclaims expired processing leases as the same event row.
- claim increments attempts and returns persisted schema_version; failure applies exponential backoff and dead-letters at the configured attempt ceiling.
- TaskReadyHandler tests cover active-Run redelivery and same-event replay after the previous Run is terminal, including no duplicate Run and no duplicate attempt-count increment.
- RunCompletedHandler tests cover sequential and concurrent duplicate handling (one audit + one notification), and transaction rollback when notification insertion fails.
- Shared worker assembly tests assert handler set equals the catalog's handled set; startup consistency tests reject an unknown registration and missing registered handler.
- Application Outbox operation tests cover project-scoped dead-letter listing, replay to pending with attempts reset, refusal of cross-project/missing IDs, refusal of live events, and replayed RunCompleted notification idempotency.
- REST Outbox tests cover project-scoped listing/replay, cross-project 404, live-event conflict, successful/failed replay audit and stats response.

#### Verified gaps / limits

1. **Persisted schema version is not enforced at dispatch.** ClaimedOutboxEvent contains schema_version; dispatch_once routes solely by event_type and invokes the handler without comparing the persisted version against the catalog/event contract version. A known event type with an unsupported version can therefore reach a handler. The inspected worker test file contains no unsupported-version case. This is a confirmed static control-flow gap and a confirmed missing test, not a runtime reproduction.
2. **No-handler dead-letter branch lacks worker-level end-to-end coverage.** The worker has a branch that parks an event when no handler is registered, and registration consistency has unit coverage. The inspected outbox_worker.rs test file does not drive a persisted event through dispatch_once into that branch and assert dead-letter state/reason. Lower-level dead-letter mechanics do not substitute for this worker integration test.
3. **Claim database errors collapse to Idle.** outbox::claim uses .fetch_optional(...).await.ok()?; SQL errors become None. dispatch_once then returns Idle, indistinguishable from no due event. The worker loop's dispatch-error warning/retry path is therefore not reached for claim SQL errors. This is a static error-observability gap; no runtime fault-injection was performed in this tranche.
4. **Replay is a requeue operation, not a synchronous consume.** Application and REST tests explicitly assert pending after replay and do not wait for worker dispatch. End-to-end replay→dispatch→delivered is covered only where a dedicated worker/handler test drives the same persisted event through dispatch; the inspected generic Outbox ops replay test does not itself perform that full path. Keep these coverage claims separate.
5. **At-least-once handler idempotency is uneven by event family.** The tests above prove selected TaskReady and RunCompleted cases only. They do not prove every active producer/consumer family is replay-safe or concurrent-safe. The prior 32-test runtime collection remains bounded to the named suites and exact test run recorded in the linked runtime evidence report; it is not universal event-family coverage.

#### Audit disposition

The Outbox has a functioning retry/replay foundation and meaningful idempotency/assembly tests. It does **not** yet have complete version enforcement, no-handler worker-path verification, claim-error observability or universal producer/consumer replay coverage. Do not describe it as fully replay-safe solely because the generic queue supports replay.

This is static source/test inspection only. No test suite was executed in this tranche; no code, migration, configuration or runtime state was changed. Independent reproduction and review remain required.



### Relationship integrity verification — Task dependency, Requirement pinning, Milestone and WorkObjectEntry (2026-12-14)

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`. The active migration directory contains the squashed `0001_baseline.sql` plus subsequent numbered migrations; the Delivery table definitions below were read from the baseline dump, while PA-05 WorkObjectEntry DDL was read from active migration `0051_pa05_work_item.sql` (blob `448622a7f0c20d7db038f84a3916e746edd33c20`). Do not confuse the retired pre-squash migration chain with the current post-baseline incremental migrations.

#### Task dependency graph

- The baseline defines `delivery.task_dependency` with a primary key, unique edge key `(task_id, depends_on_task_id)`, a tenant/id unique key, and a self-edge CHECK.
- Composite FKs bind both endpoints to `delivery.task(project_id,id)`; a further FK binds `(tenant_id,project_id)` to `core.project(tenant_id,id)`. Thus both endpoints must be in the same Project, and the Project anchors the Tenant. The database does not itself encode a transitive cycle prohibition.
- Application code `pm-application/src/task_dependency.rs` implements cycle detection with a recursive CTE. It acquires a project-scoped transaction advisory graph lock before taking task row locks, then checks the graph and inserts the edge in the same transaction. This serializes graph mutations and terminal-triggered unlock evaluation for a Project. The code documents the lock-order invariant and the concurrency test suite is discoverable in the repository; this audit tranche did not execute those tests.
- Disposition: same-project endpoint integrity and duplicate/self-edge prevention are database-enforced; DAG acyclicity is application-transaction-enforced, not a database constraint. Review the application lock/cycle path and its concurrency tests as a unit; do not describe the database schema alone as guaranteeing a DAG.

#### Requirement Revision pinning and Milestone link

- `delivery.task_requirement` primary key is `(task_id,revision_id)`; composite FKs bind Task and Requirement to the same Project and bind `(requirement_id,revision_id)` to the exact Requirement Revision. The schema therefore guarantees exact revision ownership and same-project scope, while allowing multiple revisions of the same Requirement to be attached to one Task. The writer/read projection mismatch is already recorded in the preceding Requirement reconciliation tranche and remains an explicit target-semantic decision, not an audit-time schema change.
- Requirement current-revision pointer is a composite FK `(requirement.id,current_revision_id) → requirement_revision(requirement_id,id)`; this prevents pointing at another Requirement's Revision. The Revision state CHECK constrains vocabulary but does not by itself enforce one approved/current revision under every concurrent write path; the current pointer and confirmation/write transaction remain the authority path to inspect.
- Task `milestone_id` is nullable and its composite FK `(project_id,milestone_id)` references `milestone(project_id,id)`. Milestone also has tenant identity anchored to Project. This is a same-project, zero-or-one Task→Milestone association; no many-to-many relation is present in this model. No Milestone redesign is proposed by this audit.

#### WorkObjectEntry generic relation integrity

- Active migration `0051_pa05_work_item.sql` defines WorkObjectEntry `core.work_item` and generic `core.work_item_relation`. The relation has a self-edge CHECK, relation-type/origin CHECKs, endpoint FKs by globally unique WorkItem ID, an independent Tenant FK, and unique `(source_item_id,target_item_id,relation_type)`.
- Those FKs do **not** prove that the relation row's `tenant_id` equals the tenant of both endpoint WorkItems, nor that both endpoints share a tenant. This is a database-level integrity gap in the generic relation table. The inspected application `add_relation()` validates relation vocabulary, origin and self-edge, but does not itself load/compare endpoint tenants before INSERT. The only production call site returned by the bounded code search is Task creation wiring, which creates both WorkObjectEntry endpoints using the same resolved Tenant. Therefore this tranche identifies a defense-in-depth / future-writer risk, not a reproduced cross-tenant exploit or a confirmed exposed arbitrary-relation API.
- Generic WorkObjectEntry relations have several semantics (`implements`, `supports`, `affects`, `blocks`, `derived_from`, `references`). No generic cycle constraint was found. Do not impose Task-dependency DAG semantics on all WorkObjectEntry relations; cycle rules must be defined per typed relationship semantics, if needed.

#### Relationship audit disposition

1. Task dependency: strong same-Project FK integrity; cycle prevention depends on application advisory-lock + recursive-CTE protocol and its tests.
2. Task→Requirement Revision: exact Revision ownership and Project scope are DB-enforced; multiple revisions per Requirement per Task remain physically possible and require target semantic closure.
3. Task→Milestone: same-Project nullable single FK; retain current Milestone design.
4. WorkObjectEntry relation: endpoint existence and self-edge/duplicate checks exist, but endpoint Tenant equality is not DB-enforced; application writer validation is incomplete in the inspected function. No runtime cross-tenant reproduction was performed.
5. WorkPackage typed relations remain absent from this source baseline; generic WorkObjectEntry relations are not a substitute.

This is static DDL/application-source inspection. No test suite or database reproduction was run. No source, migration, schema, API or runtime state was changed. Independent review remains required.


### Complete MCP registration and frontend REST contract surface — bounded reconciliation (2026-12-14)

**Source baselines:**
- `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.
- `Idevance/ai-pm-frontend` `main` @ `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c` (latest commit listing at audit time).

#### MCP server registration

- Fetched `crates/pm-mcp/src/server.rs` (blob `71763a8e27996a7a8ce056fae340878a85669f2a`) and enumerated all 26 `#[tool(name = ...)]` declarations in the server router.
- The registered set includes Task execution/context, technical design submission, knowledge document proposal/confirm/veto, discovery collection, interaction/command reporting and Run operations. It contains no Requirement create/revision/submit/confirm/reject/Owner assignment tool and no WorkPackage mutation tool.
- The MCP service is mounted by `apps/pm-api/src/routes.rs` under `/mcp`; the authenticated router wraps the nested service. The server file documents stateless Streamable HTTP JSON mode. The tool list is a complete enumeration of this server module at the pinned commit, not a claim about unrelated external MCP servers.
- `crates/pm-mcp/src/tools.rs` (blob `8c819a230c5bc279f2ae15b51df46c2bddffb6f2`) remains the function layer. Existing human-only knowledge confirm/veto tools are not Requirement confirmation tools and must not be conflated with Requirement authority.

#### REST / frontend contract representation

- Requirement REST is mounted through `apps/pm-api/src/pm_requirements.rs` (blob `6665cdd49e1c5870ec30a18995ac0a1c5628e6e6`) and merged by the main route table. This is the authoritative Rust adapter over `pm-application::requirement` and its acceptance/traceability services.
- Frontend `src/api/requirements.ts` (blob `9758010b9a21c8bfe6dae179f7ed905ef37b5a52`) manually declares Requirement core, Revision, Confirmation, Source Input and Acceptance Criterion TypeScript interfaces and constructs REST requests. `src/api/requirement-read.ts` (blob `a4b4b34e739db93d313d7c5690c55b8675ef8741`) separately declares review queue, derived Requirement baseline and impact read-model interfaces.
- Frontend `packages/contracts/README.md` (blob `970241c785f94178b7472e67df92f9ab08af6cb0`) says `@digua/contracts` contains generated backend contract artifacts for ErrorCode/ErrorMessages and PermissionCode/PermissionDescriptions only; `packages/contracts/src/index.ts` exports those modules. It is not a generated REST DTO SDK.
- In the inspected backend root tree and code search, no AI-PM OpenAPI generator/artifact was found (`utoipa` search yielded only an unrelated documentation mention; no `openapi.json` match). This is bounded repository search evidence, not proof that no external API catalogue exists.
- Consequence: Requirement REST request/response DTO compatibility is currently maintained across Rust application/adapter code and handwritten frontend TypeScript, rather than one generated OpenAPI/SDK source. The frontend interfaces are a client-side contract mirror, not independent authority. A full field-by-field automated compatibility matrix was not run in this tranche.

#### Disposition

1. MCP registration is now enumerated at server-router level: 26 tools, no Requirement lifecycle or WorkPackage mutation tool.
2. Requirement lifecycle remains on REST/application authority; MCP Task context is a consumer projection, not an alternate Requirement write path.
3. The frontend's generated contracts package covers error/permission vocabularies, not Requirement REST DTOs; Requirement DTOs are hand-maintained in per-domain API modules.
4. No OpenAPI-based generated REST SDK was found in the inspected backend/frontend surfaces. Treat this as a documentation/contract-maintenance risk, not proof of a concrete wire incompatibility.

Static source inspection only; no compatibility tests or test suites were executed. No source/API/SDK code was changed. Independent review remains required.


### Issue / Risk / Blocker ID-write authorization — refreshed current-baseline disposition (2026-12-14)

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

The earlier review request's adversarial concern was based on the older pinned source snapshot and must not be carried forward as a current-source finding without revalidation. At the refreshed baseline:

- `apps/pm-api/src/issue_risk.rs` (blob `82d6c45c98d45c173c635feda862521c71a0180e`) routes all five ID-level mutations through `require_entity_write_context`: resolve Issue, cancel Issue, mitigate Risk, close Risk and clear Blocker.
- The shared guard first resolves the entity's Project through tenant-scoped `GuardQueryRepo`; missing/cross-tenant entity maps to 404. It then applies `require_project_visible` (current owning-Team visibility), followed by `require_human_decision_context`. The transition and activity write occur only after these gates.
- `apps/pm-api/tests/security_r4_regression.rs` (blob `e4b4605d029c08079152a8ba1c48f9a50d1b7fbd`) contains `r0403_issue_risk_blocker_id_write_visibility`. The test source covers successful same-Team human transitions; same-Tenant human outside the owning Team denied 404 across all five routes with no state change; cross-Tenant denials; machine-channel 403; ghost-ID 404; and no extra Activity rows on denied paths.
- This test file also states that not every combination of five endpoints × four subject categories is exercised. Preserve that explicit coverage boundary.

**Disposition:** the earlier suspected missing visibility/human gate is **not present in the inspected current baseline**. The route code and a dedicated SQLx regression test source provide strong static evidence of the correction. The test was not executed in this audit tranche, so do not report runtime PASS. The independent reviewer should reconcile the old pinned baseline finding against this later source state, inspect the commit/PR that introduced R-04-03, and verify whether the historical defect was already closed before or after the audit's pinned source baseline. No implementation change is proposed.


### TaskRun / Delivery relationship integrity — source and test reconciliation (2026-12-14)

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3` (refreshed immediately before this tranche; latest commit remained unchanged).

#### Run identity, Task and Task Revision

- The consolidated baseline `migrations/0001_baseline.sql` (blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`) defines `delivery.task_run` with primary key `id`, unique `(project_id,id)` and `(tenant_id,id)`, and composite FK `(project_id,task_id) → delivery.task(project_id,id)`. The earlier preliminary statement that Run had no Task FK was incorrect; the composite FK enforces same-Project Task ownership.
- The same baseline has partial unique indexes: one active delivery Run per Task (`queued/claimed/running`), unique `(task_id,attempt_no)` separately for delivery and review Run kinds, one Run per non-null `source_event_id`, and per-device active Run uniqueness added by migration 0053. These provide useful concurrency/idempotency protection; they do not prove every other Run snapshot relation is internally consistent.
- Migration `0042_task_revision.sql` (blob `024ad98e84e77540c31d4a52554d6c9ddf64f228`) adds `task_revision_id` to Run with a single-column FK to `task_revision(id)`. `task_revision` itself has a single-column FK `task_id → task(id)`; `task.current_task_revision_id` also has only a single-column FK to `task_revision(id)`. There is no composite constraint requiring the Task's current Revision or a Run's pinned Revision to belong to that same Task. A cross-Task Revision pointer/pin is therefore representable at the database layer.
- Normal application creation is safer: `run_dispatch/port.rs::insert_task_run` is documented to run while the Task row is locked, reads `current_task_revision_id` from that Task, fails closed when NULL, and inserts the captured ID in the same transaction. The review queue also obtains the pointer from the requested Task. This is an application write-path invariant, not a database-enforced invariant. No runtime reproduction of a mismatched pointer/pin was performed.
- Recovery links `supersedes_run_id` to another Run by single-column FK only; the DB does not assert same Task or Project. The inspected recovery path is designed to create the replacement for the locked Task, but that identity relationship is not encoded in the FK.

#### Run-scoped evidence and snapshots

- `task_repository_commit` has strong composite integrity: `(project_id,task_run_id) → task_run(project_id,id)`, `(project_id,repository_id) → project_repository(project_id,id)`, and `(tenant_id,project_id) → core.project(tenant_id,id)`. This is the strongest of the inspected Run→delivery evidence links: the Run and repository must both belong to the recorded Project, and the Project anchors the Tenant. It also has unique `(task_run_id,repository_id)`.
- `task_run_repository` uses PK `(run_id,repository_id)`, FK `run_id → task_run(id)`, and FK `(project_id,repository_id) → project_repository(project_id,id)`. It does **not** have a composite `(project_id,run_id) → task_run(project_id,id)` FK, nor a Tenant/Project composite FK for its tenant column. Thus the row can be represented with a Run from one Project and a Repository from another Project while carrying the Repository's Project ID. The inspected lease writer derives the row from the Task's repository bindings and the current claim's Project; this is a DB defense-in-depth gap, not a demonstrated reachable API exploit.
- `task_run_dependency_snapshot` (migration `0044_run_start_gates.sql`, blob `690683073a052c362ed4a1bc4e8d7c26d1e0cda6`) has only `run_id → task_run(id)` and `tenant_id → core.tenant(id)` FKs. Its `project_id`, `task_id`, `predecessor_task_id`, and `predecessor_revision_id` are not constrained to the Run's Project/Task or to an actual predecessor Revision. The writer `task_products::write_run_gate_snapshots` derives dependency edges by joining the current Task's dependency rows to predecessor Tasks in the same Project, then writes snapshots inside the claim transaction. This protects the normal path but does not make the snapshot row's tuple self-validating at DB level.
- `task_run_failure` has PK `run_id` and composite FK `(tenant_id,run_id) → task_run(tenant_id,id)`; its separate `project_id` is not part of that FK. Most inspected delivery failure writers select Project/Tenant from the Run row, but some review failure writers receive Project ID as an argument. Same-Project consistency of the failure row is therefore not fully encoded in the DB relation.
- `task_run_cleanup` is keyed by `run_id` and has FK to Run with cascade delete. This is a clean Run-owned lifecycle ledger. Migration `0054_task_run_cleanup_claim_fencing.sql` adds a fencing token and due/lease index; `run_cleanup.rs` uses `FOR UPDATE SKIP LOCKED`, a fresh token, and token-checked completion/failure updates. Application tests cover stale-claim fencing/retry/escalation paths (source inspected; not executed here).
- `task_run_event` is intentionally documented in migration 0013 as an append-only monitoring ledger with **no database-level FKs** (the migration explicitly says cross-aggregate references are application-enforced). `record_run_event` inserts via `INSERT ... SELECT FROM task_run`, deriving tenant/project/task/client from the Run rather than trusting caller values. Its tests assert idempotency, append-only UPDATE rejection, generation scope and copied dimensions. This is a deliberate application-owned event projection, distinct from the weaker ordinary FK patterns above.

#### Adjacent interaction/review references

- The baseline has several Run references that are only single-column FKs while storing independent `tenant_id/project_id/task_id` columns: `task_interaction`, `continuation`, `interaction_response`, `interaction_response_delivery`, `task_checkpoint`, `worker_command`, and `task_run_execution_authorization`. Their Run link existence is protected, but the DB does not universally prove all duplicated scope columns match the referenced Run. In contrast, `review_finding`, `acceptance_criterion_verdict`, and `governance.review_approval` use composite Project+Run FKs. Full interaction-chain tuple consistency remains a bounded follow-up item; do not infer a defect in every single-column FK without examining each writer/read path.

#### Existing test evidence (source inspected, not executed)

- `crates/pm-application/tests/run_dispatch.rs`: concurrent claims yield exactly one claimed Run; project exclusions; explicit claim behavior and other dispatch gates.
- `run_start_gates.rs`: successful claim writes dependency and Product snapshots; blocked claims do not write gate snapshots; claim/Product status race is serialized.
- `task_traceability.rs`: positive end-to-end aggregation of Task Revision, dependency, Run gate snapshot, Product link/acceptance and consultation.
- `run_events.rs`: event idempotency, append-only guard, dimensions copied from Run, claim/progress wiring.
- `run_cleanup.rs`: cleanup fencing, retries, escalation and scoped read paths.
- No inspected test in this tranche asserts that cross-Task Revision pointers, mismatched TaskRun Repository Project tuples, or mismatched dependency snapshot Task/Revision tuples are rejected. This is a test-coverage observation from the bounded inspected suites, not proof that no such test exists elsewhere in the repository.

#### Disposition

1. TaskRun→Task same-Project integrity **is DB-enforced** via the composite FK; correct the earlier preliminary note.
2. TaskRun→TaskRevision same-Task integrity is **application-path-enforced only**; current pointer and Run pin are each single-ID FKs.
3. Run→repository commit evidence has strong Project/Tenant composite integrity.
4. Run→repository baseline snapshot and Run dependency gate snapshot have weaker duplicated-scope integrity; application writers construct consistent rows, but DB constraints do not fully enforce the tuple.
5. Run failure rows bind Tenant+Run but not Project+Run; adjacent interaction rows need a dedicated tuple-level pass.
6. Run events are a deliberate append-only application-derived projection with no FK, backed by a writer that selects dimensions from the Run and positive tests.
7. The above are static source/DDL and test-source findings. No test suite, DB mutation or cross-scope runtime reproduction was run. No source/migration/schema/API code was changed. Independent review remains required.


### TaskRun / Delivery read-path and scope enforcement — follow-up (2026-12-14)

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

- `crates/pm-infrastructure/src/repo_runs.rs` implements Run list/detail with `r.tenant_id` filtering and the selected `project_visibility_predicate`; it joins Task by `t.id = r.task_id`. Because `task_run` has the composite Project+Task FK, the Task row is guaranteed to belong to the Run's Project. Failure is left-joined by Run ID; `task_run_failure` is PK by run_id.
- Run detail route `apps/pm-api/src/pm_runs.rs::task_run_detail` first obtains a visible Run via `find_run_detail`, then loads repositories. The events route first calls `run_visible` and only then calls the unscoped-by-tenant `list_run_events(run_id)`; the authorization boundary is at the route/service composition, not inside the low-level list function. This ordering should remain explicit in independent review.
- `run_repositories(run_id)` joins the Repository by both `repository_id` and `project_id`, and returns only matching repository rows. It does not additionally compare the Run's own Project ID, so it relies on the writer's Project selection and the earlier finding that `task_run_repository` lacks a composite Project+Run FK.
- `execution_read::project_run_events` and `repo_runs::run_event_summary` scope aggregate reads by Tenant+Project. The per-Run event timeline is scoped through the preceding `run_visible` check. The event ledger's no-FK design therefore has an application visibility boundary; it is not independently tenant-filtered by `list_run_events`.
- Delivery submission `delivery::submit_delivery` performs idempotency lookup, then `lock_lease(project_id,run_id,token,generation)`, then locks the Task using `lease.task_id` and the requested Project before accepting commit evidence. Commit rows are written with the request Project and constrained by composite Project+Run and Project+Repository FKs. This is a strong application + DB defense for the final delivery evidence path.
- `task_traceability::task_traceability` first checks Task ID + Tenant, then reads Revision rows by Task ID and Run gate snapshots by snapshot.task_id. It exposes the current Revision pointer as a separate ID but does not independently verify that pointer belongs to the Task. This read surface reflects the same underlying Task↔Revision pointer integrity gap identified above; a malformed snapshot tuple can also be returned for the Task ID because the snapshot table does not constrain its tuple.

**Disposition:** normal API read paths are tenant/project scoped at the repository/route boundary; low-level Run event/repository readers rely on caller sequencing. Delivery submission revalidates the lease and Task/Project before writing and the commit table has strong composite FKs. Remaining integrity gaps are chiefly in duplicated-scope snapshot tables and Task Revision same-Task ownership, not in the TaskRun→Task composite relation. This is static inspection only; no API integration test was run in this tranche.


### Task Revision write-path and immutability guard — final pinning detail (2026-12-14)

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

- `pm_write/task_revision.rs::snapshot_and_insert` reads the Task's project/tenant/revision and execution-contract fields, freezes acceptance criteria, inserts a new Revision, and updates that Task's `current_task_revision_id` in the same transaction. `pm_write/task.rs::update_task` calls it after the Task's substantive contract update; creation path also establishes the initial snapshot. The write function derives project/tenant/task identity from the Task row, rather than caller-supplied scope.
- `run_dispatch/port.rs::insert_task_run` requires the caller to hold the Task row lock, reads that Task's current pointer, rejects NULL, and stores it in the Run. `review/queue.rs` likewise obtains the pointer from the specified Task. The SQLx test `task_revision::run_pins_revision_and_survives_contract_change` verifies a Run keeps its old Revision after a substantive Task change and a later Run pins the new Revision.
- However, migration `0042_task_revision.sql` defines no UPDATE/DELETE-rejection trigger or database rule for `delivery.task_revision`. The module's “immutable” guarantee is currently “no application UPDATE write path + positive test that normal Task update appends a new row”, not a database-enforced immutable row. No direct UPDATE/DELETE attempt is covered by the inspected Task Revision tests. A future SQL writer or privileged direct SQL could alter historical snapshot content unless permissions or another external control prevents it; those controls were not inspected.
- The same migration only defines single-column relations: `task_revision.task_id → task(id)`, `task.current_task_revision_id → task_revision(id)`, and `task_run.task_revision_id → task_revision(id)`. It does not add a composite unique key `(task_id,id)` on Revision nor composite FKs tying either pointer to the same Task. The DB can therefore represent a Task A current pointer to Task B's Revision, or a Run for Task A pinned to Task B's Revision. The normal application writers derive the pointer from the correct Task row, but no negative cross-Task pointer/pin test was found in the inspected `task_revision.rs` suite.
- `task_revisions.rs::list_task_revisions` reads Revision history by `revision.task_id` and computes active by comparing each Revision ID with the Task pointer; it does not independently validate pointer ownership. `task_traceability` returns the pointer ID separately from the Task's own Revision list. These read models make the same-task invariant visible but do not repair or reject a malformed pointer.

**Disposition:** normal application write paths preserve the intended same-Task pin and append-new-revision behavior, with positive SQLx coverage. Two important database-level gaps remain: (1) same-Task ownership of current/pinned Revision is not relationally enforced; (2) Revision row immutability is not DB-enforced. These are audit findings/recommendations only; no schema or source change is authorized or made.


### Outbox event version compatibility and producer/consumer matrix — 2026-12-14

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

#### Version contract versus persisted Outbox representation

Inspected source / schema:
- `crates/kb-pc-contracts/src/events.rs` (blob `6bb8ea716a0258f2d363773c200253fafcef4aec`): the wire contract catalog contains 16 cross-domain event contracts. All currently declare `event_version = EVENT_VERSION = 1`; the catalog unit test asserts every entry is v1. It validates event names and DomainRef payload shape, not compatibility behavior between versions.
- `crates/kb-pc-contracts/src/envelope.rs` (blob `41985062a67a91c4ba8ae553572e821709ef0642`): `EventEnvelope` defines `event_version`, but `EventEnvelope::new` hardcodes it to 1. Repository search found the type definition and re-export; no production Outbox writer/consumer use was found in the inspected source.
- `migrations/0001_baseline.sql` (blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`): `integration.outbox_event.schema_version` is `integer NOT NULL DEFAULT 1`.
- `crates/pm-application/src/outbox.rs` (blob `e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e`): both project and team append APIs insert event type, aggregate, payload and idempotency key, but do not bind either `schema_version` or the contract's `event_version`; the database default supplies 1. Runtime `EventSpec.event_version` is declared but no use of it in the inspected write path was found.
- `crates/pm-infrastructure/src/outbox.rs` (blob `b15f9e990ec9eab658734da0bed72ff208954375`): claim reads `schema_version` into `ClaimedOutboxEvent`.
- `crates/pm-infrastructure/src/outbox_worker.rs` (blob `7578ec703144cbb16040f72ebf98ed85ff45ee94`): `dispatch_once` selects a handler solely by `event_type`; it does not inspect `event.schema_version`. The catalog consistency assertion compares registered handler names with runtime `has_handler` entries, not version support.
- ADR-11 text in the envelope module describes integer `event_version`, additive-only evolution and consumers tolerating unknown versions by skipping and warning. No such unknown-version branch was found in the current dispatcher or inspected handler registration path.

**Finding:** the persisted `schema_version` and declared `event_version` are separate fields with no demonstrated mapping. They happen to start at 1, but the runtime does not currently enforce that equality or implement the documented unknown-version compatibility behavior. An event row with a known `event_type` and an unsupported `schema_version` is routed to the ordinary handler path in the inspected dispatcher. This is a static control-flow finding; no unsupported-version row was inserted and no runtime behavior was reproduced.

#### Producer / consumer presence reconciliation

The runtime catalog in `pm-application::outbox::CATALOG` is broader than the 16-event cross-domain wire catalog: it also includes Task/Delivery, Document Processing, Requirement and Design event registrations. `has_handler=false` entries are blocked by `event_is_enabled`; `register_all_handlers` plus `assert_catalog_consistent` verifies that all entries marked handled have a registered handler. That assertion does **not** verify that a producer exists or that the producer emits the contract's declared version/payload.

Confirmed in-repository production paths and consumers include:
- `intake.received`: `intake/mod.rs` writes the event; `IntakeReceivedHandler` is registered.
- `kb.analysis.requested`: intake task creation writes the routed event; `KbAnalyzeRequestedHandler` is registered.
- `kb.analysis.completed` and `kb.cognition_signal.emitted`: `kb_pc_analysis.rs` writes result events; corresponding Platform handlers are registered.
- `kb.memory.approved`: `kb_service/memory.rs` writes in the approval transaction; `KbMemoryApprovedHandler` is registered.
- `kb.document_revision.published`: `kb_service/document.rs` writes in the publish transaction; `KbDocumentRevisionPublishedHandler` calls `index_published_revision` and writes a notification. The runtime catalog comments describing the indexing consumer as future/WP-3 work are stale relative to this inspected handler implementation.
- `pc.analyze.requested`: intake signal routing writes the event; `PcAnalyzeRequestedHandler` is registered.
- `pc.change_proposed`: both `pc/proposal.rs` and a deliberately retained `PcDecisionSubmittedStub` path can write it; `PcChangeProposedHandler` is registered. The stub emits a synthetic placeholder proposal reference, so it must not be mistaken for the real proposal-producing path.
- `pc.cognition.version_published`: `pc/publish.rs` writes in the publish transaction; `PcVersionPublishedHandler` is registered.
- `projc.change_proposed` and `projc.cognition.version_published`: `projc/proposal.rs` / `projc/publish.rs` write the events; corresponding ProjC handlers are registered.
- `processing.failed`: `kb_pc_handlers.rs` failure reporting writes the event; `ProcessingFailedHandler` is registered.

Two producer-presence questions remain open:
- `pc.conflict.detected`: the runtime catalog marks it handled and enabled by default, and `PcConflictDetectedHandler` is registered. No in-repository production call was found in the bounded exact-symbol search; the wire contract names PC as producer. Confirm whether an external producer is intentionally supported or whether the runtime entry is premature.
- `pc.evidence_requested`: the runtime catalog marks it handled and enabled by default, and `PcEvidenceRequestedHandler` is registered. The inspected in-repository exact-symbol search found a test that directly inserts this event, but no production call site. Confirm whether an external producer is intentionally supported or whether this entry is premature.

Other execution notes:
- `PC_DECISION_SUBMITTED` is wired to `PcDecisionSubmittedStub`, which advances the intake task and emits the placeholder `PC_CHANGE_PROPOSED`; this is an explicit stub path, not evidence of a completed PC decision/proposal integration.
- `DocprocJobCompleted` / `DocprocJobFailed` are wired to `DocprocSettleHandler`, whose current behavior is structured logging only. This is accurately described in its source comment; do not count it as a notification/audit business consumer without further evidence.
- `PC_CONFLICT_DETECTED` and `PC_EVIDENCE_REQUESTED` both have handlers and runtime enablement, but handler registration alone does not establish a live producer path.

#### Test coverage and disposition

- `kb-pc-contracts/src/events.rs` tests the fixed 16-entry v1 catalog and DomainRef payload-reference validation; it does not test version negotiation or unknown-version handling.
- `pm-infrastructure/tests/outbox_worker.rs` and `outbox_handlers.rs` cover worker dispatch / handler idempotency scenarios from the prior Outbox tranche, but the inspected test sources do not exercise an unsupported `schema_version` against a known `event_type`.
- `intake_flows.rs` contains broad event-family integration fixtures, including direct insertion of `pc.evidence_requested`; test source was inspected, not executed in this tranche.
- No event-family runtime test suite was executed for this audit update.

**Disposition:**
1. Event-version compatibility is declared but not enforced end-to-end. The separation between contract `event_version` and persisted `schema_version`, plus the dispatcher's omission of version checks, is a confirmed static implementation gap against ADR-11.
2. Producer presence for `pc.conflict.detected` and `pc.evidence_requested` is unresolved. Do not classify either as a proven production defect until external-producer expectations are checked.
3. Existing intentional stubs and logging-only handlers must remain visibly classified as such; `has_handler=true` alone is not proof of full business integration.
4. The KB published-revision handler already invokes indexing; stale comments should be reconciled in a future authorized documentation/code cleanup, not silently treated as runtime behavior.
5. This tranche is static source / DDL / test-source inspection only. No source, migration, schema, API or runtime data was changed; no tests were executed. Independent review remains required.


### ACP intervention-chain relationship integrity — 2026-12-14

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

#### Consolidated DDL relationship shape

Inspected `migrations/0001_baseline.sql` (blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`), the current consolidated schema source for this baseline.

- `delivery.task_interaction`: `UNIQUE(project_id,id)`, `UNIQUE(run_id,event_id)`, and single-column FKs for project, task, run and tenant. `previous_chain_id` and `retry_of` are single-ID self references. No composite FK requires its Task and Run to belong to its Project or to each other.
- `delivery.interaction_response`: `UNIQUE(project_id,id)); interaction, task, run, project, tenant and responder are separate single-column FKs. The DB does not assert that the response's interaction, Task and Run form one same-Project chain.
- `delivery.interaction_response_delivery`: `UNIQUE(project_id,id)); interaction, response, run, project and tenant are separate single-column FKs. `continue_command_id` and `continuation_id` are stored without FKs in this baseline. No composite relation asserts that its interaction/response/Run belong together.
- `delivery.continuation`: `UNIQUE(project_id,id)` and `UNIQUE(run_id,generation)`; origin interaction, task, run, project and tenant are separate single-column FKs. The DB does not assert same-Task/same-Project alignment between those references.
- `delivery.worker_command`: `UNIQUE(project_id,id)`; interaction, run, task, project and tenant are separate single-column FKs. `continuation_id` has no FK in this baseline.
- `delivery.task_checkpoint`: `UNIQUE(project_id,id)` and `UNIQUE(run_id,content_hash)`; optional interaction, run, task, project and tenant are separate single-column FKs. The DB does not assert that the Run and Task belong to the recorded Project.
- `delivery.task_run_execution_authorization`: `UNIQUE(project_id,id)`; Run, optional interaction, project, tenant and author are separate single-column FKs. There is no composite Project+Run or same-Run interaction relation.

These are representable cross-reference combinations at the database layer. They are not, by themselves, evidence that ordinary application paths create such rows.

#### Normal application path checks

- `interaction::report_interaction` (blob `baec99495d5b52a94489a5103b3117cd6618b1bb`) locks and resolves the Run with `WHERE r.id = $1 AND r.task_id = $2 AND r.project_id = $3` before inserting the Interaction. The Task is joined from the Run; `task_run`'s separate composite Project+Task FK anchors that Task to the Run's Project. This normal creation path checks the triple before writing.
- `interaction::submit_interaction_response` locks the Interaction by `interaction_id + project_id`, derives `task_id/run_id` from that row, and writes the Response, Worker Command, Response Delivery and Continuation in one transaction. The ordinary REST path carries forward the already-validated Interaction lineage rather than trusting client-supplied Task/Run IDs.
- `response_delivery::create_on_response_tx` (blob `ea8aa293d6043f9afa1726eca68b02b2d791fe84`), `continuation::open_continuation_tx` (blob `7abbd58f0710931d08f2d68a9a8ed399ccf19af7`) and `worker_command::issue_command` (blob `453f912927c0bb2fa260358233d426c607d5261a`) accept separate IDs and do not independently revalidate the entire relationship tuple. In the inspected response path, their values are derived from the locked Interaction and created within the same transaction; this is application composition, not database enforcement.
- `retry_interaction` reads the prior Interaction by `id + project_id`, derives its Task/Run, and creates the retry row. This relies on the original Interaction having been created through the checked report path.
- `grant_execution_authorization` in `acp06_07.rs` (blob `7a4f11ab1413dfaa64ab97b45302b982898edec8`) accepts an optional Interaction ID but does not verify its same-Run/same-Project relation in the service function. The inspected REST route `pm_runs.rs` (blob `351468f869b745f0fc45e71699e07357eb16e1f6`) resolves the Run through `ensure_authorization_manager` and currently passes `None` for Interaction ID. No public path using a mismatched Interaction ID was found in this tranche; preserve the service-level invariant as a review item, not a demonstrated route defect.

#### Confirmed Checkpoint registration gap

- `crates/pm-mcp/src/caller.rs` (blob `79aa04ef93e4ee4dfbc4f3548fe1ac40968e1e6d`): `authorize` verifies the caller's membership/visibility for the supplied `project_id` and resolves the project's DevAgent executor. It does not bind a supplied Task or Run to that Project.
- `crates/pm-mcp/src/tools.rs` (blob `8c819a230c5bc279f2ae15b51df46c2bddffb6f2`): `report_checkpoint` calls `authorize(..., args.project_id, DevAgent)` and then forwards `args.project_id/task_id/run_id` to `register_checkpoint`. Unlike `report_interaction`, it does not call `run_context::verify_lease` or another Task/Run-to-Project lookup before the write.
- `crates/pm-application/src/acp06_07.rs` (blob `7a4f11ab1413dfaa64ab97b45302b982898edec8`): `register_checkpoint` inserts the caller-provided Project, Task and Run IDs. Its SQL derives `tenant_id` from the Project row and does not verify the supplied Task/Run belong to that Project; the function's `tenant_id` argument is bound but is not used by the SQL expression. The single-column FKs only prove that the referenced Project, Task and Run each exist.
- `worker_command::issue_continue_command` later loads the latest checkpoint using `WHERE run_id = $1` only, then places the file path/hash in the continue payload. A mismatched checkpoint row can therefore be selected by the Run's later continuation path; the reader does not independently compare checkpoint Project/Task with the Run.

**Finding:** an authorized MCP caller for Project A can submit `pm_report_checkpoint` with a Task/Run ID belonging to another Project if those IDs are known. The inspected write path can persist a row whose Project is A while its Task/Run belong elsewhere; the DB constraints do not reject that tuple. This is a reachable relationship-integrity gap in source composition, not a runtime-reproduced exploit. The downstream checkpoint reader is Run-ID-only, increasing the consequence from a merely cosmetic mismatch to possible cross-Project checkpoint metadata being included in a later Run command. No cross-project or cross-tenant reproduction was performed.

#### Test coverage and disposition

- `crates/pm-application/tests/acp06_07.rs` (blob `4b828871fb6785a40c145cf129c5d08dfe704115`) covers positive checkpoint registration/idempotency, absence of checkpoint not blocking interaction, Worker Receipt registration and execution-authorization channel behavior. The inspected checkpoint tests do not cover a Task/Run from a different Project.
- `crates/pm-mcp/tests/tools.rs` (blob `73fd6eca82c644631fd2c837d12edbf753f16d1b`) verifies tool registration and other tool behaviors; the inspected occurrence of `pm_report_checkpoint` is in the registered-tool list, not a cross-Project negative case.
- The ordinary Interaction/Response/Delivery/Continuation/Worker Command chain has application-level lineage checks in the inspected normal entry path, but duplicated scope columns and several optional child references remain weakly constrained at DB level.
- The public Checkpoint MCP entry is the concrete gap to prioritize for independent reproduction and scope validation. Execution-authorization's optional Interaction ID and all other internal tuple writers remain defense-in-depth review items unless a public mismatched path is demonstrated.

**Disposition:** static DDL/source/test-source audit only. No tests were executed, no mismatched row was inserted, and no source/schema/API code was changed. No implementation is authorized by this audit update.

- Independent adversarial review of the Checkpoint registration gap completed under [DEV-REVIEW-015 §48](../reviews/DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md); result: [§48 ACP-06 Checkpoint Cross-Scope Integrity Independent Review Result](../reviews/DEV-REVIEW-015-dev-task-027-acp06-checkpoint-cross-scope-integrity-independent-review-result-2026-12-15.md). The Confirmed Checkpoint registration gap stands with no factual error (9/9 pins match at `44bd2be6`); four calibrations registered: the row's own tenant/project pair is always self-coherent (cross-Tenant representable only in Task/Run references given known IDs), the caller needs no relation to the foreign Project, consumption delivers caller-controlled `file_path`/`content_hash` via the live inline `run_id`-only reader (`worker_command.rs:130-136`) with `(run_id, content_hash)` idempotency slot-squatting and audit misattribution, and `latest_for_run` is production-dead at this baseline so a fix must cover the inline copy. Bounded severity P2; runtime exploitability NOT VERIFIED.


## Independent review closure — ACP-06 Checkpoint cross-scope integrity (2026-12-15)

- [x] §48 independent adversarial review completed and pushed to `dev-ai-om/main`; result commit `aad2386` (result blob `a74f1d06`), §48 status commit `162d5e8`, Reports README commit `b1dbd7a`.
- [x] All 9 request-pinned AI-PM blobs verified MATCH at `44bd2be6`; every hop of `pm_report_checkpoint` → `authorize` → `report_checkpoint` → `register_checkpoint` traced at source, plus the full reader inventory (`worker_command.rs:130-136` live; `acp06_07.rs:127-140` zero production callers).
- [x] Normal Interaction → Response → Worker Command → Delivery → Continuation chain independently confirmed as deriving all child IDs from locked, Project-scoped Interactions — the checkpoint gap is not generalizable to other ACP child relations.
- [x] `grant_execution_authorization`'s optional Interaction ID confirmed without a reachable public mismatch caller (REST route derives Project from the tenant-scoped Run row and passes `None`); retained as defense-in-depth review item only.
- [x] Runtime reproduction remains prohibited and NOT VERIFIED; no tests, services or databases were used and no remediation is authorized by §48.


### Integration same-tenant cross-Project relationship reconciliation — 2026-12-14

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

#### Active migration sources checked

- `migrations/0001_baseline.sql` (blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`) contains the current squashed-base DDL for `integration.repo_import`, `integration.job`, `integration.inbound_event`, `ai.analysis_run` and `integration.project_repository`.
- `migrations/0023_repo_analysis_report.sql` (blob `246a54bec2f2b51260c7bb99897ce08fd1b8ad4f`) creates `integration.repo_analysis_report`.
- `migrations/0024_analysis_report_run_mode.sql` (blob `7045184b1c6d178a56c33bc280baae1cc061da96`) adds `run_mode/since_commit`.
- `migrations/0026_projc_formal_chain.sql` (blob `b878e59aa8a8fd6f8f6f818ca7a2fced7c303851`) adds `projc_source_id`; it does not add a Project/Repository composite FK.
- `apps/pm-api/src/main.rs` invokes `sqlx::migrate!("../../migrations")`, so these numbered SQL files are in the compile-time migrator input. The separate open migration-ledger reconciliation remains: §0.2 does not yet enumerate the current active files 0023–0062 and must not confuse reused new-chain numbers with old-chain historical labels.

#### DDL relationship findings

1. **`integration.repo_import.analysis_run_id`**
   - `repo_import` has `UNIQUE(project_id,id)`, `UNIQUE(tenant_id,id)`, and `UNIQUE(tenant_id,project_id,id)`; its project is bound to tenant by `(tenant_id,project_id)`.
   - Its analysis-run FK is only `(tenant_id,analysis_run_id) → ai.analysis_run(tenant_id,id)`.
   - `ai.analysis_run` separately has `UNIQUE(project_id,id)`, `UNIQUE(tenant_id,id)`, `(tenant_id,project_id) → core.project`, and `(project_id,event_id) → integration.inbound_event`.
   - Thus the current FK proves same Tenant but not same Project. A `repo_import` in Project A can structurally reference an Analysis Run in Project B of the same Tenant.

2. **`integration.job(project_id,event_id)`**
   - `job` has separate FKs `(tenant_id,event_id) → inbound_event(tenant_id,id)` and `(tenant_id,project_id) → core.project(tenant_id,id)`.
   - `inbound_event` has `UNIQUE(project_id,id)`, but `job` has no composite `(project_id,event_id)` FK. The two existing FKs prove same Tenant and that both rows exist, not that the event belongs to the job's Project.

3. **`integration.repo_analysis_report(project_id,repository_id)`**
   - Active migration 0023 gives separate single-column FKs: `tenant_id → core.tenant(id)`, `project_id → core.project(id)`, and `repository_id → integration.project_repository(id)`. `intake_id` is unique but has no FK in this migration.
   - `project_repository` already exposes `UNIQUE(project_id,id)` and `UNIQUE(tenant_id,project_id,id)`; the report table does not use either composite key.
   - Consequently, a report row can structurally pair Project A with a Repository belonging to Project B; unlike the first two cases, the separate tenant FK also does not bind the report's Tenant to its Project/Repository.
   - The 0024 and 0026 migrations do not close this relationship gap.

#### Production writer and consumer reconciliation

- `ingestion::submit_event` (blob `65165633c077b60055af4363c99c68f023278fd6`) inserts the inbound event and its `ai_analysis` job in one transaction, using the same `req.project_id` and the newly returned `event_id`.
- `project_import::lifecycle` (blob `ee92e94225da287610e3ce1dd5bf7014e1b8b677`) inserts `repo_import_requested` and its `repo_import` job in one transaction, using the same `project_id` and returned event ID.
- `job_queue::claim` (blob `47760472c8bb79c12aac1dd76b0cc95aea25d4bf`) joins `ai.project_ai_config` using `job.project_id`, then returns both `job.project_id` and `job.event_id`.
- `Orchestrator::handle_ai_job` (blob `e32802c3dda9a49171c7a31a05867c6459816ed1`) calls `context::start_run(job.event_id)`; it does not pass `job.project_id`. `context::start_run` (blob `7ac03f8079e89015ee379bb618a2639fb347fcd5`) resolves the actual Project from `inbound_event` and loads that Project's config, but does not re-check `enabled` or `automation_mode`. Therefore a malformed same-Tenant job row pairing an enabled Project A with Project B's event can pass the queue's Project-A claim gate and proceed using Project B's event/config. This is a potential project automation-gate bypass if a mismatched row exists; no public mismatched writer was found and no runtime reproduction was performed.
- The repo-import worker also resolves the Import from `job.event_id` but resolves the model provider using `job.project_id` (`apps/ai-pm-worker/src/main.rs`, blob `f51b6aa0f433449e680e1be07ac605a58ef63829`). A mismatched job row could therefore pair one Project's Import with another Project's model configuration. The normal lifecycle writer supplies matching IDs.
- `project_import::propose_import` (blob `e118e5b018f2c46cb3eb3d2c9fe2bfddf362fbcb`) first loads the Import by `import_id + project_id`, resolves its inbound event by the same Project, creates `ai.analysis_run` with that Project/event, and updates the Import with that new Run in the same transaction. The ordinary write path therefore preserves same-Project lineage despite the weaker FK.
- `repository::analyze_repository` (blob `1661adc6c6283a390bba63d33206eb286cce25ed`) loads the repository's Project/Tenant from `project_repository`, submits intake for that Project, and calls `analysis_report::ensure_for_intake` with the same Project/Repository and returned intake ID. `ensure_for_intake` (blob `dc66277c4f93036541b24c7b9a18f58629359a2e`) does not independently verify that the Repository or Intake belongs to the supplied Project; its normal caller derives those values consistently. Its `ON CONFLICT(intake_id)` replay path returns the existing report by intake ID without checking the supplied Project/Repository tuple.

#### Tests and disposition

- `crates/pm-infrastructure/tests/platform_schema.rs` (blob `038b912ba366fca460fb10d20c63498cc89d6ab6`) tests job uniqueness per `(event_id,job_type)`; it does not test a same-Tenant event from another Project.
- `crates/pm-application/tests/i6b_db_constraints.rs` (blob `f003d78b63dfde75271999303a7a9ce5f1b84e9f`) tests RepoImport Source/Attempt and Discovery evidence Project constraints, but the inspected test set does not test `repo_import.analysis_run_id` cross-Project binding.
- `apps/pm-api/tests/analysis_reports.rs` (blob `55db0608bcc5393ee436c6038d0878cf772ec615`) covers valid report creation, lifecycle, project-scoped list/detail and source linkage; the inspected suite does not attempt a report Project A + Repository B combination.
- Test source was inspected, not executed.

**Disposition:**
1. All three requested Integration relationship gaps are confirmed at the DDL level; normal in-repository writers inspected here currently derive matching IDs.
2. The `job` mismatch has a concrete downstream policy consequence because claim gates on `job.project_id` while the AI analysis path resolves its effective Project from `job.event_id`; classify as a static policy-bypass candidate conditional on a malformed row, not as an observed production exploit.
3. `repo_import.analysis_run_id` and `repo_analysis_report.repository_id` are same-Tenant/cross-Project or broader integrity gaps, with ordinary writers currently preserving the intended relation.
4. No source, migration, API, schema or runtime data was changed. No tests or cross-Project reproductions were executed. Any repair requires a separate authorized implementation task.


### RepoImport cancellation and approval-state convergence — 2026-12-14

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

#### Cancellation transaction and worker finalization

- `project_import::cancel_import` in `crates/pm-application/src/project_import/lifecycle.rs` (blob `ee92e94225da287610e3ce1dd5bf7014e1b8b677`) reads Import status by `import_id + project_id` **before** opening its transaction. It then updates `repo_import.status='cancelled'` with `WHERE id=$1` only: no row lock is held across the eligibility read and no status predicate protects the write.
- The same transaction marks running Source Attempts cancelled, releases the active initialization operation, writes audit and attempts to cancel the Job.
- `set_stage` in the same module does have a terminal-state predicate excluding `cancelled/failed/rejected/applied/proposed`; `fail_import` uses the same terminal-state exclusion. These guards protect intermediate progress and late failure writes.
- The successful Worker finalization path does **not** use those guards. It locks the Import only to read `draft_revision` (`SELECT draft_revision ... FOR UPDATE`), inserts the DraftVersion, then writes `status='draft_ready'` with `WHERE id=$1` and no current-status predicate. A cancellation committed while cloning/reading/model generation is in flight can therefore be overwritten by the later successful finalization. The row lock serializes the writes but does not preserve the terminal state because the locked status is never checked.
- This is a static race candidate; the author did not coordinate two transactions or reproduce it on PostgreSQL.

#### Proposal and post-approval writes

- `project_import::propose_import` (blob `e118e5b018f2c46cb3eb3d2c9fe2bfddf362fbcb`) reads `status='draft_ready'` and the draft before its later transaction. It then creates the Analysis Run, proposals and approval requests and updates Import to `proposed` with `WHERE id=$1` only. The final update does not require that the Import is still `draft_ready`. A concurrent cancel after the initial read can therefore be overwritten by proposal creation/finalization.
- `project_import::advance_import_after_decision` (blob `c721b52190f3795a4c1793b3609709db0c227dc5`) loads the Import by `analysis_run_id`, reads proposal statuses, and writes `rejected`, `applied`, or partial `proposed` without checking the Import's current status. The applied branch also changes the Project back to `planning` and writes audit.
- `supervision::decide_approval` (blob `4b142b024a77dbf6367726ed4432fc3595ed5966`) reads the Proposal/Project/Analysis Run, atomically transitions the Approval Request from pending to approved/rejected, and executes the stored command on approval. The inspected path does not check whether the parent `repo_import` is still in `proposed` state.
- `cancel_import` explicitly accepts `proposed`, and `terminate_import` is a public application operation that only accepts `proposed` before delegating to cancellation. However, cancellation updates the Import/Attempts/Job and initialization operation; it does not revoke or otherwise close the linked `governance.approval_request` rows or change their `ai.change_proposal` state.
- Consequently, a sequential path is statically reachable: terminate a `proposed` Import → Import becomes `cancelled`, but its approval requests remain pending → a later human approval can still execute the stored command → `advance_import_after_decision` can overwrite the Import state with `applied` / `rejected` / partial `proposed`. This is more than an in-flight race candidate; it is a missing parent-lifecycle check across the public terminate and generic approval paths. No runtime execution of this sequence was performed.

#### Job cancellation idempotency-key mismatch

- `start_import` in `project_import/lifecycle.rs` uses the caller's supplied `idempotency_key` for the inbound event when present; it falls back to `import_id.to_string()` only when no key is supplied.
- `cancel_import` attempts to cancel the Job using `WHERE event_id = (SELECT id FROM integration.inbound_event WHERE idempotency_key = $1)`, binding `import_id.to_string()`. It does not use the authoritative event ID resolved from the Import or event payload, nor constrain the lookup by Project/source.
- The existing test `worker_resolves_import_id_with_client_uuid_idempotency_key` confirms that the inbound event key can be a client UUID distinct from Import ID. For that supported start path, the cancellation subquery does not find the event by Import ID, so the Job is not marked cancelled by this statement.
- If the Worker has not started, `run_import_job`'s initial status check sees cancelled and returns without work, after which the still-queued Job can be completed as a no-op. If the Worker is already in flight, the unguarded successful finalization described above remains relevant.

#### Test coverage and limits

- `apps/pm-api/tests/imports.rs` (blob `a51255e2107da5738af387b92a588a27faf0ef98`) contains `cancelled_import_is_not_resurrected_by_the_worker`. It starts an Import, cancels it, and only then invokes `run_import_job`; this proves the initial status check prevents work when cancellation precedes Worker entry. It does not exercise cancellation after the Worker has passed that check.
- The same test module covers client UUID idempotency-key resolution and ordinary approval/rejection behavior, but the inspected tests do not combine client-key Import cancellation with Job cancellation, terminate a proposed Import and then approve a still-pending request, or race Worker finalization/proposal/approval against cancellation.
- Test source was inspected, not executed.

**Disposition:**
1. Confirmed static gap: `terminate_import(proposed)` leaves linked pending Approval Requests executable; generic approval does not verify the parent Import remains proposed, and post-decision advancement can overwrite cancelled.
2. Confirmed static race candidates: Worker final `draft_ready`, proposal final `proposed`, and decision advancement `applied/rejected/partial proposed` do not preserve a concurrent cancelled state. `cancel_import` also performs eligibility read and unconditional write without a shared lock/status predicate.
3. Confirmed static Job-cancellation key mismatch for Imports started with a caller-supplied idempotency key.
4. Existing cancellation regression test covers cancel-before-worker-start only; it is not evidence that in-flight cancellation is race-safe.
5. No tests or runtime reproduction were executed. No implementation, migration, API or runtime data was changed. Any correction and deterministic concurrency/fault-injection tests require a separate authorized implementation task.


### Task Revision and Work Registry writer/caller enumeration — 2026-12-14

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

#### Task Revision production write graph

- Repository search for production `INSERT INTO delivery.task_revision` found one production insertion point: `pm_write::task_revision::snapshot_and_insert` in `crates/pm-application/src/pm_write/task_revision.rs` (blob `ed9bf8c427a3924c7df5e9f5c4b1f7464fc7276f`). Other direct INSERT matches are test fixtures.
- Production callers found:
  1. `pm_write/task.rs` (blob `d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a`): initial Task creation and substantive Task contract update.
  2. `task_plan.rs` (blob `2f97f26628025cc7e4198e79628eb57c2a31bd3f`): Task Plan materialization creates the initial Revision in the same transaction.
  3. `command_executor/executor.rs` (blob `35e80e932c3970ed4b6dc899bff981586ce22ced`): command-channel Task creation paths create the initial Revision in the same transaction.
- The helper reads `project_id`, `tenant_id`, CAS revision and execution-contract fields from the Task row, freezes acceptance criteria, inserts the Revision, then updates `task.current_task_revision_id` in the same transaction. Existing callers either just inserted the Task or have already updated/locked it in the same transaction.
- Repository search found no production `UPDATE` or `DELETE` writer for `delivery.task_revision`; immutability remains an application no-write-point convention, not a database trigger guarantee.
- Repository search found no other production writer for `task.current_task_revision_id` outside the helper. Test suites directly seed Revision rows and pointers as fixtures; those are not production writers.
- The known DDL gap remains: the Task's current Revision pointer and a Run's pinned Revision are single-ID FKs, not composite same-Task constraints. The ordinary helper/Run writer derives the correct Task pointer, but the DB does not reject a cross-Task pointer/pin inserted by another writer. No negative cross-Task pointer/pin test was found in the previously inspected suites.

#### Work Registry relation production write graph

- `core.work_item_relation` has one production INSERT point: `work_item::add_relation` in `crates/pm-application/src/work_item.rs` (blob `659fb3d3feebc468220430ef4e3efb95ecbb2382`). The helper validates relation type, origin and self-link, but does not independently verify that source and target WorkObjectEntries belong to the supplied `tenant_id`.
- The only production caller found is `pm_write/task.rs` (blob `d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a`), in the Requirement-link path. It obtains both Task and Requirement WorkObjectEntries through `ensure_work_item_for_target`, passing the same Project-derived `tenant_id` and `project_id`, then creates the `implements` relation. No arbitrary relation-create API or other production `add_relation` caller was found.
- `remove_relation` has no production caller found in the bounded repository search; its use in the inspected source is test-side.
- Other production WorkObjectEntry registration/activity call sites found:
  - Task creation in `pm_write/task.rs` uses `ensure_work_item` and `record_activity`.
  - Task status transition in `work_item::on_task_transition` is called from `command_executor/transition.rs` (blob `23c30d5104a73d65ee3c8f3e6165559b25cd15e7`).
  - Task Product linkage in `task_products.rs` (blob `53fd8e692b68f4ad82268a93c37f976ce55e1eed`) calls `ensure_work_item_for_target`.
  - The Requirement-link path in `pm_write/task.rs` is the only production relation edge creator found.
- The migration 0051 tenant-integrity gap remains at the DB/helper layer. The inspected production caller supplies same-Project/same-Tenant endpoints; the generic helper itself does not enforce that invariant. No direct arbitrary user-controlled relation endpoint path was found.

#### Issue / Risk / Blocker ID-level API authorization recheck

- `apps/pm-api/src/issue_risk.rs` (blob `82d6c45c98d45c173c635feda862521c71a0180e`) contains all five ID-level write routes: Issue resolve/cancel, Risk mitigate/close, Blocker clear.
- Each route resolves the owning Project from a tenant-anchored `GuardQueryRepo` lookup (`issue_project_id`, `risk_project_id`, `blocker_project_id`) and passes the result to `require_entity_write_context`.
- `require_entity_write_context` enforces the order: entity ownership/existence in caller Tenant → `require_project_visible` for the owning Project → `require_human_decision_context`. All checks occur before calling the state-transition service.
- Create/list routes remain Project-path based and use `require_project_visible`; create routes also use the human-decision gate.
- This corrects the earlier concern that the five ID-level write routes might rely only on tenant-scoped service writes. The current route source has explicit entity-owner and Project-visibility guards. Adversarial tenant/project tests and runtime execution remain open; this source review alone does not claim those tests pass.

**Disposition:** production writer/caller enumeration is complete for the named Task Revision and Work Registry relation entry points within the bounded repository search. Existing database-level same-Task and same-Tenant relation gaps remain; normal production call paths inspected here derive consistent identities. Issue/Risk/Blocker route guards are present. Adversarial tests were not located/executed in this tranche; no code or schema changes were made.


### SEM terminal failure convergence and ACP-07 writer audit — 2026-12-14

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

#### SEM sync failure path does not converge with the normal Run failure pipeline

- `run_dispatch/sem_dispatch.rs` (blob `3d3205134f559a5545d7ad15b859f57b39678132`) classifies SEM `DeliveryFailed` / `StartFailed` as `MarkFailed(reason, false)`, and `Released` / `ReleasedUnbound` as `MarkFailed("sem_released_externally", true)`.
- `apply_sem_sync_action::MarkFailed` locks/validates the Run transition and directly updates `delivery.task_run` to `failed`, sets `outcome/finished_at/terminated_at/termination_reason`, optionally sets `sem_released_at`, inserts `delivery.task_run_failure` with category `infrastructure` and `retryable=true`, and writes an audit record.
- Unlike `run_executor::record_termination` (blob `850b28ec055dd212868609b91d3f9b7d7d07f992`), the SEM MarkFailed transaction does **not** clear `lease_owner`, `lease_expires_at`, or `lease_token_hash`; it does not append `run_finished` to `delivery.task_run_event`; and it does not call `emit_run_completed` to append the enabled `RunCompleted` Outbox event. The ordinary termination path performs all of those actions in the same transaction.
- The SEM MarkFailed path also does not update Task failure counters or transition the Task. The ordinary failure judge is expected to process terminal Run failures, but `review/failure.rs::judge_delivery_failures` (blob `a2ce5cd4973d63664b439c9b154dbe57e6b7478d`) treats **any existing `task_run_failure` row as already judged** and immediately skips it. Because SEM MarkFailed inserts that row before the judge scans it, the judge will not increment Task counters, create a retry Run, or transition the Task to failed. The SEM path's `retryable=true` evidence therefore does not enter the ordinary retry/exhaustion logic.
- Static consequence for the inspected path: a SEM Run can become terminal `failed` while its Task remains `running` with no replacement Run and no normal RunCompleted notification/event. No alternative production consumer for the SEM-created failure row was found in the inspected worker/application modules. This is a source-level control-flow conclusion, not a runtime reproduction.
- The current `crates/pm-application/tests/sem_dispatch.rs` (blob `d81b2268e59f232e5fc8228b11475572d280c155`) covers submit/retry, SEM status progression to claimed/running, cancellation release sweep and claim-vs-submit races. Its inspected test names contain no `DeliveryFailed`, `StartFailed`, or externally released failure convergence case. Test source was inspected, not executed.

#### SEM release synchronization and cancellation

- `run_executor::cancel_run` commits business terminal state and credential revocation first, then attempts SEM release when a `SemExecutionPort` is supplied. A failed release is retried by `release_terminal_round`; the REST cancellation path supplies no SEM port and relies on that worker sweep.
- `release_terminal_round` scans terminal SEM Delivery Runs with `sem_released_at IS NULL`, reads the current binding epoch, sends explicit release, and records the completion marker/audit. SEM `NotFound` and already-released states are treated as converged. The inspected tests cover both bound and unbound release compensation and idempotent repeat scanning.
- `sync_round` only scans queued/claimed/running SEM Delivery Runs. `NotFound` from `get_execution` logs and leaves the Run unchanged; it is not treated as a failure or release. This behavior is visible in source; no runtime outage simulation was performed.
- Worker assembly in `apps/ai-pm-worker/src/main.rs` runs SEM dispatch, `sync_round`, and `release_terminal_round` in the worker loop. No independent SEM Run state writer was found in the inspected paths beyond dispatch/sync and the shared Run cancellation/termination flows.

#### ACP-07 execution-authorization write/read graph

- Production grant/revoke writers are `acp06_07::grant_execution_authorization` and `revoke_execution_authorization` in `crates/pm-application/src/acp06_07.rs` (blob `7a4f11ab1413dfaa64ab97b45302b982898edec8`). Repository search found their only production caller in `apps/pm-api/src/pm_runs.rs` (blob `351468f869b745f0fc45e71699e07357eb16e1f6`); remaining callers are application tests.
- The REST handler first calls `ensure_authorization_manager`: require trusted human decision context, resolve the Run within the caller Tenant, then require Tenant owner or Project owner. The resolved Project ID is passed to the application writer. The application grant and revoke functions independently reject non-`TrustedHuman` caller scope before writes.
- Grant derives the stored `tenant_id` from `core.project` using `project_id`; the passed `tenant_id` parameter is bound but not referenced by the SQL statement. The application helper itself does not independently verify that `run_id` belongs to the supplied `project_id`. The current REST caller derives Project from the Run, so the inspected normal route supplies a matching pair; direct service-level cross-Project negative coverage was not found.
- The active baseline DDL for `delivery.task_run_execution_authorization` has independent FKs to Tenant, Project and Run, but no composite `(tenant_id,project_id)` Project FK or `(project_id,run_id)` Run FK. A malformed row can therefore encode mismatched scope if inserted through a future/direct writer. `revoke_execution_authorization` matches the full tenant/project/run tuple.
- `recovery::reacquire_lease` (blob `ce9ddcffd6dc82cdfa31999a93ff67695383ca8d`) checks an expired Run's authorization using the exact `tenant_id + project_id + run_id` tuple and requires `revoked_at IS NULL AND expires_at > now()`. It locks the Run and enforces `start_wait`, stable Client identity, Deadline and a persisted responded Interaction before incrementing lease generation, rotating token hash, rerouting issued/delivered commands, and auditing in one transaction.
- `worker_command::issue_continue_command` (blob `453f912927c0bb2fa260358233d426c607d5261a`) selects the authorization ID for its payload by `run_id` alone. The actual expired-Deadline gate in Recovery is stricter and uses the full tuple; the payload lookup is therefore a weaker read predicate and should be reviewed together with the missing composite DDL constraint.
- `worker_command::ack_command` checks an acked receipt's schema and requires `receipt.run_generation` to equal the Run's current generation. `reacquire_lease` records `reacquired_generation` and reroutes non-terminal commands without changing command identity/payload. The existing recovery tests cover same-Run generation increment, stale-generation fencing, terminate-before-continue and late ACK generation fencing.
- `acp06_07::register_checkpoint` is a separate ACP-06 writer, called by MCP `report_checkpoint` and the worker-receipt path. Its DDL also has independent Tenant/Project/Task/Run FKs rather than composite scope FKs; its helper derives Tenant from Project. This remains a related duplicated-scope constraint issue, not an execution-authorization writer.
- `crates/pm-application/tests/acp06_07.rs` (blob `4b828871fb6785a40c145cf129c5d08dfe704115`) covers grant/revoke gating and non-human explicit grant rejection, but the inspected suite has no cross-Project Run grant or mismatched tenant/project/run negative case. Tests were inspected, not run.

**Disposition:**
1. Confirmed source-level convergence defect candidate: SEM MarkFailed inserts a retryable failure row before the failure judge; the judge's existing-row short-circuit then suppresses retry/task-failure processing. It also bypasses normal terminal lease revocation, Run event and RunCompleted production.
2. Confirmed scope-hardening gap: ACP-07 DDL has only independent FKs; the current REST path derives correct Project from Run, but the application helper and the continue-payload lookup do not independently enforce the full tuple.
3. Normal SEM cancellation/release compensation and Recovery generation fencing are present in the inspected source; the listed test sources cover positive cancellation/release and recovery fencing, but SEM failure convergence and ACP-07 cross-scope negative cases are absent from the inspected suites.
4. No tests were executed, no runtime database reproduction was performed, and no source/schema/API/runtime changes were made. Any correction requires a separately authorized implementation task.


### Delivery Run successful terminal path after SEM migration — 2026-12-14

**Exact source baseline:** `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

#### Bounded production-writer search

- `crates/pm-application/src/run_executor.rs` (blob `850b28ec055dd212868609b91d3f9b7d7d07f992`) explicitly documents that the local process-execution half, including spawn/poll/terminate, has been removed after the SEM channel migration. The remaining module implements business cancellation and `record_termination`; the latter handles cancellation/timeout/failure, not successful completion. Line-range fetch of the complete file confirms no `finish_run` implementation remains in this module.
- `crates/pm-application/src/run_dispatch/sem_dispatch.rs` (blob `3d3205134f559a5545d7ad15b859f57b39678132`) maps SEM `Bound/Delivering/DeliveryReceived/Starting → claimed`, `Running → running`, `DeliveryFailed/StartFailed → failed`, and `Released/ReleasedUnbound → failed`. There is no success action in `classify_sem_state`; unrecognized states become `NoOp`.
- `crates/pm-application/src/delivery/mod.rs` (blob `329995210c622d4bedc7daa8473df5af1a459775`) records repository commits, updates Run-level integration metadata, transitions the Task to `submitted`, audits `delivery.submitted`, and emits `DeliverySubmitted`. The inspected delivery submission function does not transition the Delivery Run to a terminal status.
- `crates/pm-application/src/review/worker.rs` (blob `91ec3f4e301dec052e2d79ee0417aef9b5de475d`) writes `status='succeeded'` only for `run_kind='review'`. Its review timeout path writes Review Run `timed_out`; it does not finalize the associated Delivery Run.
- `crates/pm-application/src/review/decide.rs` (blob `cd8ccb9646112077edd26de5657b18617bf06094`) advances the Task to `changes_requested`, `completed`, or approval waiting and emits review/knowledge events. The inspected `advance_after_review` / `complete_task` paths do not update the referenced Delivery Run.
- Repository-wide code search for `status='succeeded'`, `outcome='succeeded'`, `RunStatus::Succeeded`, and `finish_run` found the production Review Run success writer and test fixtures, but no Delivery Run success writer in the current source search. The application source directory inventory confirms there is no separate `run_executor/` submodule directory containing an alternate finalizer.

#### Potential lifecycle consequence

- Delivery Run active uniqueness includes `queued/claimed/running`. If a successful SEM execution has no other path that terminalizes its Delivery Run, that Run remains active even after the Task is `submitted` or later `completed/changes_requested`.
- A subsequent Delivery Run for the same Task can then conflict with the active-Run uniqueness invariant. This is a potential retry/rework blocker, conditional on SEM's actual successful-execution protocol and any writer outside the inspected repository scope.
- The current SEM sync mapper does not identify a successful infrastructure state; a SEM `Released` state is explicitly treated as failure, not success. Do not reinterpret release acceptance as successful task execution without checking the SEM contract.
- This issue is distinct from the SEM MarkFailed convergence defect above: one concerns the missing success terminal path; the other concerns the failure evidence short-circuit and missing normal failure effects.

#### Tests and disposition

- `crates/pm-application/tests/sem_dispatch.rs` (blob `d81b2268e59f232e5fc8228b11475572d280c155`) covers SEM submission, retry idempotency, status progression to claimed/running, release compensation, and claim-vs-submit races. The inspected test inventory has no SEM successful-completion state mapping or Delivery Run terminalization/rework case.
- `crates/pm-application/tests/outbox_events.rs` covers the ordinary RunCompleted producer contract, but the inspected tests invoke the normal cancellation path and do not exercise SEM success.
- Test sources were inspected, not executed. No SEM server contract was fetched in this tranche, no success state was injected, and no Task rework/new-Run attempt was reproduced.

**Disposition:** bounded source search did not locate a production Delivery Run success terminal writer after the local executor path was removed. The SEM mapper has no success action, and delivery/review submission paths inspected do not finalize the Delivery Run. This is a high-priority independent-review candidate, not yet a final product-contract verdict. The reviewer must trace the SEM server's authoritative success signal and reproduce submit → review → changes_requested → new Delivery Run on disposable PostgreSQL before any correction is proposed.


### Partial Task Plan materialization can omit dependency edges — 2026-12-14

**Exact AI-PM source baseline:** `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

#### Source path and invariant

- `crates/pm-application/src/task_plan.rs` (blob `2f97f26628025cc7e419e79628eb57c2a31bd3f`) exposes `MaterializeRequest.task_keys: Option<Vec<String>>`; its documented contract explicitly allows materializing only a selected subset of an approved revision.
- `validate_plan_tasks` requires every `depends_on` key to reference an earlier task in the full revision. This validates the proposed graph, not the selected subset's materialization closure.
- `materialize_plan` builds `key_to_task` from tasks already materialized for the revision, then loops only over `selected` tasks. When inserting a selected task's dependency edges, it inserts an edge only if `key_to_task.get(dep)` returns a Task ID. If the upstream task is in the approved revision but is neither already materialized nor selected in this call, the lookup returns None and the code silently skips the edge. No error or deferred-edge record is produced.
- `prepare_handoff` in the same module counts incomplete upstreams by joining only persisted `delivery.task_dependency` rows. It does not re-read the approved plan revision's `depends_on` graph or compare persisted edges against that graph. Therefore a skipped edge is invisible to the handoff gate.
- This is not limited to a theoretical malformed plan: a valid plan with A first and B depending on A, materialized with `task_keys=[B]` while A is not yet materialized, creates B without A→B. B can then pass the dependency portion of `prepare_handoff` once it is otherwise made ready. If A is materialized later, the existing-B branch skips it and does not backfill the missing edge. This consequence follows from the inspected control flow; no runtime reproduction was performed.

#### Test coverage

- `crates/pm-ai/tests/plan_decomposition.rs` (blob `54541a62de92d04d5aaf3a3c8adff5be4e74ef12`) has the full-chain test `full_chain_plan_approve_materialize_ready_handoff`: it materializes all tasks (`task_keys: None`), asserts the two expected dependency rows, and verifies a downstream Task is blocked when its persisted upstream is incomplete.
- The inspected test file has zero `task_keys: Some(...)` calls. Its handoff assertions cover a Task with no upstream and a Task whose dependency edge exists; they do not cover a dependent-only subset, later upstream materialization, or plan-graph versus persisted-edge parity.
- Test source inspected only; no test suite was run.

#### Disposition

**Confirmed source-level correctness gap:** partial materialization can omit a required dependency edge, and the handoff gate trusts the incomplete persisted edge set. This can allow a selected downstream Task to reach execution before its declared upstream Task is materialized/completed. The exact behavior should be reproduced by the independent reviewer on disposable PostgreSQL.

No code, migration, test, API or runtime changes were made. A fix requires a separately authorized implementation task. Candidate design choices (not selected here): reject a selected subset whose required upstreams are not yet materialized; materialize the dependency closure; or persist unresolved plan-level dependency edges and reconcile them before readiness/handoff. Do not choose among these during this audit.


### SEM callback ingress and process-exit observation boundary — 2026-12-14

**Exact AI-PM source baseline:** `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`. **SEM documentation baseline:** `Idevance/sem` `main` as fetched 2026-12-14; its architecture README explicitly labels the active architecture set as documentation-only / convergence in progress, not an implementation authorization or production contract.

#### AI-PM inbound callback surface

- `apps/pm-api/src/routes.rs` (blob `8e9acbd505b4319feac18c89639fa7784958e193`) merges `pm_execution::router()` for execution read surfaces. The route inventory in `apps/pm-api/src/pm_execution.rs` (blob `107152b3d249f06875881165867e7a67ce7718e5`) contains GET-only waiting, overview, run-events, agents, collaboration, authorization, commands, continuation and commits endpoints. No SEM callback ingress route is present in that router.
- Bounded source search for `harness.process_exited`, `ProcessExited`, `SemCallback`, and SEM callback route names found no AI-PM application/API callback handler in the inspected source baseline. Matches were documentation or SDK test fixtures, not a production handler.
- `crates/pm-application/src/sem_execution.rs` (blob `fd2da676d62d84709b5a9b43bcd7f78456f85a25`) defines only Platform→SEM `submit_execution`, `get_execution`, and `request_release` operations. It has no callback event or Inbox port.
- `crates/idevance-sem-sdk/src/lib.rs` describes a client-only SDK and explicitly excludes callback server, Outbox access, SQL and business logic. The Platform must therefore implement its own callback ingress/Inbox if the bilateral callback direction is adopted.
- The current AI-PM `sync_round` in `run_dispatch/sem_dispatch.rs` polls only the SEM infrastructure snapshot and maps `Bound/Delivering/Starting` to `claimed`, `Running` to `running`, `DeliveryFailed/StartFailed` to `failed`, and `Released/ReleasedUnbound` to failure. It has no process-exit observation input or success action. This source finding is consistent with the absence of a callback handler, but it is not proof that a future callback implementation is impossible.

#### Cross-repository contract status and lifecycle authority

- `Idevance/sem/README.md` describes the intended boundary: AI-PM owns business Run/Task state; SEM reports infrastructure delivery/process/cleanup facts through an AI-PM-owned callback endpoint. The same README says architecture migration is in progress and does not declare a production SEM implementation complete.
- `docs/architecture/server-execution-management/README.md` in `Idevance/sem` labels the architecture set “documentation only”; its protocol and lifecycle documents remain drafts. The Platform–SEM execution message protocol draft lists Runner→SEM `harness.process_exited` as an exact process-exit observation and describes SEM→Platform callback events. These are design evidence, not proof that the callback contract has been frozen or deployed.
- The protocol draft's three-lifecycle model keeps Task, AI-PM Run/attempt, and SEM infrastructure Execution distinct. SEM release and Runner process exit are not equivalent to Task or Run success. Therefore the earlier §29 concern must not be resolved by treating SEM `Released` as successful business completion.
- Current AI-PM delivery submission `pm_submit_result`/ `submit_delivery_with` writes integration facts and advances Task to `submitted`; the inspected code does not set the Delivery Run to `succeeded`. Review processing terminalizes its Review Run, not the associated Delivery Run.
- `crates/pm-application/tests/review.rs` (blob `1b6bf126844ab723935a832119fb806e331ff7d1`) has a direct test fixture that manually updates the seeded Delivery Run to `status='succeeded', outcome='succeeded'` before inserting a subsequent Delivery Run, with the comment that the original Delivery Run would otherwise remain active and block insertion. This is useful corroborating test evidence, but the fixture's direct SQL update is not a production writer.
- Accordingly, §29 remains a high-priority source-level gap candidate: the current Platform integration lacks a visible process-exit callback path and no production Delivery Run success writer was found in the inspected paths. Whether the final Run success transition belongs to an authenticated callback, another Platform worker path, or a future bilateral protocol remains unresolved until the SEM contract is frozen and the complete production writer graph is independently reviewed.

#### Disposition

1. Confirmed bounded source finding: the current AI-PM SEM adapter is outbound-only and the inspected API router has no SEM callback ingress; no process-exit observation handler was found.
2. Confirmed bounded source finding: SEM status polling does not provide a successful business Run transition; `Released` is infrastructure release, not success.
3. Corroborating test evidence: a review test directly sets the Delivery Run to succeeded to permit another Delivery Run, indicating the active-run constraint matters; this fixture does not prove a production path exists.
4. Contract caveat: SEM's current README and architecture baseline explicitly describe ongoing migration / documentation-only drafts. Do not treat draft callback semantics as a frozen production contract or invent a success transition from infrastructure state.
5. No tests were executed, no runtime callback was sent, and no source/schema/API changes were made. Any implementation requires a separately authorized task.


### Task Plan partial-materialization REST reachability — 2026-12-14

**Exact AI-PM source baseline:** `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

- `apps/pm-api/src/pm_plans.rs` (blob `69cc493290293c8064e59edb4f8cde2c7b2bbbdf`) exposes `POST /v1/pm/task-plans/{plan_id}/materialize`. The handler performs plan visibility validation and passes the caller-supplied `MaterializeRequest` directly to `task_plan::materialize_plan`; it does not expand the selected keys to dependency closure or reject omitted upstream keys.
- The same router exposes `GET /v1/pm/task-plans/{plan_id}/handoff`; after plan visibility it passes the caller-supplied `task_id` to `prepare_handoff`. The application handoff check counts only persisted `delivery.task_dependency` rows and does not compare them with the approved TaskPlan revision graph.
- The existing `crates/pm-ai/tests/plan_decomposition.rs` test source (blob `54541a62de92d04d5aaf3a3c8adff5be4e74ef12`) contains four `task_keys: None` call sites and zero `task_keys: Some(...)` call sites. This count is source inspection, not test execution.
- This confirms the partial-materialization finding is reachable through the public REST adapter, subject to the existing project-visibility gate; it is not limited to an internal application call. It does not establish an authorization bypass: the issue is dependency-graph correctness.
- No API request, PostgreSQL reproduction, or test execution was performed. No source, schema, migration, API, or runtime change was made.


### TaskPlan approval transaction boundary and frozen-baseline supersession — 2026-12-14

**Exact AI-PM source baseline:** `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

#### Approval transaction boundary

- `task_plan::request_plan_approval` locks the TaskPlan row, checks `in_review`, reads the current Revision hash, inserts the `design_approval` row and commits the request in one transaction.
- `task_plan::apply_plan_decision` independently opens and commits a transaction; it locks the TaskPlan, requires a human actor, transitions the current Revision and TaskPlan status, and writes the audit record.
- The generic `design::decide_approval` path first opens an outer transaction and locks the `design_approval` row. For kind `task_plan`, it calls `apply_plan_decision(pool, ...)`, which commits its separate inner transaction; only afterward does the outer transaction call `finalize_approval` and commit the approval row.
- Therefore TaskPlan approval state and its corresponding `design_approval` terminal state are **not one atomic transaction**. If the outer finalization/audit/commit fails after the inner TaskPlan transaction commits, the plan and Revision can remain approved while the approval row remains pending. This is a confirmed transaction-boundary inconsistency window from static source; no injected failure or runtime reproduction was performed.
- The generic decision path holds the approval row lock while acquiring the plan lock in the inner transaction. Request creation acquires the plan lock before inserting a pending approval. Independent review should assess lock ordering, unique-pending behavior and possible contention/deadlock, without assuming a deadlock from source alone.
- This finding corrects the earlier tentative conclusion that approval state changes were atomic merely because each local operation uses a transaction. They are locally transactional but split across two transactions in the generic approval path.

#### Frozen baseline supersession after TaskPlan approval

- TaskPlan creation validates that an optional `source_baseline_id` belongs to the same project, and AI decomposition's `decomposition_admission` requires the selected baseline status to be `frozen` and re-evaluates the readiness gate.
- `design::supersede_baseline` can later change a frozen baseline to `superseded`; this operation does not update or invalidate TaskPlans that reference it.
- `task_plan::materialize_plan` checks that the TaskPlan is `approved` and the selected Revision is `approved`, but does not re-check the linked source baseline status.
- `prepare_handoff` checks the source TaskPlan remains `approved`, but does not check the linked baseline status. It returns the Task's `implementation_baseline_id` as context.
- Consequently a plan approved against a frozen baseline can remain materializable and handoff-eligible after that baseline is explicitly superseded. This is a confirmed missing revalidation path in the inspected code, but whether it violates intended semantics is unresolved: a frozen baseline may be an immutable historical snapshot whose later supersession should not retroactively invalidate already-approved work. The domain owner must decide whether supersession blocks new materialization/handoff, only requires reapproval, or preserves existing approved plans.
- No source changes, schema changes, tests, or runtime reproduction were performed. These findings do not authorize implementation.

#### Evidence files

- `crates/pm-application/src/task_plan.rs` blob `[verified separately in source fetch]`
- `crates/pm-application/src/design/approval.rs` blob `dfaf1aef4828511a90db9dd90a075bf3dfc817e6`
- `crates/pm-application/src/design/baseline.rs` blob `4f739a61655707133141533451c5932c148deb53`
- `crates/pm-ai/src/plan_decomposition.rs` blob `989acf8e8ce3f2adab373cab2ba94b703ea48cca`
- `crates/pm-ai/tests/plan_decomposition.rs` blob `54541a62de92d04d5aaf3a3c8adff5be4e74ef12`


### TaskPlan revision-to-materialized-Task traceability — 2026-12-14

**Exact AI-PM source baseline:** `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

- `materialize_plan` accepts an explicit `plan_revision_id`, but only if that revision is currently `approved`; it persists the exact revision ID and `plan_task_key` on each created `delivery.task`. Migration 0011 adds the partial unique index `(plan_revision_id, plan_task_key)`, making materialization idempotent per revision/key.
- When a newer revision of the same plan is approved, `apply_plan_decision` marks the prior approved revision `superseded` while the plan aggregate remains `approved`. Previously materialized Tasks remain pinned to the old revision; the approval operation does not rewrite their provenance.
- `prepare_handoff` joins Task `plan_revision_id` to its source plan, but validates only aggregate `plan.status = approved`; it does not require the Task's exact source revision to remain `approved`. Thus Tasks materialized from a now-superseded revision can remain handoff-eligible after a newer revision is approved. Whether this is intended preservation of already-authorized work or a stale-plan execution defect is a domain decision; source code alone does not settle it.
- `plan_detail` populates `materialized_tasks` using only `revisions.first()` (the newest revision), whereas `plan_progress` counts Tasks whose `plan_revision_id` belongs to any revision of the plan. After reapproval, detail and progress therefore have different scopes: the detail list can omit previously materialized Tasks while progress still counts them. This is a read-projection consistency concern, not evidence that Tasks or their provenance were deleted.
- Combined with partial materialization: for each selected Task, dependencies are inserted only on first creation. If a Task already exists, the loop adds it to `already_materialized` and continues before dependency insertion. Therefore, if downstream B was first materialized without upstream A selected, later materializing A will not backfill B→A. This statically confirms that retrying with a larger subset does not repair the missing dependency edge.
- These are source-path findings only. No runtime DB reproduction or tests were run. No implementation, migration, API, or schema change was made.

#### Evidence
- `crates/pm-application/src/task_plan.rs` blob `2f97f26628025cc7e4198e79628eb57c2a31bd3f`
- `crates/pm-application/src/design/approval.rs` blob `dfaf1aef4828511a90db9dd90a075bf3dfc817e6`
- `migrations/0011_task_plan_domain.sql` (source search confirms `uq_task_plan_revision_key`; exact blob not captured in this pass)
- `crates/pm-application/src/pm_write/task.rs` blob `d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a` (normal Task creation snapshots Task Revision; not the plan materialization path)


### TaskPlan Resplit / Revision Diff semantics — 2026-12-14

**Exact AI-PM source baseline:** `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`.

#### Confirmed implementation behavior
- `plan_decomposition::decompose` only accepts a Plan whose aggregate status is `draft`; it runs frozen-baseline/readiness admission, calls the LLM, validates the new complete task list, computes a warning-only diff against the latest eligible Revision, then creates a new draft Revision. It does not mutate materialized Tasks.
- The diff is a `Vec<String>` summary: added keys, removed keys, and updated keys (title/description/acceptance criteria/dependencies). It is not a persisted structured patch and does not itself reconcile Task records.
- Removed keys are explicitly reported as not touching their materialized Tasks. Updated keys are reported but old Tasks are not updated, cancelled, or superseded. Materializing the new Revision creates another Task for the same key because idempotency is scoped to `(plan_revision_id, plan_task_key)`, not a stable Plan+Key identity. Thus old and new Task instances can coexist; code does not encode their replacement/successor relationship.
- The LLM receives a project-wide list of existing non-cancelled/non-superseded Tasks (limited to 100), not only Tasks from this Plan. This is context supplied to the model, not a deterministic merge/preservation mechanism; unrelated plans' Tasks can enter the prompt.
- The `instructions` field is added to the prompt and stored on the new Revision. No source path was found that mechanically merges earlier human edits into the regenerated task list.
- The decomposition code's comment says resplit creates a new Revision and preserves old approved revisions; the actual Task reconciliation policy is absent from this path. Historical Task preservation is confirmed, but how old/new Task versions should relate remains a domain/API decision.

#### Test coverage qualification
- `crates/pm-ai/tests/plan_decomposition.rs` includes a test named `plan_lifecycle_and_resplit_preserves_materialized`, but the inspected body does not call `plan_decomposition::decompose`, does not execute `diff_against_current`, does not create/approve a new AI-generated Revision, and does not verify add/update/remove behavior. It verifies that an approved plan cannot be directly revised, that an approved Revision cannot be edited, and that the already materialized Task remains present; it also exercises superseding a Plan with a separate approved Plan.
- The inspected test file covers initial plan approval/materialization, dependency insertion, repeat-materialization idempotency, and baseline admission. It does not cover Revision diff semantics, duplicate Task keys across Revisions, removed Task lifecycle, or human-edit preservation through actual resplit.
- The implementation report's statement that the resplit path is covered by the named test therefore overstates what that test body demonstrates. No tests were executed in this audit; this is a test-source coverage assessment only.

#### Assessment / open domain decisions
1. Is a same-key Task in a later Revision a replacement of the old Task, a new independently executable Task, or a successor that must explicitly supersede/link the old one?
2. What happens to an old materialized Task when its key is removed from the new Revision: preserve as historical work, cancel if not started, or require a human disposition? Do not infer automatic deletion.
3. For changed keys, should new Task materialization coexist with the old Task, require explicit migration/closure, or reuse/update an existing Task under controlled revision rules?
4. Should the resplit context include only this Plan's materialized Tasks, and how should human edits be preserved or surfaced for reconciliation?
5. Add integration scenarios for real resplit (add/update/remove), old Task states (draft/ready/running/completed), repeated materialization across revisions, and handoff eligibility. Until policy is confirmed, retain the current behavior as observed rather than recommending automatic mutation.

No runtime DB reproduction or test execution was performed. No source, migration, API, or schema changes were made.

#### Evidence
- `crates/pm-ai/src/plan_decomposition.rs` blob `989acf8e8ce3f2adab373cab2ba94b703ea48cca`
- `crates/pm-application/src/task_plan.rs` blob `2f97f26628025cc7e4198e79628eb57c2a31bd3f`
- `crates/pm-ai/tests/plan_decomposition.rs` blob `54541a62de92d04d5aaf3a3c8adff5be4e74ef12`
- `migrations/0011_task_plan_domain.sql` (unique index confirmed by repository source search; exact blob not captured in this pass)


### TaskPlan / Requirement Revision provenance and Baseline-to-Requirement transition — 2026-12-14

**AI-PM source baseline refreshed:** `master` @ `44bd2be64838032f409708d817d80c7959c0ded3` (same HEAD as the preceding audit pass). The inspected source blobs are listed below. This is static source inspection only; no tests or runtime/database reproduction were performed.

#### Confirmed current implementation

1. **TaskPlan has no direct Requirement association.** `plan.task_plan` stores `source_baseline_id`; `plan.task_plan_revision` stores task-plan content and its own approval/version metadata, but no structured Requirement IDs or Requirement Revision IDs. The REST create/decompose/materialize flow exposes no direct Requirement Revision binding.
2. **The current indirect chain is Design Revision → Requirement Revision → ImplementationBaseline → TaskPlan.** `design.design_requirement` is N:M and stores both `requirement_id` and the exact `requirement_revision_id`. The application write path requires the Requirement to belong to the same tenant/project and the selected Requirement Revision to belong to that Requirement and be `approved`. Requirement links can only be edited while the Design Revision remains draft; submitted Design Revision content/links are guarded from later mutation.
3. **Baseline freezes a denormalized Requirement provenance snapshot.** `freeze_baseline` selects the Requirement/Revision pairs associated with its selected Design Revisions and writes them into JSON `content.requirements[]` with Requirement ID, exact Requirement Revision ID and version. The baseline also stores selected Design Revision IDs, Design Revision IDs/version/content hashes, ADR references, scope, acceptance criteria and repository refs; its content hash is calculated and it is frozen as an immutable snapshot. This is an indirect snapshot, not a normalized Plan↔Requirement relation.
4. **AI decomposition is Baseline-driven.** `plan_decomposition` requires a frozen source baseline, loads its JSON content and Design Revision bodies, then sends baseline/design/scope/acceptance material to the LLM. It does not create explicit Requirement links on the TaskPlan Revision.
5. **Materialization preserves Plan provenance and Baseline pointer, but not direct Requirement provenance.** Each generated `delivery.task` stores `plan_revision_id`, `plan_task_key`, and `implementation_baseline_id` copied from the TaskPlan's `source_baseline_id`. The materialization path inspected does not insert `delivery.task_requirement` rows. The ordinary Task service has a separate explicit Task↔Requirement Revision write path, but it is not invoked by TaskPlan materialization.
6. **Existing Task↔Requirement relation is revision-pinned but separate.** The ordinary `delivery.task_requirement` relation stores `requirement_id` plus `revision_id`; its normal application write path validates the Requirement and selected Revision. That relation is not automatically populated from TaskPlan/Baseline during materialization.
7. **Persistence integrity is uneven.** Migration 0010 declares `design.design_requirement` without foreign keys (the migration comment says “same task_requirement”, but that comparison is not accurate for the current task_requirement composite-FK design). The Design link's ownership/revision checks are application-level. The baseline snapshot itself is JSON and does not create normalized FK-backed Requirement references. TaskPlan's `source_baseline_id` is likewise not FK-backed in the inspected migration. This is a persistence-integrity gap, not proof that normal application writes currently cross-link records incorrectly.

#### Assessment against the confirmed target direction

The confirmed target is **Requirement-first**: a human-confirmed Requirement Revision is the normative business-need reference; Requirements can exist without a WorkPackage or TaskPlan; implementation planning later selects one or more confirmed Requirement Revisions. A separate ImplementationBaseline is not required as the normative requirement layer or mandatory intermediate object. This target decision does not mean the existing Baseline tables/services/columns have already been removed from AI-PM.

The present implementation is therefore a legacy architecture mismatch with the target direction:
- Requirement authority is present at the Design↔Requirement layer, but TaskPlan consumes it indirectly through a frozen Baseline snapshot.
- TaskPlan Revision does not explicitly pin one or more Requirement Revision IDs.
- Materialized Tasks do not inherit a structured Task↔Requirement Revision relation from the plan.
- The Baseline pointer currently carries a mixed package of Design, Requirement, ADR, scope, acceptance and repository context; simply renaming it to Requirement would lose distinctions and is not the target.

#### Recommended audit direction (not implementation authorization)

1. Treat confirmed Requirement Revisions as the direct normative input to future WorkPackage/TaskPlan planning; support multiple Requirements where a delivery outcome spans them.
2. TaskPlan Revision should carry an explicit, immutable list of Requirement ID + exact Requirement Revision ID references (or an equivalent normalized relation), rather than relying on an ImplementationBaseline ID to recover them indirectly.
3. Materialized Tasks should receive explicit Requirement Revision links when the task actually implements or contributes to those Requirements. Do not blindly copy every Plan Requirement onto every Task; the mapping may be many-to-many and should be explicit per Task/plan item.
4. Keep Design/ADR as separate supporting decision/design context. They may be linked as evidence or constraints, but they must not become an implicit substitute for Requirement authority.
5. Do not infer that all current Baseline payload fields should be deleted in one step. First classify each field: normative Requirement reference, Design/ADR context, implementation scope, acceptance, repository snapshot, or derived readiness metadata. Then decide which belongs on Requirement, WorkPackage, TaskPlan Revision, or a separate technical execution context.
6. Preserve historical Task provenance: a later Requirement Revision must not silently rewrite the Requirement Revision pinned by an already approved Plan Revision or materialized Task.

No source code, API, migration, schema or test changes were made. This addendum records source facts and the already-confirmed target direction; it does not authorize a migration or close DEV-TASK-027.

#### Evidence
- `crates/pm-application/src/design/technical.rs` blob `55048a32df609c1e0599620144e117d4427188ff` — Design↔Requirement link/list/unlink application paths.
- `crates/pm-application/src/design/baseline.rs` blob `4f739a61655707133141533451c5932c148deb53` — frozen Requirement Revision snapshot construction.
- `crates/pm-ai/src/plan_decomposition.rs` blob `989acf8e8ce3f2adab373cab2ba94b703ea48cca` — Baseline admission and decomposition payload.
- `crates/pm-application/src/task_plan.rs` blob `2f97f26628025cc7e4198e79628eb57c2a31bd3f` — TaskPlan request types and Task materialization.
- `crates/pm-application/src/pm_write/task.rs` blob `d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a` — ordinary Task creation path; Baseline pointer only.
- `migrations/0010_design_domain.sql` blob `6345eb367ef317da333754f1dba8fd5c268383a9` — `design.design_requirement` without FK constraints.
- `migrations/0011_task_plan_domain.sql` blob `002a4b00c3acf1283bbdfe3f54d3825a84a13726` — TaskPlan schema, source_baseline_id and Task provenance columns.


### Task ↔ Requirement Revision write/read path audit — 2026-12-14

**Source baseline:** `Idevance/ai-pm` master @ `44bd2be64838032f409708d817d80c7959c0ded3`. Static source and test-source inspection only; no tests were executed and no runtime/database reproduction was performed.

#### Confirmed write paths

1. **Direct REST Task creation is not Requirement-aware.** `POST /v1/pm/tasks` routes through `pm_write::create_task`; `CreateTaskRequest` has no Requirement ID/Revision fields and `create_task` inserts the Task without `delivery.task_requirement`. The REST surface inspected has no separate route that invokes `link_task_requirement`. The service function exists in the application crate, but a callable service function is not itself a public REST/MCP contract.
2. **The centralized pinning service exists.** `pm_write::link_task_requirement(task_id, requirement_id, revision_id, actor)` loads the Task's project/tenant, verifies that the exact Revision belongs to the specified Requirement and tenant, verifies the Requirement belongs to the Task's project, and requires `revision.state = 'approved'`. It inserts the exact Revision link idempotently and in the same transaction also creates a knowledge-document anchor when available, writes audit, registers Work Items, and records the `implements` relation. This is a useful existing primitive for a future Requirement-first flow.
3. **Discovery writeback uses the centralized service.** `crates/pm-ai/src/discovery_writeback.rs` creates each Task as draft, then calls `link_task_requirement` with the exact `approved_revision_id` selected for the Requirement, then adds dependency edges. This path is explicitly tied to one approved Requirement Revision per generated Task.
4. **Legacy batch `create_tasks` is a separate writer.** `ProjectCommand::CreateTasks` accepts one optional `requirement_key` per TaskDraft. `command_executor::create_tasks` resolves the Requirement's `current_revision_id`; if present, it inserts `delivery.task_requirement` directly with SQL rather than calling `link_task_requirement`. The function does not itself inspect the Revision state; it relies on the Requirement current-pointer invariant. Its integration test covers current pointer NULL for an unconfirmed imported Requirement (no link) and a manually seeded approved current Revision (link created), but does not test malformed pointer/state combinations. This is a defense-in-depth/consistency difference, not a reproduced exploit.
5. **TaskPlan materialization is another separate writer and does not link Requirements.** It writes Plan Revision/key and Baseline provenance plus acceptance/dependency data; the full-chain TaskPlan test asserts those fields but contains zero `task_requirement` references. No call to `link_task_requirement` occurs in the materialization path inspected.

#### Relation schema and read behavior

- The 2026-11-15 database constraint inventory records `delivery.task_requirement` with PK `(task_id, revision_id)`, composite FKs for `(tenant_id, project_id)` to Project, `(project_id, task_id)` to Task, `(project_id, requirement_id)` to Requirement, and `(requirement_id, revision_id)` to the exact Requirement Revision. This provides strong endpoint and revision-ownership integrity at the database layer.
- The PK does **not** enforce the S02 target uniqueness `(task_id, requirement_id)`. It permits the same Task to have two different Revision rows for the same Requirement. The centralized service comment itself records that the desired PK change was deferred under S02-I4. This remains a schema/semantic gap to reconcile with the Requirement-first model; historical pinning and one active execution basis per Task/Requirement must be distinguished before changing it.
- `task_read::task_detail` returns every direct `task_requirement` row with its exact bound Revision metadata. It separately obtains Design/ADR traces from the Baseline JSON snapshot.
- `requirement_read::requirement_impact` reports Task bindings and whether each bound Revision equals the Requirement's current Revision. A stale link is reported as stale; the reader does not rewrite, invalidate, or force reapproval of the Task.
- `read.rs::task_context` uses a lateral query ordered by Revision creation/version and `LIMIT 1`; when multiple Requirement links exist, the context snapshot receives only one linked Requirement body. This is narrower than the multi-link relation and Task Detail read model. A Requirement-first multi-Requirement Task contract must decide whether execution context should include all pinned Requirements or a deliberately selected subset.
- The Task detail REST read endpoint exposes the Task read model. Requirement review/baseline/impact read endpoints expose the separate Requirement views. The inspected MCP tool surface did not reveal a Task↔Requirement Revision linking operation; no claim is made that every MCP route/file was exhaustively runtime-probed.

#### Test-source coverage (not execution evidence)

- `crates/pm-application/tests/work_item.rs` includes `pinned_requirement_creates_implements_relation`: creates a Task, seeds an approved Requirement Revision, calls `link_task_requirement`, verifies the `implements` Work Item relation and idempotent replay.
- `crates/pm-application/tests/command_batch.rs` includes `create_tasks_resolves_links_and_agents`: tests unconfirmed Requirement/current pointer NULL does not link and a seeded approved current Revision does link. The test does not exercise the centralized service's rejected non-approved branch through this command writer.
- `crates/pm-ai/tests/plan_decomposition.rs` full-chain TaskPlan materialization test asserts Plan Revision/key, Baseline pointer, acceptance criteria and dependencies; it contains no `task_requirement` assertion or call. This confirms a test-coverage omission and is consistent with the inspected implementation, but the test was not run in this audit.
- No test-source evidence was found for TaskPlan materialization mapping multiple Requirement Revisions to selected Task keys, for direct REST Task creation with Requirement references (the request shape does not support them), or for multi-Requirement `task_context` behavior.

#### Requirement-first migration implications

1. Requirement Revision references must become explicit inputs to TaskPlan Revision, not inferred from a Baseline snapshot.
2. The plan content needs a per-Task mapping (or equivalent normalized relation): Plan-level Requirements are not automatically applicable to every Task. A Task may contribute to zero, one or several Requirements.
3. Materialization should pin exact approved Requirement Revisions for each mapped Task through one consistent service/transaction boundary. Do not allow the current Requirement pointer to silently substitute for a Revision selected in an approved Plan Revision.
4. Decide the intended cardinality: multiple Requirement Revisions per Task; whether a Task may pin multiple revisions of the same Requirement; and how a later Requirement Revision affects already approved Plans and materialized Tasks. The existing `(task_id, revision_id)` key currently permits multiple revisions of one Requirement per Task.
5. Update execution context reads to reflect the agreed cardinality; the current `LIMIT 1` behavior is not sufficient if all linked Requirements form the Task's execution basis.
6. Preserve existing discovery writeback semantics unless the owner chooses to unify its path with TaskPlan materialization. The direct REST Task create and legacy batch command are separate paths and should not be silently assumed to share the same Requirement contract.

#### Evidence
- `crates/pm-application/src/pm_write/task.rs` blob `d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a` — direct Task create and `link_task_requirement` service.
- `crates/pm-application/src/command_executor/executor.rs` blob `35e80e932c3970edb4dc899bff981586ce22ced` — legacy `create_tasks` direct SQL relation writer.
- `crates/pm-ai/src/discovery_writeback.rs` — exact approved Revision selection and centralized link call (re-fetch blob SHA during independent review if required).
- `crates/pm-application/src/task_read.rs` blob `eb9543832497a5601a581cb8c332390311f27bc9` — Task Detail returns direct Requirement traces and Baseline Design/ADR traces.
- `crates/pm-application/src/read.rs` — Task context uses latest linked Requirement Revision via lateral `LIMIT 1` (re-fetch blob SHA during independent review if required).
- `crates/pm-application/src/requirement_read.rs` blob `b48dd9b8af4d903e74738d27152cdf589efd454a` — Requirement impact and stale-binding projection.
- `apps/pm-api/src/pm_lists.rs` — direct Task REST route; `apps/pm-api/src/pm_tasks.rs` blob `0659da26d229a13a4b9d6b592a52a59d5cce5e01` — Task detail read route.
- `apps/pm-api/src/pm_requirement_read.rs` blob `3f105dbddfa7aa2a5a4ef64bd0f584ec61f47478` — Requirement review/baseline/impact REST read routes.
- `crates/pm-application/tests/work_item.rs` blob `824eacb25c537f70ef3f6e0f3fce92d2da14e814` — centralized link service test source.
- `crates/pm-application/tests/command_batch.rs` blob `f138716d9d0af7f1712296e63aa39aa1e9e182a8` — legacy batch writer test source.
- `crates/pm-ai/tests/plan_decomposition.rs` blob `54541a62de92d04d5aaf3a3c8adff5be4e74ef12` — TaskPlan materialization test source.
- `docs/audit/four-domain-2026-11-15/raw/inv_constraints.tsv` blob `b2f82b2ed0321156de130e30746bbb27385a9bbb` — observed composite FK and PK inventory for `delivery.task_requirement`.

No code, API, Migration, schema or test changes were made. DEV-TASK-027 remains In Progress; this audit addendum does not authorize implementation or close the task.


### TaskPlan handoff and MCP context contract — 2026-12-14

**Source baseline:** `Idevance/ai-pm` master @ `44bd2be64838032f409708d817d80c7959c0ded3`. Static source inspection only; no runtime tool invocation or test execution.

1. `task_plan::prepare_handoff` verifies Task visibility/tenant, `ready` status, approved source Plan aggregate (when `plan_revision_id` exists), completed upstream dependencies, non-empty acceptance criteria and valid repository bindings. Its returned payload contains Task/Project IDs, Plan Revision/key, `implementation_baseline_id`, acceptance criteria, repositories, dependencies and expected deliverables. It does **not** query or return `delivery.task_requirement` rows or Requirement Revision IDs/content. Therefore the current Plan handoff payload has no direct Requirement provenance field.
2. `crates/pm-mcp/src/server.rs` registers `pm_get_task_context` as a read-only tool. Its description explicitly promises the latest linked Requirement Revision, not all links. It also registers task listing/claim/progress and technical-design submission tools; the inspected server registry has no Task↔Requirement link/attach tool. The `tools.rs` TaskContextArgs contains only project_id and task_ref; it accepts no Requirement ID or Revision ID.
3. `pm_get_task_context` calls `pm_application::read::task_context`. That query returns one Requirement body through a lateral subquery ordered by Revision created_at/version and `LIMIT 1`; it does not return the exact Requirement ID/revision ID metadata alongside the content, nor all linked Requirement Revisions. The context is project-scoped, but its singular/latest semantics are not a complete multi-Requirement Task contract.
4. This creates two distinct execution-context behaviors: TaskPlan handoff payload itself carries no Requirement references; the separate MCP task-context read may supply one latest linked Requirement body if a `task_requirement` row exists. If a Task is linked to several Requirements, the MCP context silently selects one. If a TaskPlan-materialized Task has no direct link (current materializer behavior), that MCP Requirement field is absent even though the Plan's Baseline snapshot contains Requirement references in JSON.
5. The MCP server file also declares other tools beyond Task context; this review was scoped to the registered server methods and `tools.rs` request types relevant to Task/Requirement linkage. It is not a runtime enumeration of all deployed MCP tool schemas or client-visible registrations.

**Requirement-first implication:** the approved TaskPlan Revision should preserve explicit Requirement Revision references and per-Task mapping; materialization should create the appropriate direct Task links; handoff and MCP context contracts should then expose the exact pinned Requirement Revision set required for that Task. Do not fall back to a Baseline snapshot or silently substitute the Requirement's latest/current Revision at execution time. Whether all pinned Requirement bodies belong in the RunContract or only references plus a separately resolved context is an open technical design choice; the identity/revision provenance must remain exact either way.

Evidence:
- `crates/pm-application/src/task_plan.rs` blob `2f97f26628025cc7e4198e79628eb57c2a31bd3f` — `prepare_handoff` payload and checks.
- `crates/pm-application/src/read.rs` blob `45cd050aea84f59d962ad83a70d7cd279deb663c` — singular latest Requirement context query.
- `crates/pm-mcp/src/server.rs` blob `71763a8e27996a7a8ce056fae340878a85669f2a` — MCP tool registration and `pm_get_task_context` contract.
- `crates/pm-mcp/src/tools.rs` blob `8c819a230c5bc279f2ae15b51df46c2bddffb6f2` — MCP argument types and tool implementations.

No implementation, API, Migration, schema or test changes were made. DEV-TASK-027 remains In Progress.


### Requirement Revision REST / confirmation / event / DTO contract audit — 2026-12-14

**AI-PM source baseline:** Idevance/ai-pm master @ 44bd2be64838032f409708d817d80c7959c0ded3 (refreshed; unchanged). This is static source and test-source inspection only. No test command was run, no HTTP request was sent to a live service, and no database/runtime reproduction was performed.

#### 1. Current REST contract

The active Requirement REST adapter is apps/pm-api/src/pm_requirements.rs; its module header explicitly says it is a thin adapter over the unified pm_application::requirement service and that the old direct .../approve path and direct draft→approved transition are retired.

Routes observed:
- GET /v1/pm/projects/{project_id}/requirements
- POST /v1/pm/projects/{project_id}/requirements
- GET /v1/pm/requirements/{requirement_id}
- POST /v1/pm/requirements/{requirement_id}/revisions (create draft)
- PATCH /v1/pm/requirements/{requirement_id}/revisions/{revision_id} (update draft)
- POST .../{revision_id}/submit
- POST .../{revision_id}/confirm
- POST .../{revision_id}/reject
- Requirement lifecycle: withdraw, restore, archive.

The write lifecycle is therefore draft → submit → confirm/reject, not direct approval. Submit is the Markdown/Git projection binding point. The REST handler first checks Requirement→Project visibility. Confirm/reject/lifecycle additionally pass the formal human-decision channel gate before calling the application service.

#### 2. Request and response DTO facts

- CreateRequirementRequest: required code and title; optional description, requirement_type, priority, markdown, basis_finding_ids. Creation inserts the Requirement and its first v1 draft in one application transaction; it does not approve it.
- DraftRevisionRequest: required markdown; optional summary, basis_finding_ids. Update is draft-only; pending-confirmation revisions are frozen.
- Submit: no request DTO/body fields are consumed by the handler; it changes the revision to pending_confirmation, writes the submitted audit action, commits that DB transaction, then calls the Git projection binder. A pending revision with no Git binding can be resubmitted to repair the interrupted binding step; a revision already bound cannot be submitted again.
- ConfirmRevisionRequest: required expected_content_hash; both expected_row_revision and expected_current_revision_id are optional fields (serde(default) and Option).
- RejectRevisionRequest: optional reason.
- Requirement detail returns Requirement, revision history and Confirmation records; the revision DTO exposes exact revision ID/version/state, content hash and Markdown version reference.

#### 3. Confirmation authority and transaction behavior

The active confirm path is layered:
1. REST handler: Requirement visibility check, then require_human_decision_context.
2. Channel gate: accepts interactive (and off only in the explicitly restricted dev/test trust domain); rejects api_key/client-credential/service/unknown channels. It looks up the principal kind from the database and requires human.
3. Application service: require_human repeats the database principal-kind check; the service then checks active Requirement lifecycle and owning-Team active human membership through ensure_governance_authorized.
4. In one PostgreSQL transaction, it locks the Requirement and selected Revision, checks pending-confirmation state, requires a non-null Markdown version reference and matching content hash, changes prior approved Revision(s) to superseded, approves the selected Revision, moves current_revision_id, increments row_revision, inserts the requirement_confirmation(action='confirm') fact and writes requirement.confirmed audit. The transaction commits these database changes together.

Reject follows the same human/Team authority boundary and transaction pattern: pending→rejected, immutable requirement_confirmation(action='reject', reason), and requirement.revision_rejected audit. It does not move current_revision_id.

The legacy domain command ProjectCommand::ApproveRequirementRevision still exists in the serialized command enum, but the executor dispatches it to an explicit refusal. It is not an alternative confirmation route. The inspected MCP registry exposes no Requirement confirmation tool.

#### 4. Confirmed contract gap: CAS tokens are optional

The service comments describe CAS as a dual-token guard, but the public DTO makes both concurrency tokens optional and the service only compares each token when it is Some. The API integration test's successful first confirmation sends only expected_content_hash and omits both tokens. The same test later proves that a stale expected_row_revision is rejected when supplied; it does not prove that the token is mandatory. No equivalent negative test was found for omitting expected_current_revision_id.

Consequently the current contract is not an unconditional dual-token CAS. A caller can confirm a still-pending Revision using only its matching content hash even if the Requirement's current Revision moved after that draft was based. With two pending revisions based on the same prior current Revision, the later confirmation can supersede the first without detecting that its base has drifted if the caller omits both optional tokens. This is a static control-flow consequence, not a runtime reproduction or claim of an externally exploited issue.

**Recommendation for domain-owner decision:** if stale-base protection is a mandatory invariant, make both expected tokens required in the REST contract (or define one explicit mandatory concurrency token with equivalent semantics), and test missing-token rejection plus two pending sibling revisions confirmed out of order. If optional tokens are intentional for compatibility, document that the hash protects content identity only and does not protect the Requirement's current-pointer/base revision from drift.

#### 5. Audit versus Outbox event contract

The Requirement application service writes dot-separated actions to governance.audit_log (for example requirement.created, requirement.revision_drafted, requirement.revision_submitted, requirement.confirmed, requirement.revision_superseded, requirement.revision_rejected, and lifecycle actions). The REST integration test asserts several of these audit actions.

Separately, crates/pm-application/src/outbox.rs registers PascalCase event types RequirementCreated, RequirementRevisionSubmitted, RequirementConfirmed, RequirementRevisionRejected, RequirementSuperseded, RequirementWithdrawn, RequirementArchived, and RequirementBasisChanged. Every one currently has has_handler=false and enabled_by_default=false; producer text is explicitly a placeholder such as requirement.rs（留位）. The Requirement service contains no OutboxAppend production call for these transitions. Since the outbox catalog forbids production when has_handler=false, these entries are reserved catalog declarations, not active event contracts.

Therefore the existing audit record does not imply that a downstream consumer receives a Requirement lifecycle event. The current Requirement write lifecycle has transactional database audit evidence, but no active outbox event publication for downstream notification/orchestration. This is an implementation gap against the registered event-family intent; it does not mean the audit log is missing.

#### 6. Test-source coverage (not execution evidence)

apps/pm-api/tests/pm_requirement.rs contains source coverage for:
- create→draft→submit→confirm, current pointer movement, Confirmation row and audit vocabulary;
- incorrect content hash → 409;
- duplicate confirmation replay → 409;
- a stale expected_row_revision → 409 when supplied;
- second approved revision superseding the first;
- reject terminal behavior and rejection reason;
- non-member write → 404;
- AI principal calling the application confirmation service → Forbidden.

Coverage limitations observed in that test file:
- no assertion that either concurrency token is required;
- no stale expected_current_revision_id negative case;
- no sibling pending revisions confirmed out of base order;
- no assertion that Requirement transitions produce outbox rows (the current code does not call the outbox port);
- the AI-principal case calls the application service directly; the REST channel gate is established by source inspection, not by that case;
- no test was executed during this audit.

#### 7. Findings and migration implications for Requirement-first architecture

1. The current Requirement Revision REST contract already gives stable Requirement ID + exact Revision ID/version, approved state, content hash, Git Markdown version reference, and an append-only confirmation fact. These are usable primitives for direct Requirement Revision pinning in TaskPlan.
2. Confirmation must be treated as the point at which a specific Requirement Revision becomes normative. TaskPlan must capture that exact Revision ID; it must not later resolve through current_revision_id or a mutable Requirement pointer.
3. The optional CAS fields need a domain/API contract decision before TaskPlan planning relies on the guarantee that the approved Revision was based on the current Requirement state at confirmation time.
4. Requirement event catalog entries are placeholders. If downstream planning, notifications or change orchestration depend on Requirement lifecycle events, an authorized future implementation needs a real producer and handler contract; do not treat audit actions as a substitute.
5. The legacy command DTO should remain clearly marked as refused/deprecated until its wire compatibility and removal policy are decided; it must not become a second approval authority.

#### Evidence (all AI-PM source refs at the pinned HEAD)
- apps/pm-api/src/pm_requirements.rs blob 6665cdd49e1c5870ec30a18995ac0a1c5628e6e6 — routes, DTO adapter, visibility and formal decision channel calls.
- crates/pm-application/src/requirement.rs blob 57cf279321673cc5133e06515795cdd4a616a665 — request DTOs, create/draft/submit/confirm/reject service and audit writes.
- apps/pm-api/src/support.rs blob a6ca2b9a847a1cf9c5809d212814b99b4d2bfaab — trusted human-decision channel gate.
- crates/pm-application/src/approver.rs blob 8b7e9e8272f038e20de018c6e8cda300f45190a3 — owning-Team human membership authorization.
- crates/pm-application/src/outbox.rs blob e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e — reserved Requirement event catalog entries and disabled production rule.
- crates/pm-domain/src/command.rs blob 18d32f9f5dff61e16a9a5dabb739258b4d50e504 — legacy ApproveRequirementRevision command DTO.
- crates/pm-application/src/command_executor/executor.rs blob 35e80e932c3970edb4dc899bff981586ce22ced — legacy command explicitly refused.
- apps/pm-api/tests/pm_requirement.rs blob 180f9ea7688d1e534a955eee3ffb3f06e8d1b47f — REST lifecycle and guard test source.

No code, API, Migration, schema, test or database changes were made. DEV-TASK-027 remains In Progress; this addendum does not authorize implementation or close the task.

### Requirement / Task responsibility identity audit — 2026-12-14

**AI-PM source baseline:** Idevance/ai-pm master @ 44bd2be64838032f409708d817d80c7959c0ded3 (refreshed; unchanged). Static source inspection only. No tests were run and no database/runtime behavior was reproduced.

#### 1. Requirement identity, creator, revision author and confirmer are separate facts

- delivery.requirement is project-owned (project_id) and the create service writes created_by = actor.principal_id. It also writes the same actor as created_by on the initial v1 delivery.requirement_revision.
- Later create_draft writes the current caller into that Revision's created_by; update_draft permits editing only while state is draft, but does not replace created_by. Thus created_by identifies the draft's original author, not every editor. Edits are separately represented by audit actions/actor records.
- confirm_revision writes the approving principal to the transitional requirement_revision.approved_by column and also inserts the authoritative delivery.requirement_confirmation fact with human_principal_id, identity_id, action='confirm', source='rest', timestamp, content hash and Markdown version reference. Reject writes its own confirmation fact with action='reject' and optional reason. Confirmation actor is therefore distinct from the revision author.
- The Requirement detail DTO (RequirementEntry) does not expose the Requirement row's created_by or updated_by; it exposes project and lifecycle/version metadata. The Revision DTO does expose created_by and transitional approved_by; Confirmation DTO exposes the actual human confirmer/rejecter. The derived project Requirement view exposes confirmer display name but not creator.
- No individual accountable Requirement owner is written by create_requirement or exposed by RequirementEntry. Project ownership (requirement.project_id → Project → owning Team) is organizational scope, not a named person accountable for the Requirement. core.work_item.created_by is a registration/creation attribution and is not an owner/assignee field.

#### 2. Task creator and assignee are not interchangeable

- delivery.task has assignee_id, but the Task insert does not write a created_by column. CreateTaskRequest accepts optional assignee_id; UpdateTaskRequest can change it.
- The Task creation transaction records the caller in the initial delivery.task_revision.created_by, the task.create audit event actor, and core.work_item.created_by. These provide creation attribution, but the Task's primary row and TaskDetailRow do not expose a created_by property.
- assignee_id is the assigned principal, not an accountable Requirement owner. The run-dispatch policy interprets an assignee whose principal kind is dev_agent as an executable agent assignment. A human assignee can also be represented; no separate accountable_owner_id was found in the inspected Task DTO/row/detail contract.
- The Task detail's Requirement trace rows expose exact Requirement ID and Revision ID/version/state through task_requirement; this is traceability, not responsibility assignment.

#### 3. Actor-kind inconsistency in Work Item activity

The shared create_task service explicitly allows AI/Agent callers to create a Task in draft (the comment says this is intentional; AI is barred from the human draft → ready confirmation boundary). Nevertheless, the same creation transaction calls work_item::record_activity(..., actor_type='human', actor_id=actor.principal_id, ...) unconditionally. create_requirement does the same for its creation activity, while its REST handler and service do not apply a human-only gate to the create operation (they enforce project visibility; formal confirmation has the separate human gate).

record_activity accepts only human|agent, so the caller supplies the classification. The two create paths hardcode human; this can misclassify an AI/service principal as a human actor if such a principal reaches the permitted write path. This is a source-level attribution inconsistency, not a demonstrated production incident. The authoritative created_by/audit actor principal IDs remain available to resolve the principal kind independently.

#### 4. Responsibility model gap and bounded recommendations

Current facts support the following distinctions:

| Responsibility | Current source of truth | What it does not mean |
|---|---|---|
| Requirement organizational scope | requirement.project_id → Project owning Team | Not a named accountable owner |
| Requirement creator | requirement.created_by | Not the ongoing owner |
| Revision author | requirement_revision.created_by | Not the confirmer |
| Confirmation/rejection actor | requirement_confirmation.human_principal_id (+ identity/source/time/outcome) | Not the Requirement owner |
| Task creator | Initial task_revision.created_by, audit actor, Work Item registration attribution | Not the assignee |
| Task assignee | delivery.task.assignee_id | Not the Requirement owner or necessarily the Task creator |

No dedicated Requirement accountable-owner relation/field was found in the inspected Requirement DTO/service/read paths. This is a model gap only if the product's Requirement contract requires a named accountable person; it must not be filled by reinterpreting created_by, confirmer, project owner or Task assignee.

Recommendations for a later owner decision (not implementation authorization):
1. Decide whether Requirement needs a named accountable owner distinct from project/Team ownership and creator. If yes, define whether this is one principal, a Team role, or an explicit responsibility relation with history.
2. Preserve creator, Revision author, confirmer/rejecter, accountable owner and Task assignee as separate concepts. Do not map any one to another by default.
3. Correct Work Item activity actor classification to derive from the authenticated principal kind (human vs agent) rather than hardcode human; apply to both Requirement and Task creation paths.
4. Decide whether Requirement create must be human-originated. If that is a normative rule, enforce it explicitly at the REST/application boundary; otherwise document that AI may create a Requirement draft and that created_by records the actual initiating principal.
5. Expose Requirement creator and, if adopted, accountable owner in read DTOs; do not expose a misleading single owner field that conflates attribution and responsibility.

#### Evidence (AI-PM blobs at pinned HEAD)
- crates/pm-application/src/requirement.rs blob 57cf279321673cc5133e06515795cdd4a616a665 — Requirement/Revision/Confirmation DTOs, create/draft/update/confirm and read projections.
- apps/pm-api/src/pm_requirements.rs blob 6665cdd49e1c5870ec30a18995ac0a1c5628e6e6 — create/draft/confirm REST handlers and their authorization preconditions.
- crates/pm-application/src/pm_write/mod.rs blob 14b9800e11350b8ae908c8bf9ed50ddf34bc55f3 — CreateTaskRequest/UpdateTaskRequest; assignee_id is optional and mutable.
- crates/pm-application/src/pm_write/task.rs blob d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a — Task insert, initial revision, audit and Work Item creation; AI draft creation allowance; unconditional human activity label.
- crates/pm-application/src/task_read.rs blob eb9543832497a5601a581cb8c332390311f27bc9 — TaskDetailRow omits creator and exposes assignee; Task detail Requirement trace.
- crates/pm-application/src/work_item.rs blob 659fb3d3feebc468220430ef4e3efb95ecbb2382 — Work Item created_by registration attribution and actor_type-aware activity writer.
- crates/pm-application/src/requirement_read.rs blob b48dd9b8af4d903e74738d27152cdf589efd454a — Requirement review queue creator and derived Requirement confirmer projection.
- crates/pm-application/src/approver.rs blob 8b7e9e8272f038e20de018c6e8cda300f45190a3 — owning-Team active human membership authority.

No code, API, Migration, schema, test or database changes were made. DEV-TASK-027 remains In Progress.

#### 5. Supplemental schema and assignment-write checks

- Migration 0001 baseline defines delivery.requirement.created_by as nullable and does not declare a created_by FK on the Requirement table. The active Requirement service writes the authenticated actor ID, but the DB schema itself does not guarantee that the value is present or references a principal. By contrast, requirement_revision.created_by is NOT NULL and has an FK to core.principal.
- The same baseline defines delivery.task.assignee_id as nullable with only a single-column FK to core.principal(id). There is no composite project/team membership constraint on that assignment field.
- CreateTaskRequest and UpdateTaskRequest accept assignee_id. The inspected create_task and update_task service paths bind it directly into delivery.task; neither performs a target-principal existence/activity/kind/project-membership validation before the write. The FK only ensures that the principal row exists.
- The REST create/update handlers authorize the caller against the Task's project, but that is caller authorization; it does not establish that the target assignee belongs to the project or is an eligible executor. The run-dispatch policy separately requires the assignee principal kind to be dev_agent for automated execution. This later execution gate does not retroactively make the assignment write itself project-scoped.
- This is a source/schema-level assignment-integrity gap to assess, not proof of cross-project execution or unauthorized access. A future contract should explicitly state which assignment targets are valid (human project/team member, project-authorized dev_agent, or other) and enforce that rule at assignment write time. Do not conflate that validation with the separate question of Requirement accountability.

Additional evidence:
- migrations/0001_baseline.sql blob 6f1e9e59a4a539a26bf83d1826c48ddaf9fea566 — Requirement and Task table definitions; Requirement creator nullability; Task assignee FK.
- crates/pm-application/src/pm_write/task.rs blob d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a — direct assignee binding in create/update service paths.
- apps/pm-api/src/pm_writes.rs blob d4621c011e431d8cd61702d9430e9937ae58cc6f — REST caller visibility/human-channel checks, distinct from assignee target validation.
- crates/pm-application/src/run_dispatch/policy.rs blob 4bf0423408051eb6e79f92202a8ef2d3c5d1bc85 — automated execution requires assignee principal kind dev_agent.


## Targeted audit progress — Work Item status projection (2026-12-14)

Source baseline: AI-PM `44bd2be64838032f409708d817d80c7959c0ded3`.

- [x] Reconcile all six `core.work_item.target_type` values with their semantic mapping functions.
- [x] Trace Requirement create and lifecycle transitions: create-time registration exists; Withdraw / Restore / Archive do not update Work Item status or append Work Item `status_changed` activity.
- [x] Trace ADR create, submit, approval/rejection, supersede and deprecate paths: create-time registration exists; lifecycle transitions do not update Work Item status or append Work Item `status_changed` activity.
- [x] Trace Issue / Risk / Blocker create and transition paths: `domain_wiring` and `semantic_transition` perform same-transaction registration, projection update and semantic-change activity.
- [x] Reconcile Task as existing reference implementation through `on_task_transition`.
- [x] Inspect relevant test sources without executing them; distinguish source assertions from runtime evidence.
- [x] Record findings in [DEV-TASK-027 Work Item Status Projection Audit](../../capabilities/audits/DEV-TASK-027-WORK-ITEM-STATUS-PROJECTION-AUDIT-2026-12-14.md).

Confirmed source-level gaps: WI-PROJ-01 Requirement lifecycle projection; WI-PROJ-02 ADR lifecycle projection. This tranche does not authorize remediation or change DEV-TASK-027 acceptance/status.


## Targeted audit progress — RepoImport / Analysis lifecycle (2026-12-14)

Source baseline: AI-PM `44bd2be64838032f409708d817d80c7959c0ded3`.

- [x] Enumerate RepoImport production status writers across lifecycle, proposal, approval advancement and Project archive.
- [x] Trace cancellation entry check, Worker stage guard, final draft write and Attempt writers; identify mid-flight cancellation gap.
- [x] Trace cancel / propose / approval advancement expected-state predicates and transaction boundaries.
- [x] Trace initialization-operation acquire/release paths; identify missing release on applied/rejected approval outcomes.
- [x] Trace Project close interaction with proposed imports and pending approval requests.
- [x] Reconcile Analysis Run status writers and completed / succeeded vocabulary split.
- [x] Trace Analysis Report create/analyzed/failed/closed/cancelled lifecycle; identify allowed-but-unwritten cancelled state.
- [x] Trace ProjC source hard-gate failure from mark_analyzed through Outbox handlers; identify warn-and-ack behavior.
- [x] Inspect test sources only; record coverage gaps without executing tests.
- [x] Record findings in [DEV-TASK-027 RepoImport / Analysis Lifecycle Audit](../../capabilities/audits/DEV-TASK-027-REPOIMPORT-ANALYSIS-LIFECYCLE-AUDIT-2026-12-14.md).

This tranche records source-level findings only. Runtime race reproduction, remediation, Task acceptance and any implementation authorization remain out of scope.


## Targeted audit progress — TaskPlan current-baseline revalidation (2026-12-14)

Source baseline: AI-PM `44bd2be64838032f409708d817d80c7959c0ded3`.

- [x] Re-fetch current TaskPlan create / approval / materialization service paths and REST adapters.
- [x] Revalidate frozen-baseline admission against the direct Plan creation and materialization paths.
- [x] Revalidate subset materialization and dependency-edge insertion behavior.
- [x] Revalidate the TaskPlan / DesignApproval transaction boundary.
- [x] Re-fetch migrations 0010/0011 and count their table / PK / FK declarations.
- [x] Inspect current TaskPlan integration-test sources without executing them; identify missing adversarial cases.
- [x] Publish [TaskPlan Current-Baseline Revalidation](../../capabilities/audits/DEV-TASK-027-TASKPLAN-CURRENT-BASELINE-REVALIDATION-2026-12-14.md).
- [x] Independent adversarial review of TP-CUR-01…04 completed under [DEV-REVIEW-015 §44](../reviews/DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md); result: [§44 TaskPlan Current-Baseline Independent Review Result](../reviews/DEV-REVIEW-015-dev-task-027-taskplan-current-baseline-independent-review-result-2026-12-14.md). Findings TP-CUR-01…04 independently PASS; test-source coverage PARTIAL with FLOW-09 subset-test correction. Runtime reproduction and live-catalog verification remain NOT VERIFIED; no remediation is authorized.
- [x] Trace TaskPlan materialization against the ordinary Task creation side-effect contract: direct Task INSERT, Task Revision, audit, Work Item registration and Activity Timeline; record source-level finding TP-WI-01 in [TaskPlan Materialization / Work Item Projection Audit](../../capabilities/audits/DEV-TASK-027-TASKPLAN-WORK-ITEM-MATERIALIZATION-AUDIT-2026-12-14.md).
- [x] Independent adversarial review of TP-WI-01 completed under [DEV-REVIEW-015 §45](../reviews/DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md); result: [§45 TaskPlan Work Item Materialization Independent Review Result](../reviews/DEV-REVIEW-015-dev-task-027-taskplan-work-item-materialization-independent-review-result-2026-12-14.md). All three TP-WI-01 sub-claims independently confirmed at source level; impact calibrated — registry-row absence is PA-05-designed eventual registration (self-heals at the first `apply_task_transition`; the designed mark-ready step is a semantic no-op since `draft`/`ready` both map to `open`), while the `created` Activity entry and per-Task `task.create` audit are permanently missing with no backfill path. Runtime remains NOT VERIFIED; no remediation is authorized.


## Targeted audit progress — TaskPlan materialization / Work Item projection (2026-12-14)

Source baseline: AI-PM master @ 44bd2be64838032f409708d817d80c7959c0ded3.

- [x] Trace the ordinary Task creation transaction: Task row, initial Task Revision, task.create audit, Work Item registration and created Activity Timeline entry.
- [x] Trace TaskPlan materialization's direct Task INSERT and all same-transaction side effects.
- [x] Compare Work Item target allowlist, migration triggers and available self-heal helper; verify whether any automatic Task INSERT registration exists.
- [x] Inspect TaskPlan integration/e2e test sources for Work Item and per-Task audit assertions; do not execute tests.
- [x] Publish [TaskPlan Materialization / Work Item Projection Audit](../../capabilities/audits/DEV-TASK-027-TASKPLAN-WORK-ITEM-MATERIALIZATION-AUDIT-2026-12-14.md), recording TP-WI-01 as a source-level finding.
- [x] Independent adversarial review completed; result: [§45 TaskPlan Work Item Materialization Independent Review Result](../reviews/DEV-REVIEW-015-dev-task-027-taskplan-work-item-materialization-independent-review-result-2026-12-14.md). TP-WI-01 confirmed with bounded impact calibration; remediation remains a future design decision that must reconcile with PA-05's eventual-registration wiring contract.

TP-WI-01 is not a Task lifecycle status-projection finding. The separate Task status synchronizer remains intact; this tranche concerns initial Work Item registration, created activity and per-Task audit parity for the Plan materialization writer. No implementation or runtime authorization is implied.


## Targeted audit progress — Task assignment / executor authorization (2026-12-14)

Source baseline: AI-PM master @ 44bd2be64838032f409708d817d80c7959c0ded3.

- [x] Trace REST Task create/update assignee writes and caller Project-visibility gates.
- [x] Compare TaskReady's preassigned-assignee path with the stricter AI Role auto-resolution path.
- [x] Compare Run claimability's executor-kind predicate with active principal / Project Agent membership / capability qualification.
- [x] Reconcile the Task assignee FK and Project Agent registry DDL; inspect relevant test sources without execution.
- [x] Publish [Task Assignment / Executor Authorization Audit](../../capabilities/audits/DEV-TASK-027-TASK-ASSIGNMENT-EXECUTOR-AUTHORIZATION-AUDIT-2026-12-14.md) with candidate finding TA-01 and explicit runtime limits.
- [x] Independent adversarial review of TA-01 completed under [DEV-REVIEW-015 §47](../reviews/DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md); result: [§47 Task Assignment / Executor Authorization Independent Review Result](../reviews/DEV-REVIEW-015-dev-task-027-task-assignment-executor-authorization-independent-review-result-2026-12-15.md). TA-01 confirmed, bounded severity P2; 12/12 original source pins match. Manual-assignment qualification policy remains an Owner product decision; runtime exploitability NOT VERIFIED.

TA-01 is a candidate assignment-eligibility / execution-identity contract gap, not a confirmed cross-tenant or arbitrary-execution vulnerability. Intended semantics and full Runner/SEM binding must be independently adjudicated before severity or remediation is considered. No implementation or runtime authorization is implied.


## Independent review closure — Task assignment / executor authorization (2026-12-15)

- [x] §47 independent adversarial review completed and pushed to `dev-ai-om/main`; result commit `0c699d0`, §47 status commit `89771a9`, Reports README commit `c133559`.
- [x] Reconciled the source audit with the independent result: producer predicates differ across REST (none), command channel (membership-only), and TaskReady auto-resolution (strict); preassigned TaskReady fast path skips the resolver; MCP/SEM execution identity is not bound to Task assignee.
- [x] Updated [Task Assignment / Executor Authorization Audit](../../capabilities/audits/DEV-TASK-027-TASK-ASSIGNMENT-EXECUTOR-AUTHORIZATION-AUDIT-2026-12-14.md) with the producer inventory, Command Center intent evidence, inactive executor-path asymmetry, test-source additions and bounded P2 disposition.
- [x] Confirmed runtime exploitability remains NOT VERIFIED; no tests/services/database were run and no remediation was authorized.

TA-01 is confirmed as a source-level eligibility-consistency and identity-attribution gap (P2), not a demonstrated privilege-escalation or cross-tenant vulnerability. The exact manual-assignment qualification contract remains an Owner product decision.


## Independent review closure — Document Processing lifecycle (§46) (2026-12-15)

- [x] §46 independent adversarial review completed; result: [DEV-REVIEW-015 §46 DocProc Lifecycle Independent Review Result](../reviews/DEV-REVIEW-015-dev-task-027-docproc-lifecycle-independent-review-result-2026-12-15.md), result commit `5fd46c6`, blob `57798460516670ed83d2cdc5e9c1e44e351dc07b`.
- [x] Reconciled the pinned source evidence: all nine request-pinned AI-PM blobs MATCH at `44bd2be6`; DP-LC-01 job/outbox atomicity, DP-LC-02 in-flight cancellation and DP-LC-03 lease fencing all independently CONFIRMED, each P2.
- [x] Recorded independent extensions: lost completion event is not recoverable through the normal API; cancelled parse artifacts/mappings persist; stale-worker failure can clear a reclaimed worker's lease and produce another contradictory terminal event; timeout/lease settings have no enforced ordering; KB handoff has no production caller at the pinned baseline.
- [x] Updated §46 request status and Reports README; no duplicate review result was created and the original audit report was not rewritten.
- [x] Runtime scheduling/timing remains NOT VERIFIED. No tests, services or database were executed; no implementation repository was modified and no remediation was authorized.

§46 is closed as an independent source review only. DEV-TASK-027 remains **In Progress / Authorized** for its existing bounded read-only audit and `dev-ai-om` documentation scope. This does not accept the parent Task, activate DEV-TASK-031 / DEV-TASK-036, or authorize implementation.


## Independent review request — Delivery Run successful terminal path (§49) (2026-12-15)

- [x] §49 independent adversarial source review requested in [DEV-REVIEW-015 §49](../reviews/DEV-REVIEW-015-dev-task-027-domain-audit-independent-review-request-2026-12-09.md); fixed baselines: AI-PM `44bd2be6`, SEM `73e64369`. **Completed 2026-12-15**: [independent result](../reviews/DEV-REVIEW-015-dev-task-027-s49-delivery-run-success-terminal-path-independent-review-result-2026-12-15.md) (commit `4c5ccd8`, result blob `b703ec48`) — author finding CONFIRMED, zero factual errors; 8/8 author blobs verified. Definitive negative on the SEM side: no success signal exists at any layer of pinned SEM `73e64369` (16-state wire vocabulary has none; server emits only `accepted`/`release_requested`; contract bars inferring success from exit/release). Sharpenings: F-1 producible-state set disjoint from every `classify_sem_state` arm → `sync_round` permanent NoOp vs pinned server; F-2 never-terminalized Run permanently excluded from terminal-only `release_terminal_round` (dual leak: AI-PM slot + SEM release); F-3 SEM-channel Runs leaseless → MCP submit fencing Forbidden (`owner contract question`). Task `completed` + Run active co-representable (`complete_task` never checks run status); rework silently absorbed (TaskReadyHandler L0 skip / L2 23505 idempotent). Severity P2 bounded; runtime NOT VERIFIED; closes §49 only, no remediation authorization.
- Scope: establish SEM's authoritative success signal, trace its cross-repository delivery into AI-PM, enumerate every Delivery Run terminal-success writer, and reconcile Run/Task/review/rework transitions and active-Run uniqueness.
- Strictly source-only: no tests, services, database or runtime reproduction. This is a request package only; no implementation or remediation authorization.


## Targeted audit progress — Artifact delegation lifecycle (2026-12-15)

Source baselines: AI-PM `44bd2be6` (zero drift), artifact-service `c83aa1c9` (zero drift), SEM `73e64369` boundary check only (SEM main has advanced to `e242eee7`; drift recorded, pin not substituted).

- [x] Confirm §41–§49 do not cover the delegation contract; register this as the first DEV-TASK-027 delegation tranche (DEV-REVIEW-015 §50, request package only).
- [x] Trace the full production chain: viz REST human gates → `create_draft`/`decide_approval` → `ArtifactPublisher` port → `DelegatingArtifactPublisher` → `DelegatingClient::send_write` → claims/Rs256 signing → AS verifier + V10 write binding (W1–W9), with blob SHAs recorded for every cited file.
- [x] DELG-01 (P2): issuance ledger and revocation lifecycle absent on both sides — zero delegation DDL across all 66 ai-pm migrations, zero jti persistence, per-call `delegation_id = Uuid::new_v4()`, no issuance audit/outbox family, AS `DelegationRevocationChecker` production-dead with its module doc inverted relative to the actual assembly (stale-doc contradiction).
- [x] DELG-02 (P2): production wiring uses the DEV-grade pure-signing hook; `with_shared_signer` (the designed production injection point) has zero callers; the §5.1 "签发即写，写入失败即不签发" invariant is uninstantiable on the live path.
- [x] DELG-03 (P3): §3.0 issuance verification-chain gate unimplemented (`auth.rs:289` aud `None` unchanged); narrowed — claims are structurally caller-proof, so this is a documented-process violation, not a demonstrated forgery path.
- [x] DELG-04 (P3): AS route surface has no output download/archive/delete route while 3 of 15 mintable actions are routeless (`output:download` additionally has no client mint path); byte plane crosses the LMMS `FileServiceStore` outside artifact-service authorization.
- [x] DELG-05 (P3): `publish_version` is a two-delegation two-call sequence inside the open approval transaction; `expected_current_version_id: None` leaves the AS CAS anchor unexercised; the documented residual window has no reconciliation path.
- [x] Confirmed strengths recorded: caller-proof claims construction, pre-signing fail-closed target binding, three-layer TTL enforcement (≤300s), compile-time aud/purpose constants both sides, deny-by-default AS assembly, key hygiene, SEM/worker/outbox/MCP delegation-writer absence.
- [x] Publish the [Artifact Delegation Lifecycle Audit](../../capabilities/audits/DEV-TASK-027-ARTIFACT-DELEGATION-LIFECYCLE-AUDIT-2026-12-15.md) and register DEV-REVIEW-015 §50 (request package only).
- [x] §50 independent adversarial review completed 2026-12-15: [DEV-REVIEW-015 §50 independent result](../reviews/DEV-REVIEW-015-dev-task-027-s50-artifact-delegation-lifecycle-independent-review-result-2026-12-15.md) — DELG-01/02 CONFIRMED; DELG-03/04/05 NARROWED; author severity remains P2/P3 Owner-calibration candidate; corrected JWKS outage bound, Action mintability and shared delegation_id details; identified stale AS V10 blocker documentation. Runtime NOT VERIFIED; no implementation/remediation authorization.

Static source inspection only; no tests, services or databases were used; runtime behavior NOT VERIFIED. This tranche does not authorize implementation, activate DEV-TASK-020-line work, or close DEV-TASK-027.

- [x] Owner accepted the §50 severity calibration on 2026-12-15: DELG-01/02 = P2; DELG-03/04/05 = P3. Recorded in the [§50 Owner Disposition Package](../reports/DEV-TASK-027-S50-OWNER-DISPOSITION-PACKAGE-2026-12-15.md). This accepts severity only; security-design activation and remediation authorization remain separate and ungranted.


## Targeted audit progress — KB / PC / ProjC schema-to-Rust reconciliation, slice 1 (2026-12-15)

- [x] Pin the tranche to AI-PM `44bd2be64838032f409708d817d80c7959c0ded3`; do not silently refresh the fixed audit baseline.
- [x] Trace KB document revision confirmation from migration 0006 and `kb_service/document.rs`; distinguish document `draft/published/rejected` from Memory review/version vocabularies.
- [x] Trace KB Memory proposal/review/version write authority in `kb_service/memory.rs`; classify index tables as derived projections.
- [x] Trace PC object draft/revision, proposal/approval and publication paths in `pc/object.rs`, `pc/proposal.rs`, `pc/publish.rs`.
- [x] Trace the corresponding ProjC write paths and confirm separate schema/table/audit authority despite structural mirroring.
- [x] Reconfirm relationship `owner_domain` means confirmation-authority domain; PC must not act as confirmation authority for KB-owned relationships.
- [x] Publish [KB / PC / ProjC Schema-to-Rust Reconciliation — Slice 1](../../capabilities/audits/DEV-TASK-027-KB-PC-PROJC-SCHEMA-RUST-RECONCILIATION-SLICE-1-2026-12-15.md).
- [ ] Capture exact blob SHAs and line-anchored DDL evidence for ProjC migrations 0025/0026/0037; complete table-by-table PK/UNIQUE/CHECK/FK/trigger matrix.
- [ ] Complete equivalent detailed DDL-to-Rust mapping for KB Memory and PC object/proposal/version/member families.
- [ ] Reconcile every write path and DB guard, including nullable/default behavior and composite tenant/project scope constraints.

This slice is **PARTIAL**, not full schema acceptance. It is documentation-only in `dev-ai-om`; no implementation, tests, services or database were changed or executed. DEV-TASK-027 remains **In Progress / Authorized** under its existing bounded audit scope.


## Targeted audit progress — KB / PC / ProjC Schema-to-Rust deep audit, slice 2 (2026-12-15)

Fixed source baseline: AI-PM `44bd2be6` (pinned; read via `git show`; every overlapping blob SHA verified identical to Slice 1 — continuation, not a competing baseline). This tranche completes Slice 1's three open items: the ProjC 0025/0026/0037 table-by-table PK/UNIQUE/CHECK/FK/trigger matrix, the dedicated KB Memory CHECK/trigger↔Rust extraction, and the full PC/ProjC write-path + composite-scope reconciliation.

- [x] Reconcile every KB table (document, document_revision incl. 0006/0023 guard evolution, memory, memory_revision 14-CHECK + trigger whitelist, memory_ref, source, source_project, derived 0008 indexes) against its production writer set; corrected inventory includes `kb_pc_analysis.rs:507` document upsert and `:695` revision insert (both production, not test fixtures); `discovery_context.rs` hits remain test-only; MCP has no KB write bypass.
- [x] Reconcile PC (18 tables, 17 triggers + 0034 transition guard) and ProjC (18 tables; 0026 rebind fixes + 0030/0035/0036/0037) DDL against object/proposal/publish Rust chains; §51 corrected the original ProjC count from 19 to 18. ProjC remains a mechanical mirror with recorded semantic deltas plus two micro-deltas: ProjC-only unwired `conflict.rs` and differing canonical KB-shadow `doc_key` formats.
- [x] Tenant/Project isolation matrix: PC/ProjC composite `(tenant,project,id)` reference face complete; KB document_revision single-column document FK + memory_ref project-binding remain application-enforced (KB-DB-01/02 unchanged); cross-domain `ext_id` semantics for revision-level KB endpoints remain undefined (SR-02 P3), and no production KB-ext relationship writer exists at the pin.
- [x] KB Memory deep check: review CAS + single-statement approve satisfies the trigger whitelist; PENDING_REVIEW→APPROVED/REJECTED/REVISION_REQUESTED and CURRENT/SUPERSEDED/WITHDRAWN semantics DB↔Rust consistent; reviewer humanity is service-layer-only (single-writer dependency; DB does not enforce `kind='human'`); `kb.memory.approved` outbox confirmed same-transaction; MERGED is dead vocabulary.
- [x] SR-01 (P3, independently narrowed): executable PC-side `owner_domain` enforcement is absent, but the claimed production draft→proposal→publish consequence is blocked at the fixed pin by zero production callers for relationship draft/proposal paths and exact wire-key/type-set mismatch. Treat as a latent pre-wiring control gate, not a currently reachable authority violation.
- [x] SR-02 (P3, independently narrowed): `endpoint_in_scope` probes `kb.document`, while the intended `ext_id` meaning for revision-level KB endpoints is undefined; the review disproved the claim that all active KB revision-ext edges are necessarily dropped. `ext_id` is caller-supplied, document-ID fixtures traverse, and no production KB-ext relationship rows are produced at the pin.
- [x] SR-03..SR-06 (P3): reject-channel doc drift (0023 live vs document.rs "后置" wording); KB memory first-proposal dead-end (rejected/revision-requested revision 1 leaves the memory permanently `not_adopted`); human-gate auth_mode vocabulary divergence (KB strict-interactive vs PC/ProjC interactive|env-gated-off); calibration quartet (dead MERGED vocabulary, mirror verification, concurrent-ingest error-surface asymmetry).
- [x] Publish the [KB / PC / ProjC Schema-to-Rust Deep Audit](../../capabilities/audits/DEV-TASK-027-KB-PC-PROJC-SCHEMA-TO-RUST-DEEP-AUDIT-2026-12-15.md) with per-finding blob-SHA evidence and register DEV-REVIEW-015 §51 (request package only). Slice 1's three open checkboxes above are completed by this tranche.
- [x] §51 independent adversarial review completed: [DEV-REVIEW-015 §51 result](../reviews/DEV-REVIEW-015-dev-task-027-kb-pc-projc-schema-rust-independent-review-result-2026-12-15.md), 33/33 author source blobs MATCH; Owner disposition recorded in [§51 Owner Disposition](../reports/DEV-TASK-027-S51-OWNER-DISPOSITION-PACKAGE-2026-12-15.md); E-1–E-4 bounded errata applied to the author report.

Static source inspection only; no tests, services or databases were used; runtime behavior NOT VERIFIED. The §51 review and Owner disposition close this tranche's review gate only. SR-01/SR-02 remain P3 with implementation deferred; IR-C must be designed jointly with them and must not be corrected in isolation. This does not close DEV-TASK-027 or authorize implementation.


## Targeted audit progress — REST / MCP / SDK contract inventory, slice 1 (2026-12-15)

Published [REST / MCP / SDK Contract Audit — Slice 1: Surface Inventory](../../capabilities/audits/DEV-TASK-027-REST-MCP-SDK-CONTRACT-AUDIT-SLICE-1-2026-12-15.md).

Fixed AI-PM source baseline remains `44bd2be64838032f409708d817d80c7959c0ded3`. This bounded static slice records:
- REST route composition has 55 module-level routers plus direct routes and nested `/mcp`; this is not an endpoint count. REST DTOs are distributed across route modules; no first-party generated REST OpenAPI/JSON Schema source was found in the inspected source baseline.
- `/v1/pm/*` shared `ApiError` emits `{"message":...}`; legacy `/api/v1/events` documents a separate response family. They must not be assumed wire-compatible.
- MCP has 26 registered tools and 25 distinct argument structs (one argument struct reused by two discovery tools). The exact-name assertion in `crates/pm-mcp/tests/tools.rs` agrees with the 26 registrations.
- MCP module/test comments and the historical S03 inventory are stale (3 / 4 / 19 tools versus the current 26); this is documentation drift, not a current registration mismatch.
- MCP success uses structured content; shared tool errors use `isError` plus rendered text, not the REST status + JSON error body.
- Cross-repository SDK/frontend parity remains NOT VERIFIED: no mutually agreed frontend commit was paired with the fixed AI-PM source pin, and no full `@digua/contracts` / `@digua/http` / feature DTO mapping was completed.

Disposition: this is a surface-inventory tranche only. The full REST endpoint/request/response matrix, field-level serde compatibility comparison, frozen frontend baseline and SDK parity remain open. The original acceptance checkbox for complete public API / SDK DTO and event-contract duplication analysis is intentionally **not checked**. No tests, CI, services, database or runtime MCP request were run. No implementation change or expanded authorization is implied. DEV-TASK-027 remains **In Progress / Authorized**.


## Targeted audit progress — REST DTO / response reconciliation, slice 2 (2026-12-15)

Published [REST DTO / Response Reconciliation — Slice 2: Representative Domains](../../capabilities/audits/DEV-TASK-027-REST-DTO-RESPONSE-RECONCILIATION-SLICE-2-2026-12-15.md), fixed AI-PM pin `44bd2be64838032f409708d817d80c7959c0ded3`.

Representative Requirement, Task, TaskPlan, Run authorization, KB Memory/PC decision and Issue/Risk source paths show:
- Request DTOs are split across application-layer request types, handler-local structs, and generic `Json<Value>` followed by typed parsing/manual validation.
- Response shapes vary (typed responses, named JSON wrappers, `items` wrappers, ID-only creation receipts and 204 responses).
- The shared `ApiError` `{"message":...}` envelope has confirmed in-family exceptions: Task manual completion emits `error`-based conflict/transition bodies; Run execution-authorization handlers emit `code/message` bodies with mixed code casing. A shared human-decision gate error can still use the message-only envelope within that Run route family.
- PC/ProjC decision input treats `expected_version_no` as an optional Serde field but rejects omission at handler level; generated schema inferred only from the Rust type could misstate semantic requiredness.
- These are source-level contract observations; client impact is not claimed without a pinned SDK consumer comparison.

The REST/SDK acceptance checkbox remains open. No frontend baseline was paired with the fixed AI-PM pin; no compatibility claim is made. No tests, CI, services, HTTP calls, database or runtime were executed. No API/DTO/schema/SDK implementation or contract change is authorized. DEV-TASK-027 remains **In Progress / Authorized**.


## Targeted audit progress — Frontend / AI-PM REST DTO compatibility, slice 3 (2026-12-15)

Published [Frontend / AI-PM REST DTO Compatibility Audit — Slice 3](../../capabilities/audits/DEV-TASK-027-FRONTEND-AI-PM-REST-DTO-COMPATIBILITY-SLICE-3-2026-12-15.md).

Frozen pair for this slice:
- AI-PM remains fixed at `44bd2be64838032f409708d817d80c7959c0ded3`.
- Frontend current `main` is `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c`; compared with previously recorded `6fccd56be681adbe5b63442adf475a9711846598`, it is ahead 1 / behind 0. The intervening commit is now on fetched main and was not silently treated as an unmerged branch.

Representative results:
- `@digua/contracts` provides generated error/permission vocabulary only; feature REST DTOs remain handwritten under `src/api/**`.
- `@digua/http` correctly handles the common AI-PM `{message}` envelope, but alternate Task/Run error bodies can lose structured display information; raw bodies remain in `HttpError.data`.
- Requirement list/create/detail and draft wrappers match selected backend handlers; Task list pagination, TaskPlan list/detail/create and Analysis Report list envelopes match at the inspected surfaces.
- Legacy `pm.ts` `createRevision` and `approveRevision` exports still target retired Requirement write routes; current `requirements.ts` models the replacement draft→submit→confirm/reject lifecycle. Invocation is not proven.
- Task request optional/null/default behavior, Analysis Report additive fields, KB/PC/ProjC/Cognition field parity and the remaining feature APIs are PARTIAL or NOT VERIFIED.

This is a bounded representative comparison, not full DTO parity acceptance. No tests, builds, CI, services, HTTP calls, database or runtime were executed. The REST/SDK acceptance criterion remains **open**; DEV-TASK-027 remains **In Progress / Authorized**. No implementation or remediation is authorized.


## Targeted audit progress — Run / KB / PC / ProjC / Cognition / Retrieval contract reconciliation, slice 4 (2026-12-15)

Published [Run / KB / PC / ProjC / Cognition / Retrieval 前后端契约对照（Slice 4）](../../capabilities/audits/DEV-TASK-027-RUN-KB-PC-PROJC-COGNITION-RETRIEVAL-CONTRACT-AUDIT-SLICE-4-2026-12-15.md).

Frozen source pair unchanged:
- AI-PM: `44bd2be64838032f409708d817d80c7959c0ded3`.
- Frontend: `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c`.

Results:
- Run list/detail/events, waiting queue, project execution overview/events/agents, collaboration, execution-authorization GET, commands, continuation and commits routes all exist and their inspected wrappers match. **Correction to an initial suspicion:** execution-authorization GET is in `pm_execution.rs`; POST/DELETE write methods are in `pm_runs.rs`, and both routers are merged.
- KB document list/detail/revision projections and the `empty` status fallback match frontend types.
- PC/ProjC object list/detail and PC proposal list representative fields match. PC/ProjC decision request fields and routes match; the PC helper comment incorrectly describes approve as immediate publication, while backend and adjacent ProjC comment say publication occurs at report close.
- Cognition current read/write DTOs match representative application row structures and handler responses.
- Retrieval request and top-level response align, but frontend `ValidationCheck.reason?: string` omits backend serialized `null`; evidence/traversal frontend interfaces omit backend additive fields.
- Run DTOs are duplicated in `execution.ts` and `execution-plans.ts`, with small declaration differences; no runtime failure is asserted.
- Interaction response request matches; full output field matrix remains partial.

This remains a representative static slice, not full REST/SDK acceptance. No tests/build/CI/services/HTTP/database/runtime were executed. The acceptance criterion remains **open**; DEV-TASK-027 remains **In Progress / Authorized**. No implementation or remediation is authorized.


## Targeted audit progress — Requirement / Design / Acceptance / Task / Import / Repository contract reconciliation, slice 5 (2026-12-15)

Published [Requirement / Design / Acceptance / Task / Import / Repository Contract Audit — Slice 5](../../capabilities/audits/DEV-TASK-027-REQUIREMENT-DESIGN-ACCEPTANCE-TASK-IMPORT-REPOSITORY-CONTRACT-AUDIT-SLICE-5-2026-12-15.md).

Frozen source pair unchanged:
- AI-PM: `44bd2be64838032f409708d817d80c7959c0ded3`.
- Frontend: `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c`.

Representative findings:
- Requirement new lifecycle routes and principal response wrappers align; request DTO required/null/default semantics are not fully expanded. The old `pm.ts` create/approve exports remain the previously recorded retired-route drift; actual invocation remains NOT VERIFIED.
- Design/ADR representative routes and wrappers align, but **Design requirement unlink has a confirmed response mismatch**: frontend declares a `{removed:boolean}` body while backend returns HTTP 204 No Content.
- Acceptance overview and task-level read routes align at the inspected surface; aggregate nested fields remain PARTIAL.
- Task revision history and mark-ready wrappers align; other Task APIs are only surface-inventoried in this slice.
- Import routes and primary request fields align. Import domain errors use `{error}` / optional `detail`, unlike the common `{message}` envelope; raw HttpError data remains available, but standard message-based presentation cannot be assumed to handle these consistently.
- Repository routes align; delete response was explicitly checked and matches `{id}`. Full write DTO parity remains PARTIAL.
- Issue/Risk/Blocker backend surface and human-decision gate were located, but a complete frontend feature mapping was not established.

The report records blob SHAs and source line ranges. No tests, builds, CI, HTTP, services, database or runtime were executed. No implementation repository was changed. REST/SDK acceptance remains open; DEV-TASK-027 remains **In Progress / Authorized**. No remediation is authorized.


## Targeted audit progress — Frontend/backend contract drift impact and consolidated matrix, slice 6 (2026-12-15)

Published [Frontend / Backend Contract Drift Impact and Matrix — Slice 6](../../capabilities/audits/DEV-TASK-027-FRONTEND-BACKEND-CONTRACT-DRIFT-IMPACT-AND-MATRIX-SLICE-6-2026-12-15.md).

Frozen source pair unchanged:
- AI-PM: `44bd2be64838032f409708d817d80c7959c0ded3`.
- Frontend: `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c`.

Impact calibration:
- Design unlink is a confirmed wire/type mismatch: frontend declares a `{removed:boolean}` body; backend returns 204 No Content. Actual consumer use of the returned body is NOT VERIFIED.
- Import domain errors use `{error, detail?}`, not the common `{message}` shape. The HTTP client preserves the raw response in `HttpError.data`; therefore total error-code loss is NOT established. Standard message extraction does not read `error`.
- Legacy Requirement create/approve exports remain in `pm.ts` while the new lifecycle exists in `requirements.ts`; actual references to the old exports are NOT VERIFIED.
- Retrieval nullable/projection differences and duplicated Run DTOs remain confirmed type-surface risks, not proven runtime failures.
- Backend Issue/Risk/Blocker routes are present; a matching dedicated frontend CRUD module was not found in the API tree. This does not prove there is no coverage through another adapter or aggregate API.
- Repository delete response is a matched control.

No implementation repository was modified and no tests/build/CI/services/HTTP/database/runtime were executed. REST/SDK acceptance remains open. DEV-TASK-027 remains **In Progress / Authorized**; no remediation is authorized.


### Slice 6 follow-up — call-site and error-adapter calibration (2026-12-15)

The Slice 6 report now includes a follow-up evidence section:
- Design unlink caller in TechnicalDesignDetailView awaits the API call and reloads; it does not consume the declared response body. The 204/body mismatch remains type-level drift, with no demonstrated impact in this caller.
- Import feature adapter explicitly reads HttpError.data.error and maps known/unknown codes to UI text. The backend {error} envelope is therefore compatible in the traced settings view; the earlier generic-envelope concern is not evidence of user-facing error-code loss.
- Requirement command adapter imports the new createDraftRevision/submitRevision APIs. Six targeted requirement views showed no old createRevision/approveRevision calls, but global dead-export status remains NOT VERIFIED.
- No implementation code changed; no tests/build/CI/services/HTTP/database/runtime executed.
- DEV-TASK-027 remains In Progress / Authorized; no remediation authorization.


## Audit / remediation / post-fix verification register (2026-12-15)

The canonical forward work ledger is [DEV-TASK-027 Audit, Remediation, and Post-Fix Verification Register](../reports/DEV-TASK-027-AUDIT-REMEDIATION-AND-POST-FIX-VERIFICATION-REGISTER-2026-12-15.md).

This register is mandatory for all subsequent work:
- issue separate prompts/work orders rather than one omnibus prompt;
- verify each completed artifact and then check off its work order;
- record the exact source pin, report path, commit SHA and blob SHA;
- track every finding through independent review, Owner disposition, explicit fix authorization, implementation, post-fix independent audit, regression/runtime evidence where authorized, and Owner closure;
- create and track follow-on audits whenever a fix changes schema, API, protocol, lifecycle, authority or adjacent invariants.

The register is a planning and traceability record only. It does not expand the existing read-only authorization, authorize fixes, or change DEV-TASK-027 from **In Progress / Authorized**.


## Historical audit reconciliation update — 2026-12-15

The audit/remediation register has been backfilled with the completed bounded artifacts that were fetched and SHA-verified, including KB/PC/ProjC Schema-to-Rust Slice 1/deep audit/§51 review and disposition, REST/SDK/frontend contract Slices 1–6, and §50 independent review and Owner disposition. It also distinguishes completed author-audit work from independent-review completion, and explicitly preserves unresolved §42 and missing historical artifact-reference reconciliation rather than guessing.

Canonical register: [DEV-TASK-027 Audit, Remediation, and Post-Fix Verification Register](../reports/DEV-TASK-027-AUDIT-REMEDIATION-AND-POST-FIX-VERIFICATION-REGISTER-2026-12-15.md). Latest register reconciliation commit: `4eb63b2c6e2ed3f3156841bb42a971817c609dfb`; register blob: `e986de4568b610e86e18c5a70fd6ac14639447c2`.

This update records prior work; it does not change DEV-TASK-027 status or authorization and does not mark any unverified runtime, full REST/SDK acceptance, or all-domain schema scope complete.


## Targeted audit progress — frontend callsite + Issue/Risk/Blocker coverage, slice 7 (2026-12-15)

Work order `FRONTEND-7` (`AUD-FE-7A` + `AUD-FE-7B` + `AUD-FE-7C`) per the canonical register. Paired fixed pins: AI-PM `44bd2be6` and frontend `26a0d913`, both verified readable and both equal to their remote HEADs at audit time (zero drift; AI-PM source read via `git show` only — the local ai-pm worktree HEAD `deace023` is unrelated branch work and was not used as evidence).

- [x] `AUD-FE-7A` — Requirement legacy API global call-site trace at the paired pins: `createRevision`/`approveRevision` (pm.ts blob `a73ca572`) are `DEFINITION_ONLY` — zero imports, zero test references, zero re-exports across the full pinned tree (src + packages); the same-named `mock/fixtures.ts` functions are the mock service's own implementations, and the design-detail views' local `submitRevision` functions call the designs-domain `submitAdrRevision`. The new lifecycle (`createDraftRevision`/`submitRevision` via `requirement-commands.ts` from three routed views; `confirmRevision`/`rejectRevision` direct from RequirementsView) is `ACTIVE_PRODUCTION_CALL` and its DTOs match the backend `DraftRevisionRequest`/`ConfirmRevisionRequest`/`RejectRevisionRequest` field-for-field; the backend has no `/approve` route. **Closes Slice 6 CF-03**: reachability = NONE (was NOT VERIFIED).
- [x] `AUD-FE-7B` — Issue/Risk/Blocker backend capability inventory + full-channel frontend coverage sweep: backend = 11 capabilities (3 objects × create/list + 5 ID-level transitions, `issue_risk.rs` blob `82d6c45c`, human-decision + entity-write-context guards, `core.work_item` registration, migration 0052 CHECK-enforced terminal states, MCP zero tools — batch C2 not implemented). Frontend = one read-only API (`fetchProjectRisks`, collaboration.ts blob `88867359`) consumed by two routed pages that both filter `status === "open"` against the backend identified/mitigating/closed vocabulary — deterministic static inference: both risk sections always render empty (FB-01 P2); Issue/Blocker have zero API/page/action carriers and no alternative aggregated path covers them (FB-02 P2). Six same-name-different-domain hits (baseline-proposal risks, designs boolean, review severity, readiness issue list, command-center derived risk_summary, feeds target types) are individually distinguished. **Closes Slice 6 CF-09**: consumer coverage swept (was NOT VERIFIED).
- [x] `AUD-FE-7C` — Publish the [Unified Frontend/Backend Contract Gap Matrix](../../capabilities/audits/DEV-TASK-027-UNIFIED-FRONTEND-BACKEND-CONTRACT-GAP-MATRIX-2026-12-15.md): fifteen-domain consolidated status, CF-01..CF-10 state updates (CF-03/CF-09 closed by evidence upgrade; the rest persist unchanged), historical calibrations preserved (IRBA-01 statically resolved at the current pin via `require_entity_write_context` + regression-test source, test not executed; §51 IR-A/SR narrowings), resolved/persisting/NOT-VERIFIED separation.
- [x] P3 findings recorded in the same slice report: FA-01 dead exports (cleanup requires authorization), FA-02 dev mock service still on the old revision contract and missing all new-lifecycle endpoints (mock-only), FB-03 feed target-type narrowing inconsistency, FB-04 command-center risk_summary is a derived-signal block that never reads `delivery.risk` (anti-conflation record), FB-05 mock has zero IRB routes and `fetchProjectRisks` lacks an isolated catch in both pages' `Promise.all` (mock-mode whole-page error).
- [x] Publish the [Slice 7 audit report](../../capabilities/audits/DEV-TASK-027-FRONTEND-CALLSITE-AND-ISSUE-RISK-BLOCKER-COVERAGE-SLICE-7-2026-12-15.md) with per-evidence blob SHAs and line numbers for both pins.

Boundaries: static source audit only — no tests, builds, CI, services, database, HTTP or runtime reproduction; runtime impact of FB-01 is a deterministic predicate/vocabulary inference, not an executed repro. No remediation (dead-export removal, mock backfill, risk-filter fix, IRB frontend build-out) is authorized; each requires Owner disposition and a separate work order. DEV-TASK-027 remains **In Progress / Authorized**.
