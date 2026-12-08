# Plans

本目录保存阶段计划、依赖关系、执行顺序、资源考虑、风险响应和计划调整记录。计划是 Goal / Requirements 的实现路径建议，不自动构成实施授权。每份计划应标注基线、假设、依赖、风险、决策门槛、可并行工作和需人类确认的事项。

## DEV-GOAL-001
- [DEV-PLAN-007 — Design-First Portfolio Planning and Batch Execution V1](DEV-PLAN-007-design-first-portfolio-batch-execution-v1.md) — **Active operating plan**; establishes centralized design batches, dependency/conflict review, bounded execution batches, exact-head verification, and documentation reconciliation. It records the Owner's design-first direction but does not activate Proposed Tasks or grant additional implementation/merge/release authority.
- [DEV-PLAN-001 — AI-PM Ecosystem Development Plan](DEV-PLAN-001-ai-pm-ecosystem-development-plan.md) — Proposed，依赖七仓库生态基线，等待 Owner 审查/批准。
- [DEV-PLAN-002 — WorkPackage Persistence and Migration Specification V1.1](DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md) — Owner 已批准的实施设计基线 V1.1；不等于实施、生产迁移或部署授权。
- [DEV-PLAN-003 — WorkPackage 18-Table Technical Implementation Package V0.3](DEV-PLAN-003-workpackage-18-table-technical-implementation-package-v0.3.md) — Current proposed 18-table technical integration package covering the full inventory, service/write paths, migration order, locks, adapters, tests and M0 gates. DEV-DECISION-003 §30 now requires at least one required Outcome Criterion per immutable Revision; deferred enforcement remains a DDL gate. Not executable DDL or implementation authorization. [V0.2](DEV-PLAN-003-workpackage-executable-ddl-package-v0.2.md) retained as historical 14-table proposal.
- [DEV-PLAN-005 — WorkPackage Application Service Contract V0.5](DEV-PLAN-005-workpackage-application-service-contract-v0.5.md) — Owner-approved application-service design baseline under DEV-DECISION-003 §28. This approval does not authorize source implementation, executable DDL, migration or deployment.
- [DEV-PLAN-006 — WorkPackage Evidence and Outcome Physical Model V0.2](DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.2.md) — Owner-approved under DEV-DECISION-003 §29; expands the original 14-table logical inventory to 18 tables, defines immutable evidence/evaluation history, append-only invalidation, typed opaque source identities and two-phase adapter evaluation. DEV-REVIEW-008/009 PASS WITH FOLLOW-UP. Approval is design-only, not DDL freeze or implementation authorization. [V0.1](DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.1.md) retained for history.
- [DEV-PLAN-004 — WorkPackage Table DDL and Constraint Blueprint V0.4](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.4.md) — Current proposed full 18-table physical blueprint. Defines all table columns/types, composite FK tuples, evidence identity, evaluation/invalidation tables, current-evaluation pointer, receipt snapshots, canonical hashes, global cross-table lock order, temporal relation immutability, Milestone baseline sealing, criterion sealing/MVCC and least-privilege trigger contracts. DEV-REVIEW-011 and DEV-REVIEW-013 are author-side (not independent); DEV-REVIEW-013 identifies an Owner decision on zero-required Milestone acceptance criteria. Exact runnable trigger/DDL, two-session execution, Team-membership integration, independent PostgreSQL review, live catalog/M0, role grants and adapter conformance remain. [V0.3](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.3.md) and [V0.2](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.2.md) retained for history.
- [DEV-PLAN-005 V0.4](DEV-PLAN-005-workpackage-application-service-contract-v0.4.md) — Superseded by V0.5; retained for history.
- [DEV-PLAN-005 V0.3](DEV-PLAN-005-workpackage-application-service-contract-v0.3.md) — Superseded by V0.4; retained for history.
- [DEV-PLAN-005 V0.2](DEV-PLAN-005-workpackage-application-service-contract-v0.2.md) — Superseded by V0.3; retained for history.
- [DEV-PLAN-005 V0.1](DEV-PLAN-005-workpackage-application-service-contract-v0.1.md) — Superseded by V0.2; retained for history.
- 对应 [Milestone Register](../milestones/DEV-GOAL-001-milestones.md)。

本计划不自动激活 Milestone 或授权实现、合并、部署和发布。

- [DEV-PLAN-004 V0.3](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.3.md) — Superseded by V0.4; retained for historical 18-table design-index/review context.
- [DEV-PLAN-004 V0.2](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.2.md) — Superseded by V0.3; retained for historical 14-table physical review context.
- [DEV-PLAN-004 V0.1](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.1.md) — Superseded by V0.2; retained for history.
