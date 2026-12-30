# DEV-TASK-183 — 产品级 Visualizations 服务调用图（AI-PM product scope）

- Task ID: `DEV-TASK-183`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW`（分阶段；Phase A 设计经独立评审 + Owner 批准后才进入 Phase B 实现）
- Status: **In Progress（Phase B 本地实现与验证完成，待独立评审/Owner 验收）**
- Authorization: **Authorized（Phase A design + Phase B implementation）— Owner 2026-12-30「那么可以执行了」激活 Wave 1；Owner 2026-12-30「go」授权推进 Phase B 本地实现。禁止 push/PR/合并/部署/发布，未修改 artifact-service**
- Last Updated: `2026-12-30`
- Owner: Idevance Project Owner
- Target repository: `Idevance/ai-pm`（primary）、`Idevance/ai-pm-frontend`（复用渲染/页面组件）；设计基线归 `Idevance/dev-ai-om`
- Execution Links: `ai-pm master@3b54a714`（`feat(viz): add product-scoped service call graph API`，本地）；`ai-pm-frontend feat/dev-task-183-product-visualizations@1eafd33`（`feat(viz): add product service call graph view`，本地）— 均未 push/PR
- Result Directory: `result/DEV-TASK-183/`
- Related：既有项目级可视化实现（`ai-pm/migrations/0020_visualization_artifact.sql`、`ai-pm/migrations/0061_viz_artifact_service_ref.sql`、`ai-pm/apps/pm-api/src/viz_handlers.rs`、`ai-pm-frontend/apps/web/src/views/project/visualizations/VisualizationsView.vue`）；分层决策见本文件 §4 与 §9；条件性后续任务 [DEV-TASK-184](DEV-TASK-184-ArtifactService-Scope-Free分层改造.md)
- Source baseline（2026-12-30 登记时实读）：
  - `Idevance/dev-ai-om` `main@866ebfda`
  - `Idevance/ai-pm` 本地快照 `feat/cognition-explorer-projc-bff@46806497f39f4e22f6785d1bb27ee6527b2c55ed`（非 master；激活时重新核验 master）
  - `Idevance/ai-pm-frontend` 本地快照 `feat/dev-task-177-goal-chat-v04-vue3@69b842148f4347d50e24a2b295af34bc82929dbb`（非 main；激活时重新核验 main）
- Phase B 实施基线（2026-12-30 fetch/实施时）：
  - `Idevance/ai-pm` `origin/master@ac8edfac` + 本地提交 `3b54a714`
  - `Idevance/ai-pm-frontend` `origin/main@b47250a` + 独立 worktree `C:\projects\idevance\wt-dev-task-183-product-viz` 分支 `feat/dev-task-183-product-visualizations@1eafd33`（基于 origin/main，独立于 DEV-TASK-182 分支）

## 1. Objective

在 AI-PM 内新增产品级 Visualizations，用于展示产品自身的服务调用/协作关系（如 AI-PM、Artifact Service、LMMS File Service、Cognition/PC/ProjC/KB、SEM、Runner 等之间的调用关系）。产品级与项目级复用同一套 VizSpec 模型、前端渲染组件与可选 SeeCode/SVG 生成管线，但拥有独立的 product scope 存储、路由和授权；artifact-service 保持下层产物服务，不感知 project/product 归属。

V1 目标是一个可读、可点、可溯源的**声明式/准静态服务调用图**：节点为服务/组件，边为 consumer → provider，边元数据包含协议、端点/方法、同步/异步、认证方式、实现状态。

## 2. Scope

### Phase A（设计前置，先行）

1. **产品级数据模型**：在 AI-PM `viz` schema 内设计 product scope 记录（候选：独立 `viz.product_artifact` 表，或对 `viz.artifact` 做 scope 化；需评估唯一索引、版本号、审批/发布状态、`service_artifact_id`/`service_version_id` 映射与迁移成本）。不得跨服务加外键。
2. **产品级 API 与授权**：设计 `/v1/pm/products/{product_id}/visualizations/...` 形态的读/写接口；以 Product membership 为授权锚；图上涉及关联 Project 节点时仅展示与 Product 有关联且调用者有权看到的项目，避免越权泄露。
3. **前端路由与复用**：设计 `/product/:productId/visualizations`（或等价）页面壳与产品导航入口；复用 `VizArtifactFrame` / `VizSpecTable` / `VizTracePanel` / `VizGraphTab` 及既有 VizSpec 渲染；明确与项目级 `VisualizationsView` 的参数化/组件抽离边界。
4. **服务调用图模型与数据源**：定义 `view.kind`（如 `service-call-graph`）及节点/边 schema；V1 数据来源为 `dev-ai-om` 协议注册表/架构文档整理的声明式拓扑或 AI-PM 内产品级声明数据，不使用 PC/ProjC/KB 中 `/see-code/...json` URL；明确 SeeCode SVG 离线生成与前端 live graph 的取舍。
5. **设计交付**：设计候选 + 独立评审 + Owner 批准；批准前不进入 Phase B 实现。

### Phase B（设计批准后另授权）实现

- AI-PM 迁移、领域/应用服务、产品级 API 与授权、产品级服务调用图数据（声明式拓扑）。
- 前端产品级路由/页面/入口与组件复用/抽离、产品级空错态、i18n、测试。
- 如采用 SeeCode SVG：由 AI-PM 侧调用既有渲染/产物管线并保存映射；不要求 artifact-service 新增 product scope。
- 组件/页面/服务测试、权限隔离与回归测试、证据归档。

## 3. Non-goals

- 不向 artifact-service `artifact.artifact` 增加 `product_id`，不要求 artifact-service 感知 project/product；scope-free 改造由 [DEV-TASK-184](DEV-TASK-184-ArtifactService-Scope-Free分层改造.md) 条件跟踪；
- 不做实时调用链/tracing、延迟/错误率/告警等可观测性 telemetry（后续另立任务）；
- 不从 PC/ProjC/KB 的 SeeCode URL 渲染，不新增 PC/ProjC/KB 图形存储；
- 不引入 SeeCode HTML/可交互 bundle 或 iframe 执行；
- 不改既有项目级 VizSpec/审批/发布语义；不破坏项目级 `/project/visualizations`；
- 不合并、不部署、不发布。

## 4. Inputs and constraints

- Owner 已确认架构分层（2026-12-30 会话）：artifact-service 是下层，只按 `tenant + artifact_id` 管理产物；AI-PM 是上层，维护 project/product 归属与 `service_artifact_id`/`service_version_id` 映射；产品级 V1 优先由 AI-PM 自管 product scope 并复用 VizSpec/前端渲染。
- 当前项目级：`viz.artifact` 有 `service_artifact_id`/`service_version_id`（迁移 0061），但整体是 project scope；全部 `/v1/pm/visualizations/*` 读面按 project_id 寻址。
- 当前 `ai-pm` 前端显示为静态 SVG（`<img>`/Blob URL），不是 iframe 或 SeeCode HTML。
- 产品级授权必须与项目级 project visibility 区分；遵守现有 Product–Project 关联与租户隔离约束。

## 5. Deliverables

1. Phase A：产品级 Visualizations 设计候选（数据模型、API/授权、页面/路由、服务调用图模型与数据源、非目标与风险）+ 独立评审 + Owner 批准记录。
2. Phase B：AI-PM 与 ai-pm-frontend 实现分支/提交、迁移、API、授权、产品级页面与入口、服务调用图数据、测试。
3. `result/DEV-TASK-183/README.md` 证据索引（精确 commit、测试/CI、评审/验收）。

## 6. Verification baseline

- Source baseline：激活时从 `origin` 重新核验 `ai-pm` master 与 `ai-pm-frontend` main 的精确 SHA，并刷新迁移最大编号与相关代码位置。
- Behavior/contract baseline：项目级 `/project/visualizations` 及其 API/授权保持不变；产品级独立 scope/路由；artifact-service 不新增 project/product 业务语义。
- Test baseline：项目级 viz API/权限/迁移测试；新增产品级迁移/授权隔离/API/组件测试；前端门禁按激活时仓库要求执行。
- Coverage matrix：产品成员可见、非成员拒绝、跨租户隔离、关联项目裁剪、无产品级数据空态、服务调用图节点/边/边详情、项目级回归、迁移兼容、构建/类型/格式检查。逐项标记 Applicable/N/A 与理由。
- Exit criteria：设计通过独立评审 + Owner 批准；实现经测试/评审闭环 + Owner 验收；证据归档。
- Baseline provenance：2026-12-30 实读 `ai-pm`/`ai-pm-frontend` 本地快照与既有代码；未执行运行态或数据库验证；本地分支快照非最终基线。

## 7. Acceptance criteria

- [ ] Phase A 设计候选交付并获独立评审与 Owner 批准，明确产品级存储、API、授权、页面入口、服务调用图数据源及与 artifact-service 的边界。
- [ ] 授权 Product 成员可从产品级入口访问产品级 Visualizations，查看静态服务调用图（至少覆盖实际服务节点与 consumer→provider 边及边详情）。
- [ ] 非产品成员、跨租户调用者及未关联 Project 数据按授权边界被拒绝/裁剪，有测试证据。
- [ ] 复用 VizSpec/渲染组件/生成管线的范围与差异有明确实现说明；项目级 Visualizations 无回归。
- [ ] 未修改 artifact-service 的 project scope；未引入 product_id 到 artifact-service。
- [ ] 测试、独立评审、证据归档、Owner 验收完成，残留限制明确记录。

## 8. Dependencies and risks

- Dependencies：Owner 激活与 Phase A 设计批准；`ai-pm`/`ai-pm-frontend` 基线在激活时刷新。
- Risks / blockers：产品级与项目级共用组件/路由可能与 [DEV-TASK-182](DEV-TASK-182-Visualizations前端入口补齐.md) 修改同一前端文件（需串行或明确文件所有权）；若选择共用 `viz.artifact` 表并允许 `product_id`，需解决 NULL 唯一索引与查询 scope 过滤；服务调用图数据源/真值归属尚未定；不能将静态拓扑误称为实时调用监控。

## 9. Authorization boundary

- Authorized actions：Phase A 设计前置 + Owner 2026-12-30「go」授权的 Phase B 本地实现（`ai-pm` 迁移/API/测试、`ai-pm-frontend` 产品页/入口/测试、证据归档）。
- Prohibited actions：不得修改 artifact-service；不得 push/开 PR/合并/部署/发布；不得将静态服务调用图声称为实时调用链；Phase B 实现不等于设计已通过独立评审，也不等于 Owner 最终验收。
- Authorization source：Owner 2026-12-30 会话确认产品级 Visualizations 方向与分层原则，并于「那么可以执行了」激活 Wave 1（仅 182 实现 + 183 Phase A 设计）。
- Stop conditions：需要变更已确认分层（例如向 artifact-service 加 product scope）；产品级授权模型无法安全收敛；需要真实运行时 telemetry 或跨仓库协议变更。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-30 | 控制会话 | 登记任务契约（Proposed / Not Authorized） | 本文件；dev-ai-om main 登记提交 |
| 2026-12-30 | Owner | 「那么可以执行了」激活 Wave 1；授权 DEV-TASK-183 Phase A 设计前置 | Owner 会话指令 |
| 2026-12-30 | 控制会话 | Phase A 设计候选 V0.1 交付（数据模型/API/授权/前端路由/服务调用图模型；基线与 OD 见文内） | [设计候选](../设计/产品级Visualizations-服务调用图-设计候选-V0.1.md)、[result/DEV-TASK-183/README.md](../../result/DEV-TASK-183/README.md) |
| 2026-12-30 | Owner | 「go」授权推进 Phase B 本地实现 | Owner 会话指令 |
| 2026-12-30 | 控制会话 | 完成 Phase B 本地实现：AI-PM `0087_product_visualizations.sql` + 产品级只读 API/内置服务调用图 + 授权隔离测试；ai-pm-frontend 产品导航/路由/服务调用图页 + G6/VizTracePanel 复用 + 边 metadata | `ai-pm master@3b54a714`、`ai-pm-frontend feat/dev-task-183-product-visualizations@1eafd33`；[result/DEV-TASK-183/README.md](../../result/DEV-TASK-183/README.md) |

## 11. Status log

- 2026-12-30: Created as **Proposed / Not Authorized**。Owner 会话确认产品级 Visualizations 方向与统一 VizSpec/前端渲染、AI-PM 自管 product scope、artifact-service 不感知业务归属的分层原则；仅登记任务契约，未授权设计/代码实施。Actor：控制会话。
- 2026-12-30: Owner「那么可以执行了」激活 Wave 1；Status → **In Progress**，Authorization → **Authorized（Phase A design only）**；Phase B 实现仍未授权。Actor：Owner。
- 2026-12-30: 交付 Phase A 设计候选 V0.1（`docs/设计/产品级Visualizations-服务调用图-设计候选-V0.1.md`，DRAFT，待独立评审与 Owner 批准）：推荐 `viz.product_artifact` 独立 product scope 表 + `/v1/pm/products/{product_id}/visualizations/...` 只读 API + `require_product_member` 授权 + `/product/:productId/visualizations` 复用 G6/表格/溯源组件；V1 不依赖 artifact-service SeeCode/SVG；记录 OD-1…OD-5。未修改任何实现仓库。Actor：控制会话。
- 2026-12-30: Owner「go」后进入 Phase B 本地实现并完成验证：AI-PM 新建 `viz.product_artifact`（迁移 0087），新增 `GET /v1/pm/products/{product_id}/visualizations/{slots,artifacts/{artifact_id},service-call-graph}`，以 `require_product_member` + tenant/product 归属校验（404 同形）；产品级 `service-call-graph` 优先读表、缺省回退内置声明式拓扑（source=builtin），采用方案 A 为 `VizEdge` 增加可选 `metadata`；前端新增产品工作区「服务调用图」导航与 `/products/:productId/visualizations` 页面，复用 `LiveGraphView` 显式 spec 模式/G6/表格降级/`VizTracePanel` 边详情。测试：后端产品 API 集成 3 passed、产品图单测 2 passed、既有 viz 迁移 7 passed；前端目标测试 29 passed + 既有 viz 组件回归 15 passed，typecheck/eslint 通过，i18n 命名空间对齐（hardcode 检查仍为存量 Button 注释失败）。未 push/PR/合并/部署，未改 artifact-service；独立评审与 Owner 验收尚未完成。Actor：控制会话。

## 12. Completion / closure

未完成。Phase B 本地实现与验证已完成，但独立评审、Owner 验收与合并/部署均未完成；本文件不宣告任务完成。