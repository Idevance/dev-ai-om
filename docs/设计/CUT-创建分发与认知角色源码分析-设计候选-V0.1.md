# CUT 创建/分发与认知角色源码分析 — 设计候选 V0.1（DEV-TASK-181 WP-A）

- 状态：**Draft 设计候选**——待独立评审 + Owner 批准；不构成实现授权（WP-B / WP-C 未授权）
- 任务：DEV-TASK-181 WP-A（Issue [#74](https://github.com/Idevance/dev-ai-om/issues/74)）
- 日期：`2026-12-28`
- 目标仓库：`Idevance/ai-pm`
- 实读基线：`Idevance/ai-pm` `origin/master@a47db0d5`（`05cbe10f..a47db0d5` 仅 PR #88 两文件 `team_llm_catalog` 变化，不涉 CUT/迁移/角色种子）；`Idevance/congition` `main@f8b748b2f7d07122db90796da9021b016a9e2cf8`；`Idevance/dev-ai-om` `main@e48f5358`（起草时）
- 配套：`protocol/CUT-PROTOCOL-BASELINE-V1.md`（`IVP-AI-PM-COGNITION-CUT-001`，Proposed）；`protocol/IVP-AI-PM-PC-CUT-001.md`（Approved 0.1.1）；`protocol/IVP-AI-PM-PROJC-CUT-001.md`（Approved 0.1.0）；`protocol/IVP-AI-PM-KB-CUT-001.md`（Draft 0.1.0，DEV-TASK-180 WP-A）；`docs/设计/CUT-客户端SDK-设计说明-V0.1.md`（DEV-TASK-180 WP-A）
- 姊妹任务：DEV-TASK-180（Issue [#73](https://github.com/Idevance/dev-ai-om/issues/73)）

> 本文覆盖 DEV-TASK-181 WP-A 的三项：CUT 领域对象与生命周期设计；「AI 团队认知角色 + 源码分析 → CUT 草案」设计；边界设计。文中标 **提案 / TBD** 的内容均为设计候选，需独立评审与 Owner 批准。本文不修改 CUT 基线或已批准协议语义；涉及 payload 内容模型的部分按跨边界修订提案（AMP-1）提交候选文本（§4），不经本记录自行生效。

## 1. 现状约束（2026-12-27/28 实读）

| 事实 | 位置 / 证据 |
|---|---|
| ai-pm 无任何 CUT 代码：migrations 无 CUT 表；无 CUT 领域对象/创建/确认/冻结/分发/回调接收/Task 请求接收实现；无 cognition SDK client | DEV-TASK-181 登记核查；`ai-pm@a47db0d5` migrations 至 `0083`（无 CUT 相关迁移） |
| Goal-chat handoff 的 `cut_id` 恒 null；Candidate Intake receiver 不在 Alpha | `crates/pm-application/src/goal_chat/lifecycle.rs:11`；`apps/pm-api/tests/pm_goal_chat_s45.rs:380`；`migrations/0076_goal_chat.sql:24,390` |
| AI 团队 13 角色目录（含 `product_cognition` / `project_cognition` / `knowledge_manager`）已记录；种子只有 5 个 role_key | `crates/pm-domain/src/ai_role.rs:59-65`（`project_manager` / `requirement_analyst` / `architect` / `developer` / `tester`）；角色目录 `docs/project-ai-team-v2/ai-pm-project-ai-team-v1-review-draft-01-boundary-positioning-organization.md:187-205`（§3.2 表） |
| `ai.ai_role_template` 表结构：`role_key`（unique）、`name`、`category`（8 枚举：management/product/knowledge/architecture/design/engineering/quality/governance）、`is_system`、`default_definition jsonb` | `migrations/0001_baseline.sql:644-655` |
| 旧「读仓库快照 → 生成 KB digest / PC / ProjC 提案」链已退役：提交 `194f2b4` + 迁移 `0067_retire_kb_pc_projc.sql` 删除 `kb`/`pc`/`projc`/`platform` schema | 任务登记时核查；`migrations/0067_retire_kb_pc_projc.sql` |
| 现存与 git/仓库相关的代码面：`git_access.rs` / `repo_facts.rs` / `project_import` / `external_commit` / `knowledge_proposal` / `pm_cognition`（S01-04）等；无 CUT 通路 | 2026-12-27 代码调查 |
| ai-pm 有 `reqwest 0.12`（native-tls）、`serde_json_canonicalizer 0.4.1`；web/worker/API 分进程（`apps/pm-api`、`apps/pm-worker`、`apps/ai-pm-worker`） | `ai-pm@a47db0d5` `Cargo.toml`、`apps/` |
| congition 侧：无 CUT 客户端 SDK；仅 `pc-service` 有 CUT 消费 HTTP 面（域处理为 seam）；`projc-service` 无 CUT 消费；无 `kb-service` | DEV-TASK-180 §2 |
| 并行工作：DEV-TASK-179（PR #88）已合入 master `a47db0d5`——迁移 `0082_team_application.sql` / `0083_goal_chat_member_collaboration.sql` 已在主线（新增 `goal_chat_member_pm` / `goal_chat_member_architect` / `goal_chat_member_qa` 种子）；`AI_ROLE_TEMPLATE_SEED_KEYS` 仍为 5 个 role_key | `ai-pm` `origin/master@a47db0d5` migrations、`crates/pm-domain/src/ai_role.rs`、`migrations/0083_goal_chat_member_collaboration.sql` |

由此得到的约束：

1. 不得复活 `kb` / `pc` / `projc` 旧 schema，也不得写任何「快照投影」；CUT 是 AI-PM 自己的新领域。
2. 迁移编号：master 最新已是 `0083`（`0082_team_application` / `0083_goal_chat_member_collaboration` 随 DEV-TASK-179 PR #88 合入）→ WP-B 开工时按当时 main 的实际最大编号续取（建议 ≥ `0084`，以开工时为准）。
3. 角色接入需与 DEV-TASK-179 已合入的 `goal_chat_member_*` role_key 种子共存：不修改既有 role_key / category；`project_cognition` 属新增 `ai.ai_role_template` 行 + 种子清单扩展（`role_key` 仅有 UNIQUE 约束、无枚举 CHECK；`category` 有 8 枚举 CHECK）。
4. CUT 的 wire 语义必须完全落在已有协议（PC 0.1.1 / ProjC 0.1.0 / KB 草案）之内；payload 内容模型（AMP-1）未冻结前只能作为候选文本提交。

## 2. CUT 领域对象与生命周期设计

### 2.1 领域对象与持久化（提案；schema 名 `cognition`）

新 schema `cognition`（不复用已删的 `kb`/`pc`/`projc`/`platform`）。表命名与列风格沿用 ai-pm 既有口径（`uuid + tenant_id + UNIQUE(tenant_id, …) + CHECK 矩阵 + timestamptz`）。

| 对象 / 表 | 职责 | 关键字段（提案） | 关键约束 |
|---|---|---|---|
| CUT 主记录 `cognition.cut` | CUT 身份、内容、确认与冻结、整体生命周期 | `id uuid`（CUT 身份，即 `cut_id`）、`tenant_id uuid`、`title text`、`payload jsonb`（草案/冻结后的完整 payload）、`payload_digest text`、`status text`（`draft`/`confirmed`/`abandoned`）、`source_kind text`、`source_ref jsonb`、`created_by_kind text`（`user`/`role`/`system`）、`created_by_id uuid`、`created_at`、`updated_at`、`confirmed_by uuid`、`confirmed_at`、`frozen_at`、`frozen_payload jsonb`、`frozen_payload_digest text` | `UNIQUE(tenant_id, id)`；状态-字段 CHECK 矩阵（`draft` 无 `confirmed_*/frozen_*`；`confirmed` 必含 `confirmed_by/at`、`frozen_payload`、`frozen_payload_digest`；`abandoned` 仅 `draft` 可入）；**`confirmed` 之后 `payload`/`frozen_payload` 不可更新**（应用层 + 触发器/条件 UPDATE 双重守卫） |
| 证据引用 `cognition.cut_evidence` | 可核验的证据定位（草案期），冻结后按 payload 嵌入 | `cut_id`、`seq`、`kind`（`repo_file` / `repo_commit` / `requirement` / `task` / `conversation` / `doc` …）、`repo_id uuid`、`commit_sha text`、`path text`、`line_start int`、`line_end int`、`quote_sha256 bytea`、`verified_status text`（`unverified`/`verified`/`mismatch`）、`verified_at` | 唯一 `(cut_id, seq)`；证据条目必须可回查（§3.4） |
| 关联 `cognition.cut_relation` | CUT↔CUT 关系（基线 §3.3 关系词表） | `from_cut_id`、`to_cut_id`、`relation`（`related_to`/`depends_on`/`supersedes`/`derived_from`） | 唯一 `(from_cut_id, to_cut_id, relation)`；同租户；指向已存在 CUT |
| 需求关联 `cognition.cut_requirement` | CUT↔Requirement 可选多对多（基线 §3.3：仅表达相关性） | `cut_id`、`requirement_id` | 唯一对；不表达父子/归属 |
| 分发跟踪 `cognition.cut_dispatch` | 每 (CUT, 服务) 一条，**AI-PM 自己的跟踪状态**（基线 §7 五态 + 本地前置态 `pending_reservation`） | `cut_id`、`service`（`kb`/`pc`/`projc`）、`state`（`pending_reservation`/`reserved`/`submitted`/`accepted`/`discarded`/`failed`）、`reservation_key uuid`、`request_uuid uuid`、`reservation_expires_at timestamptz`、`payload_digest text`、`submitted_at`、`received_at`、`terminal_outcome text`、`terminal_decided_at`、`terminal_evidence jsonb`、`attempt_count int`、`next_attempt_at timestamptz`、`lease_*`（fencing 三元组，同 `goal_chat.execution` 模式）、`updated_at` | `UNIQUE(cut_id, service)`；`UNIQUE(service, request_uuid)`（幂等仲裁）；`reservation_key` 每 (cut, service) 持久化于首次尝试前；状态 CHECK 矩阵；仅 `confirmed` 的 CUT 可建行 |
| 回调收件 `cognition.cut_callback_receipt` | 回调接收的幂等/冲突仲裁与审计 | `service`、`request_uuid`、`outcome`、`evidence jsonb`、`decided_at`、`received_at`、`result`（`recorded`/`duplicate`/`conflict`/`unknown`） | 唯一 `(service, request_uuid)` 的「首个终态记录」语义，外加 receipt 追加日志 |
| 服务发起 Task 请求 `cognition.cut_task_request` | 对 `(source, source_request_id)` 幂等去重并映射到 AI-PM Task | `source`（`kb`/`pc`/`projc`）、`source_request_id uuid`、`content_fingerprint bytea`（JCS + SHA-256）、`task_ref uuid`、`source_cut_id uuid?`、`created_at` | `UNIQUE(source, source_request_id)`；同键异指纹 → 409 `TASK_REQUEST_CONFLICT` 不覆盖 |
| 变更审计 `cognition.cut_event`（可选） | 草案创建/编辑/确认/冻结/分发尝试/回调的追加式审计 | `cut_id`、`event_kind`、`actor`、`detail jsonb`、`at` | 只追加 |

- **CUT 身份**：`cut_id` = `cognition.cut.id`（UUID）。跨边界 payload 中的 `cut_id` 用同一值（见 §4）。
- **不可变**：确认即冻结（基线 §3.2 步骤 6）；`frozen_payload` 与 `frozen_payload_digest` 是提交给三服务的唯一字节来源（JCS 规范化 + `sha256:` 摘要，口径同 PC 0.1.1 §5.6）。
- **草案可编辑**：`draft` 期间允许用户/角色编辑；用户编辑后须经 LLM 复核（基线 §3.2 步骤 4）——复核轨迹记入 `cut_event`。
- **状态（`cognition.cut.status`）**：`draft` → `confirmed`（冻结，不可变）；`draft` → `abandoned`（未确认草案被放弃）。**不引入** `partially_accepted` 等整体业务终态：三服务结果分别停留在 `cut_dispatch`（基线 §10：可并列展示，不是新的全局业务状态）。

### 2.2 生命周期与状态机（提案）

```
draft ──(用户逐条确认)──▶ confirmed（冻结 payload + digest，不可变）
  │
  └──(放弃)──▶ abandoned

confirmed ─┬─▶ cut_dispatch(kb)    : pending_reservation → reserved → submitted → accepted | discarded | failed
           ├─▶ cut_dispatch(pc)    : 同上（各自独立）
           └─▶ cut_dispatch(projc) : 同上（各自独立）
```

- **确认与分发耦合点**：`confirm(cut_id)` 事务内 = 冻结 payload（JCS 字节 + digest）+ 状态 `confirmed` + 插入三条 `cut_dispatch` 行（`pending_reservation`，三服务全量、**不预选、不过滤**，基线 §4）。事务提交后由 worker 推进。
- **确认门**：每个 CUT 逐个确认（基线 §3.2 步骤 3）；LLM/角色/服务不得代为确认；确认 API 只接受人类主体（带用户身份会话），拒绝服务身份/机器 token（对齐 ai-pm 既有确认门口径，如 goal_chat `confirm_goal` 仅显式用户动作可置 `confirmed`）。
- **分发推进（worker）**：对 `pending_reservation`：生成并持久化 `reservation_key`（同 `(cut, service)` 唯一、首次尝试前落库）→ 调 CUT SDK `reserve` → 持久化 `request_uuid`/`expires_at` → 状态 `reserved` → 调 SDK `submit`（同一冻结字节 + digest）→ ACK → `submitted`。
  - **预留过期**：`reserved` 且 `expires_at < now` → 生成**新** `reservation_key` 重新预留（旧 UUID 作废；对齐 PC 0.1.1 §8.1）。
  - **提交 ACK 未决**：保持 `reserved` 的 `request_uuid` 不变，同 UUID 同 payload 重交；**不得为同一 CUT 发起新预留**（PC 0.1.1 §8.2 F-7）。
  - **临时错误**：`INTERNAL_ERROR/503/超时` 退避重试，**永不转 `failed`**（基线 §7/§8.3）。
  - **并发**：`cut_dispatch` 行以 fencing 三元（`claim_generation`/`lease_token_hash`/`lease_owner`/`lease_expires_at`，同 `goal_chat.execution` 既有模式）保证单个 worker 推进；`UNIQUE(service, request_uuid)` 兜底。
  - **不设最长停留时限**：`submitted` 可无限期存续（PC 0.1.1 §9.3）；AI-PM 不得因停留时长置 `failed`。
- **回调接收**：`POST /v1/cut/callbacks/{kb|pc|projc}`（三协议各自路由）→ 校验服务 JWT（`sub` 在认知服务允许清单，按 service 校验）→ 查 `cut_dispatch(service, request_uuid)`：
  - 命中且无终态：持久化终态（`outcome`、`decided_at`、`terminal_evidence`）→ 200 `{"callback_state":"recorded"}`；
  - 命中已有同终态：幂等 200（追加 receipt 记 `duplicate`）；
  - 命中但终态不同：409 `CALLBACK_CONFLICT`，不改既有记录；
  - 未命中：404 `CALLBACK_UNKNOWN_REQUEST`（暴露诊断）。
  - `accepted` 时按 service 校验证据字段（KB: `git_commit_sha`+`changed_paths`+`paths_truncated`；PC: + `anchor_kind`/`anchor_id`；ProjC: + `project_id`）；未知字段 → 400。
- **Task 请求接收**：`POST /v1/cut/task-requests/{kb|pc|projc}` → 校验服务 JWT → 计算内容指纹（JCS + SHA-256）→ `(source, source_request_id)` 已存在：同指纹回原 `task_ref`（`task_created=false`），异指纹 409 `TASK_REQUEST_CONFLICT`；首次：**先持久创建 Task 再响应**（无「已受理待创建」态）→ 200 `task_ref` + `task_created=true`。
- **用户/前端面（提案，供评审）**：`GET /v1/pm/cuts`、`GET /v1/pm/cuts/{id}`、`PATCH /v1/pm/cuts/{id}`（仅 `draft`）、`POST /v1/pm/cuts/{id}/confirm`、`POST /v1/pm/cuts/{id}/abandon`、`POST /v1/pm/cuts`（手工草案；草案导入见 §3.5）。路由前缀与权限模型沿用 ai-pm 既有 `/v1/pm/…` 口径；**最终路径以 WP-B 实现评审为准**。

### 2.3 与 CUT SDK（DEV-TASK-180）的接线

- 分发 worker 调用 `cut-sdk`（`CutClient::reserve` / `submit`）；`Transport` 由 ai-pm 用既有 `reqwest` 实现，`TokenProvider` 接平台 token-service（TB-002/TB-004）。
- SDK 交付前（WP-B 前）：允许以**测试替身 Transport**（同 trait）在测试内驱动，不得手写协议偏离已批准契约（任务 §3 WP-B 已规定）。
- 回调/任务请求的**接收入口**（AI-PM 服务端）是本任务自建 HTTP 路由，不依赖 SDK；SDK 的 `send_callback`/`send_task_request` 供 congition 服务侧使用。

### 2.4 与既有机制的边界

- **不复活** `kb`/`pc`/`projc` schema 与旧快照分析链（`194f2b4` + `0067`）。现存残留 SQL 引用（如 `crates/pm-ai/src/capability_projection.rs`、`crates/pm-application/src/visualization/resolver.rs`）不在本任务清理范围（另立任务或随相关任务处理；本文只登记，不改）。
- **Goal-chat handoff**：`cut_id` 维持 null；本任务不改造 goal-chat 的 handoff / Candidate Intake 通道（Draft 0.2.7 未启用）。目标态（基线 §3.1）中「对话产生 CUT 草案」是长期方向，列入后续任务/§6 Q。
- **`ai.cognition_*` / `discovery` 等遗留认知机制**：不复用、不扩展；本任务只新增 `cognition` schema。
- **产品/项目访问授权**：CUT 的租户/项目可见性沿用既有授权模型（含 IV-ACCESS-001 的 Product membership + Product–Project 关联口径）；确认权始终归人类用户。

## 3. 「AI 团队认知角色 + 源码分析 → CUT 草案」设计

### 3.1 角色选型（提案）

13 角色目录中与认知相关的三个角色（`product_cognition` / `project_cognition` / `knowledge_manager`，目录 §3.2）起点不同：

| 角色 | 目录职责 | 在本设计中的定位 |
|---|---|---|
| `project_cognition`（Project Cognition Analyst，P0） | 项目技术认知分析 | **MVP 主角色**：对仓库源码/提交做只读分析，产出带证据的 CUT 草案（技术认知、架构、工程约定类） |
| `product_cognition`（Product Cognition Analyst，P0） | 产品认知分析 | 第二角色（可选，同一管线）：分析产品相关材料与源码映射，产出产品认知类 CUT 草案 |
| `knowledge_manager`（Knowledge Manager，P0） | 知识整理与维护协调 | 不承担源码分析执行；可作为草案整理/去重的协调角色（后续） |

- **推荐 MVP 只启用 `project_cognition` 一个角色**（先让一条链路跑通并有端到端证据）；`product_cognition` 同管线可后续开启。
- **角色接入（WP-C）**：`role_key = "project_cognition"` 加入 `AI_ROLE_TEMPLATE_SEED_KEYS`（`crates/pm-domain/src/ai_role.rs` 种子清单）+ 迁移新增 `ai.ai_role_template` 行（`category` 取 8 枚举中的 `knowledge` 或 `product` 之一，需与角色目录映射核定——§6 Q-2；`is_system=true`、`default_definition jsonb` 含身份/职责/输出契约）；**不改既有 5 个种子与已合入的 `goal_chat_member_*` 行**（PR #88 已合入 master；`role_key` 无枚举 CHECK，新增只需满足 `UNIQUE(role_key)` 与 `category` 枚举 CHECK）。

### 3.2 执行载体（提案）

| 候选 | 说明 | 取舍 |
|---|---|---|
| A. 项目 AI 团队 Task 执行（**推荐**） | 由用户/项目团队向 `project_cognition` 发起一个「源码分析任务」（Task），复用现有 Task 执行 / AI 团队成员执行链（`ai.project_agent_member`、`ai.ai_executor_capability` 解析口径不变）；分析范围（repo + ref/commit range）由任务输入限定 | 复用现成执行/权限/审计；产出物走「任务输出 → 草案导入」 |
| B. Goal-chat 成员讨论产出 | 在 goal-chat 会话中由认知角色发言产出候选 | 与 Candidate Intake 未启用、goal-chat 迁移窗口冲突；后续再议 |
| C. 独立定时扫描作业 | 周期性扫仓库变更自动产草案 | 需要新的调度/授权面；V1 不做（易产生无主草案） |

- **推荐 A**：分析以 Task 为载体，**人力触发**（用户发起）；任务执行体（Harness，经 `idevance-mcp`）以 `project_cognition` 角色获得**仓库只读**访问（沿用既有代码读取与仓库事实工具；不回写源码）。
- **输入契约（草案）**：`{repo_id, project_id, scope:{kind:"ref_range"|"head"|"paths", …}, focus?: "architecture"|"conventions"|"decisions"|"all"}`；由发起人填写/选择，缺省 = 仓库默认分支当前 HEAD。
- **输出契约（草案）**：执行结束时提交「CUT 草案候选 JSON」（每项含 §4 payload 字段 + `evidence[]`）；AI-PM 在接收时按 §3.4 校验后写入 `cognition.cut`（`status = draft`，`source_kind = source_analysis`，`source_ref = {task_id, execution_id}`）。
- **不自动确认**：草案仅进入待确认队列，必须由用户逐条确认（§2.2）。

### 3.3 证据约束（可核验、不得虚构）

- 每条 evidence 必须给出可机械核验的定位：`repo_id`（或仓标识）+ `commit_sha`（`sha1:`/`sha256:` 前缀的完整 OID）+ `path` + `line_start`/`line_end`（1-based，闭区间）+ 可选 `quote_sha256`（`quote` 的 SHA-256，避免把大段源码抄进 payload）。
- **校验（导入时 + 确认前复验）**：commit 在仓库存在 → path 在该 commit 存在 → 行范围在文件长度内 → 若带 `quote_sha256`，该行范围文本摘要匹配。任一失败 → 该 evidence 标 `mismatch`，草案不得进入确认（或确认页显式阻断，§6 Q-4）。
- 事实边界：分析结论只能引用可核验证据；无法核验的主张必须标注为「推断/待确认」，不得冒充源码事实（对齐旧 snapshot 分析的 evidence 过滤教训）。
- 证据不得包含凭据/密钥/环境绝对地址（D15-4 同款纪律）。

### 3.4 用户确认门（草案）

- 待确认列表展示：草案标题、摘要、正文、证据（可跳转 repo@commit 的路径/行）、关联需求/CUT、来源（分析任务/执行）。
- 确认操作：逐条（每 CUT 一次确认）；确认动作触发冻结+digest 计算+三服务分发（§2.2）。
- LLM 复核义务：用户编辑草案后由 LLM 说明影响与冲突判断，再允许再次确认（基线 §3.2 步骤 4）；LLM 不代确认。

### 3.5 草案创建入口（提案）

1. **源码分析导入**（本任务新增）：`POST /v1/pm/cuts/import`（或内部调用）——接收 `project_cognition` 任务产出的候选 JSON；校验 schema + 证据；写 `draft`。
2. **手工创建**：`POST /v1/pm/cuts`（用户/LLM 在会话中整理）。
3. **后续**：Goal-chat / Candidate Intake 通道（不在本任务）。

## 4. 跨边界议题 AMP-1：CUT payload 内容模型候选文本（未冻结）

> PC 0.1.1 §14 Q-3 / ProjC 0.1.0 §14 Q-3 均把「payload 必备字段（至少 `cut_id`、租户上下文约定、正文结构、来源溯源字段）」列为跨边界未决项（AMP-1）。下面给出**候选文本**，供 CUT 基线修订提案评审；**未冻结前三服务不得据此实现域内处理**。规范化口径沿用 PC 0.1.1 §5.6（RFC 8785 JCS、无前缀 `sha256:`、≤ 1 MiB）＋建模级规则「标识符与时间戳一律字符串」。

```json
{
  "cut_id": "<uuid>",
  "tenant_id": "<opaque-string>",
  "title": "…（≤200 字符）",
  "summary": "…（≤1000 字符）",
  "statement": "…（Markdown 正文，待吸收/评估的认知陈述）",
  "rationale": "…（可选，Markdown，为什么值得更新）",
  "source": { "kind": "source_analysis|conversation|task|human|discovery|engineering", "ref": { "…": "…" } },
  "evidence": [
    { "kind": "repo_file", "repo": "<repo-id>", "commit": "sha1:<40 hex>", "path": "…",
      "line_start": 1, "line_end": 20, "quote_sha256": "sha256:<64 hex>" }
  ],
  "relations": {
    "requirements": ["<requirement-id>"],
    "tasks": ["<task-id>"],
    "cuts": [ { "relation": "supersedes|depends_on|related_to|derived_from", "cut_id": "<uuid>" } ]
  },
  "created_at": "2026-12-28T10:00:00.000Z",
  "frozen_at": "2026-12-28T10:30:00.000Z"
}
```

- 允许字段集与必填项、大小上限、`evidence.kind` 枚举的最终取值：**TBD（随 AMP-1 评审）**。
- 跨服务语义：payload 对三服务**不透明**；`payload_digest` 由 AI-PM 在确认冻结时对同一字节计算一次，三服务共用。

## 5. 测试与验收基线（面向 WP-B / WP-C）

- **WP-B（CUT 领域与分发）**：迁移（编号避让）；`draft → confirmed` 冻结不可变（条件 UPDATE/触发器测试）；`confirm` 事务插入三 dispatch 行且不预选；预留幂等/过期重预留/ACK 未决不新预留（测试替身 Transport 驱动）；回调 200/幂等/409/404 路径；Task 请求幂等/冲突；长期 `submitted` 不转 `failed`；并发领取 fencing；租户隔离。
- **WP-C（角色 + 源码分析）**：`project_cognition` 种子 + role 白名单解析；分析任务产出草案导入（schema 校验 + evidence 可核验 + mismatch 阻断）；端到端演示（≥1 个真实仓库 commit 的证据可回查）；不自动确认（草案状态恒 `draft`）。
- **跨仓契约**：wire 字段与 PC 0.1.1 / ProjC 0.1.0 / KB 0.1.0（批准后）逐条对齐；KB 未批准前可用契约替身验证但不得称已联调。

## 6. 未决问题（交独立评审 / Owner）

| ID | 问题 | 建议 / 推荐 | 阻塞 |
|---|---|---|---:|
| Q-1 | CUT 草案的可见/确认权限模型（谁能确认：项目成员？Owner？） | 沿用既有项目/租户授权（含 IV-ACCESS-001 口径）；确认仅人类主体 | WP-B 前 |
| Q-2 | `project_cognition` 的 `ai_role_template.category` 归属（`knowledge` vs `product` 等）及 `default_definition` 内容 | 以角色目录 + 现有 seed 模板风格核定 | WP-C 前 |
| Q-3 | 角色执行载体选择（§3.2 选 A：项目 AI 团队 Task 执行） | 推荐 A（人力触发；只读分析；不自动确认） | WP-C 前 |
| Q-4 | 证据 mismatch 的处理：阻断确认 vs 仅告警 | 推荐阻断确认（证据必须可核验） | WP-C 前 |
| Q-5 | AMP-1 内容模型（§4）能否按上述候选冻结；`evidence`/`relations` 字段命名 | 走 CUT 基线修订提案评审 | 三服务域内处理前 |
| Q-6 | 迁移编号（master 最新 `0083`；`0082`/`0083` 已随 DEV-TASK-179 PR #88 合入） | 开工时按 main 实际最大编号续取（建议 ≥ `0084`） | WP-B 前 |
| Q-7 | Goal-chat / Candidate Intake 何时接入 CUT 草案通道 | 本任务不接；另立任务 | 否 |
| Q-8 | AI-PM 侧认知服务调用方允许清单/RBAC（同 KB 草案 Q-5） | 随 WP-B 设计（服务 × 租户配置） | WP-B 前 |
| Q-9 | `cognition.cut` schema 命名与是否复用 `ai` schema | 推荐新 `cognition` schema（不复活旧 schema） | WP-B 前 |
| Q-10 | 残留 SQL 引用（`capability_projection.rs`、`visualization/resolver.rs` 查已删表）是否另立任务清理 | 另立小任务；不在本任务 | 否 |

## 7. 交付与评审提示

- 本文与 `CUT-客户端SDK-设计说明-V0.1.md`（DEV-TASK-180 WP-A）、`protocol/IVP-AI-PM-KB-CUT-001.md`（Draft 0.1.0）为同批 WP-A 产出，建议**一次独立评审**覆盖三者；评审后按结论修订再报 Owner 批准。
- 批准后 WP-B/WP-C 实现须另行授权；在批准前，本设计不授权任何 ai-pm 代码/迁移/分支改动。

## 8. 变更历史

| 版本 | 日期 | 变更 | 状态 |
|---|---|---|---|
| V0.1 | 2026-12-28 | 初始设计候选（DEV-TASK-181 WP-A）：CUT 领域对象与生命周期、分发/回调/Task 请求、认知角色选型与源码分析出草案、AMP-1 payload 候选、未决问题 | Draft；待独立评审 + Owner 批准 |