# SEM ↔ Runner Transport Decision — HTTP Long-Poll Data Channel V1 (ratifies owner Scheme A)

- Date: 2026-12-15
- Status: **Decision record consolidating the owner's 2026-12-05 decision with current code evidence; not an implementation authorization**
- Decision owner: SEM (provider). Consumers bound: Windows Runner, Linux Runner.
- Evidence base: [SEM-RUNNER-SURVEY-2026-12-15](SEM-RUNNER-SURVEY-2026-12-15.md) (exact-commit survey).
- Supersedes: the "unresolved transport mismatch" state recorded in the previous IVP-SEM-RUNNER-DATA-001 draft and the catalog's "transport mismatch unresolved" note.
- Scope: transport choice for the SEM ↔ Runner data channel only. Identity channel transport (HTTP under the same gate) is unchanged. This record does not authorize writing any SEM or Runner code.

## 1. The conflict as it stood

| Artifact | Claim | Reality |
|---|---|---|
| `window-runner` README.md:18 | "approved authenticated WSS protocol" | Stale text (2026-12-03 era); no WSS client code exists in the repo |
| `sem` RUNNER-SEM-WSS-PROTOCOL-DRAFT.md (Draft 0.2) | Persistent WSS session model | Non-normative draft; zero WSS implementation in SEM |
| `sem` README (2.0 roadmap) | persistent WSS + Runner dispatch deferred to SEM 2.0 | Consistent with reality (no WSS implemented) |
| `sem` RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md | HTTP long-poll data channel | **Owner-approved Scheme A 2026-12-05; implemented on main with R2 hardening** |
| `linux-runner` README.md:26 | dispatch gated on ratified protocol/SDK | Consistent with reality |

The "conflict" was therefore **documentation drift in window-runner**, not an architecture standoff: the provider had already decided and implemented.

## 2. Verified implementation facts (evidence in the survey)

1. SEM main has a complete HTTP data channel: sessions, heartbeats, resource reports, long-poll executions (wait_ms ≤ 30 000 ms, 300 ms server recheck), receipts, observations (`sem @ 949bbc8`, `crates/sem-infrastructure/src/identity/data_api.rs`).
2. SEM has zero WebSocket code or dependencies.
3. The dispatch-eligibility, single-slot (C3) and release-fencing semantics needed by dispatch are implemented; only delivery-row creation is missing (survey Gap D-1).
4. No Runner has any data-channel client; Linux has an unmerged identity client speaking the same HTTP wire contract (`linux-runner @ 7d90146`, `feat/linux-sem-identity-r2`).
5. No TLS termination exists anywhere in the path; `SEM_RUNNER_CHANNEL_MODE=internal-http` (controlled plaintext) is the only operational mode; `https` mode is a declaration + trusted-ingress token gate, unverified (sem `AGENTS.md` rule 2).

## 3. Options evaluated

### Option A — HTTP long-poll pull channel (owner Scheme A) — **SELECTED**

Runner keeps a short-lived PoP session and calls `POST /data/executions/poll` with `wait_ms` up to 30 s; SEM holds the request server-side, re-checking eligibility every 300 ms, and returns deliveries/releases atomically when available.

| Criterion | Assessment |
|---|---|
| Windows/Linux consistency | Identical plain HTTP semantics on both platforms; no platform WebSocket stack divergence |
| Connection management | Stateless requests; any HTTP client works; no sticky sessions for LBs |
| NAT/firewall | Outbound-only HTTP; no inbound, no upgrade handshake for intermediaries to break |
| Disconnect recovery | Trivial: next poll is a fresh request; nothing to re-attach |
| Message reliability | At-least-once achieved by durable delivery rows + receipts + observations; duplicates handled by idempotency (C3) |
| Dispatch latency | Bounded by poll cycle (≤ 30 s long-poll hold + immediate re-poll); adequate for V1 dispatch |
| Server resources | One held request per idle Runner (cheap; re-check is one indexed query per 300 ms); scales linearly |
| TLS/identity | Reuses the identity channel's gate and PoP session unchanged |
| Horizontal scaling | Any SEM replica behind the shared Postgres can answer any request; no session affinity |
| Implementation debt | SEM side done + independently reviewed (R2 fixes merged); Runner clients are straightforward HTTP |

### Option B — persistent WSS bidirectional channel

| Criterion | Assessment |
|---|---|
| Windows/Linux consistency | Requires two independently correct WebSocket client stacks (C#/.NET and Rust) + reconnection/fencing logic per platform |
| Connection management | Server must track connection generations, supervise liveness, handle half-open sockets; sticky sessions or a gateway for LBs |
| NAT/firewall | Upgrade handshake can be broken by proxies; keepalive tuning needed |
| Disconnect recovery | Needs session resumption/replay semantics (the WSS draft's own §2.3 fencing machinery) |
| Message reliability | Push requires the same durable delivery/receipt machinery anyway; the socket adds no reliability by itself |
| Dispatch latency | Better instantaneous latency — not a V1 requirement (C2: pull-first explicitly chosen by owner) |
| Server resources | Persistent sockets per Runner; more expensive than held HTTP requests at current scale |
| TLS/identity | Same TLS problem as A, plus WSS termination requirements |
| Horizontal scaling | Requires session affinity or a connection gateway |
| Implementation debt | **Zero code exists on any side**; WSS draft transcript/session-generation machinery would be new work in SEM + both Runners |

### Option C — HTTP control plane + WSS data plane (hybrid)

Rejected for V1 for the same reasons as B (no code, connection machinery, scaling complexity) while adding two transports to secure, document and test. The owner's C2 constraint ("pull-first, no server-push in V1") excludes it directly. It remains reachable later because Scheme A is **transport-replaceable by design** (owner constraint C1/C2 semantics preserved in IVP-SEM-RUNNER-DATA-001 §Versioning).

### Option D — plain periodic polling (no long-poll hold)

Subsumed by A: `wait_ms=0` is valid and behaves exactly like periodic polling. A strictly dominates D on latency at equal cost.

## 4. Decision

**Ratify Scheme A as the only V1 data-channel transport: HTTP/1.1 (and HTTP/2-compatible) request/response with server-held long polling, under the identity channel's transport gate.**

Consequences, all already binding in [IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md):

1. WSS is **not** part of V1. `RUNNER-SEM-WSS-PROTOCOL-DRAFT.md` remains the semantic source for concepts not yet restated onto HTTP, but confers no implementation authorization.
2. Dispatch semantics are pull-only; SEM never opens connections to Runners; no server-push frames exist in V1.
3. Reliability comes from durable delivery rows + receipts + observations + binding-epoch fencing, never from transport state. Socket/connection loss is not process-exit evidence (governing uncertainty principle, data-channel draft §4.1).
4. The transport is replaceable only through a new protocol version with explicit bilateral migration (data protocol §Versioning); no side may introduce WSS under V1.

## 5. Migration / current-vs-target reconciliation

| Item | Current actual behavior | Target protocol behavior | Step | Owner |
|---|---|---|---|---|
| window-runner README/SEM-INTEGRATION WSS claims | Stale WSS text, no client | HTTP data-channel client per IVP-SEM-RUNNER-DATA-001 | Documentation correction (window-runner repo, separate change) | window-runner maintainers |
| Linux identity client | Implemented on unmerged `feat/linux-sem-identity-r2` | Merged identity client conforming to IVP-SEM-RUNNER-IDENTITY-001 | Branch re-base/review/merge under its own authorization | linux-runner maintainers + SEM provider review |
| Runner data-channel clients | Absent on both platforms | Session + heartbeat + resource + poll/receipt/observation client | New implementation work, gated on protocol review approval | Both Runner repos |
| SEM delivery creation (D-1) | No production path inserts `execution_delivery` | Platform-accepted execution → queued delivery (Computer selection, epoch generation) | Design + implementation Task, then protocol rows move Proposed → Existing | SEM provider |
| TLS ingress | Not deployed; `https` mode unverified | Trusted TLS ingress with token injection before any real-environment enrollment | Owner decision past SEM 2.0 (AGENTS rule 2) stands; protocol keeps fail-closed 403/503 semantics | SEM owner |
| Suspect/stale heartbeat bands | Not implemented (fail-closed healthy band) | Optional refinement; requires owner freeze of 45 s/120 s defaults first | §14.2 owner confirmation | SEM owner |
| Uncertain reconciliation | Not implemented (out of V1 by decision) | Separate reconciliation contract before any automatic reassignment | Future design Task | SEM owner |

## 6. Compatibility and rollback

- Adding WSS later is a **new protocol version** of the data channel (e.g. V2 with a WebSocket binding), proposed through a protocol change record with affected-consumer analysis; V1 HTTP remains supported during the declared window.
- No rollback consideration applies to this record itself: it ratifies the state SEM already implements; the alternative (retro-fitting WSS) would be new work in three repos with no implemented base.

## 7. Verification

- Survey: [SEM-RUNNER-SURVEY-2026-12-15](SEM-RUNNER-SURVEY-2026-12-15.md) §1.1 (facts 1–5), §2 (window-runner), §3 (linux-runner).
- Owner decision text: `sem @ 949bbc8` `docs/protocol/RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md` header + §1.1 (C1–C5).
- Implementation: `sem @ 949bbc8` `data_api.rs` (six endpoints), `runner_data.rs` (wire DTOs), migrations 0006/0007/0008.
