# CUT 创建/分发与认知角色源码分析 — 设计候选 V0.2（DEV-TASK-181 WP-A · 修订轮 2）

- 状态：**已批准设计基线（DESIGN BASELINE APPROVED，2026-12-28 Owner 正式批准；[DEV-决策-034](../../docs/开发/决策/DEV-决策-034-ai-pm-CUT设计候选V0.2批准与三服务共用CUT机制确认-2026-12-28.md) D34-2）**——批准对象为 DEV-REVIEW-152 确认的最终候选 blob `d3490b001b8cc8a04d87899b21025d26c2e0e568`（短 `d3490b00`；评审链：DEV-REVIEW-149 → 修订轮 1 → DEV-REVIEW-150 → 定向修订轮 2 → DEV-REVIEW-151 与 AI-MINOR-151-1 修正 → DEV-REVIEW-152 APPROVE — FINAL BLOB CONFIRMED）；本次仅更新状态头、§7、§8 与索引，设计正文未改；配套 KB-CUT = Approved 0.1.1（DEV-决策-033 D33-1）、SDK V0.2 = Owner 已接受设计基线（D33-2）；三服务共用同一套 CUT 通信机制、差异仅在域内处理（DEV-决策-034 D34-1）；**批准不构成实现授权**；D34-3 已另行授权实施（ai-pm WP-B/WP-C 实现、仅分支 + Draft PR 不合并不部署）；AMP-1 已按 D34-4 冻结为 CUT 基线 §15 V1.0
- 任务：DEV-TASK-181 WP-A（Issue [#74](https://github.com/Idevance/dev-ai-om/issues/74)）
- 日期：`2026-12-28`
- 目标仓库：`Idevance/ai-pm`
- 实读基线：`Idevance/ai-pm` `origin/master@a47db0d5`（`05cbe10f..a47db0d5` 仅 PR #88 两文件 `team_llm_catalog` 变化，不涉 CUT/迁移/角色种子）；`Idevance/congition` `main@f8b748b2f7d07122db90796da9021b016a9e2cf8`；`Idevance/dev-ai-om` `main@e48f5358`（初稿起草时）；修订依据：`result/DEV-TASK-180/DEV-REVIEW-149-独立评审报告-2026-12-28.md`
- 配套：`protocol/CUT-PROTOCOL-BASELINE-V1.md`（`IVP-AI-PM-COGNITION-CUT-001`，Proposed）；`protocol/IVP-AI-PM-PC-CUT-001.md`（Approved 0.1.1）；`protocol/IVP-AI-PM-PROJC-CUT-001.md`（Approved 0.1.0）；`protocol/IVP-AI-PM-KB-CUT-001.md`（**Approved 0.1.1**，2026-12-28 Owner 批准，DEV-TASK-180 WP-A）；`docs/设计/CUT-客户端SDK-设计说明-V0.2.md`（DEV-TASK-180 WP-A，**Owner 已接受为设计基线**，DEV-决策-033 D33-2）
- 姊妹任务：DEV-TASK-180（Issue [#73](https://github.com/Idevance/dev-ai-om/issues/73)）

> 本文覆盖 DEV-TASK-181 WP-A 的三项：CUT 领域对象与生命周期设计；「AI 团队认知角色 + 源码分析 → CUT 草案」设计；边界设计。文中标 **提案 / TBD** 的内容均为设计候选，需定向复核与 Owner 批准。本文不修改 CUT 基线或已批准协议语义；涉及 payload 内容模型的部分按跨边界修订提案（AMP-1）提交候选文本（§4），不经本记录自行生效。

## 1. 现状约束（2026-12-27/28 实读；修订轮 1 按评审纠正事实归因）

| 事实 | 位置 / 证据 |
|---|---|
| ai-pm 无任何 CUT 代码：migrations 无 CUT 表；无 CUT 领域对象/创建/确认/冻结/分发/回调接收/Task 请求接收实现；无 cognition SDK client | DEV-TASK-181 登记核查；`ai-pm@a47db0d5` migrations 至 `0083`（无 CUT 相关迁移） |
| Goal-chat handoff 视图无 CUT 字段（`cut_id`/`receipt_id` 为 JSON null——JSON 缺键经 serde 索引返回 Null，并非 Rust DTO 中存在恒 null 字段）；Candidate Intake receiver 不在 Alpha | `apps/pm-api/tests/pm_goal_chat_s45.rs:381`（断言 `handoff["cut_id"].is_null()`）；`migrations/0076_goal_chat.sql:24,390`；另 `crates/pm-application/src/goal_chat/lifecycle.rs:11` 为 Candidate Intake 注释、**无 `cut_id` 符号**（DEV-REVIEW-149 AI-MINOR-4 纠正） |
| AI 团队 13 角色目录（含 `product_cognition` / `project_cognition` / `knowledge_manager`）已记录；种子只有 5 个 role_key | `crates/pm-domain/src/ai_role.rs:59-65`（`project_manager` / `requirement_analyst` / `architect` / `developer` / `tester`）；角色目录 `docs/project-ai-team-v2/ai-pm-project-ai-team-v1-review-draft-01-boundary-positioning-organization.md:187-205`（§3.2 表；三认知角色在 `:195-197`，边界说明 `:209-211`） |
| `ai.ai_role_template` 表结构：`role_key`（UNIQUE，pg_dump 后置 ALTER 在 `migrations/0001_baseline.sql:3542-3546`）、`name`、`category`（8 枚举 CHECK：management/product/knowledge/architecture/design/engineering/quality/governance，`:651-653`）、`is_system`、`default_definition jsonb` | `migrations/0001_baseline.sql:644-655`、`:3542-3546` |
| **下游 role_key 词表约束**：`ai.team_llm_model_policy_role_key_check` 与 `ai.project_ai_model_override_role_key_check` 为独立枚举 CHECK（词表 = general/ai_pm_lead/requirement_analysis/task_analysis/risk_analysis/architecture_analysis/knowledge_management/goal_chat_team_lead/goal_chat_member_{pm,architect,qa}；**不含** `project_cognition`） | `migrations/0083_goal_chat_member_collaboration.sql:11-23`（最新定义；初次引入见 `0018_team_llm_catalog.sql:93,117`） |
| 项目 AI 角色引导：`ensure_project_ai_roles` 按 `AI_ROLE_TEMPLATE_SEED_KEYS` 为项目幂等创建 `project_ai_role` 及初始版本——**新增模板行不会自动回填所有既有项目** | `crates/pm-application/src/ai_roles.rs:261-287`（`:277` 绑定 `AI_ROLE_TEMPLATE_SEED_KEYS`） |
| 模板的职责/提示词实际载体是 `default_definition jsonb`（成员行以 JSON 写入） | `migrations/0083_goal_chat_member_collaboration.sql:45-69` |
| 旧「读仓库快照 → 生成 KB digest / PC / ProjC 提案」链已退役：提交 `194f2b4` + 迁移 `0067_retire_kb_pc_projc.sql` 删除 `kb`/`pc`/`projc`/`platform` schema（并删 `integration.intake_task`） | `migrations/0067_retire_kb_pc_projc.sql` |
| `delivery.task` 主表：`project_id uuid NOT NULL`、`tenant_id uuid NOT NULL`、状态 13 值 CHECK（`draft`/`ready`/`claimed`/`running`/…/`cancelled`/`superseded`） | `migrations/0001_baseline.sql:1680` 起（`project_id` `:1682`，状态 CHECK `:1700-1711`） |
| 现存与 git/仓库相关的代码面：`git_access.rs` / `repo_facts.rs` / `project_import` / `external_commit` / `knowledge_proposal` / `pm_cognition`（S01-04）等；**`crates/pm-mcp` 未暴露 `repo_facts`/`git_access`/文件读取工具（实测 0 命中）**；无 CUT 通路 | 2026-12-27 代码调查；DEV-REVIEW-149 AI-MINOR-3 复核 |
| ai-pm 有 `reqwest 0.12`（native-tls）、`serde_json_canonicalizer 0.4.1`；web/worker/API 分进程（`apps/pm-api`、`apps/pm-worker`、`apps/ai-pm-worker`）；CI 用 `dtolnay/rust-toolchain@stable`、无 `rust-toolchain(.toml)` | `ai-pm@a47db0d5` `Cargo.toml`、`apps/`、`.github/workflows/ci.yml` |
| congition 侧：无 CUT 客户端 SDK；仅 `pc-service` 有 CUT 消费 HTTP 面（域处理为 seam）；`projc-service` 无 CUT 消费；无 `kb-service` | DEV-TASK-180 §2 |
| **迁移来源归因纠正**：`0082_team_application.sql` 由 DEV-TASK-156 的提交 `3bf5ffe183531c852fc29d4c226aebec1b787a6f` 引入；`0083_goal_chat_member_collaboration.sql` 及 `goal_chat_member_*` 种子由 DEV-TASK-168 D30 的提交 `f4b990cc668b1918fd3d4ef799e715e163dd7591` 引入。两者均已存在于 `05cbe10f` 历史中。PR #88（合并提交 `a47db0d5`，第一父 `05cbe10f`、第二父 `67c6438f`）仅修改 `crates/pm-application/src/team_llm_catalog.rs` 与 `apps/pm-api/tests/team_llm_catalog.rs` 两个文件；`AI_ROLE_TEMPLATE_SEED_KEYS` 仍为 5 个 `role_key` | `git log` / `git diff 05cbe10f..a47db0d5 --stat`；`migrations/0082_team_application.sql`；`migrations/0083_goal_chat_member_collaboration.sql`；`crates/pm-domain/src/ai_role.rs:59-65` |
| `goal_chat.execution` fencing 原始口径为**三元**：`claim_generation` + `lease_token_hash` + `lease_expires_at`；`lease_owner` 为持有者身份列 | `migrations/0076_goal_chat.sql:20-22`（列定义 `:229-232`，状态-租约 CHECK `:253-268`） |

由此得到的约束：

1. 不得复活 `kb` / `pc` / `projc` 旧 schema，也不得写任何「快照投影」；CUT 是 AI-PM 自己的新领域。
2. 迁移编号：master 最新已是 `0083`（由 DEV-TASK-168 `f4b990cc` 引入，已在 `05cbe10f`；PR #88 仅 `team_llm_catalog` 两文件）→ WP-B 开工时按当时 main 的实际最大编号续取（建议 ≥ `0084`，以开工时为准）。
3. **角色接入不是「只需一行模板」**：`ai_role_template` 层只受 `UNIQUE(role_key)` + `category` 8 枚举 CHECK 约束，但 WP-C 迁移必须**全仓审计 role_key 词表/策略表**（`ai.team_llm_model_policy_role_key_check`、`ai.project_ai_model_override_role_key_check` 需扩展或显式证明该角色永不写逐角色策略行）、**项目引导/回填**（`ensure_project_ai_roles` 新模板不会自动回填既有项目，需懒补齐或回填迁移）与 **`default_definition jsonb` 内容**（职责/输出契约与 DEV-TASK-168 成员组装链的衔接）。
4. CUT 的 wire 语义必须完全落在已有协议（PC 0.1.1 / ProjC 0.1.0 / KB 0.1.1）之内；payload 内容模型（AMP-1）未冻结前只能作为候选文本提交。
5. 服务发起 Task 必须落到既有 Task 域约束内：`delivery.task.project_id NOT NULL` 是既有硬约束，不得为 CUT 放宽；不得复活已删的 `integration.intake_task`（§2.5）。

## 2. CUT 领域对象与生命周期设计

### 2.1 领域对象与持久化（提案；schema 名 `cognition`）

新 schema `cognition`（不复用已删的 `kb`/`pc`/`projc`/`platform`；与 `ai.cognition_run`/`ai.cognition_item`/`ai.project_knowledge` 等 `ai` schema 遗留认知表**无复用、无外键关系**，仅名称近似）。表命名与列风格沿用 ai-pm 既有口径（`uuid + tenant_id + UNIQUE(tenant_id, …) + CHECK 矩阵 + timestamptz`）。**以下每张业务表均显式含 `tenant_id uuid NOT NULL`**（DEV-REVIEW-149 AI-MINOR-1；仅 `cut_callback_delivery` 的 `unknown` 记录允许 `tenant_id NULL`，见下）。

| 对象 / 表 | 职责 | 关键字段（提案） | 关键约束 |
|---|---|---|---|
| CUT 主记录 `cognition.cut` | CUT 身份、内容、确认与冻结、整体生命周期 | `id uuid`（CUT 身份，即 `cut_id`）、`tenant_id uuid`、`title text`、`payload jsonb`（草案/冻结后的完整 payload）、`payload_digest text`、`status text`（`draft`/`confirmed`/`abandoned`）、`draft_revision int NOT NULL DEFAULT 1`、`user_edited_revision int NULL`、`llm_reviewed_revision int NULL`、`llm_reviewed_at timestamptz NULL`、`source_kind text`、`source_ref jsonb`、`created_by_kind text`（`user`/`role`/`system`）、`created_by_id uuid`、`created_at`、`updated_at`、`confirmed_by uuid`、`confirmed_at`、`frozen_at`、`frozen_payload jsonb`、`frozen_payload_digest text` | `UNIQUE(tenant_id, id)`；状态-字段 CHECK 矩阵（`draft` 无 `confirmed_*/frozen_*`；`confirmed` 必含 `confirmed_by/at`、`frozen_payload`、`frozen_payload_digest`；`abandoned` 仅 `draft` 可入）；**LLM 复核守卫（AI-MAJOR-3）**：① 一致性 CHECK：`CHECK (llm_reviewed_revision IS NULL OR llm_reviewed_revision <= draft_revision)`；② 确认守卫：`CHECK (status <> 'confirmed' OR user_edited_revision IS NULL OR (llm_reviewed_revision IS NOT NULL AND llm_reviewed_revision = draft_revision))`（仅约束 `confirmed` 行；`draft` 行编辑不受此 CHECK 阻碍；并在 confirm 条件 UPDATE 中校验，§2.2）；**`confirmed` 之后 `payload`/`frozen_payload` 不可更新**（应用层 + 触发器/条件 UPDATE 双重守卫） |
| 证据引用 `cognition.cut_evidence` | 可核验的证据定位（草案期），冻结后按 payload 嵌入 | `tenant_id`、`cut_id`、`seq`、`kind text`（枚举 CHECK：`repo_file` / `repo_commit` / `requirement` / `task` / `conversation` / `doc`；WP-B 以 CHECK 固化，不随 AMP-1 冻结放宽——AI-MINOR-5）、`repo_id uuid`、`commit_sha text`、`path text`、`line_start int`、`line_end int`、`quote_sha256 bytea`、`verified_status text`（`unverified`/`verified`/`mismatch`/`unverifiable`/`error`）、`verify_reason text NULL`、`verified_at` | 唯一 `(tenant_id, cut_id, seq)`；证据条目必须可回查（§3.3） |
| 关联 `cognition.cut_relation` | CUT↔CUT 关系（基线 §3.3 关系词表） | `tenant_id`、`from_cut_id`、`to_cut_id`、`relation`（`related_to`/`depends_on`/`supersedes`/`derived_from`） | `CHECK (from_cut_id <> to_cut_id)`（禁止自关联）；唯一 `(tenant_id, from_cut_id, to_cut_id, relation)`；同租户复合 FK 指向 `cognition.cut(tenant_id, id)`；方向按 `relation` 语义固定（`from` 指向 `to`） |
| 需求关联 `cognition.cut_requirement` | CUT↔Requirement 可选多对多（基线 §3.3：仅表达相关性） | `tenant_id`、`cut_id`、`requirement_id` | 唯一 `(tenant_id, cut_id, requirement_id)`；同租户复合 FK 指向 `cognition.cut(tenant_id, id)` 与**既有需求域主表**（具体表名由 WP-B 核对需求域迁移后绑定，须同租户校验）；不表达父子/归属 |
| 分发跟踪 `cognition.cut_dispatch` | 每 (CUT, 服务) 一条，**AI-PM 自己的跟踪状态**（基线 §7 五态 + 本地前置态 `pending_reservation`）；**并承载唯一首终态**（AI-MAJOR-2） | `tenant_id`、`cut_id`、`service`（`kb`/`pc`/`projc`）、`state`（`pending_reservation`/`reserved`/`submitted`/`accepted`/`discarded`/`failed`）、`reservation_key uuid`、`request_uuid uuid`、`reservation_expires_at timestamptz`、`payload_digest text`、`submitted_at`、`received_at`、`terminal_outcome text NULL`（`accepted`/`discarded`/`failed`）、`terminal_decided_at`、`terminal_evidence jsonb NULL`、`terminal_reason text NULL`、`attempt_count int`、`next_attempt_at timestamptz`、`claim_generation`、`lease_token_hash`、`lease_expires_at`、`lease_owner`（fencing 三元 + 持有者身份列，同 `goal_chat.execution` 模式）、`updated_at` | `UNIQUE(tenant_id, cut_id, service)`；`UNIQUE(service, request_uuid)`（幂等仲裁）；`reservation_key` 每 (cut, service) 持久化于首次尝试前；状态 CHECK 矩阵 + **终态 CHECK**：`terminal_outcome IS NOT NULL` ⇔ `state IN ('accepted','discarded','failed')`；`terminal_outcome='accepted'` ⇔ `terminal_evidence IS NOT NULL`；非 accepted 终态 `terminal_reason NOT NULL`；**首终态仲裁 = 条件 UPDATE（`WHERE terminal_outcome IS NULL`）影响行数 1 才生效**，此后任何回调不得改写；仅 `confirmed` 的 CUT 可建行 |
| 回调投递日志 `cognition.cut_callback_delivery`（追加式；取代 V0.1 的「`cut_callback_receipt` 唯一首终态 + 追加日志」自相矛盾写法——AI-MAJOR-2） | 每次回调投递尝试的追加式记录与审计（含 duplicate/conflict/unknown） | `id uuid`、`tenant_id uuid NULL`（仅 `unknown` 可为空）、`service`、`request_uuid`、`outcome text NULL`、`request_digest bytea`（请求体 JCS + SHA-256）、`decided_at`、`received_at`、`result text`（`recorded`/`duplicate`/`conflict`/`unknown`）、`correlation_id text NULL` | **只追加**；**无 UNIQUE(service, request_uuid)**（每次投递一行）；**无 FK 到 `cut_dispatch`**（`unknown` 也落此表，不伪造 dispatch 引用）；`recorded`/`duplicate`/`conflict` 行以 `(service, request_uuid)` 关联到 dispatch（应用层校验），`unknown` 仅落日志 + 告警；`CHECK (result <> 'unknown' OR outcome IS NULL)` |
| 服务发起 Task 请求 `cognition.cut_task_request` | 对 `(source, source_request_id)` 幂等去重并映射到 AI-PM `delivery.task`（AI-MAJOR-1） | `tenant_id uuid NOT NULL`、`source`（`kb`/`pc`/`projc`）、`source_request_id uuid`、`content_fingerprint bytea`（JCS + SHA-256）、`task_id uuid NOT NULL`（= `delivery.task.id`，即响应的 `task_ref`）、`resolved_project_id uuid NOT NULL`（承接 Project，§2.5）、`source_cut_id uuid NULL`、`created_at` | `UNIQUE(source, source_request_id)`；同键异指纹 → 409 `TASK_REQUEST_CONFLICT` 不覆盖；`task_id` FK `delivery.task(id)` 且同租户（`UNIQUE(tenant_id, id)` 复合 FK 口径以 `delivery.task` 实际约束为准）；`resolved_project_id` 同租户 FK 指向 Project 主表；**Task 与映射在同一事务创建**（无「已受理待创建」态） |
| 变更审计 `cognition.cut_event`（可选） | 草案创建/编辑/LLM 复核/确认/冻结/分发尝试/回调的追加式审计 | `tenant_id`、`cut_id`、`event_kind`、`actor`、`detail jsonb`、`at` | 只追加；按 `(tenant_id, cut_id, at)` 建索引 |

- **CUT 身份**：`cut_id` = `cognition.cut.id`（UUID）。跨边界 payload 中的 `cut_id` 用同一值（见 §4）。
- **不可变**：确认即冻结（基线 §3.2 步骤 6）；`frozen_payload` 与 `frozen_payload_digest` 是提交给三服务的唯一字节来源（JCS 规范化 + `sha256:` 摘要，口径同 PC 0.1.1 §5.6）。
- **草案可编辑与 LLM 复核强制守卫（AI-MAJOR-3）**：
  - 每次编辑（`PATCH` 或导入更新）`draft_revision += 1`，并把 `user_edited_revision` 置为当前 `draft_revision`（人类编辑；角色/系统刷新不改变人类编辑语义）；任何会改变草案内容的编辑或导入刷新均须递增 `draft_revision`；只要版本变化，先前复核即因 `llm_reviewed_revision <> draft_revision` 失效。
  - LLM 复核（对当前 `draft_revision` 的影响与冲突说明）写 `llm_reviewed_revision = 当前 draft_revision`、`llm_reviewed_at = now()`；期间若再发生编辑，版本不等即失效、需重新复核。
  - `confirm` 事务的条件 UPDATE 必须增加严格版本相等守卫：`WHERE ... AND (user_edited_revision IS NULL OR llm_reviewed_revision = draft_revision)`；不得使用仅比较人类编辑版本的宽松条件。只要草案内容发生变化（包括人类编辑、角色/系统刷新或导入更新），`draft_revision` 必须递增；若该 CUT 曾发生人类编辑，确认时必须满足 `llm_reviewed_revision = draft_revision`，否则返回 409（拒绝确认，提示需对当前版本重新复核）并写 `cut_event`。测试覆盖「编辑后未复核 → 拒；复核后再编辑 → 旧复核失效并拒；对新版本复核后 → 可通过版本守卫」。
  - **复核是前置完整性条件，不是批准**：确认仍仅人类会话主体（下）；LLM 不得代确认。
- **状态（`cognition.cut.status`）**：`draft` → `confirmed`（冻结，不可变）；`draft` → `abandoned`（未确认草案被放弃）。**不引入** `partially_accepted` 等整体业务终态：三服务结果分别停留在 `cut_dispatch`（基线 §10：可并列展示，不是新的全局业务状态）。

### 2.2 生命周期与状态机（提案）

```
draft ──(用户逐条确认；编辑后须已过 LLM 复核)──▶ confirmed（冻结 payload + digest，不可变）
  │
  └──(放弃)──▶ abandoned

confirmed ─┬─▶ cut_dispatch(kb)    : pending_reservation → reserved → submitted → accepted | discarded | failed
           ├─▶ cut_dispatch(pc)    : 同上（各自独立）
           └─▶ cut_dispatch(projc) : 同上（各自独立）
```

- **确认与分发耦合点**：`confirm(cut_id)` 事务内 = 条件校验（`status = draft` 且 LLM 复核守卫通过）+ 冻结 payload（JCS 字节 + digest）+ 状态 `confirmed` + 插入三条 `cut_dispatch` 行（`pending_reservation`，三服务全量、**不预选、不过滤**，基线 §4）。事务提交后由 worker 推进。
- **确认门**：每个 CUT 逐个确认（基线 §3.2 步骤 3）；LLM/角色/服务不得代为确认；确认 API 只接受人类主体（带用户身份会话），拒绝服务身份/机器 token（对齐 ai-pm 既有确认门口径，如 goal_chat `confirm_goal` 仅显式用户动作可置 `confirmed`）；具体项目角色/权限点映射见 Q-1。
- **分发推进（worker）**：对 `pending_reservation`：生成并持久化 `reservation_key`（同 `(cut, service)` 唯一、首次尝试前落库）→ 调 CUT SDK `reserve` → 持久化 `request_uuid`/`expires_at` → 状态 `reserved` → 调 SDK `submit`（同一冻结字节 + digest）→ ACK → `submitted`。
  - **预留过期**：`reserved` 且 `expires_at < now` → 生成**新** `reservation_key` 重新预留（旧 UUID 作废；对齐 PC 0.1.1 §8.1）。
  - **提交 ACK 未决**：保持 `reserved` 的 `request_uuid` 不变，同 UUID 同 payload 重交；**不得为同一 CUT 发起新预留**（PC 0.1.1 §8.2 F-7）。
  - **临时错误**：`INTERNAL_ERROR/503/超时` 退避重试，**永不转 `failed`**（基线 §7/§8.3）。
  - **并发**：`cut_dispatch` 行以 fencing 三元（`claim_generation` / `lease_token_hash` / `lease_expires_at`）＋持有者身份列 `lease_owner` 保证单个 worker 推进（同 `goal_chat.execution` 既有模式）；`UNIQUE(service, request_uuid)` 兜底。
  - **不设最长停留时限**：`submitted` 可无限期存续（PC 0.1.1 §9.3）；AI-PM 不得因停留时长置 `failed`。
- **回调接收**：按服务分侧字面路由 **`POST /v1/cut/callbacks/kb`、`/v1/cut/callbacks/pc`、`/v1/cut/callbacks/projc`**（`ServiceKind` 枚举白名单映射到三个处理面；不使用路径参数裸拼——AI-MINOR-6）→ 校验服务 JWT（`sub` 在认知服务允许清单，按 service 校验）→ 查 `cut_dispatch(service, request_uuid)`：
  - 命中且无终态：持久化首终态（`terminal_outcome`、`terminal_decided_at`、`terminal_evidence`/`terminal_reason`，条件 UPDATE `WHERE terminal_outcome IS NULL`）→ 追加 `cut_callback_delivery`（`result=recorded`）→ 200 `{"callback_state":"recorded"}`；
  - 命中已有同终态（同 outcome 且证据/原因一致）：幂等 200，**追加** `cut_callback_delivery`（`result=duplicate`），不改 dispatch；
  - 命中但终态不同：409 `CALLBACK_CONFLICT`，不改既有记录，追加 `cut_callback_delivery`（`result=conflict`）；
  - 未命中：404 `CALLBACK_UNKNOWN_REQUEST`，追加 `cut_callback_delivery`（`result=unknown`，`tenant_id` 可空，无 dispatch FK）并暴露诊断告警。
  - `accepted` 时按 service 校验证据字段（KB: `git_commit_sha`+`changed_paths`+`paths_truncated`；PC: + `anchor_kind`/`anchor_id`；ProjC: + `project_id`）；未知字段 → 400；`changed_paths` 在 KB 仅为诊断字段（KB 0.1.1 §5.3：问题条目净化/丢弃并告警，不拒绝 `accepted`）。
- **Task 请求接收**：按服务分侧字面路由 **`POST /v1/cut/task-requests/kb`、`/pc`、`/projc`** → 校验服务 JWT → 计算内容指纹（JCS + SHA-256）→ `(source, source_request_id)` 已存在：同指纹回原 `task_ref`（`task_created=false`，不新建 Task、不复制 Task 状态），异指纹 409 `TASK_REQUEST_CONFLICT`；首次：按 §2.5 解析承接 Project → **同一事务**创建 `delivery.task`（初始 `draft`）+ `cognition.cut_task_request`（`task_id` FK）→ 200 `task_ref` + `task_created=true`；无法解析承接 Project → 403 `AUTHORIZATION_DENIED`（fail-closed，不建 Task、不落映射）。
- **用户/前端面（提案，供评审）**：`GET /v1/pm/cuts`、`GET /v1/pm/cuts/{id}`、`PATCH /v1/pm/cuts/{id}`（仅 `draft`；递增 `draft_revision` 并置 `user_edited_revision`）、`POST /v1/pm/cuts/{id}/llm-review`（内部/编排触发，记录 `llm_reviewed_revision`）、`POST /v1/pm/cuts/{id}/confirm`、`POST /v1/pm/cuts/{id}/abandon`、`POST /v1/pm/cuts`（手工草案；草案导入见 §3.5）。路由前缀与权限模型沿用 ai-pm 既有 `/v1/pm/…` 口径；**最终路径以 WP-B 实现评审为准**。

### 2.3 与 CUT SDK（DEV-TASK-180）的接线

- 分发 worker 调用 `cut-sdk`（`CutClient::reserve` / `submit`）；`Transport` 由 ai-pm 用既有 `reqwest` 实现，`TokenProvider` 接平台 token-service（TB-002/TB-004）。
- SDK 交付前（WP-B 前）：允许以**测试替身 Transport**（同 trait）在测试内驱动，不得手写协议偏离已批准契约（任务 §3 WP-B 已规定）。
- 回调/任务请求的**接收入口**（AI-PM 服务端）是本任务自建 HTTP 路由，不依赖 SDK；SDK 的 `send_callback`/`send_task_request` 供 congition 服务侧使用。

### 2.4 与既有机制的边界

- **不复活** `kb`/`pc`/`projc` schema 与旧快照分析链（`194f2b4` + `0067`；`integration.intake_task` 已随 0067 删除）。现存残留 SQL 引用（如 `crates/pm-ai/src/capability_projection.rs:35-50`、`crates/pm-application/src/visualization/resolver.rs:168-177` 查已删表）不在本任务清理范围（另立小任务，Q-10；本文只登记，不改）。
- **Goal-chat handoff**：`cut_id` 维持 null；本任务不改造 goal-chat 的 handoff / Candidate Intake 通道（Draft 0.2.7 未启用）。目标态（基线 §3.1）中「对话产生 CUT 草案」是长期方向，列入后续任务/§6 Q-7。
- **`ai.cognition_*` / `ai.project_knowledge` 等 `ai` schema 遗留认知表**：不复用、不扩展、不加外键（仅名称近似）；本任务只新增 `cognition` schema。
- **产品/项目访问授权**：CUT 的租户/项目可见性沿用既有授权模型（含 IV-ACCESS-001 的 Product membership + Product–Project 关联口径）；确认权始终归人类用户。

### 2.5 服务发起 Task 的落库模型（AI-MAJOR-1 修订；**Owner 2026-12-28 确认采用选项 a**，DEV-决策-033 D33-4）

**问题**：基线 §11.1 要求服务发起的 Task 请求「首次创建 Task 返回 Task ID；同键同内容返原 ID；异内容拒绝」，但未指定承载表；既有 `delivery.task` 的 `project_id NOT NULL` 与 KB（无 project/product 范围字段）、PC/ProjC（范围字段可选）之间存在缺口；旧 `integration.intake_task` 已删。V0.1 仅给 `task_ref uuid` 无法落库。

**提案（选项 a：承接 Project 解析 + 复用 `delivery.task`）**：

1. **Task 主体仍为 `delivery.task`**（`project_id`/`tenant_id` NOT NULL 等既有约束**不放宽**）；不复活的 intake 表。`task_ref` = `delivery.task.id`；`cognition.cut_task_request.task_id` 为同事务插入的 FK（`task_ref` 恒存在，无「已受理待创建」态）。
2. **承接 Project 解析（按优先级，全部要求同 `tenant_id` 且调用方服务 allowlist 覆盖）**：
   - ① 请求显式 `project_id`（仅 ProjC 提供）→ 必须存在且同租户；
   - ② 请求 `product_id`（仅 PC 提供）→ 经 `(tenant_id, product_id)` 默认承接 Project 映射解析；
   - ③ `(tenant_id, service)` 默认承接 Project 配置（KB 无范围字段时走此层；与认知服务 allowlist/RBAC **同一配置面**，Q-8/Q-11）；
   - 均无匹配或配置缺失 → **403 `AUTHORIZATION_DENIED`（fail-closed）**：不创建 Task、不写映射、不返回 `task_ref`。
3. **Task 初始态与承接**：新建 `delivery.task.status = 'draft'`；**不自动 assign、不自动派执行器**；assignee/角色/推进由承接 Project 的既有 Task 流程决定。幂等重放只回原 `task_ref`，**不把 Task 状态复制/回写给调用方**（KB V1 §6.1 不复制 Task 状态；状态查询另议）。
4. **承接 Project 默认配置**（**Owner 2026-12-28 裁决，DEV-决策-033 D33-4**）：并入 Q-8「服务 × 租户」配置模型（同认知服务 allowlist/RBAC 配置面）；管理面 / 管理员 UI 的有无与形态随 WP-B 设计评审确认，评审前不得默认为已有。

## 3. 「AI 团队认知角色 + 源码分析 → CUT 草案」设计

### 3.1 角色选型（提案）

13 角色目录中与认知相关的三个角色（`product_cognition` / `project_cognition` / `knowledge_manager`，目录 §3.2，均在 P0）起点不同：

| 角色 | 目录职责 | 在本设计中的定位 |
|---|---|---|
| `project_cognition`（Project Cognition Analyst，P0） | 项目技术认知分析 | **MVP 主角色**：对仓库源码/提交做只读分析，产出带证据的 CUT 草案（技术认知、架构、工程约定类） |
| `product_cognition`（Product Cognition Analyst，P0） | 产品认知分析 | 第二角色（可选，同一管线）：分析产品相关材料与源码映射，产出产品认知类 CUT 草案 |
| `knowledge_manager`（Knowledge Manager，P0） | 知识整理与维护协调 | 不承担源码分析执行；可作为草案整理/去重的协调角色（后续） |

- **推荐 MVP 只启用 `project_cognition` 一个角色**（先让一条链路跑通并有端到端证据）；`product_cognition` 同管线可后续开启。
- **category 归属建议（评审建议采纳方向）**：`project_cognition = knowledge`；`product_cognition = product`；`knowledge_manager = knowledge`（8 枚举中无 cognition 类，`knowledge`「项目知识管理」最贴近；`architecture` 会混淆认知生产与架构决策；最终归 Owner，Q-2）。
- **角色接入（WP-C；AI-MAJOR-4 修订）**：新增 `role_key = "project_cognition"` 需**同时**完成：
  1. 迁移新增 `ai.ai_role_template` 行（`name`、`category`（建议 `knowledge`）、`is_system=true`、`default_definition jsonb` 含身份/职责/输入输出契约）并扩展 `AI_ROLE_TEMPLATE_SEED_KEYS`（`crates/pm-domain/src/ai_role.rs:59-65`）；不改既有 5 个种子与已存在的 `goal_chat_member_*` 行（`ai_role_template` 层仅 `UNIQUE(role_key)` + `category` 8 枚举 CHECK）；
  2. **下游 role_key 词表审计与扩展**：`ai.team_llm_model_policy_role_key_check`、`ai.project_ai_model_override_role_key_check`（最新定义 `0083:11-23`）不含 `project_cognition`——若执行链会为该角色解析模型策略/覆盖，WP-C 迁移必须同批扩展两个 CHECK（或显式证明该角色永远只走 `general` 回退且不写逐角色策略行，并在测试中断言）；
  3. **项目引导与回填**：`ensure_project_ai_roles`（`crates/pm-application/src/ai_roles.rs:261-287`）按种子清单为项目幂等创建角色，新增模板行**不会自动回填既有项目**——WP-C 须决定懒补齐（项目访问时 ensure）或一次性回填迁移，并测试既有项目可见新角色；
  4. **`default_definition` 内容与执行链衔接**：职责/提示词/输出契约按 DEV-TASK-168 成员组装链（成员=职责契约+提示词）对齐，工作量主要在定义内容而非约束本身。
  - WP-C 任务清单须显式列出上述 4 项及其迁移/兼容测试（§5）。

### 3.2 执行载体（提案）

| 候选 | 说明 | 取舍 |
|---|---|---|
| A. 项目 AI 团队 Task 执行（**推荐**） | 由用户/项目团队向 `project_cognition` 发起一个「源码分析任务」（Task），复用现有 Task 执行 / AI 团队成员执行链（`ai.project_agent_member`、`ai.ai_executor_capability` 解析口径不变）；分析范围（repo + ref/commit range）由任务输入限定 | 复用现成执行/权限/审计；产出物走「任务输出 → 草案导入」；**执行侧代码读取路径须先在 WP-C 设计闭环**（见下） |
| B. Goal-chat 成员讨论产出 | 在 goal-chat 会话中由认知角色发言产出候选 | 与 Candidate Intake 未启用、goal-chat 迁移窗口冲突；后续再议（Q-7） |
| C. 独立定时扫描作业 | 周期性扫仓库变更自动产草案 | 需要新的调度/授权面；V1 不做（易产生无主草案） |

- **推荐 A**：分析以 Task 为载体，**人力触发**（用户发起）；`project_cognition` 角色对仓库**只读**、不回写源码。
- **执行载体裁决（Owner 2026-12-28，DEV-决策-033 D33-3）：采用选项 (a)**——由 `ai-pm-worker` 侧使用 ai-pm 既有后端只读仓库能力（`git_access`/`repo_facts`）+ 每成员独立 LLM 调用（与 DEV-TASK-168 每成员独立 LLM 调用链一致）完成源码分析并产出草案；**不采用** (b) 经 `idevance-mcp` 暴露仓库工具；外部 Harness 不承担源码分析。
  - **已核验的能力事实**：实测 `git_access.rs`（只读 git 子进程：ls-remote/clone/log/show/ls-tree，临时密钥用完即删）/`repo_facts.rs` 位于 `pm-application`，被 project_import/delivery/review 等**后端模块**使用；`crates/pm-mcp` 内**未暴露** `repo_facts`/`git_access`/文件读取工具（0 命中）；Harness 侧能力与仓库克隆凭据不在本仓、未核验，按 AGENTS §2 执行边界 Runner 不转发业务任务。
  - **WP-C 设计闭环要求（授权后）**：在 worker 侧执行路径上补只读边界、凭据临时化/用完即删、审计与失败处理设计及测试；不得把「沿用既有代码读取工具」当作已证实能力。
- **输入契约（草案）**：`{repo_id, project_id, scope:{kind:"ref_range"|"head"|"paths", …}, focus?: "architecture"|"conventions"|"decisions"|"all"}`；由发起人填写/选择，缺省 = 仓库默认分支当前 HEAD。
- **输出契约（草案）**：执行结束时提交「CUT 草案候选 JSON」（每项含 §4 payload 字段 + `evidence[]`）；AI-PM 在接收时按 §3.3 校验后写入 `cognition.cut`（`status = draft`，`source_kind = source_analysis`，`source_ref = {task_id, execution_id}`）。
- **不自动确认**：草案仅进入待确认队列，必须由用户逐条确认（§2.2）。

### 3.3 证据约束（可核验、不得虚构）（AI-MINOR-2 修订）

- 每条 evidence 必须给出可机械核验的定位：`repo_id`（或仓标识）+ `commit_sha`（`sha1:`/`sha256:` 前缀的完整 OID）+ `path` + `line_start`/`line_end`（1-based，闭区间）+ 可选 `quote_sha256`（`sha256:<64 hex>`）。
- **`quote_sha256` 规范化定义（消除 CRLF 假 mismatch）**：以 `git show <commit>:<path>` 的 **blob 原始字节**为准，按 `\n`（0x0A）切行，**行尾换行符不计入行文本**（`\r` 保留在 blob 原始字节中，不做 CRLF→LF 归一，不 trim 首尾空白）；`quote_sha256` = 将 `line_start..=line_end` 各行按 `\n` 连接（**不含末尾换行**）所得字节的 SHA-256 十六进制小写。规范化口径随 golden vectors 固化（WP-C）。
- **校验状态（五态，区分确定性内容不符与基础设施/可恢复错误）**：`unverified`（未校验）→ `verified` / `mismatch`（**确定性内容不符**：commit/path 存在且可读但 quote 摘要或行范围不符——即行越界且已成功读取文件）/ `unverifiable`（**当前不可核验**：commit/path 不存在或仓库不可读，可能因仓库未同步/凭据/权限——可重试、可因 ref 更新后重试）/ `error`（**基础设施/临时错误**：git 子进程失败、超时、网络——可重试）；`verify_reason` 记录原因码（`commit_not_found`/`path_not_found`/`line_out_of_range`/`quote_mismatch`/`git_error`/`timeout`/`repo_not_synced` 等）。`unverifiable`/`error` 类可自动重试或由人工重新触发。
- **确认门阻断规则**：`mismatch` **阻断确认**（确定性内容不符，必须先修正证据或删除该条）；`unverifiable`/`error` 不直接阻断但确认页显式提示并允许重试核验；`unverified` 不允许直接确认。人类若坚持确认（基线保留用户最终决定权），须走**显式 override** 并写审计（`cut_event` 记录原因/操作者/时间），override 仅对确定性 `mismatch` 可用或按 Owner 裁定放宽（Q-4）。
- 事实边界：分析结论只能引用可核验证据；无法核验的主张必须标注为「推断/待确认」，不得冒充源码事实（对齐旧 snapshot 分析的 evidence 过滤教训）。
- 证据不得包含凭据/密钥/环境绝对地址（D15-4 同款纪律）。

### 3.4 用户确认门（草案）

- 待确认列表展示：草案标题、摘要、正文、证据（可跳转 repo@commit 的路径/行，附证据校验状态）、关联需求/CUT、来源（分析任务/执行）、当前 `draft_revision` 与 LLM 复核状态。
- 确认操作：逐条（每 CUT 一次确认）；确认动作（§2.2 事务）先校验 LLM 复核守卫（编辑后未复核 → 409 拒，提示先复核），再触发冻结 + digest 计算 + 三服务分发。
- **LLM 复核守卫（强制）**：用户编辑草案 → `draft_revision+1`、`user_edited_revision=draft_revision` → 须由 LLM 对当前版本复核（写入 `llm_reviewed_revision=当前 draft_revision` 与影响/冲突说明）后，confirm 的条件 UPDATE 才允许通过；复核后任何再次编辑都会使复核版本落后而重新触发守卫（基线 §3.2 步骤 4「edits do not bypass review」）；LLM 不代确认，确认仍仅人类会话主体。

### 3.5 草案创建入口（提案）

1. **源码分析导入**（本任务新增）：`POST /v1/pm/cuts/import`（或内部调用）——接收 `project_cognition` 任务产出的候选 JSON；校验 schema + 证据；写 `draft`（`source_kind=source_analysis`）。
2. **手工创建**：`POST /v1/pm/cuts`（用户/LLM 在会话中整理）。
3. **后续**：Goal-chat / Candidate Intake 通道（不在本任务，Q-7）。
- 三入口一律只写 `draft`、不自动确认；入口写入后经同一守卫与确认门。

## 4. 跨边界议题 AMP-1：CUT payload 内容模型候选文本（未冻结）

> **状态更新（2026-12-28，DEV-决策-034 D34-4）：** 本节候选文本已按 Owner 裁决冻结为 **AMP-1 CUT payload 内容模型 V1.0**，规范条款见 `protocol/CUT-PROTOCOL-BASELINE-V1.md` §15（含 AMP-MINOR 1–4 补齐）。本节保留为设计基线历史文本；规范效力以 CUT 基线 §15 为准，三服务域内处理可按 AMP-1 实现。

> PC 0.1.1 §14 Q-3 / ProjC 0.1.0 §14 Q-3 / KB 0.1.1 §14 Q-3 均把「payload 必备字段（至少 `cut_id`、租户上下文约定、正文结构、来源溯源字段）」列为跨边界未决项（AMP-1）。下面给出**候选文本**，供 CUT 基线修订提案评审；**未冻结前三服务不得据此实现域内处理**。规范化口径沿用 PC 0.1.1 §5.6（RFC 8785 JCS、无前缀 `sha256:`、≤ 1 MiB）＋建模级规则「标识符与时间戳一律字符串」。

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
- **AMP-MINOR 补齐（DEV-REVIEW-149，随 Q-5 一并走基线修订）**：
  1. **创建/确认主体字段不入跨服务 payload（默认提议）**：`created_by`/`confirmed_by`/确认记录归 AI-PM 本地（`cognition.cut`），不跨服务暴露；若未来入 payload 须遵守「CUT 确认不迁移人类权限/不得冒充人类」；本候选维持不入。
  2. **`tenant_id` 双来源一致性**：线路信封（预留/提交/Task 请求）的 `tenant_id` 为**传输权威**；payload 内 `tenant_id` 若保留仅作内容留痕，提交时 AI-PM 校验二者相等（不等则不提交/不冻结）；AMP-1 评审可决定是否从 payload 移除重复项。
  3. **`source.kind` 与基线 §3.1 的映射**：`source_analysis` = 基线「Task 执行完成验收」的来源的认知分析子类型；`discovery` = 基线「engineering discoveries」；`conversation`/`task`/`human`/`engineering` 对应基线「对话 / Task / 人工 / 重要技术环境变化」；扩展关系与命名在 AMP-1 显式声明，不得当作基线已冻结枚举。
  4. **命名与写入者**：`evidence.repo`/`commit` 对应库表 `repo_id`/`commit_sha`（AMP-1 冻结时统一命名或显式映射）；`frozen_at` 由 AI-PM 在 confirm 冻结时写入（与 `frozen_payload` 一致）；`quote_sha256` 规范化口径同 §3.3。

## 5. 测试与验收基线（面向 WP-B / WP-C）

- **WP-B（CUT 领域与分发）**：迁移（开工按 main 实际最大编号 ≥ `0084`）；`draft → confirmed` 冻结不可变（条件 UPDATE/触发器测试）；**LLM 复核守卫**：编辑后未复核 → confirm 拒；复核后再编辑 → 守卫重新生效且旧版本复核不得确认新版本（confirm 严格校验 `llm_reviewed_revision = draft_revision`）；角色/系统刷新或导入更新递增 `draft_revision` 并使旧复核失效 → 拒，对新版本复核后方可通过；复核与确认主体分离（服务/机器 token 确认被拒）；`confirm` 事务插入三 dispatch 行且不预选；预留幂等/过期重预留/ACK 未决不新预留（测试替身 Transport 驱动）；回调路径：命中无终态 recorded / 同终态 duplicate（**追加 delivery 日志**）/ 异终态 409 + 追加 / 未命中 404 + 追加 `unknown`（无 FK 不崩）；`cut_dispatch` 条件 UPDATE 并发下首终态唯一；Task 请求：首建（`delivery.task` draft + 映射同事务）/ 同键同指纹回原 `task_ref` 不复制状态 / 异指纹 409 / 承接 Project 解析失败 403 fail-closed 不建 Task；长期 `submitted` 不转 `failed`；并发领取 fencing；租户隔离（每表 `tenant_id`）。
- **WP-C（角色 + 源码分析）**：`project_cognition` 模板行 + `AI_ROLE_TEMPLATE_SEED_KEYS` + 两个下游 role_key CHECK 扩展（或显式 general 回退断言）+ `ensure_project_ai_roles` 补齐/回填测试；执行载体选定（worker 侧分析 vs MCP 工具暴露）的设计闭环证据；分析任务产出草案导入（schema 校验 + evidence 五态校验 + quote 规范化 golden vectors（LF/CRLF）+ `mismatch` 阻断 + `unverifiable/error` 可重试 + 人类 override 审计）；端到端演示（≥1 个真实仓库 commit 的证据可回查）；不自动确认（草案状态恒 `draft`）。
- **跨仓契约**：wire 字段与 PC 0.1.1 / ProjC 0.1.0 / KB 0.1.1（批准后）逐条对齐；KB 未批准前可用契约替身验证但不得称已联调。

## 6. 未决问题（交独立评审 / Owner）

| ID | 问题 | 建议 / 推荐 | 阻塞 |
|---|---|---|---:|
| Q-1 | CUT 草案的可见/确认权限模型（谁能确认：项目成员？Owner？） | 沿用既有项目/租户授权（含 IV-ACCESS-001 口径）；确认仅人类主体；WP-B 须把「谁能确认」映射到具体项目角色/权限点，并落实 LLM 复核守卫 | WP-B 前 |
| Q-2 | `project_cognition` 的 `ai_role_template.category` 归属及 `default_definition` 内容；下游 role_key CHECK/策略表/项目引导如何扩展 | 评审建议：`project_cognition = knowledge`（`product_cognition = product`、`knowledge_manager = knowledge`）；WP-C 迁移审计并扩展 `ai.team_llm_model_policy_role_key_check` / `ai.project_ai_model_override_role_key_check`，处理 `ensure_project_ai_roles` 既有项目回填，`default_definition` 对齐 DEV-TASK-168 成员组装链 | WP-C 前 |
| Q-3 | 角色执行载体选择（§3.2 选 A：项目 AI 团队 Task 执行，但仓库读取工具暴露存在缺口） | **已决（Owner 2026-12-28，DEV-决策-033 D33-3）**：采用 (a) ai-pm worker 侧用 `git_access`/`repo_facts` + 每成员独立 LLM 完成分析；不采用 (b) pm-mcp 暴露；外部 Harness 不承担。WP-C（授权后）补只读边界/凭据临时化/审计/测试设计闭环 | 已解除（WP-C 设计补全） |
| Q-4 | 证据校验失败的分类与处置：确定性 mismatch 阻断 vs 告警 | 评审后收敛：`mismatch`（确定性内容/quote 不符）默认阻断确认；`unverifiable`/`error`（不可核验/基础设施）不阻断但可重试并可显式提示；`unverified` 不得确认；人类显式 override 须写审计；quote 规范化按 §3.3（blob 原始字节、\n 切行、不归一 CRLF） | WP-C 前 |
| Q-5 | AMP-1 内容模型（§4）能否按候选冻结；`evidence`/`relations` 字段命名与 AMP-MINOR 4 项（主体字段、tenant 双来源、source 映射、命名/frozen_at/quote 规范化） | **已决（Owner 2026-12-28，DEV-决策-034 D34-4）**：按 §4 候选文本 + AMP-MINOR 1–4 冻结为 AMP-1 V1.0，规范条款见 `protocol/CUT-PROTOCOL-BASELINE-V1.md` §15 | 已解除 |
| Q-6 | 迁移编号（master 最新 `0083`；`0082_team_application.sql` 由 DEV-TASK-156 的 `3bf5ffe183531c852fc29d4c226aebec1b787a6f` 引入、`0083_goal_chat_member_collaboration.sql` 由 DEV-TASK-168 D30 的 `f4b990cc668b1918fd3d4ef799e715e163dd7591` 引入，均已在 `05cbe10f`；PR #88 仅改 `team_llm_catalog` 两文件） | 开工时按 main 实际最大编号续取（建议 ≥ `0084`） | WP-B 前 |
| Q-7 | Goal-chat / Candidate Intake 何时接入 CUT 草案通道 | 本任务不接；另立任务；维持 handoff `cut_id` null | 否 |
| Q-8 | AI-PM 侧认知服务调用方允许清单/RBAC（同 KB Q-5） | 与 KB Q-5 合并为同一「服务 × 租户」配置模型（含承接 Project 默认配置面，见 Q-11）；WP-B 前定 | WP-B 前 |
| Q-9 | `cognition` schema 命名与是否复用 `ai` schema | 推荐新 `cognition` schema（不复活旧 schema）；显式声明与 `ai.cognition_run`/`ai.cognition_item`/`ai.project_knowledge` 无复用/无外键 | WP-B 前 |
| Q-10 | 残留 SQL 引用（`capability_projection.rs`、`visualization/resolver.rs` 查已删表）是否另立任务清理 | 另立小任务并登记任务号；先确认是否仍在编译模块树或有运行时调用（死代码则删除更直接）；不纳入 DEV-TASK-181 | 否 |
| Q-11 | **服务发起 Task 的承接 Project 解析**（AI-MAJOR-1）：`delivery.task.project_id NOT NULL` 与 KB 无范围字段/PC/ProjC 可选范围字段的缺口 | **已决（Owner 2026-12-28，DEV-决策-033 D33-4）**：采用 §2.5 选项 a——Task 主体复用 `delivery.task`（不放宽约束）；显式 `project_id` > `product_id` 映射 > `(tenant, service)` 默认承接 Project 配置；无匹配 fail-closed 403；初始态 `draft` 不自动派发；默认配置并入 Q-8「服务 × 租户」配置模型，管理面/管理员 UI 形态随 WP-B 设计评审确认 | 已解除（管理面细节随 WP-B 设计评审） |

## 7. 交付与评审提示

- 本文（V0.2）与 `CUT-客户端SDK-设计说明-V0.2.md`（DEV-TASK-180 WP-A，**Owner 已接受为设计基线**，[DEV-决策-033](../../docs/开发/决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md) D33-2）、`protocol/IVP-AI-PM-KB-CUT-001.md`（**Approved 0.1.1**，2026-12-28 Owner 批准，DEV-决策-033 D33-1）为同批 WP-A 产出；**V0.1 已由独立评审 DEV-REVIEW-149 评审**（报告 `result/DEV-TASK-180/DEV-REVIEW-149-独立评审报告-2026-12-28.md`：KB-CUT 与 SDK 为 APPROVE WITH CHANGES，本文为 CHANGES REQUIRED）→ 修订轮 1 → **DEV-REVIEW-150 定向复核**（KB-CUT/SDK APPROVE；本文 CHANGES REQUIRED）→ 判后**定向修订轮 2**（`81e553cf` + `03b6cef8` + `102c1890`）；修正 DEV-REVIEW-151 新发现 AI-MINOR-151-1（标题修订轮、本节配套协议状态陈旧描述）→ 独立评审方重读最终 blob 确认（DEV-REVIEW-152：APPROVE — FINAL BLOB CONFIRMED，目标 blob `d3490b00`）→ **2026-12-28 Owner 正式批准为设计基线（DEV-决策-034 D34-2）**。
- 批准不等于实现授权：V0.2 批准 ≠ WP-B/WP-C 实现授权；WP-B/WP-C 实施授权已于同日由 DEV-决策-034 D34-3 另行登记（仅实现分支 + Draft PR，不合并、不部署，D34-5）。三服务共用同一套 CUT 通信机制，差异仅在收到 CUT 后的域内处理（D34-1）；AMP-1 已按 D34-4 冻结（CUT 基线 §15）。

## 8. 变更历史

| 版本 | 日期 | 变更 | 状态 |
|---|---|---|---|
| V0.1 | 2026-12-28 | 初始设计候选（DEV-TASK-181 WP-A）：CUT 领域对象与生命周期、分发/回调/Task 请求、认知角色选型与源码分析出草案、AMP-1 payload 候选、未决问题 | Draft；经独立评审 DEV-REVIEW-149（CHANGES REQUIRED，4 MAJOR / 6 MINOR；原文件 `CUT-创建分发与认知角色源码分析-设计候选-V0.1.md` 已被本版取代） |
| V0.2 | 2026-12-28 | 按 DEV-REVIEW-149 修订轮 1：① AI-MAJOR-1——新增 §2.5 服务发起 Task 落库模型（复用 `delivery.task`、承接 Project 三级解析、fail-closed 403、初始 `draft`、同事务 FK），`cut_task_request` 增 `tenant_id`/`task_id`/`resolved_project_id` 与 Q-11；② AI-MAJOR-2——拆分为 `cut_dispatch` 条件 UPDATE 首终态（+终态 CHECK）与追加式 `cognition.cut_callback_delivery`（含 duplicate/conflict/unknown、无 FK）并改写回调接收流程；③ AI-MAJOR-3——`cut` 增 `draft_revision`/`user_edited_revision`/`llm_reviewed_revision`/`llm_reviewed_at` 与 confirm 条件守卫 + 测试；④ AI-MAJOR-4——§1/§3.1 补下游 role_key CHECK、`ensure_project_ai_roles` 回填、`default_definition` 载体与 WP-C 4 项清单；⑤ AI-MINOR-1——各表显式 `tenant_id`；⑥ AI-MINOR-2——证据五态（`mismatch`/`unverifiable`/`error`）+ `verify_reason` + quote 规范化与 override 审计；⑦ AI-MINOR-3——执行载体能力缺口与二选一；⑧ AI-MINOR-4——事实归因纠正（s45:381、f4b990cc、0001:3542-3546、fencing 三元）；⑨ AI-MINOR-5——`cut_relation` 禁自关联/方向、`cut_requirement` 承接表与同租户、`cut_evidence.kind` CHECK；⑩ AI-MINOR-6——回调/Task 请求分侧字面路由 + 枚举白名单；⑪ AMP-MINOR 1–4 写入 §4；⑫ Q-1…Q-11 按评审建议收敛 | Draft；修订轮 1 完成，待独立评审方定向复核 + Owner 批准；DEV-REVIEW-150 定向修订：确认守卫严格绑定 `llm_reviewed_revision = draft_revision`，所有草案内容变更递增 `draft_revision`；`unable` 更正为 `unverifiable`；分别归因 0082（DEV-TASK-156 / `3bf5ffe183531c852fc29d4c226aebec1b787a6f`）与 0083（DEV-TASK-168 / `f4b990cc668b1918fd3d4ef799e715e163dd7591`）；补：`llm_reviewed_revision <= draft_revision` 一致性 CHECK、WP-B 守卫测试用例（旧复核不得确认新版本/刷新递增即失效）、Q-6 迁移归因同步 | Draft；DEV-REVIEW-150 复核后定向修订轮 2 完成 |
| — | 2026-12-28 | **定向修订轮 2**（DEV-REVIEW-150 判后）：① confirm 条件守卫与 `confirmed` 行 CHECK 严格改为 `llm_reviewed_revision = draft_revision`；任何草案内容变更（人类编辑/角色与系统刷新/导入）递增 `draft_revision` 并使旧复核失效；加 `llm_reviewed_revision <= draft_revision` 一致性 CHECK；§5 WP-B 测试补「旧复核不得确认新版本」；② §3.3 `unable` → `unverifiable`；③ 迁移归因分开：0082 = DEV-TASK-156 `3bf5ffe1`、0083 = DEV-TASK-168 `f4b990cc`（§1 与 §6 Q-6）；④ **Owner 裁决记录（[DEV-决策-033](../../docs/开发/决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md)）**：Q-3 执行载体采用 (a) ai-pm worker 侧 `git_access`/`repo_facts` + 每成员独立 LLM（§3.2）；Q-11 承接 Project 采用 §2.5 选项 a、默认配置并入 Q-8「服务 × 租户」配置模型、管理面随 WP-B 设计评审（§2.5/§6） | Draft；待独立评审方**短轮复核**（AI-MAJOR-3 严格版本守卫 + `unverifiable` + 0082/0083 归因 + Q-3/Q-11 记录）+ Owner 批准；不构成实现授权 |
| — | 2026-12-28 | **DEV-REVIEW-151 新发现 AI-MINOR-151-1 修正**：标题修订轮 1→2；§7 配套协议状态更新（`IVP-AI-PM-KB-CUT-001` = Approved 0.1.1；SDK V0.2 = Owner 已接受设计基线）；状态头与 §7 记录复核结果；不改设计语义或协议正文 | Draft；三项定向修订 CLOSED；待独立评审方确认最终 blob 后报 Owner 批准 |
| — | 2026-12-28 | **Owner 正式批准为设计基线（DEV-决策-034 D34-2）**：依据 DEV-REVIEW-152 对最终候选 blob `d3490b001b8cc8a04d87899b21025d26c2e0e568` 的 APPROVE 确认；同步确认三服务共用同一套 CUT 通信机制、差异仅在域内处理（D34-1）；本行仅更新状态头、§7、§8 与索引，设计正文与守卫语义未改。批准 ≠ 实现授权（D34-3 实施授权范围另行登记） | **已批准设计基线（DESIGN BASELINE APPROVED）**；WP-B/WP-C 实现须另行授权；AMP-1 仍未冻结 |
| — | 2026-12-28 | **实施授权与 AMP-1 冻结（DEV-决策-034 D34-3/D34-4/D34-5）**：授权 ai-pm WP-B+WP-C 与 congition WP-B/WP-C/WP-E 实现（WP-D 先做 KB 服务设计），仅实现分支 + Draft PR，不合并、不部署；§4 候选文本冻结为 AMP-1 V1.0（规范条款 `protocol/CUT-PROTOCOL-BASELINE-V1.md` §15），§4 加状态更新注记、Q-5 标记已决；设计语义未改 | **已批准设计基线**；WP-B/WP-C 实现已授权（不合并、不部署）；AMP-1 已冻结 V1.0 |