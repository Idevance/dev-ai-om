# Idevance Frontend — React 应用

- Repository: [Idevance/frontend](https://github.com/Idevance/frontend)
- Role: AI-PM 下一代独立 Web 前端
- Stack direction: **React + TypeScript**（Owner 已确定）
- Status: **新建空仓库；交互设计已授权启动；尚未授权实现**
- Current frontend: [Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend)（Vue 3，继续运行）
- Governance: [DEV-TASK-165 — React 架构与迁移设计](../任务/DEV-TASK-165-React前端架构与迁移设计.md)；[DEV-TASK-166 — React 产品交互设计](../任务/DEV-TASK-166-React前端交互设计.md)

## Purpose

`Idevance/frontend` 是一个新建的 React + TypeScript 前端仓库，不是旧 Vue 仓库的分支，也不是 Vue 代码的机械翻译版本。它面向 AI-PM 下一代 LLM-native 人机协作体验。

该仓库与现有 Vue 前端并行建设。React 应用达到 Owner 验收并完成独立迁移门禁之前，现有 Vue 应用继续作为当前运行前端；不得擅自停用、删除或切换生产入口。

## Product information architecture

沿用已经验收的 Product-centric IA，不在 React 设计中重新打开四区职责决策：

1. **Goal-chat** — 以目标为中心的人机/Agent 协作入口。
2. **Harness Inbox** — 需要人处理的执行请求、交付、审查与待办聚合。
3. **Execution** — Task、Run、Execution 的运行进度、状态与诊断。
4. **Resources** — 项目资源与知识入口；初期只读。

Product Overview 是默认入口；Project 是筛选、分组和下钻维度。具体交互方案由 DEV-TASK-166 设计，但不得改变已验收的信息架构和领域权威。

## Design and safety constraints

- React + TypeScript 是已确定方向；具体生态依赖由 DEV-TASK-165 的设计团队比较后推荐。
- Goal-chat 保持独立领域模型；不得仅因名称相似而复用旧 `ai_conversations` 语义。
- 后端与中心协议是 API、身份、授权、审批、审计和领域状态的权威。
- Human Gate 必须保留；AI 不得批准自己的受保护提议；未知写操作默认拒绝。
- Response Envelope 是展示契约，不是通用命令引擎或权限授予机制。
- 新旧前端渐进迁移；不得在 React 达到验收条件前退役 Vue。

## Current governance state

| Work | Status | Scope |
|---|---|---|
| DEV-TASK-165 | Ready / Authorized | React 技术架构、Interaction Runtime、生态选型与 Vue 渐进迁移设计；不含实现 |
| DEV-TASK-166 | In Progress / Authorized | React 原生交互模型 V0.2、页面线框 V0.2、状态矩阵 V0.1 已交付；架构联合核对与独立 UX 评审待完成；不含实现 |

交互设计可以与技术架构设计并行，但需把技术相关假设显式标注，并在架构决策确定后做一致性核对。任何代码、依赖、配置、API、协议或部署变更都需要单独实现任务和明确授权。
