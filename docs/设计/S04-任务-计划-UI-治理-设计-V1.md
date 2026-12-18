# S04 Task Plan UI 治理设计 V1

- 设计 ID：`DESIGN-S04-UI-GOVERNANCE-01`
- 相关任务：[DEV-TASK-019](../开发/任务/DEV-TASK-019-s04-task-计划-ui-治理-设计.md)
- 状态：**Owner 已批准设计决策 — 等待独立评审；尚未批准实施**
- 日期：2026-12-07
- AI-PM 源码基线：`master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`
- 范围：S04 Task Breakdown、Dependency Graph、Timeline 和 Execution Readiness UI 治理操作
- 权威：`dev-ai-om` 拥有本产品/UI 设计；`ai-pm` 仍是 API 和运行时行为权威。

## 1. 执行决策摘要

本设计拟将现有后端命令接入 S04 前端，不创建第二套 Task 系统，也不绕过人工治理。

重新检查源码后确认：

- Task Plan 审批请求和决策 API 已存在。
- Task Plan materialization API 已存在且具备幂等性；S04 前端 API 模块目前只有读取方法。
- 人工批量 `draft → ready` API 已存在；S04 尚未在规划/就绪流程中暴露它。
- Task dependency GET/POST/DELETE API 已存在，`ai-frontend/src/api/tasks.ts` 已封装；项目 Dependency Graph 页面仍为只读，没有调用这些封装。
- 删除 dependency 的 endpoint 要求非空 reason。新增 dependency 支持封闭条件词汇表和可选 deliverable 引用。
- Execution Readiness 是读取模型，不存在通用 resolve/waive endpoint。修复必须在权威领域（Task、Requirement、Design、Repository binding、Approval 等）完成；审查过的 API 不支持 waiver。
- Task Plan handoff 是带资格检查的后端 GET endpoint，但没有发现 S04 前端封装/按钮。

因此主要实施工作是前端命令接线和交互设计，而不是复制后端能力。Dependency 编辑 UX 遵循 §9.1 记录的 Owner 批准 Inspector 交互。

## 2. 已加载的认知与权威上下文

从文档分支加载：

- KB：`result/认知/KB.md`
- PC：`result/认知/产品-认知.md`
- ProjC：`result/认知/project-认知.md`
- Cognition 加载策略：`result/认知/加载-策略.md`
- Cognition 总览：`result/认知/README.md`

适用约束：

1. AI 可以准备并提交候选规划内容，但不能批准 Task Plan、执行正式 Ready 转换或接受交付。
2. Task Plan 是规划聚合；物化后的工作复用现有 `delivery.task` 领域和状态机。
3. Dependency graph 是派生的 Project 读取模型；权威边属于 Task Dependency 领域。
4. Readiness 是派生证据，不是可变状态记录。不得添加通用“解决问题”开关修改读取模型。
5. KB/PC/ProjC 与 Requirements/Design/ADR/Task 保持不同权威。
6. Project/Tenant 可见性默认拒绝。所有修改必须使用现有 API 授权和审计行为。

认知文档是 Repository 级基线契约；本设计不声称 AI-PM 中已创建相应的已发布 PC 对象或已批准 ADR。

## 3. 证据基线与可追溯性

### 3.1 Task Plan

| 能力 | 现有 API/行为 | 当前前端状态 | 设计动作 |
|---|---|---|---|
| 计划列表 | `GET /v1/pm/项目/{project_id}/task-plans` | 已接入 | 保留 |
| 计划详情 | `GET /v1/pm/task-plans/{plan_id}` | 已接入 | 保留 |
| 进度 | `GET /v1/pm/task-plans/{plan_id}/progress` | 已接入 | 保留 |
| 请求审批 | `POST /v1/pm/task-plans/{plan_id}/approvals` | Task Breakdown 无封装/按钮 | 增加请求操作 |
| 审批决策 | `POST /v1/pm/design-approvals/{approval_id}/decide` | 共享审批 API 已存在，但 S04 视图无流程 | 使用共享 endpoint 增加人工审查操作 |
| 物化 | `POST /v1/pm/task-plans/{plan_id}/materialize` | Task Breakdown 无封装/按钮 | 增加显式确认操作 |
| Supersede | `POST /v1/pm/task-plans/{plan_id}/supersede` | 未发现 S04 控件 | V1 UI 暂不支持，等待单独产品决策 |
| Handoff payload | `GET /v1/pm/task-plans/{plan_id}/handoff?task_id=...` | 未发现 S04 封装/按钮 | 仅在 readiness 和 Ready 门禁后增加按 Task 资格预览/handoff |

审批决策 endpoint 与 Design approvals 共用。必须复用其 body 契约和 trusted-human 授权，不得在浏览器重写。

### 3.2 Task Readiness

| 能力 | 现有 API/行为 | 当前前端状态 | 设计动作 |
|---|---|---|---|
| 读取 Project readiness | `GET /v1/pm/项目/{project_id}/execution-readiness` | 已接入 | 保留为派生读取模型 |
| 修复 readiness 问题 | 无通用 readiness 修改 endpoint | 只有“打开 Task”导航 | 路由到权威源对象/命令 |
| 豁免 readiness 问题 | 未发现通用 waiver endpoint | 无操作 | 不添加 waiver 按钮或仅本地 waiver 状态 |
| 标记 Tasks Ready | `POST /v1/pm/项目/{project_id}/任务/mark-ready`，body `{task_ids}` | `tasks.ts` 有 API 封装，但 readiness 页未接入 | 增加显式人工选择/确认流程 |
| Plan handoff | `GET /v1/pm/task-plans/{plan_id}/handoff?task_id=...` | S04 视图未接入 | 增加资格预览；与 Run dispatch 区分 |

Mark-ready endpoint 不等于 Task Plan 审批。它通过人工专属命令路径，将符合条件的物化 Task 从 `draft` 转为 `ready`，并发出既定 TaskReady event。不得由 readiness 计算自动触发。

### 3.3 Dependencies

| 能力 | 现有 API/行为 | 当前前端状态 | 设计动作 |
|---|---|---|---|
| Project graph | `GET /v1/pm/项目/{project_id}/dependency-graph` | 已接入 | 保留图读取模型 |
| 单 Task 边 | `GET /v1/pm/任务/{task_id}/dependencies` | 有 API 封装 | 用于选中 Task 详情/边状态 |
| 新增边 | `POST /v1/pm/任务/{task_id}/dependencies` | 有 API 封装，Graph 视图未调用 | Owner 批准的 Task Inspector 操作 |
| 删除边 | `DELETE /v1/pm/任务/{task_id}/dependencies/{depends_on_task_id}?reason=...` | 有封装，但当前封装缺少 reason 参数 | UI 接线前修正封装契约；删除原因必填 |

新增请求字段：

- `depends_on_task_id`（必填）
- `required_condition`（可选；支持 `completed`、`accepted`、`deliverable_approved`）
- `required_deliverable_ref`（当 condition 为 `deliverable_approved` 时必填）

后端负责同 Project 成员资格、禁止自依赖、禁止重复边、禁止环、下游 Task 状态、事务审计和依赖解锁。UI 必须将后端冲突视为权威；客户端不能试图保证无环。

删除请求：

- `reason` 查询参数必填且不能为空。
- 成功删除返回 204；刷新 graph 和选中 Task 的边详情。
- 服务端确认之前不得乐观删除边。

### 3.4 Schedule

Timeline 使用 `PATCH /v1/pm/任务/{task_id}/schedule` 写入有效排期。

API 对排期元组（start、end、estimate）采用完整替换语义；null 清除对应值。保留现有 schedule editor，不得假设是部分 patch。

## 4. 拟议用户体验

### 4.1 Task Breakdown — Plan 治理面板

在选中计划的 header/detail 区域增加治理面板，显示：

- Plan 状态和选定 revision/version/hash。
- Revision 生命周期（draft / submitted / approved / rejected / superseded）。
- 现有审批记录、决策主体、理由和时间戳。
- Draft plan tasks 数量和已物化 Tasks 数量。
- 明确区分“请求审批”“批准/退回”和“物化 Tasks”。

操作可用性：

| 当前 Plan/Revision 状态 | 请求审批 | 人工决策 | 物化 |
|---|---:|---:|---:|
| Draft revision | 否（先提交） | 否 | 否 |
| Submitted / in review | 不允许重复请求 | 仅人工审批者 | 否 |
| Approved revision + approved plan | 否 | 已决策 | 若未全部物化则允许 |
| Rejected revision | 先创建新 draft/revision 再提交 | 否 | 否 |
| Superseded plan/revision | 否 | 否 | 否 |

精确状态映射必须从返回的 plan/revision 和审批记录推导；不能仅凭存在 Plan 或 AI 分解成功推断已审批。

建议流程：

1. 用户审阅完整 revision 内容、验证警告、源基线和 diff。
2. 若尚未提交，使用现有 submit 命令提交 revision 审查。
3. 用户请求 Plan 审批记录。
4. 获授权的人类审查者打开审批详情，检查固定的目标 hash/revision，并给出必填理由后决定批准/拒绝。
5. 只有 Plan 和选定 revision 都获批准后，人类才能调用 Materialize。
6. UI 从服务端重新加载 plan detail 和 progress；创建的 Tasks 通过 task ID 和 plan task key 关联。
7. 人类再单独选择符合条件的 Tasks 执行 Mark Ready；物化之后不会自动进入 Ready。

审批和物化必须是两个明确操作。禁止使用一个“批准并创建 Tasks”按钮，因为它会掩盖两个不同的治理事件。

### 4.2 物化确认

确认对话框必须说明：

- 选定的 plan code/title 和精确 revision number/hash。
- Draft plan tasks 的数量、标题/键。
- 已物化数量和剩余数量。
- 新建的正式 Tasks 状态是 `draft`，不是 `ready`。
- 后续重新分解不会覆盖既有物化 Tasks。
- Dependency 和 Repository 建议由后端验证/处理。
- 物化是幂等操作；重复请求不得创建重复 Tasks。

前端必须发送后端定义的精确 request DTO。除非 API 契约明确要求，不得臆造 body 字段或使用客户端生成的 idempotency key。请求 pending 时禁用重复提交，但超时重试正确性必须依赖服务端幂等。

网络结果不确定时：

1. 不得仅因超时就将业务结果确定显示为“失败”。
2. 重新获取 plan detail/progress。
3. 根据 `plan_revision_id` / `plan_task_key` 物化 Task 记录进行核对。
4. 只有权威读取模型显示仍有未物化工作时才允许重试。

### 4.3 Dependency Graph — 默认只读，可选治理边管理

当前 Project graph 继续是后端派生读取模型，负责层级、关键路径、并行组和环检测。

选中节点 Inspector 可以显示：

- 上游前置依赖及其 condition/satisfied 状态。
- 下游依赖者。
- “打开 Task”导航。
- 在选中 Task detail/Inspector 中提供“管理依赖”入口（Owner 已批准）；Graph canvas 本身保持只读。

批准的 Inspector 新增/删除交互：

- 明确选择下游 Task 和上游 Task。
- 用通俗语言说明边方向（“此 Task 依赖于……”）。
- 条件选择器只展示支持的值。
- `deliverable_approved` 必须提供 deliverable reference。
- 删除前必须填写 reason。
- 确认破坏性边删除，并说明对依赖 readiness/unlock 的影响。
- 成功后刷新 Project graph 和选中 Task 的 dependency detail。
- 以领域专用消息展示 404/409 冲突（包括环、重复、跨 Project、非 pending），不得本地修改。

已批准的产品决策：Graph canvas 保持只读；从选中 Task 的详情/Inspector 管理边，因为依赖所有权属于单个 Task，现有命令也是 Task 范围。不得启用 graph drag-to-connect；它会模糊边方向和前置条件语义。获得单独实施授权前 UI 保持不变。

### 4.4 Execution Readiness — 问题导航与人工 Ready 操作

Readiness 继续作为计算清单。每个问题应标识：

- 哪个检查分区 A–F 失败；
- 涉及哪个 Task 和源对象；
- 失败原因及应修改的权威状态/来源；
- 若存在，指向源对象页面的深链接。

Readiness 行不得增加“解决”或“豁免”按钮。必须在所有者领域中修复：

- Task 定义/验收标准 → Task detail edit。
- Requirement/design/ADR 可追溯性 → 对应 Requirements/Design/ADR 页面。
- Dependency 问题 → 选中 Task 的 dependency 管理（Owner 批准的 Inspector 交互）。
- Repository/engineering 准备 → Repository binding/configuration owner。
- Approval 问题 → 对应人工审批界面。

修复后，用户显式刷新/重新验证 readiness 读取模型。

对 readiness 可接受且 Task 状态符合条件的 Tasks，暴露独立人工专属“Mark Ready”批量操作：

1. 用户选择一个或多个 Tasks。
2. UI 显示每个选中 Task 的 readiness 状态和阻塞项。
3. 只有满足服务端 mark-ready 前置条件的 Task 才启用；服务端仍是最终权威。
4. 确认内容说明这是正式 Task 状态转换，且可能通过 TaskReady 入队执行。
5. 调用 `POST /v1/pm/项目/{project_id}/任务/mark-ready`。
6. 分别显示 `ready`、`already_ready` 和 `skipped` 结果；重新获取 readiness 和 Task 状态。

不得将 Project 级汇总状态 `ready` 等同于每个 Task 都具备独立资格。服务端响应是权威。

### 4.5 Handoff — 预览不是 Dispatch

对于已批准 Plan 和选定的物化 Task，handoff endpoint 可以提供资格/上下文 payload。UI 应标记为“检查 handoff 资格”或“预览执行上下文”，不能标为“开始执行”。

后端资格检查包括：

- Task 为 `ready`。
- 源 Plan 已批准。
- 前置依赖已满足。
- 存在验收标准。
- Repository binding 有效。

Handoff GET 本身不创建 Run，也不证明 Runner 可用。Run dispatch 是具有独立授权和执行生命周期的 S05 操作。未来 S05 handoff 控件必须依据实际 Run 命令设计，不能从此 GET endpoint 推断。

## 5. 命令/状态矩阵

| 用户意图 | 命令 | 主体/门禁 | 状态效果 | UI 确认 |
|---|---|---|---|---|
| 提交 revision | 现有 Task Plan submit endpoint | 已授权 Project 主体；后端验证生命周期 | Revision submitted/frozen | 审阅内容和 revision |
| 请求 Plan 审批 | `POST .../task-plans/{id}/approvals` | Project 可见主体；后端创建审批 | Pending approval record | 尚非正式批准 |
| 批准/拒绝 | 共享 `POST .../design-approvals/{id}/decide` | 人类/trusted interactive 主体 | Approval 和 Plan/revision 决策 | 必填决策理由 |
| 物化 | `POST .../task-plans/{id}/materialize` | Project 可见主体；后端强制已批准 Plan/revision 和幂等 | 创建/复用 draft Tasks | 精确 revision 和 Task 列表 |
| 新增依赖 | `POST .../任务/{id}/dependencies` | Project 可见主体；后端检查图/状态不变量 | 增加边、审计、可能解锁 | 方向、条件、环错误 |
| 删除依赖 | `DELETE .../任务/{id}/dependencies/{upstream}?reason=...` | Project 可见主体；reason 必填 | 删除边、审计、可能解锁 | 原因和影响 |
| Mark Ready | `POST .../项目/{id}/任务/mark-ready` | 人工专属门禁 | 符合条件 draft Tasks → ready；TaskReady events | 正式转换及可能的 dispatch 入队 |
| Handoff 预览 | `GET .../task-plans/{id}/handoff?task_id=...` | Project 可见主体 | 不修改状态 | 明确标为预览 |
| 编辑排期 | `PATCH .../任务/{id}/schedule` | 现有 Task 写入授权 | 替换有效排期元组 | 完整元组语义 |

## 6. 错误、并发与过期数据行为

- **403**：权限或人工专属门禁拒绝。保留当前数据可见；解释所需主体/权限，不自动重试。
- **404**：目标缺失或不可见。不得披露跨 Tenant/Project 存在性。
- **409 approval already decided / stale approval target**：重新加载 approval 和 Plan revision；不得静默将审批重定向到更新 revision。
- **409 stale Task revision / transition conflict**：重新获取 Task；要求用户审阅变更状态后重试。
- **409 dependency cycle / duplicate / cross-project / task-not-pending**：刷新 graph 和选中 Task；显示领域专用消息。
- **400 缺少 dependency removal reason**：保持对话框打开，要求填写非空理由。
- **修改后网络超时**：将结果视为未知；重试前通过权威 GET 对账。
- **命令成功但后续 UI 刷新失败**：仅当修改响应确认成功时才显示命令成功；提示读取模型过期并提供刷新。
- 所有写入控件都需要 pending 状态抑制并防止双击重复；正确性边界仍是服务端幂等/CAS。

## 7. 路由/组件/API 实施映射

| 界面 | 现有组件 | 拟议变更 |
|---|---|---|
| Task Breakdown | `TaskBreakdownView.vue` | 增加 Plan 治理面板、审批时间线、物化确认和物化 Task 链接 |
| Task Plan API | `api/task-plans.ts` | DTO 确认后增加类型化 submit/request-approval/decide/materialize/handoff 封装 |
| 共享 Approval API | 现有共享审批 API | 复用；不分叉决策逻辑 |
| Dependency Graph | `DependencyGraphView.vue` | 保持 Graph 只读；按 D-019-01 增加选中 Task dependency inspector |
| Task detail | Task detail view | Owner 批准的 Task 范围依赖编辑器首选位置 |
| Task API | `api/tasks.ts` | 给 `removeTaskDependency` 增加必填 reason 参数；保留类型化 condition union |
| Execution Readiness | `ExecutionReadinessView.vue` | 增加权威修复深链接和 Owner 批准的人工 Mark Ready 选择/操作 |
| Task API | `api/tasks.ts` | 复用现有 `markTasksReady`；不重复封装 endpoint |
| Handoff | Task Breakdown / readiness detail | 增加类型化 GET 封装，仅做预览；不创建 Run |
| Timeline | 现有 `TimelineView.vue` | 不重新设计治理；保留现有排期写入语义 |

## 8. 浏览器 E2E 验收矩阵

以下是拟议测试，不是已执行结果。

| ID | 场景 | 预期结果 |
|---|---|---|
| S04-UI-GOV-01 | Draft Plan 无审批/物化操作 | 操作禁用/隐藏并解释状态 |
| S04-UI-GOV-02 | 提交 revision 并请求审批 | Pending approval 显示精确 revision 锚点 |
| S04-UI-GOV-03 | AI/API-key 尝试审批决策 | 服务端拒绝；Plan/revision 状态不变 |
| S04-UI-GOV-04 | 人类批准当前 submitted revision | Approval 和 Plan/revision 显示批准主体/理由 |
| S04-UI-GOV-05 | 人类填写理由后拒绝 | 显示 Rejected；不可物化 |
| S04-UI-GOV-06 | 物化已批准 revision | Tasks 以 draft 出现，并有 plan revision/key 可追溯性 |
| S04-UI-GOV-07 | 双击/重试物化 | 不重复创建 Task；UI 对账既有物化 Task |
| S04-UI-GOV-08 | 决策前审批目标 revision 变化 | 拒绝过期目标；UI 重新加载并要求重新审查 |
| S04-UI-GOV-09 | 使用有效 condition 新增 dependency | 服务端持久化边；Graph 和 Inspector 刷新 |
| S04-UI-GOV-10 | 新增自依赖/重复/环/跨 Project/ready Task 边 | 服务端拒绝；Graph 不变 |
| S04-UI-GOV-11 | 不提供 reason 删除 dependency | UI 阻止；服务端 400 负向场景也覆盖 |
| S04-UI-GOV-12 | 提供 reason 删除 dependency | 删除边，保留审计理由，刷新 Graph |
| S04-UI-GOV-13 | 点击 Readiness blocker | 打开权威源页面；没有本地“已解决”开关 |
| S04-UI-GOV-14 | AI 尝试 Mark Ready | 403；没有 TaskReady event/状态转换 |
| S04-UI-GOV-15 | 人类将符合条件的 draft Tasks 标记 Ready | 展示服务端结果分类；刷新 readiness |
| S04-UI-GOV-16 | Handoff 资格检查 | 仅预览；不创建 Run |
| S04-UI-GOV-17 | 对非 ready Task 请求 Handoff | 展示后端拒绝；不修改状态 |
| S04-UI-GOV-18 | 向 UI 请求注入跨 Project Task/Plan ID | 404；不披露数据或修改状态 |
| S04-UI-GOV-19 | 修改成功但后续 GET 失败 | UI 保留成功结果并提示读取模型过期 |
| S04-UI-GOV-20 | Schedule 修改 | 保留现有完整元组语义 |

D-019-01 已批准。S04-UI-GOV-09 至 S04-UI-GOV-12 是 Task Inspector 实施的拟议 V1 UI 验收场景；后端回归覆盖另行负责。

## 9. 实施前所需产品决策

| 决策 | 建议 | 状态 |
|---|---|---|
| D-019-01：S04 UI 是否暴露 dependency edge 编辑？ | 是，Task 范围 editor/inspector；Graph canvas 保持只读 | **Owner 已批准 — 2026-12-07** |
| D-019-02：审批后是否允许任何 Project 可见人类物化，还是要求特定角色？ | 保留现有后端授权；UI 不发明新角色门禁 | 实施前确认 API 行为 |
| D-019-03：Execution Readiness 页面是否暴露 Mark Ready？ | 是，显式选择 Task 并由服务端确认的独立人工操作 | **Owner 已批准 — 2026-12-07** |
| D-019-04：S04 是否暴露 handoff preview？ | 是，只读资格/上下文预览；不 Run dispatch | **Owner 已批准 — 2026-12-07** |
| D-019-05：V1 是否暴露 Plan supersede？ | 否；等待单独批准生命周期/替换 UX 需求 | 建议默认 |
| D-019-06：是否允许 readiness waiver？ | 不支持通用 waiver；未观察到后端能力或已批准策略 | 未提出 |

## 10. 实施顺序

1. **P0 — 契约正确性：**在目标源码 commit 上核对 submit、approval decision、materialize、mark-ready 和 handoff 的精确 DTO/错误 payload；修复 dependency remove 前端封装，要求 reason。
2. **P1 — Task Plan 治理：**接入 submit/request approval/approval decision/materialize，使用独立确认和写后读取对账。
3. **P1 — Readiness 修复：**为 blocker 增加深链接，并增加 Owner 批准的显式人工 Mark Ready 选择/确认流程。
4. **P2 — Dependency editor：**按 D-019-01 Owner 批准的交互复用现有封装和后端检查。
5. **P2 — Handoff preview：**实现 Owner 批准的只读资格/上下文预览；确保不创建 Run。
6. 增加浏览器 E2E 场景，并在精确实施 HEAD 上运行；后端/API 测试和当前 CI 另行记录。

## 11. 已知限制与未解决证据

- 本设计基于 `c966f7ca` 源码检查；没有运行测试或操作在线环境。
- `MaterializeRequest` 的精确 Rust request DTO、审批响应 Schema 和 handoff 响应 Schema 必须在前端实施前从源码读取。本文刻意不臆造。
- 项目 Dependency Graph 页面使用 Project 全局读取模型，而 dependency 修改按 Task 范围执行。UI 选择和刷新策略必须保留此区别。
- 当前 `removeTaskDependency` 前端 helper 不接受 API 所要求的必填 reason 查询参数。暴露删除操作前必须解决此具体封装不匹配。
- 本设计没有证据证明当前 HEAD 的浏览器 E2E 或 CI 通过。

## 12. 证据链接

以下链接均固定到已检查的 AI-PM 源码基线：

- [Task Plan 前端 API](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/api/task-plans.ts)
- [Task Plan 视图](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/任务/breakdown/TaskBreakdownView.vue)
- [Task Plan REST 路由和 trusted-context 门禁](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_plans.rs)
- [Task Plan 应用服务](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/task_plan.rs)
- [Task Plan 后端实施报告](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/result/scenarios/s04/S04-01-backend-implementation-report-v1.md)
- [Dependency endpoints](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/task_dependencies.rs)
- [Dependency 前端 API 封装](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/api/tasks.ts)
- [Dependency Graph 视图](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/任务/planning/DependencyGraphView.vue)
- [Task 读取 API 和 mark-ready 路由](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_writes.rs)
- [Task 读取模型和 readiness 路由](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_tasks.rs)
- [Execution Readiness 视图](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/任务/readiness/ExecutionReadinessView.vue)
- [Task dependency 契约和实施记录](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/result/任务/ai-pm-task-dependency-v1.md)

## 13. 批准边界

本文记录 Owner 已批准的产品交互决策，但仍需独立设计评审。不授权源码实施、迁移、API 变更、UI 变更、测试变更、PR 创建、合并、部署或发布。需要单独的实施授权。

### 9.1 Owner 决策记录 — D-019-01（2026-12-07）

**已批准：**通过选中 Task 的详情/Inspector 暴露 dependency edge 管理；项目 Dependency Graph canvas 保持只读。

未来单独授权实施的后果：

- Graph canvas 仍是派生的 Project 全局读取模型；不支持拖拽连线或直接在画布修改。
- Inspector 按 Task 范围工作，并明确边方向：“此 Task 依赖于……”。
- 新增使用现有 Task 范围 POST endpoint 和受支持的 condition 词汇表；`deliverable_approved` 要求 deliverable reference。
- 删除使用现有 Task 范围 DELETE endpoint，要求非空 reason。暴露操作前必须修复前端 API 封装不匹配。
- 服务端同 Project、环、重复、Task 状态、授权和审计检查仍为权威。只有服务端确认后 UI 才刷新 Graph 和选中 Task 的边。
- 此批准仅解决产品交互决策。**不**授权 AI-PM 源码/UI/API/测试变更、PR 创建、合并、部署或发布。

D-019-03（Readiness 页面 Mark Ready）和 D-019-04（Handoff Preview）已由 Owner 于 2026-12-07 批准，见 §9.2。

### 9.2 Owner 决策记录 — D-019-03 和 D-019-04（2026-12-07）

**D-019-03 — 已批准：**Execution Readiness 可以对显式选定且符合条件的 draft Tasks 暴露人工专属 Mark Ready 操作。

- UI 必须在确认前显示每个选中 Task 的 readiness 状态和阻塞项。
- 用户必须显式确认正式的 `draft → ready` 转换。
- 确认内容必须披露既定 TaskReady event 可能入队执行。
- 现有人工专属 API 仍是权威；readiness 计算不得自动触发转换。
- 必须分别展示 `ready`、`already_ready`、`skipped` 结果，并刷新权威 Task/readiness 状态。

**D-019-04 — 已批准：**S04 可以为选中 Task 提供只读 Handoff Preview。

- 预览可以调用现有 GET 资格/上下文 endpoint。
- 必须清楚标记为 preview/check eligibility，不能标为“Start execution”。
- 不创建 Run、不 dispatch Runner、不修改状态。
- 实际 Run 创建/dispatch 仍属于独立 S05 命令和授权边界。

两项批准都只解决产品交互决策。**不**授权 AI-PM 源码/UI/API/测试变更、PR 创建、合并、部署或发布。
