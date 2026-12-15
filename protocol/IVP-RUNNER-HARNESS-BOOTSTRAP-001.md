# IVP-RUNNER-HARNESS-BOOTSTRAP-001 — Runner ↔ Harness Bootstrap and Session Launch Protocol

- Related audits: [AI-PM Harness Delegated Authorization Audit](../docs/capabilities/audits/AI-PM-HARNESS-DELEGATED-AUTHORIZATION-AUDIT-2026-12-15.md) (AI-PM-side source verification; RH-01/RH-05 remain blocked for implementation); [HDA-03 SEM→Runner Bootstrap Payload Impact Audit](../docs/capabilities/audits/HDA-03-SEM-RUNNER-BOOTSTRAP-PAYLOAD-CROSS-REPOSITORY-IMPACT-AUDIT-2026-12-15.md) (cross-repository payload gap; dedicated bootstrap_reference wire field remains unratified)
- Status: **Draft — not approved for implementation; opaque bootstrap_reference + per-execution delegated grant working baseline pending provider-owner ratification**
- Version: 0.1.0
- Created / Updated: 2026-12-15
- Provider owner: Idevance/window-runner maintainers (Runner)
- Consumer owner(s): Harness adapter maintainers (TBD); first target OpenCode CLI/Desktop
- Protocol type: Agent handoff; CLI/process invocation; Session-control API
- Transport / binding: Harness-specific process launch plus Session-control surface; exact binding TBD per adapter
- Participating programs: Idevance SEM, Idevance Windows Runner, external Harness runtime (first target OpenCode), Idevance MCP Gateway, AI-PM
- Canonical machine-readable schema: TBD; no adapter wire schema is approved
- Related decisions / requirements / tasks: [Execution Boundary](../docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md), [IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md), [IVP-MCP-AGENT-001](IVP-MCP-AGENT-001.md), [SEM-RUNNER-WINDOWS-IMPLEMENT-001](SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001.md), [RH-01/RH-05 cross-repository audit](SEM-TASKID-AND-HARNESS-DELEGATION-AUDIT-2026-12-15.md)

## 1. Purpose and boundaries

- Problem solved: define the narrow control-plane handoff by which Runner starts or locates a Harness runtime, creates a fresh Harness Session for one execution, and submits a Bootstrap Prompt instructing the Harness to retrieve its Task through MCP.
- In scope: Harness availability check/start; creation of a new Session for each accepted Task execution; Runner-authored Bootstrap Prompt; Session launch acknowledgement; Harness-neutral responsibility boundaries.
- Out of scope: SEM-to-Runner Task reference wire mapping; Task body or business Prompt delivery; Task/context retrieval by Runner; MCP authorization; business execution; progress/result submission by Runner; Task acceptance; Harness internal reasoning; vendor-specific semantics outside a separately documented adapter binding.
- Domain object owners: AI-PM owns Task/Run/authorization/business lifecycle; SEM owns infrastructure dispatch/delivery lifecycle; Runner owns local process supervision; Harness owns its Session/runtime; MCP exposes authorized Task retrieval and result submission.
- Relationship owner: Idevance platform architecture owner; exact adapter contract owners TBD.
- Authoritative source of truth: AI-PM for Task and authorization; SEM for Runner delivery identity/reference; Harness for Session/runtime state; Runner for local process observations; MCP for the agent-facing business submission boundary.

## 2. Participants and trust boundaries

| Participant | Role | Repository | Process/deployment | Owns |
|---|---|---|---|---|
| SEM | Upstream infrastructure dispatcher | Idevance/sem | Independently deployed service | Runner-facing delivery and infrastructure execution lifecycle |
| Runner | Provider / initiator | Idevance/window-runner | Windows interactive Desktop Agent | Harness availability, process launch/supervision, Session bootstrap orchestration |
| Harness | Consumer / executor | External provider; first OpenCode | Local CLI/Desktop/server runtime | Session state, Task retrieval via MCP, execution and business progress/results |
| MCP Gateway | Separate business interface | Idevance/mcp | Independently deployed service | MCP tool/resource boundary and caller-context forwarding |
| AI-PM | Business authority | Idevance/ai-pm | Independently deployed service | Task identity, visibility, authorization, Run/Delivery lifecycle and review |

Trust boundaries:
- Runner's SEM identity is infrastructure identity only. It is not the Harness's AI-PM/MCP caller identity.
- `bootstrap_reference` is an opaque Task/Run/attempt selector, never an authorization credential. It is not a raw Task ID.
- Harness must obtain its own approved delegated caller identity/authorization through the AI-PM/SEM grant contract. Exact bootstrap of that identity is TBD and must not be smuggled in the Bootstrap Prompt.
- Runner must not receive or relay Task body, business Prompt, Task context, acceptance criteria, result payload, human API keys, SEM service credentials, or reusable AI-PM credentials.
- The Harness Bootstrap Prompt carries an AI-PM-issued opaque `bootstrap_reference`, not a raw Task ID. The proposed Harness MCP retrieval input is `bootstrap_reference` plus a separately authenticated Delegated Execution Grant. Human-attended MCP clients may retain a separate user-credential + task_id path.

## 3. Interaction lifecycle

1. Runner receives an infrastructure delivery through the separately governed SEM/Runner protocol. AI-PM provides an opaque `bootstrap_reference` as a dedicated opaque transport value; SEM transports it without resolving it. Runner MUST NOT infer it from `prompt.content_type/body` or `correlation_id`.
2. Runner checks whether the configured Harness runtime/server is available.
3. If unavailable, Runner starts the Harness runtime using the adapter's approved process contract and positively verifies readiness. If already available, Runner reuses the runtime/server process; it does not start a duplicate.
4. For this accepted execution, Runner requests a NEW Harness Session. A previously running server does not authorize reuse of an existing Session. One execution/attempt gets one fresh Session; retries/new deliveries require a new Session.
5. Runner submits a Runner-authored Bootstrap Prompt to that Session. It contains the unchanged `bootstrap_reference`, a fixed instruction to retrieve the assigned Task and authorized context directly through idevance-mcp, and only minimum approved non-secret Harness startup metadata.
6. Harness invokes MCP itself using `smark_get_task({bootstrap_reference})` under its separately injected AI-PM Delegated Execution Grant. The reference alone is not authority; AI-PM verifies the grant/reference tuple on every call. No Task body is sent by Runner.
7. Harness performs the work and uses MCP for applicable progress and result submission. AI-PM/MCP govern the business lifecycle.
8. Runner does not inspect the Harness's business reasoning/output and does not infer Task completion from Session creation, Bootstrap Prompt queue acknowledgement, or process exit. Runner reports local process/infrastructure facts only.

Acceptance vs completion:
- Harness runtime ready = infrastructure fact.
- Session created = Harness control-plane fact.
- Bootstrap Prompt accepted/queued = startup handoff acknowledgement only.
- Harness process exit = local process fact only.
- MCP accepted submission = separate business-facing submission fact under IVP-MCP-AGENT-001.
- AI-PM review/final Task completion = separate business lifecycle fact.

## 4. Transport and endpoint

- Discovery/base address: Harness-specific; TBD. Must be local/loopback or otherwise explicitly approved; no implicit remote exposure.
- Method/route/topic/queue/tool/process: adapter-specific. OpenCode candidate surfaces are recorded in the Runner's OpenCode research report; no endpoint is frozen by this generic protocol.
- Content type / serialization / encoding: fixed UTF-8 Bootstrap Prompt text for the logical handoff; concrete API/CLI serialization TBD.
- Connection and framing: TBD per adapter.
- Payload limits: Bootstrap Prompt is bounded and small; exact maximum length TBD. No business Task payload is permitted regardless of limit.
- Environment-specific configuration: executable identity/version, working directory, server endpoint and adapter settings are allowlisted; exact schema TBD.
- TLS/service identity expectations: local Harness server authentication and endpoint binding TBD per adapter; never disable authentication or expose a local server to non-loopback interfaces merely for Runner convenience.

## 5. Wire contract

### 5.1 Logical request / command

| Field | Wire type | Required | Nullable | Constraints / semantics | Example |
|---|---|---:|---:|---|---|
| bootstrap_reference | opaque identifier string | Yes | No | AI-PM-issued reference to one Task/Run/attempt/execution tuple; SEM transports without interpretation; Runner forwards unchanged; not authorization | value from approved contract |
| bootstrapInstruction | UTF-8 string | Yes | No | Runner-owned fixed template instructing Harness to retrieve Task/context through idevance-mcp, execute it, and use MCP for progress/results | Fixed template; exact text version TBD |
| launchMetadata | allowlisted object | No | No | Minimum non-secret Harness startup metadata only; exact keys TBD; no business context | TBD |
| sessionId | Harness-defined opaque identifier | Response | No | Identifies the newly created Session inside the adapter; must not become a Runner business-domain identifier | TBD |
| bootstrapAccepted | boolean/status | Response | No | Means only that the Harness accepted/queued the bootstrap message; not Task completion | TBD |

The logical Bootstrap Prompt may render bootstrap_reference and the fixed instruction together as one text message. It is not a raw Task ID or business Task prompt. The Harness MCP retrieval tool accepts bootstrap_reference under a separately authenticated Delegated Execution Grant; human-attended MCP clients remain a separate caller class.

### 5.2 Explicitly forbidden content

The request MUST NOT include Task body, business Prompt, Task context, acceptance criteria, business instructions, result content, or credentials. Runner MUST NOT fetch or transform these values. No DPAPI envelope, temporary file, argv/stdin/environment variable or journal may be used to smuggle business Task content through Runner.

### 5.3 Response / acknowledgement

A successful response means only that the runtime/session exists and the Bootstrap Prompt was accepted/queued according to the selected adapter. Exact response shape and acknowledgement semantics are TBD. A response must not be represented as a successful Task result or Delivery acceptance.

### 5.4 Identifiers and timestamps

- SEM delivery/execution correlation identifiers: follow IVP-SEM-RUNNER-DATA-001; `correlation_id` remains trace-only. The dedicated opaque bootstrap_reference transport mapping is proposed in [the amendment proposal](IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL-2026-12-15.md) and requires SEM/AI-PM owner approval.
- Task ID: AI-PM-owned and never exposed to SEM/Runner under the current boundary. AI-PM resolves bootstrap_reference to the exact Task/Run/attempt tuple.
- Harness Session ID: Harness-defined and adapter-private.
- Request IDs, attempt IDs, and timestamp formats: TBD per adapter and upstream protocol; do not invent.

## 6. Identity, authority and permissions

- Caller identity: Runner's local Windows user/process identity for local Harness control; exact OS binding TBD.
- Service identity: Harness server identity/authentication as defined by the selected adapter; TBD.
- Authentication: TBD per adapter. No unauthenticated remote endpoint.
- Authorization: Runner may only launch the Harness under approved local policy. Harness's MCP caller must be independently authenticated and authorized by AI-PM.
- Scope: exactly one fresh Session for the accepted execution/attempt; workspace/project binding follows approved non-secret launch metadata and Harness policy.
- Read/mutate side effects: Session creation and Bootstrap Prompt submission mutate Harness Session state; Runner has no business Task mutation authority.
- Object ownership: AI-PM owns Task; SEM owns delivery; Harness owns Session; Runner owns local process lifecycle.
- Delegation semantics: Harness obtains a per-execution AI-PM Delegated Execution Grant through the Runner-bound bootstrap-ticket flow; the grant and ticket are never placed in Bootstrap Prompt. Human pass-through is not a substitute.
- Audit requirements: log infrastructure correlation and adapter outcome without logging Task content, secrets, or Harness business output.

## 6.1 Harness delegated identity boundary

The Harness MCP identity is separate from Runner's SEM infrastructure identity. The proposed model is an AI-PM-issued per-execution Delegated Execution Grant bound to the exact Task/Run/attempt/execution, authorization_generation, Runner identity/key binding, Harness executor and operation allow-list. AI-PM validates the grant on every MCP call. Runner's local credential broker redeems a one-time Runner-bound bootstrap_ticket directly with AI-PM after the SEM binding is established, then injects the short-lived grant into the Harness MCP connection without exposing it in prompt text, argv, workspace files, environment dumps or ordinary logs. The detailed candidate is in [IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL](IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL-2026-12-15.md). This remains proposed and is not implementation authorization.

## 7. Errors and rejection behavior

| Error code | Transport status | Meaning | Retryable | May have taken effect? | Caller action |
|---|---|---|---:|---:|---|
| HARNESS_UNAVAILABLE | TBD | Runtime cannot be found or started | TBD | No Session unless independently confirmed | Fail closed; retain infrastructure uncertainty as appropriate |
| HARNESS_NOT_READY | TBD | Process exists but readiness is not confirmed | TBD | No Session unless independently confirmed | Do not submit Bootstrap Prompt |
| SESSION_CREATE_FAILED | TBD | New Session creation failed | TBD | Unknown until adapter reconciliation | Do not reuse unrelated Session |
| SESSION_CREATE_UNKNOWN | TBD | Request outcome cannot be observed | No blind retry | May have created a Session | Reconcile with Harness; never assume no effect |
| BOOTSTRAP_SUBMIT_FAILED | TBD | Bootstrap Prompt submission rejected | TBD | Session exists; message effect depends on adapter | Preserve correlation; do not treat as Task failure |
| BOOTSTRAP_SUBMIT_UNKNOWN | TBD | Prompt queue acknowledgement lost | No blind duplicate | May have been queued | Reconcile before resubmission |
| MCP_AUTHORIZATION_FAILED | MCP protocol | Harness caller lacks Task visibility/authorization | No | No authorized Task access | Harness/MCP fail closed; Runner does not bypass |
| MCP_TASK_NOT_FOUND | MCP protocol | Task absent or not visible | No | No | Business outcome handled by MCP/AI-PM |

Exact adapter error mapping, retry policy and reconciliation are open and must be specified before approval.

## 8. Deadlines, retry and idempotency

- Connect/read/overall timeout: TBD per adapter.
- Server deadline: TBD.
- Retryable failures: TBD; no blind retry when Session creation or prompt submission may already have taken effect.
- Backoff and jitter: TBD.
- Maximum attempts / retry window: TBD.
- Idempotency key: likely SEM delivery/execution correlation plus launch attempt; exact field and scope TBD.
- Deduplication scope and retention: TBD.
- Duplicate handling: never create a second Session for an ambiguous retry until the first outcome is reconciled; never reuse a Session belonging to a different execution.
- Cancellation: local Harness process/session cancellation semantics TBD; business Task cancellation remains governed by AI-PM/SEM.
- Delivery guarantee and limitations: no exactly-once claim.

## 9. Ordering and state machine

| Current state | Input/event | Next state | Owner | Duplicate/stale behavior |
|---|---|---|---|---|
| Runtime unknown | availability check | Runtime ready / unavailable | Runner adapter | Unknown is not ready |
| Runtime unavailable | start request | Starting | Runner adapter | Do not launch duplicate before process reconciliation |
| Runtime ready | create Session | Session created / uncertain | Harness; initiated by Runner | Reconcile uncertain result; do not reuse old Session |
| Session created | submit Bootstrap Prompt | Accepted / rejected / uncertain | Harness; initiated by Runner | Reconcile before blind duplicate |
| Bootstrap accepted | Harness MCP retrieval | Business execution begins | Harness + MCP/AI-PM | Runner does not interpret business result |
| Any state | process/session observation lost | Infrastructure uncertain | Runner | Never infer Task failure/completion |

## 10. Versioning and compatibility

- Version location: logical protocol version 0.1.0; adapter-specific version pin TBD.
- Supported versions: none yet; Draft only.
- Backward-compatible changes: TBD after the first adapter binding is approved.
- Breaking changes: changes to Session-per-execution, Bootstrap Prompt allowed content, caller identity or authority boundaries are breaking.
- Deprecation window: TBD.
- Consumer migration: OpenCode first; other Harness adapters must conform independently.
- Rollback compatibility: TBD; no production implementation.

## 11. Observability and operations

- Correlation/trace propagation: SEM delivery/execution IDs and adapter Session ID mapping TBD; Session ID stays adapter-private.
- Required log fields: Harness profile/version, runtime readiness, Session create outcome, Bootstrap submit outcome, process identity and infrastructure correlation IDs; exact list TBD.
- Metrics: runtime start/readiness, Session creation, bootstrap acknowledgement, uncertain handoff counts; TBD.
- Audit events: local process/session bootstrap infrastructure facts only.
- Redaction: never log Task body, business Prompt, Task context, MCP credentials, AI-PM credentials, SEM service credentials or Harness business output.
- Support trace procedure: TBD after adapter acceptance.

## 12. Conformance and testing

Before this Draft can become Proposed/Approved, the selected adapter must prove:
- runtime absent → Runner starts it and positively verifies readiness;
- runtime already running → reuse runtime without duplicate process start;
- each accepted execution gets a distinct new Session;
- existing unrelated Session is never reused;
- Bootstrap Prompt contains only opaque bootstrap_reference + fixed MCP retrieval instruction + allowlisted non-secret metadata;
- no Task body/context/business Prompt reaches Runner memory, argv, stdin, environment, files, logs or journal;
- queue acknowledgement is not treated as execution completion;
- Harness retrieves Task/context through MCP under a valid Harness caller identity;
- process/session/API loss fails closed and is reconciled without fabricated business outcome;
- retry/duplicate Session creation and Bootstrap Prompt submission are safe;
- process ownership and termination do not stop a shared Harness server still used by other Sessions;
- Desktop integration, if claimed, passes its own sidecar discovery/authentication/session-visibility tests.

## 13. Rollout and migration

No rollout is authorized. First complete a version-pinned OpenCode CLI real-machine spike. Desktop is a separate acceptance track. Do not implement against the Draft protocol as production behavior. A bounded prototype requires an explicit Task authorization and must remain non-production. Promote only after provider/consumer review, stable adapter binding, MCP authorization acceptance, and conformance evidence.

## 14. Open questions and decisions

| ID | Question | Owner | Blocking? | Resolution/evidence |
|---|---|---|---:|---|
| RH-01 | Which opaque selector is carried from AI-PM through SEM/Runner to Harness? | AI-PM + SEM + Runner | Yes | **WORKING BASELINE SELECTED / RATIFICATION OPEN:** AI-PM-issued `bootstrap_reference`; SEM transports without interpretation; Runner forwards unchanged; Harness redeems through MCP under a separate grant. SEM no-Task-ID rule and trace-only `correlation_id` preserved. Provider-owned field/schema and AI-PM redemption API remain unapproved. See amendment proposal §3. |
| RH-02 | Exact OpenCode Windows service discovery/start/readiness and version pin | Runner + OpenCode adapter owner | Yes | **PARTIAL PASS:** local Windows CLI v2.5.1 service absent/start/readiness/auth/duplicate-start/restart behavior tested in Spike 001; direct official standalone installer path not exercised. See Runner Spike 001 result. |
| RH-03 | Exact stable Session create and Bootstrap Prompt submit binding | Runner + Harness adapter owner | Yes | **PARTIAL PASS / BLOCKED:** two distinct Sessions, queue acknowledgement vs execution distinction, delete/restart behavior and idempotent explicit Session ID tested locally. OpenCode API remains experimental; no live MCP task execution or stable production binding approved. See Runner Spike 001 result. |
| RH-04 | Per-Task process vs shared server process ownership/termination | Runner owner | Yes | TBD; distinguish server, client process and Session |
| RH-05 | Harness caller delegated identity and MCP authorization bootstrap | AI-PM + MCP + SEM | Yes | **WORKING BASELINE SELECTED / RATIFICATION OPEN:** per-execution AI-PM Delegated Execution Grant via Runner-bound bootstrap-ticket redemption for unattended Harness; human-attended MCP pass-through remains a separate caller class. Issuer/storage/API/per-call enforcement and provider approval remain open. See amendment proposal §4–6. |
| RH-06 | Desktop sidecar discovery/authentication and externally created Session visibility | Runner + OpenCode adapter owner | Yes for Desktop claim | Public external control contract not established |
| RH-07 | Session creation/prompt submission idempotency and reconciliation | Runner + Harness adapter owner | Yes | TBD |
| RH-08 | Allowlisted non-secret launch metadata schema | Runner + platform owner | No | TBD |

### 14.1 Evidence update — 2026-12-15

A read-only cross-repository audit verified the original RH-01 and RH-05 source mismatches. At audit time no option had been selected; the subsequent project-owner working direction is recorded in §14.2. No provider-owned wire semantics were changed. See [SEM taskId and Harness delegated identity audit](SEM-TASKID-AND-HARNESS-DELEGATION-AUDIT-2026-12-15.md).

### 14.2 Working design direction — 2026-12-15

Project owner direction for the next protocol draft is to preserve SEM's no-Task-ID boundary using an AI-PM-issued opaque `bootstrap_reference`, and to use a separate AI-PM per-execution Delegated Execution Grant for unattended Harness MCP calls. Human-attended interactive MCP clients may retain user credential pass-through as a distinct caller class. Provider-owner ratification by AI-PM, SEM, MCP and Runner remains open. See [the amendment proposal](IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL-2026-12-15.md).

### 14.3 Cross-repository payload impact — 2026-12-15

The HDA-03 audit confirmed that AI-PM currently sends Task title/description in SEM prompt_body and places Task ID in correlation_id, while the SEM Runner Data Channel has no dedicated bootstrap_reference field. The logical Bootstrap draft in this file does not itself create a transport path. AI-PM, SEM and Runner provider owners must ratify a dedicated opaque field and schema/version/retention behavior before implementation. The current SEM submit/claim request-id fence is a MUST-PRESERVE invariant. See [HDA-03 audit](../docs/capabilities/audits/HDA-03-SEM-RUNNER-BOOTSTRAP-PAYLOAD-CROSS-REPOSITORY-IMPACT-AUDIT-2026-12-15.md).

## 15. Change history

| Version | Date | Change | Compatibility | Approver/evidence |
|---|---|---|---|---|
| 0.1.0 | 2026-12-15 | Initial logical Draft separating Runner-authored Bootstrap Prompt from business Task content and requiring a fresh Session per execution | Not active; adapter bindings and upstream selector mapping TBD | Owner-confirmed execution boundary; OpenCode docs research |
| 0.2.0-draft.1 | 2026-12-15 | Replaced raw taskId Bootstrap Prompt assumption with opaque bootstrap_reference; separated unattended Harness delegated grant from human MCP pass-through; recorded local OpenCode CLI/Session spike evidence | Breaking draft revision; not approved/active; SEM/AI-PM/MCP/Runner provider-owner ratification required | Project owner working direction; RH-01/RH-05 audit and Runner Spike 001 |
