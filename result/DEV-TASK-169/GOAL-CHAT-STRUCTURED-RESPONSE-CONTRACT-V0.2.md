# Goal-chat Structured Response Contract V0.2

- Task: DEV-TASK-169
- Date: 2026-12-26
- Status: **DESIGN CANDIDATE / grounded in current backend source; independent review pending**
- Source: `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7`
- Parser blob: `crates/pm-application/src/goal_chat/orchestration.rs@7d92b21de74d0e27d759d36ab651e01a44b93f5b`
- Route source: `apps/pm-api/src/pm_goal_chat.rs` at the same commit
- Related UX: HCI-01 Goal-chat UI V1.0; React UX V0.2 (candidate, not accepted)

## 1. Contract separation — mandatory

React must distinguish these two unrelated structures:

| Contract | Domain | Storage | React Goal-chat use |
|---|---|---|---|
| Goal-chat team response | `goal_chat.message` | `message.metadata.goal_chat_envelope` | **Primary Goal-chat structured response** |
| Legacy AI Conversation InteractionEnvelope | `ai.conversation_message` | `message.metadata.envelope` | Not a Goal-chat contract; only relevant if a separately scoped legacy AI Conversation feature is explicitly retained |

The eight legacy types (informational, recommendation, proposal, question, decision, artifact, action-request, execution-result) do not describe the Goal-chat JSON shape. No shared wire parser, DTO, or renderer discriminator may assume that `metadata.envelope` exists on Goal-chat messages.

## 2. Backend-produced message projection

The Goal-chat orchestrator asks the model for a JSON object with the following conceptual fields. The backend currently does **not** expose a machine-readable schema version or generated DTO for this object. The following is therefore a source-derived, unversioned observed shape, not a claim that the backend enforces every field:

| Field | Observed shape | Persisted in `metadata.goal_chat_envelope`? | Meaning |
|---|---|---:|---|
| `reply` | string (may be empty for discovery path) | No — becomes `message.content` | Team's user-facing Markdown reply |
| `goal_proposals` | array of nullable Goal fields | Yes | Non-authoritative Goal suggestions |
| `subject_suggestions` | array of `action`, `title`, optional fork sequence, `reason` | Yes | Suggested Subject creation/fork; never auto-create |
| `output_drafts` | array of title/content/maturity/source IDs | Yes | Draft Output suggestions |
| `discovery_query` | null or string | Yes when present | Server-controlled Output discovery request |
| `retain_action` | null or retention request | **No** | Parsed and executed server-side after explicit user intent; not a client action card |
| `workspace_digest` | null or working-cognition object | **No** | Persisted as Subject cognition state, not message metadata |

The finalizer stores `message.content = reply` and `message.metadata = {"goal_chat_envelope": structured}`. The parser removes `reply`, `retain_action`, and `workspace_digest` from the structured object; `discovery_query` remains among structured keys. The client reads Subject workspace/cognition from the dedicated REST read surface rather than expecting `workspace_digest` in the message.

## 3. Trust boundary and validation

The LLM response is untrusted input. The current backend parser verifies only that the response is a JSON object containing a string `reply`; it does not fully validate all structured subfields before storing the remaining object in message metadata. The React adapter must not treat TypeScript interfaces as runtime validation.

### Client projection rules

1. Always render the server-returned `message.content` as the primary reply using the established safe Markdown renderer.
2. Parse `metadata.goal_chat_envelope` only when it is a plain object. Never parse JSON embedded in `message.content` as a structured action.
3. Validate each known collection at runtime at the API boundary (e.g. Zod schema or equivalent narrow validators). Validate field types, array bounds, UUID string format where IDs are expected, allowed enum values and required non-empty fields before constructing a typed view model.
4. A malformed collection is suppressed as a structured card and produces a non-blocking unsupported-content notice; the ordinary reply remains visible. Do not guess missing values or silently complete partial cards.
5. Unknown keys and unknown enum values are ignored for action purposes. They may be recorded in a bounded diagnostic counter, but raw payloads must not be sent to telemetry.
6. The current wire object is unversioned. Do not invent a `schemaVersion` field or infer a version from deployment date. Keep an internal adapter revision label (e.g. `goal-chat-envelope-adapter-v0.2`) separate from wire data. A future explicit backend version requires a protocol change and independent review.
7. No structured field grants permission, changes domain state, or triggers a tool. Every state transition uses the existing backend REST operation and its response.

## 4. Typed client view model (conceptual, not a backend DTO)

```ts
type GoalProposalView = {
  title: string | null;
  description: string | null;
  background: string | null;
  expectedOutcome: string | null;
};

type SubjectSuggestionWire = {
  action: "create" | "fork";
  title: string;
  fork_message_sequence: number | null;
  reason: string;
};

type SubjectSuggestionView =
  | {
      kind: "fork";
      title: string;
      parentSubjectId: string;
      forkMessageId: string;
      forkMessageSequence: number;
      reason: string;
    }
  | {
      kind: "unsupported_create";
      title: string;
      reason: string;
      explanation: "No generic child-Subject create route exists for an existing Goal-chat.";
    };

type OutputDraftView = {
  title: string;
  content: string;
  maturity: "draft" | "confirmed";
  sourceMessageIds: string[];
};

type GoalChatEnvelopeView = {
  goalProposals: GoalProposalView[];
  subjectSuggestions: SubjectSuggestionView[];
  outputDrafts: OutputDraftView[];
  discoveryQuery?: string;
};
```

SubjectSuggestionWire is the untrusted wire shape. The client view model deliberately does not expose an actionable create operation: map create to unsupported_create; map fork to kind=fork only after resolving the owning parent Subject and a unique server-returned message ID for fork_message_sequence within that parent's visible lineage. A missing, ambiguous or out-of-lineage anchor remains non-actionable. This is a validated client projection, not a duplicate source-of-truth DTO. Optional backend fields remain optional until verified; absent collections project to empty arrays for display only.

## 5. Human-confirmed actions and real routes

The current Goal-chat router exposes these relevant routes:

| User-visible intent | Backend operation | UI rule |
|---|---|---|
| Create Goal from a suggestion | `POST /v1/pm/goal-chats/{goal_chat_id}/goals` | Show draft; only explicit user action creates it |
| Confirm Goal | `POST /v1/pm/goal-chats/{goal_chat_id}/goals/{goal_id}/confirm` | Separate explicit confirmation; ordinary chat acknowledgement is not confirmation |
| Edit Goal | `PUT /v1/pm/goal-chats/{goal_chat_id}/goals/{goal_id}` | Edit is a domain write; server returns updated revision/status |
| Fork Subject | `POST /v1/pm/goal-chats/{goal_chat_id}/subjects` | This route invokes `fork_subject` only; request requires `parent_subject_id` and `fork_message_id`. It is not a generic create route. |
| Select Subject | `POST /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/select` | Only after user chooses to switch; creation must not auto-switch |
| Create Output | `POST /v1/pm/goal-chats/{goal_chat_id}/outputs` | Draft suggestion alone does not persist an Output |
| Retain Output | `POST /v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}/retain` | Explicit retention action; retained status only after server confirmation |
| Read current Subject Workspace | `GET /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/workspace` | Server is authority for Goals and retained Outputs |
| Read Subject cognition | `GET /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/cognition` | Do not reconstruct from message metadata |

### Important backend behavior

- The model's `retain_action` is a special server-side instruction accepted only when the latest user message explicitly expresses retention intent; it is not a client-visible authorization token.
- Subject suggestions are suggestions only. The wire shape currently permits `action: create | fork`, but the available API does not support both actions: (a) `fork` may be offered only when the selected parent Subject and `fork_message_sequence` resolve to one actual, server-returned message ID visible in that parent's lineage; the UI must not synthesize `fork_message_id`; it then requires explicit user confirmation before calling `fork_subject`; (b) `create` is unsupported for an existing Goal-chat because no generic child-Subject create route exists. Root Subject creation occurs only during `POST /v1/pm/goal-chats` initialization. Render a non-actionable unsupported/clarification state for `create`; do not remap it to `fork`, create locally, or fabricate lineage. After a successful fork, offer a separate explicit Subject switch; never auto-switch.
- Goal proposal creation and Goal confirmation are separate actions.
- Output draft creation and Output retention are separate actions.
- The Root Subject is created as part of Goal-chat initialization. The current router has no dedicated REST endpoint to persist a user confirmation of the Root Subject's visible title/description. HCI-01's Goal Header transition must therefore use the actual confirmed Goal/read model trigger already used by the Vue UI, or remain a tracked backend gap; the React client must not invent local-only confirmation persistence. See R-08 and DEV-决策-019.
- Goal-chat write operations currently have no audit row in the Goal-chat module. The UI must not display an audited badge or claim an audit record exists. **OD-04=B is decided**: backend audit capability and queryable, verifiable evidence are prerequisites before relevant protected writes are opened in Connected Alpha. A separate backend task must produce and independently validate the final protected-write inventory before any such write is enabled; the current provisional route inventory is recorded below. This document does not create or authorize that backend task.

## 5.1 OD-04 protected-write gate and provisional route inventory

The pinned backend router `apps/pm-api/src/pm_goal_chat.rs` at `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7` exposes the following mutating Goal-chat routes. This is a **source-derived provisional inventory**, not a claim that every route has already been classified as a protected write:

- `POST /v1/pm/goal-chats` — create Goal-chat / initialization (Root Subject is initialized as part of this operation).
- `POST /v1/pm/goal-chats/{goal_chat_id}/subjects` — fork Subject (`fork_subject`).
- `POST /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/select` — select current Subject.
- `POST /v1/pm/goal-chats/{goal_chat_id}/goals` — create Goal.
- `PUT /v1/pm/goal-chats/{goal_chat_id}/goals/{goal_id}` — update Goal.
- `POST /v1/pm/goal-chats/{goal_chat_id}/goals/{goal_id}/confirm` — confirm Goal.
- `POST /v1/pm/goal-chats/{goal_chat_id}/outputs` — create Output.
- `PUT /v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}` — update Output.
- `POST /v1/pm/goal-chats/{goal_chat_id}/outputs/{output_id}/retain` — retain Output.
- `POST /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects/activate` — activate Domain Object.
- `POST /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects/deactivate` — deactivate Domain Object.
- `POST /v1/pm/goal-chats/{goal_chat_id}/subjects/{subject_id}/cognition/refresh` — request cognition refresh.
- `POST /v1/pm/goal-chats/{goal_chat_id}/complete` and `POST /v1/pm/goal-chats/{goal_chat_id}/cancel` — lifecycle transitions.
- `POST /v1/pm/goal-chats/{goal_chat_id}/handoffs` — create Handoff.
- `POST /v1/pm/goal-chats/{goal_chat_id}/handoffs/{handoff_id}/mark-submitted` — mark Handoff submitted.
- `POST /v1/pm/goal-chats/{goal_chat_id}/messages` — append message / initiate team execution.

**Connected Alpha rule:** no relevant protected Goal-chat write may be enabled until the separate backend audit task (1) classifies this complete mutation inventory, including any additional routes discovered at its own pinned baseline; (2) identifies which operations are protected and their audit ownership; (3) defines Product-scoped ownership; and (4) supplies independently reviewed, queryable and verifiable audit evidence. The required evidence includes actor, operation/target, owner scope, outcome, timestamp, correlation identifiers, retention policy and query semantics. Until that gate passes, the frontend must not claim that a write is audited, and a successful HTTP response is not audit evidence.

## 6. Legacy eight-kind envelope: explicit exclusion

The legacy InteractionEnvelope's eight kinds and payload schemas remain valid only in their own AI Conversation domain. If a later product decision requires React to host that legacy feature, it must have a separately scoped adapter and renderer, keyed to that domain's `metadata.envelope` contract. It must not be imported into Goal-chat's `GoalChatEnvelopeView`.

R-20 boundary:
- Legacy envelope accept/reject/defer/decision writeback is not a Human Gate action.
- That endpoint does not apply the unified human-decision channel gate; `recorded ≠ business effect`.
- Do not present a recorded envelope interaction as formal human approval or a business-state transition.
- Whether that backend gap needs remediation remains outside this Task and is not decided here.

## 7. Acceptance / review checklist

- [ ] Goal-chat and legacy envelope domains are distinct in all runtime and architecture documents.
- [ ] Message metadata path is exactly `metadata.goal_chat_envelope`.
- [ ] No client assumes `retain_action` or `workspace_digest` is persisted in message metadata.
- [ ] Untrusted structured fields are runtime-validated before rendering typed cards.
- [ ] Malformed/unknown fields cannot trigger actions; plain reply remains visible.
- [ ] Every state transition is a user-confirmed call to a verified backend route.
- [ ] Root Subject confirmation and Goal-chat audit gaps are disclosed, not papered over.
- [x] OD-04=B is decided; the Connected Alpha audit prerequisite and provisional mutation inventory are explicit. The separate backend task must finalize and independently validate the protected-write classification before any relevant protected write is enabled.

Independent reviewer: pending. No finding is self-closed by this candidate.
