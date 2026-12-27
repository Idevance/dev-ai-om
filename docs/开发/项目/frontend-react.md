# Idevance Frontend — React 应用

- Repository: [Idevance/frontend](https://github.com/Idevance/frontend)
- Role: AI-PM 下一代独立 Web 前端（**项目线已暂停，2026-12-27**）
- Stack direction: **React + TypeScript**（Owner 已确定）
- Status: **PAUSED（Owner 2026-12-27，[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)）**——React 线任务（165/166/167/169/170/175/178）Authorization=Suspended、Status=Paused；交付资产按冻结时点保留
- Current frontend: [Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend)（Vue 3，**唯一主线开发前端**——DEV-决策-031 主线回归）
- Pause governance: [DEV-决策-031 — React 前端线暂停与 ai-pm-frontend 回归唯一主线开发前端（2026-12-27）](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)；历史治理：[DEV-TASK-165 — React 架构与迁移设计](../任务/DEV-TASK-165-React前端架构与迁移设计.md)；[DEV-TASK-166 — React 产品交互设计](../任务/DEV-TASK-166-React前端交互设计.md)

## 暂停状态（2026-12-27）

- Owner 2026-12-27 决策（DEV-决策-031）：经多次测试，React 版前端未表现出显著优于 Vue 3 ai-pm-frontend 的优势，**frontend（React）项目线暂停，ai-pm-frontend 重新成为唯一主线开发前端**。恢复须 Owner 单独明确决定（D31-4）。
- 本文档其余章节**保留为暂停前事实记录**，不再作为活跃治理状态读取；其中与下方冻结事实不符的表述（如 PR #7 未合并）以下条为准。
- 暂停时点核验修正（gh，2026-12-27）：PR #7（App Shell，DEV-TASK-167）、PR #8（IAM 认证，DEV-TASK-170）、PR #9（Button/IconButton，DEV-TASK-175）为 **MERGED**；PR #11（DEV-TASK-178 shadcn/Base UI/Tailwind v4）**OPEN**（按 D31-3 不合并不关闭）；PR #1–#6、#10 CLOSED。frontend main @ `2c371ad94a7f8a89be726ef42d6ea7c765fc587d`。完整冻结表见 [DEV-决策-031 §2](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)。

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
| DEV-TASK-165 | In Progress / Authorized | React 技术架构、Interaction Runtime、生态选型与 Vue 渐进迁移设计；不含实现 |
| DEV-TASK-166 | In Progress / Authorized | React 原生交互模型 V0.2、页面线框 V0.2、状态矩阵 V0.1 已交付；与 DEV-TASK-165 候选已联合核对；独立 UX 评审待完成；不含实现 |

交互设计可以与技术架构设计并行，但需把技术相关假设显式标注，并在架构决策确定后做一致性核对。任何代码、依赖、配置、API、协议或部署变更都需要单独实现任务和明确授权。


## Implementation status (2026-12-26)

- [DEV-TASK-167 / Issue #56](https://github.com/Idevance/dev-ai-om/issues/56) owns the separately authorized React App Shell implementation.
- Current review target: [Idevance/frontend PR #7](https://github.com/Idevance/frontend/pull/7), Draft, HEAD 4182394dd457aabf7ac0ce89745a38639c5024da. CI runs 51928096855 and 51928100367 passed; independent code review, visual cross-device review and Owner acceptance remain pending.
- frontend main remains README-only at 1943af3de255cc8d052484d6cfa2ec4a38880a7e. PR #7 has not been merged.
- DEV-TASK-165 remains design-only. Its architecture candidate is not accepted and does not authorize changing PR #7 or adding backend integrations.
> **2026-12-27 暂停令**：本项目线已暂停（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)）；上文均为暂停前事实记录，PR/分支实际状态以上方冻结事实为准。
