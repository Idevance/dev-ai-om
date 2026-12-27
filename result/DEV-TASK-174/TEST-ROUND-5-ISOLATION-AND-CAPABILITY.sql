-- DEV-TASK-174 修订轮 5 可执行 PostgreSQL 测试脚本（单会话/权限/隔离拒绝部分）
-- 状态：**已定义、尚未执行**（修订轮 5 未连接任何数据库；必须由后续 Backend 实现任务在隔离测试 PostgreSQL 上执行）
--
-- 环境前置条件（不满足时不要执行，不得把未执行写成通过）：
--   1) 隔离测试库（非生产、非共享开发库），已按顺序应用 0076–0083 旧 schema + 0084 阶段 A；且存在至少一个
--      status='inactive' 的 subject fixture、一个有效 validated Owner decision（purpose='v04_inactive_triage',
--      target_migration='0085_goal_chat_v04_discussion_model'）、一个由该 decision 开出的 batch，以及一个
--      active 的 goal_chat + goal_discussion + subject_discussion fixture。
--   2) 已创建 5 个角色（aipm_migrator/aipm_app/aipm_triage_verifier/aipm_triage_authorizer/aipm_timeline_fn）
--      且 aipm_timeline_fn 已由 0085 S9 建立权限；本文件 A 段可在 0085 之前运行（隔离拒绝），B/C/D 段需 0085 已应用。
--   3) 运行本文件的连接：管理员/部署 bootstrap 角色（用于 catalog 检查与管理员边界负向构造）；
--      运行期拒绝用例通过 psql `\connect :VERIFIER_DSN / :AUTHORIZER_DSN / :APP_DSN` 切换为真实普通角色。
--   4) 提供的 psql 变量（由 TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh 从环境变量传入）：
--      tenant_id, owner_id, subject_id, goal_chat_id, goal_discussion_id,
--      subject_discussion_id, batch_id, decision_id, verifier_dsn, authorizer_dsn, app_dsn
--      注意：DSN 变量为 conninfo 字符串（host=... port=... dbname=... user=... password=...）。
--   5) 信任边界：本文件中的「管理员边界」段落使用管理员/表属主权限构造负向条件或 REVOKE/GRANT 恢复权限；
--      它们证明权限断言与失败检测能力，不冒充普通角色隔离证据；超级用户可绕过一切，不声称防御超级用户。
--
-- 覆盖：BT-ISO-04/05/06（REPEATABLE READ / SERIALIZABLE 受控入口拒绝；零业务写入）、
--       BT-CAP-07/08/09/10（统一函数成功路径、直接 INSERT/UPDATE、旧 GUC、SET ROLE 拒绝）、
--       BT-CAP-11/12（缺少 schema USAGE / 移除必要权限的断言检出与恢复；管理员边界）
-- 并发双事务场景（BT-ISO-01/02/03/07/08）见 TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh。

\set ON_ERROR_STOP on

SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);

\echo '=== Section 0: 前提检查（管理员） ==='
DO $$
DECLARE
    v_missing text;
BEGIN
    SELECT string_agg(r, ',') INTO v_missing
    FROM unnest(ARRAY['aipm_migrator','aipm_app','aipm_triage_verifier','aipm_triage_authorizer','aipm_timeline_fn']) r
    WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r);
    IF v_missing IS NOT NULL THEN
        RAISE EXCEPTION 'prerequisite_missing_roles: %', v_missing;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM goal_chat.subject
                    WHERE id = current_setting('test.subject_id')::uuid
                      AND tenant_id = current_setting('test.tenant_id')::uuid
                      AND status = 'inactive') THEN
        RAISE EXCEPTION 'prerequisite_missing_inactive_subject_fixture';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM goal_chat.subject_triage_owner_decision
                    WHERE decision_id = current_setting('test.decision_id')::uuid) THEN
        RAISE EXCEPTION 'prerequisite_missing_decision_fixture';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM goal_chat.subject_triage_batch
                    WHERE batch_id = current_setting('test.batch_id')) THEN
        RAISE EXCEPTION 'prerequisite_missing_batch_fixture';
    END IF;
END $$;

-- ============================================================================
-- Section A: B2-1 隔离级别拒绝（真实运行期角色；含事务隔离实际值核对）
--   所有被拒调用必须在第一条执行语句（assert_triage_transaction_isolation）抛错，零业务写入。
-- ============================================================================
\echo '=== Section A: BT-ISO-04/05/06 隔离级别拒绝（REPEATABLE READ / SERIALIZABLE） ==='
\connect :verifier_dsn
SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);
-- A1: REPEATABLE READ 下 revoke_owner_decision 被拒（BT-ISO-04）
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT current_setting('transaction_isolation') AS iso \gset
\if :{?iso}
\else
  \echo 'FAIL: cannot read transaction_isolation'
  \quit 1
\endif
SELECT (:'iso' = 'repeatable read') AS iso_ok \gset
\if :iso_ok
\else
  \echo 'FAIL: session not in REPEATABLE READ'
  \quit 1
\endif
SELECT set_config('app.owner_principal_id', current_setting('test.owner_id'), true);
DO $$
DECLARE v_state text; v_msg text;
BEGIN
    BEGIN
        PERFORM goal_chat.revoke_owner_decision(current_setting('test.decision_id')::uuid, 'rr reject');
        RAISE EXCEPTION 'assert_failed: revoke accepted under REPEATABLE READ';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'assert_failed:%' THEN RAISE; END IF;
        IF v_state <> 'P0001' OR v_msg NOT LIKE 'triage_transaction_isolation_unsupported%' THEN
            RAISE EXCEPTION 'assert_failed: wrong error under RR revoke: % %', v_state, v_msg;
        END IF;
    END;
END $$;
SELECT count(*) AS revocations_after_rr_revoke FROM goal_chat.subject_triage_authorization_revocation
 WHERE decision_id = current_setting('test.decision_id')::uuid \gset
SELECT (:revocations_after_rr_revoke = 0) AS zero_ok \gset
\if :zero_ok
\else
  \echo 'FAIL BT-ISO-04: RR revoke wrote a revocation row'
  \quit 1
\endif
ROLLBACK;

-- A2: REPEATABLE READ 下 record_owner_decision_verification 被拒（BT-ISO-04/05/06）
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT set_config('app.owner_principal_id', current_setting('test.owner_id'), true);
DO $$
DECLARE v_state text; v_msg text;
BEGIN
    BEGIN
        PERFORM goal_chat.record_owner_decision_verification(
            gen_random_uuid(), current_setting('test.tenant_id')::uuid,
            'test://rr', 'deadbeef', repeat('0', 64),
            current_setting('test.owner_id')::uuid, 'rr reject');
        RAISE EXCEPTION 'assert_failed: record verification accepted under REPEATABLE READ';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'assert_failed:%' THEN RAISE; END IF;
        IF v_state <> 'P0001' OR v_msg NOT LIKE 'triage_transaction_isolation_unsupported%' THEN
            RAISE EXCEPTION 'assert_failed: wrong error under RR verification: % %', v_state, v_msg;
        END IF;
    END;
END $$;
-- BT-ISO-05 验证：即使撤销事务先提交（此处以已提交撤销的环境另测），RR 下入口仍先因隔离级别拒绝；
-- 断言本次调用前后 decision 行数不变（零写入）
SELECT count(*) AS decisions_after_rr FROM goal_chat.subject_triage_owner_decision
 WHERE decision_id = current_setting('test.decision_id')::uuid \gset
SELECT (:decisions_after_rr = 1) AS one_ok \gset
\if :one_ok
\else
  \echo 'FAIL: RR verification wrote unexpected rows'
  \quit 1
\endif
ROLLBACK;

\connect :authorizer_dsn
SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);
-- A3: REPEATABLE READ 下 open_triage_batch / close_triage_batch / record_subject_legacy_triage 均被拒（BT-ISO-04）
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT set_config('app.owner_principal_id', current_setting('test.owner_id'), true);
DO $$
DECLARE
    v_state text; v_msg text;
    v_ledger_before bigint;
    v_ledger_after  bigint;
    v_batch_before  bigint;
    v_closure_before bigint;
BEGIN
    SELECT count(*) INTO v_ledger_before FROM goal_chat.subject_legacy_triage
     WHERE subject_id = current_setting('test.subject_id')::uuid;
    BEGIN
        PERFORM goal_chat.open_triage_batch(current_setting('test.batch_id') || '-rr-should-not-exist',
                                            current_setting('test.decision_id')::uuid);
        RAISE EXCEPTION 'assert_failed: open_triage_batch accepted under REPEATABLE READ';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'assert_failed:%' THEN RAISE; END IF;
        IF v_state <> 'P0001' OR v_msg NOT LIKE 'triage_transaction_isolation_unsupported%' THEN
            RAISE EXCEPTION 'assert_failed: wrong error under RR open_batch: % %', v_state, v_msg;
        END IF;
    END;
    BEGIN
        PERFORM goal_chat.close_triage_batch(current_setting('test.batch_id'), 'rr reject');
        RAISE EXCEPTION 'assert_failed: close_triage_batch accepted under REPEATABLE READ';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'assert_failed:%' THEN RAISE; END IF;
        IF v_state <> 'P0001' OR v_msg NOT LIKE 'triage_transaction_isolation_unsupported%' THEN
            RAISE EXCEPTION 'assert_failed: wrong error under RR close_batch: % %', v_state, v_msg;
        END IF;
    END;
    BEGIN
        PERFORM goal_chat.record_subject_legacy_triage(
            current_setting('test.subject_id')::uuid, 'legacy_inactive', now(), 'rr reject',
            current_setting('test.batch_id'));
        RAISE EXCEPTION 'assert_failed: triage accepted under REPEATABLE READ';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'assert_failed:%' THEN RAISE; END IF;
        IF v_state <> 'P0001' OR v_msg NOT LIKE 'triage_transaction_isolation_unsupported%' THEN
            RAISE EXCEPTION 'assert_failed: wrong error under RR triage: % %', v_state, v_msg;
        END IF;
    END;
    SELECT count(*) INTO v_ledger_after FROM goal_chat.subject_legacy_triage
     WHERE subject_id = current_setting('test.subject_id')::uuid;
    SELECT count(*) INTO v_batch_before FROM goal_chat.subject_triage_batch
     WHERE batch_id = current_setting('test.batch_id') || '-rr-should-not-exist';
    SELECT count(*) INTO v_closure_before FROM goal_chat.subject_triage_batch_closure
     WHERE batch_id = current_setting('test.batch_id');
    IF v_ledger_after <> v_ledger_before OR v_batch_before <> 0 OR v_closure_before <> 0 THEN
        RAISE EXCEPTION 'assert_failed: RR rejected calls left business rows (ledger %->%, batch %, closure %)',
            v_ledger_before, v_ledger_after, v_batch_before, v_closure_before;
    END IF;
END $$;
ROLLBACK;

-- A4: SERIALIZABLE 下全部受控入口按策略拒绝（BT-ISO-06；仅支持 READ COMMITTED）
\connect :authorizer_dsn
SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);
BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT set_config('app.owner_principal_id', current_setting('test.owner_id'), true);
DO $$
DECLARE v_state text; v_msg text;
BEGIN
    BEGIN
        PERFORM goal_chat.record_subject_legacy_triage(
            current_setting('test.subject_id')::uuid, 'legacy_inactive', now(), 'serializable reject',
            current_setting('test.batch_id'));
        RAISE EXCEPTION 'assert_failed: triage accepted under SERIALIZABLE';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'assert_failed:%' THEN RAISE; END IF;
        IF v_state <> 'P0001' OR v_msg NOT LIKE 'triage_transaction_isolation_unsupported%' THEN
            RAISE EXCEPTION 'assert_failed: wrong error under SERIALIZABLE triage: % %', v_state, v_msg;
        END IF;
    END;
    BEGIN
        PERFORM goal_chat.close_triage_batch(current_setting('test.batch_id'), 'serializable reject');
        RAISE EXCEPTION 'assert_failed: close accepted under SERIALIZABLE';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'assert_failed:%' THEN RAISE; END IF;
        IF v_state <> 'P0001' OR v_msg NOT LIKE 'triage_transaction_isolation_unsupported%' THEN
            RAISE EXCEPTION 'assert_failed: wrong error under SERIALIZABLE close: % %', v_state, v_msg;
        END IF;
    END;
    BEGIN
        PERFORM goal_chat.open_triage_batch(current_setting('test.batch_id') || '-ser-should-not-exist',
                                            current_setting('test.decision_id')::uuid);
        RAISE EXCEPTION 'assert_failed: open accepted under SERIALIZABLE';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'assert_failed:%' THEN RAISE; END IF;
        IF v_state <> 'P0001' OR v_msg NOT LIKE 'triage_transaction_isolation_unsupported%' THEN
            RAISE EXCEPTION 'assert_failed: wrong error under SERIALIZABLE open: % %', v_state, v_msg;
        END IF;
    END;
END $$;
ROLLBACK;
\connect :verifier_dsn
SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);
BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT set_config('app.owner_principal_id', current_setting('test.owner_id'), true);
DO $$
DECLARE v_state text; v_msg text;
BEGIN
    BEGIN
        PERFORM goal_chat.revoke_owner_decision(current_setting('test.decision_id')::uuid, 'serializable reject');
        RAISE EXCEPTION 'assert_failed: revoke accepted under SERIALIZABLE';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'assert_failed:%' THEN RAISE; END IF;
        IF v_state <> 'P0001' OR v_msg NOT LIKE 'triage_transaction_isolation_unsupported%' THEN
            RAISE EXCEPTION 'assert_failed: wrong error under SERIALIZABLE revoke: % %', v_state, v_msg;
        END IF;
    END;
    BEGIN
        PERFORM goal_chat.record_owner_decision_verification(
            gen_random_uuid(), current_setting('test.tenant_id')::uuid,
            'test://ser', 'deadbeef', repeat('0', 64),
            current_setting('test.owner_id')::uuid, 'serializable reject');
        RAISE EXCEPTION 'assert_failed: verification accepted under SERIALIZABLE';
    EXCEPTION WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;
        IF v_msg LIKE 'assert_failed:%' THEN RAISE; END IF;
        IF v_state <> 'P0001' OR v_msg NOT LIKE 'triage_transaction_isolation_unsupported%' THEN
            RAISE EXCEPTION 'assert_failed: wrong error under SERIALIZABLE verification: % %', v_state, v_msg;
        END IF;
    END;
END $$;
ROLLBACK;

-- ============================================================================
-- Section B: B3-1 schema USAGE 与权限闭环（catalog/ACL 断言 + 管理员边界负向）
--   需 0085 已应用；基于真实 pg_catalog / ACL 状态，不比较迁移脚本字符串。
-- ============================================================================
\connect :admin_dsn
SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);
\echo '=== Section B: BT-CAP-06/07/09/11/12 catalog/ACL 断言（管理员） ==='
DO $$
DECLARE
    v_role record;
    v_bad  bigint;
BEGIN
    SELECT rolcanlogin, rolsuper, rolcreatedb, rolcreaterole, rolbypassrls, rolreplication
      INTO v_role FROM pg_roles WHERE rolname = 'aipm_timeline_fn';
    IF NOT FOUND OR v_role.rolcanlogin OR v_role.rolsuper OR v_role.rolcreatedb
       OR v_role.rolcreaterole OR v_role.rolbypassrls OR v_role.rolreplication THEN
        RAISE EXCEPTION 'assert_failed[A11-1]: aipm_timeline_fn missing or not NOLOGIN non-privileged';
    END IF;
    IF NOT has_schema_privilege('aipm_timeline_fn', 'goal_chat', 'USAGE')
       OR NOT has_schema_privilege('aipm_timeline_fn', 'core', 'USAGE') THEN
        RAISE EXCEPTION 'assert_failed[A11-2]: aipm_timeline_fn lacks USAGE on goal_chat/core schema';
    END IF;
    SELECT count(*) INTO v_bad FROM pg_auth_members m
      JOIN pg_roles granted ON granted.oid = m.roleid
      JOIN pg_roles member ON member.oid = m.member
     WHERE granted.rolname = 'aipm_timeline_fn'
       AND (member.rolname IN ('aipm_app', 'aipm_triage_verifier', 'aipm_triage_authorizer')
            OR m.member = 0);
    IF v_bad <> 0 OR pg_has_role('aipm_app', 'aipm_timeline_fn', 'MEMBER')
       OR pg_has_role('aipm_triage_verifier', 'aipm_timeline_fn', 'MEMBER')
       OR pg_has_role('aipm_triage_authorizer', 'aipm_timeline_fn', 'MEMBER') THEN
        RAISE EXCEPTION 'assert_failed[A11-3/4]: runtime/triage role can SET ROLE to aipm_timeline_fn';
    END IF;
    IF has_table_privilege('aipm_app', 'goal_chat.discussion_timeline_entry', 'INSERT')
       OR has_table_privilege('aipm_app', 'goal_chat.discussion_timeline_entry', 'UPDATE')
       OR has_table_privilege('aipm_app', 'goal_chat.discussion_timeline_entry', 'DELETE')
       OR has_table_privilege('aipm_app', 'goal_chat.discussion_timeline_entry', 'TRUNCATE') THEN
        RAISE EXCEPTION 'assert_failed[A11-5]: aipm_app retains direct timeline entry write privilege';
    END IF;
    IF has_column_privilege('aipm_app', 'goal_chat.goal_discussion', 'next_sequence', 'UPDATE')
       OR has_column_privilege('aipm_app', 'goal_chat.subject_discussion', 'next_sequence', 'UPDATE')
       OR has_table_privilege('aipm_app', 'goal_chat.goal_discussion', 'UPDATE')
       OR has_table_privilege('aipm_app', 'goal_chat.subject_discussion', 'UPDATE') THEN
        RAISE EXCEPTION 'assert_failed[A11-6]: aipm_app retains next_sequence/table UPDATE privilege';
    END IF;
    IF NOT has_function_privilege('aipm_app',
        'goal_chat.append_discussion_timeline_entry(uuid,uuid,text,uuid,text,uuid,uuid,uuid)', 'EXECUTE') THEN
        RAISE EXCEPTION 'assert_failed[A11-7]: aipm_app cannot EXECUTE append_discussion_timeline_entry';
    END IF;
    SELECT count(*) INTO v_bad
      FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace JOIN pg_roles r ON r.oid = p.proowner
     WHERE n.nspname = 'goal_chat' AND p.proname = 'append_discussion_timeline_entry'
       AND p.prosecdef AND r.rolname = 'aipm_timeline_fn';
    IF v_bad <> 1 THEN
        RAISE EXCEPTION 'assert_failed[A11-8]: append function owner/SECURITY DEFINER mismatch';
    END IF;
    SELECT count(*) INTO v_bad
      FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
     WHERE n.nspname = 'goal_chat'
       AND p.proname IN ('append_discussion_timeline_entry','enforce_timeline_entry_strict_append',
                         'enforce_discussion_next_sequence_monotonic')
       AND (NOT EXISTS (SELECT 1 FROM unnest(p.proconfig) c
                         WHERE c ~ '^search_path=\s*goal_chat\s*,\s*core\s*,\s*pg_temp\s*$')
            OR p.prosrc LIKE '%timeline_allocated%' OR p.prosrc LIKE '%current_setting(%');
    IF v_bad <> 0 THEN
        RAISE EXCEPTION 'assert_failed[A11-8]: timeline function search_path/GUC dependency mismatch';
    END IF;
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
    IF has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'UPDATE')
       OR has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'DELETE')
       OR has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'TRUNCATE')
       OR has_schema_privilege('aipm_timeline_fn', 'goal_chat', 'CREATE') THEN
        RAISE EXCEPTION 'assert_failed[A11-10]: aipm_timeline_fn has excess privilege';
    END IF;
    RAISE NOTICE 'PASS BT-CAP-06/07 catalog/ACL assertions (A11 predicates)';
END $$;

-- ============================================================================
-- Section C: BT-CAP-07/08/09/10 以 aipm_app 真实角色执行
-- ============================================================================
\echo '=== Section C: aipm_app 能力隔离行为测试 ==='
\connect :app_dsn
SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);
SELECT current_user AS app_current_user \gset
SELECT (:'app_current_user' = 'aipm_app') AS role_ok \gset
\if :role_ok
\else
  \echo 'FAIL: app_dsn did not connect as aipm_app'
  \quit 1
\endif

-- C1: BT-CAP-07 统一追加函数成功（在事务内核对序号后 ROLLBACK，不留下 fixture 干扰）
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT next_sequence AS app_seq_before FROM goal_chat.goal_discussion
 WHERE id = current_setting('test.goal_discussion_id')::uuid \gset
SELECT (goal_chat.append_discussion_timeline_entry(
            current_setting('test.tenant_id')::uuid,
            current_setting('test.goal_chat_id')::uuid,
            'goal',
            current_setting('test.goal_discussion_id')::uuid,
            'message',
            gen_random_uuid(),
            gen_random_uuid(),
            NULL)).sequence AS app_seq_after \gset
SELECT (:app_seq_after = :app_seq_before + 1) AS append_seq_ok \gset
\if :append_seq_ok
  \echo 'PASS BT-CAP-07: aipm_app EXECUTE append_discussion_timeline_entry returned next_sequence+1'
\else
  \echo 'FAIL BT-CAP-07: append did not return next_sequence+1'
  \quit 1
\endif
SELECT (SELECT next_sequence FROM goal_chat.goal_discussion
         WHERE id = current_setting('test.goal_discussion_id')::uuid) = :app_seq_after AS next_seq_ok \gset
\if :next_seq_ok
\else
  \echo 'FAIL BT-CAP-07: next_sequence was not incremented atomically'
  \quit 1
\endif
ROLLBACK;

-- C2: BT-CAP-08 aipm_app 直接 INSERT entry 被拒绝（permission denied，SQLSTATE 42501）
\set ON_ERROR_STOP off
INSERT INTO goal_chat.discussion_timeline_entry
    (id, tenant_id, goal_chat_id, discussion_kind, discussion_id, goal_discussion_id,
     sequence, entry_kind, message_id)
VALUES (gen_random_uuid(), current_setting('test.tenant_id')::uuid,
        current_setting('test.goal_chat_id')::uuid, 'goal',
        current_setting('test.goal_discussion_id')::uuid,
        current_setting('test.goal_discussion_id')::uuid, 1, 'message', gen_random_uuid());
\set ON_ERROR_STOP on
\if :ERROR
  SELECT (:'SQLSTATE' = '42501') AS cap08_ok \gset
  \if :cap08_ok
    \echo 'PASS BT-CAP-08: direct INSERT denied (insufficient_privilege)'
  \else
    \echo 'FAIL BT-CAP-08: unexpected SQLSTATE ' :SQLSTATE
    \quit 1
  \endif
\else
  \echo 'FAIL BT-CAP-08: direct INSERT unexpectedly succeeded'
  \quit 1
\endif

-- C3: BT-CAP-09 aipm_app 直接 UPDATE next_sequence 被拒绝（goal_discussion 与 subject_discussion）
\set ON_ERROR_STOP off
UPDATE goal_chat.goal_discussion SET next_sequence = next_sequence + 1
 WHERE id = current_setting('test.goal_discussion_id')::uuid;
\set ON_ERROR_STOP on
\if :ERROR
  SELECT (:'SQLSTATE' = '42501') AS cap09a_ok \gset
  \if :cap09a_ok
  \else
    \echo 'FAIL BT-CAP-09: goal_discussion next_sequence update unexpected SQLSTATE ' :SQLSTATE
    \quit 1
  \endif
\else
  \echo 'FAIL BT-CAP-09: app directly updated goal_discussion.next_sequence'
  \quit 1
\endif
\set ON_ERROR_STOP off
UPDATE goal_chat.subject_discussion SET next_sequence = next_sequence + 1
 WHERE id = current_setting('test.subject_discussion_id')::uuid;
\set ON_ERROR_STOP on
\if :ERROR
  SELECT (:'SQLSTATE' = '42501') AS cap09b_ok \gset
  \if :cap09b_ok
    \echo 'PASS BT-CAP-09: direct next_sequence UPDATE denied on both discussions'
  \else
    \echo 'FAIL BT-CAP-09: subject_discussion update unexpected SQLSTATE ' :SQLSTATE
    \quit 1
  \endif
\else
  \echo 'FAIL BT-CAP-09: app directly updated subject_discussion.next_sequence'
  \quit 1
\endif

-- C4: BT-CAP-10 旧 GUC 无效 + app 不能 SET ROLE 到 aipm_timeline_fn
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT set_config('goal_chat.timeline_allocated', '1', true);
\set ON_ERROR_STOP off
INSERT INTO goal_chat.discussion_timeline_entry
    (id, tenant_id, goal_chat_id, discussion_kind, discussion_id, goal_discussion_id,
     sequence, entry_kind, message_id)
VALUES (gen_random_uuid(), current_setting('test.tenant_id')::uuid,
        current_setting('test.goal_chat_id')::uuid, 'goal',
        current_setting('test.goal_discussion_id')::uuid,
        current_setting('test.goal_discussion_id')::uuid, 1, 'message', gen_random_uuid());
\set ON_ERROR_STOP on
ROLLBACK;
\if :ERROR
  SELECT (:'SQLSTATE' = '42501') AS cap10_guc_ok \gset
  \if :cap10_guc_ok
    \echo 'PASS BT-CAP-10: legacy GUC does not bypass direct INSERT denial'
  \else
    \echo 'FAIL BT-CAP-10: unexpected SQLSTATE ' :SQLSTATE
    \quit 1
  \endif
\else
  \echo 'FAIL BT-CAP-10: legacy GUC bypassed denial'
  \quit 1
\endif
\set ON_ERROR_STOP off
SET ROLE aipm_timeline_fn;
\set ON_ERROR_STOP on
\if :ERROR
  SELECT (:'SQLSTATE' = '42501') AS cap10_role_ok \gset
  \if :cap10_role_ok
    \echo 'PASS BT-CAP-10: aipm_app cannot SET ROLE aipm_timeline_fn'
  \else
    \echo 'FAIL BT-CAP-10: SET ROLE unexpected SQLSTATE ' :SQLSTATE
    \quit 1
  \endif
\else
  \echo 'FAIL BT-CAP-10: aipm_app SET ROLE aipm_timeline_fn succeeded'
  \quit 1
\endif
RESET ROLE;

-- ============================================================================
-- Section D: BT-CAP-11/12 管理员信任边界 —— 缺 schema USAGE / 移除必要权限的检出与恢复
--   注意：本节 REVOKE/GRANT 为管理员边界操作；失败时脚本退出需由 .sh trap 或人工恢复 GRANT。
-- ============================================================================
\connect :admin_dsn
SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);
\echo '=== Section D: BT-CAP-11/12 权限断言检出与恢复（管理员信任边界） ==='
-- D1: 缺少 USAGE 时 has_schema_privilege / A11-2 谓词必须检出
REVOKE USAGE ON SCHEMA goal_chat FROM aipm_timeline_fn;
DO $$
DECLARE v_bad int;
BEGIN
    SELECT count(*) INTO v_bad FROM (SELECT 1) s
     WHERE NOT has_schema_privilege('aipm_timeline_fn', 'goal_chat', 'USAGE')
        OR NOT has_schema_privilege('aipm_timeline_fn', 'core', 'USAGE');
    IF v_bad <> 1 THEN
        RAISE EXCEPTION 'assert_failed BT-CAP-11: missing schema USAGE was not detected by catalog predicate';
    END IF;
    RAISE NOTICE 'PASS BT-CAP-11: missing USAGE detected by A11-2 catalog predicate (expect A11 assertion failure if 0085 re-run)';
END $$;
GRANT USAGE ON SCHEMA goal_chat TO aipm_timeline_fn;
-- 断言恢复
DO $$
BEGIN
    IF NOT has_schema_privilege('aipm_timeline_fn', 'goal_chat', 'USAGE')
       OR NOT has_schema_privilege('aipm_timeline_fn', 'core', 'USAGE') THEN
        RAISE EXCEPTION 'assert_failed BT-CAP-11 restore: schema USAGE not restored';
    END IF;
    RAISE NOTICE 'PASS BT-CAP-11 restore: schema USAGE restored';
END $$;

-- D2: 移除 fn 必要 INSERT 权限 → 权限断言/A11-9 检出失败；恢复后完整调用路径成功
REVOKE INSERT ON goal_chat.discussion_timeline_entry FROM aipm_timeline_fn;
DO $$
BEGIN
    IF has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'INSERT') THEN
        RAISE EXCEPTION 'assert_failed BT-CAP-12: revoked INSERT still reported held';
    END IF;
    RAISE NOTICE 'PASS BT-CAP-12 negative: A11-9 predicate would fail when fn INSERT is revoked';
END $$;
-- 用 app 验证调用确实失败（期望 insufficient_privilege / 错误）
\connect :app_dsn
SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);
\set ON_ERROR_STOP off
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT goal_chat.append_discussion_timeline_entry(
    current_setting('test.tenant_id')::uuid,
    current_setting('test.goal_chat_id')::uuid,
    'goal',
    current_setting('test.goal_discussion_id')::uuid,
    'message', gen_random_uuid(), gen_random_uuid(), NULL);
\set ON_ERROR_STOP on
\if :ERROR
  \echo 'PASS BT-CAP-12 negative: append fails after revoking fn INSERT (SQLSTATE ' :SQLSTATE ')'
  ROLLBACK;
\else
  \echo 'FAIL BT-CAP-12: append unexpectedly succeeded after revoking fn INSERT'
  ROLLBACK;
  \quit 1
\endif
\connect :admin_dsn
SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);
GRANT INSERT ON goal_chat.discussion_timeline_entry TO aipm_timeline_fn;
DO $$
BEGIN
    IF NOT has_table_privilege('aipm_timeline_fn', 'goal_chat.discussion_timeline_entry', 'INSERT') THEN
        RAISE EXCEPTION 'assert_failed BT-CAP-12 restore: INSERT not restored';
    END IF;
    RAISE NOTICE 'PASS BT-CAP-12 restore: fn INSERT restored';
END $$;
-- 恢复后完整调用路径成功
\connect :app_dsn
SELECT set_config('test.tenant_id', :'tenant_id', false);
SELECT set_config('test.owner_id', :'owner_id', false);
SELECT set_config('test.subject_id', :'subject_id', false);
SELECT set_config('test.goal_chat_id', :'goal_chat_id', false);
SELECT set_config('test.goal_discussion_id', :'goal_discussion_id', false);
SELECT set_config('test.subject_discussion_id', :'subject_discussion_id', false);
SELECT set_config('test.batch_id', :'batch_id', false);
SELECT set_config('test.decision_id', :'decision_id', false);
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT (goal_chat.append_discussion_timeline_entry(
            current_setting('test.tenant_id')::uuid,
            current_setting('test.goal_chat_id')::uuid,
            'goal',
            current_setting('test.goal_discussion_id')::uuid,
            'message', gen_random_uuid(), gen_random_uuid(), NULL)).sequence AS restored_seq \gset
SELECT (SELECT next_sequence FROM goal_chat.goal_discussion
         WHERE id = current_setting('test.goal_discussion_id')::uuid) = :restored_seq AS restored_ok \gset
\if :restored_ok
  \echo 'PASS BT-CAP-12 restore: append succeeds after restoring fn permissions'
\else
  \echo 'FAIL BT-CAP-12 restore: append did not return current next_sequence'
  \quit 1
\endif
ROLLBACK;

\echo '=== SQL script completed: all assertions in this file passed (must be reported as executed only after actual run) ==='