# DEV-REVIEW-005 — WorkPackage Current Implementation vs Target Design Gap Analysis

- Status: **SOURCE-BASED GAP ANALYSIS — NOT AN INDEPENDENT REVIEW — NOT IMPLEMENTATION AUTHORIZATION**
- Date: 2026-12-08
- Target baseline: `Idevance/ai-pm/master` @ `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Target design: Owner-approved [DEV-PLAN-002 V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md), proposed [DEV-PLAN-003 V0.2](../plans/DEV-PLAN-003-workpackage-executable-ddl-package-v0.2.md), proposed [DEV-PLAN-004 V0.1](../plans/DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.1.md)
- Method: read-only source, migration, application-service, REST, MCP, frontend and test inspection at the exact source commit. This is an implementation-owner analysis; it must not be represented as independent approval.

## 1. Executive conclusion

The target WorkPackage design is **not a greenfield replacement for AI-PM**. The current source already contains substantial, independently governed capabilities for Requirement, Task, TaskPlan, Milestone, Design/ADR, Git-backed documents, acceptance criteria, task dependency, task-to-requirement revision traceability, and a unified WorkObject registry.

The correct implementation strategy is therefore:

- **New:** WorkPackage aggregate, its revision/outcome/relationship model, typed responsibility history, and Milestone acceptance aggregate.
- **Extend:** existing Requirement Owner contract, Task primary assignment/classification, TaskPlan payload/hash, Milestone protected acceptance flow, WorkObject registry, document type registry and API/read models.
- **Reuse:** existing Requirement/Task/TaskPlan/Design/ADR lifecycles, Requirement acceptance criteria, Task acceptance/review criteria, project/tenant identity, audit, approval, Git document ledger, and existing Task creation services where possible.
- **Do not duplicate:** Requirement acceptance criteria, Task acceptance criteria, Task dependencies, Task-to-Requirement execution traceability, Design/ADR bodies, or a second generic document store.

The source baseline is stable: the latest commit query still returns `1e85c77d75cf145838f1068f3c1850fe07261f3d`. No newer `master` commit was observed during this review.

## 2. Current implementation vs target design matrix

| Capability / target | Current implementation evidence | Gap classification | Required disposition |
|---|---|---|---|
| WorkPackage aggregate + lifecycle | No `delivery.work_package`, WorkPackage domain aggregate, service, REST route, MCP tool or frontend view found in the inspected source tree | **NEW** | Add one typed Delivery aggregate; do not model it as a generic WorkItem |
| WorkPackage revision | Existing Requirement/Task/Design/ADR revisions are separate typed models; no WorkPackage revision exists | **NEW** | Add immutable WorkPackage revision pinned to the canonical Git document revision |
| WorkPackage outcome criteria/evidence | Requirement acceptance criteria and Task acceptance/review evidence exist, but neither represents WorkPackage outcome | **NEW** | Add WorkPackage-specific outcome criteria/evidence; evidence may reference existing domain records without copying them |
| Requirement aggregate | `delivery.requirement`, `delivery.requirement_revision`, `delivery.requirement_confirmation`; service in `requirement.rs`; REST in `pm_requirements.rs`; UI list/detail/history/review/baseline/impact | **REUSE + EXTEND** | Preserve lifecycle, CAS, confirmation and source traceability; add typed responsibility/Owner history |
| Requirement Accountable Owner | Requirement root has `created_by/updated_by`; current revision and confirmation actor exist; no first-class Requirement Accountable Owner assignment found | **EXTEND** | Add typed `requirement_responsibility`; do not infer from creator, Project Owner, confirmer or Approver |
| Requirement acceptance criteria | `delivery.requirement_acceptance_criterion` already stores requirement-scoped criteria, verification kind, params, revision provenance and verdict | **REUSE** | WorkPackage `realizes` must pin the Requirement revision. Do not create a second Requirement-criteria table; WorkPackage stores only delivery outcome criteria |
| Task aggregate/state machine | `delivery.task`, 13-state `TaskStatus`, task revisions, dependencies, repository bindings, delivery/review data and REST/MCP read paths exist | **REUSE + EXTEND** | Preserve Task state machine and execution model; add a single Primary WorkPackage relation and explicit Task classification |
| Task primary WorkPackage | No `primary_work_package_id` or equivalent relation found in Task schema/domain/writers | **EXTEND** | Add the typed `work_package_task` relation and enforce one Primary WorkPackage for new delivery Tasks |
| Task classification | Current Task schema has optional `task_type`, but no approved `delivery / administrative / legacy_unclassified` invariant in the inspected model | **EXTEND** | Add an explicit classification field/contract; do not reinterpret existing optional task_type values without a mapping audit |
| Task creation producers | Four actual SQL writers: `pm_write::create_task`; command executor single create; command executor batch create; `task_plan::materialize_plan`. Discovery converges on pm_write; approved Repository Import converges on batch command | **EXTEND ALL WRITERS** | Roll out assignment atomically across all four writers and test the two upstream integrations. TaskPlan must carry/hash the WorkPackage identity |
| TaskPlan | Existing `plan.task_plan` / `plan.task_plan_revision`, approval, diff, idempotent materialization and handoff | **REUSE + EXTEND** | Keep TaskPlan as planning aggregate; add stable Primary WorkPackage identity to approved task payload and content hash, then insert Task + assignment in one transaction |
| Task-to-Requirement traceability | Existing `delivery.task_requirement` pins a Requirement revision for execution basis | **REUSE** | Do not repurpose this relation as WorkPackage coverage. WorkPackage-to-Requirement remains a separate `realizes` relationship |
| Task dependencies | Existing `delivery.task_dependency` and dependency graph/readiness logic | **REUSE, DO NOT REPURPOSE** | WorkPackage decomposition is a separate DAG with its own graph lock/cycle guard |
| Milestone aggregate | Existing `delivery.milestone` has name, planned_at, status and optimistic revision; Task has nullable `milestone_id` | **REUSE + EXTEND** | Preserve Milestone identity and revision; do not use Task.milestone_id as WorkPackage contribution mapping |
| Milestone acceptance | Existing `SignAcceptance` is human/red-line gated and transactionally changes Milestone status + audit; no Milestone acceptance baseline/criterion/evidence aggregate found | **EXTEND** | Keep SignAcceptance as the single protected write path, expanding it to persist immutable acceptance, baseline and criterion-scoped evidence |
| Task acceptance | `delivery.task_acceptance_criterion`, `delivery.acceptance_criterion_verdict`, `governance.review_approval` are Task/review/delivery scoped | **REUSE, NOT MILESTONE** | Keep Task delivery-review semantics separate; do not reuse them as Milestone acceptance |
| Design / ADR | `design.design`, `design.design_revision`, `design.adr`, `design.adr_revision`, approvals and REST/frontend views exist | **REUSE; SEPARATE FOLLOW-UP** | Preserve typed Design/ADR lifecycles. Current revision bodies are JSONB; no direct WorkPackage Design/ADR relation exists in the 14-table model |
| Git document ledger | `ai.project_document` + `ai.document_revision`; `knowledge.rs` commits Markdown to Git and records commit SHA/hash; MCP document tools exist | **REUSE + ADAPTER EXTENSION** | Reuse stable document identity and Git commit/hash ledger; do not create a second document store |
| Requirement/Design Git binding | Requirement revision's `markdown_version_ref` is documented as V1 always NULL; Requirement Markdown currently lives in revision JSONB. Design/ADR revision bodies are JSONB in migration 0010 | **REFactor / EXTEND** | The document ledger is not yet the universal typed revision authority. Migrate each domain through an explicit adapter; do not claim the current Requirement/Design body is already Git-authoritative |
| WorkPackage document type | `ai.project_document.doc_type` CHECK and `knowledge::DOC_TYPES` permit only requirement/decision/architecture/knowledge | **EXTEND** | Add `work_package` in DB and Rust registry, then audit path/template/index/MCP consumers |
| WorkObject registry | `core.work_item` is explicitly a registry/projection; SQL CHECK and Rust `TARGET_TYPES` contain six values: task/requirement/adr/issue/risk/blocker | **EXTEND** | Add `work_package` to SQL CHECK, Rust registry, title/status mapping and registration tests. Do not store WorkPackage lifecycle in the registry |
| REST/API | Requirement, Task, TaskPlan and Design routes exist; Milestone currently has list/read model support | **EXTEND** | Add WorkPackage endpoints and owner/assignment/evidence operations; add Milestone acceptance APIs through the existing protected path |
| MCP | Existing tools include task context/list/claim/progress/result and document operations; no WorkPackage-specific tool found | **EXTEND AFTER APPLICATION SERVICE** | MCP should call shared Application Services; do not create separate MCP SQL writers or a second business lifecycle |
| Frontend | Requirement and Task/TaskPlan/Design surfaces exist; Milestone API read model is minimal (id/project/name/planned_at/status/revision); no WorkPackage surface found | **EXTEND** | Add WorkPackage UI, responsibility controls, contribution view and Milestone acceptance evidence UI; no frontend-only business rules |
| Outbox/events | Existing event catalog and handlers cover current domains; no WorkPackage-specific producer/consumer contract found | **UNSPECIFIED / NEW IF NEEDED** | Do not add speculative event families as a prerequisite to table DDL. Define exact producers, consumers, payload version and replay semantics before enabling events |
| Tests | Existing Requirement, TaskPlan, WorkItem, Task acceptance and command executor tests exist; no WorkPackage test suite exists | **EXTEND** | Add integration tests for every writer, isolation, ownership, DAG concurrency, evidence, acceptance replay and migration recovery |

## 3. Important implementation facts and design corrections

### 3.1 Requirement criteria must be reused

The current `delivery.requirement_acceptance_criterion` is a real Requirement-owned acceptance model, including:
- criterion identity and statement;
- verification kind and JSONB params;
- `established_in_revision_id`;
- verdict, verdict actor and timestamp.

This is materially more than a text field. The WorkPackage model must not duplicate these criteria. A WorkPackage realizes a pinned Requirement revision; WorkPackage outcome criteria describe delivery-level results that are distinct from the Requirement's acceptance contract.

### 3.2 The Git document ledger is reusable, but its current create path is not a drop-in WorkPackage draft API

The existing Knowledge implementation establishes a standalone Git root, writes Markdown, records `git_commit_sha` and `content_hash`, and uses a project-level write coordinator with `operation_id` idempotency and `base_revision_id` conflict checks.

However:
- `knowledge::create_document` currently inserts `ai.document_revision.status='published'`;
- its module header describes V1 as create/list/read, with no proposal/quality-gate/red-line behavior in that base path;
- `doc_type` currently excludes `work_package`;
- Requirement revisions still store Markdown in JSONB and expose `markdown_version_ref` as NULL in V1;
- Design/ADR revisions store JSONB content.

Therefore, WorkPackage creation must not call the existing published-document create path unchanged and accidentally publish a draft WorkPackage. The document adapter must support a draft/candidate Git-backed revision and coordinate its lifecycle with the typed WorkPackage Revision. Human approval/publishing must remain explicit. Git and PostgreSQL are not one atomic transaction; reuse the existing idempotency/base-revision/reconciliation discipline.

### 3.3 Milestone acceptance requires extension of the existing protected command, not a parallel approval API

The existing `PgCommandExecutor::sign_acceptance`:
1. locks the Milestone row;
2. checks `expected_revision`;
3. changes status to `accepted` and increments revision;
4. writes audit in the same transaction.

It does not persist a Milestone acceptance aggregate, acceptance baseline, criterion verdicts/evidence or trusted approval identity. The trusted `approval_id` is available through `CommandSource::RedlineApproval` / `ExecutionContext.source`; it is not carried as a caller-controlled command field. The existing approval decision flow's duplicate-decision behavior must be extended so a successful redelivery returns the original immutable acceptance before the stale revision guard. Do not add a second endpoint that directly changes Milestone status.

### 3.4 Task producers are a hard compatibility gate

The four SQL writers must all participate in the same invariant:
- REST + Discovery shared writer: `pm_write::create_task`;
- Planner single-task command writer: `PgCommandExecutor::create_task`;
- cold-start batch writer: `PgCommandExecutor::create_tasks`;
- approved TaskPlan materialization: `task_plan::materialize_plan`.

Repository Import is not an independent fifth SQL writer; its approved apply path converges on `CreateTasks`. Discovery is not an independent writer; it converges on `pm_write::create_task`. Producer rollout must preserve this distinction and test each path.

### 3.5 WorkObjectEntry is a projection, not the WorkPackage aggregate

Migration 0051 explicitly defines `core.work_item` as a registry and Activity Timeline anchor while keeping Requirement/Task/Design as independent domain entities. Its six-value SQL CHECK and Rust `TARGET_TYPES` require a coordinated extension. WorkPackage must retain its own lifecycle/revision/relations/owner; registry status is only a cross-domain projection.

### 3.6 The current Milestone UI surface is limited

The inspected frontend contains a minimal Milestone read model and `listMilestones` API client. No dedicated Milestone acceptance baseline/evidence workflow or WorkPackage frontend view was found in the inspected frontend tree. Treat UI work as a real implementation gap, not as already delivered by the existence of a Milestone list endpoint.

## 4. Composite-key and migration compatibility findings

At the inspected source baseline:
- `core.project` already has `UNIQUE(tenant_id,id)`; do not add it again.
- Requirement, Requirement Revision, Task, Milestone, `ai.project_document` and `ai.document_revision` do not expose all exact composite unique tuples required by the proposed cross-domain FK graph. The additional anchors in DEV-PLAN-004 are necessary where a new FK references those exact tuples.
- `core.principal` is global, not tenant/project-scoped; use its simple identity FK and a race-safe active-human eligibility protocol.
- Existing Task acceptance, Requirement acceptance and Task/Requirement traceability have distinct aggregate roots and must not be conflated.

### Migration directory clarification

The inspected tree contains `migrations/0001_baseline.sql` and the post-squash numbered files `0002` through `0062` (62 files total). `0001_baseline.sql` contains the pre-squash knowledge-document schema; the current `0006` file is `0006_kb_revision_confirm_columns.sql`, not the historical `0006_knowledge_documents.sql`. `0010_design_domain.sql` is present in the current post-baseline directory. `apps/pm-api/src/main.rs` calls `sqlx::migrate!("../../migrations").run(&pool)`, so the directory is embedded into the binary at compile time. The prior missing-`0006_knowledge_documents.sql` concern is a historical-name/baseline-squash confusion, not evidence that the current migrator omits the document tables. Live `_sqlx_migrations` and deployed catalog state still require M0 preflight.

## 5. Scope correction recommended for DEV-PLAN-004

The current 14-table WorkPackage model does not include a typed WorkPackage→Design/ADR relation table. WorkPackage evidence is intentionally a typed external reference validated by a source adapter, not a polymorphic FK to every evidence domain. Therefore, the proposed Design/ADR composite unique anchors should be removed from the **WorkPackage migration foundation** unless an explicit typed Design/ADR relation is approved and added to scope. Their general same-scope integrity gap may remain a separate Design/ADR follow-up.

Retain the approval-request/change-proposal anchors required to prove the trusted Milestone approval belongs to the same project. Retain the document, Requirement, Task and Milestone anchors actually referenced by the 14-table FK graph.

## 6. Gap priority

| ID | Priority | Finding | Consequence if skipped |
|---|---|---|---|
| GAP-01 | P1 | No WorkPackage aggregate/runtime exists | WorkPackage would be represented incorrectly as a registry entry or generic document |
| GAP-02 | P1 | Requirement/WorkPackage Owner assignment absent | Owner cardinality and accountability decisions cannot be enforced |
| GAP-03 | P1 | Git ledger create path publishes immediately; typed revision adapters absent | Draft WorkPackage could be accidentally published or create competing body authorities |
| GAP-04 | P1 | Four Task writers lack Primary WorkPackage identity | Constraint can be bypassed by an existing writer |
| GAP-05 | P1 | Milestone acceptance has no baseline/evidence record | Accepted status would remain unsupported by auditable acceptance evidence |
| GAP-06 | P1 | Exact composite FK anchors missing | New relationships cannot be enforced by PostgreSQL as designed |
| GAP-07 | P1 | Task classification absent | Delivery/admin/legacy assignment rules cannot be enforced correctly |
| GAP-08 | P1 | Requirement criteria already exist | Duplicated acceptance criteria would create competing requirement authority |
| GAP-09 | P1 | WorkObject registry target list omits WorkPackage | WorkPackage would not appear consistently in unified activity/read projections |
| GAP-10 | P2 | REST/MCP/UI/Outbox contracts not yet designed/implemented | Schema may exist without complete user/agent workflows |
| GAP-11 | P2 | Design/ADR anchors are outside current 14-table FK graph | WorkPackage migration scope expands without a corresponding typed relation |

## 7. Recommended implementation design sequence

1. Revise DEV-PLAN-004 to incorporate the existing Requirement acceptance model, Task acceptance separation, document draft-lifecycle adapter requirement, Task producer matrix, WorkObject registry extension, and the removal of out-of-scope Design/ADR anchors.
2. Freeze the Application Service contracts and transaction boundaries before writing executable SQL.
3. Produce the complete DDL and deferred-trigger draft only after the gap matrix is accepted as the implementation mapping.
4. Conduct an independent source/DDL review, then exact target database catalog preflight.
5. Only after the runnable SQL and producer rollout are independently reviewed should a separately authorized implementation Task be created/activated.

## 8. Evidence index

All links below are pinned to `1e85c77d75cf145838f1068f3c1850fe07261f3d` unless otherwise stated.

- [Migration baseline](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql) — Requirement, Task, Milestone, acceptance and Git document tables/keys.
- [Design domain migration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0010_design_domain.sql) — Design/ADR typed roots and JSONB revisions.
- [TaskPlan migration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0011_task_plan_domain.sql) — Plan aggregate/revision and Task materialization trace.
- [WorkObject registry migration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0051_pa05_work_item.sql) — six-type registry semantics.
- [Issue/Risk/Blocker migration](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0052_issue_risk_blocker.sql) — registry expansion precedent.
- [Requirement Application Service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/requirement.rs) — Requirement create/revision/confirmation; markdown_version_ref V1 remains NULL.
- [Requirement acceptance service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/requirement_acceptance.rs) — existing Requirement criteria/verdict contract.
- [Task writer](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/pm_write/task.rs) — direct REST/Discovery shared writer.
- [TaskPlan materialization](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/task_plan.rs) — approved plan to Task direct SQL writer.
- [Command executor](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/command_executor/executor.rs) — single/batch Task writers and SignAcceptance.
- [Git-backed Knowledge service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/knowledge.rs) — Markdown/Git commit/hash/document ledger and published create path.
- [WorkObject Application Service](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/src/work_item.rs) — six target types and projection mapping.
- [REST Requirement routes](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/pm_requirements.rs), [Task routes](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/pm_tasks.rs), [TaskPlan routes](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/pm_plans.rs), [MCP server](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-mcp/src/server.rs).
- [SQLx migrator entry point](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/main.rs) — embedded migration directory.
- [WorkObject tests](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/tests/work_item.rs), [Task acceptance tests](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/tests/task_product_acceptance.rs), [SignAcceptance tests](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/crates/pm-application/tests/command_executor.rs).

## 9. Disposition

**NOT READY FOR EXECUTABLE DDL FREEZE.**

This analysis materially narrows the implementation delta, but it is not an independent review, live database catalog verification, runnable DDL validation, staging rehearsal or implementation approval. No AI-PM source code, database, migration or runtime was modified or executed.
