# IVP-SEM-PLATFORM-001 — AI-PM ↔ SEM Execution Message Protocol

- Status: Proposed / bilateral review required; not implementation-authorizing
- Contract version: Draft 0.2
- Provider: SEM (Idevance/sem)
- Consumer: AI-PM (Idevance/ai-pm)
- Transport: signed HTTP request/response; internal HTTP or HTTPS deployment profile as documented by SEM
- OpenAPI: https://github.com/Idevance/sem/blob/main/docs/protocol/openapi/platform-sem-v1-draft.yaml
- Full behavioral draft: https://github.com/Idevance/sem/blob/main/docs/protocol/PLATFORM-SEM-EXECUTION-MESSAGE-PROTOCOL-DRAFT.md
- Lifecycle/fencing companion: https://github.com/Idevance/sem/blob/main/docs/protocol/EXECUTION-IDENTITY-LIFECYCLE-FENCING-DELIVERY-CONTRACT-DRAFT.md

## 1. Purpose and authority

This boundary transports execution requests and infrastructure facts between AI-PM and SEM.

| Concern | Authority |
|---|---|
| Project, Task, Requirement, business Run/attempt, authorization, approval, business completion, acceptance, business retry | AI-PM |
| Execution transport, Runner binding, infrastructure delivery, release coordination and infrastructure observations | SEM |
| Local Harness process start/stop, OS process identity and exact process exit observation | Runner Supervisor |
| Agent business context and progress/result submission | AI-PM MCP |

SEM MUST treat the execution prompt/body as opaque. SEM MUST NOT infer Task identity, approval, business status, completion or retry eligibility from prompt contents, filenames, Git branches or correlation IDs. SEM acceptance or Runner receipt is not business completion.

The old Platform–SEM–Runner Protocol V1 is explicitly SUPERSEDED and MUST NOT be implemented as normative behavior:
https://github.com/Idevance/sem/blob/main/docs/protocol/PLATFORM-SEM-RUNNER-PROTOCOL-V1.md

## 2. Identifiers

| Identifier | Issuer/owner | Meaning |
|---|---|---|
| message_id | Sender | Unique message identity / deduplication |
| request_id | AI-PM | Idempotency identity for one execution request |
| execution_id | AI-PM | Opaque identity for one requested execution attempt; not a Task ID |
| binding_epoch | SEM | Fencing token for the current Runner binding |
| delivery_id | SEM | One durable SEM-to-Runner delivery operation |
| runner_id | SEM | Registered infrastructure endpoint identity |
| correlation_id | AI-PM | Trace correlation only; never authorization |
| process_identity | Runner | Exact local OS process identity, including boot/start identity |

Business Task, AI-PM Run/attempt and SEM infrastructure Execution are three separate lifecycles with separate owners, identifiers and terminal semantics.

## 3. AI-PM to SEM request

- Endpoint: POST /internal/sem/v1/executions.
- Operation: durably submit an opaque execution request.
- Authenticated Idempotency-Key is the request identity (request_id); it is not message_id.
- SEM must durably commit Inbox acceptance before returning success.
- Same key + same canonical payload is an idempotent replay; same key + different payload is a conflict.
- Timeout/lost response is an unknown outcome. AI-PM reconciles or retries with the same key; it must not mint a new request blindly.

Exact DTO fields, requiredness, size limits, signature coverage and response envelope are defined by the linked OpenAPI and behavioral draft. Do not invent undocumented fields.

## 4. SEM to AI-PM callback

- Current draft endpoint: POST /internal/cognivance/v1/sem-events. Confirm deployed path before activation.
- Callback carries SEM-owned infrastructure events.
- Authenticated event_id, not an unverified body value, is the callback identity and error-correlation source.
- AI-PM accepts at-least-once delivery through a durable Inbox transaction and ACKs only after commit.
- Exact duplicate event_id + identical canonical envelope is ACKed as duplicate without rewriting projections/timestamps.
- Same event_id with different envelope is a conflict/integrity failure.
- Inbox, projection and cursor update must be atomic; stale sequence/epoch must not regress state.

Draft event families include binding-established, delivery receipt, process-started, exact process-exit, resource telemetry, release-applied and infrastructure-uncertain/unbound-release. Their appearance in a draft is not evidence of implementation.

## 5. Authentication and integrity

The SEM draft specifies RFC 9421 HTTP Message Signatures, RFC 9530 Content-Digest, Ed25519 and replay controls. Exact covered components, key IDs, timestamp/expiry windows, nonce handling and signed-error behavior are defined by SEM D-04 source documents and the OpenAPI draft.

- No shared database or distributed transaction.
- SEM has no direct access to AI-PM PostgreSQL.
- Correlation IDs are not credentials.
- Transport scheme does not change message schema.
- Certificate validation must never be disabled.
- SEM AGENTS.md defers actual HTTPS/TLS termination work until SEM 2.0; a declared HTTPS mode is not implemented transport security.

## 6. Error, retry and delivery semantics

- Retry only outcomes explicitly classified retryable.
- Mutating retries reuse the same idempotency key.
- 2xx means only the documented API acceptance/commit point has been reached.
- It does not prove a Runner process started, stopped or exited.
- Heartbeat loss, WSS disconnect, resource telemetry, delivery receipt and cleanup intent are not process-exit evidence.
- Unknown process state retains uncertainty/quarantine; it cannot be converted into process exit or successful release.

Exact status/code mappings are in the OpenAPI draft.

## 7. Versioning

Source contract is Draft 0.2, not an approved production contract. Changes to field meaning, authority, ordering, requiredness, lifecycle or fencing are breaking unless reviewed otherwise. Breaking changes require a new major protocol version or separately approved migration.

## 8. Implementation status and gaps

SEM README reports an implemented/tested /internal/sem/v1 surface with three endpoints (Inbox acceptance, snapshot ETag, release fencing) and D-04 signing SDK, but also says production implementation is not declared complete and independent security review is outstanding. Current OpenAPI remains draft and includes callback ingress. The old V1 is superseded. Bilateral callback semantics, source compatibility and endpoint parity must be reconciled before Approved/Active.

## 9. Conformance

Test signature verification, exact body digest, expired/replayed signatures, same-payload idempotent replay, conflicting replay, Inbox commit-before-ACK, callback duplicates, cursor CAS, stale binding epochs, uncertainty reservation retention, release/process-exit race, and proof that business completion is never inferred from infrastructure delivery.

## 10. Change ownership

SEM owns its API/event schema and infrastructure semantics. AI-PM owns callback authorization, Inbox transaction, business Run projection and business decisions. Both sides review bilateral wire changes.
