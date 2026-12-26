# DEV-TASK-154 — 派发桥实现三工包（WP-B SEM 接受面 / WP-A ai-pm worker / WP-C window-runner 执行启动）

- Status: **Authorized · Activated（[DEV-决策-027](../决策/DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md) §2，Owner 2026-12-25「按推荐」）；WP-B 先行（接受面先行惯例）**
- Type: **IMPLEMENTATION**（三仓：`Idevance/sem` + `Idevance/ai-pm` + `Idevance/smark-window-runner`）
- Execution Links: 控制会话派发（2026-12-25）；契约权威 = [PLATFORM-001 0.3（整合中）](../../protocol/IVP-SEM-PLATFORM-001.md) + [提案草案 V0.2](../../protocol/IVP-SEM-PLATFORM-001-定稿提案草案-2026-12-25.md)（blob `98312206`，语义稳定）+ [设计候选 V0.2](../../设计/SEM平台派发桥-设计候选-V0.1.md)（blob `0343e012`）
- 相关：[DEV-决策-027](../决策/DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md)（T-1…T-11 全批）；[DEV-TASK-135](DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md)（setup_ticket 面先例）；[DEV-TASK-153](DEV-TASK-153-G-3-R1同族谓词收窄与§5.7词表扩展.md)（双 URL 线路落点另线）

## 1. Objective

把「ai-pm Task → SEM harness 派发 → Runner 启动 opencode → taskId 经 /mcp 自取 → 结果回流」从契约变成三仓实现，端到端可演练。

## 2. 工包

### WP-B（先行）— SEM 接受面（`Idevance/sem`）
1. execution 派发载荷新增可选 `bootstrap{bootstrap_reference, instruction_profile, launch_metadata{}}`（additive；deny_unknown_fields 兼容声明；`bootstrap_reference` v1 = execution_id 同值——D27-2；`instruction_profile` v1 词表单值 `opencode-cli-bootstrap-v1`——D27-3；`launch_metadata` 透传对象）。
2. **执行路径 setup_ticket 签发**（D27-10）：claim 绑定时对 `(runner, execution)` 签发（复用 135 面模式）；票内凭据 = ai-pm 设备凭据（由派发载荷 credential 字段带入，服务主体经 ai-pm 设备 REST 预签发后随 execution 提交——WP-A 供给）；redeem 面 = 既有 `/internal/harness/v1/setup-tickets/redeem` 复用（`harness_profile` 维度核对按 execution 的 profile 放行）。
3. `supervision_mode` v1 = `unattended` 单值声明性落库（D27-1，无线路映射）；T-7 allocator dead 不可见、T-8 grace 不常量化（D27-7/8）。
4. 测试：载荷正反例（bootstrap 缺省 = 现行为零变化）、票签发/一次性/绑定核对、D-04 通道签名回归（D27-9 候选①）。

### WP-A — ai-pm worker 派发侧（`Idevance/ai-pm`）
1. **legacy 迁移（D27-4/D27-5）**：`sem_dispatch` 装配改写——`prompt_body` = 固定非业务占位文本（`prompt` 必填 string 保持）；`harness_profile` 经 **T-5 映射配置**（缺省 `opencode`；配置面：env/常量表由实现按仓库惯例定，可查可改）；新增 bootstrap 载荷填充（`bootstrap_reference` = execution_id、`instruction_profile` 单值、`launch_metadata` = {task_id, project_id, product_id?} 最小集）。
2. **执行路径凭据供给（D27-10）**：worker 在提交 execution 时经 ai-pm 设备 REST（服务主体路径）签发 harness 设备凭据（v1 = 复用 M2 已证 REST 面；**服务主体形态 v1 = 设备凭据路径**），凭据进 execution 提交载荷（SEM WP-B 票签发消费）。
3. env fail-closed 语义保持（`SEM_*` 缺失 → 派发步跳过）；测试：迁移断言（prompt 无业务内容/profile=映射值/bootstrap 字段齐）、T-5 映射行为、凭据签发失败 → 派发跳过不伪报。

### WP-C — window-runner 执行启动（`Idevance/smark-window-runner`）
1. **coordinator 三决策落地**（SEM-INTEGRATION §8.4/§9）：taskId 映射 = `bootstrap_reference`(=execution_id) ↔ run 上下文；监督模式 = unattended（D27-1）；引导适配器 = opencode 通道（T-3 `opencode-cli-bootstrap-v1` 模板落 runner 仓库）。
2. **执行启动件**：delivery receipt 后启动 opencode（`run` 通道，argv 单项直传 bootstrap 指令——TB-007 规则 1 准许形态），bootstrapReference/taskId 供 harness 经 /mcp 自取上下文；进程监督 + 退出事实按 DATA-001 tagged facts 上报（不推断）。
3. 凭据：claim 时收到票 → redeem（既有 redeem 面复用）→ 凭据进 harness 配置（M2 同构）。
4. 测试：启动/监督/退出上报、票兑换链、四态纪律；真机演练归验收阶段。

## 3. Non-goals
回调面（T-11）、租约续期细节、服务主体新形态、多执行并行准入、**业务内容进任何命令字段**、Goal-chat 自动派发（D27-12 人工 ready）。

## 4. Gates 与流程
各工包独立分支/独立评审：sem（workspace 全测+fmt+clippy 容器配方）、ai-pm（workspace + 双门 + 基线债不动）、window-runner（dotnet 全量 + 域连跑）。发布次序：**WP-B SEM 接受面先行**（additive 无破坏）→ WP-A/WP-C 随后 → 部署 → 端到端演练（Owner 验收门）。

## Status log

- 2026-12-25: WP-B 实现交付 `52b70b5`（6 提交）→ **DEV-REVIEW-154-WPB PASS WITH CONDITIONS**（报告 dev-ai-om `de940f18`：实体面全过；条件 C-1 SDK workspace 编译红/C-2 迁移重编号/C-3 勘误）→ 修复轮 → **评审者定向确认放行**（附录 `ff11cca5`：放宽核证链 + 初版评审缺口如实登记 + 补充建议 schema 双非空负例测试非阻断）。**合并**：sem main `c0f775ad` → **`7f1e5c0`**（rebase 后快进；组合树 Windows 286/0 + SDK 41/0 / Linux 容器 289/0 + SDK 41/0 + fmt/clippy 双 clean 全绿）。**跨工包口径钉定**：launch_metadata 按 0.3 字面发 `{}`（WP-A 口径）；credential = ExecutionRequest 顶层兄弟成员、与 bootstrap 成对在场；票随 claim 响应附带（redeem 复用零改动）。非阻断随记：schema 级双非空负例测试（下次 sem 触碰补）。Actor：实现代理 + 独立评审代理 + 控制会话；记录：控制会话。
- 2026-12-25: **WP-C 实现交付**（分支 `feat/execution-launch` @ `c02d9a6`，基线 `b5d9a2d`，4 提交 15 文件 +2192/−20，worktree `wp-c-exec-launch`，未 push）：wire additive（delivery 行增 instruction_profile/setup_ticket 成对字段，inbox DPAPI schema 1→2 且 schema-1 可读）；T-3 模板 `opencode-cli-bootstrap-v1` 落仓（嵌入式资源+单值词表非 v1 诚实分型）；执行启动件（redeem 既有端点→M2 同构 config 写入→SemExecutionBootstrapLauncher→coordinator/loop/desktop 接线）；**顺带修复既有结构性缺口**（Supervisor 确认退出后 loop 只读 active 记录致退出事实永不上报——现从 LastCompletedExecution 去重上报）；错误分型（V1 wire 无 delivery-failed → 终局性启动前失败投恰好一条诚实 uncertain observation；准入暂态重试绝不重兑一次性票；journal 五态覆盖崩溃窗口）。门禁：398/0（基线 385+13）亲跑 ×2 + Sem 域 116/0×3 + 13 新用例全绿。READY_FOR_INDEPENDENT_REVIEW。独立评审已派。Actor：实现代理；记录：控制会话。
- 2026-12-25: **DEV-REVIEW-154-WPC 独立评审 PASS（零阻断；O-1..O-4 登记观察）**，报告入档 dev-ai-om `e7d811cc`（TB-007 argv 单项直传核证/票五态逐态核验/跨仓 wire 与 sem `7f1e5c0` 三形状逐字段吻合/退出事实缺口代码级证实+修复正确性/基线对照临时 worktree 亲跑 385/0）。**合并**：window main `b5d9a2d` → **`c02d9a6`**（快进）。**派发桥三工包实现全部交付**：sem `7f1e5c0`（已合入待部署）/ ai-pm WP-A 实现中 / window `c02d9a6`（已合入待部署）。Actor：独立评审代理 + 控制会话；记录：控制会话。
- 2026-12-25: **WP-A rebase 完成交付**（分支 `feat/dispatch-bootstrap-fill` @ **`a5c70a3b`**，基线 `be7f88f0`——C-2 清理与 156 前合并后的 master；4 提交）：rebase 冲突单文件（sem_dispatch.rs 两块，保留语义终态 + C-2 注记先例归一）；**SDK 依赖解法 = patch rev 重指 sem main `7f1e5c0`**（无需 crates.io 发版，vendored 两文件同步）；**凭据供给 = 应用内部直调 issue_device_credential**（服务主体 authority `ai-pm-dispatch`，审计 actor 同名；每执行一个团队归属设备 `sem-exec-{execution_id}`——单活跃凭据约束 + 租户 FK 所致，重试复用 + 轮换两步制；行累积无回收 v1 缺口登记——**设备形态决策控制会话已确认**）；D27-4 占位文本定稿 + title/description 列裁剪。门禁（rebase 后亲跑）：fmt CI 同参 clean + clippy 变更四包零告警（C-2 清零口径）+ Windows 227 套件 1978 passed（goal_chat 20 例池饱和 4 线程重跑闭）+ **Linux 容器 228 套件 1999/0 一次全绿**（openssh-client + git identity 预装根治上轮环境工件——根因修复）。独立评审已派（含设备形态确认项）。Actor：实现代理；记录：控制会话。
- 2026-12-26: **DEV-REVIEW-154-WPA 独立评审 PASS WITH CONDITIONS**（报告入档 dev-ai-om `adcb8783`：六项声明全核证成立——SDK 重钉 md5 逐字节/凭据链 CSPRNG+审计 hash 前缀/设备形态/红线全过/门禁独立复跑全绿）。**条件 C-1（合并前必修）**：歧义结局重试 → SEM 409 毒丸——重试复用同 request_id 但凭据明文每轮轮换必变 → 幂等哈希（覆盖全量 payload 含 credential.value）必然失配 → SEM 持久受理后响应丢失场景下每轮 409 → Run 永久卡 queued 零恢复（违反 0.3 §1A-4）；修复方向（WP-A 范围内有界）= 409 → get_execution reconcile → 受理落账（仅 404 才轮换重提）。O-1..O-6 登记（含 WP-B §9 观察 1 的幂等哈希覆盖记载呼应）。修复轮已派（同代理续轮）。Actor：独立评审代理；记录：控制会话。
- 2026-12-26: **WP-A 评审 C-1 修复轮交付**：分支 rebase 到 origin/master **`3bf5ffe1`**（156 team application 合入后——顺带携带）→ 新 tip **`f18b179e`**（修复提交 2 文件 +287/−6）：`IdempotencyConflict` → `get_execution` reconcile（既有读面零新增）→ 快照在场 = 受理落账（⑦ 条件 UPDATE + 审计 `reconciled` additive）/ 仅 404 → 轮换重提 / 其余失败跳过重试 reconcile；+4 测试覆盖四分支（409 reconcile 落账 / 404 轮换重提 / reconcile 传输失败 / 直接 404 不读回）。门禁：fmt clean / clippy 四包零告警 / Windows 有效 0 真失败（sqlx 装配 53200 环境工件 max_locks 重建后定向全绿）/ Linux 容器 **2019/0 一次全绿**。定向复核已派（C-1 复核项 a/b/c）。Actor：实现代理；记录：控制会话。
- 2026-12-26: **C-1 修复定向复核 PASS——可合并**（复核 §9 入档 `202a895b`：a/b/c 全成立[§1A-4 违规消除/落账幂等/404 轮换正确] + rebase 保真 range-diff 逐字相同 + 门禁独立复跑 Windows 2015/2015 一次全绿 + 容器抽验 57/57）。**合并**：ai-pm master `3bf5ffe1` → **`f18b179e`**（快进）。新增观察 O-7（reconcile 路径凭据滞后有界代价，建议后续 reconcile-先行探测）/O-8（accepted_at=观察时刻，reconciled 标记已区分）随 v1 缺口清单跟踪；O-1（PLATFORM-001 中心 additive 修订收编 credential 成员）先于凭据供给部署启用——控制会话待办。**三仓部署启动**。Actor：独立评审代理 + 控制会话；记录：控制会话。
- 2026-12-26: **端到端自开发演练首轮完成——链前段 80% 首次真机打通，暴露两真缺陷（代码级诊断），修复轮已派/已合并**。① **env 激活 + 通道密钥对存量缺陷纠正**：alpha `deploy-gen-env.sh` 把平台密钥对生成为两个独立随机值（worker 签名永过不了 SEM 验签）——openssl 现生成平台 Ed25519 对纠正（worker seed/SEM peer），仅 env 键值，身份锚不变。② **前段打通**：worker bootstrap 载荷派发（TB-007 达标：prompt=占位/bootstrap 三字段/credential 成对，`launch_metadata={}`）→ SEM 受理 vault 密文 → **服务主体凭据签发首战**（`device.credential.issued` actor=ai-pm-dispatch，团队归属设备形态落地）→ allocator 绑定 → **claim 时票签发（D27-10 首战，issued=redeemed 同秒）** → 票送达 → redeem → receipt_accepted → configure 相位诚实失败 + uncertain observation。③ **释放通道意外实证**：Run 取消 → worker 释放补偿 → release_requested → bound_release_accepted → runner `SemReleaseWithoutBoundProcess`（不伪造达标）。④ **断点 A（window-runner，已修复合并 main `644c4546`）**：`MergeMcpEntry` replace 分支漏写属性名 → InvalidOperationException（M2 未暴露因当时无同名条目）；修复 6 行 + 3 用例（**失败复现证据**：修前同输入必现同异常逐字，修后全绿；全量 401/0）——已快进合入 main。⑤ **断点 B（sem，修复轮在跑）**：bound release 不迁移 delivery 终态 + runner 诚实不伪造 → bootstrap 失败 runner 永久排除分配；修复轮按候选 a/b 择一实现中。⑥ 顺带发现：`GET /v1/pm/tasks/{id}` 对存在 queued SEM Run 的任务 500（task_detail stale-run 时间线连接缺陷，另案登记）。⑦ Run `c93b93ca` 断点 B 修复后**自动续跑至完成，无需重做演练数据**。⑧ 披露：演练早期 SEM 通道签名键值曾一次性入代理会话（未落盘）——`SEM_SIGNING_KEY_B64` 轮换建议加入 Owner 清单。marker 文件不存在与断点位置自洽（harness 未启动）。Actor：演练代理 + 断点 A 修复代理 + 控制会话；记录：控制会话。
- 2026-12-26: **断点 B 修复轮交付**（分支 `fix/release-delivery-unblock` @ `1b2aaed`，父 `7f1e5c0`，单提交 7 文件 +684/−11，worktree `smark-sem-wt-rdu`，未 push）：**候选 a（平台受理 release = 投递 tagged-fact 终结）**——候选 b 不可行有据（C3 部分唯一索引 `uq_delivery_active_per_computer` 双闸无法 join execution 状态，仅细化排除换成 COMPUTER_SLOT_OCCUPIED）；实现：request_release bound release 同条 UPDATE `state='retracted'`+`release_requested_at` 区分锚 / poll 谓词拓宽含 release-pending retracted（pre-claim 永不匹配）/ 释放后 receipts/observations 拒收 / **反亲和零弱化**（占用守卫新测试防过度放宽）/ **迁移 0017 回填**（幂等单条 UPDATE，服务前应用，首启解锁现网滞留 `0faf3136`）/ DATA-001 §8.2 同步。门禁：全仓 **230/0**（5 新用例全名单独跑绿 + 演练合成场景：receipt_accepted+release_accepted→同拍恢复 eligible→E2 分配成功 + 迁移复现 NO_ELIGIBLE_COMPUTER→0017 解锁）+ fmt/clippy/scripts 全绿。环境发现（已修复登记）：共享测试库 template1 曾被 ai-pm 测试污染（与本修复无关、纯净基线同复现）——已清除并恢复 PG16 默认授权。独立评审已派。Actor：实现代理；记录：控制会话。
- 2026-12-26: **DEV-TASK-157 实现交付并快进合入 ai-pm master（`f18b179e`→`0c4157df`）**：`pm_resolve_execution`（入参 execution_id → 元组+任务工作上下文；`ensure_member` 可见性门——真人 TrustedHuman 两支并集+通道③ TeamCredentialActor owning-team 支；不可见与不存在同一错误体零存在性泄漏；只读工具 PM_MCP_READ fallback 零 pm-api 改动）；测试 2022/0（+6：含端到端 resolve→pm_get_task_context 闭环 + tools/list 守卫 26→27）。独立评审已派；IVP-AI-PM-MCP-001 26→27 additive 登记随评审输入做中心修订。演练链最后一环代码面就绪。Actor：实现代理；记录：控制会话。

## 断链复走实态与断点 E/F/G 登记（2026-12-26，控制会话）

**已闭环**：pm-api `0c4157df` 部署上线（三容器 healthy、迁移 82/82、ERROR=0）；`/mcp` 实测 **27 工具**（`pm_resolve_execution` required=[execution_id]，MCP-001 0.2.0 已登记）；`Bearer cpk_…` 形态 initialize+tools/list 全通。

**断点登记（首链复走阻塞面，逐项实测定案）**：
- **断点 F（harness MCP 鉴权形态）**：`SemInstallExecutor.cs` MergeMcpEntry 写 `Authorization: <裸凭据>`（opencode.json mtime=21:23:56Z 实证为 attempt2 交付时写入）→ iam `401 IAM_AUTH_1005 missing bearer token`；同值 Bearer 形态全通。harness observation：started 21:23:56Z → **exited 21:33:24Z exit_code=1**（9.5min）与之相符。修复轮已派（window-runner：Authorization 头补 `Bearer ` 前缀；PLATFORM-001 0.3.2 值形态规则已条款化）。
- **断点 E（SEM execution 状态同步缺口）**：execution f0c13796 `infrastructure_state='accepted'` 停滞（delivery 已 receipt_accepted、harness 已 exited，SEM 侧不将交付/执行生命周期映射回 execution 状态机）→ ai-pm `sync_round` classify(accepted)=NoOp → run 永 queued → 不达终态 → release 扫描永不触发。**根因缺口**（E 修复需 sem 侧实现变更，另立任务）。
- **断点 G（卡死 run 无重臂面）**：TaskReady 幂等（draft→ready 唯一事件源、ready→ready no-op）+ claim 排除 sem run + recover_lost_run 需租约过期 started run + REST 无取消/重派端点 → 一次性消费后的 run 无合法复活路径（运维缺口，E 修复后降级为兜底需求）。

**腾坑运维（测试环境演练数据收尾，attempt1 同款先例，如实登记）**：`f0c13796` SQL 直写 `status='failed'`（2026-12-26 01:47Z 前后）→ worker `release_terminal_round` 自动发起 → release_log `68671770` **bound_release_accepted** 01:48:01Z → delivery `ed4c5f3a` **retracted**（relreq/reldel=t）→ computer 38695947 活跃坑腾出（uq_delivery_active_per_computer 不再含该行）——DATA-001 v1.2.0 受理即终结行为第二次实证。

**复走前置链（剩余）**：断点 F 修复合入 + 本机 runner 更新（断点 A+F 同装）→ **新演练 task 由 Owner 侧创建并置 ready**（E2/DK-0：draft→ready 为人类动作，控制会话无 admin 口令；建好即自动全链：TaskReady→run→SEM 派发→分配→交付→harness→resolve→context→marker→sync 回填）。

### 断点 F 闭环（2026-12-26 续）

- 修复交付：window-runner `fix/merge-mcp-entry-bearer-scheme` @ `82b764e`（4 文件 +158/−5：`McpHeaderValue` helper 收口全仓恰有的 2 个 MCP headers 写点——安装链 `SemInstallExecutor.cs:470` + 执行引导链 `SemExecutionHarnessConfigWriter.cs:51`；`Authorization`（OrdinalIgnoreCase）→ `Bearer ` 前缀，其他头裸值；+4 新测试 +1 既有缺陷预言修正）。
- 独立评审：[DEV-REVIEW-154-BP-F](../../result/DEV-TASK-154/DEV-REVIEW-154-BP-F-定向评审-2026-12-26.md) **PASS**（1 观察 O-1 措辞级随下次触碰收紧；门禁亲跑 Release 0 警 0 错 + Core 93/93 + Windows 312/312）。
- 合并：window main `644c454..82b764e` fast-forward 已推送（SSH）。
- 本机部署：`C:\idevance\window-runner` 更新至 `82b764e` Release 构建（备份 `bak-20261226-bpf`；BUILD-INFO 登记）——**断点 A（644c454）+ 断点 F（82b764e）同装**；进程重启后心跳实证 `healthy / accepting_work=t / 新 boot_id`。
- 复走前置链仅剩：Owner 侧新演练 task 创建并置 ready。

## 首链演练终局（2026-12-26 14:14–14:32 CST，attempt 5 = run `ea9e2fa1`）——技术链全贯通

**修复链闭环**：断点 PATH/shim（新定案：`C:\opencode-cli` 前缀仅存在于断点 C 当时启动会话，未持久化——attempt 3/4 执行的是 nvm shim `AppData\...\nvm\.nodejs\opencode.exe`，40ms exit 1 零输出零日志；wrapper 探针实证 CreateProcess 未触碰 `C:\opencode-cli\opencode.exe`）→ 用户注册表 PATH 本已正确（开机自启实例不受影响）→ runner 以显式 PATH 前缀重启 → attempt 5 真 harness `cli starting` → **存活 17.5 分钟 → exit 0**。

**贯通事实链（逐环实证）**：
1. dispatcher 自动拾取直插 run → SEM 提交受理（request `8b0aae6e`）→ execution `accepted` → 分配绑定 → delivery `delivered+receipt_accepted`
2. bootstrap：redeem ✓ → MCP 配置重写（**Bearer 形态，断点 F 修复首战生效**）→ launch ✓
3. **`mcp connected server=idevance tools=27`**（Bearer 鉴权过 iam，27 工具清单）
4. **`pm_resolve_execution` 首战**：`ea9e2fa1` → `{attempt:5, project_id:9388dfaa(Idevance-Platform), task_id:23d07a2e, task:{title,description}}`（控制会话同凭据端到端验证；description 即真实工作指令：创建 `e2e-first-chain.txt` = "E2E first chain OK 2026-12-26" + 经 MCP 报告——**非占位文本**）
5. 模型执行：探索期撞命令面 403（`IAM_PERM_3001 PM_MCP_COMMAND required` ×3，权限边界诚实拒绝）→ 跳出循环 → **marker 双位置逐字创建** ✓ → exit 0 干净收尾

**剩余缺口（转 [DEV-TASK-161](DEV-TASK-161-harness闭环纪律强化.md)）**：模型未走通 claim→submit 报告链（run 留 queued 无租约、无 submit 事件）——bootstrap 模板 MCP 序列泛化 + flash free 模型闭环纪律弱，非链路断点；`pm_claim_task` 对通道②设备凭据的授权适用性因模型未调用仍未实测。

**收尾运维**：attempt 3/4/5 三次手工腾坑（置 failed → worker release → `bound_release_accepted` → delivery retracted）——断点 E（sync NoOp 死锁致 run 卡 queued、坑占、无自愈）在本轮三度实证，修复立项待 Owner 授权。

### 安全轮换登记（2026-12-26，Owner 全权委托，控制会话执行；TB-013 指纹口径）

- **admin 口令轮换**：官方面 `iam_reset_password` CLI 与现库 schema 版本偏差（decode 崩），改走精确复刻（infra main `password.rs` = 标准 PHC argon2id 默认参数 m=19456,t=2,p=1，Python argon2-cffi 同参生成）→ DB 更新 + refresh token 全撤销 28 条（CLI 同语义）→ 登录 200 验证（`/gw/v1/iam/auth/login` JWT 双发）。新口令 24 位随机，落本机用户目录 secret 文件（路径仅 Owner 可见，零聊天/零仓库）。回归：gateway/iam/token/pm-api healthy、SEM 心跳正常。
- **SEM_INSTALL_CREDENTIAL_KEY 轮换**：备份 `.env.bak-20261226-installkey-rotate`；旧 fp16 `fc516f237eafbf8a` → 新 fp16 `6048cc36b1dd93a6`（len 44，仅 1 行变更、明文零终端）；sem-server 重建 → 心跳 healthy、ERROR=0。安全窗口成立（无在途密封凭据）；**新键兑换证明随 attempt 6**。
- **161 交付并入**：模板六步 MCP 闭环序列 + `--model deepseek/deepseek-v4-pro`（[DEV-REVIEW-161](../../result/DEV-TASK-161/DEV-REVIEW-161-独立评审-2026-12-26.md) PASS；window main `82b764e..7974b5d` 已推；本机 runner 已更新 7974b5d + 显式 PATH 重启心跳 healthy）；opencode 凭据 store 修复（2.5.1 不读 auth.json——flash-only 根因，key 已导入 store 并实测 v4-pro 路由）。
- **attempt 6（run `69cfd37b`）已投放**：预期模型按六步纪律自主 claim→progress→submit（绕过断点 E sync 缺口由模型账面推进）+ 新封装键兑换实证。

### attempt 6 终局与断点 H 定案（2026-12-26 15:13–15:31，run `69cfd37b`）

**三重验证全部成立**：① 新模板渲染生效（`Complete the following steps, in order…`）；② `--model deepseek/deepseek-v4-pro` 生效（cli starting args 实证）；③ **新封装键兑换成功**（credential 新键密封 → bootstrap redeem → MCP connected）。harness 17 分钟 exit 0，marker 更新（dev-ai-om 目录 15:13:16）。

**模型行为（v4-pro，session `Execution 69cfd37b MCP workflow`，30 消息）**：resolve ✓ → get_task_context ✓ → 工作 ✓（含文件复验 read）→ **claim conflict ×3 持续** → progress/submit 无租约 blocked → reacquire/discover_runs 403（命令码正确拒绝）→ **诚实收尾报告**（"must report an honest outcome… 1-3 completed; 4 conflict; 5-6 blocked"）——161 纪律全生效：403 换道、不重试同错、不静默结束。

**断点 H（新定案）**：`pm_claim_task` 候选谓词排除 SEM run（claim.rs：`executor_kind<>'sem' AND sem_request_id IS NULL`——防 ai-pm 自有 runner 抢占），但 SEM 通道合法执行者 = harness 经 MCP → **SEM run 的 claim/租约/submit 账面链不闭合**（sync_round 仅改状态不签租约；`pm_submit_result` verify_lease 硬依赖真租约）。attempt 5/6 两次独立实证。修复设计候选（呈报 Owner 裁决）：**claim 谓词对 SEM run 放行 harness 认领**（executor_kind='sem' 的 queued run 纳入候选、签发真租约、复用 resolve 同款可见性谓词）——方案 2（submit 豁免租约）否决（租约纪律弱化）。转 [DEV-决策-029](../决策/DEV-决策-029-断点H裁决-SEM-run的harness认领放行.md)（Proposed）+ [DEV-TASK-163](DEV-TASK-163-SEM-run的harness认领放行.md)（待批）。

## 🏁 首链完整贯通终局（2026-12-26 17:51–17:54 CST，attempt 7 = run `2d0d69ba`）

**零人工干预全链成立**——直插 queued run 后每一环系统自动/模型自主完成：

| 时刻(UTC) | 审计事实 | 兑现的修复 |
|---|---|---|
| 09:51:53 | `sem_dispatch_submitted`（dispatcher 自动拾取） | 派发桥（WP-A） |
| 09:51:54 | `sem_execution_claimed` + `sem_execution_running` | **断点 E 自愈首战**（162：SEM 态推进 + sync 回填） |
| 09:52:14 | `claim_task_run`（真租约签发） | **断点 H 放行首战**（163：sync-claimed-no-lease 第二形态认领） |
| 09:52:18 | `renew_run_lease` + `run_progress_reported` | started 续租；executor_kind 守卫保持 'sem' |
| 09:53:49 | `delivery.submitted`（outcome=accepted） | **六步闭环第 6 步首次走通** |

**账面终态**：task `23d07a2e` → **submitted**（交付待验收）；run `running`+真租约+`executor_kind='sem'`（翻转守卫生效）；SEM execution → `exited`（162 投影首战）；delivery `receipt_accepted`（待 run 终态后 sweep 自动释放——验收/integration 收尾写 run 终态时触发）；marker 双位更新；harness exit 0；模型收尾自述六步全通（session `Execution 2d0d69ba workflow`）。

**RunStatus 无 submitted 变体 = 忠实设计**（执行边界「工具成功 ≠ 业务接受 ≠ 人工验收」三完成事实；MCP-001 §9.5「推进到 submitted」指 Task 态——已如实修正理解）。

**run `running` 的 SEM 释放衔接登记**：run 终态（验收/integration 收尾写 succeeded 等）→ `release_terminal_round` 扫描（executor_kind='sem' 保持 ✓）→ SEM release → delivery retracted——闭环待第一次真实验收流走通时实证（属验收域，非本链缺口）。

**主线目标达成宣告**：`idevance 能够部署，并且实现自己开发自己的` 首链——SEM 派发 → runner 交付 → harness 自主六步（含租约与提交）→ 平台账面闭环——于 2026-12-26 全部贯通。
