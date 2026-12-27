# DEV-TASK-178 — React 前端第二批公共 UI 组件实施

- Task ID: `DEV-TASK-178`
- Goal: `DEV-GOAL-001`
- Type: **IMPLEMENTATION + VALIDATION + DOCUMENTATION**
- Status: **In Progress**
- Authorization: **Authorized — Owner 2026-12-27 指示“获取 main 最新代码。然后继续执行公共组件”；范围仅限本 Task §2**
- Last Updated: `2026-12-27`
- Owner: Idevance Frontend Owner；协调/集成/代码验收：Project Control Session
- Execution Links: [Governance Issue #68](https://github.com/Idevance/dev-ai-om/issues/68)；[Implementation branch](https://github.com/Idevance/frontend/tree/feat/dev-task-178-shared-ui-primitives)
- Result Directory: `result/DEV-TASK-178/`
- Related Tasks / decisions:
  - DEV-TASK-175 — Button / IconButton first batch; merged to frontend main.
  - Owner-confirmed shared component roadmap: Button → Input, Card, Badge, Tabs, StatusNotice → Panel, Drawer, Dialog, SplitPanel.
- Source baseline:
  - `Idevance/frontend` `main` @ `e2eeb3c81475263546bbd9b641c2e3f29e92dce6` (latest verified main at dispatch).
  - Implementation branch `feat/dev-task-178-shared-ui-primitives` created from that exact SHA.
  - Shared Button baseline is present at `src/components/Button.tsx`, `IconButton.tsx`, and `src/components/index.ts`.
  - Repository-local enforcement baseline: `AGENTS.md` blob `3d8e8361d3a955a7fbaee847ca8dc98521fd964c`.

## 1. Objective

在 React 前端建立第二批真正可复用的公共 UI primitives：`Input`、`Card`、`Badge`、`Tabs`、`StatusNotice`。将现有可归一化的交互与展示模式收敛到公共组件，使业务页面组合公共组件而不是重复定义基础视觉、语义和交互规则。

本 Task 是有界的公共组件实施切片，不建设完整 Design System，不重新决定产品全局视觉语言。

## 2. Scope

1. 先盘点当前 main 上与输入控件、卡片容器、状态徽标、Tabs、状态通知相关的实际 JSX/CSS/test 用法，记录可复用现状和例外。
2. 实施有类型约束的公共组件：
   - `Input`：基于原生 input，保留完整原生表单语义；明确 label / description / error / disabled / required / invalid 的可访问关联；不接管业务状态。
   - `Card`：只统一容器结构和现有视觉基线；提供最小可证实的 header/body/footer slots 或等价 children API，不加入业务布局/数据语义。
   - `Badge`：只表达短状态/分类标签；variant 必须来自当前实际使用场景，不预先扩充无依据的颜色词表。
   - `Tabs`：使用语义化 tablist/tab/tabpanel；键盘导航、焦点、选中态、ARIA 关系必须完整；保留当前页面导航语义，不把链接导航误改成状态 Tabs。
   - `StatusNotice`：提取现有状态通知模式，支持明确的语义状态和可访问通知角色；不得把普通静态说明误标为 live region。
3. 从现有 `src/styles.css` 提取并复用当前视觉值，继续使用 CSS Custom Properties 和单一应用级样式表；不另起色板/字体/圆角体系。
4. 迁移经盘点确认适用的现有页面用法；保持业务行为、表单提交、路由导航、权限、数据和状态管理不变。无法合理归一化的模式须记录理由，不强行套组件。
5. 更新公共导出入口 `src/components/index.ts`，并在 `AGENTS.md` 增加 Input/Card/Badge/Tabs/StatusNotice 的复用要求与局部重定义禁令。
6. 为组件契约、键盘/ARIA、表单语义、状态和迁移回归建立测试。
7. 运行 lint、typecheck、tests、production build，并提交精确 HEAD 的验证报告。

## 3. Non-goals

- 不实施 Panel、Drawer、Dialog、SplitPanel（留待后续批次）。
- 不建设完整 Design System；不抽取未列入本 Task 的其他公共组件。
- 不引入 shadcn/ui、Radix、Tailwind、CSS-in-JS 或其他 UI/样式依赖；不修改 package dependencies / lockfile。
- 不重设计全局色板、字体、页面布局或产品 IA；只提取当前实际存在的视觉基线。
- 不修改认证、会话、路由、后端 API、协议、权限、数据模型或业务行为。
- 不修改其他仓库；不合并 PR、不发布、不部署、不触碰生产或共享数据。

## 4. Inputs and constraints

- `Idevance/dev-ai-om` 是跨项目产品、领域、架构、需求和开发流程文档的唯一权威来源。
- `Idevance/frontend/AGENTS.md` 规定公共 Button/IconButton 是唯一按钮视觉/基础交互入口；本 Task 不得削弱该约束。
- 技术基线：React 19 + TypeScript；CSS Custom Properties + 单一应用级样式表；不锁定第三方组件库。
- 新组件 API 必须由实际用例驱动，保持最小；不得先构建庞大、抽象化、无法验证的通用框架。
- 业务状态由调用方控制；组件不内置请求、缓存、权限或领域逻辑。
- `Tabs` 仅用于同一页面内内容切换；导航链接仍使用 Router Link。
- 任何不确定的视觉差异，优先沿用现状并记录，不擅自发明设计规则。

## 5. Deliverables

1. Public typed `Input`, `Card`, `Badge`, `Tabs`, `StatusNotice` components.
2. Explicit exports from `src/components/index.ts`.
3. Minimal shared CSS tokens/classes extracted from existing styles.
4. Applicable existing usages migrated, with documented exceptions.
5. Component and regression tests.
6. Updated `AGENTS.md` component reuse rules.
7. Delivery report with exact branch/base/final SHA, changed files, AC mapping, test totals, CI evidence and known limitations.

## 6. Verification baseline

- Repository: `https://github.com/Idevance/frontend`
- Base branch / SHA: `main @ e2eeb3c81475263546bbd9b641c2e3f29e92dce6`
- Work branch: `feat/dev-task-178-shared-ui-primitives` (created from exact base SHA).
- Runtime: use repository-supported Node version; record actual version and any CI/runtime deviation. Do not modify global toolchain.
- Required commands: inspect `package.json` scripts on the pinned base, then run the applicable lint, typecheck, test and build commands; do not assume script names without verifying.
- Coverage matrix:
  - Input normal / required / disabled / invalid / error / description / native form submit — Applicable.
  - Card composition / optional header-footer / responsive overflow and semantic landmarks — Applicable.
  - Badge variants / long text / decorative vs informative semantics — Applicable.
  - Tabs pointer / keyboard arrows / Home-End / focus / selected state / ARIA linkage / panel association — Applicable.
  - StatusNotice status variants / role semantics / static vs live announcement — Applicable.
  - Auth, permission and API behavior — N/A; no such changes are authorized.
  - Build, lint, typecheck and all tests — Applicable.
- Baseline provenance: frontend main HEAD verified from GitHub commit history on 2026-12-27; exact CI state must be re-read for the actual final HEAD.

## 7. Acceptance criteria

- [ ] AC-178-01: All five public components exist with minimal, strongly typed and documented contracts.
- [ ] AC-178-02: Public export entry point is explicit and stable.
- [ ] AC-178-03: Visual styles reuse existing baseline; no unrelated redesign or new dependency.
- [ ] AC-178-04: Input retains native form behavior and accessible label/description/error relationships.
- [ ] AC-178-05: Tabs implements correct ARIA and keyboard interaction; navigation links are not converted to tabs.
- [ ] AC-178-06: Badge and StatusNotice semantics/variants are evidence-driven and accessible.
- [ ] AC-178-07: Applicable existing usages are migrated; exceptions are documented with path and rationale.
- [ ] AC-178-08: AGENTS.md mandates reuse and prohibits page-level redefinition of shared contracts.
- [ ] AC-178-09: Component/regression tests, lint, typecheck and production build pass on final HEAD; CI evidence is recorded.
- [ ] AC-178-10: No auth/session/API/route/permission/business behavior or dependency changes; exact evidence and residual limitations are reported.

## 8. Dependencies and risks

- Dependencies: DEV-TASK-175 shared Button/IconButton already merged to main.
- Risks:
  - Existing page patterns may differ semantically despite visual similarity.
  - Tabs keyboard behavior and ARIA relationships are easy to implement incompletely.
  - Generic Card/Badge APIs can overfit or freeze unapproved visual language.
  - Form controls can accidentally change validation or submit behavior.
- Mitigation: inventory first; derive APIs from concrete call sites; preserve native semantics; add keyboard/ARIA and regression tests; keep variants minimal.

## 9. Authorization boundary

- Authorized actions: create/modify source, tests and frontend-local `AGENTS.md` only in `Idevance/frontend` branch `feat/dev-task-178-shared-ui-primitives`; run validation; push commits to this branch; create a Draft PR targeting `main` if permissions allow; prepare delivery evidence.
- Prohibited actions: modify other repositories except this Task's central governance record; modify dependencies/lockfile; alter `main` or other branches; force-push; merge PR; release/deploy; change auth/session/API/route/permission/business semantics; destructive/shared/production operations.
- Authorization source: Owner 2026-12-27 instruction “获取 main 最新代码。然后继续执行公共组件”.
- Stop conditions: baseline drift; missing product/architecture decision beyond existing visual baseline; migration changes business semantics; new dependency or cross-repository contract required; required source/test evidence cannot be obtained.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-27 | Project Control Session | Verified latest frontend main HEAD and read current shared component contract | [main HEAD](https://github.com/Idevance/frontend/commit/e2eeb3c81475263546bbd9b641c2e3f29e92dce6); [AGENTS.md](https://github.com/Idevance/frontend/blob/main/AGENTS.md) |
| 2026-12-27 | Project Control Session | Created isolated branch from exact main HEAD and registered governance Issue #68 | [branch](https://github.com/Idevance/frontend/tree/feat/dev-task-178-shared-ui-primitives); [Issue #68](https://github.com/Idevance/dev-ai-om/issues/68) |

## 11. Status log

- 2026-12-27: Created as **In Progress / Authorized** — Owner explicitly instructed continuation of the public component work; authorization limited to §2 and §9. Actor: Project Control Session.

## 12. Completion / closure

Do not mark Completed until all acceptance criteria are evidence-backed and Project Control Session records code acceptance. Merge remains a separate Owner decision.
