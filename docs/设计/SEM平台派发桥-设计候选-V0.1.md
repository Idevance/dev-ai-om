# SEM 平台派发桥 — 设计候选 V0.2（AI-PM Task → SEM harness 派发 → taskId 自取 → 结果回流）

- 状态：**草稿（Draft）——设计候选；非批准、非实现授权、非协议冻结**
- 版本：`0.2`
- 创建日期：`2026-12-25`
- 更新：`2026-12-25 V0.2` —— 按 [DEV-REVIEW-151 独立评审](../../result/DEV-TASK-151/DEV-REVIEW-151-设计独立评审-2026-12-25.md)（**PASS WITH CONDITIONS**，报告 blob `d135066e`）§7 条件 A–G 完成修订轮：A/B/C 为 M2 凭据链结论回填（§3.9/§8.2/§9/§12 T-9/T-10 + 提案草案同步改述），D–G 为勘误/表述级；**C1–C6 主干设计零改动**（评审口径：定向复核即可，无需整轮重审）。V0.1 原文见 git 历史（提交 `2c5951f4`，文件 blob `2cd059ba`）。变更摘要见 §0。
- 作者：M3 设计代理（控制会话派发；V0.2 修订轮同代理）
- 配套协议修订提案：[IVP-SEM-PLATFORM-001 定稿提案草案 2026-12-25](../../protocol/IVP-SEM-PLATFORM-001-定稿提案草案-2026-12-25.md)（不改原协议记录文件——其现为 Proposed/Draft 0.2，整合权在评审后控制会话；2026-12-25 修订轮 1 随本候选 V0.2 同步修订：T-9/T-10 改述 + R-9 勘误）
- 回答的问题：**ai-pm 里的一个 Task，如何（谁、何时、以什么载荷）变成 SEM 里的一次 harness 派发；Runner 启动 opencode 后如何凭 taskId 经 idevance-mcp 自取上下文干活并把结果交回 ai-pm。**

## 0. V0.1 → V0.2 变更摘要（逐条对应 DEV-REVIEW-151 §7 条件 A–G）

本版仅按独立评审 [DEV-REVIEW-151](../../result/DEV-TASK-151/DEV-REVIEW-151-设计独立评审-2026-12-25.md)（PASS WITH CONDITIONS，2026-12-25）§7 的七项修订/勘误条件做接口登记、证据状态更新与勘误；不改 C1–C6 主干设计结论、三态核验结论与实现授权边界。M2/G-3 事实源：dev-ai-om `15e83ff5`（M2 主线执行轮登记，135 档 blob `507988ad`→`6dd27876`）+ `5c22f06d`（G-3 修复轮交付登记，修复提交 = window-runner `feat/g3-verify-predicate` @ `d0d3c9e`）。

1. **条件 A（§3.9/§8.2/§9 + 提案 T-10）——双 URL 约定条款化**：M2 实测否证「redeem 面与 MCP 面同基」假设（网关对 internal 路由 401 → redeem 只能 SEM 直连 `:18080`，DATA-001 internal-http 口径）；确立 `platform_base_url`（SEM 权威/redeem 基址）与 `mcp_url`（写入 harness 配置的真实 MCP 面）两参数独立。候选原「同基」表述全部改述为双 URL 约定；桥侧条款只锁「不得假设同基」；双 URL 的线路落点 = INSTALL-001 §5.7 占位符词表扩展，须 INSTALL-001 增量提案（协议原文明定词表扩展须修订），归 135/145 修复线——裁决范围扩入 T-10，不新立裁决点。依据：报告 §4 条件 A。
2. **条件 B（§3.9/§9/§12 T-10）——G-3 登记 + T-10 增不变量**：G-3（MAJOR）verify 谓词前缀匹配 → 假成功（`24d705f6`）/真链账面 failed（`762c95bc`），账面与事实背离；修复轮 `d0d3c9e`（部署配置 `RegisteredMcpUrl` 序数全等方案，385/385）已交付、闭账待干净复铸。§3.9「已证」状态补限定；T-10 增接口不变量「guidance verify 账面不作凭据有效性证据锚」（harness 自身经 /mcp 的独立认证 = 唯一有效性证明）；**C4 本体不加条款**（评审判定：execution 观察面账面=事实纪律已由 DATA-001 §5.6 tagged facts 承载，S-1 原样透传；G-3 属 INSTALL 通道 guidance verify 谓词的实现缺陷，修复归 window-runner 修复轮 + 135 闭账线）。依据：报告 §4 条件 B。
3. **条件 C（§9）——M2 三项结论回填接口表**：①/mcp 双凭据面（cpk_ 设备键 4 项验证链（权限真源 `devenv.device.granted_permissions`）/ lmms 平台 JWT）+ 26 工具往返真证（tools/list 26 与 A5 基线精确一致 + tools/call 200）；②cpk_ 签发纯 REST 程序化可达（`POST /v1/pm/devices` → `/credential`，明文仅一次；前置 = 活跃人类 JWT + 设备归属；默认权限含 `PM_MCP_READ`）——TBD 收窄为「租约 TTL vs 执行时长续期语义」；③剩余人工依赖 = 一条真实人类 JWT，自动化 = 服务主体——**服务主体凭据形态（无设备服务身份 vs 设备凭据路径）登记为 T-10 新子问题**。尾句「回填前凭据面不构成实现授权依据」按评审要求保留。依据：报告 §4 条件 C。
4. **条件 D（提案 R-9）——勘误**：原记录（`b4646309`）仅 §1–§10、无 §15 变更历史节；整合时「拟追加于 §15」改「新增变更历史节」。依据：报告 §3.6/§4-D。
5. **条件 E（§5.1）——勘误**：P-3 引 IVP-AI-PM-CANDIDATE-INTAKE-001 版本号陈旧（0.2.2 → 现行 0.2.7）——改引「Draft（未激活）」状态，不钉易漂版本。依据：报告 §4-E。
6. **条件 F（§6.3）——表述**：L-2 否决理由①「语义重定义需主版本」改述——原 §7 为 "breaking **unless reviewed otherwise**"，经评审批准的语义收窄正是本提案所走通道；否决结论不变（4MiB 谓词不匹配 + 复用 legacy 字段结构性劣势仍成立）。依据：报告 §3.2/§4-F。
7. **条件 G（§11）——表述**：SEM 侧回滚「平台通道 gate 关闭」标注**仅设计/部署面操作**（sem 现树无开关面实现），不与 ai-pm env gate（已实现）并列同态。依据：报告 §3.5/§4-G。

另有随评审 §6 建议并入的非条件修订：T-9 登记文本补第三候选「叠加」（报告 §6：D-04 作通道签名 profile + TB-002 Service JWT 作请求级身份断言叠加；触发条件 = 通道出现多生产者需通道内身份区分；1.0 alpha 单生产者无此需求，现在不必裁决）；T-10 前置事实状态补记「G-3 闭账」。

## 1. 上下文基线（认知加载披露，开工时钉住）

按 [加载-策略](../认知/加载-策略.md) 加载并实读；每项钉精确 blob（`git rev-parse <ref>:<path>`）。

| 来源 | 版本/提交 | 关键内容 blob |
|---|---|---|
| [IVP-SEM-PLATFORM-001](../../protocol/IVP-SEM-PLATFORM-001.md) | Proposed / Draft 0.2 | `b4646309` |
| [IVP-SEM-RUNNER-DATA-001](../../protocol/IVP-SEM-RUNNER-DATA-001.md) | Approved v1.1.0 | `69cc356a` |
| [IVP-SEM-RUNNER-INSTALL-001](../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) | Approved v0.2.1 | `575ac932` |
| [IVP-SEM-RUNNER-IDENTITY-001](../../protocol/IVP-SEM-RUNNER-IDENTITY-001.md) | Approved v1.0.0 | `b5a36c6b` |
| [执行边界（TB-007 权威来源）](../认知/执行-边界-SEM-运行器-执行框架-MCP.md) | Owner 已确认基线（2026-12-09 确认 + 12-15 重申 + 12-19 idevance-mcp 所指 + 12-24 两则附记） | `abf4eb37` |
| [技术-决策-基线-登记册](../治理/技术-决策-基线-登记册.md) TB-002/TB-006/TB-007/TB-013 条目 | 登记册 working tree | `fc7bd592` |
| [DEV-TASK-135](../开发/任务/DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md)（收尾节：guidance/setup_ticket/cpk_ 链、平台基址口径；V0.2 增：M2 执行轮 + G-3 修复轮登记行） | Completed（Owner 2026-12-25 验收）；V0.1 写作时点 blob `507988ad`，现行 main `6dd27876`（漂移 = `15e83ff5` M2 登记 + `5c22f06d` G-3 修复登记两行追加，已解释） | `507988ad`→`6dd27876` |
| [无人值守 MCP 初始安装设计候选](../认知/无人值守MCP初始安装-设计候选-2026-12-24.md)（V0.2 先例与诚实口径来源） | Owner 批准（含 OC-1…OC-5） | `cc3818ff` |
| [协议目录](../../protocol/catalog/README.md) | 登记册 working tree（2026-12-25 0.3 整合轮重钉，原时点 `1dfb38a1`） | `4d06a7d0` |
| **V0.2 增**：[DEV-REVIEW-151 独立评审报告](../../result/DEV-TASK-151/DEV-REVIEW-151-设计独立评审-2026-12-25.md)（修订轮直接依据） | PASS WITH CONDITIONS（提交 `b3cb1646`，origin/main 同 blob） | `d135066e` |
| **V0.2 增**：DEV-TASK-135 档 [M2 主线执行轮登记（`15e83ff5`）](../../docs/开发/任务/DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md) + [G-3 修复轮交付登记（`5c22f06d`）](../../docs/开发/任务/DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md) | 控制会话登记（控制会话声称已机械核实配置形状 + SEM DB 终态；window 谓词代码经本候选评审线独立亲读佐证） | 135 档 `6dd27876` 内两行；window 修复提交 `d0d3c9e`（`feat/g3-verify-predicate`，本地在案）；G-3 谓词证据 = window-runner `9e264b6` `SemHarnessDiscovery.cs` blob `773fe63a` |

**并行线边界声明（V0.2 更新）**：M2 凭据链验证线结论已于 2026-12-25 落 main（`15e83ff5`）并经 DEV-REVIEW-151 判定须回填——§9 接口表已按评审条件 C 回填；M2 线遗留的逐工具权限语义核对（IVP-AI-PM-MCP-001 线）继续归其所有，本候选不重复、不抢先下结论。

### 1.1 实现仓库证据基线（亲读钉 commit + blob）

| 仓库 | 基线 commit（树 blob） | 关键文件 blob | 事实 |
|---|---|---|---|
| ai-pm（origin/master） | `84aaefca`（树 `66a8f581`；本地 master `5be8ccd8` 落后，已按 origin/master 读） | `run_dispatch/sem_dispatch.rs` `3d320513`；`apps/ai-pm-worker/src/main.rs` `fc679dd8`；`sem_execution.rs` `fd2da676`；`idevance-sem-sdk/src/lib.rs` `43aadf2f`；`sem_sdk_adapter.rs` `a4f08911`；`pm-mcp/src/server.rs` `71763a8e`；`pm-mcp/src/tools.rs` `7cbb6777`；`pm-mcp/src/caller.rs` `b45a9103`；`pm-api/src/auth.rs` `ddb83486` | 派发/同步/释放循环、SDK、MCP 面、cpk_ 鉴权层实态 |
| sem（origin/main） | `7431a84`（树 `fce04eac`；本地检出 feat/install-channel `981c56a` 树与 7431a84 逐字节相同 `fce04eac`，工作树读取有效） | `execution_api.rs` `5c1aeb3d`；`allocator.rs` `fbbaa52a`；`identity/install_api.rs` `226849b2`；`sdks/rust/crates/idevance-sem-protocol`（wire 类型 `ExecutionRequest`） | 平台接受面、D-1 分配器、安装/引导/票兑换实态 |
| window-runner（origin/main） | `9e264b6`（树 `86df4023`；本地检出 feat/install-channel `700c664` 树不同，已按 origin/main 读） | `SemRunnerDeliveryCoordinator.cs` `8cdf296b`；`SemGuidanceExecutor.cs` `a127ab6d`；`docs/architecture/SEM-INTEGRATION.md` `d9d49cbd`；`AgentLauncher.cs` `c4117f9a` | delivery→harness 启动缺口、引导通道实态、Runner/Harness 边界文档 |
| dev-ai-om 休眠分支 | `origin/docs/runner-bootstrap-prompt-contract-2026-12-15` 尾 `20c53ed1` | `protocol/IVP-RUNNER-HARNESS-BOOTSTRAP-001.md`（仅存于该分支；main 无此文件、目录无登记行） | bootstrap_reference + 委派授权票的既往草案方向（Draft 未批准，仅作设计输入） |

## 2. 问题定义与总链路

### 2.1 缺口

TB-007（执行边界 2026-12-15 重申）强制规则 6 明言：**现行 SEM delivery 契约的 `prompt.content_type/body` 并未定义 taskId 引导启动契约**；不得悄悄重解释、臆造字段，实现依赖前必须经协调一致的协议修订定义 Task 引用、授权绑定、引导元数据、兼容性与一致性要求。本设计候选 + 配套提案草案就是该修订的候选文本。

三仓库现状拼起来的链路：

```text
ai-pm Task(ready)
  → delivery.task_run(queued)                       [已实现，有证据]
  → worker dispatch_round：POST /internal/sem/v1/executions
      （D-04 签名；execution_id = task_run 主键；幂等键持久化复用）   [已实现，有证据——但载荷为 legacy prompt 形态，见 §3]
  → SEM Inbox 幂等受理 + allocation outbox → D-1 分配 → execution_delivery(queued)
      （Computer 单槽 C3；claim 时绑定 binding_epoch）               [已实现，有证据]
  → Runner executions/poll 长轮询领取 + durable inbox + receipt     [已实现，有证据]
  → Runner 启动 harness（opencode）按 taskId 干活                  [【缺口】coordinator 明确不启动 harness；
                                                                     taskId 映射未定义；监督模式映射未定（Owner 项）]
  → harness 经 ai-pm /mcp 以自身凭据按引用取 Task/上下文、交结果     [MCP 面已实现；全链验证归 M2 线]
  → 执行事实回流：ai-pm sync_round 轮询 GET 快照 + 显式 release      [已实现（读回面）；SEM→AI-PM 回调面两侧均未实现]
```

### 2.2 三态标注口径（遵循无人值守安装设计候选先例）

- **已实现有证据（Existing/Verified）**：在上述钉定 commit 中亲读源码确认，或协议 Approved 且有真机/CI 证据。
- **已定义未实现（Defined/Not-implemented）**：协议或已批准设计已写明行为，代码未实现。
- **仅设计（Proposed，本候选）**：本文/配套提案草案提出、未经评审批准的候选行为。

## 3. 现状核验（逐段链路，三态标注）

| # | 链路段 | 状态 | 证据与要点 |
|---|---|---|---|
| 3.1 | Task → Run（task ready → delivery.task_run queued） | 已实现有证据 | ai-pm `sem_dispatch.rs` 候选查询：`run_kind='delivery' AND status='queued' AND executor_kind IS NULL AND next_dispatch_at<=now() AND scheduling_shield='none' AND t.status='ready'`（`3d320513`） |
| 3.2 | ai-pm → SEM 提交（POST /internal/sem/v1/executions） | 已实现有证据，**载荷形态与目标边界冲突** | worker 第四条循环装配 `SemSdkAdapter`（env fail-closed：`SEM_BASE_URL`/`SEM_PLATFORM_SIGNING_KEY_B64`/`SEM_PEER_KEY_B64`/`SEM_PEER_KEY_ID` 任一缺失 → 派发步跳过，`fc679dd8`）。**实况**：`prompt_body = "# {title}\n\n{description}"`（业务 Task 标题+描述直接进 prompt body）；`harness_profile` 硬编码 `"codex"`；`supervision_mode="unattended"`；`correlation_id=task_id`（`3d320513`）。这与 TB-007 红线（任务内容只进指针）冲突，是本候选要修正的第一对象。注意：该实现先于 2026-12-15 边界重申，属存量 legacy 形态而非已裁决例外——本候选将其显式定 为待迁移项，不为其辩护 |
| 3.3 | SEM 受理（Inbox 幂等 + execution + outbox 单事务） | 已实现有证据 | `execution_api.rs::submit_execution`：inbox `ON CONFLICT(request_id) DO NOTHING`；同 payload 重放 = 202 `Duplicate`；异 payload = 409 `IDEMPOTENCY_CONFLICT`；受理/执行行/分配意图一事务（`5c1aeb3d`）。D-04 RFC 9421 + Content-Digest 签名中间件 fail-closed（验证失败 401 无协议证据） |
| 3.4 | D-1 分配 → delivery | 已实现有证据 | `allocator.rs`：outbox 租约循环（lease 30s / max 100 次 / max 24h → dead）；`select_candidate` 按心跳带 + accepting_work + 非 draining + 槽位空闲；delivery INSERT `ON CONFLICT(computer_id) WHERE state IN ('queued','delivered','receipt_accepted')`（C3 单槽）；claim = 绑定线性化点（`fbbaa52a`）。能力匹配暂缓（V1 无 capabilities 过滤——`runner_requirements` 仅落库不参与分配） |
| 3.5 | Runner poll/receipt/observation/release | 已实现有证据 | DATA-001 Approved v1.1.0 + 双端 live 符合性 PASS（协议 §12–14）；window-runner resident loop 实态（`9e264b6`） |
| 3.6 | Runner delivery → harness 启动 | **【核心缺口】未实现（有意停用）** | `SemRunnerDeliveryCoordinator` 类注释明言：「deliberately does not launch a Harness … require the unresolved prompt/profile and process-identity integration decisions documented in SEM-INTEGRATION.md」（`8cdf296b`）。SEM-INTEGRATION §8.4：DPAPI 信封→profile 参数桥已被取代，不得扩展为 PromptBody 消费器；目标 = Runner 撰写的 Bootstrap Prompt（taskId 选择器 + 固定 MCP 检索指令 + 已批准非机密启动元数据），taskId 来源与映射须先由 SEM/Runner 协议定义。§5：Unattended/User-supervised 模式的线路映射未定，自动启动待 Owner 决定 |
| 3.7 | harness 经 /mcp 取 Task/交结果 | MCP 面已实现有证据；**执行链全链验证归 M2** | pm-mcp `server.rs` 挂 /mcp，工具族含 `pm_get_task_context`/`pm_claim_task`/`pm_submit_result`/`pm_submit_evidence`/`pm_report_progress`/`pm_run_context`/discovery/document 族（`71763a8e`/`7cbb6777`）；调用人上下文经 pm-api 鉴权层注入 `HumanActor`/`TeamCredentialActor`/`DeviceClaim`/`ClientChannel`（cpk_ lease 身份），不可见即 404 防 ID 探测（`b45a9103`）。IVP-AI-PM-MCP-001 为 Draft V0.1 登记（26 工具权限表按 ai-pm `ccd0fba8` 读定）；本候选不重定义其语义 |
| 3.8 | 执行事实回流 ai-pm | 读回面已实现；回调面未实现 | `sync_round` 轮询活跃 SEM Run → `get_execution` 快照 → `task_run` 状态推进（claimed 等映射 + `sem_released_externally` 失败归类）；取消/收尾经显式 `request_release`（先取 `binding_epoch` 再 bound/unbound 释放）（`3d320513`）。SEM 快照仅暴露 `infrastructure_state ∈ {accepted, release_requested}` + `binding_epoch/runner_id/observed_at/version`——投递/观察细事实（delivered/receipt_accepted/started/exited/uncertain）不过桥。SEM→AI-PM 回调端点 `POST /internal/cognivance/v1/sem-events`：ai-pm 仓库无任何实现（grep 零命中），SEM 侧仅 OpenAPI 草稿含该入口——两侧均未实现，维持 Draft |
| 3.9 | 引导/凭据链（安装面，与执行派发分离） | **凭据链通路已证有证据；G-3 后 verify 谓词闭账限定（V0.2）** | guidance 模板单源 + setup_ticket（一次性/15min/绑定/兑换即吊销）+ SEM `POST /internal/harness/v1/setup-tickets/redeem`（无会话头——票本身是 bearer，`226849b2`）→ cpk_ 自拉 → harness MCP 配置落盘；真机链路两证（DEV-TASK-135 收尾 `bce6f746` succeeded 审计六环；M2 轮 `762c95bc` 真实全链 redeem 200 + 配置落盘 + tools/list 26 精确一致 + tools/call 200——但**账面 failed**）。**G-3 限定（V0.2 补记，评审条件 B）**：guidance verify 谓词前缀匹配缺陷（`773fe63a` `UrlPrefixMatches(PlatformBaseUrl)` 实态）已实证假成功（M2 `24d705f6`：陈旧 `:18080/mcp` 条目前缀命中即终态 succeeded，未兑换未更新）与账面-事实背离（`762c95bc` 真链 failed）——修复轮 window `feat/g3-verify-predicate` @ `d0d3c9e`（`RegisteredMcpUrl` 序数全等 + 配置缺失中性化，385/385）已交付，**正式闭账待干净复铸**；闭账前「已证」限定为凭据链通路（签发→redeem→配置→MCP 往返），verify 账面不作为凭据有效性证据。双 URL 约定：`platform_base_url` = SEM 权威/redeem 基址（网关对 internal 路由 401 不可前置——M2 实测，redeem 走 SEM 直连 `:18080`，DATA-001 internal-http 口径）与 `mcp_url` = 写入 harness 配置的真实 MCP 面为**两个独立参数**；「redeem/MCP 同基」假设已被 M2 实测否证（原 135 遗留④以双参数约定收口）；线路落点 = INSTALL-001 §5.7 占位符词表扩展（须 INSTALL-001 增量提案，归 135/145 线）。其余遗留（铸造自检过宽、模板 v1–v4 并存 v4 为权威）——归 DEV-TASK-145 |
| 3.10 | Runner→Harness 启动协议（Runner ↔ Harness bootstrap） | 仅设计（休眠分支） | `IVP-RUNNER-HARNESS-BOOTSTRAP-001` Draft 0.1.0 只存于休眠分支（尾 `20c53ed1`），演进到 `bootstrap_reference`（非裸 taskId）+ 每 execution 委派授权票工作基线，待 provider-owner 批准；main 无此文件、目录无登记行。本候选将其作为设计输入引用，不擅自升格其状态 |

## 4. 契约设计总览

派发桥 = 三段主链 + 两个支撑面：

- **C1 触发段**：谁、何时发起一次派发（§5）。
- **C2 载荷段**：命令里放什么、不放什么（§6——红线所在）。
- **C4 回流段**：执行事实与业务事实如何各归其位（§7）。
- **C3 身份支撑面**：ai-pm↔SEM 服务间 + harness 业务身份（§8）。
- **凭据链联动面**：执行路径 harness 凭据与 135 安装面 setup_ticket 链的关系（§9，TBD 接口留 M2 回填）。

C5 幂等/重试/单槽兼容（§10）与 C6 版本/兼容/回滚（§11）为横切约束。

**总设计立场**：派发桥是 **IVP-SEM-PLATFORM-001 之上的编排面定稿候选**，不重定义 Runner 三协议（IDENTITY/DATA/INSTALL）任何已批准语义；DATA-001 的 delivery/observation 语义、INSTALL-001 的安装命令语义原样引用。桥的增量集中在：①载荷契约（bootstrap_reference 化）；②触发模型条款化；③状态回流面契约化（读回为主、回调留 Draft）；④执行路径凭据联动接口（TBD）。

## 5. C1 — 派发触发模型（候选 + 开放项，不抢 Owner 裁决）

### 5.1 候选：worker 直调为唯一派发通道（现状形态条款化）

**候选 P-1（推荐）**：ai-pm worker 派发循环（dispatch_round）是 AI-PM→SEM 的唯一触发通道。Goal-chat、人工操作、上游服务（PC/ProjC CUT）等一切来源都**先落 Task/Run 模型**，由 task `ready` + run `queued` + 门禁（依赖/Product/claimability）统一裁决是否 eligible；派发步只消费 DB 候选，不接收直连请求。

理由：
1. 已实现且有幂等/锁序/审计纪律（候选发现不加锁、提交前 `project → run → task` 统一锁序复核、`sem_request_id` 持久化复用）——把它条款化成本最低；
2. 单通道保证授权链完整：任何派发都能回溯到 Task 授权态（人类权威经任务模型生效，符合 AGENTS.md §3）；
3. 人工审批门可以**作为任务授权门**实现（task 状态机中未 ready 即不派发），不需要第二条派发通道——审批是业务状态，不是传输分支。

**候选 P-2（记录但不推荐）**：人工审批门独立通道（ops 台直发 SEM）。问题：绕过 task 模型将制造第二条授权路径，破坏「任务内容与授权以 ai-pm 为唯一权威」的边界，且与 SEM「不推断业务状态」的既有语义冲突（SEM 无法区分 ops 直发的执行与 worker 派发的执行谁更有权）。若未来确需，应作为 ai-pm 内 task 状态机的强制门而非新通道。

**候选 P-3（记录并否决）**：Goal-chat 流直派 SEM。否决理由同 P-2，且 Goal-chat 候选材料协议（IVP-AI-PM-CANDIDATE-INTAKE-001，Draft 状态、未激活/not implementation-ready——不钉易漂版本号，V0.2 按评审条件 E 由「Draft 0.2.2」改述）明确未启用。

### 5.2 触发时机与节奏（现状条款化 + 开放项）

- 现状：worker 常驻循环每 tick 跑 `dispatch_round`（批次上限 16，其余下轮兜底）；提交失败（传输/拒绝/幂等冲突）只告警，`sem_request_id` 已持久化，下一轮**同键重试**；门禁 deny 走退避回队（`requeue_with_backoff`）不判失败。
- 条款化：触发节奏是 ai-pm 内部实现自由度，不属于线路契约；契约层面只约束「同一逻辑执行请求的幂等身份跨重试稳定」。
- **开放项 O-C1-a（Owner 裁决）**：`dispatch_attempts` 无上限（现状仅退避），是否需要最大派发尝试次数/死信态——建议随 1.0 alpha 观察后再裁。
- **开放项 O-C1-b（Owner 裁决）**：Goal-chat 授权后自动进入派发候选，还是必须人工显式 ready——属任务模型授权门设计，本候选不预设。

### 5.3 监督模式与 Runner 准入（现状缺口，显式登记）

- ai-pm 已发送 `runner_requirements.supervision_mode`（wire 类型存在，`Unattended|Supervised` 闭集；sem 落库但 **D-1 分配与 delivery 下发均不消费**——`allocator.rs`/delivery INSERT 均无该字段）。
- SEM-INTEGRATION §5 明言：heartbeat 的 admission 布尔与 Unattended/User-supervised 模式之间**没有线路级映射**，自动准入映射 deferred 待 Owner 决定；在此之前 client 不得按自造映射自动启动 offer。
- **本候选立场**：桥契约 v1 **不定义** supervision_mode 的分配语义（它继续作为仅落库的声明性字段）；将其列为 T-1（§12），Owner 裁决后随增量提案定义。

## 6. C2 — 命令载荷最小集（红线章）

### 6.1 TB-007 红线（逐字执行边界，不改写）

1. Runner 只传递 `taskId`（本候选落地为 **bootstrap_reference**，见 6.3）以及启动/配置选定 Harness 所需的最少非机密元数据；不得注入/转发完整 Task、业务 Prompt、上下文、指令或结果载荷为主要执行输入。
2. 不得经 argv/stdin/环境变量/临时文件/DPAPI inbox/日志旁路传递 Task 正文替代 harness→MCP 检索。
3. 引导调用方式与 `taskId` 线路字段必须先写入协议（即本提案草案的任务）——在此之前的现状 prompt-as-content 形态属存量 legacy，须迁移，不是豁免依据。

### 6.2 现状 wire 形态（精确）

`ExecutionRequest`（sem `sdks/rust/crates/idevance-sem-protocol` 0.1.0，`deny_unknown_fields`）：

| 字段 | 类型 | 现状消费 |
|---|---|---|
| `execution_id` | UUID | ai-pm = task_run 主键；SEM 落 execution 主键 |
| `prompt.content_type/body` | string/string(≤4MiB 分配谓词) | 全程 opaque 转抄至 delivery→Runner DPAPI inbox；**现状 ai-pm 填业务 title+description** |
| `harness_profile` | string | 透传至 delivery→Runner 本地 profile 映射；**现状硬编码 "codex"** |
| `runner_requirements.capabilities[]/supervision_mode` | array/enum | 仅落库；分配与下发不消费 |
| 封套 `correlation_id` | UUID? | ai-pm = task_id；纯追踪 |

### 6.3 候选载荷：`bootstrap` 对象（additive）+ prompt 收窄

**候选 L-1（推荐）**：`ExecutionRequest` 新增**可选** `bootstrap` 对象（双方先发版；接收侧继续 `deny_unknown_fields`，旧 SEM 拒新字段属预期兼容行为，见 §11）：

```json
"bootstrap": {
  "bootstrap_reference": "<uuid，v1 = execution_id 同值>",
  "instruction_profile": "<固定引导指令模板标识，词表 SEM/Runner 侧定，v1 仅 \"opencode-cli-bootstrap-v1\">",
  "launch_metadata": { /* 允许清单字段，全部非机密、非业务；v1 建议 {} */ }
}
```

- `bootstrap_reference`：**不透明引用**。v1 直接取 `execution_id` 同值（ai-pm 侧 execution_id = task_run 主键，本就 AI-PM 铸造、SEM/Runner 视为不透明）——零新增映射状态；harness 经 /mcp 用自身凭据调用，ai-pm 鉴权层按凭据身份解析该引用到精确 `(project, task, run, attempt)` 可见性谓词（不可见即 404，既有 T-022 口径）。备选（每 execution 随机 token + ai-pm 映射表）列 T-2 待裁：其收益是引用不承载任何可推断结构，代价是新增平台映射状态。
- `instruction_profile`：Runner 侧固定引导指令模板的**标识**（模板正文归 Runner 仓库/适配器，不进 SEM 线路；与 INSTALL-001 §5.7「模板权威单源」同构但不同库——安装引导模板在 SEM，执行引导指令在 Runner。此划分列 T-3 待确认）。Runner 按该标识渲染固定指令 + `bootstrap_reference` 拼为 Bootstrap Prompt（argv 单项直传——引导执行器已证通道形态，`a127ab6d`），不夹带任何业务内容。
- `launch_metadata`：允许清单制（白名单字段、逐字段定义、deny_unknown_fields），v1 建议空对象起步，后续增量逐字段提案。**禁止**凭据类、业务类、自由文本类字段。
- `prompt` 语义收窄（规范条款）：自激活版起，**新派发不得将业务 Task 内容置于 prompt**；`prompt` 降级为 legacy 兼容字段（ai-pm 迁移期填固定非业务占位文本或空串——具体口径列 T-4 待裁），存量已在途派发由自然生命周期消化。SEM 对 prompt 保持 opaque、不做内容审查（无内容语义能力），合规锚 = ai-pm 生产方纪律 + 一致性测试断言（§配套提案 §J）。

**候选 L-2（记录）**：不新增字段、复用 `prompt` 重定义 `content_type` 为 `application/x-idevance-bootstrap-reference-v1`。否决（结论 V0.2 不变；理由按评审条件 F 改述）：①原 §7 语义收窄通道说明——PLATFORM-001 §7 为 "breaking **unless reviewed otherwise**"，经评审批准的语义收窄正是本提案草案自身所走的通道，故「语义重定义必然需主版本」的理由不成立；真正的否决依据是：②`prompt` 的 4MiB 分配谓词与「小引用」形态不匹配（分配侧对 legacy 大载荷的额度设计与引用语义相悖）；③复用 legacy 字段相比新增干净字段存在结构性劣势——新旧语义共存期无法按字段区分意图，一致性断言与审计面模糊。

**候选 L-3（记录）**：直接把 taskId 塞进现有 prompt body（裸 taskId 字符串）。否决理由：与 2026-12-15 重申规则 6「不得悄悄将 prompt body 重解释为 taskId」正面冲突。

### 6.4 harness_profile 与首目标 harness

- 现状硬编码 `"codex"` 与边界基线「首个目标 Harness 是 OpenCode」不符；profile 语义 owner = Runner（DATA-001 harness_profile 本地映射），**选哪个 profile 是业务决定 = ai-pm 所有**。
- 候选：ai-pm 按 task/Run 维度解析 profile（来源 = 任务类型→harness 映射配置；缺省值与配置面列 T-5 待裁）；1.0 alpha 首目标 `opencode`（Runner 本地映射须存在对应 profile）。window-runner 已证通道：opencode `run` / codex `exec` / trae `traecli exec`（`a127ab6d` ProvenChannels）；发现面 tool_id 词表含 `opencode-cli`/`opencode-desktop`（INSTALL-001 §5.9）。

### 6.5 载荷红线清单（规范，随提案草案成文）

| 禁止项 | 依据 |
|---|---|
| 业务 Task 标题/描述/正文/验收标准进 prompt 或任何 bootstrap 字段 | TB-007 规则 1/4 |
| `cpk_`/任何凭据值进派发命令 | TB-013 + INSTALL-001 §6 凭据边界 |
| Runner SEM 身份复用为 harness 业务身份 | 执行边界规则 7 + IDENTITY-001 §1 |
| `launch_metadata` 出现自由文本/命令字段 | INSTALL-001 白名单先例（R-133-3） |
| SEM/Runner 从载荷推断业务状态 | PLATFORM-001 §1（opaque 义务不变） |

## 7. C4 — 状态与回调

### 7.1 三种完成事实（不可混淆，边界基线原文钉住）

1. **Harness 进程退出** = Runner 观察的本地进程事实（DATA-001 observations，唯一进程事实源）。
2. **MCP 接受结果提交** = 执行交接中的权威提交事实（ai-pm /mcp 按 Delivery 契约决定接受/拒绝）。
3. **评审/人工验收** = ai-pm 业务生命周期。

桥契约只运输 1 与基础设施编排事实；2/3 永不过 SEM。不得由进程退出推断 MCP 提交成功，反之亦然。

### 7.2 读回面（已实现 → 条款化 + 增量提案）

- 现状：ai-pm `sync_round` 轮询 `GET /internal/sem/v1/executions/{id}`（ETag 条件读）→ 映射 `task_run`：绑定出现（`binding_epoch` 非空）→ claimed；`release_requested` → 终局归类（含 `sem_released_externally` 失败位）。快照语义 = SEM §2 权威表「基础设施观察」。
- **候选 S-1（推荐，additive）**：快照响应新增**可选** `last_observation` 摘要对象 `{observation_type: started|exited|uncertain, observed_at, exit?: {...}}`（仅最近一条、不回放历史；`uncertain` 原样透传、绝不转译为退出）。收益：ai-pm 能区分「运行中/已退出/不确定」，支撑超时与对账策略，而不引入回调面。列 T-6 待裁（含字段表定稿）。
- **候选 S-2（否决为 v1 范围）**：激活 SEM→AI-PM 回调端点 `/internal/cognivance/v1/sem-events`。理由：两侧均未实现、事件族仅草稿（PLATFORM-001 §4 明言「出现于草案≠实现证据」）、bilateral 回调语义未对齐（§8 既列未决）。维持 Draft；激活须独立评审 + 双端实现任务授权。v1 的失败/超时发现路径 = ai-pm 轮询超时判定 + `uncertain` 摘要（S-1 后）。

### 7.3 失败/超时/取消语义（现状条款化 + 开放项）

| 情形 | SEM 侧现状 | ai-pm 侧现状 | 契约化候选 |
|---|---|---|---|
| 提交失败（网络/5xx） | 结果未知（OutcomeUnknown 语义） | 同键下轮重试 | 条款化：重试必须复用 `request_id`+同规范载荷（已实现，成文） |
| 分配无候选 | `NO_ELIGIBLE_COMPUTER` 调度重试（backoff/attempts/24h → dead） | 无感知（快照仍 accepted） | S-1 后 ai-pm 可见长期 accepted 未绑定 → 业务超时策略接管；`dead` 是否上报列 T-7 |
| Runner 领取后进程异常 | `uncertain` 隔离槽位，运维对账，SEM 不自动改派（fail-closed） | 现状不可见 | S-1 透传 uncertain；对账运维规程（DATA-001 DD-4 明确 V1 排除）仍开放，非本桥范围 |
| 业务取消 | 显式 release（bound 须精确 epoch / unbound 无绑定时 fenced）+ outbox 取消 + queued 投递 retracted | 先取 epoch 再 release；`run_executor.rs` 亦接 release 面 | 条款化（已实现）；grace 默认 30s（adapter 常量）是否协议常量化列 T-8 |
| 平台超时（业务） | 无 | ai-pm 业务策略（现状未见显式超时字段接线） | 开放项 O-C4-a：task_run 级执行超时策略设计归 ai-pm 任务模型任务，本候选只约束「超时处置必须经显式 release 或业务终态，不得等 SEM 推断」 |

## 8. C3 — 身份/鉴权链

### 8.1 ai-pm ↔ SEM 服务间（现状 D-04 签名；TB-002 关系开放）

- 现状（已实现有证据）：D-04 RFC 9421 HTTP Message Signatures（Ed25519）+ RFC 9530 Content-Digest + 重放控制；密钥经 env 成对配置（`SEM_PLATFORM_SIGNING_KEY_B64` + `SEM_PEER_KEY_B64`/`SEM_PEER_KEY_ID`）；SDK 明令 TLS 验证不可关、无自动重试、验证前不暴露响应体（`43aadf2f`）。ai-pm worker 现用 `with_internal_http_keys` 显式声明内网明文 HTTP（生产跨网段应换 `with_https_keys`——代码注释口径）。
- **开放项 T-9（Owner 裁决，登记不改判）**：TB-002（平台 Service JWT：Bootstrap Token→Service JWT、aud 精确校验、grant 控制面）是平台级服务间认证强制基线；D-04 是 SEM 通道既有签名面且已双端实现。两者关系未裁决：候选① D-04 作为该通道的具体签名 profile 保留、TB-002 的 grant/aud 语义在通道外的凭据发放层适用；候选② 迁移 TB-002。**本候选不预设**，提案草案仅如实登记关系待裁。裁决前 PLATFORM-001 §5 维持 D-04 表述不变。

### 8.2 harness 业务身份与 cpk_ 衔接（登记章，验证归 M2）

- 既有权威链：`cpk_` = 平台 API 密钥（ai-pm pm-api 鉴权层解析为 `DeviceClaim`+`ClientChannel`，`ddb83486`）；TB-013 红线 = cpk_ 只落 Harness MCP 配置；IDENTITY-001 §1 = SEM Runner 凭据不得复用为 cpk_/委派 harness 凭据。
- 安装面凭据链通路已证（135 真机 + M2 复证；G-3 闭账限定见 §3.9）：guidance 命令携 `setup_ticket`（票级 redaction）→ harness 在 SEM `/internal/harness/v1/setup-tickets/redeem` 一次性兑换 → cpk_ 自拉 → MCP 配置落盘。
- **双 URL 约定（V0.2 条款化，评审条件 A——原「同基」表述作废）**：`platform_base_url`（=SEM 权威/redeem 基址）与 `mcp_url`（=写入 harness 配置的真实 MCP 面，M2 实例 `http://10.1.1.20:8092/gw/mcp`）是**两个独立参数**，不得假设同基——网关对 internal 路由返回 401（无路由），redeem 只能 SEM 直连（`:18080`，DATA-001 internal-http 口径），而 harness 配置指向的 MCP 面在平台/网关侧。桥侧规范条款：**执行链任何设计不得假设 redeem 基址与 MCP 面同基**。线路落点：INSTALL-001 §5.7 guidance 载荷占位符词表封闭（仅 `{{platform_base_url}}/{{setup_ticket}}/{{server_name}}`）且无 `mcp_url` 字段——双 URL 约定的完整线路化须 INSTALL-001 增量提案（词表扩展须协议修订），归 135/145 修复线；裁决范围扩入 T-10（见 §12）。
- **执行路径联动（本候选契约章节，接口 TBD）**：执行派发激活时，目标 harness 必须已持有效 MCP 凭据（或随派发取得）。候选机制 = **复用 setup_ticket 模式**（票签发时机：受理时/绑定 claim 时；票绑定维度：`(runner, execution)` 还是 `(runner, harness_profile)`；票的发放通道：执行派发载荷附带（违反 6.5 红线？不——票不是业务内容也不是 cpk_ 本体，但 INSTALL-001 guidance 的票走安装命令通道，执行路径票通道未定义）——全部列 **T-10**，接口形状待 M2 验证结论与 Owner 裁决后随增量提案定稿。本候选仅锁定两条不变量：
  1. 执行派发命令**永不**携带 cpk_ 值或可兑换 cpk_ 的长期凭据；
  2. harness 对 /mcp 的每次调用由 ai-pm 独立认证授权（taskId/引用是选择器不是授权——边界规则 7）。

## 9. 凭据链联动章节（M2 结论已回填，V0.2）

M2 凭据链对齐线结论已于 2026-12-25 落 main（`15e83ff5`，135 档 M2 执行轮登记行；控制会话已机械核实配置形状 + SEM DB 终态），并经 DEV-REVIEW-151 条件 C 判定须回填本章。逐行回填如下：

| 接口点 | 本候选依赖 | M2 回填结论（2026-12-25） |
|---|---|---|
| /mcp 调用主体可见性谓词 | `bootstrap_reference` 解析依赖「凭据身份→project/task 可见性」既有口径（T-022 不可见即 404） | **/mcp 双凭据面实态（ai-pm `84aaefca` 亲核）**：接受 `cpk_` 设备键（4 项验证链；权限真源 `devenv.device.granted_permissions`）或 lmms 平台 JWT。26 工具往返真证：`762c95bc` tools/list 26 与 A5 基线精确一致 + tools/call 200（线协议/opencode 自报/代码注册三视角一致）→ `bootstrap_reference` 经凭据身份解析的可行性获实证支撑；§13.1 薄弱点风险下降不消除——逐工具权限语义核对仍归 IVP-AI-PM-MCP-001/M2 线 |
| cpk_ 签发/租约/吊销链 | 执行时长 > 票/租约 TTL 时的续期语义 | **纯 REST 程序化可达**：`POST /v1/pm/devices` → `/credential`（签发明文仅一次；前置 = 活跃人类 JWT + 设备归属；默认权限含 `PM_MCP_READ`）；真机实例：设备 `f74c718a` 签发（68 字符，指纹 `b3ff6be9`）。「真实凭据自动签发链」缺口消除；**回填后 TBD 收窄为**：cpk_ 租约 TTL vs 执行时长的续期/时长语义仍待 T-10/增量定稿 |
| 执行路径凭据获取机制 | T-10 接口（§8.2） | **剩余人工依赖 = 一条真实人类 JWT；自动化 = 服务主体**——服务主体凭据形态（无设备服务身份 vs 设备凭据路径）是 **T-10 新子问题**（M2 登记原文指向 DEV-TASK-151 T-10 细化），见 §12 |
| 双 URL 约定（V0.2 增行，条件 A） | 执行链不得假设 redeem 基址与 MCP 面同基（§8.2） | 网关对 internal 路由 401（无路由）→ redeem 只能 SEM 直连 `:18080`（DATA-001 internal-http 口径）；`platform_base_url` 与 `mcp_url` 两参数独立确立；线路落点归 INSTALL-001 §5.7 词表扩展增量（135/145 线） |
| G-3 接口不变量（V0.2 增行，条件 B） | 执行路径凭据「已就绪」的判定依据 | **guidance verify 账面不作凭据有效性证据锚**：G-3（MAJOR，`773fe63a` 前缀谓词）已实证假成功/账面背离；修复 `d0d3c9e` 已交付、闭账待干净复铸。执行链（T-10 机制）不得以 guidance verify 账面作为 harness 凭据有效性的证据——harness 自身经 /mcp 的独立认证（§8.2 不变量 2）是唯一有效性证明 |

在 M2 结论与 T-10 裁决前，**执行路径的凭据面不构成实现授权依据**（评审条件 C 明令保留）。

## 10. C5 — 幂等/重试/单槽约束与 INSTALL-001 兼容

| 约束 | 状态 | 契约化候选 |
|---|---|---|
| 提交幂等：同 `request_id`+同规范 payload = 重放受理；异 payload = 409 冲突 | 已实现有证据（inbox payload_hash，`5c1aeb3d`） | 维持 PLATFORM-001 §3 语义不动 |
| ai-pm 幂等键生命周期：`sem_request_id` 首提持久化、跨重试复用 | 已实现有证据（`3d320513`） | 成文为 ai-pm 生产方义务（提案 §新增） |
| SEM 单槽：同 Computer 至多一条非终态 delivery（C3，claim 线性化） | 已实现有证据（`fbbaa52a` ON CONFLICT 部分唯一） | 维持 DATA-001 语义不动；桥不新增单槽维度 |
| Runner 端去重：同 `delivery_id` 不得二次启动 harness | DATA-001 Approved 规范 | 引用不动；实现期由执行启动器满足（现缺口段见 §3.6） |
| 安装通道与执行派发关系 | INSTALL-001 §8：V1 不强制互斥（建议非门禁）；draining 只约束执行面，安装投递不受限 | 桥兼容条款：执行派发不得以安装命令状态为门禁；两者单槽互不相干（执行槽 = delivery 槽；安装槽 = install 命令槽）。OD-5（互斥定案）维持开放 |
| 引导命令单槽（跨 kind） | INSTALL-001 §5.7 单槽共用 | 不受桥影响；引导与执行可并存（不同槽） |
| `uncertain` 隔离 | DATA-001：冻结新派发、不自动改派、运维对账 | 桥条款：uncertain 不转译为业务失败/成功（S-1 透传原样） |

## 11. C6 — 版本/兼容/回滚

- **版本推进候选**：PLATFORM-001 Draft 0.2 → **Draft 0.3**（本提案草案），经 bilateral 评审 + Owner 批准后方可 Approved。§7 既有原则不动：字段含义/权威/必需性变化 = breaking 须新主版本或单独批准迁移。
- **兼容矩阵**：
  - `bootstrap` 新增可选对象：minor-additive（发送侧先填、接收侧旧版拒之 → **发布次序 = SEM 接受面先行支持，ai-pm 生产方后启用**——与 INSTALL-001 0.2.1 发布次序先例同构）。
  - `prompt` 语义收窄：不改变 wire 形状（仍是 string），语义变化经本提案评审批准后生效；SEM 无内容审查能力，不构成兼容性风险。
  - `last_observation`（S-1 若裁）：响应侧 additive 可选，ai-pm 读取面先行容忍缺失。
- **回滚**：ai-pm 侧回滚 = env gate（`SEM_*` 缺失即派发步跳过，fail-closed，**已实现有证据**，`fc679dd8`）；SEM 侧回滚 = 平台通道 gate 关闭（fail-closed）——**仅设计/部署面操作**（sem 现树 `execution_api.rs` 无开关面实现，V0.2 按评审条件 G 与 ai-pm env gate 区分状态标注；落地形态 = 部署配置域操作，实现须经独立授权）；载荷回滚 = ai-pm 停填 `bootstrap`（旧 SEM 与新 SEM 均接受无 `bootstrap` 的提交）。
- **legacy 迁移窗口**：prompt-as-content → bootstrap_reference 的切换是 ai-pm 生产方变更（单侧），SEM/Runner 无需同步发版即可消化（opaque）；Runner 侧执行启动器在消费 `bootstrap` 前不得依赖 prompt 内容（本就是规范）。

## 12. TBD 清单与 Owner 裁决点（未决不臆造，逐条登记）

| ID | 事项 | 类别 | 裁决方 | 阻塞 |
|---|---|---|---|---|
| T-1 | `supervision_mode` 的分配/准入语义（现状仅落库；heartbeat admission 布尔与 Unattended/Supervised 无线路映射——SEM-INTEGRATION §5 deferred） | 契约增量 | Owner + SEM provider | 是（执行自动启动门的一部分） |
| T-2 | `bootstrap_reference` v1 = execution_id 同值 vs 每 execution 随机 token + 映射表 | 载荷设计 | Owner | 否（v1 同值可先行，换制须 additive） |
| T-3 | 执行引导指令模板权威单源落点（Runner 仓库 vs SEM 模板库扩展）与 `instruction_profile` 词表 | 载荷设计 | Owner + Runner owner | 否（v1 可仅 opencode-cli-bootstrap-v1 单值） |
| T-4 | prompt legacy 迁移口径（空串 vs 固定占位文本 vs 保留 title-only） | 迁移设计 | Owner | 否 |
| T-5 | harness_profile 选型配置面（任务类型→harness 映射；缺省值；1.0 alpha 首目标 opencode 落地） | 业务配置 | Owner | 是（派发切换前置） |
| T-6 | 快照 `last_observation` 摘要对象（S-1）字段表 | 契约增量 | SEM provider + Owner | 否 |
| T-7 | allocator `dead`（attempts/age 耗尽）是否可见于平台快照 | 契约增量 | SEM provider | 否 |
| T-8 | release grace 默认 30s 是否协议常量化 | 契约细节 | SEM provider | 否 |
| T-9 | TB-002（Service JWT）与 D-04（RFC 9421 签名）在 ai-pm↔SEM 通道的关系（候选① D-04 作通道签名 profile 保留、TB-002 管凭据发放层 / 候选② 迁移 TB-002 / **候选③ 叠加（V0.2 增，评审 §6 建议）**：D-04 继续作通道完整性签名 profile，TB-002 Service JWT 作为请求级身份断言叠加于其上——触发条件 = 通道出现多生产者需通道内身份区分；1.0 alpha 单生产者（仅 ai-pm worker）无此需求，现在不必裁决） | 身份架构 | Owner | 否（D-04 现状维持） |
| T-10 | 执行路径 harness 凭据获取机制（setup_ticket 复用：签发时机/绑定维度/发放通道）。**V0.2 范围扩充（条件 A/B/C）**：①双 URL 参数约定的桥侧「不得假设同基」条款 + 其线路落点（INSTALL-001 §5.7 占位符词表扩展/`mcp_url` 字段，须 INSTALL-001 增量提案，归 135/145 线）；②接口不变量「guidance verify 账面不作凭据有效性证据锚——harness 经 /mcp 独立认证是唯一有效性证明」，且 **G-3 闭账（干净复铸 succeeded）为 T-10 裁决的前置事实状态**；③新子问题：自动化路径的服务主体凭据形态（无设备服务身份 vs 设备凭据路径；M2 结论：剩余人工依赖 = 一条真实人类 JWT）；④cpk_ 租约 TTL vs 执行时长的续期/时长语义。M2 结论已回填（§9），接口形状仍待本裁决后随增量提案定稿 | 凭据链 | Owner + 平台 | 是（执行链生产激活前置） |
| T-11 | 回调面 `/internal/cognivance/v1/sem-events` 激活（S-2）：bilateral 对齐评审 + 双端实现任务 | 回流架构 | Owner + 双方 | 否（v1 读回面够用） |
| O-C1-a/b、O-C4-a | 派发尝试上限 / Goal-chat 授权门 / 业务超时策略 | ai-pm 内部 | Owner | 否 |

**明确不在本候选范围**：Runner→Harness 启动协议本体（`IVP-RUNNER-HARNESS-BOOTSTRAP-001` 休眠分支草案的复活/收编走其自身评审线——但其 `bootstrap_reference` 方向已被本候选载荷设计采纳）；MCP 26 工具语义（IVP-AI-PM-MCP-001，M2 线）；安装命令通道（INSTALL-001）；多执行并行准入（DATA-001 §15 Draft 修订）。

## 13. 最薄弱点（作者自陈，供评审定向）

1. **载荷候选 L-1 的 `bootstrap_reference = execution_id 同值`** 依赖「ai-pm 鉴权层按凭据身份解析引用」的可见性谓词足够严——M2 回填后风险**下降不消除**（26 工具往返真证支撑可行性；逐工具权限语义核对仍归 IVP-AI-PM-MCP-001/M2 线）：若后续发现 /mcp 侧引用解析存在越权面，v1 同值方案须让位 T-2 随机 token。
2. **prompt 语义收窄无 SEM 侧强制点**（opaque 义务 vs 内容红线）：合规只剩生产方纪律 + 测试断言。若评审认为需要线路级强制，须重新设计（例如 SEM 对 prompt 内容做格式断言——但这与 opaque 原则冲突，本候选不做此提议）。
3. **T-10 未决使「harness 拿什么凭据干执行活」在执行路径上无定稿**：安装路径凭据链通路已证（G-3 闭账限定见 §3.9），执行路径凭据获取经 M2 回填后方向更明确（§9），但服务主体凭据形态等子问题仍未裁决。本候选诚实标注此为执行链生产激活的硬前置，且裁决另有前置事实状态（G-3 闭账）。
4. **监督模式 T-1 未决**：自动启动 opencode 的准入映射（无人值守 vs 用户监督）悬置——桥契约能定载荷，定不了「何时允许启动」。
5. **ai-pm 现网 dispatch 已在发送业务 prompt**（§3.2）：在提案批准 + 迁移前，这一与目标边界冲突的存量形态持续存在。本候选只能指出并给出迁移窗口，无法单方消除。

## 14. 建议独立评审关注点

1. L-1 载荷形态 vs L-2/L-3 否决理由是否成立；`bootstrap_reference=execution_id` 的授权面（结合 M2 结论）。
2. C1 触发模型候选 P-1 条款化是否遗漏现有第二触发路径（全仓 grep 无其他 `submit_execution` 调用方——评审可复核）。
3. 状态回流 S-1/S-2 取舍：读回面轮询节奏对 1.0 alpha 的时效性是否够用。
4. T-9 的两个候选是否存在第三选项（评审补充）。
5. 本候选与休眠分支 bootstrap 草案的方向一致性（采纳了什么、没采纳什么、为什么——§12 范围声明）。

## 15. 与目标问答的直答（验收自检）

> **ai-pm 里的一个 Task，如何变成 SEM 里的一次 harness 派发？**
> task ready → delivery.task_run queued → ai-pm worker（唯一触发通道，C1）经 D-04 签名的 POST /internal/sem/v1/executions 提交（幂等键持久化复用）→ SEM Inbox 单事务受理 → D-1 outbox 分配（C3 单槽）→ claim 时绑定 → delivery 下发 Runner（C2 载荷：bootstrap_reference + harness_profile + 非业务 launch_metadata；无任务内容、无凭据）。

> **Runner 启动 opencode 后，opencode 如何凭 taskId 干活并把结果交回 ai-pm？**
> Runner 按既有 DATA-001 循环领取 delivery（durable inbox→receipt→observation），按 `instruction_profile` 渲染固定 Bootstrap Prompt（含 bootstrap_reference，argv 单项直传 opencode `run`——通道已证），每个 execution 新建 harness 会话；opencode 以自身 cpk_ 身份调 ai-pm /mcp，凭 bootstrap_reference 自取 Task/授权上下文（不可见即 404），经 MCP 提交进度/结果（MCP 接受 = 权威提交事实）；Runner 只监督进程并向 SEM 回报事实；ai-pm 经轮询快照（C4）对账编排态、经显式 release 取消，业务终态只由 MCP 接受与人工评审在 ai-pm 侧落定。执行路径凭据获取链（T-10）与自动启动准入（T-1）为已登记硬前置，未决不实施。
