# React 前端交互状态矩阵 V0.1

- 日期：2026-12-26（2026-12-27 同步 Owner AI Chat Scope 澄清）
- 状态：**DESIGN CANDIDATE / 待独立 UX 评审**
- 任务：DEV-TASK-166
- Owner 澄清来源：[Issue #55 评论（2026-12-27 AI Chat Scope）](https://github.com/Idevance/dev-ai-om/issues/55#issuecomment-8106362634)
- 设计基线：[React 前端原生交互模型 V0.2](../../docs/设计/React前端原生交互模型与体验方向-V0.2.md)
- 页面线框：[核心页面线框与交互说明 V0.2](../../docs/设计/React前端核心页面线框与交互说明-V0.2.md)

本矩阵约束 UI 表达，不取代服务端 API、状态机、授权或业务规则。若服务端契约未提供某种操作/状态，UI 不得自行补造。

## 0. Shell、AI Chat Scope 与 Goal-chat

AI Chat 是 V1 Shell 持久独立入口，不是 Goal-chat Discussion。每个 AI Chat 会话的 Scope 为 Product 或独立 Project，互斥且创建后永久不可变；历史会话永久保留原始 Scope。Goal-chat 既有交互规则（Subject Workspace、Domain Context / 正式领域对象、Output、讨论记录）不变。

| 场景 | 前置/触发 | 允许 UI 状态 | 成功后 | 失败/边界 |
|---|---|---|---|---|
| AI Chat 未选择 Scope | 用户打开 AI Chat 区域或新建会话 | Scope selector / Initial | 用户显式选择 Product 或符合条件的独立 Project 后创建会话 | 不自动选择；不创建无 Scope 会话；选择器不得列出有 Product 关联的 Project |
| AI Chat 读取（已选 Scope） | 已选定 Scope | Loading / Empty / Unavailable / Forbidden | 只显示该 Scope 的会话列表与消息 | 不混入其他 Scope 会话或其他入口（Goal-chat）会话 |
| AI Chat Scope 切换 | 用户显式切换当前 Scope 选择 | Switching / Loading | 只改变新建会话或历史恢复的目标 | 不重新指派、迁移或合并既有会话；历史会话永久保留原始 Scope |
| AI Chat 历史恢复 | 用户从历史打开既有会话 | Loading / Restored | 会话以创建时的原始 Scope 与上下文恢复，并可见标识原始 Scope | 不以当前选择覆盖原始 Scope；不可访问时 Forbidden / Not found（按契约） |
| Product-bound AI Chat 讨论下属 Project | 会话 Scope = Product | 会话正常工作，可引用/讨论该 Product 下属 Project | 引用与结果归属原 Product Scope | 不因讨论下属 Project 改变会话 Scope；不把会话呈现为该 Project 的会话 |
| AI Chat 未连接 / 不可用 | AI Chat 后端能力未接通或服务不可用 | Not connected / Unavailable / Degraded | 说明状态依据并提供重试 | 不伪造已发送/回复/流式状态；状态未知标 Unknown |
| Goal-chat 读取 | 当前 Product URL 已解析 | Loading / Empty / Unavailable / Forbidden | Main Area 显示该 Product scope 的 Goal-chat（HCI-01 规则不变） | Goal-chat 不进入 AI Chat 区域；不推断关联 Project |
| Goal-chat 与 AI Chat 同时可见 | 用户处于 Goal-chat 且 AI Chat 已选 Scope | 两个入口分别显示各自 Scope / 身份标识 | Goal-chat 与 AI Chat 独立工作 | 不共享会话、Subject、消息、Execution、Outputs、Context 或 History |
| Scope / OwnerScope 不可访问 | 服务端返回 403/404 或资源不可见 | Forbidden / Not found（按契约） | 无 | 不用 URL、缓存标签或 Product-Project 关系推断授权 |
| Focus Mode / 响应式折叠 | 用户进入 Focus Mode 或窄屏布局 | Expanded / Collapsed / Drawer | 恢复后回到原区域与原始 Scope | 不丢失 Scope 选择、Conversation、Context 或草稿；不把不同 Scope / 入口会话合并 |

## 1. 全局数据状态

| 状态 | 触发条件 | UI 表达 | 用户可做什么 | 禁止行为 |
|---|---|---|---|---|
| Initial | 尚无请求 | 初始引导 | 开始任务 | 伪造历史数据 |
| Loading | 请求中 | Skeleton / progress | 可安全取消的本地导航 | 显示 Empty |
| Empty | 成功且无记录 | 明确空状态 | 创建/开始真实支持的流程 | 显示服务故障 |
| Unavailable | 服务端明确不可用 | 能力不可用说明 | 重试/离开 | 显示为空 |
| Not connected | 产品目标存在但 provider 未接通（含 AI Chat 能力未接通） | 未连接 | 查看说明 | 伪造 provider 数据 |
| Mapping pending | 资源目标与实现映射未确认 | 映射待确认 | 查看可用当前实现 | 把实现能力重命名成正式 provider |
| Degraded | 部分数据/能力可用 | 说明可用部分和缺口 | 使用可用部分 | 隐藏缺失部分 |
| Stale | 缓存/快照可能过期 | 标明更新时间/可能过期 | 刷新 | 声称实时 |
| Forbidden | 服务端拒绝访问 | 无权/不可用（不泄露资源存在性） | 返回安全位置 | 展示受保护内容 |
| Conflict | 版本/状态冲突 | 数据已变化 | 刷新；保留草稿 | 自动覆盖或重放副作用 |
| Unknown | 无法判断权威状态 | 状态未知 | 查询/刷新 | 显示成功或失败定论 |

## 2. Goal-chat 与消息

| 场景 | 前置/触发 | 允许 UI 状态 | 成功后 | 失败/边界 |
|---|---|---|---|---|
| 初始进入 | Goal-chat 可访问 | Conversation-only | 用户可直接输入 | 不展示虚构 Goal/Subject |
| 发送消息 | 用户提交 | Submitting | 服务端返回 message + execution reference 后标记 Accepted | 网络失败保留草稿；幂等重试须复用相同 key |
| Execution 进行中 | 有权威执行状态 | Accepted / Running 等来源状态 | 关联回复与源 Subject | 不把 Accepted 说成 Running |
| 收到响应 | 后端消息/Envelope 到达 | 普通消息或八类 Envelope | 按类型渲染 | 未知/无效 Envelope 降级普通文本 |
| 无实时通道 | 无 SSE/WS 契约 | 用户可刷新/重新读取 | 用服务端读面恢复 | 不模拟 token streaming |
| Subject 切换 | 用户选择 Subject | Loading target context | Conversation/input/Workspace 同步 | 失败时保留原上下文，不显示混合数据 |
| 页面刷新 | 恢复当前路由 | Rehydrating | 从服务端重读消息与执行事实 | 不将过期本地状态视为权威 |
| Generation cancel | 当前 API 未核实单次生成取消 | 不显示取消控件 | N/A | Goal-chat lifecycle cancel 不可冒充 generation cancel |
| Goal-chat complete/cancel | 用户执行受支持生命周期动作 | 明确确认/提交状态 | 服务端终态 | 不影响或取消无关后台 Execution，除非契约明确规定 |

## 3. Goal 与 Subject

| 场景 | 前置/触发 | 允许 UI 状态 | 成功后 | 失败/边界 |
|---|---|---|---|---|
| Goal 草稿 | LLM 提出 | Draft / Pending | 可编辑、可明确确认 | 普通自然语言认可不等于确认 |
| Goal 确认 | 用户明确确认 | Confirming | 服务端 Confirmed | 失败保持 Pending |
| 修改已确认 Goal | 用户修改 | Pending / Updating | 服务端返回新状态 | 不沿用旧 Confirmed 标识 |
| Root Subject 建议 | 讨论形成主题 | Suggestion | 用户确认后进入 Workspace | 未确认仍处初始 Conversation |
| 创建 Child Subject | 用户确认创建建议 | Creating | 创建成功后询问是否切换 | 不自动切换；失败保留编辑内容 |
| 切换选择 | 创建成功 | Awaiting switch choice | Switch / Stay 两种显式结果 | 未选择前维持原 Subject |
| Subject 切换 | 用户从导航选择 | Loading / Switching | 三个上下文面同步 | 失败回滚到原 Subject |
| Fork 历史 | 打开 Child | Loading lineage history | 仅显示 Fork 边界内祖先消息 + 当前 Child 消息 | 不显示兄弟 Subject 后续消息 |
| Parent 导航 | 当前是 Child | 显示直接 Parent 链接 | 返回直接父 Subject | 不错误跳到 Root（除非直接父就是 Root） |
| Subject Active/Inactive | 服务端状态变化 | 单独展示 | 与 Current selection 分离 | 切换 Subject 不自动改变 Active |
| Execution 迟到回复 | 原 Subject 已非当前 | 归入 SourceSubjectId | 可提示原 Subject 有新消息 | 不注入当前 Subject 时间线 |

## 4. Subject Workspace

| 区域/操作 | 成功路径 | 缺失能力/失败路径 | 禁止行为 |
|---|---|---|---|
| Overview | 显示当前 Subject 的摘要/范围/结论/未解问题 | Empty / Unavailable 明确区分 | 不把 LLM 摘要当正式 Goal |
| Domain Context / Cognition | 显示工作认知摘要，注明 LLM-maintained | 无内容显示 Empty；服务不可用显示 Unavailable | 不伪造正式对象关联 |
| Domain Context / Domain Object | 显示服务端给出的引用、来源、版本 | 无对象显示 Empty；无权不泄露详情 | 不从 cognition_digest 猜测关联 |
| Refresh cognition | 只有后端有 refresh + compare 契约才启用 | 契约不足则 Not available / Contract pending | 不本地计算权威比较结果 |
| Outputs list | 当前 Subject 自有或显式授权提供的 Output | Empty / Unavailable | 不自动共享兄弟 Subject Outputs |
| Output detail | 显示正文、版本、来源 Message/Subject | 详情不可读时如实说明 | 不把查看/引用当采纳 |
| Retain Output | 用户明确动作，服务端确认 | 失败保留草稿；冲突提示刷新 | 不因 LLM 提议自动持久化 |
| Adopt Output | 用户明确采纳，且存在正式流程 | 无流程则不展示按钮 | 不伪造“已采纳” |

## 5. Harness Inbox

| 场景 | 成功路径 | 失败/权限路径 | 禁止行为 |
|---|---|---|---|
| 列表读取 | 显示服务端 Human Attention projection | Loading / Empty / Unavailable | 客户端合成项目或权限 |
| interaction_required | 显示原因、请求、deadline（若适用）和可处理权限 | deadline 缺失时标记契约缺口/不猜 | 不对所有事项套统一倒计时 |
| approval | 显示审批影响、决策人权限 | 无审批权限时仅可查看或隐藏 | 不显示伪造审批动作 |
| waiting | 显示等待原因与 since | 不显示倒计时 | 不把 since 当 deadline |
| 回复 | 输入 → Submitting → 服务端确认 | 403 无权；409 冲突；网络错误保留草稿 | 不自动重放 |
| 幂等重试 | 同一逻辑提交复用 idempotency key | 状态未知先查询，不创建新副作用 | 不因刷新生成新 key 重复提交 |
| 并发刷新 | 只更新列表权威状态 | 保留正在编辑的本地草稿 | 不覆盖输入 |
| 批量操作 | Alpha 不提供 | N/A | 不提供批量批准/拒绝 |

## 6. Execution

| 数据/操作 | 成功路径 | 缺失/失败路径 | 禁止行为 |
|---|---|---|---|
| Product Task list | 使用 Product-owned Task read surface | Empty / Unavailable | 不枚举 Project 合并伪全量 |
| WorkPackage list | 使用 Product-rooted read surface | Empty / Unavailable | 不推断 Task 完成即 WorkPackage 交付 |
| Task detail | 显示 Task state | Forbidden / Not found | 不把 Run state 代替 Task state |
| Run detail | 显示独立 Run state 与时间 | 状态未知则 Unknown | 不把 Task accepted 当 Run running |
| Delivery | 显示 delivery_state | 不可用则 Unknown/Unavailable | delivered != accepted/completed |
| Review/Acceptance | 显示权威审核事实 | 未发生则 Not yet reviewed | 不根据 delivery 推断通过 |
| Events | 只展示同一一致性边界内事件 | 跨 Project 不拼接伪全局 timeline | 不制造跨源顺序 |
| Retry/Cancel/Continue | 仅在真实 API + permission 存在时展示 | 403/409/5xx 按结果处理 | 不用本地按钮状态伪造执行状态 |

## 7. Resources

| 资源/状态 | 成功路径 | 缺失/失败路径 | 禁止行为 |
|---|---|---|---|
| KB / PC / ProjC | 作为 D20-3 正式目标分类展示 | 未接通标 Status not verified / Mapping pending | 不声称当前已连接 |
| Project Knowledge | 按实际 documents/search/references/index-state API 展示 | SERVICE_UNAVAILABLE 不显示为空 | 不自动等同 KB |
| Cognition | 按当前 overview/knowledge 读面展示 | 明确 Empty / Unavailable | 不启用 run-start/item decision |
| Project Goal | 按项目 Goal 读面展示 | 缺失如实标示 | 不从聊天文本伪造正式 Goal |
| Resource detail | 显示来源、Product/Project、版本 | Forbidden 不泄露存在性 | 不在 Resources 提供写入/治理操作 |

## 8. Response Envelope 展示

| Type | UI 形态 | 交互边界 |
|---|---|---|
| informational | 说明消息 | 纯展示 |
| recommendation | 建议块：理由/收益/风险 | 不自动执行 |
| proposal | 方案变更块：变化/影响/版本 | 不等于批准 |
| question | 问题组 | 用户回复仍走合法消息/交互通道 |
| decision | 决策说明 | 不把 LLM 文字伪装为 Owner 决策 |
| artifact | 成果卡片/详情 | 查看不等于保留/采纳 |
| action-request | 动作请求与权限/风险说明 | 必须通过 Human Gate 和服务端授权 |
| execution-result | 执行结果与证据 | 展示事实，不自行更新领域状态 |

未知类型、缺字段或版本不兼容：fail-closed，降级普通文本或安全错误提示；不得渲染成可执行控件。

## 9. 独立评审必查

- [ ] 关键状态是否都有明确、互不混淆的用户文案。
- [ ] 所有动作是否有服务端权威确认点。
- [ ] 错误后草稿是否保留。
- [ ] 页面刷新/深链接是否从权威数据恢复。
- [ ] 不存在自动 Subject 创建/切换、Output 保留/采纳或 AI 自我审批。
- [ ] 所有权限缺失、数据不可用和契约缺口都诚实呈现。
