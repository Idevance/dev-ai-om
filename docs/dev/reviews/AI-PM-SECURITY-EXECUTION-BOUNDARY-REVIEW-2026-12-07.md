# AI-PM 源码安全与执行权边界第一阶段复核 — 2026-12-07

- 审查类型：独立源码事实复核（文档记录，不是实现者自检）
- AI-PM 基线：`luqizheng/ai-pm` `master`，基线记录 `c966f7ca421691e0676ccd965f38b81b46a35fa5`
- 治理仓库基线：`luqizheng/dev-ai-om` `main`，`620fd307e1831e2ad555418e71f8be8e08fdec90`
- 复核日期：2026-12-07
- 范围：MCP 身份与工具权限、正式人工确认边界、策略默认值、Run 租约与 generation fencing
- 结论：**CHANGES REQUIRED**。确认 2 项 P1 MCP 安全缺口和 1 项 P2 策略测试漂移；Run 进度与交付提交路径的 lease fencing 有正向证据。
- 授权边界：本报告不授权修改 AI-PM 源码、数据库、迁移、权限策略或运行配置；不授权合并任何 PR。

## 1. 审查方法与证据范围

直接读取 AI-PM 当前默认分支文件，而非仅引用旧审计文档。静态读取覆盖：
- MCP 身份与权限：`apps/pm-api/src/auth.rs`、`crates/pm-mcp/src/server.rs`、`crates/pm-mcp/src/tools.rs`、`crates/pm-mcp/src/caller.rs`
- 真人确认与知识提案：`crates/pm-application/src/requirement.rs`、`crates/pm-application/src/knowledge_proposal/submit.rs`、`crates/pm-application/src/knowledge_proposal/veto.rs`
- Run 执行权：`crates/pm-application/src/run_context.rs`、`crates/pm-application/src/delivery/mod.rs`
- Policy / AutoApply：`crates/pm-application/src/policy_composition.rs`、`crates/pm-application/src/policy_engine.rs`、`crates/pm-application/src/command_executor/executor.rs`、`crates/pm-application/tests/policy_engine.rs`、`crates/pm-application/tests/command_executor.rs`、`policies/ai-pm-ai-lead-v2.yaml`

本轮只做 GitHub 当前默认分支静态源码读取与代码搜索；未在本环境执行 Cargo、数据库或动态集成测试。结论不等同于动态复现。

## 2. 发现项

### SEC-01 — MCP 暴露正式确认/否决能力，Client Credential 可借用 Owner 真人身份

- 严重级别：**P1**
- 状态：源码路径已确认；缺少针对 cpk/API-key 通道的负向集成测试证据。
- [MCP server](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-mcp/src/server.rs) 注册 `pm_confirm_document_proposal` 与 `pm_veto_document_revision`；[MCP auth](https://github.com/luqizheng/ai-pm/blob/master/apps/pm-api/src/auth.rs) 将两者映射到 `PM_MCP_DOCUMENT_WRITE`。
- [MCP tools](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-mcp/src/tools.rs) 使用 `caller.human.principal_id` 作为确认/否决人，并忽略请求体中的 `confirmed_by` / `vetoed_by`。
- [require_human](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-application/src/requirement.rs) 只查询 `core.principal.kind='human'`，不检查认证通道；红线确认与 veto 服务都调用该门。
- 证据链：`cpk_` 凭据验证成功后，鉴权层把凭据 owner principal 注入 `AuthedPrincipal`，并将 `principal.human_actor()`（`auth_mode=client_credential`）注入 MCP 上下文；工具再把该 principal ID 交给只检查 kind 的服务层真人门。因此，拥有 `PM_MCP_READ + PM_MCP_DOCUMENT_WRITE` 的 cpk 可走到正式确认/否决服务。
- 目标冲突：A* 要求正式确认只经可信人工交互 REST/UI；MCP 不提供正式确认能力。REST `ensure_trusted_context` 不会自动保护 MCP。
- 建议：从 MCP 注册面移除正式 confirm/veto 工具，或在共享服务授权上下文中强制可信交互通道；为 cpk owner-human + DOCUMENT_WRITE、普通 API Key、可信交互真人分别增加负向/正向集成测试。不得只依赖 UI 隐藏工具或客户端 actor 字段。

### SEC-02 — MCP 写工具权限映射不完整，未映射工具默认没有额外权限要求

- 严重级别：**P1**
- 状态：映射缺口已由当前默认分支源码交叉比对确认；每个工具最终权限码仍须按现行权限决策逐项确认。
- [MCP tool registry](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-mcp/src/server.rs) 注册 26 个业务工具；[MCP permission gate](https://github.com/luqizheng/ai-pm/blob/master/apps/pm-api/src/auth.rs) 的 `MCP_TOOL_PERMISSIONS` 只有 12 条映射。
- `required_tool_permission` 对未映射工具返回 `None`；Client Credential 仍须有 `PM_MCP_READ`，但不会被要求该写工具的额外权限。
- 至少 8 个写工具没有 per-tool 映射：`pm_discovery_submit_findings`、`pm_submit_evidence`、`pm_discovery_submit_answers`、`pm_discovery_submit_proposal`、`pm_discovery_complete`、`pm_claim_task`、`pm_report_progress`、`pm_submit_result`。另 `pm_get_run_context` 无 per-tool 映射，虽为读取工具但需评估其敏感度。
- 应用层成员检查、Run lease 等业务校验仍然存在，但不能替代工具级最小权限。尤其需评估 `pm_report_progress` / `pm_submit_result` 是否必须要求 `PM_MCP_AGENT_REPORT`，`pm_claim_task` 是否需命令/领取权限，Discovery 写工具应如何分类。
- 建议：工具注册与权限分类建立穷尽对应；Client Credential 对未分类工具 fail-closed；明确 read-only、Agent report、command、document/Discovery write 分类。测试应枚举全部注册工具，断言全部显式分类，并验证仅有 READ 的 cpk 调用写工具时拒绝。不可简单把全部工具都标成写工具。

## 3. 正向控制

### RUN-01 — Run lease fencing 已实现并覆盖进度与交付提交

- `run_context::verify_row` 检查 token hash、generation、Run 状态（claimed/running）、租约有效期和绝对 deadline。
- `lock_lease` 在事务中执行 `SELECT ... FOR UPDATE OF r` 并复用同一验证。
- `report_progress_impl` 在事务中先 `lock_lease` 再更新租约/进度。
- `delivery::submit_delivery_with` 的成功新提交路径在同一事务中执行 `lock_lease`，随后锁 Task 并校验契约仓全集、上报与 commit 基线，最终写交付事实。因此新提交路径有 Run 行锁 + token/generation fencing。
- 幂等重放分支刻意先于 fencing：若该 Run 已有提交且请求指纹相同，返回既有 manifest；指纹不同则冲突。此为代码中的显式设计，后续应确保幂等重放返回数据的项目成员可见性符合预期。

### POL-01 — Policy Composition 能力默认拒绝

- `policy_composition::resolve_capability` 要求至少存在一层策略，且所有适用层对能力字段均显式 `Some(true)`；任一层 false/None 或全无策略均拒绝。
- `EffectivePolicy::compose` 对 `auto_accept` 额外应用 `!require_human_approval`。
- 核心单元测试覆盖全层显式允许、层内沉默拒绝、无策略默认拒绝、任一层否决和人工审批否决 auto_accept。

## 4. 补充核验：DEF-02 AutoApply 现状与测试夹具漂移

- 当前生产策略文件 `policies/ai-pm-ai-lead-v2.yaml` 与 `policy_engine.rs` 内嵌 `DEFAULT_POLICY_YAML` 均已将 `approve_requirement_revision` 列入 `red_lines`。
- `command_executor/executor.rs` 将该命令路由到 `refuse_requirement_confirmation`；即使 Human + RedlineApproval 到达执行器也拒绝。
- `tests/command_executor.rs::approve_command_is_refused_via_executor` 覆盖 AI actor 的 RedLineBlocked，以及 Human + RedlineApproval 仍被拒绝，并断言 Requirement 指针、修订状态和审计不变。
- **DEF-02 当前运行时绕过未在本轮源码中复现，不将其登记为当前确认漏洞。**
- 但 `tests/policy_engine.rs` 的 `POLICY_YAML` fixture 未同步加入 `approve_requirement_revision`，`test_8_command_kind_unknown_to_policy_auto_applies` 仍断言其为 AutoApply，与生产策略和执行器拒绝测试冲突。
- 新增 **POL-02 — P2：策略测试夹具与生产策略漂移**。应同步 fixture，并断言正式确认命令始终是 red-line / 非 AutoApply。未运行测试，不声称测试通过。

## 5. 后续审查顺序

1. 优先 SEC-01 / SEC-02：由实现任务修复，并补充 cpk / API Key / trusted-human 负向与正向测试。
2. 检查跨项目/跨租户隔离：MCP CallerContext、成员校验、Discovery/evidence 写入查询、tenant/project 组合外键。
3. 复核权限矩阵与身份来源：REST `ensure_trusted_context`、审批授权、MCP cpk 通道、LMMS JWT 通道之间的语义对称性。
4. 清理 POL-02 测试 fixture 漂移。
5. 对 RUN-01 的幂等重放分支做权限可见性审查，并继续检查并发/失败恢复场景。

## 6. 总体结论

当前源码不能标记为安全边界复核通过。SEC-01 与 SEC-02 均需要修复或由权威决策明确重定边界，并以自动化负向测试证明 fail-closed。Run lease/generation 的进度与新交付提交路径已有正向源码证据；Policy Composition 默认拒绝已在核心实现中成立；DEF-02 的当前执行器路径有双层拒绝证据，但策略单元测试 fixture 尚未同步。

本报告仅记录代码事实、风险和建议，不修改 AI-PM 产品技术权威，不改变既有架构决策，也不构成实现、部署、权限授予或合并授权。


## 6. 补充核验：DEF-02 AutoApply 现状与测试夹具漂移

在完成本报告初稿后，继续追踪了 `ApproveRequirementRevision` 执行链，补充更正如下：

- 当前生产策略文件 `policies/ai-pm-ai-lead-v2.yaml` 已将 `approve_requirement_revision` 列入 `red_lines`，`crates/pm-application/src/policy_engine.rs` 内嵌的 `DEFAULT_POLICY_YAML` 也包含同一条规则。
- 当前 `crates/pm-application/src/command_executor/executor.rs` 将 `ProjectCommand::ApproveRequirementRevision` 路由到 `refuse_requirement_confirmation`，即使 Human + RedlineApproval 到达执行器也拒绝；不是依赖策略名单单独保护。
- `crates/pm-application/tests/command_executor.rs` 的 `approve_command_is_refused_via_executor` 集成测试覆盖两层：AI actor 触发 `RedLineBlocked`；Human + RedlineApproval 仍被拒绝，并断言 Requirement 指针、修订状态和审计均不变。
- **但测试策略夹具存在漂移**：`crates/pm-application/tests/policy_engine.rs` 的 `POLICY_YAML` 未同步加入 `approve_requirement_revision`，其 `test_8_command_kind_unknown_to_policy_auto_applies` 仍断言该命令为 `AutoApply`。这与生产策略文件、内嵌默认策略和执行器拒绝测试不一致。

结论修正：

- 不将 DEF-02 记为当前已确认的运行时绕过漏洞；当前生产策略 + 执行器双层拒绝有源码与测试证据。
- 新增 **POL-02 — P2：策略测试夹具与生产策略漂移**。应同步测试 fixture，并将测试改为断言正式确认命令始终是 red-line / 非 AutoApply；保留执行器拒绝测试作为第二道防线。
- 本轮未执行测试，故以上是对源码与测试定义的静态核对，不声称当前 CI/本地测试通过。
