# Tasks

本目录保存 AI-PM 自身开发 Task 的执行契约和状态记录。

每个 Task 至少说明：Task ID、关联 Goal / Requirements / Work Items、一级类型、目标、范围/非目标、输入上下文、来源及约束、交付物、验收条件、依赖、风险、影响和可逆性、授权来源、允许工具/操作、禁止事项、Agent Assignment、执行状态、验证证据和审查结果。

Task 一级类型：DISCOVERY、ANALYSIS、DESIGN、IMPLEMENTATION、VALIDATION、REVIEW、DOCUMENTATION、OPERATION。Task 可含多个步骤；只有可独立分派/负责/验收或有独立生命周期时才拆分。Task 自动创建仅限明确授权范围；不预先生成未获明确要求的实现 Task。

## Task Register

以下按 Task ID 升序排列。状态描述的是记录当前状态，不自动授予执行、合并、部署、发布或验收权限。

| Task | 类型 | 当前状态 |
|---|---|---|
| [DEV-TASK-001 — AI-PM 当前状态与差距调查](DEV-TASK-001-current-state-discovery.md) | DISCOVERY | 当前进行中 |
| [DEV-TASK-002 — SEM 集成现状调查](DEV-TASK-002-sem-integration-discovery.md) | DISCOVERY | 初步调查报告已完成；Data Channel R3 独立复审通过，协议 Owner / wire-freeze / merge gates 待处理 |
| [DEV-TASK-003 — Windows / Linux Runner 集成现状调查](DEV-TASK-003-runner-integration-discovery.md) | DISCOVERY | 初步调查报告已完成，Runner host/Data Channel E2E 待处理 |
| [DEV-TASK-004 — Artifact 集成与交付链调查](DEV-TASK-004-artifact-integration-discovery.md) | DISCOVERY | 进行中 |
| [DEV-TASK-005 — LMMS SDK / 服务集成调查](DEV-TASK-005-lmms-integration-discovery.md) | DISCOVERY | 进行中 |
| [DEV-TASK-006 — MCP 接入、安全与结果交付调查](DEV-TASK-006-mcp-integration-discovery.md) | DISCOVERY | 进行中 |
| [DEV-TASK-007 — SEM submit / Run claim 并发竞态确定性复现](DEV-TASK-007-sem-submit-claim-race-validation.md) | VALIDATION | test-only 验证记录；CI/runtime 结果与生产修复边界见 Task/报告 |
| [DEV-TASK-008 — 建立 Harness Task 派发契约标准](DEV-TASK-008-harness-task-dispatch-contract.md) | DOCUMENTATION | 标准已起草并迁移；待独立审查及负责人明确激活 |
| [DEV-TASK-010 — Investigate Current Conversation-to-Work Capabilities](DEV-TASK-010-conversation-to-work-discovery.md) | DISCOVERY | 只读调查现有能力与差距 |
| [DEV-TASK-011 — Design the Conversation-to-Work Intelligence Model](DEV-TASK-011-conversation-to-work-design.md) | DESIGN | 依赖 DEV-TASK-010，形成待审批设计 |
| [DEV-TASK-012 — Investigate Current Repository and Workspace Lifecycle](DEV-TASK-012-workspace-lifecycle-discovery.md) | DISCOVERY | 跨相关仓库只读调查 |
| [DEV-TASK-013 — Design Repository and Task Workspace Lifecycle](DEV-TASK-013-workspace-lifecycle-design.md) | DESIGN | 依赖 DEV-TASK-012 |
| [DEV-TASK-014 — Design Runner Cleanup Authorization and Protocol](DEV-TASK-014-runner-cleanup-contract-design.md) | DESIGN | 依赖 DEV-TASK-012/013 |
| [DEV-TASK-016 — Fix SEM Submit / Run Claim Concurrency Race](DEV-TASK-016-sem-submit-claim-race-fix.md) | IMPLEMENTATION | 已在 ai-pm master 合入；具体验收状态以对应执行报告和 CI 证据为准 |
| [DEV-TASK-017 — 收敛 Harness Task 派发契约独立审查发现](DEV-TASK-017-harness-task-dispatch-contract-review-remediation.md) | DOCUMENTATION | 源 PR #40 修复已完成；迁入本仓库，待独立复核 |
| [DEV-TASK-018 — 完成 AI-PM 已实现功能文档化](DEV-TASK-018-ai-pm-capability-documentation.md) | DISCOVERY + DOCUMENTATION | 进行中；只读源码/测试/CI 盘点，文档写入 dev-ai-om |
| [DEV-TASK-019 — S04 Task Plan UI 治理操作设计](DEV-TASK-019-s04-task-plan-ui-governance-design.md) | DESIGN | In progress；设计草案完成，等待 Owner 审查及产品决策 |
| [DEV-TASK-020 — Artifact 委托签发台账安全设计](DEV-TASK-020-artifact-delegation-issuance-ledger-design.md) | DESIGN | Proposed；仅设计，等待 Owner 激活 |
| [DEV-TASK-021 — S05 真实 Runner 交付与人工验收验证](DEV-TASK-021-s05-real-runner-delivery-acceptance-validation.md) | VALIDATION | Proposed；验证计划，依赖 SEM/Runner 前置门槛 |
| [DEV-TASK-023 — SEM Data Channel R3 并发问题修复](DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md) | IMPLEMENTATION + VALIDATION + REVIEW | R3 修复及 exact-head 独立复审通过；等待 SEM 协议/合并门槛，不代表可集成 |
| [DEV-TASK-024 — Consolidate SEM Client SDK into AI-PM Workspace](DEV-TASK-024-sem-sdk-workspace-consolidation.md) | IMPLEMENTATION | Proposed；依赖 ADR-IDE-001 批准及 Owner 激活 |
| [DEV-TASK-025 — Consolidate Artifact Client SDK into AI-PM Workspace](DEV-TASK-025-artifact-sdk-workspace-consolidation.md) | IMPLEMENTATION | Proposed；Artifact crate 名称已确认 `idevance-artifact-client`；依赖 ADR-IDE-001 批准及 Owner 激活 |
| [DEV-TASK-026 — Isolate AI-PM Frontend Build and Delivery Boundary](DEV-TASK-026-frontend-build-delivery-boundary.md) | IMPLEMENTATION | Proposed；依赖 ADR-IDE-001 批准及 Owner 激活 |
| [DEV-TASK-027 — Define Project Cognition and Knowledge Bootstrap Contract](DEV-TASK-027-project-cognition-knowledge-bootstrap.md) | DISCOVERY + ANALYSIS + DESIGN | **Active**；AUDIT-00 / DESIGN-01 / VALIDATION-01 / REVIEW-01 完成；Owner 决策待处理 |
| [DEV-TASK-028 — Implement Project Cognition Bootstrap Read Model and Intake Recovery](DEV-TASK-028-project-cognition-bootstrap-read-model-and-intake-recovery.md) | DESIGN + IMPLEMENTATION + VALIDATION | **Active（2026-12-08 Owner 已确认）**；分阶段执行，设计文档进入 documentation base 后方可开始源码实现；新迁移须单独审批 |

DEV-TASK-001–006 是调查/规划任务，不授权关联仓库实现、PR 合并、发布或部署。DEV-TASK-008/017 是文档标准及其审查修复记录；标准保持 Proposed，未获负责人明确激活前不得作为生效强制标准。DEV-TASK-027 已获授权开展只读调查、分析和设计，以及在 dev-ai-om 中记录文档；不包含实现授权。其他 Task 的执行须遵守各自的授权边界。

## Capability-audit follow-up boundaries (2026-12-07)

- DEV-TASK-002 and DEV-TASK-003 remain the discovery owners for SEM Data Channel review/default-branch integration and Linux/Windows Runner host integration. Their current audit reconciliation is recorded in those task files; no implementation is authorized.
- DEV-TASK-004 remains the Artifact integration discovery owner. Persisted delegation issuance is split into the design-only DEV-TASK-020; implementation requires a later explicit authorization.
- DEV-TASK-019 is the S04 Task Plan UI governance design task. It does not authorize frontend/backend implementation.
- DEV-TASK-021 defines real S05 SEM/Runner/Delivery/Review/Acceptance validation, but is not executable until its prerequisite gates and environment authorization are satisfied.
- DEV-TASK-027 is the Project Cognition / KB bootstrap discovery-design task. Its six Owner decisions are recorded in DEV-TASK-028; it does not independently authorize implementation.
- DEV-TASK-028 is Active by explicit Owner confirmation (2026-12-08). Exact-source re-audit and implementation planning may proceed; source implementation is gated on the approved design/validation/review content being present on the documentation base. New persistence schema/migrations require separate Owner approval.
- Task registration is not execution approval. Proposed tasks remain inactive until the Owner explicitly activates them; Task-specific explicit activation and scope take precedence.

### DEV-TASK-019 design artifact

- [S04 Task Plan UI Governance Design V1](../../designs/S04-TASK-PLAN-UI-GOVERNANCE-DESIGN-V1.md) — draft for Owner review; not approved for implementation.

DEV-TASK-023 的 R3 并发整改已在 `smark-sem` PR #28 完成并通过 exact-head 独立复审；协议冻结、PR 合并、Runner/AI-PM 集成仍分别受各自门槛与授权约束。
