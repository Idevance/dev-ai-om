# AI Collaboration and Run/Execution — Current-State Audit

- Observation date: 2026-12-07
- Source repository: [`luqizheng/ai-pm`](https://github.com/luqizheng/ai-pm)
- Exact source baseline: [`master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)
- Scope: conversations, context anchors/items/injection, response envelopes and interactions; Run dispatch, leases/fencing, SEM handoff and delivery submission
- Method: source, REST adapter, tests and canonical docs inspected. No source modification, local test execution or live Runner/SEM session.
- CI: no new CI pass is claimed for this audit.

## 1. Executive status

| Capability | Status | Verified behavior | Material limitation |
|---|---|---|---|
| Project conversation storage | **IMPLEMENTED** | Project-bound, principal-owned conversation/message REST, ownership isolation, cursor pagination and append | Conversation reply worker loop is disabled by default |
| Conversation routing / assistant reply | **PARTIALLY_IMPLEMENTED** | One send endpoint routes chat/interview; assistant reply worker uses configured provider and latest-20 conversation window | Provider absence/failure skips with WARN; no fake response. Reply worker has in-memory cooldown, not durable retry queue |
| Context anchors and object context items | **IMPLEMENTED** (bounded) | Thread-level project/repository anchor; object-level attach/lifecycle/detach; version references and server-side re-read | Six supported object types; not arbitrary document/body injection; history is a detached projection |
| Context injection | **IMPLEMENTED** (tested projection rules) | Approved revision content injected; drafts metadata-only; task metadata only; version drift and attached/active gates checked | This does not prove every conversation surface or every object kind has equal semantic coverage |
| Response Envelope / response cards | **IMPLEMENTED** (protocol and scenario-driven producer) | Eight-type allowlist, payload validation, fail-closed rendering, persisted feedback/terminal state | Not every LLM response is a structured card; free-text model output remains plain text |
| Interaction writeback | **IMPLEMENTED** | Accept/reject/submit/defer/decision terminal state, same-transaction envelope update, idempotent replay and one-way terminal state | “Accepted/recorded” is not automatic business-object mutation; corresponding domain workflow must perform the actual change |
| Run dispatch / lease / fencing | **IMPLEMENTED** (core platform control plane) | Claim, lease token hash, generation, expiry/deadline checks, project/repository snapshots, recovery and event history | Does not itself prove external process is alive; Runner/SEM evidence remains a separate execution authority |
| SEM dispatch | **IMPLEMENTED** (AI-PM integration path) | Worker submits eligible queued Runs to SEM with stable idempotency key; claim path excludes SEM-accepted Runs | End-to-end execution depends on separate SEM/Runner repositories and deployed configuration; not verified here |
| Delivery submission | **IMPLEMENTED** (platform validation path) | Lease fencing, full repository-set verification, base-commit ancestry, idempotent fingerprint and accepted/rejected manifest | Delivery review/acceptance and UI coverage require further separate trace |
| Run monitoring / intervention | **PARTIALLY_IMPLEMENTED** | Run event REST read, cleanup escalation list, execution authorization endpoints and Runner lifecycle protocol tests | Full HIR terminate/continue and orphan/process-exit proof needs dedicated cross-repo audit |

## 2. AI Collaboration

### 2.1 Conversation storage and ownership

**Status: IMPLEMENTED.**

`ai_conversations.rs` provides the minimal project conversation store. Conversations are owned by `principal_id`; cross-owner access is returned as not found. Project visibility is checked at REST boundary. The store supports user/assistant/system messages, bounded content, keyset pagination and latest-window reads.

The one public send endpoint is `POST /v1/pm/projects/{project_id}/conversations/{conversation_id}/messages`. It delegates to the conversation router, which decides chat versus interview landing; the route also exposes handoff undo. It is not a separate “Work Session” domain.

Evidence:
- [Application conversation store](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/ai_conversations.rs)
- [REST adapter and send route](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/ai_conversations.rs)
- [Conversation routing service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/conversation_router.rs)
- [Conversation REST tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/tests/ai_conversations.rs)
- [Routing/handoff tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/tests/conversation_router.rs)

### 2.2 Assistant reply producer

**Status: PARTIALLY_IMPLEMENTED / feature-flagged.**

`conversation_reply.rs` runs as a worker polling loop. Pending means latest message is user. It uses the most recent 20 user/assistant turns; system rows are excluded. Provider resolution uses project designation, then enabled tenant provider, otherwise no provider. Provider resolution failure, model error or append failure produces a warning/skip rather than fabricated success. The loop is controlled by `AI_PM_CONVERSATION_REPLY`, default **off**.

The cooldown for failed conversations is in-memory (30 seconds); worker restart forgets it and can retry immediately. This is not a durable retry queue or durable conversation-job state.

Evidence:
- [Conversation reply worker](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-ai/src/conversation_reply.rs)
- [Conversation model port](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-ai/src/conversation_model.rs)
- [Worker loop wiring](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/ai-pm-worker/src/main.rs)

### 2.3 Context anchors, object context and injection

**Status: IMPLEMENTED for the bounded object model.**

There are two distinct context layers:
- Thread-level `context_anchor`: project/repository locator fields, allowlisted and validated; it is not a body, credential or executable instruction.
- Conversation context items: attachable Requirement, Design, ADR, Knowledge, Document and Task references with independent attachment/lifecycle axes, revision references and audit.

Context items store references, not authoritative content. Injection re-reads server-side sources and checks scope/currentness. Tests verify approved revision content is injected, unapproved revisions expose metadata only, task entries expose metadata only, and detached/inactive items are excluded.

Evidence:
- [Context item service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/ai_context_items.rs)
- [Context item REST adapter](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/ai_context_items.rs)
- [Injection source loader](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/ai_context_items.rs)
- [Context injection integration tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/ai_context_injection.rs)
- [Context item REST tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/tests/context_items.rs)

### 2.4 Response envelopes and interactions

**Status: IMPLEMENTED for protocol, scenario-driven card production and feedback writeback.**

The backend envelope supports eight response types: informational, recommendation, proposal, question, decision, artifact, action-request and execution-result. Type/payload validation is fail-closed; invalid envelopes are omitted and the message remains plain text.

Important distinction: the envelope is a presentation contract, not a generic business-command engine. The current design intentionally uses scenario-driven deterministic producers; free-text LLM output is not automatically converted into a structured response card.

Interaction writeback supports accept/reject/submit/defer/decision. The authoritative record is `ai.conversation_interaction`; in the same transaction the envelope status and record reference are written back. Same-action terminal replay is idempotent; a different action after terminal state conflicts. A recorded acceptance does not itself mutate a Requirement/Design/Task—actual business effect must use that domain's own command and approval path.

Evidence:
- [Envelope protocol](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/ai_interaction_envelope.rs)
- [Interaction writeback service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/ai_interactions.rs)
- [Conversation send route](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/ai_conversations.rs)
- [Interaction API tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/tests/ai_interactions.rs)
- [Frontend conversation integration](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/composables/useAssistantConversation.ts)
- [AI Interaction contract](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/components/ui/ai-interaction/CONTRACT.md)

## 3. Run and Execution

### 3.1 Platform Run control plane

**Status: IMPLEMENTED for core dispatch and lease control.**

AI-PM owns Task/Run records, eligibility, claim arbitration, lease credential, generation fencing, progress, events, recovery decisions and result validation. A claim returns a one-time plaintext token; the database stores its hash. The server validates token hash, generation, active status, lease expiry, absolute deadline and project scope. A Run pins the Task Revision and repository baselines used for that attempt.

The Run control plane does not by itself prove an external process has exited or is alive. Process evidence belongs to Runner/SEM. Old local process orchestration in `run_executor.rs` is explicitly retired; Run dispatch now submits through `SemExecutionPort`.

Evidence:
- [Claim and lease generation](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/run_dispatch/claim.rs)
- [Run context / lease fencing](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/run_context.rs)
- [Run creation / Task Revision pin](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/run_dispatch/port.rs)
- [Run event model](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/run_events.rs)
- [Run REST read surface](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/pm_runs.rs)

### 3.2 SEM handoff

**Status: IMPLEMENTED in AI-PM integration code; external end-to-end status not certified here.**

`sem_dispatch.rs` selects queued eligible delivery Runs, rechecks claimability under ordered project/run/task locks, persists and reuses `sem_request_id` as the idempotency key, and marks `executor_kind='sem'` only after SEM accepts the submission. Claim paths exclude Runs already submitted to SEM. Worker wiring constructs the SEM port only when required configuration is present; missing configuration fails closed by skipping SEM dispatch.

The current implementation report and task history include a 2026-12-07 submit/claim race fix/test tranche; it is a separate implementation concern and must be checked against exact PR/CI evidence before stating it is fully closed. This audit does not certify the SEM server or Runner deployment.

Evidence:
- [SEM execution port](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/sem_execution.rs)
- [SEM dispatch](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/run_dispatch/sem_dispatch.rs)
- [SEM adapter](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-infrastructure/src/sem_sdk_adapter.rs)
- [SEM dispatch integration tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/tests/sem_dispatch.rs)
- [SEM submit/claim race task report](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/dev/reports/DEV-TASK-016-sem-submit-claim-race-fix-2026-12-07.md)

### 3.3 Delivery submission

**Status: IMPLEMENTED for the platform submission/validation path.**

The delivery pipeline orders idempotency recognition before lease fencing, validates the full repository set rather than only executor-reported repositories, checks base-commit ancestry and repository write policy, then stores a delivery manifest. Business rejection is a committed result; only infrastructure/database errors roll back. Task status changes use the guarded transition path.

Evidence:
- [Delivery submission service](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/delivery/mod.rs)
- [MCP tool surface](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-mcp/src/tools.rs)
- [Delivery E2E specification](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/p0-05-task-delivery.spec.ts)

### 3.4 Tests inspected

- Conversations: `apps/pm-api/tests/ai_conversations.rs`, `conversation_router.rs`, `ai_interactions.rs`.
- Context: `apps/pm-api/tests/context_items.rs`, `crates/pm-application/tests/ai_context_injection.rs`.
- Run: `crates/pm-application/tests/run_context.rs`, `run_dispatch.rs`, `run_events.rs`, `run_executor.rs`, `run_start_gates.rs`.
- Runner lifecycle: `apps/ai-pm-runner/tests/pa08_lifecycle.rs`.
- These files were inspected only; no tests were executed during this documentation pass.

## 4. Open verification work

1. Inspect current PR/default-branch state of the 2026-12-07 SEM submit/claim race fix and its exact CI result; do not infer closure from the report title.
2. Read the current `smark-sem` and Runner default branches for HIR terminate/continue, process-exit evidence, orphan reconciliation and cross-restart recovery; compare protocol contracts against AI-PM.
3. Audit MCP authentication/tool permissions in `ai-pm` and separately inspect `smark-mcp` before describing migration or parity.
4. Trace full AI Collaboration workspace frontend: Sources/Results/Actions/History, context snapshot provenance, permission intersection and human approval hard gates.
5. Verify Run result delivery, Review Run and human acceptance UI paths separately; do not conflate a submitted manifest with accepted delivery.
6. Recheck worker flags/provider configuration in a live full-dev environment before claiming conversation reply or execution is operational.
