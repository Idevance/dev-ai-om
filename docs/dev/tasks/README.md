# Tasks

本目录保存 AI-PM 自身开发 Task 的执行契约和状态记录。Task 状态采用下方的受控生命周期字段；状态登记不自动授予执行、合并、部署、发布或验收权限。

每个 Task 至少说明：Task ID、关联 Goal / Requirements / Work Items、一级类型、目标、范围/非目标、输入上下文、来源及约束、交付物、验收条件、依赖、风险、影响和可逆性、授权来源、允许工具/操作、禁止事项、Agent Assignment、执行状态、验证证据和审查结果。

Task 一级类型：DISCOVERY、ANALYSIS、DESIGN、IMPLEMENTATION、VALIDATION、REVIEW、DOCUMENTATION、OPERATION。Task 可含多个步骤；只有可独立分派/负责/验收或有独立生命周期时才拆分。Task 自动创建仅限明确授权范围；不预先生成未获明确要求的实现 Task。本次 DEV-TASK-024–026 是 Owner 于 2026-12-08 明确要求登记的任务；DEV-TASK-024/025 已激活并于 2026-12-08 完成，DEV-TASK-026 保持 Proposed / inactive。


## Task status model

Task status is a controlled lifecycle field, not free-form prose. Every Task record must carry the following independent fields:

- **Status**: `Proposed`, `Ready`, `In Progress`, `Blocked`, `In Review`, `Completed`, `Cancelled`, or `Superseded`.
- **Authorization**: `Not Authorized`, `Authorized`, `Suspended`, or `Revoked`. Authorization is always scope-bound and must link to its source (Owner decision, approved plan, or other explicit authority).
- **Last Updated**: ISO date of the latest meaningful status/evidence change.
- **Execution Links**: relevant repository, PR/issue, branch and exact commit SHA; record each artifact's own status separately from the Task status.

Status meanings:

| Status | Meaning |
|---|---|
| Proposed | Registered for consideration; not ready for execution. |
| Ready | Preconditions/design are satisfied, but execution has not started. |
| In Progress | Authorized work is actively being performed. |
| Blocked | Work cannot safely proceed; record the blocking dependency or decision. |
| In Review | Deliverable is submitted and awaiting required review/acceptance. |
| Completed | Acceptance criteria are met and required acceptance is recorded. |
| Cancelled | Owner or governing authority stopped the Task. |
| Superseded | Replaced by another Task; link the successor. |

Rules:

1. Status and Authorization are orthogonal. `Authorized` does not mean `In Progress`; `In Progress` must never be used without the required authorization.
2. Authorization transitions are separately governed: `Not Authorized → Authorized` requires explicit authority and scope; `Authorized → Suspended/Revoked` requires an explicit stop/revocation decision; `Suspended → Authorized` requires an explicit resume decision. Never infer authorization from a status, PR, branch or dependency becoming ready.
3. `Completed` requires evidence and acceptance; code merged or CI green alone is not sufficient unless the Task's acceptance contract says so.
4. A PR/branch can be `In Progress` while its Task is `Ready`, `Blocked`, or `In Review`. Do not conflate artifact state with Task state.
5. Update the Task file and this register when a meaningful transition occurs. Record date, prior state, new state, reason, evidence and actor in the Task's status log.
6. Proposed design Tasks remain `Not Authorized` unless separately activated. Registration, dependency satisfaction, or a PR existing does not grant execution/merge/release authority.
7. Keep legacy detailed progress notes as evidence, but the controlled Status and Authorization fields are canonical.

Suggested transitions: `Proposed → Ready → In Progress → In Review → Completed`; `In Progress ↔ Blocked`. `Cancelled` and `Superseded` are terminal. A return from `In Review` to `In Progress` must record the review findings.

## Task result and evidence archive

Task execution outputs are separate from Task contracts. In this repository, durable Task-specific reports and evidence are stored at the repository root under `result/<TASK-ID>/`, for example `result/DEV-TASK-030/`.

- Archive substantial implementation reports, independent security/audit reviews, test and CI summaries, validation evidence, investigation reports and other durable deliverables there.
- Each populated directory must contain `README.md` as an artifact index. Record artifact purpose, creation date, provenance (repository, branch, exact commit SHA or run/review identifier), verification status and links.
- Keep the Task file concise: record the outcome, acceptance mapping and relative links to result artifacts. Do not paste long reports into Task definitions or the status board.
- Executor write access to `result/<TASK-ID>/` must be explicitly granted in that Task's handoff. Otherwise the coordinator/designated documentation maintainer archives reviewed submissions. This does not grant permission to edit Task definitions or governance records.
- Do not archive secrets, credentials, personal data, unredacted sensitive logs, caches, build output or temporary files. Large logs/binaries may use approved durable external storage with link, provenance and checksum recorded in the index.

This convention is specific to `dev-ai-om`; implementation repositories are not required to adopt this directory structure.

## Creating and maintaining Tasks

- Start from [TASK-TEMPLATE.md](TASK-TEMPLATE.md); do not invent new status labels or combine Status with Authorization.
- Every Task must include `Status`, `Authorization`, `Last Updated`, `Execution Links`, and a dated status log. If there is no execution artifact, write `None` with the reason.
- Proposed Tasks default to `Not Authorized`. Activation must cite an explicit Owner decision or other authority and state the exact scope; design approval does not authorize implementation.
- Use `In Review` when the Task deliverable is submitted for a defined review/acceptance gate. Keep PR/branch state in Execution Links, not as a substitute for Task Status.
- When migrating legacy records, preserve historical notes and identify superseded snapshots explicitly. Do not infer a transition solely from a branch or PR existing.

## Operational status board

See [Task Status Board](STATUS-BOARD.md) for the current active queue, blocked work, dispatch gates and recent completions. Individual Task files remain the canonical status authority.

## Task Register

以下按 Task ID 升序排列。状态描述的是记录当前状态，不自动授予执行、合并、部署、发布或验收权限。

| Task | 类型 | 当前状态 |
|---|---|---|
| [DEV-TASK-001 — AI-PM 当前状态与差距调查](DEV-TASK-001-current-state-discovery.md) | DISCOVERY | **In Progress · Authorized** — read-only discovery |
| [DEV-TASK-002 — SEM 集成现状调查](DEV-TASK-002-sem-integration-discovery.md) | DISCOVERY | **In Progress · Authorized** — discovery reconciliation and remaining integration gates |
| [DEV-TASK-003 — Windows / Linux Runner 集成现状调查](DEV-TASK-003-runner-integration-discovery.md) | DISCOVERY | **In Progress · Authorized** — host/Data Channel E2E evidence remains open |
| [DEV-TASK-004 — Artifact 集成与交付链调查](DEV-TASK-004-artifact-integration-discovery.md) | DISCOVERY | **In Progress · Authorized** — remaining cross-service/acceptance evidence |
| [DEV-TASK-005 — LMMS SDK / 服务集成调查](DEV-TASK-005-lmms-integration-discovery.md) | DISCOVERY | **In Progress · Authorized** — remaining registry/runtime evidence |
| [DEV-TASK-006 — MCP 接入、安全与结果交付调查](DEV-TASK-006-mcp-integration-discovery.md) | DISCOVERY | **In Progress · Authorized** — API parity and delivery/security evidence remain |
| [DEV-TASK-007 — SEM submit / Run claim 并发竞态确定性复现](DEV-TASK-007-sem-submit-claim-race-validation.md) | VALIDATION | **In Progress · Authorized** — test-only commit exists; runtime/CI evidence pending |
| [DEV-TASK-008 — 建立 Harness Task 派发契约标准](DEV-TASK-008-harness-task-dispatch-contract.md) | DOCUMENTATION | **In Review · Authorized** — standard document awaits independent review; standard activation remains separate |
| [DEV-TASK-010 — Investigate Current Conversation-to-Work Capabilities](DEV-TASK-010-conversation-to-work-discovery.md) | DISCOVERY | **Proposed · Not Authorized** — not dispatched |
| [DEV-TASK-011 — Design the Conversation-to-Work Intelligence Model](DEV-TASK-011-conversation-to-work-design.md) | DESIGN | **Proposed · Not Authorized** — depends on DEV-TASK-010 |
| [DEV-TASK-012 — Investigate Current Repository and Workspace Lifecycle](DEV-TASK-012-workspace-lifecycle-discovery.md) | DISCOVERY | **In Review · Authorized** — discovery report delivered; Owner review/acceptance pending |
| [DEV-TASK-013 — Design Repository and Task Workspace Lifecycle](DEV-TASK-013-workspace-lifecycle-design.md) | DESIGN | **In Review · Owner decisions accepted** — all six lifecycle decisions approved; DEV-REVIEW-022 PASS for exact cross-task design consistency (coordinating documentation review only); platform/security gates remain; implementation not authorized |
| [DEV-TASK-014 — Design Runner Cleanup Authorization and Protocol](DEV-TASK-014-runner-cleanup-contract-design.md) | DESIGN | **In Review · V1.3.1 精确文本已获 Owner 批准** — DEV-REVIEW-023 CHANGES_REQUIRED before protocol freeze; V1.3.1 Owner-approved exact text incorporates R-1…R-16 and scenarios 56–67; OR-01…OR-09 remain Owner-approved; one Owner unified confirmation; OR-03 release-completion evidence and R-2 Windows/Linux capability gates remain; no protocol freeze/destructive implementation |
| [DEV-TASK-016 — Fix SEM Submit / Run Claim Concurrency Race](DEV-TASK-016-sem-submit-claim-race-fix.md) | IMPLEMENTATION | **In Review · Authorized** — validation evidence recorded; final Task acceptance pending |
| [DEV-TASK-017 — 收敛 Harness Task 派发契约独立审查发现](DEV-TASK-017-harness-task-dispatch-contract-review-remediation.md) | DOCUMENTATION | **In Review · Authorized** — migrated documentation awaits independent review |
| [DEV-TASK-018 — 完成 AI-PM 已实现功能文档化](DEV-TASK-018-ai-pm-capability-documentation.md) | DISCOVERY + DOCUMENTATION | **In Progress · Authorized** — read-only source/test/CI audit and documentation |
| [DEV-TASK-019 — S04 Task Plan UI 治理操作设计](DEV-TASK-019-s04-task-plan-ui-governance-design.md) | DESIGN | **In Review · Authorized** — design decisions approved; independent review/design closure pending; implementation not authorized |
| [DEV-TASK-020 — Artifact 委托签发台账安全设计](DEV-TASK-020-artifact-delegation-issuance-ledger-design.md) | DESIGN | **Proposed · Not Authorized** — design only, awaiting activation |
| [DEV-TASK-021 — S05 真实 Runner 交付与人工验收验证](DEV-TASK-021-s05-real-runner-delivery-acceptance-validation.md) | VALIDATION | **Proposed · Not Authorized** — validation plan only; prerequisites/activation pending |
| [DEV-TASK-022 — Runner Evidence to AI-PM Cognition Integration Design](DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md) | ARCHITECTURE + INTEGRATION DESIGN | **In Progress · Authorized** — design revision only; two independent reviews conditional; implementation not authorized |
| [DEV-TASK-023 — SEM Data Channel R3 并发问题修复](DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md) | IMPLEMENTATION + VALIDATION + REVIEW | **In Review · Authorized** — R3 remediation/review complete; protocol and merge gates remain separate |
| [DEV-TASK-024 — Consolidate SEM Client SDK into AI-PM Workspace](DEV-TASK-024-sem-sdk-workspace-consolidation.md) | IMPLEMENTATION | **Completed · Authorized**；AI-PM PR #53 与 SEM PR #36 已合并，PA-07/PA-08 通过 |
| [DEV-TASK-025 — Consolidate Artifact Client SDK into AI-PM Workspace](DEV-TASK-025-artifact-sdk-workspace-consolidation.md) | IMPLEMENTATION | **Completed · Authorized**；AI-PM PR #53 与 Artifact Service PR #36 已合并，PA-07/PA-08 通过 |
| [DEV-TASK-026 — Isolate AI-PM Frontend Build and Delivery Boundary](DEV-TASK-026-frontend-build-delivery-boundary.md) | IMPLEMENTATION | **Proposed · Not Authorized**；Owner 明确暂不激活 |
| [DEV-TASK-027 — AI-PM Domain Object Inventory and Cross-Repository Sharing Audit](DEV-TASK-027-domain-object-audit.md) | DISCOVERY + ANALYSIS + DOCUMENTATION | In Progress · Authorized (audit only)；WorkPackage Persistence Specification V1.0 独立审查已完成，V1.1 已获 Owner 批准为实施设计基线；Domain Object Inventory 独立复审、Outbox 运行时验证和最终 source/API 对账仍待完成；已新增 PC/ProjC/KB 实现基线报告（ai-pm master `1e85c77d`），不改变剩余审计门槛 |
| [DEV-TASK-028 — Project Cognition Bootstrap Read Model and Intake Recovery](DEV-TASK-028-project-cognition-bootstrap-read-model-and-intake-recovery.md) | DESIGN + IMPLEMENTATION + VALIDATION | **Proposed · Not Authorized**；等待 Domain Object / WorkPackage 模型调整完成及 Owner 重新激活 |
| [DEV-TASK-029 — Migrate AI-PM Service Contracts to crates.io Registry Dependencies](DEV-TASK-029-ai-pm-crates-io-contract-migration.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Blocked · Suspended**；Owner 暂停，恢复前需新的明确授权 |
| [DEV-TASK-030 — TEAM-COLLAB-GREENFIELD-002 Security Boundary Closure](DEV-TASK-030-team-collab-security-boundary-closure.md) | IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Completed · Owner Accepted 2026-12-11**；PR #57 已合并至 feature base，merge commit `196100922dfbe89a06860218aeec00b6457a0699`；独立 exact-head review **PASS**，46/46 targeted tests；P0/P1 安全发现闭环；PR #55 合并授权仍独立 |
| [DEV-TASK-031 — Domain Object Target Model Closure](DEV-TASK-031-domain-object-target-model-closure.md) | ANALYSIS + DESIGN + DOCUMENTATION + REVIEW | **Proposed · Not Authorized**；依赖 DEV-TASK-027、030 收口，形成统一领域对象基线 |
| [DEV-TASK-032 — WorkPackage Implementation Readiness Design](DEV-TASK-032-workpackage-implementation-readiness-design.md) | ANALYSIS + DESIGN + VALIDATION + REVIEW | **Proposed · Not Authorized**；依赖 DEV-TASK-031，整合 DEV-PLAN-002–006 并形成可实施包 |
| [DEV-TASK-033 — Product Cognition Product-Scope Design Closure](DEV-TASK-033-product-cognition-product-scope-design.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Proposed · Not Authorized**；依赖 DEV-TASK-031，将现有 Project-scoped PC 迁移至 Product-scoped 目标模型 |
| [DEV-TASK-034 — Project Cognition Domain and Bootstrap Design](DEV-TASK-034-project-cognition-domain-and-bootstrap-design.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Proposed · Not Authorized**；依赖 DEV-TASK-031/027；收口现有 ProjC 完整性、证据新鲜度与 Bootstrap/Intake Recovery；不激活 DEV-TASK-028 |
| [DEV-TASK-035 — Knowledge Base Authority and Team-Sharing Design](DEV-TASK-035-knowledge-base-authority-and-team-sharing-design.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Proposed · Not Authorized**；依赖 DEV-TASK-031/030/027，收敛现有 KB 双体系、Team 共享与正文权威迁移 |
| [DEV-TASK-036 — Cross-Repository Integration Contracts Design](DEV-TASK-036-cross-repository-integration-contracts-design.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW | **Proposed · Not Authorized**；刷新 ai-pm/SEM/Runner/Artifact/MCP 协议与集成基线 |
| [DEV-TASK-037 — AI Collaboration and Task Execution Workflow Design](DEV-TASK-037-ai-collaboration-task-execution-workflow-design.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW | **Proposed · Not Authorized**；依赖 Domain Object、WorkPackage 与跨仓契约基线 |
| [DEV-TASK-038 — TEAM-COLLAB-GREENFIELD-001 Project-Team Ownership & Team-wide Collaboration](DEV-TASK-038-team-collab-greenfield-implementation.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **In Review · Authorized**；ai-pm#55 已于 2026-12-13 合并，final HEAD `9be98170`，merge `44bd2be64838032f409708d817d80c7959c0ded3`；CI Tiered / PA-07 / PA-08 在 final HEAD 报告 SUCCESS；Owner Task acceptance pending；DEV-TASK-043 review identity provenance 尚待确认 |
| [DEV-TASK-039 — Normalize Task Lifecycle Records and Status Views](DEV-TASK-039-task-lifecycle-normalization.md) | DOCUMENTATION + VALIDATION | **In Review · Authorized** — metadata/register/board normalized; Owner confirmation of missing DEV-TASK-009/015 records remains |
| [DEV-TASK-040 — Project Goal Test Human-Decision Channel Alignment](DEV-TASK-040-project-goal-test-human-channel.md) | ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW | **In Review · Authorized** — test-only fixture correction at ai-pm#55 HEAD `dde41297`; exact-head independent review PASS on the isolated test fix; Owner Task acceptance pending |
| [DEV-TASK-041 — MCP Protected-Decision Permission Mapping Reconciliation](DEV-TASK-041-mcp-protected-decision-permission-mapping.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Proposed · Not Authorized** — investigate mapping/comment contract; no behavior change authorized |
| [DEV-TASK-042 — Knowledge Confirmation Owning-Team Authority Consistency Audit](DEV-TASK-042-knowledge-confirmation-team-authority.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Proposed · Not Authorized** — audit application-service and REST/MCP authorization parity |
| [DEV-TASK-043 — PR #55 Exact-Head Independent Final Review](DEV-TASK-043-pr55-independent-final-review.md) | REVIEW + VALIDATION + DOCUMENTATION | **In Review · Authorized** — final-head review comment at `9be98170` reports PASS (no P0/P1/P2; seven P3); GitHub event is COMMENTED under PR-author account, so independent reviewer provenance is not established by metadata; PR #55 merged as `44bd2be6`; Owner acceptance pending |
| [DEV-TASK-044 — Prevent Machine Credentials from Inheriting Team-wide Authority](DEV-TASK-044-machine-credential-team-authority.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Accepted · Owner-approved design** — P1 machine-channel Team-wide authority boundary; DEV-TASK-046/047 implementation and test deliverables In Review; DEV-TASK-048 remains Proposed / Not Activated |
| [DEV-TASK-045 — Scope Project Manager Authority to the Owning Team](DEV-TASK-045-project-manager-owning-team-scope.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Accepted · Owner-approved design** — P2 Project Member Owner is responsibility-only; DEV-TASK-049 implementation and tests In Review |
| [DEV-TASK-046 — Team-wide authority channel fix](DEV-TASK-046-team-authority-channel-fix.md) | IMPLEMENTATION | **In Review · Authorized** — commit `e8cf431b`; 124/124 local regression checks; exact-head PA-07/PA-08 pass |
| [DEV-TASK-047 — Team-wide authority channel tests](DEV-TASK-047-team-authority-channel-tests.md) | TEST + VALIDATION | **In Review · Authorized** — commit `2b2af6dd`; 130 API + 10 service/repository tests pass |
| [DEV-TASK-048 — Team-wide authority independent review](DEV-TASK-048-team-authority-independent-review.md) | INDEPENDENT REVIEW + VALIDATION | **Proposed · Not Activated** — intentionally not dispatched |
| [DEV-TASK-049 — Project Member Owner authority fix](DEV-TASK-049-project-member-owner-authority-fix.md) | IMPLEMENTATION + TEST | **In Review · Authorized** — commit `dde41297`; 154 API + 12 service/repository + 333 workspace tests pass |
| [DEV-TASK-050 — Team-wide machine-channel read gaps](DEV-TASK-050-project-member-roster-channel-boundary.md) | IMPLEMENTATION + TEST + VALIDATION | **In Review · Owner Authorized** — implementation and regression tests are in merged ai-pm PR #55 (final HEAD `9be98170`, merge `44bd2be6`); PA-07 `48560397745` / PA-08 `48560397750` SUCCESS at implementation HEAD `61196442`; DEV-TASK-043 final review reports integrated PR PASS, but reviewer provenance remains unverified; Owner Task acceptance pending |
| [DEV-TASK-051 — F-1 run execution-authorization channel remediation](DEV-TASK-051-run-execution-authorization-channel-fix.md) | IMPLEMENTATION + TEST + VALIDATION + DOCUMENTATION | **Completed · Owner Accepted 2026-12-11** — DEV-REVIEW-016 PASS at implementation HEAD `6f661485`; PA-07 / PA-08 exact-head SUCCESS; R-F-1 correction accepted, R-F-2/R-F-3 retained as non-blocking follow-ups; PR #55 subsequently merged 2026-12-13 as `44bd2be64838032f409708d817d80c7959c0ded3` |
| [DEV-TASK-052 — Windows Runner Workspace Path and Rollback Safety](DEV-TASK-052-window-runner-workspace-rollback-safety.md) | IMPLEMENTATION + TEST + VALIDATION + DOCUMENTATION | **In Review · Authorized** — [window-runner PR #12](https://github.com/Idevance/window-runner/pull/12) @ `cdc3ced4`; exact-head Windows CI #48735410333 SUCCESS (89 Core + 147 Windows tests in both configurations); awaiting PR review / Owner Task acceptance |
| [DEV-TASK-053 — Extract AI-PM Frontend into an Independent Repository](DEV-TASK-053-frontend-repository-extraction.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Completed** — [ai-pm PR #59](https://github.com/Idevance/ai-pm/pull/59) merged; independent repository migration accepted; source cleanup subsequently completed via [ai-pm PR #60](https://github.com/Idevance/ai-pm/pull/60) (`515e2d1c`); independent Frontend CI remains paused; [follow-up report](../reports/ai-pm-frontend-separation-followup-2026-12-12.md) |
| [DEV-TASK-054 — Reconcile ACP-07 Run Re-Authorization Approver Authority](DEV-TASK-054-acp07-approver-authority-reconciliation.md) | DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION | **In Review · Authorized (read-only)** — ACP-07 source reconciliation delivered; recommends owning-Team Owner only for protected Run deadline re-authorization; Owner decision pending |
| [DEV-TASK-055 — Deny ExplicitGrant Access to Soft-Deleted Projects](DEV-TASK-055-explicitgrant-deleted-project-visibility.md) | IMPLEMENTATION + TEST + VALIDATION + DOCUMENTATION | **In Review · Authorized** — implementation/test commits `832afa34` / `e8a9aedc` / `8b4aea80` are in ai-pm PR #55 final HEAD `9be98170`, merged as `44bd2be6`; exact final-head acceptance/independent review and Owner Task acceptance remain pending |
| [DEV-TASK-056 — WS-0 Cross-Repository Contract Evidence and Baseline Confirmation](DEV-TASK-056-ws0-contract-ratification-closeout.md) | REVIEW + ANALYSIS + DOCUMENTATION | **In Review · Authorized (bounded documentation/read-only evidence)** — V1.3.1 exact text Owner-approved; V0.1 dispositioned ACCEPT WITH CHANGES; V0.2 (commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`, blob `b355709406893c0fbb660725bf14de9729b74c3f`) passed follow-up review DEV-REVIEW-025 and is Owner-confirmed with conditions C-1…C-5; the C-4/C-5 bounded textual revision [V0.3](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) (commit `7277c32`, blob `e16dd37631edfba260c337c097b78c73672a7025`) passed follow-up review DEV-REVIEW-026 and is Owner-confirmed as the unified WS-0 logical contract baseline (read as V0.2 with conditions as implemented; C-5 re-review precondition satisfied); awaiting Owner Task acceptance; OR-03, R-1 and R-2 gates remain; no implementation/protocol freeze |
| [DEV-TASK-057 — WS-1 AI-PM Cleanup Authorization Authority and Reservation Ledger](DEV-TASK-057-ws1-ai-pm-cleanup-authorization-authority.md) | IMPLEMENTATION + VALIDATION + REVIEW | **Proposed · Bounded preparation authorized（Owner 2026-12-13）** — [Task Contract V0.1](DEV-TASK-057-ws1-task-contract-v0.1.md) 已起草，DRAFT / NOT DISPATCHABLE；N-4 为 OWNER_DECISION_REQUIRED；实现/Schema/测试/R-2 探针未授权 |
| [DEV-TASK-058 — WS-2 SEM Cleanup Relay and Release-Completion Evidence](DEV-TASK-058-ws2-sem-cleanup-relay-release-evidence.md) | IMPLEMENTATION + VALIDATION + REVIEW | **In Progress · Bounded specification only（Owner 2026-12-13）** — OR-03 V0.6 Proposed（DEV-REVIEW-029 整改版，当前唯一审查目标）：`StartedAndIncluded` 逐出 F5 成功前提（仅零启动 unbound 可 F5；已启动转 bound F4 或 `release_uncertain`）、Phase A F5 仅满足 gate 2、双层序列分区与 ACK 闭环、R-13 恢复单调性、`execution_stream_id` sealed stream、终态不可逆；V0.5（blob `8ba9ff25…`）为历史版本；待独立复核与 Owner 精确 blob 确认；Phase B 依赖 SEM 2.0；代码/API/Schema/迁移未授权 |
| [DEV-TASK-059 — WS-3 Windows Runner Resource Boundary and Cleanup Journal](DEV-TASK-059-ws3-windows-runner-cleanup-enforcement.md) | IMPLEMENTATION + VALIDATION + REVIEW | **Proposed · Not Authorized** — blocked by WS-0/1/2/5 contracts and Windows capability review |
| [DEV-TASK-060 — WS-4 Linux Runner Resource Boundary and Cleanup Journal](DEV-TASK-060-ws4-linux-runner-cleanup-enforcement.md) | IMPLEMENTATION + VALIDATION + REVIEW | **Proposed · Not Authorized** — blocked by WS-0/1/2/5 contracts and Linux capability review |
| [DEV-TASK-061 — WS-5 Content Inventory and Git Preservation Capability](DEV-TASK-061-ws5-content-inventory-git-preservation.md) | DESIGN + IMPLEMENTATION + VALIDATION + REVIEW | **In Progress · Bounded specification only（Owner 2026-12-13）** — Git preservation V0.5 Proposed（DEV-REVIEW-029 整改版，当前唯一审查目标）：封堵容器根 `NotApplicable` 绕过、补全 S1–S7 linked-worktree/Git 数据保留、R-16 矩阵扩充并封堵 `NotApplicable` 绕过、`owner_generation` 证据契约收紧、验收场景编号勘正、§5 模板同步、N-4 争议标的更正（AI-PM `resource_id`/`resource_generation`，仍 Owner 未决）；V0.4（blob `82cff0e2…`）为历史版本；实现/Schema/测试/平台探针未授权 |
| [DEV-TASK-062 — WS-6 Cross-Platform Conformance, Fault Injection and Recovery](DEV-TASK-062-ws6-cross-platform-conformance-fault-injection.md) | VALIDATION + REVIEW + DOCUMENTATION | **Proposed · Not Authorized** — depends on WS-1 through WS-5; isolated test environment authorization required |
| [DEV-TASK-063 — WS-7 Independent Security Review and Platform Capability Sign-Off](DEV-TASK-063-ws7-independent-security-review-capability-signoff.md) | REVIEW + VALIDATION + DOCUMENTATION | **Proposed · Not Authorized** — requires WS-6 evidence and genuinely independent reviewer |
| [DEV-TASK-064 — Domain Object ↔ CodeGraph Tag Association Feasibility Audit](DEV-TASK-064-domain-object-codegraph-tag-audit.md) | DISCOVERY + ANALYSIS | **In Review** — audit delivered 2026-12-13, report at `result/DEV-TASK-064/` (`8a4b911`); expert review + Owner acceptance pending |
| [DEV-TASK-065 — SEM Runner Dispatch First-Mile (D-1) Design and Independent Review](DEV-TASK-065-sem-runner-dispatch-first-mile-design.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **In Review · Authorized (read-only design only)** — report delivered; independent review and Owner decisions pending; no implementation authorized |
| [DEV-TASK-066 — Product PC WP1-A Physical Schema and Migration](DEV-TASK-066-product-pc-wp1a-physical-schema-migration.md) | IMPLEMENTATION + VALIDATION | **Cancelled · Authorization Revoked (2026-12-17)** — superseded by `IV-COG-REWRITE-001/002`; ai-pm PR #64 closed without merge; branch `feat/product-pc-wp1a-schema` deleted at Owner request; PR commits/review history and WP1-A evidence retained |
| [DEV-TASK-067 — Product Cognition V1 Service Domain and Persistence Design](DEV-TASK-067-product-cognition-v1-service-design.md) | ANALYSIS + DESIGN | **In Progress · Authorized (bounded design/documentation only)** — Owner instructed to proceed 2026-12-17; PC-only first-principles design in `Idevance/dev-ai-om`; no implementation, schema, database selection or API work authorized |
| [DEV-TASK-069 — SJA-02 Background Service JWT Renewal Integration](DEV-TASK-069-sja-02-background-service-jwt-renewal.md) | DISCOVERY + ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Completed · Owner accepted 2026-12-18** — [infra PR #76](https://github.com/Idevance/infra/pull/76) squash-merged as `879a267c781fff4a4c4678f64ff36c8047c5b8f1` from exact reviewed head `aea10495`; exact-head CI 5/5 SUCCESS; [DEV-REVIEW-069 PASS](../reviews/DEV-REVIEW-069-dev-task-069-sja-02-independent-review-result-2026-12-18.md); F-01/F-02 accepted as non-blocking P3; no version bump/release/deployment |
| [DEV-TASK-070 — SJA-03 HTTP 401 One-Time Service JWT Recovery](DEV-TASK-070-sja-03-service-jwt-401-one-time-recovery.md) | DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION | **In Review · Authorized (Phases A–B only)** — [infra Draft PR #77](https://github.com/Idevance/infra/pull/77), design head `fb8004af`; Phase A audit archived in `result/DEV-TASK-070/`; Owner decisions / design disposition pending; implementation not authorized |

DEV-TASK-028 已按 Owner 指示登记为 Proposed / inactive；依赖 DEV-TASK-027 的 Domain Object / WorkPackage、WorkObjectEntry、Requirement Owner 与 Milestone 关系基线进入 mainline，并经 Owner 重新激活后才可执行。

DEV-TASK-001–006 是调查/规划任务，不授权关联仓库实现、PR 合并、发布或部署。DEV-TASK-008 的 Task 状态为 In Review；其标准文档自身仍为 Proposed，未获负责人明确激活前不得作为生效强制标准。DEV-TASK-017 是审查发现修复记录，状态以其 Task 文件为准。其他 Task 的执行须遵守各自的授权边界。


## Capability-audit follow-up boundaries (2026-12-07)

- DEV-TASK-002 and DEV-TASK-003 remain the discovery owners for SEM Data Channel review/default-branch integration and Linux/Windows Runner host integration. Their current audit reconciliation is recorded in those task files; no implementation is authorized.
- DEV-TASK-004 remains the Artifact integration discovery owner. Persisted delegation issuance is split into the design-only DEV-TASK-020; implementation requires a later explicit authorization.
- DEV-TASK-019 is the S04 Task Plan UI governance design task. It does not authorize frontend/backend implementation.
- DEV-TASK-021 defines real S05 SEM/Runner/Delivery/Review/Acceptance validation, but is not executable until its prerequisite gates and environment authorization are satisfied.
- Task registration is not execution approval. Proposed tasks remain inactive until the Owner explicitly activates them.


### DEV-TASK-019 design artifact

- [S04 Task Plan UI Governance Design V1](../../designs/S04-TASK-PLAN-UI-GOVERNANCE-DESIGN-V1.md) — draft for Owner review; not approved for implementation.


DEV-TASK-023 的 R3 并发整改已在 `smark-sem` PR #28 完成并通过 exact-head 独立复审；协议冻结、PR 合并、Runner/AI-PM 集成仍分别受各自门槛与授权约束。

### DEV-TASK-027 design artifact

- [DEV-PLAN-002 — WorkPackage Persistence and Migration Specification V1.0](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md) — Proposed technical specification; independent review and Owner approval required before implementation.

DEV-TASK-030 已由 Owner 于 2026-12-09 授权激活；实现必须从 ai-pm#55 当前 head 分支继续，不得改写既有 PR 历史。PR 合并、生产/共享数据库操作、清库、部署与发布均不在本 Task 授权内。


## DEV-TASK-027 Delivery lifecycle follow-up series

All six follow-up records below are **Proposed / Not Authorized**. Their registration does not authorize dispatch or implementation.

| Task | Type | Current state |
|---|---|---|
| [DEV-TASK-027-FOLLOWUP-01 — RUNTIME-02 Independent Review](DEV-TASK-027-FOLLOWUP-01-runtime02-independent-review.md) | REVIEW + VALIDATION + DOCUMENTATION | Proposed · Authorized (read-only) |
| [DEV-TASK-027-FOLLOWUP-02 — SEM-Backed Runtime Verification](DEV-TASK-027-FOLLOWUP-02-sem-backed-runtime-verification.md) | VALIDATION + ANALYSIS + DOCUMENTATION | Proposed · Not Authorized |
| [DEV-TASK-027-FOLLOWUP-03 — Delivery Lifecycle Contract](DEV-TASK-027-FOLLOWUP-03-delivery-run-lifecycle-contract.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | Proposed · Not Authorized |
| [DEV-TASK-027-FOLLOWUP-04 — Accepted Delivery Run Terminalization](DEV-TASK-027-FOLLOWUP-04-accepted-delivery-run-terminalization.md) | IMPLEMENTATION + VALIDATION + REVIEW | Proposed · Not Authorized |
| [DEV-TASK-027-FOLLOWUP-05 — Rework TaskReady Re-Dispatch](DEV-TASK-027-FOLLOWUP-05-rework-taskready-redispatch.md) | IMPLEMENTATION + VALIDATION + REVIEW | Proposed · Not Authorized |
| [DEV-TASK-027-FOLLOWUP-06 — Delivery Lifecycle Regression and Closeout](DEV-TASK-027-FOLLOWUP-06-delivery-lifecycle-regression-and-closeout.md) | VALIDATION + REVIEW + DOCUMENTATION | Proposed · Not Authorized |

Dependency sequence: FOLLOWUP-01 / 02 → FOLLOWUP-03 → FOLLOWUP-04 + 05 → FOLLOWUP-06. FOLLOWUP-04 and FOLLOWUP-05 solve distinct defects; both are required for the rework lifecycle to be considered closed. The overall DEV-TASK-027 remains In Progress.


### DEV-TASK-044 remediation children

| Task | Type | Current state |
|---|---|---|
| [DEV-TASK-046 — Team-wide authority channel fix](DEV-TASK-046-team-authority-channel-fix.md) | IMPLEMENTATION | **In Review · Authorized** — implementation complete at `e8cf431b`; local regression checks pass |
| [DEV-TASK-047 — Team-wide authority channel tests](DEV-TASK-047-team-authority-channel-tests.md) | TEST + VALIDATION | **In Review · Authorized** — regression matrix complete at `2b2af6dd`; local suites pass |
| [DEV-TASK-048 — Team-wide authority independent review](DEV-TASK-048-team-authority-independent-review.md) | INDEPENDENT REVIEW + VALIDATION | Proposed · Not Activated |

### DEV-TASK-045 remediation child

| Task | Type | Current state |
|---|---|---|
| [DEV-TASK-049 — Project Member Owner authority fix](DEV-TASK-049-project-member-owner-authority-fix.md) | IMPLEMENTATION + TEST | **In Review · Authorized** — implementation/tests complete at `dde41297`; local suites pass |


### Authority remediation refresh — 2026-12-10

PR #55 is OPEN / unmerged at `611964426b494ec9d560cc19372320f8df14d3ab`. DEV-TASK-046/047/049 are In Review; DEV-TASK-050's implementation and its fixture/ordering/vocabulary/assertion-scope test-only corrections are all present at the exact head. PA-07 run `48560397745` and PA-08 run `48560397750` completed SUCCESS on the exact head (PA-08's windows-mirror-lock SUCCESS is a vacuous zero-match pass — DEV-TASK-043 F-2); Frontend CI run `48560397807` remains queued and non-blocking by Owner instruction. DEV-TASK-043's final independent review was delivered 2026-12-10 with verdict **CHANGES_REQUIRED** (DEV-TASK-050 remediation verified PASS; new F-1 P1-class channel-blind run-execution-authorization write guard, pre-existing vs base, plus F-2…F-5 recorded). DEV-TASK-048 remains inactive and is not dispatched.


### DEV-TASK-050 security follow-up — 2026-12-10

DEV-TASK-043 exact-head review identified Project Member roster and Product activity feed read paths that did not enforce `CallerScope`. DEV-TASK-050 is **In Progress / Owner Authorized**; implementation and regression tests are on PR #55 HEAD `61196442`. Exact-head PA-07/PA-08 are SUCCESS and DEV-TASK-043's independent review verified the remediation PASS on 2026-12-10; Owner Task acceptance remains pending. The same review registered follow-up finding F-1 (channel-blind run execution-authorization write guard) which requires its own Owner-approved remediation Task.

### DEV-TASK-051 F-1 remediation — 2026-12-10

Owner disposition of the DEV-TASK-043 CHANGES_REQUIRED verdict: the CallerScope / TrustedHuman-ExplicitGrant design is confirmed and frozen as [DEV-DECISION-005](../decisions/DEV-DECISION-005-callerscope-authorization-freeze.md); F-1 remediation is registered as DEV-TASK-051, covering the `pm_runs` execution-authorization write guard, the `run_authorization_ctx` principal-binding defect, the same-family channel-blind surfaces found by the full-chain sweep (`admin_config`, `pm_devices` admin/credential branch, `principals` PATCH, `team_llm_catalog`), plus DEV-TASK-043 F-2 (vacuous `windows-mirror-lock` CI pass) and F-3 (`my_feed` SQL parameterization). Implementation targets the existing PR #55 branch; PR #55 is not approved or merged by this work, and DEV-TASK-048 remains Proposed / Not Activated.

### DEV-TASK-051 delivery — 2026-12-11

Implemented on PR #55 at HEAD `6f6614853118ff3a4880804742595385aaf342d9` (commits `b92bf09d`, `0eabfd4d`, `b0e20767`, `6f661485`). Local suites green (only the 3 pre-existing `e2e_flow` environment failures, unchanged from the finding baseline). Exact-head GitHub CI: PA-07 run `48588938491` and PA-08 run `48588938695` SUCCESS on all 8 jobs — the reworked `windows-mirror-lock` step provably executed 8 real tests (F-2 closure evidence); Frontend run `48588938533` remains queued and non-blocking per Owner instruction. Task status is **In Review**; the independent review request package is [DEV-REVIEW-016](../reviews/DEV-REVIEW-016-dev-task-051-execution-authorization-independent-review-request-2026-12-11.md). PR #55 remains OPEN/unmerged with its CHANGES_REQUIRED verdict awaiting re-evaluation after review; no merge authorization is implied.

### DEV-TASK-051 independent review verdict — 2026-12-11

Independent exact-HEAD review (dispatched session, not an implementation author) completed at `6f6614853118ff3a4880804742595385aaf342d9`: **PASS** — criteria A–I all pass, no P1/P2 findings ([DEV-REVIEW-016 result](../reviews/DEV-REVIEW-016-dev-task-051-execution-authorization-independent-review-result-2026-12-11.md)). Three new P3 findings registered and pending Owner disposition: R-F-1 corrects the frontend characterization (run `48588938533` completed as FAILURE at install-stage pnpm registry timeout `192.168.2.12:14873` ETIMEDOUT — not the previously narrated "prism lint"; non-blocking status unchanged, and the diff range contains zero frontend files), R-F-2 records test-coverage hardening nuances (handler-vs-service denial attribution, machine-channel 403-before-404 case, branch isolation), R-F-3 notes DEV-DECISION-005 §2 wording tension with the retained legacy `aud`→interactive inference (pre-existing, out of range; documentation-only alignment candidate). The reviewer independently re-ran five targeted suites green (`execution_authorization_channel` 6/6, `acp06_07` 6/6, `work_item` 12/12, `team_authority_matrix` 9/9, pm-infrastructure lib 8/8) and verified PA-07/PA-08 headSha correspondence. Task remains **In Review**: Owner Task acceptance and PR #55 merge re-evaluation remain separate, currently unauthorized gates; PR #55 stays unmerged; DEV-TASK-048 remains Proposed / Not Activated.


### DEV-TASK-014 implementation decomposition

- [DEV-PLAN-007 — Runner Cleanup Implementation Decomposition](../plans/DEV-PLAN-007-runner-cleanup-implementation-decomposition.md) — V1.3 accepted design direction; V1.3.1 exact text Owner-approved as bounded amendments. DEV-TASK-056…063 are registered; DEV-TASK-056 is In Review (the unified WS-0 logical contract is Owner-confirmed — V0.2 with conditions C-1…C-5 as implemented by the exact V0.3 blob `e16dd376`), while DEV-TASK-057…063 remain Proposed / Not Authorized. No implementation Task is activated; implementation and protocol freeze remain separately gated.


#### DEV-TASK-014 — WS-0 contract baseline

- [WS-0 Cross-Repository Cleanup Contract and Evidence Baseline](../plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md) — current source evidence refreshed; unified Owner confirmation recorded 2026-12-13 (V0.2 with conditions, as implemented by V0.3). Includes canonical identity register, lifecycle crosswalk, release-proof distinction, event inventory and OR-01…OR-09 implementation-evidence mapping. OR-03 and R-2 remain open; no protocol freeze or implementation authorization.
- [WS-0 Unified Cross-Repository Logical Contract Candidate V0.2](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md) — **Owner-confirmed 2026-12-13 with conditions C-1…C-5, since implemented by the [V0.3 textual revision](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) (the confirmed text)**: bounded revision of V0.1 per DEV-REVIEW-024 CHANGES_REQUIRED; follow-up review DEV-REVIEW-025 PASS WITH FOLLOW-UP; commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`, blob `b355709406893c0fbb660725bf14de9729b74c3f`; preserved unchanged; not protocol-frozen. Predecessor: [V0.1](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md) blob `abb8e00d81f37f1bb9d2e69efb447532514f082e` (preserved, reviewed target of DEV-REVIEW-024).
- [WS-0 Unified Cross-Repository Logical Contract V0.3](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) — **Owner-confirmed unified WS-0 logical contract baseline (2026-12-13)**：落实 Owner 条件 C-4/C-5 的有界文字修订（FU-1…FU-6 文字更正、C-3 确认标注与 DEV-DECISION-PACKAGE-007 §6 的 OR-05/OR-06 两条文字澄清；C-1、C-2 已成为正文）；跟进复核 DEV-REVIEW-026 PASS（7×P3 N-1…N-7，不阻塞）；commit `7277c32e0929e5cc3be1164f1cabce6d3377cbff`，blob `e16dd37631edfba260c337c097b78c73672a7025`。**已确认基线读作"V0.2 及其条件 C-1…C-5，按 V0.3 落实"；C-5 的复审前置条件已满足，实施授权仍是单独门槛；§10 门槛不变，未协议冻结。**


- [WS-0 Owner Resolution Package](../plans/DEV-PLAN-007-WS0-owner-resolution-package.md) — OR-01…OR-09 Owner-approved technical decisions; V1.3.1 text approved; five component boundaries remain evidence responsibilities. Unified cross-repository contract confirmation was recorded on 2026-12-13 (DEV-DECISION-PACKAGE-007 §6); the V0.3 textual revision that implements its conditions was confirmed the same day (DEV-DECISION-PACKAGE-007 §7).


## DEV-TASK-014 formal implementation task series — 2026-12-12

The Owner approved the DEV-TASK-013/014 design direction and requested WS-0…WS-7 registration as DEV-TASK-056…063. DEV-TASK-056 is In Review for Owner Task acceptance (unified WS-0 logical contract confirmed — V0.2 with conditions C-1…C-5 as implemented by exact V0.3 blob `e16dd376`, after DEV-REVIEW-026 PASS); DEV-TASK-057…063 remain Proposed / Not Authorized. Registration does not activate implementation, contract freeze, schema/API changes, test execution, host operations, physical cleanup, PR merge, release or deployment.

Dependency order: DEV-TASK-056 (component evidence reconciliation and single Owner unified contract confirmation) → DEV-TASK-057/058/061 (WS-1/2/5, after WS-0); DEV-TASK-059/060 (WS-3/4, after shared contracts and platform capability review); DEV-TASK-062 (WS-6 integrated conformance); DEV-TASK-063 (WS-7 independent security review). WS-1/2/5 may be prepared in parallel after WS-0, while shared contract fields must be reconciled before implementation. WS-3 and WS-4 may proceed in parallel only after shared contracts and preservation rules stabilize.

The approved design is the target baseline; current evidence still says V1.3 physical cleanup capability is **NOT DEMONSTRATED**. Every implementation Task requires separate explicit Owner activation and any required schema, environment, destructive-test, merge/release/deployment approvals. WS-7 must be performed by a reviewer independent of the design and implementation authors.


### DEV-TASK-014 / WS-0 governance and review update — 2026-12-12

DEV-REVIEW-023 is the first full independent adversarial review without a coordinating-assistant reservation. It accepted the V1.3 design direction but requires bounded text amendments before protocol freeze. Owner-approved V1.3.1 records R-1…R-16 and scenarios 56–67. The previous five-person contract-owner assignment model is superseded: the Idevance Owner is the sole final decision authority; the five component boundaries remain evidence-mapping dimensions. Optional LLM review is advisory only.

DEV-TASK-056 remains authorized for bounded documentation and read-only evidence reconciliation. This does not activate DEV-TASK-057…063 or authorize implementation, tests, host operations, physical cleanup or protocol freeze.


### PR #55 merge reconciliation — 2026-12-14

GitHub confirms [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55) merged on 2026-12-13 at 11:13:59 UTC by `luqizheng`; final PR head `9be9817075ac57f0dc27deaf0efbf8928d2175fb`, base `20262a91111a89c6c7c2f8f6662885944a0fedfa`, merge commit `44bd2be64838032f409708d817d80c7959c0ded3`. The merge commit is the current `ai-pm/master` head at reconciliation time. The final GitHub review event is COMMENTED by the PR-author account and reports PASS with seven P3 follow-ups; reviewer independence is not established by GitHub account metadata. Therefore DEV-TASK-038, DEV-TASK-043, DEV-TASK-050 and DEV-TASK-055 remain In Review pending Owner acceptance and/or independent-review provenance; merge does not imply Task completion. DEV-TASK-051 and DEV-TASK-030 remain Completed as previously accepted; only their linked PR lifecycle references are updated.
