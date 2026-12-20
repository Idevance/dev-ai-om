# DEV-TASK-095 — Goal-chat OwnerScope 身份与授权能力审计

- 日期：2026-12-20
- Task：DEV-TASK-095
- 结论：**AI-PM 已有 Product/Project 身份与部分授权基础，但没有可直接复用的独立 Goal-chat 服务身份 + 用户委托 + OwnerScope 授权闭环。**
- 处置：现有交互用户认证可证明人类主体；团队 Harness credential 是 /mcp 专用的 Team 级机器通道；个人 CPK 不是 Goal-chat 服务身份；均不能直接作为 Candidate Intake 的完整授权机制。
- 执行范围：只读源代码/文档调查与报告；未访问、读取、签发或修改真实凭据；未执行 runtime probes 或测试。

## 1. 执行摘要

在 Idevance/ai-pm@82529535f1356e0e9e5e7954f738a1336a89ca5c 上核验了认证 principal、JWT service token、个人/团队 CPK、Product membership、Project visibility 与现有 MCP 协议。

关键结论：

1. **人类交互身份已实现**：LMMS RS256 JWT 由 AI-PM 验签并解析为 AuthenticatedIdentity，再映射为 AuthedPrincipal；该 principal 表示被认证的人类业务主体。
2. **通用 service JWT 不能调用业务 REST**：resolve_principal 对 identity.is_service() 明确返回 403 IAM_PERM_3003。没有证据表明 Goal-chat 可用 service token 访问 Candidate Intake。
3. **团队 CPK 是 Harness/MCP 专用，不是 Goal-chat 委托**：团队凭据注入 TeamCredentialActor，不注入 AuthedPrincipal 或 HumanActor；CPK 路径仅允许 /mcp。现有 MCP 工具面面向 Harness/Agent 执行，没有 Candidate Handoff 工具。
4. **个人 CPK 不适合复用**：它映射到某个人的 principal，并注入 HumanActor；但 CallerScope::ExplicitGrant 只获得显式 Project 授权，不等于服务身份代表用户的显式委托。把它交给 Goal-chat 会让服务凭据沿用个人主体，不符合清晰的双主体审计边界。
5. **Product / Project 权限不同**：
   - Product 档案读取基于 owning Team 的有效人类成员；Product Member/Owner 记录的是 Product 内部责任/决策身份，不是独立的 Goal-chat service grant。
   - Project 的机器/委托通道走显式 core.project_member 行；Team Credential 另有 owning-Team Project 谓词，但只在 MCP 工具层使用。
6. 因此，Goal-chat 需要独立的 service identity 与明确的用户委托/OwnerScope 授权关系。AI-PM 必须同时审计真实调用服务和授权用户；不得把 service principal 伪装成 HumanActor，也不得让请求正文自报 OwnerScope 即获得授权。

## 2. 精确源码基线

- Repository：Idevance/ai-pm
- Branch：main
- HEAD：82529535f1356e0e9e5e7954f738a1336a89ca5c

| 文件 | Blob SHA | 关键证据 |
|---|---|---|
| apps/pm-api/src/auth.rs | ddb8348655d720be34d44ab36175d26c77123e10 | AuthenticatedIdentity token claims；AuthedPrincipal；service JWT 业务端点 403；team credential 注入与身份路径隔离 |
| crates/pm-application/src/authz.rs | db90d6852dd5529547ba144fd6d02acd3d58cc8b | CallerScope::TrustedHuman / ExplicitGrant；ExplicitGrant Project 显式成员行；Team credential 的 MCP-only 项目可见性函数 |
| crates/pm-application/src/device_credential.rs | a2bf0312b28cfb922c3d788f59ad142ac13fc0a0 | CPK 个人/团队归属枚举；Team credential 权限码；凭据签发、撤销、解析 |
| apps/pm-api/src/products.rs | e753e621533439f924fd00594b0cca0cf7f0323d | Product API 路由与 AuthedPrincipal handler；Product read face Team-wide；Product Membership 保留责任语义 |
| crates/pm-application/src/product.rs | a52a749c68914810737f39af366c625cf2eab757 | Product profile 对 ExplicitGrant 直接 404；Team human member 可读；Product Member 责任/管理规则 |
| migrations/0040_product_membership.sql | 9c35fe4d1f5e99d3e2ac4752e567792c4beadc19 | core.product_member 只保存 principal 与 owner/member 角色，不包含服务委托或授权范围 |
| apps/pm-api/tests/team_authority_matrix.rs | 7a03a05d9416ea19825701cc66a8992622a506b5 | 通道矩阵覆盖 interactive/api_key/service/unknown；Product Member 行不是 ExplicitGrant 读授权的替代品 |

## 3. 身份与通道矩阵

| 通道 | 当前行为 | Product OwnerScope | Project OwnerScope | Goal-chat 适用性 |
|---|---|---|---|---|
| Interactive human JWT | 验签后映射到人类 AuthedPrincipal；TrustedHuman | Product 档案按 owning Team 有效人类成员读取；具体 Product 操作仍按角色/操作规则 | owning Team 有效人类成员可见；具体操作另有权限/状态门 | 可验证人类主体，但不是 Goal-chat service identity；没有已证明的委托凭据模型 |
| Service JWT | resolve_principal 对业务端点 403 IAM_PERM_3003 | 不可用 | 不可用 | 不可直接复用 |
| Personal CPK | /mcp only；映射个人 owner principal + HumanActor；CallerScope=ExplicitGrant | Product profile 对 ExplicitGrant 隐藏资源 404 | 仅显式 core.project_member 行 | 不适合作为 Goal-chat 服务身份；把服务调用归为个人 actor |
| Team CPK / team_credential | /mcp only；注入 TeamCredentialActor，不注入 AuthedPrincipal/HumanActor | 无 Product-scoped 授权谓词 | MCP 专用 owning-Team Project 可见性 | 适用于 Harness 团队项目范围，不提供用户级 OwnerScope 委托 |
| Goal-chat delegation | 当前无已证明实现 | 未实现 | 未实现 | 需要独立设计 |

## 4. 关键源码事实

### 4.1 人类身份与 service JWT

- AuthenticatedIdentity 包含 provider、tid、sub、roles/permissions、aud/client_id/purpose 等身份声明。
- AuthedPrincipal 代表已解析业务主体，包含 principal_id、tenant、auth_mode 等；没有 delegating_actor_id、on_behalf_of 或授权范围凭据字段。
- resolve_principal 对 identity.is_service() 明确返回 403 IAM_PERM_3003（auth.rs:369-379）。这是当前业务 REST 的硬门禁。
- 因此不能将通用 purpose=service JWT 直接用于 Goal-chat Candidate Intake。

### 4.2 CPK 与 Team Credential

- require_bearer 先检查 cpk_ 前缀；不是 /mcp 路径即 401 IAM_AUTH_1007（auth.rs:225-229）。
- Personal CPK 解析后注入 owner 的 AuthedPrincipal 与 HumanActor，auth_mode=client_credential。
- Team CPK 解析后只注入 TeamCredentialActor、ClientChannel、DeviceClaim，不注入人类主体；resolve_principal / require_active 识别该标记后放行。
- Team credential 的 Team-scoped Project 可见性仅由 MCP caller 层的 require_project_member_for_team 承载；不是 REST 通用授权机制。
- **文档同步差异**：中央 IVP-AI-PM-MCP-001 的 §6.2/§12 仍将 team_credential 标为 designed/pending，但当前 AI-PM main 源码已包含 TeamCredentialActor 解析与 /mcp 路径；本 Task 以精确当前源代码作为实现事实依据。MCP 协议状态同步不属于本 Task，需另行处理。
- IVP-AI-PM-MCP-001 定义的边界是外部 Harness/Agent ↔ AI-PM /mcp，工具清单没有 Goal-chat Candidate Handoff。不能把它当作 Goal-chat 服务身份协议。

### 4.3 Product / Project 授权

- CallerScope::from_auth_mode：interactive/off → TrustedHuman；其他机器/委托通道 → ExplicitGrant。
- Project visibility：TrustedHuman 看 owning Team 的有效人类成员；ExplicitGrant 只看显式 core.project_member 行。
- Product profile：ExplicitGrant 直接返回隐藏资源 404；TrustedHuman 必须是 owning Team 的有效人类成员。
- Product Membership 表 core.product_member 保存 owner/member 角色；Product Member/Owner 的责任/操作权限不等于通用 service grant。
- Product API handler 使用 AuthedPrincipal；TeamCredentialActor 不具备该扩展，因此团队 CPK 不能直接进入现有 Product REST handlers。

## 5. 复用/缺口结论

| 能力 | 状态 | 结论 |
|---|---|---|
| 人类 principal 认证 | IMPLEMENTED | 可用于用户身份核验；不能替代 service identity |
| Product identity | IMPLEMENTED | Product UUID/key 与 owning Team 已存在 |
| Product Member / Owner 责任记录 | IMPLEMENTED | 不是 Goal-chat service grant；不可仅凭角色行推断授权 |
| Project human visibility | IMPLEMENTED | owning Team 有效人类成员可见 |
| Project ExplicitGrant | IMPLEMENTED | 需显式 Project Member 行；不自动授予 Product scope |
| Service JWT business endpoint | ABSENT / REJECTED | 当前 403；不能直接调用 Candidate Intake |
| Team credential | IMPLEMENTED for /mcp | Team-scoped Harness channel；无用户委托；非 Goal-chat REST channel |
| Goal-chat service identity | ABSENT within inspected boundary | 没有专用 Goal-chat principal / credential kind |
| User delegation bound to OwnerScope | ABSENT within inspected boundary | 没有可核验的授权对象、委托主体、scope/operation/expiry/revocation contract |
| Dual-identity audit (service + delegator) | PARTIAL | AuditActor 有 actor/auth mode/device fields；没有已证明的 Goal-chat delegator binding |

## 6. 最小设计建议（不冻结字段/Token）

不建议把 Goal-chat 接入现有 Team CPK 或个人 CPK。建议后续设计采用以下语义：

1. **独立调用身份**：AI-PM 识别 Goal-chat runtime 为独立 service caller；不映射为 HumanActor。
2. **明确用户委托**：请求必须携带 AI-PM 可验证的授权凭据/引用，证明某个 active human principal 已授权 Goal-chat 在一个明确 OwnerScope 内提交 Candidate Handoff。
3. **最小作用域**：委托至少绑定 tenant、OwnerScope kind/id、允许操作（仅 Candidate Handoff submission）、过期/撤销状态；不授权一般 Product/Project 管理、CUT confirmation、Cognition publication 或任意 Subject 读取。
4. **双主体审计**：同时记录 service caller、delegating human、scope、operation、授权版本/状态、handoff_id、receipt_id；禁止将 service principal 写成 human actor。
5. **服务端实时验证**：AI-PM 每次受理都验证服务身份与委托仍有效；OwnerScope 从权威对象解析，不信任请求正文自报值。
6. **拒绝默认**：缺少服务身份、用户委托、Product/Project 资格或授权状态不确定时拒绝；Product-scoped Goal-chat 继续 fail closed。
7. **不触碰 CUT**：授权仅允许提交候选材料；AI-PM 后续形成正式 CUT 草案，用户仍逐条确认。

以上是设计语义建议，不是已批准的 token claim、数据库表、API 路由或权限码。

## 7. 未决问题

- OQ-01：Goal-chat runtime 的 service identity 由谁签发/轮换/撤销？复用 LMMS service principal 还是 AI-PM 自有身份？
- OQ-02：用户委托由 Product/Project 授权权威签发，还是 AI-PM 自己签发短期 delegation grant？
- OQ-03：Product-scoped handoff 的人类资格到底要求 Product Owner、Product Member，还是 owning Team active human member？不得混淆角色责任与访问资格。
- OQ-04：Project-scoped handoff 采用 Team-wide human visibility，还是显式 Project Member eligibility？与 OwnerScope 的业务意图需对齐。
- OQ-05：delegation 的撤销、过期、权限变更实时生效和审计保留策略是什么？
- OQ-06：是否将身份委托作为 Candidate Intake 协议内的认证上下文，还是独立授权协议/credential exchange？

## 8. 一致性审查

检查结果：**PASS WITH CONDITIONS（同一设计控制会话内审查；非独立评审）**。

- 未将 Product Member/Owner 角色行误判为 Goal-chat service authorization。
- 未将 Team CPK/MCP 通道误判为 Goal-chat REST/service identity。
- 未将个人 CPK 作为用户委托机制。
- 未将服务身份伪装为 HumanActor。
- Product/Project scope 分别处理，Project ExplicitGrant 不自动扩展到 Product。
- 未改任何 auth、token、credential、API、schema、test 或 runtime。
- 未批准或启用任何新协议。

## 9. 后续建议

下一步应先裁决 OQ-01/OQ-02 的身份权威与委托签发责任，再裁决 OQ-03/OQ-04 的 OwnerScope 资格。之后才可把认证/授权语义绑定到 IVP-AI-PM-CANDIDATE-INTAKE-001。在这些裁决前，不要冻结 token claims 或新增 API。

## 10. 精确证据

- AI-PM HEAD：82529535f1356e0e9e5e7954f738a1336a89ca5c
- auth.rs blob：ddb8348655d720be34d44ab36175d26c77123e10
- authz.rs blob：db90d6852dd5529547ba144fd6d02acd3d58cc8b
- device_credential.rs blob：a2bf0312b28cfb922c3d788f59ad142ac13fc0a0
- products.rs blob：e753e621533439f924fd00594b0cca0cf7f0323d
- product.rs blob：a52a749c68914810737f39af366c625cf2eab757
- 0040_product_membership.sql blob：9c35fe4d1f5e99d3e2ac4752e567792c4beadc19
- Central Team Harness credential design blob：8976979d50de0d5496c24c5d2d466ee87c97e18d
- Central MCP protocol blob：bf364162a8a9844c0fa631f61df883874007b5e2
