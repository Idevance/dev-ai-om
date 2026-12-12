# Managed Projects

本目录登记 DEV-GOAL-001 下需要持续协同的关联项目。这里记录的是 AI-PM 自身开发管理视角中的项目关系，不会自动创建 AI-PM 运行时的 Project/Product 实体，也不代表已连接、授权或验证了对应仓库。

## Projects

| Project | Purpose | Repositories | Discovery Task |
|---|---|---|---|
| [SEM](sem.md) | 执行基础设施与执行消息/调度权威 | luqizheng/smark-sem | [DEV-TASK-002](../tasks/DEV-TASK-002-sem-integration-discovery.md) |
| [Runner](runner.md) | Windows / Linux 执行端（一个 Project，两个仓库） | luqizheng/smark-window-runner, luqizheng/smark-linux-runner | [DEV-TASK-003](../tasks/DEV-TASK-003-runner-integration-discovery.md) |
| [Artifact](artifact.md) | 通用 Artifact 存储、版本和引用服务 | luqizheng/smark-artifact-service | [DEV-TASK-004](../tasks/DEV-TASK-004-artifact-integration-discovery.md) |
| [LMMS](lmms.md) | AI-PM 使用的 LMMS SDK / 服务集成 | luqizheng/lmms | [DEV-TASK-005](../tasks/DEV-TASK-005-lmms-integration-discovery.md) |
| [MCP](mcp.md) | 外部 Harness / Agent 接入与工具执行边界 | luqizheng/smark-mcp | [DEV-TASK-006](../tasks/DEV-TASK-006-mcp-integration-discovery.md) |

## Repository Registry

| Repository | Role | Default branch / visibility |
|---|---|---|
| [ai-pm](https://github.com/Idevance/ai-pm) | AI-PM backend：API、业务逻辑、数据库与服务端运行时 | master / public |
| [ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend) | AI-PM 独立 Web 前端：Vue 应用、页面与前端构建/测试；与后端分仓库、同属 AI-PM | main / private |
| [smark-sem](https://github.com/luqizheng/smark-sem) | SEM 服务与协议 | main / public |
| [smark-window-runner](https://github.com/luqizheng/smark-window-runner) | Windows Runner | main / private |
| [smark-linux-runner](https://github.com/luqizheng/smark-linux-runner) | Linux Runner | main / private |
| [smark-artifact-service](https://github.com/luqizheng/smark-artifact-service) | Artifact Service | main / public |
| [lmms](https://github.com/luqizheng/lmms) | LMMS SDK / service | main / public |
| [smark-mcp](https://github.com/luqizheng/smark-mcp) | MCP server 与 AI-PM 工具集成 | main / private |

GitHub 元数据已于 2026-12-12 核验 Idevance/ai-pm 与 Idevance/ai-pm-frontend 的存在性、默认分支和可见性。ai-pm-frontend 已于 2026-12-12 由 [DEV-TASK-053](../tasks/DEV-TASK-053-frontend-repository-extraction.md) 完成初始迁移（`main` 历史迁移 tip `66425e7a0539f6bc637e80b3459ab78af861d821`：296 个历史提交 1:1 迁移自 ai-pm@master `d0182563` 的 ai-frontend + 9 个迁移整理提交），同日完成独立复审（CHANGES_REQUIRED）整改 F-1～F-4：`main` 现为 `ea4939730d84f3423b9d9652210f0b8ba1698d73`（= 迁移 tip + 3 整改提交：pnpm@11.29.1 经 packageManager 固定 + corepack、基础镜像 build-arg 覆盖、Dockerfile install 层包源修复）。整改后实测：Docker 镜像构建 exit 0（buildx cross-builder + docker.1ms.run 镜像源；指令原文 `docker build --pull` 因 dockerd 爬速/Harbor HTTPS-EOF 缺陷本机不可行，已如实归档）；Node v24.16.0 + pnpm 11.29.1 五项本地验证全绿（unit 1439/1439）；默认 mock E2E（s02-ui）实测 14/14 skipped —— spec 自源仓库继承整体退役护栏，非环境阻塞；可移植历史验证器在全新 clone 上 296+9 全量核验 exit 0（含 4 个 lineage-collapse 精确集合断言）。证据见 [result/DEV-TASK-053/](../../result/DEV-TASK-053/README.md)。任务保持 In Review，**待第二轮独立复审**；其 CI（停放于 workflows-paused）、发布和部署均未核验/未启用。其余历史仓库元数据沿用 2026-12-07 的核验记录。以上不代表代码、CI、发布或部署已通过核验。

## Maintenance Rules

- 项目边界与仓库边界分开登记：一个 Project 可包含多个仓库；一个仓库不得因出现在此处就被视为已完成集成。
- 默认分支 HEAD、Open PR、CI 和发布版本应在调查时实时核对；Draft PR 仅是提案/分支证据。
- 各仓库正式架构和实现事实以其默认分支及正式发布为准。
- AI-PM 与各项目之间的接口契约、依赖版本、验收和部署证据应链接到对应 Task / Requirement / Evidence。
- 不因登记项目而授权跨仓库写入、合并、发布或部署。
