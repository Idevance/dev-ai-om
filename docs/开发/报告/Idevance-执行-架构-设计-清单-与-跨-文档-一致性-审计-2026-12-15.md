# Idevance Execution Architecture Design Inventory and Cross-Document Consistency Audit

- Date: 2026-12-15
- Status: **Read-only audit complete; architecture baseline not yet consolidated or ratified**
- Scope: five implementation repositories plus the central architecture/governance repository
- Method: inspect current default-branch README, architecture/design/protocol documents and selected task/decision records; compare authority, lifecycle, transport, identity, concurrency and implementation status.
- Authorization: documentation audit only. No source, schema, migration, test, CI, configuration, deployment, PR, merge, release or runtime changes were made.
- Important limitation: this is a design/document consistency audit, not a fresh full source/test audit of every repository. Implementation claims below are attributed to the current repository README or existing evidence documents unless explicitly stated otherwise.

## 1. Exact default-branch baselines

| Repository | Default branch | HEAD checked on 2026-12-15 | Role |
|---|---|---|---|
| `Idevance/dev-ai-om` | `main` | `1c82a740200d827fef71176dd61dfb8f0bae2ff1` | Central architecture, protocol registry, cognition and development governance |
| `Idevance/ai-pm` | `master` | `b27d2cda2fd72e085a1566d9f07e651ef4ae3d88` | Business authority: Task, Run/Attempt, authorization, delivery, review and acceptance |
| `Idevance/sem` | `main` | `89cb8d0beff937d55977da7e83818dfdd466ee04` | Infrastructure execution, dispatch, delivery, binding and release |
| `Idevance/window-runner` | `main` | `ba4087c5413dbf1558c1add4a741f11dd2a999c0` | Windows local Harness launcher and process supervisor |
| `Idevance/linux-runner` | `main` | `30b7380d89ddc28bcdc37724c89c4e971e387490` | Linux local Harness launcher and process supervisor |
| `Idevance/mcp` | `main` | `a3ef42460b5b179008b4232148fcbc26681ab0d7` | Independent agent-facing MCP gateway design |

The HEADs above were obtained from the latest commit on each default branch during this audit. File-level blob SHAs and canonical paths are recorded in the sections below. No non-default branch or open PR is treated as an approved baseline.

## 2. Existing design inventory

### 2.1 Central cognition and governance

| Artifact | Current recorded status | What it already establishes |
|---|---|---|
| `docs/cognition/research/ORCA-AGENT-ORCHESTRATION-COMPARISON-2026-12-11.md` | Research / Proposed | Coordinator/Worker and Worktree comparison; selectively borrow isolation and collaboration patterns, not adopt Orca as Idevance runtime |
| `docs/cognition/research/IDEVANCE-ATTEMPT-WORKSPACE-RUNNER-LIFECYCLE-RESEARCH-2026-12-11.md` | Research / Proposed | Business Attempt, SEM Execution, Runner Process and Workspace are distinct identities/lifecycles |
| `docs/cognition/research/IDEVANCE-WINDOWS-LINUX-RUNNER-WORKSPACE-GAP-AUDIT-2026-12-11.md` | Research / Proposed | Historical cross-platform Workspace gap baseline; must be refreshed against current Runner heads |
| `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md` | **Owner-approved design baseline** (2026-12-12), not runtime contract | Per-Run Worktree identity, explicit continuation/handoff, dirty-work preservation, resource ownership, cleanup eligibility |
| `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md` | **Owner-approved bounded design amendment**, not protocol-frozen | AI-PM authorization, SEM relay only, Runner local safety enforcement, opaque one-time handle, online consume, fail-closed cleanup |
| `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md` | **Owner Approved — Design Baseline** (2026-12-12) | Six Workspace lifecycle and seven cleanup decisions; explicitly no implementation/protocol freeze |
| `docs/dev/tasks/DEV-TASK-037-ai-collaboration-task-execution-workflow-design.md` | Proposed / Not Authorized | Broader AI collaboration workflow, Task/WorkPackage/Run/Session, external Harness, evidence/review/acceptance; not a prerequisite for narrow 0.5 execution integration per DEV-PLAN-010 |

### 2.2 AI-PM architecture documents

| Artifact | Current recorded status | Relevance / caveat |
|---|---|---|
| `docs/architecture/server-execution-management/README.md` | Architecture design in progress / Corrective Design Review Pending | Historical Platform/SEM/Runner decomposition; contains older WSS topology and old worker architecture |
| `docs/architecture/server-execution-management/decision-record.md` | Formal ADR register | ADR-SEM-01…25 record many authority and lifecycle decisions; ADR-SEM-26 separately approves resource-aware same-PC multi-Run concurrency |
| `docs/architecture/server-execution-management/runner-supervision-and-handoff.md` | Architecture design | HIR, takeover, generation fencing and resource-aware concurrency; contains the ADR-SEM-26 multi-concurrency direction |
| `docs/architecture/runner-codebase-baseline-assessment.md` | Implementation assessment | Useful source baseline, but must be refreshed to current AI-PM HEAD before relying on old line-level findings |

### 2.3 SEM architecture and protocol documents

| Artifact | Current recorded status | Relevance / caveat |
|---|---|---|
| `docs/architecture/SEM-AUTHORITY-BOUNDARY-AND-EXECUTION-MESSAGE-MODEL.md` | User-confirmed architecture direction; protocol mapping in progress | AI-PM owns business state; SEM opaque transport/runtime management; Runner owns local process truth; Harness uses AI-PM MCP |
| `docs/architecture/server-execution-management/lifecycle-state-machines-and-crash-consistency-draft.md` | Detailed design draft / review pending | Three lifecycles, identity tuple, idempotency, crash recovery and fencing; explicitly not an approved implementation contract |
| `docs/protocol/EXECUTION-IDENTITY-LIFECYCLE-FENCING-DELIVERY-CONTRACT-DRAFT.md` | Detailed design draft / review pending | Grant claims, Runner-bound two-stage bootstrap, generation/revocation and separate authority |
| `docs/protocol/PLATFORM-SEM-EXECUTION-MESSAGE-PROTOCOL-DRAFT.md` | Draft 0.2 / architecture review only | Replacement Platform–SEM–Runner message protocol; not implementation-authorizing |
| Central `protocol/IVP-SEM-RUNNER-DATA-001.md` | Draft 1.0.0-draft.3; HTTP long-poll transport ratified | SEM identity/data endpoints and D-1 delivery creation implemented on SEM main; Runner clients Proposed; business Task content excluded |

### 2.4 Windows Runner

| Artifact | Current recorded status | Relevance / caveat |
|---|---|---|
| `README.md` | Current product/implementation summary | C#/.NET 10 + WPF; one execution slot; Agent CLI fetches/submits Task through Idevance MCP; Runner carries no Task content; Workspace preparation and MCP bootstrap exist |
| `docs/architecture/WR-WINDOWS-ARCH-01.md` | User-confirmed product baseline | One Desktop Agent, one Supervisor, one execution slot; process and identity lifecycle |
| `docs/architecture/REWRITE-01-AUDIT-AND-DESIGN.md` | Target design / audit | Minimal Windows Agent Launcher + Process Supervisor; no Task planning/business orchestration |
| `docs/architecture/REWRITE-01-DISPOSITION.md` | Implementation disposition | Records implementation and tests; the current README reports 232 deterministic/real-machine tests green. This audit did not rerun them |
 
### 2.5 Linux Runner

| Artifact | Current recorded status | Relevance / caveat |
|---|---|---|
| `README.md` | Current implementation summary | Headless systemd-managed Supervisor; one execution slot; standalone Rust process core is in development and is explicitly not production-ready |
| `docs/architecture/CLI-AGENT-EXECUTION.md` | Architecture proposal | Per-execution CLI Agent launch and Workspace concepts; not proof of complete Workspace manager |
| `docs/architecture/LINUX-PROCESS-CORE-V0.1.md` | Process-core design/implementation reference | Process identity and cgroup/containment evidence; process-group signaling alone is insufficient for slot release |

### 2.6 MCP

| Artifact | Current recorded status | Relevance / caveat |
|---|---|---|
| `README.md` | V1.0 architecture design set; no implementation code | Independent gateway design; explicitly not an execution runtime |
| `docs/architecture/smark-mcp-v1-architecture-baseline.md` | Proposal for independent review | Stateless Streamable HTTP gateway, human credential pass-through, upstream AI-PM business authority |
| `docs/architecture/smark-mcp-upstream-contracts-v1.md` | Design / gap register | Upstream REST/API prerequisites and missing capabilities |
| `docs/security/smark-mcp-remote-authz-threat-model-v1.md` | V1.0 security design | Human credential caller model; no token minting in gateway; Runner credentials disjoint |
| `docs/architecture/smark-mcp-v1-open-decisions.md` | Open decision register | OPEN-2 separates Runner/SEM path from desktop gateway; OPEN-6 per-agent credentials before unattended rollout; OPEN-7 upstream execution REST APIs |

## 3. Cross-document consistency findings

### C-01 — TaskId-only versus opaque bootstrap reference

**Severity: P0 — Owner decision required before wire-contract freeze.**

- The central `EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md` is explicitly Owner-confirmed and was reaffirmed on 2026-12-15: Runner passes `taskId`; Harness retrieves Task through `idevance-mcp` using `taskId`.
- Root `AGENTS.md` calls the taskId-only rule mandatory.
- HDA-03 and the current working proposal select an AI-PM-issued opaque `bootstrap_reference`, SEM opaque relay, Runner unchanged pass-through and Harness redemption.
- These designs share the same security objective (Runner does not carry Task content; selector is not authorization) but differ in the bootstrap selector and redemption flow.
- The newer working proposal, audit report and unmerged PR documentation are not equivalent to a replacement Owner-confirmed cognition decision or provider-owner ratification.

**Required closure:** explicit Owner disposition; update the canonical Execution Boundary and AGENTS.md together; define whether taskId-only remains the normative V1 flow or is superseded by opaque-reference bootstrap. Do not silently pick either.

### C-02 — Runner-facing prompt/body semantics do not yet match the fixed Bootstrap Prompt direction

**Severity: P0 — Protocol/provider design blocker.**

- HDA-03 documents the AI-PM dispatch path that currently puts Task title/description into `prompt_body` and puts Task ID into `correlation_id`.
- Central `IVP-SEM-RUNNER-DATA-001` describes prompt bodies as opaque bootstrap material and sets a delivery prompt-size limit; it prohibits Runner receiving/persisting AI-PM business Task content.
- SEM's authority model and older message model still describe AI-PM sending an opaque prompt/body and Runner supplying that prompt to Harness.
- The fixed Runner-authored Bootstrap Prompt + opaque selector is a materially different payload contract. The current SEM delivery schema has no dedicated `bootstrap_reference` field; strict schema compatibility and the existing required `prompt` field need explicit disposition.

**Required closure:** coordinated AI-PM/SEM/Runner contract amendment defining the dedicated field, schema versioning, old/new consumer behavior, and whether `prompt` is removed, optional, or reserved for a separately defined workload. No fake empty prompt or prompt/correlation fallback.

### C-03 — Runner transport documentation is stale/inconsistent across repositories

**Severity: P1 — Documentation and provider/consumer contract alignment.**

- Central `IVP-SEM-RUNNER-DATA-001` records HTTP POST + JSON + server-held long polling as the ratified V1 transport; WSS/persistent connections are out of scope for that data channel.
- SEM's current data-channel protocol and D-1 work follow this HTTP long-poll direction.
- Windows `README.md` and older AI-PM SEM architecture docs still describe authenticated WSS as the Runner dispatch/data channel.
- The identity channel and data channel must not be conflated: a WSS-era document may remain relevant to historical/other channels, but the current Runner data protocol is HTTP long-poll.

**Required closure:** provider owners reconcile Windows/Linux README and architecture docs, AI-PM architecture references and SEM README with the ratified transport decision. Clearly label identity channel vs data channel and superseded WSS assumptions.

### C-04 — One execution slot per Computer versus same-Computer multi-Run admission

**Severity: P0 — Owner/product capacity decision required before concurrency claims or acceptance planning.**

- DEV-DECISION-PACKAGE-006 (2026-12-12), DEV-PLAN-010, current Windows Runner README and current Linux Runner README specify one active execution slot per Computer.
- AI-PM `decision-record.md` still contains ADR-SEM-26, which records an Owner-confirmed resource-aware design for admitting multiple concurrent Runs on the same PC using CPU/memory/disk telemetry and atomic reservations.
- The later one-slot baseline appears to be the current 0.5 target, but no explicit supersession/amendment of ADR-SEM-26 was found in the inspected records.

**Required closure:** confirm whether ADR-SEM-26 is superseded for Idevance 0.5 or whether the one-slot rule is only a Runner-local profile/process constraint with a different multi-Run execution topology. Update the authoritative ADR and all acceptance targets. Do not infer concurrency from telemetry capability.

### C-05 — “Workspace is not backed up” versus “dirty work must be preserved”

**Severity: P1 — Terminology and lifecycle clarification; likely reconcilable.**

- AI-PM ADR-SEM-17 / SEM documentation say Workspace/Worktree/Git Mirror are not backed up.
- DEV-DECISION-PACKAGE-006 and the Owner-approved Workspace Lifecycle Design require dirty, untracked, unpushed or uncertain work to be preserved and not silently discarded.
- These are not necessarily contradictory: *no backup/restore guarantee* can coexist with *do not delete valuable or unknown state*. The current documents should state this distinction explicitly so “disposable Workspace” cannot be read as permission for automatic deletion.

**Required closure:** normative wording: no Workspace backup/restore service is promised; in-place resources remain retained when content/inventory is dirty or unknown; destructive cleanup still requires the separate AI-PM authorization and Runner local safety contract.

### C-06 — MCP gateway V1 caller model does not yet support the delegated Harness path

**Severity: P0 — Identity/product integration decision required before unattended Harness integration.**

- MCP V1 design describes human credential pass-through, no gateway token minting, and a separate Runner/SEM path that continues to call AI-PM's legacy `/mcp`.
- OPEN-6 proposes per-agent-install credentials as future identity evolution and says this is a prerequisite for unattended production use.
- The current HDA-01/02 direction requires an unattended Harness caller class with a per-execution AI-PM Delegated Execution Grant, distinct from human-attended user-credential clients.
- These are different caller classes and authorization lifecycles. The existing MCP V1 design does not itself define bootstrap-reference redemption, per-execution grant injection, or the narrow delegated operation allow-list.

**Required closure:** decide whether `Idevance/mcp` is the actual Harness endpoint for this workflow or only the human/desktop gateway; define a separate unattended caller class and upstream AI-PM grant enforcement. Do not reuse a human JWT, CPK credential, SEM service identity or Runner identity as the Harness grant.

### C-07 — Workspace design is not implemented symmetrically on Windows and Linux

**Severity: P1 — Implementation capability gap, not a design contradiction.**

- Owner-approved Workspace Lifecycle Design assigns host-local preparation and Git Worktree capability to Runner-controlled infrastructure.
- Current Windows Runner README reports a per-execution Workspace preparer.
- Current Linux Runner README describes process supervision and says the process core is not production-ready; it does not claim a full Repository/Worktree/Workspace manager.
- The 2026-12-11 Windows/Linux Workspace gap audit is therefore historical evidence only; its findings must be refreshed against current source and tests before any parity claim.

**Required closure:** define one shared logical Repository/Worktree capability contract, then record platform-specific support as implemented/partial/unsupported with exact tests. Do not assume Windows capability exists on Linux.

### C-08 — DEV-TASK-037 is broader than the immediate execution integration

**Severity: P2 — Scope sequencing, not a blocker for the narrow protocol work.**

- DEV-TASK-037 remains Proposed / Not Authorized and covers AI Collaboration UX/workflow, Task/WorkPackage coordination, specialists, context and human acceptance.
- DEV-PLAN-010 explicitly treats it as a broader workflow design and not a prerequisite for narrow 0.5 SEM/Runner execution integration unless a concrete dependency is found.
- Therefore it should be consumed as product context, not silently activated or expanded into the immediate HDA-03 wire-contract work.

**Required closure:** keep DEV-TASK-037 separate. Identify only the specific Task/Run/Session/result semantics that the narrow execution contract consumes.

## 4. Design elements that are already reusable and should not be redesigned

1. **Business / infrastructure / process identity separation:** AI-PM Task/Run/Attempt; SEM Execution/Delivery/Binding/Release; Runner Supervisor Process/Containment; Harness native Session; local Worktree/Execution Directory; durable Evidence are separate concepts.
2. **Authority split:** AI-PM owns business state and authorization; SEM owns infrastructure delivery/binding/release; Runner owns local process identity and positive process-exit evidence; Harness performs work through AI-PM-facing MCP; MCP does not become a process supervisor.
3. **Idempotency and fencing:** AI-PM authorization generation; SEM binding epoch; Runner durable journal/process identity; request/delivery/observation IDs remain distinct. No layer's fence substitutes for another.
4. **Workspace resource model:** Repository analysis cache, Repository mirror, Run Worktree, Runner execution directory, process containment and evidence storage are separate resources.
5. **Worktree continuation:** each Run attempt receives a new isolated Worktree; continuation requires explicit handoff/accepted commit or selected artifact; dirty state is not silently inherited.
6. **Cleanup:** process-slot release and Workspace deletion are separate; AI-PM authorizes exact resource/generation; Runner performs final local safety checks; SEM relays only.
7. **One authoritative Git origin:** no SEM-managed dual-remote synchronization/merge.
8. **No automatic Workspace backup:** retain the distinction between no backup guarantee and the mandatory preservation of dirty/unknown state.

## 5. Consolidated status by design layer

| Layer | Design status | Implementation status observed in current repository documentation | Main gap |
|---|---|---|---|
| Business workflow (AI-PM) | Multiple business and collaboration designs; DEV-TASK-037 remains proposed | AI-PM has Task/Run/Delivery business services; this audit did not rerun source/tests | Unify Task/Run/Attempt and MCP delegated caller semantics |
| Infrastructure execution (SEM) | Authority boundary user-confirmed; D-05 and replacement protocol drafts pending review | SEM main has identity/data endpoints and D-1 delivery creation per central protocol; provider docs still distinguish implemented vs proposed | Final versioned wire contract, prompt/reference semantics, Runner transport docs |
| Windows local execution | User-confirmed product baseline; REWRITE-01 design and disposition | README reports C#/.NET 10 + WPF launcher/supervisor, Workspace prep, MCP bootstrap, 232 tests | Ratified SEM data client/bootstrap protocol and delegated credential integration |
| Linux local execution | CLI Agent architecture proposal and process-core design | Rust process core in development; README says not production-ready | End-to-end SEM client, crash reconciliation, Workspace/Git capability and parity |
| MCP agent access | V1.0 design set for independent review | README says no implementation code | Per-execution delegated Harness caller, bootstrap redemption, upstream API and operation authorization |

## 6. Recommended closure order

### Gate 0 — Owner decisions (do not design around unresolved conflicts)

1. Resolve TaskId-only vs opaque `bootstrap_reference`.
2. Resolve one execution slot per Computer vs ADR-SEM-26 multi-Run concurrency.
3. Decide the Harness MCP provider/caller model: human-attended vs unattended delegated Harness; whether the standalone `Idevance/mcp` gateway participates and how it validates AI-PM grants.

### Gate 1 — Provider-owned protocol reconciliation

4. Amend AI-PM→SEM and SEM→Runner contracts together for the bootstrap selector and prompt field.
5. Align transport documents to the ratified HTTP long-poll data channel; separate identity-channel transport from data-channel transport.
6. Align Workspace no-backup language with dirty/unknown-state preservation.
7. Define Windows/Linux shared fixtures and capability matrix; do not claim parity until both providers pass.

### Gate 2 — Unified architecture baseline

8. Create one concise `IDEVANCE-EXECUTION-ARCHITECTURE-BASELINE` that links—not copies—the Owner-approved Workspace/Cleanup designs, SEM authority boundary, current SEM data protocol, Windows/Linux Runner designs, MCP design and the Owner's resolved bootstrap/concurrency decisions.
9. Keep DEV-TASK-037 as a separate broader product-workflow design.
10. Only after the above gates close should provider implementation Tasks be proposed and separately authorized.

## 7. Explicit non-claims

- This audit did not run builds, unit tests, integration tests, CI, deployment or real-host scenarios.
- Windows test counts are quoted from the current Windows Runner documentation, not rerun here.
- Linux production readiness is not claimed.
- SEM protocol Draft status is not upgraded by the existence of implemented endpoints.
- MCP V1 design is not described as implemented.
- Owner-approved Workspace/Cleanup design is not described as a frozen runtime protocol.
- HDA-03 / opaque bootstrap working direction is not described as provider-owner ratified or as superseding the Owner-confirmed TaskId-only cognition baseline.
- No implementation, migration, protocol freeze, PR update/merge, rollout or deployment was performed or authorized by this audit.

## 8. Source references

Central governance:
- `docs/cognition/README.md` (blob `d4e0d635200f3975d4d408e5f474080d99d81268`), `loading-policy.md` (blob `c8b611cc7172a457eefe1bdd601782c8f4a14878`), `kb.md` (blob `5bd683d327a32f3e96b433104fa39814c9b192a9`), `product-cognition.md` (blob `18554685f0016eb2912de1ff1240ff780ac49d75`), `project-cognition.md` (blob `53c3827f0958b65736ba2346d155461693bc99b4`).
- Execution Boundary (blob `5ffedf02044cb7f7702c4aeb3629b729502d416a`); `AGENTS.md` (blob `ca82f688e72ca5b3c087edbf2511a836415afcd7`).
- Workspace Design V1 (blob `c47dc2b370b54a7f7c8c7ea708217b0a507aed5e`); Cleanup Design V1.3.1 (blob `f96b8b4fb41ffeeda0f286bdb6f951b26736de12`); DEV-DECISION-PACKAGE-006 (blob `438c6f0a5753054a3fe97d01255a298225003c4b`); DEV-TASK-037 (blob `33cd7dd0596cafd3b83d0f847de645953c951fe1`).
- DEV-TASK-012 discovery (blob `84d5a1e9d219a2b2599fb2607840159e9bd7ae61`); DEV-PLAN-010 (blob `cf6f715fc436fd2ea451a1f778b73bd5f2e9476c`); Cross-Repository Execution Baseline 2026-12-14 (blob `287e6c475b5399176d7b0e244ebb02978d6c6b62`).

AI-PM:
- SEM architecture README (blob `79cc1837f5eaeb0a3db61acbf0d167cd62754127`); decision-record (blob `48b6bc04b6917c660ef5fbf4ce2d43cc02519796`); runner-supervision-and-handoff (blob `5b7c824df2dec53fc19fe22069732b836ec1e842`).

SEM / central protocol:
- SEM Authority Boundary (blob `fb00e7b4414bc6efc9fc87f11541d62ad31f5193`); D-05 lifecycle draft (blob `ee09013e59dab47c29ac569e339090b71a3dbd9f`); execution identity contract (blob `576c1b07992501d1110d061aa4a4a972c0682ca6`); Platform–SEM message protocol draft (blob `94c1ade78054d93ab85ad314f97cd256f75f31a7`); central IVP-SEM-RUNNER-DATA-001 (blob `2ddcd7a43e5b12e85183a42105d29e09e798c8ad`); SEM Documentation Completion Register (blob `ea12e023dc55ec6803062d9e7aa1ae914ce69b53`).

Windows Runner:
- README (blob `77a1be1e84e5035727b57cc49f94b56ccc23479e`); REWRITE-01 design (blob `ddbc7b6fb701589f16349b8f6eb601c86ff88e3e`); WR-WINDOWS-ARCH-01 (blob `4c7a03c20fc15aaa0e64d7075efe0bfacba5fc06`); REWRITE-01 disposition (blob `b75822e7d15c7ba6f83f7c831542915849b67805`).

Linux Runner:
- README (blob `7ec588beeb0a3a6ae283d651865e7a268b3d7eb1`); `CLI-AGENT-EXECUTION.md` and `LINUX-PROCESS-CORE-V0.1.md` in the current `main` architecture directory.

MCP:
- README (blob `8e2fd30d5ec5e5fa45ff6a66aa6e77c0a2170a3f`); V1 architecture baseline (blob `749995d0292f721d51c1e03055aa389533fb1fa4`); open decisions (blob `c5b3efdb28d10cc21efcce4131a2738cb94cf793`); remote authz threat model (current main design set).
