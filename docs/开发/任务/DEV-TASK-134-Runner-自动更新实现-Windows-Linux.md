# DEV-TASK-134 — Runner 自动更新实现（Windows / Linux）

- Task ID: `DEV-TASK-134`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION`
- Status: **Completed**（Owner 2026-12-24「go」验收——六项裁决按推荐落字 §11；三仓 squash 合并：smark-window-runner main **`46e0cb3`**（自 `e18a8bc`）、smark-linux-runner main **`421727f`**（自 `6bfcb6b`）、ai-pm-frontend main **`9ce399b`**（自 `ea81507`，含 @idevance 迁移插单）；DEV-REVIEW-140 评审 + 定向复核全闭环（12/12 CLOSED）；遗留移交：UI 接线任务 / 签名任务（对外部署前）/ 前端 CI 恢复，立项节奏归 Owner）
- Authorization: **Authorized（实现，window-runner / linux-runner / ai-pm-frontend 三仓内）**——依据 = Owner 批准的设计候选（blob `d02f21d5`）+ [IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md) **Approved 0.2.0**；生产部署/发布操作另行授权
- Last Updated: `2026-12-24`
- Owner: Idevance 项目 Owner
- Execution Links: 实现代理（Owner 派发会话，2026-12-24）· 修复轮执行代理（控制会话直接启动，2026-12-24）· DEV-REVIEW-140 独立评审 + 定向复核代理
- Result Directory: `result/DEV-TASK-134/` — [已归档](../../../result/DEV-TASK-134/README.md)（独立评审 + 定向复核报告）
- Related: [设计候选（已批准）](../../认知/Runner-自动更新-设计-候选-2026-12-24.md)（blob `d02f21d5`）· [IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md)（Approved 0.2.0）· [IVP-SEM-RUNNER-DATA-001](../../../protocol/IVP-SEM-RUNNER-DATA-001.md)（Approved 1.1.0——draining/accepting_work 既有旗标）· [DEV-TASK-113](DEV-TASK-113-sem-runner-loops.md)（resident loop 现状）· [DEV-决策-包-007](DEV-决策-包-007-ws0-负责人-解析.md)（生命周期授权先例）
- Source baseline: 开工时钉住 dev-ai-om main、smark-window-runner、smark-linux-runner、ai-pm-frontend 各仓 HEAD（设计基线：window-runner `e18a8bc`、linux-runner `6bfcb6b`）

## 1. Objective

按已批准设计（八域，blob `d02f21d5`）实现 Windows/Linux Runner 自动更新：版本发现、防降级下载校验、drain 硬门、双平台替换与回滚、身份保持，以及 manifest 生成端 0.2.0 增量。完成 = 双平台实测 + 契约测试绿 + 独立评审闭环 + Owner 验收。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

开工前实读并钉 blob：①设计候选 blob `d02f21d5` 全文（八域定案 + 修订记录）；②IVP-RUNNER-DIST-001 **Approved 0.2.0**（§4.2 生成端义务/§5.2 字段/§5.3 版本化路径/§5.5 Runner 消费方可观察行为/§5.6 schema/§9 一致性测试）；③DATA-001 Approved 1.1.0（心跳旗标 draining/accepting_work 语义）；④两 runner 仓库现状实查；⑤DEV-TASK-132 评审 + 定向复核报告（残余 R-1…R-5 随行清单）。

### 2.2 实现域

1. **Windows（WPF）**：drain 硬门（update-pending 心跳旗标 + 保持 poll + 状态式槽清空 + queued_for_drain 告警）；rename-swap 序列（看门狗计划任务注册前置到步骤 2；自检 SHA 失配分支清 state/.prev；`Local\` Mutex 语义规避——谓词用进程名/路径存在性）；lastAppliedBuildNumber 语义（达 Running 确认健康后写入；回滚例外；防循环闸）。
2. **Linux（daemon）**：退出码 42 + systemd Restart 编排；D4-3 五写面前置检查 + ExecStart 一致性；制品名↔安装名映射。
3. **防降级与状态**：buildNumber 比较（含相等拒绝/已发现最大版本 fail-closed）；update_state 枚举（含 pending/回落 none）；required=true 加速不豁免 drain。
4. **manifest 生成端（ai-pm-frontend `scripts/sync-runner-downloads.mjs`）**：buildNumber 严格递增（git 历史基准）+ CI 复验；`v/<buildNumber>/` 双写；schema 校验（DIST-001 §5.6）。
5. **残余随行**：R-1…R-5 NOTE 处置；O-5（drain 告警阈值）/O-10（安装目录归属模型）实现期定案并回填设计开放清单。

### 2.3 Documentation

- 双仓实现分支 + 测试；DIST-001 §9 一致性测试落地；result/DEV-TASK-134/ 归档；任务/看板回填。

## 3. Non-goals

- 不改 SEM 服务端（update_state ops 读面呈现归 OPS-001 增量另线）；不动 enrollment/身份模型；不实现 Harness/MCP 安装（135 线）；签名验证（TBD-U1 Phase 2）；生产发布操作（发布操作者人工）。

## 4. Inputs and constraints

- **TB-016 合规**：已查目录——本任务为 132 已批准设计的实现任务，无重复覆盖。
- 约束：DIST-001 0.2.0 已批准语义不得改（增量须修订提案）；DATA-001 冻结线路不改；enrollment 身份零触碰（更新全路径）；显式路径 git add；双平台门禁按各仓 CI。

## 5. Deliverables

1. smark-window-runner 分支：Windows 自更新实现 + 测试；2. smark-linux-runner 分支：daemon 自更新实现 + 测试；3. ai-pm-frontend 分支：sync 脚本 0.2.0 扩展 + CI 复验；4. 一致性测试与实测证据（防降级/回滚/drain 各场景）；5. result 归档 + 任务/看板回填。

## 6. Verification baseline

- 各仓开工 HEAD 钉住；双平台本地测试全绿 + CI 绿；DIST-001 §9 消费校验用例全覆盖（防降级断言锚 = §5.5.2）。
- Exit criteria：独立评审（全新代理）完成；BLOCKER/MAJOR 闭环；Owner 验收。

## 7. Acceptance criteria

- [ ] 八域设计逐项落地或显式偏差说明；R-1…R-5 处置；O-5/O-10 定案回填；
- [ ] Windows 崩溃窗口逐窗终态安全实测/论证；Linux systemd 编排实测；
- [ ] 防降级/回滚/drain/身份保持用例全绿；DIST-001 §9 校验通过；
- [ ] 独立评审完成，BLOCKER/MAJOR 闭环并定向复核；
- [ ] result/DEV-TASK-134/ 归档完整；任务/看板状态同步。

## 8. Dependencies and risks

- Dependencies：DIST-001 0.2.0（Approved）；DATA-001 1.1.0 心跳旗标；133 线共享窗口冲突面（同时改 window-runner 时须协调分支基线）。
- Risks：Windows 替换窗口的平台边界行为；systemd StartLimit 时序；双会话并行改同仓的分支协调。

## 9. Authorization boundary

- Authorized：三仓内源码/测试/脚本分支交付；dev-ai-om 内任务文件/result 归档。
- Prohibited：SEM 仓改动；协议记录变更；生产部署/发布操作；真实凭据操作。
- Authorization source：Owner 2026-12-24「go」批准 132 设计与 0.2.0 修订（实现任务可立项）。
- Stop conditions：发现设计与平台现实实质冲突无法消化；需要 SEM 侧改动才能闭环（上报另线）。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-24 | 控制会话 | 任务立项（Ready；设计已批准、实现可派发）；登记索引/看板；派发提示词交 Owner | 本文件；dev-ai-om 提交 |
| 2026-12-24 | 实现代理（DEV-TASK-134 派发） | 三仓交付（**worktree 分支未推送，推送待 Owner 授权**）：smark-window-runner `feat/dev-task-134-runner-self-update` @ `e252aaf`（基线 `e18a8bc`；Windows.Tests 222/222；1 例 Core.Tests 预存抖动基线复跑同败）；smark-linux-runner 同名分支 @ `7a2a563`（基线 `6bfcb6b`；容器 213/0 + clippy -D warnings 干净）；ai-pm-frontend `feat/dev-task-134-runner-manifest-020` @ `49098e8` + `5c2c259`（spec 18/18、semops+shell 99 例全绿、vue-tsc 0 error）。实现期定案：**O-5** drain 告警阈值 10 分钟（配置化 drain_alert_secs=600，告警不杀执行）；**O-10** install_dir 可配置（默认运行镜像父目录）+ D4-3 五写面 fail-closed 实测验证（部署侧最终归属仍留 Owner）。测试暴露并修复 2 个真 bug（precheck staging 探针误指真实制品路径致 rename ENOENT → 统一 .probe 后缀；make_manager 缺心跳回执致 drain 永久等待 → 补回执闭包）。偏差登记：①update_state/runner_version wire 上报挂 O-9 协议增量（本地状态机 + diagnostics 承载，SEM 协议记录未动——与设计域8 集成点声明一致）；②Postpone UI 未接线（evaluator/PostponeStore 逻辑完整，tray 仅加 Check for updates 菜单）。插单：ai-pm-frontend 分支 `5c2c259` @digua→@idevance 迁移（6 包名+47 imports+AGENTS/docs 共 52 文件，版本 1.8.1 不变零行为变更，pnpm-lock 重建，ops-client 仅补 dist 构建；1593/1595 通过+2 例定位为 ops-client 未构建，构建后 99/99；2 例 ECONNREFUSED :3000 为预存噪声）。过程事故：批量替换曾误触 D:/projects/ai-pm 主仓 4 文件，已 git checkout 还原并核实 0 modified | 三仓分支提交；本文件 §10/§11 回填；R-1/R-5 落字见 [设计候选](../../认知/Runner-自动更新-设计-候选-2026-12-24.md) |
| 2026-12-24 | 独立评审代理（DEV-REVIEW-140，非作者全新会话） | 独立评审执行完毕：**CHANGESREQUIRED**（0 BLOCKER / 4 MAJOR / 6 MINOR）——W-1（MAJOR，window-runner）看门狗健康谓词退化为「正式名文件存在性」致 post-swap 回滚触发面静默收窄（未登记偏差）；L-1（MAJOR，linux-runner）锁目录 exe-sibling 回退不读权威配置致防循环闸非默认布局失效；F-1（MAJOR，前端）`--verify` 基准含被验提交自身恒败（已实证）+ CI paused 闸门缺位；L-2（MAJOR，linux-runner）identity 字节级零触碰断言仅 Windows 有；MINOR×6（schtasks 精度/锁损坏 fail-open/CLI 手动模式未登记/设计侧 m-4+R-3【控制会话已落字】/协议 ID 笔误/musl 证据未归档）。核对通过：测试复现全部一致（222/222、213/0、18/18、F-1 缺陷实证）、drain 硬门协议机制/防降级状态机/生成端第一道闸/插单零行为变更成立；偏差①O-9 认可、偏差②Postpone 认可但须补记影响面；**Owner 待裁**（验收时）：O-10/O-2 部署归属、O-7 runbook、W-1 修复方式、O-3/m-9 残余、推送/发布授权 | [评审结果](../../../result/DEV-TASK-134/DEV-REVIEW-140-实现独立评审-2026-12-24.md)（blob `731d7076`）；dev-ai-om main `08f7d9f0` |
| 2026-12-24 | 修复轮执行代理（控制会话按 2026-12-24 授权直接启动） | 修复轮交付（独立 worktree；135 线 `feat/install-channel` 与各主检出零触碰）：smark-window-runner `f030ad0`→`508cd90`（W-1 看门狗健康谓词恢复为**新进程存活探测**（进程名 + 镜像路径 = 正式 exe），e2e 两分支用真实 powershell.exe 跑生产脚本；m-1 fire time 整分钟向上取整 + `/SD` 钉日历日；m-2 锁损坏 fail-closed；m-3 偏差登记文档）；smark-linux-runner `1d76931`（L-1 权威锁目录单一来源 `resolve_authoritative_lock_dir`，exe-sibling 猜测删除，退化 fail-closed；L-2 identity 字节级零触碰两级断言（自检三分支 + 全管线含回滚，非默认布局）；m-2/m-3/m-6）；ai-pm-frontend `7cecf13`（F-1 `--verify` 基准排除被验提交——clean 走 `--skip=1`、dirty 走全历史，回退检测保持；4 mock 用例换 7 例真实 git 仓 e2e；CI 恢复前第二道闸由 runbook 本地步骤承接并登记恢复步骤；偏差②影响面补记；m-5 协议 ID 笔误）。测试：Windows.Tests **229/229**、linux 容器 **222/0**（4 ignored 为基线 cgroup 用例）+ clippy 干净、前端定向 **21/21** + 全量 **1664/1664**、musl release 构建证据 | 三仓分支（已推送，经 Owner 推送授权）；[修复轮交付报告](../../../result/DEV-TASK-134/DEV-TASK-134-修复轮交付报告-2026-12-24.md)（控制会话归档） |
| 2026-12-24 | 原独立评审代理（DEV-REVIEW-140 同会话定向复核） | 定向复核**通过**：4 MAJOR（W-1/L-1/F-1/L-2）+ 6 MINOR + 偏差②补记 + 登记仓侧 m-4（控制会话 `b37779a8`）共 **12/12 项 CLOSED**；门禁全部本地复跑复现（229/229、222/0 + clippy、21/21、1664/1664、musl 独立复建成功）；越界检查零违规（修复提交仅存于 134 分支、两仓 `feat/install-channel` 零触碰、DIST-001/DATA-001 协议记录零改动、实现者对登记仓零触碰）。残余 NOTE 三项不阻塞：m-6 文档 sha256 为构建机本地指纹（跨环境不可复现，验证口径 = 构建命令 + 大小量级 + ELF 类型）；三份偏差登记文档为 Draft 待 Owner 追认；CI 恢复任务为移交项。**达 Owner 验收质量** | [定向复核](../../../result/DEV-TASK-134/DEV-REVIEW-140-定向复核-2026-12-24.md)（blob `c0cf11de` @ `2d3e2633`） |

## 11. Status log

- 2026-12-24: Created as **Ready**（Owner「go」批准设计后立项；派发提示词交 Owner）。Actor：控制会话。
- 2026-12-24: **Ready → In Review**——实现交付（三仓分支，未推送待 Owner 授权）；R-1/R-5 已由控制会话落字进设计候选（blob 随本提交演进）；独立评审 + Owner 验收待执行（评审范围含前端分支上的 @idevance 迁移插单提交 `5c2c259`）。Actor：实现代理；记录：控制会话。
- 2026-12-24: DEV-REVIEW-140 独立评审返回 **CHANGESREQUIRED**（4 MAJOR / 6 MINOR，无 BLOCKER）。维持 **In Review**：修复轮（W-1 按设计 m-4 主谓词恢复/ L-1 权威配置读取/F-1 verify 基准/L-2 Linux 零触碰断言 + MINOR×6）→ 定向复核 → Owner 验收。设计侧 m-4/R-3 已由控制会话有界修订落字。Actor：独立评审代理；记录：控制会话。
- 2026-12-24: 修复轮交付 → DEV-REVIEW-140 定向复核**通过**（12/12 项 CLOSED；达 Owner 验收质量）。维持 **In Review**：**待 Owner 验收**——待裁六项：①O-10/O-2 部署侧归属（Linux 安装目录与服务账户写权限、Windows 目录 ACL）；②O-7 部署 runbook（StartLimit 按 R-3 勘误后口径 = 6 次启动尝试）；③偏差追认三项（O-9 wire 上报挂协议增量 / Postpone UI 未接线 / m-3 两项：`auto_update=false` 手动模式、Linux CLI 手动检查）并安排 UI 接线任务；④O-3/m-9 残余（签名 TBD-U1 启用前 `required=true` 自动安装放大面）；⑤F-1/DIST-001 §4.2 合规定性（CI 恢复前第二道闸由 runbook 本地步骤承接）；⑥三仓合并/发布授权。Actor：修复轮执行代理 + 原评审代理；记录：控制会话。
- 2026-12-24: **NOTE（非阻塞，既有缺陷具名）**：DEV-REVIEW-142 残余复核对 window-runner `feat/install-channel` @ `8319fbe` 复跑时具名复现一条**基线既有** flaky——`WindowRunner.Core.Tests` `SupervisorTimeoutAndJournalTests.JournalFailure_DoesNotAffectExecutionFacts`（`AppendAttempts` 期望 2 实得 1：槽位释放轮询与第二次 journal append 之间的竞态；全量 4 跑 3 失败、隔离单跑通过），在同码基点 `700c664` 与 `8319fbe` 均可复现，134 与 135 两分支均未触碰该文件。此即 134 交付声明中「1 例 Core.Tests 预存抖动（基线同败）」的具名（DEV-REVIEW-140 复跑未复现，93/93）。处置建议：随下一次触及 Core/Supervisor 的任务做稳定化（`AppendAttempts` 采样应在槽位释放谓词成立后进行，或为轮询加排序保证）；不影响 134/135 评审结论。Actor：原评审代理（观察，[报告](../../../result/DEV-TASK-135/DEV-REVIEW-142-残余复核-2026-12-24.md) §5 O-1，blob `9f8561bc`）；记录：控制会话。

## 12. Completion / closure

实现经独立评审闭环 + Owner 验收后标记 Completed。

## 13. 验收与合并记录（2026-12-24，控制会话）

- **Owner 验收（「go」）——六项裁决按推荐**：
  1. **O-10/O-2 部署归属**：安装目录归运行 Runner 的账户所有（Linux = 服务账户、Windows = 运行 Desktop Agent 的用户）；目录权限检查写入部署 runbook；不改代码（实现侧 `install_dir` 可配置 + D4-3 fail-closed 已实测）。
  2. **O-7 部署 runbook**：采纳——systemd StartLimit 按 R-3 勘误后 **6 次**启动尝试口径；musl 静态单文件排除声明经复核者独立复建证实。
  3. **偏差追认三项**（O-9 wire 上报挂协议增量 / Postpone UI 未接线 / m-3 两项：`auto_update=false` 手动模式、Linux CLI 手动检查），并同意另立 **UI 接线任务**（立项待 Owner）。
  4. **O-3/m-9 残余接受**：alpha 期间不发布 `required=true` 版本；签名任务（TBD-U1）在对外部署前立项。
  5. **F-1/DIST-001 §4.2 临时缺口接受**：前端 CI 恢复前由发布 runbook 本地步骤（`pnpm sync-runner-downloads --verify`）承接；闭合条件 = 前端 CI 恢复并插入复验步骤（恢复时点归 Owner）。
  6. **合并授权**：三仓手动 squash + SSH 推送。
- **合并执行**（临时 detached worktree，逐仓 `merge --squash`；主检出与 135 线 `feat/install-channel` 零触碰；merge worktree 已清理；**分支保留未删**）：window-runner `46e0cb3`（e18a8bc→main）、linux-runner `421727f`（6bfcb6b→main）、ai-pm-frontend `9ce399b`（ea81507→main）。
- **合并后验证**：linux-runner CI 首跑 **Format 步失败**（rustfmt 漂移 3 文件——修复轮门禁清单验证了 clippy 未验 fmt）→ fmt 修正提交 **`e22b9f5`**（纯 rustfmt，`cargo fmt --check` 本地过）→ CI 重跑 [success](https://github.com/Idevance/linux-runner/actions)（"linux" workflow 全绿）。window-runner workflow（C# Windows Desktop Agent Spike CI）不在 main push 触发——合并证据维持 DEV-REVIEW-140/定向复核本地复跑 **229/229**。前端 CI 维持有意 paused（第二道闸由 runbook 承接，见裁决 5）。**教训留痕：合并检查单 = 测试 + clippy + fmt。**
- **遗留移交**（立项待 Owner）：①UI 接线任务（Postpone/通知面/手动模式）；②签名任务（对外部署前）；③前端 CI 恢复；④Core.Tests flaky 稳定化（`JournalFailure_DoesNotAffectExecutionFacts`，随下次触及 Supervisor 域的任务）。
