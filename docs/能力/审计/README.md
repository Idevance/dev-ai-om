# Capability Audits Index

- Status: index only; each audit's own status/approval state lives inside the audit file
- Canonical navigation for cognition/capability documents remains `docs/cognition/README.md`; this file registers read-only capability audits that are not yet listed there.

## Registered audits

| Audit | Date | Subject | Status inside file |
|---|---|---|---|
| [IDEVANCE-EXECUTION-ARCHITECTURE-DESIGN-INVENTORY-AND-CROSS-DOCUMENT-CONSISTENCY-AUDIT-2026-12-15.md](../reports/IDEVANCE-EXECUTION-ARCHITECTURE-DESIGN-INVENTORY-AND-CROSS-DOCUMENT-CONSISTENCY-AUDIT-2026-12-15.md) | 2026-12-15 | 五个实现仓库 + 中央治理仓的 Architecture / Design / Protocol 盘点与跨文档一致性审计 | Read-only audit complete; P0 owner decisions ×3; P1 alignment ×3; no implementation authorization |
| [HDA-03-SEM-RUNNER-BOOTSTRAP-PAYLOAD-CROSS-REPOSITORY-IMPACT-AUDIT-2026-12-15.md](HDA-03-SEM-RUNNER-BOOTSTRAP-PAYLOAD-CROSS-REPOSITORY-IMPACT-AUDIT-2026-12-15.md) | 2026-12-15 | AI-PM dispatch、SEM Data Channel、Runner Bootstrap 三方 payload 契约影响审查；确定 bootstrap_reference 专用字段缺口，并保护 DEV-TASK-016 submit/claim fence | Read-only audit complete; HDA-03 BLOCKED for implementation; provider-owner wire/schema ratification required |
| [AI-PM-HARNESS-DELEGATED-AUTHORIZATION-AUDIT-2026-12-15.md](AI-PM-HARNESS-DELEGATED-AUTHORIZATION-AUDIT-2026-12-15.md) | 2026-12-15 | AI-PM 作为 Harness Delegated Execution 唯一授权根的能力核查：Bootstrap Reference / Delegated Execution Grant 现状、可复用身份/授权机制、MCP API 对照、dispatch 内容边界、测试覆盖；补充 DEV-REVIEW-015 §47 与 SEM-TASKID-AND-HARNESS-DELEGATION-AUDIT（分支），不重复其工作 | Read-only audit complete; RH-01/RH-05 维持 BLOCKED for implementation；无 P0，P1×4 |
| [DEV-TASK-027-TASK-ASSIGNMENT-EXECUTOR-AUTHORIZATION-AUDIT-2026-12-14.md](DEV-TASK-027-TASK-ASSIGNMENT-EXECUTOR-AUTHORIZATION-AUDIT-2026-12-14.md) | 2026-12-14 | Task assignee 资格与执行者授权链（TA-01） | Confirmed P2；independent review = DEV-REVIEW-015 §47 |

其余历史审计（DEV-TASK-027 各 slice、PC/ProjC/KB 基线、outbox 契约等）沿用 `docs/cognition/README.md` 与 `docs/dev/reviews/` 既有索引，不在此重复登记。
