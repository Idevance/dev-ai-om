# DEV-REVIEW-140 — Runner 自动更新实现（DEV-TASK-134）独立评审请求

- Review ID: `DEV-REVIEW-140`
- Type: **Independent implementation review（独立实现/代码评审，跨三仓）**
- Status: **评审闭环（2026-12-24）**——独立评审 **CHANGESREQUIRED**（0 BLOCKER / 4 MAJOR / 6 MINOR，报告 blob `731d7076`）→ 修复轮（三仓 tip window `508cd90` / linux `1d76931` / frontend `7cecf13`）→ 原评审者定向复核**通过**（12/12 项 CLOSED，报告 blob `c0cf11de` @ `2d3e2633`），达 Owner 验收质量；**Owner 验收待执行**；本文档不是评审结论，结论见报告
- Parent Task: [DEV-TASK-134 — Runner 自动更新实现（Windows / Linux）](../任务/DEV-TASK-134-Runner-自动更新实现-Windows-Linux.md)
- 评审目标（三仓分支，提交钉定；当前本地 worktree，推送后 blob/commit 不变）：
  - `Idevance/smark-window-runner` 分支 `feat/dev-task-134-runner-self-update` @ **`e252aaf`**（基线 main `e18a8bc`）
  - `Idevance/smark-linux-runner` 同名分支 @ **`7a2a563`**（基线 main `6bfcb6b`）
  - `Idevance/ai-pm-frontend` 分支 `feat/dev-task-134-runner-manifest-020` @ **`49098e8`**（T-134 manifest 0.2.0 生成端）+ **`5c2c259`**（@digua→@idevance 迁移插单，52 文件零行为变更，基线 origin/main `a898228`）
- 执行事实基线（执行者交付声明）：Windows.Tests 222/222（1 例 Core.Tests 预存抖动基线复跑同败）；Linux 容器 213/0 + clippy -D warnings 干净；前端 spec 18/18 + semops/shell 99 例全绿 + vue-tsc 0 error（全量 1593/1595，2 例为 ops-client 未构建已定位、构建后 99/99；2 例 ECONNREFUSED :3000 预存噪声）；实现期修复 2 真 bug（probe 探针 .probe 后缀/drain 回执闭包）；O-5=drain 告警阈值 10 分钟配置化、O-10=install_dir 可配置+D4-3 fail-closed 实测（部署侧归属留 Owner）；偏差两项（O-9 wire 上报挂协议增量/Postpone UI 未接线）
- 请求评审方：**真正独立的评审代理——不得为实现者或其参与者；同会话自审不构成合格独立评审**

## 1. 评审目标

判定三仓实现是否：忠实于已批准设计候选 r1（blob `d02f21d5`，八域+M/m/n 处置+R-1…R-5 随行）与 [IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md) Approved 0.2.0（生成端义务/§5.5 可观察行为/§5.6 schema）；drain 硬门/防降级/回滚/身份保持逐项落地且可测试验证；插单提交 `5c2c259` 零行为变更声明属实；验证声明可复现。这是**代码评审 + 本地测试复跑**。

## 2. 强制评审输入（实读并钉住）

1. [Runner 自动更新设计候选（已批准）](../../认知/Runner-自动更新-设计-候选-2026-12-24.md)（当前 HEAD blob；r1 基线 `d02f21d5` + R-1/R-5 落字版）——八域/M-1…M-5 处置位置/R-1…R-5
2. [IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md) **Approved 0.2.0**——§4.2 生成端义务（buildNumber git 历史基准+CI 复验）/§5.2 字段与 version 角色声明/§5.3 版本化路径/§5.5 Runner 消费方可观察行为（防降级两规则+失败安全+旧 manifest fail-closed）/§5.6 schema/§9 一致性测试
3. [IVP-SEM-RUNNER-DATA-001](../../../protocol/IVP-SEM-RUNNER-DATA-001.md) Approved 1.1.0——draining/accepting_work 心跳旗标语义（drain 硬门的协议机制）
4. [DEV-决策-包-007](../决策/DEV-决策-包-007-ws0-负责人-解析.md)（生命周期授权先例）· [DEV-TASK-113](../任务/DEV-TASK-113-sem-runner-loops.md)（resident loop 现状）
5. [DEV-REVIEW-132 评审+定向复核报告](../../result/DEV-TASK-132/)（残余 R-1…R-5 随行处置核对——R-1/R-5 已由控制会话落字、R-2/R-3/R-4 实现侧处置声明核对）
6. [DEV-TASK-134 任务契约](../任务/DEV-TASK-134-Runner-自动更新实现-Windows-Linux.md) + [result/DEV-TASK-134 归档](../../../result/DEV-TASK-134/)（如已建）
7. ai-pm-frontend：manifest 0.2.0 相关既有实现（sync 脚本/semops Runners 面板）与 @idevance 迁移前基线 `a898228`

## 3. 评审问题

### A. 设计忠实性（最高优先）
- 八域逐项落地核对：drain 硬门（update-pending 心跳 `draining=true`/`accepting_work=false` 立即发送+保持 poll+状态式槽清空+queued_for_drain 告警绝不杀执行）；防降级（lastAppliedBuildNumber 达 Running 健康后写入/回滚例外/防循环闸/含相等拒绝）；Windows rename-swap（看门狗注册前置步骤 2/自检 SHA 失配分支清 state+.prev/谓词不依赖 `Local\` Mutex/任务钉交互用户）；Linux 退出码 42+systemd/D4-3 五写面 fail-closed/制品名↔安装名映射；身份保持（更新全路径零触碰身份存储/enrollment）。
- 有无静默偏离（偏差必须登记——对照交付声明两项偏差的完整性）。

### B. 生成端（ai-pm-frontend `49098e8`）
- sync 脚本 buildNumber 严格递增（git 历史基准）+ CI 复验 + `v/<buildNumber>/` 双写 + §5.6 schema 校验——对照 DIST-001 §4.2/§5.3 义务逐项。
- 插单 `5c2c259`：零行为变更声明核验（diff 仅包名/imports/docs；版本 1.8.1 不变；ops-client 未动语义）。

### C. 测试真实性
- 复跑声明核对：window-runner Windows.Tests 222/222（本地复跑可行则跑；不可行核 CI）；linux-runner 容器 213/0；前端 spec+semops。
- 防降级/回滚/drain/身份保持用例断言锚正确（对照设计域 2.4/域 3 可机械验证条款与 DIST-001 §5.5）。
- 2 个实现期修复 bug 的回归测试是否存在（probe 后缀/drain 回执）。

### D. R-1…R-5 与偏差处置
- R-1/R-5 设计落字后的实现一致性；R-2（看门狗恢复 no-op 守卫）/R-3（StartLimit 按 6 演算）/R-4（防降级口径）实现核对。
- 偏差两项（O-9 wire 上报挂协议增量/Postpone UI 未接线）评估：与设计域 8 集成点声明一致性、Postpone 未接线的影响面披露。

### E. 工程纪律
- 三仓分支基线干净（e18a8bc/6bfcb6b/a898228）；提交范围仅本任务文件；@idevance 迁移对主检出零影响声明；登记仓回填一致。

## 4. 输出要求

- 报告写入 `result/DEV-TASK-134/DEV-REVIEW-140-实现独立评审-<日期>.md`（中文）：头部独立性自述 + 输入 blob/commit 清单 + 逐问题结论（A–E）+ 发现表（BLOCKER/MAJOR/MINOR，附文件/行级引用与处置）+ 偏差两项表态 + 插单提交表态 + Owner 待裁项单列（O-10 部署侧归属等）+ 总体结论（**ACCEPT / ACCEPT WITH CHANGES / CHANGESREQUIRED**）+ 是否达 Owner 验收质量声明。
- 在 `result/DEV-TASK-134/`（如无 README 则建立）追加索引行。

## 5. 范围与授权边界

- 纯评审 + 本地只读复跑；不授权修复/合并/推送/部署；PASS 不构成 Owner 验收。

## 6. 状态日志

- 2026-12-24: 评审请求由控制会话随实现交付登记（分支本地未推送，推送授权待 Owner）。Actor：控制会话。
- 2026-12-24: 三仓分支经 Owner 授权推送；独立评审代理（非作者全新会话）执行完毕：**CHANGESREQUIRED**（0 BLOCKER / 4 MAJOR：W-1 看门狗健康谓词静默收窄 / L-1 锁目录配置缺位 / F-1 `--verify` 基准恒败 + CI 闸门缺位 / L-2 Linux 零触碰断言缺失；6 MINOR）。报告 [DEV-REVIEW-140-实现独立评审-2026-12-24.md](../../../result/DEV-TASK-134/DEV-REVIEW-140-实现独立评审-2026-12-24.md)（blob `731d7076`）。Actor：独立评审代理；记录：控制会话。
- 2026-12-24: 修复轮交付（window `f030ad0`→`508cd90` / linux `1d76931` / frontend `7cecf13`）→ 原评审代理同会话定向复核：**通过**（4 MAJOR + 6 MINOR + 偏差②补记 + 登记仓侧 m-4 共 12/12 项 CLOSED；门禁全部本地复跑复现 229/229、222/0 + clippy、21/21、1664/1664、musl 独立复建；越界零违规；达 Owner 验收质量）。报告 [DEV-REVIEW-140-定向复核-2026-12-24.md](../../../result/DEV-TASK-134/DEV-REVIEW-140-定向复核-2026-12-24.md)（blob `c0cf11de` @ `2d3e2633`）。Actor：原评审代理；记录：控制会话。
