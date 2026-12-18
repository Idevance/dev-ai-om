# SEM Authority Boundary Document — Migration Review

- Date: 2026-12-16
- Status: **Reviewed; migration blocked pending central conflict resolution**
- Source: [SEM authority boundary and execution message model](https://github.com/Idevance/sem/blob/main/docs/architecture/SEM-AUTHORITY-BOUNDARY-AND-EXECUTION-MESSAGE-MODEL.md)
- Source baseline: `Idevance/sem@fb00e7b4414bc6efc9fc87f11541d62ad31f5193`
- Central baseline compared: [Execution Boundary — SEM, Runner, Harness and MCP](https://github.com/Idevance/dev-ai-om/blob/main/docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md), `Idevance/dev-ai-om@5ffedf02044cb7f7702c4aeb3629b729502d416a`
- Governing policy: [Documentation Authority and Migration Policy](DOCUMENTATION-AUTHORITY-AND-MIGRATION-POLICY.md)

## 1. Scope reviewed

The complete source document was read, including its authority split, canonical flow, independent lifecycles, message principles, failure/recovery, removals from the old model, security requirements, transport profile and companion contract.

## 2. Content consistent with the central baseline

The following concepts can be retained in a future central rewrite, subject to protocol/status checks:

- AI-PM owns business Task state, business approvals and business completion.
- SEM owns infrastructure execution coordination, delivery ledger and resource reservations; it must not become a second business authority.
- Runner owns local Harness process supervision and OS process observations.
- Process exit, transport receipt, resource release and business Task completion are separate facts.
- Harness obtains business context and performs business operations through AI-PM MCP.
- Execution identity/generation fencing, idempotency, uncertain Runner recovery and resource telemetry are distinct infrastructure concerns.
- Workspace/worktree deletion or loss is not process-exit evidence.

## 3. Material conflicts — do not migrate as normative content

### 3.1 Prompt delivery versus TaskId-only bootstrap

The SEM source says SEM routes an opaque prompt/body to Runner and Runner delivers the prompt to Harness. The central Owner-confirmed execution boundary requires Runner to launch the Harness with a minimal `taskId` bootstrap; Harness retrieves Task content and authorized context itself through `idevance-mcp`. Runner must not be the Task-content delivery channel.

**Disposition:** The source prompt-relay flow is not copied into central normative documentation. The central TaskId-only rule governs until formally amended.

### 3.2 Delegated per-execution identity proposal

The SEM source describes a per-execution delegated grant and two-stage Runner-bound credential bootstrap. The central execution boundary currently records TaskId-only bootstrap and requires independent MCP authorization, while the more elaborate delegated bootstrap remains a proposal/audit subject rather than a ratified contract. The Owner has expressed a preference for a simpler internal-team identity model, but that preference must be recorded as a precise central decision before it can replace existing authorization requirements.

**Disposition:** Preserve the source as a proposal. Do not describe delegated-grant issuance or bootstrap exchange as an approved or implemented capability. Do not weaken authentication, authorization or audit requirements by interpreting “wide permissions” as an unauthenticated interface.

### 3.3 Transport model mismatch

The SEM source describes Platform↔SEM HTTP/HTTPS and Runner WSS deployment profiles. The central protocol registry and current cross-repository audit distinguish the ratified SEM↔Runner HTTP long-poll data-channel direction from older WSS design assumptions; Platform↔SEM is a separate protocol boundary. The source's transport statements cannot be transplanted as a single current Idevance transport rule.

**Disposition:** Resolve each protocol boundary against its exact central Protocol ID, version and status. Do not migrate WSS/HTTPS statements as current implementation facts.

### 3.4 Companion protocol remains Draft

The source links a companion execution identity/lifecycle/fencing/delivery contract explicitly marked Draft/review-pending. Migration must preserve that status and must not convert it into an Approved protocol.

## 4. Recommended central rewrite

Do not copy the source document wholesale. Produce a consolidated central architecture document from the already-confirmed execution boundary, the SEM authority model, DEV-DECISION-008/ADR-SEM-26 resource admission, and the current central Protocol Catalog. Keep each protocol's status explicit. Separate:

1. Business authority and MCP access path.
2. SEM infrastructure execution lifecycle and resource reservations.
3. Runner local process/Workspace supervision.
4. Harness business execution and result submission.
5. Cross-boundary message contracts, with Protocol IDs and versions.
6. Independent lifecycles, fencing and recovery evidence.

Before publishing that consolidated document as the replacement, reconcile the three conflicts above and obtain any required Owner decision. No source code, protocol, schema, migration or runtime changes are authorized by this review.

## 5. Migration disposition

`CONFLICT_BLOCKED` — reviewed and classified; no wholesale migration. The source remains available as historical/proposal material with its original status. The central execution boundary remains authoritative where it already states the Owner-confirmed behavior.
