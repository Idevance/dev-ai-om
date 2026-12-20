# DEV-TASK-098 — Candidate Intake Owner 决策简报与证据核验

- 日期：2026-12-21
- 结论：**Decision-ready with conditions**；未作 Owner 决策。
- Candidate Intake：Draft 0.2.1；语义基线未启用、未 Owner-accepted、未 implementation-ready。
- AI-PM source baseline：`Idevance/ai-pm@82529535f1356e0e9e5e7954f738a1336a89ca5c`（`master`，2026-12-20 commit；2026-12-21 复核 master HEAD 仍为同一 SHA）。
- 审查性质：同一设计控制会话内的证据复核和一致性审查；不是独立 reviewer review。

## 1. 执行摘要

DEV-TASK-098 完成了 Draft 0.2.0 的旧条款清理，协议版本提升为 **Draft 0.2.1**。核心语义未改变；修正了早期章节仍把 workload identity/delegation 写成 TBD、receipt 示例暗示携带 CUT refs、版本支持仍写 0.1.0、旧 OQ 列表未反映 D-01/D-03/D-04/D-06 等不一致。

现有源码证据支持以下结论：
- LMMS JWT 可被 AI-PM 验签和解析；但当前通用 business REST 的 `resolve_principal` 对 service identity 明确返回 403 `IAM_PERM_3003`。因此不能把 service JWT 直接用于 Candidate Intake，也不能因本设计而全局开放 service REST。
- Team CPK 是独立 Team credential channel，仅允许 `/mcp`，注入 TeamCredentialActor，不注入 HumanActor/AuthedPrincipal；它不是 Goal-chat delegation。
- Product profile TrustedHuman read predicate 基于 owning Team active human membership；Product Member/Owner 是 Product 责任角色，不能替代 delegation eligibility。
- Project TrustedHuman visibility 基于 owning Team active human membership；ExplicitGrant visibility 使用 Project Member 行。二者是不同 caller-scope 语义，不应误读为现成 Goal-chat delegator 授权。
- 当前证据仍未证明 Goal-chat workload identity、human delegation grant、双主体绑定或 Candidate Intake 专用接收边界已实现。

## 2. 精确源码证据

| 仓库文件 | Blob SHA | 复核事实 |
|---|---|---|
| `apps/pm-api/src/auth.rs` | `ddb8348655d720be34d44ab36175d26c77123e10` | LMMS JWT typed identity；service token 在通用业务端点被拒绝；Team CPK /mcp 路径不注入 HumanActor/AuthedPrincipal |
| `crates/pm-application/src/authz.rs` | `db90d6852dd5529547ba144fd6d02acd3d58cc8b` | CallerScope TrustedHuman / ExplicitGrant 分流；Project ExplicitGrant 以 project_member 行判断 |
| `crates/pm-application/src/product.rs` | `a52a749c68914810737f39af366c625cf2eab757` | Product profile 对非 TrustedHuman 隐藏资源；TrustedHuman 通过 owning Team active human membership；Product Member/Owner 角色规则另行管理 |
| `apps/pm-api/src/products.rs` | `e753e621533439f924fd00594b0cca0cf7f0323d` | Product handlers 从服务端 AuthedPrincipal 推导 CallerScope；Product/Project handler 不接受 Goal-chat workload principal |
| `crates/pm-application/src/device_credential.rs` | `a2bf0312b28cfb922c3d788f59ad142ac13fc0a0` | CPK issue/revoke/resolve；Team/Principal owner 分流；当前 Team credential channel 不含 human delegation |
| `migrations/0040_product_membership.sql` | `9c35fe4d1f5e99d3e2ac4752e567792c4beadc19` | Product Member 表保存 Product 责任角色，不是 service delegation grant |

证据来源与 DEV-TASK-095 相同；本次核对 AI-PM `master` HEAD 未变，因此旧报告的精确源码基线仍适用。未执行 runtime probe、未访问或修改凭据。

## 3. Owner 决策简报

### D-01 — Workload identity issuer/channel

**问题：** 是否允许复用 LMMS service JWT 作为 Goal-chat workload identity？

**已知事实：**
- AI-PM 能解析 LMMS JWT 中的 purpose/aud/client_id 等 typed identity 信息。
- 当前通用 business REST 明确拒绝 service identity（403 IAM_PERM_3003）。
- 当前未发现 Goal-chat 专用 client registration、AI-PM audience、轮换/交付路径或 Candidate Intake 专用窄接收边界的实现证据。

**推荐：** 有条件复用 LMMS service JWT，但必须采用独立 client registration、AI-PM 专用 audience 和专用 Candidate Handoff boundary；不改通用 REST service-token 规则。必须证明 issuer、registration、audience、rotation、credential delivery、disable/revoke 机制后才可采用。

**替代方案：** 由 AI-PM/Identity 建立专用 workload credential。优点是边界可独立控制；缺点是新增签发、轮换和运维机制，可能超出 Alpha 最小化目标。

**后果：** D-01 未裁决/证据未齐时，Candidate Handoff workload authentication 不可实现；不能用 Team CPK 或个人 CPK 兜底。

**替代方案与影响：** 使用 AI-PM/Identity 专用 workload credential，隔离性更强但新增签发、轮换和支持成本；继续使用现有通用 service JWT 且不增加专用边界则无法安全接入。

**Owner decision:** Pending.

### D-02 — Delegation grant authority

**问题：** 谁签发并验证一次性 handoff grant？

**推荐：** AI-PM 作为资源侧 grant authority。Human-authenticated session 直接向 AI-PM 发起本次授权；Goal-chat runtime 不接触 human credential。AI-PM 对提交进行重新验证并持久化双主体审计。

**理由：** 资源服务器最适合对自身资源范围、操作和撤销状态做最终授权；避免 Goal-chat 自行签发可被 AI-PM 无法验证的授权。

**后果：** 需要 AI-PM 提供独立 human authorization operation 和 grant lifecycle；其物理 API/schema 不在本 Task 冻结。

**Owner decision:** Pending (design recommendation only).

### D-03 — Human eligibility for Product and Project

**问题：** 授权一个 handoff 的人类资格，应采用 Product Member/Owner、Project explicit member，还是 owning Team active human member？

**源码事实：**
- Product profile 的 TrustedHuman 读取以 owning Team active human membership 为基础。
- Product Member/Owner 角色记录 Product 内部责任，不等同于服务委托资格。
- Project TrustedHuman visibility 以 owning Team active human membership 为基础；ExplicitGrant 则走 Project Member 行。
- 这些现有读取谓词不等于 Candidate Handoff delegation operation authorization。

**推荐：** Product 和 Project 的 delegating human 均采用**精确 OwnerScope owning Team 的 active human member**作为统一资格谓词；AI-PM 仍需独立授权 Candidate Handoff operation。这样与 TrustedHuman 可见性模型保持一致，避免 Product Member/Owner 责任角色和 Project explicit member 被错误地当成通用用户授权。

**替代方案：** Product Owner/Member-only 或 Project explicit-member-only。会把授权资格绑定到领域责任/显式项目成员制度，语义更窄但与现有 TrustedHuman read predicate 不同，且可能导致 Product/Project 行为不一致。

**后果：** Owner 未确认前，不能将推荐 predicate 写成已批准产品规则；身份/成员资格无法验证时 fail closed。

**替代方案与影响：** Product 仅允许 Product Owner/Member、Project 仅允许显式 Project Member，授权面更窄但会偏离 TrustedHuman visibility 基线，且两种 OwnerScope 的用户资格规则不同；Alpha 暂不支持某一 scope 则更简单，但会限制产品范围。

**Owner decision:** Pending.

### D-04 — Grant TTL, consumption and retention

**已定语义：** 一个 grant 只绑定一个 handoff_id + package fingerprint + submit operation；有限期、可撤销；durable acceptance 成功后消费；相同内容重试可恢复原 receipt。

**未定：** 精确 TTL、授权后用户停留/确认延迟、提交重试窗口、receipt/idempotency retention、撤销后正在处理的并发请求处理方式。

**推荐：** 保持短期、一次性、可撤销；不要在缺乏实际 UI 流程和运维窗口证据时拍定分钟数。先收集用户确认到提交的最大合理延迟、网络恢复窗口、服务端处理截止时间和审计保留要求，再由 Owner 决定 TTL 与 receipt retention。Grant TTL 和 receipt retention 是不同参数，不应强制设为同一数值。

**后果：** D-04 未裁决，物理存储/并发/重试 contract 无法冻结。

**替代方案与影响：** 采用较长 TTL 可降低用户授权后提交过期的概率，但扩大 grant 泄露/滥用窗口；采用极短 TTL 可缩小风险窗口，但更容易因用户停留或网络恢复而要求重新授权。应以真实 UX/恢复窗口证据选择，而非直接套用常数。

**Owner decision:** Pending.

### D-06 — Invalidation and suspension triggers

**候选失效条件：**
- grant 被显式撤销或到期；
- delegating human 在精确 OwnerScope owning Team 的 active membership/资格丧失；
- OwnerScope 或 tenant 被停用/关闭；
- Goal-chat workload registration/credential 被禁用、撤销或不再可信；
- AI-PM/Identity 安全暂停或租户安全封锁。

**推荐：** 所有候选条件均作为“拒绝新的 handoff acceptance”的失效信号；每个信号必须有明确权威数据源和可验证检查。不得将 Goal-chat 本地状态当作 AI-PM 授权真源。对于已经 durable accepted 的 handoff，后续撤销不回滚 receipt/CUT；是否阻止后续 CUT draft creation 应由 AI-PM 独立业务规则决定，不能与 grant 消费混为一谈。

**未知：** 当前没有证据证明所有候选信号均可被 AI-PM 实时观察；并发受理与撤销的线性化边界也未设计。

**替代方案与影响：** 若 Alpha 只检查 grant 自身 revoke/expiry 与提交时可读取的身份/OwnerScope 状态，物理实现较简单，但不能承诺所有外部状态变化实时生效；若要求所有候选信号实时失效，则必须建设可靠事件/查询链路并定义并发线性化，成本更高。

**Owner decision:** Pending.

### C-01 — Product OwnerScope authorization readiness

**推荐：** Product-scoped handoff 继续 fail closed，直到稳定 Product identity、tenant/owning Team 解析、当前 human eligibility 与 Candidate Handoff operation authorization 可由 AI-PM 权威验证。不得把 Product Member 表、Team CPK 或 Project grant 当作替代品。

**替代方案与影响：** Alpha 完全不提供 Product-scoped handoff，直到后续版本具备可验证能力；这是最保守且最易审计的选择，但限制 Product-level 使用场景。不得通过 Project grant 或 Team CPK 降级实现。

**Owner decision:** Pending; source capability evidence required.

### SEL-01 — Selection evidence trust boundary

**已定设计事实：** human-authenticated session 直接向 AI-PM 授权 handoff_id + package fingerprint；AI-PM 在提交时核对 fingerprint。AI-PM 不读取 Goal-chat private conversation 来重新解释选择。

**限制：** fingerprint 只证明授权包与提交包内容一致，不证明 UI 展示正确，也不证明该包与源消息语义对应。

**推荐：** Alpha 接受该信任边界，并通过 Goal-chat UI 展示完整候选包、明确用户选择、双主体审计和可追溯 provenance 降低风险。若 Owner 要求独立语义证明，则另立签名选择凭据/证明设计；不要在本 Task 隐含增加复杂协议。

**Owner decision:** Pending.

## 4. 协议一致性清理记录

Draft 0.2.1 已完成以下语义文字清理：
- 旧 §2 不再把 workload identity / delegation 全部标为 TBD；改为 distinct workload principal + human-authenticated authorization + one-time grant，issuer readiness 仍有条件。
- §3 明确 workload/grant/OwnerScope/fingerprint validation 与 durable acceptance。
- §5 receipt 不再包含 CUT refs；CUT references 如需呈现，作为独立后续关联信息。
- §6 调用方、delegating human、grant authority 与 fail-closed 规则对齐 §16。
- §8 幂等身份加入 authenticated workload、tenant、exact OwnerScope 和 fingerprint。
- §10 支持版本更新为 Draft 0.2.1。
- §13 明确 Owner decisions、issuer、eligibility、TTL/revocation、selection trust、physical contract 和单独 implementation authorization 的门禁。
- §14 将过时 OQ 列表改为 D-01/D-02/D-03/D-04/D-06/C-01/SEL-01/PHY-01。
- §16 保留语义主体，仅更新版本标题并声明 §§1–15 已清理。

## 5. 剩余条件

1. Owner 对 D-01、D-02、D-03、D-04、D-06、C-01、SEL-01 作出明确裁决。
2. 任何 workload identity issuer/client/audience/rotation/credential delivery readiness 必须由 Identity owner 提供可核验依据。
3. Product OwnerScope 的权威授权接口必须有精确源码/契约/测试证据；当前不具备此证据。
4. Grant TTL、revocation linearization、receipt/idempotency retention 需要独立物理设计。
5. 传输、API、schema、JWT claims、序列化算法、错误码和测试实现仍未授权。

## 6. 执行范围声明

已完成：Task 098 登记、AI-PM 当前 source baseline 核验、protocol Draft 0.2.1 语义文字清理、决策简报和证据归档准备。

未执行：代码/测试源码变更、测试执行、runtime probe、凭据访问/变更、API/DB/schema/token/config 变更、PR/merge/release/deployment。

**Disposition:** Decision-ready with conditions. This is not Owner acceptance, not independent review, and not implementation authorization.
