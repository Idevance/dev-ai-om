# DEV-TASK-138 — Runner Harness 盘点/检测与安装引导设计（135 设计修订）

- Task ID: `DEV-TASK-138`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN + DOCUMENTATION`
- Status: **Completed**（Owner 2026-12-24「批准 138（按推荐）」：设计候选 r1 blob `1b5c282d` 批准 + 0.2.0 提案 blob `54e9dcb6` 批准并合并——[IVP-SEM-RUNNER-INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) 升 **Approved 0.2.0**；OC-138-1…5 全部确认；执行边界附记（固定引导提示词合法化）随批准落地。135 契约修订解除暂停由控制会话随后执行）
- Authorization: **Authorized（设计/文档，dev-ai-om 内）**——Owner 功能需求即设计立项授权；实现须独立授权任务
- Last Updated: `2026-12-24`
- Owner: Idevance 项目 Owner
- Execution Links: 设计执行代理会话（2026-12-24）——产出见 §10 证据行
- Result Directory: `result/DEV-TASK-138/` — 已创建归档骨架
- Related: [DEV-TASK-135](DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md)（Paused——本任务批准后修订其契约）· [DEV-TASK-133](DEV-TASK-133-无人值守MCP初始安装与注册设计.md)（设计已批准 blob `b4879653`——本任务为其范围修订）· [IVP-SEM-RUNNER-INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md)（Approved 0.1.0——修订/并存关系须显式裁定）· [执行边界](../../认知/执行-边界-SEM-运行器-执行框架-MCP.md)（Runner 不注入提示词——本任务核心边界裁定面）· TB-013/TB-007（[登记册](../../治理/技术-决策-基线-登记册.md)；TB-007 bootstrap Draft）· [DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) D15-4（禁环境 URL——认知内容域 vs 引导元数据域的区分）
- Source baseline: dev-ai-om main 开工时钉住；七项 harness 工具官方文档 web 实查（开工时点钉 URL/版本）

## 1. Objective

产出 **Runner Harness 盘点/检测与安装引导设计候选**（133 设计的范围修订）：①本机 OS 已装 harness 盘点（七项工具）；②各 harness 的 idevance MCP 注册检测；③未注册时 Runner 发起**固定引导提示词**、由 harness 经其 LLM 自装 idevance MCP 并携带平台地址。完成 = 设计候选经独立评审 + Owner 批准（含执行边界修订确认），135 契约修订解除暂停、实现可立项。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

设计者开工前必须实读（钉住精确 blob）：

1. [DEV-TASK-133 设计候选（已批准）](../../认知/无人值守MCP初始安装-设计候选-2026-12-24.md)（blob `b4879653`）——八域/R-133-1…4/OC-1…OC-5/O-1…O-9（尤其 O-3「Harness 自拉取凭据」备选、字段化白名单不变量）
2. [IVP-SEM-RUNNER-INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md)（Approved 0.1.0）——四端点/状态机/白名单/§5.6.4 凭据语义（本任务裁定其修订或并存）
3. [执行边界：SEM、Runner、Harness 与 MCP](../../认知/执行-边界-SEM-运行器-执行框架-MCP.md)（含 2026-12-24 机器准备面附记）——「Runner 不得注入提示词」与「最小非机密引导元数据」条款的精确文本
4. TB-013/TB-007/TB-002/TB-004（[登记册](../../治理/技术-决策-基线-登记册.md) 当前 HEAD）——cpk_ 落点/bootstrap 现状
5. [IVP-SEM-RUNNER-DATA-001](../../../protocol/IVP-SEM-RUNNER-DATA-001.md)（Approved 1.1.0）与 [IVP-SEM-OPS-001](../../../protocol/IVP-SEM-OPS-001.md)（0.3.0）——盘点/检测结果上报与 ops 呈现的增量落点先例
6. [DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) D15-4——环境 URL 禁令的域边界（认知内容 vs 引导元数据）
7. 七项 harness 工具官方文档 web 实查：opencode（cli/desktop）、z-code、deepseek harness、codex、trae、workbuddy——安装形态/MCP 注册机制/config 路径（钉 URL+版本）

### 2.2 Design（须产出的设计决策域）

1. **Harness 盘点（需求①）**：七项工具在 Windows/Linux 的检测设计——每工具的探测方式实查定案（安装路径/可执行命令/进程/config 三级探测取一或组合）、检测结果数据形态、无法检测的如实登记；
2. **idevance MCP 注册检测（需求②）**：各 harness 的 MCP 注册机制盘点（config 文件格式与路径/注册命令），「已注册 idevance MCP」的判定谓词；未注册 ≠ 未安装的区分；
3. **安装引导提示词路径（需求③，核心）**：Runner 向 harness 注入**固定安装引导提示词**、harness 经其 LLM 完成安装——设计提示词 artifact（内容固定/版本化/无业务内容/携带平台地址）；**执行边界修订提案（R-138-x）**：「固定引导提示词」作为合法最小引导元数据的定性、与「Runner 不注入提示词」条款及 2026-12-24 机器准备面附记的修订关系；业务 Task 提示词仍然严禁的隔离保证；各 harness 提示词注入通道实查（CLI 参数/headless 模式/config）；
4. **平台地址传递**：平台 web 地址（如 http://10.1.1.20）作为引导元数据的来源与配置（Runner 端配置/SEM 下发，不硬编码）；harness 自拉取 MCP 注册信息（含 cpk_）的路径设计——对照 133 O-3 备选「Harness 自拉取」的复活裁定与 TB-013 落点（cpk_ 只进 Harness MCP config）；自拉取面认证（何种凭据/一次性 token）；
5. **触发与编排**：盘点/MCP 检测的触发时机（enroll 后首检/周期/ops 手动）；未注册时的处置（自动发引导提示词 vs ops 确认后发）；盘点/检测结果上报链（Runner→SEM→ops 呈现——DATA-001/OPS-001 增量落点声明）；
6. **与已批准 133 设计/INSTALL-001 的关系裁定**：字段化命令安装路径（Runner 自执行下载/安装/配置）与本提示词引导路径的**并存/取代/分工**定案（如：LLM 自装为主、字段化命令为 fallback，或按 harness 分工具选择）；INSTALL-001 协议是否修订（command_kind/新增检测上报端点）或新协议记录；已批准语义不动、增量走修订提案；
7. **执行边界修订提案 + OC 确认点**：R-138-1…n 显式成文；OC 确认点清单（边界修订/路径关系/cpk_ 自拉取/自动触发权限）——全部提请 Owner，不私定。

### 2.3 Documentation

- 设计候选（docs/认知/，结构对齐 133 候选：决策清单/决策域/开放清单/OC 确认点）；协议修订提案或新协议草案（视域 6 裁定）；DEV-REVIEW-138 评审请求；任务/看板/result 归档。

## 3. Non-goals

- 不实现代码（135 解除暂停后另授）；不改 INSTALL-001/DATA-001/OPS-001 已批准语义（只提案）；不定 cpk_ 具体值；不改 Harness 工具本体；不设计 harness 业务 Task 引导（TB-007 线另议）。

## 4. Inputs and constraints

- **TB-016 合规**：已查目录与任务线——「Harness 盘点/检测/引导提示词」无既有任务/设计覆盖（133 覆盖字段化命令安装，不含盘点/检测/提示词引导），新建成立。
- 约束：执行边界修订须 Owner 确认（设计显式提案，同 133 先例）；TB-013 红线全程适用（cpk_ 值零出现于日志/上报/ops 面）；七工具实查须注明检索时点与来源；设计文档中文；dev-ai-om 主线小步提交（fetch-first/显式路径）。

## 5. Deliverables

1. 设计候选（含执行边界修订提案 R-138-x + OC 确认点）；2. 协议修订提案或新协议草案（视域 6 裁定）；3. DEV-REVIEW-138 评审请求；4. 任务/看板/result 归档。

## 6. Verification baseline

- Source baseline：dev-ai-om main 钉住；七工具官方文档实查钉 URL/版本。
- Coverage：§2.2 七域逐项有定案或显式开放+责任方。
- Exit criteria：独立评审（全新代理）完成；BLOCKER/MAJOR 闭环；Owner 批准（含 OC）后修订 135 契约解除暂停。

## 7. Acceptance criteria

- [ ] §2.2 七域逐项定案或显式开放+责任方；七工具检测方式逐一实查取证；
- [ ] 执行边界修订提案显式（R-138-x）且隔离保证（业务提示词仍严禁）可验证；
- [ ] cpk_/凭据面不破 TB-013（自拉取路径含认证设计）；
- [ ] 与 INSTALL-001/133 设计的关系裁定显式（协议增量提案，不改已批准语义）；
- [ ] 独立评审（非作者）完成，BLOCKER/MAJOR 闭环并定向复核；
- [ ] result/DEV-TASK-138/ 归档完整；任务/看板状态同步。

## 8. Dependencies and risks

- Dependencies：133 已批准设计 + INSTALL-001 0.1.0（修订基线）；执行边界（修订对象）；七工具官方文档时效。
- Risks / blockers：提示词注入与执行边界的张力（须 Owner 裁定，设计不得私定）；各 harness LLM 自装能力差异（无 headless/CLI 注入通道的工具如实登记为「不支持引导路径」）；自拉取凭据的认证面。

## 9. Authorization boundary

- Authorized actions：dev-ai-om 内设计候选/协议提案/任务文件/评审文件/归档（主线小步提交）。
- Prohibited actions：任何实现仓源码修改；协议已批准语义变更；实现；真实凭据操作。
- Authorization source：Owner 2026-12-24 功能需求（三项能力 + 暂停 135）。
- Stop conditions：发现「提示词引导」与执行边界无法以修订提案消化（显式上报 Owner 裁定，不私定）；七工具中存在无法安全检测/引导的工具（如实登记）。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-24 | 控制会话 | 任务立项（Ready·Authorized 设计/文档；135 同日 Paused）；登记索引/看板；派发提示词交 Owner | 本文件；dev-ai-om 提交 |
| 2026-12-24 | 设计执行代理 | 设计候选 V0.1 + 协议 0.2.0 增量提案草案交付（commit `049d1257`；设计候选 blob `7175dca0` / 提案 blob `dba6f748`；开工基线 main `df9f5fc5`） | [设计候选](../../认知/Runner-Harness盘点检测与安装引导-设计候选-2026-12-24.md) · [INSTALL-001 0.2.0 提案](../../../protocol/IVP-SEM-RUNNER-INSTALL-001-0.2.0-增量提案-草案-2026-12-24.md) |
| 2026-12-24 | 设计执行代理 | DEV-REVIEW-138 独立评审请求 + result/DEV-TASK-138 归档骨架交付（commit `f65c21fb`）；待独立评审代理执行 + Owner 批准（含 OC-138-1…5） | [DEV-REVIEW-138 评审请求](../评审/DEV-REVIEW-138-Runner-Harness盘点与安装引导设计-评审-请求-2026-12-24.md) · [result/DEV-TASK-138](../../../result/DEV-TASK-138/README.md) |
| 2026-12-24 | 独立评审代理（DEV-REVIEW-138，非作者全新会话） | 独立评审执行完毕：**CHANGES REQUIRED**（0 BLOCKER / 4 MAJOR / 6 MINOR）——F-1（MAJOR）引导路径 cpk_ 三处 TB-013 字面偏差未按 R-133-4/OC-4/OC-5 先例逐处枚举呈报（OC-138-4 材料不完整）、F-2（MAJOR）`ticket_redeem_failed` 依赖 harness 侧反馈与「Runner 监督仅限进程事实」规范张力、F-3（MAJOR）`harness_discovery` 状态机终态映射不完整（receipt 语义/重放幂等/失败 reason_code 通道）、F-4（MAJOR）trae 取证被官方文档推翻（同日抽核证实 Linux 支持 Ubuntu 20.04+ 且存在 TRAE CLI `traecli exec` 非交互模式）级联探测矩阵/谓词/通道矩阵/O-138-1/3；F-5…F-10 六项 MINOR；**§5 停止条件三项均未触发**（边界可修订消化/TB-013 非必然破界/0.2.0 零改动确认）；OC-138-1…5 覆盖完备无私定，但 OC-138-4 须按 F-1 补强后方可提交 Owner | [评审结果](../../../result/DEV-TASK-138/DEV-REVIEW-138-独立评审结果-2026-12-24.md)（blob `6e64be44`）；dev-ai-om main `3f4632a6` |
| 2026-12-24 | 原独立评审代理（同会话定向复核） | 定向复核**通过**：F-1…F-10 全部 CLOSED（r1 blob `1b5c282d`/`54e9dcb6` @ `d7b528a6`）——F-1 cpk_ 三处偏差按 R-133-4/OC-4/OC-5 先例逐处枚举进 OC-138-4 材料、F-2 引导会话输出有限采集条款（不参与终态判定，终态唯一依据=复检谓词）、F-3 discovery 终态映射+重放幂等补全、F-4 trae 级联修订完整（TRAE CLI 证实可引导，取证补评审抽核来源）；F-5…F-10 全闭合；越界/状态前置门五项通过（0.1.0 语义零改动不变、OC 未私定、Draft 维持）；新引入问题检查未发现；**达「Owner 批准（含 OC-138-1…5）」质量** | [定向复核](../../../result/DEV-TASK-138/DEV-REVIEW-138-定向复核-2026-12-24.md)（blob `dc98c078`）；dev-ai-om main `39de4fc2` |
| 2026-12-24 | **Owner**（记录：控制会话） | **批准**（「批准 138（按推荐）」）：①设计候选 r1 blob `1b5c282d`；②0.2.0 提案 blob `54e9dcb6` 批准并**合并入协议记录**（INSTALL-001 → **Approved 0.2.0**：§5.7 guidance/§5.8 discovery/§5.9 discovery 端点/guidance 四 phase 词表/reason_code ×5/`DISCOVERY_CONFLICT`/OPS-001 读面落点声明/TBD-C1 扩展）；③**OC-138-1…5 全部确认**（边界合法化/隔离保证/LLM 自装为主+字段化 fallback+headless 授权/setup_ticket cpk_ 自拉取+三处偏差逐处批准/盘点自动上报+引导 ops 确认后发）；④执行边界附记（固定引导提示词合法化）落地。任务 **In Review → Completed** | 协议 §15「0.2.0（批准合并）」行；执行边界 2026-12-24 第二节附记；本文件；看板 |

## 11. Status log

- 2026-12-24: Created as **Ready / Authorized**（Owner 三项功能需求 + 暂停 135；设计修订按设计先行流程立项）。Actor：控制会话。
- 2026-12-24: Ready → **In Progress**——设计执行代理交付设计候选（七域定案 + R-138-1…3 边界修订提案 + OC-138-1…5 + O-138-1…8）与 INSTALL-001 0.2.0 增量提案草案（0.1.0 已批准语义零改动）+ 评审请求 + result 骨架；七工具 web 实查取证（检索时点 2026-12-24 14:45–15:30 GMT+8）。下一门：独立评审（DEV-REVIEW-138）→ BLOCKER/MAJOR 闭环 → Owner 批准（含 OC）→ 135 契约修订解除暂停。Actor：设计执行代理。
- 2026-12-24: DEV-REVIEW-138 独立评审返回 **CHANGES REQUIRED**（4 MAJOR / 6 MINOR，无 BLOCKER；停止条件未触发）。**In Progress → In Review**：待修复轮（F-1…F-4 + MINOR；F-4 trae 取证级联修订；OC-138-4 材料按 F-1 补强）→ 定向复核 → Owner 批准（含 OC-138-1…5）→ 135 契约修订解除暂停。Actor：独立评审代理；记录：控制会话。
- 2026-12-24: DEV-REVIEW-138 定向复核**通过**（F-1…F-10 全 CLOSED；达 Owner 批准质量）。**待 Owner 批准**（含 OC-138-1…5）；批准后修订 135 契约解除暂停。Actor：原评审代理（定向复核）；记录：控制会话。
- 2026-12-24: **In Review → Completed**——Owner「批准 138（按推荐）」（设计候选 r1 + 提案合并 → INSTALL-001 Approved 0.2.0 + OC-138-1…5 确认 + 执行边界附记落地）。135 契约修订解除暂停由控制会话随后执行。Actor：Owner；记录：控制会话。

## 12. Completion / closure

设计候选经独立评审闭环 + Owner 批准（含 OC）后标记 Completed；135 契约修订并解除暂停，实现可立项。
