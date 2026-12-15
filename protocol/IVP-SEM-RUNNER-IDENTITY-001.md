# IVP-SEM-RUNNER-IDENTITY-001 — Runner Enrollment and Identity HTTP Protocol

- Status: Draft / implementation and bilateral conformance review pending
- Version: 1.0-draft
- Provider: SEM (Idevance/sem)
- Consumers: Windows Runner and Linux Runner
- OpenAPI: https://github.com/Idevance/sem/blob/main/docs/protocol/openapi/runner-identity-v1-draft.yaml
- Full contract: https://github.com/Idevance/sem/blob/main/docs/protocol/RUNNER-IDENTITY-HTTP-PROTOCOL-V1-DRAFT.md

## 1. Purpose and boundary

Creates and authenticates one SEM-managed infrastructure identity for one installed Runner. It does not authorize business Task access, Project access, Run execution, process launch, workspace access or MCP operations. AI-PM remains the business authorization authority.

| Term | Meaning |
|---|---|
| Computer | SEM-issued infrastructure identity, stable across Runner key rotation |
| ComputerId | Immutable UUID assigned by SEM |
| Runner | One active software registration bound to a Computer |
| RunnerId | SEM-issued UUID for that registration |
| Runner key | Ed25519 keypair generated and retained by Runner |
| Service Identity Key | SEM-owned Ed25519 keypair for signed challenge/assertion envelopes |
| Enrollment code | One-time secret composed of ComputerId and random component |

Source protocol states one active Runner registration per Computer. ComputerId remains unchanged during key rotation.

## 2. Protocol constants

| Item | Draft value |
|---|---|
| API prefix | /internal/runner/v1 |
| Methods | POST for all defined endpoints |
| Content type | application/json; charset=utf-8 |
| schema_version | integer 1 |
| Ed25519 public key | 32 raw bytes |
| Ed25519 signature | 64 raw bytes |
| Enrollment random component | 32 CSPRNG bytes (256-bit) |
| Challenge nonce | 32 CSPRNG bytes |
| Challenge lifetime | 60 seconds |
| Identity assertion lifetime | 300 seconds |
| Runner metadata limit | 4096 serialized UTF-8 bytes |
| Canonical JSON | RFC 8785 JCS, restricted value domain |
| Runner proof domain | UTF-8 SEM-RUNNER-HTTP-AUTH-V1 followed by newline |
| SEM assertion domain | UTF-8 SEM-RUNNER-ASSERTION-V1 followed by newline |
| Runner proof audience | sem-runner-channel-v1 |
| Assertion audience | sem-identity-assertion-v1 |

Enrollment random component and challenge nonce use base64url without padding. Public keys and signatures use standard Base64.

## 3. Endpoints and lifecycle

Paths are relative to /internal/runner/v1.

| Method | Path | Purpose |
|---|---|---|
| POST | /enrollments/redeem | Redeem one-time administrator-issued code and register Runner public key |
| POST | /auth/challenges | Issue single-use proof-of-possession challenge |
| POST | /auth/verifications | Verify Runner proof and authenticate registered identity |
| POST | /keys/rotations | Rotate Runner key by proving possession of current key |

### Enrollment

1. Administrator creates a Computer and one-time enrollment code in SEM.
2. Runner generates its Ed25519 keypair locally; private key never leaves Runner.
3. Runner sends Computer identity, one-time code and public key.
4. SEM validates code status/expiry/consumption and one-active-Runner-per-Computer.
5. SEM commits registration and returns ComputerId and RunnerId.
6. Exact replay of completed enrollment is idempotent; conflicting replay is rejected.

### Challenge and proof of possession

1. Runner requests a challenge for the intended purpose and identity.
2. SEM issues a random nonce valid for 60 seconds.
3. Runner constructs the domain-separated transcript using RFC 8785 JCS and signs with its private key.
4. Runner submits proof.
5. SEM verifies purpose, Computer/Runner binding, expiry, one-time use, configured authority and signature.
6. Successful authentication returns a SEM-signed identity assertion valid for 300 seconds.

### Key rotation

Runner generates replacement key locally, requests a key_rotation challenge, signs the rotation transcript with the old key, and submits replacement public key plus proof. SEM atomically switches active key version only after old-key proof succeeds. ComputerId remains unchanged. Concurrent rotation must produce exactly one successful transition; stale key versions are rejected.

## 4. Authority and request binding

The SEM-configured canonical authority (host and optional port) is included in signed transcripts. Request Host must equal configured authority byte-for-byte; no forwarded-host normalization is permitted. Mismatch returns 400 AUTHORITY_MISMATCH.

The protocol requires HTTPS for real enrollment/operation and prohibits sending enrollment codes over cleartext HTTP. SEM AGENTS.md currently defers HTTPS/TLS termination implementation until SEM 2.0. This is an explicit implementation gate: the draft is not evidence production HTTPS is available. Do not downgrade or mark enrollment Active until the approved trusted ingress/transport arrangement is implemented and verified.

## 5. Error behavior

| HTTP | Error codes / meaning | Client behavior |
|---|---|---|
| 200 | Exact idempotent replay | Treat as success only after identity matches persisted request |
| 201 | Enrollment/rotation committed | Persist result atomically |
| 400 | PAYLOAD_INVALID, VERSION_UNSUPPORTED, CODE_MALFORMED, KEY_INVALID, ALGORITHM_UNSUPPORTED, METADATA_TOO_LARGE, CHALLENGE_PURPOSE_MISMATCH, CHALLENGE_COMPUTER_MISMATCH, AUTHORITY_MISMATCH | Correct request; do not retry unchanged |
| 401 | SIGNATURE_INVALID | Stop and investigate transcript/key/authority/clock |
| 403 | TRUSTED_INGRESS_REQUIRED | Fail closed |
| 404 | CODE_UNKNOWN, COMPUTER_UNKNOWN, RUNNER_UNKNOWN, CHALLENGE_UNKNOWN | Operator reconciliation |
| 409 | CODE_REVOKED, CODE_ALREADY_CONSUMED, COMPUTER_ALREADY_HAS_RUNNER, COMPUTER_RETIRED, RUNNER_NOT_ACTIVE, PAYLOAD_CONFLICT, CHALLENGE_ALREADY_USED | Do not create new identity automatically |
| 410 | CODE_EXPIRED, CHALLENGE_EXPIRED | New code/challenge required |
| 412 | STALE_KEY_VERSION | Reload registration and reconcile |
| 503 | RUNNER_CHANNEL_DISABLED, AUTHORITY_NOT_CONFIGURED | Back off; no insecure downgrade |
| 500 | INTERNAL_STORAGE_FAILED | Outcome may be unknown; retry only with same idempotency anchor where defined |

Exact error envelope and request/response DTOs are in OpenAPI.

## 6. Local persistence

Runner persists private key and registration identity using platform-appropriate protected storage. Private key must not appear in logs, command-line arguments, workspace files or Agent environment. Restart recovers same identity; missing/corrupt key requires operator recovery, not automatic new registration.

## 7. Conformance

Windows and Linux clients run the same wire and cryptographic vectors: JCS, domain separation, Base64 profiles, challenge expiry/one-time use, authority mismatch, invalid signature, enrollment replay/conflict, concurrent key rotation and stale key version.

## 8. Known mismatch

Windows Runner README describes authenticated WSS connection, while SEM README says persistent WSS is deferred to SEM 2.0 and identity draft excludes dispatch/data channel. This protocol covers identity/enrollment only. Resolve the separate data-channel protocol before implementing dispatch.
