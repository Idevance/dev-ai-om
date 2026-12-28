> **SUPERSEDED — Owner greenfield correction 2026-12-29:** This two-stage inactive-Subject triage / historical-data migration candidate is no longer an implementation input. The system has no users or historical data. Do not execute or implement the 0087 triage-preparation or 0088 two-stage flow below. The inactive-Subject preparation migration is cancelled; the formal V0.4 greenfield schema migration is reassigned to 0087. This document is retained only as historical design evidence pending replacement by a minimal empty-database migration candidate. G0-TOCTOU-01/02 and the broad migration lock set are withdrawn as current blockers. Ordinary application transaction and concurrency guarantees remain required.
# DEV-TASK-174 — Migration 0087（阶段 A 准备）/ 0088（正式 V0.4 迁移）可执行 SQL 候选

- 日期：2026-12-27；2026-12-29 更新 **修订轮 7：G0-TOCTOU-01/02 候选串行化锁集**。既有修订轮 3/4/6 内容保持；修订轮 7 只调整 0088 S0 G0/G1 锁顺序与静止检查时点，尚未通过真实 PostgreSQL 双会话验证。
- 状态：**DRAFT — 候选；不构成迁移执行授权；本任务未连接任何数据库、未执行任何迁移**。修订轮 7 的锁集是待 PostgreSQL 并发测试证明的候选方案，不代表 G0-TOCTOU 已关闭。
- 权威语义：[BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md](BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md) §4、[REVISION-ROUND-4-REPORT.md](REVISION-ROUND-4-REPORT.md)（修订轮 4）、[REVISION-ROUND-3-REPORT.md](REVISION-ROUND-3-REPORT.md)（修订轮 3）、[DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1：U-5 Option A 映射保留）
- 编号说明：Owner 于 2026-12-29 确认 **`0087_goal_chat_inactive_triage_prep.sql`** 为阶段 A、**`0088_goal_chat_v04_discussion_model.sql`** 为正式 V0.4 迁移。`ai-pm/master` 的 0086 已由 DEV-TASK-181 占用，保持不变。

## 0. 阶段总览、事务边界与角色前置

```text
旧 schema（0076–0083）
  │
  ├─[迁移 0087] 阶段 A：inactive 分诊准备（additive DDL，独立事务提交；旧应用读写完全兼容）
  │                新增 Owner 决策验证结果 / 撤销 / 批次 / 分诊台账表 + 只追加触发器
  │                + 规范化快照摘要函数 + 权限收敛 + 受控 SECURITY DEFINER 函数 + 视图
  │                不修改 goal_chat.subject 的任何列/约束/CHECK
  │
  ├─[runbook]   阶段 B：可信服务核验外部 Owner Decision Record → 建立授权批次 → Owner 逐行分诊
  │                未决/快照不一致/授权撤销记录 → subject_legacy_triage_pending → 0088 G-2 fail-closed
  │
  ├─[迁移 0088] 阶段 C：正式 V0.4 迁移（单一事务 DDL+DML；任一 RAISE/错误整体回滚）
  │                S0 取得完整治理/聚合/运行态锁集并完成 G-1/G-2 → 建表 → 回填 → 改列/删列 → 删根行
  │                → S3-7 事务内二次快照验证 → 约束/统一取号函数/不可变触发器 → 事务尾断言 → COMMIT
  │                回滚后回到「旧 schema + 0087 台账」，分诊结果不丢，可修正后重跑
  │
  └─[runbook]   阶段 D：只读后核验 SQL
```

- 事务边界：0087 与 0088 各由 sqlx `sqlx::migrate!` 默认包在单一事务中执行（不得使用 `-- no-transaction`）；手工演练用 `psql -v ON_ERROR_STOP=1 --single-transaction -f <file>`。0088 内部使用 `CREATE TEMP TABLE ... ON COMMIT DROP`，因此必须处于单一事务。
- 前置运行条件（0088）：应用新版本尚未上线、Worker 停止、无 queued/running execution/refresh/assignment（G-1 自检）；数据库处于 0076–0087 已应用状态。
- **迁移前数据盘点与可恢复备份前置（修订轮 6；DEV-决策-032 D32-1 强制）**：正式迁移前必须对旧 GoalChat/Subject/Discussion/Message/Execution/Output 等相关数据范围完成**盘点并留档**，形成**可恢复备份及恢复验证证据**（备份范围、备份标识/校验和、在隔离环境的恢复演练或恢复验证结果、执行责任人与时间）；未完成盘点、无可恢复备份或恢复验证未通过时不得执行 0088。不得采用「清空重建」替代映射保留。旧 `inactive` Subject 必须逐行取得 Owner 授权分诊：批次关闭不使既有有效分诊失效，授权撤销使相关分诊失效；`legacy_inactive` 保持只读历史保留态，不伪造 `abolished_at`。
- **角色前置（B2/B3 硬前置，目标部署态）**：现行 `apps/pm-api/src/main.rs` 以同一 `DATABASE_URL` 运行 `sqlx::migrate!` 与业务查询，即迁移属主与运行时角色相同（`0066_fixture_team_lockdown.sql` 已明示该部署事实）。在该单角色形态下，数据库**无法**区分「普通应用调用者」与「授权分诊/取号路径」，因此**必须先完成角色分离**才允许启用分诊与正式迁移：
  1. `aipm_migrator`：DDL 属主（执行 0087/0088 及函数属主），不用于应用运行时连接；
  2. `aipm_app`：应用运行时角色，只有业务表常规 DML 与 `append_discussion_timeline_entry` 等受控函数 EXECUTE，**无**分诊台账写入、无 `discussion_timeline_entry` 直接 INSERT/UPDATE/DELETE、无 `next_sequence` 列 UPDATE；
  3. `aipm_triage_verifier`：仅可信 Owner 决策验证服务可持；拥有写入 `subject_triage_owner_decision` / `subject_triage_authorization_revocation` 的受控函数 EXECUTE；
  4. `aipm_triage_authorizer`：仅 Owner 授权分诊会话/服务可持；拥有 `open_triage_batch` / `close_triage_batch` / `record_subject_legacy_triage` 的受控函数 EXECUTE；
  5. `aipm_timeline_fn`（修订轮 4 B3-1 新增）：**专用函数执行角色**（`NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE`），拥有 `append_discussion_timeline_entry`（SECURITY DEFINER）及该函数所需最小表权限（`discussion_timeline_entry` INSERT/SELECT；`goal_discussion`/`subject_discussion` SELECT 与 `UPDATE(next_sequence)`；`goal_chat`/`subject` SELECT 与行锁所需最小列级 UPDATE）。**不得**授予 `aipm_app`/`aipm_triage_verifier`/`aipm_triage_authorizer` 成员资格（不可 `SET ROLE` 到该角色）；仅 `aipm_migrator` 可在部署 bootstrap 中持有成员资格，用于 0088 S9 `ALTER FUNCTION ... OWNER TO aipm_timeline_fn`（迁移角色是受信任 DDL 角色，不用于运行时连接）。运行期写入 Timeline Entry / 递增 `next_sequence` 的能力只能通过 EXECUTE 该统一函数间接取得。
  - 角色是**能力边界**而非第二套用户身份：人类身份始终是 `core.principal(id)`（由 lmms RS256 JWT → `core.principal_identity` 映射 → `is_active_human` DB 核验），授权批次内的 `authorized_by`/`decided_by`/`verified_by` 全部 FK 到 `core.principal(id)`。`SET LOCAL app.owner_principal_id` 仅由可信服务在 JWT 鉴权与 OwnerScope 核验通过后于事务内设置，函数内再次查 `core.principal`（`kind='human' AND is_active`）；GUC 本身不是安全边界，真正的数据库边界是 `REVOKE ... FROM PUBLIC, aipm_app` + 仅授予能力角色 EXECUTE。
  - **信任边界（修订轮 4 明示）**：本设计只防御非特权 SQL 角色（`aipm_app` 及任意未获授权的普通角色）。`aipm_migrator`（表/函数属主，可 DISABLE TRIGGER、ALTER OWNER、DROP 对象）与数据库超级用户/DBA 属于受信管理员边界；**不声称能够防御拥有超级用户权限的管理员**。测试中需要属主/DBA 权限构造负向用例时，必须明确标注为「管理员/属主信任边界测试」，不得伪装为普通角色测试。
  - 以下 DDL 中的 `CREATE ROLE` / `GRANT` / `REVOKE` 为**目标态规格**；因现有部署未建这些角色，实现任务需按 `infrastructure/` 的部署角色创建流程先建角色再启用 0087（本任务不执行也不假设其已存在）。部署 bootstrap 约束：5 个角色全部存在；`aipm_timeline_fn` 为 `NOLOGIN` 非特权角色；`aipm_app`/两个分诊角色**不得**为 `aipm_timeline_fn` 成员或超级用户（0087 §1.0 运行时校验，违反即 fail-closed）。
- 失败回滚范围：0088 内全部 DDL/DML（含新表、回填、DROP 列、DROP main_conversation）随事务回滚，无任何半迁移态；0087 台账与 Owner 分诊记录（已提交）保留。恢复方式=修正阻断原因（如补分诊）后重跑 0088；不需要 journal/前滚。0087 自身失败则整体回滚，重跑即可（脚本为幂等形态）。
- **本任务未执行以下任何 SQL**；验证分级见 [REVISION-ROUND-3-REPORT.md](REVISION-ROUND-3-REPORT.md)。

---

## 1. 阶段 A：`migrations/0087_goal_chat_inactive_triage_prep.sql`

### 1.1 旧 CHECK 的处理决定（安全方式）

**不调整旧 `goal_chat.subject.chk_subject_status`（保持 `status IN ('active','inactive')`）**，也不向 `goal_chat.subject` 添加任何列或触发器。理由：

1. 阶段 A 提交后、正式迁移前，旧应用仍在读取 `subject.status`（旧代码只理解 `active`/`inactive`，见 `crates/pm-application/src/goal_chat/mod.rs` 的 `subject_inactive` 守卫）。若把 `abolished`/`legacy_inactive` 提前写进 `subject.status`，必须放宽旧 CHECK，旧应用读到未知值即语义破损——这是不安全调整。
2. 分诊结果与授权证据属于「迁移治理数据」而不是 V0.4 领域状态；把它放进独立 append-only 台账表（schema 扩展），旧表/旧约束/旧应用读取路径零变化。
3. 正式迁移 0088 在**同一事务**内：先删旧 CHECK → 按台账把 `inactive` 映射为新状态（`abolished`+`abolished_at=台账 decided_at`，或 `legacy_inactive`+`abolished_at IS NULL`）→ 再建立新 CHECK(`active`,`abolished`,`legacy_inactive`)。因此旧 CHECK 只在新值写入前被删除、新值写入后由新 CHECK 接管，不存在窗口期。
4. 分诊期间**不**在旧表上新增「冻结写入」触发器（会破坏准备期旧应用/Worker 正常写入）；改为在 0088 的 S0 以 `FOR UPDATE` 锁定全部待迁移 `subject` 行并做完整快照二次验证 + G-1 静止前置 + 迁移窗口应用写冻结（部署前置）。分诊后若旧行发生任何快照字段变化，G-2 直接 fail-closed 并要求重新分诊。

### 1.2 DDL（完整可执行；幂等形态）

```sql
-- 0087_goal_chat_inactive_triage_prep.sql — Stage A (additive only; old app compatible)
-- 不改 goal_chat.subject / goal_chat.message / ... 任何既有表。

-- 部署 bootstrap（由 DBA 在 0087 之前执行，不在 migrations 内）：
--   CREATE ROLE aipm_migrator LOGIN; CREATE ROLE aipm_app LOGIN;
--   CREATE ROLE aipm_triage_verifier LOGIN; CREATE ROLE aipm_triage_authorizer LOGIN;
--   CREATE ROLE aipm_timeline_fn NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE;
--   GRANT aipm_timeline_fn TO aipm_migrator;  -- 仅用于 0088 S9 ALTER FUNCTION ... OWNER TO；禁止授予 aipm_app/分诊角色

-- 0) 角色前置校验（能力角色而非第二套用户身份；缺失或违反能力隔离即 fail-closed）
DO $roles$
DECLARE
    v_missing text;
BEGIN
    SELECT string_agg(r.rolname, ',')
      INTO v_missing
      FROM (VALUES ('aipm_migrator'), ('aipm_app'),
                   ('aipm_triage_verifier'), ('aipm_triage_authorizer'),
                   ('aipm_timeline_fn')) AS r(rolname)
      LEFT JOIN pg_roles pr ON pr.rolname = r.rolname
     WHERE pr.rolname IS NULL;
    IF v_missing IS NOT NULL THEN
        RAISE EXCEPTION 'migration_0087_role_precondition_failed: required DB capability roles missing: %', v_missing;
    END IF;
    -- aipm_timeline_fn 必须为不可登录、非特权的专用函数执行角色
    IF EXISTS (SELECT 1 FROM pg_roles
                WHERE rolname = 'aipm_timeline_fn'
                  AND (rolcanlogin OR rolsuper OR rolcreatedb OR rolcreaterole OR rolbypassrls)) THEN
        RAISE EXCEPTION 'migration_0087_role_precondition_failed: aipm_timeline_fn must be NOLOGIN non-privileged role';
    END IF;
    -- 应用/分诊角色不得是 aipm_timeline_fn 的成员（不能 SET ROLE 冒充函数执行能力）
    IF EXISTS (
        SELECT 1
          FROM pg_auth_members m
          JOIN pg_roles granted ON granted.oid = m.roleid
          JOIN pg_roles member  ON member.oid  = m.member
         WHERE granted.rolname = 'aipm_timeline_fn'
           AND member.rolname IN ('aipm_app', 'aipm_triage_verifier', 'aipm_triage_authorizer')) THEN
        RAISE EXCEPTION 'migration_0087_role_precondition_failed: app/triage roles must not be members of aipm_timeline_fn';
    END IF;
    -- 运行时/分诊角色不得为超级用户或 BYPASSRLS（管理员信任边界另行声明）
    IF EXISTS (SELECT 1 FROM pg_roles
                WHERE rolname IN ('aipm_app', 'aipm_triage_verifier', 'aipm_triage_authorizer')
                  AND (rolsuper OR rolbypassrls)) THEN
        RAISE EXCEPTION 'migration_0087_role_precondition_failed: runtime/triage roles must not be superuser/BYPASSRLS';
    END IF;
END $roles$;

-- 1) 外部 Owner Decision Record 的可信验证结果（append-only；数据库不读外部文件，
--    由可信验证服务核验 dev-ai-om 受控仓的 commit SHA + 文件 SHA-256 后持久化结果）
CREATE TABLE IF NOT EXISTS goal_chat.subject_triage_owner_decision (
    decision_id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id                uuid NOT NULL REFERENCES core.tenant(id),
    purpose                  text NOT NULL,
    target_migration         text NOT NULL,
    external_artifact_uri    text NOT NULL,
    external_git_commit_sha  text NOT NULL,
    external_artifact_sha256 text NOT NULL,
    owner_principal_id       uuid NOT NULL REFERENCES core.principal(id),
    verified_by              uuid NOT NULL REFERENCES core.principal(id),
    verified_at              timestamptz NOT NULL DEFAULT now(),
    decision_summary         text NOT NULL,
    CONSTRAINT chk_triage_decision_purpose CHECK (purpose = 'v04_inactive_triage'),
    CONSTRAINT chk_triage_decision_target CHECK (target_migration = '0088_goal_chat_v04_discussion_model'),
    CONSTRAINT chk_triage_decision_git_sha CHECK (external_git_commit_sha ~ '^[0-9a-f]{40}$'),
    CONSTRAINT chk_triage_decision_file_sha CHECK (external_artifact_sha256 ~ '^[0-9a-f]{64}$'),
    CONSTRAINT chk_triage_decision_nonempty CHECK (
        length(btrim(external_artifact_uri)) > 0 AND length(btrim(decision_summary)) > 0),
    CONSTRAINT uq_triage_decision_artifact
        UNIQUE (tenant_id, external_git_commit_sha, external_artifact_sha256, purpose)
);

-- 2) 授权撤销（append-only；撤销后既有批次与分诊行不可继续写入且 G-2 fail-closed）
CREATE TABLE IF NOT EXISTS goal_chat.subject_triage_authorization_revocation (
    decision_id    uuid PRIMARY KEY REFERENCES goal_chat.subject_triage_owner_decision (decision_id),
    tenant_id      uuid NOT NULL REFERENCES core.tenant(id),
    revoked_by     uuid NOT NULL REFERENCES core.principal(id),
    revoked_at     timestamptz NOT NULL DEFAULT now(),
    reason         text NOT NULL,
    CONSTRAINT chk_triage_revocation_reason CHECK (length(btrim(reason)) > 0)
);

-- 3) 决策中显式登记的可分诊受托 principal（append-only；不改变核心身份体系）
CREATE TABLE IF NOT EXISTS goal_chat.subject_triage_decision_delegate (
    decision_id  uuid NOT NULL REFERENCES goal_chat.subject_triage_owner_decision (decision_id),
    principal_id uuid NOT NULL REFERENCES core.principal(id),
    added_by     uuid NOT NULL REFERENCES core.principal(id),
    added_at     timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (decision_id, principal_id)
);

-- 4) 分诊批次授权台账（append-only；authorized_by/authorization_ref 均不可由调用者自由传值）
CREATE TABLE IF NOT EXISTS goal_chat.subject_triage_batch (
    batch_id          text PRIMARY KEY,
    tenant_id         uuid NOT NULL REFERENCES core.tenant(id),
    purpose           text NOT NULL,
    target_migration  text NOT NULL,
    authorized_by     uuid NOT NULL REFERENCES core.principal(id),
    authorized_at     timestamptz NOT NULL,
    authorization_ref uuid NOT NULL
        REFERENCES goal_chat.subject_triage_owner_decision (decision_id),
    created_by        uuid NOT NULL REFERENCES core.principal(id),
    created_at        timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT chk_triage_batch_purpose CHECK (purpose = 'v04_inactive_triage'),
    CONSTRAINT chk_triage_batch_target CHECK (target_migration = '0088_goal_chat_v04_discussion_model'),
    CONSTRAINT chk_triage_batch_nonempty CHECK (length(btrim(batch_id)) > 0)
);

-- 5) 批次关闭事件（append-only；关闭只阻止新增分诊，不删除既有决定）
CREATE TABLE IF NOT EXISTS goal_chat.subject_triage_batch_closure (
    batch_id    text PRIMARY KEY REFERENCES goal_chat.subject_triage_batch (batch_id),
    tenant_id   uuid NOT NULL REFERENCES core.tenant(id),
    closed_by   uuid NOT NULL REFERENCES core.principal(id),
    closed_at   timestamptz NOT NULL DEFAULT now(),
    reason      text NOT NULL,
    CONSTRAINT chk_triage_batch_closure_reason CHECK (length(btrim(reason)) > 0)
);

-- 6) 分诊台账（append-only；每次改判追加新 decision_revision；
--    完整固化旧 subject 行快照与规范化内容摘要；decided_by 绑定真实 core.principal）
CREATE TABLE IF NOT EXISTS goal_chat.subject_legacy_triage (
    id                                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    subject_id                        uuid NOT NULL,
    decision_revision                 integer NOT NULL,
    tenant_id                         uuid NOT NULL,
    goal_chat_id                      uuid NOT NULL,
    is_root                           boolean NOT NULL,
    original_status                   text NOT NULL,
    original_created_at               timestamptz NOT NULL,
    original_updated_at               timestamptz NOT NULL,
    original_title                    text,
    original_description              text,
    original_parent_subject_id        uuid,
    original_fork_message_id          uuid,
    original_cognition_digest         jsonb,
    original_cognition_digest_version bigint NOT NULL,
    snapshot_digest                   text NOT NULL,
    outcome                           text NOT NULL,
    decided_by                        uuid NOT NULL REFERENCES core.principal(id),
    decided_at                        timestamptz NOT NULL,
    rationale                         text NOT NULL,
    migration_batch                   text NOT NULL
        REFERENCES goal_chat.subject_triage_batch (batch_id),
    recorded_by                       uuid NOT NULL REFERENCES core.principal(id),
    recorded_at                       timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_subject_legacy_triage_revision UNIQUE (subject_id, decision_revision),
    CONSTRAINT chk_subject_legacy_triage_revision CHECK (decision_revision >= 1),
    CONSTRAINT chk_subject_legacy_triage_original_status CHECK (original_status = 'inactive'),
    CONSTRAINT chk_subject_legacy_triage_outcome CHECK (outcome IN ('abolished', 'legacy_inactive')),
    CONSTRAINT chk_subject_legacy_triage_rationale CHECK (length(btrim(rationale)) > 0),
    CONSTRAINT chk_subject_legacy_triage_digest CHECK (snapshot_digest ~ '^[0-9a-f]{64}$'),
    CONSTRAINT chk_subject_legacy_triage_digest_version CHECK (original_cognition_digest_version >= 0),
    CONSTRAINT chk_subject_legacy_triage_root_shape CHECK (
        is_root = (original_parent_subject_id IS NULL AND original_fork_message_id IS NULL))
);
CREATE INDEX IF NOT EXISTS idx_subject_legacy_triage_subject
    ON goal_chat.subject_legacy_triage (subject_id, decision_revision DESC);

-- 7) 只追加保护（所有授权/分诊/撤销/关闭表禁止 UPDATE / DELETE / TRUNCATE）
CREATE OR REPLACE FUNCTION goal_chat.block_legacy_triage_mutation() RETURNS trigger AS $$
BEGIN
    RAISE EXCEPTION 'subject_legacy_triage_append_only';
END $$ LANGUAGE plpgsql SECURITY INVOKER SET search_path = goal_chat, core, pg_temp;

DO $trigs$
DECLARE tbl text;
BEGIN
    FOREACH tbl IN ARRAY ARRAY[
        'subject_triage_owner_decision', 'subject_triage_authorization_revocation',
        'subject_triage_decision_delegate', 'subject_triage_batch',
        'subject_triage_batch_closure', 'subject_legacy_triage']
    LOOP
        EXECUTE format('DROP TRIGGER IF EXISTS trg_%I_no_update_delete ON goal_chat.%I', tbl, tbl);
        EXECUTE format($t$CREATE TRIGGER trg_%I_no_update_delete
            BEFORE UPDATE OR DELETE ON goal_chat.%I
            FOR EACH ROW EXECUTE FUNCTION goal_chat.block_legacy_triage_mutation()$t$, tbl, tbl);
        EXECUTE format('DROP TRIGGER IF EXISTS trg_%I_no_truncate ON goal_chat.%I', tbl, tbl);
        EXECUTE format($t$CREATE TRIGGER trg_%I_no_truncate
            BEFORE TRUNCATE ON goal_chat.%I
            FOR EACH STATEMENT EXECUTE FUNCTION goal_chat.block_legacy_triage_mutation()$t$, tbl, tbl);
    END LOOP;
END $trigs$;

-- 8) 规范化快照与摘要（纯读旧 subject 行，不依赖 updated_at；sha256 为 PostgreSQL 内置函数）
CREATE OR REPLACE FUNCTION goal_chat.subject_triage_snapshot(s goal_chat.subject)
RETURNS jsonb
LANGUAGE sql IMMUTABLE SET search_path = goal_chat, core, pg_temp AS $$
    SELECT jsonb_build_object(
        'id', s.id,
        'tenant_id', s.tenant_id,
        'goal_chat_id', s.goal_chat_id,
        'is_root', (s.parent_subject_id IS NULL AND s.fork_message_id IS NULL),
        'status', s.status,
        'parent_subject_id', s.parent_subject_id,
        'fork_message_id', s.fork_message_id,
        'title', s.title,
        'description', s.description,
        'created_at', to_char(s.created_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
        'updated_at', to_char(s.updated_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
        'cognition_digest', s.cognition_digest,
        'cognition_digest_version', s.cognition_digest_version);
$$;

CREATE OR REPLACE FUNCTION goal_chat.subject_triage_snapshot_digest(s goal_chat.subject)
RETURNS text
LANGUAGE sql IMMUTABLE SET search_path = goal_chat, core, pg_temp AS $$
    SELECT encode(sha256(convert_to(goal_chat.subject_triage_snapshot(s)::text, 'UTF8')), 'hex');
$$;

-- 逐字段精确比较 + 摘要复核（杜绝仅比较 updated_at 的漏检）
CREATE OR REPLACE FUNCTION goal_chat.subject_triage_snapshot_matches(
    s goal_chat.subject, t goal_chat.subject_legacy_triage)
RETURNS boolean
LANGUAGE sql STABLE SET search_path = goal_chat, core, pg_temp AS $$
    SELECT s.id = t.subject_id
       AND s.tenant_id = t.tenant_id
       AND s.goal_chat_id = t.goal_chat_id
       AND s.status = t.original_status
       AND (s.parent_subject_id IS NULL AND s.fork_message_id IS NULL) = t.is_root
       AND s.parent_subject_id IS NOT DISTINCT FROM t.original_parent_subject_id
       AND s.fork_message_id IS NOT DISTINCT FROM t.original_fork_message_id
       AND s.title IS NOT DISTINCT FROM t.original_title
       AND s.description IS NOT DISTINCT FROM t.original_description
       AND s.created_at = t.original_created_at
       AND s.updated_at = t.original_updated_at
       AND s.cognition_digest IS NOT DISTINCT FROM t.original_cognition_digest
       AND s.cognition_digest_version = t.original_cognition_digest_version
       AND goal_chat.subject_triage_snapshot_digest(s) = t.snapshot_digest;
$$;

-- 迁移后复核用：status 已由 inactive 改判，按原 status='inactive' 还原快照摘要并逐字段复核
CREATE OR REPLACE FUNCTION goal_chat.subject_triage_snapshot_matches_poststatus(
    s goal_chat.subject, t goal_chat.subject_legacy_triage)
RETURNS boolean
LANGUAGE sql STABLE SET search_path = goal_chat, core, pg_temp AS $$
    SELECT s.id = t.subject_id
       AND s.tenant_id = t.tenant_id
       AND s.goal_chat_id = t.goal_chat_id
       AND (s.parent_subject_id IS NULL AND s.fork_message_id IS NULL) = t.is_root
       AND s.parent_subject_id IS NOT DISTINCT FROM t.original_parent_subject_id
       AND s.fork_message_id IS NOT DISTINCT FROM t.original_fork_message_id
       AND s.title IS NOT DISTINCT FROM t.original_title
       AND s.description IS NOT DISTINCT FROM t.original_description
       AND s.created_at = t.original_created_at
       AND s.updated_at = t.original_updated_at
       AND s.cognition_digest IS NOT DISTINCT FROM t.original_cognition_digest
       AND s.cognition_digest_version = t.original_cognition_digest_version
       AND encode(sha256(convert_to(
               jsonb_set(goal_chat.subject_triage_snapshot(s), '{status}', '"inactive"'::jsonb)::text,
               'UTF8')), 'hex') = t.snapshot_digest;
$$;

-- 9) 有效决策 / 有效授权 / 待分诊清单视图
CREATE OR REPLACE VIEW goal_chat.subject_triage_owner_decision_effective AS
SELECT d.*
FROM goal_chat.subject_triage_owner_decision d
WHERE NOT EXISTS (
    SELECT 1 FROM goal_chat.subject_triage_authorization_revocation r
     WHERE r.decision_id = d.decision_id);

CREATE OR REPLACE VIEW goal_chat.subject_legacy_triage_effective AS
SELECT DISTINCT ON (t.subject_id) t.*
FROM goal_chat.subject_legacy_triage t
ORDER BY t.subject_id, t.decision_revision DESC;

CREATE OR REPLACE VIEW goal_chat.subject_legacy_triage_pending AS
SELECT s.id AS subject_id, s.tenant_id, s.goal_chat_id, s.status, s.updated_at,
       CASE
         WHEN t.subject_id IS NULL THEN 'missing_decision'
         WHEN EXISTS (
             SELECT 1 FROM goal_chat.subject_triage_batch b
              JOIN goal_chat.subject_triage_authorization_revocation r
                ON r.decision_id = b.authorization_ref
              WHERE b.batch_id = t.migration_batch AND b.tenant_id = s.tenant_id)
           THEN 'authorization_revoked'
         WHEN NOT goal_chat.subject_triage_snapshot_matches(s, t)
           THEN 'snapshot_changed_retriage_required'
         ELSE 'ready'
       END AS pending_reason,
       ARRAY[
         CASE WHEN s.tenant_id IS DISTINCT FROM t.tenant_id THEN 'tenant_id' END,
         CASE WHEN s.goal_chat_id IS DISTINCT FROM t.goal_chat_id THEN 'goal_chat_id' END,
         CASE WHEN s.status IS DISTINCT FROM t.original_status THEN 'status' END,
         CASE WHEN (s.parent_subject_id IS NULL AND s.fork_message_id IS NULL)
                   IS DISTINCT FROM t.is_root THEN 'is_root' END,
         CASE WHEN s.parent_subject_id IS NOT DISTINCT FROM t.original_parent_subject_id
                THEN NULL ELSE 'parent_subject_id' END,
         CASE WHEN s.fork_message_id IS NOT DISTINCT FROM t.original_fork_message_id
                THEN NULL ELSE 'fork_message_id' END,
         CASE WHEN s.title IS NOT DISTINCT FROM t.original_title THEN NULL ELSE 'title' END,
         CASE WHEN s.description IS NOT DISTINCT FROM t.original_description
                THEN NULL ELSE 'description' END,
         CASE WHEN s.created_at IS DISTINCT FROM t.original_created_at THEN 'created_at' END,
         CASE WHEN s.updated_at IS DISTINCT FROM t.original_updated_at THEN 'updated_at' END,
         CASE WHEN s.cognition_digest IS NOT DISTINCT FROM t.original_cognition_digest
                THEN NULL ELSE 'cognition_digest' END,
         CASE WHEN s.cognition_digest_version IS DISTINCT FROM t.original_cognition_digest_version
                THEN 'cognition_digest_version' END,
         CASE WHEN goal_chat.subject_triage_snapshot_digest(s) = t.snapshot_digest
                THEN NULL ELSE 'snapshot_digest' END
       ] AS changed_fields
FROM goal_chat.subject s
LEFT JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
WHERE s.status = 'inactive';

-- 10) 权限收敛：普通应用角色不可直写台账/授权表或直调受控函数
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON
    goal_chat.subject_triage_owner_decision,
    goal_chat.subject_triage_authorization_revocation,
    goal_chat.subject_triage_decision_delegate,
    goal_chat.subject_triage_batch,
    goal_chat.subject_triage_batch_closure,
    goal_chat.subject_legacy_triage
    FROM PUBLIC, aipm_app;
GRANT SELECT ON
    goal_chat.subject_triage_owner_decision,
    goal_chat.subject_triage_authorization_revocation,
    goal_chat.subject_triage_decision_delegate,
    goal_chat.subject_triage_batch,
    goal_chat.subject_triage_batch_closure,
    goal_chat.subject_legacy_triage
    TO aipm_app, aipm_triage_verifier, aipm_triage_authorizer;

-- 11) 受控写入函数（SECURITY DEFINER，锁 search_path；身份经 core.principal 实核；
--     全部 REVOKE EXECUTE FROM PUBLIC，仅授予对应能力角色；
--     修订轮 5：全部写入入口第一条语句断言事务隔离级别 = READ COMMITTED（§1.11.0），
--     REPEATABLE READ / SERIALIZABLE 在任何业务写入前 fail-closed；SECURITY DEFINER 不改变隔离级别）
CREATE OR REPLACE FUNCTION goal_chat.triage_actor_principal_id()
RETURNS uuid
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = goal_chat, core, pg_temp AS $$
DECLARE
    v_id uuid;
BEGIN
    v_id := nullif(current_setting('app.owner_principal_id', true), '')::uuid;
    IF v_id IS NULL THEN
        RAISE EXCEPTION 'triage_authenticated_principal_required';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM core.principal p
                    WHERE p.id = v_id AND p.kind = 'human' AND p.is_active) THEN
        RAISE EXCEPTION 'triage_actor_not_active_human:%', v_id;
    END IF;
    RETURN v_id;
END $$;

-- 11.0 事务隔离级别断言（修订轮 5 B2-1；所有受控写入入口的第一条执行语句）
--      要求：所有分诊/授权/撤销/批次/关闭写入入口在当前事务实际隔离级别为 READ COMMITTED 时执行。
--      PostgreSQL 语义：current_setting('transaction_isolation') 返回当前事务实际隔离级别：
--        'read committed' | 'repeatable read' | 'serializable'（由事务开始时的隔离级别决定；
--        SECURITY DEFINER 不会改变调用事务的隔离级别；事务开始执行语句后不能可靠切换隔离级别，
--        函数内不得尝试 SET TRANSACTION / set_config('transaction_isolation',...) 静默切换）。
--      为什么必须 READ COMMITTED：B2-1 的「等待行锁后以下一条语句重检撤销/关闭事件」依赖 READ COMMITTED
--        的每条语句取最新已提交快照；REPEATABLE READ / SERIALIZABLE 使用事务级固定快照，
--        等待行锁后重检仍看不到并发事务在等待期间提交的撤销/关闭行，会错误放行分诊。
--      策略：非 READ COMMITTED 一律 fail-closed 拒绝（写入任何业务记录之前），调用方需在事务第一条语句前
--        执行 SET TRANSACTION ISOLATION LEVEL READ COMMITTED（或使用默认 READ COMMITTED 会话）后重试。
--      覆盖入口（全部调用本函数作为第一条执行语句）：record_owner_decision_verification、revoke_owner_decision、
--        open_triage_batch、close_triage_batch、record_subject_legacy_triage。
--      triage_actor_principal_id() 与快照/摘要辅助函数是只读辅助函数（无 DML、无业务写入），不是受控写入入口，
--        且仅被上述受控函数在通过本断言后调用；它们本身不授予任何绕过路径。
CREATE OR REPLACE FUNCTION goal_chat.assert_triage_transaction_isolation(p_entry text)
RETURNS void
LANGUAGE plpgsql SECURITY INVOKER SET search_path = goal_chat, core, pg_temp AS $$
DECLARE
    v_iso text;
BEGIN
    v_iso := current_setting('transaction_isolation');
    IF v_iso IS DISTINCT FROM 'read committed' THEN
        RAISE EXCEPTION 'triage_transaction_isolation_unsupported: entry=%, required=read committed, actual=%',
            p_entry, v_iso;
    END IF;
END $$;

-- 11.1 可信验证服务持久化外部 ODR 验证结果（外部文件真实性由服务验证，DB 只存验证结论）
CREATE OR REPLACE FUNCTION goal_chat.record_owner_decision_verification(
    p_decision_id              uuid,
    p_tenant_id                uuid,
    p_external_artifact_uri    text,
    p_external_git_commit_sha  text,
    p_external_artifact_sha256 text,
    p_owner_principal_id       uuid,
    p_decision_summary         text
) RETURNS goal_chat.subject_triage_owner_decision
LANGUAGE plpgsql SECURITY DEFINER SET search_path = goal_chat, core, pg_temp AS $$
DECLARE
    v_verifier uuid;
    v_row      goal_chat.subject_triage_owner_decision%ROWTYPE;
BEGIN
    PERFORM goal_chat.assert_triage_transaction_isolation('record_owner_decision_verification');
    v_verifier := goal_chat.triage_actor_principal_id();
    IF NOT EXISTS (SELECT 1 FROM core.principal p
                    WHERE p.id = p_owner_principal_id AND p.kind = 'human' AND p.is_active) THEN
        RAISE EXCEPTION 'triage_owner_not_active_human:%', p_owner_principal_id;
    END IF;
    INSERT INTO goal_chat.subject_triage_owner_decision
        (decision_id, tenant_id, purpose, target_migration, external_artifact_uri,
         external_git_commit_sha, external_artifact_sha256, owner_principal_id,
         verified_by, decision_summary)
    VALUES
        (p_decision_id, p_tenant_id, 'v04_inactive_triage',
         '0088_goal_chat_v04_discussion_model', p_external_artifact_uri,
         p_external_git_commit_sha, p_external_artifact_sha256, p_owner_principal_id,
         v_verifier, p_decision_summary)
    RETURNING * INTO v_row;
    RETURN v_row;
END $$;

-- 11.2 授权撤销（append-only；撤销后不可恢复，需重新出具 Owner 决策）
--      B2-1 并发：必须先锁定决策行 FOR UPDATE（与 record_subject_legacy_triage 的 FOR SHARE 互斥）。
--      先取得该行锁的一方决定事务先后：
--        · 撤销先取得锁 → 分诊的 FOR SHARE 等待；撤销提交后分诊取得锁，锁后语句读到撤销行 → 抛错、无台账行；
--        · 分诊先取得锁 → 撤销等待分诊提交；分诊行保留（append-only 不删除），撤销随后生效，
--          已提交分诊行由 0088 G-2 / S3-7 / S12 A10 以「授权已撤销」拒绝。
CREATE OR REPLACE FUNCTION goal_chat.revoke_owner_decision(
    p_decision_id uuid, p_reason text)
RETURNS goal_chat.subject_triage_authorization_revocation
LANGUAGE plpgsql SECURITY DEFINER SET search_path = goal_chat, core, pg_temp AS $$
DECLARE
    v_actor uuid;
    d       goal_chat.subject_triage_owner_decision%ROWTYPE;
    v_row   goal_chat.subject_triage_authorization_revocation%ROWTYPE;
BEGIN
    PERFORM goal_chat.assert_triage_transaction_isolation('revoke_owner_decision');
    v_actor := goal_chat.triage_actor_principal_id();
    -- 决策行锁（唯一串行化点；不再以无锁 effective 视图 SELECT 作为授权判断）
    SELECT * INTO d FROM goal_chat.subject_triage_owner_decision
     WHERE decision_id = p_decision_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'triage_decision_not_found_or_revoked:%', p_decision_id; END IF;
    IF v_actor <> d.owner_principal_id
       AND NOT EXISTS (SELECT 1 FROM goal_chat.subject_triage_decision_delegate dd
                        WHERE dd.decision_id = p_decision_id AND dd.principal_id = v_actor) THEN
        RAISE EXCEPTION 'triage_revoke_forbidden';
    END IF;
    IF p_reason IS NULL OR length(btrim(p_reason)) = 0 THEN
        RAISE EXCEPTION 'triage_revoke_reason_required';
    END IF;
    -- 取得锁后的新语句快照可见所有先前已提交的撤销（含等待锁期间提交的并发撤销）
    IF EXISTS (SELECT 1 FROM goal_chat.subject_triage_authorization_revocation r
                WHERE r.decision_id = p_decision_id) THEN
        RAISE EXCEPTION 'triage_decision_already_revoked:%', p_decision_id;
    END IF;
    INSERT INTO goal_chat.subject_triage_authorization_revocation
        (decision_id, tenant_id, revoked_by, reason)
    VALUES (p_decision_id, d.tenant_id, v_actor, p_reason)
    RETURNING * INTO v_row;
    RETURN v_row;
END $$;

-- 11.3 建立批次：tenant/purpose/target/authorized_by/authorization_ref 全部从有效 Owner 决策派生
--      B2-1 并发：对决策行取 FOR SHARE（与撤销 FOR UPDATE 互斥）；取得锁后再检查撤销行，
--      避免「撤销并发提交的同时开出新批次」。
CREATE OR REPLACE FUNCTION goal_chat.open_triage_batch(
    p_batch_id text, p_decision_id uuid)
RETURNS goal_chat.subject_triage_batch
LANGUAGE plpgsql SECURITY DEFINER SET search_path = goal_chat, core, pg_temp AS $$
DECLARE
    v_actor uuid;
    d       goal_chat.subject_triage_owner_decision%ROWTYPE;
    v_row   goal_chat.subject_triage_batch%ROWTYPE;
BEGIN
    PERFORM goal_chat.assert_triage_transaction_isolation('open_triage_batch');
    v_actor := goal_chat.triage_actor_principal_id();
    SELECT * INTO d FROM goal_chat.subject_triage_owner_decision
     WHERE decision_id = p_decision_id FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'triage_decision_not_found_or_revoked:%', p_decision_id; END IF;
    IF EXISTS (SELECT 1 FROM goal_chat.subject_triage_authorization_revocation r
                WHERE r.decision_id = p_decision_id) THEN
        RAISE EXCEPTION 'triage_authorization_revoked:%', p_decision_id;
    END IF;
    IF v_actor <> d.owner_principal_id
       AND NOT EXISTS (SELECT 1 FROM goal_chat.subject_triage_decision_delegate dd
                        WHERE dd.decision_id = p_decision_id AND dd.principal_id = v_actor) THEN
        RAISE EXCEPTION 'triage_batch_open_forbidden';
    END IF;
    IF p_batch_id IS NULL OR length(btrim(p_batch_id)) = 0 THEN
        RAISE EXCEPTION 'triage_batch_id_required';
    END IF;
    IF EXISTS (SELECT 1 FROM goal_chat.subject_triage_batch b WHERE b.batch_id = p_batch_id) THEN
        RAISE EXCEPTION 'triage_batch_exists:%', p_batch_id;
    END IF;
    INSERT INTO goal_chat.subject_triage_batch
        (batch_id, tenant_id, purpose, target_migration, authorized_by,
         authorized_at, authorization_ref, created_by)
    VALUES
        (p_batch_id, d.tenant_id, d.purpose, d.target_migration, d.owner_principal_id,
         now(), d.decision_id, v_actor)
    RETURNING * INTO v_row;
    RETURN v_row;
END $$;

-- 11.4 关闭批次：只阻止后续新增分诊，既有决定继续有效（除非其授权被撤销）
--      B2-1 并发：必须先锁定批次行 FOR UPDATE（与分诊的 FOR SHARE 互斥）。
--        · 分诊先持有批次行 SHARE → 关闭等待其提交；分诊行有效，关闭随后阻止新分诊；
--        · 关闭先持有批次行 UPDATE → 分诊等待其提交；分诊取得锁后读到关闭事件 → 抛 triage_batch_closed、无台账行。
CREATE OR REPLACE FUNCTION goal_chat.close_triage_batch(
    p_batch_id text, p_reason text)
RETURNS goal_chat.subject_triage_batch_closure
LANGUAGE plpgsql SECURITY DEFINER SET search_path = goal_chat, core, pg_temp AS $$
DECLARE
    v_actor uuid;
    b       goal_chat.subject_triage_batch%ROWTYPE;
    v_row   goal_chat.subject_triage_batch_closure%ROWTYPE;
BEGIN
    PERFORM goal_chat.assert_triage_transaction_isolation('close_triage_batch');
    v_actor := goal_chat.triage_actor_principal_id();
    SELECT * INTO b FROM goal_chat.subject_triage_batch
     WHERE batch_id = p_batch_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'triage_batch_not_found:%', p_batch_id; END IF;
    IF v_actor <> b.authorized_by
       AND NOT EXISTS (SELECT 1 FROM goal_chat.subject_triage_decision_delegate dd
                        WHERE dd.decision_id = b.authorization_ref AND dd.principal_id = v_actor) THEN
        RAISE EXCEPTION 'triage_batch_close_forbidden';
    END IF;
    IF p_reason IS NULL OR length(btrim(p_reason)) = 0 THEN
        RAISE EXCEPTION 'triage_batch_close_reason_required';
    END IF;
    IF EXISTS (SELECT 1 FROM goal_chat.subject_triage_batch_closure c
                WHERE c.batch_id = p_batch_id) THEN
        RAISE EXCEPTION 'triage_batch_already_closed:%', p_batch_id;
    END IF;
    INSERT INTO goal_chat.subject_triage_batch_closure (batch_id, tenant_id, closed_by, reason)
    VALUES (p_batch_id, b.tenant_id, v_actor, p_reason)
    RETURNING * INTO v_row;
    RETURN v_row;
END $$;

-- 11.5 逐行分诊（B2-1 并发串行化 + B2-2 Subject 归属二次验证）
--      不接受 p_decided_by 参数；decided_by 从可信会话身份派生并实核；
--      授权锁序：subject_triage_batch FOR SHARE → subject_triage_owner_decision FOR SHARE
--        （与 close_triage_batch 的 batch FOR UPDATE、revoke_owner_decision 的 decision FOR UPDATE 互斥；
--         多个分诊事务可同时持有 SHARE，同一 Subject 由 Subject 行锁串行化）；
--      域锁序仍遵守 PM-14：goal_chat 首锁 → subject 行锁；
--      初次读取 Subject 仅用于确定候选 GoalChat 锁定对象；锁定后二次比较 id/tenant_id/goal_chat_id，
--      且再次验证 Subject tenant = batch tenant、决策 tenant/purpose/target_migration；
--      任何不一致 fail-closed，调用方必须 ROLLBACK 并在新事务中重新开始重试（不得在同一事务内继续）。
--      完整快照由 DB 从已锁定（FOR UPDATE）的 subject 行生成；同一决定幂等，改判追加 revision。
CREATE OR REPLACE FUNCTION goal_chat.record_subject_legacy_triage(
    p_subject_id      uuid,
    p_outcome         text,
    p_decided_at      timestamptz,
    p_rationale       text,
    p_migration_batch text
) RETURNS goal_chat.subject_legacy_triage
LANGUAGE plpgsql SECURITY DEFINER SET search_path = goal_chat, core, pg_temp AS $$
DECLARE
    v_actor          uuid;
    b                goal_chat.subject_triage_batch%ROWTYPE;
    d                goal_chat.subject_triage_owner_decision%ROWTYPE;
    v_cand_id        uuid;
    v_cand_tenant_id uuid;
    v_cand_goal_chat uuid;
    gc               goal_chat.goal_chat%ROWTYPE;
    s                goal_chat.subject%ROWTYPE;
    v_last           goal_chat.subject_legacy_triage%ROWTYPE;
    v_digest         text;
    v_next           integer;
    v_row            goal_chat.subject_legacy_triage%ROWTYPE;
BEGIN
    PERFORM goal_chat.assert_triage_transaction_isolation('record_subject_legacy_triage');
    v_actor := goal_chat.triage_actor_principal_id();
    -- 1) 治理锁（batch → decision；revoke/close 各自只取其中一个，不持有域锁 → 无环）
    SELECT * INTO b FROM goal_chat.subject_triage_batch
     WHERE batch_id = p_migration_batch FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'triage_batch_not_authorized:%', p_migration_batch; END IF;

    SELECT * INTO d FROM goal_chat.subject_triage_owner_decision
     WHERE decision_id = b.authorization_ref FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'triage_authorization_revoked:%', b.authorization_ref; END IF;

    -- 2) 取得治理锁后重新检查关闭/撤销（新语句快照可见等待锁期间提交的并发事件）
    IF EXISTS (SELECT 1 FROM goal_chat.subject_triage_batch_closure c
                WHERE c.batch_id = b.batch_id) THEN
        RAISE EXCEPTION 'triage_batch_closed:%', p_migration_batch;
    END IF;
    IF EXISTS (SELECT 1 FROM goal_chat.subject_triage_authorization_revocation r
                WHERE r.decision_id = d.decision_id) THEN
        RAISE EXCEPTION 'triage_authorization_revoked:%', d.decision_id;
    END IF;

    -- 3) 授权决策范围验证（tenant / purpose / target_migration）
    IF d.tenant_id <> b.tenant_id THEN
        RAISE EXCEPTION 'triage_authorization_tenant_mismatch: decision=%, batch=%', d.tenant_id, b.tenant_id;
    END IF;
    IF d.purpose <> 'v04_inactive_triage' THEN
        RAISE EXCEPTION 'triage_authorization_purpose_mismatch:%', d.purpose;
    END IF;
    IF d.target_migration <> '0088_goal_chat_v04_discussion_model' THEN
        RAISE EXCEPTION 'triage_authorization_target_mismatch:%', d.target_migration;
    END IF;
    IF v_actor <> d.owner_principal_id
       AND NOT EXISTS (SELECT 1 FROM goal_chat.subject_triage_decision_delegate dd
                        WHERE dd.decision_id = d.decision_id AND dd.principal_id = v_actor) THEN
        RAISE EXCEPTION 'triage_decided_by_not_authorized:%', v_actor;
    END IF;

    -- 4) 初次读取 Subject：仅用于确定候选锁定对象（GoalChat 行）与稍后归属变化比对
    SELECT s0.id, s0.tenant_id, s0.goal_chat_id
      INTO v_cand_id, v_cand_tenant_id, v_cand_goal_chat
      FROM goal_chat.subject s0
     WHERE s0.id = p_subject_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'triage_subject_not_found:%', p_subject_id; END IF;

    -- 5) 按 PM-14 锁序：先锁候选 GoalChat 行（FOR UPDATE），再锁 Subject 行（FOR UPDATE）
    SELECT * INTO gc FROM goal_chat.goal_chat
     WHERE tenant_id = v_cand_tenant_id AND id = v_cand_goal_chat FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'triage_subject_goal_chat_missing:%', v_cand_goal_chat;
    END IF;
    SELECT * INTO s FROM goal_chat.subject WHERE id = p_subject_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'triage_subject_not_found:%', p_subject_id; END IF;

    -- 6) B2-2 二次归属验证：锁定后的 Subject 归属必须与初次读取候选完全一致；
    --    不一致即 fail-closed（不得在锁定旧 GoalChat 后静默接受已移动到其他 GoalChat 的 Subject）。
    --    调用方收到本错误必须 ROLLBACK 当前事务并在新事务中重新读取/重新加锁/重新验证。
    IF s.id <> v_cand_id
       OR s.tenant_id <> v_cand_tenant_id
       OR s.goal_chat_id <> v_cand_goal_chat THEN
        RAISE EXCEPTION 'triage_subject_ownership_changed: subject=% candidate=(tenant=%,goal_chat=%) locked=(tenant=%,goal_chat=%)',
            p_subject_id, v_cand_tenant_id, v_cand_goal_chat, s.tenant_id, s.goal_chat_id;
    END IF;

    -- 7) 锁定后再次验证：Subject tenant 与授权批次 tenant 一致；决策 tenant/purpose/target_migration 复核
    IF s.tenant_id <> b.tenant_id THEN
        RAISE EXCEPTION 'triage_tenant_mismatch: subject=%, batch=%', s.tenant_id, b.tenant_id;
    END IF;
    IF d.tenant_id <> s.tenant_id THEN
        RAISE EXCEPTION 'triage_decision_tenant_mismatch: decision=%, subject=%', d.tenant_id, s.tenant_id;
    END IF;
    IF d.purpose <> 'v04_inactive_triage'
       OR d.target_migration <> '0088_goal_chat_v04_discussion_model' THEN
        RAISE EXCEPTION 'triage_decision_scope_mismatch: purpose=%, target=%', d.purpose, d.target_migration;
    END IF;
    IF s.status <> 'inactive' THEN RAISE EXCEPTION 'triage_subject_not_inactive:%', p_subject_id; END IF;

    IF p_outcome IS NULL OR p_outcome NOT IN ('abolished', 'legacy_inactive') THEN
        RAISE EXCEPTION 'triage_outcome_invalid';
    END IF;
    IF p_rationale IS NULL OR length(btrim(p_rationale)) = 0 THEN
        RAISE EXCEPTION 'triage_rationale_required';
    END IF;
    IF p_decided_at IS NULL OR p_decided_at < b.authorized_at OR p_decided_at > now() THEN
        RAISE EXCEPTION 'triage_decided_at_invalid';
    END IF;

    -- 8) 完整快照与规范化摘要仅从已锁定（FOR UPDATE）的 Subject 行计算（不依赖 updated_at）
    v_digest := goal_chat.subject_triage_snapshot_digest(s);

    SELECT * INTO v_last FROM goal_chat.subject_legacy_triage
     WHERE subject_id = p_subject_id ORDER BY decision_revision DESC LIMIT 1;
    IF FOUND AND v_last.outcome = p_outcome
       AND v_last.decided_by = v_actor
       AND v_last.decided_at = p_decided_at
       AND v_last.rationale = p_rationale
       AND v_last.migration_batch = p_migration_batch
       AND v_last.snapshot_digest = v_digest THEN
        RETURN v_last;   -- 幂等重试：不追加新 revision
    END IF;

    SELECT COALESCE(max(decision_revision), 0) + 1 INTO v_next
      FROM goal_chat.subject_legacy_triage WHERE subject_id = p_subject_id;

    INSERT INTO goal_chat.subject_legacy_triage
        (subject_id, decision_revision, tenant_id, goal_chat_id, is_root,
         original_status, original_created_at, original_updated_at,
         original_title, original_description, original_parent_subject_id,
         original_fork_message_id, original_cognition_digest,
         original_cognition_digest_version, snapshot_digest,
         outcome, decided_by, decided_at, rationale, migration_batch, recorded_by)
    VALUES
        (p_subject_id, v_next, s.tenant_id, s.goal_chat_id,
         (s.parent_subject_id IS NULL AND s.fork_message_id IS NULL),
         s.status, s.created_at, s.updated_at, s.title, s.description,
         s.parent_subject_id, s.fork_message_id, s.cognition_digest,
         s.cognition_digest_version, v_digest,
         p_outcome, v_actor, p_decided_at, p_rationale, p_migration_batch, v_actor)
    RETURNING * INTO v_row;
    RETURN v_row;
END $$;

REVOKE EXECUTE ON FUNCTION
    goal_chat.assert_triage_transaction_isolation(text),
    goal_chat.triage_actor_principal_id(),
    goal_chat.record_owner_decision_verification(uuid, uuid, text, text, text, uuid, text),
    goal_chat.revoke_owner_decision(uuid, text),
    goal_chat.open_triage_batch(text, uuid),
    goal_chat.close_triage_batch(text, text),
    goal_chat.record_subject_legacy_triage(uuid, text, timestamptz, text, text)
    FROM PUBLIC, aipm_app;
GRANT EXECUTE ON FUNCTION
    goal_chat.record_owner_decision_verification(uuid, uuid, text, text, text, uuid, text),
    goal_chat.revoke_owner_decision(uuid, text)
    TO aipm_triage_verifier;
GRANT EXECUTE ON FUNCTION
    goal_chat.open_triage_batch(text, uuid),
    goal_chat.close_triage_batch(text, text),
    goal_chat.record_subject_legacy_triage(uuid, text, timestamptz, text, text)
    TO aipm_triage_authorizer;
GRANT EXECUTE ON FUNCTION
    goal_chat.subject_triage_snapshot(goal_chat.subject),
    goal_chat.subject_triage_snapshot_digest(goal_chat.subject),
    goal_chat.subject_triage_snapshot_matches(goal_chat.subject, goal_chat.subject_legacy_triage),
    goal_chat.subject_triage_snapshot_matches_poststatus(goal_chat.subject, goal_chat.subject_legacy_triage)
    TO aipm_app, aipm_triage_verifier, aipm_triage_authorizer;
```

---

## 2. 阶段 B：Owner 分诊 runbook（非迁移文件；可信服务 + Owner 授权会话执行）

> **禁止以迁移属主（`aipm_migrator`）或运行时角色（`aipm_app`）直接 `INSERT` 台账或直调受控函数**；必须以 `aipm_triage_verifier` / `aipm_triage_authorizer` 连接，并在**每个事务内**由可信服务在 JWT + `is_active_human` + `ensure_scope_access` 核验通过后执行 `SET LOCAL app.owner_principal_id = '<已认证 core.principal.id>'`。GUC 不是独立安全边界，能力角色授权 + `core.principal` 实核共同构成数据库侧防线。
>
> **事务隔离级别（修订轮 5 B2-1）**：每个分诊/授权/撤销/批次/关闭事务必须在**第一条语句之前**显式处于 `READ COMMITTED`（`BEGIN ISOLATION LEVEL READ COMMITTED;` 或会话默认 `default_transaction_isolation=read committed` 下 `BEGIN;`）。所有受控写入函数（`record_owner_decision_verification` / `revoke_owner_decision` / `open_triage_batch` / `close_triage_batch` / `record_subject_legacy_triage`）在第一条执行语句调用 `goal_chat.assert_triage_transaction_isolation`，若实际 `current_setting('transaction_isolation') <> 'read committed'`（如 `REPEATABLE READ` / `SERIALIZABLE`）立即抛 `triage_transaction_isolation_unsupported` 并整体回滚，不产生任何业务记录；函数不会也不能静默切换隔离级别。

```sql
-- B-0 可信验证服务核验外部 Owner Decision Record（dev-ai-om 受控仓 commit SHA + 文件 SHA-256）
--     连接角色：aipm_triage_verifier；p_owner_principal_id = ODR 签署 Owner 的 core.principal.id
--     外部文件真实性由服务侧完成验证，数据库仅持久化验证结论与其哈希锚点
SET LOCAL app.owner_principal_id = '<验证服务操作人 core.principal.id>';
SELECT goal_chat.record_owner_decision_verification(
    p_decision_id              => '<decision uuid>',
    p_tenant_id                => '<tenant uuid>',
    p_external_artifact_uri    => 'Idevance/dev-ai-om:result/DEV-TASK-174/... ODR',
    p_external_git_commit_sha  => '<40 hex git commit sha>',
    p_external_artifact_sha256 => '<64 hex sha256 of ODR content>',
    p_owner_principal_id       => '<Owner core.principal.id>',
    p_decision_summary         => 'Owner 明确授权 0088 inactive 逐行分诊');

-- B-1 建立 Owner 授权批次（角色 aipm_triage_authorizer；tenant/authorization_ref/authorized_by 全部从 B-0 决策派生）
SET LOCAL app.owner_principal_id = '<B-0 中 owner_principal_id 或其受托 principal>';
SELECT goal_chat.open_triage_batch(
    p_batch_id    => 'v04-0088-batch-01',
    p_decision_id => '<B-0 decision uuid>');

-- B-2 逐行盘点待分诊记录（只读；pending_reason 精确区分缺决策/授权撤销/快照变更）
SELECT p.subject_id, p.tenant_id, p.goal_chat_id, p.status, p.updated_at,
       p.pending_reason, p.changed_fields,
       s.title, s.parent_subject_id, s.fork_message_id,
       goal_chat.subject_triage_snapshot_digest(s) AS current_digest
FROM goal_chat.subject_legacy_triage_pending p
JOIN goal_chat.subject s ON s.id = p.subject_id
WHERE p.pending_reason <> 'ready'
ORDER BY p.goal_chat_id, p.subject_id;

-- B-3 逐行记录 Owner 决定（角色 aipm_triage_authorizer；每行一次；不接受 decided_by 参数）
--     decided_by 由 DB 从已认证会话身份派生并校验属于 B-0 决策 Owner/受托人；
--     完整快照与 snapshot_digest 由 DB 从 FOR UPDATE 锁定的 subject 行生成
SELECT goal_chat.record_subject_legacy_triage(
    p_subject_id      => '<subject uuid>',
    p_outcome         => 'legacy_inactive',   -- 或 'abolished'，仅 Owner 明确指定
    p_decided_at      => '<决定时间 timestamptz ∈ [batch.authorized_at, now()]>',
    p_rationale       => '<Owner 决策依据/备注（必填）>',
    p_migration_batch => 'v04-0088-batch-01');

-- B-4 进入 0088 前的门禁检查（必须 0 行待分诊，且全部决策授权未撤销）
SELECT count(*) AS pending_before_0088
FROM goal_chat.subject_legacy_triage_pending WHERE pending_reason <> 'ready';

-- B-5 分诊完成后关闭批次（append-only 关闭事件；阻止后续新增分诊，既有决定继续有效）
SELECT goal_chat.close_triage_batch('v04-0088-batch-01', 'Owner 分诊完成，移交 0088');

-- B-6（仅授权撤销场景）撤销整份 Owner 决策：使相关批次的所有分诊失效，须重新出具 Owner 决策
-- SELECT goal_chat.revoke_owner_decision('<decision uuid>', 'Owner 撤回授权');
```

- 重试：同一决定（同 outcome/decided_by/decided_at/rationale/batch/snapshot_digest）重复执行 B-3 幂等（函数返回既有 revision，不追加）；改判或快照变化后追加新 revision（append-only 保留历史）。
- **并发与事务重启规则（修订轮 4 B2-1/B2-2）**：
  - 分诊与撤销在决策行上串行化（分诊 `FOR SHARE` vs 撤销 `FOR UPDATE`）；分诊与批次关闭在批次行上串行化（分诊 `FOR SHARE` vs 关闭 `FOR UPDATE`）；先取得行锁的一方决定事务先后（详见 §1.11.2/§1.11.4/§1.11.5 注释）。
  - 任何 `triage_subject_ownership_changed` / `triage_subject_not_inactive` / `triage_authorization_revoked` / `triage_batch_closed` / 锁等待后重检失败：PostgreSQL 事务已中止（或语义已失效），**调用方必须 `ROLLBACK` 并在新事务中重新读取、重新加锁、重新验证**；不得在同一事务内捕获异常后继续，也不得在锁定旧 GoalChat 后换用新归属静默重试。
  - 已经提交的分诊行在后续撤销发生后**不被删除**（append-only 审计保留）；其 `pending_reason` 变为 `authorization_revoked`，0088 S0 G-2 / S3-7 抛 `migration_0088_triage_authorization_revoked` 全回滚，S12 A10 断言提交时无撤销行。须重新出具 Owner 决策与新批次并追加新 revision（最新有效 revision 生效）后才可迁移。
- fail-closed：只要 `pending_before_0088 > 0`，0088 的 G-2 抛 `migration_0088_inactive_untriaged` / `migration_0088_triage_snapshot_conflict` / `migration_0088_triage_authorization_revoked` 并整体回滚。
- 不得由迁移、脚本或实现任务代填 `decided_by`/`rationale`/`outcome` 或伪造外部 ODR 验证结论；批次字段与身份均由 DB 受控函数派生，直写台账/决策表因权限收敛与 append-only 触发器被拒。

---

## 3. 阶段 C：`migrations/0088_goal_chat_v04_discussion_model.sql`（正式迁移，单一事务）

> 执行方式：`psql -v ON_ERROR_STOP=1 --single-transaction -f migrations/0088_goal_chat_v04_discussion_model.sql`，或 sqlx 默认事务迁移。**文件内不写 BEGIN/COMMIT**。每个步骤前的 `--- 前置 / 结果` 为设计说明；SQL 按顺序直接执行。
> 关键顺序约束（B1 + 修订轮 3/4 B2/B3 + 修订轮 7 G0）：`parent_subject_id → derived_from_subject_id` 改名与 `legacy_root_subject_id` 列创建在 S3/S1 完成，之后才被使用；`uq_message_sequence` 在重编号前删除；S0 先取得治理锁（batch → decision），再按 PM-14 域锁序锁定全部 GoalChat → inactive Subject，并冻结 Execution/refresh/assignment 写入，之后才执行 G-1/G-2 的静止、授权与**完整快照逐字段 + SHA-256 摘要**验证；S3-7 改判前做事务内二次验证；统一写入函数 `append_discussion_timeline_entry`（属主为专用函数执行角色 `aipm_timeline_fn`）与严格追加/不可变/能力守卫触发器在 S4 历史回填完成后于 S9 建立；`PM-10/PM-10-B` 触发器在全部迁移 DML 之后创建。注：修订轮 2 报告 §1 中的步骤编号（S4-1/S4-3/S4-9）为笔误，以本文件 S1–S12 实际编号为准。

```sql
-- =====================================================================
-- 0088_goal_chat_v04_discussion_model.sql
-- 前置：0076–0083 旧 schema + 0087 阶段 A 已应用；单事务执行
-- =====================================================================

-- Bounded lock acquisition: any blocked serialization lock aborts the whole migration transaction.
SET LOCAL lock_timeout = '30s';

-- ---------------------------------------------------------------------
-- S0  G-0/G-1/G-2 守卫：schema 版本、静止、可信授权 + 完整快照分诊完备
--     前置：旧 schema + 0087 台账；治理锁 batch → decision，然后域锁 GoalChat → Subject（PM-14）
--     结果：完整锁集与 inactive Subject 行保持至 COMMIT；不满足任一条件即 RAISE 全回滚
-- ---------------------------------------------------------------------
DO $guard$
DECLARE
    v_untriaged   integer;
    v_revoked     integer;
    v_conflict    integer;
    v_stale       integer;
    v_gc          record;
BEGIN
    IF to_regclass('goal_chat.main_conversation') IS NULL THEN
        RAISE EXCEPTION 'migration_0088_precondition_failed: main_conversation missing';
    END IF;
    IF to_regclass('goal_chat.goal_discussion') IS NOT NULL THEN
        RAISE EXCEPTION 'migration_0088_precondition_failed: goal_discussion already exists';
    END IF;
    IF to_regclass('goal_chat.subject_legacy_triage') IS NULL
       OR to_regclass('goal_chat.subject_triage_batch') IS NULL
       OR to_regclass('goal_chat.subject_triage_owner_decision') IS NULL THEN
        RAISE EXCEPTION 'migration_0088_precondition_failed: stage A migration 0087 not applied';
    END IF;

    -- G-0/G-1 serialization barrier (all locks remain until the migration transaction commits).
    -- Lock order is intentional:
    --   owner-decision table (blocks new decision inserts)
    --   -> batch rows (same first governance lock as record_subject_legacy_triage)
    --   -> decision rows (serializes revoke/open/triage against the same decision)
    --   -> all GoalChat rows (PM-14 aggregate lock; not only aggregates with inactive Subjects)
    --   -> quiescence tables (freeze execution/refresh/assignment state before checking it)
    --
    -- The decision table SHARE lock prevents a new Owner authorization from appearing
    -- after the decision-row scan. Existing in-flight verification inserts finish first.
    LOCK TABLE goal_chat.subject_triage_owner_decision IN SHARE MODE;

    -- record_subject_legacy_triage locks batch FOR SHARE before decision FOR SHARE.
    -- Taking all existing batch rows FOR UPDATE first drains/blocks triage and batch close.
    PERFORM 1 FROM goal_chat.subject_triage_batch ORDER BY batch_id FOR UPDATE;

    -- revoke_owner_decision uses decision FOR UPDATE; open_triage_batch and triage use
    -- decision FOR SHARE. This lock serializes revocation and prevents new batches from
    -- becoming usable during the migration. A batch opened just before this lock is
    -- harmless: it cannot pass the decision lock to record a triage row until migration ends.
    PERFORM 1 FROM goal_chat.subject_triage_owner_decision ORDER BY decision_id FOR UPDATE;

    -- Prevent new GoalChat aggregates, then lock every existing aggregate in stable order.
    -- append_user_message, lifecycle, execution claim/finalize and refresh claim/finalize
    -- all serialize through the GoalChat row; locking only inactive-Subject parents is insufficient.
    LOCK TABLE goal_chat.goal_chat IN SHARE ROW EXCLUSIVE MODE;
    PERFORM 1 FROM goal_chat.goal_chat ORDER BY tenant_id, id FOR UPDATE;

    -- Refresh request creation does not take the GoalChat row lock. These table locks
    -- drain in-flight writes and prevent new execution/refresh/assignment state changes
    -- until the migration commits. Check quiescence only after acquiring them.
    LOCK TABLE goal_chat.execution, goal_chat.cognition_refresh, goal_chat.member_assignment
        IN SHARE MODE;

    IF EXISTS (SELECT 1 FROM goal_chat.execution WHERE status IN ('queued','running')) THEN
        RAISE EXCEPTION 'migration_0088_not_quiescent: execution queued/running';
    END IF;
    IF EXISTS (SELECT 1 FROM goal_chat.cognition_refresh WHERE status IN ('queued','running')) THEN
        RAISE EXCEPTION 'migration_0088_not_quiescent: cognition_refresh queued/running';
    END IF;
    IF EXISTS (SELECT 1 FROM goal_chat.member_assignment WHERE status IN ('pending','running')) THEN
        RAISE EXCEPTION 'migration_0088_not_quiescent: member_assignment pending/running';
    END IF;

    -- Lock all inactive Subject rows after aggregate/governance locks; retain the PM-14
    -- GoalChat -> Subject order and prevent snapshot changes through COMMIT.
    PERFORM 1 FROM goal_chat.subject WHERE status = 'inactive' ORDER BY tenant_id, goal_chat_id, id FOR UPDATE;

    -- G-2-c 缺决策 / 授权撤销 / 完整快照逐字段比较（非仅 updated_at）
    SELECT count(*) INTO v_untriaged
    FROM goal_chat.subject s
    LEFT JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
    WHERE s.status = 'inactive' AND t.subject_id IS NULL;
    IF v_untriaged > 0 THEN
        RAISE EXCEPTION 'migration_0088_inactive_untriaged: % row(s)', v_untriaged;
    END IF;

    SELECT count(*) INTO v_revoked
    FROM goal_chat.subject s
    JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
    JOIN goal_chat.subject_triage_batch b ON b.batch_id = t.migration_batch AND b.tenant_id = s.tenant_id
    LEFT JOIN goal_chat.subject_triage_owner_decision_effective d ON d.decision_id = b.authorization_ref
    LEFT JOIN goal_chat.subject_triage_authorization_revocation r ON r.decision_id = b.authorization_ref
    WHERE s.status = 'inactive'
      AND (d.decision_id IS NULL OR r.decision_id IS NOT NULL
           OR d.tenant_id <> s.tenant_id
           OR d.purpose <> 'v04_inactive_triage'
           OR d.target_migration <> '0088_goal_chat_v04_discussion_model');
    IF v_revoked > 0 THEN
        RAISE EXCEPTION 'migration_0088_triage_authorization_revoked: % row(s)', v_revoked;
    END IF;

    SELECT count(*) INTO v_conflict
    FROM goal_chat.subject s
    JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
    WHERE s.status = 'inactive'
      AND NOT goal_chat.subject_triage_snapshot_matches(s, t);
    IF v_conflict > 0 THEN
        RAISE EXCEPTION 'migration_0088_triage_snapshot_conflict: % row(s)', v_conflict;
    END IF;

    SELECT count(*) INTO v_stale
    FROM goal_chat.subject_legacy_triage_effective t
    JOIN goal_chat.subject s ON s.id = t.subject_id
    WHERE s.status <> 'inactive';
    IF v_stale > 0 THEN
        RAISE EXCEPTION 'migration_0088_stale_triage_decision: % row(s)', v_stale;
    END IF;
END $guard$;

-- S0-b 迁移前快照（事务提交时自动删除；供 S14 事务尾断言比对）
CREATE TEMP TABLE _m0088_snapshot ON COMMIT DROP AS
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
      WHERE s.parent_subject_id IS NULL)                               AS root_refreshes_old,
    (SELECT count(*) FROM goal_chat.subject_triage_owner_decision_effective) AS active_owner_decisions_old,
    (SELECT md5(COALESCE(string_agg(
        t.subject_id::text||':'||t.decision_revision::text||':'||t.outcome||':'||
        t.decided_by::text||':'||t.decided_at::text||':'||t.snapshot_digest, ',' ORDER BY t.id), ''))
       FROM goal_chat.subject_legacy_triage t)                         AS triage_ledger_sig_old;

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
    migrated_by              text NOT NULL DEFAULT 'migration_0088',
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
       now(), 'migration_0088', t.outcome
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

-- S3-7 按 Owner 分诊台账改判 inactive（事务内二次验证；G-2 已锁定相关行）
--      abolished      → status='abolished', abolished_at = Owner 决定时间 decided_at（不伪造 now()/updated_at）
--      legacy_inactive→ status='legacy_inactive', abolished_at = NULL
DO $reverify$
DECLARE v_conflict integer;
BEGIN
    SELECT count(*) INTO v_conflict
    FROM goal_chat.subject s
    JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
    JOIN goal_chat.subject_triage_batch b ON b.batch_id = t.migration_batch AND b.tenant_id = s.tenant_id
    JOIN goal_chat.subject_triage_owner_decision_effective d ON d.decision_id = b.authorization_ref
    WHERE s.status = 'inactive'
      AND (NOT goal_chat.subject_triage_snapshot_matches(s, t)
           OR d.tenant_id <> s.tenant_id
           OR EXISTS (SELECT 1 FROM goal_chat.subject_triage_authorization_revocation r
                       WHERE r.decision_id = d.decision_id));
    IF v_conflict > 0 THEN
        RAISE EXCEPTION 'migration_0088_triage_secondary_verification_failed: % row(s)', v_conflict;
    END IF;
END $reverify$;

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
CREATE TEMP TABLE _m0088_message_map ON COMMIT DROP AS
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
    SELECT count(*) INTO v_missing FROM _m0088_message_map WHERE discussion_id IS NULL;
    IF v_missing > 0 THEN
        RAISE EXCEPTION 'migration_0088_message_unmapped: % row(s)', v_missing;
    END IF;
    SELECT count(*) INTO v_missing
    FROM goal_chat.message m LEFT JOIN _m0088_message_map mm ON mm.message_id = m.id
    WHERE mm.message_id IS NULL;
    IF v_missing > 0 THEN
        RAISE EXCEPTION 'migration_0088_message_map_incomplete: % row(s)', v_missing;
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
FROM _m0088_message_map mm;

-- S4-4 回填 message 的新归属列、新序号与 timeline_entry_id（互指 1:1）
UPDATE goal_chat.message m
SET goal_discussion_id      = CASE WHEN mm.discussion_kind = 'goal' THEN mm.discussion_id END,
    subject_discussion_id   = CASE WHEN mm.discussion_kind = 'subject' THEN mm.discussion_id END,
    timeline_discussion_kind = mm.discussion_kind,
    timeline_discussion_id  = mm.discussion_id,
    sequence                = mm.new_sequence,
    timeline_entry_id       = e.id
FROM _m0088_message_map mm, goal_chat.discussion_timeline_entry e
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
        RAISE EXCEPTION 'migration_0088_execution_reanchor_mismatch';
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
        RAISE EXCEPTION 'migration_0088_output_provenance_unmapped';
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
-- S9  B3 严格追加写入函数 + 不可变性/能力守卫触发器 + 函数所有权与权限收敛
--     （修订轮 4 B3-1：必须在历史回填完成后创建）
--     前置：全部历史 timeline entry 已插入、next_sequence = max(sequence)；角色 aipm_timeline_fn 已存在
--     结果：应用角色无法直接 INSERT entry / UPDATE next_sequence / 修改或删除已登记条目；
--           统一函数由专用函数执行角色 aipm_timeline_fn 持有（SECURITY DEFINER，search_path 锁定）；
--           触发器以 current_user = aipm_timeline_fn 验证可信执行能力（不再信任任何 GUC）；
--           唯一合法取号入口为 append_discussion_timeline_entry，只取得 next_sequence + 1
-- ---------------------------------------------------------------------

-- S9-1 统一写入函数：锁序遵守 PM-14（goal_chat 首锁 → 目标 subject → 目标 SD/GD），
--      同一事务内取号 + 更新 next_sequence + 创建登记行；回滚同时撤销三者。
--      函数最终由 S9-5 ALTER FUNCTION ... OWNER TO aipm_timeline_fn 转移给专用函数执行角色；
--      仅授予 aipm_app EXECUTE（REVOKE EXECUTE FROM PUBLIC）。函数内不使用任何调用者可设置的 GUC 凭据。
CREATE OR REPLACE FUNCTION goal_chat.append_discussion_timeline_entry(
    p_tenant_id            uuid,
    p_goal_chat_id         uuid,
    p_discussion_kind      text,
    p_discussion_id        uuid,
    p_entry_kind           text,
    p_entry_id             uuid,
    p_message_id           uuid,
    p_context_reference_id uuid
) RETURNS goal_chat.discussion_timeline_entry
LANGUAGE plpgsql SECURITY DEFINER SET search_path = goal_chat, core, pg_temp AS $$
DECLARE
    v_gc        goal_chat.goal_chat%ROWTYPE;
    v_gd        goal_chat.goal_discussion%ROWTYPE;
    v_sd        goal_chat.subject_discussion%ROWTYPE;
    v_sub       goal_chat.subject%ROWTYPE;
    v_next      bigint;
    v_max       bigint;
    v_kind      text;
    v_row       goal_chat.discussion_timeline_entry%ROWTYPE;
BEGIN
    IF p_discussion_kind NOT IN ('goal','subject') THEN
        RAISE EXCEPTION 'timeline_invalid_discussion_kind';
    END IF;
    IF (p_entry_kind = 'message' AND p_message_id IS NOT NULL AND p_context_reference_id IS NULL)
       OR (p_entry_kind = 'context_reference' AND p_context_reference_id IS NOT NULL AND p_message_id IS NULL) THEN
        NULL;
    ELSE
        RAISE EXCEPTION 'timeline_invalid_entry_child_shape';
    END IF;

    -- 首锁：GoalChat 行（R3/PM-14）
    SELECT * INTO v_gc FROM goal_chat.goal_chat
     WHERE tenant_id = p_tenant_id AND id = p_goal_chat_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'goal_chat_not_found'; END IF;
    IF v_gc.status <> 'active' THEN RAISE EXCEPTION 'goal_chat_not_active'; END IF;

    IF p_discussion_kind = 'goal' THEN
        SELECT * INTO v_gd FROM goal_chat.goal_discussion
         WHERE tenant_id = p_tenant_id AND goal_chat_id = p_goal_chat_id
           AND id = p_discussion_id FOR UPDATE;
        IF NOT FOUND THEN RAISE EXCEPTION 'discussion_not_found'; END IF;
        v_kind := 'goal';
    ELSE
        -- 锁序：目标 subject → 目标 subject_discussion
        SELECT * INTO v_sub FROM goal_chat.subject
         WHERE tenant_id = p_tenant_id AND goal_chat_id = p_goal_chat_id
           AND id = (SELECT sd.subject_id FROM goal_chat.subject_discussion sd
                      WHERE sd.tenant_id = p_tenant_id AND sd.goal_chat_id = p_goal_chat_id
                        AND sd.id = p_discussion_id)
           FOR UPDATE;
        IF NOT FOUND OR v_sub.status <> 'active' THEN
            RAISE EXCEPTION 'discussion_archived';
        END IF;
        SELECT * INTO v_sd FROM goal_chat.subject_discussion
         WHERE tenant_id = p_tenant_id AND goal_chat_id = p_goal_chat_id
           AND id = p_discussion_id FOR UPDATE;
        IF NOT FOUND OR v_sd.status <> 'active' THEN
            RAISE EXCEPTION 'discussion_archived';
        END IF;
        v_kind := 'subject';
    END IF;

    -- 原子取号（行锁下唯一线性化点；回滚一并撤销）
    IF v_kind = 'goal' THEN
        UPDATE goal_chat.goal_discussion SET next_sequence = next_sequence + 1
         WHERE tenant_id = p_tenant_id AND goal_chat_id = p_goal_chat_id AND id = p_discussion_id
        RETURNING next_sequence INTO v_next;
    ELSE
        UPDATE goal_chat.subject_discussion SET next_sequence = next_sequence + 1
         WHERE tenant_id = p_tenant_id AND goal_chat_id = p_goal_chat_id AND id = p_discussion_id
        RETURNING next_sequence INTO v_next;
    END IF;

    SELECT COALESCE(max(e.sequence), 0) INTO v_max
      FROM goal_chat.discussion_timeline_entry e
     WHERE e.tenant_id = p_tenant_id AND e.discussion_kind = v_kind AND e.discussion_id = p_discussion_id;
    IF v_next <> v_max + 1 THEN
        RAISE EXCEPTION 'timeline_sequence_drift: next=% max=%', v_next, v_max;
    END IF;

    -- 不再设置任何 GUC 分配凭据（原 goal_chat.timeline_allocated 已废弃）。
    -- 可信执行能力来自函数所有权：本函数 SECURITY DEFINER 且 owner = aipm_timeline_fn（NOLOGIN），
    -- 函数体内 current_user 恒为 aipm_timeline_fn，供 BEFORE 触发器验证。
    INSERT INTO goal_chat.discussion_timeline_entry
        (id, tenant_id, goal_chat_id, discussion_kind, discussion_id,
         goal_discussion_id, subject_discussion_id, sequence, entry_kind,
         message_id, context_reference_id)
    VALUES
        (p_entry_id, p_tenant_id, p_goal_chat_id, v_kind, p_discussion_id,
         CASE WHEN v_kind = 'goal' THEN p_discussion_id END,
         CASE WHEN v_kind = 'subject' THEN p_discussion_id END,
         v_next, p_entry_kind, p_message_id, p_context_reference_id)
    RETURNING * INTO v_row;
    RETURN v_row;
END $$;

-- S9-2 严格追加 + 不可变守卫（B3-1 能力隔离：不再信任 GUC；以 current_user 验证可信执行能力）
--      仅当调用生效角色为专用函数执行角色 aipm_timeline_fn 时才可能通过 INSERT——
--      该角色 NOLOGIN、未授予应用/分诊角色成员资格（应用无法 SET ROLE）；
--      直接 SQL 会话（aipm_app/普通角色/表属主 aipm_migrator）的 current_user 均不等于该角色而被拒绝。
--      放置 GUC（如 SET LOCAL goal_chat.timeline_allocated='1'）不再产生任何效果。
--      UPDATE / DELETE 无条件拒绝：已登记条目不可变、禁止物理删除。
CREATE OR REPLACE FUNCTION goal_chat.enforce_timeline_entry_strict_append() RETURNS trigger AS $$
DECLARE
    v_next bigint;
BEGIN
    IF TG_OP = 'UPDATE' OR TG_OP = 'DELETE' THEN
        RAISE EXCEPTION 'timeline_entry_immutable';
    END IF;
    IF current_user <> 'aipm_timeline_fn' THEN
        RAISE EXCEPTION 'timeline_entry_direct_insert_forbidden: current_user=%', current_user;
    END IF;
    IF NEW.discussion_kind = 'goal' THEN
        SELECT next_sequence INTO v_next FROM goal_chat.goal_discussion
         WHERE tenant_id = NEW.tenant_id AND goal_chat_id = NEW.goal_chat_id AND id = NEW.discussion_id;
    ELSE
        SELECT next_sequence INTO v_next FROM goal_chat.subject_discussion
         WHERE tenant_id = NEW.tenant_id AND goal_chat_id = NEW.goal_chat_id AND id = NEW.discussion_id;
    END IF;
    IF v_next IS NULL THEN
        RAISE EXCEPTION 'timeline_entry_discussion_not_found';
    END IF;
    -- 严格相等：既拒绝旧序号（< next_sequence）也拒绝跳号（> next_sequence）
    IF NEW.sequence <> v_next THEN
        RAISE EXCEPTION 'timeline_entry_sequence_must_equal_next_sequence: got=% expected=%', NEW.sequence, v_next;
    END IF;
    RETURN NEW;
END $$ LANGUAGE plpgsql SECURITY INVOKER SET search_path = goal_chat, core, pg_temp;

CREATE TRIGGER trg_timeline_entry_strict_append
    BEFORE INSERT OR UPDATE OR DELETE ON goal_chat.discussion_timeline_entry
    FOR EACH ROW EXECUTE FUNCTION goal_chat.enforce_timeline_entry_strict_append();

-- S9-3 已登记 Message / ContextReference 身份锚不可变、禁止删除
CREATE OR REPLACE FUNCTION goal_chat.enforce_timeline_child_immutable() RETURNS trigger AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        RAISE EXCEPTION 'timeline_child_immutable';
    END IF;
    IF TG_TABLE_NAME = 'message' THEN
        IF OLD.id IS DISTINCT FROM NEW.id
           OR OLD.tenant_id IS DISTINCT FROM NEW.tenant_id
           OR OLD.goal_chat_id IS DISTINCT FROM NEW.goal_chat_id
           OR OLD.goal_discussion_id IS DISTINCT FROM NEW.goal_discussion_id
           OR OLD.subject_discussion_id IS DISTINCT FROM NEW.subject_discussion_id
           OR OLD.timeline_discussion_kind IS DISTINCT FROM NEW.timeline_discussion_kind
           OR OLD.timeline_discussion_id IS DISTINCT FROM NEW.timeline_discussion_id
           OR OLD.timeline_entry_id IS DISTINCT FROM NEW.timeline_entry_id
           OR OLD.sequence IS DISTINCT FROM NEW.sequence THEN
            RAISE EXCEPTION 'timeline_child_identity_immutable';
        END IF;
    ELSE
        IF OLD.id IS DISTINCT FROM NEW.id
           OR OLD.tenant_id IS DISTINCT FROM NEW.tenant_id
           OR OLD.goal_chat_id IS DISTINCT FROM NEW.goal_chat_id
           OR OLD.timeline_entry_id IS DISTINCT FROM NEW.timeline_entry_id
           OR OLD.target_discussion_kind IS DISTINCT FROM NEW.target_discussion_kind
           OR OLD.target_discussion_id IS DISTINCT FROM NEW.target_discussion_id
           OR OLD.target_goal_discussion_id IS DISTINCT FROM NEW.target_goal_discussion_id
           OR OLD.target_subject_discussion_id IS DISTINCT FROM NEW.target_subject_discussion_id
           OR OLD.sequence IS DISTINCT FROM NEW.sequence
           OR OLD.source_message_id IS DISTINCT FROM NEW.source_message_id
           OR OLD.created_by IS DISTINCT FROM NEW.created_by
           OR OLD.created_at IS DISTINCT FROM NEW.created_at THEN
            RAISE EXCEPTION 'timeline_child_identity_immutable';
        END IF;
    END IF;
    RETURN NEW;
END $$ LANGUAGE plpgsql SECURITY INVOKER SET search_path = goal_chat, core, pg_temp;

CREATE TRIGGER trg_message_timeline_immutable
    BEFORE UPDATE OR DELETE ON goal_chat.message
    FOR EACH ROW EXECUTE FUNCTION goal_chat.enforce_timeline_child_immutable();
CREATE TRIGGER trg_context_reference_timeline_immutable
    BEFORE UPDATE OR DELETE ON goal_chat.context_reference
    FOR EACH ROW EXECUTE FUNCTION goal_chat.enforce_timeline_child_immutable();

-- S9-4 Discussion.next_sequence：INSERT 仅允许初值 0；UPDATE 仅允许由 aipm_timeline_fn 精确 +1
--      （B3-1：不再读取 GUC；以 current_user 验证可信执行能力；禁止回退/跳变/人工修改）
CREATE OR REPLACE FUNCTION goal_chat.enforce_discussion_next_sequence_monotonic() RETURNS trigger AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.next_sequence <> 0 THEN
            RAISE EXCEPTION 'timeline_next_sequence_initial_forbidden: got=%', NEW.next_sequence;
        END IF;
        RETURN NEW;
    END IF;
    IF NEW.next_sequence IS DISTINCT FROM OLD.next_sequence THEN
        IF current_user <> 'aipm_timeline_fn' THEN
            RAISE EXCEPTION 'timeline_next_sequence_write_forbidden: current_user=%', current_user;
        END IF;
        IF NEW.next_sequence <> OLD.next_sequence + 1 THEN
            RAISE EXCEPTION 'timeline_next_sequence_write_forbidden: delta must be +1';
        END IF;
    END IF;
    RETURN NEW;
END $$ LANGUAGE plpgsql SECURITY INVOKER SET search_path = goal_chat, core, pg_temp;

CREATE TRIGGER trg_goal_discussion_next_sequence_guard
    BEFORE INSERT OR UPDATE ON goal_chat.goal_discussion
    FOR EACH ROW EXECUTE FUNCTION goal_chat.enforce_discussion_next_sequence_monotonic();
CREATE TRIGGER trg_subject_discussion_next_sequence_guard
    BEFORE INSERT OR UPDATE ON goal_chat.subject_discussion
    FOR EACH ROW EXECUTE FUNCTION goal_chat.enforce_discussion_next_sequence_monotonic();

-- S9-5 函数所有权与权限收敛（B3-1 能力隔离核心；修订轮 5 补齐 schema USAGE 闭环）
--      · 表/触发器/辅助函数属主 = aipm_migrator（迁移角色，受信任 DDL 边界）
--      · append_discussion_timeline_entry 的 owner = aipm_timeline_fn（专用函数执行角色，NOLOGIN）
--      · aipm_app 仅可 EXECUTE append 函数与 SELECT；无 entry 直写、无 next_sequence 列更新权限
--      · aipm_timeline_fn 仅有 append 路径所需最小权限；无登录、未被 app/分诊角色持有成员资格
-- aipm_timeline_fn 运行期实际访问的 schema/对象清单（append SECURITY DEFINER 及以其 current_user 执行的
-- SECURITY INVOKER 守卫触发器）：
--   · schema goal_chat（USAGE 必需）：goal_chat、goal_discussion、subject、subject_discussion、
--     discussion_timeline_entry（SELECT/INSERT/列级 UPDATE 见下）
--   · schema core（USAGE）：append/守卫函数体不直接引用 core 对象；显式授予仅为固定 search_path 的解析不依赖未授权 schema
--   · schema pg_temp：PostgreSQL 临时 schema，无需显式授权
-- 不以 PUBLIC 权限替代；不向 aipm_app/分诊角色授予 aipm_timeline_fn 成员资格（不可 SET ROLE）
GRANT USAGE ON SCHEMA goal_chat TO aipm_timeline_fn;
GRANT USAGE ON SCHEMA core TO aipm_timeline_fn;

REVOKE CREATE ON SCHEMA goal_chat FROM PUBLIC, aipm_app;
REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON goal_chat.discussion_timeline_entry
    FROM PUBLIC, aipm_app, aipm_triage_verifier, aipm_triage_authorizer, aipm_timeline_fn;
GRANT SELECT ON goal_chat.discussion_timeline_entry
    TO aipm_app, aipm_triage_verifier, aipm_triage_authorizer;
GRANT INSERT, SELECT ON goal_chat.discussion_timeline_entry TO aipm_timeline_fn;

REVOKE UPDATE ON goal_chat.goal_discussion, goal_chat.subject_discussion
    FROM PUBLIC, aipm_app, aipm_triage_verifier, aipm_triage_authorizer;
GRANT UPDATE (status, archived_at) ON goal_chat.subject_discussion TO aipm_app;
GRANT SELECT ON goal_chat.goal_discussion, goal_chat.subject_discussion TO aipm_timeline_fn;
GRANT UPDATE (next_sequence) ON goal_chat.goal_discussion, goal_chat.subject_discussion TO aipm_timeline_fn;

-- 行锁（FOR UPDATE）所需最小列级 UPDATE 权限（PostgreSQL 要求 SELECT + 至少一列 UPDATE；函数不修改这些列）
GRANT SELECT ON goal_chat.goal_chat, goal_chat.subject TO aipm_timeline_fn;
GRANT UPDATE (id) ON goal_chat.goal_chat, goal_chat.subject TO aipm_timeline_fn;

REVOKE DELETE ON goal_chat.message, goal_chat.context_reference
    FROM PUBLIC, aipm_app, aipm_triage_verifier, aipm_triage_authorizer;
REVOKE EXECUTE ON FUNCTION goal_chat.enforce_timeline_entry_strict_append() FROM PUBLIC, aipm_app;
REVOKE EXECUTE ON FUNCTION goal_chat.enforce_discussion_next_sequence_monotonic() FROM PUBLIC, aipm_app;

REVOKE ALL ON FUNCTION goal_chat.append_discussion_timeline_entry(
    uuid, uuid, text, uuid, text, uuid, uuid, uuid) FROM PUBLIC, aipm_app, aipm_triage_verifier, aipm_triage_authorizer;
GRANT EXECUTE ON FUNCTION goal_chat.append_discussion_timeline_entry(
    uuid, uuid, text, uuid, text, uuid, uuid, uuid) TO aipm_app;
-- 函数所有权转移给专用函数执行角色（要求迁移角色 aipm_migrator 在部署 bootstrap 中被授予
-- aipm_timeline_fn 成员资格；该成员资格绝不授予 aipm_app/分诊角色）
ALTER FUNCTION goal_chat.append_discussion_timeline_entry(
    uuid, uuid, text, uuid, text, uuid, uuid, uuid) OWNER TO aipm_timeline_fn;
-- 调用路径：消息追加 / 显式引用创建 / Worker 最终回复均须先调用本函数取号（aipm_app EXECUTE），
-- 再在同一事务插入对应子行（message / context_reference）；参见物理模型 PM-12 与 HTTP 契约 §3.2/§3.3。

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
DROP FUNCTION goal_chat.record_subject_legacy_triage(uuid, text, timestamptz, text, text);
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
    SELECT * INTO snap FROM _m0088_snapshot;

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
    -- 每个映射后的非 active 行必须逐字段通过完整快照验证（非仅 updated_at）
    SELECT count(*) INTO v
    FROM goal_chat.subject s
    JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
    JOIN goal_chat.subject_triage_batch b ON b.batch_id = t.migration_batch AND b.tenant_id = s.tenant_id
    JOIN goal_chat.subject_triage_owner_decision_effective d ON d.decision_id = b.authorization_ref
    WHERE s.status IN ('abolished','legacy_inactive')
      AND (NOT goal_chat.subject_triage_snapshot_matches_poststatus(s, t)
           OR d.tenant_id <> s.tenant_id
           OR (t.decided_by <> d.owner_principal_id
               AND NOT EXISTS (SELECT 1 FROM goal_chat.subject_triage_decision_delegate dd
                                WHERE dd.decision_id = d.decision_id AND dd.principal_id = t.decided_by)));
    IF v <> 0 THEN RAISE EXCEPTION 'assert_failed: triage snapshot/authorization provenance mismatch (%)', v; END IF;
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

    -- A10 B2 授权与快照台账完整性：授权未撤销、决策可追溯至外部 ODR 哈希、
    --    审计台账在迁移期间未被篡改
    SELECT count(*) INTO v FROM goal_chat.subject_triage_authorization_revocation;
    IF v > 0 THEN RAISE EXCEPTION 'assert_failed: revoked authorization present at migration commit'; END IF;
    SELECT count(*) INTO v FROM goal_chat.subject_triage_owner_decision_effective;
    IF v <> snap.active_owner_decisions_old THEN
        RAISE EXCEPTION 'assert_failed: owner decision count drift';
    END IF;
    IF (SELECT md5(COALESCE(string_agg(
        t.subject_id::text||':'||t.decision_revision::text||':'||t.outcome||':'||
        t.decided_by::text||':'||t.decided_at::text||':'||t.snapshot_digest, ',' ORDER BY t.id), ''))
       FROM goal_chat.subject_legacy_triage t) IS DISTINCT FROM snap.triage_ledger_sig_old THEN
        RAISE EXCEPTION 'assert_failed: triage ledger changed during 0088';
    END IF;

    -- A11 B3-1 能力隔离与 schema USAGE 闭环（修订轮 5；全部基于实际 pg_catalog / ACL 状态，不比较脚本字符串）
    -- A11-1 aipm_timeline_fn 存在且不可登录、非特权（专用函数执行角色）
    IF NOT EXISTS (SELECT 1 FROM pg_roles
                    WHERE rolname = 'aipm_timeline_fn'
                      AND NOT rolcanlogin AND NOT rolsuper AND NOT rolcreatedb
                      AND NOT rolcreaterole AND NOT rolbypassrls AND NOT rolreplication) THEN
        RAISE EXCEPTION 'assert_failed[A11-1]: aipm_timeline_fn missing or not NOLOGIN non-privileged';
    END IF;
    -- A11-2 aipm_timeline_fn 对运行期实际访问的 schema 具有 USAGE（goal_chat 必需；core 为固定 search_path 组成）
    IF NOT has_schema_privilege('aipm_timeline_fn', 'goal_chat', 'USAGE')
       OR NOT has_schema_privilege('aipm_timeline_fn', 'core', 'USAGE') THEN
        RAISE EXCEPTION 'assert_failed[A11-2]: aipm_timeline_fn lacks USAGE on goal_chat/core schema';
    END IF;
    -- A11-3 aipm_timeline_fn 不是 PUBLIC 或应用/分诊角色持有成员资格的可切换角色
    IF EXISTS (
        SELECT 1 FROM pg_auth_members m
        JOIN pg_roles granted ON granted.oid = m.roleid
        JOIN pg_roles member ON member.oid = m.member
        WHERE granted.rolname = 'aipm_timeline_fn'
          AND (member.rolname IN ('aipm_app', 'aipm_triage_verifier', 'aipm_triage_authorizer')
               OR m.member = 0)
    ) THEN
        RAISE EXCEPTION 'assert_failed[A11-3]: aipm_timeline_fn is granted to app/triage/PUBLIC role';
    END IF;
    -- A11-4 aipm_app / 分诊角色不能 SET ROLE 到 aipm_timeline_fn（无直接或间接成员资格）
    IF pg_has_role('aipm_app', 'aipm_timeline_fn', 'MEMBER')
       OR pg_has_role('aipm_triage_verifier', 'aipm_timeline_fn', 'MEMBER')
       OR pg_has_role('aipm_triage_authorizer', 'aipm_timeline_fn', 'MEMBER') THEN
        RAISE EXCEPTION 'assert_failed[A11-4]: runtime/triage role is member of aipm_timeline_fn';
    END IF;
    -- A11-5 aipm_app 对 Timeline Entry 无 INSERT / UPDATE / DELETE / TRUNCATE
    IF has_table_privilege('aipm_app', 'goal_chat.discussion_timeline_entry', 'INSERT')
       OR has_table_privilege('aipm_app', 'goal_chat.discussion_timeline_entry', 'UPDATE')
       OR has_table_privilege('aipm_app', 'goal_chat.discussion_timeline_entry', 'DELETE')
       OR has_table_privilege('aipm_app', 'goal_chat.discussion_timeline_entry', 'TRUNCATE') THEN
        RAISE EXCEPTION 'assert_failed[A11-5]: aipm_app retains direct timeline entry write privilege';
    END IF;
    -- A11-6 aipm_app 对 Discussion.next_sequence 无 UPDATE（表级与列级均无）
    IF has_column_privilege('aipm_app', 'goal_chat.goal_discussion', 'next_sequence', 'UPDATE')
       OR has_column_privilege('aipm_app', 'goal_chat.subject_discussion', 'next_sequence', 'UPDATE')
       OR has_table_privilege('aipm_app', 'goal_chat.goal_discussion', 'UPDATE')
       OR has_table_privilege('aipm_app', 'goal_chat.subject_discussion', 'UPDATE') THEN
        RAISE EXCEPTION 'assert_failed[A11-6]: aipm_app retains next_sequence/table UPDATE privilege';
    END IF;
    -- A11-7 aipm_app 可以 EXECUTE 统一追加函数
    IF NOT has_function_privilege('aipm_app',
        'goal_chat.append_discussion_timeline_entry(uuid,uuid,text,uuid,text,uuid,uuid,uuid)', 'EXECUTE') THEN
        RAISE EXCEPTION 'assert_failed[A11-7]: aipm_app cannot EXECUTE append_discussion_timeline_entry';
    END IF;
    -- A11-8 函数所有者仍为 aipm_timeline_fn、append 仍为 SECURITY DEFINER、三函数 search_path 固定；
    --       且函数源码不读取已废弃 GUC（实际 pg_proc 状态）
    SELECT count(*) INTO v
    FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    JOIN pg_roles r ON r.oid = p.proowner
    WHERE n.nspname = 'goal_chat'
      AND p.proname IN ('append_discussion_timeline_entry',
                        'enforce_timeline_entry_strict_append',
                        'enforce_discussion_next_sequence_monotonic')
      AND EXISTS (SELECT 1 FROM unnest(p.proconfig) c
                   WHERE c ~ '^search_path=\s*goal_chat\s*,\s*core\s*,\s*pg_temp\s*$');
    IF v <> 3 THEN
        RAISE EXCEPTION 'assert_failed[A11-8a]: timeline functions must have fixed search_path (goal_chat, core, pg_temp)';
    END IF;
    SELECT count(*) INTO v
    FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    JOIN pg_roles r ON r.oid = p.proowner
    WHERE n.nspname = 'goal_chat'
      AND p.proname = 'append_discussion_timeline_entry'
      AND p.prosecdef
      AND r.rolname = 'aipm_timeline_fn'
      AND NOT r.rolcanlogin AND NOT r.rolsuper;
    IF v <> 1 THEN
        RAISE EXCEPTION 'assert_failed[A11-8b]: append function owner/SECURITY DEFINER mismatch';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
                WHERE n.nspname = 'goal_chat'
                  AND p.proname IN ('append_discussion_timeline_entry',
                                    'enforce_timeline_entry_strict_append',
                                    'enforce_discussion_next_sequence_monotonic')
                  AND (p.prosrc LIKE '%timeline_allocated%' OR p.prosrc LIKE '%current_setting(%')) THEN
        RAISE EXCEPTION 'assert_failed[A11-8c]: timeline functions must not depend on caller-settable GUC';
    END IF;
    -- A11-9 aipm_timeline_fn 具备 append/守卫运行所需最小对象权限（缺任一即失败）
    IF NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'INSERT')
       OR NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'SELECT')
       OR NOT has_column_privilege('aipm_timeline_fn', 'goal_chat.goal_discussion', 'next_sequence', 'UPDATE')
       OR NOT has_column_privilege('aipm_timeline_fn', 'goal_chat.subject_discussion', 'next_sequence', 'UPDATE')
       OR NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.goal_chat', 'SELECT')
       OR NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.subject', 'SELECT')
       OR NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.goal_discussion', 'SELECT')
       OR NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.subject_discussion', 'SELECT')
       OR NOT has_column_privilege('aipm_timeline_fn', 'goal_chat.goal_chat', 'id', 'UPDATE')
       OR NOT has_column_privilege('aipm_timeline_fn', 'goal_chat.subject', 'id', 'UPDATE') THEN
        RAISE EXCEPTION 'assert_failed[A11-9]: aipm_timeline_fn lacks required minimal object privileges';
    END IF;
    -- A11-10 aipm_timeline_fn 无 Entry UPDATE/DELETE/TRUNCATE、无 schema CREATE
    IF has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'UPDATE')
       OR has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'DELETE')
       OR has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'TRUNCATE')
       OR has_schema_privilege('aipm_timeline_fn', 'goal_chat', 'CREATE') THEN
        RAISE EXCEPTION 'assert_failed[A11-10]: aipm_timeline_fn has excess privilege';
    END IF;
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

-- D-5 inactive / 分诊结果分布、完整快照与授权来源核对（应返回 0 行异常）
SELECT s.id, s.status, s.abolished_at, t.outcome, t.decided_at, t.decided_by, t.migration_batch
FROM goal_chat.subject s
LEFT JOIN goal_chat.subject_legacy_triage_effective t ON t.subject_id = s.id
LEFT JOIN goal_chat.subject_triage_batch b ON b.batch_id = t.migration_batch AND b.tenant_id = s.tenant_id
LEFT JOIN goal_chat.subject_triage_owner_decision_effective d ON d.decision_id = b.authorization_ref
WHERE s.status = 'inactive'
   OR (s.status = 'abolished' AND (t.outcome IS DISTINCT FROM 'abolished' OR s.abolished_at IS DISTINCT FROM t.decided_at))
   OR (s.status = 'legacy_inactive' AND (t.outcome IS DISTINCT FROM 'legacy_inactive' OR s.abolished_at IS NOT NULL))
   OR (s.status IN ('abolished','legacy_inactive')
       AND (NOT goal_chat.subject_triage_snapshot_matches_poststatus(s, t)
            OR d.decision_id IS NULL
            OR d.tenant_id <> s.tenant_id
            OR (t.decided_by <> d.owner_principal_id
                AND NOT EXISTS (SELECT 1 FROM goal_chat.subject_triage_decision_delegate dd
                                 WHERE dd.decision_id = d.decision_id AND dd.principal_id = t.decided_by))));

-- D-6 Output owner 与迁移前快照对比（迁移前在同一库执行并把结果留档）
SELECT md5(COALESCE(string_agg(tenant_id::text||':'||goal_chat_id::text||':'||id::text, ',' ORDER BY id), '')) AS output_owner_sig_after
FROM goal_chat.output;

-- D-7 B3 严格追加 / 不可变性 / 能力隔离对象在位检查（应返回 0 行）
SELECT 'missing_strict_append_function' AS check_item, count(*) AS violations
FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'goal_chat' AND p.proname = 'append_discussion_timeline_entry'
UNION ALL
SELECT 'append_function_wrong_owner_or_search_path', count(*)
FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
JOIN pg_roles r ON r.oid = p.proowner
WHERE n.nspname = 'goal_chat' AND p.proname = 'append_discussion_timeline_entry'
  AND (r.rolname <> 'aipm_timeline_fn' OR r.rolcanlogin OR r.rolsuper
       OR NOT EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c LIKE 'search_path=%'))
UNION ALL
SELECT 'timeline_fn_role_unsafe', count(*)
FROM pg_roles
WHERE rolname = 'aipm_timeline_fn'
  AND (rolcanlogin OR rolsuper OR rolcreatedb OR rolcreaterole OR rolbypassrls)
UNION ALL
SELECT 'app_member_of_timeline_fn', count(*)
FROM pg_auth_members m
JOIN pg_roles granted ON granted.oid = m.roleid
JOIN pg_roles member ON member.oid = m.member
WHERE granted.rolname = 'aipm_timeline_fn'
  AND member.rolname IN ('aipm_app', 'aipm_triage_verifier', 'aipm_triage_authorizer')
UNION ALL
SELECT 'missing_strict_append_trigger', count(*)
FROM pg_trigger t JOIN pg_class c ON c.oid = t.tgrelid JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'goal_chat' AND c.relname = 'discussion_timeline_entry'
  AND t.tgname = 'trg_timeline_entry_strict_append'
UNION ALL
SELECT 'missing_next_sequence_guard', count(*)
FROM pg_trigger t JOIN pg_class c ON c.oid = t.tgrelid JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'goal_chat'
  AND c.relname IN ('goal_discussion', 'subject_discussion')
  AND t.tgname IN ('trg_goal_discussion_next_sequence_guard',
                   'trg_subject_discussion_next_sequence_guard')
  AND t.tgenabled = 'O'
UNION ALL
SELECT 'app_has_direct_entry_write', count(*)
FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'goal_chat' AND c.relname = 'discussion_timeline_entry'
  AND (has_table_privilege('aipm_app', c.oid, 'INSERT')
    OR has_table_privilege('aipm_app', c.oid, 'UPDATE')
    OR has_table_privilege('aipm_app', c.oid, 'DELETE')
    OR has_table_privilege('aipm_app', c.oid, 'TRUNCATE'))
UNION ALL
SELECT 'app_has_next_sequence_update', count(*)
FROM (SELECT 1) s
WHERE has_column_privilege('aipm_app', 'goal_chat.goal_discussion', 'next_sequence', 'UPDATE')
   OR has_column_privilege('aipm_app', 'goal_chat.subject_discussion', 'next_sequence', 'UPDATE')
   OR has_table_privilege('aipm_app', 'goal_chat.goal_discussion', 'UPDATE')
   OR has_table_privilege('aipm_app', 'goal_chat.subject_discussion', 'UPDATE')
UNION ALL
-- 修订轮 5（B3-1）：schema USAGE 闭环与 catalog/ACL 断言（全部应返回 0）
SELECT 'timeline_fn_missing_schema_usage', count(*)
FROM (SELECT 1) s
WHERE NOT has_schema_privilege('aipm_timeline_fn', 'goal_chat', 'USAGE')
   OR NOT has_schema_privilege('aipm_timeline_fn', 'core', 'USAGE')
UNION ALL
SELECT 'timeline_fn_member_of_runtime_or_public', count(*)
FROM pg_auth_members m
JOIN pg_roles granted ON granted.oid = m.roleid
JOIN pg_roles member ON member.oid = m.member
WHERE granted.rolname = 'aipm_timeline_fn'
  AND (member.rolname IN ('aipm_app', 'aipm_triage_verifier', 'aipm_triage_authorizer')
       OR m.member = 0)
UNION ALL
SELECT 'runtime_role_can_set_role_to_timeline_fn', count(*)
FROM (SELECT 1) s
WHERE pg_has_role('aipm_app', 'aipm_timeline_fn', 'MEMBER')
   OR pg_has_role('aipm_triage_verifier', 'aipm_timeline_fn', 'MEMBER')
   OR pg_has_role('aipm_triage_authorizer', 'aipm_timeline_fn', 'MEMBER')
UNION ALL
SELECT 'app_missing_append_execute', count(*)
FROM (SELECT 1) s
WHERE NOT has_function_privilege('aipm_app',
    'goal_chat.append_discussion_timeline_entry(uuid,uuid,text,uuid,text,uuid,uuid,uuid)', 'EXECUTE')
UNION ALL
SELECT 'append_function_not_security_definer_or_owner_mismatch', count(*)
FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace JOIN pg_roles r ON r.oid = p.proowner
WHERE n.nspname = 'goal_chat' AND p.proname = 'append_discussion_timeline_entry'
  AND (NOT p.prosecdef OR r.rolname <> 'aipm_timeline_fn'
       OR EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c LIKE 'search_path=%' AND c !~ '^search_path=\s*goal_chat\s*,\s*core\s*,\s*pg_temp\s*$')
       OR NOT EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c ~ '^search_path=\s*goal_chat\s*,\s*core\s*,\s*pg_temp\s*$'))
UNION ALL
SELECT 'timeline_function_missing_fixed_search_path', count(*)
FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'goal_chat'
  AND p.proname IN ('append_discussion_timeline_entry',
                    'enforce_timeline_entry_strict_append',
                    'enforce_discussion_next_sequence_monotonic')
  AND NOT EXISTS (SELECT 1 FROM unnest(p.proconfig) c WHERE c ~ '^search_path=\s*goal_chat\s*,\s*core\s*,\s*pg_temp\s*$')
UNION ALL
SELECT 'timeline_function_depends_on_forbidden_guc', count(*)
FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'goal_chat'
  AND p.proname IN ('append_discussion_timeline_entry',
                    'enforce_timeline_entry_strict_append',
                    'enforce_discussion_next_sequence_monotonic')
  AND (p.prosrc LIKE '%timeline_allocated%' OR p.prosrc LIKE '%current_setting(%')
UNION ALL
SELECT 'timeline_fn_missing_minimal_object_privileges', count(*)
FROM (SELECT 1) s
WHERE NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'INSERT')
   OR NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'SELECT')
   OR NOT has_column_privilege('aipm_timeline_fn', 'goal_chat.goal_discussion', 'next_sequence', 'UPDATE')
   OR NOT has_column_privilege('aipm_timeline_fn', 'goal_chat.subject_discussion', 'next_sequence', 'UPDATE')
   OR NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.goal_chat', 'SELECT')
   OR NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.subject', 'SELECT')
   OR NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.goal_discussion', 'SELECT')
   OR NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.subject_discussion', 'SELECT')
   OR NOT has_column_privilege('aipm_timeline_fn', 'goal_chat.goal_chat', 'id', 'UPDATE')
   OR NOT has_column_privilege('aipm_timeline_fn', 'goal_chat.subject', 'id', 'UPDATE')
UNION ALL
SELECT 'timeline_fn_has_excess_privileges', count(*)
FROM (SELECT 1) s
WHERE has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'UPDATE')
   OR has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'DELETE')
   OR has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'TRUNCATE')
   OR has_schema_privilege('aipm_timeline_fn', 'goal_chat', 'CREATE');
```

---

## 5. 顺序依赖核对表（B1 验收：不存在先使用后创建）

| 对象 | 创建位置 | 首次使用位置 | 核对 |
|---|---|---|---|
| 能力角色 `aipm_migrator/app/triage_verifier/triage_authorizer/timeline_fn` | 部署前置（0087 前 DBA bootstrap） | 0087 §1.0 校验（含 timeline_fn NOLOGIN/非特权/非 app 成员）+ 0087 §1.10 GRANT/REVOKE + 0088 S9-5 表权限与函数所有权 | 先建后用 ✅ |
| `subject_triage_owner_decision` / `_revocation` / `_delegate` / `_batch` / `_batch_closure` / `subject_legacy_triage` + 视图 + 受控函数 | 迁移 0087 §1 | 0087 §2 runbook；0088 S0 G-2 / S2 / S3-5 / S3-7 / S12 A7/A10 | 先建后用 ✅ |
| `subject_triage_snapshot*` 摘要/逐字段比较函数 | 迁移 0087 §1.8 | 0087 §1.9 视图、§1.11.5；0088 S0 G-2 / S3-7 / S12 A7；§4 D-5 | 先建后用 ✅ |
| `goal_chat.goal_discussion` | 0088 S1-1 | S2 回填 / S4 entry FK / S5 execution FK / S6 output FK / S7 goal_chat FK | ✅ |
| `goal_chat.subject_discussion` | 0088 S1-2 | S2 回填 / S3-9 subject 回填 / S4 message FK / S5 execution FK / S6 output FK | ✅ |
| `goal_chat.subject_legacy_root` | 0088 S1-3 | S3-3 `fk_subject_legacy_root`（列全 NULL 通过）→ S3-5 写入（先于 S3-10 引用） | ✅ |
| activation/refresh legacy 表 | 0088 S1-4 | S3-6 复制/删除 | ✅ |
| `discussion_timeline_entry` + 唯一索引 | 0088 S1-5 | S4-3 插入（S4-5 之后建序列守卫触发器 S9） | ✅ |
| `context_reference` | 0088 S1-6 | S1-7 反向 FK / 索引（运行期写入）；迁移期无历史行 | ✅ |
| `subject.derived_from_subject_id`（新名） | 0088 S3-1 RENAME | S3-3 CHECK、S3-5 root 判定、S3-10 子行改指、S8 删除判定 | ✅ |
| `subject.legacy_root_subject_id` 列 | 0088 S1-8 ADD COLUMN | S3-3 FK、S3-10 写入 | ✅ |
| `subject.abolished_at` 列 | 0088 S1-8 ADD COLUMN | S3-7 写入、S3-8 形状 CHECK | ✅ |
| `subject.subject_discussion_id` 列 | 0088 S1-8 ADD COLUMN | S3-9 回填、S8-1 NOT NULL/UNIQUE/FK | ✅ |
| `subject` 新状态 CHECK | 0088 S3-8（旧 CHECK 在 S3-4 删除之后） | 之后所有写入 | ✅ |
| `subject_discussion_id` NOT NULL / 恰一 FK | 0088 S8-1（root 在 S8 删除之后） | — | ✅ |
| `message.timeline_discussion_kind/id`、`timeline_entry_id` 列 | 0088 S1-8 | S4-4 回填、S4-6 约束、S5-2/S5-3/S5-6 引用 | ✅ |
| `message.uq_message_sequence` 删除 | 0088 S4-1（重编号 S4-4 之前） | — | ✅ |
| `execution.source_discussion_kind/id` 列 | 0088 S1-8 | S5 回填与约束 | ✅ |
| `execution.uq_execution_reply_binding` 新约束 | 0088 S5-3 | S5-6 message reply FK | ✅ |
| `message.uq_message_source_binding` 新约束 | 0088 S5-2（旧 FK 拆除后） | S5-3 execution source FK | ✅ |
| `output` provenance 列/FK | 0088 S1-8 列 → S6 回填 → S6 约束 | — | ✅ |
| `goal_chat.goal_discussion_id` 列 | 0088 S1-8 | S7 回填 + S7 NOT NULL/UNIQUE/FK | ✅ |
| `goal_chat.current_subject_id` 删除 | 0088 S7（S8 删除 root 之前） | — | ✅ |
| root 行删除 | 0088 S8（message/execution/output/current_subject/activation/refresh/子行引用全部解除之后） | — | ✅ |
| `append_discussion_timeline_entry` + 严格追加/不可变/单调/能力守卫触发器 + 函数所有权（owner=aipm_timeline_fn）与权限收敛 | 0088 S9（历史 entry 插入 S4-3 与 next_sequence 回填 S4-5 之后） | 函数/触发器在 S9-5 后由运行期调用；S12 A11 复核所有权与权限 | ✅ |
| PM-10 / PM-10-B 触发器 | 0088 S10（状态改判 S3-7 之后） | 运行期写入 | ✅ |
| `main_conversation` DROP 与阶段 A 记录函数 DROP | 0088 S11（message/execution 旧 FK 拆除之后） | — | ✅ |
| 事务尾断言（含 A7/A10 授权与快照复核） | 0088 S12（全部 DDL/DML 之后） | COMMIT 前 | ✅ |

## Owner-authorized migration number update — 2026-12-28

The original candidate numbering 0084/0085 is superseded because those migration slots were occupied on current `ai-pm/master` by DEV-TASK-181. The Owner explicitly authorized the DEV-TASK-176 sequence update: **0087 = inactive Subject triage preparation; 0088 = formal HCI-01 V0.4 migration**. The executable SQL references and internal target-migration checks above use 0087/0088. No domain semantics, table design, data mapping, authorization rules or transaction behavior are changed by this numbering update. The repository document filename is retained for link stability; it is not the SQL migration filename.
