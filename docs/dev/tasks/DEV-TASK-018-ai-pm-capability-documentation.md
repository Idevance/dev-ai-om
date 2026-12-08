# DEV-TASK-018 — Complete AI-PM Implemented Capability Documentation

- Task ID: `DEV-TASK-018`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: `DISCOVERY + DOCUMENTATION`
- Status: **In Progress**
- Authorization: **Authorized** — read-only source/test/CI capability audit and documentation in `dev-ai-om`; no product source changes, permission changes, merge, deployment or release
- Last Updated: `2026-12-09`
- Execution Links: [AI-PM capability baseline](../../capabilities/ai-pm-capability-baseline.md); cognition context indexes and source evidence are linked from the baseline
- Owner: AI-PM product documentation
- Created: 2026-12-07
- Latest audited source baseline: `ai-pm/master` `c966f7ca421691e0676ccd965f38b81b46a35fa5`

## Objective

Produce a complete, evidence-backed documentation set in `dev-ai-om` for AI-PM capabilities that are actually implemented in the current default branch. The documentation must distinguish implemented behavior from partial implementation, approved design, Draft/PR-only proposals and unknowns.

This task continues the initial baseline in [AI-PM capability inventory](../../capabilities/ai-pm-capability-baseline.md) and uses the mandatory [Cognition Loading Policy](../../cognition/loading-policy.md).

## Progress

### Completed tranche — KB / PC / ProjC / Unified Retrieval

Audit report: [Cognition Domains and Unified Retrieval — Current-State Audit](../../capabilities/audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md).

- Re-verified current `ai-pm/master` HEAD as `c966f7ca421691e0676ccd965f38b81b46a35fa5`.
- Read the current root `AGENTS.md`, `docs/README.md`, four-domain authority matrix, KB document-to-memory flow, PC/ProjC current-state audit and retrieval implementation/design records.
- Traced KB document confirmation route → application service → migration guard/outbox → indexer.
- Traced PC proposal/approval/publication code and lifecycle tests.
- Traced ProjC analysis/formalization code, migrations 0025–0028 and model/formal-chain tests.
- Traced unified retrieval REST → service → channels/traversal → tests.
- Queried Actions for the exact source commit; no workflow runs were returned. No CI pass or test execution is claimed.
- Updated the capability baseline with the observed implementation status and explicit gaps.

Key findings:
- KB document confirmation/publication is implemented with an interactive-human gate and transactional outbox; document-to-Memory extraction remains unwired.
- KB Document and Memory remain project-bound despite the Team-shared target.
- PC and ProjC core formalization paths are implemented but project-scoped.
- ProjC relationship authoring production entry is not wired; `cognition_revision` immutability is asymmetric.
- Unified Retrieval has a real endpoint, validation, PC entity channel, controlled traversal and evidence assembly; KB retrieval remains unavailable in the tested V1 path, and vector/embedding is gated.

### Completed tranche — Requirements / Design / ADR / Planning / Work Items

Audit report: [Requirements, Design, ADR and Planning — Current-State Audit](../../capabilities/audits/REQUIREMENTS-DESIGN-PLANNING-CURRENT-STATE-2026-12-07.md).

- Reconfirmed source baseline `ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`.
- Traced Requirements unified service, REST adapter, project/tenant authorization, human confirmation, content hash and CAS checks, Finding/source traceability and requirement-level Acceptance Criteria.
- Verified a real Requirements frontend workspace and connected API adapter; corrected the stale historical statement that the page was still a Placeholder.
- Traced Design/ADR services, migration 0010, human-only approval/freeze, immutable revision contracts, five-condition Readiness Gate and frozen Implementation Baseline.
- Inspected S03 integration tests SC-01–SC-08 and ADR detail component tests.
- Traced Task Plan service and REST adapter, AI decomposition, plan approval, idempotent materialization into existing Task records and the human-only Task-ready transition.
- Inspected task dependency concurrency tests, Task read-model tests, Work Item registry/activity tests and the backlog UI/API.
- Updated the capability inventory with the second tranche and corrected old status labels.
- Test sources were inspected but not executed; no CI pass or live runtime result is claimed.

Key findings:
- Requirement lifecycle is now unified and protected by human/trusted-context gates, reviewed-content hash and CAS. Historical DEF-01/02/03 findings must not be repeated as current defects without fresh reproduction.
- Requirement acceptance criteria are a separate requirement-level governance model; generic params validation does not mean every criterion has an automatic verifier.
- Design approval, ADR acceptance and Implementation Baseline freeze are distinct actions.
- Task Plan is an aggregate above the existing Task domain, not a parallel Task system. AI decomposition yields drafts; human approval and human ready-transition remain hard gates.
- Work Item is a registry/activity aggregation model, not the authoritative Task/Run/Delivery record.
- Frontend completeness remains uneven: Requirement view-model placeholder fields and lifecycle presentation, Design route/E2E coverage, Task Plan UI and project-level dependency graph need further review.

### Completed tranche — AI Collaboration and Run/Execution

Audit report: [AI Collaboration and Run/Execution — Current-State Audit](../../capabilities/audits/AI-COLLABORATION-RUN-EXECUTION-CURRENT-STATE-2026-12-07.md).

- Traced principal-owned project conversations, the unified chat/interview send endpoint and handoff undo.
- Traced assistant reply worker and provider resolution. Confirmed `AI_PM_CONVERSATION_REPLY` defaults off; no provider/error means skip with warning rather than fake success.
- Traced thread-level context anchors separately from object-level context items, lifecycle/ownership controls and server-side context injection.
- Traced eight-type Response Envelope validation, scenario-driven envelope production and terminal interaction writeback/idempotency.
- Traced Run claim/lease token hashing, generation fencing, Task Revision pinning, Run events and REST read surfaces.
- Traced SEM dispatch submission/idempotency integration, worker port wiring and the current delivery submission validation pipeline.
- Inspected conversation/context/interactions, run-context, run-dispatch, run-events, run-start-gates, Runner lifecycle and delivery E2E test artifacts.
- Updated capability baseline with feature-flag, authority and external execution boundaries.

Key findings:
- Conversation storage is implemented; live assistant reply is feature-flagged and requires a configured provider.
- Context anchor and object context item are distinct layers; content is re-read server-side, not copied into context rows.
- An interaction marked recorded/accepted is not a business mutation; the target domain's own command remains authoritative.
- AI-PM is the Run control plane; process execution is handed to SEM/Runner. The previous local process executor is retired.
- Run submission to SEM, process completion, delivery submission, review and human acceptance are separate lifecycle stages.
- The SEM submit/claim race fix requires exact PR/CI verification; this audit does not declare it closed.
- Tests were inspected but not executed; no new CI or runtime success is claimed.

### Completed tranche — MCP Security and SMARK-MCP Migration

Audit report: [MCP Security and SMARK-MCP Migration — Current-State Audit](../../capabilities/audits/MCP-SECURITY-AND-SMARK-MCP-STATUS-2026-12-07.md).

- Rechecked AI-PM embedded MCP server, pm-api route mounting, 26 registered tools and stateless Streamable HTTP transport.
- Traced human JWT authentication separately from Runner Client Registry cpk_ credential authentication.
- Verified cpk_ credential hash storage, per-request active device/owner/tenant/revocation checks, no cache/fallback and AI-PM-owned permission vocabulary.
- Traced the 12 per-tool permission mappings and the tool-level human membership / project executor authorization path.
- Inspected the live MCP E2E specification and preserved its explicit NOT_IMPLEMENTED cases.
- Inspected SMARK-MCP main at 4343c87 and current Draft PR #10 at b240a234.
- Verified PR #10's exact-head GitHub Actions run 47776146667 completed successfully; scope is limited to the initial workspace fmt/clippy/tests.
- Confirmed PR #10 contains only the initial gateway shell, health/readiness endpoints and CI; no MCP endpoint, auth edge, upstream adapter or business tools.
- Updated capability baseline with separate AI-PM embedded MCP and SMARK-MCP implementation statuses.

Key findings:
- AI-PM /mcp is implemented; SMARK-MCP is a separate gateway product and must not be conflated with it.
- Human JWT and Runner cpk_ are separate auth channels. PM permission-code enforcement is on the Client Registry channel; the human channel uses identity activation and tool-level membership/executor authorization.
- SMARK-MCP architecture is frozen and Phase 2 has an authorized Draft shell branch; the shell is not yet a usable MCP gateway.
- SMARK-MCP's source inventory pins AI-PM at 43c83d07, older than this audit's c966f7c baseline; refresh before Phase 3 migration decisions.
- PR #10 CI success is not Phase 2 acceptance, security-gate completion or release readiness.
- No source repository was modified by this documentation audit.

### Completed tranche — SEM / Artifact / Runner / LMMS integrations

Audit report: [SEM, Artifact, Runner and LMMS Integration — Current-State Audit](../../capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md).

- Rechecked AI-PM, SEM, Artifact Service, Linux Runner, Windows Runner and LMMS default-branch HEADs.
- Verified AI-PM manifest + lockfile resolve SEM SDK/protocol 0.1.0, Artifact SDK 0.1.0 and LMMS crates 1.9.0 from internal Kellnr.
- Traced `SemSdkAdapter` → `SemExecutionPort` → `ai-pm-worker` dispatch/sync/release wiring; confirmed internal HTTP is an explicit deployment mode and missing config disables dispatch.
- Traced SEM main signed Platform API (submit/get/release), Inbox idempotency, ETag and response signing, private database and Runner identity service.
- Inspected SEM Runner Data Channel PR #24 and R2 PR #28, exact-head CI, R1 review #25 and cross-repository review #26; preserved their Draft/review-gated status.
- Traced AI-PM Artifact SDK adapter, pm-api env wiring, JWKS endpoint, file-service object flow and SeeCode generation trigger.
- Identified the explicit Artifact delegation issuance persistence gap: current AI-PM adapter uses pure signing and does not persist delegation ID/JTI/expiry records.
- Inspected Artifact main CI job outcomes and open Draft PR #30/#33; main fmt failed while build/test/clippy and Docker jobs passed; no exact-head Actions runs were returned for #30/#33.
- Audited Linux main process core and Windows main .NET 10/WPF supervisor; distinguished local process supervision from unmerged SEM data-channel/identity client integration.
- Reconciled mutual-key-rotation PRs #34/#17/#9: they were merged into non-main feature/design branches, not the three default branches.
- Verified LMMS v1.9.0 tag and release notes, AI-PM lockfile package source/version and current LMMS main CI. GitHub Releases API still reports v1.8.0 as latest published release.
- Updated the capability baseline with separate consumer SDK, service, Runner and LMMS integration statuses.

Key findings:
- AI-PM ↔ SEM SDK integration is real at the Platform submit/sync/release control-plane level, but Runner Data Channel V1 is still Draft PR-only; a complete default-branch end-to-end execution path is not yet established.
- SEM main contains the signed Platform API and Runner identity service; Runner delivery/poll/receipt/observation work is not merged.
- AI-PM ↔ Artifact SDK/API wiring exists, but the current pure signer lacks a persisted delegation issuance/revocation record path and remains a production hardening gap.
- Artifact main exact-head CI failed the fmt job; clippy/build/test and Docker jobs passed. Open PR #30/#33 have no exact-head CI evidence.
- Linux and Windows main branches have meaningful local process supervisors; their READMEs still gate SEM enrollment/data-channel integration.
- LMMS internal 1.9.0 package resolution is proven by AI-PM Cargo.lock; do not equate internal Kellnr publication with a GitHub Release.
- No local test, runtime deployment, or host execution was performed by this audit. Repository-reported deployment evidence is labeled as such.

### Completed tranche — S01–S05 Frontend / E2E Traceability

Audit report: [S01–S05 Scenario, Frontend and E2E Traceability — Current-State Audit](../../capabilities/audits/S01-S05-FRONTEND-E2E-TRACEABILITY-2026-12-07.md).

- Mapped S01 project creation/onboarding/Command Center routes, real-data adapter and P0-01/P0-02 E2E coverage.
- Confirmed Command Center uses the real `/command-center` read model in release builds; `VITE_USE_MOCK=1` is the explicit preview/test fixture mode.
- Recorded P0-01 limitation: session-injected E2E is covered, but the actual login form case is explicitly blocked/not covered by that spec.
- Mapped S02 Requirements workspace, review/baseline routes, P0-04 authority E2E and S02 live checkpoint E2E; marked old fixture UI E2E as retired/skipped.
- Mapped S03 Design/ADR/analysis/readiness routes and component tests; inspected chain-01/02 E2E sources and historical ACP-09 local 20/20 report, preserving its environment/date and Runner limitation.
- Mapped S04 Task Breakdown, dependency graph, timeline and readiness pages with component tests and backend endpoints.
- Recorded S04 command gaps: Breakdown approval/materialization is not wired; graph is read-only; readiness has no resolve/waive or handoff action; Timeline does write schedule changes.
- Mapped S05 execution/collaboration pages, real API wiring, execution contract and component tests.
- Inspected P0-05 nine-case E2E; confirmed it uses a deterministic fake executor and service-level delivery submit, while MCP delivery-result callback is explicitly NOT_IMPLEMENTED.
- Updated the capability baseline with the S01–S05 UX acceptance boundaries.

Key findings:
- Page existence and component tests do not equal full workflow acceptance.
- S02 fixture UI tests are retired; the live checkpoint spec is conditional on a running local stack.
- S03 ACP-09 historical 20/20 is useful local full-stack evidence but not current-head CI.
- S04 UI remains read-only in key governance actions despite backend capabilities.
- S05 mock-executor E2E does not prove real SEM/Runner delivery or process exit.
- No tests were run during this audit; no AI-PM CI or current live-stack pass is claimed.

## Objective and scope

Produce a complete, evidence-backed documentation set in `dev-ai-om` for AI-PM capabilities that are actually implemented in the current default branch. The documentation must distinguish implemented behavior from partial implementation, approved design, Draft/PR-only proposals and unknowns.

Read-only inspection of the current `ai-pm/master` default branch, its migrations, application/API code, frontend, automated tests, CI and canonical product/architecture documents. Cover at minimum:

- KB, PC (Product Cognition), ProjC (Project Cognition), unified retrieval
- Product and project initialization/discovery
- Requirements, findings, design revisions, ADRs and acceptance criteria
- Tasks, Work Items, planning, dependencies and readiness
- AI conversations, context snapshots, response envelopes, proposals and approval
- Runs, dispatch, leases/fencing, supervision, intervention, result delivery and acceptance
- MCP authentication, tool authorization and security boundaries
- Artifact, SEM, Runner and LMMS integrations
- Frontend scenarios, UX flows and release-readiness evidence

## Non-goals

- No source-code, migration, configuration or test changes in `ai-pm` or linked repositories.
- No PR merge/close/rebase, branch mutation, deployment, release or data mutation.
- No approval of proposed product/architecture decisions.
- No claim of complete runtime or release readiness based only on documentation or schema presence.

## Inputs and required context

- Read root `AGENTS.md`.
- Load KB, PC and ProjC indexes and relevant objects/documents.
- Load related approved Requirements, Designs, ADRs, current Goal/Tasks, risk reports and open PR triage.
- Record exact default-branch commit and each source file/migration/test/CI reference.
- Inspect open PRs separately; branch-only evidence must never be described as current default-branch behavior.

## Method

For each capability:
1. Identify the intended behavior from its canonical product/architecture specification.
2. Trace API/route → application/service → persistence/migration → frontend where applicable.
3. Identify automated tests and what they actually prove.
4. Inspect relevant CI results for the exact current commit.
5. Identify gaps, bypasses, untested branches, known defects and integration dependencies.
6. Assign one status: IMPLEMENTED, PARTIALLY_IMPLEMENTED, DESIGNED, PROPOSED, UNKNOWN or DEPRECATED.
7. Record exact evidence links and observation date.

## Deliverables

- Expanded capability map with stable capability IDs.
- Domain/function documents for implemented areas, linked from a central index.
- Requirement / UX scenario / code / test / CI traceability matrix where evidence exists.
- Explicit known-gap and risk register with source links.
- Updated status in `docs/capabilities/ai-pm-capability-baseline.md`.

## Acceptance criteria

- Every capability area listed in scope is assessed or explicitly marked UNKNOWN with reason.
- Every IMPLEMENTED claim is supported by current-default-branch source and relevant test evidence; CI claims cite exact runs.
- Design-only, PR-only and reported-but-unverified content is clearly separated.
- KB, PC and ProjC terminology and ownership boundaries are consistent throughout.
- Human approval and formal publication gates are accurately represented.
- No implementation repository is modified.
- An independent reviewer can reproduce the principal claims from the cited evidence.

## Dependencies and risks

- Depends on current source availability and GitHub CI visibility.
- The current discovery report explicitly leaves several code, UX and live-environment areas unverified.
- Some integration claims require separate repository default-branch evidence.
- Scope is broad; split follow-up tasks only when independently owned and accepted.

## Authorization

User explicitly authorized execution of the documentation and cognition-foundation initiative on 2026-12-07. This Task authorizes read-only discovery and documentation updates in `dev-ai-om` only. It does not authorize source changes, PR merges, deployment, release or final product acceptance.

## Allowed actions

- Read source/docs/migrations/tests/CI and open PR metadata.
- Create/update documentation in `dev-ai-om` on a dedicated branch and submit a Draft PR.
- Record source links, commit SHAs and test/CI evidence.

## Prohibited actions

- Modify implementation repositories.
- Treat an unmerged PR as current implementation.
- Promote drafts/proposals to approved decisions.
- Make destructive, security-sensitive or release actions.


## Gap decomposition — 2026-12-07

The source-backed audit tranches and S01–S05 traceability report have identified distinct follow-up work. Existing discovery ownership is retained; no duplicate SEM/Runner/Artifact discovery tasks were created.

- [DEV-TASK-002 — SEM integration discovery](DEV-TASK-002-sem-integration-discovery.md): SEM Data Channel R3 review, G1 gates and default-branch status.
- [DEV-TASK-003 — Runner integration discovery](DEV-TASK-003-runner-integration-discovery.md): Linux/Windows host integration and real process lifecycle evidence.
- [DEV-TASK-004 — Artifact integration discovery](DEV-TASK-004-artifact-integration-discovery.md): Artifact API, SDK, grant and delivery chain discovery.
- [DEV-TASK-019 — S04 Task Plan UI governance design](DEV-TASK-019-s04-task-plan-ui-governance-design.md): design-only decomposition of missing UI governance commands.
- [DEV-TASK-020 — Artifact delegation issuance ledger design](DEV-TASK-020-artifact-delegation-issuance-ledger-design.md): design-only durable grant issuance/revocation/audit contract.
- [DEV-TASK-021 — S05 real Runner delivery and human Acceptance validation](DEV-TASK-021-s05-real-runner-delivery-acceptance-validation.md): validation planning for the real SEM/Runner → Delivery → Review → human Acceptance chain.

These follow-up records are not implementation authorization. DEV-TASK-018 remains **In progress** pending independent review of the documentation inventory and reproducibility of its principal evidence claims. No source tests, host execution or live acceptance were performed in this documentation tranche.


### 2026-12-08 — Ecosystem evidence inventory refresh

- Added [Ecosystem Evidence Inventory and Baseline Refresh](../reports/ecosystem-evidence-inventory-2026-12-08.md).
- Rechecked exact default-branch HEADs for AI-PM, SMARK-SEM, Artifact Service, Linux Runner, Windows Runner, SMARK-MCP and LMMS; all seven SHAs match the 2026-12-07 source baseline used by the existing integration audit.
- Refreshed open Draft PR inventory and selected exact-head CI observations. AI-PM PR #48 has failed checks; Artifact Service PR #34 was still running at observation; SEM PR #28/#35 and SMARK-MCP PR #10 have successful selected CI checks but remain Draft.
- Reconciled that DEV-TASK-001–006 and the DEV-TASK-018 audit tranches already cover current-state discovery; no duplicate discovery Task is required.
- Identified the remaining cross-ecosystem gap: reconstruct the pre-`dev-ai-om` historical evolution from commit histories, tags/releases, canonical documents and cross-repository dependency transitions. Current-state snapshots alone are insufficient for AI-PM Ecosystem Baseline V1.0.
- This refresh did not execute source tests, change implementation repositories, modify PRs, or verify deployed runtime behavior.


### 2026-12-08 — Pre-dev-ai-om historical reconstruction (initial tranche)

- Extended the ecosystem inventory with a selected commit-based chronology across all seven implementation repositories.
- Confirmed from AI-PM README and history that the current `ai-pm` repository was formerly `smark-pm`; its repository history was retained. The sampled history reaches the initial platform workspace scaffold on 2026-10-29.
- Confirmed LMMS history predates the current AI-PM integration and includes service/SDK evolution from at least 2026-07.
- Identified the late-November standalone splits for SEM and Artifact Service, and the early-December dedicated Linux Runner, Windows Runner and SMARK-MCP repositories.
- Identified the 2026-12-02 four-repository preview integration as a historical topology that predates the Runner/MCP split; it is not evidence that the later seven-repository topology is E2E complete.
- Preserved exact commit links for initial bootstraps, migration consolidation, PA-07 baseline, Cognivance rebrand, Artifact SDK work, Runner platform pivot and SMARK-MCP architecture freeze.
- Remaining work: inspect the source documents/migrations behind each milestone, validate merge ancestry and dispositions of pre-split execution paths, and distinguish historical local/runtime reports from current reproducible evidence.


### 2026-12-08 — Legacy Runner transition reconciliation

- A current-default-branch search confirms `apps/ai-pm-runner` and its build/package/distribution surfaces remain in `ai-pm/master @ c966f7c`.
- AI-PM `plan.md` still documents `AI_PM_RUN_DISPATCH=off` using the legacy `ai-pm-runner`/MCP path for preview execution, while `AI_PM_RUN_DISPATCH=on` exercises only the Platform↔SEM submit/poll/release path in the documented topology.
- AI-PM PR #26 proposes deleting the in-repo Runner app after migration to standalone Windows/Linux repositories, but remains Draft and its exact-head check run has six failed checks and one skipped check.
- Corrected the ecosystem inventory to distinguish the retired worker-local process executor from the still-present standalone `ai-pm-runner` application and the later Windows/Linux Runner projects. These are separate components and must not be conflated.
- The claimed migration is not accepted by PR existence; the real SEM Data Channel clients/host wiring and exactly-one-executor E2E remain open gates.

- Traced the pre-split AI-PM Runner path to its origin: `apps/ai-pm-runner` was introduced on 2026-11-07 as an MCP self-claiming client/process adapter, hardened on 2026-11-08 and further updated with lease-generation/orphan-recovery fencing on 2026-11-22. Prebuilt Runner distribution/onboarding was added on 2026-12-03. This historical lineage must be mapped to the standalone Windows/Linux Runner successors before the removal proposal can be accepted.

- Inspected the exact-head CI failure logs for AI-PM PR #48. The public-registry job asserts that `digua_*` crates resolve from crates.io while the lockfile points to internal Kellnr; Windows mirror-lock, Linux doctest metadata and test-archive jobs fail due to CI inability to connect/transfer from `192.168.2.12:16444`. No assertion failure was established by these sampled logs. PR #48 remains Draft and checks remain failed; this is root-cause classification, not an acceptance or waiver.

- Sampled AI-PM PR #26 failure logs as well: unit, integration and Linux test-archive jobs could not fetch the private Kellnr `cognivance-artifact-client` dependency; the public-registry job failed its registry-source assertion. This does not establish a code assertion failure, but the full failed-check set remains unresolved and the retirement proposal stays unaccepted.

- Reconciled the intended successor map: Linux Runner's plan explicitly designates the old AI-PM Runner process engine as its reuse foundation while replacing the AI-PM self-claim/MCP/CPK control plane with SEM; Windows Runner is a separate C#/.NET 10 WPF Supervisor; SEM's Runner Data Channel remains Draft; SMARK-MCP remains a separate gateway shell. This is a staged refactor, not a completed one-for-one repository move.
- Flagged protocol-document drift: Windows Runner's SEM integration document still specifies WSS, while SEM main defers persistent WSS to SEM 2.0 and the later HTTP Data Channel V1 is still Draft. Linux separately gates identity and dispatch. No bilateral Runner protocol is yet proven integrated on all default branches.

- Follow-up check for Artifact Service PR #34 head `f87e0eddd1` confirmed fmt, PostgreSQL 16 build/test/clippy and Docker/compose all succeeded. The PR remains Draft; green CI is not merge/release/deployment acceptance.


### 2026-12-08 — Execution-channel and release evidence reconciliation

- Refreshed SEM Runner Data Channel branch evidence: PR #28 current head `1e29520cfd` has 3/3 exact-head checks successful and R3 independent source review PASS (see the later 2026-12-08 status correction below). It remains Draft; protocol-owner/wire-freeze/merge gates remain. Its server-side live-socket evidence does not include a Windows/Linux Data Channel client; both Runner default branches still lack Data Channel consumption and host/daemon wiring.
- Clarified the authority split: SEM main has Runner Identity HTTP and Platform↔SEM signed control API, but identity is not execution delivery. Persistent WSS is deferred; HTTP Data Channel V1 is the active Draft protocol direction.
- Refreshed Artifact Service PR #34: current head `f87e0eddd1` has all 3 exact-head checks successful, but remains Draft and no publication was executed. Environment protection rules, CRATES secret, GHCR permission/visibility and package/tag protections were not changed and remain external unknowns.
- Confirmed Artifact main still uses the internal Kellnr/Harbor distribution path and remains DEV / CONTROLLED INTEGRATION ONLY. Public distribution is proposed in PR #34, not current main behavior.
- Reconfirmed AI-PM Artifact publisher uses a pure RS256 signer without persisted `delegation_id → jti/exp` issuance/revocation ledger; DEV-TASK-020 already owns that design work.
- Reconciled the explicit internal HTTP opt-in in AI-PM full-dev Compose: `ARTIFACT_ALLOW_INTERNAL_HTTP=true` permits the internal pm-api JWKS URL and LMMS File Service traffic. This is a controlled private-network posture, not TLS.
- Confirmed LMMS v1.9.0 tag/release notes and AI-PM Cargo.lock's internal 1.9.0 package resolution. GitHub Releases API still exposes v1.8.0 as latest and has no v1.9.0 Release object; container publication and deployed runtime version remain unverified.
- AI-PM full-dev image pins and deployment plan are configuration evidence only. The plan's target-host deployment and five-chain E2E acceptance remain unchecked; no runtime claim is made.
- Corrected the Artifact PR #34 row in the inventory: all three checks on the current Draft head are green; review and release gates remain open.


### 2026-12-08 — Pre-split architecture and repository-boundary lineage

- Read AI-PM PA-07 final implementation acceptance (2026-11-22): 12 VERIFIED, 5 PARTIAL, 3 NOT_IMPLEMENTED; accepted as APPROVED_WITH_LIMITATIONS, with internal-runner CI pending. This confirms the platform's Task/Run and legacy Runner history predates SEM's standalone repository.
- Read AI-PM ART-00/ART-01/ART-02 (2026-11-24): Artifact Service was proposed after a source audit of existing Visualization, DocProc, SeeCode, File Service and RustFS assets. The architecture deliberately preserved AI-PM-owned VizSpec/business approvals and identified delegation + file upload lifecycle as pre-implementation blockers.
- Read SEM `docs/migration/REPOSITORY-MIGRATION.md`: the initial SEM extraction copied 23 architecture docs and 6 deployment-audit docs from AI-PM; no independent SEM runtime implementation was identified to move as-is. Platform Worker, Run executor, MCP claim/reacquire/command paths and Platform migrations remained AI-PM-owned.
- Added this code-disposition evidence to the ecosystem chronology. Repository creation is not treated as the start of capability history, and repository separation is not treated as proof of runtime migration.


### 2026-12-08 — SEM R3 review status correction

- Read the current main-branch DEV-TASK-023 and the addendum to `docs/reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md`.
- Confirmed the exact PR #28 head `1e29520cfddf7f35e003f65fbcd84de1bacd62c1` passed the fresh independent R3 source review for R3-01 lock-order/deadlock and R3-02 per-Runner retention concurrency.
- Exact-head CI run `47859635196` and contract validation run `47859635294` both succeeded.
- Corrected the ecosystem report: R3 concurrency review is complete; PR #28 remains Draft/unmerged and protocol-owner decisions (§14.2/§14.3), validator coverage (§14.5), reconciliation boundary (§14.4), protocol freeze and merge authorization remain open.
- The documentation-side independent review is not a submitted GitHub PR review event; the GitHub reviews endpoint being empty does not negate the separate exact-head review artifact.
- Runner Data Channel clients and host/daemon wiring remain absent from both Runner default branches. R3 PASS does not establish real Runner-to-Harness E2E.


### 2026-12-08 — Embedded MCP / SMARK-MCP migration lineage

- Re-read SMARK-MCP's pinned AI-PM source inventory and V1 architecture/roadmap. The legacy AI-PM `pm-mcp` exposes 26 tools but is not a portable gateway: handlers hold PgPool, direct SQL and `pm-application` coupling.
- Ten legacy Run/Runner ACP tools lacked REST/service API faces at the inventory's pinned AI-PM SHA `43c83d07`; Phase 3 requires upstream API work, not handler copying.
- SMARK-MCP main remains architecture/design; PR #10 is a Draft health/readiness shell without MCP route, auth edge, upstream adapter or business tools.
- Coexistence remains explicit: AI-PM `/mcp` continues to serve desktop Agents and Runner until a later migration review. Refreshed the ecosystem chronology to preserve this extraction boundary.


### 2026-12-08 — MCP task reconciliation and final repository-ref check

- Reconciled DEV-TASK-006's Evidence report pointer to the existing MCP security/migration audit; the Task remains Active because upstream API, source inventory refresh and real result-delivery gates remain.
- Rechecked all seven implementation repositories' default branch refs at 09:15 +08. All seven SHAs still match the 2026-12-07 source-audit anchors; no default-branch movement was observed.


### 2026-12-08 — Capability baseline cross-repository refresh

- Updated `docs/capabilities/ai-pm-capability-baseline.md` with the current SEM R3 PASS / remaining protocol gates, Artifact PR #34 release posture, Artifact pure-signer gap, LMMS v1.9.0 publication qualification and SMARK-MCP coexistence boundary.
- Kept overall capability baseline in progress; no integration or production readiness status was promoted based on Draft PRs, image pins or source tags.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **In Progress** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
