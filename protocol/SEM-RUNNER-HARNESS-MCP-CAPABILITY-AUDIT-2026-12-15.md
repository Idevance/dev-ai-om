# SEM ↔ Runner ↔ Harness ↔ MCP Capability and Authorization Audit

- Date: 2026-12-15
- Status: Read-only source audit complete; integration design remains blocked
- Scope: Verify whether current Idevance MCP and AI-PM MCP can support the owner-confirmed flow: Runner launches Harness with taskId; Harness retrieves Task/context through idevance-mcp and performs work through MCP.
- No code, schema, wire protocol, credential, deployment or runtime configuration was changed.

## 1. Executive conclusion

The target architecture is valid, but the required end-to-end capability is not yet available as one implemented path.

Three repository states must not be conflated:

1. Idevance/mcp `main` is the V1.0 architecture/security documentation baseline; it does not contain the gateway implementation.
2. Idevance/mcp has a separate implementation branch `feat/phase-2-gateway-shell` and open Draft PR #10. That branch DOES contain implementation code: a Rust workspace (`protocol`, `contracts`, `app`, `server`), rmcp 3.8.0 Streamable HTTP dependency, Axum health/readiness shell, bounded error envelope, and CI. It is an actual implementation bootstrap, not a result-only branch.
3. Idevance/ai-pm contains the existing legacy MCP server (`crates/pm-mcp`, mounted by pm-api at `/mcp`) with implemented Task/Run tools. This is the upstream/reference implementation, not the standalone gateway itself.

Important qualification: the standalone gateway branch is not yet a functioning MCP service. Its own README and pause record state that Streamable HTTP initialize/tools/list, authentication edge, Host validation, request-order/body-limit gates, capability registry, AI-PM adapters, and real OpenCode/Codex acceptance remain incomplete. Phase 2 was explicitly paused by the owner at the Gateway Bootstrap checkpoint. Do not describe the repository as having no implementation, and do not describe the gateway as production- or Harness-ready.

## 2. Repository and source baselines

| Repository | Branch / source pin | Evidence |
|---|---|---|
| Idevance/mcp | main (README blob 8e2fd30d5ec5e5fa45ff6a66aa6e77c0a2170a3f) | README, architecture baseline, capability catalog, upstream contracts, threat model |
| Idevance/ai-pm | master@b27d2cda2fd72e085a1566d9f07e651ef4ae3d88 | pm-mcp/tools.rs, server.rs, caller.rs, pm-application/read.rs, apps/pm-api/src/auth.rs |
| Idevance/dev-ai-om | current protocol registry main | IVP-MCP-AGENT-001.md and this audit |

## 3. Findings

### F-01 — Main is documentation-only; the implementation branch has a bootstrap shell, not a complete MCP gateway

The default `main` branch is the V1.0 architecture/security documentation baseline. However, `feat/phase-2-gateway-shell` contains real implementation files and must be included in every repository audit. Its README, `result/implementation/PHASE-2-PAUSE-AND-BASELINE.md`, and Draft PR #10 describe the branch as a minimal Rust Gateway Shell bootstrap.

Verified branch contents include:
- Cargo workspace crates `protocol`, `contracts`, `app`, and `server`;
- `rmcp = 3.8.0` with Streamable HTTP server feature enabled;
- Axum `/healthz` and `/readyz` endpoints;
- bounded Gateway-owned error code/envelope primitives;
- initial CI workflow;
- root `AGENTS.md` with explicit AI-PM / MCP / SEM / Runner boundaries.

Verified missing/incomplete items include:
- actual rmcp Streamable HTTP stateless JSON service and initialize/tools/list behavior;
- `smark://capabilities` resource and capability registry;
- authentication edge and P2 credential pass-through;
- F-2 Host/authority validation and hostile-input tests;
- F-3 authentication-before-JSON-parse enforcement;
- F-4 body-size enforcement;
- F-5/F-6 capability route and uniform error acceptance;
- AI-PM business adapters and real OpenCode/Codex acceptance.

The implementation branch is explicitly paused by the owner at the Gateway Bootstrap checkpoint. PR #10 remains open and Draft. No production credentials, deployment, or business-adapter implementation is authorized by that pause record.

Disposition: do not say the repository has no implementation. Correct status is `bootstrap implementation exists; MCP service/security/business integration incomplete and paused`. Proposed smark_* tools are not yet live gateway tools.

### F-02 — TaskId-only retrieval already exists as an AI-PM REST face; legacy MCP helper is narrower

At AI-PM master pin above:
- Legacy pm_get_task_context is registered in crates/pm-mcp/src/server.rs, but its TaskContextArgs requires project_id + task_ref. It returns only task_id, title, status, revision, latest linked requirement and milestone after ensure_member(project_id).
- Separately, AI-PM exposes GET /v1/pm/tasks/{task_id} in apps/pm-api/src/pm_tasks.rs. The handler calls require_task_project(task_id, caller), then reads the complete task detail by caller.tenant_id + task_id.
- require_task_project resolves the Task's project server-side and calls require_project_visible; missing, cross-tenant or non-visible Tasks return NotFound. The REST route therefore supports a taskId-only selector without trusting a client-supplied project_id.
- The REST response is a richer read model: Task body plus traces, dependencies, repositories, acceptance criteria, approvals, history and baseline (as defined by TaskDetail).

This is the strongest existing upstream basis for the user's desired taskId-only bootstrap. The standalone gateway capability catalog currently describes T3 input as project_id + task_ref and sources it from the legacy MCP helper, despite its upstream contracts inventory listing GET /v1/pm/tasks/{task_id} as an existing Task detail face. That is a design inconsistency to correct: prefer task_id-only at the agent-facing gateway and use the existing tenant/project-scoped REST handler for authorization. Do not make Runner infer or supply project_id.

### F-03 — Existing AI-PM MCP already has a lease-bound execution path

The current AI-PM pm-mcp also registers and implements:
- pm_claim_task(project_id, task_id, client_name, client_version?): explicit Model A claim; resolves project membership and the project's dev_agent executor, then returns run_id, task_id, one-time lease_token, lease_generation, expiry and routing metadata.
- pm_get_run_context(project_id, run_id, lease_token, lease_generation): returns the Run execution contract after lease validation.
- pm_report_progress(...lease...): renews the lease and reports stage/progress.
- pm_submit_result(...lease...): submits the delivery against the Run contract and lease.

Thus the legacy AI-PM MCP has more execution functionality than the standalone gateway currently implements. However, the new gateway capability catalog treats the equivalent REST execution lifecycle as G-1, a blocking upstream gap for T4–T8, and says legacy MCP tools remain until parity review. This is an explicit migration/parity dependency, not permission for the gateway to invent an alternate execution path.

Disposition: decide whether the first OpenCode integration uses the existing AI-PM /mcp face temporarily, or waits for standalone gateway G-1 REST parity. Any bridge must be documented and reviewed; do not silently proxy or rename tools.

### F-04 — The current Task lookup is not execution authorization

AI-PM's existing ensure_member checks the authenticated caller's project visibility. Its authorize(..., ExecutorKind::DevAgent) path additionally resolves the project's registered dev_agent executor for claim/progress/result operations.

The gateway's proposed T3 smark_get_task is a project-scoped summary read; T9 smark_get_task_context is a composed execution brief and is separately marked G-3. The capability catalog describes T9 as a composition of task, run contract, project/product context and retrieval; it is not the existing pm_get_task_context response.

A taskId is only a selector. It does not prove project membership, Run ownership, lease possession or permission to submit a result.

Disposition: keep Task read authorization, Run claim, Run lease, and result submission as separate gates. The Runner's SEM identity must not become the Harness's AI-PM identity.

### F-05 — Harness identity and credential delivery remain unresolved

The standalone gateway's proposed V1 identity model is credential pass-through (P2): the gateway forwards the external caller's own LMMS human bearer credential to AI-PM. It must not mint a second identity or replace the user with a broad service principal. The threat model says protected MCP requests authenticate on every request.

AI-PM's existing /mcp authentication supports:
- LMMS human bearer credentials, with activation and project membership authorization;
- cpk_ client credentials only on /mcp, with PM_MCP_READ and additional per-tool permissions where configured.

The standalone gateway's own G-6 (per-agent-install credentials) is open and V1 is described as interactive desktop agents using human credentials. No verified contract currently explains how a Runner-launched OpenCode process receives a user-authorized credential without Runner becoming a credential relay or exposing a reusable human secret.

Disposition: do not place user bearer tokens, CPK credentials, service keys or refresh tokens in Runner argv, environment, Task bootstrap, Task body, or ordinary files. Define the Harness-side credential acquisition/storage/refresh/revocation path and caller identity binding before remote execution is enabled.

**Disposition update（2026-12-19，[DEV-决策-014](../docs/开发/决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-3/D14-5）**：阶段 A 的凭据路径已定——团队级 Harness 凭据挂在团队名下、由 Team Owner 经 REST 签发（设计见[团队级 Harness 凭据设计 V1](../docs/设计/团队级-Harness-凭据-设计-V1-2026-12-19.md)；**实现未授权**，DEV-TASK-084 增量 2）；凭据由人在开发机把一次性明文写入 Harness 的 MCP 配置，仍不得经 Runner argv/environment/任务正文/普通文件中转。内嵌 `/mcp` 的路由级协议记录按 OD-10 另立（IVP-AI-PM-MCP-001，起草中）；独立网关的身份模型（IVP-MCP-AGENT-001 G-6）保持开放且不在 1.0 alpha。

### F-06 — New gateway execution and context APIs are still upstream gaps

The standalone gateway upstream contract registers:
- G-1: AI-PM Run-execution lifecycle REST face (claim / execution contract / progress / delivery), blocking T4–T8.
- G-2: service-level identity participation on new APIs.
- G-3: assembled project/task context API; gateway-owned composition proposed for T9/T10.
- G-6: per-agent-install credentials, deferred/open.

The gateway capability catalog marks T3 as a summary read and T9 as a richer composed execution brief. Neither design status nor a similarly named legacy tool proves the standalone implementation exists.

Disposition: keep G-1/G-2/G-3/G-6 explicitly open and resolve them through provider-owned contracts and implementation, not Runner workarounds.

## 4. Verified current capability matrix

| Capability | AI-PM legacy /mcp | Standalone Idevance/mcp |
|---|---|---|
| Read Task by project_id + task_ref | Implemented: pm_get_task_context (summary only) | Proposed T3 currently specifies project_id + task_ref |
| Read Task by taskId alone | Implemented REST: GET /v1/pm/tasks/{task_id}, with server-side tenant/project visibility guard | Gateway contract should be corrected to task_id only and call the existing REST face |
| List Tasks | Implemented in current source | Proposed |
| Claim a specified Task | Implemented: pm_claim_task | Proposed; blocked by G-1 REST face |
| Read lease-bound Run contract | Implemented: pm_get_run_context | Proposed; blocked by G-1 |
| Progress / lease renewal | Implemented: pm_report_progress | Proposed; blocked by G-1 |
| Submit result | Implemented: pm_submit_result | Proposed; blocked by G-1 |
| Composed project/task context | Not equivalent to proposed T9 | Proposed; blocked by G-3 |
| Gateway implementation | Legacy server lives in ai-pm | No implementation code per README |
| Harness per-install credential | Existing human / CPK paths; not standalone gateway model | G-6 open |

## 5. Architecture implications

The owner-confirmed boundary remains unchanged:

1. SEM dispatches infrastructure work to Runner.
2. Runner performs local admission and launches Harness with taskId and minimum non-secret bootstrap metadata only.
3. Harness itself connects to the approved MCP endpoint, authenticates as its authorized caller, and retrieves Task/context through MCP.
4. Harness performs work and reports through MCP.
5. Runner supervises only the local process and reports infrastructure/process facts.

However, the bootstrap contract must define whether it includes project_id in addition to taskId. The current legacy pm_get_task_context and proposed gateway T3 require project scope. Supplying project_id as non-secret selector metadata does not grant authorization; MCP must verify membership independently.

The initial bootstrap instruction may tell the Harness to use the configured Idevance MCP server and fetch the Task by the supplied taskId. It must not contain the Task body, credentials, or a copied execution contract.

## 6. Required next decisions and work packages

### WP-MCP-1 — Select the first provider path

Owner decision required:
- A. Temporarily use the existing AI-PM /mcp face with its current tool names and lease semantics, while keeping the standalone gateway as the migration target; or
- B. Wait for standalone Idevance/mcp implementation and AI-PM G-1/G-2/G-3 prerequisites before connecting OpenCode.

Do not build an unapproved compatibility proxy between the two.

### WP-MCP-2 — Freeze task bootstrap selector

Specify the minimum bootstrap fields:
- required: task_id (owner-facing name may be taskId; wire naming must be fixed in the protocol);
- do not require project_id in the Runner bootstrap or agent-facing Task read call: AI-PM GET /v1/pm/tasks/{task_id} already resolves the project server-side and enforces tenant + project visibility;
- the standalone gateway catalog's current T3 project_id + task_ref shape should be revised to task_id-only against this verified REST face;
- no Task body, full Prompt, lease token, human credential, service credential or Runner identity reuse.

### WP-MCP-3 — Define Harness authentication

Define interactive OpenCode CLI and desktop credential acquisition, secure local storage, per-request authentication, refresh, revocation, logout, and process isolation. Decide whether the initial V1 is strictly user-supervised and interactive. Do not claim unattended support.

### WP-MCP-4 — Map the Task lifecycle

Define whether Harness must claim the Task itself, whether the Task is already bound to a Run by AI-PM/SEM, and where the one-time lease token is obtained and held. Map Task read → claim → run context → progress/lease renewal → result submission, with ownership and failure/recovery semantics.

### WP-MCP-5 — OpenCode adapter design

Only after WP-MCP-1..4 are reviewed:
- determine supported OpenCode CLI and desktop MCP configuration/launch behavior;
- pass only taskId and approved bootstrap instruction;
- ensure OpenCode fetches Task/context through MCP;
- verify Runner never handles Task body or business results;
- create end-to-end conformance tests.

## 7. Follow-up documentation changes

- Updated `Idevance/mcp/result/api/smark-mcp-agent-capability-catalog-v1.md` so T3 `smark_get_task` accepts `task_id` only and uses the existing AI-PM `GET /v1/pm/tasks/{task_id}` detail face with server-side tenant/project visibility checks. The narrower legacy MCP helper is explicitly not the T3 upstream.
- Updated central `IVP-MCP-AGENT-001.md` with the same proposed taskId-only selector and authorization semantics. Both remain Proposed; no implementation authorization is implied.

## 8. Explicit non-actions

- No source code changed in Idevance/mcp, Idevance/ai-pm, Idevance/sem or either Runner.
- No MCP endpoint was contacted at runtime; this is a source/document audit only.
- No Task was claimed and no credential was issued.
- No SEM wire fields were added or reinterpreted.
- No OpenCode CLI or desktop launch integration was implemented.
- No protocol was marked Approved or Active.

## 9. Evidence index

- Idevance/mcp/README.md on `main`: architecture/security documentation baseline.
- Idevance/mcp/README.md on `feat/phase-2-gateway-shell`: implementation branch status and explicit remaining work.
- Idevance/mcp/AGENTS.md on `feat/phase-2-gateway-shell`: project boundary rules.
- Idevance/mcp/result/implementation/PHASE-2-PAUSE-AND-BASELINE.md: owner pause, bootstrap contents, incomplete gates, and PR #10 state.
- Idevance/mcp/crates/server/src/main.rs and crates/protocol/src/lib.rs: actual health/readiness shell and bounded error envelope.
- Idevance/mcp/result/api/smark-mcp-agent-capability-catalog-v1.md: proposed T3/T4/T5/T6/T7/T9; T3 project_id + task_ref; G-1/G-3 dependencies.
- Idevance/mcp/result/架构/smark-mcp-upstream-contracts-v1.md: G-1/G-2/G-3/G-6; credential pass-through P2; no direct database access.
- Idevance/mcp/result/security/smark-mcp-remote-authz-threat-model-v1.md: per-request bearer authentication and credential handling.
- Idevance/ai-pm/crates/pm-mcp/src/server.rs: legacy MCP tool registration.
- Idevance/ai-pm/crates/pm-mcp/src/tools.rs: Task read, claim, Run context, progress, result implementation.
- Idevance/ai-pm/crates/pm-mcp/src/caller.rs: project membership and dev_agent executor resolution.
- Idevance/ai-pm/crates/pm-application/src/read.rs: project-scoped legacy MCP Task query.
- Idevance/ai-pm/apps/pm-api/src/pm_tasks.rs and crates/pm-application/src/task_read.rs: TaskId-only REST detail handler and rich TaskDetail read model.
- Idevance/ai-pm/apps/pm-api/src/support.rs: require_task_project resolves Task project and enforces project visibility.
- Idevance/ai-pm/apps/pm-api/src/auth.rs: LMMS bearer and CPK authentication channels; CPK restricted to /mcp.
- Idevance/ai-pm/result/e2e-spec/16-p0-06-playwright-spec-v1.md: result-return MCP path previously recorded as not implemented for the relevant V1 E2E case; reconcile against current source before claiming a live end-to-end deployment.


## 10. Follow-up: independent implementation-branch review (2026-12-15)

The implementation branch was subsequently reviewed directly, not inferred from `main`. The source review confirms a Rust bootstrap shell exists, but the MCP Streamable HTTP endpoint, auth edge, Host/authority validation, body/protocol limits, capability registry, and business adapters are not implemented. The rmcp dependency is present but not wired. The current compare is diverged (19 ahead / 5 behind), while the pause record's 16/0 comparison was a historical 2026-12-07 snapshot. PR #10 remains open/Draft and the owner pause remains in force.

Independent review: [SMARK-MCP Phase 2 Gateway Shell Independent Review](SMARK-MCP-PHASE-2-GATEWAY-SHELL-INDEPENDENT-REVIEW-2026-12-15.md). Verdict: bootstrap implementation verified; Phase 2 acceptance not met; implementation remains paused. No code, branch ref, PR state, credential, or deployment was changed.
