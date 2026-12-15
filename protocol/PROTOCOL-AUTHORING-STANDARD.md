# Protocol Authoring and Interoperability Standard

- Status: **Proposed mandatory engineering standard**
- Applies to: all Idevance repositories and independently running programs
- Canonical registry: `/protocol` in `Idevance/dev-ai-om`

## 1. Definition and scope

A protocol is any externally observable contract used by independently developed, deployed, scheduled or operated programs to exchange commands, queries, events, streams, artifacts or execution results.

This includes HTTP/REST, RPC, message queues, webhooks, SSE/WebSocket/streaming, MCP, CLI/process invocation, file/artifact handoff and agent task handoff.

A protocol is not complete merely because an OpenAPI file, protobuf schema or JSON example exists. The behavioral contract must also be documented.

## 2. Required document metadata

Every protocol specification MUST state:

- Stable Protocol ID, e.g. `IVP-KB-API-001`.
- Human-readable name and purpose.
- Status: Draft, Proposed, Approved, Active, Deprecated or Retired.
- Contract version and effective date.
- Producer/provider owner and consumer/client owners.
- Participating repositories, programs, processes and deployment boundaries.
- Transport and protocol bindings.
- Source schema/specification locations, if machine-readable artifacts exist.
- Compatibility policy and change history.
- Related decisions, requirements, tasks and conformance tests.

A document without an accountable owner or status MUST NOT be treated as an approved contract.

## 3. Required behavioral content

### 3.1 Interaction model

Describe:
- Which side initiates communication.
- Whether the operation is command, query, event, notification, stream or artifact transfer.
- Synchronous/asynchronous behavior.
- Request/response or publish/subscribe lifecycle.
- Whether the caller waits for completion or receives an operation/run identifier.
- Whether the operation is accepted, completed or durably committed at each response point.

### 3.2 Transport and connection

Specify exact:
- Scheme, host/service discovery mechanism and base path (environment-specific values may be placeholders).
- Method, route, RPC service/method, topic/subject, queue, webhook or process invocation shape.
- Content types, serialization and character encoding.
- Connection establishment, keep-alive, streaming framing and maximum payload size.
- TLS requirements and certificate/service identity expectations where applicable.
- Network failure and connection reset behavior.

Never commit secrets, production tokens, private keys or live credentials into protocol documents.

### 3.3 Data model and wire format

For every request, response, event and nested object, specify:
- Exact field name and wire type.
- Required/optional/nullability rules.
- Format, units, allowed values and constraints.
- Default behavior (or explicitly state there is no default).
- Unknown-field handling.
- Enum evolution rules.
- Timestamp format and timezone (prefer RFC 3339 UTC).
- Identifier format, scope and uniqueness.
- Maximum lengths, array sizes and payload limits.
- Canonical examples and invalid examples.

Do not use ambiguous types such as "object", "number" or "string" without describing the allowed shape and semantics.

### 3.4 Identity, authority and tenancy

Specify:
- Caller identity and service identity.
- Human, service, agent and runner principal semantics where relevant.
- Credential acquisition and rotation mechanism (never include credentials themselves).
- Tenant, Team, Product, Project or workspace scope.
- Which side authenticates and which side authorizes.
- Whether the operation is read-only or mutating.
- The authoritative owner of each referenced object.
- Whether delegated authority is allowed and its exact bounds.

A protocol must not imply that possession of an object ID grants permission to access or mutate it.

### 3.5 Correlation and observability

Specify:
- Request/correlation ID propagation.
- Trace context propagation where supported.
- Operation/Run/Attempt IDs and their relationship.
- Required structured log fields.
- Metrics and audit events.
- Sensitive-data redaction rules.
- How a support engineer can trace one request across services.

### 3.6 Errors and rejection semantics

Define a stable error envelope and enumerate errors:
- Machine-readable code.
- HTTP/RPC/transport status mapping.
- Human-readable message rules.
- Retryable vs non-retryable classification.
- Whether the request may have taken effect.
- Remediation/action for the caller.
- Validation, authentication, authorization, conflict, not-found, rate-limit, timeout, dependency and internal failures.

Callers MUST NOT infer retry safety from a generic 5xx or timeout. The protocol must define how to determine whether an operation committed.

### 3.7 Timeout, retry, idempotency and deduplication

Specify:
- Client connect/read/overall deadlines.
- Server processing deadline.
- Retryable conditions and backoff/jitter policy.
- Maximum attempts and retry window.
- Idempotency key format, scope, retention period and conflict behavior for commands.
- Deduplication key and retention for events/messages.
- At-least-once/at-most-once/effectively-once delivery claims and their exact limits.
- Duplicate, delayed and out-of-order message handling.
- Cancellation semantics and whether cancellation is best-effort or authoritative.

Never claim exactly-once delivery without a precise end-to-end guarantee and evidence.

### 3.8 Ordering and lifecycle

For stateful protocols, specify:
- State machine and allowed transitions.
- Which side owns the state.
- Version/sequence number semantics.
- Optimistic concurrency or compare-and-set behavior if used.
- Event ordering scope and ordering key.
- Out-of-order and stale message behavior.
- Terminal states and whether reopening/replay is allowed.

### 3.9 Versioning and compatibility

Specify:
- Protocol version location (path, header, media type, schema version or envelope field).
- Backward/forward compatibility rules.
- Additive field policy and unknown-field behavior.
- Breaking-change definition.
- Deprecation notice and minimum support window.
- Consumer migration and dual-version operation if needed.
- Rollback compatibility.

### 3.10 Security, privacy and resource controls

Specify only the security properties required by the protocol itself:
- Transport protection and service identity.
- Authorization boundary and least-privilege scope.
- Data classification and redaction.
- Payload, rate and concurrency limits where applicable.
- Replay protection and signature verification where applicable.
- Audit requirements.

This standard does not reinstate a separate security/concurrency audit as a universal project gate; it requires the protocol to describe the semantics its own behavior depends on.

### 3.11 Examples and conformance

Every Active protocol MUST include:
- Complete happy-path exchange.
- At least one validation/rejection example.
- At least one timeout/duplicate/retry example where applicable.
- Event or streaming examples where applicable.
- A conformance checklist.
- Test vectors or executable consumer/provider contract tests.
- Compatibility tests for supported versions.

Examples must be internally consistent with the schema and field constraints.

## 4. Transport-specific minimums

### HTTP/REST
Document method/path, headers, query/path parameters, body schema, status codes, response schema, pagination, conditional requests, rate limits and idempotency.

### RPC
Document service/method, request/response messages, deadlines, metadata, status mapping, streaming direction and schema compatibility.

### Events/message bus
Document topic/subject, envelope, producer, consumer group, partition/order key, delivery guarantee, ack/nack, retry, dead-letter policy, replay, retention and schema evolution.

### Webhooks
Document event subscription, signing, timestamp/replay window, delivery retries, response/ack deadline, duplicate handling and secret rotation procedure.

### MCP/tool interfaces
Document server identity, tool name, exact input/output schema, principal propagation, side effects, error behavior, timeout, cancellation, version compatibility and whether tool calls mutate external state.

### CLI/process/file handoff
Document executable identity/version, arguments, environment variables, stdin/stdout/stderr contract, exit codes, working directory, artifact naming/schema, atomicity, file ownership, cleanup, timeout and cancellation.

### Streaming
Document framing, message types, heartbeat, backpressure, reconnect/resume cursor, terminal marker, partial-result behavior and cancellation.

## 5. Protocol ownership and change process

- Provider owns the semantics of the provided operation, event or resource.
- Consumers own their local interpretation and may raise compatibility requirements.
- Cross-domain relationships have one explicitly named relationship owner; protocol transport does not transfer domain ownership.
- Changes are proposed through a protocol change record with rationale, affected consumers, compatibility analysis, rollout and rollback.
- Provider and affected consumers review breaking changes before activation.
- Implementation PRs reference the Protocol ID and exact protocol version.
- If implementation and specification disagree, record the discrepancy; do not silently treat code as a new approved protocol.

## 6. Repository-level rules

Every Idevance repository MUST:
1. Have a root `AGENTS.md`.
2. Link to the canonical Idevance protocol registry.
3. State that agents must inspect the registry and relevant protocol spec before implementing or reviewing any cross-program communication.
4. Require protocol updates in the same change set when wire behavior changes.
5. Link to the relevant Protocol ID from code comments, OpenAPI/protobuf/AsyncAPI files or package documentation where practical.
6. Avoid maintaining an unlinked competing copy of the same contract.
7. Include local machine-readable schemas and generated clients/servers in the owning implementation repository, while keeping the canonical behavioral contract discoverable from the registry.

## 7. Definition of ready

A new cross-program integration is ready for implementation only when:
- Protocol owner and consumers are named.
- Request/response/event schema is defined.
- Identity and object authority are defined.
- Error, timeout, retry and idempotency behavior are defined where applicable.
- Version and compatibility policy is defined.
- Conformance examples/tests are defined.
- Required approvals and implementation authorization are recorded.

If any required item is unknown, mark it TBD and keep the protocol Draft/Proposed. Do not fill gaps with assumptions.
