# DEV-TASK-178 — React 前端第二批公共 UI 组件实施

- Task ID: `DEV-TASK-178`
- Goal: `DEV-GOAL-001`
- Type: **IMPLEMENTATION + VALIDATION + DOCUMENTATION**
- Status: **Paused — Blocked（Owner 前端线暂停令，[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)，2026-12-27）**——Phase A–G 已交付入 [PR #11](https://github.com/Idevance/frontend/pull/11)（OPEN，保持原样：不合并、不关闭，D31-3）；Project Control Session 验收与后续批次未发生即冻结
- Authorization: **Suspended — Owner 暂停令（DEV-决策-031，2026-12-27）**；原授权 2026-12-27 指示“获取 main 最新代码。然后继续执行公共组件”，范围仅限本 Task §2。恢复须 Owner 明确决定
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


---

## 13. Owner amendment — adopt mature third-party UI foundations (2026-12-27)

**This section supersedes conflicting implementation constraints in §§2–9.** The original no-dependency / no-shadcn / no-Radix / no-Tailwind constraints are withdrawn by explicit Owner decision.

Owner decision: “可以引入，尽量采用成熟的第三方库解决。尽量不要自己写。”

### 13.1 Approved technical direction

- Adopt **shadcn/ui** as the source-managed component system.
- For a new integration, use **Base UI** as the shadcn primitive foundation (the current shadcn default), unless a concrete compatibility finding justifies Radix.
- Adopt **Tailwind CSS v4** as the component styling utility layer required by the current shadcn setup.
- Preserve Idevance product ownership of component contracts, design tokens, themes, and usage governance.
- Keep existing CSS Custom Properties as the canonical design-token values; map them into shadcn/Tailwind theme variables rather than replacing the Idevance visual language with stock shadcn defaults.
- Use the shadcn CLI to generate/add upstream components. Do not hand-reimplement primitives already provided by shadcn/Base UI.
- Keep Idevance wrappers thin and semantic. Feature/business pages import from the Idevance shared component entry point, not directly from generated primitive files.
- Existing Button / IconButton remain the only business-facing button API. Rebase their implementation on the generated shadcn component where practical, preserving the accepted public contract and accessibility rules.

### 13.2 Component sourcing policy

Prefer upstream/generated implementations for:
- Button, Input, Textarea, Label, Checkbox, Radio Group, Select, Combobox;
- Card, Badge, Alert (used by the Idevance StatusNotice wrapper);
- Tabs, Accordion, Collapsible;
- Dialog, Alert Dialog, Drawer/Sheet, Popover, Tooltip, Dropdown Menu;
- Table, Scroll Area, Separator, Skeleton, Avatar, Command;
- Toast/notifications via the currently recommended shadcn integration (Sonner).

Only add a component when a real product use case exists. Do not install the entire catalogue pre-emptively. Avoid bespoke focus management, keyboard navigation, portal positioning, collision handling, ARIA state machines, and form primitives when the selected library already provides them.

### 13.3 Styling and dependency integration

- Use Tailwind CSS v4 and the Vite integration documented by shadcn.
- Configure shadcn for the existing React + TypeScript + Vite project; preserve current build/test scripts and path aliases where possible.
- Keep the current Idevance palette, typography, radius, spacing, and surface tokens. No stock theme replacement or visual redesign is authorized.
- Use the official shadcn CLI and lock exact resolved package versions in the package manager lockfile.
- Record each direct dependency, why it is needed, and whether it is runtime or development-only.
- Do not add parallel component libraries (e.g. Mantine, MUI, Ant Design, Chakra) or a second primitive foundation without a separate decision.
- Do not introduce form/state/data libraries (React Hook Form, Zod, TanStack Query, etc.) merely because they are popular; add them only when a concrete use case justifies them.

### 13.4 Revised execution sequence

1. Hold PR #10; do not merge the previous bespoke implementation.
2. Re-read latest frontend/main and create a fresh implementation branch from its exact HEAD.
3. Inspect current components, styles, tests, Vite/TypeScript configuration and package manager before changing anything.
4. Initialize shadcn with Base UI and Tailwind v4 using the official Vite existing-project instructions; verify compatibility with React 19 and the repository's Vite version.
5. Add only the components needed by the current real call sites. Preserve the accepted Idevance Button/IconButton API; replace internals rather than creating a competing button API.
6. Migrate current second-batch call sites to generated components or thin Idevance wrappers. Remove duplicate hand-written implementations where safe.
7. Validate lint, typecheck, all tests, production build, accessibility/keyboard behavior, and visual token preservation.
8. Report dependency and bundle impact, exact generated upstream component provenance, changed files, and acceptance evidence. Keep PR draft until Project Control Session accepts the result.

### 13.5 Revised acceptance additions

- AC-178-11: shadcn is configured using Base UI and Tailwind v4, or a documented evidence-based exception is approved.
- AC-178-12: The current real call sites use generated/upstream components through Idevance wrappers; no unnecessary hand-built equivalents remain.
- AC-178-13: Existing Idevance design tokens and accepted Button/IconButton public contracts are preserved.
- AC-178-14: Dependencies are minimal, justified, locked, and pass security/license/build checks available in the repository.
- AC-178-15: Business pages do not import raw generated primitives directly; shared Idevance exports remain the governance boundary.

### 13.6 Status

- 2026-12-27: Owner approved third-party component foundations and directed minimizing bespoke implementation.
- PR #10 is **HOLD / SUPERSEDED APPROACH**. Its current implementation is not accepted and must not be merged.
- A fresh branch must start from the latest frontend/main HEAD; do not continue from the old DEV-TASK-178 base.
- 2026-12-27 (implementation): Phase A-F (shadcn/Base UI + Tailwind v4 setup, token mapping, 7 generated primitives + thin Idevance wrappers, page migrations, governance update) delivered at `Idevance/frontend` `feat/dev-task-178-shadcn-base-ui` @ `3ea874d`, CI run 52091062060 SUCCESS; report at `result/DEV-TASK-178/IMPLEMENTATION-REPORT.md`; PR #11 created by Owner (UI), body seeded from the prepared material.
- 2026-12-27 (implementation): Phase G (Application Shell layout architecture — header top-right account, generated-sidebar primary nav with icon rail / drawer modes, three workspace layout modes via `workspaceModes.ts`, independent panel collapse/restore, narrow-viewport sheet overlays) delivered at the same branch @ `f275ae3`; PR-CI run 52094694197 SUCCESS; report at `result/DEV-TASK-178/PHASE-G-IMPLEMENTATION-REPORT.md`. Local gates at final HEAD: lint 0 / typecheck 0 / tests 201/201 / build OK.
- Awaiting Project Control Session acceptance of PR #11 (Ready state; Owner may convert to Draft). Merge, acceptance records and any dark-theme or later-batch component decisions remain Owner-owned.

## Status log — 2026-12-27（暂停登记）

- **Paused by Owner decision**（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) D31-1）：Status In Progress → **Paused / Blocked**；Authorization → **Suspended**；恢复须 Owner 明确决定。
- 冻结内容：PR #11 保持 **OPEN** 原样（不合并、不关闭，D31-3）；Project Control Session 代码验收未完成即冻结；旧 PR #10 已 CLOSED（方案取代）不变；后续批公共组件路线（Panel/Drawer/Dialog/SplitPanel 及暗色主题）随暂停冻结。
- Actor: 项目控制会话（治理登记；本条不产生实现授权）。
