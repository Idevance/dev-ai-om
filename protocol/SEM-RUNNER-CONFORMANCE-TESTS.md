# SEM ↔ Runner Protocol — Cross-Platform Conformance Test Specification

- Date: 2026-12-15
- Status: **Supporting specification for IVP-SEM-RUNNER-IDENTITY-001 / IVP-SEM-RUNNER-DATA-001; Draft.** Scenarios are normative requirements for promotion to Approved/Active; the harness itself is future work.
- Applies to: SEM provider suite + Windows Runner client + Linux Runner client. **The same scenario table and the same JSON fixtures run on both platforms.**
- Shared fixtures: [fixtures/runner-identity-samples.json](fixtures/runner-identity-samples.json), [fixtures/runner-data-samples.json](fixtures/runner-data-samples.json) (canonical message samples; placeholders where signatures require per-run key material). Real Ed25519/JCS vectors live in the implementation repos (`linux-runner feat/linux-sem-identity-r2 tests/fixtures/runner-identity-crypto-v1.json`; SEM repo's session-crypto vectors pattern).
- Test environment: sem-server + PostgreSQL, `SEM_RUNNER_CHANNEL_MODE=internal-http`, loopback or controlled LAN, canonical authority configured. No TLS is required (and none is claimed).

Conventions per scenario: **Initial** = server + runner precondition; **Input** = exact request(s); **Expect** = required observable behavior; **State** = required persisted/observable state after; **Err** = expected error (HTTP + code) when applicable; **Accept** = pass criteria. Codes reference the [error table](SEM-RUNNER-ERROR-CODES.md).

## A. Identity channel scenarios (IVP-SEM-RUNNER-IDENTITY-001)

### I-1 First enrollment (happy path)
Initial: computer `C1` `active`, enrollment code valid, no runner. Input: redeem (fresh `request_id`, valid key). Expect: 201 with `{computer_id: C1, runner_id: R1, key_version: 1, replay: false}`. State: `runner R1 active`; audit row. Accept: result persisted by client before any further call.

### I-2 Enrollment idempotent replay
Initial: I-1 done. Input: exact same redeem bytes (same `request_id`, same payload). Expect: 200, same result, `replay: true`. State: unchanged. Accept: no second runner row; no new key version.

### I-3 Enrollment conflicting replay
Initial: I-1 done. Input: same `request_id`, different `public_key`. Expect: 409 `PAYLOAD_CONFLICT`. Accept: original registration intact.

### I-4 Duplicate enrollment of a bound computer
Initial: I-1 done; new `request_id`, new key, valid (but already consumed) code or fresh code on same computer. Expect: 409 `COMPUTER_ALREADY_HAS_RUNNER`. Accept: no new runner row.

### I-5 Malformed / unknown / expired / revoked / consumed code
Input: codes violating each condition. Expect: 400 `CODE_MALFORMED` (unparsable/computer mismatch); 404 `CODE_UNKNOWN`; 410 `CODE_EXPIRED`; 409 `CODE_REVOKED`; 409 `CODE_ALREADY_CONSUMED`. Accept: exact code match, no state change.

### I-6 Unauthenticated channel access
Initial: channel disabled (default deployment). Input: any endpoint. Expect: 503 `RUNNER_CHANNEL_DISABLED`. Accept: client backs off, no downgrade attempt. Variant: https mode without token → 403/503 `TRUSTED_INGRESS_REQUIRED`; wrong `Host` → 400 `AUTHORITY_MISMATCH` (no echo of Host value in `detail`).

### I-7 Normal authentication challenge + verify
Initial: R1 active. Input: challenge (`purpose=authenticate`) → PoP verify. Expect: 200 challenge with signed envelope (60 s TTL); verify returns assertion (300 s TTL) with `sem_service.signature` valid over `assertion_canonical`. Accept: client rebuilds both transcripts byte-exactly (JCS) and verifies service signatures; wrong-purpose or wrong-computer challenges get 400 `CHALLENGE_PURPOSE_MISMATCH` / `CHALLENGE_COMPUTER_MISMATCH` in variants.

### I-8 Challenge expiry and single-use
Input: verify twice with same challenge; verify after 60 s. Expect: second verify 409 `CHALLENGE_ALREADY_USED`; expired 410 `CHALLENGE_EXPIRED`. Accept: nonce never reusable.

### I-9 Authentication failure (signature)
Input: verify with signature over tampered transcript / wrong key. Expect: 401 `SIGNATURE_INVALID` (nonce mismatch also maps here — accept both foldings). Accept: no assertion issued; no distinguishing oracle between nonce and signature failure.

### I-10 Normal key rotation
Initial: R1 active key v1. Input: challenge (`key_rotation`) → signed rotation to v2. Expect: 201, `key_version: 2`. State: v2 active, v1 revoked; data sessions bound to v1 dead (403 `SESSION_REVOKED`). Accept: ComputerId/RunnerId unchanged.

### I-11 Concurrent key rotation (exactly one winner)
Initial: R1 active key v2; two rotations to v3 launched in parallel. Expect: exactly one 201; the other 412 `STALE_KEY_VERSION`. Accept: final state = exactly one active key (v3), one winner in audit.

### I-12 Revoked runner / retired computer access
Initial: R1 revoked (admin) / C1 retired. Input: challenge or redeem. Expect: challenge → 409 `RUNNER_NOT_ACTIVE`; redeem → 409 `COMPUTER_RETIRED` (or `CODE_REVOKED` for its codes). Accept: no identity resurrection path over HTTP.

### I-13 Unsupported version / unknown message type
Input: `schema_version: 2`, or unknown `message_type`. Expect: 400 `VERSION_UNSUPPORTED`. Accept: deterministic, no state change.

### I-14 Windows/Linux identity conformance
Input: both platform clients run I-1…I-13 against the same server and the same fixture files. Accept: byte-identical transcript reconstruction (JCS vectors green on both), identical error-code handling, local protected-store behaviors per platform (DPAPI-class vs root-owned fsync store) verified by platform-local unit tests.

## B. Data channel scenarios (IVP-SEM-RUNNER-DATA-001)

### D-1 Session issuance happy path
Initial: R1 active. Input: challenge (`data_session`) → session PoP. Expect: 201 with session (600 s TTL), verifiable `sem_service` signature over `session_canonical`. Accept: subsequent calls with `x-sem-runner-session` succeed; header duplicated/missing → 401 `SESSION_UNKNOWN`.

### D-2 Session replay and conflict
Input: same `request_id`+payload → 200 same session; same `request_id`+different payload → 409 `PAYLOAD_CONFLICT`. Accept: no second session row; challenge not double-consumed.

### D-3 Session expiry / key-version invalidation / revocation
Expect: expired session → 410 `SESSION_EXPIRED`; session used after rotation → 403 `SESSION_REVOKED` ("superseded key version"); admin revoke → 403. Accept: fail-closed on every protected endpoint, including in-flight long polls (session invalidation terminates a held poll immediately with the same code).

### D-4 Unauthorized/foreign access
Initial: R1, R2 with sessions. Input: R2's session addresses a delivery owned by R1. Expect: 404 `DELIVERY_UNKNOWN` (no existence oracle). Accept: no content leak; identical response for truly-absent ids.

### D-5 Normal heartbeat
Input: heartbeat `{healthy, accepting_work: true, draining: false, active_execution_count: 0}` every 15 s. Expect: 200 with server `received_at` + `session_expires_at`. Accept: eligibility precondition met (`last_beat_at` fresh).

### D-6 Heartbeat staleness (dispatch gate)
Initial: no heartbeat for > 45 s (liveness floor). Input: poll (with a queued delivery for R1). Expect: 200 empty (no claim). Accept: `failed`/`unknown` supervisor states and `accepting_work=false`/`draining=true` also block claims (same poll); stale resource report (>120 s) blocks equally. Release handover, if pending, is **still delivered** (not eligibility-gated).

### D-7 Resource report validity
Input: valid report with `{"value": …}` and `{"unavailable": "…"}` fields; invalid variants (two-key metric, non-number value, empty reason, `null` where absent required). Expect: 201 / 400 `PAYLOAD_INVALID` respectively. Accept: keep-last-N retention (older rows pruned); latest sample drives freshness.

### D-8 Normal delivery claim (requires dispatch bridge)
Initial: queued delivery for R1 (fixture injection while D-1 dispatch creation is Proposed; a real dispatch path replaces injection when implemented), R1 eligible. Input: poll `wait_ms=30000`. Expect: 200 with one `DeliveryOffer` (id/epoch/profile/prompt/correlation/created_at). State: delivery `delivered`; execution bound (runner_id, epoch) atomically. Accept: claim timestamp ordering (oldest first); prompt ≤ 4 MiB enforced (larger fixtures never claimed).

### D-9 Duplicate claim / double polling
Input: two concurrent polls from the same runner (two sessions). Expect: exactly one poll receives the delivery; the other returns empty. State: exactly one binding; C3 holds. Accept: no deadlock, no double `delivered`.

### D-10 Receipt (accept + duplicate + wrong state)
Input: receipt after claim → 200 `accepted`; repeat → 200 `duplicate`; receipt a `retracted` delivery → 409 `DELIVERY_ALREADY_TERMINAL`; receipt unknown/foreign id → 404 `DELIVERY_UNKNOWN`. Accept: exactly-once transition semantics.

### D-11 Observations (started / exited / uncertain, idempotency, fencing)
Input: `started` (with `process_identity`, no exit) → 201; repeat same `observation_id` → 200 `duplicate`; same id different payload → 409 `OBSERVATION_CONFLICT`; `exited` with tagged union (code/signal/unknown) → 201; `started` with exit → 400; `uncertain` without reason → 400; observation with wrong epoch → 412 `STALE_BINDING_EPOCH`; observation on terminal delivery → 409. Accept: shape matrix from the data protocol §5.6 enforced; unresolved `uncertain` blocks new claims for that runner (verify with a follow-up poll).

### D-12 Disconnect during execution (uncertainty quarantine)
Initial: R1 executing (receipt accepted). Input: R1 stops calling (network loss). Expect: SEM reports nothing as exited; heartbeat staleness only removes dispatch eligibility; slot stays occupied (C3 non-terminal delivery). When R1 returns (new session) and reports `uncertain` → accepted, and new dispatch stays frozen until operator resolution. Accept: **no automatic reassignment ever occurs**; release of the slot requires explicit operator action (currently out of V1).

### D-13 Runner restart
Input: R1 process restart (new `boot_id`) → re-auth → new session → journal replay: receipt resend (200 duplicate), observation resend (200 duplicate). Expect: identity preserved (no re-enrollment). Accept: pending (unreceipted) delivery is re-offered on next poll exactly once.

### D-14 SEM restart
Input: restart SEM between claim and receipt. Expect: committed state survives (delivery stays `delivered`); in-flight poll clients see connection drop → retry poll → delivery not re-offered (already `delivered`, awaiting receipt). Accept: no state regression; sessions survive (durable rows); expired ones re-authenticate.

### D-15 Cancellation / release flows
Initial: (a) delivery `queued`; (b) delivery `receipt_accepted`. Input: platform release on the execution. Expect: (a) delivery → `retracted`, poll returns empty forever, slot freed; (b) next poll returns the `ReleaseOffer` exactly once (release_id, epoch). Accept: Runner stops the bound process and reports observations; late observations with correct epoch on the terminal delivery → 409 `DELIVERY_ALREADY_TERMINAL`; stale-epoch → 412.

### D-16 Illegal message version / unknown type (data)
Input: `schema_version: 2`, unknown `message_type`, unknown field in payload (`deny_unknown_fields`). Expect: 400 `VERSION_UNSUPPORTED` / 400 `PAYLOAD_INVALID`. Accept: deterministic on all six endpoints.

### D-17 Authentication failure on data channel
Input: session PoP with invalid signature; session header forged UUID. Expect: 401 `SIGNATURE_INVALID` / 401 `SESSION_UNKNOWN`. Accept: no session issued; no partial state.

### D-18 Cross-platform message compatibility
Input: both platform clients exchange the identical fixture JSON set (D-1…D-17 inputs) with the same server. Accept: byte-identical serialization semantics (absent keys stay absent in resource reports), identical enums, identical error handling on both platforms; **no platform-specific field names or meanings anywhere**; OS differences appear only in `process_identity` payload shape and `runner_metadata`/`os` values.

## C. Fixture policy

- Canonical samples in this repo are **shape fixtures** (structural placeholders for signatures), matching the established D-04/identity pattern; real crypto vectors (fixed test seeds, verifiable signatures) live in the SEM implementation repo and are consumed by all three parties' harnesses from there.
- Every scenario above must be traceable to a fixture entry name; harnesses reference fixture entries, not inline JSON.
- When D-8's dispatch bridge lands (Gap D-1), scenarios D-8/D-9/D-15(a) switch from fixture-injected deliveries to deliveries created through the real path; the scenario text does not change.

## D. Promotion gates

| Target status | Requires |
|---|---|
| Proposed (complete candidate) | this document set + owner item closure (DD-2/DD-3 defaults & CLI shape) |
| Approved | §14 ID-1/ID-2 closure + A & B scenarios green on SEM provider suite + at least one Runner client platform |
| Active | Approved + both Runner platforms green on I/D scenarios incl. D-18, plus conformance harness committed in each implementation repo |
