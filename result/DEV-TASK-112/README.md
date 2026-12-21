# DEV-TASK-112 结果归档 — 开发环境入口收敛：Runners 单入口

- 创建：2026-12-21
- 来源仓库：`Idevance/ai-pm-frontend`；分支 `feat/devenv-runners-consolidation` @ `bd8f6a7`（基线 main `7592869`）；**未合并**——待 Owner 合并指令
- 任务契约：[docs/开发/任务/DEV-TASK-112-开发环境入口收敛-Runners单入口.md](../../docs/开发/任务/DEV-TASK-112-开发环境入口收敛-Runners单入口.md)
- 编号说明：本任务原登记为 DEV-TASK-111，因并发会话同号占用（HCI-01 实现前架构设计）重编号为 112；实现分支/提交不受影响
- 验证状态：门禁（eslint / vitest 1624·1624 / vue-tsc / build / check:i18n / 隔离 LF prettier）在实施提交全绿；A5 走查为**本地 fixture 形态**（Node mock pm-api `/v1/pm/projects`+`/v1/pm/devices`，脚本未入仓）

## 材料

| 材料 | 用途 | 创建日期 | 来源 | 验证状态 |
|---|---|---|---|---|
| a5-walkthrough-runner-detail.png | A5 走查：Runner 详情页（就绪横幅 + 健康五检 + 项目绑定/凭据） | 2026-12-21 | 本地 vite dev `@bd8f6a7` + fixture | 已核（对应契约 A3） |
| a5-walkthrough-runners-wizard.png | A5 走查：添加执行环境三步向导（第 1/3 步平台 + AI 工具选择） | 2026-12-21 | 同上 | 已核（对应契约 A3） |
| a5-walkthrough-runners-list-menu.png | A5 走查：Runners 列表页（指标/筛选/设备卡） | 2026-12-21 | 同上 | 已核（对应契约 A2/A3） |

## 走查覆盖（文本记录）

1. 旧路径 `/project/settings/devenv/devices` 实跳重定向 → `/project/settings/runners`（兼容保留）。
2. 主导航环境组仅 **Runners** 单链接（DOM 快照证据），无设备/执行器子项。
3. Runners 列表：指标三件套、状态/系统筛选、设备卡（含就绪阶段链）。
4. 设备卡 → 详情路由 `/project/settings/runners/:deviceId`：绑定与凭据操作区在位。
5. 「添加设备」→ 三步登记向导（平台 → 安装引导 → 注册登记）正常打开。
