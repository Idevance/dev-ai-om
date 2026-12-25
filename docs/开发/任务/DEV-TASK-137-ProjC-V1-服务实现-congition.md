# DEV-TASK-137 — ProjC V1 服务实现（Idevance/congition）

- Task ID: `DEV-TASK-137`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION`
- Status: **Completed（Owner 2026-12-25「按推荐」验收：DV-1…DV-9 按推荐全裁 + 锚仓库随首个 CUT 消费实现立项；实现 rebase 后快进合入 congition main `f8b748b`——组合树 projc-service 94/0 亲跑，CI run 51784556031）**；实现 `2966af4`+`71f60b8`→`f8b748b`（rebase 于 60fe2bc）；DEV-REVIEW-141 全闭环；PROJC-CUT Approved 0.1.0
- Authorization: **Authorized（实现，congition 仓内 + dev-ai-om 协议草案）**——依据 = ProjC V1 服务设计候选已批准（blob `e3f41c3d`）+ Owner 批准；CUT 消费实现有**硬前置**（见 §2.2 域 3）
- Last Updated: `2026-12-24`
- Owner: Idevance 项目 Owner
- Execution Links: `feat/projc-service-task-137` @ `2966af4`（congition）；[result/DEV-TASK-137/](../../../../result/DEV-TASK-137/README.md)；[IVP-AI-PM-PROJC-CUT-001 Draft 0.1.0](../../../../protocol/IVP-AI-PM-PROJC-CUT-001.md)
- Result Directory: `result/DEV-TASK-137/` — 执行归档时创建
- Related: [ProjC V1 服务设计候选（已批准）](../../认知/ProjC-V1-服务-设计-候选-2026-12-24.md)（blob `e3f41c3d`，Writer=选项 A/§17 裁定记录）· [IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)（blob `91fae077`，§16.2 一仓多 Project/§16.1 文件操作契约/§16 V1 运行模型说明）· [DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md)（D15-1 DomainObject 唯一权威/D15-3/D15-4/D15-5）· [DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md)（D17-3/D17-10）· [IVP-AI-PM-PC-CUT-001](../../../protocol/IVP-AI-PM-PC-CUT-001.md)（Approved 0.1.1——PROJC-CUT 形状判例）· congition crates/cognition-fs + pc-catalog（`42772cc`）· [DEV-TASK-136](DEV-TASK-136-PC-V1-服务实现-congition.md)（PC 侧姊妹实现）
- Source baseline: congition main `42772cc`（无 ProjC 服务本体）；dev-ai-om main 开工时钉住；ProjC 锚仓库尚未创建（建仓 = Owner GitHub 动作，见 §8）

## 1. Objective

在 congition 实现 ProjC（项目认知）服务本体 V1：一仓多 Project 目录锚点拓扑的 Workspace/Writer（V1 = 全仓单 Writer 顺序执行）、DomainObject 定义域（Markdown+内嵌 YAML，golden 规则）、Project 版本序列与提案发布协议（CAS=最新发布版本序列）、CUT 消费（硬前置：PROJC-CUT 记录批准）与治理/fail-closed 面。完成 = 全量测试绿（Windows + Linux 容器）+ 发布协议与 CAS 用例全过 + 独立评审闭环 + Owner 验收。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

开工前实读并钉 blob：①ProjC V1 设计候选 blob `e3f41c3d` **全文**（§2 决策清单/§4 DomainObject golden 规则/§5 锚点拓扑与发布协议（Project head CAS/parent_commit_oid）§6 治理/§9 运行不变量/§10/§11 挂接表/§12 开放 O-1…O-15/§13/§14 处置表/§17 裁定记录）；②IV-COG-REWRITE-001 blob `91fae077` §16/§16.1/§16.2；③DEV-决策-015/017；④IVP-AI-PM-PC-CUT-001 0.1.1（§4/§5/§5.6/§7/§12——PROJC-CUT 形状判例与绑定条件七项来源）；⑤congition cognition-fs + pc-catalog 现状（复用面）；⑥TB-016/TB-002/TB-004（登记册）；⑦[DEV-TASK-136](DEV-TASK-136-PC-V1-服务实现-congition.md) 契约（姊妹实现——分支协调）。

### 2.2 实现域

1. **锚点拓扑层（域 2）**：一仓多 Project 目录（ProjC 锚仓库）；Project 目录生命周期（惰性创建/显式删除为生命周期操作）；仓库级 Git 锁；V1 Writer = **全仓单 Writer 顺序执行**（选项 A——并发/惰性 Writer 不实现，接口不留多写入口）。
2. **DomainObject 定义域（域 1）**：Markdown 正文 + 内嵌 YAML fenced block 存储（D15-5 golden 六规则）；spec_version 演进与跨版本读取行为（失败+明确错误类别，不静默降级）；未知字段拒绝；类型注册表（七类型）与 legacy 三类型关系。
3. **版本序列与发布协议（域 2/§5.4/§5.5）**：每 Project 版本序列（CAS 对象 = 该 Project 最新发布版本序列，非仓库 HEAD）；发布前校验（freeze commit tree 可达性 + 序列双重校验）；manifest/`parent_commit_oid` = 本 Project 前一发布版本 publication commit；其他 Project 中间发布不影响在途提案有效性；tombstone 保守默认。
4. **CUT 消费（域 3，硬前置门）**：**先起草 [IVP-AI-PM-PROJC-CUT-001] 草案**（复用 PC 0.1.1 形状 + 候选 §8.1 绑定条件七项；Draft 入 protocol/ 并登记目录）→ **Owner 批准该记录前不得实现任何 CUT 消费代码**；批准后实现 registration/摘要/回调/长期 pending/Task 请求（分侧语义按新记录）。
5. **治理与运行不变量（域 5/6）**：Team 全域归属校验、fail-closed、implements 权威分离（ProjC 记录、PC 呈现）；P-9 同款约束（只冻结行为与保留，存储选型随本任务实现期定案并回填 O-8）；Git-only 起步。
6. **O-14 盯守**：两份 DRAFT 上游（DEV-REVIEW-082 关系子契约 / DEV-TASK-122 服务读取契约）评审结论落地时刷新读取挂接面；137 范围 = 设计级关闭项的实现，读取端点实现项（挂接表「留读取实现任务」部分）不在本任务。
7. **测试**：单元 + 集成（tempdir + cognition-fs）；发布协议 CAS 用例（含跨 Project 中间发布不使在途提案过期）；DomainObject golden 规则正反例；双平台（Windows + Linux 容器 `10.1.1.182:8000/builder/rust:1.100.1-slim-musl-v4` uid 1000 既有配方）。

### 2.3 Documentation

- congition feature 分支 + 合并（仓库惯例）；PROJC-CUT 草案（protocol/，Draft）；result/DEV-TASK-137/ 归档；任务/看板回填。

## 3. Non-goals

- 不实现 PC/KB 边界（136/另线）；不实现读取端点中挂接表判定属读取实现任务的项；不动 cognition-fs/pc-catalog 既有 API（仅组合消费）；不改 PC CUT 0.1.1 已批准语义；ProjC 锚仓库创建（Owner GitHub 动作——阻塞项见 §8）；ai-pm 侧消费端实现（ai-pm 线另任务）；生产部署。

## 4. Inputs and constraints

- **TB-016 合规**：已查目录——「ProjC 服务实现」无既有任务覆盖（131 = 设计、136 = PC 侧），新建成立；实现须先查共享能力目录（TB-016）。
- 约束：设计已批准定案（含 Writer 选项 A/§17）不得偏离——偏离 = 修订提案 + Owner 裁决；D15-1（DomainObject 唯一权威=ProjC）/D15-4（禁环境 URL）机械校验落地；零新增外部依赖优先；共享工作树 fetch-first/显式路径；136 线并行改 congition 时的分支协调（开工前核对基线、错峰 rebase）。

## 5. Deliverables

1. congition 分支：ProjC 服务本体（拓扑/DomainObject/发布协议/治理）+ 全量测试；2. IVP-AI-PM-PROJC-CUT-001 草案（Draft，登记目录）；3. CAS/发布协议/golden 规则用例 + 双平台验证证据 + CI 绿；4. result/DEV-TASK-137/ 归档；5. 任务/看板回填。

## 6. Verification baseline

- congition `42772cc` 基线；workspace 全测双平台绿；fmt/clippy/deny 按仓门禁；发布协议用例全过（跨 Project 发布隔离、CAS 拒绝、tombstone）。
- Exit criteria：独立评审（全新代理）完成；BLOCKER/MAJOR 闭环并定向复核；Owner 验收。

## 7. Acceptance criteria

- [x] 七域已批准定案逐项落地或显式偏差提案；Writer 全仓单写单实例可验证（无并发写入口）；
- [x] DomainObject golden 六规则 + 跨版本读取行为测试全过；D15-4 校验落地；
- [x] 发布协议 CAS 用例全过（Project head=版本序列；跨 Project 中间发布隔离）；
- [x] PROJC-CUT 草案交付并登记（CUT 代码实现 = Owner 批准该记录后的独立授权，本任务不实现）；
- [ ] 双平台全量测试绿 + CI 绿（记录 run 链接）；独立评审完成，BLOCKER/MAJOR 闭环并定向复核；
- [ ] result/DEV-TASK-137/ 归档完整；任务/看板状态同步。

## 8. Dependencies and risks

- Dependencies：cognition-fs/pc-catalog（已交付）；ProjC 锚仓库（**Owner 建 GitHub 仓**——与 129 前例同；未建前以 tempdir/本地仓开发与测试，不阻塞启动）；136 线分支协调。
- Risks：单仓 Git 锁下的发布吞吐（V1 顺序执行可接受）；两份 DRAFT 上游评审反转的挂接面刷新（O-14 盯守）；CUT 硬前置门使联调后置（阶段化交付）。

## 9. Authorization boundary

- Authorized：congition 仓内源码/测试/分支/合并（仓库惯例）；IVP-AI-PM-PROJC-CUT-001 **草案**（dev-ai-om protocol/，Draft + 目录登记）；dev-ai-om 任务/result 归档。
- Prohibited：CUT 消费代码实现（PROJC-CUT 批准前）；PC/KB 边界实现；PC CUT 0.1.1 与任何协议已批准语义变更；cognition-fs/pc-catalog API 改动；ProjC 锚仓库远端创建；生产部署。
- Authorization source：Owner 2026-12-24「批准」131 设计候选（实现任务可立项）。
- Stop conditions：发现设计缺口/矛盾无法消化（上报 Owner）；PROJC-CUT 起草发现与 PC 0.1.1 形状实质冲突（上报，不私定绑定语义）。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-24 | 控制会话 | 任务立项（Ready；131 设计已批准）；登记索引/看板；派发提示词交 Owner | 本文件；dev-ai-om 提交 |

## 11. Status log

- 2026-12-24: Created as **Ready**（Owner 批准 131 设计后立项；派发提示词交 Owner）。Actor：控制会话。
- 2026-12-24: **CI 证据缺口登记（控制会话）**——工作流 roomkit-fs-unix.yml 仅 main/roomkit 分支触发，分支 push 无 run（136 先例一致）：**MSRV 1.94.0 门为合并时验证项**。合并流程（评审通过 + Owner 验收后）：手动 squash → push main 触发 CI → 核验 workspace 全测（cognition-fs+pc-catalog+pc-service+projc-service）+ fmt + clippy -D warnings @ 1.94.0 全绿方为合并完成；失败即为合并阻塞项回修复轮。本地双平台 92/0（1.100.1）为主评审证据。另：本地未推四笔（含 135 线 TBD-S1/OPS-001 草案 e555afa7 与本任务回填）已由控制会话 rebase 合流入主线（原 312e541b→e555afa7 等，内容不变）。Actor：控制会话。
- 2026-12-24: DEV-REVIEW-141 定向复核**通过**（6/6 CLOSED，无 PARTIAL/新增发现；修复轮 `71f60b8` 仅触 crates/projc-service 七文件、上游 crate delta 0 行、独立 worktree 复跑 workspace 全绿 +1/+1 对账成立、fmt/clippy 通过）。**达 Owner 验收质量**——待 Owner 验收 + 三项待裁（DV-1…DV-9 裁决 / PROJC-CUT Draft 0.1.0 blob `8b6f1926` 批准 / ProjC 锚仓库创建时点）。报告 blob `e113eeb1` @ `45df2821`。Actor：原评审代理（定向复核）；记录：控制会话。
- 2026-12-25: **Owner「143 批准」→ [PROJC-CUT](../../../../protocol/IVP-AI-PM-PROJC-CUT-001.md) Draft → Approved 0.1.0**（含修订轮 1 的 M-1…M-6，协议 blob `6ae99aa1` 基础上批准；协议 §15 批准行 + 目录同步）。**口径**：批准≠实现授权——CUT 消费实现须另立任务独立授权；§13 守卫「ProjC 权威仓库建立前不得对任何 CUT 报告 `accepted`」随批准继续有效；Q-11 `project_id` 形态细则随批准生效（M-3 规则集以 congition `71f60b8` 实态为准）。**DEV-REVIEW-143 续轮定向复核仍在后台执行**——结果返回后随登记回填；若复核发现未闭合项，立即呈报 Owner 并提修正路径。137 本体待裁收窄为两项：DV-1…DV-9 裁决 + ProjC 锚仓库创建时点（随 Owner 验收一并呈请）。Actor：Owner；记录：控制会话。
- 2026-12-24: DEV-REVIEW-141 独立评审返回 **ACCEPT WITH CHANGES**（0 BLOCKER / 1 MAJOR / 4 MINOR）：F-1（MAJOR）DEV-REVIEW-139 F-1 同款 172.16/12 缺陷经 DV-5 判例复制带入 projc-service（d15_4.rs:109）——pc-service 源头由 136 线协同修复；F-2 manifest 表示偏差须补 DV-9、F-3 authority 接缝空 tenant 须登记边界、F-4 崩溃孤儿文件恢复未定义、F-5 披露/工程小项。**硬前置门通过**（分支零 CUT 消费代码，门保持关闭）；DV-1…DV-8 表态（DV-5 方法恰当执行须改→F-1；其余恰当/知悉）；PROJC-CUT 草案达评审基线；Windows workspace 复跑 92/0。**尚未达验收**：修复轮 + 定向复核后提请。修复轮代理已由控制会话按 2026-12-24 授权直接启动。报告 blob `2968dc61` @ `c4315f15`。Actor：独立评审代理；记录：控制会话。

## 12. Completion / closure

实现经独立评审闭环 + Owner 验收后标记 Completed；CUT 消费实现随 PROJC-CUT 批准另授权。

## 9. 交付记录（2026-12-24，DEV-TASK-137 实现会话）

- **代码**：`feat/projc-service-task-137` @ `2966af4`（基于 congition main `f4c0027`），新增 `crates/projc-service` 25 文件；七域实现与测试覆盖见 [result/DEV-TASK-137/README.md](../../../../result/DEV-TASK-137/README.md) §3；偏差/待裁见其 §5（DV-1…DV-8）。
- **验证**：Windows `cargo test -p projc-service` **92/0**（85 单元 + 7 e2e + doc-test）；Linux 容器 `10.1.1.182:8000/builder/rust:1.100.1-slim-musl-v4`（uid 1000）**85 + 7 / 0**；双平台 fmt 通过 + clippy 零告警（Linux `-D warnings`）。CI：分支未 push，合并后产出（136 先例）。
- **PROJC-CUT 草案**：`protocol/IVP-AI-PM-PROJC-CUT-001.md` Draft 0.1.0（blob `8b6f1926` @ `d62f2321`），`protocol/catalog/README.md` 已登记；七项绑定条件对照见草案 §16。**硬前置门保持关闭：Owner 批准前零 CUT 消费代码。**
- **待办**：独立评审（全新代理）→ 定向复核 → Owner 验收 → 合并 squash + 回填 Completed；PROJC-CUT 评审与批准为独立线（批准后另立任务实现 CUT 消费）。
- 2026-12-25: **Owner「按推荐」验收 → Completed + DV-1…DV-9 全裁 + 锚仓库时点裁定**。①**验收**：In Review → Completed；实现 rebase 于 congition main `60fe2bc`（136 已并入）→ 快进合入 **`f8b748b`**（2 提交重放零冲突；**组合树 projc-service 94/0 控制会话亲跑**——86 单元 + 8 e2e；CI run `51784556031` main push 触发）；事故备注：主检出（feat/pc-service-task-136-fixes）误 rebase 一次——git 跳过全部已并提交、分支指到 main tip，无内容损失（136 已 squash 合并、分支按清理惯例本应删除）。②**DV 全裁（按推荐）**：DV-1 确认 fence 冻结；DV-2 已随 PROJC-CUT 批准定案；DV-3 确认 fs 直写边界；DV-4 知悉（强化）；DV-5 确认判例复制维持（提取另立）；DV-6 维持三边界同 "1.0"；DV-7/DV-8 知悉；**DV-9 确认采纳单数组 + member_kind 形态**（golden vectors 按此产出）；F-3 authority 接缝 TODO 随 authority 接线任务。③**锚仓库时点**：随首个 CUT 消费实现立项创建（§13 守卫确保此前零 accepted 误报；建仓为 Owner GitHub UI 动作）。Actor：Owner；记录：控制会话。
