# DEV-TASK-080 — 072 §7 落地：计划契约“指向”列与 TR2 首次提交阻止

- Task ID: `DEV-TASK-080`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + DOCUMENTATION
- Status: **Completed**（Owner 答复“go”——对“合并等您批准”的答复——squash 合并 master `85b77149`）
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Execution Links: ai-pm master squash `85b77149`（[PR #72](https://github.com/Idevance/ai-pm/pull/72)，Closed 非 Merged：gh PAT 无合并权限；分支已删；溯源评论 [7861265889](https://github.com/Idevance/ai-pm/pull/72#issuecomment-7861265889)）；分支提交 `ab04d86c`（实现）+ `845d0717`（fmt）
- Related design: [标准级追溯与覆盖检查设计 V1](../../设计/标准级追溯-与-覆盖-检查-设计-V1-2026-12-18.md) §7（任务书指向列）、§5 TR1/TR2/TR5；[缺陷分流设计 V1](../../设计/缺陷分流-设计-V1-2026-12-18.md) §5.1；DEV-决策-010/012
- Source baseline: `Idevance/ai-pm` `origin/master` `ff1e8ff2`（079 合并后）

## 1. Objective

实现 072 §7 的任务书“指向”列：计划修订内容中的任务建议逐条携带其验收标准交付的结果标准（及所属 WorkPackage 修订），使 076 记录在案的 TR2 残余——首次提交（物化前）无可查对象空放行——按设计闭合。

## 2. Scope

- `PlanTaskDraft` 增可选 `deliveries`（criterion_index → outcome_criterion_id + work_package_revision_id；serde 默认空，旧内容不受影响；计划内容是 JSONB，无迁移）。
- `submit_plan_revision`：指向的 TR5 式校验（结果标准存在于钉住的 WP 修订，无效阻止提交）；TR2 作用域 = 计划内容命名的 WP ∪ 已物化回链 WP（首次提交即真实阻止）；TR1 作用域同步扩展。
- 测试：无指向计划首次提交仍放行（计划未连接任何 WP）；有指向但未覆盖必需结果标准 → 首次提交阻止；指向补齐 → 放行；指向不存在的结果标准 → 阻止。

## 3. Non-goals

- 计划级 TR3（交付/支撑性逐条检查）不在本任务：现计划内容判据是无结构字符串，支撑性标注无挂载面；进入 ready 的受控转换点 TR3 已是阻断点，首次提交的 TR3 缺口如实记录为残余（与 072 §5 TR3 的计划提交时机对照，留待计划判据结构化增量）。
- 不自动物化交付指向（`task_criterion_delivery_ref` 仍经既有 save_delivery_ref 服务显式登记）；不改物化语义。
- 不做 UI；不动 REST 路由形状（serde 默认值对旧调用方透明）。

## 4. Acceptance criteria

- [ ] A1 — 旧计划内容（无 deliveries）解析、提交、物化行为不变。
- [ ] A2 — 指向校验：结果标准不在钉住修订上时提交被拒（TR5 同型）。
- [ ] A3 — TR2 首次提交：计划以 deliveries 命名 WP 后，未覆盖其必需结果标准即被阻止；补齐后放行（076 记录的残余闭合）。
- [ ] A4 — TR1 作用域含计划命名的 WP。
- [ ] A5 — 既有测试全过（基线既有失败逐一列明）；rustfmt 按 CI 门禁口径。
- [ ] A6 — Owner 批准合并。

## 5. Dependencies and risks

- Dependencies：无新依赖（建 074–077 已合并面之上）。
- Risks：deliveries 是提交意图而非类型化交付记录——物化后仍需经 save_delivery_ref 登记（TR5 校验 + 归属复查），本任务不改这一语义；计划级 TR3 缺口如实记录。

## 6. Authorization boundary

- 分支 `feat/plan-pointers-080`；实现经 Owner 2026-12-19 “按照你的推荐继续把”授权（择项委托）；合并须 Owner 明确批准。

## 7. Status log

- 2026-12-19: Created as **In Progress**。择项理由：增量池四项中本项设计已钉死（072 §7）、改动面最小，且直接闭合 076/DEV-TASK-076 记录的 F-01 类残余；里程碑验收闸与评估算子面随后，返工重派机制先立设计任务（DEV-TASK-027-后续-05 未授权）。
- 2026-12-19: 实现完成（ai-pm `ab04d86c`）：`PlanTaskDraft.deliveries`（serde 默认空，无迁移）；`validate_plan_deliveries`（TR5 同型：越界/结果标准不在钉住修订 → 阻止）；`tr2_block_for_plan` 作用域 = 指向命名 WP ∪ 物化回链 WP，交付方含**指向列交付承诺**（经计划的路径上计划内容即交付计划——首次提交未覆盖必需结果标准即阻止）；`tr1_report_for_plan` 作用域同步。跨 crate：pm-ai `plan_decomposition` 构造点补 `deliveries: Vec::new()`（编译检查逮到，182/0 过）。测试 pm-application **746/0**（新集成 5 场景：无指向放行 / 部分指向首提阻止 / 补齐放行 / 无效指向拒 / 越界拒）；pm-api 231 过/2 败基线既有；rustfmt GATE-CLEAN（`845d0717`）。**过程事实**：本地 Docker Desktop 中途停止致 sqlx 测试库暂不可用，重启容器并清理 5 个泄漏 `_sqlx_test_%` 库后恢复。PR #72 开（CI 双 run：Tiered + PA-07，盯守中）。合并待 Owner 批准。
- 2026-12-19: Owner 对“合并等您批准”答复 **“go”** → CI Tiered run `50445819664` @ `845d0717` 全绿 + PA-07 run `50445819634` 全绿（零红轮）→ 本地 squash 合并入 master **`85b77149`**（squash 树与 CI 绿 head 逐字节一致后推送）；分支删本地+远端；PR #72 关闭（Closed 非 Merged）+ 溯源评论。验收核对：A1 ✓（serde 默认空，旧内容透明——既有计划流测试全过）；A2 ✓（无效指向/越界拒）；A3 ✓（部分指向首提阻止 OC-2、补齐放行——076 记录的残余闭合）；A4 ✓（TR1 作用域含命名 WP）；A5 ✓（746/0 + pm-ai 182/0 + pm-api 231 过/2 败基线既有；GATE-CLEAN）；A6 ✓（Owner 明确批准合并）。→ **Completed**。
