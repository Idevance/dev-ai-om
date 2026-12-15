# SEM ↔ Runner State Machines and SEM/AI-PM State Mapping

- Date: 2026-12-15
- Status: **Supporting specification for IVP-SEM-RUNNER-IDENTITY-001 / IVP-SEM-RUNNER-DATA-001; Draft**
- Evidence: state vocabularies are database CHECK constraints on `sem` main (`949bbc8`) — `migrations/0002_computer_identity.sql`, `migrations/0006_runner_data_channel.sql`, `migrations/0008_data_channel_r2_hardening.sql`; runtime transitions in `crates/sem-infrastructure/src/identity/{runner_api,data_api}.rs` and `execution_api.rs`.
- Governing boundary: [Execution Boundary: SEM, Runner, Harness and MCP](../docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md) — SEM infrastructure state is never business completion.

The task-required Runner/execution lifecycle vocabularies (未注册/待授权/已注册/在线/离线/已禁用/已撤销; 待领取/已派发/已接受/执行中/已完成/失败/已取消/超时) are mapped onto the implemented SEM model below. Where a task vocabulary item has no V1 state, the mapping says so explicitly instead of inventing states.

## 1. Runner identity lifecycle (SEM-owned, table `runner` / `computer`)

Implemented vocabulary: `computer.status ∈ {active, retired}`; `runner.status ∈ {active, revoked}` (`0002:9,39`); one active runner per computer (partial unique index `0002:47`).

```text
                  admin issues Computer + enrollment code
   ┌─────────────┐        (out of band)           ┌──────────────┐
   │ Unregistered │ ──── redeem 201 ─────────────▶ │    Active    │◀─┐
   │  (no Runner) │ ◀── redeem 409 COMPUTER_      │ (runner vN)  │  │ rotate vN→vN+1 (201)
   └─────────────┘       ALREADY_HAS_RUNNER        └──┬───┬───┬───┘  │
        ▲         (computer already bound)      rotate│   │   │      │
        │                                            │   │   └──────┘
   admin re-issues code                     admin revoke│   └─▶ key vN+1 Active
   for a NEW computer                               ▼       (vN revoked; old sessions die)
                                                ┌──────────┐
                                                │  Revoked  │ (terminal over HTTP;
                                                └──────────┘  operator recovery only)
   Computer: Active ──admin retire──▶ Retired (terminal; blocks future enrollment)
```

Task-vocabulary mapping:

| Task term | Protocol fact | Notes |
|---|---|---|
| 未注册 (unregistered) | no `runner` row for the Computer; redeem possible | Existing/Verified |
| 待授权 (pending authorization) | **no V1 state** — enrollment codes are pre-authorized by admin issuance; redemption is atomic | explicit gap; a pending-approval workflow would be a protocol change |
| 已注册 (registered) | `runner.status = active` | |
| 已禁用 (disabled) | not distinct in V1: `revoked` covers administrative disabling; per-facet disabling (e.g. "no new dispatch") is expressed via heartbeat `accepting_work=false`/`draining`, not identity state | |
| 已撤销 (revoked) | `runner.status = revoked` / `computer.status = retired` | |
| 在线 / 离线 (online/offline) | **not identity states.** Online-ness lives in the data channel: `runner_heartbeat_state.last_beat_at` freshness. SEM never flips identity state on connectivity. | deliberate separation (uncertainty principle) |

## 2. Data-channel session lifecycle (SEM-owned, table `runner_data_session`)

```text
  (absent) ── sessions 201 (PoP data_session, one tx) ──▶ Active
  Active  ── expires_at passed ──────────────────────▶ Expired   (410 SESSION_EXPIRED; new session)
  Active  ── key rotation commits ───────────────────▶ Revoked   (403 SESSION_REVOKED; fatal)
  Active  ── admin revoke-session ───────────────────▶ Revoked   (403; audited data_session.revoked)
  Active  ── runner revoked/retired ─────────────────▶ unusable  (403 SESSION_REVOKED)
```

TTL 600 s; `revoked_at` is terminal and unrecoverable (fail-closed by design, `data_api.rs:160-183`). Renewal = issuance of a fresh session; there is no refresh operation in V1.

## 3. Delivery lifecycle (SEM-owned, table `execution_delivery`)

Implemented vocabulary: `state ∈ {queued, delivered, receipt_accepted, retracted, failed}` (`0006:68-69`); C3: at most one non-terminal delivery per Computer (`0006:84-85`).

```text
  (none) ── delivery creation: Computer selection + binding_epoch generation + insert ──▶ queued
            [PROPOSED — Gap D-1: no production path exists on sem main 949bbc8]

  queued ── poll claim (eligibility ∧ execution unbound; atomic tx) ──▶ delivered
                                                         (execution binding written: first bind wins)
  queued ── platform release request ────────────────────────────────▶ retracted  (terminal;
                                                                       slot freed; never dispatched)
  delivered ── receipt ─────────────────────────────────────────────▶ receipt_accepted (idempotent;
                                                                       duplicate → 200 duplicate)
  delivered|receipt_accepted ── platform release ─ release_requested_at set;
                                   release offered exactly once on next poll (handover)
  receipt_accepted ── operator reconciliation ──────────────────────▶ failed (terminal; NO automatic
                                                                       path in V1)
```

Rules:

- `binding_epoch` is fixed at delivery creation and echoed by the Runner on receipts/observations; mismatch → 412 `STALE_BINDING_EPOCH`.
- Release handover is never blocked by dispatch eligibility (draining runners must still be told to stop).
- An unreported `uncertain` observation freezes **new** dispatch for the whole Runner (fail-closed); the existing non-terminal delivery stays quarantined.
- Task-vocabulary mapping: 待领取=`queued`; 已派发=`delivered`; 已接受=`receipt_accepted`; 已取消=platform release → `retracted` (pre-dispatch) or release handover (post-dispatch); 超时=**no V1 SEM state** (see §5); 执行中/已完成/失败 are **not SEM delivery states** (see §5).

## 4. Execution infrastructure lifecycle (SEM-owned, table `execution`)

Implemented vocabulary: `infrastructure_state ∈ {accepted, release_requested}` (`execution_api.rs:287-293`); `binding_epoch`/`runner_id` NULL until first claim.

```text
  (platform POST /executions, inbox-idempotent) ─▶ accepted
  accepted ── poll claim binds runner+epoch (first bind wins) ─▶ accepted (bound)
  accepted|bound ── platform release (fenced: unbound→unbound_release_fenced;
                     bound+epoch match→bound_release_accepted; stale→412) ─▶ release_requested
```

Attributes: `version` (incremented on every transition; drives the platform ETag), `observed_at`, `release_id` + `release_log.disposition ∈ {bound_release_accepted, unbound_release_fenced}`.

## 5. SEM ↔ AI-PM Task/Run/Delivery mapping (compatibility statement)

Per the Owner-confirmed execution boundary, SEM infrastructure state is evidence about dispatch/execution, **not** Delivery acceptance or Task completion. The implemented SEM vocabularies above do **not** intersect the AI-PM Task/Run word lists (verified: SEM uses only the states listed in §1/§3/§4; nothing named like AI-PM's Task/Run states). Mapping is therefore a translation at the platform↔SEM boundary, not a state-model merge:

| AI-PM business fact (owner: AI-PM) | SEM infrastructure evidence (this protocol) | Direction |
|---|---|---|
| Run created / execution requested | `execution = accepted` (via `POST /internal/sem/v1/executions`) | AI-PM → SEM |
| Dispatched to machine (allocation fact) | delivery `queued→delivered` + execution binding | SEM-internal; observable via platform snapshot |
| Accepted-for-execution (receipt) | delivery `receipt_accepted` | SEM-internal |
| Process started / exited | observations `started` / `exited` | Runner → SEM; **process fact only** |
| Result submitted (MCP accepted) | **not representable in SEM** — flows Harness→MCP→AI-PM | separate protocol |
| Business completion / human acceptance | **not representable in SEM** | AI-PM only |
| Cancellation requested | platform `POST /executions/{id}/release` → retracted / release handover | AI-PM → SEM → Runner |
| Timeout | **no SEM state.** Timeouts are AI-PM business policy (Run deadline) and Runner-local supervision policy; SEM never converts elapsed time into a terminal process fact. Runner may report `uncertain` when it cannot determine an outcome. | policy split |
| Failure | no automatic SEM transition; Runner reports `exited` (with code/signal) or `uncertain`; business failure judgment is AI-PM's | policy split |

Rules for implementers: never derive one column's state from the other's automatically; the platform snapshot endpoint (`GET /internal/sem/v1/executions/{id}`) is the only sanctioned read path for SEM infrastructure state, and its consumers must keep the three completion facts distinct (process exit / MCP-accepted submission / human acceptance).

## 6. Runner-side lifecycle loops (client-owned, normative behavior)

```text
Identity:  uninstalled → keygen → redeem → Active{v1} ⇄ rotate{vN+1} → revoked/retired (stop)
Session:   authenticate → issue session → use → (expire|revoke) → re-authenticate → issue new
Data loop: issue session → loop { heartbeat(15s) ; resource(60s) ; poll(hold ≤30s) }
Execution: poll receives delivery → DURABLE local write → receipt → launch harness
           → observation started → supervise → observation exited|uncertain → done
Release:   poll receives release → stop bound process per instruction → observations as usual
Restart:   recover identity from protected store → re-auth → new session → resume loop;
           local journal replays unacknowledged facts (receipts/observations) with same ids
```

Client-side dedup requirements: deliveries deduped by `delivery_id` (never launch twice); observations idempotent by `observation_id`; receipts safe to resend.
