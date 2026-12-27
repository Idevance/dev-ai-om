# IVP-AI-PM-HTTP-001 §9 增量提案 — Goal-chat V0.4 Discussion 模型 REST 增量（PROPOSAL / DRAFT）

- 日期：2026-12-27（修订轮 1：同日按 R5/R7 修订——timeline 统一读面、命名 DTO 去客户端确认标记；修订记录见 [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md)）
- 提案状态：**PROPOSAL（Draft）— 由 DEV-TASK-174 产出；未经 Owner 批准前不构成协议修订、不构成实施授权；本文件不改写中央 `protocol/IVP-AI-PM-HTTP-001.md`（由项目控制会话按 dev-ai-om 规则整合）**
- 提案基线：`protocol/IVP-AI-PM-HTTP-001.md` blob `8dd622142e3f7e0997e1e6ad0d60cc53708c2c8c`（main）
- 语义依据：HCI-01 V0.4 accepted candidate（Owner ACCEPT 2026-12-27）+ ODR（OQ-01…OQ-11）
- 正文依据：[HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md)（以下为其协议级摘要；冲突时以契约候选全文为准）
- 实现前提：设计验收 + 实现授权另行登记后，随实现 PR 按 AGENTS.md §1.3 同步落中央文件（届时本节转为 §9 正式条目并标注合并事实）

## 9. Goal-chat V0.4 Discussion 模型 delta（提案，随实现 PR 落地）

HCI-01 V0.4（OQ-01…OQ-11 裁决）对 Goal-chat 域模型的对外可观察 REST 增量与变更。授权链不变：全端点既有 `ensure_scope_access` OwnerScope 闸；用户专属写另加 active-human 校验。

**新增路由（Goal-chat 面）：**

| Method & Path | 授权 | 语义摘要 |
|---|---|---|
| `GET /v1/pm/goal-chats/{goal_chat_id}/discussions` | OwnerScope | GoalChat 全部 Discussion（goal + subject 两类；I-01/I-02 投影；subject 绑定与 archived 状态） |
| `GET /v1/pm/goal-chats/{goal_chat_id}/discussions/{discussion_id}` | OwnerScope | 单 Discussion 元数据；`writable` 标识（archived/终态只读，NIT-4 只读历史可读） |
| `GET .../discussions/{did}/timeline?limit&cursor&kind` | OwnerScope | **统一时间线分页（R5）**：自有消息 + 显式引用条目单一序列（统一序号 keyset 游标；`kind` 可选过滤；消息条目 = MessageView，引用条目 = ReferenceView 含来源 Discussion 身份/状态 + 实时来源消息全量正文；team_reply 携带 execution_id；archived/abolished 只读放行） |
| `GET .../discussions/{did}/context-references` | OwnerScope | 显式引用投影列表（timeline 的只读派生视图，非独立可见性面；来源身份保留，摘要级） |
| `POST .../discussions/{did}/messages` | OwnerScope + active human | 追加用户消息（路径绑定 Discussion；body `client_submission_id` 幂等 + JCS 指纹重放/409；同事务建 Execution；409 `discussion_execution_conflict`=同 Discussion 在途串行守卫） |
| `POST .../discussions/{did}/context-references` | OwnerScope + active human | 显式引用创建（同 GoalChat、来源≠目标；不复制正文不转移归属；在目标 Discussion 统一序列占号；重复对幂等；无移除端点——U-6） |
| `POST /v1/pm/goal-chats/{gcid}/subjects` | OwnerScope + active human | 创建 Subject（`derived_from_subject_id` 可选=来源关系；`client_request_id` 可选幂等；**零历史继承/零自动引用/无 fork 锚点**，OQ-02/OQ-11；原子创建一对一 SubjectDiscussion） |
| `PUT .../subjects/{sid}/current-direction` | OwnerScope + active human | Body `{child_subject_id: uuid\|null}`；当前方向设置/改选/清空（目标=active 直接子分支；单维度；409 `pointer_target_not_active`；403 AI/Worker） |
| `PUT .../subjects/{sid}/final-conclusion` | OwnerScope + active human | 同形；最终结论维度（与当前方向互不隐式同步，I-26） |
| `PUT .../subjects/{sid}/name` | OwnerScope + active human | Body `{title}`（**R7-2：无客户端确认标记**——确认事实由服务端身份上下文生成并落 `official_name_confirmed_by/at`；AI/Worker 403；OQ-03） |
| `GET .../subjects/{sid}/abolish-preview` | OwnerScope | 废除确认数据（六项信息：指针清除预览、在途 Execution 安全子集、归档 Discussion） |
| `POST .../subjects/{sid}/abolish` | OwnerScope + active human | Body `{confirm_abolish: true}`；废除（同事务：abolished+archived+清除直接父对应指针，顺序符合全局锁序；409 `subject_execution_in_flight` 不自动取消；无级联/无自动改选） |

**行为变更：**

- 消息/Execution 归属从 `MainConversation + SubjectId` 重锚定到 `Discussion`（GoalDiscussion 或 SubjectDiscussion 二选一）；读取统一为 Discussion timeline（自有消息 + 引用条目单一序列，旧按 subject 查询退役）。
- GoalChat 详情响应移除 `current_subject_id`，增 `discussions` 摘要（GoalDiscussion 为默认讨论载体；无 Root Subject）。
- fork Subject 创建路由退役（`fork_message_id` 语义随 OQ-11 取消）。
- 在途执行冲突码 `goal_chat_conflict`（在途成因）细化为 `discussion_execution_conflict`（旧码保留一版本兼容期）。
- Output 创建响应增 `provenance`（goal_discussion_id / subject_discussion_id；owner 恒 GoalChat，不因选择/恢复/废除改变——I-09）。
- Execution 读取安全子集、执行级取消、collaboration-mode PATCH、`/runners` 等既有面行为不变。

**不变式（消费方不得绕过）：** 每条 Message 恰属一个 Discussion 且归属不可变；引用不复制/不转移所有权、保留来源标识且创建后持久存在（Alpha 无移除语义，U-6）、在目标 Discussion 统一序列中与自有消息混合排序；指针只指向 active 直接子分支且仅用户可写；废除仅用户二次确认且在途 Execution 时拒绝不取消；Output owner 恒 GoalChat；恢复仅为读取访问（无 restore 端点）；GoalDiscussion 无 member_team 维度（GoalChat 级 collaboration_mode 与此正交）。

**登记性质**：Existing-implementation inventory 增量提案（§2 性质不变）；落地前受 §5 路由级提取待办约束；本提案不改变 §6 变更规则（backend-owned，协调变更）。

**附带勘误建议（控制会话处置）**：§8 现存注记「分支未合并前为分支态登记」已过时——DEV-TASK-168 PR #87 已于 2026-12-26 合并（master@05cbe10f），§8 应更新为已合并登记；与 §9 落地时一并处理，本提案不代为修改。
