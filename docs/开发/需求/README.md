# Requirements

本目录保存达成 DEV Goal 必须满足的能力、条件、约束及验收条件。Requirement 应可追溯到 Goal；描述需要满足的条件而非实现步骤；包含来源、理由、重要性、验收条件和状态；区分确认事实、推断、建议和待澄清项；与 Product Function、Design、ADR、Milestone 等现有对象保持语义一致。

## Proposed Requirements

- [DEV-REQ-001 — Conversation-to-Work Intelligence](DEV-REQ-001-对话-至-工作-智能.md) — 从项目对话中识别并治理候选 Requirement、Decision、Work Item 和 Task，保留来源与人工审批边界。
- [DEV-REQ-002 — Repository and Task Workspace Lifecycle](DEV-REQ-002-仓库-工作区-生命周期.md) — 管理持久 Repository Clone、Task 独立 Worktree 和经 AI-PM 授权的安全回收。
- [DEV-REQ-003 — AI Collaboration and External Execution Workflow](DEV-REQ-003-AI-协作-外部-执行-工作流.md) — 明确 Idevance 管理协作、外部 Harness 执行、专业能力白名单、人工 Task 与 Runner 只检查不初始化。
- [DEV-REQ-004 — 1.0 alpha 自举：自己部署、自己研发自己](DEV-REQ-004-1.0-alpha-自举.md) — 把阶段 A 细化为带编号的规则、例子与验证方法：部署与访问（A）、建项目（B）、Harness 接入与团队级凭据（C）、试点闭环（D）；记录 Owner 2026-12-19 的决定（不自研 Harness、Harness 无人值守、凭据与 Runner 归团队）；派生 DEV-TASK-082、083、084；含五项待确认或待设计事项。

以上均为 Proposed，不代表已完成产品需求审批或实现授权。后续正式产品需求应按现有治理流程进入权威产品文档。
