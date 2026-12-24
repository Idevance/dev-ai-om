# DEV-TASK-135 — 无人值守 MCP 初始安装实现（sem + Runner 双端）

- Task ID: `DEV-TASK-135`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION`
- Status: **In Review**（代码级评审**全部闭合**（DEV-REVIEW-142 全轮：独立评审→修复轮→定向复核→残余修复→残余复核，F-1…F-7 全 CLOSED）；**三仓已按 Owner 指令直接合并 main（2026-12-24，不走 PR）**：sem **`7431a84`**（PR #44 内容）、window-runner **`9a360f2`**、linux-runner **`01f2e64`**（合并前 fmt --check 先行）；[INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) **Approved 0.2.1**（Owner「批准」，`download_failed` 转正式）；真机测试环境已授权 = **10.1.1.20（可部署可更新）+ 本机 window runner**；SEM 已部署 git-7431a84 + 全新 enroll（computer 38695947 / runner b3bb2db8）+ discovery 真机 PASS + 凭据密钥已配（O-3 闭合）；G-1/G-2 接线修复轮 `feat/install-loop-wiring` 已复核：G-1/G-2/协议/TB-013/linux 对等全 CLOSED，**W-1 MAJOR 单点 OPEN**（window 终态重试缺 `COMMAND_ALREADY_TERMINAL` 对账分支）→ W-1 修复 `48ffe70` **定向复核通过（CLOSED，总判定=通过）** → runner 双仓二次合并 main（window **`0e2dcaf3`** / linux **`f2763de6`**）；进行中 = 本机 runner 升级 + 全链真机 mint 重测）
- Authorization: **Authorized（实现，sem / smark-window-runner / smark-linux-runner 三仓内）**——依据 = Owner 批准的设计候选（blob `b4879653`）+ [IVP-SEM-RUNNER-INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) **Approved 0.1.0**（范围修订后 **Approved 0.2.0**，见 138）；生产启用单独授权（协议 §13 ⑥）
- Last Updated: `2026-12-24`
- Owner: Idevance 项目 Owner
- Execution Links: 实现代理（Owner 派发会话，2026-12-24）· 修复轮执行代理 + 残余修复执行代理（控制会话直接启动）· DEV-REVIEW-142 独立评审 + 定向复核代理
- Result Directory: `result/DEV-TASK-135/` — [已归档](../../../result/DEV-TASK-135/README.md)（实现归档 + 独立评审 + 定向复核报告）
- Related: [设计候选（已批准）](../../认知/无人值守MCP初始安装-设计候选-2026-12-24.md)（blob `b4879653`）· [138 设计候选（已批准）](../../认知/Runner-Harness盘点检测与安装引导-设计候选-2026-12-24.md)（blob `1b5c282d`——范围修订与 OC-138-1…5）· [IVP-SEM-RUNNER-INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md)（**Approved 0.2.0**）· [IVP-SEM-RUNNER-DATA-001](../../../protocol/IVP-SEM-RUNNER-DATA-001.md)（Approved 1.1.0——会话/门/redaction 先例）· [IVP-SEM-OPS-001](../../../protocol/IVP-SEM-OPS-001.md)（Approved 0.3.0——ops 增量落点）· [INSTALL-001 0.2.1 增量提案草案](../../../protocol/IVP-SEM-RUNNER-INSTALL-001-0.2.1-增量提案-草案-2026-12-24.md)（Draft——`download_failed`，待 Owner 批准）· TB-013/TB-002/TB-004/TB-010（[登记册](../../治理/技术-决策-基线-登记册.md)）· 执行边界 2026-12-24 附记（机器准备面）
- Source baseline: 开工时钉住各仓 HEAD（设计基线：sem `2c9cc27`、window-runner `e18a8bc`、linux-runner `6bfcb6b`）

## 1. Objective

按已批准设计（133 + 138）与协议（INSTALL-001 Approved 0.2.0）实现 web(ops) → SEM → Runner 的无人值守 Harness 盘点、检测与 MCP 初始安装链：①SEM 五端点（poll/receipts/progress/results/discovery）+ 状态机/单槽/审计/凭据密文存储；②Runner 安装事务执行器（`harness_install` 字段化白名单路径）+ **Harness 盘点与 idevance MCP 注册检测**（`harness_discovery`）+ **固定引导提示词路径**（`harness_guidance`——harness 经其 LLM 自装，setup_ticket 自拉取 cpk_，平台地址经命令下发）。完成 = TBD-S1/TBD-C1（含 0.2.0 扩展）交付 + 双平台契约测试绿 + 独立评审闭环 + Owner 验收（生产启用另行授权）。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

开工前实读并钉 blob：①设计候选 blob `b4879653` 全文（八域 + R-133-1…4 + OC-1…OC-5 + O-1…O-9）；②INSTALL-001 **Approved 0.1.0** 全文（四端点/状态机/单槽/redaction/白名单/§5.6 恢复/§13 迁移顺序）；③DATA-001（会话头/门/退避/audit 先例）；④OPS-001 0.3.0（ops 面 + TB-010 errata 模式）；⑤执行边界 2026-12-24 附记；⑥DEV-REVIEW-133 评审 + 定向复核报告（3 条非阻塞残留观察随行）。

### 2.2 实现域

1. **SEM（sem-server）**：`/internal/runner/v1/install` **五端点**（poll/receipts/progress/results/**discovery**）+ 安装命令状态机（§5.5，跨 kind 单槽）+ 单槽双侧校验 + 审计账（operator=sub/key_id+指纹；guidance 铸造审计链五字段 §5.7）+ 凭据密文存储（静态加密选型 = O-3 实现级定案）+ stale 提示位（6h 窗，env 可调）+ **SEM 模板库**（引导提示词模板单源/版本化/sha256/占位符封闭替换自检）+ **setup_ticket 签发与兑换端点**（一次性/15min TTL/绑定/兑换即吊销；兑换端点协议承载形态随 TBD-S1 定稿按 138 设计候选 O-138-5 呈报定案）。
2. **Windows Runner**：安装事务执行器（download→verify→install→configure→validate 相位）+ durable journal（凭据脱敏视图 §5.6.1）+ 重启续做/`credential_unavailable` 终态（§5.6.4）+ 白名单/根护栏双侧校验 + 凭据只写 Harness MCP config（用户级目录、OS ACL）+ 失败清理表（设计 §9.3）。
3. **Linux Runner**：同 2（跟随实现；musl 守护进程环境适配）。
4. **协议交付物**：TBD-S1（sem 仓 OpenAPI/JSON Schema + `runner-install-samples.json` fixtures，参照 DATA-001 先例）+ TBD-C1（提供方契约测试 + 双平台消费方契约测试 + redaction 三处扫描断言）。
5. **ops 发起面**：[IVP-SEM-OPS-001](../../../protocol/IVP-SEM-OPS-001.md) **0.4.0 增量提案草案**（发起/撤回/读面端点 + `sem-ops-install` scope，TB-010 errata 模式）——**提案须 Owner 批准后方可实现 ops 端点**；ops 前端交互随 ai-pm-frontend 另线或后续增量。
6. **实现级定案回填**：O-3（SEM 静态加密方案）/O-8（第二命令拒绝 vs 排队细则）/O-9（TLS 门现状披露）；评审残留 3 条（expect_exit_code 值域/reason= 统一）随实现消化。

7. **Harness 盘点与 MCP 注册检测（138 域①②，`harness_discovery`）**：七工具（opencode-cli/opencode-desktop/z-code/deepseek-harness/codex/trae/workbuddy）三级探测矩阵（exec/安装痕迹/config）双平台实现 + 文件级谓词（五工具 + trae TRAE CLI + workbuddy 信任闸门受限登记）+ discovery 端点上报（自主上报 enroll 首检/启动首检 + 命令触发；`mcp_registered=null`/`detected=unknown` 如实透传不推断）。
8. **固定引导提示词路径（138 域③，`harness_guidance`）**：模板 sha256 强制校验 → headless 注入（已证实通道 opencode `run`/codex `exec`；其余工具 probe 相位 `no_guidance_channel` 拒绝）→ guide 相位进程事实监督（有限采集条款默认关闭）→ verify 复检谓词（终态唯一依据）；setup_ticket cpk_ 自拉取（Runner 与提示词零经手）；平台地址经 `platform_base_url` 命令字段下发（Runner 本地配置兜底同源，不硬编码）。
9. **协议 0.2.0 交付物扩展**：TBD-S1 扩展（discovery/guidance schema + fixtures + ticket 兑换端点承载形态定稿呈报）；TBD-C1 扩展用例全落（协议 §12 0.2.0 增量：guidance 全链/discovery 双路径与终态映射/setup_ticket+有限采集零落盘扫描/单槽跨 kind 互斥）。

### 2.3 Documentation

- 三仓实现分支 + 测试；TBD-S1/TBD-C1 交付；OPS-001 0.4.0 提案草案；result/DEV-TASK-135/ 归档；任务/看板回填。

## 3. Non-goals

- 不改 DATA-001/IDENTITY-001 冻结语义；不实现 ops 前端 UI（另线）；不实现 `runner_update` 命令种类（132 线预留）；生产启用/真实凭据注入（另授权）；Harness 运行时本体改造。

## 4. Inputs and constraints

- **TB-016 合规**：已查目录——本任务为 133 已批准设计的实现任务，无重复覆盖。
- 约束：TB-013 逐字红线（cpk_ 值零出现于日志/审计/journal/错误/ops 读面；三处扫描断言为验收门）；协议 Approved 语义不得改（增量须修订提案）；执行边界附记不变量（无 shell 语义/字段化白名单）双侧强制；显式路径 git add。

## 5. Deliverables

1. sem 分支：四端点 + 状态机 + 审计 + 凭据存储 + TBD-S1；2. smark-window-runner 分支：安装执行器 + journal + 测试；3. smark-linux-runner 分支：同款；4. TBD-C1 契约测试 + redaction 断言；5. OPS-001 0.4.0 增量提案草案（Owner 批准门）；6. result 归档 + 任务/看板回填。

## 6. Verification baseline

- 各仓开工 HEAD 钉住；本地 + CI 全绿；TBD-C1 场景清单（协议 §12：全链/hash_mismatch/备份回滚/重启续做/重复 offer/重复 result/跨 Runner 404/白名单违例/redaction 扫描）全过。
- Exit criteria：独立评审（全新代理）完成；BLOCKER/MAJOR 闭环；Owner 验收（生产启用另授权）。

## 7. Acceptance criteria

- [ ] 协议 Approved 语义逐端点/逐状态机迁移符合（TBD-C1 全场景绿）；
- [ ] TB-013 红线扫描断言三处全绿；journal 凭据脱敏视图实测；
- [ ] Windows + Linux 双平台无人值守安装实测（免凭据相位续做 + credential_unavailable 重试链）；
- [ ] OPS-001 0.4.0 提案草案备好（未批准不实现 ops 端点）；
- [ ] 独立评审完成，BLOCKER/MAJOR 闭环并定向复核；
- [ ] result/DEV-TASK-135/ 归档完整；任务/看板状态同步。

## 8. Dependencies and risks

- Dependencies：INSTALL-001（Approved）；DATA-001 会话/门；DIST-001 制品面（harness 制品类目随实现登记）；134 线共享 window-runner 仓的分支协调。
- Risks：凭据面实现级安全（O-3 选型须过安全关注）；无人值守半安装状态恢复；双会话并行改同仓协调。

## 9. Authorization boundary

- Authorized：三仓内源码/测试/ fixtures 分支交付；OPS-001 0.4.0 **提案草案**（文档，dev-ai-om/protocol 草案状态）；dev-ai-om 任务/result 归档。
- Prohibited：协议 Approved 语义变更；DATA-001/IDENTITY-001/OPS-001 已批准部分改动；ops 端点实现（0.4.0 批准前）；生产部署/启用；真实凭据操作。
- Authorization source：Owner 2026-12-24「go」批准 133 设计与协议（实现任务可立项；协议 §13 迁移顺序 ③）。
- Stop conditions：O-3 凭据存储选型无法安全落地；发现协议语义缺口无法以实现消化（上报修订提案）。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-24 | 控制会话 | 任务立项（Ready；设计+协议已批准、实现可派发）；登记索引/看板；派发提示词交 Owner | 本文件；dev-ai-om 提交 |
| 2026-12-24 | **Owner**（记录：控制会话） | **暂停**（未派发）：提出三项功能修订——①Runner 盘点本机 OS 已装 harness（opencode cli/opencode desktop/z-code/deepseek harness/codex/trae/workbuddy 七项）；②检测各 harness 的 idevance MCP 注册；③未装则 Runner 发起固定引导提示词、让 harness 经 LLM 自装并告知平台地址（如 http://10.1.1.20）。属 133 已批准设计的范围修订——设计修订立项 [DEV-TASK-138](DEV-TASK-138-Runner-Harness盘点与安装引导设计.md)；本任务暂停待其批准后修订契约 | 本文件 §11；DEV-TASK-138 |
| 2026-12-24 | **Owner**（记录：控制会话） | **批准 138 + 解除暂停**：「批准 138（按推荐）」落地（设计候选 r1 + INSTALL-001 Approved 0.2.0 + OC-138-1…5 + 执行边界附记）；本契约按 138 设计修订（§2.2 增域 7/8/9、域 1 五端点+模板库+setup_ticket 端点）解除暂停转 **Ready** | 协议 §15「0.2.0（批准合并）」行；执行边界附记；本文件 §2.2；看板 |
| 2026-12-24 | 实现代理 | 三仓 0.2.0 实现完成：sem 五端点+模板库+ticket（268 tests）PR #44 CI 绿；window 228 tests；linux 155 tests CI 绿；TBD-S1（OpenAPI/Schema/fixtures）0.2.0；OPS-001 0.4.0 草案扩盘点区块（Proposed）；O-3/O-8/O-9 定案登记；result/DEV-TASK-135 归档 | result/DEV-TASK-135/README.md；三仓 feat/install-channel 提交见 README |
| 2026-12-24 | 修复轮执行代理（控制会话按 2026-12-24 授权直接启动） | 修复轮交付（各为基线之上单笔修复提交，已推送）：sem `63142c9`→`981c56a`、window `4808720`→`700c664`、linux `12c8d00`→`aa4bfb5`。**F-1**：`assert_reportable` panic 消除 + 双端 durable 终态投递原语（linux `reporting.rs` / window `SemInstallTerminalDelivery.cs`——先持久 journal 后发送、发送失败 Deferred 保留重试源、不可上报决策不发送不落盘）+ `download_failed`@download 三端单点 **provisional** 注册（sem 枚举 + 迁移 0014 两表 CHECK + OpenAPI/JSON Schema 同步，四处成文）+ `hash_mismatch` 保持 verify 专属；**F-2**：双端 `PROVEN_CHANNELS += trae→traecli exec` + discovery `cli_headless` 标签由通道表单一事实源派生 + linux dispatch seam 用例；**F-3** sem results 接受面显式偏差登记（校验零放宽）；**F-4** window `ArgumentList` 数组注入；**F-5** `family_machine_plane_present` 真实家族级判定；**F-6** window 空壳 `limitedCaptureEnabled` 参数移除 + 有限采集未实现如实登记；**F-7** 8.3 短名归一 / 占位符残留拒绝三端对称 / linux 绝对路径契约 | 三仓分支（已推送）；注记文件 sem `cb6c2841` / window `9c066362` / linux `643e46a6` |
| 2026-12-24 | 原独立评审代理（DEV-REVIEW-142 同会话定向复核） | 定向复核**通过**（F-2 PARTIAL）：前置门五项通过（tip 钉定一致 / 协议记录零改动 INSTALL-001 `d1fcba69`·DATA-001·OPS-001 / 文件域干净 / 134 线分支与 worktree 零触碰 / OPS-001 0.4.0 零实现红线）；F-1 四子项全锚 CLOSED；F-3…F-7 CLOSED；**F-2 PARTIAL**——功能、单一事实源、标签派生、linux dispatch 用例成立，**window trae dispatch seam 用例缺位且提交信息声称已交付（声明失实）**；F-4 附注记（提交信息「quoting-hostile bodies」措辞夸大——fixture 仅 LF 多行）。亲跑：sem **269/0**、window **234/234**（安装/引导域 46/46）、linux lib **165/0** + sem_install **58/58**（`--all-targets` 22 例失败全部为 134 域 exec_gate 跨容器缓存伪影，同 commit CI run `51563065737` 绿）；TB-013 journal 扫描 9/9 亲验 + 三仓 `cpk_` 复扫零泄漏。残余：真机实测（Owner 验收门）/ `download_failed` 增量待批 / window 两项小待办 / 生产启用另授权 | [定向复核](../../../result/DEV-TASK-135/DEV-REVIEW-142-定向复核-2026-12-24.md)（blob `f95426f2` @ `f8a093ed`） |
| 2026-12-24 | 控制会话 | **INSTALL-001 0.2.1 增量提案草案**起草并登记目录（Draft，待 Owner 批准）：reason_code 注册表新增 `download_failed` @ download、仅 `harness_install`；`hash_mismatch` 保持 verify 专属；提供方非法配对 400 `COMMAND_INVALID`；minor additive；发布次序 = SEM 接受面先行、Runner 发送面同窗口跟进；回滚 = SEM 应用层回退且 DB CHECK 不收缩。依据 = DEV-REVIEW-142 F-1② 及定向复核核证的三端 provisional 注册（sem `981c56a` / window `700c664` / linux `aa4bfb5`）。协议记录 Approved 0.2.0（blob `d1fcba69`）零改动 | [0.2.1 增量提案草案](../../../protocol/IVP-SEM-RUNNER-INSTALL-001-0.2.1-增量提案-草案-2026-12-24.md)；[协议目录](../../../protocol/catalog/README.md) |
| 2026-12-24 | 残余修复执行代理（控制会话直接启动） | 定向复核残余处置（控制会话裁定 = 补测 + 追加式更正，禁止改写历史）：window-runner `feat/install-channel` 续提交 `d8754c7`（补 `Guidance_executor_trae_channel_launches_exec`——照 codex 用例形态的 trae dispatch seam 用例；补 `Guidance_prompt_travels_verbatim_through_quoting_hostile_bodies`——内嵌双引号/全角引号/尾反斜杠/`%VAR%`/CRLF 敌对正文逐字节等值）→ `8319fbe`（补 `Discovery_trae_channel_label_matches_the_proven_dispatch_table`——注记 §2 当时点名的第二个不存在的用例；trae discovery 标签 `cli_headless` 与 `ProvenChannels` 单一事实源一致）；两笔提交信息与注记 §4 逐项更正 `700c664` 的失实声明；**生产代码零改动**。测试：Windows.Tests **237/237**、安装/引导域 **49/49**。控制会话对仓库核实：提交链、三条用例在位、注记引用的 window 测试名**除一个已被取代的旧名外**全部真实存在（旧名 `Guidance_executor_trae_proven_channel_dispatches_traecli_exec` 无对应方法——dispatch seam 用例以新名 `Guidance_executor_trae_channel_launches_exec` 交付；本行初版曾写「全部真实存在」，2026-12-24 按残余复核 P-R1 更正） | window `feat/install-channel` @ `8319fbe`；注记 `docs/install-channel-fix-round-notes.md` §4 |
| 2026-12-24 | 原独立评审代理（DEV-REVIEW-142 残余单项复核）+ 残余修复执行代理（P-R1 勘误） | 残余复核：**F-2 CLOSED**（`Guidance_executor_trae_channel_launches_exec` 完全满足原处置要求；`Discovery_trae_channel_label_matches_the_proven_dispatch_table` 标签派生与 linux 对称；三新用例显式 3/3）、**F-4 注记消解**（敌对正文用例覆盖内嵌双引号/全角引号/尾反斜杠/`%VAR%`/CRLF 等并 ordinal 逐字节等值）；提交信息与注记 §4 第 1–3 项如实；零生产代码改动 / 134 线零触碰 / 协议记录 blob `d1fcba69` 未变 / `download_failed` 仍 provisional 均亲证；门禁复跑 window 全量 **237/237** + 安装/引导域 **49/49**。记账项 **P-R1**（非阻塞）：注记 §2 首个测试名无对应方法（以新名交付）——已由 window `a178a7b` 追加注记 §4 第 5 项勘误（纯文档 +1 行；控制会话机械核实父提交 `8319fbe`、仅该文件、计数不变未重跑——未再起评审轮）。观察 **O-1**（非本任务域）：`WindowRunner.Core.Tests` `JournalFailure_DoesNotAffectExecutionFacts` 为基线既有 flaky（轮询竞态，两分支均未触碰；已具名记入 DEV-TASK-134）。0.2.1 提案草案轻量核对**无不符**（H.2 约束 1–4 / H.3 测试名 / H.4 发布次序论证 / H.5 注册点逐一与三端实态一致）。**代码级交付已无已知未闭合项**；唯一开放门 = 双平台真机无人值守安装实测 | [残余复核](../../../result/DEV-TASK-135/DEV-REVIEW-142-残余复核-2026-12-24.md)（blob `9f8561bc` @ `b6d5cf02`）；window `feat/install-channel` @ `a178a7b` |

## 11. Status log

- 2026-12-24: Created as **Ready**（Owner「go」批准设计+协议后立项；派发提示词交 Owner）。Actor：控制会话。
- 2026-12-24: DEV-REVIEW-142 独立评审返回 **ACCEPT WITH CHANGES**（0 BLOCKER / 2 MAJOR / 5 MINOR）：F-1（MAJOR）download 相位失败被误标 hash_mismatch@download（协议闭集仅配 verify）——linux assert_reportable panic / window 异常致终态结果无法发送（滞留至 6h stale）；F-2（MAJOR）trae 通道不一致——discovery 报 cli_headless 而 PROVEN_CHANNELS 仅 opencode/codex，trae guidance 必失败；F-3…F-7 五项 MINOR（results 任意非终态接受/Arguments 拼接转义边界/死代码探测缝/有限采集空壳分支/根护栏短名归一等）。核对通过：**TB-013 亲验成立**（三仓 cpk_ 全量扫描逐行归类零泄漏、AES-256-GCM fail-closed、ticket 一次性/15min/绑定/兑换即吊销、8 场景锚+双端 journal 扫描断言亲跑通过）；测试复现全一致（sem 268/0 亲跑、linux 155/0 容器亲跑、window 安装/引导域 40/40、PR #44 三检查绿、fixtures 25 正/13 负字段级保真抽核全过）；九域 9/9；OPS-001 0.4.0 零实现红线亲证；DEV-REVIEW-133 残留 3 条 CLOSED。**验收前置**：修复轮+定向复核、双平台真机实测、window/linux PR 创建。修复轮代理已由控制会话按 2026-12-24 授权直接启动。报告 blob `c0b1ca52` @ `f7300fea`。Actor：独立评审代理；记录：控制会话。
- 2026-12-24: **Ready → Paused**（Owner 暂停，未派发）：三项功能修订（Harness 盘点/idevance MCP 注册检测/引导提示词 LLM 自装+平台地址传递）超出已批准 133 设计范围——设计修订任务 DEV-TASK-138 立项；本任务待修订批准后修订契约再解除暂停。Actor：Owner；记录：控制会话。
- 2026-12-24: **Paused → Ready（契约修订解除暂停）**——Owner「批准 138（按推荐）」（设计候选 r1 blob `1b5c282d` 批准 + INSTALL-001 升 Approved 0.2.0 + OC-138-1…5 确认 + 执行边界附记落地）；本契约吸收 138 设计（§2.2 增域 7/8/9；域 1 五端点+模板库+ticket 端点）与 F-2 有限采集边界成文、F-4 trae 矩阵修订。Actor：Owner；记录：控制会话。
- 2026-12-24: 修复轮交付 → DEV-REVIEW-142 定向复核**通过**（F-2 PARTIAL：window trae dispatch seam 用例缺位 + 提交信息两处声明失实——非功能缺陷、非阻塞）。维持 **In Review**：残余修复（window 补 trae dispatch seam 用例 + quoting-hostile body 用例 + 追加式声明更正；控制会话已派）→ 142 原评审者单项复核；**验收前置**：双平台真机无人值守安装实测、window/linux PR 创建、`download_failed` 协议增量（INSTALL-001 minor，三端同发）批准 → Owner 验收。Actor：修复轮执行代理 + 原评审代理；记录：控制会话。
- 2026-12-24: 残余修复交付（window `d8754c7`→`8319fbe`，生产代码零改动，237/237·49/49）→ 142 原评审者**残余单项复核进行中**（F-2 可否 CLOSED + 声明更正准确性 + 门禁复跑 + 0.2.1 提案核对）。INSTALL-001 0.2.1 增量提案草案已起草并登记目录（Draft，blob `199af1fe` @ `ff6cd0ce`）。Actor：残余修复执行代理；记录：控制会话。
- 2026-12-24: 残余复核 **F-2 CLOSED、F-4 注记消解**（P-R1 记账项经 window `a178a7b` 勘误收口）。维持 **In Review**：代码级评审全部闭合；**未达 Owner 验收——唯一开放门 = 双平台真机无人值守安装实测**（环境待 Owner 指定：一次性 SEM 实例 + 分支构建的临时 Runner + 可写 MCP 注册的 harness；不触碰 10.1.1.20 现网 SEM 与已注册生产的 Desktop Agent）；另待 window/linux PR 创建（Owner 网页操作）与 `download_failed` 0.2.1 增量批准。Actor：原评审代理 + 残余修复执行代理；记录：控制会话。
- 2026-12-24: **Owner 三项批复落地**：①「批准」→ [INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) **Approved 0.2.1**（`download_failed` 转正式；协议记录 blob `575ac932` @ `622eb4c9`；提案文件转已批准并合并；目录同步）；②真机测试环境 = **10.1.1.20（Owner：测试环境、可部署可随便更新）+ 本机 window runner**——推翻此前「不触碰现网」的自我设限，部署/更新已授权；③「不需要创建 PR，直接合并到 main」→ 三仓 `feat/install-channel` 当日 squash 合并：sem **`7431a84`**（PR #44 内容随之入 main）、window-runner **`9a360f2`**、linux-runner **`01f2e64`**（合并检查单含 fmt --check 先行——134 线教训应用）；merge worktree 清理、分支保留。Actor：Owner；记录：控制会话。
- 2026-12-24: **部署 + 真机实测（部署实测代理，控制会话授权启动）——三阶段完成**：①**SEM 部署 10.1.1.20**：`idevance/sem-server:git-7431a84` 替换 `git-2c9cc27`（本地构建 → save/load 宿主机管道；`.image.env` 先备份；迁移 **0012/0013/0014 全部应用**；身份 `sem-identity-f3ed8b3a` 不变；回滚序列落纸）。**事实修正**：旧注册 9f592a4e/18cf7a24 属 2026-12-23 已停用旧栈——新栈数据卷为空表；本机 `%LOCALAPPDATA%\Idevance\WindowRunner\identity` 亦无身份文件（两处自洽）。②**全新 enroll**：computer **`38695947`** / runner **`b3bb2db8`** / key v1；服务公钥指纹与 SEM service key 一致；心跳 healthy（host_ip 192.168.2.103）。本机 runner 升级至 9a360f2 构建（原目录备份 `.bak-20261224`）。③**discovery 真机盘点 PASS**：命令 `cafd9605` 终态 **succeeded**（receipt→真机扫描→上报 accepted→审计链 4 条）；七工具全报、无 unknown——**opencode-cli detected v2.5.1（唯一已证实通道 cli_headless）、mcp_registered=false**；z-code/deepseek-harness detected（通道 unverified）；其余 not detected。④**guidance 在凭据铸造面正确 fail-closed**：模板注册先被 TB-013 检查正确拦截（body 含字面 credential 名），修正后注册成功（`idevance-opencode-guidance` v1 sha256 `f1794cad…`，占位符封闭集三条）；铸造 `Vault(KeyMissing)` fail-closed——容器 env 无 `SEM_INSTALL_CREDENTIAL_KEY`（**O-3 静态凭据密钥未配置 = 已知 Owner/IAM 残留**）。⑤harness_install 三要素缺一（凭据铸造阻塞）不做实测；制品托管面可用但 `downloads/manifest.json` 版本陈旧（e18a8bc）。**新缺陷两项（控制会话已对 9a360f2 代码逐条核实）**：**G-1** `SemResidentLoop` 未接线 install poll/discovery 上报（`SemRunnerInstallClient` 组件交付但生产代码 0 调用——违反契约域 7「命令触发盘点」/域 8「命令领取」；实测经外部驱动进程桥接）；**G-2** enroll 后 `FirstRunPanel` 永久 Collapsed + 信任（pin 标志）不持久——重启后 resident loop 无法从 UI 重开（「重启后开关要点回」怪癖的根因）。另：`admin computer create-enrollment` 每次调用新建 computer → 两个废弃 computer（`8a6a9c25`/`34781894`）待清理。修复轮已由控制会话授权直接启动。本机常驻 loop-driver（PID 9872）为临时测试设施。Actor：部署实测代理；记录：控制会话。
- 2026-12-24: **Owner「生成」→ O-3 凭据密钥配置完成**（控制会话宿主机操作，值不出主机）：`SEM_INSTALL_CREDENTIAL_KEY`（32B base64）生成并写入 10.1.1.20 compose `.env`（原文件备份 `.env.bak-20261224-key`）；`docker-compose.apps.yml` 补环境映射（备份 `.bak-20261224-key`）；`deploy-dc.sh up -d sem-server` 重建——容器 env 长度 44 核实、身份 `sem-identity-f3ed8b3a` 锚不变、日志无错、runner `b3bb2db8` 心跳恢复（14:05:51Z healthy）。`Vault(KeyMissing)` 阻塞解除；**guidance/install 全链 mint 实测留待修复轮合并后的重测**（当前本机 runner 尚未接线 install poll——G-1 修复中，先 mint 会产生无领取者的挂起命令占单槽）。**孤儿清理执行结果**：admin CLI 无 computer 删除子命令（仅 create-enrollment/list/enrollment revoke/runner revoke/…）；两个 orphan（`8a6a9c25`/`34781894`）的注册码**已过期且从未消费**（惰性数据）；行保留，真实清理 = sem 侧补 `computer delete/purge` 管理命令（小增量，另议）或 DB 手术（不建议）。Actor：控制会话（Owner 授权）；记录：控制会话。
- 2026-12-24: **G-1/G-2 修复轮交付（修复轮执行代理，控制会话授权启动；控制会话已机械核实 tip/链/接线点）**：window-runner `feat/install-loop-wiring` @ **`201142b`**（基线 `9a360f2`；`28d14c3` G-1 + `059597c` G-2 + `201142b` 既有 flake 稳定化）；linux-runner 同名分支 @ **`32cd397`**（基线 `01f2e64`，单提交）。**G-1**：`SemResidentLoop` 构造器新增可选 `SemInstallChannelHost`（不传 = 行为不变），每数据 poll 迭代后 `RunTickAsync`——新编排器顺序执行：pending progress 刷新（`HighestDonePhase` 先落盘）→ pending 终态补投（`PendingTerminalReports`）→ journal 驱动续做（§5.6.3/§5.6.4）→ discovery 首检（enroll 首检 `DiscoveryEnrollFirstCheckPending` 持久标记 + 启动首检每进程一次）→ install poll 按 kind 分派（install→executor 五相位 / guidance→executor / discovery→RunAll + §5.9 command 上报不走 /results）；终态一律经 `SemInstallTerminalDelivery`（新增可选 commandKind）；重复 offer 拒绝执行。**G-2**：`AgentUiSettings.ResidentLoopEnabled` 持久化 + 启动自动恢复（已 enroll 且曾启用）；信任来源 `ResolveTrustSource`（手输或 DPAPI 存储身份恢复）；normal mode 增「重新配置连接」入口（复用 first-run enroll 流，debug 面不暴露）。**linux 接线核查 = 未接线、已修复**：`sem_install/loop_host.rs`（1720 行）+ `RunnerLoop::cycle()` 接 `host.tick()` + daemon 可选 `install` 配置段（缺省不接线行为不变）+ 异步孪生终态原语 `deliver_terminal_result_async`；linux 无进程内 enroll 钩子 → `enroll_first_check` 未实现（startup 首检覆盖，偏差如实登记）。**测试**：window 基线 371 → **381**（净增 10，`SemInstallChannelLoopTests`：端到端 receipt→执行→终态 / discovery 不触 /results / 首检各一次 / 重启 credential_unavailable / pending 补投 / §7 drop / guidance succeeded / trust-pin 恢复 / TB-013 扫描）5 连跑全绿；linux 容器 **284/0**（净增 4）+ fmt --check 干净 + clippy -D warnings 干净（合并检查单三项全过）。偏差 9 项如实单列（含既有 flake 测试侧稳定化单独提交、`SemGuidanceProcessRunner` 补接口实现一行、linux enroll 首检缺、WPF code-behind 不可单测建议真机复核等）。复核已派 142 原评审者。worktree 保留：`D:/projects/dev-task-135/{window,linux}-loop-fix`。Actor：修复轮执行代理；记录：控制会话。
- 2026-12-24: **DEV-REVIEW-142 接线修复轮复核返回：不通过（单点）**（原评审者同会话；控制会话已机械核实 W-1 两端代码事实）。**CLOSED**：G-1（编排器接线生命周期逐项）、G-2（持久化/自动恢复/三层裁决/重配置入口）、协议 §5.2–§5.9 逐条（journal-before-receipt / HighestDonePhase 先落盘 / 重复 offer 拒执行 / credential_unavailable 续做 / discovery 报告即终态零 /results / §5.9 中性化）、TB-013（window 4 处 AssertNoSecret + linux 4 例捕获体扫描亲跑）、linux 对等性（enroll 首检缺位表态：可接受、准予登记）、9 项偏差全 CLOSED/登记、门禁亲跑一致（window 288+93=**381** ×2 / linux **284/0** + fmt + clippy）、越界零触碰。**W-1（MAJOR，唯一阻断）**：window `MakeTerminalResultSend`（`SemInstallChannelHost.cs` f1f7b085:699-716）catch 只吞 `COMMAND_UNKNOWN`，`COMMAND_ALREADY_TERMINAL` 409 穿出 → Deferred → 每 tick 以新 result_id 重发 → 永久 409 环 + journal 永不清账（触发 = SEM 已提交终态但响应丢失）；宿主注释声称 ALREADY_TERMINAL 已对账——**注释与实现不符**；linux 孪生已有正确对账分支（`loop_host.rs` f5ac3eb9:930-941）。修复方向 = 镜像 linux reconcile + 修正注释 + 回归用例（单点，window only）。**可上真机重测 = 是**（W-1 为 ack 丢失运维残留，不影响重测有效性；真机清单须含 UI 组装项——偏差⑦）；**可合并 = 待 W-1**。随记 W-2（MINOR：progress id 重试不复用）、W-3（登记：未映射 profile receipt 前拒绝的 6h stale 运维语义）。报告 blob `9b0ba2a1` @ `2e133e1f`。W-1 修复已由控制会话授权直接启动。Actor：原评审代理；记录：控制会话。
- 2026-12-24: **W-1 修复轮交付 + 定向复核通过 + runner 双仓二次合并 main**。**修复**：window `feat/install-loop-wiring` @ **`48ffe70`**（`d981afa` catch 过滤器扩展 `COMMAND_UNKNOWN or COMMAND_ALREADY_TERMINAL` → 两码清账 reconcile + XML 注释修正；`48ffe70` 回归用例含收敛三断言：PendingTerminalReports 耗尽 / journal 文件删除 / results 恰一次发送）；门禁 **382/382**（381+1）+ 安装域 34×3 连跑全绿 + stash 自证（回退修复→用例失败复现 409 环）；修复代理经临时 detached worktree + CAS update-ref 前移分支，其披露的 `dev-task-135/window-loop-fix` 陈旧 index（= 201142b 逐字节一致）已由控制会话核实并对齐到 `48ffe70`（clean）。**复核**（原评审者同会话）：**W-1 → CLOSED，总判定更新为「通过」**；复核者独立实证回归敏感性（仓外 clone 回退 Host 文件 → FAIL / 修复在位 → PASS）；门禁亲跑 1/1 + loop 类 11/11 + 全量 382/382 与声明一致；linux 孪生逐环节等价；边界零越界；披露 origin 分支仍 `201142b7`（推送/合并为控制会话动作）；报告追加 §12（新 blob `b3d44e9b` @ `0aa6202a`）。**合并**（squash 经临时 detached worktree，均用后即删）：window main **`0e2dcaf3`**（树 `88999ceb` == `48ffe70` 树 → 382 门禁对合并树成立；本仓 CI 仅 pull_request 触发，无 main push 工作流——仓库现状）；linux main **`f2763de6`**（树 `d9a68ab0` == `32cd397` 树 → 容器 284/0+fmt+clippy 门禁对合并树成立；fmt --check 本机复核过；main push CI run `51613900370` 进行中待绿）。SSH 直推，不走 PR；`feat/install-loop-wiring` 分支保留（删除待 Owner 授权）。**进行中**：本机 runner 升级到 `0e2dcaf3` 构建 + 全链真机 mint 重测（凭据密钥已生效）+ 偏差⑦ UI 组装项。Actor：修复执行代理 + 原评审代理 + 控制会话；记录：控制会话。

## 12. Completion / closure

实现经独立评审闭环 + Owner 验收后标记 Completed；生产启用单独授权（协议 §13 ⑥）。
