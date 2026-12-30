# 产品级 Visualizations 与服务调用图 — 设计候选 V0.1

- 状态：**DRAFT（2026-12-30）— DEV-TASK-183 Phase A 设计候选**
- 结论口径：**仅设计候选，待独立评审与 Owner 批准；不构成实现授权**
- Task：`DEV-TASK-183`（[任务契约](../开发/任务/DEV-TASK-183-产品级Visualizations服务调用图.md)）
- 方向依据：Owner 2026-12-30 会话确认——产品级 Visualizations 展示服务之间的调用；项目级/产品级统一代码，仅存储与路由不同；artifact-service 是下层，只按 `tenant + artifact_id` 管理产物，AI-PM 上层维护 project/product 归属与映射
- 登记时基线（2026-12-30 实读）：
  - `Idevance/dev-ai-om` `main@288aa842`（DEV-TASK-182/183 激活提交；任务登记见 main 历史）
  - `Idevance/ai-pm` `master@4b606ec1`（本地源快照 `feat/cognition-explorer-projc-bff@46806497` 与相关路径无差异；激活实现时重新核验）
  - `Idevance/ai-pm-frontend` `main@ba44887`（DEV-TASK-182 实现分支 `feat/dev-task-182-visualizations-entry@d6ed533` 未合并，仅作入口现状参考）
  - `Idevance/artifact-service` `main@3737ce10f814a77106a454a4e6bd7a1ab4cc9272`（本地 ZIP 快照，无 `.git`）
- Phase B 实现记录（2026-12-30，Owner「go」授权本地实现；**设计文档状态仍为 DRAFT，不替代独立评审/Owner 设计验收**）：
  - 实现基线：`ai-pm origin/master@ac8edfac` + 本地提交 `3b54a714`；`ai-pm-frontend origin/main@b47250a` + 分支 `feat/dev-task-183-product-visualizations@1eafd33`（均未 push/PR）
  - 采纳候选：独立 `viz.product_artifact`（迁移 `ai-pm/migrations/0087_product_visualizations.sql`）；OD-1 方案 A（`VizEdge.metadata` 可选扩展）；OD-3 只读 V1；OD-4 不依赖 SeeCode/SVG；产品路由落位为 `/products/:productId/visualizations`（沿用既有产品工作区 IA）。
  - OD-2 实现口径：`GET .../visualizations/service-call-graph` 优先读 `viz.product_artifact` 最新行，缺省回退 AI-PM 内置声明式拓扑（`source=builtin`），不伪造示例数据；后续可用产品级存储行覆盖。
  - 验证证据与残留限制见 `result/DEV-TASK-183/README.md`；独立评审、Owner 验收、合并/部署均未完成。

## 1. 结论摘要

| 主题 | V0.1 候选结论 |
|---|---|
| 定位 | 产品级 Visualizations 展示 AI-PM 产品自身的服务协作/调用关系；首个视图为只读的声明式服务调用拓扑 |
| 代码复用 | 复用 `VizSpec`、前端 G6 渲染/表格/溯源组件、统一 scope 化工作区；项目级现有 API/表保持不变 |
| 存储 | AI-PM 新建产品范围存储 `viz.product_artifact`（不复用 `viz.artifact` 的 `project_id` 可空折中，不向 artifact-service 加 `product_id`） |
| 路由/API | 产品范围路由 `/product/:productId/visualizations` 与 `/v1/pm/products/{product_id}/visualizations/...`；项目级路由/API 不改语义 |
| 授权 | 产品范围端点先 `require_product_member`（非成员 404，不泄露存在性），再校验 artifact 的 tenant + product 归属；跨范围 404 |
| 图形来源 | V1 由 AI-PM 本地 `VizSpec` 驱动前端 G6 图（`LiveGraphView` 抽取 scope/spec 化加载），**不依赖 artifact-service 的 SeeCode/SVG 管线** |
| 数据源 | V1 为只读声明式服务调用拓扑快照（来自 dev-ai-om 协议注册表/架构文档整理），不是实时 tracing/指标 |
| artifact-service | V0.1 不修改 artifact-service；`service_artifact_id`/`service_version_id` 仅预留可空列；需要静态 SVG/版本管线时再按 DEV-TASK-184 条件任务处理 |

## 2. 背景与现状证据

1. **项目级已实现的是 project scope**
   - `viz.artifact` 以 `project_id NOT NULL`、`(project_id, slot_key, version_no)` 唯一索引和 project 相关索引组织；`viz.approval`/`viz.render_output` 同样带 `project_id`。
   - `apps/pm-api/src/viz_handlers.rs` 全部端点使用 `/v1/pm/visualizations/projects/{project_id}/...` 或经 artifact→project→`require_project_visible` 校验。
   - `migrations/0061_viz_artifact_service_ref.sql` 已给 `viz.artifact` 增加 `service_artifact_id`/`service_version_id`（跨服务无 FK），作为项目级产物正身引用。
2. **前端只有项目级入口**
   - 路由 `/project/visualizations`（`apps/web/src/router/index.ts`）存在但不在主导航；`ContextPanel.vue` 已挂 Graph 页签，`VizGraphTab.vue` 原本只展示不可点击的槽位列表。DEV-TASK-182 已在独立分支补 Graph 页签跳转/打开工作区/`slot_key` 预选与缺失项目提示，尚未合并。
   - `LiveGraphView.vue` 当前以 `projectId + viewKind` 从 `/v1/pm/visualizations/projects/{id}/live/{view_kind}` 取数；G6 adapter、`VizSpecTable`、`VizTracePanel`、`VizArtifactFrame` 均为组件级可复用资产。
3. **产品级当前不存在**
   - `viz` schema 无 `product_id` 或产品范围产物表；`viz_handlers.rs` 只有 trace-graph/task-dag live 构造（architecture-graph 尚未在 live 端点分支中接线）。
   - 产品级授权已有先例：`support.rs::require_product_member`（TrustedHuman = `core.product_member` 或 owning Team 有效人类成员；ExplicitGrant fail-closed；不可见映射 404）；Product–Project 关联裁剪见 `require_product_project_association` / `pm_explorer.rs`。
4. **artifact-service 是下层且当前仍 project-bound**
   - `artifact-service/apps/artifact-api/src/auth.rs` 要求 `X-Project-Id`；契约 `CreateArtifactRequest.project_id` 必填；数据库以 `project_id NOT NULL` + 复合外键/触发器/幂等键绑定 project。该现状是 DEV-TASK-184 的输入，不是 V0.1 产品级 V1 的依赖。

## 3. 范围与非目标

### 3.1 V1 范围（设计目标）

- 产品级只读 Visualizations 工作区与入口：展示产品级图形产物，首个 `view.kind` 为 `service-call-graph`。
- 产品级 `VizSpec` 快照的数据模型与只读 API；产品范围授权与隔离。
- 前端复用 G6/表格/溯源组件，展示服务节点、consumer→provider 边及边详情（协议/端点/同步异步/认证/状态）。
- 产品级页面路由与产品导航入口；空态/错误态/无权限态。

### 3.2 非目标

- 不做实时调用链、延迟/错误率/告警/流量遥测；静态拓扑不得包装成实时监控。
- 不实现产品级写入/审批 UI 与审批状态机（V1 只读快照；后续需要再单独设计）。
- 不修改 artifact-service，不向 `artifact.artifact` 增加 `product_id`，不要求 artifact-service 感知 project/product。
- 不实现产品级 SeeCode SVG 渲染/导出（需要 artifact-service 管线时转 DEV-TASK-184 评估）。
- 不改项目级 `/project/visualizations` 的语义、权限或既有数据；不把 PC/ProjC/KB 当作可视化 URL 存储。
- 不合并、不部署、不发布。

## 4. 分层与复用边界

```text
前端（ai-pm-frontend）
  /project/:projectId? → 现有 /project/visualizations（项目 scope）
  /product/:productId/visualizations（产品 scope）
      └─ 共享 VisualizationWorkspace / VizSpecTable / VizTracePanel / G6 adapter
                ├─ 项目 scope 加载：既有 project API + 可选静态 SVG
                └─ 产品 scope 加载：product API → VizSpec → G6/表格/溯源

AI-PM（上层）
  viz.artifact（project scope，既有，不动）
  viz.product_artifact（product scope，新增）
  product API：/v1/pm/products/{product_id}/visualizations/...

artifact-service（下层，V1 不参与产品级链路）
  tenant + artifact_id 管理正身（当前仍 project-bound；未来按 DEV-TASK-184 解耦）
```

- **共用**：`VizSpec`/注册表、前端 G6/表格/溯源组件、i18n 命名空间 `viz.*`、结构化展示纪律（静态图不进 iframe、无演示数据填充、权限服务端裁剪）。
- **差异**：scope 归属、表、API 路径、授权判定、页面路由、加载适配器。**不采用**在 `viz.artifact` 中加 `product_id` 且允许 `project_id` 可空的折中方案（会破坏既有唯一索引/触发器/查询语义并把两类 scope 语义混在一张表）。

## 5. 数据模型候选

### 5.1 新表：`viz.product_artifact`

在 AI-PM `viz` schema 新建产品范围产物表（仅产品 scope；不带 `project_id`）：

```sql
CREATE TABLE viz.product_artifact (
    id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
    tenant_id uuid NOT NULL,
    product_id uuid NOT NULL,
    slot_key text NOT NULL,
    version_no integer NOT NULL,
    state text DEFAULT 'published' NOT NULL,      -- draft/published/stale/rejected，V1 只读快照主要用 published
    nature text DEFAULT 'business' NOT NULL,
    spec jsonb NOT NULL,                           -- VizSpec 全文快照
    spec_hash text NOT NULL,
    source_hash text NOT NULL,
    provenance jsonb NOT NULL DEFAULT '{}'::jsonb,
    renderer_id text,
    renderer_version text,
    created_by uuid NOT NULL,
    published_by uuid,
    published_at timestamptz,
    row_revision bigint DEFAULT 1 NOT NULL,
    created_at timestamptz DEFAULT now() NOT NULL,
    updated_at timestamptz DEFAULT now() NOT NULL,
    service_artifact_id uuid,                      -- 预留，V1 为 NULL；跨服务无 FK
    service_version_id uuid,                       -- 预留，V1 为 NULL；跨服务无 FK
    CONSTRAINT viz_product_artifact_slot_check CHECK (length(btrim(slot_key)) > 0),
    CONSTRAINT viz_product_artifact_version_check CHECK (version_no >= 1),
    CONSTRAINT viz_product_artifact_state_check CHECK (state IN ('draft','published','stale','rejected')),
    CONSTRAINT viz_product_artifact_nature_check CHECK (nature IN ('business','explanatory')),
    CONSTRAINT viz_product_artifact_nature_publish_check CHECK (state <> 'published' OR nature = 'business')
);

CREATE UNIQUE INDEX uq_viz_product_artifact_slot_version
    ON viz.product_artifact (tenant_id, product_id, slot_key, version_no);
CREATE INDEX idx_viz_product_artifact_latest
    ON viz.product_artifact (tenant_id, product_id, slot_key, updated_at DESC);
```

要点：

- 与 `viz.artifact` 同构的核心字段，便于复用 `VizArtifact` 序列化/前端类型；**不含 `project_id`**。
- V1 采用只读快照（`state='published'`, `nature='business'`）；不新建产品级 `approval`/`render_output` 表；若未来需要产品级审批/发布流程，另行设计。
- 服务调用图为产品级图，V1 `slot_key` 约定 `service-call-graph`（可预留版本槽位）；`spec` 是完整 `VizSpec` 快照。
- 数据由 V1 的声明式拓扑种子/内部导入写入（见 §10 OD-2），不开放公开写 API；与 `project_id` 无关联，不建立跨服务 FK。

### 5.2 与 `viz.artifact` 的关系

- 项目级 `viz.artifact` 保持不动；产品级独立表、独立索引与触发器（如保留 `guard_artifact_immutability` 语义，可为产品表建同名策略函数或复用同逻辑的独立函数）。
- 不在 `viz.artifact.project_id` 上做可空 + `product_id` 双列兼容；不产生 NULL 唯一索引/触发器比较问题。
- 未来如需跨 scope 统一存储，再按独立设计迁移；不在 V0.1 预设。

## 6. VizSpec 与服务调用图模型

### 6.1 `service-call-graph` view

- `spec.view.kind = "service-call-graph"`
- 节点 `VizNode`：
  - `id`：稳定服务键（如 `ai-pm`、`artifact-service`、`lmms`、`see-code-worker`）
  - `label`：显示名
  - `kind`：`service | component | store | external`（候选词表，需进 registry 校验）
  - `status`：可选 `active | planned | deprecated`（若 registry 允许）
  - `source_ref`：可选溯源（协议 ID / 架构文档/doc/ADR 引用，不是资源 URL 展示）
- 边 `VizEdge`：`from` / `to` 表示 consumer → provider；`relation` 限定 `calls | depends_on | publishes_to`（候选，需 registry 校验）。

### 6.2 边详情的结构缺口

当前 `VizEdge`（`ai-pm-frontend/apps/web/src/lib/viz/types.ts`，后端 `pm-domain` 同构）只有 `id/from/to/relation/label/nature/derived`，无法结构化表达协议、端点、同步/异步、认证和实现状态。候选二选一：

- **推荐 A（小幅扩展 VizSpec）**：为 `VizEdge` 增加可选 `metadata?: Record<string, unknown>`（spec_version 兼容递增），`service-call-graph` 注册表限定元数据白名单：
  - `protocol`：协议 ID/名称（如 `IVP-...`/`HTTP`）
  - `method` / `endpoint`：如 `POST /v1/artifacts/{id}/generation-jobs`
  - `mode`：`sync | async`
  - `auth`：`service-jwt | user-bearer | delegated | none | other`
  - `status`：`active | planned | deprecated`
  - `doc_ref`：可选文档/协议引用
  - 注意：不得放渲染器专属字段；可选字段必须向后兼容项目级 `VizSpec` 与既有审阅。
- **备选 B（不改共享 VizSpec）**：新增 `viz.product_service_call` 结构化边元数据表，`VizSpec` 仅负责渲染，边详情通过产品级 detail API 获取。该方案对项目级零影响，但前端需增加产品专用详情路径，复用度较低。

V0.1 建议采用 **A**；若 Owner/评审不接受修改共享 `VizSpec`，则采用 B，并在实现任务中显式登记偏离。

## 7. 产品级 API 与授权

### 7.1 路由候选

全部位于产品范围，不改变项目级端点：

| 方法 | 路径 | 用途 |
|---|---|---|
| GET | `/v1/pm/products/{product_id}/visualizations/slots` | 产品级槽位摘要列表（V1 返回 `service-call-graph` 槽位） |
| GET | `/v1/pm/products/{product_id}/visualizations/artifacts/{artifact_id}` | 产品级产物详情（含 `VizSpec` 全文、状态/哈希） |
| GET | `/v1/pm/products/{product_id}/visualizations/artifacts/{artifact_id}/outputs/{format}` | 可选静态输出代理；V1 若无静态输出可返回 404/未启用，不依赖 artifact-service |

- V1 不提供 POST/审批/刷新写端点；产品级快照由种子/内部导入写入（见 §10）。
- DTO 候选：项目级响应保持原字段；产品级响应使用 `product_id`（或统一 `scope_kind + scope_id`）。前端通过 scope adapter 归一化；不允许把 `product_id` 填进 `project_id` 字段伪装。
- 列表/详情对跨 product、跨 tenant 与不存在保持 404 同形，不泄露存在性；错误体只带 `{message}`（仓库惯例）。

### 7.2 授权顺序

1. `require_product_member(pool, product_id, caller)`：非产品成员/无权限 → 404 `product not found`；机器/委托 ExplicitGrant 按现有 authz fail-closed。
2. 读取产物后校验 `artifact.tenant_id == caller.tenant_id && artifact.product_id == path.product_id`；不满足 → 404 `visualization artifact not found`。
3. 如未来图中节点/边携带关联 Project 引用：仅允许 `core.product_project_link` 中与该 Product 关联且调用者经 Product 上下文有权访问的 Project；不得因为 Product membership 暴露未关联 Project 的数据。
4. 产品级响应不得包含其他产品/租户的 spec、哈希或存在性信息。

## 8. 前端设计候选

### 8.1 路由与入口

- 新路由：`/product/:productId/visualizations`（或等价产品上下文路由，按当时产品路由规则落位）。
- 入口：产品工作区导航提供“Visualizations / 服务调用图”入口；产品页内可复用工作区布局（槽位列表 + 图形主区 + 表格/溯源）。
- 项目级 `/project/visualizations` 与 DEV-TASK-182 的 Graph 页签跳转语义保持；产品级入口不抢占项目 Graph 页签。

### 8.2 组件复用与适配

- 将项目级 `VisualizationsView.vue` 的工作区壳抽取为 scope-aware 组件（或复用其子组件组合），输入：
  - `scope: { kind: "project" | "product"; id: string }`
  - `api` adapter：项目走既有 `api/visualizations.ts`；产品走新增 `api/productVisualizations.ts`。
- `LiveGraphView.vue` 当前硬编码 `projectId + getLiveGraph/getLiveSpec`。候选改造：
  - 增加 scope/spec loader prop，或在产品页使用同一 G6 adapter 直接渲染后端返回的 `VizSpec`；
  - 保留 G6 lazy-load、hover/focus/journey/lens、失败降级 `VizSpecTable` 的既有纪律；
  - `VizTracePanel` 复用，节点/边详情展示按 `VizSpec`/`VizEdge.metadata` 读取。
- 产品级 V1 不调用 `fetchArtifactSvgUrl`/`VizArtifactFrame`（避免依赖 artifact-service 的 project-scoped 生成/输出）；若图中没有静态 SVG，仍由 G6/表格完整展示。
- 缺失/无效产品上下文、加载失败、非成员 404 均显示明确空/错态，不使用演示数据填充。

## 9. 验证与验收候选

- 数据与 API：迁移在空库可执行；`product_id` 隔离（A 产品不能读 B 产品）；跨租户/非成员 404；slug 不存在 404；`VizSpec`/`VizEdge.metadata` 兼容性校验；项目级 API/表无回归。
- 前端：产品路由直达与产品导航入口；服务调用图渲染至少覆盖 §6 节点/边；边详情显示协议/端点/mode/auth/status；键盘/焦点/空错态；项目级 `/project/visualizations` 回归。
- 复用边界：产品级请求不调用 artifact-service；`artifact.artifact` 无 `product_id`；无实时 telemetry 声明。
- 证据：精确提交 SHA、迁移/API/授权/组件测试结果、独立评审与 Owner 验收记录。

## 10. 待评审决策（OD）

- **OD-1（推荐 A）**：`VizEdge.metadata` 可选字段扩展共享 `VizSpec`，还是采用产品专用 edge 元数据表 + detail API（B）？
- **OD-2**：V1 服务调用拓扑快照的维护方式——推荐先用版本化声明式 JSON（从 dev-ai-om 协议注册表/架构文档整理）作为迁移/内部种子写入；是否需要内部导入工具与审批，待实现阶段确认。
- **OD-3**：产品级 V1 是否保持纯只读（推荐是）；产品级写入/审批/发布 UI 另立任务。
- **OD-4**：产品级 V1 是否接受“仅前端 G6/表格，无静态 SVG 导出”（推荐是，避免依赖 artifact-service）；如必须静态 SVG/导出，则触发 DEV-TASK-184 scope-free 评估。
- **OD-5**：产品工作区入口的具体落位（产品导航/页签文案与路由前缀）以实现时前端 IA 基线为准。

## 11. 风险与缓解

- 产品级与项目级共用前端组件导致回归：先抽 scope-neutral 接口，项目级端点/DTO 保持，新增产品 adapter 与回归测试。
- 把产品级做成 artifact-service 的 product scope：违反已确认分层；V0.1 禁止修改 artifact-service 或加 `product_id`。
- 把静态拓扑说成实时调用监控：明确 V1 为声明式快照；实时 telemetry 另立可观测性任务。
- 产品级授权绕过项目关联：所有产品读先 `require_product_member`；未来 Project 节点按 Product–Project 关联裁剪并 404 不泄露。
- `VizEdge.metadata` 若未受控会导入渲染器字段：注册表白名单 + spec lint/后端校验；不接受则回退 B。

## 12. 参考与证据

- 任务契约：[DEV-TASK-183](../开发/任务/DEV-TASK-183-产品级Visualizations服务调用图.md)
- 项目级数据模型：`ai-pm/migrations/0020_visualization_artifact.sql`、`0061_viz_artifact_service_ref.sql`
- 项目级 API/授权：`ai-pm/apps/pm-api/src/viz_handlers.rs`、`apps/pm-api/src/support.rs::require_product_member`
- 前端：`ai-pm-frontend/apps/web/src/views/project/visualizations/VisualizationsView.vue`、`components/viz/{VizGraphTab,VizEmptyState,LiveGraphView}.vue`、`lib/viz/types.ts`、`api/visualizations.ts`、`router/index.ts`
- artifact-service 现状（DEV-TASK-184 输入）：`artifact-service/apps/artifact-api/src/auth.rs`、`crates/artifact-contract/src/dto.rs`、`migrations/0001_init.sql`
- 相关任务：[DEV-TASK-182](../开发/任务/DEV-TASK-182-Visualizations前端入口补齐.md)、[DEV-TASK-184](../开发/任务/DEV-TASK-184-ArtifactService-Scope-Free分层改造.md)