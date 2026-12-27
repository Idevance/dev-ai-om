# DEV-TASK-174 — Goal-chat V0.4 HTTP API 契约候选（provider-owned）

- 日期：2026-12-27（修订轮 1：同日按项目控制会话评审 R5/R7 修订，修订记录见 [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md)）
- 状态：**DRAFT — DEV-TASK-174 交付候选（修订轮 1）；Draft 提案，未批准、不构成实施授权；中央协议修订由项目控制会话按 dev-ai-om 规则维护**
- 修订轮 1 要点：R5 = Discussion 读面统一为「时间线」单一呈现模型（自有消息 + 显式引用共用统一序号与游标，§3.1 重写）；R7-2 = 命名确认不再信任客户端布尔标记（§3.7 重写）；R7-5 = Subject 创建补幂等键、全表锁序/幂等列对齐物理模型 PM-14。
- 协议挂接：`IVP-AI-PM-HTTP-001`（现状态：Existing implementation inventory / full route-level extraction pending；本候选为其 §9 增量提案的正文依据，见 [IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md](IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md)）
- Provider：AI-PM backend（Idevance/ai-pm）；Consumers：Idevance/frontend（React）、ai-pm-frontend（遗留，过渡）、`/mcp` 外其他授权集成
- 语义权威：HCI-01 V0.4 + ODR；物理约束见[物理模型候选](BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md)
- 通用约定：路由前缀 `/v1/pm`；JSON；认证 = 既有平台 Bearer 会话（TB-002 不涉——Goal-chat 为 ai-pm 进程内 REST 面，无新服务间调用）；授权 = 既有 `ensure_scope_access`（OwnerScope Project/Product XOR 闸）链，全端点 fail-closed 404（无存在性泄露）；时间戳 RFC3339 UTC；ID 为 uuid。

## 1. 既有面（基线 @ master `05cbe10f`，保持不变部分）

既有 Goal-chat REST 面按路由清单（`apps/pm-api/src/pm_goal_chat.rs`；详见源审计报告 §4）：GoalChat 创建/详情/列表、Subject 创建（fork 语义，将退役）/列表、消息读取/追加、Execution 读取（D19-2 详情+参与视图）/执行级取消、collaboration-mode 切换、Goal 读写确认、Output CRUD、Workspace 视图、Domain Context / cognition / refresh、discovery、handoff、audit。

- **保留且行为不变**：GoalChat 创建（含 collaboration_mode）/列表/详情、Goal 族（list/create/update/confirm）、Output 族（create/get/update/retain；响应增量字段见 §6）、`GET /v1/pm/goal-chat-outputs/discover`（跨 GoalChat 发现，160 字符最小披露）、Workspace/Domain Context/cognition/refresh、handoff 族、complete/cancel GoalChat、Execution 详情/参与视图/执行级取消（DEV-TASK-168 ★4 路由）、collaboration-mode PATCH。member_team 无成员管理 REST（种子目录 `goal_chat.team_member` 三行，设计 §5.1 明示无管理 API）——本候选不新增。
- **退役（随迁移合并同 PR 移除，消费方同步切换）**：① `POST .../subjects`（fork 语义，`fork_message_id`，OQ-11）→ 由 §3.4 取代；② `POST .../subjects/{subject_id}/select`（current-subject 切换，`goal_chat.current_subject_id` 随 U-1 缺省移除）→ 由 Discussion 读面（§3.1）取代；③ `GET .../subjects/{subject_id}/messages` → 由 `GET .../discussions/{did}/messages` 取代；④ `POST .../messages`（body 携带 `subject_id` 的追加）→ 由 `POST .../discussions/{did}/messages` 取代。
- **行为变更**：消息读取/追加/Execution 锚从 MainConversation+Subject 重锚定到 Discussion（§3.1–3.3、§5）；`goal_chat_conflict` 的在途执行冲突码细化为 `discussion_execution_conflict`（旧码保留兼容期映射）。

## 2. 授权矩阵（全端点）

| 通道 | 条件 | 失败 |
|---|---|---|
| 全部读端点 | `ensure_scope_access`（Project：owning-Team 有效成员/显式 grant；Product：active human + product_member owner|member + product normal）+ tenant 隔离 | 404 `goal_chat_not_found`（fail-closed） |
| 用户专属写（追加消息、创建 Subject/引用、指针、废除、命名、Goal 确认、Output 写、完成/取消 GoalChat） | 上述 + `is_active_human`（principal.kind='human' AND active） | 403 `forbidden_for_caller`（AI/Worker/服务主体一律拒绝；I-12/I-20/I-21） |
| Worker 内部写（claim、fenced 更新、最终回复） | 不经 REST；进程内 worker 面（既有）；REST 不暴露 Worker 提交端点 | — |
| Execution 读取/取消/collaboration-mode | 既有 §8/IVP-AI-PM-HTTP-001 规则不变（OwnerScope；取消要求 active human） | 不变 |

**调用者身份区分（V0.4 §5.4.2 规则 8/§7.5）**：指针操作、废除、恢复辅助读取无特殊身份（读开放）；**写入类**（指针 PUT、废除 POST、命名 PUT、引用 POST、消息 POST、Subject POST、Output 写、Goal 写）一律 active-human-only。无任何端点接受“代表用户”的 AI 提交。

## 3. 新增/变更路由（V0.4 增量面）

### 3.1 Discussion 读面（R5 修订：统一时间线呈现模型）

**唯一消息呈现模型（与修订候选 §B §4/§5、UI 规范 §5、物理模型 PM-5 同一套语义）**：Discussion 可见集 = 自有消息 ∪ 显式引用条目，两类条目共用同一 Discussion 序号空间（消息 sequence 与引用 target_sequence 由同一 `next_sequence` 取号，Discussion 内跨类唯一且严格递增）；排序键 `(sequence ASC, id ASC)`；分页游标 = 该统一序号的 keyset（`sequence > cursor`），并发新增只出现在游标之后、已返回页永不重排。

| 路由 | 语义 |
|---|---|
| `GET /v1/pm/goal-chats/{gcid}/discussions` | 该 GoalChat 的全部 Discussion：`{goal_discussion: {id, created_at}, subject_discussions: [{id, subject_id, subject_title, status: active\|archived, abolished_subject_status: active\|abolished\|legacy_inactive, archived_at}]}`；I-01/I-02 直接投影 |
| `GET /v1/pm/goal-chats/{gcid}/discussions/{did}` | 单 Discussion 元数据（kind 由响应形状表达：含 subject 绑定 = SubjectDiscussion）；archived/终态只读标识 `writable:false` |
| `GET /v1/pm/goal-chats/{gcid}/discussions/{did}/timeline?limit=&cursor=&kind=` | **统一时间线分页**（自有消息 + 引用条目单一序列）；`cursor` = 统一序号的不透明游标；`kind` 可选过滤 `message\|context_reference`（缺省=全部，两种条目同序列返回）；响应 `{entries: [TimelineEntryView], next_cursor}`。TimelineEntryView = `{entry_kind: 'message'\|'context_reference', sequence, message?: MessageView, reference?: ReferenceView}`。MessageView = `{id, sequence, speaker: user\|team\|system, message_kind, content, metadata, attachments, actor_principal_id, created_at, execution_id?}`（team_reply 携带 execution_id）。**abolished/archived Discussion 读取照常放行**（只读历史，NIT-4） |
| `GET /v1/pm/goal-chats/{gcid}/discussions/{did}/context-references` | 显式引用**投影列表**（统一时间线的只读派生视图，非独立可见性面）：`{references: [{id, target_sequence, source_message_id, source_discussion: {id, kind, subject_title?, status: active\|archived\|abolished\|legacy_inactive}, source_message: {id, sequence, speaker, content_excerpt(≤240ch), created_at}, created_by, created_at}]}`；I-23 来源标识 |

ReferenceView（timeline 内引用条目）= `{id, target_sequence, created_by, created_at, source_discussion: {id, kind, subject_title?, status}, source_message: MessageView}`——**来源正文实时读取全量返回**（消息不可变且无删除路径，实时读取永远稳定；V0.4 §4.3「不复制正文」禁止内容快照/复制列）。呈现规则：来源 abolished/archived 时正文照常返回 + 附 `source_discussion.status` 供 UI 打「来源分支已废除/已归档」标识（UI 规范 §5.2）；引用永不断链（来源消息无删除路径，FK 保证存在）。

读授权：OwnerScope；timeline 与引用投影同按目标 Discussion 鉴权（无单独来源 Discussion 授权语义——同 GoalChat 内引用，来源内容已通过创建时校验）。

### 3.2 消息追加

`POST /v1/pm/goal-chats/{gcid}/discussions/{did}/messages`

- Body：`{content: string, client_submission_id: uuid}`（幂等键，Discussion 作用域唯一；`request_payload_fingerprint` 服务端按现行 JCS SHA-256 规则计算）。
- 服务端绑定：目标 Discussion 由路径解析（客户端不能以 lineage/当前态改变归属，V0.4 §11.2）；kind=user；speaker=user；同事务创建 Execution（queued，锚定该 Discussion+消息）。
- 成功：`201 {message: MessageView, execution: ExecutionView\|null, replay: false}`；幂等重放（同 client_submission_id 同指纹）：`200 {...同载荷, replay: true}`；同键异文：`409 idempotency_conflict`（沿用既有语义）。
- 错误：404 `discussion_not_found`（含跨 GoalChat/越权同口径）；409 `discussion_archived`（sd archived）；409 `goal_chat_not_active`（gd 随终态关闭/任意写于终态 GoalChat）；409 `discussion_execution_conflict`（同 Discussion 已有 queued/running Execution——V1 串行简化沿用，U-2）；400 `invalid_message`（空/超长 content）。
- 并发：goal_chat 行锁串行化（物理模型 PM-12）；无乐观头要求。

### 3.3 显式引用创建

`POST /v1/pm/goal-chats/{gcid}/discussions/{did}/context-references`

- Body：`{source_message_id: uuid}`；用户专属（active human）。
- 校验：来源消息存在且属于**同 GoalChat**；来源 Discussion ≠ 目标 Discussion（同 Discussion 自引用 400）；不复制正文、不改归属（I-23/OQ-02）。
- 行为（R5）：目标 Discussion 行锁下从统一 `next_sequence` 取号写入 `target_sequence`——引用条目进入目标 Discussion 统一时间线（§3.1）；**不触发同 Discussion Execution 串行守卫**（引用不发起执行；在途 Execution 的可见集快照边界不含其后创建的引用，属预期语义）；写前置 = GoalChat active + 目标 Discussion 可写（archived/终态 409 同消息追加口径）。
- 成功：`201 {reference: ReferenceView}`（形状同 §3.1）；重复同对幂等返回既有引用（`201`/`200 existing:true`，不取新序号）。
- 错误：404 `message_not_found`；400 `invalid_context_reference`（自引用/跨 GoalChat 由 404 口径 fail-closed）；409 `discussion_archived`/`goal_chat_not_active`；403。
- U-6：无移除/撤销端点（未定义语义，不设；引用创建后持久存在）。

### 3.4 Subject 创建（取代 fork 路由；OQ-11）

`POST /v1/pm/goal-chats/{gcid}/subjects`

- Body：`{derived_from_subject_id?: uuid, title?: string, description?: string, client_request_id?: uuid}`；用户专属。
- 行为：原子创建 subject + 一对一 subject_discussion（PM-13 互指配方）；**零历史继承、零自动引用**（I-07/AC-07）；derived_from 仅来源关系；无消息锚点字段（OQ-11）。
- 幂等（R7-5 补齐）：`client_request_id` 同租户同 GoalChat 作用域唯一（`uq_subject_client_request`）；命中即重放返回原 Subject（`replay: true`）；缺省行为不变（无幂等键的重复提交会产生两个独立 Subject，与 V1 口径一致，由客户端自行决定是否携带）。
- 成功：`201 {subject: SubjectView, subject_discussion_id, replay: bool}`；SubjectView = `{id, derived_from_subject_id: null\|uuid, legacy_root_subject_id?, title, description, status: active\|abolished\|legacy_inactive, abolished_at?, official_name_confirmed_at?, current_direction_child_subject_id?, final_conclusion_child_subject_id?, subject_discussion_id, created_at, updated_at}`（`legacy_inactive` 仅迁移存量可见，只读；`official_name_confirmed_*` 由命名路由/创建动作服务端写入，见 §3.7）。
- 命名：title/description 由用户直接提供即为用户确认（OQ-03 直接输入路径）；留空则 AI 可后经 §3.7 建议流程由用户确认补名。
- 错误：404 `derived_subject_not_found`（fail-closed）；400 `invalid_subject`。

### 3.5 Subject 列表/详情（行为变更）

`GET /v1/pm/goal-chats/{gcid}/subjects` — 全量树（Alpha 规模直列）：`{subjects: [SubjectView + parent 派生层级]}`；abolished 条目包含（历史可见，UI 灰显）；archived Discussion 经 subject_discussion_id 寻址。

### 3.6 分支指针（当前方向 / 最终结论；OQ-06…OQ-10）

| 路由 | 语义 |
|---|---|
| `PUT /v1/pm/goal-chats/{gcid}/subjects/{sid}/current-direction` | Body `{child_subject_id: uuid \| null}`；设置/改选/清空当前方向 |
| `PUT /v1/pm/goal-chats/{gcid}/subjects/{sid}/final-conclusion` | 同形；最终结论维度 |

- 用户专属（active human；AI/Worker 403，I-20）。
- 校验链：sid 为 active Subject（abolished 父/目标 409 `subject_not_active`）；child 为该 Subject 的**直接子分支**（FK+触发器兜底；应用层先行校验）且 `status='active'`（abolished 目标 409 `pointer_target_not_active`，ODR §3）；同 GoalChat（404 口径）。
- 单维度事务：只更新指定指针；另一指针、生命周期、消息、Execution、Output 零变化（I-18/I-26；恢复不写指针，I-25——**无 restore 端点**，恢复=对原 Discussion 的读取访问）。
- 成功：`200 {current_direction_child_subject_id, final_conclusion_child_subject_id}`（双指针全量回显，UI 原子刷新）。
- 幂等：PUT 语义（同值重复=成功）。
- 错误码汇总：404 `subject_not_found`；409 `subject_not_active`；409 `pointer_target_not_active`；400 `pointer_target_not_direct_child`；403 `forbidden_for_caller`。

### 3.7 正式命名确认（OQ-03）

| 路由 | 语义 |
|---|---|
| `PUT /v1/pm/goal-chats/{gcid}/subjects/{sid}/name` | Body `{title: string}` |
| Goal 正式名称 | 沿用既有 Goal upsert/confirm 路由（确认动作即用户确认事实；本候选不新增 Goal 路由） |

- **R7-2（确认事实不信任客户端标记）**：请求体不再携带 `name_confirmed_by_user`。确认事实由**服务端身份上下文**生成：本专用命名路由的调用本身即「明确的用户命名操作」，前置 `is_active_human` 实核（AI/Worker/服务主体 → 403，I-21：AI 建议永不直接生效；用户采纳 = 用户自己发本请求）；服务端在 subject 行写入 `official_name_confirmed_by`（= 已认证调用者 principal）与 `official_name_confirmed_at`（= now()）作为持久确认证据。任何客户端宣称的布尔确认标记不参与判定（即使携带也被忽略）。
- 成功：`200 SubjectView`（title 更新 + `official_name_confirmed_by/at` 写入 + updated_at）。
- 命名操作审计：V0.4 §3.4 明示属既有审计任务范围、本候选不定义审计 schema；现行 goal-chat 命名/创建类写路径未接 `governance.audit_log`（审计缺口 OD-04=B 已接受并另立任务）——本端点审计跟随该任务落位，不构成阻塞；`official_name_confirmed_*` 行内证据不替代审计事件。
- AI 建议的线下载体：AI 建议仅存在于 team_reply 消息内容/结构化 envelope（现行 TeamEnvelope 机制），**无建议落库端点**——建议不是资源，不产生持久名称。

### 3.8 Subject 废除（D-07…D-11/OQ-09）

| 路由 | 语义 |
|---|---|
| `GET /v1/pm/goal-chats/{gcid}/subjects/{sid}/abolish-preview` | 确认对话框数据：`{subject: {id,title,status}, will_clear_pointers: {as_current_direction: bool, as_final_conclusion: bool}（直接父两指针是否指向本 Subject）, in_flight_executions: [{execution_id, status: queued\|running, created_at}]（安全子集）, will_archive_discussion_id}`；支撑 UI 六项信息（§7.6） |
| `POST /v1/pm/goal-chats/{gcid}/subjects/{sid}/abolish` | Body `{confirm_abolish: true}`；用户专属 |

- 服务端守卫（同事务，物理模型 PM-11）：active human + `confirm_abolish=true`（缺/假 → 400 `abolish_not_confirmed`）+ subject active + 无 queued/running Execution。
- 409 `subject_execution_in_flight`：响应附 `{in_flight_executions: [安全子集]}`；**不取消、不改状态**（I-11；响应不得暗示已取消）。
- 成功：`200 {subject: SubjectView(status=abolished), subject_discussion: {id, status: archived}, cleared_pointers: {current_direction: bool, final_conclusion: bool}}`；无自动改选（响应与行为均不产生替代指针）。
- 重复废除（已 abolished）：409 `subject_not_active`。
- 无级联：不触碰后代/祖先/兄弟指针、message/execution/manifest/output/reference（I-27/I-14）。

### 3.9 既有端点行为变更汇总

| 端点 | 变更 |
|---|---|
| GoalChat 创建/详情 | 详情响应增 `discussions` 摘要（goal_discussion_id）；`current_subject_id` 字段移除（消费方迁移点） |
| 消息读取（旧按 subject） | 由 §3.1 Discussion 读面取代；旧 conversation/subject 查询参数退役 |
| Execution 锚 | 内部锚重锚定（响应 ExecutionView 形状不变——安全子集字段不变，消费方无感） |
| 输出创建/更新 | 响应增 `provenance: {goal_discussion_id?, subject_discussion_id?}`（additive；Subject provenance 经 1:1 推导字段 `source_subject_id?` 保留回显） |
| fork Subject 创建 | 退役（§1） |

## 4. 错误信封与错误码登记

沿用 ai-pm 既有错误信封（`apps/pm-api/src/support.rs`：`ApiError` → body `{"message": "<machine code>"}`；`GoalChatError` 映射 Validation→400 / Conflict→409 / NotFound→404 / Forbidden→403 / Db→500）——实现 Task 须以路由级契约测试锁定本节 code 词汇表：

| code | HTTP | 语义 | 引用不变量 |
|---|---|---|---|
| `goal_chat_not_found` | 404 | 聚合不存在/越权/跨租户 fail-closed | OwnerScope |
| `goal_chat_not_active` | 409 | GoalChat 终态后写入/终态转换前置不满足 | I-08/终态栅栏 |
| `discussion_not_found` | 404 | Discussion 不存在/越权 | I-01/02 |
| `discussion_archived` | 409 | archived SubjectDiscussion 写入 | I-10/NIT-4 |
| `discussion_execution_conflict` | 409 | 同 Discussion 在途执行（串行简化，U-2） | 交互执行 §7.4 |
| `idempotency_conflict` | 409 | 同幂等键异指纹 | 2.4 |
| `invalid_message` / `invalid_subject` / `invalid_context_reference` / `pointer_target_not_direct_child` / `abolish_not_confirmed` | 400 | 校验失败（各自语义；R7-2 后命名路由无 `name_not_confirmed`——确认事实由服务端身份上下文生成） | §3 各节 |
| `subject_not_found` / `message_not_found` / `derived_subject_not_found` | 404 | fail-closed | — |
| `subject_not_active` | 409 | 目标/操作对象非 active（含重复废除） | I-13 |
| `pointer_target_not_active` | 409 | 指针目标 abolished（ODR §3） | I-24 |
| `subject_execution_in_flight` | 409 | 废除守卫命中（附安全子集；不取消） | I-11 |
| `forbidden_for_caller` | 403 | AI/Worker/非活跃主体调用用户专属写 | I-12/I-20/I-21 |
| `goal_chat_execution_not_active` / `invalid_collaboration_mode` / 既有错误码 | 不变 | DEV-TASK-168 面保留 | §8 既有 |

## 5. 幂等、并发与状态前置总表

| 写操作 | 幂等机制 | 并发策略（物理模型 PM-14 锁序） | 状态前置 |
|---|---|---|---|
| 创建 GoalChat | 现行行为（无幂等键；不新增） | 新聚合，无竞争 | — |
| 创建 Subject/派生 | `client_request_id`（同租户同 GoalChat 作用域唯一；命中重放） | goal_chat 行锁串行（PM-14） | GoalChat active；derived 存在 active |
| 追加消息 | client_submission_id（Discussion 作用域）+ 指纹重放 | goal_chat 行锁 → discussion 行锁取号（PM-14） | GoalChat active；Discussion 可写；同 Discussion 无在途执行 |
| 创建引用 | 同对唯一表达式索引幂等（返回既有，不取新序号） | goal_chat 行锁 → 目标 discussion 行锁取号（PM-14） | GoalChat active；目标 Discussion 可写；来源同 GoalChat |
| 指针 PUT | 天然幂等（同值重复=成功） | goal_chat 行锁 → subject 行锁 + FK/触发器（PM-14） | 父 active；目标 active 直接子分支 |
| 废除 | 状态前置幂等拒绝（重复=409） | goal_chat → 父 subject → 目标 subject → SD 行锁链（PM-11/PM-14） | active + 无在途 + confirm |
| 命名 PUT | 天然幂等（同值重复=成功并刷新确认时间） | goal_chat 行锁 → subject 行锁 | active human（确认事实服务端生成，R7-2）；GoalChat active |
| Execution 取消/collab PATCH | 既有 | 既有 fenced | 既有 + GoalChat active（终态矩阵） |
| GoalChat 完成/取消 | 既有 | goal_chat 行锁 + write_epoch++ | 无 queued/running |

终态统一前置（R7-3，物理模型 PM-12）：GoalChat ∈ {completed, cancelled} 时上表全部用户写返回 `409 goal_chat_not_active`；读取类全放行；Worker 权威写由 write_epoch 栅栏拒绝。

过期客户端（stale view）行为：所有 409/404 携带 code，客户端重取最新视图后由用户重试；服务端不猜测意图（V0.4 §4.2 精神）。

## 6. Output / Execution / Manifest 读写约束（V0.4 对齐）

- Output 创建：owner=路径 GoalChat（不可传 owner）；provenance 由服务端从创建时上下文推导（当前 Discussion/Subject），不可由调用方改写为其他 GoalChat 资源；响应回显 provenance（§3.9）。废除/选择/恢复/清空不产生任何 Output 写路径（I-09；无端点）。
- Execution 读取安全子集不变（lease/token/owner 永不出 API）；执行级取消规则不变；回复路由由服务端按源 Discussion 锚执行（无任何“重定向回复”端点，I-08）。
- Context Manifest：纯内部 + 审计读面（既有）；引用条目（跨 Discussion 材料）随 manifest jsonb 记录来源身份；无外部写端点。
- 消息可见性统一执行（RC-§B §5，R5 统一时间线语义）：REST timeline 读取、模型上下文组装、Execution 回复追加共用同一 Discussion 解析器与统一序号空间；本候选不新增任何绕过 Discussion 边界的读端点；`context-references` 列表是 timeline 的只读投影，不构成第二可见性面。

## 7. 兼容与消费方迁移点（供 IVP 增量提案与实现 Task 引用）

1. `current_subject_id` 移除 → frontend/ai-pm-frontend 消费方改用 §3.1 discussions 读面（GoalDiscussion 默认态）。
2. fork Subject 路由退役 → 新 `POST subjects`（derived_from 可选、`client_request_id` 幂等可选）。
3. 旧消息按 subject 查询 → 统一时间线读面 `GET .../discussions/{did}/timeline`（R5：含自有消息与引用条目；discussion id 由 §3.1 列表/详情获得；写入路由 `POST .../discussions/{did}/messages` 路径不变）。
4. `goal_chat_conflict`（在途执行）→ `discussion_execution_conflict`（保留旧码一版本兼容期）。
5. 新增路由全部 additive；无破坏性 header/语义变更；timeline 响应形状为新增面（无旧消费方）。
