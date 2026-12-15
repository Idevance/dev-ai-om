# DEV-TASK-006 — AI-PM MCP Tool / REST API Parity Matrix

- Goal: DEV-GOAL-001
- Task: DEV-TASK-006
- Observation date: 2026-12-08
- AI-PM baseline: `master@c966f7ca421691e0676ccd965f38b81b46a35fa5`
- SMARK-MCP main baseline: `main@4343c87d5008f749d8bb6e38d16f67862f226a40`
- SMARK-MCP PR #10: `b240a2347d8f05c1b0de1b208fab41d529ab8828` (Open / Draft; shell only)
- Status: **Source/API parity inventory — partial; pending security/Owner review**
- Method: current AI-PM `server.rs`, `tools.rs`, `auth.rs`, caller authorization and REST route assembly were inspected. No tests were executed and no live gateway/runtime was exercised.

## 1. Executive result

AI-PM currently registers **26 MCP tools** in `crates/pm-mcp/src/server.rs`. The server metadata name `ai-pm-mcp` is not a tool and is excluded from that count.

The MCP tool functions are not portable gateway adapters: they receive the shared AI-PM PgPool, perform membership/executor/lease checks, and invoke application services or SQL directly. SMARK-MCP must consume supported upstream APIs; it must not copy the tool implementation or access AI-PM databases.

The current REST surface provides partial or direct counterparts for a subset of tools (design submission, task read/list, knowledge proposals, discovery, run read models and command listing). It does **not** expose the full Run execution lifecycle, command claim/ACK, checkpoint, recovery lease, consumption receipt or delivery-result write path as REST APIs. Some tools have no exact REST equivalent, and some have only a partial read equivalent.

## 2. Tool-by-tool REST/API parity

REST paths below are from the current route assembly at the same AI-PM SHA. “Partial” means the endpoint exists but does not preserve the MCP operation's full behavior or contract. “None found” means no equivalent endpoint was found in the current route table; it does not rule out a future approved API design.

| # | MCP tool | Operation / service behavior | Current REST/API counterpart | Parity / migration disposition |
|---:|---|---|---|---|
| 1 | `pm_submit_technical_design` | Submits idempotent `technical_design_submitted` inbound event after task/project and DevAgent checks | `POST /api/v1/events` uses the same ingestion service | **Partial/shared service**: generic event API exists, but MCP supplies fixed source/event type and additional task-context checks; verify caller/actor and payload parity before adapter. |
| 2 | `pm_get_submission_status` | Reads inbound event, its analysis runs and ordered proposals via direct SQL | No matching event-status REST route found | **None**: add an approved read API or do not migrate this tool. |
| 3 | `pm_get_task_context` | Reads task + latest linked requirement revision + milestone | `GET /v1/pm/tasks/{task_id}` | **Partial**: task detail read model overlaps; compare exact snapshot fields and project scoping before reuse. |
| 4 | `pm_list_tasks` | Lists only ready tasks, ordered by priority/time, with latest queued Run ID | `GET /v1/pm/tasks?project_id=...` | **Partial**: REST list is a general paginated task list, not the ready/queued-run discovery contract. |
| 5 | `pm_submit_document` | Direct Git-backed document creation/commit through `knowledge::create_document` | No direct-create REST endpoint; existing `POST /v1/pm/documents/proposals` is propose-first | **Do not migrate as-is**: direct write bypasses the intended proposal/quality-gate boundary. |
| 6 | `pm_propose_document` | Submits Markdown through quality gates; clean proposal may commit, red-line waits for human | `POST /v1/pm/documents/proposals` | **Close counterpart**: reuse the upstream proposal API and preserve quality gates/base-revision checks. |
| 7 | `pm_confirm_document_proposal` | Human confirmation of a red-line proposal | `POST /v1/pm/documents/proposals/{proposal_id}/confirm` | **Human-only; exclude from gateway**. A REST route exists but is not an Agent capability. |
| 8 | `pm_veto_document_revision` | Human veto/rollback of a published revision | `POST /v1/pm/documents/revisions/{revision_id}/veto` | **Human-only; exclude from gateway**. |
| 9 | `pm_discovery_get` | Reads session findings/questions/proposals; MCP may resolve live session when ID omitted | `GET /v1/pm/projects/{project_id}/discovery/sessions/{session_id}` and list route | **Partial**: detail/list exists; live-session resolution behavior must be matched. |
| 10 | `pm_discovery_get_context` | Aggregates session, knowledge documents, linked repositories and open questions | Discovery session GET plus separate document/repository read APIs | **No single aggregate API**: composite context contract and consistency/version semantics are not defined as one upstream response. |
| 11 | `pm_discovery_submit_findings` | Adds Agent-relayed findings to a discovery session | `POST /v1/pm/projects/{project_id}/discovery/sessions/{session_id}/findings` | **Close route counterpart**: compare actor attribution, evidence payload and creator semantics. |
| 12 | `pm_submit_evidence` | Attaches evidence to an existing discovery finding | No matching evidence-attach route found; finding verification route is a different operation | **None**: do not confuse human verification with evidence submission. |
| 13 | `pm_discovery_submit_answers` | Adds clarification questions and relays answers | `POST .../questions` and `POST .../questions/{question_id}/answers` | **Close route counterparts**: ensure the same human/Agent attribution and idempotency semantics. |
| 14 | `pm_discovery_submit_proposal` | Runs knowledge proposal flow and mirrors outcome to `discovery_proposal` | `POST /v1/pm/documents/proposals` | **Partial**: knowledge proposal API exists; the discovery-proposal mirror/link lifecycle has no equivalent route in the current discovery router. |
| 15 | `pm_discovery_complete` | Closes a discovery collection round as COMPLETED or REVIEW_REQUIRED | `POST /v1/pm/projects/{project_id}/discovery/sessions/{session_id}/status` | **Close route counterpart**: preserve that this closes collection only, not human approval/publication. |
| 16 | `pm_report_interaction` | Agent reports `interaction.required`; persists intervention, changes task/run shield and issues terminate command transactionally | `POST /v1/pm/interactions/{interaction_id}/responses` is a human reply endpoint | **No equivalent**: human response is not Agent intervention creation. |
| 17 | `pm_poll_commands` | Claims command delivery for a worker/run with bounded delivery lease | `GET /v1/pm/task-runs/{run_id}/commands` lists commands | **Partial read only**: GET does not claim/deliver commands or establish worker delivery lease. |
| 18 | `pm_ack_command` | Acknowledges/fails a claimed command with required execution receipt | No REST ACK route found | **None**: command ACK belongs to the approved Runner/SEM transport contract. |
| 19 | `pm_report_checkpoint` | Registers checkpoint metadata, idempotent by run/content hash | No REST route found | **None**: define an upstream API only if the checkpoint capability remains in the supported contract. |
| 20 | `pm_discover_runs` | Lists Runs owned by the current Client Registry credential and awaiting recovery | `GET /v1/pm/task-runs` and run read models exist | **Partial**: generic Run listing is not the same owner-bound recovery query; cpk identity scope must be preserved. |
| 21 | `pm_reacquire_lease` | Same-owner lease reacquisition, generation increment, re-sign and command reroute | No REST lease-reacquisition route found | **None**: high-authority Run lifecycle operation; requires explicit API and concurrency contract. |
| 22 | `pm_report_consumption` | Submits evidence-backed receipt that a delivered human reply was injected/consumed | No REST consumption-receipt route found | **None**: do not infer this from human response submission or command ACK. |
| 23 | `pm_claim_task` | Atomically claims a queued Run, issues one-time lease token and locks repository baselines | No REST claim route found | **G-1**: Run claim remains MCP/application-service only. |
| 24 | `pm_get_run_context` | Lease-token-gated full execution contract: constraints, acceptance, repo baselines, knowledge refs and policy snapshot | `GET /v1/pm/task-runs/{run_id}` | **Partial read model only**: REST detail does not establish the lease-token-gated execution contract. |
| 25 | `pm_report_progress` | Reports progress and renews Run lease; first started stage may transition task to running | No REST progress/lease-renewal route found | **G-1**: lease renewal remains MCP/application-service only in current code. |
| 26 | `pm_submit_result` | Validates workspace HEAD and ancestry against locked baselines, records delivery manifest and advances Task to submitted | `GET /v1/pm/tasks/{task_id}/delivery` and project delivery routes are read-only | **G-1**: no REST delivery-result submission route found; result write/verification remains MCP/application-service only. |

### Route evidence

- [REST route assembly](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/routes.rs#L290-L465)
- [Task list/detail routes](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_lists.rs#L28-L60) and [task detail/readiness routes](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_tasks.rs#L18-L34)
- [Design routes](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_designs.rs#L783-L878)
- [Discovery routes](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_discovery.rs#L26-L60)
- [Run read-model routes](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_runs.rs#L35-L49)
- [Execution and command read-model routes](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_execution.rs#L21-L48)
- [Delivery read routes](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_delivery.rs#L24-L32)
- [Human interaction response route](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_interactions.rs#L18-L25)
- [Knowledge proposal / human confirmation / veto routes](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/routes.rs#L415-L445)
- [MCP tool implementation](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-mcp/src/tools.rs)
- [MCP registration and tool descriptions](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-mcp/src/server.rs)
- [Per-tool permission map](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/auth.rs#L561-L585)

## 3. Permission mapping and mutating-tool review

For Client Registry `cpk_` credentials, the MCP gate requires base `PM_MCP_READ` for every tool and applies these 12 additional mappings:

| Additional permission | Explicitly mapped tools |
|---|---|
| `PM_MCP_DOCUMENT_WRITE` | `pm_submit_technical_design`, `pm_submit_document`, `pm_propose_document`, `pm_confirm_document_proposal`, `pm_veto_document_revision` |
| `PM_MCP_AGENT_REPORT` | `pm_report_interaction`, `pm_report_consumption`, `pm_report_checkpoint` |
| `PM_MCP_COMMAND` | `pm_poll_commands`, `pm_ack_command`, `pm_discover_runs`, `pm_reacquire_lease` |

The remaining 14 tools require only base `PM_MCP_READ` at this middleware layer. Several of those tools mutate state or advance lifecycle, while relying on additional tool/application checks such as project membership, executor resolution, lease-token validation, or discovery-session validation:

- Discovery writes: `pm_discovery_submit_findings`, `pm_submit_evidence`, `pm_discovery_submit_answers`, `pm_discovery_submit_proposal`, `pm_discovery_complete`.
- Run lifecycle writes: `pm_claim_task`, `pm_report_progress`, `pm_submit_result`.

This is recorded as a **permission-policy coverage question**, not automatically a vulnerability: the application layer adds other authorization and lease checks. The policy owner should explicitly ratify whether the current base-read + operation-specific guard model is intended, or whether these operations need additional `PM_MCP_AGENT_REPORT`, `PM_MCP_COMMAND` or `PM_MCP_DOCUMENT_WRITE` gates. Do not silently change the permission map in this discovery task.

For LMMS human JWTs, the PM_MCP permission-code gate is intentionally not applied; authorization relies on JWT signature, tenant/principal resolution, active-principal gate and tool-level membership/executor/service guards. The cpk_ mapping therefore cannot be treated as a complete authorization proof for the human channel.

**Human-only red lines:**
- `pm_confirm_document_proposal` and `pm_veto_document_revision` are registered as MCP tools even though formal confirmation/veto must remain trusted-human-only. The trusted REST/UI route exists, but these MCP tools must not be exposed by SMARK-MCP. Retain this as an embedded-MCP exposure defect until safely retired/hidden under a separately approved change.
- `pm_submit_document` performs direct Git-backed document creation; the gateway must not migrate it as-is. Use propose-first semantics.

## 4. Runner command transport — target contract vs current implementation

There is a deliberate code/target-contract transition to preserve:

- Current AI-PM MCP tools implement `pm_poll_commands` and `pm_ack_command` through the Platform database/application service.
- [Current code-contract mapping](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/architecture/server-execution-management/code-contract-mapping.md) records that current Runner command polling/ACK still uses Platform MCP.
- The SEM protocol contract states the target boundary: command delivery and ACK should travel over authenticated Runner↔SEM WSS; Runner should not poll Platform MCP for commands/ACK. The target contract is not proof that the code has migrated.
- Therefore, command tool API parity is not solved by adding REST endpoints for the old MCP methods. It must follow the ratified SEM WSS transport and keep Platform as the business-state authority, SEM as transport ledger and Runner as process observer.

Evidence:
- [SEM protocol contracts](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/architecture/server-execution-management/protocol-contracts.md)
- [Current code-contract mapping](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/architecture/server-execution-management/code-contract-mapping.md)

## 5. Migration and acceptance gates

1. Do not copy `pm-mcp` tool function code into SMARK-MCP; expose/consume approved AI-PM API contracts only.
2. G-1 is still open for Run claim, lease-gated context, lease renewal and result submission REST/service contracts. Some Run read models already exist; do not label the whole Run domain “no REST”.
3. G-2 is still open: cpk_ credential resolution is embedded in AI-PM `/mcp`; no standalone gateway identity introspection/pass-through contract was identified.
4. Human-only confirmation/veto and direct Git document creation are hard exclusion rules for the SMARK-MCP catalog.
5. Explicitly review the eight mutating tools that currently have no additional per-tool permission mapping on the cpk_ channel; do not alter permissions without Owner approval.
6. Complete audit identity propagation, tenant/project scope intersection, Run-bound grant, revocation, replay/unknown-outcome handling and delivery/result return.
7. Keep AI-PM `/mcp` in coexistence service until SMARK-MCP protocol/auth/upstream adapters and real acceptance are separately approved. No flag-day migration.

This is a source/API discovery report only. It does not authorize MCP implementation, permission changes, credential issuance, PR merges in implementation repositories, deployment or migration.


## 2026-12-09 live baseline refresh

- AI-PM `master` current observed HEAD: `1e85c77d75cf145838f1068f3c1850fe07261f3d`.
- Compared with the prior report's `c966f7ca421691e0676ccd965f38b81b46a35fa5`, the key route/permission/tool surfaces were byte-identical by blob SHA: `apps/pm-api/src/routes.rs`, `apps/pm-api/src/auth.rs`, `crates/pm-mcp/src/tools.rs`, `crates/pm-mcp/src/server.rs`, `apps/pm-api/src/pm_runs.rs`, and `apps/pm-api/src/pm_delivery.rs`. Thus the prior tool/API parity and permission findings remain source-applicable to these files at the refreshed mainline baseline.
- AI-PM mainline did receive SDK consolidation and dependency/packaging changes between the old and current anchors; this does not imply that the MCP route/tool parity findings were reimplemented.
- The standalone `Idevance/mcp` repository `main` current observed HEAD is `4343c87d5008f749d8bb6e38d16f67862f226a40`.
- MCP PR #10 remains **Open / Draft / unmerged** at `b240a2347d8f05c1b0de1b208fab41d529ab8828`; its declared scope is the Phase 2 Gateway Shell (workspace + health/readiness), not business tool catalog or upstream AI-PM adapters.
- The Phase 2 architecture freeze's 2026-12-07 errata records OPEN-1/OPEN-10 and the independent threat-model design review as satisfied, but explicit Owner authorization and implementation gates F-2/F-3 plus acceptance gates F-4/F-5/F-6 remain distinct.
- No MCP source, permissions, credentials, PR state or deployment was changed by this refresh.

## 2026-12-15 cross-reference: Harness delegated authorization audit

- Follow-up audit: [AI-PM Harness Delegated Authorization Audit](../../capabilities/audits/AI-PM-HARNESS-DELEGATED-AUTHORIZATION-AUDIT-2026-12-15.md) — verifies this parity matrix at `master@b27d2cda` (code blobs unchanged from `44bd2be6`), confirms the human-only confirm/veto exposure recorded in §3 is now enforced at the tool layer by the DEV-TASK-038-SECURITY-05 channel gate (`ensure_human_decision_channel`, Default Deny for machine credentials), and assesses the Bootstrap Reference / Delegated Execution Grant gaps (RH-01/RH-05). Index: [capability audits README](../../capabilities/audits/README.md).