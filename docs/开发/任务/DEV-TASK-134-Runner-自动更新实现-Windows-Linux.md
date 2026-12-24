# DEV-TASK-134 — Runner 自动更新实现（Windows / Linux）

- Task ID: `DEV-TASK-134`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION`
- Status: **In Review**（实现交付 2026-12-24：三仓 worktree 分支**未推送**（推送待 Owner 授权）；Windows.Tests 222/222、Linux 容器 213/0、前端 spec+semops 全绿/vue-tsc 0 error；O-5/O-10 定案；R-1…R-5 处置完毕（R-1/R-5 控制会话已落字）；偏差两项登记；待独立评审 + Owner 验收）
- Authorization: **Authorized（实现，window-runner / linux-runner / ai-pm-frontend 三仓内）**——依据 = Owner 批准的设计候选（blob `d02f21d5`）+ [IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md) **Approved 0.2.0**；生产部署/发布操作另行授权
- Last Updated: `2026-12-24`
- Owner: Idevance 项目 Owner
- Execution Links: None — 尚未派发
- Result Directory: `result/DEV-TASK-134/` — 执行归档时创建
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

## 11. Status log

- 2026-12-24: Created as **Ready**（Owner「go」批准设计后立项；派发提示词交 Owner）。Actor：控制会话。
- 2026-12-24: **Ready → In Review**——实现交付（三仓分支，未推送待 Owner 授权）；R-1/R-5 已由控制会话落字进设计候选（blob 随本提交演进）；独立评审 + Owner 验收待执行（评审范围含前端分支上的 @idevance 迁移插单提交 `5c2c259`）。Actor：实现代理；记录：控制会话。
- 2026-12-24: DEV-REVIEW-140 独立评审返回 **CHANGESREQUIRED**（4 MAJOR / 6 MINOR，无 BLOCKER）。维持 **In Review**：修复轮（W-1 按设计 m-4 主谓词恢复/ L-1 权威配置读取/F-1 verify 基准/L-2 Linux 零触碰断言 + MINOR×6）→ 定向复核 → Owner 验收。设计侧 m-4/R-3 已由控制会话有界修订落字。Actor：独立评审代理；记录：控制会话。

## 12. Completion / closure

实现经独立评审闭环 + Owner 验收后标记 Completed。
