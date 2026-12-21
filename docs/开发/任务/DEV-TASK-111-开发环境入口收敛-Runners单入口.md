# DEV-TASK-111 — 开发环境入口收敛：Runners 单入口（设备/执行器退役）

- Task ID: `DEV-TASK-111`
- Goal: —（前端 IA 收敛；Owner 2026-12-21 SEM 运维台验收轮延伸裁决）
- Type: `IMPLEMENTATION + VALIDATION`（前端）
- Status: **In Progress**（Owner 同消息激活）
- Authorization: Owner 2026-12-21「要用 Runners。这样比较容易了解。……先同步然后开始实施」——方向裁决（三入口收敛到 Runners）+ 实施指令（083/089/090/105 先例：控制会话直接执行）
- Last Updated: `2026-12-21`
- Owner: Idevance Owner / Project Control Session
- Execution Links: 分支 `feat/devenv-runners-consolidation`（实施后补 SHA）
- Result Directory: `result/DEV-TASK-111/` — 走查证据产生时创建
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
3. 本地 fixture 浏览器走查（菜单渲染 / 旧路径重定向 / Runners→详情 / 登记向导），证据归档 `result/DEV-TASK-111/`。

## 6. Verification baseline

- Source baseline: `origin/main` `7592869`（2026-12-21 实核；激活时执行方复核前移）。
- Behavior baseline: 三能力（列表/登记/操作）在 Runners 面在位为本任务前提（已核验）；devenv 旧路径需保持可达（重定向）。
- Coverage: 正常路径（菜单→Runners→详情；登记向导打开）；兼容路径（devenv 三旧路径 + /project/devenv 重定向）；回归（路由表无重复路径守卫、SideNav 激活态、占位页测试夹具换轨）；构建检查全套。
- Exit criteria: §7 全满足；残留在显式非目标内。

## 7. Acceptance criteria

- [ ] A1 菜单：环境组单条目 Runners；无设备/执行器子项；SideNav 渲染与激活态正确。
- [ ] A2 路由：runners(+/:deviceId) 原样；devenv 全部旧路径兼容重定向；BootstrapView/Executors 占位路由退役。
- [ ] A3 能力不丢失：列表/登记（registerDevice 向导）/生命周期操作三面可达；无功能净损失。
- [ ] A4 测试与门禁全绿（更新后 vitest 全量 / eslint / vue-tsc / build / 隔离 LF prettier）；diff 无无关混入。
- [ ] A5 浏览器走查 + 证据归档 `result/DEV-TASK-111/`。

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

## 11. Status log

- 2026-12-21: Created as **Proposed**，Owner 同消息裁决「要用 Runners（命名更易理解）」+「先同步然后开始实施」→ 激活为 **In Progress**。两仓已先同步（dev-ai-om `7c036b2a`；ai-pm-frontend main == origin/main `7592869`，即 sess_72d18c2a 会话的 105 合并/部署/清理后状态）。
