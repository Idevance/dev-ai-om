# DEV-TASK-174 — 修订轮 5 报告（B2-1 事务隔离保证 / B3-1 schema USAGE 权限闭环）

- 日期：2026-12-27
- 状态：**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**（不自行宣布 PASS / ACCEPT / COMPLETED；不要求另行安排独立评审）
- 任务：项目控制会话对修订轮 4 直接复审结论 **NEEDS REVISION**，仅两个阻塞：B2-1 并发控制依赖 READ COMMITTED 但未强制/验证事务隔离级别；B3-1 专用函数执行角色 `aipm_timeline_fn` 缺少明确 schema USAGE 权限与部署断言。
- 授权边界：只修改 `result/DEV-TASK-174/**`；不修改 `ai-pm` / `ai-pm-frontend` 实现仓库、中央 `protocol`、HCI-01 V0.4 正式文件、Owner Decision Record、Task Register / Status Board、其他 DEV-TASK 交付物；不创建或激活 DEV-TASK-176/177；不连接生产数据库、不执行正式迁移；不合并 PR、不部署。

## 1. 基线与提交链

| 项目 | SHA | 说明 |
|---|---|---|
| 任务书指定修订轮 4 最终提交 | `6f66c44951bd74df86a8104adc8fd35b819a4610` | 已 fetch 并确认属于最新 `origin/main` 历史 |
| **开工实际工作基线（最新 `origin/main`）** | **`b998e2530e1c59ddce36520f8ce1445736c512ab`** | 较轮 4 前进 2 个 DEV-TASK-178 提交（`d923249c`、`b998e253`，仅新增 `result/DEV-TASK-178/IMPLEMENTATION-REPORT.md`）；`result/DEV-TASK-174/**` 零漂移；已在 worktree `C:\projects\idevance\wt-174-r2`（分支 `main`）fast-forward 到该基线 |
| **推送前最新 `origin/main`（rebase 后最终基线）** | **`52c8ccee069ed9fc5b51a6a28ec3fcd9c3fcbda8`** | 本轮工作期间其他会话推进 2 个 DEV-TASK-178 提交（`b9f099fa` Phase G 实施报告、`52c8ccee` 任务文档状态），仅改 `docs/开发/任务/` 与 `result/DEV-TASK-178/`，`result/DEV-TASK-174/**` 零漂移；已将本轮 2 个提交 rebase 到该最新基线（无冲突） |
| 本轮内容提交（rebase 后） | `15ea776433419bb12d00df73093d3d87b1ca67e8` | 9 文件变更：7 个文档更新 + 2 个新增测试脚本（SQL/shell）；rebase 前等价提交 `5d6442da4aeebebd37a55bc8bddb199c8c489fee` |
| 本轮报告提交（最终 HEAD） | 本报告所在提交（`git log -1` / `git rev-parse HEAD`） | 报告无法自包含自身提交 SHA；**最终 HEAD SHA 以主线 `git log -1` 的本次报告提交为准**（rebase 后报告提交；其父提交为 `15ea7764…`） |

本轮提交列表（依次，均为 rebase 后主线提交）：
1. `15ea776433419bb12d00df73093d3d87b1ca67e8` — `docs(DEV-TASK-174): revision round 5 — enforce READ COMMITTED triage isolation and close aipm_timeline_fn schema USAGE/ACL assertions`（内容提交）
2. 本报告提交 — `docs(DEV-TASK-174): revision round 5 report — baseline/HEAD, isolation entry coverage, schema privilege matrix, test status`（最终 HEAD）

工作区情况：主工作区 `C:\projects\idevance\dev-ai-om` 被其他会话占用在 `docs/dev-task-170-auth-session-remediation`，本轮未触碰；全部工作在独立 worktree `C:\projects\idevance\wt-174-r2`（分支 `main`）完成并仅 fast-forward，不覆盖其他任务提交或工作区。

## 2. 修改文件清单（全部位于 `result/DEV-TASK-174/`）

更新：
- `MIGRATION-0084-0085-EXECUTABLE-SQL.md`（新增 §1.11.0 隔离断言 helper；5 个受控写入函数首句调用并调整 `v_actor` 赋值顺序；helper 加入 REVOKE FROM PUBLIC,aipm_app；§1 头注与 §2 runbook 隔离要求；0085 S9-5 新增 `GRANT USAGE ON SCHEMA goal_chat/core TO aipm_timeline_fn` 与访问清单注释；S12 A11 重写为 A11-1…A11-10 基于 catalog/ACL 的断言；§4 D-7 增补 10 类只读违规查询项）
- `BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md`（头部轮 5 要点；PM-15 角色矩阵与权限收敛补充 schema USAGE 与 A11 catalog 断言；PM-14 新增事务隔离级别要求；§4.5 B2-1/B3-1 更新；§4.6 新增轮 5 测试要求）
- `TRACEABILITY-MATRIX-OQ-I-AC.md`（头部基线/状态更新；新增 §7.7：BT-ISO-01…08、BT-CAP-07…12 测试登记与脚本引用、执行分级、信任边界）
- `V04-CONFLICT-MATRIX.md`（新增 §9 修订轮 5 附记）
- `FOLLOWUP-TASK-DECOMPOSITION.md`（新增 §5 修订轮 5 拆分增量）
- `README.md`（状态链、轮 5 基线、修订轮 5 摘要、Artifacts 表新增报告与测试脚本、轮 5 更新标注）
- `EXECUTION-REPORT-2026-12-27.md`（新增 §15 修订轮 5 附记）

新增：
- `REVISION-ROUND-5-REPORT.md`（本报告）
- `TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sql`（单会话隔离拒绝 + catalog/ACL 断言 + app 行为 + 管理员边界负向/恢复测试）
- `TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh`（双事务并发驱动：BT-ISO-01/02/03/07/08，FIFO 持锁 + 独立 psql 会话 + 行数/耗时/错误结果验证）

未修改（按本轮范围）：
- `HTTP-API-CONTRACT-CANDIDATE.md`：本轮为数据库事务隔离与函数角色权限实现层修正，HTTP 语义、`{v,g,d,s,k}` 游标、错误码均无需同步，故不改（「如确实需要同步」不成立）。
- `UI-INTERACTION-SPEC-V2.0-CANDIDATE.md`、`V04-REVISION-CANDIDATES.md`、`IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md`、`SOURCE-AUDIT-BASELINES-2026-12-27.md`、`DISPATCH-PROMPT.md`、历史 `REVISION-ROUND-1…4-REPORT.md`：语义未变，保持原样。
- 迁移文件内**冻结内容**（详见 §9）未重新打开。

## 3. B2-1：事务隔离级别保证

### 3.1 问题与修复

修订轮 4 的分诊/撤销/批次关闭正确性依赖「等待行锁后的下一条语句取最新快照」——该语义只在 PostgreSQL `READ COMMITTED` 下成立。`REPEATABLE READ` / `SERIALIZABLE` 使用事务级固定快照，即使取得同一 `decision`/`batch` 行锁，锁等待结束后重检 `EXISTS(revocation)` / `EXISTS(closure)` / 归属二次验证仍看不到并发事务在等待期间提交的撤销或关闭记录，会错误放行分诊或授权操作。本轮未依赖文档约定，而是在**每个受控写入入口内部第一条执行语句**强制校验并 fail-closed。

### 3.2 实现

1. 在 0084 §1.11.0 新增辅助函数：
   ```sql
   CREATE OR REPLACE FUNCTION goal_chat.assert_triage_transaction_isolation(p_entry text)
   RETURNS void LANGUAGE plpgsql SECURITY INVOKER
   SET search_path = goal_chat, core, pg_temp AS $$
   DECLARE v_iso text;
   BEGIN
       v_iso := current_setting('transaction_isolation');
       IF v_iso IS DISTINCT FROM 'read committed' THEN
           RAISE EXCEPTION 'triage_transaction_isolation_unsupported: entry=%, required=read committed, actual=%',
               p_entry, v_iso;
       END IF;
   END $$;
   ```
   - PostgreSQL 语义：`current_setting('transaction_isolation')` 返回**当前事务实际隔离级别**（`read committed` / `repeatable read` / `serializable`），由事务开始（`BEGIN ISOLATION LEVEL ...` 或会话默认 `default_transaction_isolation`）决定；仅 `BEGIN`/`SET TRANSACTION` 第一条语句前可设置，事务开始执行查询/函数后不能可靠切换。
   - `SECURITY DEFINER` **不会**改变调用事务的隔离级别；函数内不得也不尝试 `SET TRANSACTION` / `set_config('transaction_isolation', ...)` 静默切换；不符合要求即抛错，整笔事务回滚。
   - 该辅助函数加入 0084 §1.11 的 `REVOKE EXECUTE ... FROM PUBLIC, aipm_app`（不授予外部调用；由受控函数以属主身份调用）。
2. 五个受控写入入口在 `BEGIN ...` 内**第一条执行语句**调用该断言（在 `triage_actor_principal_id()`、行锁、任何 SELECT/INSERT 之前）：

| 入口函数 | 能力角色 | 事务隔离要求 | 失败时点与结果 | 是否允许绕过 |
|---|---|---|---|---|
| `record_owner_decision_verification(uuid,uuid,text,text,text,uuid,text)` | `aipm_triage_verifier` | 必须 `READ COMMITTED` | 写入任何业务记录（`subject_triage_owner_decision`）前抛 `triage_transaction_isolation_unsupported`，整笔回滚 | 否；函数内首句强制检查，直接 SQL 调用同一路径 |
| `revoke_owner_decision(uuid,text)` | `aipm_triage_verifier` | 必须 `READ COMMITTED` | 取得 `decision FOR UPDATE` 与写入撤销前抛错回滚 | 否 |
| `open_triage_batch(text,uuid)` | `aipm_triage_authorizer` | 必须 `READ COMMITTED` | 取得 `decision FOR SHARE` 与写入批次前抛错回滚 | 否 |
| `close_triage_batch(text,text)` | `aipm_triage_authorizer` | 必须 `READ COMMITTED` | 取得 `batch FOR UPDATE` 与写入关闭事件前抛错回滚 | 否 |
| `record_subject_legacy_triage(uuid,text,timestamptz,text,text)` | `aipm_triage_authorizer` | 必须 `READ COMMITTED` | 取得 batch/decision 锁、Subject 读取/锁定与插入台账前抛错回滚 | 否 |

3. 只读辅助函数（`triage_actor_principal_id()`、快照/摘要函数 `subject_triage_snapshot*`）无 DML、无业务写入，不是写入入口；它们只被上述受控函数在隔离断言通过后调用，不能写入任何业务记录，因而不构成绕过隔离检查的入口。`aipm_triage_verifier` / `aipm_triage_authorizer` 对受控台账/决策/批次表仅 `SELECT`（0084 §1.10 `REVOKE INSERT, UPDATE, DELETE, TRUNCATE ... FROM PUBLIC, aipm_app` 且未向分诊角色授予写权限），无法绕开函数直接写表；`aipm_app` 无受控函数 EXECUTE。
4. 既有 PM-14 全局锁序完全不变：治理锁仍为 `subject_triage_batch FOR SHARE → subject_triage_owner_decision FOR SHARE → goal_chat FOR UPDATE → subject FOR UPDATE → INSERT subject_legacy_triage`；`revoke_owner_decision` 仅 `decision FOR UPDATE`，`close_triage_batch` 仅 `batch FOR UPDATE`，`open_triage_batch` 仅 `decision FOR SHARE`；五者不取任何域锁的环状组合，不引入新死锁环。隔离检查只读 `current_setting`，不取锁。
5. 先取得锁的一方决定事务先后（保持修订轮 4 规则）：分诊先持 SHARE 提交 → 撤销/关闭等待后生效，既有分诊行永久保留（append-only 不删除）；撤销/关闭先持 UPDATE 提交 → 分诊等待后（在 READ COMMITTED 下）读到新提交事件并抛 `triage_authorization_revoked` / `triage_batch_closed`，零台账行。撤销已提交后，G-2 `v_revoked` 命中抛 `migration_0085_triage_authorization_revoked`，S3-7 二次验证同样拒绝，S12 A10 断言迁移提交时无撤销；`subject_triage_authorization_revocation` / `subject_triage_batch_closure` 均保持 append-only 审计，不删除任何既有记录。
6. 调用方约定：可信服务必须在 `BEGIN` 第一条语句前显式 `BEGIN ISOLATION LEVEL READ COMMITTED`（或保持默认 READ COMMITTED 会话）；若连接池/框架把默认隔离级别改为 REPEATABLE READ/SERIALIZABLE，受控入口在写入前拒绝。

### 3.3 未支持隔离级别的策略

- 仅支持 `READ COMMITTED`；`REPEATABLE READ` 与 `SERIALIZABLE` 下五个受控写入入口**一律拒绝**（fail-closed），不提供替代并发机制（本轮任务书允许「SERIALIZABLE：所有受控入口按明确策略拒绝，或证明其替代并发机制正确」——本轮选择明确拒绝）。
- 受控函数失败后调用方必须 `ROLLBACK` 并在新事务以 READ COMMITTED 重试；禁止在同一事务捕获异常继续执行。

## 4. B3-1：schema USAGE 权限闭环

### 4.1 当前问题与本轮修复

`aipm_timeline_fn` 在修订轮 4 已有表/列权限，但迁移 SQL 未显式授予 `goal_chat` schema 的 USAGE，也未验证 `core` schema（固定 search_path 成员）。表权限不能替代 schema USAGE：当 `SECURITY DEFINER` 函数以 `aipm_timeline_fn` 身份解析 `goal_chat.*` 对象时，缺少 schema USAGE 会导致运行期失败（`permission denied for schema goal_chat`），且此前部署断言未覆盖该状态。

**修复（0085 S9-5）**：
```sql
GRANT USAGE ON SCHEMA goal_chat TO aipm_timeline_fn;
GRANT USAGE ON SCHEMA core      TO aipm_timeline_fn;
```
- 未向 `PUBLIC` 授予任何 schema 权限，未扩大 `PUBLIC` 权限；未向 `aipm_app` / `aipm_triage_verifier` / `aipm_triage_authorizer` 授予 `aipm_timeline_fn` 成员资格；`aipm_app` 不能 `SET ROLE aipm_timeline_fn`。
- 保留 0085 已有 `REVOKE CREATE ON SCHEMA goal_chat FROM PUBLIC, aipm_app`；保留专用 `NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE` 的 `aipm_timeline_fn`；保留 `SECURITY DEFINER` 函数 `SET search_path = goal_chat, core, pg_temp` 锁定；保留触发器基于 `current_user = 'aipm_timeline_fn'` 的能力验证；保留跨类型唯一索引 `uq_timeline_entry_discussion_sequence`；保留事务内取号/插入/回滚语义、Entry 不可变性与禁止物理删除规则。

### 4.2 函数运行期实际访问的 schema / 对象清单

| 函数/对象 | 身份 | 实际访问 schema | 实际访问对象与权限 | 说明 |
|---|---|---|---|---|
| `append_discussion_timeline_entry(uuid,uuid,text,uuid,text,uuid,uuid,uuid)`（owner `aipm_timeline_fn`，SECURITY DEFINER） | 函数内 `current_user = aipm_timeline_fn` | `goal_chat`（USAGE 必需）；`core`（固定 search_path 成员；函数体不直接引用 core 对象）；`pg_temp`（PG 临时 schema，无需显式授权） | `goal_chat.goal_chat` SELECT + `UPDATE(id)` 列权限（行锁最小列权限）；`goal_chat.goal_discussion` / `subject_discussion` SELECT + `UPDATE(next_sequence)`；`goal_chat.subject` SELECT + `UPDATE(id)`；`goal_chat.discussion_timeline_entry` INSERT, SELECT | 唯一运行期取号/写入 Entry 路径；属主 `aipm_timeline_fn`；search_path 已锁定 |
| `enforce_timeline_entry_strict_append()`（SECURITY INVOKER 守卫触发器） | 触发器以调用生效角色运行；唯一能通过当前能力校验的调用方是 append 函数（`current_user=aipm_timeline_fn`） | `goal_chat`（USAGE 必需） | 读取目标 discussion 的 `next_sequence`（SELECT）；拒绝 UPDATE/DELETE 与非法 INSERT | 沿用 `current_user` 校验，不读取任何 GUC |
| `enforce_discussion_next_sequence_monotonic()`（SECURITY INVOKER 守卫触发器） | 同上 | `goal_chat` | 校验 INSERT 初值 0 / UPDATE 仅 `aipm_timeline_fn` 精确 +1；不读取 GUC | 同上 |
| `assert_triage_transaction_isolation(text)`（0084，SECURITY INVOKER） | 受控函数 owner（`aipm_migrator`）或调用者 | 仅 `current_setting`，不访问对象 | 无表/schema 访问 | `REVOKE EXECUTE FROM PUBLIC, aipm_app`；不受 schema USAGE 影响 |

### 4.3 角色、所有权与信任边界矩阵

| 角色 | 登录/属性 | 所有权 | 权限摘要 | 边界 |
|---|---|---|---|---|
| `aipm_app`（普通应用角色） | LOGIN；非超级用户、非 BYPASSRLS | 无对象所有权 | `SELECT` 时间线/讨论表；`UPDATE(subject_discussion.status, archived_at)`；`EXECUTE append_discussion_timeline_entry` | 无 Entry INSERT/UPDATE/DELETE/TRUNCATE；无 `next_sequence` 列或表 UPDATE；非 `aipm_timeline_fn` 成员（不能 SET ROLE）；设置旧 GUC 无效 |
| `aipm_timeline_fn`（专用函数执行角色） | NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION；未被应用/分诊角色持有成员资格 | `append_discussion_timeline_entry`（SECURITY DEFINER） | schema USAGE：`goal_chat`、`core`；entry INSERT/SELECT；discussion SELECT + `UPDATE(next_sequence)`；goal_chat/subject SELECT + `UPDATE(id)` | 无 Entry UPDATE/DELETE/TRUNCATE；无 schema CREATE；无登录会话；仅 `aipm_migrator` 在部署 bootstrap 可为其成员用于 `ALTER FUNCTION ... OWNER TO`（受信任 DDL，不用于运行期连接） |
| `aipm_triage_verifier` / `aipm_triage_authorizer`（分诊能力角色） | LOGIN；非超级用户 | 无对象所有权 | 分别 EXECUTE 各自受控写入函数；对治理表仅 SELECT；分诊角色非 `aipm_timeline_fn` 成员 | 受控函数内强制 READ COMMITTED；不可直写台账/决策/批次表；不可 SET ROLE 到 `aipm_timeline_fn` |
| `aipm_migrator`（迁移角色） | LOGIN 仅迁移期，受信任 DDL 角色 | schema/表/触发器/辅助函数属主；bootstrap 期可持 `aipm_timeline_fn` 成员资格用于函数属主转移 | 执行 0084/0085 DDL 与 S4 历史回填（S9 之前） | 属主 DDL 能力（DISABLE TRIGGER/ALTER OWNER/DROP）、可修改对象所有权，属**受信边界**；其运行期直插 Entry 亦会被 `current_user <> aipm_timeline_fn` 触发器拒绝（除非禁用触发器） |
| DBA / 超级用户 | 超级用户/BYPASSRLS 等 | 任意 | — | **明确不防御**：可绕过所有数据库约束与权限；凡需用属主/管理员构造的负向用例均标注「管理员信任边界」，不声称数据库能抵御超级用户 |

### 4.4 权限断言及实际 catalog/ACL 检查说明

迁移事务尾部 0085 S12 **A11** 已扩展为 10 组断言（全部通过 PostgreSQL 真实 catalog/ACL 函数读取实际状态，不比较迁移脚本文本）；任一组失败即 `RAISE EXCEPTION 'assert_failed[A11-n]: ...'` 使 0085 整体回滚：

- A11-1 `pg_roles`：`aipm_timeline_fn` 存在且 `NOT rolcanlogin AND NOT rolsuper AND NOT rolcreatedb AND NOT rolcreaterole AND NOT rolbypassrls AND NOT rolreplication`。
- A11-2 `has_schema_privilege('aipm_timeline_fn','goal_chat','USAGE')` 与 `has_schema_privilege('aipm_timeline_fn','core','USAGE')` 均为真。
- A11-3 `pg_auth_members`：`aipm_timeline_fn` 未被 `aipm_app`/分诊角色持有成员关系，且无 `member=0`（PUBLIC）授予。
- A11-4 `pg_has_role('aipm_app' / 'aipm_triage_verifier' / 'aipm_triage_authorizer', 'aipm_timeline_fn', 'MEMBER')` 均为假（不可 SET ROLE）。
- A11-5 `has_table_privilege('aipm_app', 'goal_chat.discussion_timeline_entry', ...)` 对 INSERT/UPDATE/DELETE/TRUNCATE 均为假。
- A11-6 `has_column_privilege('aipm_app', 'goal_chat.goal_discussion'/'subject_discussion', 'next_sequence', 'UPDATE')` 为假且表级 UPDATE 为假。
- A11-7 `has_function_privilege('aipm_app', 'goal_chat.append_discussion_timeline_entry(uuid,uuid,text,uuid,text,uuid,uuid,uuid)', 'EXECUTE')` 为真。
- A11-8 `pg_proc`/`pg_roles`/`proconfig`/`prosrc`：三函数 `search_path` 精确匹配 `^search_path=\s*goal_chat\s*,\s*core\s*,\s*pg_temp\s*$`；append 函数 `prosecdef=true` 且 `proowner -> aipm_timeline_fn`（NOLOGIN 非超管）；三函数 `prosrc` 不含 `timeline_allocated` 与 `current_setting(`（不依赖调用者可设置 GUC）。
- A11-9 `aipm_timeline_fn` 最小对象权限在位：entry INSERT/SELECT；两个 discussion 的 `next_sequence` UPDATE 与 SELECT；goal_chat/subject SELECT 与 `id` 列 UPDATE 行锁权限。
- A11-10 `aipm_timeline_fn` 无 entry UPDATE/DELETE/TRUNCATE、无 `goal_chat` schema CREATE。

迁移后只读核验 0085 §4 **D-7** 同步扩展（全部 `violations` 应为 0）：新增 `timeline_fn_missing_schema_usage`、`timeline_fn_member_of_runtime_or_public`、`runtime_role_can_set_role_to_timeline_fn`、`app_missing_append_execute`、`append_function_not_security_definer_or_owner_mismatch`、`timeline_function_missing_fixed_search_path`、`timeline_function_depends_on_forbidden_guc`、`timeline_fn_missing_minimal_object_privileges`、`timeline_fn_has_excess_privileges`，并将既有 `app_has_direct_entry_write` 补充 TRUNCATE、`app_has_next_sequence_update` 补充表级 UPDATE 检查与 `FROM (SELECT 1) s` 子句（保证单行 0/1 违规语义）。

> **诚实说明**：上述断言是**数据库部署/迁移时实际执行的 SQL 断言定义**；本轮未连接任何 PostgreSQL，未实际运行 A11/D-7，也未观测任何 catalog 输出。测试脚本 `TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sql` §B 复制同一 catalog/ACL 谓词供隔离测试环境验证；其状态同为「已定义、尚未执行」。

## 5. 测试实际执行情况（分级）

**本轮未连接任何 PostgreSQL、未执行迁移、未运行任何 SQL/shell 测试。没有任何测试被实际执行或通过。** 不得将静态 SQL 审查等同于 PostgreSQL 测试结果。

| 分级 | 内容 |
|---|---|
| **已实际执行并通过** | 无（0 项）。|
| **已定义但尚未执行（可执行脚本已提供，需隔离测试 PostgreSQL）** | 见下 `TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh` / `.sql`；BT-ISO-01…08、BT-CAP-07…12；以及既有 BT-TXN / BT-TOCTOU / BT-CAP-01…06 / BT-AUTH / BT-SNAP / BT-MIG / BT-TL / CT-TL / FT 全部仍为「已定义、尚未执行」。|
| **需要后续 Backend / React 实现任务执行** | 上述全部 BT 断言由后续 Backend 实现任务（建议 DEV-TASK-176，未激活/未创建）在真实隔离测试 PostgreSQL 上执行；FT/UI 断言由 React 实现任务（建议 DEV-TASK-177，未激活）执行。|

### 5.1 脚本与覆盖映射

- `TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh`：双事务并发驱动（FIFO 持锁 psql 会话 + 独立 psql 进程 + 行数/耗时/错误验证）：
  - BT-ISO-01 READ COMMITTED 分诊先取得锁 → 撤销等待后提交：台账行保留、撤销行 1 行、等待耗时 ≥800ms。
  - BT-ISO-02 READ COMMITTED 撤销先取得锁 → 分诊等待后 `triage_authorization_revoked`、台账零新增。
  - BT-ISO-03a/03b READ COMMITTED 批次关闭与分诊并发（双向）：先分诊则关闭等待且既有分诊保留；先关闭则分诊等待后 `triage_batch_closed` 零台账行。
  - BT-ISO-07 多分诊并发（`AIPM_TEST_MULTI_SUBJECT_IDS` N=8 不同 inactive subject，全部提交、无死锁）。
  - BT-ISO-08 回滚后重试（分诊回滚零台账、重试成功；撤销回滚无撤销行）；撤销已提交后分诊被拒；如提供 `AIPM_TEST_MIGRATION_0085_SQL`，实际执行 0085 文件并断言 `migration_0085_triage_authorization_revoked` 且旧 schema 完整保留（整体回滚）。
- `TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sql`：单会话与角色切换测试（`\connect` 到 verifier/authorizer/app 真实角色；管理员仅用于 catalog 与负向构造）：
  - BT-ISO-04/05/06：REPEATABLE READ 下 `revoke_owner_decision`、`record_owner_decision_verification`、`open_triage_batch`、`close_triage_batch`、`record_subject_legacy_triage` 全部被 `triage_transaction_isolation_unsupported` 拒绝且零业务行变化；SERIALIZABLE 下五个受控入口全部按策略拒绝并零写入。
  - BT-CAP-07/08/09/10：`aipm_app` 调用 append 成功且返回 `next_sequence+1`、原子递增；`aipm_app` 直插 entry 被拒（42501）；直改 `goal_discussion`/`subject_discussion` `next_sequence` 被拒；`SET LOCAL goal_chat.timeline_allocated='1'` 后直插仍被拒；`SET ROLE aipm_timeline_fn` 被拒（42501）。
  - BT-CAP-06/11/12：以真实 catalog/ACL 谓词核对 A11-1…A11-10；管理员边界内 `REVOKE USAGE ON SCHEMA goal_chat FROM aipm_timeline_fn` 后 catalog 谓词检出缺失、恢复后通过；`REVOKE INSERT ON discussion_timeline_entry FROM aipm_timeline_fn` 后 `aipm_app` 调 append 明确失败、恢复后完整调用成功。
- 脚本头注环境前置：隔离测试 PostgreSQL（非生产）、0076–0083 旧 schema + 0084 阶段 A（+ 0085 已应用用于 B/C/D 段）、inactive subject/decision/batch/active discussions fixtures、五个角色建立；DSN URI 与 fixture 环境变量见脚本头；管理员/超级用户信任边界已显式标注，不构造「阻止超级用户」的通过声明。

## 6. 未解决事项与需控制会话关注点

1. **关闭批次后既有分诊记录的 G-2 语义（任务书测试条目表述与既有已接受语义的张力）**：本轮任务书测试要求出现「撤销或关闭已提交后，后续 G-2 迁移必须拒绝使用对应分诊记录」。修订轮 4 已接受（且 runbook B-5 时序依赖）的语义是：**关闭批次只阻止后续新增分诊，不使关闭前已提交的分诊决定失效**（除非授权随后被撤销）；`close_triage_batch` 注释、0085 G-2 与 runbook 均按此实现；`migration_0085` 在批次关闭之后才执行（B-5 关闭批次 → 阶段 C 0085），若关闭即令既有决定失效，正常迁移流程将无法执行。本轮未擅自改变该产品/流程语义：**撤销已提交 → G-2 抛 `migration_0085_triage_authorization_revoked`；关闭已提交 → 后续分诊被拒 `triage_batch_closed` 且零台账行，既有已提交行按已接受语义被 G-2 接受**。测试登记 BT-ISO-08 已按此写明；若项目控制会话/Owner 期望「关闭即作废既有记录」，需作为语义变更另行裁决，不在本轮范围。
2. **测试全部未执行**：本机/本轮无可用隔离测试 PostgreSQL 环境，未执行迁移/测试脚本；所有 BT 断言仍需 Backend 实现任务实际执行，A11 权限断言与 D-7 查询仅在静态 SQL 审查层核对。
3. **测试脚本首版未在数据库上调试**：`TEST-ROUND-5-ISOLATION-AND-CAPABILITY.sh/.sql` 为按 PostgreSQL/psql 语义编写的可执行脚本首版，执行前应由测试环境 owner 按头注核对 fixture 变量与 DSN 格式（URI）、必要时修正 meta-command/变量细节；这不改变测试定义与断言本身。
4. **管理员/属主/超级用户信任边界**：`aipm_migrator` 拥有表/触发器 DDL 属主能力、DBA/超级用户可绕过所有权限与触发器；数据库层不声称防御超级用户，也不声称防御可禁用触发器/改函数属主的受信属主。
5. **连接池默认隔离级别**：Backend 实现任务必须保证可信服务对上述入口使用 `READ COMMITTED`（显式或默认）；若框架/连接池改为 REPEATABLE READ/SERIALIZABLE，受控函数会 fail-closed 拒绝（需在实现任务中配置与验证）。
6. U-5 / U-6 仍为待 Owner 决策事项，本轮未改变其状态；其他历史未决/知情点保持原报告记录。

## 7. 冻结内容未被修改的证据

本轮只改 `result/DEV-TASK-174/**` 内文件；开工基线 `b998e253…` 至内容提交 `15ea7764…` 的 `git diff --name-only` 仅包含本报告 §2 所列 7 个既有文档 + 2 个新增测试脚本（本报告提交再新增本报告）；rebase 期间主线新增的 `b998e253..52c8ccee` 仅涉及 `docs/开发/任务/` 与 `result/DEV-TASK-178/`，与 `result/DEV-TASK-174/**` 零重叠；无任何其他路径变更。冻结项逐一核对：

| 冻结内容 | 本轮状态 | 证据 |
|---|---|---|
| B1 Root Subject 迁移顺序（0084 阶段 A + 0085 单事务 S0–S12） | 未重新打开 | 0085 S0–S12 顺序、S1/S3/S8 步骤与顺序依赖核对表未改；本轮仅在 S9-5 增 schema USAGE 授权、S12 A11/D-7 增断言、S9 前函数无改动 |
| B2-2 Subject 归属二次验证 | 未重新打开 | `record_subject_legacy_triage` 的初次读取→GoalChat/Subject 锁定→三元组/tenant/purpose/target/status 复核逻辑完全保留；仅在函数首句新增隔离级别断言，并将 `v_actor` 初始化移至断言之后（错误优先级：隔离级别先于身份/归属，不改变锁定与归属语义） |
| R1、R3、R4、R7、R8 | 未重新打开 | 恰一互指 FK、PM-14 锁序（本轮未增删锁）、指针/废除保护触发器等 DDL、命名/幂等、审计结论均未修改 |
| HCI-01 V0.4 产品语义 | 未修改 | 未触碰 V0.4 正式文件；UI/HTTP 产品语义未改；冲突矩阵 §9 附记明确保持已接受语义 |
| Timeline 跨类型唯一性设计 | 未修改 | `uq_timeline_entry_discussion_sequence` 等唯一约束/索引未改；D-7 未改其检查语义 |
| Timeline 严格追加总体架构 | 未修改 | GUC 废弃、`aipm_timeline_fn` 专用函数执行角色、触发器 `current_user` 校验、`next_sequence` 精确 +1 均保持；本轮仅补 schema USAGE 与 catalog 断言 |
| `{v,g,d,s,k}` 游标契约 | 未修改 | `HTTP-API-CONTRACT-CANDIDATE.md` 本轮未改；追溯矩阵/冲突矩阵确认游标语义不变 |
| U-5 / U-6 Owner 决策状态 | 未修改 | 冲突矩阵 §9 与报告均记明 U-5/U-6 仍为待 Owner 决策事项 |

## 8. 合规结论

- 未修改 `ai-pm` / `ai-pm-frontend` 实现仓库；未修改中央 `protocol`、HCI-01 V0.4 正式文件、Owner Decision Record、Task Register / Status Board、其他 DEV-TASK 交付物。
- 未创建或激活 DEV-TASK-176/177 或其他任务；未连接生产数据库、未执行正式迁移；未合并 PR、未部署。
- 未自行宣布 PASS / ACCEPT / COMPLETED；未要求另行安排独立评审。
- 交付状态：**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**。
---

**修订轮 6 附记（2026-12-27；仅追加，不改写上文历史结论）**：本报告形成于 DEV-决策-031/032 之前，其中「U-5/U-6 未决/待 Owner 决策」「清空重建仍为候选」以及 React 前端方向 / Idevance/frontend / PR #7 / DEV-TASK-165/167 / OD-01…OD-04 相关表述，均已被 main 上的 [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1 U-5 Option A 映射保留 + 迁移前盘点/可恢复备份及恢复验证证据；D32-2 U-6 Alpha 不提供引用移除；D32-3 Vue 3 Idevance/ai-pm-frontend 唯一规划前端）与 [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) supersede。本报告保留为历史记录；当前状态与交付结论以修订轮 6 报告及候选文档为准；本轮未执行任何数据库/SQL/迁移/前端测试。
