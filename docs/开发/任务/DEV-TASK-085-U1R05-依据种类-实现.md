# DEV-TASK-085 — U1R-05 落地：“不单独验收”依据种类扩至 R/AC

- Task ID: `DEV-TASK-085`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + DOCUMENTATION
- Status: **Completed**（Owner 2026-12-19 答复“全部批准”，squash 合并 master `b98df93e`）
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Execution Links: ai-pm master squash `b98df93e`（[PR #76](https://github.com/Idevance/ai-pm/pull/76)，Closed 非 Merged：gh PAT 无合并权限；分支已删）；CI Tiered run 50467762955 全绿（分支头 `a7eeefc7`）；设计复核 DEV-REVIEW-071 §7
- Related design: [DEV-决策-013](../决策/DEV-决策-013-071修订-不单独验收-依据种类.md)；[需求澄清收敛与修订内容结构设计 V1](../../设计/需求-澄清-收敛-与-修订-内容-结构-设计-V1-2026-12-18.md) §6 C9
- Source baseline: `Idevance/ai-pm` `origin/master` `ccd0fba8`（081 合并后）

## 1. Objective

C9 的“不单独验收”依据种类扩至 R/AC（DEV-决策-013）：R 依据要求所引规则自身满足 C9 覆盖（防循环）；AC 依据要求所引验收标准存在。

## 2. Scope

- `requirement_clarity.rs`：C9 校验的依据判定扩展（NG/Q/D 现存 + R 现存且自身被覆盖 + AC 现存）；C8 不变（存在性）。
- 测试：R 依据（所引规则被覆盖→通过；所引规则本身是豁免规则→拒绝，防环）；AC 依据通过；EX 依据拒绝（不在允许集）。

## 3. Non-goals

- 不扩 EX（DEV-决策-013 U1R-05c）；不改 C9 阻断语义/覆盖定义；不追溯。

## 4. Acceptance criteria

- [ ] A1 — 依据判定按 DEV-决策-013 实现（R 查覆盖防环、AC 查存在、EX 拒）。
- [ ] A2 — 既有测试全过（基线既有失败列明）；rustfmt CI 门禁口径。
- [ ] A3 — Owner 批准合并。

## 5. Dependencies and risks

- Dependencies：DEV-决策-013；079 的 `acceptance_criteria_covering_rule`（复用为 R 依据的覆盖判定）。

## 6. Authorization boundary

- 分支 `feat/no-acceptance-basis-rac`；合并须 Owner 明确批准。

## 7. Status log

- 2026-12-19: Created as **In Progress**（DEV-决策-013，Owner 直接裁决）。推荐内容：扩 R/AC、不扩 EX、防循环约束（R 依据要求所引规则自身满足 C9 覆盖）；EX 冗余/自相矛盾不加。
- 2026-12-19: 实现完成并经 Owner 答复“全部批准”合并：`cites_valid_no_acceptance_basis`（NG/Q/D 现存；R 现存且自身满足 C9 覆盖——防互相豁免环；AC 现存；EX 拒）；C9 违例消息与 `NoAcceptanceMark` 文档同步；C3 的 `cites_ng_q_d` 不变（无例子依据仍限 NG/Q/D）。clarity 16/16（新增 2 例：R/AC 有效、防循环、EX 拒）；pm-application 750/0（分支树）；workspace clippy 0 错；rustfmt GATE-CLEAN。验收：A1 ✓（R 查覆盖防环、AC 查存在、EX 拒）；A2 ✓（750/0 + clippy + GATE-CLEAN）；A3 ✓（Owner“全部批准”）。→ **Completed**。
