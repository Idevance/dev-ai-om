# IVP-MCP-AGENT-001 — External Agent ↔ Idevance MCP Protocol

- Status: Proposed V1.0 architecture / not an implementation authorization
- Provider: MCP Gateway (Idevance/mcp)
- Upstream authority: AI-PM and its cognition services
- Consumers: external Agent clients (OpenCode, Codex, Claude Code and compatible MCP clients)
- Transport target: MCP Streamable HTTP
- Capability catalog: https://github.com/Idevance/mcp/blob/main/result/api/smark-mcp-agent-capability-catalog-v1.md
- Architecture: https://github.com/Idevance/mcp/blob/main/result/架构/smark-mcp-v1-architecture-baseline.md
- Upstream contracts: https://github.com/Idevance/mcp/blob/main/result/架构/smark-mcp-upstream-contracts-v1.md
- Related audits: [AI-PM Harness Delegated Authorization Audit](../result/能力/审计/AI-PM-执行框架-委派-授权-审计-2026-12-15.md) (AI-PM-side capability verification for the RH-01/RH-05 delegated-grant working baseline; this reference does not change this protocol's Proposed status)

## 1. Purpose and boundary

MCP is the agent-facing gateway for authorized Idevance business context and submission of agent work. It is not an Agent runtime, Runner, scheduler or business authority.

| Concern | Owner |
|---|---|
| Project, Task, Run, workflow, approvals, delivery acceptance | AI-PM |
| KB, PC, ProjC content, provenance, publication and governance | Owning cognition domain/service |
| SEM execution infrastructure and Runner coordination | SEM |
| Local process start/stop and process evidence | Windows/Linux Runner |
| MCP transport, tool/resource/prompt exposure, connection context, validation and gateway observability | MCP Gateway |

MCP calls supported service/API boundaries. It must not access upstream databases directly or duplicate upstream business rules.

## 2. Identity and authorization

V1 upstream contract chooses credential pass-through: gateway forwards the authenticated caller's own bearer credential to AI-PM; AI-PM performs its existing token verification, activation, membership and executor resolution. Gateway must not mint a second identity authority or replace the user identity with a broad service principal.

Caller-supplied Project/Task IDs are selectors, not proof of access. If identity, scope or upstream authorization cannot be established, fail closed. Business mutations are audited by AI-PM; gateway logs record capability invocation and correlation metadata without sensitive payloads.

Exact token formats, audience, headers and upstream auth behavior follow the linked upstream contract and AI-PM implementation. The architecture remains a proposal until bilateral API and identity gaps close.

**Dated note (2026-12-19, [DEV-决策-014](../docs/开发/决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-3/D14-6)**: upstream ai-pm now defines a **team-owned credential kind** (`owner_kind='team'` on `devenv.device`, migration 0075 in PR ai-pm#79; implementation of DEV-TASK-084 increment 2, designed in 《团队级 Harness 凭据设计 V1》 §4.1–§4.5) alongside the personal `cpk_` kind. When this gateway is ever implemented, credential pass-through MUST honor both kinds and their distinct authorization semantics (team credentials are explicit grants scoped to the owning team's projects, `/mcp` tool layer only; they cannot perform formal human decisions). The embedded `/mcp` route-level contract is recorded separately in [IVP-AI-PM-MCP-001](IVP-AI-PM-MCP-001.md) (Draft V0.1); this record stays Proposed and the gateway remains paused/out of 1.0 alpha.

## 3. Proposed V1 capabilities

### Task retrieval selector — owner-aligned design clarification (2026-12-15)

- The first Harness bootstrap supplies `task_id` only (owner-facing name `taskId`); it does not supply `project_id` and never supplies Task/Prompt body.
- The proposed `smark_get_task` tool accepts `{task_id: uuid}` and calls AI-PM `GET /v1/pm/tasks/{task_id}`.
- AI-PM's existing handler resolves the Task's project server-side (`require_task_project`) and enforces the authenticated caller's tenant and project visibility before returning TaskDetail. A Task ID is a selector, not authorization.
- The narrower legacy `pm_get_task_context` MCP helper is not the upstream for this new tool: it requires `project_id + task_ref` and returns a limited summary. Do not let that legacy helper constrain the new Gateway contract.
- This is a proposed design clarification, not an implementation claim. The Idevance/mcp repository remains design-only; the capability catalog and this protocol remain Proposed pending review and implementation.


| Capability | Tool | Access | Upstream |
|---|---|---|---|
| Project discovery | smark_list_projects | Read | AI-PM project list |
| Task discovery | smark_list_tasks | Read | AI-PM tasks + queued runs |
| Task detail | smark_get_task | Read | AI-PM task detail |
| Claim task | smark_claim_task | Write | AI-PM run-claim API; gap G-1 |
| Run context | smark_get_run_context | Read | AI-PM run-context API; gap G-1 |
| Progress | smark_report_progress | Write | AI-PM progress API; gap G-1 |
| Submit result | smark_submit_result | Write | AI-PM delivery API; gap G-1 |
| Submission status | smark_get_submission_status | Read | AI-PM status API; partial/open |
| Task context | smark_get_task_context | Read | Gateway composition |
| Project context | smark_get_project_context | Read | Gateway composition |
| Knowledge search | smark_search_knowledge | Read | AI-PM POST /v1/retrieval/query |
| Document read | smark_read_document | Read | AI-PM document read |
| Knowledge proposal | smark_propose_knowledge_change | Write | AI-PM proposal API |
| Discovery collection | smark_discovery_* family | Read/write | AI-PM human-directed discovery APIs |

Exact input/output JSON schema for every tool is in the capability catalog. This list does not declare all tools implemented or all upstream APIs available.

## 4. Resources and prompts

Proposed resources: smark://capabilities and smark://projects. Proposed optional prompt: work-on-task. Exact URI templates, resource schemas, prompt arguments and client behavior must be frozen in capability catalog before release.

## 5. Error model

- not_found: target absent or caller lacks visibility.
- invalid_request: schema/validation failure.
- conflict: state conflict; re-read before retry.
- forbidden: identity, lease or scope rejected.
- lease_expired: re-claim required if permitted.
- rate_limited, payload_too_large, upstream_unavailable: gateway outcomes.
- Business outcome=rejected: upstream rejected submission on merits; fix content rather than retry unchanged.

AI-PM error codes are preserved where specified. Tool success does not mean business acceptance.

## 6. Cross-cutting behavior

- Bounded pagination: 1–100, default 20 where applicable.
- Writes use caller-chosen operation/idempotency keys where specified.
- Upstream client budget in design: connect 10s, total 30s; retrieval 8s; delivery ≤15s. These are proposed budgets, not verified runtime guarantees.
- Correlation ID propagates; business audit remains AI-PM-owned.
- No direct SQL/database coupling and no partial business result on upstream timeout.
- V1 targets interactive desktop agents; per-install credentials and unattended production auth remain open gaps.

## 7. Non-goals

No Agent reasoning/runtime, Task planning/scheduling, Runner process control, approval/acceptance authority, second identity provider, direct DB access or vendor-specific business model.

## 8. Implementation status and gaps

MCP repository README describes a bootstrapped repository carrying a V1 architecture proposal, not a complete implementation. Upstream gaps include missing Task execution lifecycle APIs, identity participation, assembled context, KB authority status field, dedicated PC/ProjC read APIs, per-agent credentials and rate-limit coordination. Proposed tool entries are not live tools.

## 9. Conformance

Before Active status, test MCP initialize/capability discovery, Streamable HTTP session behavior, client interoperability, credential pass-through, project/task scope denial, tool schemas, structuredContent, idempotent writes, upstream timeout/error mapping, correlation and absence of payload/secret leakage.
