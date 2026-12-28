# DEV-TASK-176 — Phase 2U 定向独立技术复审报告（PR #89）

## 0. 最终交付摘要（规定格式）

```text
DEV-TASK-176 PHASE 2U INDEPENDENT REVIEW

Reviewer: 本会话独立代码复审执行者（AI 源码级独立复审；与 PR #89 实现者、Phase 2S AI 技术复审及 Phase 2T 独立复审相互独立，未采信其结论作为依据）。非独立人类第二方 / 非 Owner 签核；本机唯一可用 GitHub 认证身份为 luqizheng（PR #89 作者、仓库 Owner），依独立性要求未以该身份提交 PR Review。
Review timestamp: 2026-12-28 14:29–14:40 GMT+8（2026-12-28T06:29Z–06:40Z）
Repository: Idevance/ai-pm
PR: #89 (https://github.com/Idevance/ai-pm/pull/89) — OPEN / Draft / Unmerged
Reviewed HEAD: 1388778ae50e1bfb07814a708e17380c863cf15a
Base SHA: a47db0d5848e8496d53ce8cb7801d36e50b0e5c9

F-01: RESOLVED（无阻断发现）。两种终态（completed / cancelled）与两种交错顺序均通过公开 lifecycle service 与真实 PostgreSQL 行锁等待覆盖；无手工 SQL 改终态、无 sleep 赌顺序。
F-02: RESOLVED（无阻断发现；1 项 P3 非阻断观测）。wait_for_lock_waiter 满足 current_database / observer 排除 / wait_event_type='Lock' / pg_blocking_pids 精确 blocker 四项要求，并有 PID 反查 query 前缀补强。

CI verification: Run 52229984362 head_sha = 1388778a；9 success + 3 SKIPPED（Tier 1 affected-closure，未计为 PASS）。Clippy / Rustfmt 为 public-registry-build 内的 success 步骤。本地在精确 HEAD 编译测试二进制成功；未执行本地 PostgreSQL 运行时测试，未下载 CI 逐条日志（403）。

Production scope verification: Phase 2U 区间 64c12bdd..1388778a 仅修改 crates/pm-application/tests/goal_chat_domain_context.rs（+208/−45），activation.rs 零差异。整个 PR 区间 base..HEAD 为 activation.rs（+61/−26，来自 1be515c7）与测试文件（+327/−1）；无 migration/schema/路由/前端变更。

Final recommendation: ACCEPT（仅就 F-01 / F-02 修复与 PR #89 代码范围；不等于 Owner Acceptance，不授权合并/部署/DEV-TASK-177）

GitHub Review URL: NOT SUBMITTED — 缺乏独立认证 GitHub 身份；禁止借用作者/Owner 身份或伪造审查记录。
Report URL: https://github.com/Idevance/dev-ai-om/blob/docs/dev-task-176-independent-review-phase-2u/result/DEV-TASK-176/INDEPENDENT-REVIEW-PHASE-2U.md
Remaining conditions: 见 §10（C1 独立身份提交；C2 证据边界；C3 非阻断加固建议）
```

---

## 1. Review metadata

| 项 | 值 |
|---|---|
| 复审对象 | F-01 / F-02 的 Phase 2U 定向修复是否真正解决 Phase 2T 发现 |
| 独立性声明 | 本报告由本会话直接 checkout 精确 HEAD 独立形成；未把 Phase 2S（AI 技术复审，HEAD `64c12bdd`）或 Phase 2T（AI 独立复审，HEAD `64c12bdd`）的结论当作依据，仅在 §2 核对基线与 finding 定义 |
| 审查方法 | `git fetch origin` → 独立 detached worktree `1388778a` → 全量 diff 与逐行上下文 → `FOR UPDATE` 锁序全仓审计 → migration 约束核对 → GitHub API 核验 PR / commits / CI run / jobs / steps → 本地 `cargo test --no-run` 编译验证 |
| 严重度约定 | BLOCKER / CRITICAL / MAJOR / MINOR / OBSERVATION(P3) |
| 先前条件 | Phase 2T 结论 `PASS WITH CONDITIONS`，强制条件即 F-01、F-02 |

## 2. Exact HEAD / base verification

| 项 | 要求 | 实测 | 结论 |
|---|---|---|---|
| Repository | `Idevance/ai-pm` | `origin` = `git@github.com:Idevance/ai-pm.git`；GitHub API PR #89 | ✅ |
| Branch | `feat/dev-task-176-hci01-v04-backend` | `origin/feat/dev-task-176-hci01-v04-backend`；PR head.ref 一致 | ✅ |
| PR HEAD | `1388778ae50e1bfb07814a708e17380c863cf15a` | `git rev-parse origin/feat/...` = `1388778ae50e1bfb07814a708e17380c863cf15a`；API PR.head.sha 一致 | ✅ |
| Base SHA | `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9` | `git rev-parse a47db0d...` 存在；API PR.base.sha 一致 | ✅ |
| PR 状态 | OPEN / Draft / Unmerged | API：`state=open`, `draft=true`, `merged=false`；无 GitHub reviews（`reviews: 0`） | ✅ |
| 实现基线 | `64c12bddd1ae406a72ead3274dae0ce43232939d`（Phase 2T 审查 HEAD） | 存在于 PR 提交链，为 Phase 2U 起点 | ✅ |

基线一致，未触发「HEAD 已变化、需重定基线」条件。

PR 提交链（`git log` + API 交叉确认）：

| SHA | 说明 |
|---|---|
| `1be515c7` | `fix(goal-chat): fence domain object activation after terminal state`（生产实现，唯一一次） |
| `829dc4d5` | `test(goal-chat): reject activation writes after terminalization` |
| `8f110ce3` | `test(goal-chat): cover activation terminalization lock race` |
| `64c12bdd` | `style(goal-chat): format activation lifecycle tests` — **Phase 2T 审查基线** |
| `fbaa3f63` | `test(goal-chat): exercise public terminal transition lock race`（Phase 2U） |
| `9a0c9002` | `test(goal-chat): cover activation-first lifecycle serialization`（Phase 2U） |
| `83cf3c50` | `style(goal-chat): format activation race test`（Phase 2U） |
| `1388778a` | `test(goal-chat): fix SQL string line continuations`（Phase 2U，**复审 HEAD**） |

## 3. F-01 findings — 真实 lifecycle 并发交错（MAJOR，已解决）

**结论：✅ RESOLVED，0 BLOCKER / 0 MAJOR。**

| 复审点 | 结论 | 可复现证据（精确 HEAD 行号） |
|---|---|---|
| terminal-first 经公开 lifecycle service | ✅ | `tests/goal_chat_domain_context.rs:935-941` 在 spawned task 中调用 `complete_goal_chat` / `cancel_goal_chat`；非竞态终态测试 `L814-818` 同样调用公开服务 |
| 真实 DB 锁等待，非手工 SQL 改终态 | ✅ | `L900-913` 用公开 `append_user_message` 生成 queued Execution；`L917-931` `execution_gate` 对 `goal_chat.execution` 行 `FOR UPDATE`；公开 lifecycle 在 `lifecycle.rs:53` 取 GoalChat 首锁后，于 `execution.rs:737-745` `UPDATE goal_chat.execution` 处真实等待。`L944 wait_for_lock_waiter(pool, gate_pid)` + `L945-955` 反查 `query LIKE 'UPDATE goal_chat.execution%'` 的 `lifecycle_pid`。新测试全文无 `UPDATE goal_chat.goal_chat SET status` 手工改状态 |
| activation 确实被 GoalChat 锁阻塞 | ✅ | `L958-972` spawn `activate_domain_object`；`activation.rs:108-111` `SELECT status FROM goal_chat.goal_chat ... FOR UPDATE`；`L973 wait_for_lock_waiter(pool, lifecycle_pid)` 证明等待者 `wait_event_type='Lock'` 且 `lifecycle_pid = ANY(pg_blocking_pids(pid))` |
| lifecycle 提交后 activation 返回预期冲突 | ✅ | `L977-983` 释放 gate → `lifecycle_task.await.unwrap().unwrap()` → `activation_task` 断言 `GoalChatError::Conflict("goal_chat_not_active")` |
| 验证无 activation row | ✅ | `L985-993` 断言终态 status；`L995-1005` `SELECT count(*) FROM goal_chat.subject_domain_object_activation ...` 断言 `rows == 0` |
| activation-first 反向交错 | ✅ | `L1024-1114`：`L1035-1037` 预置 active 行；`L1041-1059` `activation_gate` 锁该 activation 行；`L1068-1077` spawn 第二次 `activate_domain_object`（先取 GoalChat 锁，再在 `activation.rs:65-74` `INSERT ... ON CONFLICT DO UPDATE` 等待）；`L1078-1089` 精确 PID 反查 `query LIKE 'INSERT INTO goal_chat.subject_domain_object_activation%'`；`L1091-1094` spawn `complete_goal_chat` 并 `wait_for_lock_waiter(&pool, activation_pid)` 确认公开 lifecycle 等待激活；`L1097-1100` 释放 gate → 激活先提交、complete 后完成；`L1102-1113` 断言 status=completed 且 `list_activations` 仍有 1 条 `active` 历史 |
| 同步机制可靠性 | ✅ | 使用 `pg_stat_activity` 轮询（5s timeout / 10ms 间隔，`L870-891`）与精确 blocker PID 作为「条件变量」；无基于固定 `sleep` 的并发顺序假设；所有 spawned task 均被 `await`（`L978-979`、`L1098-1100`） |

**对正确性的影响**：F-01 原为验证缺口（若 `lifecycle::transition_to_terminal` 未来改变首锁顺序，旧手写 SQL 测试不会报警）。现两个公开服务的真实交错都被端到端锁定并验证，覆盖 completed 与 cancelled 两种终态，该回归保护已闭环。

## 4. F-02 findings — 准确的 PostgreSQL blocker 检测（MINOR，已解决）

**结论：✅ RESOLVED；另记 1 项 P3 非阻断观测 OBS-03。**

`wait_for_lock_waiter`（`tests/goal_chat_domain_context.rs:870-891`）：

| 复审点 | 结论 | 证据 |
|---|---|---|
| 限定当前数据库 | ✅ | `L875` `datname = current_database()` |
| 排除 observer backend PID | ✅ | `L875` `pid <> pg_backend_pid()`（执行观测查询的连接自身） |
| 要求 `wait_event_type = 'Lock'` | ✅ | `L876` |
| 通过 `pg_blocking_pids(pid)` 验证指定 blocker PID | ✅ | `L877` `$1 = ANY(pg_blocking_pids(pid))`，`L879` 绑定 `blocker_pid` |
| 避免无关连接/其他锁等待误判 | ✅（有理论残差，见 OBS-03） | 数据库隔离 + 精确 blocker + Lock 等待类型；配合 `L945-955` 与 `L1079-1089` 两次 PID 反查同时约束 `query LIKE` 前缀与同一 blocker，明确识别 lifecycle / activation backend |
| 超时与轮询 | ✅ | `L871` `tokio::time::timeout(Duration::from_secs(5), ...)`，`L886` 10ms 轮询；失败时 panic 并释放 gate，无永久挂起 |
| SQL 字面量转义（首轮 CI 失败修复） | ✅ | `1388778a` 修复后的 `L874-878`、`L919-921`、`L946-950`、`L996-998`、`L1043-1045`、`L1080-1084` 续行反斜杠与单空格正常；本地 `cargo test --no-run` 编译通过 |

### Finding 清单（按严重度）

| ID | 严重度 | 文件:行号 | 可复现证据 | 对正确性影响 | 阻断接受 |
|---|---|---|---|---|---|
| F-01 原问题 | MAJOR（已关闭） | `tests/goal_chat_domain_context.rs:893-1114` | 旧 HEAD `64c12bdd` 手写 `UPDATE goal_chat.goal_chat SET status`；现 HEAD 改为公开 lifecycle + execution/activation 行 gate + `pg_stat_activity` 精确锁等待 | 原为回归保护缺口；现两种交错顺序均被覆盖 | 否（已解决） |
| F-02 原问题 | MINOR（已关闭） | `tests/goal_chat_domain_context.rs:870-891, 945-955, 1079-1089` | 旧检测实例级 `count(*)`；现限定 DB/observer/Lock/精确 blocker 并按 query 前缀反查 PID | 原为并行分片假阳性风险；现证据足以证明确切 blocker 关系 | 否（已解决） |
| OBS-03 | OBSERVATION (P3) | `tests/goal_chat_domain_context.rs:870-891` | `wait_for_lock_waiter` 未约束 waiter 的 `query` 文本或 `application_name`，仅约束 blocker PID 与 `wait_event_type='Lock'`；理论上同测试 DB 内若有另一会话被同一 PID 阻塞也会使 `count(*) > 0` | 不导致错误通过：`#[sqlx::test]` 每用例独立 DB，测试控制全部连接；`L945-955`/`L1079-1089` 的 PID 反查进一步锁定目标后端，waiter 身份由排除法唯一确定 | **否** |
| OBS-04 | OBSERVATION (P3) | `tests/goal_chat_domain_context.rs:871` | 5s 超时为固定值；极端 CI 负载下可能超时 flake（非顺序误判） | 仅测试稳定性，不涉及生产正确性；精确 HEAD CI 四分片已通过 | **否** |

## 5. Concurrency correctness analysis

**锁序一致性**：`activation.rs:96-148` `write_activation` 的顺序为 `load_goal_chat`（OwnerScope/tenant 授权）→ `pool.begin()` → `SELECT status FROM goal_chat.goal_chat WHERE tenant_id=$1 AND id=$2 FOR UPDATE` → `status != "active"` 则 `Conflict("goal_chat_not_active")` → 同事务 `SELECT EXISTS (... goal_chat.subject ...)` → `upsert_activation(&mut tx, ...)` → `tx.commit()`。

`lifecycle.rs:41-77` `transition_to_terminal`：`load_goal_chat` → status 预检 → `pool.begin()` → `SELECT id FROM goal_chat.goal_chat ... FOR UPDATE` → `terminalize_for_goal_chat`（`execution.rs:735-765`：先 `UPDATE goal_chat.execution`，再 `UPDATE goal_chat.member_assignment`）→ `UPDATE goal_chat ... WHERE status='active'` + `rows_affected` 检查 → `tx.commit()`。

两者共享「GoalChat 行首锁」。PostgreSQL READ COMMITTED 下 `SELECT ... FOR UPDATE` 等待前一个事务提交后会重读最新已提交版本，因此谁先提交决定结果：

- **终态先提交** → 激活取锁读到 `completed`/`cancelled` → 409 `goal_chat_not_active`，且不进入 `upsert_activation` → 无终态后写入。
- **激活先提交** → 终态取锁不受阻塞地执行终态化；已写入的 active 激活行作为历史保留，读取路径 `list_activations`（`activation.rs:185-225`）不做终态限制，仍可读。

**全仓锁序审计**（`grep "FOR UPDATE" crates/pm-application/src/goal_chat/`）：`execution.rs:145,501`、`lifecycle.rs:53,157`、`ops.rs:154`、`refresh.rs:357,865`、`workspace.rs:109,148,376,400`、`mod.rs:517,597,920,935` 均为 GoalChat 首锁后再取子行锁；`execution.rs:428`、`mod.rs:935` 仅锁单表子行且不再回锁 GoalChat。未发现「先子行后 GoalChat」的反转，故未引入新的死锁环。

**事务与授权**：`migrations/0078_goal_chat_domain_context.sql:30-59` 中 `fk_activation_goal_chat`（`tenant_id, goal_chat_id` → `goal_chat.goal_chat`）会在插入时对 GoalChat 行取 KEY SHARE，与 GoalChat 首锁顺序一致；`uq_subject_domain_object_activation_ref` 支撑幂等 upsert。Subject 存在性检查在事务内按 `(tenant_id, goal_chat_id, subject_id)` 执行，与原 `ensure_subject_in_goal_chat`（`domain_object.rs:433-453`）语义一致，无绕过。`upsert_activation` 使用 `ON CONFLICT DO UPDATE`，保留显式 `inactive` 历史行语义。

**既有架构残差（非本 PR 引入，沿用 Phase 2T OBS-01/02 记录）**：
- `activation.rs:105` 的 `load_goal_chat` 授权在事务外（与 `lifecycle.rs:47` 同模式），成员资格撤销与在途写入的 TOCTOU 属 Owner 已决策排除的既有授权边界行为。
- `activation.rs:119-134` 终态错误优先于 `subject_not_found`；GoalChat 级授权仍最先执行，不泄露跨租户存在性。

## 6. PostgreSQL lock evidence analysis

锁证据链（terminal-first）：`execution_gate` 持有 Execution 行锁 → `wait_for_lock_waiter(pool, gate_pid)` 证明公开 lifecycle 被 `gate_pid` 阻塞 → `L945-955` 用 `query LIKE 'UPDATE goal_chat.execution%'` 与 `gate_pid = ANY(pg_blocking_pids(pid))` 锁定 `lifecycle_pid` → `wait_for_lock_waiter(pool, lifecycle_pid)` 证明 spawned activation 被 `lifecycle_pid` 阻塞于 `Lock` 事件 → 释放 gate 后断言 409 与 0 行。

锁证据链（activation-first）：`activation_gate` 持有 activation 行锁 → `wait_for_lock_waiter(&pool, gate_pid)` + `L1079-1089` `query LIKE 'INSERT INTO goal_chat.subject_domain_object_activation%'` 锁定 `activation_pid` → `complete_goal_chat` spawn → `wait_for_lock_waiter(&pool, activation_pid)` 证明公开 lifecycle 等待 `activation_pid` → 释放 gate 后断言激活先提交且终态随后完成、active 历史可读。

`LIMIT 1` 的 PID 反查未写 `pid <> pg_backend_pid()`，但观测 backend 执行的是 `SELECT pid FROM pg_stat_activity ...`，不会匹配 `UPDATE goal_chat.execution%` 或 `INSERT INTO ...%` 前缀，因此不会误取自身 PID。总体上，证据足以证明「确切 blocker」而非仅「存在某个等待者」；唯一理论残差为 OBS-03。

## 7. Production-code scope verification

| 区间 | 涉及文件 | 结论 |
|---|---|---|
| Phase 2U：`64c12bdd..1388778a` | 仅 `crates/pm-application/tests/goal_chat_domain_context.rs`（+208 / −45） | `git diff 64c12bdd HEAD -- crates/pm-application/src/goal_chat/activation.rs` 输出为空，**Phase 2U 未修改生产实现**，仅修复测试证据 ✅ |
| 全 PR：`a47db0d..1388778a` | `activation.rs`（+61 / −26，commit `1be515c7`）；`tests/goal_chat_domain_context.rs`（+327 / −1） | 生产语义变更来自 Phase 2R/2T 实现，已在 Phase 2S/2T 审查基线 `64c12bdd` 中；本次只定向复核 Phase 2U 修复是否引入意外生产语义变化 → 无 ✅ |
| 越界检查 | `git diff --stat` 仅 2 个文件 | 无 migration/schema、HTTP 路由、前端、Central IVP、部署或其他无关模块变更 ✅ |

## 8. CI evidence verification

来源：GitHub API `GET /repos/Idevance/ai-pm/actions/runs/52229984362` 与 `/jobs?per_page=100` 及 `/jobs/{id}`（2026-12-28 核验）。

| 项 | 实测 |
|---|---|
| Run | `52229984362` — `CI Tiered`，`status=completed`，`conclusion=success` |
| HEAD 关联 | `head_sha = 1388778ae50e1bfb07814a708e17380c863cf15a`，`head_branch = feat/dev-task-176-hci01-v04-backend` ✅ 与要求 HEAD 一致 |
| PASS（9 jobs） | Change impact triage；Full CI (tier 2) / public-registry-build（含 `Run workspace Clippy`、`Check Rust formatting for changed files`、`Verify locked dependency metadata`、`Verify all Digua crates resolve from crates.io`、`Verify SQLx migration versions are unique` 等全部步骤 success）；Linux workspace doctests；linux-test-archive；windows-mirror-lock；Linux full tests shard 1/4、2/4、3/4、4/4 |
| **SKIPPED（3 jobs，未计为 PASS）** | `Rust quick checks (affected closure)`、`Rust tests (affected closure)`、`Windows checks (affected closure)` — 由 Tier 2 选择器跳过，结论为 `skipped` |
| 测试覆盖配置 | `.github/workflows/pa08-registry-portability.yml`：`cargo nextest archive --workspace --locked` + `cargo nextest run --archive-file ... --partition hash:N/4 --test-threads 2 --no-fail-fast`，PostgreSQL 16 服务；四个分片覆盖全 workspace 测试 |
| 本地独立验证 | 精确 HEAD detached worktree 下 `cargo test --locked -p pm-application --test goal_chat_domain_context --no-run` **编译成功**（2m10s，4 条既有 `dead_code` 警告，无错误），证明最终 SQL 字面量与测试代码可编译 |
| 未完成项（不虚构） | 本机无 PostgreSQL 服务/Docker daemon，**未本地执行数据库运行时测试**；未认证 API 下载 job 日志返回 `403 Must have admin rights to Repository`，**未逐条读取单个测试用例的执行行** |

## 9. Remaining risks

| 类别 | 风险 / 条件 | 等级 | 阻断 |
|---|---|---|---|
| 身份/治理 | 本机唯一 GitHub 认证身份为 `luqizheng`（PR #89 作者与仓库 Owner）；由其提交 Review 构成作者自审/Owner 代第二方批准，违反独立性要求 → **GitHub Review 未提交** | 治理必需 | 完成独立第二方签核前阻断，非代码阻断 |
| 证据边界 | CI 逐条日志未读取（403）、本地 DB 测试未执行；当前 CI 结论与 workflow 分区配置为强间接证据 | P3 | 否 |
| 测试精度 | OBS-03：`wait_for_lock_waiter` 未约束 waiter query 文本；OBS-04：5s 超时理论 flake | P3 | 否 |
| 既有架构 | OwnerScope 授权 TOCTOU（既有 Owner 决策排除）、终态错误优先于 Subject 归属错误 | P3 | 否 |
| 治理边界 | 3 个 Tier 1 affected-closure jobs 为 SKIPPED；CI PASS 不自动推导 Owner Acceptance | 治理 | PR 保持 OPEN / Draft，不合并 |

## 10. Final recommendation 与条件

**Final recommendation: `ACCEPT`**（仅针对 F-01 / F-02 修复及 PR #89 代码范围；0 BLOCKER / 0 CRITICAL / 0 MAJOR / 0 MINOR 阻断发现，2 项 P3 非阻断观测。Phase 2T 的两项强制条件均已满足。）

未满足/需明确记录的条件：
- **C1（提交身份）**：正式 GitHub Review 必须由具备独立身份的 Reviewer 本人提交；本会话无该身份，故 **未提交任何 GitHub Review、未伪装审查记录**。不得以 `luqizheng` 代替。
- **C2（证据边界留痕）**：CI 逐条测试日志与本地 PostgreSQL 运行时执行未由本复审者直接观察；若项目策略要求逐条日志级证据，需由具备仓库 admin 权限者核验 shard 2/4 中 `activation_waiting_behind_public_terminal_transition_is_rejected` 与 `activation_commits_before_public_terminal_transition_waiting_on_goal_chat_lock` 的执行行。
- **C3（可选非阻断加固）**：可在 `wait_for_lock_waiter` 增加 `query LIKE` 预期前缀参数，使 waiter 身份直接受断言而非仅由排除法确定；不影响本次接受。

治理确认：未合并 PR #89、未关闭 PR #89、未部署、未修改 main、未启动 DEV-TASK-177、未扩大 DEV-TASK-176 授权范围、未把 CI PASS 当作 Owner Acceptance、未把实施者自身复核称作 Independent Review。PR #89 继续保持 OPEN / Draft。
