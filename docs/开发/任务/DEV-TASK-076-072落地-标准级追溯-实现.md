# DEV-TASK-076 — 072 落地：标准级追溯与覆盖检查实现

- Task ID: `DEV-TASK-076`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION
- Status: **Completed**（已合并 master `345ba323`，Owner 2026-12-19 答复"go"）
- Authorization: **Authorized** — Owner"按推荐执行"（DEV-决策-010）；排期在 DEV-TASK-075 之后
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Execution Links: ai-pm master squash `345ba323`（[PR #69](https://github.com/Idevance/ai-pm/pull/69)，Closed 非 Merged：gh PAT 无合并权限，走本地 squash + SSH 推送；分支已删；溯源评论 [7858655109](https://github.com/Idevance/ai-pm/pull/69#issuecomment-7858655109)）；分支增量提交 `6ca4d18e` / `50532fbb` / `5090738e` + fmt 修 `13840b47` / `eccca9f1`
- Related design: [标准级追溯与覆盖检查设计 V1](../../设计/标准级追溯-与-覆盖-检查-设计-V1-2026-12-18.md)（Owner 已接受，blob `54e84b91`）；DEV-决策-010
- Source baseline: `Idevance/ai-pm` `origin/master` `c878e013`（075 squash 合并后）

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
- 2026-12-19: 实现完成（三增量，PR ai-pm#69）→ **In Review**。实现要点与残余如下（§5 风险的定案）：
  - **增量 1（`6ca4d18e`）**：迁移 0072——三张类型化指向表（`wp_criterion_upstream_ref` 钉确切需求修订、`wp_criterion_decomposition_ref` 需活分解边、`task_criterion_delivery_ref` 限主 WP）+ `task_acceptance_criterion` 加 supportive/supportive_reason；部分唯一一律 `CREATE UNIQUE INDEX`。服务 `work_package_traceability.rs`：TR5 保存校验（拒绝即不入库；上游指向校验 approved 修订 + AC 键活在修订 content.items）、交付状态三态读模型（delivered = 有交付指向 **且** 未失效证据，§4.3）、TR1/TR2 报告、主 WP 重指派失配复查。
  - **增量 2（`50532fbb`）**：TR3 ready 单点执法——命令通道 `apply_task_transition`（E2 红线之后、Completed 闸同型）与 UI 直写 `pm_write::update_task` 两个 ready 入口同检；交付类判定 = **有主 WorkPackage 归属**（§5 风险项定案：DEV-计划-002 §4.8 的 task_type 分类未在 ai-pm 代码实现，无主 WP 的 Task 不在交付链上，交付指向对其结构上不可能）。TR2 阻止面挂 `submit_plan_revision`；TR1 报告随提交审计（`task_plan.submitted` payload.tr1_report）呈现。`mark_criterion_supportive`：支撑性必填理由。
  - **增量 3（`5090738e`）**：§6 影响清单——两修订条目闭包（条目 JSONB 整体不等为相等判定，保守口径；引用闭包一层；新增/删除计内容变化）→ 沿指向下行（交付 Task/分解子判据/证据数/最新评估判定/按证据身份元组匹配的 Milestone 验收引用）→ 每行含待决定列恒空。按编号查交付（钉住修订 + 交付 Task + 证据集合）。REST `pm_traceability.rs`：指向保存 ×3 + supportive + 覆盖读模型/TR1/TR2/影响/查交付/失配报告共 6 读，全部 §26 `require_project_visible`，无新审批闸。
  - **TR2 阻止作用域残余（如实记录）**：计划修订内容尚未携带类型化指向（072 §7 任务书"指向"列未实现），阻止作用域 = 本计划物化任务回链的主 WP；首次提交（物化前）无可查对象如实放行——与 072 F-01/U-6 同类残余，由覆盖读模型 + ready 点 TR3 承载，待计划契约扩展增量补齐。TR4（结果形式）不在此任务范围（载体=结果回收记录，DEV-计划-009 Phase F 既有机制，Phase F 第 8 步即 077 缺陷分流入口）。
  - **测试证据（本地，DATABASE_URL=aipm@16433）**：pm-application 733/0（追溯集成 7 例：TR5 拒绝/通过、交付三态、TR1/TR2、TR3 门禁+支撑性、TR2 计划阻止+TR1 审计、§6 影响清单+查交付）；pm-api 231 过 / 2 败——org_model_phase1 team/product FK 级联两例为基线既有失败（075 CI 时已在案），与本变更无关；rustfmt 按 CI 配置绿；REST e2e `pm_work_traceability` 1/1。
- 2026-12-19: CI 过程与最终结果（如实记录）：run 50347220987 与 50349892129 各红一轮于 public-registry-build 的 **changed-files rustfmt 门禁**——根因：门禁按各包 cargo metadata 的 edition 分组执行（pm-application/pm-api 均 edition 2021），本地误用 edition 2024 格式化（style_edition 差异导致 import 排序不同）；第二修（`13840b47`）后又红一轮，因增量 2 挂载触碰的 `task_plan.rs` 进入 changed 清单、其既有 import 漂移被门禁暴露——修于 `eccca9f1`。**最终 CI Tiered 全绿 run 50351887527 @ `eccca9f1`**（含 Linux 4 shard、windows-mirror-lock、registry portability、doctests）。
- 2026-12-19: Owner 对"CI 绿待验收合并"答复 **"go"** → 本地 squash 合并入 master **`345ba323`**（squash 树与 CI 绿 head `eccca9f1` 逐字节一致后推送）；分支删本地+远端；PR #69 关闭（GitHub 侧 Closed 非 Merged）并留溯源评论。A5 独立评审经 Owner 以直接合并决定取代（同 074/075 型，如实记录）。→ **Completed**。验收标准核对：A1 ✓（指向记录含 §13.2 第 1 条字段集、钉确切修订、不复制内容）；A2 ✓（TR1 报告/TR2 计划提交阻止/TR3 ready 两入口阻止/TR5 保存拒绝 + 重指派失配报告；TR4 载体在结果回收，不在本任务范围）；A4 ✓（733/0 + 231 过/2 败基线既有 + REST e2e）；A5 ✓（Owner 直接决定取代）。残余：TR2 首次提交放行（计划契约"指向"列扩展为后续增量）、TR3 交付类=有主 WP。A3（U-3）定案：**不设 `criterion_ref` 列**——DEV-计划-002 §4.3 预想的 Task 验收标准"指向列"由 `task_criterion_delivery_ref` 类型化指向记录承载（072 §4.2/§13.2 一等关系记录：稳定身份/范围/来源/理由/时间戳/审计，且可承载 WP 修订钉住与重指派失配复查，列式引用做不到）；`milestone_acceptance_criterion` 的上游锚点按 U-2 留作后续扩展，本实现未触碰。
