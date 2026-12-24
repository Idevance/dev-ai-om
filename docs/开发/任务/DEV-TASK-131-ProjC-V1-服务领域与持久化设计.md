# DEV-TASK-131 — ProjC V1 服务领域与持久化设计（Idevance/congition）

- Task ID: `DEV-TASK-131`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN + DOCUMENTATION`
- Status: **Completed**（Owner 2026-12-24 批准设计候选 v0.2 blob `e3f41c3d`：评审 CHANGES REQUIRED → 修复轮（F-1 按 Owner 裁定选项 A 落稿）→ 定向复核通过 8/8 CLOSED 全闭环；Writer 模型 = V1 全仓单 Writer 顺序执行。ProjC 服务实现任务可立项）
- Authorization: **Authorized（设计/文档，dev-ai-om 内）** — Owner 于 2026-12-23 裁决包（[DEV-决策-019](../决策/DEV-决策-019-HCI-01前端线与立项裁决.md)）批准立项；实现仓由 Owner 确认 `D:\projects\congition`（Idevance/congition）
- Last Updated: `2026-12-24`
- Owner: Idevance 项目 Owner
- Execution Links: [设计候选](../../认知/ProjC-V1-服务-设计-候选-2026-12-24.md)（blob `47c03fbc`）· [DEV-REVIEW-131 评审请求](../评审/DEV-REVIEW-131-ProjC-V1-服务设计候选-评审-请求-2026-12-24.md)（blob `6e7ed9c5`）· [独立评审结果（CHANGES REQUIRED）](../../../result/DEV-TASK-131/DEV-REVIEW-131-独立评审结果-2026-12-24.md)（blob `5a71ffc2`） · `result/DEV-TASK-131/`
- Result Directory: `result/DEV-TASK-131/` — 评审归档时创建
- Related Requirements / Work Items / Milestones / WorkPackages: [IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) §6.3/§16.2、[ProjC 数据模型与治理基线 V1](../../认知/PROJC-数据-模型-与-治理-基线-V1.md)（历史证据）、[ProjC 技术关系逻辑与读取契约 V0.1](../../认知/ProjC-技术关系逻辑与读取契约-V0.1.md)（DRAFT，DEV-REVIEW-082 评审中）、[DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md) D17-3/D17-10、[DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) D15-1/D15-5、姊妹任务 [DEV-TASK-067](DEV-TASK-067-产品-认知-v1-服务-设计.md)（PC，已批准）/ [DEV-TASK-128](DEV-TASK-128-PC-CUT-线路集成契约设计.md)（CUT 契约，In Review）
- Source baseline: `Idevance/dev-ai-om` main（开工时钉住）；`Idevance/congition` main `4cfb019dc68e16a24d22d857da4e26b599bd5d46`（pc-catalog + cognition-fs；无服务本体）

## 1. Objective

产出 **ProjC V1 服务领域与持久化设计**（与已批准的 PC V1 设计候选对等的 ProjC 侧设计），在 congition 内定义 ProjC 服务的领域模型、锚点仓库拓扑、CUT 消费、读取契约挂接与运行不变量，关闭 ProjC 线上悬置的全部服务级设计缺口（[[pc-projc-d15-domain-object-ruling]] 记录的「ProjC V1 服务设计任务尚不存在」）。完成 = 设计候选经独立评审 + Owner 批准，ProjC 服务实现任务可立项。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

设计者开工前必须实读（钉住精确 blob）：

1. [IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) §6.3（ProjC 设计方向）/§16/§16.2（锚点仓库拓扑与 Project 目录生命周期）/§2.1（PC 与 ProjC 不可互换）
2. [ProjC 数据模型与治理基线 V1](../../认知/PROJC-数据-模型-与-治理-基线-V1.md)（历史模型证据：冻结三类型/关系/提案发布生命周期/冲突冻结/O-01…O-09）
3. [ProjC 技术关系逻辑与读取契约 V0.1](../../认知/ProjC-技术关系逻辑与读取契约-V0.1.md)（DRAFT；R-01…R-11 开放事项）
4. [DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md)（D15-1 DomainObject 唯一权威=ProjC；D15-5 存储格式 Owner 倾向 Markdown+内嵌 YAML）
5. [DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md)（D17-3 锚点拓扑——ProjC 维持一仓多 Project 目录；D17-10 CUT 契约姊妹判例）
6. [PC V1 服务设计候选（已批准）](../../认知/PC-V1-服务-设计-候选-2026-12-17.md)（姊妹设计：领域模型/发布协议/治理结构的项目间对齐参照，**不是** ProjC 设计的复制模板）
7. [IVP-AI-PM-PC-CUT-001](../../../protocol/IVP-AI-PM-PC-CUT-001.md)（Draft 0.1.1，DEV-REVIEW-128 已定向复核通过）——CUT 线路契约的姊妹判例；ProjC 边界的 CUT 绑定须对照其跨边界披露
8. [DEV-TASK-128](DEV-TASK-128-PC-CUT-线路集成契约设计.md) 与 [DEV-TASK-067](DEV-TASK-067-产品-认知-v1-服务-设计.md)（任务结构判例）
9. `Idevance/congition` README/AGENTS/crates（ cognition-fs + pc-catalog 现状：复用面与边界）

### 2.2 Design（须产出的设计决策域）

1. **DomainObject 定义域**（D15-1 唯一权威=ProjC 的服务侧落地）：DomainObject 对象类型/分类、与 repository/tech_stack/repository_module 三类型的关系、存储格式正式冻结（D15-5：Owner 倾向 Markdown 正文 + 内嵌 YAML fenced block，本任务须给出正式定案与 golden 规则）。
2. **锚点仓库拓扑**（对照 PC 已批准的每锚点一仓）：ProjC 维持**一仓多 Project 目录**（基线 §16.2 既定）——Project 目录生命周期、每 Project Workspace/Writer 模型、目录/文件布局、修订与发布表示。
3. **CUT 消费**：ProjC 边界的 CUT 线路绑定（复用/引用 IVP-AI-PM-PC-CUT-001 的形状还是另立记录——对照其跨边界披露与 KB/ProjC 绑定条款）、长期 pending 与受保护决策、Task 请求。
4. **读取契约对齐**：与 [ProjC 读取契约 V0.1](../../认知/ProjC-技术关系逻辑与读取契约-V0.1.md)（R-01…R-11）的挂接——哪些随本设计关闭、哪些留读取实现任务。
5. **治理与授权**：Team 全域（所属 Team 活跃人类成员）、受保护决策、与 PC `implements` 端点的权威边界。
6. **运行不变量与持久化**（对照 PC §10/§9 结构）：Writer/队列、幂等、回执、投影策略（P-9 同款约束）。
7. **与 pc-catalog/cognition-fs 的复用边界**：内容模型库复用面、文件操作边界（不得复制其安全职责）。

### 2.3 Documentation

- 设计候选文档（docs/认知/，模式参照 PC 候选：执行摘要/决策清单/领域边界/表示/CUT/运行不变量/开放决策清单 §12 式）；
- 派发材料与评审请求（DEV-REVIEW-131 请求，独立代理评审）；
- 任务文件/看板/result 归档回填。

## 3. Non-goals

- 不实现任何服务代码/schema/迁移/端点（实现须独立授权任务）；
- 不设计 KB 边界（KB V1 已有基线）与 PC 边界（已批准）；
- 不定运行存储技术选型（P-9 同款约束：只冻结行为与保留，选型随实现任务）；
- 不处理 KB/ProjC 绑定的 CUT 线路（另立）；
- 不重写遗留 `projc.*` 物理模型（18 表为历史证据）；
- 不抢答读取契约 R-01…R-11 中属读取实现任务的项（本任务只做设计级挂接声明）。

## 4. Inputs and constraints

- **TB-016 合规声明**：已查目录与任务线——「ProjC V1 服务设计」无既有任务/设计覆盖（PC 线的 067/117/127 皆为 PC 侧），新建成立。
- 约束：与 PC 已批准设计对齐的项目间判例引用须显式（跨域权威边界 D15-1/D15-3 不可动摇）；设计文档中文；dev-ai-om 主线小步提交；多会话并行 fetch-first。
- 执行环境：congition 工作树 `D:\projects\congition`（Owner 指定的 ProjC 后台代码位置）——本任务为设计任务，**不修改**该工作树。

## 5. Deliverables

1. `docs/认知/ProjC-V1-服务-设计-候选-<日期>.md`（设计候选，结构对齐 PC 候选：决策清单/领域边界/锚点拓扑/CUT/运行不变量/开放决策清单）；
2. 派发材料与 DEV-REVIEW-131 评审请求；
3. 任务文件/看板/result 归档。

## 6. Verification baseline

- Source baseline：congition `4cfb019d`（服务本体仍不存在为事实基线）；dev-ai-om main 开工时钉住。
- Coverage：D15-1/D15-5 的服务侧落地、锚点拓扑、CUT 边界、读取契约挂接、治理、与 PC/pc-catalog 复用边界——逐项有设计结论或显式开放+责任方。
- Exit criteria：独立评审（全新代理）完成；BLOCKER/MAJOR 闭环；Owner 批准后 ProjC 服务实现任务可立项。

## 7. Acceptance criteria

- [ ] 设计候选覆盖 §2.2 全部七个决策域，每项有定案或显式开放+责任方（PC 候选 §12 式清单）。
- [ ] DomainObject 存储格式给出正式定案（含 golden 规则），D15-5 倾向被确认或修订有据。
- [ ] 与 PC 已批准设计、IVP-AI-PM-PC-CUT-001、读取契约 V0.1 的边界引用精确（blob/版本级）。
- [ ] 独立评审（非作者）完成，BLOCKER/MAJOR 闭环并定向复核。
- [ ] result/DEV-TASK-131/ 归档完整；任务/看板状态同步。
- [ ] 显式列出残留开放项与责任方（读取实现任务、建仓动作等）。

## 8. Dependencies and risks

- Dependencies：DEV-REVIEW-082（读取契约评审）**不阻塞本任务启动**（读取挂接可设计级声明）；PC 已批准设计为对齐参照。
- Risks / blockers：与 PC 设计的判例式对齐可能被误读为「复制 PC 设计」（须显式声明项目间差异：ProjC 一仓多目录/DomainObject 权威/无 product 维度）；读取契约 V0.1 尚在评审——本设计引用其语义时须标注其评审状态。

## 9. Authorization boundary

- Authorized actions：dev-ai-om 内设计候选文档、任务文件、评审文件、result 归档（主线小步提交）。
- Prohibited actions：congition/ai-pm 任何源码修改；协议状态变更（CUT 契约引用不改变其状态）；KB 边界设计；任务派发（执行方由 Owner 指定或按提示词模式由 Owner 开会话）。
- Authorization source：Owner 2026-12-23 裁决「按照你的推荐执行」（ProjC V1 服务设计任务立项，[DEV-决策-019](../决策/DEV-决策-019-HCI-01前端线与立项裁决.md)）。
- Stop conditions：设计过程中发现与 IV-COG-REWRITE-001/DEV-决策-015 的实质冲突且无法以设计选择消化；congition 出现服务本体实现（他人抢先）需重估。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-23 | 控制会话 | 任务立项（Ready·Authorized 设计/文档）；登记索引/看板；派发提示词交 Owner | 本文件；dev-ai-om 提交 |
| 2026-12-24 | 设计执行会话（本任务执行者） | 必读清单 9 类实读并钉 blob（IV 基线 91fae077/历史基线 1a58e5bf/读取契约 aad3865c/决策-015 8122b405/决策-017 6e77d367/PC 候选 fbc9efd1/IVP 0.1.1 d3c1ea41/设计输入候选/服务读取契约候选）；congition 基线重钉 `42772cc`（较 4cfb019d 前进 2 提交，均 pc-catalog 内容模型登记，无服务本体——停止条件未触发） | 候选稿 §16 |
| 2026-12-24 | 设计执行会话 | 交付①设计候选：[ProjC-V1-服务-设计-候选-2026-12-24.md](../../认知/ProjC-V1-服务-设计-候选-2026-12-24.md)（提交 `b9c8ce40`，blob `47c03fbc`）——七域定案/开放全覆盖 + §12 开放清单 O-1…O-14 + §13 与 PC 差异清单 D-1…D-10 | dev-ai-om main `b9c8ce40` |
| 2026-12-24 | 设计执行会话 | 交付②评审请求：[DEV-REVIEW-131-…评审-请求-2026-12-24.md](../评审/DEV-REVIEW-131-ProjC-V1-服务设计候选-评审-请求-2026-12-24.md)（提交 `ee738b29`）——评审目标 blob `47c03fbc`；A…G 七类评审问题 + 报告格式 10 项 | dev-ai-om main `ee738b29` |
| 2026-12-24 | 设计执行会话 | 交付③任务 §10/§11 回填 + 看板状态同步（Ready → In Review）+ result/DEV-TASK-131/README.md 骨架 | 本文件；状态-看板；result/DEV-TASK-131/ |
| 2026-12-24 | 独立评审代理（DEV-REVIEW-131，非作者全新会话） | 独立评审执行完毕：**CHANGES REQUIRED**（无 BLOCKER）——F-1（MAJOR）Writer 并发/惰性模型未披露基线 §16 Owner 注记、F-2（MAJOR）P-6 落点改动的单仓 CAS「当前 Project head」语义未定义 + F-3…F-8 六项 MINOR；核对要点：CUT 绑定七项与 IVP 0.1.1 逐项一致、R-01…R-11 挂接 11 项有据、D-1…D-10 抽查 8 项真实、O-1…O-14 闭合率 13/14、congition 重钉披露经实测准确；12 项输入实读钉 blob，目标 blob `47c03fbc` 开工复核未漂移 | [评审结果](../../../result/DEV-TASK-131/DEV-REVIEW-131-独立评审结果-2026-12-24.md)（blob `5a71ffc2`）；dev-ai-om main `9d89d344` |
| 2026-12-24 | 修复执行会话（DEV-TASK-131 修复轮） | 候选稿 v0.2 修订（+42/−17）：F-1 按选项 A 落稿（V1 全仓单 Writer 顺序执行、并发/惰性 Writer 为设计目标态分层表述 + 显式披露基线 §16 注记及出处，裁定原文记 §17）；F-2 「Project head」= 本 Project 最新发布版本序列 CAS + 其他 Project 中间发布不影响在途提案 + parent_commit_oid 取值规则；F-3…F-8 全处置；其余六域语义未动，状态维持 DRAFT。经控制会话归一入主线（共享工作树分支提交 `69749c7f` cherry-pick → 主线，树经一致性校验）——**F-1 裁定原文待 Owner 显式确认**（派发模板占位按示例落稿，若裁定不同则修 §17） | 候选 blob `47c03fbc`→`e3f41c3d`；dev-ai-om main `a3c74baf` |
| 2026-12-24 | **Owner** | **F-1 裁定确认：选项 A**——ProjC V1 = 全仓单 Writer 顺序执行；每 Project 并发/惰性 Writer 保留为设计目标态、V1 不实现（与基线 §16「V1 运行模型说明（2026-12-18）」注记方向一致，无范围变更）。候选稿 §17 所记裁定原文与本次确认一致，无需修订。F-1/F-2 定向复核已派发（原评审代理） | 本文件 §11；候选稿 §17（blob `e3f41c3d`） |
| 2026-12-24 | 原独立评审代理（同会话定向复核） | 定向复核**通过**：8/8 CLOSED——F-1 三点核证（基线 §16 注记披露与出处一致、§2/§5.1/§10 按选项 A 分层无残留旧表述、§17 与 Owner 确认逐点一致无需改稿）；F-2 闭环（Project head=最新发布版本序列 CAS、跨 Project 中间发布不影响在途提案、parent_commit_oid 取值自洽）；F-3…F-8 全闭合；越界检查（+42/−17 全部可归入处置+§17、六域零改动、维持 DRAFT、对基线/决策/协议零新冲突）；**修复后候选稿 blob `e3f41c3d` 达可提交 Owner 批准质量** | [定向复核](../../../result/DEV-TASK-131/DEV-REVIEW-131-定向复核-2026-12-24.md)（blob `ca044e10`）；dev-ai-om main `885ec7ea` |
| 2026-12-24 | **Owner**（记录：控制会话） | **批准**设计候选 v0.2（blob `e3f41c3d`）：ProjC V1 服务设计定案——七域 + Writer 模型选项 A（V1 全仓单 Writer 顺序执行）+ DomainObject 存储格式（Markdown+内嵌 YAML golden 规则）+ CUT 另立记录建议与硬前置 + legacy 处置表。任务 **In Review → Completed**；ProjC 服务实现任务可立项（实现任务 DEV-TASK-137 随后立项） | 本文件；看板；候选稿头部状态行 |

## 11. Status log

- 2026-12-23: Created as **Ready / Authorized**（Owner 裁决立项；设计执行按提示词模式由 Owner 开会话或指派）。Actor：控制会话。
- 2026-12-24: **In Review**——设计候选 + 评审请求交付完毕（三笔提交：`b9c8ce40` 候选稿 / `ee738b29` 评审请求 / 本回填（rebase 后 SHA，blob 不变））；待独立代理执行 DEV-REVIEW-131（评审归独立代理，作者不自审），BLOCKER/MAJOR 闭环 + Owner 批准后转 Completed。Actor：设计执行会话。
- 2026-12-24: DEV-REVIEW-131 独立评审返回 **CHANGES REQUIRED**（F-1/F-2 两项 MAJOR + F-3…F-8 六项 MINOR，无 BLOCKER）。维持 **In Review**：待修复轮（修订候选稿——F-1 需 Owner 对 ProjC V1 Writer 模型显式裁决后落稿；F-2 需补「当前 Project head」CAS 语义）→ 定向复核 → Owner 批准。Actor：独立评审代理；记录：控制会话。
- 2026-12-24: 修复轮交付：候选稿 v0.2（blob `e3f41c3d` @ main `a3c74baf`），F-1…F-8 全处置；F-1 按选项 A（全仓单 Writer 顺序执行）落稿——**Owner 显式确认待回**，若裁定不同则修 §17 后再复核。维持 **In Review**：Owner 确认 F-1 → F-1/F-2 定向复核 → Owner 批准。Actor：修复执行会话；归一与记录：控制会话。
- 2026-12-24: **Owner 确认 F-1 = 选项 A**（V1 全仓单 Writer 顺序执行；并发/惰性 Writer 为设计目标态，V1 不实现）——候选稿 §17 裁定原文与确认一致，无需修订。F-1/F-2 定向复核派发（原评审代理同会话定向复核）；通过后转 Owner 批准。Actor：Owner；记录：控制会话。
- 2026-12-24: DEV-REVIEW-131 定向复核**通过**（8/8 CLOSED；候选稿 blob `e3f41c3d` 达可提交 Owner 批准质量）。维持 **In Review** → **待 Owner 批准**；批准后 ProjC 服务实现任务可立项。Actor：原评审代理（定向复核）；记录：控制会话。
- 2026-12-24: **In Review → Completed**——Owner「批准」设计候选 v0.2（blob `e3f41c3d`）。ProjC 服务实现任务（DEV-TASK-137）随即立项；两份 DRAFT 上游评审前提（O-14）随实现任务盯守。Actor：Owner；记录：控制会话。

## 12. Completion / closure

设计候选经独立评审闭环 + Owner 批准后标记 Completed；ProjC 服务实现任务的立项前置即就位。
