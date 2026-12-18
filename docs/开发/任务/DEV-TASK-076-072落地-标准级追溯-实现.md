# DEV-TASK-076 — 072 落地：标准级追溯与覆盖检查实现

- Task ID: `DEV-TASK-076`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION
- Status: **Ready**
- Authorization: **Authorized** — Owner"按推荐执行"（DEV-决策-010）；排期在 DEV-TASK-075 之后
- Last Updated: `2026-12-18`
- Owner: Idevance Owner / Project Control Session
- Execution Links: 未开始；分支与基线开工时登记
- Related design: [标准级追溯与覆盖检查设计 V1](../../设计/标准级追溯-与-覆盖-检查-设计-V1-2026-12-18.md)（Owner 已接受，blob `54e84b91`）；DEV-决策-010
- Source baseline: `Idevance/ai-pm` `origin/master`（开工时以当时 HEAD 核对）

## 1. Objective

在 ai-pm 实现 072 设计：三种指向（上游、分解、交付）的类型化记录与投影、交付状态与"上游已变更"读模型、TR1–TR5 检查及其挂载点。

## 2. Scope

- 指向记录 schema 与校验（TR5，含保存时与主 WorkPackage 重指派复查）。
- 交付状态读模型（未覆盖/已覆盖未交付/已交付，证据作废计入）与结果标准侧"必需无交付方"派生指示。
- TR1（WorkPackage 修订创建/替换与计划提交时报告）、TR2（提交计划 revision 阻止；非计划路径的落点在本任务实现设计中定案并记录）、TR3（提交 revision、进入 ready 的受控转换点——按 ai-pm 现行 E2 单点执法架构（命令通道+REST+批量 mark-ready 的人类专属门）挂载、执行确认动作）、TR4（结果回收形式检查）。
- 072 §6 查表四步与影响清单读接口。

## 3. Non-goals

- 不实现 Milestone 上游指向（U-2）；不实现缺陷分流（077）；不做 UI。

## 4. Acceptance criteria

- [ ] A1 — 指向记录携带 DEV-决策-003 §13.2 第 1 条字段集；钉住确切修订；不复制内容。
- [ ] A2 — TR1–TR5 按 072 §5 修订后语义实现；不满足时的阻止/报告行为符合 DEV-决策-010 OD-05。
- [ ] A3 — `criterion_ref` 与上游指向的调和（072 U-3）在实现中定案并记录。
- [ ] A4 — 既有测试全过；新增覆盖：检查逐条、非计划路径、并发指向写、重指派复查。
- [ ] A5 — 独立评审通过；Owner 验收。

## 5. Dependencies and risks

- Dependencies：DEV-TASK-075（WorkPackage 骨架）。
- Risks：ready 入口为多人口人类专属门（源码 E2 架构），TR3 挂载需逐入口接线——在实现设计一节记录清单；072 §11 的残余风险（非计划路径 TR2）在此定案。

## 6. Authorization boundary

- 同 DEV-TASK-074 §8；分支 `feat/traceability-076`。

## 7. Status log

- 2026-12-18: Created as **Ready / Authorized**（DEV-决策-010）。
