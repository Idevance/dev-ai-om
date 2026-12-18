# MCP Security and SMARK-MCP Migration — Current-State Audit

- Observation date: 2026-12-07
- AI-PM source baseline: https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5
- SMARK-MCP main baseline: https://github.com/luqizheng/smark-mcp/commit/4343c87d5008f749d8bb6e38d16f67862f226a40
- SMARK-MCP implementation proposal: https://github.com/luqizheng/smark-mcp/pull/10
- Scope: AI-PM /mcp authentication, per-tool permission gate, tool caller authorization, Runner device credential; SMARK-MCP architecture/migration status and Phase 2 shell.
- Method: current source, default branch, Draft PR branch, tests, design/roadmap records inspected. No source changes or deployment.

## 1. Executive result

| Area | Status | Evidence-backed conclusion |
|---|---|---|
| AI-PM embedded MCP | IMPLEMENTED | Stateless Streamable HTTP MCP server is mounted by pm-api at /mcp; 26 tools are registered |
| Human JWT auth | IMPLEMENTED | JWKS signature verification, identity resolution, tenant/principal mapping and active-principal gate; project membership is checked again in tool/application layer |
| Runner/device credential auth | IMPLEMENTED | cpk_ credential hash lookup, active device/owner/tenant/revocation validation on every request, no cache/fallback |
| MCP tool permission gate | IMPLEMENTED for Client Registry channel | Base PM_MCP_READ plus 12 explicit tool→permission mappings; permission truth is AI-PM DB granted_permissions |
| Tool caller authorization | IMPLEMENTED | Caller identity injected by HTTP auth layer; tool layer validates human membership and resolves project executor; invisible projects map to NotFound |
| MCP E2E | PARTIALLY_IMPLEMENTED | p0-06-mcp.spec.ts exercises live REST/MCP contract; its own header identifies specific NOT_IMPLEMENTED cases |
| SMARK-MCP architecture | DESIGNED / FROZEN | V1 architecture and security review decisions are frozen; this is not product implementation |
| SMARK-MCP Phase 2 shell | PARTIALLY_IMPLEMENTED on Draft PR branch | PR #10 bootstraps workspace, health/readiness endpoints and CI; no MCP protocol route, business tools or upstream adapter yet |
| SMARK-MCP migration | PROPOSED | No AI-PM tools have been migrated; Phase 3 depends on upstream API gaps and security acceptance |

## 2. AI-PM embedded MCP

### 2.1 Transport and registration

AI-PM embeds pm-mcp in the pm-api process, sharing the PgPool. The transport is rmcp Streamable HTTP in stateless JSON mode; legacy_session_mode(false) and JSON response mode avoid server-side MCP session storage. The service is mounted under /mcp and uses an allowed-host list whose default remains loopback; remote access must be explicitly configured at deployment.

The current server source registers 26 MCP tools. The tool function layer is not a portable gateway: it holds AI-PM database access and calls AI-PM application services. Moving this crate verbatim would move business implementation and authority, not merely transport code.

Evidence:
- [MCP server shell](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-mcp/src/server.rs)
- [MCP tool functions](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-mcp/src/tools.rs)
- [pm-api route mounting](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/routes.rs)

### 2.2 Identity and authorization chain

AI-PM authentication has distinct identity and device channels.

**Human JWT channel**
1. Bearer JWT signature is verified against configured JWKS.
2. Tenant and principal are resolved from identity claims.
3. Unknown provisioned identities remain inactive until activated.
4. Active-principal gate is enforced.
5. For MCP tool calls, tool layer checks the human principal's project membership, then resolves the project executor identity where required.

For this channel, the 2026-12-03 permission-decoupling decision means the /mcp PM permission-code middleware does not compare PM_* claims on LMMS human JWTs. Authorization relies on the outer identity/activation chain plus tool-level membership/executor rules.

**Client Registry / Runner cpk_ channel**
1. The cpk_ prefix selects Client Registry credential resolution; invalid cpk credentials do not fall back to human JWT.
2. Plaintext credential is returned only at issuance; DB stores SHA-256 hash.
3. Every request rechecks hash, active device, owner principal active/same tenant and revocation state; no cache.
4. Permission source is AI-PM DB devenv.device.granted_permissions, not LMMS JWT claims.
5. The MCP middleware requires base PM_MCP_READ and, for mapped tools, the extra permission.

Known permission vocabulary is exactly PM_MCP_READ, PM_MCP_DOCUMENT_WRITE, PM_MCP_AGENT_REPORT, PM_MCP_COMMAND. The current source maps 12 tools to one of the latter three; unmapped tools require only the base read permission on the cpk channel. PM_MCP_TASK_UPDATE remains unassigned because no such tool exists.

Evidence:
- [Bearer identity and MCP permission middleware](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/auth.rs)
- [Device credential service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/device_credential.rs)
- [Tool caller identity and authorization](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-mcp/src/caller.rs)
- [MCP E2E specification](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/p0-06-mcp.spec.ts)

### 2.3 Human approval boundary and E2E qualification

Formal requirement/design approval must remain in trusted human REST/UI flows; an MCP agent's permission to report progress or submit execution results is not authority to approve business requirements or design baselines. The tool inventory and security contract must be checked against each individual operation, not inferred from a generic “write” label.

The current E2E specification explicitly labels some paths NOT_IMPLEMENTED and excludes them from PASS accounting. In particular, the MCP delivery-result callback path and external manual-commit adoption scenario are not certified by that test. Do not turn a passing MCP handshake or tool call into a claim that every MCP capability is production-complete.

## 3. SMARK-MCP repository status

### 3.1 Main branch and architecture

SMARK-MCP main is currently 4343c87d5008f749d8bb6e38d16f67862f226a40. It contains the frozen V1.0 architecture/security design set, not the implementation shell. The architecture's product boundary is correct: SMARK-MCP owns remote MCP protocol/capability exposure and connection context; AI-PM owns projects/tasks/workflow/approval; SEM owns execution orchestration; Runners own execution environments. SMARK-MCP must not access AI-PM/knowledge databases directly or become a task scheduler/agent runtime.

The source inventory document still pins AI-PM at 43c83d07 (2026-12-05), while this audit reads AI-PM at c966f7c. Its 26-tool classification and source/API gap register are useful design inputs but are stale as a current source audit; they must be refreshed before Phase 3 migration decisions.

### 3.2 Phase 2 PR #10

[PR #10](https://github.com/luqizheng/smark-mcp/pull/10) is Open / Draft, based on SMARK-MCP main, head b240a2347d8f05c1b0de1b208fab41d529ab8828.

The branch contains:
- Rust workspace crates protocol, contracts, app, server.
- rmcp pinned to 3.8.0.
- /healthz and /readyz endpoints.
- Initial CI workflow (fmt, clippy, test).

It does not yet contain:
- MCP Streamable HTTP protocol route / tool registry.
- Authentication edge or Host/authority canonicalization implementation.
- AI-PM upstream adapter.
- Business tools/resources/prompts.
- Production credentials or Runner/ACP migration.

The exact PR-head workflow run [47776146667](https://github.com/luqizheng/smark-mcp/actions/runs/47776146667) completed successfully. This validates only the initial shell's fmt/clippy/tests at that SHA; it is not Phase 2 acceptance, security-gate completion or release evidence.

The PR body records owner authorization for Phase 2. Mandatory F-2/F-3 hostile-input and auth-ordering implementation/negative tests, and F-4/F-5/F-6 acceptance tests remain gates. The independent threat-model review was PASS_WITH_FOLLOW_UP (P0=0/P1=0); this review does not waive those implementation gates.

Evidence:
- [SMARK-MCP main README](https://github.com/luqizheng/smark-mcp/blob/4343c87d5008f749d8bb6e38d16f67862f226a40/README.md)
- [Architecture freeze record](https://github.com/luqizheng/smark-mcp/blob/4343c87d5008f749d8bb6e38d16f67862f226a40/docs/architecture/SMARK-MCP-V1-ARCHITECTURE-FREEZE.md)
- [Phase 2 PR](https://github.com/luqizheng/smark-mcp/pull/10)
- [Phase 2 server shell](https://github.com/luqizheng/smark-mcp/blob/b240a2347d8f05c1b0de1b208fab41d529ab8828/crates/server/src/main.rs)
- [Phase 2 CI workflow](https://github.com/luqizheng/smark-mcp/blob/b240a2347d8f05c1b0de1b208fab41d529ab8828/.github/workflows/ci.yml)
- [Independent security review PR #9](https://github.com/luqizheng/smark-mcp/pull/9)

## 4. Migration boundaries and follow-up

1. Do not copy pm-mcp function code into SMARK-MCP. Extract/consume supported AI-PM APIs; preserve AI-PM authority and authorization.
2. Refresh ai-pm-mcp-source-inventory-v1.md from current AI-PM default branch c966f7c before Phase 3.
3. Resolve upstream API gaps (G-1/G-2/G-4 and current open-decision register) before implementing business tool adapters.
4. Keep Runner/ACP on AI-PM /mcp unless a separately approved migration changes that boundary; the frozen V1 plan explicitly preserves coexistence.
5. Keep requirement/design formal approval in trusted human REST/UI; do not expose an agent bypass through gateway tool catalog.
6. Treat PR #10 as a shell proposal until merged; do not count it as main-branch implementation.


## 2026-12-08 source and upstream API refresh

### AI-PM embedded MCP at current master

Rechecked AI-PM master at c966f7ca421691e0676ccd965f38b81b46a35fa5:

- The current server registers 26 tools. The registered names and classifications are mapped in the source inventory; class counts are A=10 pure desktop-Agent, A/B=4 dual-use lease-bound desktop/Runner, B=7 Runner/SEM ACP, D=2 human-only confirm/veto defects, E=3 legacy intake/direct-write. Class C has no members.
- The core source files server.rs, tools.rs, caller.rs and pm-api/tests/mcp_permission.rs have identical Git blob SHAs at the source inventory's older AI-PM pin 43c83d0771f799df4e433d074bfcb9f5b7f22678 and current c966f7c. This validates that the 26-tool registration and core tool/caller/permission implementation analyzed in the inventory did not change between those two source anchors.
- Current routes.rs and auth.rs were rechecked at c966f7c. Run claim/context/progress/result operations still call run_dispatch, run_context and delivery from the MCP tool layer; no corresponding Run submission REST routes were identified in the current route assembly (G-1).
- cpk_ credentials are still resolved inside AI-PM bearer authentication and are accepted only on /mcp; no standalone gateway identity introspection endpoint was identified (G-2).
- The current per-tool gate maps 12 tools to DOCUMENT_WRITE, AGENT_REPORT or COMMAND in addition to PM_MCP_READ for cpk credentials. PM_MCP_TASK_UPDATE remains unassigned. Human JWTs do not carry PM_* permission claims; principal activation and tool-level membership/executor checks remain the authorization path.
- The two MCP confirm/veto tools remain a known human-only boundary defect in the embedded tool surface. They must not be migrated or exposed by SMARK-MCP; trusted REST/UI is the formal human approval path.
- Source/test references include tools.rs (6 DB tests), contract.rs (6 DB tests), caller_ctx.rs (7 DB tests), discovery.rs (6 DB tests), mcp_permission.rs (11 DB tests), mcp_hosts.rs (3 DB tests), and P0-06 MCP E2E (10 Playwright cases in source). These counts are source-level inventory only; this audit did not execute the tests.

### SMARK-MCP current branch and gateway readiness

- SMARK-MCP main remains at 4343c87d5008f749d8bb6e38d16f67862f226a40 and contains the frozen architecture/design set, not a complete gateway implementation.
- PR #10 remains Open / Draft at head b240a2347d8f05c1b0de1b208fab41d529ab8828. Exact-head CI run [47776146667](https://github.com/luqizheng/smark-mcp/actions/runs/47776146667) succeeded, but the branch is only the Rust workspace/health/readiness shell; it has no MCP protocol endpoint, authentication edge, upstream AI-PM adapters or business tool surface.
- The source inventory's old 43c83d0 pin remains adequate for the four unchanged core MCP source files, but its complete upstream REST/API table was revalidated against c966f7c only for the G-1/G-2 route/auth boundaries above. Per-tool API parity, audit attribution and result-return mapping remain open.

### Disposition

The current source evidence supports the embedded AI-PM MCP implementation and its authorization model, but does not establish a portable SMARK-MCP gateway or migration readiness. Keep AI-PM /mcp as the current live path during coexistence. No flag-day migration, permission change, credential issuance, protocol freeze, PR merge or deployment is authorized by this audit addendum.


## 2026-12-08 per-tool REST/API parity and permission coverage

The detailed current-source matrix is maintained in [DEV-TASK-006 Tool / REST API Parity Matrix](../../dev/reports/DEV-TASK-006-mcp-tool-api-parity-2026-12-08.md). It maps all 26 registered tools at AI-PM `c966f7c` to current REST endpoints and distinguishes exact/close, partial and absent counterparts.

Key corrections to aggregate gap statements:

- AI-PM does have Run read-model endpoints and a command-list read endpoint. Those are not equivalent to Run claim, lease-gated execution context, lease renewal, result submission, command delivery claim or ACK. G-1 therefore remains open for the Run execution write/lease contracts, not “no Run REST at all”.
- Discovery REST covers session detail/status, findings, questions and answers. It does not provide a matching evidence-attach route, a single aggregated discovery-context endpoint or the full discovery-proposal mirror behavior.
- `pm_submit_technical_design` uses the generic `POST /api/v1/events` ingestion service; `pm_get_submission_status` has no matching status REST route.
- Knowledge proposal REST exists; direct `pm_submit_document` remains a direct Git-backed write and is not a gateway migration target. Confirm/veto routes are human-only and must remain excluded from the SMARK-MCP catalog.
- Current Runner command tools still use Platform MCP/application services. The SEM WSS command/ACK protocol is the target contract; current code-contract mapping says migration has not happened. Do not replace this with REST polling.

### Permission policy coverage finding

The current cpk_ middleware has 12 explicit extra tool→permission mappings beyond base PM_MCP_READ. The parity matrix identifies eight additional mutating/state-transition tools that have no extra per-tool permission mapping: five Discovery writes and three Run lifecycle writes. They have additional project membership, executor, lease or application-service checks. This is a policy-coverage question requiring Owner/security ratification, not a confirmed vulnerability. No permission mapping was changed.

The LMMS human JWT channel bypasses PM_MCP permission-code comparison by design and relies on identity/activation plus tool-level membership/executor/service checks. The cpk_ permission map alone does not establish full authorization for the human channel.

Human-only confirm/veto and direct document-write remain hard SMARK-MCP catalog exclusions. No tool, permission, credential, protocol, deployment or migration change is authorized by this audit update.
