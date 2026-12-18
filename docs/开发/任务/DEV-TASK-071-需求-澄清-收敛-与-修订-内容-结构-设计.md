# DEV-TASK-071 — 需求澄清收敛与修订内容结构设计

- Task ID: `DEV-TASK-071`
- Goal: `DEV-GOAL-001`
- Type: DESIGN + DOCUMENTATION
- Status: **Completed**
- Authorization: **Authorized** — 已按授权边界完成；实现授权见 DEV-决策-010 与 DEV-TASK-074
- Last Updated: `2026-12-18`
- Owner: Idevance Owner / Project Control Session
- Execution Links: [设计候选稿 V1](../../设计/需求-澄清-收敛-与-修订-内容-结构-设计-V1-2026-12-18.md) — Proposed；未派发给外部执行者
- Result Directory: [result/DEV-TASK-071/](../../../result/DEV-TASK-071/README.md) — 已归档独立设计评审的三份报告
- Related Requirements / Work Items / Milestones / WorkPackages: 与 `DEV-REQ-001`、`DEV-WI-001`（均 Proposed）相邻但范围更窄；与 `DEV-TASK-010`、`DEV-TASK-011`（均 Proposed、Not Authorized）的关系见 §4
- Source baseline: `Idevance/dev-ai-om` main @ `18552295173575a4562aaf335da25c52b0f6bf7f`（2026-12-18）

## 1. Objective

产出一份 Proposed 状态的设计候选稿，回答既有设计尚未规定的两个问题：

1. 对话澄清如何收敛，使现有的一次 Requirement 修订确认成为有效确认。
2. Requirement 修订的内容如何组织与编号，使 WorkPackage 结果标准、Task 验收标准和证据可以逐条引用。

被接受时将存在：设计候选稿、请 Owner 裁决的决策清单（OD-01 至 OD-06）、独立设计评审记录。

## 2. Scope

- 澄清条目的类型（开放问题、假设、例子、决策引用）及其状态。
- 澄清的收敛条件，表述为可机械检查的陈述。
- Requirement 修订的章节结构、条目字段和编号规则。
- 与既有设计的衔接关系，以及需 Owner 裁决的决策清单。

## 3. Non-goals

- 不修改任何既有决策、计划或标准，包括 DEV-决策-003、DEV-计划-002、005、006、009 和执行框架任务分派契约。
- 不设计标准级追溯、变更影响分析方法、缺陷对象、部署到测试服务或发布闸门；候选稿只为其预留锚点。
- 不定义 REST、MCP、DDL、迁移、事件或 UI 实现。
- 不新增人工审批闸门，不新增独立业务聚合。
- 不激活 DEV-TASK-010 或 DEV-TASK-011，不改动其范围或状态。
- 不声称任何运行时能力已实现。

## 4. Inputs and constraints

按 `AGENTS.md` §1.1 加载的上下文，阅读版本 `18552295`：

- 认知索引与加载策略：`docs/认知/README.md`、`docs/认知/加载-策略.md`。
- PC：`docs/认知/产品-认知.md`（全文）。Requirement 是独立业务域，不是认知对象；未检索具体 PC 对象。
- ProjC：`docs/认知/项目-认知.md`（开头部分）。本任务不涉及实现仓库，未检索 ProjC 对象。
- KB：`docs/认知/KB.md`（开头部分）。未发现与本设计直接相关的已发布知识文档。
- 需求与决策：DEV-REQ-001、DEV-决策-001、DEV-决策-003。
- 计划与标准：DEV-计划-002、006、009；执行框架任务分派契约（Proposed）。
- 治理基线：功能-开发-工作流；自适应变更分析基线（Proposed）。
- 协作与规范：AI-协作-工作区-交互-基线-V1；认知编写规范（Proposed）。

必须遵守的既有约束：

- DEV-决策-003 §32.1：不引入独立的 Baseline 或 Intent 聚合。
- DEV-决策-003 §25、§26：普通操作不新增审批步骤。
- DEV-决策-003 §13.3：三层验收互不级联。
- DEV-计划-002 §1：Requirement 正文以 Markdown + Git 为权威。
- 协作交互基线 §4：正式 Requirement 修订确认必须由授权人类执行。

与相邻任务的关系：DEV-TASK-010（现状调查）与 DEV-TASK-011（对话至工作模型设计）均为 Proposed、Not Authorized，010 未执行。本任务范围更窄，不依赖二者的产出，也未被二者授权；三者关系请 Owner 裁决，见候选稿 §10 的 OD-06。

## 5. Deliverables

1. 设计候选稿 V1，见 Execution Links，状态 Proposed。
2. 候选稿 §10 的决策清单 OD-01 至 OD-06。
3. 设计索引、Task 登记表与状态看板的登记。

## 6. Verification baseline

- Source baseline：`Idevance/dev-ai-om` main @ `18552295173575a4562aaf335da25c52b0f6bf7f`，工作区干净。
- Behavior/contract baseline：§4 所列既有约束必须保持为真；本任务不改变任何现有行为。
- Test baseline：不适用，本任务仅产出文档。替代检查有两项：候选稿与本记录内每个相对链接的目标文件存在；每条引用的章节在 `18552295` 上存在。
- Coverage matrix（设计类任务）：
  - 与约束和上位权威的相容性：适用，见候选稿 §8。
  - 备选方案与取舍：适用，见候选稿 §10。
  - 决策状态与未决点：适用，见候选稿 §10、§11。
  - 贯穿示例：适用，见候选稿 §9。
  - 回归、错误路径、并发、权限、构建与发布检查：不适用，没有代码或运行时变更。
- Exit criteria：§7 的 A1 至 A5 与 A8；A6、A7 在评审与裁决之后满足。
- Baseline provenance：§4 所列文档于 2026-12-18 在 `18552295` 上阅读。未加载实现仓库源码、既往评审正文与审计报告，属于已知未知项。

## 7. Acceptance criteria

- [x] A1 — 候选稿每一项建议都标注出处与状态，且出处文件在 `18552295` 上存在。
- [x] A2 — 候选稿未引入新的人工审批闸门，并逐条说明与 DEV-决策-003 §25、§26、§32.1 的相容性。
- [x] A3 — 收敛条件是可机械检查的陈述，每条给出检查对象与不满足时的处理。
- [x] A4 — 修订内容结构给出模板，并用一个贯穿示例走通。
- [x] A5 — 决策清单列出选项、建议与影响；未决事项与假设显式列出。
- [x] A6 — 独立设计评审完成，报告归档至 `result/DEV-TASK-071/`，评审发现已逐条处置。证据：[DEV-REVIEW-071 评审结果](../评审/DEV-REVIEW-071-需求-澄清-收敛-与-修订-内容-结构-设计-独立-评审-结果-2026-12-18.md)，结论 PASS，针对当前候选稿 blob `759d817b`。
- [x] A7 — Owner 对 OD-01 至 OD-06 逐条裁决，并记录于权威决策位置。证据：[DEV-决策-009](../决策/DEV-决策-009-需求-澄清-条目-与-修订-内容-结构.md)（2026-12-18）。
- [x] A8 — 未发生任何实现、协议冻结、Task 激活或对既有设计的修改。
- [x] 证据链接到确切的提交或文档。
- [x] 残余未知项、局限与后续工作已显式列出。
- [x] Owner 验收 — 2026-12-18 Owner 在讨论会话中答复"按推荐执行"，验收候选稿与 Task 结果；实现授权另见 [DEV-决策-010](../决策/DEV-决策-010-标准级追溯-与-实现-迁移-模式.md) 与 DEV-TASK-074。

## 8. Dependencies and risks

- Dependencies：无阻塞依赖。
- Risks / blockers：
  - 与 DEV-TASK-011 的范围重叠可能形成并行权威。缓解：本任务范围更窄，并显式请求裁决，见 OD-06。
  - 未基于实现现状，因为 DEV-TASK-010 未执行。缓解：候选稿不对现有能力作任何陈述。
  - 主线部分文档存在链接替换缺陷。缓解：提交前核验本任务新增的全部链接。
  - 设计可能被做得过重。缓解：候选稿 §10 把每一项机制交给 Owner 裁决，§2 列明非目标。

## 9. Authorization boundary

- Authorized actions：在 `Idevance/dev-ai-om` 的 `main` 上创建本 Task 记录、设计候选稿及索引登记；记录 Owner 对候选稿决策清单的裁决；发起并归档独立设计评审；推送到 `origin`。均为文档类操作。
- Prohibited actions：修改既有决策、计划或标准；任何实现、schema、API、MCP、部署或发布；激活 DEV-TASK-010 或 011。
- Authorization source：Owner 在 2026-12-18 的讨论会话中同意起草“澄清收敛机制”与“Requirement 内容结构”两项，并以 Proposed 状态把文档落到 `main`；随后指示先获取最新主线；同日答复“确认，按照推荐执行”，确认按建议选项裁决 OD-01 至 OD-06、安排独立设计评审并推送。
- Stop conditions：需要修改既有决策才能继续；与 DEV-TASK-011 的关系需要裁决；发现与已批准设计冲突。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-18 | Project Control Session | 完成既有设计对照，识别出澄清收敛与修订内容结构两项缺口 | 讨论会话记录；源基线 `18552295` |
| 2026-12-18 | Project Control Session | 交付设计候选稿 V1，状态 Proposed | 见 Execution Links |
| 2026-12-18 | Idevance Owner | 对 OD-01 至 OD-06 按建议选项作出裁决 | [DEV-决策-009](../决策/DEV-决策-009-需求-澄清-条目-与-修订-内容-结构.md) |
| 2026-12-18 | Project Control Session | 发起独立设计评审 DEV-REVIEW-071，目标为候选稿 blob `9f5068ea` | [评审请求](../评审/DEV-REVIEW-071-需求-澄清-收敛-与-修订-内容-结构-设计-独立-评审-请求-2026-12-18.md) |
| 2026-12-18 | 独立评审者，未参与写作的全新上下文，只读 | 第一轮独立设计评审完成：PASS WITH CONDITIONS，发现 F-01 至 F-12 | [评审报告](../../../result/DEV-TASK-071/DEV-REVIEW-071-独立-设计-评审-结果-2026-12-18.md) |
| 2026-12-18 | Project Control Session | 按 F-01 至 F-11 修订候选稿，修订后 blob `ce5c100a`；F-12 记入未决事项 | [评审结果记录](../评审/DEV-REVIEW-071-需求-澄清-收敛-与-修订-内容-结构-设计-独立-评审-结果-2026-12-18.md) |
| 2026-12-18 | 独立评审者，同一位，只读 | 定向复核修订版 blob `ce5c100a`：PASS；F-01 至 F-11 逐条关闭；新发现 F-13（P3） | [定向复核报告](../../../result/DEV-TASK-071/DEV-REVIEW-071-定向-复核-结果-2026-12-18.md) |
| 2026-12-18 | Project Control Session | 按 F-13 在 C8 中补入规则“无例子”标注所依据的条目，修订后 blob `759d817b` | [评审结果记录](../评审/DEV-REVIEW-071-需求-澄清-收敛-与-修订-内容-结构-设计-独立-评审-结果-2026-12-18.md) |
| 2026-12-18 | 独立评审者，同一位，只读 | 单点确认 F-13 已关闭、未引入新问题；当前候选稿 blob `759d817b` 结论 PASS | [F-13 修订的单点确认](../../../result/DEV-TASK-071/DEV-REVIEW-071-F13-修订-确认-2026-12-18.md) |
| 2026-12-18 | Idevance Owner | 验收候选稿与 Task 结果；批准后续实现 | 讨论会话记录；[DEV-决策-010](../决策/DEV-决策-010-标准级追溯-与-实现-迁移-模式.md) |

## 11. Status log

Append-only.

- 2026-12-18: Created as **In Review / Authorized（仅起草与登记）**。候选稿随本记录一并交付。作者自查认为 A1 至 A5 与 A8 已满足，这不是独立评审的结论；A6、A7 待独立评审与 Owner 裁决。授权来源见 §9。
- 2026-12-18: Owner 对 OD-01 至 OD-06 按建议选项作出裁决，记录于 DEV-决策-009；A7 满足。Status 与 Authorization 不变，仍为 **In Review / Authorized**。
- 2026-12-18: 发起独立设计评审 DEV-REVIEW-071，目标为候选稿 blob `9f5068ea`。Status 与 Authorization 不变。
- 2026-12-18: 独立设计评审第一轮结论 PASS WITH CONDITIONS；作者侧修订完成，修订后 blob `ce5c100a`，待同评审者定向复核。Status 与 Authorization 不变。
- 2026-12-18: 同评审者定向复核结论 PASS（blob `ce5c100a`）；F-13（P3）已按作者侧修订（blob `759d817b`），待同评审者确认。Status 与 Authorization 不变。
- 2026-12-18: 同评审者确认 F-13 关闭且未引入新问题，当前候选稿 blob `759d817b` 的独立评审结论为 PASS；A6 满足。A1 至 A5、A8 及两条通用项经独立评审核验为满足，留待 Owner 验收时确认。Status 与 Authorization 不变，仍为 **In Review / Authorized**。
- 2026-12-18: Owner 答复“按推荐执行”，验收候选稿与 Task 结果；全部验收项确认满足。Status 变更为 **Completed**。实现授权见 DEV-决策-010 与 DEV-TASK-074。

## 12. Completion / closure

在 A1 至 A8 全部满足且 Owner 验收记录在案之前，不得标记 **Completed**。本任务被取消或取代时，记录授权来源与后继任务。
