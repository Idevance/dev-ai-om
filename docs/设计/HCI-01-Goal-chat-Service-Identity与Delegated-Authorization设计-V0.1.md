# HCI-01 Goal-chat Service Identity 与 Delegated Authorization 设计 V0.1

- 日期：2026-12-20
- 状态：**PROPOSED — DESIGN ONLY / NOT OWNER-ACCEPTED**
- Task：DEV-TASK-096
- 适用：HCI-01 Goal-chat 1.0 Alpha → AI-PM Candidate Handoff
- 依赖：HCI-01 Alpha Design Baseline V0.1；Candidate Intake Protocol Draft 0.1.0；DEV-TASK-095 OwnerScope 身份与授权审计
- 本文不定义实现 API、数据库 schema、JWT claims、密钥、路由或部署拓扑。

## 1. 设计目标

建立一个很窄的授权闭环：

> 一个已认证的 Goal-chat workload，只能代表一个明确的、已认证且具备 OwnerScope 访问资格的人类用户，为一个指定 Goal-chat 提交用户在该 Goal-chat 中明确选定的 Candidate Handoff。

这不是通用代理授权系统。它不授权 Goal-chat 代表用户执行 Product/Project 管理，不授权 AI-PM 读取 Goal-chat 原始对话，也不改变 CUT 的用户确认权。

必须分开记录三个事实：

1. **谁在调用**：Goal-chat workload/service identity。
2. **谁授权了**：human delegator principal。
3. **本次允许做什么**：在特定 OwnerScope、特定 Goal-chat 下提交 Candidate Handoff。

OwnerScope 是资源归属上下文，不是授权凭据。请求正文不能自证这三项事实。

## 2. 现状证据与复用判断

DEV-TASK-095 对 AI-PM 精确源码基线 82529535f1356e0e9e5e7954f738a1336a89ca5c 的审计表明：

- Interactive human JWT 可解析为人类 AuthedPrincipal。
- 通用 service JWT 在现有业务 REST principal resolver 中被拒绝；这不等于 LMMS service identity 不能用于新的、明确受限的服务端点。
- Personal CPK 和 Team CPK 只允许 /mcp；个人 CPK 会把调用归为个人 HumanActor，Team CPK 只形成 TeamCredentialActor，二者都不是用户委托。
- Product profile 的人类读取资格以 owning Team 的有效人类成员为基础；Product Member/Owner 是 Product 内部责任角色，不能被解释为 Goal-chat service grant。
- Project 的 TrustedHuman 可见性以 owning Team 的有效人类成员为基础；ExplicitGrant 机器通道则检查显式 Project Member 行。
- 未发现 Goal-chat workload identity、用户委托记录或双主体授权闭环。

复用结论：

| 现有能力 | 处置 |
|---|---|
| LMMS 签发的 service JWT / service principal 语义 | **条件复用**为 workload 身份认证基础；AI-PM 必须为 Candidate Handoff 单独设置窄入口和 audience/client allowlist。当前通用 REST 拒绝行为不应全局放宽。具体 issuer/client 注册与 audience 配置需实现前核验。 |
| Interactive human JWT | 复用为用户在授权操作时的身份认证；不把该 JWT 转交给 Goal-chat runtime，也不把它当长期委托凭据。 |
| Personal CPK | 不复用；它会把机器调用归入个人 HumanActor。 |
| Team CPK | 不复用；它只覆盖 /mcp 的 Team 级工具访问，没有 delegating human 绑定。 |
| Product Member / Project Member | 只按其既有领域语义使用；不能单独当作 delegation grant。 |
| Artifact delegation signer | 不复用为本协议现成授权机制；DEV-TASK-020 记录的 pure signer 缺少持久签发/撤销台账，且 Artifact scope 与 Candidate Handoff scope 不同。只借鉴持久授权记录、幂等、撤销和审计原则。 |

## 3. 推荐模型：Workload Identity + AI-PM 持久化 Delegation Grant

交互顺序：

1. Human user 在 Goal-chat UI 中明确授权指定 Goal-chat instance。
2. UI 通过人类认证会话向 AI-PM 发起授权操作。
3. AI-PM 验证用户和 OwnerScope 资格，并将授权绑定到这一次 handoff 的稳定 handoff_id 与内容指纹。
4. AI-PM 返回一次性 opaque grant reference；该 reference 不是 bearer credential。
5. Goal-chat runtime 使用独立 service JWT、grant reference 和完全相同的 Candidate Handoff 调用 AI-PM。
6. AI-PM 验证 workload、grant、OwnerScope、handoff_id 和内容指纹，并在持久化 Receipt 时原子消费 grant。
7. CUT workflow 仍由 AI-PM 独立负责。

### 3.1 Workload identity

- Goal-chat runtime 使用专用 workload/service principal，不使用 human principal。
- 推荐复用方向：现有 LMMS service-JWT identity mechanism，配置专用 Goal-chat client registration 和 AI-PM-specific audience。
- AI-PM 只在 Candidate Handoff 边界（及必要的 grant 管理入口）接受该 service principal；不得开启通用 service-JWT business REST。
- AI-PM 验证 issuer、signature、audience、client/workload identity、tenant 和 token validity。
- Workload identity 只认证运行中的 Goal-chat service；它不证明哪个用户授权，也不自动授予 OwnerScope 权限。
- Runtime 不接收或保存 human interactive JWT 作为自身 service credential 的替代品。

**条件性：** LMMS issuer/client registration、credential delivery、rotation 和 workload deployment trust 必须在实现前核验。如果现有 service JWT 不能表达专用 audience/client 或无法安全管理 workload credential，则停止并设计专用 workload credential 路径；不得回退到 CPK。

### 3.2 Human delegation and grant issuer

- AI-PM 是 Candidate Handoff 的 resource-side authorization decision point 和 grant authority。
- Human 必须通过现有 human identity channel 认证，并明确授权一个具名 Goal-chat instance 在一个 OwnerScope 下提交本次明确选定的 Candidate Handoff。授权请求绑定 handoff_id 和候选包内容指纹，不是对该 Goal-chat 的长期/通用授权。
- AI-PM 在签发 grant 前检查该 human 对确切 Product 或 Project OwnerScope 的当前资格。
- AI-PM 持久化一次性 delegation grant，并向 Goal-chat application 返回 opaque grant reference。该 reference 不是 bearer credential；只有与已认证的 Goal-chat workload identity 结合才有意义。
- Human JWT 只用于授权操作，不转发给 runtime，也不包含在后续 handoff 请求中。
- 授权界面必须明确展示目标 Product/Project、Goal-chat identity、允许操作和 expiry。笼统的“连接 AI-PM”授权不够。
- Goal-chat 完成阶段的成果选择与授权合并为一次明确用户动作：用户确认本次选定成果并提交。AI-PM grant 绑定该 handoff_id 和内容指纹，runtime 不能用它提交另一份材料或后续 handoff。

### 3.3 Minimal grant semantics

以下是逻辑属性，不是冻结的物理 schema 或 token claims：

| Attribute | Meaning |
|---|---|
| Grant identity | AI-PM-assigned stable opaque grant ID |
| Tenant | Exact tenant boundary |
| Delegating human | Authenticated human principal who granted permission |
| Workload | Exact registered Goal-chat service/client identity |
| Goal-chat | Exact Goal-chat instance ID |
| OwnerScope | Exactly one kind and stable ID: Product or Project |
| Operation | One Candidate Handoff submission only |
| Issued / expires | Grant creation and mandatory expiry |
| Status | Active, Consumed, Revoked or Expired |
| Revocation provenance | Revoker, time and reason/category where available |
| Audit correlation | Grant ID, handoff_id, content fingerprint and resulting receipt_id |

不允许 wildcard Product/Project、all-Goal-chat、arbitrary API、general write、CUT-confirm、Cognition-publish 或 Task-create permission。

一个 grant 只授权一个 handoff。它绑定一个 Goal-chat instance、一个 OwnerScope、一个 handoff_id 和一个候选包内容指纹；成功受理后变为 Consumed。用户修改所选成果或候选包时，必须生成新的 handoff_id 并重新授权。Grant 有短期有限 expiry；具体时长留待物理设计/Owner确认。已受理 Handoff Receipt 仍是不可变历史记录。

### 3.4 Grant scope and authority intersection

有效权限是以下范围的交集：

- authenticated Goal-chat workload identity；
- active delegation grant；
- delegating human 对 OwnerScope 的当前资格；
- exact Goal-chat ID and OwnerScope binding；
- Candidate Handoff operation；
- 本次用户选择证据包含的材料和来源引用；grant 同时绑定该 handoff 的内容指纹。

Grant 不得扩大 delegator 当前权限。AI-PM 在每次 handoff 提交时重新验证 human 的 OwnerScope 资格；即使 grant 尚未到期，成员资格撤销或 OwnerScope 访问丧失也会使其不可用。

## 4. Product and Project eligibility

DEV-TASK-095 表明 Product Member/Owner 与 Project Member 记录不能和 human visibility predicate 混淆。推荐 Alpha eligibility 使用确切 OwnerScope owning Team 的现有 TrustedHuman access predicate，而不是新增 Goal-chat 专用角色。

| OwnerScope | Recommended human eligibility | Additional rule | Failure behavior |
|---|---|---|---|
| Product | Active human member of the Product's owning Team, consistent with current Product profile human-read gate | Product must exist, be in an eligible lifecycle state, and resolve from authoritative Product identity. Product Member/Owner remains a responsibility role, not an automatic grant substitute. | Fail closed if Product identity, owning Team, membership or lifecycle cannot be verified. |
| Project | Active human member of the Project's owning Team, consistent with current TrustedHuman Project visibility | Resolve Project identity and owning Team authoritatively. Do not require a Project Member row for this human TrustedHuman path unless the authoritative Project policy changes. | Fail closed if Project identity, owning Team, membership or lifecycle cannot be verified. |

此建议不授权一个对 linked Project 有访问权的用户创建 Product-scoped grant，反之亦然。Product 和 Project OwnerScope 是独立 grant 类型。Product-scoped Goal-chat 可以关联多个 Project，但 grant 仍限定在 Product；Project-scoped Goal-chat grant 不扩展到 parent/linked Product。

**仍需 Owner 决定：** 是否确认 owning-Team active human membership 是 Product 和 Project Candidate Handoff delegation 的资格标准。如果 Owner 要求仅 Product Member/Owner，则这是有意收紧的产品规则，必须明确写出；不能从现有 read visibility 中默默推导。

## 5. Lifecycle, expiry and revocation

Grant lifecycle 保持简单：

- **Active** — may authorize matching Candidate Handoff submissions.
- **Revoked** — permanently unusable.
- **Expired** — unusable after expires_at.

规则：

1. 仅在 authenticated human authorization ceremony 和成功的当前 OwnerScope eligibility check 后创建 grant。
2. Grant 必须有短期有限 expiry；具体期限是 Owner/运营决策，不允许 indefinite grant。
3. Human 可以 revoke；Goal-chat UI 可发起请求，但 AI-PM 记录并执行撤销。
4. OwnerScope lifecycle closure、tenant disablement、human membership removal、workload identity disablement 或 security suspension 均使 grant 被拒绝。AI-PM 不得仅依赖客户端缓存状态。
5. Grant 成功受理后变为 Consumed；失败且未持久化时可在 expiry 前使用同一 grant 重试。
6. Reauthorization 创建新的 grant identity；revoked/expired/consumed grant 不重新激活。用户修改内容时必须使用新 handoff_id 和新 grant。
7. Revocation 和 handoff use 必须有足够的事务/串行化语义，确保已经提交的 revoke 之后不会再受理 handoff。具体并发机制属于物理设计。
7. Grant reference 不是 secret，不能代替 workload authentication。不得记录 access token 或 credential material。

## 6. AI-PM enforcement sequence

每次提交，AI-PM 必须：

1. 在专用 Candidate Handoff boundary 认证 Goal-chat workload identity。
2. 从 AI-PM durable grant authority 解析 grant reference。
3. 验证 grant Active 且未过期。
4. 验证 grant workload identity 与 authenticated caller 一致。
5. 验证 tenant、Goal-chat ID、OwnerScope kind/id 和 operation 与 grant 完全一致。
6. 重新解析权威 Product/Project identity，验证 delegating human 仍有资格。
7. 验证 handoff_id 幂等性和内容身份，并重新计算/核对 grant 绑定的内容指纹。
8. 按 Candidate Intake contract 验证 Goal-chat completion、user selection evidence 和 source references；这只验证提交声明和引用，不授予更广泛的 source-read access。
9. 在同一可靠受理边界内持久化 handoff、audit record 并消费 grant；只有持久化成功后才能返回 durable receipt。
10. 记录 workload caller 与 delegating human；相同 handoff_id/内容的幂等重试返回原 receipt，即使 grant 已 Consumed 也不能产生第二次受理。

任何不匹配、未知状态、查询失败或授权依赖不可用都必须拒绝/不可用，不得受理。服务器不得从 request OwnerScope、Product/Project ID、Goal-chat ID、selection text 或模型生成声明推断授权。

## 7. Audit and privacy

每次 grant issuance、denial、revocation、expiry observation 和 handoff acceptance/rejection 应能追溯到：

- authenticated workload/client identity；
- delegating human principal；
- tenant and exact OwnerScope；
- Goal-chat ID；
- grant ID；
- operation；
- handoff_id and receipt_id where available；
- decision/outcome and timestamp；
- authorization policy/source version where available。

Audit 不得把 service 错标为 human actor。授权记录不得存储 human access token、workload secret 或不必要的原始对话内容。

Grant 只授权 Goal-chat 提交 handoff payload。它不赋予 AI-PM 持续读取 Goal-chat database、private Subject history、sibling Subjects、attachments 或 external repositories 的权利。来源引用仍只是 provenance。

**Selection evidence trust boundary：** 用户授权操作必须在 Goal-chat UI 展示本次选定成果，并由人类认证会话直接向 AI-PM 授权一个 handoff_id 与候选包内容指纹；AI-PM 将该指纹写入一次性 grant，提交时重新计算/核对。AI-PM 不读取 Goal-chat 私有消息库来重新解释用户的选择，也无法单凭指纹证明 UI 展示与源消息之间的语义对应关系；它信任已认证 Goal-chat workload 按自身权威选择记录构造该包。这样，受损 runtime 不能在授权后替换包内容，但若 UI/授权展示本身被攻陷，仍可能诱导用户授权错误内容。通过明确展示所选成果、一次性 grant、单一 Goal-chat/OwnerScope scope、短期 expiry、撤销、双主体审计和服务端校验限制影响。若 Owner 要求 AI-PM 独立证明每项选择与原始消息的对应关系，必须另立签名选择凭据或受控证明设计；当前没有假定该能力已存在。

## 8. Alternatives considered

| Option | Assessment | Disposition |
|---|---|---|
| Forward the user's interactive JWT with every handoff | Conflates service and human channels, exposes reusable user session material to runtime, and makes revocation/operation scope difficult to audit | Reject |
| Reuse personal CPK | Current semantics attribute calls to a HumanActor; not a service + delegator pair | Reject |
| Reuse Team CPK | /mcp-only Team grant; no human delegator or Candidate Handoff REST authority | Reject |
| Reuse generic service JWT without narrow endpoint authorization | Current business resolver rejects service JWT; generic service status alone is not OwnerScope authority | Reject |
| Signed user assertion minted by Goal-chat | Goal-chat would assert its own delegator/consent unless an authoritative issuer signs it; no such verified contract is established | Reject as standalone mechanism |
| LMMS workload JWT + AI-PM persisted narrow delegation grant | Reuses existing workload identity family conditionally; keeps user authorization at AI-PM, provides revocation/audit and avoids human token forwarding | **Recommended Alpha direction, subject to issuer/registration verification and Owner decisions** |

## 9. Failure and abuse cases

| Case | Required outcome |
|---|---|
| Unknown/unregistered workload | Reject authentication |
| Service token with wrong audience/client/tenant | Reject authentication |
| Human no longer eligible for OwnerScope | Reject authorization even if grant appears Active |
| Grant expired/revoked/unknown | Reject authorization |
| Grant belongs to another Goal-chat or workload | Reject authorization |
| Request OwnerScope differs from grant | Reject authorization; never auto-correct |
| Product or Project identity cannot be resolved | Fail closed |
| Replayed handoff_id with identical content | Return original receipt; no duplicate logical handoff, even if original grant is Consumed |
| Replayed handoff_id with different content | Idempotency conflict; preserve original; require a new handoff_id and fresh grant |
| Grant revoked concurrently with submission | Enforce a clear serialization point; no acceptance after revocation commit |
| Goal-chat selects one outcome but submits extra content | Reject or quarantine according to selection-evidence validation; never silently accept extras |
| AI-PM authorization dependency unavailable | No handoff acceptance; return unavailable/unknown as appropriate |

## 10. Required protocol delta (semantic only)

Candidate Intake Draft 0.1.0 should eventually clarify:

- Caller authentication is the dedicated Goal-chat workload identity; it is not a human JWT or CPK.
- Delegation is represented by an AI-PM-issued one-time opaque grant reference, bound to the authenticated workload, exact Goal-chat/OwnerScope, handoff_id and content fingerprint.
- Delegating human identity is resolved from AI-PM's grant record, not trusted from request body.
- Every handoff revalidates grant status, expiry and current human OwnerScope eligibility.
- Handoff Receipt audit records both workload and delegating human identities.
- Product/Project unsupported or unverifiable scope is rejected.
- Grant reference alone is not a bearer credential and does not grant source-content reads.

暂不增加 concrete request fields、JWT claims、endpoint names、database tables 或 error codes。Transport 和 wire schema 应在 Owner 接受本设计并完成实现证据核验后另行处理。

## 11. Owner decisions required

| ID | Decision | Recommendation | Blocks |
|---|---|---|---|
| D-01 | Is LMMS service JWT the preferred Goal-chat workload identity mechanism? | Yes, conditionally; dedicated client + AI-PM audience; verify issuer/rotation/registration before implementation | Workload identity binding |
| D-02 | Who issues and enforces the human delegation? | AI-PM as resource-side grant authority, using an authenticated human authorization operation | Grant lifecycle |
| D-03 | Human eligibility for Product and Project OwnerScope? | Active human member of the exact owning Team for both; Product Member/Owner role not required for basic eligibility | Product/Project authorization |
| D-04 | Grant cardinality and lifetime? | One grant per handoff_id/content fingerprint; short finite expiry; consumed on durable acceptance; exact expiry duration TBD | Persistence and UX |
| D-05 | Where does the human authorization ceremony occur? | Goal-chat UI initiates a direct human-authenticated AI-PM authorization step; no human token passed to runtime | Grant issuance flow |
| D-06 | What event invalidates grants beyond explicit revoke/expiry? | OwnerScope/tenant disablement, human membership loss, workload disablement and security suspension invalidate use | Runtime enforcement |

## 12. Acceptance and limitations

---

## DEV-TASK-100 技术接入澄清（2026-12-21）

本文 V0.1 的历史设计方向“复用 LMMS service-JWT”保持有效。Infra 集成核验补遗 V0.2 已进一步确认 LMMS 既有 owner bootstrap、service-JWT 签发、精确 owner→audience grant，以及内部 `ServiceJwtCache` / `ResilientClient` 调用路径；同时确认 `idevance_http_client` 的 client_credentials SDK 是另一套机制。

AI-PM 当前已有共享 JWKS 验签基础，但通用业务 principal resolver 仍拒绝 service token（`IAM_PERM_3003`），不能据此认为 Candidate Handoff inbound boundary 已实现。Goal-chat 需要独立 service owner 和精确 `goal-chat → ai-pm` audience grant；AI-PM 需要专用 Candidate Handoff narrow boundary。两项实际部署/实现状态均未由本次只读审计证明。

详见：[Infra 集成核验补遗 V0.2](HCI-01-Goal-chat-Service-Identity与Delegated-Authorization-Infra集成核验补遗-V0.2.md) 与 [DEV-TASK-100 审计报告](../../result/DEV-TASK-100/LMMS-Service-Identity集成核验与Candidate-Intake修正审计-2026-12-21.md)。

本澄清不撤销 DEV-TASK-099 Owner decisions，不改变 one-time delegated grant 语义，不授权实现/配置/凭据操作/测试/部署。


This is a proposed semantic design, not an approved identity protocol or implementation-ready contract. The following remain conditions:

- LMMS service JWT registration, audience and lifecycle must be verified against the current authoritative identity service contract.
- AI-PM needs a narrow service-principal authentication path for Candidate Handoff; generic business REST service-token access remains denied.
- AI-PM needs a durable delegation record and human-authenticated issue/revoke operations; no such Goal-chat-specific implementation is claimed.
- Product/Project eligibility recommendation needs Owner confirmation.
- Exact short grant expiry, revocation concurrency, retention and audit policy need physical design.
- Goal-chat runtime deployment/repository and secure workload credential delivery are not established.

No source, test, schema, token, credential, runtime, API or deployment changes are authorized by this document.

## 13. Evidence

- DEV-TASK-095 closeout: result/DEV-TASK-095/Goal-chat-OwnerScope-身份与授权能力审计-2026-12-20.md
- AI-PM source baseline: 82529535f1356e0e9e5e7954f738a1336a89ca5c
- Central Team Harness credential design: docs/设计/团队级-Harness-凭据-设计-V1-2026-12-19.md
- Existing Artifact delegation design Task: DEV-TASK-020; its persisted issuance/revocation ledger is a separate workstream and not a reusable implementation.
- Candidate Intake semantic protocol: protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md, Draft 0.1.0.

## DEV-TASK-101 — Superseding deployment-boundary decision (2026-12-21)

Owner subsequently confirmed that Goal-chat 1.0 Alpha is an in-process independent domain module within AI-PM, not a separately deployed service. Therefore this document's workload service-JWT and Goal-chat→AI-PM audience-grant design is retained as historical design for a possible future service split, but is **not applicable to the Alpha deployment model**.

The business authorization properties remain: explicit user handoff consent, trusted human identity, exact OwnerScope eligibility, handoff/content binding, replay protection, idempotency and audit. The exact in-process mechanism should be simplified in the physical-contract design rather than mechanically retaining a service-oriented opaque grant.

Current normative direction: [Goal-chat internal-module deployment decision addendum V0.1](HCI-01-Goal-chat内部模块部署边界决策补遗-V0.1.md) and [Candidate Intake Protocol Draft 0.2.4](../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md).
