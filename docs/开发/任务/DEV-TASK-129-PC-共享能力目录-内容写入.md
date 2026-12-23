# DEV-TASK-129 — PC 共享能力目录内容写入（platform 锚仓库）

- Task ID: `DEV-TASK-129`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + DOCUMENTATION`
- Status: **Ready**（执行前置未满足：platform 锚仓库待 Owner 建立）
- Authorization: **Authorized** — Owner 于 2026-12-23 对 SC-01…08 裁决包答复「全按推荐」（[DEV-决策-018](../决策/DEV-决策-018-共享能力目录裁决包-SC01-08.md) D18-8）；执行前置满足后即可派发
- Last Updated: `2026-12-23`
- Owner: Idevance 项目 Owner（控制会话可承担执行）
- Execution Links: **本地仓库（Owner 指定路径）：`D:\idevance\pc-platform`**（main 初始提交 `37d829a`，README/.gitattributes 骨架，2026-12-23 迁入）；GitHub 远端 `Idevance/pc-platform` 尚未建立——内容写入可先行在本地提交，远端建立后由控制会话补推（SSH）
- Result Directory: `result/DEV-TASK-129/` — 派发后创建
- Related Requirements / Work Items / Milestones / WorkPackages: [DEV-决策-018](../决策/DEV-决策-018-共享能力目录裁决包-SC01-08.md)（D18-1…D18-8）、[DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md)（D17-3 锚点拓扑）、[TB-016](../../治理/技术-决策-基线-登记册.md)、[PC 共享能力目录设计输入候选 V0.1](../../认知/PC-共享能力目录-设计-输入-候选-V0.1-2026-12-23.md)
- Source baseline: 种子语料 = `Idevance/congition/main@4cfb019dc68e16a24d22d857da4e26b599bd5d46` `crates/pc-catalog/fixtures/seed/`（15 条 DRAFT）；条目事实以各条 `evidence_commit` 指向的来源为准

## 1. Objective

在 **platform 锚仓库**（本地路径 `D:\idevance\pc-platform`，Owner 2026-12-23 指定；DEV-决策-017 D17-3 拓扑下承载平台级认知；GitHub 远端建立后补推）中正式写入共享能力目录：把 [pc-catalog 种子语料](https://github.com/Idevance/congition/tree/main/crates/pc-catalog/fixtures/seed)（15 条 DRAFT）逐条复核来源后落为正式条目，渲染 INDEX.md「共享能力」分区，并登记持续更新惯例。完成后：TB-016「先查共享能力目录」的过渡执行依据第 ⑤ 项升级为正式目录（其余依据仍有效），目录进入可消费状态。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

- [DEV-决策-018](../决策/DEV-决策-018-共享能力目录裁决包-SC01-08.md)：字段集按 pc-catalog 已实现 schema 冻结（D18-1）、服务/SDK 分列（D18-2）、designated 处置（D18-4）、optional 维持（D18-5）
- [PC 共享能力目录设计输入候选 V0.1](../../认知/PC-共享能力目录-设计-输入-候选-V0.1-2026-12-23.md) §4（对象模型/索引分区）、§7（种子清单）
- [DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md) D17-3（锚点仓库拓扑：仓库根 = 锚点根）
- pc-catalog crate（格式规范 + 校验器 + INDEX 分区渲染——写入内容的校验工具）
- 种子条目来源：TB-001/002/006/009/014 条目原文、infra `172feb92`、ai-pm `82529535`、deploy `dd3f8fe`、ai-pm-frontend `12cd413`、dev-ai-om 评审/决策记录

### 2.2 Implementation

1. Owner 建立 platform 锚仓库后：以 pc-catalog 校验器逐条复核 15 条种子（来源、evidence_commit、verified_date 重验为写入当日），修正过期项；
2. 写入正式条目（`objects/` 布局按 P-3 锚点根）+ `INDEX.md`「共享能力」分区（pc-catalog `render_partition`）；
3. 每条目带来源证据与核验日期；user-label 保持 `designated`（D18-4 处置语义随条目正文）；
4. 在仓库登记「持续更新惯例」说明：新能力交付（SDK 版本、组件落地、服务上线）应随交付说明提出目录更新线索；CUT 通道接通后走 CUT；
5. 用 pc-catalog 加载器对仓库做一次全量校验（加载 + 零 file_errors + INDEX 分区回读一致）。

### 2.3 Documentation

- 仓库 README（目录定位、TB-016 指针、更新惯例）；
- dev-ai-om：TB-016 条目「现状与缺口」更新（目录已建）、任务状态与 result 归档。

## 3. Non-goals

- 不实现 PC 服务/读取 API/`/mcp` 变更（SC-03 落地走对应任务）；
- 不迁移 cognition-fs/pc-catalog 代码；不在仓库放置任何服务代码；
- 不改变 SC-05 optional 三条的约束级别（D18-5）；
- 不写入种子之外的条目（新增条目走后续增量，带来源与治理）。

## 4. Inputs and constraints

- **执行前置（已满足）**：platform 锚仓库本地路径由 Owner 指定为 `D:\idevance\pc-platform`（2026-12-23，骨架已迁入）；GitHub 远端为后置动作（内容本地提交先行，建库后补推）。
- TB-016 合规声明：本任务即目录内容自身的首次正式写入（种子→正式），无既有条目可复用，理由成立。
- 约束：认知内容 UTF-8 文本；条目校验必须过 pc-catalog 校验器；不写环境绝对 URL（D15-4）；显式路径 git add。

## 5. Deliverables

1. platform 锚仓库：15 条正式条目 + INDEX.md 分区 + README（更新惯例）；
2. pc-catalog 全量校验输出（零错误）作为验证证据；
3. TB-016 条目现状更新 + result/DEV-TASK-129/ 归档。

## 6. Verification baseline

- 基线：种子 15 条在 congition `4cfb019d` 均通过校验（DEV-TASK-127 证据）；写入前逐条对来源重验。
- Coverage：每条目的来源/evidence_commit/verified_date 核对 Applicable；INDEX 分区渲染/回读一致 Applicable；加载器全量校验 Applicable；权限 N/A（Owner 授权的仓库写入）。

## 7. Acceptance criteria

- [ ] platform 锚仓库存在且含 15 条正式条目 + INDEX.md 分区 + README。
- [ ] 全部条目通过 pc-catalog 校验（加载零 file_errors；分区回读与条目一致）。
- [ ] 每条 evidence_commit 在写入当日对来源复核（可用短 SHA + 核验日期）。
- [ ] TB-016 现状段更新（目录已建，过渡依据⑤升级）。
- [ ] result/DEV-TASK-129/ 归档（仓库地址、精确 commit、校验输出）。

## 8. Dependencies and risks

- Dependencies：Owner 建 platform 锚仓库（硬前置）；DEV-TASK-127（校验器）。
- Risks：条目来源在写入时可能已前进（逐条重验缓解；过期项修正后再写）。

## 9. Authorization boundary

- Authorized actions：对 platform 锚仓库（本地 `D:\idevance\pc-platform`）的内容写入/提交；dev-ai-om 内 TB-016 现状更新、任务状态与归档。远端推送须仓库 remote 建立（Owner 动作）后执行。
- Prohibited actions：写入种子之外条目；修改 pc-catalog/cognition-fs 代码；任何服务实现；协议变更。
- Authorization source：Owner 2026-12-23「全按推荐」（DEV-决策-018 D18-8）。
- Stop conditions：仓库不可用或授权不足；种子条目来源核验出现无法修正的矛盾。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-23 | 控制会话 | 任务登记（Ready；执行前置 = Owner 建 platform 锚仓库） | 本文件；dev-ai-om 提交 |

## 11. Status log

- 2026-12-23: Created as **Ready / Authorized**（执行前置：Owner 建 platform 锚仓库）。Actor：控制会话。

## 12. Completion / closure

验收标准全满足并归档后，待 Owner 确认收尾标记 Completed。
