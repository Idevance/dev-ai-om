# DEV-TASK-073 — 缺陷分流设计

- Task ID: `DEV-TASK-073`
- Goal: `DEV-GOAL-001`
- Type: DESIGN + DOCUMENTATION
- Status: **Completed**
- Authorization: **Authorized** — 已按授权边界完成；实现授权见 DEV-决策-011 与 DEV-TASK-077
- Last Updated: `2026-12-18`
- Owner: Idevance Owner / Project Control Session
- Execution Links: [设计候选稿 V1](../../设计/缺陷分流-设计-V1-2026-12-18.md) — Proposed；未派发给外部执行者
- Result Directory: `result/DEV-TASK-073/` — 独立设计评审完成后归档
- Related Requirements / Work Items / Milestones / WorkPackages: 前置为 DEV-TASK-071、DEV-TASK-072（候选稿独立评审均 PASS，待 Owner 验收）；`DEV-REQ-001`（Proposed）
- Source baseline: `Idevance/dev-ai-om` main @ `6b7ec97069`（2026-12-18）

## 1. Objective

产出一份 Proposed 状态的设计候选稿，回答既有设计尚未规定的三件事：

1. 对照什么判定：缺陷是任务没做到任务书、任务书转写错、还是上游条目错漏。
2. 判定结果记在哪里、记什么。
3. 判定之后走哪条既有路由（返工 / 修任务书 / 回澄清循环）。

被接受时将存在：设计候选稿、请 Owner 裁决的决策清单（OD-01 至 OD-06）、独立设计评审记录。

## 2. Scope

- 缺陷的载体与类型化缺陷引用。
- 三次对照（行为、转写、意图）与五类判定（规格缺口、规格缺陷、任务书缺陷、实现偏离、非缺陷）。
- 判定记录字段与路由。
- 与既有设计的衔接关系，以及需 Owner 裁决的决策清单。

## 3. Non-goals

- 不修改任何既有决策、计划或标准；不修改 DEV-TASK-071、DEV-TASK-072 的候选稿。
- 不设计修复执行过程（返工调度、重新分派）；不改变 Issue、Risk、Blocker 的生命周期与授权。
- 不设计部署到测试环境或发布闸门；不定义 REST、MCP、DDL、迁移、事件或 UI 实现。
- 不新增人工审批动作，不新增业务聚合。
- 不激活 DEV-TASK-010 或 DEV-TASK-011，不改动其范围或状态。
- 不声称任何运行时能力已实现。

## 4. Inputs and constraints

按 `AGENTS.md` §1.1 加载的上下文，阅读版本 `6b7ec970`：

- 认知索引与加载策略。三个认知域中没有缺陷分流对象，未检索具体 PC、KB、ProjC 对象。
- 需求与决策：DEV-决策-003（§2.2、§13.2、§25、§26、§30、§31、§32）；DEV-REQ-001（全文）。
- 相邻设计：071 候选稿（§4、§5.4、§7.3、§9）；072 候选稿（全文）。
- 计划与标准：DEV-计划-009（Phase C 至 Phase G、§8）；执行框架任务分派契约（§2.10、§2.11）；项目-控制-会话-模板。
- 治理与设计：自适应变更分析基线（§4 至 §6）；AI-协作-工作区-交互-基线-V1（§4、§5）。
- 既往审计与评审：DEV-TASK-027 领域对象审计中 Issue/Risk/Blocker 模式与授权、TaskRun/Delivery 关系完整性、评审发现与逐判据裁定表相关段落；DEV-TASK-027-后续-05（返工重派，Proposed）。

必须遵守的既有约束：

- DEV-决策-003 §32.1：不引入独立聚合；§25、§26：普通操作不新增审批步骤。
- DEV-计划-006 §6：模型判断不能直接产生通过结论（本稿作对称延伸）。
- DEV-决策-003 §32.3：判定不改写历史；纠正走显式路由。
- DEV-REQ-001 行为 3：区分已确认事实与推断。
- 协作交互基线 §4：AI 不得批准自己的 Proposal。

与相邻任务的关系：072 候选稿 §6 提供查表方法并预留了缺陷分流锚点；071 候选稿 §5.4 是规格缺陷/缺口的路由目的地。两者独立评审均已 PASS、待 Owner 验收；依赖关系见候选稿 §9 的 OD-06。DEV-TASK-010 未执行。

## 5. Deliverables

1. 设计候选稿 V1，见 Execution Links，状态 Proposed。
2. 候选稿 §9 的决策清单 OD-01 至 OD-06。
3. 设计索引、Task 登记表与状态看板的登记。

## 6. Verification baseline

- Source baseline：`Idevance/dev-ai-om` main @ `6b7ec97069`，工作区干净。
- Behavior/contract baseline：§4 所列既有约束必须保持为真；本任务不改变任何现有行为。
- Test baseline：不适用，本任务仅产出文档。替代检查有两项：候选稿与本记录内每个相对链接的目标文件存在；每条引用的章节在 `6b7ec970` 上存在。
- Coverage matrix（设计类任务）：
  - 与约束和上位权威的相容性：适用，见候选稿 §3、§6。
  - 备选方案与取舍：适用，见候选稿 §9。
  - 决策状态与未决点：适用，见候选稿 §9、§10。
  - 贯穿示例：适用，见候选稿 §7，覆盖实现偏离、规格缺口、任务书缺陷三类判定。
  - 回归、错误路径、并发、权限、构建与发布检查：不适用，没有代码或运行时变更。
- Exit criteria：§7 的 A1 至 A5 与 A8；A6、A7 在评审与裁决之后满足。
- Baseline provenance：§4 所列文档于 2026-12-18 在 `6b7ec970` 上阅读。未加载实现仓库源码；既往审计与评审只读了所列段落，属于已知未知项。

## 7. Acceptance criteria

- [x] A1 — 候选稿每一项建议都标注出处与状态，且出处文件在 `6b7ec970` 上存在。
- [x] A2 — 候选稿未引入新的人工审批动作与业务聚合，并逐条说明与 DEV-决策-003 §25、§26、§32.1 的相容性。
- [x] A3 — 判定表每类判定给出条件与路由；三次对照各自的比较物与顺序明确；机械部分与判定部分边界清楚。
- [x] A4 — 贯穿示例覆盖至少三类判定并与既有设计自洽。
- [x] A5 — 决策清单列出选项、建议与影响；未决事项与假设显式列出。
- [x] A6 — 独立设计评审完成，报告归档至 `result/DEV-TASK-073/`，评审发现已逐条处置。证据：[DEV-REVIEW-073 评审结果](../评审/DEV-REVIEW-073-缺陷分流-设计-独立-评审-结果-2026-12-18.md)，最终结论 PASS，针对 blob `b2201b44`（打磨后 `4921fc23`）。
- [x] A7 — Owner 对 OD-01 至 OD-06 逐条裁决，并记录于权威决策位置。证据：[DEV-决策-011](../决策/DEV-决策-011-缺陷分流-设计-决策.md)（2026-12-18，按建议选项）。
- [x] A8 — 未发生任何实现、协议冻结、Task 激活或对既有设计的修改。
- [x] 证据链接到确切的提交或文档。
- [x] 残余未知项、局限与后续工作已显式列出。
- [x] Owner 验收 — 2026-12-18 Owner 在讨论会话中答复"确认"，验收候选稿与 Task 结果；实现授权见 DEV-决策-011 与 DEV-TASK-077。

## 8. Dependencies and risks

- Dependencies：设计上依赖 071 候选稿（条目标识、澄清循环）与 072 候选稿（查表方法、引用规则），两者独立评审 PASS、待 Owner 验收（OD-06）。无阻塞依赖。
- Risks / blockers：
  - "实现偏离"路由依赖的重派机制修复任务（DEV-TASK-027-后续-05）仍为 Proposed。缓解：候选稿 §8 写明手工协议下的返工路径。
  - 三次对照依赖任务书版本钉住与上下文附原文（072 §7）。缓解：在候选稿 §10 列为依赖与风险。
  - 未基于实现现状（DEV-TASK-010 未执行）。缓解：实现事实只转述审计并写明源码钉住的提交。
  - 判定表可能被当作唯一真理。缓解：候选稿 §4.2 允许无引用缺陷显式登记、保留既有 Phase F 路径。
  - 主线部分文档存在链接替换缺陷。缓解：提交前核验本任务新增的全部链接。
  - 设计可能被做得过重。缓解：候选稿 §9 把每项机制交 Owner 裁决，§3 列明非目标。

## 9. Authorization boundary

- Authorized actions：在 `Idevance/dev-ai-om` 的 `main` 上创建本 Task 记录、设计候选稿及索引登记；记录 Owner 对候选稿决策清单的裁决；发起并归档独立设计评审；推送到 `origin`。均为文档类操作。
- Prohibited actions：修改既有决策、计划或标准；修改 071、072 候选稿；任何实现、schema、API、MCP、部署或发布；激活 DEV-TASK-010 或 011。
- Authorization source：Owner 在 2026-12-18 的讨论会话中对路线图下一项（缺陷分流）表示"go"（继续推进），延续 DEV-TASK-072 的授权模式（起草候选稿并以 Proposed 状态落到 `main`，附独立设计评审）。
- Stop conditions：需要修改既有决策才能继续；与 071、072 的关系需要裁决；发现与已批准设计冲突。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-18 | Project Control Session | 在 `6b7ec970` 上完成既有设计对照，确认对照方法、判定记录与路由三项没有规定 | 讨论会话记录；源基线 `6b7ec970` |
| 2026-12-18 | Project Control Session | 交付设计候选稿 V1，状态 Proposed | 见 Execution Links |
| 2026-12-18 | Project Control Session | 发起独立设计评审 DEV-REVIEW-073，目标为候选稿 blob `9138d084` | [评审请求](../评审/DEV-REVIEW-073-缺陷分流-设计-独立-评审-请求-2026-12-18.md) |
| 2026-12-18 | Idevance Owner | 对 OD-01 至 OD-06 按建议选项裁决（DEV-决策-011）；批准实现 | 讨论会话记录；[DEV-决策-011](../决策/DEV-决策-011-缺陷分流-设计-决策.md) |
| 2026-12-18 | 独立评审者，未参与写作的全新上下文，只读 | 第一轮独立设计评审完成：PASS WITH CONDITIONS，F-01（P2，唯一条件项）与 F-02 至 F-10（P3），无 P1 | [评审报告原样归档](../../../result/DEV-TASK-073/DEV-REVIEW-073-独立-设计-评审-结果-2026-12-18.md) |
| 2026-12-18 | Project Control Session | 按 F-01 至 F-10 修订候选稿，修订后 blob `b2201b44` | [评审结果记录](../评审/DEV-REVIEW-073-缺陷分流-设计-独立-评审-结果-2026-12-18.md) |

## 11. Status log

Append-only.

- 2026-12-18: Created as **In Review / Authorized（仅起草与登记）**。候选稿随本记录一并交付。作者自查认为 A1 至 A5 与 A8 已满足，这不是独立评审的结论；A6、A7 待独立评审与 Owner 裁决。授权来源见 §9。
- 2026-12-18: 发起独立设计评审 DEV-REVIEW-073，目标为候选稿 blob `9138d084`。Status 与 Authorization 不变。
- 2026-12-18: Owner 答复"按推荐执行"，对 OD-01 至 OD-06 按建议选项裁决，记录于 DEV-决策-011；A7 满足，并批准实现。候选稿验收与 Status 变更仍以 DEV-REVIEW-073 结论为前提。Status 与 Authorization 不变，仍为 **In Review / Authorized**。
- 2026-12-18: 独立设计评审第一轮结论 PASS WITH CONDITIONS（P2 一条 F-01 为唯一条件项，P3 九条，无 P1）；作者侧修订完成，修订后 blob `b2201b44`，待同评审者定向复核。Status 与 Authorization 不变。
- 2026-12-18: 同评审者定向复核判定 F-01 与 F-02 至 F-10 全部关闭，撤回第一轮链接疑点，结论最终 PASS（blob `b2201b44`）；作者按评审者建议应用两处文字打磨。A6 满足。候选稿验收待 Owner。Status 与 Authorization 不变，仍为 **In Review / Authorized**。
- 2026-12-18: Owner 答复"确认"，验收候选稿与 Task 结果；A1 至 A5、A8 与两条通用项及 Owner 验收项确认满足。Status 变更为 **Completed**。实现授权见 DEV-决策-011 与 DEV-TASK-077。

## 12. Completion / closure

在 A1 至 A8 全部满足且 Owner 验收记录在案之前，不得标记 **Completed**。本任务被取消或取代时，记录授权来源与后继任务。
