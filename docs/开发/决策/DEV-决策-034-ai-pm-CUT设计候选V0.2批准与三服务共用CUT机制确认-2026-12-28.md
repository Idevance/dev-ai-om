# DEV-决策-034 — ai-pm CUT 设计候选 V0.2 批准、三服务共用 CUT 机制确认、AMP-1 冻结与实施授权

- 决策编号：`DEV-决策-034`
- 日期：`2026-12-28`
- 状态：**OWNER CONFIRMED（D34-1…D34-5）**
- 裁决人：Idevance Project Owner
- 决策来源：
  - 会话回复一（2026-12-28，阅读 `docs/设计/CUT-创建分发与认知角色源码分析-设计候选-V0.2.md` 后）：**「那么我认为 kb/pc/projc应该使用同一套 CUT通信机制，只是pc/kb/projC对于处理cut之后处理方式不同，如果这条没有问题。我认为可以审批通过。并且一起实施」**
  - 会话回复二（2026-12-28，控制会话实施授权选项确认）：①「全量（推荐）：ai-pm WP-B+WP-C + congition WP-B SDK、WP-C ProjC、WP-E PC；WP-D 先做 KB 服务设计」；②「按 V0.2 §4 候选冻结为 AMP-1（推荐）」；③「仅分支 + Draft PR，不合并、不部署（推荐）」
- 依据：
  - `protocol/CUT-PROTOCOL-BASELINE-V1.md`（`IVP-AI-PM-COGNITION-CUT-001`，Proposed — Owner-confirmed design baseline；§2「KB, PC and ProjC are three independent authorities … A shared transport or a shared CUT does not merge these authorities」）
  - `protocol/IVP-AI-PM-PC-CUT-001.md`（Approved 0.1.1）、`protocol/IVP-AI-PM-PROJC-CUT-001.md`（Approved 0.1.0）、`protocol/IVP-AI-PM-KB-CUT-001.md`（Approved 0.1.1，DEV-决策-033 D33-1）
  - `docs/开发/决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md`、`docs/设计/CUT-客户端SDK-设计说明-V0.2.md`（设计基线已接受，D33-2）
  - `result/DEV-TASK-180/DEV-REVIEW-152-最终blob确认-2026-12-28.md`（ai-pm 候选 V0.2 最终 blob 确认 **APPROVE — FINAL BLOB CONFIRMED — PENDING OWNER APPROVAL**）

## 1. 裁决

| 编号 | 裁决 | 生效状态 / 边界 |
|---|---|---|
| D34-1 | **确认三服务共用同一套 CUT 通信机制**：KB / PC / ProjC 使用同一 CUT 行为语义（AI-PM 创建 → 人类逐条确认 → 冻结不可变 payload → 逐服务 reserve / submit → 终态回调 → 服务按需发起 Task 请求）与同一线路形状；三服务差异仅在**收到 CUT 之后的域内处理方式**（KB：知识吸收/是否成为知识文档；PC：产品认知吸收与锚点；ProjC：项目认知吸收与 `project_id`）、各自领域权威事实与各自证据字段。共享传输不合并三服务权威（CUT 基线 §2）。 | 与现有已批准协议一致，无需修改三份边界协议正文；CUT 基线仍为 Proposed（行为基线；其余线路 TBD 见 §14）；KB-CUT Q-10（是否统一共享回调端点）仍为后续跨边界议题，不阻塞实现 |
| D34-2 | **批准 `docs/设计/CUT-创建分发与认知角色源码分析-设计候选-V0.2.md`（DEV-TASK-181 WP-A）为设计基线（DESIGN BASELINE APPROVED）**。批准对象为 DEV-REVIEW-152 确认的最终候选 blob `d3490b001b8cc8a04d87899b21025d26c2e0e568`（短 `d3490b00`）；仅更新状态头、§7、§8 与索引登记，设计正文语义未改。 | 设计候选由 Draft → **已批准设计基线**（批准记录提交 `e049ac3e`；设计文件 blob `caeecebb3cdb86f5141646b28c1b352c5d24b0b9`） |
| D34-3 | **授权一起实施（范围确认）**：**ai-pm**：DEV-TASK-181 **WP-B**（CUT 领域与分发实现）+ **WP-C**（AI 团队 `project_cognition` 角色与源码分析出 CUT 草案）；**congition**：DEV-TASK-180 **WP-B**（CUT 客户端 SDK 实现）+ **WP-C**（ProjC CUT 消费实现）+ **WP-E**（PC CUT 域处理接线）；**WP-D**（KB 服务与 KB CUT 消费）本轮**只授权先做 KB 服务设计**（产出设计/接口契约并经评审；实现另行授权）。 | **生效**：可按各任务 Authorized actions 在 `Idevance/ai-pm`、`Idevance/congition` 写实现（含迁移）；受 D34-5 合入门禁、D34-4 AMP-1 冻结及既有协议守卫约束 |
| D34-4 | **AMP-1 冻结**：按设计候选 V0.2 §4 候选文本（含 AMP-MINOR 1–4 补齐）冻结为 **AMP-1 内容模型 V1**，作为 CUT payload 内容模型基线；具体条款落地到 `protocol/CUT-PROTOCOL-BASELINE-V1.md` 修订（AMP-1 条款）并登记目录。 | **生效**：三服务域内处理可按 AMP-1 实现；与已批准 PC 0.1.1 / ProjC 0.1.0 / KB 0.1.1 线路字段的差异以各协议与 AMP-1 条款为准；不改变三份边界协议既有线路语义 |
| D34-5 | **合入门禁**：实现阶段**仅允许实现分支 + Draft PR，不合并、不部署**。 | 实现与测试/CI 证据齐备后，经独立评审通过并另行报 Owner 确认，才可合并；部署始终另行授权 |

## 2. 不因本裁决改变的事项

1. **三份已批准边界协议正文不改**：`IVP-AI-PM-PC-CUT-001` 0.1.1、`IVP-AI-PM-PROJC-CUT-001` 0.1.0、`IVP-AI-PM-KB-CUT-001` 0.1.1 的线路语义不得擅改；如需变更走协议修订提案。
2. **WP-D 实现未授权**：本轮仅授权 KB 服务设计（含 CUT 消费与 KB 服务接口/租户口径等设计候选）；`kb-service` 实现、`/kb` 接收端点实现与 KB 权威仓库建立仍须另授权或 Owner GitHub 动作；KB-CUT 仍为 Approved 0.1.1（**尚未 Active**，Active 待 §13 ②–④）。
3. **ProjC 权威仓库建立前不得报告 `accepted`**（WP-C 守卫）；**KB 权威仓库建立前不得报告 `accepted`**（WP-D 设计须保留）；ProjC 锚仓库创建属 Owner GitHub 动作，不在实现授权内。
4. **不部署、不合并**（D34-5）；不操作生产数据；不预选/过滤目标认知服务；不自动确认 CUT；不跳过人类确认门；不复活旧 `kb`/`pc`/`projc` schema 与 `integration.intake_task`。
5. **AMP-1 冻结不追改设计候选 V0.2 正文**：V0.2 §4 候选文本历史保留，规范效力以协议修订后的 AMP-1 条款为准。

## 3. 落地要求（文档维护）

1. `docs/设计/CUT-创建分发与认知角色源码分析-设计候选-V0.2.md`：已更新为 DESIGN BASELINE APPROVED（D34-2），设计正文未改。
2. 同步 `docs/开发/决策/README.md`、`docs/设计/README.md`、任务文件 `DEV-TASK-181` / `DEV-TASK-180`、result README（记录本决策与实施授权）。
3. `protocol/CUT-PROTOCOL-BASELINE-V1.md`：新增 AMP-1 内容模型条款（D34-4）并更新变更历史；`protocol/README.md` / `protocol/catalog/README.md` 同步状态说明；不改三份边界协议正文。
4. 各 WP 实现按各实现仓库工作流建分支、开 Draft PR，保留测试/CI 证据；完成后提交独立评审，再报 Owner 合并。

## 4. 状态日志

- 2026-12-28: 控制会话依 Owner 会话回复登记本裁决；D34-1 确认三服务共用 CUT 通信机制；D34-2 将 ai-pm CUT 设计候选 V0.2（最终候选 blob `d3490b00`）批准为设计基线（提交 `e049ac3e`）。Actor：控制会话 / Owner。
- 2026-12-28: Owner 通过实施授权选项确认：全量（ai-pm WP-B+WP-C；congition WP-B/WP-C/WP-E；WP-D 先做 KB 服务设计）；AMP-1 按 V0.2 §4 冻结；合入门禁仅分支 + Draft PR，不合并、不部署。控制会话补记 D34-3 / D34-4 / D34-5 并同步任务、索引与协议修订。Actor：Owner / 控制会话。