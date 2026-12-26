# IVP-SEM-RUNNER-DATA-001 — SEM ↔ Runner Data and Execution Channel (HTTP V1)

- Status: **Approved** (v1.0.0, 2026-12-21: SEM endpoints + D-1 Existing/Verified; both platform clients implemented; core bilateral live conformance green, negatives by deterministic tests; production dispatch remains separately gated). **1.1.0 additive (2026-12-23): heartbeat payload gains optional `host_env` (runner-reported IP/OS/OS-version/arch; §5.2), implemented in lockstep on sem-server + linux-runner**
- Version: `1.1.0 (Approved)`
- Created / Updated: 2026-12-05 (SEM draft) / 2026-12-23 (additive host_env)
- Provider owner: SEM — `Idevance/sem`
- Consumer owner(s): Windows Runner — `Idevance/window-runner`; Linux Runner — `Idevance/linux-runner`
- Protocol type: API (command/observation channel with server-held long polling)
- Transport / binding: HTTP POST + JSON; transport decision: [SEM-RUNNER-TRANSPORT-DECISION-2026-12-15](SEM-RUNNER-TRANSPORT-DECISION-2026-12-15.md) (ratifies owner **Scheme A**, 2026-12-05 — HTTP long-poll; WSS superseded for V1)
- Participating programs: sem-server, window-runner agent, linux-runner agent
- Canonical machine-readable schema: [sem `openapi/runner-data-channel-v1-draft.yaml`](https://github.com/Idevance/sem/blob/main/result/protocol/openapi/runner-data-channel-v1-draft.yaml) + [JSON Schema](https://github.com/Idevance/sem/blob/main/result/protocol/json-schema/runner-data-channel-v1.schema.yaml) + behavioral draft [RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md](https://github.com/Idevance/sem/blob/main/result/protocol/RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md)
- Shared message samples: [fixtures/runner-data-samples.json](fixtures/runner-data-samples.json)
- Identity prerequisite: [IVP-SEM-RUNNER-IDENTITY-001](IVP-SEM-RUNNER-IDENTITY-001.md)
- Status vocabulary note: *Existing/Verified* = implemented on `sem` main (`949bbc8`, 2026-12-15); *Proposed* = designed/target behavior not yet implemented. Nothing here is Approved or Active.

## 1. Purpose and boundaries

- Problem solved: carries infrastructure execution delivery and Runner observations between SEM and Runners: session issuance, application heartbeat, resource telemetry, execution delivery (pull + long poll), delivery receipts, process observations, and release-instruction handover.
- In scope: the six data endpoints, session model, dispatch eligibility, idempotency/fencing rules, state machines, error contract.
- Out of scope (V1, by owner decision): WSS/persistent connections, server push, resource quotas/sandboxing, business Task semantics, log streaming, stdout/stderr forwarding, execution progress events, evidence fetch, reconciliation of `uncertain` executions, Agent→AI-PM MCP provisioning.
- Domain object owners: SEM owns delivery coordination, delivery identity (`delivery_id`), binding epoch, infrastructure execution state. Runner owns local process lifecycle and local process observations. AI-PM owns business Task/Run authorization and completion.
- **Content separation (normative):** the Runner's infrastructure model MUST NOT receive or persist AI-PM business Task content. `prompt` bodies are opaque bootstrap material for the launched Harness. The Harness obtains business context and submits business results through the separately authenticated MCP protocol ([Execution Boundary](../result/认知/执行-边界-SEM-运行器-执行框架-MCP.md)). Consequently **logs, stdout/stderr and progress are not carried by this protocol**: process facts enter as `started`/`exited`/`uncertain` observations; business outputs enter AI-PM via MCP. Any future log/progress channel requires a protocol change record.

## 2. Participants and trust boundaries

| Participant | Role | Repository | Owns |
|---|---|---|---|
| SEM server | Provider | `Idevance/sem` | delivery rows, binding epochs, eligibility state, session registry, release fencing |
| Windows Runner | Consumer | `Idevance/window-runner` | local process supervision, observation facts, session lifecycle |
| Linux Runner | Consumer | `Idevance/linux-runner` | same as Windows Runner |

Trust rules:

1. Session identity derives from [IVP-SEM-RUNNER-IDENTITY-001](IVP-SEM-RUNNER-IDENTITY-001.md): a data session is issued only to an active Runner with a successful PoP (`purpose=data_session`) and is bound to `(computer_id, runner_id, key_version)`.
2. Runner verifies SEM: session issuance returns a signed `session_canonical` + `sem_service` signature; the Runner must verify it (same trust anchor as the identity channel) before use.
3. Possession of a `delivery_id` or `execution_id` grants nothing: every endpoint checks that the delivery belongs to the session's Runner; mismatched ids return 404 `DELIVERY_UNKNOWN` (no existence oracle).
4. Transport gate is the identity channel's gate (mode/authority/ingress token). Same fail-closed semantics; same "never claim transport security" rule.
5. SEM Runner credentials MUST NOT be reused for MCP or AI-PM calls.

## 3. Interaction lifecycle

- Initiator: always the Runner. All operations are Runner-initiated POSTs; SEM never pushes (no server push exists in V1).
- Steady state loop: `sessions` (once per 600 s or after revocation/expiry) → periodic `heartbeats` + `resource-reports` → continuous `executions/poll` (long poll) → on delivery: durable local accept, `executions/receipts`, launch/supervise Harness, `executions/observations` (`started` … `exited`/`uncertain`); `releases` arrive on the same poll response and are honored by the Runner.
- Synchronous vs asynchronous: every HTTP call is synchronous. Execution itself is asynchronous and is tracked through delivery state + observations, not through the poll call.
- Acceptance points: poll response handing a delivery = durable SEM-side transition `queued→delivered` (first-bind-wins binding committed in the same transaction). Receipt = durable `delivered→receipt_accepted`. Observation = durable append-only fact. None of these is a business completion fact (see boundary above).
- Operation identity: `delivery_id` (per delivery), `binding_epoch` (per binding), `observation_id` (Runner-minted per fact), `request_id` (per session issuance).
- Cancellation: platform-initiated release flows through SEM → release offer on poll → Runner must stop and report. There is no Runner-initiated cancel in V1.

## 4. Transport and endpoint

- Base: same canonical authority and gate as the identity channel (`SEM_RUNNER_CHANNEL_MODE`, `SEM_RUNNER_PUBLIC_AUTHORITY`, trusted-ingress token in `https` mode). See Identity Protocol §4; the authority/Host rules are identical.
- All endpoints: `POST`, prefix `/internal/runner/v1/data`, JSON bodies, session header on protected endpoints.

| Method | Path | Auth | Purpose | Status |
|---|---|---|---|---|
| POST | `/data/sessions` | PoP envelope (no session header) | issue data-channel session | Existing/Verified |
| POST | `/data/heartbeats` | session header | application liveness + supervisor admission | Existing/Verified |
| POST | `/data/resource-reports` | session header | host resource snapshot | Existing/Verified |
| POST | `/data/executions/poll` | session header | long-poll deliveries + release handover | Existing/Verified (claim) / Proposed (any real dispatch, see D-1) |
| POST | `/data/executions/receipts` | session header | durable delivery receipt | Existing/Verified |
| POST | `/data/executions/observations` | session header | append-only process facts | Existing/Verified |

- Session header: `x-sem-runner-session: <session_id UUID>` — exactly one value (duplicate/missing → 401).
- Payload limits: prompt body per delivery ≤ 4 MiB (`octet_length`, dispatch-eligibility predicate); request/response JSON otherwise small.
- Long poll: server holds the request up to `wait_ms`, re-checking eligibility every 300 ms internally; returns as soon as a claim succeeds or on deadline with empty arrays.
- No connection state: any in-flight poll dies cleanly on SEM restart/replica loss; clients simply re-poll (§8).

## 5. Wire contract

### 5.0 Envelope

All requests use the identity channel envelope: `{message_type, schema_version, request_id, payload}`, `deny_unknown_fields`, `schema_version` exactly `1`. The session-bearing endpoints additionally require the header; their envelopes' `request_id` is a fresh UUID per call (only `/data/sessions` uses it as an idempotency anchor).

Message types: `runner.data.session`, `runner.data.heartbeat`, `runner.data.resource_report`, `runner.data.execution_poll`, `runner.data.execution_receipt`, `runner.data.execution_observation`.

Field-mapping note (task checklist): `message_id` ≈ `request_id` (idempotency anchor, sessions only); `protocol_version` ≈ `schema_version`; `runner_id`/`computer_id`/`key_version` are established by the session and never repeated per call; `correlation_id` is carried on delivery offers (platform-supplied, may be null); timestamps are unix seconds (`*_at`) unless noted RFC 3339.

### 5.1 Session issuance (`runner.data.session`)

Payload (PoP over challenge with `purpose=data_session`): `computer_id` (UUID), `challenge_id` (UUID), `nonce` (base64url echo), `signature` (std Base64 64 B over the standard auth transcript).

Result (201 fresh / 200 idempotent replay):

| Field | Wire type | Required | Nullable | Constraints |
|---|---|---:|---:|---|
| `session_id` | UUID string | yes | no | opaque handle; goes into the session header |
| `computer_id` / `runner_id` | UUID string | yes | no | session identity tuple |
| `key_version` | integer | yes | no | bound key version; sessions die when it stops being current |
| `issued_at` / `expires_at` | integer | yes | no | unix seconds; TTL 600 s (constant `DATA_SESSION_TTL_SECONDS`) |
| `session_canonical` | string (JSON text) | yes | no | JCS of the session transcript (8 fixed keys: kind, audience, session_id, computer_id, runner_id, key_version, issued_at, expires_at); field-set drift ⇒ verification failure |
| `sem_service` | object | yes | no | `{key_id, signature}` over `SEM-RUNNER-ASSERTION-V1\n || JCS(session_canonical)` |

Idempotency: same `request_id` + same payload hash → 200 with the original session; same `request_id` + different payload → 409 `PAYLOAD_CONFLICT`; concurrent issuance race → loser retries and receives the 200 replay. Issuance is one transaction (challenge consumption + session row + audit row) — a retry after a 5xx may reuse the same `request_id` and payload; the challenge is not lost.

### 5.2 Heartbeat (`runner.data.heartbeat`)

Payload (all required unless marked; unknown fields rejected):

| Field | Wire type | Required | Nullable | Constraints / semantics |
|---|---|---:|---:|---|
| `supervisor_state` | enum `healthy` \| `degraded` \| `failed` \| `unknown` | yes | no | supervisor self-report; `failed`/`unknown` disqualify new dispatch (fail-closed) |
| `accepting_work` | boolean | yes | no | admission gate |
| `draining` | boolean | yes (may default false) | no | set when shutting down; blocks new dispatch; poll still receives releases |
| `active_execution_count` | integer ≥ 0 | yes | no | V1 slot is 0 or 1 (C3) |
| `boot_id` | UUID string | no (default null) | yes | changes on Runner/host restart — restart evidence, never process-exit evidence |
| `runner_monotonic_uptime_ms` | integer | no (default null) | yes | uptime signal |
| `host_env` | object | no (default absent) | n/a | **1.1.0 additive (2026-12-23)**: runner-collected host environment facts — `ip` / `os` / `os_version` / `arch`, each optional string ≤128 chars; sub-object unknown fields rejected. Absent sub-items stay absent (never fabricated as empty strings). SEM stores verbatim under heartbeat override semantics (absent → NULL, no stale retention) and exposes the object on the ops read surface ([IVP-SEM-OPS-001](IVP-SEM-OPS-001.md) §5.6). Implemented in lockstep on sem-server + linux-runner. |

Result (200): `received_at` (unix seconds, **SEM server clock** — freshness decisions use this, never the client's clock) and `session_expires_at` (unix seconds). Heartbeat proves channel liveness and admission state only; it is never process-exit evidence (§4.1 uncertainty principle).

### 5.3 Resource report (`runner.data.resource_report`)

Payload:

| Field | Wire type | Required | Nullable | Constraints |
|---|---|---:|---:|---|
| `sampled_at` | integer | yes | no | Runner sample time, unix seconds (recorded; SEM freshness uses its own `received_at`) |
| `cpu` / `memory` / `runner_load` | object (metric map) | no (default absent) | n/a | each key maps to a **Field**: `{"value": <JSON number>}` xor `{"unavailable": "<non-empty reason>"}` — exactly one key; missing keys mean "not sampled", never faked as 0 |
| `disks` | array | no (default absent) | n/a | entries: `{"path": "<string>", <metric name>: Field, ...}` |

Result (201): `resource_report_id` (UUID, SEM-minted), `received_at` (unix seconds). Retention: keep-last-N per Runner (default N=1); latest-per-runner drives eligibility. Serialization caveat (normative): absent metric keys must remain absent in the raw JSON — typed DTO re-serialization that turns absent into explicit `null` is a protocol violation.

### 5.4 Execution poll (`runner.data.execution_poll`)

Payload: `wait_ms` (integer, default 0, must be within [0, 30000] else 400 `POLL_WAIT_INVALID`).

Result (200) — arrays, each possibly empty:

`deliveries[]` (at most one per poll; V1 single slot):

| Field | Wire type | Required | Nullable | Constraints |
|---|---|---:|---:|---|
| `delivery_id` | UUID string | yes | no | stable delivery identity; dedup key |
| `execution_id` | UUID string | yes | no | infrastructure execution identity (platform channel scope) |
| `binding_epoch` | integer ≥ 1 | yes | no | fencing epoch for this binding; echo required on receipt/observations |
| `harness_profile` | string | yes | no | which Harness profile to launch (Runner-local mapping) |
| `prompt` | object | yes | no | `{content_type: string, body: string}` — opaque to Runner; MUST NOT be interpreted or persisted as business content |
| `correlation_id` | UUID string | no (default null) | yes | platform-supplied correlation |
| `created_at` | string (RFC 3339 UTC) | yes | no | delivery row creation time |

`releases[]` (at most one per poll):

| Field | Wire type | Required | Nullable | Constraints |
|---|---|---:|---:|---|
| `execution_id` | UUID string | yes | no | execution being released |
| `binding_epoch` | integer ≥ 1 | yes | no | current binding epoch |
| `release_id` | UUID string | yes | no | release operation identity (from `release_log`) |

Client rules (normative):

1. Durably record the delivery (id, epoch, prompt) **before** acknowledging: send the receipt only after the local durable write commits.
2. Duplicate `delivery_id` MUST NOT launch a second Harness process (dedup by `delivery_id`; SEM enforces the same via C3).
3. Honor releases: stop the bound process per the release instruction, then report observations as usual. Release handover is not gated by dispatch eligibility (a draining/failed Runner is still told to stop).
4. On poll timeout (200 with empty arrays): immediately re-poll. No state change occurred.

### 5.5 Delivery receipt (`runner.data.execution_receipt`)

Payload: `delivery_id` (UUID). Result (200): `delivery_id`, `receipt` (enum `accepted` | `duplicate`).

Semantics: `delivered → receipt_accepted`, idempotent — replays return `duplicate` with 200. Non-`delivered` states → 409 `DELIVERY_ALREADY_TERMINAL`. Delivery belonging to another Runner → 404 `DELIVERY_UNKNOWN` (no oracle). The receipt proves **durable local acceptance**, not process start.

### 5.6 Execution observation (`runner.data.execution_observation`)

Payload:

| Field | Wire type | Required | Nullable | Constraints |
|---|---|---:|---:|---|
| `observation_id` | UUID string | yes | no | Runner-minted; idempotency key (payload-hash compared) |
| `delivery_id` | UUID string | yes | no | must belong to session Runner |
| `execution_id` | UUID string | yes | no | must match delivery row |
| `binding_epoch` | integer ≥ 1 | yes | no | must match current delivery binding (else 412 `STALE_BINDING_EPOCH`) |
| `observation_type` | enum `started` \| `exited` \| `uncertain` | yes | no | tagged facts; never inferred from connectivity |
| `observed_at` | integer | yes | no | Runner observation time, unix seconds |
| `exit` | object | only for `exited` | yes | tagged union: `{"kind": "code", "code": int}` \| `{"kind": "signal", "signal": int}` \| `{"kind": "unknown"}` — exactly one form |
| `process_identity` | JSON value | required for `started`, forbidden otherwise | yes | exact OS process identity (Linux: pid + /proc starttime; Windows: pid + creation-time) |
| `reason` | string | required for `uncertain`, forbidden otherwise | yes | why the Runner cannot assert start/exit |

Shape rules (server-enforced, deterministic 400 `PAYLOAD_INVALID` on violation): `started` ⇒ `process_identity` present, `exit` absent; `exited` ⇒ `exit` present; `uncertain` ⇒ `reason` present, `exit` absent.

Result (201 fresh / 200 duplicate): `observation_id`, `disposition` (`accepted` | `duplicate`). Same `observation_id` + different payload → 409 `OBSERVATION_CONFLICT`. Terminal delivery (`retracted`/`failed`) → 409 `DELIVERY_ALREADY_TERMINAL`.

Semantic invariants (normative):

- Observations are the **only** source of process facts. Heartbeat absence, session expiry, resource staleness, disconnects and timeouts are never converted into process-exit facts by SEM.
- `uncertain` freezes new dispatch to that Runner (fail-closed) until an operator resolves it; SEM never auto-reassigns. Disconnection with an active execution therefore quarantines the slot rather than freeing it (C3 holds).
- Late/stale messages cannot mutate state: wrong epoch → 412; unknown delivery → 404; duplicate observation → idempotent or 409.

### 5.7 Identifiers, timestamps, ordering

- Ordering scope: deliveries/releases ordered by delivery-row `created_at` (oldest first) within one poll response; there are no sequence numbers in V1. "Out of order" is therefore impossible on the wire; stale *state* conflicts are fenced by `binding_epoch` + state predicates instead.
- Clocks: Runner timestamps (`observed_at`, `sampled_at`) are recorded provenance only. All SEM decisions (freshness, expiry) use SEM's own clock (`received_at`, `last_beat_at`). Runners must use the heartbeat result's server clock to correct skew when scheduling heartbeats against session expiry.

### 5.8 Complete examples

See [fixtures/runner-data-samples.json](fixtures/runner-data-samples.json): full session issuance pair, heartbeat pair, resource report pair (with `unavailable` fields), a poll response with one delivery + one release, receipt accepted/duplicate, all three observation types, and negative examples (expired session, stale epoch, malformed observation).

## 6. Identity, authority and permissions

- Caller identity: session-bound `(computer_id, runner_id, key_version)`; every protected handler re-derives it from the session row (never from client-asserted fields).
- Authentication: PoP at issuance; possession of the session UUID + liveness + key-version currency afterwards. SEM MUST NOT trust `runner_id` from payloads.
- Authorization: session middleware checks runner `active`, session `revoked_at` null, current key version, non-expiry — in that order, fail-closed; long polls re-validate all of it on every internal tick and terminate immediately on any failure (R2-02).
- Scope: the Runner may only see/affect deliveries assigned to itself; no listing of other Runners' work; no environment routing input (Computer selection is Proposed SEM-internal work, D-1).
- Mutating operations: heartbeat/resource upserts, delivery state transitions, observation appends, release handover. None of these are business facts; AI-PM completion flows through MCP/AI-PM only.
- Audit: session issuance/revocation audited in the identity audit trail; delivery/observation facts persist in their own tables as the durable record.

## 7. Errors and rejection behavior

Envelope: same `ProtocolErrorEnvelope` as the identity channel. Additional data-channel codes (with the identity channel's codes still applying at the gate/envelope layer):

| HTTP | Code | Endpoint | Meaning | Retryable | Caller action |
|---|---|---|---|---:|---|
| 400 | `POLL_WAIT_INVALID` | poll | `wait_ms` outside [0, 30000] | no | fix request |
| 400 | `PAYLOAD_INVALID` | all | envelope/field/shape violation (incl. observation shape, resource Field form, bad `sampled_at`/`observed_at`) | no | fix request |
| 400 | `VERSION_UNSUPPORTED` | all | wrong `message_type`/`schema_version` | no | fix request |
| 400 | `AUTHORITY_MISMATCH` | all | Host ≠ canonical authority | no | fix ingress/base URL |
| 401 | `SIGNATURE_INVALID` | sessions | PoP failure | no | stop; investigate |
| 401 | `SESSION_UNKNOWN` | protected | header missing/malformed or session row absent | no | issue a new session |
| 403 | `SESSION_REVOKED` | protected | session revoked, runner inactive, or session bound to superseded `key_version` | no | new session only after key/registration state is current; investigate revocation cause |
| 404 | `DELIVERY_UNKNOWN` | receipts/observations | delivery absent or owned by another Runner | no | drop local entry; never retry blind |
| 409 | `PAYLOAD_CONFLICT` | sessions | replayed `request_id` with different payload | no | new `request_id` |
| 409 | `DELIVERY_ALREADY_TERMINAL` | receipts/observations | delivery in terminal state (`retracted`/`failed`) or receipt on non-`delivered` | no | reconcile locally; no further calls for that delivery |
| 409 | `OBSERVATION_CONFLICT` | observations | same `observation_id`, different payload | no | investigate local fact duplication; mint a fresh id only for a genuinely distinct fact |
| 410 | `SESSION_EXPIRED` | protected | session past TTL | no | issue a new session |
| 412 | `STALE_BINDING_EPOCH` | observations | epoch mismatch | no | drop stale local state; re-poll |
| 503 | `RUNNER_CHANNEL_DISABLED` / `AUTHORITY_NOT_CONFIGURED` / `TRUSTED_INGRESS_REQUIRED` | all | gate closed | retryable (later) | back off; never downgrade security |
| 500 | `INTERNAL_STORAGE_FAILED` (and unnamed 5xx) | all | storage failure; outcome unknown | retryable with same anchor (sessions) / safe re-issue (others) | sessions: same `request_id`; receipts/observations: safe to resend (idempotent); heartbeats/resource: safe to resend |

Unknown code ⇒ non-retryable protocol failure. Success-with-duplicate semantics (200 `duplicate`) are **not** errors.

## 8. Deadlines, retry and idempotency

- Timeouts (client guidance): sessions ≤ 10 s; heartbeat ≤ 5 s; resource ≤ 5 s; poll connect ≤ 5 s and **overall ≥ `wait_ms` + 10 s** (server holds up to `wait_ms`); receipts/observations ≤ 5 s.
- Server processing: poll ticks every 300 ms; each tick is a short transaction; no long-held row locks across ticks.
- Retry classification: 5xx and network failures are retryable; 4xx are not (deterministic). Poll is always safe to retry — an unanswered poll made no state change; a claimed delivery re-arrives on the next poll **only if** it was not receipt-acked (durable `delivered` state), i.e. at-least-once for deliveries.
- Idempotency matrix (normative):

| Operation | Idempotency mechanism | Duplicate result |
|---|---|---|
| session issuance | `request_id` + payload hash | 200 replay, same session |
| heartbeat | state upsert (last-writer-wins) | harmless |
| resource report | append + keep-last-N prune | harmless (older sample pruned) |
| poll | state-machine claim, no side effects when idle | empty or same pending delivery (at-least-once until receipt) |
| receipt | `delivered→receipt_accepted` transition guard | 200 `duplicate` |
| observation | `observation_id` + payload hash | 200 `duplicate` (409 on hash mismatch) |
| release handover | `release_delivered_at` atomic predicate | exactly-once per delivery |

- Delivery guarantee: **at-least-once** for delivery offers (until receipted); **effectively-once** per anchor for receipts/observations (idempotent replays); no exactly-once claim is made anywhere.
- Backoff (client): heartbeat every 15 s (must be < 45 s liveness floor); resource report every 60 s (must be < 120 s freshness TTL); poll immediately after each response; on failures exponential 1 s→30 s with jitter.
- Maximum retries: session issuance 5 attempts per anchor then operator escalation; receipts/observations retry indefinitely with backoff while the delivery is non-terminal (durable local journal required).
- Dead-letter: none in V1. Undeliverable facts live in the Runner's local journal; the `uncertain` quarantine is the SEM-side dead-end state requiring operator reconciliation.
- Persistence: delivery/session/observation/audit state is durable in SEM PostgreSQL; SEM restart loses nothing committed. In-flight polls die (client retries). Runner restart: re-authenticate → new session → resume heartbeats/poll; deliveries already receipted before restart are not re-offered; deliveries receipted but unobserved resume observation reporting from the local journal.
- Task claiming competition: two pollers of the same Runner (same session or two sessions) cannot double-claim: claim is one transaction with execution-row lock first-bind-wins; the loser's tick finds the candidate state changed and continues idle. Two different Runners never see each other's queued deliveries (rows are Runner-scoped). C3 additionally caps one non-terminal delivery per Computer.

## 9. Ordering and state machine

Full diagrams: [SEM-RUNNER-STATE-MACHINES.md](SEM-RUNNER-STATE-MACHINES.md).

Delivery state machine (owner: SEM, PostgreSQL; queued delivery carries a provisional `binding_epoch` token at creation; execution binding is not established until claim):

| Current | Event | Next | Notes |
|---|---|---|---|
| (none) | delivery creation (D-1 implemented on SEM main) | `queued` | Computer/Runner provisionally selected; V1 first-binding token 1 stored on delivery; execution binding fields remain NULL |
| `queued` | poll claim (eligibility + unbound execution) | `delivered` (+ execution bound) | first-bind-wins; exactly once; claim is the binding linearization point |
| `queued` | release request (platform) | `retracted` (terminal) | never dispatched; slot freed |
| `delivered` | receipt | `receipt_accepted` | idempotent |
| `delivered`/`receipt_accepted` | release request | `release_requested_at` set; release offered once on next poll; **on bound-release acceptance the delivery terminalizes to `retracted` (release_requested_at anchors the release-vs-pre-claim-retraction distinction; 1.2.0)** | handover not eligibility-gated; terminalized delivery leaves the active-occupancy set (allocator/C3-uniqueness), no further handover; late receipts/observations are rejected `DELIVERY_ALREADY_TERMINAL` (design consequence, 1.2.0) |
| `receipt_accepted` | operator reconciliation | `failed` (terminal) | no automatic path in V1 |



D-1 pre-claim reallocation rule: if a queued delivery is proven unclaimed and its Computer/Runner becomes ineligible, SEM may atomically retract it under execution-first locking and requeue allocation. The replacement receives a new `delivery_id` but retains provisional `binding_epoch = 1`, because no execution binding ever committed. A retracted delivery cannot be claimed or acknowledged. V1 does not support automatic post-claim rebind.

Execution infrastructure state (owner: SEM; surfaced via platform snapshot): **lifecycle-projected since sem `c3500e5` (DATA-001 1.2.1 注记；迁移 0018)** — `accepted → bound → starting → running|exited → released|released_unbound`（+遗留只读 `release_requested`）；`runner_id`/`binding_epoch` populate at first claim。投影与触发账面**同事务**（receipt/observation/release commit 内 UPDATE，单调秩守卫 `sem_execution_state_rank`，迟到/重放不回退）；release 受理的 execution 终态词变更（→`released`）与 delivery 终态化（→`retracted`）同 commit（1.2.0 链路衔接）；`exited` 不产生 ai-pm 失败判定（完成事实归 AI-PM `pm_submit_result` own）。词表/触发节点表/ai-pm 映射的规范载体 = [IVP-SEM-PLATFORM-001 0.3.3 §3.3.1](IVP-SEM-PLATFORM-001.md#331)。This is SEM-local infrastructure state and must not be conflated with AI-PM Task/Run/Delivery business states; the mapping table lives in the state-machines document.

Runner-side loop (owner: Runner): `enrolled → authenticated → session active → idle polling ⇄ executing (receipt → started → … → exited/uncertain) → reporting done`; any step may restart from re-authentication.

## 10. Versioning and compatibility

- Version location: envelope `schema_version` + `message_type` (exactly 1 + the six MT strings today).
- Backward-compatible changes: adding optional response fields; new error codes; new optional payload members with defaults (senders must still honor `deny_unknown_fields` on the receiving side — additive fields require the counterpart release first).
- Breaking changes: any field removal/rename, enum value removal, semantic change of `binding_epoch`/state names, envelope change → new major version with migration record.
- Enum evolution: enums are closed (`deny_unknown_fields`-style strictness); adding a value = minor-compatible only if all three implementations ship simultaneously; otherwise major.
- Deprecation window: one release cycle minimum, dual-version served.
- Transport replaceability: WSS or other transports may be introduced **only** as a new protocol version with explicit bilateral migration; V1 remains pull-only HTTP (transport decision §4).
- Rollback: state-machine tables and endpoints are additive to the identity channel; rollback = gate disable (fail-closed).

## 11. Observability and operations

- Correlation: `request_id` (sessions), `delivery_id` + `binding_epoch` + `observation_id` + `release_id` identify every fact end-to-end; `correlation_id` links to the platform execution origin.
- Required log fields: session/heartbeat/poll logs keyed by `runner_id`; delivery logs by `delivery_id`/`execution_id`/epoch; never log prompt bodies (opaque but may contain bootstrap secrets) — log lengths and ids only.
- Metrics (provider): poll outcome counters (claimed/idle/session-invalid/error), claim latency, delivery age at claim, heartbeat freshness distribution, observation type counters, release handover latency.
- Audit: session issue/revoke in identity audit; delivery/observation tables are the durable ledger.
- Support trace: `execution_id` → platform execution row → delivery rows + observations → release log; one query chain reconstructs any execution's infrastructure history.
- Redaction: `prompt.body`, `process_identity` (contains no secrets but is PII-adjacent — log ids), enrollment/session material never logged.

## 12. Conformance and testing

- Provider contract tests: `sem` `crates/sem-infrastructure/tests/runner_data_channel.rs` (+ live-socket variant) and `execution_api.rs` claim/release interplay; R2 hardening regressions (session revalidation, lock-order, keep-last-N race).
- Consumer contract tests (updated 2026-12-21, DEV-TASK-113): Windows client `window-runner` — data-channel client classes merged (PR #13, `0edb7bb`) plus resident data-channel loop with durable observation journal and release honoring (`feat/sem-resident-loop` `d7d159f`; 13 new deterministic loop/mapper/journal tests; full C# suite 268/268). Linux client `linux-runner` branch `feat/sem-data-channel` — wire/client/store/loop modules plus `smark-runner-daemon`, sharing the `runner-data-session-crypto-v1.json` vectors (PROVENANCE-recorded copy of the window-runner fixture); **Linux suite green in CI at `a7e8b32`** (fmt/clippy/full tests incl. the shared-vector crypto test, 2026-12-21). **A live bilateral green run against a real sem-server remains outstanding — required before Approved (DD-5).**
- Shared fixtures: central samples [fixtures/runner-data-samples.json](fixtures/runner-data-samples.json) (this repo); SEM repo holds OpenAPI/JSON Schema + session-crypto vectors; `runner-data-session-crypto-v1.json` is now consumed by both runner repositories.
- Required scenarios: the 18-scenario matrix in [SEM-RUNNER-CONFORMANCE-TESTS.md](SEM-RUNNER-CONFORMANCE-TESTS.md) (scenarios D-1…D-18 cover sessions, heartbeat bands, eligibility, duplicate claim, disconnect, restarts, duplicate receipts, version/type errors, auth failures, revocation, cross-platform compatibility, cancellation/release, timeout, result-retry recovery).
- Reproducible environment: sem-server + PostgreSQL with `SEM_RUNNER_CHANNEL_MODE=internal-http` on loopback; Runners' conformance harnesses consume the same fixtures.

## 13. Rollout and migration (current vs target)

| Capability | Current (survey-pinned) | Target under this protocol | Status |
|---|---|---|---|
| Gate + authority boundary | implemented | same | Existing/Verified |
| Session issuance/revocation/expiry | implemented (TTL 600 s, key-bound) | same | Existing/Verified |
| Heartbeat/resource/eligibility predicate | implemented (healthy-band fail-closed; 45 s/120 s env defaults) | same; defaults frozen as protocol constants 2026-12-21 (DD-2 Owner ruling) | Existing/Verified (defaults frozen) |
| Long-poll claim + binding + release handover | implemented | same | Existing/Verified (mechanics) |
| Delivery creation (dispatch first mile) | implemented on SEM main via D-1 transactional outbox + allocator | platform-accepted execution → queued delivery: Computer selection, provisional epoch token, insert; binding remains at Runner claim | **Existing/Verified** (merged 2026-12-15; production rollout not authorized) |
| Receipts/observations/fencing | implemented | same | Existing/Verified |
| Runner clients (identity) | Linux merged to main (`ae3d478`); Windows merged (PR #13, `0edb7bb`) | mainline, conformed clients on both platforms | Implemented on both platforms; bilateral live green run pending (ID-1) |
| Runner clients (data) | both implemented 2026-12-21: Windows resident loop (`feat/sem-resident-loop` `d7d159f`), Linux client + daemon (`feat/sem-data-channel`, CI pending) | sessions + heartbeat + resource + poll/receipt/observation | Implemented on both platforms; bilateral live conformance pending (DD-5) |
| Log/stdout/progress channel | absent (by scope decision) | not part of V1; business outputs flow via MCP | Out of scope (change record required to add) |
| Uncertain reconciliation | absent (by decision) | operator procedure; contract TBD | Proposed (future) |
| TLS ingress | unverified `https` gate | trusted ingress before production enrollment | Proposed (owner-deferred) |

Migration order (this document does not authorize production rollout): ① close remaining §14 owner items DD-2/DD-3 and consumer conformance gate DD-5 → ② implemented both Runner identity clients (Linux `ae3d478`; Windows PR #13 `0edb7bb`) → ③ implemented both Runner data clients (2026-12-21 DEV-TASK-113: Windows `d7d159f`; Linux `feat/sem-data-channel` CI pending) → ④ pass bilateral/cross-platform conformance using real D-1-created deliveries (next step) → ⑤ separately approve trusted TLS ingress/trust provisioning and production runtime configuration → ⑥ separately rehearse and authorize production migration/deployment → ⑦ promote protocol status only after evidence. D-1 delivery creation is already merged on SEM main; it does not by itself make production dispatch deployable.

## 14. Open questions and decisions

| ID | Question | Owner | Blocking? | Resolution/evidence |
|---|---|---|---:|---|
| DD-1 | Delivery creation design (Computer selection, epoch generation, platform→delivery bridge) | SEM owner | closed for implementation | D-1 implemented and merged to SEM main as PR #39, merge commit 89cb8d0beff937d55977da7e83818dfdd466ee04; production rollout remains separately gated |
| DD-2 | Heartbeat liveness/resource TTL default freeze (45 s / 120 s) and suspect/stale band policy | SEM owner | closed 2026-12-21 (Owner ruling: freeze 45 s healthy band / 2× suspect/stale; 120 s resource freshness TTL as protocol constants — matches sem implementation and the 089b /runners mapping; no code change) | draft §14.2; env knobs exist (`SEM_DISPATCH_*`); ruling recorded in this §14 row |
| DD-3 | Revoke-session CLI flag shape confirmation | SEM owner | closed 2026-12-21 (Owner ruling: confirm the implemented `sem-server admin runner revoke-session` shape) | draft §14.3; implemented and deployed as `sem-server admin runner revoke-session` |
| DD-4 | Uncertain-execution reconciliation contract (operator procedure, slot release authority) | SEM owner | no (V1 explicitly excludes) | draft §14.4; out of V1 |
| DD-5 | Runner data-channel client conformance checklist (both platforms) | Runner owners + SEM | closed 2026-12-21 (Owner ruling: core bilateral live conformance PASS on both platforms per result/DEV-TASK-113/LIVE-CONFORMANCE-2026-12-21.md - I-1/I-7/I-10 + D-1/D-2/D-3/D-4; negative scenarios covered by deterministic tests; delivery-dependent scenarios deferred to D-1 platform integration) | draft §14.6; both platform clients implemented 2026-12-21 (DEV-TASK-113: Windows `d7d159f`, Linux `feat/sem-data-channel` CI pending) — checklist execution (live bilateral run) outstanding |
| DD-6 | Error-code validator extension to this channel (mechanical cross-check) | SEM | no (debt) | draft §14.5 |
| DD-7 | Post-V1 transport (WSS) evaluation trigger criteria | SEM owner | no | transport decision §6 |

## 15. Change history

| Version | Date | Change | Compatibility | Approver/evidence |
|---|---|---|---|---|
| 0.1.0 | 2026-12-15 | Initial central record: conflict documented, no transport chosen | Not active | registry history |
| 1.0.0-draft.2 | 2026-12-15 | Full behavioral contract from SEM implementation; owner Scheme A ratified as the V1 transport; delivery creation marked Proposed; per-item Existing/Verified labels; fixtures linked | Not active; wire-freeze blocked by §14 DD-2/DD-3/DD-5 | this repository's protocol task, 2026-12-15 |
| 1.0.0-draft.3 | 2026-12-15 | Reconciled post-merge D-1 status: delivery creation is Existing/Verified on SEM main; DD-1 closed for implementation; updated migration order to Runner clients, conformance, then separately authorized rollout | Still Draft; Runner clients and remaining owner/conformance gates open | SEM PR #39 merged; cross-repository audit 2026-12-15 |
| 1.0.0-draft.4 | 2026-12-21 | Consumer-evidence refresh (DEV-TASK-113): both platform data-channel clients implemented (Windows resident loop `d7d159f`; Linux `feat/sem-data-channel` + daemon, CI pending); sections 12/13/14 evidence updated; broken change-history row repaired; wire-freeze gates DD-2/DD-3/DD-5 unchanged (live bilateral conformance + owner default freezes outstanding) | No semantic change | DEV-TASK-113 |
| 1.0.0 | 2026-12-21 | **Approved**: all §14 gates closed (DD-2/DD-3 owner rulings + DD-5 core bilateral live PASS both platforms); negatives by deterministic tests; delivery scenarios deferred to D-1 platform integration; production dispatch separately gated | Wire frozen at schema_version 1 | Owner rulings 2026-12-21 |
| 1.0.0-draft.4 (ruling errata, same day) | 2026-12-21 | §14 DD-2 CLOSED — Owner ruling freezes 45 s healthy band / 2× suspect-stale / 120 s resource TTL as protocol constants (matches implementation + /runners mapping); §14 DD-3 CLOSED — Owner confirms `sem-server admin runner revoke-session` shape; §13 defaults row → frozen. Remaining wire-freeze gate: DD-5 (live bilateral conformance) | No semantic change | Owner ruling 2026-12-21 (this session) |
| 1.2.0 | 2026-12-26 | **additive：bound-release 受理即交付终结**——release 事务同语句 `state='retracted'` + `release_requested_at`（区分 pre-claim retraction 的锚点）；交接谓词拓宽至含 release-pending `retracted`（恰一次交接不变）；释放后 receipts/observations 拒收 `DELIVERY_ALREADY_TERMINAL`（设计后果，显式登记）；反亲和（尾随 uncertain）零弱化；迁移 0017 回填滞留行（服务前应用，首启解锁） | additive（状态机新增一条终态迁移边；wire 契约零变化——release offer 载荷不变、无新状态、无 schema CHECK 变更）；部署 = sem `1b2aaed` 已实现、迁移 0017 随部署上线 | DEV-TASK-154 断点 B 修复（[DEV-REVIEW-154-BP-B](../result/DEV-TASK-154/DEV-REVIEW-154-BP-B-独立评审-2026-12-25.md) PASS 附条件 C-1 本修订即其落地；真机演练断点实证） |
| 1.2.1 | 2026-12-26 | **注记级修订：execution 生命周期投影登记**——§9 基础设施状态段改写（accepted 单态 → 七态生命周期投影；同事务纪律 + 单调秩守卫 + release 同 commit 终态词变更 + exited NoOp 归属）。规范载体 = PLATFORM-001 0.3.3 §3.3.1；实现 = sem `c3500e5` 迁移 0018（[DEV-REVIEW-162](../result/DEV-TASK-162/DEV-REVIEW-162-独立评审-2026-12-26.md) PASS WITH CONDITIONS C-1 控制会话整合） | 注记级（delivery 状态机零变化——本修订只登记 SEM 本地 execution 投影事实；wire 契约零变化） | 控制会话按 DEV-REVIEW-162 C-1 于合并节点整合（Owner 主线授权链） |


## 15. Owner-directed multi-execution admission amendment — Draft / provider ratification pending (2026-12-16)

**Authority:** [DEV-DECISION-008 — Multi-Task Parallel Execution on a Computer](../result/开发/决策/DEV-决策-008-多-task-并行-执行.md). This section records an Owner-selected architecture direction. It is not a protocol freeze and does not authorize implementation.

The former §1 exclusion of multi-execution slots per Computer is superseded as a product-level scope decision. V1 is intended to support multiple independent Run executions concurrently on one Computer, subject to resource-aware admission. The exact HTTP V1 message/schema representation remains to be designed and ratified by the SEM provider; no WSS transport is reintroduced.

Required logical semantics:
- One Runner Computer may hold multiple simultaneously active Run+Generation reservations.
- A reservation is unique to a dispatch operation and Run+Generation and is acquired atomically before the corresponding AI-PM Claim.
- Resource telemetry covers CPU capacity/utilization, memory capacity/pressure, and free capacity on the actual Workspace volume. Task resource profiles describe CPU budget, peak memory budget, and expected Workspace growth.
- Stale, unknown, invalid, duplicate, or out-of-order telemetry blocks new admission only; it does not terminate active executions.
- An ambiguous Claim result retains its reservation and is reconciled with the same idempotency identity. Release occurs only after definitive rejection or safe terminal/termination handling.
- Each active Run is isolated by its own execution Workspace, per-repository writable Worktree/branch, Harness Session, process-containment identity, and durable journal. A Runner must not share writable state across active Runs.
- Termination, release, uncertainty, or cleanup for one Run must not mutate or release another Run's resources.

Provider-owned design work remains open: resource-report schema changes (if any), reservation lifecycle messages, concurrency/replay/error semantics, admission fairness, resource-profile defaults, threshold calibration, and compatibility with existing SEM/Runner state machines. Until those items are specified and provider-reviewed, this amendment is a Draft target, not an Active contract.
