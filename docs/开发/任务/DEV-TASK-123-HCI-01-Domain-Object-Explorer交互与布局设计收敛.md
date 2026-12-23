# DEV-TASK-123 — HCI-01 Domain Object Explorer 交互与布局设计收敛

- Task ID: `DEV-TASK-123`
- Goal: `DEV-GOAL-001` — 持续开发与完善 AI-PM
- Type: **PRODUCT DESIGN + CONTRACT RECONCILIATION + INDEPENDENT REVIEW + DOCUMENTATION**
- Status: **Active — Owner 2026-12-23 授权推进设计收敛**
- Authorization: Owner 2026-12-23 “请推进”；范围为正式产品交互/布局设计、相关契约只读核验、独立评审准备。**不包含实现授权**。
- Owner: Idevance Project Owner；AI-PM 产品治理负责协调
- Design target: Goal-chat Domain Object Explorer
- Implementation repository (future, not in scope): `Idevance/ai-pm-frontend`
- Governance repository: `Idevance/dev-ai-om`
- Last Updated: 2026-12-23

## 1. Objective

将 Owner 与助手在 Domain Object Explorer HTML prototype V0.1–V0.5 讨论中形成的产品决定，收敛为正式、可审查、可交给后续实现任务使用的产品交互与布局设计基线。

设计必须与现有 Domain Object 技术/View Model 契约保持一致；发现语义冲突或缺少权威数据支撑时，明确登记并核验，不得擅自补造 ProjC/Goal-chat 后端能力。

## 2. Governing decisions and constraints

- Goal-chat 使用统一 Domain Object 集合；切换 Subject 不改变节点集合。
- Subject activation 是 Goal-chat 侧独立关系；同一对象可被多个 Subject 激活，各 Subject 状态互不传播。
- ProjC 是 Domain Object 唯一权威来源；KB、PC 不是并列对象权威。
- 当前 Subject 激活对象向中心聚合；共享激活对象在当前激活集合内优先靠近中心。
- 未激活对象保留在图中并降低透明度；Unknown / Unavailable 不伪装为 Inactive。
- 关系线采用 UML-inspired 表达，并支持端点 multiplicity（如 `1..*`）；只有权威关系契约提供的语义才可表达。
- 用户可手工拖动对象避开遮挡；拖动后位置自动锁定，自动布局只调整未锁定节点；支持解除锁定与重置布局。
- Subject 切换时，未锁定节点平滑重新布局；用户锁定位置保留。
- Domain Object 详情只读；任何领域修改仍受 AI-PM CUT 与 ProjC 自身治理边界约束。
- 简化优先：Alpha 不因中心聚合引入重型布局依赖，不扩展为 UML 编辑器。

## 3. Scope

1. 编制 [Domain Object Explorer 交互与布局设计 V0.1](../../设计/HCI-01-Goal-chat-Domain-Object-Explorer-交互与布局设计-V0.1.md)。
2. 对照上位技术设计/V​​iew Model 契约，核验统一对象集合与 subject-scoped 数据读取签名是否一致。
3. 只读核验 ProjC 关系模型/契约是否明确提供关系方向、关系 kind、端点 multiplicity；记录证据与缺口。
4. 定义自动布局优先级、稳定性、碰撞处理、Subject 切换过渡和手工锁定行为。
5. 定义视觉状态表达、只读详情、关系线、多重性和悬空关系的验收标准。
6. 准备独立设计评审材料，明确阻断项和未决依赖。

## 4. Non-goals

- 不修改 `Idevance/ai-pm-frontend` 代码，不改 PR #13，不合并或转换 PR 状态。
- 不实现 Workspace 正式集成，不启动后端激活 API/持久化实现。
- 不修改 ProjC/PC/KB 的权威内容、schema、API 或 Git 数据。
- 不新增/冻结 CUT 协议或执行任何 CUT。
- 不实现 Three.js，不引入 d3-force 等布局运行时依赖。
- 不把 Goal/Output/Subject 本身扩展为本图的 Domain Object 节点。
- 不把 HTML fixture 的关系类型、方向、多重性、跨 Subject 统计当作生产数据证据。

## 5. Source baselines

- `Idevance/dev-ai-om/main`：任务启动时核验 HEAD `872deae647719c2871e3141e936781065b775149`。
- [HCI-01 Goal-chat Domain Object 可视化技术设计与 View Model 契约 V0.1](../../设计/HCI-01-Goal-chat-Domain-Object-可视化技术设计与-View-Model-契约-V0.1.md)。
- [DEV-TASK-118](DEV-TASK-118-HCI-01-Goal-chat-Domain-Object可视化技术预研与实现.md)。
- [DEV-TASK-119](DEV-TASK-119-HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新.md)。
- `Idevance/ai-pm-frontend` PR #13：已交付 SVG MVP；当前产品验收与后续集成仍为 Owner 门禁。启动时须重新核验 PR head 与状态，不能仅依赖历史记录。
- ProjC current main / approved model and relation contracts：只读核验时记录确切 SHA/path；如无法确认权威契约，明确标为 unresolved。

## 6. Deliverables

- D1：产品交互与布局设计候选 V0.1。
- D2：统一对象集合 / Subject activation / ProjC relation contract reconciliation 记录。
- D3：布局与手工交互验收矩阵。
- D4：独立设计评审请求包及 Owner 决策摘要。

## 7. Acceptance criteria

- [ ] 明确 Goal-chat 统一对象集合不随 Subject 改变。
- [ ] 激活状态按 Subject 独立；多 Subject 共享同一对象身份。
- [ ] Active / inactive-other-subject / inactive-all / pending / unknown / unavailable 语义清楚，数据不完整时不推断跨 Subject 状态。
- [ ] 当前 Subject Active 对象中心聚合；共享激活对象获得更高中心优先级。
- [ ] 未激活对象透明度降低但仍可读；关系与对象身份不因布局改变。
- [ ] Subject 切换时未锁定节点平滑布局，锁定节点位置保持。
- [ ] 手工拖动自动锁定；可解除锁定；重置布局仅清除视图偏好。
- [ ] 碰撞处理不得移动用户锁定节点；不能解决时明确提示。
- [ ] UML-inspired relation kind / direction / aggregation / composition / multiplicity 仅按权威数据表达。
- [ ] 多重性按端点呈现；无数据不推断默认值。
- [ ] 悬空关系不伪造目标节点。
- [ ] 详情只读，CUT 边界与 ProjC 唯一权威来源保持不变。
- [ ] 与现有技术契约的矛盾/缺口已明确登记，未静默扩展 DTO 或 API。
- [ ] 独立评审结果与 Owner 设计接受状态明确记录。
- [ ] 未发生任何实现、合并、后端契约冻结或 CUT 操作。

## 8. Execution plan

1. Pin governance repository baseline and inspect current related docs.
2. Produce design candidate and task registration.
3. Read-only inspect current ProjC relation model and DEV-TASK-119 service contract; determine whether direction/multiplicity and Goal-chat-scoped object collection are already represented.
4. Reconcile findings into design candidate without changing authoritative contracts.
5. Prepare independent review request; stop for Owner design acceptance before any implementation Task.

## 9. Authorization boundary

Authorized:
- Read-only GitHub inspection of relevant repositories, branches, PRs, docs and model contracts.
- Create/update design, task and review-preparation documentation in `Idevance/dev-ai-om` within this task.
- Prepare independent review request and Owner decision summary.

Not authorized:
- Any frontend/backend source code, test, schema, migration, API or deployment changes.
- Any ProjC/PC/KB authoritative content mutation.
- PR #13 merge, ready-for-review transition, branch changes, Workspace integration.
- CUT creation, confirmation, dispatch or consumption.
- Any production/shared database operation.
- Creating/activating a subsequent implementation Task.

## 10. Status log

- 2026-12-23: Created under Owner “请推进” for bounded product design, read-only contract reconciliation and independent review preparation. No implementation authorization is implied.
- 2026-12-23: D1 candidate V0.1 and task registration prepared on branch `docs/hci-01-domain-object-explorer-layout-v0.1`, based on `main@872deae647719c2871e3141e936781065b775149`. Review and source-contract reconciliation remain pending.

## 11. Closure

Close only after D1–D4 are delivered, independent review disposition is recorded, and Owner design acceptance is explicit. Implementation requires a separate Owner-authorized task.
