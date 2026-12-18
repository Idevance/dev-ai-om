# Idevance 产品与系统架构基线 — AI-PM 迁移 V1

- 状态：**汇总迁移基线；来源决策保留其原始批准状态**
- 日期：2026-12-16
- 范围：AI-PM 产品结构、人类/Agent 协作、Task 规划/执行架构及跨系统职责边界。
- 来源仓库：`Idevance/ai-pm`
- 来源基线：`master@a439adda81641dc140eee01c7d8e6cc9c559676e`（2026-12-15T16:17:28Z；包含中央权威规则 AGENTS.md 对齐）
- 治理策略：[文档权威性与迁移策略](../governance/DOCUMENTATION-权威-与-迁移-策略.md)
- 相关中央记录：[执行边界：SEM、Runner、Harness 与 MCP](../cognition/执行-边界-SEM-运行器-执行框架-MCP.md)；[DEV-DECISION-008 — 多任务并行执行](../dev/decisions/DEV-决策-008-多-task-并行-执行.md)；[仓库/Task 工作区生命周期设计 V1](../designs/仓库-TASK-工作区-生命周期-设计-V1.md)

## 1. 迁移范围与来源

本文档从以下 AI-PM 来源文档中改写可复用的项目级架构内容。它不是盲目复制，也不声称已迁移这些文档中的全部细节。

| 来源文档 | 来源 Blob SHA | 原始状态/日期 | 迁移处理 |
|---|---|---|---|
| `result/架构/smark-pm-architecture-decisions/00-design-principles.md` | `722a01fe5fa50ca1f6b4f11116ace6595289f297` | 已确认基线，2026-11-20 | 在下文重写核心原则及 Product/Project 边界 |
| `result/架构/smark-pm-architecture-decisions/PA-06-agent-human-collaboration.md` | `96ff01c612ac07b11413cebd4fd9b9b0ba0b7545` | 已确认 PA-06-01…06，2026-11-20 | 重写人类/Agent 权限边界，并与 DR-C2 对账 |
| `result/架构/ai-pm-five-stage-business-architecture-v1.md` | `46548f8205aa6803423b5788566510c0dd625437` | 用户批准的 V1.0 基线，2026-11-08 | 重写 S01–S05 结构 |
| `result/架构/smark-pm-architecture-decisions/PA-07-task-execution-orchestration-cross-product-collaboration-v1.0.md` | `69058359e8fbadb0040cb1f4eae7114cf70f777a` | 正式架构基线，2026-11-20 | 概述核心 Task 编排、依赖和跨 Product 原则；详细章节仍待审查 |
| `result/架构/smark-pm-architecture-decisions/PA-07-agent-team-and-execution-runtime-v1.0.md` | `c5f67232465e464cec5c504231bed27ef63f97d6` | PA-07 运行时基线补充，2026-11-21 | 概述 AI-PM / 专业 Agent / Runner / Harness 的逻辑分离，并与中央执行边界对账 |
| `result/架构/ai-pm-architecture-principles.md` | `57e46b5f1a32b12ec6cc415fe4d2464e49b5319d` | V2 AI 主导架构原则；1,847 行 | 不整体迁移；历史/提案内容包含信任模型陈述，需要与当前 Owner 决策和当前代码对账 |
| `result/架构/ai-pm-hybrid-workspace-design.md` | `3c341a69ba9e873d3759771b823d1147dc3bc798` | 混合工作区设计；818 行 | 不整体迁移；与 UI 基线重叠，且包含较早的审批/运行时假设 |
| `result/架构/ai-pm-multi-repo-model-v1.md` | `f122dea8b91ec0e0957754eaaece7141eb8fa5e9` | 多仓库设计 | 详细资源/worktree 模型延后至中央工作区生命周期设计 |
| `result/架构/ai-pm-mcp-executor-positioning-v1.md` | `d08555d9e7f3eda528bd7786472179c94b923fd0` | Executor/MCP 定位设计 | 与中央仅 TaskId 执行边界冲突的部分已被取代；详细迁移因需完整审查而暂缓 |

上述来源 HEAD 是本次迁移审查所使用的仓库修订版本。Blob SHA 标识实际读取的精确文件。历史来源文件仍保留，不会删除。

## 2. Product 与协作定位

Idevance 旨在帮助紧密协作的小型软件团队，在共享上下文、明确职责边界和可追溯决策的基础上管理产品与工程工作。在简单且可审计的机制足以解决问题时，应避免引入繁重的组织流程。

核心原则：

- 尽可能共享上下文和可复用技术资产；避免维护相互竞争的权威信息副本。
- 将产品/业务意图与项目/工程执行上下文分离。
- 允许 AI 在明确授权范围内开展分析、规划、协调和执行。
- 业务目标、正式需求、重大权衡、受保护审批以及超出已授予权限的操作，仍由人类决策。
- 所有权威状态变更都必须经过所属领域受保护的 command/API 边界；UI 操作或模型响应本身不构成授权。
- 区分设计意图、实现事实、测试和验收证据。

## 3. Product 与 Project 边界

**Product** 是业务目标和产品演进边界。它拥有产品愿景、业务需求、业务规则、产品范围和产品级决策。

**Project** 是工程执行和共享技术资产边界。它拥有工程 Tasks、技术上下文、架构/设计信息、仓库关系和执行历史。

规则：

- 一个 Product 与一个 Project 之间可以存在多对多关联。
- Product–Project 关联表达语义上的协作/使用关系；它本身不是访问授权。
- 多个 Product 使用同一个 Project 时，不应因此将共享技术设计复制到每个 Product。
- Agent 执行始终绑定到明确授权的 Project 上下文。人类协作可见性遵循当前 Team/Tenant 访问基线，不能从 Product 成员身份推断。
- Product 业务权威和 Project 技术权威不得合并为一个不加区分的对象。

## 4. 人类与 AI 权限边界

当前规则是：**AI 在明确授权范围内自主工作；权限评估默认拒绝；受保护的正式操作必须经过人类审批。**

### 人类职责

人类保留以下事项的决定权：

- Product 目标、正式业务意图和重大范围变更。
- 正式 Requirement 审批，以及正式 Requirement Revision 确认。
- 正式 Knowledge 确认/发布，以及领域契约标记为受保护操作的正式 Decision 审批。
- 重大业务权衡、外部承诺、发布/签署、权限扩张、破坏性操作或其他不可逆高影响操作。
- 适用 Task/Delivery 契约要求人类验收时的最终验收。

### AI 职责

在已批准目标、约束和权限范围内，AI-PM 可以：

- 分析需求和项目上下文。
- 提出设计、ADR、计划、Tasks 和依赖关系。
- 组织专业 Agent 能力并协调工程工作。
- 执行已授权的技术工作、验证证据并提交结果。
- 维护进度，指出不确定性和风险，并提出需要人类决策的事项。

### 强制安全规则

- 有效权限是适用 Team、Project 和 Action 策略的交集；任何明确拒绝均优先。
- 没有明确策略决定时，结果为 DENY。
- 受保护操作的 `require_human_approval=true` 要求，不得通过 `auto_accept`、重试、恢复、替代 UI 或更低层策略绕过。
- AI Agent 不得批准自己的 Proposal，也不得将自己的草稿转为正式批准/发布对象。
- 将 AI 建议采纳为非正式 Draft，与正式审批/发布是不同操作。
- 执行授权不等于正式业务审批。
- UI 状态、提示词文本、模型置信度和 Harness 进程退出都不是授权证据。

本节已与 Owner 确认的 AI Collaboration Workspace DR-C2 记录对账（来源：`result/ui/ai-collab/smark-pm-aic-95-decision-record-v1.md`，Blob `9bec50f7d08398912b9f2373757d9b639682063f`）。对于暗示正式 Requirement 或受保护对象可以自动审批的早期宽泛表述，以本节为准。

## 5. 五阶段产品/工程生命周期

已批准的 AI-PM 业务架构由五个相互衔接的阶段组成：

| 阶段 | 名称 | 职责 | 主要输出 |
|---|---|---|---|
| S01 | Project 初始化 | 建立 Project 身份、目标、仓库连接、技术上下文和初始运行配置 | Project 基线、仓库上下文、ProjC 事实 |
| S02 | Requirement 工程 | 收集、分析、结构化、追踪并治理业务/功能/非功能需求 | 正式 Requirements 和已批准修订 |
| S03 | 分析、设计与技术决策 | 分析需求和代码，创建设计与 ADR，执行评审并建立实施基线 | 已批准 Design Revisions、ADR 和实施基线 |
| S04 | Task 管理与规划 | 分解已批准工作，将 Tasks 关联到需求/设计，管理依赖、优先级和交付标准 | 可执行 Task 计划和依赖图 |
| S05 | AI Agent 执行 | 分派外部工程 Agent、协调执行、收集测试/提交/证据、管理失败并开展评审 | 执行证据、交付提交和验收结果 |

这些阶段通过可追溯关系和明确的交接契约连接起来，并非五套独立系统。S04 负责规划和治理工作；S05 负责执行。MCP 是执行已授权业务操作的接口，不是执行运行时。

## 6. Task 编排原则

PA-07 基线确立一个逻辑上的 Project AI-PM 作为项目工作的协调者。按需调用专业 Agent 能力；它们不会创建第二套平台 Task/Run 生命周期，也不会取得 Project 的独立权威。

- Task 是持久的业务/工作身份；Run/Attempt 记录某次具体执行。
- Task 依赖关系必须明确且可确定性评估；已批准的 V1 依赖模型使用 AND 前置条件和 DAG，并拒绝环路。
- Run 失败不自动意味着 Task 失败。根据 Task 生命周期，失败的执行可以进入恢复、重试、重新规划或人工干预。
- Harness 不得悄悄改写 Task 已批准的目标、约束和验收标准。
- 跨 Product 工作必须保留每个 Product 的业务权威，同时在授权范围内允许共享 Project/技术资产。
- Orchestrator 执行已记录的依赖和准入门禁；它不会臆造业务意图，也不会批准正式业务变更。

本文不复制 PA-07 的详细实现模式、端点契约、事件载荷和测试矩阵；这些内容需要逐份来源迁移及代码证据核验。

## 7. 执行架构边界

跨系统执行边界的权威文档是[执行边界：SEM、Runner、Harness 与 MCP](../cognition/执行-边界-SEM-运行器-执行框架-MCP.md)。本节仅提供导航级摘要：

- **AI-PM** 拥有 Task 身份、Task/业务生命周期、正式审批、交付验收和业务完成状态。
- **SEM** 拥有基础设施执行协调、交付/发布协调、资源预留和基础设施生命周期事实。它不是业务 Task 权威。
- **Runner** 启动选定的 Harness，并监督本地进程/运行时事实。它不是主要 Task/Prompt 内容通道，也不会在引导启动后参与业务执行循环。
- **Harness** 执行工程工作，并通过 `idevance-mcp` 使用 TaskId 引导信息，自行获取 Task 内容和已授权上下文。
- **MCP** 是面向业务的认证接口，用于读取 Task/上下文以及提交进度/结果。TaskId 是选择器，不是授权；MCP 会独立认证并授权每项操作。

不得恢复那些将 Runner 描述为 Task 内容传递通道或业务编排路径的旧 PA-07/Executor 表述。

## 8. 工作区与同一 Computer 并发

工作区生命周期和并发由以下文档治理：

- [仓库/Task 工作区生命周期设计 V1](../designs/仓库-TASK-工作区-生命周期-设计-V1.md)
- [DEV-DECISION-008](../dev/decisions/DEV-决策-008-多-task-并行-执行.md)
- AI-PM 的 ADR-SEM-26 Owner 再确认（来源 Blob `20aaed6eef687c85f33bf7abfbaeaf829afdbdbb`，位于 `result/架构/server-execution-management/adr-sem-26-owner-reaffirmation-multi-run-2026-12-16.md`）

当前 Owner 方向取代了旧的每台 Computer 仅允许一个活动执行槽位的约束：

- 同一台 Computer 上可以并发运行多个相互独立的 Task/Run 执行。
- 每个 Run Attempt 都有自己的 Workspace、按仓库隔离的 Git Worktree 和分支、Harness Session、进程身份及持久执行日志。
- 任意两个活动执行都不得共享可写 Workspace 或 Worktree。
- SEM 在分派前执行资源感知准入和原子预留。过期/未知遥测只会阻止新的准入，不会终止正在进行的工作。
- 每个 Task 默认仍只允许一个活动执行实例。
- 生产启用前必须校准资源配置默认值、阈值、公平性和预留对账规则。本文档不会臆造任何数值阈值。

## 9. 设计与实现状态

本文档迁移的是已批准的架构方向，不是实现报告。

- 五阶段业务架构、PA-06 和 PA-07 来源文档的批准状态以 §1 所列为准。
- 跨系统执行边界和 D2 并发方向由上文链接的中央文档治理。
- AI-PM 代码、迁移、测试、CI 和运行时证据仍以实现仓库为权威；作出实现声明前必须检查精确提交。
- 历史 V2 架构原则、混合工作区设计、多仓库设计、Executor 定位和详细 PA-07 实现规格，在逐项审查前仍保留在迁移登记册中。不得假设本文档已完整迁移这些内容。

## 10. 迁移处置

本文档是来源架构文档系列的**部分迁移**，只汇总上述项目级规则。它不会悄悄取代来源 PA-07 文档的所有章节或任何历史设计。详细协议、数据库、API、UI 和实现契约仍是独立的迁移事项。

## 14. Cognition Update Task（CUT）— AI-PM 职责边界

[CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) 是 AI-PM 认知更新工作项的规范跨领域契约。

### 14.1 AI-PM 拥有工作项生命周期，不拥有认知事实

AI-PM 根据对话、Task 执行/完成/验收、人类干预、工程发现和重要技术/环境变化创建并维护 CUT 候选。LLM 协助拟定和审查候选内容，包括用户编辑。每个 CUT 都必须由用户单独确认；LLM 不得代替用户确认。

已确认的 CUT 会被冻结且不可变。它是一次性工作项，不是可变知识对象。后续修正或新理解必须创建新的 CUT；已消费的 CUT 不得重新打开或修改。Requirement 确认与 CUT 确认是两项独立决策。Requirement 关联是可选的，不会使 CUT 成为 Requirement 的子项。

AI-PM 拥有 CUT 身份/内容、来源信息、确认记录、冻结载荷/摘要、分派跟踪和各服务请求关联。AI-PM **不拥有** KB、PC 或 ProjC 事实的真实性或维护权。

### 14.2 向三个权威领域扇出分派

每个经用户确认的 CUT 都会分派给 KB、PC 和 ProjC。AI-PM 和 LLM 不预先选择目标服务，也不判断领域价值。每个服务独立判断候选是否属于自身领域，以及应接受还是丢弃。

每个服务生成自己的 request UUID。AI-PM 将同一份冻结 CUT 载荷提交给各服务，记录每个独立请求，并跟踪服务生成的 UUID。持久化提交 ACK 表示服务已保存请求并承担处理责任，不表示 CUT 已被接受。使用相同 UUID 和相同内容重复提交是幂等的；相同 UUID 下内容发生变化则必须拒绝。

AI-PM 独立跟踪每个服务的状态：`reserved`、`submitted`，然后进入一个终态（`accepted`、`discarded` 或 `failed`）。不存在全局 CUT 接受状态、`processing` 状态、部分接受结果、跨服务事务或回滚。处理时间较长不代表失败。

### 14.3 领域自行持久化并发送回调

KB、PC 和 ProjC 是相互独立的权威领域。每个领域拥有自己的 Markdown/Git 事实，并自行执行处理、治理、提交和恢复。只有当所属服务完成 Markdown 更新、提交到权威 Git、记录 commit SHA/更新定位信息，并持久化最终结果后，才允许发送 `accepted` 回调。服务只能在上述持久化完成后发送回调。回调重试必须使用相同 UUID 和相同结果；AI-PM 以幂等方式处理重复回调。

`discarded` 是正常完成的领域决策，不需要 Git 提交。只有当服务确定无法完成请求时，`failed` 才是终态；临时故障和重启由服务自行恢复。一个服务的结果不会改变或回滚其他服务的结果。

CUT 确认不会绕过各领域现有的人类审批/发布规则。CUT 协议不会授予 AI/Service 主体执行受保护人类决策的权限。

### 14.4 服务主动请求后续 Tasks

消费 CUT 时，认知服务可以针对独立问题向 AI-PM 请求创建 Task。这不会决定或改变 CUT 结果。服务提供稳定的来源请求 ID；AI-PM 按 `source + source_request_id` 去重，对相同重试返回同一个 Task ID。

每个认知服务维护自己的 `todo.md`，记录 AI-PM Task ID、适用时的来源 CUT ID、原因和完成跟踪。该文件是服务自有工作清单，不是 Task 权威来源或镜像。AI-PM 仍是 Task 身份和生命周期的权威来源。响应丢失时，通过重复同一个幂等请求恢复；`todo.md` 丢失时可以重建，且不得创建重复 Tasks。

### 14.5 状态与实施边界

CUT 协议是 Proposed 设计基线，包含 Owner 已确认的行为决策。它并不证明预留/提交/回调 API、持久化 inbox/outbox 投递、服务生成 UUID 处理、Task 创建幂等性或 Git 规范内容迁移已经实现。现有领域实现/存储偏差仍是明确的迁移依赖。本次文档更新不授权任何运行时实施。
