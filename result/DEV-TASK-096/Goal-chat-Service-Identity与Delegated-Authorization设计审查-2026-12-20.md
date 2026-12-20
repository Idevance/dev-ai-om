# DEV-TASK-096 — Goal-chat Service Identity 与 Delegated Authorization 设计审查

- 日期：2026-12-20
- 结论：**AI-APPROVED WITH CONDITIONS（委托设计审查权限）**
- 一致性：**PASS WITH CONDITIONS**
- 审查性质：同一设计控制会话内的整合/一致性审查；不是独立评审。
- 范围：语义设计和文档；无实现、测试、凭据或运行时操作。

## 1. 设计结论

推荐 Alpha 采用：

**独立 Goal-chat workload identity + AI-PM 持久化、OwnerScope 绑定的窄权限 delegation grant。**

1. Goal-chat runtime 作为独立 service principal 认证；不伪装成 HumanActor。
2. LMMS service JWT 可作为 workload identity 的条件复用方向，但必须有独立 client registration、AI-PM 专用 audience 和安全的 credential lifecycle；实现前必须核验。
3. Human 使用现有 interactive identity channel，在授权操作中明确授权指定 Goal-chat instance。
4. AI-PM 作为资源侧 grant authority，核验 human 对精确 Product/Project OwnerScope 的当前资格并持久化 grant。
5. Grant 绑定一个 tenant、一个 delegating human、一个 workload、一个 Goal-chat、一个 OwnerScope 和 Candidate Handoff submit operation；有限期、可撤销。
6. Runtime 后续只携带自身 service credential 与 opaque grant reference；不携带用户 JWT。Grant reference 本身不是 bearer credential。
7. AI-PM 每次 handoff 重新验证 workload、grant、scope、operation 和 human 当前资格，持久化后才 ACK。
8. 审计必须同时记录 workload caller 与 delegating human。
9. 不授予 AI-PM 读取 Goal-chat 私有对话、附件、其他 Subject 或外部 Repository 的权利。
10. CUT 创建、确认、冻结和分发权仍完全属于 AI-PM；Goal-chat 用户选择只授权提交选定材料。

## 2. 关键复用结论

| 能力 | 结论 |
|---|---|
| LMMS service JWT | 条件复用为 workload 身份认证；AI-PM 当前通用 service JWT 业务 REST 拒绝保持不变，只为新 handoff boundary 建立窄入口 |
| Interactive human JWT | 只用于 human 授权操作；不转发给 runtime |
| Personal CPK | 不复用，当前会映射为个人 HumanActor |
| Team CPK | 不复用，限 /mcp Team 工具通道且无 delegating human |
| Product/Project membership | 作为权威 eligibility predicate 的输入，不把角色/成员行直接当作 delegation grant |
| Artifact delegation signer | 不复用；DEV-TASK-020 已记录其纯签名与持久签发/撤销台账缺口，Artifact grant scope 也不同 |

## 3. Product / Project eligibility

推荐 Product 和 Project 的人类 delegator 都使用确切 OwnerScope owning Team 的 active human member predicate，与现有 TrustedHuman read access 方向一致。

- Product Member/Owner 仍是 Product 责任角色，不自动等同于 Handoff delegation eligibility。
- Project Member 行不应被误用为人类 TrustedHuman 的唯一资格来源。
- Product grant 不扩展到 linked Projects；Project grant 不扩展到 Product。
- 无法解析 identity、owning Team、成员资格或生命周期时 fail closed。

这仍需 Owner 确认；如要求 Product Owner/Member-only，应作为明确的产品规则而不是从现有代码推断。

## 4. 设计风险与信任边界

Goal-chat runtime 是候选材料和用户选择记录的权威来源。AI-PM 不通过此授权读取原始私有对话并重新验证每次点击选择；本 Alpha 设计信任已认证 Goal-chat workload 按自己的选择记录生成 handoff。

因此，Goal-chat runtime 被攻陷时，攻击者可能在 grant 限定的单一 Goal-chat/OwnerScope 范围内伪造选择材料。影响通过 workload allowlist、单实例 scope、单一操作、有限 expiry、撤销、双主体审计和 AI-PM 材料校验限制。如果 Owner 要求 AI-PM 独立密码学证明每次用户选择，需要额外的签名选择凭据设计，当前没有假设该能力已存在。

## 5. Owner decisions / conditions

| ID | 决策项 | 推荐方向 | 状态 |
|---|---|---|---|
| D-01 | LMMS service JWT 是否作为 workload identity | 专用 client + AI-PM audience；实现前核验 issuer/rotation/registration | Owner confirmation required |
| D-02 | Delegation issuer | AI-PM 作为资源侧 grant authority | Owner confirmation required |
| D-03 | Product/Project human eligibility | 对确切 OwnerScope owning Team 的 active human member | Owner confirmation required |
| D-04 | Grant cardinality/lifetime | 每个 Goal-chat 一个 OwnerScope grant，可覆盖多个用户选择的 handoff；有限期 | 期限 TBD；方向待确认 |
| D-05 | Human authorization ceremony | Goal-chat UI 发起 direct human-authenticated AI-PM authorization operation；不把 human JWT 传给 runtime | UX/identity integration TBD |
| D-06 | 额外失效条件 | OwnerScope/tenant disablement、membership loss、workload disablement、安全暂停 | 推荐；物理语义待设计 |

## 6. 一致性检查

- OwnerScope 仍是业务归属上下文，不是授权凭据。
- Service identity 与 human delegator 保持分离。
- Personal CPK / Team CPK 未被错误复用。
- Product / Project scope 分开处理。
- 用户选择与 delegation grant 分开：grant 不能提交未选材料。
- Selection evidence trust boundary 与 Goal-chat 私有内容权限边界一致。
- Grant 不授予一般 Product/Project write、CUT confirmation、Cognition publication、Task creation 或 Subject reads。
- Handoff receipt 只表示 AI-PM 已持久化受理，不代表 CUT 已创建或确认。
- 未冻结 API、token claims、DB schema、路由、错误码或传输。
- 未修改实现仓库、测试、凭据或 runtime。

结果：**PASS WITH CONDITIONS**。

## 7. 后续协议工作

Candidate Intake Draft 0.1.0 暂不直接改版。待 Owner 确认 D-01…D-05 的方向后，另行把以下语义增补到协议：

- dedicated Goal-chat workload authentication;
- AI-PM-issued opaque delegation grant reference;
- grant-to-workload/Goal-chat/OwnerScope/operation binding;
- per-handoff grant and current eligibility revalidation;
- dual-principal audit;
- explicit selection evidence trust boundary;
- Product/Project fail-closed behavior.

具体 wire schema、token claims、endpoint、grant persistence schema、expiry duration、revocation concurrency 和 retention 属于后续技术设计/实现准备，不在本次冻结。

## 8. Evidence

- Design baseline: docs/设计/HCI-01-Goal-chat-Service-Identity与Delegated-Authorization设计-V0.1.md
- DEV-TASK-095 report: result/DEV-TASK-095/Goal-chat-OwnerScope-身份与授权能力审计-2026-12-20.md
- AI-PM auth baseline: Idevance/ai-pm@82529535f1356e0e9e5e7954f738a1336a89ca5c
- DEV-TASK-020 artifact delegation issuance ledger design: docs/开发/任务/DEV-TASK-020-制品-委派-签发-台账-设计.md
- Candidate Intake protocol: protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md (Draft 0.1.0; not changed by this Task)
