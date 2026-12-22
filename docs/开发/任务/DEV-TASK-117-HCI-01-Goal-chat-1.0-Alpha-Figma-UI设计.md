# DEV-TASK-117 — HCI-01 Goal-chat 1.0 Alpha Figma UI 设计

- Task ID: `DEV-TASK-117`
- Type: **UI DESIGN + FIGMA PROTOTYPE + DESIGN REVIEW**
- Status: **In Progress — UI 规范已确认；Figma 核心页面与部分原型已开始调整；完整设计交付、独立评审与 Owner 最终验收尚未完成**
- Authorization: **本任务原始登记仅授权建立任务契约。2026-12-22 Owner 后续指示推进规范修订与 Figma 原型对齐；该指示不授权前端/后端代码、API、数据库、部署或发布。后续设计范围仍受本任务与已确认规范约束**
- Product interaction baseline: [HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) — Owner-confirmed 2026-12-22
- Parent product baseline: [HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](../../设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md)
- Developer handoff: [HCI-01 Goal-chat 1.0 Alpha 开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md)
- Acceptance boundary: [HCI-01 Subject Context 与 Output 引用集成验收补遗 V0.1](../../设计/HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md)（Owner 2026-12-22）——Figma 页面跳转/原型交互不构成 HCI-01…HCI-24 或 IA-01…IA-10 的验收证据；集成验收以 API、数据库记录及集成测试为准
- Related implementation task: [DEV-TASK-116 — 前端实现](DEV-TASK-116-HCI-01-Goal-chat-1.0-Alpha-前端实现.md) — separate; not replaced by this task
- Governance repository: `Idevance/dev-ai-om`
- Design target: Figma Design
- Last Updated: 2026-12-22

## 1. Objective

将已确认的 Goal-chat UI 交互规范转化为清晰、完整、可供开发团队实现和验收的 Figma UI 设计与交互原型。

本任务解决视觉层级、页面布局、组件呈现、关键状态和原型交互表达；不重新定义产品语义，不重新设计应用全局框架。

## 2. Scope

仅设计 Goal-chat 内部 UI：

1. 初始 Goal-chat：只有 Conversation 的空状态与首次讨论状态。
2. Goal 形成与确认：Goal 草稿、确认反馈及进入 Subject 工作区后的 Goal Header。
3. Root Subject 工作区：Conversation + Subject Workspace 双区域。
4. Subject 导航：轻量级父子树、当前 Subject 选中态。
5. Subject 创建建议、用户确认/取消，以及创建成功后明确询问用户是否切换到新 Subject 的状态。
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

围绕当前 Subject 的问题/决策主题继续讨论 → LLM 提议一种候选解决方案方向 → 用户确认或取消创建 → 创建成功后系统明确询问是否切换到新 Subject → 用户选择切换或暂不切换。

ParentSubject 表达待解决的问题/决策主题；ChildSubject 表达针对同一问题的一种独立候选解决方案、手段或探索方向，不是任务拆分。同一 ParentSubject 可以派生多个 ChildSubject；ChildSubject 也可以继续派生，形成多层候选方向。

派生只继承 ForkMessageId（含）之前按 lineage 可见的讨论上下文。派生后各方向独立演进：Sibling ChildSubject 之间不自动共享或同步消息、结论、工作认知、Outputs 或能力，也不反向改变 ParentSubject。用户若要组合不同方向，必须主动复制所需内容，或重新描述组合方案并创建新的 Subject；系统不得自动合并、同步或推断组合。

创建成功后的切换询问必须提供两个明确选择：切换到新 Subject；暂时留在当前 Subject。选择切换时 Conversation、输入上下文与 Workspace 同步切换；选择暂时留在当前 Subject 时保持当前上下文。无论选择哪项，新 Subject 都已创建并保留。创建确认不代表方案正确、成熟、完成、批准或发布。

### F3 — Switch Subject context

Subject 树选择目标 → Conversation 显示目标 Subject 可见历史 → 输入上下文切换 → Workspace 同步更新。

设计注释必须说明 Fork 可见性由服务端保证，原消息不复制。不同 ChildSubject 的派生后内容彼此隔离；本原型不应暗示自动合并或同步。

### F4 — Domain Context

查看 Subject 工作认知 → 展开完整内容 → 查看正式领域对象摘要 → 打开对象详情 → 主动刷新 → 查看比较结果和受影响认知项。

必须明确区分工作认知与正式权威对象。没有后端数据时使用空态/未接通态，不编造对象和比较结果。

### F5 — Outputs

查看已保留 Outputs → 打开详情与来源 → 查看草稿/待保留状态 → 用户明确保留后的列表状态。

查看、引用、保留和采纳不得视觉混为一谈。

## 7. Acceptance criteria

- [ ] Figma 文件可访问，页面与 Frame 命名清楚。
- [ ] 初始 Goal-chat、Goal 确认和 Root Subject 工作区均有设计。
- [ ] Subject 创建确认/取消、创建成功后的明确切换询问，以及“切换 / 暂时留在当前 Subject”两种结果均有完整原型；不得自动切换。
- [ ] ParentSubject 与 ChildSubject 的语义明确：Parent 是待解决问题/决策主题，Child 是同一问题的独立候选解决方案方向，不是任务拆分。
- [ ] 同一 Parent 可派生多个 Child，Child 可继续派生；派生历史边界由 ForkMessageId 与 lineage 表达。
- [ ] Sibling 方向相互隔离，不自动共享/同步/反向影响；组合方向只能由用户主动整理内容并创建新 Subject。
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

任务已进入设计推进阶段。当前 Figma 文件为 Owner 提供的既有文件；已对 Subject Workspace 示例与创建后选择状态进行初步调整，但这不代表完整设计交付已完成或通过验收。

本任务及后续推进不授权：
- 修改产品交互规范或上位领域语义；
- 前端/后端代码实现；
- API、数据库或迁移修改；
- PR 创建、合并、部署或发布；
- 将 Figma 原型状态当作运行时实现证据。

后续设计执行应单独明确派发；任何产品语义变更均须 Owner 决定。

## 11. Execution log

- 2026-12-22：Owner 确认《HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0》。
- 2026-12-22：建立独立 Figma UI 设计任务契约；初始登记时尚未开始设计。
- 2026-12-22：Owner 明确 ParentSubject 是待解决问题/决策主题，ChildSubject 是针对同一问题的独立候选解决方案方向，不是任务拆分；多个方向相互隔离，组合由用户主动整理并创建新 Subject。
- 2026-12-22：根据 Owner 后续推进指示，已在既有 Figma 文件 ai-pm（hNlGqLEMQpOVCZ0o5u3DkT）对 Subject Workspace 示例文案及创建后切换询问状态作初步对齐；保存版本 2435627778023786992。已保留“切换”与“暂时留在当前主题”两种选择。
- 2026-12-22：设计任务状态更新为 In Progress。当前原型仅覆盖部分场景；多 Child 动态呈现、隔离语义的完整说明、UI-AC-01…15 覆盖映射、完整状态/视口检查、DEV-TASK-116 交付说明及独立设计评审仍待完成。
