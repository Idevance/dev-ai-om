# Idevance 设计基线

本目录包含已批准或提议中的详细设计基线。每份文档都必须明确说明自身状态，且不得暗示相关实现已经完成。

## 当前设计

- [仓库 / 任务工作区生命周期设计 V1](仓库-任务-工作区-生命周期-设计-V1.md) — 定义 Workspace、Worktree、Run Attempt 的隔离、交接及清理责任归属。
- [运行器清理授权协议设计 V1.3.1](运行器-清理-授权-PROTOCOL-设计-V1.3.1.md) — 对受限清理授权所作的修订。
- [AI 协作工作区交互基线 V1](AI-协作-工作区-交互-基线-V1.md) — 迁移 DR-C1…C8 交互决策，涵盖四栏布局、Context Panel、审批安全及绑定 Project 的 Conversation。
- [Idevance 产品认知架构 V1](Idevance-产品-认知-架构-V1.md) — 定义 Product Cognition 的范围与边界。
- [Idevance AI 知识与访问基线 V1](Idevance-AI-知识-与-访问-基线-V1.md) — 定义团队范围内的人类协作和 Agent 访问边界。
- [KB Markdown + Git 存储拓扑 V1](KB-Markdown-Git-存储-拓扑-V1.md) — 提议的 KB 存储拓扑。
- [KB 记忆新鲜度与上下文组装 V1](KB-记忆-新鲜度-与-上下文-组装-V1.md) — 提议的新鲜度与上下文组装模型。
- [需求澄清收敛与修订内容结构设计 V1](需求-澄清-收敛-与-修订-内容-结构-设计-V1-2026-12-18.md) — 提议中（DEV-TASK-071）；定义 Requirement 内的澄清项、机械化收敛检查及 Requirement Revision 内容结构；等待独立评审和 Owner 决策。
- [标准级追溯与覆盖检查设计 V1](标准级追溯-与-覆盖-检查-设计-V1-2026-12-18.md) — 提议中（DEV-TASK-072）；定义 Requirement 验收标准、WorkPackage 结果标准、Task 验收标准与证据之间的逐条指向、机械覆盖检查及按编号查影响的方法；独立评审第一轮 PASS WITH CONDITIONS，修订后待定向复核；决策清单待 Owner 裁决。

## 规则

- Owner 决策和架构基线优先于从属设计。
- Draft/Proposed 文档不构成实施授权。
- 平台特定的实现事实应保留在实现仓库中，并在此处建立链接。
- 在[中央迁移登记册](../治理/跨-仓库-文档-迁移-登记册.md)中跟踪来源迁移及冲突。
