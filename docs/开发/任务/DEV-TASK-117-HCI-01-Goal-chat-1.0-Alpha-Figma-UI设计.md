# DEV-TASK-117 — HCI-01 Goal-chat 1.0 Alpha Figma UI 设计

- Task ID: `DEV-TASK-117`
- Type: **UI DESIGN + FIGMA PROTOTYPE + DESIGN REVIEW**
- Status: **In Review — 设计执行轮已交付（缺口盘点 + 13 块规格，见 [Figma 设计交付 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-Figma-设计交付-V1.0.md)）；D1 已裁定（自然语言为主）+ Figma Frame 落地暂缓、规格直供 Alpha 实现（Owner 裁决 2026-12-23）；待独立设计评审 + Owner 验收（Frame 补齐不阻塞 Alpha，延后由设计师补）**
- Authorization: **仅授权建立本设计任务契约与登记；Figma 文件创建、设计执行、评审和交付须按本任务后续明确派发**
- Product interaction baseline: [HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) — Owner-confirmed 2026-12-22
- Parent product baseline: [HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](../../设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md)
- Developer handoff: [HCI-01 Goal-chat 1.0 Alpha 开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md)
- Acceptance boundary: [HCI-01 Subject Context 与 Output 引用集成验收补遗 V0.1](../../设计/HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md)（Owner 2026-12-22）——Figma 页面跳转/原型交互不构成 HCI-01…HCI-24 或 IA-01…IA-10 的验收证据；集成验收以 API、数据库记录及集成测试为准
- Related implementation task: [DEV-TASK-116 — 前端实现](DEV-TASK-116-HCI-01-Goal-chat-1.0-Alpha-前端实现.md) — separate; not replaced by this task
- Governance repository: `Idevance/dev-ai-om`
- Design target: Figma Design
- **设计基底（Owner 提供，2026-12-23）：现有 Figma 文件 [`ai-pm`](https://www.figma.com/design/hNlGqLEMQpOVCZ0o5u3DkT/ai-pm?node-id=293-3557)（node `293-3557`）已含 Goal-chat 三画板（双区域工作区/GOAL 头/建议探索方向/确认流程/三 Tab/工作认知"非权威"标注/产出空态与演示卡/Subject 切换提示/面包屑）——设计执行以该文件为基底**盘点 §2 十块的覆盖缺口后**补充**，不另起炉灶重建
- Last Updated: `2026-12-23`

## 1. Objective

将已确认的 Goal-chat UI 交互规范转化为清晰、完整、可供开发团队实现和验收的 Figma UI 设计与交互原型。

本任务解决视觉层级、页面布局、组件呈现、关键状态和原型交互表达；不重新定义产品语义，不重新设计应用全局框架。

## 2. Scope

仅设计 Goal-chat 内部 UI：

1. 初始 Goal-chat：只有 Conversation 的空状态与首次讨论状态。
2. Goal 形成与确认：Goal 草稿、确认反馈及进入 Subject 工作区后的 Goal Header。
3. Root Subject 工作区：Conversation + Subject Workspace 双区域。
4. Subject 导航：轻量级父子树、当前 Subject 选中态。
5. Subject 创建建议、用户确认/取消，以及创建后保持原 Subject 的状态。
6. Subject 上下文切换：消息历史、输入上下文和 Workspace 同步切换的原型表达。
7. Workspace 的 Overview、Domain Context、Outputs 三个 Tab。
8. Domain Context：Subject 工作认知、正式领域对象列表/详情、刷新比较结果及受影响内容。
9. Outputs：列表、详情、来源信息、草稿与保留状态。
10. 必要的加载、空数据、错误、不可用和内容过长状态。

## 3. Non-goals

- 不重新设计应用主菜单、全局 Header、登录、全局导航或应用整体布局。
- 不设计或实现前端代码、API、数据库、后端领域模型或服务。
- 不创建独立 Subject Conversation 或 Branch 管理器。
- 不设计完整 DDD 编辑器、关系图编辑器、通用任务看板或 Agent 管理器。
- 不引入规范未定义的新产品状态、自动决策或额外确认门。
- 不把 cognition_digest 视觉呈现为正式权威 Domain Object。
- 不把 CUT、Execution、Context Manifest 等内部实现术语暴露给用户。
- 不以 Figma 原型模拟成功来证明后端能力已实现。

## 4. Design constraints

1. **规范优先**：交互语义以 UI 交互规范 V1.0 为准；如与上位设计基线或开发交付要求冲突，停止并提交差异，不自行裁决。
2. **自然语言优先**：避免把主要流程改成表单向导。
3. **用户决定重要动作**：Subject 创建、Goal 确认、Output 保留/采纳等必须清楚表达用户决策边界。
4. **单一上下文**：Conversation 与 Workspace 始终绑定当前 Subject；Subject 切换是上下文切换，不是独立聊天线程切换。
5. **权威边界可见**：区分 LLM 维护的 Subject 工作认知与 KB/PC/ProjC 等正式领域对象。
6. **不伪造能力**：若正式领域对象引用、详情或刷新比较数据尚未由后端提供，设计中标记为依赖/未接通状态，不展示虚构的真实数据或成功反馈。
7. **Alpha 简洁**：优先完成核心旅程，避免为未来扩展增加复杂组件。

## 5. Deliverables

1. 一个 Figma Design 文件，包含清晰命名的页面/Frame。
2. 核心页面与关键状态的高保真设计。
3. 覆盖第 2 节主要旅程的可点击原型。
4. 组件与变体说明；只抽取实际复用且必要的组件，不建设泛化 Design System。
5. 关键交互注释：触发条件、用户动作、界面反馈、状态变化和空/错/不可用行为。
6. 设计到 UI-AC-01…UI-AC-15 的覆盖映射。
7. 对后端数据依赖和未实现能力的标注清单。
8. 面向 DEV-TASK-116 的设计交付说明：页面/组件对应关系、关键状态和开发注意事项。

## 6. Required design flows

### F1 — Initial discussion to Root Subject

初始空对话 → 用户开始讨论 → Goal 草稿/确认 → LLM 建议第一个 Subject → 用户确认 → Root Subject 工作区。

必须表现 Root Subject 的内部初始化不向用户暴露；用户确认的是可见主题标题/描述及进入工作区，不额外创建第二个 Subject。

### F2 — Create a derived Subject

当前 Subject 讨论 → LLM 提议新 Subject → 用户确认或取消 → 创建完成后仍停留在原 Subject → 用户主动选择新 Subject。

### F3 — Switch Subject context

Subject 树选择目标 → Conversation 显示目标 Subject 可见历史 → 输入上下文切换 → Workspace 同步更新。

设计注释必须说明 Fork 可见性由服务端保证，原消息不复制。

### F4 — Domain Context

查看 Subject 工作认知 → 展开完整内容 → 查看正式领域对象摘要 → 打开对象详情 → 主动刷新 → 查看比较结果和受影响认知项。

必须明确区分工作认知与正式权威对象。没有后端数据时使用空态/未接通态，不编造对象和比较结果。

### F5 — Outputs

查看已保留 Outputs → 打开详情与来源 → 查看草稿/待保留状态 → 用户明确保留后的列表状态。

查看、引用、保留和采纳不得视觉混为一谈。

## 7. Acceptance criteria

- [ ] Figma 文件可访问，页面与 Frame 命名清楚。
- [ ] 初始 Goal-chat、Goal 确认和 Root Subject 工作区均有设计。
- [ ] Subject 创建确认/取消、创建后不自动切换有完整原型。
- [ ] Subject 树和上下文切换原型覆盖当前 Subject、祖先可见历史边界及 Workspace 同步。
- [ ] Overview、Domain Context、Outputs 三个 Tab 均有设计。
- [ ] Domain Context 明确区分 Subject 工作认知与正式领域对象。
- [ ] 刷新比较包含加载、成功、无变化、受影响项和失败/不可用状态；不得暗示修改权威对象。
- [ ] Outputs 清晰区分草稿、保留、引用和采纳。
- [ ] UI-AC-01…UI-AC-15 全部映射到具体 Frame/Prototype flow；不适用项说明理由。
- [ ] 关键空态、错误态、加载态及窄视口/内容溢出处理得到覆盖。
- [ ] 设计不引入本规范之外的产品语义或额外复杂度。
- [ ] 设计交付说明足以让 DEV-TASK-116 开发人员理解并实现。
- [ ] 完成设计独立评审；问题关闭或明确列为 Owner 决策项。
- [ ] Owner 对 Figma 设计交付进行最终验收。

## 8. Review method

评审只核对：

- 是否准确落实已确认的用户旅程和交互语义。
- 信息层级是否清楚、主要操作是否容易发现。
- 关键状态、空态、错误态是否完整。
- Conversation 与 Workspace 是否始终保持同一 Subject 上下文。
- 是否保持 Alpha 范围，不产生新的复杂系统。
- 交付是否能直接支持 DEV-TASK-116。

设计人员自评不能替代独立设计评审。

## 9. Dependencies

- UI 交互规范 V1.0。
- Goal-chat 设计基线 V0.1。
- 开发交付要求与验收标准 V1.0。
- DEV-TASK-116 前端实现任务（用于确保设计可落地；其实现状态须在设计交付前刷新，不以历史记录假定当前实现状态）。
- 后端 Domain Context 数据契约现状。正式领域对象引用、详情和刷新比较能力若未提供，应在设计交付中明确标记为后端依赖。

## 10. Authorization boundary

当前只登记任务契约，不表示 Figma 文件已经创建或设计已经开始。

本任务登记不授权：
- 修改产品交互规范或上位领域语义；
- 前端/后端代码实现；
- API、数据库或迁移修改；
- PR 创建、合并、部署或发布；
- 将 Figma 原型状态当作运行时实现证据。

后续设计执行应单独明确派发；任何产品语义变更均须 Owner 决定。

## 11. Execution log

- 2026-12-22：Owner 确认《HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0》。
- 2026-12-22：建立独立 Figma UI 设计任务契约；本次仅登记任务，未创建 Figma 文件，未开始设计，未触及代码实现。
- 2026-12-23：Owner 提供现有 Figma 文件（`ai-pm`，node `293-3557`）作为设计基底，指示「可以参考，尝试补充」；派发提示词交 Owner（设计执行模式 = 现有文件缺口盘点 + 补充，不重建）。
- 2026-12-23：设计执行轮交付。基线实读：dev-ai-om main `823c063b2d760000aee468249340f782b5ac5eed`（任务契约 blob `c2722208`、交互规范 blob `c56d8ede`、设计基线 blob `bf95c0d7`、开发交付 blob `29d5a7de`、补遗 blob `d78b5ca8`）。Figma 画布 `293-3557` 全部 27 个顶层节点枚举完毕，关键画板逐块实读。产出：①《[HCI-01 Goal-chat 1.0 Alpha Figma 设计交付 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-Figma-设计交付-V1.0.md)》（Draft）——缺口盘点表（十块×覆盖状态×node id）、存量偏差清单 D1–D6（含 02/03 表单式确认板与自然语言优先规范冲突、主色不一致、编号冲突）、**13 块补充 Frame 落地规格**（编号 12–24：对话内 Goal 草稿确认/已确认、暂不创建反馈、Fork 历史边界、刷新加载/结果/不可用、Tab 内对象列表与空态、Output 草稿/保留列表/详情来源、加载与发送失败、不可用与内容过长）、UI-AC-01…15 覆盖映射（现有板 6/15 直接覆盖、4/15 经偏差板覆盖、5/15 依赖规格落地）、后端依赖标注清单（8 项，其中正式领域对象引用/详情/刷新比较 3 项未接通）、面向 DEV-TASK-116 的开发交付说明与原型串联表。②执行现实如实披露：本会话 Figma 集成与 REST API 均只读、无节点创建通道，**补充 Frame 未实际写入文件（BLOCKED）**——规格已细化到坐标/文案/样式级，待 Owner 派发具备 Figma 编辑能力的执行者按交付文档 §5 落地后回填 node id。未触及代码实现；不构成任何验收证据（补遗 §5.3）。

- 2026-12-23（D1 裁决落地）：Owner 答复「按照自然语言为主」——02/03 表单式确认板废弃为历史参考、不得作为实现依据；对话内确认以规格 12/13 为规范设计；AC-UI-02/03 映射改指规格 12/13；交付文档 D1/AC 映射/§8/修订记录已同步。剩余待办不变：13 块 Frame 的 Figma 落地 + 独立设计评审 + Owner 验收。

- 2026-12-23（Figma 落地方式裁决）：Owner 采纳控制会话推荐选项②——Figma Frame 落地暂缓；交付文档 §5 规格直供 Alpha 实现（DEV-TASK-116 实现以规格 + 现有画板为基准，不等待 Frame）；Frame 可由设计师后续补齐不阻塞 Alpha。状态 Proposed → In Review；剩余门 = 独立设计评审 + Owner 验收。
