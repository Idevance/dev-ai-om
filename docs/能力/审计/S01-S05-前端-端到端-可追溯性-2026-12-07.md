# S01–S05 Scenario, Frontend and E2E Traceability — Current-State Audit

- Observation date: 2026-12-07
- Source baseline: [`ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)
- Scope: map scenario intent → frontend routes/views → API/service paths → component/E2E test artifacts. Source/test files were inspected; tests were not executed in this audit.
- Rule: presence of a page, test file or historical E2E report does not establish current-head runtime success. Distinguish mocked component tests, fake-executor full-stack tests, real-service local E2E reports and unexecuted test sources.

## 1. Summary matrix

| Scenario | Frontend status | Test evidence found | Important gap / qualification |
|---|---|---|---|
| S01 Project initialization / command center | Core pages and real command-center read-model path exist | P0-01 onboarding (3 cases), P0-02 project/team (4 cases), CommandCenter component test | P0-01 tests inject a session; real form login case is explicitly blocked. CommandCenter component test uses fixture preview; release path is real API |
| S02 Requirements / Knowledge authority | Requirements workspace, review and baseline routes connect to REST | P0-04 authority E2E (4 cases); S02 live checkpoint E2E; old fixture UI spec retired | Legacy `s02-ui.spec.ts` is intentionally skipped; live spec skips when checkpoint stack is unavailable |
| S03 Design / ADR / analysis / ProjC | Design, ADR, analysis and readiness views/routes exist and are connected to real APIs | Design/ADR component tests; chain-01/02 full-stack E2E sources; ACP-09 historical report says 20/20 PASS | Historical ACP-09 is local-stack evidence from 2026-11-08, not a run against this audit's exact commit |
| S04 Task Plan / decomposition / dependencies / readiness | Breakdown, graph, timeline and readiness pages exist | Component tests for breakdown, graph, timeline, readiness; P0-05 backend/service E2E covers plan materialization | Task Plan approval/materialize and mark-ready/handoff actions are not wired into S04 views. Dependency add/remove backend endpoints and task-scoped frontend wrappers do exist, but the project graph view does not use them. No S04-specific current-head browser E2E was observed |
| S05 Execution / intervention / delivery review | Seven execution/collaboration pages are routed to real API read/write surfaces | Execution Center and Human Intervention component tests; P0-05 nine-case full-stack E2E; S05 historical event report | P0-05 uses a fake executor and service-level delivery submit; MCP delivery-result callback is explicitly NOT_IMPLEMENTED; no real SEM Runner E2E |

## 2. S01 — Project initialization and command center

### 2.1 Implemented frontend surfaces

- `/projects` list and `/project/create` project creation view are present.
- Project Command Center is the project overview route and has a real data adapter in `command-center/real-data.ts`.
- The Command Center uses `VITE_USE_MOCK=1` only for explicitly requested local preview/test fixtures. The production path dynamically loads `real-data.ts`; release guard excludes preview fixtures from release output.
- Command Center data adapter calls the real `/command-center` aggregation read model. Missing project context produces an honest empty state.

Evidence:
- [Router](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/router/index.ts)
- [CommandCenterView](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/command-center/CommandCenterView.vue)
- [Real data adapter](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/command-center/real-data.ts)
- [Command Center component test](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/command-center/CommandCenterView.test.ts)

### 2.2 Browser E2E coverage and limitation

- `p0-01-team-onboarding.spec.ts`: 3 cases covering session injection/identity, first-login onboarding routing, team creation/invitation acceptance and DB state.
- Its own source explicitly states that the real form-login case P0-001b is blocked/not in this spec; P0-001a uses injected session tokens. Do not describe this test file as proof of a complete LMMS login UI.
- `p0-02-team-project.spec.ts`: 4 cases covering project creation → Command Center, zero external dependencies, initial checklist/read-model state and cross-project isolation.
- The E2E assertions intentionally use UI state plus API/DB terminal evidence rather than HTTP 200 alone.

Evidence:
- [P0-01 onboarding E2E](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/p0-01-team-onboarding.spec.ts)
- [P0-02 team/project E2E](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/p0-02-team-project.spec.ts)

## 3. S02 — Requirements and Knowledge authority

### 3.1 Real frontend routes

- Requirements workspace `/project/requirements` uses the REST-backed requirements API and has a real view/component test.
- Separate review route `/project/requirements/review` and baseline route `/project/requirements/baselines` exist.
- Historical S02 fixture demonstration UI has been retired. The old `s02-ui.spec.ts` explicitly skips because its in-page fixture data no longer exists after the real REST integration.
- `s02-ui-live.spec.ts` performs real gateway login, requirements workspace, detail and revision-history flows against a local checkpoint stack. It skips the suite when that stack is offline; this is a real-stack test definition, not proof it ran in CI.

### 3.2 Authority E2E

`p0-04-knowledge-authority.spec.ts` has four browser-driven full-stack cases:
1. create → submit → confirm and compare projection file, Git SHA and PostgreSQL revision reference;
2. new revision supersedes old revision; stale content hash confirmation returns conflict without state mutation;
3. AI/API-key confirmation is rejected and Git HEAD does not move;
4. derived index deletion/rebuild leaves Markdown/Git/PostgreSQL authority unchanged and restores retrieval.

Evidence:
- [Requirements view](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/requirements/RequirementsView.vue)
- [S02 live UI E2E](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/s02-ui-live.spec.ts)
- [Retired S02 fixture E2E](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/s02-ui.spec.ts)
- [P0-04 Knowledge authority E2E](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/p0-04-knowledge-authority.spec.ts)

## 4. S03 — Design, ADR, analysis and Project Cognition

### 4.1 Frontend implementation

The router declares real-data routes for:
- technical design list/detail;
- ADR list/detail;
- design analysis;
- implementation readiness.

The route comments explicitly state these pages call the real design/ADR/analysis/approval/readiness APIs and do not use a mock branch. Component tests exist for technical design list/detail, ADR list/detail, design analysis and implementation readiness.

### 4.2 Full-stack analysis chain

`chain-01-full-loop.spec.ts` describes and tests the six-stage repository analysis chain using real pm-api + worker + a deterministic derived FakeModel:
- repository analyze/report and commit anchor;
- KB draft not retrievable before confirmation;
- ProjC draft/proposal/evidence anchored to KB revision;
- AI/API-key approval rejected; human confirmation/approval required;
- report close publishes ProjC version/snapshot;
- duplicate close rejected idempotently.

`chain-02-branches.spec.ts` covers residual proposal close, incremental analysis, no-anchor fallback to full analysis and repository-unreachable failure recovery.

The ACP-09 historical local full-stack report records 20/20 PASS after a V1.1 rerun. It used real local pm-api, MCP HTTP, PostgreSQL and LMMS-signed JWKS, but the report itself says the real Runner claim loop remained a separate integration batch. Treat this as historical local acceptance evidence, not an exact-head CI run.

Evidence:
- [S03 router and views](https://github.com/luqizheng/ai-pm/tree/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/design)
- [S03 backend implementation report](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/scenarios/s03/S03-01-backend-implementation-report-v1.md)
- [Chain 01 full-loop E2E](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/chain/chain-01-full-loop.spec.ts)
- [Chain 02 branch E2E](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/chain/chain-02-branches.spec.ts)
- [ACP-09 historical local E2E report](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/scenarios/s03/ui/acp/smark-pm-s03-acp-e2e-acp09-report-v1.md)

## 5. S04 — Task Plan, decomposition, dependencies and readiness

### 5.1 Pages and backend wiring

The current frontend contains:
- `TaskBreakdownView` — reads Task Plans, revisions, materialized tasks and progress;
- `DependencyGraphView` — reads backend-computed dependency layers, critical path and parallel groups;
- `TimelineView` — reads dependency graph and writes schedule changes through the task schedule endpoint;
- `ExecutionReadinessView` — reads backend A–F readiness checks.

Component tests exist for breakdown, dependency graph, timeline and readiness. The S04 backend report records the Task Plan aggregate, AI decomposition, approval, idempotent materialization and human-only ready transition.

### 5.2 UI gaps that must remain visible

- Task Breakdown page explicitly does not wire plan approval or materialization commands; it is read-only.
- Dependency Graph page is currently read-only in the UI. **Correction after source reinspection:** backend task-scoped GET/POST/DELETE dependency endpoints exist in `apps/pm-api/src/task_dependencies.rs`, and frontend wrappers exist in `ai-frontend/src/api/tasks.ts`; the project graph view does not wire them. The delete endpoint requires a non-empty `reason` query parameter, which the current frontend helper does not accept.
- Execution Readiness page has no resolve/waive command and no S05 handoff button; it displays readiness facts and links to the task for remediation.
- Timeline is the exception: it writes schedule changes; the backend remains the authority for dependency graph and scheduling facts.
- P0-05 full-stack E2E exercises plan materialization and subsequent Task/Run flows at the service/API level, but it is not a browser E2E of the Task Plan screens. The Task Plan REST materialize and approval-request/decision routes exist; the S04 Task Plan view/API module does not expose the full command flow.

Evidence:
- [S04 backend report](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/scenarios/s04/S04-01-backend-implementation-report-v1.md)
- [Task Breakdown view](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/tasks/breakdown/TaskBreakdownView.vue)
- [Dependency Graph view](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/tasks/planning/DependencyGraphView.vue)
- [Timeline view](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/tasks/planning/TimelineView.vue)
- [Execution Readiness view](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/tasks/readiness/ExecutionReadinessView.vue)

## 6. S05 — Execution, collaboration, intervention and delivery

### 6.1 Pages and real API surfaces

The router's S05 section states that all seven execution/collaboration pages are connected to real backend read/write surfaces (task-runs, waiting queue, execution overview, run events, collaboration and Run-associated facts). The page set includes Execution Center, Run Detail, Collaboration, Human Intervention, Authorization, Delivery Review and Execution History.

The frontend contract explicitly separates Task, Run, Agent, Delivery and Review; preserves seven Run states; preserves five distinct waiting reasons; and distinguishes agent-reported completion, AI-PM review verdict and human formal acceptance.

Component tests exist for Execution Center and Human Intervention, and additional collaboration/authorization/delivery/recovery view tests exist in the project collaboration area.

### 6.2 E2E coverage and limits

`p0-05-task-delivery.spec.ts` contains nine cases covering:
- plan materialization;
- Run success lifecycle and idempotent ready transition;
- failure/retry;
- Run event and command read models;
- delivery manifest/commit state;
- review and human approval;
- multi-repository commits;
- cancellation/late delivery/ACP read surfaces;
- human intervention response and continuation.

However, its own test header specifies a real AI-PM worker with `AI_PM_RUN_EXECUTOR=mock` (deterministic fake-codex), and delivery submission through the service layer. It explicitly records the MCP delivery-result callback as NOT_IMPLEMENTED. This test does not prove a real SEM→Runner→Harness execution.

The S05 historical implementation reports document Run event storage and monitoring, but they are not substitutes for current-head E2E execution or SEM/Runner integration.

Evidence:
- [S05 execution frontend contract](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/execution/execution-contract.ts)
- [Execution Center](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/execution/ExecutionCenterView.vue)
- [Human Intervention](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/execution/HumanInterventionView.vue)
- [P0-05 Task Delivery E2E](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/p0-05-task-delivery.spec.ts)
- [S05 run event report](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/scenarios/s05/S05-run-events-monitoring-report-v1.md)

## 7. Global validation and release-readiness boundary

1. This audit did not run pnpm/Vitest/Playwright, Cargo tests, migrations or browser sessions.
2. Test files are source-level test contracts, not evidence that those tests passed on `c966f7c`.
3. S03 ACP-09 20/20 is a historical local full-stack report; preserve its environment and date.
4. S02 live E2E is conditional on an available checkpoint stack; the old fixture E2E is retired.
5. S01 login form coverage is explicitly incomplete in P0-01; session injection is not a substitute for real login acceptance.
6. S04 screens are not uniformly action-complete: approval/materialization/ready/handoff remain disconnected from some UI screens.
7. S05 fake-executor E2E does not close the SEM/Runner gap; MCP delivery-result callback is explicitly not implemented.
8. The earlier exact-head Actions query for AI-PM `c966f7c` returned no workflow runs. No CI pass or current live runtime status is claimed.

## 8. Next evidence required

- Run the S01 onboarding/login path against the actual configured LMMS gateway, including real form login and invitation acceptance.
- Run S02 live checkpoint E2E against the current source and record the exact database/migration baseline.
- Run S03 design/ADR component and API E2E coverage against approved real data; keep ACP-09 historical report separate.
- Complete S04 UI command wiring or explicitly retain the read-only product contract until authorized; add browser E2E for plan approval/materialization/readiness handoff once connected.
- Run S05 full UI E2E with actual delivery/review/human acceptance; then separately run real SEM + Linux/Windows Runner execution and callback loop.
- Add exact-commit CI and full-dev deployment evidence before any release-readiness decision.


### 5.3 Source-audit correction — dependency mutation API (2026-12-07)

A follow-up source-level verification for DEV-TASK-019 found that the earlier statement “the backend has no dependency add/remove write endpoint” was incorrect. At the inspected source baseline `ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`:

- `apps/pm-api/src/task_dependencies.rs` exposes GET/POST/DELETE task-scoped dependency endpoints.
- `ai-frontend/src/api/tasks.ts` contains `listTaskDependencies`, `addTaskDependency` and `removeTaskDependency` wrappers.
- `DependencyGraphView.vue` only calls the project-level graph read API and still displays a read-only note; it does not wire the task-scoped mutation wrappers.
- The DELETE route requires a non-empty `reason` query parameter, but the current `removeTaskDependency` wrapper has no reason argument. This is a frontend contract mismatch to fix before exposing removal.

The corrected classification is **backend implemented + task-scoped frontend API wrapper present + S04 graph interaction not wired**. This correction supersedes the earlier inaccurate claim in §5.2 and the summary matrix. It does not itself approve exposing dependency editing in the product UI.
