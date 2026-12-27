# DEV-TASK-174 — 修订轮 4 报告（B2-1 / B2-2 / B3-1）

- 任务：[DEV-TASK-174 — HCI-01 V0.4 实现就绪设计：物理模型、API 与 UI 契约收敛](../../docs/开发/任务/DEV-TASK-174-HCI-01-V0.4实现就绪设计-物理模型API与UI契约.md)
- 复核来源：项目控制会话对修订轮 3 的直接复审结论 **NEEDS REVISION**——仅三个阻塞：B2-1（分诊与 Owner Decision 撤销/批次关闭并发竞争）、B2-2（Subject 归属首次读取与加锁之间 TOCTOU）、B3-1（Timeline Entry 严格追加依赖可伪造 GUC）。**不重新打开 B1、R1/R3/R4/R7/R8、HCI-01 V0.4 已接受产品语义、Timeline 跨类型唯一性、keyset pagination `{v,g,d,s,k}` 契约、U-5/U-6 Owner 决策状态。**
- 日期：2026-12-27
- **最终状态**：**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**（不自行宣布 PASS / ACCEPT / COMPLETED；不要求另行安排独立评审，由项目控制会话直接复审）

---

## 1. 实际基线 SHA

| 项 | 值 |
|---|---|
| 仓库 | `Idevance/dev-ai-om` |
| 任务书指定修订轮 3 最终提交 | `118e9f628c90a2a0b44314ee514e2ec1a1149dfb` |
| 开工 `git fetch origin` 后 `origin/main` | **`118e9f628c90a2a0b44314ee514e2ec1a1149dfb`** |
| `git merge-base --is-ancestor 118e9f62... origin/main` | 通过（该提交属于最新 `origin/main` 历史，且为当时 `origin/main` HEAD） |
| `result/DEV-TASK-174/**` 与修订轮 3 交付一致性 | 零漂移（基线即修订轮 3 原样） |
| 本轮实际工作基线 SHA | **`118e9f628c90a2a0b44314ee514e2ec1a1149dfb`** |
| 工作区说明 | 主工作区 `C:\projects\idevance\dev-ai-om` 被另一会话占用在 `docs/dev-task-170-auth-session-remediation`（未触碰）；`main` 分支签出在既有独立 worktree `C:\projects\idevance\wt-174-r2`，本轮在其上自 `118e9f62` fast-forward/切出，未覆盖其他任务提交或工作区 |

## 2. 最终 HEAD SHA

**最终 HEAD SHA = 本报告提交（`git log -1` 输出的提交哈希）**。提交哈希无法在自身内容中自包含；本轮交付链最后一份内容提交为 **`41535bc736cf6f58cabd99ff94f0e0ae8e42ecc7`**，其后紧随单一提交新增并定稿本文件，即最终 HEAD。推送后以 `git rev-parse origin/main` 为准。

## 3. 本轮提交列表

| 顺序 | SHA | 说明 |
|---|---|---|
| 基线 | `118e9f628c90a2a0b44314ee514e2ec1a1149dfb` | 修订轮 3 最终提交（本轮工作基线） |
| 1 | `41535bc736cf6f58cabd99ff94f0e0ae8e42ecc7` | `docs(DEV-TASK-174): round 4 B2-1 triage concurrency, B2-2 subject ownership re-verification, B3-1 timeline function capability isolation`（8 个修改文件：SQL / 物理模型 / HTTP / 冲突矩阵 / 追溯矩阵 / 任务拆分 / README / 执行报告） |
| 2（最终） | 本报告提交（最终 HEAD，见 §2） | `docs(DEV-TASK-174): add revision round 4 report (B2-1/B2-2/B3-1, REVISION_DELIVERED pending review)` |

## 4. 修改文件清单

全部修改严格位于 `result/DEV-TASK-174/**`（8 个修改 + 1 个新增；历史报告、`REVISION-ROUND-1/2/3-REPORT.md`、`SOURCE-AUDIT-BASELINES-2026-12-27.md`、`DISPATCH-PROMPT.md`、`V04-REVISION-CANDIDATES.md`、`UI-INTERACTION-SPEC-V2.0-CANDIDATE.md`、`IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md` 未改）：

| 文件 | 变更要点 |
|---|---|
| `MIGRATION-0084-0085-EXECUTABLE-SQL.md` | 头部；§0 新增 `aipm_timeline_fn` 角色与部署 bootstrap/信任边界；§1.0 角色前置扩展（5 角色 + timeline_fn 属性/非成员/非超级用户校验）；§1.11.2 revoke、§1.11.3 open、§1.11.4 close、§1.11.5 record 重写（B2-1 行锁串行化 + 锁后重检 + B2-2 归属二次验证）；§2 runbook 并发/事务重启规则；§3 S9-1 移除 GUC 并注明属主能力；S9-2 严格追加守卫改 `current_user='aipm_timeline_fn'`；S9-4 `next_sequence` 守卫（INSERT 仅 0 / UPDATE 仅函数 +1）；S9-5 函数所有权转移与权限收敛重写；S12 新增 A11 能力隔离断言；§4 D-7 扩展；§5 依赖表 |
| `BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md` | 头部与修订轮 4 要点；PM-15 写入函数契约更新 + 新增 B3-1 角色/所有权矩阵与信任边界；PM-12 追加消息调用路径；PM-14 分诊治理锁序与 4 行并发路径；§4.0 五角色前置与管理边界；§4.4 S9/S12 更新；§4.5 新增 B2-1/B2-2/B3-1 规则；§4.6 新增测试要求；§5 索引/权限行 |
| `TRACEABILITY-MATRIX-OQ-I-AC.md` | 头部/基线；BT-AUTH-04 并发措辞更新；新增 §7.6：BT-TXN-01…05、BT-TOCTOU-01…06、BT-CAP-01…06、既有 BT-TL 项角色/边界重标注、管理员信任边界声明（全部「已定义、尚未执行」） |
| `HTTP-API-CONTRACT-CANDIDATE.md` | 头部修订轮 4 说明；§5 追加消息/创建引用行同步 `aipm_timeline_fn` 属主与无 GUC 凭据；终态表后新增 DB 内部治理并发说明（无新增 REST 端点/HTTP 语义不变） |
| `V04-CONFLICT-MATRIX.md` | 新增 §8 修订轮 4 附记（B2-1/B2-2/B3-1；冻结项核对） |
| `FOLLOWUP-TASK-DECOMPOSITION.md` | 头部/状态；DEV-TASK-176 文件边界/验收标准同步五角色、B2-1/B2-2/B3-1 与 BT-TXN/BT-TOCTOU/BT-CAP；新增 §4 修订轮 4 拆分增量 |
| `README.md` | 状态、修订轮 4 基线与摘要、修订轮 4 小节、Artifacts 表更新 |
| `EXECUTION-REPORT-2026-12-27.md` | 新增 §14 修订轮 4 附记 |
| `REVISION-ROUND-4-REPORT.md`（新增） | 本报告 |

## 5. B2-1 修复说明：授权撤销与分诊并发串行化

### 5.1 机制

| 函数 | 行锁 | 锁后重检（新语句快照） | 对端互斥 |
|---|---|---|---|
| `record_subject_legacy_triage` | `subject_triage_batch` **FOR SHARE** → `subject_triage_owner_decision` **FOR SHARE** → `goal_chat` FOR UPDATE → `subject` FOR UPDATE | 取得 batch/decision 锁后 `EXISTS(closure)` → `triage_batch_closed`；`EXISTS(revocation)` → `triage_authorization_revoked`；不再以加锁前普通 SELECT 判断授权 | 与 revoke 的 decision FOR UPDATE、close 的 batch FOR UPDATE 互斥；多个分诊可并发持 SHARE |
| `revoke_owner_decision` | `subject_triage_owner_decision` **FOR UPDATE** | 锁后 `EXISTS(revocation)` → `triage_decision_already_revoked`；随后 INSERT 撤销（append-only） | 与分诊/open 的 decision SHARE 互斥 |
| `close_triage_batch` | `subject_triage_batch` **FOR UPDATE** | 锁后 `EXISTS(closure)` → `triage_batch_already_closed`；随后 INSERT 关闭 | 与分诊的 batch SHARE 互斥 |
| `open_triage_batch` | `subject_triage_owner_decision` **FOR SHARE** | 锁后 `EXISTS(revocation)` → `triage_authorization_revoked`；再检查 batch 存在后 INSERT | 与 revoke 的 decision UPDATE 互斥 |

### 5.2 先后关系（先取得锁的一方决定事务顺序）

- **分诊先持锁（SHARE）**：撤销/关闭的 FOR UPDATE 等待分诊事务 COMMIT/ROLLBACK；分诊提交后其台账行保留（append-only 不删除）；随后撤销生效、或关闭仅阻止后续新分诊。
- **撤销/关闭先持锁（UPDATE）**：分诊在 SHARE 上等待；对端提交后，分诊的下一条语句读取最新已提交快照，看到撤销/关闭事件并抛 `triage_authorization_revoked` / `triage_batch_closed`，不插入任何台账行。
- **多分诊并发**：同批次/决策 SHARE 彼此兼容（不互相阻塞），不同 Subject 并行；同 Subject 由 `subject` 行 `FOR UPDATE` 串行化，revision 连续（`(subject_id, decision_revision)` 唯一约束兜底）。

### 5.3 锁序兼容与无死锁论证

- PM-14 域锁序保持：`goal_chat → 父 subject → 目标 subject → subject_discussion → discussion/message/...`。
- B2-1 治理锁序位于域锁之前且固定：`subject_triage_batch → subject_triage_owner_decision → goal_chat → subject`。
- `revoke_owner_decision` 仅取决策行锁；`close_triage_batch` 仅取批次行锁；`open_triage_batch` 仅取决策行锁——三者均不获取任何域锁或其他治理锁，分诊按固定顺序取两把共享锁，不存在环等待（无死锁路径）。`close` 与 `revoke` 并发互不阻塞且结果可交换。

### 5.4 已提交分诊记录在后续撤销后的处理（G-2 拒绝）

- 撤销表与台账均为 append-only；**不删除**任何既有分诊/撤销审计行。
- `subject_triage_owner_decision_effective` 排除存在撤销行的决策；G-2 `v_revoked` 对最新有效 revision → 批次 → 决策检查（失效决策或撤销行存在或 tenant/purpose/target 不符）→ 抛 `migration_0085_triage_authorization_revoked` 整体回滚。
- `subject_legacy_triage_pending.pending_reason='authorization_revoked'`；S3-7 事务内二次验证同样拒绝；S12 A10 断言迁移提交时 `subject_triage_authorization_revocation` 为 0。恢复路径：重新出具 Owner 决策 + 新批次 + 追加新 revision（最新有效 revision 生效），旧行保留为审计历史。

### 5.5 事务重启规则

任何失败（`triage_subject_ownership_changed` / `triage_subject_not_inactive` / `triage_authorization_revoked` / `triage_batch_closed` / 锁等待后归属或状态变化）发生后 PostgreSQL 事务已中止或前提已失效：调用方必须 `ROLLBACK` 并在**新事务**重新读取、重新加锁、重新验证；不得同事务捕获异常继续，也不得在锁定旧 GoalChat 后改用新归属静默重试。

### 5.6 真实 PostgreSQL 双事务测试（已定义、尚未执行）

定义见 `TRACEABILITY-MATRIX-OQ-I-AC.md` §7.6.1：**BT-TXN-01** 分诊先锁→撤销随后（含 G-2 拒绝与台账保留断言）；**BT-TXN-02** 撤销先锁→分诊随后（无台账行）；**BT-TXN-03** 批次关闭与分诊双向并发；**BT-TXN-04** 多分诊并发（不同 Subject 并行 / 同 Subject 串行 revision 连续、无死锁）；**BT-TXN-05** 事务回滚后重试（分诊回滚 / 撤销回滚 / 重复撤销 / 撤销后 open 被拒）。

## 6. B2-2 修复说明：Subject 归属二次验证

`record_subject_legacy_triage` 流程重写为：

1. **初次读取**：`SELECT s0.id, s0.tenant_id, s0.goal_chat_id FROM goal_chat.subject s0 WHERE s0.id=?`——**仅用于确定候选锁定对象**（GoalChat 行）与稍后归属比对。
2. **PM-14 顺序加锁**：`goal_chat WHERE tenant_id=候选.tenant_id AND id=候选.goal_chat_id FOR UPDATE`，未找到 → `triage_subject_goal_chat_missing`；随后 `subject WHERE id=? FOR UPDATE`，未找到 → `triage_subject_not_found`。
3. **二次归属比较（fail-closed）**：锁定后的 `s.id` / `s.tenant_id` / `s.goal_chat_id` 必须与初次候选三元组完全一致；否则抛 `triage_subject_ownership_changed: subject=..., candidate=(tenant=..., goal_chat=...), locked=(tenant=..., goal_chat=...)`。禁止在锁定旧 GoalChat 后静默接受已移动到其他 GoalChat/租户的 Subject。
4. **再次验证授权范围**：`s.tenant_id = b.tenant_id`；`d.tenant_id = s.tenant_id`；`d.purpose='v04_inactive_triage'`；`d.target_migration='0085_goal_chat_v04_discussion_model'`；`s.status='inactive'`（否则 `triage_subject_not_inactive`）。
5. **快照来源**：`snapshot_digest` 与 13 项快照全部由**已锁定行 `s`** 计算（不依赖 `updated_at`）；幂等判定六元组含 `snapshot_digest`；父级关系/标题/描述/认知摘要变化会反映到锁定后快照，摘要不同则追加 revision（append-only），不静默复用旧摘要。
6. **失败零台账行**：所有验证都在 `INSERT subject_legacy_triage` 之前；任何失败路径均不产生新台账记录；调用方必须 ROLLBACK 后新事务重试（锁定顺序仍为 goal_chat → subject，未破坏 PM-14 全局锁序）。

测试（已定义、尚未执行，见 §7.6.2）：**BT-TOCTOU-01** tenant_id 首次读取后变化；**BT-TOCTOU-02** goal_chat_id 首次读取后变化；**BT-TOCTOU-03** status 变化；**BT-TOCTOU-04** 父级关系变化（快照重算 + 旧 revision G-2 冲突拒绝）；**BT-TOCTOU-05** 快照变化但 `updated_at` 不变；**BT-TOCTOU-06** 锁定期间另一事务尝试修改归属（阻塞至锁释放、无脏写/写偏斜、后续 fail-closed）；所有失败路径断言 `subject_legacy_triage` 零新增行。

## 7. B3-1 修复说明：Timeline Entry 函数能力隔离

### 7.1 关键问题与修复

- **废除 GUC 凭据**：`append_discussion_timeline_entry` 不再执行 `set_config('goal_chat.timeline_allocated', ...)`；严格追加与 `next_sequence` 触发器不再读取 `current_setting(...)`。任何角色放置旧 GUC 均无效果。
- **专用函数执行角色 `aipm_timeline_fn`**：`NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE`，非登录、非特权；`append_discussion_timeline_entry` 通过 S9-5 `ALTER FUNCTION ... OWNER TO aipm_timeline_fn` 归其所有，`SECURITY DEFINER` 且 `SET search_path = goal_chat, core, pg_temp`（proconfig 锁定）。
- **可信能力校验**：`enforce_timeline_entry_strict_append` 与 `enforce_discussion_next_sequence_monotonic` 为 SECURITY INVOKER，校验 `current_user = 'aipm_timeline_fn'`（在所属 SECURITY DEFINER 函数体内恒为该角色）；普通直连会话的 `current_user` 为会话角色（如 `aipm_app`），无法等于该角色（无成员资格、不可 `SET ROLE`）。
- **权限收敛**：`REVOKE CREATE ON SCHEMA goal_chat FROM PUBLIC, aipm_app`；`discussion_timeline_entry` 仅 `aipm_timeline_fn` 有 `INSERT, SELECT`，`aipm_app` 仅 `SELECT`，所有角色（含 fn）撤销 UPDATE/DELETE/TRUNCATE；`goal_discussion`/`subject_discussion` 撤销 PUBLIC/app/分诊角色 UPDATE，`aipm_app` 仅保留 `subject_discussion(status, archived_at)` 列更新，`aipm_timeline_fn` 仅 `UPDATE(next_sequence)`；`goal_chat`/`subject` 对 fn 仅 `SELECT` + 行锁所需最小 `UPDATE(id)` 列权限；`message`/`context_reference` 撤销 DELETE；append 函数 `REVOKE ALL FROM PUBLIC, aipm_app, 分诊角色` 后仅 `GRANT EXECUTE TO aipm_app`。
- **next_sequence 守卫**：`BEFORE INSERT OR UPDATE`——INSERT 初值只允许 0（拒绝应用预置任意起点）；UPDATE 仅在 `current_user='aipm_timeline_fn'` 且 `NEW.next_sequence = OLD.next_sequence + 1` 时允许（拒绝回退/跳变/人工改写）。
- **0084/0085 校验**：0084 §1.0 校验五角色存在、`aipm_timeline_fn` 非登录非特权、`aipm_app`/分诊角色不是其成员且非超级用户/BYPASSRLS；0085 S12 A11 与 §4 D-7 断言函数 owner、search_path、app 无 entry 直写/next_sequence 更新、app 非 fn 成员。
- **保留项**：`uq_timeline_entry_discussion_sequence` 跨类型唯一索引保留；事务内取号/插入/回滚语义保留（取号、next_sequence 更新、entry、子行同事务，回滚全撤销）；Entry 不可变与禁止物理删除保留；排序/游标契约未变。

### 7.2 角色 / 所有权 / 权限矩阵（修订轮 4）

| 角色 | 属性 | 所有权 | 关键权限 | 不能做 |
|---|---|---|---|---|
| `aipm_app` | LOGIN 运行时，非超级用户/非 BYPASSRLS | 无 | SELECT 时间线/讨论；`UPDATE(subject_discussion.status, archived_at)`；`EXECUTE append_discussion_timeline_entry` | 直写 entry（INSERT/UPDATE/DELETE）、UPDATE `next_sequence`、`SET ROLE aipm_timeline_fn`、写分诊治理表 |
| `aipm_timeline_fn` | **NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE** | `append_discussion_timeline_entry`（SECURITY DEFINER，search_path 锁定） | entry INSERT/SELECT；discussion SELECT + `UPDATE(next_sequence)`；goal_chat/subject SELECT + `UPDATE(id)`（仅行锁）；通过 `current_user` 能力校验 | 登录、被 app/分诊角色 SET ROLE、UPDATE/DELETE entry、schema CREATE |
| `aipm_migrator` | 迁移/DDL 属主（仅迁移期，受信任） | schema/表/触发器/守卫函数属主；可在 bootstrap 持有 `aipm_timeline_fn` 成员资格用于 `ALTER FUNCTION OWNER` | 执行 0084/0085 DDL 与 S4 历史回填 | 运行期直插 entry（触发器 `current_user` 拒绝）；其属主 DDL 能力（DISABLE TRIGGER 等）属受信边界 |
| DBA / 超级用户 | DBA | 任意 | 可改属主、禁用触发器、绕过一切权限 | **明确不防御**：不在威胁模型内 |

## 8. 关键事务锁序（汇总）

| 路径 | 锁顺序（显式） | 说明 |
|---|---|---|
| 分诊 `record_subject_legacy_triage` | `subject_triage_batch FOR SHARE` → `subject_triage_owner_decision FOR SHARE` → `goal_chat FOR UPDATE`（候选）→ `subject FOR UPDATE` → INSERT 台账 | 锁后重检 closure/revocation；锁定后归属/状态/授权范围二次验证；失败零台账行 |
| 撤销 `revoke_owner_decision` | `subject_triage_owner_decision FOR UPDATE` → 重检撤销 → INSERT 撤销 | 不与域锁交叉 |
| 关闭 `close_triage_batch` | `subject_triage_batch FOR UPDATE` → 重检关闭 → INSERT 关闭 | 不取域锁 |
| 开批次 `open_triage_batch` | `subject_triage_owner_decision FOR SHARE` → 重检撤销 → INSERT 批次 | 与撤销互斥 |
| 追加时间线 `append_discussion_timeline_entry` | `goal_chat FOR UPDATE` → `subject FOR UPDATE` → `subject_discussion` / `goal_discussion` FOR UPDATE（`UPDATE next_sequence+1 RETURNING`）→ INSERT entry | 不依赖 GUC；触发器以 `current_user` 校验；回滚撤销全部 |

无死锁论证：治理锁（batch/decision）在域锁之前且持锁者不会反向获取治理锁；revoke/close 只取单把治理锁；分诊固定 batch→decision；域锁序与既有 PM-14 一致，不新增反向边。

## 9. 测试实际执行情况

**本轮未连接任何 PostgreSQL、未执行任何迁移/DDL/DML/SQL 测试（未运行 `psql`/数据库测试套件）。以下全部为「已定义、尚未执行」；需 Backend 实现任务（或 React 实现任务）阶段在真实 PostgreSQL + 独立并发连接上执行：**

| 测试组 | ID | 状态 | 执行阶段 |
|---|---|---|---|
| B2-1 分诊/撤销/关闭并发 | BT-TXN-01…05 | **已定义，尚未执行** | 需后续 Backend 实现任务执行（真实 PostgreSQL 双事务） |
| B2-2 Subject 归属二次验证 | BT-TOCTOU-01…06 | **已定义，尚未执行** | 需后续 Backend 实现任务执行（真实 PostgreSQL 双事务） |
| B3-1 能力隔离 | BT-CAP-01…06 | **已定义，尚未执行** | 需后续 Backend 实现任务执行（真实 PostgreSQL + 角色分离） |
| 既有 B2 授权/快照 | BT-AUTH-01…08、BT-SNAP-01…08 | **已定义，尚未执行** | 需后续 Backend 实现任务执行 |
| 既有 B3 严格追加/分页 | BT-TL-01…21（按 §7.6 重标注角色与管理员边界） | **已定义，尚未执行** | 需后续 Backend 实现任务执行 |
| 迁移与导入 | BT-MIG-01…11 | **已定义，尚未执行** | 需后续 Backend 实现任务执行 |
| API/前端契约 | CT-TL-01、FT-TL-01、FT-LI-01 | **已定义，尚未执行** | 需后续 Backend / React 实现任务执行 |

**管理员信任边界声明**：`BT-CAP-01/02/04` 为普通应用角色测试；需表属主/测试提权角色绕过表权限触及触发器的负向用例（如 BT-TL-13/14/15/18 的属主侧、BT-CAP-03 的触发器等）必须标注「属主/管理员信任边界测试」，仅证明纵深防御，不得伪装为普通 SQL 角色隔离证据；超级用户可 DISABLE TRIGGER / 改属主，**不声称防御超级用户**。静态 SQL 审查不等于 PostgreSQL 测试，本轮仅完成静态一致性与 SQL 顺序核对。

## 10. 未解决事项与边界

- 所有 BT/CT/FT 测试仍待实现任务阶段实际执行；真实 PostgreSQL 上对列级权限/行锁权限（`SELECT FOR UPDATE` 需要至少一列 UPDATE 权限，本设计为 `aipm_timeline_fn` 授予 `goal_chat`/`subject` 的 `UPDATE(id)` 列权限）与 `ALTER FUNCTION ... OWNER TO` 需迁移角色在部署 bootstrap 持有 `aipm_timeline_fn` 成员资格的前置，必须在实现任务的环境/部署步骤兑现并由 BT-CAP/BT-TXN 实测验证。
- 现有部署仍为单 `DATABASE_URL` 角色事实；能力角色拆分（含 `aipm_timeline_fn`）是硬前置，本轮仅设计，未改实现仓库。
- U-5（inactive 映射保留 vs 清空重建及 legacy_inactive 最终处置）与 U-6（引用移除语义）仍为 Owner 未决决策，未写成已接受决定。
- 属主 `aipm_migrator` 与 DBA/超级用户为受信边界；属主可 DISABLE TRIGGER/ALTER OWNER，超级用户可绕过全部约束，不在防御声明内。

## 11. 冻结内容未被修改的证据

本轮仅修改 `result/DEV-TASK-174/**` 下 8 个候选/报告文件并新增本报告：

- **未修改实现仓库**：`ai-pm`、`ai-pm-frontend`、`frontend` 零改动；未触碰其工作区/分支。
- **未修改中央协议**：`protocol/**` 零改动（`IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md` 本轮未改；HTTP 候选变化仅为 B3-1 能力隔离与 B2 内部并发说明，无 API 形状/错误码/游标变化）→ `git diff --name-only 118e9f62..41535bc7` 仅含 `result/DEV-TASK-174/**` 8 文件。
- **未修改 HCI-01 V0.4 正式文件 / ODR**：`docs/**`、`result/DEV-TASK-173/**` 零改动。
- **未修改 Task Register / Status Board / 其他 DEV-TASK 交付物**：`docs/**`、其他 `result/DEV-TASK-*` 零改动。
- **未创建/激活 DEV-TASK-176、DEV-TASK-177 或其他任务**：未调用任何登记/激活；仅在候选文档中维持既有建议编号描述。
- **B1 迁移顺序未改**：0085 仍为 S0–S12 单事务；S9 仍位于 S4 历史回填之后；仅更新 S9 函数所有权/守卫/权限与 S12 新增 A11 断言。
- **R1/R3/R4/R7/R8 未改**：PM-13 恰一互指 FK、PM-14 域锁序、PM-11 废除事务、终态矩阵/幂等/命名确认语义、R8 审计结论均保持；新增治理锁位于域锁之前且论证无环，未改变既有锁顺序。
- **HCI-01 V0.4 已接受产品语义未改**：无任何产品状态/交互/API 语义变更；只改数据库级并发、归属验证与函数执行能力设计。
- **Timeline 跨类型唯一性未改**：`uq_timeline_entry_discussion_sequence` 原样保留；Entry 不可变性/禁止物理删除/回滚语义保留。
- **keyset pagination `{v,g,d,s,k}` 契约未改**：HTTP §3.1、UI §5/AC-UI-221、IVP 均未改游标/排序语义（IVP/UI 本轮零改动）。
- **U-5 / U-6 仍为待 Owner 决策事项**：未写成已接受决定。
- **未执行**：未连接任何数据库、未执行迁移、未合并 PR、未部署、未自行宣布 PASS/ACCEPT/COMPLETED。

## 12. 状态

**`REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`**
---

**修订轮 6 附记（2026-12-27；仅追加，不改写上文历史结论）**：本报告形成于 DEV-决策-031/032 之前，其中「U-5/U-6 未决/待 Owner 决策」「清空重建仍为候选」以及 React 前端方向 / Idevance/frontend / PR #7 / DEV-TASK-165/167 / OD-01…OD-04 相关表述，均已被 main 上的 [DEV-决策-032](../../docs/开发/决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)（D32-1 U-5 Option A 映射保留 + 迁移前盘点/可恢复备份及恢复验证证据；D32-2 U-6 Alpha 不提供引用移除；D32-3 Vue 3 Idevance/ai-pm-frontend 唯一规划前端）与 [DEV-决策-031](../../docs/开发/决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) supersede。本报告保留为历史记录；当前状态与交付结论以修订轮 6 报告及候选文档为准；本轮未执行任何数据库/SQL/迁移/前端测试。
