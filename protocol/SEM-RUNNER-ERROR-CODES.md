# SEM ↔ Runner Protocol — Consolidated Error Code Table

- Date: 2026-12-15
- Status: **Supporting specification for IVP-SEM-RUNNER-IDENTITY-001 / IVP-SEM-RUNNER-DATA-001; Draft**
- Source of truth: `sem` main (`949bbc8`) `crates/sem-protocol/src/runner_identity.rs:41-72` (`error_codes`), `runner_data.rs:29-38` (`data_error_codes`), plus transport-gate codes emitted by `runner_api.rs` and the platform-channel `execution_api.rs` codes that the data channel's release flow interlocks with.
- Envelope (both channels): `{"message_id": null, "in_reply_to": null, "error": {code, class, retryable, retry_after_ms, detail, execution_id?, expected_sequence?, binding_epoch?}}`; `class ∈ {protocol, conflict, transient}`.

## 0. Branching discipline (normative)

1. Branch on **HTTP status + `error.code`**, never on `retryable` alone.
2. Unknown code: 5xx ⇒ retry-with-anchor; 4xx ⇒ fatal protocol failure, stop and investigate.
3. `retryable: true` currently mirrors 5xx; do not infer "took effect / not taken effect" from it — the per-code "May have taken effect?" column is the authority.

## 1. Transport gate codes (all Runner-channel endpoints, before any handler)

| HTTP | Code | Meaning | Retryable | Took effect? | Client action |
|---|---|---|---:|---:|---|
| 503 | `RUNNER_CHANNEL_DISABLED` | `SEM_RUNNER_CHANNEL_MODE=disabled` | later | no | back off; deployment must enable explicitly |
| 503 | `AUTHORITY_NOT_CONFIGURED` | channel enabled, `SEM_RUNNER_PUBLIC_AUTHORITY` missing | later | no | back off; fix deployment |
| 503 | `TRUSTED_INGRESS_REQUIRED` (503 variant) | https mode but ingress token unconfigured/<32 B | later | no | back off; fix ingress |
| 403 | `TRUSTED_INGRESS_REQUIRED` (403 variant) | request not via trusted TLS ingress (missing/duplicate/mismatched token) | no | no | fail closed; never retry unchanged |
| 400 | `AUTHORITY_MISMATCH` | Host missing/duplicate/≠ canonical authority byte-for-byte | no | no | fix base URL/ingress; never forward-host normalize |

## 2. Identity channel codes (IVP-SEM-RUNNER-IDENTITY-001 §7)

| HTTP | Code | Meaning | Retryable | Took effect? | Client action |
|---|---|---|---:|---:|---|
| 400 | `PAYLOAD_INVALID` | malformed envelope/field; enrollment TTL out of bounds | no | no | fix request |
| 400 | `VERSION_UNSUPPORTED` | wrong message_type/schema_version | no | no | fix request; check deployed version |
| 400 | `CODE_MALFORMED` | code unparsable or not bound to the given computer | no | no | operator reconciliation |
| 400 | `KEY_INVALID` | public key not 32 bytes / unparsable | no | no | fix key generation |
| 400 | `ALGORITHM_UNSUPPORTED` | algorithm ≠ ed25519 | no | no | fix request |
| 400 | `METADATA_TOO_LARGE` | runner_metadata > 4096 B | no | no | shrink metadata |
| 400 | `CHALLENGE_PURPOSE_MISMATCH` | challenge purpose ≠ operation purpose | no | no | request correct challenge |
| 400 | `CHALLENGE_COMPUTER_MISMATCH` | challenge computer ≠ request computer | no | no | re-request challenge |
| 401 | `SIGNATURE_INVALID` | PoP signature or nonce invalid (nonce mismatch folded here: no oracle) | no | no | stop; investigate transcript/key/authority/clock |
| 404 | `CODE_UNKNOWN` | enrollment code unknown | no | no | operator reconciliation |
| 404 | `COMPUTER_UNKNOWN` | computer unknown | no | no | operator reconciliation |
| 404 | `RUNNER_UNKNOWN` | runner unknown | no | no | operator reconciliation |
| 404 | `CHALLENGE_UNKNOWN` | challenge unknown (never issued or expired-purged) | no | no | request new challenge |
| 410 | `CODE_EXPIRED` | code lifetime elapsed | no | no | request new code (operator) |
| 410 | `CHALLENGE_EXPIRED` | challenge past 60 s TTL | no | no | request new challenge |
| 409 | `CODE_REVOKED` | code revoked | no | consumed elsewhere | operator reconciliation |
| 409 | `CODE_ALREADY_CONSUMED` | code already redeemed | no | yes (by someone) | operator reconciliation; do not re-enroll |
| 409 | `COMPUTER_ALREADY_HAS_RUNNER` | one-active-runner-per-computer violated | no | no | retry original request_id if this was a retry; else reconcile |
| 409 | `COMPUTER_RETIRED` | computer retired | no | no | operator recovery only |
| 409 | `RUNNER_NOT_ACTIVE` | runner registration inactive | no | no | operator reconciliation |
| 409 | `PAYLOAD_CONFLICT` | replayed request_id with different payload | no | no | new request_id; investigate duplication |
| 409 | `CHALLENGE_ALREADY_USED` | challenge nonce consumed (replay) | no | no | request new challenge |
| 412 | `STALE_KEY_VERSION` | key version not current (rotation race) | no | winner committed | reload registration; reconcile; never blind-retry |
| 500 | `INTERNAL_STORAGE_FAILED` | storage failure | same-anchor | **unknown** | retry same request_id after backoff; escalate on persistence |

Success codes: 200 (idempotent replay / verify result), 201 (redeem/rotation committed).

## 3. Data channel codes (IVP-SEM-RUNNER-DATA-001 §7)

| HTTP | Code | Endpoint(s) | Meaning | Retryable | Took effect? | Client action |
|---|---|---|---|---:|---:|---|
| 401 | `SESSION_UNKNOWN` | protected | header missing/malformed or session row absent | no | no | issue new session |
| 410 | `SESSION_EXPIRED` | protected | session past 600 s TTL | no | no | issue new session |
| 403 | `SESSION_REVOKED` | protected | revoked (admin), runner inactive, or superseded key_version | no | no | new session only after state current; investigate |
| 400 | `POLL_WAIT_INVALID` | poll | wait_ms ∉ [0, 30000] | no | no | fix request |
| 404 | `DELIVERY_UNKNOWN` | receipts, observations | delivery absent or owned by another runner | no | no | drop local entry; never retry blind |
| 409 | `DELIVERY_ALREADY_TERMINAL` | receipts, observations | terminal (`retracted`/`failed`) or receipt on non-delivered | no | no | reconcile locally; stop calling |
| 409 | `OBSERVATION_CONFLICT` | observations | same observation_id, different payload | no | original row stands | investigate fact duplication |
| 412 | `STALE_BINDING_EPOCH` | observations | binding epoch mismatch | no | no | drop stale local state; re-poll |
| 500 | `INTERNAL_STORAGE_FAILED` | all | storage failure | same-anchor | **unknown** | sessions: same request_id; receipts/observations: safe resend (idempotent); heartbeat/resource: safe resend |
| (reserved) | `COMPUTER_SLOT_OCCUPIED` | future dispatch path | C3 slot conflict at delivery creation | — | — | reserved by wire schema; not currently emitted |

Success codes: 200 (verify/heartbeat/poll/receipt incl. duplicates; session replay), 201 (session fresh, resource report fresh, observation fresh).

## 4. Platform-channel codes interlocked with the data channel (context)

These belong to IVP-SEM-PLATFORM-001 but appear in data-channel behavior flows (release): `EXECUTION_UNKNOWN` (404), `BINDING_ALREADY_ESTABLISHED` (409, unbound release fenced by dispatch), `STALE_BINDING_EPOCH` (412), `SEM_STORAGE_FAILED` (500), plus D-04 signature verification failure → bare 401 without protocol evidence.

## 5. Reserved vocabulary (do not reuse casually)

`DELIVERY_UNKNOWN`-style 404s are deliberately used for cross-runner access attempts (no existence oracle). Codes are only added by a protocol change record; consumers must treat unknown codes per §0.
