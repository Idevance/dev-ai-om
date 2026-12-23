# DEV-TASK-128 — PC CUT 线路集成契约设计（AI-PM ↔ PC 服务）

- Task ID: `DEV-TASK-128`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN + DOCUMENTATION`
- Status: **Completed**（2026-12-23：设计交付 → DEV-REVIEW-128 评审/修复/定向复核闭环 → Owner 批准 IVP-AI-PM-PC-CUT-001 升 Approved；Active 随 §13 ②–④ 实现）
- Authorization: **Authorized（设计/文档，dev-ai-om 内）** — Owner 于 2026-12-23 对控制会话提议「起草 CUT 线路集成契约设计任务的派发材料」答复「go」；设计依据 [DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md) D17-10（**本任务为 PC 服务实现的前置硬门**）
- Last Updated: `2026-12-23`
- Owner: Idevance 项目 Owner（控制会话编写设计；执行方分配由 Owner 决定，控制会话可承担）
- Execution Links: [IVP-AI-PM-PC-CUT-001](../../../protocol/IVP-AI-PM-PC-CUT-001.md)（Draft 0.1.0）· [设计说明 V0.1](../../设计/PC-CUT-线路集成契约-设计说明-V0.1.md) · [DEV-REVIEW-128 评审请求](../评审/DEV-REVIEW-128-PC-CUT-线路集成契约-评审-请求-2026-12-23.md)——2026-12-23 交付，待独立评审
- Result Directory: `result/DEV-TASK-128/` — 评审归档时创建
- Related Requirements / Work Items / Milestones / WorkPackages: [DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md)（D17-10/P-10）、[PC V1 服务设计候选（已批准）](../../认知/PC-V1-服务-设计-候选-2026-12-17.md)、[CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)、[IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)
- Source baseline: `Idevance/dev-ai-om` main（开工时实读并钉住精确 commit）；`Idevance/congition/main@4cfb019dc68e16a24d22d857da4e26b599bd5d46`

## 1. Objective

产出 **AI-PM ↔ PC 服务的 CUT 线路集成契约**：把 [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) §14 的线路级 TBD 中适用于 PC 边界的部分逐项定案，形成可独立评审、可指导实现的协议草案（登记 `protocol/` 目录）与配套设计说明。完成本任务 = PC 服务实现任务的最后一块设计前置就位（[PC 候选已批准](../../认知/PC-V1-服务-设计-候选-2026-12-17.md) §13/§8 P-10）。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

设计者开工前必须实读（钉住当时精确 commit/blob）：

- [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)（Proposed；§14 TBD 清单为本任务的核心输入）
- [PC V1 服务设计候选（已批准）](../../认知/PC-V1-服务-设计-候选-2026-12-17.md)：§8（CUT 处理流程）、§10（运行/故障不变量）、§14.5（受保护决策等待与 CUT 终态）、§14.6（PC 发起 Task 请求）、§14.8（延后清单）
- [IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) §5（CUT 集成：全量分发、预留/提交/ACK、无跨服务事务）+ §16 锚点拓扑修订注记
- [DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md)（D17-10/P-10 边界与前置裁定）、[DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) D15-4（禁环境绝对 URL）
- [KB/PC/ProjC 使用文档 V1](../../认知/KB-PC-PROJC-使用-文档-V1.md)（CUT 全链路行为叙述——已确认行为，线路 TBD 待本任务）
- 参照模式（非约束）：[IVP-AI-PM-MCP-001](../../../protocol/IVP-AI-PM-MCP-001.md)（协议记录结构与通道/权限建模方式）、[IVP-AI-PM-CANDIDATE-INTAKE-001](../../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md)（请求身份/幂等/受理语义先例）、[PROTOCOL-AUTHORING-STANDARD](../../../protocol/PROTOCOL-AUTHORING-STANDARD.md)、[PROTOCOL-TEMPLATE](../../../protocol/PROTOCOL-TEMPLATE.md)

### 2.2 Design

1. **协议草案**（按 [PROTOCOL-AUTHORING-STANDARD](../../../protocol/PROTOCOL-AUTHORING-STANDARD.md) 编写，目录登记新 ID，建议 `IVP-AI-PM-PC-CUT-001`，状态 Draft）：覆盖 AI-PM→PC 的分发三步（预留 → 提交 → ACK）与终态回调的**完整线路**——
   - 传输形态（HTTP/REST 或其他）与端点布局、鉴权链（对齐平台服务间认证 TB-002：Bootstrap Token → Service JWT + aud）；
   - 请求身份（PC 生成的 UUID）与 payload 冻结摘要的**规范化算法**（候选：与 PC 设计 §14.2 同族的域分离 SHA-256，或直接复用 CUT V1 冻结 payload 摘要——须明确二选一并给出 golden vector 义务）；
   - 提交/重交幂等语义（同 UUID 同 payload → 既有状态；同 UUID 异 payload → 拒绝）、ACK 持久化先行；
   - 终态回调线路（accepted 含 Git commit SHA + 定位证据；discarded；failed）、回调丢失重发、AI-PM 幂等接收；
   - 错误模型与重试/退避（临时性失败不映射 `failed`）；
   - 受保护决策 pending 的长期非终态支持（§14.5：submitted 可长期滞留 + PC 本地跟进队列）；
   - PC 发起 Task 请求的线路（§14.6/F-06：request_id 幂等、DTO、鉴权）；
   - 凭证管理（PC 服务的 Bootstrap Token 配置面，对齐 TB-004 平台侧签发；凭证不得进入认知 Markdown）。
2. **设计说明文档**：TBD 逐项处置表（CUT V1 §14 每项 → 本契约的定案/仍开放+理由）、与 PC 候选 §8/§10 不变量的逐条对照、worker/队列拓扑边界（Single-Product Writer 已定，本任务只定线路）、错误与恢复矩阵。
3. 对 CUT V1 本体需要 Amend 的点（若有），以**修订提案**形式列出，不改 CUT 基线正文。

### 2.3 Documentation

- 协议目录登记行（`protocol/catalog/README.md`，状态 Draft）；
- 任务执行记录与评审请求（DEV-REVIEW-128 请求文件，独立评审沿 067/127 模式）。

## 3. Non-goals

- 不实现任何服务/端点/Worker 代码；不改 congition、ai-pm 源码；
- 不改 CUT Protocol Baseline 正文（Amend 以提案列出）；
- 不设计 KB/ProjC 边界的 CUT 线路（后续任务复用或另立）；
- 不设计 PC 读取侧协议（`IVP-PC-SERVICE-001` 另立，对应 DEV-TASK-121/122 线）；
- 不定运行存储选型（D17-9 约束下随实现任务）。

## 4. Inputs and constraints

- **TB-016 合规声明**：已查共享能力目录（pc-catalog fixtures/seed + 设计输入候选）——「PC CUT 线路集成契约设计」无既有条目覆盖，系目录自身实现链上的首个线路契约工作，新建理由成立。
- 约束：一切线路语义必须溯源自 CUT V1 已确认行为（§2–§11）与 PC 已批准设计；未知字段标 TBD 不得臆造；凭证与 URL 不入认知内容（D15-4）；协议记录须可在提供方（PC/congition）与消费方（AI-PM）独立实现的程度（AGENTS §1.3）。
- 多会话并行：写入前 fetch/rebase；协议目录与本任务文件均为热点文件，显式路径 add。

## 5. Deliverables

1. 协议草案 `protocol/IVP-AI-PM-PC-CUT-001.md`（Draft）+ 目录登记；
2. 设计说明文档（TBD 处置表 + 不变量对照 + 错误/恢复矩阵）；
3. CUT V1 Amend 提案清单（如有）；
4. DEV-REVIEW-128 独立评审请求文件（评审归独立代理）。

## 6. Verification baseline

- Source baseline：开工时钉住 dev-ai-om main 与本文件；congition `4cfb019d`（PC 候选已批准的源基线不变量参照）。
- 行为/契约基线：CUT V1 §2–§11 行为决策（Owner 已确认）不可被线路设计改变；PC 候选 §8 十步流程与 §10 不变量为对照基准。
- Test baseline：本任务无代码；验证 = 评审（独立代理）+ TBD 闭合率核对（CUT V1 §14 清单逐项有定案或显式开放+理由）。
- Coverage matrix：正常路径（预留/提交/ACK/回调全链）Applicable；错误路径（payload 不匹配、重复 UUID、回调丢失、临时失败、长期 pending）Applicable；边界（预留过期、同 UUID 异 payload、终态不重开）Applicable；状态转换（submitted→accepted/discarded/failed）Applicable；权限/安全（鉴权链、凭证面）Applicable；并发（同 CUT 重交）Applicable；构建检查 N/A（纯文档）。
- Exit criteria：协议草案覆盖请求 §2 全部维度；TBD 处置表无静默缺口；独立评审无未决 BLOCKER。

## 7. Acceptance criteria

- [ ] 协议草案覆盖请求 §2 全部维度；协议目录登记（Draft）。
- [ ] CUT V1 §14 TBD 逐项处置表完整（定案/显式开放+理由），无静默缺口。
- [ ] PC 候选 §8 十步流程与 §10 不变量逐条可映射到线路语义。
- [ ] 幂等/回调丢失/长期 pending/凭证面语义明确且与 CUT V1、TB-002/TB-004 一致。
- [ ] 独立评审（非作者）完成；BLOCKER/MAJOR 闭环并定向复核。
- [ ] 证据归档 `result/DEV-TASK-128/`（精确 blob、评审结论）。
- [ ] 残余开放项显式列出并标注责任方。

## 8. Dependencies and risks

- Dependencies：DEV-决策-017（D17-10 授权本任务为前置）；CUT V1（Proposed——其行为基线 Owner 已确认，线路 TBD 是本任务的输入而非阻塞）；DEV-TASK-127（pc-catalog，已完成）。
- Risks / blockers：CUT V1 的 12 项 TBD 可能存在 PC 与 KB/ProjC 边界需要统一定案的点——本任务只定 PC 边界，跨边界统一点以「修订提案」上报而非私定；AI-PM 侧消费实现属另一仓库/任务，契约须可独立实现。

## 9. Authorization boundary

- Authorized actions：dev-ai-om 内新增协议草案 + 目录登记行、设计说明文档、本任务文件/评审文件/结果归档更新（仅主线小步提交）。
- Prohibited actions：实现任何代码/端点；修改 CUT 基线正文与其他仓库；协议转 Approved/Active（须独立评审 + Owner 批准）；AI-PM 侧消费实现。
- Authorization source：Owner 2026-12-23「go」（对本会话「起草 CUT 线路集成契约设计任务的派发材料」提议）+ DEV-决策-017 D17-10。
- Stop conditions：CUT V1 行为基线出现与 PC 设计冲突且无法以 Amend 提案表达的点；协议目录被其他会话结构性重组。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-23 | 控制会话 | 任务创建（Ready·Authorized，Owner「go」）；登记索引/看板 | 本文件；dev-ai-om 提交（见状态日志） |
| 2026-12-23 | 执行会话（DEV-TASK-128 执行者） | §2.1 全部基线实读并钉住精确 blob（CUT V1 `8ad09c7e`、PC 候选 `fbc9efd1`、IV-COG-REWRITE-001 `91fae077`、DEV-决策-017 `6e77d367`、DEV-决策-015 `8122b405`、使用文档 V1 `0a2e80c6`、MCP-001 `bf364162`、CANDIDATE-INTAKE-001 `c114f2a4`、编写标准 `55601c52`、模板 `e078b9a3`、TB 册 `1de58f38`；congition `4cfb019d` 只读） | 设计说明 V0.1 §1 来源披露表 |
| 2026-12-23 | 执行会话 | 交付物 1：协议草案 `protocol/IVP-AI-PM-PC-CUT-001.md`（Draft 0.1.0）——PC 边界四操作线路、TB-002/TB-004 鉴权链、JCS 单一 SHA-256 摘要（二选一定案方案 B）、reservation_key 幂等预留、回调重试/退避、长期 pending 规范块、错误模型 14 码、C-1…C-22 一致性清单 | 提交 `6d8f874c`，blob `eb4feeec` |
| 2026-12-23 | 执行会话 | 交付物 2：`protocol/catalog/README.md` 目录登记行（Draft） | 提交 `b0ecd713`，blob `6c8b95b9` |
| 2026-12-23 | 执行会话 | 交付物 3：设计说明 `docs/设计/PC-CUT-线路集成契约-设计说明-V0.1.md`——CUT V1 §14 12 项 TBD 逐项处置（定案 10/部分定案 1/跨边界披露 1，无静默缺口）、PC 候选 §8 十步与 §10 不变量逐条映射、错误恢复矩阵 22 行、修订提案 AMP-1（CUT payload 内容模型，不改基线正文）、跨边界统一点上报、6 项关键取舍 | 提交 `ee506a3c`，blob `33e59ed3` |
| 2026-12-23 | 执行会话 | 交付物 4：评审请求 `docs/开发/评审/DEV-REVIEW-128-PC-CUT-线路集成契约-评审-请求-2026-12-23.md`（评审归独立代理；本执行会话不自审） | 提交 `df4823aa` |
| 2026-12-23 | 执行会话 | 交付物 5：本文件 §Execution Links/§10/§11 回填 | 本提交 |
| 2026-12-23 | 独立评审代理（Owner 派发） | DEV-REVIEW-128 独立评审 = **PASS WITH FOLLOW-UP**（F-1 MAJOR + F-2…F-8 MINOR；评审对象 blob `eb4feeec`/`33e59ed3`） | 报告逐字存档 result/DEV-TASK-128/；结果文件 docs/开发/评审/ |
| 2026-12-23 | 控制会话 | 修复轮：F-1…F-8 按评审者处方落地（协议升 0.1.1：版本门控显式化/解析级建模级拆分/错误表补 TASK_REQUEST_CONFLICT/C-23…C-25/C-14 具体阈值/措辞修正/ACK 未决期规范/paths_truncated）；设计说明 TBD-4/TBD-11 同步 | 协议 0.1.1 提交（SHA 见 git log）；[评审结果文件](../评审/DEV-REVIEW-128-PC-CUT-线路集成契约-独立-评审-结果-2026-12-23.md) §5 |
| 2026-12-23 | 控制会话 | 状态更新：设计交付完成 → **In Review**（修复轮待定向复核 → Owner 批准协议转正）；看板移入 In Review | dev-ai-om `5d2429c5` 及后续提交 |
| 2026-12-23 | 定向复核代理（全新实例） | 定向复核 = **通过**：F-1…F-8 全 CLOSED（file:line 逐项核验）；新发现 N-1/N-2 LOW（已由控制会话顺手修正 568195e7）；语义与 0.1.0 相比只增补不改 | 报告存档 result/DEV-TASK-128/；协议 HEAD `568195e7` |
| 2026-12-23 | 控制会话 | N-1/N-2 修正提交；任务保持 In Review（待 Owner 批准 IVP-AI-PM-PC-CUT-001 升 Active/Draft 转正口径由 Owner 裁定） | dev-ai-om `568195e7` |
| 2026-12-23 | 控制会话 | 评审归档 + 修复轮 + 定向复核（全新代理）通过（全 CLOSED，N-1/N-2 LOW） | dev-ai-om 评审结果文件 + result/DEV-TASK-128/ 逐字存档 |
| 2026-12-23 | Owner | **批准 IVP-AI-PM-PC-CUT-001 状态转正（Draft → Approved）**；任务 Completed | dev-ai-om 提交（协议批准行 + 变更历史行）；Active 待 §13 ②–④ 实现 |

## 11. Status log

- 2026-12-23: Created as **Ready / Authorized**（Owner「go」授权本任务设立与设计执行授权；执行方可由控制会话承担（写设计属控制会话职责）或 Owner 另派，派发决定待 Owner）。Actor：控制会话。
- 2026-12-23: **设计交付完成（Design Delivered — 待独立评审）**。执行会话按 §2.1 实读全部基线（blob 见 §10）后交付五项：协议草案 IVP-AI-PM-PC-CUT-001（Draft 0.1.0，提交 `6d8f874c`）、目录登记（`b0ecd713`）、设计说明 V0.1（`ee506a3c`）、评审请求 DEV-REVIEW-128（`df4823aa`）、本文件回填（见本行提交）。关键定案：传输 HTTP/REST 四路由；鉴权对齐 TB-002/TB-004；TBD-4 摘要二选一定案方案 B（CUT 冻结 payload 单一 SHA-256、JCS 规范化、无域前缀）；预留恢复 = AI-PM 供给 reservation_key 的幂等预留（CUT V1 §12 行 1 定案）；长期 pending = submitted 无时限 + 回调随时可被接受（§14.5 线路使能）；修订提案 AMP-1（CUT payload 内容模型）上报不改基线。TBD 处置：定案 10 / 部分定案 1（存储选型留 P-9）/ PC 定案+跨边界披露 1（ProjC 迁移缺口）——无静默缺口。残余开放项与责任方见设计说明 §9。协议保持 Draft：未经独立评审与 Owner 批准不得升级状态、不得实现。Actor：执行会话。

## 12. Completion / closure

**Completed（Owner 批准 2026-12-23）**：五项交付物 + 独立评审闭环（PASS WITH FOLLOW-UP → 修复 0.1.1 → 定向复核通过）+ Owner 批准协议升 Approved。PC 服务实现任务的派发前置全部就位（Active 升级仍待 §13 ②–④ 实现，属实现任务范围）。
