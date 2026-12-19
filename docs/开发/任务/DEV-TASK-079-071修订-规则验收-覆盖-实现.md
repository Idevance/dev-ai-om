# DEV-TASK-079 — 071 修订落地：规则验收覆盖（C9）与覆盖关系一致性修正

- Task ID: `DEV-TASK-079`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + DOCUMENTATION
- Status: **Completed**（Owner 答复"确认合并"，squash 合并 master `ff1e8ff2`）
- Authorization: **Not authorized for merge** — 设计修订见 DEV-决策-012（Owner 委托项目控制会话裁决）；本任务沿 DEV-决策-010 同会话“批准实现”的方向准备候选分支，这**不构成实现授权**；合并须 Owner 明确批准
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Execution Links: ai-pm master squash `ff1e8ff2`（[PR #71](https://github.com/Idevance/ai-pm/pull/71)，Closed 非 Merged：gh PAT 无合并权限；分支已删；溯源评论 [7860832840](https://github.com/Idevance/ai-pm/pull/71#issuecomment-7860832840)）；分支提交 `35d883ee`（实现）+ `98e87792`（fmt）；设计复核 DEV-REVIEW-071 §6
- Related design: [需求澄清收敛与修订内容结构设计 V1](../../设计/需求-澄清-收敛-与-修订-内容-结构-设计-V1-2026-12-18.md) §6 C9（2026-12-19 修订）；[DEV-决策-012](../决策/DEV-决策-012-071修订-规则-验收-覆盖.md)；[标准级追溯与覆盖检查设计 V1](../../设计/标准级追溯-与-覆盖-检查-设计-V1-2026-12-18.md) §6 第 1 步；[缺陷分流设计 V1](../../设计/缺陷分流-设计-V1-2026-12-18.md) §5.1
- Source baseline: `Idevance/ai-pm` `origin/master` `495681f4`（074–077 合并后）

## 1. Objective

在 ai-pm 落地 DEV-决策-012：C9 收敛检查与“不单独验收”标注；并使已合并的两处实现符合已接受的设计——072 §6 的条目闭包要能从规则经例子到达验收标准，073 的规则引用要按同一覆盖关系取交付方。

## 2. Scope

- `requirement_clarity`：“不单独验收”标注、C9、C8 引用完整性补入标注依据；“验收标准覆盖规则”关系的单一实现（直接指向或经检查该规则的例子）。
- `work_package_traceability`：条目闭包沿条目引用传递求解（DEV-决策-012 U-1d）。
- `defect_triage`：缺陷引用为规则时，C1 材料按覆盖关系取交付方（U-1d）。
- 测试：C9 单元用例；以 071 §9 示例形态（`AC`→`EX`→`R`）验证影响清单与规则引用材料；既有夹具按 C9 补齐。

## 3. Non-goals

- 不做 UI；不改 REST 路由形状（`items` 只新增可选字段）；不追溯已确认修订；不新增读模型。
- 不处置 072 §11 的 U-2 至 U-7、TR2 在非计划路径上的阻止落点，以及 076 记录在案的其他残余。

## 4. Acceptance criteria

- [ ] A1 — C9 按 071 §6（2026-12-19 修订）实现：未覆盖且无标注的规则阻止提交；标注缺理由报 C9，依据不存在报 C8；覆盖含直接指向与经例子两种形态。
- [ ] A2 — 已确认修订不受影响；在途草稿在提交确认时适用（U-1c）。
- [ ] A3 — 072 §6：`AC`→`EX`→`R` 形态下，规则文本变更的影响清单包含覆盖它的验收标准及其下行；条目全同的修订对比仍为空清单。
- [ ] A4 — 073：缺陷引用规则时，C1 材料列出经例子覆盖该规则的验收标准所属交付任务的任务书原文。
- [ ] A5 — 既有测试全过（基线既有失败逐一列明）；rustfmt 按 CI 门禁口径；DEV-决策-012 的独立复核结论已归档于 DEV-REVIEW-071。
- [ ] A6 — Owner 批准合并。

## 5. Dependencies and risks

- Dependencies：DEV-决策-012；ai-pm master `495681f4`。
- Risks：C9 是阻断性检查，含未覆盖规则的在途草稿会在提交确认时被拦——按 U-1c 属预期行为；既有测试夹具可能需要补指向或标注。覆盖关系是三个机制的共同基础，其定义若有偏差会同时影响三处，因此以 071 §9 示例作为回归基准。

## 6. Authorization boundary

- 分支 `feat/rule-coverage-u1`；本仓库只写本任务记录与 DEV-REVIEW-071 的复核小节；不合并、不删分支，合并须 Owner 明确批准。

## 7. Status log

- 2026-12-19: Created as **In Review / 候选**（DEV-决策-012）。起因：Owner 对 U-1 答复“请你决策”，裁决委托给项目控制会话；裁决过程中查明已合并的 076 闭包（只走一跳）与 077 规则引用材料（只认直接指向）在 071 §9 的 `AC`→`EX`→`R` 形态下给出空结果，与已接受设计不符，纳入本任务修正。
- 2026-12-19: 实现完成（ai-pm `35d883ee`：C9 + `NoAcceptanceMark`（向后兼容序列化）+ `acceptance_criteria_covering_rule` 单一覆盖关系 + C8 统一引用边表；076 闭包改沿引用传递到不动点、条目比较改解析后结构；077 规则引用按覆盖关系取交付方）。测试 pm-application **745/0**（clarity 16 单测 + 新集成 2 例：影响闭包 AC→EX→R、规则引用材料经覆盖例子；无既有夹具破损）；pm-api 231 过/2 败（org_model_phase1 基线既有）；rustfmt 按 CI 门禁口径 GATE-CLEAN（`98e87792`）；pm-api 提交前编译过。PR #71 开 **Draft**。
- 2026-12-19: 设计复核归档：DEV-REVIEW-071 §6 **PASS WITH CONDITIONS** @ 修订后 blob `d5d12fef`（独立评审者，只读）；U1R-01…07 全部处置（02/03/04/06 改 071 文字、05 按第二种处置补依据登记方式并留 Owner 决定、07 改决策措辞、01 即归档本身）；处置提交 dev-ai-om `2b835d3c`。
- 2026-12-19: Owner 答复 **"确认合并"** → 首轮 CI shard 1 的 external_commit_loop git 子进程测试偶发失败（与本分支改动域无关，本地全绿），failed-jobs 复跑通过后整体绿（run 50441961101 @ `98e87792`）→ 本地 squash 合并入 master **`ff1e8ff2`**（squash 树与 CI 绿 head 逐字节一致后推送）；分支删本地+远端；PR #71 关闭（Closed 非 Merged）+ 溯源评论。A6 ✓（Owner 明确批准合并）；A1–A5 见上（079 实现与复核记录）。→ **Completed**。
