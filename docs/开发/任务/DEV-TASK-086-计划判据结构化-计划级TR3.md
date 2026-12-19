# DEV-TASK-086 — 计划判据结构化与计划级 TR3（072 §5/§7 延伸）

- Task ID: `DEV-TASK-086`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + DOCUMENTATION
- Status: **Completed**（Owner 2026-12-19 答复“全部批准”，变基后 squash 合并 master `54d55c00`）
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Execution Links: ai-pm master squash `54d55c00`（[PR #77](https://github.com/Idevance/ai-pm/pull/77)，Closed 非 Merged：gh PAT 无合并权限；分支已删；溯源评论 [7864701872](https://github.com/Idevance/ai-pm/pull/77#issuecomment-7864701872)——**注：一条溯源评论曾误发至 Idevance/infra PR #77 并已删除，系 gh 仓库解析异常**）；分支提交 `cf4544f0`（实现）+ `dc8516bb`（fmt/变基后），CI Tiered run 50469730570 + PA-07 50469730576 全绿 @ `dc8516bb`（变基到含 #76 的新 master 后组合树经真实 CI 验证）
- Related design: [标准级追溯与覆盖检查设计 V1](../../设计/标准级追溯-与-覆盖-检查-设计-V1-2026-12-18.md) §5 TR3、§7；DEV-决策-010/012/013；DEV-TASK-080（指向列）
- Source baseline: `Idevance/ai-pm` `origin/master` `ccd0fba8`（081 合并后）

## 1. Objective

闭合 DEV-TASK-080 记录的残余：计划判据结构化（支撑性标注挂载面）+ 计划级 TR3——提交 Task Plan revision 时，交付类任务建议的每条验收标准要么有指向列交付承诺，要么标为支撑性并写明理由，且至少一条带交付指向。物化时支撑性标注随判据写入 `task_acceptance_criterion`（0072 列），使 ready 点 TR3 与计划口径一致。

## 2. Scope

- `PlanTaskDraft` 增可选 `supportive_criteria: Vec<{criterion_index, reason}>`（serde 默认空，无迁移——计划内容是 JSONB）。
- `submit_plan_revision`：计划级 TR3（§5 TR3 的计划提交时机）——仅对交付类任务建议（有 ≥1 指向）检查：每条判据（按 index）有指向或有效支撑性标注；标注 index 越界/理由缺失拒绝。
- `materialize_plan`：支撑性标注写入物化判据行（supportive + supportive_reason）。
- 测试：计划级 TR3 阻断/支撑性满足/无指向任务不受检/物化携带支撑性进 ready 点 TR3。

## 3. Non-goals

- 不改 ready 点 TR3（已在位）；不改 REST 路由形状；不做 UI；不退役 SignAcceptance 存量路径（池内 #2 另行处理）。

## 4. Acceptance criteria

- [ ] A1 — 旧计划内容解析/提交/物化不变（serde 默认）。
- [ ] A2 — 计划级 TR3：交付类任务建议的判据既无指向又无支撑性标注 → 阻止提交；支撑性（理由强制）满足；无指向的任务建议不受检。
- [ ] A3 — 物化把支撑性标注写入判据行，ready 点 TR3 口径一致。
- [ ] A4 — 既有测试全过（基线既有失败列明）；rustfmt CI 门禁口径。
- [ ] A5 — Owner 批准合并。

## 5. Dependencies and risks

- Dependencies：DEV-TASK-080（指向列）；0072 支撑性列；ready 点 TR3（076 增量 2）。
- Risks：计划级口径与 ready 点口径的一致性——物化承载是关键；两口径如有偏差会在 ready 点暴露。

## 6. Authorization boundary

- 分支 `feat/plan-criterion-marks-086`；实现授权 = Owner “继续推进”（推荐顺序 #1）；合并须 Owner 明确批准。

## 7. Status log

- 2026-12-19: Created as **In Progress**（增量池 #1，Owner “继续推进”按推荐顺序）。
- 2026-12-19: 实现完成并经 Owner 答复“全部批准”合并（#76 先合、本任务分支变基到新 master 后重跑 CI——组合树经真实 CI 验证而非文件不相交推断）：`PlanTaskDraft.supportive_criteria`（serde 默认空）+ `validate_plan_criterion_contract`（计划级 TR3：交付类任务建议逐条判据 指向/支撑性二选一、互斥、理由强制、越界拒）+ `materialize_plan` 支撑性随判据落库（计划口径与 ready 点 TR3 对齐）。测试新集成 6 场景；pm-application 751/0（080 既有测试按新口径适配——部分指向场景补支撑性标注）；rustfmt GATE-CLEAN；跨 crate 编译过（pm-ai 构造点补字段）。验收：A1 ✓（serde 默认）；A2 ✓（交付类逐条契约 + 无指向任务不受检）；A3 ✓（物化落库断言）；A4 ✓（751/0，基线既有失败——无，正确树全绿）；A5 ✓（GATE-CLEAN）；A6 ✓（Owner“全部批准”）。→ **Completed**。
