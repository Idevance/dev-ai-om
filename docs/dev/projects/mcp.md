# Project: MCP

- Project key: `mcp`
- Repository: [luqizheng/smark-mcp](https://github.com/luqizheng/smark-mcp)
- Default branch: `main`（GitHub 元数据已核验；private）
- Relationship: 外部 Harness / Agent 接入与工具执行边界

## Purpose

提供远程 MCP Gateway，使外部 AI Agent（如 OpenCode、Codex、Claude Code）通过统一接口访问 Smark 项目与知识能力，包括任务发现、上下文与知识检索、项目上下文读取，以及执行进度和结果提交。

## Integration Boundaries

- **smark-mcp** 负责远程 MCP 接口、MCP 能力、Agent 连接上下文、Tool / Resource / Prompt 暴露、请求校验和 MCP 层可观测性。
- **AI-PM** 仍是 Project、Task、Task 生命周期、Workflow、审批和结果验收的权威来源。
- **Knowledge Services** 仍是 KB、PC、PC-J、Project-C 内容、来源、发布状态和治理的权威来源。
- **SEM** 负责 Agent 执行编排和 Session 管理。
- **Linux / Windows Runner** 是执行环境，不属于 smark-mcp。
- smark-mcp 必须通过获支持的服务/API 边界访问上游；不得直接访问 AI-PM 或知识服务数据库，不得重写其业务规则，也不得成为 Agent Runtime 或 Task Scheduler。
- 登记本项目不代表已授权修改 MCP 仓库，也不代表其所有 Tool 已安全或达到生产就绪状态。

## Current Status

截至 2026-12-07，本次直接核对 `smark-mcp/main` 的 README：仓库已有 V1.0 架构设计集，仍标注为“待独立审查的提案”，不构成实施授权；README 明确说明 main 尚无实现代码。当前 Open PR 检索结果为 **1 个**：PR #10（`feat: bootstrap Phase 2 Gateway Shell`），状态 Open / Draft。该 PR 分支内容不代表 main 已实现，也不代表 Phase 2 已获授权。

README 列出的主要设计材料包括 V1 架构基线、AI-PM MCP 源码盘点（固定在 SHA `43c83d07`）、Agent Capability Catalog、上游契约、远程认证授权威胁模型、未决决策和分阶段实施路线图。路线图中的阶段仍是提案；实施前置包括上游 API 工作（G-1）和经批准的安全模型。

## Evidence / Follow-up

- DEV-GOAL-001 / DEV-TASK-006
- 当前关键前置：上游 REST/API 契约 G-1/G-2/G-4、获批准的安全设计、人类专属确认隔离、认证主体归因、Run-bound 授权，以及无缺口的并存/迁移方案。
- 既有 MCP 安全审查和后续发现必须针对当前默认分支重新核验；设计仓库当前没有 main 分支实现代码，不能据此认证未来实现安全或生产就绪。
