# AI Interaction Runtime Design V0.2

- Task: DEV-TASK-169
- Date: 2026-12-26
- Status: **DESIGN CANDIDATE / targeted remediation of R-01, R-14 and R-20; OD-01 decided A by Owner on 2026-12-26**
- Backend baseline: `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7`
- Goal-chat parser: `orchestration.rs@7d92b21de74d0e27d759d36ab651e01a44b93f5b`
- Related: [Goal-chat Structured Response Contract V0.2](GOAL-CHAT-STRUCTURED-RESPONSE-CONTRACT-V0.2.md); [Owner Decision Record](../DEV-TASK-165/OWNER-DECISION-RECORD-V0.1.md)

## 1. Runtime boundary

The frontend runtime owns client projections, request correlation, local submit state, Subject-scoped presentation snapshots, safe structured response projection and recovery orchestration over verified reads.

It does not own model execution, tool authorization/execution, formal domain state, identity, permission, approval, audit truth or a fabricated streaming transport.

## 2. Verified Goal-chat transport facts

- Goal-chat uses REST.
- User message submission returns a message and an execution reference.
- Same `client_submission_id` replay returns the same logical submission; do not create a second local timeline entry.
- The Goal-chat router has no generation SSE/WebSocket route and no per-generation cancellation endpoint.
- `TeamReplyModel::complete` returns a complete String; there is no token stream in this backend path.
- The global audit SSE is a separate audit feed, not a Goal-chat event stream. It accepts `access_token` as a query parameter on that SSE path only; React must not repurpose it and must never put credentials in ordinary URLs.
- Goal-chat lifecycle cancel affects the Goal-chat aggregate and is not a Stop Generating action.

## 3. Runtime host and state ownership (R-14)

Mount a Goal-chat runtime host above route-level Goal-chat workbench components. It is keyed by GoalChat ID and owns:
- submission correlation for each logical user message;
- local submitting / accepted / unknown state;
- per-Subject server snapshots and cache invalidation;
- request generation counters to reject stale responses;
- last successful refresh and non-sensitive UI notices.

The URL determines the selected GoalChat and Subject. Runtime state must not override URL context.

### Atomic Subject switch

1. Keep the current coherent snapshot visible while loading.
2. Fetch GoalChat, Subject list, visible message page, Workspace and Handoffs for the target Subject.
3. Commit the complete snapshot atomically only when all required reads succeed.
4. If any required read fails, retain the old coherent snapshot and show a switch/read error; do not mix target Subject header with previous Subject messages or Workspace.
5. Late responses update the originating Subject cache only. They cannot replace the currently selected Subject.
6. A route switch does not cancel server execution or change its SourceSubjectId.
7. Refresh reconstructs durable server data. If the server does not expose the active execution state, the client returns to an explicit unknown/waiting state rather than inferring running or failed.

## 4. Submission model

The only wire idempotency field is `client_submission_id`. Do not invent a second `idempotencyKey` field.

1. Bind submission to the current GoalChat ID and Subject ID.
2. Generate one client submission ID for this logical payload.
3. Enter local submitting.
4. POST to the verified message endpoint.
5. On 201 or idempotent 200, reconcile to the returned server Message + Execution reference.
6. On network timeout with unknown outcome, retry only with the same ID and identical payload.
7. On conflict, preserve the draft. The current backend returns the same `goal_chat_conflict` string for more than one conflict cause; the client must not claim it knows which cause occurred unless another verified server fact disambiguates it.
8. Never optimistically display Goal confirmation, Output retention, Subject creation or other domain state before server response.

## 5. Goal-chat structured response projection

The Goal-chat renderer consumes only `message.metadata.goal_chat_envelope`, validated at runtime. It renders `message.content` as the primary team reply and then renders only valid Goal proposals, Subject suggestions and Output drafts. It never assumes the eight legacy InteractionEnvelope kinds are present.

See the dedicated [Goal-chat Structured Response Contract V0.2](GOAL-CHAT-STRUCTURED-RESPONSE-CONTRACT-V0.2.md) for exact fields, backend persistence, route mappings, trust rules and known gaps.

## 6. Human Gate and action safety

- Goal creation and Goal confirmation are separate explicit user actions.
- Subject suggestion is not Subject creation. `action=fork` is actionable only when the server-returned visible message sequence resolves to a real `fork_message_id` in the selected parent Subject lineage and the user explicitly confirms; `action=create` is unsupported by the current API for an existing Goal-chat and must render as non-actionable clarification. Never map create to fork or synthesize lineage. A successful fork is followed by a separate user-controlled switch.
- Output draft is not persisted Output; retention requires explicit user intent and server confirmation.
- Tool-call-like text or structured metadata never authorizes tool execution.
- Human Gate guarantees apply only to backend endpoints that actually call the unified human-decision channel gate and to Goal-chat endpoints with their verified active-human/OwnerScope checks. Do not generalize this to all write endpoints.
- Legacy eight-kind Envelope interaction writeback is not a Human Gate action. Its record does not apply a business effect (`recorded ≠ business effect`); do not render its status as formal approval.
- Goal-chat audit rows are absent in the current backend path; do not claim actions are audited. OD-04=B makes backend audit capability and queryable, verifiable evidence a prerequisite before relevant protected writes are opened in Connected Alpha. The separate backend audit task must classify the full source-derived mutation inventory in the Goal-chat contract, resolve Product-scoped ownership, and independently validate the audit model/query evidence before any relevant protected write is enabled. No backend task is created or implementation authorized here.

## 7. Alpha runtime limitations — Owner decision OD-01 = A (R-02)

The independent review identified unresolved Alpha behavior:
- whether to poll the existing Subject message read endpoint for a subsequent `team_reply`;
- failure invisibility because terminal execution failure does not create a message row;
- same-Subject serialization and the overloaded `goal_chat_conflict` response;
- in-flight state loss after refresh because no dedicated execution read endpoint is exposed to the client;
- worker execution loop is disabled by default unless configured.

The existing Vue UI polls the message read endpoint every 2500ms while a submission is waiting and treats a server-returned `team_reply` with a sequence after the submitted user message as completion evidence. This is a verified existing implementation pattern, not a React decision.

**Owner decision recorded: A — accept REST-first Alpha degradation and use conditional polling of the existing message read endpoint.** The accepted behavior is: 2500ms initial polling interval; pause while the page is hidden; back off on polling failures; treat a subsequent server-returned `team_reply` as completion evidence; use a neutral unknown/waiting state when failure or refresh leaves the outcome unknown; disable another send while the same Subject has an in-flight submission; verify the execution worker is enabled before Connected Alpha is opened. Do not infer success or failure, and do not invent an execution-status API. This decision is recorded in [Owner Decision Record](../DEV-TASK-165/OWNER-DECISION-RECORD-V0.1.md); it is not implementation, deployment or release authorization.

## 8. Required backend/API follow-ups

- Execution read endpoint for the returned execution ID and lifecycle/error projection (D19-2).
- A safe way to distinguish terminal execution failure from a long-running wait.
- Explicit Root Subject visible-title confirmation persistence, if HCI-01 requires a separate confirmation fact (R-08).
- Machine-readable versioned Goal-chat structured response schema or shared fixtures; current message metadata is unversioned and only partially parsed.
- Goal-chat audit representation for protected writes (R-15; OD-04=B; Connected Alpha gate and separate backend task required).
- Per-generation cancellation and tool activity contracts only if later product scope requires them.

## 9. Acceptance checklist

- [ ] Runtime uses Goal-chat envelope, not legacy InteractionEnvelope.
- [ ] Structured fields are runtime-validated and untrusted.
- [ ] GoalChat-keyed host owns in-flight local state above route page components.
- [ ] Subject switch is atomic; late replies remain scoped to their originating Subject.
- [ ] `client_submission_id` is the only client idempotency identifier.
- [ ] Human Gate claims are limited to verified gated endpoints.
- [x] R-02/OD-01 follows the Owner's recorded A decision; runtime behavior remains subject to design review and separate implementation authorization.
- [x] R-15/OD-04 reflects Owner decision B: no protected Goal-chat write is opened in Connected Alpha until backend audit capability and verifiable query evidence pass independent review; no audit guarantee is fabricated.

Independent review: pending.


## 9. Owner decision synchronization — OD-02 / OD-03 / OD-04

- **OD-02=A:** runtime design assumes compatibility with the existing Bearer access/refresh and IAM refresh model only as a design direction. It must not imply security acceptance. XSS mitigations, token lifecycle, logout and tenant-switch clearing, cross-app session behavior, deployment topology and private SDK/CI access require verification before Connected use.
- **OD-03=A:** the accepted V1 Shell includes a persistent Project-bound AI Chat region. The Goal-chat runtime host must preserve the required cross-route continuity within that Shell; DEV-TASK-166 V0.2 must be revised and independently UX-reviewed. The Vue application remains a migration source, not the future Shell.
- **OD-04=B:** current Goal-chat write paths lack audit evidence. Backend audit model and a queryable, verifiable audit surface are mandatory before relevant protected writes are enabled in Connected Alpha. Define actor, target/ownership, outcome, timestamp, correlation IDs, retention and query semantics; explicitly resolve Product-scoped ownership. This requires a separate backend task and is not implementation authorization.
