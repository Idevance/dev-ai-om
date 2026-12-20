# DEV-TASK-099 — Candidate Intake Owner 决策记录与物理契约就绪性评估

- 日期：2026-12-21
- 授权来源：Owner 明确授权 Team Lead 按 DEV-TASK-098 推荐方案作出并登记 Owner 决策。
- 范围：D-01、D-02、D-03、D-04、D-06、C-01、SEL-01；bounded decision capture / protocol documentation only。
- 结论：**Owner decisions recorded; semantic baseline accepted with conditions. Physical contract and implementation remain blocked by evidence/design gates.**

## 1. 决策摘要

| ID | 决策 | 结果 |
|---|---|---|
| D-01 | 条件性接受 LMMS service JWT 作为 workload identity 方向；专用 client、AI-PM audience、窄 Candidate Handoff boundary；不得全局开放 service JWT。 | **Accepted with conditions**；issuer/rotation/credential delivery 等证据未满足 |
| D-02 | AI-PM 是资源侧 delegation grant authority。 | **Accepted** |
| D-03 | Product/Project 均采用精确 OwnerScope owning Team active human member 作为 delegator eligibility predicate。 | **Accepted**；AI-PM operation authorization 仍独立 |
| D-04 | 一 grant / 一 handoff_id + fingerprint + submit operation；有限期、可撤销、durable acceptance 后消费。 | **Semantic rule accepted**；精确 TTL 与 retention TBD |
| D-06 | grant revoke/expiry、资格丧失、OwnerScope/tenant disablement、workload disablement/revocation、安全暂停均阻止新的 acceptance。 | **Accepted with conditions**；信号权威来源与并发线性化 TBD |
| C-01 | Product stable identity / verifiable authorization 未证明前 Product-scoped handoff fail closed。 | **Accepted** |
| SEL-01 | Alpha 接受 Goal-chat workload 构造 selection package 的信任边界；fingerprint 仅证明完整性，不证明 UI/source semantic correspondence。 | **Accepted with explicit limitation** |

## 2. 具体决策

### D-01 — Workload identity

接受有条件复用 LMMS service JWT 的方向，但仅限专用 client registration、AI-PM 专用 audience 和 Candidate Handoff 专用窄接收边界。不得改变通用 business REST 对 service identity 的拒绝规则。Identity/AI-PM 必须提供 issuer、client registration、audience、rotation、安全交付和 disable/revoke 的可核验证据；未证明前不得启用。

### D-02 — Delegation authority

接受 AI-PM 作为资源侧 grant authority。人类通过现有可信 human-authenticated channel 直接向 AI-PM 发起本次授权；human credential 不传给 Goal-chat runtime。AI-PM 对提交重新验证 grant 与 OwnerScope，并记录 workload caller 和 delegating human 两个主体。

### D-03 — Human eligibility

接受 Product 和 Project 统一采用精确 OwnerScope owning Team 的 active human member predicate。该资格只回答谁可作为 delegating human，不取代 AI-PM 对 Candidate Handoff operation、tenant、workload、grant 和精确 OwnerScope 的独立授权。Product Member/Owner 是 Product 责任角色；Project explicit member 是另一种显式访问路径，二者均不被提升为通用 delegator predicate。无法权威验证时 fail closed。

### D-04 — Grant lifetime and consumption

接受一个 grant 只绑定一个 handoff_id、一个 package fingerprint 和唯一 Submit Candidate Handoff operation；grant 必须有限期、可撤销，成功 durable acceptance 后消费。相同 handoff identity 和内容的恢复重试返回原 receipt；内容不同则冲突拒绝。精确 TTL、授权到提交的 UX 延迟、网络恢复窗口、receipt/idempotency retention 分别设计，不能凭空指定数字，也不能把 grant TTL 与 receipt retention 混为一谈。

### D-06 — Invalidation and suspension

接受以下信号阻止新的 handoff acceptance：grant revoke/expiry、delegator 在精确 OwnerScope 的资格丧失、OwnerScope/tenant disablement、workload registration/credential disablement 或 revocation、AI-PM/Identity security suspension。每项必须有权威信号源、检查时机和可验证行为。撤销与正在处理的提交如何线性化仍待物理设计。已经 durable accepted 的 receipt 不因之后的 grant 撤销回滚；后续 CUT draft creation 由 AI-PM 自身规则决定。

### C-01 — Product fail-closed

接受 Product-scoped handoff 在稳定 Product identity、tenant/owning Team 解析和 resource-side Candidate Handoff authorization 可验证前保持 fail closed。不得用 Project grant、Team CPK 或 Product Member 表降级替代。

### SEL-01 — Selection trust boundary

接受 Alpha 现有 trust boundary：Goal-chat UI 展示并由用户明确选择完整候选包；human-authenticated session 直接向 AI-PM 授权 handoff_id + fingerprint；AI-PM 提交时核验 fingerprint。此机制只证明授权包与提交包一致，不证明 UI 与源消息的语义对应。保留来源 provenance 和双主体审计；若未来要求独立语义证明，另立签名选择证明设计。

## 3. 剩余门禁

1. **Identity evidence:** issuer/client/audience/rotation/credential delivery/disable-revoke 尚未核验。
2. **Product authorization:** Product stable identity 和可验证 resource-side authorization operation 尚未证明；Product scope 继续 fail closed。
3. **Grant operations:** TTL、receipt/idempotency retention、revocation source、并发线性化和恢复窗口尚待设计。
4. **Physical contract:** transport/endpoint/schema/canonicalization/digest/error/retry/transaction/audit contract 未冻结。
5. **Implementation authorization:** 需要独立 Task 和单独 Owner 授权。

## 4. 权威边界保持不变

Candidate Handoff 不是 CUT。AI-PM receipt 只表示持久化受理，不表示 CUT 已创建/确认/冻结/分发。AI-PM 继续拥有 CUT identity/content lifecycle、用户逐条确认、冻结和 dispatch authority；KB/PC/ProjC 独立消费。Goal-chat 不获得持续读取私有对话或其他认知存储的权限。

## 5. 执行范围与审查来源

本次仅进行决策记录和治理文档更新。没有实现代码、测试执行、runtime probe、credential access、API/DB/schema/token/config/infrastructure 变更、PR/merge/release/deployment。审查来源为同一设计控制会话下的决策一致性审查，不声称独立 reviewer review。

**Disposition:** Owner decisions recorded under explicit delegation; semantic baseline accepted with conditions; physical contract not frozen; implementation not authorized.
