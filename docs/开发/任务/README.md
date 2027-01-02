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

- Start from [任务-模板.md](任务-模板.md); do not invent new status labels or combine Status with Authorization.
- Every Task must include `Status`, `Authorization`, `Last Updated`, `Execution Links`, and a dated status log. If there is no execution artifact, write `None` with the reason.
- Proposed Tasks default to `Not Authorized`. Activation must cite an explicit Owner decision or other authority and state the exact scope; design approval does not authorize implementation.
- Use `In Review` when the Task deliverable is submitted for a defined review/acceptance gate. Keep PR/branch state in Execution Links, not as a substitute for Task Status.
- When migrating legacy records, preserve historical notes and identify superseded snapshots explicitly. Do not infer a transition solely from a branch or PR existing.

## Operational status board

See [Task Status Board](状态-看板.md) for the current active queue, blocked work, dispatch gates and recent completions. Individual Task files remain the canonical status authority.

## Task Register

以下按 Task ID 升序排列。状态描述的是记录当前状态，不自动授予执行、合并、部署、发布或验收权限。

| Task | 类型 | 当前状态 |
|---|---|---|
| [DEV-TASK-001 — AI-PM 当前状态与差距调查](DEV-TASK-001-当前-状态-发现.md) | DISCOVERY | **In Progress · Authorized** — read-only discovery |
| [DEV-TASK-002 — SEM 集成现状调查](DEV-TASK-002-sem-集成-发现.md) | DISCOVERY | **In Progress · Authorized** — discovery reconciliation and remaining integration gates |
| [DEV-TASK-003 — Windows / Linux Runner 集成现状调查](DEV-TASK-003-运行器-集成-发现.md) | DISCOVERY | **In Progress · Authorized** — host/Data Channel E2E evidence remains open |
| [DEV-TASK-004 — Artifact 集成与交付链调查](DEV-TASK-004-制品-集成-发现.md) | DISCOVERY | **In Progress · Authorized** — remaining cross-service/acceptance evidence |
| [DEV-TASK-005 — LMMS SDK / 服务集成调查](DEV-TASK-005-LMMS-集成-发现.md) | DISCOVERY | **In Progress · Authorized** — remaining registry/runtime evidence |
| [DEV-TASK-006 — MCP 接入、安全与结果交付调查](DEV-TASK-006-MCP-集成-发现.md) | DISCOVERY | **In Progress · Authorized** — API parity and delivery/security evidence remain |
| [DEV-TASK-007 — SEM submit / Run claim 并发竞态确定性复现](DEV-TASK-007-sem-提交-声明-竞争-验证.md) | VALIDATION | **In Progress · Authorized** — test-only commit exists; runtime/CI evidence pending |
| [DEV-TASK-008 — 建立 Harness Task 派发契约标准](DEV-TASK-008-执行框架-任务-分派-契约.md) | DOCUMENTATION | **In Review · Authorized** — standard document awaits independent review; standard activation remains separate |
| [DEV-TASK-010 — Investigate Current Conversation-to-Work Capabilities](DEV-TASK-010-对话-至-工作-发现.md) | DISCOVERY | **Proposed · Not Authorized** — not dispatched |
| [DEV-TASK-011 — Design the Conversation-to-Work Intelligence Model](DEV-TASK-011-对话-至-工作-设计.md) | DESIGN | **Proposed · Not Authorized** — depends on DEV-TASK-010 |
| [DEV-TASK-012 — Investigate Current Repository and Workspace Lifecycle](DEV-TASK-012-工作区-生命周期-发现.md) | DISCOVERY | **In Review · Authorized** — discovery report delivered; Owner review/acceptance pending |
| [DEV-TASK-013 — Design Repository and Task Workspace Lifecycle](DEV-TASK-013-工作区-生命周期-设计.md) | DESIGN | **In Review · Owner decisions accepted** — all six lifecycle decisions approved; DEV-REVIEW-022 PASS for exact cross-task design consistency (coordinating documentation review only); platform/security gates remain; implementation not authorized |
| [DEV-TASK-014 — Design Runner Cleanup Authorization and Protocol](DEV-TASK-014-运行器-清理-契约-设计.md) | DESIGN | **In Review · V1.3.1 精确文本已获 Owner 批准** — DEV-REVIEW-023 CHANGES_REQUIRED before protocol freeze; V1.3.1 Owner-approved exact text incorporates R-1…R-16 and scenarios 56–67; OR-01…OR-09 remain Owner-approved; one Owner unified confirmation; OR-03 release-completion evidence and R-2 Windows/Linux capability gates remain; no protocol freeze/destructive implementation |
| [DEV-TASK-016 — Fix SEM Submit / Run Claim Concurrency Race](DEV-TASK-016-sem-提交-声明-竞争-修复.md) | IMPLEMENTATION | **In Review · Authorized** — validation evidence recorded; final Task acceptance pending |
| [DEV-TASK-017 — 收敛 Harness Task 派发契约独立审查发现](DEV-TASK-017-执行框架-任务-分派-契约-评审-修复.md) | DOCUMENTATION | **In Review · Authorized** — migrated documentation awaits independent review |
| [DEV-TASK-018 — 完成 AI-PM 已实现功能文档化](DEV-TASK-018-AI-PM-能力-文档.md) | DISCOVERY + DOCUMENTATION | **In Progress · Authorized** — read-only source/test/CI audit and documentation |
| [DEV-TASK-019 — S04 Task Plan UI 治理操作设计](DEV-TASK-019-s04-任务-计划-界面-治理-设计.md) | DESIGN | **In Review · Authorized** — design decisions approved; independent review/design closure pending; implementation not authorized |
| [DEV-TASK-020 — Artifact 委托签发台账安全设计](DEV-TASK-020-制品-委派-签发-台账-设计.md) | DESIGN | **Proposed · Not Authorized** — design only, awaiting activation |
| [DEV-TASK-021 — S05 真实 Runner 交付与人工验收验证](DEV-TASK-021-s05-真实-运行器-交付-验收-验证.md) | VALIDATION | **Proposed · Not Authorized** — validation plan only; prerequisites/activation pending |
| [DEV-TASK-022 — Runner Evidence to AI-PM Cognition Integration Design](DEV-TASK-022-运行器-证据-AI-PM-认知-集成-设计.md) | ARCHITECTURE + INTEGRATION DESIGN | **In Progress · Authorized** — design revision only; two independent reviews conditional; implementation not authorized |
| [DEV-TASK-023 — SEM Data Channel R3 并发问题修复](DEV-TASK-023-sem-数据-通道-r3-并发-修复.md) | IMPLEMENTATION + VALIDATION + REVIEW | **In Review · Authorized** — R3 remediation/review complete; protocol and merge gates remain separate |
| [DEV-TASK-024 — Consolidate SEM Client SDK into AI-PM Workspace](DEV-TASK-024-sem-SDK-工作区-整合.md) | IMPLEMENTATION | **Completed · Authorized**；AI-PM PR #53 与 SEM PR #36 已合并，PA-07/PA-08 通过 |
| [DEV-TASK-025 — Consolidate Artifact Client SDK into AI-PM Workspace](DEV-TASK-025-制品-SDK-工作区-整合.md) | IMPLEMENTATION | **Completed · Authorized**；AI-PM PR #53 与 Artifact Service PR #36 已合并，PA-07/PA-08 通过 |
| [DEV-TASK-026 — Isolate AI-PM Frontend Build and Delivery Boundary](DEV-TASK-026-前端-构建-交付-边界.md) | IMPLEMENTATION | **Proposed · Not Authorized**；Owner 明确暂不激活 |
| [DEV-TASK-027 — AI-PM Domain Object Inventory and Cross-Repository Sharing Audit](DEV-TASK-027-领域-对象-审计.md) | DISCOVERY + ANALYSIS + DOCUMENTATION | In Progress · Authorized (audit only)；WorkPackage Persistence Specification V1.0 独立审查已完成，V1.1 已获 Owner 批准为实施设计基线；Domain Object Inventory 独立复审、Outbox 运行时验证和最终 source/API 对账仍待完成；已新增 PC/ProjC/KB 实现基线报告（ai-pm master `1e85c77d`），不改变剩余审计门槛 |
| [DEV-TASK-028 — Project Cognition Bootstrap Read Model and Intake Recovery](DEV-TASK-028-项目-认知-引导-读取-模型-与-接入-恢复.md) | DESIGN + IMPLEMENTATION + VALIDATION | **Proposed · Not Authorized**；等待 Domain Object / WorkPackage 模型调整完成及 Owner 重新激活 |
| [DEV-TASK-029 — Migrate AI-PM Service Contracts to crates.io Registry Dependencies](DEV-TASK-029-AI-PM-crates-io-契约-迁移.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Blocked · Suspended**；Owner 暂停，恢复前需新的明确授权 |
| [DEV-TASK-030 — TEAM-COLLAB-GREENFIELD-002 Security Boundary Closure](DEV-TASK-030-团队-协作-安全-边界-闭环.md) | IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Completed · Owner Accepted 2026-12-11**；PR #57 已合并至 feature base，merge commit `196100922dfbe89a06860218aeec00b6457a0699`；独立 exact-head review **PASS**，46/46 targeted tests；P0/P1 安全发现闭环；PR #55 合并授权仍独立 |
| [DEV-TASK-031 — Domain Object Target Model Closure](DEV-TASK-031-领域-对象-目标-模型-闭环.md) | ANALYSIS + DESIGN + DOCUMENTATION + REVIEW | **Proposed · Not Authorized**；依赖 DEV-TASK-027、030 收口，形成统一领域对象基线 |
| [DEV-TASK-032 — WorkPackage Implementation Readiness Design](DEV-TASK-032-工作包-实施-就绪-设计.md) | ANALYSIS + DESIGN + VALIDATION + REVIEW | **Proposed · Not Authorized**；依赖 DEV-TASK-031，整合 DEV-PLAN-002–006 并形成可实施包 |
| [DEV-TASK-033 — Product Cognition Product-Scope Design Closure](DEV-TASK-033-产品-认知-产品-范围-设计.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Proposed · Not Authorized**；依赖 DEV-TASK-031，将现有 Project-scoped PC 迁移至 Product-scoped 目标模型 |
| [DEV-TASK-034 — Project Cognition Domain and Bootstrap Design](DEV-TASK-034-项目-认知-领域-与-引导-设计.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Proposed · Not Authorized**；依赖 DEV-TASK-031/027；收口现有 ProjC 完整性、证据新鲜度与 Bootstrap/Intake Recovery；不激活 DEV-TASK-028 |
| [DEV-TASK-035 — Knowledge Base Authority and Team-Sharing Design](DEV-TASK-035-知识-基础-权威-与-团队-共享-设计.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Proposed · Not Authorized**；依赖 DEV-TASK-031/030/027，收敛现有 KB 双体系、Team 共享与正文权威迁移 |
| [DEV-TASK-036 — Cross-Repository Integration Contracts Design](DEV-TASK-036-跨-仓库-集成-契约-设计.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW | **Proposed · Not Authorized**；刷新 ai-pm/SEM/Runner/Artifact/MCP 协议与集成基线 |
| [DEV-TASK-037 — AI Collaboration and Task Execution Workflow Design](DEV-TASK-037-AI-协作-任务-执行-工作流-设计.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW | **Proposed · Not Authorized**；依赖 Domain Object、WorkPackage 与跨仓契约基线 |
| [DEV-TASK-038 — TEAM-COLLAB-GREENFIELD-001 Project-Team Ownership & Team-wide Collaboration](DEV-TASK-038-团队-协作-从零构建-实施.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **In Review · Authorized**；ai-pm#55 已于 2026-12-13 合并，final HEAD `9be98170`，merge `44bd2be64838032f409708d817d80c7959c0ded3`；CI Tiered / PA-07 / PA-08 在 final HEAD 报告 SUCCESS；Owner Task acceptance pending；DEV-TASK-043 review identity provenance 尚待确认 |
| [DEV-TASK-039 — Normalize Task Lifecycle Records and Status Views](DEV-TASK-039-任务-生命周期-规范化.md) | DOCUMENTATION + VALIDATION | **In Review · Authorized** — metadata/register/board normalized; Owner confirmation of missing DEV-TASK-009/015 records remains |
| [DEV-TASK-040 — Project Goal Test Human-Decision Channel Alignment](DEV-TASK-040-项目-目标-测试-人工-通道.md) | ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW | **In Review · Authorized** — test-only fixture correction at ai-pm#55 HEAD `dde41297`; exact-head independent review PASS on the isolated test fix; Owner Task acceptance pending |
| [DEV-TASK-041 — MCP Protected-Decision Permission Mapping Reconciliation](DEV-TASK-041-MCP-受保护-决策-权限-映射.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Proposed · Not Authorized** — investigate mapping/comment contract; no behavior change authorized |
| [DEV-TASK-042 — Knowledge Confirmation Owning-Team Authority Consistency Audit](DEV-TASK-042-知识-确认-团队-权威.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Proposed · Not Authorized** — audit application-service and REST/MCP authorization parity |
| [DEV-TASK-043 — PR #55 Exact-Head Independent Final Review](DEV-TASK-043-pr55-独立-最终-评审.md) | REVIEW + VALIDATION + DOCUMENTATION | **In Review · Authorized** — final-head review comment at `9be98170` reports PASS (no P0/P1/P2; seven P3); GitHub event is COMMENTED under PR-author account, so independent reviewer provenance is not established by metadata; PR #55 merged as `44bd2be6`; Owner acceptance pending |
| [DEV-TASK-044 — Prevent Machine Credentials from Inheriting Team-wide Authority](DEV-TASK-044-机器-凭据-团队-权威.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Accepted · Owner-approved design** — P1 machine-channel Team-wide authority boundary; DEV-TASK-046/047 implementation and test deliverables In Review; DEV-TASK-048 remains Proposed / Not Activated |
| [DEV-TASK-045 — Scope Project Manager Authority to the Owning Team](DEV-TASK-045-项目-经理-负责-团队-范围.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Accepted · Owner-approved design** — P2 Project Member Owner is responsibility-only; DEV-TASK-049 implementation and tests In Review |
| [DEV-TASK-046 — Team-wide authority channel fix](DEV-TASK-046-团队-权威-通道-修复.md) | IMPLEMENTATION | **In Review · Authorized** — commit `e8cf431b`; 124/124 local regression checks; exact-head PA-07/PA-08 pass |
| [DEV-TASK-047 — Team-wide authority channel tests](DEV-TASK-047-团队-权威-通道-测试.md) | TEST + VALIDATION | **In Review · Authorized** — commit `2b2af6dd`; 130 API + 10 service/repository tests pass |
| [DEV-TASK-048 — Team-wide authority independent review](DEV-TASK-048-团队-权威-独立-评审.md) | INDEPENDENT REVIEW + VALIDATION | **Proposed · Not Activated** — intentionally not dispatched |
| [DEV-TASK-049 — Project Member Owner authority fix](DEV-TASK-049-项目-成员-负责人-权威-修复.md) | IMPLEMENTATION + TEST | **In Review · Authorized** — commit `dde41297`; 154 API + 12 service/repository + 333 workspace tests pass |
| [DEV-TASK-050 — Team-wide machine-channel read gaps](DEV-TASK-050-项目-成员-名册-通道-边界.md) | IMPLEMENTATION + TEST + VALIDATION | **In Review · Owner Authorized** — implementation and regression tests are in merged ai-pm PR #55 (final HEAD `9be98170`, merge `44bd2be6`); PA-07 `48560397745` / PA-08 `48560397750` SUCCESS at implementation HEAD `61196442`; DEV-TASK-043 final review reports integrated PR PASS, but reviewer provenance remains unverified; Owner Task acceptance pending |
| [DEV-TASK-051 — F-1 run execution-authorization channel remediation](DEV-TASK-051-运行-执行-授权-通道-修复.md) | IMPLEMENTATION + TEST + VALIDATION + DOCUMENTATION | **Completed · Owner Accepted 2026-12-11** — DEV-REVIEW-016 PASS at implementation HEAD `6f661485`; PA-07 / PA-08 exact-head SUCCESS; R-F-1 correction accepted, R-F-2/R-F-3 retained as non-blocking follow-ups; PR #55 subsequently merged 2026-12-13 as `44bd2be64838032f409708d817d80c7959c0ded3` |
| [DEV-TASK-052 — Windows Runner Workspace Path and Rollback Safety](DEV-TASK-052-Windows-运行器-工作区-回滚-安全.md) | IMPLEMENTATION + TEST + VALIDATION + DOCUMENTATION | **In Review · Authorized** — [window-runner PR #12](https://github.com/Idevance/window-runner/pull/12) @ `cdc3ced4`; exact-head Windows CI #48735410333 SUCCESS (89 Core + 147 Windows tests in both configurations); awaiting PR review / Owner Task acceptance |
| [DEV-TASK-053 — Extract AI-PM Frontend into an Independent Repository](DEV-TASK-053-前端-仓库-提取.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Completed** — [ai-pm PR #59](https://github.com/Idevance/ai-pm/pull/59) merged; independent repository migration accepted; source cleanup subsequently completed via [ai-pm PR #60](https://github.com/Idevance/ai-pm/pull/60) (`515e2d1c`); independent Frontend CI remains paused; [follow-up report](../报告/AI-PM-前端-分离-后续-2026-12-12.md) |
| [DEV-TASK-054 — Reconcile ACP-07 Run Re-Authorization Approver Authority](DEV-TASK-054-acp07-审批人-权威-对账.md) | DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION | **In Review · Authorized (read-only)** — ACP-07 source reconciliation delivered; recommends owning-Team Owner only for protected Run deadline re-authorization; Owner decision pending |
| [DEV-TASK-055 — Deny ExplicitGrant Access to Soft-Deleted Projects](DEV-TASK-055-显式授权-已删除-项目-可见性.md) | IMPLEMENTATION + TEST + VALIDATION + DOCUMENTATION | **In Review · Authorized** — implementation/test commits `832afa34` / `e8a9aedc` / `8b4aea80` are in ai-pm PR #55 final HEAD `9be98170`, merged as `44bd2be6`; exact final-head acceptance/independent review and Owner Task acceptance remain pending |
| [DEV-TASK-056 — WS-0 Cross-Repository Contract Evidence and Baseline Confirmation](DEV-TASK-056-ws0-契约-批准-收尾.md) | REVIEW + ANALYSIS + DOCUMENTATION | **In Review · Authorized (bounded documentation/read-only evidence)** — V1.3.1 exact text Owner-approved; V0.1 dispositioned ACCEPT WITH CHANGES; V0.2 (commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`, blob `b355709406893c0fbb660725bf14de9729b74c3f`) passed follow-up review DEV-REVIEW-025 and is Owner-confirmed with conditions C-1…C-5; the C-4/C-5 bounded textual revision [V0.3](../计划/DEV-计划-007-WS0-统一-跨-仓库-契约-候选-v0.3.md) (commit `7277c32`, blob `e16dd37631edfba260c337c097b78c73672a7025`) passed follow-up review DEV-REVIEW-026 and is Owner-confirmed as the unified WS-0 logical contract baseline (read as V0.2 with conditions as implemented; C-5 re-review precondition satisfied); awaiting Owner Task acceptance; OR-03, R-1 and R-2 gates remain; no implementation/protocol freeze |
| [DEV-TASK-057 — WS-1 AI-PM Cleanup Authorization Authority and Reservation Ledger](DEV-TASK-057-ws1-AI-PM-清理-授权-权威.md) | IMPLEMENTATION + VALIDATION + REVIEW | **Proposed · Bounded preparation authorized（Owner 2026-12-13）** — [Task Contract V0.1](DEV-TASK-057-ws1-任务-契约-v0.1.md) 已起草，DRAFT / NOT DISPATCHABLE；N-4 为 OWNER_DECISION_REQUIRED；实现/Schema/测试/R-2 探针未授权 |
| [DEV-TASK-058 — WS-2 SEM Cleanup Relay and Release-Completion Evidence](DEV-TASK-058-ws2-sem-清理-中继-发布-证据.md) | IMPLEMENTATION + VALIDATION + REVIEW | **In Progress · Bounded specification only（Owner 2026-12-13）** — OR-03 V0.6 Proposed（DEV-REVIEW-029 整改版，当前唯一审查目标）：`StartedAndIncluded` 逐出 F5 成功前提（仅零启动 unbound 可 F5；已启动转 bound F4 或 `release_uncertain`）、Phase A F5 仅满足 gate 2、双层序列分区与 ACK 闭环、R-13 恢复单调性、`execution_stream_id` sealed stream、终态不可逆；V0.5（blob `8ba9ff25…`）为历史版本；待独立复核与 Owner 精确 blob 确认；Phase B 依赖 SEM 2.0；代码/API/Schema/迁移未授权 |
| [DEV-TASK-059 — WS-3 Windows Runner Resource Boundary and Cleanup Journal](DEV-TASK-059-ws3-Windows-运行器-清理-强制执行.md) | IMPLEMENTATION + VALIDATION + REVIEW | **Proposed · Not Authorized** — blocked by WS-0/1/2/5 contracts and Windows capability review |
| [DEV-TASK-060 — WS-4 Linux Runner Resource Boundary and Cleanup Journal](DEV-TASK-060-ws4-Linux-运行器-清理-强制执行.md) | IMPLEMENTATION + VALIDATION + REVIEW | **Proposed · Not Authorized** — blocked by WS-0/1/2/5 contracts and Linux capability review |
| [DEV-TASK-061 — WS-5 Content Inventory and Git Preservation Capability](DEV-TASK-061-ws5-内容-清单-Git-保留.md) | DESIGN + IMPLEMENTATION + VALIDATION + REVIEW | **In Progress · Bounded specification only（Owner 2026-12-13）** — Git preservation V0.5 Proposed（DEV-REVIEW-029 整改版，当前唯一审查目标）：封堵容器根 `NotApplicable` 绕过、补全 S1–S7 linked-worktree/Git 数据保留、R-16 矩阵扩充并封堵 `NotApplicable` 绕过、`owner_generation` 证据契约收紧、验收场景编号勘正、§5 模板同步、N-4 争议标的更正（AI-PM `resource_id`/`resource_generation`，仍 Owner 未决）；V0.4（blob `82cff0e2…`）为历史版本；实现/Schema/测试/平台探针未授权 |
| [DEV-TASK-062 — WS-6 Cross-Platform Conformance, Fault Injection and Recovery](DEV-TASK-062-ws6-跨-平台-一致性-故障-注入.md) | VALIDATION + REVIEW + DOCUMENTATION | **Proposed · Not Authorized** — depends on WS-1 through WS-5; isolated test environment authorization required |
| [DEV-TASK-063 — WS-7 Independent Security Review and Platform Capability Sign-Off](DEV-TASK-063-ws7-独立-安全-评审-能力-签核.md) | REVIEW + VALIDATION + DOCUMENTATION | **Proposed · Not Authorized** — requires WS-6 evidence and genuinely independent reviewer |
| [DEV-TASK-064 — Domain Object ↔ CodeGraph Tag Association Feasibility Audit](DEV-TASK-064-领域-对象-代码图谱-标签-审计.md) | DISCOVERY + ANALYSIS | **In Review** — audit delivered 2026-12-13, report at `result/DEV-TASK-064/` (`8a4b911`); expert review + Owner acceptance pending |
| [DEV-TASK-065 — SEM Runner Dispatch First-Mile (D-1) Design and Independent Review](DEV-TASK-065-sem-运行器-分派-首个-里程-设计.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **In Review · Authorized (read-only design only)** — report delivered; independent review and Owner decisions pending; no implementation authorized |
| [DEV-TASK-066 — Product PC WP1-A Physical Schema and Migration](DEV-TASK-066-产品-PC-wp1a-物理-模式-迁移.md) | IMPLEMENTATION + VALIDATION | **Cancelled · Authorization Revoked (2026-12-17)** — superseded by `IV-COG-REWRITE-001/002`; ai-pm PR #64 closed without merge; branch `feat/product-pc-wp1a-schema` deleted at Owner request; PR commits/review history and WP1-A evidence retained |
| [DEV-TASK-067 — Product Cognition V1 Service Domain and Persistence Design](DEV-TASK-067-产品-认知-v1-服务-设计.md) | ANALYSIS + DESIGN | **In Progress · Authorized (bounded design/documentation only)** — current PC candidate blob `c6e0e6f08cf748d6a3ba2118ace15962abd1f181`; source baseline `congition/main@4cfb019d`; DEV-REVIEW-067 historical verdict CHANGES REQUIRED / NOT INDEPENDENT; refreshed exact-target review request is ready, genuinely independent review + Owner design decision pending; no implementation/API/schema/database authorization |
| [DEV-TASK-068 — RoomKit Cognition Service Integration Contract Design](DEV-TASK-068-RoomKit-认知-服务-集成-契约-设计.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Accepted · Owner accepted V0.5 design 2026-12-18** — independent R1/R2 review final PASS; three MINOR findings resolved and independently rechecked; implementation, database/schema, API/MCP, CUT freeze and deployment remain unauthorized pending separate Tasks and explicit approval |
| [DEV-TASK-069 — SJA-02 Background Service JWT Renewal Integration](DEV-TASK-069-sja-02-后台-服务-jwt-续期.md) | DISCOVERY + ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Completed · Owner accepted 2026-12-18** — [infra PR #76](https://github.com/Idevance/infra/pull/76) squash-merged as `879a267c781fff4a4c4678f64ff36c8047c5b8f1` from exact reviewed head `aea10495`; exact-head CI 5/5 SUCCESS; [DEV-REVIEW-069 PASS](../评审/DEV-REVIEW-069-dev-task-069-sja-02-独立-评审-结果-2026-12-18.md); F-01/F-02 accepted as non-blocking P3; no version bump/release/deployment |
| [DEV-TASK-070 — SJA-03 HTTP 401 One-Time Service JWT Recovery](DEV-TASK-070-sja-03-服务-jwt-401-一次性-恢复.md) | DISCOVERY + ANALYSIS + DESIGN + IMPLEMENTATION + DOCUMENTATION | **In Review** — infra PR #78 squash-merged as `9289d3da`; independent exact-head review PASS; Owner authorized merge; explicit Task acceptance pending; PR #77 remains OPEN / Draft |
| [DEV-TASK-071 — 需求澄清收敛与修订内容结构设计](DEV-TASK-071-需求-澄清-收敛-与-修订-内容-结构-设计.md) | DESIGN + DOCUMENTATION | **Completed · Owner accepted 2026-12-18** — [设计候选稿 V1](../../设计/需求-澄清-收敛-与-修订-内容-结构-设计-V1-2026-12-18.md) Owner 已接受（blob `759d817b`）；DEV-决策-009；独立评审 DEV-REVIEW-071 最终 PASS；实现授权见 DEV-决策-010 与 DEV-TASK-074 |
| [DEV-TASK-072 — 标准级追溯与覆盖检查设计](DEV-TASK-072-标准级追溯-与-覆盖-检查-设计.md) | DESIGN + DOCUMENTATION | **Completed · Owner accepted 2026-12-18** — [设计候选稿 V1](../../设计/标准级追溯-与-覆盖-检查-设计-V1-2026-12-18.md) Owner 已接受（blob `54e84b91`）；独立评审 DEV-REVIEW-072 最终 PASS；OD 裁决 DEV-决策-010；实现授权见 DEV-TASK-075/076 |
| [DEV-TASK-078 — SJA-04 Bootstrap Credential Rotation Discovery & Audit](DEV-TASK-078-sja-04-bootstrap-credential-rotation-audit.md) | DISCOVERY + ANALYSIS + DOCUMENTATION | **In Progress · Authorized (Phase A only)** — read-only audit pinned to infra `main@9289d3da`; existing admin rotation primitive confirmed, but secure consumer credential propagation/adoption is not evidenced; Phase B decisions pending Owner; [audit report](../../../result/DEV-TASK-078/SJA04-PHASE-A-AUDIT-2026-12-18.md) |
| [DEV-TASK-073 — 缺陷分流设计](DEV-TASK-073-缺陷分流-设计.md) | DESIGN + DOCUMENTATION | **Completed · Owner accepted 2026-12-18** — [设计候选稿 V1](../../设计/缺陷分流-设计-V1-2026-12-18.md) Owner 已接受（评审最终 PASS，blob `b2201b44`/打磨 `4921fc23`）；OD 裁决 DEV-决策-011；实现授权见 DEV-TASK-077 |
| [DEV-TASK-074 — 071 落地：需求澄清实现](DEV-TASK-074-071落地-需求-澄清-实现.md) | IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Completed · Owner accepted 2026-12-18**（DEV-决策-010 授权）— [ai-pm PR #67](https://github.com/Idevance/ai-pm/pull/67) squash 合并为 master `6ff15c0e`（CI Tiered 全绿 @ `12789993`，run 50295750895）；A5 独立评审经 Owner 指示以直接合并取代（如实记录）|
| [DEV-TASK-075 — WorkPackage 骨架实现](DEV-TASK-075-WorkPackage-骨架-实现.md) | IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Completed · Owner accepted 2026-12-18**（DEV-决策-010 授权）— [ai-pm PR #68](https://github.com/Idevance/ai-pm/pull/68) squash 合并为 master `c878e013`（CI Tiered 全绿 @ `b1c90a28`，run 50326401562）；A5 独立评审经 Owner 指示以直接合并取代（如实记录）|
| [DEV-TASK-076 — 072 落地：标准级追溯实现](DEV-TASK-076-072落地-标准级追溯-实现.md) | IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Completed · Owner accepted 2026-12-19**（DEV-决策-010 授权）— [ai-pm PR #69](https://github.com/Idevance/ai-pm/pull/69) squash 合并为 master `345ba323`（CI Tiered 全绿 @ `eccca9f1`，run 50351887527）；A5 独立评审经 Owner 以直接合并决定取代（如实记录）|
| [DEV-TASK-077 — 073 落地：缺陷分流实现](DEV-TASK-077-073落地-缺陷分流-实现.md) | IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Completed · Owner accepted 2026-12-19**（DEV-决策-011 授权）— [ai-pm PR #70](https://github.com/Idevance/ai-pm/pull/70) squash 合并为 master `495681f4`（CI Tiered 首轮全绿 @ `34e3460f`，run 50430618770）；A4 独立评审经 Owner 以直接合并决定取代（如实记录）|
| [DEV-TASK-079 — 071 修订落地：规则验收覆盖（C9）与覆盖关系一致性修正](DEV-TASK-079-071修订-规则验收-覆盖-实现.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Completed · Owner“确认合并”2026-12-19**（DEV-决策-012）— [ai-pm PR #71](https://github.com/Idevance/ai-pm/pull/71) squash 合并为 master `ff1e8ff2`（CI Tiered 绿 @ `98e87792`，run 50441961101；首轮 shard 1 external_commit_loop 偶发失败，failed-jobs 复跑绿，如实记录）；设计复核 PASS WITH CONDITIONS 归档 DEV-REVIEW-071 §6，U1R-01…07 处置完毕 |
| [DEV-TASK-080 — 072 §7 落地：计划契约“指向”列与 TR2 首次提交阻止](DEV-TASK-080-072指向列-计划契约-TR2首次提交.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Completed · Owner“go”批准合并 2026-12-19**（Owner 委托择项）— [ai-pm PR #72](https://github.com/Idevance/ai-pm/pull/72) squash 合并为 master `85b77149`（CI Tiered + PA-07 首轮全绿）；076 记录的 TR2 首次提交空放行残余闭合；计划级 TR3 留待计划判据结构化增量 |
| [DEV-TASK-081 — 里程碑验收 REST/UX 与 SignAcceptance 红线闸接线](DEV-TASK-081-里程碑验收-SignAcceptance红线闸.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Completed · Owner 三次批准（合并/批准/批准）2026-12-19** — 三分增量 squash 合并：增量 1→`882e28c7`（PR #73）、增量 2→`8f1201f6`（PR #74）、增量 3→`ccd0fba8`（PR #75，CI Tiered run 50465289756 首轮全绿 @ `21c2ae18`）；里程碑验收全链（基线提议/批准 → SignAcceptance 单事务正式验收 → reopen/reaccept）落地 |
| [DEV-TASK-085 — U1R-05 落地：“不单独验收”依据种类扩至 R/AC](DEV-TASK-085-U1R05-依据种类-实现.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Completed · Owner“全部批准”2026-12-19**（DEV-决策-013）— [ai-pm PR #76](https://github.com/Idevance/ai-pm/pull/76) squash 合并为 master `b98df93e`（CI Tiered run 50467762955 全绿）；设计复核 PASS WITH CONDITIONS 归档 DEV-REVIEW-071 §7 |
| [DEV-TASK-086 — 计划判据结构化与计划级 TR3](DEV-TASK-086-计划判据结构化-计划级TR3.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Completed · Owner“全部批准”2026-12-19**（增量池 #1）— [ai-pm PR #77](https://github.com/Idevance/ai-pm/pull/77) 变基后 squash 合并为 master `54d55c00`（CI Tiered + PA-07 全绿 @ `dc8516bb`）；080 残余（计划级 TR3 无挂载面）闭合 |
| [DEV-TASK-087 — SignAcceptance 存量路径退役](DEV-TASK-087-SignAcceptance存量路径退役.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Completed · Owner“先收尾”2026-12-19**（增量池 #2）— [ai-pm PR #78](https://github.com/Idevance/ai-pm/pull/78) squash 合并为 master `a4d975df`（CI Tiered + PA-07 全绿 @ `7448b6c5`）；`acceptance_revision_id` 编译期必填，legacy 翻转分支删除；正式验收唯一路径 = 单事务基线+证据契约 |
| [DEV-TASK-093 — HCI-01 Goal-chat 1.0 Alpha 设计闭环](DEV-TASK-093-HCI-01-Goal-chat-1.0-Alpha-设计闭环.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Completed · AI-approved with conditions（委托设计审查权限）** — Alpha 基线及 13 个验收场景完成；跨文档审查 PASS WITH CONDITIONS；5 项后续条件保留；实现未授权 |
| [DEV-TASK-094 — HCI-01 AI-PM Candidate Intake 现状调查与最小绑定设计](DEV-TASK-094-HCI-01-AI-PM-Candidate-Intake-现状调查与最小绑定设计.md) | DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION | **Completed · AI-approved with conditions（委托设计审查权限）** — AI-PM `82529535` 现状调查完成；旧 Conversation→Discovery 不可复用；Candidate Intake Protocol Draft 0.1.0 已登记；身份/授权、传输与 schema 仍阻塞实现 |
| [DEV-TASK-095 — HCI-01 Goal-chat OwnerScope 身份与授权能力审计](DEV-TASK-095-HCI-01-Goal-chat-OwnerScope-身份与授权能力审计.md) | DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION | **Completed · AI-approved with conditions（委托设计审查权限）** — 人类身份已实现；Service JWT 被业务 REST 拒绝；Team CPK 仅 /mcp；Product/Project 现有授权不能替代 Goal-chat 用户委托；六项后续裁决保留 |
| [DEV-TASK-096 — HCI-01 Goal-chat Service Identity 与 Delegated Authorization 设计](DEV-TASK-096-HCI-01-Goal-chat-Service-Identity与Delegated-Authorization设计.md) | DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION | **Completed · AI-approved with conditions（委托设计审查权限）** — 推荐独立 Goal-chat workload identity + AI-PM 持久化窄权限 delegation grant；Product/Project 资格、LMMS issuer/audience、grant 生命周期和选择证据信任边界待 Owner 裁决；协议未改版、未授权实现 |
| [DEV-TASK-097 — HCI-01 Candidate Intake 最终语义协议收敛](DEV-TASK-097-HCI-01-Candidate-Intake-最终语义协议收敛.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Completed · AI-approved with conditions（委托设计审查权限）** — Candidate Intake Protocol Draft 0.2.0 语义基线完成；workload identity、one-time handoff grant、OwnerScope、selection trust boundary、durable receipt/idempotency 与 CUT authority 分离已收敛；Owner acceptance、issuer/eligibility/TTL 等条件保留；无实现授权 |
| [DEV-TASK-098 — HCI-01 Candidate Intake 决策证据核验与协议清理](DEV-TASK-098-HCI-01-Candidate-Intake-决策证据核验与协议清理.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Completed · AI-approved with conditions（委托设计审查权限）** — AI-PM source baseline `82529535` 复核不变；Candidate Intake Protocol Draft 0.2.1 清理旧条款并统一 receipt/workload/grant/OwnerScope/决策门禁；D-01/D-02/D-03/D-04/D-06、C-01、SEL-01 仍待 Owner 裁决；无实现授权 |
| [DEV-TASK-099 — HCI-01 Candidate Intake Owner 决策登记与物理契约就绪性评估](DEV-TASK-099-HCI-01-Candidate-Intake-Owner决策登记与物理契约就绪性评估.md) | DESIGN + DOCUMENTATION + REVIEW | **Completed · AI-approved with conditions（Owner 明确委托决策）** — D-01/D-02/D-03/D-04/D-06/C-01/SEL-01 已登记 Owner 决策；Protocol Draft 0.2.2 语义已接受（附条件）；身份证据、Product 授权、TTL/撤销线性化与物理契约仍阻塞实现；无实现授权 |
| [DEV-TASK-100 — HCI-01 LMMS Service Identity 集成核验与 Candidate Intake 修正](DEV-TASK-100-HCI-01-LMMS-Service-Identity集成核验与Candidate-Intake修正.md) | DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Completed · AI-approved with conditions** — Infra service-JWT/bootstrap/audience-grant 路径与 AI-PM inbound service-token rejection 已核验；Protocol Draft 0.2.3 / design addendum 更新；Goal-chat owner/grant provisioning 与 AI-PM narrow inbound boundary 仍阻塞启用；无实现授权 |
| [DEV-TASK-101 — HCI-01 Goal-chat 内部模块部署边界决策与协议修订](DEV-TASK-101-HCI-01-Goal-chat内部模块部署边界决策与协议修订.md) | DESIGN + REVIEW + DOCUMENTATION | **Completed · AI-approved with conditions（Owner-confirmed architecture decision）** — Goal-chat 1.0 Alpha 确认为 AI-PM 内部独立领域模块，不是独立微服务；Protocol Draft 0.2.4 已修订；保留用户委托/OwnerScope 授权；无实现授权 |
| [DEV-TASK-102 — HCI-01 Goal-chat Candidate Intake 进程内物理契约设计](DEV-TASK-102-HCI-01-Goal-chat-Candidate-Intake进程内物理契约设计.md) | DISCOVERY + ANALYSIS + DESIGN + DOCUMENTATION | **Completed · AI-approved with conditions** — 进程内应用接口、trusted human context、明确 consent、OwnerScope 校验、durable receipt 原子性、幂等与审计已收敛；Protocol Draft 0.2.5 已更新；一致性 PASS WITH CONDITIONS；Product 授权未证明条件已由 DEV-TASK-103 源码核验解除；实现级绑定仍保留条件；无实现授权 |
| [DEV-TASK-103 — HCI-01 Candidate Intake 实现前置条件源码核验](DEV-TASK-103-HCI-01-Candidate-Intake实现前置条件源码核验.md) | DISCOVERY + SOURCE AUDIT + DESIGN + DOCUMENTATION | **Completed · AI-approved with conditions** — AI-PM 认证门、Project/Product owning-Team active-human 授权、application module、事务与双审计管线已核验；Product 授权能力已由源码证明；Protocol Draft 0.2.6 已更新；实现仍未授权 |
| [DEV-TASK-104 — HCI-01 Candidate Intake 最小持久化模型设计](DEV-TASK-104-HCI-01-Candidate-Intake最小持久化模型设计.md) | DESIGN + DOCUMENTATION | **Completed · AI-approved with conditions** — 采用单一 Receipt aggregate 保存不可变候选包；唯一键 `(tenant_id, handoff_id)`；定义幂等/冲突、并发恢复及 Project/Product 分离审计原子性；Protocol Draft 0.2.7；实现未授权 |
| [DEV-TASK-106 — HCI-01 Goal-chat 讨论成果独立保留设计](DEV-TASK-106-HCI-01-Goal-chat讨论成果独立保留设计.md) | DESIGN + DOCUMENTATION | **Completed · AI-approved with conditions** — Discussion Outputs 可在讨论中逐步形成；其保留独立于 Goal-chat Completed/Cancelled；保留、引用、采纳与 Candidate Handoff 分离；Alpha 基线与补遗已更新；无实现授权 |
| [DEV-TASK-107 — HCI-01 Discussion Output Workspace 交互设计](DEV-TASK-107-HCI-01-Discussion-Output-Workspace交互设计.md) | DESIGN + DOCUMENTATION | **Completed · AI-approved with conditions** — Chat 中提出草稿、用户明确保留；Subject Workspace 轻量索引；详情按需查看；引用/采纳/交接分离；Alpha 基线更新；无实现授权 |
| [DEV-TASK-108 — HCI-01 Discussion Output 归属与生命周期设计](DEV-TASK-108-HCI-01-Discussion-Output归属与生命周期设计.md) | **Completed · AI-approved with conditions** | **Owner “go” — bounded design/documentation only** | [Design addendum V0.1](../../设计/HCI-01-Discussion-Output归属与生命周期补遗-V0.1.md); Goal-chat owns each Output; source Subject is provenance; retained Outputs survive Subject/Goal-chat terminal states; cross-context reuse is reference-only; no implementation authorized |
| [DEV-TASK-109 — HCI-01 跨 Goal-chat 成果发现与复用交互设计](DEV-TASK-109-HCI-01-跨Goal-chat成果发现与复用交互设计.md) | DESIGN + DOCUMENTATION | **Completed · AI-approved with conditions** | **Owner “go” — bounded design/documentation only** | [Design addendum V0.1](../../设计/HCI-01-跨Goal-chat成果发现与复用交互补遗-V0.1.md); natural-language, on-demand discovery within authorized scope; one-request read/reference; provenance visible; no global knowledge base or implementation authorization |
| [DEV-TASK-110 — HCI-01 Discussion Output 设计单元整体一致性评审](DEV-TASK-110-HCI-01-Discussion-Output设计单元整体一致性评审.md) | DESIGN REVIEW + DOCUMENTATION | **Completed · AI-approved with conditions** — DEV-TASK-106–109 整体一致性 **PASS WITH CONDITIONS**；三项精确条件记录于评审报告；无实现授权 |
| [DEV-TASK-105 — SEM 运维台 Computer 详情路由改造（列表-详情分离）](DEV-TASK-105-SEM-运维台-Computer-详情路由改造.md) | IMPLEMENTATION + VALIDATION | **Completed** — Owner 2026-12-21「激活，go」；实施 `1dc7f4f` 经 Owner 合并指令 merge `7592869` 入 ai-pm-frontend main；门禁全绿 + A6 fixture 走查（result/DEV-TASK-105/）；规则面=TB-015 |
| [DEV-TASK-082 — 1.0 alpha 单机部署方案与首次部署](DEV-TASK-082-1.0-alpha-单机部署方案与首次部署.md) | IMPLEMENTATION + OPERATION + VALIDATION + DOCUMENTATION | **In Progress · Authorized（增量 1–2）**（方案与 §14.3 八项裁决已确认 +「含增量」授权增量 2——[DEV-决策-014](../决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-12 修订，方案最终 PASS @ blob `5b55f649`）— [DEV-PLAN-011](../计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md) W1；增量 1 部署方案交付完成（`result/DEV-TASK-082/`，进 ai-pm `infrastructure/` 需 Owner 指定执行方）；**增量 2 主机只读预检已授权，待 Owner 指定执行者与 SSH 访问方式**（范围严格限方案 §10 只读清单）；增量 3–4 未授权；裁决：LMMS 镜像从 infra `f7343c54` 构建、附带 rabbitmq、SWAGGER 关闭、端口待预检 |
| [DEV-TASK-083 — 前端建项目补 team_id](DEV-TASK-083-前端建项目-补-team-id.md) | IMPLEMENTATION + VALIDATION | **In Progress · Authorized（实施已交付；PR 经 Owner 指示豁免）**（Owner 指示「分派 083，go」分派执行智能体，后指示「不用创建 PR了」——交付以分支 [fix/dev-task-083-project-create-team-id](https://github.com/Idevance/ai-pm-frontend/tree/fix/dev-task-083-project-create-team-id) @ `ca5c4db` 为准（基线 main `4712ff2`，恰 §9 五文件），§6.3 门禁全过；设计 Owner 已确认 @ blob `70290111`、DEV-REVIEW-074 最终 PASS——[DEV-决策-014](../决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md)；审查/合并/采用由 Owner 决定）— [DEV-REQ-004](../需求/DEV-REQ-004-1.0-alpha-自举.md) B-1 至 B-3；[设计稿](../../设计/前端-建项目-团队归属-设计-V1-2026-12-19.md)；[DEV-PLAN-011](../计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md) W2；`createProject` 请求体补 `team_id`；不改后端 |
| [DEV-TASK-084 — Harness 接入 /mcp 与团队级凭据](DEV-TASK-084-Harness-接入-MCP-与团队级凭据.md) | DESIGN + IMPLEMENTATION + VALIDATION + DOCUMENTATION | **In Progress · Authorized（增量 1–2 Completed）**（Owner 2026-12-19「批准」合并——ai-pm master `81c7dc29` = PR #79 squash（gh 合并 403 → 专用检出手动 squash + SSH push，过程如实入档）；此前 DEV-REVIEW-077 PASS + 单点确认全 CLOSED + CI tier-2 全绿 @ `626bdece`）— [DEV-REQ-004](../需求/DEV-REQ-004-1.0-alpha-自举.md) C-1 至 C-8；[DEV-PLAN-011](../计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md) W3、D8；OD-02 补记、Client Registry Q-B 补记、IVP-MCP-AGENT-001 注记、协议记录 IVP-AI-PM-MCP-001（Draft V0.1）均已入档；**增量 3 接入实测未授权，且依赖 W1 部署完成**（082 预检执行者 + SSH 仍待 Owner）；个人 `cpk_` 保留并冻结（D14-5） |
| [DEV-TASK-165 — Idevance React 前端架构与 Vue 迁移设计](DEV-TASK-165-React前端架构与迁移设计.md) | SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION | **Paused（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) 暂停令 2026-12-27；原 In Progress · Authorized（仅架构审计/设计/文档））** — 架构候选五份已交付并完成独立架构评审（2026-12-26：NEEDS REVISION 0/6/9/5，报告归档 [result/DEV-TASK-165](../../result/DEV-TASK-165/INDEPENDENT-ARCHITECTURE-REVIEW-REPORT-V0.1.md)）；候选 blob 未动 | [Issue #54](https://github.com/Idevance/dev-ai-om/issues/54)；候选归档 result/DEV-TASK-165/README.md；R-01…R-06 整改、独立复核、Owner 验收随暂停令全部冻结；不授权修改 frontend 代码 |
| [DEV-TASK-167 — Idevance React 前端第一阶段实现（Bootstrap + App Shell）](DEV-TASK-167-React前端第一阶段实现.md) | IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Paused（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) 暂停令 2026-12-27；原 In Progress · Authorized）** — App Shell、Overview、四区路由、Goal-chat Conversation-only 初始态已实现（CI 全 PASS） | [PR #7](https://github.com/Idevance/frontend/pull/7) **MERGED**（冻结事实 2026-12-27）；[Evidence archive](../../../result/DEV-TASK-167/README.md)；独立审查/Owner 验收未完成即冻结；不含 merge/deploy/旧 Vue 变更 |
| [DEV-TASK-170 — React 前端 IAM 认证与会话安全实现（契约文档未登记；治理缺口如实登记为 DEV-决策-031 D31-6）](../../../result/DEV-TASK-170/README.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Paused（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) 暂停令 2026-12-27）** — 冻结事实：PR #8（feat/dev-task-170-auth）**MERGED**；交付归档 result/DEV-TASK-170/；无 docs/开发/任务/ 契约文档（D31-6） | 暂停期间不推进；在途候选工作冻结；恢复/处置归 Owner 决定 |
| [DEV-TASK-166 — Idevance React 前端产品交互设计](DEV-TASK-166-React前端交互设计.md) | DISCOVERY + UX DESIGN + ANALYSIS + DOCUMENTATION | **Paused（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) 暂停令 2026-12-27；原 In Progress · Authorized（仅产品交互设计/文档/评审））** — React 原生交互模型 V0.2、核心页面线框 V0.2、状态矩阵 V0.1、API 映射已交付；协调方预检完成（非独立评审） | [Issue #55](https://github.com/Idevance/dev-ai-om/issues/55)；DEV-TASK-165 架构对齐与独立 UX 评审随暂停令冻结；已交付候选保留为证据；不含 React 实现 |

DEV-TASK-028 已按 Owner 指示登记为 Proposed / inactive；依赖 DEV-TASK-027 的 Domain Object / WorkPackage、WorkObjectEntry、Requirement Owner 与 Milestone 关系基线进入 mainline，并经 Owner 重新激活后才可执行。

DEV-TASK-001–006 是调查/规划任务，不授权关联仓库实现、PR 合并、发布或部署。DEV-TASK-008 的 Task 状态为 In Review；其标准文档自身仍为 Proposed，未获负责人明确激活前不得作为生效强制标准。DEV-TASK-017 是审查发现修复记录，状态以其 Task 文件为准。其他 Task 的执行须遵守各自的授权边界。


## Capability-audit follow-up boundaries (2026-12-07)

- DEV-TASK-002 and DEV-TASK-003 remain the discovery owners for SEM Data Channel review/default-branch integration and Linux/Windows Runner host integration. Their current audit reconciliation is recorded in those task files; no implementation is authorized.
- DEV-TASK-004 remains the Artifact integration discovery owner. Persisted delegation issuance is split into the design-only DEV-TASK-020; implementation requires a later explicit authorization.
- DEV-TASK-019 is the S04 Task Plan UI governance design task. It does not authorize frontend/backend implementation.
- DEV-TASK-021 defines real S05 SEM/Runner/Delivery/Review/Acceptance validation, but is not executable until its prerequisite gates and environment authorization are satisfied.
- Task registration is not execution approval. Proposed tasks remain inactive until the Owner explicitly activates them.


### DEV-TASK-019 design artifact

- [S04 Task Plan UI Governance Design V1](../../设计/S04-任务-计划-UI-治理-设计-V1.md) — draft for Owner review; not approved for implementation.


DEV-TASK-023 的 R3 并发整改已在 `smark-sem` PR #28 完成并通过 exact-head 独立复审；协议冻结、PR 合并、Runner/AI-PM 集成仍分别受各自门槛与授权约束。

### DEV-TASK-027 design artifact

- [DEV-PLAN-002 — WorkPackage Persistence and Migration Specification V1.0](../计划/DEV-计划-002-工作包-持久化-迁移-规格-v1.md) — Proposed technical specification; independent review and Owner approval required before implementation.

DEV-TASK-030 已由 Owner 于 2026-12-09 授权激活；实现必须从 ai-pm#55 当前 head 分支继续，不得改写既有 PR 历史。PR 合并、生产/共享数据库操作、清库、部署与发布均不在本 Task 授权内。


## DEV-TASK-027 Delivery lifecycle follow-up series

All six follow-up records below are **Proposed / Not Authorized**. Their registration does not authorize dispatch or implementation.

| Task | Type | Current state |
|---|---|---|
| [DEV-TASK-027-FOLLOWUP-01 — RUNTIME-02 Independent Review](DEV-TASK-027-后续-01-运行时02-独立-评审.md) | REVIEW + VALIDATION + DOCUMENTATION | Proposed · Authorized (read-only) |
| [DEV-TASK-027-FOLLOWUP-02 — SEM-Backed Runtime Verification](DEV-TASK-027-后续-02-sem-支持-运行时-验证.md) | VALIDATION + ANALYSIS + DOCUMENTATION | Proposed · Not Authorized |
| [DEV-TASK-027-FOLLOWUP-03 — Delivery Lifecycle Contract](DEV-TASK-027-后续-03-交付-运行-生命周期-契约.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | Proposed · Not Authorized |
| [DEV-TASK-027-FOLLOWUP-04 — Accepted Delivery Run Terminalization](DEV-TASK-027-后续-04-已接受-交付-运行-终态化.md) | IMPLEMENTATION + VALIDATION + REVIEW | Proposed · Not Authorized |
| [DEV-TASK-027-FOLLOWUP-05 — Rework TaskReady Re-Dispatch](DEV-TASK-027-后续-05-返工-任务就绪-重新分派.md) | IMPLEMENTATION + VALIDATION + REVIEW | Proposed · Not Authorized |
| [DEV-TASK-027-FOLLOWUP-06 — Delivery Lifecycle Regression and Closeout](DEV-TASK-027-后续-06-交付-生命周期-回归-与-收尾.md) | VALIDATION + REVIEW + DOCUMENTATION | Proposed · Not Authorized |

Dependency sequence: FOLLOWUP-01 / 02 → FOLLOWUP-03 → FOLLOWUP-04 + 05 → FOLLOWUP-06. FOLLOWUP-04 and FOLLOWUP-05 solve distinct defects; both are required for the rework lifecycle to be considered closed. The overall DEV-TASK-027 remains In Progress.


### DEV-TASK-044 remediation children

| Task | Type | Current state |
|---|---|---|
| [DEV-TASK-046 — Team-wide authority channel fix](DEV-TASK-046-团队-权威-通道-修复.md) | IMPLEMENTATION | **In Review · Authorized** — implementation complete at `e8cf431b`; local regression checks pass |
| [DEV-TASK-047 — Team-wide authority channel tests](DEV-TASK-047-团队-权威-通道-测试.md) | TEST + VALIDATION | **In Review · Authorized** — regression matrix complete at `2b2af6dd`; local suites pass |
| [DEV-TASK-048 — Team-wide authority independent review](DEV-TASK-048-团队-权威-独立-评审.md) | INDEPENDENT REVIEW + VALIDATION | Proposed · Not Activated |

### DEV-TASK-045 remediation child

| Task | Type | Current state |
|---|---|---|
| [DEV-TASK-049 — Project Member Owner authority fix](DEV-TASK-049-项目-成员-负责人-权威-修复.md) | IMPLEMENTATION + TEST | **In Review · Authorized** — implementation/tests complete at `dde41297`; local suites pass |


### Authority remediation refresh — 2026-12-10

PR #55 is OPEN / unmerged at `611964426b494ec9d560cc19372320f8df14d3ab`. DEV-TASK-046/047/049 are In Review; DEV-TASK-050's implementation and its fixture/ordering/vocabulary/assertion-scope test-only corrections are all present at the exact head. PA-07 run `48560397745` and PA-08 run `48560397750` completed SUCCESS on the exact head (PA-08's windows-mirror-lock SUCCESS is a vacuous zero-match pass — DEV-TASK-043 F-2); Frontend CI run `48560397807` remains queued and non-blocking by Owner instruction. DEV-TASK-043's final independent review was delivered 2026-12-10 with verdict **CHANGES_REQUIRED** (DEV-TASK-050 remediation verified PASS; new F-1 P1-class channel-blind run-execution-authorization write guard, pre-existing vs base, plus F-2…F-5 recorded). DEV-TASK-048 remains inactive and is not dispatched.


### DEV-TASK-050 security follow-up — 2026-12-10

DEV-TASK-043 exact-head review identified Project Member roster and Product activity feed read paths that did not enforce `CallerScope`. DEV-TASK-050 is **In Progress / Owner Authorized**; implementation and regression tests are on PR #55 HEAD `61196442`. Exact-head PA-07/PA-08 are SUCCESS and DEV-TASK-043's independent review verified the remediation PASS on 2026-12-10; Owner Task acceptance remains pending. The same review registered follow-up finding F-1 (channel-blind run execution-authorization write guard) which requires its own Owner-approved remediation Task.

### DEV-TASK-051 F-1 remediation — 2026-12-10

Owner disposition of the DEV-TASK-043 CHANGES_REQUIRED verdict: the CallerScope / TrustedHuman-ExplicitGrant design is confirmed and frozen as [DEV-DECISION-005](../决策/DEV-决策-005-调用方范围-授权-冻结.md); F-1 remediation is registered as DEV-TASK-051, covering the `pm_runs` execution-authorization write guard, the `run_authorization_ctx` principal-binding defect, the same-family channel-blind surfaces found by the full-chain sweep (`admin_config`, `pm_devices` admin/credential branch, `principals` PATCH, `team_llm_catalog`), plus DEV-TASK-043 F-2 (vacuous `windows-mirror-lock` CI pass) and F-3 (`my_feed` SQL parameterization). Implementation targets the existing PR #55 branch; PR #55 is not approved or merged by this work, and DEV-TASK-048 remains Proposed / Not Activated.

### DEV-TASK-051 delivery — 2026-12-11

Implemented on PR #55 at HEAD `6f6614853118ff3a4880804742595385aaf342d9` (commits `b92bf09d`, `0eabfd4d`, `b0e20767`, `6f661485`). Local suites green (only the 3 pre-existing `e2e_flow` environment failures, unchanged from the finding baseline). Exact-head GitHub CI: PA-07 run `48588938491` and PA-08 run `48588938695` SUCCESS on all 8 jobs — the reworked `windows-mirror-lock` step provably executed 8 real tests (F-2 closure evidence); Frontend run `48588938533` remains queued and non-blocking per Owner instruction. Task status is **In Review**; the independent review request package is [DEV-REVIEW-016](../评审/DEV-REVIEW-016-dev-task-051-执行-授权-独立-评审-请求-2026-12-11.md). PR #55 remains OPEN/unmerged with its CHANGES_REQUIRED verdict awaiting re-evaluation after review; no merge authorization is implied.

### DEV-TASK-051 independent review verdict — 2026-12-11

Independent exact-HEAD review (dispatched session, not an implementation author) completed at `6f6614853118ff3a4880804742595385aaf342d9`: **PASS** — criteria A–I all pass, no P1/P2 findings ([DEV-REVIEW-016 result](../评审/DEV-REVIEW-016-dev-task-051-执行-授权-独立-评审-结果-2026-12-11.md)). Three new P3 findings registered and pending Owner disposition: R-F-1 corrects the frontend characterization (run `48588938533` completed as FAILURE at install-stage pnpm registry timeout `192.168.2.12:14873` ETIMEDOUT — not the previously narrated "prism lint"; non-blocking status unchanged, and the diff range contains zero frontend files), R-F-2 records test-coverage hardening nuances (handler-vs-service denial attribution, machine-channel 403-before-404 case, branch isolation), R-F-3 notes DEV-DECISION-005 §2 wording tension with the retained legacy `aud`→interactive inference (pre-existing, out of range; documentation-only alignment candidate). The reviewer independently re-ran five targeted suites green (`execution_authorization_channel` 6/6, `acp06_07` 6/6, `work_item` 12/12, `team_authority_matrix` 9/9, pm-infrastructure lib 8/8) and verified PA-07/PA-08 headSha correspondence. Task remains **In Review**: Owner Task acceptance and PR #55 merge re-evaluation remain separate, currently unauthorized gates; PR #55 stays unmerged; DEV-TASK-048 remains Proposed / Not Activated.


### DEV-TASK-014 implementation decomposition

- [DEV-PLAN-007 — Runner Cleanup Implementation Decomposition](../计划/DEV-计划-007-运行器-清理-实施-分解.md) — V1.3 accepted design direction; V1.3.1 exact text Owner-approved as bounded amendments. DEV-TASK-056…063 are registered; DEV-TASK-056 is In Review (the unified WS-0 logical contract is Owner-confirmed — V0.2 with conditions C-1…C-5 as implemented by the exact V0.3 blob `e16dd376`), while DEV-TASK-057…063 remain Proposed / Not Authorized. No implementation Task is activated; implementation and protocol freeze remain separately gated.


#### DEV-TASK-014 — WS-0 contract baseline

- [WS-0 Cross-Repository Cleanup Contract and Evidence Baseline](../计划/DEV-计划-007-WS0-跨-仓库-契约-证据-基线.md) — current source evidence refreshed; unified Owner confirmation recorded 2026-12-13 (V0.2 with conditions, as implemented by V0.3). Includes canonical identity register, lifecycle crosswalk, release-proof distinction, event inventory and OR-01…OR-09 implementation-evidence mapping. OR-03 and R-2 remain open; no protocol freeze or implementation authorization.
- [WS-0 Unified Cross-Repository Logical Contract Candidate V0.2](../计划/DEV-计划-007-WS0-统一-跨-仓库-契约-候选-v0.2.md) — **Owner-confirmed 2026-12-13 with conditions C-1…C-5, since implemented by the [V0.3 textual revision](../计划/DEV-计划-007-WS0-统一-跨-仓库-契约-候选-v0.3.md) (the confirmed text)**: bounded revision of V0.1 per DEV-REVIEW-024 CHANGES_REQUIRED; follow-up review DEV-REVIEW-025 PASS WITH FOLLOW-UP; commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`, blob `b355709406893c0fbb660725bf14de9729b74c3f`; preserved unchanged; not protocol-frozen. Predecessor: [V0.1](../计划/DEV-计划-007-WS0-统一-跨-仓库-契约-候选-v0.1.md) blob `abb8e00d81f37f1bb9d2e69efb447532514f082e` (preserved, reviewed target of DEV-REVIEW-024).
- [WS-0 Unified Cross-Repository Logical Contract V0.3](../计划/DEV-计划-007-WS0-统一-跨-仓库-契约-候选-v0.3.md) — **Owner-confirmed unified WS-0 logical contract baseline (2026-12-13)**：落实 Owner 条件 C-4/C-5 的有界文字修订（FU-1…FU-6 文字更正、C-3 确认标注与 DEV-DECISION-PACKAGE-007 §6 的 OR-05/OR-06 两条文字澄清；C-1、C-2 已成为正文）；跟进复核 DEV-REVIEW-026 PASS（7×P3 N-1…N-7，不阻塞）；commit `7277c32e0929e5cc3be1164f1cabce6d3377cbff`，blob `e16dd37631edfba260c337c097b78c73672a7025`。**已确认基线读作"V0.2 及其条件 C-1…C-5，按 V0.3 落实"；C-5 的复审前置条件已满足，实施授权仍是单独门槛；§10 门槛不变，未协议冻结。**


- [WS-0 Owner Resolution Package](../计划/DEV-计划-007-WS0-负责人-解析-包.md) — OR-01…OR-09 Owner-approved technical decisions; V1.3.1 text approved; five component boundaries remain evidence responsibilities. Unified cross-repository contract confirmation was recorded on 2026-12-13 (DEV-DECISION-PACKAGE-007 §6); the V0.3 textual revision that implements its conditions was confirmed the same day (DEV-DECISION-PACKAGE-007 §7).


## DEV-TASK-014 formal implementation task series — 2026-12-12

The Owner approved the DEV-TASK-013/014 design direction and requested WS-0…WS-7 registration as DEV-TASK-056…063. DEV-TASK-056 is In Review for Owner Task acceptance (unified WS-0 logical contract confirmed — V0.2 with conditions C-1…C-5 as implemented by exact V0.3 blob `e16dd376`, after DEV-REVIEW-026 PASS); DEV-TASK-057…063 remain Proposed / Not Authorized. Registration does not activate implementation, contract freeze, schema/API changes, test execution, host operations, physical cleanup, PR merge, release or deployment.

Dependency order: DEV-TASK-056 (component evidence reconciliation and single Owner unified contract confirmation) → DEV-TASK-057/058/061 (WS-1/2/5, after WS-0); DEV-TASK-059/060 (WS-3/4, after shared contracts and platform capability review); DEV-TASK-062 (WS-6 integrated conformance); DEV-TASK-063 (WS-7 independent security review). WS-1/2/5 may be prepared in parallel after WS-0, while shared contract fields must be reconciled before implementation. WS-3 and WS-4 may proceed in parallel only after shared contracts and preservation rules stabilize.

The approved design is the target baseline; current evidence still says V1.3 physical cleanup capability is **NOT DEMONSTRATED**. Every implementation Task requires separate explicit Owner activation and any required schema, environment, destructive-test, merge/release/deployment approvals. WS-7 must be performed by a reviewer independent of the design and implementation authors.


### DEV-TASK-014 / WS-0 governance and review update — 2026-12-12

DEV-REVIEW-023 is the first full independent adversarial review without a coordinating-assistant reservation. It accepted the V1.3 design direction but requires bounded text amendments before protocol freeze. Owner-approved V1.3.1 records R-1…R-16 and scenarios 56–67. The previous five-person contract-owner assignment model is superseded: the Idevance Owner is the sole final decision authority; the five component boundaries remain evidence-mapping dimensions. Optional LLM review is advisory only.

DEV-TASK-056 remains authorized for bounded documentation and read-only evidence reconciliation. This does not activate DEV-TASK-057…063 or authorize implementation, tests, host operations, physical cleanup or protocol freeze.


### PR #55 merge reconciliation — 2026-12-14

GitHub confirms [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55) merged on 2026-12-13 at 11:13:59 UTC by `luqizheng`; final PR head `9be9817075ac57f0dc27deaf0efbf8928d2175fb`, base `20262a91111a89c6c7c2f8f6662885944a0fedfa`, merge commit `44bd2be64838032f409708d817d80c7959c0ded3`. The merge commit is the current `ai-pm/master` head at reconciliation time. The final GitHub review event is COMMENTED by the PR-author account and reports PASS with seven P3 follow-ups; reviewer independence is not established by GitHub account metadata. Therefore DEV-TASK-038, DEV-TASK-043, DEV-TASK-050 and DEV-TASK-055 remain In Review pending Owner acceptance and/or independent-review provenance; merge does not imply Task completion. DEV-TASK-051 and DEV-TASK-030 remain Completed as previously accepted; only their linked PR lifecycle references are updated.


## HCI-01 Goal-chat architecture preparation — 2026-12-21

| Task | Type | Status |
|---|---|---|
| [DEV-TASK-111 — HCI-01 Goal-chat 1.0 Alpha 实现前架构设计](DEV-TASK-111-HCI-01-Goal-chat实现前架构设计.md) | DISCOVERY + SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION | **In Progress · Authorized (bounded source inspection and documentation only)** — [Architecture design V0.1](../设计/HCI-01-Goal-chat-1.0-Alpha-实现前架构设计-V0.1.md); [source audit record](../../../result/DEV-TASK-111/实现前架构设计与源码核验记录-2026-12-21.md); no AI-PM source/schema/API/test changes or implementation authorization; overall architecture consistency review PASS WITH CONDITIONS (DEV-TASK-111 §11 / result §9); G-2 OwnerScope→Product/Project visibility mapping closed at architecture level; query-level enforcement remains an implementation acceptance requirement; G-4 durable background Execution architecture decision closed with implementation preflight; G-3 physical schema and G-5 physical provenance constraints remain open for implementation design; no implementation authorization |
| [DEV-TASK-114 — HCI-01 Goal-chat 1.0 Alpha 实现准备设计](DEV-TASK-114-HCI-01-Goal-chat实现准备设计.md) | DISCOVERY + SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION | **In Review — V0.2 Owner Accepted With Conditions; implementation separately gated** — [V0.2](../设计/HCI-01-Goal-chat-1.0-Alpha-实现准备设计-V0.2.md); [V0.2 re-review](../../result/DEV-TASK-114/独立复审-V0.2-2026-12-21.md) PASS WITH CONDITIONS; F-114-01…05 closed in design/governance docs; Owner accepted V0.2 with conditions (2026-12-21); AI-PM HEAD `82529535`; no implementation authorization |
| [DEV-TASK-115 — HCI-01 Goal-chat 1.0 Alpha 开发交付文档](DEV-TASK-115-HCI-01-Goal-chat-1.0-Alpha实现.md) | DESIGN + DOCUMENTATION + ACCEPTANCE CRITERIA | **In Review — Developer Handoff Ready** — [Task](DEV-TASK-115-HCI-01-Goal-chat-1.0-Alpha实现.md); [开发交付要求与验收标准 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md); 产品设计与验收文档已整理；技术实现交由开发团队；AI-PM 分支 migration 0076 草案已撤回；等待 Owner 验收文档包 | Developer implementation task/assignment and implementation acceptance are separate; no AI-side code implementation, DB migration, Worker activation, provider call, merge/release/deployment |
| [DEV-TASK-112 — 开发环境入口收敛：Runners 单入口（设备/执行器退役）](DEV-TASK-112-开发环境入口收敛-Runners单入口.md) | IMPLEMENTATION + VALIDATION | **Completed** — Owner 2026-12-21 裁决「用 Runners」+ 实施指令；实施 `bd8f6a7`（12 文件 +52/−899）经并发会话按 Owner IA 裁决合并入 main `d3ae5f0`（同一合并另含仓库/SSH 迁入产品域）；门禁全绿 + A5 fixture 走查（result/DEV-TASK-112/）；原编号 111 因并发会话占用重编 |


## Cognition Explorer V1 — 2026-12-22

- [DEV-TASK-123 — HCI-01 Domain Object Explorer 交互与布局设计收敛](DEV-TASK-123-HCI-01-Domain-Object-Explorer交互与布局设计收敛.md) | PRODUCT DESIGN + CONTRACT RECONCILIATION + INDEPENDENT REVIEW + DOCUMENTATION | **Active · Owner 2026-12-23 authorized P1-01/P1-02 logical contract design only**；两个候选 DRAFT 已交付；[DEV-REVIEW-079](../评审/DEV-REVIEW-079-Domain-Object-Explorer交互与布局设计独立评审请求-2026-12-23.md) 与 [DEV-REVIEW-080](../评审/DEV-REVIEW-080-P1-01-P1-02-逻辑契约独立评审请求-2026-12-23.md) 等待非作者评审；不含 API/Schema/代码/CUT/前端实现授权。

- [DEV-TASK-120 — Cognition Explorer V1 只读读取契约与 CUT 边界设计](DEV-TASK-120-Cognition-Explorer-只读读取契约设计.md) | DISCOVERY + SOURCE AUDIT + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Design Accepted — Owner ACCEPT 2026-12-22**；[D1 V0.2](../../设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md) exact blob `3ed4e5713b4060f16e76492e1b73c813d90eddd1`；[Owner acceptance record](../评审/DEV-TASK-120-Owner-设计接受记录-Cognition-Explorer-V1-只读读取契约-V0.2-2026-12-22.md)；API/wire freeze and implementation are not authorized.

## Cognition Explorer V1 — implementation Task registration (2026-12-22)

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-121 — Cognition Explorer V1 实现](DEV-TASK-121-Cognition-Explorer-V1实现.md) | DISCOVERY + SOURCE AUDIT + ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Blocked / Authorized — read-only readiness audit and central documentation only; implementation Not Authorized** | Historical readiness audit [report](../../../result/DEV-TASK-121/READINESS-BASELINE-AUDIT-2026-12-22.md) is pinned to 2026-12-22; DEV-TASK-122 refreshed heads: congition `4cfb019d`, ai-pm `277ff0b1`, frontend `2d096786`; pc-catalog is a library, legacy pm_cognition/CognitionPage are not the new provider APIs/Explorer; KB/PC/ProjC service read APIs remain absent; provider contracts, auth and aggregation decisions remain pending |


## Cognition Explorer V1 — provider read-contract design (2026-12-23)

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-122 — KB / PC / ProjC V1 服务读取契约设计](DEV-TASK-122-KB-PC-ProjC-V1-服务读取契约设计.md) | DISCOVERY + SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION | **In Progress · Authorized (bounded read-only source inspection and central design documentation only)** | KB contract DRAFT @ `d440e3e0`; ProjC provider contract DRAFT @ `4689b52a`; aggregation/identity candidate DRAFT @ `58dc2058`; review requests DEV-REVIEW-081/082/083 ready, reviewer assignment pending; PC remains gated by DEV-TASK-067 current candidate `c6e0e6f0` and genuine independent review/Owner decision; DEV-TASK-127 pc-catalog library is In Review after independent PASS/CI green, Owner acceptance pending (library only, not PC service); P1-01 `7a5a9cf6` + P1-02 `aad3865c` remain unaccepted after DEV-REVIEW-080 CHANGES REQUIRED; current source heads congition `4cfb019d`, ai-pm `277ff0b1`, frontend `2d096786`; DEV-TASK-126 is Activated but PR #81/#83 remain OPEN/unmerged, so IV-ACCESS-001 runtime alignment is not yet proven on main; no Explorer API/wire freeze or implementation |

DEV-TASK-122 is the service-contract design prerequisite for DEV-TASK-121. It does not authorize changes to cognition service repositories or canonical KB/PC/ProjC content.


## HCI-01 Goal-chat multi-LLM member collaboration design — 2026-12-26

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-168 — Goal-chat 多 LLM 成员协作架构与交互设计](DEV-TASK-168-Goal-chat-多LLM成员协作架构与交互设计.md) | SOURCE AUDIT + ANALYSIS + ARCHITECTURE DESIGN + INTERACTION DESIGN + DOCUMENTATION + INDEPENDENT REVIEW + IMPLEMENTATION (backend T0–T4+T6) | **Completed（后台范围）· Owner 实现验收 + PR #87 合并（2026-12-27，ai-pm `master@05cbe10f`）** — 设计验收 DEV-决策-030；T2–T4 全链评审闭环 PASS；T4-b 残差与合并后静态核实 G-01…G-11 转入 [DEV-TASK-179](DEV-TASK-179-DEV-TASK-168成员协作残余收口与启用.md)；未部署、未启用 worker | 残余收口与启用见 DEV-TASK-179（Proposed）；部署/真实 provider E2E 另需 Owner 授权 |


## HCI-01 Goal-chat Product authorization consistency — 2026-12-23

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-126 — HCI-01 Goal-chat Product 成员关联 Project 授权一致性修复](DEV-TASK-126-HCI-01-Goal-chat-Product成员关联Project授权一致性修复.md) | SECURITY REMEDIATION + AUTHORIZATION CONSISTENCY + TEST + VALIDATION | **Proposed · Not Activated** — follows Owner decision IV-ACCESS-001; audits PR #81 / #83; does not revive cancelled DEV-TASK-125 / PR #84 | Explicit Owner activation required before implementation; no merge/release/deployment authorization |

## PC shared-capability catalog — content model library (2026-12-23)

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-127 — PC 共享能力目录内容模型库（Idevance/congition）](DEV-TASK-127-PC-共享能力目录-内容模型库.md) | IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **Completed · Authorized** — Owner 2026-12-23 最终验收通过；已合并 congition main `4cfb019d`（CI 绿），独立评审最终 PASS（F-01…F-11 闭环 + 定向复核），result/DEV-TASK-127 已归档 | 验收仅覆盖 pc-catalog 内容模型/验证/加载能力；种子语料仍 DRAFT，SC-04/05/08 保持待决/待派发；不授权 PC Service 实现 |
| [DEV-TASK-128 — PC CUT 线路集成契约设计（AI-PM ↔ PC 服务）](DEV-TASK-128-PC-CUT-线路集成契约设计.md) | ANALYSIS + DESIGN + DOCUMENTATION | **Ready · Authorized（设计/文档）** — Owner 2026-12-23「go」；DEV-决策-017 D17-10 定其为 PC 服务实现前置硬门；产出 IVP-AI-PM-PC-CUT-001 草案 + CUT V1 §14 TBD 处置表（PC 边界） | 开工（执行方 = 控制会话或 Owner 指派）→ 独立评审 → 协议 Draft 转正须 Owner 批准 |
| [DEV-TASK-129 — PC 共享能力目录内容写入（platform 锚仓库）](DEV-TASK-129-PC-共享能力目录-内容写入.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Ready · Authorized** — Owner 2026-12-23「全按推荐」（DEV-决策-018 D18-8）；种子 15 条逐条复核后正式写入 platform 锚仓库 | **执行前置：Owner 在 GitHub 建 platform 锚仓库**（建议名 `idevance/pc-platform`）；建库后可派发 |
| [DEV-TASK-130 — 前端统一用户显示名组件 user-label（ai-pm-frontend）](DEV-TASK-130-前端统一用户显示名组件-user-label.md) | IMPLEMENTATION + VALIDATION | **Ready · Authorized** — Owner 2026-12-23「ok，你给出提示词就可以」（立项+派发）；designated 条目 `cap-e0729d5b` 落地（DEV-决策-018 D18-4 语义）；增量制：路由核实 → 组件 → 试点迁移 ≥3 处（全量 66 处另立任务）；交付物 = 分支（PR 由 Owner 决定） | 派发提示词已交 Owner；分支五门禁全绿 → Owner 验收/合并 → 目录条目转 available |
| [DEV-TASK-131 — ProjC V1 服务领域与持久化设计（Idevance/congition）](DEV-TASK-131-ProjC-V1-服务领域与持久化设计.md) | ANALYSIS + DESIGN + DOCUMENTATION | **Ready · Authorized（设计/文档）** — Owner 2026-12-23 裁决立项（DEV-决策-019 D19-7）；DomainObject 定义域/锚点拓扑/CUT 消费/读取挂接/治理/复用边界七域设计；PC 已批准设计为对齐参照非模板 | 派发提示词已交 Owner → 设计候选 → 独立评审 → Owner 批准后 ProjC 服务实现可立项 |
| [DEV-TASK-132 — Runner 自动更新功能设计（Windows / Linux）](DEV-TASK-132-Runner-自动更新功能设计.md) | ANALYSIS + DESIGN + DOCUMENTATION | **Ready · Authorized（设计/文档）** — Owner 2026-12-24 功能需求立项；版本发现/更新策略/Windows WPF 替换方案/Linux daemon 编排/校验安全/回滚/身份保持/任务保护/SEM ops 集成八域设计；IVP-RUNNER-DIST-001 兼容或修订提案 | 派发提示词已交 Owner → 设计候选 → 独立评审 → Owner 批准后实现可立项 |
| [DEV-TASK-133 — 无人值守 MCP 初始安装与注册设计（web → SEM → Runner）](DEV-TASK-133-无人值守MCP初始安装与注册设计.md) | ANALYSIS + DESIGN + DOCUMENTATION | **Ready · Authorized（设计/文档）** — Owner 2026-12-24 功能需求立项；Runner-as-installer 执行边界裁定/命令通道/安装包分发/注册信息安全传递/状态回报/幂等审计/ops 交互八域设计；IVP-SEM-RUNNER-DATA-001（已批准 v1.0.0）为命令载体基础 | 派发提示词已交 Owner → 设计候选（含执行边界修订提案）→ 独立评审 → Owner 批准后实现可立项 |
| [DEV-TASK-134 — Runner 自动更新实现（Windows / Linux）](DEV-TASK-134-Runner-自动更新实现-Windows-Linux.md) | IMPLEMENTATION + VALIDATION + REVIEW | **Ready · Authorized** — Owner 2026-12-24「go」批准 132 设计 + DIST-001 0.2.0；window/linux-runner + ai-pm-frontend sync 三仓实现（drain 硬门/rename-swap/systemd 42/防降级/回滚/身份保持/生成端 0.2.0 增量）；O-10 归属模型为实现立项前置 | 派发提示词已交 Owner → 实现分支 → 双平台实测 + 独立评审 → Owner 验收 |
| [DEV-TASK-135 — 无人值守 MCP 初始安装实现（sem + Runner 双端）](DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md) | IMPLEMENTATION + VALIDATION + REVIEW | **Ready · Authorized** — Owner 2026-12-24「go」批准 133 设计 + INSTALL-001 Approved 0.1.0；SEM 四端点/状态机/凭据存储 + 双 Runner 执行器/journal/白名单/根护栏；TBD-S1/TBD-C1 交付 + OPS-001 0.4.0 提案草案（Owner 批准门） | 派发提示词已交 Owner → 实现 → 契约测试 + TB-013 扫描 + 独立评审 → Owner 验收（生产启用另授权） |
| [DEV-TASK-136 — PC V1 服务实现（Idevance/congition）](DEV-TASK-136-PC-V1-服务实现-congition.md) | **In Review** | Owner Authorized（实现；立项材料 2026-12-24 交付） | 已交付（2026-12-24）：congition main `2d95448`（squash）+ `f4c0027`，crate `pc-service`；C-1…C-25 契约测试全过；Windows workspace 380 / Linux 容器 pc-service 92 通过；CI run `51534420824` success（MSRV 1.94.0）；偏差与待裁 DV-1…DV-8 已归档 [result/DEV-TASK-136](../../../result/DEV-TASK-136/README.md)（AMP-1 接缝、P-9 文件存储待追认、锁文件传递 crate +3、AI-PM 对端为测试替身） | 独立评审（全新代理）→ BLOCKER/MAJOR 闭环 → Owner 验收 |
| [DEV-TASK-137 — ProjC V1 服务实现（Idevance/congition）](DEV-TASK-137-ProjC-V1-服务实现-congition.md) | IMPLEMENTATION + VALIDATION + REVIEW | **Ready · Authorized** — Owner 2026-12-24 批准 131 设计（blob `e3f41c3d`，Writer=选项 A）；一仓多 Project 拓扑/DomainObject golden 规则/版本序列 CAS 发布协议/治理 fail-closed；PROJC-CUT 草案交付 + CUT 代码硬前置门；O-14 上游评审盯守 | 派发提示词已交 Owner → congition 实现分支 → 双平台全测 + 独立评审 → Owner 验收 |
| [DEV-TASK-138 — Runner Harness 盘点/检测与安装引导设计（135 设计修订）](DEV-TASK-138-Runner-Harness盘点与安装引导设计.md) | ANALYSIS + DESIGN + DOCUMENTATION | **Ready · Authorized（设计/文档）** — Owner 2026-12-24 功能需求（①七项 harness 盘点 ②idevance MCP 注册检测 ③固定引导提示词 LLM 自装+平台地址传递）并暂停 135；七域设计含执行边界修订提案（提示词引导 vs 「Runner 不注入提示词」）+ 与 INSTALL-001 并存/取代裁定 | 派发提示词已交 Owner → 设计候选 → 独立评审 → Owner 批准（含 OC）→ 135 契约修订解除暂停 |
| [DEV-TASK-139 — Product-centric 前端信息架构与人机协作入口设计](DEV-TASK-139-Product-centric前端信息架构与人机协作入口设计.md) | SOURCE AUDIT + ANALYSIS + PRODUCT DESIGN + DOCUMENTATION | **In Review · Authorized（仅设计/文档）** — Owner 2026-12-24「go」；四区域 IA 候选；WorkPackage Product ownership 已确认，专项兼容设计转 DEV-TASK-140；实现未授权；[Issue #50](https://github.com/Idevance/dev-ai-om/issues/50)；dev-ai-om 文档直接维护 main，误建 PR #51 已关闭未合并 |
| [DEV-TASK-140 — Product-owned WorkPackage 领域与持久化兼容设计](DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md) | SOURCE AUDIT + DOMAIN ANALYSIS + PERSISTENCE DESIGN + COMPATIBILITY DESIGN + REVIEW | **In Progress · Authorized（只读审计/治理文档）** — Owner 2026-12-24 确认 Product-owned WorkPackage / cross-Project Tasks；新增确认 Task `owner_project_id` / `owner_product_id` 二选一，`project_id` 为可空执行上下文，Product Task 可无 Project context；V0.3 定向独立评审 NEEDS REVISION（0 Critical / 5 Major / 4 Minor / 3 Observation）；Owner 原则保留，需 V0.4 修订后复审；V0.2 PASS WITH CONDITIONS 仅适用于 V0.2；Owner Acceptance/实现未授权；[Issue #52](https://github.com/Idevance/dev-ai-om/issues/52)；[DEV-REVIEW-140](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) |


## React frontend architecture review remediation — 2026-12-26

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-169 — React 前端架构独立评审整改](DEV-TASK-169-React前端架构独立评审整改.md) | ANALYSIS + DESIGN + REVIEW PREPARATION + DOCUMENTATION | **Paused（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) 暂停令 2026-12-27；原 In Review · Authorized（仅架构设计修订/只读审计/治理文档））** — Architecture/Runtime/Goal-chat contract/Route/i18n-theme + R-07…R-20 矩阵候选已交付；OD-01…OD-04 已裁决（A/A/A/B）保留；[Issue #58](https://github.com/Idevance/dev-ai-om/issues/58)；结果归档 [result/DEV-TASK-169](../../../result/DEV-TASK-169/README.md) | 独立定向复核（R-01/R-03/R-06 + R-07…R-20）随暂停令冻结；不含实现授权 |


## HCI-01 Goal-chat / Discussion design reconciliation — 2026-12-27

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-171 — HCI-01 Goal-chat / Discussion 领域模型设计裁决收敛与 V0.2 修订](DEV-TASK-171-HCI-01-Goal-chat-Discussion设计裁决收敛与V0.2修订.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Completed — Design Accepted With Conditions** — Owner 2026-12-27 accepted V0.2 `b194de16` / blob `89d982c1`; independent review PASS (0 BLOCKER / 0 MAJOR / 2 MINOR / 4 NIT); OQ-01…OQ-06 and original ODC-05/10/11/12 remain OPEN; MINOR-2 mandatory next-version remediation; [Issue #61](https://github.com/Idevance/dev-ai-om/issues/61); [Owner acceptance](../../../result/DEV-TASK-171/OWNER-DESIGN-ACCEPTANCE.md) | V0.2 is the current design baseline; implementation is NOT authorized and requires a separate Task and explicit Owner authorization |


## HCI-01 Goal-chat / Discussion decision closure and V0.3 — 2026-12-27

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-172 — HCI-01 OQ 裁决收敛与 V0.3 设计修订](DEV-TASK-172-HCI-01-OQ裁决收敛与V0.3设计修订.md) | ANALYSIS + DESIGN + REVIEW + DOCUMENTATION | **Completed — Design Accepted With Conditions** — V0.3 `236a6153203aab8647ac760277f4fdefaad18d23` / blob `fb33b4fd729957eafc29bbabbfd96ce918e5dca6`; independent review PASS (0 BLOCKER / 0 MAJOR / 1 MINOR / 2 NIT); [Issue #62](https://github.com/Idevance/dev-ai-om/issues/62); [Owner acceptance](../../../result/DEV-TASK-172/OWNER-DESIGN-ACCEPTANCE.md) | MINOR-1 mandatory next-version remediation; NIT-1/NIT-2 follow-up; OQ-07…OQ-11 remain OPEN; implementation NOT authorized |


## HCI-01 V0.4 implementation-readiness design — 2026-12-27

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-174 — HCI-01 V0.4 实现就绪设计：物理模型、API 与 UI 契约收敛](DEV-TASK-174-HCI-01-V0.4实现就绪设计-物理模型API与UI契约.md) | SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION | **Ready · Authorized（只读源码审计、技术设计与文档候选）** — Owner 2026-12-27 指示按 dev-ai-om 规范派发；[Issue #66](https://github.com/Idevance/dev-ai-om/issues/66) | Owner 选择执行会话后按 DEV-PLAN-009 手工交接；Project Control Session 直接评审；Owner 接受技术契约后，Backend 与 Vue 3 Frontend 实现分别按独立 Task 管理（Vue 3 前端 Task DEV-TASK-177 已于 2026-12-27 登记为 Proposed / Not Authorized）；本 Task 不授权代码实现。**登记注记（2026-12-27，[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)）：暂停令期间不得登记或激活新 React Frontend 实现 Task** |


## HCI-01 V0.4 Goal-chat Backend implementation — 2026-12-27

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-176 — HCI-01 V0.4 Goal-chat Backend 实现](DEV-TASK-176-HCI-01-V0.4-Goal-chat-Backend实现.md) | IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION | **In Progress · Owner Authorized（2026-12-27 “go”）** — accepted DEV-TASK-174 Backend baseline; implementation `Idevance/ai-pm`; [Issue #72](https://github.com/Idevance/dev-ai-om/issues/72); [acceptance record](../../../result/DEV-TASK-174/OWNER-DESIGN-ACCEPTANCE-2026-12-27.md) | Revalidate current `ai-pm/master` + migration inventory; implement 0084 → Owner triage gate → 0085; real PostgreSQL BT/CT + concurrency + tiered CI; independent exact-head review. No production DB/deploy/merge authority |


## HCI-01 V0.4 Goal-chat Vue 3 frontend implementation — 2026-12-27

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-177 — HCI-01 V0.4 Goal-chat Vue 3 前端实现](DEV-TASK-177-HCI-01-V0.4-Goal-chat-Vue3前端实现.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Proposed · Not Authorized** — Owner 2026-12-27 明确要求正式登记；[Issue #71](https://github.com/Idevance/dev-ai-om/issues/71) | DEV-TASK-174 完整设计 Owner 接受；规范 Vue 3 UI 交互规范进入 dev-ai-om main 并获 Owner 接受；provider-owned HTTP 契约接受并完成 IVP-AI-PM-HTTP-001 对齐；激活时重审并固定 ai-pm-frontend 精确基线。注册不等于激活或代码实施授权。 |


## React shared UI primitives — 2026-12-27

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-175 — React 前端统一 Button / IconButton 公共组件实施](DEV-TASK-175-React前端统一Button公共组件实施.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Paused（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) 暂停令 2026-12-27；原 Ready · Authorized）** — 执行交付已完成：冻结事实 PR #9 **MERGED** 到 frontend main；[result 归档](../../../result/DEV-TASK-175/README.md)（含 EXECUTION-DELIVERY / COORDINATOR-VERIFICATION-2026-12-27） | Project Control Session 代码验收与 Owner 验收随暂停令冻结；恢复/处置归 Owner 决定 |


## React shared UI primitives — second batch — 2026-12-27

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-178 — React 前端第二批公共 UI 组件实施](DEV-TASK-178-React前端第二批公共UI组件实施.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **Paused（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) 暂停令 2026-12-27；原 In Progress · Authorized（Input / Card / Badge / Tabs / StatusNotice））** — Phase A–G 已交付入 [PR #11](https://github.com/Idevance/frontend/pull/11)（OPEN，按 D31-3 保持原样：不合并、不关闭）；[Issue #68](https://github.com/Idevance/dev-ai-om/issues/68) | Project Control Session 验收随暂停令冻结；后续批组件路线冻结；恢复/处置归 Owner 决定 |

## DEV-TASK-168 residual close-out — 2026-12-27

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-179 — DEV-TASK-168 多 LLM 成员协作残余收口与启用准备](DEV-TASK-179-DEV-TASK-168成员协作残余收口与启用.md) | IMPLEMENTATION (bounded) + VALIDATION + DOCUMENTATION + OPERATIONS RUNBOOK | **In Progress · Authorized（Owner 2026-12-27「按推荐」激活 OD-1…OD-5）** — WP-A 已合并 ai-pm **`master@a47db0d5`**（[PR #88](https://github.com/Idevance/ai-pm/pull/88)，CI tier 2 全绿 @ `67c6438f`；G-01 关闭）；WP-D 前端词表已合入 ai-pm-frontend `main@9e581c1`（G-06 关闭），G-05 成员参与 UI 已合入 `main@4ff76d9`（G-05 关闭）；WP-E 的 168 收尾回写已合入 dev-ai-om `main@09e2ce0c`；WP-B / WP-F 已合并 ai-pm **`master@601d8205`**（[PR #90](https://github.com/Idevance/ai-pm/pull/90)，CI tier 2 全绿 @ `6b272e8f` run `52207351137`；G-03/G-09 关闭）；WP-C Runbook 已备、待隔离环境执行（AC-179-02 未完成） | OD-2 真实 provider E2E 需选定隔离项目/非生产 Provider/最便宜模型；之后 OD-4 设计任务待跑通真实协作后立项 |

## CUT 通信与源码分析驱动认知更新 — 2026-12-27

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-180 — CUT 客户端 SDK 与 KB / ProjC CUT 消费实现（Idevance/congition）](DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md) | ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW | **In Progress · Owner Authorized（仅 WP-A 设计前置）** — Owner 2026-12-28「授权」激活，Issue [#73](https://github.com/Idevance/dev-ai-om/issues/73)；授权范围仅 WP-A（CUT 客户端 SDK 设计说明、KB CUT 线路契约草案 `protocol/IVP-AI-PM-KB-CUT-001.md` Draft、独立评审请求）；实现 WP-B/C/D/E 待 WP-A 经独立评审 + Owner 批准后另行授权 | WP-A 设计候选产出 → 独立评审 → Owner 批准；之后才讨论 WP-B/C/D/E 实现授权 |
| [DEV-TASK-181 — CUT 创建/分发与 AI 团队认知角色源码分析（Idevance/ai-pm）](DEV-TASK-181-CUT创建分发与认知角色源码分析-ai-pm.md) | ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW | **In Progress · Owner Authorized（仅 WP-A 设计前置）** — Owner 2026-12-28「授权」激活，Issue [#74](https://github.com/Idevance/dev-ai-om/issues/74)；授权范围仅 WP-A（CUT 领域对象与生命周期设计、认知角色源码分析出 CUT 草案设计、独立评审请求）；实现 WP-B/WP-C 待 WP-A 经独立评审 + Owner 批准后另行授权 | WP-A 设计候选产出 → 独立评审 → Owner 批准；依赖 DEV-TASK-180 的 CUT SDK（实现阶段接线） |

## Product-level Visualizations & service-call graph — 2026-12-30

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-182 — 项目级 Visualizations 前端入口补齐（ai-pm-frontend）](DEV-TASK-182-Visualizations前端入口补齐.md) | IMPLEMENTATION + VALIDATION + DOCUMENTATION | **In Progress · Authorized（bounded）** — Owner 2026-12-30「那么可以执行了」激活；仅限 `ai-pm-frontend` 前端入口实现/验证 | 刷新 ai-pm-frontend main 基线 → Graph 页签跳转/空错态/测试；不涉及后端 |
| [DEV-TASK-183 — 产品级 Visualizations 服务调用图（AI-PM product scope）](DEV-TASK-183-产品级Visualizations服务调用图.md) | ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW | **In Progress · Authorized（Phase A design only）** — Owner 2026-12-30「那么可以执行了」激活 Wave 1；Phase B 未授权 | Phase A 设计候选 → 独立评审 → Owner 批准 → Phase B 另授权；复用 VizSpec/前端组件，AI-PM 自管 product scope，不改 artifact-service |
| [DEV-TASK-184 — Artifact Service scope-free 分层改造（tenant + artifact_id）](DEV-TASK-184-ArtifactService-Scope-Free分层改造.md) | DESIGN + IMPLEMENTATION + VALIDATION + REVIEW | **Proposed · Not Authorized（条件性后续）** — 仅当产品级/其他上层必须复用 artifact-service 生成/版本管线且 Owner 明确激活才启动 | 激活前置 = DEV-TASK-183 Phase A 决策 + Owner 授权；先设计再实现，禁止向 artifact-service 添加 product_id |

## 认知只读线路协议 0.1.1 修订 — 2027-01-01

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-186 — 认知只读线路协议 0.1.1 修订与审计证据](DEV-TASK-186-认知只读线路协议0.1.1修订与审计证据.md) | DOCUMENTATION + VALIDATION | **Completed** — Owner 2027-01-01 确认三个 PR 全部合并：`dev-ai-om` #75（`00b6f3e6`）→ #76（`9f62b8bc`）→ `congition` #5（`229b4c6b`）；0.1.1 修订/实现、KB 0.1.2 勘误（DEV-REVIEW-170 APPROVE）、G-01…G-12 与 R-1…R-4 已入档 | 遗留：PR #5 合并提交 CI `Check formatting` 因基线 rustfmt 漂移仍失败（R-4=B 未修），后续独立处理；KB 0.1.2 Owner 正式批准未单独声明 |

## HCI-01 Goal-chat 上下文供给层（Context Provider）实现 — 2027-01-02

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-187 — HCI-01 Goal-chat 上下文供给层 Context Provider 实现](DEV-TASK-187-HCI-01-Goal-chat-上下文供给层Context-Provider实现.md) | BACKEND IMPLEMENTATION + TEST | **In Review · Authorized** — Owner 2027-01-01 批准契约并裁定 D1=B（基线 `feat/dev-task-176-v04-greenfield-20261229`，stacked）/ D2=A（`code_read` 纳入首期）/ D3=B（独立任务）。已实现自动上下文包 + 受控只读轮（V1–V12）+ Context Manifest + kb/pc/projc resolver 接通；实现 PR [ai-pm #98](https://github.com/Idevance/ai-pm/pull/98) **已合并入 176 基线分支** `4c5ef123a`（合并前 head `809eba223`，含 P1 逐请求授权修复与 V1 硬上限修复），`goal_chat_context_provider` 16 项 + 其余 7 个 goal_chat 二进制 85 项 = **101/101 本地测试通过**；PR #98 无 GitHub CI 记录；集成验收见 `result/DEV-TASK-176/INTEGRATION-ACCEPTANCE-WITH-187-2027-01-02.md`。**待独立复审后决定进入 master 路径**（推荐 master 新分支移植 187 提交，不直接合并 176 分支）；未进 main、未部署 | 2027-01-02 |

## 通知系统接入（notify 全链路）— 2027-01-02

| Task | Type | Status / Authorization | Next gate |
|---|---|---|---|
| [DEV-TASK-188 — 通知系统接入（AI-PM 事件桥接 notify + Vue 前端通知增强，全链路）](DEV-TASK-188-通知系统接入-全链路设计与实现.md) | ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + DOCUMENTATION | **In Progress · Authorized（规划/设计/协议 + 经确认后的分阶段实现）** — Owner 2027-01-02「notify 开始接入。通知系统」并选定全链路范围；Phase 0 交付：设计候选 DRAFT `docs/设计/通知系统接入-设计候选-V0.1.md`、协议草案 `protocol/IVP-AI-PM-NOTIFICATION-001.md` Draft 0.1.0（目录已登记）、证据索引 `result/DEV-TASK-188/README.md`；未改实现仓库、未 push/PR/合并/部署 | 评审/确认 OD-1…OD-5 → WP-2 notification-service 内部投递端点 → WP-3 AI-PM outbox 桥接 → WP-4 AI-PM SSE 信号 → WP-5 Vue 通知中心增强 → 证据与运行态验证（alpha notification-service 当前 503，部署另行授权） |

