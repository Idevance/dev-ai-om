# DEV-TASK-176 — Phase 2T 独立技术复审报告（PR #89）

| 项目 | 值 |
|---|---|
| Reviewer identity | 本会话独立代码复审执行者（AI 源码级独立复审；与 PR #89 实现上下文、Phase 2S AI 复审相互独立，未以 Phase 2S 结论作为结论依据）。**非独立人类第二方 / 非 Owner 签核**：当前工作区唯一可用的 GitHub SSH 认证身份为 `luqizheng`（PR #89 作者、仓库 Owner），未以该账号提交 PR Review，以免冒充第二方或代替 Owner 批准。 |
| Review date | 2026-12-28（GMT+8，2026-12-28T04:28Z 起核验） |
| PR | [Idevance/ai-pm #89](https://github.com/Idevance/ai-pm/pull/89) — `fix(goal-chat): guard Domain Object activation after terminalization`（OPEN / Draft，未合并） |
| Branch | `feat/dev-task-176-hci01-v04-backend` |
| Exact HEAD SHA | `64c12bddd1ae406a72ead3274dae0ce43232939d` |
| Base SHA | `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9` |
| Change scope | 2 files changed, +224 / −26 |
| Final decision | **PASS WITH CONDITIONS** |
| Findings | 0 BLOCKER / 0 CRITICAL / 0 MAJOR 代码缺陷；1 MAJOR 测试验证缺口；1 MINOR 测试工具精度问题；2 OBSERVATION（既有授权 TOCTOU 决策、错误优先级变化） |

## 1. 独立性声明与审查方法

- 直接读取 `64c12bddd1ae406a72ead3274dae0ce43232939d` 与 base `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9` 的精确 `git diff`，并导出该精确 HEAD 的源码逐行核查。
- 未采信 [Phase 2S AI 技术复审](IVP-ACTIVATION-TERMINAL-GUARD-REVIEW-PHASE-2S.md) 的任何判断；Phase 2S 仅在交接材料中作为背景引用，本报告结论独立形成。
- 使用 `git grep` 对精确 HEAD 全仓检索激活表写入点、GoalChat 状态更新点、全部 `FOR UPDATE` 行锁点以及 HTTP 错误映射，主动验证并发、事务、权限和状态机缺陷。
- 核验 CI run 元数据与 workflow 定义；**未在本地执行任何测试**（本机无 `cargo`、`psql`、PostgreSQL 服务或运行中的 Docker daemon），故本报告不将未执行测试表述为通过，也不把 CI 通过等同于代码正确。

## 2. 审查范围

### 2.1 PR 修改文件（精确 diff，2 个）

| 文件 | 变更 | 审查结论 |
|---|---|---|
| `crates/pm-application/src/goal_chat/activation.rs` | +61 / −26 | 新增 `write_activation`，统一 activate/deactivate 的 GoalChat 首锁、active 状态检查与同事务 Subject 校验 + upsert |
| `crates/pm-application/tests/goal_chat_domain_context.rs` | +163 / 0 | 新增 completed/cancelled 双终态拒绝测试与 PostgreSQL 锁等待测试 |

### 2.2 必须检查的未修改代码（精确 HEAD）

- `crates/pm-application/src/goal_chat/lifecycle.rs`（`transition_to_terminal` L41–77）
- `crates/pm-application/src/goal_chat/execution.rs`（`terminalize_for_goal_chat` L735–765、`finalize_completed` L488–529、`append_context_manifest_gated` L403–469）
- `crates/pm-application/src/goal_chat/domain_object.rs`（`ensure_subject_in_goal_chat` L433–453）
- `crates/pm-application/src/goal_chat/mod.rs`（授权 L217–331、`append_message` 锁序 L915–941、`select_subject` L585–640）
- `AGENTS.md`（本地测试/DB 规则与中央文档权威）

### 2.3 辅助核验的未修改上下文

`migrations/0078_goal_chat_domain_context.sql`、`apps/pm-api/src/pm_goal_chat.rs`（L353–390、L682–686）、`apps/pm-api/src/support.rs`（L137–147）、`crates/pm-application/src/goal_chat/ops.rs`（L225–260）、`.github/workflows/ci.yml`、`.github/workflows/pa08-registry-portability.yml`。

### 2.4 修改范围确认

| 范围项 | 是否受影响 | 依据 |
|---|---|---|
| 数据库 schema / migration | 否 | `git diff --name-status` 仅 2 个 Rust 文件；0078 激活表 FK/UNIQUE 约束未改 |
| HTTP API 路由 | 否 | `apps/pm-api/src/pm_goal_chat.rs` 未改；仅错误码由既有 `409` 映射返回 |
| 前端 | 否 | 无前端文件 |
| Central IVP protocol | 否 | 无 `protocol/` 或契约文件 |
| 其他无关模块 | 否 | 仅 `activation.rs` 与对应集成测试 |

## 3. 核心审查项逐项结论

| # | 检查项 | 结论 | 证据 |
|---|---|---|---|
| 1 | 并发锁顺序 | ✅ 一致 | `activation.rs:108-115` `SELECT status ... FOR UPDATE`（GoalChat 首锁）；`lifecycle.rs:53-58` 同为 GoalChat 首锁，之后才进入 `execution::terminalize_for_goal_chat`。全仓 `FOR UPDATE` 清单中无「先锁激活/子行再锁 GoalChat」路径；`execution.rs:428` 仅锁 Execution 行且不回锁 GoalChat，不构成反转。 |
| 2 | 终态保护 | ✅ 通过 | `activation.rs:119-121`：`status != "active"` 一律 `GoalChatError::Conflict("goal_chat_not_active")`；activate 与 deactivate 共用 `write_activation`，completed/cancelled 均被拒。`apps/pm-api/src/support.rs:142` 映射为 HTTP `409`，message 为 `goal_chat_not_active`。 |
| 3 | 并发竞争 A/B | ✅ 一致 | **A（激活先取锁）**：在 active 下完成 upsert 并提交，随后终态转换取锁完成终态化——写入发生在终态之前，无终态后写入。**B（终态先取锁）**：终态提交后激活取锁读取 `status != active`，直接 409 返回，无写。`FOR UPDATE` 在事务内重读状态，不受事务外 `load_goal_chat` 陈旧读影响。PostgreSQL READ COMMITTED 下等待者取锁后可见最新已提交版本。 |
| 4 | 授权与租户隔离 | ✅ 保留 | `activation.rs:105` 保留 `load_goal_chat`（active human + OwnerScope 成员/Product 成员 + tenant_id 过滤）；锁查询绑定 `acting.tenant_id` + `goal_chat_id`；Subject 存在性在事务内以 `(tenant_id, goal_chat_id, subject_id)` 校验；`upsert_activation` 外键同样锚定三元组。`apps/pm-api/src/pm_goal_chat.rs:353-390` 未变，caller 由鉴权层注入。生产侧 `subject_domain_object_activation` 唯一写入点为 `activation.rs:66`，无绕过路径。授权 TOCTOU 见 OBS-01。 |
| 5 | 事务原子性 | ✅ 通过 | `pool.begin()` → GoalChat FOR UPDATE → status 检查 → Subject 检查 → `upsert_activation(&mut tx, ...)` → `tx.commit()`；任一检查失败在 upsert 前返回并回滚。`ON CONFLICT ... DO UPDATE` 保持幂等及显式 `inactive` 历史行语义（不删行）。 |
| 6 | 测试质量 | 🟡 有条件通过 | 双终态 × activate/deactivate 顺序覆盖完整（L792–866）；锁等待测试（L868–951）确实检测 `pg_stat_activity.wait_event_type='Lock'` 而非任意 sleep，但**不调用公开 `complete_goal_chat`/`cancel_goal_chat`**，见 F-01、F-02。 |
| 7 | 修改范围 | ✅ 无越界 | 见 §2.4。 |

## 4. Findings（按严重度排序）

### F-01｜MAJOR｜并发竞态测试未经过公开 lifecycle service 路径

- **文件 / 位置**：`crates/pm-application/tests/goal_chat_domain_context.rs:868-951`，函数 `activation_waiting_behind_terminal_transition_is_rejected`
- **问题描述**：测试在独立事务中手写 `SELECT status ... FOR UPDATE`（L874–882）与手写 `UPDATE goal_chat.goal_chat SET status='completed', finished_at=now(), revision=revision+1, updated_at=now()`（L923–932）来模拟终态转换；在该并发交错中没有调用公开的 `complete_goal_chat` 或 `cancel_goal_chat`。它验证的是「激活事务在 GoalChat 行锁之后读取到非 active 状态即拒绝写入」这一半边的路径，而 `lifecycle::transition_to_terminal` 的首锁顺序、执行终态化（`terminalize_for_goal_chat`）以及 `AND status='active'`/`rows_affected` 分支均未在该交错中被真实触发。公开的 `complete_goal_chat` / `cancel_goal_chat` 仅在顺序测试 L813–817 被调用。
- **触发条件**：未来对 `lifecycle::transition_to_terminal` 的重构移除或改变 GoalChat 首锁顺序、或把终态化前置到另一锁域；本测试的模拟 SQL 仍保持 GoalChat 首锁，CI 不会报警。
- **实际影响**：生产代码当前证明是正确的（`lifecycle.rs:53` 源码可直接核对），但对「真实生命周期调用路径与激活写入串行化」这一 PR 核心不变量缺少端到端并发回归保护；`cancelled` 终态也未进入并发交错。属于**验证缺口**，非已证实的代码缺陷。
- **修复建议**：增加通过公开 lifecycle service 执行的并发测试（可执行设计见 §5），至少覆盖：(a) 激活先持锁 → `complete_goal_chat` 等待 → 激活提交 → 终态随后完成；(b) `complete_goal_chat` 或 `cancel_goal_chat` 先持锁 → 激活等待 → 终态提交 → 激活返回 `409 goal_chat_not_active`。在补充前，本项作为 PASS WITH CONDITIONS 的强制条件（或由 Owner 明确书面接受残差）。

### F-02｜MINOR｜`pg_stat_activity` 锁等待检测未限定当前数据库与阻塞关系

- **文件 / 位置**：`crates/pm-application/tests/goal_chat_domain_context.rs:903-920`
- **问题描述**：`SELECT count(*) FROM pg_stat_activity WHERE wait_event_type='Lock' AND query LIKE 'SELECT status FROM goal_chat.goal_chat%'` 是实例级视图，未限定 `datname = current_database()`、`pid <> pg_backend_pid()`，也未校验 `pg_blocking_pids(pid)` 包含持锁的 `terminal_tx` 后端 PID。`#[sqlx::test]` 虽为每个用例建独立数据库，但同一 PostgreSQL 实例上 CI 四分片并行执行其他测试时，其他数据库中同样形状等待语句可能造成假阳性。
- **触发条件**：并行测试分片中另一事务正等待同前缀查询的行锁；本测试的 `activation_task` 尚未进入其 `FOR UPDATE` 语句即被判定为「已在等待」。
- **实际影响**：削弱「锁定等待顺序」观测的因果证明力；但不会造成错误通过代码正确性结论——即使检测提前满足，`terminal_tx` 随后提交终态，激活事务仍会在其 `SELECT ... FOR UPDATE` 中读到 `completed` 并返回 409，最终断言仍成立。
- **修复建议**：增加 `AND datname = current_database() AND pid <> pg_backend_pid() AND $1 = ANY(pg_blocking_pids(pid))`（`$1` 绑定 `terminal_tx` 所在连接的 `pg_backend_pid()`；需在同一连接上先查询 `pg_backend_pid()`），将检测精确绑定到本测试的阻塞关系。

### OBS-01｜OBSERVATION｜OwnerScope 授权检查位于事务外（既有设计决策）

- **文件 / 位置**：`activation.rs:105` → `mod.rs:310-331` `load_goal_chat`
- **问题描述**：授权校验发生在 `pool.begin()` 之前，与锁内终态校验分开；期间若 OwnerScope 成员资格被撤销，已通过授权检查的在途写入不会被授权锁 fencing。
- **触发条件**：成员资格撤销与激活写入并发。
- **实际影响**：既有跨 Goal-chat 授权边界行为，并非本 PR 引入；`mod.rs:9` 明确记录 Owner 已决策排除授权并发/TOCTOU fencing（S0 V0.3 §8）。本 PR 在锁内重新按 `tenant_id + goal_chat_id` 校验状态与 Subject，未扩大授权面。
- **修复建议**：无需在 PR #89 内修改；作为既有架构残差保留记录。

### OBS-02｜OBSERVATION｜终态错误优先于 Subject 归属错误

- **文件 / 位置**：`activation.rs:119-134`
- **问题描述**：对已终态的 GoalChat，若 `subject_id` 不属于该 GoalChat，现返回 `409 goal_chat_not_active` 而非旧路径的 `404 subject_not_found`（状态检查先于 Subject 存在性检查）。
- **触发条件**：终态 GoalChat + 合法 principal + 无效/跨 GoalChat 的 subject_id。
- **实际影响**：GoalChat 级 OwnerScope 授权仍在最前，不泄露其他租户/资源存在性；与 `workspace.rs`、`ops.rs` 的终态优先语义一致。
- **修复建议**：无需修改；确认该优先级符合 V0.4 契约即可（OBSERVATION 级）。

## 5. 可执行的补充并发测试设计（针对 F-01）

以下设计可作为补丁加入 `crates/pm-application/tests/goal_chat_domain_context.rs`（本审查者无本地 Rust/PostgreSQL 环境，未编译执行，需由实现方落地并跑 CI 验证）。核心要求是：**并发交错中调用的是公开 `complete_goal_chat` / `cancel_goal_chat` 与 `activate_domain_object` / `deactivate_domain_object`，而非手写等价 SQL**；顺序由 PostgreSQL 锁等待观测决定，不用固定 sleep 赌调度。

公共辅助函数（对应 F-02 修复）：

```rust
async fn wait_for_lock_waiter(pool: &PgPool, blocker_pid: i32) {
    tokio::time::timeout(Duration::from_secs(5), async {
        loop {
            let waiting: i64 = sqlx::query_scalar(
                "SELECT count(*) FROM pg_stat_activity \
                  WHERE datname = current_database() AND pid <> pg_backend_pid() \
                    AND wait_event_type = 'Lock' \
                    AND $1 = ANY(pg_blocking_pids(pid))",
            )
            .bind(blocker_pid)
            .fetch_one(pool)
            .await
            .unwrap();
            if waiting > 0 { break; }
            tokio::time::sleep(Duration::from_millis(10)).await;
        }
    })
    .await
    .expect("background service must block on the GoalChat row lock");
}
```

**用例 1（顺序 B：公开终态服务先持锁，激活等待并被拒；对 completed 与 cancelled 各跑一次）**

1. `let (gc, subject, acting) = fixture(&pool, code).await;`，先通过公开 `activate_domain_object` 预置一条 active 记录（用于断言既有记录不被改写）。
2. 主任务用 `gate_tx = pool.begin()` 执行 `SELECT status FROM goal_chat.goal_chat WHERE tenant_id=$1 AND id=$2 FOR UPDATE`，并在 `gate_tx` 同一连接取 `gate_pid = SELECT pg_backend_pid()`。
3. `complete_task = tokio::spawn(async move { complete_goal_chat(&pool_b, &acting_b, gc).await })`（cancelled 变体调用 `cancel_goal_chat`）；主任务 `wait_for_lock_waiter(&pool, gate_pid).await` 确认公开 lifecycle service 确实在 GoalChat 首锁处阻塞。
4. `drop(gate_tx)`；此时 `complete_task` 获得锁并执行 `terminalize_for_goal_chat` + 状态更新。主任务在 `pg_stat_activity` 中以 `datname = current_database() AND query LIKE 'SELECT id FROM goal_chat.goal_chat%'` 找到 `complete_task` 的 `blocker_pid`（排除 `gate_pid` 与自身 PID）。
5. `activation_task = tokio::spawn(async move { activate_domain_object(&pool_c, &acting_c, gc, subject, req).await })`，随后 `wait_for_lock_waiter(&pool, blocker_pid).await` 确认激活等待在**公开 lifecycle 事务**的 GoalChat 行锁上。
6. `complete_task.await.unwrap().unwrap()` 断言 `status = "completed"`（或 `"cancelled"`）；`activation_task.await.unwrap()` 断言 `Err(GoalChatError::Conflict("goal_chat_not_active"))`；`list_activations` 断言原有记录仍为 `active` 且行数未增。对 `deactivate_domain_object` 重复步骤 5–6。

**用例 2（顺序 A：激活先提交，公开终态服务随后完成）**

1. 独立 fixture；用 `gate_tx` 持 GoalChat 首锁，spawn `activation_task = tokio::spawn(activate_domain_object(...))`，`wait_for_lock_waiter(&pool, gate_pid)` 确认激活在锁上等待。
2. `drop(gate_tx)`；`let view = activation_task.await.unwrap().unwrap();` 断言 `state == "active"`（激活先提交）。
3. 调用公开 `complete_goal_chat`（另建 fixture 跑 `cancel_goal_chat`），断言终态成功；随后再调用 `activate_domain_object` / `deactivate_domain_object` 断言 `409 goal_chat_not_active` 且激活行数不变。

关键约束：所有等待检测限定 `current_database()` 并用 `pg_blocking_pids` 建立精确阻塞关系；不使用任意 sleep 赌顺序；完整状态与执行终态化副作用由公开服务产生。

## 6. CI 核验

来源：GitHub API `GET /repos/Idevance/ai-pm/actions/runs/52208437338` 与 `/jobs?per_page=100`（2026-12-28 核验）。

| 项 | 核验结果 |
|---|---|
| Run | `52208437338` — `CI Tiered`，event `pull_request`，status `completed`，conclusion `success` |
| HEAD 匹配 | `head_sha = 64c12bddd1ae406a72ead3274dae0ce43232939d`，`head_branch = feat/dev-task-176-hci01-v04-backend` ✅ 与要求精确 HEAD 一致 |
| 执行任务（9 success） | Change impact triage；Full CI (tier 2) / public-registry-build、windows-mirror-lock、Linux workspace doctests、linux-test-archive、Linux full tests (shard 1/4、2/4、3/4、4/4) |
| **Skipped（3，不得称 passed）** | `Rust tests (affected closure)`、`Windows checks (affected closure)`、`Rust quick checks (affected closure)` — 由 Tier 2 选择器跳过（0s） |
| Cancelled / Failed / 未执行必需任务 | 无 cancelled、无 failed；3 个 skipped 为 tier 1 条件任务，不是失败，也**不是通过** |
| 测试环境证据 | workflow 定义 `pa08-registry-portability.yml` 显示 4 个分片在 `postgres:16` 服务上以 `cargo nextest run --archive-file ... --partition hash:N/4 --test-threads 2 --no-fail-fast` 执行完整 workspace 测试；归档由精确 HEAD 构建。 |
| 核验限制 | 未认证 GitHub API 下载 job 日志返回 `403 Forbidden`，job HTML 页面不内联日志正文；因此**未逐条读取** `activation_writes_are_rejected_after_completed_and_cancelled` / `activation_waiting_behind_terminal_transition_is_rejected` 的单独执行行。CI 成功是强间接证据，不等于本审查者亲自执行测试，也不等于代码正确。 |

## 7. Final decision 与条件

**PASS WITH CONDITIONS**。

生产代码在锁顺序、终态保护、两种并发顺序、授权/租户隔离、事务原子性与修改范围上均通过独立核查；未发现 BLOCKER / CRITICAL / MAJOR 代码缺陷。以下为进入下一阶段前必须满足的条件：

1. **条件 1（对应 F-01）**：补充通过公开 `complete_goal_chat` / `cancel_goal_chat` 执行的并发回归测试（§5 设计），在真实 PostgreSQL 上验证两种交错顺序；或由 Owner 明确书面接受该验证残差并记录理由。
2. **条件 2（对应 F-02）**：收紧锁等待检测至 `current_database()` + `pg_blocking_pids`，消除并行分片假阳性。

在条件满足或 Owner 书面豁免前：PR #89 保持 OPEN / Draft；不得合并、部署、发布，不得触碰生产/Alpha 数据库，不得启动 DEV-TASK-177。

## 8. 残差风险与后续要求

| 项 | 说明 |
|---|---|
| 验证残差 | 本审查者未在本地执行测试；CI job 日志正文未逐条核验；公开 lifecycle service 的并发交错测试缺口（F-01） |
| 既有架构残差 | 授权 TOCTOU fencing 按 Owner 决策排除（OBS-01）；终态优先于 Subject 归属错误（OBS-02） |
| 后续要求 | PR #89 作者/实现方补充测试并在精确新 HEAD 重跑 CI；独立复审方可对补充提交做定向复核；Owner 完成最终验收与合并授权 |
| GitHub Review | **未提交**。当前唯一认证账号 `luqizheng` 即 PR 作者/仓库 Owner，提交 Review 将构成作者自审或 Owner 代替第二方批准，违反独立性要求；本报告以 dev-ai-om 仓库文档形式留痕 |

## 9. 治理边界确认

本次工作仅形成审查报告与索引更新：未修改 PR #89 实现代码，未提交 GitHub PR Review，未批准或合并 PR，未部署/发布，未修改任何生产或 Alpha 数据库，未启动 DEV-TASK-177。
