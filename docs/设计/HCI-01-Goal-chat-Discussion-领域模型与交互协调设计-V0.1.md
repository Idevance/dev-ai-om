# HCI-01 Goal-chat Discussion 领域模型与交互协调设计 V0.1

- 日期：2026-12-27
- 状态：**DESIGN COORDINATION CANDIDATE — DRAFT / 待 Owner 评审；不构成任何实现授权**
- 任务性质：设计协调（Design Reconciliation）。本任务依据 [HCI-01 Goal-chat 桌面端交互讨论收敛补充 V0.1](HCI-01-Goal-chat-桌面端交互讨论收敛补充-V0.1.md) §10 的协调要求创建，解决新旧模型之间的领域与交互契约冲突。
- 上位冲突源：[HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md)（Owner 确认，2026-12-22）与 [HCI-01 Goal-chat 桌面端交互讨论收敛补充 V0.1](HCI-01-Goal-chat-桌面端交互讨论收敛补充-V0.1.md)（Owner 确认，2026-12-27）
- 授权边界：仅设计协调。本文不修改任何代码、Migration、API 实现、React/Vue 页面、DEV-TASK-166/167/168/169 的任务范围或实现分支；不合并任何 PR；不部署、不发布；不改写任何 Owner Decision Record；不把本文候选自动变成正式架构决策。
- 证据纪律：所有关于当前实现的判断均附仓库、提交与文件位置证据；每项设计条目标注证据类别（见 §0.2）；未知项显式列出（§14）。

## 0. 阅读指引与证据类别

### 0.1 一句话结论

Owner 于 2026-12-27 确认的「Goal-level Discussion 与每个 Subject Discussion 相互独立 + 桌面端 Chat + Context Panel 双栏」交互模型，与当前已实现的「单 MainConversation + Subject lineage 可见性」后端模型、UI 交互规范 V1.0 的对应章节、以及 DEV-TASK-166/169 React 设计候选中的 Goal-chat 章节，构成**结构性冲突**。本文给出目标领域模型（引入一等的 Discussion 实体）、兼容与迁移路径、UI 协调方案，以及必须由 Owner 裁决的 12 个决策项。本文本身不消除冲突——只有 Owner 评审并批准 §14 决策后，配套的规范修订与实现才能启动。

### 0.2 证据与设计状态标签

本文所有条目使用以下五类标签：

| 标签 | 含义 |
|---|---|
| 【已实现】 | 当前 `Idevance/ai-pm` master（或对应前端 main）代码/迁移/测试直接证实的能力；附文件与提交证据 |
| 【Owner 已确认·未实现】 | Owner 明确确认的产品决定或已批准设计（收敛补充 V0.1、UI 规范 V1.0、OD-01…OD-04、DEV-决策-030、DEV-决策-020/025/026、HCI-D24、GCH 族等）；尚未有对应实现 |
| 【AI 批准设计基线】 | 经委托设计评审权威批准（AI-APPROVED WITH CONDITIONS / PROPOSED）的设计文档；**不是 Owner 直接确认**，与 Owner 确认内容冲突时必须让位并走修订路径 |
| 【本次新设计】 | 本文为弥合冲突提出的设计候选；未经 Owner 评审不生效 |
| 【待 Owner 决定】 | 存在多个可行方向且产品/架构后果由 Owner 裁决的事项（§14） |

## 1. 背景与设计目标

### 1.1 背景

2026-12-26 至 2026-12-27，Owner 在连续产品讨论中确认了一组新的 Goal-chat 交互决定，集中记录于《桌面端交互讨论收敛补充 V0.1》。该文档 §1 明确声明：其提出的 Goal-level Discussion / 独立 Subject Discussion / 桌面端双栏模式，「与 2026-12-22 已确认的 UI 交互规范 V1.0 中『多个 Subject 共用 MainConversation / Subject Workspace』的部分定义存在语义差异」，并要求后续设计协调明确差异影响与权威修订路径（收敛补充 §10）。

与此同时，实现线已经推进到：

- `Idevance/ai-pm` master 已实现单 MainConversation 模型（migration 0076–0078）并已合入 DEV-TASK-168 多 LLM 成员协作（PR #87，merge commit `05cbe10f`）；
- `Idevance/ai-pm-frontend`（Vue，现生产前端）已实现 Conversation + Subject Workspace 双区域工作台；
- `Idevance/frontend`（React，DEV-TASK-167）已实现 V1 四区 Shell 与 Goal-chat 初始占位页（Draft PR #7，未合并）；
- DEV-TASK-166/169 的 React 交互与架构候选仍按旧模型描述 Goal-chat 内部布局。

若不协调，将出现「Owner 确认的产品方向」与「Owner 确认的旧规范 + 已实现代码」三方向互相矛盾的状态。

### 1.2 设计目标

1. 给出消歧后的领域模型：Goal / Root Subject / Subject / Discussion 的身份、职责与关系无歧义（§5）。
2. 定义 Discussion 身份、消息归属、历史继承与可见性契约，服务端保证边界，不以前端过滤代替（§6）。
3. 在不破坏既有 Execution fencing、取消、重试、审计不变式的前提下，定义 Execution / Output 的归属调整（§7）。
4. 定义 Subject 生命周期（提议、创建、命名保护、废除）与权限/审计要求（§8）。
5. 协调全局 React Shell 四区与 Goal-chat 内部双栏的信息架构，不增加第五个全局主区域，不混淆两套 Chat / 两套 Context Panel（§9、§10）。
6. 逐项给出后端持久化/API 影响、DEV-TASK-168/169 兼容性、新旧差异矩阵、Owner 决策清单与分阶段实施建议（§11–§15）。

### 1.3 非目标

- 不重新定义 Goal-chat 生命周期（Active/Completed/Cancelled）、CUT 交接、跨 Goal-chat 发现/复用契约——继续遵循其各自权威文档（收敛补充 §9）。
- 不定义移动端（本轮明确排除，收敛补充 §6.3）。
- 不在本轮决定实现派发、合并或部署（本文全部结论待 Owner 评审）。
- 不修订 UI 交互规范 V1.0 或其他权威文档本身——修订是 Owner 批准后的独立后续动作（§15 Phase 0）。

## 2. 依据文档及版本锚点

### 2.1 仓库版本锚点（本次审计实际读取）

| 仓库 / 位置 | ref / commit | 用途 | 核验方式 |
|---|---|---|---|
| `Idevance/dev-ai-om` | `main@f28f0483`（2026-12-27，本地 = origin/main） | 全部设计文档、决策登记册、任务契约 | `git fetch` + `status` 干净 |
| `Idevance/ai-pm` | `origin/master@05cbe10f`；代码证据基线 `a226774d`（其上 12 个提交 = DEV-TASK-168 T0–T4 + merge，已逐一核对触及路径） | 后端 Goal-chat 领域模型现状 | 本地工作树 @ `a226774d` 逐文件只读审计；`git diff --stat a226774d..origin/master`、`merge-base --is-ancestor`、master 上路由/0083 DDL 抽查 |
| `Idevance/ai-pm-frontend` | `main@f08718a`（origin）；结构审计基线 `491f8e3`（其后 2 提交 `0d314bf`/`f08718a` 为原生表单控件门禁 + Button 迁移，触及 3 个 goalchat 视图文件，经 origin 上文件内容抽查确认工作台布局未变） | Vue 前端现状 | 只读审计 + `git show origin/main:...` 抽查 |
| `Idevance/frontend` | `origin/main@1943af3`（README bootstrap）；`origin/feat/dev-task-167-app-shell-release-candidate@68ee9f1`（临时克隆只读） | React App Shell 实现 | 全量克隆（临时目录）+ 文件实读 |

### 2.2 设计与治理文档锚点（均在 dev-ai-om `main@f28f0483`）

| 文档 | 状态（文头标注） | 与本文关系 |
|---|---|---|
| [HCI-01-Goal-chat-桌面端交互讨论收敛补充-V0.1](HCI-01-Goal-chat-桌面端交互讨论收敛补充-V0.1.md) | OWNER-CONFIRMED（2026-12-27） | **协调目标来源**：Owner 确认的新交互决定（§4 逐条引用） |
| [HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0](HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) | OWNER-CONFIRMED（2026-12-22） | **被协调方**：MainConversation/Root Subject/双区域模型的 Owner 确认版本（§3.2、§13） |
| [HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1](HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md) | AI-APPROVED WITH CONDITIONS（2026-12-20，修订至 12-22） | 规范性汇总基线：最小模型、生命周期、Execution/Output 不变式 |
| [HCI-01-Goal-chat-独立领域模型-V0.1](HCI-01-Goal-chat-独立领域模型-V0.1.md) | PROPOSED（2026-12-20） | 领域不变量详细依据（基线 §7 授权）：聚合、Message 归属不可变、lineage |
| [HCI-01-Goal-chat-消息追加与Subject可见性契约-V0.1](HCI-01-Goal-chat-消息追加与Subject可见性契约-V0.1.md) | PROPOSED（2026-12-20） | 可见性公式 V(S)、Fork 校验、服务端保证（被 §6 重述为 Discussion 版） |
| [HCI-01-Goal-chat-独立交互执行模型-V0.1](HCI-01-Goal-chat-独立交互执行模型-V0.1.md) | PROPOSED（2026-12-20） | Execution 绑定/唯一回复/重试/终态栅栏 |
| [HCI-01-Goal-chat-执行持久化与上下文清单技术契约-V0.1](HCI-01-Goal-chat-执行持久化与上下文清单技术契约-V0.1.md) | PROPOSED（2026-12-20） | WriteEpoch fencing、Context Manifest 不变式 |
| [HCI-01-Discussion-Output归属与生命周期补遗-V0.1](HCI-01-Discussion-Output归属与生命周期补遗-V0.1.md) 等 Output 补遗四件 | AI-APPROVED WITH CONDITIONS（2026-12-21） | Output 归属/保留/发现/Workspace 交互（§7 沿用） |
| [HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1](HCI-01-Subject-Context-与-Output-引用-集成验收补遗-V0.1.md) | OWNER-DIRECTED（2026-12-22） | 集成验收证据纪律（§16 沿用） |
| [HCI-01-决策登记册-V0.3](HCI-01-决策登记册-V0.3.md) | Working register（2026-12-20） | GCH-01…53、HCI-D24、DDD-05 等决策条目 |
| [HCI-01-Goal-chat-多LLM成员协作架构与交互设计-V0.1](HCI-01-Goal-chat-多LLM成员协作架构与交互设计-V0.1.md) | DESIGN CANDIDATE（文头滞后）；**设计已经 Owner 验收：DEV-决策-030（2026-12-26）** | DEV-TASK-168 设计来源（§12） |
| [AI-协作-工作区-交互-基线-V1](AI-协作-工作区-交互-基线-V1.md) | Owner 确认（2026-12-16） | 全局 V1 四区 Shell 基线（§9） |
| [React前端原生交互模型与体验方向-V0.2](React前端原生交互模型与体验方向-V0.2.md) / [React前端核心页面线框与交互说明-V0.2](React前端核心页面线框与交互说明-V0.2.md) | DESIGN CANDIDATE（2026-12-26，2026-12-27 同步 AI Chat Scope 澄清） | DEV-TASK-166 React 交互候选（§9、§12） |
| `result/DEV-TASK-165/OWNER-DECISION-RECORD-V0.1.md` | OD-01=A、OD-02=A、OD-03=A、OD-04=B（2026-12-26） | React 线裁决（§4.4、§9、§12） |
| DEV-TASK-166/167/168/169 任务文件 | 见各文件文头 | 任务边界（§12） |
| `result/DEV-TASK-168/`（EVIDENCE-A/B/C、T0T1/T2/T3T4/修复轮3 评审链） | 2026-12-26/27 | 后端证据交叉印证；修复轮 3 闭环复核 PASS @ `7f55136f` |
| `result/DEV-TASK-169/`（Architecture/Runtime/Contract V0.2、Routing、i18n、R-07…R-20 矩阵） | DESIGN CANDIDATE（2026-12-26） | React 架构整改候选（§12） |

依据链说明：设计基线 §7 规定细节文档与本基线冲突时「先记录冲突并修订细节文件；不得默默以旧建议覆盖本基线」，且「用户明确确认的决定高于团队推断或历史技术建议」。本文遵循同一规则：**Owner 确认 > AI 批准设计基线 > 实现现状（作为事实而非权威）**；两份 Owner 确认文档（UI 规范 V1.0 与收敛补充）互相冲突时，以时间在后、且自我声明要求协调的收敛补充为目标方向，修订路径本身须经 Owner 批准（§15）。

## 3. 当前实现与旧设计基线

### 3.1 后端（`Idevance/ai-pm` master）

**审计基线**：核心领域证据 @ `a226774d`（0076–0078 迁移与 goal_chat 模块在其后的 168 合并中仅被追加式修改）；DEV-TASK-168 部分证据 @ `7f55136f`（= 现 master 内容，修复轮 3 闭环复核 PASS，`result/DEV-TASK-168/DEV-REVIEW-168-修复轮3-闭环复核-2026-12-27.md`）。

| # | 事实 | 类别 | 证据 |
|---|---|---|---|
| B-1 | 聚合创建 = 单事务原子创建 GoalChat + **唯一 MainConversation** + **自动 Root Subject** | 【已实现】 | `crates/pm-application/src/goal_chat/mod.rs:338-416`（`create_goal_chat`，预生成 gc/conversation/root_subject 三 id）；`mod.rs:333` 文档注释；入口 `apps/pm-api/src/pm_goal_chat.rs` `POST /v1/pm/goal-chats` |
| B-2 | `goal_chat.main_conversation` 每聚合恰好一条：`uq_main_conversation_one_per_goal_chat UNIQUE (tenant_id, goal_chat_id)` | 【已实现】 | `migrations/0076_goal_chat.sql:72-86`（索引 :82） |
| B-3 | Root Subject 是真实领域实体：`uq_subject_single_root` 部分唯一索引 `WHERE parent_subject_id IS NULL`；「至少一个」由创建事务保证 | 【已实现】 | `0076:90-117`（:94-96 注释「Root：两者皆空；派生：两者同非空」；:105-106 CHECK；:115-117 索引） |
| B-4 | 消息单份存储于唯一 MainConversation：`goal_chat.message` 同时携带 `conversation_id` 与 `subject_id`（均 NOT NULL）；`sequence` 在 MainConversation 内严格递增唯一 | 【已实现】 | `0076:155-201`（:158-160、:162、:181 `uq_message_sequence`） |
| B-5 | 派生字段在 subject 表：`parent_subject_id` + `fork_message_id`（CHECK 同空/同非空）；**message 表无 fork 字段** | 【已实现】 | `0076:94-96、105-106` |
| B-6 | 服务端可见性 resolver 存在且读面/Worker 共用：`message_visible_in_subject`（递归 CTE 沿 parent 链，祖先边上界=fork_message 的 sequence；`max_seq IS NULL OR m.sequence <= c.max_seq`） + 集合版 `visible_history_rows` | 【已实现】 | `mod.rs:613-652、696-737`（:696-698 注释「读面 REST 与 Worker 编排共用同一 resolver」） |
| B-7 | resolver 使用点：REST 消息读、fork 校验（`fork_message_not_visible`）、Output 来源 lineage 校验、Worker LLM 上下文组装（历史截取最早 40 条，168 已按 D30 修复方向重构为三段编排） | 【已实现】 | `mod.rs:524-534、655-694`；`workspace.rs:280-292`；`orchestration.rs:250-258` |
| B-8 | Execution 绑定：`tenant/goal_chat_id/conversation_id/source_subject_id/source_message_id`（六列复合 FK 同事务绑定源消息）；状态机 CHECK 矩阵 queued/running/completed/failed/cancelled | 【已实现】 | `0076:219-291`（:279-285 复合 FK；:251-269 状态矩阵） |
| B-9 | 同 Subject 单飞：`uq_execution_one_active_per_subject … WHERE status IN ('queued','running')`；服务层预检 | 【已实现】 | `0076:289-291`；`mod.rs:950-963` |
| B-10 | fencing：`claim_generation + lease_token_hash + lease_owner + lease_expires_at`；claim SKIP LOCKED + DB 时钟复验；fenced heartbeat；finalize_completed 先锁 GoalChat 确认 Active、再同事务追加唯一 team_reply + 置 completed | 【已实现】 | `crates/pm-application/src/goal_chat/execution.rs:127-232、236-262、327-482`（:325 注释「Completed 必须与最终回复同事务」）；`0076:210-212` 唯一回复索引 |
| B-11 | 重试：retryable → 回 queued + 指数退避（1s×2^n 上限 300s）；确定性失败 → terminal failed；`context_manifest` 不可变调用审计（`uq_context_manifest_call`） | 【已实现】 | `execution.rs:497-564`；`orchestration.rs:545-549`；`0076:309-330` |
| B-12 | 取消：基线唯一取消路径 = Goal-chat 级终态 `cancel_goal_chat` → 批量 terminalize（执行级取消端点为 168 新增，见 B-14） | 【已实现】 | `lifecycle.rs:33-39`；`execution.rs:570-588` |
| B-13 | Output：归属 `goal_chat_id` + `source_subject_id`（NOT NULL）；`retained_at` 保留语义；provenance 表 `output_source`（应用写路径禁 UPDATE/DELETE）；创建时逐条来源消息须在 source Subject 可见 lineage 内；Workspace 仅列当前 Subject 自身 retained Outputs；跨 Goal-chat 发现 `discover_outputs` 授权前置过滤 | 【已实现】 | `0076:334-371`；`workspace.rs:227-324、421-462、499-540`；`discovery.rs:4-110` |
| B-14 | DEV-TASK-168 已合入 master（PR #87，merge `05cbe10f`）：`collaboration_mode ∈ {single_lead, member_team}`（goal_chat 列，默认 single_lead）、`goal_chat.team_member` 目录、`goal_chat.member_assignment` DAG（fencing 继承父 Execution）、execution 增 `deadline_at`、execution 读端点/参与视图/执行级取消/协作模式切换四路由 | 【已实现】（168 评审链 PASS） | `migrations/0083_goal_chat_member_collaboration.sql`；路由 `pm_goal_chat.rs@05cbe10f:705-718`（`GET …/executions/{eid}`、`GET …/executions/{eid}/assignments`、`POST …/executions/{eid}/cancel`、`PATCH …/collaboration-mode`）；`result/DEV-TASK-168/DEV-REVIEW-168-修复轮3-闭环复核-2026-12-27.md` §3 |
| B-15 | Subject 无改名入口、无用户侧停用/废除路径、无 soft-delete；`status` CHECK 允许 `inactive` 但代码无置 inactive 语句；无「goal 未确认时 Subject 提议」持久机制（subject_suggestions 仅存在于 team_reply metadata，不落独立对象） | 【已实现】（= 缺口事实） | `grep` 全库：`UPDATE goal_chat.subject` 仅 `cognition.rs:203、233`（只写 cognition 列）；`orchestration.rs:44-47`（系统提示要求输出 suggestions）；`orchestration.rs:9-13`（红线：提案不落独立持久对象） |
| B-16 | Goal：固定五字段、`status IN ('pending','confirmed')`；创建仅经用户显式 `POST …/goals`；`confirm_goal` 确认；任何编辑回退 pending + revision+1；Goal 与 Subject 无 FK 关联 | 【已实现】 | `0076:131-151`；`workspace.rs:66-67、95-97、115-168` |
| B-17 | Goal-chat 写操作无 audit 记录（`governance.audit_log.project_id NOT NULL`，Product-scoped Goal-chat 无对应归属路径）→ OD-04=B 裁决：审计能力为 Connected Alpha 前置条件 | 【已实现】（缺口）+【Owner 已确认·未实现】 | DEV-TASK-169 R-15 / OD-04（`result/DEV-TASK-165/OWNER-DECISION-RECORD-V0.1.md` §6） |
| B-18 | Migrations：master 至 `0083_goal_chat_member_collaboration.sql` 共 83 个 | 【已实现】 | `git show origin/master:migrations/` 列表 |

### 3.2 旧设计基线要点（被协调方）

- UI 交互规范 V1.0（Owner 确认）【Owner 已确认·未实现→部分已实现】：Conversation（主交互区）+ Subject Workspace（Overview / Domain Context / Outputs 三 Tab）双区域；「Subject 不是独立 Conversation，也不需要独立消息存储。多个 Subject 共用同一个 MainConversation」（§5.1）；「后台在自然语言讨论开始时建立 Root Subject……第一个可见 Subject 就是 Root Subject」（§5.2）；派生用 ParentSubjectId + ForkMessageId，可见性按 lineage + ForkMessageId、服务端保证（§6.2）；创建 Subject 必须用户逐个确认（§5.3），创建成功后「系统明确询问用户是否现在切换」（§5.4，AC-UI-06）；Goal 信息在第一个 Subject 确认后收缩为 Goal Header，点击返回 Root Subject 的「Goal 主讨论上下文」（§4）；§11「Alpha 明确不做」第 1 条 = 多条独立 Subject Conversation；§14 要求开发团队「不得重新建立 per-Subject Conversation 或 Branch 实体」。
- 设计基线/领域模型/可见性契约（AI 批准设计基线）：「一个 Goal-chat 聚合根；一个且仅一个 MainConversation；一份唯一、追加式的原始 Message 历史」（基线 §1）；可见性公式 `V(S) = Own(S) ∪ {M ∈ V(P(S)) | Seq(M) ≤ Seq(F(S))}`（可见性契约 §4.1）；「Message 一经追加，其 MessageId、Sequence、MainConversationId 和 SubjectId 不得因切换 Current Subject 而改变」（领域模型 §5.2）；Execution 一对一绑定源消息/源 Subject、至多一条最终回复、终态写入栅栏（执行模型 §2/§6/§7.5）；Output 归属 Goal-chat、source Subject 仅 provenance（Output 补遗 §1-§2）。
- 两份 Owner 确认文档的冲突点即 §13 差异矩阵的核心行；收敛补充 §10 要求逐项协调，本文即该协调的交付。

### 3.3 前端现状

**Vue（`Idevance/ai-pm-frontend`，现生产前端）**【已实现】：

- 全局 Shell 已于 2026-12-25 经 Owner 裁决移除常驻 AI 对话列与全局 Context Panel：现为三区工作区（顶栏 52px / 左导航 232px 折叠 60px / 主内容自适应）；`src/components/shell/WorkspaceShell.vue:18-19、235-248`；`AssistantColumn.vue`、`shell/ContextPanel.vue` 文件保留但业务壳不再挂载；store 保留 `aiPanelOpen/contextOpen/focusMode` 状态「以备恢复」。
- Goal-chat 工作台：`src/views/goalchat/GoalChatWorkbenchView.vue`——Conversation（`.gc-chat`，:633-814）+ Subject Workspace（`.gc-workspace`，:817-1123）双区域（文件内注释「HCI-01：Chat + Subject Workspace 双区域」）；三 Tab overview/domain/outputs（:457）；Domain Context 为诚实占位（依赖 DEV-TASK-119/122 线，未接通不伪造）；Outputs Tab 含 Goals 管理、Outputs 列表、Discovery、Handoff。
- 消息渲染：`listSubjectMessages(id, subjectId)` 取**服务端 lineage 解析后的可见集**直接渲染，无客户端 lineage 过滤；执行状态只信后端 ExecutionView；2.5s 轮询。
- 状态管理：无 Goal-chat 专用 Pinia store；工作台全部状态为组件本地 ref（`chat/subjects/messages/workspace/handoffs`，:67-76）。
- 路由：`/goal-chat`（列表）、`/goal-chat/:goalChatId`（工作台）、`/goal-chat/:goalChatId/outputs/:outputId`、`/products/:productId/goal-chat`（`src/router/index.ts:370-377`、`src/router/navigation.ts:173-177、240-246`）；API client `src/api/goalchat.ts`（BASE `/v1/pm/goal-chats`）。

**React（`Idevance/frontend`，DEV-TASK-167 分支态）**【已实现·分支未合并】：

- `feat/dev-task-167-app-shell-release-candidate@68ee9f1`「feat(shell): implement V1 four-region shell and scoped AI Chat」：Navigation / Main Area / AI Chat（持久独立入口，Scope 选择 Product/独立 Project，互斥不可变）/ Context Panel（Context/Sources/Results/Actions + History Drawer）四区已实现；`src/app/AppShell.tsx`、`src/app/router.tsx`（路由 `/`、`/ai-chat`、`/goal-chat`、`/inbox`、`/execution`、`/resources`、`/settings`）、`src/features/ai-chat/*`（ScopeChooserForm 等）、`src/domain/scope.ts`。
- Goal-chat 页仅为初始占位：`src/pages/GoalChatPage.tsx`——「Conversation-only 初始态 + Not connected 诚实占位」，未发明 Goal/Subject；无消息发送、无认证集成（Phase 1 边界，DEV-TASK-167 §4）。
- Draft PR #7 未合并；无部署。

### 3.4 设计候选现状（React 线）

- DEV-TASK-166 V0.2（交互模型 + 页面线框，2026-12-27 同步 AI Chat Scope 澄清）：React 采用 V1 四区 Shell + 主画布；**Goal-chat 章节仍按旧模型**——「多个 Subject 共用 MainConversation，不建立独立 Conversation 或 Branch 实体」（交互模型 §5.1）、Root Subject 确认后进入 Conversation + Subject Workspace（线框 §3/§4）、创建后询问是否切换（线框 §5）。
- DEV-TASK-169 候选（2026-12-26）：Architecture V0.2（分层、路由、状态托管——GoalChat-keyed runtime host 持「per-Subject coherent snapshots」原子切换）、AI Interaction Runtime V0.2、Goal-chat Structured Response Contract V0.2（`metadata.goal_chat_envelope` 契约分离、subject_suggestions 仅 create|fork、无泛化 Subject-create 路由、Root Subject 可见标题确认无 REST 端点 = R-08 缺口）、R-07…R-20 处置矩阵。全部为 DESIGN CANDIDATE，独立复核未完成。

### 3.5 状态滞后与记录差异（如实报告）

1. DEV-TASK-168：dev-ai-om 任务文件与 result README（@ `f28f0483`）仍记录「分支态 `7f55136f` 待 Owner 验收/合并授权」；但 `Idevance/ai-pm` origin/master 已出现 merge commit `05cbe10f`（Merge pull request #87），T0–T4 全链已在 master（本文 §3.1 B-14 按已合入核实）。**该合并晚于 dev-ai-om 最新登记**，需由 168 任务线补记状态；本文不代为改写任务状态。
2. DEV-TASK-169：任务文件 §11 状态日志仍写「实质整改尚未开始」，与 §10 证据表（V0.2 候选已交付）不一致（任务文件自身已有记载，本文引用时以两处并列呈现）。
3. HCI-01 多 LLM 设计文档文头仍标「待独立评审与 Owner 验收」，实际 DEV-决策-030 已验收（任务文件已记载，文头未同步）。

## 4. Owner 已确认的产品约束（不得擅自修改）

以下为本文全部设计的约束输入。逐条标注来源；与任何旧文档冲突时，旧文档须修订而非本清单让步。

### 4.1 Goal 与 Subject（收敛补充 §3）

- C-01 新建 Goal-chat 后**首先进入 Goal-level Discussion**；不要求先填表单。【Owner 已确认】
- C-02 Goal 的正式定义由 LLM 整理为结构化提议，用户明确确认后生效；确认前右侧 Goal 区显示「正在明确目标」。【Owner 已确认】
- C-03 Goal 确认后，LLM **可直接创建 Subject，不需要逐个提议接受流程**；确认前潜在 Subject 只能作为待确认提议，用户接受后才创建，并保留提议来源与接受/拒绝记录；拒绝后不得自动重提。【Owner 已确认】
- C-04 Subject 创建后用户**留在当前 Discussion，不自动跳转**；进入 Subject Discussion 须经右侧 Context Panel 选择。【Owner 已确认】
- C-05 Subject 不必创建时完整：最小信息 Name（必需）、Purpose（建议）、Context（可选）；不要求 Domain Objects / Output / Records 已存在。【Owner 已确认】
- C-06 Subject 可逐步完善；Purpose / Context 由 LLM 根据 Discussion 维护，用户以自然语言纠正澄清。【Owner 已确认】
- C-07 **用户手动修改 Subject Name 后，该名称转为用户控制，LLM 不得自动修改，除非用户再次主动要求**。【Owner 已确认】
- C-08 正式业务定义（Domain Objects、Business Rules、Output 等）的结构化变更仍须用户明确确认。【Owner 已确认】
- C-09 Goal 确认后仍可修改（讨论 → 正式提议 → 用户确认）；修改生效后 LLM 逐项说明受影响 Subjects；**不得自动修改、删除或废除任何 Subject**。【Owner 已确认】

### 4.2 Discussion 与导航（收敛补充 §5、§7、§8）

- C-10 Goal-level Discussion 与每个 Subject Discussion **分别拥有独立的对话上下文和历史**；每个 Goal 和每个 Subject 都有自己的 Discussion 历史。【Owner 已确认】
- C-11 Goal/Subject 切换时 Chat 与 Context Panel 同步切换；切换不丢失其他 Discussion 的历史；**切换不等于离开 Goal-chat，不触发离开/关闭检查**。【Owner 已确认】
- C-12 切换 Discussion 的**边界由服务端保证，不得仅做前端假分离**（收敛补充 §10 对 DEV-TASK-168/169 契约、后端持久化与消息可见性的协调要求）。【Owner 已确认】
- C-13 Chat 交互参考主流聊天产品（ChatGPT 式）；输入框固定底部；AI 回复逐步呈现但**不改变 REST-first 等已批准技术契约**；普通回答自然语言，聚焦澄清与正式决策按需结构化，不卡片化一切。【Owner 已确认】
- C-14 标题栏：Goal-level Discussion 显示 Goal 名称 + Goal Discussion 标识；Subject Discussion 显示「Goal 名称 / Subject 名称」；标题栏不承担对象切换，切换由右侧 Panel 完成。【Owner 已确认】

### 4.3 Subject 废除（收敛补充 §4.2）

- C-15 废除与删除产品语义相同：从当前有效 Subjects 移除，不再参与后续工作；**历史 Discussion、Records 和决策依据必须保留**。【Owner 已确认】
- C-16 **LLM 不得自行废除 Subject**；废除前系统做影响分析并提示，**影响分析不得自动修改其他 Subject、删除依赖或判定依赖失效**，最终由用户决定。【Owner 已确认】

### 4.4 桌面布局与全局边界（收敛补充 §6；OD-03=A；D166-RD-09）

- C-17 Goal-chat 内部双栏：左 Chat + 右 Context Panel；Panel 内部固定顺序：Goal（顶部）/ Subjects / 待用户处理事项（始终可见，点击进入对应 Discussion 处理）；Panel 是上下文视图，不是第二套编辑工作流，不在其中直接编辑正式业务定义。【Owner 已确认】
- C-18 分隔线可拖动、键盘调整、双击复位；Panel 可收起/恢复且不丢上下文与滚动位置。【Owner 已确认】
- C-19 **本轮不考虑移动端**。【Owner 已确认】
- C-20 全局 React Shell 维持 V1 四区（OD-03=A，2026-12-26）：Navigation / Main Area / **持久独立 AI Chat 入口 / Context Panel**；Goal-chat 位于 Main Area；**AI Chat 不是 Goal-chat Discussion**，两者分离入口、互不承载（D166-RD-09）；AI Chat 会话 Scope（Product / 独立 Project）互斥且创建后不可变。【Owner 已确认】
- C-21 Goal-chat 内部 Context Panel ≠ 全局 Context Panel（后者恰好 Context/Sources/Results/Actions 四标签 + History Drawer，对应 AI Chat 会话）；Goal-chat 内部 Chat ≠ 全局 AI Chat；不得出现第五个全局主区域。【Owner 已确认（V1 基线 §2/§3 + 收敛补充）】

### 4.5 执行与审计边界（OD-01=A、OD-04=B、DEV-决策-030）

- C-22 REST-first Alpha 降级 + 既有消息读端点条件轮询（2500ms 初始、隐藏暂停、失败退避）；无 token streaming / 执行进度 / 单代取消展示；同 Subject 在途期间禁用再次发送；失败/刷新未知态中性呈现；GAP-API-01 execution 读端点已由 168 T4 落地。【Owner 已确认】
- C-23 Goal-chat 受保护写操作的审计能力为 Connected Alpha **前置条件**（OD-04=B）：后端审计模型 + 可查询证据先行；前端不得把请求成功等同于审计已记录。【Owner 已确认】
- C-24 成员协作（168，DEV-决策-030）：协作模式逐 Goal-chat 显式开启；一条 Execution 至多一条 team_reply；成员结果永不进 MainConversation；Assignment fencing 继承父 Execution；全部写语句以父 execution fencing 谓词为前置。【Owner 已确认·已实现】

> 以上 24 条为不可让步约束。本文其余全部内容（§5–§16）是在其约束下的协调设计，其中【本次新设计】与【待 Owner 决定】条目不因本文撰写而生效。
