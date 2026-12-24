# DEV-TASK-136 — PC V1 服务实现（Idevance/congition）

- Task ID: `DEV-TASK-136`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION`
- Status: **Completed**（Owner 2026-12-24「go」验收——五项裁决已留痕 `2f94d8c5`；修复分支 `feat/pc-service-task-136-fixes` @ `25671d4` squash 合并 congition main **`60fe2bc`**（父 `f4c0027`）；**MSRV 1.94.0 合并门 CI [run 51576885435](https://github.com/Idevance/congition/actions/runs/51576885435) success**；DEV-REVIEW-139 评审 + 定向复核全闭环（F-1…F-8 CLOSED，390/0））
- Authorization: **Authorized（实现，congition 仓内）**——依据 = PC V1 服务设计候选已批准（[DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md) D17 全包）+ [IVP-AI-PM-PC-CUT-001](../../../protocol/IVP-AI-PM-PC-CUT-001.md) **Approved 0.1.1**（Owner 批准）+ pc-catalog 已交付（DEV-TASK-127 Completed）+ platform 锚仓库已建（DEV-TASK-129 Completed）
- Last Updated: `2026-12-24`
- Owner: Idevance 项目 Owner
- Execution Links: congition main `2d95448`（squash 自 `feat/pc-service-task-136`：`737ff8c` + `a70b00f`）+ 小修 `f4c0027`；CI [run 51534420824](https://github.com/Idevance/congition/actions/runs/51534420824) success
- Result Directory: [result/DEV-TASK-136/](../../../result/DEV-TASK-136/README.md)（源 SHA/验证证据/C-1…C-25 覆盖表/偏差 DV-1…DV-8）
- Related: [PC V1 服务设计候选（已批准）](../../认知/PC-V1-服务-设计-候选-2026-12-17.md)（blob `fbc9efd1`）· [IVP-AI-PM-PC-CUT-001](../../../protocol/IVP-AI-PM-PC-CUT-001.md)（Approved 0.1.1，blob `d3c1ea41`）· [CUT Protocol Baseline V1](../../../protocol/CUT-PROTOCOL-BASELINE-V1.md)· [IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)（blob `91fae077`）· [DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md)（D15-1/2/3/4）· [DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md)（P-1…P-13 冻结；原文误引 018，2026-12-24 按证据修正）· congition crates/cognition-fs + pc-catalog（`42772cc`）
- Source baseline: congition main `42772cc`（cognition-fs + pc-catalog；无服务本体）；platform 锚仓库 `D:\idevance\pc-platform` main `5c623372`；dev-ai-om main 开工时钉住

## 1. Objective

在 congition 实现 PC（Product Cognition）服务本体 V1：锚仓库（`D:\idevance\pc-platform`，一锚一仓）的 Workspace/Writer/文件操作面、CUT 消费线路（registration/摘要提交/回调/Task 请求，IVP-AI-PM-PC-CUT-001 0.1.1）与共享能力目录消费（pc-catalog 加载 + TB-016 服务面）。完成 = 全量测试绿（Windows + Linux 容器）+ 契约测试对 CUT 0.1.1 全过 + 独立评审闭环 + Owner 验收。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

开工前实读并钉 blob：①PC V1 设计候选 blob `fbc9efd1` 全文（§2 决策清单/§4 领域边界/§5 表示/§6 CUT/§8 治理/§9/§10 运行不变量/§14 PC 判例/§15）；②IVP-AI-PM-PC-CUT-001 **Approved 0.1.1**（§4 分侧路由/§5 四操作/§5.6 JCS 摘要/§7 错误表/§10 版本门/§12 C-1…C-25 一致性清单）；③IV-COG-REWRITE-001 blob `91fae077` §16.1 全套文件操作契约 + §16 锚点拓扑（PC = 每锚点一仓）；④DEV-决策-017（P-1…P-13）/DEV-决策-015（D15-1/2/3/4）；⑤congition cognition-fs + pc-catalog 现状（复用面）；⑥TB-016/TB-002/TB-004（登记册）。

### 2.2 实现域

1. **锚仓库访问层**：基于 cognition-fs 的 PC 侧 Workspace/Writer（每锚点一仓拓扑；revision token；惰性启停/并发约束按设计已定案项）——不复制 cognition-fs 职责，只组合。
2. **PC 内容面**：product 锚仓库的目录/文件布局、manifest、共享能力目录消费（pc-catalog loader 接入 + TB-016「先查目录」服务面）；D15-4 禁环境绝对 URL 的读取侧校验。
3. **CUT 消费线路**：按 IVP 0.1.1 实现 registration、摘要提交（JCS + SHA-256 单摘要，无域前缀）、reservation_key 幂等、回调接收、长期 pending 呈现、Task 请求（TB-002/TB-004 认证链）；C-1…C-25 一致性清单逐条落地为测试。
4. **服务接入面**：congition 服务进程形态 + 与 ai-pm 的 CUT HTTP 客户端/服务端两侧（按协议分侧）；错误模型 16 码（2026-12-24 勘误：立项文本误写 14 码，CUT 契约 §7 实为 16 码，实现一致——DEV-REVIEW-139 F-7/DV-3）；超时/重试/幂等按协议 §7/§8。
5. **测试**：单元 + 集成（tempdir + cognition-fs）+ CUT 契约测试（对 0.1.1 C-1…C-25）+ 回调重试/幂等用例；Windows 本地全测 + Linux 非 root 容器验证（`10.1.1.182:8000/builder/rust:1.100.1-slim-musl-v4`，uid 1000，既有配方）。

### 2.3 Documentation

- congition feature 分支 + PR/合并（仓库惯例）；result/DEV-TASK-136/ 归档（源 SHA/测试计数/CI 链接）；任务/看板回填。

## 3. Non-goals

- 不实现 KB/ProjC 服务（各自另线：KB 基线已有、ProjC 设计 131 待 Owner 批准后立项）；不改 pc-catalog 内容模型 API（仅消费；扩展须另任务）；不改 CUT 协议语义（0.1.1 冻结，增量须修订提案）；platform 锚仓库内容写入（走 129 惯例，本任务只读 + 经 CUT 提交摘要）；/mcp 网关（执行边界 2026-12-19 决定维持内嵌 `/mcp`）；生产部署。

## 4. Inputs and constraints

- **TB-016 合规**：已查目录——「PC 服务实现」无既有任务覆盖（127 = 内容模型库、129 = 内容写入，均非服务本体），新建成立；实现须先查共享能力目录（TB-016 强制）。
- 约束：设计已批准定案（P-1…P-13、D15 系）不得偏离——偏离 = 修订提案 + Owner 裁决；零新增外部依赖优先（沿 pc-catalog 先例，deny.toml/MSRV 门禁）；协议 0.1.1 语义冻结；共享工作树 fetch-first/显式路径；congition 分支 + 合并按仓库惯例（gh 不可用则手动 squash + SSH push 先例）。

## 5. Deliverables

1. congition 分支：PC 服务本体（锚仓库访问/内容面/CUT 消费/服务接入）+ 全量测试；2. C-1…C-25 一致性测试；3. 双平台验证证据（Windows + Linux 容器）；4. CI 绿记录；5. result/DEV-TASK-136/ 归档；6. 任务/看板回填。

## 6. Verification baseline

- congition `42772cc` 基线；workspace 全测双平台绿；`cargo fmt --check`/`clippy -D warnings`/`cargo deny` 按仓门禁；CUT 契约测试全过（对 0.1.1）。
- Exit criteria：独立评审（全新代理）完成；BLOCKER/MAJOR 闭环并定向复核；Owner 验收。

## 7. Acceptance criteria

- [x] 设计候选已批准定案逐项落地或显式偏差提案（不静默偏离）——偏差 DV-1…DV-8 见归档 §4；
- [x] C-1…C-25 一致性清单全过；TB-016 服务面 + D15-4 校验落地；
- [x] 双平台全量测试绿 + CI 绿（记录 run 链接）——Windows workspace 380 通过；Linux 容器 pc-service 92 通过；CI run `51534420824`；
- [ ] 独立评审完成，BLOCKER/MAJOR 闭环并定向复核；
- [ ] result/DEV-TASK-136/ 归档完整；任务/看板状态同步。

## 8. Dependencies and risks

- Dependencies：CUT 0.1.1（Approved——ai-pm 侧消费端实现属 ai-pm 线另任务）；pc-catalog/cognition-fs（已交付）；platform 锚仓库（已建）。
- Risks：Git commit-push 机器的边界（本机 Git 依赖）；CUT 回调链路的联调依赖 ai-pm 侧进度；零依赖约束下的实现复杂度。

## 9. Authorization boundary

- Authorized：congition 仓内源码/测试/分支/合并（仓库惯例）；dev-ai-om 任务/result 归档。
- Prohibited：ai-pm/其他仓源码改动；CUT/任何协议状态变更；platform 锚仓库内容改写（只读 + 经 CUT 提交）；生产部署；真实凭据操作。
- Authorization source：Owner 2026-12-24「go」（立项材料交付；执行派发须 Owner 开会话粘贴提示词）。
- Stop conditions：发现设计缺口/矛盾无法消化（上报 Owner）；ai-pm CUT 消费端缺失致联调不可行（先交付可测单侧）。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-24 | 控制会话 | 任务立项（Ready；前置全齐）；登记索引/看板；派发提示词交 Owner | 本文件；dev-ai-om 提交 |
| 2026-12-24 | 实现代理 | 实现交付：Ready → **In Review**（congition main `2d95448` squash 合并 + `f4c0027`；C-1…C-25 全过；Windows workspace 380 / Linux 容器 92 / CI 1.94.0 绿）；归档与偏差 DV-1…DV-8 | [result/DEV-TASK-136](../../../result/DEV-TASK-136/README.md)；CI run `51534420824` |

## 11. Status log

- 2026-12-24: Created as **Ready**（前置：PC 设计已批准 + CUT 0.1.1 Approved + pc-catalog + platform 仓库全齐；派发提示词交 Owner）。Actor：控制会话。
- 2026-12-24: **Ready → In Review**。实现合并 congition main（`2d95448` + `f4c0027`），C-1…C-25 契约测试全过，双平台与 CI（MSRV 1.94.0）绿；偏差与待裁项 DV-1…DV-8 已归档（AMP-1 接缝、P-9 文件存储待追认、传递依赖 +3、AI-PM 对端为测试替身等）。未完成：独立评审、Owner 验收。Actor：实现代理。
- 2026-12-24: DEV-REVIEW-139 独立评审返回 **ACCEPT WITH CHANGES**（0 BLOCKER / 2 MAJOR / 6 MINOR）：F-1 D15-4 校验器 172.16/12 私网段位运算错误（漏检 172.16–31、误报 172.128–190）、F-2 ULID 大写进 front matter/小写落盘与 parse 区分大小写比较矛盾（本服务写出的对象本 crate 读回解析失败）；F-3…F-8 六项 MINOR（C-15 标注失准/§14.2 两处未登记偏差/taskreq 无退避/回调 429 不透传 Retry-After/「14 码」勘误未执行/§11 观测最低集未实现未登记）。核对通过：设计忠实性四域无行为级静默偏离、C 映射 25/25 真实、验证复现（Windows 380/0 逐套件一致）+ CI 双 run success、工程纪律通过；§4 七项偏差逐项表态（P-9/文件名/锁文件/JWT/联调 → Owner 待裁 5 项）。**尚未达 Owner 验收质量**：修复轮 + 定向复核后提请。报告 blob `dd2de477` @ `cd34c8d6`。Actor：独立评审代理；记录：控制会话。
- 2026-12-24: DEV-REVIEW-139 定向复核**通过**（F-1…F-8 全 CLOSED，无 NOT CLOSED/PARTIAL；越界与门全过：10 文件全在 pc-service、上游 crate 零差异、task-137 独立分支未触碰、CUT 0.1.1 线路语义零改动；本地复跑 390/0 逐套件一致 + fmt/clippy）。**达 Owner 验收质量**——五项裁决留痕 `2f94d8c5` 已复核。待 Owner 验收 → 合并 congition main（与 137 分支排序由控制会话安排）+ MSRV 1.94.0 合并门核验。报告 blob `c704fe1f` @ `4829dc56`。Actor：原评审代理（定向复核）；记录：控制会话。
| 2026-12-24 | **Owner**（记录：控制会话） | **五项待裁按推荐裁决**（「按照你的推荐，执行」）：①P-9 运行存储**追认**文件型 JSON（DV-2）；②对象文件名小写约定**确认**（DV-7，以 F-2 修复为前置）；③锁文件政策**接受**传递依赖 +3（mio/socket2/wasi，零新增直接依赖达成；DV-4）；④平台 common-jwt 接入**采纳为部署前置门**（DV-6/TB-002——当前手写 HS256 已评审核实，部署前换平台库）；⑤ai-pm 联调时机=CUT 对端实现任务立项后（DV-5/IVP §13 ②–④）。裁决随 136 验收一并归档 | 本文件；看板 |

## 12. Completion / closure

实现经独立评审闭环 + Owner 验收后标记 Completed；ProjC（131 批准后）与 KB 线另有任务。

## 13. 收尾记录（2026-12-24，控制会话）

- **Owner 验收**：「go」（按控制会话推荐——五项裁决 `2f94d8c5` 已留痕并经 DEV-REVIEW-139 定向复核查证）。
- **合并**：`feat/pc-service-task-136-fixes` @ `25671d4` 经临时 detached worktree squash 合并 congition main `60fe2bc`（父 `f4c0027`；plain SSH push；merge worktree 已清理；`feat/projc-service-task-137` 未触碰——137 仍 In Review，两分支文件面不相交）。
- **MSRV 合并门**：CI run `51576885435`（RoomKit Filesystem Unix CI / Linux Unix-cfg tests and lint）= **success**，workspace（cognition-fs + pc-catalog + pc-service + projc-service）在 rustc 1.94.0 下全绿 + fmt + clippy。
- **后续移交**（均已留痕，立项归 Owner 节奏）：common-jwt 平台库接入 = 部署前置门（DV-6/TB-002）；ai-pm 联调随 CUT 对端任务（DV-5）；共享代码提取（判例复制面）建议另立任务（DEV-REVIEW-143 D 建议同向）。
