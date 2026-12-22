# HCI-01 Goal-chat 1.0 Alpha — Figma 前端实现准备 V0.2（组件划分 / 状态管理 / API 对接清单）

- 日期：2026-12-22
- 状态：**Draft — V0.2 技术修订候选（含 V0.2.1 复核修订）；待外部独立复核与 Owner 审批；不构成实施授权**
- 复核修订：2026-12-22 自审发现并修正旧条款冲突、Subject select 竞态、Output 归属表述及 DEV-TASK-118 集成门禁；本自审不替代外部独立复核。
- 触发来源：Owner 2026-12-22 指示「基于 HCI-01 Goal-chat Alpha 当前 Figma 设计，开展前端实现准备；先提交组件划分、状态管理设计和 API 对接清单；不擅自增加后端实体或 API」
- 关联任务：[DEV-TASK-116 前端实现](../开发/任务/DEV-TASK-116-HCI-01-Goal-chat-1.0-Alpha-前端实现.md)（本设计的消费方；其 R1–R4 门禁不变）、[DEV-TASK-117 Figma UI 设计](../开发/任务/DEV-TASK-117-HCI-01-Goal-chat-1.0-Alpha-Figma-UI设计.md)、[DEV-TASK-118 Domain Object 可视化](../开发/任务/DEV-TASK-118-HCI-01-Goal-chat-Domain-Object可视化技术预研与实现.md)、DEV-TASK-115（后端，PR #81/#82）
- 设计输入（Figma）：文件 `DODJMSLTQG1fCTOvA0K4jN`（"Idevance — HCI-01 Goal-chat Alpha"），画板 `2:2` Goal-chat / Main Workspace、`2:126` Overlay / Subject created — ask to switch、`2:136` Goal-chat / Child B Active（2026-12-22 经 Figma API 全量抓取）
- Governance repository：`Idevance/dev-ai-om`（V0.2 修订基线 `main@a77159ed23070474b081dbfeee26aca664394311`）
- Last Updated: 2026-12-22

## 1. 目的与范围

本文是 DEV-TASK-116 前端实现派发前的实现准备文档，交付三项：

1. **组件划分**（§5）——Figma 三画板 → ai-pm-frontend 组件树与职责契约；
2. **状态管理设计**（§6）——满足 DEV-TASK-116 D-4 能力要求的状态域划分与核心流程状态机；
3. **API 对接清单**（§7）——组件/交互 → 现有后端 REST 面的逐项映射、错误呈现语义与后端缺口登记。

明确非目标：

- 不新增任何后端实体、表、端点或协议（缺口只登记、不定案——§7.4；后端契约缺口按 TB-006 协议纪律走独立任务）；
- 不改变产品语义、验收基准或 DEV-TASK-116 §4.1 边界（发现冲突只登记上报，见 §4）；
- 不重新设计应用全局布局、登录、全局导航（UI 交互规范 V1.0 §2.3）；
- 不把 Figma 原型交互当作任何验收证据（[集成验收补遗 V0.1](HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md) §5.3）。

本文不授权实施。实施以 DEV-TASK-116 的独立复核 + Owner 审批与派发为门禁。

## 2. 来源与版本披露（认知加载）

制定本文时实际查阅的精确来源：

| 来源 | 版本 / 状态 | 在本文中的用途 |
|---|---|---|
| [HCI-01 开发交付要求与验收标准 V1.0](HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md) | OWNER-AUTHORIZED DEVELOPER HANDOFF（2026-12-21） | 唯一产品验收基准：§3.1–3.10 UX 要求、§5 HCI-01…HCI-24、§6 实现自由度 |
| [HCI-01 UI 交互规范 V1.0](HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) | OWNER-CONFIRMED（2026-12-22） | 产品交互语义权威：双区域、Workspace 页签、Subject 树/切换、Domain Context、AC-UI-01…15、§13 后端依赖边界 |
| [HCI-01 Subject Context 与 Output 引用集成验收补遗 V0.1](HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md) | OWNER-DIRECTED（2026-12-22） | 切换五项统一刷新、IA-01…IA-10、证据纪律 |
| [DEV-TASK-116 前端实现任务契约 V1.0 候选](../开发/任务/DEV-TASK-116-HCI-01-Goal-chat-1.0-Alpha-前端实现.md) | dev-ai-om main（内容最后修订于 `f0cc4d73`；Draft，待独立复核 + Owner 派发） | D-1…D-5 技术决策、R1–R4 次序、§4.1 十一条边界、证据分级 |
| [HCI-01 Domain Object 可视化技术设计与 View-Model 契约 V0.1](HCI-01-Goal-chat-Domain-Object-可视化技术设计与-View-Model-契约-V0.1.md) | PROPOSED（be0b7481，2026-12-22） | 四层架构、View Model 契约、SVG Renderer、夹具服务、§10 后端缺口登记 |
| [S0 API/DTO 契约候选 V0.1](../../result/DEV-TASK-115/S0-API-DTO契约候选-V0.1.md) | 技术参考（V1.0 §7.4；不要求照抄） | 路由/DTO/错误语义参照系 |
| Figma 文件 `DODJMSLTQG1fCTOvA0K4jN` 三画板 | 2026-12-22 经 Figma API 抓取（DEV-TASK-117 交付物，评审未完成） | 视觉/布局表达；**非验收证据** |
| ai-pm 后端实测 | 本地检出 `feat/goal-chat-alpha-subject-adjustments` @ `8c22f543`（PR #82 栈顶，含 PR #81 S1 代码）；`apps/pm-api/src/pm_goal_chat.rs` 路由面 + `crates/pm-application/src/goal_chat/workspace.rs`；**PR #81/#82 均 Open 未合并** | §7 API 对接清单的实测基线；派发前须再次刷新实际状态 |
| ai-pm-frontend 实测 | PR #12（Draft，`feat/goal-chat-alpha-s6-frontend` @ `765d9aa`，base `main@d3ae5f0`，11 文件 +1882）；PR #13（Draft，`feat/goal-chat-domain-object-viz-svg-mvp` @ `3aaa919`，DEV-TASK-118 D2；REST 实测 2026-12-22） | 整改基线与可复用资产盘点 |

认知领域披露：与 DEV-TASK-116 §2 相同——PC（产品认知）目录中尚无 Goal-chat/HCI-01 条目（2026-12-21 核实）；Goal-chat 产品语义以上表 HCI-01 文档链为权威来源。KB/ProjC 与本准备无直接约束对象。

## 3. 输入效力排序

1. **产品语义与验收**：验收标准 V1.0 + UI 交互规范 V1.0 + 集成验收补遗 V0.1（规范优先）。
2. **Figma 三画板**：视觉与布局表达（DEV-TASK-117 交付物）；与规范冲突处登记差异（§4），不自行改语义。
3. **技术参考**：S0 契约候选 + §7.1 实测路由面（实现自由度内可调整，V1.0 §6）。

组件、状态与 API 设计在**语义上以第 1 层为准、在视觉上以第 2 层为准**；第 3 层仅约束对接方式，不约束产品行为。

## 4. 设计—规范差异与 Figma 原型问题登记

### 4.1 设计-规范差异（不阻塞本文三项交付；页签集合以 Owner-confirmed UI V1.0 为准）

| ID | 差异 | 处置立场（实现准备） |
|---|---|---|
| DIF-01 | **Workspace 页签集合**：Figma 四页签表达与 Owner-confirmed UI 交互规范 V1.0 §2.2 不一致 | 以规范为准：仅 Overview / Domain Context / Outputs 三页签；Subjects 树归入 Overview；Goal 置于 Goal Header。此项已由 Owner-confirmed V1.0 定义，不再作为待裁决事项；Figma 画板后续按 DEV-TASK-117 修正。 |
| DIF-02 | **Domain Object 卡位置**：Figma 将「Domain Object 概念预览」卡置于 Overview；规范 §7.2B 将相关领域对象置于 Domain Context 页签 | 同一卡片组件两处可挂载：Overview 挂概念预览（当前后端契约缺口下的唯一合法形态），Domain Context 挂正式对象列表/详情（待 GAP-API-02 契约就绪）；不因位置差异产生两套组件 |
| DIF-03 | **Goal 呈现**：Figma 画板未呈现独立 Goal Header 与「返回 Root」入口；规范 §4 要求 Goal 收缩到顶部 Header + 返回 Goal 主讨论上下文 | 实现需补 Goal Header 交互（返回 Root = 切换回 Root Subject 上下文的入口，走统一切换流程）；Figma 后续画板应补该状态（转 DEV-TASK-117 设计评审，§9 OD-03） |

### 4.2 Figma 原型内部不一致（设计侧待修，不属实现语义）

画板 `2:136`（Child B Active）存在原型文案残留，建议 DEV-TASK-117 设计评审修正（FIG-01…04）：① 右区徽标仍为「方案 A · ACTIVE」（node `2:194`，应为方案 B）；② composer 上下文芯片仍为「发送到：方案 A」（node `2:185`，当前 Subject 已是方案 B）；③ Child A 行标题误植为「方案 B：领域建模」（node `2:218`）；④ ACTIVE 徽标行副注「尚未切换」（node `2:228`，与徽标矛盾）。以上均为画板内文案错误，不影响交互语义与本文组件/状态设计。

## 5. 组件划分（交付物 1）

### 5.1 组件树与 Figma 映射

```text
GoalChatListView（已有，PR #12；§3.1 自然语言入口差距由 R1/D-2 处置，本文不改其契约）
GoalChatWorkbenchView（整改：由 812 行单体拆分为编排容器 + 下列组件）
├─ ConversationPane（左列，Figma 2:15，790px）
│  ├─ ConversationHeader
│  │   ├─ 面包屑「GOAL CHAT / MAIN CONVERSATION」+ 标题/副标题（2:16–2:18）
│  │   ├─ CurrentSubjectBadge「当前 Subject · {title}」（2:20/2:21）
│  │   └─ ParentSubjectBadge「Parent：{parent.title}」（2:22/2:23；Root 无此徽标）
│  ├─ MessageList（2:24–2:42）
│  │   ├─ AssistantMessageBubble（团队回复；proposal 卡片仅由真实 team_reply 内容渲染）
│  │   └─ UserMessageBubble
│  ├─ CurrentContextLine「Root Subject → {title}（当前）…」（2:45/2:46）
│  └─ MessageComposer（2:47–2:55）
│      ├─ 输入区（draft）
│      ├─ ContextChip「发送到：{当前 Subject 标题}」（2:50/2:51）
│      ├─ 引用上下文按钮（2:52；Alpha 最小实现=发现/引用入口，HCI-14/15）
│      └─ 发送按钮（sending/终态禁用态）
├─ WorkspacePane（右列「成果工作区」，Figma 2:56，584px）
│  ├─ WorkspaceHeader（标题 + SubjectActiveBadge「{title} · ACTIVE」2:59/2:60）
│  ├─ WorkspaceTabs（页签容器；集合见 DIF-01）
│  │   ├─ GoalSummaryCard（2:68–2:71：Goal 标题 + 状态 + 「Subject 切换不会改变 Goal」说明行）
│  │   ├─ SubjectTreeCard（2:72–2:96）
│  │   │   ├─ 概要行「{n} 个 Root · {m} 个派生 Subject」（2:74）
│  │   │   ├─ SubjectTreeNode（递归组件，多层派生；连接线/缩进导轨 2:75/2:81/2:88）
│  │   │   │   └─ 徽标：ROOT / ACTIVE；非当前节点不使用 EXPLORING（语义见 §5.2）
│  │   │   └─ CreateChildButton「＋ 从当前 Subject 派生新方案」（2:95/2:96）
│  │   ├─ DomainObjectPreviewCard（2:97–2:111）
│  │   │   ├─ ConceptPreviewBadge「概念预览」（2:99/2:100；持久性要求，见 §5.2）
│  │   │   ├─ 模拟数据说明行「SVG 状态图层 · 展示对象激活关系（非真实 API 数据）」（2:101）
│  │   │   ├─ DomainObjectVizCanvas（未来评估复用；须先通过 DEV-TASK-118 D2 验收及 Workspace 集成授权）
│  │   │   └─ 图例 Root / Active Object / Related（2:109–2:111）
│  │   └─ OutputsCard（2:112–2:125）
│  │       ├─ OutputsCountBadge「{n} ITEMS」（2:114/2:115）
│  │       ├─ OutputItem（标题 + 类型/更新时间 + 来源 Subject；点击→输出详情路由）
│  │       └─ 说明行「按来源 Subject 呈现 · Output 仍归 Goal-chat · 不自动复制/转移」（2:125）
│  └─ （DomainContextTab：规范 §7.2 挂载点；内容待 GAP-API-02/04，当前仅空态/未接通态）
└─ SubjectCreatedDialog（Figma 2:126 弹层）
    ├─ CreatedBadge「CREATED」（2:127/2:128）
    ├─ 说明文案（「{title} 已从当前 Subject 派生…」2:129/2:130）
    ├─ 询问行「现在要切换到这个新 Subject 吗？」（2:131）
    └─ StayButton「留在当前方案」（2:132/2:133） / SwitchButton「切换到新方案」（2:134/2:135）
```

映射约定：左列 790px / 右列 584px、卡片圆角与徽标形状按 Figma 布局实现；尺寸为桌面参考值，窄视口降级由实现按 R2 质量门处理（DEV-TASK-117 AC 亦要求窄视口覆盖）。

### 5.2 关键组件职责与契约要点

- **SubjectTreeNode（递归）**：数据来自 `GET subjects`（扁平列表）按 `parent_subject_id` 在客户端组树——组树是**纯展示推导**，只表达派生关系（ParentSubjectId），不承担任何消息可见性判定（可见性由服务端强制，边界 1）。多层派生 = 节点递归 + 每层缩进导轨与连接线（Figma guide 形式）；深度无上限，≥3 层时保持同一视觉规则不换方案。点击节点 = 发起切换意图（§6.3 F-A），不直接改本地状态。
- **徽标语义表（不引入新领域状态）**：
  | Figma 徽标/状态 | 数据来源 | 语义 |
  |---|---|---|
  | ROOT | `parent_subject_id === null` | 根节点呈现标记 |
  | ACTIVE | `subject.id === goalChat.current_subject_id` | **当前上下文 Subject**；仅为 UI 呈现标签，不对应领域状态 |
  | 非当前节点 | `subject.id !== goalChat.current_subject_id` | 不显示徽标，或使用中性“非当前”辅助文案；不得使用 EXPLORING |
  | Subject 状态 | `subject.status`（`active\|inactive`） | Subject 自身 Active/Inactive 是独立领域属性；若 API 返回，单独呈现，不得与当前上下文标签混用 |
- **DomainObjectPreviewCard（目标组件，不代表当前可集成）**：目标 View Model 可参考 DEV-TASK-118 D1 契约；D2 SVG Renderer/fixture 目前属于独立 MVP 与 demo，不得因本准备文档直接嵌入正式 Workspace。只有 DEV-TASK-118 D2 完成独立评审、Owner 验收，并另行明确授权 Workspace 集成后，才可复用其 `RenderModel`/Renderer。当前真实 Workspace 的 Domain Context 按 GAP-API-02/03/04 呈现空态/Unavailable/尚未接通；不得以 fixture 冒充正式对象或真实激活状态。禁止把 `workspace.cognition`（cognition_digest）渲染为正式 Domain Object（需求 8；UI 规范 §13）。
- **SubjectCreatedDialog**：纯呈现 + 两个意图事件；可见性由状态层 `pendingSwitchTargetId` 驱动（§6.3 F-B）；两按钮分别派发「切换」与「关闭」意图；无第三种隐式行为（无自动切换、无超时自动决策）。
- **MessageComposer**：ContextChip 标题恒等于当前 Subject 标题（需求 5 的「发送到」语义）；发送绑定 `current_subject_id`（后端亦强制：非 current Subject 提交被拒，S0 §3.4）；`sending`、终态、活跃执行 409 三类禁用/反馈态见 §6。
- **GoalSummaryCard**：只消费 Goals 数据（list/confirm 后刷新）；「Subject 切换不会改变 Goal」说明行持久呈现（需求 6 的用户可观察表达）。
- **OutputsCard**：只消费当前 Subject Workspace 返回的 retained Outputs；Output 的 Owner 是 Goal-chat，`source_subject_id` 记录来源/形成上下文而非 Subject 所有权。Workspace 可按当前 Subject 的来源维度筛选呈现，但 UI 不得表述为“Subject 拥有 Output”。「不自动复制、不自动转移」说明行持久呈现；Output 详情走独立路由（TB-015，PR #12 已有 `GoalChatOutputDetailView`）。

### 5.3 既有资产与整改基线

- 以 PR #12 分支为整改基线（DEV-TASK-116 D-1 建议；R1 结论可推翻）：`src/api/goalchat.ts` 22 个函数与实测路由面一致（§7.1），保留；`GoalChatWorkbenchView.vue`（812 行单体、局部 ref、2.5s 轮询、前端推断执行状态）按本文 §5.1/§6 拆分整改；`fix/ai-interaction-findings` 仅为参考资料（D-3）。
- DEV-TASK-118 D2（PR #13 Draft @ `3aaa919`）交付的 `src/lib/domain-object-viz/*` 与 `DomainObjectVizCanvas.vue` 目前仅属于独立 MVP/demo；DEV-TASK-118 明确排除 Workspace 正式集成，且 PR #13 仍 Open/Draft、未合并、未 Owner 验收。此处仅登记未来可评估复用的资产，不构成集成许可；正式 Workspace 集成须待 D2 独立评审与 Owner 验收后另行授权。

### 5.4 视觉令牌与 i18n

- 颜色一律走 prism tokens（TB-010；`check:prism-tokens` 门禁；禁裸 hex）。Figma 色值 → 语义映射：`#3363E8` 主色（主按钮/当前徽标/页签下划线）、`#1C2638` 主文字、`#6B788C` 次要文字、`#E0E5ED` 边框/分隔线、`#F6F8FC` 画布底、`#FFFFFF` 卡面、`#FBFCFE` 次级卡面、`#E8F0FF` 蓝底（当前/主徽标底）、`#E3F5F0`+`#148F7D` 激活绿（ACTIVE/CREATED）、`#F0EBFC`+`#6E52C7` 紫（仅作方向 B 的视觉区分，不表达 Subject 正在探索或非当前状态）、`#FFF5E0`+`#BF731A` 预览橙（概念预览）、`#E8EDF5` 灰底（Parent/ROOT 徽标）。具体 token 名以仓库 prism 清单为准，本文只锁定语义映射。
- i18n：`goalchat` 命名空间 zh-CN/en 双语补齐（PR #12 已有骨架）；文案不得暴露 Execution、CUT、fingerprint、Context Manifest 等实现术语（V1.0 §5.1）。

## 6. 状态管理设计（交付物 2）

### 6.1 选型与能力回指

DEV-TASK-116 D-4 是能力要求（共享一致 / 生命周期清晰 / 终态受保护），不绑定文件结构。本设计建议：**单一 Pinia store `useGoalChatWorkbenchStore`** 承载双区域共享态（消除 PR #12 单体视图局部 ref 导致的跨区域一致性风险），Domain Object 可视化域按可视化契约 O-5 决策**保持独立模块**（VM 纯函数 + 组件 props 注入），不并入主 store。

### 6.2 状态域划分

| 域 | 字段（示意） | 唯一写入者 |
|---|---|---|
| 服务端权威态 | `goalChat`（含 `current_subject_id`、`status`）、`subjects[]`、`goals[]`、`visibleMessages[]`（V(S)）、`workspace`（`outputs[]`/`cognition`/`goals`）、`handoffs[]` | 仅 API 响应；任何组件不得本地改写 |
| 会话瞬态 | `draft`、`sending`、`clientSubmissionId`、`sendError`、`loadError`、`pollError`、`pollTimer` | 用户操作 / 轮询生命周期 |
| 切换/创建流瞬态 | `switchingSubjectId`、`pendingSwitchTargetId`（弹层可见性）、fork 表单态 | 用户操作 |
| 可视化域（独立） | `DomainObjectGraphVM`、`InteractionOverlay`、fixture service 状态 | 可视化契约 §4–§6 |

硬规则：① 权威态字段只能由 API 响应写入——前端不从 `cognition_digest` 推断领域对象、不本地判定消息可见性、不推断执行状态（F-116-03）；② 同一字段只有一个写入者，避免双区域各自刷新竞态。

### 6.3 核心流程状态机

**F-A Subject 切换（需求 3/5；补遗 §2.1 五项统一刷新；IA-01…IA-05 前端可观察面）**

本节仅给出流程入口；切换一致性、并发与恢复的规范性契约以 §10.1 为准。不得按旧版“select 成功后逐组 GET、失败一律保留旧上下文”的简化流程实现。

1. 入口：树节点点击 / Goal Header 返回 Root / 弹层「切换到新方案」。
2. 所有切换请求由单一协调器串行调度；同一 Goal-chat 同时最多一个 `select` 请求在途。用户在途期间再次选择目标时，只更新 `desiredSubjectId`，不得并发发送第二个 `select`。
3. 当前请求完成后，协调器读取服务端权威 `current_subject_id`；若与最新 `desiredSubjectId` 不同，再发起下一次 select。旧请求响应即使 generation 过期，也必须完成服务端状态协调，不得仅丢弃响应后继续提交新快照。
4. 每次选择成功后按 §10.1 暂存并验证目标 Subject 的消息、Workspace 与导航数据；仅一次原子 commit。
5. Subject-scoped mutation 必须捕获调用时的 SubjectId；切换期间冻结新 mutation，并等待/隔离已发出的 mutation 响应，不得将旧 Subject 的迟到结果写入新 Subject 的当前视图。
6. 可视化域只有在 DEV-TASK-118 集成门禁通过后才可按新 Subject 重建；未获授权前保持独立 demo，不接入正式 Workspace。

**F-B 创建 Child（需求 4/5；AC-UI-05/06）**

1. `POST …/subjects`（fork：`parent_subject_id = 当前 Subject`、`fork_message_id`、`title/description`）成功。
2. 刷新 `subjects[]`（树出现新节点，非当前态）→ `pendingSwitchTargetId = 新 id`（弹层出现）。
3. **不自动切换**；用户选择：切换 → 走 F-A 后关弹层；留下 → 直接关弹层（保持原 Subject）。
4. fork 失败：弹层不出现，错误反馈；不产生半成品树节点（树只反映服务端结果）。

**F-C 发送消息（HCI-08；边界 4）**

1. 生成/复用 `client_submission_id`（同一逻辑提交的重试逐字节复用；新发言新建）。
2. `POST …/messages`：201 新建（呈现消息 + 内嵌 `execution.status` 执行中态）；200 幂等重放（以原结果呈现，不重复追加）；409 `goal_chat_conflict`（活跃执行/绑定冲突）→ **不覆盖 `draft`**，呈现冲突说明与「等待当前处理完成」指引。
3. 发送后进入轮询（§6.4）；`team_reply` 到达即整体替换可见消息集并清除执行中提示。

**F-D Goal 独立（需求 6；HCI-03/04）**

`goals[]` 仅由 `GET/POST/PUT goals`、`POST …/confirm` 驱动；F-A 切换流程不包含任何 goals 写入（Workspace 的 Goal 区随 `workspace.goals` 按当前 Subject 可见性呈现，语义仍由后端决定）。`GoalSummaryCard` 的状态文案仅由 Goal 数据派生；确认/修改走 proposal 卡或 Goal 区的明确确认交互，普通对话不视为确认。

**F-E 终态守卫（HCI-23；边界 7）**

`goalChat.status ∈ {completed, cancelled}` → composer 与发送禁用、fork/切换仅保留浏览语义、交接按 §3.9（接收端未实现时明确「当前不可提交」）。终态由 `GET goal-chats/{id}` 响应驱动，无本地翻转。

### 6.4 轮询与刷新（D-5）

- 2.5s 为实现观察值，不是产品承诺；继续采用轮询，不引入 SSE/WebSocket（边界；TB-14）。
- 页面不可见（`document.hidden`）暂停或降频全量刷新；恢复可见时立即刷新一次。
- **轮询失败是独立反馈通道**（`pollError`）：呈现「连接/刷新失败 + 重试」，不得呈现为「执行中」或「成功」（HCI-22；与 F-C 的执行中态视觉分离）。
- 轮询只整体替换权威态字段，不做本地 diff 合并，避免半新半旧呈现。

### 6.5 执行中呈现规则

唯一依据 = 后端返回：提交响应内嵌 `execution`（`queued|running|completed|failed|cancelled`）+ 消息集轮询（`team_reply` 到达）。实测路由面**没有**独立 execution 查询端点（§7.4 GAP-API-01），因此刷新后无法重查在途 execution——状态不明确时使用中性文案「等待回复」；前端不自行推断执行中（F-116-03/D-5）。失败呈现（`failed`）给清晰说明与可重试指引，不与成功混淆（HCI-22）。

### 6.6 可测试性锚点（供 R2 vitest 断言）

`subjects[] → 树`组树纯函数；五项统一刷新的 store 集成断言（IA-01…IA-05 前端可观察面：切换后五处呈现同步变化）；`pendingSwitchTargetId` 弹层状态机（创建后不自动切换、拒绝保持）；409 不覆盖 draft；终态守卫 getter；徽标推导（ROOT/ACTIVE；非当前节点不使用 EXPLORING）。IA 场景的最终通过证据仍以 API/数据库/集成测试为准（补遗 §5.2），前端组件证据只标注自身类别。

## 7. API 对接清单（交付物 3）

### 7.1 基线

- 实测路由面：`apps/pm-api/src/pm_goal_chat.rs`（本地检出 `feat/goal-chat-alpha-subject-adjustments` @ `8c22f543`；PR #81 `37fbe0f0` + PR #82 `cf7f6f9c`/`8c22f543`，**均 Open 未合并**——派发与联调前须刷新实际状态，不得以本文记录值当作届时状态）。
- 前端客户端现状：PR #12 `src/api/goalchat.ts` 22 函数与该面一致（REST 实测 2026-12-21/22）；**不新增端点**。
- 授权模型：全部端点请求时按 `AuthedPrincipal` + exact OwnerScope 重校验；404 统一非泄露（存在性/权限/生命周期不可区分）。前端不缓存授权结论。

### 7.2 组件/交互 → API 映射

| # | 组件/交互 | API（实测路由） | 触发时机 | 前端消费 | 错误呈现 |
|---|---|---|---|---|---|
| A1 | 列表页创建 | `POST /v1/pm/goal-chats`（`owner_scope{kind,id}`） | 自然语言开始（§3.1 差距整改后） | `GoalChat`；跳转工作台 | 失败说明原因，不建半成品（HCI-01） |
| A2 | 列表页 | `GET /v1/pm/goal-chats?owner_scope_kind=&owner_scope_id=` | 进入列表 | `{items[]}`（上限 200，无游标） | 空态/错误态 |
| A3 | 工作台装载/刷新 | `GET /v1/pm/goal-chats/{id}` | 首载 + 轮询 + 切换后 | `status`、`current_subject_id`、`owner_scope` | 404 →「不可访问或不存在」 |
| A4 | SubjectTreeCard | `GET /v1/pm/goal-chats/{id}/subjects` | 首载/轮询/fork 后 | `subjects[]`（`parent_subject_id` 组树） | 树空态=仅 Root |
| A5 | SubjectTreeNode 点击/Goal Header 返回/弹层切换 | `POST /v1/pm/goal-chats/{id}/subjects/{sid}/select` | 用户明确选择切换（需求 5） | 成功后触发 A3/A6/A8 统一刷新 | 409（不可选）→ 保持原 Subject + 说明 |
| A6 | MessageList | `GET /v1/pm/goal-chats/{id}/subjects/{sid}/messages?after_sequence=&limit=` | 首载/切换/轮询 | 服务端解析的 V(S)（分页在可见集上；cursor 仅序号） | 不做本地过滤/补齐 |
| A7 | MessageComposer 发送 | `POST /v1/pm/goal-chats/{id}/messages`（`subject_id`=`current`、`client_submission_id`、`content`、`metadata`、`attachments`） | 用户发送/重试 | `{message, execution}`；201/200/409 三分支（§6.3 F-C） | 409 不覆盖 draft |
| A8 | WorkspacePane（Goal 区/Outputs/工作认知） | `GET /v1/pm/goal-chats/{id}/subjects/{sid}/workspace` | 首载/切换/轮询 | `WorkspaceView{outputs[], cognition, goals[]}` | cognition 为 null → 「暂无工作认知」空态 |
| A9 | GoalSummaryCard/proposal 确认 | `GET/POST /v1/pm/goal-chats/{id}/goals`；`PUT /v1/pm/goal-chats/{id}/goals/{gid}`；`POST …/goals/{gid}/confirm` | Goal 建议/修改/明确确认 | `GoalView{status: pending\|confirmed}`；PUT 后回到 pending | 确认仅由明确操作触发 |
| A10 | CreateChildButton/弹层派生 | `POST /v1/pm/goal-chats/{id}/subjects`（fork 三元组） | 用户确认创建（需求 4） | 新 `Subject`；刷新 A4 + 置弹层 | 失败无半成品节点 |
| A11 | OutputsCard 保留 | `POST /v1/pm/goal-chats/{id}/outputs`（`source_subject_id`、`source_message_ids`、`title`、`content`、`maturity`）；`POST …/outputs/{oid}/retain` | 用户明确保留（HCI-09/10） | Output 创建/置 `retained_at`；刷新 A8 | 源消息越界由后端拒绝，前端如实呈现 |
| A12 | Output 详情/编辑 | `GET/PUT /v1/pm/goal-chats/{id}/outputs/{oid}` | 详情路由打开/编辑 | `OutputView`（`sources[]` 溯源展示；PUT 仅 title/content/maturity） | 详情 404 → 非泄露文案 |
| A13 | 引用上下文/发现 | `GET /v1/pm/goal-chat-outputs/discover?q=&limit=` | 用户主动查找（HCI-14/15） | 最小披露元数据；详情另行 A12 | 无权不泄露存在性 |
| A14 | 终态操作 | `POST /v1/pm/goal-chats/{id}/complete`；`POST …/cancel` | 用户明确完成/取消 | 终态后按 F-E 守卫 | 仅用户可触发；LLM 建议不是触发 |
| A15 | 交接（Completed 后） | `POST /v1/pm/goal-chats/{id}/handoffs`（幂等 `handoff_id`）；`GET …/handoffs`；`POST …/handoffs/{hid}/mark-submitted` | 用户选材并确认交接 | 快照状态；**接收端未实现 → 明确「当前不可提交」**（边界 8） | 不伪造交接成功（HCI-19/20） |

### 7.3 错误语义统一呈现

| 后端 | 呈现 |
|---|---|
| 404 `goal_chat_not_found` 系 | 统一「内容不存在或当前账号不可访问」（不区分原因，非泄露） |
| 400 `invalid_goal_chat_request` | 表单/输入级说明（如标题为空） |
| 409 `goal_chat_conflict` | 分型：活跃执行冲突 → 「当前已有处理进行中，请等待完成」；幂等绑定冲突 → 「该提交已以不同内容发送过」；状态迁移冲突 → 提示刷新；**任何 409 不覆盖用户已输入内容** |
| 403 | 明确拒绝文案（仅显式拒绝通道；不泄露资源） |
| 500 / 网络 | 操作失败 + 可重试指引；与「执行中/成功」视觉分离 |

### 7.4 后端缺口登记（仅登记；本准备不新增任何后端实体或 API）

| ID | 缺口 | 对前端的影响 | 处置 |
|---|---|---|---|
| GAP-API-01 | `GET /goal-chats/{id}/executions/{eid}` 在 S0 候选（§2）中存在，实测路由面**未实现** | 刷新/重进后无法重查在途 execution；执行中呈现只能依赖提交响应 + 消息轮询（§6.5），状态不明用「等待回复」 | 不阻塞 R1/R2；如需补路由，属后端独立任务（Owner 决策，§9 OD-02） |
| GAP-API-02 | 正式 Domain Object 引用/详情/刷新比较契约缺失（UI 规范 §13 已声明；无对应端点） | Domain Context 正式区为未接通/Unavailable 空态；不得以 D2 fixture 冒充正式数据 | DEV-TASK-119 D1 仅为 Draft 设计；等待 D2 实际实现、验证与 Owner 验收；前端保持明确未接通态 |
| GAP-API-03 | Domain Object 激活记录持久化/API 缺失（可视化契约 §10 缺口①②） | 正式 Workspace 不呈现模拟激活态；activate/deactivate 明确显示「尚未接通」 | DEV-TASK-119 D1 提出设计，D2 尚无可验证实现证据；不得把 DEV-TASK-118 D2 fixture 作为后端能力 |
| GAP-API-04 | cognition_digest 的「刷新比较」无 API（UI 规范 §7.2C；实测 workspace 仅返回 cognition 字段） | 「刷新工作认知」不提供伪造的比较结果；仅展示 workspace.cognition 现值 + 未接通说明 | DEV-TASK-119 D1 已设计刷新契约但仍为 Draft；D2 实现/验证/Owner 验收前不得接入；前端不得解析 cognition_digest 猜测对象关系 |

### 7.5 联调环境事实（沿用 DEV-TASK-116 §7）

vite dev :8848（`/api` → `PM_API_URL`）；联调环境需开启 Worker 激活门；本地登录态用 `prism_*` localStorage 注入；Playwright 定位器点击在该仓库有停滞前科，e2e 用 evaluate JS click；CI e2e 一律 HTTP stub，stub 全绿不宣称真实集成通过（R3 三类证据）。

## 8. 本提示词需求 1–9 核对表

| # | 需求 | 设计落点 | 权威依据 |
|---|---|---|---|
| 1 | 左侧对话区 + 右侧成果工作区 | §5.1 ConversationPane / WorkspacePane 双列（Figma 2:15 / 2:56） | V1.0 §3.5；UI 规范 §2/§8 |
| 2 | Subject 树 Root、多 Child、多层派生 | §5.2 SubjectTreeNode 递归 + `parent_subject_id` 组树；无上限深度统一视觉规则 | UI 规范 §5.5；补遗 §2.2 |
| 3 | 当前 Subject 明确激活态 | ACTIVE 徽标（= `current_subject_id` 匹配）+ WorkspaceHeader 徽标 + ContextChip；§5.2 徽标语义表 | UI 规范 §5.5/§6.4；AC-UI-15 |
| 4 | 创建 Child 成功后展示切换确认、不得自动切换 | §6.3 F-B：fork 成功 → `pendingSwitchTargetId` 弹层（Figma 2:126）；无自动切换路径 | UI 规范 §5.4；AC-UI-06 |
| 5 | 用户选择切换才调 select_subject；拒绝保持当前 | F-B 步骤 3 + F-A：切换按钮 → `POST …/select`；「留在当前方案」仅关弹层 | 需求原文；S0 §2（select 路由实测存在） |
| 6 | Goal 状态与 Subject 切换相互独立 | §6.3 F-D：切换流程零 goals 写入；GoalSummaryCard 独立数据通道 + 说明行 | V1.0 §3.3；UI 规范 §10 |
| 7 | Outputs 按来源 Subject 的 Workspace 维度呈现，不自动复制/同步/合并 | §5.2 OutputsCard 消费当前 Subject Workspace 中的 retained Outputs；Output Owner 仍是 Goal-chat，source_subject_id 是 provenance，不是 Subject 所有权 | V1.0 §3.6；Output 归属与生命周期补遗 §1–§5；补遗 §2.4；AC-35 |
| 8 | Domain Object 仅明确标注的概念预览；不得把 cognition digest 伪装成正式对象 | §5.2 DomainObjectPreviewCard：概念预览徽标 + 「非真实 API 数据」说明持久化；`workspace.cognition` 仅按工作认知呈现 | UI 规范 §7.2/§13；可视化契约 §3.4 |
| 9 | Domain Object 可视化资产与真实 API 分离 | DEV-TASK-118 D2 目前仅为独立 MVP/demo；不得集成正式 Workspace 或以 fixture 冒充真实 API；待独立验收与 Owner 另行授权 | 可视化契约 §7/§9.2/§10；DEV-TASK-118 §5/§6 |

## 9. 开放事项与 Owner 决策点

| # | 事项 | 本文立场 | 何时需要裁决 |
|---|---|---|---|
| OD-01 | Workspace 页签集合 | **已由 Owner-confirmed UI 交互规范 V1.0 §2.2 确定为 Overview / Domain Context / Outputs；Subjects 树在 Overview，Goal 在 Header。不是待 Owner 裁决事项。** | 不再作为开放决策；Figma 原型修正仍由 DEV-TASK-117 处理 |
| OD-02 | GAP-API-01（execution 查询路由缺失）是否立项后端补路由 | 不阻塞 R1/R2；前端已有兜底（中性文案 + 轮询） | R3 真实后端联调前 |
| OD-03 | Figma 原型不一致项（FIG-01…04，§4.2）与 Goal Header 画板补缺（DIF-03）转 DEV-TASK-117 评审 | 设计侧修正，不影响实现准备 | DEV-TASK-117 设计评审时 |

非决策事项重申：DEV-TASK-116 的「独立复核 + Owner 审批派发」门禁不变；本准备文档通过与否不改变该门禁。

## 10. 授权边界

本文是设计准备文档：不授权前端实施、后端/数据库/协议变更、分支写入、PR 创建/合并、部署或发布。DEV-TASK-116 §4.1 十一条产品与系统边界对后续实施全程适用；Figma 原型交互不构成 HCI-01…HCI-24 或 IA-01…IA-10 的任何验收证据（补遗 §5.3）。

## 11. 版本记录

- 2026-12-22 V0.1：依据 Owner「基于当前 Figma 设计开展前端实现准备」指示，基于 Figma 三画板（2:2 / 2:126 / 2:136）+ 实测后端路由面（`8c22f543`）+ PR #12/#13 现状，形成组件划分、状态管理设计与 API 对接清单；登记设计-规范差异（DIF-01…03）、原型不一致项（FIG-01…04）与后端缺口（GAP-API-01…04，仅登记不增 API）；确立切换五项统一刷新、创建后确认不自动切换、Goal 独立、终态守卫等核心流程状态机。


---

## 10. V0.2 规范性修订（覆盖 V0.1 中冲突条款）

本节是 V0.2 的规范性增补。若 §1–§9 与本节冲突，以本节为准。V0.1 原文件保持不变，供历史追溯；本版本不是简单勘误，而是将实现边界收敛为可验证契约。

### 10.1 Subject 切换：服务端选择与前端呈现提交分离（P0）

V0.1 §6.3 F-A 的旧流程不足以处理并发 select、网络超时和服务端已提交但响应丢失。`requestGeneration` 只能阻止过期响应覆盖前端，**不能撤销或阻止旧请求在服务端改变 `current_subject_id`**。本次核对的 ai-pm S1 `select_subject` 实现通过 GoalChat 行锁串行化数据库更新，但接口没有 expected-revision/CAS 参数；行锁不保证多个并发请求按用户意图顺序完成。

**状态模型**
- `committedContext`：最近一次完整且与服务端权威选择一致的呈现快照，包含 CurrentSubjectId、Workspace、可见消息集合、cognition_digest、Outputs 和 SubjectId。
- `stagedContext`：目标 Subject 的待验证数据，未完成前不得部分写入 `committedContext`。
- `requestGeneration`：每次用户选择意图递增；仅用于隔离前端异步读取/呈现响应，不承担服务端写入排序。
- `desiredSubjectId`：用户最新选择意图；同一 Goal-chat 只允许一个 select 请求在途，后续选择只更新该目标队列。
- `serverSelectionState`：至少区分 `idle`、`select_pending`、`select_confirmed`、`select_rejected`、`outcome_unknown`、`reconciling`、`blocked`；均为客户端协调状态，不是 Subject 领域状态。

**强制流程**
1. 保存 `committedContext`；递增 generation，设置 `desiredSubjectId`；冻结新的 Subject-scoped mutation。冻结范围至少包括消息发送、派生/创建 Child、Output 创建/保留/引用/采纳、Domain Object 激活/停用、工作认知刷新，以及任何依赖当前 Subject 作为隐式目标的写操作。
2. 已发出的 Subject-scoped mutation 必须携带调用时捕获的 SubjectId；协调器不得把迟到响应写入新 Subject 的当前视图。若其副作用会影响本次切换所依赖的数据，应等待其结束后再执行 select，或先完成服务端刷新/重新读取；不得假设取消前端请求即可撤销服务端副作用。Goal-chat 级 Goal 操作不因 Subject 切换自动改变归属，但不得从 stale Subject 快照推导其目标。
3. 同一 Goal-chat 同时最多一个 `POST …/subjects/{target}/select` 在途。用户快速执行 A→B→C 时，B 请求完成前不得并发发送 C；只记录最新 `desiredSubjectId=C`。当前 select 结束后，重新 GET GoalChat 权威 `current_subject_id`：若与最新 desired 不同，再串行发起下一次 select。不得只因 B 的 generation 过期就丢弃其服务端结果而不协调。
4. select 明确成功后，使用响应中的 GoalChat 标识/修订信息（若提供）并重新 GET GoalChat，确认服务端 `current_subject_id` 仍等于目标；再并行读取 Subjects 导航数据、目标 Subject 可见消息与 Workspace。消息响应的 `subject_id` 必须匹配目标；Workspace 以本次请求 URL 中的目标 SubjectId 绑定，若响应提供 subject_id 则必须一致。所有必需响应通过身份/代次校验后，执行一次原子 commit：整体替换 CurrentSubjectId、Workspace、可见消息集、cognition_digest、Outputs、Subjects 导航树和关联视图模型。
5. 任一响应返回时，若 generation 已过期或目标不再等于最新 desired，禁止提交该 stagedContext；继续协调服务端当前选择。过期响应不得覆盖新快照，但其对应 select 的服务端结果仍须被纳入权威状态协调。
6. 若 select 返回明确拒绝，先读取服务端权威 CurrentSubjectId；只有确认其仍与旧 `committedContext` 一致时，才可解除冻结并继续使用旧快照。若网络中断、超时或响应解析失败，结果属于 `outcome_unknown`，必须先 reconcile，不能直接假定 select 失败。
7. 若 select 已成功但任一数据加载/身份校验失败，或 reconcile 显示服务端已选择其他 Subject：旧快照只能作为明确标注的 stale/last-known-good 只读内容；阻止所有 Subject-scoped 写操作，进入 `reconciling`。重新读取权威 CurrentSubjectId 并加载其完整上下文；协调成功后一次性 commit。协调失败则进入 `blocked`，持续阻断并提供重试；不得把旧快照继续呈现为可写的当前上下文。
8. 每次原子 commit 前最后一次校验服务端 current_subject_id 与 staged SubjectId 一致。若发现多客户端/多标签页并发选择，前端单飞队列只能保证本 store 内排序；跨客户端的最终并发语义仍需后端提供 CAS/expected revision 或等效线性化契约。当前没有该接口证据时，不得宣称已解决跨客户端并发；将其列为 R1 核查项，不擅自新增 API。

**五项一致性断言**
- `goalChat.current_subject_id` 是 CurrentSubjectId 的服务端权威值；
- Workspace 请求必须使用同一目标 SubjectId，不能沿用旧缓存；
- 消息响应的 `subject_id` 与本次提交 Subject 一致；
- cognition_digest 与 Outputs 来自同一目标 Subject 的 Workspace/权威读取；
- 五项与 Subjects 导航树在一次 commit 中切换，不允许混合代际。

验收至少覆盖：同一客户端 A→B→C 的串行选择、旧读取迟到、select 成功后并行 GET 失败、select 超时但服务端实际成功、明确拒绝后 CurrentSubjectId 未变、另一标签页并发 select、切换期间派生/发送/Output mutation、旧 Subject mutation 迟到响应。测试必须区分前端 generation 保护与服务端选择顺序保证。

### 10.2 Child 创建后的选择行为

创建 Child 成功后：
- 刷新导航树，使新 Child 出现，但保持当前 Subject 不变；
- 明确询问“现在切换到新 Subject 吗？”；
- 只有用户选择“切换”才进入 §10.1 切换流程；
- 用户选择“留在当前 Subject”或关闭弹层时，保持原 Subject；
- 创建成功不代表方案正确、完成、批准或发布；
- 不得自动切换、不得超时自动选择，也不得把创建确认解释为方案确认。

GoalChat 创建与 Child 派生仍是不同语义，二者不得共用隐式切换行为。

### 10.3 Output 动作语义与 provenance

必须严格区分以下动作：
- **Discovery**：发现/列出候选 Output，不建立关系；
- **Reference**：在当前 Subject 中建立指向其他 Subject Output 的引用关系；
- **Retain**：用户明确要求将 Output 标记为 retained。Output 的 Owner 是 Goal-chat；`source_subject_id` 只记录形成来源。当前 Workspace 可以按来源 Subject 展示 retained Outputs，但这不构成 Subject 所有权或转移。
- **Adopt**：用户明确采纳一个 Output，并按经批准的契约记录用户采纳意图及发生采纳的讨论上下文；不得转移 Output 的 Goal-chat Owner、改变来源或复制正文。

这些动作互不蕴含。Discovery ≠ Reference；Reference ≠ Retain；Retain ≠ Adopt。前端不得以本地标记或按钮成功态模拟未实现的服务端能力。当前基线中 Reference / Adopt 的完整跨 Subject API 尚未得到实现证据；Retain 虽有既有接口，仍须满足 DEV-TASK-116/集成补遗要求的 API 响应、持久化记录和可重复集成测试证据。能力未就绪时应禁用或明确显示“尚未接通”，不得静默降级为另一动作。

**来源追溯硬约束**
- 创建 Output 时，唯一允许的来源输入是该 Output Draft 自身携带的 `source_message_ids`。此处 Draft 指前端从真实 team_reply/proposal 生成的草稿对象；不假定后端存在独立持久化 Draft 实体。
- 不得从当前消息列表重新选择最近 N 条消息，不得按当前 Subject 消息顺序推断来源，不得在切换后用新 Subject 的消息替代草稿来源。
- 草稿对象从生成时起必须绑定自己的来源 ID 集合；调用 `POST …/outputs` 时必须将该 Draft 自身的 `source_message_ids` 原样提交。当前 ai-pm S1 实现的 `create_output_tx` 会校验每条来源消息属于同一 Goal-chat 且在 `source_subject_id` 的可见 lineage 内；前端不得绕过该校验或静默删改来源。
- 多个 Draft 并存时，每个 Output 必须使用自身来源集合，禁止共享一个“最近消息”缓存。

验收覆盖：Draft A/B 的来源集合不同、创建 Draft 后追加新消息、切换 Subject 后提交旧 Draft、来源消息不在可见 lineage、Reference/Retain/Adopt API 不可用时的 UI 行为。

### 10.4 Goal 与 Subject 的归属边界

Goal 是 Goal-chat 级数据，不是当前 Subject 的私有数据。Subject 切换可重新读取 Goal，但不得改变 Goal 的归属、内容、确认状态或生命周期；不得因切换触发 Goal 确认、修改、回退或重建。Goal Header 和 Root Subject 返回入口独立于普通 Subject 树的呈现结构。Workspace 响应中若包含 Goal 投影，前端必须保留其 Goal-chat 级身份，不得将其重新归属到当前 Subject。

### 10.5 Subject 树、可见性与徽标

- Subject 树只表达 `parent_subject_id` 派生关系，是导航呈现模型；树的层级、折叠状态、节点可见性均不得作为消息可见性或 lineage 授权依据。
- 消息集合必须来自服务端针对当前 Subject 的可见消息响应；前端不得自行拼接祖先消息或兄弟 Subject 消息。
- `ACTIVE` 仅是呈现标签：当且仅当 `subject.id === goalChat.current_subject_id` 时显示。它不对应数据库 Subject.status。
- Subject 自身 `active|inactive`（若 API 提供）是独立领域属性，必须独立呈现，不得与当前上下文标签互换。
- V0.1 的 `EXPLORING` 文案不作为领域状态使用。非当前节点统一采用中性“非当前”/无徽标呈现；不得声称每个非当前 Subject 都正在探索。
- 递归树节点不代表可执行、可引用、可采纳或具有跨 Subject 读取权限。

### 10.6 Workspace 页签基线冻结

按 Owner-confirmed UI 交互规范 V1.0 §2.2，Alpha 固定三个页签：
1. Overview
2. Domain Context
3. Outputs

Subjects 树是 Overview 的组成部分，不设独立 Subjects 页签；Goal 位于 Goal Header，不设独立 Goal 页签。Figma 当前四页签表达不得覆盖规范基线。若需改变页签集合，必须先修订产品规范并经 Owner 确认，不由实现准备文档自行变更。

### 10.7 Domain Context 与 DEV-TASK-119 依赖状态刷新

V0.1 §2 的旧基线引用 `ai-pm@8c22f543` 是历史实测快照，不代表最新实现状态。当前治理仓库 main 中存在《HCI-01 Goal-chat Domain Context 数据契约与工作认知刷新 V0.1》（DEV-TASK-119 D1，blob `1b68d59e32028a4ebbd6d1d934526ea1a9d456ad`），状态明确为 **DRAFT / 待 Owner 评审**。该文档提出 DomainObjectResolver、显式激活记录、cognition_digest v2、refresh/CAS 和 migration 0078 等设计；它们目前只属于 DESIGNED，不是已实现事实。

前端对接必须区分：
- **DESIGNED**：DEV-TASK-119 D1 文档中已定义；
- **IMPLEMENTED**：对应 ai-pm 分支/PR 中存在实现代码；
- **VALIDATED**：精确 HEAD 的自动化测试、CI、API 响应与数据库持久化证据通过；
- **ACCEPTED**：Owner 对相应交付物明确验收。

不得把 D1 设计文档、PR 描述或路由草案当作 IMPLEMENTED/VALIDATED。按本次复核时 ai-pm 最近 PR 清单，PR #81 是 S1–S5，PR #82 是测试补测（零产品代码/API/迁移变更）；未发现 DEV-TASK-119 D2 专属实现 PR/分支。因此正式对象、激活和认知刷新 API 当前仍按 GAP 处理，只有 D2 出现精确分支/PR、代码、迁移、测试、API 与数据库证据并完成 Owner 验收后才能接入。前端对未实现能力使用空态、Unavailable 或“尚未接通”表达，不能生成模拟的权威对象、版本、激活状态或刷新成功反馈。

具体边界：
- cognition_digest 是当前 Subject 的非权威工作认知；
- 正式 Domain Object 必须来自权威解析器/明确激活记录；
- 不得从 cognition_digest 推断正式对象或激活状态；
- 刷新只更新目标 Subject 的工作认知，不修改正式领域对象，不影响 Parent/兄弟 Subject；
- 不可用对象应明确表达 unavailable，不得伪装为 inactive；
- cognition refresh 的失败不得覆盖原有有效 digest。

### 10.8 Execution 状态与查询能力缺口

本次复核对照 ai-pm PR #81 `37fbe0f0` 的 `pm_goal_chat.rs` 路由与 PR #82 测试补测范围，未发现 `GET …/executions/{eid}` 查询路由实现证据；PR #82 未新增产品 API。故 GAP-API-01 继续成立。刷新/重进后若无法从现有权威响应确认执行状态，前端使用中性“等待回复/状态待确认”；轮询/查询失败单独显示连接或刷新错误，不得冒充执行中、成功或失败。查询端点只有在后端实现并有精确 HEAD 证据后才能接入；本条不授权新增 API。

### 10.9 规范来源、版本与实施门禁

V0.2 修订基线为 `dev-ai-om/main@a77159ed23070474b081dbfeee26aca664394311`。已纳入该基线中的 DEV-TASK-119 D1 候选设计；其状态仍为 Draft。相关前后端 PR 的状态必须在 R1 启动时刷新，不能沿用 V0.1 的旧 SHA 或 PR 状态作为当前事实。

本版本仅是技术准备候选。本次复核属于作者自审，**不计作独立复核**。后续门禁：
1. 由未参与本文撰写/修订的评审者完成外部独立技术复核；
2. 将本版本纳入 DEV-TASK-116 R1 全量审计，覆盖 HCI-01…24、V1.0 §2/§3.1–3.10/§5.1、TB-015 及全部前端变更文件；
3. R1 独立评审通过并经 Owner 明确批准后，才可讨论 R2 前端实施派发；
4. DEV-TASK-118 D2 未经独立评审与 Owner 验收，不得集成 Workspace；DEV-TASK-119 D1 仍 Draft、D2 尚无实现证据，不得接入其设计 API；
5. 不因本文、PR 创建或 CI 通过而授权修改产品代码、API、Schema、migration、测试、部署或发布。

### 10.10 V0.2 修订记录

- 2026-12-22：以 `main@a77159ed23070474b081dbfeee26aca664394311` 为基线形成 V0.2；保留 V0.1 原文与历史文件；新增 Subject 切换原子提交/竞态保护、Output 动作与 provenance、Goal-chat 级归属、Subject 树与可见性边界、页签冻结、DEV-TASK-119 依赖状态披露、Execution 查询降级和实施门禁。状态 Draft，待独立复核及 Owner 审批。
- 2026-12-22 V0.2.1 复核修订（本 PR 同一候选文件的技术修订）：①将旧 §4.1/§9 页签待裁决项对齐 Owner-confirmed UI V1.0；②清理 §5.1/§5.2/§5.4/§6.3/§8 中遗留 EXPLORING 与旧切换流程；③补足 select 单飞队列、超时不确定结果、权威 reconcile、Subject mutation 隔离及跨客户端并发限制；④纠正 Output Goal-chat 所有权与 Subject 来源 provenance 表述；⑤明确 DEV-TASK-118 D2 未验收前禁止 Workspace 集成；⑥标明 DEV-TASK-119 D1 仍 Draft 且当前无 D2 实现 PR 证据。未修改产品代码/API/数据库/测试；仍待外部独立复核与 Owner 审批。
