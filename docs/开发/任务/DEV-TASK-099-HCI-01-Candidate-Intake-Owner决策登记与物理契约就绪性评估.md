# DEV-TASK-099 — Candidate Intake Owner 决策登记与物理契约就绪性评估

- **Task ID:** DEV-TASK-099
- **类型:** DESIGN + DOCUMENTATION + REVIEW
- **Status:** Completed · AI-approved with conditions under explicit Owner delegation
- **Authorization:** Authorized（bounded Owner-decision capture, protocol semantic update and documentation only）
- **Last Updated:** 2026-12-21
- **Execution Links:** `Idevance/dev-ai-om` main；本 Task 文档与 `result/DEV-TASK-099/`；无实现分支/PR

## 1. 目标

依据 Owner 对 DEV-TASK-098 推荐方案的明确授权，登记 Candidate Intake 的 Owner 决策，更新语义协议与治理索引，并判断哪些事项仍阻塞物理契约设计或实现。

## 2. 决策授权来源

Owner 在 2026-12-21 明确回复“授权”，授权 Team Lead 按 DEV-TASK-098 的推荐方案代为作出并登记 Owner 决策。授权范围限于该简报列出的 D-01、D-02、D-03、D-04、D-06、C-01、SEL-01；不得扩展为实现、测试、凭据操作或部署授权。

## 3. 范围内工作

1. 将 DEV-TASK-098 的推荐方案转化为明确 Owner 决策，并保留条件和未知项。
2. 更新 Candidate Intake Protocol，区分已接受语义与尚未满足的物理/证据前置条件。
3. 记录 Product/Project scope、grant、失效、选择证据和身份边界。
4. 评估物理契约设计的剩余门禁，并形成决策记录。
5. 更新协议注册表、目录、Task Register 与状态看板。

## 4. Owner 决策记录

| ID | Owner 决策 | 条件/边界 |
|---|---|---|
| D-01 | **有条件接受 LMMS service JWT 作为 Goal-chat workload identity 的推荐方向。** | 必须使用专用 client registration、AI-PM 专用 audience 和 Candidate Handoff 专用窄接收边界；issuer、registration、audience、rotation、credential delivery、disable/revoke 机制须经 Identity/AI-PM 证据验证。不得全局放宽通用 business REST。证据未齐前不得启用。 |
| D-02 | **接受 AI-PM 作为资源侧 delegation grant authority。** | 人类授权操作直接向 AI-PM 发起；Goal-chat runtime 不接触 human credential；AI-PM 在提交时独立验证并审计双主体。 |
| D-03 | **接受 Product 与 Project 统一采用精确 OwnerScope owning Team 的 active human member 作为 delegating human 资格谓词。** | 仍须由 AI-PM 对 Candidate Handoff operation 独立授权；不得把 Product Member/Owner 或 Project explicit-member 行误作通用 delegation predicate。资格不可验证时 fail closed。 |
| D-04 | **接受一 grant 对应一个 handoff_id + package fingerprint + 唯一 submit operation；grant 有限期、可撤销，durable acceptance 后消费。** | 同身份/同内容重试恢复原 receipt；同身份/不同内容拒绝。精确 TTL、receipt/idempotency retention 与恢复窗口不得臆造，需物理设计提供证据后再定。 |
| D-06 | **接受以下条件均作为拒绝新 handoff acceptance 的失效/暂停触发器：** grant revoke/expiry、delegator 资格丧失、OwnerScope/tenant disablement、workload disablement/revocation、AI-PM/Identity security suspension。 | 每项必须有权威信号源及可验证检查；并发撤销与受理的线性化规则仍待物理设计。已 durable accepted 的 receipt 不因后续撤销而回滚；后续 CUT 草案处理由 AI-PM 独立业务规则决定。 |
| C-01 | **接受 Product-scoped handoff 在 Product 稳定身份及可验证授权契约证明可用前 fail closed。** | 不得以 Project grant、Team CPK 或 Product Member 表替代；Product scope 不因本次决策自动开放。 |
| SEL-01 | **接受当前 selection-evidence trust boundary 用于 Alpha。** | AI-PM 核验 handoff_id + package fingerprint；fingerprint 证明包完整性，不证明 UI 展示与源消息的语义对应。Goal-chat UI 必须展示本次完整候选包并明确选择，保留 provenance 与双主体审计。若未来要求独立语义证明，另立设计。 |

## 5. 未决事项与物理契约门禁

- D-01 的实际 issuer/client/audience/rotation/credential delivery 和 disable/revoke 能力尚无证据；这是实现前阻塞项。
- D-04 精确 TTL、授权后提交窗口、receipt/idempotency retention 与恢复窗口仍未确定。
- D-06 各失效信号的权威数据源、可观察性和撤销/受理并发线性化仍未确定。
- C-01 Product stable identity 与 resource-side authorization operation 尚未证明可用；Product scope 继续 fail closed。
- 传输、端点、线路 schema、canonical serialization、摘要算法、错误码、超时/重试、存储事务、审计字段仍未冻结。
- 物理契约设计可在明确上述未知项的前提下开展；但不得宣称实现就绪。物理设计不得擅自把 TBD 数值或机制写成已实现能力。

## 6. 非目标

- 不实现 workload identity、delegation grant、Candidate Handoff API 或 runtime。
- 不修改 JWT claims、token、credential、数据库/schema/migration/config/infrastructure。
- 不运行测试或 runtime probe，不访问凭据。
- 不创建实现 Task，不创建 PR，不合并、发布或部署。
- 不创建/确认/冻结/分发 CUT。

## 7. 验收条件

- [x] Owner 决策授权来源和范围准确记录。
- [x] D-01、D-02、D-03、D-04、D-06、C-01、SEL-01 均有明确决策及条件。
- [x] 未把条件性决策误写为技术能力已实现或证据已满足。
- [x] Candidate Intake Protocol 与决策记录一致（Draft 0.2.2；§14/§16.11/§17 对账）。
- [x] Product scope fail-closed 保留。
- [x] CUT 与 Candidate Handoff/Receipt 权威边界不变。
- [x] Task Register、状态看板、协议注册表和目录一致。
- [x] 未发生实现、测试执行、凭据访问、API/schema/config 变更、PR/merge/release/deployment。

## 8. 状态日志

| 日期 | 状态变化 | 原因 | Actor |
|---|---|---|---|
| 2026-12-21 | Proposed → In Progress | Owner 明确授权按 DEV-TASK-098 推荐方案登记决策。 | Owner / Team Lead |
| 2026-12-21 | In Progress → Completed | D-01/D-02/D-03/D-04/D-06/C-01/SEL-01 决策登记；协议 Draft 0.2.2 与治理索引更新并回读核验。 | Team Lead under explicit Owner delegation |

## 9. 完成结论

- **Completed · AI-approved with conditions under explicit Owner delegation**。
- Candidate Intake Protocol Draft 0.2.2 已记录 Owner-accepted semantic baseline with conditions。
- 决策证据：[Owner 决策记录与物理契约就绪性评估](../../../result/DEV-TASK-099/Candidate-Intake-Owner决策记录与物理契约就绪性评估-2026-12-21.md)。
- 协议与治理索引已更新；Task 验收条件 8/8 完成。
- 身份技术证据、Product 授权能力、TTL/撤销线性化和物理契约仍是独立门禁。
- 未进行实现、测试执行、凭据访问、runtime probe、API/schema/config 变更、PR/merge/release/deployment。
- 审查来源为同一设计控制会话内一致性审查，不是独立 reviewer review。
- **本 Task 不构成实现授权。**
