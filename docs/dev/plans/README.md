# Plans

本目录保存阶段计划、依赖关系、执行顺序、资源考虑、风险响应和计划调整记录。计划是 Goal / Requirements 的实现路径建议，不自动构成实施授权。每份计划应标注基线、假设、依赖、风险、决策门槛、可并行工作和需人类确认的事项。

## DEV-GOAL-001
- [DEV-PLAN-001 — AI-PM Ecosystem Development Plan](DEV-PLAN-001-ai-pm-ecosystem-development-plan.md) — Proposed，依赖七仓库生态基线，等待 Owner 审查/批准。
- [DEV-PLAN-002 — WorkPackage Persistence and Migration Specification V1.1](DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md) — Owner 已批准的实施设计基线 V1.1；不等于实施、生产迁移或部署授权。
- [DEV-PLAN-003 — WorkPackage Executable DDL Package V0.2](DEV-PLAN-003-workpackage-executable-ddl-package-v0.2.md) — Proposed technical package；已纳入 exact-head key inventory 并纠正 migration chain 误报，仍未批准且不是可执行 DDL Freeze。旧版 [V0.1](DEV-PLAN-003-workpackage-executable-ddl-package-v0.1.md) 保留历史。
- [DEV-PLAN-005 — WorkPackage Application Service Contract V0.5](DEV-PLAN-005-workpackage-application-service-contract-v0.5.md) — Owner-approved application-service design baseline under DEV-DECISION-003 §28. This approval does not authorize source implementation, executable DDL, migration or deployment.
- [DEV-PLAN-006 — WorkPackage Evidence and Outcome Physical Model V0.2](DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.2.md) — Proposed 18-table physical model (14-table V1.1 baseline + 4 additions) with immutable evidence, append-only invalidation, deterministic outcome snapshots and two-phase adapter evaluation. DEV-REVIEW-008/009 pass with follow-up; requires separate Owner approval of logical inventory expansion before DEV-PLAN-004 freeze or implementation. [V0.1](DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.1.md) retained for history.
- [DEV-PLAN-005 V0.4](DEV-PLAN-005-workpackage-application-service-contract-v0.4.md) — Superseded by V0.5; retained for history.
- [DEV-PLAN-005 V0.3](DEV-PLAN-005-workpackage-application-service-contract-v0.3.md) — Superseded by V0.4; retained for history.
- [DEV-PLAN-005 V0.2](DEV-PLAN-005-workpackage-application-service-contract-v0.2.md) — Superseded by V0.3; retained for history.
- [DEV-PLAN-005 V0.1](DEV-PLAN-005-workpackage-application-service-contract-v0.1.md) — Superseded by V0.2; retained for history.
- 对应 [Milestone Register](../milestones/DEV-GOAL-001-milestones.md)。

本计划不自动激活 Milestone 或授权实现、合并、部署和发布。

- [DEV-PLAN-004 — WorkPackage Table DDL and Constraint Blueprint V0.2](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.2.md) — Gap-aligned proposed 14-table physical contract; reuses current Requirement/Task/TaskPlan/Milestone/Knowledge capabilities, separates Task and Milestone acceptance, adds the draft-capable Git adapter requirement, and removes out-of-scope Design/ADR anchors. Not approved and not executable DDL.
- [DEV-PLAN-004 V0.1](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.1.md) — Superseded by V0.2; retained for history.
