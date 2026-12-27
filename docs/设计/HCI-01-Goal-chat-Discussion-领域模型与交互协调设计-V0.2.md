# HCI-01 Goal-chat / Discussion 领域模型与交互协调设计 V0.2

- 日期：2026-12-27
- 状态：**DESIGN CANDIDATE V0.2 — IN REVIEW / 待独立设计复审与 Owner 验收；不构成实现授权**
- 任务：DEV-TASK-171（[GitHub Issue #61](https://github.com/Idevance/dev-ai-om/issues/61)）
- 精确来源 commit：ff23d3a487382a44e794520f223fb2ef1d45101c
- V0.1 source blob：940db5e00603741988ac1a478728a66342f6c3c6
- Owner Decision Record Supplement blob：cc798c1fd8e61c13995a6e8895ca3171a90da07f
- 追溯矩阵：[D-01…D-12 → 原始 ODC-01…ODC-12](../../result/DEV-TASK-171/D-TO-ODC-TRACEABILITY-MATRIX.md)

> **版本与权威性声明**：V0.2 是独立新候选，不覆盖、不改写 V0.1。V0.2 只落实已记录的 Owner 决策，并显式保留尚未回答的问题。文中设计候选、建议、假设均不等同于 Owner 决策。本文不授权修改任何实现仓库、代码、数据库、Migration、API 实现、协议、Prompt、Worker、Provider、配置或 Runtime，不授权实现任务、合并、发布或部署。

## 0. 阅读指引与证据纪律

### 0.1 本版解决的问题

V0.1 将 GoalDiscussion、SubjectDiscussion 作为一等 Discussion 方向提出，但仍保留 Root Subject、存量兼容与迁移路径，并将多个尚未回答的设计推荐写入实体关系、状态机、时序图和验收条件。2026-12-27 Owner Review 明确了新的目标模型：不需要历史迁移，旧 Root Subject 模型整体退出目标模型；每个探索方向拥有自己的 Discussion 历史；Subject 派生只表达来源关系；废除 Subject 有明确的权限、确认、执行守卫和不可逆规则。

V0.2 将这些决定统一落实到领域模型、消息归属、生命周期、状态转换、时序、Workspace、数据/API 契约描述与验收不变量，并将未决项与建议分开。

### 0.2 证据标签

| 标签 | 含义 |
|---|---|
| 【Owner 已确认】 | Owner Decision Record Supplement 明确记录的决策；按原意落实 |
| 【Owner 已表达·边界未定】 | Owner 已表达方向或结果，但细节没有被明确回答；不得扩大解释 |
| 【设计候选】 | 为使领域描述可读而提出的模型表达；不自动成为产品决策 |
| 【设计假设】 | 当前用于说明概念的假设；需要 Owner 确认后方可成为约束 |
| 【待 Owner 决定】 | 现有证据不足，保留问题，不以推荐方案替代裁决 |
| 【非本任务范围】 | 实现、迁移、协议落地或运行时细节；不得在本任务执行 |

### 0.3 标识符规则

- D-01…D-12 仅表示本轮 Owner Review 聊天决策编号。
- ODC-01…ODC-12 仅表示 V0.1 §14 原始设计决策编号。
- 两组编号不可互换。原始 ODC 的标题、问题和编号保持不变。
- D-01 的 Option A 保留决策补充记录中的映射保留说明；本版不擅自将其登记为原始 ODC-01 已正式关闭。
- 原始 ODC-05、ODC-10、ODC-11、ODC-12 明确保留未决。

## 1. 目标、范围与非目标

### 1.1 目标

1. GoalChat 拥有独立的 GoalDiscussion；GoalDiscussion 与 GoalChat 为一对一关系。
2. 每个 Subject 拥有自己的 SubjectDiscussion；不同探索方向的消息历史互相独立。
3. 每条 Message 在物理上且仅归属于一个 Discussion。
4. Subject 派生关系只表达来源/探索路径，不决定 Discussion 身份、消息归属或历史合并。
5. 明确 GoalDiscussion 与 SubjectDiscussion 的上下文边界。
6. 将 Subject abolished 与 SubjectDiscussion archived 建模为不同实体的不同状态。
7. 对废除操作明确用户权限、二次确认、在途 Execution 守卫、不可逆性和历史保留。
8. Workspace 保持固定三区 Context Panel，Subject 详情通过抽屉/子面板展示。
9. 对 Execution、Output、状态机、时序和验收使用同一套 Discussion 语义。

### 1.2 非目标

- 不定义 GoalChat 自身 Active / Completed / Cancelled 生命周期的新规则。
- 不定义 CUT 交接、跨 GoalChat 发现/复用或全局 Shell 的新契约。
- 不定义移动端。
- 不决定原始 ODC-05 的 GoalDiscussion 历史继承策略。
- 不决定原始 ODC-10 的 Name 所有权细节、ODC-11 的 Vue 生产端策略或 ODC-12 的 Goal 级 member_team。
- 不定义强制 Subject 收敛、自动淘汰、自动废除、自动合并或自动关闭机制。
- 不提供数据库 Migration、可执行 API Schema、代码、协议或部署方案。

## 2. Owner 决策落实摘要

| 聊天决策 | 本版落实 |
|---|---|
| D-01 | 采用一等 Discussion；GoalDiscussion 与 GoalChat 1:1；Message 由 Discussion 拥有。Option A 的映射保留说明仍须保留。 |
| D-02 | 无历史数据，无迁移。 |
| D-03 | 目标模型直接采用新模型；Root Subject 整体废弃，不保留兼容实体、映射层或双模型。 |
| D-04 | 保留 Subject 派生；只表示来源关系。 |
| D-05 | 不同探索方向有独立 Discussion 历史；可引用来源 Subject 的讨论作为上下文；不合并消息历史；最终只有一个结论，但不引入强制收敛机制。 |
| D-06 | Context Panel 固定三区；Subject 详情抽屉/子面板；不增加第四区，不混入 Chat 消息流。 |
| D-07 | queued/running Execution 阻止废除；不自动取消；无在途执行才允许继续。 |
| D-08 | Subject abolished 与 SubjectDiscussion archived 分离。 |
| D-09 | abolished 不可逆；重新探索新建 Subject。 |
| D-10 | 只有用户可废除；AI 只能建议；自动化不能绕过用户确认。 |
| D-11 | 二次明确确认；界面展示不可逆、历史保留、在途限制。 |
| D-12 | 最终 Subject 由用户选择；AI 可比较、推荐、整理；选择不自动废除其他 Subject。 |

## 3. 领域实体与关系

### 3.1 目标模型

~~~mermaid
erDiagram
    GOAL_CHAT ||--|| GOAL_DISCUSSION : owns
    GOAL_CHAT ||--o{ GOAL : contains
    GOAL_CHAT ||--o{ SUBJECT : contains
    SUBJECT ||--|| SUBJECT_DISCUSSION : owns
    SUBJECT o|--o{ SUBJECT : derives_from
    GOAL_DISCUSSION ||--o{ MESSAGE : owns
    SUBJECT_DISCUSSION ||--o{ MESSAGE : owns
    GOAL_DISCUSSION ||--o{ EXECUTION : source_of
    SUBJECT_DISCUSSION ||--o{ EXECUTION : source_of
    GOAL_CHAT ||--o{ OUTPUT : owns
    EXECUTION o|--o{ OUTPUT : produces
    GOAL_DISCUSSION o|--o{ OUTPUT : provenance
    SUBJECT_DISCUSSION o|--o{ OUTPUT : provenance
~~~

图中分别列出 GoalDiscussion 与 SubjectDiscussion；每条 Message 在两类 Discussion 中择一归属，不存在第三种可实例化的通用 Discussion 记录。实际存储形态不在本任务决定。

### 3.2 实体职责

| 实体 | 职责 | 身份与关系 |
|---|---|---|
| GoalChat | Goal 讨论空间聚合根，承载 Goal 与多个探索 Subject | 与唯一 GoalDiscussion 一对一 |
| Goal | GoalChat 内部目标对象，沿用既有五字段及 pending/confirmed 语义；一个 GoalChat 可有关联 Goal 记录，Goal 与 GoalDiscussion 不建立归属 FK，多个 Goal 记录共享该 GoalChat 的 GoalDiscussion | 关系语义沿用 V0.1 §5.3 A4；本版不修改 Goal 字段或生命周期 |
| GoalDiscussion | Goal 层面的讨论历史与上下文边界 | 由 GoalChat 拥有；不属于任何 Subject |
| Subject | 一个探索方向/解决问题的方法 | 属于一个 GoalChat；可记录来源 Subject；派生不是 Discussion 关系 |
| SubjectDiscussion | 一个 Subject 自己的讨论历史 | 与一个 Subject 一对一；拥有该方向的消息 |
| Message | 用户、AI 或协作成员产生的讨论消息 | 必须且仅属于一个 Discussion；归属写入后不可因切换视图而改变 |
| Execution | 由某条 Discussion 中的源消息触发的执行 | 绑定源 Discussion 与源消息；结果回到源 Discussion |
| Output | GoalChat 范围内保留的成果 | GoalChat 是权威 owner；来源 Discussion/Subject 是 provenance，不改变 owner |
| Context Manifest | 一次模型调用实际使用的上下文清单 | 记录所用 Discussion 消息引用；保持不可变调用审计语义 |

### 3.3 Root Subject 的目标模型处置

【Owner 已确认，D-02/D-03】

- 新模型不创建 Root Subject。
- Goal 级讨论由 GoalDiscussion 承担。
- 目标模型不保留 Root Subject 兼容实体、适配/映射层或双模型机制。
- 没有历史数据，因此不设计历史数据迁移。
- 这是目标模型决定，不是当前执行数据库删除或实现改造的授权。

## 4. Discussion 身份、消息归属与上下文边界

### 4.1 Discussion 身份

【Owner 已确认，D-01】

- 一个 GoalChat 对应且仅对应一个 GoalDiscussion。
- 一个 Subject 对应且仅对应一个 SubjectDiscussion。
- 每个 Discussion 有独立持久身份。
- 每条 Message 物理归属于且仅归属于一个 Discussion。
- GoalDiscussion 与 SubjectDiscussion 不共享消息时间线。
- 切换当前 Discussion 只改变当前阅读/写入目标，不改变任何既有消息归属。

**D-01 Option A 保留说明**：决策补充记录明确记录 Owner 在聊天中选择 Option A，并将方向描述为一等 Discussion、GoalDiscussion 与 GoalChat 1:1、Message 由 Discussion 拥有；同时保留“先前助手将选项映射描述为待确认”的注记。V0.2 保留此方向，但不自行消除该映射保留说明。对应原始 ODC-01 的处置见追溯矩阵。

### 4.2 消息写入和读取

【Owner 已确认 + 设计候选】

- 写入请求必须在服务端解析并绑定目标 Discussion。
- 用户消息写入哪个 Discussion，后续 AI/团队回复就归属于该源 Discussion。
- Execution 完成时，回复不得因用户已经切换到另一个 Discussion 而写入当前可见 Discussion。
- Discussion 内消息顺序独立；不同 Discussion 的序号空间不构成共享时间线。
- 不允许通过前端隐藏消息来模拟 Discussion 隔离；读取和模型上下文均必须遵守同一边界。
- 不复制消息正文以制造“继承历史”；跨 Discussion 内容只能以明确引用/上下文引用进入，并保留来源身份。

### 4.3 GoalDiscussion 与 SubjectDiscussion 的上下文边界

- GoalDiscussion 保存 Goal 层讨论历史。
- SubjectDiscussion 保存该 Subject 探索方向自己的讨论历史。
- Subject 派生不会自动继承父 SubjectDiscussion 的消息，也不会将父历史转移到子 Discussion。
- 派生 Subject 可以引用来源 Subject 的讨论作为上下文；引用不改变消息所有权，不将来源消息变成子 Discussion 的消息。
- 不同方向的新消息必须写入各自的 SubjectDiscussion。
- GoalDiscussion 历史是否在 Subject 创建时自动继承、以何种边界呈现，属于原始 ODC-05，仍待 Owner 决定。D-05 关于“来源 Subject 讨论引用”不回答 GoalDiscussion 历史继承问题。

### 4.4 讨论可见性不变量

1. Message.discussion_id 在消息创建时确定且不可变。
2. 每条消息恰属一个 Discussion。
3. Discussion 读取只返回该 Discussion 自己的消息，以及经明确上下文引用获准呈现的来源内容；引用内容不得伪装成本 Discussion 消息。
4. Subject 派生边不能作为消息授权或可见性规则。
5. GoalDiscussion 与任一 SubjectDiscussion 不因同属 GoalChat 而共享消息历史。
6. REST 读取、模型上下文组装、Execution 回复追加必须遵守同一 Discussion 边界。
7. 被归档的 SubjectDiscussion 只读；历史内容仍可追溯。

## 5. Subject 派生与多方向探索

### 5.1 派生关系的含义

【Owner 已确认，D-04/D-05】

Subject 派生关系只表达“此探索方向源自哪个 Subject/方向”的来源关系。它：
- 不创建、复用或决定 Discussion 身份；
- 不决定 Message 的物理归属；
- 不合并父子或兄弟 Subject 的消息历史；
- 不自动继承父 Discussion 的全部上下文；
- 不自动使父 Subject 或其他 Subject 失效。

派生 Subject 创建时拥有自己的 SubjectDiscussion。来源 SubjectDiscussion 可被显式引用为上下文，但被引用的消息仍归属于来源 Discussion。

### 5.2 一个结论与多个探索方向

【Owner 已表达·边界未定，D-05/D-12】

- 派生 Subject 表示用户尝试不同方向解决问题的方法。
- Owner 表达最终只有一个结论；最终 Subject 由用户选择。
- AI 可以比较方向、说明利弊、推荐方向和整理成果。
- AI 不得自行宣布某个 Subject 为最终方向。
- 选择最终方向不自动废除、关闭、合并或淘汰其他 Subject。
- 被放弃方向的 Subject、Discussion、Message、Execution 和 Output 历史仍然保留。
- V0.2 不定义“必须收敛”状态，不增加 converging、selected_final、superseded_by_final 等状态，也不规定自动完成/淘汰时机。
- 最终选择是否需要额外的持久字段、记录形式或审计事件，属于未明确的设计细节；不在本版擅自规定。

### 5.3 重新探索

若 Subject 已为 abolished，不得恢复原 Subject。用户再次探索相同或相近方向时创建新 Subject；新 Subject 可以保留指向原 Subject 的来源关系。原 Subject 及其历史继续保留。

## 6. Execution、Output 与 Discussion

### 6.1 Execution

【设计候选，承接 V0.1 的执行绑定不变量】

- Execution 绑定触发它的源 Discussion 和源 Message。
- Execution 的最终回复归属于源 Discussion，而不是完成时用户正在查看的 Discussion。
- GoalDiscussion 发起的 Execution 不属于任何 Subject；SubjectDiscussion 发起的 Execution 属于该 Subject 的讨论语境。
- 同一 Subject 的 queued/running Execution 是废除守卫的判定对象；判定必须覆盖该 SubjectDiscussion 关联的在途 Execution。
- 既有 Execution 的 fencing、lease、claim generation、唯一最终回复、重试、取消、预算和审计不变量不因本次领域模型修订而被重新定义。
- Goal 级 member_team 是否允许，保留为原始 ODC-12；本版不预设允许或禁止。

### 6.2 Output

【设计候选，延续 V0.1 的归属原则；精确契约仍需后续设计】

- Output 的权威 owner 仍为 GoalChat。
- Output 来源 Discussion / Subject 是来源追溯信息，不改变 Output owner。
- Subject 被废除不删除、不转移其历史 Output。
- Output 与 Execution 的具体基数、GoalDiscussion 来源 Output 的字段空值规则、跨 Subject 引用与采纳的精确契约，若超出既有已批准补遗，均不在本任务扩大定义；应按既有 Output 权威文档核对。
- 本版不授权变更 Output schema 或 API。

### 6.3 历史保留

Subject 废除不删除或清理：SubjectDiscussion 及其 Message；历史 Execution 及 Context Manifest；已产生的 Output 与 provenance；来源 Subject/Discussion 引用关系。

## 7. Subject 与 SubjectDiscussion 生命周期

### 7.1 状态分离

【Owner 已确认，D-08/D-09】

| 实体 | 状态 | 含义 |
|---|---|---|
| Subject | active | 探索方向仍存在，可按权限继续讨论 |
| Subject | abolished | 用户已废除该探索方向；不可恢复 |
| SubjectDiscussion | active | 该 Subject 的讨论可写 |
| SubjectDiscussion | archived | 讨论已归档，只读 |

abolished 是 Subject 状态；archived 是 SubjectDiscussion 状态。二者不能合并为一个字段或一个实体状态。

### 7.2 Subject 状态转换

~~~mermaid
stateDiagram-v2
    [*] --> active
    active --> abolished: 用户二次确认且无 queued/running Execution
    abolished --> [*]
    note right of abolished
      不可逆终态
      不允许恢复原 Subject
      重探索需创建新 Subject
    end note
~~~

禁止 abolished → active。 不定义由 AI、Worker、定时任务或自动化流程触发的废除转换。

### 7.3 SubjectDiscussion 状态转换

~~~mermaid
stateDiagram-v2
    [*] --> active
    active --> archived: 所属 Subject 成功废除
    archived --> [*]
    note right of archived
      只读；保留全部历史
      不因新 Subject 创建而恢复
    end note
~~~

Subject 成功废除时，其 SubjectDiscussion 同步归档。归档不是删除，归档也不代表 Subject 本身的 abolished 状态。

### 7.4 废除转换守卫

废除必须同时满足：

1. 发起者是用户本人，且具备该 Subject 的操作权限。
2. 用户已经看到后果说明，并完成第二次明确确认。
3. Subject 当前为 active。
4. 该 Subject 不存在状态为 queued 或 running 的 Execution。

若存在 queued/running Execution：
- 废除请求必须被拒绝；
- 不自动取消 Execution；
- 不将 Execution 状态改为 cancelled；
- 不改变 Subject 或 SubjectDiscussion 状态；
- 向用户说明存在在途 Execution，用户需按独立的既有流程处理后再发起废除。

无 queued/running Execution 时，废除可以继续。Subject 与 SubjectDiscussion 的状态更新应作为同一领域操作完成；具体事务/存储实现属于实现设计。

### 7.5 废除权限与自动化边界

- 只有用户能执行废除。
- AI 可以建议废除并给出理由、影响分析。
- AI 不得直接调用废除动作或替用户确认。
- Worker、自动化流程、计划任务、工具调用不得绕过用户二次确认。
- 任何“用户授权 AI 自动管理 Subject”的泛化授权都不能替代本次废除操作的明确确认。

### 7.6 二次确认 UI 最低信息

确认界面必须明确展示：
1. 此操作不可逆，原 Subject 不能恢复。
2. 该 Subject 的 SubjectDiscussion 将变为 archived / 只读。
3. 历史消息、Execution、Output 将保留，不会因废除而删除。
4. 若存在 queued/running Execution，操作会被拒绝，且系统不会自动取消这些 Execution。

确认按钮应表达明确的废除意图；普通关闭弹窗、切换 Subject 或 AI 建议均不构成确认。

## 8. Workspace 与 Context Panel

### 8.1 固定三区

【Owner 已确认，D-06】

Context Panel 保持固定三区，不增加第四个区域。Subject 详情不改变这三个区域的顶层结构。

### 8.2 Subject 详情

用户从 Subjects 区域的 Subject 条目打开抽屉或子面板。该详情承载 Overview、Domain Context、Outputs。这些内容属于 Subject 详情，不是新增的第四个 Context Panel 区域，也不进入 Chat 消息流。

### 8.3 GoalDiscussion / SubjectDiscussion 上下文边界

- 当前 Chat 主时间线始终对应一个明确 Discussion。
- 当前为 GoalDiscussion 时，标题和上下文明确标识为 Goal 层讨论；Subjects 区域呈现 Subject 导航。
- 当前为 SubjectDiscussion 时，标题和上下文明确标识对应 Subject；消息流只写入该 SubjectDiscussion。
- 打开 Subject 详情抽屉不改变当前 Discussion，不隐式切换消息流。
- 点击 Subject 导航项才切换到该 SubjectDiscussion；切换时标题、消息流、输入目标和 Panel 当前项同步更新。
- Subject 详情与 Chat 消息流分离；详情内容不作为伪造的 Chat 消息插入时间线。
- GoalDiscussion 的讨论上下文不能因查看 Subject 详情而被误认为 SubjectDiscussion 历史。

### 8.4 交互结构示意

~~~text
Goal-chat Workspace
┌──────────────────────────────────┬──────────────────────────────┐
│ 当前 Discussion                  │ Context Panel（固定三区）    │
│                                  │                              │
│ GoalDiscussion 或                │ 1. Goal                      │
│ 某一个 SubjectDiscussion         │ 2. Subjects                  │
│                                  │ 3. 待用户处理事项            │
│                                  │                              │
│ 消息时间线                       │ Subject 条目可打开详情抽屉   │
│                                  │   ├─ Overview                │
│                                  │   ├─ Domain Context          │
│                                  │   └─ Outputs                 │
│ 输入框                           │                              │
└──────────────────────────────────┴──────────────────────────────┘
~~~

## 9. 交互时序

### 9.1 切换 Subject Discussion

~~~mermaid
sequenceDiagram
    actor User
    participant UI as Workspace
    participant API as Domain API
    User->>UI: 选择 Subject S
    UI->>API: 读取 S 的 SubjectDiscussion
    API->>API: 校验 S 属于当前 GoalChat 且可访问
    API-->>UI: Discussion 元数据与该 Discussion 消息
    UI->>UI: 原子更新标题、消息流、输入目标、Panel 高亮
    User->>UI: 发送新消息
    UI->>API: 写入当前 SubjectDiscussion
    API->>API: 将 Message 绑定到该 Discussion
    API-->>UI: 返回已归属的 Message
~~~

### 9.2 Execution 完成时用户已切换 Discussion

~~~mermaid
sequenceDiagram
    participant User
    participant UI as Workspace
    participant API as Domain API
    participant Worker
    User->>UI: 在 Discussion A 发送消息
    UI->>API: 创建 Message A / Execution A
    API->>Worker: 调度 Execution A（source=A）
    User->>UI: 切换到 Discussion B
    UI->>API: 读取 Discussion B
    Worker->>API: 完成 Execution A
    API->>API: 将回复追加到源 Discussion A
    Note over API,UI: 不向当前可见的 B 写入 A 的回复
    UI-->>User: A 的历史在重新打开 A 时可见
~~~

### 9.3 Subject 废除

~~~mermaid
sequenceDiagram
    actor User
    participant UI as Workspace
    participant Domain as Domain Service
    User->>UI: 请求废除 Subject S
    UI->>Domain: 获取 S 与在途 Execution 摘要
    Domain-->>UI: S 状态、queued/running 检查结果
    UI-->>User: 展示不可逆、历史保留、在途限制
    User->>UI: 二次明确确认
    UI->>Domain: 提交废除确认
    Domain->>Domain: 再次校验用户权限与 queued/running 守卫
    alt 存在 queued/running Execution
        Domain-->>UI: 拒绝；不取消 Execution；状态不变
    else 无在途 Execution
        Domain->>Domain: Subject=abolished
        Domain->>Domain: SubjectDiscussion=archived
        Domain-->>UI: 废除成功；历史保留
    end
~~~

## 10. 状态转换与不变量汇总

| 编号 | 不变量 |
|---|---|
| I-01 | 每个 GoalChat 恰有一个 GoalDiscussion。 |
| I-02 | 每个 Subject 恰有一个独立 SubjectDiscussion。 |
| I-03 | 每条 Message 恰属于一个 Discussion；消息归属不可因切换改变。 |
| I-04 | Subject 派生关系不决定 Discussion 身份、消息归属或历史合并。 |
| I-05 | 不同 SubjectDiscussion 的新消息历史相互独立。 |
| I-06 | 来源 Discussion 内容只能以显式上下文引用进入，不能伪装成本 Discussion 消息。 |
| I-07 | GoalDiscussion 历史继承策略保持 ODC-05 未决。 |
| I-08 | Execution 的回复必须回到其源 Discussion。 |
| I-09 | Output 的 GoalChat owner 与来源 provenance 分离。 |
| I-10 | Subject abolished 与 SubjectDiscussion archived 是不同实体状态。 |
| I-11 | 存在 queued/running Execution 时不得废除 Subject，且不得自动取消 Execution。 |
| I-12 | 废除只由用户在二次确认后执行；AI/自动化不能代行。 |
| I-13 | abolished 不可逆；重探索必须创建新 Subject。 |
| I-14 | 废除保留消息、Execution、Manifest、Output 和来源追溯。 |
| I-15 | 用户选择最终 Subject；选择不自动废除其他 Subject。 |
| I-16 | Context Panel 固定三区；Subject 详情通过抽屉/子面板展示。 |
| I-17 | GoalDiscussion 与 SubjectDiscussion 的上下文、消息时间线和输入目标明确区分。 |

## 11. API 与数据契约描述（非实现规格）

### 11.1 概念数据关系

| 概念 | 逻辑约束 | 备注 |
|---|---|---|
| GoalDiscussion | GoalChat 一对一 | 不依附 Root Subject |
| SubjectDiscussion | Subject 一对一 | 每个探索方向独立 |
| Message | 必须关联一个 Discussion | 不再以共享 MainConversation + SubjectId 组合表达消息归属 |
| Subject derivation | Subject 到 Subject 的来源引用 | 不建立 Discussion 父子身份 |
| Execution | 绑定 source Discussion + source Message | 回复回到源 Discussion |
| Output | 归属 GoalChat，来源 Discussion/Subject 可追溯 | 具体字段形态仍需后续设计核对 |

### 11.2 读写契约

- 读取消息时，调用方必须明确目标 Discussion；服务端验证该 Discussion 属于当前 GoalChat 且调用者有权访问。
- 写入消息时，服务端绑定 Discussion 身份；客户端不能通过传入任意 Subject lineage 来改变消息归属。
- Execution 创建时固定源 Discussion 与源消息；用户切换 Discussion 不影响 Execution。
- Execution 完成追加回复时使用固定源 Discussion，不使用客户端当前选择。
- Subject 废除动作必须包含用户发起身份与二次确认事实；AI/自动化身份不能满足该授权条件。
- 废除服务端必须检查 Subject 关联的 queued/running Execution；检查失败即拒绝，不能隐式取消。
- 详情抽屉读面与 Chat 消息读面分离；打开详情不产生消息写入或 Discussion 切换。

### 11.3 端点与 Schema 的边界

本版只描述语义级契约，不给出可执行 OpenAPI、数据库列清单、Migration 顺序、具体 HTTP 路径、错误码或协议版本。V0.1 中的 API/Schema 片段仅是旧候选，不因本版引用而成为实现要求。精确 API/数据模型需要在后续获授权的设计任务中结合权威协议和 Owner 决策制定。

## 12. 验收场景

| ID | 场景 | 通过条件 |
|---|---|---|
| AC-01 | 创建 GoalChat | 创建 GoalChat 时存在其唯一 GoalDiscussion；不创建 Root Subject。 |
| AC-02 | 创建 Subject | 新 Subject 有独立 SubjectDiscussion；不复用 GoalDiscussion 或其他 SubjectDiscussion。 |
| AC-03 | 多方向探索 | 从 Subject A 派生 Subject B 后，B 有自己的讨论历史；A 的消息仍归属 A。 |
| AC-04 | 来源上下文引用 | B 可引用 A 的讨论作为上下文；引用内容仍标识来源 A，不成为 B 的新消息。 |
| AC-05 | 消息写入 | 用户在 B 发送消息，只写入 B 的 SubjectDiscussion。 |
| AC-06 | 异步回复 | 在 A 发起 Execution 后切换到 B；A 的回复仍写回 A。 |
| AC-07 | Goal 历史继承 | 不将 GoalDiscussion 自动继承规则写成已决策；ODC-05 保持待 Owner。 |
| AC-08 | 最终方向选择 | AI 可比较/推荐；最终 Subject 由用户选择。 |
| AC-09 | 选择最终方向 | 用户选择一个最终方向后，其他 Subject 不被自动废除、关闭、合并或淘汰。 |
| AC-10 | 废除权限 | AI、Worker、自动化流程不能自行废除 Subject。 |
| AC-11 | 废除二次确认 | 确认前展示不可逆、历史保留和在途 Execution 限制；无二次确认不得废除。 |
| AC-12 | 在途执行守卫 | 存在 queued/running Execution 时拒绝废除，不自动取消，Subject/Discussion 状态不变。 |
| AC-13 | 无在途执行废除 | 无 queued/running Execution 且用户二次确认后，Subject=abolished，SubjectDiscussion=archived。 |
| AC-14 | 历史保留 | 废除后历史 Message、Execution、Manifest、Output 均可追溯。 |
| AC-15 | 不可逆 | 已 abolished Subject 不可恢复；重新探索创建新 Subject。 |
| AC-16 | Workspace | Context Panel 固定三区；Subject 详情在抽屉/子面板内；不进入 Chat 消息流。 |
| AC-17 | 上下文隔离 | GoalDiscussion 与 SubjectDiscussion 的消息时间线、输入目标和上下文身份清晰区分。 |
| AC-18 | Root Subject 退役 | 目标模型无 Root Subject、无兼容实体、无映射层、无双模型。 |

## 13. 原始 ODC 未决项与处理状态

- ODC-01：D-01 已表达一等 Discussion 方向，但 Option A 映射保留说明尚未消除；不标记为无条件关闭。
- ODC-02、ODC-03：在“无历史数据、无迁移、目标模型不保留 Root Subject”的新前提下，原有存量处置/迁移选项不再适用；按矩阵记录为由 Owner 决策解决/不适用，不保留 legacy_root 目标模型。
- ODC-04：Subject 派生保留，语义限定为来源关系。
- ODC-05：GoalDiscussion 历史是否继承到新 Subject，仍未决。
- ODC-06：方案 A 已由 D-06 明确选择。
- ODC-07、ODC-08、ODC-09：废除守卫、状态分离和不可逆性已明确。
- ODC-10、ODC-11、ODC-12：仍未决。

## 14. 待 Owner 决定的问题

### OQ-01 — D-01 Option A 映射保留说明

决策补充记录一方面记载 Owner 选择 Option A，另一方面保留“此前助手将选项映射描述为待确认”的注记。V0.2 已按一等 Discussion 方向设计，但是否将其视为原始 ODC-01 的 Option A 正式裁决，仍需 Owner 明确确认。

### OQ-02 — 原始 ODC-05：GoalDiscussion 历史继承

新 Subject 创建时，是否应继承 GoalDiscussion 的历史、继承到何种边界、如何在 UI/模型上下文中展示？D-05 关于引用来源 SubjectDiscussion 的表达不回答这个问题。

### OQ-03 — 原始 ODC-10：Name 所有权

提议接受创建后是否自动将 Subject Name 设为用户控制？Goal Name 是否适用同一规则？保持原始问题开放。

### OQ-04 — 原始 ODC-11：Vue 生产端策略

Vue 生产前端应冻结 Goal-chat 新功能仅修关键缺陷，还是同步实现新交互？本版不替 Owner 选择。

### OQ-05 — 原始 ODC-12：Goal 级 member_team

GoalDiscussion 是否允许 member_team？本版不预设允许或禁止。

### OQ-06 — “最终只有一个结论”的产品表达

Owner 已表达最终只有一个结论，且最终 Subject 由用户选择；但是否需要显式持久化“最终选择”、是否允许用户更改选择、如何表达尚未选定状态，均未得到明确回答。本版不创建强制收敛状态机，也不规定其他 Subject 的自动状态变化。

## 15. 修订影响与后续边界

- 本版替代 V0.1 作为本轮设计复审候选，但 V0.1 文件与 Blob 保持不变。
- 本版不修改 UI 交互规范 V1.0、独立领域模型、消息可见性契约、Execution/Output 补遗或其他权威文档。
- 这些文档之间仍需在 Owner 验收后由独立授权的规范修订任务统一处理。
- 任何数据库/API/协议/代码实现、数据删除、迁移或双端策略执行，均不在本任务授权范围。
- ODC-05/10/11/12 与 OQ-01/OQ-06 等问题必须在 Owner 回答后另行修订，不得由实现团队自行解释。

## 16. V0.2 自检状态

- [x] 一等 Discussion、消息物理归属和 Goal/Subject 边界统一。
- [x] Root Subject 旧模型整体从目标模型移除；不设计迁移或兼容层。
- [x] Subject 派生只表达来源，不决定 Discussion 身份/消息归属。
- [x] 多方向探索的独立历史、引用语义和用户最终选择规则统一。
- [x] 未引入强制收敛、自动淘汰、自动废除、自动合并或自动关闭。
- [x] Subject abolished 与 SubjectDiscussion archived 分离。
- [x] queued/running Execution 阻断废除，不自动取消。
- [x] 废除不可逆、用户专属、二次确认、历史保留。
- [x] Workspace 固定三区，Subject 详情抽屉/子面板。
- [x] 状态图、时序图、数据契约和验收场景已按同一语义修订。
- [x] 原始 ODC-05/10/11/12 保持未决。
- [ ] 独立设计复审完成（由非作者完成，另见复审请求与状态报告）。
- [ ] Owner 设计验收完成。

**最终状态：V0.2 设计候选提交独立复审；不构成任何实现授权。**
