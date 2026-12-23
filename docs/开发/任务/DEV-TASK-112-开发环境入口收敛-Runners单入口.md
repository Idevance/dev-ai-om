# DEV-TASK-112 — 开发环境入口收敛：Runners 单入口（设备/执行器退役）

- Task ID: `DEV-TASK-112`
- Goal: —（前端 IA 收敛；Owner 2026-12-21 SEM 运维台验收轮延伸裁决）
- Type: `IMPLEMENTATION + VALIDATION`（前端）
- Status: **In Review**（实施交付于分支，待 Owner 合并指令）
- Authorization: Owner 2026-12-21「要用 Runners。这样比较容易了解。……先同步然后开始实施」——方向裁决（三入口收敛到 Runners）+ 实施指令（083/089/090/105 先例：控制会话直接执行）
- Last Updated: `2026-12-21`
- Owner: Idevance Owner / Project Control Session
- Execution Links: [ai-pm-frontend feat/devenv-runners-consolidation @ `bd8f6a7`](https://github.com/Idevance/ai-pm-frontend/tree/feat/devenv-runners-consolidation)（12 文件 +52/−899；基线 main `7592869`）
- Result Directory: `result/DEV-TASK-112/` — 走查证据产生时创建
- Related: TB-015（Runners 详情路由已在位，同规则）；DEV-TASK-091/092（SEM 运维台=SEM 域，本任务不触及）；NAV-0303（执行器占位禁令）
- Source baseline: `Idevance/ai-pm-frontend` `origin/main` `7592869`（2026-12-21 实核，含 105 详情路由）

## 1. Objective

环境→开发环境的三入口（设备 / 执行器占位 / Runners）收敛为**单入口 Runners**。现状经代码核验为「一套数据三个入口」：设备页（BootstrapView）与项目设置 Runners 页消费同一 pm-api `/v1/pm/devices*`，执行器为空占位（NAV-0303）。Owner 裁决采用 Runners 命名/页面作为唯一管理面（理由：命名更易理解）。

## 2. Scope

- 菜单：环境组 = 单条目 **Runners**（`/project/settings/runners`，manualRoute）；移除设备/执行器子项与 devenv 父项；标签值统一为 "Runners"。
- 路由：`/project/settings/runners`(+`/:deviceId`) 保留不动；`/project/settings/devenv`、`/devenv/devices`、`/devenv/executors` 及旧 `/project/devenv` 全部兼容重定向到 `/project/settings/runners`；BootstrapView（设备页）与 Executors 占位路由退役（视图+测试删除）。
- 能力不丢失核对（三能力在 Runners 面全部在位）：列表 = SettingsProjectRunnersView；登记 = DeviceWizardDialog（三步向导 → `registerDevice`）；生命周期操作 = SettingsProjectRunnerDetailView（bind/unbind/revoke/凭据签发 + 健康/就绪 + 安装提示）。
- i18n：退役页面专用键清理（`s01.devenv.*` 仅 BootstrapView 使用）；标签键同步。
- 测试同步：navigation / SideNav / router / PlaceholderView 测试按新 IA 更新。

## 3. Non-goals

- 不改 `devices.ts` API 契约与 pm-api；不动 SEM 运维台、协议 IVP-SEM-OPS-001 与 SEM 域边界（TB-013/TB-007）。
- 不做执行器（Executor）域定义——NAV-0303 挂账继续，本任务仅按裁决移除其菜单占位（如实记录，不视为 Executor 域已裁决）。
- 不改 DeviceWizardDialog / Runner 详情页行为本体。
- 不部署；随下一轮 alpha 管道镜像上线（092 验收轮浏览器复核）。

## 4. Inputs and constraints

- `ai-pm-frontend` @ `7592869`：`src/router/navigation.ts`（environmentGroup）、`src/router/index.ts`（devenv 手工段 + 旧路径重定向）、`src/views/project/devenv/BootstrapView.vue`（+test）、`src/views/project/settings/SettingsProjectRunnersView.vue`（+test）、`src/views/project/settings/SettingsProjectRunnerDetailView.vue`。
- 门禁同仓惯例（eslint 0 警告 / vitest / vue-tsc / build / 隔离 LF prettier）；禁止 `git add -A`。

## 5. Deliverables

1. 菜单/路由收敛实现 + 退役清理 + i18n 同步（含测试）。
2. 门禁证据；base..HEAD diff 清单。
3. 本地 fixture 浏览器走查（菜单渲染 / 旧路径重定向 / Runners→详情 / 登记向导），证据归档 `result/DEV-TASK-112/`。

## 6. Verification baseline

- Source baseline: `origin/main` `7592869`（2026-12-21 实核；激活时执行方复核前移）。
- Behavior baseline: 三能力（列表/登记/操作）在 Runners 面在位为本任务前提（已核验）；devenv 旧路径需保持可达（重定向）。
- Coverage: 正常路径（菜单→Runners→详情；登记向导打开）；兼容路径（devenv 三旧路径 + /project/devenv 重定向）；回归（路由表无重复路径守卫、SideNav 激活态、占位页测试夹具换轨）；构建检查全套。
- Exit criteria: §7 全满足；残留在显式非目标内。

## 7. Acceptance criteria

- [x] A1 菜单：环境组单条目 Runners；无设备/执行器子项；SideNav 渲染与激活态正确。——单元测试 + 浏览器 DOM 快照（环境组仅 Runners 链接）
- [x] A2 路由：runners(+/:deviceId) 原样；devenv 全部旧路径兼容重定向；BootstrapView/Executors 占位路由退役。——测试 + 浏览器（devenv/devices → /project/settings/runners 实跳）
- [x] A3 能力不丢失：列表/登记（registerDevice 向导）/生命周期操作三面可达；无功能净损失。——浏览器走查：设备卡→详情（绑定/凭据区在位）、添加设备→三步向导打开
- [x] A4 测试与门禁全绿：vitest 全量 **1624/1624**（−3 = BootstrapView 测试退役）/ eslint 0 警告 / vue-tsc / build / check:i18n / 隔离 LF prettier（8 变更文件）；diff 恰 12 文件无无关混入。
- [x] A5 浏览器走查 + 证据归档 `result/DEV-TASK-112/`（本地 pm-api devices/projects fixture，未入仓）。

## 8. Dependencies and risks

- Dependencies: 105 已合并（TB-015 详情路由在位）。无未满足前置。
- Risks: 执行器域定义仍挂账（NAV-0303），移除占位菜单不改变其未裁决状态——若未来 Executor 域定案，属新设计任务。

## 9. Authorization boundary

- Authorized actions: `ai-pm-frontend` 内菜单/路由/i18n/测试改动与 BootstrapView 退役；分支 `feat/devenv-runners-consolidation`。
- Prohibited actions: pm-api/devices.ts 契约、SEM 域、部署发布；合并须 Owner 批准；禁止 `git add -A`；不碰 10.1.1.20。
- Authorization source: Owner 2026-12-21 消息裁决与实施指令（本契约状态日志）。
- Stop conditions: 收敛中发现 Runners 面缺 BootstrapView 独有能力（与 §2 核验结论冲突）→ 停下报 Owner。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-21 | 控制会话 | 契约登记 + Owner 同消息激活（Proposed → In Progress） | 本文件；dev-ai-om main 提交 |
| 2026-12-21 | 控制会话 | 实施 + 门禁 + A5 走查 → 分支推送 | ai-pm-frontend `feat/devenv-runners-consolidation` @ `bd8f6a7`（origin） |

## 11. Status log

- 2026-12-21: Created as **Proposed**，Owner 同消息裁决「要用 Runners（命名更易理解）」+「先同步然后开始实施」→ 激活为 **In Progress**。两仓已先同步（dev-ai-om `7c036b2a`；ai-pm-frontend main == origin/main `7592869`，即 sess_72d18c2a 会话的 105 合并/部署/清理后状态）。
- 2026-12-21: **交付（Proposed → In Progress → In Review）**——分支 `feat/devenv-runners-consolidation` @ `bd8f6a7` 推 origin（12 文件 +52/−899：菜单/路由收敛、BootstrapView+测试+`s01.devenv.*` i18n 退役、4 个测试文件同步）。门禁：eslint 0 警告 / vitest 全量 **1624/1624** / vue-tsc / build / check:i18n / 隔离 LF prettier 全绿；diff 恰 12 文件。A5 本地 fixture 浏览器走查（pm-api devices+projects mock，未入仓）：devenv/devices 旧路径实跳重定向 → Runners 页（设备卡/指标/筛选）→ 卡片进详情（绑定/凭据区）→ 添加设备三步向导打开；菜单环境组仅 Runners 单链接；截图 3 张归档 `result/DEV-TASK-112/`。**待 Owner 合并指令**（合并后随下一轮 alpha 管道镜像上线）。
- 2026-12-21: **任务号重编**——共享检出并发会话已占用 DEV-TASK-111（HCI-01 Goal-chat 实现前架构设计，主线在册），与本任务同号冲突；实现分支/提交不受影响（`bd8f6a7`），本契约与证据归档重编号为 **DEV-TASK-112**（走查截图曾误写入对方 result 目录，已移出，对方文件未动）。
- 2026-12-21: **Owner 叫停合并推送，改「本地先看」**——合并指令执行中止于推送前（本地 main 上未推送的合并提交已撤回，origin/main 全程未动，分支 `bd8f6a7` 完好）。Owner 选择先在本地开发服务器查看再定合并；8848 dev server 已按分支检出重启（fixture 数据链：vite `/api` 代理 → 本机 pm-api mock，未入仓 tmp/）。合并窗口保持开放：Owner 查看后下达合并指令即执行（分支镜像部署 10.1.1.20 亦为可选项，083 先例口径）。
- 2026-12-23: **合并闭环（In Review → Completed）**——并发会话按 Owner IA 裁决将本分支合并入 ai-pm-frontend main：merge `d3ae5f0`（同一合并另含仓库管理/SSH 私钥迁入产品域，属该会话记录范围）。main 后续演进：Runners 页内 Drawer 已按 Owner 2026-12-23 反馈改为路由详情页（TB-015 推广至 Runners 侧）、品牌文案 Idevance 统一、本地开发切内置 mock 模式（c39ad08）。分支 `feat/devenv-runners-consolidation` 合并后仍留存（本地+远端，未清理）。部署随 alpha 管道另行推进，非本任务义务。
