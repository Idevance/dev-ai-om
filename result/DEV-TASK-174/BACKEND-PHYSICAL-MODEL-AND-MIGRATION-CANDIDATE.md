> **Owner correction — 2026-12-29:** The historical-data/legacy inactive Subject triage path in this candidate is superseded for DEV-TASK-176. AI-PM is pre-production, has no users and no historical data. Do not implement historical inventory, per-row Owner triage, ODR triage verification, root archival/mapping, triage ledgers or migration-wide locks. Revalidate the target physical model against a fresh empty database and retain only structures required by the accepted V0.4 runtime semantics. The proposed 0087 preparation + 0088 formal two-stage sequence is cancelled; formal greenfield migration is 0087.
# DEV-TASK-174 — Goal-chat V0.4 后端物理数据模型与 Migration 策略候选

- 日期：2026-12-27（修订轮 1：R1–R8；修订轮 2：B1 迁移顺序、B2 inactive 分诊、B3 统一时间线跨类型序号；修订轮 3：B2 授权可信性与完整快照、B3 严格追加/不可变性/分页契约；修订轮 4：B2-1 分诊/撤销/批次关闭并发串行化、B2-2 Subject 归属二次验证、B3-1 Timeline 函数能力隔离（专用函数执行角色）；**修订轮 5：B2-1 事务隔离级别强制（受控入口首句断言 READ COMMITTED，否则写入前 fail-closed）、B3-1 函数执行角色 schema USAGE 权限闭环与 catalog/ACL 权限断言**；**修订轮 6：同步 DEV-决策-032 D32-1/D32-2（U-5 Option A 映射保留、迁移前盘点与可恢复备份及恢复验证证据、legacy_inactive 只读保留、Alpha 不提供引用移除；不改变可执行 DDL/DML 语义）**；记录见 [REVISION-ROUND-4-REPORT.md](REVISION-ROUND-4-REPORT.md)、[REVISION-ROUND-5-REPORT.md](REVISION-ROUND-5-REPORT.md)、[REVISION-ROUND-6-REPORT.md](REVISION-ROUND-6-REPORT.md)）
- 状态：**DRAFT — DEV-TASK-174 交付候选（修订轮 6）；待项目控制会话复审与 Owner 设计验收；不构成实现/迁移授权**（说明：Backend baseline 曾于 `131bfa03` 被 Owner 接受，接受时本文件 blob 为 `3266f171…`；修订轮 6 仅做 DEV-032 决策同步与措辞对齐，产生的新 blob 需由项目控制会话/Owner 按变更请求核对后重新固定，未自动改写 Owner 验收记录）
- 语义权威：HCI-01 V0.4 accepted candidate（blob `c7a42492…`）+ ODR + [修订候选](V04-REVISION-CANDIDATES.md) + [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（当前项目级决策：D32-1 U-5 Option A 映射保留；D32-2 U-6 Alpha 不提供引用移除）
- 实现基线（审计）：`Idevance/ai-pm/master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`（PR #87 已合并）；goal-chat 代码面 = `crates/pm-application/src/goal_chat/*` + `apps/pm-api/src/pm_goal_chat.rs`；旧迁移 = `0076/0077/0078/0083`（本轮逐表复核实际列名/约束名/索引名）。
- 设计原则：**数据库级保证 V0.4 全部结构性不变量（1:1 恰好一个、恰属一个、直接子级、active 目标、废除不留指针、统一时间线跨类型序号唯一）；行为不变量（守卫、清指针、owner 不变）由事务 + 约束共同保证；保持 DEV-TASK-168 已合并成员协作行为零回归。**
- 修订轮 2 要点（修订轮 3 在其上收敛，不重新设计已冻结内容）：
  - **B1**：Migration 顺序重排为「先改列名/建列 → 再使用新名」；阶段 A 迁移 0087、正式迁移 0088（原任务书所称正式 Migration 0087，编号顺延原因见 §4.0）的完整可执行 SQL 在 [MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md)。
  - **B2**：inactive 分诊改为「阶段 A 准备迁移 0087（独立提交，只追加台账，不改旧 CHECK/旧表）→ 阶段 B Owner 逐行分诊 → 阶段 C 正式迁移 0088（G-2 fail-closed）→ 阶段 D 后核验」；`abolished_at` 只取自 Owner 决定的 `decided_at`；`legacy_inactive` 为独立只读历史保留态。
  - **B3**：新增 **PM-15 `goal_chat.discussion_timeline_entry`** 作为 Discussion 统一时间线的数据库级登记表：`(tenant_id, discussion_kind, discussion_id, sequence)` 唯一约束跨 `message`/`context_reference` 生效；两类子表通过「延迟复合 FK + UNIQUE + 形状 CHECK」与登记表形成 1:1 恰好一个。
- **修订轮 3 要点（B2/B3 阻塞收敛）**：
  - **B2 授权可信性**：复用 `core.principal`（human + is_active）+ 既有 JWT/OwnerScope 身份链；新增能力角色 `aipm_triage_verifier` / `aipm_triage_authorizer`（非第二套用户身份），`authorized_by`/`decided_by`/`verified_by` 全部 `uuid NOT NULL REFERENCES core.principal(id)`；`authorization_ref` 改为持久化 `subject_triage_owner_decision(decision_id)` FK，承载外部 Owner Decision Record 的 git commit SHA + 文件 SHA-256 + 验证人/时间；外部文件真实性由可信验证服务核验后落库，PostgreSQL 不读外部文件；`record_subject_legacy_triage` 取消 `p_decided_by` 参数，身份由 DB 从已认证会话派生并实核。授权撤销与批次关闭均为 append-only 事件。
  - **B2 快照完整性**：全量固化旧 `subject` 行 13 项快照字段 + 规范化 SHA-256 `snapshot_digest`；G-2/S3-7 逐字段精确比较 + 摘要复核（不再只比较 `updated_at`），S0 锁 `goal_chat` 与全部 inactive `subject` 行至 COMMIT，S3-7 事务内二次验证，冲突 fail-closed。
  - **B3 严格追加与不可变性**：新增 `append_discussion_timeline_entry(...)`（SECURITY DEFINER，锁目标 Discussion 行，仅分配 `next_sequence + 1`，同事务写登记行），撤销应用角色对登记表的 INSERT/UPDATE/DELETE 与 `next_sequence` 列 UPDATE；BEFORE 触发器强制 `NEW.sequence = next_sequence` 且禁止 UPDATE/DELETE；登记条目、子行身份锚与 `next_sequence` 均不可变；删除策略=不允许物理删除（撤销/隐藏语义不做；DEV-决策-032 D32-2 已裁决 Alpha 不提供引用移除/撤销/删除，不得定义删除状态、端点或等价隐式清理）。
  - **B3 分页契约**：排序键仅 `sequence ASC`（不再保留 `(sequence,id)` 双排序语义），不透明游标含 `{v,g,d,s,k}`，绑定 GoalChat + Discussion + 生效 kind；详见 HTTP 契约 §3.1。
- **修订轮 4 要点（B2-1 / B2-2 / B3-1 阻塞收敛；不重新打开已冻结内容）**：
  - **B2-1 授权撤销/批次关闭与分诊并发串行化**：`record_subject_legacy_triage` 对 `subject_triage_batch`、`subject_triage_owner_decision` 分别取 `FOR SHARE`；`close_triage_batch` 对批次行取 `FOR UPDATE`；`revoke_owner_decision` 对决策行取 `FOR UPDATE`；`open_triage_batch` 对决策行取 `FOR SHARE`。取得行锁后以新语句快照重检关闭/撤销事件（不再依赖加锁前普通 SELECT）。先取得锁的一方决定事务先后；已提交分诊行不删除，撤销后由 0088 G-2/S3-7/A10 拒绝。治理锁序 `batch → decision → goal_chat → subject → discussion` 与 PM-14 兼容、无环。
  - **B2-2 Subject 归属二次验证**：初次读取 Subject 仅确定候选 GoalChat 锁对象；按 PM-14 锁 GoalChat 与 Subject 后，重新比较 `id`/`tenant_id`/`goal_chat_id`，并再次验证 Subject tenant = 批次 tenant、决策 tenant/purpose/target_migration；不一致 fail-closed `triage_subject_ownership_changed`，调用方必须 ROLLBACK 并在新事务重新开始；禁止在锁定旧 GoalChat 后静默接受已移动 Subject。
  - **B3-1 Timeline 函数能力隔离**：废弃可伪造 GUC `goal_chat.timeline_allocated`；新增专用函数执行角色 `aipm_timeline_fn`（NOLOGIN/非特权/非 app 成员），`append_discussion_timeline_entry` 改为由其持有（SECURITY DEFINER + 锁定 search_path）；触发器以 `current_user = 'aipm_timeline_fn'` 验证可信执行能力；`next_sequence` 守卫拒绝应用直写/回退/跳变并只允许函数精确 +1；应用角色无 entry 直写与 `next_sequence` 更新权限且不可 `SET ROLE`；表属主/迁移角色与 DBA/超级用户属受信边界，明确不声称防御超级用户。
- **修订轮 5 要点（B2-1 事务隔离保证 / B3-1 schema USAGE 权限闭环；不重新打开已冻结内容）**：
  - **B2-1 事务隔离级别强制**：所有分诊/授权验证/撤销/批次/关闭受控写入入口（`record_owner_decision_verification`、`revoke_owner_decision`、`open_triage_batch`、`close_triage_batch`、`record_subject_legacy_triage`）在 `BEGIN` 后第一条执行语句调用 `goal_chat.assert_triage_transaction_isolation(<入口名>)`，读取实际 `current_setting('transaction_isolation')`；非 `read committed`（`REPEATABLE READ` / `SERIALIZABLE` 等）立即抛 `triage_transaction_isolation_unsupported`，在任何业务记录写入前 fail-closed 并整体回滚。不依赖文档约定、不在函数内静默切换隔离级别、不假定 SECURITY DEFINER 改变隔离级别；`READ COMMITTED` 的每条语句新快照是 B2-1 锁后重检看到并发撤销/关闭提交记录的必要条件。只读辅助函数（`triage_actor_principal_id`、快照/摘要函数）非写入入口，无绕过通道。
  - **B3-1 schema USAGE 闭环**：0088 S9-5 显式 `GRANT USAGE ON SCHEMA goal_chat TO aipm_timeline_fn` 与 `GRANT USAGE ON SCHEMA core TO aipm_timeline_fn`（不扩大 PUBLIC、不授予 app/分诊角色成员资格）；明确 `aipm_timeline_fn` 运行期访问清单（业务对象仅 `goal_chat`；`core` 为固定 search_path 组成且函数体不直接引用 core 对象）。S12 A11 与 §4 D-7 扩展为基于真实 `pg_catalog`/ACL 的权限断言（角色 NOLOGIN 非特权、schema USAGE、不可被 PUBLIC/app/分诊角色切换、app 无 entry INSERT/UPDATE/DELETE/TRUNCATE 与 `next_sequence` 列/表 UPDATE、app 可 EXECUTE append、owner/SECURITY DEFINER/search_path 固定且不读废弃 GUC、fn 最小对象权限在位且无多余权限）。

## 1. 现状（被替换对象）摘要

审计确认 master@05cbe10f 现行 V1 语义物理层（详细 DDL 见源审计报告 [SOURCE-AUDIT-BASELINES-2026-12-27.md](SOURCE-AUDIT-BASELINES-2026-12-27.md) §3，本轮按 `origin/master:migrations/0076/0077/0078/0083` 逐列复核）：

- `goal_chat.goal_chat`：`current_subject_id NOT NULL`（deferred FK `fk_goal_chat_current_subject`）+ `revision` + `collaboration_mode`（0083）；无 WriteEpoch。
- `goal_chat.main_conversation`：GoalChat 一条，`next_sequence` 全局序列。
- `goal_chat.subject`：`parent_subject_id + fork_message_id` 成对（`chk_subject_parent_fork_pair`；root=双 NULL），`uq_subject_single_root` 部分唯一索引，`chk_subject_status CHECK (status IN ('active','inactive'))`；`cognition_digest(_version)`（0077/0078）。
- `goal_chat.message`：`conversation_id + subject_id` 双 NOT NULL；`uq_message_sequence (tenant, conversation_id, sequence)`；`uq_message_source_binding (tenant, gc, conversation_id, subject_id, id, message_kind)`；`uq_message_client_submission (tenant, conversation_id, client_submission_id) WHERE message_kind='user'`；`fk_message_execution_same_conversation_subject`。
- `goal_chat.execution`：锚 `conversation_id + source_subject_id + source_message_id`；`uq_execution_one_active_per_subject` 部分唯一索引（queued/running）；`uq_execution_reply_binding (tenant, gc, conversation_id, source_subject_id, id)`；`deadline_at`（0083）。
- `goal_chat.output`：`source_subject_id NOT NULL`（FK `fk_output_source_subject`）。
- 其余：`goal`、`handoff`、`context_manifest`（+0083 用量列）、`subject_domain_object_activation`、`cognition_refresh`、`team_member`、`member_assignment` 结构不变。

## 2. 目标物理模型（V0.4）

约定：沿用 `goal_chat` schema；主键 `uuid DEFAULT gen_random_uuid()`；租户作用域锚 `uq_<t>_scope_anchor UNIQUE (tenant_id, goal_chat_id, id)`；时间戳 `created_at/updated_at timestamptz NOT NULL DEFAULT now()`；跨表 FK 均带 `tenant_id` 复合。

### PM-1 `goal_chat.goal_discussion`（新表，替代 main_conversation）

```sql
CREATE TABLE goal_chat.goal_discussion (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id     uuid NOT NULL,
    goal_chat_id  uuid NOT NULL,
    next_sequence bigint NOT NULL DEFAULT 0,
    created_at    timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_goal_discussion_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
    CONSTRAINT uq_goal_discussion_one_per_goal_chat UNIQUE (tenant_id, goal_chat_id),
    CONSTRAINT chk_goal_discussion_next_sequence CHECK (next_sequence >= 0),
    CONSTRAINT fk_goal_discussion_goal_chat
        FOREIGN KEY (tenant_id, goal_chat_id) REFERENCES goal_chat.goal_chat (tenant_id, id)
        DEFERRABLE INITIALLY DEFERRED
);
```

- 无 status 列：GoalDiscussion 可写性随 GoalChat 生命周期（active 可写；completed/cancelled 只读）。
- 无 member_team / 任何成员列（OQ-05，I-22）。
- `next_sequence` 是统一时间线序号分配器（B3/PM-15）：仅由持 Discussion 行锁的事务递增。

### PM-2 `goal_chat.subject_discussion`（新表）

```sql
CREATE TABLE goal_chat.subject_discussion (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id     uuid NOT NULL,
    goal_chat_id  uuid NOT NULL,
    subject_id    uuid NOT NULL,
    status        text NOT NULL DEFAULT 'active',
    next_sequence bigint NOT NULL DEFAULT 0,
    archived_at   timestamptz,
    created_at    timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_subject_discussion_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
    CONSTRAINT uq_subject_discussion_one_per_subject UNIQUE (tenant_id, subject_id),
    CONSTRAINT chk_subject_discussion_status CHECK (status IN ('active','archived')),
    CONSTRAINT chk_subject_discussion_archived_shape
        CHECK ((status = 'archived') = (archived_at IS NOT NULL)),
    CONSTRAINT chk_subject_discussion_next_sequence CHECK (next_sequence >= 0),
    CONSTRAINT fk_subject_discussion_goal_chat
        FOREIGN KEY (tenant_id, goal_chat_id) REFERENCES goal_chat.goal_chat (tenant_id, id),
    CONSTRAINT fk_subject_discussion_subject
        FOREIGN KEY (tenant_id, goal_chat_id, subject_id)
        REFERENCES goal_chat.subject (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED
);
```

- 可写条件 = GoalChat active 且 `subject_discussion.status='active'` 且所属 `subject.status='active'`（B2：迁移分诊产生的 `archived` SubjectDiscussion 只读）。
- `archived` 的两个合法来源（B2 最小调整）：① 所属 Subject 成功废除（PM-11）；② 迁移时 Owner 将旧 inactive 分诊为 `abolished` 或 `legacy_inactive`（`archived_at = 分诊 decided_at`）。`archived` 语义统一为「只读历史态」；是否为 V0.4 废除由 `subject.status`（abolished vs legacy_inactive）区分，`legacy_inactive` 不伪装成 abolished。

### PM-3 `goal_chat.subject`（原地改造）

变更（ALTER，执行顺序见 [SQL 候选](MIGRATION-0084-0085-EXECUTABLE-SQL.md) S3/S8）：

1. `RENAME parent_subject_id → derived_from_subject_id`（仅来源关系，OQ-11）；约束 `fk_subject_parent_same_goal_chat` 更名为 `fk_subject_derived_from_same_goal_chat`；索引 `idx_subject_parent` 更名 `idx_subject_derived_from`。
2. `DROP CONSTRAINT fk_subject_fork_message_same_goal_chat / chk_subject_parent_fork_pair` + `DROP COLUMN fork_message_id`。
3. **B2 修订**：status CHECK（旧名 `chk_subject_status` 先 DROP）换为 `chk_subject_status_v04 CHECK (status IN ('active','abolished','legacy_inactive'))`；新增 `abolished_at timestamptz` 与形状约束：
   ```sql
   CONSTRAINT chk_subject_abolished_shape CHECK ((status = 'abolished') = (abolished_at IS NOT NULL))
   ```
   - `legacy_inactive`：迁移分诊的只读历史保留态（`abolished_at IS NULL`），**不是** V0.4 abolished；不可被指针引用、不可废除、不可追加消息（SubjectDiscussion 已 archived）；DEV-决策-032 D32-1 已裁决采用 Option A 映射保留，本状态保持只读历史保留，不得自动推断为 abolished、不得伪造 `abolished_at`；其逐行分诊结果与后续变更仅由 Owner 另行决定。
   - 修订轮 1 的 `chk_subject_legacy_inactive_shape`（要求 `derived_from_subject_id IS NOT NULL`）**废止**：该式会误拒所有 active 派生行与「旧根直接子行（derived_from 置 NULL）」的 legacy 行；`legacy_inactive` 不再附加派生列条件。
   - 迁移来源规则：仅 Owner 分诊台账 `outcome='abolished'` 的行写入 `status='abolished'` 且 `abolished_at = 分诊 decided_at`（Owner 决定时间，不取 now()/updated_at）；`outcome='legacy_inactive'` 写 `status='legacy_inactive'` + `abolished_at NULL`。正常写路径永不产生 `legacy_inactive`。
4. 新增「恰好一个 SubjectDiscussion」反向列（R1，PM-13）：`ADD COLUMN subject_discussion_id uuid`（回填后 `SET NOT NULL` + UNIQUE + DEFERRABLE FK）。
5. 新增双指针列 + 直接子级声明式保证（OQ-07…OQ-10）：
   ```sql
   ALTER TABLE goal_chat.subject
       ADD COLUMN current_direction_child_subject_id  uuid,
       ADD COLUMN final_conclusion_child_subject_id   uuid,
       ADD CONSTRAINT uq_subject_child_addressable
           UNIQUE (tenant_id, goal_chat_id, derived_from_subject_id, id),
       ADD CONSTRAINT fk_subject_current_direction_direct_child
           FOREIGN KEY (tenant_id, goal_chat_id, id, current_direction_child_subject_id)
           REFERENCES goal_chat.subject (tenant_id, goal_chat_id, derived_from_subject_id, id),
       ADD CONSTRAINT fk_subject_final_conclusion_direct_child
           FOREIGN KEY (tenant_id, goal_chat_id, id, final_conclusion_child_subject_id)
           REFERENCES goal_chat.subject (tenant_id, goal_chat_id, derived_from_subject_id, id),
       ADD CONSTRAINT chk_subject_not_self_derived
           CHECK (derived_from_subject_id IS DISTINCT FROM id);
   ```
6. R2 legacy 留痕列：`ADD COLUMN legacy_root_subject_id uuid` + FK `(tenant_id, goal_chat_id, legacy_root_subject_id) REFERENCES goal_chat.subject_legacy_root (tenant_id, goal_chat_id, id)`；PK 三列 `(id)` 原样保留。
7. 正式命名证据列（R7-2）：`official_name_confirmed_by uuid REFERENCES core.principal(id)`、`official_name_confirmed_at timestamptz`、形状 CHECK `(official_name_confirmed_by IS NULL) = (official_name_confirmed_at IS NULL)`；迁移存量置 NULL。
8. 幂等键列（R7-5）：`ADD COLUMN client_request_id uuid` + `CREATE UNIQUE INDEX uq_subject_client_request ON goal_chat.subject (tenant_id, goal_chat_id, client_request_id) WHERE client_request_id IS NOT NULL`。
9. 退役：`uq_subject_single_root` 删除（Root 退役，AC-18）；`subject_discussion_id NOT NULL` + `uq_subject_one_subject_discussion UNIQUE (tenant_id, subject_discussion_id)` + `fk_subject_subject_discussion`（DEFERRABLE）在 root 行删除后建立（PM-13）。

### PM-4 `goal_chat.message`（原地改造：恰属一个 Discussion，I-03；B3 修订）

结论：`message` 不再自行承担「序号唯一性」的声明，序号唯一性由 **PM-15 `discussion_timeline_entry`** 权威保证；`message` 通过 NOT NULL 复合延迟 FK 与登记表钉死「同一 Discussion + 同一 sequence + 同一 entry」。

```sql
ALTER TABLE goal_chat.message
    ADD COLUMN goal_discussion_id        uuid,
    ADD COLUMN subject_discussion_id     uuid,
    ADD COLUMN timeline_discussion_kind  text,   -- 'goal' | 'subject'（回填后 NOT NULL）
    ADD COLUMN timeline_discussion_id    uuid,   -- 回填后 NOT NULL
    ADD COLUMN timeline_entry_id         uuid;   -- 回填后 NOT NULL + UNIQUE
-- 回填后：
ALTER TABLE goal_chat.message
    ALTER COLUMN timeline_discussion_kind SET NOT NULL,
    ALTER COLUMN timeline_discussion_id SET NOT NULL,
    ALTER COLUMN timeline_entry_id SET NOT NULL,
    ADD CONSTRAINT uq_message_timeline_entry UNIQUE (timeline_entry_id),
    ADD CONSTRAINT chk_message_discussion_shape CHECK (
        (timeline_discussion_kind = 'goal' AND goal_discussion_id IS NOT NULL
            AND subject_discussion_id IS NULL AND timeline_discussion_id = goal_discussion_id)
        OR (timeline_discussion_kind = 'subject' AND subject_discussion_id IS NOT NULL
            AND goal_discussion_id IS NULL AND timeline_discussion_id = subject_discussion_id)),
    ADD CONSTRAINT fk_message_goal_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT fk_message_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id),
    -- 1:1 互指（延迟到提交边界统一校验；见 PM-15）
    ADD CONSTRAINT fk_message_timeline_entry
        FOREIGN KEY (timeline_entry_id)
        REFERENCES goal_chat.discussion_timeline_entry (id) DEFERRABLE INITIALLY DEFERRED,
    ADD CONSTRAINT fk_message_timeline_entry_pair
        FOREIGN KEY (timeline_entry_id, id)
        REFERENCES goal_chat.discussion_timeline_entry (id, message_id) DEFERRABLE INITIALLY DEFERRED,
    -- 锚钉死：entry 必须属于同一 tenant/gc/discussion 且 sequence 相同
    ADD CONSTRAINT fk_message_timeline_entry_anchor
        FOREIGN KEY (timeline_entry_id, tenant_id, goal_chat_id,
                     timeline_discussion_kind, timeline_discussion_id, sequence)
        REFERENCES goal_chat.discussion_timeline_entry
        (id, tenant_id, goal_chat_id, discussion_kind, discussion_id, sequence)
        DEFERRABLE INITIALLY DEFERRED;
```

- 删除：`conversation_id`、`subject_id` 列及其 FK/旧约束/旧索引（`fk_message_conversation`、`fk_message_subject`、`uq_message_sequence`、`uq_message_source_binding` 旧列版、`uq_message_client_submission`、`idx_message_subject_sequence`、`fk_message_execution_same_conversation_subject`、`fk_subject_fork_message_same_goal_chat` 随 fork 列删除）。
- 保留：`sequence`（镜像列，值被 PM-15 复合 FK 钉死等于 entry.sequence）、speaker/message_kind CHECK 矩阵、`uq_message_one_team_reply_per_execution`、`request_payload_fingerprint`、metadata/attachments CHECK、`uq_message_scope_anchor`。
- 重建：`uq_message_source_binding UNIQUE (tenant_id, goal_chat_id, timeline_discussion_kind, timeline_discussion_id, id, message_kind)`（供 execution 源交叉 FK）；`uq_message_discussion_client_submission UNIQUE (tenant_id, goal_chat_id, timeline_discussion_kind, timeline_discussion_id, client_submission_id) WHERE message_kind='user'`（幂等作用域=Discussion）；`fk_message_execution_same_discussion FOREIGN KEY (tenant_id, goal_chat_id, timeline_discussion_kind, timeline_discussion_id, execution_id) REFERENCES goal_chat.execution (tenant_id, goal_chat_id, source_discussion_kind, source_discussion_id, id)`（唯一最终回复绑定 Discussion）。
- 旧 per-type 序号唯一索引（`uq_message_*_sequence`）不再建立：跨类型唯一由 PM-15 单一权威约束承担，避免两个独立唯一索引的「跨表不互斥」缺陷（B3 根因）。

### PM-5 `goal_chat.context_reference`（新表；B3 修订：1:1 绑定统一时间线登记表）

```sql
CREATE TABLE goal_chat.context_reference (
    id                           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id                    uuid NOT NULL,
    goal_chat_id                 uuid NOT NULL,
    timeline_entry_id            uuid NOT NULL,
    target_discussion_kind       text NOT NULL,   -- 'goal' | 'subject'
    target_discussion_id         uuid NOT NULL,
    target_goal_discussion_id    uuid,
    target_subject_discussion_id uuid,
    sequence                     bigint NOT NULL CHECK (sequence >= 1),  -- 目标 Discussion 内统一序号
    source_message_id            uuid NOT NULL,
    created_by                   uuid NOT NULL REFERENCES core.principal(id),
    created_at                   timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_context_reference_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
    CONSTRAINT uq_context_reference_timeline_entry UNIQUE (timeline_entry_id),
    CONSTRAINT chk_context_reference_discussion_kind CHECK (target_discussion_kind IN ('goal','subject')),
    CONSTRAINT chk_context_reference_target_shape CHECK (
        (target_discussion_kind = 'goal' AND target_goal_discussion_id IS NOT NULL
            AND target_goal_discussion_id = target_discussion_id AND target_subject_discussion_id IS NULL)
        OR (target_discussion_kind = 'subject' AND target_subject_discussion_id IS NOT NULL
            AND target_subject_discussion_id = target_discussion_id AND target_goal_discussion_id IS NULL)),
    CONSTRAINT fk_context_reference_goal_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, target_goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_context_reference_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, target_subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_context_reference_source_message
        FOREIGN KEY (tenant_id, goal_chat_id, source_message_id)
        REFERENCES goal_chat.message (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_context_reference_timeline_entry
        FOREIGN KEY (timeline_entry_id)
        REFERENCES goal_chat.discussion_timeline_entry (id) DEFERRABLE INITIALLY DEFERRED,
    CONSTRAINT fk_context_reference_timeline_entry_pair
        FOREIGN KEY (timeline_entry_id, id)
        REFERENCES goal_chat.discussion_timeline_entry (id, context_reference_id) DEFERRABLE INITIALLY DEFERRED,
    CONSTRAINT fk_context_reference_timeline_entry_anchor
        FOREIGN KEY (timeline_entry_id, tenant_id, goal_chat_id,
                     target_discussion_kind, target_discussion_id, sequence)
        REFERENCES goal_chat.discussion_timeline_entry
        (id, tenant_id, goal_chat_id, discussion_kind, discussion_id, sequence)
        DEFERRABLE INITIALLY DEFERRED
);

-- 同目标 Discussion + 同来源消息不重复建引用（普通唯一索引即可：列已归一化）
CREATE UNIQUE INDEX uq_context_reference_unique_pair
    ON goal_chat.context_reference
       (tenant_id, goal_chat_id, target_discussion_kind, target_discussion_id, source_message_id);
CREATE INDEX idx_context_reference_target_sequence
    ON goal_chat.context_reference
       (tenant_id, goal_chat_id, target_discussion_kind, target_discussion_id, sequence);
```

- 字段命名统一（B3）：`target_sequence` 统一为 `sequence`（与 `message.sequence` 同义：该条目在目标 Discussion 统一时间线中的序号）；API `ReferenceView.sequence` 同步。
- 每 Discussion 内跨类型唯一不再依赖「消息侧唯一索引 + 引用侧唯一索引」两个独立约束（它们无法互斥），而由 PM-15 的 `uq_timeline_entry_discussion_sequence` 一条约束统一保证。
- 不复制正文、不转移归属：来源身份=source_message_id；读面 join 呈现来源标识（实时读取；消息不可变且无删除路径，V0.4 §4.3）。
- 生命周期：引用创建后持续保留（DEV-决策-032 D32-2：Alpha 不提供移除/撤销/删除；无 `removed_at` 列、无删除状态、无移除/撤销端点、无等价隐式清理）；无「失效」态；来源 Discussion archived/abolished 后正文照常可读（NIT-4）。
- 同 GoalChat 内引用（FK 作用域锚 + 应用校验）；跨 GoalChat 不在 Alpha 引用语义内。
- 引用创建事务见 PM-12（从目标 Discussion 的 `next_sequence` 取号并写入 PM-15 entry）。

### PM-15 `goal_chat.discussion_timeline_entry`（新增，B3：统一时间线的数据库级跨类型序号完整性）

**设计取舍（方案 A：统一 Timeline Entry 登记表）**：Message 与 ContextReference 各自引用一个登记行，登记行承载 `(discussion, sequence, entry_kind)`；序号唯一约束只存在于登记表一处，因此数据库天然阻止「同一 Discussion 中 Message 与 ContextReference 使用相同 sequence」，以及同类重复。备选方案（触发器维护单表序列 / 排他约束）均需要额外锁或无法声明式保证 exactly-one；方案 A 用标准 PK/UNIQUE/FK/CHECK 完成全部约束，无触发器参与唯一性。

```sql
CREATE TABLE goal_chat.discussion_timeline_entry (
    id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id            uuid NOT NULL,
    goal_chat_id         uuid NOT NULL,
    discussion_kind      text NOT NULL,          -- 'goal' | 'subject'
    discussion_id        uuid NOT NULL,          -- goal_discussion.id 或 subject_discussion.id
    goal_discussion_id   uuid,
    subject_discussion_id uuid,
    sequence             bigint NOT NULL,        -- Discussion 内跨类型唯一、严格递增
    entry_kind           text NOT NULL,          -- 'message' | 'context_reference'
    message_id           uuid,                   -- kind=message 时非空（1:1）
    context_reference_id uuid,                   -- kind=context_reference 时非空（1:1）
    created_at           timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_timeline_entry_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
    -- ★ B3 核心约束：同一 Discussion 内跨类型唯一序号（discussion_kind+discussion_id 标识 Discussion）
    CONSTRAINT uq_timeline_entry_discussion_sequence
        UNIQUE (tenant_id, discussion_kind, discussion_id, sequence),
    -- 子表复合 FK 目标：discussion + sequence 全锚定
    CONSTRAINT uq_timeline_entry_addressable
        UNIQUE (id, tenant_id, goal_chat_id, discussion_kind, discussion_id, sequence),
    -- 1:1 互指唯一键
    CONSTRAINT uq_timeline_entry_message UNIQUE (message_id),
    CONSTRAINT uq_timeline_entry_reference UNIQUE (context_reference_id),
    CONSTRAINT uq_timeline_entry_pair_message UNIQUE (id, message_id),
    CONSTRAINT uq_timeline_entry_pair_reference UNIQUE (id, context_reference_id),
    CONSTRAINT chk_timeline_entry_kind CHECK (entry_kind IN ('message','context_reference')),
    CONSTRAINT chk_timeline_entry_sequence CHECK (sequence >= 1),
    CONSTRAINT chk_timeline_entry_discussion_kind CHECK (discussion_kind IN ('goal','subject')),
    CONSTRAINT chk_timeline_entry_discussion_shape CHECK (
        (discussion_kind = 'goal' AND goal_discussion_id IS NOT NULL
            AND goal_discussion_id = discussion_id AND subject_discussion_id IS NULL)
        OR (discussion_kind = 'subject' AND subject_discussion_id IS NOT NULL
            AND subject_discussion_id = discussion_id AND goal_discussion_id IS NULL)),
    CONSTRAINT chk_timeline_entry_child_shape CHECK (
        (entry_kind = 'message' AND message_id IS NOT NULL AND context_reference_id IS NULL)
        OR (entry_kind = 'context_reference' AND context_reference_id IS NOT NULL AND message_id IS NULL)),
    CONSTRAINT fk_timeline_entry_goal_chat FOREIGN KEY (tenant_id, goal_chat_id)
        REFERENCES goal_chat.goal_chat (tenant_id, id),
    CONSTRAINT fk_timeline_entry_goal_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_timeline_entry_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_timeline_entry_message
        FOREIGN KEY (tenant_id, goal_chat_id, message_id)
        REFERENCES goal_chat.message (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED,
    CONSTRAINT fk_timeline_entry_context_reference
        FOREIGN KEY (tenant_id, goal_chat_id, context_reference_id)
        REFERENCES goal_chat.context_reference (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED
);
```

**exactly-one 保证（声明式，无触发器）**：

| 方向 | 声明式机制 | 结论 |
|---|---|---|
| 每个 Message 恰有一个 message-kind Entry | `message.timeline_entry_id NOT NULL UNIQUE` + `fk_message_timeline_entry`（→ entry.id）+ `fk_message_timeline_entry_pair (timeline_entry_id, id) → entry(id, message_id)`（延迟） | message 必须指向一个 entry，且该 entry 的 `message_id` 必须等于该 message.id |
| 每个 Entry(message-kind) 恰有一个 Message | `chk_timeline_entry_child_shape`（kind=message ⇒ `message_id NOT NULL AND context_reference_id IS NULL`）+ `fk_timeline_entry_message`（延迟）+ `uq_timeline_entry_message` | entry 必须指向存在的 message；反向 FK 保证该 message 只指向同 id 的 entry（否则 `uq_timeline_entry_message` 冲突），不可「一 entry 多 message」或「错配」 |
| ContextReference 侧对偶 | `context_reference.timeline_entry_id NOT NULL UNIQUE` + `fk_context_reference_timeline_entry` + `fk_context_reference_timeline_entry_pair (timeline_entry_id, id) → entry(id, context_reference_id)`（延迟）+ entry 侧 `fk_timeline_entry_context_reference` + `uq_timeline_entry_reference` + `chk_timeline_entry_child_shape` | 与 Message 侧同构的 1:1 恰好一个 |
| 锚一致 | `fk_message_timeline_entry_anchor` / `fk_context_reference_timeline_entry_anchor` 把子表的 `(tenant, gc, discussion_kind, discussion_id, sequence)` 钉死等于 entry 对应列 | 子表 `message.sequence` / `context_reference.sequence` 不得与 entry.sequence 或 Discussion 偏离 |
| 跨类型唯一 | `uq_timeline_entry_discussion_sequence (tenant_id, discussion_kind, discussion_id, sequence)` | 同一 Discussion 内所有 kind 共用一个序号空间，重复（同类或跨类）INSERT 立即被唯一索引拒绝 |
| 无孤儿 Entry | 延迟 FK + CHECK + 上述互指唯一 | 提交时不存在无子条目的 Entry，也不存在无 Entry 的子条目 |

**B3 严格追加写入函数与调用路径（修订轮 3；**修订轮 4 B3-1 函数能力隔离**；完整 DDL 见 SQL 候选 §3 S9）**：

修订轮 2 的 `trg_timeline_entry_sequence_guard` 仅断言 `NEW.sequence <= next_sequence`，无法阻止直接 SQL 插入旧序号（如 next_sequence=10 时插 sequence=7），破坏严格追加与 keyset 分页。修订轮 3 改为**唯一权威写入函数 + 严格相等守卫 + 权限收敛**。修订轮 4 复审指出：`goal_chat.timeline_allocated` 是调用者可自行设置的 GUC，可伪造，不能作为「唯一合法追加函数」的安全证明；故修订轮 4 改为**专用函数执行角色 + 函数所有权 + current_user 能力校验**：

```sql
goal_chat.append_discussion_timeline_entry(
    p_tenant_id, p_goal_chat_id, p_discussion_kind, p_discussion_id,
    p_entry_kind, p_entry_id, p_message_id, p_context_reference_id)
RETURNS goal_chat.discussion_timeline_entry
-- SECURITY DEFINER；owner = aipm_timeline_fn（专用函数执行角色，NOLOGIN/NOSUPERUSER/NOINHERIT）；
-- SET search_path = goal_chat, core, pg_temp（函数 proconfig 锁定）；仅授予 aipm_app EXECUTE；
-- 不再设置/读取任何 GUC 凭据（原 goal_chat.timeline_allocated 已废弃，设置无效果）
-- 1) goal_chat 行 FOR UPDATE（R3 首锁；校验 status='active'）
-- 2) 目标 Discussion：subject 路径按 PM-14 锁序先锁 subject 行再锁 subject_discussion 行；
--    校验 status='active'（archived/legacy_inactive → discussion_archived）
-- 3) UPDATE discussion SET next_sequence = next_sequence + 1 RETURNING → 唯一合法 v_seq
-- 4) 防御断言 v_seq = max(entry.sequence) + 1（同 Discussion 行锁下稳定）
-- 5) INSERT discussion_timeline_entry(sequence=v_seq) —— 触发器校验 current_user = 'aipm_timeline_fn'
-- 6) RETURN entry；与调用方同事务的 message / context_reference / execution 共同 COMMIT
```

**B3-1 能力隔离与角色/所有权矩阵（修订轮 4 新增）**：

| 角色 | 登录/属性 | 所有权 / 权限 | 可做什么 | 不可做什么 / 边界 |
|---|---|---|---|---|
| `aipm_app` | LOGIN 运行期应用角色（非超级用户、非 BYPASSRLS） | 无表/函数所有权；`SELECT` 时间线与讨论表、`UPDATE(subject_discussion.status, archived_at)`、`EXECUTE append_discussion_timeline_entry` 等 | 经统一函数取号并同事务写 message/context_reference；正常业务读写 | 不能直接 INSERT/UPDATE/DELETE `discussion_timeline_entry`；不能 UPDATE `next_sequence`；**不是** `aipm_timeline_fn` 成员（不能 `SET ROLE`）；设置旧 GUC 无效 |
| `aipm_timeline_fn` | **NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE** 专用函数执行角色 | `append_discussion_timeline_entry` 属主（SECURITY DEFINER）；**schema USAGE：`goal_chat`、`core`（修订轮 5；显式 GRANT，不依赖 PUBLIC）**；表权限仅：`discussion_timeline_entry` INSERT/SELECT；`goal_discussion`/`subject_discussion` SELECT + `UPDATE(next_sequence)`；`goal_chat`/`subject` SELECT + 行锁最小列 UPDATE(id) | 仅在执行所拥有的 append 函数时以 `current_user='aipm_timeline_fn'` 通过触发器能力校验，取号 + 插入 entry | 无登录会话；未被任何 app/分诊角色持有成员资格；不能被 `SET ROLE` 冒用；无 entry UPDATE/DELETE/TRUNCATE、无 schema CREATE；无表/函数所有权之外的多余权限 |
| `aipm_migrator` | 迁移/DDL 属主（LOGIN 仅迁移期，受信任） | schema/表/触发器/守卫函数属主；可在部署 bootstrap 持有 `aipm_timeline_fn` 成员资格用于 `ALTER FUNCTION ... OWNER TO`；不用于运行期连接 | 执行 0087/0088 DDL 与 S4 历史回填（S9 触发器建立之前） | 运行期直接 INSERT entry 也会被触发器 `current_user <> 'aipm_timeline_fn'` 拒绝；但其属主 DDL 能力（DISABLE TRIGGER/ALTER OWNER/DROP）属受信边界 |
| 数据库管理员 / 超级用户 | DBA | 可为任意角色、改写/禁用触发器、改函数属主 | — | **明确不防御**：拥有超级用户权限的管理员可绕过所有数据库约束；测试若需用属主/DBA 构造负向条件，必须标注为管理员信任边界测试 |

- **可信能力来源**：`current_user` 校验（`SECURITY DEFINER` 函数体内恒为函数属主 `aipm_timeline_fn`），不是可伪造 GUC。应用/普通角色无法 `SET ROLE aipm_timeline_fn`（无成员资格，0087 §1.0 与 0088 S12 A11 / D-7 校验并拒绝迁移）；直接 SQL 的 `current_user` 是会话角色（如 `aipm_app`），在入口先被权限拒绝，纵深触发器亦拒绝。
- **权限收敛**：**schema USAGE（修订轮 5）**：`GRANT USAGE ON SCHEMA goal_chat TO aipm_timeline_fn; GRANT USAGE ON SCHEMA core TO aipm_timeline_fn;`（不授予 PUBLIC；表权限不能替代 schema USAGE；`aipm_timeline_fn` 实际访问对象仅在 `goal_chat`，`core` 为固定 search_path 组成成员）。`REVOKE CREATE ON SCHEMA goal_chat FROM PUBLIC, aipm_app`；`REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON discussion_timeline_entry FROM PUBLIC, aipm_app, 分诊角色, aipm_timeline_fn`，再仅向 `aipm_timeline_fn` 授予 `INSERT, SELECT`；`REVOKE UPDATE ON goal_discussion/subject_discussion FROM PUBLIC, aipm_app, 分诊角色`，仅向 `aipm_app` 授予 `subject_discussion(status, archived_at)`、向 `aipm_timeline_fn` 授予 `UPDATE(next_sequence)`；`REVOKE DELETE ON message/context_reference FROM PUBLIC, aipm_app, 分诊角色`；`REVOKE ALL ON FUNCTION append... FROM PUBLIC,...` 后仅向 `aipm_app` 授予 EXECUTE，最后 `ALTER FUNCTION ... OWNER TO aipm_timeline_fn`。`aipm_timeline_fn` 对 `goal_chat`/`subject` 的列级 `UPDATE(id)` 仅用于满足 PostgreSQL `SELECT ... FOR UPDATE` 所需的「至少一列 UPDATE」权限，函数本身不修改这些列。**迁移事务尾部 A11 断言（修订轮 5）**以真实 catalog/ACL 函数（`pg_roles`/`pg_auth_members`/`has_schema_privilege`/`has_function_privilege`/`has_table_privilege`/`has_column_privilege`/`pg_proc.prosecdef`/`proconfig`）校验上述全部状态，缺 schema USAGE 或任一权限漂移即 `assert_failed[A11-n]` 使 0088 整体回滚；D-7 提供迁移后同口径只读核验（应返回 0 行）。
- **严格相等守卫**：`trg_timeline_entry_strict_append`（BEFORE INSERT OR UPDATE OR DELETE）在 INSERT 时要求 `current_user = 'aipm_timeline_fn'`（否则 `timeline_entry_direct_insert_forbidden`）且 `NEW.sequence = 目标 Discussion.next_sequence`（严格相等，既拒旧序号 7，也拒 >next_sequence）；在 UPDATE/DELETE 时无条件 RAISE `timeline_entry_immutable`。`trg_*_next_sequence_guard`（BEFORE INSERT OR UPDATE）要求 INSERT 初值只能为 0、UPDATE 的 `next_sequence` 只能由 `current_user='aipm_timeline_fn'` 精确 +1，禁止回退、跳变或人工改写。
- **回滚语义**：取号、更新 `next_sequence`、登记行与子行同一事务；回滚撤销全部三者，不留下空洞或孤儿；已提交序列恒为 1..n 连续、单调递增、不可复用。
- **`uq_timeline_entry_discussion_sequence` 保留**为跨类型唯一最终兜底（B3 修订轮 2 成果不回退）。

**现有 Message / ContextReference 创建流程的收敛（非仅新增函数名称）**：

| 调用路径 | 修订轮 3 具体要求 |
|---|---|
| `POST .../discussions/{did}/messages`（`crates/pm-application/src/goal_chat/mod.rs` append_message） | 幂等键 `client_submission_id` 命中先直接重放（**不取号**）；未命中则同事务先调 `append_discussion_timeline_entry(entry_kind='message')` 得 `entry_id`/`v_seq`，再 INSERT `goal_chat.message`（含 `timeline_entry_id` 与 `sequence=v_seq`），再 INSERT execution（queued）；COMMIT 校验 DEFERRABLE FK |
| `POST .../discussions/{did}/context-references` | 同对唯一索引命中先重放既有引用（**不取号**）；未命中则同事务先调 `append_discussion_timeline_entry(entry_kind='context_reference')`，再 INSERT `context_reference` |
| Worker 最终回复（`apps/ai-pm-worker/src/main.rs`） | 持 claim/fencing 与 `write_epoch` 栅栏后，调用**同一** `append_discussion_timeline_entry`，再 INSERT `message(team_reply)` + UPDATE execution completed；不另建取号路径 |
| 0088 历史回填（S4） | 在 S9 建立严格追加函数/触发器之前以 `aipm_migrator` 身份批量写入登记行并回填 `next_sequence=max(sequence)`；S9 之后运行期只能走统一函数 |

**删除、归档与撤销策略**：

- **已登记 Timeline Entry**：禁止修改 `sequence`、`discussion_kind`/`discussion_id`、`entry_kind`、`message_id`/`context_reference_id` 及任何列；禁止物理删除（触发器 + 权限双重保证）。
- **已登记 Message / ContextReference**：`trg_message_timeline_immutable` / `trg_context_reference_timeline_immutable` 禁止删除，并禁止修改身份锚列（`id`/`tenant_id`/`goal_chat_id`/`timeline_entry_id`/`sequence`/Discussion 锚/`source_message_id` 等）；子表删除亦被应用角色 `REVOKE DELETE` 拒绝。
- **归档/废除**：仅 status 翻转，不触碰 entry 与子行，历史永久可读（NIT-4）；归档后 `append_discussion_timeline_entry` 拒绝新追加（409 `discussion_archived`），已发出的分页游标仍可继续读取历史。
- **历史物理删除与撤销/隐藏**：不允许物理删除，序号不回收不复用；DEV-决策-032 D32-2 已裁决 Alpha 不提供 Context Reference 移除/撤销/删除能力，不新增删除状态或删除端点；将来如需改变语义，须由 Owner 另行作出新的产品决策，本候选不预定义。
- 无「引用失效」状态：来源消息不可删，引用 entry 永久可解析。

**迁移现存 Message 的顺序生成规则**（B1/B3 衔接，SQL 见 [SQL 候选](MIGRATION-0084-0085-EXECUTABLE-SQL.md) S4）：

1. 目标 Discussion：旧 root 的消息 → 该 GoalChat 的 GoalDiscussion（沿用原 main_conversation id）；其余 subject 的消息 → 该 subject 的 SubjectDiscussion。
2. 在每个目标 Discussion 内按 `(旧 conversation sequence ASC, 旧 message.id ASC)` 确定性排序，`row_number() = 1..n` 作为**新统一序号**（重编号；旧全局序号不保留——Owner 知情点①）。
3. 每条 message 生成 1 条 `entry_kind='message'` 的 entry，`entry.sequence = 新序号`、`entry.message_id = m.id`；`message.sequence`、`message.timeline_entry_id` 与 entry 互指回填。
4. `next_sequence := max(entry.sequence)`（无消息=0）。历史无 ContextReference 行，故迁移后每条 Discussion 的统一序号恰为 1..n（无重复、无空洞，事务尾断言校验）。

### PM-6 `goal_chat.execution`（原地改造：源 Discussion 固定，I-08；B3 最小调整：归一化源 Discussion 列）

```sql
ALTER TABLE goal_chat.execution
    ADD COLUMN source_discussion_kind       text,   -- 'goal' | 'subject'（回填后 NOT NULL）
    ADD COLUMN source_discussion_id         uuid,   -- 回填后 NOT NULL
    ADD COLUMN source_goal_discussion_id    uuid,
    ADD COLUMN source_subject_discussion_id uuid;
-- 回填后：
ALTER TABLE goal_chat.execution
    ALTER COLUMN source_discussion_kind SET NOT NULL,
    ALTER COLUMN source_discussion_id SET NOT NULL,
    ADD CONSTRAINT chk_execution_source_discussion_kind CHECK (source_discussion_kind IN ('goal','subject')),
    ADD CONSTRAINT chk_execution_source_discussion_shape CHECK (
        (source_discussion_kind = 'goal' AND source_goal_discussion_id IS NOT NULL
            AND source_goal_discussion_id = source_discussion_id AND source_subject_discussion_id IS NULL)
        OR (source_discussion_kind = 'subject' AND source_subject_discussion_id IS NOT NULL
            AND source_subject_discussion_id = source_discussion_id AND source_goal_discussion_id IS NULL)),
    ADD CONSTRAINT fk_execution_source_goal_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, source_goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT fk_execution_source_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, source_subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT uq_execution_reply_binding
        UNIQUE (tenant_id, goal_chat_id, source_discussion_kind, source_discussion_id, id),
    ADD CONSTRAINT fk_execution_source_message
        FOREIGN KEY (tenant_id, goal_chat_id, source_discussion_kind, source_discussion_id,
                     source_message_id, source_message_kind)
        REFERENCES goal_chat.message
        (tenant_id, goal_chat_id, timeline_discussion_kind, timeline_discussion_id, id, message_kind);

-- 串行守卫（单一索引覆盖两类 Discussion）：
CREATE UNIQUE INDEX uq_execution_one_active_per_discussion
    ON goal_chat.execution (tenant_id, goal_chat_id, source_discussion_kind, source_discussion_id)
    WHERE status IN ('queued','running');
```

- 删除 `conversation_id`、`source_subject_id` 及旧 FK `fk_execution_conversation`、`fk_execution_source_subject`、旧 `fk_execution_source_message`、旧 `uq_execution_reply_binding`、旧索引 `uq_execution_one_active_per_subject`。
- 保留：`uq_execution_one_per_source_message`、`claim_generation`/lease fencing、status CHECK 矩阵、attempt/available_at/failure/deadline_at、`idx_execution_claimable`、`idx_execution_expired_lease`、`uq_execution_scope_anchor`。
- message 最终回复绑定重建为 `fk_message_execution_same_discussion`（PM-4）。
- 废除守卫（PM-11）改为：`source_discussion_kind='subject' AND source_discussion_id=<目标 SD id> AND status IN ('queued','running')`。

### PM-7 `goal_chat.context_manifest`（零 DDL 变更）

- 结构保留（含 0083 用量列）；`manifest jsonb` 内容按修订候选 §D 记录；`fingerprint` 语义不变。

### PM-8 `goal_chat.output`（provenance 扩展，V0.4 §6.2/I-09）

```sql
ALTER TABLE goal_chat.output
    ADD COLUMN provenance_goal_discussion_id    uuid,
    ADD COLUMN provenance_subject_discussion_id uuid,
    ADD CONSTRAINT chk_output_provenance_xor
        CHECK ((provenance_goal_discussion_id IS NOT NULL) <> (provenance_subject_discussion_id IS NOT NULL)),
    ADD CONSTRAINT fk_output_provenance_goal_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, provenance_goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT fk_output_provenance_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, provenance_subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id);
-- 删除 source_subject_id 及其 FK fk_output_source_subject
```

- owner 语义不变：output 归属 `goal_chat_id`（GoalChat）；任何 Subject 操作/废除不触碰（I-09/AC-25）。
- `output_source` 行原样；message id 不变。

### PM-9 `goal_chat.goal_chat`（GoalChat 行）

1. `DROP CONSTRAINT fk_goal_chat_current_subject` + `DROP COLUMN current_subject_id`（U-1 缺省：不持久化当前 Discussion）。
2. 反向列 `goal_discussion_id uuid`（回填后 NOT NULL + UNIQUE + DEFERRABLE FK，见 PM-13；**修正修订轮 1 PM-13 的 FK 列数错误：引用列为 `(tenant_id, id, goal_discussion_id)`**）：
   ```sql
   ALTER TABLE goal_chat.goal_chat
       ADD COLUMN goal_discussion_id uuid,
       ADD COLUMN write_epoch bigint NOT NULL DEFAULT 1,
       ADD CONSTRAINT chk_goal_chat_write_epoch CHECK (write_epoch >= 1);
   -- 回填后：
   ALTER TABLE goal_chat.goal_chat
       ALTER COLUMN goal_discussion_id SET NOT NULL,
       ADD CONSTRAINT uq_goal_chat_one_goal_discussion UNIQUE (tenant_id, goal_discussion_id),
       ADD CONSTRAINT fk_goal_chat_goal_discussion
           FOREIGN KEY (tenant_id, id, goal_discussion_id)
           REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED;
   ```
3. `write_epoch` 递增/校验时机与修订轮 1 相同；`revision` 保留。

### PM-11 废除事务（PM-14 锁序；R3/R4 不变）

```text
1. LOCK goal_chat 行 FOR UPDATE                 -- 普适首锁；验证 status='active'
2. LOCK 直接父 subject 行 FOR UPDATE            -- 由目标行 derived_from_subject_id 解析
3. LOCK 目标 subject 行 FOR UPDATE              -- 验证 status='active'（legacy_inactive/abolished 拒绝）
4. LOCK 目标 subject_discussion 行 FOR UPDATE
5. 守卫：EXISTS(execution WHERE source_discussion_kind='subject' AND source_discussion_id=<目标 SD>
        AND status IN ('queued','running')) → 任一存在整体 ROLLBACK，409
6. UPDATE subject <父> SET current/final pointer = NULLIF(..., <目标id>)
7. UPDATE subject SET status='abolished', abolished_at=now()   -- PM-10-B 触发器通过
8. UPDATE subject_discussion SET status='archived', archived_at=now()
9. COMMIT —— 不触碰 timeline entry/message/execution/context_manifest/output/context_reference/team_member
```

### PM-12 其他写路径事务要点（B3 同步）

| 操作 | 事务要点 |
|---|---|
| 创建 GoalChat | 预生成双 id；INSERT goal_discussion（next_sequence=0）+ INSERT goal_chat（携带 goal_discussion_id）；DEFERRED FK 提交边界校验；不创建 Subject（AC-01）；collaboration_mode 缺省 single_lead |
| 创建 Subject / 派生 | goal_chat 行 FOR UPDATE（active）→ 预生成 subject_id + sd_id → INSERT subject（subject_discussion_id=sd_id）+ INSERT subject_discussion（subject_id=sid）；零继承；派生仅写 derived_from_subject_id；幂等 `client_request_id` |
| 追加消息 | 幂等命中先重放（不取号）→ 同事务调用 `append_discussion_timeline_entry(entry_kind='message')`（SECURITY DEFINER，owner=`aipm_timeline_fn`；内部按 PM-14 锁序：goal_chat 首锁 → subject → 目标 SD/GD；只分配 `next_sequence+1` 并以 `current_user=aipm_timeline_fn` 通过能力守卫写登记行；不依赖 GUC）→ INSERT message（同 `entry_id`/`v_seq`/Discussion 锚）→（需要时）INSERT execution（queued）→ COMMIT（延迟 FK 校验 exactly-one） |
| 创建引用 | 同对命中先重放（不取号）→ 同事务调用 `append_discussion_timeline_entry(entry_kind='context_reference')` → INSERT context_reference（同 `entry_id`/`v_seq`/目标 Discussion 锚/source_message_id）→ COMMIT |
| 指针设置/改选/清空 | goal_chat 行 FOR UPDATE → subject 行 UPDATE；PM-10 触发器 + 直接子级 FK 兜底；不触碰其他行 |
| 正式命名 | goal_chat 行 FOR UPDATE → subject 行 UPDATE（title + official_name_confirmed_by=调用者 principal + at=now()）；active human 服务端实核（R7-2） |
| GoalChat 终态 | 前置无 queued/running execution；completed/cancelled 同事务 `write_epoch = write_epoch + 1` |
| 异步最终回复 | Worker 持 claim（fencing）→ 提交边界验证 goal_chat.status='active' AND write_epoch 匹配 → 调用同一 `append_discussion_timeline_entry(kind='message')` → INSERT message(team_reply) + UPDATE execution completed（唯一最终回复索引兜底） |

**终态统一行为矩阵（R7-3）**：不变（全部用户写 409 `goal_chat_not_active`；读取放行；Worker 由 write_epoch 拒绝）。

### PM-13 1:1「恰好一个」约束（R1；B1 修正 FK 列）

```sql
-- GoalChat 侧（回填后执行；FK 引用列改正为三列）
ALTER TABLE goal_chat.goal_chat
    ALTER COLUMN goal_discussion_id SET NOT NULL,
    ADD CONSTRAINT uq_goal_chat_one_goal_discussion UNIQUE (tenant_id, goal_discussion_id),
    ADD CONSTRAINT fk_goal_chat_goal_discussion
        FOREIGN KEY (tenant_id, id, goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id)
        DEFERRABLE INITIALLY DEFERRED;

-- Subject 侧（root 行删除后执行）
ALTER TABLE goal_chat.subject
    ALTER COLUMN subject_discussion_id SET NOT NULL,
    ADD CONSTRAINT uq_subject_one_subject_discussion UNIQUE (tenant_id, subject_discussion_id),
    ADD CONSTRAINT fk_subject_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id)
        DEFERRABLE INITIALLY DEFERRED;
```

| 设计问项 | 答案 |
|---|---|
| 为何双向互指 FK 而非延迟约束触发器？ | 触发器可被 `DISABLE TRIGGER` 旁路；声明式 FK 在提交边界必然校验 |
| NOT NULL 为何不可延迟？ | PostgreSQL NOT NULL 即时校验 → 创建事务预生成双 id |
| 聚合创建事务执行顺序 | 预生成 ids → INSERT 正向行（携带对方 id）→ INSERT 反向行（携带对方 id）→ COMMIT 校验 |
| 并发创建如何防重 | 正向 UNIQUE 即时拒绝重复；孤儿由反向 NOT NULL 阻止；API 幂等键兜底 |
| 删除/归档如何保持 | Alpha 无 DELETE；终态/废除为 status 翻转不动互指列；未来删除须单事务同删两行 |
| 迁移时如何保持 | 回填后统一 `SET NOT NULL + ADD FK`，事务提交边界一次校验全库（约束即迁移自检） |
| 对应测试 | BT-GC-02/03、BT-SJ-03、BT-MIG-04 |

### PM-14 全局锁序与并发交错（R3；B3 更新）

全局锁序不变：`goal_chat 行 (FOR UPDATE) → 直接父 subject → 目标子 subject → subject_discussion → goal_discussion / message / execution / member_assignment / output / context_reference / discussion_timeline_entry`（新行 INSERT 的 FK 校验取 KEY SHARE）。**分诊治理锁（修订轮 4）**位于域锁之前：`subject_triage_batch FOR SHARE → subject_triage_owner_decision FOR SHARE → goal_chat FOR UPDATE → subject FOR UPDATE → INSERT subject_legacy_triage`；`revoke_owner_decision` 仅取决策行 `FOR UPDATE`，`close_triage_batch` 仅取批次行 `FOR UPDATE`，`open_triage_batch` 仅取决策行 `FOR SHARE`——三者均不取任何域锁，故与 PM-14 域锁及彼此无环。

| 写路径 | 显式取锁（顺序） | 隐式锁 | 串行化点 |
|---|---|---|---|
| 分诊 `record_subject_legacy_triage`（修订轮 4） | batch FOR SHARE → decision FOR SHARE → goal_chat FOR UPDATE（按初次读取候选）→ subject FOR UPDATE | decision/batch FK、ledger INSERT | 决策行锁与撤销互斥；批次行锁与关闭互斥；Subject 行锁串行化同 Subject 分诊；锁后二次归属验证 |
| 授权撤销 `revoke_owner_decision`（修订轮 4） | decision FOR UPDATE | revocation FK（decision KEY SHARE 已被 UPDATE 覆盖） | 决策行：撤销先持锁则分诊等待后看到撤销；分诊先持 SHARE 则撤销等待其提交，已提交分诊行保留并由 G-2 拒绝 |
| 批次关闭 `close_triage_batch`（修订轮 4） | batch FOR UPDATE | closure FK | 批次行：关闭先持锁则新分诊等待后 `triage_batch_closed`；分诊先持 SHARE 则关闭等待其提交，既有分诊有效仅阻止新增 |
| 建立批次 `open_triage_batch`（修订轮 4） | decision FOR SHARE | batch INSERT/FK | 决策行：与撤销互斥；撤销已提交则拒绝开批次 |
| 创建 GoalChat 聚合 | 无（全新行 INSERT×2） | goal_chat 行 KEY SHARE（discussion FK） | 新聚合无竞争 |
| 创建 Subject/派生 | goal_chat FOR UPDATE → INSERT subject + SD | goal_chat/subject KEY SHARE | goal_chat 行 |
| 追加消息 | goal_chat FOR UPDATE → 目标 Discussion 行 UPDATE 取号（行锁）→ INSERT entry → INSERT message → INSERT execution | discussion KEY SHARE、entry/message FK | goal_chat 行 + discussion 行锁；`uq_timeline_entry_discussion_sequence` 唯一索引兜底 |
| 创建引用 | goal_chat FOR UPDATE → 目标 Discussion 行 UPDATE 取号（行锁）→ INSERT entry → INSERT context_reference | discussion KEY SHARE、source message KEY SHARE、entry FK | 同上（与消息同一计数器/同一行锁） |
| 指针 PUT | goal_chat FOR UPDATE → 父 subject FOR UPDATE | 目标 subject KEY SHARE；PM-10 读 | goal_chat 行 |
| 废除（PM-11） | goal_chat → 父 subject → 目标 subject → 目标 SD | 守卫 EXISTS 索引读 | goal_chat 行 |
| 正式命名 | goal_chat FOR UPDATE → subject FOR UPDATE | principal KEY SHARE | goal_chat 行 |
| Execution claim（现行） | goal_chat FOR UPDATE → execution FOR UPDATE SKIP LOCKED | — | goal_chat 行 |
| Worker finalize/最终回复 | goal_chat FOR UPDATE → execution FOR UPDATE（fenced）→ discussion 行取号 → INSERT entry+message | discussion KEY SHARE | goal_chat 行 |
| GoalChat 终态 | goal_chat FOR UPDATE → execution UPDATE | member_assignment | goal_chat 行 |

**并发交错测试矩阵（BT-CONC 系列，实现任务交付，真实并发连接 ≥50 次/例）**：BT-CONC-01…08 同修订轮 1；**BT-CONC-09（扩展）**：引用创建 vs 同 Discussion 追加消息并发（以及双消息/双引用）→ 统一序号互不重复、无空洞、`next_sequence = max(sequence)`；**BT-CONC-10** 全用例组合回归 + 新增终态断言「无 entry 与子行失配、无跨类型重号」。若出现死锁即设计缺陷返工。

**事务隔离级别要求（修订轮 5 B2-1；锁序不变）**：上述分诊治理锁（`batch → decision → goal_chat → subject`）下的锁后重检（`EXISTS revocation` / `EXISTS batch_closure` / 归属二次验证）依赖 PostgreSQL `READ COMMITTED` 的**每条语句取最新已提交快照**语义；在 `REPEATABLE READ` / `SERIALIZABLE` 下事务级固定快照无法看到锁等待期间另一事务提交的撤销/关闭行，行锁本身不能弥补。因此五个受控写入入口（`record_owner_decision_verification`、`revoke_owner_decision`、`open_triage_batch`、`close_triage_batch`、`record_subject_legacy_triage`）在 `BEGIN` 后**第一条执行语句**调用 `goal_chat.assert_triage_transaction_isolation(<入口名>)`（SECURITY INVOKER，读取 `current_setting('transaction_isolation')`）；不等于 `read committed` 时立即 `RAISE EXCEPTION 'triage_transaction_isolation_unsupported: ...'`，在任何业务写入之前 fail-closed、事务回滚。该检查在每个受控函数内部而非仅 API 层，任何直接 SQL 调用同样受检；`SECURITY DEFINER` 不改变调用事务隔离级别，函数内不尝试 `SET TRANSACTION` 切换；只读辅助函数（principal 解析、快照/摘要）无 DML，不构成绕过入口。应用/可信服务调用方须以 `BEGIN ISOLATION LEVEL READ COMMITTED`（或默认 READ COMMITTED 会话）开启事务。

## 3. 与 DEV-TASK-168 已合并行为的兼容边界（零回归声明）

| 已合并行为（master@05cbe10f） | 本设计的处置 |
|---|---|
| member_team 编排（DAG/失败隔离/重试预算等） | 不触碰；member_assignment FK 指向 execution(id) 不变 |
| fencing：claim_generation + lease 四元组 + deadline | 保留全部；claim/finalize 事务仅源 Discussion 锚列变化 |
| collaboration_mode | 保留于 goal_chat 行；与 GoalDiscussion 无 member 维度正交 |
| usage 记账挂 context_manifest | 保留 |
| Execution 级取消 / 参与视图 / collab-mode PATCH | 路由/语义保留 |
| `uq_execution_one_active_per_subject` → per-Discussion | 语义等价重锚定（同 Discussion 串行）；既有测试同步重写 |

## 4. Migration 策略候选（修订轮 2：可执行 SQL 在独立文件）

### 4.0 迁移身份、编号与边界

- **两个迁移文件**（原因：inactive 分诊台账必须在正式迁移回滚后仍存在，必须是独立已提交迁移；sqlx 迁移版本号必须纯数字）：
  1. `migrations/0087_goal_chat_inactive_triage_prep.sql` —— 阶段 A：inactive 分诊准备（additive DDL，独立事务提交；旧表/旧 CHECK/旧应用读写零变化）。
  2. `migrations/0088_goal_chat_v04_discussion_model.sql` —— 阶段 C：正式 V0.4 迁移（即任务书所称「正式 Migration 0087」正文；编号顺延 1；实现 Task 开工时以 `ls migrations/` 复核取号）。
- 完整可执行 SQL、逐步前置/结果/断言、依赖顺序核对表：[MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md)。
- **非 goal_chat 表零触碰**（除 `core.principal(id)` / `core.tenant(id)` 原有 FK 引用与 0088 中 `goal_chat` schema 内对象外，0079–0083 及其他域不动）。
- **B2/B3 能力角色前置（修订轮 3，修订轮 4 增补 `aipm_timeline_fn`）**：0087 校验 `aipm_migrator`、`aipm_app`、`aipm_triage_verifier`、`aipm_triage_authorizer`、`aipm_timeline_fn` 五个数据库能力角色已存在并收敛 GRANT/REVOKE；`aipm_timeline_fn` 必须 `NOLOGIN`、非特权、且不是 `aipm_app`/分诊角色的成员（不可 SET ROLE），仅 `aipm_migrator` 可为转移函数属主持有其成员资格；运行时/分诊角色不得为超级用户/BYPASSRLS。沿用 `core.principal.id` 唯一人类身份体系，不创建第二套用户身份；当前单角色部署事实（`apps/pm-api/src/main.rs` 同一 `DATABASE_URL` 同时跑迁移与业务）下分诊与严格追加不可获得数据库级隔离，角色分离为硬前置（见 SQL 候选 §0）。**管理员信任边界**：`aipm_migrator`（属主 DDL 能力）与 DBA/超级用户为受信边界，不声称防御超级用户。
- 0088 单一事务 DDL+DML（sqlx 默认事务；手工 `psql --single-transaction`）：任一步失败整体回滚，不产生半迁移态。
- 不做任何数据库写入/迁移执行（本任务仅设计）。

### 4.1 R6 前置证据：旧 `inactive` 的语义核验结论（不变）

| 证据 | 位置（@05cbe10f / 本地 a226774d） | 结论 |
|---|---|---|
| subject.status 唯一定义 | `migrations/0076_goal_chat.sql`：`status text DEFAULT 'active' NOT NULL` + `CONSTRAINT chk_subject_status CHECK (status IN ('active','inactive'))` | 旧域仅两值；无迁移回填 inactive |
| subject.status 全部写入点 | `crates/pm-application/src/goal_chat/mod.rs:373-376`（根创建）、`:536-539`（fork 创建）均写 `'active'`；全库仅两条 `UPDATE goal_chat.subject`（`cognition.rs:203-208`/`:233-240`）只动 cognition 列 | **inactive 无任何代码写入点** |
| 切换语义 | `mod.rs:563-609` `select_subject` 只改 `current_subject_id`；`:593` `subject_inactive` 守卫无触发路径 | 普通切换不产生 inactive |
| 同名异义 | `subject_domain_object_activation.state`、0019 context-item lifecycle、`core.principal.is_active` | 与本迁移无关 |
| 设计语义定位 | 旧设计基线 §6.2 开放问题 5 将 Inactive 语义列为未决 | 旧 inactive ≠ V0.4 abolished（后者=二次确认+不可逆+清指针+守卫），无等价性证明 |
| 数据分布 | 无 alpha 数据库访问权限 | **数据库实际行分布未核验**（如实声明） |

**规则**：旧 inactive 不自动解释为 abolished；Owner 逐行分诊后才决定映射；未分诊 → 0088 G-2 fail-closed 中止。

### 4.2 R2 设计：旧 Root Subject 整行迁出 Subject 表（不变，顺序在 SQL 中修正）

- 归档表 `subject_legacy_root`（保留 id/title/description/cognition/status_old/时间戳 + `archived_at`/`migrated_by`/`triage_outcome`）；root 的 activation/cognition_refresh 行复制进两张 legacy 表（`LIKE ... INCLUDING DEFAULTS INCLUDING CONSTRAINTS INCLUDING INDEXES`，不含 FK）后从 live 表删除；root 的直接子行 `derived_from_subject_id := NULL`、`legacy_root_subject_id := 旧 root id`（FK → archive）；root 行本体复制后从 `goal_chat.subject` 删除。
- 顺序修正（B1）：`subject_legacy_root` 在 S1-3 建表 → `legacy_root_subject_id` 列在 S1-8 建列 → 列 FK 在 S3-3 建立（列全 NULL 通过）→ S3-5 归档复制 → S3-10 子行写 `legacy_root_subject_id`（目标行已存在）→ S8 删 root 行（此前 S5 已删 message 旧 FK、S6 删 output 旧 FK、S7 删 goal_chat 旧列、S3-6 迁走 activation/refresh、S8-1 之前均不再引用 root）。
- 已废止备选 B（清空重建）：DEV-决策-032 D32-1 已裁决采用 Option A（旧 Alpha 数据映射保留），不再保留「清空重建」作为 Owner 验收/迁移选项；不得以清空数据库并重建业务数据替代映射保留方案。

### 4.3 逐表映射矩阵（B2/B3 同步）

| 旧对象 | 映射 |
|---|---|
| goal_chat 行 | 保留；`current_subject_id` 删除（U-1）；`write_epoch=1`；`goal_discussion_id` 反向列回填后 NOT NULL/UNIQUE/FK；其余列不动 |
| main_conversation 行 | 每行 → 同 goal_chat 的 `goal_discussion`，沿用原 id；`next_sequence` 迁移期置 0，S4-5 重算为统一时间线最大序号 |
| subject 行（root：`parent_subject_id IS NULL`） | **整行迁出**：复制进 `subject_legacy_root`（`status_old` 原值；若旧 status='inactive' 另记 `triage_outcome`）；不建 SubjectDiscussion；其消息 → goal_discussion；其 output provenance → goal_discussion；其 activation/refresh 迁 legacy 表并从 live 删除；root 行从 `goal_chat.subject` 删除；`uq_subject_single_root` 删除（AC-18） |
| subject 行（derived，active） | 保留；`derived_from_subject_id`=旧 parent（父为 root → 置 NULL + `legacy_root_subject_id` 留痕）；status active；建 1:1 `subject_discussion`（active） |
| subject 行（derived，inactive，Owner 分诊 outcome='abolished'） | 保留；`status='abolished'`，`abolished_at = 台账 decided_at`；`subject_discussion` 建为 `archived`（`archived_at=decided_at`）；`derived_from` 处理同上；消息/execution/output 正常重锚定 |
| subject 行（derived，inactive，Owner 分诊 outcome='legacy_inactive'） | 保留；`status='legacy_inactive'`，`abolished_at NULL`；`subject_discussion` 建为 `archived`（只读历史保留）；其余同 active 的重锚定（历史不丢） |
| subject 行（inactive 未分诊） | **不进入 0088**：G-2 RAISE 整体回滚；阶段 A 台账无该行 → pending 可见 → 待 Owner 分诊 |
| message 行 | 目标 Discussion：root 消息→goal_discussion（原 conversation id）；其余→该 subject 的 subject_discussion。`sequence` 按 `(旧 sequence ASC, 旧 id ASC)` 在目标 Discussion 内 `row_number()` 重编号 1..n；每行生成 1 条 `discussion_timeline_entry(entry_kind='message')` 并以 NOT NULL 复合 FK 互指；client_submission/fingerprint/execution 绑定列保持；旧列（conversation_id/subject_id）最终 DROP |
| execution 行 | 源锚 = 源消息的新 Discussion 键（`source_discussion_kind/id` + 两可空锚列）；回填时断言旧锚与源消息一致，否则 RAISE；claim/lease/attempt/failure/deadline 原样；id 不变 |
| output 行 | provenance：源 subject 为 root → `provenance_goal_discussion_id`；否则该 subject 的 `provenance_subject_discussion_id`；`source_subject_id` 列删除；**owner（goal_chat_id）与全部业务列不变**（事务尾用迁移前快照 md5 比对） |
| goal / handoff / context_manifest / output_source / team_member / member_assignment / activation（非 root）/ cognition_refresh（非 root） | 行与 id 原样保留；仅涉及被改列/FK 的做锚重建 |
| context_reference | 新表无旧数据（旧模型无显式引用实体） |
| 双指针 | 全部 NULL 起步（不伪造初值） |
| official_name_confirmed_by/at | 存量置 NULL（不伪造确认人） |

### 4.4 迁移阶段与执行顺序摘要（完整 SQL 见独立文件）

**阶段 A（迁移 0087，修订轮 3）**：建 `subject_triage_owner_decision`（外部 ODR 验证结论）、`subject_triage_authorization_revocation`、`subject_triage_decision_delegate`、`subject_triage_batch`、`subject_triage_batch_closure`、`subject_legacy_triage`（全量快照 + `snapshot_digest` + `decided_by uuid FK core.principal`），全部 append-only；建规范化快照/逐字段比较函数、有效决策/待分诊视图；角色权限收敛 + 仅向能力角色授予 `record_owner_decision_verification`/`revoke_owner_decision`/`open_triage_batch`/`close_triage_batch`/`record_subject_legacy_triage` 的 SECURITY DEFINER EXECUTE。不改旧表/旧 CHECK。

**阶段 B（Owner 分诊 runbook，修订轮 3）**：可信验证服务核验外部 ODR（git commit SHA + 文件 SHA-256）并落 `subject_triage_owner_decision` → `open_triage_batch`（tenant/purpose/target/authorized_by/authorization_ref 由 DB 从决策派生）→ 逐行调用 `record_subject_legacy_triage(p_subject_id, p_outcome, p_decided_at, p_rationale, p_migration_batch)`（**无 `p_decided_by` 参数**；身份由 DB 从认证会话派生并实核；快照由 DB 从 `FOR UPDATE` 锁定行生成）→ 校验 `subject_legacy_triage_pending` 中 `pending_reason<>'ready'` 为 0 → 关闭批次 → 才可进入 0088。重复决定幂等；改判/快照变化追加 revision；授权撤销、批次关闭与直写均被拒绝。

**阶段 C（迁移 0088，单事务）步骤与前置/结果**：

| 步骤 | 内容 | 前置 | 结果/断言 |
|---|---|---|---|
| S0 | G-0 schema 版本 / G-1 在完整锁集下静止 / G-2 授权未撤销 + **完整快照逐字段与 SHA-256 摘要比较** / 快照临时表 | 0087 已提交 + 能力角色已分离 | 不满足即 RAISE 全部回滚；治理/聚合/运行态锁保持至 COMMIT |
| S1 | 建 goal_discussion、subject_discussion、subject_legacy_root、两张 legacy 表、discussion_timeline_entry、context_reference（含双向 FK/唯一索引）、旧表 ADD COLUMN（可空） | S0 | 新表全部就位，旧表数据未动 |
| S2 | 回填 goal_discussion、subject_discussion | S1 | GD 数=旧 conversation 数；每个非 root Subject 恰一 SD |
| S3 | Subject 结构改造：改名 `derived_from_subject_id` → 删 fork/旧索引/旧 CHECK → 建 `legacy_root_subject_id` FK → root 归档复制 → root activation/refresh 迁 legacy 并删除 → **S3-7 事务内二次快照/授权验证后**按台账改判 inactive → 新状态 CHECK/形状 → 回填 subject_discussion_id → root 直接子行脱离并写 legacy_root | S1/S2；S0 行锁持稳 | 旧 CHECK 先删后写新值；新 CHECK 后加；active 派生行不被 legacy 形状误伤 |
| S4 | 删旧 `uq_message_sequence` → 建消息映射/重编号临时表 → 插 timeline entry → 回填 message 新列与序号 → next_sequence → message 新约束（NOT NULL/形状/双 FK/复合延迟 FK） | S3 | 每条 message 与 1 条 entry 互指；每 Discussion 序号 1..n |
| S5 | execution 源锚回填 + 断言一致 → 拆旧 FK/唯一约束/列/索引 → 新约束/FK/per-Discussion 串行索引/reply FK；message 拆旧列/旧索引 + 新幂等索引 | S4 | execution 源=源消息 Discussion；旧列全部不存在 |
| S6 | output provenance 回填 + 断言非空 → 拆旧 FK/列 → 新 XOR/FK | S3 | provenance 恰一；owner 不动 |
| S7 | goal_chat.goal_discussion_id 回填 + 拆 current_subject_id + NOT NULL/UNIQUE/DEFERRABLE FK | S2 | 1:1 恰一 |
| S8 | DELETE live root 行 → subject 最终约束（NOT NULL/UNIQUE/DEFERRABLE FK/child_addressable/双指针 FK/幂等索引/指针反查索引） | S5/S6/S7 已解除全部对 root 的引用 | live root=0；归档计数=快照 |
| S9 | **B3 统一写入函数 `append_discussion_timeline_entry`（owner=`aipm_timeline_fn`，SECURITY DEFINER，search_path 锁定，无 GUC 凭据）+ 严格追加/不可变/能力守卫触发器（`current_user='aipm_timeline_fn'`）+ next_sequence 单调守卫（INSERT 仅 0 / 函数精确 +1）+ 权限收敛与函数所有权转移** | S4 历史回填与 next_sequence 完成；`aipm_timeline_fn` 角色存在且 migrator 可转移属主 | 旧序号直插、跳号直插、UPDATE/DELETE、应用直写 entry/next_sequence、伪造 GUC 直插、SET ROLE 冒充全部被拒（普通角色） |
| S10 | PM-10 / PM-10-B 触发器 | S3 状态改判完成 | 运行期指针/废除路径受约束 |
| S11 | DROP 阶段 A 记录函数；DROP main_conversation | S4/S5 旧 FK 拆除 | 旧表不存在 |
| S12 | 事务尾不变量断言（DO 块，A1–A11，含迁移后快照/授权来源复核、台账签名、B3-1 能力隔离断言） | S1–S11 | 任一 RAISE 整体回滚；COMMIT 再校验 DEFERRABLE FK |

**阶段 D（后核验）**：结构残留、Root 清零/归档对账、统一序号 gapless/无重复、跨类型冲突、inactive/分诊映射核对、Output owner 签名对比（详见 SQL 候选 §4）。

### 4.5 守卫、验证 SQL 与分诊程序

- G-0/G-1/G-2 SQL 见 [SQL 候选](MIGRATION-0084-0085-EXECUTABLE-SQL.md) §3 S0；G-2 在无 inactive 行时直接通过（台账空合法）；存在 inactive 时逐行要求：① 有效 Owner 授权决策（未撤销、purpose/target_migration 匹配、tenant 一致）；② **完整快照逐字段精确比较 + 规范化 SHA-256 摘要一致**（`subject_triage_snapshot_matches`，覆盖 Subject ID、tenant_id、goal_chat_id、原始 status、is_root、parent_subject_id、fork_message_id、title、description、created_at、updated_at、cognition_digest、cognition_digest_version，共 13 项）；③ S0 在检查前取得完整事务级串行化锁集并保持至 COMMIT：Owner decision 表 SHARE（阻止新授权插入）→ 全部 batch 行 FOR UPDATE → 全部 decision 行 FOR UPDATE（与 revoke/open/triage 互斥）→ `goal_chat` 表 SHARE ROW EXCLUSIVE + 全部 GoalChat 行 FOR UPDATE（包含无 inactive Subject 的聚合）→ execution/cognition_refresh/member_assignment 表 SHARE（冻结状态写入）→ 全部 inactive Subject 行 FOR UPDATE；G-1 只在锁集完整取得后检查；S3-7 事务内二次验证；冲突 RAISE `migration_0088_triage_snapshot_conflict`，授权撤销 RAISE `migration_0088_triage_authorization_revoked`，缺决策 RAISE `migration_0088_inactive_untriaged`，指向非 inactive 行的过期决策 RAISE `migration_0088_stale_triage_decision`。
- 迁移前盘点 SQL（只读、迁移前留档）：在 SQL 候选 §4 D-1/D-2/D-5/D-6 的迁移前对应查询（旧列名版本）。
- 事务尾断言 A1–A9（SQL 候选 §3 S12）：①旧表旧列旧索引不存在；②1:1 恰一（GoalChat↔GD、Subject↔SD 数量与互指）；③Root 清零/归档计数=快照/无孤儿/无 inactive root 无分诊；④Message↔entry 1:1 完整、计数=快照；⑤统一序号每 Discussion 1..n 连续无重复、next_sequence=max；⑥Execution 计数与源锚一致、Output 计数与 owner 签名不变；⑦无 inactive；abolished/legacy_inactive 数量=分诊计数；abolished_at=decided_at（不伪造）；非 active 的 SD 必 archived；⑧双指针全 NULL；⑨最终 Subject 数=旧非 root 数。
- **inactive 分诊程序**（B2 修订轮 3；**并发与归属二次验证修订轮 4**）：见 SQL 候选 §2 阶段 B；分诊记录字段满足任务书要求（原始 Subject ID、tenant/goal_chat、原始 status、完整快照字段与 `snapshot_digest`、分诊结果、`decided_by` FK `core.principal`、`decided_at`、rationale、批次/版本、授权决策 FK），且以 append-only 台账保留历史改判。`record_subject_legacy_triage` 不接受 `p_decided_by`，由 DB 从可信服务设置的已认证 `core.principal` 派生并实核，防止普通调用者伪造决策人。
- **B2-1 并发串行化规则（修订轮 4；事务隔离强制修订轮 5）**：`record_subject_legacy_triage` 先 `SELECT ... FROM subject_triage_batch WHERE batch_id=? FOR SHARE`，再 `SELECT ... FROM subject_triage_owner_decision WHERE decision_id=b.authorization_ref FOR SHARE`，取得两个锁后以新语句快照执行 `EXISTS(closure)` 与 `EXISTS(revocation)` 重检（READ COMMITTED 下等待锁后的下一条语句可见对端已提交事件）；`revoke_owner_decision` 对决策行 `FOR UPDATE` 后再检查已有撤销并 INSERT；`close_triage_batch` 对批次行 `FOR UPDATE` 后再检查已有关闭并 INSERT；`open_triage_batch` 对决策行 `FOR SHARE` 后重检撤销再 INSERT 批次。**先后关系**：同一行锁上先取得锁的事务决定顺序——分诊先持 SHARE 提交则撤销/关闭等待后生效（既有分诊行保留；关闭仅阻止新增）；撤销/关闭先持 UPDATE 提交则分诊等待后读到事件并 fail-closed。**G-2 后续拒绝**：已提交分诊行永不删除；撤销后 `subject_triage_owner_decision_effective` 不再返回该决策，G-2 `v_revoked` 命中并 RAISE `migration_0088_triage_authorization_revoked`，S3-7 二次验证同样拒绝，S12 A10 断言迁移提交时 `subject_triage_authorization_revocation` 为 0。**关闭批次后的已接受语义（未改变）**：关闭只阻止后续新增分诊（`triage_batch_closed`，零台账行）；关闭前已提交的分诊记录不因关闭而失效，G-2 按既有决定校验（除非授权随后被撤销）。**事务重启规则**：任何失败（含 `triage_subject_ownership_changed`、`triage_subject_not_inactive`、`triage_authorization_revoked`、`triage_batch_closed`、`triage_transaction_isolation_unsupported` 及锁等待后的归属/状态变化）都必须 ROLLBACK 后在新事务重新读取/加锁/验证；禁止同事务捕获异常后继续。**隔离级别（修订轮 5）**：`record_owner_decision_verification`、`revoke_owner_decision`、`open_triage_batch`、`close_triage_batch`、`record_subject_legacy_triage` 首句均调用 `goal_chat.assert_triage_transaction_isolation`；实际 `current_setting('transaction_isolation') <> 'read committed'` 时在任何业务写入前抛 `triage_transaction_isolation_unsupported` 并整体回滚（`READ COMMITTED` 为唯一支持级别；`REPEATABLE READ`/`SERIALIZABLE` 一律拒绝，不提供替代并发机制）。
- **B2-2 Subject 归属二次验证（修订轮 4）**：初次普通 SELECT 只取 `(id, tenant_id, goal_chat_id)` 作为候选锁定对象；随后 `goal_chat ... WHERE tenant_id=候选.tenant_id AND id=候选.goal_chat_id FOR UPDATE` → `subject WHERE id=? FOR UPDATE`；锁定后比较 `s.id/s.tenant_id/s.goal_chat_id` 与候选三元组，任一不同 RAISE `triage_subject_ownership_changed`（fail-closed，且不得在锁定旧 GoalChat 后改用新归属静默重试）；再验证 `s.tenant_id = b.tenant_id = d.tenant_id`、`d.purpose='v04_inactive_triage'`、`d.target_migration='0088_goal_chat_v04_discussion_model'`、`s.status='inactive'`；快照与摘要只从已锁定行计算（父级关系/标题等变化无需依赖 `updated_at`，锁定行即权威；若已有旧 revision，摘要不同则追加新 revision 而非静默复用）。任一验证失败不插入 `subject_legacy_triage`。
- **B3-1 能力隔离（修订轮 4；schema USAGE 闭环修订轮 5）**：详见 PM-15 角色/所有权矩阵；`append_discussion_timeline_entry` 属主 `aipm_timeline_fn`（NOLOGIN 专用函数执行角色）；触发器验证 `current_user='aipm_timeline_fn'` 而非 GUC；应用角色直写 entry/next_sequence 权限已 REVOKE 且非 `aipm_timeline_fn` 成员；`next_sequence` INSERT 初值仅 0、UPDATE 仅函数 +1；`aipm_timeline_fn` 显式持有 `goal_chat` 与 `core` schema USAGE（0088 S9-5），并由 S12 A11 / D-7 基于真实 `pg_catalog`/ACL 断言（角色属性、schema USAGE、成员资格不可被 PUBLIC/app/分诊角色切换、app entry 四类写权限与 `next_sequence` 更新为空、app EXECUTE append 为真、函数 owner/SECURITY DEFINER/search_path 固定且无废弃 GUC 依赖、fn 最小对象权限在位且无 entry UPDATE/DELETE/TRUNCATE 与 schema CREATE）；`aipm_migrator`（属主）与 DBA/超级用户为受信边界（属主可 DISABLE TRIGGER，超级用户可绕过一切），不声称防御超级用户。
- ** abolished_at 赋值规则**：仅 `outcome='abolished'` 且 Owner 在 `decided_at` 明确决定的行，`abolished_at = decided_at`；不取旧 `updated_at`、不取迁移 `now()`；`legacy_inactive` 恒 NULL；正常废除事务仍写 `now()`。
- **新 state CHECK 建立时点**：0088 S3-7 写入新状态值之前先 S3-4 删旧 CHECK，写入完成后再 S3-8 加新 CHECK（同一事务，对外不可见中间态）。

### 4.6 失败恢复、回滚与 fixtures 测试要求（B1/B2 更新）

- **迁移前强制前置（DEV-决策-032 D32-1）**：正式迁移前必须完成旧 GoalChat/Subject/Discussion 等相关数据范围**盘点并留档**，形成**可恢复备份及恢复验证证据**（记录备份对象/范围、备份标识/校验和、恢复演练或恢复验证结果与责任人）；未完成盘点、无可恢复备份或恢复验证未通过时不得执行迁移。备份与恢复验证证据随迁移演练/执行记录归档（TEST 环境操作规程由部署 Task 承载，本任务不执行）。
- 前置备份与恢复：迁移前 `pg_dump` goal_chat schema 及相关 `core`/依赖范围（具体范围由盘点结果确定），并以 `pg_restore` 到隔离环境验证可恢复；恢复验证证据（命令、对象范围、行数/校验、结果）必须留档。仅存在备份文件但未验证可恢复，不视为满足 D32-1。
- 阶段 A 失败：0087 事务回滚，无残留；重跑幂等脚本即可。
- 阶段 B 中断：台账 append-only + 函数幂等；重试同一决定不追加 revision；改判追加 revision；pending 视图持续暴露未决行。
- 阶段 C 失败/中断：0088 单事务整体回滚（DDL 在 PostgreSQL 事务内可回滚），回到「旧 schema + 0087 台账」；已提交分诊记录不丢；修正后重跑 0088。无 journal、无需前滚；`pg_restore` 备份为最终兜底。
- **BT-G0 并发证明（实现任务必须交付；当前仅定义，尚未执行）**：① triage-first：真实会话 A 持 batch/decision/GoalChat 锁并写入台账，迁移会话 B 等待后必须看到已提交状态；② migration-first：迁移持有 batch/decision/GoalChat/运行态锁时，会话 B 的 revoke、close、append message、refresh request/worker claim、member assignment 写入均不得穿透；③ active execution/refresh/assignment 已存在时，锁集取得后 G-1 必须 fail-closed；④ 锁超时/任一锁失败时整笔事务中止，不执行后续 DDL；⑤ 新 Owner decision 插入在迁移持有 decision 表锁期间等待；⑥ 并发测试必须使用独立 PostgreSQL 会话，不以 mock 或单连接顺序调用替代。**以上未在真实 PostgreSQL 通过前，G0-TOCTOU-01/02 状态仍为 OPEN。**

- **BT-MIG 套件（实现任务交付；本任务仅定义，未执行）**：在 0076–0083 旧 schema 种子 fixtures 上实际执行 0087→（分诊）→0088 文件（顺序覆盖实际 DDL/DML 顺序）：
  - BT-MIG-01 正常路径（无 inactive）：0087+0088 全绿；确定性（同 dump 两次迁移结果逐表一致）；每条 message 对应 1 条 entry 且 1:1。
  - BT-MIG-02 存在 inactive 且**全部已分诊**（部分 abolished / 部分 legacy_inactive）：0088 成功；status/abolished_at/SD archived 与台账一致；abolished_at=decided_at（非 updated_at/now()）；legacy_inactive 不可指针引用/不可废除/不可追加。
  - BT-MIG-03 存在 inactive 且**部分未分诊**：0088 G-2 RAISE `migration_0088_inactive_untriaged`，全库回滚（旧 schema 完整、main_conversation 仍在、无 goal_discussion）。
  - BT-MIG-04 分诊中断、授权与重试（含 BT-AUTH-01…12）：分诊中途停止 → pending 视图列出未决行 → 0088 仍 G-2 中止；重试同一决定幂等；改判追加 revision 且 latest 生效；无授权角色建批次/分诊被权限拒绝；伪造 `decided_by` 无参数入口且直写台账被拒；授权撤销后继续分诊被拒且 G-2 fail-closed；批次关闭后新增分诊被拒；授权来源可追溯至外部 ODR git commit SHA + 文件 SHA-256；快照逐字段（title/parent/fork/status/tenant/goal_chat/description/cognition）变化均拒绝。
  - BT-MIG-05 正式迁移中断与重试：在 S5 后注入错误（如临时触发器/测试钩子）→ 事务回滚无半迁移态、台账保留 → 重跑 0088 成功。
  - BT-MIG-06 非终态 execution/refresh/member_assignment → G-1 中止 `migration_0088_not_quiescent`。
  - BT-MIG-07 迁移后约束全部生效：PM-13 双向 NOT NULL/DEFERRABLE FK（拆对提交失败）、PM-10/PM-10-B 触发器、直接子级 FK、`legacy_inactive` 写入路径拒绝、B3 严格追加函数/不可变触发器/权限收敛在位（§4 D-7）。
  - BT-MIG-08 Root 归档完整性：legacy root 计数=旧 root 计数、字段抽样、activation/refresh legacy 计数一致、live root=0、`uq_subject_single_root` 不存在；root 直接子行 `derived_from NULL + legacy_root_subject_id` 正确。
  - BT-MIG-09 序号确定性：旧消息按 `(旧 sequence, id)` 重编号后每 Discussion 1..n、新旧单调保序、`next_sequence=max`；迁移后无重复无空洞。
  - BT-MIG-10 Output owner 不变：迁移前后输出计数 + owner 签名 md5 一致；provenance XOR 成立且指向正确 Discussion。
  - BT-MIG-11 DDL/DML 顺序可执行：从旧 schema 直接跑文件无「先使用后创建」错误（含 root + 直接子行 + 多 subject 消息 + execution + output + activation/refresh 丰富 fixture）。
- **修订轮 3 新增 B3 严格追加/不可变测试要求（BT-TL-12…21，定义见追溯矩阵 §7.2）**：直接 SQL 插旧 sequence（如 7 < next_sequence=10）、直接 SQL 插 >next_sequence、Message/Reference/混合并发、取号后回滚、修改已登记条目的 sequence/Discussion 归属/entry_kind、删除已登记条目、删除关联 Message/Reference、归档后追加、分页期间持续新增、kind 过滤分页、同游标重复请求；每项必须证明**数据库约束/函数权限有效**，而非仅应用服务调用正确。
- **修订轮 4 新增测试要求（定义见追溯矩阵 §7.6；全部「已定义但尚未执行」→ 需 Backend 实现在真实 PostgreSQL 上执行）**：
  - **B2-1 真实双事务并发（BT-TXN-01…05）**：分诊先锁→撤销随后；撤销先锁→分诊随后；批次关闭 vs 分诊（双向）；多分诊并发（不同 Subject 并发 / 同 Subject 串行 revision 连续）；事务回滚后重试（分诊回滚 / 撤销回滚均无残留，重试成功）。
  - **B2-2 TOCTOU 二次验证（BT-TOCTOU-01…06）**：首次读取后 tenant_id 变化、goal_chat_id 变化、status 变化、父级关系变化、快照变化但 `updated_at` 不变、锁定期间另一事务尝试修改归属；所有失败路径断言 `subject_legacy_triage` 无新增行。
  - **B3-1 能力隔离（BT-CAP-01…06 + BT-TL 既有项重标注）**：aipm_app 直插 entry / 直改 next_sequence 被拒；普通角色设旧 GUC 后直插被拒；普通角色不能 `SET ROLE aipm_timeline_fn`；仅统一函数可走正常写入；函数属主/search_path/权限目录断言；旧/超前序号、Entry UPDATE/DELETE、并发连续、回滚无空洞、归档后拒绝、游标稳定。
  - **管理员信任边界声明**：需要表属主/超级用户构造的负向断言（如属主直插被触发器拒绝、属主 DISABLE TRIGGER）必须标注为「属主/管理员边界测试」，不得当作普通 SQL 角色隔离证据；超级用户可绕过一切约束，不纳入防御声明。
- **修订轮 5 新增测试要求（定义见追溯矩阵 §7.7；全部「已定义但尚未执行」→ 需 Backend 实现在真实 PostgreSQL 上执行；可执行脚本见 `result/DEV-TASK-174/TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sql` 与 `.sh`）**：
  - **B2-1 事务隔离级别（BT-ISO-01…08）**：READ COMMITTED 下分诊先锁→撤销随后；撤销先锁→分诊随后；批次关闭与分诊并发（双向）；REPEATABLE READ 下分诊/撤销/关闭批次/开批次入口均明确被 `triage_transaction_isolation_unsupported` 拒绝且零业务行变化；SERIALIZABLE 下全部受控入口同样按策略拒绝；多分诊并发；回滚后重新提交；撤销/关闭已提交后 G-2 行为（撤销→`migration_0088_triage_authorization_revoked`；关闭→后续分诊被拒且零台账行，既有已提交行按已接受语义有效）。所有测试验证数据库实际行/异常结果，不只校验错误消息。
  - **B3-1 schema USAGE 与权限闭环（BT-CAP-07…12）**：aipm_app 调 append 成功且函数以 `aipm_timeline_fn` 身份访问 `goal_chat`/`core` 成功；aipm_app 直插 entry / 直改 next_sequence / 非授权角色设旧 GUC 后直插 / `SET ROLE aipm_timeline_fn` 均失败；权限断言在缺 schema USAGE 时能发现并失败；移除 fn 必要权限（如 `REVOKE USAGE ON SCHEMA goal_chat` 或 `REVOKE INSERT ON discussion_timeline_entry`）后测试明确失败，恢复后完整调用成功。管理员/超级用户属受信边界。
- fixtures 测试分级：**全部为「已定义但尚未执行」→ 需实现任务阶段（Backend 实现 Task）在真实 PostgreSQL 上执行**（本任务无数据库访问与迁移授权）。

**Owner 知情点（更新）**：① 测试数据映射保留但旧序列重编号为统一序号（不再保留旧全局 sequence）；② root 整行迁出至 `subject_legacy_root`；③ 备选 B（清空重建）已废止（DEV-决策-032 D32-1 = Option A 映射保留）；④ fork 可见性历史不转换；⑤ 存量命名确认人置 NULL；⑥ inactive 存在时：先跑阶段 A（0087），由 Owner 逐行分诊（Outcome 由 Owner 指定，不自动推断），再由阶段 C（0088）迁移；未分诊 fail-closed；⑦ `legacy_inactive` 为只读历史保留态，非 V0.4 生命周期状态，不进入新写路径；不伪造 `abolished_at`；其逐行结果以 Owner 授权分诊为准（DEV-决策-032 D32-1：映射保留；不作为自动 abolished 处理）。

## 5. 索引与查询面清单（B3 更新）

| 用途 | 索引/约束 |
|---|---|
| 统一时间线跨类型唯一序号（权威） | `discussion_timeline_entry.uq_timeline_entry_discussion_sequence (tenant_id, discussion_kind, discussion_id, sequence)` |
| 严格追加分配与不可变（B3） | `append_discussion_timeline_entry`（owner=`aipm_timeline_fn`，SECURITY DEFINER，search_path 锁定，无 GUC 凭据）+ `trg_timeline_entry_strict_append`（`current_user='aipm_timeline_fn'`）+ `trg_*_next_sequence_guard`（INSERT 仅 0 / 函数精确 +1）+ `trg_*_timeline_immutable` + 列/表级 REVOKE + 角色成员隔离 |
| B2 授权与完整快照追溯 | `subject_triage_owner_decision` → `subject_triage_batch.authorization_ref` → `subject_legacy_triage.migration_batch` + `snapshot_digest` + `subject_triage_snapshot_matches*` |
| 时间线 keyset 分页扫描路径 | 上条唯一索引即 `WHERE tenant_id=? AND discussion_kind=? AND discussion_id=? AND sequence > ? ORDER BY sequence LIMIT ?` 的扫描路径（覆盖两类条目，无需 UNION 两表各自索引再排序） |
| 子表锚定/互指 | `uq_message_timeline_entry`、`uq_context_reference_timeline_entry`、`uq_timeline_entry_addressable`（FK 目标） |
| 引用投影/唯一对 | `uq_context_reference_unique_pair (tenant, gc, target_discussion_kind, target_discussion_id, source_message_id)`；`idx_context_reference_target_sequence` |
| 消息幂等 | `uq_message_discussion_client_submission (tenant, gc, timeline_discussion_kind, timeline_discussion_id, client_submission_id) WHERE message_kind='user'` |
| Subject 树读取 | `idx_subject_derived_from (tenant_id, goal_chat_id, derived_from_subject_id) WHERE derived_from_subject_id IS NOT NULL`（原 idx_subject_parent 改名） |
| 指针直接子级校验 | `uq_subject_child_addressable (tenant_id, goal_chat_id, derived_from_subject_id, id)`（FK 依赖） |
| 废除侧指针反查（PM-10-B） | `idx_subject_pointer_current (tenant_id, goal_chat_id, current_direction_child_subject_id) WHERE ... IS NOT NULL`；`idx_subject_pointer_final (... final_conclusion_child_subject_id)` |
| 废除守卫 | `uq_execution_one_active_per_discussion (tenant, gc, source_discussion_kind, source_discussion_id) WHERE status IN ('queued','running')` |
| Subject 幂等 | `uq_subject_client_request (tenant_id, goal_chat_id, client_request_id) WHERE client_request_id IS NOT NULL` |
| claim 候选 / lease 过期 / Output 列表 | 现行索引保留 |

## 6. 明确不做（边界）

- 不引入事件溯源/新消息容器（Execution 持久化契约 §2.3 保留）；统一时间线登记表是序号完整性登记，不是第二消息存储（正文只在 `goal_chat.message` 一份；引用不复制正文）。
- 不做 current_discussion 持久化（U-1）；不做引用移除（U-6）；不做跨 GoalChat 引用表；引用无内容快照（实时读取）。
- 不改 `goal`/`handoff`/`team_member`/`member_assignment`/`cognition_*` 结构（root 行迁 legacy 表、锚重建除外）。
- 不改 OwnerScope 授权模型（分诊授权复用 `core.principal` + `is_active_human` + OwnerScope；能力角色仅作能力边界，不引入第二套用户身份）。
- 不为存量数据伪造事实：不自动把 inactive 判为 abolished、不伪造 abolished_at、不伪造命名确认人、不伪造双指针初值。
- 不把 `legacy_inactive` 作为 V0.4 生命周期状态引入新写路径；DEV-决策-032 D32-1 已裁决旧 Alpha 数据映射保留，`legacy_inactive` 保持只读历史保留态（不伪造 `abolished_at`）；不得由旧状态或间接信号推断 abolished，将来语义变更须另行提出 Owner 决策。
- 不执行任何迁移/部署（本任务仅设计）。

## Migration numbering update — Owner authorization (2026-12-28)

The migration sequence is **0087** (inactive Subject triage preparation) followed by **0088** (formal V0.4 migration). This is a numbering-only adjustment because 0084/0085 were subsequently occupied by DEV-TASK-181 migrations on `ai-pm/master`. No physical-model semantics or migration behavior is changed.
