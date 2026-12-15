# HDA-03 — SEM → Runner Bootstrap Payload Cross-Repository Impact Audit

- Date: 2026-12-15
- Status: **Read-only cross-repository impact audit complete; provider-owned schema amendment and implementation remain blocked**
- Scope: AI-PM dispatch DTO/adapter, SEM Platform↔Runner Data Channel contract, Runner↔Harness Bootstrap draft, and existing SEM submit/claim concurrency protection.
- Baselines:
  - AI-PM: `origin/master=b27d2cda`
  - SEM↔Runner central contract: `Idevance/dev-ai-om/main`, `IVP-SEM-RUNNER-DATA-001.md` blob `2ddcd7a43e5b12e85183a42105d29e09e798c8ad`
  - Runner Bootstrap working draft: `Idevance/dev-ai-om` PR #34 head `23f0af48ebdbd50a85a7ab21d644b535211ee271`
  - AI-PM delegated authorization audit: `AI-PM-HARNESS-DELEGATED-AUTHORIZATION-AUDIT-2026-12-15.md`
- Non-goals: no source/schema/migration changes; no provider-owned wire-contract approval; no credential issuance; no MCP Phase 2/3; no Runner adapter implementation; no PR merge or rollout.

## 1. Executive conclusion

**HDA-03 remains BLOCKED for implementation.** The project-owner working direction is coherent, but there is no end-to-end provider-owned wire path carrying the opaque bootstrap selector from AI-PM through SEM to Runner.

The required architectural outcome is clear:

- AI-PM creates and owns an opaque `bootstrap_reference` mapped server-side to exactly one Task/Run/attempt/execution tuple.
- SEM transports the value as opaque data and does not resolve, interpret, or derive business identifiers from it.
- Runner receives the dedicated reference field and forwards it unchanged into a Runner-authored fixed Bootstrap Prompt for a fresh Harness Session.
- Harness retrieves the assigned Task through MCP using the reference plus a separately authenticated per-execution Delegated Execution Grant.
- Task title, description, body, acceptance criteria and business instructions do not cross the SEM→Runner boundary.
- `correlation_id` remains trace-only and is not a Task selector.

The current AI-PM dispatch and SEM delivery shape do not satisfy that outcome. This is a cross-repository contract gap, not a Runner-only implementation task.

## 2. Source findings

### 2.1 AI-PM dispatch currently sends business content

At AI-PM `b27d2cda`, `crates/pm-application/src/run_dispatch/sem_dispatch.rs`:

- The locked Task query selects `title` and `description`.
- Dispatch constructs a prompt as `# {title}\n{description}`.
- The resulting string is assigned to `SemExecutionRequest.prompt_body`.
- The request sets `correlation_id: Some(task_id)`.
- `execution_id` is the `task_run.id`, which is distinct from the Task ID.

The infrastructure adapter `crates/pm-infrastructure/src/sem_sdk_adapter.rs` maps `prompt_content_type` and `prompt_body` directly into the SEM SDK `Prompt { content_type, body }`, and passes `correlation_id` through unchanged. There is no transformation that removes the business content or substitutes a bootstrap selector.

The application DTO `crates/pm-application/src/sem_execution.rs` describes `correlation_id` as a “business association id (Task/Run dimension)”. This comment conflicts with the central SEM↔Runner contract's trace-only meaning and must be corrected as part of the provider-owned AI-PM contract update.

### 2.2 SEM Data Channel currently requires a prompt and has no bootstrap field

Central `protocol/IVP-SEM-RUNNER-DATA-001.md` (Draft 1.0.0-draft.3):

- §5.4 delivery offers include `delivery_id`, `execution_id`, `binding_epoch`, `harness_profile`, required `prompt: { content_type, body }`, optional `correlation_id`, and `created_at`.
- There is no dedicated `bootstrap_reference` field.
- The prompt is described as opaque to Runner and MUST NOT be interpreted or persisted as business content.
- The protocol's field-mapping note and normative boundary define `correlation_id` as platform-supplied trace correlation; it is not a Task identity channel.
- The delivery schema is strict (`deny_unknown_fields`), so adding an unrecognized field on only one side is not a compatible rollout.
- Existing SEM delivery payload limits and persistence/retention behavior were designed around the prompt field; changing or removing it requires SEM provider-owned schema, storage, validation, API and compatibility work.

The current SEM contract therefore cannot be treated as if `bootstrap_reference` were already transportable. The central Runner Bootstrap draft itself says the dedicated opaque transport mapping is proposed and requires SEM/AI-PM approval.

### 2.3 Runner Bootstrap draft has the correct logical boundary, but no upstream wire binding

At PR #34 head `23f0af48ebdbd50a85a7ab21d644b535211ee271`, `protocol/IVP-RUNNER-HARNESS-BOOTSTRAP-001.md` now states:

- Runner must not infer the reference from `prompt.content_type/body` or `correlation_id`.
- Runner receives a dedicated opaque `bootstrap_reference` and forwards it unchanged.
- Runner authors the fixed Bootstrap Prompt; it does not forward Task business content.
- Harness uses `smark_get_task({bootstrap_reference})` under a separately authenticated Delegated Execution Grant.

This is consistent with the project-owner working direction. However, the SEM delivery schema does not yet define the dedicated field, and AI-PM dispatch does not yet issue or attach a reference. The logical contract is ahead of both provider-owned implementations.

### 2.4 PR #34 metadata is stale relative to its branch documents

The current PR #34 description still describes the earlier literal `taskId` Bootstrap Prompt assumption and says the taskId source is TBD. The branch document has since moved to `bootstrap_reference` and delegated-grant wording.

This is a documentation consistency issue only; it does not change the PR's Draft status or authorize implementation. The PR description should be reconciled with its actual branch content before review.

## 3. Required cross-repository amendment

The following is the recommended amendment shape for provider-owner review; it is not an approved wire schema.

### 3.1 AI-PM (issuer and dispatch owner)

1. Create a cryptographically random opaque `bootstrap_reference` for the exact authorized execution attempt.
2. Persist a server-side mapping to tenant/project/task/run/attempt/execution and authorization generation; store a protected representation/hash where feasible.
3. Attach the reference to the AI-PM→SEM submission as a dedicated typed field, not inside Task title/description, business prompt text, or `correlation_id`.
4. Stop loading Task title/description solely to compose the Runner-facing SEM prompt.
5. Set `correlation_id` to a true trace identifier or null; never populate it with Task ID.
6. Keep the reference stable across retries of the same persisted SEM request/idempotency key. A new authorized attempt receives a new reference.
7. Keep redemption and tuple authorization inside AI-PM; the reference alone grants no access.

### 3.2 SEM (opaque transport owner)

1. Ratify a dedicated opaque `bootstrap_reference` field in the Platform→SEM submission and SEM→Runner delivery schemas.
2. Persist and relay it unchanged, bound to the existing opaque `execution_id` and SEM binding/delivery identity.
3. Do not decode, resolve, hash for business meaning, index, expose in general telemetry, or interpret the reference.
4. Preserve `correlation_id` as trace-only.
5. Define strict schema/version negotiation, payload limits, redaction, retention/deletion and replay behavior for the new field.
6. Decide provider-side compatibility for the current required `prompt` field. Preferred target for this Harness path is a delivery shape that does not carry Task business prompt content; do not send an empty/fake business prompt as an undocumented workaround.

### 3.3 Runner (infrastructure consumer)

1. Consume the dedicated field only as an opaque bounded value.
2. Do not parse `prompt.body` or `correlation_id` to derive a Task selector.
3. Forward the exact reference unchanged in the Runner-authored fixed Bootstrap Prompt to a new Harness Session.
4. Never fetch Task content or construct business instructions.
5. Keep the delegated grant and bootstrap ticket outside prompt text, argv, workspace files, environment dumps and ordinary logs.
6. Fail closed if the required reference is absent, malformed, duplicated, stale or incompatible with the negotiated schema.

### 3.4 Harness / MCP / AI-PM redemption

The proposed `smark_get_task({bootstrap_reference})` call must authenticate the Harness with its own per-execution Delegated Execution Grant. AI-PM checks the reference/grant tuple, generation, expiry/revocation, Runner binding and `task.read` operation on every call. Human-attended user-credential pass-through remains a separate caller class. This remains subject to the HDA capability audit and provider-owner ratification.

## 4. Critical invariants and regression protection

### 4.1 Preserve the existing SEM submit/claim fence

AI-PM's existing concurrency protection is a hard compatibility invariant, not part of the payload redesign:

- `sem_request_id` is persisted before the external SEM call and reused on retries.
- Model A and Model B candidate discovery and locked re-query exclude rows with non-NULL `sem_request_id`.
- SEM acceptance is attached only to the exact persisted request ID.
- The request-ID reservation remains held after ambiguous/failed transport because SEM may have accepted the request.

The DEV-TASK-016 report records deterministic PostgreSQL tests using a blocked SEM submit port and oneshot synchronization, plus a negative control with the fence removed. The merge-fix report records the four claim predicates and exact acceptance binding. These tests and SQL predicates must remain intact through any payload change.

Do not “simplify” dispatch by moving the network call into the transaction, clearing the request ID on timeout, changing claim ordering, or altering the existing `project → run → task` lock order.

### 4.2 Required new conformance tests

- AI-PM creates a unique reference bound to the exact execution attempt and does not expose raw Task ID in the SEM request.
- AI-PM retry reuses both the same `sem_request_id` and the same reference for the same attempt.
- A new attempt receives a new reference; stale/revoked references fail closed.
- Serialized AI-PM→SEM and SEM→Runner payloads carry the dedicated field unchanged.
- SEM strict schema rejects unsupported versions/unknown fields and never interprets the reference.
- Runner forwards the exact value and does not derive it from prompt/correlation fields.
- Runner-facing payload contains no Task title, description, body, acceptance criteria or business instructions.
- `correlation_id` is never populated with Task ID and cannot be used as a selector.
- Reference alone, without the matching valid grant, cannot retrieve Task; reference A + grant B is denied.
- Secrets and reference values are redacted from ordinary logs/telemetry.
- Existing DEV-TASK-016 blocked-submit, claim-fence, acceptance-binding and retry tests remain green unchanged.

## 5. Dependency order and ownership

| Order | Owner | Required output | Gate |
|---|---|---|---|
| 1 | AI-PM + SEM + Runner | Ratify no-Task-ID boundary, dedicated field name/type, correlation semantics, compatibility/version plan | No source changes before approval |
| 2 | AI-PM | Bootstrap reference persistence/issuance and dispatch DTO/API design | HDA capability gap addressed |
| 3 | SEM | Platform submit + Runner delivery schema/storage/relay amendment | SEM provider-owned review and tests |
| 4 | Runner | Consume dedicated field and fixed Bootstrap Prompt integration | Only after SEM schema is stable |
| 5 | MCP + AI-PM + SEM + Runner | Delegated grant issuance/redemption/per-call authorization and non-production acceptance | Separate RH-05 approval gate |
| 6 | All owners | End-to-end negative and positive conformance evidence | Only then consider implementation/rollout |

MCP Phase 2/3 remains separately gated and is not authorized by this audit.

## 6. Owner decisions still required

1. Confirm the dedicated field location/name and whether the current `prompt` field is removed, made optional, or retained only for explicitly separate non-Harness workloads.
2. Confirm SEM persistence/retention/redaction rules for the opaque reference.
3. Confirm a trace-only correlation ID source (or null) in AI-PM and correct the DTO documentation.
4. Confirm schema versioning and rollout behavior across AI-PM, SEM, Windows Runner and Linux Runner.
5. Confirm whether HDA-03 and the related prompt-body portion of RH-01 are one protocol amendment or separate versioned changes.
6. Ratify the delegated-grant redemption path separately; the reference field does not close RH-05.

## 7. Disposition

- **HDA-03: BLOCKED for implementation.**
- **RH-01: working design selected; provider-owned wire/schema ratification remains blocking.**
- **RH-05: BLOCKED for implementation; delegated identity capability is absent in current AI-PM source.**
- **Concurrency protection: existing DEV-TASK-016 fence is a MUST-PRESERVE invariant.**
- No code, migration, credential, SEM schema, Runner adapter or MCP implementation was changed by this audit.
