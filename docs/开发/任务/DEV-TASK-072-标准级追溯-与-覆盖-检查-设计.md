# DEV-TASK-072 — 标准级追溯与覆盖检查设计

- Task ID: `DEV-TASK-072`
- Goal: `DEV-GOAL-001`
- Type: DESIGN + DOCUMENTATION
- Status: **Completed**
- Authorization: **Authorized** — 已按授权边界完成；实现授权见 DEV-决策-010 与 DEV-TASK-076
- Last Updated: `2026-12-18`
- Owner: Idevance Owner / Project Control Session
- Execution Links: [设计候选稿 V1](../../设计/标准级追溯-与-覆盖-检查-设计-V1-2026-12-18.md) — Proposed；未派发给外部执行者
- Result Directory: `result/DEV-TASK-072/` — 独立设计评审完成后归档
- Related Requirements / Work Items / Milestones / WorkPackages: 前置为 DEV-TASK-071（候选稿待 Owner 验收）；与 `DEV-REQ-001`、`DEV-WI-001`（均 Proposed）相邻但范围更窄；与 DEV-TASK-010、DEV-TASK-011（均 Proposed、Not Authorized）的关系不变
- Source baseline: `Idevance/dev-ai-om` main @ `d4e31a9b065a108f2ff7bb8187c6dc76ca2e4506`（2026-12-18）

## 1. Objective

产出一份 Proposed 状态的设计候选稿，回答既有设计尚未规定的三个问题：

1. 哪一条 WorkPackage 结果标准交付哪一条 Requirement 验收标准，哪一条 Task 验收标准交付哪一条结果标准。
2. 用什么机械检查确认每条验收标准都有交付方，并落到 Task 和证据。
3. 上游变化之后，按什么方法查出受影响的对象，使 DEV-决策-003 §32.3 第 5 条的有界影响分析有表可查。

被接受时将存在：设计候选稿、请 Owner 裁决的决策清单（OD-01 至 OD-07）、独立设计评审记录。

## 2. Scope

- 三种指向（上游指向、分解指向、交付指向）及其规则。
- 一条验收标准的交付状态，作为派生的只读模型。
- 五项机械检查（TR1 至 TR5）及其执行时机与不满足时的处理。
- 按编号查影响的步骤与影响清单。
- 任务书与交付报告如何使用编号。
- 与既有设计的衔接关系，以及需 Owner 裁决的决策清单。

## 3. Non-goals

- 不修改任何既有决策、计划或标准，包括 DEV-决策-003、DEV-决策-009、DEV-计划-002、006、009、执行框架任务分派契约和 S04 Task Plan UI 治理设计。
- 不修改 [DEV-TASK-071](DEV-TASK-071-需求-澄清-收敛-与-修订-内容-结构-设计.md) 的候选稿；对它的修订建议（候选稿 §11 的 U-1）只作为未决事项提出。
- 不设计缺陷分流方法、部署到测试服务或发布闸门；不包含 Milestone 验收标准的上游指向。
- 不定义 REST、MCP、DDL、迁移、事件或 UI 实现。
- 不新增人工审批动作，不新增独立业务聚合。
- 不激活 DEV-TASK-010 或 DEV-TASK-011，不改动其范围或状态。
- 不声称任何运行时能力已实现。

## 4. Inputs and constraints

按 `AGENTS.md` §1.1 加载的上下文，阅读版本 `d4e31a9b`：

- 认知索引与加载策略：`docs/认知/README.md`、`docs/认知/加载-策略.md`。三个认知域中没有与判据级追溯相关的对象，未检索具体 PC、KB、ProjC 对象。
- 需求与决策：DEV-决策-003（§2.2 至 §2.4、§3、§5、§13.1 至 §13.3、§13.7、§17、§25、§26、§30 至 §32）；DEV-决策-009。
- 相邻设计：DEV-TASK-071 的设计候选稿（全文）。
- 计划与标准：DEV-计划-002（§1、§4、§5 开头、§9、§10）；DEV-计划-006（§1、§2、§3.3 至 §4.2、§6 至 §12、§14）；DEV-计划-009（Phase C 至 Phase G、§5 至 §8）；执行框架任务分派契约（§2.7 至 §4；Proposed）；项目-控制-会话-模板。
- 治理与设计：自适应变更分析基线（全文；Proposed）；S04 Task Plan UI 治理设计 V1（状态行、§1、§3.1、§3.2、§4.1、§4.2、§5、§6）。
- 既往审计与评审：[DEV-TASK-027 领域对象审计](DEV-TASK-027-领域-对象-审计.md)中与 WorkPackage 实现存在性、Requirement 验收标准、Task 与 Requirement 修订关系、TaskPlan 来源快照、影响读取有关的段落；[DEV-REVIEW-015 TaskPlan 当前基线评审](../评审/DEV-REVIEW-015-dev-task-027-任务计划-当前-基线-独立-评审-结果-2026-12-14.md)；[DEV-REVIEW-015 工作项实例化评审](../评审/DEV-REVIEW-015-dev-task-027-任务计划-工作-项-实例化-独立-评审-结果-2026-12-14.md)。三份文件由只读代理通读并提取，所引段落的原文已由作者核对。

必须遵守的既有约束：

- DEV-决策-003 §32.1、§13.2 第 1 条：不引入独立的 Baseline 或 Intent 聚合；关系是一等、类型化的 Delivery 记录。
- DEV-决策-003 §25、§26：普通操作不新增审批步骤。
- DEV-决策-003 §13.3：三层验收互不级联。
- DEV-决策-003 §17.2、§32.3 第 3、4 条：链接钉住确切的已批准修订；新修订不静默改写在途或已完成工作的依据。
- DEV-决策-003 §30、§31：空的必需集合不能被解释为已满足。
- DEV-计划-006 §6：模型判断不能直接产生通过的结论。
- DEV-计划-002 §1、§3.3：Requirement 与 WorkPackage 正文以 Markdown + Git 为权威。

与相邻任务的关系：本稿使用 DEV-TASK-071 候选稿定义的条目标识。该候选稿的设计方向已由 DEV-决策-009 确认，候选稿仍待 Owner 验收；依赖关系请 Owner 裁决，见候选稿 §10 的 OD-07。DEV-TASK-010（现状调查）与 DEV-TASK-011（对话至工作模型设计）均为 Proposed、Not Authorized，010 未执行。

## 5. Deliverables

1. 设计候选稿 V1，见 Execution Links，状态 Proposed。
2. 候选稿 §10 的决策清单 OD-01 至 OD-07。
3. 设计索引、Task 登记表与状态看板的登记。

## 6. Verification baseline

- Source baseline：`Idevance/dev-ai-om` main @ `d4e31a9b065a108f2ff7bb8187c6dc76ca2e4506`，工作区干净。
- Behavior/contract baseline：§4 所列既有约束必须保持为真；本任务不改变任何现有行为。
- Test baseline：不适用，本任务仅产出文档。替代检查有两项：候选稿与本记录内每个相对链接的目标文件存在；每条引用的章节在 `d4e31a9b` 上存在。
- Coverage matrix（设计类任务）：
  - 与约束和上位权威的相容性：适用，见候选稿 §3、§8。
  - 备选方案与取舍：适用，见候选稿 §10。
  - 决策状态与未决点：适用，见候选稿 §10、§11。
  - 贯穿示例：适用，见候选稿 §9，覆盖上游变更和缺陷报告两种查表输入。
  - 回归、错误路径、并发、权限、构建与发布检查：不适用，没有代码或运行时变更。
- Exit criteria：§7 的 A1 至 A5 与 A8；A6、A7 在评审与裁决之后满足。
- Baseline provenance：§4 所列文档于 2026-12-18 在 `d4e31a9b` 上阅读。未加载实现仓库源码；既往审计与评审只读了所列段落，属于已知未知项。

## 7. Acceptance criteria

- [x] A1 — 候选稿每一项建议都标注出处与状态，且出处文件在 `d4e31a9b` 上存在。
- [x] A2 — 候选稿未引入新的人工审批动作，并逐条说明与 DEV-决策-003 §13.3、§25、§26、§32.1、§32.3 的相容性。
- [x] A3 — 每项机械检查都给出检查对象、执行时机与不满足时的处理，并且是对类型化记录的集合运算。
- [x] A4 — 指向模型与查表步骤用一个贯穿示例走通，示例覆盖上游变更和缺陷报告两种输入。
- [x] A5 — 决策清单列出选项、建议与影响；未决事项与假设显式列出，其中包含对 DEV-TASK-071 候选稿的修订建议。
- [x] A6 — 独立设计评审完成，报告归档至 `result/DEV-TASK-072/`，评审发现已逐条处置。证据：[DEV-REVIEW-072 评审结果](../评审/DEV-REVIEW-072-标准级追溯-与-覆盖-检查-设计-独立-评审-结果-2026-12-18.md)，结论 PASS，针对当前候选稿 blob `54e84b91`。
- [x] A7 — Owner 对 OD-01 至 OD-07 逐条裁决，并记录于权威决策位置。证据：[DEV-决策-010](../决策/DEV-决策-010-标准级追溯-与-实现-迁移-模式.md)（2026-12-18）。
- [x] A8 — 未发生任何实现、协议冻结、Task 激活或对既有设计的修改。
- [x] 证据链接到确切的提交或文档。
- [x] 残余未知项、局限与后续工作已显式列出。
- [x] Owner 验收 — 2026-12-18 Owner 在讨论会话中答复"按推荐执行"，验收候选稿与 Task 结果；实现授权见 DEV-决策-010 与 DEV-TASK-075/076。

## 8. Dependencies and risks

- Dependencies：设计上依赖 DEV-TASK-071 候选稿的条目标识（OD-07）；没有阻塞依赖。
- Risks / blockers：
  - TR1、TR2 与两种指向依赖尚未实现的 WorkPackage 模型。缓解：候选稿 §5、§11 明确写出，不声称有落点。
  - 候选稿对已批准的 DEV-计划-002 提出一项扩展（`criterion_key` 跨修订稳定）。缓解：作为 OD-02 交 Owner 裁决，本任务不改动该计划。
  - 与 DEV-TASK-071 候选稿存在依赖，而该候选稿仍在 Owner 验收中。缓解：OD-07 请 Owner 裁决；本稿保持 Proposed。
  - 未基于实现现状，因为 DEV-TASK-010 未执行。缓解：实现事实只转述既往审计，并写明源码钉住的提交。
  - 主线部分文档存在链接替换缺陷。缓解：提交前核验本任务新增的全部链接。
  - 设计可能被做得过重。缓解：候选稿 §10 把每一项机制交给 Owner 裁决，§2 列明非目标。

## 9. Authorization boundary

- Authorized actions：在 `Idevance/dev-ai-om` 的 `main` 上创建本 Task 记录、设计候选稿及索引登记；记录 Owner 对候选稿决策清单的裁决；发起并归档独立设计评审；推送到 `origin`。均为文档类操作。
- Prohibited actions：修改既有决策、计划或标准；修改 DEV-TASK-071 候选稿；任何实现、schema、API、MCP、部署或发布；激活 DEV-TASK-010 或 011。
- Authorization source：Owner 在 2026-12-18 的讨论会话中，对“下一项是标准级追溯……要继续做这一项吗”答复“明白，那么继续推进”，并在看到包含提交与推送的工作计划后指示继续；同意按 DEV-TASK-071 的做法起草本项设计候选稿并以 Proposed 状态落到 `main`。
- Stop conditions：需要修改既有决策才能继续；与 DEV-TASK-071 的关系需要裁决；发现与已批准设计冲突。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-18 | Project Control Session | 在 `d4e31a9b` 上完成既有设计与既往审计的对照，确认判据级追溯、机械覆盖检查和按编号查影响三项没有规定 | 讨论会话记录；源基线 `d4e31a9b` |
| 2026-12-18 | Project Control Session | 交付设计候选稿 V1，状态 Proposed | 见 Execution Links |
| 2026-12-18 | Project Control Session | 发起独立设计评审 DEV-REVIEW-072，目标为候选稿 blob `8216aa5e` | [评审请求](../评审/DEV-REVIEW-072-标准级追溯-与-覆盖-检查-设计-独立-评审-请求-2026-12-18.md) |
| 2026-12-18 | 独立评审者，未参与写作的全新上下文，只读 | 第一轮独立设计评审完成：PASS WITH CONDITIONS，发现 F-01 至 F-09（P2 两条，P3 七条），无 P1；出处核验与过度设计评估通过 | [评审报告原样归档](../../../result/DEV-TASK-072/DEV-REVIEW-072-独立-设计-评审-结果-2026-12-18.md) |
| 2026-12-18 | Project Control Session | 按 F-01 至 F-09 修订候选稿，修订后 blob `3c246345` | [评审结果记录](../评审/DEV-REVIEW-072-标准级追溯-与-覆盖-检查-设计-独立-评审-结果-2026-12-18.md) |
| 2026-12-18 | 独立评审者，同一位，只读 | 定向复核修订版 blob `3c246345`：F-01、F-02 与 F-04 至 F-09 关闭；F-03 两处残留、新发现 NEW-1（P3），结论 REVISE（窄域） | [定向复核报告](../../../result/DEV-TASK-072/DEV-REVIEW-072-定向-复核-结果-2026-12-18.md) |
| 2026-12-18 | Project Control Session | 处置 F-03 残留与 NEW-1，修订后 blob `54e84b91` | [评审结果记录](../评审/DEV-REVIEW-072-标准级追溯-与-覆盖-检查-设计-独立-评审-结果-2026-12-18.md) |
| 2026-12-18 | 独立评审者，同一位，只读 | 单点确认 F-03 与 NEW-1 已关闭、未引入新问题；当前候选稿 blob `54e84b91` 结论 **PASS** | [最终确认](../../../result/DEV-TASK-072/DEV-REVIEW-072-最终-确认-2026-12-18.md) |
| 2026-12-18 | Idevance Owner | 对 OD-01 至 OD-07 按建议选项裁决（DEV-决策-010）；验收候选稿与 Task 结果；批准实现 | 讨论会话记录；[DEV-决策-010](../决策/DEV-决策-010-标准级追溯-与-实现-迁移-模式.md) |

## 11. Status log

Append-only.

- 2026-12-18: Created as **In Review / Authorized（仅起草与登记）**。候选稿随本记录一并交付。作者自查认为 A1 至 A5 与 A8 已满足，这不是独立评审的结论；A6、A7 待独立评审与 Owner 裁决。授权来源见 §9。
- 2026-12-18: 发起独立设计评审 DEV-REVIEW-072，目标为候选稿 blob `8216aa5e`。Status 与 Authorization 不变。
- 2026-12-18: 独立设计评审第一轮结论 PASS WITH CONDITIONS（P2 两条 F-01、F-02，P3 七条，无 P1）；作者侧修订完成，修订后 blob `3c246345`，待同评审者定向复核。Status 与 Authorization 不变。
- 2026-12-18: 同评审者定向复核判定 F-01、F-02 与 F-04 至 F-09 关闭，REVISE 窄域（F-03 两处残留、NEW-1，均文字级）；作者侧处置完成，修订后 blob `54e84b91`，待同评审者最终确认。Status 与 Authorization 不变。
- 2026-12-18: 同评审者确认 F-03 与 NEW-1 关闭且未引入新问题，当前候选稿 blob `54e84b91` 的独立评审结论为 PASS；A6 满足。A1 至 A5、A8 及两条通用项经独立评审核验为满足，留待 Owner 验收时确认。Status 与 Authorization 不变，仍为 **In Review / Authorized**。
- 2026-12-18: Owner 答复"按推荐执行"，对 OD-01 至 OD-07 按建议选项裁决（DEV-决策-010），验收候选稿与 Task 结果，并裁决 WorkPackage 配套 schema 在 ai-pm 直建目标形态、不实施 DEV-计划-002 §6 的 M0–M6 渐进迁移；批准实现。全部验收项确认满足。Status 变更为 **Completed**。实现授权见 DEV-决策-010 与 DEV-TASK-075/076。

## 12. Completion / closure

在 A1 至 A8 全部满足且 Owner 验收记录在案之前，不得标记 **Completed**。本任务被取消或取代时，记录授权来源与后继任务。
