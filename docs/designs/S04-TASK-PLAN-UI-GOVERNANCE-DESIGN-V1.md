# S04 Task Plan UI Governance Design V1

- Design ID: `DESIGN-S04-UI-GOVERNANCE-01`
- Related Task: [DEV-TASK-019](../dev/tasks/DEV-TASK-019-s04-task-plan-ui-governance-design.md)
- Status: **Design decisions approved by Owner — awaiting independent review; not approved for implementation**
- Date: 2026-12-07
- AI-PM source baseline: `master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`
- Scope: S04 Task Breakdown, Dependency Graph, Timeline and Execution Readiness UI governance actions
- Authority: `dev-ai-om` owns this product/UI design; `ai-pm` remains authoritative for API and runtime behavior.

## 1. Executive decision summary

This design proposes to connect existing backend commands to the S04 frontend without creating a second task system or bypassing human governance.

Important correction from source reinspection:

- Task Plan approval request and decision APIs already exist.
- Task Plan materialization API already exists and is idempotent; the S04 frontend API module currently exposes read methods only.
- Human batch `draft → ready` API already exists; the S04 frontend does not expose it from the planning/readiness flow.
- Task dependency GET/POST/DELETE APIs already exist, and `ai-frontend/src/api/tasks.ts` already wraps them. The project Dependency Graph page remains read-only and does not call those wrappers.
- The dependency removal endpoint requires a non-empty reason. Dependency add supports a closed condition vocabulary and an optional deliverable reference.
- Execution Readiness is a read model. There is no generic resolve/waive endpoint. Remediation must happen in the authoritative domain (task, requirement, design, repository binding, approval, etc.); waiver is not supported by the inspected API.
- Task Plan handoff is a backend GET endpoint with eligibility checks, but no S04 frontend wrapper/button was found.

Therefore the main implementation work is frontend command wiring and interaction design, not duplicating backend capabilities. Dependency editing UX follows the Owner-approved Inspector interaction recorded in §9.1.

## 2. Cognition and authority context loaded

The following cognition indexes and policies were loaded from the documentation branch:

- KB: `docs/cognition/kb.md`
- PC: `docs/cognition/product-cognition.md`
- ProjC: `docs/cognition/project-cognition.md`
- Cognition loading policy: `docs/cognition/loading-policy.md`
- Cognition overview: `docs/cognition/README.md`

Relevant constraints applied:

1. AI may prepare and submit candidate planning content, but may not approve a Task Plan, make a formal Ready transition, or accept delivery.
2. Task Plan is a planning aggregate; materialized work reuses the existing `delivery.task` domain and state machine.
3. Dependency graph is a derived project read model. Authoritative edges live in the Task Dependency domain.
4. Readiness is derived evidence, not a mutable status record. Do not add a generic “resolve issue” switch that changes the read model.
5. KB/PC/ProjC and Requirements/Design/ADR/Task remain distinct authorities.
6. Project/tenant visibility is deny-by-default. All mutations must use existing API authorization and audit behavior.

The cognition documents are repository-level baseline contracts; this design does not claim that a corresponding published PC object or approved ADR has been created in AI-PM.

## 3. Evidence baseline and traceability

### 3.1 Task Plan

| Capability | Existing API / behavior | Current frontend state | Design action |
|---|---|---|---|
| List plans | `GET /v1/pm/projects/{project_id}/task-plans` | Connected | Keep |
| Plan detail | `GET /v1/pm/task-plans/{plan_id}` | Connected | Keep |
| Progress | `GET /v1/pm/task-plans/{plan_id}/progress` | Connected | Keep |
| Request approval | `POST /v1/pm/task-plans/{plan_id}/approvals` | No wrapper/button in Task Breakdown | Add request action |
| Decide approval | `POST /v1/pm/design-approvals/{approval_id}/decide` | Shared approval API exists outside S04 view; no S04 flow | Add human review action using shared endpoint |
| Materialize | `POST /v1/pm/task-plans/{plan_id}/materialize` | No wrapper/button in Task Breakdown | Add explicit confirmation action |
| Supersede | `POST /v1/pm/task-plans/{plan_id}/supersede` | No S04 control found | Keep out of V1 UI pending separate product decision |
| Handoff payload | `GET /v1/pm/task-plans/{plan_id}/handoff?task_id=...` | No S04 wrapper/button found | Add per-task eligibility preview / handoff action only after readiness and Ready gates |

The approval decision endpoint is shared with Design approvals. Its body contract and trusted-human authorization must be reused, not reimplemented in the browser.

### 3.2 Task readiness

| Capability | Existing API / behavior | Current frontend state | Design action |
|---|---|---|---|
| Read project readiness | `GET /v1/pm/projects/{project_id}/execution-readiness` | Connected | Keep as derived read model |
| Remediate readiness issue | No generic readiness mutation endpoint | “Open task” navigation only | Route to authoritative source object/command |
| Waive readiness issue | No generic waiver endpoint found | No action | Do not add a waiver button or local-only waiver state |
| Mark Tasks Ready | `POST /v1/pm/projects/{project_id}/tasks/mark-ready`, body `{task_ids}` | API wrapper exists in `tasks.ts`; not wired into readiness page | Add explicit human-only selection/confirmation flow |
| Plan handoff | `GET /v1/pm/task-plans/{plan_id}/handoff?task_id=...` | Not wired in S04 view | Add eligibility preview; distinguish preview from Run dispatch |

The mark-ready endpoint is not the same as Task Plan approval. It transitions eligible materialized Tasks from `draft` to `ready` through the human-only command path and emits the established TaskReady event. It must never be triggered automatically by readiness computation.

### 3.3 Dependencies

| Capability | Existing API / behavior | Current frontend state | Design action |
|---|---|---|---|
| Project graph | `GET /v1/pm/projects/{project_id}/dependency-graph` | Connected | Keep as graph read model |
| Per-task edges | `GET /v1/pm/tasks/{task_id}/dependencies` | API wrapper exists | Use for selected-task detail/edge state |
| Add edge | `POST /v1/pm/tasks/{task_id}/dependencies` | API wrapper exists, graph view does not call it | Owner-approved Task Inspector action |
| Remove edge | `DELETE /v1/pm/tasks/{task_id}/dependencies/{depends_on_task_id}?reason=...` | API wrapper exists but current wrapper lacks reason parameter | Correct wrapper contract before UI wiring; removal reason mandatory |

Add request fields:
- `depends_on_task_id` (required)
- `required_condition` (optional; supported values are `completed`, `accepted`, `deliverable_approved`)
- `required_deliverable_ref` (required when condition is `deliverable_approved`)

The backend enforces same-project membership, no self-edge, no duplicate edge, no cycles, permitted downstream task state, transactional audit and dependency unlock behavior. The UI must display backend conflicts as authoritative; it must not attempt to guarantee acyclicity client-side.

Remove request:
- `reason` query parameter is mandatory and must be non-empty.
- A successful delete is 204; refresh the graph and selected-task edge detail.
- Do not optimistically remove an edge before server confirmation.

### 3.4 Schedule

Timeline writes the effective schedule using:
`PATCH /v1/pm/tasks/{task_id}/schedule`.

The API has full-replacement semantics for the schedule tuple (start, end, estimate); null clears the corresponding value. Preserve the existing schedule editor and avoid partial-patch assumptions.

## 4. Proposed user experience

### 4.1 Task Breakdown — plan governance panel

Add a governance panel to the selected plan header/detail area. It should show:

- Plan status and selected revision/version/hash.
- Revision lifecycle (draft / submitted / approved / rejected / superseded).
- Existing approval records, decision actor, reason and timestamp.
- Number of draft plan tasks and already materialized tasks.
- A clear distinction between “Request approval”, “Approve/Return”, and “Materialize tasks”.

Action availability:

| Current plan/revision state | Request approval | Human decide | Materialize |
|---|---:|---:|---:|
| Draft revision | No (submit first) | No | No |
| Submitted / in review | No duplicate request | Human approver only | No |
| Approved revision + approved plan | No | Already decided | Yes, if not fully materialized |
| Rejected revision | Create a new draft/revision before resubmission | No | No |
| Superseded plan/revision | No | No | No |

The exact status mapping must be derived from the returned plan/revision and approval records; do not infer approval from the presence of a plan or a successful AI decomposition.

Proposed flow:

1. User reviews the complete revision content, validation warnings, source baseline and diff.
2. User submits the revision for review using the existing submit command (if not already submitted).
3. User requests a plan approval record.
4. An authorized human reviewer opens the approval detail, inspects the anchored target hash/revision and decides approved/rejected with a required reason.
5. After the plan and selected revision are both approved, a human may invoke Materialize.
6. UI reloads plan detail and progress from server; created Tasks are linked by task ID and plan task key.
7. Human separately selects eligible Tasks for Mark Ready; no automatic Ready transition follows materialization.

Approval and materialization must be separate explicit actions. A single “Approve and create tasks” button is prohibited because it obscures two different governance events.

### 4.2 Materialization confirmation

The confirmation dialog must state:

- Selected plan code/title and exact revision number/hash.
- Count and titles/keys of draft plan tasks.
- Number already materialized and number remaining.
- Resulting formal Tasks will be created in `draft`, not `ready`.
- Existing materialized Tasks are not overwritten by later re-decomposition.
- Dependency and repository suggestions will be validated/handled by the backend.
- Materialization is an idempotent operation; a repeated request must not create duplicate Tasks.

The frontend must send the exact request DTO defined by the backend. Do not invent body fields or use a client-generated idempotency key unless the API contract explicitly requires it. Disable repeat submission while pending, but rely on server idempotency for retry-after-timeout correctness.

On uncertain network outcome:
1. Do not show “failed” as a definitive business result solely from a timeout.
2. Refetch plan detail/progress.
3. Reconcile by `plan_revision_id` / `plan_task_key` materialized task records.
4. Offer retry only if the authoritative read model shows work remains unmaterialized.

### 4.3 Dependency Graph — read-only default, governed edge management optional

The current project graph remains a backend-derived read model for layers, critical path, parallel groups and cycle detection.

Proposed selected-node inspector can show:
- Upstream prerequisites and their condition/satisfied state.
- Downstream dependents.
- “Open Task” navigation.
- A “Manage dependencies” entry point in the selected Task detail/Inspector (Owner-approved); the graph canvas itself stays read-only.

For the approved Inspector-based add/remove interactions:
- Require explicit selection of the downstream Task and upstream Task.
- Explain edge direction in plain language (“This task depends on…”).
- Show condition selector with only supported values.
- Require a deliverable reference for `deliverable_approved`.
- Require a reason before removal.
- Confirm destructive edge removal and state its effect on dependency readiness/unlock.
- Refresh both the project graph and selected-task dependency detail after success.
- Surface 404/409 conflicts (including cycle, duplicate, cross-project, not-pending) without local mutation.

Approved product decision: keep the graph canvas itself read-only and provide edge management from a selected Task's detail/Inspector, because dependency ownership is per Task and the existing commands are task-scoped. Do not enable graph drag-to-connect; it obscures edge direction and precondition semantics. The UI remains unchanged until a separate implementation authorization is granted.

### 4.4 Execution Readiness — issue navigation and human Ready action

Keep readiness as a computed checklist. Each issue should identify:
- Which check section A–F failed.
- Which task and source object is implicated.
- Why it failed and the authoritative state/source to change.
- A deep link to the source object's page when one exists.

Do not add “Resolve” or “Waive” buttons to the readiness row. Resolution must be performed in the owning domain:
- Task definition / acceptance criteria → Task detail edit.
- Requirement/design/ADR traceability → relevant Requirements/Design/ADR page.
- Dependency issue → selected Task dependency management (Owner-approved Inspector interaction).
- Repository/engineering preparation → repository binding/configuration owner.
- Approval issue → relevant human approval surface.

After remediation, the user explicitly refreshes/revalidates the readiness read model.

For Tasks whose readiness is acceptable and whose Task state is eligible, expose a separate human-only “Mark Ready” batch action:
1. User selects one or more Tasks.
2. UI displays each selected Task's readiness status and blockers.
3. Only Tasks meeting the server's mark-ready preconditions are enabled; the server remains final authority.
4. Confirmation states that this is a formal Task state transition and can enqueue execution through TaskReady.
5. Call `POST /v1/pm/projects/{project_id}/tasks/mark-ready`.
6. Display `ready`, `already_ready`, and `skipped` results separately; refetch readiness and Task states.

Do not equate project-level summary status `ready` with every Task being individually eligible. The server response is authoritative.

### 4.5 Handoff — preview is not dispatch

For an approved plan and a selected materialized Task, the handoff endpoint can provide the eligibility/context payload. The UI should label this as “Check handoff eligibility” or “Preview execution context”, not “Start execution”.

The backend eligibility checks include:
- Task is `ready`.
- Source plan is approved.
- Prerequisite dependencies are satisfied.
- Acceptance criteria exist.
- Repository binding is valid.

The handoff GET does not itself create a Run or prove a Runner is available. Run dispatch remains a separate S05 action with its own authorization and execution lifecycle. A later S05 handoff control must be designed against the actual Run command, not inferred from this GET endpoint.

## 5. Command/state matrix

| User intent | Command | Actor/gate | State effect | UI confirmation |
|---|---|---|---|---|
| Submit revision | Existing Task Plan submit endpoint | Authorized project principal; backend validates lifecycle | Revision submitted/frozen | Review content and revision |
| Request plan approval | `POST .../task-plans/{id}/approvals` | Project-visible principal; backend creates approval | Pending approval record | No formal approval yet |
| Approve/reject | Shared `POST .../design-approvals/{id}/decide` | Human/trusted interactive principal | Approval and plan/revision decision | Required decision reason |
| Materialize | `POST .../task-plans/{id}/materialize` | Project-visible principal; backend enforces approved plan/revision and idempotency | Creates/reuses formal Tasks in draft | Exact revision and task list |
| Add dependency | `POST .../tasks/{id}/dependencies` | Project-visible principal; backend checks graph/state invariants | Adds edge, audit, possible unlock | Direction, condition, cycle errors |
| Remove dependency | `DELETE .../tasks/{id}/dependencies/{upstream}?reason=...` | Project-visible principal; mandatory reason | Removes edge, audit, possible unlock | Reason and impact |
| Mark Ready | `POST .../projects/{id}/tasks/mark-ready` | Human-only gate | Eligible draft Tasks → ready; TaskReady events | Formal transition and possible dispatch enqueue |
| Preview handoff | `GET .../task-plans/{id}/handoff?task_id=...` | Project-visible principal | No state mutation | Clearly labeled preview |
| Edit schedule | `PATCH .../tasks/{id}/schedule` | Existing task write authorization | Replaces effective schedule tuple | Full tuple semantics |

## 6. Error, concurrency and stale-data behavior

- **403**: permission or human-only gate rejected. Keep current data visible; explain required actor/permission, do not retry automatically.
- **404**: target is missing or not visible. Do not disclose cross-tenant/project existence.
- **409 approval already decided / stale approval target**: reload approval and plan revision; never silently rebase approval onto a newer revision.
- **409 stale Task revision / transition conflict**: refetch Task and require the user to review the changed state before retry.
- **409 dependency cycle / duplicate / cross-project / task-not-pending**: refresh graph and selected Task; show a domain-specific message.
- **400 dependency removal reason missing**: keep dialog open and require a non-empty reason.
- **Network timeout after mutation**: treat outcome as unknown; reconcile by authoritative GET before retry.
- **Partial UI refresh failure after successful command**: state that the command succeeded only if the mutation response confirms it; show stale/read refresh warning and offer refresh.
- All write controls need pending-state suppression and must prevent double-click duplication; server idempotency/CAS remains the correctness boundary.

## 7. Route/component/API implementation map

| Surface | Existing component | Proposed change |
|---|---|---|
| Task Breakdown | `TaskBreakdownView.vue` | Add plan governance panel, approval timeline, materialization confirmation and materialized Task links |
| Task Plan API | `api/task-plans.ts` | Add typed submit/request-approval/decide/materialize/handoff wrappers after DTOs are confirmed |
| Approval shared API | Existing shared approval API | Reuse; do not fork decision logic |
| Dependency Graph | `DependencyGraphView.vue` | Keep graph read-only; add selected-task dependency inspector per D-019-01 |
| Task detail | Task detail view | Preferred home for the Owner-approved task-scoped dependency editor |
| Task API | `api/tasks.ts` | Add mandatory reason argument to `removeTaskDependency`; preserve typed condition union |
| Execution Readiness | `ExecutionReadinessView.vue` | Add deep links to authoritative remediation and the Owner-approved human Mark Ready selection/action |
| Task API | `api/tasks.ts` | Reuse existing `markTasksReady`; do not duplicate endpoint wrapper |
| Handoff | Task Breakdown / readiness detail | Add typed GET wrapper and preview only; no Run creation |
| Timeline | Existing `TimelineView.vue` | No governance redesign; retain existing schedule write semantics |

## 8. Browser E2E acceptance matrix

These are proposed tests, not executed results.

| ID | Scenario | Expected result |
|---|---|---|
| S04-UI-GOV-01 | Draft plan has no approval/materialize action | Actions disabled/absent with explanatory state |
| S04-UI-GOV-02 | Submit revision and request approval | Pending approval appears with exact revision anchor |
| S04-UI-GOV-03 | AI/API-key attempts approval decision | Server rejects; no plan/revision state change |
| S04-UI-GOV-04 | Human approves current submitted revision | Approval and plan/revision show approved with actor/reason |
| S04-UI-GOV-05 | Human rejects with reason | Rejected state shown; materialize unavailable |
| S04-UI-GOV-06 | Materialize approved revision | Tasks appear in draft with plan revision/key traceability |
| S04-UI-GOV-07 | Double-click/retry materialize | No duplicate Task rows; UI reconciles existing materialized tasks |
| S04-UI-GOV-08 | Approval target revision changes before decision | Stale target rejected; UI reloads and requires new review |
| S04-UI-GOV-09 | Add dependency with valid condition | Server persists edge; graph and inspector refresh |
| S04-UI-GOV-10 | Add self/duplicate/cycle/cross-project/ready-task edge | Server rejects; graph remains unchanged |
| S04-UI-GOV-11 | Remove dependency without reason | UI blocks; server 400 negative case also covered |
| S04-UI-GOV-12 | Remove dependency with reason | Edge removed, audit reason retained, graph refreshes |
| S04-UI-GOV-13 | Readiness blocker clicked | Opens authoritative source page, no local “resolved” toggle |
| S04-UI-GOV-14 | AI attempts Mark Ready | 403; no TaskReady event/state transition |
| S04-UI-GOV-15 | Human marks eligible draft Tasks ready | Server result categories rendered; readiness refreshes |
| S04-UI-GOV-16 | Handoff eligibility check | Preview only; no Run created |
| S04-UI-GOV-17 | Handoff called for non-ready Task | Backend rejection displayed; no state mutation |
| S04-UI-GOV-18 | Cross-project Task/plan IDs injected into UI request | 404; no data disclosure or mutation |
| S04-UI-GOV-19 | Mutation succeeds but follow-up GET fails | UI preserves success result and indicates stale read model |
| S04-UI-GOV-20 | Schedule change | Existing full tuple semantics preserved |

D-019-01 is approved. S04-UI-GOV-09 through S04-UI-GOV-12 are proposed V1 UI acceptance cases for the Task Inspector implementation; backend regression coverage remains separate.

## 9. Product decisions required before implementation

| Decision | Recommendation | Status |
|---|---|---|
| D-019-01: expose dependency edge editing in S04 UI? | Yes, task-scoped editor/inspector; keep graph canvas itself read-only | **Approved by Owner — 2026-12-07** |
| D-019-02: allow materialization by any project-visible human after approval, or require a specific role? | Preserve existing backend authorization; do not invent a new role gate in UI | Confirm API behavior before implementation |
| D-019-03: expose Mark Ready on Execution Readiness page? | Yes, separate human-only action after explicit Task selection and server confirmation | **Approved by Owner — 2026-12-07** |
| D-019-04: expose handoff preview in S04? | Yes as read-only eligibility/context preview; no Run dispatch | **Approved by Owner — 2026-12-07** |
| D-019-05: expose plan supersede in V1? | No; keep out until lifecycle/replacement UX has a separately approved requirement | Proposed default |
| D-019-06: allow readiness waiver? | No generic waiver; no backend capability or approved policy observed | Not proposed |

## 10. Implementation sequencing

1. **P0 — contract correctness:** verify exact DTOs/error payloads for submit, approval decision, materialize, mark-ready and handoff at the target source commit; fix the dependency remove frontend wrapper to require reason.
2. **P1 — Task Plan governance:** wire submit/request approval/approval decision/materialize, with separate confirmations and read-after-write reconciliation.
3. **P1 — readiness remediation:** deep-link blockers and add the Owner-approved explicit human Mark Ready selection/confirmation flow.
4. **P2 — dependency editor:** under the D-019-01 Owner-approved interaction; reuse existing wrappers and backend checks.
5. **P2 — handoff preview:** implement the Owner-approved read-only eligibility/context preview; ensure no Run is created.
6. Add browser E2E cases and run them on exact implementation HEAD; separately record backend/API tests and current CI.

## 11. Known limits and unresolved evidence

- This design used source inspection at `c966f7ca`; it did not run tests or exercise a live stack.
- Exact Rust request DTO for `MaterializeRequest`, approval response schema and handoff response schema must be read from the source before frontend implementation. This document intentionally does not invent them.
- The project Dependency Graph page uses a project-wide read model, while dependency mutation is task-scoped. UI selection and refresh strategy must preserve this distinction.
- The current `removeTaskDependency` frontend helper does not accept the mandatory reason query parameter shown by the API. This is a concrete API-wrapper mismatch to resolve before exposing removal.
- No evidence in this design proves current-head browser E2E or CI passes.

## 12. Evidence links

All links below are pinned to the inspected AI-PM source baseline:

- [Task Plan frontend API](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/api/task-plans.ts)
- [Task Plan view](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/tasks/breakdown/TaskBreakdownView.vue)
- [Task Plan REST routes and trusted-context gates](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_plans.rs)
- [Task Plan application service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/task_plan.rs)
- [Task Plan backend implementation report](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/scenarios/s04/S04-01-backend-implementation-report-v1.md)
- [Dependency endpoints](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/task_dependencies.rs)
- [Dependency frontend API wrappers](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/api/tasks.ts)
- [Dependency Graph view](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/tasks/planning/DependencyGraphView.vue)
- [Task read API and mark-ready route](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_writes.rs)
- [Task read model and readiness route](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_tasks.rs)
- [Execution Readiness view](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/tasks/readiness/ExecutionReadinessView.vue)
- [Task dependency contract and implementation record](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/tasks/ai-pm-task-dependency-v1.md)

## 13. Approval boundary

This document records Owner-approved product interaction decisions and remains subject to independent design review. It does not authorize source implementation, migration, API changes, UI changes, test changes, PR creation, merge, deployment or release. A separate implementation authorization is required.


### 9.1 Owner decision recorded — D-019-01 (2026-12-07)

**Approved:** expose dependency edge management through the selected Task's detail/Inspector; keep the project Dependency Graph canvas read-only.

Consequences for a future separately authorized implementation:

- The graph canvas remains a derived project-wide read model; no drag-to-connect or direct canvas mutation.
- The Inspector is task-scoped and makes edge direction explicit: “This task depends on…”.
- Add uses the existing task-scoped POST endpoint and supported condition vocabulary; `deliverable_approved` requires a deliverable reference.
- Remove uses the existing task-scoped DELETE endpoint and requires a non-empty reason. The frontend API wrapper mismatch must be corrected before exposing the action.
- Server-side same-project, cycle, duplicate, task-state, authorization and audit checks remain authoritative. The UI refreshes graph and selected-task edges only after server confirmation.
- This approval settles the product interaction decision only. It does **not** authorize AI-PM source/UI/API/test changes, PR creation, merge, deployment or release.

D-019-03 (Readiness-page Mark Ready) and D-019-04 (Handoff Preview) are approved by Owner on 2026-12-07; see §9.2.


### 9.2 Owner decisions recorded — D-019-03 and D-019-04 (2026-12-07)

**D-019-03 — Approved:** Execution Readiness may expose a human-only Mark Ready action for explicitly selected eligible draft Tasks.

- The UI must show each selected Task's readiness status and blockers before confirmation.
- The user must explicitly confirm the formal `draft → ready` transition.
- The confirmation must disclose that the established TaskReady event may enqueue execution.
- The existing human-only API remains authoritative; readiness computation must never trigger the transition automatically.
- Results (`ready`, `already_ready`, `skipped`) must be displayed separately and the UI must refresh authoritative Task/readiness state.

**D-019-04 — Approved:** S04 may provide a read-only Handoff Preview for a selected Task.

- The preview may call the existing GET eligibility/context endpoint.
- It must be clearly labeled as preview/check eligibility, not “Start execution”.
- It creates no Run, does not dispatch a Runner and causes no state mutation.
- Actual Run creation/dispatch remains a separate S05 command and authorization boundary.

Both approvals settle product interaction decisions only. They do **not** authorize AI-PM source/UI/API/test changes, PR creation, merge, deployment or release.
