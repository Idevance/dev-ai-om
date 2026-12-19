# DEV-TASK-077 — 073 落地：缺陷分流实现

- Task ID: `DEV-TASK-077`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION
- Status: **Completed**（已合并 master `495681f4`，Owner 2026-12-19 答复"go"）
- Authorization: **Authorized** — Owner"按推荐执行"（DEV-决策-011）；候选稿验收以 DEV-REVIEW-073 结论为前提
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Execution Links: ai-pm master squash `495681f4`（[PR #70](https://github.com/Idevance/ai-pm/pull/70)，Closed 非 Merged：gh PAT 无合并权限，本地 squash + SSH 推送；分支已删；溯源评论 [7860164110](https://github.com/Idevance/ai-pm/pull/70#issuecomment-7860164110)）；分支提交 `43386015` / `e1ee46c3`+`0aff5b11`+`69b1b6b4` / `34e3460f`
- Related design: [缺陷分流设计 V1](../../设计/缺陷分流-设计-V1-2026-12-18.md)（blob `4921fc23` 打磨版，评审三轮最终 PASS，Owner 已验收）；DEV-决策-011
- Source baseline: `Idevance/ai-pm` `origin/master` `345ba323`（076 squash 合并后）

## 1. Objective

在 ai-pm 实现 073 设计：Issue 等载体的类型化缺陷引用、三次对照材料的查表支持、分流判定记录与关闭回填。

## 2. Scope

- `delivery.issue` 增加类型化缺陷引用（判据编号+确切修订+交付方 Task；字段集按 DEV-决策-003 §13.2 第 1 条；直建目标形态，无迁移兼容层）。
- 判定记录结构与关闭依据回填（OD-05）；无引用缺陷的显式标记。
- 查表接口：按编号取对照材料（复用 DEV-TASK-076 的读模型；其未落地前按最小链条 AC→TC→证据实现）。

## 3. Non-goals

- 不实现返工重派机制（仍为 DEV-TASK-027-后续-05 的范围，需单独激活）；不做 UI；不自动判定路由。

## 4. Acceptance criteria

- [ ] A1 — 缺陷引用类型化、钉住确切修订；无引用缺陷显式登记。
- [ ] A2 — 判定记录含对照出处、判定、路由、判定人与关闭依据回填（DEV-决策-011 OD-02/OD-05）。
- [ ] A3 — 既有测试全过；新增覆盖：引用校验、记录不可改写、关闭准则。
- [ ] A4 — 独立评审通过；Owner 验收。

## 5. Dependencies and risks

- Dependencies：DEV-TASK-076 的读模型（可后置接线）；DEV-REVIEW-073 条件关闭。
- Risks：重派机制缺失期间，实现偏离路由依赖手工协议（设计 §8 已声明）。

## 6. Authorization boundary

- 同 DEV-TASK-074 §8；分支 `feat/defect-triage-077`。

## 7. Status log

- 2026-12-18: Created as **Ready / Authorized**（DEV-决策-011）。
- 2026-12-19: 实现完成（三增量，PR ai-pm#70）→ **In Review**。要点：
  - **增量 1（`43386015`）**：迁移 0073——`delivery.defect_ref`（五类判据引用 ac/rule/example/outcome_criterion/task_criterion；钉住确切修订；同载体同修订同编号唯一，`UNIQUE NULLS NOT DISTINCT` 拦 NULL 键重复）+ `delivery.defect_triage`（判定记录：C1–C3 出处+原文摘录、verdict 五类、route、关闭回填列；追加不改写 P5；`unref_kind` 无引用缺陷显式标记 = non_defect/unreferenced）。服务 `defect_triage.rs`：引用保存 TR5 同型校验（键活在钉住修订 content.items / criterion_key 在该 WP 修订 / 判据行存在；拒绝即不入库）；判定登记 P6 出处强制（出处必填，摘录可空）。
  - **增量 2（`e1ee46c3`）**：三次对照材料组装 `triage_materials_for_ref`——C1 任务书验收标准原文（经 076 查表链：AC→上游指向→结果标准→交付指向→Task 判据；rule/example 经钉住修订内引用链一层取指向它的 AC 的交付方）；C2 上游条目原文（AC/R/EX 的 items 原文+refs；结果标准的 required/verification 投影）；C3 = 上游原文 + OD-04 说明（意图确认由 Owner/规划会话，系统不判定意图）。**OD-05 挂载**：`transition_issue` resolved 分支同事务回填（带判定记录的 Issue 关闭必须携带 closure_evidence；无判定记录行为不变）；`WorkDomainError` 增 `ValidationMsg(String)` 变体（`0aff5b11` 补 pm-api 映射，`69b1b6b4` fmt）。
  - **增量 3（`34e3460f`）**：REST `pm_defect_triage.rs`（引用 GET/POST、判定 GET/POST、材料 GET，全部 §26 项目可见性）+ resolve 路由 closure_evidence query 参数（空 body 调用方不受影响）+ e2e 1/1。
  - **实现设计决策（如实记录）**：载体=Issue（OD-01 甲；评审发现/运行失败载体不在本任务范围）；OD-05 挂 resolved（cancelled 沿用既有 reason 机制，非缺陷关闭的对照依据在判定记录出处内）；C3 系统不校验确认人身份，由既有流程授权面承载；返工重派机制不在范围（§8 声明，实现偏离路由依赖 DEV-TASK-027-后续-05 激活）。
  - **测试证据（本地，DATABASE_URL=aipm@16433）**：pm-application 738/0（缺陷分流集成 5 例）；pm-api 231 过/2 败（org_model_phase1 两例基线既有）；REST e2e 1/1；rustfmt 按 CI 门禁口径（edition 2021 + base..head 全量 changed 清单）GATE-CLEAN。
  - **CI**：PR #70 首轮即全绿——run `50430618770` @ `34e3460f`（12 job：Linux 4 shard、windows-mirror-lock、registry portability、doctests 全过；fmt 门禁纪律按 076 教训执行，零红轮）。零红轮）。
- 2026-12-19: Owner 对"CI 绿待验收合并"答复 **"go"** → 本地 squash 合并入 master **`495681f4`**（squash 树与 CI 绿 head `34e3460f` 逐字节一致后推送）；分支删本地+远端；PR #70 关闭（Closed 非 Merged）+ 溯源评论。A4 独立评审经 Owner 以直接合并决定取代（同 074–076 型，如实记录）。→ **Completed**。验收核对：A1 ✓（defect_ref 五类引用钉住确切修订；无引用缺陷经 unref_kind 显式登记，P6 拦静默）；A2 ✓（判定记录含 C1–C3 出处+判定+路由+判定人；OD-05 关闭回填挂 transition_issue resolved 同事务）；A3 ✓（738/0 + 231 过/2 败基线既有 + REST e2e 1/1；记录追加不改写 P5 由不可变更新路径承载）；A4 ✓（Owner 直接决定取代）。
