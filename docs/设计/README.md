# Idevance Design Baselines

This directory contains approved or proposed detailed design baselines. Each document must state its status and must not imply implementation completion.

## Current designs

- [Repository / Task Workspace Lifecycle Design V1](仓库-任务-工作区-生命周期-设计-V1.md) — Workspace, Worktree, Run Attempt isolation, handoff and cleanup ownership.
- [Runner Cleanup Authorization Protocol Design V1.3.1](运行器-清理-授权-PROTOCOL-设计-V1.3.1.md) — bounded cleanup authorization amendment.
- [AI Collaboration Workspace Interaction Baseline V1](AI-协作-工作区-交互-基线-V1.md) — migrated DR-C1…C8 interaction decisions, four-column layout, Context Panel, approval safety and Project-bound Conversation.
- [Idevance Product Cognition Architecture V1](Idevance-产品-认知-架构-V1.md) — Product Cognition scope and boundary.
- [Idevance AI Knowledge and Access Baseline V1](Idevance-AI-知识-与-访问-基线-V1.md) — Team-wide human collaboration and Agent access boundaries.
- [KB Markdown + Git Storage Topology V1](KB-Markdown-Git-存储-拓扑-V1.md) — proposed KB storage topology.
- [KB Memory Freshness and Context Assembly V1](KB-记忆-新鲜度-与-上下文-组装-V1.md) — proposed freshness and context assembly model.
- [Requirement Clarification Convergence and Revision Content Structure Design V1](需求-澄清-收敛-与-修订-内容-结构-设计-V1-2026-12-18.md) — Proposed (DEV-TASK-071); clarification items inside the Requirement, mechanical convergence checks and the Requirement Revision content structure; pending independent review and Owner decisions.

## Rules

- Owner decisions and architecture baselines take precedence over subordinate designs.
- Draft/Proposed documents are not implementation authorization.
- Keep platform-specific implementation facts in implementation repositories and link them here.
- Track source migrations and conflicts in the [central migration register](../治理/跨-仓库-文档-迁移-登记册.md).
