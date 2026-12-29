# DEV-TASK-177 — HCI-01 V0.4 Goal-chat Vue 3 前端实现

- Task ID: `DEV-TASK-177`
- Goal: `DEV-GOAL-001`
- Type: **IMPLEMENTATION + VALIDATION + DOCUMENTATION**
- Status: **In Progress**
- Authorization: **Owner Authorized — 2026-12-29**
- Last Updated: `2026-12-30`
- Owner: Idevance Project Owner
- Project Control / design-contract coordination: Project Control Session
- Target repository: [`Idevance/ai-pm-frontend`](https://github.com/Idevance/ai-pm-frontend) — Vue 3 唯一主线前端
- Governance Issue: [#71](https://github.com/Idevance/dev-ai-om/issues/71)
- Result Directory: `result/DEV-TASK-177/`（执行激活后创建索引）
- Owner direction: [DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) / [DEV-决策-032](../决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md) / [DEV-决策-035](../决策/DEV-决策-035-GoalChat-OwnerScope-Product优先级-2026-12-30.md)（有效 Product 上下文优先于 Project） / [DEV-决策-036](../决策/DEV-决策-036-内部软件跨租户访问与GoalChat权限验收口径-2026-12-30.md)（要求基本租户隔离，但不要求复杂高强度隔离架构）

> **激活状态说明（2026-12-29）：** Owner 明确回复“我认为可以开发了 go”，DEV-TASK-177 由 Proposed 转为 In Progress / Owner Authorized。授权范围为本任务 §3、§6；不包含 §4 禁止事项。真实后端集成仍以接受的 provider-owned HTTP 契约及后端可用性为准；DEV-TASK-176 PR #95 尚未合并；按 DEV-决策-036，必须保留基本 OwnerScope / 资源归属隔离，未经业务授权的跨 Scope 读取或写入应由服务端拒绝；不要求专用数据库角色、多套凭据、全面 RLS 或复杂 ACL 架构。

## 1. Objective

在 `Idevance/ai-pm-frontend` 的 Vue 3 应用中实现 HCI-01 Goal-chat V0.4 前端工作区，遵循已确认的 GoalChat / Discussion / Subject / Message / Context Reference / Output 领域语义及最终获接受的 Vue 3 UI 交互规范。

实现应建立在当前 Vue 3 应用架构上，避免将历史 React 架构、组件、PR 或测试作为依赖或能力证据；同时保留现有 Alpha Goal-chat 实现的历史可追溯性，不在未获批准的迁移/替换方案下直接删除旧实现。

## 2. Design and API gates — remain applicable to conformance and integration

Owner 已于 2026-12-29 明确授权 DEV-TASK-177 开始前端并行实现。以下门禁并未因此被视为全部满足；它们继续约束最终设计符合性、API 契约符合性和真实后端集成，不反向取消已授予的前端实现授权：

1. **HCI-01 V0.4 设计接受门：** DEV-TASK-174 的静态设计复审已 PASS，但完整 V0.4 设计尚未记录 Owner 最终接受。须先完成该接受门；静态复审 PASS 不等于 Owner 接受。
2. **Vue 3 UI 规范接受门：** 必须有一份位于 `Idevance/dev-ai-om/main` 的规范 Vue 3 UI 交互规范，明确与 DEV-决策-031/032 对齐，并由 Owner 接受。历史 PR #70 分支中的 UI V2.1 候选不是 main 上的规范输入；不得把其 Draft 状态或分支内容当作已接受规范。旧 React PR #7 不得作为 Vue 3 Shell、路由分离或测试能力的证据。
3. **HTTP 契约接受门：** provider-owned HTTP API contract 候选及其适用的 `IVP-AI-PM-HTTP-001` 增量必须完成接受/登记。API 消费不得依赖 Draft 契约；后端尚未提供的端点或行为不得由前端自行发明。
4. **激活时源码重审门：** 对 `ai-pm-frontend/main` 重新进行架构与源码审计，并固定当时的精确 HEAD、`AGENTS.md`、锁文件、脚本、CI 状态、路由、stores、HTTP client/contracts、公共组件、设计 Token、i18n 和测试基线。登记时已观察到的基线只作历史快照，不替代激活时重审。

## 3. Scope — after explicit activation only

1. **独立 V0.4 模块边界：** 基于激活时的 Vue 3 源码审计确定具体目录和文件；建立可独立测试的 V0.4 Goal-chat feature/module。不得预先假定 React 项目结构或将 React 代码复制/移植进 Vue。
2. **Goal / Discussion 导航：** GoalDiscussion 默认入口；Subject 树与 SubjectDiscussion 导航；切换 Discussion 时原子更新当前标题、时间线、写入目标和 Context Panel 高亮；URL 可恢复当前 GoalChat/Discussion/Subject 视图。
3. **统一时间线：** 消费服务端自有消息与显式引用组成的统一时间线；严格使用服务端 `sequence ASC`；消费不透明 `next_cursor`；支持加载更多、刷新、kind 过滤、并发新增时稳定分页、重复游标幂等合并和 `invalid_cursor` 首屏恢复。前端不得本地排序、构造/解析游标或自造序号。
4. **显式 Context Reference：** 展示来源 Discussion、来源消息定位及来源分支状态；引用与自有消息视觉/语义区分；实时读取来源内容；Alpha 不提供引用移除/撤销/删除入口，不做等价隐式清理。
5. **Subject 创建与命名：** AI 建议仅作为候选；正式名称及创建须由用户确认；新 Subject 创建后不继承历史；创建成功后询问是否切换，不自动切换。
6. **分支与指针：** 支持当前方向与最终结论两个独立指针；仅指向直接 active 子分支；允许切换/清空；不隐式切换 Discussion；未选分支保留可见并可恢复，恢复不改变指针。
7. **废除与历史：** 仅用户发起、二次确认；在途 queued/running Execution 时诚实呈现服务端拒绝；不自动取消；废除后历史只读；`legacy_inactive` 仅只读历史展示，不呈现为 abolished，不提供写入/指针/废除入口。
8. **Context Panel / Subject details / Outputs：** 实现最终接受规范所定义的 Overview、Domain Context、Outputs 和来源/成熟度/所有权展示；保留、引用、采纳、交接是独立动作，不隐式互相触发。
9. **Execution 与等待：** 按接受的 API 契约进行状态轮询；同一 Discussion 有 queued/running Execution 时禁用发送并说明处理中；不引入未定义的 SSE/流式端点；异步回复只显示在源 Discussion。
10. **工程集成：** 使用现有 Vue Router、Pinia、HTTP client、公共组件、design tokens 和 i18n 机制；只在实际审计确认后复用，不复制 React 实现。

## 4. Non-goals and prohibitions

- 不修改 `Idevance/ai-pm` 后端、数据库 Schema、迁移或服务端 API；若契约缺口阻断前端，提交证据并另行协调 Backend Task。
- 不修改 `protocol/**`；协议变更由项目控制会话按协议治理流程整合。
- 不执行 Alpha/生产数据库盘点、备份、inactive 逐行分诊、数据迁移或生产数据操作。
- 不删除、覆盖或静默改写现有 Alpha Goal-chat 实现；旧实现替换/迁移须先有明确方案与授权。
- 不依赖 `Idevance/frontend` React 仓库、DEV-TASK-165/167/175/178 的代码或 PR 作为 Vue 3 前置；不恢复 React 线。
- 不引入本地授权判断；后端服务端响应是授权和可写性的权威。
- 不发明 API、DTO、错误码、SSE/流式端点、cursor 格式或领域状态。
- 不合并、发布、部署或执行生产操作；这些均需独立授权。

## 5. Authoritative inputs and registration-time evidence

### Project decisions

- [DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)：React 项目线暂停；Vue `ai-pm-frontend` 恢复为唯一主线开发前端。
- [DEV-决策-032](../决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)：HCI-01 唯一规划前端方向为 Vue 3；U-5 Option A 映射保留；U-6 Alpha 不提供引用移除；决策本身不自动激活实现 Task。
- [DEV-决策-035](../决策/DEV-决策-035-GoalChat-OwnerScope-Product优先级-2026-12-30.md)：GoalChat OwnerScope 上下文派生采用 Product 优先；仅当有效 Product 上下文不存在时选择 Project；两者均不存在则不可创建。该决策不改变服务端既有行为。
- [DEV-决策-036](../决策/DEV-决策-036-内部软件跨租户访问与GoalChat权限验收口径-2026-12-30.md)：必须实施基本租户隔离，未经业务授权的跨 OwnerScope 读取/写入应被服务端拒绝；采用适度、可验证的实现，不强制专用数据库角色、多套凭据、全面 RLS 或复杂 ACL 层级。
- DEV-TASK-174：HCI-01 V0.4 实现就绪设计及其物理模型/API/UI 候选、修订轮 5 报告。修订轮 5 项目控制静态设计复审结论为 `PASS — STATIC DESIGN REVIEW`；真实 PostgreSQL 迁移/SQL 测试未执行，完整 Owner 设计接受仍是激活前置。
- UI V2.1：当前尚无可作为规范输入的、位于 dev-ai-om main 且 Owner 已接受的 Vue 3 UI 交互规范；历史 PR #70 分支候选不得直接作为本 Task 的权威输入。
- HTTP API contract candidate：`result/DEV-TASK-174/HTTP-API-CONTRACT-CANDIDATE.md`，当前状态 DRAFT；必须以之后被接受并登记的版本为准。

### Source snapshots checked at registration

- `Idevance/dev-ai-om` main: `c95c0aa875cc37246069a14aa492ef7dfd26a1ce` (2026-12-27).
- `Idevance/ai-pm-frontend` main: `86cc0a67a0a9bc4170e46beb1d8f2c7894f4b42b` (2026-12-27).
- Frontend stack observed at this snapshot: Vue 3.5, Vite 8, Vue Router 5, Pinia 3, VueUse, Reka UI, Vitest, Vue Test Utils and happy-dom. Exact package/lock/script/CI facts must be refreshed and pinned at activation.
- Existing Vue Goal-chat files observed: `src/views/goalchat/GoalChatListView.vue`, `src/views/goalchat/GoalChatWorkbenchView.vue`, `src/components/goalchat/`, `src/api/goalchat.ts`. Their current Subject-centric model is legacy compatibility evidence, not the V0.4 domain contract.

## 6. Deliverables

1. Activation-time architecture/source audit and pinned frontend baseline report.
2. V0.4 feature module with Vue components, route integration, typed state and API adapters, using existing app conventions.
3. UI states and interactions mapped to every accepted UI acceptance criterion.
4. Mock/fixture-backed component and workflow tests, clearly distinguished from backend integration evidence.
5. Timeline pagination/filter/refresh/concurrency/idempotency tests, including opaque cursor handling and legacy_inactive read-only fixtures.
6. Accessibility and i18n coverage for the implemented views and controls.
7. Integration report mapping frontend calls to the accepted provider-owned HTTP contract; unsupported backend capabilities listed explicitly.
8. Delivery report with exact branch/base/final SHA, changed files, test commands/results, CI run IDs, screenshots for key states, known gaps and rollback notes.
9. Result archive index at `result/DEV-TASK-177/README.md` after execution begins.

## 7. Acceptance criteria

- [ ] AC-177-01: No React repository/PR/test is treated as Vue 3 capability evidence or implementation dependency.
- [ ] AC-177-02: Implementation is based on an activation-time pinned `ai-pm-frontend/main` audit and follows its AGENTS.md, routes, stores, API client, shared UI and test conventions.
- [ ] AC-177-03: All accepted HCI-01 UI criteria AC-UI-201…AC-UI-222 are mapped to named Vue tests; no criterion is silently omitted.
- [ ] AC-177-04: GoalDiscussion / SubjectDiscussion navigation and URL restoration preserve Discussion identity and message ownership.
- [ ] AC-177-05: Unified timeline consumes server order and opaque cursors correctly; no client sorting, cursor construction/parsing or synthetic sequence.
- [ ] AC-177-06: Explicit references remain persistent and no removal/revocation UI or hidden equivalent exists.
- [ ] AC-177-07: Subject creation, naming confirmation, no-history-inheritance and post-create switch prompt follow accepted semantics.
- [ ] AC-177-08: Current-direction and final-conclusion pointers remain independent; recovery does not mutate either pointer.
- [ ] AC-177-09: Abolishment guard, archived read-only history and legacy_inactive read-only semantics are correct.
- [ ] AC-177-10: Context Panel, Subject details, Outputs and their ownership/provenance semantics match accepted design.
- [ ] AC-177-11: Execution polling/waiting semantics are correct; no invented streaming endpoint; asynchronous reply remains in source Discussion.
- [ ] AC-177-12: i18n and accessibility checks pass for all new UI states.
- [ ] AC-177-13: `pnpm install --frozen-lockfile`, typecheck, lint, unit tests, UI/i18n/token checks and production build pass using activation-time repository scripts; any existing baseline failure is independently isolated and documented.
- [ ] AC-177-14: Backend integration is tested only against the accepted API contract and a pinned provider revision; mocks are not presented as integration evidence.
- [ ] AC-177-15: No backend/schema/protocol/database/production changes, React-line actions, merge, release or deployment occurred outside separately authorized scope.
- [ ] AC-177-16: Exact final commit, changed-file scope, CI evidence, test results and result archive are recorded; Project Control Session review and Owner acceptance are separate completion gates.

## 8. Dependencies and coordination

| Dependency | Relationship |
|---|---|
| DEV-TASK-174 final Owner design acceptance | Required for final design-conformance acceptance; parallel implementation is Owner-authorized |
| Canonical Vue 3 UI interaction specification, Owner accepted | Required for final UI-conformance acceptance; do not treat an unaccepted candidate as canonical |
| Accepted provider-owned HTTP API contract + IVP-AI-PM-HTTP-001 alignment | Hard prerequisite for final API conformance and real backend integration; provisional frontend adapter work is allowed with assumptions recorded |
| DEV-TASK-176 Backend (proposed, not registered/activated by this Task) | Separate provider workstream; no assumption of implementation or merge |
| DEV-TASK-175 / DEV-TASK-178 React UI work | Paused by DEV-决策-031; not a dependency |
| Current `ai-pm-frontend` source audit | Must be refreshed at activation |

Owner has explicitly authorized parallel frontend implementation. API-dependent UI and adapters may be developed provisionally against the DEV-TASK-176 PR #95 implementation candidate with all assumptions recorded. Final API conformance and real backend integration must wait for accepted provider contract and available backend implementation. Per DEV-决策-036, basic server-side OwnerScope/resource-ownership isolation is required and must be verified; dedicated database roles, credential splitting, comprehensive RLS or complex ACL architecture are not required. This Task does not create or activate DEV-TASK-176.

## 9. Risk and rollback

- **Design drift:** UI V2.1 is not yet canonical/accepted; mitigate by hard activation gate.
- **Legacy replacement risk:** existing Goal-chat is Subject-centric; isolate V0.4 feature and preserve old routes/data until explicit cutover plan.
- **Contract drift:** HTTP candidate is DRAFT; pin accepted provider contract and test actual API compatibility before integration.
- **Timeline correctness:** pagination and cross-type sequence semantics are server-owned; client must be a strict consumer.
- **Data migration risk:** no migration or legacy data transformation is included; all data operations remain separate and Owner-controlled.
- **Rollback:** feature route/entry integration must be reversible; preserve old route/module until a separately accepted cutover.

## 10. Authorization boundary

**Current authorization: Owner Authorized — 2026-12-29.**

Owner's explicit “我认为可以开发了 go” activates implementation within the scope and deliverables of this Task. It permits implementation/source changes in `Idevance/ai-pm-frontend` on a dedicated branch, focused tests and documentation updates. It does not permit:
- implementation or source changes outside the Task scope in `Idevance/ai-pm-frontend`;
- changes to backend, schema, API, migrations or protocols;
- runtime/database/production data access or migration;
- creating a pull request in the frontend repository (a dedicated implementation branch is within the current authorization);
- merge, release or deployment.

Activation was explicitly granted by the Owner on 2026-12-29. The activation-time baseline audit is recorded in `docs/reports/DEV-TASK-177-ACTIVATION-BASELINE-2026-12-29.md` in the frontend repository. This Owner instruction authorizes parallel frontend implementation; it does not mark every dispatch gate as satisfied. In particular, the provider-owned HTTP contract revision-6 blob `ba3af590…` remains pending Project Control/Owner review; the earlier accepted baseline blob `fae469d8…` is not silently replaced. The central IVP delta also remains PROPOSAL/DRAFT. The frontend adapter may be developed provisionally against the DEV-TASK-176 PR #95 implementation candidate, with all such assumptions recorded; no current V0.4 HTTP contract or central IVP acceptance is claimed. Real backend integration and final contract conformance remain gated on the required contract review/acceptance and backend availability; basic tenant isolation and server-side rejection of unauthorized cross-OwnerScope reads/writes remain required under DEV-决策-036; high-assurance isolation architecture is not required.

## 11. Status log

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-27 | Project Control Session | Registered DEV-TASK-177 as Proposed / Not Authorized per Owner instruction; created governance Issue #71; no implementation authorization inferred | [Issue #71](https://github.com/Idevance/dev-ai-om/issues/71); dev-ai-om main registration commit |
| 2026-12-29 | Owner | Explicitly authorized parallel frontend implementation: “我认为可以开发了 go”; task transitioned to In Progress / Owner Authorized, with contract acceptance and backend integration remaining separate gates | Issue #71 activation comment; activation baseline report in `Idevance/ai-pm-frontend` |
| 2026-12-29 | Implementation | Delivered V0.4 API/list/workbench baseline and Subject lifecycle, Context Reference, Workspace and Execution initial-status UI on dedicated branch; validation not yet executed | [Result index](../../result/DEV-TASK-177/README.md); frontend branch `feat/dev-task-177-goal-chat-v04-vue3` |
| 2026-12-29 | Implementation review | Added async navigation guards, visible Subject lifecycle controls, read-only action gates, source provenance, and corrected provisional DTO mismatches found against DEV-TASK-176 PR #95; exact-head CI unavailable | Frontend HEAD `a32f83b77f383112db4c55107cec2548b69aac1b`; tests authored, not executed |
| 2026-12-29 | Implementation | Verified PR #95 provider support for Goal list/create/update/confirm and Output create/get/update/retain; exposed pending Goal confirmation in Subject Workspace, added typed Goal-confirm and Output-retain adapters, and authored API/workbench tests. Retain is not surfaced as a UI action because the Workspace only returns retained Outputs and the API exposes no unretained-output collection route. | Frontend HEAD `bb477635709adc2531602c37ae03c93050978a3a`; tests authored, not executed; PR #95 remains provisional |
| 2026-12-29 | Implementation | Added SubjectDiscussion Output creation from explicitly selected source messages and explicit retain action; draft provenance is bound to the active Subject and selected message IDs; retained Output is added to Workspace. No unretained-draft listing/recovery is claimed. | Frontend HEAD `46b1f288d34784248cb1dc9fc2bd107a18843ce6`; API and workbench tests authored, not executed |
| 2026-12-29 | Implementation | Added retained Output discovery using the backend authorization-filtered minimal-metadata endpoint, plus a separate authorized Output detail read. Added stale-response protection and API/workbench tests. | Frontend HEAD `2b0bc97283be71c69418c0bf7a19e514fd9ca004`; tests authored, not executed |

| 2026-12-29 | Implementation | Added GoalChat status read, explicit Complete/Cancel actions, terminal write lock, and Completed-only sender-side Handoff selection/immutable snapshot/history/mark-submitted UI. `submitted` is explicitly not receiver receipt or acceptance. | Frontend HEAD `af08755e2af963f55ea3fd45101d1653b1a4378e`; tests authored, not executed; provider contract remains provisional |
| 2026-12-29 | Implementation | Added minimal reload recovery: fetch latest Timeline message's Execution detail by existing `execution_id`; persist only unretained Output resource IDs in tab-scoped session storage and re-fetch authorized Output details. Draft editing remains out of scope without an update adapter/UI. | Frontend HEAD `dda7cc9271026e5744c1f78a38aea391965fde23`; recovery tests authored, not executed; CI paused |

| 2026-12-29 | Owner / Project Control | Owner conditional acceptance recorded: M-1 scan-cost limitation accepted; lack of real backend integration accepted as a current delivery limitation only, not as AC-177-14 pass; stale repository registry entry identified for correction. Overall task remains In Progress and not Completed. | [Owner conditional acceptance](../../result/DEV-TASK-177/OWNER-CONDITIONAL-ACCEPTANCE-2026-12-29.md) |

| 2026-12-30 | Implementation | Connected the actual Product workspace Goal-chat route to GoalChat V0.4; added embedded list rendering and Product-route parameter refresh protection. Legacy Alpha routes remain intact. | [Route integration report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-PRODUCT-GOAL-CHAT-V04-ROUTE-INTEGRATION-2026-12-30.md); frontend branch commits `a99b58c`, `8009e09`, `594372e`; local tests/typecheck/lint/build pending. |

| 2026-12-30 | Implementation | Added retained Output editing via the existing provisional PUT Output resource route. UI payload is limited to title/content/current maturity; provenance remains immutable. Added zh-CN/en copy and focused workbench test; tests and local static/build validation remain pending. | [Frontend implementation report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-PRODUCT-GOAL-CHAT-V04-ROUTE-INTEGRATION-2026-12-30.md); frontend commits `b0c771c`, `6a88c60`, `4398a4d`, locale commits `de266a2`, `32892c4`. |

| 2026-12-30 | Implementation | Extended AC-UI-214 regression coverage for successful Subject abolishment: return to parent, re-enter archived child, retain historical timeline and enforce read-only composer. Test authored; execution and real-backend integration remain pending. | [Frontend implementation report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-PRODUCT-GOAL-CHAT-V04-ROUTE-INTEGRATION-2026-12-30.md); frontend test commit `633ffdc`. |


## 2026-12-30 implementation follow-up — Product stale-response test

- Frontend branch `feat/dev-task-177-goal-chat-v04-vue3` advanced to `82d1d9d99666763999cacdd360e8630542b6c234`.
- Added a regression test for the Product route request-version guard: a delayed response for the previous Product must not overwrite the profile after navigation to another Product.
- Test authored only; exact-HEAD GitHub Actions lookup returned no workflow runs or status checks. Local Vitest, typecheck, ESLint, Prettier and build remain unexecuted.
- No backend, HTTP contract, PR, merge, release or deployment action was taken. Task remains **IN PROGRESS — NOT COMPLETED**.
- Evidence: [frontend implementation report](https://github.com/Idevance/ai-pm-frontend/blob/feat/dev-task-177-goal-chat-v04-vue3/docs/reports/DEV-TASK-177-PRODUCT-GOAL-CHAT-V04-ROUTE-INTEGRATION-2026-12-30.md).


## 2026-12-30 follow-up — AC-UI-217 authority boundary

- Added a focused frontend regression test for separate Working Cognition and formal Domain Objects presentation, including cognition summary, authority/version and formal object authority version.
- Rechecked AC-UI-210: current frontend tests already verify reopening an unpointed SubjectDiscussion does not create a Subject or mutate either pointer; the central matrix was corrected.
- Frontend test commit: `95c1c961473e1abbe21f15c85f5f295f9224c8e7`. Test authored only; no execution or typecheck/lint/format/build pass is claimed.
- Task remains **IN PROGRESS — NOT COMPLETED**. No backend, HTTP contract, PR, merge, release or deployment action was taken.

## 2026-12-30 follow-up — traceability reconciliation

- Reconciled the central UI matrix with the delivered Product route implementation: F-02 is implemented on the frontend branch; its focused route tests are authored but remain unexecuted at current HEAD.
- AC-UI-220 remains Partial solely pending basic server-side OwnerScope/resource-ownership allow/deny evidence. Frontend derivation and mocked 403/404 presentation tests are not server authorization evidence.
- Clarified AC-UI-216: known unretained Output IDs can be recovered on same-tab reload using tab-scoped `sessionStorage` and authorized detail reads; this is not general server-side draft discovery because no provider collection/listing route is exposed. Output-level reference/adopt remains unavailable.
- Current frontend HEAD remains `ec5bf313be8b03f6d2ce0d4f1699321cd08697b6`. No Actions run exists for the repository at the time of this check; local Vitest, typecheck, ESLint, Prettier and build remain unexecuted. No validation pass is claimed.
- Governance synchronization: traceability matrix commit `6c75ad748ef619432d5906dedfc159417543679c`; result index commit `bb16777cb70243b2c878450b235f7c7d1dbb5be7`.
- DEV-TASK-177 remains **IN PROGRESS — NOT COMPLETED**. No backend changes, PR creation, merge, release or deployment were performed.

## 2026-12-30 follow-up — Output update contract caveat

- Read-only comparison confirms the frontend adapter's `PUT /v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}` method/path and `{title, content, maturity?}` DTO match the DEV-TASK-176 greenfield backend implementation branch (`fe1697b5`).
- The provider-owned HTTP contract candidate summarizes Output CRUD/provenance but does not enumerate this exact route/DTO. Thus the implementation route is confirmed, while approved provider-contract conformance remains pending; do not silently treat the backend implementation branch as a contract amendment.
- The current contract candidate remains pending Project Control/Owner review. No backend or protocol files were changed.
- Matrix update commit: `f528faeb78477b09707d8e026c32b18a7a514761`.

## 2026-12-30 follow-up — complete frontend API route audit

- Added `result/DEV-TASK-177/FRONTEND-API-ROUTE-AUDIT-2026-12-30.md` (governance commit `edbcd431fae24376d5fcb674ae20141f7d63ce19`).
- Audited the 33 HTTP operations in `apps/web/src/api/goalchat-v04.ts` against the mounted router on `ai-pm` branch `feat/dev-task-176-v04-greenfield-20261229` @ `fe1697b5c8a2122b15d0322c524e5faf943bd258`. All 33 method/path pairs are present; no path/method mismatch was found. DTO spot checks for Subject, Discussion, timeline, Output update, Workspace, cognition refresh, GoalChat and Handoff wrappers are compatible.
- The provider-owned HTTP contract remains DRAFT and only enumerates new Discussion/Subject routes at route level; retained GoalChat/Goal/Output/Workspace/Domain Context/cognition/refresh/discovery/Handoff/lifecycle/Execution families are mostly summarized. Central IVP remains explicitly pending full route-level extraction. This audit is implementation comparison, not contract approval.
- The V0.4 route set is not yet on backend `master` (which remains at `01018163`); it exists on the DEV-TASK-176 greenfield branch. No runtime/deployment availability is claimed.
- Identified backend operations not currently consumed by the adapter, including Goal creation (`POST .../goals`), context-reference projection listing, Domain Object detail/activation, direct cognition/refresh detail, Execution assignments/cancel and collaboration-mode PATCH. These are not automatically defects; map them to accepted ACs before adding UI. The Workbench currently imports Goal list/update/confirm but not Goal create.
- No frontend or backend code was changed. No PR, merge, release or deployment was performed. Frontend tests/typecheck/lint/build remain unexecuted.

## 2026-12-30 follow-up — AC-UI-202 Goal proposal workflow gap

- Re-read the Owner-authorized HCI-01 developer handoff §3.3 and Owner-confirmed UI specification AC-UI-02. They require the user to view, edit and explicitly confirm a Goal proposed by the LLM; ordinary conversational agreement is not confirmation.
- DEV-TASK-176 greenfield orchestration emits structured `goal_proposals` inside `team_reply.metadata.goal_chat_envelope`. Its provider routes include `POST /v1/pm/goal-chats/{goal_chat_id}/goals` (create Pending), `PUT .../goals/{goal_id}` (edit) and `POST .../goals/{goal_id}/confirm` (explicit confirmation).
- At the time this gap was identified, the V0.4 frontend only listed, edited and confirmed already persisted Goals; it did not parse/render `goal_chat_envelope.goal_proposals` or expose `createGoalV04`. The implementation follow-up below closes this source-level gap, pending validation.
- AC-UI-202 is reclassified **PARTIAL**. Required bounded follow-up: render provider-owned proposal metadata, create Pending Goal only after explicit user action, then allow edit and a separate explicit Confirm action. No automatic persistence/confirmation from LLM output or ordinary conversation.
- Backend Goal create currently has no documented idempotency key. Before implementing, define how the UI avoids duplicate Goal creation when a request succeeds server-side but the response is lost; do not assume a retry is safe.
- Governance evidence: `result/DEV-TASK-177/FRONTEND-API-ROUTE-AUDIT-2026-12-30.md`, `UI-AC-TRACEABILITY.md`, and `result/DEV-TASK-177/README.md`.

## 2026-12-30 follow-up — AC-UI-202 Goal proposal implementation

- Implemented on `Idevance/ai-pm-frontend` branch `feat/dev-task-177-goal-chat-v04-vue3`, current HEAD `8b34411766cc313be5ac9b8f3d147a07994eea95`.
- Added `createGoalV04` for the provider `POST /v1/pm/goal-chats/{goal_chat_id}/goals` route.
- V0.4 Workbench now scans provider-ordered opaque Timeline pages for the latest team reply, reads `metadata.goal_chat_envelope.goal_proposals`, and renders proposal fields in the Goal panel. The user must explicitly choose “Create as Goal”; this creates a Pending Goal. Existing edit and explicit Confirm actions remain separate. No LLM proposal is auto-persisted or auto-confirmed.
- Retry behavior: because the provider create operation has no idempotency key, an errored POST triggers a Goal-list reconciliation and compares newly-seen Goal IDs plus all proposal fields. If a matching new Goal exists, it is adopted into the local projection; if reconciliation itself fails, the proposal action is disabled for the current view to avoid a blind retry. This is client-side best effort, not a server-side idempotency guarantee.
- Added adapter route/response test, Workbench test proving explicit user action is required and confirmation is not automatic, later-Timeline-page proposal regression test, and EN/zh-CN retry error messages.
- Current exact HEAD has no GitHub Actions runs and no commit statuses. Vitest, typecheck, ESLint, Prettier, i18n/UI checks and production build remain unexecuted. Runtime integration is not claimed.
- Central matrix and result index updated. AC-UI-202 implementation is present; it is not marked validated or accepted until test execution and provider integration evidence are available.

## 2026-12-30 follow-up — AC-UI-217 full Working Cognition expansion

- Owner-confirmed UI spec §7.2A requires a summary-first Working Cognition view with explicit full-content expansion. Frontend branch `feat/dev-task-177-goal-chat-v04-vue3` now adds `getSubjectCognitionV04` and calls `GET /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/cognition?include=full` only after the user expands the section.
- The full response renders provider cognition notes and object summary/detail fields while retaining the non-authoritative authority marker/version. Subject/GoalChat request-version guards prevent stale full-content responses from replacing the active drawer.
- Added API route test and Workbench test proving the full read is not called before explicit expansion. Tests are authored, not executed.
- Remaining AC-UI-217 gap: Owner-confirmed UI spec §7.2B requires click-to-inspect formal Domain Object details. Current list projection is shown, but the provider detail route returns the same `ResolvedDomainObject` fields as list and exposes no separate detail body. This requires provider DTO/contract clarification; frontend must not infer detail from Working Cognition.
- Current frontend HEAD: `8b34411766cc313be5ac9b8f3d147a07994eea95`; exact HEAD has no Actions run/status. No test/typecheck/lint/build execution is claimed.
