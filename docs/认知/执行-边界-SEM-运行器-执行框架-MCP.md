# Idevance 执行边界：SEM、Runner、Harness 与 MCP

- 状态：**负责人已确认的架构基线**
- 确认日期：2026-12-09
- 领域：KB（可复用架构知识）、PC（Idevance 产品语义）、ProjC（AI-PM 项目技术架构）
- 范围：外部执行与 Task 交付路径
- 相关审计：[DEV-TASK-027 TaskRun / Delivery / SEM 终态一致性审计](../capabilities/audits/DEV-TASK-027-TASKRUN-DELIVERY-SEM-TERMINAL-CONSISTENCY-AUDIT-2026-12-09.md)

## 已确认的职责链

```text
AI-PM
  └─ 创建 Task 并提供执行上下文
       ↓
SEM
  └─ 管理 Runner 及 SEM 侧执行生命周期
       ↓
Runner
  └─ 启动并监督选定的 Harness 进程
       ↓
Harness
  └─ 使用 MCP 获取 Task/上下文并提交执行结果
       ↓
MCP
  └─ 提供 Task 获取/结果提交边界
     并依据 AI-PM Delivery 契约决定是否接受提交结果
       ↓
AI-PM Delivery / Task / Review 记录
  └─ 持久化已接受的 Delivery 事实并应用业务生命周期
```

## 职责与权威性

| 组件 | 拥有/决定的事项 | 不拥有的事项 |
|---|---|---|
| AI-PM | Task 身份及业务生命周期；Delivery 记录；评审与人工验收；已接受业务事实的持久化 | Runner 进程监督或 Harness 进程启动 |
| SEM | Runner 管理、派发/控制以及 SEM 执行生命周期 | Harness 结果是否满足 AI-PM Delivery 契约，或 Task 是否被接受 |
| Runner | 目标侧执行主机；启动、监督并报告 Harness 进程生命周期 | Task 业务状态、Delivery 接受决定或产品评审 |
| Harness | 执行所请求的工作；通过 MCP 获取 Task/上下文并提交结果 | 在 MCP 契约之外直接修改权威 AI-PM Task/Delivery 状态 |
| MCP | Task 检索和结果提交接口；评估并决定提交结果是否被 Delivery 提交契约接受 | Runner 管理、Harness 进程生命周期或人工评审/验收 |

因此，在此工作流中，MCP 不只是被动传输层：它是接受 Harness 结果提交的业务接口决策边界。作出该决定后，AI-PM 仍然是持久化和业务记录的权威方。具体实现必须保留这一职责区分，不得将 Delivery 成功判定转移到 SEM。

## 三种不同的完成事实

不得混淆以下事件：

1. **Harness 进程退出：** Runner 报告本地 Harness 进程已经结束。这是执行/进程事实，并不能证明结果已经提交。
2. **MCP 接受结果提交：** MCP 依据 Delivery 契约接受了 Harness 结果。这是执行交接中的权威提交/Delivery 接受事实，但不自动等同于人工评审通过。
3. **评审/人工验收：** AI-PM 评审工作流以及任何所需的人工决策，决定提交的工作是否满足该 Task 的业务目的。

不得仅根据进程退出推断 MCP 提交成功。反过来，如果 MCP 已收到并接受所需提交，那么进程成功退出也不是有效结果的唯一必要来源。精确的 Run 终态映射必须遵循已接受的 MCP 提交契约，并且必须在 AI-PM 中明确规定。

## 状态归属与生命周期预期

- SEM 拥有面向 Runner 的执行生命周期。SEM 状态同步是关于派发/执行的证据，不是 Delivery 接受决定的权威来源。
- Runner 负责在目标机器上观察和监督 Harness 进程。
- MCP 依据 AI-PM Delivery 契约，拥有对已提交结果作出接受/拒绝决定的职责。
- AI-PM 按照契约要求，以事务方式持久化已接受的 Delivery 事实、Task 转换、评审状态、审计和 Outbox 后果。
- 人工评审与 MCP 提交接受彼此独立。 `changes_requested` 和 Task 最终完成必须遵循 AI-PM 评审/业务生命周期。
- 取消、超时、进程失败、提交被拒绝和提交被接受是不同结果，必须具有明确的协调处理路径。

## 领域归属：KB、PC 与 ProjC

- **KB：** 本文档是持久、可复用的架构知识，记录职责链、术语，以及进程退出、提交被接受和人工验收之间的区别。
- **PC：** 产品层面的含义是，Idevance 将项目/业务控制、执行基础设施和外部工作工具分离。SEM 管理 Runner；Runner 启动 Harness；MCP 是 Task/结果决策接口；AI-PM 管理 Delivery、评审和验收。
- **ProjC：** 项目层面的技术事实是 AI-PM 的具体集成链，以及各状态转换/API 边界的归属。项目特定的实现证据、精确 API 名称、事件行为和源代码提交引用应记录在 ProjC 证据/修订中。

这些是具有不同权威性的关联表述，而不是同一文档的三份相互竞争的副本。KB 保留可复用的解释；PC 表达产品语义；ProjC 记录实现特定的技术现实。实现变更必须更新 ProjC 证据，不得悄悄改变产品契约。

## 对 DEV-TASK-027 的影响

此前的 DLV-SEM-01 标签过于偏重 SEM。缺少成功 Delivery Run 终态写入器仍然是需要核验的源代码层观察结果，但调查位置必须调整为 **MCP 已接受提交 → AI-PM Delivery/Run 持久化** 边界。SEM 不应负责决定 Delivery 是否成功。

DLV-SEM-02 问题也必须重新表述：确定哪些由 SEM 发起的执行生命周期事实应进入 AI-PM Run 事件账本，哪些仍属于 SEM/Runner 遥测。不得仅因为 SEM 状态发生变化，就要求 SEM 发出 AI-PM 业务完成事件。

本架构记录不授权任何源代码修复、迁移、PR 合并、发布或部署。

## 负责人重申：仅 TaskId 的 Harness 引导启动（2026-12-15）

本节是负责人对上述执行边界作出的明确重申和澄清。所有新的设计、实施、评审和一致性工作都必须遵守。

**Runner 仅是 Harness 启动器和本地进程监督器。Runner 不是主要的 Prompt/Task 交付入口，也不属于业务执行循环。**

要求的流程如下：

```text
AI-PM 创建/授权 Task，并通过 idevance-mcp 暴露 Task
        |
SEM 向 Runner 派发基础设施执行
        |
Runner 验证本地准入并启动选定的 Harness
        |  最小引导信息：taskId + 已批准的非机密启动元数据
        v
Harness 启动（首个目标：OpenCode CLI 和桌面端）
        |
Harness 使用 taskId 调用 idevance-mcp
        |  获取 Task + 已授权上下文
        v
Harness 执行工作，并使用 idevance-mcp 提交进度/结果
        |
MCP / AI-PM 拥有面向业务的提交决策以及 Task/Delivery 生命周期
```

### 强制规则

1. **仅 TaskId 引导启动：** Runner 只传递 `taskId` 以及启动/配置选定 Harness 所需的最少非机密元数据。它 MUST NOT 将完整 Task、业务 Prompt、Task 上下文、指令或结果载荷注入/转发为主要执行输入。
2. **MCP 是 Task 访问路径：** 启动后，Harness MUST 使用 `taskId`，通过 `idevance-mcp` 自行获取 Task 和已授权上下文。对于适用的进度报告、工具能力和结果提交，Harness 也必须继续使用 MCP。
3. **启动后 Runner 退出业务工作流：** Runner 不获取 Task 详情、不解释 Task 内容、不构造提示词、不规划或推理、不编排工具、不作出业务重试决定、不报告业务进度，也不提交结果。它只监督本地 Harness 进程，并向 SEM 报告基础设施/进程事实。
4. **不得暗中中继 Prompt：** 不得将 Task 正文经由 Runner 的 argv、stdin、环境变量、临时文件、DPAPI inbox、本地日志账本、日志或其他 Runner 管理的旁路传递，以替代 Harness→MCP 检索。
5. **OpenCode 是首个 Harness 目标：** 初始适配器工作以 OpenCode 为目标，同时考虑 CLI 和桌面端形式。Runner 契约必须保持 Harness 中立且可替换；不得将 OpenCode 会话或业务 Task 语义编码进 Runner 领域模型。
6. **协议字段必须明确：** 当前 SEM Delivery 契约中的 `prompt.content_type/body` 本身并未定义所需的 `taskId` 引导启动契约。不得悄悄将 prompt body 重新解释为 taskId、臆造字段或改变协议提供方拥有的语义。在实现依赖该契约之前，必须通过协调一致的协议修订，定义 Task 引用、授权绑定、引导元数据、兼容性和一致性要求。
7. **不得转移执行授权：** `taskId` 是选择器，不是授权。MCP/AI-PM 必须独立认证并授权 Harness 调用方访问所请求的 Task 和上下文。不得将 Runner 的 SEM 身份复用为 Harness 的业务身份。

### 对现有 Windows Runner 工作的影响

此前实现的 DPAPI 不透明 PromptBody inbox，以及从受保护信封到 Supervisor 的交接，并不是业务 Task 执行的目标架构。不得将其扩展为按 profile 区分的 Prompt 消费器。就此用途而言，应将该路径视为已被取代；现有代码的保留或删除只能通过单独评审、范围受限的变更完成。

下一步设计工作是定义 SEM→Runner 的 Task 引用，以及 Runner→Harness 的 taskId 引导启动契约，然后实现 OpenCode 启动器适配器。仅凭本澄清并未授权任何协议线路变更。

## 负责人决定：现阶段 `idevance-mcp` 的所指（2026-12-19）

本节是负责人对上述职责链的补充说明。它不改变各组件的职责划分，也不改变 2026-12-15 重申的仅 TaskId 引导启动规则。

- 1.0 alpha 的 Harness 采用 ai-pm 内嵌的 `/mcp` 接口获取 Task 与提交结果（负责人同意，2026-12-19）。在独立 MCP 网关（`Idevance/mcp`）实现并启用之前，本文件中的 `idevance-mcp` 指该接口。
- 1.0 alpha 不实施独立 MCP 网关（负责人决定，2026-12-19）。该仓库保持负责人的暂停状态，待认知服务上线、需要统一入口时再评估。
- 2026-12-15 的实施进度记录（[SEM-RUNNER-WINDOWS-IMPLEMENTATION-PROGRESS](../../protocol/SEM-RUNNER-WINDOWS-IMPLEMENTATION-PROGRESS-2026-12-15.md)）中「以独立网关为 Harness 提供方、不得用 ai-pm 内嵌 `/mcp` 替代」的要求，自本决定起不再适用。该记录原文保留，并附指向本决定的说明。
- 第 7 条强制规则不变：`taskId` 是选择器，不是授权。Harness 须以自身的凭据独立通过 MCP / AI-PM 的认证与授权，不得复用 Runner 的 SEM 身份。

范围与决策记录见 [DEV-PLAN-011](../开发/计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md) §6（D2、D6）。本节不授权任何实现、协议冻结或部署。

## 负责人确认：Runner 机器准备面（无人值守初始安装执行）边界修订（2026-12-24）

本节是负责人对上述职责链的补充修订，随 [DEV-TASK-133](../开发/任务/DEV-TASK-133-无人值守MCP初始安装与注册设计.md) 设计候选（修订版 blob `b4879653`）的 Owner 批准生效（评审 APPROVE WITH CHANGES + 修复轮 + 定向复核通过 blob `706495bb` 后，Owner 2026-12-24「go」批准）。配套协议 [IVP-SEM-RUNNER-INSTALL-001](../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) 同日批准为 Approved 0.1.0。

- **Runner-as-installer 的定性（采纳 R-133-1/R-133-2）**：Runner 增加**机器准备面**职责——执行经 SEM 受控下发的 Harness 运行时初始安装命令（下载/静默安装/MCP 注册信息写入/启动验证）。该职责是**一次性机器准备**，不是「Runner 作为执行智能体」的扩张：Runner 仍不获取、不规划、不推理、不提交任何业务 Task；安装命令通道不是业务工作流通道。
- **内容与命令边界不变量（采纳 R-133-3）**：安装命令不得携带/注入业务 Task 内容；Runner 不得把安装通道泛化为任意命令执行面（无 shell 语义、字段化白名单，协议 §5.1 字段封闭清单锁死）；安装状态是基础设施事实，永不映射 AI-PM 业务事实。2026-12-15 强制规则 1/3/4 对安装路径全部继续适用；启动后由 Harness 接管的规则不变。
- **凭据边界（采纳 R-133-4 + OC-4/OC-5）**：`cpk_`/凭据按 TB-013 只落 Harness MCP 配置；Runner 仅在写配置步骤瞬时经手（OC-4 确认；备选 OS 保护存续/DPAPI **未采纳**，维持瞬时持有语义——重启后凭据不可得走协议 §5.6.4 `credential_unavailable` 终态 + 运维重试）；OC-5 确认 offer payload 线路传输与 SEM 密文存储两处 TB-013 偏差获 Owner 批准。
- **实现授权不变**：本节与协议批准均不构成实现授权——实现须独立授权任务（SEM + 双 Runner），生产启用另有单独授权（协议 §13 迁移顺序）。

依据：[无人值守 MCP 初始安装设计候选](无人值守MCP初始安装-设计候选-2026-12-24.md) §4.2（R-133-1…4）/§12（OC-1…OC-5）；DEV-REVIEW-133 独立评审（blob `8ef71bd5`）+ 定向复核（blob `706495bb`）。

## 负责人确认：固定安装引导提示词边界修订（2026-12-24，DEV-TASK-138）

本节是负责人对上述职责链与 2026-12-24 机器准备面附记的进一步修订，随 [DEV-TASK-138](../开发/任务/DEV-TASK-138-Runner-Harness盘点与安装引导设计.md) 设计候选 r1（blob `1b5c282d`）的 Owner 批准生效（评审 CHANGES REQUIRED + 修复轮 + 定向复核通过 blob `dc98c078` 后，Owner 批准含 OC-138-1…5）。配套协议 [IVP-SEM-RUNNER-INSTALL-001](../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) 同日批准合并为 Approved 0.2.0（`harness_guidance`/`harness_discovery` + discovery 端点）。

- **固定引导提示词 = 合法最小引导元数据（采纳 R-138-1，OC-138-1/2 确认）**：Runner 可向已检出 harness 注入**固定、版本化、零业务内容**的安装引导提示词（SEM 模板库单源铸造、sha256 校验、占位符词表封闭），由 harness 经其 LLM 自装 idevance MCP。**业务 Task 提示词仍然严禁**——隔离保证四机制（模板权威单源/字段封闭/生命周期分离/审计可核）为批准内容，可验证且实现须保持；「Runner 不得注入提示词」条款自本节起收窄为「不得注入业务 Task 提示词/业务内容」。
- **headless 启动授权（采纳 R-138-3，OC-138-3 确认）**：Runner 可经已证实非交互通道（opencode `run`/codex `exec`）启动 harness 引导会话；引导会话是机器准备动作，不得成为业务执行循环入口。引导会话输出**有限采集**（默认关闭）：仅固定特征匹配用于 ticket 失败诊断、原文不落盘、redaction 同凭据纪律、不参与状态机终态判定（终态唯一依据 = 复检谓词）。
- **路径关系（OC-138-3 确认）**：LLM 自装为主路径（有已证实通道的工具）、字段化命令安装（§133/INSTALL-001 `harness_install`）为 fallback——两者并存分工。
- **凭据边界（OC-138-4 确认）**：`cpk_` 经 setup_ticket（一次性/15min TTL/绑定/兑换即吊销）由 harness 自拉取、平台→Harness 直达，Runner 与提示词零经手零持久化；引导路径三处非 MCP 配置位置偏差（平台端点响应体/harness LLM 上下文/harness 本地会话记录残余）已经 Owner 逐处批准；Runner 侧持久化介质一律不得落 `cpk_` 值（TB-013 持久化禁令不放宽）。
- **触发权限（OC-138-5 确认）**：盘点自动上报（只读事实）+ enroll 后首检/启动首检；引导命令经 ops 确认后发，不自动发起。
- **实现授权不变**：实现须独立授权任务（DEV-TASK-135 契约修订后派发）；生产启用另有单独授权。

依据：[Runner Harness 盘点检测与安装引导设计候选](Runner-Harness盘点检测与安装引导-设计候选-2026-12-24.md)（r1 blob `1b5c282d`）§4.2/§6.2/§7.2/§12；DEV-REVIEW-138 独立评审（blob `6e64be44`）+ 定向复核（blob `dc98c078`）。
