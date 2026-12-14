# DEV-REVIEW-029 — Idevance WS-2 V0.5 / WS-5 V0.4 精确版本独立对抗性审查报告

- **Date**: 2026-12-14
- **Review type**: Independent Adversarial Review（独立对抗性规格审查）
- **Reviewer qualification**: **独立审查会话，仅提供只读咨询意见，无批准权。** 本报告不构成 Owner ACCEPT、不冻结协议、不推进 Task 状态、不授权任何实现/Schema/API/迁移/测试/平台探针/主机操作或物理清理。
- **Targets (exact GitHub `main` blobs verified)**:
  - **WS-2 V0.5**: [`docs/dev/plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.5.md`](../plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.5.md) — exact blob `8ba9ff254fa43d57ab5117f4eaa3675c4ae29bbf`（**EXACT MATCH**）
  - **WS-5 V0.4**: [`docs/dev/plans/DEV-PLAN-007-WS5-git-preservation-capability-specification-v0.4.md`](../plans/DEV-PLAN-007-WS5-git-preservation-capability-specification-v0.4.md) — exact blob `82cff0e241c2ad1ac27c97c9781926ea17921abb`（**EXACT MATCH**）
- **Audit baseline**: `Idevance/dev-ai-om` `main` @ `806b04f01d3fb10c8ad459ec6e77b401f10933a1`（归档提交前在最新主线 `a1022bbc358cbacc6dfa4315dced87df17f4a41f` 复核两目标 blob 均未变化）
- **Verdict**:
  - **WS-2 V0.5**: **`CHANGES_REQUIRED`**（P0: 0 / P1: 1 / P2: 6 / P3: 4）
  - **WS-5 V0.4**: **`CHANGES_REQUIRED`**（P0: 0 / P1: 2 / P2: 5 / P3: 2）
  - **Cross-document**: **`CHANGES_REQUIRED`**（P0: 0 / P1: 1 / P2: 2 / P3: 2）
- **Status preservation**: WS-2 V0.5 与 WS-5 V0.4 均保持 **Proposed**；DEV-TASK-058 / DEV-TASK-061 状态未变更；协议未冻结。

---

## A. WS-2 V0.5 Independent Review

### A.1 精确 Blob 验证结果

| 字段 | 预期值 | `origin/main` 实测值 | 结果 |
|---|---|---|---|
| Repository | `Idevance/dev-ai-om` | `git@github.com:Idevance/dev-ai-om.git` | 一致 |
| Branch / Commit | `main` | 审查基线 `806b04f01d3fb10c8ad459ec6e77b401f10933a1`；归档复核 `a1022bbc358cbacc6dfa4315dced87df17f4a41f` | 一致 |
| Path | `docs/dev/plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.5.md` | 同左 | 一致 |
| Blob SHA | `8ba9ff254fa43d57ab5117f4eaa3675c4ae29bbf` | `8ba9ff254fa43d57ab5117f4eaa3675c4ae29bbf` | **EXACT MATCH** |

### A.2 审查范围和读取材料

全部材料自 `origin/main@806b04f0` 只读加载并核验精确 blob：

- **治理与认知上下文（KB / ProjC / PC 三域索引 + 执行边界）**：
  - `AGENTS.md` (`457020dc`)、`docs/cognition/README.md` (`86fbde68`)、`docs/cognition/loading-policy.md` (`c8b611cc`)
  - `docs/cognition/kb.md` (`04999a12`)、`docs/cognition/project-cognition.md` (`89091ff1`)、`docs/cognition/product-cognition.md` (`d8adf2e3`)、`docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md` (`fdd0420c`)
- **上游规范、Owner 决策与审查历史**：
  - [`DEV-DECISION-PACKAGE-006`](../decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md) (`438c6f0a`)、[`DEV-DECISION-PACKAGE-007`](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) (`d41e50f0`)
  - [`RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md`](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md) (`f96b8b4f`，规范段与 Owner 批准 `f9b794ee` 一致)
  - [`DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md`](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) (`e16dd376`，Owner-confirmed)
  - [`DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md`](../plans/DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md) (`c8aba9c1`, §3)
  - [`DEV-REVIEW-023`](./DEV-REVIEW-023-dev-task-014-v1-3-independent-design-review.md) (`288fc2f0`)、[`DEV-REVIEW-026`](./DEV-REVIEW-026-ws0-unified-contract-v0-3-follow-up-review.md) (`b15e082b`)、[`DEV-REVIEW-027`](./DEV-REVIEW-027-dev-task-056-acceptance-evidence-audit.md) (`46288e09`)
- **任务记录、状态板与配套核查报告**：
  - [`DEV-TASK-058`](../tasks/DEV-TASK-058-ws2-sem-cleanup-relay-release-evidence.md) (`69f37ba7`)、[`STATUS-BOARD.md`](../tasks/STATUS-BOARD.md) (`80df05f8`)、[`DEV-TASK-058-sem-v1-runtime-capability-verification-2026-12-13.md`](../reports/DEV-TASK-058-sem-v1-runtime-capability-verification-2026-12-13.md) (`88e0709b`)
- **WS-2 历史版本逐版演进核对**：
  - V0.1 (`c0d30982`) → V0.2 (`f26e616c`) → V0.3 (`dafd9d1b`) → V0.4 (`6ac601ca`) → V0.5 (`8ba9ff25`)，均完整保留、未覆盖历史。
- **信息边界披露**：本次审查未直接读取 `Idevance/sem` 或 `Idevance/ai-pm` 源码仓库，所有运行时源码事实均引自已归档的 DEV-REVIEW-027 与 DEV-TASK-058 核查报告的精确 commit/blob 证据，不作超越该证据的运行时主张。

### A.3 审查结论

**`CHANGES_REQUIRED`**

WS-2 V0.5 在保留 `sem_released_at` 现义、坚持 Phase A / Phase B 分期与 EA-2 硬前置、保持 D-05 延后和 R-2 未授权、拒绝将 HTTP 202 / `Ok` / NotFound / transport ACK 视为释放完成等方面方向正确。但 **V0.5 §13 并未真正消除 WS2-R4 的核心逻辑漏洞**：§12.2 与 §13.3 依然允许**已经实际启动（`StartedAndIncluded`）的派发**作为 Phase A F5 (`execution.unbound_release_applied`) 的合法终态，仅靠文字声明“不得把它解释成进程已空”并不能修复 F4/F5 互斥边界破坏这一 **P1 级设计缺陷**。此外，双层序列分区与 ACK 闭环、R-13 数据库恢复回滚防护、sealed execution stream 恢复路径、投影模型字段与多 `release_id` 冲突规则均存在 **P2 级缺失**。

### A.4 P0–P3 Findings

#### `[WS2-F1]` **P1** — §12.2 与 §13 允许 `StartedAndIncluded`（“已实际启动”）进入 Phase A F5 (`unbound_release_applied`)，破坏 OR-03 bound/unbound 互斥边界，导致安全绕过或资格死锁

- **位置**：WS-2 V0.5 §12.2(2)（L204–207）、§12.2(6)（L211）、§13.1（L231）、§13.2(2)（L245）、§13.3（L253）。
- **具体问题**：
  1. §12.2(2) 规定每条已准入派发记录在 **F5 终端成功事件产生前** 可进入三种终态之一，其中第一种是 `StartedAndIncluded`：“执行已启动，且其生命周期已纳入本次 exact release 的处置与终端证明”。§13.1 再次确认其含义是“该 dispatch admission **已经实际启动**”，而 §13.3 直接要求：“**Phase A F5 场景即使含有 `StartedAndIncluded`，也必须断言无 Runner process-empty evidence 被创建或推断**。”
  2. 这与 OR-03（DEV-DECISION-PACKAGE-007 §2）、Response Pack §3.3、SEM 协议草案 §13.10 以及 WS-2 自身 §4（L45）对 F5 的根本定义直接冲突：`execution.unbound_release_applied` 的唯一合法语义是**该执行从未绑定/从未启动到 Runner，且 dispatch fence 保证后续不会有任何启动生效**（Response Pack §3.3: *"An unbound release has no Runner process identity to query ... proving that the dispatch/binding fence was applied and no launch can subsequently become valid"*）。一旦某条 admission 已经“实际启动”，该执行就**不再是 unbound**。
- **攻击/故障场景（反例）**：
  - T1：AI-PM 针对 `execution_id = E1` 发起 unbound release `R1`。
  - T2：在 dispatch fence `Open → Closed` 的线性化点之前，并发派发记录 `A1` 已实际启动（已分配/触发执行），因此记录为 `StartedAndIncluded`。
  - T3：按 V0.5 §12.2(2) 和 §13.3，SEM 在存在 `StartedAndIncluded` 时仍然发出 `execution.unbound_release_applied` (F5)，且不含 `binding_epoch`、`runner_id` 或任何 process-empty 证据；AI-PM 校验通过后写入 `outcome = release_completed` (`variant = unbound`)，**满足 V1.3.1 §4.1 gate 2**。
  - **两种后果均不可接受**：
    - **后果 A（若下游按 unbound 语义豁免不存在的 Runner gate 3，直接升级为 P0）**：已实际启动的活跃执行在无任何 process/containment-empty 证明的情况下放行清理资格，导致活跃执行的工作区被未授权删除或破坏。
    - **后果 B（按 §13.2(4) 维持 gate 3 独立）**：由于 F5 刻意剥离了 `runner_id` 和 `binding_epoch`，AI-PM 与 Runner 无法把 gate 3 的 containment-empty 证据与本次 exact release (`release_id` + `binding_epoch`) 精确关联，导致已启动执行被错归入 F5 而违背 OR-03 bound 必须走 F4 的强制契约，进入不可解的悬空/死锁态。
- **影响等级**：**P1**（核心安全保证——OR-03 F4/F5 互斥与“已启动执行必须携带 bound `binding_epoch` + 正向 process-empty 证明”——无法成立；若下游对 unbound 跳过 gate 3 则直接演变为 P0）。
- **建议修订**：
  - 从 **F5 (`execution.unbound_release_applied`) 的允许前置终态集合中彻底移除 `StartedAndIncluded`**。
  - 明确规定：
    1. 仅当在 dispatch fence 关闭线性化点，所有已知 dispatch admission record 均进入 **`CancelledBeforeStart`** 或 **`RejectedBeforeStart`**（或零 admission），且全派发入口在同一权威序列化域封闭后，才可产生 F5 (`execution.unbound_release_applied`)。
    2. 一旦发现**任何一条** admission 已实际启动（`Started` / `DispatchWon`）或无法证明未启动：
       - **禁止**产生 `execution.unbound_release_applied` (F5)；
       - 若派发权威可提供精确的绑定事实（`binding_epoch` + `runner_id`），则 unbound release 请求必须以类似现行 `execution_api.rs` `409 dispatch_wins` / `stale_rejected` (F6) 拒绝，转由调用方以精确 `binding_epoch` 发起 **bound release（F4 路径，须携带认证 SEM terminal success + Runner 正向 process/containment-empty 证明）**；
       - 若已启动但无法确定绑定/释放归属或存在未覆盖旁路，则产出 **`release_uncertain` (F3)**，资源保持 `Held / NotEligible` 并进入只读 reconciliation。
    3. 若需要保留 `StartedAndIncluded` 枚举名，它仅能作为**拒绝 F5 / 触发转入 bound F4 或 `release_uncertain` 的诊断/交接终态**，绝不可作为 F5 成功前提。
- **可验证验收条件**：
  - 负向测试：并发派发在 fence 关闭前已启动（记录 `Started` / `StartedAndIncluded`）→ 断言 SEM **绝不**发射 `execution.unbound_release_applied`，AI-PM **绝不**写入 F5 `release_completed` 投影；返回明确的 `dispatch_wins`/转 bound F4 指示或 `release_uncertain` (F3)，资源保持 `Held / NotEligible`。
  - 正向测试：所有 admission record 均为 `CancelledBeforeStart` 或 `RejectedBeforeStart` 且无未覆盖入口 → 允许发射 F5，且不产生任何 Runner 身份或 process-empty 字段。

---

#### `[WS2-F2]` **P2** — 双层序列的 `producer_stream_id` 分区范围与 V0.3 §6.1 FU-5 未对齐，存在跨 Execution 队头阻塞与未知缺口语义冲突

- **位置**：WS-2 V0.5 §5（L65, L71）、§9.3 B（L159, L161）、§12.1(2)（L195）。
- **具体问题**：V0.3 §6.1（Owner 已确认，FU-5）规定 transition-relevant 事件流必须按小作用域分区（cleanup attempt/journal 或 exact resource tuple）以避免单个资源缺口阻塞无关资源，并规定“未知类型缺口在重放解析前按 transition-relevant 处理，仅阻塞该流自身范围”。而 WS-2 V0.5 §9.3 B（L159）把 `producer_stream_id` 定义为 **authenticated producer incarnation** 作用域（若一个 SEM 实例仅一条流，则承载全部 execution 的事件），未说明 SEM 的 `producer_stream_id` 是按 `(SEM incarnation, execution_id)` 分区还是按全局 SEM incarnation 复用。
- **攻击/故障场景（反例）**：
  - 假设 SEM 实例共用单一 `producer_stream_id = S_sem` 发送全部 execution 的 release 事件。
  - `execution_id = E1` 的事件在 `prod_seq = 50` 丢失；随后 `E2` 的 `unbound_release_applied` 以 `exec_seq = 2, prod_seq = 51` 到达。
  - 按 §9.3 B L161（"producer stream gap 未解决时，不得越过该 Inbox stream 的缺口 ACK"）及 V0.3 §6.1（未知类型缺口 `prod_seq = 50` 解析前按 transition-relevant 处理）：AI-PM 无法知道丢失的 `prod_seq = 50` 是否正是 `E2` 的某个释放冲突/失败事件，从而要么让 `E1` 的缺口永久阻塞 `E2` 的 ACK 与投影（全局队头阻塞），要么若允许 `E2` 越过 `prod_seq = 50` 投影就违反了“未知缺口按 transition-relevant 处理”的 V0.3 规则。
- **影响等级**：**P2**（核心排序/恢复语义未与已确认 V0.3 §6.1 对齐）。
- **建议修订**：在 §5 / §9.3 B 明确规定 SEM release 事件的 `producer_stream_id` 分区边界（推荐：scoped per `(authenticated SEM producer incarnation, execution_id)`，使单个 execution 的 producer stream gap 仅阻塞该 execution 自身，天然满足 V0.3 §6.1/§6.3 有界阻塞规则；若多 execution 复用同一 `producer_stream_id`，则必须显式声明未知缺口将阻塞同流内所有下游 execution 的投影与连续 ACK，直至重放解析完毕）。
- **可验证验收条件**：两个独立 `execution_id`（`E1`, `E2`）并发释放；人为注入 `E1` 流内序列缺口 → 断言 `E1` 保持 Held 且不越过缺口确认，同时 `E2` 按声明的分区语义确定性通过或按显式规则阻塞（无未定义行为）。

---

#### `[WS2-F3]` **P2** — 双层独立序列引入后，ACK 契约（Inbox 接收持久化 ACK vs 连续水位 ACK、`409 EVENT_SEQUENCE_GAP` 归属层）未闭环

- **位置**：WS-2 V0.5 §6 投递行（L88）、§9.3 B–C（L161, L169）、§12.1(4)（L197）。
- **具体问题**：§6 L88 沿用 SEM 协议草案的单层序列模型（`contiguous_through_sequence` + `409 EVENT_SEQUENCE_GAP`），而 V0.3/V0.4 已将序列拆分为完全独立的两层（`producer_stream_id`/`producer_sequence` 与 `execution_event_sequence`），但规范未区分：
  1. **事件级 Durable Inbox 接收确认**（已持久化缓冲待对账）与 **连续状态推进确认**（无缺口到达该水位）；
  2. `contiguous_through_sequence` 与 `409 EVENT_SEQUENCE_GAP` 分别报告哪一层序列的缺口。
- **攻击/故障场景（反例）**：
  - 乱序事件到达：`E1` 的事件 1 (`prod_seq=1, exec_seq=1`) 已达；事件 2 (`exec_seq=2`) 因 SEM 内部写入/重发逻辑暂未发出；事件 3 (`prod_seq=2, exec_seq=3`, 终端事件) 到达。
  - 此时 `producer_sequence` (1→2) **连续无缺口**，但 `execution_event_sequence` (1→3) **存在缺口 `2`**。
  - 若 AI-PM 持久化事件 3 后返回普通应用层 ACK（只看 `prod_seq=2` 连续），SEM 可能停止补发并认为释放已投递成功；若 AI-PM 返回 `409` 且不说明已持久化缓冲事件 3，SEM 反复重传事件 3 却不知应重放 `exec_seq=2`。
- **影响等级**：**P2**（双层序列投递/重放闭环缺失）。
- **建议修订**：在 §6 与 §9.3 B/C 明确两层独立的逻辑反馈契约（不选定 HTTP wire 形态）：
  - 区分 **(a) Durable-Inbox Buffered ACK**（仅证明该 `event_id` 已安全落盘、不会丢失，但存在未解决缺口、尚未触发完成投影）与 **(b) Contiguous-Applied ACK**；
  - 反馈契约必须分别携带 `producer_stream` 连续高水位与 `execution_event_sequence` 连续高水位（及显式缺口范围），使 SEM 能精确触发对应层的重放；
  - 未收到可信起始 watermark 注册（§12.1(4)）时，亦只能返回“已缓冲待注册/待对账”，绝不返回连续完成 ACK。
- **可验证验收条件**：
  - 场景 1：`prod_seq` 连续但 `exec_seq` 缺口 → Inbox 持久化该事件、不生成完成投影、反馈明确指示 `exec_seq` 缺失区间，补齐前序事件后方生成投影。
  - 场景 2：`exec_seq` 连续但 `prod_seq` 缺口 → Inbox 持久化该事件、不越过 `prod_seq` 缺口确认完成，补齐或重放解析缺口事件类型后方推进。

---

#### `[WS2-F4]` **P2** — 全文完全遗漏数据库备份恢复/回滚（V1.3.1 §Y.6 R-13）对 SEM 与 AI-PM 两侧单调性的防护规则

- **位置**：WS-2 V0.5 全文（§4, §5, §9.1, §9.3, §12 均未提及数据库恢复回滚 / R-13）。
- **具体问题**：V1.3.1 §Y 第 6 项（R-13）与 V0.3 §10 已将数据库灾难恢复单调性列为显式门禁，但 WS-2 V0.5 仅考虑了“进程重启”（§4 L49, §5 L71, §9.3 B L162, §12.1(6)），完全未覆盖 **SEM 数据库回滚** 或 **AI-PM 数据库回滚** 场景。
- **攻击/故障场景（反例）**：
  - **反例 A（SEM DB PITR 回滚）**：T1 时 SEM 对 `E1` 关闭 dispatch fence `F1` 并发出 F5（AI-PM 已持久化 F5）；T2 时 SEM 从 T0（fence 关闭前）备份恢复。SEM DB 中 `E1` 的 fence 回到 `Open`，且 `execution_event_sequence` 与起始 watermark 注册记录回退。SEM 恢复后可能重新派发 `E1` 到 Runner 启动执行（而 AI-PM 仍持有有效 F5），或用相同 `execution_event_sequence` 产生不同 digest 的新事件。
  - **反例 B（AI-PM DB 回滚）**：AI-PM 在 T1 持久化了 `release_failed` / `release_uncertain` / digest conflict 审计或 stream 注册高水位，随后 DB 回滚至 T0。若无单调连续性校验，重放旧事件时先前检测到的冲突、sealed stream 边界或失败终态被静默抹去。
- **影响等级**：**P2**（重要恢复路径与安全单调性缺失，违背 V1.3.1 §Y.6 R-13）。
- **建议修订**：新增 R-13 灾难恢复与回滚单调性章节/条款：
  1. SEM 的 `release_log`、dispatch fence 终态、admission disposition、stream registration 与 execution event sequence 属于逻辑 append-only / non-regressible 记录；SEM 若从备份恢复且无法证明相对 AI-PM 已确认水位/fence 状态的单调连续性，**必须禁止对未对账 execution 重新开放派发**，并将受影响流封存进入只读对账。
  2. AI-PM 的 Inbox、stream registration、conflict audit 与释放完成投影同属 non-regressible 记录；AI-PM 若发生回滚且无法证明单调连续性，受影响资源强制进入 `Held / NeedsReconciliation`，在与 SEM 权威状态只读对账完成前不得采信任何释放完成投影。
- **可验证验收条件**：
  - 模拟 SEM DB 回滚到 fence 关闭前状态：断言恢复后对已存在/未证明单调性的 `execution_id` 拒绝新派发，且 AI-PM 拒绝接受序列回退或同序列异 digest 的重放事件。
  - 模拟 AI-PM DB 回滚到收到 `release_failed`/conflict 前状态：断言恢复对账检测到水位/历史回退后，资源进入 `Held / NeedsHuman`，不因重放而被静默归一化为成功。

---

#### `[WS2-F5]` **P2** — Sealed Execution Stream 缺少独立流身份字段与合法恢复/退出路径

- **位置**：WS-2 V0.5 §5（L64, L71）、§9.3 B（L162）、§12.1(6)（L199）。
- **具体问题**：
  1. §9.3 B（L162）与 §12.1(6)（L199）要求：SEM 重启后若无法证明 `execution_event_sequence` 连续性，必须“显式 seal 旧 stream 并以新的 stream identity 建立后续流，且该 execution 的 release-completion 仍不得由新 stream 的局部连续性证明”。
  2. 但在 §5 逻辑投影模型中，SEM execution stream 只有 `execution_id` + `execution_event_sequence`，**没有独立的 `execution_stream_id`（或 `execution_stream_incarnation`）字段**——新旧 execution stream 缺乏可区分的逻辑身份载体（若借用 `producer_stream_id` 则与“双层序列独立”矛盾）。
  3. 更重要的是，旧 execution stream 一旦被 seal，规范只写了“新 stream 的局部连续性不得证明 release-completion”，却**未定义该 execution 如何通过只读 reconciliation 退出 Held 状态**（是强制升级为 `NeedsHuman`，还是通过新 `release_id` + 完整对账证据建立新权威事实？）。
- **影响等级**：**P2**（恢复路径不完整，可能导致永久卡死并诱发运维旁路）。
- **建议修订**：
  - 在 §5 与 §12.1 为 SEM execution stream 显式引入独立流 incarnation 标识（如 `execution_stream_incarnation` / `execution_stream_id`，独立于 `producer_stream_id`），用于承载 seal 边界与新旧流区分。
  - 明确 sealed execution stream 的退出路径（对齐 V1.3.1 §U）：旧流封存后，该次释放记录为 `release_uncertain` (F3)，资源进入 `Held / NeedsReconciliation`；只能经只读 reconciliation 核查 SEM 持久化 fence/绑定状态与（如已绑定）Runner 本地状态，产出 `NeedsHuman` 或按新 `release_id` 发起完整重验证，绝不可通过拼接新流局部连续性跳过缺口。
- **可验证验收条件**：SEM 重启丢失未持久化 sequence 状态 → 旧 execution stream 携带明确 stream identity 被封存、新流建立；断言新流发送的终端事件不会自动满足 F5/F4，资源进入 `Held / NeedsReconciliation` 并按明确对账路径转 `NeedsHuman` 或新 `release_id` 完整流程。

---

#### `[WS2-F6]` **P2** — §5 AI-PM 证据投影模型存在字段缺失、`variant` 单边来源隐患、以及多 `release_id` 与终态不可逆规则缺失

- **位置**：WS-2 V0.5 §5（L57–74）、§9.3 A(4)（L150）、§12.3（L215）。
- **具体问题**：
  1. **关键字段缺失**：§9.3 A(4) 与 §12.3 强制要求复合 `dispatch_fence_id` + `fence_generation/epoch` 及持久化 fence 提交证据引用；§9.1(L126) 要求校验 authenticated `producer_id`/`producer_key_version`；Response Pack §3.2(4)/§3.4 要求 bound 路径携带 `runner_id, computer_id, boot_id, supervisor_instance_id, containment_identity`。但 §5 投影表全部遗漏上述字段。
  2. **`variant` 来源写错（校验盲区）**：§5 L61 写 `variant | 来源: 请求记录 | bound / unbound`。若仅取自 AI-PM 请求记录而非要求 **SEM 事件显式判别器（event type / `binding_state`）与 AI-PM 请求记录的 `expected_binding` 双边精确匹配**，当故障/错误 SEM 对 unbound 请求回发 bound 事件（或反之）时可能被静默归类。
  3. **多 `release_id` 关系与终态不可逆规则未定义**：同一 `execution_id` 历史上可能经历多次释放请求（如 `R1` 得 `stale_rejected` 或 `release_uncertain`，随后 `R2` 发起 bound release），或收到与既有终态冲突的迟到/恶意事件。§5 未定义投影的唯一键作用域（per `release_id`）、未声明“已进入终态（`release_completed`/`release_failed`）的同一 `release_id` 不可被覆盖，收到冲突终态必须判 conflict 并留审计”（Response Pack §3.5 明确要求终态失败绝不可被归一化为成功），也未定义当同一 `execution_id` 存在多个 `release_id` 记录时资格门如何精确选择有效释放操作。
- **影响等级**：**P2**（投影模型语义与冲突保护不完整）。
- **建议修订**：
  - 补全 §5 逻辑字段：`producer_id` + `producer_key_version` + `relay_attestation_ref`（经中继时）、复合 fence identity（`dispatch_fence_id` + `fence_generation/epoch`）与 `fence_commit_evidence_ref`、bound 时的 `runner_identity` 元组（`runner_id, computer_id, boot_id, supervisor_instance_id`）及 `containment_identity`、关联的 AI-PM `task_run_id`/`attempt_id`。
  - 将 `variant` 改为“SEM 事件显式判别器与 AI-PM 请求 `expected_binding` 双边匹配；不匹配则拒绝并记录安全审计”。
  - 明确唯一键与不可逆规则：每条投影按精确 `(execution_id, release_id)` 不可变登记；同一 `release_id` 一旦进入终态（F4/F5/F6），后续矛盾终态为 conflict（不覆盖，转 `NeedsHuman`/审计）；资格门仅接受与当前权威有效释放请求精确匹配且无未解决冲突的 F4/F5 终态成功投影。
- **可验证验收条件**：
  - 测试 unbound 请求收到 bound 事件（或反向）→ 拒绝入投影并写冲突审计。
  - 测试同一 `release_id` 先得 `release_failed` (F6) 后重放/到达 `release_completed` → 拒绝归一化，标记 conflict + `NeedsHuman`。
  - 测试同一 `execution_id` 存在旧 `R1=stale_rejected` 与新 `R2=released(F4, exact binding_epoch)` → 资格门仅依据精确匹配的当前有效 `R2` 判定，保留 `R1` 历史不可变。

---

#### `[WS2-F7]` **P2** — 纯零启动 Unbound 场景下 Phase A F5 与 V1.3.1 §4.1 Gate 3（Runner Process-Empty）的接口契约未厘清

- **位置**：WS-2 V0.5 §9.1（L116, L124–129）、§13.2(4)（L247）。
- **具体问题**：§9(1) 定义 Phase A 为端到端链路“SEM 产生精确终端事件 → 认证投递 → AI-PM durable Inbox → 业务证据投影 → **资格门消费**”；但 §13.2(4) 一刀切地写“V1.3.1 §4.1 gate 3 的 Runner process/containment-empty 要求是独立资格门，不得由 Phase A 的 F5 替代”，却没有界定：当一个执行**真正从未绑定任何 Runner、从未启动任何进程**（零启动 unbound）时，若宿主机上存在预物化资源需要清理，V1.3.1 §4.1 gate 3 是仍须由物化宿主 Runner 报告本地无进程/写门已关，还是对从未绑定执行豁免该执行的 SEM-Runner containment 查询。
- **影响等级**：**P2**（跨 gate 2 / gate 3 接口模糊，导致 WS-1 资格门与 Phase A 验收边界无法精确判定）。
- **建议修订**：在移出 `StartedAndIncluded`（WS2-F1）后，明确写清接口分界：
  - Phase A 的 F5 仅满足 **V1.3.1 §4.1 gate 2**（证明 SEM 侧未向任何 Runner 启动该执行，且已在线性化点封闭未来派发）。
  - 对于已在某 Runner 上物化的物理资源，**V1.3.1 §4.1 gate 3 与 §J.2/§J.3** 仍然独立生效（物化宿主 Runner 必须证明该资源本地无任何活跃 writer/进程且写准入已关）；F5 绝不代替宿主本地的资源级 gate 3/§J.3 检查。
  - Phase A 端到端验收的“资格门消费”范围应明确限定为 **gate 2 消费与判定验收**，不声称绕过或完成了 gate 3。
- **可验证验收条件**：Phase A 测试明确断言：F5 仅使 gate 2 = Satisfied；在缺少宿主机本地 gate 3 / §J.3 / gate 6 证据时，整资源综合资格仍为 `Held / NotEligible`。

---

#### `[WS2-F8]` **P3** — 源码与上位规范交叉引用失准及缺失精确 Blob SHA

- **位置**：§3（L38–39）、§4（L47）、§7（L98）、§8（L109）。
- **具体问题**：
  1. §3 L39 将 SEM **入站**校验 AI-PM 请求的中间件 `verify_signature`（`execution_api.rs@07022357` L62）错引为 SEM **出站**事件认证机制（且与 §11 L184“尚未选择签名/relay attestation 算法”矛盾）。
  2. §3 L38 将 Windows Job Object / Linux cgroup `populated=0`+空 `cgroup.procs` 的具体定义归到 `V1.3.1 §X`，但 `V1.3.1 §X` 全文未出现 `Job Object` 或 `populated=0`，准确出处应为 `DEV-DECISION-PACKAGE-007 §2 OR-04` 与 `Response Pack §3.2`。
  3. §4 L47 写“认证、digest、序列、先提交后 ACK 规则同 §3 之 3–5”，但 §3(5)（L41）是 bound 专属的“stop 栏 / termination 阶段事件序列无未解决缺口”，不适用于 unbound F5。
  4. §8 L109 仍引用 `§5 第 1 条` 指代 `sem_released_at` 保持现义，但 V0.3 新增双层序列条目后它已变为 `§5 第 2 条`（L72）。
  5. §7 L98 引用 `idevance-sem-protocol/src/lib.rs@…` 使用省略号占位符，未给出精确 blob SHA。
- **影响等级**：**P3**。
- **建议修订**：逐项更正上述五处引用，补填精确 blob SHA 或注明待取证。
- **可验证验收条件**：所有引用经逐行对照 `origin/main` 与 pinned 源码 commit 零误差。

#### `[WS2-F9]` **P3** — §9.3 A(4) 与 §12.3 对 fence generation/epoch 是否“可选”存在正文内部自相矛盾

- **位置**：§9.3 A(4)（L150）vs §12.3（L215）。
- **具体问题**：L150 仍保留“fence generation/epoch（**若派发权威需要区分 fence incarnation**）”，而 L215 明确规定“**不得以‘若需要’作为可选安全条件**”。
- **影响等级**：**P3**。
- **建议修订**：修订 L150 与 L215 对齐，或在 L150 显式标注“该括注已被 §12.3 取代，不可作为可选条件”。
- **可验证验收条件**：全文检索不存在与 §12.3 冲突的“若需要”条件式弱化表述。

#### `[WS2-F10]` **P3** — §11 与 §12.4 残留将 V0.3 / V0.4 标为当前待审/待确认目标的过期措辞

- **位置**：§11（L183, L185）、§12.4（L222）。
- **具体问题**：在 V0.5 正文中，§11 仍要求独立审查者审查 V0.3 精确 blob、Owner 确认 V0.3；§12.4 仍要求独立复核并确认 V0.4，均未标明为“历史版本保留段”，易与当前审查对象 V0.5 混淆。
- **影响等级**：**P3**。
- **建议修订**：为历史演进段落加注“历史修订记录（由当前版本顶层与末节取代）”，并在单一汇总未决门章节声明当前版本精确状态。
- **可验证验收条件**：文档仅在明确标注的历史记录中提及旧版待确认状态，当前审查/确认标的唯一明确。

#### `[WS2-F11]` **P3** — §9.2 责任边界未显式界定 OR-03 投影设计与 OR-05 SEM Opaque Relay / Relay Attestation 的后续规格分界

- **位置**：§9.2（L131–136）。
- **具体问题**：DEV-TASK-058 的完整范围包含“SEM opaque cleanup relay + OR-03 release-completion evidence”，而本设计聚焦于 OR-03 释放完成证据投影。§9.2 未显式标注“SEM 中继 OR-05 清理消息及 V0.3 §5.2 relay attestation 机制属于 WS-2 另一独立规格/冻结门，不在本 OR-03 设计内”，易被误读为本设计覆盖了全部 WS-2 逻辑契约。
- **影响等级**：**P3**。
- **建议修订**：在 §1 与 §9.2 补充一行范围边界说明，指向 V0.3 §5.2 / §10 的 SEM relay attestation 门禁。
- **可验证验收条件**：§1/§9.2 清晰区隔 OR-03 释放完成投影设计边界与 OR-05 opaque relay 规格边界。

### A.5 §13 专项验证（WS2-R4 是否真正消除）

- **专项结论**：**未消除（FAIL）**。
- **详细核查**：
  1. §13.1（L231–240）确实用禁止清单写明了 `StartedAndIncluded` 不等于进程退出、Job Object 为零、cgroup `populated=0` 或 F4 满足。
  2. §13.2(1)–(5) 也重申了 F5 不借用/推断 Runner 进程证据、Phase B 仍独立要求 F4。
  3. **但是，核心逻辑漏洞依然原封不动留在 §12.2(2)（L205）与 §13.3（L253）**：规范仍然允许一个**已经实际启动（`StartedAndIncluded`）的派发**作为 Phase A F5 (`execution.unbound_release_applied`) 的前置终态，从而允许 SEM 对一个已经启动的执行发射“从未绑定释放已应用”的终端成功事件。
  4. 增加免责声明（“别把 `StartedAndIncluded` 当成进程已空”）并没有解决**为什么一个已启动的执行还能产出 `unbound_release_applied`**这一本质矛盾。这正是典型的“增加了文字约束但留下了逻辑漏洞”——彻底消除 WS2-R4 的唯一方式是将 `StartedAndIncluded` 从 F5 成功前提中移除，强制其转入 bound F4（`dispatch_wins`）或 `release_uncertain` (F3)。

### A.6 关键反例及验收场景汇总（WS-2）

| 编号 | 对抗反例 | 当前 V0.5 表现 | 期望安全行为与可测验收条件 |
|---|---|---|---|
| C-WS2-1 | 并发派发在 fence 关闭前微秒级启动（`StartedAndIncluded`），同时 unbound release 到来 | **失败（WS2-F1 P1）**：允许发 F5 (`unbound_release_applied`)，违背 OR-03 unbound 语义，威胁活跃执行安全 | 禁止发 F5；有绑定则 409 `dispatch_wins` 转 bound F4，无确切绑定则发 F3 `release_uncertain`，资源 Held |
| C-WS2-2 | 单 SEM incarnation 共享 `producer_stream_id`，`E1` 丢包造成 `prod_seq` 缺口时 `E2` 终端事件到达 | **未定义（WS2-F2 P2）**：队头阻塞或违背 V0.3 未知缺口规则 | 按 `(SEM incarnation, execution_id)` 分区 stream，或显式声明并测试跨流阻塞边界 |
| C-WS2-3 | `prod_seq` 连续（1→2）但 `exec_seq` 跳号（1→3，缺 2）到达终端事件 | **未闭环（WS2-F3 P2）**：ACK 与 409 归属层不清 | Inbox 缓冲持久化返回 Buffered-ACK + 双层水位/缺口提示；补齐 `exec_seq=2` 前不生成投影 |
| C-WS2-4 | SEM DB 从 fence 关闭前 PITR 备份恢复，尝试重派已释放 `E1` | **遗漏（WS2-F4 P2）**：全文无 R-13 防护 | 恢复后无法证明单调连续性 → 禁止对未对账 execution 开放派发，封存流并只读对账 |
| C-WS2-5 | SEM 重启丢失 `exec_seq` 连续性，seal 旧流并建新流发出终端事件 | **不完整（WS2-F5 P2）**：缺 `execution_stream_id` 字段与退出路径 | 独立流身份区分封存边界；新流不能自动满足 F5/F4；资源转 `Held / NeedsReconciliation` 按对账规则退出 |
| C-WS2-6 | AI-PM 发出 unbound 请求却收到 SEM 错发的 bound 事件；或同一 `release_id` 先 `release_failed` 后收 `release_completed` | **缺口（WS2-F6 P2）**：`variant` 仅注来源请求记录、无终态不可逆规则 | 双边判别器校验拒绝写入并审计；终态不可逆，冲突终态标 conflict + `NeedsHuman` |
| C-WS2-7 | 纯零启动 unbound（全为 `CancelledBeforeStart`/`RejectedBeforeStart`）且宿主机已有预物化目录，缺本地 gate 3 证据 | **模糊（WS2-F7 P2）**：Phase A 端到端“资格门消费”未界定与 gate 3 关系 | F5 仅满足 gate 2；缺宿主本地 gate 3/§J.3/gate 6 时整资源仍 Held |

### A.7 与 Owner Decisions（OR-01…OR-09 / DEV-DECISION-PACKAGE-007）的一致性

| 检查项 | 状态 | 说明 |
|---|---|---|
| OR-03 语义（`sem_released_at` 保持现义、独立投影、拒绝 202/Ok/NotFound/ACK） | **部分违背（WS2-F1）** | `sem_released_at` 与拒绝弱门完全一致；但允许 `StartedAndIncluded` 进入 F5 违背 OR-03 / Response Pack §3.3 的 bound/unbound 分支语义 |
| OR-02 / OR-06 / OR-07（epoch 独立、Inbox 先提交后 ACK、幂等/冲突、序列缺口） | **部分缺口（WS2-F2/F3/F6）** | 总体遵守，但双层序列分区/ACK 闭环与终态不可逆冲突规则待补齐 |
| DEV-DECISION-PACKAGE-007 §8.1 五项处置（Phase A/B、`dispatch_fence_id`、Draft 非规范性、D-05 延后、Callback/Inbox 仅逻辑设计） | **一致** | 五项边界均如实遵守，未越界选定 API/Schema/wire/实现 |
| V1.3.1 §Y.6 R-13（数据库容灾回滚） | **遗漏（WS2-F4）** | 未纳入 SEM/AI-PM DB 回滚单调性约束 |
| EA-2 运行时前置（SEM 2.0 绑定通道）与 R-2 禁止探针 | **一致** | 明确保留 Phase B 对 SEM 2.0 硬依赖，未暗示实现或执行探针 |

---

## B. WS-5 V0.4 Independent Review

### B.1 精确 Blob 验证结果

| 字段 | 预期值 | `origin/main` 实测值 | 结果 |
|---|---|---|---|
| Repository | `Idevance/dev-ai-om` | `git@github.com:Idevance/dev-ai-om.git` | 一致 |
| Branch / Commit | `main` | 审查基线 `806b04f01d3fb10c8ad459ec6e77b401f10933a1`；归档复核 `a1022bbc358cbacc6dfa4315dced87df17f4a41f` | 一致 |
| Path | `docs/dev/plans/DEV-PLAN-007-WS5-git-preservation-capability-specification-v0.4.md` | 同左 | 一致 |
| Blob SHA | `82cff0e241c2ad1ac27c97c9781926ea17921abb` | `82cff0e241c2ad1ac27c97c9781926ea17921abb` | **EXACT MATCH** |

### B.2 审查范围和读取材料

除 A.2 已列出的治理/认知三域、决策包 006/007、V1.3.1、V0.3 与 DEV-REVIEW-023/026/027 外，针对 WS-5 额外读取了 `origin/main@806b04f0` 上的：

- [`DEV-TASK-061`](../tasks/DEV-TASK-061-ws5-content-inventory-git-preservation.md) (`8177f853`)、[`DEV-TASK-061-r1-git-preservation-evidence-investigation-2026-12-13.md`](../reports/DEV-TASK-061-r1-git-preservation-evidence-investigation-2026-12-13.md) (`6430a281`)
- **WS-5 历史版本逐版演进核对**：
  - V0.1 (`99c5ff8f`) → V0.2 (`bf9b7071`) → V0.3 (`2c352b75`) → V0.4 (`82cff0e2`)，均完整保留、未覆盖历史。
- **信息边界披露**：未直接读取 `ai-pm` 源码或执行任何主机/文件系统探针；源码零覆盖事实沿用 DEV-TASK-061 调查报告（`ai-pm master@3414acda`, `workspace.rs@c978a05a`）。

### B.3 审查结论

**`CHANGES_REQUIRED`**

WS-5 V0.4 在 V0.2 恢复 V1.3.1 §S.1–S.7 原项编号、引入 §4.6 mutation-exclusion 前置、V0.3 统一三值 fail-closed 语义、V0.4 展开 WIN-R16-01…09 / LNX-R16-01…08 子能力矩阵与 `owner_generation` 绑定方面有实质进步，且诚实声明零实现、未授权 R-2 探针、未暗示平台能力已验证。但对抗性审查暴露出 **2 个 P1 安全/数据丢失缺陷**（容器根 `NotApplicable` 误覆盖 S1/S2 漏盘未登记嵌套仓库与非 Git 用户文件；linked-worktree per-worktree `HEAD` reflog 销毁、common dir 位于删除边界内共享与导出证明、S3 权威已推送判定与 unpushed tags/notes、S2 缺 external artifact references、S6 缺 `am`/`locked`/`*.lock` 等盲区）以及 **5 个 P2 缺陷**（含 §14 R-16 `NotApplicable` 绕过与矩阵缺项、`owner_generation` 变更缺少新不可变证据与 §J.2 访问边界重验、§7 验收场景编号 `#61`/`#65` 严重错引、§5 模板与 §14 脱节、非词法物理重叠未覆盖）。

### B.4 P0–P3 Findings

#### `[WS5-F1]` **P1** — `runner_execution_directory` 容器根允许对 S1–S7 逐项声明 `NotApplicable`，未豁免 S1 与未登记嵌套仓库检测，可导致未登记嵌套仓库与非 Git 用户文件被整容器删除

- **位置**：WS-5 V0.4 §5（L111, L120）、§13.1（L208）、§13.2 AC-1（L212）。
- **具体问题**：§5 L111 与 §13.2 AC-1 允许 `runner_execution_directory` 容器根逐项声明 `Covered / DeclaredUnsupported / Unknown / NotApplicable`（条件是“有正向证据证明容器根不是 Git repository，且其所有嵌套 Worktree 已独立登记并执行完整 S1–S7”）。但规格**没有禁止容器根将 S1（完整 descendant 内容清单/文件类型/链接/不可访问项）和 S2 的“未登记嵌套仓库检测”标记为 `NotApplicable`**。
- **攻击/故障场景（反例）**：
  - 某 `runner_execution_directory` 容器根目录自身不含 `.git`（经正向检查确认容器根不是 Git repo），且 AI-PM 登记的 1 个子 Worktree `W1` 已通过独立 S1–S7。
  - 执行期间，Harness 在容器目录内自行创建了未向 AI-PM 登记的子目录 `scratch-repo/`（内含 `git init` 的未推送工作或用户输出文件 `notes.txt`）。
  - 若实现按 L111/L212 将容器根自身的 S1–S7 全部标记为 `NotApplicable`（因为“容器根不是 Git repo”且“已知登记的嵌套 Worktree `W1` 已执行 S1–S7”），则 `scratch-repo/` 与 `notes.txt` 在没有容器级 S1/S2 完整 descendant 盘点的情况下被漏检，整容器清理将其永久销毁——直接违反 V1.3.1 §B.2（L379：“every descendant must be Runner-managed and explicitly classified as disposable... User-created, unknown, externally referenced or unclassified content blocks whole-directory deletion”）与 DEV-DECISION-PACKAGE-006 D13-4。
- **影响等级**：**P1**（核心安全/数据保留保证无法成立：容器根可通过 `NotApplicable` 绕过未登记子仓库和非 Git 用户内容的完整盘点）。
- **建议修订**：
  - 明确规定：对于 `runner_execution_directory`，**S1（完整容器 descendant 清单、对象身份、链接/特殊文件、不可访问项及未分类非 Git 内容拒绝）与 S2 中的“全树扫描发现未登记嵌套 `.git`/Worktree/submodule”永不可标记为 `NotApplicable`**，必须达到 `Covered`。
  - 只有纯 Git-repo 自身状态维度（S3/S4/S5/S6/S7，以及 S2 中依赖容器根自身作为 Git repo 的 `.gitmodules`/LFS 声明部分）允许在满足以下**三项正向联合证据**后标记 `NotApplicable`：(a) 容器根自身无 `.git` 目录/文件；(b) 完整容器 descendant 清单证明不存在任何未登记的嵌套 Git 仓库/Worktree；(c) 每个已登记嵌套 Worktree 均独立完成 S1–S7 与资格评估。
- **可验证验收条件**：容器根自身无 `.git`，但容器内存在未登记的嵌套 `git init` 目录或未分类用户文件 → 即使已登记子 Worktree 均 clean，容器清理必须拒绝（`Held / NotEligible`），断言容器根 S1/未登记嵌套仓检测不可标 `NotApplicable`。

---

#### `[WS5-F2]` **P1** — S1–S7 与 linked-worktree 拓扑存在多处静默 Git 数据丢失及共享仓库破坏盲区

- **位置**：WS-5 V0.4 §3 表格（L38–44）、§4.1–4.2（L50–69）、§7 `#59`（L144）。
- **具体问题**：
  1. **Linked-worktree per-worktree `HEAD` reflog 随 admin metadata 清理被销毁（隐性 GC 丢数据）**：现有 `ai-pm-runner` 默认以 `checkout --detach` 运行。在 linked worktree `W1` 中，即便 common object database 位于物理删除边界之外，一旦执行期间在 detached HEAD 上提交后又 `reset --hard`/切回 base commit，这些提交的唯一引用就是 `<common-git-dir>/worktrees/<w1>/logs/HEAD`（以及 per-worktree `refs/worktree/*`, `refs/bisect/*`, `refs/rewritten/*`）。清理 `W1` 并移除其 per-worktree admin metadata 会销毁该 reflog，导致提交立刻变为 unreachable 并在后续 `git gc` 中静默永久丢失。WS-5 V0.4 §4.1–4.2 未规定清理 per-worktree admin metadata 前必须先证明其 per-worktree HEAD / refs / reflogs 中不存在未导出提交。
  2. **Common Git directory 位于删除边界之内时的强制保护与导出证明缺失**：若目标 `run_worktree` 是 main worktree（`.git/` 即 common Git dir，位于其物理删除边界内）且存在其他外部 linked worktree 或 alternates 指向它，删除该目录将直接摧毁所有其他 worktree 的对象库、refs 与 admin metadata。WS-5 §4.2 仅说了“不能删除 common Git directory 或其他 Worktree 的 admin metadata”，既未规定“common dir 落入删除边界内且存在任何外部引用者时强制 `Held` 拒绝”，又在 §4.2 与 §7 `#59` 中漏掉了 V1.3.1 §Z `#59` 后半句强制要求（*"if Git objects or refs are inside the boundary, export/push and prove preservation before cleanup; record required administration-metadata tombstones"*）。
  3. **S3 缺少 `proven exported/pushed` 权威验证标准，且遗漏 unpushed tags / notes / custom refs**：本地过期的 `refs/remotes/origin/*` 缓存或推送到临时/本地路径的 remote 不能证明提交已安全导出到权威远端；且 S3 仅列 branch/HEAD lineage，未覆盖本地未推送的 annotated/lightweight tags（`refs/tags/*`）、`refs/notes/*`、`refs/replace/*` 及自定义 refs。
  4. **S2 遗漏 V1.3.1 §S.2 原文的 `external artifact references` 与 `.git/modules/` 共享边界**：V1.3.1 §S.2 原文为 `Nested repositories, submodules, LFS objects/pointers and external artifact references`，WS-5 §3 S2 仅保留了 LFS 外部存储引用，丢失了一般性 external artifact / delivery references，且未覆盖嵌套 recursive submodules 及其存放在 common dir `.git/modules/<name>` 下的共享边界。
  5. **S6 遗漏关键进行中/锁定状态**：漏掉了 `git am`（`rebase-apply`）、`sequencer`（多提交 cherry-pick/revert）、`worktree locked`（`.git/worktrees/<id>/locked` 显式保留锁）以及任何 `*.lock`（`index.lock`, `HEAD.lock` 等并发写入/崩溃残留锁）。
  6. **Linked-worktree 共享 `refs/stash` 归属冲突未处理**：Git 默认将 `refs/stash` 与 `logs/refs/stash` 存于 common Git dir 并被所有 linked worktree 共享；当共享 common dir 存在 stash 时，未规定归属不可区分即保守 `Held`，且禁止单个 worktree 清理动作修改/删除共享 `refs/stash`。
- **攻击/故障场景（反例）**：
  - 反例 1（Detached HEAD + Linked Worktree）：`W1` 共享外部 common dir；Agent 在 detached HEAD 提交 3 个 commit 后 `git reset --hard base`；`git status` 全绿、common dir 在边界外；清理 `W1` 删除 `worktrees/W1` 后 `logs/HEAD` 消失，3 个 commit 随下次 `git gc` 静默永久丢失。
  - 反例 2（Stale remote-tracking ref / 本地 tag）：Agent 修改本地 `refs/remotes/origin/main` 或推送到已删本地路径，或仅打本地 tag `v-deliverable` 而非 branch；仅查本地 branch vs `refs/remotes/*` 误判“已推送”，数据销毁。
  - 反例 3（Main worktree 含 `.git/`）：`W_main` 删除边界包含 common `.git`，另一 linked worktree `W2` 依赖它；若仅按“S1–S7 clean”删除 `W_main`，`W2` 仓库彻底损坏。
- **影响等级**：**P1**（核心 Git 内容保留与共享仓库保护保证在真实 Agent 工作流下可被静默击穿）。
- **建议修订**：
  - S2：补回 V1.3.1 §S.2 原文的 `external artifact references`（及 delivery references），明确 recursive submodules 与 `.git/modules/` 的物理归属/边界检查。
  - S3：明文定义 `proven exported/pushed` 不可仅凭本地 `refs/remotes/*` 缓存推断（须对照权威远端或已验证导出/Delivery 持久化记录，无法验证即 `Unknown ⇒ retain`）；扩展覆盖未推送的 local tags、`refs/notes/*`、`refs/replace/*`、custom refs 及 detached HEAD commits。
  - S4/S7：明确 linked worktree 共享 `refs/stash` 时禁止归属猜测与共享修改；明确**清理/移除 per-worktree admin metadata 前必须先证明该 worktree 的 per-worktree `HEAD`、`refs/worktree/*`、`logs/HEAD` 与 per-worktree reflogs 无未导出提交**；明确 **common dir 在删除边界内时**：(a) 若存在任何其他 linked worktree 或外部 alternates 引用，强制 `Held`；(b) 无外部引用时，边界内全部 Git 对象/refs/stash/reflog-only 均须先证明导出或人工处置，并记录必需的 admin-metadata tombstones。
  - S6：增补 `git am`、`sequencer`、`worktree locked` 文件及任何 `*.lock` 文件检测，命中即 `Held / NeedsHuman`。
- **可验证验收条件**：
  - 场景 A：linked worktree 在 detached HEAD 提交后 `reset --hard`（仅存于 per-worktree `logs/HEAD`）→ 即使 common dir 在边界外，必须被识别并 `Held`。
  - 场景 B：main worktree（common dir 在边界内）有外部 linked worktree 依赖 → 强制拒绝清理；无外部依赖但边界内有未导出对象 → 拒绝直至证明导出。
  - 场景 C：存在本地 unpushed tag、`.git/worktrees/<id>/locked`、`index.lock` 或无法在线/权威核验的 remote-tracking ref → 均 `Held / NotEligible`。

---

#### `[WS5-F3]` **P2** — §14.1–14.2 R-16 子项 `NotApplicable` 存在安全绕过路径、布尔逻辑矛盾及平台子项缺口

- **位置**：WS-5 V0.4 §14.1（L251–278）、§14.2（L282–291）、§14.4 AC-9（L303）。
- **具体问题**：
  1. **`NotApplicable` 绕过路径（尤其 Linux `openat2`）**：§14.1 L278 写“上述 Linux flags 是否适用及其组合必须由后续平台能力规格根据 V1.3.1 §Y 选择并论证”，§14.2 L287 允许 R-16 子项声明 `NotApplicable`，却**未划定“哪些 R-16 安全边界永不可标 `NotApplicable`”**。若某 Linux 规格以“不选用 `openat2`”为由把 `LNX-R16-01…05` 标为 `NotApplicable`，就会静默规避对跨挂载（`NO_XDEV`）、符号链接（`NO_SYMLINKS`）和 magic-link（`NO_MAGICLINKS`）的逐项正向证明要求。
  2. **§14.2 与 AC-9 布尔闭环矛盾**：L287 允许部分子项标 `NotApplicable`（例如 ReFS 不支持硬链接时的 `WIN-R16-09`），但 L291 却写“必须证明该资源实际 OS、filesystem 和 mount profile 落在**所有必需子项的 Covered 范围内**”，而 L303 AC-9 又仅把 `Unknown`/`DeclaredUnsupported` 映射为 Held，未显式规定“无正向证据或越界使用的 `NotApplicable` 按 `Unknown ⇒ Held` 处理”。
  3. **平台矩阵关键缺项与精度缺陷**：
     - **Windows 侧**：(a) `WIN-R16-02` 命名为“NTFS alternate data streams (ADS)”，未说明 **ReFS 3.x+ 同样支持 named streams/ADS**，可能导致在 ReFS 卷上误标 `NotApplicable` 漏盘 ADS；(b) `WIN-R16-01` 未提醒卷级禁用 8.3 短名生成（`NtfsDisable8dot3NameCreation=1`）**不消除历史上已存在的 8.3 短名**，不能仅凭配置标 `NotApplicable`；(c) `WIN-R16-05` 未提及 Windows 目录级 `FileCaseSensitiveInfo` 可导致同一卷混存大小写敏感/不敏感目录；(d) 缺少与 Linux 对称的 **UNC/SMB/映射网络盘/非本地卷排除** 及 **handle-relative no-follow / volume-boundary traversal rejection**（V1.3.1 §J.4 Windows 第 4 条）。
     - **Linux 侧**：(a) 缺少 `openat2` 防 `..` 逃逸的核心 flag **`RESOLVE_BENEATH` / `RESOLVE_IN_ROOT`** 追踪；(b) 缺少与 `WIN-R16-09` 对称的 **Linux filesystem inode (`st_dev`/`st_ino`) 与 hard-link (`st_nlink`) 稳定性子项**（含 btrfs subvolume `st_dev` 边界差异）；(c) `LNX-R16-06` 除 NFS/network/distributed FS 外，应显式将 **FUSE、overlayfs、9p/drvfs（WSL2）、virtiofs、CIFS** 列入默认排除清单。
- **攻击/故障场景（反例）**：
  - 反例 1：Linux 平台规格不选用 `openat2`，将 `LNX-R16-01…05` 标 `NotApplicable`，仅在 `LNX-R16-08` 宣称用 `openat(O_NOFOLLOW)`，结果 `/proc/self/fd` 类 magic-link 或嵌套 bind-mount 穿越未被逐项验证即放行。
  - 反例 2：Windows ReFS 卷因 `WIN-R16-02` 名称含“NTFS”而标 `NotApplicable`，恶意/用户数据藏于 ReFS alternate stream 被静默删除。
  - 反例 3：Windows 映射 SMB 网络盘符伪装本地路径，因矩阵无网络卷排除子项而滑过检查。
- **影响等级**：**P2**（核心平台边界追踪矩阵存在绕过缝隙与子项遗漏）。
- **建议修订**：
  - 补增子项：Windows 侧增补 `WIN-R16-10`（UNC/SMB/network/non-local volume 排除）与 `WIN-R16-11`（handle-relative no-follow 与 volume-boundary 拒绝），修正 `WIN-R16-02` 覆盖 NTFS 与 ReFS named streams/ADS，补充 `WIN-R16-01` 历史短名残存与 `WIN-R16-05` 目录级大小写敏感混存说明；Linux 侧增补 `LNX-R16-09`（`RESOLVE_BENEATH`/`RESOLVE_IN_ROOT` 或等价防 `..` 逃逸证明）与 `LNX-R16-10`（filesystem-specific inode/`st_nlink` 稳定性与 btrfs subvolume 边界），并在 `LNX-R16-06` 显式列出 FUSE/overlayfs/9p/virtiofs/CIFS 默认排除。
  - 封堵 `NotApplicable`：列明**不可 `NotApplicable` 的强制基础子项**，并规定若 Linux 不选用 `openat2`，则 `NO_XDEV`/`NO_SYMLINKS`/`NO_MAGICLINKS`/`BENEATH` 对应的安全属性**不可**标 `NotApplicable`，必须由替代原语在同子项或等价强制子项下证明 `Covered`，否则 `DeclaredUnsupported/Unknown ⇒ Held`。
  - 统一 §14.2 与 AC-9 布尔判定：每项适用子项必须为 `Covered`，或满足子项级正向不可触发规则且不削弱安全边界的 `NotApplicable`；任何 `Unknown`、`DeclaredUnsupported` 或无正向证据/越界的 `NotApplicable` 均判 `Held / NotEligible / Retain`。
- **可验证验收条件**：不选 `openat2` 而把 `LNX-R16-02…04` 标 `NotApplicable`、或 ReFS 卷把 ADS 标 `NotApplicable`、或仅凭 `NtfsDisable8dot3NameCreation=1` 把 `WIN-R16-01` 标 `NotApplicable` → 均判验证失败并映射 `Held / NotEligible`。

---

#### `[WS5-F4]` **P2** — §14.3 对 `owner_generation` 变更后的证据失效与重建契约不严密，缺少不可变新证据签发与 §J.2 访问边界重验要求

- **位置**：WS-5 V0.4 §8（L152）、§14.3(3)–(4)（L297–298）、§14.4 AC-10（L304）。
- **具体问题**：§14.3(3) 写“owner assignment generation 变化后，旧 assignment 下的证据不得被静默视为当前 assignment 的新鲜证据。必须由权威方验证该资源及其 materialization continuity，并重新确认能力适用性/证据新鲜度”，但存在两个操作漏洞：
  1. 未明确禁止对旧证据记录原地修改 `owner_generation`（“改绑续期”），而未要求**由新 assignment 下的 Runner 签发绑定新 `owner_generation` 与新 `Runner/Computer incarnation` 的全新不可变证据记录**；
  2. 当 `owner_generation` 变化伴随着执行/宿主 Runner 归属切换时，V1.3.1 §J.2 的 per-resource security boundary（Windows DACL / Linux UID 与独占访问边界）本身可能已变更或存在交接期外部写入窗口，§14.3(3) 未强制要求重新验证 §J.2 访问边界与无外部写入连续性后再产出新快照/重验结果。
- **攻击/故障场景（反例）**：资源 `R1` 在 `owner_generation = 1`（Runner-A）下产出 clean manifest `M1`。之后归属重分配至 `owner_generation = 2`（同主机新 Runner 服务身份或不同 Runner-B）。交接期间旧 Runner-A 或外部进程写入了新文件/stash。若 AI-PM 仅凭控制面元数据“确认 materialization continuity”并将 `M1` 关联为 `owner_generation = 2` 有效，就会把过时快照带入新 assignment 的清理资格评估。
- **影响等级**：**P2**（`owner_generation` 切换时的安全边界与证据不可变性存在软口子）。
- **建议修订**：在 §14.3(3)–(4) 明确：
  - 旧 `owner_generation` 下的 preservation evidence / manifest 一律**不可变且永不原地改绑**；
  - `owner_generation` 推进后，必须由新权威 assignment 对应的 Runner incarnation 在本地重新验证 (a) V1.3.1 §J.2 访问边界/DACL/UID 独占性与无外部写入连续性、(b) 本地物化与平台/filesystem/mount profile 适用性、(c) 完整新鲜 manifest/Git 拓扑盘点或受控冻结重验，并产出**绑定新 `owner_generation` 的新不可变证据记录**；无法证明则 `Unknown ⇒ Held / NotEligible / Retain`。
- **可验证验收条件**：`owner_generation` 从 `g` 增至 `g+1` 后，消费资格门拒绝任何绑定 `owner_generation = g` 的证据，且禁止不经新 assignment Runner 本地重验而产生 `owner_generation = g+1` 证据。

---

#### `[WS5-F5]` **P2** — §7 验收场景映射存在严重编号错引（`#61`、`#65` 张冠李戴）与核心场景遗漏（`#60`、真 `#61`、`#59` 后半句）

- **位置**：WS-5 V0.4 §7（L137–148）。
- **具体问题**：逐条对照一手原文 `DEV-REVIEW-023 §11`（blob `288fc2f0` L193–204）与 `V1.3.1 §Z`（blob `f96b8b4f` L920–931）：
  1. **`#61` 严重错引**：§7 L145 将 `#61` 写为“盘点期间 Git 状态或对象关系变化 → 快照失效”，但 V1.3.1 §Z `#61` 原文是 **“Dirty or held child Worktree inside an execution-directory container → whole-container cleanup refused; container classification cannot bypass child Git/retention gates”（R-4）**。“盘点期间树变化”对应的原文场景实为 **V1.3.1 §G `#27`**。
  2. **`#65` 严重错归类**：§7 L146 写 `#64–66 | Windows/Linux 路径、权限、链接与文件系统差异相关的保留输入`，但 V1.3.1 §Z `#65` 原文是 **“AI-PM database restored to pre-consume state while Runner tombstone/journal proves consume already occurred”（R-13 数据库容灾恢复）**，与路径/文件系统差异无关；真正对应平台路径/文件系统差异的只有 `#64` 和 `#66`。
  3. **核心场景遗漏**：由于 `#61` 写错，导致 **真正的 `#61`（脏/held 子 Worktree 阻塞整容器清理）** 与 **`#60`（容器与子 Worktree 并发预留/claim 互斥）** 在 §7 验收表中完全失踪；且 `#59`（L144）漏掉了 V1.3.1 §Z `#59` 后半句（边界内 Git 对象导出证明与 admin-metadata tombstones）。
- **影响等级**：**P2**（直接导致 WS-5 AC-3 验收场景映射失真，下游按此表编测试将测错编号并漏测容器/子资源核心场景）。
- **建议修订**：全面勘正 §7 表格：
  - 将“盘点期间状态/树变化”更正为映射 `V1.3.1 #27`；
  - 准确映射 `#56`、`#57`、`#58`、完整 `#59`（含边界外共享保护 + 边界内导出证明 + admin-metadata tombstones）、`#60`（容器/子 Worktree 并发互斥）、真 `#61`（脏/held 子 Worktree 阻塞整容器）、`#64`（Windows 路径别名/ADS）、`#66`（Linux NFS/网络 FS 排除），移出误引的 `#65`；
  - 补充新增场景：容器根含未登记嵌套仓/非 Git 文件（对应 WS5-F1）、per-worktree detached HEAD reflog 保护（对应 WS5-F2）、`owner_generation` 变更拒绝复用旧证据（对应 AC-10）、R-16 `NotApplicable` 非法声明拒绝（对应 AC-9）。
- **可验证验收条件**：§7 中每一条 `DEV-REVIEW-023` / `V1.3.1` 场景编号与原文逐字核对 100% 一致，无遗漏核心场景。

---

#### `[WS5-F6]` **P2** — §5 能力声明模板与 V0.4 §14 新增必填模型脱节

- **位置**：WS-5 V0.4 §5（L104–119）vs §14.2（L289）、§14.3（L295）。
- **具体问题**：V0.4 在 §14 新增了精确 OS/build/kernel、filesystem type/version、mount/storage profile、逐项 `WIN-R16-*`/`LNX-R16-*` 状态矩阵以及 `owner_generation` / Runner-Computer incarnation 适用性绑定，但 §5 的“能力声明模板”表格仍停留在 V0.2 结构（仅有笼统的 `runner_platform / git_version` 和 S1–S7 `dimensions`），完全未纳入 §14 的必填字段。按 §5 模板起草能力声明会直接丢失整个 §14 的约束。
- **影响等级**：**P2**（规格内部模板与正文约束脱节）。
- **建议修订**：更新 §5 能力声明模板表格，显式增加：`os_build / kernel_version`、`filesystem_type / version`、`mount_storage_profile`、`r16_subcapabilities`（逐项 WIN/LNX-R16 状态与证据引用表，与 S1–S7 并列且不可互相推导）、`assignment_binding`（适用性评估绑定的 `resource_id`, `resource_generation`, `owner_generation`, Runner/Computer incarnation）。
- **可验证验收条件**：§5 模板字段集合是 §13 与 §14.2–14.3 全部必填字段的超集，逐项可核。

---

#### `[WS5-F7]` **P2** — 物理删除边界与 Ancestor/Descendant 重叠未明确基于卷/对象身份及非词法指向（Symlink/Junction/Bind-Mount/Gitdir/Alternates）判定

- **位置**：WS-5 V0.4 §4.2（L66）、§4.3（L72）、§4.5（L86）。
- **具体问题**：规范提到多资源删除边界物理重叠须遵守 V0.3 §4.3 互斥规则，但未写明**如何证明物理不重叠**。在真实 OS 与 Git 拓扑中，两个在路径字符串上完全无关的资源，可能通过 bind-mount、Windows junction/volume mount point、symlink、`.git` 文件 `gitdir:` 指向、submodule `.git/modules/` 或 `.git/objects/info/alternates` 指向同一物理目录或父子子树。
- **攻击/故障场景（反例）**：资源 `A` 位于 `/srv/exec/a`、资源 `B` 位于 `/srv/wt/b`，路径词法无前缀关系；但 `/srv/exec/a/sub` 是指向 `/srv/wt/b` 的 bind-mount（或 `A` 的 `.git` `gitdir:` 指向 `B` 内目录）。若重叠检测仅做路径前缀比较，AI-PM 将误判不相交而并发签发两份清理预留。
- **影响等级**：**P2**（物理重叠互斥的前提条件定义不充分，弱于 V1.3.1 §T L837“not inferred solely from path strings”）。
- **建议修订**：在 §4.2/§4.3 明确规定：物理重叠与删除边界判定必须基于**已验证的卷/设备 + 文件系统对象身份（Windows Volume + File ID / Linux `st_dev` + `st_ino`）、挂载拓扑及解析后的 Git `gitdir`/common-dir/alternates/submodule-dir 实际物理目标**，不得仅凭路径字符串前缀判定；无法正向证明物理不相交的，一律按重叠处理并强制互斥/Held（与 V0.3 §4.3 L169 一致）。
- **可验证验收条件**：构造路径词法无前缀关系但存在 bind-mount / junction / `gitdir:` / `alternates` 指向另一资源的场景 → 判定为物理重叠并拒绝并发预留/删除。

---

#### `[WS5-F8]` **P3** — §13.1 与 §14.2 对 `NotApplicable` 是否属于“第四种状态”表述自相矛盾

- **位置**：§13.1（L208）vs §14.2（L282–287）。
- **具体问题**：§13.1 L208 明文规定“`NotApplicable`……**不是第四种能力状态**”，而 §14.2 L282–287 直接将其列为四选一枚举状态之一（`Covered / DeclaredUnsupported / Unknown / NotApplicable`）。
- **影响等级**：**P3**。
- **建议修订**：统一口径——明确区分三值能力状态（`Covered / DeclaredUnsupported / Unknown`）与受限正向适用性判定（`NotApplicable`，仅限明文允许的子集且必须附正向不可触发证明），并在 §5、§13.1、§14.2 使用完全一致的术语。
- **可验证验收条件**：全文对 `NotApplicable` 的分类与状态枚举语义零冲突。

#### `[WS5-F9]` **P3** — §11、§12、§13.4 残留将 V0.2 / V0.3 标为当前版本与待审目标的过期措辞

- **位置**：§11（L182）、§12（L192–193）、§13.4（L240）。
- **具体问题**：§11 仍自称“本规格 **V0.2**”；§12 仍要求独立审查者审查 **V0.2** 精确 blob、Owner 确认 **V0.2**；§13.4 仍写 **V0.3** 为 Proposed 待独立复核与 Owner 确认；未标注为历史版本留存。
- **影响等级**：**P3**。
- **建议修订**：§11 更新为当前版本证据局限汇总；§12 与 §13.4 标明“历史修订留存”，当前待审/待确认目标唯一指向最新精确版本。
- **可验证验收条件**：文档仅在明确标注的历史段落中提及旧版状态。

### B.5 §14 专项验证（WS5-R3～R5 是否真正解决）

| 预审项 | §14 应对 | 专项核查结果 | 残余缺口 |
|---|---|---|---|
| WS5-R3（R-16 子项逐项状态与独立证据） | §14.1–14.2 给出 WIN-R16-01…09 / LNX-R16-01…08 及独立状态/必填元数据、禁止由 S1–S7 或 OS 总声明推导 | **部分解决，仍留漏洞** | ① `NotApplicable` 未封堵“不选 `openat2` 跳过 LNX-R16-01…05”及布尔闭环矛盾（WS5-F3）；② §5 模板未同步 §14 字段（WS5-F6） |
| WS5-R4（Windows `\\?\`、NTFS/ReFS、hard-link 差异；Linux openat2 flags/fallback） | WIN-R16-07/08/09 与 LNX-R16-01…05 已列入 | **部分解决，有关键缺项** | Windows 缺 UNC/SMB 网络卷排除与 handle-relative no-follow、`WIN-R16-02` 忽视 ReFS named streams；Linux 缺 `RESOLVE_BENEATH`/`RESOLVE_IN_ROOT`、缺对称的 inode/`st_nlink` 稳定性子项与 FUSE/overlayfs/9p 显式排除（WS5-F3） |
| WS5-R5（`owner_generation` 证据绑定） | §8 与 §14.3 将 manifest/topology/applicability/revalidation/evidence 绑定 `owner_generation` 与 Runner/Computer incarnation，AC-10 拒绝不一致消费 | **部分解决，边界不够紧** | 未显式禁止原地改绑旧证据记录，且未要求 `owner_generation` 变更后由新 assignment Runner 重验 §J.2 访问边界与本地物化连续性后签发新不可变记录（WS5-F4） |

### B.6 S1–S7 与 R-16 覆盖矩阵评估

#### S1–S7 覆盖评估（对照 V1.3.1 §S.1–S.7）

| 维度 | V1.3.1 §S 映射对齐 | WS-5 V0.4 覆盖评估 | 关键缺口 |
|---|---|---|---|
| S1 工作树内容 | 对齐 S.1 | `run_worktree` 定义清晰；`runner_execution_directory` 存在漏洞 | 容器根 `NotApplicable` 未排除 S1（WS5-F1, P1） |
| S2 嵌套仓库/submodule/LFS | 对齐 S.2 | 嵌套仓/submodule/LFS 已列 | ① 漏 V1.3.1 §S.2 原文 `external artifact references`；② 缺 `.git/modules/` 共享边界与 recursive submodules；③ 容器根 `NotApplicable` 漏未登记嵌套仓（WS5-F1/F2, P1） |
| S3 本地提交与远端差异 | 对齐 S.3 | 基本框架存在 | 缺 `proven exported/pushed` 权威验证标准（禁信 stale remote-tracking ref）；缺 unpushed local tags / `refs/notes/*` / `refs/replace/*` / custom refs（WS5-F2, P1） |
| S4 Stash | 对齐 S.4 | 涵盖 `refs/stash` 与 stash reflog | 缺 linked-worktree 共享 `refs/stash` 归属冲突与禁止修改规则（WS5-F2, P1） |
| S5 Reflog-only / dangling | 对齐 S.5 | 涵盖 object db + reflog 扫描与 Unknown⇒retain | 缺 per-worktree `logs/HEAD` 随 admin metadata 删除导致 detached HEAD 提交被 `gc` 静默销毁的防护（WS5-F2, P1） |
| S6 进行中 Git 操作 | 对齐 S.6 | 涵盖 merge/rebase/cherry-pick/revert/bisect | 漏 `git am`、`sequencer`、`worktree locked` 文件及 `*.lock` 锁文件（WS5-F2, P1） |
| S7 Linked-worktree 拓扑 | 对齐 S.7 | 列出 admin dir/common dir/odb/refs/alternates | 缺 common dir 在删除边界内被外部引用时强制 `Held`、缺边界内对象导出证明（#59 后半句）、缺非词法物理重叠判定（WS5-F2 P1, WS5-F7 P2） |

#### R-16 平台子能力覆盖评估（对照 V1.3.1 §Y.9–Y.10 / DEV-REVIEW-023 R-16）

| 平台 | 已追踪子项 | 覆盖质量 | 缺失 / 需补强项 |
|---|---|---|---|
| Windows | `WIN-R16-01`（8.3）、`02`（ADS）、`03`（trailing dots/spaces）、`04`（reserved names）、`05`（case-folding）、`06`（reparse/junction）、`07`（`\\?\`）、`08`（NTFS/ReFS）、`09`（hard-link/link-count） | 9 项基础核心齐备，禁止 OS 声明替代 filesystem/mount profile | 缺 UNC/SMB/非本地卷排除与 handle-relative no-follow/卷边界拒绝；`02` 应涵盖 ReFS named streams；`01` 补禁用后残存历史短名；`05` 补目录级大小写敏感混存（WS5-F3） |
| Linux | `LNX-R16-01`（openat2/kernel floor）、`02`（`NO_XDEV`）、`03`（`NO_SYMLINKS`）、`04`（`NO_MAGICLINKS`）、`05`（fallback）、`06`（FS scope/NFS exclusion）、`07`（mount/bind-mount）、`08`（descriptor-relative no-follow） | 8 项框架较好，明确不默认纳入 NFS/network FS | 缺 `RESOLVE_BENEATH`/`RESOLVE_IN_ROOT`；缺对称的 inode/`st_nlink` 稳定性（含 btrfs subvolume）；`06` 宜显式排除 FUSE/overlayfs/9p/virtiofs/CIFS；须封堵不选 `openat2` 滥用 `NotApplicable`（WS5-F3） |

### B.7 关键反例及验收场景汇总（WS-5）

| 编号 | 对抗反例 | 当前 V0.4 表现 | 期望安全行为与可测验收条件 |
|---|---|---|---|
| C-WS5-1 | 非 Git 容器根下存在未向 AI-PM 登记的 `git init` 目录或用户文件，已登记子 Worktree 均 clean | **失败（WS5-F1 P1）**：容器根若将 S1/S2 标 `NotApplicable` 则漏盘 | 禁止容器根将 S1 与未登记嵌套仓检测标 `NotApplicable`；未登记子仓/未分类文件导致整容器 `Held` |
| C-WS5-2 | linked worktree 共享外部 common dir；detached HEAD 提交后 `reset --hard`，提交仅存于 per-worktree `logs/HEAD` | **失败（WS5-F2 P1）**：未约束删除 admin metadata 前检查 per-worktree reflog | 删除 admin metadata 前须证明 per-worktree `HEAD`/refs/reflogs 无未导出提交，否则 `Held` |
| C-WS5-3 | main worktree（common dir 在删除边界内）仍有外部 linked worktree 指向它 | **不明确（WS5-F2 P1）**：缺显式强制拒绝规则 | 检测到 common dir 在边界内且有外部 worktree/alternates 引用 → 强制 `Held` 拒绝删除 |
| C-WS5-4 | Linux 规格不选 `openat2`，将 `LNX-R16-01…05` 标 `NotApplicable` 仅用普通 `openat(O_NOFOLLOW)` | **可绕过（WS5-F3 P2）**：未界定不可 `NotApplicable` 的强制属性 | 跨挂载/符号链接/magic-link/beneath 属性不可因弃用 `openat2` 而标 `NotApplicable`，无等价 `Covered` 证明即 `Held` |
| C-WS5-5 | `owner_generation` 1→2 归属重分配，交接间隙文件系统被改写，AI-PM 仅凭元数据续用旧快照 | **存在软口子（WS5-F4 P2）**：未禁原地改绑及要求新 Runner 重验 §J.2 | 旧证据不可变；新 assignment Runner 重验 §J.2 边界与物化后签发绑定 `owner_generation=2` 的新证据，否则 `Held` |
| C-WS5-6 | 路径词法不重叠但存在 bind-mount / junction / `gitdir:` 指向另一注册资源 | **缺口（WS5-F7 P2）**：未声明基于卷+对象身份和挂载拓扑判定 | 基于 Volume+FileID / `st_dev`+`st_ino` 与解析后 Git 拓扑判重叠，强制互斥拒绝并发清理 |

### B.8 与 Owner Decisions 的一致性

| 检查项 | 状态 | 说明 |
|---|---|---|
| D13-3 / D13-4 / D14-5 / D14-7（脏工作人工优先、容器不绕过子项、保守能力级、排除 caches/mirrors） | **部分风险（WS5-F1/F2）** | V1 排除 caches/mirrors 一致；但容器根 `NotApplicable`（WS5-F1）与 Git 拓扑/reflog 盲区（WS5-F2）对 D13-3/D13-4/D14-5 构成缺口 |
| DEV-DECISION-PACKAGE-007 §8.2（规格文档范围、要求展开 linked-worktree/common-dir/odb/refs/alternates、R-2 未授权） | **一致（范围与授权）** | 严格保持文档/只读取证范围，未暗示实现或平台能力已验证，R-2 明确未授权 |
| DEV-REVIEW-026 N-4（`OWNER_DECISION_REQUIRED`） | **授权状态一致，但争议标的写错（见 CD-F2）** | 正确保持未决与不作默认选择，但 §4.4 将 `resource_id` 争议误写成 `worktree_id` 争议 |
| V1.3.1 §J.2–J.3 / §S / §T / §Y / §Z | **部分偏差（WS5-F1/F2/F5）** | §4.6 忠实承接 §J.2–J.3；但 §3 S2 缺 external artifact references、§7 场景 `#61`/`#65` 错引 |

---

## C. Cross-document Review

### C.1 身份与 Generation 一致性核查

| 标识符 | 权威签发方（OR-01/02/06） | WS-2 V0.5 语义一致性 | WS-5 V0.4 语义一致性 | 跨文档结论 |
|---|---|---|---|---|
| `resource_id` | AI-PM（不可变逻辑清理资源身份） | 未误用，但缺与释放投影的消费绑定说明（CD-F3） | §2/§8/§14.3 正确；**§4.4 将 N-4 的 `resource_id` 争议错写为 `worktree_id`（CD-F2）** | **存在偏差（CD-F2, CD-F3）** |
| `resource_generation` | AI-PM（单调物化代际） | 未混淆，但缺消费关联防串代约束（CD-F3） | 与 V0.3 一致，区分于 `owner_generation` | **基本一致（待补 CD-F3）** |
| `owner_generation` | AI-PM（ownership assignment epoch） | 未混淆 | 正确独立定义（§8/§14.3），需收紧变更重验契约（WS5-F4） | **独立性一致** |
| `cleanup_fencing_token` | AI-PM（cleanup reservation/claim 围栏） | 未与 `dispatch_fence_id` 混淆 | §14.3(2) 正确区分为独立域 | **一致** |
| `binding_epoch` | SEM（execution-to-Runner 绑定代际） | 严格限定 bound F4 路径 | §14.3(2) 正确区分为独立域 | **一致** |
| `journal_sequence` | Runner（本地 journal 序列） | 未与 `execution_event_sequence` / `producer_sequence` 混淆 | §14.3(2) 正确区分为独立域 | **一致** |
| `worktree_id` | Repository/Git 能力（不可变 Worktree 身份） | 不涉及 | 基本独立，但 **§4.4 L76 误将 N-4 的 AI-PM `resource_id` 争议写成 `worktree_id`（CD-F2）** | **存在偏差（CD-F2）** |
| Runner/Computer incarnation | Runner 供给证明（V0.3 §3.2 L112 / Response Pack §3.2） | §3 L37 含 `runner_id, runner_key_version, boot_id, supervisor_instance_id`，**漏 `computer_id`** | §8/§14.3 泛称 `Runner/Computer incarnation`，**未显式列 `boot_id` + `supervisor_instance_id`** | **元组未对齐（CD-F4）** |

### C.2 Cross-document Findings

#### `[CD-F1]` **P1** — WS-2 Phase A F5 允许 `StartedAndIncluded` 与 WS-5 §4.6(2) / V1.3.1 Gate 3 的 Containment-Empty 强制前置发生跨文档语义断裂

- **涉及位置**：WS-2 V0.5 §12.2(2)（L205）、§13.2(4)（L247）、§13.3（L253） ↔ WS-5 V0.4 §4.6(2)（L93）、§8（L155）；V1.3.1 §4.1 gate 2 & gate 3。
- **问题与反例**：WS-5 §4.6(2) 明确以“确认 execution lease 与 exact containment 已关闭”作为 manifest 有效性的规范性前置，且 WS-5 §8 依赖 WS-2 提供独立释放完成证据。当 WS-2 V0.5 允许已实际启动的执行（`StartedAndIncluded`）以无 `runner_id`、无 `binding_epoch`、无 containment 标识的 F5 (`unbound_release_applied`) 完成 gate 2 时，跨文档衔接立即断裂：WS-5 §4.6(2) 与 V1.3.1 gate 3 无从获取该已启动执行的 exact containment 绑定来证明进程已空；而若下游把 F5 当作“无执行进程”豁免检查，则直接击穿 WS-5 §4.6 的 mutation-exclusion 安全前提。
- **影响等级**：**P1**（与 WS2-F1 联动，跨越 WS-2/WS-5/WS-1 资格门边界）。
- **建议修订**：随 WS2-F1 修复——将 `StartedAndIncluded` 逐出 WS-2 F5 成功前提（强制转 bound F4 或 F3 `release_uncertain`），并在两份文档的接口约束段统一写明：纯零启动 unbound F5 仅满足 gate 2（证明 SEM 未启动任何执行且已封闭派发），宿主本地物化资源的 gate 3 与 WS-5 §4.6(2) 写排斥/containment-empty 前置仍独立由宿主机 Runner 证明。
- **可验证验收条件**：跨文档端到端状态机表中，凡存在已启动执行的资源均唯一映射至 bound F4 + Runner containment-empty 关联路径，F5 路径下零已启动执行。

---

#### `[CD-F2]` **P2** — WS-5 V0.4 §4.4 曲解 DEV-REVIEW-026 N-4 的争议标的，混淆 AI-PM `resource_id` 与 Git `worktree_id`

- **涉及位置**：WS-5 V0.4 §4.4（L76） ↔ DEV-REVIEW-026 §5 N-4（L88–93）、DEV-REVIEW-027 §8（L266–268）、V0.3 §3.3（L125–128）。
- **具体问题**：
  - DEV-REVIEW-026 N-4 与 DEV-REVIEW-027 §8 原文记录的未决歧义是：当**同一 attempt 内把同一逻辑 Worktree 身份重建到另一主机**时，AI-PM 应当按 V0.3 L126 分配**全新 `resource_id`**，还是按 V0.3 L125（C-3 判别标准）沿用**原 `resource_id` 并推进 `resource_generation`**。
  - WS-5 V0.4 §4.4 L76 却将其错写成：“同一逻辑 Worktree 在跨主机重建/恢复时，究竟延续原 **`worktree_id`** 并推进 `resource_generation`，还是分配新的 **`worktree_id`**”。
  - 这不仅错置了待 Owner 决策的 N-4 议题，而且把 Git/Repository 权威的 `worktree_id` 与 AI-PM 权威的 `resource_id`/`resource_generation` 混为一谈，违反 OR-01 的身份隔离规则（并与其自身 §14.3(5) 所坚持的独立性相悖）。
- **影响等级**：**P2**（跨文档身份域混淆且扭曲 Owner 决策议题）。
- **建议修订**：将 WS-5 §4.4 L76 更正为忠实引述 DEV-REVIEW-026 N-4：“同一 attempt 内将同一逻辑 Worktree 身份重建到另一主机时，AI-PM 究竟按 V0.3 §3.3 L126 分配全新 `resource_id`（并初始化 `resource_generation`），还是按 V0.3 §3.3 L125 沿用原 `resource_id` 并推进 `resource_generation`，仍为 `OWNER_DECISION_REQUIRED`；同时不得仅凭内容/分支/路径推断跨主机 `worktree_id` 连续性。”
- **可验证验收条件**：WS-5 §4.4 与 DEV-REVIEW-026 N-4 / DEV-REVIEW-027 §8 / V0.3 §3.3 的身份术语逐字一致，`resource_id` 与 `worktree_id` 边界清晰。

---

#### `[CD-F3]` **P2** — WS-2 释放完成投影与 AI-PM/WS-5 资源元组 `(resource_id, resource_generation, owner_generation)` 之间的消费关联不变量缺失

- **涉及位置**：WS-2 V0.5 §5（L57–74）、§9.1（L125） ↔ WS-5 V0.4 §8（L152–156）、V1.3.1 §4.1 gate 1–2 & gate 7。
- **具体问题**：WS-2 的投影以 `execution_id` / `release_id` 为中心，WS-5 的证据以 `(resource_id, resource_generation, owner_generation, worktree_id)` 为中心。两份文档均未定义 V1.3.1 §4.1 gate 2 消费 WS-2 投影时的精确关联不变量——例如，当同一逻辑资源经历 rework、多 Run/attempt 或同资源再物化（新 `resource_generation`）时，AI-PM 如何保证仅将对应**当前 Run/attempt 且覆盖该资源全部关联 SEM executions** 的 F4/F5 投影用于当前 `(resource_id, resource_generation)`，防止旧 attempt 的 F5/F4 投影被误用于仍在运行的新 attempt/新代际。
- **影响等级**：**P2**（跨 WS-1/WS-2/WS-5 接口消费不变量缺失）。
- **建议修订**：在 WS-2 §5/§9.1 与 WS-5 §8 补充跨文档消费关联约束：AI-PM 资格门（WS-1）必须通过权威 `task_run`/`attempt` ↔ `execution_id` ↔ `(resource_id, resource_generation)` 绑定关系，验证与目标资源代际关联的**全部** SEM execution 均具备精确有效且无冲突的释放完成投影；旧 attempt 或前一代际的释放投影不得迁移/复用至新执行或新代际。
- **可验证验收条件**：同一资源经历两轮 execution（`E1` 已释放完成 F4/F5、`E2` 仍运行或未释放）→ 断言资格门不得凭 `E1` 的投影判定 gate 2 满足，资源保持 `Held`。

---

#### `[CD-F4]` **P3** — Runner/Computer Incarnation 最小身份元组在两份文档间未统一

- **涉及位置**：WS-2 V0.5 §3（L37）vs WS-5 V0.4 §8（L152）、§14.3(1)（L295）；对照 V0.3 §3.2（L111–112）与 Response Pack §3.2(4)。
- **具体问题**：WS-2 §3 L37 漏了 Response Pack §3.2(4) 要求的 `computer_id`；WS-5 泛称 `Runner/Computer incarnation`，未显式列出 `boot_id` 与 `supervisor_instance_id`。
- **影响等级**：**P3**。
- **建议修订**：在两份文档中将 Runner/Computer incarnation 的最小语义元组统一为 `(runner_id, computer_id, boot_id, supervisor_instance_id)`（外加认证时的 `runner_key_version`）。
- **可验证验收条件**：WS-2、WS-5、V0.3 与 Response Pack §3.2 对 Runner incarnation 语义字段完全一致。

#### `[CD-F5]` **P3** — 外围治理记录与任务文件的非阻断引用/排版偏差

- **涉及位置**：`DEV-TASK-058` (`69f37ba7`)、`DEV-TASK-061` (`8177f853`)、`DEV-DECISION-PACKAGE-007` (`d41e50f0` §8.1–8.2)。
- **具体问题**：
  1. `DEV-TASK-058` 与 `DEV-TASK-061` §4 的 `Governing design` 路径仍指向 `RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md`（实际规范基线为 `V1.3.1.md`，两者头部 `Source baseline` 已引 V1.3.1 blob `f9b794ee…`）。
  2. 两份 Task 文件均把 2026-12-14 最新版本状态日志误追加在 `§11 Completion / closure` 而非 `§10 Status log`。
  3. `DEV-DECISION-PACKAGE-007 §8.1 / §8.2` 保持 2026-12-13 历史处置指针（分别指向 WS-2 V0.2 与 WS-5 V0.1）属历史真实记录，但须确保不被误读为已批准 V0.5 / V0.4。
- **影响等级**：**P3**（不阻断文档逻辑本身，建议下次有界文档维护顺手整理）。

### C.3 Phase A/B、Git Preservation 与授权边界总核查

| 边界项 | 跨文档核查结论 |
|---|---|
| **WS-2 Phase A vs Phase B** | 均严格区分 Phase A（unbound，不依赖 SEM 2.0）与 Phase B（bound + Runner process-empty，硬依赖 SEM 2.0 EA-2）；未被提前解释为可实施。**待修**：消除 Phase A 中 `StartedAndIncluded` 越界进入 F5 的逻辑冲突（WS2-F1 / CD-F1）。 |
| **Git Preservation vs 物理清理** | 均坚持 Git adapter 只产出 preservation evidence、不决定清理授权；WS-5 §4.6 坚持 V1.3.1 §J.2–J.3 mutation-exclusion/freeze 前置；reconciliation 只读无破坏。**待修**：封堵容器根 `NotApplicable`（WS5-F1）与 Git 拓扑/reflog 盲区（WS5-F2）。 |
| **N-4 跨主机身份策略** | 保持 `OWNER_DECISION_REQUIRED`，未擅自裁决。**待修**：修正 WS-5 §4.4 标的错写（CD-F2）。 |
| **D-05 机制状态** | 严格保持 `DRAFT / CHALLENGE — NOT RATIFIED`，延后至 Phase B，未被解释为已批准。 |
| **R-2 平台探针状态** | 两份文档与两份 Task 均明确声明 R-2 未授权、未执行任何探针或文件系统变更测试。 |
| **V0.5 / V0.4 Proposed 与协议冻结状态** | 均明确标为 Proposed、非实现授权、未协议冻结；未将协调方预审或独立审查解释为 Owner ACCEPT。 |

---

## D. 最终摘要

| 文档 | 精确版本 | 结论 | P0 | P1 | P2 | P3 |
|---|---|---|---:|---:|---:|---:|
| WS-2 | V0.5 (`8ba9ff254fa43d57ab5117f4eaa3675c4ae29bbf`) | `CHANGES_REQUIRED` | 0 | 1 | 6 | 4 |
| WS-5 | V0.4 (`82cff0e241c2ad1ac27c97c9781926ea17921abb`) | `CHANGES_REQUIRED` | 0 | 2 | 5 | 2 |
| Cross-document | — | `CHANGES_REQUIRED` | 0 | 1 | 2 | 2 |

### 关键问题明确回答

1. **两份文档是否可以进入 Owner acceptance？**
   **不可以。** 两份文档均存在尚未闭合的 **P1 核心安全/数据保留缺陷** 与多项关键 **P2 语义/恢复/映射缺陷**，结论均为 `CHANGES_REQUIRED`。须完成有界修订（生成新的精确版本并保留 V0.5/V0.4 历史 blob）且经独立跟进复核 PASS 后，方可提交 Owner acceptance。

2. **是否存在阻止后续设计工作的 P0/P1？**
   - **P0**：无（前提是如文档声明，下游未对 unbound F5 豁免 gate 3；若豁免则 WS2-F1 直接升级为 P0 风险）。
   - **P1**：存在 **3 个独立 P1（外加 1 个跨文档联动 P1）**，阻止两份文档冻结为下游 WS-1/WS-3/WS-4/WS-6 契约输入与进入 Owner acceptance：
     1. **WS2-F1 / CD-F1 [P1]**：WS-2 §12.2 与 §13 仍允许已实际启动的 `StartedAndIncluded` 触发 Phase A F5 (`unbound_release_applied`)，§13 未真正消除 WS2-R4，破坏 OR-03 bound/unbound 互斥边界并与 WS-5 §4.6(2) / gate 3 发生跨文档断裂。
     2. **WS5-F1 [P1]**：WS-5 §5/§13 允许 `runner_execution_directory` 容器根在非 Git repo 情形下对 S1–S7 标 `NotApplicable`，未豁免 S1 与未登记嵌套仓检测，可致未登记嵌套仓库与非 Git 用户文件漏盘被删。
     3. **WS5-F2 [P1]**：WS-5 S1–S7 与 linked-worktree 拓扑存在多处静默数据丢失/共享仓库破坏盲区（per-worktree `logs/HEAD` 随 admin metadata 销毁导致 detached HEAD 提交被 `gc` 丢弃；common dir 在删除边界内被外部引用时缺强制 `Held` 及边界内对象导出证明；S3 缺权威已推送验证标准及 unpushed tags/notes/custom refs；S2 丢 `external artifact references`；S6 缺 `am`/`sequencer`/`locked`/`*.lock`；共享 `refs/stash` 归属冲突未处理）。

3. **哪些问题必须先修订？**
   进入 Owner acceptance 前，**全部 P1 与 P2 均应一并完成有界修订**（P3 建议同轮顺手修正，不构成单独阻塞）：
   - **WS-2（建议修订为 V0.6）**：`WS2-F1`（移除 `StartedAndIncluded` 作为 F5 前置，强制转 bound F4 或 F3 `release_uncertain`）、`WS2-F2`（对齐 V0.3 §6.1 流分区粒度）、`WS2-F3`（闭环双层序列 Buffered-ACK vs Contiguous-ACK 与缺口层归属）、`WS2-F4`（补齐 R-13 SEM/AI-PM DB 回滚单调性防护）、`WS2-F5`（补齐 `execution_stream_id` 与 sealed stream 退出/对账路径）、`WS2-F6`（补全 §5 投影字段、`variant` 双边校验、多 `release_id` 作用域与终态不可逆冲突规则）、`WS2-F7`（明确纯零启动 unbound F5 与 gate 3/§J.3 接口边界），以及跨文档 `CD-F3`（投影消费与资源元组关联不变量）。
   - **WS-5（建议修订为 V0.5）**：`WS5-F1`（禁止容器根将 S1 与未登记嵌套仓检测标 `NotApplicable`）、`WS5-F2`（补全 per-worktree reflog 保护、common dir 边界内共享拒绝与导出证明、S3 权威已推送定义与 tags/notes、S2 `external artifact references` 与 `.git/modules/`、S6 `am`/`locked`/`*.lock`、共享 `refs/stash` 规则）、`WS5-F3`（封堵 R-16 `NotApplicable` 绕过与布尔闭环、补全 Windows 网络卷/handle-relative/ReFS ADS 与 Linux `RESOLVE_BENEATH`/inode-nlink 稳定性/FUSE-overlayfs-9p 排除）、`WS5-F4`（禁止 `owner_generation` 变更原地改绑旧证据并要求新 Runner 重验 §J.2 边界签发新不可变记录）、`WS5-F5`（勘正 §7 `#61`/`#65` 错引并补齐 `#60`/真 `#61`/完整 `#59` 与新场景）、`WS5-F6`（同步 §5 模板与 §14 字段）、`WS5-F7`（基于卷/对象身份与挂载/Git 指向判定物理重叠），以及跨文档 `CD-F2`（修正 §4.4 对 N-4 `resource_id` 争议标的的错写）。

4. **哪些问题仍需 Owner 单独决策？**
   - **DEV-REVIEW-026 N-4**：同一 attempt 内把同一逻辑 Worktree 身份跨主机重建时，AI-PM 分配全新 `resource_id`（V0.3 L126）还是沿用原 `resource_id` 推进 `resource_generation`（V0.3 L125）——仍为 `OWNER_DECISION_REQUIRED`（须按修正后的准确议题呈报）。
   - **D-05 / Bound 进程退出与遏制证明机制选择**：保持 `DRAFT / CHALLENGE — NOT RATIFIED`，延后至 Phase B 前结合 WS-3/WS-4 平台能力规格与独立证据单独提交 Owner 决策。
   - **协议冻结与序列化/编码选择（R-9 等）**：manifest canonical serialization & digest 算法、事件 wire/endpoint/schema、SEM relay attestation 算法（V0.3 §5.2）、stream registration wire、watermark 编码、fence generation 编码。
   - **修订后精确版本（WS-2 V0.6 / WS-5 V0.5）的最终 ACCEPT / ACCEPT WITH CHANGES** 及 **DEV-TASK-056（WS-0）的最终退出验收**（含 OR-06 来源包是否回改等）。

5. **哪些问题仍被明确禁止进入实现或平台验证？**
   - 任何实现仓库（`ai-pm`、`sem`、`window-runner`、`linux-runner`）的代码修改、API/HTTP endpoint、数据库表/索引/Schema 变更与迁移。
   - **R-2 Windows/Linux 平台探针**、任何会修改真实工作区/文件系统的测试或主机操作。
   - **WS-2 Phase B（bound 释放完成路径与 Runner 进程证据联动）**——仍被 EA-2（SEM 2.0 派发/绑定通道）与 D-05 未决硬性阻塞。
   - **WS-3 / WS-4 破坏性清理执行层实现**——仍被 R-2 平台能力规格与独立安全评审硬性阻塞。
   - 任何**物理清理执行**、协议冻结、PR 合并、发布、部署，以及将 `repository_mirror`/caches 纳入 V1 清理范围。
