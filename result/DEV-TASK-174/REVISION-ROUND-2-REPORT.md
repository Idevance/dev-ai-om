# DEV-TASK-174 — 修订轮 2 报告（B1 / B2 / B3）

- 任务：[DEV-TASK-174 — HCI-01 V0.4 实现就绪设计：物理模型、API 与 UI 契约收敛](../../docs/开发/任务/DEV-TASK-174-HCI-01-V0.4实现就绪设计-物理模型API与UI契约.md)
- 复核来源：项目控制会话对修订轮 1 的直接复审结论 **NEEDS REVISION**（仅三个阻塞：B1、B2、B3；不重新设计系统，不修改 HCI-01 V0.4 已接受语义，不重新打开修订轮 1 已通过项）
- 日期：2026-12-27
- **最终状态**：**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**（不自行宣布 PASS / ACCEPT / COMPLETED；不要求另行安排独立评审，由项目控制会话直接进行第二轮复审）

## 0. 基线与提交记录

| 项 | 值 |
|---|---|
| 修订轮 1 最终提交（任务书指定） | `faf20d4388a34e9b60237fcf3d7b7098b852e667` |
| 本轮实际基线 SHA（开始时 `origin/main`） | **`2bdf78726055d0568fd07983f67e54baabd70cd4`** |
| 基线核验 | `git fetch origin` 后 `origin/main=2bdf7872`；`git merge-base --is-ancestor faf20d43 origin/main` 成功（修订轮 1 已在当前主线历史中）；`result/DEV-TASK-174/` 原 13 文件与 `faf20d43` 零漂移；主工作区 `C:\projects\idevance\dev-ai-om` 被另一会话占用（`docs/dev-task-170-auth-session-remediation`，工作区干净），本轮改用独立 worktree（分支 `main`），无覆盖/回退其他任务提交 |
| 修订内容提交链（自基线起） | `43c2d644faaccd46360ac8d357e1e083281e8f96`（迁移 SQL + 物理模型）→ `c89b4ce28eaf4e8a6d3f6b4940121e62abe420f8`（HTTP / UI / IVP）→ `57e47fd20c8b91c40588ee82022f98f7a0282bc2`（修订候选 / 冲突矩阵 / 追溯矩阵）→ `7ab142c12531e06994aef23a8fa7219885d38c89`（任务拆分 / README / 执行报告附记） |
| Rebase 记录 | 首次提交（原链 `48cbe927→390ee6cf→be1a8ae5→01c4e487`）后 `git fetch origin` 发现主线前进至 `1994eacb`（5 提交：DEV-TASK-170 记录 + DEV-TASK-178 登记/调整，均不触碰 `result/DEV-TASK-174/`）；已 `git rebase origin/main` 零冲突变基到 `1994eacb` 后重新核验，上表为变基后的最终 SHA；变基未覆盖/回退其他任务任何提交 |
| 本报告提交 | 紧随上述链的单一提交（新增并定稿本文件，即交付链最终 HEAD）；**最终 HEAD SHA 以 `git log -1` 与该提交为准**（提交哈希无法在自身内容中自包含；修订内容提交末端完整 SHA = `7ab142c12531e06994aef23a8fa7219885d38c89`）。 |

### 0.1 修改文件清单（全部位于 `result/DEV-TASK-174/`）

| 文件 | 变更 |
|---|---|
| `MIGRATION-0084-0085-EXECUTABLE-SQL.md` | **新增**：阶段 A（0084 准备）完整 DDL、阶段 B Owner 分诊 runbook、阶段 C（0085 正式迁移）S0–S12 完整 DDL/DML、阶段 D 后核验 SQL、§5 顺序依赖核对表 |
| `BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md` | 重写为修订轮 2：PM-3（状态/形状 CHECK 修正 + `client_request_id` + `legacy_inactive` 规则）、PM-4（timeline_entry 锚定）、PM-5（新 DDL、`sequence`、延迟复合 FK）、**新增 PM-15 统一时间线登记表**、PM-6（归一化源 Discussion）、PM-12（取号事务）、PM-13（FK 列修正）、PM-14（并发矩阵 + BT-CONC-09/10）、§4 两阶段迁移/断言/分诊/恢复/BT-MIG-01…11 |
| `HTTP-API-CONTRACT-CANDIDATE.md` | §3.1 统一时间线游标编码/解码（`{v,d,s,k}`）、kind 过滤、`has_more`、`invalid_cursor`、`invalid_limit`；§3.2/3.3/3.4 同步 `sequence`/`legacy_inactive`；§4 错误码；§5 幂等/并发/读取行；§6/§7 术语同步 |
| `UI-INTERACTION-SPEC-V2.0-CANDIDATE.md` | §5.1 分页/过滤/刷新/并发新增/重复游标；§5.2 字段 `sequence` 与 `legacy_inactive` 来源展示；§13 状态表；新增 AC-UI-221/222 |
| `V04-REVISION-CANDIDATES.md` | §A Subject/SubjectDiscussion/Message/Reference；§B §2.2/§3/§4/§5 统一时间线登记表、`legacy_inactive`、`sequence` 与游标语义 |
| `V04-CONFLICT-MATRIX.md` | 头部；§2 OQ-02 落点；§3 U-5（两阶段迁移与逐行 Owner 分诊）/U-6；新增 §6 修订轮 2 附记（不改 R1–R8 / U-1…U-6 分类） |
| `TRACEABILITY-MATRIX-OQ-I-AC.md` | 头部、元素代号（PM-15）、I-03；§6 R1/R2/R5/R6 更新；新增 §7（BT-MIG-01…11、BT-TL-01…11、CT-TL-01、FT-TL-01、FT-LI-01；全部「已定义、尚未执行」） |
| `FOLLOWUP-TASK-DECOMPOSITION.md` | 176/177 文件边界/拆片/验收/禁止项（两阶段 0084+0085、分诊 runbook、统一时间线登记表、BT-MIG/BT-TL、`invalid_cursor`、AC-UI-221/222）；Owner 决策点 2；§3 升级执行阶段；176/177 仍仅为候选号，未登记/未激活 |
| `IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md` | timeline 路由（游标编码/解码、kind 绑定、`invalid_cursor`）、`ReferenceView.sequence`、`legacy_inactive`、不变式（数据库级跨类型唯一/1:1/无失效态） |
| `README.md` | 状态、修订轮 2 基线/说明、Artifacts 表（新增 2 行并更新 8 行） |
| `EXECUTION-REPORT-2026-12-27.md` | 追加 §12 修订轮 2 附记 |
| `REVISION-ROUND-2-REPORT.md` | **新增**：本报告 |
| `REVISION-ROUND-1-REPORT.md`、`SOURCE-AUDIT-BASELINES-2026-12-27.md`、`DISPATCH-PROMPT.md` | 不改（历史证据/来源记录保持原样） |

## 1. B1 修复 — Root Subject 迁移顺序（可执行 DDL/DML）

**原缺陷**：修订轮 1 §4.4 中 S4 已使用 `legacy_root_subject_id` 与 `derived_from_subject_id`，但该列 S9 才创建/改名，SQL 顺序不可执行。

**修复**（完整 SQL 见 [MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md) §3）：

1. **迁移身份**：阶段 A = `migrations/0084_goal_chat_inactive_triage_prep.sql`（独立事务提交，旧 schema/旧 CHECK/旧应用读写零变化）；阶段 C = `migrations/0085_goal_chat_v04_discussion_model.sql`（单事务，即任务书称谓的正式 Migration 0084；编号顺延原因：阶段 A 必须在正式迁移回滚后保留且 sqlx 版本号须纯数字）。0085 内不做半事务 DDL：全部 DDL+DML 在同一事务，失败整体回滚。
2. **0085 步骤顺序（S0–S12）**：
   - **S0**：G-0 schema 版本、G-1 静止（无 queued/running execution、非终态 cognition_refresh / member_assignment）、G-2 分诊完备（见 §2）、快照临时表（root 计数、message 计数、execution 计数、output 计数/owner 签名、activation/refresh 计数）。
   - **S1（只建新对象与可空列，不改旧数据形态）**：`goal_discussion`、`subject_discussion`、`subject_legacy_root`、`legacy_subject_domain_object_activation`、`legacy_cognition_refresh`（`LIKE ... INCLUDING DEFAULTS INCLUDING CONSTRAINTS INCLUDING INDEXES`，不复制 FK）、`discussion_timeline_entry`、`context_reference`（含双向延迟 FK/唯一键/CHECK/索引）；对 `goal_chat`、`subject`、`message`、`execution`、`output` 全部 ADD COLUMN（此时均可空）。
   - **S2**：回填 `goal_discussion`（每旧 `main_conversation` 一行、沿用 id、`next_sequence` 置 0 待 S4 重算）、`subject_discussion`（每个非 root Subject 一行 active）。
   - **S3（旧列名 → 新列名切换时点）**：
     1. `ALTER TABLE goal_chat.subject RENAME COLUMN parent_subject_id TO derived_from_subject_id` + 约束/索引更名（**改名先于任何新名使用**）；
     2. DROP 旧 fork 列/约束/索引（`fork_message_id`、`fk_subject_fork_message_same_goal_chat`、`chk_subject_parent_fork_pair`、`uq_subject_single_root`）与旧状态 CHECK `chk_subject_status`；
     3. 建 `legacy_root_subject_id` FK（此时全 NULL，通过）；
     4. root 行复制进 `subject_legacy_root`，其 activation/cognition_refresh 复制进 legacy 表后从 live 表删除，`DELETE` live root 行前所有对 root 的旧引用已由本步/S5/S6/S7 解除；
     5. 按 Owner 台账 UPDATE inactive 行 → `abolished` / `legacy_inactive`（此时旧 CHECK 已删，新 CHECK 尚未建）；
     6. 建新状态 CHECK `chk_subject_status_v04 CHECK (status IN ('active','abolished','legacy_inactive'))` + `chk_subject_abolished_shape CHECK ((status='abolished') = (abolished_at IS NOT NULL))`；
     7. 回填 `subject_discussion_id`；
     8. root 的直接子行 `derived_from_subject_id := NULL`、`legacy_root_subject_id := 旧 root id`（此时已无 `uq_subject_single_root`，目标 legacy_root 行已存在，FK 通过）。
   - **S4**：先 DROP 旧 `uq_message_sequence` → 建 `_m0085_message_map` 按目标 Discussion 以 `row_number() OVER (PARTITION BY 目标讨论 ORDER BY 旧 sequence ASC, id ASC)` 得出新统一序号 → INSERT `discussion_timeline_entry(entry_kind='message', message_id)` → 回填 `message.sequence/timeline_entry_id/讨论列` → `next_sequence = max(sequence)` → 建 message NOT NULL/形状 CHECK/延迟 FK/`uq_message_timeline_entry`。
   - **S5**：execution 源 Discussion 归一化（回填 `source_discussion_kind/id`、两可空锚列，断言与旧 `conversation_id/subject_id` 一致否则 RAISE）→ 拆旧 FK/唯一约束/列/索引 → 建新 FK/`uq_execution_reply_binding`/`uq_execution_one_active_per_discussion`；message 拆旧列/旧索引 + 建 `uq_message_source_binding`、`uq_message_discussion_client_submission`、`fk_message_execution_same_discussion`。
   - **S6**：output `provenance_goal/subject_discussion_id` 回填（断言 XOR 恰一）→ 拆旧 `fk_output_source_subject`/`source_subject_id` → 加新 XOR CHECK + FK。
   - **S7**：`goal_chat.goal_discussion_id` 回填 → DROP `fk_goal_chat_current_subject`/`current_subject_id` → SET NOT NULL + UNIQUE + `fk_goal_chat_goal_discussion (tenant_id, id, goal_discussion_id) → goal_discussion (tenant_id, goal_chat_id, id)` DEFERRABLE。
   - **S8**：DELETE live root 行（前置：S3 迁走 activation/refresh、S5 拆 message/execution 对 root 的 FK、S6 拆 output 旧 FK、S7 删 goal_chat 旧列、S3 已迁移 root 关联）→ subject SET NOT NULL `subject_discussion_id`/UNIQUE/延迟 FK/`uq_subject_child_addressable`/双指针直接子级 FK/`uq_subject_client_request`/指针反查索引。
   - **S9**：`discussion_timeline_entry` 序号守卫触发器（回填完成后建，断言 `sequence <= discussion.next_sequence`）。
   - **S10**：PM-10 / PM-10-B 触发器（S3 改判后建）。
   - **S11**：DROP 阶段 A 记录函数 `goal_chat.record_subject_legacy_triage(...)`；DROP `main_conversation`。
   - **S12**：事务尾 DO 断言 A1–A9（旧对象残留=0；1:1 恰一；root 清零/归档计数=快照/无孤儿；message↔entry 1:1 完整；统一序号每 Discussion 1..n 无重无漏；execution/output 计数与 owner 签名不变；状态/分诊计数一致且 `abolished_at=decided_at`；双指针全 NULL；最终 Subject 数=旧非 root 数）；COMMIT 时 PostgreSQL 再校验全部 DEFERRABLE FK。
3. **关键顺序保证**：
   - 旧列名 `parent_subject_id` 只出现在 S3-1 RENAME 之前与 `_m0085_message_map` 的历史回填（S2 用旧列，S3-1 之后一律新名 `derived_from_subject_id`）。
   - `legacy_root_subject_id`：S1-8 建列 → S3-3 建 FK → S3-4 建归档表内容 → S3-12 子行写入 → S8 删 root 行。
   - FK/约束只在其目标唯一索引或列存在之后创建；触发器在回填/改判后创建；函数/视图在依赖表之后创建；DROP 函数和旧表在函数/表内对象均已不再被依赖之后。
   - 详细逐语句「首次引用前是否已创建」核对表见 SQL 文件 §5。
4. **失败回滚与恢复**：0085 单事务；任一步/事务尾断言/延迟 FK 失败 → 整体 `ROLLBACK`（JSON/DDL 全部撤销），回到「旧 schema + 0084 已提交台账」，无半迁移态；修复后重跑 0085。阶段 A 失败仅回滚 0084。最终兜底为迁移前 `pg_dump`（操作归部署任务）。
5. **Output owner 不变**：0085 不改 `output.goal_chat_id` 与任何业务列，仅新增 provenance 列并删除 `source_subject_id`；S0 快照 owner 签名，S6/S12 比对；废除/归档不触碰 output。

## 2. B2 修复 — inactive 分诊（旧 CHECK 约束下可执行）

**原缺陷**：旧 schema `chk_subject_status CHECK (status IN ('active','inactive'))` 不允许 `legacy_inactive` / `abolished`，相关新列也不存在；由 G-2 直接 abort 后再让 Owner 分诊，回滚后的 SQL 无法执行。

**修复：三阶段 + 后核验，不修改旧 CHECK 也能合法保存分诊**：

- **阶段 A（迁移 0084，独立提交，additive）**：
  - `goal_chat.subject_legacy_triage_batch`（`batch_id`、`purpose='v04_inactive_triage'`、`target_migration='0085_goal_chat_v04_discussion_model'`、`authorized_by`、`authorized_at`、`authorization_ref`）；
  - `goal_chat.subject_legacy_triage`（`id`、`subject_id`、`decision_revision`、`tenant_id`、`goal_chat_id`、`is_root`、`original_status`、`original_updated_at`、`original_title`、`outcome ∈ {abolished, legacy_inactive}`、`decided_by`、`decided_at`、`rationale`（必填非空）、`migration_batch` FK、`recorded_at`；`UNIQUE(subject_id, decision_revision)`）；
  - append-only 触发器（拒绝对此两表 UPDATE / DELETE / TRUNCATE，保证分诊历史与决策依据不可篡改）；
  - 视图 `subject_legacy_triage_effective`（每 subject 取最大 revision）与 `subject_legacy_triage_pending`（`missing_decision` 或 `snapshot_changed_retriage_required`）；
  - 受控函数 `goal_chat.record_subject_legacy_triage(p_subject_id, p_outcome, p_decided_by, p_decided_at, p_rationale, p_migration_batch)`：校验批次存在且 purpose/target 正确、调用即视为 Owner 授权批次、subject 存在且旧 `status='inactive'`、outcome 合法、decided_by/rationale 非空、`decided_at ∈ [batch.authorized_at, now()]`；同一决定重复调用幂等返回既有 revision；改判追加 revision；不触碰 subject 表。
  - **不改旧表任何列/CHECK/行**：旧应用读取行为完全不变（仍是 active/inactive）；新状态值不在阶段 A 写入旧表。
- **阶段 B（Owner 分诊 runbook，SQL 文件 §2）**：步骤 B-1 Owner 明确授权后 INSERT batch；B-2 盘点 `pending`；B-3 逐行由 Owner 选择 outcome 调用函数（不得自动推断、不得代填 `decided_by`/`decided_at`）；B-4 门禁：`subject_legacy_triage_pending` 计数为 0（或 G-2 通过）才可进入 0085。
- **阶段 C（迁移 0085）**：
  - S0 **G-2 只拒绝未分诊/快照过期/过期错配**的 inactive 行（`migration_0085_inactive_untriaged` / `migration_0085_stale_triage_decision`）；已分诊行放行；无 inactive 行时间接通过（台账空合法）。
  - S3-5 按 effective 台账执行确定性映射：`outcome='abolished'` → `status='abolished'`、`abolished_at = decided_at`（**Owner 决定时间，不取 now()/updated_at**）、SD `status='archived'`/`archived_at=decided_at`；`outcome='legacy_inactive'` → `status='legacy_inactive'`、`abolished_at=NULL`、SD `archived`/`archived_at=decided_at`、root 的 `subject_legacy_root.triage_outcome` 记录决定。
  - **新状态 CHECK 建立时点**：S3-2 先 DROP 旧 `chk_subject_status`，S3-5 写入新状态值，S3-6 建 `chk_subject_status_v04` 与新形状 CHECK（同一事务，外部不可见中间态）。
  - `legacy_inactive` 为独立只读历史保留态：不得伪装为 V0.4 abolished（`abolished_at IS NULL`）；不可指针选择/废除/追加消息（SD archived；API 409；守卫拒绝）；不进入新写路径；最终处置留 Owner（U-5）。
  - 修正修订轮 1 `chk_subject_legacy_inactive_shape` 逻辑错误（原式会把所有派生的 active 行与 root 直接子行误判失败），现改为 `chk_subject_abolished_shape CHECK ((status='abolished') = (abolished_at IS NOT NULL))`。
- **阶段 D（后核验 SQL，SQL 文件 §4）**：结构残留、root 清零与归档对账、统一序号无重无漏、跨类型冲突、inactive 清空与分诊计数、`abolished_at` 核对、双指针 NULL、owner 签名。
- **中断/重试**：阶段 A 失败回滚 0084 后重跑；阶段 B 中断后 pending 视图续做、幂等/改判语义由函数保证；阶段 C 失败整体回滚回「旧 schema + 台账」，已提交分诊不丢，重跑 0085。**Owner 授权不被自动推断**：函数要求显式 batch 与 decided_by，测试 fixtures 仅模拟 Owner 调用，迁移本身绝不写 abolished_at=now() 或自行产生 outcome。

## 3. B3 修复 — 统一时间线的数据库级跨类型序号唯一性

**原缺陷**：`message` 与 `context_reference` 各有独立唯一索引，无法阻止两类条目在同一 Discussion 使用相同 `sequence`；原设计却声称跨类型唯一。

**采用方案 A：统一 Timeline Entry 登记表 `goal_chat.discussion_timeline_entry`（物理模型 PM-15，完整 DDL 见 SQL 文件 §3 S1-6 与物理模型 PM-15）**：

```sql
CREATE TABLE goal_chat.discussion_timeline_entry (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    goal_chat_id uuid NOT NULL,
    discussion_kind text NOT NULL CHECK (discussion_kind IN ('goal','subject')),
    discussion_id uuid NOT NULL,
    goal_discussion_id uuid,
    subject_discussion_id uuid,
    sequence bigint NOT NULL CHECK (sequence >= 1),
    entry_kind text NOT NULL CHECK (entry_kind IN ('message','context_reference')),
    message_id uuid,
    context_reference_id uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_timeline_entry_discussion_sequence
        UNIQUE (tenant_id, discussion_kind, discussion_id, sequence),
    CONSTRAINT uq_timeline_entry_addressable
        UNIQUE (id, tenant_id, goal_chat_id, discussion_kind, discussion_id, sequence),
    CONSTRAINT uq_timeline_entry_message UNIQUE (message_id),
    CONSTRAINT uq_timeline_entry_reference UNIQUE (context_reference_id),
    CONSTRAINT uq_timeline_entry_pair_message UNIQUE (id, message_id),
    CONSTRAINT uq_timeline_entry_pair_reference UNIQUE (id, context_reference_id),
    CONSTRAINT chk_timeline_entry_discussion_shape CHECK (
        (discussion_kind='goal' AND goal_discussion_id IS NOT NULL AND goal_discussion_id=discussion_id AND subject_discussion_id IS NULL)
        OR (discussion_kind='subject' AND subject_discussion_id IS NOT NULL AND subject_discussion_id=discussion_id AND goal_discussion_id IS NULL)),
    CONSTRAINT chk_timeline_entry_child_shape CHECK (
        (entry_kind='message' AND message_id IS NOT NULL AND context_reference_id IS NULL)
        OR (entry_kind='context_reference' AND context_reference_id IS NOT NULL AND message_id IS NULL)),
    CONSTRAINT fk_timeline_entry_goal_chat FOREIGN KEY (tenant_id, goal_chat_id) REFERENCES goal_chat.goal_chat (tenant_id, id),
    CONSTRAINT fk_timeline_entry_goal_discussion FOREIGN KEY (tenant_id, goal_chat_id, goal_discussion_id) REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_timeline_entry_subject_discussion FOREIGN KEY (tenant_id, goal_chat_id, subject_discussion_id) REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_timeline_entry_message FOREIGN KEY (tenant_id, goal_chat_id, message_id) REFERENCES goal_chat.message (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED,
    CONSTRAINT fk_timeline_entry_context_reference FOREIGN KEY (tenant_id, goal_chat_id, context_reference_id) REFERENCES goal_chat.context_reference (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED
);
```

**子表互指（1:1 恰好一个，声明式，无触发器参与唯一性）**：

- `message` 新增 `timeline_discussion_kind`、`timeline_discussion_id`、`timeline_entry_id`（NOT NULL + `UNIQUE(timeline_entry_id)`）+ `chk_message_discussion_shape` + 三个延迟 FK：`timeline_entry_id → entry(id)`；`(timeline_entry_id, id) → entry(id, message_id)`；`(timeline_entry_id, tenant_id, goal_chat_id, timeline_discussion_kind, timeline_discussion_id, sequence) → entry(id, tenant_id, goal_chat_id, discussion_kind, discussion_id, sequence)`（把归属 Discussion 与序号钉死等于登记行）。
- `context_reference` 重写：`id`、`tenant_id`、`goal_chat_id`、`timeline_entry_id NOT NULL UNIQUE`、`target_discussion_kind/id`、两个可空 target 锚列、**`sequence`**（原 `target_sequence` 统一更名，`CHECK(sequence >= 1)`）、`source_message_id`、`created_by`、`created_at`；延迟 FK 同构（`entry(id)`、`entry(id, context_reference_id)`、锚定 `entry(..., target_discussion_kind, target_discussion_id, sequence)`）；`uq_context_reference_unique_pair` 改为普通列唯一索引 `(tenant_id, goal_chat_id, target_discussion_kind, target_discussion_id, source_message_id)`。
- 结论：两个 child 与同一 entry 集合形成严格双射——entry(kind) 必须且只能有对应 child（延迟 FK + CHECK + 互指 UNIQUE），child 必须指向同 id/同 Discussion/同 sequence 的 entry（复合 FK + NOT NULL UNIQUE）；跨类型重复插入因 `uq_timeline_entry_discussion_sequence` 立即失败（即使绕过行锁也无法写重号）。

**并发插入与序号分配事务**（Message 与 Reference 共用同一机制；物理模型 PM-12/PM-14）：

```sql
BEGIN;
SELECT 1 FROM goal_chat.goal_chat WHERE tenant_id=$t AND id=$gc AND status='active' FOR UPDATE;
-- 目标 Discussion 行锁 + 原子取号（回滚释放）
UPDATE goal_chat.goal_discussion SET next_sequence = next_sequence + 1
 WHERE tenant_id=$t AND goal_chat_id=$gc AND id=$d RETURNING next_sequence;   -- v_seq
INSERT INTO goal_chat.discussion_timeline_entry
  (id, tenant_id, goal_chat_id, discussion_kind, discussion_id, goal_discussion_id, subject_discussion_id,
   sequence, entry_kind, message_id, context_reference_id)
VALUES ($eid, $t, $gc, 'goal', $d, $d, NULL, $v_seq, 'message', $mid, NULL);
INSERT INTO goal_chat.message
  (id, tenant_id, goal_chat_id, goal_discussion_id, subject_discussion_id,
   timeline_discussion_kind, timeline_discussion_id, sequence, timeline_entry_id, ...)
VALUES ($mid, $t, $gc, $d, NULL, 'goal', $d, $v_seq, $eid, ...);
-- 需要时同事务 INSERT execution；COMMIT 触发 DEFERRABLE FK 校验 exactly-one
COMMIT;
```

- 取号与写入同一事务：回滚同时撤销 `next_sequence` 与登记行/子行，**已提交序列恒为 1..n 连续无空洞**；并发事务因同一 Discussion 行锁串行；`trg_timeline_entry_sequence_guard`（BEFORE INSERT）断言 `NEW.sequence <= discussion.next_sequence`，绕过计数器的直插被拒；`next_sequence` 恒等于 `max(sequence)`（无条目=0）。
- 删除/归档：Alpha 无 DELETE；归档/废除只翻 status，不删 entry/子行；若未来删除，必须单事务同删两侧，延迟 FK 在提交边界阻止孤儿或不匹配。
- 迁移历史数据确定性排序：旧消息映射到 root→GoalDiscussion（沿用原 main_conversation id）、其余→该 Subject 的 SubjectDiscussion；每个目标 Discussion 内按 `(旧 conversation sequence ASC, message.id ASC)` `row_number()` 重编号 1..n；各生成 1 条 `entry_kind='message'` entry 并互指；`next_sequence=max(sequence)`；历史无 reference 行；S12 断言每 Discussion 1..n 无重无漏。

**API / UI / IVP 同步**：

- HTTP 契约 §3.1：`GET .../discussions/{did}/timeline?limit=&cursor=&kind=`；`cursor = base64url(JSON {"v":1,"d":did,"s":last_sequence,"k":"all"|"message"|"context_reference"})`；校验解码/版本/`d==did`/`kind` 与 `k` 一致，失败 `400 invalid_cursor`；`limit` 1..100（默认 50）越界 `invalid_limit`；查询 `sequence > s` 且可选 `entry_kind` 的 keyset，`ORDER BY sequence ASC LIMIT limit+1` 判 `has_more`；响应 `{entries, next_cursor, has_more}`；`TimelineEntryView={entry_kind,sequence,message?|reference?}`；`ReferenceView.sequence` 统一（废止 `target_sequence`）；`kind` 过滤不破坏游标（游标携带实际 `k` 与最后返回条目真实 `sequence`）；同一游标重复请求稳定、并发新增仅出现在游标之后；来源消息实时读取、不复制正文、无失效态。
- UI 规范 §5.1/§5.2/§13 + AC-UI-221/222：加载更多原样使用 `next_cursor`；切 kind 过滤从首屏重载、不跨过滤复用游标、`invalid_cursor` 回退首屏；刷新重置游标；并发新增只出现于后续页/刷新后；按 `entry_kind+sequence` 合并去重、不本地排序/自造序号；`legacy_inactive` 只读展示、不显示 abolished 语义、无写入/指针/废除入口。
- IVP 增量提案：§9 timeline 行、行为变更与不变量同步（数据库级跨类型唯一、游标规则、`invalid_cursor`/`invalid_limit`、`ReferenceView.sequence`、`legacy_inactive` 只读）。

## 4. 跨文档一致性核验

| 维度 | 核验结论 |
|---|---|
| 术语 | 统一使用 Discussion / GoalDiscussion / SubjectDiscussion / `discussion_timeline_entry` / `sequence`（不再用 `target_sequence` 作 DB/API 字段；仅保留索引名 `idx_context_reference_target_sequence` 与历史报告文字）/ `legacy_inactive` / `abolished_at` / `next_sequence` |
| 状态名 | 新状态集合 `active｜abolished｜legacy_inactive`（`legacy_inactive` 仅迁移存量只读）；SD `active｜archived`；五处文档（物理模型/HTTP/UI/修订候选/冲突矩阵）一致 |
| 分页规则 | 统一 keyset `sequence > s`，cursor `{v,d,s,k}`，响应 `next_cursor`+`has_more`，`invalid_cursor`/`invalid_limit` 在 HTTP/UI/IVP/追溯矩阵一致 |
| 迁移阶段与编号 | 阶段 A=`0084_goal_chat_inactive_triage_prep.sql`；阶段 B=Owner 分诊；阶段 C=`0085_goal_chat_v04_discussion_model.sql`（任务书原称正式 Migration 0084）；阶段 D=后核验；物理模型/执行报告/README/任务拆分/冲突矩阵/追溯矩阵一致 |
| 报错与授权 | `discussion_archived`（含 legacy_inactive SD）、`goal_chat_not_active`、`discussion_execution_conflict`、`invalid_cursor`、`invalid_limit` 贯穿 HTTP/UI/IVP |
| 测试落点 | 追溯矩阵 §7 的 BT-MIG/TL/CT-TL/FT 与物理模型 §4.6、任务拆分 176/177 拆片一一对应 |

## 5. 与 HCI-01 V0.4 的语义一致性核验（及冻结范围）

- V0.4 已接受语义未修改：一等 Discussion、独立历史、显式引用保留来源身份/不复制正文、无 fork lineage、废除需二次确认与在途守卫、指针仅 active 直接子分支、Output owner 恒 GoalChat、命名由用户控制；本轮的 `discussion_timeline_entry` 是序号完整性登记表（不存正文、不是第二消息存储），不改变产品语义。
- 冻结项：R1（R1 双向 NOT NULL/延迟 FK 保留，B1 仅修正 FK 列数）；R3（GoalChat 普适首锁及全局锁序不变，BT-TL 取号在 Discussion 行锁下）；R4（PM-10/PM-10-B 与废除事务未改）；R7（命名确认、终态矩阵、幂等表达式唯一索引保留，引用对唯一索引改为归一化普通唯一索引属 B3 最小调整）；R8（699 文件审计与欠账清单原样保留）；U-1…U-6 分类原则不变（U-5 补充分诊执行细节，U-5/U-6 均未替 Owner 决定）。
- 未改 Owner Decision Record、HCI-01 V0.4、Task Register、Status Board、中央 `protocol/`；未创建/激活任何新 Task（176/177 仅为候选建议号，未登记、未激活）；未修改实现仓库（ai-pm / frontend / ai-pm-frontend 仅只读；无写入）。

## 6. 迁移阶段与事务边界（摘要）

| 阶段 | 载体 | 事务边界 | 中途失败后果 / 恢复 |
|---|---|---|---|
| A 分诊准备 | 迁移 0084（additive DDL） | 单迁移事务（sqlx） | 全部回滚无残留；重跑 0084 即可；旧应用读写不受影响 |
| B Owner 分诊 | SQL runbook + 受控函数（每行一次调用/事务） | 每行独立事务；append-only 触发器 | 分诊中断：已提交保留、未提交无记录；pending 视图续做；重复决定幂等、改判追加 revision |
| C 正式迁移 | 迁移 0085（S0–S12，DDL+DML） | **单一事务**；DEFERRABLE FK 在 COMMIT 时校验 | 任一步/断言/延迟 FK 失败整体 ROLLBACK 回「旧 schema + 0084 台账」；修正重跑；pg_dump 兜底 |
| D 后核验 | 只读 SQL（SQL 文件 §4） | 只读 | 若异常：按 SQL 文件 §4 定位；未 COMMIT 的 C 不会发生；已 COMMIT 则从备份恢复 |

## 7. 并发完整性论证（B3）

- **唯一性来源**：唯一权威是数据库唯一约束 `uq_timeline_entry_discussion_sequence (tenant_id, discussion_kind, discussion_id, sequence)`；两类条目都必须先写登记行，不存在绕过约束写入子表的普通路径；`message.sequence`/`context_reference.sequence` 又被复合延迟 FK 钉死等于登记行序号，因此不可能出现「子表序号不同步」或「跨类型重号」。该点满足「不能仅依赖应用层约定」。
- **串行化**：同一 Discussion 的所有追加（消息/引用/Worker 最终回复）先取 `goal_chat` 行锁（全局锁序首锁），再 `UPDATE discussion SET next_sequence = next_sequence+1 RETURNING`（同一 Discussion 单行上的行级排他锁，排队而非失败）；并发事务取号严格线性化；跨 Discussion 互不阻塞（除非同一 GoalChat 行的瞬时竞争）。
- **回滚语义**：取号与插入同事务；回滚撤销 `next_sequence` 与登记/子行，不留下空洞或孤儿；已提交序列保持 1..n 连续；下一个事务复用被撤销的序号。
- **exactly-one / 无孤儿**：entry 与 child 双向延迟 FK + 互指 UNIQUE + CHECK；COMMIT 边界一次校验；任何单边写入/错配在提交时被拒。
- **分页并发**：keyset 游标只记录已返回最后 `sequence` 与生效 kind；新条目只会获得更大序号（单调递增、不可复用），因此已读前缀稳定、无重复、无漏项；`kind` 过滤携带真实 sequence，过滤切换从首屏重来。
- **测试证明义务**：BT-TL-01…11（真实并发连接 ≥50 次/例，含 Message 并发、Reference 并发、Message+Reference 混合并发、事务回滚、分页期间持续新增、kind 过滤分页、同游标重复请求、迁移后无重无漏、数据库直接 SQL 拒绝孤儿/双 child/锚错配/直插超号、归档/删除、BT-CONC-09/10 交错）留给实现任务执行。

## 8. BT-MIG / BT-TL 测试设计及结果（执行分级）

**结果总述**：本轮 **未连接任何数据库、未执行任何迁移或 SQL 测试**；仅完成静态 SQL 顺序核对（人工逐语句检查「首次引用前是否已创建」，核对表见 SQL 文件 §5）。因此：

- **已实际执行并通过**：无数据库/迁移/SQL 测试。（仅文档级静态核对与 git 基线核验实际执行，不构成功能测试通过。）
- **已定义但尚未执行**：全部 BT-MIG-01…11、BT-TL-01…11、CT-TL-01、FT-TL-01、FT-LI-01（定义见追溯矩阵 §7 与物理模型 §4.6；要求与断言见下）。
- **需要实现任务阶段执行**：BT-MIG/BT-TL/CT 类 → Backend 实现任务（真实 PostgreSQL + 真实并发连接 + 0076–0083 旧 schema fixtures）；FT 类 → React 实现任务；迁移执行本身另立部署任务并由 Owner 授权。

**BT-MIG（覆盖要求）**：① 无 inactive 正常路径与 DDL/DML 实际顺序可执行（BT-MIG-01）；② 全部 inactive 已分诊，且 Owner 部分 `abolished`、部分 `legacy_inactive`（BT-MIG-02）；③ 部分 inactive 未分诊 → G-2 abort 全回滚（BT-MIG-03）；④ 分诊中断重试/幂等/改判/防篡改（BT-MIG-04）；⑤ 正式迁移中断重试（BT-MIG-05）；⑥ 非静止前置（BT-MIG-06）；⑦ 迁移后约束生效（BT-MIG-07）；⑧ Root 无孤儿/归档完整（BT-MIG-08）；⑨ 历史 sequence 重编号无重无漏（BT-MIG-09）；⑩ Output owner 不变（BT-MIG-10）；⑪ 后核验 SQL 可执行（BT-MIG-11）。

**BT-TL（覆盖要求）**：① 同 Discussion 并发 Message（BT-TL-01）；② 同 Discussion 并发 Reference（BT-TL-02）；③ Message 与 Reference 混合并发（BT-TL-03）；④ 并发事务回滚（BT-TL-04）；⑤ 分页期间持续新增（BT-TL-05）；⑥ kind 过滤后继续分页 + 过滤绑定校验（BT-TL-06）；⑦ 相同游标重复请求与非法游标（BT-TL-07）；⑧ 迁移历史序号无重复无遗漏（BT-TL-08）；⑨ exactly-one 数据库拒绝矩阵（BT-TL-09）；⑩ 归档/删除行为（BT-TL-10）；⑪ 锁序/跨路径交错（BT-TL-11）。

## 9. 权限边界核验

| 约束 | 实际状态 |
|---|---|
| 只读 ai-pm 等实现仓库 | 是（未写入实现仓库任何文件；未执行其测试/迁移） |
| 只写 `result/DEV-TASK-174/**` | 是（`git status` 与提交清单核对：本轮改动全部位于该目录） |
| 提交并推送 `Idevance/dev-ai-om` 主线 | 是（独立 worktree 分支 `main`，按小步提交并推送；推送前 `git fetch` 核对，若 origin/main 前进则 rebase 后推送） |
| 不改实现仓库 | 是 |
| 不改中央协议正式文件 | 是（仅更新本目录下 IVP 增量提案草案） |
| 不改 HCI-01 V0.4 / ODR / Task Register / Status Board | 是 |
| 不创建/激活任何新 Task | 是（176/177 仍仅为候选建议号） |
| 不执行数据库迁移或连接生产/开发库写入 | 是（未连接任何数据库、未跑迁移/测试） |
| 不合并 PR / 不部署 / 不发布 | 是 |
| 不自行宣布 PASS / ACCEPT / COMPLETED | 是（状态为 `REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`） |
| 不覆盖/回退其他任务已进 main 的提交 | 是（自 `origin/main=2bdf7872` 快进建立 worktree，未 rebase 掉他人提交） |

## 10. 尚未解决的问题与证据局限

1. **无数据库执行证据**：0084/0085 的 SQL 未在真实 PostgreSQL 上跑过；语法/约束行为/`LIKE` 语义/复杂 FK 与触发器的实际执行结果需由实现任务用 BT-MIG 套件验证（本轮只能证明设计顺序逻辑上先建后用，不宣称 SQL 已执行通过）。
2. **数据库行分布未核验**：alpha/本地库中是否存在旧 `inactive` 行、root 行数量与数据形态未连接数据库检查（任务禁止连库）；迁移前盘点需在授权环境由部署/实现任务执行。
3. **存量 `legacy_inactive` 最终处置**：U-5 仍属 Owner 未决决策；本轮仅提供保留与只读机制，不替 Owner 决定清理/改判。
4. **引用移除语义（U-6）**：V0.4 未定义，本轮保持 Alpha 不提供，未决定。
5. **`target_migration` 字面值、既有迁移编号冲突风险**：0084/0085 为规划编号；开工时须 `ls migrations/` 复核最新编号一致性（阶段 A 与正式迁移编号若被其他迁移占用，需按序顺延并在 runbook/SQL 中同步字符串）。
6. **迁移观察项**：`LIKE ... INCLUDING INDEXES` 会复制旧索引名到新表（新表索引名与旧表同名可能冲突，若旧表另有同名索引需实现时核对）；旧 `fk_message_*`/旧唯一约束名在各版本中如与设计名称有差异，实现任务应以 `\d` 实际对象名为准做最小适配，不得改变顺序原则。
7. **其他已存在的任务边界**：PR #82 处置、DEV-TASK-166 文档重对齐、176/177 排期等仍由 Owner/控制会话决定。
---

**修订轮 6 附记（2026-12-27；仅追加，不改写上文历史结论）**：本报告形成于 DEV-决策-031/032 之前，其中「U-5/U-6 未决/待 Owner 决策」「清空重建仍为候选」以及 React 前端方向 / Idevance/frontend / PR #7 / DEV-TASK-165/167 / OD-01…OD-04 相关表述，均已被 main 上的 [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1 U-5 Option A 映射保留 + 迁移前盘点/可恢复备份及恢复验证证据；D32-2 U-6 Alpha 不提供引用移除；D32-3 Vue 3 Idevance/ai-pm-frontend 唯一规划前端）与 [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) supersede。本报告保留为历史记录；当前状态与交付结论以修订轮 6 报告及候选文档为准；本轮未执行任何数据库/SQL/迁移/前端测试。
