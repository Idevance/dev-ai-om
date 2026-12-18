# DEV-TASK-006 — MCP 接入、安全与结果交付调查

- Goal: DEV-GOAL-001
- Type: DISCOVERY
- Status: **In Progress**
- Authorization: **Authorized** — read-only MCP/AI-PM security, API parity and delivery-chain discovery; no tool implementation, permission changes, credential issuance, merge or deployment
- Last Updated: `2026-12-09`
- Execution Links: [MCP security/current-state audit](../../capabilities/audits/MCP-SECURITY-AND-SMARK-MCP-STATUS-2026-12-07.md); [Tool/REST API parity matrix](../reports/DEV-TASK-006-mcp-tool-api-parity-2026-12-08.md)
- Priority: P0 (security/integration planning prerequisite)
- Created: 2026-12-07
- Execution mode: AI-led, read-only
- Agent Role: AI Project Manager / AI Planner
- Evidence report: [MCP Security and SMARK-MCP Migration — Current-State Audit](../../capabilities/audits/MCP-SECURITY-AND-SMARK-MCP-STATUS-2026-12-07.md) + [2026-12-08 ecosystem evidence refresh](../reports/ecosystem-evidence-inventory-2026-12-08.md) + [2026-12-08 Tool / REST API Parity Matrix](../reports/DEV-TASK-006-mcp-tool-api-parity-2026-12-08.md)

## Objective

核实 smark-mcp 的正式设计、实现状态和依赖的 AI-PM 上游接口，复审工具授权、身份传播、人类审批隔离、Run-bound grant、审计归因和结果交付边界。

## Scope

1. 核对 smark-mcp 默认分支、PR、Roadmap、API contract、security review 和 CI。
2. 核对 AI-PM G-1/G-2/G-4 等上游 REST/API 依赖及当前实现状态。
3. 核对 Harness/Agent principal、token exchange、tool permission、scope intersection、Run-bound grant 和 revocation。
4. 核对人类审批/确认不得由 Agent 自行批准的强制边界。
5. 核对跨项目隔离、审计主体归因、凭据泄漏和 replay/unknown-outcome。
6. 核对旧 AI-PM /mcp 与新 smark-mcp 的共存迁移，不允许 flag-day 切换。
7. 核对 Agent 执行结果、Evidence、Artifact 和 AI-PM Delivery/Review/Acceptance 的回传路径。

## Non-goals

不实现 MCP server/tool、不改变权限、不创建凭据、不合并/关闭 PR、不部署或启用新入口。

## Deliverables

- MCP master/Draft PR 状态与上游依赖矩阵。
- Tool permission / identity / approval / audit 威胁边界清单。
- AI-PM ↔ MCP ↔ Harness 数据与授权流。
- 共存迁移与结果交付验收条件。
- 后续 bounded Task 候选，不自动授权。

## Acceptance criteria

- 设计提案与默认分支实现严格区分。
- 每项安全结论有源码、测试或审查证据。
- 人类确认、权限交集、Run-bound 授权和审计归因分别核对。
- 不把安全设计文档当作已实现能力。
- 只读执行，无仓库变更。

## Authorization

仅授权跨仓只读调查、分析和文档化；不授权实现、权限提升、凭据签发、合并或部署。

## Initial evidence

- smark-mcp README says no implementation code exists yet and the repository contains a V1.0 architecture design set.
- Roadmap states that phases are proposals and are not authorized to start merely because the documents exist.
- Phase 3 depends on AI-PM G-1 REST faces and G-2 auth pass-through; Phase 4 depends on G-4 authority-status API.
- Roadmap preserves AI-PM /mcp for desktop agents and Runner during coexistence; no flag-day migration is planned.
- Current security review and Open Draft PRs require fresh source-level verification; prior review outcomes do not certify current implementation.

## Dependencies

- DEV-TASK-002 — SEM infrastructure boundary and identity separation.
- DEV-TASK-003 — Runner execution and bootstrap boundary.
- DEV-TASK-004 — Artifact result and delivery chain.


## Source evidence

- MCP V1 architecture, API contracts and roadmap: [luqizheng/smark-mcp](https://github.com/luqizheng/smark-mcp).
- AI-PM authentication and principal verification: [apps/pm-api/src/auth.rs](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/apps/pm-api/src/auth.rs), [apps/pm-api/src/routes.rs](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/apps/pm-api/src/routes.rs).
- AI-PM MCP route integration is visible in the [routes module](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/apps/pm-api/src/routes.rs); current tool-by-tool authorization and human-only approval isolation still require the planned dedicated audit.
- Repository design documents and PR proposals must not be treated as implementation or security certification.


## 2026-12-08 evidence reconciliation

- Reconciled this Task with the existing 2026-12-07 MCP security/migration audit; the audit already covers AI-PM embedded MCP auth, human JWT vs cpk_ channel, tool-level authorization, human approval boundaries, E2E limitations, SMARK-MCP architecture and Phase 2 shell.
- Rechecked SMARK-MCP main README and V1 source inventory: AI-PM `pm-mcp` is a database/application-coupled implementation with 26 tools, not a portable gateway crate. Ten Run/Runner ACP tools lacked upstream REST/service faces at the inventory's pinned AI-PM source SHA.
- Rechecked SMARK-MCP PR #10: it remains a Draft health/readiness shell; no MCP route, auth edge, upstream AI-PM adapter or business tool surface is present on main.
- Rechecked the current AI-PM 26-tool inventory against the REST route assembly; see the new per-tool parity report linked above.
- Preserved the coexistence rule: AI-PM `/mcp` continues to serve desktop Agents and Runner until a later migration review. No flag-day switch is authorized.
- Refreshed the ecosystem report with the historical extraction boundary and the need to refresh the 2026-12-05 tool inventory pin against current AI-PM before Phase 3 migration decisions.

Task remains Active. Upstream API gaps, source-inventory refresh, tool-by-tool authorization evidence and actual result delivery/Acceptance validation remain open. No MCP source, permission, credential, PR state or deployment was changed.


## 2026-12-08 per-tool API / permission parity refresh

The new [DEV-TASK-006 Tool / REST API Parity Matrix](../reports/DEV-TASK-006-mcp-tool-api-parity-2026-12-08.md) rechecks all 26 tools at AI-PM `master@c966f7ca421691e0676ccd965f38b81b46a35fa5` against the current REST route assembly. It supersedes the old inventory's aggregate “ten Run/Runner tools lack upstream faces” shorthand with per-tool full/partial/no-counterpart findings.

Key current findings:

- Run read models and command listing REST endpoints exist, but they are not equivalent to lease-gated Run claim/context/progress/result submission or command delivery claim/ACK.
- `pm_submit_technical_design` shares the generic `POST /api/v1/events` ingestion service; `pm_get_submission_status` has no matching REST status endpoint.
- Task detail/list APIs are partial counterparts; MCP ready-task filtering and queued Run selection are not the same list contract.
- Knowledge proposal REST exists; direct `pm_submit_document` is not propose-first and must not be migrated. Confirm/veto routes are trusted-human-only and must be excluded from the gateway catalog.
- Discovery session/finding/question/status REST routes cover several operations, but no evidence-attach endpoint or single aggregate context endpoint was found; proposal mirroring is only partially represented.
- The complete 26-tool matrix records exact API routes and partial/no-counterpart behavior.

### Permission coverage question

At the c966f7c source baseline, the cpk_ middleware requires base `PM_MCP_READ` for all tools and applies 12 explicit extra permission mappings. Eight additional tools mutate or advance state while having no extra per-tool permission mapping: five Discovery writes (`pm_discovery_submit_findings`, `pm_submit_evidence`, `pm_discovery_submit_answers`, `pm_discovery_submit_proposal`, `pm_discovery_complete`) and three Run lifecycle writes (`pm_claim_task`, `pm_report_progress`, `pm_submit_result`). They do have additional project membership, executor, lease or application-service checks. This is a policy-coverage question, not a proven vulnerability; Owner/security review must ratify whether base-read plus those operation guards is intended or whether additional permission codes are required. No permission mapping was changed.

Human JWT calls do not pass through the PM_MCP permission-code comparison; they rely on JWT signature, tenant/principal resolution, active-principal enforcement and tool-level membership/executor/service checks. The cpk_ permission matrix is therefore not a complete proof for the human channel.

### Runner command transport target vs current code

Current AI-PM MCP still implements `pm_poll_commands` and `pm_ack_command` over Platform database/application services. The SEM protocol contract defines the target as authenticated Runner↔SEM WSS command delivery/ACK, while the current code-contract mapping acknowledges that migration has not happened. Do not solve this by creating replacement REST polling endpoints; preserve Platform command business-state authority and move transport only through the separately approved SEM contract.

Task remains Active. No MCP server/tool implementation, permission change, credential issuance, PR lifecycle change, deployment or migration was performed by this source/API discovery.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **In Progress** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.


### 2026-12-09 live evidence refresh

- AI-PM `master`: `1e85c77d75cf145838f1068f3c1850fe07261f3d`; the six key REST/MCP route, permission and tool files checked against prior baseline `c966f7c` are byte-identical.
- Standalone `Idevance/mcp` `main`: `4343c87d5008f749d8bb6e38d16f67862f226a40`; PR #10 remains Open/Draft at `b240a2347d8f05c1b0de1b208fab41d529ab8828`, limited to Gateway Shell and health/readiness.
- Tool/API parity and permission findings remain source-applicable; Gateway business tools/upstream adapters and full result delivery remain absent.
- See the updated linked MCP parity report. Status remains **In Progress / Authorized**; no source, permission, credential or deployment change was made.