# DEV-TASK-102 — Candidate Intake 进程内物理契约设计记录

- 日期：2026-12-21
- 状态：**AI-approved with conditions；一致性 PASS WITH CONDITIONS**，不是实现规格冻结
- 适用：Goal-chat 1.0 Alpha / AI-PM 单一部署边界
- 前置 Owner 决策：DEV-TASK-101（Goal-chat 是 AI-PM 内部独立领域模块）

## 1. 结论摘要

采用 **同进程、显式应用接口、请求级可信人类上下文、AI-PM 单事务受理**。不保留独立服务身份，也不把旧 opaque one-time delegation grant 原样搬进进程内。

最小闭环：

1. 用户在 Goal-chat Workspace 查看并明确选择候选成果，触发一次明确的“交接”动作。
2. 当前已认证请求由 AI-PM authentication middleware 解析为可信人类主体；Goal-chat 不从请求 body 接受 actor/principal/tenant 身份。
3. Goal-chat 调用 AI-PM Candidate Intake application interface，传递可信上下文引用及 handoff command。
4. AI-PM 独立校验交互人类通道、principal 当前有效性、租户、精确 OwnerScope 资格及 operation；不信任 Goal-chat 对授权结果的声明。
5. AI-PM 对提交包执行规范化和指纹计算；在一个数据库事务中持久化 candidate package、immutable Handoff Receipt 和审计证据。
6. 事务提交成功后才返回 receipt。后续 CUT 草案处理是独立流程；receipt 不代表 CUT 已创建或被用户确认。

## 2. 内部应用边界

### 2.1 模块职责

- **Goal-chat module**：管理 Goal-chat / Subject / Goal / Workspace；呈现成果；记录用户选择；构造候选包；发起本次交接请求；保存返回的 receipt 引用。
- **AI-PM Candidate Intake**：验证 trusted human context、OwnerScope 和 consent；规范化/指纹候选包；原子持久化 package + receipt + audit；处理幂等重试。
- **AI-PM Core**：拥有 receipt、CUT draft、逐条用户确认、冻结、分发及正式 Task 生命周期权威。

Goal-chat 不直接写 AI-PM 的 Candidate Intake 存储，不直接创建 CUT/Task，也不直接调用 cognition service。

### 2.2 接口形态

逻辑接口（不是 HTTP endpoint，也不是已冻结 Rust API）：

```text
CandidateIntake.submit(
    trusted_human_context,
    SubmitCandidateHandoff
) -> HandoffReceipt
```

`trusted_human_context` 由 AI-PM 的认证/应用适配层从当前已认证请求上下文提供；不由 Goal-chat UI、LLM 或请求 payload 自行组装。内部调用边界必须限制在受控 composition root / application adapter，不能提供匿名调用或任意模块伪造 actor 的便利构造器。

`SubmitCandidateHandoff` 最小语义字段：

- `tenant_id`：从可信上下文确定；命令中的重复值（若为诊断需要存在）必须匹配，否则拒绝。
- `goal_chat_instance_id`：来源 Goal-chat 实例。
- `handoff_id`：Goal-chat 为一次用户交接动作生成并在未知结果重试时保持不变的稳定 ID。
- `owner_scope`：精确的 Project 或 Product 目标；不得由一种 scope 推导另一种。
- `operation`：固定为 Candidate Intake submit；不允许客户端任意扩展操作。
- `selected_candidates`：用户明确选择的候选成果及来源/provenance 内容。
- `consent`：由当前交互请求触发的明确交接动作证据；至少记录 actor、动作、时间及所授权 package fingerprint。不得接受“用户已授权”布尔值作为独立可信凭证。

命令不接受 caller-supplied `authorized=true`、角色列表、team membership、grant token 或审计主体替代值。

## 3. Trusted human context 与用户授权

AI-PM 当前已有可复用基础：

- auth middleware 解析身份并注入 `AuthedPrincipal`；其中包含 `principal_id`、`tenant_id`、`auth_mode`、`is_active` 等服务端解析字段。
- `require_human_decision_context` 只接受 `interactive` / 明确开发测试 `off` 通道，并查库确认 `core.principal.kind='human'`。
- 不能只看 token 中的角色/claims；机器通道即使关联某个人类 principal，也不能继承交互人类决策权。
- 项目管理既有规则将 owning-Team 的有效 human membership / Owner 权限与 Project Member Owner 责任行区分。

Candidate Intake 应复用相同的可信身份来源和 Default Deny 原则，但不得把既有“人工决策通道门”误当作完整 OwnerScope 授权。Candidate Intake 必须再校验目标 scope：

- **Project**：当前 tenant 下目标 Project 存在且未删除；delegating human 是该 Project owning Team 的有效 human member（若要求 Owner 权限，则按 Owner-only 明确规则执行；不得把 Project Member Owner 责任行当作 owning-Team Owner）。
- **Product**：当前协议继续 fail closed，直到稳定 Product identity、owning Team 关系和可信人类资格查询均被源码证明并形成独立决策。不得借 Project membership、同名或关联 Project 推导 Product 权限。

用户 consent 不再需要跨服务 opaque grant。进程内等价物是一次请求内、不可由 UI payload 伪造的 trusted human context + 明确 submit action + AI-PM 端验证与审计。无需另建 grant 表/令牌，除非未来实现证据证明授权与提交无法在同一受控请求/事务边界完成。

## 4. Package fingerprint 与 selection trust boundary

- AI-PM 是 fingerprint 权威计算方；Goal-chat 不提交一个可自行决定的权威 fingerprint。
- AI-PM 对接收的候选包做确定性规范化，再计算内容指纹；算法与 canonical serialization 应由后续实现设计基于现有依赖选定，不能在当前证据不足时假定某个库/算法已存在。
- fingerprint 覆盖所有影响交接语义的字段：tenant/scope、Goal-chat instance、handoff identity、operation、所选 candidate 内容与 provenance。需明确哪些时间戳/展示字段被排除，避免无意义变化导致冲突。
- consent audit 与服务端计算出的 fingerprint 绑定，receipt 保存该 fingerprint。
- fingerprint 证明“已受理包”与重试包一致，不证明 UI 展示完整、selection 来源真实或 LLM 摘要语义忠实。此 Alpha trust boundary 延续 SEL-01；UI 应展示用户将交接的完整候选包及来源。

## 5. Durable receipt 与原子性

### 5.1 最小持久化事实

一条 Candidate Handoff acceptance 记录（可用单一持久化 aggregate/table 实现；不预设具体 schema）至少包含：

- receipt identity（AI-PM 生成）；
- tenant、handoff_id、Goal-chat instance、delegating human principal；
- exact OwnerScope 与 submit operation；
- canonical package payload / 可恢复的候选包内容；
- server-computed package fingerprint；
- accepted timestamp；
- consent / authorization evidence reference 或同记录内审计字段。

候选包内容必须可供后续 AI-PM CUT drafting 读取；仅保存摘要 receipt 而丢弃 package 不满足交接目的。若既有 AI-PM audit store 分离，receipt/package 与 audit event 仍必须在同一数据库事务中提交。

### 5.2 原子受理

一个事务完成：

1. 校验 tenant/principal/channel/OwnerScope/operation/consent。
2. 规范化候选包并计算 fingerprint。
3. 建立唯一性约束并处理同 handoff_id 并发提交。
4. 写入完整候选包与 immutable receipt。
5. 写入审计证据（actor、scope、operation、fingerprint、result）。
6. commit。

**只有 commit 成功后才返回 accepted receipt。** 任一步失败则整体回滚，不得出现“receipt 成功但 package 丢失”或“package 已写入但无可追溯 receipt”。

Alpha 不需要额外 Outbox：Candidate Intake acceptance 不会在事务内触发外部 cognition dispatch；CUT drafting 由 AI-PM 后续独立处理。如果未来出现异步事件投递需求，再单独设计 outbox，不提前增加复杂度。

## 6. Idempotency / replay / concurrency

唯一业务键建议为 `(tenant_id, handoff_id)`；不能只按全局 handoff_id 猜测租户归属。AI-PM receipt identity 独立生成。

| 情形 | 处理 |
|---|---|
| 首次有效提交 | 校验授权，原子持久化 package + receipt + audit，commit 后返回新 receipt |
| 同 tenant / handoff_id / fingerprint / actor / scope / operation 重试 | 返回既有 receipt；不创建第二份 acceptance，不重复产生下游 CUT |
| 同 handoff_id 但 fingerprint 不同 | Conflict；不覆盖原包，不重新绑定 consent |
| 同 handoff_id 但 actor、tenant、scope 或 operation 不匹配 | 拒绝；不泄露 receipt 细节 |
| 两个相同请求并发到达 | DB unique constraint / conflict-safe insert 作为最终仲裁；胜者写入，败者读取并验证既有记录后返回同一 receipt |
| commit 结果未知 / 客户端超时 | Goal-chat 使用原 handoff_id 和原包重试；AI-PM 根据持久化事实返回原 receipt 或完成首次 acceptance |
| 新 handoff_id | 视为新的用户交接动作，必须有新的明确 consent |

对于已成功 durable acceptance 的同包重试，grant 已消费不再是问题，因为 Alpha 不存在独立 grant。重试仍要求请求身份与原 actor/tenant/scope/operation 匹配；不能借重试改变授权主体或目标。

授权资格丧失、OwnerScope/tenant 停用等信号在**首次受理**时必须 fail closed。已成功受理的 receipt 是历史事实，不因后续 membership 变化被删除；读取和后续 CUT drafting 仍按 AI-PM 自身权限控制。重复提交是否允许原 actor 在资格已丧失后取回 receipt，应遵守最小信息披露：只在身份与原记录完全匹配时返回既有 receipt；不得把该读取解释为新的 acceptance。

## 7. Error and retry semantics

- 未认证、非 human、非 interactive、inactive principal：拒绝。
- tenant mismatch / cross-tenant / scope not found or invisible：fail closed；不泄露存在性。
- OwnerScope membership/ownership 不满足或无法确定：拒绝。
- Product scope 未证明：拒绝。
- same key / changed package or binding mismatch：Conflict。
- DB transaction failure：不返回 accepted receipt；客户端可用同一 handoff_id 重试。
- 成功返回只表示 Candidate Intake durable acceptance；不表示 CUT draft 已建立、CUT 已获用户确认、冻结或分发。

不在本设计中固定错误码、HTTP status、retry backoff、retention/TTL 或 API response envelope；这些是实现级绑定，须依据现有 AI-PM conventions 在实施 Task 中确定。

## 8. Audit

至少可回答：

- 谁（principal/tenant）在何时授权交接；
- 哪个 Goal-chat instance / handoff_id；
- 哪个 exact OwnerScope / operation；
- 用户选择了哪些候选成果及其 provenance；
- AI-PM 计算的 package fingerprint；
- 首次受理还是幂等重放；
- 成功 receipt identity 或拒绝原因类别。

审计不能只记录 Goal-chat 自报的 actor 或授权结论。拒绝记录按现有 AI-PM audit/security logging 规则处理，避免泄露跨租户/跨 scope 资源存在性。

## 9. 仍保留的边界与开放事项

1. Product-scoped Candidate Intake 仍 fail closed，直到 Product identity / owning Team / trusted-human membership 能力得到源码核验并单独批准。
2. UI selection 与来源语义对应关系仍是 Alpha 已接受的 trust boundary；fingerprint 不解决它。
3. retention、精确列类型/索引、canonical serialization 细节、错误 envelope、并发隔离级别由实现前的 source-aware schema/API design 决定；不影响当前核心语义。
4. 现有 AI-PM `AuthedPrincipal` / `HumanActor` 的字段可被 Rust 模块访问，不代表任何模块都可自行构造可信身份。实现必须通过受控 composition root 注入/封装 trusted context，禁止把公开 DTO 当认证凭据。
5. 本设计未证明当前 AI-PM 已有 Candidate Intake endpoint/table/service；这是新能力，不能误称已实现。

## 10. Verification scenarios

1. 非 interactive / machine channel 即使 principal kind=human 也拒绝。
2. interactive channel 但 principal inactive / kind 非 human 拒绝。
3. Project owning-Team active human member 可按 scope policy 进入；Project Member Owner 责任行不能单独授予权限。
4. 跨 tenant / 不可见 Project / scope mismatch 拒绝且不泄露存在性。
5. Product scope 在能力未证明时拒绝。
6. 用户未触发明确交接动作或未选择成果时不得受理。
7. 同 handoff_id + 同 fingerprint + 同 actor/scope 返回同 receipt。
8. 同 handoff_id + 不同 fingerprint / actor / scope / operation 拒绝且不覆盖。
9. 并发相同提交仅产生一个 durable receipt。
10. commit 前失败不返回成功；commit 后响应丢失可通过同键重试取回 receipt。
11. receipt 与 package 和 audit 原子一致。
12. receipt 不创建或确认 CUT，不创建正式 Task，不 dispatch cognition services。

## 11. Review outcome

**AI-approved with conditions; consistency PASS WITH CONDITIONS.** The coordinating design review checked this record against Candidate Intake Protocol Draft 0.2.5, the HCI-01 design baseline and the inspected AI-PM authentication/transaction patterns. The protocol and baseline were read back from GitHub after updates. This was a review within the same design-control conversation, not an independent reviewer review.

Conditions:

1. Product-scoped authorization remains fail-closed until Product identity, owning-Team relation and active human eligibility can be verified.
2. Package fingerprint establishes payload integrity/retry identity only; it does not prove UI/source semantic correspondence.
3. Exact schema types/indexes, canonical serialization/fingerprint algorithm, retention, error envelope and transaction isolation require source-aware implementation design.
4. No implementation, tests, API/DTO, schema/migrations, runtime probes, PR, merge, release or deployment is authorized.

No code, tests or database operations were performed. Design approval does not authorize implementation.
