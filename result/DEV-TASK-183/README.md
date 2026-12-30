# DEV-TASK-183 — 结果与证据索引

- Task: `DEV-TASK-183` — 产品级 Visualizations 服务调用图（AI-PM product scope）
- Status: **Phase A 设计候选 + Phase B 本地实现与验证完成；待独立评审与 Owner 验收；未 push/PR/合并/部署**
- Date: `2026-12-30`

## 材料

| 材料 | 用途 | 来源/状态 |
|---|---|---|
| [产品级 Visualizations 与服务调用图 — 设计候选 V0.1](../../docs/设计/产品级Visualizations-服务调用图-设计候选-V0.1.md) | Phase A 主设计交付：数据模型、API/授权、前端路由与复用、服务调用图模型、非目标、OD 与风险 | `dev-ai-om` main 工作树，DRAFT；已附 Phase B 实现口径记录 |
| AI-PM 后端实现 | `migrations/0087_product_visualizations.sql`；`crates/pm-application/src/visualization/product_visualization.rs`；`apps/pm-api/src/viz_handlers.rs`；`apps/pm-api/tests/viz_product.rs` 等 | `Idevance/ai-pm` `master@3b54a714`（本地提交，未 push） |
| 前端实现 | 产品工作区「服务调用图」导航/页面；`LiveGraphView` 显式 spec 模式；`VizTracePanel` 边详情；`VizEdge.metadata` 类型/adapter；i18n/测试 | `Idevance/ai-pm-frontend` 分支 `feat/dev-task-183-product-visualizations@1eafd33`（基于 `origin/main@b47250a`，本地提交，未 push） |

## 设计 / 实施基线

- `Idevance/dev-ai-om` `main@288aa842`（任务激活时）；Phase B 文档更新提交随后在 main 工作树提交
- `Idevance/ai-pm` `origin/master@ac8edfac`（Phase B 实施时 fetch 后基线）→ 本地提交 `3b54a714`
- `Idevance/ai-pm-frontend` `origin/main@b47250a`（Phase B 实施时 fetch 后基线）→ 独立 worktree `C:\projects\idevance\wt-dev-task-183-product-viz`，分支 `feat/dev-task-183-product-visualizations@1eafd33`
- `Idevance/artifact-service` `main@3737ce10f814a77106a454a4e6bd7a1ab4cc9272`（只读参考；本任务未修改）

## Phase B 实现摘要

### AI-PM 后端（`ai-pm master@3b54a714`）

- 新增迁移 `migrations/0087_product_visualizations.sql`：创建 `viz.product_artifact`（仅 `tenant_id + product_id`，不含 `project_id`；含唯一索引 `(tenant_id, product_id, slot_key, version_no)`；`service_artifact_id`/`service_version_id` 可空预留、跨服务无 FK）。
- 新增 `crates/pm-application/src/visualization/product_visualization.rs`：
  - `ProductArtifactRecord`、`list_product_slot_summaries`、`get_product_artifact`、`latest_product_artifact_by_slot`；
  - `default_service_call_graph_spec()`：内置声明式服务调用拓扑（AI-PM / Artifact Service / Artifact Worker / SeeCode CLI / LMMS File Service / Cognition PC·ProjC·KB / SEM Runner / Runner Harness / PostgreSQL / Redis 等节点与 consumer→provider 边，边 metadata 含 protocol/method/endpoint/mode/auth/status）。
- `pm-domain` `VizEdge` 增加可选 `metadata` 字段（serde 可选、向后兼容）；同步更新既有构造测试。
- `apps/pm-api/src/viz_handlers.rs` 新增产品级只读路由：
  - `GET /v1/pm/products/{product_id}/visualizations/slots`
  - `GET /v1/pm/products/{product_id}/visualizations/artifacts/{artifact_id}`
  - `GET /v1/pm/products/{product_id}/visualizations/service-call-graph`
  - 全部先 `require_product_member`；artifact 查询带 `tenant_id + product_id` 双过滤；非成员/跨产品/跨租户 404 同形、错误体只带 `{message}`；不调用 artifact-service。
- 新增 `apps/pm-api/tests/viz_product.rs`（3 个 sqlx 集成测试）。

### 前端（`feat/dev-task-183-product-visualizations@1eafd33`）

- 新增 `apps/web/src/api/productVisualizations.ts`：产品级只读 API + 经 `toVizSpec` 唯一转换点校验。
- 新增 `apps/web/src/views/products/ProductVisualizationsView.vue`：产品工作区 Visualizations 页面（无权限/加载/失败/重试状态可区分）；渲染产品级服务调用图。
- `LiveGraphView.vue`：新增可选 `spec` prop（显式声明式快照模式，不请求项目级 Live 端点）；原有项目级行为保持。
- `VizTracePanel.vue`：关系列表展示边 label 与 metadata 详情（协议/端点/认证/状态等）。
- `VizEdge` 类型与 `specAdapter.ts` 支持可选 `metadata` 对象并做契约校验。
- `router/navigation.ts`：产品工作区新增「服务调用图」入口 `/products/:productId/visualizations`；中英文 `shell`/`pm.productWorkspace`/`viz` 文案补齐。
- 测试：更新 `navigation.test.ts`、`specAdapter.test.ts`；新增 `ProductVisualizationsView.test.ts`。

## 验证证据

### 后端

| 命令 | 结果 |
|---|---|
| `cargo check -p pm-api` | exit 0 |
| `cargo test -p pm-application visualization::product_visualization` | 2 passed |
| `cargo test -p pm-application --test viz_migration -- --test-threads=1` | 7 passed（临时 PostgreSQL 16；并行运行会因默认 `max_locks_per_transaction` 触发 out of shared memory，非本迁移逻辑失败） |
| `cargo test -p pm-api --test viz_product` | 3 passed（临时 PostgreSQL 16，`127.0.0.1:55432`；测试后容器已删除） |
| `cargo fmt --all -- --check` | exit 0 |

### 前端（`C:\projects\idevance\wt-dev-task-183-product-viz`）

| 命令 | 结果 |
|---|---|
| `pnpm -w run build:packages` | 成功；构建生成的 `packages/infra-contracts/src/generated/*` 已还原，未纳入提交 |
| `pnpm --filter @idevance/web exec vitest run src/lib/viz/specAdapter.test.ts src/views/products/ProductVisualizationsView.test.ts src/router/navigation.test.ts` | 3 files / 29 tests passed |
| `pnpm --filter @idevance/web exec vitest run src/components/viz/LiveGraphView.test.ts src/components/viz/VizTracePanel.test.ts` | 2 files / 15 tests passed |
| `pnpm --filter @idevance/web exec vue-tsc --noEmit --skipLibCheck` | exit 0 |
| `pnpm exec eslint <changed files>` | exit 0 |
| `pnpm run check:i18n` | 命名空间 key 对齐通过（56 命名空间 / 6931 key）；`check-i18n-hardcode` 因既有 `components/ui/button/Button.vue:54-55` 中文注释失败（非本次改动） |
| `pnpm exec prettier --write <changed files>` | 已格式化 |

## 未完成 / 限制

- 未执行浏览器实机验证；未 push、未开 PR、未合并/部署/发布；未修改 artifact-service。
- Phase B 采用内置声明式服务调用图作为无产品级存储行时的默认快照（`source=builtin`），产品级 `viz.product_artifact` 覆盖路径已在集成测试中验证；尚无产品级写/审批 UI。
- 独立评审：**未开始/未完成**（设计候选 V0.1 仍为 DRAFT）；Owner 最终验收未完成。
- Phase B 实现不宣告任务完成；需独立评审、Owner 验收及明确合并/发布指令后方可关闭。
- 实施时 `ai-pm` 工作树存在与本任务无关的既有未提交改动，本任务提交仅包含本任务文件（`3b54a714`）。