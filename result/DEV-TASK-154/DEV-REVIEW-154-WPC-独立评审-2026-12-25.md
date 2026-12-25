# DEV-REVIEW-154-WPC — DEV-TASK-154 WP-C（window-runner 执行启动件）独立评审报告

- 判定：**PASS**——六项实现方声明逐条核证成立；评审要点 1–7 全部通过；门禁亲跑数字与声明逐位一致；无阻断条件，4 项非阻断观察（O-1…O-4）登记即可
- 评审对象：`Idevance/smark-window-runner` 分支 `feat/execution-launch` @ **`c02d9a6`**（4 提交，15 文件 +2192/−20，merge-base = 基线 `b5d9a2d`，worktree `D:\projects\wp-c-exec-launch` 全程只读零改动，未 push——合并为控制会话动作）
- 基线：window-runner `main @ b5d9a2d`（`docs(ops): sem-runner-config.json deployment discipline`；评审亲跑基线全量 385/0 建立对照）
- 评审代理：独立全新会话（WP-C 实现方与控制会话之外）；实现仓只读（门禁在独立临时 worktree 与评审对象 worktree 亲跑，基线对照用临时 worktree `D:\review154-wpc-baseline` 已删除复原）
- 日期：2026-12-25

## 0. 判定总览

**PASS。** TB-007 红线、票纪律、D27 落点、退出事实缺口修复、错误分型、门禁数字、边界七面全部核证通过。实现方声明六条与代码/测试/门禁证据逐条吻合，无一处夸大；基线对照（385/0 → 398/0，恰 +13）经评审亲跑证实；既有测试零弱化经逐 diff 核证（唯一修改的既有断言 = inbox schema 1→2，additive 升级且 schema-1 可读性由新增专用回归用例承接）。

## 1. 评审材料与版本记录（实际加载）

| 材料 | 版本/对象 | 加载方式 |
|---|---|---|
| PLATFORM-001 0.3（Approved） | dev-ai-om fetch 后 `git show origin/main:protocol/IVP-SEM-PLATFORM-001.md`，blob **`67c5081c`**（§3.1/§3A/§4/§6/§9 + §11.1 开放项全文读入） | 全文读入，blob hash 亲验 |
| DEV-决策-027（D27-1…D27-12） | dev-ai-om `docs/开发/决策/DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md` | 全文读入 |
| DEV-TASK-154 任务档 §2 WP-C | `docs/开发/任务/DEV-TASK-154-派发桥实现三工包.md`（Status log 载 WP-C 交付记录） | 全文读入 |
| WP-B wire（权威） | sem `origin/main @ 7f1e5c0`：`DeliveryOffer`/`ExecutionSetupTicketOffer`（`crates/sem-protocol/src/runner_data.rs`）、redeem 端点/信封/结果（`crates/sem-infrastructure/src/identity/install_api.rs`、`data_api.rs` parse_envelope、`crates/sem-protocol/src/runner_install.rs`/`runner_identity.rs`） | origin/main blob 亲读（注意：`D:\projects\smark-sem` 检出工作树停在 `981c56a`，全部经 `git show origin/main:` 读取） |
| TB-007/TB-013 执行边界 | dev-ai-om `docs/认知/执行-边界-SEM-运行器-执行框架-MCP.md` 所载红线在本评审按评审简报条款核证（argv 形态/prompt body/凭据不进命令） | 条款级核证 |
| DATA-001 对照 | sem `origin/main` data_api 路由面亲读（heartbeat/resource_report/poll/receipt/observation/session 六路由，无 delivery-failed 操作） | 代码亲读 |
| 评审代码 | `git diff b5d9a2d..c02d9a6` 15 文件逐一过；关键文件整读（SemExecutionBootstrapLauncher.cs 637 行、SemSetupTicketRedeemClient.cs、SemExecutionHarnessConfigWriter.cs、SemBootstrapInstructionTemplate.cs、DpapiDeliveryInboxStore.cs、SemRunnerDataClient.cs、SemResidentLoop.cs、SemRunnerDeliveryCoordinator.cs、MainWindow.xaml.cs 接线、Supervisor/WindowsProcessContainment 相关基线段） | worktree 只读 |
| 评审测试 | SemExecutionBootstrapTests.cs（703 行 12 用例全读）、SemExecutionBootstrapLoopTests.cs（276 行 1 用例全读）、SemRunnerDeliveryCoordinatorTests.cs diff | 全文读入 |

审计轨迹衔接：本评审以 DEV-REVIEW-154-WPB（WP-B 独立评审，整改头 `7f1e5c0` 放行）与 DEV-决策-027（Owner「按推荐」全批）为上游依据；DEV-TASK-154 Status = Authorized · Activated，WP-C 实现授权成立。

## 2. 提交面核证——**通过（与声明逐位一致）**

`b5d9a2d..c02d9a6` = 4 提交 15 文件 +2192/−20，与声明精确吻合：

| 提交 | 内容 | 文件面 |
|---|---|---|
| `b2ce1cb` | wire additive：delivery 行增 `instruction_profile`/`setup_ticket` 成对字段；DPAPI inbox schema 2 | SemRunnerDataClient.cs +46、DpapiDeliveryInboxStore.cs +45 |
| `be9dd36` | T-3 模板落仓（嵌入式资源 + 加载器 + 单值词表） | Templates/opencode-cli-bootstrap-v1.md（3 行）、SemBootstrapInstructionTemplate.cs +90、WindowRunner.Windows.csproj +6（EmbeddedResource） |
| `199dcb0` | 执行启动件 + 接线 + 退出事实缺口修复 + SEM-INTEGRATION §10 | 7 文件 +1026/−12 |
| `c02d9a6` | 13 新用例 + 既有 inbox 测试 schema 断言 1→2 | 3 测试文件 +983/−1 |

worktree `git status` clean；零越界（改动全部位于 window-runner 单仓，dev-ai-om/sem/ai-pm 零触碰）。

## 3. 要点 1：TB-007 红线（最重）——**通过**

1. **argv 单项直传**：`SemExecutionBootstrapLauncher.AdmitAsync` 构造 `ExecutionRequest(Command: <opencode 解析路径>, Arguments: ["run", <渲染后模板>], RequiresUnattendedAdmission: true)`——模板体恰好占一个 argv 项。OS 边界为基线既有 `WindowsCommandLineBuilder.Build`（逐项 MSVCRT 约定引号转义）+ `CreateProcessW`，无 shell、无拼接重解释；launch 链测试断言 `Arguments[0]=="run"`、`Arguments[1]` 含 execution id 且不含占位符。规则 1 准许形态成立。
2. **模板纯引导**：`Templates/opencode-cli-bootstrap-v1.md` 全文 3 行亲读——固定英文文本，内容仅：本机处理 execution `{bootstrap_reference}`、经 idevance MCP 自取任务上下文与授权范围、经同一 MCP 提交进度/结果、不得越出 MCP 上下文与范围。零业务内容、零任务内容、零协议外信息；单占位符强制（`CountOccurrences != 1` → fail-closed）；渲染确定性（无 nonce/时间，测试断言两次渲染逐字节相等）。
3. **prompt body 零读取**：launch 链四个新文件 grep `PromptBody` 仅 1 命中 = `ReconcilePendingAsync` 从持久化记录重建 offer 形状（透传携带，从不读取/记录/派发）；模板渲染仅锚定 `offer.ExecutionId`；测试三重断言（argv/observation/journal 全无 prompt body）。harness 上下文自取路径：模板文本明确指示经 MCP 自取，Runner 零参与任务获取/规划/结果提交——启动后由 Harness 接管成立。

## 4. 要点 2：票纪律——**通过**

**journal 五态状态机**（`SemExecutionBootstrapJournalEntry`：prepared/redeemed/launching/launched/failed）逐态核验：

| 态 | 进入点 | 恢复语义 | 测试锚 |
|---|---|---|---|
| prepared | redeem 发起前（EnsurePrepared） | 崩溃后有界重兑一次：ReconcilePendingAsync 走全链含 redeem；进程内任何 redeem 失败即终局 failed（404/网络/超时同终局），故全生命周期 redeem 尝试 ≤2 次 | `Prepared_journal_crash_recovers_with_one_redeem_retried` |
| redeemed | redeem 200 后、config 写前（MarkRedeemed） | 终局失败（凭据 memory-only 不可恢复）——ResumeChainAsync 显式 FailAsync，绝不重兑 | `Redeemed_journal_crash_is_terminal_honestly`（零 redeem 零 launch） |
| launching | config 写后、admission 前 | 仅重试 admission（config 已带凭据；不重兑） | `Deferred_admission_retries_without_re_redeeming`（redeem 恒 1 次、admission 2 次→launched） |
| launched | Admitted/DuplicatePriorDisposition | 终局跳过 | 入口检查 + Reconcile 跳过 |
| failed | 各 FailAsync 分支 | 终局跳过，uncertain fact 恰一条去重 | `Redeem_rejection_…never_retries`（reconcile 后仍 Single redeem + Single fact） |

**redeem 一次性**：`SemSetupTicketRedeemClient` 刻意零自动重试（注释载明理由：非幂等，unknown outcome 重放可能观察到首次请求已消费的票——诚实分类优于重放），无 Runner 会话头（票 = 持有证明）；与 sem `origin/main` redeem 面三形状逐字段核对通过：请求信封 `{message_type:"runner.harness.setup_redeem", schema_version:1, request_id, payload{ticket}}`（sem `RunnerRequestEnvelope` deny_unknown_fields 亲读）、200 回裸 `{server_name,url,header_name,transport,credential{kind,value,key_id,fingerprint}}`（Runner 闭合形状校验：server_name 1..128 / url http(s) / header_name `[A-Za-z0-9-]` 1..64 / transport http|sse / kind cpk_api_key|none / value ≤8KiB / fingerprint 16 hex）、二兑/过期/未知统一 404 `ticket_unknown`（sem `redeemed_at IS NULL` + 兑换即吊销同事务亲读）。

**票与凭据静态保护（TB-013）**：票随 DPAPI inbox 整记录加密落盘（密文 base64 无票值断言）；journal 仅指纹（SHA256 前 16 hex，复用 `SemGuidanceJournalEntry.TicketFingerprint`）与长度；diagnostics 逐 Emit 点亲读——deliveryId/executionId/bindingEpoch/phase/reasonCode/模板指纹，零票值零凭据值；redeem 结果闭合校验的异常消息不含凭据值（代码注释明示 + 断言）；凭据值唯一落点 = harness config 的 `mcp.<server_name>.headers.<header_name>`（`SemExecutionHarnessConfigWriter`：backup → 复用 `SemInstallExecutor.MergeMcpEntry` → temp+原子替换 → 失败还原）。

## 5. 要点 3：D27 落点——**通过**

- **D27-1（unattended）**：`RequiresUnattendedAdmission: true` 硬编码于启动件；Supervisor 准入门 `RequiresUnattendedAdmission && _mode == UserSupervised → RejectedModeRequiresUserSupervision`（基线门亲读）。Runner 侧 unattended 准入请求落点成立；heartbeat admission 布尔语义零触碰。
- **D27-2（reference=execution_id）**：模板渲染唯一锚 = `offer.ExecutionId.ToString("D")`；`RenderV1` 以 `Guid.TryParseExact(…, "D")` 强制 UUID 校验（非 UUID → ArgumentException → 终局分类，绝不派发原文）；launch 测试断言 argv 含 execution id。WP-B wire 无独立 reference 成员（v1 同值裁决）——Runner 映射与之一致。
- **D27-3（模板落仓 + 词表单值）**：权威单源 = Runner 仓嵌入式资源（csproj EmbeddedResource 亲读）；`SemBootstrapInstructionProfiles` 单值 `opencode-cli-bootstrap-v1`；非 v1 值 → 终局 `bootstrap_instruction_profile_unsupported`（不 redeem、不 launch、诚实 uncertain，测试锚 `Unsupported_instruction_profile_fails_honestly_without_redeem`）。协议零承载模板本体。
- **双 URL 不假设同基**：redeem 基址 = 配置的 SEM authority（client 构造强校验 canonical host[:port]）；写入 config 的 url = redeem 响应的 `url` 原样——两参数独立，零同基假设（代码路径亲读 + 测试 McpUrl 与 authority 异源 `mcp.internal:9100` vs `sem.test:8080`）。

## 6. 要点 4：退出事实缺口修复——**通过（基线行为代码级证实 + 修复正确）**

1. **基线行为证实（结构性）**：基线 `SemResidentLoop.OnExecutionTransitionAsync`（`b5d9a2d` 亲读）null-路径仅清 `_lastObservedExecution` 后 return，零上报；非 null-路径的 `ExitedConfirmed` 分支要求快照 `ActiveOrUncertainExecution.State == ExitedConfirmed`，而 Supervisor 确认退出处（`Supervisor.cs` ~1440–1453 亲读）在**同一原子段**置 `_activeOrUncertainExecution = null; _lastCompletedExecution = completed`——含 ExitedConfirmed 的记录只以 LastCompletedExecution 形态发布，active 位永不呈现 ExitedConfirmed（`_activeOrUncertainExecution` 全部赋值点逐一核过：uncertain/reserved/stopping/launch-failed，无一为 ExitedConfirmed）。**基线 exited 事实结构性永不上报——实现方声明属实。**
2. **修复正确性**：null-路径读 `LastCompletedExecution`，按 execution id 经 `_lastReportedExitExecutionId`（_stateGate 内判定+记录）去重上报一次；四重条件门槛（ExitedConfirmed + ExitEvidence 非空 + SEM 上下文可解析）不过即静默——绝不 fabricated。上下文解析 `TryResolveSemContext` 含 inbox 兜底（bootstrap 启动不经 RegisterSemBoundDelivery，`_activeSemContext` 未设时从持久 inbox 解析 delivery→(execution_id, binding_epoch)），修复对 bootstrap 路径实际生效。ExitKind 恒 "code" 与既有 active-路径 exited 形状一致（DATA-001 wire `SemExitStatus.FromCode`）。inbox 记录生命周期：`MarkReceiptAccepted` 以 `record with` 更新保持记录在位（无删除面），解析源存续。
3. **测试覆盖**：loop 级集成测试用**真 Supervisor + 真进程**（hostname.exe 忽略参数即退）跑通完整链：receipt → redeem（fake）→ config → admission → started fact → 进程退出 → **exited fact 经 LastCompletedExecution 上报到 wire**（`ObservationCount(…,"exited") >= 1` 断言），且全部 observation 载荷绑定正确 delivery/execution/binding_epoch、无 prompt body 无票值。
4. **既有测试零弱化**：HEAD 305 = 基线 292 + 13；全部测试文件 diff = 2 新文件 + coordinator 测试**唯一一处**断言修改（`SchemaVersion` 1→2，注释载明 additive 升级与 schema-1 回归归属）；无测试删除、无断言放宽。schema-1 可读性由新用例内专属回归承接（构造 schema-1 持久记录原位 DPAPI 加密后 Load：SchemaVersion==1、ticket/profile 均 null 断言）。`MarkReceiptAccepted` 以 `record with` 更新——schema-1 记录经更新仍保持 schema-1。

## 7. 要点 5：错误分型——**通过**

- **「V1 wire 无 Runner 侧 delivery-failed 操作」对 DATA-001 核验：属实**。sem `origin/main` data_api 路由面亲读 = heartbeat/resource_report/poll/receipts/observations/session 六路由，无 delivery-failed 端点；delivery failed 仅可达于操作员对账（与声明一致）。
- **恰好一条 uncertain observation（≤512）**：终局失败路径 = journal 终态先落（`FailAsync`：无记录则创建 failed 记录，有则 MarkTerminal）→ diagnostics → 经 journal-first sink（`ObservationSink = QueueObservationAsync`，loop 构造时接线，append→send→confirm 同 Supervisor 观察纪律）投**一条** uncertain；`bootstrap_launch_not_started: <reasonCode>: <detail>` 超 512 截断。去重 = 终态 journal（LaunchReceiptedDeliveryAsync 入口 + ReconcilePendingAsync 双层跳过）——三个失败用例各 `Assert.Single(facts.Observations)`，redeem 拒绝用例 reconcile 后仍 Single。sink 未接线时诚实降级（`SemExecutionBootstrapFactUnsent` 诊断 + journal 持久兜底），不伪报已上报。uncertain 不转译为 exit/success——与 DATA-001/PLATFORM-001 §6 隔离语义一致。
- **准入暂态重试不重兑票**：AdmissionOutcome 四暂态（SlotOccupied/NotAccepting/Mode/Desktop）走 default → Deferred，journal 保持 launching，reconcile 仅重试 admission（ResumeChainAsync launching 分支直达 AdmitAsync，零 redeem 触点）；测试锚 Deferred 用例（redeem 恒 1 次）。
- **AdmittedButUncertain 去重**：启动件标记终态 failed（`bootstrap_launch_uncertain`）但**不**再投第二条 uncertain——物理单次不确定只由 Supervisor→observation 管道产出一条 wire fact（注释明示 + Supervisor uncertainRecord 为 active 时由 transition 处理器上报，代码链亲读）。
- **失败面完整性**：七类终局前失败（词表/通道族/harness 未检出/redeem 拒绝或未完成/config 写失败/模板渲染失败/launch 前失败）+ unexpected exception 兜底（`bootstrap_internal_error`）全部归类，无静默吞没路径（`Never throws except on cancellation` 契约 + ClassifyUnexpectedFailureAsync 兜底亲读）。

## 8. 要点 6：门禁亲跑——**全部与声明逐位一致**

| 门禁 | 评审亲跑 | 实现方声明 | 判定 |
|---|---|---|---|
| build（`dotnet build WindowRunner.Spike.sln`） | 成功，**0 警告 0 错误**（日志 `/d/review154-wpc-build.log`） | 0 警告 | 一致 |
| 全量第 1 轮 | **93 + 305 = 398 通过 / 0 失败**（Core.Tests 93 + Windows.Tests 305；日志 `/d/review154-wpc-test1.log`） | 398/0 | 一致 |
| 全量第 2 轮 | **93 + 305 = 398 通过 / 0 失败** | 亲跑 ×2 | 一致 |
| Sem 域（`--filter FullyQualifiedName~Sem`）×3 | Windows.Tests **116/0** ×3（另 Core.Tests 同前缀 5/0——声明数字 116 按 Windows.Tests 口径成立） | 116/0 ×3 | 一致 |
| 13 新用例单独跑（`--filter FullyQualifiedName~SemExecutionBootstrap`） | **13/0**（SemExecutionBootstrapTests 12 + SemExecutionBootstrapLoopTests 1） | 13 全绿 | 一致 |
| coordinator 既有测试单独跑 | 4/0 | — | 绿 |
| **基线对照**（临时 worktree @ `b5d9a2d` 亲跑全量） | **93 + 292 = 385 通过 / 0 失败** | 基线 385/0 | 一致（305−292 = +13，恰为新用例数） |

环境记录：dotnet SDK 11.0.100 / net10.0-windows；评审对象 worktree 全程只读（门禁经 `--no-build` 与对象内构建产物执行，`git status` 复核 clean）；基线对照临时 worktree `D:\review154-wpc-baseline` 已删除复原（`git worktree list` 复核）。

## 9. 要点 7：边界核证——**通过**

- **15 文件面精确吻合**（§2 表）；实现仓单仓零越界；dev-ai-om/sem/ai-pm 零改动。
- **TB-013 断言核验**：launch 用例断言 journal 全文无票值无凭据值；inbox 用例断言密文无票值；loop 用例断言 observation 通道无 prompt body 无票值；argv 断言无票值无凭据值无 prompt body。四通道全覆盖。
- **遗留路径零破坏**：legacy（无票）delivery 在 coordinator 直达跳过（`Skipped`，零行为变化测试：无 redeem/无 launch/无 fact/无 config/无 journal，duplicate poll 再验零动作）；操作员发起路径 `RegisterSemBoundDeliveryAsync` 原样保留；coordinator 仅对 `Accepted` 处置触发 launch（duplicate 不触发，双重防护叠加 journal 终态）。
- **ReconcilePendingAsync** 对 inbox 全量 receipted 记录迭代但 legacy 记录（无票）continue 跳过——legacy 零卷入。
- **SEM-INTEGRATION §10** 亲读：六条记录（T-3 模板权威/launch 件/supervision/退出缺口修复明示「pre-existing gap」/错误分型 registered choice/TB-013）与实现一致，中心权威归属声明在位。

## 10. 发现清单（全量）

**条件：无。**

**观察项（不阻断，登记即可）**：

- **O-1（死代码，化妆品级）**：`SemExecutionBootstrapLauncher.RunChainAsync` 行 324 `var reference = …` 未使用；`RunChainAsync` 的 `journalState` 参数未被引用（入口已按 journal 状态分流）。下次触碰顺手清理即可。
- **O-2（暂态重试节奏）**：mode/desktop-policy 类准入暂态（如 Supervisor 处于 UserSupervised）将随 poll 迭代无限重试 admission（无独立退避）；诚实（零伪报零重兑）且 v1 可接受，若长期驻留可考虑登记重试计数或操作员提示面。
- **O-3（redeemed 崩溃窗口的保守分类）**：crash 落在 redeem 成功后、config 写完成前时，凭据实际可能已写/未写 config，恢复路径一律终局失败（memory-only 不可恢复口径）——保守诚实方向正确（绝不重兑、绝不伪 launched），残差仅是本可 launch 的执行转操作员对账，v1 接受。
- **O-4（Sem 域口径注记）**：`FullyQualifiedName~Sem` 过滤在 Core.Tests 另匹配 5 例（评审亲跑 5/0），声明「Sem 域 116/0」按 Windows.Tests 口径成立；登记精确口径供后续门禁对账。

## 11. 验收建议

1. 控制会话按既定流程合并 `feat/execution-launch` @ `c02d9a6` 至 window-runner main（ff）；本评审无退回项。
2. O-1…O-4 登记即可，不阻断 Owner 验收。
3. 真机端到端演练归任务档既定验收阶段（本评审范围外，与 WP-B 评审口径一致）。
4. 提醒既有钩子（WP-B 评审已登记，本评审维持）：中心记录 additive 修订（credential/DeliveryOffer 成员收编）先于 WP-A 凭据供给启用——WP-C 消费侧已按 `7f1e5c0` wire 实现，不新增该待办。

## 12. 评审过程与环境记录

- 实现仓全程只读：代码经 worktree 只读检视；门禁在评审对象 worktree（`--no-build` 为主）与临时基线 worktree 亲跑；`git status` 前后复核 clean。
- 证据日志（仓外临时路径）：build `/d/review154-wpc-build.log`；全量第 1 轮 `/d/review154-wpc-test1.log`（第 2 轮/Sem 域/单用例/基线数字见 §8 表）。
- 共享检出并发披露：评审期间 dev-ai-om origin/main 由 `c7ee8802` 起持续有控制会话活跃推入风险——推送前已再次 fetch 复核；PLATFORM-001 blob `67c5081c` 全程不变。`D:\projects\smark-sem` 检出工作树陈旧（`981c56a`），本评审全部经 `git show origin/main:` 读权威 blob（`7f1e5c0`），未触碰该检出。
- 本评审加载的既往审计轨迹：DEV-REVIEW-154-WPB（§12 整改轮确认 + 跨工包口径钉定）+ DEV-决策-027 + DEV-TASK-154 任务档 Status log；未发现其他 window-runner 侧相关未闭合审计项。
