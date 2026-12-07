# Requirements, Design, ADR and Planning — Current-State Audit

- Observation date: 2026-12-07
- Source repository: [`luqizheng/ai-pm`](https://github.com/luqizheng/ai-pm)
- Exact source baseline: [`master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)
- Scope: Requirements/Findings/Acceptance, Design/ADR/Implementation Baseline, Task Plan, Task read models and Work Item registry
- Method: inspect canonical product/architecture docs, application services, REST adapters, migrations, frontend API/views, integration tests and E2E specifications. No source modification or local test execution.
- CI: no passing CI claim is made. The exact source-commit workflow query previously returned no Actions runs.

## 1. Executive status

| Capability | Status | Verified behavior | Material limitation |
|---|---|---|---|
| Requirements core | **IMPLEMENTED** | Unified application service, REST lifecycle, human confirmation, CAS/hash validation, project membership guard, traceability and lifecycle commands | Git/Markdown authority is still an integration contract in transition; frontend UI omits some domain axes |
| Findings → Requirement | **IMPLEMENTED** (bounded) | Confirmed Finding basis can be validated for draft suggestions; human-only source registration and formal links | AI-supplied basis marker is advisory metadata until a human materializes a formal relation |
| Requirement Acceptance Criteria | **IMPLEMENTED** (core governance) | Separate requirement-level criteria, controlled CRUD, human verdict, drift notice at confirmation | Params schema is only generic JSON object in V1; criterion-to-task/S04/S05 consumption must not be inferred |
| Design / Design Revision | **IMPLEMENTED** | Stable design identity, immutable revision chain, requirement revision links, review findings, approval records | Product design documents and current source must be distinguished; full browser E2E not executed in this audit |
| ADR | **IMPLEMENTED** | Independent ADR entity/revisions, links to requirements/design revisions, approval, supersede/deprecate and implementation-blocking flag | ADR lifecycle test evidence inspected mainly through service/UI tests and implementation report; no claim of complete end-to-end runtime |
| Implementation Baseline / Readiness | **IMPLEMENTED** | Five-condition gate, dry-run and freeze share evaluator, frozen snapshot and explicit supersede | Freeze is not equivalent to Task readiness or execution handoff |
| Task Plan / AI decomposition | **IMPLEMENTED** (core workflow) | Plan revision lifecycle, human approval, AI decomposition into drafts, validation, idempotent materialization into existing Tasks | AI decomposition needs a configured provider; no provider means explicit failure; approved plan does not itself make tasks ready |
| Task execution readiness/read models | **PARTIALLY_IMPLEMENTED** | Task detail/traceability, dependency graph, readiness A–F, scheduling projections and dependency APIs | UI/API surface is uneven; frontend notes project-level graph is pending; readiness and execution handoff are separate gates |
| Work Item registry / Activity | **IMPLEMENTED** (registry core) | Cross-domain registered work items, relations, activity timeline, feed counts and idempotent self-healing | Registry is an aggregation/index model, not a replacement for Task/Run/Delivery domain records; full UX coverage needs separate audit |

## 2. Requirements

### 2.1 Lifecycle and authority

**Status: IMPLEMENTED.**

The current single implementation is `crates/pm-application/src/requirement.rs`; `apps/pm-api/src/pm_requirements.rs` is a thin REST adapter. The service module explicitly centralizes lifecycle rules, CAS, human confirmation and audit vocabulary. Old direct `draft → approved` REST write path is retired.

Current revision path:
`draft → submit → pending_confirmation → confirm | reject`.
Approved revisions are current formal baselines; later approved revisions supersede prior current revisions without rewriting history.

Confirmation enforces:
- Human principal (`core.principal.kind='human'`).
- Trusted interactive REST context; `api_key` confirmation is rejected by the adapter.
- Project visibility/member check and tenant-scoped target lookup.
- `expected_content_hash` matching the content reviewed by the approver.
- CAS tokens `expected_row_revision` and `expected_current_revision_id`; stale state returns conflict (409).

Source:
- [Requirement service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/requirement.rs)
- [REST adapter](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_requirements.rs)
- [Requirement API tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/tests/pm_requirement.rs)
- [Migration / design contract](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/scenarios/s02/ui/smark-pm-s02-04-requirement-domain-overall-design-v1-2.md)

### 2.2 Findings and source traceability

**Status: IMPLEMENTED with human materialization boundary.**

`requirement_traceability.rs` supports:
- `requirement_finding` links between confirmed Discovery Findings and Requirements.
- `source.source_input` records and `requirement_source_input` links.
- Source linkage belongs to Requirement and is inherited by its revisions.
- Registration/link commands require a human principal; AI may suggest but does not directly materialize formal links.
- Finding IDs passed as `basis_finding_ids` are validated as existing, same-project, CONFIRMED and from a single discovery session. They remain advisory metadata and do not create formal relation rows.

Source:
- [Traceability service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/requirement_traceability.rs)
- [Requirement frontend API](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/api/requirements.ts)

### 2.3 Acceptance Criteria

**Status: IMPLEMENTED for the requirement-level governance model.**

`requirement_acceptance.rs` implements a separate requirement-level criterion model, with human + governance authorization for add/update/remove and verdict commands. The API returns a `criteria_drift` signal when criteria changed after the submitted revision, so the confirmer can review drift.

V1 `params` validation requires a JSON object; family-specific required keys remain deferred until consumers define them. Do not claim every criterion type has an executable verifier or automatic test runner. The current model is not the same as task-level acceptance criteria.

Source/tests:
- [Acceptance service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/requirement_acceptance.rs)
- [Acceptance REST integration tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/tests/pm_requirement_acceptance.rs)
- [REST adapter](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_requirements.rs)

### 2.4 Frontend and remaining gaps

A real Requirements workspace now exists; it is not the old PlaceholderView:
- [RequirementsView.vue](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/requirements/RequirementsView.vue)
- [Frontend API adapter](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/api/requirements.ts)
- [Requirements view tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/requirements/RequirementsView.test.ts)
- [Live S02 Playwright E2E](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/s02-ui-live.spec.ts)

The API adapter explicitly leaves some UI model fields as empty placeholders (`specification`, `related`, `discussions`, `analysis`, `ai_suggestions`); the UI model does not yet expose the full backend lifecycle axis (`withdrawn/archived`) as a first-class state dimension. This is a real UX completeness gap, not evidence that the backend lifecycle is missing.

## 3. Design, ADR and Implementation Baseline

**Status: IMPLEMENTED for the S03 core domain and gate.**

Migration `0010_design_domain.sql` establishes the design schema:
- Stable Technical Design identity and versioned Design Revisions.
- Many-to-many Design ↔ Requirement Revision links.
- Independent ADR identity and ADR revisions.
- ADR ↔ Design Revision and ADR ↔ Requirement Revision links.
- Review findings, specialized approval records and implementation baselines.
- Task → frozen baseline traceability field.

The unified service is `crates/pm-application/src/design/`; REST adapter is `apps/pm-api/src/pm_designs.rs`. The service documents the governance split: AI may draft/submit/request approval; approve/accept/freeze/supersede/deprecate/blocking actions require human principal plus trusted interactive context. Revision content is frozen after submission; baseline content is immutable after freeze.

Readiness is a five-condition gate shared by dry-run and baseline freeze. It checks current approved requirement revisions, approved design revisions, required blocking ADRs resolved, non-empty implementation scope and valid acceptance criteria. A frozen baseline snapshots design/requirement/ADR/scope/acceptance evidence; it is not silently changed by later design edits.

Source/tests:
- [S03 migration](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/migrations/0010_design_domain.sql)
- [Design application service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/design/mod.rs)
- [ADR service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/design/adr.rs)
- [Readiness evaluator](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/design/readiness.rs)
- [Baseline freeze](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/design/baseline.rs)
- [Design integration tests SC-01–SC-08](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/design_s03.rs)
- [S03 backend implementation report](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/scenarios/s03/S03-01-backend-implementation-report-v1.md)

### ADR and UI qualification

ADR has its own six-state lifecycle and version chain; it is not a free-text section inside a Design document. The current frontend has a real ADR detail view with read/write/approval/link flows and component tests:
- [ADR detail view](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/design/adrs/AdrDetailView.vue)
- [ADR detail view test](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/design/adrs/AdrDetailView.test.ts)
- [Design API client](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/api/designs.ts)

This audit does not claim a full browser E2E of all S03 design/ADR routes.

## 4. Tasks, Planning and Work Items

### 4.1 Task Plan and AI decomposition

**Status: IMPLEMENTED for the core planning/materialization workflow.**

Task Plan is an aggregate above existing Tasks, not a second Task entity system. `task_plan.rs` implements plan/revision CRUD, approval request/decision, resplit and materialization. `pm_plans.rs` is the REST adapter. AI decomposition in `pm-ai/plan_decomposition.rs` uses a configured LLM provider to produce a draft plan revision; no provider is an explicit failure, not a fake-success fallback.

The materialization path requires an approved plan revision and creates ordinary `delivery.task` rows with acceptance criteria, repository suggestions/bindings, dependency edges and traceability keys. The uniqueness of (plan revision, plan task key) provides idempotency. Resplitting creates a new revision and does not rewrite already materialized Tasks.

Governance:
- AI may create/edit/submit a plan and request approval.
- Only a human may approve/reject the plan.
- Formalization is a mechanical write of already-approved plan content and may be initiated by AI.
- Materialized Tasks begin in `draft`; only a human may transition them to `ready`.

Source/tests:
- [Task Plan service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/task_plan.rs)
- [Plan REST adapter](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_plans.rs)
- [AI decomposition](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-ai/src/plan_decomposition.rs)
- [Plan integration tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-ai/tests/plan_decomposition.rs)
- [S04 backend implementation report](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/scenarios/s04/S04-01-backend-implementation-report-v1.md)

### 4.2 Task core, dependency and readiness read models

**Status: PARTIALLY_IMPLEMENTED as an integrated workflow.**

Existing `delivery.task` remains the execution work unit, with a 13-state lifecycle, task-level acceptance criteria, repository binding, dependencies, revisions, audit and execution linkage. Dependency edges are stored separately; direction is explicit (`task_id` is the dependent task, `depends_on_task_id` is its prerequisite). Dependency conditions are evaluated by a shared predicate, and graph mutations use project-level advisory locking to prevent concurrent cycle creation.

The read model exposes task detail/traceability, upstream/downstream dependency edges, project dependency graph projections, scheduling and A–F execution-readiness checks. The UI/API is not fully uniform: `ai-frontend/src/api/tasks.ts` explicitly says the project-level graph interface is pending, while the backlog view supports task list/edit/dependency operations and human batch-ready action. Therefore do not mark the whole Tasks UX as fully complete.

Evidence:
- [Task write service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/pm_write/task.rs)
- [Dependency service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/task_dependency.rs)
- [Task read models](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/task_read.rs)
- [Task readiness and dependency read tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/task_read.rs)
- [Dependency concurrency tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/task_dependency_concurrency.rs)
- [Human-only ready transition tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/task_ready_batch.rs)
- [Backlog UI](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/tasks/backlog/TasksBacklogView.vue)
- [Task API client](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/api/tasks.ts)

### 4.3 Work Item registry and Activity Timeline

**Status: IMPLEMENTED for the registry/aggregation core.**

Work Item is a unified cross-domain registry and activity/read-model layer. It does not replace domain records such as Task, Run, Requirement, Design or Delivery. The current integration tests cover creation/registration, idempotent self-healing without overwriting status, semantic activity entries, typed relations, relation removal and four-dimensional queries.

Evidence:
- [Work Item service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/work_item.rs)
- [Work Item integration tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/work_item.rs)

## 5. CI and verification limits

- All evidence is pinned to `ai-pm/master` commit `c966f7ca421691e0676ccd965f38b81b46a35fa5`.
- Test files and assertions were inspected, not executed in this documentation pass.
- No full-stack browser session was run.
- No CI pass is claimed. The earlier exact-commit Actions query returned no workflow runs.
- Backend implementation reports describe their own historical verification; this audit does not upgrade those reports into a new CI run or current live-runtime result.

## 6. Follow-up items

1. Trace Design list/detail/readiness frontend routes and E2E coverage, not only ADR detail.
2. Trace Task Plan UI and its API wiring; distinguish plan drafting from actual Task backlog UX.
3. Map Requirement UI placeholder fields and missing lifecycle-state presentation to approved S02 UX requirements.
4. Verify requirement Markdown/Git projection and reconciliation protocol against current implementation and migration chain.
5. Continue with AI Collaboration, Runs/Execution, MCP security and external integrations.
