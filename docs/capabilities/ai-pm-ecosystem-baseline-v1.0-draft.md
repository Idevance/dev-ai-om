# AI-PM Ecosystem Baseline V1.0

- **Status:** Draft — pending independent review and Owner approval
- **Observation date:** 2026-12-08
- **Scope:** AI-PM, SMARK-SEM, Artifact Service, Linux Runner, Windows Runner, SMARK-MCP and LMMS
- **Purpose:** Establish a cross-repository product, architecture, implementation and integration baseline for DEV-GOAL-001.
- **Authority:** This is an evidence-backed snapshot, not a replacement for canonical product/architecture decisions in `ai-pm`, repository source, or approved cognition objects.

> This baseline is intentionally conservative. A capability is not considered integrated because a repository exists, a design is frozen, a Draft PR is green, or a container tag appears in configuration. Every status applies only to the stated scope and exact source baseline.

## 1. Executive summary

The AI-PM ecosystem is a set of cooperating control-plane, execution, artifact, identity/file and external-agent integration components. It did not originate as seven independent repositories.

The current architecture direction is:

- **AI-PM** owns product/project/task/run business authority, planning, requirements, approvals, delivery governance and human acceptance.
- **SMARK-SEM** owns infrastructure-level execution coordination, Runner identity/session, delivery transport, process observations and resource lifecycle. It must not become a second AI-PM business authority.
- **Linux Runner / Windows Runner** own host-specific process supervision and execution containment.
- **Artifact Service** owns generic artifact metadata, immutable versions, generation jobs and generator execution; **LMMS File Service** owns file bytes and object-storage lifecycle.
- **LMMS** supplies shared identity/JWT/JWKS, file-service and related platform SDK/service capabilities.
- **SMARK-MCP** is the intended remote MCP gateway for desktop/external Agents. AI-PM's embedded `/mcp` remains the current live MCP path during coexistence.
- **KB, PC and ProjC** remain distinct AI-PM cognition domains. Runner-originated evidence ingestion into ProjC/PC is not yet implemented.

**Overall conclusion:** the core AI-PM product and several infrastructure services are implemented, and the control-plane integration has meaningful source-level coverage. The complete seven-repository execution-and-acceptance chain is **not yet proven end to end**. The most important gap is the transition from SEM's server-side Data Channel implementation to real Linux/Windows Runner clients and host wiring, followed by AI-PM Run reconciliation and human-governed Delivery/Review/Acceptance.

## 2. Evidence baseline

### 2.1 Exact default-branch commits

All seven refs were rechecked on 2026-12-08 at 09:15 +08. They matched the source-audit anchors used for this baseline.

| Repository | Default branch | Exact HEAD | Current authority |
|---|---|---|---|
| [ai-pm](https://github.com/luqizheng/ai-pm) | `master` | [`c966f7c`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5) | Product/platform source, DB, API, tests and CI |
| [smark-sem](https://github.com/luqizheng/smark-sem) | `main` | [`4c4bce7`](https://github.com/luqizheng/smark-sem/commit/4c4bce7038d1d67b49fdea13e74bf94ce85810a9) | Execution coordination and Runner protocol source |
| [smark-artifact-service](https://github.com/luqizheng/smark-artifact-service) | `main` | [`972fd72`](https://github.com/luqizheng/smark-artifact-service/commit/972fd726c57ce314221af6f554cd957a37169ef0) | Artifact API, worker, metadata/version and generation source |
| [smark-linux-runner](https://github.com/luqizheng/smark-linux-runner) | `main` | [`0e13568`](https://github.com/luqizheng/smark-linux-runner/commit/0e135683adf4744a845b8d80a33857c07287e264) | Linux host process/supervision source |
| [smark-window-runner](https://github.com/luqizheng/smark-window-runner) | `main` | [`1203a07`](https://github.com/luqizheng/smark-window-runner/commit/1203a07472177485f56e3d086225e2fc8f06b460) | Windows host process/supervision source |
| [smark-mcp](https://github.com/luqizheng/smark-mcp) | `main` | [`4343c87`](https://github.com/luqizheng/smark-mcp/commit/4343c87d5008f749d8bb6e38d16f67862f226a40) | Remote MCP gateway design and current main implementation |
| [lmms](https://github.com/luqizheng/lmms) | `main` | [`5bfb5ad`](https://github.com/luqizheng/lmms/commit/5bfb5ada154feba07b3cd55aba4e191e56e7e508) | Shared identity, file service and SDK source |

These are moving-branch observations pinned to the listed commits. Any implementation decision must refresh the relevant repository HEAD and inspect the exact source again.

### 2.2 Status vocabulary

Use these status values consistently:

- `IMPLEMENTED` — the stated behavior exists on the current default branch with relevant source/test evidence.
- `PARTIALLY_IMPLEMENTED` — a meaningful subset exists; missing paths and limitations are explicit.
- `DESIGNED` — a coherent design/contract exists, but current default-branch implementation is not established.
- `PROPOSED` — an unmerged implementation or decision proposal exists.
- `UNKNOWN` — evidence is insufficient, unavailable or not verified.

A Draft PR is not default-branch implementation. CI success validates only the exact checked commit and jobs. A successful process exit is not product correctness; Artifact READY is not Task delivery; delivery is not review; review is not human acceptance.

## 3. Product and authority boundaries

| Component/domain | Owns | Must not own |
|---|---|---|
| AI-PM | Goals, projects, requirements, design/ADR, Task Plan, Tasks, business Run state, business approvals, Delivery/Review/Acceptance, product/cognition authority | Host process supervision or a second Runner execution authority |
| SEM | Runner identity/session, infrastructure admission, opaque execution delivery, process/resource observations, release handoff and recovery records | Project/Task business state, AI-PM approvals, HIR/Barrier or business completion |
| Linux Runner | Linux process supervision, cgroup/resource isolation, local execution and process facts | Project/task business authority or formal cognition publication |
| Windows Runner | Windows Desktop Agent/Supervisor, Job Object containment, local execution and process facts | Project/task business authority or formal cognition publication |
| Artifact Service | Artifact metadata, immutable versions, generation jobs, generator adapters and technical readiness | Business approval, Task acceptance or file-service/object-storage authority |
| LMMS | Token/JWT/JWKS, File Service and shared platform SDK/service capabilities | AI-PM business Task/Run authority |
| SMARK-MCP | Remote MCP protocol, connection context, client-facing tool/resource/prompt surface | AI-PM business logic, database access, task scheduling or Agent execution |
| KB | Reusable knowledge assets, documents, revisions, memories, references and retrieval evidence | Product or repository facts as competing authority |
| PC | Product semantics, capabilities, features, actors, scenarios, processes, rules and decisions | Repository implementation facts |
| ProjC | Project/repository identity, technology stack, repository modules and technical evidence/relationships | Product feature semantics or product-wide authority |

### 3.1 AI-PM cognition boundary

- **KB** owns reusable knowledge and evidence. Document revision content is authoritative; search indexes are derived. Human confirmation/publication remains required.
- **PC** means Product Cognition. Its formal lifecycle is revision/proposal/human approval/published version. The inspected implementation is project-scoped; product-wide shared authority remains a separate decision.
- **ProjC** means Project Cognition. The inspected object model has three seeded types: `repository`, `tech_stack`, `repository_module`. A ProjC repository module is not a PC feature module.
- Requirements, Design, ADR, Tasks, Runs, Deliveries and execution records retain their own domain ownership.
- Runner-originated technical evidence must enter a governed candidate/source/proposal path; it must not write directly to published ProjC or PC.
- Current PC evidence supports `test_result` attachments to object revisions, but no complete Run/Delivery/attempt/verifier/environment traceability contract is proven.

## 4. Historical evolution

This is a selected evidence-backed chronology, not a complete commit-by-commit history.

| Date | Component | Milestone and significance |
|---|---|---|
| 2026-07 onward | LMMS | Existing service/SDK history predates the current AI-PM and integration repositories. |
| 2026-10-29 | AI-PM / original smark-pm | Initial platform workspace/schema scaffold; current `ai-pm` repository retains the earlier smark-pm Git lineage. |
| 2026-11-07 | Legacy AI-PM Runner | `apps/ai-pm-runner` introduced as an MCP self-claiming client/process adapter with spawn/reap/terminate, heartbeat/lease and result submission. |
| 2026-11-20–22 | AI-PM PA-07 | Execution orchestration architecture and implementation acceptance. PA-07 acceptance was `APPROVED_WITH_LIMITATIONS`: 12 verified, 5 partial, 3 not implemented; internal-runner CI remained pending. |
| 2026-11-24 | Artifact Service | ART-00 audited existing Viz/DocProc/SeeCode/File Service/RustFS capabilities; ART-01 defined the independent Artifact contract; ART-02 identified delegation and file lifecycle preconditions. No independent general Artifact Web Service existed at that audit point. |
| 2026-11-25 onward | SEM | Platform/SEM authority boundary established: AI-PM retains business state; SEM owns infrastructure execution coordination. |
| 2026-11-29 | AI-PM / SEM | AI-PM user-facing Cognivance rebrand retained repository history. SEM repository extraction initially migrated 23 architecture docs and 6 deployment-audit docs; no independent SEM runtime implementation was moved wholesale from AI-PM. |
| 2026-12-02 | AI-PM integration | Four-repository preview integration wired AI-PM with SEM/Artifact and LMMS 1.9.0 dependency work. This predates the later Runner/MCP repository split. |
| 2026-12-03 | Linux / Windows Runner | OS-specific Runner repositories created. Windows later pivoted from Rust to C#/.NET 10 WPF. |
| 2026-12-04–05 | SMARK-MCP | Dedicated gateway repository created; V1 architecture/security design set consolidated and frozen. |
| 2026-12-08 | Cross-repository review | SEM Data Channel R3 concurrency findings independently passed at exact PR #28 head; protocol-owner/wire-freeze gates remain. Artifact public-release path has green Draft-head CI but no publication. |

Historical evidence and exact commit links: [Ecosystem Evidence Inventory](../dev/reports/ecosystem-evidence-inventory-2026-12-08.md).

## 5. Current capability baseline

The following status is limited to the stated capability slice on the exact default-branch baselines in §2.

| Capability | Status | Evidence-backed scope | Remaining gap |
|---|---|---|---|
| AI-PM project/requirements/design/task management | `PARTIALLY_IMPLEMENTED` | Core domain services, migrations, API and connected UI for major S01–S05 paths; Requirements, Design/ADR, Task Plan, Work Item and human approval gates exist. | Some UX handoffs and end-to-end flows remain incomplete; overall product workflow is not fully accepted. |
| AI-PM AI collaboration/context | `PARTIALLY_IMPLEMENTED` | Conversation/context anchors/items, server-side context injection, response envelopes and interaction writeback exist. | Reply generation is feature-flagged off by default; full Context/Sources/Results/Actions/History UX and permission coverage remain open. |
| AI-PM Run/Execution/Delivery | `PARTIALLY_IMPLEMENTED` | Platform Run control plane, claim/lease/generation fencing, events, SEM SDK adapter, submit/sync/release integration exist. | Real SEM→Runner→Harness execution, process-exit reconciliation, delivery/review/human acceptance E2E not proven. |
| AI-PM embedded MCP | `IMPLEMENTED` (tool surface) | Stateless Streamable HTTP `/mcp`, 26 tools, human JWT and cpk_ identity channels, permission gate and project membership/executor checks. | Some MCP result-delivery and external-commit-adoption paths are not certified by current E2E. |
| AI-PM ↔ SEM Platform API | `PARTIALLY_IMPLEMENTED` | AI-PM consumes SEM SDK; signed submit/get/release and Inbox idempotency exist on SEM main. | Does not establish Runner Data Channel consumption or real execution E2E. |
| SEM Runner Identity HTTP | `PARTIALLY_IMPLEMENTED` | SEM main contains the enrollment/authentication challenge flow, online key rotation and enrollment-code revocation service with source/tests. | Runner-generation revoke and B-same re-enrollment are not on main; Linux/Windows identity-client integration and full client lifecycle remain incomplete. |
| SEM Runner revoke / B-same re-enrollment | `PROPOSED` | Draft SEM PR #35 implements generation-scoped Runner revoke, invalidates outstanding enrollment codes and defines B-same re-enrollment; exact-head CI is green. | PR #35 remains Draft/unmerged; independent security review, Owner/production gates and Linux/Windows client conformance remain open. Identity revoke does not isolate processes or release execution slots. |
| SEM Runner Data Channel V1 server | `PROPOSED` | Protocol design and a substantial server implementation exist on Draft PR #24/#28; PR #28 R3-01/R3-02 review passed at exact head `1e29520cfd`, with exact-head CI/contract validation green. | Not merged to SEM main or wire-frozen; §14.2/§14.3 Owner decisions, §14.5 validator coverage and §14.4 reconciliation boundary remain. |
| Linux Runner local supervisor | `PARTIALLY_IMPLEMENTED` | Process core/profile/cgroup and local launcher foundations exist on main. | SEM Data Channel client, daemon/host wiring, real enrollment/dispatch/receipt path not on main. |
| Windows Runner local supervisor | `PARTIALLY_IMPLEMENTED` | .NET 10/WPF Supervisor, Job Object containment, journal and operator UI foundations exist on main. | SEM Data Channel client and host wiring not on main; Windows WSS notes are stale relative to HTTP V1 draft direction. |
| Artifact Service core | `PARTIALLY_IMPLEMENTED` | API/worker, SeeCode adapter, immutable artifact versions and File Service integration exist on main. | Controlled DEV integration only; full business delivery/acceptance and runtime deployment not proven. |
| Artifact public release | `PROPOSED` | PR #34 adds manual crates.io/GHCR/GitHub Release workflow; all 3 checks on exact Draft head `f87e0eddd1` succeeded. | PR remains Draft; required Environment reviewers/allowed refs, CRATES secret, GHCR package access/protection and actual publication are unverified/not done. |
| AI-PM Artifact delegation | `PARTIALLY_IMPLEMENTED` | Delegating publisher/API adapter and JWKS exposure exist; SDK resolves from internal Kellnr. | Current signer is pure RS256; durable delegation issuance/revocation ledger is not implemented (DEV-TASK-020 design only). |
| LMMS SDK integration | `IMPLEMENTED` (dependency/consumer level) | AI-PM Cargo.lock resolves `digua_file_sdk`, `digua_common_jwt`, `digua_common_consul` 1.9.0 from internal Kellnr. | LMMS v1.9.0 GitHub Release object absent; image publication and deployed runtime version not verified. |
| SMARK-MCP architecture | `DESIGNED` | V1 architecture, capability catalog, upstream contracts, threat model and roadmap exist. | Design does not constitute an operational gateway or migration authorization. |
| SMARK-MCP gateway shell | `PROPOSED` | Draft PR #10 contains a workspace/health/readiness shell and CI. | No MCP route, auth edge, upstream adapter or business tools on main. |
| KB | `PARTIALLY_IMPLEMENTED` | Human-gated Document revision confirmation/publication, Memory review structures and indexing paths exist. | Document-to-Memory extraction is not wired; Document/Memory remain project-bound; KB retrieval unavailable in the tested V1 path. |
| PC | `IMPLEMENTED` (core project-scoped lifecycle) | Structured objects, revisions, proposals, human approvals, published versions, typed relationships and evidence exist. | Product-wide shared authority is not implemented/decided; not all cross-domain edges are seeded. |
| ProjC | `IMPLEMENTED` (core project-scoped lifecycle) | Repository/tech-stack/module objects, evidence and human-governed proposal/publication exist. | Relationship authoring path not fully wired; revision immutability guard asymmetry remains in the audited source baseline. |
| Unified Retrieval | `PARTIALLY_IMPLEMENTED` | REST query endpoint, planner/validator, PC channel, controlled traversal, fusion and evidence assembly exist. | KB retrieval unavailable in tested V1; vector/embedding remains gated. |

Detailed source/test/migration evidence is in the [AI-PM capability baseline](ai-pm-capability-baseline.md) and the domain audits linked in §9.

## 6. Cross-repository execution and delivery chains

### 6.1 Intended execution chain

```text
Human Goal / authorization
        |
        v
AI-PM Project / Requirement / Plan / Task
        |
        v
AI-PM Run control plane
        |
        | signed Platform API: submit / get / release
        v
SMARK-SEM Platform API / Inbox
        |
        | Runner Data Channel V1 (Draft; not wire-frozen)
        v
Linux Runner / Windows Runner clients (not on default branches)
        |
        v
Host Supervisor -> external Agent / Harness process
        |
        | receipt / process observation / release handoff
        v
SMARK-SEM -> AI-PM Run reconciliation
        |
        v
Artifact / Delivery -> Review -> Human Acceptance
```

**Current evidence:** the AI-PM↔SEM control-plane SDK path and SEM identity service exist. The SEM Data Channel server implementation is on a Draft branch and has passed R3 concurrency review, but Linux/Windows Data Channel clients and host/daemon wiring are not on their default branches. Existing S05 E2E uses a fake executor. Therefore the complete real execution chain is not established.

### 6.2 Legacy Runner transition

AI-PM's `apps/ai-pm-runner` remains on AI-PM main with build/package/distribution surfaces. AI-PM plan documents it as the preview fallback when `AI_PM_RUN_DISPATCH=off`. PR #26 proposes retirement but remains Draft with failed checks. Linux Runner's plan identifies the old AI-PM process engine as a reuse foundation; Windows Runner is a separate .NET Supervisor. The transition is staged refactoring, not a completed one-for-one move.

Do not remove or declare the legacy path retired until successor behavior, control-plane authority, process lifecycle, recovery and exact-one-executor E2E are accepted.

### 6.3 Artifact and file chain

```text
AI-PM business authorization
        |
        | short-lived delegated grant (current signer lacks durable issuance ledger)
        v
Artifact Service API / immutable Version / Generation Job
        |
        v
LMMS File Service -> RustFS object bytes
        |
        v
AI-PM Delivery / Review / Human Acceptance
```

Artifact Service owns metadata/version/generation. LMMS File Service owns file bytes. Current AI-PM Compose explicitly enables `ARTIFACT_ALLOW_INTERNAL_HTTP=true` for internal JWKS/File Service URLs; this is a controlled private-network plaintext posture, not TLS. Compose image pins do not prove registry presence or runtime deployment. AI-PM target-host deployment and five-chain E2E acceptance remain unchecked.

### 6.4 MCP coexistence and migration

AI-PM embedded `/mcp` remains the current live path. Its 26-tool implementation is coupled to AI-PM PgPool and application services; moving the crate directly would move business authority. SMARK-MCP is a remote gateway design with a Draft health/readiness shell. Phase 3 requires upstream AI-PM REST/API faces; coexistence continues until a reviewed migration, with no flag-day switch.

### 6.5 Cognition evidence chain

Runner host telemetry and process observations are operational SEM/Run data by default, not ProjC facts or PC validation. A future evidence intake must authenticate source/Runner identity, bind the evidence to project/repository/commit/Run/attempt, preserve provenance and freshness, deduplicate retries, redact secrets and create governed ProjC candidates. PC validation claims must pin the exact Feature/Scenario and requirement/revision; process exit 0 alone is not product correctness.

DEV-TASK-022 is a conditional design only. No Runner-originated ProjC ingestion or complete Run-to-PC validation traceability is established.

## 7. Critical gaps and gates

| Gate | Required evidence | Current state |
|---|---|---|
| SEM protocol closure | Owner decisions for §14.2/§14.3, validator coverage §14.5, explicit §14.4 boundary, wire-freeze | Open |
| SEM PR #28 | R3 review and exact-head checks | R3-01/R3-02 PASS; PR remains Draft/unmerged |
| Linux Runner client | SEM Data Channel client, daemon/host wiring, shared fixtures and real PostgreSQL/SEM integration | Not on main |
| Windows Runner client | SEM Data Channel client, Desktop Agent host wiring, Job Object lifecycle integration | Not on main |
| Real execution E2E | enrollment → session → poll → claim → start → exit/uncertain → receipt → release → AI-PM Run reconciliation | Not proven |
| Exactly-one executor | Legacy AI-PM Runner vs SEM/standalone Runner transition, fencing and recovery | Open |
| Artifact delegation | Durable issuance/JTI/expiry/revocation ledger, delegated scope and key-rotation verification | Design only (DEV-TASK-020) |
| Artifact release | Independent review/merge, protected `release-public` Environment, CRATES secret, GHCR permissions/protection | Draft / external settings unknown |
| Artifact business acceptance | Artifact → Version → Generation → Delivery → Review → Human Acceptance real E2E | Not proven |
| LMMS runtime | Verify internal registry packages, image tags, service health and deployed version on target environment | Unknown |
| SMARK-MCP Phase 2/3 | Auth edge/negative tests, real MCP clients, upstream REST faces, current 26-tool inventory refresh | Shell Draft / upstream gaps |
| Cognition ingestion | Runner evidence envelope, ProjC source idempotency, quarantine/proposal lifecycle, PC traceability | Design only |
| Production security | TLS/transport decision, secrets/issuer/audience, deployment hardening, backups and recovery evidence | Not certified |

## 8. Candidate milestone order (proposal only)

This is a dependency-oriented sequence for later DEV-GOAL-001 planning. It is not an approved implementation plan or authorization.

1. **M0 — Baseline and governance closure:** independently review this baseline and the evidence inventory; resolve stale task/report pointers; confirm Owner decisions and source-of-truth links.
2. **M1 — SEM protocol closure:** close remaining protocol-owner decisions, validator coverage and wire-freeze; review/merge PR #28 only through its own approval gate.
3. **M2 — Runner bilateral integration:** implement Linux and Windows Data Channel clients/host wiring against the same frozen protocol and fixtures; prove platform parity and real SEM/Runner interoperability.
4. **M3 — AI-PM real execution closure:** integrate SEM receipts/process observations with AI-PM Run state; validate exactly-one executor, retry/late-event/revocation/recovery, and real external Agent/Harness execution.
5. **M4 — Artifact delivery and acceptance:** persist delegation issuance/revocation records; verify Artifact/File Service tenant and scope boundaries; prove Artifact→Delivery→Review→Human Acceptance.
6. **M5 — MCP gateway migration:** close AI-PM upstream API gaps, implement/accept SMARK-MCP Phase 2 security and protocol surface, then migrate capability families incrementally while preserving AI-PM `/mcp` coexistence.
7. **M6 — Cognition evidence integration:** only after SEM/Runner evidence contracts exist, design/implement quarantined Runner-origin ProjC intake and any PC validation traceability extension under human governance.
8. **M7 — Production readiness:** prove deployment/runtime versions, transport security, secrets and issuer rotation, observability, backup/recovery, release protections and operational acceptance.

Parallelism is possible for Artifact release governance, MCP upstream API inventory and cognition design clarification, but these must not bypass their dependencies or imply implementation authorization.

## 9. Evidence index

- [Ecosystem Evidence Inventory and Baseline Refresh (2026-12-08)](../dev/reports/ecosystem-evidence-inventory-2026-12-08.md) — source heads, historical chronology, CI/PR evidence and cross-repository gaps.
- [AI-PM Capability Baseline](ai-pm-capability-baseline.md) — detailed product capability map.
- [Cognition and Retrieval Current-State Audit](audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md).
- [Requirements, Design, ADR and Planning Current-State Audit](audits/REQUIREMENTS-DESIGN-PLANNING-CURRENT-STATE-2026-12-07.md).
- [SEM, Artifact, Runner and LMMS Integration Current-State Audit](audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md).
- [MCP Security and SMARK-MCP Migration Audit](audits/MCP-SECURITY-AND-SMARK-MCP-STATUS-2026-12-07.md).
- [DEV-TASK-002 — SEM integration discovery](../dev/tasks/DEV-TASK-002-sem-integration-discovery.md).
- [DEV-TASK-003 — Runner integration discovery](../dev/tasks/DEV-TASK-003-runner-integration-discovery.md).
- [DEV-TASK-004 — Artifact integration discovery](../dev/tasks/DEV-TASK-004-artifact-integration-discovery.md).
- [DEV-TASK-005 — LMMS integration discovery](../dev/tasks/DEV-TASK-005-lmms-integration-discovery.md).
- [DEV-TASK-006 — MCP integration discovery](../dev/tasks/DEV-TASK-006-mcp-integration-discovery.md).
- [DEV-TASK-020 — Artifact delegation issuance ledger design](../dev/tasks/DEV-TASK-020-artifact-delegation-issuance-ledger-design.md).
- [DEV-TASK-021 — S05 real Runner delivery and human acceptance validation](../dev/tasks/DEV-TASK-021-s05-real-runner-delivery-acceptance-validation.md).
- [DEV-TASK-022 — Runner evidence to AI-PM cognition integration design](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md).
- [DEV-TASK-023 — SEM Data Channel R3 concurrency remediation](../dev/tasks/DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md).

## 10. Limitations and approval boundary

- This baseline is based on repository source/docs/PR/check metadata; no fresh local clone, workspace test execution, production database inspection, host execution or live deployment was performed in this baseline authoring tranche.
- Exact default-branch SHAs are listed in §2; branch-only PR code is explicitly labeled and not counted as default-branch implementation.
- GitHub Release objects, internal registry packages, GHCR images, deployment configuration and deployed runtime versions are separate evidence types.
- CI evidence applies only to exact commits and named jobs; no checks returned for AI-PM, Windows Runner or SMARK-MCP current default-branch SHAs.
- Internal HTTP opt-ins and existing design decisions do not constitute production transport security or security certification.
- Historical chronology is selected, not a complete reconstruction of every commit, deployment and operational change.
- Statuses may change as default branches move; refresh evidence before implementation or acceptance decisions.

**No implementation, permission change, PR merge, protocol freeze, deployment, package/image publication, release or final human acceptance is authorized by this draft.**
