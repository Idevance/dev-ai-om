#!/usr/bin/env bash
# DEV-TASK-174 修订轮 5 可执行 PostgreSQL 测试驱动（并发双事务：BT-ISO-01/02/03/07/08）
# 状态：**已定义、尚未执行**（修订轮 5 未连接任何数据库、未执行迁移或测试）。
# 环境前置：隔离测试 PostgreSQL（非生产），已应用 0076–0083 旧 schema + 0084 阶段 A，存在 inactive subject fixture；
#   角色 aipm_migrator / aipm_app / aipm_triage_verifier / aipm_triage_authorizer / aipm_timeline_fn 已建立；
#   本脚本自身会通过 runtime 函数动态生成新的 decision 与 batch fixture（不依赖预置批次）。
#   管理员/超级用户仅用于 fixture 构造与只读验证（管理员信任边界，不声称防御超级用户）。
#
# 必需环境变量（DSN 建议使用 URI 形式：postgresql://user:pass@host:port/db）：
#   AIPM_TEST_ADMIN_DSN       管理员/部署 bootstrap 连接（读取校验）
#   AIPM_TEST_VERIFIER_DSN    aipm_triage_verifier 连接（record_owner_decision_verification / revoke）
#   AIPM_TEST_AUTHORIZER_DSN  aipm_triage_authorizer 连接（open/close batch / triage）
#   AIPM_TEST_APP_DSN         aipm_app 连接（可选，本脚本主要并发用例不使用）
#   AIPM_TEST_TENANT_ID       租户 uuid
#   AIPM_TEST_OWNER_PRINCIPAL_ID  有效 active human core.principal uuid（Owner）
#   AIPM_TEST_SUBJECT_ID      status='inactive' 的 subject fixture uuid
#   AIPM_TEST_MULTI_SUBJECT_IDS  可选：8 个不同 inactive subject uuid，逗号分隔（BT-ISO-07; 缺省跳过该子用例）
#   AIPM_TEST_MIGRATION_0085_SQL  可选：0085 可执行 SQL 文件路径（BT-ISO-08 G-2 验证；缺省跳过并打印 SKIP）
#   HOLD_SECONDS（默认 2.5）A 事务持锁时长；B 在 0.5s 后启动
#
# 说明：本脚本用独立 psql 会话（真实不同后端进程）模拟双事务；并发以显式 BEGIN ISOLATION LEVEL READ COMMITTED
#   + 持锁方背景会话 + 等待方前台会话来交错，并以台账/撤销/关闭实际行数与耗时验证数据库结果。
#   BT-ISO-04/05/06（REPEATABLE READ / SERIALIZABLE 拒绝）与 BT-CAP-07…12 在
#   TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sql 中执行。

set -uo pipefail

for v in AIPM_TEST_ADMIN_DSN AIPM_TEST_VERIFIER_DSN AIPM_TEST_AUTHORIZER_DSN AIPM_TEST_TENANT_ID \
         AIPM_TEST_OWNER_PRINCIPAL_ID AIPM_TEST_SUBJECT_ID; do
  if [ -z "${!v:-}" ]; then
    echo "SKIP/PREREQUISITE_MISSING: $v is not set; nothing was executed" >&2
    exit 2
  fi
done

ADMIN_DSN="$AIPM_TEST_ADMIN_DSN"
VERIFIER_DSN="$AIPM_TEST_VERIFIER_DSN"
AUTHORIZER_DSN="$AIPM_TEST_AUTHORIZER_DSN"
TENANT="$AIPM_TEST_TENANT_ID"
OWNER="$AIPM_TEST_OWNER_PRINCIPAL_ID"
SUBJECT="${AIPM_TEST_SUBJECT_ID}"
HOLD="${HOLD_SECONDS:-2.5}"
WAIT_START="0.5"
PSQL_BASE=(psql -X -At -v ON_ERROR_STOP=1)
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

uid() { (uuidgen 2>/dev/null || python3 -c 'import uuid;print(uuid.uuid4())') | tr 'A-Z' 'a-z'; }
now_utc() { date -u +%Y-%m-%dT%H:%M:%SZ; }

admin_sql() { "${PSQL_BASE[@]}" "$ADMIN_DSN" -c "$1"; }
ver_sql()   { "${PSQL_BASE[@]}" "$VERIFIER_DSN" -c "$1"; }
auth_sql()  { "${PSQL_BASE[@]}" "$AUTHORIZER_DSN" -c "$1"; }

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "PASS: $*"; }

# 生成新的有效 decision + batch；输出 "<decision_id> <batch_id>"
new_decision_and_batch() {
  local did bid sha ts
  did="$(uid)"; bid="t5-$(uid)"; sha="aed5$(uid | tr -d '-')$(uid | tr -d '-')"; ts="$(now_utc)"
  ver_sql "BEGIN ISOLATION LEVEL READ COMMITTED;
    SELECT set_config('app.owner_principal_id', '$OWNER', true);
    SELECT goal_chat.record_owner_decision_verification(
      '$did'::uuid, '$TENANT'::uuid, 'test://r5/$did',
      '0123456789abcdef0123456789abcdef01234567', '$sha',
      '$OWNER'::uuid, 'round5 test $bid') IS NOT NULL;
    COMMIT;" >/dev/null || fail "fixture: record_owner_decision_verification failed"
  auth_sql "BEGIN ISOLATION LEVEL READ COMMITTED;
    SELECT set_config('app.owner_principal_id', '$OWNER', true);
    SELECT goal_chat.open_triage_batch('$bid', '$did'::uuid) IS NOT NULL;
    COMMIT;" >/dev/null || fail "fixture: open_triage_batch failed"
  echo "$did $bid"
}

check_ledger_count() { # subject count
  admin_sql "SELECT count(*) FROM goal_chat.subject_legacy_triage WHERE subject_id='$1'::uuid;" | tr -d '[:space:]'
}

# $(1) label, $(2) subject, $(3) batch, $(4) outcome, $(5) rationale
triage_sql() {
  local sid="$1" bid="$2" outcome="$3" rat="$4"
  cat <<SQL
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT set_config('app.owner_principal_id', '$OWNER', true);
SELECT goal_chat.record_subject_legacy_triage('$sid'::uuid, '$outcome', now(), '$rat', '$bid') IS NOT NULL;
COMMIT;
SQL
}

# ============================================================================
# BT-ISO-01: READ COMMITTED 分诊先取得锁，撤销随后发生
# ============================================================================
echo "=== BT-ISO-01: triage first (holds SHARE locks), revoke waits then commits ==="
read -r D1 B1 <<<"$(new_decision_and_batch)"
BEFORE="$(check_ledger_count "$SUBJECT")"
# 使用可直接控制的 FIFO 会话（下方 start_fifo_session）确定性持有锁窗口

start_fifo_session() { # $1=dsn $2=name ; exports FIFO_<name>_IN/OUT/PID
  local dsn="$1" name="$2" fifo
  fifo="$WORKDIR/${name}.fifo"; rm -f "$fifo"; mkfifo "$fifo"
  psql "$dsn" -X -At -v ON_ERROR_STOP=1 -q <"$fifo" >"$WORKDIR/${name}.out" 2>&1 &
  local pid=$!
  exec {fd}>"$fifo"
  eval "FIFO_${name}_FD=$fd"; eval "FIFO_${name}_PID=$pid"; eval "FIFO_${name}_OUT=$WORKDIR/${name}.out"
}
send_fifo() { # $1=name $2=text
  local name="$1" text="$2" fdvar="FIFO_${name}_FD"
  printf '%s\n' "$text" >&"${!fdvar}"
}
wait_for_output() { # $1=name $2=pattern timeout 10s
  local name="$1" pat="$2" f var i
  var="FIFO_${name}_OUT"; f="${!var}"
  for i in $(seq 1 100); do grep -q -- "$pat" "$f" 2>/dev/null && return 0; sleep 0.1; done
  return 1
}
stop_fifo_session() { # $1=name
  local name="$1" fdvar="FIFO_${name}_FD" pidvar="FIFO_${name}_PID" fd pid
  fd="${!fdvar}"; pid="${!pidvar}"
  send_fifo "$name" 'ROLLBACK;' || true
  send_fifo "$name" '\q' || true
  exec {fd}>&- || true
  wait "$pid" 2>/dev/null || true
}

start_fifo_session "$AUTHORIZER_DSN" iso01_a
send_fifo iso01_a "BEGIN ISOLATION LEVEL READ COMMITTED;"
send_fifo iso01_a "SELECT set_config('app.owner_principal_id', '$OWNER', true);"
send_fifo iso01_a "SELECT 'TRIAGE_OK:' || (goal_chat.record_subject_legacy_triage('$SUBJECT'::uuid, 'legacy_inactive', now(), 'iso01 triage first', '$B1')).decision_revision;"
wait_for_output iso01_a 'TRIAGE_OK:' || fail "BT-ISO-01: session A triage did not complete before hold"
# A 已提交业务语句但尚未 COMMIT（持 batch/decision SHARE + subject 行锁）
( sleep "$HOLD"; send_fifo iso01_a "COMMIT;" ) &
RELEASER=$!
T0=$(date +%s%N)
ver_sql "BEGIN ISOLATION LEVEL READ COMMITTED;
  SELECT set_config('app.owner_principal_id', '$OWNER', true);
  SELECT goal_chat.revoke_owner_decision('$D1'::uuid, 'iso01 revoke after triage') IS NOT NULL;
  COMMIT;" >/dev/null || { kill "$RELEASER" 2>/dev/null; stop_fifo_session iso01_a; fail "BT-ISO-01: revoke failed"; }
T1=$(date +%s%N); wait "$RELEASER" 2>/dev/null || true
ELAPSED_MS=$(( (T1 - T0) / 1000000 ))
stop_fifo_session iso01_a
[ "$(check_ledger_count "$SUBJECT")" -eq $((BEFORE + 1)) ] || fail "BT-ISO-01: triage ledger row was not preserved append-only"
[ "$(admin_sql "SELECT count(*) FROM goal_chat.subject_triage_authorization_revocation WHERE decision_id='$D1'::uuid;")" = "1" ] || fail "BT-ISO-01: revocation not recorded"
[ "$ELAPSED_MS" -ge 800 ] || fail "BT-ISO-01: revoke did not wait for A lock (elapsed ${ELAPSED_MS}ms)"
pass "BT-ISO-01: triage committed first, revoke waited ${ELAPSED_MS}ms, ledger preserved and revocation recorded"

# ============================================================================
# BT-ISO-02: READ COMMITTED 撤销先取得锁，分诊随后发生（锁后重检读新快照）
# ============================================================================
echo "=== BT-ISO-02: revoke first (holds FOR UPDATE), triage waits then fails ==="
read -r D2 B2 <<<"$(new_decision_and_batch)"
BEFORE2="$(check_ledger_count "$SUBJECT")"
start_fifo_session "$VERIFIER_DSN" iso02_a
send_fifo iso02_a "BEGIN ISOLATION LEVEL READ COMMITTED;"
send_fifo iso02_a "SELECT set_config('app.owner_principal_id', '$OWNER', true);"
send_fifo iso02_a "SELECT 'REVOKE_OK:' || (goal_chat.revoke_owner_decision('$D2'::uuid, 'iso02 revoke first') IS NOT NULL)::text;"
wait_for_output iso02_a 'REVOKE_OK' || fail "BT-ISO-02: session A revoke did not complete"
( sleep "$HOLD"; send_fifo iso02_a "COMMIT;" ) &
RELEASER=$!
T0=$(date +%s%N)
set +e
OUT_B="$(psql "$AUTHORIZER_DSN" -X -At -v ON_ERROR_STOP=1 -c "BEGIN ISOLATION LEVEL READ COMMITTED; SELECT set_config('app.owner_principal_id', '$OWNER', true); SELECT goal_chat.record_subject_legacy_triage('$SUBJECT'::uuid, 'legacy_inactive', now(), 'iso02 triage after revoke', '$B2'); COMMIT;" 2>&1)"
RC_B=$?
set +e
T1=$(date +%s%N); wait "$RELEASER" 2>/dev/null || true
ELAPSED_MS=$(( (T1 - T0) / 1000000 ))
stop_fifo_session iso02_a
[ "$RC_B" -ne 0 ] || fail "BT-ISO-02: triage succeeded despite prior committed revocation"
echo "$OUT_B" | grep -q 'triage_authorization_revoked' || fail "BT-ISO-02: wrong error: $OUT_B"
[ "$(check_ledger_count "$SUBJECT")" -eq "$BEFORE2" ] || fail "BT-ISO-02: rejected triage left ledger rows"
[ "$ELAPSED_MS" -ge 800 ] || fail "BT-ISO-02: triage did not wait for revoke lock (${ELAPSED_MS}ms)"
pass "BT-ISO-02: revoke committed first, triage waited ${ELAPSED_MS}ms then rejected with triage_authorization_revoked; zero ledger rows"

# ============================================================================
# BT-ISO-03a: READ COMMITTED 分诊先持批 SHARE，批次关闭等待后提交（既有分诊有效）
# ============================================================================
echo "=== BT-ISO-03a: triage holds batch SHARE, close waits then commits ==="
read -r D3 B3 <<<"$(new_decision_and_batch)"
BEFORE3="$(check_ledger_count "$SUBJECT")"
start_fifo_session "$AUTHORIZER_DSN" iso03a
send_fifo iso03a "BEGIN ISOLATION LEVEL READ COMMITTED;"
send_fifo iso03a "SELECT set_config('app.owner_principal_id', '$OWNER', true);"
send_fifo iso03a "SELECT 'TRIAGE3_OK:' || (goal_chat.record_subject_legacy_triage('$SUBJECT'::uuid, 'legacy_inactive', now(), 'iso03a triage before close', '$B3')).decision_revision;"
wait_for_output iso03a 'TRIAGE3_OK' || fail "BT-ISO-03a: triage did not complete"
( sleep "$HOLD"; send_fifo iso03a "COMMIT;" ) &
RELEASER=$!
T0=$(date +%s%N)
auth_sql "BEGIN ISOLATION LEVEL READ COMMITTED;
  SELECT set_config('app.owner_principal_id', '$OWNER', true);
  SELECT goal_chat.close_triage_batch('$B3', 'iso03a close after triage') IS NOT NULL;
  COMMIT;" >/dev/null || { kill "$RELEASER" 2>/dev/null; stop_fifo_session iso03a; fail "BT-ISO-03a: close failed"; }
T1=$(date +%s%N); wait "$RELEASER" 2>/dev/null || true
ELAPSED_MS=$(( (T1 - T0) / 1000000 ))
stop_fifo_session iso03a
[ "$(check_ledger_count "$SUBJECT")" -eq $((BEFORE3 + 1)) ] || fail "BT-ISO-03a: committed triage row lost after close"
[ "$(admin_sql "SELECT count(*) FROM goal_chat.subject_triage_batch_closure WHERE batch_id='$B3';")" = "1" ] || fail "BT-ISO-03a: closure not recorded"
[ "$ELAPSED_MS" -ge 800 ] || fail "BT-ISO-03a: close did not wait for triage lock (${ELAPSED_MS}ms)"
pass "BT-ISO-03a: triage committed first; close waited ${ELAPSED_MS}ms then committed; existing triage remains valid, new triage blocked"

# ============================================================================
# BT-ISO-03b: READ COMMITTED 关闭先持批 UPDATE，分诊等待后读新快照被拒
# ============================================================================
echo "=== BT-ISO-03b: close holds batch FOR UPDATE, triage waits then fails ==="
read -r D4 B4 <<<"$(new_decision_and_batch)"
BEFORE4="$(check_ledger_count "$SUBJECT")"
start_fifo_session "$AUTHORIZER_DSN" iso03b
send_fifo iso03b "BEGIN ISOLATION LEVEL READ COMMITTED;"
send_fifo iso03b "SELECT set_config('app.owner_principal_id', '$OWNER', true);"
send_fifo iso03b "SELECT 'CLOSE4_OK:' || (goal_chat.close_triage_batch('$B4', 'iso03b close first') IS NOT NULL)::text;"
wait_for_output iso03b 'CLOSE4_OK' || fail "BT-ISO-03b: close did not complete"
( sleep "$HOLD"; send_fifo iso03b "COMMIT;" ) &
RELEASER=$!
T0=$(date +%s%N)
set +e
OUT_B4="$(psql "$AUTHORIZER_DSN" -X -At -v ON_ERROR_STOP=1 -c "BEGIN ISOLATION LEVEL READ COMMITTED; SELECT set_config('app.owner_principal_id', '$OWNER', true); SELECT goal_chat.record_subject_legacy_triage('$SUBJECT'::uuid, 'legacy_inactive', now(), 'iso03b triage after close', '$B4'); COMMIT;" 2>&1)"
RC_B4=$?
set +e
T1=$(date +%s%N); wait "$RELEASER" 2>/dev/null || true
ELAPSED_MS=$(( (T1 - T0) / 1000000 ))
stop_fifo_session iso03b
[ "$RC_B4" -ne 0 ] || fail "BT-ISO-03b: triage succeeded after committed closure"
echo "$OUT_B4" | grep -q 'triage_batch_closed' || fail "BT-ISO-03b: wrong error: $OUT_B4"
[ "$(check_ledger_count "$SUBJECT")" -eq "$BEFORE4" ] || fail "BT-ISO-03b: rejected triage left ledger rows"
[ "$ELAPSED_MS" -ge 800 ] || fail "BT-ISO-03b: triage did not wait for close lock (${ELAPSED_MS}ms)"
pass "BT-ISO-03b: close committed first; triage waited ${ELAPSED_MS}ms then rejected with triage_batch_closed; zero ledger rows"

# ============================================================================
# BT-ISO-07: 多个分诊请求并发（READ COMMITTED；不同 Subject 并发）
# ============================================================================
echo "=== BT-ISO-07: concurrent triage requests ==="
if [ -n "${AIPM_TEST_MULTI_SUBJECT_IDS:-}" ]; then
  read -r D7 B7 <<<"$(new_decision_and_batch)"
  IFS=',' read -r -a SIDS <<<"$AIPM_TEST_MULTI_SUBJECT_IDS"
  PIDS=()
  for i in "${!SIDS[@]}"; do
    sid="${SIDS[$i]}"
    psql "$AUTHORIZER_DSN" -X -At -v ON_ERROR_STOP=1 -q -f - >"$WORKDIR/iso07_$i.out" 2>&1 <<SQL &
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT set_config('app.owner_principal_id', '$OWNER', true);
SELECT goal_chat.record_subject_legacy_triage('$sid'::uuid, 'legacy_inactive', now(), 'iso07 concurrent $i', '$B7') IS NOT NULL;
COMMIT;
SQL
    PIDS+=("$!")
  done
  for pid in "${PIDS[@]}"; do wait "$pid" || fail "BT-ISO-07: a concurrent triage transaction failed"; done
  OK=0
  for sid in "${SIDS[@]}"; do
    n="$(admin_sql "SELECT count(*) FROM goal_chat.subject_legacy_triage WHERE subject_id='$sid'::uuid AND migration_batch='$B7';" | tr -d '[:space:]')"
    [ "$n" -ge 1 ] || fail "BT-ISO-07: missing ledger row for subject $sid"
    OK=$((OK + 1))
  done
  [ "$OK" -eq "${#SIDS[@]}" ] || fail "BT-ISO-07: not all concurrent triages committed"
  DEAD="$(admin_sql "SELECT count(*) FROM pg_stat_activity WHERE datname = current_database() AND wait_event = 'deadlock';" | tr -d '[:space:]')"
  [ "$DEAD" = "0" ] || fail "BT-ISO-07: deadlock observed"
  pass "BT-ISO-07: ${#SIDS[@]} concurrent triage transactions all committed; zero deadlock; ledger rows present"
else
  echo "SKIP BT-ISO-07 multi-subject: AIPM_TEST_MULTI_SUBJECT_IDS not set (not executed)"
fi

# ============================================================================
# BT-ISO-08: 回滚后重试 + 撤销已提交后 G-2 拒绝
# ============================================================================
echo "=== BT-ISO-08: rollback retry and G-2 rejection after committed revocation ==="
read -r D8 B8 <<<"$(new_decision_and_batch)"
BEFORE8="$(check_ledger_count "$SUBJECT")"
# (a) 分诊事务回滚：不留下台账行、不消耗 revision
auth_sql "BEGIN ISOLATION LEVEL READ COMMITTED;
  SELECT set_config('app.owner_principal_id', '$OWNER', true);
  SELECT goal_chat.record_subject_legacy_triage('$SUBJECT'::uuid, 'legacy_inactive', now(), 'iso08 rollback', '$B8') IS NOT NULL;
  ROLLBACK;" >/dev/null || fail "BT-ISO-08: rollback transaction crashed"
[ "$(check_ledger_count "$SUBJECT")" -eq "$BEFORE8" ] || fail "BT-ISO-08a: rollback left ledger rows"
# 新事务重试成功，revision = before+1
auth_sql "BEGIN ISOLATION LEVEL READ COMMITTED;
  SELECT set_config('app.owner_principal_id', '$OWNER', true);
  SELECT goal_chat.record_subject_legacy_triage('$SUBJECT'::uuid, 'legacy_inactive', now(), 'iso08 retry', '$B8') IS NOT NULL;
  COMMIT;" >/dev/null || fail "BT-ISO-08a: retry triage failed"
[ "$(check_ledger_count "$SUBJECT")" -eq $((BEFORE8 + 1)) ] || fail "BT-ISO-08a: retry did not commit exactly one ledger row"
# 撤销回滚：无撤销行残留，随后分诊仍可成功（使用新 decision/batch 以保持隔离）
read -r D8R B8R <<<"$(new_decision_and_batch)"
ver_sql "BEGIN ISOLATION LEVEL READ COMMITTED;
  SELECT set_config('app.owner_principal_id', '$OWNER', true);
  SELECT goal_chat.revoke_owner_decision('$D8R'::uuid, 'iso08 revoke rollback') IS NOT NULL;
  ROLLBACK;" >/dev/null || fail "BT-ISO-08a: revoke rollback crashed"
[ "$(admin_sql "SELECT count(*) FROM goal_chat.subject_triage_authorization_revocation WHERE decision_id='$D8R'::uuid;")" = "0" ] || fail "BT-ISO-08a: rollback left revocation row"
# (b) 撤销已提交 → 后续分诊被拒；G-2 0085 拒绝（如提供 0085 文件）
ver_sql "BEGIN ISOLATION LEVEL READ COMMITTED;
  SELECT set_config('app.owner_principal_id', '$OWNER', true);
  SELECT goal_chat.revoke_owner_decision('$D8'::uuid, 'iso08 revoke after triage') IS NOT NULL;
  COMMIT;" >/dev/null || fail "BT-ISO-08b: revoke failed"
BEFORE8B="$(check_ledger_count "$SUBJECT")"
set +e
OUT8B="$(psql "$AUTHORIZER_DSN" -X -At -v ON_ERROR_STOP=1 -c "BEGIN ISOLATION LEVEL READ COMMITTED; SELECT set_config('app.owner_principal_id', '$OWNER', true); SELECT goal_chat.record_subject_legacy_triage('$SUBJECT'::uuid, 'legacy_inactive', now(), 'iso08 after revoke', '$B8'); COMMIT;" 2>&1)"
RC8B=$?
set +e
[ "$RC8B" -ne 0 ] && echo "$OUT8B" | grep -q 'triage_authorization_revoked' || fail "BT-ISO-08b: triage after committed revocation not rejected: $OUT8B"
[ "$(check_ledger_count "$SUBJECT")" -eq "$BEFORE8B" ] || fail "BT-ISO-08b: rejected triage left ledger rows"
if [ -n "${AIPM_TEST_MIGRATION_0085_SQL:-}" ]; then
  [ -f "$AIPM_TEST_MIGRATION_0085_SQL" ] || fail "AIPM_TEST_MIGRATION_0085_SQL file not found"
  set +e
  OUT_MIG="$(psql "$ADMIN_DSN" -X -v ON_ERROR_STOP=1 -f "$AIPM_TEST_MIGRATION_0085_SQL" 2>&1)"
  RC_MIG=$?
  set +e
  [ "$RC_MIG" -ne 0 ] || fail "BT-ISO-08b: 0085 migration unexpectedly succeeded with revoked triage decision"
  echo "$OUT_MIG" | grep -q 'migration_0085_triage_authorization_revoked' || fail "BT-ISO-08b: 0085 failed with wrong error: $OUT_MIG"
  # 验证失败后整体回滚：旧 schema 仍在（main_conversation / 无 goal_discussion）
  [ "$(admin_sql "SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='goal_chat' AND c.relname='main_conversation';" | tr -d '[:space:]')" = "1" ] || fail "BT-ISO-08b: 0085 failure did not roll back old schema"
  pass "BT-ISO-08: rollback retry succeeded; committed revocation blocks triage and G-2 raises migration_0085_triage_authorization_revoked with full rollback"
else
  pass "BT-ISO-08: rollback retry and post-revocation triage rejection passed; G-2 migration check SKIPPED (AIPM_TEST_MIGRATION_0085_SQL not set — NOT executed)"
fi

echo "=== All executed concurrency scenarios passed; unrun/SKIP items remain 'defined, not executed' ==="