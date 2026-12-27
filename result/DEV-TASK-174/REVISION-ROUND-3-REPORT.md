# DEV-TASK-174 — 修订轮 3 报告（B2 / B3）

- 任务：[DEV-TASK-174 — HCI-01 V0.4 实现就绪设计：物理模型、API 与 UI 契约收敛](../../docs/开发/任务/DEV-TASK-174-HCI-01-V0.4实现就绪设计-物理模型API与UI契约.md)
- 复核来源：项目控制会话对修订轮 2 的直接复审结论 **NEEDS REVISION**——仅两个阻塞：B2（inactive 分诊的 Owner 授权可信性及分诊快照完整性）、B3（统一 Timeline 严格追加、不可变性及 keyset pagination 稳定性）。**B1 已通过静态审查，不得重新打开；不得借本轮机会重新设计其他已通过内容。**
- 日期：2026-12-27
- **最终状态**：**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**（不自行宣布 PASS / ACCEPT / COMPLETED；不要求另行安排独立评审，由项目控制会话直接复审）

---

## 1. 实际基线 SHA

| 项 | 值 |
|---|---|
| 仓库 | `Idevance/dev-ai-om`（`git@github.com:Idevance/dev-ai-om.git`） |
| 修订轮 2 最终提交（任务书指定最新基线） | `1e7dbef6adb8f6fba552983e711c8888f9920d63` |
| 本轮开始时 `git fetch origin --prune` 后 `origin/main` | **`1e7dbef6adb8f6fba552983e711c8888f9920d63`** |
| `merge-base --is-ancestor 1e7dbef6... origin/main` | 通过（YES，修订轮 2 交付即主线 HEAD） |
| `result/DEV-TASK-174/**` 与修订轮 2 交付一致性 | 15 文件、工作区零漂移，基线即修订轮 2 原样 |
| 工作区/其他任务活动 | 主工作区 `D:/projects/dev-ai-om` 被另一会话占用（`docs/dev-task-170-auth-session-r4-v41`，含未提交改动）；既有 `dev-ai-om-wt174` 在 `main` 落后 13 提交；`origin/main` 含 DEV-TASK-178 登记提交（1994eacb 等），均不触碰 `result/DEV-TASK-174/` |
| 本轮工作区 | 独立 worktree `D:/projects/dev-ai-om-wt174-r3`，分支 `docs/dev-task-174-revision-round-3`，自 `1e7dbef6` 切出；未回退/覆盖任何其他任务提交 |

## 2. 最终 HEAD SHA

**最终 HEAD SHA = 本报告提交（`git log -1` 输出的提交哈希）**。提交哈希无法在自身内容中自包含；本轮交付链最后一份内容提交为 `34c33c9b33d8004261b9d83c079dbedc22fe8a03`，其后紧随单一提交新增并定稿本文件，即最终 HEAD。推送完成后以 `git rev-parse origin/main` 为准。

## 3. 提交列表

| 顺序 | SHA | 说明 |
|---|---|---|
| 基线 | `1e7dbef6adb8f6fba552983e711c8888f9920d63` | 修订轮 2 交付（origin/main 起点） |
| 1 | `bc43a4697633470d248b69c1146bddb3e83288bf` | `docs(DEV-TASK-174): round 3 B2 trusted triage authorization/snapshot and B3 strict append SQL`（0084/0085 SQL + 物理模型） |
| 2 | `062e04f26160a038a3ba0cd08f670ec70a4a61b4` | `docs(DEV-TASK-174): round 3 B3 keyset pagination contract and append-path sync`（HTTP / UI / IVP） |
| 3 | `34c33c9b33d8004261b9d83c079dbedc22fe8a03` | `docs(DEV-TASK-174): round 3 test registers, conflict matrix, followup decomposition and README`（冲突矩阵 / 追溯矩阵 / 任务拆分 / README / 执行报告） |
| 4（最终） | 本报告提交（最终 HEAD，见 §2） | `docs(DEV-TASK-174): add revision round 3 report (B2/B3, REVISION_DELIVERED pending review)` |

## 4. 修改文件清单及 diff 范围

全部修改严格位于 `result/DEV-TASK-174/**`（10 个修改 + 1 个新增；历史报告 `REVISION-ROUND-1/2-REPORT.md`、`SOURCE-AUDIT-BASELINES-2026-12-27.md`、`DISPATCH-PROMPT.md`、`V04-REVISION-CANDIDATES.md` 作为历史证据/无语义冲突，保持字节不变）：

| 文件 | 提交 | 变更范围与要点 |
|---|---|---|
| `MIGRATION-0084-0085-EXECUTABLE-SQL.md` | #1 | §0 角色前置；§1.1 旧 CHECK 处理；§1.2 阶段 A DDL 重写（6 张 append-only 授权/分诊表、13 项快照与 SHA-256 摘要函数、角色权限收敛、受控 SECURITY DEFINER 函数）；§2 runbook；§3 S0 G-2（锁行 + 完整快照/授权）、S0-b 快照、S3-7 二次验证、S9 统一写入函数与不可变/单调守卫触发器与权限收敛、S11 函数签名、S12 A7/A10；§4 D-5/D-7；§5 依赖表 |
| `BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md` | #1 | 修订轮 3 要点；PM-15 严格追加写入函数与现有 Message/Reference/Worker 调用路径收敛、删除/归档/撤销策略；PM-12 事务表；§4.0 角色前置；§4.4 S0/S3/S9/S12；§4.5 G-2/分诊程序；§4.6 测试要求；§5 索引清单；§6 边界 |
| `HTTP-API-CONTRACT-CANDIDATE.md` | #2 | §2 分诊授权不入 REST；§3.1 单 `sequence ASC` 排序键、`{v,g,d,s,k}` 游标编解码/校验/分页稳定性 6 条；§3.2/§3.3 统一写入函数调用路径；§5 并发策略；§7 迁移点 |
| `UI-INTERACTION-SPEC-V2.0-CANDIDATE.md` | #2 | 头部；§5.1 单 `sequence` 排序键与严格追加/不可变语义；AC-UI-221 游标绑定与不本地排序 |
| `IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md` | #2 | 头部；§9 timeline 行 `{v,g,d,s,k}`/单 `sequence` 排序/空页不推进游标、消息与引用统一取号函数；不变式增补严格追加/不可变/分诊授权 |
| `V04-CONFLICT-MATRIX.md` | #3 | 头部；§3 U-5 行（可信授权与完整快照）；新增 §7 修订轮 3 附记 |
| `TRACEABILITY-MATRIX-OQ-I-AC.md` | #3 | 头部/基线；§6 R5/R6；§7.2 BT-TL-09/10 严格化；新增 §7.4 BT-AUTH-01…08 / BT-SNAP-01…08、§7.5 B3 16 项必测映射与执行分级 |
| `FOLLOWUP-TASK-DECOMPOSITION.md` | #3 | 头部；§1 176 Backend 的 Goal/文件边界/拆片 T-B0…T-B5/验收/禁止/Owner 决策点 2；§2 177 UI 游标契约 |
| `README.md` | #3 | 状态、修订轮 3 基线与摘要、新增 §3 修订轮 3、Artifacts 表 |
| `EXECUTION-REPORT-2026-12-27.md` | #3 | 新增 §13 修订轮 3 附记（含只读源码审计证据） |
| `REVISION-ROUND-3-REPORT.md` | #4 | **新增**：本报告 |

---

## 5. B2 授权机制设计及权限矩阵

### 5.1 只读源码审计结论（不虚构接口）

实读 `Idevance/ai-pm`（只读，未修改）：

| 事实 | 证据位置 | 结论 |
|---|---|---|
| 可信身份链 | `apps/pm-api/src/auth.rs`：lmms token-service RS256 JWT → JWKS 本地验签 → `core.principal_identity` 映射 → `AuthedPrincipal{tenant_id, principal_id, auth_mode}`；`require_active` fail-closed | 已有可信人类身份体系，客户端不可自报 |
| 人类身份与范围授权 | `crates/pm-application/src/goal_chat/mod.rs:214-226` `is_active_human`（查 `core.principal` `kind='human' AND is_active`）；`:237-299` `ensure_scope_access`（OwnerScope Project/Product XOR + active human） | 复用，不新建第二套身份 |
| `core.principal` 结构 | `migrations/0001_baseline.sql`：`id uuid, kind ∈ {'human','dev_agent','ai_pm','service'}, is_active bool, display_name`；`governance.approval_request.decided_by uuid REFERENCES core.principal(id)` 先例 | `decided_by` 可且必须 FK 到真实 principal |
| 权限收敛先例 | `migrations/0066_fixture_team_lockdown.sql`：`REVOKE EXECUTE ... FROM PUBLIC` + `SECURITY INVOKER` 明示 | 具备 REVOKE/GRANT 先例 |
| 当前部署事实 | `apps/pm-api/src/main.rs` 启动时以同一 `DATABASE_URL` 调 `sqlx::migrate!` 并建业务连接池；`0066` 注释明示「pm-api 以迁移角色运行」 | **当前无迁移/运行时角色分离，无分诊授权服务，无外部 ODR 数据库验证接口**——列为实现前置依赖，不假设已存在 |
| 旧 Subject 快照列 | `migrations/0076`（`parent_subject_id/fork_message_id/title/description/status/created_at/updated_at`）、`0077`（`cognition_digest`）、`0078`（`cognition_digest_version`） | 完整快照 13 项字段来源确定 |

### 5.2 授权链与信任边界

```text
外部 Owner Decision Record（dev-ai-om 受控仓：git commit SHA + 文件 SHA-256）
   │ 真实性由「可信验证服务」核验（服务侧 git/hash 校验；DB 不读外部文件）
   ▼
goal_chat.subject_triage_owner_decision（append-only，持久化验证结论）
   │  decision_id / tenant_id / purpose / target_migration / owner_principal_id
   │  / verified_by / verified_at / external_git_commit_sha / external_artifact_sha256
   ▼
subject_triage_batch（open_triage_batch：tenant/purpose/target/authorized_by/
   │                  authorization_ref 全部由 DB 从有效决策派生，不接受调用者传值）
   │  ├─ subject_triage_authorization_revocation（append-only 撤销，撤销后全局失效）
   │  └─ subject_triage_batch_closure（append-only 关闭，只阻止新增分诊）
   ▼
subject_legacy_triage（append-only；decided_by FK core.principal，由 DB 从已认证
                      会话身份派生；完整快照 + snapshot_digest；无 p_decided_by 参数）
   ▼
0085 S0 G-2 / S3-7 / S12 A7,A10 → 状态映射（abolished_at = decided_at）
```

- **身份派生与实核**：可信服务在 JWT 验签 + `is_active_human` + `ensure_scope_access` 通过后，于事务内 `SET LOCAL app.owner_principal_id = <core.principal.id>`；受控函数 `triage_actor_principal_id()` 读取该 GUC 并**再次查 `core.principal`（`kind='human' AND is_active`）**。`SET LOCAL` GUC 本身不是安全边界（可被任何角色设置），真正边界是能力角色 EXECUTE 授权 + `core.principal` 实核 + 决策 Owner/受托人匹配。禁止连接池跨主体复用未重置会话。
- **授权撤销**：`revoke_owner_decision` 仅由 `aipm_triage_verifier`（Owner/受托人）写入 append-only 撤销行；撤销后新分诊函数抛 `triage_authorization_revoked`，0085 G-2 抛 `migration_0085_triage_authorization_revoked` 全回滚；撤销不可恢复，须重新出具 Owner 决策（新 decision 行）。
- **批次关闭**：`close_triage_batch` 写 append-only 关闭事件；关闭后 `record_subject_legacy_triage` 抛 `triage_batch_closed`；既有决定继续有效（除非其授权决策已撤销）。
- **重复提交与改判**：同 outcome/decided_by/decided_at/rationale/batch/`snapshot_digest` 幂等返回既有 revision；改判或快照变化追加新 revision，`subject_legacy_triage_effective` 取最新。
- **审计追溯**：任意分诊行 → `migration_batch` → `authorization_ref` → 外部 ODR 的 git commit SHA、文件 SHA-256、签署 Owner principal、验证人与验证时间；6 张治理表全部受 `subject_legacy_triage_append_only` 触发器保护（禁 UPDATE/DELETE/TRUNCATE）。

### 5.3 权限矩阵（目标部署态；角色为能力边界，非第二套用户身份）

| 数据库对象 | `aipm_migrator` | `aipm_app` | `aipm_triage_verifier` | `aipm_triage_authorizer` |
|---|---|---|---|---|
| 6 张授权/分诊治理表 SELECT | 是 | 是 | 是 | 是 |
| 6 张治理表 INSERT/UPDATE/DELETE/TRUNCATE | 属主（仅函数/迁移内受控写） | **否（REVOKE）** | **否（REVOKE）** | **否（REVOKE）** |
| `record_owner_decision_verification` / `revoke_owner_decision` | 属主 | **否** | **是** | 否 |
| `open_triage_batch` / `close_triage_batch` / `record_subject_legacy_triage` | 属主 | **否** | 否 | **是** |
| `subject_triage_snapshot*` 只读辅助函数 | 属主 | 是 | 是 | 是 |
| `append_discussion_timeline_entry`（见 §8） | 属主 | **是（唯一运行期取号入口）** | 否 | 否 |
| `discussion_timeline_entry` 直接 INSERT/UPDATE/DELETE | 属主（0085 S4 回填、S9 后受触发器约束） | **否（REVOKE）** | 否 | 否 |

> 硬前置：`0084 §1.0` 校验四角色存在，缺失即 `migration_0084_role_precondition_failed` fail-closed。当前单角色部署下数据库无法区分普通应用与授权分诊，故必须先完成角色分离才允许启用分诊与正式迁移（见 §15）。

## 6. B2 快照字段与比较矩阵

完整快照由 `goal_chat.subject_triage_snapshot(s)` 构造规范化 `jsonb`（`timestamptz` 统一 UTC 微秒文本、`jsonb` 规范化键序），摘要 `snapshot_digest = encode(sha256(convert_to(snapshot::text,'UTF8')),'hex')`（PostgreSQL 内置 `sha256`，无扩展依赖），由 DB 从 `FOR UPDATE` 锁定的 `subject` 行计算，调用者不可传值。

| 快照字段 | 影响迁移结果 | G-2 / S3-7 比较方式 | 说明 |
|---|---|---|---|
| `id`（Subject ID） | 是（主键/分诊定位/映射） | `s.id = t.subject_id` 精确 | 与快照字段同时校验 |
| `tenant_id` | 是（作用域/FK/授权 tenant） | 精确 `=` + 摘要 | 与决策 tenant 一致 |
| `goal_chat_id` | 是（作用域/FK/GoalChat 首锁） | 精确 `=` + 摘要 | — |
| `status`（原始） | 是（必须为 `inactive`；决定映射） | `s.status = t.original_status = 'inactive'` + 摘要 | 非 inactive 有效决策 → `migration_0085_stale_triage_decision` |
| `is_root`（派生） | 是（root 归档/GoalDiscussion 映射） | `t.is_root = (parent IS NULL AND fork IS NULL)` + 摘要 | 复核派生一致性 |
| `parent_subject_id` | 是（`derived_from_subject_id`、root 直接子行 `legacy_root_subject_id` 判定） | `IS NOT DISTINCT FROM`（NULL 安全）+ 摘要 | 修订轮 2 未比较，本轮补齐 |
| `fork_message_id` | 是（root/派生形状、旧 CHECK 关联） | `IS NOT DISTINCT FROM` + 摘要 | 修订轮 2 未比较，本轮补齐 |
| `title` | 是（root 归档 `subject_legacy_root.title`、历史展示） | `IS NOT DISTINCT FROM` + 摘要 | 修订轮 2 仅保存**未比较**，本轮补齐 |
| `description` | 是（root 归档） | `IS NOT DISTINCT FROM` + 摘要 | 本轮补齐 |
| `created_at` | 是（复制到 `subject_legacy_root` / `subject_discussion`） | 精确 `=` + 摘要 | 本轮补齐 |
| `updated_at` | 是（变更探测 + root 归档） | 精确 `=` + 摘要 | 仅作辅助，不再唯一依赖 |
| `cognition_digest` | 是（root 归档 JSONB） | `IS NOT DISTINCT FROM`（jsonb 语义相等）+ 摘要 | 本轮补齐 |
| `cognition_digest_version` | 是（root 归档版本计数） | 精确 `=` + 摘要 | 本轮补齐 |
| `snapshot_digest`（SHA-256） | 纵深防御（规范化摘要） | DB 重算并与台账 `snapshot_digest` 比对 | 逐字段精确比较 + 摘要双重校验，防单点漏检 |

**问题回答**：
1. *哪些字段会改变迁移结果*：上表全部 13 项（含根判定、父级/legacy_root 留痕、归档表字段、状态映射）；另有关联表输入（message 映射、activation/refresh 计数、output owner 签名）由 S0-b 快照与 S12 A1–A10 事务尾断言覆盖。
2. *哪些字段需要逐字段比较*：全部 13 项均逐字段比较（`IS NOT DISTINCT FROM` 处理 NULL），并同步比较摘要。
3. *是否采用行版本号或内容摘要*：采用**规范化内容摘要 SHA-256**，不采用 `xmin` 作权威版本——旧 schema 无行版本列，且 PostgreSQL `VACUUM FREEZE` 会改变 `xmin` 表示导致假阳性；`updated_at` 也可能被绕过，故二者均不作为唯一依据。
4. *如何防止比较之后、迁移之前变化*：G-2 在 0085 单事务内按 PM-14 锁序锁定 `goal_chat` 与全部 inactive `subject` 行至 COMMIT；阶段 B 期间不向旧表加冻结触发器（保持旧应用兼容），改由 pending 视图与 G-2 检出并要求重新分诊；0085 执行窗口由 G-1 静止 + 部署写冻结保障。
5. *正式迁移是否同事务锁定相关 Subject 行*：**是**（S0 `FOR UPDATE`，持有至 COMMIT），S3-7 在改判前二次验证。
6. *是否需要阻止分诊期间相关数据被修改*：数据库侧不静默阻断旧应用准备期写入（避免破坏兼容），而是**检测并 fail-closed**（pending 精确列出 `changed_fields`）；迁移事务内以行锁 + 静止前置阻断变更。

## 7. G-2 和迁移事务二次验证流程

```text
0085（单事务，S0→S12）
S0 G-0 schema 版本/旧表在位/0084 已应用
S0 G-1 静止：execution、cognition_refresh、member_assignment 无 queued/running
S0 G-2-a 锁序首锁：按 (tenant_id, goal_chat_id) 升序 SELECT ... FROM goal_chat FOR UPDATE
S0 G-2-b 锁行：SELECT ... FROM goal_chat.subject WHERE status='inactive' ORDER BY id FOR UPDATE（持至 COMMIT）
S0 G-2-c 逐行检查：
   ├─ 缺有效决策        → migration_0085_inactive_untriaged
   ├─ 决策授权已撤销/tenant/purpose/target 不符 → migration_0085_triage_authorization_revoked
   ├─ NOT subject_triage_snapshot_matches(s,t) → migration_0085_triage_snapshot_conflict
   └─ 有效决策指向非 inactive 行 → migration_0085_stale_triage_decision
S0-b 迁移前快照临时表（含输出 owner 签名、root/activation/refresh 计数、授权决策数、台账签名）
S1–S3-6 建新对象 → 回填 Discussion → 改名 → 归档 root → 迁 root activation/refresh
S3-7 事务内二次验证（DO $reverify$）：
   └─ 再次逐字段/摘要 + 授权有效性检查 → migration_0085_triage_secondary_verification_failed
   └─ 通过后才 UPDATE status = t.outcome，abolished_at = CASE abolished THEN t.decided_at END
S3-8 建新状态/形状 CHECK（旧 CHECK 在 S3-4 已删，同一事务无中间态可见）
S4–S8 重锚定消息/重编号/统一时间线回填/execution/output/goal_chat/删 live root
S9 建 append_discussion_timeline_entry + 严格追加/不可变/单调守卫 + 权限收敛
S10 PM-10/PM-10-B 触发器；S11 DROP 阶段 A 函数与 main_conversation
S12 事务尾断言 A1–A10（含 A7 迁移后快照/授权来源复核、A10 决策数与台账签名未变）
COMMIT：PostgreSQL 再校验全部 DEFERRABLE FK；任一失败整体 ROLLBACK 回「旧 schema + 0084 台账」
```

- `subject_triage_snapshot_matches_poststatus(s,t)` 用于 S12 A7 与 §4 D-5：把已改判行的 `status` 还原为 `'inactive'` 后重算摘要并逐字段复核，避免用改判后行去做原快照比较而必然失败。
- `snapshot_digest` 与逐字段比较同时生效；任一不一致 fail-closed。

## 8. B3 序号分配事务

**修订轮 2 的缺陷**：`trg_timeline_entry_sequence_guard` 仅断言 `NEW.sequence <= next_sequence`，当 `next_sequence=10` 时允许直接 SQL 插入 `sequence=7`（无唯一冲突），破坏严格追加与 keyset 分页。

**修订轮 3 方案（数据库统一写入函数 + 严格相等守卫 + 权限收敛）**：

```sql
-- 唯一合法运行期入口（SECURITY DEFINER；SET search_path = goal_chat, core, pg_temp；
-- 仅授予 aipm_app EXECUTE；REVOKE EXECUTE FROM PUBLIC）
SELECT goal_chat.append_discussion_timeline_entry(
    p_tenant_id, p_goal_chat_id, p_discussion_kind, p_discussion_id,
    p_entry_kind, p_entry_id, p_message_id, p_context_reference_id);
-- 1) goal_chat 行 FOR UPDATE（R3 首锁；非 active → goal_chat_not_active）
-- 2) subject 路径按 PM-14 先锁目标 subject（status='active'）再锁 subject_discussion（status='active'）；
--    goal 路径锁 goal_discussion；archived/legacy_inactive → discussion_archived
-- 3) UPDATE target_discussion SET next_sequence = next_sequence + 1 RETURNING → v_next（唯一线性化点）
-- 4) 防御断言 v_next = COALESCE(max(entry.sequence),0) + 1（同锁下稳定）
-- 5) SET LOCAL goal_chat.timeline_allocated = '1'；INSERT discussion_timeline_entry(sequence = v_next)
--    BEFORE 触发器要求 分配凭据 = '1' 且 NEW.sequence = 当前 next_sequence（严格相等）
-- 6) RETURN entry；调用方同事务插入 message / context_reference（与 entry 1:1 互指）/ execution 后 COMMIT
```

- **调用路径收敛**：`POST .../messages`（幂等命中先重放、不取号）、`POST .../context-references`（同对命中先重放、不取号）、Worker 最终回复（fencing + write_epoch 栅栏后）全部改走同一函数；0085 S4 历史回填在 S9 建立函数/触发器之前以 `aipm_migrator` 完成，S9 后 `next_sequence = max(sequence)`。
- **约束与权限**：`REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON discussion_timeline_entry FROM PUBLIC, aipm_app`；`REVOKE UPDATE ON goal_discussion/subject_discussion FROM PUBLIC, aipm_app`（仅授权 `subject_discussion(status, archived_at)` 列）；`REVOKE DELETE ON message/context_reference`；`trg_timeline_entry_strict_append` 与 `trg_*_next_sequence_guard` 作纵深防御；`uq_timeline_entry_discussion_sequence` 保留作跨类型唯一最终兜底。
- **并发/回滚**：同一 Discussion 行锁串行化 Message 与 Reference 两类写入；取号与插入同事务，回滚撤销 `next_sequence`、登记行与子行，**不留下错误的 next_sequence 或空洞**；已提交序列恒为 1..n 连续。

## 9. B3 不可变性与删除策略

| 对象/操作 | 策略 |  enforcement |
|---|---|---|
| 已登记 Entry 的 `sequence` | **禁止修改** | `timeline_entry_immutable` 触发器 + 表级 REVOKE |
| 已登记 Entry 的 `discussion_kind` / `discussion_id` / 锚列 | **禁止修改** | 同上 + 子表复合延迟 FK 锚 |
| 已登记 Entry 的 `entry_kind` | **禁止修改** | 同上 + CHECK |
| 替换 `message_id` / `context_reference_id` | **禁止修改** | 同上 + `uq_timeline_entry_*` + `chk_timeline_entry_child_shape` |
| 删除已登记 Timeline Entry | **禁止物理删除** | `timeline_entry_immutable` BEFORE DELETE + 表级 REVOKE；序号不回收不复用 |
| 删除关联 Message / ContextReference | **禁止物理删除** | `timeline_child_immutable` BEFORE DELETE + REVOKE DELETE + 延迟 FK；来源消息不可删，引用永不断链 |
| 修改子表身份锚列（`sequence`/`timeline_entry_id`/Discussion 锚/`source_message_id` 等） | **禁止修改** | `timeline_child_identity_immutable` + 列级权限 |
| `Discussion.next_sequence` | 仅允许分配函数 +1，禁止回退/人工改 | `trg_*_next_sequence_guard` + 表级 REVOKE |
| Discussion 归档/Subject 废除 | 仅 status 翻转，不删历史；归档后拒绝新追加（409 `discussion_archived`），既有游标仍可读 | `append_discussion_timeline_entry` 校验 + 只读历史放行 |
| 历史物理删除 / 撤销或隐藏 | **不允许物理删除**；若未来需要撤销/隐藏，须以独立状态或审计记录另立方案并提交 Owner 决策，**本轮不新增产品生命周期语义**（U-6 仍待 Owner 决策） | 上述触发器 + §6 边界 |

## 10. Keyset Pagination 完整契约

| 问题 | 契约 |
|---|---|
| 排序键是否仅为 `sequence` | **是**：`ORDER BY sequence ASC`，Discussion 内唯一、严格递增、不可变、不回收 |
| `(sequence,id)` 是否仍有必要 | **否**：修订轮 2「等价于 `(sequence,id)`」表述废止，全链路（SQL/HTTP/UI/IVP/测试）仅保留单 `sequence` 排序，避免两套排序语义 |
| 游标是否包含 Discussion 身份及过滤条件 | **是**：`cursor = base64url_nopad(UTF-8(JSON {"v":1,"g":"<goal_chat_id>","d":"<discussion_id>","s":<last_returned_sequence>,"k":"all"\|"message"\|"context_reference"}))`；`tenant_id` 取自认证上下文，不信游标；`v=1`，`s` 为正整数且是**本页最后返回条目的真实 sequence**（非偏移量） |
| kind 过滤是否纳入游标上下文 | **是**：`k` 为生成游标时生效的过滤；请求显式 `kind` 与 `cursor.k` 不一致（含 `k='all'` 时请求显式 kind）→ `400 invalid_cursor`；省略 `kind` 且有游标 → 沿用 `cursor.k`；两者皆省略 → `k='all'` |
| 过滤条件变化时旧游标如何处理 | `400 invalid_cursor`，客户端从首屏重载且不静默重试旧游标；`g≠路径gcid` 或 `d≠路径did` 同样 `400 invalid_cursor` |
| 分页期间持续新增条目时的行为 | 新增只能取得 `next_sequence+1 > 任何已发出游标.s`（回滚无可见空洞、条目不可改不可删），因此**已发出游标不会遗漏晚到的旧序号**；已返回前缀稳定不重排不重复，新增仅出现在后续页或刷新后 |
| 重复请求同一游标是否稳定 | 无并发新增时字节等价；有并发新增时前缀相同、仅后续追加；空结果（含过滤无匹配）`entries:[]`, `next_cursor:null`, `has_more:false`，**不推进游标**，避免跳过未来匹配条目 |
| 历史条目是否可能在分页期间消失或改变顺序 | **否**：物理删除、修改 sequence/Discussion 归属/entry_kind 被数据库禁止；归档/终态后历史照常可读、游标继续有效；`limit` 1..100（默认 50），越界/非整数 → `400 invalid_limit`；`has_more` 由 `LIMIT limit+1` 判定，`next_cursor` 由本页最后一条真实 `sequence` 与生效 `k` 编码 |

## 11. 测试定义、实际执行情况及未验证边界

### 11.1 三级执行状态（严格区分）

| 状态 | 内容 |
|---|---|
| **已实际执行并通过** | **无数据库/迁移/SQL 测试。** 仅实际执行并通过：git 基线核验（fetch、祖先判定、零漂移、独立 worktree）、文档级静态 SQL 顺序与跨文档一致性核对、只读源码审计（ai-pm 身份/授权/迁移事实）。以上不构成功能测试通过。 |
| **已定义但尚未执行** | 全部 `BT-AUTH-01…08`、`BT-SNAP-01…08`、`BT-MIG-01…11`、`BT-TL-01…21`、`CT-TL-01`、`FT-TL-01`、`FT-LI-01`（定义见 [TRACEABILITY-MATRIX-OQ-I-AC.md](TRACEABILITY-MATRIX-OQ-I-AC.md) §6/§7.2/§7.4/§7.5 与 [MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md) §4；全部标注「已定义、尚未执行」）。 |
| **需要 Backend / React 实现任务执行** | `BT-AUTH`/`BT-SNAP`/`BT-MIG`/`BT-TL`/`CT-TL` → Backend 实现任务（真实 PostgreSQL + 真实并发连接 + 0076–0083 旧 schema fixtures + 角色分离前置）；`FT-TL-01`/`FT-LI-01` → React 实现任务（Vitest）；0084/0085 实际迁移执行另立部署任务并由 Owner 授权。 |

### 11.2 B2 必测 12 项覆盖（追溯矩阵 §7.4）

| # | 任务书必测项 | 用例 ID | 类别 |
|---|---|---|---|
| 1 | 无授权角色创建分诊批次 | BT-AUTH-01 | 数据库函数权限测试 |
| 2 | 无授权角色执行分诊 | BT-AUTH-02 | 数据库函数权限测试 + 服务端集成测试 |
| 3 | 普通用户伪造 `decided_by` | BT-AUTH-03 | 数据库函数权限测试 + 服务端集成测试 |
| 4 | 授权被撤销后继续分诊 | BT-AUTH-04 | 数据库函数权限测试 + 服务端集成测试 + 真实 PostgreSQL 并发测试 |
| 5 | 重复提交同一决策 | BT-AUTH-05 | 数据库约束测试 + 服务端集成测试 |
| 6 | 修改标题后快照校验失败 | BT-SNAP-01 | 数据库约束测试 + 服务端集成测试 |
| 7 | 修改父级关系后快照校验失败 | BT-SNAP-02 | 数据库约束测试 + 服务端集成测试 |
| 8 | 修改状态后快照校验失败 | BT-SNAP-03 | 数据库约束测试 + 服务端集成测试 |
| 9 | 修改 tenant / goal_chat 归属后校验失败 | BT-SNAP-04 | 数据库约束测试 + 服务端集成测试 |
| 10 | 分诊完成后、正式迁移前数据变化 | BT-SNAP-05 | 真实 PostgreSQL 并发测试 + 服务端集成测试 |
| 11 | 正式迁移事务中出现快照冲突 | BT-SNAP-06 | 真实 PostgreSQL 并发测试 |
| 12 | 迁移回滚后重新执行 | BT-SNAP-07 | 服务端集成测试 + 真实 PostgreSQL 并发测试 |

补充：BT-AUTH-06（批次关闭后新增分诊）、BT-AUTH-07（授权追溯链与 append-only）、BT-AUTH-08（伪造外部 ODR 验证）、BT-SNAP-08（`updated_at` 不变的其他字段变化仍检出）。

### 11.3 B3 必测 16 项覆盖（追溯矩阵 §7.2/§7.5）

| # | 任务书必测项 | 用例 ID | 类别 |
|---|---|---|---|
| 1 | 正常追加 | BT-TL-12 | 数据库函数权限测试 + 服务端集成测试 |
| 2 | 直接 SQL 插入旧 sequence（如 7 < next=10） | BT-TL-13 | 数据库函数权限测试 + 数据库约束测试 |
| 3 | 直接 SQL 插入大于 next_sequence 的 sequence | BT-TL-14 | 数据库函数权限测试 + 数据库约束测试 |
| 4 | 两个并发 Message 追加 | BT-TL-01 | 真实 PostgreSQL 并发测试 |
| 5 | 两个并发 Reference 追加 | BT-TL-02 | 真实 PostgreSQL 并发测试 |
| 6 | Message 与 Reference 并发追加 | BT-TL-03 | 真实 PostgreSQL 并发测试 |
| 7 | 分配序号后事务回滚 | BT-TL-04 | 真实 PostgreSQL 并发测试 + 数据库约束测试 |
| 8 | 修改已登记条目的 sequence | BT-TL-15 | 数据库约束测试 + 数据库函数权限测试 |
| 9 | 修改已登记条目的 Discussion 归属 | BT-TL-16 | 数据库约束测试 + 数据库函数权限测试 |
| 10 | 修改 entry_kind | BT-TL-17 | 数据库约束测试 + 数据库函数权限测试 |
| 11 | 删除已登记条目 | BT-TL-18 | 数据库约束测试 + 数据库函数权限测试 |
| 12 | 删除关联 Message / Reference | BT-TL-19 | 数据库约束测试 + 数据库函数权限测试 |
| 13 | Discussion 归档后追加 | BT-TL-20 | 数据库约束测试 + 服务端集成测试 |
| 14 | 分页过程中持续新增条目 | BT-TL-05 | 真实 PostgreSQL 并发测试 + 服务端集成测试 |
| 15 | kind 过滤后继续分页 | BT-TL-06 | 数据库约束测试 + 服务端集成测试 |
| 16 | 重复请求同一游标 | BT-TL-07 | 服务端集成测试 |

### 11.4 未验证边界

1. **未连接任何 PostgreSQL**：0084/0085 DDL/DML、角色/权限、SECURITY DEFINER 函数、触发器、约束与并发行为均未实跑；不宣称任何数据库测试通过。
2. **单角色部署未改造**：`aipm_migrator`/`aipm_app`/`aipm_triage_verifier`/`aipm_triage_authorizer` 与可信 ODR 验证服务均不存在于当前实现仓库，需实现任务先建；在此之前分诊与严格追加隔离不得宣称生效。
3. **旧库数据分布未核验**：alpha/本地库是否存在旧 `inactive`/root 行及其关联数据未检查（任务禁止连库）。
4. **外部 ODR 验证服务的具体载体**（ Owner 受控仓路径、签名/哈希校验流程、服务部署形态）待 Owner 决策与实现任务落地；数据库仅约束「必须有已持久化有效验证结论」。
5. **PostgreSQL 版本行为**：`sha256(bytea)`（PG 11+）、列级权限、SECURITY DEFINER + `SET search_path`、DEFERRABLE 复合 FK 在正常 PG 版本为标准特性，但仍需 BT 套件实跑确认。

## 12. 跨文档一致性检查

| # | 文档 | 本轮同步结果 |
|---|---|---|
| 1 | `BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md` | ✅ PM-15 严格追加/不可变/调用路径、PM-12、§4.0/4.4/4.5/4.6/5/6 同步 |
| 2 | `MIGRATION-0084-0085-EXECUTABLE-SQL.md` | ✅ 阶段 A 授权/快照 DDL、runbook、S0/S3-7/S9/S11/S12、§4 D-5/D-7、§5 同步 |
| 3 | `HTTP-API-CONTRACT-CANDIDATE.md` | ✅ §2 分诊不入 REST；§3.1 单 `sequence ASC` + `{v,g,d,s,k}`；§3.2/3.3 统一取号；§5/§7 |
| 4 | `UI-INTERACTION-SPEC-V2.0-CANDIDATE.md` | ✅ §5.1 单 `sequence` 排序 + 严格追加语义；AC-UI-221 游标绑定与不本地排序 |
| 5 | `IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md` | ✅ §9 timeline 行、消息/引用行、不变式同步 |
| 6 | `V04-CONFLICT-MATRIX.md` | ✅ §3 U-5 行 + §7 附记；U-5/U-6 分类与未决性质不变 |
| 7 | `TRACEABILITY-MATRIX-OQ-I-AC.md` | ✅ §6 R5/R6、§7.2 BT-TL-09/10、§7.4 BT-AUTH/BT-SNAP、§7.5 B3 16 项映射 |
| 8 | `FOLLOWUP-TASK-DECOMPOSITION.md` | ✅ 176 拆片 T-B0…T-B5、验收/禁止/Owner 决策点 2；177 游标契约 |
| 9 | `README.md` + `EXECUTION-REPORT-2026-12-27.md` | ✅ 状态、修订轮 3 基线、Artifacts、执行报告 §13 |
| 附查 | `V04-REVISION-CANDIDATES.md` | ✅ 核验 §A/§B 统一序列语义与严格追加/不可变一致，无冲突，未改动（历史报告亦保持原样） |

语义一致性：数据库（严格追加/不可变/单 `sequence`）、服务端 API（单 `sequence ASC`、`{v,g,d,s,k}`、`invalid_cursor`）、UI（不解析游标、不本地排序/自造序号、`invalid_cursor` 回退首屏）、验收标准（BT-AUTH/BT-SNAP/BT-MIG/BT-TL/CT-TL/FT）一致；`target_sequence` 仍仅存在于历史说明文字，DB/API/UI 字段统一为 `sequence`。

## 13. 与 HCI-01 V0.4 的一致性核验

- V0.4 已接受语义未修改：一等 Discussion、独立历史、显式引用保留来源身份/不复制正文、无 fork lineage、废除二次确认与在途守卫、指针仅 active 直接子分支、Output owner 恒 GoalChat、命名由用户控制。
- `discussion_timeline_entry`、`append_discussion_timeline_entry`、严格追加/不可变触发器是**序号完整性与分页稳定性物理机制**，不存正文、不是第二消息存储，不改变产品语义。
- B2 授权与分诊台账是**迁移治理数据**（独立 append-only 表），不向 V0.4 生命周期注入新状态；`legacy_inactive` 仍仅为迁移存量只读保留态，非 V0.4 生命周期状态。
- 分页契约（单 `sequence ASC`、严格追加不可变）与修订候选 §B §3/§5（Sequence 唯一严格递增不可复用、呈现序=统一序号序）一致；AC-UI-221/222 与 V0.4 I-03/I-06/I-23/NIT-4 不冲突。
- 未改 Owner Decision Record、HCI-01 V0.4、中央 `protocol/`、Task Register、Status Board。

## 14. 是否触及冻结内容及理由

| 冻结项 | 本轮状态 | 理由/影响 |
|---|---|---|
| B1 Root Subject 迁移顺序 | **未触及** | 修订轮 2 已通过静态审查；本轮仅修正 §3 文件头中旧步骤编号笔误的表述，S0–S12 顺序与 S1–S12 依赖表不变 |
| R1 GoalChat↔GoalDiscussion、Subject↔SubjectDiscussion 恰一 | **未触及** | 仅增强 B2/B3 数据表与守卫，不改动 PM-13 双向 NOT NULL/延迟 FK |
| R3 GoalChat 普适首锁及全局锁序 | **未触及** | 分诊函数与 `append_discussion_timeline_entry` 均遵守 `goal_chat 首锁 → subject → subject_discussion/goal_discussion`；S0 G-2 锁 `goal_chat` 后再锁 inactive `subject` |
| R4 当前方向指针与废除状态转换保护 | **未触及** | PM-10/PM-10-B 与 PM-11 未改 |
| R7 表达式唯一索引、正式名称确认及终态矩阵 | **未触及** | 命名 R7-2、幂等索引与终态矩阵未改 |
| R8 旧概念全文审计与文档欠账清单 | **未触及** | 冲突矩阵 §5 附录原样保留 |
| 已接受 HCI-01 V0.4 语义 | **未触及** | 见 §13 |
| U-5 / U-6 | **仍为待 Owner 决策** | U-5 补充可信授权与完整快照技术方案与前置依赖，未替 Owner 决定数据处置方案/分诊结果/ODR 载体；U-6 未新增移除或撤销语义 |

**结论**：无冻结内容被触及，无需最小变更豁免说明。

## 15. 未解决事项

1. **角色分离与可信 ODR 验证服务落地（B2 硬前置）**：当前 `pm-api` 单角色运行；需实现任务先建 4 个能力角色与可信验证服务并明确其部署形态，否则数据库无法保证「普通调用者不能绕过授权」。
2. **外部 Owner Decision Record 载体与签署身份（U-5 关联）**：受控仓路径、commit SHA、文件 SHA-256、Owner `core.principal.id` 及受托人名单待 Owner 决策；数据库只持久化验证结论，不读外部文件。
3. **无数据库执行证据**：所有 BT-AUTH/BT-SNAP/BT-MIG/BT-TL/CT-TL/FT 断言均未执行（见 §11），需在真实 PostgreSQL + 并发连接与 Role fixtures 下逐项验证；本轮不得表述为测试通过。
4. **旧库真实行分布未核验**：`inactive`/root 行规模、关联 message/execution/output 分布待授权环境盘点。
5. **存量 `legacy_inactive` 最终处置（U-5）**：仍属 Owner 未决决策；本轮仅提供只读保留与可信分诊机制。
6. **引用移除语义（U-6）**：V0.4 未定义，Alpha 不提供；Timeline Entry 不允许物理删除、不引入撤销/隐藏状态，未来若需须另立 Owner 决策。
7. **迁移编号与既有实现同步**：0084/0085 为规划编号，实现开工时须 `ls migrations/` 复核；若与已有迁移冲突按序顺延并在 SQL/runbook 同步字符串。
8. **既有任务边界**：PR #82 处置、DEV-TASK-166 文档重对齐、176/177 排期等仍由 Owner/控制会话决定；176/177 仅为候选建议号，未登记、未激活。

---

## 附：权限与工作边界核验

| 约束 | 实际状态 |
|---|---|
| 只读 `Idevance/dev-ai-om`、只读审计实现仓库 | 是（ai-pm 仅只读 git/文件查询，未写入） |
| 只改 `result/DEV-TASK-174/**` | 是（10 修改 + 1 新增，见 §4） |
| 在 `Idevance/dev-ai-om` 提交并推送修订、使用独立 worktree | 是（`docs/dev-task-174-revision-round-3`；推送前 fetch 核对主线） |
| 不改 ai-pm / frontend 等实现仓库 | 是 |
| 不改中央协议正式文件、HCI-01 V0.4、ODR、Task Register、Status Board | 是（仅更新本目录草案） |
| 不创建或激活 DEV-TASK-176/177 或其他 Task | 是（176/177 仅候选建议号） |
| 不执行实际数据库迁移、不写生产/开发数据库 | 是（未连接任何数据库） |
| 不合并 PR、部署、发布 | 是 |
| 不自行宣布 PASS / ACCEPT / COMPLETED | 是（状态 `REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`） |
| 不回退/覆盖其他任务提交 | 是（自 `origin/main=1e7dbef6` 快进建立独立 worktree） |

---

**修订轮 6 附记（2026-12-27；仅追加，不改写上文历史结论）**：本报告形成于 DEV-决策-031/032 之前，其中「U-5/U-6 未决/待 Owner 决策」「清空重建仍为候选」以及 React 前端方向 / Idevance/frontend / PR #7 / DEV-TASK-165/167 / OD-01…OD-04 相关表述，均已被 main 上的 [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1 U-5 Option A 映射保留 + 迁移前盘点/可恢复备份及恢复验证证据；D32-2 U-6 Alpha 不提供引用移除；D32-3 Vue 3 Idevance/ai-pm-frontend 唯一规划前端）与 [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) supersede。本报告保留为历史记录；当前状态与交付结论以修订轮 6 报告及候选文档为准；本轮未执行任何数据库/SQL/迁移/前端测试。
