# React 前端核心页面线框与交互说明 V0.2

- 日期：2026-12-26（2026-12-27 同步 Owner AI Chat Scope 澄清）
- 状态：**PAUSED（[DEV-决策-031](../开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)，2026-12-27：React 前端线暂停，ai-pm-frontend 回归唯一主线前端）**/ 原 DESIGN CANDIDATE · 待独立 UX 评审与 Owner 验收（评审随暂停令冻结）
- 任务：DEV-TASK-166
- Owner 澄清来源：[Issue #55 评论（2026-12-27 AI Chat Scope）](https://github.com/Idevance/dev-ai-om/issues/55#issuecomment-8106362634)
- 主设计：[React 前端原生交互模型与体验方向 V0.2](React前端原生交互模型与体验方向-V0.2.md)
- 上位约束：DEV-决策-020、HCI-01 Goal-chat UI 交互规范 V1.0

本文定义关键页面的信息层级与操作，不规定像素尺寸或组件库。所有页面遵循服务端授权与数据为权威的原则。

## 0. 全局 Shell（所有页面共同外框）

以下是全局空间结构；后续各页面线框描述的都是 Main Area 内部内容，不代表省略或取消其他持久区域。

~~~text
┌────────────────────────────────────────────────────────────────────────────┐
│ TopBar: Idevance / Product selector / Account                              │
├──────────┬───────────────────────┬──────────────────────┬───────────────────┤
│ Navigation│ Main Area            │ AI Chat (independent)│ Context Panel     │
│ Overview  │ Product pages /      │ Scope = Product or   │ Context           │
│ Goal-chat │ Product Goal-chat /  │ independent Project  │ Sources           │
│ Inbox     │ Inbox / Execution /  │ (mutually exclusive) │ Results           │
│ Execution │ Resources / Settings │ Scope selector first │ Actions           │
│ Resources │                       │                      │ History Drawer    │
└──────────┴───────────────────────┴──────────────────────┴───────────────────┘
~~~

行为：
- 四区均属于 V1 Shell；Shell 区域不是额外的产品 IA 导航项。
- AI Chat 是持久、独立入口，不是 Goal-chat Discussion；其会话 Scope 为 Product 或独立 Project（互斥，创建后不可变，见 §0.1）。Goal-chat 位于 Main Area，保持 HCI-01 既有交互规则；AI Chat 不承载 Goal-chat 会话。
- Context Panel 对应 AI Chat 当前 Scope 的会话；Goal-chat 内部 Subject Workspace 只属于当前 Goal-chat Main Area。
- Focus Mode 临时扩大 Main Area，退出后恢复四区；不得丢失 Scope 选择、Conversation、Context 或未保存工作。
- 窄屏可折叠区域，但不得混合不同 Scope（AI Chat 的 Product / 独立 Project）或不同入口（AI Chat / Goal-chat）的会话，且必须保留当前 Scope 标识。

### 0.1 AI Chat — Scope 选择、切换、历史恢复与未连接状态

Scope 选择（未选 Scope 或新建会话时）：

~~~text
┌────────────────────────────────────────────────────────────┐
│ AI Chat · 选择会话 Scope                                    │
├────────────────────────────────────────────────────────────┤
│ Product                                                    │
│ [当前用户可访问的 Product 列表 ▾]                          │
│                                                            │
│ Independent Project（仅限无 Product 关联的 Project）       │
│ [符合条件的独立 Project 列表 ▾]                            │
│ ※ 有 Product 关联的 Project 不在此列出，不可选             │
├────────────────────────────────────────────────────────────┤
│ [取消]                                       [开始会话]    │
└────────────────────────────────────────────────────────────┘
~~~

行为：
- Scope 必须显式选择；不自动选择任何 Product / Project，不创建无 Scope 的会话。
- 选择器分组呈现 Product 与符合条件的独立 Project；有 Product 关联的 Project 不得作为独立 Project Scope 出现。
- Scope 在会话创建时确定且永久不可变；会话的消息、历史、Context / Sources / Results / Actions 均归属原始 Scope。

历史与恢复：

~~~text
┌────────────────────────────────────────────────────────────┐
│ AI Chat · 历史                          [History Drawer ▾] │
├────────────────────────────────────────────────────────────┤
│ [Product] Alpha 平台        · 2026-12-26 · 会话标题…        │
│ [Project] tools-repo（独立）· 2026-12-25 · 会话标题…        │
│ [Product] Alpha 平台        · 2026-12-24 · 会话标题…        │
└────────────────────────────────────────────────────────────┘
~~~

行为：
- 每条会话（当前与历史）必须可见标识其原始 Scope。
- 从历史恢复会话时，继续使用其创建时的原始 Scope 与上下文；不得迁移、重指派或按当前选择改写。
- 切换当前 Scope 选择只改变新建会话的目标，不修改任何既有会话的 Scope 或内容。
- Product-bound 会话可讨论该 Product 及其下属全部 Project；引用或讨论某个下属 Project 不改变会话 Scope，也不把会话呈现为该 Project 的会话。

未连接 / 不可用状态：
- AI Chat 后端能力未接通或服务不可用时，显示 Not connected / Unavailable / Degraded，并说明状态依据；不伪造已发送、已回复或流式状态。
- 输入区在不可发送时禁用或明确提示原因；重试路径明确；恢复后以服务端权威数据重建会话列表与上下文。
- 不显示未经传输契约支持的 token streaming；状态未知时如实标为 Unknown。

## 1. Product Overview

~~~text
┌──────────────────────────────────────────────────────────────┐
│ Idevance       Product: [当前 Product ▾]              Account │
├──────────────┬───────────────────────────────────────────────┤
│ Overview     │ Product Overview                              │
│ Goal-chat    │                                               │
│ Inbox        │  NEEDS YOUR ATTENTION                          │
│ Execution    │  ┌─────────────────────────────────────────┐  │
│ Resources    │  │ 原因 · 来源 · 需要的动作 · 真实期限       │  │
│              │  └─────────────────────────────────────────┘  │
│ Settings     │                                               │
│              │  CONTINUE GOAL-CHAT                            │
│              │  最近讨论 · 当前 Subject · 继续入口            │
│              │                                               │
│              │  ACTIVE WORK                                  │
│              │  Product-owned Task / WorkPackage 摘要         │
│              │                                               │
│              │  RECENT OUTCOMES                               │
│              │  有来源的结果和交付                            │
│              │                                               │
│              │  RESOURCES AVAILABILITY                        │
└──────────────┴───────────────────────────────────────────────┘
~~~

行为：
- 默认进入当前 Product Overview；切换 Product 后明确更新上下文。
- Needs your attention 只显示当前用户有权看到的服务端投影，不推断其一定可回复。
- Continue Goal-chat 进入既有 Goal-chat，不创建新 Goal-chat 或 Subject。
- Active Work 不把 Task、Run、Delivery、Review 合并为单一状态。
- Recent Outcomes 必须有可追溯来源。
- 每个区块分别支持 Loading / Empty / Unavailable / Degraded。

## 2. Goal-chat — 初始状态

~~~text
┌──────────────────────────────────────────────────────────────┐
│ Goal-chat                                      Product: [..]  │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│                   讨论从这里开始                              │
│                                                              │
│       用户自然语言输入；不要求先填写 Goal / Subject           │
│                                                              │
│                                                              │
├──────────────────────────────────────────────────────────────┤
│  输入想法、问题或目标…                              [Send]   │
└──────────────────────────────────────────────────────────────┘
~~~

行为：
- 初始只显示 Conversation，不显示 Goal Header 或 Subject Workspace。
- 输入可为空；发送前允许编辑。
- 发送后先显示 Submitting；只有服务端接受后才显示 Accepted / execution reference。
- 不显示未经传输契约支持的 token streaming。
- LLM 的 Goal 草稿与正式 Confirmed Goal 必须视觉区分；确认是明确的人类动作。

## 3. Goal-chat — Root Subject 已确认

桌面端在 Goal-chat 内部采用 HCI-01 的双区域结构：Conversation 是主区域，Subject Workspace 是辅助区域。Subject tree 通过当前 Subject 选择器按需展开，不占据第三个固定栏。

~~~text
┌──────────────────────────────────────────────────────────────────────┐
│ Goal: [简洁 Goal 标题]                                [返回 Goal ↩]  │
│ Subject: [Root Subject ▾]                                            │
├──────────────────────────────────────────────┬───────────────────────┤
│ Conversation                                  │ Subject Workspace    │
│                                               │ [Overview]           │
│ 当前 Subject 的可见讨论历史                   │ [Domain Context]     │
│                                               │ [Outputs]            │
│ User / Team / Structured response             │                       │
│                                               │ 当前 Subject 的信息   │
│                                               │                       │
│                                               │                       │
│                                               │                       │
├──────────────────────────────────────────────┤                       │
│ 输入消息…                              [Send] │                       │
└──────────────────────────────────────────────┴───────────────────────┘
~~~

行为：
- Goal Header 点击后返回 Root Subject 的可见历史、输入上下文和 Workspace。
- Subject 选择器展开轻量父子树；不展示虚构 Branch 或内部 ID。
- Workspace 与 Conversation 同步当前 Subject；查看 Workspace 内容不改变 Subject。
- 初始未确认 Root Subject 时不显示 Workspace。
- 小屏下 Workspace 改为 Tab/抽屉/独立页面，不压缩为窄列。

## 4. Goal-chat — Child Subject 视图

~~~text
┌──────────────────────────────────────────────────────────────────────┐
│ Goal: [简洁 Goal 标题]                                [返回 Goal ↩]  │
│ Parent: [直接父 Subject 标题] ← 可点击    Subject: [Child B ▾]      │
├──────────────────────────────────────────────┬───────────────────────┤
│ Conversation                                  │ Subject Workspace    │
│                                               │ [Overview]           │
│ 当前 Child B 的可见讨论历史                   │ [Domain Context]     │
│                                               │ [Outputs]            │
│ 只显示 Fork 边界内的祖先历史                  │                       │
│ + 当前 Child B 自己的后续消息                 │ 当前 Child B 的信息   │
│                                               │                       │
│                                               │                       │
├──────────────────────────────────────────────┤                       │
│ 输入消息…                              [Send] │                       │
└──────────────────────────────────────────────┴───────────────────────┘
~~~

行为：
- 当前 Child 标题只在当前 Subject 选择器显示；Conversation 导航区域显示可点击的直接 Parent Subject 入口，不重复显示当前 Child 标题。
- 多层派生时 Parent 入口必须指向直接父 Subject，而不是 Root。
- Subject 选择器展开轻量树，显示真实父子关系。
- Child B 不得显示兄弟 Child A 在共同 Fork 点之后的消息、认知或 Outputs。
- 已启动 Execution 继续归属其 SourceSubjectId；切换后回复仍归属原 Subject。
- Workspace 只显示当前 Child B 自身信息及经明确授权提供的内容。
- 小屏下 Workspace 改为 Tab/抽屉/独立页面。

## 5. Subject 创建确认与创建后选择

创建确认：
~~~text
┌───────────────────────────────────────────────┐
│ 建议创建一个独立讨论方向                       │
│                                               │
│ 标题：[可编辑]                                │
│ 描述：[可编辑]                                │
│                                               │
│ 这代表一个新的探索上下文，不代表方案已获采纳。 │
│                                               │
│ [暂不创建]                         [确认创建]  │
└───────────────────────────────────────────────┘
~~~

创建成功后必须出现第二步：
~~~text
┌───────────────────────────────────────────────┐
│ 新 Subject 已创建                             │
│                                               │
│ 是否现在切换到这个 Subject？                   │
│                                               │
│ [留在当前讨论]                    [现在切换]  │
└───────────────────────────────────────────────┘
~~~

行为：
- 未经明确确认不得创建。
- 创建失败保留用户修改过的标题/描述，允许重试或取消。
- 创建成功后不得自动切换。
- 留在当前讨论时，新 Subject 保留在导航中，当前上下文不变。
- 现在切换时 Conversation、输入框和 Workspace 原子性同步到新 Subject。

## 6. Subject Workspace

### Overview
- 讨论目的、范围、当前状态、主要结论、未解决问题。
- 不重复 Domain Context 与 Outputs 的详细内容。
- 明确区分 LLM 工作摘要与已确认 Goal。

### Domain Context
- Subject 工作认知：默认摘要，可展开；明确标注为 LLM 维护的工作认知。
- 正式领域对象：显示权威领域、对象身份、来源和版本；只能打开详情，不在 Goal-chat 内修改。
- 刷新：只有后端提供权威对象、版本比较和受影响内容时才显示真实刷新结果。缺少契约则显示 Not available / Contract pending，不做本地推断。

### Outputs
- 只显示当前 Subject 自身 Outputs 或经明确授权提供给当前 Subject 的 Outputs。
- 每项显示标题、摘要、来源 Subject、来源 Message、版本/成熟度。
- 查看、引用、保留、采纳是不同动作；只有用户明确采纳才可表述为当前 Subject 已接受结论。
- 不因 Goal-chat 相同而自动共享兄弟 Subject 的 Outputs。

## 7. Harness Inbox — 列表与详情

列表：
~~~text
┌──────────────────────────────────────────────────────────────┐
│ Harness Inbox                         [筛选 ▾] [刷新]        │
├──────────────────────────────────────────────────────────────┤
│ Needs your response                                          │
│ ┌──────────────────────────────────────────────────────────┐ │
│ │ 原因标签 · 请求摘要 · 来源 Task/Project                  │ │
│ │ 真实 deadline（若有） · 当前可处理/仅可查看               │ │
│ └──────────────────────────────────────────────────────────┘ │
│ Waiting / Approval / External dependency 等分组              │
└──────────────────────────────────────────────────────────────┘
~~~

详情：
~~~text
┌──────────────────────────────────────────────────────────────┐
│ 请求标题                                  [返回 Inbox]       │
├──────────────────────────────────────────────────────────────┤
│ 为什么需要人处理                                             │
│ 请求全文 / 来源 / Task / Run / Project / 历史                 │
│ 权限与真实 deadline                                          │
├──────────────────────────────────────────────────────────────┤
│ 回复或决策输入                                               │
│ [自然语言/协议要求的结构化字段]                              │
│                                          [提交响应]           │
└──────────────────────────────────────────────────────────────┘
~~~

行为：
- interaction_required、waiting、approval 不能被误画为同一种动作。
- 120 秒规则仅适用于正式决策规定的人工介入类型；具体显示以服务端 deadline 为准。
- Approval 不继承普通 interaction 倒计时；Waiting 的 since 不等于 deadline。
- 可见不代表可回复；无权用户只能查看允许披露的内容，不显示可提交控件。
- 提交必须幂等；403、409、网络失败时保留草稿，不自动重放。
- 审批明确显示影响、决策主体和不可逆性；不提供未经授权的批量审批。

## 8. Execution — 列表与详情

列表：
~~~text
┌──────────────────────────────────────────────────────────────┐
│ Execution                            [Project filter ▾]     │
├──────────────────────────────────────────────────────────────┤
│ Product Task / WorkPackage                                    │
│ Task title · Task state · Project · updated                  │
│                                                               │
│ Run summary (if available)                                    │
│ Run state · Agent · last event                                │
└──────────────────────────────────────────────────────────────┘
~~~

详情：
~~~text
┌──────────────────────────────────────────────────────────────┐
│ Task 标题                                  [返回列表]        │
├──────────────────────────────────────────────────────────────┤
│ Task state        Delivery state        Review / Acceptance   │
│                                                               │
│ Runs                                                          │
│ ┌──────────────────────────────────────────────────────────┐ │
│ │ Run display label · state · agent · timestamps           │ │
│ └──────────────────────────────────────────────────────────┘ │
│                                                               │
│ Evidence: Events / Logs / Artifacts / Commits / Collaboration │
│ Authorization / Continuation (only if supported and allowed) │
└──────────────────────────────────────────────────────────────┘
~~~

行为：
- Task 与 Run 分开；Delivery 与 Review/Acceptance 另行呈现。
- 只显示 API 有权返回的 Product Task / WorkPackage 和项目范围数据。
- 不在客户端枚举项目拼接全局 Task，不合并项目事件为一致性虚假的 Product Timeline。
- Retry / Cancel / Continue 只有在真实 API 与权限明确时才显示。
- 任何动作状态以服务端确认更新；提交成功不等于执行完成。

## 9. Resources

~~~text
┌──────────────────────────────────────────────────────────────┐
│ Resources                              [Project filter ▾]     │
├──────────────────────────────────────────────────────────────┤
│ KB                       Status not verified / Mapping pending      │
│ PC                       Not connected / Mapping pending      │
│ ProjC                    Not connected / Mapping pending      │
│                                                               │
│ Current implementation capabilities                          │
│ Project Knowledge       Available / read-only                 │
│ Cognition               Available / read-only                 │
│ Project Goal            Available / read-only                 │
└──────────────────────────────────────────────────────────────┘
~~~

行为：
- KB / PC / ProjC 是 DEV-决策-020 D20-3 的产品目标分类，不得在缺少当前 provider 证据时标成 Connected。
- Project Knowledge / Cognition / Project Goal 只按当前后端能力如实展示，映射待中央架构确认。
- Resources 初期只读，不显示写操作、重建索引、veto、proposal 或 Cognition run-start。
- Empty、Unavailable、Not connected、Mapping pending 必须区分。

## 10. 全局错误与状态

所有页面必须支持并区分：
- Loading / Empty / Unavailable / Not connected / Mapping pending / Degraded / Stale；
- Submitting / Accepted / Running / Completed / Failed / Cancelled / Unknown；
- Forbidden / Conflict / Network unavailable。

状态必须使用文本而非仅颜色。服务端拒绝后保留用户输入；未知状态不得显示为成功。页面刷新和深链接恢复后重新读取权威数据。

## 11. 移动端行为

- 导航使用抽屉；当前任务保持单列。
- Goal-chat Conversation 是主要内容；Subject tree 和 Workspace 分别通过独立抽屉/页面打开。
- Inbox 列表与详情分离为路由；回复草稿在切换前保留。
- Execution 先展示 Task / Run 核心状态，再按需展开证据。
- 不把桌面两栏/三栏缩成狭窄并排区域。
- AI Chat 的 Scope 选择器与历史在窄屏以抽屉/独立页面呈现；会话的原始 Scope 标识不得丢失。

## 12. 评审清单

- [ ] Overview 每项都能继续用户工作，且无虚构 KPI。
- [ ] Goal-chat 初始状态只显示 Conversation。
- [ ] Root / Child Subject 导航与 HCI-01 完全一致。
- [ ] Fork 历史、Execution 归属与 Output 隔离正确。
- [ ] 创建 Subject 必须确认，成功后询问是否切换。
- [ ] Workspace 三个 Tab 同步当前 Subject。
- [ ] Inbox 期限、权限、幂等和冲突处理正确。
- [ ] Execution 不合并不同权威状态或伪造全局时间线。
- [ ] Resources 区分正式目标与当前实现。
- [ ] AI Chat 与 Goal-chat 是分离入口；AI Chat Scope 规则（Product / 独立 Project 互斥、创建后不可变、选择器排除有 Product 关联的 Project）逐项成立。
- [ ] AI Chat 当前与历史会话可见标识原始 Scope；恢复不迁移、不重指派。
- [ ] AI Chat 未连接 / 不可用 / 未知状态诚实呈现，不伪造发送、回复或流式状态。
- [ ] 所有页面覆盖 Empty / Error / Forbidden / Conflict / Unknown。
- [ ] 桌面、平板、手机布局可用且可访问。
