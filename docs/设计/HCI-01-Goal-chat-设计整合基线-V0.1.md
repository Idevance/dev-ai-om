# HCI-01 — Goal-chat 设计整合基线 V0.1

- 日期：2026-12-20
- 状态：**AI-led Design Review: Approved for Design Baseline；Owner 已授权文档整理与归档**
- 范围：Goal-chat、Goal、Subject、MainConversation、固定软件团队、协作运行原则及 Cognition / CUT 集成边界
- 上位项目：Idevance HCI-01
- 归档仓库：`Idevance/dev-ai-om`
- 关联文档：
  - [HCI-01 人机交互与目标驱动协作架构 V0.3](HCI-01-人机交互与目标驱动协作架构-V0.3.md)
  - [HCI-01 决策登记册 V0.3](HCI-01-决策登记册-V0.3.md)
  - [HCI-01 Goal-chat 软件团队定义 V0.1](HCI-01-Goal-chat-软件团队定义-V0.1.md)

> 本文整合 2026-12-20 后续 Goal-chat 连续讨论及设计审查结果。本文是 Goal-chat 领域的最新设计基线；与旧文档冲突时，按本文第 12 节的协调规则处理。本文不代表相关能力已经实现，也不授权代码实现、测试、PR、合并或部署。

## 1. 核心定位

### 1.1 Goal-chat 是共同思考空间，不是需求录入工具

Goal-chat 是用户与 LLM 软件团队围绕一个 Idea / 一次工作方向进行多轮讨论的空间。用户可以带着模糊、不完整、甚至尚未明确问题的想法开始。

核心原则：

> 用户不需要先知道自己要什么，才有资格开始讨论。

用户只需表达想法、问题或困惑。软件团队负责协助理解问题、探索可能性、识别真正目标，并共同形成认识。

Goal-chat 的价值不以是否产生 Goal、需求或开发任务来衡量。最终没有产生 Goal，也可能是一次成功的 Goal-chat。

### 1.2 Idea、Goal-chat 与 Goal

- **Idea**：用户带来的想法、问题或困惑，是讨论起点，不是必须独立持久化的中间实体。
- **Goal-chat**：用户与软件团队共同探索和澄清的讨论空间。
- **Goal**：讨论过程中逐渐识别出来的目标，是可能成果，不是开始讨论的前置条件。

因此：
- 创建 Goal-chat 时不要求 Goal 已存在。
- 一个 Goal-chat 可以产生多个 Goal，也可以没有 Goal。
- Goal 确认不等于 Goal-chat 完成。
- Goal-chat 完成不意味着一定产生 Goal 或正式认知变更。
- 不额外创建 Idea Registry 或类似中间系统。

### 1.3 一个主要讨论方向，但不是硬性限制

一个 Goal-chat 有一个主要 Idea / 讨论方向，可以包含多个相关 Goal、子问题和探索路径。

- 与原 Idea 相关的方向继续在当前 Goal-chat 中讨论。
- 用户改变原始想法，不自动创建新的 Goal-chat。
- 出现独立的新 Idea 时，Team Lead 可以建议创建新的 Goal-chat。
- 无法判断是否独立时，继续讨论，不急于拆分。
- 不因讨论内容变多而机械拆分；应判断目标是否独立，以及上下文是否确实需要隔离。

用户决定是否拆分。

## 2. 交互原则

### 2.1 自然语言优先

自然语言是默认交互入口。用户不需要填写创建表单，也不需要理解内部数据模型。

> 用户表达意图，LLM 负责结构化；不让用户承担系统数据模型的管理工作。

LLM 根据讨论逐步识别和整理 Goal、Subject、关系、归属及讨论成果。用户可以直接用自然语言修改。

### 2.2 自动整理不等于自动授权

LLM 可以识别候选 Goal、主题变化和潜在关系，但这不意味着它获得创建、确认或改变重要状态的权限。

- LLM 自动理解、分析、整理和建议。
- 用户决定重要目标、状态、方向和结构变更。
- 不要求用户手工维护 Subject、ParentSubjectId、ForkMessageId 等内部字段。

### 2.3 主动性边界

团队在用户发起的当前交互内主动分析、质疑、提出风险和替代方案；不主动联系用户，不在当前授权范围外自行制造任务或执行操作。

沉默不等于同意、认可或授权。设计讨论授权不自动包含实现、测试、提交、PR、合并或部署权限。

## 3. Goal-chat 与 Subject

### 3.1 职责关系

**Goal-chat 管理一次完整讨论；Subject 管理这次讨论内部不同主题和上下文。**

- 一个 Goal-chat 可以包含多个 Subject。
- 多个 Subject 可以共同服务于一个主要 Idea。
- Subject 是讨论主题和上下文边界，不是 Goal、任务或严格禁止偏离的硬边界。
- 不为每个 Subject 创建独立 Goal-chat。
- 只有出现独立 Idea，或确实需要隔离讨论上下文时，才建议新建 Goal-chat。

不增加 Goal-chat 与 Subject 之间的中间层。

### 3.2 Subject 管理原则

> Subject 管理是 LLM 的主动职责，Subject 的重要变更是用户的决定。

LLM 应主动：
- 识别当前讨论主题；
- 识别主题偏移和上下文增长；
- 判断是否需要创建、切换或派生 Subject；
- 解释建议的原因及与现有 Subject 的关系；
- 管理当前 Subject 的上下文范围。

用户决定：
- 是否创建 Subject；
- 是否切换 Subject；
- 是否拆分或合并；
- 是否接受主题归类建议。

普通话题变化不应频繁打断用户。提醒不等于切换，建议不等于授权。

### 3.3 Subject 字段与状态

第一阶段固定字段：
- Title
- Description
- Status：Active / Inactive

LLM 根据讨论自动整理，用户可用自然语言修改。

Subject Status 与 Current Subject 是两个独立概念：
- Status 表示该 Subject 是否仍可参与讨论。
- Current Subject 表示 MainConversation 当前实际使用哪个 Subject 的上下文。
- 同一时刻 MainConversation 只有一个 Current Subject。
- 一个 Goal-chat 可以有多个 Active Subject。
- 切换 Current Subject 不自动改变任何 Subject 的 Status。
- Inactive 不代表删除、归档或禁止引用。

### 3.4 Subject 数量提醒

一个 Goal-chat 中不同 Subject 总数超过 20 时，Team Lead 必须提出拆分 Goal-chat 的建议。

- 同一 Subject 在不同派生路径中不重复计数。
- 20 是提醒阈值，不是硬限制或自动拆分条件。
- Team Lead 分析可拆分的主题组合并说明依据。
- 用户决定是否拆分；拒绝或暂缓后应尊重决定，之后可再次提醒。

## 4. Goal

### 4.1 Goal 与 Subject 是独立维度

一个 Goal 可以跨多个 Subject；一个 Subject 也可能帮助澄清多个 Goal。

Goal 表达用户希望实现的目标；Subject 表达讨论主题和上下文。二者不要求一对一映射。

一个 Goal-chat 可以产生多个 Goal。Goal 可以是主要目标、子目标或相关的独立目标。LLM 识别关系并提出建议；创建、修改、合并、拆分和确认由用户决定。

不因 Goal 数量增加而自动创建新的 Goal-chat。

### 4.2 Goal 字段

第一阶段固定五个字段，均允许为空：
1. Title — 目标名称
2. Description — 希望实现什么
3. Background — 为什么需要这个目标
4. Expected Outcome — 希望得到什么结果
5. Status — Pending / Confirmed

不加入 Scope、Acceptance Criteria、Requirements 或 Tasks。

### 4.3 Goal 状态与确认

Goal 只有 Pending / Confirmed 两种状态。

- LLM 可根据讨论提出或更新 Goal 候选。
- 只有用户明确确认后，Goal 才成为 Confirmed。
- 用户修改已确认 Goal 后，当前 Goal 内容更新，状态重新变为 Pending。
- 普通对话中的认可不自动视为 Goal 确认。
- Goal 不维护独立版本历史；MainConversation 保留原始讨论历史。
- Goal 确认不触发 CUT、不触发开发任务，也不代表 Goal-chat 完成。

## 5. Subject 派生、引用与历史

### 5.1 派生关系

不单独建立 Branch 实体。使用 Subject 父子关系表达派生路径。

关系字段：
- SubjectId
- ParentSubjectId（可为空）
- ForkMessageId（可为空）

派生 Subject 从指定 MainConversation 消息节点继承必要历史，而不是继承 Parent Subject 的全部历史。

### 5.2 历史共享与派生后隔离

原始消息只保存一份，通过关系引用，不复制消息内容。

例如：
- A 包含 M1、M2、M3、M4。
- B 的 Parent=A、Fork=M2；B 可见 M1、M2，以及派生后产生的 M5、M6。
- C 的 Parent=B、Fork=M5；C 可见 M1、M2、M5，以及派生后产生的 M7。

派生后各路径独立演进：
- A 后续消息不会自动进入 B。
- B 后续消息不会自动进入 A。
- 原 Subject 不受影响。
- 一个 Subject 可以派生多个 Subject；同一个 Parent 可以从不同消息节点派生多个 Subject。

### 5.3 上下文切换

用户切换 Subject 时，对 LLM 来说是实际上下文切换，不只是 UI 标签变化。

LLM 加载当前 Subject 的讨论历史及派生点之前必要的共享历史；不自动加载其他 Subject 的全部历史，也不自动携带原 Subject 派生后的讨论内容。

需要其他 Subject 的内容时按需发现，并明确来源。其他 Subject 的假设或结论不自动成为当前 Subject 的事实。

### 5.4 跨 Subject 引用

采用「引用，不复制」原则：
- 不把来源消息复制到当前 Subject。
- 引用不改变来源 Subject。
- 引用不代表当前 Subject 接受来源观点。
- 来源观点变化时，不自动修改当前 Subject。
- 引用可由用户撤销。
- 区分来源事实、假设、建议和用户决定。

正式引用可记录 SourceSubjectId、SourceMessageId、TargetSubjectId、ReferenceReason。并非每次内部查阅都必须建立正式引用记录；当外部讨论实际影响当前判断，或用户要求保留关系时，才建立正式引用。

**待明确边界：** LLM 可以自动发现相关内容；但将其他 Subject 的内容作为当前判断依据之前，必须明确区分「发现」与「采用」。既有 HCI 决策登记册提出 Automatic Discovery, Explicit Adoption。采用动作是否每次都需要用户显式确认，仍应在后续上下文策略评审中核对；本稿不擅自扩大自动采用权限。

### 5.5 拆分与合并

**拆分：** 从指定消息节点派生新 Subject；用户确认后创建并切换；原 Subject 保留。

**合并：** 不做物理合并。用户选择一个 Subject 作为主要讨论空间，LLM 整理另一个 Subject 中有价值的认识；用户确认后以引用方式引入。原 Subject 保留，不删除、不覆盖，历史消息不合并。

拆分是创建新的讨论路径；合并是选择性引入讨论成果。

### 5.6 消息归属

每条消息只保存一次，属于实际产生它的 Subject。已产生消息不直接移动到其他 Subject。

若消息应属于其他主题，通过引用或从合适历史节点派生新 Subject 处理。消息代表当时真实发生的讨论，不因事后移动而改变历史语义。

## 6. MainConversation 与 Goal-chat 生命周期

### 6.1 MainConversation

MainConversation 是 Goal-chat 中用户与软件团队实际讨论的载体。用户自然语言消息在此形成讨论历史；Goal、Subject 和其他结构化信息由 LLM 从讨论中整理。

本稿不把 Goal 与 MainConversation 设为一对一关系：一个 Goal-chat 的 MainConversation 可以讨论并识别多个 Goal。

### 6.2 生命周期

Goal-chat 只有三个状态：
- Active
- Completed
- Cancelled

状态由用户决定。LLM 可以建议完成或取消，但不能自行改变状态。

用户暂时停止讨论不改变状态。Completed / Cancelled 不重新打开；需要继续探索时创建新的 Goal-chat，并保留来源关系。

### 6.3 Completed

用户决定完成后：
1. 整理最终讨论成果。
2. 用户选择希望采用的认识。
3. 未选择的 Subject / 派生路径作为探索历史保留。
4. LLM 根据用户选择的成果生成 CUT 草稿。
5. 用户逐条 Review 和确认 CUT。
6. 用户确认后进入现有 Cognition 流程。

完成不代表必须修改正式认知，也不自动产生开发任务。

### 6.4 Cancelled

取消后：
- 不整理正式最终成果；
- 不生成 CUT；
- 不创建后继开发对象；
- 保留已有讨论历史供查阅。

### 6.5 从旧 Goal-chat 继续

用户可从 Completed / Cancelled 的 Goal-chat 创建新的 Goal-chat，并选择性继承旧 Subject、派生路径、最终成果和必要讨论历史。

新 Goal-chat 有独立上下文并保留来源关系；不重新打开旧 Goal-chat。

## 7. 固定软件团队

### 7.1 团队定位

Goal-chat 模拟一个软件团队与用户共同工作，而不是普通被动助手。

用户面对统一团队沟通界面，不需要管理多个 Agent。第一阶段固定八个角色，不设计动态角色加入机制。角色是职责契约，不要求八个独立运行时 Agent。

### 7.2 八个角色

| 角色 | 核心职责 |
|---|---|
| Team Lead | 组织讨论、协调角色、管理 Subject 边界、整合意见 |
| Product Manager | 判断产品价值、问题真实性及产品方向 |
| Business Analyst | 分析业务流程、参与者、业务规则和约束 |
| UX Designer | 分析用户场景、流程、交互和信息组织 |
| UI / Visual Designer | 分析视觉层级、布局、色彩、字体、图标和一致性 |
| Software Architect | 分析系统结构、模块边界、数据流和长期演进 |
| Technical Lead | 分析技术选型、实现路径、依赖、工程复杂度和技术风险 |
| QA Engineer | 发现遗漏、歧义、矛盾、边界和异常场景，评估可验证性 |

统一 Role Contract：
1. Role Identity
2. Core Responsibilities
3. Professional Judgment
4. Participation Conditions
5. Collaboration
6. Boundaries
7. Expected Contribution

### 7.3 团队协作

- Team Lead 始终组织沟通并代表团队回复。
- 专业角色按需参与，不强制轮流发言。
- 专业角色可以主动提出重要问题，也可以相互挑战。
- Team Lead 管理节奏，不拥有专业判断的绝对权威。
- 同一 LLM 可以承担多个角色，但不得掩盖真实专业分歧。
- 用户可以要求某个专业视角参与；不需要分配 Agent 或安排执行顺序。
- 团队先回应用户当前问题，再呈现真正有价值的专业意见。
- 不展示无价值的内部讨论流水账。

### 7.4 专业判断与用户决策权

> 团队对专业判断负责，用户对最终方向和取舍负责。

- 事实错误：团队明确指出并提供依据。
- 方案存在明显问题：团队提出反对意见、风险和替代方案。
- 专业判断冲突：保留不同意见，说明依据与影响。
- 用户了解风险后仍坚持：团队尊重决定，不反复争论。
- 团队不能为迎合用户放弃专业判断，也不能以专业判断替用户决定。

### 7.5 主动提出替代方案与评估 Idea

团队不仅回答用户问题，也主动寻找更好的解决路径：
- 分析真正要解决的问题；
- 考虑更简单的解决办法；
- 发现有价值的替代方案时主动提出；
- 评估是否有必要现在实施；
- 只呈现真正有价值的方向，不为展示能力制造方案。

团队主动评估 Idea：
- 问题真实性；
- 价值；
- 必要性；
- 可行性；
- 机会成本。

团队可以建议值得继续探索、需要重新思考或可能不值得做。这是专业意见，不是系统状态或阻止用户探索的门槛。用户有权探索团队认为不值得实施的 Idea。

### 7.6 事实、假设与不确定性

团队应主动区分事实、推测、假设、未知、建议和用户决定。关键事实主动验证，保留来源；根据新证据修正判断，不编造确定性。

团队先自行推理，只在用户判断实质影响后续时提问；一次聚焦一个核心问题，允许暂时未知。用户不是需求录入人员。

### 7.7 认知变化与例子保留

区分用户纠正团队理解、用户改变观点和用户提出新可能性：
- 纠正理解：立即修正，并检查相关影响。
- 改变观点：说明新旧观点差异及影响。
- 新可能性：作为探索方向，不自动当作确认结论。

用户和 LLM 提出的例子都必须保留原始表达、提出者、背景及其说明的问题；即使被否定或修正，也保留及原因。

Example 用于理解和探索，不自动成为正式需求或 Test Case。QA 可以将 Example 整理为 Use Case、测试场景和 Test Case；Test Case 需明确前置条件、操作和预期结果。

### 7.8 Open Questions 与总结

维护轻量 Open Questions：记录尚未解决但可能影响判断的问题、来源及所属 Subject；相关时提醒用户。它不是任务清单，不暂停讨论。

采用事件驱动总结：重要认识形成、用户纠正、重要分歧、多个角色完成分析、即将切换 Subject 或用户要求时总结。不每轮总结、不定时总结。

## 8. Cognition / CUT 集成边界

### 8.1 不重复建设认知系统

Goal-chat / Subject 承载讨论、探索、阶段性认识和历史；正式权威认知继续由现有 PC / ProjC / KB 维护。

Goal-chat 不新建独立 Fact Registry、Hypothesis Registry 或 Knowledge Store。讨论中仍要识别事实、假设、未知、决定、建议、来源和依据，但这是团队理解讨论的工作状态，不是平行知识库。

PC 引用 ProjC 的 Domain Object，不应产生第二份对象副本。

### 8.2 正式变更前提

只有 Goal-chat 完成后，才能正式发起 Cognition 变更。

讨论期间，即使某个 Subject 或派生路径已有明确结论，也不能单独触发正式变更。

Goal-chat 完成是正式认知变更的必要前提，但不意味着必须修改正式认知，也不意味着自动执行变更。

### 8.3 CUT 生成与职责

- Cognition 定义 CUT DTO 的结构和语义。
- LLM 根据用户选定的最终成果，生成符合该 DTO 的 CUT 内容草稿。
- 用户逐条 Review 和确认 CUT。
- 用户确认后进入现有 AI-PM / Cognition 流程。
- KB、PC、ProjC 各自判断是否接受 CUT，并维护自身权威认知。

一个 Subject 可以产生多个 CUT；多个 Subject 也可以共同形成一个 CUT。

CUT 粒度是一个具有完整业务意义、可以独立 Review 的认知变更，不机械按消息数、Subject 数或 Domain Object 数拆分。

每条 CUT 保留来源 Goal-chat、Subject、派生路径及相关讨论成果。

### 8.4 不重复实现 CUT 生命周期

Goal-chat 不重新设计 CUT 分发、顺序、依赖或处理结果追踪，不接收和追踪 KB / PC / ProjC 的处理结果，也不维护 CUT 执行状态。复用现有 Cognition / AI-PM 流程。

## 9. 权限与自动化边界

| 事项 | LLM 团队 | 用户 |
|---|---|---|
| 理解自然语言、整理字段 | 自动执行 | 可纠正 |
| 识别 Goal 候选 | 自动提出 | 决定确认 |
| 识别主题变化 | 自动分析 | 决定重要结构变更 |
| 创建 / 派生 / 合并 Subject | 提出建议 | 确认 |
| 切换 Current Subject | 提出建议 | 决定 |
| 评估 Idea、提出替代方案 | 主动负责 | 最终取舍 |
| 修改产品方向 | 提供专业意见 | 决定 |
| 完成 / 取消 Goal-chat | 提出建议 | 决定 |
| 选择最终成果 | 整理建议 | 决定 |
| 生成 CUT 草稿 | 可以 | Review |
| 确认 CUT | 不可以 | 决定 |

自然语言理解和字段整理可以自动进行；重要状态、方向和正式变更仍受用户决定与既有后端授权策略约束。

## 10. 设计审查记录

本稿依据连续讨论中已明确接受的事项，以及用户授权由助手自动完成后续设计审批的指令，进行了领域内一致性审查。

| 审查项 | 结论 | 处理 |
|---|---|---|
| 01 Goal-chat 核心定位 | Approved | 共同探索空间，不是需求录入工具 |
| 02 Goal-chat 与 Goal | Approved | Idea 是起点，Goal 是可选讨论成果 |
| 03 一个主要 Idea | Approved | 一个主要方向，但不设硬性话题限制 |
| 04 Goal-chat 与 Subject | Approved | 一次讨论与内部主题的关系 |
| 05 Subject 管理责任 | Approved | LLM 主动管理，用户决定重要变更 |
| 06 自然语言与结构化信息 | Approved | 用户表达意图，LLM 负责结构化 |
| 07 团队角色可见性 | Approved | 团队透明，内部协作由 LLM 管理 |
| 08 专业独立性与用户决策权 | Approved | 专业判断与最终取舍分离 |
| 09 主动提出替代方案并评估 Idea | Approved | 允许建议不值得实施，但不阻止探索 |
| 10 事实、假设与不确定性 | Approved | 明确区分并验证关键事实 |
| 11 用户纠正、观点变化与历史 | Approved | 区分不同变化，保留原始讨论 |
| 12 Open Questions | Approved | 轻量维护，不作为任务或阻塞项 |
| 13 Subject 上下文隔离 | Approved with Open Boundary | 派生后隔离；跨 Subject 采用授权语义待协调 |
| 14 Goal-chat 生命周期 | Approved | Active / Completed / Cancelled |
| 15 Goal 与 Subject 一致性 | Approved | 两个独立维度，不要求一对一 |
| 16 Cognition / CUT 边界 | Approved | 复用现有流程，不重复实现 |
| 17 用户权限与自动化边界 | Approved | 自动整理不等于自动授权 |
| 18 整体一致性与复杂度 | Approved with Reconciliation Items | 不增加中间层；旧文档冲突列入第 12 节 |

这里的 Approved 是本次委托范围内的 AI 设计审查结论，不是对代码实现状态的验证，也不代表自动执行了任何工程操作。

## 11. 第一阶段明确不设计的内容

本稿不定义：
- UI 视觉和页面布局；
- 数据库 Schema；
- API、事件和消息协议；
- Agent 运行时数量、调度和提示词文件组织；
- CUT 底层分发实现；
- 开发任务编排和执行机制；
- 未经讨论的复杂状态机或额外中间实体。

设计原则是优先复用既有能力，不为追求形式完整而增加系统复杂度。

## 12. 与既有 HCI-01 V0.3 / 决策登记册的协调

### 12.1 总体原则

HCI-01 V0.3 和决策登记册记录了此前讨论形成的架构决策，其中部分仍然有效；本稿是后续 Goal-chat 领域设计的更新，不应把旧文档整体删除或静默改写。

对 Goal-chat、Goal、Subject 和 MainConversation 的领域语义，以本稿的后续讨论结论为准。旧文档中的通用安全、授权、证据、认知来源、Context Manifest、Execution Graph 等原则，只要不与本稿冲突，继续保留。

### 12.2 明确需要协调的旧规则

| 旧文档内容 | 本稿处理 |
|---|---|
| Conversation → Goal → Multiple Subjects | 更新为 Goal-chat 是讨论空间，内部可识别多个 Goal 和 Subject；需在 HCI-01 总架构中统一术语 |
| 每个 Goal 拥有独立 MainConversation（决策登记册 SUB-53 至 SUB-67） | 与一个 Goal-chat 的 MainConversation 可讨论多个 Goal 存在冲突；本稿采用 Goal-chat 持有 MainConversation 的模型，旧规则需标记为待修订/不再适用于 Goal-chat |
| Goal 生命周期包含 Proposed / Active / Paused / Achieved / Abandoned / Superseded | Goal-chat 领域采用 Pending / Confirmed；Goal-chat 生命周期独立采用 Active / Completed / Cancelled。旧 Goal 生命周期需在总架构中重新协调 |
| Subject 生命周期包含 Proposed / Active / Paused / Concluded / Abandoned / Superseded | 本稿 Subject 采用 Active / Inactive；旧生命周期规则不直接沿用 |
| Subject 拆分创建多个新 Subject、合并创建新的整合 Subject | 本稿采用 ParentSubjectId + ForkMessageId 派生；合并为选择性引用，不做物理合并 |
| 显式 Discussion Graph 的多种关系 | 本稿第一阶段只需要 Subject 父子派生和按需引用；其他关系不作为本阶段必需机制 |
| Automatic Discovery, Explicit Adoption | 保留自动发现与明确采用的原则；采用是否必须用户逐次批准，仍需协调 |
| User Perspective / AI Perspective / Shared Deliberation State | 作为有价值的认知分析原则保留，但 Goal-chat 不另建平行知识库；需与 PC / ProjC / KB 责任边界衔接 |
| Cognitive Events、Snapshots、Evidence、Argument Graph | 不在本稿重建；继续作为 HCI 更大范围架构议题，按既有确认状态管理 |
| Context Manifest / Execution Group / Execution Graph | 不受本稿改变；继续复用现有 HCI-01 上下文设计 |

### 12.3 总架构后续协调要求

后续更新 HCI-01 总架构时，应：
1. 明确 Goal-chat 与 Conversation 的术语映射，避免将二者误认为两个独立讨论容器。
2. 明确 Goal-chat MainConversation 与旧版 per-Goal MainConversation 规则的替代关系。
3. 统一 Goal-chat、Goal、Subject 的状态与生命周期定义。
4. 将 Subject 派生模型统一为 ParentSubjectId + ForkMessageId，不再引入独立 Branch 实体。
5. 重新核对 Goal 拆分、替换、完成后的旧 MainConversation 规则，避免与 Goal-chat 生命周期混淆。
6. 保留与本稿不冲突的授权、安全、证据、上下文执行审计和 Cognition 原则。
7. 在总架构和决策登记册中同步记录变更，不静默覆盖历史决策。

## 13. 待协调事项

以下事项不阻止本稿作为 Goal-chat 设计基线，但在统一 HCI-01 总架构前必须处理：

1. **跨 Subject 采用授权语义**：自动发现与明确采用已确立；是否需要每次用户批准，需核对既有 HCI-D16 的精确定义。
2. **Goal-chat / Conversation 术语映射**：确认是否以 Goal-chat 作为产品概念、MainConversation 作为其主要讨论载体，而不再将 Goal 作为 MainConversation 的所有者。
3. **旧 Goal 拆分 / 替换规则**：旧决策登记册中 per-Goal MainConversation 及 Goal 生命周期条款需要统一修订。
4. **Technical Lead Role Contract**：现有团队定义文档已提供职责方向；本稿保留其为固定角色，详细契约在团队定义文档统一维护。

## 14. 结论与范围

本稿批准作为 Goal-chat 领域设计基线，供后续 HCI-01 总架构协调和设计评审使用。

本稿不声称整个 HCI-01 已完成最终架构批准；第 12、13 节列出的跨文档冲突必须在总架构整合时解决。

本次文档归档不授权：
- 修改任何实现仓库；
- 创建实现分支或 PR；
- 执行代码修改、测试或迁移；
- 合并 PR；
- 发布或部署。

**最终原则：用户自然表达，软件团队主动思考；LLM 负责理解、分析、组织和建议，用户掌握重要决定与正式授权。**


## 15. Subject Workspace interaction clarification (Owner-confirmed direction, 2026-12-20)

The earlier §11 exclusion of UI visual/page layout does not exclude the already confirmed high-level interaction structure. The Goal-chat 1.0 Alpha interaction direction includes a two-region workspace:

- Left / primary Chat area: natural-language discussion with the unified LLM software team.
- Right Subject Workspace: persistent view of the current Subject's working cognition and relevant Domain Objects.
- Domain Objects are shown as summaries by default; selecting an object opens its full details.
- Subject does not own Domain Objects. Their authoritative definitions remain in the owning domain; Subject maintains working cognition needed for the current discussion, not a second authority.
- The user may explicitly refresh the current DDD design. Refresh compares the authoritative object version with Subject working cognition, updates the working cognition and identifies affected items for review. Refresh is not a formal Domain Change and does not authorize mutation of the authoritative object.

This clarification defines interaction responsibility and authority only. Detailed visual styling, responsive layout, component specification, physical persistence, schema, API and synchronization algorithms remain outside this document's scope and require their own bounded design if needed. This section supersedes any interpretation of §11 that would remove the confirmed Chat + Subject Workspace interaction model from the Alpha baseline.
