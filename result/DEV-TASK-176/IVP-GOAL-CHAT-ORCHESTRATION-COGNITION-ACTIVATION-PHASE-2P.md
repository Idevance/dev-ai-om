# DEV-TASK-176 — Goal-chat orchestration, cognition refresh and Domain Object activation — Phase 2P

- Status: **PARTIAL — SOURCE-PINNED SERVICE / WORKER EXTRACTION**
- Provider: `Idevance/ai-pm`
- Pinned provider HEAD: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- Provider tree: `d921bcd3d26a71cc758bd1e843af254c222acc13`
- Central IVP observed blob: `2314743e6f9dc2ba8d65414b8c93f9f0bd4c864f`
- Scope: HCI-01 Goal-chat Backend only. This is a source implementation inventory, not V0.4 conformance or runtime evidence.
- No Backend source, schema, migration, database, frontend, central IVP or deployment artifact changed.

## 1. Pinned source evidence

| File | Blob |
|---|---|
| `crates/pm-application/src/goal_chat/orchestration.rs` | `eaab1befc65766f42939dd32e78b1c047a2a72fa` |
| `crates/pm-application/src/goal_chat/refresh.rs` | `f4dcc0792bb9ab28aa075f1977beaab25b05b230` |
| `crates/pm-application/src/goal_chat/cognition.rs` | `d71601eacadafaaadad3de40b71776d00d258276` |
| `crates/pm-application/src/goal_chat/activation.rs` | `c6991552fcc2a2890a05c74248412956849126de` |
| `crates/pm-application/src/goal_chat/domain_object.rs` | `b1bc73c1235ad80c4f4d12ecb9690b0b7bfd9e3e` |
| `apps/ai-pm-worker/src/main.rs` | `9f1ba3e3b7ec2a92ce958fb04a648b295e209f96` |

## 2. Worker activation, concurrency and claim discipline

The worker has two independent Goal-chat producer loops:
- Chat execution: `AI_PM_GOAL_CHAT_EXECUTION=off|on`, literal `on` required; default off.
- Cognition refresh: `AI_PM_GOAL_CHAT_COGNITION_REFRESH=off|on`, literal `on` required; default off.

Each loop has its own semaphore with maximum 3 in-flight jobs, polls at 1.5 seconds, and acquires a permit **before** claiming one row. This prevents the worker from holding an unrenewed lease while waiting for a local concurrency permit. The worker delegates claim/fencing/domain behavior to the application modules; `main.rs` is principally wiring and model-port resolution.

This is implementation behavior at the pinned source, not proof that production environment variables enable either loop.

## 3. Team orchestration

### 3.1 Single-lead mode

- One Team Lead model call produces one coordinated reply; the eight professional responsibilities are prompt-level perspectives, not eight separately persisted runtime agents.
- The input history is resolved by the same server-side Subject lineage resolver and is limited to the most recent 40 visible messages.
- A fenced heartbeat runs while the provider call is active. A lost lease makes the old worker stop before persistence.
- The structured JSON envelope is fail-open for chat: if JSON/reply parsing fails, the raw text becomes the reply and structured proposals are dropped.
- A controlled discovery request may trigger at most one additional discovery round; this is not a general tool loop.
- Each actual provider call is recorded in the Context Manifest with provider/model, history/discovery context, usage and latency.
- Final reply, optional retain action and optional cognition digest are passed to the fenced finalization transaction described in Phase 2O.

### 3.2 Member-team mode

- Worker routes by the persisted `collaboration_mode`; `member_team` uses `run_member_execution`, otherwise the single-lead path is used.
- Member-team begins with deadline check, visible-history/owner/catalog assembly, then a Team Lead plan. Plan parsing/validation allows at most two attempts; each actual call is manifested.
- Valid assignments and the plan-created audit are inserted in one transaction. A repeated plan that inserts no new assignments does not duplicate the audit.
- On reclaimed executions, in-flight assignments are resumed/recovered before continuing. If the plan decides no members are needed, stale assignments are resumed and pending assignments skipped before falling back to the single-lead path.
- Members are scheduled in dependency waves: an assignment is ready only when all declared dependencies are completed. Failed upstream work propagates to dependent pending assignments as skipped.
- The member semaphore caps active member calls at two. Each assignment is fenced by the parent Execution claim; model resolution failures are persisted as assignment failures with audit.
- Non-synthesis calls are bounded by a lifetime call budget; when exhausted, remaining pending assignments are skipped and synthesis still runs. Deadline is checked at entry, before member starts, before synthesis, and after synthesis.
- Synthesis is performed by Team Lead from visible history plus member results. Participation is server-derived, not trusted from model output. Member-team synthesis does not run the controlled discovery round; a requested discovery key is ignored and recorded in the manifest.
- The final reply uses the same fenced finalization path as single-lead.

This is a source-level summary of the implementation path. It does not prove every orchestration edge case under real provider latency or concurrent worker processes.

## 4. Cognition digest authority and write paths

Source: `cognition.rs`.

- The digest is explicitly **non-authoritative working cognition**. Server constructs the envelope and owns authority marker, source, timestamp, refresh ID and version.
- LLM-supplied authority/version claims are not accepted as authoritative metadata.
- Default read view removes each object's `detail`; `include_full` retains it.
- Legacy bare `{objects, notes}` data is read compatibly and marked non-authoritative.
- Chat finalization writes a digest only when the LLM supplies one; the write bumps the Subject digest version in the same SQL statement that injects the envelope version.
- Cognition refresh uses compare-and-swap on `cognition_digest_version = expected`. If a chat finalization advanced the version while refresh was running, the refresh gets `digest_superseded`; its old digest write does not overwrite the newer digest.

The cognition digest is not a source of formal Domain Object activation and must not be used to infer the Subject's active object list.

## 5. Cognition refresh lifecycle and fencing

Source: `refresh.rs`.

### Request and uniqueness

- Refresh is explicitly user-triggered and requires the GoalChat to be active and the Subject to belong to it.
- Insert creates a queued refresh row. A partial unique constraint `uq_cognition_refresh_one_active_per_subject` enforces at most one in-flight refresh per Subject; a conflict maps to `refresh_already_in_progress`.
- The insert follows an active-status precheck but does not itself lock the GoalChat row. If it races with terminalization, the claim path subsequently locks GoalChat and terminalizes a still-queued refresh as `goal_chat_not_active`. This is a convergence mechanism, not atomic request-vs-terminalization serialization.

### Claim and heartbeat

- Candidate scan is unlocked and is not a claim.
- Each candidate is claimed in its own transaction using lock order GoalChat row → refresh row `FOR UPDATE SKIP LOCKED`.
- Claim rechecks GoalChat active status, reclaims only queued or expired-running work, increments claim generation/attempt count, stores token hash, sets lease owner/expiry, and snapshots the Subject digest version while holding the GoalChat lock.
- A refresh belonging to a non-active GoalChat and still queued is terminalized as failed rather than being left for every subsequent scan.
- Heartbeat requires running status, matching generation, token hash and unexpired DB-time lease.

### Compare, LLM and CAS finalize

- The refresh reads only the requested Subject digest. It builds an authority snapshot from active activation rows and resolves every reference through the GoalChat OwnerScope-aware resolver.
- Previous comparison data comes from the most recent completed refresh for that same Subject.
- When a reference is currently unavailable, the previous authority version is suppressed (null) so a previously observed cross-scope version cannot leak into the new comparison or LLM payload.
- Refresh model output is fail-closed: malformed JSON, missing `digest_update`, or invalid `objects` array fails the refresh without changing the original digest.
- Final write transaction locks GoalChat, requires active status, performs digest CAS, then conditionally marks the refresh completed using its current claim generation/token/lease. The digest update and completed refresh record commit together.
- If the final fenced refresh-row update affects zero rows, the transaction returns Stale and rolls back the digest CAS as well.
- If CAS is superseded, the digest remains untouched and the refresh is marked failed with `digest_superseded` if the claim is still current.
- Refresh has no automatic retry after a terminal failure; user re-trigger creates a new refresh record.

## 6. Domain Object activation and authority resolution

Sources: `activation.rs`, `domain_object.rs`.

- Activation is a Goal-chat-side association keyed by tenant + GoalChat + Subject + `(authority, object_type, object_id)`.
- Activate/deactivate are idempotent upserts of the same row to `active` / `inactive`; deactivation retains the row rather than deleting it. The row records created_by and timestamps; each state change updates `updated_at`.
- Activation does not validate whether the authority is registered or the object currently resolves. This allows the reference identity to remain visible with an unavailable status.
- The activation list returns both active and inactive rows. Cognition refresh uses **active rows only**.
- Formal Domain Object reads are live resolver reads, not a second authoritative copy stored in Goal-chat.
- Resolver authorization is explicitly scoped by GoalChat OwnerScope: Project scope only resolves objects belonging to that Project; Product scope only resolves delivery objects in Projects formally linked to that Product.
- Alpha's delivery resolver reads requirement and work-package objects. KB/PC/ProjC authorities are registered as unavailable because their authoritative source integration is not connected in this Alpha code path.
- Cross-scope and nonexistent object identity are intentionally indistinguishable; no title/status/version/time is returned for an unauthorized object.

### Concurrency / lifecycle review candidate

The activation service calls `load_goal_chat` (which verifies tenant and current OwnerScope access) and `ensure_subject_in_goal_chat`, then performs the upsert as a standalone statement. In the inspected source it does **not** check `record.status == active`, lock the GoalChat row, or include GoalChat active status in the upsert predicate. Therefore an authorized member can currently activate/deactivate a Domain Object on a completed/cancelled GoalChat, and an activation write can race terminalization.

This is a confirmed source-level absence of an active-state guard, not a reproduced runtime defect. Whether this is intended must be checked against the accepted HCI-01 lifecycle rules and existing test expectations before changing code. It must not be confused with U-6 context-reference persistence: Domain Object activation/deactivation is a separate association, not deletion/revocation of a Context Reference.

## 7. Contract and design reconciliation

1. Legacy GoalChat/Subject/CognitionRefresh remains the provider implementation model; it is not the accepted V0.4 GoalDiscussion/SubjectDiscussion model.
2. The non-authoritative cognition digest, formal Domain Object activation and persistent Context Reference are three distinct concepts. Their records and lifecycle rules must not be conflated.
3. Chat finalization is a digest bump; refresh is CAS. This prevents an older refresh from overwriting a newer chat-finalized digest.
4. Refresh request insertion is protected by per-Subject uniqueness, while terminalization convergence occurs later at claim time; it is not a single atomic request/terminal state transition.
5. Domain Object activation currently lacks an explicit active-GoalChat guard/row lock. Treat as a decision/test item, not silently as an accepted contract.
6. Worker environment flags default off and the two loops are independently enabled. Source wiring does not prove production activation.
7. Provider model resolution is OwnerScope-dependent: Project uses Project resolution chain; Product uses tenant-scoped resolution. Configuration failures are explicit; no silent fake fallback is shown in the Goal-chat path.
8. This phase does not complete all member-assignment service semantics, every orchestration helper, route-to-contract reconciliation, central IVP update or V0.4 implementation verification.

## 8. Verification and change boundary

- Provider HEAD: `05cbe10f7d5f5ba563361345653bb682d8cdc5db`.
- All source files in §1 were read from this pinned HEAD.
- No Backend source/schema/migration/database/frontend/protocol/deployment changes.
- No tests, SQL execution, real PostgreSQL concurrency tests, runtime API probes, OpenAPI generation, CI or deployment were run.

**Conclusion:** Phase 2P adds a Goal-chat-only source-pinned account of Team orchestration, member-team scheduling, cognition authority/CAS, refresh lifecycle/fencing, and Domain Object activation/resolution. It identifies a confirmed source-level lifecycle guard gap in activation that needs Owner/design reconciliation and targeted regression tests. The report remains partial and does not claim HCI-01 V0.4 implementation acceptance.
