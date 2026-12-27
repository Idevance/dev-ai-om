# DEV-TASK-174 — Migration 0084（阶段 A 准备）/ 0085（正式 V0.4 迁移）可执行 SQL 候选

- 日期：2026-12-27（修订轮 2 新增）
- 状态：**DRAFT — 候选；不构成迁移执行授权；本任务未连接任何数据库、未执行任何迁移**
- 权威语义：[BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md](BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md) §4、[REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md)
- 编号说明：原任务书所称「正式 Migration 0084」在本文为 **`0085_goal_chat_v04_discussion_model.sql`**。原因：inactive 分诊需要一张在正式迁移回滚后仍然存在的分诊台账，阶段 A 必须是独立、先提交的迁移（`0084_goal_chat_inactive_triage_prep.sql`）；sqlx 迁移编号为纯数字，无法插入 `0084a`。实现任务开工时以 `ls migrations/` 复核取号；若控制会话/Owner 要求保留 0084 名称，等价做法是把阶段 A 作为 0084、正式迁移为 0085（本文即采用此做法）。

## 0. 阶段总览与事务边界

```text
旧 schema（0076–0083）
  │
  ├─[迁移 0084] 阶段 A：inactive 分诊准备（additive DDL，独立事务提交；旧应用读写完全兼容）
  │                新增 batch / triage 台账表 + 只追加触发器 + 受控记录函数 + 视图
  │                不修改 goal_chat.subject 的任何列/约束/CHECK
  │
  ├─[runbook]   阶段 B：Owner 逐行分诊（离线；仅 INSERT batch + 调 record_subject_legacy_triage）
  │                未决记录 → goal_chat.subject_legacy_triage_pending 可见 → 0085 G-2 fail-closed
  │
  ├─[迁移 0085] 阶段 C：正式 V0.4 迁移（单一事务 DDL+DML；任一 RAISE/错误整体回滚）
  │                守卫 → 建表 → 回填 → 改列/删列 → 删根行 → 约束/触发器 → 事务尾断言 → COMMIT
  │                回滚后回到「旧 schema + 0084 台账」，分诊结果不丢，可修正后重跑
  │
  └─[runbook]   阶段 D：只读后核验 SQL
```

- 事务边界：0084 与 0085 各由 sqlx `sqlx::migrate!` 默认包在单一事务中执行（不得使用 `-- no-transaction`）；手工演练用 `psql -v ON_ERROR_STOP=1 --single-transaction -f <file>`。0085 内部使用 `CREATE TEMP TABLE ... ON COMMIT DROP`，因此必须处于单一事务。
- 前置运行条件（0085）：应用新版本尚未上线、Worker 停止、无 queued/running execution/refresh/assignment（G-1 自检）；数据库处于 0076–0084 已应用状态。
- 失败回滚范围：0085 内全部 DDL/DML（含新表、回填、DROP 列、DROP main_conversation）随事务回滚，无任何半迁移态；0084 台账与 Owner 分诊记录（已提交）保留。恢复方式=修正阻断原因（如补分诊）后重跑 0085；不需要 journal/前滚。0084 自身失败则整体回滚，重跑即可（脚本为幂等形态）。
- **本任务未执行以下任何 SQL**；验证分级见报告 §7。

---

## 1. 阶段 A：`migrations/0084_goal_chat_inactive_triage_prep.sql`

### 1.1 旧 CHECK 的处理决定（安全方式）

**不调整旧 `goal_chat.subject.chk_subject_status`（保持 `status IN ('active','inactive')`）**，也不向 `goal_chat.subject` 添加任何列。理由：

1. 阶段 A 提交后、正式迁移前，旧应用仍在读取 `subject.status`（旧代码只理解 `active`/`inactive`，见 `crates/pm-application/src/goal_chat/mod.rs` 的 `subject_inactive` 守卫）。若把 `abolished`/`legacy_inactive` 提前写进 `subject.status`，必须放宽旧 CHECK，旧应用读到未知值即语义破损——这是不安全调整。
2. 分诊结果属于「迁移治理数据」而不是 V0.4 领域状态；把它放进独立 append-only 台账表（schema 扩展），旧表/旧约束/旧应用读取路径零变化，满足「旧 schema 能够合法保存分诊状态」且「不破坏旧应用准备阶段正常读取」。
3. 正式迁移 0085 在**同一事务**内：先删旧 CHECK → 按台账把 `inactive` 映射为新状态（`abolished`+`abolished_at=台账 decided_at`，或 `legacy_inactive`+`abolished_at IS NULL`）→ 再建立新 CHECK(`active`,`abolished`,`legacy_inactive`)。因此旧 CHECK 只在新值写入前被删除、新值写入后由新 CHECK 接管，不存在窗口期。

### 1.2 DDL（完整可执行；幂等形态）

```sql
-- 0084_goal_chat_inactive_triage_prep.sql — Stage A (additive only; old app compatible)
-- 不改 goal_chat.subject / goal_chat.message / ... 任何既有表。

-- 1) 分诊批次授权台账（证明每一个分诊决定属于 Owner 明确授权的批次；无默认行）
CREATE TABLE IF NOT EXISTS goal_chat.subject_legacy_triage_batch (
    batch_id           text PRIMARY KEY,
    purpose            text NOT NULL,
    target_migration   text NOT NULL,
    authorized_by      text NOT NULL,
    authorized_at      timestamptz NOT NULL,
    authorization_ref  text NOT NULL,
    created_at         timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT chk_subject_legacy_triage_batch_purpose
        CHECK (purpose = 'v04_inactive_triage'),
    CONSTRAINT chk_subject_legacy_triage_batch_target
        CHECK (target_migration = '0085_goal_chat_v04_discussion_model'),
    CONSTRAINT chk_subject_legacy_triage_batch_nonempty
        CHECK (length(btrim(batch_id)) > 0
           AND length(btrim(authorized_by)) > 0
           AND length(btrim(authorization_ref)) > 0)
);

-- 2) 分诊台账（append-only；每次改判追加新 decision_revision；原始快照随行固化）
CREATE TABLE IF NOT EXISTS goal_chat.subject_legacy_triage (
    id                     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    subject_id             uuid NOT NULL,
    decision_revision      integer NOT NULL,
    tenant_id              uuid NOT NULL,
    goal_chat_id           uuid NOT NULL,
    is_root                boolean NOT NULL,
    original_status        text NOT NULL,
    original_updated_at    timestamptz NOT NULL,
    original_title         text,
    outcome                text NOT NULL,
    decided_by             text NOT NULL,
    decided_at             timestamptz NOT NULL,
    rationale              text NOT NULL,
    migration_batch        text NOT NULL
        REFERENCES goal_chat.subject_legacy_triage_batch (batch_id),
    recorded_at            timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_subject_legacy_triage_revision UNIQUE (subject_id, decision_revision),
    CONSTRAINT chk_subject_legacy_triage_revision CHECK (decision_revision >= 1),
    CONSTRAINT chk_subject_legacy_triage_original_status CHECK (original_status = 'inactive'),
    CONSTRAINT chk_subject_legacy_triage_outcome
        CHECK (outcome IN ('abolished', 'legacy_inactive')),
    CONSTRAINT chk_subject_legacy_triage_decided_by CHECK (length(btrim(decided_by)) > 0),
    CONSTRAINT chk_subject_legacy_triage_rationale CHECK (length(btrim(rationale)) > 0)
);
CREATE INDEX IF NOT EXISTS idx_subject_legacy_triage_subject
    ON goal_chat.subject_legacy_triage (subject_id, decision_revision DESC);

-- 3) 只追加保护（不允许 UPDATE / DELETE / TRUNCATE 篡改分诊历史）
CREATE OR REPLACE FUNCTION goal_chat.block_legacy_triage_mutation() RETURNS trigger AS $$
BEGIN
    RAISE EXCEPTION 'subject_legacy_triage_append_only';
END $$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_subject_legacy_triage_no_update_delete ON goal_chat.subject_legacy_triage;
CREATE TRIGGER trg_subject_legacy_triage_no_update_delete
    BEFORE UPDATE OR DELETE ON goal_chat.subject_legacy_triage
    FOR EACH ROW EXECUTE FUNCTION goal_chat.block_legacy_triage_mutation();

DROP TRIGGER IF EXISTS trg_subject_legacy_triage_no_truncate ON goal_chat.subject_legacy_triage;
CREATE TRIGGER trg_subject_legacy_triage_no_truncate
    BEFORE TRUNCATE ON goal_chat.subject_legacy_triage
    FOR EACH STATEMENT EXECUTE FUNCTION goal_chat.block_legacy_triage_mutation();

DROP TRIGGER IF EXISTS trg_subject_legacy_triage_batch_no_update_delete ON goal_chat.subject_legacy_triage_batch;
CREATE TRIGGER trg_subject_legacy_triage_batch_no_update_delete
    BEFORE UPDATE OR DELETE ON goal_chat.subject_legacy_triage_batch
    FOR EACH ROW EXECUTE FUNCTION goal_chat.block_legacy_triage_mutation();

-- 4) 有效决策视图（每个 subject 取最新 revision）
CREATE OR REPLACE VIEW goal_chat.subject_legacy_triage_effective AS
SELECT DISTINCT ON (t.subject_id) t.*
FROM goal_chat.subject_legacy_triage t
ORDER BY t.subject_id, t.decision_revision DESC;

-- 5) 待分诊清单：状态 inactive 但无有效决策 / 快照已过期（updated_at 变化）
CREATE OR REPLACE VIEW goal_chat.subject_legacy_triage_pending AS
SELECT s.id AS subject_id, s.tenant_id, s.goal_chat_id, s.status, s.updated_at,
       CASE
         WHEN t.subject_id IS NULL THEN 'missing_decision'
         ELSE 'snapshot_changed_retriage_required'
       END AS pending_reason
FROM goal_chat.subject s
LEFT JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
WHERE s.status = 'inactive'
  AND (t.subject_id IS NULL
    OR t.original_status IS DISTINCT FROM s.status
    OR t.original_updated_at IS DISTINCT FROM s.updated_at
    OR t.tenant_id IS DISTINCT FROM s.tenant_id
    OR t.goal_chat_id IS DISTINCT FROM s.goal_chat_id);

-- 6) 受控记录函数：检查批次已授权、subject 确为 inactive、必填字段非空、decided_at 合理；
--    同一决定重复调用幂等返回既有 revision，不产生重复行。
CREATE OR REPLACE FUNCTION goal_chat.record_subject_legacy_triage(
    p_subject_id      uuid,
    p_outcome         text,
    p_decided_by      text,
    p_decided_at      timestamptz,
    p_rationale       text,
    p_migration_batch text
) RETURNS goal_chat.subject_legacy_triage
LANGUAGE plpgsql AS $$
DECLARE
    s      goal_chat.subject%ROWTYPE;
    b      goal_chat.subject_legacy_triage_batch%ROWTYPE;
    v_last goal_chat.subject_legacy_triage%ROWTYPE;
    v_next integer;
    v_row  goal_chat.subject_legacy_triage%ROWTYPE;
BEGIN
    SELECT * INTO s FROM goal_chat.subject WHERE id = p_subject_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'triage_subject_not_found:%', p_subject_id;
    END IF;
    IF s.status <> 'inactive' THEN
        RAISE EXCEPTION 'triage_subject_not_inactive:%', p_subject_id;
    END IF;
    SELECT * INTO b FROM goal_chat.subject_legacy_triage_batch WHERE batch_id = p_migration_batch;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'triage_batch_not_authorized:%', p_migration_batch;
    END IF;
    IF p_outcome IS NULL OR p_outcome NOT IN ('abolished', 'legacy_inactive') THEN
        RAISE EXCEPTION 'triage_outcome_invalid';
    END IF;
    IF p_decided_by IS NULL OR length(btrim(p_decided_by)) = 0 THEN
        RAISE EXCEPTION 'triage_decided_by_required';
    END IF;
    IF p_rationale IS NULL OR length(btrim(p_rationale)) = 0 THEN
        RAISE EXCEPTION 'triage_rationale_required';
    END IF;
    IF p_decided_at IS NULL OR p_decided_at < b.authorized_at OR p_decided_at > now() THEN
        RAISE EXCEPTION 'triage_decided_at_invalid';
    END IF;

    SELECT * INTO v_last FROM goal_chat.subject_legacy_triage
     WHERE subject_id = p_subject_id
     ORDER BY decision_revision DESC LIMIT 1;

    IF FOUND
       AND v_last.outcome = p_outcome
       AND v_last.decided_by = p_decided_by
       AND v_last.decided_at = p_decided_at
       AND v_last.rationale = p_rationale
       AND v_last.migration_batch = p_migration_batch
       AND v_last.original_updated_at = s.updated_at THEN
        RETURN v_last;   -- 幂等重试：不追加新 revision
    END IF;

    SELECT COALESCE(max(decision_revision), 0) + 1 INTO v_next
      FROM goal_chat.subject_legacy_triage WHERE subject_id = p_subject_id;

    INSERT INTO goal_chat.subject_legacy_triage
        (subject_id, decision_revision, tenant_id, goal_chat_id, is_root,
         original_status, original_updated_at, original_title,
         outcome, decided_by, decided_at, rationale, migration_batch)
    VALUES
        (p_subject_id, v_next, s.tenant_id, s.goal_chat_id,
         (s.parent_subject_id IS NULL AND s.fork_message_id IS NULL),
         s.status, s.updated_at, s.title,
         p_outcome, p_decided_by, p_decided_at, p_rationale, p_migration_batch)
    RETURNING * INTO v_row;
    RETURN v_row;
END $$;
```

---

## 2. 阶段 B：Owner 分诊 runbook（非迁移文件；人工/授权会话执行）

```sql
-- B-1 建立 Owner 授权批次（Owner 明确授权后录入；无默认批次）
INSERT INTO goal_chat.subject_legacy_triage_batch
    (batch_id, purpose, target_migration, authorized_by, authorized_at, authorization_ref)
VALUES
    ('v04-0085-batch-01', 'v04_inactive_triage', '0085_goal_chat_v04_discussion_model',
     '<Owner 身份记录>', '<Owner 授权时间 timestamptz>', '<Owner 授权记录/链接/决定编号>');

-- B-2 逐行盘点待分诊记录（只读）
SELECT p.subject_id, p.tenant_id, p.goal_chat_id, p.status, p.updated_at, p.pending_reason,
       s.title, s.parent_subject_id, s.fork_message_id
FROM goal_chat.subject_legacy_triage_pending p
JOIN goal_chat.subject s ON s.id = p.subject_id
ORDER BY p.goal_chat_id, p.subject_id;

-- B-3 逐行记录 Owner 决定（每行一次；outcome 只能由 Owner 明确指定）
--     outcome='abolished'       → Owner 明确确认该行等价于 V0.4 废除
--     outcome='legacy_inactive' → 语义不可判定，只读保留为 legacy_inactive
SELECT goal_chat.record_subject_legacy_triage(
    p_subject_id      => '<subject uuid>',
    p_outcome         => 'legacy_inactive',   -- 或 'abolished'
    p_decided_by      => '<Owner 身份记录>',
    p_decided_at      => '<决定时间 timestamptz>',
    p_rationale       => '<Owner 决策依据/备注（必填）>',
    p_migration_batch => 'v04-0085-batch-01');

-- B-4 进入 0085 前的门禁检查（必须 0 行待分诊）
SELECT count(*) AS pending_before_0085 FROM goal_chat.subject_legacy_triage_pending;
```

- 重试：同一决定重复执行 B-3 幂等（函数返回既有 revision，不追加）；改判追加新 revision（append-only 保留历史）。
- fail-closed：只要 `pending_before_0085 > 0`，0085 的 G-2 抛 `migration_0085_inactive_untriaged` 并整体回滚。
- 不得由迁移、脚本或实现任务自动生成 `decided_by`/`rationale`/`outcome`；无 Owner 授权批次的行无法写入（函数检查 batch）。

---

## 3. 阶段 C：`migrations/0085_goal_chat_v04_discussion_model.sql`（正式迁移，单一事务）

> 执行方式：`psql -v ON_ERROR_STOP=1 --single-transaction -f migrations/0085_goal_chat_v04_discussion_model.sql`，或 sqlx 默认事务迁移。**文件内不写 BEGIN/COMMIT**。每个步骤前的 `--- 前置 / 结果` 为设计说明；SQL 按顺序直接执行。
> 关键顺序约束（修复 B1）：`parent_subject_id → derived_from_subject_id` 改名与 `legacy_root_subject_id` 列创建在 **S4-1** 完成，之后才被使用；legacy 归档表在 S2 已创建、根行在 S4-3 写入归档、子行在 S4-9 才写 `legacy_root_subject_id`；所有新列在首次引用前创建；`uq_message_sequence` 在重编号前删除（避免旧唯一约束与新序号冲突）；`PM-10/PM-10-B` 触发器在全部迁移 DML 之后创建（避免迁移自身的状态改判被废除触发器拦截）。

```sql
-- =====================================================================
-- 0085_goal_chat_v04_discussion_model.sql
-- 前置：0076–0083 旧 schema + 0084 阶段 A 已应用；单事务执行
-- =====================================================================

-- ---------------------------------------------------------------------
-- S0  G-0/G-1/G-2 守卫：schema 版本、静止、inactive 分诊完备
--     前置：旧 schema + 0084 台账
--     结果：不满足任一条件即 RAISE，整个迁移回滚（旧 schema 原样保留）
-- ---------------------------------------------------------------------
DO $guard$
DECLARE
    v_untriaged integer;
BEGIN
    IF to_regclass('goal_chat.main_conversation') IS NULL THEN
        RAISE EXCEPTION 'migration_0085_precondition_failed: main_conversation missing';
    END IF;
    IF to_regclass('goal_chat.goal_discussion') IS NOT NULL THEN
        RAISE EXCEPTION 'migration_0085_precondition_failed: goal_discussion already exists';
    END IF;
    IF to_regclass('goal_chat.subject_legacy_triage') IS NULL
       OR to_regclass('goal_chat.subject_legacy_triage_batch') IS NULL THEN
        RAISE EXCEPTION 'migration_0085_precondition_failed: stage A migration 0084 not applied';
    END IF;

    IF EXISTS (SELECT 1 FROM goal_chat.execution WHERE status IN ('queued','running')) THEN
        RAISE EXCEPTION 'migration_0085_not_quiescent: execution queued/running';
    END IF;
    IF EXISTS (SELECT 1 FROM goal_chat.cognition_refresh WHERE status IN ('queued','running')) THEN
        RAISE EXCEPTION 'migration_0085_not_quiescent: cognition_refresh queued/running';
    END IF;
    IF EXISTS (SELECT 1 FROM goal_chat.member_assignment WHERE status IN ('pending','running')) THEN
        RAISE EXCEPTION 'migration_0085_not_quiescent: member_assignment pending/running';
    END IF;

    SELECT count(*) INTO v_untriaged
    FROM goal_chat.subject s
    LEFT JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
    WHERE s.status = 'inactive'
      AND (t.subject_id IS NULL
        OR t.original_status <> 'inactive'
        OR t.original_updated_at IS DISTINCT FROM s.updated_at
        OR t.tenant_id <> s.tenant_id
        OR t.goal_chat_id <> s.goal_chat_id);
    IF v_untriaged > 0 THEN
        RAISE EXCEPTION 'migration_0085_inactive_untriaged: % row(s)', v_untriaged;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM goal_chat.subject_legacy_triage_effective t
        JOIN goal_chat.subject s ON s.id = t.subject_id
        WHERE s.status <> 'inactive'
    ) THEN
        RAISE EXCEPTION 'migration_0085_stale_triage_decision';
    END IF;
END $guard$;

-- S0-b 迁移前快照（事务提交时自动删除；供 S14 事务尾断言比对）
CREATE TEMP TABLE _m0085_snapshot ON COMMIT DROP AS
SELECT
    (SELECT count(*) FROM goal_chat.goal_chat)                         AS goal_chats_old,
    (SELECT count(*) FROM goal_chat.main_conversation)                 AS conversations_old,
    (SELECT count(*) FROM goal_chat.subject)                           AS subjects_old,
    (SELECT count(*) FROM goal_chat.subject WHERE parent_subject_id IS NULL)     AS roots_old,
    (SELECT count(*) FROM goal_chat.subject WHERE parent_subject_id IS NOT NULL) AS nonroot_subjects_old,
    (SELECT count(*) FROM goal_chat.subject s
       JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
      WHERE s.status = 'inactive' AND s.parent_subject_id IS NOT NULL
        AND t.outcome = 'abolished')                                   AS triaged_abolished_nonroot,
    (SELECT count(*) FROM goal_chat.subject s
       JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
      WHERE s.status = 'inactive' AND s.parent_subject_id IS NOT NULL
        AND t.outcome = 'legacy_inactive')                             AS triaged_legacy_nonroot,
    (SELECT count(*) FROM goal_chat.message)                           AS messages_old,
    (SELECT count(*) FROM goal_chat.execution)                         AS executions_old,
    (SELECT count(*) FROM goal_chat.output)                            AS outputs_old,
    (SELECT md5(COALESCE(string_agg(tenant_id::text||':'||goal_chat_id::text||':'||id::text, ',' ORDER BY id), ''))
       FROM goal_chat.output)                                          AS output_owner_sig_old,
    (SELECT count(*) FROM goal_chat.subject_domain_object_activation a
       JOIN goal_chat.subject s ON s.id = a.subject_id
      WHERE s.parent_subject_id IS NULL)                               AS root_activations_old,
    (SELECT count(*) FROM goal_chat.cognition_refresh r
       JOIN goal_chat.subject s ON s.id = r.subject_id
      WHERE s.parent_subject_id IS NULL)                               AS root_refreshes_old;

-- ---------------------------------------------------------------------
-- S1  新建 Discussion / 归档 / 统一时间线登记表 / 引用表
--     前置：旧表在位（message PK/scope anchor、goal_chat uq 存在）
--     结果：新表就位，尚不影响旧表
-- ---------------------------------------------------------------------

-- S1-1 GoalDiscussion（PM-1；正向 FK 为 DEFERRABLE 以配合 PM-13 双向互指）
CREATE TABLE goal_chat.goal_discussion (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id     uuid NOT NULL,
    goal_chat_id  uuid NOT NULL,
    next_sequence bigint NOT NULL DEFAULT 0,
    created_at    timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_goal_discussion_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
    CONSTRAINT uq_goal_discussion_one_per_goal_chat UNIQUE (tenant_id, goal_chat_id),
    CONSTRAINT chk_goal_discussion_next_sequence CHECK (next_sequence >= 0),
    CONSTRAINT fk_goal_discussion_goal_chat FOREIGN KEY (tenant_id, goal_chat_id)
        REFERENCES goal_chat.goal_chat (tenant_id, id) DEFERRABLE INITIALLY DEFERRED
);

-- S1-2 SubjectDiscussion（PM-2）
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
    CONSTRAINT chk_subject_discussion_archived_shape CHECK ((status = 'archived') = (archived_at IS NOT NULL)),
    CONSTRAINT chk_subject_discussion_next_sequence CHECK (next_sequence >= 0),
    CONSTRAINT fk_subject_discussion_goal_chat FOREIGN KEY (tenant_id, goal_chat_id)
        REFERENCES goal_chat.goal_chat (tenant_id, id),
    CONSTRAINT fk_subject_discussion_subject FOREIGN KEY (tenant_id, goal_chat_id, subject_id)
        REFERENCES goal_chat.subject (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED
);

-- S1-3 旧 Root Subject 归档表（PM-3 / §4.2）
CREATE TABLE goal_chat.subject_legacy_root (
    id                       uuid PRIMARY KEY,
    tenant_id                uuid NOT NULL,
    goal_chat_id             uuid NOT NULL,
    title                    text,
    description              text,
    status_old               text NOT NULL,
    cognition_digest         jsonb,
    cognition_digest_version bigint NOT NULL DEFAULT 0,
    created_at               timestamptz NOT NULL,
    updated_at               timestamptz NOT NULL,
    archived_at              timestamptz NOT NULL DEFAULT now(),
    migrated_by              text NOT NULL DEFAULT 'migration_0085',
    triage_outcome           text,
    CONSTRAINT uq_subject_legacy_root_anchor UNIQUE (tenant_id, goal_chat_id, id),
    CONSTRAINT chk_subject_legacy_root_status_old CHECK (status_old IN ('active','inactive')),
    CONSTRAINT chk_subject_legacy_root_triage CHECK (
        (status_old = 'inactive' AND triage_outcome IN ('abolished','legacy_inactive'))
        OR (status_old = 'active' AND triage_outcome IS NULL)),
    CONSTRAINT fk_subject_legacy_root_goal_chat FOREIGN KEY (tenant_id, goal_chat_id)
        REFERENCES goal_chat.goal_chat (tenant_id, id)
);

-- S1-4 Root 的 activation / cognition_refresh 归档表（复制列/默认值/CHECK/PK/索引；不复制 FK）
CREATE TABLE goal_chat.subject_domain_object_activation_legacy_root
    (LIKE goal_chat.subject_domain_object_activation
     INCLUDING DEFAULTS INCLUDING CONSTRAINTS INCLUDING INDEXES);
CREATE TABLE goal_chat.cognition_refresh_legacy_root
    (LIKE goal_chat.cognition_refresh
     INCLUDING DEFAULTS INCLUDING CONSTRAINTS INCLUDING INDEXES);

-- S1-5 统一时间线登记表（PM-15；B3：Discussion 内跨类型 sequence 唯一）
CREATE TABLE goal_chat.discussion_timeline_entry (
    id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           uuid NOT NULL,
    goal_chat_id        uuid NOT NULL,
    discussion_kind     text NOT NULL,
    discussion_id       uuid NOT NULL,
    goal_discussion_id  uuid,
    subject_discussion_id uuid,
    sequence            bigint NOT NULL,
    entry_kind          text NOT NULL,
    message_id          uuid,
    context_reference_id uuid,
    created_at          timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_timeline_entry_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
    -- 跨类型唯一：同一 Discussion（kind + id 共同标识）内 sequence 唯一，不区分 entry_kind
    CONSTRAINT uq_timeline_entry_discussion_sequence UNIQUE (tenant_id, discussion_kind, discussion_id, sequence),
    -- 供子表复合 FK 定位（discussion + sequence 全锚定）
    CONSTRAINT uq_timeline_entry_addressable
        UNIQUE (id, tenant_id, goal_chat_id, discussion_kind, discussion_id, sequence),
    -- 1:1 互指键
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
    CONSTRAINT fk_timeline_entry_goal_discussion FOREIGN KEY (tenant_id, goal_chat_id, goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_timeline_entry_subject_discussion FOREIGN KEY (tenant_id, goal_chat_id, subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_timeline_entry_message FOREIGN KEY (tenant_id, goal_chat_id, message_id)
        REFERENCES goal_chat.message (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED
);

-- S1-6 显式引用表（PM-5；timeline_entry_id 1:1 绑定；target_* 锚与 sequence 由复合 FK 钉死）
CREATE TABLE goal_chat.context_reference (
    id                      uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id               uuid NOT NULL,
    goal_chat_id            uuid NOT NULL,
    timeline_entry_id       uuid NOT NULL,
    target_discussion_kind  text NOT NULL,
    target_discussion_id    uuid NOT NULL,
    target_goal_discussion_id    uuid,
    target_subject_discussion_id uuid,
    sequence                bigint NOT NULL,
    source_message_id       uuid NOT NULL,
    created_by              uuid NOT NULL REFERENCES core.principal(id),
    created_at              timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_context_reference_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
    CONSTRAINT uq_context_reference_timeline_entry UNIQUE (timeline_entry_id),
    CONSTRAINT chk_context_reference_sequence CHECK (sequence >= 1),
    CONSTRAINT chk_context_reference_discussion_kind CHECK (target_discussion_kind IN ('goal','subject')),
    CONSTRAINT chk_context_reference_target_shape CHECK (
        (target_discussion_kind = 'goal' AND target_goal_discussion_id IS NOT NULL
            AND target_goal_discussion_id = target_discussion_id AND target_subject_discussion_id IS NULL)
        OR (target_discussion_kind = 'subject' AND target_subject_discussion_id IS NOT NULL
            AND target_subject_discussion_id = target_discussion_id AND target_goal_discussion_id IS NULL)),
    CONSTRAINT fk_context_reference_goal_discussion FOREIGN KEY (tenant_id, goal_chat_id, target_goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_context_reference_subject_discussion FOREIGN KEY (tenant_id, goal_chat_id, target_subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_context_reference_source_message FOREIGN KEY (tenant_id, goal_chat_id, source_message_id)
        REFERENCES goal_chat.message (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_context_reference_timeline_entry FOREIGN KEY (timeline_entry_id)
        REFERENCES goal_chat.discussion_timeline_entry (id) DEFERRABLE INITIALLY DEFERRED,
    CONSTRAINT fk_context_reference_timeline_entry_pair FOREIGN KEY (timeline_entry_id, id)
        REFERENCES goal_chat.discussion_timeline_entry (id, context_reference_id) DEFERRABLE INITIALLY DEFERRED,
    CONSTRAINT fk_context_reference_timeline_entry_anchor FOREIGN KEY
        (timeline_entry_id, tenant_id, goal_chat_id, target_discussion_kind, target_discussion_id, sequence)
        REFERENCES goal_chat.discussion_timeline_entry
        (id, tenant_id, goal_chat_id, discussion_kind, discussion_id, sequence) DEFERRABLE INITIALLY DEFERRED
);

-- S1-7 反向 FK：entry.context_reference_id → context_reference（此时目标表已存在）
ALTER TABLE goal_chat.discussion_timeline_entry
    ADD CONSTRAINT fk_timeline_entry_context_reference
    FOREIGN KEY (tenant_id, goal_chat_id, context_reference_id)
    REFERENCES goal_chat.context_reference (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED;

CREATE UNIQUE INDEX uq_context_reference_unique_pair
    ON goal_chat.context_reference (tenant_id, goal_chat_id, target_discussion_kind, target_discussion_id, source_message_id);
CREATE INDEX idx_context_reference_target_sequence
    ON goal_chat.context_reference (tenant_id, goal_chat_id, target_discussion_kind, target_discussion_id, sequence);

-- S1-8 旧表新增列（全部可空起步；回填后才加 NOT NULL/FK/CHECK）
ALTER TABLE goal_chat.message
    ADD COLUMN goal_discussion_id uuid,
    ADD COLUMN subject_discussion_id uuid,
    ADD COLUMN timeline_discussion_kind text,
    ADD COLUMN timeline_discussion_id uuid,
    ADD COLUMN timeline_entry_id uuid;

ALTER TABLE goal_chat.execution
    ADD COLUMN source_discussion_kind text,
    ADD COLUMN source_discussion_id uuid,
    ADD COLUMN source_goal_discussion_id uuid,
    ADD COLUMN source_subject_discussion_id uuid;

ALTER TABLE goal_chat.output
    ADD COLUMN provenance_goal_discussion_id uuid,
    ADD COLUMN provenance_subject_discussion_id uuid;

ALTER TABLE goal_chat.goal_chat
    ADD COLUMN goal_discussion_id uuid,
    ADD COLUMN write_epoch bigint NOT NULL DEFAULT 1,
    ADD CONSTRAINT chk_goal_chat_write_epoch CHECK (write_epoch >= 1);

ALTER TABLE goal_chat.subject
    ADD COLUMN abolished_at timestamptz,
    ADD COLUMN subject_discussion_id uuid,
    ADD COLUMN legacy_root_subject_id uuid,
    ADD COLUMN current_direction_child_subject_id uuid,
    ADD COLUMN final_conclusion_child_subject_id uuid,
    ADD COLUMN official_name_confirmed_by uuid REFERENCES core.principal(id),
    ADD COLUMN official_name_confirmed_at timestamptz,
    ADD COLUMN client_request_id uuid,
    ADD CONSTRAINT chk_subject_official_name_confirmed_shape
        CHECK ((official_name_confirmed_by IS NULL) = (official_name_confirmed_at IS NULL));

-- ---------------------------------------------------------------------
-- S2  回填 Discussion 行
--     前置：S1 表就位；旧 main_conversation / subject 未改结构（列名仍为 parent_subject_id）
--     结果：GD 行数 = 旧 main_conversation 数；每个非 root Subject 恰一行 SD
-- ---------------------------------------------------------------------
INSERT INTO goal_chat.goal_discussion (id, tenant_id, goal_chat_id, next_sequence, created_at)
SELECT mc.id, mc.tenant_id, mc.goal_chat_id, 0, mc.created_at
FROM goal_chat.main_conversation mc;

INSERT INTO goal_chat.subject_discussion
    (id, tenant_id, goal_chat_id, subject_id, status, next_sequence, archived_at, created_at)
SELECT gen_random_uuid(), s.tenant_id, s.goal_chat_id, s.id,
       CASE WHEN s.status = 'active' THEN 'active' ELSE 'archived' END,
       0,
       CASE WHEN s.status = 'inactive' THEN t.decided_at END,
       s.created_at
FROM goal_chat.subject s
LEFT JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
WHERE s.parent_subject_id IS NOT NULL;   -- root 迁出，不建 SD

-- ---------------------------------------------------------------------
-- S3  Subject 结构改造 · 第一阶段（改名 / 删 fork / 删旧状态 CHECK / 归档 root）
--     前置：S2 完成（用旧列名 parent_subject_id 识别 root）
--     结果：derived_from_subject_id 改名生效；legacy_root_subject_id 列已建；
--           root 归档完成；inactive 尚未改判（旧 CHECK 已删，新 CHECK 未加）
-- ---------------------------------------------------------------------
-- S3-1 旧列名 → 新列名（此后所有 SQL 只用 derived_from_subject_id）
ALTER TABLE goal_chat.subject RENAME COLUMN parent_subject_id TO derived_from_subject_id;
ALTER INDEX goal_chat.idx_subject_parent RENAME TO idx_subject_derived_from;
ALTER TABLE goal_chat.subject
    RENAME CONSTRAINT fk_subject_parent_same_goal_chat TO fk_subject_derived_from_same_goal_chat;

-- S3-2 退役 Root 唯一索引与 fork 列
DROP INDEX goal_chat.uq_subject_single_root;
ALTER TABLE goal_chat.subject DROP CONSTRAINT fk_subject_fork_message_same_goal_chat;
ALTER TABLE goal_chat.subject DROP CONSTRAINT chk_subject_parent_fork_pair;
ALTER TABLE goal_chat.subject DROP COLUMN fork_message_id;

-- S3-3 新列 legacy_root_subject_id 的 FK（归档表已建、列尚全 NULL，校验通过）
ALTER TABLE goal_chat.subject
    ADD CONSTRAINT fk_subject_legacy_root
        FOREIGN KEY (tenant_id, goal_chat_id, legacy_root_subject_id)
        REFERENCES goal_chat.subject_legacy_root (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT chk_subject_not_self_derived
        CHECK (derived_from_subject_id IS DISTINCT FROM id);

-- S3-4 删除旧状态 CHECK（必须先删，才能写入新状态值）
ALTER TABLE goal_chat.subject DROP CONSTRAINT chk_subject_status;

-- S3-5 Root 归档：先复制 root 行（保留原始 status_old；inactive root 同时记录 triage_outcome）
INSERT INTO goal_chat.subject_legacy_root
    (id, tenant_id, goal_chat_id, title, description, status_old,
     cognition_digest, cognition_digest_version, created_at, updated_at,
     archived_at, migrated_by, triage_outcome)
SELECT s.id, s.tenant_id, s.goal_chat_id, s.title, s.description, s.status,
       s.cognition_digest, s.cognition_digest_version, s.created_at, s.updated_at,
       now(), 'migration_0085', t.outcome
FROM goal_chat.subject s
LEFT JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
WHERE s.derived_from_subject_id IS NULL;

-- S3-6 Root 的 activation / cognition_refresh 行：复制进 legacy 表后从 live 表删除
INSERT INTO goal_chat.subject_domain_object_activation_legacy_root
SELECT a.*
FROM goal_chat.subject_domain_object_activation a
JOIN goal_chat.subject s ON s.id = a.subject_id
WHERE s.derived_from_subject_id IS NULL;

DELETE FROM goal_chat.subject_domain_object_activation a
USING goal_chat.subject s
WHERE a.subject_id = s.id AND s.derived_from_subject_id IS NULL;

INSERT INTO goal_chat.cognition_refresh_legacy_root
SELECT r.*
FROM goal_chat.cognition_refresh r
JOIN goal_chat.subject s ON s.id = r.subject_id
WHERE s.derived_from_subject_id IS NULL;

DELETE FROM goal_chat.cognition_refresh r
USING goal_chat.subject s
WHERE r.subject_id = s.id AND s.derived_from_subject_id IS NULL;

-- S3-7 按 Owner 分诊台账改判 inactive（G-2 已保证全部已分诊且快照一致）
--      abolished      → status='abolished', abolished_at = Owner 决定时间 decided_at（不伪造 now()/updated_at）
--      legacy_inactive→ status='legacy_inactive', abolished_at = NULL
UPDATE goal_chat.subject s
SET status = t.outcome,
    abolished_at = CASE WHEN t.outcome = 'abolished' THEN t.decided_at END
FROM goal_chat.subject_legacy_triage_effective t
WHERE s.id = t.subject_id
  AND s.status = 'inactive';

-- S3-8 新状态 CHECK + 形状约束（legacy_inactive 形状不再要求 derived_from 非空——root 的直接子行 derived_from 已置 NULL）
ALTER TABLE goal_chat.subject
    ADD CONSTRAINT chk_subject_status_v04
        CHECK (status IN ('active','abolished','legacy_inactive')),
    ADD CONSTRAINT chk_subject_abolished_shape
        CHECK ((status = 'abolished') = (abolished_at IS NOT NULL));

-- S3-9 非 root Subject 回填 subject_discussion_id（root 行仍 NULL，将在 S8 删除）
UPDATE goal_chat.subject s
SET subject_discussion_id = sd.id
FROM goal_chat.subject_discussion sd
WHERE sd.subject_id = s.id;

-- S3-10 Root 的直接子行脱离 live root，改记 legacy_root_subject_id 溯源
--       （归档表已有 root 行，FK 校验通过；此后 live root = derived_from IS NULL AND legacy_root IS NULL）
UPDATE goal_chat.subject c
SET legacy_root_subject_id = c.derived_from_subject_id,
    derived_from_subject_id = NULL
WHERE c.derived_from_subject_id IS NOT NULL
  AND EXISTS (
      SELECT 1 FROM goal_chat.subject_legacy_root r
      WHERE r.id = c.derived_from_subject_id
        AND r.tenant_id = c.tenant_id
        AND r.goal_chat_id = c.goal_chat_id);

-- ---------------------------------------------------------------------
-- S4  Message 重锚定 + 统一时间线条目回填 + 确定性重编号
--     前置：S3 完成（非 root subject 有 SD；root 仍存活但不再被误判）
--     结果：每条 message 有 1 条 kind='message' 的 timeline entry；
--           各 Discussion 内 sequence 为 1..n 连续；next_sequence = max(sequence)
-- ---------------------------------------------------------------------
-- S4-1 先删除旧会话级唯一约束（否则重编号中途会与旧序列值碰撞）
ALTER TABLE goal_chat.message DROP CONSTRAINT uq_message_sequence;

-- S4-2 确定性映射与重编号：目标 Discussion + 新序号（旧 sequence 升序，同序号按 id 升序）
CREATE TEMP TABLE _m0085_message_map ON COMMIT DROP AS
SELECT m.id AS message_id,
       m.tenant_id,
       m.goal_chat_id,
       CASE WHEN s.derived_from_subject_id IS NULL AND s.legacy_root_subject_id IS NULL
            THEN 'goal' ELSE 'subject' END AS discussion_kind,
       CASE WHEN s.derived_from_subject_id IS NULL AND s.legacy_root_subject_id IS NULL
            THEN gd.id ELSE sd.id END AS discussion_id,
       m.sequence AS old_sequence,
       row_number() OVER (
           PARTITION BY
               CASE WHEN s.derived_from_subject_id IS NULL AND s.legacy_root_subject_id IS NULL
                    THEN 'goal' ELSE 'subject' END,
               CASE WHEN s.derived_from_subject_id IS NULL AND s.legacy_root_subject_id IS NULL
                    THEN gd.id ELSE sd.id END
           ORDER BY m.sequence, m.id) AS new_sequence,
       m.created_at
FROM goal_chat.message m
JOIN goal_chat.subject s
  ON s.id = m.subject_id AND s.tenant_id = m.tenant_id AND s.goal_chat_id = m.goal_chat_id
JOIN goal_chat.goal_discussion gd
  ON gd.tenant_id = m.tenant_id AND gd.goal_chat_id = m.goal_chat_id AND gd.id = m.conversation_id
LEFT JOIN goal_chat.subject_discussion sd
  ON sd.tenant_id = m.tenant_id AND sd.goal_chat_id = m.goal_chat_id AND sd.subject_id = s.id;

DO $$
DECLARE v_missing integer;
BEGIN
    SELECT count(*) INTO v_missing FROM _m0085_message_map WHERE discussion_id IS NULL;
    IF v_missing > 0 THEN
        RAISE EXCEPTION 'migration_0085_message_unmapped: % row(s)', v_missing;
    END IF;
    SELECT count(*) INTO v_missing
    FROM goal_chat.message m LEFT JOIN _m0085_message_map mm ON mm.message_id = m.id
    WHERE mm.message_id IS NULL;
    IF v_missing > 0 THEN
        RAISE EXCEPTION 'migration_0085_message_map_incomplete: % row(s)', v_missing;
    END IF;
END $$;

-- S4-3 为每条 message 插入 timeline entry（每 Discussion 内 1..n；entry.message_id → message 为延迟 FK）
INSERT INTO goal_chat.discussion_timeline_entry
    (id, tenant_id, goal_chat_id, discussion_kind, discussion_id,
     goal_discussion_id, subject_discussion_id, sequence, entry_kind,
     message_id, context_reference_id, created_at)
SELECT gen_random_uuid(), mm.tenant_id, mm.goal_chat_id, mm.discussion_kind, mm.discussion_id,
       CASE WHEN mm.discussion_kind = 'goal' THEN mm.discussion_id END,
       CASE WHEN mm.discussion_kind = 'subject' THEN mm.discussion_id END,
       mm.new_sequence, 'message', mm.message_id, NULL, mm.created_at
FROM _m0085_message_map mm;

-- S4-4 回填 message 的新归属列、新序号与 timeline_entry_id（互指 1:1）
UPDATE goal_chat.message m
SET goal_discussion_id      = CASE WHEN mm.discussion_kind = 'goal' THEN mm.discussion_id END,
    subject_discussion_id   = CASE WHEN mm.discussion_kind = 'subject' THEN mm.discussion_id END,
    timeline_discussion_kind = mm.discussion_kind,
    timeline_discussion_id  = mm.discussion_id,
    sequence                = mm.new_sequence,
    timeline_entry_id       = e.id
FROM _m0085_message_map mm, goal_chat.discussion_timeline_entry e
WHERE m.id = mm.message_id
  AND e.message_id = mm.message_id
  AND e.entry_kind = 'message';

-- S4-5 next_sequence = 各 Discussion 已分配的最大序号
UPDATE goal_chat.goal_discussion d
SET next_sequence = COALESCE((
    SELECT max(e.sequence) FROM goal_chat.discussion_timeline_entry e
    WHERE e.tenant_id = d.tenant_id AND e.discussion_kind = 'goal' AND e.discussion_id = d.id), 0);

UPDATE goal_chat.subject_discussion d
SET next_sequence = COALESCE((
    SELECT max(e.sequence) FROM goal_chat.discussion_timeline_entry e
    WHERE e.tenant_id = d.tenant_id AND e.discussion_kind = 'subject' AND e.discussion_id = d.id), 0);

-- S4-6 message 新约束（归属形状 / 引用讨论 / 与 timeline entry 1:1 + 锚钉死）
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
    ADD CONSTRAINT fk_message_goal_discussion FOREIGN KEY (tenant_id, goal_chat_id, goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT fk_message_subject_discussion FOREIGN KEY (tenant_id, goal_chat_id, subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT fk_message_timeline_entry FOREIGN KEY (timeline_entry_id)
        REFERENCES goal_chat.discussion_timeline_entry (id) DEFERRABLE INITIALLY DEFERRED,
    ADD CONSTRAINT fk_message_timeline_entry_pair FOREIGN KEY (timeline_entry_id, id)
        REFERENCES goal_chat.discussion_timeline_entry (id, message_id) DEFERRABLE INITIALLY DEFERRED,
    ADD CONSTRAINT fk_message_timeline_entry_anchor FOREIGN KEY
        (timeline_entry_id, tenant_id, goal_chat_id, timeline_discussion_kind, timeline_discussion_id, sequence)
        REFERENCES goal_chat.discussion_timeline_entry
        (id, tenant_id, goal_chat_id, discussion_kind, discussion_id, sequence) DEFERRABLE INITIALLY DEFERRED;

-- ---------------------------------------------------------------------
-- S5  Execution 源锚重锚定 + 旧约束/列拆除 + 新约束/索引
--     前置：S4 完成（message 新归属/时间线列已回填）
--     结果：execution 源 Discussion = 源消息的 Discussion；reply 绑定/串行守卫按 Discussion 重建
-- ---------------------------------------------------------------------
UPDATE goal_chat.execution e
SET source_discussion_kind     = m.timeline_discussion_kind,
    source_discussion_id       = m.timeline_discussion_id,
    source_goal_discussion_id  = m.goal_discussion_id,
    source_subject_discussion_id = m.subject_discussion_id
FROM goal_chat.message m
WHERE m.tenant_id = e.tenant_id AND m.goal_chat_id = e.goal_chat_id AND m.id = e.source_message_id;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM goal_chat.execution e
        LEFT JOIN goal_chat.message m
          ON m.tenant_id = e.tenant_id AND m.goal_chat_id = e.goal_chat_id AND m.id = e.source_message_id
        WHERE e.source_discussion_id IS NULL
           OR m.id IS NULL
           OR m.conversation_id <> e.conversation_id
           OR m.subject_id <> e.source_subject_id
           OR m.message_kind <> e.source_message_kind
    ) THEN
        RAISE EXCEPTION 'migration_0085_execution_reanchor_mismatch';
    END IF;
END $$;

-- S5-1 拆除旧 FK/唯一约束（顺序：先拆依赖方）
ALTER TABLE goal_chat.message DROP CONSTRAINT fk_message_execution_same_conversation_subject;
ALTER TABLE goal_chat.execution
    DROP CONSTRAINT fk_execution_source_message,
    DROP CONSTRAINT fk_execution_conversation,
    DROP CONSTRAINT fk_execution_source_subject,
    DROP CONSTRAINT uq_execution_reply_binding;
ALTER TABLE goal_chat.message DROP CONSTRAINT uq_message_source_binding;

-- S5-2 重建 message 源绑定唯一键（新 Discussion 锚 + message_kind）
ALTER TABLE goal_chat.message
    ADD CONSTRAINT uq_message_source_binding
    UNIQUE (tenant_id, goal_chat_id, timeline_discussion_kind, timeline_discussion_id, id, message_kind);

-- S5-3 execution 新约束/新 FK
ALTER TABLE goal_chat.execution
    ALTER COLUMN source_discussion_kind SET NOT NULL,
    ALTER COLUMN source_discussion_id SET NOT NULL,
    ADD CONSTRAINT chk_execution_source_discussion_kind CHECK (source_discussion_kind IN ('goal','subject')),
    ADD CONSTRAINT chk_execution_source_discussion_shape CHECK (
        (source_discussion_kind = 'goal' AND source_goal_discussion_id IS NOT NULL
            AND source_goal_discussion_id = source_discussion_id AND source_subject_discussion_id IS NULL)
        OR (source_discussion_kind = 'subject' AND source_subject_discussion_id IS NOT NULL
            AND source_subject_discussion_id = source_discussion_id AND source_goal_discussion_id IS NULL)),
    ADD CONSTRAINT fk_execution_source_goal_discussion FOREIGN KEY (tenant_id, goal_chat_id, source_goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT fk_execution_source_subject_discussion FOREIGN KEY (tenant_id, goal_chat_id, source_subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT uq_execution_reply_binding
        UNIQUE (tenant_id, goal_chat_id, source_discussion_kind, source_discussion_id, id),
    ADD CONSTRAINT fk_execution_source_message FOREIGN KEY
        (tenant_id, goal_chat_id, source_discussion_kind, source_discussion_id, source_message_id, source_message_kind)
        REFERENCES goal_chat.message
        (tenant_id, goal_chat_id, timeline_discussion_kind, timeline_discussion_id, id, message_kind);

-- S5-4 拆除 execution 旧列/旧索引
DROP INDEX goal_chat.uq_execution_one_active_per_subject;
ALTER TABLE goal_chat.execution
    DROP COLUMN conversation_id,
    DROP COLUMN source_subject_id;

-- S5-5 per-Discussion 串行守卫（单一索引覆盖两种 Discussion）
CREATE UNIQUE INDEX uq_execution_one_active_per_discussion
    ON goal_chat.execution (tenant_id, goal_chat_id, source_discussion_kind, source_discussion_id)
    WHERE status IN ('queued','running');

-- S5-6 最终团队回复与 Execution 的绑定 FK（重锚定到 Discussion）
ALTER TABLE goal_chat.message
    ADD CONSTRAINT fk_message_execution_same_discussion
    FOREIGN KEY (tenant_id, goal_chat_id, timeline_discussion_kind, timeline_discussion_id, execution_id)
    REFERENCES goal_chat.execution (tenant_id, goal_chat_id, source_discussion_kind, source_discussion_id, id);

-- S5-7 拆除 message 旧列、旧 FK、旧索引，建立新幂等索引（Discussion 作用域）
DROP INDEX goal_chat.uq_message_client_submission;
DROP INDEX goal_chat.idx_message_subject_sequence;
ALTER TABLE goal_chat.message
    DROP CONSTRAINT fk_message_conversation,
    DROP CONSTRAINT fk_message_subject;
ALTER TABLE goal_chat.message
    DROP COLUMN conversation_id,
    DROP COLUMN subject_id;

CREATE UNIQUE INDEX uq_message_discussion_client_submission
    ON goal_chat.message (tenant_id, goal_chat_id, timeline_discussion_kind, timeline_discussion_id, client_submission_id)
    WHERE message_kind = 'user';

-- ---------------------------------------------------------------------
-- S6  Output provenance 重锚定
--     前置：S3 完成（root 判定可用；SD 已建）
--     结果：provenance 指向 GoalDiscussion/SubjectDiscussion；owner(goal_chat_id) 不动
-- ---------------------------------------------------------------------
UPDATE goal_chat.output o
SET provenance_goal_discussion_id = CASE
        WHEN s.derived_from_subject_id IS NULL AND s.legacy_root_subject_id IS NULL THEN gd.id END,
    provenance_subject_discussion_id = CASE
        WHEN NOT (s.derived_from_subject_id IS NULL AND s.legacy_root_subject_id IS NULL) THEN sd.id END
FROM goal_chat.subject s
JOIN goal_chat.goal_discussion gd
  ON gd.tenant_id = s.tenant_id AND gd.goal_chat_id = s.goal_chat_id
LEFT JOIN goal_chat.subject_discussion sd ON sd.subject_id = s.id
WHERE s.tenant_id = o.tenant_id AND s.goal_chat_id = o.goal_chat_id AND s.id = o.source_subject_id;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM goal_chat.output o
        WHERE (o.provenance_goal_discussion_id IS NULL) = (o.provenance_subject_discussion_id IS NULL)
    ) THEN
        RAISE EXCEPTION 'migration_0085_output_provenance_unmapped';
    END IF;
END $$;

ALTER TABLE goal_chat.output DROP CONSTRAINT fk_output_source_subject;
ALTER TABLE goal_chat.output DROP COLUMN source_subject_id;
ALTER TABLE goal_chat.output
    ADD CONSTRAINT chk_output_provenance_xor
        CHECK ((provenance_goal_discussion_id IS NOT NULL) <> (provenance_subject_discussion_id IS NOT NULL)),
    ADD CONSTRAINT fk_output_provenance_goal_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, provenance_goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT fk_output_provenance_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, provenance_subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id);

-- ---------------------------------------------------------------------
-- S7  GoalChat 行改造：goal_discussion_id 反向列 / 删除 current_subject_id / write_epoch
-- ---------------------------------------------------------------------
UPDATE goal_chat.goal_chat gc
SET goal_discussion_id = d.id
FROM goal_chat.goal_discussion d
WHERE d.tenant_id = gc.tenant_id AND d.goal_chat_id = gc.id;

ALTER TABLE goal_chat.goal_chat DROP CONSTRAINT fk_goal_chat_current_subject;
ALTER TABLE goal_chat.goal_chat DROP COLUMN current_subject_id;

ALTER TABLE goal_chat.goal_chat
    ALTER COLUMN goal_discussion_id SET NOT NULL,
    ADD CONSTRAINT uq_goal_chat_one_goal_discussion UNIQUE (tenant_id, goal_discussion_id),
    ADD CONSTRAINT fk_goal_chat_goal_discussion
        FOREIGN KEY (tenant_id, id, goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED;

-- ---------------------------------------------------------------------
-- S8  删除 live root 行（此时所有对 root 的引用已迁移或改指）
-- ---------------------------------------------------------------------
DELETE FROM goal_chat.subject s
WHERE s.derived_from_subject_id IS NULL
  AND s.legacy_root_subject_id IS NULL;

-- S8-1 Subject 最终约束：恰一 SubjectDiscussion（延迟 FK）+ 直接子级键 + 双指针 FK
ALTER TABLE goal_chat.subject
    ALTER COLUMN subject_discussion_id SET NOT NULL,
    ADD CONSTRAINT uq_subject_one_subject_discussion UNIQUE (tenant_id, subject_discussion_id),
    ADD CONSTRAINT fk_subject_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED,
    ADD CONSTRAINT uq_subject_child_addressable
        UNIQUE (tenant_id, goal_chat_id, derived_from_subject_id, id),
    ADD CONSTRAINT fk_subject_current_direction_direct_child
        FOREIGN KEY (tenant_id, goal_chat_id, id, current_direction_child_subject_id)
        REFERENCES goal_chat.subject (tenant_id, goal_chat_id, derived_from_subject_id, id),
    ADD CONSTRAINT fk_subject_final_conclusion_direct_child
        FOREIGN KEY (tenant_id, goal_chat_id, id, final_conclusion_child_subject_id)
        REFERENCES goal_chat.subject (tenant_id, goal_chat_id, derived_from_subject_id, id);

CREATE UNIQUE INDEX uq_subject_client_request
    ON goal_chat.subject (tenant_id, goal_chat_id, client_request_id)
    WHERE client_request_id IS NOT NULL;
CREATE INDEX idx_subject_pointer_current
    ON goal_chat.subject (tenant_id, goal_chat_id, current_direction_child_subject_id)
    WHERE current_direction_child_subject_id IS NOT NULL;
CREATE INDEX idx_subject_pointer_final
    ON goal_chat.subject (tenant_id, goal_chat_id, final_conclusion_child_subject_id)
    WHERE final_conclusion_child_subject_id IS NOT NULL;

-- ---------------------------------------------------------------------
-- S9  统一时间线序号守卫触发器（必须在历史回填完成后创建）
--     前置：全部历史 timeline entry 已插入、next_sequence 已回填
--     结果：任何新 entry 的 sequence 不得超过所属 Discussion 的 next_sequence
-- ---------------------------------------------------------------------
CREATE FUNCTION goal_chat.enforce_timeline_entry_sequence_guard() RETURNS trigger AS $$
DECLARE
    v_next bigint;
BEGIN
    IF NEW.discussion_kind = 'goal' THEN
        SELECT next_sequence INTO v_next FROM goal_chat.goal_discussion
         WHERE tenant_id = NEW.tenant_id AND goal_chat_id = NEW.goal_chat_id AND id = NEW.discussion_id;
    ELSIF NEW.discussion_kind = 'subject' THEN
        SELECT next_sequence INTO v_next FROM goal_chat.subject_discussion
         WHERE tenant_id = NEW.tenant_id AND goal_chat_id = NEW.goal_chat_id AND id = NEW.discussion_id;
    ELSE
        RAISE EXCEPTION 'timeline_entry_invalid_discussion_kind';
    END IF;
    IF v_next IS NULL THEN
        RAISE EXCEPTION 'timeline_entry_discussion_not_found';
    END IF;
    IF NEW.sequence > v_next THEN
        RAISE EXCEPTION 'timeline_entry_sequence_exceeds_next_sequence';
    END IF;
    RETURN NEW;
END $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_timeline_entry_sequence_guard
    BEFORE INSERT ON goal_chat.discussion_timeline_entry
    FOR EACH ROW EXECUTE FUNCTION goal_chat.enforce_timeline_entry_sequence_guard();

-- ---------------------------------------------------------------------
-- S10 指针触发器（PM-10 active 目标 / PM-10-B 废除侧无指针）
--     必须在全部迁移 DML（含 S3-7 状态改判）之后创建，避免拦截迁移自身
-- ---------------------------------------------------------------------
CREATE FUNCTION goal_chat.enforce_pointer_target_active() RETURNS trigger AS $$
BEGIN
    IF NEW.current_direction_child_subject_id IS NOT NULL THEN
        IF NOT EXISTS (SELECT 1 FROM goal_chat.subject s
                       WHERE s.tenant_id = NEW.tenant_id AND s.goal_chat_id = NEW.goal_chat_id
                         AND s.id = NEW.current_direction_child_subject_id
                         AND s.status = 'active') THEN
            RAISE EXCEPTION 'goal_chat_pointer_target_not_active';
        END IF;
    END IF;
    IF NEW.final_conclusion_child_subject_id IS NOT NULL THEN
        IF NOT EXISTS (SELECT 1 FROM goal_chat.subject s
                       WHERE s.tenant_id = NEW.tenant_id AND s.goal_chat_id = NEW.goal_chat_id
                         AND s.id = NEW.final_conclusion_child_subject_id
                         AND s.status = 'active') THEN
            RAISE EXCEPTION 'goal_chat_pointer_target_not_active';
        END IF;
    END IF;
    RETURN NEW;
END $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_subject_pointer_target_active
    BEFORE INSERT OR UPDATE OF current_direction_child_subject_id, final_conclusion_child_subject_id
    ON goal_chat.subject FOR EACH ROW EXECUTE FUNCTION goal_chat.enforce_pointer_target_active();

CREATE FUNCTION goal_chat.enforce_no_pointer_on_abolish() RETURNS trigger AS $$
BEGIN
    IF NEW.status = 'abolished' AND OLD.status <> 'abolished' THEN
        IF EXISTS (
            SELECT 1 FROM goal_chat.subject p
            WHERE p.tenant_id = NEW.tenant_id
              AND p.goal_chat_id = NEW.goal_chat_id
              AND (p.current_direction_child_subject_id = NEW.id
                   OR p.final_conclusion_child_subject_id = NEW.id)
        ) THEN
            RAISE EXCEPTION 'goal_chat_abolish_leaves_pointer';
        END IF;
    END IF;
    RETURN NEW;
END $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_subject_abolish_no_pointer
    BEFORE UPDATE OF status ON goal_chat.subject
    FOR EACH ROW EXECUTE FUNCTION goal_chat.enforce_no_pointer_on_abolish();

-- ---------------------------------------------------------------------
-- S11 退役阶段 A 记录函数（台账表/视图/只追加触发器保留作审计），并删除旧主会话表
-- ---------------------------------------------------------------------
DROP FUNCTION goal_chat.record_subject_legacy_triage(uuid, text, text, timestamptz, text, text);
DROP TABLE goal_chat.main_conversation;

-- ---------------------------------------------------------------------
-- S12 事务尾不变量断言（任一失败 RAISE → 整体回滚）
--      前置：S1–S11 完成
--      结果：原子提交前的最终自检；DEFERRABLE FK 在 COMMIT 时再校验一次
-- ---------------------------------------------------------------------
DO $assert$
DECLARE
    snap          record;
    v             bigint;
    v_expected    bigint;
BEGIN
    SELECT * INTO snap FROM _m0085_snapshot;

    -- A1 schema：旧表/旧列/旧索引不存在
    IF to_regclass('goal_chat.main_conversation') IS NOT NULL THEN
        RAISE EXCEPTION 'assert_failed: main_conversation still exists';
    END IF;
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'goal_chat' AND (
            (table_name = 'message'  AND column_name IN ('conversation_id','subject_id'))
         OR (table_name = 'execution' AND column_name IN ('conversation_id','source_subject_id'))
         OR (table_name = 'output'    AND column_name = 'source_subject_id')
         OR (table_name = 'goal_chat' AND column_name = 'current_subject_id')
         OR (table_name = 'subject'   AND column_name IN ('parent_subject_id','fork_message_id'))
        )
    ) THEN
        RAISE EXCEPTION 'assert_failed: legacy columns remain';
    END IF;
    IF EXISTS (
        SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'goal_chat'
          AND c.relname IN ('uq_subject_single_root','uq_execution_one_active_per_subject',
                            'uq_message_client_submission','idx_message_subject_sequence')
    ) THEN
        RAISE EXCEPTION 'assert_failed: legacy indexes remain';
    END IF;

    -- A2 1:1 恰一：每个 GoalChat 恰一 GoalDiscussion；每个 Subject 恰一 SubjectDiscussion
    SELECT count(*) INTO v FROM goal_chat.goal_discussion;
    IF v <> snap.conversations_old THEN
        RAISE EXCEPTION 'assert_failed: goal_discussion count % <> %', v, snap.conversations_old;
    END IF;
    SELECT count(*) INTO v FROM goal_chat.goal_chat WHERE goal_discussion_id IS NULL;
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: goal_chat missing goal_discussion_id'; END IF;
    SELECT count(*) INTO v FROM goal_chat.subject;
    IF v <> snap.nonroot_subjects_old THEN
        RAISE EXCEPTION 'assert_failed: subject count % <> nonroot %', v, snap.nonroot_subjects_old;
    END IF;
    SELECT count(*) INTO v FROM goal_chat.subject_discussion;
    IF v <> snap.nonroot_subjects_old THEN
        RAISE EXCEPTION 'assert_failed: subject_discussion count % <> %', v, snap.nonroot_subjects_old;
    END IF;
    SELECT count(*) INTO v
    FROM goal_chat.subject s
    LEFT JOIN goal_chat.subject_discussion sd ON sd.subject_id = s.id
    WHERE sd.id IS NULL OR s.subject_discussion_id IS DISTINCT FROM sd.id;
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: subject<->subject_discussion 1:1 broken'; END IF;

    -- A3 Root 清零 / 归档完整 / 无孤儿
    SELECT count(*) INTO v FROM goal_chat.subject_legacy_root;
    IF v <> snap.roots_old THEN
        RAISE EXCEPTION 'assert_failed: legacy root count % <> %', v, snap.roots_old;
    END IF;
    SELECT count(*) INTO v FROM goal_chat.subject
    WHERE derived_from_subject_id IS NULL AND legacy_root_subject_id IS NULL;
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: live root remains'; END IF;
    SELECT count(*) INTO v FROM goal_chat.subject_legacy_root
    WHERE status_old = 'inactive' AND triage_outcome IS NULL;
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: inactive legacy root without triage outcome'; END IF;
    SELECT count(*) INTO v FROM goal_chat.subject_domain_object_activation_legacy_root;
    IF v <> snap.root_activations_old THEN
        RAISE EXCEPTION 'assert_failed: legacy activation count % <> %', v, snap.root_activations_old;
    END IF;
    SELECT count(*) INTO v FROM goal_chat.cognition_refresh_legacy_root;
    IF v <> snap.root_refreshes_old THEN
        RAISE EXCEPTION 'assert_failed: legacy refresh count % <> %', v, snap.root_refreshes_old;
    END IF;
    -- 无指向已归档 root 的活行（activation/refresh 的 FK 已保证 subject 在 live 表；此处反向确认 root 不在 live 表）
    SELECT count(*) INTO v
    FROM goal_chat.subject_legacy_root r
    JOIN goal_chat.subject s ON s.id = r.id;
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: archived root still live'; END IF;

    -- A4 Message / timeline entry 1:1 完整
    SELECT count(*) INTO v FROM goal_chat.message;
    IF v <> snap.messages_old THEN RAISE EXCEPTION 'assert_failed: message count'; END IF;
    SELECT count(*) INTO v FROM goal_chat.discussion_timeline_entry;
    IF v <> snap.messages_old THEN RAISE EXCEPTION 'assert_failed: timeline entry count'; END IF;
    SELECT count(*) INTO v
    FROM goal_chat.message m
    LEFT JOIN goal_chat.discussion_timeline_entry e ON e.id = m.timeline_entry_id
    WHERE e.id IS NULL OR e.entry_kind <> 'message' OR e.message_id IS DISTINCT FROM m.id
       OR e.discussion_kind IS DISTINCT FROM m.timeline_discussion_kind
       OR e.discussion_id IS DISTINCT FROM m.timeline_discussion_id
       OR e.sequence <> m.sequence;
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: message<->entry 1:1 broken (%)', v; END IF;

    -- A5 统一序号：每 Discussion 内 1..n 连续、无重复；next_sequence = max(sequence)
    SELECT count(*) INTO v FROM (
        SELECT e.discussion_kind, e.discussion_id
        FROM goal_chat.discussion_timeline_entry e
        GROUP BY e.discussion_kind, e.discussion_id
        HAVING min(e.sequence) <> 1
            OR max(e.sequence) <> count(*)
            OR count(DISTINCT e.sequence) <> count(*)
    ) bad;
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: timeline sequence not gapless (%)', v; END IF;
    SELECT count(*) INTO v FROM goal_chat.goal_discussion d
    WHERE d.next_sequence <> COALESCE((
        SELECT max(e.sequence) FROM goal_chat.discussion_timeline_entry e
        WHERE e.tenant_id = d.tenant_id AND e.discussion_kind = 'goal' AND e.discussion_id = d.id), 0);
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: goal_discussion next_sequence mismatch'; END IF;
    SELECT count(*) INTO v FROM goal_chat.subject_discussion d
    WHERE d.next_sequence <> COALESCE((
        SELECT max(e.sequence) FROM goal_chat.discussion_timeline_entry e
        WHERE e.tenant_id = d.tenant_id AND e.discussion_kind = 'subject' AND e.discussion_id = d.id), 0);
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: subject_discussion next_sequence mismatch'; END IF;

    -- A6 Execution / Output：计数、源锚一致、output owner 不变
    SELECT count(*) INTO v FROM goal_chat.execution;
    IF v <> snap.executions_old THEN RAISE EXCEPTION 'assert_failed: execution count'; END IF;
    SELECT count(*) INTO v
    FROM goal_chat.execution e
    LEFT JOIN goal_chat.message m
      ON m.tenant_id = e.tenant_id AND m.goal_chat_id = e.goal_chat_id AND m.id = e.source_message_id
    WHERE m.id IS NULL
       OR e.source_discussion_kind IS DISTINCT FROM m.timeline_discussion_kind
       OR e.source_discussion_id IS DISTINCT FROM m.timeline_discussion_id;
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: execution source anchor mismatch'; END IF;
    SELECT count(*) INTO v FROM goal_chat.output;
    IF v <> snap.outputs_old THEN RAISE EXCEPTION 'assert_failed: output count'; END IF;
    IF (SELECT md5(COALESCE(string_agg(tenant_id::text||':'||goal_chat_id::text||':'||id::text, ',' ORDER BY id), ''))
          FROM goal_chat.output) IS DISTINCT FROM snap.output_owner_sig_old THEN
        RAISE EXCEPTION 'assert_failed: output owner changed';
    END IF;

    -- A7 状态分布：无 inactive；abolished/legacy_inactive 只来自 Owner 分诊台账；abolished_at 不伪造
    SELECT count(*) INTO v FROM goal_chat.subject WHERE status = 'inactive';
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: inactive remains'; END IF;
    SELECT count(*) INTO v FROM goal_chat.subject WHERE status = 'abolished';
    IF v <> snap.triaged_abolished_nonroot THEN
        RAISE EXCEPTION 'assert_failed: abolished count % <> triaged %', v, snap.triaged_abolished_nonroot;
    END IF;
    SELECT count(*) INTO v FROM goal_chat.subject WHERE status = 'legacy_inactive';
    IF v <> snap.triaged_legacy_nonroot THEN
        RAISE EXCEPTION 'assert_failed: legacy_inactive count % <> triaged %', v, snap.triaged_legacy_nonroot;
    END IF;
    SELECT count(*) INTO v
    FROM goal_chat.subject s
    JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
    WHERE (s.status = 'abolished' AND (t.outcome <> 'abolished' OR s.abolished_at IS DISTINCT FROM t.decided_at))
       OR (s.status = 'legacy_inactive' AND (t.outcome <> 'legacy_inactive' OR s.abolished_at IS NOT NULL));
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: triage mapping/abolished_at mismatch (%)', v; END IF;
    SELECT count(*) INTO v
    FROM goal_chat.subject s
    WHERE s.status = 'abolished'
      AND NOT EXISTS (
          SELECT 1 FROM goal_chat.subject_legacy_triage_effective t
          WHERE t.subject_id = s.id AND t.outcome = 'abolished' AND t.decided_at = s.abolished_at);
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: abolished without triage provenance'; END IF;
    -- legacy_inactive / abolished 的 SubjectDiscussion 必须为 archived（只读），legacy_inactive 的 archived_at = 决定时间
    SELECT count(*) INTO v
    FROM goal_chat.subject s
    JOIN goal_chat.subject_discussion sd ON sd.subject_id = s.id
    WHERE s.status IN ('abolished','legacy_inactive')
      AND (sd.status <> 'archived' OR sd.archived_at IS NULL);
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: non-active subject has writable discussion'; END IF;

    -- A8 双指针全部 NULL（U-1：不伪造初值）
    SELECT count(*) INTO v FROM goal_chat.subject
    WHERE current_direction_child_subject_id IS NOT NULL
       OR final_conclusion_child_subject_id IS NOT NULL;
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: pointer initial value not null'; END IF;

    -- A9 预期行数自检：非 root 活跃/分诊计数相加 = 新 Subject 总数
    v_expected := snap.nonroot_subjects_old;
    SELECT count(*) INTO v FROM goal_chat.subject;
    IF v <> v_expected THEN RAISE EXCEPTION 'assert_failed: final subject count'; END IF;
END $assert$;
```

---

## 4. 阶段 D：迁移后只读核验 SQL

```sql
-- D-1 结构残留检查（全 0 为通过）
SELECT 'legacy_main_conversation' AS check_item, count(*) AS violations
FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'goal_chat' AND c.relname = 'main_conversation'
UNION ALL
SELECT 'legacy_columns', count(*)
FROM information_schema.columns
WHERE table_schema = 'goal_chat' AND (
    (table_name = 'message' AND column_name IN ('conversation_id','subject_id'))
 OR (table_name = 'execution' AND column_name IN ('conversation_id','source_subject_id'))
 OR (table_name = 'output' AND column_name = 'source_subject_id')
 OR (table_name = 'goal_chat' AND column_name = 'current_subject_id')
 OR (table_name = 'subject' AND column_name IN ('parent_subject_id','fork_message_id')));

-- D-2 Root 清零 & 归档对账
SELECT (SELECT count(*) FROM goal_chat.subject WHERE derived_from_subject_id IS NULL AND legacy_root_subject_id IS NULL) AS live_roots,
       (SELECT count(*) FROM goal_chat.subject_legacy_root) AS archived_roots,
       (SELECT count(*) FROM goal_chat.subject_domain_object_activation_legacy_root) AS archived_root_activations,
       (SELECT count(*) FROM goal_chat.cognition_refresh_legacy_root) AS archived_root_refreshes;

-- D-3 统一时间线序号完整性（应返回 0 行）
SELECT e.discussion_kind, e.discussion_id,
       count(*) AS entry_count, min(e.sequence) AS min_seq, max(e.sequence) AS max_seq,
       count(DISTINCT e.sequence) AS distinct_seq
FROM goal_chat.discussion_timeline_entry e
GROUP BY e.discussion_kind, e.discussion_id
HAVING min(e.sequence) <> 1 OR max(e.sequence) <> count(*) OR count(DISTINCT e.sequence) <> count(*);

-- D-4 跨类型冲突检查（entry 唯一约束已保证；只读抽样复核）
SELECT tenant_id, discussion_kind, discussion_id, sequence, count(*) AS c, array_agg(entry_kind) AS kinds
FROM goal_chat.discussion_timeline_entry
GROUP BY tenant_id, discussion_kind, discussion_id, sequence
HAVING count(*) > 1;

-- D-5 inactive / 分诊结果分布 & abolished_at 来源核对（应返回 0 行异常）
SELECT s.id, s.status, s.abolished_at, t.outcome, t.decided_at
FROM goal_chat.subject s
LEFT JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
WHERE s.status = 'inactive'
   OR (s.status = 'abolished' AND (t.outcome IS DISTINCT FROM 'abolished' OR s.abolished_at IS DISTINCT FROM t.decided_at))
   OR (s.status = 'legacy_inactive' AND (t.outcome IS DISTINCT FROM 'legacy_inactive' OR s.abolished_at IS NOT NULL));

-- D-6 Output owner 与迁移前快照对比（迁移前在同一库执行并把结果留档）
SELECT md5(COALESCE(string_agg(tenant_id::text||':'||goal_chat_id::text||':'||id::text, ',' ORDER BY id), '')) AS output_owner_sig_after
FROM goal_chat.output;
```

---

## 5. 顺序依赖核对表（B1 验收：不存在先使用后创建）

| 对象 | 创建位置 | 首次使用位置 | 核对 |
|---|---|---|---|
| `goal_chat.subject_legacy_triage_batch/triage` + 视图 + 函数 | 迁移 0084 S-A | 0085 S0 G-2 / S2 / S3-5 / S3-7 | 先建后用 ✅ |
| `goal_chat.goal_discussion` | 0085 S1-1 | S2 回填 / S4 entry FK / S5 execution FK / S6 output FK / S7 goal_chat FK | ✅ |
| `goal_chat.subject_discussion` | 0085 S1-2 | S2 回填 / S3-9 subject 回填 / S4 message FK / S5 execution FK / S6 output FK | ✅ |
| `goal_chat.subject_legacy_root` | 0085 S1-3 | S3-3 `fk_subject_legacy_root`（列全 NULL 通过）→ S3-5 写入（先于 S3-10 引用） | ✅ |
| activation/refresh legacy 表 | 0085 S1-4 | S3-6 复制/删除 | ✅ |
| `discussion_timeline_entry` + 唯一索引 | 0085 S1-5 | S4-3 插入（S4-5 之后建序列守卫触发器 S9） | ✅ |
| `context_reference` | 0085 S1-6 | S1-7 反向 FK / 索引（运行期写入）；迁移期无历史行 | ✅ |
| `subject.derived_from_subject_id`（新名） | 0085 S3-1 RENAME | S3-3 CHECK、S3-5 root 判定、S3-10 子行改指、S8 删除判定 | ✅ |
| `subject.legacy_root_subject_id` 列 | 0085 S1-8 ADD COLUMN | S3-3 FK、S3-10 写入 | ✅ |
| `subject.abolished_at` 列 | 0085 S1-8 ADD COLUMN | S3-7 写入、S3-8 形状 CHECK | ✅ |
| `subject.subject_discussion_id` 列 | 0085 S1-8 ADD COLUMN | S3-9 回填、S8-1 NOT NULL/UNIQUE/FK | ✅ |
| `subject` 新状态 CHECK | 0085 S3-8（旧 CHECK 在 S3-4 删除之后） | 之后所有写入 | ✅ |
| `subject_discussion_id` NOT NULL / 恰一 FK | 0085 S8-1（root 在 S8 删除之后） | — | ✅ |
| `message.timeline_discussion_kind/id`、`timeline_entry_id` 列 | 0085 S1-8 | S4-4 回填、S4-6 约束、S5-2/S5-3/S5-6 引用 | ✅ |
| `message.uq_message_sequence` 删除 | 0085 S4-1（重编号 S4-4 之前） | — | ✅ |
| `execution.source_discussion_kind/id` 列 | 0085 S1-8 | S5 回填与约束 | ✅ |
| `execution.uq_execution_reply_binding` 新约束 | 0085 S5-3 | S5-6 message reply FK | ✅ |
| `message.uq_message_source_binding` 新约束 | 0085 S5-2（旧 FK 拆除后） | S5-3 execution source FK | ✅ |
| `output` provenance 列/FK | 0085 S1-8 列 → S6 回填 → S6 约束 | — | ✅ |
| `goal_chat.goal_discussion_id` 列 | 0085 S1-8 | S7 回填 + S7 NOT NULL/UNIQUE/FK | ✅ |
| `goal_chat.current_subject_id` 删除 | 0085 S7（S8 删除 root 之前） | — | ✅ |
| root 行删除 | 0085 S8（message/execution/output/current_subject/activation/refresh/子行引用全部解除之后） | — | ✅ |
| timeline sequence guard 触发器 | 0085 S9（历史 entry 插入 S4-3 之后） | 运行期新写入 | ✅ |
| PM-10 / PM-10-B 触发器 | 0085 S10（状态改判 S3-7 之后） | 运行期写入 | ✅ |
| `main_conversation` DROP | 0085 S11（message/execution 旧 FK 拆除之后） | — | ✅ |
| 事务尾断言 | 0085 S12（全部 DDL/DML 之后） | COMMIT 前 | ✅ |