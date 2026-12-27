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

## 5. 领域模型：Goal / Root Subject / Subject / Discussion

### 5.1 目标领域关系图（【本次新设计】）

```text
                    ┌──────────────────────────────────────────────────────┐
                    │ GoalChat（聚合根，不变）                              │
                    │ OwnerScope(Product|Project) · lifecycle              │
                    │ Active/Completed/Cancelled · revision                │
                    └──────┬───────────────┬───────────────┬───────────────┘
                           │1              │1              │0..*
            ┌──────────────▼────┐   ┌──────▼──────────┐   ┌─▼──────────────┐
            │ GoalDiscussion    │   │ CurrentScope    │   │ Goal           │
            │ （新实体，goal 级）│   │ （goal|subject, │   │ 五字段          │
            │ 独立持久身份       │   │  替代 Current-  │   │ pending/       │
            │ ── Message* ──────│   │   SubjectId）   │   │ confirmed      │
            └───────────────────┘   └──────┬──────────┘   └────────────────┘
                                           │0..1 指向当前 Subject
    ┌──────────────────────────────────────┼──────────────────────────────┐
    │ 0..* Subject（演化）                  │                              │
    │ Name / Purpose / Context             │  name_controlled_by_user     │
    │ status: active|abolished             │  （Name 用户所有权保护）      │
    │ parent_subject_id? fork_anchor?      │                              │
    │   （派生关系，见 §6.4，待 Owner）     │                              │
    └──────┬───────────────────────────────┴──────────┬───────────────────┘
           │1:1                                        │0..*（Goal 未确认期）
    ┌──────▼───────────────┐                   ┌───────▼───────────────┐
    │ SubjectDiscussion    │                   │ SubjectProposal       │
    │ （新实体，subject 级）│                   │ pending/accepted/     │
    │ 独立持久身份          │                   │ rejected（拒绝记录保留）│
    │ ── Message* ─────────│                   └───────────────────────┘
    │ 继承边界引用（可选）   │
    └──────┬───────────────┘
           │ 每个 Message 恰属一个 Discussion（discussion_id NOT NULL）
           │ Execution → source_discussion_id + source_message（不变式保持）
           │ Output → owner=GoalChat，source_subject/source_discussion = provenance
           └── ContextManifest*（不可变调用审计，不变）
```

要点：**Discussion 成为持久领域实体**；消息物理归属从「单一 MainConversation + subject_id 判别」改为「每个 Discussion 独立持有自己的消息」；Subject 与 Discussion 一对一；Goal 级讨论不再寄宿于任何 Subject。聚合根、Goal、Execution fencing、Output 归属、Context Manifest、CUT 交接等既有不变式全部保留。

### 5.2 实体职责说明（【本次新设计】，语义沿用【AI 批准设计基线】处标注）

| 实体 | 职责 | 主要字段/约束变化 | 状态依据 |
|---|---|---|---|
| GoalChat | 讨论空间聚合根；OwnerScope 与生命周期权威 | 不变；`current_subject_id` 语义泛化为 CurrentScope（goal 或 subject）【本次新设计】 | 聚合/生命周期沿用基线 §2.1【AI 批准设计基线】 |
| **GoalDiscussion**（新） | Goal 级讨论的唯一持久容器：Goal 的形成、澄清、修改提议、Subject 创建相关讨论、废除影响分析讨论均在此进行；Goal 未确认时它就是「正在明确目标」的 Discussion | `id, goal_chat_id (UNIQUE), status(active|archived), created_at`；每 GoalChat 恰一个【本次新设计】 | 对应收敛补充 §3.1【Owner 已确认】 |
| **SubjectDiscussion**（新） | 单个 Subject 的独立讨论容器；创建时可选携带继承边界引用（§6.4） | `id, goal_chat_id, subject_id (UNIQUE), inherited_from (nullable), status(active|archived), created_at`【本次新设计】 | 对应收敛补充 §5【Owner 已确认】 |
| Subject | 讨论主题/探索上下文边界（语义不变：不是任务、不是方案确认）；新增 Name 所有权与废除 | `title→name`、`description→purpose`、新增 `context`、`name_controlled_by_user bool`、`status active|abolished`（`inactive` 冻结不再使用，ODC-08）【本次新设计】；字段演化对应收敛补充 §3.3 最小信息【Owner 已确认】 | 语义沿用基线 §2.3；字段演化【本次新设计】 |
| SubjectProposal（新） | Goal 确认前的待确认提议记录：提议内容、提议来源（消息/讨论）、接受/拒绝记录与时间；拒绝记录保留，不自动重提 | `id, goal_chat_id, name/purpose/context 草稿, status pending|accepted|rejected, source_message_ref, decided_at`【本次新设计】 | 收敛补充 §3.2/§4.1 要求保留提议来源与接受/拒绝记录【Owner 已确认】；持久化形态【本次新设计】 |
| Goal | Goal-chat 内部目标（非正式 Product/Project Goal）；五字段、pending/confirmed、用户确认门禁 | 不变 | 基线 §2.2【AI 批准设计基线】+ GCH-11~14【Owner 已确认（登记册）】 |
| Message | 讨论消息；**归属恰好一个 Discussion**；Discussion 内 sequence 严格递增 | `conversation_id` → `discussion_id`；`subject_id` 改为可空（仅 SubjectDiscussion 消息填写）；GoalDiscussion 消息 subject_id 为 NULL【本次新设计】 | 单份存储/追加式/序号因果沿用基线 §2.4【AI 批准设计基线】 |
| Execution | 一条用户消息触发的一轮团队处理 | 新增 `source_discussion_id`；subject 级执行保持 `source_subject_id`；goal 级执行 `source_subject_id` 为 NULL【本次新设计】 | 绑定/唯一回复/重试/终态栅栏沿用执行模型 §2/§6/§7【AI 批准设计基线】+ 168【Owner 已确认·已实现】 |
| Output | 讨论成果；owner=GoalChat；source Subject/Discussion 为 provenance | 新增 `source_discussion_id`；subject 级 Output 保持 source_subject_id；goal 级 Output 的 source_subject_id 为 NULL【本次新设计】 | 归属/生命周期沿用 Output 补遗【AI 批准设计基线】 |
| ContextManifest | 每次实际模型调用的不可变输入清单 | 不变；清单内的消息引用改为 (discussion_id, message_id, sequence) | 技术契约 §6【AI 批准设计基线】 |
| MainConversation | —— | **目标模型中不再作为领域实体存在**（§6.2 兼容映射） | 旧实体【已实现】，退役方式【待 Owner 决定】 |
| Root Subject | —— | **目标模型不再自动创建**；历史行处置见 §5.4/ODC-02 | 旧概念【已实现】→ 兼容处置【待 Owner 决定】 |

### 5.3 审计域 A：七个必答问题

**A1. 现有 Root Subject 是否仍然必要？**
不再必要。旧模型中 Root Subject 的唯一结构性职责是：承载 Goal 未形成前的讨论（「Goal 主讨论」），并充当 MainConversation 中第一个 subject_id 归属（【已实现】B-1/B-3；UI 规范 V1.0 §4.2「返回 Root Subject 对应的 Goal 主讨论上下文」）。新模型中该职责由 GoalDiscussion 承担（C-01/C-10），Root Subject 失去存在理由。

**A2. Root Subject 是领域实体、兼容实体，还是历史实现概念？**
三者都是，分阶段看：当前【已实现】是领域实体（唯一性索引、创建事务、current_subject_id 初始指向）；在新模型中降级为**兼容实体**（仅为已存量 Goal-chat 保留的迁移标记，A7/ODC-02）；对新建 Goal-chat 而言是**历史实现概念**（不再创建）。

**A3. Goal-level Discussion 是否需要独立于 Root Subject 的身份？**
需要。收敛补充 C-10/C-12 要求独立对话上下文且服务端保证边界；若 Goal 级讨论继续借用 Root Subject 身份，则「Subjects 列表」「Subject 生命周期」「废除」语义都会被污染（废除一个伪 Subject = 废除 Goal 级讨论，违反 C-15 的历史保留意图）。因此 GoalDiscussion 必须有自己的持久身份（【本次新设计】§5.1）。

**A4. Goal 和 Root Subject 是否存在一对一关系？**
旧模型：事实上是一对一——Root Subject 兼任 Goal 级讨论宿主（【已实现】B-1；UI 规范 V1.0 §4）。新模型：**不存在**该关系；Goal 级讨论挂在 GoalChat 上（GoalDiscussion 1:1 GoalChat），与任何 Subject 无关；Goal 实体（0..*）与 Discussion 没有归属 FK——多个 Goal 行共用同一个 Goal 级 Discussion（沿用 GCH-08「多 Goal 独立维度」）。

**A5. 新建 Goal-chat 后，是否需要立即创建 Root Subject？**
新模型：**不需要，且不应创建**。C-01/C-05 表明初始状态只有 GoalDiscussion 和（后来的）提议记录；首个 Subject 只能经提议接受（Goal 确认前）或 LLM 直接创建（Goal 确认后）进入存在。这与【已实现】B-1 的「创建即自动建 Root」相反，属于必须的规范修订点（§13 差异矩阵 R-3 行；旧 UI 规范 §5.2、基线 §2.3「初始 Root Subject 由系统自动建立」、AC-01 均需修订）。

**A6. Goal 确认后创建的第一个普通 Subject 与 Root Subject 有何区别？**
旧模型：第一个可见 Subject 就是 Root Subject（UI 规范 §5.2），用户确认的只是它的可见标题/描述——不存在「第一个普通 Subject」概念。新模型：第一个 Subject 是**真实工作主题**，经 C-03 两条路径之一创建；它与 Root Subject 无继承关系（不存在 Root），其 SubjectDiscussion 是全新容器（是否携带 Goal 级历史继承见 §6.4/ODC-05）。

**A6-附. 提议路径与直接创建路径的门禁差异**（收敛补充 §10「更新用户可见状态、审计与创建记录语义；不改变正式决策门禁」）：确认前创建必须走 SubjectProposal 的用户接受动作（显式门禁）；确认后 LLM 创建不再有逐个接受门禁，但创建动作必须落审计记录（操作者=LLM、依据=已确认 Goal 授权、来源消息引用）——审计能力即 OD-04=B 的前置项（C-23）。

**A7. 旧 Root Subject 数据如何兼容？**
分三层（迁移方案细节在 §11.3，决策在 ODC-02）：

1. **消息**：旧 `message.subject_id = RootSubjectId` 的全部消息（无论 sequence 前后）在语义上都是「Goal 级讨论」的消息——旧 UI 中 Root Subject 上下文就是 Goal 主讨论（UI 规范 V1.0 §4.2）。迁移映射：`subject_id = RootSubjectId 的消息 → GoalDiscussion`；`subject_id = 其他 Subject 的消息 → 该 Subject 的 SubjectDiscussion`。一一对应，零正文复制、零丢失。
2. **Root Subject 行**：保留不删（禁止事项：「不得因新交互模型而直接删除旧历史或 Root Subject」）。推荐处置 = 标记 `origin='legacy_root'` + 从 Subjects 有效列表排除 + 其历史消息已迁至 GoalDiscussion；对外语义为「该 Goal-chat 的历史 Goal 级讨论锚点（已退役）」。备选处置见 ODC-02 备选 B（复用为锚点实体）。
3. **派生链**：非 Root Subject 的 `fork_message_id` 指向的消息若位于 Root/祖先归属的消息集内，迁移后按 §6.4 的继承边界引用改写（边界 = (父 Discussion, sequence)），语义等价。

### 5.4 领域不变量（目标模型；标注沿用者）

1. 每个 GoalChat 恰有一个 GoalDiscussion；每个 Subject 至多一个 SubjectDiscussion（1:1）。【本次新设计】
2. 每条 Message 恰归属于一个 Discussion；一经追加，其 MessageId、DiscussionId、（Discussion 内）Sequence、归属不得因切换 CurrentScope 而改变（沿用领域模型 §5.2 不可变归属原则，容器更换）。【本次新设计 + 沿用】
3. Discussion 内 Sequence 严格递增、唯一、不可重用；时间戳不承担因果排序（沿用基线 §2.4，作用域从 MainConversation 改为 Discussion）。【沿用】
4. GoalDiscussion 与 SubjectDiscussion 相互独立：任一方向的读取、上下文组装、执行恢复都不得未加边界地跨容器（服务端保证，§6.5）。【本次新设计】
5. SubjectDiscussion 对祖先 Discussion 的可见性只能经继承边界引用获得，边界不可变（§6.4；沿用可见性契约 §4 的边界思想）。【本次新设计 + 沿用，待 ODC-04/05】
6. Execution 绑定其源 Discussion；最终团队回复追加到源 Discussion，与用户当前所在 Discussion 无关（沿用执行模型 §6.1「回复归属 SourceSubjectId 而非当前 Subject」）。【沿用】
7. GoalChat 终态（Completed/Cancelled）后任何 Discussion 不得再追加讨论消息；终态写入栅栏不变（沿用执行模型 §7.5 + 技术契约 §5.2 fencing）。【沿用】
8. Output owner 恒为 GoalChat；Subject/Discussion 只是 provenance；废除 Subject 不改变 Output 存续（沿用 Output 补遗 §1-§3）。【沿用】
9. Subject 废除后其 SubjectDiscussion 转 archived（只读），消息、执行记录、Output、审计全部保留。【本次新设计（实现 C-15）】
10. LLM 不得自行废除 Subject、不得自动改名用户控制的 Name、不得自动恢复已废除 Subject（实现 C-07/C-16；恢复是否提供见 ODC-09）。【本次新设计（实现 Owner 约束）】

## 6. Discussion 身份、消息归属和历史继承契约

### 6.1 审计域 B 必答清单（逐项）

**B1. 每个 Discussion 是否有独立持久化身份？**
是——`goal_chat.discussion` 表（GoalDiscussion + SubjectDiscussion 两 kind），独立 `id`、独立状态、独立创建时间。【本次新设计；实现 C-10/C-12】

**B2. 每个用户消息和 AI 消息归属于哪个 Discussion？**
写入时绑定：提交请求解析为当前 Discussion（goal 或 subject scope），消息以 `discussion_id` 持久化；team_reply 追加到其 Execution 的源 Discussion（非用户当前视图）。归属一经写入不可变（§5.4 不变量 2）。【本次新设计 + 沿用】

**B3. 新 Subject 创建时是否继承 Goal Discussion 的历史？**
物理上永不复制/归属转移。语义上有两个候选（ODC-05）：
- 方案 A（推荐）：**创建时继承边界引用**——SubjectDiscussion 记录 `inherited_from = (goal_discussion_id, boundary_sequence_at_creation)`；LLM 上下文组装可读「Goal 级讨论截至创建点的历史」；UI 在 Subject Discussion 顶部以明确标识展示「继承自 Goal Discussion（截至创建时）」；边界后 Goal 级新消息对 Subject 不可见。理由：保持 LLM 跨级连贯性（旧模型第一个 Subject 即 Root、天然全量可见；完全不继承会使 Subject 首轮对话丢失目标语境），且不复制正文。
- 方案 B：完全不继承；LLM 仅依 Goal/Subject 结构化字段 + 显式引用。更彻底独立，但 Subject 首轮上下文断裂风险高。
无论哪种方案，Subject Discussion 主时间线都是该 Subject 自己的消息；继承内容（方案 A）以折叠的「继承上下文」区块呈现，不与本 Discussion 消息混淆。

**B4. 是否允许 Subject 从另一个 Subject 派生？**
旧模型允许（ParentSubject/ChildSubject 方案探索语义，基线 §2.3（2026-12-22 修订）+ UI 规范 §16，均未被收敛补充废止）。本文建议**保留派生**（ODC-04），机制适配：派生创建新 Subject + 新 SubjectDiscussion + 继承边界引用指向父 SubjectDiscussion 的某条消息（`fork_anchor = (parent_discussion_id, parent_message_sequence)`）；方案探索隔离语义（子互不可见、不回写父）由继承边界天然保证。

**B5. 派生后是否保留 ForkMessageId 语义？**
保留但重新解释：从「共享消息流内的可见性切点」变为「父 Discussion 内的不可变继承边界引用」。旧数据迁移时原 `fork_message_id`（指向 MainConversation 全局 sequence 空间的消息）改写为 `(父 Discussion, 该消息在父 Discussion 内的 sequence)`；对 Root→X 的旧派生，父容器为 GoalDiscussion（§5.3 A7）。【本次新设计；待 ODC-04 确认派生保留】

**B6. 如何避免两个 Discussion 之间的消息相互泄漏？**
四层服务端保证（§6.5）：物理归属（discussion_id NOT NULL + FK）；读取面一律按 Discussion 键（所有列表/分页/详情端点以 discussion 为 scope，服务端校验该 discussion 属于当前 GoalChat 且调用者有权）；LLM/Worker 上下文组装共用同一 resolver，只装载 Visible(D)；跨容器内容仅能经继承边界引用或 Output 发现/显式引用/采纳通道进入（沿用基线 §2.5/§2.14）。前端不做任何过滤兜底（可见性契约 §5「禁止仅在前端隐藏」沿用）。

**B7. 历史消息是否复制？如果不复制，如何引用和追溯？**
永不复制正文。引用 = `(goal_chat_id, discussion_id, message_id, sequence)` 四元引用；Output provenance（`output_source` 表）扩展记录 source_discussion_id；Context Manifest 记录实际装载的消息引用清单；继承边界引用也是引用而非复制。追溯链：Output → 来源 Subject/Discussion → 来源 Message → 其 Discussion。【沿用 Output 补遗 §2/§5】

**B8. 用户切换 Discussion 后，后端如何保证消息历史边界？**
(a) 切换是纯读/导航操作：只改 GoalChat 的 CurrentScope 引用，不改任何消息/状态（沿用「切换不改 Active/Inactive」正交原则）；(b) 提交原子绑定：消息写入以服务端认定的当前 scope 为归属，过期 scope 提交被拒（沿用 AC-06 幂等与 stale 拒绝语义）；(c) 单飞约束按 Discussion 生效（§7.2）；(d) 读端点按 discussion 分页（sequence 游标），不提供「全 Goal-chat 消息流」读取面；(e) Worker 与 REST 共用 resolver（B-6 共用原则的 Discussion 版）。

### 6.2 可见性规则重述（Discussion 版）

旧公式（可见性契约 §4.1）：`V(S) = Own(S)`（根）；`V(S) = Own(S) ∪ {M ∈ V(P(S)) | Seq(M) ≤ Seq(F(S))}`（派生），递归应用于完整 lineage。

目标公式（【本次新设计】，语义等价改造）：

```text
Messages(D)            = discussion_id = D 的全部消息（物理归属）
InheritView(D_subject) = ∅                                                （无继承边界时）
                       | InheritView(parent_disc, ≤fork_anchor_seq)       （有边界时，递归）
Visible(D_subject)     = Messages(D_subject) ∪ InheritView(D_subject)
Visible(D_goal)        = Messages(D_goal)
```

- 与旧模型的映射：`Own(S)` = `Messages(D_S)`；祖先边 = 继承边界引用；`fork_message_id` 边界 = `fork_anchor_seq`。递归、单份存储、派生后隔离、不自动传播等性质全部保持。
- 变化：旧模型祖先可见集按「全局 sequence ≤ fork 序号」计算；新模型按「父 Discussion 内序号 ≤ anchor」计算。两序列空间不同，但边界语义（继承到指定消息为止）一致；迁移时一一换算。

### 6.3 服务端 resolver 设计（【本次新设计】）

- 新 resolver：`messages_visible_in_discussion(goal_chat_id, discussion_id)`——物理归属查询 + 递归 CTE 沿继承边界引用上溯（替换现 `visible_history_rows` 的 parent_subject_id 链为 inherited_from 链）。
- 单一实现，全部调用方共用（REST 消息列表、fork/继承校验、Output lineage 校验、Worker 上下文组装、恢复）——沿用 B-6 共用原则与可见性契约 §5「所有读取路径共享同一规则」。
- 调用契约：禁止「LLM Worker 绕过 Discussion 边界直接读全 GoalChat 消息」（沿用可见性契约 §5 对 Worker 的禁止，容器替换）。

### 6.4 派生与继承边界的约束（待 ODC-04 确认派生保留后生效）

1. 继承边界引用只能指向父 Discussion 当时已存在的消息（线性化点校验，沿用可见性契约 §4.4 Fork 校验七条的 Discussion 版）。
2. 边界一经创建不可变、不可移动。
3. 目标态新建 Goal-chat 中，从 GoalDiscussion 创建 Subject 不设 fork 锚点、只设创建点继承引用（ODC-05 方案 A）；Subject→Subject 派生设 fork 锚点。
4. 兄弟隔离：两兄弟 Subject 的继承集都源自父 Discussion 的边界前缀，互不包含对方边界后的消息——与旧 AC-04 等价。

### 6.5 防泄漏检查清单（实现与验收共用）

| 检查项 | 服务端机制 | 证据/验收锚点 |
|---|---|---|
| 消息物理归属 | `message.discussion_id NOT NULL` + 复合 FK `(tenant, goal_chat, discussion)` | §11.1 schema |
| 读面 scope 强制 | 全部消息读取端点以 discussion 为参数；越 scope 404/403 | §11.2 API 影响表 |
| Worker 上下文 | 共用 resolver；Manifest 记录实际装载引用 | 技术契约 §6.3 沿用 |
| 提交绑定 | 写入时解析当前 scope；stale 拒绝 | 沿用 AC-06 |
| 单飞 | 每 Discussion 至多一个 queued/running Execution | §7.2 |
| 继承边界 | 不可变、线性化校验、递归有界 | §6.4 |
| 跨容器内容 | 仅继承边界 / Public Output 发现 / 显式引用 / 采纳 | 基线 §2.5/§2.14 沿用 |
| 前端 | 零过滤兜底；渲染即服务端返回集 | Vue 现状即如此（§3.3） |

### 6.6 三个消息历史示例（【本次新设计】下的行为刻画）

**示例 1：Goal 创建 Subject（Goal 确认后 LLM 直接创建，C-03/C-04）**

```text
GoalDiscussion D_G：g1(用户) → g2(team：Goal 草案+聚焦问题) → g3(用户确认 Goal)
  → g4(team：Goal 已确认。基于当前讨论，我直接创建 Subject「数据权限模型」)
  → [创建事件：Subject S1，D_S1.inherited_from=(D_G, seq(g4))]   （ODC-05 方案 A）
  → g5(用户) → g6(team)          ← 用户留在 D_G（C-04），g5/g6 属于 D_G
D_S1：空（继承引用指向 D_G 截至 g4）
  → s1(用户，进入 S1 后第一条) → s2(team)   ← 属于 D_S1；此后 D_G 新消息（g7…）对 S1 不可见
```
归属判定：g1–g6 ∈ D_G；s1–s2 ∈ D_S1；创建不跳转（用户当前 Discussion 不变）；S1 首轮 LLM 上下文 = 继承边界内的 D_G 历史 + 结构化 Goal/Subject 字段。

**示例 2：Subject 派生 Subject（ODC-04 保留派生的前提下，语义沿用旧 AC-04）**

```text
D_S1：s1 → s2 → s3 → s4
派生事件：从 s2 创建 S2；D_S2.fork_anchor=(D_S1, seq(s2))
D_S1 追加：s5 → s6                ← S2 不可见
D_S2：t1 → t2                    ← S1 不可见
可见集：Visible(D_S2) = {t1,t2} ∪ {s1,s2}（继承前缀）；s3/s4/s5/s6 对 S2 不可见；
        t1/t2 对 S1 不可见；兄弟 S3（若存在）互不可见对方任何消息。
```
物理存储：s1–s6 ∈ D_S1，t1–t2 ∈ D_S2；零复制；追溯 = (goal_chat, discussion, message, sequence)。

**示例 3：两个 Subject 并行讨论 + 执行归属**

```text
D_S1：s1(用户) → [Execution E1 绑定 (D_S1, s1)] → s2(team，E1 的唯一回复)
D_S3：u1(用户) → [Execution E3 绑定 (D_S3, u1)] → u2(team)
用户在 S1 等待 E1 期间切换到 S3 发起 E3：两 Execution 并行（不同 Discussion，单飞不冲突）；
E1 完成时用户正在 D_S3：s2 仍追加到 D_S1（绑定不变式 §5.4-6）；
切回 S1 时看到 s1、s2，看不到 u1/u2；D_S3 中亦无 s2 的影子。
```
单飞约束：`uq_execution_one_active_per_subject` 在 S1、S3 各自成立；goal 级讨论同样适用（§7.2）。

### 6.7 旧模型四要素的处置小结

| 旧概念 | 处置 | 依据 |
|---|---|---|
| MainConversation | 目标模型退役；迁移期保留表与数据，消息经映射取得 Discussion 归属；「一 GoalChat 恰一条」约束废止（经 Owner 批准的规范修订） | §5.3 A7、§11.3；冲突源 UI 规范 §5.1/基线 §1 |
| Subject lineage（parent_subject_id 链） | 派生保留（待 ODC-04）；lineage 链改由 Discussion 继承边界链承载 | §6.4 |
| ParentSubjectId | 保留为 Subject↔Subject 派生关系字段（表达方案探索语义，UI 展示用），可见性不再由它计算 | §6.4；基线 §2.3 |
| ForkMessageId | 保留为不可变继承边界引用（父 Discussion + 序号）；旧值迁移换算 | §6.4、B5 |
| 服务端消息可见性 resolver | 重写为 Discussion 版（§6.3）；共用原则、服务端保证、禁前端过滤全部沿用 | B-6、可见性契约 §5 |

## 7. Execution / Output 归属契约

### 7.1 审计域 C 必答清单

**C1. Execution 是否绑定发起它的 Discussion？**
是（目标模型）：Execution 新增 `source_discussion_id`，与 `source_message_id` 同事务绑定（沿用【已实现】B-8 复合 FK 模式，容器扩展）。goal 级执行的源 Discussion = GoalDiscussion。

**C2. Execution 是否绑定 Subject？**
Subject 级执行保持绑定 `source_subject_id`（不变式沿用）；goal 级执行不绑定 Subject（`source_subject_id` 为 NULL，CHECK：`source_subject_id IS NULL ⇔ source_discussion.kind='goal_level'`）。旧模型「每条消息必有 subject_id」随之放宽（§11.1）。

**C3. 用户切换 Discussion 时，正在执行的任务如何展示？**
切换不改变执行（沿用执行模型；OD-01=A）。展示规则【本次新设计】：执行与其唯一回复归属源 Discussion；当前 Discussion 的消息面只在回复落回本 Discussion 时变化；**跨 Discussion 的在途执行在右侧 Context Panel「待用户处理事项」区显示摘要状态**（如「Subject A 正在生成回复」），点击跳转到源 Discussion——这是 C-17「待处理事项始终可见」的自然应用；面板所用事实 = 客户端已持有的提交回执与既有消息读端点，如实标注「状态未知/等待回复」，不伪造进度（OD-01=A：不假设执行状态 API）。

**C4. 执行完成后，结果归属于哪个对象？**
唯一 team_reply 追加到源 Discussion（同事务 finalize，沿用【已实现】B-10）；执行记录、Context Manifest 留在源 Discussion/GoalChat 审计边界内。

**C5. Output 的权威归属是什么？**
不变：Output 归属且仅归属一个 GoalChat（Output 补遗 §1-§2）；`source_subject_id`/`source_discussion_id` 是 provenance，不是 owner，不决定生命周期。goal 级讨论保留的 Output：`source_subject_id = NULL`、`source_discussion_id = GoalDiscussion`。

**C6. Subject 废除后，历史 Execution 和 Output 如何保留？**
全部保留：Execution 行、Manifest、消息、Output 均不受废除影响（Output 补遗 §3「Subject 变为 Inactive 不删除、不隐藏、不转移其 Outputs」扩展到 abolished【本次新设计】）；SubjectDiscussion 转 archived 只读；跨 Goal-chat 发现仍可发现该 Subject 来源的 retained Output，来源展示为「（已废除）Subject 名称」（来源身份保留）。在途执行守卫见 §8.4。

**C7. 不同 Subject 之间如何引用和采用 Output？**
完全沿用：跨 Subject 默认经 Public Output 发现/引用；Explicit Adoption 需用户确认；引用不复制、不转移 owner；新综合成果由用户明确要求保留才创建新 Output 并记录来源引用（基线 §2.5/§2.12/§2.14、Output 补遗 §4）。目标模型唯一变化：引用元数据带 source_discussion_id，goal 级 Output 亦可被 Subject 引用/采纳（同一规则）。

**C8. 是否需要调整现有 API 或数据库约束？**
需要，见 §11。核心：message/execution/output 的 subject 可空化 + discussion 关联、单飞索引改造、新增 proposal/abolish/rename 端点。既有 fencing/取消/重试/审计不变式全部保持（§7.2）。

### 7.2 保持不变的 Execution 不变式（逐条核对【已实现】B-8…B-12）

| 不变式 | 目标模型下的形态 | 影响 |
|---|---|---|
| 一条用户消息 ↔ 一个 Execution；原子接受 | 不变；「消息」现在绑定 Discussion | 无 |
| 至多一条最终 team_reply；finalize 与回复同事务；先锁 GoalChat 确认 Active | 不变；回复落源 Discussion | 无 |
| fencing：claim_generation + lease 三元 + SKIP LOCKED + DB 时钟复验 + heartbeat | 不变（168 Assignment 继承父 fencing 亦不变） | 无 |
| 重试：retryable 回 queued + 退避；确定性失败终态；Manifest 只增不覆盖 | 不变 | 无 |
| 终态写入栅栏：GoalChat Completed/Cancelled 后禁止追加 | 不变（对全部 Discussion 生效） | 无 |
| 同 Subject 单飞 | **泛化为同 Discussion 单飞**：subject 级沿用现有部分唯一索引；goal 级新增对 GoalDiscussion 的等价部分唯一索引【本次新设计】 | 索引改造（§11.1） |
| 执行级取消（168 T4）/ Goal-chat 级终态批量取消 | 不变；执行级取消按 execution id 操作，与 discussion 无关 | 无 |
| OD-01=A：无执行状态 API 依赖、条件轮询、在途禁发送 | 「同 Subject 在途禁发送」→「同 Discussion 在途禁发送」【本次新设计（同一约束的容器表述）】 | 前端适配 |
| 审计：Manifest 不可变调用事实 | 不变；另按 OD-04=B 增加操作审计（前置项） | 新增后端任务 |

## 8. Subject 生命周期和权限状态机

### 8.1 状态图（【本次新设计】，实现 C-01…C-16）

```text
                     Goal 未确认（C-01/C-03）
 ┌──────────────┐  LLM 提议   ┌───────────────┐  用户接受   ┌──────────────┐
 │ （无 Subject）│ ──────────▶ │ Proposal      │ ──────────▶ │ Subject      │
 │              │             │ pending       │  创建        │ active       │
 └──────────────┘             └──────┬────────┘             └──────┬───────┘
       ▲                             │ 用户拒绝                     │
       │ 不得自动重提（拒绝记录保留）  ▼                             │ 用户废除
 Goal 确认后（C-03）：LLM 直接创建 ─────────────────────────────▶  │（唯一触发者）
 （用户创建路径同样可用）                                           ▼
  另一入口 ──────────────────────────────────────────────▶ ┌──────────────┐
                                                           │ abolished    │
  active ──（可选：手动改名）─▶ name_controlled_by_user=true│ 终态·历史保留 │
                                                           └──────────────┘
  注：不存在 Confirmed/Approved/Published 生命周期（沿用基线 §2.3）；
      旧 inactive 冻结不再使用（ODC-08）；无自动删除/自动恢复（禁止事项）。
```

### 8.2 触发者、权限与审计矩阵

| 动作 | 触发者 | 门禁 | 审计要求（OD-04=B 前置） |
|---|---|---|---|
| 提议 Subject（Proposal 创建） | LLM（仅 Goal 未确认期间） | 提议≠创建；拒绝后同提议不得自动重提 | 记录提议内容与来源消息引用 |
| 接受提议 → 创建 Subject | 用户 | 显式接受动作；保留接受记录 | 记录 accepted + 操作者 + 时间 |
| 拒绝提议 | 用户 | 记录拒绝；不创建 | 记录 rejected |
| 直接创建 Subject（Goal 确认后） | LLM（授权依据=已确认 Goal）或用户 | 无逐个接受门禁；创建即 active；创建后不跳转（C-04） | 记录 creator=LLM|user + 依据 Goal revision |
| 修改 Name（LLM） | LLM | `name_controlled_by_user=false` 时可自动维护；true 时仅用户主动要求后可改（该次修改须审计引用用户指令）【本次新设计（实现 C-07 边界）】 | 记录旧值/新值/触发来源 |
| 修改 Name（用户手动） | 用户 | 无门禁；写入即置 `name_controlled_by_user=true` | 记录所有权转移 |
| 维护 Purpose / Context | LLM（按 Discussion）；用户以自然语言纠正 | 非正式业务定义变更，不触发确认门禁（C-06/C-08 边界） | 变更摘要记录 |
| 正式业务定义变更（Domain Objects / Rules / Output） | 需用户明确确认 | 既有确认门禁不变（C-08；Output retain/adopt 既有路由） | 既有 + OD-04=B |
| 废除 Subject | **仅用户** | §8.4 守卫与影响分析提示 | 记录 abolished_by/at + 影响分析已呈现 |
| 恢复已废除 Subject | —— | Alpha 不提供（ODC-09） | —— |
| 切换 CurrentScope | 用户/系统导航 | 只读切换，不改 Subject 状态（沿用正交原则） | 不需业务审计（UI 导航事实） |

### 8.3 Name 所有权规则的边界澄清（【本次新设计】，实现 C-07；细节待 ODC-10）

1. 初始：LLM 创建的 Subject `name_controlled_by_user=false`；用户接受提议创建的是否直接置 true **待 Owner 裁决**（推荐：视为用户确认，置 true）。
2. 用户手动改名（UI 直接编辑或对话中明确指令由系统写入）：置 true，此后 LLM 不得自动改名。
3. `true` 状态下用户再次主动要求 LLM 改名：允许该次修改，**保持 true**（「用户控制」不因一次委托而消失）；每次此类修改独立审计。
4. Goal 名称是否同样适用 Name 所有权规则：收敛补充 §3.3 只写了 Subject；Goal 的 Name 规则**待 Owner 裁决**（推荐同规则适用）。

### 8.4 废除守卫与影响分析（【本次新设计】，实现 C-15/C-16）

前置守卫（推荐，待 ODC-07）：目标 Subject 存在 queued/running Execution 时，废除请求被拒并提示「先取消在途执行」（执行级取消端点已存在，【已实现】B-14）；**系统不自动取消**。
影响分析（废除确认前）：LLM 在 GoalDiscussion 中输出对其他 Subjects 的潜在影响说明（引用、依赖、共享 Output 等）；**仅提示**——不修改其他 Subject、不删除引用关系、不判定依赖失效（C-16）；用户确认废除后，影响分析文本作为 GoalDiscussion 消息与废除审计一并留痕。
废除生效：`status='abolished'`、`abolished_at/by` 落库；CurrentScope 若指向该 Subject 则回退 GoalDiscussion（用户仍在 Goal-chat 内，不触发离开检查，C-11）；SubjectDiscussion → archived（只读）；Subjects 列表移除；历史与决策依据可经「历史」入口追溯（C-15）。

### 8.5 Goal 修改的连锁处理（实现 C-09）

Goal 编辑 → 回 pending（沿用【已实现】B-16）；重新确认后：LLM 在 GoalDiscussion 中逐项输出受影响 Subjects 说明；用户对每个受影响 Subject 决定「废除 / 澄清（保持原状）」；**无任何自动修改/废除**。该流程复用 §8.4 的影响分析机制。

## 9. React 全局 Shell 与 Goal-chat 内部 UI 信息架构

### 9.1 审计域 E 结论：两个层级的边界

全局层（React 新前端，OD-03=A 权威）与 Goal-chat 内部层（收敛补充权威）是两个互不隶属的架构层级；Goal-chat 的全部内部布局都发生在 Main Area 之内。

```text
┌────────────────────────────────────────────────────────────────────────────┐
│ TopBar：Idevance / Product selector / Account                              │
├──────────┬─────────────────────────────┬──────────────────┬────────────────┤
│ Navigation│ Main Area                  │ AI Chat（全局）   │ Context Panel │
│ Overview  │  ┌───────────────────────┐ │ 持久独立入口      │ （全局）       │
│ Goal-chat │  │ Goal-chat Main Area   │ │ Scope=Product 或 │ Context       │
│ Inbox     │  │ （内部双栏，见 9.2）    │ │ 独立 Project     │ Sources       │
│ Execution │  └───────────────────────┘ │ 互斥·不可变       │ Results       │
│ Resources │  或 Inbox/Execution/       │ 不是 Goal-chat   │ Actions       │
│ Settings  │  Resources/Resources 页面  │ Discussion       │ History Drawer│
└──────────┴─────────────────────────────┴──────────────────┴────────────────┘
         ↑ 全局四区 = V1 Shell（OD-03=A，Owner 已确认）；
           Goal-chat 内部 Chat 与内部 Context Panel 只存在于 Main Area 内，
           不是第五个全局区域，也不替代全局 AI Chat / 全局 Context Panel。
```

区域职责归属表（审计域 E 要求逐区明确）：

| 区域 | 层级 | 职责 | 权威依据 | 归属 |
|---|---|---|---|---|
| Navigation | 全局 | Product 区导航（Overview/Goal-chat/Inbox/Execution/Resources/Settings） | DEV-决策-020 四区 IA + OD-03=A | 不变 |
| Main Area | 全局 | 当前 Product 页面；Goal-chat 是其中一个完整工作空间 | DEV-决策-020 + D166-RD-02（Goal-chat 独立完整工作空间，未变） | 不变 |
| AI Chat | 全局 | 持久独立 AI 对话入口；Scope=Product 或独立 Project（互斥、不可变）；**不承载 Goal-chat 会话** | OD-03=A + D166-RD-09（2026-12-27） | 不变 |
| Context Panel（全局） | 全局 | 恰好 Context/Sources/Results/Actions 四标签 + History Drawer；对应 AI Chat 当前 Scope 会话 | V1 基线 §3 + OD-03=A | 不变 |
| Goal-chat Chat（内部） | Main Area 内 | 当前 Discussion（Goal 级或 Subject 级）的对话时间线；ChatGPT 式交互（C-13） | 收敛补充 §6/§7【Owner 已确认】 | **新布局（本轮协调）** |
| Goal-chat Context Panel（内部） | Main Area 内 | 固定顺序 Goal / Subjects / 待用户处理事项；上下文视图，非第二编辑工作流 | 收敛补充 §6.1【Owner 已确认】 | **新布局（本轮协调）** |
| 原 Subject Workspace（Overview/Domain Context/Outputs） | Main Area 内 | 当前 Subject 工作认知、正式领域对象引用、Outputs | UI 规范 V1.0 §7【Owner 已确认（2026-12-22）】 | **能力必须保留；承载位置待 Owner（ODC-06）** |

### 9.2 Goal-chat Main Area 内部信息架构（【本次新设计】，实现收敛补充 §6/§8）

```text
┌──────────────────────────────────────────────────────────────────────────┐
│ Goal-chat · Product context                        [Complete] [⋯]        │
├────────────────────────────────────────────┬─────────────────────────────┤
│ 标题栏（当前 Discussion 识别）：             │ 内部 Context Panel（固定顺序）│
│  · Goal 级：「Goal 名称 · Goal Discussion」 │ 1. Goal（顶部：名称/状态/    │
│  · Subject 级：「Goal 名称 / Subject 名称」 │    简短 Purpose；未确认时    │
│  （仅识别，不做切换菜单，C-14）              │    「正在明确目标」）         │
├────────────────────────────────────────────┤ 2. Subjects（有效列表；当前  │
│                                            │    讨论对象高亮；废除项不在  │
│  Chat（当前 Discussion 时间线）              │    列表；历史经历史入口）    │
│  · 用户/团队消息按时间顺序；继承上下文折叠区 │ 3. 待用户处理事项（始终可见： │
│    （ODC-05 方案 A 时）                     │    待确认提议/正式变更确认/  │
│  · 输入框固定底部；复制/重新生成；           │    废除确认/Goal 确认…；点击 │
│    自动滚动与暂停（C-13）                    │    跳转对应 Discussion）     │
│                                            │ ── 附加区（ODC-06 待定）：   │
│                                            │  当前 Subject 详情（Overview │
│                                            │  /Domain Context/Outputs 能 │
│                                            │  力保留的承载位置）          │
├────────────────────────────────────────────┤ （分隔线可拖动/键盘/双击复位；│
│ 输入想法、问题或目标…              [Send]   │  Panel 可收起恢复，C-18）    │
└────────────────────────────────────────────┴─────────────────────────────┘
```

### 9.3 原 Subject Workspace 能力的保留方案（审计域 E 要求 4；ODC-06）

收敛补充 §6.1 固定了内部双栏与 Panel 三区顺序，但未规定 Overview / Domain Context / Outputs 三个既有能力区的去向。任务约束「不丢失原 Workspace 的必要能力」+「不得混淆 Goal-chat 内部 Context Panel 与全局 Context Panel」。两个候选：

- **方案 A（推荐）**：内部 Context Panel 的 Subjects 区每个 Subject 条目可展开「Subject 详情」抽屉/子面板，承载 Overview（摘要）与 Domain Context / Outputs 两个按需展开区；不在 Panel 固定顺序中增加第四个常驻区（保住 C-17 的固定三区顺序）；Domain Context 的「工作认知 + 正式领域对象 + 刷新比较」契约与 Outputs 的「保留/采纳分离」契约原样沿用（UI 规范 V1.0 §7 与 Output 补遗不修订其内容语义）。
- **方案 B**：Domain Context / Outputs 作为 Chat 内结构化视图 + Panel 入口（点击进入覆盖层/独立路由子页）。
两者都不新增第三个固定栏（不违反双栏确认）；差异在信息可见性与交互深度。**待 Owner 裁决**；正式决定应写入 UI 规范 V1.1（§15 Phase 0）。

### 9.4 路由、深链接与状态恢复

- React：`/goal-chat/:goalChatId(?discussion=goal|<subjectId>)` 形态的稳定深链接【本次新设计·候选，待 Owner/169 路由矩阵确认】；不改变认证与路由契约（DEV-TASK-167 Phase 1 路由表 + DEV-决策-025/026 Product/Project URL 规则不变）；discussion 参数缺失时恢复服务端记录的 CurrentScope。
- 切换 Discussion 是 Goal-chat 内部状态变化：**不触发路由级离开/脏检查**（C-11；Vue 的 `dirty-guard.ts` 与 React 对应机制须把 Goal-chat 内部切换列为豁免路径——现有 Goal-chat 生命周期 Complete/Cancel 确认保留）。
- 状态托管：169 Architecture V0.2 的「GoalChat-keyed runtime host + 原子快照切换」模式沿用，快照键从 per-Subject 扩展为 per-Discussion【本次新设计·候选】。
- 移动端：本轮不设计（C-19）；React 线框文档中既有响应式降级章节待 V1.1 修订时按「本轮不验收移动端」对齐。

### 9.5 Vue 前端（现生产）的处置边界

Vue Goal-chat 工作台当前实现旧模型（§3.3）。本文不给 Vue 实现派发任何修改。Vue 线的协调策略（冻结/渐进适配）**待 Owner 裁决**（ODC-11）：推荐「冻结新功能、仅修关键缺陷」，React 成为新交互模型的目标实现线（与 OD-03=A 的迁移方向一致）；Vue Goal-chat 双区域在迁移完成前继续服务存量用户，不受本轮协调影响。

## 10. 完整用户交互流程

### 10.1 主流程（编号供验收引用；全部为【本次新设计】对 Owner 约束的编排）

- **F1 新建 Goal-chat**：用户从 Overview/Goal-chat 入口创建 → 进入 GoalDiscussion；右侧 Goal 区显示「正在明确目标」、Subjects 空态（收敛补充 §3.1）。后台只创建 GoalChat + GoalDiscussion（**不再创建 Root Subject**——与【已实现】B-1 行为相反，见 §13 R-3）。
- **F2 Goal 逐步确认**：自然语言讨论（条件轮询，OD-01=A）→ LLM 提出 Goal 结构化提议 → 用户明确确认 → Goal confirmed；确认动作记录审计（OD-04=B 前置）。
- **F3 Goal 确认前创建 Subject**：LLM 识别潜在 Subject → Proposal（pending）出现在 Panel「待处理事项」→ 用户接受 → 创建 Subject（不跳转，留在 GoalDiscussion）；拒绝 → 记录保留，不重提。
- **F4 Goal 确认后创建 Subject**：LLM 依据讨论直接创建（审计 creator=LLM + 依据 Goal revision）→ 用户留在当前 Discussion → Panel Subjects 列表出现新 Subject；**不再弹出「是否切换」对话框**（与 UI 规范 V1.0 §5.4/AC-UI-06 冲突，见 §13 R-5 与 ODC 不另列——该冲突由收敛补充 C-04 直接裁决：不自动跳转 + C-14 切换经 Panel；旧规范条文待修订）。
- **F5 切换 Discussion**：用户点击 Panel Subjects 条目（或 Goal 区返回 GoalDiscussion）→ Chat 时间线、输入上下文、标题栏、Panel 高亮原子同步（沿用集成验收补遗 §2.1「统一更新」原则，容器改为 Discussion）；其他 Discussion 历史保留；无离开检查。
- **F6 Subject 内工作**：Purpose/Context 由 LLM 维护；用户自然语言纠正；Name 手动改名 → 用户控制生效（LLM 停止自动改名）；正式业务定义变更走既有确认流程。
- **F7 废除 Subject**：用户发起 → 守卫检查（在途执行 → 提示先取消）→ LLM 输出影响分析（仅提示）→ 用户确认 → abolished + Panel 移除 + Discussion archived + 审计留痕；CurrentScope 回退 GoalDiscussion。
- **F8 待处理事项处理**：Panel 待处理区点击条目 → 跳转其所属 Discussion 处理（提议接受/变更确认/废除确认/Goal 修改影响处理）。

### 10.2 时序图：F4 + F5（创建后不跳转 → Panel 切换）

```text
用户            React前端            ai-pm 后端              Worker
 │ 创建 Subject 触发 │                     │                     │
 │（对话消息发出）   │──POST /messages──▶ │ 绑定 D_G；Execution  │
 │                 │                     │ （源=GoalDiscussion）│
 │                 │                     │────────claim────────▶│
 │                 │◀─201 (msg in D_G)──│                      │ LLM 编排
 │                 │◀─(2.5s 轮询) 读 D_G 消息                   │
 │                 │                     │                     │ create_subject
 │                 │                     │◀─(同事务) 追加 team_reply 到 D_G
 │                 │                     │   + subject 落库（审计 creator=LLM）
 │ 停留在 Goal 级   │◀─轮询得 g4/team_reply+subjects 列表更新     │
 │ 点击 Panel 中 S1 │──GET D_S1 元数据/消息▶│ 校验 scope 归属；     │
 │                 │◀─D_S1 消息集(空)+继承引用──│                  │
 │ Chat/标题/Panel  │  原子切换到 Subject 视图                    │
 │ 发消息           │──POST /messages(scope=S1)▶│ 绑定 D_S1；     │
 │                 │                     │ Execution 源=D_S1 ──▶│
```

### 10.3 与全局区域的交互边界

- 全局 AI Chat 与 Goal-chat：两个入口互不承载对方会话（C-20）；从全局 AI Chat 不能进入或展示 Goal-chat Discussion；反向亦然。
- 全局 Context Panel 只反映 AI Chat 会话的 Context/Sources/Results/Actions；Goal-chat 的 Goal/Subjects/待处理事项只出现在内部 Panel。
- Harness Inbox / Execution 页与 Goal-chat 的关系不变（来源链接、Human Attention 聚合等遵循既有 IA）。

## 11. 后端持久化和 API 影响分析

### 11.1 Schema 影响清单（【本次新设计】；全部需独立 Migration + Owner 批准后实施）

| 对象 | 变更 | 内容 | 兼容性处理 |
|---|---|---|---|
| `goal_chat.discussion`（新表） | 新增 | `id, tenant_id, goal_chat_id, kind('goal_level'|'subject'), subject_id (nullable, UNIQUE per gc), inherited_from_discussion_id, inherited_boundary_sequence, status('active'|'archived'), created_at`；`uq_discussion_one_goal_level_per_gc`（partial unique WHERE kind='goal_level'）；FK (tenant, goal_chat) | 新表，无存量影响 |
| `goal_chat.subject` | 演化 | `title→name`（保留列名或改名，迁移决定）、`description→purpose`、新增 `context`、`name_controlled_by_user bool default false`、`origin('normal'|'legacy_root')`、`abolished_at/by`、status CHECK 增 `'abolished'`（`inactive` 冻结） | 存量 Root 行标 `origin='legacy_root'`；存量数据零删除 |
| `goal_chat.subject_proposal`（新表） | 新增 | `id, tenant_id, goal_chat_id, name/purpose/context 草稿, status('pending'|'accepted'|'rejected'), source_message_ref, proposed_by, decided_at/by` | 新表 |
| `goal_chat.message` | 演化 | 新增 `discussion_id NOT NULL`（FK）；`subject_id` 改 nullable（CHECK：goal 级消息 subject_id NULL 且 discussion.kind='goal_level'）；`conversation_id` 迁移期保留只读 | 迁移脚本按 §11.3 填充 discussion_id |
| `goal_chat.execution` | 演化 | 新增 `source_discussion_id NOT NULL`（FK）；`source_subject_id` 改 nullable（CHECK 与 discussion kind 联动） | 存量行回填 = 源 subject 的 discussion |
| `goal_chat.output` | 演化 | 新增 `source_discussion_id`；`source_subject_id` 改 nullable（goal 级 Output） | 存量行回填 |
| `goal_chat.output_source` | 不变 | provenance 引用天然覆盖（message 引用带 discussion 上下文） | 无 |
| 单飞索引 | 改造 | 现有 `uq_execution_one_active_per_subject` 保留（subject 级）；新增 `uq_execution_one_active_per_goal_discussion`（partial unique WHERE discussion kind='goal_level' AND status IN ('queued','running')） | 无存量冲突（goal 级执行是新事物） |
| `goal_chat.goal_chat` | 演化 | `current_subject_id` 语义扩展：迁移期保留列（legacy root 可空指向），新增 `current_scope_kind` + `current_discussion_id`（目标态权威字段） | 双写过渡或一次切换，§11.3 |

### 11.2 API 影响清单（目标态；全部为【本次新设计·候选】，协议登记与实现另行授权）

| 类别 | 端点（形态示意） | 说明 |
|---|---|---|
| 新增 | `GET /goal-chats/{id}/discussions`、`GET .../discussions/{did}/messages` | Discussion 列表与按 Discussion 消息分页（sequence 游标）；subject 级 discussions 附继承引用元数据 |
| 新增 | `POST .../subjects`（plain create：goal 级直接创建 / 提议接受后的创建） | 现状只有 fork 语义的 `POST /subjects`（B-14/169 契约 V0.2 已核实无泛化 create）；新模型必须有 plain create + 创建来源（llm_direct|proposal_accept|user） |
| 新增 | `POST .../subject-proposals/{pid}/accept`、`/reject` | 提议接受/拒绝（接受内部执行 plain create） |
| 新增 | `PATCH .../subjects/{sid}/name`（或 `RENAME`） | 改名 + `name_controlled_by_user` 语义（用户/LLM 两入口分别授权） |
| 新增 | `POST .../subjects/{sid}/abolish` | 废除（守卫：无在途执行；用户 only） |
| 新增 | `GET .../pending-items` | Panel 待处理事项读面（提议/待确认变更/废除确认等聚合；数据来源为各既有域对象的状态投影，不新建业务状态） |
| 语义变化 | `POST /messages` | 请求携带 scope（goal 或 subject）或由服务端按 CurrentScope 解析；stale 拒绝；幂等键沿用 |
| 语义变化 | `POST .../subjects`（fork 派生） | 请求改为 `{parent_subject_id, anchor_message_id}`；服务端换算 fork_anchor；保留兄弟隔离语义 |
| 语义变化 | `GET .../subjects/{sid}/messages` | 过渡期保留（内部转发到该 subject 的 discussion 读面），目标态由 discussion 端点替代 |
| 保留不变 | goals CRUD/confirm、outputs CRUD/retain、workspace、cognition、domain-objects、handoffs、executions 读/assignments/cancel/collaboration-mode（168 T4）、complete/cancel | 归属语义内部调整（见 §7），wire 形态尽量不变；Output 读面增加来源 discussion 字段 |
| 前置缺口 | 操作审计（OD-04=B） | 全部新写端点上线前必须有审计模型 + 可查询证据（独立后端任务） |
| 协议 | Goal-chat 路由族登记 IVP-AI-PM-HTTP-001 的状态需在实现前重新核验登记内容覆盖新端点 | 168 T6 已登记（登记态以 dev-ai-om protocol/ 现状为准，实现前复核） |

### 11.3 数据迁移策略（候选 M1–M3；ODC-02/ODC-03）

- **M1（推荐）——一次性映射迁移**：新 migration 中按 §5.3 A7 映射创建 discussion 行并回填 message/execution/output 的 discussion 关联；Root Subject 行标 legacy；`current_subject_id` 指向 Root 的存量 GoalChat 切到 GoalDiscussion。优点：一步到位、resolver 单轨。风险：迁移脚本复杂度；需要逐 GoalChat 校验（每聚合恰一 GoalDiscussion、每 subject 恰一 discussion、fork 边界换算正确）。
- **M2——双轨过渡**：保留 MainConversation 写路径，新 GoalChat 才走 Discussion 模型；旧 GoalChat 经视图适配。优点：风险分散；缺点：双 resolver 长期共存，违背「不得仅做假分离」的精神与单一实现共用原则，验收面翻倍。不推荐。
- **M3——延迟迁移（只对新 GoalChat 生效）**：存量 Goal-chat 冻结在旧模型只读。优点：零迁移风险；缺点：两套行为长期并存，切换 Discussion/废除等新能力对存量不可用。仅在 Owner 明确接受存量不可用时选择。
- 迁移前置校验（无论 M1/M3）：`uq_subject_single_root` 全量唯一性核对；fork_message 均在 parent 当时可见集（沿用既有校验的存量核验）；无孤儿 subject；`main_conversation` 与 message 计数一致。

## 12. DEV-TASK-168 / DEV-TASK-169 兼容性分析

### 12.1 DEV-TASK-168（多 LLM 成员协作；设计 Owner 验收 DEV-决策-030；实现已合入 master `05cbe10f`）

| 分类 | 逐项 |
|---|---|
| **可直接复用（不受影响）** | collaboration_mode 开关与单飞；team_member 目录与 member_assignment DAG（fencing 继承父 Execution、锁序 GoalChat→Execution→Assignment）；三段编排 plan→members(≤4)→synthesis；usage/deadline/尝试与调用预算；失败隔离（optional 成员 skipped 传播 + synthesis 照常）；execution 读端点/参与视图/执行级取消/协作模式切换四路由；「成员结果永不进 MainConversation、成员无 Goal/Subject/Output 写权限」的边界——成员层工作在 Execution 之内，与 Discussion 身份正交 |
| **需要扩展（非破坏）** | Execution 的上下文来源 `context_spec IN ('history','history+upstream')` 需重述为 Discussion 语义：`history` = 源 Discussion 的 Visible(D)（含继承前缀）；`history+upstream` = 同上 + 计划段上游成员结果（不变）；member_assignment 的锚点是 execution（不直接引用 message/subject），新增 `source_discussion_id` 后 wire 无变化 |
| **与新产品要求冲突（需协调）** | 无结构性冲突。需 Owner 确认两点：(1) member_team 模式是否允许在 Goal 级 Discussion 上开启（当前实现假定 Subject 语境；Goal 级执行是新事物，见 ODC-12）；(2) 「同 Subject 在途禁发送」（OD-01=A）在目标模型中表述为「同 Discussion 在途禁发送」——语义泛化而非冲突 |
| **不应修改** | 已合入 master 的 168 实现语义（claim/lease/finalize/assignment 状态机/预算/取消）不得因 UI 改版被重写；DEV-决策-030 的范围边界；168 评审链的结论记录 |
| **需独立决策** | ODC-12（Goal 级 × member_team）；执行级取消在 goal 级执行上的守卫复用（实现层自然继承，无新决策） |

### 12.2 DEV-TASK-169（React 架构整改；In Review；候选 V0.2 已交付，独立复核未完成）

| 分类 | 逐项 |
|---|---|
| **可直接复用** | OD-01…OD-04 裁决边界（REST-first 轮询、Bearer 方向、V1 Shell、审计前置）；分层架构与依赖方向；Goal-chat Structured Response Contract V0.2 的 `metadata.goal_chat_envelope` 契约分离与不可信输入校验规则（envelope 结构与新模型正交）；路由不变式（Product= :productId、Project= ?project_id、无隐藏全局上下文）；i18n/theme 方案；遥测边界；Legacy 八类 Envelope 隔离 |
| **需要扩展（候选修订）** | Runtime host 快照键 per-Subject → per-Discussion；TanStack Query 缓存键增加 discussion scope；路由矩阵增加 discussion 深链接；AI Interaction Runtime 增加 CurrentScope 状态与原子切换；Goal-chat 契约文档（169）需增补：plain create subject、proposal accept/reject、rename、abolish、pending-items、discussions 读面等端点事实（当前契约 V0.2 §5 明确记录「无泛化 Subject-create 路由」——该缺口由本文 §11.2 的新端点闭合，属后端依赖登记而非 169 的修改义务） |
| **与新产品要求冲突** | 169 候选与 166 V0.2 的 Goal-chat 章节按旧模型编写（Root Subject 确认流转、fork 锚点 UI、创建后询问切换、Conversation+Workspace 双区域）：在 Owner 批准本文协调方向后，这些章节须随 UI 规范 V1.1 一并修订并重新独立评审——这是文档修订义务，不是 169 已交付裁决（OD-01…04）的冲突 |
| **不应修改** | OD-03=A 的 Shell 裁决与 D166-RD-09 的 AI Chat Scope 规则；OD-04=B 的审计前置；169 已交付候选的评审基线（blob/commit 锚定纪律——修订必须重钉版本并重评相关范围）；PR #7 的实现分支（本文不触碰） |
| **需独立决策** | React Goal-chat URL 形态（§9.4 候选）；React 侧实现切片的派发（另行授权） |

### 12.3 与其他在途线的边界核对

- **DEV-TASK-166**：V0.2 交互模型/线框的 Goal-chat 章节（§3/§4/§5）与新模型冲突（§13）；Shell 与 AI Chat Scope 章节不受影响。修订时机：Owner 批准本协调后。
- **DEV-TASK-167**：Phase 1 App Shell（Draft PR #7）不受影响（Goal-chat 页为初始占位）；后续 Goal-chat 实现切片须按本文协调结果 + V1.1 规范重新设计。
- **HCI-01 集成验收补遗（OWNER-DIRECTED）**：其 §2.1「每次切换统一更新…不得仅前端路由切换」在目标模型下原样适用（容器 = Discussion）；其 §2.2「所有消息仍属于同一个 MainConversation」表述须随修订更新——该补遗自述「与现有基线无语义冲突」，本文的协调修订使其两处条文需要同步版本化。
- **统一 Domain-Object 集合成员契约（DRAFT）**：其不变量「Subject 切换不改变已解析对象集合」在 Discussion 模型下仍成立（切换 Discussion = 切换 Subject 或回到 Goal 级；activation 关系仍按 Subject 记录）；M-01…M-09 未决事项不受本文影响。

## 13. 新旧设计差异矩阵

「旧权威」= 2026-12-22 前后成立的既有规范；「新确认」= 收敛补充 V0.1（Owner 2026-12-27）及相关裁决。影响面缩写：BE=ai-pm 后端、Vue=ai-pm-frontend、React=Idevance/frontend/166/167/169、Spec=dev-ai-om 规范文档。

| # | 主题 | 旧权威（出处） | 新确认（出处） | 差异性质 | 影响面 |
|---|---|---|---|---|---|
| R-1 | Discussion 模型 | 多 Subject 共用唯一 MainConversation；可见性按 subject lineage + ForkMessageId（UI V1.0 §5.1/§6.2；基线 §1；领域模型 §4.1；已实现 B-2…B-6） | Goal 级与每个 Subject 级 Discussion 独立上下文与历史（收敛补充 §5，C-10） | **结构性**：消息容器与可见性根基重造 | BE（schema/resolver）、Spec（四份契约修订）、React/Vue |
| R-2 | Goal 级讨论宿主 | Root Subject 兼任 Goal 主讨论；Goal Header 返回 Root（UI V1.0 §4） | Goal 级独立 Discussion，与 Subject 无关（C-01/C-10） | **结构性** | BE、Spec、React、Vue |
| R-3 | Root Subject 自动创建 | 讨论开始时系统自动建立（UI V1.0 §5.2；基线 §2.3；已实现 B-1） | 新建 Goal-chat 不再创建任何 Subject；首个 Subject 经提议/直接创建（C-01/C-03/C-05） | **行为反转** | BE（create_goal_chat）、Spec（AC-01 等）、React |
| R-4 | Subject 创建门禁 | 每个新 Subject 必须 LLM 提议 + 用户确认；LLM 不得自动创建（UI V1.0 §5.3/§11-11；GCH-16/19） | Goal 确认后 LLM 可直接创建；确认前提议门禁保留；审计语义更新（C-03） | **门禁收敛（分段）** | BE（proposal/create/audit）、Spec、React、Vue |
| R-5 | 创建后是否询问切换 | 创建成功必须询问是否切换（UI V1.0 §5.4，AC-UI-06；169 契约 V0.2 §5 沿用） | 创建后用户留在当前 Discussion，不跳转（C-04） | **条文废止**（询问框移除；切换仅经 Panel） | Spec（V1.1 修订）、React、Vue |
| R-6 | 桌面布局 | Conversation + Subject Workspace 双区域（UI V1.0 §2；基线 §2.6；DDD-05） | Goal-chat 内 Chat + Context Panel 双栏，Panel 固定三区（收敛补充 §6，C-17） | **布局重构**（Workspace 能力保留方式待 ODC-06） | Spec、React、Vue |
| R-7 | Workspace 三 Tab 去向 | Overview/Domain Context/Outputs 为固定 Tab（UI V1.0 §7） | 收敛补充未规定承载位置；能力不得丢失（本任务约束） | **未定义→待裁决**（ODC-06） | Spec、React、Vue |
| R-8 | 标题栏 | Goal Header + 返回 Root 语义（UI V1.0 §4） | Goal 级/Subject 级层级标题，仅识别不导航（C-14） | **重定义** | Spec、React、Vue |
| R-9 | Subject 字段 | Title/Description/Status(active|inactive)（基线 §2.3；已实现 0076） | Name/Purpose/Context + Name 用户所有权 + 废除（C-05/C-07/C-15） | **字段与语义扩展** | BE、Spec、React、Vue |
| R-10 | 废除 | 无此概念（inactive 无用户路径，已实现 B-15） | 用户废除 + 历史保留 + 影响分析仅提示（C-15/C-16） | **新增能力** | BE、Spec、React、Vue |
| R-11 | 提议记录 | subject_suggestions 仅存在于 team_reply metadata，不落独立对象（已实现 B-15） | 提议来源、接受/拒绝记录保留（收敛补充 §4.1） | **持久化新增**（形态待 ODC 佐证） | BE、Spec |
| R-12 | 单飞约束 | 同 Subject 唯一在途执行（已实现 B-9） | 同 Discussion 唯一在途执行（含 goal 级）【本次新设计】 | **约束泛化** | BE、React/Vue（发送禁用判定） |
| R-13 | 消息归属不变式 | Message 绑定 MainConversationId + SubjectId 不可变（领域模型 §5.2） | Message 绑定 DiscussionId 不可变；subject 可空【本次新设计】 | **等价替换（容器更换）** | BE、Spec |
| R-14 | Fork 派生 | ParentSubjectId+ForkMessageId lineage 继承（基线 §2.3/可见性契约 §4） | 保留派生（待 ODC-04）；继承边界引用化【本次新设计】 | **机制适配**（语义保持） | BE、Spec、React、Vue |
| R-15 | Execution 绑定 | 绑定 MainConversation+SourceSubject+源消息（已实现 B-8；执行模型 §2.2） | 增绑 SourceDiscussion；subject 绑定按级别可空【本次新设计】 | **扩展** | BE、Spec |
| R-16 | 移动端 | 全局基线含响应式意图（V1 基线 §2） | 本轮不考虑移动端（C-19） | **范围排除**（不动全局基线） | Spec、React |
| R-17 | AI Chat/全局 Panel | V1 四区 Shell（含持久 AI Chat）曾与 166 V0.2 冲突 | OD-03=A + D166-RD-09 已裁决：保留 V1 四区；AI Chat ≠ Goal-chat Discussion | **已裁决（无遗留冲突）** | React |
| R-18 | 在途执行展示 | 无跨 Subject 展示规定；执行只在其源 Subject 消息面出现 | 在途执行摘要进 Panel 待处理区、可跳转【本次新设计】 | **新增展示**（受 OD-01=A 约束不伪造状态） | React、Vue、Spec |

## 14. 未解决问题和需要 Owner 决策的事项

每项含背景/影响/备选/推荐；**推荐不自动生效**。批准载体建议：逐项裁决记录（可沿用 Owner Decision Record 形态）+ 随后的规范修订包（§15 Phase 0）。

| # | 决策项 | 背景 | 影响 | 备选 | 推荐 |
|---|---|---|---|---|---|
| ODC-01 | **Schema 策略：一等 Discussion 实体 vs 复用 Root Subject 作 Goal 级锚点** | 本文 §5/§6 按一等实体设计；备选是把 Root Subject 行改造为 Goal 级锚点（迁移小、改动小，但 Subject 语义被伪实体污染，废除/列表/生命周期都要特判） | BE 全部 schema/API/resolver；React/Vue | A 一等 Discussion 实体；B Root 复用锚点 | **A**（语义干净、符合 C-10/C-12；B 仅在 Owner 要求最小改动时考虑） |
| ODC-02 | **存量 Root Subject 处置** | 【已实现】存量 Goal-chat 均有 Root（B-1/B-3）；禁止删除 | 迁移脚本、Subjects 列表、历史入口 | A 标记 `legacy_root` 并从有效列表排除（消息迁 GoalDiscussion）；B 保留为可见「历史主题」条目 | **A**（历史仍可经 GoalDiscussion 与历史入口追溯，语义最贴近新模型） |
| ODC-03 | **迁移策略** | §11.3 M1–M3 | 存量数据可用性、实施风险 | M1 一次性映射；M2 双轨；M3 只对新 GoalChat 生效 | **M1**（单一 resolver、避免长期双轨；配逐聚合校验脚本） |
| ODC-04 | **是否保留 Subject→Subject 派生** | 派生是基线 §2.3/UI §16 的方案探索语义，收敛补充未废止也未提及 | 派生 UI、fork_anchor 机制、兄弟隔离验收 | A 保留（机制适配）；B 本轮冻结派生（新模型只做 Goal→Subject 创建，派生后续专项） | **A**（保留语义与既有验收资产；若 Owner 想缩小 Alpha 面可选 B 并登记后续任务） |
| ODC-05 | **新 Subject 是否继承 Goal 级历史** | §6.1 B3：LLM 首轮上下文连贯性 vs 彻底独立 | LLM 上下文组装、UI 继承区块、验收 | A 创建点继承边界引用（推荐）；B 不继承（仅结构化字段+显式引用） | **A**（不复制正文、边界不可变，兼得连贯与隔离） |
| ODC-06 | **Workspace 三 Tab 承载位置** | §9.3：收敛补充固定了 Panel 三区但未规定 Overview/Domain Context/Outputs 去向；能力不得丢失 | 内部 Panel 信息架构、React/Vue 实现、UI V1.1 | A Subjects 条目展开抽屉/子面板（推荐）；B Chat 结构化视图 + 覆盖层 | **A**（保住 C-17 固定三区 + 全部既有能力） |
| ODC-07 | **废除与在途执行的守卫** | §8.4：废除时若有 queued/running 执行 | 数据一致性（finalize 需要落回 archived discussion？——守卫可避免该场景）、用户体验 | A 阻断并提示先取消（推荐）；B 允许废除并自动取消在途执行（需用户新确认自动取消规则，涉及禁止事项边界） | **A**（无自动副作用，符合禁止事项） |
| ODC-08 | **Subject 状态值：新增 abolished vs 复用 inactive** | 已实现 status CHECK 含 inactive（无代码路径）；废除语义需要终态标记 | Schema、迁移、历史兼容 | A 新增 `'abolished'` 终态，inactive 冻结（推荐）；B 复用 inactive + abolished 标志列 | **A**（终态语义显式，历史行不受影响） |
| ODC-09 | **是否提供废除恢复** | 任务要求覆盖「恢复是否允许」；收敛补充未提；禁止自动恢复 | 状态机、审计、UI | A Alpha 不提供恢复（推荐，需恢复时由用户创建新 Subject 并引用旧成果）；B 提供用户手动恢复 | **A**（保持终态简单；引用机制足以复用历史） |
| ODC-10 | **Name 所有权细节** | §8.3：提议接受创建是否置用户控制；Goal 名称是否同规则 | 生命周期矩阵、审计、UI 提示 | ① 提议接受创建→置 true？② Goal Name 同规则？ | ① 置 true（用户已显式认可该名）；② Goal 同规则适用 |
| ODC-11 | **Vue 生产端协调策略** | Vue 工作台为旧模型；React 是迁移目标（OD-03=A） | 双端一致性与工作量 | A Vue 冻结 Goal-chat 新功能、只修关键缺陷（推荐）；B Vue 同步实现新交互 | **A**（避免双线重复实现同一重构；迁移门禁不变） |
| ODC-12 | **member_team 是否允许 Goal 级 Discussion 开启** | 168 实现假定 Subject 语境；goal 级执行是新事物（§12.1） | collaboration_mode 域校验、编排上下文 | A 允许（沿用同一编排，源 Discussion=Goal 级，推荐）；B 限 Subject 级 | **A**（Goal 级讨论同样可能需要多专业协作；实现改动小） |

**另两项非 ODC 的必须后续动作**（Owner 批准方向后仍须独立授权）：
1. OD-04=B 的审计后端任务立项（Goal-chat 操作审计模型、归属、保留与查询面）——本协调新增的 proposal/abolish/rename/create 审计要求并入该任务范围。
2. UI 交互规范 V1.0 → V1.1 及基线/四契约修订包的编制与独立评审（§15 Phase 0）。

## 15. 分阶段实施建议（全部需 Owner 逐阶段授权；本文不授权实现）

```text
Phase 0  规范修订包（设计/治理，无代码）
  ├─ Owner 裁决 ODC-01…12
  ├─ UI 交互规范 V1.0 → V1.1（Discussion 模型、双栏布局、创建门禁、废除、标题栏、
  │   Workspace 承载、移动端排除表述）；收敛补充保留为决定记录
  ├─ 设计基线/独立领域模型/可见性契约/执行模型 → 对应 V0.2 修订（容器替换、不变量更新）
  ├─ 差异矩阵 R-1…R-18 逐行核对修订后无残留冲突
  └─ OD-04=B 审计后端任务立项（范围含本协调新增审计点）
Phase 1  后端目标模型（ai-pm；独立实现授权）
  ├─ Migration：discussion 表 + message/execution/output 关联 + subject 演化
  │   + proposal 表 + 单飞索引（§11.1；策略=ODC-03）
  ├─ resolver 重写（Discussion 版，单一实现共用）+ fork→anchor 校验
  ├─ 新 API：plain create / proposals / rename / abolish / discussions / pending-items
  │   （§11.2；全部先过审计前置与协议登记复核）
  ├─ 存量迁移脚本 + 逐聚合校验（§11.3）+ fencing/终态栅栏回归
  └─ 集成测试：§6.5 防泄漏清单 + 三个消息历史示例行为 + 既有 82+ 套件回归
Phase 2  React 前端（Idevance/frontend；独立实现授权，接续 167 线）
  ├─ Goal-chat 双栏工作区（§9.2）+ Discussion 切换/深链接（§9.4）
  ├─ 提议/废除/改名/待处理事项交互（F3/F6/F7/F8）+ 在途执行 Panel 摘要（OD-01=A 约束）
  └─ 169 候选按协调结果修订后完成独立复核；协议消费注册
Phase 3  Vue 线处置（按 ODC-11）
Phase 4  Alpha 门禁
  ├─ 审计能力可查询证据（OD-04=B）核验
  ├─ worker 启用核验（OD-01=A 上线前置）
  └─ §16 验收标准全量通过 + 独立评审
```

## 16. 验收标准

### 16.1 设计完整性（本文自身）

- [x] Goal / Root Subject / Subject / Discussion 的身份与关系无歧义（§5，A1–A7 逐题作答）。
- [x] 消息归属、历史继承、可见性边界明确且服务端保证（§6.2–§6.5，三个历史示例 §6.6）。
- [x] Execution / Output 归属明确，fencing/取消/重试/审计不变式逐条保持（§7）。
- [x] Subject 创建、命名保护、废除规则完整，附触发者/权限/审计矩阵（§8）。
- [x] React 全局 Shell 与 Goal-chat 内部布局边界明确，无第五全局区、无两套 Panel/Chat 混淆（§9）。
- [x] 168/169 兼容性逐项核对（§12）；新旧差异矩阵（§13）；Owner 决策清单（§14）。

### 16.2 兼容性验收（后续实现阶段）

- [ ] 旧 MainConversation / ForkMessageId 语义按 §6.7/ODC-02/03 的方案完成迁移并经逐聚合校验；存量历史、Output、执行记录零丢失（迁移前后计数与抽查比对）。
- [ ] 168 成员协作全量回归绿（fencing/预算/取消/参与视图不受 Discussion 改造影响）；ODC-12 结论落地。
- [ ] 169 Shell 契约（OD-03=A、D166-RD-09）零破坏；Goal-chat 契约 V0.3 修订完成独立复核。
- [ ] 迁移风险项（§11.3）全部有检查脚本与回滚/中止预案。

### 16.3 行为验收（映射收敛补充 §11 十五场景 + 本文新增）

- [ ] 收敛补充 §11 场景 1–15 逐条通过（新建即 Goal 级 Discussion、未确认态展示、提议接受/拒绝、直接创建不跳转、Panel 切换同步、历史保留、Name 用户控制、Goal 修改影响说明、废除与追溯、影响分析不自动修改、分隔线/收起行为、按需结构化、标题栏层级、滚动暂停、移动端不验收）。
- [ ] §6.5 防泄漏清单全部通过（跨 Discussion 无泄漏，含 Worker 上下文面）。
- [ ] §6.6 三个示例的端到端行为与数据归属验证（API + 数据库证据，沿用集成验收补遗 §2.5 证据纪律：不接受仅 UI 跳转证明）。
- [ ] 执行归属：切换后回复落源 Discussion、单飞按 Discussion、终态栅栏保留（§7.2 表逐行）。
- [ ] 前端不伪造：审计徽章仅在有服务端证据时显示（OD-04=B）；在途执行不显示进度/成功（OD-01=A）。

### 16.4 Owner 决策边界复核

- [ ] ODC-01…ODC-12 全部获得 Owner 明确裁决并记录；推荐方案未在裁决前实施。
- [ ] 规范修订（V1.1/V0.2 族）在裁决后按 Phase 0 编制并独立评审，未被静默覆盖。
- [ ] 本文及其后续修订均不构成实现授权；实现派发、合并、部署另行授权。

## 17. 完成状态自评

- 六个审计域（A–F）全部基于代码与文档证据完成；证据锚点见 §2–§3 与正文行号引用。
- 已核实的未决状态差异已如实报告（§3.5：168 已合入 master 而 dev-ai-om 登记滞后；169 任务文件内部状态记载不一致；168 设计文档文头滞后）。
- 证据缺口（不阻断设计协调，已显式列出的）：origin/master 上 168 合并后的 `orchestration.rs`/`execution.rs` 未做逐行重审（其行为经 168 修复轮 3 闭环复核 PASS 报告 @ `7f55136f` 覆盖，该报告逐文件实读并亲跑 15+6 测试）；ai-pm-frontend origin 领先 2 提交的 3 个 goalchat 视图文件改动仅做结构抽查（Button/表单控件迁移，工作台布局未变）。
- 结论：**满足提交 Owner 评审的条件**；实现与否、以及 ODC-01…12 的裁决，均待 Owner。
