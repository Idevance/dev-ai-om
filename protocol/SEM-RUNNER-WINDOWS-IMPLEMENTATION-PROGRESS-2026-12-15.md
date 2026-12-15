# SEM ↔ Windows Runner HTTP V1 Implementation Progress — 2026-12-15

- Task ID: `SEM-RUNNER-WINDOWS-IMPLEMENT-001`
- Status: **In Progress — bounded non-production implementation authorized by owner on 2026-12-15**
- Consumer repository: [Idevance/window-runner](https://github.com/Idevance/window-runner)
- Feature branch: `feat/sem-http-v1-client`
- Draft PR: [#13](https://github.com/Idevance/window-runner/pull/13)
- Current recorded branch head: `29dab53108738e00a91628d1bfff7771d3cd046a` (latest commit updates root `AGENTS.md` with the owner-confirmed taskId-only Harness boundary; underlying implementation code head remains `83f3ce729fafe4f7549f12076d9cccf8fa8a79b6`).
- Complete Windows .NET 10 workflow [49538328129](https://github.com/Idevance/window-runner/actions/runs/49538328129) passed Release x64 and default-platform tests for the earlier implementation code head. The later implementation code head `83f3ce729fafe4f7549f12076d9cccf8fa8a79b6` had workflow [49539126588](https://github.com/Idevance/window-runner/actions/runs/49539126588) reported running in the prior snapshot; its final result has not been reverified in this update. Latest PR head `29dab53108738e00a91628d1bfff7771d3cd046a` adds documentation-only AGENTS.md changes after that code head; CI for the latest head must be checked before merge.
- Governing contracts: [Identity](IVP-SEM-RUNNER-IDENTITY-001.md), [Data](IVP-SEM-RUNNER-DATA-001.md), [Windows task charter](SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001.md).

## 1. Work package progress

| Package | Current state | Evidence |
|---|---|---|
| W0 — documentation/transport correction | Implemented on feature branch | README, implementation plan and SEM integration mapping state HTTP POST + JSON / SEM-held long-poll; WSS is superseded for V1. |
| W1 — identity client | Implemented foundation; protocol conformance remains open | Ed25519 + restricted JCS; DPAPI CurrentUser identity store; persisted SEM authority, key-id and service-key pin; enrollment with persisted request anchor; challenge/identity assertion verification; idempotent crash-safe key rotation; signed data-session issuance with persisted request anchor and authority binding. |
| W2 — data-channel client | Implemented foundation; protocol conformance remains open | Session-header heartbeat, resource report, poll, receipt and observation methods; strict DTOs; metric Field validation; 30-second poll bound; C3 single-delivery guard; bounded payload handling; idempotent receipt/observation retries. |
| W3 — Supervisor/process integration | Partial; explicit bridge implemented | DPAPI per-delivery inbox stores the complete opaque offer before receipt; delivery ID dedup/conflict protection; receipt replay; `SemRunnerAgentLaunchCoordinator` requires committed receipt and passes only the protected inbox path plus non-secret metadata into `AgentLaunchService`/Supervisor. Core launch plans require profile opt-in via `{SemDeliveryEnvelopePath}` and reserve `WR_SEM_*` metadata keys. Real Windows process test verifies protected-path propagation; reusable `DpapiDeliveryInboxStore.ReadProtectedRecordFile` decrypt/validation API is implemented and tested; interrupted-write preservation during receipt commit is covered by a regression test. Profile-specific adapter that consumes the decrypted prompt and passes it to the selected CLI remains open, as do automatic poll-to-launch, exact process identity mapping, observation journal/replay and release stop. |
| W4 — diagnostics/operator behavior | Partial | Secret-safe diagnostics; WPF manual operator controls; explicit out-of-band service-key fingerprint confirmation; non-production runbook. Production monitoring and full recovery operations remain open. |
| W5 — conformance/integration | Partial | Imported SEM identity and data-session crypto fixtures; tests cover provider identity/challenge/assertion/rotation vectors, data-session vector, key-rotation flow, DPAPI state, data client wire behavior and durable-receipt ordering. Full shared 32-scenario suite and real SEM D-1 disposable integration remain open. |

## 2. Safety boundaries

- Central protocol records remain Draft. This progress report does not promote either protocol to Approved/Active.
- HTTP client is restricted to controlled internal HTTP. The supplied handler disables redirects, cookies and proxy forwarding. No TLS/HTTPS implementation or production trust ingress is claimed.
- The SEM service public key is entered out-of-band, fingerprinted and explicitly confirmed by the operator; identity and data session are bound to the persisted authority pin.
- Prompt body is stored only as opaque, DPAPI-protected delivery envelope material. It is not parsed, rendered, logged or treated as AI-PM business Task content.
- Poll/receipt UI intentionally does not launch a Harness or execute a release.
- No SEM, AI-PM or Linux Runner source was changed; no production migration, channel enablement, enrollment or deployment was performed.

## 3. Blocking decisions/evidence before full W3/W5 completion

1. V1 does not define an Unattended/User-supervised or per-delivery supervision requirement mapping. Do not invent one or auto-admit work.
2. SEM delivery carries `prompt.content_type/body`, while a Runner-local DPAPI handoff contract now passes the protected inbox-record path and non-secret metadata to an explicitly opted-in profile. The profile adapter that consumes the decrypted prompt through the selected CLI's supported prompt-input interface remains open; no business Task authority is transferred to Runner.
3. Exact Windows `process_identity` JSON field names and release_id/epoch to Supervisor stop-path mapping must be agreed before process observations/releases are connected.
4. Full identity/data conformance must pass against SEM-owned schemas and all shared scenarios; local fake-handler tests do not substitute for provider integration.
5. Disposable SEM integration must exercise D-1 allocator-created delivery through poll/claim/receipt/observation and restart/failure cases.
6. TLS ingress, trust provisioning, production channel configuration, migration and rollout require separate authorization.

## 4. Next implementation sequence

1. Close any CI failures at PR #13 head and run the final Windows .NET 10 build/test workflow, including the new real-process opaque-path handoff test.
2. Independently review cryptographic canonicalization, trust pinning, DPAPI state transitions, retry/idempotency and durable inbox crash windows.
3. Resolve the supervision-mode and prompt/bootstrap contract decisions.
4. Complete the profile-specific DPAPI decrypt/consume adapter and integrate accepted delivery with the existing two-phase Supervisor launch protocol; then implement exact Windows process identity, release stop and observation reconciliation.
5. Run the full conformance suite and disposable SEM D-1 integration.
6. Only then request PR review/merge; production rollout remains a separate task.

The implementation task is **in progress**, not completed. All W3/W5 acceptance criteria and all production activation gates remain unchecked.

## 5. Owner architecture correction — TaskId-only Harness bootstrap (2026-12-15)

**This correction supersedes the previous plan to complete W3 by decrypting and injecting the SEM PromptBody into a selected CLI. That is not the target architecture.**

Confirmed execution flow:

1. SEM dispatches infrastructure work to Runner.
2. Runner performs local admission checks and starts the selected Harness. Its bootstrap is limited to `taskId` and minimum approved non-secret launch metadata.
3. The first Harness target is OpenCode, with both CLI and desktop forms in scope.
4. OpenCode itself connects to `idevance-mcp`, calls the Task retrieval capability using `taskId`, and obtains the Task plus authorized context.
5. OpenCode performs the work and uses MCP for relevant tools, progress and result submission. Runner does not participate in the business workflow after launch; it only supervises the process and reports infrastructure/process facts.

### Explicit consequences for current PR #13 implementation

- The DPAPI opaque PromptBody inbox and protected-envelope-to-Supervisor bridge are historical implementation work, not the target Task execution handoff. Do not extend them into a profile-specific PromptBody consumer.
- Do not pass Task/Prompt content through Runner argv, stdin, environment variables, temp files, DPAPI inboxes, local journals or logs.
- Do not silently reinterpret SEM `prompt.content_type/body` as a taskId. The current SEM delivery wire contract does not yet define the required Task reference/bootstrap mapping. A coordinated protocol amendment must define this before implementation depends on it.
- No code or protocol wire change is authorized by this architecture clarification alone. First produce the bounded protocol design and reconcile SEM provider ownership, MCP task lookup/authentication, and Runner bootstrap semantics.

### Revised next sequence

1. Pause the profile-specific PromptBody consumer work; preserve the current PR as Draft while reconciling its W3 scope.
2. Design the SEM-to-Runner task reference and Runner-to-Harness taskId bootstrap contracts; explicitly define authorization binding, replay/idempotency, compatibility and failure behavior.
3. Confirm the actual `idevance-mcp` Task retrieval capability and caller identity/authorization requirements against its provider contract and implementation.
4. Design the OpenCode CLI and desktop launch adapter without making Runner a Task proxy.
5. Only after the protocol design is reviewed and separately authorized, implement the adapter and update conformance tests.

Status remains **In Progress**. W3 must be re-baselined against this owner clarification; existing DPAPI handoff tests prove protected-path mechanics only and do not count as proof of the desired taskId-to-MCP execution flow.