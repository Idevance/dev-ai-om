# DEV-决策-034 — ai-pm CUT 设计候选 V0.2 批准为设计基线、三服务共用 CUT 通信机制确认与实施授权范围待定

- 决策编号：`DEV-决策-034`
- 日期：`2026-12-28`
- 状态：**OWNER CONFIRMED（D34-1 / D34-2）**；D34-3 实施授权范围待 Owner 确认，不构成本记录下的实现授权
- 裁决人：Idevance Project Owner
- 决策来源：Owner 在项目控制会话（2026-12-28，阅读 `docs/设计/CUT-创建分发与认知角色源码分析-设计候选-V0.2.md` 后）回复：**「那么我认为 kb/pc/projc应该使用同一套 CUT通信机制，只是pc/kb/projC对于处理cut之后处理方式不同，如果这条没有问题。我认为可以审批通过。并且一起实施」**
- 依据：
  - `protocol/CUT-PROTOCOL-BASELINE-V1.md`（`IVP-AI-PM-COGNITION-CUT-001`，Proposed — Owner-confirmed design baseline；§2「KB, PC and ProjC are three independent authorities … A shared transport or a shared CUT does not merge these authorities」）
  - `protocol/IVP-AI-PM-PC-CUT-001.md`（Approved 0.1.1）、`protocol/IVP-AI-PM-PROJC-CUT-001.md`（Approved 0.1.0）、`protocol/IVP-AI-PM-KB-CUT-001.md`（Approved 0.1.1，DEV-决策-033 D33-1）
  - `docs/开发/决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md`、`docs/设计/CUT-客户端SDK-设计说明-V0.2.md`（设计基线已接受，D33-2）
  - `result/DEV-TASK-180/DEV-REVIEW-152-最终blob确认-2026-12-28.md`（ai-pm 候选 V0.2 最终 blob 确认 **APPROVE — FINAL BLOB CONFIRMED — PENDING OWNER APPROVAL**）

## 1. 裁决

| 编号 | 裁决 | 生效状态 / 边界 |
|---|---|---|
| D34-1 | **确认三服务共用同一套 CUT 通信机制**：KB / PC / ProjC 使用同一 CUT 行为语义（AI-PM 创建 → 人类逐条确认 → 冻结不可变 payload → 逐服务 reserve / submit → 终态回调 → 服务按需发起 Task 请求）与同一线路形状；三服务差异仅在**收到 CUT 之后的域内处理方式**（KB：知识吸收/是否成为知识文档；PC：产品认知吸收与锚点；ProjC：项目认知吸收与 `project_id`）、各自领域权威事实与各自证据字段。共享传输不合并三服务权威（CUT 基线 §2）。 | 与现有已批准协议一致，无需修改协议正文；CUT 基线仍为 Proposed（行为基线，线路细节由各边界协议及 TBD 承载）；KB-CUT Q-10（是否统一共享回调端点）仍为后续跨边界议题，不阻塞实现 |
| D34-2 | **批准 `docs/设计/CUT-创建分发与认知角色源码分析-设计候选-V0.2.md`（DEV-TASK-181 WP-A）为设计基线（DESIGN BASELINE APPROVED）**。批准对象为 DEV-REVIEW-152 确认的最终候选 blob `d3490b001b8cc8a04d87899b21025d26c2e0e568`（短 `d3490b00`）；本次仅更新状态头、§7、§8 变更历史与索引登记，不改设计正文语义（守卫、§2.5、§3.2、§4 AMP-1 候选等均保持原文）。 | 设计候选由 Draft → **已批准设计基线**（批准记录提交后 blob 变化属状态登记，见 result 索引）；**批准本身不构成实现授权**（WP-B/WP-C 须由单独实施授权，见 D34-3） |
| D34-3 | **原则同意「一起实施」**，但精确的实施授权范围、执行顺序、AMP-1 处置与合入门禁尚待 Owner 按控制会话提出的选项确认后另记（建议方向：ai-pm WP-B + WP-C、congition WP-B SDK + WP-C ProjC 消费 + WP-E PC 接线；WP-D KB 服务先补设计与协议确认后再授权实现）。 | **未生效**：在 Owner 确认并登记实施授权前，任何实现仓库的代码/迁移/分支/PR/合并/部署仍不得启动 |

## 2. 不因本裁决改变的事项

1. **AMP-1（CUT payload 内容模型）仍未冻结**：V0.2 §4 候选文本不因本裁决自动成为已批准协议字段；三服务域内处理前须走 CUT 基线修订/AMP-1 冻结流程（或 Owner 另行明确按候选冻结的路径）。
2. **WP-D（KB 服务与 KB CUT 消费）仍依赖 KB 服务设计与授权**：`kb-service` 尚未建立；KB-CUT §13 ②–④（KB 服务设计与实现、AI-PM 侧 `/kb` 接收实现、双边符合性验证、Owner 验收）未完成；KB-CUT 仍为 Approved 0.1.1，**尚未 Active**。
3. **ProjC 锚仓库创建**属 Owner GitHub 动作；ProjC 权威仓库建立前不得报告 `accepted`（WP-C 守卫）。
4. **未授权**：任何仓库的部署、生产数据操作、合并未评审 PR、修改已批准协议语义（PC 0.1.1 / ProjC 0.1.0 / KB 0.1.1）或复活旧 `kb`/`pc`/`projc` schema 与 `integration.intake_task`。
5. **CUT 基线仍为 Proposed**：其行为语义已由本裁决与 D33 系列确认；若实施中发现基线文字需要补齐（如 AMP-1 冻结、共享回调端点），按协议修订提案处理，不私自改写。

## 3. 落地要求（文档维护）

1. `docs/设计/CUT-创建分发与认知角色源码分析-设计候选-V0.2.md`：状态头与 §7 更新为已批准设计基线（引用本决策 D34-2）；§8 变更历史追加批准行；设计正文不改。
2. 同步 `docs/开发/决策/README.md`、`docs/设计/README.md`、`docs/开发/任务/DEV-TASK-181-…`、`result/DEV-TASK-181/README.md`（及 `result/DEV-TASK-180/README.md` 中相关引用，如涉及）。
3. 实施授权落地时另立决策或在 §4 状态日志追加（D34-3 确认后）。

## 4. 状态日志

- 2026-12-28: 控制会话依 Owner 会话回复登记本裁决；D34-1 确认三服务共用 CUT 通信机制（与现有协议一致）；D34-2 将 ai-pm CUT 设计候选 V0.2（最终候选 blob `d3490b00`）批准为设计基线；D34-3 原则同意一起实施，实施授权范围/AMP-1 处置待 Owner 确认。Actor：控制会话 / Owner。