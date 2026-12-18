# DEV-TASK-077 — 073 落地：缺陷分流实现

- Task ID: `DEV-TASK-077`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION
- Status: **Ready**
- Authorization: **Authorized** — Owner"按推荐执行"（DEV-决策-011）；候选稿验收以 DEV-REVIEW-073 结论为前提
- Last Updated: `2026-12-18`
- Owner: Idevance Owner / Project Control Session
- Execution Links: 未开始；分支与基线开工时登记
- Related design: [缺陷分流设计 V1](../../设计/缺陷分流-设计-V1-2026-12-18.md)（blob `9138d084`，评审 PASS WITH CONDITIONS，条件处置中）；DEV-决策-011
- Source baseline: `Idevance/ai-pm` `origin/master`（开工时以当时 HEAD 核对）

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
