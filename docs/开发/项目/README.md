# Managed Projects

本目录登记 DEV-GOAL-001 下需要持续协同的关联项目。这里记录的是 AI-PM 自身开发管理视角中的项目关系，不会自动创建 AI-PM 运行时的 Project/Product 实体，也不代表已连接、授权或验证了对应仓库。

## Projects

| Project | Purpose | Repositories | Discovery Task |
|---|---|---|---|
| [SEM](sem.md) | 执行基础设施与执行消息/调度权威（协议关系见 [SEM 通信协议概览](../../架构/SEM-通信-协议-概览.md)） | luqizheng/smark-sem | [DEV-TASK-002](../任务/DEV-TASK-002-sem-集成-发现.md) |
| [Runner](运行器.md) | Windows / Linux 执行端（一个 Project，两个仓库） | luqizheng/smark-window-runner, luqizheng/smark-linux-runner | [DEV-TASK-003](../任务/DEV-TASK-003-运行器-集成-发现.md) |
| [Artifact](制品.md) | 通用 Artifact 存储、版本和引用服务 | luqizheng/smark-artifact-service | [DEV-TASK-004](../任务/DEV-TASK-004-制品-集成-发现.md) |
| [LMMS](LMMS.md) | AI-PM 使用的 LMMS SDK / 服务集成 | luqizheng/lmms | [DEV-TASK-005](../任务/DEV-TASK-005-LMMS-集成-发现.md) |
| [MCP](MCP.md) | 外部 Harness / Agent 接入与工具执行边界 | luqizheng/smark-mcp | [DEV-TASK-006](../任务/DEV-TASK-006-MCP-集成-发现.md) |

## Repository Registry

| Repository | Role | Default branch / visibility |
|---|---|---|
| [ai-pm](https://github.com/Idevance/ai-pm) | AI-PM backend：API、业务逻辑、数据库与服务端运行时 | master / public |
| [ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend) | AI-PM 独立 Web 前端：Vue 应用、页面与前端构建/测试；与后端分仓库、同属 AI-PM。**唯一主线开发前端**（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)；HCI-01 具体 Owner 决策见 [DEV-决策-032](../决策/DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md)，2026-12-27）；HCI-01 V0.4 Vue 3 前端实现任务 [DEV-TASK-177](../任务/DEV-TASK-177-HCI-01-V0.4-Goal-chat-Vue3前端实现.md) 已于 2026-12-29 获 Owner 授权，当前 **In Progress**（执行状态与授权边界见任务正文及 [Issue #71](https://github.com/Idevance/dev-ai-om/issues/71)；条件验收记录见 [Owner Conditional Acceptance](../../result/DEV-TASK-177/OWNER-CONDITIONAL-ACCEPTANCE-2026-12-29.md)） | main / private |
| [frontend](https://github.com/Idevance/frontend) | **项目线已暂停**（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)，2026-12-27）：AI-PM 下一代独立 Web 前端（React + TypeScript）；[项目说明](frontend-react.md)；已交付 App Shell / IAM 认证 / Button（PR #7/#8/#9 MERGED）与 PR #11（OPEN 待处置）；恢复/处置归 Owner 决定 | main / private |
| [smark-sem](https://github.com/luqizheng/smark-sem) | SEM 服务与协议 | main / public |
| [smark-window-runner](https://github.com/luqizheng/smark-window-runner) | Windows Runner | main / private |
| [smark-linux-runner](https://github.com/luqizheng/smark-linux-runner) | Linux Runner | main / private |
| [smark-artifact-service](https://github.com/luqizheng/smark-artifact-service) | Artifact Service | main / public |
| [lmms](https://github.com/luqizheng/lmms) | LMMS SDK / service | main / public |
| [smark-mcp](https://github.com/luqizheng/smark-mcp) | MCP server 与 AI-PM 工具集成 | main / private |

GitHub 元数据已于 2026-12-12 再次核验：`Idevance/ai-pm` 的迁移基线为 `d01825638e0f21520191ca31239a2a37263ba281`；ADR-IDE-002 合并提交为 `af83ff6fb291edd4c8924f75810e68bd79d57b8c`，随后前端源码清理 PR #60 已合并，当前 `master` 为 `515e2d1c30dd61e7642d45058529b6fb6e503d34`；私有仓库 `Idevance/ai-pm-frontend` 的 `main` 为 `ea4939730d84f3423b9d9652210f0b8ba1698d73`。前端仓库包含历史迁移 tip `66425e7a0539f6bc637e80b3459ab78af861d821` 及 3 个整改提交；296 个相关历史提交 1:1 映射、9 个迁移整理提交、F-1～F-4 整改及证据见 [DEV-TASK-053 result archive](../../../result/DEV-TASK-053/README.md)。第三轮 F-4 独立复审建议 PASS（r4：RUN1/RUN2 exit 0、RUN3 exit 1、Git fatal exit 2、直接测试 10/10）；ADR-IDE-002 内容审查无阻塞，PR #59 已 squash merge（`af83ff6fb291edd4c8924f75810e68bd79d57b8c`），仅 supersede ADR-IDE-001 D2。迁移执行期间源仓 `ai-frontend/` 保持未改动；迁移验收后，源仓清理已由独立 PR #60 完成（删除旧 `ai-frontend/`、前端专属脚本/配置及旧前端 CI workflow，共 1,236 个文件、214,557 行）。当前边界：`ai-pm` 仅维护后端/API/业务逻辑/数据库/服务端运行时；`ai-pm-frontend` 独立维护 Vue 应用及前端工具链。DEV-TASK-053 迁移任务已 Completed；清理结果见 [frontend separation follow-up](../报告/AI-PM-前端-分离-后续-2026-12-12.md)。Frontend CI 在独立前端仓库仍保持暂停；发布、包发布、部署及生产路由/密钥/权限变更仍需独立授权。
