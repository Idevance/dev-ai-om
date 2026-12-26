# AI Interaction Runtime Design V0.1

- Task: DEV-TASK-165
- Status: **DESIGN CANDIDATE / INTERNAL COORDINATOR DRAFT**
- Independent review: NOT RUN
- Owner acceptance: PENDING
- Date: 2026-12-26

## 1. Runtime boundary

The AI Interaction Runtime is a frontend application capability, not an AI model host and not a tool execution engine.

It owns:
- normalized client projections of Goal-chat messages and execution references;
- local submission lifecycle and retry identity;
- per-Goal-chat/Subject presentation context;
- parsing and rendering of the backend eight Response Envelope kinds;
- recovery orchestration using verified backend read operations;
- UI-facing errors and diagnostics.

It does not own:
- model/provider execution;
- tool authorization or tool execution;
- formal Goal/Subject/Output/Task state;
- identity, permissions, approvals or audit truth;
- an invented streaming transport.

## 2. Current backend facts and transport gate

At Idevance/ai-pm master@0c4157dfd75345ffd0945e98ca2953529497b68:

- Goal-chat has a distinct REST domain and exact OwnerScope checks.
- Message history is read by Subject with an after_sequence cursor.
- User message submission is idempotent: first submission returns 201; same-key replay returns 200 and the same message/execution; key reuse with different payload is a conflict.
- Submission returns message + execution reference.
- Goal-chat router does not expose a generation SSE/WebSocket subscription route.
- AI-PM has GET /v1/pm/events/stream for an audit event stream; this is not a Goal-chat generation stream and must not be repurposed.
- GoalChat lifecycle cancel is not cancellation of one model generation.

Therefore V1 runtime must not display token streaming, tool execution progress, or a per-generation Cancel action until a corresponding backend contract is verified.

## 3. Normalized runtime model

Use a transport-neutral, versioned application model. The following is a conceptual shape, not a duplicate backend DTO:

    type RuntimePhase =
      | "idle"
      | "submitting"
      | "accepted"
      | "awaiting-execution-read"
      | "completed"
      | "failed"
      | "unknown";

    type SubmissionRef = {
      goalChatId: string;
      subjectId: string;
      clientRequestId: string;
      idempotencyKey: string;
    };

    type RuntimeNotice =
      | { kind: "message-accepted"; messageId: string; sequence?: number }
      | { kind: "execution-reference"; executionRef: string }
      | { kind: "execution-snapshot"; snapshot: unknown }
      | { kind: "transport-unavailable"; retryable: boolean }
      | { kind: "protocol-unsupported"; version?: string };

The application model must distinguish:
- **Server facts**: message identity/sequence, Subject lineage, execution snapshot, Envelope.
- **Client facts**: submit-in-flight, request correlation, last successful refresh, local transport error.
- **Unknown facts**: any state not returned by the server; show status unavailable/refreshing, never infer completion.

Do not persist access tokens or sensitive runtime payloads in local storage.

## 4. State machine and event ordering

### 4.1 Submission

1. User presses Send; client validates non-empty input and binds the current GoalChat + Subject context.
2. Generate one idempotency key for this logical submission.
3. Enter local submitting; prevent accidental duplicate click.
4. POST to the verified Goal-chat message endpoint.
5. On 201, record returned Message and Execution reference.
6. On 200 replay, reconcile to the returned existing Message and Execution; do not duplicate the timeline item.
7. On idempotency conflict, preserve draft and show conflict; do not silently generate a new key and resubmit.
8. On timeout/connection loss with unknown server outcome, retry only with the same idempotency key and identical payload.
9. On other errors, map the backend error at the adapter boundary and preserve user input.

### 4.2 Ordering and Subject isolation

- Message ordering is based on backend sequence, not client arrival time.
- after_sequence is a pagination cursor, not an authorization token.
- Every cache key and runtime instance is scoped by GoalChat ID and selected Subject ID.
- Server-side Subject lineage is authoritative. Client must not load sibling Subject messages and filter them locally.
- A late response is applied only if its GoalChat/Subject/request correlation still matches the originating operation. It may still update the originating Subject cache if the server confirms it belongs there; it must not replace the currently selected Subject.
- Execution keeps the original SourceSubjectId/context even if the user switches Subject after submission.

### 4.3 Refresh and reconnect

Until a dedicated event stream exists:
- on route entry or browser resume, reload the current Subject message page using the server cursor;
- reload any verified execution read model;
- do not replay a non-idempotent write as a recovery action;
- if execution read is unavailable, retain the reference and display an honest pending/unknown state;
- do not poll an invented endpoint.

When the backend later defines a stream, it must specify event identity, sequence, ordering, replay cursor, retention, heartbeat, authorization, reconnect, duplicate delivery and snapshot reconciliation before the UI adopts it.

## 5. Tool Calling

The frontend is a **viewer of server-owned tool activity**, not the tool dispatcher.

- Tool call presentation must originate from a trusted backend message/event contract.
- The UI may show tool name, status, summary and result only when those fields are provided by the server.
- The UI must never execute a tool because a message body or Envelope contains tool-call-like text.
- No provider-specific tool schema is exposed as a frontend command registry.
- If a future browser-originated tool/action is required, it needs a separate approved API/protocol, authorization gate, idempotency semantics and audit behavior.

## 6. Response Envelope renderer

Envelope is stored in message metadata under envelope; it is message-scoped, not thread-scoped.

The renderer must account for all eight backend kinds:

| Kind | Presentation responsibility |
|---|---|
| informational | Markdown content |
| recommendation | Summary, explanation, benefits and risks |
| proposal | Proposal type, changes, impact, related references, version |
| question | Group title and non-empty questions |
| decision | Background, impact and non-empty options |
| artifact | Artifact type, Markdown content and version |
| action-request | Action, target, impact, permission, risk level and statement |
| execution-result | Agent, task reference, execution state, summary, changed files and logs |

Rules:
- Envelope is display metadata, not a command protocol or permission grant.
- Validate the exact required shape before selecting a typed renderer.
- Unknown type, unknown status, malformed object or missing required fields → safe plain-text fallback or explicit unsupported notice.
- Never invent omitted payload fields or silently render an incomplete card as complete.
- Artifact is a first-class eighth type; do not omit it.
- Envelope status words are presentation lifecycle labels, not a replacement for Task/Run/approval state.
- Keep server-owned business status and UI card status visibly distinct.

## 7. Human Gate

A rendered proposal/decision/action-request card does not grant permission.

- Formal approval/rejection/deferral must call the exact backend operation with the current authenticated principal.
- The backend evaluates current role, OwnerScope, tenant and object state.
- For Human Attention, visibility does not imply reply authorization. Approval responses may require Project Lead/authorized Approver and may return 403.
- Preserve idempotency keys and server receipt/result.
- AI cannot approve its own protected proposal.
- UI must not optimistically show an approved/accepted business state before server confirmation.
- A failed/unknown write outcome must be shown as pending/unknown until reconciled; do not fabricate success.

## 8. Concurrency and multiple active operations

- Track operations independently by stable request/execution reference.
- One message submit does not block reading older messages or navigating away.
- Disable duplicate submission for the same pending draft, not the entire Goal-chat workspace.
- Multiple tool/execution items, when supported by the server, appear as separate activity records; do not serialize unrelated server operations into one fake progress bar.
- A route switch changes the selected view context, not the identity of in-flight work.
- A completed/failed late operation updates its original Subject cache and history, not the newly selected Subject visible workspace.

## 9. Cancellation

No per-generation cancellation control is approved by current backend evidence.

- GoalChat lifecycle cancel is a separate domain action.
- Do not label it Stop generating.
- Do not abort a browser fetch and imply the backend execution was cancelled.
- If the user navigates away, the client may stop waiting locally, but the server operation remains unknown/in-flight until a verified read confirms its state.
- Add a generation-cancel UI only after the backend defines operation identity, cancellation authorization, race behavior and terminal result.

## 10. Error and unknown-version behavior

| Condition | Runtime behavior |
|---|---|
| validation | Keep draft; identify input problem |
| unauthenticated | Invoke approved session-expiry flow |
| forbidden / not found | Respect backend response; do not probe alternate IDs |
| conflict | Preserve draft and show reconciliation action |
| timeout / network loss | Outcome may be unknown; retry only with same idempotency key |
| service unavailable | Keep current history and show retryable status |
| malformed Envelope | Plain-text fallback; no card action |
| unknown event/version | Quarantine as unsupported display data; no state transition |
| duplicate event | Deduplicate by server event/message identity |
| out-of-order event | Hold/reconcile by sequence or refetch snapshot; never overwrite newer state |

## 11. Required backend/API follow-up before live AI experience

1. Execution read endpoint keyed by the returned execution reference, including lifecycle state and result/error projection.
2. Polling or event subscription contract for Goal-chat generation/execution updates.
3. Per-generation cancellation semantics distinct from GoalChat lifecycle cancel.
4. Explicit message/Execution correlation, sequence and late-event reconciliation rules.
5. Tool activity event schema and provenance.
6. Backend-owned machine-readable Envelope schema or contract fixtures consumable by the frontend.
7. Clarify whether user messages can be appended while another generation is active and how concurrent generation order is represented.

Until these exist, React may build the shell, history/REST UI and honest disconnected states, but must not simulate real-time model output.

---
This runtime design is a candidate, not a backend contract or implementation authorization.
