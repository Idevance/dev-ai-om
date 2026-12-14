# DEV-TASK-058 — WS-2 SEM Cleanup Relay and Release-Completion Evidence

- Task ID: `DEV-TASK-058`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW
- Status: **In Progress · Bounded specification only (Owner 2026-12-13)**
- Authorization: **Bounded specification authorized（Owner 指示，2026-12-13；2026-12-14 按 DEV-REVIEW-029 整改指示延续）**——当前仅授权 (a) OR-03 V0.1→V0.6 有界设计修订及 AI-PM callback/Inbox 逻辑契约文档；(b) SEM 运行时能力核查报告的只读证据归档/引用。Phase A/B、协议草案适用边界、`dispatch_fence_id` 持久化要求和事件序列映射已由 Owner 作出设计处置。不得修改代码、API、Schema 或迁移。**运行时前置约束（EA-2，DEV-REVIEW-027 §7）**：SEM V1 运行时从不分配 `binding_epoch`/`runner_id`（`identity_ports.rs@02368f8f` L301-305 自述"派发通道延期 SEM 2.0，执行↔Runner 绑定在 V1 中不存在"；`runner_api.rs@b3d0ecbc` L718 恒 `None`；迁移 0001 L24 "本批恒 NULL"），现有释放路径实际只走 unbound-fenced 分支（`execution_api.rs@07022357` L365-371），bound+epoch-match 分支不可达。因此 OR-03 的 **bound 释放完成谓词（release_id+binding_epoch+Runner 进程证据）在 SEM 派发/绑定通道（SEM 2.0）落地前没有运行时载体**；OR-03 设计与任何后续实现排期必须把该通道列为显式前置依赖。
- Last Updated: `2026-12-14`
- Owner: Idevance Owner (decision authority); coordinating role TBD
- Execution Links: [OR-03 V0.1](../plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.1.md)（历史提交）；[OR-03 V0.2 历史版本](../plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.2.md)（历史版本）；[OR-03 V0.6](../plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.6.md)（当前 Proposed 修订版；DEV-REVIEW-029 整改版）；[OR-03 V0.5 历史版本](../plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.5.md)（历史版本，exact blob `8ba9ff254fa43d57ab5117f4eaa3675c4ae29bbf`）；[DEV-REVIEW-029](../reviews/DEV-REVIEW-029-ws2-v0-5-ws5-v0-4-independent-review.md)（WS-2/WS-5 独立对抗性审查，CHANGES_REQUIRED）；[SEM V1 核查报告](../reports/DEV-TASK-058-sem-v1-runtime-capability-verification-2026-12-13.md)
- Result Directory: `result/DEV-TASK-058/` — create only when durable execution artifacts are produced
- Related Requirements / Work Items / Milestones / WorkPackages: `DEV-REQ-002`, `DEV-WI-002`, `DEV-TASK-013`, `DEV-TASK-014`, `DEV-PLAN-007`
- Source baseline: SEM `main@73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`; `execution_api.rs@07022357`; `execution_api` tests `0c6c01ec`; event schema draft `83664b08`; protocol draft `f7b96d5d`; D-05 draft `2fcbce88`; V1.3.1 Owner-approved exact text blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`

## 1. Objective

Implement SEM's opaque cleanup relay and authoritative bound/unbound release-completion evidence projection without transferring cleanup authorization authority from AI-PM.

## 2. Scope

- Implement transport-neutral cleanup event relay with exact correlation identifiers and durable delivery/replay semantics.
- Represent release request accepted, in progress, uncertain, terminal success and terminal failure as distinct states.
- For bound release, correlate exact release_id, execution_id and binding_epoch with authenticated Runner process/containment-empty evidence.
- For unbound release, require exact unbound_release_applied evidence correlated to dispatch_fence_id.
- Enforce durable receiver inbox before ACK, producer-scoped ordering, deduplication and conflict handling.

## 3. Non-goals

- SEM must not issue, widen, consume or decide AI-PM cleanup authorization.
- HTTP 202, transport ACK, NotFound or request acceptance must not count as release completion.
- No filesystem inspection or cleanup execution in SEM.
- No protocol/schema/code change before unified Owner confirmation of the exact WS-0 contract and separate authorization.

## 4. Inputs and constraints

- Cognition context: `docs/cognition/README.md`, `docs/cognition/loading-policy.md`, `docs/cognition/kb.md`, `docs/cognition/project-cognition.md` (ProjC), and `docs/cognition/product-cognition.md` (PC). Load relevant domain objects and target-repository ProjC evidence before execution; record exact revisions.
- Governing design: `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md` (Owner-approved exact text blob above); lifecycle design `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md`.
- Owner decisions: `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md` and `docs/dev/decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md`.
- Cross-repository baseline and evidence: `docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md`, `docs/dev/reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md`, unified response aid and component evidence matrix.
- The approved design is a target contract, not proof that current implementations satisfy it. Current platform assessment states V1.3 cleanup is NOT DEMONSTRATED.
- Current targeted source evidence: SEM release API/test implements request acceptance (HTTP 202, `release_requested`) and unbound release fencing/idempotency; the `execution.release_status` / `execution.unbound_release_applied` event family exists in non-normative draft schema/design only. No implemented callback producer/durable relay path or corresponding AI-PM release-completion consumer was observed. See [DEV-TASK-056 evidence report §§8.5 and 9](../reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md).
- V1 resource scope is Run Worktrees and Runner execution directories only. Repository caches and mirrors are excluded.
- All unknown or unsupported cases fail closed; retain the resource.

## 5. Deliverables

1. SEM relay/release state implementation and contract docs.
2. Durable replay/ordering/idempotency tests and bound/unbound release evidence tests.
3. Exact source/CI evidence and result archive.

## 6. Acceptance criteria

- [ ] WS-0 exact event and release-proof contract confirmed by the single Owner; separate implementation/schema authorization exists.
- [ ] Bound and unbound completion predicates match exact approved identities and authenticated evidence.
- [ ] Request acceptance, uncertain, stale and failure outcomes cannot satisfy completion.
- [ ] SEM remains opaque relay and does not become cleanup authorization authority.
- [ ] Exact-head integration tests and independent review pass.
- [ ] Evidence is linked to exact commits, PRs, test runs, documents or other durable artifacts.
- [ ] Residual unknowns, limitations and follow-up work are explicit.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-056; WS-1 shared contract; unified Owner confirmation of AI-PM/SEM/Runner event and release-proof semantics; separate Owner implementation authorization.
- Risks / blockers: unified Owner contract confirmation, OR-03 release-completion implementation/evidence, and authorization boundaries; see stop conditions below.

## 8. Authorization boundary

- Authorized actions（2026-12-13 Owner 指示后的当前边界）: **仅限文档规格工作 + 只读取证**——(a) OR-03 有界设计修订（当前版本 V0.6，DEV-REVIEW-029 整改版）；(b) AI-PM callback/Inbox 的逻辑职责、持久化、去重、冲突、排序、缺口、重放与 ACK 规则文档；(c) 对 SEM pinned commit 的源码能力证据引用。不得修改代码、API、Schema、迁移或任何已确认基线 blob。
- Prohibited actions: implementation, source changes, API/DB schema changes or migrations, test execution, tests that mutate filesystems, host operations, physical cleanup, protocol freeze, external notifications, agent assignment/dispatch, PR merge, release and deployment unless separately authorized in writing. R-2 Windows/Linux 平台探针不被授权（Owner 2026-12-13）。
- Authorization source: Owner statement on 2026-12-12 that V1.3/WS-0 decisions may serve as the formal implementation design baseline and that follow-up Tasks should be created; Owner decision DEV-DECISION-PACKAGE-007 §8.1 bounding this Task to OR-03 bounded design revisions (currently V0.5) and logical callback/Inbox documentation only.
- Stop conditions: No exact release correlation; process-empty evidence missing or unauthenticated; ACK conflated with completion; relay loses issuer identity; EA-2 的 SEM 派发/绑定通道依赖未在设计文档中显式化前，OR-03 设计不得宣称 bound 路径可实现。

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-12 | Coordinating assistant | Registered as Proposed / Not Authorized; no dispatch or implementation | This Task record; DEV-PLAN-007 |
| 2026-12-13 | Idevance Owner | Bounded preparation authorized: **仅 OR-03 设计 + SEM 运行时能力核查**（不修改代码/API/Schema；EA-2 登记为运行时前置约束） | DEV-TASK-056 状态日志（commit `b2097dd`）；DEV-REVIEW-027 §7 EA-2、§11 |
| 2026-12-13 | Independent review session | 有界准备交付（sem `main@73e64369` 未移动；ai-pm `master@3414acda` 重核仅 ADR 文档提交）：① [OR-03 释放完成证据投影设计 V0.1](../plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.1.md)（Proposed，含六类释放事实、bound/unbound 谓词、AI-PM 侧证据投影逻辑模型、`sem_released_at` 保持现义、Phase A/B 分期）；② [SEM V1 运行时能力核查报告](../reports/DEV-TASK-058-sem-v1-runtime-capability-verification-2026-12-13.md)（四类区分：已实现/设计未实现/依赖 SEM 2.0/运行时无法表达；`dispatch_fence_id` 运行时 0 命中；bound 分支当前不可达）；③ 谓词与消息生命周期对照表（设计文档 §6）；④ EA-2 影响（设计文档 §7）；⑤ Owner 决策项 5 条（设计文档 §9，含 Phase 分期、dispatch_fence_id 持久化授权、草案地位）。状态保持 In-bounded-preparation，不标 Completed | 本 Task 记录；reports 索引已登记 |

## 10. Status log

- 2026-12-12: Created as **Proposed / Not Authorized**. Owner approved the design baseline and requested Task registration; no implementation, test, protocol freeze or host-operation authorization was granted.
- 2026-12-12: OR-03 is Owner-approved. Legacy `sem_released_at` remains release-request disposition only; this Task must deliver distinct authoritative bound/unbound release-completion evidence before cleanup eligibility may consume it. HTTP 202, API Ok/NotFound and transport ACK are not completion proof.
- 2026-12-12: Refreshed SEM `main@73e64369`; current runtime release API and tests stop at request acceptance/`release_requested`. Release-status/unbound-applied semantics remain draft-only; callback production, durable delivery and AI-PM consumption are unimplemented in the inspected source. Task remains Proposed / Not Authorized.
- 2026-12-13: DEV-REVIEW-027（验收标准 1 证据核查，advisory PASS_WITH_FOLLOW_UP）一手证实 **EA-2 运行时前置约束**：SEM V1 运行时从不分配 `binding_epoch`/`runner_id`（`identity_ports.rs@02368f8f` L301-305；`runner_api.rs@b3d0ecbc` L718；迁移 0001 L24），现有释放只走 unbound-fenced 分支；OR-03 的 bound 完成谓词在 SEM 派发/绑定通道（SEM 2.0）落地前没有运行时载体。Owner 同日收尾指示：本 Task 授权边界改为 **Proposed · Bounded preparation authorized（仅 OR-03 设计 + SEM 运行时能力核查）**，不修改代码/API/Schema；EA-2 作为本 Task 的显式运行时前置。实现、测试执行、R-2 探针仍未授权。
- 2026-12-13: 有界准备交付完成并推送：OR-03 设计 V0.1（Proposed，待 Owner 审查）+ SEM V1 能力核查报告。关键结论：释放**受理**已实现且带 fencing/幂等（unbound 分支有测试），但 8 态 release_status、unbound_release_applied 终端事件、事件投递/排序/ACK（`execution_event_sequence`、`409 EVENT_SEQUENCE_GAP`、先提交后 ACK）在运行时全部 0 实现；`infrastructure_state` 仅 `accepted`/`release_requested` 两态；stale 场景现为同步 412/409、无持久事实；`dispatch_fence_id` 仅存在于协议 crate 类型（`lib.rs@…` L505），运行时不持久化。EA-2 使 bound 分支（`execution_api.rs@07022357` L373-385）当前不可达。Task 状态不变（Proposed · Bounded preparation authorized）；OR-03 设计的批准与任何实现均需 Owner 单独决定。
- 2026-12-13: Owner 审查 V0.1 后接受 Phase A/B 分期；确认 `dispatch_fence_id` 为 Phase A 必需设计字段但不授权 Schema/API 实现；限定 SEM Draft `f7b96d5d` §7/§13.8/§13.9/§13.10 仅作非规范性设计参考；D-05 延后 Phase B、不作机制选择；授权 AI-PM callback/Inbox 逻辑设计，不授权 endpoint/wire/DB/API 实现。处置记录见 DEV-DECISION-PACKAGE-007 §8.1。
- 2026-12-13: OR-03 V0.2 已形成，作为 Proposed 有界设计修订候选；其事件序列映射后经 2026-12-14 预审发现需进一步澄清，V0.2 保留为历史版本。Task 保持 In Progress（仅规格），未完成、未协议冻结。
- 2026-12-14: 协调方对抗性预审完成并形成 OR-03 V0.3（Proposed）：①明确 `dispatch_fence_id` 持久化不等于派发已关闭，增加派发准入线性化、全入口覆盖、已准入工作处置及迟到派发排除条件；②撤回 V0.2 将 `execution_event_sequence` 映射为 `producer_sequence` 的表述，改为 SEM execution stream 与通用 producer Inbox stream 两层独立序列、分别 watermark/gap/replay；③明确 stream 起始 watermark 和终端事件连续性证明。此为协调方预审而非独立审查；V0.3 尚待进一步有界复核。未修改代码/API/Schema/迁移，未执行测试，未协议冻结。
- 2026-12-14: 协调方对 V0.3 进行对抗性复核，提出 WS2-R1～R3；形成 V0.4 Proposed：补充可信 stream 起始 watermark 注册、fence 关闭时所有已准入派发的强制终态，以及 dispatch_fence_id incarnation 唯一性。V0.3 原文保留为历史版本。V0.4 尚待独立复核与 Owner 对精确 blob 确认；未修改代码/API/Schema/迁移，未执行测试或平台探针。
- 2026-12-14: 协调方对抗性预审发现 WS2-R4：`StartedAndIncluded` 容易被误读为进程/containment 终态。Owner 指示 `go` 后，形成 OR-03 V0.5：明确该状态只证明 dispatch admission 已纳入 release 处置闭环，不证明进程退出或 containment-empty；F5 与 V1.3.1 §4.1 gate 3 / bound F4 的 Runner 证据严格分离。V0.4 原文保留；V0.5 Proposed，待独立精确 blob 复核及 Owner 单独确认。未修改代码/API/Schema/迁移，未执行测试或平台探针。
- 2026-12-14: [DEV-REVIEW-029](../reviews/DEV-REVIEW-029-ws2-v0-5-ws5-v0-4-independent-review.md)（独立对抗性审查，exact blob `c148b9757d3a30117ca2bd7a04d3dca9c6a6c0e9`）对 WS-2 V0.5（exact blob `8ba9ff254fa43d57ab5117f4eaa3675c4ae29bbf`）判 **CHANGES_REQUIRED**（P0 0 / P1 1 / P2 6 / P3 4；跨文档另有 CD-F1 P1、CD-F3 P2、CD-F4 P3）：核心发现 WS2-F1 = §12.2/§13 仍允许已实际启动的 `StartedAndIncluded` 进入 Phase A F5，§13 的免责声明未消除逻辑漏洞。按 Owner 2026-12-14 整改指示形成 **OR-03 V0.6**（Proposed，当前唯一审查目标）：①`StartedAndIncluded` 逐出 F5 成功前提，重写 §12.2 准入终态模型（零启动方可 F5；已启动有精确绑定 ⇒ 转 bound F4；无法证实 ⇒ `release_uncertain`）；②明确 Phase A F5 仅满足 V1.3.1 §4.1 gate 2，宿主资源级 gate 3/§J.2/§J.3 独立（WS2-F7/CD-F1）；③补齐 producer stream 分区边界与双层 ACK 闭环（WS2-F2/F3）、R-13 数据库恢复单调性（WS2-F4）、`execution_stream_id` 与 sealed stream 退出路径（WS2-F5）、投影字段与终态不可逆/多 release_id 规则（WS2-F6）、跨文档消费绑定不变量（CD-F3）、Runner/Computer incarnation 元组统一（CD-F4）；④勘正引用与"若需要"矛盾、历史版本标记（WS2-F8～F11）。V0.5 原文保留（blob `8ba9ff25…`）。未修改代码/API/Schema/迁移，未执行测试、平台探针或主机操作；未协议冻结；V0.6 待独立复核与 Owner 对精确 blob 单独确认。

## 11. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied and required Owner acceptance is recorded. For WS-7, independent reviewer identity and exact reviewed commit set are mandatory.
