# DEV-TASK-180 — CUT 客户端 SDK 与 KB / ProjC CUT 消费实现（Idevance/congition）

- Task ID: `DEV-TASK-180`
- Goal: `DEV-GOAL-001`
- Type: **ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW**（分阶段；设计须经独立评审与 Owner 批准后才进入实现）
- Status: **In Progress**（WP-A 已完成；D34-3 授权 WP-B / WP-C / WP-E 实现与 WP-D 先做 KB 服务设计）
- Authorization: **Owner Authorized — WP-A 已完成；WP-B/WP-C/WP-E 实现授权 + WP-D 设计授权（[DEV-决策-034](../决策/DEV-决策-034-ai-pm-CUT设计候选V0.2批准与三服务共用CUT机制确认-2026-12-28.md) D34-3）**；全程仅实现分支 + Draft PR，不合并、不部署（D34-5）；AMP-1 已按 D34-4 冻结；WP-D 实现与 ProjC 锚仓库创建仍未授权
- Last Updated: `2026-12-28`
- Owner: Idevance Project Owner
- Target repository: [`Idevance/congition`](https://github.com/Idevance/congition)
- Governance Issue: [#73](https://github.com/Idevance/dev-ai-om/issues/73)
- Execution Links: None — not yet dispatched
- Result Directory: `result/DEV-TASK-180/`（激活后创建 README 索引）
- Related: [CUT 协议基线 V1](../../../protocol/CUT-PROTOCOL-BASELINE-V1.md)（`IVP-AI-PM-COGNITION-CUT-001`）· [IVP-AI-PM-PC-CUT-001](../../../protocol/IVP-AI-PM-PC-CUT-001.md)（**已批准 0.1.1**）· [IVP-AI-PM-PROJC-CUT-001](../../../protocol/IVP-AI-PM-PROJC-CUT-001.md)（**已批准 0.1.0**）· [KB / PC / ProjC 独立重构架构基线 V1](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) · [KB V1 服务设计基线](../../认知/KB-V1-设计-基线.md) · [DEV-TASK-136](DEV-TASK-136-PC-V1-服务实现-congition.md)（PC V1 服务实现）· [DEV-TASK-137](DEV-TASK-137-ProjC-V1-服务实现-congition.md)（ProjC V1 服务实现）· [DEV-TASK-128](DEV-TASK-128-PC-CUT-线路集成契约设计.md)（PC CUT 线路契约）· 姊妹任务 [DEV-TASK-181](DEV-TASK-181-CUT创建分发与认知角色源码分析-ai-pm.md)（ai-pm 侧 CUT 创建/分发与认知角色源码分析）
- Source baseline（2026-12-27 实读）：
  - `Idevance/congition` `main@f8b748b2f7d07122db90796da9021b016a9e2cf8`（crates = `cognition-fs` / `pc-catalog` / `pc-service` / `projc-service`；无 SDK/client crate；无 `kb-service`）
  - `Idevance/ai-pm` `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`
  - `Idevance/dev-ai-om` `main@067b4ffda41f65919aa76af1e809471461cfef7d`（登记时 HEAD）

> **Owner 方向（2026-12-27 会话记录）：**「路径应该是 ai 团队的某个角色，分析源码，生成 CUT 然后调用 congition 项目的 sdk 通知 kb/pc/projC 的服务」；「CUT 是 congition 的通信模式，就是 client 发起 cut（Cognition Update Task），用于通知 PC/KB/ProjC 需要更改了」。Owner 对「一条 congition（CUT SDK + ProjC CUT 消费 + KB 服务）+ 一条 ai-pm（CUT 创建/分发 + 认知角色源码分析出 CUT）」两线立项方案答复「同意」。

> **登记状态说明（2026-12-27）：** 本次仅登记任务契约，未收到设计派发或实现授权；保持 `Proposed / Not Authorized`。登记、Issue 创建与文档提交均不构成代码实施授权。

> **激活记录（2026-12-28）：** Owner 会话回复「授权」：任务激活，派发 WP-A 设计前置（设计候选 + 协议草案 + 独立评审请求），Governance Issue [#73](https://github.com/Idevance/dev-ai-om/issues/73)。实现（WP-B/C/D/E）不在本次授权内。

> **实施授权记录（2026-12-28，DEV-决策-034 D34-3）：** Owner 确认「一起实施」：授权 **WP-B（CUT 客户端 SDK 实现）**、**WP-C（ProjC CUT 消费实现）**、**WP-E（PC CUT 域处理接线）**实现；**WP-D（KB 服务与 KB CUT 消费）本轮只授权先做 KB 服务设计**（实现另行授权）。AMP-1 已按 D34-4 冻结（CUT 基线 §15）。**合入门禁（D34-5）：仅实现分支 + Draft PR，不合并、不部署**；WP-C 遵守 ProjC 权威仓库建立前不得报告 `accepted`；ProjC 锚仓库创建属 Owner GitHub 动作。

## 1. Objective

在 `Idevance/congition` 交付 CUT（Cognition Update Task）通信的客户端 SDK 与缺失的服务端 CUT 消费能力，使 AI-PM（或任何经授权的 client）能通过 congition 提供的 SDK 以统一方式向 **KB / PC / ProjC** 三个独立认知服务发起 CUT 通知（逐服务预留 → 提交冻结 payload → 终态回调），并补齐 ProjC / KB 侧缺失的 CUT 消费实现与 PC 侧尚未接线的域处理能力。

## 2. Current state（2026-12-27 实读核查）

- `congition/main@f8b748b` 仅 4 个 crate（`cognition-fs`、`pc-catalog`、`pc-service`、`projc-service`）：**无 CUT 客户端 SDK**，**无 `kb-service`**。
- `pc-service` 已实现 CUT 消费线：`crates/pc-service/src/cut/*`（reserve/submit 状态机、幂等、JCS + SHA-256 摘要、终态回调 outbox、Task 请求客户端），HTTP 路由 `POST /v1/cut/reservations`、`POST /v1/cut/submissions`（`crates/pc-service/src/server.rs:162-179`），依 `IVP-AI-PM-PC-CUT-001 0.1.1`；但 `CutDomainHandler` 是接缝，V1 默认让请求停留 `submitted`（`crates/pc-service/src/lib.rs` 边界声明），PC 域决策与 Markdown/Git 写入未接线。
- `projc-service` 明确**未实现 CUT 消费**（`crates/projc-service/src/lib.rs` §4「CUT consumption: not implemented here by hard gate」）；`IVP-AI-PM-PROJC-CUT-001` 已批准 0.1.0，实现须另立任务与独立授权；ProjC 锚仓库尚未创建（DEV-TASK-137 DV 裁决：随首个 CUT 消费实现立项创建，属 Owner GitHub 动作）。
- KB：`kb-service` 不存在；KB CUT 线路契约尚无协议记录（`protocol/` 仅有 CUT 基线、PC-CUT、PROJC-CUT）；`docs/认知/KB-V1-设计-基线.md` 状态为「Owner 已确认设计方向；实现契约仍待确定」。
- 因此「通知 KB/PC/ProjC 三服务」目前只有 PC 侧有可调用端点（且域处理未接线），ProjC / KB 没有，也没有任何 SDK 可调。

## 3. Scope

### WP-A（设计前置，先行）CUT 客户端 SDK 形态 + KB CUT 线路契约

1. **CUT 客户端 SDK 设计**：`congition` 内新 crate（名称/包边界在设计阶段定）的公开 API、错误模型、重试/幂等封装、回调接收与验签、`payload_digest` 校验复用（沿用 CUT 冻结摘要，不另造摘要算法）、对三服务统一抽象与各服务线路差异的取舍；SDK 不承载 CUT 生命周期权威（权威仍在 AI-PM）。
2. **KB CUT 线路集成契约草案**：复用 PC 0.1.1 / ProjC 0.1.0 形状，补齐 KB 边界线路绑定（协议草案登记 `protocol/`、独立评审、Owner 批准）。
3. 产出：设计候选 + 协议草案 → 独立评审 → Owner 批准。**批准前不进入 WP-B 实现。**

### WP-B（WP-A 批准后另授权）CUT 客户端 SDK 实现

- SDK crate 实现与契约测试（golden vectors，覆盖 PC / ProjC / KB 三服务调用形状）；不含领域决策。

### WP-C ProjC CUT 消费实现（协议 `IVP-AI-PM-PROJC-CUT-001` 已批准 0.1.0）

- `projc-service` 的 reserve / submit / 幂等 / 终态回调 outbox / Task 请求客户端 / 域决策 handler 接线，按已批准协议 0.1.0 逐条实现并测试；遵守「ProjC 权威仓库建立前不得报告 `accepted`」守卫。

### WP-D KB 服务与 KB CUT 消费（依赖 KB 服务设计与授权）

- KB 服务 V1（含 CUT 消费）在 congition 尚未建立、KB V1 实现契约待确定：先完成 KB 服务设计/协议设计，再由 Owner 决定是否由本任务承接实现（或另立实现任务）。

### WP-E PC CUT 域处理接线（协议 `IVP-AI-PM-PC-CUT-001` 已批准 0.1.1）

- 将 `pc-service` 的 `CutDomainHandler` 接上 PC 域决策与 Markdown/Git 落盘，替换默认「停留 submitted」行为；不改变已批准协议语义。

## 4. Non-goals

- 不实现 ai-pm 侧 CUT 创建 / 用户确认 / 分发工作流 / 回调接收（归 [DEV-TASK-181](DEV-TASK-181-CUT创建分发与认知角色源码分析-ai-pm.md)）；
- 不修改 `ai-pm` 仓库代码；
- 不改动 `IVP-AI-PM-PC-CUT-001 0.1.1`、`IVP-AI-PM-PROJC-CUT-001 0.1.0` 与 CUT 基线语义（如需修订走协议修订提案）；
- 不实现 AI 团队角色或源码分析逻辑；
- 不合并未授权 PR、不部署、不创建 ProjC 锚仓库远端（Owner GitHub 动作）、不写 KB/PC/ProjC 权威 Markdown/Git 事实。

## 5. Deliverables

1. WP-A：CUT 客户端 SDK 设计候选；KB CUT 线路契约草案（登记 `protocol/`）；独立评审与 Owner 批准记录。
2. WP-B/C/E 实现分支 + 测试（含对外契约测试与 golden vectors）；WP-D 的设计候选与授权记录。
3. `result/DEV-TASK-180/` 证据归档（README 索引、精确 commit、测试/CI 结果）。
4. 独立评审报告与 Owner 验收记录。

## 6. Verification baseline

- **Source baseline**：`Idevance/congition` `main@f8b748b2f7d07122db90796da9021b016a9e2cf8`（登记时实读）；激活时须重新核验并钉住当时精确 HEAD。
- **Behavior / contract baseline**：`CUT-PROTOCOL-BASELINE-V1`（Proposed 行为基线）、`IVP-AI-PM-PC-CUT-001 0.1.1`（Approved）、`IVP-AI-PM-PROJC-CUT-001 0.1.0`（Approved）；不变量：三服务独立请求 UUID、同 payload 同 digest、先持久化后 ACK、`discarded` 为正常终态、无跨服务事务/全局回滚。
- **Test baseline**：congition workspace 现有全测（`cargo test --workspace`）+ fmt + clippy 门（激活时按当时基线核实命令与 MSRV）；新增 SDK / 消费实现各自的契约测试与集成测试。
- **Coverage matrix**：正常路径 / 幂等重交 / 冲突拒绝 / 预留过期 / 回调丢失重发 / 错误码与重试 / 鉴权与权限 / 并发（同 UUID 并发提交）/ 构建与发布检查；逐项在激活时标记 Applicable 或 N/A 并给理由。
- **Exit criteria**：设计经独立评审 + Owner 批准；实现经独立评审闭环 + 双平台测试绿 + Owner 验收。
- **Baseline provenance**：2026-12-27 实读 `congition/main@f8b748b`、`ai-pm/master@05cbe10`、`dev-ai-om/main@067b4ffd`；未执行运行态验证，均为源码/文档证据。

## 7. Acceptance criteria

- [ ] CUT 客户端 SDK 契约可被独立消费方（ai-pm 侧）按文档接入，覆盖三服务预留 / 提交 / 终态回调整条线路，且有契约测试与 golden vectors 证据。
- [ ] ProjC CUT 消费实现按 `IVP-AI-PM-PROJC-CUT-001 0.1.0` 逐条对齐并通过测试（含「锚仓库建立前不得 accepted」守卫）。
- [ ] KB 边界线路契约（协议记录，经 Owner 批准）与 KB 服务/CUT 消费路线明确（实现或另立任务记录）。
- [ ] PC CUT 域处理接线完成，不再停留默认 `submitted`（或给出 Owner 接受的边界说明）。
- [ ] 独立评审完成且 BLOCKER/MAJOR 闭环；测试与 CI 证据、结果归档、任务状态同步。
- [ ] 残留未知、限制与后续工作显式记录。

## 8. Dependencies and risks

- **Dependencies**：Owner 激活授权；WP-A 设计与协议批准的业主门；[DEV-TASK-181](DEV-TASK-181-CUT创建分发与认知角色源码分析-ai-pm.md)（消费方联调）；KB V1 服务设计（WP-D 前置）；ProjC 锚仓库创建（Owner GitHub 动作，WP-C 的上线前置）。
- **Risks / blockers**：KB 服务与 KB CUT 契约尚不存在（范围最大不确定项）；跨两仓契约对齐；同一 `congition` 仓内多任务并行分支冲突；已批准协议语义不得擅改。

## 9. Authorization boundary

- **Authorized actions（2026-12-28 起，DEV-决策-034 D34-3）**：
  - dev-ai-om：WP-A 文档与治理/协议登记提交（main 直推）。
  - `Idevance/congition`：**WP-B** 实现 CUT 客户端 SDK（crate + 契约测试/golden vectors，覆盖 PC/ProjC/KB 三服务调用形状）；**WP-C** 实现 `projc-service` CUT 消费（reserve/submit/幂等/终态回调 outbox/Task 请求客户端/域决策 handler，按 ProjC-CUT 0.1.0 与 AMP-1）；**WP-E** 将 `pc-service` `CutDomainHandler` 接上 PC 域决策与 Markdown/Git 落盘（按 PC-CUT 0.1.1 与 AMP-1）；**WP-D** 仅做 KB 服务设计候选（设计/接口契约，不写实现）。
  - 实现仅通过实现分支 + Draft PR 交付，保留测试/CI 证据；不合并、不部署（D34-5）。
- **Prohibited actions**：合并任何 PR；部署/发布；操作生产数据；创建远端仓库（ProjC 锚仓库、KB 仓库属 Owner GitHub 动作）；在 ProjC/KB 权威仓库建立前报告 `accepted`；修改 `IVP-AI-PM-PC-CUT-001 0.1.1`、`IVP-AI-PM-PROJC-CUT-001 0.1.0`、`IVP-AI-PM-KB-CUT-001 0.1.1` 或 CUT 基线已批准语义（如需变更走协议修订提案）；实施 WP-D 代码。
- **Authorization source**：Owner 2026-12-28「授权」（WP-A 设计前置）；Owner 2026-12-28 实施授权选项确认（DEV-决策-034 D34-3：全量 WP-B+WP-C+WP-E，WP-D 先做 KB 服务设计；D34-4 AMP-1 冻结；D34-5 仅分支+Draft PR）。
- **Stop conditions**：发现与 CUT 基线或已批准协议语义冲突而无法在任务内消化；需要变更 Owner 已批准决定；发现涉及其他仓库写权限边界。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-27 | 控制会话 | 任务立项登记（Proposed / Not Authorized） | 本文件；dev-ai-om main 提交 |
| 2026-12-28 | 控制会话 | Owner「授权」→ 激活并进入 WP-A 设计前置（In Progress）；Governance Issue 建单 | Issue [#73](https://github.com/Idevance/dev-ai-om/issues/73)；激活登记提交 |
| 2026-12-28 | 控制会话（WP-A 设计候选稿） | WP-A 产出：CUT 客户端 SDK 设计说明 V0.1（Draft）；KB CUT 线路契约草案 `protocol/IVP-AI-PM-KB-CUT-001.md` 0.1.0（Draft）；协议目录登记与设计索引登记 | `docs/设计/CUT-客户端SDK-设计说明-V0.1.md`；`protocol/IVP-AI-PM-KB-CUT-001.md`；`protocol/catalog/README.md`；`docs/设计/README.md`；提交 `bb1c4b88` |
| 2026-12-28 | 控制会话（WP-A 自检修订 + 评审请求） | 自检修订：ai-pm 基线刷新为 `origin/master@a47db0d5`（PR #88 已合入，迁移 `0082`/`0083` 进主线，种子仍 5 个 role_key）；ProjC 无 CUT 消费注释按已批准事实补注；相对链接修正；登记独立评审请求 `DEV-REVIEW-149`（目标 blob `6da5a317` / `5b90a1d5` / `af04a5d4` @ 自检修订 `8321a948`）并建结果归档索引 | 提交：自检修订 `8321a948` + 评审请求登记提交；`docs/开发/评审/DEV-REVIEW-149-CUT-SDK与KB-CUT及ai-pm-CUT设计候选-独立评审-请求-2026-12-28.md`；`result/DEV-TASK-180/README.md`；待独立评审方执行 |
| 2026-12-28 | 控制会话（评审归档） | 独立评审报告归档：DEV-REVIEW-149 裁决 KB-CUT / SDK 为 **APPROVE WITH CHANGES**（KB 1 MAJOR + 4 MINOR；SDK 5 MINOR），ai-pm 设计候选为 CHANGES REQUIRED；作者抽验报告关键源码事实（sem rev `7f1e5c0d`、role_key CHECK、`delivery.task.project_id NOT NULL`、`0083` 归 `f4b990cc`、`pm-mcp` 0 命中）成立 | `result/DEV-TASK-180/DEV-REVIEW-149-独立评审报告-2026-12-28.md`；提交 `bccfa8d6` |
| 2026-12-28 | 控制会话（WP-A 修订轮 1） | 按评审处方出修订轮 1：KB-CUT 0.1.0→**0.1.1**（KB-MAJOR-1 `changed_paths` 改诊断字段+净化不拒 accepted；回调 400 归停止重发；补 C-29…C-33；`kb_document` canonical id；Q-2/Q-11 收敛）；SDK 设计 **V0.2**（SDK-MINOR-1…5 全部处理：依赖规则精确化、未决恢复键按操作区分、`CallbackOutcome` 类型级互斥、sem rev 更正、Q-5 关闭）；同步 protocol/catalog 与 protocol/README 陈旧事实（KB-MINOR-4）、设计索引、result 索引 | 修订提交 `2e1c2a12`（索引 `a71bb75d`）；`protocol/IVP-AI-PM-KB-CUT-001.md`（0.1.1）；`docs/设计/CUT-客户端SDK-设计说明-V0.2.md`；登记**定向复核请求 `DEV-REVIEW-150`**（目标 blob `e6f51cf8` / `100ee243` / `d7f8b56f` @ `2e1c2a12`）；待独立评审方**定向复核** + Owner 批准 |
| 2026-12-28 | 控制会话（复核归档） | 独立评审方交付 DEV-REVIEW-150 定向复核报告并归档：**KB-CUT 0.1.1 APPROVE**（KB-MAJOR-1 与 KB-MINOR-1…4 全部 CLOSED，无回归，8 项 Q 保留，建议呈 Owner 批准）；**SDK 设计 V0.2 APPROVE**（SDK-MINOR-1…5 全部 CLOSED）；ai-pm 候选 V0.2 为 CHANGES REQUIRED（不涉及本任务 KB/SDK 线路）。三目标 blob 核验一致 | `result/DEV-TASK-180/DEV-REVIEW-150-独立评审复核报告-2026-12-28.md`（blob `2b138602`）；归档提交 `03b6cef8`；复核建议非 Owner 批准、非实现授权；KB-CUT 仍为 Draft 0.1.1，待 Owner 决定是否转 Approved |
| 2026-12-28 | Owner + 控制会话（批准/接受） | **Owner 裁决（DEV-决策-033，Owner 会话回复「1. 是的」）**：D33-1 **IVP-AI-PM-KB-CUT-001 0.1.1 由 Draft 批准为 Approved**（Active 待 §13 ②–④）；D33-2 **接受 SDK 设计说明 V0.2 为设计基线**。落地：KB-CUT 状态头/§13/§15 转正（线路文字不变，新 blob `70246a3e`）；SDK V0.2 状态头/变更历史记注接受（设计正文不变，新 blob `6c19dc76`）；同步 catalog/protocol/设计索引 | [DEV-决策-033](../决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md)（blob `f3cc9732`）；提交 `102c1890`；**批准/接受 ≠ 实现授权**（WP-B/C/D/E 未授权且 WP-D/KB 服务与 `/kb` 接收仍需另行授权） |
| 2026-12-28 | 控制会话（短轮复核归档） | 独立评审方交付 **DEV-REVIEW-151** 短轮复核报告并归档（范围仅 ai-pm V0.2 判后修订、Owner 裁决登记与授权边界，不重新评审 KB-CUT 0.1.1 / SDK V0.2）：核验 KB-CUT blob `70246a3e` 与 SDK blob `6c19dc76` 未变、同批定向修订全部 CLOSED、无越界、未改变已批准 CUT 语义与 SDK 设计正文；本任务 KB-CUT 0.1.1（Approved，Active 待 §13 ②–④）与 SDK V0.2（设计基线已接受）状态不变；实现（WP-B/C/D/E）仍未授权 | `result/DEV-TASK-180/DEV-REVIEW-151-独立评审复核报告-2026-12-28.md`（blob `219542b2`）；评审钉 `e3743d3b`；归档与修正提交 `013192c7`；复核建议非 Owner 批准、非实现授权 |
| 2026-12-28 | 控制会话（DEV-REVIEW-152 归档） | 独立评审方交付 **DEV-REVIEW-152 最终 blob 确认报告**并归档（ai-pm CUT 设计候选 V0.2）：**APPROVE — ALL CHECKS PASS**；目标 blob `d3490b00` 一致、AI-MINOR-151-1 闭环、无授权边界回归；本任务 KB-CUT 0.1.1（Approved，Active 待 §13 ②–④）与 SDK V0.2（设计基线已接受）文件未变；实现（WP-B/C/D/E）仍未授权 | `result/DEV-TASK-180/DEV-REVIEW-152-最终blob确认-2026-12-28.md`（blob `721fa13e`）；归档提交 `dbd67edd`；非 Owner 批准、非实现授权；ai-pm V0.2 待 Owner 正式批准 |
| 2026-12-28 | Owner + 控制会话（设计批准 + 实施授权） | **DEV-决策-034**：D34-1 确认三服务共用同一套 CUT 通信机制、差异仅在域内处理；D34-2 批准 ai-pm CUT 设计候选 V0.2 为设计基线（与 SDK V0.2、KB-CUT 0.1.1 同批）；D34-3 授权一起实施：本任务 **WP-B SDK + WP-C ProjC + WP-E PC** 实现，**WP-D 先做 KB 服务设计**（实现另授权）；D34-4 AMP-1 按 V0.2 §4 冻结（CUT 基线 §15）；D34-5 仅实现分支 + Draft PR，不合并、不部署 | [DEV-决策-034](../决策/DEV-决策-034-ai-pm-CUT设计候选V0.2批准与三服务共用CUT机制确认-2026-12-28.md)；`protocol/CUT-PROTOCOL-BASELINE-V1.md` §15（AMP-1 V1.0）；本任务授权边界已更新；**不合并、不部署** |

## 11. Status log

- 2026-12-27: Created as **Proposed / Not Authorized**。Owner 同意两线立项（congition / ai-pm），仅登记任务契约，未授权执行。Actor：控制会话。
- 2026-12-28: **In Progress（WP-A 设计前置）**。Owner「授权」激活任务并授权 WP-A 设计候选产出；实现（WP-B/C/D/E）未授权。Actor：控制会话 / Owner。
- 2026-12-28: WP-A 设计候选已产出（SDK 设计说明 V0.1 + KB-CUT Draft 0.1.0），完成作者自检修订并登记**独立评审请求 DEV-REVIEW-149**（目标 blob `6da5a317` / `5b90a1d5` / `af04a5d4`，钉定于自检修订提交 `8321a948`）；待独立评审报告 → 按结论修订 → 报 Owner 批准。Actor：控制会话。
- 2026-12-28: DEV-REVIEW-150 定向复核报告归档：**KB-CUT Draft 0.1.1 与 SDK 设计 V0.2 获独立复核建议 APPROVE**（首轮发现全部 CLOSED，无回归）；随后 **Owner 批准（DEV-决策-033 D33-1/D33-2）**：**KB-CUT 0.1.1 → Approved（Active 待 §13 ②–④）、SDK 设计 V0.2 → DESIGN BASELINE ACCEPTED**（提交 `102c1890`）；**实现（WP-B/C/D/E）仍未授权**。Actor：控制会话 / Owner。
- 2026-12-28: **DEV-REVIEW-151 短轮复核报告归档**：范围仅 ai-pm V0.2 判后修订、Owner 裁决登记与授权边界；确认 KB-CUT 0.1.1（blob `70246a3e`）与 SDK V0.2（blob `6c19dc76`）未变、无越界、未改写已批准语义；KB-CUT 仍 **Approved 0.1.1（Active 待 §13 ②–④）**、SDK 仍 **DESIGN BASELINE ACCEPTED**；**实现仍未授权**。Actor：控制会话。
- 2026-12-28: **DEV-REVIEW-152 最终 blob 确认报告归档：APPROVE**（ai-pm CUT 设计候选 V0.2 最终 blob `d3490b00` 确认通过，无边界回归）；本任务 KB-CUT 0.1.1 与 SDK V0.2 文件未变、状态不变（Approved 0.1.1 / DESIGN BASELINE ACCEPTED）；**所有实现（WP-B/C/D/E）仍未授权**。Actor：控制会话。
- 2026-12-28: **Owner 裁决 DEV-决策-034**：D34-1 确认三服务共用同一套 CUT 通信机制、差异仅在域内处理；D34-3 授权一起实施——本任务 **WP-B（SDK）+ WP-C（ProjC 消费）+ WP-E（PC 接线）实现授权**、**WP-D 仅授权先做 KB 服务设计**（实现另授权）；D34-4 AMP-1 按 V0.2 §4 冻结（CUT 基线 §15）；D34-5 仅分支 + Draft PR，不合并、不部署。Actor：Owner / 控制会话。

## 12. Completion / closure

实现经独立评审闭环 + 测试/CI 证据 + Owner 验收后标记 Completed；任何代码实现须在 Owner 明确授权并（如适用）相关协议批准后开始。