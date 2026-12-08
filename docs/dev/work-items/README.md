# Work Items

本目录保存 AI-PM 自身开发 WorkPackage（面向交付结果的工作聚合）的索引和关系说明。WorkPackage 不是 Goal 的替代品，也不取代 Requirement、Task、ADR 等独立领域对象及其生命周期。一个 WorkPackage 可以组织多个 Task，也可以关联子 WorkPackage、Requirements、Milestones、依赖、人工输入、风险、决策和证据；其工作图由 AI 持续维护。

**术语兼容说明：** 当前 AI-PM 数据库中的 `core.work_item` 概念上称为 **WorkObjectEntry**，是 PA-05 实现的领域对象注册表 / Activity 入口，不是 WorkPackage。物理表名暂时保留以兼容现有实现。DEV-TASK-027 正在审计 WorkPackage 与 WorkObjectEntry 的边界；本目录的 Markdown 记录是开发管理索引，不自动代表运行时实体已创建。

## Proposed Work Packages

- [DEV-WI-001 — Conversation-to-Work Intelligence](DEV-WI-001-conversation-to-work-intelligence.md) — 关联 DEV-REQ-001，组织对话理解、来源追踪、对象提取与人工治理能力的调查和设计工作。
- [DEV-WI-002 — Repository and Task Workspace Lifecycle](DEV-WI-002-repository-workspace-lifecycle.md) — 关联 DEV-REQ-002，组织 Repository / Worktree 生命周期及 Runner 授权回收机制的调查和设计工作。

WorkPackage 是面向交付结果的工作聚合；上述记录当前为 Proposed。旧 `DEV-WI-*` 编号保留为兼容标识，不表示它们是 PA-05 的 WorkObjectEntry。WorkObjectEntry 是现有统一登记入口，不拥有被登记对象的业务状态。
