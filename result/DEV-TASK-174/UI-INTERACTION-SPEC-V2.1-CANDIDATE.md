# HCI-01 Goal-chat 1.0 Alpha — Vue 3 UI 交互规范 V2.1 候选（对齐 V0.4 + DEV-决策-032）

- 日期：2026-12-27（继承 V2.0 修订轮 1–3；本版按项目级权威 DEV-决策-032 更新 U-5/U-6 状态与 Vue 3 前端方向，并保留 V0.4 领域语义权威）
- 状态：**OWNER-ACCEPTED — Vue 3 UI 交互规范 V2.1（PR #70 已由 Owner 授权并于 2026-12-27 合并进入 main；独立复审 F-1 至 F-6 全部 PASS）。本规范仅确立 UI 交互设计基线，不构成 DEV-TASK-177 激活或任何实现、迁移、发布、部署授权。**
- 版本关系：本规范已获 Owner 接受并进入 main，作为 Vue 3 UI 交互规范 V2.1；[UI 交互规范 V1.0](../../docs/设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md)（Owner-confirmed，2026-12-22）保持字节不变，作为历史版本。
- 领域语义权威：**HCI-01 V0.4 accepted candidate（保持领域语义权威；Owner ACCEPT 2026-12-27，blob `c7a42492…`，保存在 `docs/dev-task-173-minor-remediation` 分支，截至本候选修订时尚未合并入 main）+ ODR（`result/DEV-TASK-173/OWNER-DECISION-RECORD.md`，blob `cce8a78c…`，同分支）**；本文不得引入 V0.4 之外的产品语义。U-5/U-6 与前端方向的项目级权威为 [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1 U-5 Option A 映射保留；D32-2 U-6 Alpha 不提供引用移除；D32-3 Vue 3 唯一规划前端）与 [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)（React 线暂停、历史背景）。非 canonical 的 `OWNER-DECISION-ADDENDUM-2026-12-27.md` / 前端方向补遗 V0.1 仅作历史参考，不得替代 DEV-032 作为权威依据。
- 前端方向：**Vue 3 为主且为唯一规划方向**（DEV-决策-032 D32-3）；主仓库为 [Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend)。不规划双前端；旧 React 前端方向（OQ-04/ODC-11、`Idevance/frontend`、PR #7、DEV-TASK-165/167）已被 DEV-决策-031/032 supersede，仅为历史背景，不得列为 Vue 3 实现依赖或能力证据。
- 上位文档：开发交付要求与验收标准 V1.0（按冲突矩阵 C-09 的 V1.1 候选要点修订后继续有效）。

## 1. 文档目的与范围

定义 HCI-01 Goal-chat 1.0 Alpha Vue 3 前端的用户界面结构、交互方式、状态切换与 UI 验收标准，使实现与已接受的 V0.4 领域语义（一等 Discussion、独立历史、显式引用、分支选择/恢复、废除守卫、命名确认）逐条对应。

本文不定义数据库、API 线路格式或代码实现；API 消费以被 Owner 接受并登记的 provider-owned [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) 版本为准（该候选当前仍为 `DRAFT`，不得把 Draft 当作已接受契约；已登记的 Owner 接受 Backend baseline 固定其 blob `fae469d8…`，修订轮 6 对齐 Consumer/U-6 后的新 blob `ba3af590…` 尚待项目控制会话/Owner 核对并重新固定）。

## 2. 整体 UI 结构（V0.4 §8 固定三区）

Goal-chat 工作区由两个顶层区域组成（V0.4 §8.4 示意）：

### 2.1 当前 Discussion 区（主交互区）

- 主时间线**始终对应一个明确的 Discussion**：GoalDiscussion（Goal 层讨论）或某一个 SubjectDiscussion（V0.4 §8.3）。
- 标题与上下文标识明确区分当前 Discussion 种类与所属（Goal 层 / 某 Subject）。
- 消息时间线、输入框目标、消息写入均绑定当前 Discussion；写入请求显式携带目标 Discussion 身份（服务端绑定，不依赖客户端推断）。
- 切换 Discussion 只改变阅读/写入目标，不改变任何消息归属（V0.4 §4.1）。

### 2.2 Context Panel（固定三区，V0.4 §8.1/D-06）

固定三区，不增加第四区：

1. **Goal**：Goal 草稿/确认状态与 Goal 信息（沿用 V1.0 §3.3 确认语义）。
2. **Subjects**：Subject 导航（含 GoalDiscussion 入口与 Subject 树）；Subject 条目可打开详情抽屉。
3. **待用户处理事项**：用户待处理事项列表（人工确认类事项的只读投影；可见性不代表回复权限，遵循 Human Gate 边界）。

### 2.3 Subject 详情抽屉/子面板（V0.4 §8.2）

- 从 Subjects 区条目打开；承载 **Overview / Domain Context / Outputs** 三块内容。
- 详情属于抽屉，不是第四个 Context Panel 区，不进入 Chat 消息流，不作为伪造 Chat 消息插入时间线。
- **打开详情抽屉不改变当前 Discussion、不隐式切换消息流**（V0.4 §8.3）；点击 Subject 导航项（进入讨论）才切换。

### 2.4 与应用 Shell 的关系（Vue 3 基线；不依赖 React 任务）

- 运行于 [Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend) 现有 Vue 3 app shell。已检查的 main 基线（2026-12-27 核验）声明 Vue `^3.5.35`、Vite `^8.0.10`、Vue Router `^5.1.0`、Pinia `^3.0.4`、VueUse、Reka UI，测试使用 Vitest 与 `@vue/test-utils`；架构、路由、状态管理（Pinia stores）、组件体系、HTTP client/contracts packages、公共组件、设计 Token 与测试基线一律以 Vue 3 实现任务开工时重新核验并固定的 `ai-pm-frontend` main 为准。
- Goal-chat 应由 Vue 3 实现任务在激活时重新审计的 `ai-pm-frontend` 路由与 Shell 结构中承载为独立路由区，与全局 AI Chat 区严格分离；不得假定 React PR #7 的 React Shell 分区（如「四区」）或测试基线可直接沿用；Goal-chat 内部保持「当前 Discussion + Context Panel」双区域模型，不设全局持久 Chat rail。
- Goal-chat 区域外的认证、令牌、审计等沿用被接受的 V0.4 领域语义、provider-owned HTTP 契约及 `ai-pm-frontend` 开工时源码审计确定的现有机制，不在本文重定义；客户端是否及如何轮询属于前端工程实现与 §5.3 候选方案范畴，不由 V0.4 或 HTTP 契约规定。历史 React 线的 OD-01…OD-04（DEV-TASK-165/169 Owner Decision Record）仅属历史背景，不作为 Vue 3 实现依赖、能力证据或权威依据。

## 3. Goal-chat 初始状态

1. 进入 Goal-chat 时默认呈现 **GoalDiscussion** 时间线（V0.4：Goal 级讨论由 GoalDiscussion 承担，不存在 Root Subject）。
2. 不要求预先填写 Goal、Subject、Project、执行参数；允许内容为空。
3. 用户自然语言开始讨论；消息写入 GoalDiscussion。
4. Goal 草稿/确认沿用 V1.0 §3.3：LLM 展示草稿，用户明确确认才 Confirmed；修改已确认 Goal 回到 Pending。
5. OwnerScope 默认 Product，仅当主要目标明确属于一个 Project 时归属该 Project（开发交付要求 §3.1 保留）。

## 4. Discussion 导航与切换

### 4.1 导航结构（Subjects 区）

```
Goal 讨论（GoalDiscussion 入口，置顶）
└─ Subject 树（轻量树形列表，表达 derives_from 父子层级）
   ├─ Subject A（当前 Discussion 标识，若正在浏览）
   │   ├─ 分支 B（标记：当前方向 ← 若被父 A 的 current_direction 指向）
   │   ├─ 分支 C（标记：最终结论 ◆ 若被父 A 的 final_conclusion 指向）
   │   └─ 分支 D（未选，正常可见，可恢复）
   └─ Subject E
```

- 每个条目至少显示正式名称；当前 Discussion 有清晰选中态。
- **未选分支保持可见**（V0.4 §8.5）：不得呈现为已废除/已归档/已删除；其历史完整保留。
- abolished Subject 在树中保留为历史条目（灰显/ abolition 标识），可查看其归档 Discussion 的只读历史（NIT-4），不可再写入。
- 不需要独立 Branch 管理器、关系图编辑器或拖拽管理（V1.0 §5.5 保留）。

### 4.2 切换行为

用户选择导航项后原子更新：① 标题/上下文标识；② 消息时间线；③ 输入框目标；④ Context Panel 高亮（V1.0 §6.1 四项同步保留，重锚定到 Discussion）。

- URL 需承载稳定标识符（TB-015）：`/goal-chat/:goal_chat_id?discussion=<discussion_id>`；Subject 详情抽屉打开时附 `&subject=<subject_id>`。刷新/直开可凭 ID 重建视图；业务数据不入 URL。
- 切换 Discussion 不改变任何 Subject/Discussion 生命周期状态，不产生消息迁移（V0.4 §5.4.2 规则 10）。

### 4.3 切换的统一刷新语义（继承集成验收补遗 §2.1，重锚定）

每次切换作为一个操作统一更新当前 Discussion 的全部工作面：当前 Discussion 身份、消息集、（SubjectDiscussion 时的）工作认知 cognition_digest、该 Subject 的 Outputs 视图、Context Panel 高亮；**不得仅执行前端路由切换**。数据一律以后端返回为准，前端不自行过滤/伪造。

## 5. 消息呈现与显式引用

### 5.1 消息流（R5 修订：统一时间线；修订轮 2 B3：分页/过滤/并发新增/刷新语义）

- 当前 Discussion 主时间线 = **统一时间线**：自有消息与显式引用条目按服务端统一序号（`sequence ASC`，单一递增序列，数据库级跨类型唯一且严格追加、不可修改/删除；排序键仅 `sequence`，不保留 `(sequence,id)` 双排序语义）单一序列呈现（API 契约 §3.1 `timeline`）；可见性由服务端保证，前端不得隐藏/过滤模拟隔离。
- 自有消息作者区分为 User / Team（AI 统一团队回复，可带参与角色元数据）/ System；每条团队回复对应一次 Execution（唯一最终回复）。
- **分页**：首屏请求无 `cursor`；「加载更多」/触顶加载使用服务端返回的 `next_cursor` 原样回传（不透明串，前端不得解析、拼接或构造）。`next_cursor=null` 即到底，不再请求。不得整流拉取后前端过滤；不得在前端按 `sequence` 排序或去重（顺序与身份由服务端 `entries` 权威给出；条目身份用 `entry_kind + sequence`）。
- **kind 过滤**（如「全部 / 仅消息 / 仅引用」）：切换过滤 = 以新过滤参数从首屏（无游标）重新加载；同一过滤下加载更多沿用该过滤对应的 `next_cursor`。过滤只缩小同一有序流，不改变已返回条目的顺序；服务端对「游标与过滤不匹配」返回 400 `invalid_cursor`，前端应提示并回到首屏重新加载，不得静默重试旧游标。
- **刷新**：手动刷新/状态轮询完成刷新（若实现采用 §5.3 候选条件轮询）/切回当前 Discussion 时，重置游标并从首屏重新加载（或等价地以服务端最新页替换已加载集合）；刷新后若在途 Execution 完成，新的 team_reply 依其统一 `sequence` 出现在末尾。
- **并发新增**：分页期间其他成员/异步回复新增的条目只会取得比现有条目更大的 `sequence`，因此只出现在当前已加载前缀之后的页或下次刷新；已加载页不重排、不重复。前端不做乐观插入的自造序号；提交成功后的用户消息以服务端响应中的 `sequence`/条目为准。同一游标重复请求（如网络重试）返回相同页，前端幂等合并即可（按 `entry_kind + sequence` 去重）。
- 错误态：`invalid_cursor` 清理本地游标并重新首屏加载；其他读失败按统一错误呈现，保留已加载内容不丢。

### 5.2 显式引用呈现（V0.4 §4.3/§8.5；R5 修订；修订轮 2 字段统一 `sequence`）

- 引用条目在时间线中按统一序号排序出现（字段 `sequence`，与消息同义；不使用 `target_sequence`），必须**携带来源标识**（来源 Discussion 名称 + 来源消息定位 + 来源分支状态），与自有消息在视觉与语义上区分；不得伪装成本 Discussion 消息。
- 引用正文为**实时读取**（服务端返回全量来源消息，前端不本地缓存副本作为权威）；来源分支 abolished/archived 时正文照常渲染并显示「来源分支已废除/已归档」标识（历史保留可读，NIT-4）；来源为迁移存量的 `legacy_inactive` 时同样实时渲染，并显示「历史保留（legacy_inactive）」且不提供任何写入/指针/废除入口；引用永不断链（来源消息无删除路径）。UI 不引入引用「失效/已删除」状态。
- 引用由用户显式发起（选择器：从 GoalDiscussion 或来源 SubjectDiscussion 选取消息）；新建 Subject 不自动建立引用。
- 引用不可复制正文归属、不转移所有权。
- **引用的生命周期**：Owner 已决定 Alpha 不提供显式引用移除；引用创建后持续存在。UI 不提供任何移除入口、不渲染可移除暗示。未来若需新增移除能力，必须作为新的产品决策提交 Owner。

### 5.3 Execution 状态呈现（V2.1 候选交互方案；权威分层见本节）

> **权威分层（F-3 澄清）**：本节区分四个层次——① HCI-01 V0.4 已接受的领域语义；② Owner 接受并登记的 provider-owned HTTP API 契约（服务端行为）；③ V2.1 提出的客户端交互候选方案；④ 实现任务开工时须重新核验的前端工程约束。REST-first 条件轮询及其参数仅属于第 ③ 层候选建议，不是 V0.4 已接受的产品语义，也不是 HTTP 契约已批准/强制的客户端调度策略；旧 React 线 OD-01…OD-04 的历史决定不作为 Vue 3 的权威依据。

#### 5.3.1 已接受的语义与契约（本节不得改写）

- **V0.4 已接受领域语义**：Execution 绑定触发它的源 Discussion 与源 Message，最终回复归属源 Discussion；Execution 完成时即使用户已切换到其他 Discussion，回复也只写回源 Discussion（V0.4 §6.1、§9.2、I-08、AC-06）。同一 Subject 存在 queued/running Execution 时阻止废除且不自动取消（V0.4 §7.4、I-11、AC-12）。既有 Execution 的 fencing、lease、claim generation、唯一最终回复、重试、取消、预算与审计不变量不因本规范被重新定义（V0.4 §6.1）。**V0.4 未规定客户端轮询间隔、页面可见性调度或失败退避参数。**
- **Owner 接受并登记的 HTTP API 契约**：服务端行为以 §1/§14.1 所述被 Owner 接受并登记的 [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) 版本为准（该候选当前整体仍为 `DRAFT`；既有 Owner 接受 baseline blob `fae469d8…`，修订轮 6 新 blob `ba3af590…` 待核对）。沿用既有 Goal-chat REST 面的时间线/消息读取与 Execution 读取/取消端点语义（如 §3.1 `GET .../discussions/{did}/timeline`、消息追加 `POST .../discussions/{did}/messages`）；同一 Discussion 存在 queued/running Execution 时消息追加返回 409 `discussion_execution_conflict`（U-2 串行简化）。**HTTP 契约只约束服务端行为，不定义也不自动批准客户端轮询调度策略或参数。**
- **完成事实**：以服务端时间线/消息读取结果中出现对应 `team_reply`（唯一最终回复）作为 Execution 完成事实；不在客户端伪造成功/失败结论。

#### 5.3.2 V2.1 提出的客户端交互候选方案（候选建议；未经单独接受不构成强制契约或实现授权）

- **REST-first 条件轮询（V2.1 候选交互方案）**：建议使用既有 Discussion 消息/时间线读端点进行条件轮询来观察在途 Execution 的完成事实。保留该方案作为 V2.1 候选，但不将其表述为 V0.4 或 HTTP 契约的强制要求；也不以旧 React 线 OD-01 的历史决定作为其权威依据。
- **候选参数（仅建议值，非强制契约）**：初始间隔 `2500ms`、页面隐藏时暂停轮询、失败时退避（含退避策略与恢复时机）。以上参数均为 **V2.1 候选建议**，未经 Owner/项目控制会话单独接受不得视为强制契约或已批准协议；实现任务可在保持候选交互目标（及时获知完成事实、避免无谓请求）的前提下，基于开工核验的前端工程实际能力调整参数并记录理由。
- **候选 UI 行为（建议）**：本候选不引入流式/进度/工具活动展示（属于 V2.1 候选范围建议，不是 V0.4 已接受语义）；同一 Discussion 存在 queued/running Execution 时禁用发送并明确显示「处理中」（与既有 HTTP 409 `discussion_execution_conflict` 契约一致）；刷新/重连后若末条为用户消息且无对应回复，显示中性「状态未知 / 等待回复」，不推断成功/失败、不伪造失败结论。
- **异步回复（沿用 V0.4 已接受语义）**：回复写回源 Discussion；用户切走后，回复不出现在当前浏览的其他 Discussion，回到源 Discussion 可见（V0.4 §9.2）。

#### 5.3.3 实现任务开工时需重新核验的前端工程约束（未验证；不虚构能力）

- Vue 3 实现任务开工时须对 `Idevance/ai-pm-frontend` 当前 main 重新做源码审计并固定基线：现有 HTTP client 与 contracts/DTO、路由与组件生命周期、Pinia 状态归属、页面可见性（Page Visibility）处理、认证令牌刷新与轮询/重试的交互、既有轮询/退避/取消或 composable 能力、以及 Vitest 测试基础设施。
- 若 §5.3.2 候选参数/机制与现有 Vue 3 工程实际能力存在差异，须记录为**开工时核验项**，由实现任务提出适配方案或另行提交对候选参数的评审；不得在开工前把候选描述为已验证的实现能力，也不构成实现授权。

## 6. Subject 创建与派生（分支）

1. LLM 可建议创建 Subject（标题/描述以建议形态呈现）；用户确认才创建（V1.0 §5.3 保留）。
2. 创建即建立一对一 SubjectDiscussion；**新 Subject 零历史继承**——不自动引用 GoalDiscussion 或父 SubjectDiscussion 任何消息（V0.4 I-07；UI 不得出现「继承历史」暗示）。
3. 派生（在父 Subject 下创建分支）只记录来源关系；无来源消息锚点要求（OQ-11）。
4. 创建成功后明确询问「是否现在切换到新 Subject」；未选择前不自动切换（V1.0 §5.4 保留）。
5. 从父 Subject 的 Discussion 中显式引用历史消息进入新分支上下文，走 §5.2 引用流程，属独立的用户动作。

## 7. 分支选择、当前方向与最终结论（V0.4 §5.4/§9.4）

### 7.1 交互位置与形态

- 在父 Subject 的分支列表（Subjects 区树内父节点展开处或父 Subject 详情抽屉）提供两个独立控件：「设为当前方向」「设为最终结论」。
- 两个控件是**独立操作**，可分别设置/改选/清空；均可为空；可指向同一分支（V0.4 §5.4.3）。
- 可选目标仅为该父 Subject 的 **active 直接子分支**； abolished 子分支不出现在可选目标中（历史展示区除外）。

### 7.2 行为规则

- 设置/改选/清空只更新对应指针；**不得隐式切换当前 Discussion**（§8.5：设置方向/结论 ≠ 打开分支讨论）；不改变任何 Subject/SubjectDiscussion 生命周期、消息归属、Execution、Output（V0.4 §9.4）。
- 清空当前方向不清空最终结论，反之亦然（I-26）；UI 呈现两个独立状态标识（如「→ 当前方向」「◆ 最终结论」）。
- **恢复（Recovery）是独立动作**：打开未选分支继续讨论（进入其原 SubjectDiscussion）；恢复入口文案不得表述为「选择/采纳」；恢复不改变父级或该分支内部的当前方向与最终结论（V0.4 §9.5，MINOR-1）。
- 多层嵌套：各级指针独立呈现，父级操作不改变子级标识（AC-28）。

### 7.3 权限边界（AC-22/I-20）

- 以上操作仅可由用户触发；AI 消息中的建议不得渲染为可一键写入指针的自动化动作；前端不得为 AI/自动化身份暴露这些控件的服务端调用（服务端亦拒绝，见 API 契约）。
- AI 可呈现分支比较/推荐文案，但推荐内容不得自动落入任何指针。

## 8. Subject 废除（V0.4 §7.4/§7.6/§9.3）

### 8.1 废除入口与二次确认

- 废除仅由用户从 Subject 条目/详情抽屉发起；AI/自动化不得触发。
- 确认界面必须完整展示 V0.4 §7.6 六项：① 不可逆，原 Subject 不能恢复；② 其 SubjectDiscussion 将变为 archived/只读；③ 历史 Message/Execution/Output 全部保留不删除；④ 若它是直接父的当前方向/最终结论目标，废除成功将清除对应指针（两者均指向则均清除）；⑤ 清除后系统不自动改选替代分支；⑥ 存在 queued/running Execution 时操作将被拒绝且不自动取消。
- 确认按钮表达明确废除意图（如「确认废除」+ 输入/二次点击）；关闭弹窗、切换 Subject、AI 建议均不构成确认。

### 8.2 废除请求与拒绝呈现

- 前端提交废除请求须携带用户确认事实（交互事实由服务端校验授权规则约束，见 API 契约）。
- 服务端拒绝（409 在途 Execution）时：展示存在在途 Execution、状态未变、引导用户按既有流程处理 Execution 后重试；**不得显示「已为你取消执行」**。
- 成功后：Subject 树灰显该条目（abolished 历史保留）；其 Discussion 只读；父分支上的对应指针标识消失；不出现任何「自动改选」结果。

## 9. 正式命名确认（V0.4 §3.4/§9.7）

- Goal Name 与 Subject Name 正式建立/修改必须经用户确认动作；用户直接输入即确认来源。
- AI 命名建议仅以建议形态呈现：不预填正式名称输入框为已确认状态、不自动提交；用户采纳时由用户执行确认动作。
- 前端不得为 AI 身份提供改名提交通道；改名请求由用户身份发起（服务端二次校验）。

## 10. Subject 详情抽屉内容（沿用 V1.0 §7 权威边界）

- **Overview**：讨论目的、范围、状态（active/abolished）、当前方向/最终结论标识（若为父级）、已形成主要结论、未解决问题。
- **Domain Context**：Subject 工作认知（cognition_digest，LLM 维护、可展开/刷新）+ 相关正式领域对象（摘要→详情，标注权威领域 KB/PC/ProjC，可追溯，不可修改）+ 刷新比较（后端提供比较结果；后端缺能力时显示依赖/未实现，不伪造）。
- **Outputs**：当前 Subject 自身形成的已保留 Outputs 及经授权流程明确提供给该 Subject 的 Outputs；列表含标题、摘要、来源、成熟度；保留≠采纳；跨 Subject 不自动互见（V1.0 §7.3 + Output 补遗保留）。
- archived（所属 Subject 已废除）时：整块只读，历史可追溯（NIT-4）。

## 11. Output 交互（保留 V1.0 §7.3/开发交付要求 §3.6/Workspace 补遗全部动作语义）

形成/保留、引用、明确采纳（Explicit Adoption）、交接（Candidate Handoff）四个动作相互独立；LLM 草稿不自动持久化；Goal-chat Completed/Cancelled 后已保留 Outputs 继续存在；引用/查看/修改不改变 owner（恒为 GoalChat）与来源 provenance。UI 层面要求与 V1.0 一致，容器按 §2.3 抽屉呈现。

## 12. Goal-chat 完成/取消与交接

沿用开发交付要求 §3.8/§3.9：仅用户可确认 Completed/Cancelled；Completed 允许零/多项 Output 交接且需明确确认；Cancelled 不交接；Candidate Intake 接收端不可用时如实告知不可提交。UI 不呈现 CUT ID/状态镜像。

## 13. UI 状态与信息一致性

| 信息 | 归属/上下文 |
|---|---|
| Goal | GoalChat |
| GoalDiscussion / SubjectDiscussion | 各自独立持久身份；当前 Discussion 是客户端阅读/写入目标 |
| Message | 恰属一个 Discussion；归属不可变 |
| 分支选择（当前方向/最终结论） | 父 Subject 的两个独立持久指针；非生命周期状态 |
| Subject 生命周期 | active / abolished（V0.4）；`legacy_inactive` 仅作迁移存量只读历史保留态出现（非 V0.4 生命周期、不可写入/指针/废除，UI 只读展示）；SubjectDiscussion：active / archived（archived 来源：所属 Subject 废除，或迁移分诊为 abolished/legacy_inactive） |
| Outputs | GoalChat 所有；来源 Discussion/Subject 为 provenance |

不得混淆：当前 Discussion 与 Subject 生命周期；未选分支与 abolished；引用内容与自有消息；AI 建议与用户确认；保留与采纳；恢复与选择。

## 14. 依赖与边界声明

1. **后端与契约依赖**：本规范的领域语义以 HCI-01 V0.4 accepted candidate 为权威；全部服务端数据与 API 线路行为以 [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md)（被 Owner 接受并登记的版本；该候选当前仍为 `DRAFT`，不得当作已接受契约）为准；后端未提供的能力按依赖/未实现标注，不伪造（V1.0 §13 原则保留）。**HTTP 契约只约束服务端行为，不定义也不自动批准客户端轮询调度策略；§5.3 的 REST-first 条件轮询与参数为 V2.1 候选建议，不是已接受契约。**
2. **DEV-TASK-165 / DEV-TASK-167**：此前面向 React 的架构与 app-shell 工作已按 DEV-决策-031 暂停，保留为历史证据，不作为 HCI-01 Vue 3 实现的前置依赖。未来实现任务须对 `Idevance/ai-pm-frontend` 当前 main 做独立架构与源码审计，确认状态归属、API client、路由、Human Gate、消息生命周期、幂等/重连与测试护栏。
3. **Vue 3 基线**：`ai-pm-frontend` README 与 package manifest 已确认 Vue 3 主栈；此处不把单次读取当作未来实现基线，开工时必须重新固定精确 commit、锁文件、脚本、CI 状态和可复用组件。
4. **Figma**（Frame 落地 Owner 裁定暂缓，规格直供）：V1.0 规格中的 fork 可见性/Root Subject Frame（如「15 - Context switch · Fork visibility boundary」）与 V0.4 冲突，需按本文重新对齐后再另行授权落地；本候选不修改 Figma 文件。
5. **桌面端**：[桌面端交互讨论收敛补充 V0.1] 的布局/可调整/收起能力保留；其 Discussion 导航与 Goal 级讨论表述按本文 §4 对齐。
6. **国际化**：Vue 3 实现沿用 `ai-pm-frontend` 现有 i18n 机制与 zh/en 资源组织；具体命名空间与文案校验按该仓库开工时基线执行。
7. **TB-015**：§4.2 URL 方案满足详情可独立寻址；Subject 详情抽屉属轻量预览+操作入口复合体，其 Outputs/Domain Context 明细如需独立深链，由实现 Task 按 TB-015 判定法逐项复核。
8. **客户端轮询候选状态（F-3 澄清）**：§5.3.2 的 REST-first 条件轮询、初始 2500ms、页面隐藏暂停、失败退避等均为 V2.1 候选建议，未经单独接受不得视为强制契约或实现授权；与 Vue 3 工程实际能力的差异列为开工时核验项（§5.3.3），不虚构已验证能力，不改写 V0.4 领域语义或 HTTP 契约。

## 15. UI 验收标准（AC-UI-2xx 系列；与 V0.4 AC 的映射见追溯矩阵）

| ID | 场景 | 通过条件 |
|---|---|---|
| AC-UI-201 | 初始进入 | 只显示 GoalDiscussion 交互，不要求表单；不出现 Root Subject 概念 |
| AC-UI-202 | Goal 逐步确认 | LLM 草稿不自动确认；用户明确确认才 Confirmed；修改回 Pending |
| AC-UI-203 | 首个 Subject 创建 | 用户确认创建后出现一对一 SubjectDiscussion；无历史继承；询问是否切换且不自动切换 |
| AC-UI-204 | Discussion 切换四项同步 | 标题/时间线/输入目标/Panel 高亮原子更新；URL 携带 discussion ID；刷新可重建 |
| AC-UI-205 | Discussion 历史隔离 | 各 Discussion 只显示自有消息 + 显式引用；互不串扰；前端无过滤逻辑依赖 |
| AC-UI-206 | 显式引用呈现 | 引用条目带来源标识，视觉与语义区分于自有消息；按统一序号排入时间线；引用持久存在（**Alpha 无移除入口，U-6**——原稿「移除引用不影响来源」措辞废止，避免暗示可移除）；来源 abolished/archived 时正文照常渲染并附状态标识 |
| AC-UI-207 | 异步回复回源 | 发起 Execution 后切走；回复写回源 Discussion；当前 Discussion 不出现该回复 |
| AC-UI-208 | 当前方向/最终结论独立控件 | 两控件独立设置/改选/清空；互不影响；abolished 目标不可选 |
| AC-UI-209 | 选择不切换 | 设置方向/结论不切换消息流；打开分支讨论才切换 |
| AC-UI-210 | 恢复不隐式选择 | 恢复动作沿用原 Discussion 与历史；方向/结论指针保持原值；文案非「选择/采纳」 |
| AC-UI-211 | 未选分支可见 | 未选分支正常可见可恢复；不呈现为废除/归档/删除 |
| AC-UI-212 | 废除二次确认 | 六项信息完整展示；确认按钮明确；关闭弹窗/切换不构成确认 |
| AC-UI-213 | 在途执行拒绝呈现 | 409 时展示在途信息，不伪造取消；状态不变 |
| AC-UI-214 | 废除后状态 | abolished 灰显历史条目；Discussion 只读可追溯；父指针标识消失；无自动改选 |
| AC-UI-215 | 命名确认 | AI 建议不预填/不自动提交；用户输入即生效；AI 无改名通道 |
| AC-UI-216 | Output 四动作分离 | 保留/引用/采纳/交接互不自动触发；草稿不持久化 |
| AC-UI-217 | 权威边界 | 工作认知与正式领域对象区分；刷新不改权威对象；缺能力如实标注 |
| AC-UI-218 | Execution 等待语义（V2.1 候选方案核验） | 按 §5.3 候选交互方案：同 Discussion 在途期间禁用发送；以既有读端点条件轮询确认 `team_reply` 完成事实；刷新后中性未知；初始 2500ms/页面隐藏暂停/失败退避等参数为候选建议、非已接受契约 |
| AC-UI-219 | 终态保护 | Completed/Cancelled 后拒绝新写入；继续探索新建 Goal-chat |
| AC-UI-220 | OwnerScope 拒绝 | 无权/跨 tenant 拒绝且不泄露存在性 |
| AC-UI-221 | 时间线分页/过滤/刷新稳定（B3 修订轮 3） | 「加载更多」原样使用 `next_cursor`（游标绑定 GoalChat/Discussion/生效 kind，客户端不解析构造）；切换 kind 过滤从首屏重载且游标不跨过滤/跨 Discussion 复用（`invalid_cursor` 时回退首屏）；分页期间并发新增只出现在后续页或刷新后，已加载页不重排不重复；同一游标重复请求幂等合并（按 `entry_kind+sequence`）；前端不做本地排序或自造序号，排序与身份完全以服务端 `sequence ASC` 为准 |
| AC-UI-222 | legacy_inactive 只读展示（B2） | 迁移存量 `legacy_inactive` 的 Subject/Discussion 可只读浏览与历史引用实时渲染，标注历史保留；无写入、无指针选择、无废除入口；不呈现为 abolished（无 abolished_at 语义）；不出现于新写路径 |


## 16. DEV-决策-032 对齐（V2.1；项目级权威）

- **U-5 已决（DEV-032 D32-1）：旧 Alpha 数据映射保留（Option A），不存在「清空重建」候选。** UI 仅将迁移后 `legacy_inactive` 作为历史只读内容呈现；不得提供写入、指针选择或废除入口，不呈现为 abolished、不伪造 `abolished_at`。所有旧 `inactive` 行在迁移前由 Owner 逐行授权分诊；UI/AI 不代替分诊。迁移前盘点、可恢复备份及恢复验证证据属迁移前置，不在本 UI 规范中执行。
- **U-6 已决（DEV-032 D32-2）：Alpha 不提供引用移除、撤销或删除能力。** 引用创建后持续保留；不改变来源对象或消息所有权；不得提供移除/撤销/删除控件、API、删除状态或等价隐式清理、可移除暗示；将来如需改变语义，须由 Owner 另行提出并接受新的产品决策。
- **前端方向已决（DEV-032 D32-3）：Vue 3 为唯一规划方向。** 本规范目标实现仓库为 `Idevance/ai-pm-frontend`；旧 React 前端方向（`Idevance/frontend`、PR #7、DEV-TASK-165/167 依赖、OD-01…OD-04）已被 DEV-031/032 supersede，仅作历史背景，不依赖 React app shell，不形成双端策略。
- **轮询权威分层（F-3 澄清）**：V0.4 保持领域语义权威但未规定客户端轮询参数；HTTP 契约候选仍为 `DRAFT` 且不自动批准客户端调度策略；§5.3 的 REST-first 条件轮询与初始 2500ms、页面隐藏暂停、失败退避仅为 V2.1 候选建议，未经单独接受不构成强制契约或实现授权；OD-01 等旧 React 线历史决定不作为 Vue 3 权威依据。
- **语义与状态边界**：HCI-01 V0.4 保持领域语义权威；本文 V2.1 已获 Owner 接受并通过 PR #70 合并进入 `main`（2026-12-27）。本次接受不改变 §5.3.2 中轮询参数仍属候选建议的限定，也不授权 DEV-TASK-177 激活或任何实现、迁移、数据分诊、发布或部署。
