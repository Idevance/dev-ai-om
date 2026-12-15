# SEM ↔ Windows Runner ↔ Linux Runner — Current-State Survey

- Date: 2026-12-15
- Status: **Survey report; evidence pinned to exact commits; read-only investigation**
- Scope: real communication mechanisms in `Idevance/sem`, `Idevance/window-runner`, `Idevance/linux-runner` as of the commits below. Design documents are not treated as implemented code.
- Method: direct source inspection of each repository's default branch (`origin/main`) plus, where marked, one unmerged feature branch. Every claim carries a file path and symbol/line evidence. Claims about unmerged branches are explicitly separated from mainline facts.

| Repository | Surveyed commit | Branch |
|---|---|---|
| Idevance/sem | `949bbc8` | `origin/main` |
| Idevance/window-runner | `ba4087c` | `origin/main` |
| Idevance/linux-runner | `30b7380` | `origin/main` |
| Idevance/linux-runner (identity client) | `7d90146` | `origin/feat/linux-sem-identity-r2` (**unmerged**) |

This survey is the evidence base for [IVP-SEM-RUNNER-IDENTITY-001](IVP-SEM-RUNNER-IDENTITY-001.md), [IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md) and [SEM-RUNNER-TRANSPORT-DECISION-2026-12-15](SEM-RUNNER-TRANSPORT-DECISION-2026-12-15.md).

---

## 1. Idevance/sem — Runner-facing server (identity + data channel)

### 1.1 Transport facts

1. **No WebSocket exists.** Grep over `crates/`, `apps/` for `websocket`/`tokio-tungstenite`/`upgrade` returns no transport code; no WSS dependency in any `Cargo.toml`. The WSS document `docs/protocol/RUNNER-SEM-WSS-PROTOCOL-DRAFT.md` (Draft 0.2) is a design artifact, explicitly "not normative and not implementation-authorizing".
2. **HTTP is the only implemented Runner transport.** The Runner channel router mounts only POST routes under `/internal/runner/v1` (`crates/sem-infrastructure/src/identity/runner_api.rs:199-221`, `RUNNER_API_PREFIX` at `:57`) and merges the data-channel routes under `/internal/runner/v1/data` (`crates/sem-infrastructure/src/identity/data_api.rs:50`, `data_routes` at `:68-101`).
3. **Dispatch uses HTTP long polling.** `poll_endpoint` loops with a server-side deadline from client-supplied `wait_ms` (`data_api.rs:814-859`); `POLL_WAIT_MIN_MS=0`, `POLL_WAIT_MAX_MS=30_000` (`crates/sem-protocol/src/runner_data.rs:23-24`); internal re-check interval 300 ms (`data_api.rs:54`).
4. **Owner transport decision already exists.** `docs/protocol/RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md` header: "direction approved by owner (2026-12-05); NOT wire-frozen … owner approved **Scheme A — HTTP data channel V1, transport-replaceable**" with five binding constraints C1–C5 (§1.1) and explicit "Supersedes, for the Runner transport decision only: RUNNER-SEM-WSS-PROTOCOL-DRAFT".
5. **No TLS termination.** Transport gate `SEM_RUNNER_CHANNEL_MODE` (`runner_api.rs:63-95`): `disabled` (default; every request → 503 `RUNNER_CHANNEL_DISABLED`, `:241-248`), `internal-http` (declared controlled plaintext), `https` (declaration + trusted-ingress token gate `x-sem-trusted-ingress-token` only, `:249-286`; no in-process TLS). TLS/ingress implementation is owner-deferred past SEM 2.0 (sem `AGENTS.md` rule 2; restated in both draft docs).

### 1.2 Identity channel — IMPLEMENTED

Endpoints (`runner_api.rs:199-221`), all POST, JSON, `application/json; charset=utf-8` implied by serde/axum `Json`:

| Path | Handler | Behavior evidence |
|---|---|---|
| `/internal/runner/v1/enrollments/redeem` | `redeem_endpoint` (`:405-460`) | one-time code + Ed25519 public key; 201 fresh / 200 idempotent replay; `COMPUTER_ALREADY_HAS_RUNNER` conflict |
| `/internal/runner/v1/auth/challenges` | `challenge_endpoint` (`:466-502`) | issues single-use nonce; purposes `authenticate` / `key_rotation` / `data_session` (`crates/sem-protocol/src/runner_identity.rs:90-97`, migration 0006 line 141) |
| `/internal/runner/v1/auth/verifications` | `verify_endpoint` (`:508-545`) | verifies PoP signature; returns SEM-signed identity assertion (TTL 300 s) |
| `/internal/runner/v1/keys/rotations` | `rotation_endpoint` (`:551-613`) | old-key proof + new key; atomic key-version switch; stale version → 412 |

Constants: `RUNNER_SCHEMA_VERSION=1`, message types `runner.enrollment.redeem` / `runner.auth.challenge` / `runner.auth.verify` / `runner.key.rotation`, domain prefixes `SEM-RUNNER-HTTP-AUTH-V1\n` / `SEM-RUNNER-ASSERTION-V1\n`, audiences `sem-runner-channel-v1` / `sem-identity-assertion-v1`, challenge TTL 60 s, assertion TTL 300 s, metadata ≤ 4096 bytes (`runner_identity.rs:22-38`). Envelope `RunnerRequestEnvelope<T> {message_type, schema_version, request_id, payload}` with `deny_unknown_fields` (`runner_identity.rs:78-86`).

Canonical-authority gate: request `Host` must be byte-identical to configured `SEM_RUNNER_PUBLIC_AUTHORITY`; no forwarding-header normalization; duplicate/missing Host rejected; unconfigured authority → 503 `AUTHORITY_NOT_CONFIGURED` (`runner_api.rs:286-318`). Error mapping is exhaustive and deterministic (`map_identity_error`, `runner_api.rs:619-796`): 28 codes listed at `runner_identity.rs:41-72`, including `CHALLENGE_COMPUTER_MISMATCH` (added by commit `0ac63c8` on `fix/rdc-r1-hardening`, merged via PR #28).

Business-layer evidence: `crates/sem-application/src/identity.rs` (2369 lines: redeem/challenge/verify/rotate with idempotency anchors), `crates/sem-infrastructure/src/identity/store.rs` (PgIdentityTx), `crates/sem-infrastructure/src/identity/service_key.rs` (SEM Service Identity Key signing), `crates/sem-infrastructure/src/identity/crypto.rs`.

Review status: `docs/protocol/review/RUNNER-IDENTITY-PROTOCOL-REVIEW.md` (2026-12-04) verdict **"REVIEW COMPLETE — NOT APPROVED FOR PROTOCOL FREEZE"**; identified remediations (e.g. RIV1-P2-02 canonical authority) are present in current main; cross-runner conformance remains unproven (see §2, §3).

### 1.3 Data channel — IMPLEMENTED (R2-hardened), two structural gaps

Endpoints (`data_api.rs:68-101`), all POST under `/internal/runner/v1/data`, session header `x-sem-runner-session` (`:51`):

| Path | Handler | Behavior evidence |
|---|---|---|
| `/data/sessions` | `session_endpoint` (`:210-398`) | PoP `purpose=data_session`; single transaction (challenge consumption + session row + audit); TTL 600 s (`DATA_SESSION_TTL_SECONDS`, `:52`); request_id + payload-hash idempotency (200 replay / 409 `PAYLOAD_CONFLICT`); returns signed `session_canonical` + `sem_service` signature the Runner can verify (`crates/sem-protocol/src/runner_data.rs:53-108`) |
| `/data/heartbeats` | `heartbeat_endpoint` (`:561-607`) | upsert `runner_heartbeat_state` (supervisor_state, accepting_work, draining, active_execution_count, boot_id, uptime); returns server `received_at` + `session_expires_at` |
| `/data/resource-reports` | `resource_report_endpoint` (`:618-736`) | strict Field semantics `{"value": number}` xor `{"unavailable": reason}` (`validate_resource_fields`, `:741-808`); keep-last-N retention (default 1) serialized by runner-row lock (R3-02) |
| `/data/executions/poll` | `poll_endpoint` (`:814-859`) + `claim_once` (`:881-1171`) | long-poll claim; session re-validation with `FOR SHARE` each tick (R2-02); full dispatch-eligibility predicate; atomic `queued→delivered` + first-bind-wins execution binding (R2-01); release handover via `release_delivered_at` |
| `/data/executions/receipts` | `receipt_endpoint` (`:1173-1252`) | `delivered→receipt_accepted`; duplicate → 200 `receipt: "duplicate"`; terminal → 409 `DELIVERY_ALREADY_TERMINAL`; wrong runner → 404 |
| `/data/executions/observations` | `observation_endpoint` (`:1254-1396`) | append-only `started`/`exited`/`uncertain`; shape validation (`:1398-1417`); binding-epoch fence → 412 `STALE_BINDING_EPOCH`; payload-hash idempotency (duplicate 200 / conflict 409) |

Dispatch-eligibility predicate (implemented in the claim UPDATE, `data_api.rs:969-1009` and `:1031-1061`): heartbeat `last_beat_at` within 45 s (`DataDispatchPolicy.liveness_seconds`, `runner_api.rs:110-141`), resource report within 120 s, supervisor ∈ {healthy, degraded}, `accepting_work AND NOT draining`, prompt ≤ 4 MiB, execution unbound, no unresolved `uncertain` observation, release fence respected. Suspect/stale bands (>45 s…120 s) are **not implemented** — eligibility is fail-closed healthy-band only (declared at `runner_api.rs:113-115`).

**Gap D-1 (dispatch first mile):** no production code path creates `execution_delivery` rows. `grep "INSERT INTO execution_delivery"` matches **only test files** (`crates/sem-infrastructure/tests/runner_data_channel*.rs`, `execution_api.rs`). The bridge from platform-accepted execution (`POST /internal/sem/v1/executions`, `crates/sem-infrastructure/src/execution_api.rs:164-236`) to a queued delivery — Computer selection, `binding_epoch` generation at delivery creation, delivery-row insert — does not exist on main. `binding_epoch` is currently supplied by test fixtures. SEM can therefore accept executions and serve poll/release, but cannot dispatch anything by itself.

**Gap D-2 (V1 out-of-scope by decision):** reconciliation contract for `uncertain` observations / unreachable runners is deliberately not implemented (`RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md` §14 item 4); nothing automatic exists. Related: no production path sets delivery `state='failed'` (vocabulary exists in the CHECK constraint, migration 0006 `:68-69`, for operator reconciliation use).

Review status: `docs/reviews/SEM_SECURITY_REVIEW.md` — R2 (2026-12-05) **CHANGES_REQUIRED** with all P1/P2 (SEM-R2-01..08) **fixed and merged** via `fix/rdc-r1-hardening` → PR #28 (`e242eee` = main before protocol-doc commits), confirmed by joint re-review `SMARK-MCP-PHASE2-CROSS-REPO-R2.md` FIXED markers; migrations 0008 + `0007` on main. Open owner items: §14.2 heartbeat/resource default values (45 s/120 s implemented as env-tunable, not owner-frozen), §14.3 revoke-session CLI flag shape (implemented as `sem-server admin runner revoke-session`).

### 1.4 Platform ↔ SEM channel (adjacent, for context only)

`POST /internal/sem/v1/executions` (inbox-idempotent acceptance), `GET /internal/sem/v1/executions/{id}` (snapshot + ETag/304), `POST /internal/sem/v1/executions/{id}/release` (binding-fenced; retracts queued deliveries; marks delivered ones `release_requested_at`) — `execution_api.rs:40-56, 164-450`. All `/internal/sem/v1` routes require D-04 request signature verification and return signed responses (`:62-147`). SEM `execution.infrastructure_state` vocabulary: `accepted`, `release_requested` (`:287-293`); `binding_epoch`/`runner_id` populated by data-channel claim. This channel belongs to IVP-SEM-PLATFORM-001 and is not redefined here.

### 1.5 Persistence vocabularies (migrations on main)

- `computer.status ∈ {active, retired}` (`migrations/0002_computer_identity.sql:9`)
- `runner.status ∈ {active, revoked}`; unique partial index: one active runner per computer (`0002:39, 47`)
- `runner_public_key.status ∈ {active, revoked}`; one active key per runner (`0002:54, 63`)
- challenge `purpose ∈ {authenticate, key_rotation, data_session}` (`0002:69` + `0006:141`)
- `runner_data_session`: key_version-bound; `revoked_at` set by rotation/admin (`0006:11-23`; enforcement `data_api.rs:160-183`)
- `execution_delivery.state ∈ {queued, delivered, receipt_accepted, retracted, failed}`; **C3 unique partial index: at most one non-terminal delivery per computer** (`0006:58-85`)
- `execution_observation.observation_type ∈ {started, exited, uncertain}`, `exit_kind ∈ {code, signal, unknown}` (`0006:91-131`; `0008` hardens the `started` shape)

### 1.6 SEM configuration surface (deployment)

`SEM_RUNNER_CHANNEL_MODE`, `SEM_RUNNER_PUBLIC_AUTHORITY`, `SEM_RUNNER_TRUSTED_INGRESS_TOKEN`, `SEM_DISPATCH_LIVENESS_SECONDS` (45), `SEM_DISPATCH_RESOURCE_TTL_SECONDS` (120), `SEM_DISPATCH_PROMPT_MAX_BYTES` (4 MiB), `SEM_RESOURCE_REPORT_RETAIN` (1) — all parsed fail-closed at startup (`runner_api.rs:117-185`).

---

## 2. Idevance/window-runner — no SEM client exists

1. **Rust shim is a placeholder.** `src/main.rs:2-5`: "This is a development placeholder … Windows startup, tray lifecycle and SEM connectivity are implemented in later phases after the platform and protocol contracts are frozen." `src/lib.rs` contains supervision-policy foundations only.
2. **No HTTP/WSS client in the C# solution.** Projects present: `WindowRunner.Core`, `WindowRunner.Windows`, `WindowRunner.Desktop` (+ tests) — supervision, process containment (Job Objects, `WindowsProcessContainment.cs`), execution state store, workspace preparation, resource monitoring, output capture. No `HttpClient`-based SEM client, no WebSocket client, no enrollment/identity code anywhere in source.
3. **`WindowRunner.Sem` build artifacts are stale.** `src-csharp/WindowRunner.Sem/obj/**` exists from a past branch build, but there is **no `.csproj` and no `.cs` source** for that project on main — it is not an implementation.
4. **README transport claim is stale.** `README.md:18`: "Connects outbound to SEM over the approved authenticated WSS protocol." This predates the owner's 2026-12-05 Scheme A decision and contradicts SEM's implemented HTTP channel. No WSS client code backs the claim. Same document correctly states enrollment/WSS integration "remain" pending (`README.md:84`).
5. **Integration mapping doc is outdated in the same way.** `docs/architecture/SEM-INTEGRATION.md` (2026-12-03) maps responsibilities and lists WSS client responsibilities (§3); it reviews SEM at an older baseline (`18eaffd`, PR #9 draft) and does not know about the identity/data-channel implementation or Scheme A.
6. **Useful platform facts for the protocol:** supervision modes are exactly `Unattended` / `User-supervised` (`SEM-INTEGRATION.md` §5) — candidate `runner_metadata`/heartbeat admission metadata; the local single-Harness-process guard (mutex/registry + Job Objects) is defense-in-depth behind SEM's C3 single-slot rule.

**Conclusion:** window-runner has **no SEM communication implementation** on main. Everything it will need (identity client, session lifecycle, poll/receipt/observation client, key storage in Windows-protected storage) is future work gated on this protocol set.

---

## 3. Idevance/linux-runner — identity client exists unmerged; no data-channel client

1. **Main branch has no SEM client.** `src/` = execution/supervision foundations (`supervisor.rs`, `execution.rs`, `launch_gate.rs`, `cgroup.rs`, `resource.rs`, `bootstrap.rs`, `provider.rs`, `profile*.rs`, `bin/smark-exec-gate.rs`; ~5.8k lines total). `README.md:5` describes the *target* shape ("systemd-managed daemon that receives execution deliveries from SEM") — the dispatch-receiving daemon does not exist on main; `README.md:26` states the honest gate: "SEM dispatch integration remains gated on the ratified protocol/SDK."
2. **Unmerged branch `feat/linux-sem-identity-r2` @ `7d90146` implements the identity channel client.** Modules: `src/sem_identity/{canonical,client,config,crypto,error,mod,store,transcript,wire}.rs`. It targets the exact server endpoints `/internal/runner/v1/enrollments/redeem` (`client.rs:272`), `/auth/challenges` (`:596`), `/auth/verifications` (`:359`), `/keys/rotations` (`:476`), with SEM-assertion verification, https fail-closed at config load, exact origin grammar, store dir fsync (R2 hardening per commit message).
3. **Shared shape fixtures already exist on that branch** following the D-04 cross-language vector pattern: `tests/fixtures/runner-identity-v1-fixtures.json` (347 lines; request/response samples + negative error classes; explicit note that signatures are structural placeholders, not verifiable vectors) and `tests/fixtures/runner-identity-crypto-v1.json` + `tests/sem_identity_crypto_vectors.rs` (278 lines) + `tests/sem_identity_shape.rs`.
4. **No data-channel client on any branch.** No session/heartbeat/poll/receipt/observation code exists (`src/sem_identity/` is identity-only).

**Conclusion:** the Linux side already proves the identity protocol is implementable by a second independent client against the same wire shapes (unmerged status noted); the data channel remains unimplemented on both Runner platforms.

---

## 4. Cross-repo conclusions

| Question (task §四) | Answer |
|---|---|
| SEM implements HTTP long-poll? | **Yes** — poll endpoint with 30 s max wait, 300 ms recheck (`data_api.rs:814-859`; `runner_data.rs:23-24`) |
| SEM implements WebSocket? | **No** — zero WSS code/deps; WSS doc is a non-normative draft |
| Runner implements WSS client? | **No** — neither Runner has any WSS client |
| Runner implements HTTP poll client? | **No** — linux identity client only (unmerged); no data-channel client anywhere |
| Same mechanism on Windows/Linux? | Trivially yes today (nothing exists); the unmerged Linux identity client and SEM server share wire shapes; Windows has nothing |
| Unfinished communication code? | SEM dispatch first mile (delivery creation) missing; Runner clients missing; window-runner stale docs claiming WSS |
| TLS/certs/trusted ingress in deployment? | **Not deployed.** `https` mode is declaration + token gate only; TLS implementation owner-deferred past SEM 2.0; `internal-http` controlled plaintext is the only operational mode |

Dispatch-chain completeness: platform acceptance (implemented) → **delivery creation (missing, D-1)** → claim/long-poll (implemented) → receipt/observation (implemented) → release fencing (implemented) → platform release channel (implemented). The protocol set therefore marks delivery-creation behavior **Proposed**, not Existing.

Status truthfulness baseline used by the two protocol documents:

- Implemented + source-verified on main = **Existing / Verified** (with evidence).
- Designed but not implemented (delivery creation, suspect/stale bands, reconciliation, TLS ingress, Runner clients) = **Proposed**.
- Neither protocol is wire-frozen: both remain **Draft** at document level pending owner item closure (§14.2/§14.3) and bilateral/cross-platform conformance. No Approved/Active claim is made anywhere.
