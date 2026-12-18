# DEV-PLAN-007 — WS-2 OR-03 释放完成证据投影设计 V0.5

- Date: 2026-12-14
- Supersedes: V0.4（历史原文与 blob 保留）
- Revision: 有界对抗性预审修订；V0.1–V0.4 历史原文与 blob 保留，不覆盖历史
- Parent: [DEV-PLAN-007 Runner Cleanup Implementation Decomposition](./DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)（WS-2 / [DEV-TASK-058](../tasks/DEV-TASK-058-ws2-sem-cleanup-relay-release-evidence.md)）
- Status: **Proposed · V0.5 有界修订候选 · 协调方预审已完成（非独立审查）· 待独立复核与 Owner 精确 blob 确认 · 非实现授权 · 未协议冻结**
- Authorization: Owner 2026-12-13 有界准备指示（DEV-TASK-056 状态日志；DEV-TASK-058 授权边界）：仅 OR-03 设计 + SEM 运行时能力核查。Owner 处置来源：[DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) §8.1。V0.2 记录 Owner 对 V0.1 五项决策的处置；V0.3 修正 dispatch-fence 生效证明与双层事件序列语义；V0.4 补强 fence 终态与 stream watermark 注册约束；V0.5 澄清 StartedAndIncluded 仅为派发处置终态，不是进程/containment 终态，并明确尚未解决的协议冻结问题；不修改代码、API、Schema、迁移，不冻结任何 wire 协议。
- Governing decisions: [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) §2 OR-03（Owner 批准语义，本文不得变更）；已确认契约 [V0.3](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md)（精确 blob `e16dd376…`，§9 OR-03 引用、§6 Inbox/排序规则）；[V1.3.1](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md)（blob `f96b8b4f…`，§4.1 gate 2）
- Evidence baseline: `Idevance/sem main@73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`（2026-12-13 `git ls-remote` 复核，与 2026-12-12 中期对账一致）；`Idevance/ai-pm master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9`（较 `515e2d1c` 仅新增 ADR-IDE-001 批准记录文档提交，相关源码 blob 未变，见配套核查报告 §2）
- Companion report: [SEM V1 运行时能力核查报告](../reports/DEV-TASK-058-sem-v1-runtime-capability-verification-2026-12-13.md)（含 bound/unbound 谓词与消息生命周期对照表、EA-2 影响分析）
- 输入: [WS-0 响应材料 §3 释放证明谓词](./DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md)、SEM 协议草案 `PLATFORM-SEM-EXECUTION-MESSAGE-PROTOCOL-DRAFT.md@f7b96d5d`（Draft 0.2，自标 "Architecture review only; not normative"）、SEM JSON Schema 草案 `platform-sem-v1.schema.yaml@83664b08`、D-05 附件 `2fcbce88`（DRAFT / CHALLENGE — NOT RATIFIED）、[DEV-REVIEW-027](../reviews/DEV-REVIEW-027-dev-task-056-acceptance-evidence-audit.md) §7 EA-2

## 1. 目的与边界

OR-03（Owner 已批准）要求：保留 legacy `sem_released_at` 的 Platform 释放请求处置语义不变；另建一条独立的权威 SEM 释放完成证据投影。本文给出该投影的设计（数据模型、谓词、生命周期、排序与 ACK 规则），供 Owner 审查；实现、Schema 迁移与 wire 冻结均不在本设计内，需各自单独授权。

本文不改变 OR-01…OR-09 语义，不修改已确认的 WS-0 跨仓契约 V0.3 与 V1.3.1；OR-03 V0.2 是本文的历史版本，不作为独立确认基线。所有引用以精确 blob 为准。

## 2. 六类释放事实（必须可区分）

| # | 事实 | 生产者 | 证据形态 | 可作清理资格门？ |
|---|---|---|---|---|
| F1 | 释放请求已受理（request disposition） | SEM release 端点（已实现） | HTTP 202 + `ReleaseAcceptanceEnvelope`（`release_id`、`release_disposition`） | 否（= legacy `sem_released_at` 现义） |
| F2 | 释放进行中 / stop 已设栏 | SEM（草案 `release_state ∈ {requested, stop_fenced, termination_requested}`） | `execution.release_status` 事件 | 否 |
| F3 | 释放不确定 | SEM（草案 `release_state = release_uncertain` + `uncertainty_code/scope`） | `execution.release_status` 事件 | 否（保持 held，进入对账） |
| F4 | bound 释放终端成功 | SEM + Runner | `execution.release_status(released)` + Runner 正向进程/遏制空证明（exact release_id + binding_epoch） | **是（bound 路径唯一资格事实）** |
| F5 | unbound 释放终端成功 | SEM | `execution.unbound_release_applied` + exact `dispatch_fence_id` | **是（unbound 路径唯一资格事实）** |
| F6 | 释放终端失败 | SEM（`cleanup_failed` / `stale_rejected` 等） | `execution.release_status` 事件 | 否（保留资源，对账） |

规则（承 OR-03 / V1.3.1 §4.1 gate 2，逐字沿用）：F1、HTTP `Ok`、NotFound、transport ACK、请求受理都不是 F4/F5 的替代品；`release_uncertain`、缺失事件、binding 不匹配、缺进程证明一律不算完成，资源保持 Held 并进入只读对账（V0.3 §8）。

## 3. bound 释放完成谓词（F4）

全部满足方可记一条 bound 完成证据：

1. SEM 侧 `execution.release_status` 事件，`release_state = released`，携带 exact `release_id` 与 `binding_epoch`，且二者与 AI-PM 释放请求记录精确匹配（`platform-sem-v1.schema.yaml@83664b08` L261-271 的 required 字段：`release_id, binding_epoch, runner_id, runner_key_version, boot_id, supervisor_instance_id, release_state, observed_at`）；
2. 事件带 Runner 正向进程/遏制空证明引用/摘要（Windows Job Object 空成员观察 / Linux cgroup `populated=0`+空 `cgroup.procs`；OR-04 语义，V1.3.1 §X）；
3. 事件经 SEM 签名认证（当前 `verify_signature` 机制，`execution_api.rs@07022357` L62）、`event_id`/`execution_event_sequence`/payload digest 校验通过；
4. 事件先于应用层 ACK 持久化进 AI-PM Inbox（协议草案 §13.8 L551-563；V0.3 §6.2）；
5. `release_state` 之前的 stop 栏 / termination 阶段事件序列无未解决缺口（§6 的排序规则）。

## 4. unbound 释放完成谓词（F5）

1. SEM 侧 `execution.unbound_release_applied` 事件（"sixth event"，草案 §13.10 L573-594：payload **不含** Runner 身份、binding_epoch、stop_fence_id 或 process-exit 证据——为从未绑定的执行伪造这些证据被草案明令禁止）；
2. 携带 exact `release_id` + `dispatch_fence_id`，与 AI-PM 释放请求（expected_binding=unbound）匹配；
3. 认证、digest、序列、先提交后 ACK 规则同 §3 之 3–5。

**`dispatch_fence_id` 持久化要求（V0.2）**：Phase A 设计要求 SEM 在接受 unbound release 时，将本次 `dispatch_fence_id` 与 `release_id`、`execution_id`、对应 dispatch fence 及请求处置记录原子关联并持久化；同一请求重试/幂等回放必须返回同一 fence 标识，不得重新生成或覆盖。该标识必须能在进程重启、事件重放和对账后恢复。当前运行时尚未实现此持久化；新增存储/API/迁移不在本次授权内。

当前运行时对应事实：release 端点的 fencing 分支（`execution_api.rs@07022357` L363-389）在"unbound 请求 + 无绑定"时判 `UnboundReleaseFenced` 并写 `release_log`、置 `release_requested`——这正是 F5 的**受理侧前置**；但终端事件本身未实现（见配套报告 §3/§5）。

## 5. AI-PM 侧证据投影模型（逻辑模型，非 DDL）

每条完成证据是一条不可变记录（命名待 Schema 设计任务定，逻辑字段）：

| 字段 | 来源 | 说明 |
|---|---|---|
| `release_id` | SEM 事件 | 精确释放操作 |
| `execution_id` | SEM 事件 | 精确执行 |
| `variant` | 请求记录 | `bound` / `unbound`（与谓词分支一一对应） |
| `binding_epoch` | SEM 事件（bound 必填） | bound 路径 |
| `dispatch_fence_id` | SEM 事件（unbound 必填） | unbound 路径 |
| `sem_event_id` / `execution_event_sequence` | SEM 事件 typed payload | SEM execution lifecycle sequence，scope 为 exact `execution_id`；独立连续性验证 |
| `producer_stream_id` / `producer_sequence` | 通用事件 envelope | Inbox producer-incarnation sequence；独立去重/排序/gap 验证 |
| `sem_event_digest` | 事件规范摘要 | 冲突检测（同 ID 异 digest = 冲突，安全审计事件） |
| `runner_evidence_ref/digest` | bound 时 Runner 证明引用 | 可空；unbound 恒空 |
| `received_at` + Inbox 提交引用 | AI-PM | 先提交后 ACK 的持久化凭证 |
| `outcome` | AI-PM | `release_completed` / `release_failed` / `release_uncertain` |

- **双层序列规则（V0.3）**：`execution_event_sequence` 由 SEM 按 exact `execution_id` 单调分配；`producer_stream_id` + `producer_sequence` 由通用 producer envelope 按 producer incarnation 单调分配。两者独立保存、独立验证，不能互相映射或替代。SEM 重启后若延续同一 execution stream，必须恢复原 sequence；若无法证明连续性，必须 seal 旧 stream 并 fail closed。通用 producer stream 重启使用新 stream ID，旧 stream sequence 不得重置。两类 stream 都必须有可验证的起始 watermark；具体 wire 字段与编码仍属协议冻结事项。
- legacy `delivery.task_run.sem_released_at` **保持现义不动**（迁移 `0060_sem_dispatch.sql@f9aa9d58` L20-21 列注释即现义）；资格门读取新投影，不读该列（V1.3.1 §4.1 gate 2）。
- 消费顺序：清理资格评估（V1.3.1 §4.1）在该投影存在且有效时才可采信"释放完成"；投影缺失 = 门不满足 = Held。
- 幂等/冲突：同 `event_id`+同 digest 重放返回原 ACK；同 `event_id` 异 digest 拒绝并留审计（V0.3 §5.3/§6.2）。

## 6. 消息生命周期对照表（交付物 3）

草案状态机（schema `release_state` 枚举，L271）× 当前运行时 × OR-03 要求：

| 生命周期阶段 | 协议草案定义（非规范性） | SEM 当前运行时 | OR-03 要求 | 差距 |
|---|---|---|---|---|
| 释放请求受理 | §7 两分支 oneOf（bound 带 `binding_epoch`+stop_policy；unbound 禁 stop_policy）；幂等；stale epoch 拒绝 | **已实现**：`request_release` L299-420，unbound-fenced / bound-epoch-match 分支 + 409/412 + `release_log` 持久化 + 202 | 受理即 F1，不等于完成 | 一致（受理侧无差距） |
| stop 栏 / 终止请求 | `release_state ∈ {stop_fenced, termination_requested}` | **运行时无法表达**（无 Runner 绑定通道，无 stop 转发路径） | 阶段事实，非资格门 | 整段缺失，依赖 EA-2 通道 |
| 进程退出观察 | `harness.process_exited`（§13.5 L473-505）+ Runner 证据元数据 | **运行时无法表达**（Runner→SEM 无上行通道） | F4 的组成部分 | 缺失，依赖 Runner 接入 + SEM 2.0 |
| 终端成功（bound） | `release_state = released` | **运行时无法表达** | F4 谓词（§3） | 缺失 |
| 终端成功（unbound） | `execution.unbound_release_applied`（§13.10） | **运行时无法表达**；受理侧仅 `release_log` 行 + `release_requested` 状态 | F5 谓词（§4） | 缺失（受理侧前置已具备） |
| 不确定 / 失败 | `release_uncertain` / `cleanup_failed` / `stale_rejected` + uncertainty 分类 | **运行时无法表达**（stale 场景现为同步 412/409 错误响应，非异步事件） | F3/F6 事实，失败/不确定必须可见 | 缺失 |
| 事件投递与排序 | `execution_event_sequence` 每 execution 单调；at-least-once；ACK 含 `contiguous_through_sequence`；缺口 → `409 EVENT_SEQUENCE_GAP`；**成功 ACK 不得先于 Inbox 提交**（§13.8-13.9） | **运行时无法表达**（无 callback 发送路径；`execution_event_sequence` 运行时 0 命中） | OR-07/V0.3 §6 语义 | 整段缺失 |
| 遗留字段 | — | `sem_released_at` 在 `Ok`/`NotFound` 即落值（`run_executor.rs@850b28ec` L80-89；`sem_dispatch.rs@3d320513` L510-516/L638-647） | 保持 request-disposition 现义 | 语义已在契约中澄清；实现侧不再扩大使用面 |

## 7. EA-2 对设计、实现顺序与验收条件的影响（交付物 4）

EA-2（DEV-REVIEW-027 §7）：SEM V1 运行时从不分配 `binding_epoch`/`runner_id`（`identity_ports.rs@02368f8f` L301-305："派发通道延期 SEM 2.0……执行↔Runner 绑定在 V1 中不存在"；`runner_api.rs@b3d0ecbc` L718 恒 `None`；迁移 `0001_sem_inbox.sql@c753ceda` L24 "本批恒 NULL"）。

影响与分期：

1. **bound 路径（F4）整体依赖 SEM 2.0 派发/绑定通道**：binding_epoch 由该通道分配；在此之前 §3 谓词不可满足，任何"bound 完成"声明都不成立。实现排期必须把"SEM 派发/绑定通道"列为 bound 分支的硬前置。
2. **unbound 路径（F5）可先行**：其受理侧前置（unbound-fenced 判定 + `release_log`）已实现且带 fencing/幂等测试（`execution_api.rs@0c6c01ec` `unbound_release_is_fenced_and_idempotent`）；缺的只是终端事件产生、投递与 AI-PM 消费。`dispatch_fence_id` 目前仅存在于协议 crate（`idevance-sem-protocol/src/lib.rs@…` L505）与 schema，运行时 0 命中——unbound 分支落地时需在 SEM 侧持久化 dispatch fence 标识（设计已含，实现需授权）。
3. **验收条件分相**：Phase A（unbound 完成投影端到端：SEM 事件产生→认证投递→AI-PM Inbox→资格门消费）不依赖 SEM 2.0，可单独验收；Phase B（bound 完成 + 进程证据关联）绑定 SEM 2.0 与 Runner 接入，不得提前声明。
4. **AI-PM 侧预防**：`sem_released_at` 补偿扫描（`release_terminal_round`）继续只做请求处置；资格门实现（WS-1）从第一天就只读新投影，避免产生对弱门的历史依赖。

## 8. 与已批准文本的一致性映射

| OR-03 验收证据（OR 来源包 §3） | 本设计落点 |
|---|---|
| 精确事件谓词被批准 | §3/§4（语义承 OR-03，未变更） |
| 重复事件幂等；release_id/binding_epoch 不匹配拒绝 | §5 幂等/冲突规则；§3 条件 1 |
| AI-PM 先持久化再 ACK | §5 Inbox 提交引用；§6 投递行 |
| `sem_released_at` 现有消费者不被静默加强 | §5 第 1 条（保持现义；V1.3.1 gate 2 文本已定） |
| bound/unbound/stale/uncertain/重复回调/缺进程证明测试 | 配套报告 §6 测试边界；Phase A/B 验收（§7.3） |

## 9. Owner 对 V0.1 五项决策的有界处置（2026-12-13）

本节记录 Owner 在审查 V0.1 后的明确处置。该处置仅收敛逻辑设计与文档范围，不构成协议冻结或实现授权。

1. **Phase A / Phase B：接受分期。** Phase A 仅覆盖 unbound 完成证明端到端链路：SEM 产生精确终端事件 → 认证投递 → AI-PM durable Inbox → 业务证据投影 → 资格门消费。Phase A 不依赖 SEM 2.0。Phase B 覆盖 bound 完成证明及 Runner 进程/遏制空证据，必须等待 SEM 2.0 派发/绑定通道与 Runner 接入，独立验收；Phase A 通过不得表述为 OR-03 全部完成。
2. **`dispatch_fence_id`：接受其为 Phase A 必需设计字段。** SEM 必须在 unbound release 受理时原子持久化并绑定精确 `release_id` / `execution_id` / dispatch fence；幂等重试复用同一值。数据库/API/迁移/运行时实现仍须另行授权。
3. **SEM 协议草案：仅作有限设计参考，不升格为规范。** 允许 Phase A 规格参考 Draft `f7b96d5d` 的 §7（释放请求分支）、§13.8（事件投递/ACK）、§13.9（排序/缺口）及 §13.10（unbound applied 事件）。这些章节仍标记为非规范性草案；任何冲突以 Owner 已确认的 OR-03 与 V0.3 逻辑契约为准。JSON Schema 草案 `83664b08` 同样不因引用而成为冻结 wire schema。未列出的草案章节不在本次处置范围。
4. **D-05 / Bound 进程证明：不作选择，延后 Phase B。** D-05 继续保持 DRAFT / CHALLENGE；不得将其当作已批准机制。Phase B 前须结合 WS-3/WS-4 平台能力规格与独立证据，另行提交 Owner 决策。R-2 Windows/Linux 平台探针仍未授权。
5. **AI-PM Callback / Inbox：授权逻辑设计，不授权 API/Schema。** 允许 WS-1/WS-2 在文档中定义事件接收职责、Inbox 持久化/去重/冲突/排序/缺口/重放/ACK 的逻辑契约与跨仓责任分工。端点路径、HTTP wire shape、数据库表/索引/迁移和代码实现均不在授权内。

### 9.1 Phase A 的逻辑验收约束

- SEM 的 unbound terminal event 必须关联 exact `release_id`、`execution_id` 和持久化 `dispatch_fence_id`；请求受理或 `release_log` 本身仍只是 F1，不是 F5。
- AI-PM 仅在 authenticated producer、事件身份/摘要、stream incarnation/sequence、exact request correlation 全部验证后，才可将 F5 事实写入独立不可变投影。
- Inbox durable commit 必须先于成功 ACK。重复 ID + 相同 producer + 相同 digest 幂等；同 ID 异 digest 或 producer 不一致为冲突；序列缺口不得越过确认，必须 buffer/replay/reconcile。
- `execution_event_sequence`（SEM execution scope）与 `producer_stream_id`/`producer_sequence`（通用 Inbox scope）是两个独立序列域；事件必须同时保留并分别验证，不得互相映射、替代或比较跨 scope 数值。
- 缺事件、缺 fence、身份不匹配、digest 冲突、序列缺口、投递不确定或 Inbox 不可用时，均不得生成完成投影；资源保持 Held / NotEligible。
- `sem_released_at` 保持旧语义，资格门只读取新投影。任何兼容扫描不得把旧字段提升为 F5。

### 9.2 责任边界

- **SEM**：产生释放生命周期事实、认证并投递原始事件、维护 SEM execution stream 顺序；不判断 AI-PM 清理资格。
- **AI-PM / WS-1**：拥有 callback 接收与 durable Inbox 的业务消费权威、去重/冲突审计、不可变证据投影及资格门读取规则。
- **Runner**：Phase B 产生本地进程/遏制空证明；Phase A unbound 事件不得伪造 Runner 身份或进程证据。
- **WS-2**：维护 SEM 事件生产/投递契约及与 AI-PM 的逻辑对账；不独立决定数据库模型或业务授权。

### 9.3 V0.3 — Dispatch fence 与事件序列闭环澄清（Proposed）

本节是对 V0.2 协调方预审发现的有界修订。它不改变 OR-03 已批准的完成谓词；下述语义是待独立复核和 Owner 确认的设计候选，不得当作现有 SEM runtime 已具备的能力。

**A. `dispatch_fence_id` 不是单纯的关联 ID**

Phase A 的 F5 不得仅凭 SEM 持久化一个 `dispatch_fence_id` 就判定派发已被阻断。SEM 必须能够证明该 fence 已在派发准入权威处生效，并且所有可能启动该 `execution_id` 的派发入口都受同一 fence 约束。

建议的逻辑线性化条件：
1. 对 exact `execution_id`，派发准入权威将 fence 状态从 `Open` 原子转为 `Closed`，并为该次释放分配稳定 `dispatch_fence_id`；并发派发申请与 fence 关闭必须在同一权威序列化域内裁决。
2. fence 关闭提交后，任何尚未被准入的派发请求均不得再启动执行；已经准入的派发必须被 fence 关闭事务识别并纳入释放处置，不能成为未观测的迟到启动。
3. SEM 只有在所有派发入口确认使用该 fence、且无未决的已准入派发能在释放终端成功后启动时，才可产生 `execution.unbound_release_applied`。
4. `unbound_release_applied` 必须绑定 exact `release_id`、`execution_id`、`dispatch_fence_id`、fence generation/epoch（若派发权威需要区分 fence incarnation）及该 fence 的持久化提交证据引用。重复请求与重放复用同一 fence 及原始终端事实。
5. 若派发入口不共享同一线性化权威、存在无法枚举的旁路、fence 状态不可恢复，或不能证明迟到派发已被排除，则 F5 不成立：保持 Held / NotEligible，进入只读 reconciliation。

这里的“无未决派发”是派发准入状态的证明，不是进程为空证明；unbound 路径不得伪造 Runner 身份或 Runner process-empty 证据。任何尚未纳入 fence 关闭裁决的已准入工作都必须使终端成功事件延后或转为 uncertain。

**B. 两层序列，不是同一序列的字段改名**

V0.2 §5 中“跨仓 envelope 表达同一排序事实”的表述不准确，现明确分离：
- `execution_event_sequence`：SEM execution lifecycle stream 的来源序列，scope 为 exact `execution_id`，由 SEM 产生。其连续性检查覆盖该 execution stream 中所有会影响 release 状态转换的事件。
- `producer_stream_id` + `producer_sequence`：V0.3 §6.1 通用事件 envelope 的投递/Inbox 序列，scope 为 authenticated producer incarnation。它负责 Inbox 去重、顺序接收和 gap/replay，不替代 SEM execution sequence。
- 两套序列均须原值保留。SEM 事件 envelope 必须同时携带 SEM execution sequence 与通用 producer sequence；前者位于 typed payload，后者位于 envelope。不得把一者复制为另一者、比较跨 scope 数值或用一个连续性结果推断另一个连续。
- AI-PM 分别检查两层连续性：producer stream gap 未解决时，不得越过该 Inbox stream 的缺口 ACK；SEM execution stream gap 未解决时，不得将该 execution 的 release lifecycle 投影为终端完成。任一缺口都必须 buffer/replay/reconcile。
- 重启/重新注册产生新的 `producer_stream_id` incarnation，不得重置旧 stream 的 sequence；SEM execution stream 若跨 SEM 重启仍延续同一 `execution_id`，必须从持久化状态恢复其 sequence。若无法证明连续性，必须显式 seal 旧 stream 并以新的 stream identity 建立后续流，且不得将新流的局部连续性误认为旧 execution 的全局连续性。
- 每个 stream 必须有可验证的起始 watermark/initial sequence contract。消费者不得假定首个观察到的 sequence 就是合法起点；stream registration/initial watermark 缺失或冲突时，保持未完成并对账。

**C. Terminal event 与 watermark 的关系**
- SEM 终端成功事件必须声明其 `execution_event_sequence`，并提供截至该值的 release-transition stream 连续性证明（或可重放的完整事件范围）。
- AI-PM 必须验证该 execution 从已登记起始 watermark 到终端 sequence 之间不存在未解决的 transition-relevant gap；不能仅凭“本地尚未观察到缺口”接受终端事件。
- 对与释放状态无关的 advisory 事件，按 V0.3 §6.3 规则处理，不得不必要地阻塞 release transition；但在事件类型未解析前，gap 按 transition-relevant 处理。
- 终端事件若先于缺失的前序事件到达，只能持久化 Inbox 并等待 replay/reconciliation，不得先生成完成投影或返回连续完成 ACK。

**D. Phase A 重新表述**

Phase A 仍是 unbound 端到端路径，但它的验收前提增加：派发 fence 具有可证明的线性化生效点、全派发入口覆盖、无迟到派发证明，以及 SEM execution stream 与 producer Inbox stream 双层连续性证明。当前 SEM V1 不具备上述完整 runtime carrier；本节是逻辑设计候选，不是实现事实，也不代表 Phase A 已可实施。

## 10. 证据局限

本设计基于对 sem `main@73e64369` 与 ai-pm `master@3414acda` 的定向只读取证（精确文件/blob/行号见配套核查报告）；非全仓审计；未执行任何测试、探针或主机操作；草案/schema 引用以 `f7b96d5d`/`83664b08` blob 为准，两者均为非规范性草案，其内容不因被本设计引用而升格为规范。

## 11. V0.3 预审处置与未决门

- V0.2 的“`execution_event_sequence` 映射为 `producer_sequence`”已撤回；两者现为独立序列域，须双重保存与验证。
- `dispatch_fence_id` 的持久化要求仍保留，但不再将持久化本身视为派发已关闭的证明；派发入口覆盖、并发准入线性化、已准入工作排空/处置和迟到派发排除均须有证据。
- 本轮为协调方预审，不是 DEV-REVIEW 独立审查。独立审查者必须审查 V0.3 精确 blob，并覆盖上述 fence 与双层序列语义。
- 尚未选择 fence 存储/锁/事务实现、stream 注册 wire、watermark 编码、签名/relay attestation 算法或 callback endpoint；这些仍属后续设计/协议冻结门。
- Owner 仍需对 V0.3 精确 blob作 ACCEPT / ACCEPT WITH CHANGES；当前 Owner 对 V0.1 的五项处置不自动等于接受 V0.3 新增的 fence 证明和双序列约束。


## 12. V0.4 — Fence 终态与 Stream 起点可信性补强（Proposed）

本节响应协调方对抗性预审 WS2-R1～R3。它只补足 V0.3 已提出的证明条件，不选择存储、锁、事务、wire 或 API 实现；V0.3 原文保持不变并作为历史版本。

### 12.1 Stream 起始 watermark 的可信注册

1. 每个 stream 的起始 watermark 必须来自该 stream 的权威生产者注册事实，不得由消费者根据首次收到的事件推断。
2. SEM execution stream 的注册事实由 SEM 的 execution lifecycle 权威持久化；通用 producer stream 的注册事实由对应 authenticated producer incarnation 的注册权威持久化。注册记录至少绑定 stream identity、producer/authority identity、scope、initial sequence/watermark、注册 incarnation 和持久化证据引用。
3. 注册事实一经用于接收事件，不得被静默改写、回退或复用。更正必须产生可审计的新注册/封存事实，并明确旧 stream 的终止边界；不得把新 stream 的局部连续性拼接成旧 stream 的连续性。
4. AI-PM 在验证到可信注册事实之前，只能持久化收到的事件为待对账 Inbox 项，不得确认连续接收完成，不得生成 release-completion projection。
5. 若注册权威不可用、注册记录缺失/冲突/回退，或无法证明 initial watermark 与 stream 创建时的生产者状态一致，则该 stream 保持未完成并进入只读 reconciliation。不得把“第一个观察到的 sequence”当作合法起点。
6. 对 SEM execution stream，注册事实还必须能证明该 exact execution 的 release-transition sequence 起点；若 execution stream 在 SEM 重启后延续，必须从该持久化注册与后续生产记录恢复连续性。无法恢复时封存旧 stream，且该 execution 的 release-completion 仍不得由新 stream 的局部连续性证明。

### 12.2 Fence 关闭时已准入派发的强制终态

1. 在 dispatch fence 的关闭线性化点，派发准入权威必须枚举并持久化所有已准入、尚未达到不可迟到启动终态的 dispatch admission record。
2. 每条此类记录必须在 F5 终端成功事件产生前进入且仅进入以下一种可审计终态：
   - `StartedAndIncluded`：执行已启动，且其生命周期已纳入本次 exact release 的处置与终端证明；
   - `CancelledBeforeStart`：已由派发准入权威持久化取消，且后续启动被同一 fence 拒绝；
   - `RejectedBeforeStart`：未获得启动许可，且后续启动被同一 fence 拒绝。
3. 仅有请求超时、发送取消消息、transport ACK、内存队列移除或无法确认的取消结果，不构成上述终态。
4. 任一 admission record 仍为 pending/unknown，或存在未被 fence 覆盖的入口、旁路、重试队列、延迟任务、恢复任务，则 F5 不成立；保持 Held / NotEligible 并只读对账。
5. Fence 关闭提交后，所有入口必须在同一派发准入权威序列化域中拒绝新 admission。所有已准入记录的终态及其证据必须可从持久化状态恢复；不能恢复即 fail closed。
6. `StartedAndIncluded` 不等于 Runner process-empty；unbound 路径仍不得生成或借用 Runner 身份/进程证据。它只证明该 admission 已被纳入本次 release 的派发处置闭环。

### 12.3 Fence incarnation 唯一性

`dispatch_fence_id` 必须在其全局/租户/执行作用域内具备不可复用的唯一性，并在重启、重试、恢复和对账后保持稳定。若实现不能单凭该 ID 证明唯一 incarnation，则必须同时携带不可复用的 fence generation/epoch，并将二者作为复合身份验证；不得以“若需要”作为可选安全条件。Fence 关闭提交证据必须引用该完整 fence identity。

### 12.4 V0.4 未决与禁止推断

- 本节不指定 admission record 的存储结构、锁/事务方案、fence generation 编码、stream registration wire、watermark 格式、签名算法或 callback endpoint。
- 本节不改变 OR-03 F4/F5 的 Owner-approved 完成谓词，不把 Phase A 说成当前可实施。
- SEM V1 当前缺少完整 runtime carrier；以上均为设计候选，不能作为实现事实。
- V0.4 仍为 Proposed，须对精确 blob 独立复核并由 Owner 单独 ACCEPT / ACCEPT WITH CHANGES；V0.3 的 Owner 处置不自动覆盖本节新增约束。


## 13. V0.5 — StartedAndIncluded 与进程终态的边界（Proposed）

本节响应协调方对抗性预审 WS2-R4。V0.4 历史原文保留；本节只澄清派发准入处置与执行/进程释放证据的不同语义，不改变 Owner-approved OR-03 F4/F5 谓词。

### 13.1 StartedAndIncluded 的唯一含义

`StartedAndIncluded` 仅表示：该 dispatch admission 已经实际启动，且其派发准入记录及其与本次 exact release 的关联已被纳入 fence-close 处置闭环和可恢复的持久化证明。

它**不**表示、也不得被解释为以下任何事实：

- Harness / Runner process 已退出；
- Windows Job Object 已证明 active process count 为零；
- Linux cgroup v2 已证明 `populated=0` 且 `cgroup.procs` 为空；
- 相关进程、子进程或 containment 已终止/清空；
- Runner 已产生 process-empty / containment-empty evidence；
- 任何 bound-release F4 条件已经满足。

### 13.2 F5 与进程/containment 证据严格分离

1. Phase A unbound F5 只使用 OR-03 已批准的 exact authenticated `unbound_release_applied`、`release_id`、`execution_id`、完整 dispatch-fence identity、可信 stream continuity 与 admission disposition 证明；它不产生、不借用、不推断 Runner 身份或 process-empty 证据。
2. 即使所有 admission records 均已进入 `StartedAndIncluded`、`CancelledBeforeStart` 或 `RejectedBeforeStart`，也只能证明派发准入处置闭环；不得据此宣称进程已空。
3. Phase B bound F4 仍必须独立满足 OR-03 bound 谓词，包括 exact `release_id` + `binding_epoch` 的认证 SEM terminal-success evidence，以及与该 release 精确关联的 Runner 正向 process/containment-empty evidence。
4. V1.3.1 §4.1 gate 3 的 Runner process/containment-empty 要求是独立资格门，不得由 Phase A 的 F5、dispatch fence 关闭、admission 终态、Run terminality 或 SEM request disposition 替代。
5. 缺少相应 Runner 证据时，bound F4 不成立；资源保持 Held / NotEligible。不得把 F5 重新解释成全局“没有进程运行”的证明。

### 13.3 验收约束

- 对 `StartedAndIncluded` 的测试/审查必须断言它只更新 admission disposition，不写入 Runner identity、binding epoch 或 process-empty projection。
- Phase A F5 场景即使含有 `StartedAndIncluded`，也必须断言无 Runner process-empty evidence 被创建或推断。
- Phase B F4 场景必须独立验证 Runner evidence 的身份、来源、精确 release 关联和正向空证明；仅有 admission 终态应失败并保持 Held。
- 本节是逻辑规格与未来验收约束，不授权代码、API、Schema、迁移、测试执行、平台探针或主机操作。

### 13.4 V0.5 未决与禁止推断

- 本节不改变 OR-03 已批准的 F4/F5 谓词，不使 Phase A 等同于 OR-03 全部完成。
- 本节不改变 SEM V1 当前缺少完整 runtime carrier 的证据结论。
- V0.5 仍为 Proposed，须对精确 blob 独立复核并由 Owner 单独 ACCEPT / ACCEPT WITH CHANGES；V0.4 的 Owner 处置（如有）不自动覆盖本节新增澄清。
