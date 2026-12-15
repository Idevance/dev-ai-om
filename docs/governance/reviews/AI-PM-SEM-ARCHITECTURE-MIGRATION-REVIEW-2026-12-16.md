# AI-PM SEM Architecture Family — Migration Review

- Date: 2026-12-16
- Status: **Reviewed; partial migration; protocol-specific material blocked pending reconciliation**
- Source repository: `Idevance/ai-pm`
- Source branch baseline: `master@f040e94126f29132b48e8d1fde293a328c12ec42`
- Scope: `docs/architecture/server-execution-management/`
- Governing architecture: [Execution Boundary: SEM, Runner, Harness and MCP](../../cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md)
- Related decisions: [DEV-DECISION-008](../../dev/decisions/DEV-DECISION-008-multi-task-parallel-execution.md), [Workspace Lifecycle Design](../../designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md)
- Related protocol: central SEM↔Runner HTTP Data Channel V1 contract (HTTP POST/JSON + SEM-held long-poll); identity channel is a separate boundary.

## 1. Executive conclusion

The AI-PM SEM architecture family contains useful, carefully developed execution-safety and infrastructure ownership decisions. However, much of its detailed control/data transport model was written around Runner↔SEM WSS carrying commands, ACKs, process evidence and resource reports. The current central SEM↔Runner V1 data-channel direction is HTTP POST/JSON with SEM-held HTTP long-poll. These documents cannot be copied wholesale into central normative architecture.

The migration preserves the valid infrastructure/business authority split, per-Run Workspace isolation, process-evidence safety, resource-aware admission and independent execution lifecycles. It does not adopt stale WSS data-plane assumptions, nor does it treat proposed protocol/API/schema details as frozen.

## 2. Source documents read

The following documents were read from the AI-PM source branch baseline in the header. Blob SHAs identify the exact file revisions.

| Source document | Blob SHA | Source status / classification | Migration disposition |
|---|---|---|---|
| `decision-record.md` | `48b6bc04b6917c660ef5fbf4ce2d43cc02519796` | Formal SEM V1 decision register; ADR-SEM-01…26 | Preserve ownership, idempotency, fencing, no-backup and resource admission semantics. Protocol-specific WSS decisions require cross-protocol reconciliation. |
| `protocol-contracts.md` | `d2a2a7eb7c22613461678b440df63ce7d80e8dbf` | Normative design target; exact routes/functions pending code reconciliation | **CONFLICT_BLOCKED** for wholesale migration: describes WSS as Runner control/data path, conflicting with current HTTP data-channel contract. |
| `domain-model.md` | `8d6e324c85938c797388865c69ff17f3c4e589c0` | Normative architecture target, not implementation claim | Run/Attempt lineage, HIR, resource reservation and Workspace-loss safety concepts are reusable; map exact resource identity to central Workspace lifecycle. |
| `state-machines.md` | `2ff1f4e8123f1b9ca69408b340fad29baadb7901` | Target behavior; several later sections Review Pending | Preserve separate Run/Lease/termination/HIR concepts; protocol adapters and review-pending Detached/Interaction details require further review. |
| `execution-safety.md` | `df7e6be55fae70b39dbe30fd75aefd1e9f945210` | Phase 0 architecture design; not implementation authorization | Core safety rules are compatible: lease expiry is not death, E4/E5 isolation, per-Attempt Workspace, no reuse while uncertain. Exact WSS evidence transport is not adopted without protocol mapping. |
| `security-model.md` | `1e7d8ab57bd65be4b1eae3484bf9a242e2ca1d07` | Security design baseline | SEM service identity and Runner identity are distinct infrastructure principals. Harness per-Run credentials conflict with the unresolved simpler internal-team MCP identity direction; do not adopt as current MCP rule. |
| `failure-recovery.md` | `95d4943cdd7e1b7017bbe3dc58b73562ecc033b5` | Failure/recovery design | Preserve uncertain-process, volume-loss and no-blind-reassignment principles. Transport-specific WSS procedures need reconciliation. |
| `service-protocol-security-and-persistence.md` | `5920839e3c28a660f792f083e6df7fb96ef8679f` | SEM-02C detailed service/security/persistence baseline | Platform↔SEM service identity, device authorization and SEM-private persistence remain candidates for central protocol/security migration; WSS control payload and route details remain blocked pending protocol split/reconciliation. |
| `testing-and-acceptance.md` | `fad13e32469270bf8eec1c5c6689452f757778ee` | Acceptance requirements, not evidence of passing tests | Retain as provider test requirements; map cross-repository conformance assertions to central protocol acceptance. D2 acceptance requirements are aligned with DEV-DECISION-008 but remain unproven. |
| `consistency-review.md` | `92d22c6fb906ed7af48c7e4c348701b1131bc55d` | Design consistency review; explicitly Design In Progress | Retain as historical design review/evidence. Its WSS control-plane assumptions and design-complete blockers must be rechecked against current central protocol decisions. |
| `resource-aware-runner-scheduling.md` | `52985382da79a32645b273f6ce365ec60d02f421` | Approved Architecture Decision ADR-SEM-26, 2026-11-25 | Resource profile, fresh telemetry, atomic reservation, Claim ordering, unknown/stale fail-closed and no active-run disruption are aligned with DEV-DECISION-008. WSS resource-report transport is superseded by current HTTP data-channel direction. |
| `runner-supervision-and-handoff.md` | `5b7c824df2dec53fc19fe22069732b836ec1e842` | Phase 4/5 design; Q1=B, Q2=B, Q3=A recorded | HIR, supervised/unattended distinction, safe handoff and one-writer Workspace concepts are reusable. WSS command/ACK and resource-report routes need transport reconciliation. |

## 3. Reusable architecture content

The following rules are consistent with the current central Idevance architecture and may be carried forward:

1. **Business authority remains AI-PM.** SEM does not own Task business status, formal approvals, business completion or delivery acceptance.
2. **SEM owns infrastructure coordination.** It coordinates dispatch/release, execution reservations and infrastructure lifecycle facts; it does not become a second Task authority.
3. **Runner owns local process truth.** It observes and supervises local Harness processes and must provide verifiable process/termination evidence.
4. **Harness uses MCP for business work.** It retrieves Task/context and submits progress/results through the authenticated AI-PM MCP boundary.
5. **Lease expiry is not process death.** Heartbeat loss, Workspace loss, volume loss, CPU=0 or resource telemetry staleness do not prove process termination.
6. **E4/E5 uncertainty must remain isolated.** No blind retry, reassignment, Workspace deletion or reservation release without the required evidence or separately authorized risk disposition.
7. **Each Run Attempt has independent writable resources.** A replacement Attempt gets a new Workspace/Worktree and branch; active Attempts never share writable Workspaces/Worktrees.
8. **Resource-aware admission is separate from business authority.** SEM uses fresh telemetry, task resource profiles and atomic reservations before Platform Claim; unknown/stale metrics block new admissions only.
9. **Resource pressure does not terminate active work in V1.** It can queue/reject new work; active executions remain governed by process evidence and their existing authorization.
10. **Implementation/acceptance is separate.** A design acceptance criterion is not proof that code or tests have passed.

These rules are already represented at the appropriate level in the central execution boundary, DEV-DECISION-008 and Workspace Lifecycle Design. Do not create duplicate competing architecture documents merely to copy every SEM section.

## 4. Conflicts and required reconciliation

### 4.1 WSS data/control channel versus HTTP long-poll data channel

AI-PM SEM documents commonly place Runner commands, command receipt/ACK, process-exit evidence and resource reports on WSS. Current central SEM↔Runner V1 Data Channel uses HTTP POST/JSON plus SEM-held HTTP long-poll. The identity/connection channel must be distinguished from the data-message channel; WSS identity proof must not be misrepresented as authorization to carry every data-plane message.

**Disposition:** Do not migrate WSS data-message routes as current V1 contract. Map each message family (dispatch, command, ACK, process evidence, resource report, release) to the exact central Protocol ID/version. Keep identity authentication separate from data transport. Protocol provider must update schemas and conformance tests before implementation relies on a changed contract.

### 4.2 TaskId-only bootstrap versus opaque PromptBody delivery

The current Owner-confirmed execution boundary requires Runner to bootstrap Harness with TaskId and minimal non-secret launch metadata; Harness retrieves Task content and authorized context through `idevance-mcp`. The SEM documents' older flow often says SEM sends opaque prompt/body to Runner and Runner delivers the prompt to Harness.

**Disposition:** TaskId-only bootstrap governs. Do not use `prompt.body`, correlation ID or a Runner-managed side channel as a substitute for Harness MCP retrieval.

### 4.3 Harness MCP credential model

The AI-PM SEM security model describes per-Run or per-Repository minimum-scope Harness credentials. The Owner has expressed a preference for a simpler internal-team MCP identity with broad team permissions, but the exact central identity decision is not yet recorded. This is not the same as SEM↔Runner infrastructure authentication.

**Disposition:** Keep the per-execution MCP credential design as a proposal/source option, not an approved current contract. Do not weaken authentication, authorization, tenant/project boundaries, protected approval gates or audit. Resolve this as a separate central Owner decision before migration.

### 4.4 One active execution slot versus D2 multi-Run concurrency

Older README/decision material contains a one-slot/one-active-run-per-Computer assumption. ADR-SEM-26 and the 2026-12-16 Owner reaffirmation explicitly select multiple independent Task/Run executions per Computer. The default of one active execution instance per Task remains unchanged.

**Disposition:** D2 / DEV-DECISION-008 supersedes the one-slot-per-Computer assumption. Keep the per-Workspace single-writer rule. Windows/Linux runtime proof and calibrated thresholds remain outstanding.

### 4.5 Workspace identity and cleanup ownership

Older SEM designs describe SEM-local Workspace ownership and cleanup, while the central Workspace Lifecycle Design assigns business retention/cleanup authorization to AI-PM and local process/filesystem safety to Runner. SEM coordinates infrastructure facts only.

**Disposition:** Central Workspace Lifecycle Design governs. Reconcile each old cleanup/retention statement against the central owner/authorization split; do not migrate SEM as an independent cleanup authority.

## 5. Resource-aware admission — migrated decision scope

The following ADR-SEM-26 semantics are represented by central DEV-DECISION-008 and Workspace Lifecycle Design:

- Fresh CPU, memory and actual Workspace-volume telemetry.
- Task resource profile includes CPU, peak memory and Workspace growth.
- Atomic per-Runner reservation before Platform Claim.
- Ambiguous Claim outcome retains reservation and reuses the same idempotency key.
- Stale/unknown telemetry blocks new admission only.
- Reservations release only after definitive Claim rejection or safe terminal/termination handling.
- No automatic termination, pause or migration of active Runs due to resource pressure.
- At least two independent Runs must be proven concurrently on one Computer; each has independent Workspace, per-repository Worktree/branch, Harness Session, process identity and journal.
- Resource thresholds, fairness and reservation reconciliation require measured calibration before production enablement.

The WSS-specific `runner.resource.report` message is not migrated as a normative HTTP payload. The provider must map these semantics into the current HTTP Data Channel Protocol.

## 6. Implementation evidence boundary

The SEM source family explicitly distinguishes target design from code reality. The source consistency review states that SEM was not Design Complete and lists implementation blockers. The acceptance file lists tests that remain unpassed until actual services/integrations run.

This migration therefore makes no claim that the following are implemented or accepted:

- Independent SEM database and all seven SEM-owned tables.
- Platform↔SEM service API and service JWT lifecycle.
- Runner connection ticket, revocation and data channel.
- Process-exit evidence spool, E3 validation and uncertain recovery.
- Resource telemetry and atomic admission reservations.
- Same-Computer multi-Run execution on Windows or Linux.
- HIR, E6, Detached recovery or Workspace cleanup authorization.

Implementation repositories and exact test/CI evidence remain authoritative for those facts.

## 7. Migration disposition and next actions

- **PARTIAL_MIGRATION:** business/infrastructure ownership, process-evidence safety, Workspace isolation, resource admission and D2 concurrency semantics.
- **CONFLICT_BLOCKED:** WSS data-plane contracts, prompt-body relay, and per-execution Harness MCP credential assumptions.
- **RETAIN_LOCAL_IMPLEMENTATION:** detailed provider code mappings, OS-specific process APIs, SEM table DDL, local runbooks and tests, with central Protocol IDs and architecture links.
- **NOT_REVIEWED:** remaining SEM files and all non-SEM AI-PM architecture subfamilies.

Next work:
1. Create a per-message mapping from legacy WSS message types to current central HTTP Data Channel Protocol fields/operations.
2. Reconcile SEM identity/connection proof separately from the HTTP data channel.
3. Resolve the Harness MCP identity decision centrally before rewriting credential details.
4. Review the remaining SEM documents (deployment topology, worker role separation, session manager, migration roadmap, operational runbook, code-contract mapping, corrective design packages) one by one.
5. Do not alter SEM code, DB schema or protocol implementation as part of documentation migration without a separate authorized Task.

No source code, migrations, protocol schemas, tests, CI, deployments or PRs were changed or executed by this review.
