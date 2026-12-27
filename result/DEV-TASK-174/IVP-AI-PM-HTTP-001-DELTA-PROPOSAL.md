# IVP-AI-PM-HTTP-001 §9 增量提案 — Goal-chat V0.4 Discussion 模型 REST 增量（PROPOSAL / DRAFT）

- 日期：2026-12-27（修订轮 1：R5/R7；修订轮 2：B3 统一时间线登记表/游标编码解码/`invalid_cursor`/`ReferenceView.sequence`；**修订轮 3：B3 严格追加/不可变性、单 `sequence` 排序键与 `{v,g,d,s,k}` 游标契约、B2 分诊授权不入 REST 面**；**修订轮 6：同步 DEV-决策-032——U-6 Alpha 不提供引用移除、Consumer 以 Vue 3 为主；不改变任何协议增量语义**；记录见 [REVISION-ROUND-3-REPORT.md](REVISION-ROUND-3-REPORT.md)、[REVISION-ROUND-6-REPORT.md](REVISION-ROUND-6-REPORT.md)）
- 提案状态：**PROPOSAL（Draft，修订轮 6）— 由 DEV-TASK-174 产出；未经 Owner 批准前不构成协议修订、不构成实施授权；本文件不改写中央 `protocol/IVP-AI-PM-HTTP-001.md`（由项目控制会话按 dev-ai-om 规则整合）**
- 提案基线：`protocol/IVP-AI-PM-HTTP-001.md` blob `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c`（main；当前状态 = Existing implementation inventory / full route-level extraction pending；本轮未修改中央文件）
- 状态分层（修订轮 6）：① 本文件 = **协议增量提案 PROPOSAL / DRAFT**，未批准、未合并；② 中央 `protocol/IVP-AI-PM-HTTP-001.md` = 既有实现清单，仍待在实现 PR 中按 AGENTS.md §1.3 路由级提取/整合；③ provider-owned `HTTP-API-CONTRACT-CANDIDATE.md` = **DRAFT** 候选（其既有已接受 Backend baseline blob `fae469d8` 见 `OWNER-DESIGN-ACCEPTANCE-2026-12-27.md`；修订轮 6 对齐后的新 blob 待项目控制会话/Owner 核对）；④ 消费方方向以 `DEV-决策-032` D32-3 为准：Vue 3 `Idevance/ai-pm-frontend` 唯一规划前端，React 线为历史/暂停背景。
- 语义依据：HCI-01 V0.4 accepted candidate（Owner ACCEPT 2026-12-27）+ ODR（OQ-01…OQ-11）+ [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（U-5/U-6/Vue 3 方向）
- 正文依据：[HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md)（以下为其协议级摘要；冲突时以契约候选全文为准；该契约当前为 DRAFT 候选）
- 实现前提：设计验收 + 实现授权另行登记后，随实现 PR 按 AGENTS.md §1.3 同步落中央文件（届时本节转为 §9 正式条目并标注合并事实）

## 9. Goal-chat V0.4 Discussion 模型 delta（提案，随实现 PR 落地）

HCI-01 V0.4（OQ-01…OQ-11 裁决）对 Goal-chat 域模型的对外可观察 REST 增量与变更。授权链不变：全端点既有 `ensure_scope_access` OwnerScope 闸；用户专属写另加 active-human 校验。

**新增路由（Goal-chat 面）：**

| Method & Path | 授权 | 语义摘要 |
|---|---|---|
| `GET /v1/pm/goal-chats/{goal_chat_id}/discussions` | OwnerScope | GoalChat 全部 Discussion（goal + subject 两类；I-01/I-02 投影；subject 绑定与 archived 状态） |
| `GET /v1/pm/goal-chats/{goal_chat_id}/discussions/{discussion_id}` | OwnerScope | 单 Discussion 元数据；`writable` 标识（archived/终态只读，NIT-4 只读历史可读） |
| `GET .../discussions/{did}/timeline?limit&cursor&kind` | OwnerScope | **统一时间线分页（R5/B3 修订轮 3）**：自有消息 + 显式引用条目共用数据库级统一序号空间（`discussion_timeline_entry` 的 `(tenant_id, discussion_kind, discussion_id, sequence)` 唯一约束；**排序键仅 `sequence ASC`**，不保留 `(sequence,id)` 次级键）；`limit` 1..100（默认 50）；`kind` 可选 `message\|context_reference`；`cursor` 为 base64url(JSON `{v:1,g:goal_chat_id,d:discussion_id,s:last_returned_sequence,k:all\|message\|context_reference}`) 不透明串，校验版本/绑定 GoalChat 与 Discussion（`g≠路径gcid` 或 `d≠路径did`→400 `invalid_cursor`）/与请求 `kind` 一致（不一致→400 `invalid_cursor`，切换过滤必须从首屏重来）；查询 `sequence > s` 且可选 `entry_kind=kind` 的 keyset；响应 `{entries:[{entry_kind,sequence,message?|reference?}], next_cursor: string\|null, has_more: bool}`；空结果 `next_cursor=null` 且不推进游标；消息条目 = MessageView，引用条目 = ReferenceView（字段 `sequence` 而非 `target_sequence`）含来源 Discussion 身份/状态 + 实时来源消息全量正文；team_reply 携带 execution_id；archived/abolished/legacy_inactive 只读放行且历史不消失；相同游标重复请求确定、并发新增只出现于游标之后 |
| `GET .../discussions/{did}/context-references` | OwnerScope | 显式引用投影列表（timeline 的只读派生视图，非独立可见性面；字段 `sequence`；来源身份保留，摘要级） |
| `POST .../discussions/{did}/messages` | OwnerScope + active human | 追加用户消息（路径绑定 Discussion；body `client_submission_id` 幂等 + JCS 指纹重放/409；幂等未命中时同事务调用 `append_discussion_timeline_entry` 仅分配 `next_sequence+1` 并写 `discussion_timeline_entry`，再写 `message`（1:1 互指）+ Execution；409 `discussion_execution_conflict`=同 Discussion 在途串行守卫；`legacy_inactive` 对应 archived Discussion 409 `discussion_archived`） |
| `POST .../discussions/{did}/context-references` | OwnerScope + active human | 显式引用创建（同 GoalChat、来源≠目标；不复制正文不转移归属；同对幂等先命中返回既有且不取号；未命中时同事务调用 `append_discussion_timeline_entry` 再写 `context_reference`，与消息共用严格追加分配函数；**Alpha 不提供引用移除/撤销/删除端点**——DEV-决策-032 D32-2 已决） |
| `POST /v1/pm/goal-chats/{gcid}/subjects` | OwnerScope + active human | 创建 Subject（`derived_from_subject_id` 可选=来源关系；`client_request_id` 可选幂等；**零历史继承/零自动引用/无 fork 锚点**，OQ-02/OQ-11；原子创建一对一 SubjectDiscussion） |
| `PUT .../subjects/{sid}/current-direction` | OwnerScope + active human | Body `{child_subject_id: uuid\|null}`；当前方向设置/改选/清空（目标=active 直接子分支；单维度；409 `pointer_target_not_active`；403 AI/Worker） |
| `PUT .../subjects/{sid}/final-conclusion` | OwnerScope + active human | 同形；最终结论维度（与当前方向互不隐式同步，I-26） |
| `PUT .../subjects/{sid}/name` | OwnerScope + active human | Body `{title}`（**R7-2：无客户端确认标记**——确认事实由服务端身份上下文生成并落 `official_name_confirmed_by/at`；AI/Worker 403；OQ-03） |
| `GET .../subjects/{sid}/abolish-preview` | OwnerScope | 废除确认数据（六项信息：指针清除预览、在途 Execution 安全子集、归档 Discussion） |
| `POST .../subjects/{sid}/abolish` | OwnerScope + active human | Body `{confirm_abolish: true}`；废除（同事务：abolished+archived+清除直接父对应指针，顺序符合全局锁序；409 `subject_execution_in_flight` 不自动取消；无级联/无自动改选） |

**行为变更：**

- 消息/Execution 归属从 `MainConversation + SubjectId` 重锚定到 `Discussion`（GoalDiscussion 或 SubjectDiscussion 二选一）；读取统一为 Discussion timeline（自有消息 + 引用条目单一序列，旧按 subject 查询退役）。
- 统一时间线序号由数据库级登记表保证跨类型唯一（Message 与 ContextReference 不再各有独立唯一索引而可互相撞号）；`message.sequence`/`context_reference.sequence` 均被复合 FK 钉死等于登记行序号；`ReferenceView.sequence` 为统一时间线序号（原 `target_sequence` 命名废止）。
- 新错误码 `invalid_cursor`（timeline 游标解码失败/版本不符/绑定 Discussion 不符/与 `kind` 过滤不一致）；`invalid_limit`（limit 越界或非整数）。
- SubjectView 状态出现迁移存量只读值 `legacy_inactive`（仅由 Owner 分诊台账映射旧 `inactive` 行产生；非 V0.4 新生命周期；对应 SubjectDiscussion 为 `archived`；不可写/不可指针/不可废除）。
- GoalChat 详情响应移除 `current_subject_id`，增 `discussions` 摘要（GoalDiscussion 为默认讨论载体；无 Root Subject）。
- fork Subject 创建路由退役（`fork_message_id` 语义随 OQ-11 取消）。
- 在途执行冲突码 `goal_chat_conflict`（在途成因）细化为 `discussion_execution_conflict`（旧码保留一版本兼容期）。
- Output 创建响应增 `provenance`（goal_discussion_id / subject_discussion_id；owner 恒 GoalChat，不因选择/恢复/废除改变——I-09）。
- Execution 读取安全子集、执行级取消、collaboration-mode PATCH、`/runners` 等既有面行为不变。

**不变式（消费方不得绕过）：** 每条 Message 恰属一个 Discussion 且归属不可变；同一 Discussion 内 Message 与 ContextReference 的统一 `sequence` 由数据库级跨类型唯一约束保证，**且只能由 `append_discussion_timeline_entry` 分配 `next_sequence+1`（严格追加、回滚不留空洞）**；已登记 Timeline Entry 及其关联 Message/ContextReference 的身份锚不可修改、不可物理删除，持久引用的登记条目与子记录 1:1 恰好一个（延迟复合 FK + UNIQUE + CHECK），不存在孤儿条目或跨类型撞号；归档/废除后历史照常可读且已发出游标继续有效；引用不复制/不转移所有权、保留来源标识且引用创建后持续保留（DEV-决策-032 D32-2：Alpha 不提供移除/撤销/删除，不改变来源对象或消息所有权，不定义删除状态或等价隐式清理）、在目标 Discussion 统一序列中与自有消息混合排序（实时读取来源正文，无失效状态）；指针只指向 active 直接子分支且仅用户可写；废除仅用户二次确认且在途 Execution 时拒绝不取消；Output owner 恒 GoalChat；恢复仅为读取访问（无 restore 端点）；GoalDiscussion 无 member_team 维度（GoalChat 级 collaboration_mode 与此正交）；Owner 分诊授权不经 REST，由数据库能力角色与 `core.principal` 可信身份链约束。

**登记性质**：Existing-implementation inventory 增量提案（§2 性质不变）；落地前受 §5 路由级提取待办约束；本提案不改变 §6 变更规则（backend-owned，协调变更）。

**附带勘误建议（控制会话处置）**：§8 现存注记「分支未合并前为分支态登记」已过时——DEV-TASK-168 PR #87 已于 2026-12-26 合并（master@05cbe10f），§8 应更新为已合并登记；与 §9 落地时一并处理，本提案不代为修改。

**修订轮 6 附记（2026-12-27；状态与方向同步，无协议语义变更）**：

- **U-6（DEV-032 D32-2）**：Alpha 不提供 Context Reference 移除/撤销/删除；无对应 API、无删除状态/`removed_at`、无等价隐式清理；引用创建后持续保留且不改变来源对象或消息所有权；将来改变语义须另行取得 Owner 决策。
- **前端消费方（DEV-032 D32-3）**：协议消费以 Vue 3 `Idevance/ai-pm-frontend` 为唯一规划前端；React 仓库/PR #7/DEV-TASK-165/167 仅历史背景，不作为实现依赖或能力证据。
- **状态约束**：本文件仍为 `PROPOSAL / DRAFT`，未批准、未并入中央协议；中央 `protocol/IVP-AI-PM-HTTP-001.md` 未被本轮修改；provider-owned HTTP 契约仍为 `DRAFT` 候选，其修订轮 6 新 blob 待控制会话/Owner 核对，既有接受基线 blob 以 `OWNER-DESIGN-ACCEPTANCE-2026-12-27.md` 为准。
