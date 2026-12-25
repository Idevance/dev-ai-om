# result/DEV-TASK-135 — 无人值守 MCP 初始安装实现（sem + 双 Runner）归档索引

- 任务契约：[docs/开发/任务/DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md](../../docs/开发/任务/DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md)
- 状态：**实现完成，待独立评审 + Owner 验收**（生产启用另授权，协议 §13 ⑥）
- 归档日期：2026-12-24

## 三仓交付（分支 `feat/install-channel`）

| 仓 | 提交 | 测试 | 状态 |
|---|---|---|---|
| `Idevance/sem` | `46251c8`（0.1.0 四端点）→ `66fbd60`（0.2.0 五端点/模板库/ticket）→ `a5f8394`（TBD-S1 0.2.0 协议交付）→ `ffdf43d` + `63142c9`（O-3/O-8/O-9 定案登记+断链修复） | **268 passed / 0 failed**（`cargo test --workspace`，DATABASE_URL=postgres://postgres:postgres@127.0.0.1:16434/postgres）；clippy 0 warning；`cargo fmt --check` 通过 | PR [#44](https://github.com/Idevance/sem/pull/44) — CI 全绿（rust×2 + validate-contracts） |
| `Idevance/window-runner` | `5e1d6b8`（0.1.0 执行器+18 tests）→ `4808720`（0.2.0 discovery/guidance/wire020，+19 tests） | **228 passed / 0 failed**（`dotnet test`） | [feat/install-channel](https://github.com/Idevance/window-runner/tree/feat/install-channel) 已推；PR 需 Owner 用 `https://github.com/Idevance/window-runner/pull/new/feat/install-channel` 新建（PAT 权限不足，CI workflow 仅 PR 触发）。⚠️ 与 DEV-TASK-134 平行 worktree（e252aaf）错峰：仅在本分支工作 |
| `Idevance/linux-runner` | `7f7f6bf`（0.1.0 基线）→ `12b7a74`（0.2.0 wire020/discovery/guidance）→ `f5a1f6f`（fmt）→ `12c8d00`（clippy clean） | **155 passed / 0 failed**（`cargo test --lib`，rust:1 容器）；48 sem_install tests；clippy -D warnings 0；fmt 通过 | [feat/install-channel](https://github.com/Idevance/linux-runner/tree/feat/install-channel) 已推；CI 绿（run 51552778186）；PR 需 Owner 用 `https://github.com/Idevance/linux-runner/pull/new/feat/install-channel` 新建 |

## 九域覆盖对照（任务契约 §2.2）

| 域 | 交付 | 落点 |
|---|---|---|
| 1 SEM 五端点+状态机+审计+密文+模板库+ticket | ✅ 五端点（poll/receipts/progress/results/discovery）+ `harness_setup_routes`（/internal/harness/v1/setup-tickets/redeem）；三 kind 单槽（跨 kind）；guidance 铸造审计链五字段；AES-256-GCM CredentialVault（O-3）；stale 6h；模板库单源/版本化/sha256/占位符封闭自检；setup_ticket 一次性/15min TTL/绑定/吊销 | `migrations/0013_*.sql`；`sem-protocol/runner_install.rs`；`sem-infrastructure/identity/install_api.rs` |
| 2/3 双 Runner 安装事务执行器 | ✅ 0.1.0 已基线（window `5e1d6b8` / linux `7f7f6bf`）；根护栏/白名单/journal/restart-resume/credential_unavailable | `linux src/sem_install/{wire,journal,executor,client}.rs`；`window SemRunner/SemInstall*.cs` |
| 4 协议交付 TBD-S1 | ✅ OpenAPI（五端点+redeem 承载呈报+三 kind union+phase/reason 注册表+错误码）+ JSON Schema（oneOf 6/defs 5 新）+ fixtures（25 positive/13 negative 含 0.2.0） | sem `docs/protocol/openapi|json-schema/runner-install-channel-v1.*`；dev-ai-om `protocol/fixtures/runner-install-samples.json` |
| 5 ops 0.4.0 提案草案 | ✅ Proposed 未批准：发起/撤回/读面 + `sem-ops-install` scope + §4A 盘点区块/命令历史/引导入口 TBD-OPS-0.4.0-4 | dev-ai-om `protocol/IVP-SEM-OPS-001-0.4.0-增量提案-草案-2026-12-24.md` |
| 6 定案回填 | ✅ O-3/O-8/O-9 登记 + 残留处置 | sem `docs/architecture/runner-install-channel-v1-implementation-decisions.md` |
| 7 harness_discovery | ✅ 七工具闭集三级探测双平台 + 文件级谓词（opencode/z-code/codex/trae/workbuddy/dsh）+ discovery 上报（自主+命令触发；`mcp_registered` null 透传；首报落 succeeded 映射） | sem `discovery_endpoint`；window `SemHarnessDiscovery.cs`；linux `discovery.rs` |
| 8 harness_guidance | ✅ 模板 sha256 强制校验→headless 注入（opencode run/codex exec argv 直传无 shell）→guide 相位→verify 谓词唯一终态；probe 拒 no_guidance_channel/harness_not_detected；journal 只存 ticket 指纹 | window `SemGuidanceExecutor.cs`；linux `guidance.rs`；sem `mint_guidance_command`/`redeem_setup_ticket` |
| 9 TBD-C1 扩展用例+redaction 扫描门 | ✅ guidance 全链/discovery 双路径映射/setup_ticket 一次性+脱敏/template 自检/单槽跨 kind（sem 8 新测试）；Runner 双端 journal ticket 指纹扫描断言；TB-013 三处扫描全绿 | sem `tests/runner_install_channel.rs`；window `SemGuidanceDiscoveryTests.cs`；linux `guidance.rs` tests |

## O-3 / O-8 / O-9 定案与残留处置

| 项 | 定案 | 残留/负责方 |
|---|---|---|
| O-3 | **AES-256-GCM** + `SEM_INSTALL_CREDENTIAL_KEY`（fail-closed）；`credential_blob`/`ticket_blob` 只存密文；`key_id` 预留轮换；两条路径（install offer OC-5 偏差 / guidance ticket 自拉取 D138-4）共用保险库 | 密钥轮换细则 + 平台 IAM `cpk_` 生成权威（O-3 原呈报项，Owner/IAM，不阻塞实现） |
| O-8 | **第二命令拒绝不排队**：同 Runner 非终态命令 → 409 `INSTALL_SLOT_OCCUPIED`；跨 kind 单槽；重试 = 新命令 + `retries_command_id` | 无（已实现钉死） |
| O-9 | **沿用既有独立门**：internal-http 明文（DATA-001 §2）；无新增 TLS 面/依赖；linux 客户端拒 https origin；window 客户端不构造传输层 | 生产前按既有 TLS 门执行（Owner 既有门；协议 §13 ⑥ 另授权） |

## 归档清单

- [x] 三仓实现 + 测试 + 分支推送（sem PR #44 CI 绿；window/linux 分支已推、PR 待 Owner 建）
- [x] TBD-S1（OpenAPI/JSON Schema/fixtures）0.2.0
- [x] OPS-001 0.4.0 提案草案（Proposed，未实现 ops 端点——红线遵守）
- [x] O-3/O-8/O-9 实现级定案登记
- [ ] 独立评审（待派发）
- [ ] Owner 验收（Completed 前置；生产启用另授权）

## 独立评审

- [DEV-REVIEW-142 实现独立评审（2026-12-24）](DEV-REVIEW-142-实现独立评审-2026-12-24.md) —— **ACCEPT WITH CHANGES**（0 BLOCKER / 2 MAJOR F-1 download 失败路径 reason 配对违规+linux panic·window 发送不能 / F-2 trae 通道标签 vs 注入器不一致；5 MINOR）。全新会话独立代理；TB-013 三仓扫描亲验成立；sem 268/0 本地亲跑、linux 155/0 rust:1 容器亲跑、window 227+1 既有域 flaky（安装域 40/40）；PR #44 CI 绿核证；OPS-001 0.4.0 零实现红线亲证；DATA-001/IDENTITY 冻结零触碰。前置：MAJOR 修复轮 + 定向复核、双平台真机无人值守安装实测、window/linux PR 建立（Owner）。
- [DEV-REVIEW-142 定向复核（2026-12-24，修复轮 r1）](DEV-REVIEW-142-定向复核-2026-12-24.md) —— **定向复核通过**（原评审者同会话）：F-1/F-3/F-4/F-5/F-6/F-7 CLOSED（download_failed 三端 provisional 注册四处成文、双端 durable 投递原语、panic/异常消除、trae 单一事实源、8.3 归一、占位符三端对称）；**F-2 PARTIAL**（功能/单一源/派生成立；window trae dispatch 用例缺位 + 提交信息两处声明失实须补正/更正——非阻塞入账项）。sem 269/0、window 234/234、linux lib 165/0+sem_install 58/58 亲跑；TB-013 journal 扫描 9 项亲验全绿；协议记录/134 线/ops 红线零触碰亲核。残余：双平台真机实测=验收门；`download_failed` 协议增量待 Owner 批准。
- [DEV-REVIEW-142 残余复核（2026-12-24，定向复核续轮）](DEV-REVIEW-142-残余复核-2026-12-24.md) —— **F-2 → CLOSED、F-4 注记消解**（原评审者同会话；window @`8319fbe` 补三用例：trae dispatch seam / quoting-hostile 敌对字符正文 / trae 标签派生，3/3 显式绿；全量 237/237 + 安装/引导域 49/49 亲跑）。残留 **P-R1 命名勘误**（§2 F-2 行首名 `Guidance_executor_trae_proven_channel_dispatches_traecli_exec` 仍无对应方法、§4-4「全部测试名均真实存在」差一名——非阻塞记账）；O-1 既有 flaky 观察（Core.Tests JournalFailure 用例竞态，双基点同码可复现，134 域，非本任务域）。0.2.1 提案草案（blob `199af1fe`）H.2/H.3/H.4 对照三端实态**无不符**。DEV-REVIEW-142 全部 MAJOR/MINOR 闭合；达 Owner 验收质量仍以双平台真机实测为门。
- [DEV-REVIEW-142 接线修复轮复核（2026-12-24，G-1/G-2）](DEV-REVIEW-142-接线修复轮复核-2026-12-24.md) —— **不通过（单点）**（原评审者同会话）：G-1（双端编排器接线，域 7/8 恢复）与 G-2（持久化/自动恢复/三层裁决/重配置入口）全 CLOSED，协议 0.2.1 逐条符合（§5.8 报告即终态正确绕开 F-3 接受面）、TB-013 亲验、linux 对等性成立、enroll 首检缺位准予登记、9 项偏差全 CLOSED/登记、门禁亲跑一致（window 288+93=381 ×2、linux 284/0+fmt+clippy）。**W-1 MAJOR 单点 OPEN**：window 终态重试缺 `COMMAND_ALREADY_TERMINAL` 对账分支（注释与实现不符，linux 孪生已有正确分支）——ack 丢失后永久 per-tick 409 环 + journal 永不清账；修复方向=镜像 linux reconcile（单点）+ 门禁复跑。可上真机重测=是；可合并=待 W-1。W-2 progress id 重试不复用（MINOR）、W-3 未映射 profile 的 stale 语义（登记）随记。
- [DEV-REVIEW-142 接线修复轮复核 §12 W-1 定向复核（2026-12-24，同会话续轮）](DEV-REVIEW-142-接线修复轮复核-2026-12-24.md) —— **W-1 → CLOSED，接线修复轮总判定更新为「通过」**：window @`48ffe70`（`d981afa` fix + `48ffe70` regression test，仅 2 文件 +57/−3）——catch 双码 → Delete → DeliverAsync 成功路径幂等清账，与 linux 孪生逐项等价；注释与实现一致；回归用例含收敛断言（重试源耗尽 + 恰一次发送）且**敏感性经复核者独立实证**（仓外临时 clone 回退修复行 → 用例 FAIL）；门禁亲跑 1/1 + 11/11 + 全量 382/382；TB-013 不回归；边界零越界（linux/134/协议零触碰）。注：两笔修复提交当前在本地 worktree 分支（origin tip 仍 `201142b`），推送/合并=控制会话动作。可合并 + 可上真机重测（重测清单含 WPF UI 组装项）。
- [DEV-REVIEW-142 接线修复轮复核 §13 G-2b 定向复核（2026-12-25，同会话续轮）](DEV-REVIEW-142-接线修复轮复核-2026-12-24.md) —— **G-2b → CLOSED**：window `951d01aa`（未 push，父=现 main `0e2dcaf3`；仅 `MainWindow.xaml.cs` +10/−6）——恢复调用移至构造尾部，根因精确（`SemResidentLoop.cs:146` resourceMonitor 空值守卫为唯一晚初始化依赖）；**依赖完备性经独立逐项审计**（恢复路径全部消费面在现调用点前就绪，无残余晚初始化项）；fire-and-forget/G-2 门控/异常可见性零改动；显式移位 vs BeginInvoke 取舍成立；门禁亲跑 build 0 警告 0 错误 + 382/382；边界零越界（TB-013/linux/134/协议）。真机重测追加：冷启动自动恢复 3/3 场景复验。推送/合并=控制会话动作。
- [guidance-template-idevance-opencode-v4-authoritative.txt（2026-12-25）](guidance-template-idevance-opencode-v4-authoritative.txt) —— **权威引导模板内容固化（Owner 裁决：v4 取代 v1 为权威内容）**。来源 = 10.1.1.20 SEM DB `sem.runner_guidance_template`（template_id `idevance-opencode-guidance` / version v4）body 列原字节导出（psql -tA，去除 psql 追加的尾换行后与注册 sha256 逐字节一致：`f8468887d6f15e57…` 前缀）；该内容即真机全链 mint `bce6f746` succeeded 所验证的模板（铸造产物 sha256 `a0dda7f6…`、审计六环完整）。库内 v1–v3 行为废弃内容（v1 兑换端点三重失配、v2 铸造自检误拒、v3 响应形状描述错），行保留待 [DEV-TASK-145](../../docs/开发/任务/DEV-TASK-145-SEM-admin-CLI增量与铸造自检收窄.md) CLI 增量处置；铸造时模板 version 为显式参数，v4 为唯一合法铸造版本。Actor：控制会话（Owner 裁决执行）；记录：控制会话。
- [DEV-REVIEW-142 接线修复轮复核 §14 G-3 定向复核（2026-12-25，同会话续轮）](DEV-REVIEW-142-接线修复轮复核-2026-12-24.md) —— **G-3 → CLOSED（opencode 实证面）**：window `feat/g3-verify-predicate` @`d0d3c9e`（未 push，父=现 main `9e264b6`；5 文件 +297/−33）——废除 platform_base_url 前缀匹配，改 `RegisteredMcpUrl`（部署配置 `discovery.mcp_url`；offer §5.7 封闭清单无该字段 → 部署事实域 + 候选修订 §5.7 `guidance.mcp_url` 已登记）序数全等；两真机失败模式（假成功 mint 24d705f6 / 假失败 mint 762c95bc）在任何配置状态下精确消除，中性化（`registered_mcp_url_unavailable`）绝不推断；两处适配（直跑/恢复）共用 `GuidanceVerifyConfig` 单点 + server_name 交叉担保；`SemRunnerLocalConfig` 最小补充；门禁亲跑 三新用例 3/3 + 安装域 63×3 + 全量 385/385（292+93）；边界零越界（DTO/协议/TB-013/`--ignore-cr-at-eol`）。**残留单列**：G-3-R1 同族前缀锚定未覆盖（window `PredicateCodex`/`PredicateWorkbuddy` + linux 全家族——OPEN，须镜像或由控制会话登记推迟）；G-3-R2 trae verify 谓词恒 null（既有张力，trae 引导结构性恒 failed，随 O-138-3 处置）；G-3-R3 discovery 上报中性化正向变化（部署文档须说明 mcp_url 前置）。真机重测追加：`discovery.mcp_url` 配置纪律 + 两 mint 场景复验。推送/合并=控制会话动作。
