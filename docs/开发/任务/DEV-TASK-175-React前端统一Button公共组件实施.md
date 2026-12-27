# DEV-TASK-175 — React 前端统一 Button / IconButton 公共组件实施

- Task ID: `DEV-TASK-175`
- Goal: `DEV-GOAL-001`
- Type: **IMPLEMENTATION + VALIDATION + DOCUMENTATION**
- Status: **Paused — Blocked（Owner 前端线暂停令，[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)，2026-12-27）**——执行交付已发生（result 归档 EXECUTION-DELIVERY / COORDINATOR-VERIFICATION-2026-12-27；冻结事实：PR #9 已 **MERGED** 到 frontend main），Project Control Session 代码验收与 Owner 验收未完成即冻结；任务文件状态在暂停前滞留为 Ready，如实记录
- Authorization: **Suspended — Owner 暂停令（DEV-决策-031，2026-12-27）**；原授权 2026-12-27「go」仅限本 Task 明确列出的 frontend Button 组件实施、迁移、测试与本地执行护栏。恢复须 Owner 明确决定
- Last Updated: `2026-12-27`
- Owner: Idevance Frontend Owner；协调/集成/代码验收：Project Control Session
- Execution Links: [Governance Issue #67](https://github.com/Idevance/dev-ai-om/issues/67)；[Implementation branch](https://github.com/Idevance/frontend/tree/feat/dev-task-175-button-system)
- Result Directory: `result/DEV-TASK-175/`
- Related Tasks / decisions:
  - DEV-TASK-165 / DEV-TASK-169 — React architecture work; full architecture candidate is not yet Owner-accepted. This Task does not claim to finalize or amend that architecture.
  - DEV-TASK-167 — React App Shell implementation; PR #7 remains open / Draft.
  - DEV-TASK-170 — React authentication implementation; delivery is pending code acceptance.
  - Owner-confirmed in this conversation: Button must be a shared component from the beginning to ensure product-wide consistency; business pages must not independently define button appearance or baseline interaction behavior.
- Source baseline:
  - `Idevance/frontend` `feat/dev-task-170-auth` @ `7419a4ac75dd0164335542a89e50f7f7e7c5d6c7`
  - New implementation branch `feat/dev-task-175-button-system` created from that exact baseline; compare verified identical at dispatch preparation.
  - `package.json` blob `61c8721d9429c60b08178995dc712e152b6b938f`
  - `src/styles.css` blob `352b196a521f54c06e01b7d4f4133f9d96b4ed94`
  - `src/app/AppShell.tsx` blob `77a50b54f45b93fc1c44cb708fd33a1f65e76532`
  - `src/app/router.tsx` blob `886f3cdd3fd516c1d071c587ede21340d13c6b0a`
  - `src/auth/pages/LoginPage.tsx` blob `c3549d37dcd133605faa4df3ac679eb22961d690`
  - `src/auth/routes/RequireAuth.tsx` blob `86021ec4b1eab132ff2157efce4cc40c3a0ef384`
  - `frontend/AGENTS.md` blob `9c1e333a78e44bfc5cc78c1bcf9efbdf4c239732`

## 1. Objective

建立 React 前端第一套真正统一的公共交互组件：`Button` 与 `IconButton`。统一所有现有业务/功能页面按钮的视觉、状态、行为和可访问性，使后续页面只能组合公共组件，不得自行定义按钮基础外观和交互规则。

本 Task 是有界的 frontend 实施切片，不是完整 Design System 项目，也不重新决定全局产品视觉语言。

## 2. Scope

1. 实施有类型约束的公共 `Button` 与 `IconButton`，置于 frontend 共享 UI 组件目录；通过明确的公共导出入口供业务页面使用。
2. 从当前 `src/styles.css` 和现有按钮用法提取视觉基线，保留现有品牌色、尺寸、圆角、字体和边框风格；新增必要的 Button 专用 CSS Custom Properties，避免另起一套视觉体系。
3. 定义并实现最小语义契约：
   - 由实际现有使用场景决定必要的 variants，不为尚无需求的场景堆叠 variant；
   - 明确 size、默认 HTML button type、full-width/layout 需求；
   - 支持 disabled、loading、active/toggle、leading/trailing icon；
   - IconButton 必须要求可访问名称（例如 `aria-label`），图标装饰性内容不得重复读屏；
   - 保留原生 button 键盘、焦点和表单语义；loading 必须阻止重复触发，并如实暴露忙碌状态。
4. 迁移当前 frontend `src/` 下所有生产 UI 的按钮控件至公共组件；仅允许公共组件内部保留原生 `<button>`。若确有不能迁移的原生按钮，必须在交付报告逐项说明理由和路径。
5. 在 `frontend/AGENTS.md` 增加强制规则：业务/feature 页面必须使用公共 `Button` / `IconButton`；不得本地重写按钮颜色、尺寸、边框、圆角、hover/active/focus/disabled/loading 行为；需要新语义时扩展公共契约，不得绕过。
6. 为组件契约、交互状态、可访问性和页面迁移建立测试。
7. 更新必要的 frontend 本地实现说明；不得在 frontend 创建新的产品/跨项目设计权威文档。

## 3. Non-goals

- 不建设完整 Design System；不在本 Task 顺带抽取 Input、Select、Card、Badge、Tabs、Dialog、Drawer 等组件。
- 不引入 shadcn/ui、Radix、Tailwind、CSS-in-JS 或其他组件/样式依赖；不改动 package dependencies 或 lockfile。
- 不重设计全局色板、字体、页面布局或产品 IA；只提取并规范当前已有 Button 视觉基线。
- 不修改认证、会话、路由、后端 API、协议、权限、数据模型或业务行为。
- 不修改 `Idevance/ai-pm-frontend`、`Idevance/ai-pm`、`Idevance/infra` 等其他仓库。
- 不合并 PR、不发布、不部署、不触碰生产或共享数据。

## 4. Inputs and constraints

- `Idevance/frontend/AGENTS.md`：`Idevance/dev-ai-om` 是产品、领域、架构、需求和开发流程的唯一项目级文档权威来源。
- `docs/architecture/phase-1-decisions.md`：React + TypeScript；CSS Custom Properties + 一个应用级样式表；不提前锁定第三方组件库。
- Existing visual baseline in `src/styles.css` includes `--ink`, `--ink-soft`, `--ink-muted`, `--line`, `--line-strong`, `--accent`, `--accent-soft`, `--radius`, `--radius-sm`; existing primary/secondary button rules currently define 36px minimum height, 9px radius, 12px text and 650 weight.
- Preserve the existing app shell and authentication semantics. The Task is limited to presentation-component extraction and button interaction consistency.
- Current auth branch report claimed 159 tests passing and clean lint/typecheck/build; this claim is not a verified CI result for the current branch. Executor must run baseline checks before editing and record actual outcomes.
- PR #7 CI runs `51928096855` and `51928100367` passed for its earlier App Shell head; they do not validate the current auth branch or this Task.

## 5. Deliverables

1. Shared `Button` and `IconButton` components with documented TypeScript props and semantic behavior.
2. Shared Button styles and narrowly scoped CSS tokens in the existing application stylesheet.
3. All current production button usages migrated, with no feature-local button skinning.
4. Updated `frontend/AGENTS.md` enforcement rule.
5. Component and regression tests.
6. Implementation report with exact branch/base/final SHA, changed files, command output, test totals, accessibility notes, remaining native-button exceptions (if any), and known limitations.

## 6. Verification baseline

- Repository: `https://github.com/Idevance/frontend`
- Base branch: `feat/dev-task-170-auth`
- Base SHA: `7419a4ac75dd0164335542a89e50f7f7e7c5d6c7`
- Work branch: `feat/dev-task-175-button-system` (created from and initially identical to base)
- Node: repository engine allows `^22.12.0 || >=24.0.0`; CI baseline is Node 22.
- Commands: `npm ci --ignore-scripts`, `npm run lint`, `npm run typecheck`, `npm run test`, `npm run build`.
- Existing CI: App Shell PR #7 runs above are historical baseline only; current task must obtain fresh CI evidence through the normal PR/CI path if available.
- Coverage matrix:
  - Normal: all variants/sizes, children, icon slots, full-width behavior — Applicable.
  - Error/state: disabled/loading; repeated activation prevention — Applicable.
  - Boundary: empty icon label / missing accessible name must be rejected by types or tested runtime contract — Applicable.
  - Keyboard/accessibility: native keyboard activation, visible focus, accessible name, aria-busy, aria-pressed — Applicable.
  - Auth/permissions: no authorization behavior changes — N/A, state reason in report.
  - API/protocol: no network or wire changes — N/A, state reason in report.
  - Build/release: lint, strict typecheck, Vitest, production build — Applicable; no release/deploy.
  - Docs/config: AGENTS rule and local documentation consistency — Applicable.
- Baseline drift or a material conflict with current branch state must be reported before edits; do not reset or overwrite the branch.

## 7. Acceptance criteria

- [ ] AC-175-01: Public typed `Button` and `IconButton` exist and have a clear import/export contract.
- [ ] AC-175-02: Visual defaults derive from current CSS baseline; no unrelated redesign or new dependency.
- [ ] AC-175-03: Variants/sizes/states are explicit and tested; default button type is safe (`button` unless submit/reset explicitly requested).
- [ ] AC-175-04: Disabled/loading cannot trigger duplicate actions; busy/pressed/disabled semantics are exposed correctly.
- [ ] AC-175-05: IconButton has a required accessible name; keyboard/focus behavior remains native and visible.
- [ ] AC-175-06: All production UI buttons under `src/` use shared components, except documented justified exceptions.
- [ ] AC-175-07: Feature pages cannot locally override the shared visual/interaction contract; AGENTS.md rule is explicit.
- [ ] AC-175-08: Tests, lint, typecheck and production build pass on final HEAD.
- [ ] AC-175-09: No auth/session/routing/API/permission behavior changes; diff contains no unrelated refactor.
- [ ] AC-175-10: Delivery report maps every criterion to exact evidence and identifies any remaining limitations.

## 8. Dependencies and risks

- Dependencies: DEV-TASK-167 App Shell and DEV-TASK-170 auth code are present on the pinned base branch. Their own acceptance/merge state remains separate; do not change their status.
- Risks:
  - inconsistent legacy button usage may be missed by incomplete search;
  - replacing specialized toggle/submit controls may subtly change semantics;
  - global CSS specificity may allow feature styles to override shared appearance;
  - introducing unused variants may prematurely freeze design decisions.
- Mitigation: inventory all `<button>` elements and button-specific CSS first; test each migrated interaction; keep variants minimal and evidence-driven.

## 9. Authorization boundary

- Authorized actions: create/modify source, tests and frontend-local `AGENTS.md` only in `Idevance/frontend` branch `feat/dev-task-175-button-system`; run local validation; push commits to that branch; create a draft PR targeting `feat/dev-task-170-auth` if repository permissions allow; provide a delivery report.
- Prohibited actions: modify other repositories; modify dependencies/lockfile; merge PR; release/deploy; change backend/API/protocol/auth semantics; alter the parent branch; force-push; perform destructive or shared/production operations.
- Authorization source: Owner 2026-12-27 current conversation confirmed shared Button principle and instructed `go` to proceed.
- Stop conditions: exact base differs from pinned SHA; any required product/architecture decision exceeds the current CSS baseline; migration would alter auth/session/routing/business behavior; new dependency or cross-repository contract appears necessary; write permission or required CI access is unavailable.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-27 | Project Control Session | Verified frontend base branch resolves to `7419a4ac75dd0164335542a89e50f7f7e7c5d6c7`; created isolated implementation branch | [Base commit](https://github.com/Idevance/frontend/commit/7419a4ac75dd0164335542a89e50f7f7e7c5d6c7); [branch](https://github.com/Idevance/frontend/tree/feat/dev-task-175-button-system) |
| 2026-12-27 | Project Control Session | Registered governance Issue #67 and prepared this Task contract / handoff | [Issue #67](https://github.com/Idevance/dev-ai-om/issues/67) |

## 11. Status log

- 2026-12-27: Created as **Ready / Authorized** — Owner-confirmed direction and explicit `go`; authorization is limited to the scope in §9. Execution has not yet been confirmed. Actor: Project Control Session.

## 12. Completion / closure

Task remains In Progress only after execution begins. Do not mark Completed until all acceptance criteria are evidence-backed and Project Control Session records code acceptance. Merge remains a separate Owner decision.

## Status log — 2026-12-27（暂停登记）

- **Paused by Owner decision**（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) D31-1）：执行交付与合并事实保留（冻结事实：PR #9 **MERGED**；[result 归档](../../../result/DEV-TASK-175/README.md) 含 EXECUTION-DELIVERY-2026-12-27 与 COORDINATOR-VERIFICATION-2026-12-27）；状态在本登记时由滞留的 Ready 直接转 **Paused / Blocked**，Authorization → **Suspended**；代码验收随暂停令冻结，恢复须 Owner 明确决定。
- Actor: 项目控制会话（治理登记；本条不产生实现授权）。
