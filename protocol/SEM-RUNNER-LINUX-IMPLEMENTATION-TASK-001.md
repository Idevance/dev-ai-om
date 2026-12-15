# SEM ↔ Linux Runner HTTP V1 Implementation Task — 2026-12-15

- Task ID: SEM-RUNNER-LINUX-IMPLEMENT-001
- Status: **Proposed — bounded implementation task; implementation not yet authorized**
- Provider: Idevance/sem
- Consumer: Idevance/linux-runner
- Protocols: [IVP-SEM-RUNNER-IDENTITY-001](IVP-SEM-RUNNER-IDENTITY-001.md), [IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md)
- Transport decision: [SEM-RUNNER-TRANSPORT-DECISION-2026-12-15](SEM-RUNNER-TRANSPORT-DECISION-2026-12-15.md)
- Conformance suite: [SEM-RUNNER-CONFORMANCE-TESTS](SEM-RUNNER-CONFORMANCE-TESTS.md)
- Baselines: linux-runner main 30b7380d89ddc28bcdc37724c89c4e971e387490; identity-only candidate feat/linux-sem-identity-r2 at 7d90146a6a59dfe15725462db3d51c875b648891 (unmerged; re-review required); sem main 89cb8d0beff937d55977da7e83818dfdd466ee04.
- Readiness evidence: [SEM-D1-CROSS-REPOSITORY-DEPLOYMENT-AUDIT-2026-12-15](SEM-D1-CROSS-REPOSITORY-DEPLOYMENT-AUDIT-2026-12-15.md)

## 1. Objective

Implement Linux Runner as a conforming HTTP V1 consumer of SEM identity and data channels, integrated into a production-shaped host daemon and supervisor lifecycle. It must enroll, authenticate, maintain a session, report health/resources, receive deliveries through HTTP long-poll, durably accept them, supervise the local Harness process, and report observations and release handling.

This is consumer-side only. It does not create a new protocol and does not authorize SEM or production deployment changes.

## 2. Non-negotiable constraints

1. HTTP POST + JSON only for V1; data-channel transport is SEM-held HTTP long-poll. No WSS/WebSocket, server push, or alternate V1 transport.
2. Identity and data channels remain separate contracts; use central behavioral records and SEM-owned schemas without local reinterpretation.
3. Runner initiates all requests; SEM never connects inbound to Linux hosts.
4. Verify SEM service signatures using a pinned out-of-band service public key before trusting challenge, assertion, or session responses.
5. Generate and retain Ed25519 private keys locally in a root-owned least-privilege store. Use atomic writes with fsync/rename semantics and ownership/mode checks.
6. Implement exact JCS transcript construction, idempotency, retry/error mapping, expiry/revocation, key-version fencing, strict schema/version handling, and absent-vs-null JSON semantics.
7. Runner infrastructure state is not business Task authority. Prompt bodies remain opaque bootstrap material; do not add logs/stdout/stderr/progress or direct AI-PM/MCP access.
8. Persist the delivery journal before receipt; deduplicate by delivery_id; never launch duplicate Harness processes after restart/replay.
9. Heartbeat loss, daemon restart, or ambiguous process state is not proof of process exit. Preserve uncertainty/quarantine semantics; never auto-rebind a claimed execution.
10. V1 remains one active execution slot per Computer. Release offers must be handled while draining or admission is disabled.

## 3. Work packages

### L0 — Revalidate existing identity-only candidate
- Re-inspect feat/linux-sem-identity-r2 against current linux-runner/main, central Identity Protocol, SEM schema, and provider implementation.
- Record exact base/head SHAs and file-level diff; do not cherry-pick blindly.
- Revalidate crypto/JCS implementation, signature domain separation, error mapping, idempotency, protected key persistence, and enrollment recovery.
- Port only reviewed work into a fresh bounded branch from current main, or replace it if drifted.
- Confirm no dependency on stale protocol text or unmerged SEM behavior.

### L1 — Identity client
- Implement enrollment redeem, challenge/PoP verification, signed assertion verification, and key rotation.
- Rebuild canonical transcripts byte-exactly and verify SEM signatures against the pinned trust anchor.
- Persist ComputerId, RunnerId, active key version, and private key securely in root-owned storage with restrictive permissions, atomic writes, fsync, and crash-safe rotation.
- Reuse request IDs only for retries of the same logical operation and exact payload; handle replay/conflict/expiry/revocation fail-closed.
- Make service identity, canonical authority, and ingress trust configuration explicit; never silently downgrade to plaintext.

### L2 — Data-channel client
- Implement data session issuance and signed session validation.
- Implement heartbeat, resource reports, and long-poll execution polling.
- Implement durable receipt, append-only started/exited/uncertain observations, release processing, and delivery deduplication.
- Preserve absent fields rather than serializing explicit nulls; enforce payload bounds, schema version, and unknown-field rejection.
- Implement session renewal, key revocation, reconnect/backoff, SEM restart recovery, journal replay, and uncertainty quarantine.
- Keep release handover functional during drain/failed admission.

### L3 — systemd daemon and process supervision
- Define a stable systemd service unit and daemon lifecycle for SEM client and execution supervisor.
- Complete service-level acceptance with Delegate=yes where required; verify actual cgroup hierarchy and delegated controller behavior, not merely unit-file presence.
- Reconcile durable journal, process identity, cgroup membership, and SEM delivery/observation state at startup.
- Make process identity robust against PID reuse (e.g. PID plus start-time/cgroup identity); never infer exit from PID absence without reconciliation.
- Define graceful shutdown, restart, host reboot, package upgrade, network loss, and watchdog behavior.
- Preserve existing process-core safety boundaries; do not claim production cgroup containment until tested on supported targets.

### L4 — Diagnostics and operator behavior
- Emit structured, redacted diagnostics and service health for identity, session, heartbeat, poll, receipt, observation, release, journal recovery, and cgroup supervision.
- Never log private keys, enrollment codes, session secrets, full prompt bodies, or sensitive signed transcripts.
- Distinguish daemon health, SEM channel health, process state, and business Task completion.
- Document provisioning, rotation, revocation, lost-state recovery, uncertain execution resolution, and host replacement.

### L5 — Conformance and provider integration
- Run shared identity scenarios I-1…I-14 and data scenarios D-1…D-18.
- Validate cryptographic vectors against SEM provider outputs; shape fixtures alone are insufficient.
- Add Linux tests for root-owned key storage, permissions, atomic persistence/fsync, crash recovery, PID reuse, cgroup delegation, daemon restart, duplicate suppression, and release handling.
- Run service-level tests on every declared supported distribution/kernel class; document environment and delegated controller availability.
- Add disposable SEM provider integration tests for real D-1-created delivery through poll/claim/receipt/observation, not fixture-only insertion.
- Publish exact commit, commands, results, skipped cases, and host/kernel/systemd details.

## 4. Deliverables

1. Mainline HTTP V1 identity and data-channel client in Idevance/linux-runner.
2. Stable systemd daemon/service integration and tested process/cgroup supervision boundary.
3. Root-owned protected identity store and crash-safe delivery journal.
4. Automated unit, integration, failure-injection, restart, and conformance tests.
5. Provisioning, diagnostics, and operator recovery documentation.
6. Completion report centrally linked with exact commit and reproducible evidence.

## 5. Acceptance criteria

- [ ] Candidate identity branch is re-reviewed against current main; disposition and exact SHAs recorded.
- [ ] Pass I-1…I-14 and D-1…D-18; any N/A requires written rationale and protocol-owner acceptance.
- [ ] JCS and SEM signature vectors match provider output byte-for-byte.
- [ ] Private keys and enrollment/session secrets never appear in logs or unprotected files.
- [ ] Key rotation and state updates are crash-safe; restart cannot corrupt or roll back identity state.
- [ ] Journal is durable before receipt; duplicate offers never create duplicate Harness processes.
- [ ] PID reuse, daemon crash, host reboot, and cgroup reconciliation do not generate false exited observations.
- [ ] Delegate=yes and actual delegated cgroup controllers are verified on declared supported targets.
- [ ] Release handover works during drain and new-work admission failure.
- [ ] Real D-1 allocator-created delivery reaches Linux poll/claim/receipt/observation in disposable integration tests.
- [ ] CI, formatting, static analysis, and repository-required checks pass.
- [ ] Completion report is committed and centrally linked; do not promote to Active without reviewed evidence.

## 6. Dependencies and exclusions

Dependencies:
- SEM provider implementation and D-1 allocator are on SEM main at the stated baseline.
- Central protocol records, schemas, and conformance suite are authoritative.
- Trusted TLS ingress and trust provisioning must be separately approved before real enrollment over an untrusted network.
- Supported Linux distributions, kernels, systemd versions, and cgroup controllers must be declared before production claims.

Excluded:
- SEM code/schema/migration changes.
- WSS/WebSocket or server push.
- Production enrollment, channel enablement, TLS ingress deployment, secret provisioning, migration, or rollout.
- Capability/supervision-mode matching, multi-slot execution, sandbox redesign, logs/stdout/stderr/progress, business Task authorization, and MCP integration.
- Automatic recovery/reassignment of uncertain executions.

## 7. Required workflow

1. Re-read current linux-runner/main, candidate identity branch, SEM schemas, and central contracts; record exact SHAs and drift.
2. Create a fresh bounded feature branch from current main; do not merge the candidate without review.
3. Implement L0–L5 in reviewable slices and update local protocol docs.
4. Run local tests, supported-host service tests, and disposable SEM integration tests.
5. Request independent review of crypto/canonicalization, secret storage, atomic journal, PID/cgroup lifecycle, restart reconciliation, and release semantics.
6. Merge only after required CI/review gates pass; update this task and central register with exact evidence.

## 8. Authorization boundary

This is a **task proposal, not implementation authorization**. The Linux repository owner must explicitly authorize L0–L5 before code work begins. It does not authorize production enrollment, channel enablement, TLS deployment, production secrets, migration, or rollout.


## 7. Owner decision amendment — concurrent isolated executions (2026-12-16)

The single-execution-slot restriction in §2 item 10 is superseded by [DEV-DECISION-008](../docs/dev/decisions/DEV-DECISION-008-multi-task-parallel-execution.md). Linux Runner is required by the target contract to supervise multiple independent executions concurrently when SEM admission reservations permit.

The supervisor must maintain independent cgroup/process containment, Harness Session, execution Workspace, Worktree/branch mapping, delivery journal, lifecycle/recovery state, and resource accounting per Run+Generation. Release, termination, crash, uncertainty, or cleanup for one execution MUST NOT release, mutate, or terminate another execution. Resource telemetry and capacity reservations are Computer-wide and must prevent oversubscription. Stale/unknown telemetry blocks new admission only.

This is a target-contract amendment, not evidence that the current Linux implementation supports parallel execution. Exact HTTP V1 telemetry/reservation representation remains subject to SEM provider contract reconciliation. No source change or production enablement is authorized by this amendment.
