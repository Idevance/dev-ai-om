# DEV-TASK-126 — HCI-01 Goal-chat Product 成员关联 Project 授权一致性修复

- Task ID: `DEV-TASK-126`
- Goal: `DEV-GOAL-001`
- Type: **SECURITY REMEDIATION + AUTHORIZATION CONSISTENCY + TEST + VALIDATION**
- Status: **Proposed · Not Activated**
- Owner authorization source: [IV-ACCESS-001 — Product 成员访问关联 Project 的授权规则](../决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)
- Governance dispatch: [dev-ai-om Issue #49](https://github.com/Idevance/dev-ai-om/issues/49)
- Implementation repository: `Idevance/ai-pm`
- Related PRs: [#81](https://github.com/Idevance/ai-pm/pull/81) @ `37fbe0f0f4af53e95cd8559c92e7c91979fea28e`; [#83](https://github.com/Idevance/ai-pm/pull/83) @ `2a9ea04336b320e1384ebc6ac2ea410faf246a04`
- Supersedes no historical task. This is a new task after Owner cancellation of DEV-TASK-125; DEV-TASK-124 remains a separate, unrelated identifier.
- Last Updated: 2026-12-23

## 1. Objective

使 HCI-01 Goal-chat 的服务端授权、可见性查询和 Product-scoped delivery/domain-object 读取完整遵循 IV-ACCESS-001：

**有效 Product membership + 目标 Project 与该 Product 的有效关联，即足以在该 Product 上下文中访问目标 Project 的资源；不得再要求独立 Project membership / Project ACL。**

本任务是对 PR #81 / #83 当前实现的有界一致性修复。不得恢复 DEV-TASK-125 的旧授权模型。

## 2. Authoritative policy and boundaries

必须遵循：

- [IV-ACCESS-001](../决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)
- [ai-pm AGENTS.md §10](https://github.com/Idevance/ai-pm/blob/master/AGENTS.md)
- [dev-ai-om AGENTS.md §1.5](../../../AGENTS.md)

授权边界：

1. Product 上下文：服务端验证调用者是 owning Product 的有效成员，并验证目标 Project 与该 Product 存在有效关联；两者成立即授权。
2. 不得再叠加 `require_project_member`、`project_member` 或其他独立 Project ACL gate。
3. Product membership 不授权未关联该 Product 的 Project。
4. 非 Product 上下文的 Project-scoped 访问继续遵循其原有有效 Project 授权契约。
5. Tenant isolation、Product 生命周期/成员有效性、资源存在性与适用的非披露行为继续有效。
6. 不得把本规则扩展成跨 Product 的全局 Project 授权。

## 3. Audit findings to resolve

以下为本次只读审查在 PR 精确 HEAD 上发现的候选缺口；实施前必须复核当前 PR HEAD 与源代码，若 HEAD 已变化则重新建立基线，不得直接套用旧行号。

### F-01 — Project Scope authorization path

PR #81 `crates/pm-application/src/goal_chat/mod.rs` 的 `ensure_scope_access()` 对 Project Scope 调用 `authz::require_project_member`。需要确认并修复 Product-context 对关联 Project-owned Goal-chat / Subject / Goal / Output 的访问路径，避免有效 Product 成员因没有独立 Project membership 而被拒绝。

不得无条件放开 Project Scope。必须由可信服务端上下文证明 Product membership 与 Product–Project association 同时成立。

### F-02 — Discovery visibility

PR #81 `crates/pm-application/src/goal_chat/discovery.rs` 的 Project-owned Goal-chat 候选集使用 Project visibility predicate。检查 Product-context 查询是否遗漏了 Product 成员有权访问的关联 Project 内容；如存在，统一修订列表、搜索、发现和详情路径的可见性语义。

### F-03 — Product-scoped domain-object / delivery resolution

PR #83 `crates/pm-application/src/goal_chat/domain_object.rs` 及其调用路径必须遵循 IV-ACCESS-001。Product resolver 应以 Product membership + 有效 Product–Project association 作为授权条件，不得再调用独立 Project membership / ACL 检查。保留原子性、并发一致性、tenant 绑定及 association 复断，防止 TOCTOU 或跨租户读取。

### F-04 — Refresh and worker propagation

核验 list/detail/refresh comparison/LLM context construction/worker/background processing 是否保留可信 Product 上下文，并使用同一授权规则。不得因后台执行身份、刷新创建者身份或缺少交互会话而错误地重新要求 Project membership；也不得让 worker 绕过 Product membership、association 或 tenant 检查。

## 4. Required work

1. 重新核验 PR #81 / #83 当前状态、精确 HEAD、依赖关系和 CI；检查 IV-ACCESS-001 与 ai-pm AGENTS 规则。
2. 对 F-01…F-04 做完整调用链审计，形成 decision-point matrix，列出 create/list/detail/subject/message/goal/output/discovery/domain-object/refresh/worker 等实际入口及授权上下文来源。
3. 修复 Product-context 授权：Product membership + association 为充分授权，不得附加 Project ACL。
4. 修复 Product-context 查询与候选集过滤，使列表、搜索、详情和后台读取语义一致。
5. 添加正向回归：Product member=true、association=true、project_member=false，Product-context 访问关联 Project 成功。
6. 添加反向回归：Product member=true、association=false，访问目标 Project 失败且不泄露资源字段/版本。
7. 添加边界回归：非 Product 上下文仍遵循原 Project 授权；跨租户、非成员、停用 Product、无效/撤销 association 均 fail-closed。
8. 检查并更新 PR #81 / #83 相关旧测试、注释、任务说明中与 IV-ACCESS-001 冲突的断言；不得删除安全边界测试来让新测试通过。
9. 独立复审应针对修复后的精确 HEAD 执行，确认策略、实现、测试及 worker 路径一致。

## 5. Explicit non-goals

- 不恢复、不合并已取消的 DEV-TASK-125 / PR #84。
- 不按 DEV-TASK-125 旧 P1-01 要求增加 Project membership gate。
- 不改变 IV-ACCESS-001，不重新设计 Product membership 角色或 Product–Project association 生命周期。
- 不改变无关 Goal-chat 生命周期、CUT、Cognition Explorer、协议、数据库结构或 API wire contract；若确需修改，先停止并提出独立决策/任务。
- 不合并 PR #81 或 #83，不发布、不部署。
- 不处理与本授权一致性无直接关系的历史 digest 议题；如审计发现其仍有独立数据隔离问题，单独报告，不擅自扩大本任务。

## 6. Acceptance criteria

- AC-01: Product member + valid Product–Project association + no project_member → Product-context access succeeds.
- AC-02: Product member + no association → access fails closed with no object metadata/content/version leakage.
- AC-03: Non-Product Project-context access remains governed by the existing Project authorization contract.
- AC-04: Tenant isolation and Product membership validation are enforced server-side on every relevant path.
- AC-05: No Product-context path performs an additional Project membership / Project ACL check after Product membership and association have been established.
- AC-06: Discovery/list/detail/refresh comparison/worker use consistent authorization semantics and cannot widen access.
- AC-07: Concurrency and transaction boundaries prevent association/object reassignment races from bypassing authorization.
- AC-08: Positive, negative, non-member, inactive Product, cross-tenant and non-Product regression tests pass.
- AC-09: Formatting, lint, targeted suites, relevant full suites and CI are green on the exact final PR HEAD; baseline failures are separately evidenced.
- AC-10: An independent reviewer who did not author the implementation confirms all findings are closed and no P1/P2 regressions remain.

## 7. Delivery evidence

The implementer must report:

- exact base and final HEAD SHAs; branch and PR links;
- changed paths and rationale;
- authorization decision-point matrix for all affected entry points;
- exact Product membership / association predicates and proof no second Project ACL is applied in Product context;
- positive/negative and boundary regression tests;
- transaction/concurrency reasoning and test evidence;
- local command outputs and CI run IDs bound to final HEAD;
- residual limitations, skipped paths and baseline failures.

## 8. Authorization and gates

**This registration records the bounded work request only. Status is Proposed / Not Activated.**

The Owner's IV-ACCESS-001 decision authorizes the policy itself, but does not by itself activate this implementation task. Implementation, branch/PR changes, test execution requiring external host resources, merge, release and deployment remain separately gated. Do not begin implementation until the Owner explicitly activates DEV-TASK-126.

After activation, implementation may update the existing PR stack only within the exact scope above. No merge authorization is implied. Independent review and Owner Task acceptance remain separate gates.
