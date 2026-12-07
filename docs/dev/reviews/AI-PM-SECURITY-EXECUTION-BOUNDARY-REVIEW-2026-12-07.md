# AI-PM 源码安全与执行权边界第一阶段复核 — 2026-12-07

- 审查类型：独立源码事实复核（文档记录，不是实现者自检）
- AI-PM 基线：`luqizheng/ai-pm` `master`，基线记录 `c966f7ca421691e0676ccd965f38b81b46a35fa5`
- 治理仓库基线：`luqizheng/dev-ai-om` `main`，`620fd307e1831e2ad555418e71f8be8e08fdec90`
- 复核日期：2026-12-07
- 范围：MCP 身份与工具权限、正式人工确认边界、策略默认值、Run 租约与 generation fencing
- 结论：**CHANGES REQUIRED**。确认 2 项 P1 安全缺口；Run 进度路径的租约 fencing 机制有正向证据；交付提交路径及更广泛租户隔离仍需继续追踪。
- 授权边界：本报告不授权修改 AI-PM 源码、数据库、迁移、权限策略或运行配置；不授权合并任何 PR。

## 1. 审查方法与证据范围

直接读取 AI-PM 当前默认分支文件，而非仅引用旧审计文档：

| 文件 | 本次读取的 blob SHA | 关注点 |
|---|---|---|
| `apps/pm-api/src/auth.rs` | `1835b0433ac5a1804bea15b2fb39e458f03a9996` | cpk 身份注入、MCP 权限门、工具权限映射 |
| `crates/pm-mcp/src/server.rs` | `872632e357f24ca883d3d0997a02edd87fd6a89a` | 实际注册的 MCP 工具 |
| `crates/pm-mcp/src/tools.rs` | `c0b9f44c942bc8ec3fc67e2e9892c2d77c6f1bb8` | 工具调用人、确认/否决入口、Run 写入 |
| `crates/pm-mcp/src/caller.rs` | `637d6f2273750ab143a09c53cc095d389726d3cd` | CallerContext、成员授权 |
| `crates/pm-application/src/requirement.rs` | `dc8d61290aae7e9907bda9cbd902b0de4cedc9df` | 服务层真人主体检查 |
| `crates/pm-application/src/knowledge_proposal/submit.rs` | `6ccb06a246a96b97ed3af2e5b7a050817dfdf9b4` | 红线提案确认服务 |
| `crates/pm-application/src/knowledge_proposal/veto.rs` | `3038fd6df31148033c9e119bf22b0fa10c81dc14` | 已发布知识修订否决服务 |
| `crates/pm-application/src/run_context.rs` | `756c5e1f953c169263e58d8c6f606ce625af76a5` | Run lease token / generation / deadline fencing |
| `crates/pm-application/src/policy_composition.rs` | 当前 master 文件 | 默认拒绝策略合成与单元测试 |

复核使用 GitHub 当前默认分支文件读取及代码搜索。未在本环境执行 Cargo 测试、集成测试或数据库测试；以下结论是静态源码证据，不等同于动态复现。

## 2. 发现项

### SEC-01 — MCP 暴露正式确认/否决能力，Client Credential 可借用 Owner 真人身份

- 严重级别：**P1**
- 状态：源码路径已确认；缺少针对 cpk/API-key 通道的负向集成测试证据。
- 相关代码：
  - [MCP server](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-mcp/src/server.rs)：注册 `pm_confirm_document_proposal` 与 `pm_veto_document_revision`。
  - [MCP tools](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-mcp/src/tools.rs)：两工具先做项目成员校验，再以 `caller.human.principal_id` 作为确认/否决人；请求体中的 `confirmed_by` / `vetoed_by` 被忽略。
  - [MCP auth](https://github.com/luqizheng/ai-pm/blob/master/apps/pm-api/src/auth.rs)：`MCP_TOOL_PERMISSIONS` 将这两个工具映射到 `PM_MCP_DOCUMENT_WRITE`。
  - [require_human](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-application/src/requirement.rs)：`require_human_conn` 只查询 `core.principal.kind='human'`，不检查认证通道。
  - [红线确认服务](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-application/src/knowledge_proposal/submit.rs) 与 [veto 服务](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-application/src/knowledge_proposal/veto.rs)：分别调用上述 `require_human`。
- 证据链：
  1. `require_bearer` 对 `cpk_` Client Credential 解析成功后，将凭据所属的 `owner_principal_id` 放入 `AuthedPrincipal`。
  2. 同一路径调用 `principal.human_actor()` 并注入 MCP 请求上下文；其 `auth_mode` 实际为 `client_credential`，但 principal ID 仍是 owner 真人 principal。
  3. MCP 工具使用该 principal ID 作为确认/否决人；应用服务的真人门只检查数据库中的 principal kind。
  4. 因而持有 `PM_MCP_READ + PM_MCP_DOCUMENT_WRITE` 的 cpk 凭据，具备调用这两个正式确认工具的代码路径；服务层 `require_human` 不会因为 `auth_mode=client_credential` 而拒绝。
- 与目标约束冲突：A* 要求正式确认只经可信人工交互 REST/UI 入口；MCP 不提供正式确认能力。REST 的 `ensure_trusted_context` 不会自动保护 MCP 工具。
- 建议修复方向（不是已批准实现方案）：
  - 从 MCP 工具注册面移除正式 confirm/veto 工具及其权限映射；
  - 或在共享服务授权上下文中强制验证可信交互通道，且不可接受 cpk / API Key / Agent 委托身份；
  - 添加真实 HTTP/MCP 集成负向测试：cpk owner-human + DOCUMENT_WRITE 仍必须拒绝；普通 API Key 也必须拒绝；可信交互真人 REST 请求成功。
- 不应只依赖 UI 隐藏工具或只删除客户端传入的 actor ID。

### SEC-02 — MCP 写工具权限映射不完整，未映射工具默认没有额外权限要求

- 严重级别：**P1**
- 状态：映射缺口已由当前默认分支源码交叉比对确认；各工具应使用的最终权限码需按现行权限决策逐项确认。
- 相关代码：
  - [MCP tool registry](https://github.com/luqizheng/ai-pm/blob/master/crates/pm-mcp/src/server.rs)
  - [MCP permission gate](https://github.com/luqizheng/ai-pm/blob/master/apps/pm-api/src/auth.rs)
- 证据：
  - `server.rs` 当前注册 26 个业务工具。
  - `MCP_TOOL_PERMISSIONS` 只有 12 条映射。
  - `required_tool_permission` 对找不到映射的工具返回 `None`；外层仍检查 `PM_MCP_READ`，但不会施加该写工具的额外权限。
  - 至少以下 8 个写工具没有 per-tool 权限映射：
    - `pm_discovery_submit_findings`
    - `pm_submit_evidence`
    - `pm_discovery_submit_answers`
    - `pm_discovery_submit_proposal`
    - `pm_discovery_complete`
    - `pm_claim_task`
    - `pm_report_progress`
    - `pm_submit_result`
  - `pm_get_run_context` 也没有 per-tool 映射；它虽是读取工具，但返回 Run 执行上下文，需继续评估其敏感度与 Run lease 约束。
- 风险：
  - 具备 `PM_MCP_READ` 的 Client Credential 不会在 HTTP 权限门被要求额外的工具权限；应用层成员检查、Run lease 等业务校验仍然存在，但不能替代工具级最小权限。
  - `pm_report_progress` / `pm_submit_result` 应至少评估是否必须要求 `PM_MCP_AGENT_REPORT`；`pm_claim_task` 应评估是否要求专门的命令/领取权限；Discovery 写工具应按批准的写权限分类。
- 建议修复方向：
  - 建立从工具注册表到权限分类的穷尽映射；新增工具若无分类，Client Credential 调用必须 fail-closed。
  - 区分明确只读工具、Agent 报告工具、命令工具、文档/Discovery 写工具。
  - 增加自动化测试：枚举所有注册工具，断言每个工具都被明确归类；每个写工具使用只有 READ 的 cpk 凭据调用时都拒绝；合法权限组合才放行。
- 注意：不能简单把所有 26 个工具都加入写权限表；只读工具应显式标记为 read-only，而不是依赖缺失映射表达。

## 3. 已确认的正向控制

### RUN-01 — Run lease fencing 的核心校验已实现

- `run_context::verify_row` 检查：
  - 数据库中的 `lease_token_hash` 必须存在且与请求 token 的 SHA-256 相等；
  - 请求 `lease_generation` 必须与数据库当前 generation 相等；
  - Run 状态必须为 `claimed` 或 `running`；
  - 租约必须未过期；
  - 若设置了绝对 `deadline_at`，deadline 必须仍在未来。
- `lock_lease` 在事务中执行 `SELECT ... FOR UPDATE OF r` 并复用相同验证。
- `report_progress_impl` 在事务中先 `lock_lease` 再更新租约与进度，因此存在明确的行锁 fencing。
- 这为旧 generation、过期 token、已终止/已回收 Run 的迟到进度写入提供了可靠拒绝基础。
- 边界：本轮尚未完整追踪 `submit_delivery_with` 的所有 SQL/事务路径，不能据此宣布 `pm_submit_result` 端到端 fencing 已完全通过。

### POL-01 — Policy Composition 能力默认拒绝已在核心实现中成立

- `policy_composition::resolve_capability` 要求至少存在一层策略，且所有适用层对能力字段均显式 `Some(true)`；任一层 false/None 或全无策略均拒绝。
- `EffectivePolicy::compose` 对 `auto_accept` 额外应用 `!require_human_approval`。
- 核心单元测试覆盖全层显式允许、层内沉默拒绝、无策略默认拒绝、任一层否决和人工审批否决 auto_accept。
- 注意：`ai_team_policies.rs` 中有历史注释/文档字段文字与当前默认拒绝实现不一致，需单独清理，避免 API 返回的 composition 文档与代码口径发生漂移；本轮未把它认定为运行时默认放行漏洞。

## 4. 未完成范围与后续审查顺序

1. **优先 SEC-01 / SEC-02**：补充最小权限和可信人工通道负向测试，再由实现任务修复。
2. **完成 RUN-01 下半段**：逐条追踪 `pm_submit_result → submit_delivery_with`，确认交付 manifest 写入事务中是否持 Run 行锁并复验 token/generation。
3. **检查跨项目/跨租户隔离**：MCP CallerContext、项目成员校验、Discovery/evidence 写入查询、tenant/project 组合外键及服务层授权是否一致。
4. **检查 AutoApply / 正式 Requirement 确认**：追踪所有执行器命令入口与策略白名单，确认 DEF-02 是否在当前 master 完全退役。
5. **检查权限矩阵与身份来源**：REST 的 `ensure_trusted_context`、审批授权、MCP cpk 通道、LMMS JWT 通道之间是否存在语义不对称。
6. **补齐测试证据**：本次只做静态读取，没有运行测试；后续必须使用确定性集成测试覆盖并发与身份组合。

## 5. 总体结论

当前源码不能标记为安全边界复核通过。SEC-01 与 SEC-02 均需要修复或由权威决策明确重定边界，并以自动化负向测试证明 fail-closed。Run lease/generation 的核心实现和 Policy Composition 默认拒绝有正向证据，但不足以抵消 MCP 身份/权限缺口。

本报告仅记录代码事实、风险和建议，不修改 AI-PM 产品技术权威，不改变既有架构决策，也不构成实现、部署、权限授予或合并授权。
