# DEV-PLAN-007 — WS-2 OR-03 释放完成证据投影设计 V0.1

- Date: 2026-12-13
- Parent: [DEV-PLAN-007 Runner Cleanup Implementation Decomposition](./DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)（WS-2 / [DEV-TASK-058](../tasks/DEV-TASK-058-ws2-sem-cleanup-relay-release-evidence.md)）
- Status: **Proposed 有界准备交付物 · 待 Owner 审查 · 非实现授权 · 未协议冻结**
- Authorization: Owner 2026-12-13 有界准备指示（DEV-TASK-056 状态日志；DEV-TASK-058 授权边界）：仅 OR-03 设计 + SEM 运行时能力核查。本文档只做设计定义，不修改代码、API、Schema、迁移，不冻结任何 wire 协议。
- Governing decisions: [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) §2 OR-03（Owner 批准语义，本文不得变更）；已确认契约 [V0.3](./DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md)（精确 blob `e16dd376…`，§9 OR-03 引用、§6 Inbox/排序规则）；[V1.3.1](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md)（blob `f96b8b4f…`，§4.1 gate 2）
- Evidence baseline: `Idevance/sem main@73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`（2026-12-13 `git ls-remote` 复核，与 2026-12-12 中期对账一致）；`Idevance/ai-pm master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9`（较 `515e2d1c` 仅新增 ADR-IDE-001 批准记录文档提交，相关源码 blob 未变，见配套核查报告 §2）
- Companion report: [SEM V1 运行时能力核查报告](../reports/DEV-TASK-058-sem-v1-runtime-capability-verification-2026-12-13.md)（含 bound/unbound 谓词与消息生命周期对照表、EA-2 影响分析）
- 输入: [WS-0 响应材料 §3 释放证明谓词](./DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md)、SEM 协议草案 `PLATFORM-SEM-EXECUTION-MESSAGE-PROTOCOL-DRAFT.md@f7b96d5d`（Draft 0.2，自标 "Architecture review only; not normative"）、SEM JSON Schema 草案 `platform-sem-v1.schema.yaml@83664b08`、D-05 附件 `2fcbce88`（DRAFT / CHALLENGE — NOT RATIFIED）、[DEV-REVIEW-027](../reviews/DEV-REVIEW-027-dev-task-056-acceptance-evidence-audit.md) §7 EA-2

## 1. 目的与边界

OR-03（Owner 已批准）要求：保留 legacy `sem_released_at` 的 Platform 释放请求处置语义不变；另建一条独立的权威 SEM 释放完成证据投影。本文给出该投影的设计（数据模型、谓词、生命周期、排序与 ACK 规则），供 Owner 审查；实现、Schema 迁移与 wire 冻结均不在本设计内，需各自单独授权。

本文不改变 OR-01…OR-09 语义，不触碰 V0.2/V0.3/V1.3.1 已确认文本；所有引用以精确 blob 为准。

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
| `sem_event_id` / `sem_event_sequence` | SEM 事件 envelope | 排序与去重 |
| `sem_event_digest` | 事件规范摘要 | 冲突检测（同 ID 异 digest = 冲突，安全审计事件） |
| `runner_evidence_ref/digest` | bound 时 Runner 证明引用 | 可空；unbound 恒空 |
| `received_at` + Inbox 提交引用 | AI-PM | 先提交后 ACK 的持久化凭证 |
| `outcome` | AI-PM | `release_completed` / `release_failed` / `release_uncertain` |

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

## 9. 需要 Owner 决策 / 后续协议修订的事项（交付物 5）

1. **Phase A/B 分期验收方案**是否接受（§7.3）——影响 WS-2 验收条件写法与排期。
2. **`dispatch_fence_id` 的运行时持久化**：unbound 分支实现时 SEM 需新增持久化 fence 标识（现仅协议类型层存在）——属 Schema/API 变更，需单独实现授权。
3. **SEM 协议草案地位**：草案自标 "Architecture review only; not normative"（L3-4）且 §11 留有 open review questions；若以草案 §7/§13.8-13.10 作为 Phase A 实现底稿，建议 Owner 明确"草案哪些节在本项目内视为可实现基线"，避免把非规范文本当规范执行。
4. **D-05 附件**（DRAFT / CHALLENGE — NOT RATIFIED，Linux+systemd ≥250 限定）与 bound 路径的进程退出证明机制选择：Phase B 前需与 WS-3/WS-4 平台能力规格合并决策。
5. **AI-PM 释放完成事件的 Inbox 端点**：协议草案 §13.8 明确"通用 `POST /api/v1/events` 不是该 callback 接收端"——callback 端点与 AI-PM Inbox 表设计属 WS-1/WS-2 实现设计，需单独授权。

## 10. 证据局限

本设计基于对 sem `main@73e64369` 与 ai-pm `master@3414acda` 的定向只读取证（精确文件/blob/行号见配套核查报告）；非全仓审计；未执行任何测试、探针或主机操作；草案/schema 引用以 `f7b96d5d`/`83664b08` blob 为准，两者均为非规范性草案，其内容不因被本设计引用而升格为规范。
