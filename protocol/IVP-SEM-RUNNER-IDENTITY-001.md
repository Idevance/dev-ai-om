# IVP-SEM-RUNNER-IDENTITY-001 — Runner Enrollment and Identity HTTP Protocol

- Status: **Approved** (v1.0.0, 2026-12-21: server Existing/Verified; both platform clients implemented; core bilateral live conformance green, negatives covered by deterministic tests; production enrollment remains separately gated — TLS ID-3 + runtime authorization)
- Version: `1.0.0 (Approved)`
- Created / Updated: 2026-12-05 (SEM draft) / 2026-12-21 (consumer-evidence refresh)
- Provider owner: SEM — `Idevance/sem` (Runner transport, identity, admission)
- Consumer owner(s): Windows Runner — `Idevance/window-runner`; Linux Runner — `Idevance/linux-runner`
- Protocol type: API
- Transport / binding: HTTP POST + JSON over the shared SEM Runner channel gate
- Participating programs: sem-server, window-runner agent, linux-runner agent
- Canonical machine-readable schema: [sem `result/protocol/openapi/runner-identity-v1-draft.yaml`](https://github.com/Idevance/sem/blob/main/result/protocol/openapi/runner-identity-v1-draft.yaml) + [JSON Schema](https://github.com/Idevance/sem/blob/main/result/protocol/json-schema/runner-identity-v1.schema.yaml) + behavioral draft [RUNNER-IDENTITY-HTTP-PROTOCOL-V1-DRAFT.md](https://github.com/Idevance/sem/blob/main/result/protocol/RUNNER-IDENTITY-HTTP-PROTOCOL-V1-DRAFT.md)
- Shared message samples: [fixtures/runner-identity-samples.json](fixtures/runner-identity-samples.json)
- Related decisions: [SEM-RUNNER-TRANSPORT-DECISION-2026-12-15](SEM-RUNNER-TRANSPORT-DECISION-2026-12-15.md); evidence base [SEM-RUNNER-SURVEY-2026-12-15](SEM-RUNNER-SURVEY-2026-12-15.md); SEM review `result/protocol/review/RUNNER-IDENTITY-PROTOCOL-REVIEW.md` (2026-12-04) and `result/评审/SEM_SECURITY_REVIEW.md`
- Status vocabulary note: *Existing/Verified* = implemented on `sem` main (`949bbc8`, 2026-12-15) and verified against source; *Proposed* = designed/target behavior not yet implemented.

## 1. Purpose and boundaries

- Problem solved: creates and authenticates one SEM-managed infrastructure identity for one installed Runner, with proof-of-possession key lifecycle.
- In scope: Computer/Runner identity model, one-time enrollment, challenge-response authentication, SEM-signed identity assertions, key rotation, error contract, transport gate.
- Out of scope: business Task access, Project access, Run execution, process launch, workspace access, MCP operations, dispatch (data channel). **AI-PM remains the business authorization authority.** SEM Runner credentials must never be reused as AI-PM `cpk_` credentials or delegated Harness credentials.
- Domain object owner: SEM owns `Computer`, `Runner`, `RunnerKey`, enrollment codes, challenges, assertions and the audit trail.
- Relationship owner: SEM.
- Authoritative source of truth: this document + the linked SEM OpenAPI/JSON Schema. On disagreement, the SEM implementation repositories may not silently diverge; a protocol change record is required.

| Term | Meaning |
|---|---|
| Computer | SEM-issued infrastructure identity of one installed host; stable across Runner key rotation and re-registration |
| ComputerId (`computer_id`) | Immutable UUIDv7-format UUID assigned by SEM |
| Runner | One active software registration bound to a Computer (max one active per Computer) |
| RunnerId (`runner_id`) | SEM-issued UUID for one registration |
| Runner key | Ed25519 keypair generated and retained by the Runner; only the public key ever reaches SEM |
| `key_version` | Monotonic per-Runner key generation counter (≥ 1); exactly one active version |
| Service Identity Key | SEM-owned Ed25519 keypair signing challenges/assertions/sessions back to Runners (`key_id` identifies the active one) |
| Enrollment code | One-time secret `<computer_id>.<43-char base64url>` where the second part encodes 32 CSPRNG bytes |

## 2. Participants and trust boundaries

| Participant | Role | Repository | Process/deployment | Owns |
|---|---|---|---|---|
| SEM server | Provider | `Idevance/sem` | `sem-server` + PostgreSQL (`sem_app`) | identity domain data, enrollment codes, challenges, key registry, audit |
| Windows Runner | Consumer | `Idevance/window-runner` | desktop-resident agent process | local Ed25519 private key, local protected storage |
| Linux Runner | Consumer | `Idevance/linux-runner` | host-side supervisor daemon (target shape) | local Ed25519 private key, local protected store |
| Administrator | Human operator | — | sem-server admin CLI | issues enrollment codes, revokes, reconciles |

Trust rules:

1. Runner authenticates by knowledge (enrollment code, once) and proof-of-possession (Ed25519 signatures, always afterwards). SEM MUST NOT treat `runner_id` possession as authentication.
2. Runner verifies SEM: challenge envelopes, identity assertions and data-channel sessions carry `ServiceSignature` over domain-separated canonical transcripts. A Runner pins the SEM service public key out-of-band (deployment configuration); it MUST verify these signatures before trusting any SEM response content.
3. Transport gate (`SEM_RUNNER_CHANNEL_MODE`): `disabled` (default → 503 for everything), `internal-http` (declared controlled plaintext), `https` (trusted-ingress token gate). **No mode is transport security.** TLS termination is owner-deferred past SEM 2.0 (sem `AGENTS.md` rule 2); real enrollment over plaintext HTTP is prohibited by policy and must fail closed when ingress is misconfigured (`TRUSTED_INGRESS_REQUIRED`).
4. Tenant/scope: infrastructure identity is SEM-global (single SEM deployment); no business tenancy is carried by this protocol.
5. No identity object grants business authority. The data channel separately gates what an active Runner may observe/receive ([IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md)).

## 3. Interaction lifecycle

- Initiator: always the Runner (outbound requests). SEM never connects to Runners.
- Interaction type: command (redeem, rotate) and challenge/query (challenge, verify). All synchronous HTTP request/response.
- Enrollment: administrator creates Computer + one-time code (out of band) → Runner generates keypair locally → `enrollments/redeem` → SEM commits registration (201) → Runner persists `(computer_id, runner_id, key_version=1)` atomically.
- Authentication: `auth/challenges` → signed `auth/verifications` → SEM-signed identity assertion (TTL 300 s). Purpose `authenticate`.
- Key rotation: `auth/challenges` purpose `key_rotation` → signed `keys/rotations` → atomic key-version switch (201); `key_version` increments by exactly 1; ComputerId/RunnerId unchanged.
- Acceptance vs completion: every success response is the durable commit point (single PostgreSQL transaction per request). A 5xx means unknown outcome — retry with the **same** `request_id` only (see §8).
- Cancellation: enrollment codes and challenges expire/are revoked/expired states; no other cancellation exists.

## 4. Transport and endpoint

- Discovery/base address: configured canonical authority, e.g. `https://sem.internal:port` (deployment value). The **canonical authority is protocol data**: it is embedded in signed transcripts and must match the request `Host` byte-for-byte.
- Environment gates (Existing/Verified, `sem` `crates/sem-infrastructure/src/identity/runner_api.rs`):
  - `SEM_RUNNER_CHANNEL_MODE=disabled` → every endpoint 503 `RUNNER_CHANNEL_DISABLED`.
  - `internal-http` → allowed; startup warning + audit `transport` field; never describe as secure.
  - `https` → requires `SEM_RUNNER_TRUSTED_INGRESS_TOKEN` (≥ 32 bytes) injected by the TLS ingress in `x-sem-trusted-ingress-token`; ingress must **replace**, never append, the header; missing/duplicate/mismatched → 403 `TRUSTED_INGRESS_REQUIRED`.
- Authority boundary: `SEM_RUNNER_PUBLIC_AUTHORITY` must be configured whenever the channel is enabled (else 503 `AUTHORITY_NOT_CONFIGURED`). Request `Host` must equal it byte-for-byte — no case/port/trailing-dot/IDNA normalization; `X-Forwarded-Host`/`Forwarded` are never read; duplicate Host → 400 `AUTHORITY_MISMATCH`.
- Methods/routes (all `POST`, prefix `/internal/runner/v1`):

| Method | Path | Purpose | Status |
|---|---|---|---|
| POST | `/enrollments/redeem` | redeem one-time code, register public key | Existing/Verified |
| POST | `/auth/challenges` | issue single-use signed challenge | Existing/Verified |
| POST | `/auth/verifications` | verify PoP, issue identity assertion | Existing/Verified |
| POST | `/keys/rotations` | rotate key by old-key proof | Existing/Verified |

- Content type: `application/json`; serialization UTF-8. Envelopes use `deny_unknown_fields` — unknown fields are protocol errors, never ignored.
- Connection: standard HTTP keep-alive; no framing beyond JSON bodies; no server push.
- Payload limits: request bodies small JSON (metadata cap 4096 serialized UTF-8 bytes for `runner_metadata`); the shared channel applies the 4 MiB platform entry cap.
- TLS/service identity expectations: see §10 (trust anchor pinning). In the current controlled environment no TLS exists; this protocol does not claim any.

## 5. Wire contract

### 5.0 Request envelope (all four endpoints)

| Field | Wire type | Required | Nullable | Constraints / semantics | Example |
|---|---|---:|---:|---|---|
| `message_type` | string | yes | no | exactly the endpoint's MT constant | `runner.enrollment.redeem` |
| `schema_version` | integer | yes | no | exactly `1` (`RUNNER_SCHEMA_VERSION`) | `1` |
| `request_id` | string (UUID) | yes | no | idempotency anchor for redeem and rotation; MUST be reused verbatim on retry; freshly generated per logical operation otherwise | `"0197aaaa-bbbb-7ccc-8ddd-eeeeffff0001"` |
| `payload` | object | yes | no | per-endpoint schema below; unknown fields rejected | see §5.4 |

Message types: `runner.enrollment.redeem`, `runner.auth.challenge`, `runner.auth.verify`, `runner.key.rotation`.

### 5.1 EnrollmentRedeemPayload / EnrollmentRedeemResult

Payload:

| Field | Wire type | Required | Nullable | Constraints |
|---|---|---:|---:|---|
| `computer_id` | UUID string | yes | no | SEM-issued Computer identity (from enrollment code issuance) |
| `enrollment_code` | string | yes | no | `<computer_id>.<base64url(32B) no pad>`; must parse and match `computer_id` (else `CODE_MALFORMED`) |
| `public_key` | string | yes | no | standard Base64 (padded) of 32 raw Ed25519 public-key bytes |
| `algorithm` | string | yes | no | exactly `"ed25519"` |
| `runner_metadata` | JSON value (object) | no | no | non-sensitive install metadata (versions, OS); serialized size ≤ 4096 bytes; never contains secrets |

Result (201 fresh / 200 idempotent replay):

| Field | Wire type | Required | Nullable | Constraints |
|---|---|---:|---:|---|
| `request_id` | UUID string | yes | no | echo |
| `computer_id` | UUID string | yes | no | confirmed identity |
| `runner_id` | UUID string | yes | no | new registration identity |
| `key_version` | integer | yes | no | `1` on first enrollment; active version on replay |
| `enrolled_at` | string (RFC 3339 UTC) | yes | no | commit timestamp |
| `replay` | boolean | yes | no | `true` = idempotent replay of the same `request_id` |

Semantics: one active Runner per Computer (database partial unique index; second active attempt → 409 `COMPUTER_ALREADY_HAS_RUNNER`). Replay of the same `request_id` with the same payload is idempotent (200, same result); same `request_id` with different payload → 409 `PAYLOAD_CONFLICT`. Exact replay of a *completed* enrollment with a *new* `request_id` also returns `COMPUTER_ALREADY_HAS_RUNNER` — Runners must retry with the original `request_id`, never re-enroll.

### 5.2 AuthChallengePayload / AuthChallengeResult

Payload: `computer_id` (UUID), `purpose` (enum `authenticate` | `key_rotation` | `data_session`).

Result (200):

| Field | Wire type | Required | Nullable | Constraints |
|---|---|---:|---:|---|
| `envelope` | object | yes | no | see below |
| `canonical_transcript` | string (JSON text) | yes | no | JCS of the Runner PoP transcript (without `kind`); informational — clients MUST rebuild bytes themselves |
| `sem_service` | object | yes | no | `{key_id: string, signature: string}`; Ed25519 signature (standard Base64, 64 B) by SEM Service Identity Key over the challenge-envelope transcript |

`ChallengeEnvelope`:

| Field | Wire type | Required | Nullable | Constraints |
|---|---|---:|---:|---|
| `challenge_id` | UUID string | yes | no | single-use handle |
| `purpose` | enum | yes | no | echoes request |
| `computer_id` | UUID string | yes | no | requested Computer |
| `runner_id` | UUID string | yes | no | the active Runner of that Computer |
| `key_version` | integer | yes | no | active key version to be proven |
| `nonce` | string | yes | no | 32 CSPRNG bytes, base64url **no padding** (43 chars) |
| `issued_at` / `expires_at` | integer | yes | no | unix seconds; `expires_at = issued_at + 60` |

Semantics: challenge is single-use (consumed at verification), 60-second TTL, bound to `(computer_id, active runner, active key_version, purpose, authority)`. Purpose mismatch → 400 `CHALLENGE_PURPOSE_MISMATCH`; Computer mismatch → 400 `CHALLENGE_COMPUTER_MISMATCH`.

### 5.3 AuthVerifyPayload / AuthVerifyResult

Payload: `challenge_id` (UUID), `nonce` (base64url echo of the challenge nonce), `signature` (standard Base64 of 64-byte Ed25519 signature over `SEM-RUNNER-HTTP-AUTH-V1\n || JCS(transcript)`).

PoP transcript (JSON object, canonicalized with RFC 8785 JCS restricted to ASCII strings and integers ≤ 2^53−1):

```json
{
  "audience": "sem-runner-channel-v1",
  "authority": "<SEM_RUNNER_PUBLIC_AUTHORITY>",
  "purpose": "authenticate",
  "computer_id": "<uuid>",
  "runner_id": "<uuid>",
  "key_version": 3,
  "challenge_id": "<uuid>",
  "nonce": "<base64url nonce>",
  "issued_at": 1795608000,
  "expires_at": 1795608060
}
```

Key-rotation proofs use the same transcript plus a `rotation` member: `{"request_id": "<uuid>", "new_public_key": "<std base64 32B>", "new_key_version": <current+1>}`.

Result (200): `computer_id`, `runner_id`, `key_version`, `authenticated_at` (RFC 3339 UTC), `assertion_canonical` (string, JCS of the assertion transcript), `sem_service` (`{key_id, signature}`).

`assertion_canonical` parses to:

```json
{
  "kind": "identity_assertion",
  "audience": "sem-identity-assertion-v1",
  "assertion_id": "<uuid>",
  "computer_id": "<uuid>",
  "runner_id": "<uuid>",
  "key_version": 3,
  "authenticated_at": 1795608000,
  "expires_at": 1795608300
}
```

Assertion TTL: 300 s (`ASSERTION_TTL_SECONDS`). Nonce mismatch is folded into `SIGNATURE_INVALID` (fail-closed, no distinguishing oracle). Note the signature in `canonical_transcript`'s `sem_service` signs the challenge-envelope transcript (`kind: "challenge"` added), not the bare PoP transcript — clients verify each transcript separately.

### 5.4 KeyRotationPayload / KeyRotationResult

Payload: `computer_id`, `challenge_id`, `nonce`, `new_public_key` (std Base64, 32 B), `new_key_version` (MUST be `current_key_version + 1`), `signature` (PoP over the rotation transcript, signed by the **old** key).

Result: same shape as EnrollmentRedeemResult with `rotated_at` instead of `enrolled_at` (201 fresh / 200 replay).

Semantics: atomic switch of the active key version after old-key proof succeeds. Concurrent rotations: exactly one wins; losers get 412 `STALE_KEY_VERSION` (or 409 on replay conflict). Rotation invalidates all data-channel sessions bound to the old `key_version` immediately. `request_id` is the idempotency anchor.

### 5.5 Identifiers and timestamps

- UUIDs: standard string form, SEM-issued (ComputerId/RunnerId/challenge/assertion/session/operation ids). Runners never mint these.
- `request_id`: Runner-generated UUID; idempotency anchor (§8).
- Timestamps: unix seconds (integer) inside transcripts/envelopes/assertions; RFC 3339 UTC strings in `enrolled_at`/`rotated_at`/`authenticated_at`. All clock authority is SEM's; Runners must not skew-check against local time for validity (only against received values).

### 5.6 Canonical JSON and encoding profile

- Canonicalization: RFC 8785 JCS restricted to ASCII strings and integers ≤ 2^53−1 (no floats, no non-ASCII in transcripts). Implemented by both sides (`sem` `crates/sem-protocol/src/canonical.rs`; Linux client `canonical.rs`).
- Domain separation: Runner proofs prefixed with `SEM-RUNNER-HTTP-AUTH-V1\n`; SEM-signed objects (challenge envelope, identity assertion, data-channel session) prefixed with `SEM-RUNNER-ASSERTION-V1\n`.
- Base64 profiles: raw keys/signatures = standard Base64 **with** padding; nonces/enrollment-code random component = base64url **without** padding.

### 5.7 Complete examples

See [fixtures/runner-identity-samples.json](fixtures/runner-identity-samples.json) for full valid request/response pairs per endpoint, a negative example (`CODE_MALFORMED` on a malformed code), a replay example (200 with `replay: true`) and the error envelope shape. Error envelope example:

```json
{
  "message_id": null,
  "in_reply_to": null,
  "error": {
    "code": "CODE_EXPIRED",
    "class": "protocol",
    "retryable": false,
    "retry_after_ms": null,
    "detail": "enrollment code expired",
    "execution_id": null,
    "expected_sequence": null,
    "binding_epoch": null
  }
}
```

## 6. Identity, authority and permissions

- Caller identity: an un-enrolled installer (redeem, by code knowledge) or an enrolled Runner (by key proof). No human identity traverses this protocol.
- Service identity: SEM signs all security-relevant responses with the Service Identity Key; Runners pin its public key via deployment config and verify `key_id` continuity.
- Authentication: code knowledge once, PoP every time. Authorization: none at this layer — activation/revocation is SEM-local administrative state (§9).
- Scope: infrastructure identity only. Delegation: none. A Runner identity does not authorize any AI-PM business action; the Harness uses separate MCP identity.
- Read/mutate: all four operations are mutating (redeem/rotate) or consume single-use state (challenge/verify); none is a read-only query.
- Audit: every action writes an append-only identity audit event (`identity_audit_event`; admin/rotation/session actions recorded with operator, reason, key_version, transport).
- Runner local persistence (client requirement): private key + `(computer_id, runner_id, key_version)` in platform-protected storage (Windows DPAPI-class store; Linux root-owned file store with fsync). Private key MUST NOT appear in logs, argv, env, or workspace files. Restart must recover the same identity; missing/corrupt key → operator recovery procedure, never silent re-enrollment.

## 7. Errors and rejection behavior

Canonical envelope: §5.7. `error.class ∈ {protocol, conflict, transient}`; `retryable` mirrors the HTTP 5xx property but callers MUST branch on `status + code`, never on the boolean alone; unknown code ⇒ treat as non-retryable protocol failure.

| HTTP | Code | Meaning | Retryable | May have taken effect? | Caller action |
|---|---|---|---:|---:|---|
| 200 | (success, `replay: true`) | idempotent replay | — | yes (originally) | treat as success |
| 201 | (success) | committed | — | yes | persist result atomically |
| 400 | `PAYLOAD_INVALID` | malformed envelope/field (incl. TTL out of bounds) | no | no | fix request |
| 400 | `VERSION_UNSUPPORTED` | wrong `message_type`/`schema_version` | no | no | fix request; check deployed version |
| 400 | `CODE_MALFORMED` | code unparsable or not bound to `computer_id` | no | no | operator reconciliation |
| 400 | `KEY_INVALID` | public key not 32 B / unparsable | no | no | fix key generation |
| 400 | `ALGORITHM_UNSUPPORTED` | `algorithm != ed25519` | no | no | fix request |
| 400 | `METADATA_TOO_LARGE` | `runner_metadata` > 4096 B | no | no | shrink metadata |
| 400 | `CHALLENGE_PURPOSE_MISMATCH` | challenge purpose ≠ operation | no | no | request correct challenge |
| 400 | `CHALLENGE_COMPUTER_MISMATCH` | challenge Computer ≠ request Computer | no | no | re-request challenge |
| 400 | `AUTHORITY_MISMATCH` | Host ≠ canonical authority | no | no | fix ingress/base URL; never retry unchanged |
| 401 | `SIGNATURE_INVALID` | PoP signature/nonce invalid | no | no | stop; investigate transcript/key/authority/clock |
| 403 | `TRUSTED_INGRESS_REQUIRED` | not via trusted TLS ingress (https mode) | no | no | fail closed; fix deployment |
| 404 | `CODE_UNKNOWN` / `COMPUTER_UNKNOWN` / `RUNNER_UNKNOWN` / `CHALLENGE_UNKNOWN` | unknown handle | no | no | operator reconciliation |
| 409 | `CODE_REVOKED`, `CODE_ALREADY_CONSUMED`, `COMPUTER_ALREADY_HAS_RUNNER`, `COMPUTER_RETIRED`, `RUNNER_NOT_ACTIVE`, `PAYLOAD_CONFLICT`, `CHALLENGE_ALREADY_USED` | state conflicts | no | no (CODE_*: maybe consumed elsewhere) | do not auto-create identity; reconcile |
| 410 | `CODE_EXPIRED` / `CHALLENGE_EXPIRED` | lifetime elapsed | no | no | new code/challenge required |
| 412 | `STALE_KEY_VERSION` | key version not current (rotation race) | no | no | reload registration; reconcile; never retry blind |
| 503 | `RUNNER_CHANNEL_DISABLED` / `AUTHORITY_NOT_CONFIGURED` / `TRUSTED_INGRESS_REQUIRED`(unconfigured) | channel/deployment not ready | retryable (later) | no | back off; **never downgrade to insecure mode** |
| 500 | `INTERNAL_STORAGE_FAILED` | storage failure | retryable with same anchor | **unknown** | retry same `request_id` after backoff; if conflict persists, escalate |

Unknown-error behavior: any unrecognized `code` with 5xx → treat as retryable-with-anchor; with 4xx → treat as fatal protocol failure and stop.

## 8. Deadlines, retry and idempotency

- Client deadlines: connect ≤ 5 s, response ≤ 10 s (guidance; challenges/assertions tolerate NTP-normal skew ±60 s).
- Server deadline: single-transaction execution; no partial commit states.
- Retryable failures: 5xx only. Backoff: exponential 1 s → 2 s → 4 s (cap 30 s) with full jitter; max 5 attempts or 10 minutes, then operator escalation.
- Non-retryable: all 4xx (values are deterministic, not transient).
- Idempotency anchors: `request_id` (redeem, rotation). Challenge/verify are single-use by design — a failed verify may be retried only while the challenge is unexpired and unconsumed; otherwise request a new challenge.
- Deduplication: server-side, keyed by `request_id` + payload hash; duplicate-with-same-payload returns the original result (200); duplicate-with-different-payload → 409.
- Delivery guarantee: command semantics are effectively-once **per anchor**; there is no message stream on this channel.
- Cancellation: none; expiry and revocation only.

## 9. Ordering and state machine

Full diagrams: [SEM-RUNNER-STATE-MACHINES.md](SEM-RUNNER-STATE-MACHINES.md). Summary (owner: SEM, in PostgreSQL):

| Current state | Input/event | Next state | Duplicate/stale behavior |
|---|---|---|---|
| Computer `active`, no Runner | redeem (fresh anchor) | Runner `active` v1 | exact replay → same result |
| Computer `active`, Runner `active` | redeem (new anchor) | rejected | 409 `COMPUTER_ALREADY_HAS_RUNNER` |
| Runner `active`, key vN | rotation proof vN→vN+1 | Runner `active` key vN+1; vN revoked; sessions of vN dead | concurrent loser → 412 `STALE_KEY_VERSION`; replay → same result |
| Runner `active` | admin revoke | Runner `revoked` | all auth/data calls → 409 `RUNNER_NOT_ACTIVE` / 403 `SESSION_REVOKED` |
| Computer `active` | admin retire | Computer `retired` | further enrollment → 409 `COMPUTER_RETIRED` |

Terminal states: `revoked` (Runner) and `retired` (Computer) reopen only through operator recovery procedures, never through the Runner HTTP channel.

Device reinstallation (Proposed contract detail, implemented administratively): the old Computer/Runner is revoked/retired by an operator, a new Computer + enrollment code is issued, and the reinstalled Runner enrolls as a fresh identity. There is **no** automatic identity resurrection or same-ComputerId re-enrollment over HTTP.

Environment/capability declaration (Windows/Linux consistency): `runner_metadata` carries `{"runner_version": "...", "os": "windows"|"linux", ...}` — informational only; it does not gate identity operations. Platform differences never change identity semantics; dispatch-capability differences are expressed in the data channel's heartbeat/resource model, not here.

## 10. Versioning and compatibility

- Version location: envelope `schema_version` (integer, currently 1) + `message_type` strings. Mismatch → 400 `VERSION_UNSUPPORTED`.
- Backward-compatible (no version bump): adding optional response fields; adding new error codes (consumers must handle unknown codes); tightening `detail` text.
- Breaking (requires major version + migration record): changing/removing any field, changing transcript shape (breaks signatures), changing base64 profiles, changing TTL constants' meaning, adding a new required request field.
- Deprecation window: minimum one release cycle with both versions served.
- Rollback: protocol changes must be reversible to the prior `schema_version` envelope; SEM serves V1 until all enrolled Runners have migrated.
- Current supported version: exactly `{schema_version: 1}`.

## 11. Observability and operations

- Correlation: `request_id` is echoed in results and written to audit events; clients log it. (The platform channel's `x-sem-request-id` signature headers do not apply to the Runner channel.)
- Required log fields (both sides): `request_id`, `computer_id`, `runner_id`, `key_version`, endpoint, outcome code. **Never log**: private keys, enrollment code random component, nonce raw bytes in transit logs are acceptable but signatures/sessions should be logged by id only.
- Metrics (provider): per-endpoint outcome counters by code; challenge issue/consume ratio; rotation attempts/wins/stale.
- Audit events: append-only `identity_audit_event` covering redeem, rotation, session issue, session revoke (admin/rotation), recovery actions.
- Support trace: given `request_id`, query `identity_audit_event` for the full action chain.
- Redaction: error `detail` strings must not echo Host values, codes, or key material (server already complies — mismatch errors never echo the Host value).

## 12. Conformance and testing

- Provider contract tests: `sem` `crates/sem-infrastructure/tests/runner_identity_auth_rotation.rs` (+ live-socket suite), protocol validator cross-checking OpenAPI ↔ error codes ↔ fixtures.
- Consumer contract tests (updated 2026-12-21, DEV-TASK-113): Linux client merged to `linux-runner` main as `ae3d478` (`feat/linux-sem-identity-r2`; independent R2 security review in `sem` `docs/reviews/LINUX_RUNNER_SECURITY_REVIEW.md` — 2×P1 fixed at `7d90146`, 2×P2 recorded); ~35 SEM identity tests. Windows client merged via PR #13 (`window-runner` main `0edb7bb`); SEM client deterministic tests 12/12 at `f76138c`, full C# suite 268/268 with the resident loop at `d7d159f`. Cross-platform vector equality: `runner-identity-crypto-v1.json` is sha256 byte-identical between both runner repositories (`01b54f84…`). **A live bilateral green run against a real sem-server remains outstanding** — deterministic tests do not substitute for it (§14 ID-1).
- Test vectors: `linux-runner` `tests/fixtures/runner-identity-crypto-v1.json` (real Ed25519/JCS vectors; byte-identical copy consumed by `window-runner`), `tests/fixtures/runner-identity-v1-fixtures.json` (shape fixtures); central message samples [fixtures/runner-identity-samples.json](fixtures/runner-identity-samples.json).
- Required cases: JCS byte-equality; domain separation negative (wrong prefix); nonce expiry/single-use; purpose/computer mismatch; authority mismatch; invalid signature; enrollment replay + conflict; rotation race (one winner, loser 412); stale key version rejection; session-of-old-key-version rejection (see [SEM-RUNNER-CONFORMANCE-TESTS.md](SEM-RUNNER-CONFORMANCE-TESTS.md) scenarios I-1…I-14).
- Reproducible environment: `sem-server` against PostgreSQL (sqlx test harness); Linux client against the same server over loopback with `SEM_RUNNER_CHANNEL_MODE=internal-http`.

## 13. Rollout and migration

- Provider-first: SEM endpoints are live behind the default-disabled gate; enabling requires explicit deployment configuration.
- Consumer-first blocks: closed — both Runner identity clients are implemented (Linux merged `ae3d478`, Windows merged PR #13 `0edb7bb`); the outstanding consumer work is the live bilateral green run (ID-1).
- Feature flags: `SEM_RUNNER_CHANNEL_MODE` is the sole gate; no dual-version period is needed while V1 is the only version.
- Data migration: none (identity tables already migrated 0002/0003/0004/0007/0008).
- Rollback: disable the channel (`disabled` mode) — fail-closed, no partial state.
- Deprecation: n/a for initial activation.

## 14. Open questions and decisions

| ID | Question | Owner | Blocking? | Resolution/evidence |
|---|---|---|---:|---|
| ID-1 | Wire-freeze requires bilateral/cross-platform conformance evidence (Linux client merge + Windows client implementation + shared-vector green run) | SEM owner + both Runner owners | closed 2026-12-21 (Owner ruling: core bilateral live conformance PASS on both platforms per result/DEV-TASK-113/LIVE-CONFORMANCE-2026-12-21.md - I-1/I-7/I-10 + D-1/D-2/D-3/D-4; negative scenarios covered by deterministic tests; delivery-dependent scenarios deferred to D-1 platform integration) | `RUNNER-IDENTITY-PROTOCOL-REVIEW.md` "NOT APPROVED FOR PROTOCOL FREEZE"; client merge + implementation achieved 2026-12-15→21 (Linux `ae3d478`, Windows `0edb7bb`/`d7d159f`; shared vectors byte-identical) — live evidence archived |
| ID-2 | Residual review P1-class closure confirmation on the identity channel (authority gate done; remaining findings disposition) | SEM owner | closed 2026-12-21 (Owner ruling: residual P1s recorded as bounded-open with compensating controls — RIV1-P1-02 HTTPS-is-operator-assertion [TLS itself owner-deferred past SEM 2.0, ID-3], RIV1-P1-03 lost-key recovery lacks an independent isolation-evidence source [documented post-2.0 integration point], RIV1-P1-05 service-key ops runbook TBD; compensating controls = channel default-disabled fail-closed gate + production enrollment separately gated. RIV1-P1-01 fixed in PRs #14/#15 `e2d04ac`; RIV1-P1-04 comment fix in `1ea052f`; P2s tracked in the security review) | reviews: `sem` `docs/protocol/review/RUNNER-IDENTITY-PROTOCOL-REVIEW.md` + `RUNNER-IDENTITY-SECURITY-REVIEW.md` |
| ID-3 | Trusted TLS ingress design (model, cert chain, token injection) before real-environment enrollment is Active | SEM owner | yes (for production use) | deferred past SEM 2.0 by owner (`AGENTS.md` rule 2); `https` mode gate exists but is unverified |
| ID-4 | Service Identity Key rotation procedure (key_id rollover cadence, pinned-key update path) | SEM owner | no (documented later) | `service_key.rs` exists; rotation runbook TBD |
| ID-5 | Enrollment code issuance CLI surface finalization (flags/admin UX) | SEM owner | no | admin CLI exists; exact operator result TBD |

## 15. Change history

| Version | Date | Change | Compatibility | Approver/evidence |
|---|---|---|---|---|
| 0.1.0 | 2026-12-03 | Initial central extraction (inventory only) | Not active | registry commits |
| 1.0.0-draft.2 | 2026-12-15 | Draft referencing SEM implementation; transport gate pending | Not active | survey `949bbc8` |
| 1.0.0-draft.3 | 2026-12-15 | Full behavioral contract from SEM source + owner Scheme A ratification; per-item Existing/Verified vs Proposed labels; fixtures linked | Not active; wire-freeze blocked by §14 ID-1/ID-2 | this repository's protocol task, 2026-12-15 |
| 1.0.0-draft.4 | 2026-12-21 | Consumer-evidence refresh: both platform identity clients implemented and merged (Linux `ae3d478`, Windows PR #13 `0edb7bb` + resident loop `d7d159f`); deterministic shared-vector conformance recorded; §12/§13/§14 evidence updated; wire-freeze gates ID-1/ID-2 unchanged (live bilateral green run + residual review disposition outstanding) | No semantic change | DEV-TASK-113 |
| 1.0.0 | 2026-12-21 | **Approved**: all §14 gates closed (ID-1 core bilateral live PASS both platforms + ID-2 bounded-open ruling); negatives by deterministic tests; production enrollment separately gated (ID-3) | Wire frozen at schema_version 1 | Owner rulings 2026-12-21 |
| 1.0.0-draft.4 (ruling errata, same day) | 2026-12-21 | §14 ID-2 CLOSED — Owner ruling records residual P1s (RIV1-P1-02/03/05) as bounded-open with compensating controls (default-disabled channel gate; production enrollment separately gated); fixed P1-01/P1-04 evidence cited. Remaining wire-freeze gate: ID-1 (live bilateral green run) | No semantic change | Owner ruling 2026-12-21 (this session) |
