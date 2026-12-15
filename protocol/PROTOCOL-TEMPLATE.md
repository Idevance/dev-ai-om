# <Protocol ID> — <Protocol name>

- Status: **Draft**
- Version: `0.1.0`
- Created / Updated: `YYYY-MM-DD`
- Provider owner: <team/repository/role>
- Consumer owner(s): <team/repository/role>
- Protocol type: <API | RPC | Event | Webhook | MCP | CLI | File handoff | Stream | Agent handoff>
- Transport / binding: <HTTP, gRPC, NATS, RabbitMQ, MCP, process, etc.>
- Participating programs: <program/repository/process list>
- Canonical machine-readable schema: <path or TBD>
- Related decisions / requirements / tasks: <IDs or None>

## 1. Purpose and boundaries

- Problem solved:
- In scope:
- Out of scope:
- Domain object owner(s):
- Relationship owner, if cross-domain:
- Authoritative source of truth:

## 2. Participants and trust boundaries

| Participant | Role | Repository | Process/deployment | Owns |
|---|---|---|---|---|
| <provider> | Provider | | | |
| <consumer> | Consumer | | | |

Describe trust boundaries, caller principal, service identity, tenant/team/project scope and authorization responsibility. Mark unknowns TBD.

## 3. Interaction lifecycle

Describe initiator, interaction type, sync/async behavior, acceptance vs completion semantics, operation identity, cancellation and terminal outcome.

## 4. Transport and endpoint

- Discovery/base address:
- Method/route/topic/queue/tool/process:
- Content type / serialization / encoding:
- Connection and framing:
- Payload limits:
- Environment-specific configuration:
- TLS/service identity expectations:

## 5. Wire contract

### 5.1 Request / command / event schema

| Field | Wire type | Required | Nullable | Constraints / semantics | Example |
|---|---|---:|---:|---|---|
| | | | | | |

### 5.2 Response / acknowledgement schema

| Field | Wire type | Required | Nullable | Constraints / semantics | Example |
|---|---|---:|---:|---|---|
| | | | | | |

### 5.3 Identifiers and timestamps

Define ID formats, scope, uniqueness, timestamp format/timezone, correlation and version tokens.

### 5.4 Complete examples

Provide valid request/response or publish/consume examples, plus invalid examples and expected rejection.

## 6. Identity, authority and permissions

- Caller identity:
- Service identity:
- Authentication:
- Authorization:
- Scope:
- Read/mutate side effects:
- Object ownership:
- Delegation semantics:
- Audit requirements:

## 7. Errors and rejection behavior

| Error code | Transport status | Meaning | Retryable | May have taken effect? | Caller action |
|---|---|---|---:|---:|---|
| | | | | | |

Define canonical error envelope and unknown-error behavior.

## 8. Deadlines, retry and idempotency

- Connect/read/overall timeout:
- Server deadline:
- Retryable failures:
- Backoff and jitter:
- Maximum attempts / retry window:
- Idempotency key:
- Deduplication scope and retention:
- Duplicate handling:
- Cancellation:
- Delivery guarantee and limitations:

## 9. Ordering and state machine

Include state diagram/table where relevant.

| Current state | Input/event | Next state | Owner | Duplicate/stale behavior |
|---|---|---|---|---|
| | | | | |

Define sequence/version token, ordering key, out-of-order behavior and terminal states.

## 10. Versioning and compatibility

- Version location:
- Supported versions:
- Backward-compatible changes:
- Breaking changes:
- Deprecation window:
- Consumer migration:
- Rollback compatibility:

## 11. Observability and operations

- Correlation/trace propagation:
- Required log fields:
- Metrics:
- Audit events:
- Redaction:
- Dashboards/alerts/runbook:
- Support trace procedure:

## 12. Conformance and testing

- Provider contract tests:
- Consumer contract tests:
- Test vectors:
- Happy-path cases:
- Validation/error cases:
- Timeout/retry/duplicate cases:
- Ordering/replay cases:
- Version compatibility cases:
- Reproducible test command and environment:

## 13. Rollout and migration

Describe provider-first/consumer-first order, feature flags, dual-version period, data migration if any, rollback and deprecation.

## 14. Open questions and decisions

| ID | Question | Owner | Blocking? | Resolution/evidence |
|---|---|---|---:|---|
| | | | | |

## 15. Change history

| Version | Date | Change | Compatibility | Approver/evidence |
|---|---|---|---|---|
| 0.1.0 | | Initial draft | Not active | |
