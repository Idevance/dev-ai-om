# DEV-TASK-058 — SEM V1 运行时能力核查报告（WS-2 有界准备 · 2026-12-13）

- Date: 2026-12-13
- Task: [DEV-TASK-058](../tasks/DEV-TASK-058-ws2-sem-cleanup-relay-release-evidence.md)（WS-2）· Status 保持 **Proposed · Bounded preparation authorized**（本报告不改变状态、不构成实现授权）
- Authorization: Owner 2026-12-13 有界准备指示——仅 OR-03 设计 + SEM 运行时能力核查（只读）
- Companion design: [WS-2 OR-03 释放完成证据投影设计 V0.1](../plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.1.md)
- Method: 只读源码/迁移/测试/文档取证 + GitHub API 查询既有 CI 记录；未执行任何测试、探针、主机操作或文件系统变更
- Reviewer qualification: 独立审查会话（出具 DEV-REVIEW-024/026/027 的同一会话）；咨询证据，无批准权

## 1. 检查的仓库、分支、commit

| 仓库 | 分支 | 本次核查时 HEAD（2026-12-13 `git ls-remote`） | 与历史基线关系 |
|---|---|---|---|
| `Idevance/sem` | `main` | `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` | 与 2026-12-12 中期对账一致，未移动；全部行号/blob 引用按此 commit |
| `Idevance/ai-pm` | `master` | `3414acda66cee07e8936aaa8734e7ac4ebc5ebf9` | 较 `515e2d1c` 仅多 1 个 ADR 文档提交（ADR-IDE-001 批准记录）；WS-2 相关源码 blob 逐一重核未变（§2.0） |

ai-pm 相关文件 blob 复核（`master@3414acda` 上）：`sem_execution.rs` `fd2da676d62d`、`run_executor.rs` `850b28ec055d`、`sem_dispatch.rs` `3d3205134f55`、`outbox.rs` `e00ef3caebfc`——与中期对账记录一致。

## 2. 当前已实现能力（一手证据）

| 能力 | 证据（文件@blob:行） | 边界 |
|---|---|---|
| 执行提交（幂等受理） | `crates/sem-infrastructure/src/execution_api.rs@070223570869` L164-240：`submit_execution` → 202；重复 `request_id` 幂等 | 受理≠绑定≠启动（模块内权威注释与 ai-pm `sem_execution.rs@fd2da676d62d` L7-12 一致） |
| 执行快照读取（条件 GET/ETag） | 同上 L246-285；`parse_state` L287-297 仅识别 `accepted`/`release_requested` | 状态机全集只有两态 |
| 释放请求受理（双分支 fencing） | 同上 L299-420：unbound+无绑定 → `UnboundReleaseFenced`；bound+epoch 精确匹配 → `BoundReleaseAccepted`；unbound+有绑定 → 409 `dispatch_wins`（回带 actual epoch）；epoch 失配 → 412 `stale_binding_epoch`；同体幂等 echo（L342-359） | **仅受理**；不产生终端完成事实 |
| 释放台账持久化 | 同上 L391-400 `INSERT INTO release_log (release_id, execution_id, disposition)`；L401-410 `UPDATE execution SET release_id, infrastructure_state='release_requested'` | `release_log.disposition` CHECK 仅两值：`bound_release_accepted`/`unbound_release_fenced`（`migrations/0001_sem_inbox.sql@c753cedafbb0` L31-38） |
| 请求受理 Inbox（幂等） | `migrations/0001_sem_inbox.sql@c753cedafbb0` L5-11：`inbox(request_id PRIMARY KEY, message_id, execution_id, accepted_at)` | request-id 键控的受理台账，**非事件序列 Inbox** |
| 请求签名验证 | `execution_api.rs` L62 middleware `verify_signature` | 传输层认证；非业务授权 |
| 身份域（Runner 注册/审计） | `migrations/0002…0005`（identity/idempotency/audit/role） | 独立于执行通道 |
| 绑定字段（结构在、值恒空） | `execution` 表 `binding_epoch BIGINT`（L24 注释 "NULL = 未绑定（本批恒 NULL）"）、`runner_id`（L25 "WSS 批次引入"） | 见 §4 EA-2 |

对照词核验（方法有效性）：`release_requested` 运行时 4 行、`binding_epoch` 14 行、`release_log` 2 行（非零，方法有效）。

## 3. 设计已定义但尚未实现的能力

以下语义存在于非规范性草案（`PLATFORM-SEM-EXECUTION-MESSAGE-PROTOCOL-DRAFT.md@f7b96d5dd4ac`，L3-4 自标 "Architecture review only; not normative"；`platform-sem-v1.schema.yaml@83664b081ba1`）与协议 crate 类型（`sdks/rust/crates/idevance-sem-protocol/src/lib.rs`），运行时源码 0 命中（对照词非零）：

| 能力 | 草案定义 | 运行时证据 |
|---|---|---|
| `execution.release_status` 事件（8 态：requested/stop_fenced/termination_requested/process_exited/released/cleanup_failed/release_uncertain + stale 处置） | schema L259-297（`ReleaseStatusPayload` required：release_id, binding_epoch, runner_id, runner_key_version, boot_id, supervisor_instance_id, release_state, observed_at）；协议 crate L277 | 运行时 `release_status` 0 行 |
| `execution.unbound_release_applied`（"第六事件"：dispatch-fence 墓碑，payload 明确不含 Runner 身份/binding_epoch/process-exit 证据） | 草案 §13.10 L573-594；schema L324-336；协议 crate L281 | 运行时 0 行；受理侧仅有 `release_log` 行 |
| `dispatch_fence_id` 标识 | 协议 crate `lib.rs` L505（类型字段）+ fixtures；schema/草案 4 处 | **运行时 src 0 行**——fence 值目前不被持久化 |
| SEM→AI-PM 事件投递（callback、at-least-once、`execution_event_sequence` 每 execution 单调、ACK 带 `contiguous_through_sequence`、缺口 → `409 EVENT_SEQUENCE_GAP`、成功 ACK 不得先于 Inbox 提交） | 草案 §13.8-13.9 L549-572、§6.1 L597+ | 运行时 `callback`/`outbox`/`execution_event_sequence`/`event_sequence` 全部 0 行；无发送路径 |
| `harness.process_exited`（Runner→SEM 精确进程退出观察） | 草案 §13.5 L473-505 | 运行时 0 行 |
| AI-PM 侧释放完成消费（专门 callback 端点 + 证据投影） | 草案 §13.8 明示通用 `POST /api/v1/events` 不是该接收端 | ai-pm `outbox.rs@e00ef3caebfc` 注册的 20 个事件类型无任何 SEM 释放事件；`sem_execution.rs` port 仅 submit/get/request_release（L124-145） |
| stop 策略转发（graceful_then_force/force） | 草案 §7 L199-204 | 运行时无 Runner 通道可转发 |

## 4. 依赖 SEM 2.0 的能力（EA-2）

- **Runner 绑定通道**（WSS 派发）：`identity_ports.rs@02368f8fe2d6` L301-305 自述 "V1 的 `execution.runner_id` / `binding_epoch` 尚未写入（派发通道延期 SEM 2.0）……执行↔runner 绑定，在 V1 中不存在"；`runner_api.rs@b3d0ecbc7212` L718 恒 `binding_epoch: None`。
- 由此**在 V1 不可实现**：bound 释放受理后的一切下游（stop 转发、进程退出观察、`released` 终态、进程证据关联）——bound 受理分支（`execution_api.rs` L373-385）在当前运行时**不可达**（不存在有绑定的执行）。
- ecosystem 侧旧记录一致：2026-12-08 报告"persistent WSS deferred to SEM 2.0"。

## 5. 当前运行时无法表达的状态（汇总）

1. `release_state` 全部 8 个草案值（含终端成功 `released`、`release_uncertain`、`cleanup_failed`）——`infrastructure_state` CHECK 只有 `accepted`/`release_requested` 两态（迁移 0001 L17-18）。
2. `stale_rejected` 作为**异步事实**：当前 stale 场景只是同步 412/409 错误响应，不留持久事件，AI-PM 事后不可追溯。
3. 任何进程级证据（process_exited / containment-empty 引用）。
4. 事件排序/缺口/重放语义（`execution_event_sequence` 无生产者）。
5. dispatch fence 的持久化标识（`dispatch_fence_id` 运行时 0 行）。

## 6. 测试与 CI 证据边界

- 测试（`crates/sem-infrastructure/tests/execution_api.rs@0c6c01ec6eb7`，5 个）：`submit_is_idempotent_per_request_id`、`get_returns_snapshot_and_304`、`unbound_release_is_fenced_and_idempotent`、`unknown_execution_is_404`、`bad_signature_is_rejected_unverified`。**不覆盖**：callback 投递、终端完成、进程证据、bound 分支（无可绑定执行）。
- CI（GitHub API 只读，2026-12-13）：`73e64369` 上 4 条 run——CI 失败 + Publish SEM Protocol Contract 失败、SDKs 成功、CI 成功（失败原因未在本核查复现；中期 §8.4 归因临时密钥文件竞争）。**本核查未执行任何测试**；CI 记录只是既有运行结果。

## 7. 对 WS-2 验收条件的影响

1. 验收必须**分相**：Phase A（unbound 完成投影端到端）不依赖 SEM 2.0 可单独验收；Phase B（bound + 进程证据）绑定 SEM 2.0 与 Runner 接入（设计文档 §7）。
2. "SEM 已实现释放受理"不得被表述为"SEM 已实现 OR-03"——OR-03 的完成证据投影当前实现率为 0。
3. EA-2 的通道依赖必须写进 WS-2 验收条件与排期（已登记于 DEV-TASK-058 授权行）。

## 8. 证据局限

定向核查非全仓审计；inspected-path 之外的模块 UNKNOWN；`git grep` 零命中以字面匹配为限；草案/schema 引用为非规范性文本，不因引用升格；本报告为咨询证据，非 Owner 验收。
