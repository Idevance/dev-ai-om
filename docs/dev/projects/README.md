# Idevance Projects

本目录登记 Idevance Product 下的五个正式 Project，以及支持它们的集成组件。此登记是产品/研发治理视图，不会自动创建 AI-PM 运行时的 Product/Project 实体，也不代表端到端集成已验收。

## Product → Projects

| Project | Responsibility | Repository mapping |
|---|---|---|
| [AI-PM](https://github.com/Idevance/ai-pm) | 产品/项目治理、需求、规划、AI 协作、Task/Run 业务记录、Delivery/Review/人类验收、认知治理 | `Idevance/ai-pm` |
| [SEM](sem.md) | 执行编排、Runner 身份/会话协调、派发、基础设施执行生命周期 | `Idevance/sem` |
| [Runner](runner.md) | Host/process supervision、外部 Agent 进程生命周期证据 | `Idevance/window-runner`, `Idevance/linux-runner` |
| [Artifact](artifact.md) | Artifact 元数据、不可变版本、委托、生成和产物生命周期 | `Idevance/artifact-service` |
| [LMMS](lmms.md) | 模型管理及共享平台服务，包括 token/JWT 与文件服务能力 | `Idevance/infra` |

## Supporting integration repository

| Component | Role | Repository |
|---|---|---|
| MCP | AI-PM 与外部 Harness/Agent 的工具通信接口；不是执行运行时，也不是独立 Product Project | [Idevance/mcp](https://github.com/Idevance/mcp) |

## Documentation repository

`Idevance/dev-ai-om` 是 Idevance 产品认知、项目边界和研发治理文档仓库，不是第六个 Project，也不承载 AI-PM 运行时代码。

## Current audit reports

- [Five-Project repository/PR/CI status — 2026-12-08](../../audits/2026-12-08-five-project-repository-status.md)
- [Runner source audit — 2026-12-08](../../audits/2026-12-08-runner-source-audit.md)

## Repository registry

| Repository | Project/component | Default branch | Audit pin (2026-12-08) |
|---|---|---|---|
| [ai-pm](https://github.com/Idevance/ai-pm) | AI-PM | `master` | `c966f7ca421691e0676ccd965f38b81b46a35fa5` |
| [sem](https://github.com/Idevance/sem) | SEM | `main` | `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` |
| [window-runner](https://github.com/Idevance/window-runner) | Runner / Windows | `main` | `1203a07472177485f56e3d086225e2fc8f06b460` |
| [linux-runner](https://github.com/Idevance/linux-runner) | Runner / Linux | `main` | `59380b34a1fdeb2d187099718250fb8d8927a37e` |
| [artifact-service](https://github.com/Idevance/artifact-service) | Artifact | `main` | `7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4` |
| [infra](https://github.com/Idevance/infra) | LMMS | `main` | `5bfb5ada154feba07b3cd55aba4e191e56e7e508` |
| [mcp](https://github.com/Idevance/mcp) | Supporting integration | `main` | Not included in this five-Project audit pin set |
| [dev-ai-om](https://github.com/Idevance/dev-ai-om) | Product/development documentation | `main` | Base for this documentation change |

The five Project pins above identify the source baselines used for the current cognition discovery. They do not claim all five repositories received an equally deep source audit in this update. Runner received a fresh source/documentation audit recorded in [the Runner audit report](../../audits/2026-12-08-runner-source-audit.md); the other four pins carry forward the most recent reviewed baselines and must be refreshed when their source changes.

## Maintenance rules

- Project boundaries and repository boundaries are separate: one Project may own multiple repositories.
- Repository presence, visibility or connector access does not prove implementation completeness or runtime integration.
- Draft PRs are proposals/evidence, not merged implementation.
- Each implementation claim must identify the exact source commit and relevant test/CI/runtime evidence.
- No release, merge, deployment or destructive operation is authorized merely by this registry.
