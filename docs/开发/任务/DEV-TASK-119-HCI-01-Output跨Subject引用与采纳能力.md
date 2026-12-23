# DEV-TASK-119 — HCI-01 Output 跨 Subject 引用与采纳能力契约（Draft）

- Task ID: `DEV-TASK-119`
- Type: **BACKEND DOMAIN/API DESIGN + IMPLEMENTATION + INTEGRATION TEST**
- Status: **Draft — 缺口已确认；等待独立设计复核与 Owner 实施授权**
- Governance repository: `Idevance/dev-ai-om`
- Implementation repository: `Idevance/ai-pm`
- Related: DEV-TASK-115、DEV-TASK-116、DEV-TASK-117；ai-pm PR #81/#82；《Subject Context 与 Output 引用集成验收补遗 V0.1》
- Last Updated: 2026-12-22

## 1. Objective

为 HCI-01 Alpha 补齐 Output 的跨 Subject **引用**与**采纳**两个独立动作，使 IA-06、IA-08 可由真实 API、权威数据库记录和可重复集成测试证明。

本任务仅登记已确认的能力缺口，不把 Output discovery、fetch、retain 或 Handoff 误认为引用/采纳。引用、保留、采纳必须保持三个独立动作；任何动作均不得自动复制 Output 到 Parent 或兄弟 Child。

## 2. Authoritative semantics

以 Owner 补遗 V0.1 §2.4、§4 IA-06/IA-08/IA-10、§5 为权威：

- **Reference（引用）**：建立当前讨论/Subject 对既有 Output 的引用关系；不改变 Output 原始归属，不创建副本，不等于保留或采纳。
- **Retain（保留）**：沿用既有 Alpha 明确保留语义；保留关系归属来源 Subject，不因切换而转移。
- **Adopt（采纳）**：记录用户对 Output 的采用意图及归属 Subject；不改变 Output 原始归属，不自动复制正文，不等于 Reference 或 Retain。
- Subject 派生不得复制 Outputs；对 Child A 的操作不得改变 Parent 或兄弟 Child D 的状态。
- Child D 在 IA-02/04/10 测试中固定为 Parent 的另一个直接子 Subject，与 Child A 互为兄弟。

## 3. Scope

### In scope

1. 设计 Reference 与 Adopt 的领域关系、生命周期、唯一性/幂等规则、撤销/重复请求行为（如现有 Alpha 语义未定义撤销，不得擅自增加撤销能力）。
2. 设计并登记 API 契约：请求主体、目标 Subject、Output 标识、授权检查、成功/冲突/不存在响应；具体路由与 payload 由设计阶段提出，不能在实施前假定。
3. 设计持久化结构与索引/约束，保证来源归属、目标引用/采纳归属及租户/GoalChat 边界一致。
4. 实现 API 与应用服务；保留既有 retain 端点语义，不将三种动作合并为一个状态字段。
5. 增加真实 PostgreSQL 集成测试及 API 响应/数据库记录证据。
6. 覆盖 IA-06、IA-08，并为 IA-10 的 Reference/Retain/Adopt 三种动作分别提供兄弟隔离断言。
7. 与前端 DEV-TASK-116 提供稳定、已登记的调用契约；前端实现不属于本任务。

### Out of scope

- 不自动复制 Output 正文到 Parent/Child。
- 不自动同步、合并或传播引用/采纳状态。
- 不引入 Output 版本审批、发布、胜出、评分或同步工作流。
- 不改变 Subject 消息 lineage、Execution 上下文、Goal 生命周期。
- 不启用 Worker、真实 Provider 或 LLM。
- 不改变 V1.0 §5 验收标准。
- 不实施前端 UI、Figma 或 Workspace 视觉改版。

## 4. Required design decisions before implementation

设计阶段必须明确并提交决策记录，至少包括：

1. Reference 的关系方向与归属：是「引用者 Subject → 被引用 Output」，还是由 Output 反向记录引用方；不得把 source_subject_id 改写为引用目标。
2. Adopt 的归属：记录 actor、目标 Subject、被采纳 Output、发生时间及状态；不得将其压缩成 retain 标志。
3. 引用/采纳是否允许跨 GoalChat；默认拒绝跨租户/无权访问；跨 GoalChat 能力不得在缺少 Owner 明确语义时自行开放。
4. 权限：每次写入和读取均按当前请求主体及目标 Subject/Output 做服务端授权；不可依赖前端隐藏按钮。
5. 幂等：重复提交不得产生重复关系；明确唯一键与冲突响应。
6. Output 未保留时是否允许引用或采纳。Owner 补遗要求 IA-09 区分草稿/引用/保留，但未完整定义所有组合；该问题必须作为设计决策上报，不得猜测。
7. 删除/撤销/Output 终态的行为；未定义的动作列为不支持，不增加额外产品语义。
8. Workspace 返回形状如何分别呈现 source Outputs、references、adoptions；不得混在 retained Outputs 列表中。
9. 数据库证据查询方式与测试隔离策略；证明操作只影响目标 Subject，不影响 Parent/兄弟 Subject。

## 5. Acceptance criteria

- [ ] D1 领域语义与 API/DB 契约设计完成，所有第 4 节问题有明确决策或显式待 Owner 决策项。
- [ ] D2 API 契约登记到项目协议基线，路由、DTO、错误码、授权和幂等语义一致。
- [ ] D3 Reference 与 Adopt 持久化关系实现；Retain 保持独立既有语义。
- [ ] D4 IA-06：引用后切换 Subject，引用记录仍归属原引用 Subject；Output 原始归属不变；目标 Subject 不自动获得引用/保留/采纳关系。
- [ ] D5 IA-08：采纳后切换 Subject，采纳记录仍归属原采纳 Subject；切换不传播采纳状态。
- [ ] D6 IA-10：Parent、Child A、Child D 三层测试中，分别执行 Reference/Retain/Adopt；每项均断言另外两个 Subject 的数据库记录与 API Workspace 无变化。
- [ ] D7 IA-09：未保留 Output 的 API/数据库/Workspace 状态不会被误呈现为 retained；同时覆盖引用/采纳与 retain 的独立关系（具体允许组合按 D1 决策）。
- [ ] D8 每个 IA 场景均归档 API 响应、数据库记录、集成测试三类证据；真实 PostgreSQL，可在 CI 重复运行。
- [ ] D9 授权/租户隔离/幂等/并发唯一性测试通过；不暴露无权 Output 是否存在。
- [ ] D10 独立评审 PASS；PR 保持 Draft 直至 Owner 单独批准 Ready/merge；不部署、不启用 Worker。

## 6. Dependencies and sequencing

- PR #81/#82 当前为 OPEN；本任务须基于经 Owner 验收的后端基线复核实现，不假定 PR 已合并。
- PR #82 当前明确记录「跨 Subject Outputs 引用/采纳流程未实现」，且 S4 discovery 仅返回最小 metadata；该发现是本任务立项依据。
- 本任务先完成 D1 设计，不直接进入 D3 代码实现。
- DEV-TASK-116 前端在后端契约批准前不得猜测 API 路由或 payload。
- IA-05 的 Context Manifest 未决问题不属于本任务，须单独处置，不借此扩大 Output 范围。

## 7. Evidence requirements

每个集成场景必须同时包含：

1. **API**：实际请求/响应、状态码、主体与 Subject 选择上下文。
2. **Database**：引用/采纳/保留关系的持久记录、来源 Output 归属、目标 Subject 归属、兄弟 Subject 无变化的查询结果。
3. **Integration test**：真实 PostgreSQL + 全套 migration，可重复执行；不以 mock/stub 替代。

Figma 原型、前端组件测试、HTTP stub 不能作为后端 IA 通过证据。

## 8. Execution log

- 2026-12-22：根据 Owner 补遗 V0.1 §4 IA-06/08/10 与 ai-pm PR #82 §6 现状检查，确认 Reference/Adopt 后端 Alpha 端点缺失；登记 Draft 契约。**未授权代码/API/schema/migration 实施。**
