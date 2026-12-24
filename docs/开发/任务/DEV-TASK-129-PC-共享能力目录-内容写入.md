# DEV-TASK-129 — PC 共享能力目录内容写入（platform 锚仓库）

- Task ID: `DEV-TASK-129`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + DOCUMENTATION`
- Status: **Completed**（Owner 验收 2026-12-23）
- Authorization: **Authorized** — Owner 于 2026-12-23 对 SC-01…08 裁决包答复「全按推荐」（[DEV-决策-018](../决策/DEV-决策-018-共享能力目录裁决包-SC01-08.md) D18-8）；执行前置满足后即可派发
- Last Updated: `2026-12-23`
- Owner: Idevance 项目 Owner（控制会话可承担执行）
- Execution Links: **本地仓库（Owner 指定路径）：`D:\idevance\pc-platform`**（main 初始提交 `37d829a`；执行后 main HEAD `5c623372496fa97e7eebe88aea4297ef202d4ab3`）; GitHub 远端已建立并完成补推（2026-12-24，SSH；origin/main = `5c623372496fa97e7eebe88aea4297ef202d4ab3` 与本地一致）——git@github.com:Idevance/pc-platform.git
- Result Directory: [result/DEV-TASK-129/](../../../result/DEV-TASK-129/README.md)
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

- [x] platform 锚仓库存在且含 15 条正式条目 + INDEX.md 分区 + README。
- [x] 全部条目通过 pc-catalog 校验（加载零 file_errors；分区回读与条目一致）。
- [x] 每条 evidence_commit 在写入当日对来源复核（可用短 SHA + 核验日期）。
- [x] TB-016 现状段更新（目录已建，过渡依据⑤升级）。
- [x] result/DEV-TASK-129/ 归档（仓库地址、精确 commit、校验输出）。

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
| 2026-12-23 | 执行者（控制会话） | 逐条复核 15 条种子来源并写入 `D:\idevance\pc-platform`（4 笔本地 main 提交 `ad60059`/`b2f60e7`/`521b12d`/`5c62337`）；README 补「更新惯例」；pc-catalog 全量校验通过（临时测试跑完已删） | [result/DEV-TASK-129/README.md](../../../result/DEV-TASK-129/README.md)；pc-platform `main@5c623372496fa97e7eebe88aea4297ef202d4ab3` |

### 10.1 最终文件清单与来源复核结论（2026-12-23）

全部条目位于 `D:\idevance\pc-platform\objects\<id>.md`（15 条），索引分区位于 `INDEX.md`。`verified_date` 均为 `2026-12-23`。

| 文件 / ID | 名称 | 类别 | 约束 | 状态 | evidence_commit | 来源复核结论（是否修正） |
|---|---|---|---|---|---|---|
| `cap-9f21a3d5.md` | 出站 HTTP 共享传输 | sdk | mandatory（TB-001） | available | `172feb92` | infra tree 实读 crate 1.10.0 一致；origin/main `2f5057a6` 未变；无修正 |
| `cap-2e84b7c1.md` | 文件传输客户端 | sdk | mandatory（TB-009） | available | `82529535` | ai-pm PR #80 合并提交与 SDK 1.9.0 复核（完成 TB-009 所要求的 SHA 现场复核）；措辞改「评估已备、未执行」；无实质修正 |
| `cap-5c1f8a92.md` | 通知发送 | service | prefer_reuse | available | `172feb92` | 服务/SDK 1.9.0/协议状态核实；种子「不抽离」评估结论在本地来源未检出，已移除该断言（修正） |
| `cap-7b3d90ef.md` | 文件服务 | service | prefer_reuse | available | `172feb92` | infra 服务与 deploy compose `file-service` 核实；无修正 |
| `cap-31e97c4a.md` | 令牌服务 | service | prefer_reuse | available | `172feb92` | 服务、SDK 1.9.0、SJA-01…03 与 grant 控制面提交核实；无修正 |
| `cap-d4a62b08.md` | 用户与身份 | service | prefer_reuse | available | `172feb92` | 修正过期表述：原「登记于 user-label 的 designated 说明」→ 指向 pm `GET /v1/pm/principals` 与 IAM `GET /iam/users/simple` 两条已核实通道 |
| `cap-88f0d216.md` | 审计服务 | service | prefer_reuse | available | `172feb92` | 服务、SDK 1.9.0、deploy `audit-service`、协议在位；无修正 |
| `cap-46c5a873.md` | API 网关 | service | prefer_reuse | available | `172feb92` | 移除未检出的「SEM 运维面路由经此」（路由清单 9 个 router 无 sem）；修正 |
| `cap-e0729d5b.md` | 用户显示名组件 | component | prefer_reuse | available | `9211a6102bfdadd44d1cf59968b9f396b11d02eb` | 组件/四态/缓存/`name-hint`/pm 目录接线/试点 3 视图 4 处/`GET /iam/users/simple` 全部复核一致；补 D18-4 designated 处置语义；front matter 沿用 congition 种子 `42772cc` 的 available 翻转 |
| `cap-6d5f41aa.md` | Markdown 呈现 | package | optional | available | `12cd413` | vditor ^4.0.1 与 `sync-vditor-assets` 核实；SC-05「待决」改为 D18-5 已决（维持 optional）；修正 |
| `cap-a9c0e713.md` | PostgreSQL | infrastructure | optional | available | `dd3f8fe` | deploy compose `postgres` 核实（HEAD `751a5bf` 未变）；SC-05 改为 D18-5 已决；修正 |
| `cap-f2b8d069.md` | Redis | infrastructure | optional | available | `dd3f8fe` | deploy compose `redis` 与 infra `libs/common-cache` 核实；SC-05 改为 D18-5 已决；修正 |
| `cap-1c47b8e0.md` | RabbitMQ | infrastructure | mandatory（TB-014） | available | `dd3f8fe` | deploy compose `rabbitmq`、infra `libs/common-event`、TB-014 原文核实；无修正 |
| `cap-b5a3f2c7.md` | 服务间认证 | method | mandatory（TB-002） | available | `172feb92` | infra `libs/common-jwt`、SJA 提交、TB-002 原文核实；无修正 |
| `cap-90d6c534.md` | 跨程序通信协议优先 | method | mandatory（TB-006） | available | `5ada2e38` | 修正 evidence_commit：原 `1f778d1e` 仅改 README 索引，改为写入时 dev-ai-om main `5ada2e38`（TB-006 与协议目录在位） |

机器校验（临时测试，运行后已删除、未提交）：逐条 `parse_entry` 零错误零警告；`load_catalog`（`objects/`）15 条、零 `file_errors`、零警告；`INDEX.md` 分区经 `splice_partition` 与 `render_partition` 字节一致；`parse_partition` 回读 15 行无重复 ID。输出：`VALIDATION_OK entries=15 file_errors=0 warnings=0`（rustc 1.100.1）。

## 11. Status log

- 2026-12-23: Created as **Ready / Authorized**（执行前置：Owner 建 platform 锚仓库）。Actor：控制会话。
- 2026-12-23: **Implemented / 待 Owner 验收**——15 条种子逐条复核后正式写入 platform 锚仓库本地仓库（`main@5c62337`），INDEX 共享能力分区渲染、README 更新惯例、TB-016 现状段更新、result/DEV-TASK-129 归档完成。Actor：执行者（控制会话，按派发口径执行）。未推送（GitHub 远端未建，待 Owner 建立后由控制会话补推）。

## 12. Completion / closure

**Completed（Owner 验收 2026-12-23）**：15 条正式条目 + INDEX 分区 + README 更新惯例已写入 platform 锚仓库（`D:\idevance\pc-platform` main `5c623372`）；pc-catalog 全量校验零错误；TB-016 现状升级、result 归档完成。遗留（不阻塞本任务）：GitHub 远端建库后补推；全量 66 处显示名迁移与 SC-03 /mcp 摘要下发属后续任务。
