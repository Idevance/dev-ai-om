# Development Decisions

记录 AI-PM 自身开发过程中的执行与管理决策，例如计划排序、任务拆分、资源分配、风险响应和工作流调整。

凡涉及正式产品语义、领域模型或系统架构的决策，必须走既有架构治理流程并写入 https://github.com/luqizheng/ai-pm/tree/master/docs/architecture/；本目录只记录过程引用和执行影响，不另立平行架构权威。

## Owner-confirmed working directions (formal approval pending)

- [Idevance Five Parallel Development Tracks Architecture V1](IDEVANCE-FIVE-PARALLEL-DEVELOPMENT-TRACKS-ARCHITECTURE-V1.md) — 五条并行主线（KB、PC、ProjC、SEM + Runner、Requirement）；KB/PC/ProjC 目标独立仓库与进程；渐进迁移，不以全面审计作为开发前置条件。
- [Idevance Five Parallel Development Tracks Startup Plan V1](IDEVANCE-FIVE-PARALLEL-DEVELOPMENT-TRACKS-STARTUP-PLAN-V1.md) — 为五条主线定义首个垂直切片、交付闭环、验收边界和独立实施授权要求。

- [DEV-DECISION-001 — Conversation as a Source of Governed Work](DEV-DECISION-001-conversation-to-work-intelligence.md) — Conversation 是工作上下文来源，不是 Task；AI-PM 应识别带来源的类型化候选对象。
- [DEV-DECISION-002 — Repository Reuse, Task Worktree Isolation and Authorized Cleanup](DEV-DECISION-002-repository-workspace-lifecycle.md) — 复用 Repository Clone、Task 独立 Worktree；AI-PM 授权回收，Runner 执行并验证。
- [DEV-DECISION-003 — Requirement, WorkPackage and Milestone Model](DEV-DECISION-003-requirement-workitem-milestone-model.md) — Owner-confirmed AI-native work model; distinguishes WorkPackage from WorkObjectEntry. §17 confirms Domain Model V1.0; §23 explicitly confirms exactly one current active-human Accountable Owner from Requirement/WorkPackage creation; §24 confirms immutable outcome history and explicit WorkPackage Reopen semantics; §25 adopts broad active-project-member authorization for Owner changes without a dedicated grant or approval; §30 requires at least one required Outcome Criterion per immutable WorkPackage Revision; §31 separately requires at least one required criterion per formal Milestone Acceptance Revision, preventing vacuous success in both domains.
- [DEV-DECISION-004 — External Harness and Human Specialist Execution Boundary](DEV-DECISION-004-external-harness-human-specialist-execution.md) — Idevance 不拥有执行 Agent；普通编码不注册/选择 Harness；专业创作能力使用非强制白名单，缺失时转人工 Task；Runner 仅检查并警告。
- [DEV-DECISION-PACKAGE-007 — WS-0 Cross-Repository Cleanup Owner Resolutions](DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) — Owner approved OR-01…OR-09 on 2026-12-12; cross-repository contract-owner ratification, independent security review and implementation authorization remain separate gates.
- [DEV-DECISION-005 — CallerScope / TrustedHuman-ExplicitGrant Authorization Boundary Freeze](DEV-DECISION-005-callerscope-authorization-freeze.md) — Owner 于 2026-12-10 冻结现有 CallerScope 授权设计：不增加 Bot 用户类型、调用通道由服务端权威判定、机器凭据不继承人类交互权限、Handler/Service 分层授权边界；DEV-TASK-051 按此修复存量通道盲判接口。

这些记录是开发管理层的工作方向，不替代正式产品/架构审批，也不授权实现或破坏性操作。
