# IVP-MCP-AGENT-001 — External Agent ↔ Idevance MCP Protocol

- Status: Proposed V1.0 architecture / not an implementation authorization; Harness delegated-execution amendment proposed, provider-owner ratification pending
- Provider: MCP Gateway (Idevance/mcp)
- Upstream authority: AI-PM and its cognition services
- Consumers: external Agent clients (OpenCode, Codex, Claude Code and compatible MCP clients)
- Transport target: MCP Streamable HTTP
- Capability catalog: https://github.com/Idevance/mcp/blob/main/docs/api/smark-mcp-agent-capability-catalog-v1.md
- Architecture: https://github.com/Idevance/mcp/blob/main/docs/architecture/smark-mcp-v1-architecture-baseline.md
- Upstream contracts: https://github.com/Idevance/mcp/blob/main/docs/architecture/smark-mcp-upstream-contracts-v1.md
- Harness amendment proposal: [Opaque Bootstrap Reference + Delegated Execution Grant](IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL-2026-12-15.md)
- Related cross-repository payload audit: [HDA-03 SEM→Runner Bootstrap Payload Impact Audit](../docs/capabilities/audits/HDA-03-SEM-RUNNER-BOOTSTRAP-PAYLOAD-CROSS-REPOSITORY-IMPACT-AUDIT-2026-12-15.md)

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

The proposed V1 identity model distinguishes caller classes; one generic pass-through rule must not be applied to unattended Harness execution.

| Caller class | Proposed authentication | Authority |
|---|---|---|
| Human-attended interactive Agent | Forward the authenticated user's own bearer credential to AI-PM | AI-PM verifies the user and applies existing activation, membership and permissions |
| Unattended Harness Session | AI-PM-issued, short-lived per-execution Delegated Execution Grant, obtained through Runner-bound bootstrap-ticket redemption | AI-PM validates the exact Task/Run/attempt/execution, current authorization_generation, Runner binding, Harness executor and operation allow-list on every call |
| SEM Runner infrastructure client | SEM Runner session/key only on SEM endpoints | Never an AI-PM/MCP business credential |

MCP Gateway does not mint or widen authority. It forwards the authenticated caller credential/grant to AI-PM; AI-PM remains the sole business authorization authority. The Harness is a non-human executor and must not be represented by fabricating a human, reusing SEM Runner credentials, generic device CPK, a human API key or ACP-07 recovery authorization.

Caller-supplied Project/Task IDs and opaque bootstrap references are selectors, never proof of access. For the Harness flow, the opaque `bootstrap_reference` resolves to one AI-PM-owned Task/Run/attempt/execution tuple; the separate Delegated Execution Grant must independently authorize that exact tuple. Reference-only access, grant/reference mismatch, stale generation, wrong Runner binding or out-of-allow-list operations fail closed.

Business mutations are audited by AI-PM. Gateway logs record capability invocation and non-secret correlation metadata without raw references, bootstrap tickets, grant tokens or sensitive payloads. Exact token formats, audience, headers, redemption endpoint and upstream enforcement remain subject to provider-owner review. See the [Harness amendment proposal](IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL-2026-12-15.md).

## 3. Proposed V1 capabilities

### Task retrieval selector — Harness delegated-execution proposal (2026-12-15)

- Runner Bootstrap Prompt supplies an AI-PM-issued opaque `bootstrap_reference`, not a raw `task_id`. SEM transports the reference without resolving it or storing Task identity; Runner forwards it unchanged.
- The proposed Harness-facing `smark_get_task` accepts `{bootstrap_reference: string}`. AI-PM resolves it to the exact Task/Run/attempt/execution tuple only after validating the separate Delegated Execution Grant.
- The grant independently binds tenant/project/task/run/attempt/execution, authorization_generation, Runner key/binding, Harness executor and a narrow operation allow-list. The reference alone grants no access; grant/reference mismatch is rejected.
- The human-attended interactive Agent path may continue to use `smark_get_task({task_id})` with the user's own verified credential, if retained by the final capability catalog. These are separate caller classes and must not be conflated.
- The existing AI-PM `GET /v1/pm/tasks/{task_id}` handler's tenant/project visibility checks are useful baseline behavior but do not implement the new reference redemption and per-execution grant contract. A provider-owned AI-PM API/storage design is required.
- The narrower legacy `pm_get_task_context` MCP helper is not the upstream for this new Harness tool: it requires `project_id + task_ref` and returns a limited summary.
- This is a working design proposal, not an implementation claim or owner approval. The Idevance/mcp repository remains design-only; see [the amendment proposal](IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL-2026-12-15.md).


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
- Interactive human-attended clients and unattended Harness executions use separate caller classes. Per-install human client credentials and the proposed Harness delegated-grant implementation remain open gaps; no unattended production authentication is currently available.

## 7. Non-goals

No Agent reasoning/runtime, Task planning/scheduling, Runner process control, approval/acceptance authority, second identity provider, direct DB access or vendor-specific business model.

## 8. Implementation status and gaps

MCP repository README describes a bootstrapped repository carrying a V1 architecture proposal, not a complete implementation. Upstream gaps include missing Task execution lifecycle APIs, identity participation, assembled context, KB authority status field, dedicated PC/ProjC read APIs, per-agent credentials and rate-limit coordination. Proposed tool entries are not live tools.

## 9. Conformance

Before Active status, test MCP initialize/capability discovery, Streamable HTTP session behavior, client interoperability, human credential pass-through, Harness delegated-grant redemption, reference/grant tuple matching, current-generation and Runner-key enforcement on every call, project/task scope denial, tool schemas, structuredContent, idempotent writes, upstream timeout/error mapping, correlation and absence of reference/ticket/token/payload leakage.
