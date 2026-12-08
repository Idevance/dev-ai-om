# M0 Closeout Assessment — 2026-12-08

- Goal: [DEV-GOAL-001](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Milestone: [M0 — Evidence baseline and governance control](../milestones/DEV-GOAL-001-milestones.md#m0--evidence-baseline-and-governance-control)
- Status: **Discovery/integration completion distinction Owner-approved; M0 assessment pending independent review**
- Observation date: 2026-12-08
- Repository baseline: `dev-ai-om/main` at `b5e129534b261b5641fea3d9418b9827a130850e` (PR #19 merge; this assessment's evidence packet is extended by follow-up PR #20)
- Inputs:
  - [Ecosystem Evidence Inventory](ecosystem-evidence-inventory-2026-12-08.md)
  - [M0 Baseline Refresh](M0-baseline-refresh-2026-12-08.md)
  - [M0–M8 Milestone Register](../milestones/DEV-GOAL-001-milestones.md)
  - DEV-TASK-001 through DEV-TASK-006 contracts and their linked evidence reports
- Nature: documentation assessment only; no source implementation, Task status, Milestone status, PR lifecycle, permission, release or deployment changes.

## 1. Executive assessment

**M0 is not yet ready to be declared complete.** The evidence baseline deliverables exist and have been merged, and the 2026-12-08 refresh records the seven implementation-repository anchors, selected Open/Draft PR heads, CI observations and major integration blockers. However, the outstanding discovery Tasks have not yet been fully reconciled against their evidence and closure criteria, and some material capability claims still depend on source/test evidence or runtime facts that are explicitly unknown. The Owner-approved distinction between discovery and downstream integration has now been applied to DEV-TASK-002 and DEV-TASK-003.

The Owner approved the two-stage completion definition on 2026-12-08. The bounded closeout path is:

1. Separate *discovery completion* from *downstream integration acceptance* in the affected Task contracts.
2. Finish only the remaining evidence reconciliation needed to make each discovery conclusion traceable and bounded.
3. Carry implementation, protocol, deployment and E2E gaps into their owning later Milestones; do not make M0 wait for those later outcomes.
4. Present a final M0 decision packet to the Owner. M0 remains Proposed until the Owner decides whether to accept its exit criteria and activate the next work.

The Owner-approved Task-contract edits in this PR implement the Discovery Complete / Integration Accepted distinction for DEV-TASK-002 and DEV-TASK-003. This does not change either Task status.

## 2. Evidence baseline already established

The following baseline deliverables are present:

- [Ecosystem Evidence Inventory](ecosystem-evidence-inventory-2026-12-08.md) records the pre-dev-ai-om project chronology, implementation/disposition history, exact source anchors and selected PR/CI evidence.
- [AI-PM Ecosystem Baseline V1.0](../../capabilities/ai-pm-ecosystem-baseline-v1.0-draft.md) establishes the capability/status baseline and cross-repository ownership.
- [M0 Baseline Refresh](M0-baseline-refresh-2026-12-08.md) refreshes the seven implementation-repository default-branch anchors and selected PR/CI/review observations.
- PR #14 is merged at `72e9d9621be969ae24d3cff24195d405cf007f56`; it added the first claim-to-source/test/CI matrix, risk disposition and Owner-approved discovery/integration Task boundary revisions. Its exact-head workflow query returned no runs/statuses.
- PR #15 is merged at `387bffbb3cd6f96f00aaea53ad39f2cbc2686179`; it adds LMMS/Artifact SDK call-site, registry-provenance conflict and test-boundary evidence. Its exact-head workflow query returned no runs/statuses.
- PR #16 is merged at `aa2bebdf50bd6ac72f67797aafae310937d62704`; it adds the 26-tool MCP REST/API parity matrix, cpk_ permission coverage question and Runner command transport target/current-code distinction. Its exact-head workflow query returned no runs/statuses.
- PR #18 is merged at `93f5d0a4b536044e7af01d075ead2ff993b7bc0a`; it adds D-13, the Task Dependency removal reason mismatch, and clarifies A–F readiness vs S04 handoff. Its exact-head workflow query returned no runs/statuses.
- PR #19 is merged at `b5e129534b261b5641fea3d9418b9827a130850e`; it records historical DeepSeek acceptance, the default-off worker/readiness distinction and D-14 context-item mutation UI gap. Its exact-head workflow query returned no runs/statuses.
- [DEV-GOAL-001 Milestone Register](../milestones/DEV-GOAL-001-milestones.md) defines candidate M0–M8 outcomes and preserves the Proposed state.

The 2026-12-08 baseline refresh recorded these exact default-branch anchors:

| Repository | Default branch | Observed commit |
|---|---|---|
| [ai-pm](https://github.com/luqizheng/ai-pm) | `master` | [`c966f7c`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5) |
| [smark-sem](https://github.com/luqizheng/smark-sem) | `main` | [`4c4bce7`](https://github.com/luqizheng/smark-sem/commit/4c4bce7038d1d67b49fdea13e74bf94ce85810a9) |
| [smark-artifact-service](https://github.com/luqizheng/smark-artifact-service) | `main` | [`972fd72`](https://github.com/luqizheng/smark-artifact-service/commit/972fd726c57ce314221af6f554cd957a37169ef0) |
| [smark-linux-runner](https://github.com/luqizheng/smark-linux-runner) | `main` | [`0e13568`](https://github.com/luqizheng/smark-linux-runner/commit/0e135683adf4744a845b8d80a33857c07287e264) |
| [smark-window-runner](https://github.com/luqizheng/smark-window-runner) | `main` | [`1203a07`](https://github.com/luqizheng/smark-window-runner/commit/1203a07472177485f56e3d086225e2fc8f06b460) |
| [smark-mcp](https://github.com/luqizheng/smark-mcp) | `main` | [`4343c87`](https://github.com/luqizheng/smark-mcp/commit/4343c87d5008f749d8bb6e38d16f67862f226a40) |
| [lmms](https://github.com/luqizheng/lmms) | `main` | [`5bfb5ad`](https://github.com/luqizheng/lmms/commit/5bfb5ada154feba07b3cd55aba4e191e56e7e508) |

These are point-in-time source anchors, not runtime deployment attestations. The baseline refresh also explicitly records that an empty workflow/status query means *no matching result observed*, not CI success. The dev-ai-om PR #13 merge SHA is `2ee64a2f144851f49a6771af2edf016a737b1d09`; no push workflow run or commit status was returned for that SHA in the recorded query.

## 3. M0 exit-criteria assessment

| M0 exit criterion | Assessment | Evidence / remaining work |
|---|---|---|
| Seven-repository baseline and evidence inventory are indexed | **Substantially met** | PR #10/#11 baseline documents and the 2026-12-08 refresh are merged and indexed. Keep the exact commit anchors and observation date attached to claims. |
| Material implementation claims point to exact source commits, PR states and verification evidence | **Partially met** | The baseline and refresh provide many exact anchors and selected PR/CI states. An initial claim-to-source/test/CI matrix is now recorded in [M0 Capability Evidence Matrix](M0-capability-evidence-matrix-2026-12-08.md). It covers the main AI-PM domains and cross-repository integration claims, but AI Collaboration provider-enabled runtime/permission evidence, Work Item/read-model UI command coverage and SMARK-MCP upstream API parity remain incomplete; no tests were rerun. |
| Draft PR code, design-only work and unknown runtime/deployment facts are not promoted to implementation | **Met for the current baseline documents** | The refresh distinguishes main from Draft PRs, and records runtime/deployment facts as unknown where they were not inspected. Continue applying this rule in follow-up evidence. |
| Open Tasks and PRs are reconciled before selecting implementation work | **Partially met** | The PR inventory is refreshed and DEV-TASK-002/#003 now separate discovery from integration acceptance. DEV-TASK-001–006 remain Active pending evidence-based closure/reconciliation; the remaining Task evidence and dependency dispositions are incomplete. |

### 3.1 What M0 must not require

M0 is a baseline/governance milestone. Its exit should not require the later implementation outcomes that belong to M1–M8. In particular, the following remain valid blockers for their owning work, but should not be interpreted as proof that the *baseline discovery* itself cannot be completed:

- SEM protocol Owner decisions, validator completion, wire-freeze and PR merge (M2).
- Linux/Windows Data Channel clients, host/daemon wiring and real Runner integration (M3).
- Real AI-PM → SEM → Runner → Harness execution and recovery (M4).
- Artifact delivery, Review and human acceptance chain (M5).
- SMARK-MCP gateway route/auth/upstream/business-tool migration (M6).
- Runner-origin evidence ingestion into KB / PC / ProjC (M7).
- Production deployment, security, operations and final acceptance (M8).

M0 must still record these as explicit gaps, dependencies, risks and Owner decision points. It must not silently close them or imply that they are accepted.

## 4. Discovery Task reconciliation

The current Task Register lists DEV-TASK-001 through DEV-TASK-006 as Active. This PR corrects the discovery/integration boundary for DEV-TASK-002 and DEV-TASK-003; their statuses remain Active pending evidence review.

| Task | Existing evidence position | Assessment for discovery closure | Downstream work that must remain open |
|---|---|---|---|
| DEV-TASK-001 — AI-PM current-state discovery | Initial discovery report, seven-repository refresh and PR/CI inventory exist. | **Not ready to close.** The 2026-12-08 addendum now maps D-01–D-15 risk dispositions against the capability matrix and baseline refresh, including Work Item UI defects, missing Context Item mutation UI, Artifact W3 idempotency mismatch and cross-service partial-commit risks. Complete a focused review of residual unknowns, dependency ownership and any unlinked claims before closure. | AI-PM product/control-plane fixes and end-to-end proof belong to M1/M4/M5 as applicable. |
| DEV-TASK-002 — SEM integration discovery | SEM main vs Draft status, PR #28 R3 exact-head review/CI, protocol Owner gates and Runner client gaps are recorded in the refreshed report and evidence matrix. | **Boundary corrected in this PR.** Discovery Complete now requires pinned baselines, protocol authority/version/endpoint/lifecycle mapping, exact source/test/CI/review evidence, validator/reconciliation coverage and explicit unknowns. The refreshed report still needs a focused evidence-completeness review before closure. | Owner decisions and wire-freeze belong to M2; Runner clients/host wiring to M3; real E2E to M4. |
| DEV-TASK-003 — Runner integration discovery | Windows/Linux main and identity branches, OS-specific process supervision tests, current identity-branch commits and CI observations are recorded in the refreshed report and evidence matrix. | **Boundary corrected in this PR.** Discovery Complete now requires an OS-by-OS evidence matrix for identity, Data Channel, host wiring, supervision, cancellation, recovery and execution ownership, with unknowns explicit. The refreshed report still needs a focused evidence-completeness review before closure. | Bilateral Runner implementation and host wiring belong to M3; real process and recovery proof belongs to M4. |
| DEV-TASK-004 — Artifact integration discovery | Artifact publisher/FileServiceStore call sites, V10 write binding, SDK request-hash, V11 revocation gap, conditional storage/generation gates, W3 idempotency mismatch and cross-service partial-commit risks are mapped in the evidence matrix and Task addendum. | **Not ready to close.** Ratify W1–W8 operation-id semantics; resolve W3 Idempotency-Key mismatch; design compensation/reconciliation and failure-injection evidence; finish Delivery/Review/Acceptance provenance. Actual File Service/issuer/worker deployment remains Unknown. | Durable issuance/revocation remains owned by DEV-TASK-020; public release and production qualification remain gated (M5/M8). |
| DEV-TASK-005 — LMMS integration discovery | Manifest/lockfile/registry source and actual call sites for JWT/JWKS, Consul, File Service, bootstrap-file and tenant-scoped service JWT are mapped; FileProxy WireMock tests and docproc MemoryStore boundary are recorded. | **Not ready to close.** Reconcile the stale PA08-01/Cargo.toml prose conflict against executable manifest/lock/config; finish the published Token Service seed/audience contract and Consul service-registration contract, then retain live registry/image/deployment facts as Unknown where not authoritatively observed. | SDK upgrades, package publication, service deployment and runtime rollout remain separately authorized. |
| DEV-TASK-006 — MCP integration discovery | All 26 current tools are now mapped against the exact AI-PM REST route assembly, with full/partial/no counterpart distinctions, the command-transport target gap, and current per-tool permission mapping. | **Not ready to close.** Review the eight mutating tools that have only base PM_MCP_READ on the cpk_ channel; finish audit attribution, G-1/G-2/G-4 service contracts, result-return E2E and independent security review. Human-only confirm/veto and direct document-write remain gateway exclusions; SMARK-MCP is still a Draft shell. | Gateway implementation and coexistence migration belong to M6; no flag-day migration is implied. |

### 4.1 Owner-approved Task-contract correction

The Owner-approved distinction has been applied to DEV-TASK-002 and DEV-TASK-003 in this PR, separating two independent outcomes:

**Discovery Complete**
- All in-scope default branches and relevant proposed branches are identified by exact commit.
- Current implementation, test/CI/review evidence and non-implemented gaps are documented.
- Dependencies, risks, unknowns and required Owner decisions are explicit.
- No downstream implementation, wire-freeze, merge, deployment or E2E result is implied.

**Integration Accepted**
- The downstream implementation has landed under its own authorization.
- Required protocol, cross-platform, runtime and failure/recovery acceptance evidence passes.
- Independent review and human acceptance gates are satisfied.

The second outcome must not be a prerequisite for closing a read-only discovery Task. The Owner approved this distinction on 2026-12-08; this PR applies it to the two affected Task contracts. Both Task statuses remain Active until their Discovery Complete evidence is satisfied.

## 5. Evidence gaps to finish before M0 Owner review

The following is the minimum remaining evidence work recommended for a defensible M0 closeout. The initial [Capability Evidence Matrix](M0-capability-evidence-matrix-2026-12-08.md) has been added; the items below are residual work, not a claim that the matrix is fully closed:

1. **Capability claim matrix:** the [M0 Capability Evidence Matrix](M0-capability-evidence-matrix-2026-12-08.md) now includes source/test maps for AI-PM, Artifact/LMMS, all 26 MCP tools, and Work Item/readiness UI. Remaining work is current runtime/worker-switch evidence, Context Item mutation UI (D-14), dependency-removal reason fix and S04 handoff (D-12/D-13), MCP permission-policy ratification, audit attribution/result-return E2E, and Runner/Artifact real integration. Refresh moving HEADs before implementation decisions and keep test-source inspection distinct from executed results.
2. **Task 001 risk/dependency reconciliation:** the D-01–D-15 risk-disposition table is now appended to the discovery report. Independently check every material disposition against its source/PR/review, assign downstream owners for D-13/D-14/D-15, and retain unresolved runtime/production facts as Unknown.
3. **SEM contract evidence index:** consolidate the current protocol sections, validator coverage, reconciliation boundary, Owner decisions and R3 review evidence; do not make a wire-freeze decision.
4. **Runner OS parity matrix:** list Windows and Linux separately for identity client, Data Channel client, host/daemon wiring, process supervision, cancellation, recovery and real-machine evidence.
5. **Artifact/LMMS authority matrix:** package provenance, SDK call sites, V10/V11 state, conditional storage/generation gates, W3 idempotency mismatch and partial-commit risks are mapped in §3.2–§3.4 and DEV-TASK-004/005. Reconcile stale PA08-01/Cargo.toml prose; complete W1–W8 operation-id decisions, compensation/reconciliation, Token Service/Consul contract evidence and Delivery provenance. Retain registry availability, Harbor image/tag existence, bootstrap deployment, service versions and runtime facts as Unknown. Do not inspect or expose secret values.
6. **MCP tool/API matrix:** the [DEV-TASK-006 Tool / REST API Parity Matrix](DEV-TASK-006-mcp-tool-api-parity-2026-12-08.md) now maps all 26 tools against current AI-PM routes and records partial/no counterpart behavior. Remaining work is Owner/security review of permission coverage, audit attribution, G-1/G-2/G-4 service contracts and result-return E2E.
7. **Unknowns register:** explicitly retain all facts that require registry, GitHub settings, secret, package, deployment or runtime access that has not been authorized or supplied.

This list is intentionally evidence-focused. It does not authorize implementation, secrets access, production inspection or changes to other repositories.

## 6. Proposed M0 closeout sequence

| Step | Output | Can proceed under existing discovery/documentation scope? |
|---|---|---|
| A. Normalize discovery vs integration completion language for #002/#003 | Owner-approved Task-contract patch | In progress in this PR; status changes are not included. |
| B. Complete capability claim and risk/dependency matrices | Evidence appendix / updated discovery report | Yes, as read-only investigation and documentation, within existing Task scope. |
| C. Complete the SEM, Runner, Artifact/LMMS and MCP evidence indexes | Evidence appendices with explicit unknowns | Yes, read-only; no external settings/secrets/runtime access. |
| D. Independent review of the consolidated M0 packet | Review record with findings | Prepare after A–C; review must be against the exact final commit. |
| E. Owner decides M0 exit and next milestone activation | Explicit decision record | **Owner decision required.** |
| F. Start implementation Tasks under M1–M8 | Separately bounded Task authorization | **Not authorized by this assessment.** |

## 7. Remaining Owner decisions

After the evidence work in §5 and independent review, the remaining Owner decisions are:

1. **Task semantics — DECIDED:** Owner approved the two-stage distinction between Discovery Complete and Integration Accepted on 2026-12-08 and authorized applying it to DEV-TASK-002/#003. This approval does not close either Task.
2. **M0 exit:** accept or reject M0 against the revised, evidence-backed exit criteria. M0 remains Proposed until this decision is recorded.
3. **Next milestone:** select whether to activate M1, M2, or another bounded preparation activity. No candidate Milestone is activated by this report.


No decision is requested on protocol wire-freeze, implementation PR merge, security/permission changes, deployment, release or final acceptance here; those require their own decision packets and explicit scope.

## 8. Authority, limitations and non-actions

- This assessment is based on the merged dev-ai-om evidence reports and Task contracts listed above. The seven repository anchors are point-in-time observations, not a claim that every source file or runtime was freshly re-audited in this assessment.
- A source commit proves the existence of source at that revision, not deployment or runtime behavior.
- An empty CI query is not a green result. A Draft PR and its CI do not establish default-branch implementation.
- No secrets, repository settings, external registry configuration, package permissions, production services or deployed images were inspected.
- No implementation source, migration, API, CI workflow, permission, credential, release, deployment, Task status, Milestone status or existing PR lifecycle was changed.
- M0 and M1–M8 remain Proposed pending Owner decisions. This report is a candidate assessment, not an approval or acceptance record.
