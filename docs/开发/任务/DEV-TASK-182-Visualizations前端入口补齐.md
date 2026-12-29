# DEV-TASK-182 — 项目级 Visualizations 前端入口补齐（ai-pm-frontend）

- Task ID: `DEV-TASK-182`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + DOCUMENTATION`
- Status: **In Progress**
- Authorization: **Authorized（bounded）— Owner 2026-12-30「那么可以执行了」激活；仅限 `ai-pm-frontend` 前端入口补齐实现与验证**
- Last Updated: `2026-12-30`
- Owner: Idevance Project Owner
- Target repository: [`Idevance/ai-pm-frontend`](https://github.com/Idevance/ai-pm-frontend)
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-182/` — create/populate when durable execution artifacts are produced
- Related Requirements / Work Items: 无独立需求编号；对应既有项目级 Visualizations 工作区（`/project/visualizations`）
- Source baseline（2026-12-30 登记时实读）：
  - `Idevance/dev-ai-om` `main@866ebfda`（origin/main，登记时 HEAD）
  - `Idevance/ai-pm-frontend` 本地快照 `feat/dev-task-177-goal-chat-v04-vue3@69b842148f4347d50e24a2b295af34bc82929dbb`（非 main，激活时必须重新核验当时 main）
  - 相关代码证据：`apps/web/src/components/shell/ContextPanel.vue`、`apps/web/src/components/viz/VizGraphTab.vue`、`apps/web/src/router/index.ts`、`apps/web/src/views/project/visualizations/VisualizationsView.vue`

## 1. Objective

补齐项目级 SeeCode/SVG 图形产物工作区的可发现入口：当前主视图路由 `/project/visualizations` 与数据读链路已经存在，但右栏 Graph 页签仅展示槽位列表、没有可点击跳转，主导航也没有入口。完成后，业务可从项目工作区右栏 Graph 页签直接进入当前项目的 Visualizations 工作区并看到既有 SVG 产物。

## 2. Scope

1. `VizGraphTab.vue`：槽位项或整行增加可点击跳转，并提供“打开图形工作区/查看全部”等明确动作；保留加载、空态、错误态。
2. 跳转携带正确项目上下文：`/project/visualizations?project_id=<current_project_id>` 或设计确认后的等价路由参数。
3. `VisualizationsView.vue`：读取并校验路由项目上下文（必要时回退到当前项目 store），处理缺失/无效 `project_id` 的明确提示。
4. `router/index.ts` / i18n：必要入口文案、可访问名称和键盘焦点；如设计需要，在项目上下文提供低侵入入口，但不做与可视化无关的导航重构。
5. 单元/组件测试：Graph 页签点击、路由参数、空态/错误态、键盘可访问性。

## 3. Non-goals

- 不修改 `pm-api` / `ai-pm` 后端接口，不新增 `viz_artifact` 对话卡信封；
- 不做产品级 Visualizations、不做 product scope 数据模型/API；
- 不改 VizSpec、SeeCode 适配器、artifact-service 或 SVG 生成管线；
- 不新增/重做图形渲染能力，不改变现有视觉规范与无关公共组件；
- 不合并、不部署、不发布。

## 4. Inputs and constraints

- 既有路由注释明确 `/project/visualizations` 不占主导航，设计入口 = 右栏 Graph 页签与对话卡；本任务只补前端可发现入口。
- `VizGraphTab.vue` 当前槽位项是普通展示元素，没有 `router.push` / 链接 / 按钮动作。
- `VisualizationsView.vue` 当前通过 `project_id` 加载槽位与产物，跳转必须保持当前项目一致，避免跨项目误取数。
- 前端为 Vue 3 + `ai-pm-frontend` 主线工作流；前端 CI 状态与门禁以激活时核验为准，按仓库现有本地门禁验证。

## 5. Deliverables

1. `ai-pm-frontend` 实现分支/提交：Graph 页签跳转、主视图参数读取与空错态、i18n、测试。
2. 测试与检查证据（精确 commit、命令、结果）；如产生持久报告，归档 `result/DEV-TASK-182/README.md`。
3. 独立评审/验收记录（按激活时约定）。

## 6. Verification baseline

- Source baseline：激活时重新核验 `ai-pm-frontend` 当时 main HEAD，并钉住精确 SHA；登记快照不作为实现基线。
- Behavior/contract baseline：既有 `/project/visualizations` 读链路不变；通过 `fetchArtifactSvgUrl` 读取静态 SVG 的既有行为不变；Graph 页签仅新增导航入口。
- Test baseline：现有 `ContextPanel` / `VizGraphTab` / router / Visualizations 相关单测（激活时确认精确命令）；新增/更新组件测试覆盖跳转与空错态。
- Coverage matrix：Graph 槽位点击正常路径；无槽位空态；项目上下文缺失；键盘操作；路由参数与当前项目一致；既有直接访问 URL 回归。逐项标记 Applicable/N/A 与理由。
- Exit criteria：目标入口可达且带正确项目上下文；既有直接路由与 SVG 展示无回归；测试/门禁通过；证据归档；Owner 验收。
- Baseline provenance：2026-12-30 实读本文件所列代码路径；未执行前端测试，未声称运行态验证。

## 7. Acceptance criteria

- [ ] 用户可从项目工作区右栏 Graph 页签点击槽位或明确动作，进入 `/project/visualizations` 且加载同一项目的图形产物。
- [ ] 直接访问/刷新 `/project/visualizations?project_id=...` 仍可用；缺失或无效 `project_id` 显示明确状态而非空白/错取其他项目。
- [ ] 交互具备键盘可达性、可访问名称，不破坏现有 Graph 页签布局与视觉规范。
- [ ] 新增/更新测试通过，精确提交与测试证据归档。
- [ ] 未触碰非目标范围（后端、产品级 scope、artifact-service、生成管线）。

## 8. Dependencies and risks

- Dependencies：Owner 激活；无硬性前置任务。
- Risks / blockers：与 DEV-TASK-183 共享 `VisualizationsView.vue` / router / Graph 入口，若并行实施需明确文件边界或由 183 先完成产品级页面抽象，避免冲突；`project_id` 查询参数与当前项目 store 不一致时需 fail-closed 或以当前授权项目为准。

## 9. Authorization boundary

- Authorized actions：仅限 `ai-pm-frontend` 前端入口与测试改动（Owner 2026-12-30「那么可以执行了」激活）。
- Prohibited actions：不得合并、部署、发布；不得修改后端/协议/artifact-service；不得做产品级 scope 或对话卡信封。
- Authorization source：Owner 2026-12-30 会话确认补入口方向并于「那么可以执行了」激活 Wave 1。
- Stop conditions：需要改后端/协议或涉及跨仓库契约；需要改变既有可视化视觉/数据契约；发现项目上下文无法安全确定。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-30 | 控制会话 | 登记任务契约（Proposed / Not Authorized） | 本文件；dev-ai-om main 登记提交 |
| 2026-12-30 | Owner | 「那么可以执行了」激活 Wave 1；授权 DEV-TASK-182 前端入口补齐 | Owner 会话指令 |
| 2026-12-30 | 控制会话 | 在独立 worktree 完成前端入口实现、测试与本地提交（未 push/PR） | 分支 `feat/dev-task-182-visualizations-entry@d6ed533`；[result/DEV-TASK-182/README.md](../../result/DEV-TASK-182/README.md) |

## 11. Status log

- 2026-12-30: Created as **Proposed / Not Authorized**。Owner 会话确认项目级可视化“前端缺入口”问题与补齐方向；仅登记任务契约，未授权代码实施。Actor：控制会话。
- 2026-12-30: Owner「那么可以执行了」激活；Status → **In Progress**，Authorization → **Authorized（bounded，ai-pm-frontend 前端入口实现/验证）**。Actor：Owner。
- 2026-12-30: 在独立 worktree `C:\projects\idevance\wt-dev-task-182-viz-entry`（分支 `feat/dev-task-182-visualizations-entry`，基线 `origin/main@ba44887`）完成实现并本地提交 `d6ed533a00ed40a7e30408d010163564b823837a`（8 files，+410/-87）。目标测试 3 files / 7 tests passed；`vue-tsc --noEmit --skipLibCheck` exit 0；改动文件 eslint exit 0；`check:i18n` 命名空间对齐通过，hardcode 检查因既有 `components/ui/button/Button.vue:54-55` 失败（非本次改动）。未 push、未开 PR。Actor：控制会话。

## 12. Completion / closure

未完成。仅在全部验收条件满足、测试证据归档且 Owner 验收后标记 Completed。