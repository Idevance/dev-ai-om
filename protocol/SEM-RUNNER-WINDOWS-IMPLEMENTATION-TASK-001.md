# SEM ↔ Windows Runner HTTP V1 Implementation Task — 2026-12-15

- Task ID: SEM-RUNNER-WINDOWS-IMPLEMENT-001
- Status: **In Progress — owner authorized bounded non-production implementation on 2026-12-15; see [implementation progress report](SEM-RUNNER-WINDOWS-IMPLEMENTATION-PROGRESS-2026-12-15.md) and [Draft PR #13](https://github.com/Idevance/window-runner/pull/13)**
- Provider: Idevance/sem
- Consumer: Idevance/window-runner
- Protocols: [IVP-SEM-RUNNER-IDENTITY-001](IVP-SEM-RUNNER-IDENTITY-001.md), [IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md)
- Transport decision: [SEM-RUNNER-TRANSPORT-DECISION-2026-12-15](SEM-RUNNER-TRANSPORT-DECISION-2026-12-15.md)
- Conformance suite: [SEM-RUNNER-CONFORMANCE-TESTS](SEM-RUNNER-CONFORMANCE-TESTS.md)
- Baselines: window-runner main ba4087c5413dbf1558c1add4a741f11dd2a999c0; sem main 89cb8d0beff937d55977da7e83818dfdd466ee04.
- Readiness evidence: [SEM-D1-CROSS-REPOSITORY-DEPLOYMENT-AUDIT-2026-12-15](SEM-D1-CROSS-REPOSITORY-DEPLOYMENT-AUDIT-2026-12-15.md)

## 1. Objective

Implement Windows Runner as a conforming HTTP V1 consumer of SEM identity and data channels, integrated with the existing Windows supervisor lifecycle. The result must enroll, authenticate, maintain a session, report health/resources, receive deliveries through HTTP long-poll, durably accept them, supervise the local Harness process, and report process observations and release handling.

This is a consumer-side task. It does not create a new protocol and does not authorize SEM or production deployment changes.

## 2. Non-negotiable constraints

1. HTTP POST + JSON only for V1. Data-channel transport is SEM-held HTTP long-poll. No WSS/WebSocket implementation, fallback, parallel transport, or WSS promise.
2. Identity and data channels remain separate contracts. Use the central behavioral records and SEM-owned machine-readable schemas without reinterpretation.
3. Runner initiates every request; SEM never connects inbound to Windows hosts.
4. Verify SEM service signatures and pin the service public key from trusted out-of-band configuration before trusting challenge, assertion, or session responses.
5. Generate and retain Ed25519 private keys locally. Use Windows-protected storage (DPAPI or an equivalently reviewed OS-protected facility); never store secrets in plaintext configuration or logs.
6. Implement exact JCS transcript construction, idempotency, retry rules, error mapping, session expiry/revocation, key-version fencing, and strict schema/version handling.
7. Runner is infrastructure-only. Prompt bodies remain opaque bootstrap material. Do not add business Task authority, direct AI-PM/MCP access, logs, stdout/stderr, or progress transport.
8. Commit the local delivery journal before sending a receipt. Deduplicate by delivery_id; duplicate offers must never launch a second Harness process.
9. Do not infer process exit from heartbeat loss, host restart, session expiry, or ambiguous process state. Preserve uncertain/quarantine semantics.
10. No automatic rebind after claim. Honor release handover and V1 single-slot (C3) behavior.

## 3. Work packages

### W0 — Documentation and transport correction
- Correct stale WSS wording in README.md, docs/architecture/SEM-INTEGRATION.md, and any other normative/user-facing docs found by repository search.
- State HTTP long-poll V1 and link both central protocol records and the transport decision.
- Mark former WSS plans superseded/deferred, not implemented.
- Update the repository protocol index/AGENTS guidance where applicable.
- Record changed paths and verify no remaining normative claim that SEM V1 uses WSS.

### W1 — Identity client
- Implement enrollment redeem, challenge, PoP verification, identity assertion validation, and key rotation.
- Rebuild canonical transcripts byte-exactly with the specified JCS rules; verify SEM signatures against the pinned trust anchor.
- Implement stable request IDs and retry the same ID/payload after uncertain outcomes; distinguish replay, conflict, expiry, revocation, and authority failures.
- Persist ComputerId, RunnerId, active key version, and key material atomically; protect private keys with OS-backed storage.
- Do not use re-enrollment as a recovery shortcut for an already-enrolled Computer.

### W2 — Data-channel client
- Implement session challenge/issuance and verify signed session_canonical.
- Implement heartbeat, resource reports, and HTTP long-poll with wait_ms within the protocol range.
- Implement durable receipt, append-only started/exited/uncertain observations, and release offers.
- Preserve absent JSON fields; do not serialize absent metric keys as explicit nulls. Enforce payload bounds and strict schema/version handling.
- Implement session renewal/re-authentication, key-version invalidation, server restart/reconnect, bounded retry/backoff, and journal replay.
- Keep release handling available while draining or ineligible for new work.

### W3 — Windows supervisor integration
- Integrate with the existing desktop/supervisor lifecycle without making UI availability a prerequisite for supervised execution.
- Define startup, shutdown, service/user-session interaction, sleep/resume, network loss, and application-upgrade behavior.
- Ensure only one active poll loop and one V1 execution slot per Computer.
- Reconcile durable journal, process state, receipt state, and observations after crashes at every boundary.
- Keep Harness launch/stop within the existing approved local execution boundary; do not expand sandbox or business authorization.

### W4 — Diagnostics and operator behavior
- Provide structured, redacted diagnostics for enrollment, signature verification, session lifecycle, heartbeat, poll, receipt, observation, release, and local retry failures.
- Never log enrollment codes, private keys, session secrets, full prompt bodies, or sensitive signed transcripts.
- Distinguish local supervisor health, SEM channel health, process state, and business Task completion.
- Document recovery for revoked credentials, lost local key store, uncertain execution, stale session, and host replacement. Destructive reset/re-enrollment must be explicit.

### W5 — Conformance and provider integration
- Run shared identity scenarios I-1…I-14 and data scenarios D-1…D-18.
- Use central fixtures and real cryptographic vectors; shape fixtures alone do not prove signature correctness.
- Add Windows tests for protected key storage, atomic persistence, crash recovery, duplicate suppression, process lifecycle, sleep/resume, and release behavior.
- Add reproducible integration tests against a disposable SEM environment; do not use production credentials or endpoints.
- Exercise the real SEM D-1 dispatch path, not fixture-injected deliveries.
- Publish exact repo commit, commands, pass/fail counts, skipped cases, and environment assumptions.

## 4. Deliverables

1. Mainline HTTP V1 implementation in Idevance/window-runner, with no WSS V1 code.
2. Corrected README and architecture integration documentation.
3. Protected identity/key persistence and durable delivery journal.
4. Automated unit, integration, failure/restart, and conformance tests.
5. Operator/developer setup and recovery documentation.
6. Central completion report linked from the register/catalog with exact commit and evidence.

## 5. Acceptance criteria

- [ ] Pass I-1…I-14 and D-1…D-18; justify any N/A and obtain protocol-owner acceptance.
- [ ] JCS/signature vectors match SEM provider output byte-for-byte.
- [ ] No private key, enrollment code, session secret, or prompt body leaks into logs or plaintext config.
- [ ] Restart at each durable boundary neither loses accepted work nor creates duplicate Harness processes.
- [ ] Duplicate delivery, stale epoch, revoked/expired session, server restart, and network partition behave as specified.
- [ ] Release offers are honored even when new-work admission is disabled.
- [ ] No false exited observation is emitted from heartbeat loss or ambiguous process state.
- [ ] No remaining normative WSS claim for SEM V1 in Windows docs.
- [ ] Disposable integration test proves a real D-1-created delivery reaches Windows poll/claim/receipt/observation.
- [ ] CI, formatting, static analysis, and repository-required checks pass.
- [ ] Completion report is committed and centrally linked; status is not promoted without reviewed evidence.

## 6. Dependencies and exclusions

Dependencies:
- SEM provider endpoints and D-1 allocator are on SEM main at the stated baseline.
- Central protocol records and SEM schemas remain authoritative.
- Trusted TLS ingress and trust provisioning must be separately approved before real enrollment over an untrusted network.
- Re-inspect Windows execution lifecycle APIs at the implementation branch baseline; this charter assumes no specific class names or code layout.

Excluded:
- SEM code/schema/migration changes.
- WSS/WebSocket or server push.
- Production channel enablement, production enrollment, TLS/ingress deployment, secret provisioning, migration, or rollout.
- Capability/supervision-mode matching, multi-slot execution, sandbox redesign, logs/stdout/stderr/progress, business Task authorization, and MCP changes.
- Automatic resolution/reassignment of uncertain executions.

## 7. Required workflow

1. Re-read current window-runner main, central contracts, SEM schemas, and conformance suite; record exact starting SHA and drift.
2. Create a bounded feature branch; do not commit directly to main.
3. Implement W0–W5 in reviewable slices and update local protocol docs with code.
4. Run local tests and disposable SEM integration tests.
5. Request independent review focused on crypto/canonicalization, secret persistence, durable journal/crash windows, process lifecycle, and release semantics.
6. Merge only after required CI/review gates pass; update this task and central register with exact evidence.

## 8. Authorization boundary

The Windows repository owner explicitly authorized bounded W0–W5 non-production implementation on 2026-12-15. Implementation is in progress on `feat/sem-http-v1-client` and remains in a Draft PR pending CI, independent review, conformance and the unresolved integration decisions recorded in the progress report. This authorization does not authorize production enrollment, channel enablement, TLS deployment, production secrets, migration, or rollout.

## 9. Owner clarification — TaskId-only Harness bootstrap (2026-12-15)

This owner clarification supersedes any conflicting interpretation in the original W3 wording above and is mandatory for the remaining implementation:

- Runner is only the local Harness launcher and process supervisor. It is not the primary Prompt/Task delivery channel and does not participate in business Task execution.
- Runner launches the selected Harness with `taskId` plus only the minimum approved non-secret bootstrap metadata. It MUST NOT pass the full Task/Prompt through argv, stdin, environment, files, DPAPI inbox, journal or another Runner-managed relay.
- After launch, the Harness itself MUST call `idevance-mcp` with `taskId` to retrieve the Task and authorized context, then use MCP for work-related capabilities, progress and result submission. Runner only observes/supervises the process and reports infrastructure facts.
- First Harness target: OpenCode, covering CLI and desktop variants. The adapter must remain replaceable and Harness-neutral at the Runner boundary.
- The existing SEM delivery `prompt.content_type/body` contract does not yet define the taskId bootstrap mapping. Do not reinterpret those fields, invent a new field or alter provider-owned wire semantics without a coordinated protocol amendment and owner approval.
- The existing DPAPI opaque PromptBody inbox / protected-envelope-to-Supervisor implementation is not the target business execution path. Do not build a profile-specific PromptBody consumer on top of it. Any retention, removal or migration of that code requires a separately reviewed bounded change.

### Revised W3 direction

Replace the remaining W3 goal of decrypting/consuming PromptBody with: (a) define and approve the SEM delivery-to-taskId reference contract; (b) define the minimal Runner-to-Harness bootstrap invocation; (c) implement the OpenCode launcher adapter; (d) ensure OpenCode obtains Task/context only through `idevance-mcp`; and (e) keep Runner limited to process lifecycle supervision. No code implementing these new protocol fields is authorized by this clarification alone.

## 7. Owner decision amendment — concurrent isolated executions (2026-12-16)

The single-execution-slot restriction in §2 item 10 and W3 is superseded by [DEV-DECISION-008](../docs/dev/decisions/DEV-DECISION-008-multi-task-parallel-execution.md). Windows Runner is required by the target contract to supervise multiple independent executions concurrently when SEM admission reservations permit.

The supervisor design must maintain independent process containment, Harness Session, execution Workspace, Worktree/branch mapping, delivery journal, lifecycle/recovery state, and resource accounting per Run+Generation. Release, termination, crash, uncertainty, or cleanup for one execution MUST NOT release, mutate, or terminate another execution. Resource telemetry and capacity reservations are Computer-wide and must prevent oversubscription. Stale/unknown telemetry blocks new admission only.

This is a target-contract amendment, not evidence that the current Windows implementation supports parallel execution. Exact HTTP V1 telemetry/reservation representation remains subject to SEM provider contract reconciliation. No source change or production enablement is authorized by this amendment.
