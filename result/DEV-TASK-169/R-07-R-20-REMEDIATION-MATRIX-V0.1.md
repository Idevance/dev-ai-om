# R-07…R-20 Remediation & Evidence Matrix V0.1

- Task: DEV-TASK-169
- Date: 2026-12-26
- Status: **DESIGN CANDIDATE / disposition proposal; independent review pending**
- Parent review: NEEDS REVISION — 0 BLOCKER / 6 MAJOR / 9 MINOR / 5 NOTE
- Rule: original severity is preserved. This matrix does not close findings; independent reviewer confirms remediation. OD-01…OD-04 are all decided; see the Owner Decision Record.

| ID | Original severity | Proposed disposition | Evidence / remediation | Residual risk / owner |
|---|---|---|---|---|
| R-07 | MINOR | **FIX — design added** | Add telemetry boundary: error class, HTTP status, request/correlation ID, app version, route template, feature and timing only. Never log access/refresh tokens, message bodies, model prompts, raw Goal-chat metadata/envelopes, attachments, tool payloads, or sensitive query values. Source maps uploaded privately and tied to release SHA; no public source maps by default. Standalone mode emits no network telemetry; diagnostics are local and opt-in. Provide injectable clock/transport/telemetry ports for tests. | Requires implementation and privacy/security review before Connected rollout; no telemetry system is selected or enabled by this Task. |
| R-08 | MINOR | **FIX — gap recorded** | Backend automatically creates Root Subject with Goal-chat; no dedicated REST endpoint persists user confirmation of Root Subject title/description. Existing Vue UI derives Goal Header visibility from a confirmed Goal in Workspace. Cite DEV-决策-019 D19-1/D19-2; do not add local-only confirmation state. | Product/UX and backend contract gap remains; no new endpoint authorized. |
| R-09 | MINOR | **FIX — client responsibilities specified** | Product Harness Inbox uses Product-level human-attention read. Global Interventions uses tenant-level read (D26-1). Client must merge waiting↔interaction rows per V0.3, preserve cursor pagination, generated_at and truncated, derive countdown only where deadline_at exists using generated_at as snapshot time, apply expiry presentation, and handle visible-but-not-reply-authorized needs_approval items with 403 reconciliation. Do not apply 120s deadline to approval/waiting rows. | Depends on DEV-REVIEW-145 accepted presentation contract and real endpoint response; implementation task must verify current DTO. |
| R-10 | MINOR | **FIX — adapter policy specified** | No generated AI-PM DTO package exists. Until route-level extraction and generation are approved, hand-authored endpoint DTOs belong in feature API adapters, annotated with source route/blob and validated at untrusted boundaries. Normalize errors by HTTP status + known message mapping: business handlers commonly return `{message}`; auth may return `{code,message}`; legacy routes may return `{error}`; never assume one universal envelope. Unknown errors remain generic and preserve correlation ID. | IVP-AI-PM-HTTP-001 route extraction / DTO generation remains a governance dependency, not silently claimed as available. |
| R-11 | MINOR | **FIX — repository/protocol handoff specified** | Before the first Connected implementation slice, register `Idevance/frontend` as a consumer of IVP-AI-PM-HTTP-001 in the protocol consumer register; create repo-root AGENTS.md and README links to protocol catalog, list consumed/provided protocol IDs, define CI/security/local dev/test baseline. | Registry edit and repo implementation are not performed in this Task; protocol extraction status remains as recorded in the catalog. |
| R-12 | MINOR | **FIX — scope model specified** | Product Goal-chat derives OwnerScope=Product from Product route; Project Goal-chat entry derives OwnerScope=Project from Project route/query. Project Knowledge, Cognition and Project Goal read APIs are Project-scoped. Product Resources must select a visible associated Project and show per-Project scope/provenance; do not fan out and claim complete Product-wide coverage. | No Product-wide Resources API is inferred. Project visibility and Product membership remain server-authoritative. |
| R-13 | MINOR | **FIX — consistency corrections required** | Use PR #7 (not PR #6); use exact wire field `client_submission_id` (one idempotency identifier, not two); type Execution status as queued/running/completed/failed/cancelled while acknowledging no read endpoint; distinguish Task/Run execution route blobs from Goal-chat execution read; use one pinned source manifest per artifact. | Re-pin refs before independent review; PR #7 is still unmerged and its current head may move. |
| R-14 | MINOR | **FIX — runtime host and atomic switch specified** | Host Goal-chat runtime state above route-level page components, keyed by GoalChat ID; retain in-flight submission correlation across Subject route/view changes while not persisting sensitive payloads. Subject switch fetches chat/subject/message/workspace/handoff snapshot together and commits only when all required reads succeed; on failure keep prior coherent snapshot and show error. Sequence is server authority; late reply updates original Subject cache only. Refresh reconstructs durable data and returns in-flight state to unknown unless the server exposes it. | OD-03=A requires this host to preserve the persistent Project-bound Chat across Shell route changes; exact cache/state library remains an architecture choice. |
| R-15 | NOTE | **OWNER DECISION B — CONNECTED ALPHA GATE / BACKEND TASK REQUIRED** | Goal-chat write paths have no audit rows in the pinned backend module. The Goal-chat contract enumerates all source-derived mutating routes as a provisional inventory. Before any relevant protected write is enabled in Connected Alpha, the separate backend audit task must classify the complete mutation inventory (including newly discovered routes), resolve Product-scoped actor/target ownership, define actor, operation/target, outcome, timestamp, correlation ID, retention and query semantics, and provide independently reviewed, queryable/verifiable evidence. Frontend must never equate request success with audit success. | Separate backend task remains uncreated and unauthorized by this Task. No protected-write inventory is yet accepted; treat relevant protected writes as blocked until the inventory and audit evidence pass independent review. |
| R-16 | NOTE | **FIX — optional capability clarified** | Vditor is optional under TB-016; no reuse obligation. If used, distinguish trusted editable documents from untrusted LLM Markdown read-only rendering; sanitize/render untrusted content with a safe renderer and no arbitrary HTML execution. Record the catalog lookup and reason if not reused. Assess asset self-hosting/CSP; avoid default unpkg at runtime. Distribution of private `@idevance/http` / `@idevance/contracts` packages must be verified for React CI. | Package distribution and supply-chain approach are implementation dispatch checks, not decided here. |
| R-17 | NOTE | **FIX — security note added** | Existing global audit SSE accepts `access_token` as a query parameter on that route only. It is not Goal-chat generation streaming and React must not use it for that purpose. Never place tokens in ordinary app URLs, logs, telemetry or copied links. | If audit SSE is ever consumed, a separate security review is required. |
| R-18 | NOTE | **FIX — inherited review handoffs recorded** | Carry forward DEV-REVIEW-144 NOTE-3 (Product-scoped read visibility predicate vs Product member expectations must be reconciled) and NOTE-4 (fixed first-100 item assumption is not a complete dataset); carry DEV-REVIEW-145 MINOR-1 via R-09. Do not solve permission differences in the client. | Recheck source predicate and pagination behavior before implementing Product-wide views. |
| R-19 | NOTE | **FIX — parallel-app handoff defined with limitation** | For read-only React Global Interventions, the reply action opens the existing Vue Project intervention deep link with stable Project ID. Include an interaction-specific reference only if the existing Vue route/API contract already supports that exact parameter; do not invent a query parameter. Otherwise open the Project intervention list and let the existing UI resolve the item. No reply form is faked in React. Preserve React source route for browser back; do not put credentials in the link. The verified route family is `/project/execution/intervention?project_id=:projectId`. | Whether the two apps share origin/session is not decided; this depends on OD-02. User may need to authenticate in the target app. |
| R-20 | MINOR | **FIX — Human Gate language narrowed** | Legacy InteractionEnvelope writeback is not a Human Gate action and is not protected by the unified human-decision channel gate. It records an interaction, but `recorded ≠ business effect`. React Goal-chat does not consume this legacy writeback path. Never present its status as formal approval or business state. | Backend gap is recorded; whether to fix it is an Owner decision. Keep separate from OD-04 (Goal-chat audit gap) unless Owner explicitly connects them. |

## R-07 — telemetry and diagnostics design proposal

Allowed diagnostic dimensions:
- application version / build SHA;
- route template (never raw sensitive query values);
- feature name and operation name;
- request/correlation ID;
- HTTP status / normalized error category;
- duration, retry count and client connectivity phase.

Forbidden telemetry:
- access/refresh tokens, cookies, credentials;
- Goal-chat message content, prompts, raw metadata, structured envelope JSON, Output body, attachments;
- tool-call arguments/results and arbitrary user-entered text;
- raw query strings that may contain identifiers or credentials;
- full request/response bodies by default.

Error boundary:
1. Catch rendering errors at route/feature boundaries.
2. Normalize API failures in the HTTP adapter without rewriting business semantics.
3. Show a stable user message and correlation reference; keep detailed stack trace in protected diagnostics only.
4. Do not claim a write succeeded when the outcome is unknown.
5. Standalone mode has no remote telemetry or Connected data cache.

## R-09 — Human Attention client contract

Product and tenant endpoints remain distinct. A presentation layer may merge duplicate waiting/interaction projections only according to the accepted source-key rules. The client must not create a new business status.

- Snapshot time: show `generated_at`.
- Coverage: show cursor continuation and `truncated`; never imply a truncated result is complete.
- Deadline: when `deadline_at` exists, derive display from `deadline_at - generated_at`; update visual remaining time from client clock but retain the server snapshot as source. No `deadline_at` means no countdown.
- Expiry: derive expired/overdue display from the contract rule; do not change the backend item state.
- Approval: visible item can still return 403. On 403 remove/disable action affordance, refresh authoritative item state, preserve explanation and do not retry automatically.
- Global Interventions is tenant scope; Product Harness Inbox is Product scope; Notifications is separate.

## R-10 — API adapter and error mapping

There is no generated AI-PM DTO source for these endpoints. A feature adapter owns its manually authored request/response types until the protocol registry and generator are updated. Each type must cite endpoint, source file and source SHA. Runtime validation is required for untrusted payloads; compile-time TypeScript types alone are insufficient.

Do not assume all APIs return the same success/error envelope. Normalize at adapter boundary into a small UI error union (unauthorized, forbidden/not-found masked, conflict, validation, unavailable, unknown) while retaining HTTP status and safe message. Raw backend strings are not shown verbatim without mapping.

## R-14 — Goal-chat state host

The Goal-chat runtime host is keyed by GoalChat ID and mounted above the route-level Goal-chat workbench. Per-subject view snapshots are keyed by Subject ID. A Subject switch stages a complete next snapshot, then swaps all visible state in one commit. If any required read fails, the prior complete snapshot remains visible with an error notice; the UI never mixes new Subject header with old messages or workspace. In-flight work remains correlated to the original Subject and may update only that Subject's cache.

## R-19 — cross-application handoff

During parallel operation, React may surface the global Interventions list but must not imply that its reply workflow exists if it is not implemented. The reply/open action transfers to the Vue deep link fixed by D26-1. The deployment base URL is configuration, not a hardcoded origin. The verified target is the Project intervention route with `project_id`; an interaction-specific query parameter is not assumed unless confirmed in the existing route contract. Authentication remains the target app's responsibility. No token or message body is embedded in the URL.

## Closure rule

Only an independent reviewer against a pinned commit may confirm that a finding is closed. This matrix is not a reviewer verdict. R-02, R-04, R-05 and R-15 must be represented according to the recorded Owner decisions OD-01=A, OD-02=A, OD-03=A and OD-04=B. The decisions settle product direction, not implementation or evidence gates.


## Owner decision synchronization — OD-01…OD-04

- R-02 / OD-01=A: REST-first Alpha conditional polling and neutral unknown-state behavior as recorded; not implementation authorization.
- R-04 / OD-02=A: existing Bearer/IAM refresh compatibility direction; mandatory security, lifecycle, deployment and private SDK/CI verification remain open gates.
- R-05 / OD-03=A: retain V1 Shell with persistent Project-bound AI Chat; revise DEV-TASK-166 V0.2; preserve full Vue-to-React migration direction.
- R-15 / OD-04=B: backend audit model and queryable/verifiable evidence are prerequisites before relevant protected Goal-chat writes are opened in Connected Alpha; create a separate backend task through governance. No backend implementation is authorized here.


## CR-03 / OD-02 security-session gate

The detailed security/session design is explicitly deferred to a separately authorized security/integration task. OD-02=A remains the Bearer/IAM compatibility direction only; it is not approval of localStorage or any credential-storage mechanism. The task must provide the evidence package and objective tests listed in [React Frontend Architecture §5.1](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.2.md): XSS controls/CSP and safe rendering; access/refresh lifecycle and concurrency; logout and tenant-switch cleanup; exact React/Vue origin/path topology and cross-app handoff behavior; private SDK/CI registry access; and browser/integration test evidence. Connected authentication and cross-app continuity remain blocked until independent security acceptance.

## CR-02 / Subject suggestion semantics

The wire field still admits `create | fork`, but the pinned backend only exposes `fork_subject` on `POST /v1/pm/goal-chats/{goal_chat_id}/subjects`, requiring `parent_subject_id` and `fork_message_id`. `fork` is actionable only after resolving a server-visible parent-lineage message sequence to its actual ID and obtaining explicit user confirmation. `create` is unsupported for an existing Goal-chat; the UI must present a non-actionable clarification and must not invent a create route or remap it to fork. Root Subject creation remains part of Goal-chat initialization.
