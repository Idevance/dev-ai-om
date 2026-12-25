# DEV-TASK-115 — HCI-01 Goal-chat 1.0 Alpha 开发交付文档

- Task ID: `DEV-TASK-115`
- Type: **DESIGN + DOCUMENTATION + ACCEPTANCE CRITERIA**
- Status: **In Review — Developer Handoff Ready**
- Authorization: **Authorized — documentation and requirements handoff only (Owner, 2026-12-21)**
- Product baseline: [HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](../../设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md)
- Detailed design: [HCI-01 Goal-chat 1.0 Alpha 实现准备设计 V0.2](../../设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md)
- Developer handoff: [开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md)
- Governance repository: `Idevance/dev-ai-om`
- Implementation owner: **Development team (separately assigned by engineering management)**
- Last Updated: 2026-12-21

## 1. Objective

将 Owner 与 AI 讨论形成的 Goal-chat 1.0 Alpha 产品方案，整理成开发团队可直接理解、实现和验收的交付包。

**本 Task 的交付是产品要求、交互设计、领域边界、验收标准和讨论决策记录；不负责编写或修改 AI-PM 代码。** 开发团队负责技术设计细化、代码实现、测试、运行和提交实现证据。

## 2. Deliverables

1. [开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md) — 面向开发团队的主交付文件，规定用户体验、产品语义、Alpha 范围和 HCI-01 至 HCI-24 验收场景。
2. [Subject Context 与 Output 引用集成验收补遗 V0.1](../../设计/HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md) — Owner 2026-12-22 提供的集成验收补充：十场景 IA-01…IA-10 与「API + 数据库记录 + 集成测试」证据纪律；作为 V1.0 §5 的证据级补充，不改变通过标准。
3. [设计基线 V0.1](../../设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md) — 产品目标、领域边界、核心旅程和历史验收场景。
4. [实现准备设计 V0.2](../../设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md) — 已接受的详细领域/工程设计参考。
5. [S0 物理契约 V0.3](../../../result/DEV-TASK-115/S0-物理契约候选-V0.3.md)、[API/DTO 参考 V0.1](../../../result/DEV-TASK-115/S0-API-DTO契约候选-V0.1.md) 和 [DDL 草案](../../../result/DEV-TASK-115/S0-postgresql-ddl-candidate-V0.1.sql) — 技术讨论参考，不要求开发团队照抄。
6. [讨论与决策归档](../../../result/DEV-TASK-115/README.md) — 记录 Owner 决策、边界和历史变更。

## 3. Scope

- 汇总自然语言优先、LLM 主动结构化、用户掌握重要决定的交互要求。
- 明确 Goal、Subject、Message、Execution、Discussion Output、Workspace、完成/取消和 Candidate Handoff 的用户可观察行为。
- 明确 AI-PM、CUT、Task 和 Goal-chat 的权威边界。
- 整理 OwnerScope 访问规则及 Owner 对权限并发的简化决定。
- 提供开发团队可验证的验收场景和交付证据要求。
- 记录技术参考与产品规范之间的优先级，允许开发团队选择更简单的实现方式。

## 4. Non-goals

- 不在本 Task 编写 migration、SQL、Rust、API、DTO、Worker 或测试代码。
- 不负责决定开发团队内部模块结构、数据库物理表、crate、框架或具体技术实现。
- 不执行数据库迁移，不启用 Worker/provider，不实现 Candidate Intake receiver。
- 不负责 PR merge、release 或 deployment。

## 5. Owner-confirmed decisions

- Goal-chat 是 AI-PM 系统内独立领域模块，不是独立微服务；不以旧 AI-PM Conversation 业务实现作为基础。
- 用户只面对一个统一 LLM 软件团队界面；Chat + Subject Workspace 是 Alpha 的主要交互方向。
- 用户不需要先填写 Goal、Subject 或执行参数；LLM 主动理解和结构化。
- 重要决定由用户明确作出；LLM 建议、普通对话认可、查看、保留和引用均不自动构成用户确认或采纳。
- Goal-chat 只有 Active / Completed / Cancelled；Completed / Cancelled 是终态。
- Subject 通过 ParentSubject / ForkMessage 表达派生；消息只保存一份，子 Subject 遵循 fork 可见性边界。
- Discussion Output 可在讨论过程中保留；保留与成熟度、采纳、交接分离；已保留成果在 Goal-chat 终态后继续存在。
- Candidate Handoff 只发生在 Completed 后且用户明确选择并确认；AI-PM 拥有 Receipt、CUT 和正式 Task 权威。
- Product-scoped access 要求 active human + 有效 Product Member（Owner/Member）+ Product normal；Team membership 本身不够。
- Project-scoped interactive/off 人类请求按 Project owning Team active membership；其他通道需要显式 Project Member 授权。
- 每个请求正常检查当前 principal 与 OwnerScope。Alpha 不要求权限撤销/停用/生命周期变化与在途请求之间的严格并发顺序，不引入授权锁或 TOCTOU fencing。
- 普通数据完整性、消息幂等、Subject 可见性、Execution 生命周期和 Worker claim/lease 正确性仍然需要保证。

## 6. Developer autonomy and change control

- 开发团队负责选择技术实现和实施顺序；技术参考文档不是必须逐字实现的代码规格。
- 在不改变用户可观察行为、领域权威边界和本文件验收结果的前提下，开发团队可自行简化实现，无需重新审批产品设计。
- 若实现需要改变 Goal/Subject/Output 语义、Subject 可见性、OwnerScope 授权、Goal-chat 生命周期或 AI-PM/CUT/Task 权威边界，须提交差异与影响，由 Owner 决定。
- 不以完成所有技术细节设计为开工条件；工程问题由开发团队在实现和测试过程中验证。
- 开发实现任务由开发团队/工程管理另行分派；DEV-TASK-115 不替代代码实现 Task。

## 7. Acceptance

本 Task 的文档交付验收：
- [x] 主交付文件覆盖用户旅程、交互要求、产品边界和 Alpha 非目标。
- [x] 主交付文件包含 HCI-01 至 HCI-24 用户可观察验收场景。
- [x] 主交付文件明确开发团队技术实现自由度和变更控制边界。
- [x] 相关设计、技术参考、Owner 决策和历史讨论可追溯。
- [ ] Owner 对开发交付包最终验收。

开发实现的验收按开发交付文件 §5 执行，由开发团队提供测试、可运行演示/截图、CI 和精确 commit 证据，再由 Owner 验收。

## 8. Execution log

- 2026-12-21：Owner 授权 DEV-TASK-115。
- 2026-12-21：完成 S0 语义收敛；Owner 明确排除权限并发/TOCTOU 控制。
- 2026-12-21：曾在 AI-PM 实现分支短暂创建 migration 0076 草案；Owner 随后明确本 Task 不需要 AI 代写代码，已将该 migration 文件和 ledger 条目从分支撤回。未执行数据库迁移；当前分支不作为实现交付。
- 2026-12-21：发布《开发交付要求与验收标准 V1.0》，DEV-TASK-115 调整为文档交付与开发交接任务。AI 侧后续工作限于完善需求、验收和决策文档。
- 2026-12-22：登记 Owner 提供的《Subject Context 与 Output 引用集成验收补遗 V0.1》并纳入交付包（交付物 2）；开发实现的验收证据要求相应收紧（集成验收须以 API、数据库记录及集成测试为证据，十场景 IA-01…IA-10；Figma 页面跳转不构成通过）。
- 2026-12-25（Goal-chat Alpha 后端栈合并入 ai-pm master，Owner「先合并，一次性验收」指令）：S1 线实现经 PR #81（merge commit `825e2f32`）→ #82（`4dd73646`）→ #83/DEV-TASK-119（`86b72450`）依序 --no-ff 合入 master；栈合成态测试契约漂移（#82 旧 digest 形状断言 vs #83 信封 v2）以 `58954890` 对齐（仅测试文件，Subject 隔离断言原样）；ci.yml 栈分支过滤项清理（`5be8ccd8`）。验证链：迁移 0076/0077/0078 应用通过（template1 重盖 78 迁移）、goal-chat 面 62/62、最终态 ai-pm 四包全量 **1584/1584 全绿**。
