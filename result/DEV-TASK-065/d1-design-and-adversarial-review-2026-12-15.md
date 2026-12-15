# DEV-TASK-065 — D-1 设计调查与对抗性审查报告

- 日期：2026-12-15
- Task：DEV-TASK-065
- 报告状态：**Design recommendation / Proposed；等待独立审查与 Owner 决策**
- 审查范围：只读源码与协议核对；未修改 SEM/AI-PM/Runner 实现
- 源码基线：
  - SEM `main@949bbc8be52f3fa682556af019ea30eaa7ec01c5`
  - AI-PM `master@b27d2cda2fd72e085a1566d9f07e651ef4ae3d88`
  - dev-ai-om protocol 基线 `main@bab2d3b`（任务登记后文档主线继续推进）
- 核心协议：`IVP-SEM-PLATFORM-001`、`IVP-SEM-RUNNER-IDENTITY-001`、`IVP-SEM-RUNNER-DATA-001 v1.0.0-draft.3`

## 1. 执行结论

**推荐：D-1 由 SEM 内部的持久化派发分配器完成；AI-PM 继续只负责业务 Run 的派发资格和执行请求提交。**

不建议把 Computer 选择放入 AI-PM，也不建议在 Runner poll handler 内直接临时选择 Computer。SEM 已经是 Computer/Runner 身份、资源状态、基础设施投递、binding_epoch 和 release fence 的权威所有者；将选择逻辑放在 SEM，才能让 Computer 资格、单槽约束、投递创建与后续 claim/release 共用同一数据所有权和事务边界。

建议的 V1 形态：

1. AI-PM 通过现有 `POST /internal/sem/v1/executions` 提交执行请求。
2. SEM 在一个事务中持久化 Inbox + execution（当前已实现），提交后返回 202。
3. SEM 内部 allocator worker 扫描尚未绑定、未释放、尚无活动 delivery 的 `accepted` execution。
4. allocator 在 SEM 数据库事务内选择一个合格 Computer/active Runner，并创建唯一的 `queued execution_delivery`。
5. Runner 仍通过现有 HTTP long-poll `/data/executions/poll` claim；claim 事务继续负责 first-bind-wins，将 `execution.runner_id` / `execution.binding_epoch` 写入执行快照。
6. receipt、observations、release handover 继续走现有端点，不增加第二套状态机。

**重要区分：delivery assignment 不等于 execution binding。** 创建 delivery 时，SEM 将该 delivery 指派给一个 Runner，并在 delivery 行上固定其候选 epoch；只有 Runner 实际 poll claim 成功时，execution 才正式绑定。这样保留当前 unbound release fence：释放若先赢，queued delivery 被 retracted；claim 若先赢，平台收到 binding conflict 并转为 bound release。

本报告是设计建议，不是 Owner 架构决策；不授权实现。

## 2. 当前源码事实

### 2.1 AI-PM 已有业务派发器，不应再造一套

- `crates/pm-application/src/run_dispatch/sem_dispatch.rs`：
  - `dispatch_round` 选取业务侧 queued delivery Run，过滤 `executor_kind IS NULL`、到期、无 scheduling shield、Task ready（约 L36-L64）。
  - `prepare_and_submit` 在事务内按 Project → Run → Task 锁序复核候选和业务门禁；首提生成并持久化 `sem_request_id`，提交事务后才发起网络请求（约 L77-L220）。
  - 通过 `SemExecutionPort::submit_execution` 提交，`execution_id = task_run.id`；SEM 接受后 AI-PM 将 `executor_kind='sem'` 落账（约 L222-L292）。
- `apps/ai-pm-worker/src/main.rs`：
  - 第四条循环配置 SEM adapter，并反复运行 `dispatch_round`、`sync_round`、`release_terminal_round`（约 L143-L252）。
- `migrations/0060_sem_dispatch.sql`：
  - `sem_request_id` 是持久化 SEM 幂等键；Run ID 直接作为 SEM execution ID。

结论：AI-PM 的业务候选筛选和 Platform→SEM 请求提交已经存在。D-1 不应再做 Task/Run 资格判断，也不应把 SEM Computer 资源选择搬到 AI-PM。

### 2.2 SEM 只受理 execution，尚未创建 delivery

- `crates/sem-infrastructure/src/execution_api.rs:164-236`：
  - `submit_execution` 事务内写 `inbox`。
  - 首次 request_id 写入后，如果 execution 不存在，则写入 `execution`，状态为 `accepted`，保存 opaque prompt、Harness profile、runner requirements 和 correlation_id。
  - 事务提交后返回 202。
  - 此 handler 不选择 Computer、不读取 Runner heartbeat/resource，也不插入 `execution_delivery`。
- `migrations/0001_sem_inbox.sql:5-29`：
  - `inbox.request_id` 是主键。
  - `execution.execution_id` 是主键；初始 `binding_epoch` 和 `runner_id` 均为 NULL。
- `migrations/0006_runner_data_channel.sql:56-89`：
  - `execution_delivery` 已有完整持久化投递字段：delivery/execution/runner/computer/epoch/profile/prompt/state/timestamps。
  - 已有 C3 部分唯一索引：每个 Computer 最多一个 queued/delivered/receipt_accepted 非终结 delivery。
  - **没有 execution_id 活动 delivery 唯一约束**，需要设计是否补充。
- 当前生产代码没有 delivery allocator；此前调查确认 `INSERT INTO execution_delivery` 仅出现在测试夹具。当前源码结构与此结论一致。

### 2.3 Runner claim 已有事务栅栏，不应改写成第二套派发

- `crates/sem-infrastructure/src/identity/data_api.rs:881-1084`：
  - 每次 claim 重新验证 session、runner、key version 和 expiry。
  - 先读取最旧 queued delivery 候选，再先锁 execution 行，之后更新 delivery 状态，最后在同一事务内填充 `execution.runner_id` / `execution.binding_epoch`。
  - 当前 claim 的核心资格谓词包括 heartbeat freshness、resource freshness、accepting_work、非 draining、supervisor healthy/degraded、prompt size、未绑定以及无 unresolved uncertain。
  - 注释明确 R3-01 锁序为 execution → delivery，避免 claim/release 死锁环。
- `crates/sem-infrastructure/src/execution_api.rs:324-435`：
  - release 先锁 execution 行，再按 unbound/bound 状态与 epoch 裁决。
  - release 与 claim 通过 execution 行锁及 delivery 行状态更新串行化。
  - queued delivery 在 unbound release 先赢时被 retracted；claim 先赢时 unbound release 被拒绝并返回实际 epoch。
- 因此 allocator 必须尊重既有 execution → delivery 锁序，并确保它与 release/claim 的线性化点一致。

### 2.4 当前协议有两项与 D-1 直接相关的语义问题

1. Data Protocol §3 说明 poll claim 时提交 first-bind-wins binding；§9 又说 `binding_epoch` 固定于 delivery creation。两者并非必然矛盾，但必须明确“预分配 epoch”与“正式 binding”是两个时点。
2. Platform Protocol §3 规定同一 request_id + 同一 canonical payload 为 replay、同 key 不同 payload 为 conflict；但当前 SEM `inbox` 只有 request_id/message_id/execution_id，没有 payload hash。当前 handler 遇到 request_id 冲突时直接返回 Duplicate，没有比较 payload；新 request_id 指向已存在 execution_id 时，也没有比较原 execution payload。此处是现有 API 与协议契约不一致，D-1 不应把未经验证的冲突请求当作新的可派发执行。

## 3. 推荐设计：SEM 内部 durable allocator

### 3.1 生命周期

```text
AI-PM Run dispatcher
  └─ POST /internal/sem/v1/executions
       └─ SEM transaction: inbox + execution(state=accepted, unbound)
            └─ commit + 202 Accepted
                 └─ SEM allocator (durable scan; restart-safe)
                      ├─ no eligible Computer: keep execution accepted/unassigned
                      └─ eligible Computer found:
                           transaction:
                             lock execution
                             re-check accepted/unbound/no active delivery
                             lock selected Computer (SKIP LOCKED)
                             re-check Runner + heartbeat + resource + slot
                             INSERT execution_delivery(state=queued)
                             commit
                                  └─ Runner long-poll claim
                                       └─ execution → bound (runner_id + epoch)
                                            └─ receipt / observations / release
```

建议将 execution 表本身作为 allocator 的 durable work source；V1 不必引入 RabbitMQ/Kafka 或额外非权威队列。allocator 重启后重新扫描 `accepted` 且无活动 delivery 的 execution，即可恢复。可使用 bounded batch、短事务、可配置 idle interval；不要在 submit HTTP handler 中持有数据库事务等待 Runner 资源。

### 3.2 Computer 选择规则

SEM 是唯一选择权威。选择谓词至少应与当前 claim 资格保持一致，并在 allocator 创建时和 Runner claim 时分别校验：

- `computer.status = active`；
- 对应 Runner 存在且 `runner.status = active`；
- 当前 active key 与 Runner 的 `current_key_version` 一致；
- heartbeat 在既定 liveness 窗口内；
- resource report 在既定 freshness 窗口内；
- supervisor_state ∈ {healthy, degraded}；
- `accepting_work = true` 且 `draining = false`；
- 不存在该 Runner 尚未解决的 uncertain execution；
- Computer 没有 C3 所禁止的活动 delivery；
- prompt 长度不超过当前上限；
- `runner_requirements` 只能按已定义、可确定性验证的能力字段匹配；未知字段不得由 LLM 猜测或解释。

当前 claim SQL 已实现其中一部分，但未覆盖 computer.status、runner.active key 和 `active_execution_count` 的显式校验；session middleware 校验 runner/status/key，但不校验 Computer 状态。设计必须逐项标注“allocator 选择谓词”“claim 重新验证谓词”“现有实现覆盖情况”，并由 Owner 决定是否把缺失项纳入 D-1 或独立安全修复。不得静默声称现有资格谓词已经完整覆盖全部身份/Computer 状态。

**排序建议（需 Owner 确认）：** 在合格候选中，按历史 delivery 最近分配时间升序（从未分配者优先），再按 computer_id 稳定排序。该策略可避免固定选择最小 UUID Computer；若实现不希望依赖历史 delivery 聚合，可新增 SEM-owned last_assigned_at 字段，但应比较 schema 成本。不要用 Runner 自报 CPU/内存数值做 V1 加权评分，除非 runner_requirements/资源策略另有正式契约。

### 3.3 事务与锁序

建议 allocator 每个 execution 使用一个短事务：

1. 选择候选 execution，使用 `FOR UPDATE SKIP LOCKED` 锁定 execution 行；只处理 `infrastructure_state='accepted'`、`binding_epoch IS NULL` 且未 release 的行。
2. 锁定一个合格 Computer 行（`FOR UPDATE SKIP LOCKED`），同时解析其唯一 active Runner；候选资格在锁内重新检查。
3. 确认该 execution 没有 queued/delivered/receipt_accepted delivery；确认 Computer 无 C3 活动 delivery。
4. 创建 `execution_delivery`，写入 delivery_id、execution_id、runner_id、computer_id、binding_epoch、opaque prompt、profile、correlation_id、state='queued'。
5. 同事务提交。任何约束冲突都回滚整个分配，不允许只留下半个 reservation。

**全局锁序建议：execution → computer → delivery insert/index arbitration。** 必须进一步核对 computer retirement、runner revoke/key rotation 的现有锁序；如存在反向路径，需先修订设计，不能靠重试死锁掩盖。

### 3.4 Epoch 语义

推荐 V1 明确为：

- 每个 execution 在 V1 最多建立一次 Runner binding，不支持自动 rebind。
- allocator 创建唯一 delivery 时，为该 delivery 分配首个 binding epoch（V1 可固定为 1；若不固定，必须定义可证明单调的 SEM 持久化生成器）。
- 此时仅形成“预分配 delivery epoch”，`execution.binding_epoch` 仍为 NULL，`execution.runner_id` 仍为 NULL。
- Runner claim 在 execution 行锁内将 delivery 的 runner_id/epoch 写入 execution；这个提交点才是正式 binding。
- release 在 claim 前可按 unbound 路径 retracted queued delivery；claim 后只能携带精确 epoch 走 bound release。
- V1 不允许把 delivery 改派给另一 Runner，也不允许旧 delivery 的 observations 在新绑定下生效。
- 若未来支持 rebind，必须引入明确的 epoch generation/assignment generation 语义与新协议版本/变更记录；不得将“重建 delivery”当成自然重试。

V1 固定 epoch=1 的前提是确认 SEM 当前没有合法 rebind 路径。若 Owner 要求 V1 内支持重新分配，需另行设计 epoch ledger/sequence，并改变现有约束，不可直接 max(epoch)+1 而不处理并发和删除/保留语义。

### 3.5 幂等与唯一性

建议同时使用应用锁和数据库约束：

- 一个 execution 最多一个活动 delivery：新增部分唯一索引，覆盖 queued/delivered/receipt_accepted。
- 一个 Computer 最多一个活动 delivery：保留现有 `uq_delivery_active_per_computer`。
- allocator 以 execution 行锁作为分配串行化锚点；多 worker 通过 `SKIP LOCKED` 分摊。
- delivery_id 由 SEM 生成；重复 allocator tick 不生成第二个 delivery。
- 约束冲突后必须重新读取并分类为“已有同 execution delivery”“Computer 已被占用”“状态已变化”，不能一律当成成功。
- 不为 allocator 引入由 AI-PM 传入的 Computer/Runner ID；AI-PM 的 request_id 只负责 Platform→SEM acceptance 幂等，不负责 Runner delivery 身份。

### 3.6 无容量与故障恢复

- 无合格 Computer：execution 保持 accepted/unassigned，不得伪造 delivery、不得将其标记 failed，也不得让 HTTP acceptance 返回“Runner 已接收”。
- allocator 崩溃在 commit 前：事务回滚，下一轮重试。
- allocator 崩溃在 commit 后：delivery 行已持久化，下一轮通过活动 delivery 检查跳过；Runner poll 仍可领取。
- poll/claim 失败或 Runner 暂时离线：delivery 保持 queued；V1 不自动转派到另一 Runner。该行为可能造成队列滞留，应明确告警与人工恢复程序。
- release 先于 claim：现有 release 事务将 queued delivery 置为 retracted，释放 C3 槽位。
- claim 先于 release：execution 已绑定，unbound release 返回 binding conflict；AI-PM 应读取 snapshot 并使用 bound release。
- delivery 插入唯一约束冲突：回滚并重新扫描，不生成第二条活动投递。
- 数据库提交结果未知：allocator 下一轮以 execution + 活动 delivery 查询收敛，不以本地内存状态判断提交是否成功。

## 4. 关键未决项 / Owner 决策

| ID | 问题 | 建议 |
|---|---|---|
| D1-OD-01 | allocator 是 SEM 进程内后台 worker 还是独立 worker binary？ | V1 先采用 SEM 同服务进程中的独立 Tokio task；确保多副本通过 DB 锁竞争安全，不依赖单实例。 |
| D1-OD-02 | Computer 选择排序策略 | 接受“最久未分配优先 + computer_id tie-breaker”，或指定其他公平策略。 |
| D1-OD-03 | `runner_requirements` 的确定性匹配语义 | 逐字段核实 Platform DTO 与 Runner capabilities；未知字段 fail-closed。 |
| D1-OD-04 | active_execution_count 是否作为 admission 条件 | 当前 claim SQL 未使用该字段；Owner 需明确它是观测字段还是必须为 0 的硬门禁。 |
| D1-OD-05 | Computer retired / Runner revoke / key rotation 与 queued delivery 的交互 | 要求创建和 claim 双重校验；撤销/retire 后 queued delivery 是否 retracted 需明确。 |
| D1-OD-06 | no-capacity 的调度重试/退避/可观测性 | accepted execution 保持 pending；定义扫描周期、最大批次、队列年龄告警和 operator runbook。 |
| D1-OD-07 | inbox 幂等协议与当前实现不一致 | 在 D-1 实现前先决定独立修复或将 payload_hash/执行身份冲突检查纳入同一受理修复；不得继续声称同 key 不同 payload 已被拒绝。 |
| D1-OD-08 | execution_id 对应不同 request_id / 不同 payload | 增加 payload identity 检查；同 execution_id 不同内容必须 conflict，不能把旧 execution 当作新 payload 已受理。 |
| D1-OD-09 | delivery 创建时 epoch 的确切语义 | 确认 V1 epoch=1 且不 rebind；或另行批准持久化 generation 机制。 |

## 5. 对抗性审查

| 场景 | 必须保持的不变量 | 设计应对 |
|---|---|---|
| 两个 allocator 同时处理同一 execution | 只有一个活动 delivery | execution 行锁 + 活动 execution 唯一索引 |
| 两个 execution 同时竞争同一 Computer | C3 单槽 | Computer 行锁 + 现有 C3 部分唯一索引 |
| allocator 与 release 并发 | release/claim 只有一个先赢 | execution 行锁先行；queued release retraction |
| allocator 与 poll claim 并发 | 不能把未提交 delivery 暴露给 Runner | delivery insert 与事务提交后才可 poll |
| claim 与 release 并发 | 保持现有线性化顺序 | 复用现有 execution → delivery 锁序 |
| allocator commit 后进程崩溃 | 不丢 delivery、不重复创建 | DB 持久行 + 活动 delivery 唯一性 |
| commit 返回未知 | 重试不产生第二条活动 delivery | 以 DB 状态重新读取，不依赖内存 |
| Runner 在创建后掉线 | 不把断线解释为退出，不自动错误重派 | queued 保留、告警；V1 reassign 明确不支持 |
| Computer/Runner 被撤销 | 不再派发给失效身份 | allocator 和 claim 重新验证；撤销时 queued delivery 处置需决策 |
| 同 key 不同 payload | 不得伪装为 Duplicate | 当前 SEM 实现缺少 payload hash，需先修正 |
| 同 execution_id 不同 request_id/payload | 不得把旧执行当新请求接受 | 当前 SEM 实现缺少 payload equality 检查，需先修正 |

### 审查结论

推荐方案能复用当前 SEM 的 execution row、delivery ledger、C3 约束、poll claim、receipt、observation 和 release fencing，不需要新消息中间件，也不要求 AI-PM 访问 SEM 数据库。

但在实施前有三项硬门槛：

1. **幂等正确性**：Platform Protocol 已写明的 request_id/payload conflict 与当前 SEM handler 不一致，必须先修复或在同一实施范围中解决。
2. **身份/资格重验**：Computer active、Runner active/key 与 claim-time eligibility 的覆盖差异必须得到明确处置，尤其是 Computer retire 后的 queued delivery。
3. **epoch 冻结**：Owner 必须确认 V1 不支持 rebind，才能安全采用首个 delivery epoch=1 的最小方案。

本次是协调方的 adversarial design review，不冒充独立第三方审查。DEV-TASK-065 的最终设计通过仍需独立审查者基于相同 pinned baselines 复核。

## 6. 建议实施切片（仅供后续 Task 使用）

1. **D-1A — Acceptance idempotency hardening**：补齐 request_id payload hash、execution_id payload identity conflict，并增加协议一致性测试。
2. **D-1B — SEM allocator persistence path**：增加 allocator 服务/事务、Computer 选择、delivery 插入、活动 execution 唯一约束。
3. **D-1C — Eligibility and lifecycle hardening**：统一 Computer/Runner/key/heartbeat/resource/uncertain/revoke/retire 的 allocator 与 claim-time 谓词；定义 queued delivery 撤销处理。
4. **D-1D — Reliability and conformance**：多 worker 并发、崩溃点、commit-unknown、no-capacity、release/claim 竞争与共享 fixture 测试。
5. **D-1E — Operational rollout**：队列年龄/无容量指标、排障手册、灰度和关闭开关。

不得把上述切片直接视为实施授权。Owner 应先审查本设计和未决项，再单独激活实施 Task。

## 7. 证据链接

- [SEM execution acceptance @ 949bbc8, lines 164–236](https://github.com/Idevance/sem/blob/949bbc8be52f3fa682556af019ea30eaa7ec01c5/crates/sem-infrastructure/src/execution_api.rs#L164-L236)
- [SEM Runner claim transaction @ 949bbc8, lines 881–1084](https://github.com/Idevance/sem/blob/949bbc8be52f3fa682556af019ea30eaa7ec01c5/crates/sem-infrastructure/src/identity/data_api.rs#L881-L1084)
- [SEM delivery schema and C3 @ 949bbc8, lines 56–89](https://github.com/Idevance/sem/blob/949bbc8be52f3fa682556af019ea30eaa7ec01c5/migrations/0006_runner_data_channel.sql#L56-L89)
- [SEM execution and Inbox schema @ 949bbc8, lines 5–29](https://github.com/Idevance/sem/blob/949bbc8be52f3fa682556af019ea30eaa7ec01c5/migrations/0001_sem_inbox.sql#L5-L29)
- [AI-PM SEM dispatcher @ b27d2cd, lines 36–64 / 77–292](https://github.com/Idevance/ai-pm/blob/b27d2cda2fd72e085a1566d9f07e651ef4ae3d88/crates/pm-application/src/run_dispatch/sem_dispatch.rs#L36-L292)
- [AI-PM worker SEM loop @ b27d2cd, lines 143–252](https://github.com/Idevance/ai-pm/blob/b27d2cda2fd72e085a1566d9f07e651ef4ae3d88/apps/ai-pm-worker/src/main.rs#L143-L252)
- [Platform↔SEM protocol, §3](https://github.com/Idevance/dev-ai-om/blob/main/protocol/IVP-SEM-PLATFORM-001.md#3-ai-pm-to-sem-request)
- [Runner Data Protocol](https://github.com/Idevance/dev-ai-om/blob/main/protocol/IVP-SEM-RUNNER-DATA-001.md)
- [SEM current-state survey](https://github.com/Idevance/dev-ai-om/blob/main/protocol/SEM-RUNNER-SURVEY-2026-12-15.md)

## 8. Scope compliance

- Only public source, migrations and central protocol/task documents were read.
- No source code, tests, migrations, API schemas, configuration, CI, Runner repository or runtime state was changed.
- No production/shared database was accessed.
- No protocol was promoted to Approved/Active.
- No implementation Task was created or activated.
- The recommended design and implementation decomposition remain Proposed pending independent review and Owner decisions.
