# DEV-TASK-103 — Candidate Intake 实现前置条件源码核验

- 日期：2026-12-21
- 结果：**AI-approved with conditions；source consistency PASS WITH CONDITIONS**
- 范围：只读检查 AI-PM master 源码 + dev-ai-om 设计文档；无实现/测试/运行时操作

## 1. 核验结论

**DEV-TASK-102 的核心模块边界成立，且 AI-PM 已有可复用的人类认证门、Project/Product owning-Team 授权规则、事务和审计设施。Candidate Intake 是新业务能力，但不需要新服务、新 crate 或通用 repository/workflow 框架。**

建议未来实现落在 `pm-application::candidate_intake`，由 AI-PM 认证适配层先通过现有人工决策门，再显式传递服务端产生的 actor/context；application service 再校验 exact OwnerScope 并原子持久化 package + receipt + audit。

## 2. 重要修正：Product scope 不必继续 fail-closed

DEV-TASK-102 将 Product scope 暂列为 fail-closed，因为当时尚未证明 Product identity / owning-Team authorization。此次只读核验已找到现成能力：

- Product identity 是 `core.product.id`，并带 `team_id`、`tenant_id`。
- `pm-application::product::product_profile` 对 Product 读取要求 `CallerScope::TrustedHuman`，并通过 `core.product → core.team_member → core.principal` 验证调用者是同一 owning Team 的 active human member。
- Product Member 的 owner/member 角色是责任记录，不是读取 ACL；不能用 `core.product_member.role='owner'` 取代 owning-Team membership。
- Product 写审计已有 `governance.tenant_audit_log` 管线；Project 的 `governance.audit_log` helper 不能用于 Product，因为它要求 Project anchor 并从 Project 推导 tenant。

所以，Product OwnerScope 可以沿用 **interactive/off trusted human + active human owning-Team membership** 规则，不需要额外 Product ACL。DEV-TASK-102 的 Product fail-closed 条件可由本次证据解除；协议已更新为 Draft 0.2.6。此变更不意味着 Product Member Owner 成为授权门，也不改变 OwnerScope 精确匹配原则。

## 3. 认证与调用上下文

- `AuthedPrincipal` 包含 tenant、principal、auth_mode，但不包含 principal kind；`HumanActor` 也不包含 kind。
- 个人 CPK 可产生 AuthedPrincipal/HumanActor，但 `auth_mode=client_credential`；团队 CPK 产生 TeamCredentialActor，不注入个人主体。
- `require_human_decision_context` 是现有正式人工决策门：只接受 `interactive` / `off`，并查 DB 确认 `core.principal.kind='human'`。inactive principal 由 `require_active` 先行拒绝；off 模式只允许 dev/test 环境。
- 因此，不能仅凭类型名 HumanActor 判断可信。必须由已认证 pm-api adapter 调用该门，再显式传递受控 actor/context。application service 仍独立验证 OwnerScope。

## 4. Project / Product OwnerScope

| Scope | 已有权威事实 | Candidate Intake 复用方式 |
|---|---|---|
| Project | `core.project.team_id/tenant_id/status` + `core.team_member` + `core.principal(kind='human', is_active)` | 解析 exact Project；检查 tenant/status；校验 active human owning-Team membership |
| Product | `core.product.team_id/tenant_id` + `core.team_member` + `core.principal(kind='human', is_active)` | 解析 exact Product；校验 `CallerScope::TrustedHuman` 和 active human owning-Team membership |

Project Member / Product Member 角色行不构成 Team-wide 权限的替代来源。机器/委托通道必须 fail closed。

## 5. Application / persistence / audit 结构

- `pm-application` 是 use-case/application-service crate；`lib.rs` 已导出 discovery、product、interaction、ai_context_items 等领域模块。
- 现有项目并不强制所有模块使用 repository-port 抽象；多个 application module 直接使用 SQLx。新增一个聚焦的 `candidate_intake` module 是最小改动方向。
- `interaction::report_interaction` 具备事务内幂等查询、replay audit、业务写入与 commit 模式，可作为交易边界参考。
- Project audit：`governance.audit_log` / `pm_write::append_audit`。
- Product audit：`governance.tenant_audit_log` / Product 模块 transaction-bound audit helper。
- Package、receipt、审计仍需在一个事务中完成。receipt 表、唯一索引和 fingerprint 逻辑是新能力；未发现既有 Candidate Intake 实现。
- Acceptance 本身不需要 Outbox；除非以后明确出现事务外异步事件消费需求。

## 6. 推荐最小实现结构（未授权）

```text
authenticated AI-PM request
  → existing require_human_decision_context
  → controlled Goal-chat / AI-PM composition adapter
  → pm-application::candidate_intake
      → exact Project/Product + active human owning-Team membership check
      → canonical package fingerprint
      → package + receipt + scope-appropriate audit in one transaction
      → idempotent receipt result
```

不创建 public HTTP endpoint、service identity、service-JWT、grant store、new crate、generic repository layer、outbox 或 workflow engine。

## 7. 尚存条件

1. 可信 context 不能由普通 payload 或任意调用模块伪造；实现需通过受控 adapter/constructor 形成边界。
2. Project / Product 使用不同审计管线，二者均须证明与 receipt/package 的事务原子性。
3. schema、唯一索引、canonical serialization/fingerprint、retention、错误封装与并发测试尚未定义。
4. SEL-01 仍在：fingerprint 不证明 UI selection 与来源语义忠实。
5. 本任务没有授权任何实现。

## 8. Source evidence

AI-PM `master` file blob SHA：

- auth.rs `ddb8348655d720be34d44ab36175d26c77123e10`
- support.rs `e37d4d83c0b9f748cf3c786456dca9daddf931e0`
- caller.rs `ee4676ec82072511d3a8275dc8657f3ced79bb4b`
- authz.rs `db90d6852dd5529547ba144fd6d02acd3d58cc8b`
- project_member.rs `3016131a460978db86265f60ab66fe0d2c53e1a4`
- product.rs `a52a749c68914810737f39af366c625cf2eab757`
- pm-application lib.rs `b52d5bf871e80adce8e4375e1d1b9817755c551d`
- pm_write/audit.rs `0e3b2114850a3584b8c0052eb70cc6aca72d856c`
- interaction.rs `baec99495d5b52a94489a5103b3117cd6618b1bb`
- discovery/mod.rs `993c258467eadb0c5f05e51f715e1616854de565`
- ai_context_items.rs `0a4bc4a64764ad215b12d296a169e7bf425a5f86`
- human-gate audit `ab4066f5737469951c1209ec27f1b2ed3f786c0c`

Exact branch head SHA was not independently established; no claim is made about it.

## 9. Review

**AI-approved with conditions; source consistency PASS WITH CONDITIONS.** Review was performed in the same design-control conversation, not by an independent reviewer. Product authorization source evidence is now established and recorded in Protocol Draft 0.2.6. Implementation-specific design and tests remain future gates.

No code, tests, schema, runtime probes, PR, merge, release or deployment were performed.
