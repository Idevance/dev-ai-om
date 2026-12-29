# DEV-TASK-184 — Artifact Service scope-free 分层改造（tenant + artifact_id）

- Task ID: `DEV-TASK-184`
- Goal: `DEV-GOAL-001`
- Type: `DESIGN + IMPLEMENTATION + VALIDATION + REVIEW`（分阶段；仅在激活条件满足并经 Owner 批准设计后实施）
- Status: **Proposed**
- Authorization: **Not Authorized** — 条件性后续任务；仅在 [DEV-TASK-183](DEV-TASK-183-产品级Visualizations服务调用图.md) 或其他上层决定产品级产物必须复用 artifact-service 生成/版本管线，且 Owner 明确激活后才启动
- Last Updated: `2026-12-30`
- Owner: Idevance Project Owner
- Target repository: `Idevance/artifact-service`（primary）、`Idevance/ai-pm`（消费/映射侧）、`Idevance/dev-ai-om`（协议与架构文档）
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-184/`
- Related：Owner 2026-12-30 会话确认的上/下层分层原则；条件前置 [DEV-TASK-183](DEV-TASK-183-产品级Visualizations服务调用图.md)；现有制品集成登记 [制品.md](../../项目/制品.md)
- Source baseline（2026-12-30 登记时记录）：
  - `Idevance/dev-ai-om` `main@866ebfda`
  - `Idevance/artifact-service` 登记时本地 ZIP 快照 `main@3737ce10f814a77106a454a4e6bd7a1ab4cc9272`（无 `.git` 元数据；激活时必须重新 clone/fetch 核验精确 HEAD）
  - 相关代码证据：`artifact-service/apps/artifact-api/src/auth.rs`（`X-Project-Id` 必填、`TenantScope(tenant_id, project_id)`）；`artifact-service/crates/artifact-contract/src/dto.rs`（`CreateArtifactRequest.project_id`）；`artifact-service/migrations/0001_init.sql` 及后续迁移（artifact/version/output/job/audit 的 `project_id NOT NULL`、复合外键、触发器与幂等索引）

## 1. Objective

将 artifact-service 从 project-scoped 产物管理改造为 scope-free 的下层产物服务：只按 `tenant + artifact_id` 管理 Artifact、Version、Output、Generation Job 与文件引用，不感知 project/product 业务归属；project/product 归属、授权与 `service_artifact_id`/`service_version_id` 映射由上层 AI-PM 维护。确保既有项目级 artifact 读/写/版本/生成链路迁移后语义等价。

## 2. Scope

### Phase A（条件满足后设计前置）

1. **契约与 API**：评估并设计 `CreateArtifactRequest` 去掉/可选 `project_id`、API 去除 `X-Project-Id` 必填、按 `artifact_id` 寻址的 v2/兼容方案；明确错误码、幂等键与迁移策略。
2. **授权模型**：保留租户隔离；从 project grant 转为可信服务委托/ artifact capability 模型（AI-PM 作为上层完成最终用户授权，artifact-service 校验服务身份、委托范围与 artifact 访问权），禁止仅凭可猜测/可泄露 id 放行。
3. **数据库与存储过程**：设计 `artifact`、`artifact_version`、`artifact_output`、`artifact_reference`、`generation_job`、`generation_job_attempt`、`audit_event`、`idempotency_key` 等表去除/弱化 `project_id` 的迁移；复合外键改为租户+artifact 维度；重写 `guard_current_version`、`assign_version_number`、`guard_version_immutability`、`generation_job` claim/heartbeat/commit/fail/cancel 与幂等索引；保留历史数据回填。
4. **协议与上层映射**：在 `dev-ai-om` 更新相关协议/架构文档；设计 AI-PM `viz.artifact`（及未来 product scope）的 `service_artifact_id`/`service_version_id` 映射兼容；支持既有项目级数据无损迁移。
5. **Worker 与发布**：评估 worker claim/execute/commit 去除 project scope 的影响、部署顺序、回滚与兼容窗口；明确是否需要新 API 版本、契约发布与 consumer 切换门禁。

### Phase B（设计批准后另授权）实现

- artifact-service 迁移、领域/仓储/API/授权/worker 改造与测试；
- AI-PM 消费侧同步改造与映射验证；
- 旧 project-scoped 数据回填、双读/切换/回滚演练；
- 协议/文档更新、独立安全评审与验收。

## 3. Non-goals

- 不向 artifact-service 添加 `product_id`、不让 artifact-service 管理 project/product 业务归属；
- 不把 artifact-service 变成业务授权中心（最终用户业务授权仍由 AI-PM 负责）；
- 不改变文件字节由 LMMS File Service 承载的边界；
- 不在本任务中添加新的可视化功能/实时 telemetry；产品级可视化本体归 DEV-TASK-183；
- 不合并、不部署、不发布、不操作生产数据。

## 4. Inputs and constraints

- Owner 已确认：artifact-service 是下层系统，只需 artifact id，不需要知道附件来自哪里；AI-PM 是上层系统，维护业务归属映射。
- 当前 artifact-service 实际强绑定 project scope：`auth.rs` 要求 `X-Project-Id`，`CreateArtifactRequest.project_id` 必填；`artifact.artifact.project_id NOT NULL`，且 version/output/reference/generation_job 等通过 `(artifact_id, tenant_id, project_id)` 复合外键、触发器和索引绑定 project。
- 跨服务无数据库外键；AI-PM 侧 `viz.artifact` 已用 `service_artifact_id`/`service_version_id` 指向 artifact-service 正身。
- 任何对外契约变更须遵循 `dev-ai-om` 协议治理与 `AGENTS.md`；不得静默弱化既有项目级权限或租户隔离。

## 5. Deliverables

1. Phase A：scope-free 架构/协议/迁移设计候选 + 独立评审 + Owner 批准。
2. Phase B：artifact-service 与 AI-PM 消费侧实现分支/提交、迁移与回填脚本、兼容/回滚说明、测试与独立安全评审。
3. `result/DEV-TASK-184/README.md` 证据索引（精确 commit、测试/CI、迁移演练、评审/验收）。

## 6. Verification baseline

- Source baseline：激活时重新获取 `artifact-service` 与 `ai-pm` 精确 HEAD（不得沿用无 `.git` 的本地快照作为实现基线）。
- Behavior/contract baseline：现有项目级 artifact 创建、版本、输出、生成 Job、取消/补偿、File Service 上传与审计语义保持等价；租户隔离与委托授权不放宽；AI-PM 映射继续指向同一正身。
- Test baseline：现有 artifact-service 单元/集成/PostgreSQL 迁移测试（激活时确认命令与数据库环境）；新增 scope-free 契约、授权、幂等、并发、迁移回填、回滚测试。
- Coverage matrix：项目级旧数据迁移、product/上层新映射、跨租户拒绝、无权限 artifact 访问拒绝、幂等/并发 claim、Job 提交原子性、审计、回滚、构建/clippy/fmt。逐项标记 Applicable/N/A 与理由。
- Exit criteria：设计通过独立评审 + Owner 批准；实现、迁移演练、安全评审、测试与 Owner 验收全部完成；无未披露的兼容/安全残留。
- Baseline provenance：2026-12-30 登记时记录本地 ZIP 快照与代码路径；未执行数据库/运行态验证。

## 7. Acceptance criteria

- [ ] artifact-service 的 API 契约、数据库模型、授权与 worker 全部不再要求/依赖 project/product 业务 scope，仅保留 tenant 与 artifact 身份（具体契约以批准设计为准）。
- [ ] AI-PM 上层继续独立管理 project/product 归属与权限，通过 `service_artifact_id`/`service_version_id` 映射访问产物。
- [ ] 既有项目级 artifact、版本、输出、生成 Job 与文件引用在迁移后语义等价，数据回填与回滚演练有证据。
- [ ] 服务间委托授权与租户隔离有测试证据；不存在仅凭 artifact id 越权读取的路径。
- [ ] dev-ai-om 协议/架构文档同步更新；独立评审、测试证据与 Owner 验收完成。

## 8. Dependencies and risks

- Dependencies：DEV-TASK-183 Phase A 设计决定产品级产物是否需要复用 artifact-service 生成/版本管线；Owner 明确激活；设计批准；必要的 contract 发布/consumer 切换门禁（相关 #37 门禁现状需在激活时复核）。
- Risks / blockers：数据库范围重构涉及既有项目级数据与复合外键/触发器，迁移与回滚风险高；授权从 project grant 改为委托/capability 模式可能产生安全缺口；跨服务契约变更是 breaking change，需协议版本与 consumer 协同；本地 artifact-service 快照无 `.git`，实施前必须重新取得可追溯源。

## 9. Authorization boundary

- Authorized actions：当前为 **None（Proposed / Not Authorized）**；仅登记方向与条件性任务契约。
- Prohibited actions：未满足激活条件与未获 Owner 明确授权前不得修改 artifact-service/AI-PM 代码、迁移、契约或文档；不得合并、部署、发布或操作生产数据。
- Authorization source：Owner 2026-12-30 会话确认分层原则（artifact-service 下层只认 id）；条件性登记不代表激活，激活需 Owner 明确指令。
- Stop conditions：DEV-TASK-183 决定 V1 不依赖 artifact-service 管线（本任务继续挂起）；无法保证既有项目级语义等价或租户/委托安全；需要修改已批准协议而未获批准。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-30 | 控制会话 | 条件性登记任务契约（Proposed / Not Authorized） | 本文件；dev-ai-om main 登记提交 |

## 11. Status log

- 2026-12-30: Created as **Proposed / Not Authorized**（条件性后续任务）。Owner 会话确认 artifact-service 下层只认 `tenant + artifact_id`、不感知 project/product；仅登记架构方向与契约，未授权设计/实现。Actor：控制会话。

## 12. Completion / closure

未完成。仅在 DEV-TASK-183 或其他上层任务证明必须复用 artifact-service 管线、Owner 明确激活并完成设计批准后才进入实现。