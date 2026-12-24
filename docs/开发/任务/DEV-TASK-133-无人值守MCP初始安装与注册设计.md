# DEV-TASK-133 — 无人值守 MCP 初始安装与注册设计（web → SEM → Runner）

- Task ID: `DEV-TASK-133`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN + DOCUMENTATION`
- Status: **Completed**（Owner 2026-12-24 批准：设计候选 blob `b4879653` + 协议 IVP-SEM-RUNNER-INSTALL-001 Approved 0.1.0；OC-1…OC-5 确认；F-1 修复方向确认；OC-4 备选 DPAPI 存续未采纳。实现任务可立项——SEM + window-runner 双仓）
- Authorization: **Authorized（设计/文档，dev-ai-om 内）** — Owner 功能需求即设计立项授权；实现须独立授权任务
- Last Updated: `2026-12-24`
- Owner: Idevance 项目 Owner
- Execution Links: [设计候选](../../认知/无人值守MCP初始安装-设计候选-2026-12-24.md)（blob `a15e7968`）· [IVP-SEM-RUNNER-INSTALL-001 草案](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md)（blob `b3ff3055`）· [DEV-REVIEW-133 评审请求](../评审/DEV-REVIEW-133-无人值守MCP初始安装设计-评审-请求-2026-12-24.md)（blob `80a7faaf`）· [独立评审结果（APPROVE WITH CHANGES）](../../../result/DEV-TASK-133/DEV-REVIEW-133-独立评审结果-2026-12-24.md)（blob `8ef71bd5`）
- Result Directory: `result/DEV-TASK-133/` — 评审归档时创建
- Related: [DEV-决策-019](../决策/DEV-决策-019-HCI-01前端线与立项裁决.md) D19-2（execution 查询路由——同属 SEM/Runner 线后端补齐）、[IVP-SEM-RUNNER-DATA-001](../../../protocol/IVP-SEM-RUNNER-DATA-001.md)（已批准 v1.0.0）、[IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md)（分发制品）、[DEV-TASK-113](DEV-TASK-113-sem-runner-loops.md)（enrollment 现状）、TB-013（cpk_ 密钥边界）
- Source baseline: `Idevance/dev-ai-om` main（开工时钉住）；`Idevance/window-runner`（WPF enrollment 面板已产品化 d1b1628）；`Idevance/sem`（SEM ops console 已上线）；生产 SEM 身份 `sem-identity-f3ed8b3a`（2026-12-23 切换后，Runner re-enroll pending Owner）

## 1. Objective

产出 **无人值守 MCP 初始安装与注册设计候选**：Runner 已 enrollment 的机器上，经 web(SEM ops console) → SEM → Runner 的受控命令链，远程完成 MCP/Harness 运行时的下载、静默安装、MCP 注册信息写入与启动验证——**全程无需人工到场**。完成 = 设计候选经独立评审 + Owner 批准，实现任务可立项。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

设计者开工前必须实读（钉住精确 blob/SHA）：

1. [执行边界：SEM、Runner、Harness 与 MCP](../../认知/执行-边界-SEM-运行器-执行框架-MCP.md)（Runner 职责边界——本任务须显式裁定「Runner 作为初始安装执行器」的边界关系并提请 Owner 确认边界表述修订）
2. [IVP-SEM-RUNNER-DATA-001](../../../protocol/IVP-SEM-RUNNER-DATA-001.md)（**已批准 v1.0.0**）——Runner 数据/执行通道：安装命令的协议载体候选
3. [IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md)（Draft 0.1.0）——分发制品/manifest/SHA-256 模式（安装包分发的形态基础；TBD-1…5 与本任务的关系须显式）
4. [DEV-TASK-113](DEV-TASK-113-sem-runner-loops.md)：生产 enrollment 现状（WPF first-run enrollment 面板、computer/runner/identity 分层、2026-12-23 SEM 切换后 re-enroll pending Owner）
5. TB-013（cpk_ 密钥只进 Harness MCP config）、TB-002/TB-004（服务间认证）、[DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md)（cognition 服务身份）、[DEV-决策-019](../决策/DEV-决策-019-HCI-01前端线与立项裁决.md) D19-2（execution 查询路由——SEM/Runner 线后端补齐判例）
6. `Idevance/window-runner`（enrollment 面板/调试模式分层/部署形态）、`Idevance/sem`（ops console）、`Idevance/ai-pm-frontend`（semops 页面——SEM ops web 入口现状）

### 2.2 Design（须产出的设计决策域）

1. **执行边界裁定（设计核心）**：「Runner 作为初始安装执行器」与执行边界（Runner 只启动/监督 Harness）的关系——安装是机器准备面（一次性），不是 Harness 监督职责扩张；边界表述修订提请 Owner 确认（对照 DEV-决策-013 WS-0 安装/更新/清理授权先例）；
2. **命令通道**：SEM → Runner 的初始安装命令协议（扩展 IVP-SEM-RUNNER-DATA-001 v1.0.0 或新协议记录；命令鉴权（TB-002 链 Runner 已 enrollment）/幂等/审计/失败重试）；
3. **安装包分发**：MCP/Harness 运行时制品来源与形态（复用 IVP-RUNNER-DIST-001 download/ 制品收纳模式 or SEM 分发；OpenCode/Harness 运行时形态盘点——TBD 待实查 npm/二进制形态）；
4. **MCP 注册信息**：安装后的 MCP 注册（cpk_/凭据按 TB-013 只进 Harness MCP config 的生成与安全传递；MCP server 注册信息写入 Harness 配置）；凭据传递路径的安全设计（不得经日志/明文）；
5. **状态回报与呈现**：安装进度/结果（Runner → SEM → web ops console 呈现；失败可重试）；
6. **安全与幂等**：安装包校验（SHA-256 + 可选签名）、命令幂等（重复命令不重复安装）、审计、失败清理/重装；
7. **web ops console 交互**：发起初始安装的 UI/权限（谁可触发）/确认流。

### 2.3 Documentation

- 设计候选（docs/认知/ 或 docs/设计/，结构对齐 PC 候选：决策清单/决策域/开放清单）；
- 协议修订提案（IVP-SEM-RUNNER-DATA-001 修订或新协议）；
- 派发材料与 DEV-REVIEW-133 评审请求。

## 3. Non-goals

- 不实现代码（实现须独立授权任务，SEM/window-runner 双仓）；
- 不改 enrollment/重注册流程与身份模型（re-enroll pending Owner 另线）；
- 不设计 Runner 自动更新（另立 DEV-TASK-132，两者共享分发基础设施的关系须在设计中显式）；
- 不定 cpk_/凭据的具体值与分发实施（安全传递路径设计归本任务，值随实现任务）；
- 不设计 Harness 运行时本体（OpenCode 形态盘点仅登记）。

## 4. Inputs and constraints

- **TB-016 合规声明**：已查目录与任务线——「无人值守 MCP 初始安装设计」无既有任务/设计覆盖（TB-007 bootstrap Draft 仅覆盖任务分发 bootstrap，不含 MCP 安装），新建成立。
- 约束：协议扩展须走编写标准；执行边界修订须 Owner 确认（设计候选显式提出）；安全设计须过安全评审关注（cpk_/凭据传递）；设计文档中文；dev-ai-om 主线小步提交。

## 5. Deliverables

1. 设计候选（含执行边界修订提案）；
2. 协议修订提案或新协议草案；
3. DEV-REVIEW-133 评审请求；
4. 任务文件/看板/result 归档。

## 6. Verification baseline

- Source baseline：window-runner/sem 仓库开工时 HEAD 钉住；dev-ai-om main 钉住。
- Coverage：执行边界裁定/命令通道/安装包分发/注册信息/状态回报/安全幂等/web 交互——逐项有定案或显式开放+责任方。
- Exit criteria：独立评审（全新代理）完成；BLOCKER/MAJOR 闭环；Owner 批准后实现任务可立项。

## 7. Acceptance criteria

- [ ] 设计候选覆盖 §2.2 八个决策域，每项有定案或显式开放+责任方；
- [ ] 执行边界修订提案显式（Runner-as-installer 的表述与限制条件）；
- [ ] 安全设计过安全评审关注点（凭据传递/审计/幂等），cpk_ 边界不破 TB-013；
- [ ] 独立评审（非作者）完成，BLOCKER/MAJOR 闭环并定向复核；
- [ ] result/DEV-TASK-133/ 归档完整；任务/看板状态同步。

## 8. Dependencies and risks

- Dependencies：IVP-SEM-RUNNER-DATA-001（已批准 v1.0.0——命令载体基础）；IVP-RUNNER-DIST-001（Draft——制品模式）；生产 enrollment 现状。
- Risks / blockers：Runner-as-installer 的执行边界裁定需 Owner 确认（设计须显式提案）；cpk_/凭据传递的安全面；无人值守机器的失败恢复（半安装状态）。

## 9. Authorization boundary

- Authorized actions：dev-ai-om 内设计候选/协议提案/任务文件/评审文件/归档（主线小步提交）。
- Prohibited actions：sem/window-runner/ai-pm 任何源码修改；协议状态变更；实现；真实凭据操作。
- Authorization source：Owner 2026-12-24 功能需求（web → SEM → 发起初始 MCP，无人值守机器免远程安装），「按照你的推荐执行」流程立项。
- Stop conditions：设计过程中发现 Runner-as-installer 与执行边界实质冲突且 Owner 未裁定；安全评审发现凭据传递不可安全落地。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-24 | 控制会话 | 任务立项（Ready·Authorized 设计/文档）；登记索引/看板；派发提示词交 Owner | 本文件；dev-ai-om 提交 |
| 2026-12-24 | 设计执行代理（DEV-TASK-133 派发） | 基线实读钉住（dev-ai-om `9367e92d`；smark-sem `2c9cc27b`；smark-window-runner `e18a8bc6`；执行边界/DATA-001/OPS-001/DIST-001 精确 blob 见设计候选 §1）；OpenCode 运行时形态 web 实查（§5.1 盘点） | 设计候选 §1 |
| 2026-12-24 | 设计执行代理 | 设计候选 V0.1 落盘（八域定案 + 执行边界修订提案 R-133-1…4 + Owner 确认点 OC-1…OC-4 + 开放清单 O-1…O-9） | `docs/认知/无人值守MCP初始安装-设计候选-2026-12-24.md` @ `ea4ce40d`（blob `a15e7968`） |
| 2026-12-24 | 设计执行代理 | 新协议草案 IVP-SEM-RUNNER-INSTALL-001 0.1.0 落盘并登记目录（裁定：不扩 DATA-001 冻结线路，新建记录复用 identity/data 会话与门） | `protocol/IVP-SEM-RUNNER-INSTALL-001.md` @ `4ab2b82f`（blob `b3ff3055`）；catalog 登记 |
| 2026-12-24 | 设计执行代理 | DEV-REVIEW-133 独立评审请求发出；任务文件/看板回填；result 骨架建立 | `docs/开发/评审/DEV-REVIEW-133-无人值守MCP初始安装设计-评审-请求-2026-12-24.md`；本文件；看板 |
| 2026-12-24 | 独立评审代理（DEV-REVIEW-133，非作者全新会话） | 独立评审执行完毕：**APPROVE WITH CHANGES**（0 BLOCKER / 1 MAJOR / 9 MINOR）——F-1（MAJOR）协议草案 §5.6.1 journal 落全 payload 与 §5.6.5 不得含 credential.value 规范互斥 + 重启恢复凭据不可得语义缺口；F-2…F-8/F-11 八项 MINOR（TB-013 线路确认点、download_url query 脱敏、install_dir 根护栏、version_command_args 可执行绑定、WS-0 引用编号、双命名体制成文、状态机文本歧义、卫生项合集）；F-9 catalog 相邻行版本陈旧（已由控制会话修正）；F-10 任务契约七/八域表述差（无需回改）；§5.1 OpenCode 盘点时效性经外查成立；评审目标与 10 份输入 blob 零漂移（起草提交经 rebase 重写 f918daf1/3b928cbf，blob 内容寻址证明零漂移）；**§9 停止条件未触及** | [评审结果](../../../result/DEV-TASK-133/DEV-REVIEW-133-独立评审结果-2026-12-24.md)（blob `8ef71bd5`）；dev-ai-om main `25de9e54` |
| 2026-12-24 | 修复执行会话（DEV-TASK-133 修复轮） | 按 DEV-REVIEW-133 修订两份（+63/−35：F-1 journal 凭据脱敏视图 + 重启凭据不可得语义、OC-4 备选呈报等）；经共享工作树提交链归一入主线（`75fb8caa`）。逐项处置对照与定向复核待修复会话报告回填/派发 | 设计候选 blob `a15e7968`→`b4879653`；协议 blob `b3ff3055`→`130baeeb`；dev-ai-om main `75fb8caa` |
| 2026-12-24 | 原独立评审代理（同会话定向复核） | 定向复核**通过**：F-1（MAJOR）+ F-2…F-8/F-11 九项 CLOSED 逐项核证（journal 凭据脱敏视图化解 §5.6 互斥、§5.6.4 重启凭据不可得终态 + 单槽重入重试、OC-4 备选仅呈报未私定、根护栏/可执行绑定/双命名/stale 与 progress 语义全落）；TB-013 零回归（全文 cpk_ 仅剩 kind 枚举名非值）；Draft/0.1.0 未私改；F-9（catalog `b168de24`）/F-10 确认；3 条非阻塞残留观察（expect_exit_code 值域、reason=/reason_code 措辞统一——随实现任务消化；OC-5 措辞滞后——控制会话已同步） | [定向复核](../../../result/DEV-TASK-133/DEV-REVIEW-133-定向复核-2026-12-24.md)（blob `706495bb`）；dev-ai-om main `be81101f` |
| 2026-12-24 | **Owner**（记录：控制会话） | **批准**（「go」）：①设计候选 + 协议 IVP-SEM-RUNNER-INSTALL-001 Draft 0.1.0 → **Approved**；②OC-1…OC-5 确认（含 OC-5 = offer payload 线路传输 + SEM 密文存储的 TB-013 偏差批准）；③F-1 修复方向确认；OC-4 备选（DPAPI 存续）未采纳、维持凭据瞬时持有语义。任务 **In Review → Completed**；实现任务（SEM + window-runner 双仓）可立项 | 协议 §15 变更历史「0.1.0（批准）」行；本文件；看板 |

## 11. Status log

- 2026-12-24: Created as **Ready / Authorized**（Owner 功能需求按设计先行流程立项）。Actor：控制会话。
- 2026-12-24: 设计候选 + 协议草案交付，评审请求发出 → **In Review（待独立评审）**。执行边界修订提案（R-133-1…4 / OC-1…OC-4）待 Owner 确认；凭据面 O-3/O-4 为实现级阻塞项（设计不阻塞）。Actor：设计执行代理。
- 2026-12-24: DEV-REVIEW-133 独立评审返回 **APPROVE WITH CHANGES**（F-1 凭据/journal 规范互斥为唯一 MAJOR；停止条件未触及）。维持 **In Review**：待修复轮（F-1 须定 journal 凭据脱敏视图 + 重启后凭据不可得语义；OC-4 备选呈报 Owner）→ 定向复核 → Owner 批准（含 OC-1…OC-4 与执行边界修订提案）。Actor：独立评审代理；记录：控制会话。
- 2026-12-24: 修复轮交付入主线（设计候选 blob `b4879653`、协议 blob `130baeeb` @ main `75fb8caa`）。维持 **In Review**：定向复核 → Owner 批准（含 OC-1…OC-4 与 F-1 修复方向确认）。Actor：修复执行会话；归一与记录：控制会话。
- 2026-12-24: DEV-REVIEW-133 定向复核**通过**（11/11 CLOSED；3 条非阻塞残留观察登记于复核报告，OC-5 措辞滞后已同步）。**待 Owner 批准**：批准内容 = 设计候选 + 协议草案 0.1.0 状态升级 + OC-1…OC-5 确认点（含 F-1 修复方向）；批准后 SEM/window-runner 实现任务可立项。Actor：原评审代理（定向复核）；记录：控制会话。
- 2026-12-24: **In Review → Completed**——Owner「go」批准（设计候选 + 协议 Approved 0.1.0 + OC-1…OC-5 + F-1 修复方向；DPAPI 备选未采纳）。实现任务立项由控制会话随后交付（迁移顺序 §13 ②：O-3/O-4 凭据面实现级定案随实现任务）。Actor：Owner；记录：控制会话。

## 12. Completion / closure

设计候选经独立评审闭环 + Owner 批准后标记 Completed；实现任务（SEM + window-runner 双仓）可立项。
