# Orca 与 Idevance：Agent 编排、执行边界及可借鉴能力对照研究

- 状态：**Research / Proposed；非架构决策，未授权实现**
- 研究日期：2026-12-11
- 研究对象：[stablyai/orca](https://github.com/stablyai/orca)
- Orca 初始文档检查基线：`main @ c193cc0d271dc0fadc680e5f1fd5ffe8a7fac1ea`；2026-12-11 补充源码复核：`main @ c06459a8ae01ad0ef85b946c869cf5449a882263`
- Idevance 检查基线：
  - `dev-ai-om/main @ a61cd7aceba0ad58d06b6fd758fd74480d686bfc`
  - `ai-pm/master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d`
  - `sem/main @ 73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`
  - `linux-runner/main @ 59380b34a1fdeb2d187099718250fb8d8927a37e`
  - `window-runner/main @ 1203a07472177485f56e3d086225e2fc8f06b460`
  - `artifact-service/main @ c83aa1c99b35cfb5490125ad7a2e18524fee8b1c`
- 方法：检查 Orca README、编排 CLI、Worktree、Bot Security、Diff Review 文档；检查 Idevance cognition 基线、执行边界文档及 SEM / Runner / Artifact 仓库默认分支说明。本文是文档与架构边界对照，不是代码级安全审计或性能测试。

## 1. 结论摘要

**Orca 与 Idevance 高度相关，值得作为 Agent 执行体验和多 Agent 协作机制的参考；但不适合作为 Idevance 的核心编排/执行底座直接替换现有组件。**

两者解决的问题相邻，但系统责任不同：

- **Orca：** 面向开发者的 Agent IDE / Agent orchestration 产品，重点是让一个或多个 Coding Agent 在本地、远程机器和隔离 Git Worktree 中持续工作，并让人类随时接手、检查和反馈。
- **Idevance：** 面向项目研发过程的 AI-PM 与执行基础设施，重点是项目目标、知识、需求、任务、授权、执行调度、交付证据、评审和人工验收。Coding Agent / Harness 是受控的执行者，而不是项目业务状态的拥有者。

因此，Orca 最值得研究的是 **Worker 编排、隔离工作目录、执行可观察性、人工反馈闭环**；最不应该照搬的是 **把开发者的个人 Agent 权限直接当成平台执行授权，以及让 IDE/Agent 编排器拥有项目业务状态**。

本研究不建议引入 Orca 作为运行时依赖，不建议替换 SEM、Runner 或 AI-PM，也不建议现在开始代码集成。

## 2. Orca 实际能力（检查基线）

### 2.1 Agent 与 Worker 编排

Orca 的编排文档描述了一套结构化模型：

| 概念 | Orca 职责 |
|---|---|
| Run | 编排命名空间和 Coordinator 收件箱；本身不负责 Worker 调度或放置 |
| Task | 有说明、依赖关系和状态的工作项 |
| Dispatch | 某个 Task 在某个终端上的一次执行尝试 |
| Worker | 被监督的 Agent 执行单元，可以继续启动 Helper Worker |
| Message | status、dispatch、worker_done、escalation、question、heartbeat 等消息 |
| Decision Gate | 由 Coordinator 管理、未解决前会阻塞 Task 的问题 |

文档给出的推荐 CLI 流程是创建 Run、创建 Task、启动 Worker、接收 Worker 完成/升级消息、检查或恢复 Dispatch。Worker 完成消息需要带 Task ID 和 Dispatch ID，完成事实与当前 Dispatch 上下文关联。Orca 还支持 Worker 重试、停止、释放、保持打开以及嵌套 Worker；文档默认嵌套深度为 4。

**成熟度提醒：** Orca 的 orchestration CLI 文档仍明确标记为 Experimental，需要在设置中启用；文档也说明旧的 `orchestration run` 命令已退役且不再产生效果。不能只凭产品演示就把这套编排能力视为稳定、无条件可用的底层协议。

### 2.2 Worktree 与并行隔离

Orca 是 Worktree-native：

- 每个 Worktree 有独立目录、分支、文件和 Agent 终端。
- 一项工作可从默认基线、其他分支或指定 Commit 创建。
- Worktree 内的 Agent、编辑器、浏览器和终端围绕同一工作上下文组织。
- 其典型生命周期是 Create → Work → Review → Ship → Archive/Delete。
- 提供共享目录、忽略文件复制、后台创建、远程主机和 SSH Worktree 等配套能力。

这使多个 Agent 可以同时修改同一个仓库而不直接踩踏同一个工作目录。它不仅是“多开几个终端”，而是把隔离目录、分支、Agent 会话和 Review 对象作为一等工作单元。

### 2.3 人工反馈与交付闭环

Orca 提供两种值得注意的闭环：

1. **Worker / Coordinator 消息闭环：** Worker 可以提交完成、失败、提问或权限升级消息，Coordinator 据此继续分配、处理或等待人工。
2. **Annotate AI Diff：** 人类可以在 Diff 的具体行或行范围上添加评论，Orca 将评论批量发回 Agent；修改后评论仍锚定到相应代码行，便于复查和 Resolve。

它还把 GitHub / Linear 等任务入口、PR 浏览、Diff Review、提交、推送和 CI 等信息放在同一个开发者操作面中。

### 2.4 远程执行与 Bots

Orca 支持在本机、配对服务器、SSH 主机或 Worktree 专属云 VM 上运行 Agent；Bots 可从 Orca Chat、Slack、GitHub、Linear、Webhook 或计划任务触发。

这是一种开发者工作流产品能力，不等于通用的项目执行控制面。Orca Bot Security 文档明确描述了个人账号/Agent 登录态的使用方式、云端中转内容的保留、Bot 的可访问范围和权限模式。文档还指出 Bot 默认 Chat Permission 是 Full access，除非用户改为 Ask for approval 或其他模式；被允许询问 Bot 的其他人，可能通过 Bot 使用拥有者的访问权限。

需要精确区分：上述 Full access 默认值是 Orca **Bots** 文档中描述的 Bot 默认设置，不应泛化为所有 Orca Worker / Agent 会话的统一默认值。

## 3. Idevance 现有责任边界

本节描述的是已检查文档中的架构目标/边界，不代表每一项都已完成生产部署。

| Idevance 组件 | 已定义的责任 | 不应接管的责任 |
|---|---|---|
| AI-PM | Project、Goal、Requirement、Task、Run/业务执行状态、上下文、授权、业务结果、评审和人工验收 | 本机 Harness 进程启动和 OS 级进程监督 |
| SEM | Runner 注册/连接与路由、执行消息投递、基础设施容量/资源预留、执行基础设施生命周期和清理协调 | 解释 Prompt 的业务含义、决定 Task 是否成功或完成 |
| Runner Supervisor | 本机 Agent Profile/能力、工作目录准备、Harness 启动/停止、进程隔离、进程观察、主机资源遥测 | 跨 Computer 调度、Task/Run 状态和业务审批 |
| Harness / CLI Agent | 执行被授权的工作；通过 AI-PM MCP 获取任务上下文、提交进度和业务结果 | 自行成为项目任务状态或审批的权威 |
| MCP | Harness 与 AI-PM 之间的任务/上下文读取和业务操作接口；按 AI-PM 授权执行 | 充当执行运行时、启动 Harness 或监督 OS 进程 |
| Artifact Service | Artifact、不可变 Version、Reference、Generation Job 等工程制品元数据与版本化服务 | 充当 Agent 的活动工作目录或 Git Worktree 管理器 |

### 3.1 当前已定义的执行链

Idevance 当前架构方向是：

```text
AI-PM
  └─ 创建 Task / Run，形成上下文与授权
       ↓
SEM
  └─ 管理 Runner、路由执行消息和基础设施生命周期
       ↓
Runner Supervisor
  └─ 准备隔离工作目录，启动/监督 Harness
       ↓
Harness / CLI Agent
  └─ 通过 AI-PM MCP 获取 Task/context
     并提交进度、结果及授权范围内的业务操作
       ↓
AI-PM
  └─ 验证并持久化业务状态，执行评审与人工验收
       ↓
SEM / Runner
  └─ 按 AI-PM 指令完成进程清理和资源释放
```

核心原则是：**MCP 是 Harness 与 AI-PM 的通信/业务操作接口，不是执行运行时；SEM 管理 Runner；Runner 启动和监督 Harness。** SEM 处理不透明的执行消息和基础设施事实，不应通过解析 Prompt 推断业务状态。

### 3.2 与 Orca 对比时必须保留的约束

- AI-PM 是项目业务状态的唯一权威；Worker 完成消息、进程退出码、SEM 投递成功或资源释放，都不能单独证明 Task 已完成。
- Harness 的身份和权限应来自每次执行的显式授权，不应直接借用某位开发者的交互式登录态。
- Agent 的项目访问范围必须绑定到明确 Project / Execution 授权；不能因为某个人能访问一个 Team 的所有项目，就自动把同样范围授予 Agent。
- 当前 Linux Runner V1 架构文档定义每台 Computer 一个 Runner Supervisor，且同一台 Computer 同时最多一个 Harness 执行槽位；前一个进程状态不确定时不得启动第二个 Harness。
- Artifact 的不可变版本与 Agent 的临时工作目录是两种不同对象，不应合并成一个概念。

## 4. 对照矩阵

| 能力维度 | Orca | Idevance 当前边界/方向 | 研究判断 |
|---|---|---|---|
| 项目目标与业务语义 | 以用户交给 Agent 的开发任务为中心 | AI-PM 管理 Goal、Requirement、Task、知识和业务生命周期 | Idevance 保持自身业务权威，不向 Orca 迁移 |
| 多 Agent 协作 | Coordinator、Task、Dispatch、Worker、Helper Worker | AI-PM 负责任务拆解/协作；SEM/Runner 负责实际执行基础设施 | Orca 的 Worker 生命周期值得借鉴，不能直接替换 AI-PM Task/Run |
| 并行隔离 | 每个 Worker 可用独立 Git Worktree | Runner 目标架构要求每次执行有独立工作目录；当前 Linux V1 每台 Computer 单槽位 | 高价值参考，但同机并发能力与当前 Runner V1 不兼容 |
| 执行位置 | 本机、SSH、配对服务器、云 VM | SEM 选择 Runner；Runner 在目标 Computer 启动 Harness | 责任边界相似，Idevance 仍应由 SEM 决定执行位置 |
| Agent 类型 | 任意受支持 CLI Agent | Runner 的 Agent Profile / provider adapter 负责选择和启动 Harness | 可借鉴 Profile/能力抽象；不必采用 Orca 内部 Agent 模型 |
| 人工介入 | Decision Gate、权限升级、Needs you | AI-PM 的 HIR/Barrier/授权与人工审批 | 应以 AI-PM 权限/审批为准，不复制 Orca 的个人权限模型 |
| 代码 Review | 行级 Diff 评论批量回传 Agent | AI-PM 管理 Delivery、Review、Acceptance；Artifact 管理版本化制品 | 行级反馈可作为 Review UX 参考，需锚定精确 Commit / Diff |
| Git / PR / CI | IDE 内整合 GitHub、Linear、PR 和 CI | AI-PM 集成项目/仓库/交付；Git 是代码事实来源 | 可借鉴开发者交互流程，不将 Orca PR 状态当作 AI-PM 业务状态 |
| 定时与外部入口 | Slack / GitHub / Linear / Webhook / Schedule | AI-PM 可定义项目触发和任务流程 | 远期产品体验参考，不是当前执行内核缺口 |
| 权限模型 | Bot 可使用所有者 Agent 登录态；Bot 默认权限较宽，依赖连接器和用户设置 | 每次执行显式授权、默认拒绝、项目绑定、人工硬门槛 | 不能照搬；安全模型存在根本差异 |
| 持久化权威 | Orca Runtime / 本地 Bot 存储 / Git / 连接器 | AI-PM 业务记录；SEM 执行基础设施记录；Runner 本机进程事实；Git 代码事实 | 保持多种事实来源，禁止让 Orca 成为第二套业务事实库 |

## 5. 最值得借鉴的设计

### P1：Execution Workspace / Git Worktree 生命周期

建议将 Orca 的 Worktree-native 思路作为 Runner 后续设计输入，重点研究：

- 一个 Execution Attempt 对应一个明确、可追踪的工作目录和 Git 工作分支。
- 工作目录创建时记录 Base Commit、目标 Repository、分支、工作目录标识和创建结果。
- 交付时记录 Head Commit、变更文件、Diff/测试证据和交付引用。
- 重试、取消、失败恢复和清理都有显式生命周期；工作目录清理不能与业务 Task 完成混为一谈。
- 共享依赖缓存与工作目录隔离分离；不能因加速而共享可变源代码目录或秘密文件。
- Worktree 清理失败应保留可观察状态并支持恢复，不能把“删除命令已发出”当成清理完成。

**边界：** 这是一项设计研究建议，不意味着 Runner V1 现在就应支持同一 Computer 多 Harness 并发。当前单槽位约束继续有效，除非另有正式架构决策。

### P1：Worker / Dispatch 生命周期与反馈协议

建议研究 Orca 的 Dispatch 作为“一次执行尝试”的可读模型，但将其映射到 Idevance 已有 Task / Run / Delivery 体系，而不是再造一套平行业务对象。

可研究的字段/事件包括：

- Worker/Execution Attempt 与 Task、Run 的关联。
- Dispatch / Attempt ID、执行环境、Harness Profile、Base Commit。
- accepted / started / running / waiting-for-human / submitted / failed / cancelled / cleanup-pending 等执行观察。
- Worker progress、question、escalation、completion submission 等结构化消息。
- 重试与 successor attempt 的显式关系；失败执行不覆盖历史事实。
- 进程生命周期、结果提交、业务验收、资源释放分别记录。

这些字段是研究清单，不是已批准的 Idevance 状态枚举或数据库模型。

### P2：行级 Diff Review 反馈

Orca 的 Annotate AI Diff 有很强的实用价值。建议 AI-PM 后续评审体验研究“选中 Diff 行范围 → 批量形成结构化 Review Notes → 指派给原执行 Harness/后续执行 Attempt → 修订后重新验证”的闭环。

需要补充 Idevance 自身的证据约束：

- 每条评论必须绑定 Repository、Base Commit、Head Commit、文件路径和 Diff 行范围/稳定锚点。
- 当 Head Commit 改变、Diff 行无法映射或文件被重命名时，必须显示锚点失效/重定位结果，不能静默错绑。
- Review Notes 是人工反馈证据，不自动变更 Requirement、Task 状态或最终 Acceptance。
- 一次批量反馈应保留 Reviewer、时间、目标 Attempt 和处理结果。

### P2：Runner 的 CLI Agent Profile 与 Workspace 体验

Orca 对多种 CLI Agent 的适配和 Profile 选择体验值得作为 Runner 产品参考；Idevance 已有 Runner Agent Profile 方向，不需要再引入 Orca 作为第二个 Agent Manager。

可研究：
- 能力声明、版本/健康检查和输入模式。
- 指定 Profile 失败时明确拒绝，不静默切换到另一个 Agent。
- 工作目录、环境变量 allowlist、凭证引用和启动参数模板。
- 用户可见的启动/运行/退出/异常/清理状态。

### P3：Bot、移动端、Schedule 与外部消息入口

这些能力可作为未来项目协作体验参考，但不是当前 Idevance 执行内核的优先缺口。特别是 Bot 的个人账号权限继承、外部消息触发和默认 Full access 模式，与 Idevance 显式授权、默认拒绝和人工硬门槛方向不一致。

## 6. 不建议照搬或直接集成的部分

1. **不让 Orca 成为 AI-PM 的 Worker Scheduler。** 这会重复 SEM 的 Runner 选择、资源预留、执行生命周期和 AI-PM 的 Task/Run 业务权威。
2. **不让 Orca 的 Run / Task 成为 Idevance 的第二套业务对象。** Orca Run/Task/Dispatch 可作为设计参考或外部工具内部状态；Idevance 的 Task/Run/Delivery 状态必须由 AI-PM 持有。
3. **不把 Orca Bot 的个人授权模型当作 Idevance 执行身份。** 不允许“某个人可以访问，所以 Agent 自动可以访问”。
4. **不把 Orca 的 Worker completion 当作业务完成。** Worker 只能提交候选结果/证据；AI-PM 验证、评审和人工验收仍是独立阶段。
5. **不直接将 Orca CLI 嵌入 Runner。** Orca 是带桌面 Runtime、工作区、终端、连接器和远程服务的产品，不只是一个可替换的 CLI Harness。把它塞进 Runner 会造成进程监督、工作目录、Agent 会话和远程执行的双重所有权。
6. **不在当前阶段复制 Orca 的 Bot / Cloud Connector / Mobile 全套产品。** 这会扩大范围，且不能解决 AI-PM 的业务治理与执行边界问题。

## 7. 当前需要显式处理的文档一致性问题

本次检查发现 Idevance 文档之间有一处执行边界表述需要后续统一：

- [SEM Authority Boundary and Execution Message Model](https://github.com/Idevance/sem/blob/73e643695c7c54bb7bb6a6e1db2398b4c4fa360b/docs/architecture/SEM-AUTHORITY-BOUNDARY-AND-EXECUTION-MESSAGE-MODEL.md) 将 AI-PM 定义为业务状态、业务结果验证和 Task 完成的唯一权威；Harness 通过 AI-PM MCP 获取上下文并执行授权业务操作。
- [dev-ai-om 的 Execution Boundary 文档](https://github.com/Idevance/dev-ai-om/blob/a61cd7aceba0ad58d06b6fd758fd74480d686bfc/docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md) 仍有“MCP 决定是否接受 Harness 结果提交”的表述，容易把 MCP 接口层描述成独立业务裁决者。

两者在“接口接受提交”与“业务验证/完成由 AI-PM 决定”的语义上需要明确区分。**本研究不擅自修改既有架构文件，也不在这里代替 Owner 作出裁决。** 后续应先统一这两个文档的术语：MCP 承载经过授权的请求与结果提交；AI-PM 的业务应用/交付流程负责验证、持久化、评审和业务验收。具体是否存在独立的 MCP 层提交契约校验，应在统一后的正式合同中描述，不应被误读为 MCP 拥有 Task 完成权。

此外，Linux Runner V1 的单 Computer 单执行槽位与 Orca 的多 Worktree Worker 并行模型存在能力差异。若未来希望一台 Computer 同时运行多个 Harness，必须单独评估进程隔离、资源准入、身份/凭证隔离、崩溃恢复和容量遥测，不能仅因 Orca 支持就推定 Idevance 已允许。

## 8. 建议后续路线

| 顺序 | 工作 | 目标 | 是否需要 Owner 决策 |
|---|---|---|---|
| 1 | 统一 SEM / dev-ai-om 执行边界文档 | 消除 MCP 提交契约与 AI-PM 业务裁决的歧义 | **需要**，涉及正式架构语义 |
| 2 | 建立 Execution Workspace / Worktree 设计对照 | 定义目录隔离、Commit 证据、重试和清理生命周期 | 形成提案后需要 |
| 3 | 对照现有 Task / Run / Delivery，整理 Worker Attempt 事件模型 | 避免新增平行对象，明确执行观察和业务状态边界 | 形成提案后需要 |
| 4 | 研究 Diff Review Notes 数据/交互契约 | 为 AI-PM 评审闭环提供精确代码反馈 | UI/数据方案确认时需要 |
| 5 | 再决定是否做 Orca 外部工具适配实验 | 仅验证可互操作性，不把 Orca 作为生产执行控制面 | 需要明确实验范围 |

## 9. 最终判断

**Orca 是值得持续跟踪的 Agent IDE / 编排产品，不是 Idevance 应该变成的架构。**

Idevance 应吸收 Orca 在执行体验上的成熟思路：隔离工作目录、Worker 可观察生命周期、结构化人工介入、行级 Diff 反馈、远程执行体验。与此同时，Idevance 必须保留自身的关键差异：项目知识和任务权威在 AI-PM，执行基础设施由 SEM 管理，Runner 监督 Harness，Harness 通过 MCP 使用显式授权，业务完成与人工验收由 AI-PM 决定。

在这条边界没有变化的前提下，**不引入 Orca 作为核心依赖；把 Orca 当作持续的产品/架构参考即可。**

## 10. 参考资料

### Orca（固定检查版本）

- [Orca repository](https://github.com/stablyai/orca/tree/c193cc0d271dc0fadc680e5f1fd5ffe8a7fac1ea)
- [Orchestration CLI](https://github.com/stablyai/orca/blob/c193cc0d271dc0fadc680e5f1fd5ffe8a7fac1ea/docs/site/content/docs/cli/orchestration.mdx)
- [Worktrees](https://github.com/stablyai/orca/blob/c193cc0d271dc0fadc680e5f1fd5ffe8a7fac1ea/docs/site/content/docs/model/worktrees.mdx)
- [Bot Security](https://github.com/stablyai/orca/blob/c193cc0d271dc0fadc680e5f1fd5ffe8a7fac1ea/docs/site/content/docs/bots/security.mdx)
- [Annotate AI Diff](https://github.com/stablyai/orca/blob/c193cc0d271dc0fadc680e5f1fd5ffe8a7fac1ea/docs/site/content/docs/review/annotate-ai-diff.mdx)
- [Bots Quickstart](https://github.com/stablyai/orca/blob/c193cc0d271dc0fadc680e5f1fd5ffe8a7fac1ea/docs/site/content/docs/bots/index.mdx)

### Idevance

- [dev-ai-om AGENTS.md](https://github.com/Idevance/dev-ai-om/blob/a61cd7aceba0ad58d06b6fd758fd74480d686bfc/AGENTS.md)
- [Cognition Loading Policy](https://github.com/Idevance/dev-ai-om/blob/a61cd7aceba0ad58d06b6fd758fd74480d686bfc/docs/cognition/loading-policy.md)
- [KB](https://github.com/Idevance/dev-ai-om/blob/a61cd7aceba0ad58d06b6fd758fd74480d686bfc/docs/cognition/kb.md)
- [Product Cognition](https://github.com/Idevance/dev-ai-om/blob/a61cd7aceba0ad58d06b6fd758fd74480d686bfc/docs/cognition/product-cognition.md)
- [Project Cognition](https://github.com/Idevance/dev-ai-om/blob/a61cd7aceba0ad58d06b6fd758fd74480d686bfc/docs/cognition/project-cognition.md)
- [Execution Boundary: SEM / Runner / Harness / MCP](https://github.com/Idevance/dev-ai-om/blob/a61cd7aceba0ad58d06b6fd758fd74480d686bfc/docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md)
- [SEM Authority Boundary and Execution Message Model](https://github.com/Idevance/sem/blob/73e643695c7c54bb7bb6a6e1db2398b4c4fa360b/docs/architecture/SEM-AUTHORITY-BOUNDARY-AND-EXECUTION-MESSAGE-MODEL.md)
- [Linux Runner CLI Agent Execution Architecture](https://github.com/Idevance/linux-runner/blob/59380b34a1fdeb2d187099718250fb8d8927a37e/docs/architecture/CLI-AGENT-EXECUTION.md)
- [Artifact Service README](https://github.com/Idevance/artifact-service/blob/c83aa1c99b35cfb5490125ad7a2e18524fee8b1c/README.md)


## 11. 2026-12-11 补充：Coordinator / Worker 与 Worktree 的源码级复核

- 补充复核时间：2026-12-11
- Orca 当前复核基线：`main @ c06459a8ae01ad0ef85b946c869cf5449a882263`
- Idevance 基线：`dev-ai-om/main @ fe8d96082a236ccaa4b160575be89e4d560e061c`；`sem/main @ 73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`；`ai-pm/master @ 1e85c77d75cf145838f1068f3c1850fe07261f3d`；Linux / Windows Runner 分别为 `59380b34` / `1203a074`。
- 本节新增源码检查，不是性能测试、渗透测试或独立安全审计。

### 11.1 Coordinator / Worker：实际结构与控制方式

Orca 当前编排不是简单的“主 Agent 把 prompt 分发给多个终端”，而是有持久化的协调对象与一次次执行尝试：

| 对象 | 源码/文档中可验证的语义 | 对 Idevance 的映射限制 |
|---|---|---|
| Run | 编排命名空间与 Coordinator Inbox；本身不负责 worker 放置或调度 | 不等同 AI-PM 的业务 Run |
| Task | 有依赖关系、状态和 spec 的 DAG 节点 | 不等同 Idevance Task；Idevance Task 是业务工作契约 |
| Dispatch | 某个 Task 在某个 Agent terminal 上的一次执行尝试；是 worker completion 的上下文权威 | 可作为理解 Execution Attempt 的参考，不应新增平行业务对象 |
| Worker | 被监督的外部 Agent 执行单元；可启动 helper worker | 对应外部 Harness / Agent Instance，不是 SEM 内部 Agent |
| Message / Gate | status、dispatch、worker_done、question、escalation、heartbeat 等消息；Decision Gate 可阻塞 Task | 业务审批与权限仍必须由 AI-PM 决定 |

已核验的工作流要点：

1. Coordinator 创建 Run 和 Task，再通过 `worker-start` 将一个 Task 派发给选定 Agent / terminal；可复用当前 worktree，也可新建 child worktree。
2. Orca 明确把 Run 定义为 namespace + inbox，而不是 scheduler；执行放置由显式的 worker-start 参数、项目/主机 setup 和当前运行环境决定。
3. Worker 启动后，Coordinator 通过消息唤醒继续处理；Worker 可通过 `ask` 提问，通过 `worker_done` 汇报结束。完成消息必须绑定 Task ID + Dispatch ID，避免旧 Dispatch 或重试误完成当前任务。
4. Worker 可创建 helper workers；默认嵌套深度为 4，停止父 Worker 会停止其 helpers。这是 Orca 的编排能力，不是 SEM 应当实现的专业任务规划器。
5. Orca 将“Worker 工作已结束”与“Worker 进程已销毁”分开：`worker_done` 结算 Dispatch/Task；`worker-release` 执行后续资源清理。若进程退出不可确认，状态可能是 lost / stop_unknown；不能因超时、静默或连接丢失推断进程已退出。
6. Worker 失败、重试、follow-up 和 helper dispatch 都有 Dispatch 关联与上下文；对同一个仍被活动 Dispatch 占用的 terminal，Orca 会拒绝第二个 worker-start，而不是让两个 Worker 抢占同一终端。
7. Orchestration CLI 文档仍将该功能标记为 Experimental，且旧的 `orchestration run` / `coordinator-start` 命令已退役。功能丰富不等于其协议已经稳定到适合直接作为 Idevance 依赖。

**对 Idevance 的含义：** 可以借鉴“执行尝试必须有稳定 ID、消息必须绑定当前尝试、Worker completion 与进程销毁分开、丢失/不确定状态不自动重试”的机制；但 Task DAG、决策门、业务授权、业务 Run 状态和结果接受仍属于 AI-PM。SEM 只负责把 AI-PM 已授权的执行消息送达合格 Runner，并协调基础设施生命周期；Runner 才在本机启动和监督 Harness。

### 11.2 Worktree：并行隔离背后的关键机制

Orca 的 Worktree-native 设计不只是每个 Agent 使用不同分支。文档和源码共同显示：

- 每个 Worktree 是真实的 Git worktree，具有独立目录、分支、文件和 Agent terminal；可从 base ref、其他本地/远端分支或指定 commit 建立。
- Worktree 创建可以后台运行；创建进度与初始 Agent terminal 状态可见，失败后可重试，不要求用户等待创建完成才继续操作其他 worktree。
- 同一仓库的并发创建有路径 claim，避免两个创建操作同时判断某路径空闲后又创建到同一位置；项目级创建期间也会阻止项目移除造成“孤儿 Worktree”。
- Worktree 路径不仅检查文件系统是否存在，还检查仍在清理中的删除记录和已归档 checkout 的保留路径，避免 Git 目录已移除但产品元数据仍拥有该路径时发生复用冲突。
- 创建请求支持幂等键与参数指纹；同一 mutation ID 的相同请求复用原结果，参数不同则拒绝。源码当前定义 20 分钟结果 TTL 与至少 60 秒的不可淘汰保留窗口。
- Worktree 身份同时考虑 repo、host、path、instance 等信息；仅用本机路径或 Repo ID 不足以唯一表示远程多主机工作区。
- 删除失败时 Worktree 仍留在列表中以便重试；可能含未合并提交的本地分支可被保留供用户 Review，而不是无条件删除。

这些机制对 Idevance 最有价值的不是 Orca 的 UI，而是**创建/删除/重试期间的资源身份、并发互斥、幂等和恢复语义**。

### 11.3 Shared Paths：性能优化与凭据边界

Orca 提供三种不同机制：

1. 用户配置的 Worktree Shared Paths：从主 checkout 物化到各 Worktree，macOS 可用 APFS clone-copy，否则可能使用 symlink。
2. `orca.yaml` 的 `worktree.sharedDirectories`：仅允许存在且被 Git ignore 的目录，按链接方式共享，适合可重建的依赖目录与缓存。
3. `.worktreeinclude`：把 Git ignored 文件/目录复制到每个 Worktree，示例包括 `.env` 和本地编辑器设置。

对 Idevance 的借鉴必须加一道边界：依赖缓存可按明确规则共享；可变源代码必须隔离；**秘密和凭据不能因为“被 Git ignore”就自动复制进每个执行目录**。Idevance 应优先使用 Runner 的凭据注入 / 授权 broker / 进程环境白名单，不把长期秘密写入 Worktree。任何缓存共享都应明确可写性、污染影响、清理和跨 Attempt 可见性。

### 11.4 与 SEM 2.0 的精确关系

SEM 当前 `plan.md` 的 2.0 Roadmap 已列入 WSS 持久双向连接评估；README / 架构文档同时明确 SEM 管理 Runner 控制面和基础设施执行消息，不解释业务 Prompt，也不拥有 Task / Run / Delivery 的业务状态。

因此，本次研究**不建议把 Coordinator / Task DAG / Helper Worker 作为 SEM 2.0 的新职责**。更合适的职责分配是：

| 关注点 | 建议归属 | Orca 借鉴点 |
|---|---|---|
| Goal、Task DAG、依赖、拆解、决策门、人工审批 | AI-PM | Task DAG、question / gate 的可视化表达；不复制其业务状态 |
| Runner 选择、容量准入、执行消息投递、基础设施执行生命周期 | SEM | Dispatch 关联、消息幂等、连接与恢复语义 |
| Execution Workspace / Git Worktree 创建、路径互斥、文件系统隔离、Harness 进程监督 | Runner | Worktree-native、创建幂等、host-aware identity、清理保留 |
| 编码/架构/研究等专业执行 | 外部 Harness / Agent | Worker 作为可监督执行实例，而不是平台自研专业 Agent |
| 结果提交、验证、Review、人工 Acceptance | AI-PM / Delivery / Review | completion 与 process-exit 分离、Diff 行级反馈 |

**当前 Runner 单 Computer 单执行槽位约束继续有效。** Orca 支持多个 Worktree 和多个 Worker，不构成 Idevance 已批准同一 Computer 多 Harness 并发的依据。若将来需要同机并发，必须另行评估 CPU/内存/磁盘准入、每 Attempt 的凭据隔离、进程树 containment、故障恢复和 Workspace 生命周期，并经过正式架构批准。

### 11.5 对 Idevance 的可执行建议（仅研究建议）

优先顺序调整为：

1. **先定义 Attempt ↔ Workspace 的关联和生命周期证据**：至少能追溯 Repository、Runner/Computer、Workspace/Worktree identity、Base Commit、Branch、Head Commit、清理状态；不得把 Workspace 清理等同 Task 完成。
2. **再统一执行尝试事件语义**：accepted / starting / running / waiting / result-submitted / process-exited / cleanup-pending / cleanup-complete 等仅作为候选观察词汇；不直接冻结为数据库枚举。每条事件绑定 Task/Run/Attempt/Runner 身份和消息幂等键。
3. **保持单槽位，先实现隔离而非扩并发**：即使一台 Computer 同时只有一个 Harness，也应让每个 Attempt 有明确的工作目录和 Git 基线，避免与主 checkout 或其他非执行工作混淆。
4. **将多 Agent 并行先放在 AI-PM 的 Task 级别**：SEM 在不同 Runner/Computer 间路由多个已授权执行，不承担 Task DAG 或 Agent reasoning。
5. **后续研究 Diff Review Notes**：精确绑定 Base/Head Commit 和文件锚点，行锚点失效时显式提示；Review Notes 不自动改变业务验收。

以上均为 Research / Proposed，不代表已批准的字段、状态机、协议或实现计划。

### 11.6 本次补充复核的固定源码与文档

#### Orca（`main @ c06459a8ae01ad0ef85b946c869cf5449a882263`）

- [Orchestration CLI model and worker lifecycle](https://github.com/stablyai/orca/blob/c06459a8ae01ad0ef85b946c869cf5449a882263/docs/site/content/docs/cli/orchestration.mdx)
- [Worktree lifecycle and isolation](https://github.com/stablyai/orca/blob/c06459a8ae01ad0ef85b946c869cf5449a882263/docs/site/content/docs/model/worktrees.mdx)
- [Worktree creation in-flight claims](https://github.com/stablyai/orca/blob/c06459a8ae01ad0ef85b946c869cf5449a882263/src/main/workspaces/creation/worktree-create-in-flight.ts)
- [Reserved worktree paths](https://github.com/stablyai/orca/blob/c06459a8ae01ad0ef85b946c869cf5449a882263/src/main/workspaces/creation/reserved-worktree-path.ts)
- [Worktree create idempotency ledger](https://github.com/stablyai/orca/blob/c06459a8ae01ad0ef85b946c869cf5449a882263/src/main/runtime/workspaces/creation/worktree-create-idempotency.ts)
- [Worker terminal single-claim guard](https://github.com/stablyai/orca/blob/c06459a8ae01ad0ef85b946c869cf5449a882263/src/main/runtime/orchestration/db/worker-dispatch/worker-terminal-claim.ts)
- [Dispatch row claim and active-assignee constraints](https://github.com/stablyai/orca/blob/c06459a8ae01ad0ef85b946c869cf5449a882263/src/main/runtime/orchestration/db/dispatch-row-writer.ts)

#### Idevance

- [SEM README and responsibility boundary](https://github.com/Idevance/sem/blob/73e643695c7c54bb7bb6a6e1db2398b4c4fa360b/README.md)
- [SEM 2.0 Roadmap](https://github.com/Idevance/sem/blob/73e643695c7c54bb7bb6a6e1db2398b4c4fa360b/plan.md)
- [SEM architecture baseline](https://github.com/Idevance/sem/blob/73e643695c7c54bb7bb6a6e1db2398b4c4fa360b/docs/architecture/server-execution-management/README.md)
- [AI-PM repository policy and external Harness boundary](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/AGENTS.md)
- [Windows Runner current execution boundary](https://github.com/Idevance/window-runner/blob/1203a07472177485f56e3d086225e2fc8f06b460/README.md)
- [Linux Runner current execution boundary](https://github.com/Idevance/linux-runner/blob/59380b34a1fdeb2d187099718250fb8d8927a37e/README.md)

### 11.7 补充结论

这次源码级复核强化了原报告的判断，但没有改变其架构结论：

- **借鉴 Orca 的 Worker / Dispatch 生命周期和 Worktree 资源治理机制。**
- **不借鉴其将 Coordinator / Worker 作为平台核心调度权威的产品形态。**
- **不把 Orca 引入 SEM、Runner 或 AI-PM 的生产依赖。**
- **SEM 2.0 继续聚焦执行基础设施，不扩张为 Task Planner 或 Agent Orchestrator。**
- **下一步若继续推进，应先围绕 Idevance 自己的 Attempt–Workspace–Runner 生命周期做设计对照，而不是直接实现多 Agent 并发。**
