# DEV-TASK-132 — Runner 自动更新功能设计（Windows / Linux）

- Task ID: `DEV-TASK-132`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN + DOCUMENTATION`
- Status: **Completed**（Owner 2026-12-24 批准：设计候选 blob `d02f21d5` + DIST-001 0.2.0 修订提案批准并合并——协议记录已升 **Approved 0.2.0**。实现任务可立项——window-runner/linux-runner 双仓；O-10 归属模型为实现立项前置）
- Authorization: **Authorized（设计/文档，dev-ai-om 内）** — Owner 功能需求即设计立项授权；实现须独立授权任务
- Last Updated: `2026-12-24`
- Owner: Idevance 项目 Owner
- Execution Links: [设计候选](../../认知/Runner-自动更新-设计-候选-2026-12-24.md)（blob `a2c6e978`）· [DIST-001 0.2.0 修订提案](../../认知/Runner-自动更新-协议修订提案-IVP-RUNNER-DIST-001-0.2.0-2026-12-24.md)（blob `275bc265`）· [DEV-REVIEW-132 评审请求](../评审/DEV-REVIEW-132-Runner-自动更新设计-评审-请求-2026-12-24.md)（blob `646e1c8d`）· [独立评审结果（CHANGES_REQUIRED）](../../../result/DEV-TASK-132/DEV-REVIEW-132-独立评审结果-2026-12-24.md)（blob `26058c7a`）
- Result Directory: `result/DEV-TASK-132/` — 评审归档时创建（骨架已建立）
- Related: [IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md)（Runner 分发制品，Draft 0.1.0）、[DEV-决策-013/决策包-007](DEV-决策-包-007-ws0-负责人-解析.md)（WS-0 生命周期与清理）、[DEV-TASK-113](DEV-TASK-113-sem-runner-loops.md)（Runner resident loop 现状）
- Source baseline: `Idevance/dev-ai-om` main（开工时钉住）；`Idevance/window-runner`（WPF Desktop Agent，部署 @ `C:\idevance\window-runner`，enrollment 面板已产品化）；`Idevance/linux-runner`（daemon + musl 静态构建）；`Idevance/ai-pm-frontend`（Runner 下载块已入 main）

## 1. Objective

产出 **Windows / Linux Runner 自动更新功能设计候选**：Runner 具备版本发现、下载校验、本地替换与自动重启/回滚的完整自动更新能力，无需人工远程到场升级。完成 = 设计候选经独立评审 + Owner 批准，Runner 自动更新实现任务可立项。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

设计者开工前必须实读（钉住精确 blob/SHA）：

1. [IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md)（Draft 0.1.0）：Runner 分发制品协议——`download/` 制品收纳进前端镜像、固定文件名、`manifest.json`（§5 模式；JSON Schema 化 = TBD-1）、SHA-256 完整性、TBD-1…5 开放项
2. [DEV-决策-013/决策包-007](DEV-决策-包-007-ws0-负责人-解析.md)：Runner 生命周期与清理边界（安装/更新/清理的授权与门禁）
3. [DEV-TASK-113](DEV-TASK-113-sem-runner-loops.md) 现状：Windows WPF Desktop Agent（tray app，单进程，enrollment 面板产品化 d1b1628）与 Linux daemon 的运行形态
4. `Idevance/window-runner` 仓库（WPF/.NET 10；部署 @ `C:\idevance\window-runner`；enrollment/调试模式分层）与 `Idevance/linux-runner` 仓库（daemon；musl 静态构建单文件）——运行形态/安装形态/权限模型
5. [执行边界：SEM、Runner、Harness 与 MCP](../../认知/执行-边界-SEM-运行器-执行框架-MCP.md)（Runner 职责边界——自动更新是 Runner 自身生命周期管理，不是 Harness 监督职责的扩张，但边界表述须在设计中显式）
6. [DEV-TASK-129](DEV-TASK-129-PC-共享能力目录-内容写入.md) 交付的 platform 锚仓库（version 清单未来落点候选，仅登记不预设）

### 2.2 Design（须产出的设计决策域）

1. **版本发现**：manifest 来源与检查机制（复用/修订 IVP-RUNNER-DIST-001 的 download/ 制品模式 vs SEM 侧推送；检查周期/触发条件）；manifest 字段（版本、下载 URL、SHA-256、发布说明、强制/可选语义——TBD-1 的 JSON Schema 定案机会）；
2. **更新策略**：自动/手动确认边界；更新窗口（Runner 执行任务期间禁止替换——空闲判定与排队）；强制版本（安全修复）与可选版本语义；版本单调性（防降级）；
3. **Windows（WPF）特有**：运行中进程的自更新方案（退出→替换→重启的最小中断模式；辅助更新器/计划任务 vs 应用内自替换的取舍）；权限与目录（`C:\idevance\window-runner` 写入权限、服务账户模型）；
4. **Linux（daemon）特有**：binary 替换 + systemd restart 编排；musl 静态二进制替换；systemd 单元与新版本健康检查；
5. **校验与安全**：SHA-256 完整性（DIST-001 已定）+ 版本签名/哈希防篡改取舍；防降级；下载失败/校验失败的清理；**回滚**：新版本启动失败自动回退旧版本；
6. **协议**：更新检查/下载协议定案（修订 IVP-RUNNER-DIST-001 或新协议记录）；与 SEM ops 的集成点（运维台呈现 Runner 版本/更新状态；（可选）运维触发更新）；
7. **身份保持**：更新不重置 enrollment 身份/凭据（与重注册流程严格分离）；
8. **执行中任务保护**：任务执行期间禁止替换二进制（resident loop 感知与更新排队）。

### 2.3 Documentation

- 设计候选（docs/认知/，结构对齐 PC 候选：决策清单/决策域/开放清单）；
- 协议修订提案（IVP-RUNNER-DIST-001 修订或新协议记录）；
- 派发材料与 DEV-REVIEW-132 评审请求。

## 3. Non-goals

- 不实现代码（实现须独立授权任务）；
- 不改 enrollment/注册流程与身份模型；
- 不做 SEM 服务端改动设计（SEM ops 呈现为集成点声明）；
- 不设计 Harness/MCP 安装（另立 DEV-TASK-133）；
- 不处理 ai-pm-frontend（下载块已交付）。

## 4. Inputs and constraints

- **TB-016 合规声明**：已查目录与任务线——「Runner 自动更新设计」无既有任务/设计覆盖（IVP-RUNNER-DIST-001 只定义分发制品形态，不含 Runner 侧自动更新机制），新建成立。
- 约束：设计须与 IVP-RUNNER-DIST-001 的制品/manifest 模式兼容或显式提出修订提案；Windows/Linux 差异显式；设计文档中文；dev-ai-om 主线小步提交（fetch-first、显式路径）。

## 5. Deliverables

1. 设计候选 `docs/认知/Runner-自动更新-设计-候选-<日期>.md`（决策清单/决策域/开放清单，PC 候选式）；
2. 协议修订提案或新协议草案；
3. DEV-REVIEW-132 评审请求；
4. 任务文件/看板/result 归档。

## 6. Verification baseline

- Source baseline：window-runner/linux-runner 仓库开工时 HEAD 钉住；dev-ai-om main 钉住。
- Coverage：版本发现/策略/双平台替换/校验安全/回滚/身份保持/任务保护/SEM ops 集成——逐项有定案或显式开放+责任方。
- Exit criteria：独立评审（全新代理）完成；BLOCKER/MAJOR 闭环；Owner 批准后实现任务可立项。

## 7. Acceptance criteria

- [ ] 设计候选覆盖 §2.2 八个决策域，每项有定案或显式开放+责任方；
- [ ] Windows/Linux 双平台方案分别完整（含运行中替换与回滚）；
- [ ] 与 IVP-RUNNER-DIST-001/TB-007/enrollment 的边界引用精确；
- [ ] 独立评审（非作者）完成，BLOCKER/MAJOR 闭环并定向复核；
- [ ] result/DEV-TASK-132/ 归档完整；任务/看板状态同步。

## 8. Dependencies and risks

- Dependencies：IVP-RUNNER-DIST-001（Draft——自动更新设计可推进，其 TBD-1 JSON Schema 可在本设计中一并定案或衔接）。
- Risks / blockers：Windows 运行中 WPF 进程替换方案的平台约束；enrollment 身份与更新的耦合风险（设计须严格分离）。

## 9. Authorization boundary

- Authorized actions：dev-ai-om 内设计候选/协议提案/任务文件/评审文件/归档（主线小步提交）。
- Prohibited actions：window-runner/linux-runner 任何源码修改；协议状态变更；实现。
- Authorization source：Owner 2026-12-24 功能需求（Runner 自动更新 + 无人值守 MCP 初始安装，「按照你的推荐执行」流程立项）。
- Stop conditions：设计过程中发现与执行边界/IVP-RUNNER-DIST-001 的实质冲突且无法以修订提案消化。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-24 | 控制会话 | 任务立项（Ready·Authorized 设计/文档）；登记索引/看板；派发提示词交 Owner | 本文件；dev-ai-om 提交 |
| 2026-12-24 | 设计执行代理（DEV-TASK-132） | 基线实读并钉住（dev-ai-om `9367e92d`；smark-window-runner `e18a8bc6`；smark-linux-runner `6bfcb6b4`）；产出设计候选（八域 16 项定案 + 9 项开放）与 IVP-RUNNER-DIST-001 0.2.0 修订提案（含 TBD-1 schema 草案、TBD-U1…3）；任务文件入库 | [设计候选](../../认知/Runner-自动更新-设计-候选-2026-12-24.md)·[修订提案](../../认知/Runner-自动更新-协议修订提案-IVP-RUNNER-DIST-001-0.2.0-2026-12-24.md)·[评审请求](../评审/DEV-REVIEW-132-Runner-自动更新设计-评审-请求-2026-12-24.md)·dev-ai-om `13a8ea1a` |
| 2026-12-24 | 设计执行代理（DEV-TASK-132） | 任务文件 §10/§11 回填；`result/DEV-TASK-132/` 骨架；看板行同步（Ready→In Review） | 本文件；`result/DEV-TASK-132/README.md`；看板提交 |
| 2026-12-24 | 独立评审代理（DEV-REVIEW-132，非作者全新会话） | 独立评审执行完毕：**CHANGES_REQUIRED**（0 BLOCKER / 5 MAJOR / 9 MINOR / 7 NOTE）——M-1 防降级/回滚语义矛盾（lastApplied 时机未定义，域2 与域5.4 按字面互斥）、M-2 drain 硬门未指明协议机制（未引用 draining/accepting_work 旗标 + 长轮询竞态）、M-3 悬挂执行使 drain 无限阻塞且 update-pending 停轮询致 release 路径不可达、M-4 Windows 崩溃窗口枚举不完整（自检 SHA 失配分支 + 步骤 3 与看门狗注册间）、M-5 Linux 权限模型缺口（服务账户 5 类写面无 D3-2 前置检查）；9 MINOR 含看门狗 `Local\` 会话 Mutex 跨会话误判（仓库实查依据）、update_state 枚举缺项等；7 NOTE；对 §7 三薄弱点逐条表态（两项「同意但有更严重遗漏」）；八域无静默缺口、域6 对 Approved 协议零越权、域7 身份分离严格通过、required=true 无绕过路径；两 runner 仓库 HEAD 与钉住一致 | [评审结果](../../../result/DEV-TASK-132/DEV-REVIEW-132-独立评审结果-2026-12-24.md)（blob `26058c7a`）；dev-ai-om main `4aa5cf7e` |
| 2026-12-24 | 修复执行会话（DEV-TASK-132 修复轮） | 按 DEV-REVIEW-132 修订两份（+82/−38）；经共享工作树提交链归一入主线（`89798b02`）。逐项处置对照已随修复报告交付（M-1 lastApplied 时机定案+回滚例外/M-2 draining+accepting_work 旗标即心跳/M-3 queued_for_drain 超限告警/M-4 看门狗前置+自检失配分支/M-5 D4-3 五写面前置检查；m-1…m-9、n-1…n-7 全采纳） | 设计候选 blob `a2c6e978`→`d02f21d5`；DIST-001 0.2.0 提案 blob `275bc265`→`eac1dd01`；dev-ai-om main `89798b02` |
| 2026-12-24 | 原独立评审代理（同会话定向复核） | 定向复核**通过**：21/21 项 CLOSED（5 MAJOR / 9 MINOR / 7 NOTE 全采纳），无 NOT CLOSED、无阻塞型 PARTIAL；drain 语义专项扫描无新洞；越界检查通过（仅触两份目标文件，八域框架未动，DIST-001 0.1 兼容与 DATA-001/OPS-001 冻结语义零冲突）；残余 R-1…R-5 全 NOTE 级随实现任务随行（.prev 缺失分支/O-7 演算算术勘误/O-9 追因留痕等）；**复核声明达「Owner 批准后实现任务可立项」质量** | [定向复核](../../../result/DEV-TASK-132/DEV-REVIEW-132-定向复核-2026-12-24.md)（blob `dbbc611c`）；dev-ai-om main `f5c01a55` |
| 2026-12-24 | **Owner**（记录：控制会话） | **批准**（「go」）：①设计候选 blob `d02f21d5`；②DIST-001 0.2.0 修订提案 blob `eac1dd01` 批准并**合并入协议记录**（[IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md) Draft 0.1.0 → **Approved 0.2.0**，§11 修订记录）。任务 **In Review → Completed**；实现任务（window-runner/linux-runner 双仓）可立项——O-10 归属模型为实现立项前置（随实现任务设计期定案） | 协议 §11 修订记录「0.2.0」行；本文件；看板 |

## 11. Status log

- 2026-12-24: Created as **Ready / Authorized**（Owner 功能需求按设计先行流程立项）。Actor：控制会话。
- 2026-12-24: **Ready → In Review**（设计执行代理）：设计候选 + 修订提案 + 评审请求交付，提交 `13a8ea1a`；执行边界/实现授权未变——本任务仍限设计/文档，实现须独立授权。Actor：设计执行代理（DEV-TASK-132）。
- 2026-12-24: DEV-REVIEW-132 独立评审返回 **CHANGES_REQUIRED**（5 MAJOR / 9 MINOR / 7 NOTE，无 BLOCKER）。维持 **In Review**：待修复轮（M-1…M-5 有界文本修订——防降级/回滚语义、drain 协议机制、悬挂告警路径、Windows 崩溃窗补全、Linux 权限前置检查）→ MAJOR 定向复核 → Owner 批准。Actor：独立评审代理；记录：控制会话。
- 2026-12-24: 修复轮交付入主线（设计候选 blob `d02f21d5`、DIST-001 0.2.0 提案 blob `eac1dd01` @ main `89798b02`）。维持 **In Review**：MAJOR 定向复核 → Owner 批准。Actor：修复执行会话；归一与记录：控制会话。
- 2026-12-24: DEV-REVIEW-132 定向复核**通过**（21/21 CLOSED；残余 R-1…R-5 全 NOTE 随实现任务随行）。**待 Owner 批准**：批准内容 = 设计候选 + DIST-001 0.2.0 修订提案；批准后 window-runner/linux-runner 实现任务可立项（O-10 归属模型定案为实现立项前置）。Actor：原评审代理（定向复核）；记录：控制会话。
- 2026-12-24: **In Review → Completed**——Owner「go」批准（设计候选 `d02f21d5` + 提案 `eac1dd01` 批准并合并，协议升 **Approved 0.2.0**）。实现任务立项由控制会话随后交付（O-10 为立项前置，随实现设计期定案）。Actor：Owner；记录：控制会话。

## 12. Completion / closure

设计候选经独立评审闭环 + Owner 批准后标记 Completed；Runner 自动更新实现任务可立项。
