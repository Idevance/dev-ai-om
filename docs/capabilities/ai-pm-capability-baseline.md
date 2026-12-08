# AI-PM Capability Baseline — Evidence-Backed Inventory

- Status: **Initial domain tranche audited; full capability inventory remains in progress**
- Observed implementation baseline: [`ai-pm/master` at `c966f7ca421691e0676ccd965f38b81b46a35fa5`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)
- Discovery report: [DEV-GOAL-001 current-state discovery, 2026-12-06](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/dev/reports/DEV-GOAL-001-current-state-discovery-2026-12-06.md)
- Detailed domain audit: [Cognition and Retrieval Current-State Audit, 2026-12-07](audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md)

## Evidence rule

This inventory describes only the stated capability slice. An implemented core domain does not imply complete UX coverage, product-wide scope, production readiness or release acceptance. Each implementation claim must be supported by source and relevant tests; CI is reported only when an exact run exists.

## Capability areas

| Area | Current status | Evidence-backed scope / limitation | Next evidence required |
|---|---|---|---|
| KB — Knowledge Base | `PARTIALLY_IMPLEMENTED` | Document revision human confirmation/publication, transactional event and indexing path implemented; Memory proposal/review APIs exist. Document-to-Memory extraction is not wired. Document and Memory remain project-bound despite Team-shared target. | Complete Memory lifecycle/API/frontend/MCP trace; validate Team-scope target gap and all index/retrieval paths |
| PC — Product Cognition | `IMPLEMENTED` | Structured product objects, revisions, proposals, approvals, version publication and tests exist. Product profile/vision singleton identities are created per project, not shared product-wide. | Map all product object types and approved product requirements to UI/API; resolve product-wide scope decision |
| ProjC — Project Cognition | `IMPLEMENTED` | Repository/tech_stack/repository_module analysis, evidence, proposal, human approval and formal publication chain exist. Relationship authoring production entry is not wired; cognition_revision immutability guard is asymmetric. | Verify/fix recorded integrity gaps in a separately authorized implementation task; map discovery UX |
| Unified Retrieval | `PARTIALLY_IMPLEMENTED` | Single query endpoint, deterministic/LLM planning, validation, PC entity channel, controlled traversal, fusion and evidence assembly exist. KB retrieval is unavailable in the tested V1 path; vector/embedding remains gated. | Complete channel-by-channel API/service/migration/test trace and assess gated BM25/vector/Reranker work |
| Requirements | `IMPLEMENTED` | Unified lifecycle service, human confirmation, hash + CAS concurrency, project authorization, Finding/source traceability and requirement-level acceptance criteria. Real Requirements workspace is connected. | Close frontend gaps: some view-model fields remain placeholders and withdrawn/archived are not first-class UI states; verify Git/Markdown projection/reconciliation end to end |
| Design / ADR / Baseline | `IMPLEMENTED` | Migration 0010, unified design service, ADR service, review findings, human approvals, immutable revisions, five-condition gate and frozen implementation baseline; SC-01–SC-08 integration tests. | Complete route-by-route Design UI/E2E coverage audit; distinguish approved design from frozen baseline and task handoff |
| Tasks / Task Plan / Work Items | `PARTIALLY_IMPLEMENTED` | Task Plan revision/approval, AI decomposition, idempotent materialization into existing Tasks, dependency DAG, human-only ready transition, task read models and Work Item registry/activity are implemented. | Trace Task Plan UI, project-level dependency graph and A–F readiness UI; validate all planning-to-execution handoff paths |
| AI Collaboration | `PARTIALLY_IMPLEMENTED` | Principal-owned conversations, chat/interview routing, context anchors/items, server-side context injection, eight-type envelope protocol and interaction writeback are implemented. | Conversation reply producer is feature-flagged off by default; LLM free text is not generically converted into cards; complete Sources/Results/Actions/History workspace and permissions audit remains |
| Run / Execution / Delivery | `PARTIALLY_IMPLEMENTED` | Claim/lease/generation fencing, Run events, SEM submission port, delivery validation and manifest persistence exist. The old worker-local executor is retired, but standalone `apps/ai-pm-runner` remains on main as a preview MCP client when `AI_PM_RUN_DISPATCH=off`; PR #26 proposes retirement but remains Draft with failed checks. | Reconcile legacy Runner vs standalone Linux/Windows successors; prove exactly-one executor, SEM process-exit/recovery and real delivery/review/human acceptance E2E |
| Artifact integration | `PARTIALLY_IMPLEMENTED` | AI-PM resolves `cognivance-artifact-client` 0.1.0 from Kellnr; `pm-api` wires `DelegatingArtifactPublisher` from env, exports AI-PM JWKS and uses LMMS File Service for source/output object bytes. Artifact Service main has API/worker/SeeCode/immutable versions. | Persisted delegation issuance/revocation ledger remains open (DEV-TASK-020); verify delegated scope/JWKS rotation and full Artifact→Version→Generation→Delivery→Review→human Acceptance; resolve Artifact main fmt failure; review PR #34 public-release path and external Environment/CRATES/GHCR gates; runtime remains unverified |
| SEM integration | `PARTIALLY_IMPLEMENTED` | AI-PM resolves `cognivance-sem-sdk`/protocol 0.1.0 from Kellnr; `SemSdkAdapter` is wired into `ai-pm-worker` dispatch/sync/release. SEM main has signed submit/get/release API and Runner Identity HTTP service. SEM PR #28 Data Channel R2/R3 server-side implementation remains Draft and is not on main. | R3-01/R3-02 independent review passed at PR #28 head `1e29520cfd`; protocol-owner decisions (§14.2/§14.3), validator coverage (§14.5), reconciliation boundary (§14.4), wire-freeze and merge remain open; Runner clients/host wiring and real delivery/process/exit/release E2E are still absent; verify HIR/intervention contract |
| Runner integration | `PARTIALLY_IMPLEMENTED` | Linux main has gated process/cgroup supervision; Windows main has .NET 10/WPF Supervisor, Job Object containment, journal and resource telemetry. | SEM Runner Data Channel and Runner-side identity clients are not on default branches; real Linux cgroup-v2 and Windows interactive-session/installed-agent acceptance remain |
| LMMS integration | `IMPLEMENTED` | AI-PM Cargo manifest and lock resolve `digua_common_jwt`, `digua_common_consul`, `digua_file_sdk` 1.9.0 from internal Kellnr; LMMS JWT identity and File Service SDK are used. LMMS `v1.9.0` source tag/release notes exist; GitHub Releases API still exposes v1.8.0 as latest and has no v1.9.0 Release object. | Keep internal registry, Git tag, GitHub Release, image publication and deployed service version distinct; validate live file upload/download, JWT/JWKS rotation and target-environment compatibility |
| MCP integration | `PARTIALLY_IMPLEMENTED` | AI-PM `/mcp` has stateless Streamable HTTP, 26 tools, human JWT + Client Registry `cpk_` identity channels, per-tool permission gate and project membership/executor checks. SMARK-MCP architecture is frozen; PR #10 bootstraps only a health/readiness shell. | Refresh SMARK-MCP's pinned AI-PM tool inventory from current master; complete Phase 2 F-2/F-3 negative tests and F-4/F-5/F-6 acceptance; resolve upstream API gaps before Phase 3; preserve Runner/ACP coexistence |
| UI scenarios / release readiness | `PARTIALLY_IMPLEMENTED` | S01 project create/Command Center real-data path; S02 Requirements + live checkpoint spec; S03 Design/ADR/analysis routes + chain E2E; S04 breakdown/graph/timeline/readiness screens; S05 seven execution/collaboration pages connected to real APIs. | S01 real login form acceptance blocked in P0-01; S02 fixture UI E2E retired; S04 plan approval/materialization/readiness handoff UI actions are not wired; S05 E2E uses fake executor and MCP delivery callback remains NOT_IMPLEMENTED; no current-head AI-PM CI run |

## Audited domain evidence

The second completed audit tranche covers Requirements, Findings/Acceptance Criteria, Design/ADR/Implementation Baseline, Task Plan/AI decomposition, Task read models and Work Item registry. See the [Requirements, Design, ADR and Planning Current-State Audit](audits/REQUIREMENTS-DESIGN-PLANNING-CURRENT-STATE-2026-12-07.md) for source, migration, test and frontend evidence.

The first completed audit tranche covers KB, PC, ProjC and unified retrieval. See the [detailed audit](audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md) for exact source files, migrations, test paths, limitations and CI observation.

Important findings:
- KB document publication is a real human-gated state transition, not merely a schema status value. Publication and outbox event are transactional; the indexer checks current published revision before indexing.
- KB document publication does not automatically create a KB Memory. The current handler indexes and notifies only.
- PC is Product Cognition; ProjC is Project Cognition. Their object dictionaries and authority domains are separate.
- PC and ProjC current cognition objects are project-scoped. Do not describe them as product-wide/shared catalogs.
- ProjC has a formal proposal/publication chain, but relationship authoring is not fully wired into a production authoring path; `cognition_revision` immutability remains asymmetric.
- Retrieval has a working single endpoint and controlled PC/traversal path, but KB retrieval is unavailable in the tested V1 path and vector/embedding is gated.
- GitHub Actions returned no workflow runs for source commit `c966f7ca421691e0676ccd965f38b81b46a35fa5`; no CI pass is claimed.

## Important global limitations

- The 2026-12-06 discovery report is preliminary and does not certify release readiness.
- Product/architecture designs and current code may differ; preserve both and record gaps.
- Open PRs are proposals until merged; branch-only behavior must not enter current implementation status.
- External SEM/Runner/Artifact/LMMS/MCP repository state must be rechecked at each repository's own default branch and exact commit.
- No claim in this inventory is a security certification, production-readiness certification or final acceptance.

## Update rule

For each capability, add:
- Current status and observation date.
- Exact source commit.
- Relevant source paths and migrations.
- Relevant automated test paths and observed results.
- CI run links and conclusions (or explicitly state no run was observed).
- End-to-end coverage / missing flows.
- Open PR dependencies and known defects.
- Reviewer and acceptance evidence.

Do not upgrade status based on design completion, schema presence or an unmerged PR alone.


Important corrections from the second tranche:
- Requirements is no longer a Placeholder: a real workspace is connected to REST; the old S02 placeholder observation is stale.
- Requirement approval now uses a unified service, human/trusted-context gates, content-hash verification and CAS; old DEF-01/02/03 findings must not be repeated as current defects without fresh reproduction.
- Design/ADR/Implementation Baseline is implemented as a distinct governed domain. Design approval, ADR acceptance and baseline freeze are separate actions.
- Task Plan is an aggregate over existing Task records, not a second task system. AI decomposition produces draft revisions; human approval and human Task-ready transition remain hard gates.
- Work Item is a registry/activity aggregation layer, not the authoritative Task/Run/Delivery record.


Third-tranche corrections:
- Project conversation storage is implemented, but assistant reply generation is controlled by `AI_PM_CONVERSATION_REPLY` (default off); no provider means explicit skip, not fabricated output.
- Context anchors and object context items are separate: one locates the project/repository thread, the other pins domain-object references and lifecycle/version state.
- Response Envelopes are a presentation contract with scenario-driven production; interaction feedback being recorded does not itself mutate the referenced business object.
- AI-PM owns Run control-plane records and fencing, while actual process execution evidence belongs to SEM/Runner. The old local process executor is explicitly retired.
- A queued Run accepted by SEM is not the same as a completed/accepted delivery. Submission, review and human acceptance remain separate stages.


Fourth-tranche corrections:
- AI-PM embedded `/mcp` remains an implemented control surface; it is not the same repository/product as SMARK-MCP.
- Human LMMS JWT and Runner Client Registry `cpk_` credentials are separate authorization channels. PM permission-code middleware is enforced for cpk credentials; human JWTs rely on identity activation plus tool-level membership/executor authorization.
- SMARK-MCP main contains frozen architecture documents. Its Draft PR #10 has a minimal Rust gateway shell and exact-head CI success, but no MCP protocol endpoint, authentication edge, upstream adapter or business tools. It is not yet a usable gateway.
- SMARK-MCP's migration inventory pins an older AI-PM SHA `43c83d07`; refresh it against `c966f7c` before Phase 3 planning.


Fifth-tranche corrections:
- AI-PM consumes SEM SDK/protocol 0.1.0 from internal Kellnr; the Platform-side adapter and dispatch/sync/release worker loop are wired. This is not end-to-end Runner execution because SEM Runner Data Channel V1 remains in Draft PRs #24/#28 and review-gated.
- SEM main has a real signed Platform HTTP API and Runner identity service. The mutual-key-rotation PRs across SEM/Linux/Windows were merged into feature/design branches, not all three default branches.
- AI-PM consumes Artifact SDK 0.1.0; `pm-api` wires the ArtifactPublisher and JWKS route. The current pure signer has no persisted delegation issuance ledger, an explicit production hardening gap.
- Linux and Windows Runner main branches contain local process supervisors, but SEM enrollment/data-channel integration is explicitly gated in their READMEs. Local process implementation does not equal an end-to-end execution path.
- AI-PM Cargo.lock resolves LMMS 1.9.0 crates from internal Kellnr. LMMS v1.9.0 tag/release notes exist; GitHub Releases API still lists v1.8.0 as latest, so internal package publication and GitHub Release publication must not be conflated.
- Linked repository exact-head CI evidence and Draft branch limitations are recorded in the [SEM, Artifact, Runner and LMMS integration audit](audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md).


Sixth-tranche corrections:
- S01 Command Center is not fixture-only: release builds use the real `/command-center` read model; fixtures load only when `VITE_USE_MOCK=1`. Its component test uses preview fixtures, while P0-02 E2E covers project creation and Command Center behavior.
- S01 P0-01 onboarding E2E injects session tokens; the actual form-login case is explicitly blocked/not covered by that spec.
- S02 legacy fixture-based `s02-ui.spec.ts` is retired/skipped; `s02-ui-live.spec.ts` is the real checkpoint-stack path and conditionally skips when the stack is offline. P0-04 covers Git/Markdown/PG authority and derived-index rebuild.
- S03 has real Design/ADR/analysis/readiness routes and component tests. ACP-09 historical report records 20/20 local full-stack PASS, but it is not an exact-head CI result and explicitly separates real Runner claim-loop testing.
- S04 UI is intentionally incomplete in command wiring: Task Breakdown is read-only, dependency graph is read-only, readiness has no resolve/waive or handoff action; Timeline writes schedules. P0-05 covers plan materialization at service/API level, not S04 browser UI acceptance.
- S05 execution/collaboration pages use real API surfaces and have component tests. P0-05 uses a deterministic fake executor and service-level delivery submission; MCP delivery-result callback is explicitly NOT_IMPLEMENTED, so this is not real SEM/Runner E2E.
- Detailed scenario→route→view→test mapping is recorded in [S01–S05 Frontend and E2E Traceability Audit](audits/S01-S05-FRONTEND-E2E-TRACEABILITY-2026-12-07.md).


## Cross-repository evidence refresh — 2026-12-08

The seven-repository default-branch refs were rechecked at 09:15 +08 and remained unchanged from the 2026-12-07 audit anchors. See [Ecosystem Evidence Inventory and Baseline Refresh](../dev/reports/ecosystem-evidence-inventory-2026-12-08.md) for exact SHAs, open PRs, CI and historical lineage.

Important current qualifications:
- SEM PR #28 R3-01/R3-02 concurrency review is PASS at exact head `1e29520cfd`, with exact-head CI and contract validation green. This does not move Data Channel code onto SEM main, wire-freeze the protocol or create Runner clients.
- Artifact Service PR #34 has 3/3 exact-head CI checks green but remains Draft; no crate/image/tag/GitHub Release publication occurred. Its required GitHub Environment protections and secrets remain externally unverified.
- AI-PM full-dev image pins are configuration evidence only. Target-host deployment and five-chain end-to-end acceptance remain unchecked in AI-PM `plan.md`.
- AI-PM Artifact integration still uses a pure RS256 signer without persisted delegation issuance/revocation records. The current Compose `ARTIFACT_ALLOW_INTERNAL_HTTP=true` posture explicitly allows internal plaintext JWKS/File Service traffic; it is not TLS.
- LMMS 1.9.0 is confirmed at source-tag and internal package-resolution level; GitHub Release v1.9.0 and deployed image/service state are not established.
- SMARK-MCP remains architecture/design plus Draft health/readiness shell. AI-PM's embedded `/mcp` remains the live capability path; no tool migration is claimed.

This update does not change the overall baseline status: the full capability inventory and cross-repository end-to-end acceptance remain in progress.

## Related cross-repository baseline

See [AI-PM Ecosystem Baseline V1.0 — Draft](ai-pm-ecosystem-baseline-v1.0-draft.md) for the seven-repository authority map, historical lineage, current integration status, execution/delivery chain, critical gates and candidate milestone order. This remains a draft pending independent review and Owner approval.


## Project Bootstrap audit — 2026-12-08

The [Project Cognition Bootstrap Current-State Audit](audits/PROJECT-COGNITION-BOOTSTRAP-CURRENT-STATE-2026-12-08.md) traces the current create-project behavior at ai-pm commit `3354921c992171343e7c285043942ee856327588`.

Key qualification: Project bootstrap already creates PC Profile/Vision identity skeletons in the core transaction. It does not invoke ProjC or KB initialization. ProjC is populated through repository-analysis workflows; KB Document and Memory lifecycles remain separate. Legacy `ai.project_knowledge` is still active and must be reconciled before any migration or dual-write.

DEV-TASK-027 is Active for discovery, analysis and design only. No source/schema/data changes are authorized.
