# IVP-SEM-RUNNER-DATA-001 — SEM ↔ Runner Data and Execution Channel

- Status: Draft / unresolved architecture and implementation mismatch
- Provider: SEM (Idevance/sem)
- Consumers: Windows Runner and Linux Runner
- HTTP data-channel OpenAPI: https://github.com/Idevance/sem/blob/main/docs/protocol/openapi/runner-data-channel-v1-draft.yaml
- HTTP behavioral draft: https://github.com/Idevance/sem/blob/main/docs/protocol/RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md
- WSS proposal: https://github.com/Idevance/sem/blob/main/docs/protocol/RUNNER-SEM-WSS-PROTOCOL-DRAFT.md
- Lifecycle/fencing companion: https://github.com/Idevance/sem/blob/main/docs/protocol/EXECUTION-IDENTITY-LIFECYCLE-FENCING-DELIVERY-CONTRACT-DRAFT.md

## 1. Purpose and ownership

Carries infrastructure execution delivery and Runner observations. SEM owns dispatch coordination, delivery identity, binding epoch and infrastructure state. Runner owns local process lifecycle and local process observations. AI-PM owns business Task/Run authorization and completion.

Runner MUST NOT receive or persist business Task content in its infrastructure request/journal model. The launched Harness obtains business context and submits business results through the separately authenticated MCP protocol.

## 2. Competing transport drafts

The SEM repository contains:
1. HTTP data-channel OpenAPI draft with session establishment, heartbeat, resource reports, long-poll execution delivery, receipts and process observations.
2. Persistent WSS protocol draft.
3. Historical Platform–SEM–Runner V1 with WSS, explicitly superseded.
4. SEM README states persistent WSS and Runner dispatch scheduling are deferred to SEM 2.0.
5. Windows Runner README says outbound authenticated WSS is the approved connection model; Linux Runner says dispatch integration remains gated on ratified protocol/SDK.

These artifacts are not mutually consistent enough to select a production client contract. This central entry deliberately does not choose a transport or invent a hybrid. Provider and both Runner consumers must ratify one replacement contract before implementation.

## 3. HTTP data-channel draft operations

Paths are relative to the API base path defined in the linked OpenAPI draft.

| Method | Path | Purpose |
|---|---|---|
| POST | /data/sessions | Establish data-channel session using proof of possession |
| POST | /data/heartbeats | Application heartbeat; liveness only, never process-exit evidence |
| POST | /data/resource-reports | Host resource snapshot; staleness may block dispatch |
| POST | /data/executions/poll | Long-poll for deliveries and release instructions |
| POST | /data/executions/receipts | Durable delivery receipt; duplicate replay supported |
| POST | /data/executions/observations | Append-only process facts (started/exited/uncertain), idempotent |

Exact base URL, session token schema, request/response DTOs, error envelope, limits and status codes are defined by the linked OpenAPI and behavioral draft. These endpoints remain draft; do not infer they are deployed.

## 4. Semantic distinctions

- Heartbeat indicates channel liveness only.
- Resource report is a sampled host-capacity observation, not proof of process termination.
- Delivery receipt proves Runner durably accepted a delivery, not that a Harness process started.
- Process-started observation records a positive local process fact.
- Process-exited observation identifies the exact OS process instance and exit result.
- Uncertain observation retains execution quarantine/reservation; disconnect or timeout must not release a slot.
- Release instruction is fenced by current SEM binding epoch and execution identity.
- Duplicate observation ID with identical payload is idempotent; same ID with different payload is conflict.
- Stale binding epoch messages cannot mutate current binding state.
- Out-of-order messages follow explicit sequence/cursor rules and never regress state.

## 5. Identity and fencing

Runner identity is established by IVP-SEM-RUNNER-IDENTITY-001. Data-channel session identity is separate from AI-PM delegated Harness identity. SEM Runner credentials must not be reused for MCP. Two fencing domains remain distinct: AI-PM authorization_generation fences business authorization; SEM binding_epoch fences infrastructure messages for a Runner binding.

## 6. Lifecycle and recovery

SEM Execution lifecycle is independent from Task and Run lifecycles. Exact transitions, terminal outcomes, release/stop race rules, uncertain-state handling and rebind prerequisites are specified in the linked lifecycle/fencing companion, which remains a detailed design draft with open questions.

## 7. Decisions required before approval

Choose HTTP long-poll vs persistent WSS; freeze session bootstrap/authentication/renewal; freeze delivery envelope and ordering/ack; freeze receipt durability and duplicate handling; freeze process observation schema and exact OS process identity on Windows/Linux; freeze release command/fencing/cancellation/races; define reconnect/resume cursor/backpressure/heartbeat/resource staleness; resolve the SEM roadmap vs Windows README discrepancy; publish shared fixtures and cross-platform conformance tests.

## 8. Status

No Runner data-channel contract is Active here. Identity/enrollment is separate and does not imply dispatch capability.
