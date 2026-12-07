# AI-PM 源码安全与执行权边界第一阶段复核 — 2026-12-07

- 审查类型：独立源码事实复核（文档记录，不是实现者自检）
- AI-PM 基线：`luqizheng/ai-pm` `master`，基线记录 `c966f7ca421691e0676ccd965f38b81b46a35fa5`
- 治理仓库基线：`luqizheng/dev-ai-om` `main`，`620fd307e1831e2ad555418e71f8be8e08fdec90`
- 复核日期：2026-12-07
- 范围：MCP 身份与工具权限、KB 红线确认身份边界、策略默认值、Run 租约与 generation fencing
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

### SEC-01 — KB 红线确认/否决适配器缺少认证通道门，cpk / API Key 可冒用真人主体

- 严重级别：**P1**
- 状态：源码路径已确认；初始审查的边界解释经权威文档交叉核对后修正，并扩大到 REST 与 MCP 两个公开适配器。
- [产品工具面权威文档](https://github.com/luqizheng/ai-pm/blob/master/docs/product/mcp-tool-face-channel-division-v1.md) §4–5 区分两类确认：
  - **S02 需求正式确认**：MCP 无确认工具，只允许 REST/UI。
  - **KB 红线文档确认/否决**：`pm_confirm_document_proposal` / `pm_veto_document_revision` 是有意保留的人工操作；产品契约允许通过 MCP 人类侧凭据执行。
  因此，正确修复不是删除 KB 工具，而是保证所有公开适配器只接受可信交互式真人认证，并使用认证主体作为审计 Actor。
- [MCP server](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-mcp/src/server.rs) 注册两项 KB 工具；[MCP auth](https://github.com/luqizheng/ai-pm/blob/master/apps/pm-api/src/auth.rs) 将其映射到 `PM_MCP_DOCUMENT_WRITE`。
- [MCP tools](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-mcp/src/tools.rs) 使用 `caller.human.principal_id` 作为确认/否决人；但工具层只依赖 [require_human](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-application/src/requirement.rs) 的 `principal.kind='human'` 检查，不检查认证通道。
- **MCP 冒用路径**：`cpk_` 凭据验证后将 Owner principal 注入 `HumanActor`，`auth_mode=client_credential`；LMMS API Key 的 `auth_mode=api_key`。两者在缺少通道门时都能借 human principal 通过服务层真人检查。
- **REST 冒用路径更直接**：[documents.rs](https://github.com/luqizheng/ai-pm/blob/master/apps/pm-api/src/documents.rs) 的 `confirm_redline_handler` / `veto_revision_handler` 没有检查 `AuthedPrincipal.auth_mode`，且将请求体的 `confirmed_by` / `vetoed_by` 直接传入 Application Service。API Key 可进入 REST；调用者还能自报审计 Actor。cpk 则由 bearer 层限制为仅 /mcp。
- **修复边界**：
  - MCP：HTTP 工具门要求 provider 为 LMMS 且 `auth_mode=interactive`；MCP function layer 再次检查 `CallerContext.human.auth_mode`。
  - REST：confirm/veto handler 要求 `AuthedPrincipal.auth_mode=interactive`；忽略请求体 actor 字段并使用 `principal.principal_id`。
  - cpk、API Key、service/unknown 身份均拒绝；interactive human JWT 保留产品文档规定的 KB 人工入口。
- **残余限制**：LMMS interactive login JWT 若被 Agent 复用，当前 token 模型仍无法区分 Agent 与浏览器真人会话。S02-I6-A 的 H-17 / step-up 票据是更强的人类在场证明问题；本次修复不宣称解决该问题。
- [实现 PR #48](https://github.com/luqizheng/ai-pm/pull/48) 已按上述方向覆盖 MCP + REST 两个适配器，并增加 cpk/API Key 拒绝、interactive JWT 允许及 body actor 不再作为审计主体的代码修正；最终 CI 与独立复审仍待完成。

### SEC-02 — MCP 工具权限映射不完整，未映射工具默认没有额外权限要求

- 严重级别：**P1**
- 状态：基线源码缺口已确认；权限类别已按现有 ACP / Runner / 产品工具契约细分。
- [MCP tool registry](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-mcp/src/server.rs) 注册 26 个业务工具；[MCP permission gate](https://github.com/luqizheng/ai-pm/blob/master/apps/pm-api/src/auth.rs) 的 `MCP_TOOL_PERMISSIONS` 只有 12 条映射。
- `required_tool_permission` 对未映射工具返回 `None`；Client Credential 虽仍须 `PM_MCP_READ`，但这些未映射工具不会再被要求额外能力码。
- 基线中 14 个工具没有显式类别，其中包括 Discovery 写入（findings / answers / proposal / complete）、`pm_claim_task`、`pm_report_progress`、`pm_submit_result`、`pm_submit_evidence` 及只读工具。**未映射不等于这些工具都应该增加同一种写权限**：
  - 原有四个执行面工具 `pm_claim_task` / `pm_get_run_context` / `pm_report_progress` / `pm_submit_result` 保留 ACP §1.6 的历史 `PM_MCP_READ` 语义。
  - Runner 实施契约明确 `pm_submit_evidence` 随交付证据路径保留 `PM_MCP_READ`。
  - KB 文档与 Discovery collection 写入需按产品权限分类；提案/文档写入使用 `PM_MCP_DOCUMENT_WRITE`。
  - ACP interaction/consumption 与 command polling/ack 使用独立 `PM_MCP_AGENT_REPORT` / `PM_MCP_COMMAND`，不继承 READ。
- 修复要求：每个实际注册工具都必须在矩阵中显式出现；只读/历史 READ 类、READ + DOCUMENT_WRITE、Agent Report、Command、interactive-human-only 分开表达；Client Credential 对未知工具 fail-closed。
- [实现 PR #48](https://github.com/luqizheng/ai-pm/pull/48) 已增加 26 工具与实际 rmcp registry 的穷尽一致性测试、未知工具拒绝测试，以及 READ / DOCUMENT_WRITE / AGENT_REPORT / COMMAND 的组合测试。CI 与独立复审仍待完成。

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

1. 复核 ai-pm PR #48：确认 KB MCP/REST confirm/veto 仅接受 interactive human JWT；检查 cpk / API Key 负向测试与 CI。
2. **单独复核 legacy supervision 入口**：当前 `routes.rs` 仍注册 `/api/v1/supervision/approvals/{id}/decision`、`/veto`、`/freeze`、`/unfreeze`。旧 S03 清单记录过 body.actor_id 自报与授权校验缺口；本轮尚未逐一重读当前 handler，不将旧记录直接标为当前已复现漏洞。需单独检查认证主体、项目成员、角色授权和租户隔离。
3. 继续核验跨项目/跨租户隔离：MCP CallerContext、成员校验、Discovery/evidence 写入查询、tenant/project 组合外键。
4. 复核权限矩阵与身份来源：REST `ensure_trusted_context`、审批授权、MCP cpk 通道、LMMS JWT 通道之间的语义对称性。
5. 清理 POL-02 测试 fixture 漂移，并为正式确认命令保留 red-line / 非 AutoApply 回归。
6. 对 RUN-01 的幂等重放分支做权限可见性审查，并继续检查并发/失败恢复场景。

## 6. 总体结论

当前基线源码不能标记为安全边界复核通过。SEC-01 的正确边界是 KB 红线确认工具保留，但 cpk / API Key 必须 fail-closed；S02 需求确认仍严格 REST/UI-only。SEC-02 要求全部 26 个注册工具具备显式权限类别。ai-pm PR #48 已按这两个边界实施并增加测试，但仍待 CI 与独立复审。Run lease/generation 的进度与新交付提交路径已有正向源码证据；Policy Composition 默认拒绝已在核心实现中成立；DEF-02 的当前执行器路径有双层拒绝证据，但策略单元测试 fixture 尚未同步。

本报告仅记录代码事实、风险和建议，不修改 AI-PM 产品技术权威，不改变既有架构决策，也不构成实现、部署、权限授予或合并授权。
