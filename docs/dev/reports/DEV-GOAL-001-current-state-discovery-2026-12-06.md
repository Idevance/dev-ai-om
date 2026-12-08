# DEV-GOAL-001 — 当前状态与差距调查（初步报告）

- Task: [DEV-TASK-001](../tasks/DEV-TASK-001-current-state-discovery.md)
- Status: **In progress — initial repository / PR / CI discovery**
- Observed: 2026-12-06
- Repository: `luqizheng/ai-pm`
- Default branch: `master`
- Master baseline observed: `07f8197bbd47608716669591f9dc2c56bd635efd`
- Scope of this report: GitHub metadata, selected repository documents, selected PR descriptions and selected workflow/status results. This is not a fresh-clone code audit, full CI audit, security certification or live deployment audit.

## 1. Executive assessment

AI-PM has substantial existing product, architecture and implementation foundations, but the current development state is distributed across many unmerged Draft PRs and cross-repository work. The immediate risk is not simply a lack of implementation; it is **integration and authority ambiguity**: competing changes, incomplete CI evidence, architecture proposals that are not yet approved, and a gap between the documented execution target and proven end-to-end operation.

**Recommendation:** do not start broad feature implementation yet. First reconcile the active PR graph and verify the critical end-to-end execution and authorization paths. Continue discovery in bounded slices, then propose a small number of outcome-oriented Milestones and Requirements.

## 2. Evidence rules

This report uses four evidence classes:

- **Master fact** — observed directly in files or code on the current master baseline.
- **PR proposal / branch evidence** — content exists only in an unmerged PR branch; it is not master authority.
- **Reported validation** — a PR description reports local tests or audits; not equivalent to independently observed CI or runtime evidence.
- **Unknown** — not verified in this discovery pass.

A Draft PR is neither an approved architecture decision nor a completed implementation. A failed workflow conclusion is a fact about that workflow run; without inspecting its jobs/logs, this report does not infer the root cause.

## 3. Repository and governance baseline

### 3.1 Master

- Repository is public; default branch is `master`.
- The current PR base SHA observed for PR #36 and #37 is `07f8197bbd47608716669591f9dc2c56bd635efd`.
- Root `AGENTS.md` on master contains 8 rule groups. Rule 8 establishes the hard boundary: AI-PM manages and dispatches mature external Agent/Harness tools and must not build a replacement specialist coding Agent/Harness.
- `docs/README.md` is the documentation index. Its directory counts and snapshot date are explicitly historical (2026-11-24), so they should not be treated as current inventory.
- `plan.md` records the four-repository internal preview integration: ai-pm, smark-sem, smark-artifact-service and LMMS. It reports many AI-PM↔Artifact and AI-PM↔SEM submit/poll/release integration steps as implemented, while explicitly noting that the SEM server version in that plan did not yet provide a Runner WSS execution engine. It also records that the preview's real task execution could still use the in-repo `ai-pm-runner` path when SEM dispatch was off.
- The same plan contains an LMMS 1.9.0 integration section and pending SDK / deployment steps. This differs from earlier conversation references to LMMS 1.8.6; the actual installed/published package and deployed version remain to be verified.

### 3.2 Development management records

PR #37 introduces `docs/dev/` and the dogfooding operating model, but remains Draft and unmerged. Its branch records the Goal, role model, task contract and initial baseline. The new discovery Task and this report are being added to that same PR branch; they do not change master.

The operating model correctly distinguishes Goal, Requirement, Milestone, Task, Work Item, Conversation, Agent Role, Agent Instance and Assignment. It also states that the full management runtime is not yet implemented end-to-end and that the current process is simulated using Markdown, Git, external Agent tools, MCP and explicit human authorization.

## 4. Open PR inventory

At observation time, GitHub returned **13 Open PRs; all 13 were Draft**.

| PR | Topic | Initial classification |
|---:|---|---|
| #37 | Self-managed development workflow | Dogfooding management documents; this report's working branch |
| #36 | Product Function domain object | Domain proposal; unmerged |
| #29 | External Agent orchestration consolidation and cross-repo audit | Broad architecture consolidation / audit proposal; requires review and reconciliation with current upstream contracts |
| #34 | PC Markdown templates, minimal compatibility implementation | Runtime + migration proposal |
| #33 | PC Markdown templates, first-class implementation | Overlapping runtime + migration proposal |
| #32 | PC Markdown template readiness audit | Preceding audit proposal |
| #27 | REST proposal creator identity attribution | Security fix proposal; unmerged |
| #25 | Conversation sharing and secret exclusion | Security / context-sharing proposal; unmerged |
| #23 | Continuous Planner and task-level Agent collaboration | Architecture proposal |
| #26 | Retire in-repo Runner implementation | Runtime deletion / migration proposal |
| #24 | Product-scoped Planner read scope and context assembly | Planner implementation proposal |
| #22 | AI Project Development Organization readiness audit | Static audit proposal |
| #21 | AI Project Development Organization roadmap | Architecture / roadmap proposal |

This is a PR inventory, not a complete branch inventory. Non-PR branches, stale branches and active local worktrees were not enumerated in this pass.

## 5. PR dependency, conflict and review observations

### 5.1 PC Markdown templates — direct merge conflict risk

PR #33 and PR #34 overlap in the same PC Markdown template area and both describe a new migration numbered **0063**, but with different migration filenames and different implementation strategies:

- #33: `0063_pc_markdown_templates.sql`; four template assets, explicit validation and producer prompt alignment; validation is not hard-gated in the write path.
- #34: `0063_pc_doc_template_keys.sql`; four template assets, dictionary key and runtime validation reported in compatibility/report-only mode; no prompt alignment in this scope.

PR #32 is the readiness audit that preceded these implementation proposals.

**Assessment:** #33 and #34 must not be merged independently without reconciling the migration number, schema intent, producer compatibility, validation contract and test evidence. Decide whether one supersedes the other or whether their changes should be combined into one reviewed implementation. This is a concrete integration blocker, not merely a documentation preference.

### 5.2 Planner / Conversation / Secret Gate

- #24 implements a product-scoped Planner read-scope resolver and context assembly proposal.
- Its own PR description marks Conversation sharing and generic secret exclusion as pending PDO-03C.
- #25 proposes that Conversation sharing and Secret Exclusion Gate, but is Draft and no pull_request workflow run or commit status was observed for its head in this pass.
- #23 provides the broader continuous Planner and progressive planning architecture proposal.

**Assessment:** Planner context expansion must remain gated until the secret-exclusion and cross-project visibility boundaries are independently reviewed and proven. Do not infer that a Draft implementation is production-ready from its PR description.

### 5.3 Runner / SEM execution authority

- #26 proposes removal of the in-repo `apps/ai-pm-runner` implementation.
- #29's cross-repository audit says the legacy runner remains the actual execution path when SEM dispatch is disabled, while the SEM path in the audited state did not yet run an external Harness end-to-end.
- `plan.md` independently records the preview arrangement where SEM submit/poll/release could be exercised without a SEM-side execution engine, and the legacy runner could continue to execute real tasks.

**Assessment:** do not retire the legacy runner solely because a replacement architecture exists. First prove exactly-one-executor semantics per Run, fencing, cancellation/recovery, process lifecycle, Runner↔SEM bilateral execution, and rollback. The #29 report's specific P0 labels remain proposals pending fresh cross-repository verification.

### 5.4 Security / authorization

PR #27 proposes correcting REST knowledge proposal audit attribution to the authenticated JWT principal. PR #25 proposes Conversation sharing and secret exclusion. PR #29 reports potential MCP permission-map and human-confirmation isolation defects.

**Assessment:** these are high-priority review targets. The #29 findings must be rechecked against the exact current master code and any subsequent fixes; this report does not certify a vulnerability or assert it remains exploitable. Formal human confirmation must remain human-only, and unknown/unmapped write tools must fail closed.

### 5.5 Product Function

PR #36 proposes Product Function as a durable domain object, with distinct Grouping and Decomposition semantics. It remains unmerged and should not be used as an implementation contract until the domain proposal is reviewed and accepted. Its proposal explicitly leaves schema/API/UI/permissions/migrations out of scope.

## 6. CI / commit status observations

The following are the actual pull_request workflow-run and combined-status observations queried for selected PR heads on 2026-12-06. Empty runs/statuses mean no result was returned by those endpoints at observation time; it does not mean the code passed.

| PR | Workflow runs observed | Commit statuses |
|---:|---|---|
| #37 | None | None |
| #36 | None | None |
| #29 | None | None |
| #34 | PA-08 Registry Portability — failure | None |
| #33 | PA-07 Blast Radius Regression — failure; PA-08 Registry Portability — failure | None |
| #27 | PA-08 Registry Portability — failure; Frontend CI — failure | None |
| #26 | PA-08 Registry Portability — failure; PA-07 Blast Radius Regression — failure | None |
| #25 | None | None |
| #24 | Frontend CI — failure; PA-08 Registry Portability — failure | None |
| #23 | None | None |

Workflow conclusions are not yet root-caused. The next review step is to inspect failed workflow jobs and logs, determine whether failures are code, environment, baseline or configuration issues, and rerun only after establishing the cause. PRs #21 and #22 were not included in the workflow query due to tool-call limits; their CI state is Unknown here.

## 7. Existing architecture and implementation foundations

The current documentation and PR evidence show substantial foundations already exist; the next pass must verify each against master source and tests:

- Goal, Requirement, Task, Task Plan revisions, Task DAG, Run/Lease/Fencing and Run Context.
- Git-oriented `pm_submit_result` delivery and review/acceptance read models.
- Product and Product–Project many-to-many association.
- Product Cognition, Knowledge Base, Discussion Memory and RetrievalPort.
- Artifact Service architecture and AI-PM integration work.
- SEM dispatch submit/poll/release integration and Runner identity foundations.
- MCP authentication, Client Registry credentials and per-tool authorization mechanisms.
- Frontend product scenarios, collaboration surfaces and release mock-data guard.

These are **capability areas to validate**, not a statement that all end-to-end workflows are complete. In particular, non-Git delivery, mixed human/Harness provenance, Run-bound delegated execution grants, immutable execution bundles, and bilateral Runner execution remain explicit verification targets.

## 8. Preliminary gap and risk register

| ID | Area | Preliminary gap / risk | Evidence status | Next verification |
|---|---|---|---|---|
| D-01 | PR governance | 13 Draft PRs; no coherent accepted integration sequence | Master/GitHub fact | Map base/head dependencies, conflicts, stale branches and intended disposition |
| D-02 | PC templates | #33/#34 both propose migration 0063 with different filenames/contracts | PR descriptions | Compare patches and select/reconcile one implementation |
| D-03 | CI health | Several selected PR heads have failed workflows; others have no runs | GitHub workflow metadata | Inspect failed jobs/logs and establish root cause |
| D-04 | Execution authority | Legacy runner vs SEM dispatch transition may lack proven single-executor E2E | #29 + plan.md reports | Inspect current code, SEM default branch and Runner repos; run end-to-end/fault tests |
| D-05 | Security | MCP tool permission completeness and human-only confirmation boundary need fresh audit | #29 reported finding | Enumerate every registered tool and enforce exhaustive fail-closed mapping; test cpk/API-key paths |
| D-06 | Delegated execution | Run-bound short-lived grant/bootstrap and tool allow-list not proven | #29 reported finding | Inspect current MCP/SEM/Runner contracts and credential lifecycle |
| D-07 | Delivery | Git delivery exists; generic non-Git delivery and unified provenance are not proven | #29 reported finding | Map Artifact, Task Delivery, Review, Intake and evidence provenance |
| D-08 | Planner | Continuous outcome-driven planning and safe context assembly are not proven end-to-end | #23/#24/#25 PR proposals | Verify implementation and security gates; test replan from actual accepted outcome |
| D-09 | Runtime | Four-repository preview plan does not prove currently deployed runtime state | plan.md | Inspect deployment environment, image tags, health, DB migrations and real user journey |
| D-10 | LMMS | plan.md says 1.9.0 integration while prior project discussion referenced 1.8.6 | Conflicting version evidence | Inspect Cargo.lock, registry versions, deployed images and SDK API compatibility |
| D-11 | UX | Product scenarios and UI specifications exist; end-to-end UX completeness not assessed | Docs index only | Map approved S01–S05 scenarios to implemented routes/components/API and tests |
| D-12 | Build/test | Workspace test/build baseline and test reproducibility not established | Selected PR metadata only | Run documented four-package tests, Q10 separately, workspace checks and frontend CI |

## 9. Recommended discovery sequence

1. **PR and architecture reconciliation:** inspect #29, #26, #27, #24, #25, #23, #33/#34 and #36 patches; map dependencies, workflow failures and authority status. No merges in this step.
2. **Critical execution-path verification:** inspect current ai-pm, smark-sem, smark-window-runner, smark-linux-runner and smark-mcp default branches. Verify the actual dispatch path, one-executor invariant, cancellation, process exit, fencing and recovery.
3. **Security boundary verification:** enumerate all MCP tools and permissions; test human-only actions, Client Credentials, JWT channels, cross-tenant/project boundaries and Run binding.
4. **Delivery and knowledge verification:** map Git/non-Git artifacts through Delivery, Review, Acceptance, Intake, KB and PC, including human-supplied vs Harness-produced provenance.
5. **Product/UX and runtime coverage:** trace the key user journeys from Goal through planning, execution, review and acceptance; verify full-dev deployment and actual image/dependency versions.
6. **Planning:** only after the above, define a small set of outcome-based Milestones, Requirements and independently executable Tasks with explicit dependencies and acceptance criteria.

## 10. Human decisions not requested yet

No new product or architecture decision is requested from the human at this stage. The investigation can continue within the current Goal authorization.

Potential future decisions will be presented only after evidence is gathered, especially:
- Which competing PRs should be superseded, combined, or independently reviewed.
- Whether the current preview integration target or a revised SEM execution contract is the immediate release-critical path.
- Which risks must block internal preview versus later V1.0 readiness.
- Whether Product Function should be accepted as a formal domain object before implementation planning.

## 11. CI failure root-cause sampling

Representative failed job logs were inspected after the initial workflow inventory:

- PR #26 PA-07 `unit` failed before tests could run because Cargo could not update the internal `kellnr` registry; fetching `cognivance-artifact-client` failed after repeated transfer-too-slow errors. This is a dependency-registry/network failure, not evidence of a unit-test assertion failure.
- PR #27 Frontend CI failed ESLint/Prettier with 61 formatting errors and 1 warning across multiple files. This is a concrete formatting gate failure in that PR head.
- PR #33 PA-08 `public-registry-build` failed its registry portability check: the job expected the `digua_*` crates to resolve from crates.io, but Cargo metadata showed those dependencies using the internal registry. This is a registry-source/portability contract failure, not a Rust compile/test assertion.
- PR #26 and #33 also have failed PA-08 and PA-07 jobs beyond the sampled logs; their remaining failed job logs are not yet inspected. PR #34 has a failed PA-08 workflow; its root cause is not yet verified.

These results show at least two distinct failure classes: CI environment/dependency-source availability and actual frontend formatting violations. Do not label all failures as infrastructure-only. The next step is to inspect the remaining failed jobs and decide whether registry portability is an intentional deployment constraint or a broken CI assumption.

## 12. Limitations and remaining work

This report is **preliminary and incomplete**. It has not yet:
- Inspected all PR patches and review threads.
- Inspected representative failed workflow jobs/logs; remaining failed jobs have not all been inspected and no workflow was rerun.
- Enumerated all non-PR branches.
- Performed fresh-clone builds or the documented full test suites.
- Inspected current master source for every finding in #29.
- Revalidated the current default branches of SEM, Windows/Linux Runner, smark-mcp, Artifact Service and LMMS.
- Inspected the live full-dev environment, database, deployed image tags or real end-to-end flows.
- Mapped all approved product requirements and S01–S05 UX flows to code.

Do not use this report to claim production readiness, release readiness, security approval or completed acceptance. Update it only with traceable evidence and preserve unresolved items as Unknown until verified.

## 13. Change history

- 2026-12-06: Initial GitHub / documentation / selected PR and CI discovery. Added DEV-TASK-001. No business code, schema, migration, runtime, deployment or existing PR state changed.


## 14. Associated project registration

At the user's direction, DEV-GOAL-001 now registers five managed projects under `docs/dev/projects/`:

- SEM → `luqizheng/smark-sem`
- Runner → `luqizheng/smark-window-runner` and `luqizheng/smark-linux-runner` (one managed project, two platform repositories)
- Artifact → `luqizheng/smark-artifact-service`
- LMMS → `luqizheng/lmms`
- MCP → `luqizheng/smark-mcp`

MCP is a first-class managed project in this development-management registry, not merely a shared dependency. GitHub repository metadata was queried on 2026-12-07: all six repositories exist and use `main` as default branch. Visibility observed: SEM, Artifact Service and LMMS are public; both Runner repositories and smark-mcp are private. This verifies repository identity/default branch/visibility only, not code compatibility, CI health, release version or deployed integration.

Files added: `docs/dev/projects/README.md`, `sem.md`, `runner.md`, `artifact.md`, `lmms.md`, `mcp.md`. The DEV-TASK-001 scope now explicitly includes these associated projects. No external project repository was modified.


## 15. Five linked-project discovery pass (2026-12-07)

At the user's direction, the development-management registry now tracks five managed Projects across six repositories: SEM, Runner (Windows + Linux), Artifact, LMMS and MCP. Five read-only discovery Tasks were created:

- DEV-TASK-002 — SEM integration discovery
- DEV-TASK-003 — Windows / Linux Runner integration discovery
- DEV-TASK-004 — Artifact integration and delivery-chain discovery
- DEV-TASK-005 — LMMS SDK/service integration discovery
- DEV-TASK-006 — MCP integration, security and result-delivery discovery

Initial GitHub Open PR inventory across linked repositories:
- SEM: 9 Open PRs, all Draft.
- Windows Runner: 0 Open PRs returned.
- Linux Runner: 0 Open PRs returned.
- Artifact Service: 2 Open PRs, both Draft.
- LMMS: 0 Open PRs returned.
- smark-mcp: 6 Open PRs, all Draft.

This is a point-in-time PR search, not a complete branch inventory or code review.

### 15.1 Initial cross-repository facts

- SEM README states architecture migration is in progress and does not declare a production implementation complete. It describes Platform↔SEM versioned HTTP/HTTPS and defers WSS to SEM 2.0 evaluation.
- Windows Runner README reports REWRITE-01 complete with 232 tests, but its plan still describes WSS in Phase 4 and gates SEM enrollment/runtime and AI-PM delegated-grant integration. The WSS plan conflicts with SEM's current HTTP/HTTPS direction.
- Linux Runner README says the standalone process core is not production-ready by itself. Its plan keeps identity client paused during protocol review and dispatch blocked on a separate execution protocol; cgroup/systemd containment and recovery remain important gates.
- Artifact README describes immutable Artifact metadata/versioning with file bodies owned by LMMS File Service / RustFS. Its plan records an internal release path and warns that a v* tag workflow may publish GHCR images and mutable latest. Two Draft PRs are open.
- AI-PM Cargo.toml declares cognivance-artifact-client 0.1, cognivance-sem-sdk/protocol 0.1 and three digua_* dependencies at 1.9.0 from the internal Kellnr registry. This is manifest evidence, not proof of lockfile resolution, registry availability or deployed version.
- LMMS ai-context snapshot is dated 2026-10-30, while AI-PM plan.md records 1.9.0 integration and some SDK/deployment steps still pending. LMMS current release/registry/deployed version needs separate verification.
- smark-mcp README says no implementation code exists and the repository currently contains a V1.0 architecture design set. Its roadmap says phases are proposals and not authorized to start; Phase 3 depends on AI-PM G-1/G-2 and Phase 4 on G-4. The roadmap preserves coexistence with AI-PM /mcp during migration.

### 15.2 Cross-project priority

The highest-priority integration dependency is SEM ↔ Runner: the protocol direction must be reconciled before either Runner client is implemented, and exactly-one-executor semantics must be proven across legacy AI-PM Runner and SEM-managed execution.

The next gate is MCP upstream readiness and security: G-1/G-2/G-4 APIs, human-only confirmation, authenticated identity attribution and Run-bound authorization must be verified before any MCP implementation phase is authorized.

Artifact/LMMS investigation should then trace the full Artifact → File Service → Task Delivery → Review → human Acceptance path and reconcile manifest, Cargo.lock, registry and deployed versions.

See [linked-projects-integration-landscape-2026-12-07](linked-projects-integration-landscape-2026-12-07.md) for the dependency map and initial blocker register.

### 15.3 Authorization boundary

All five project Tasks are DISCOVERY and read-only. No source code, migrations, deployment configuration or credentials were changed; no PR was merged or closed; no release/tag, package publish, image publish or deployment was triggered. The linked repositories remain unmodified.


## 16. Evidence index

The following links provide direct access to the GitHub objects underlying the PR inventory and the most important code-level observations. PR state and workflow results are point-in-time observations from the report date; re-query before acting.

### PR inventory

| PR | Topic | Direct evidence |
|---:|---|---|
| #37 | Self-managed development workflow | [PR #37](https://github.com/luqizheng/ai-pm/pull/37) |
| #36 | Product Function domain object | [PR #36](https://github.com/luqizheng/ai-pm/pull/36) |
| #29 | External Agent orchestration consolidation | [PR #29](https://github.com/luqizheng/ai-pm/pull/29) |
| #34 | PC Markdown template compatibility implementation | [PR #34](https://github.com/luqizheng/ai-pm/pull/34) |
| #33 | PC Markdown template first-class implementation | [PR #33](https://github.com/luqizheng/ai-pm/pull/33) |
| #32 | PC Markdown template readiness audit | [PR #32](https://github.com/luqizheng/ai-pm/pull/32) |
| #27 | REST proposal creator identity attribution | [PR #27](https://github.com/luqizheng/ai-pm/pull/27) |
| #25 | Conversation sharing and secret exclusion | [PR #25](https://github.com/luqizheng/ai-pm/pull/25) |
| #24 | Product-scoped Planner read scope/context assembly | [PR #24](https://github.com/luqizheng/ai-pm/pull/24) |
| #23 | Continuous Planner and task-level Agent collaboration | [PR #23](https://github.com/luqizheng/ai-pm/pull/23) |
| #26 | Retire in-repo Runner implementation | [PR #26](https://github.com/luqizheng/ai-pm/pull/26) |
| #22 | PDO readiness audit | [PR #22](https://github.com/luqizheng/ai-pm/pull/22) |
| #21 | PDO roadmap | [PR #21](https://github.com/luqizheng/ai-pm/pull/21) |

### Selected source and validation evidence

- SEM submit/claim behavior: [sem_dispatch.rs at the observed master baseline](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/crates/pm-application/src/run_dispatch/sem_dispatch.rs), [migration 0060](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/migrations/0060_sem_dispatch.sql), [sem_dispatch tests](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/crates/pm-application/tests/sem_dispatch.rs).
- Artifact and LMMS integration: [plan.md](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/plan.md), [Cargo.toml](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/Cargo.toml), [Cargo.lock](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/Cargo.lock).
- Authenticated principal / JWT integration: [auth.rs](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/apps/pm-api/src/auth.rs), [routes.rs](https://github.com/luqizheng/ai-pm/blob/07f8197bbd47608716669591f9dc2c56bd635efd/apps/pm-api/src/routes.rs).
- PR #34/#33 CI failures: [PR #34](https://github.com/luqizheng/ai-pm/pull/34), [PR #33](https://github.com/luqizheng/ai-pm/pull/33), [PR #27](https://github.com/luqizheng/ai-pm/pull/27), [PR #26](https://github.com/luqizheng/ai-pm/pull/26), [PR #24](https://github.com/luqizheng/ai-pm/pull/24). Workflow details and exact job conclusions must be re-queried before remediation; this index does not certify their current status.

A source link identifies the evidence location, not the conclusion by itself. All reported risks remain at the confidence level stated in the relevant section; in particular, the SEM submit/claim race is a candidate until reproduced deterministically.


## 2026-12-08 M0 evidence and risk-disposition refresh

This addendum supplements the 2026-12-06 initial discovery snapshot; it does not rewrite historical observations. The current seven-repository default-branch refs were re-read on 2026-12-08 and still resolve to the same SHAs recorded in the [M0 Capability Evidence Matrix](M0-capability-evidence-matrix-2026-12-08.md). The matrix now links material AI-PM domain claims and cross-repository claims to exact source files, test sources, PRs and workflow observations. Test source inspection is not a test execution result.

### Risk disposition

| Initial risk | 2026-12-08 evidence-backed disposition | Owning downstream area / remaining uncertainty |
|---|---|---|
| D-01 PR governance / integration graph | [M0 Baseline Refresh](M0-baseline-refresh-2026-12-08.md) reconciles selected Open/Draft PRs, exact heads, workflow results and review dispositions across seven implementation repositories. The seven default-branch refs were rechecked and unchanged. | M0 baseline is substantially established; a full non-PR branch/worktree inventory and final disposition of every open PR remain outside this snapshot. |
| D-02 PC Markdown-template conflict | AI-PM PR #33 and #34 remain competing/overlapping Draft proposals against an older base, with failed exact-head CI in the baseline refresh. Neither is accepted as main implementation. | M1 / PC governance: reconcile schema migration numbering, template contract and validation path before selecting an implementation. |
| D-03 CI health | Current evidence distinguishes mainline from Draft PR checks: AI-PM PR #48 PA-08 failed; SEM PR #28 exact-head R3 checks passed but remain Draft; Artifact PR #34 checks passed but remains Draft with COMMENTED review; Artifact main fmt failed; empty CI queries are not green. | M0 records the evidence. Root-cause remediation and CI portability work belong to owning repository Tasks/Milestones. |
| D-04 Execution authority / exactly-one-executor | SEM PR #28 R3 review and exact-head CI are positive branch evidence only. Both Runner main branches still lack Data Channel clients and host/daemon wiring. AI-PM → SEM → Runner → Harness → receipt/reconciliation E2E remains unproven. | M2/M3/M4. The AI-PM submit/claim race candidate remains a separate deterministic test/reconciliation item; do not certify exactly-one-executor yet. |
| D-05 MCP authorization / human-only approval | AI-PM master registers 26 tools. The current cpk channel requires PM_MCP_READ plus mapped per-tool permissions; human JWT uses activation/membership checks. The source inventory classifies two MCP confirm/veto tools as human-only exposure defects; trusted REST/UI remains the intended formal approval path. | M1/M6: remove the defect from any gateway catalog and prove tool-level permission, audit attribution and human-only boundaries. SMARK-MCP is still design plus a Draft shell, not a migrated gateway. |
| D-06 Delegated execution grant | AI-PM Artifact signer currently performs RS256 signing without a durable issuance/revocation ledger binding delegation ID to JTI/expiry. DEV-TASK-020 owns the design gap; no production ledger is claimed. | M5/M8: design, authorize and implement persistent issuance/revocation only under a separately approved Task. |
| D-07 Delivery / provenance | Artifact Service main has immutable version and API/worker foundations; AI-PM has Artifact adapters and Delivery/Review read models. Artifact readiness, Task delivery, review verdict and human acceptance are separate facts; the complete business chain is not proven. | M5: non-Git delivery, delegation lifecycle, artifact-to-delivery provenance and human acceptance E2E remain. |
| D-08 Planner / AI Collaboration | Task Plan decomposition and conversation/context/envelope source/test paths exist. The conversation reply producer is default-off; generic free-text-to-card conversion and provider-enabled end-to-end conversation execution are not established. | M1: prove bounded context, permissions, producer flag and outcome-driven replanning in a real environment. |
| D-09 Runtime / deployment | Source configuration references do not prove deployed images or services. AI-PM full-dev Compose allows internal HTTP for JWKS/File Service when ARTIFACT_ALLOW_INTERNAL_HTTP=true; this is not TLS. | M8: registry image presence, target-host deployment, TLS/network posture, migrations and live user journeys remain Unknown pending authorized runtime evidence. |
| D-10 LMMS version alignment | LMMS v1.9.0 source tag/changelog and AI-PM internal Kellnr lock resolution are evidenced. GitHub Release v1.9.0 object and deployed service/image version remain unverified. | M5/M8: reconcile source tag, registry package, Harbor image and runtime inventory without reading secret values. |
| D-11 Cognition / retrieval authority | KB, PC and ProjC are distinct; core project-scoped lifecycle paths exist. Unified retrieval is partial, KB retrieval path is incomplete in the audited V1 path, vector/embedding remains gated, and Runner-origin evidence ingestion is not implemented. | M7: complete evidence ingestion and retrieval integration only through their domain authority and human publication gates. |
| D-12 UI scenario coverage | S01–S05 routes/views and selected E2E/component tests are mapped; S04 command wiring, S05 real Runner E2E and some MCP delivery-result paths remain gaps. | M1/M5/M6: close scenario-level UX and real integration tests separately from backend source existence. |


### AI Collaboration / context source trace

- [Conversation reply worker](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/ai-pm-worker/src/main.rs#L335-L360) is spawned only when `AI_PM_CONVERSATION_REPLY=on`; the switch defaults off in [ConversationReplyMode](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-ai/src/conversation_reply.rs#L27-L77).
- [Automated P0 setup](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/e2e/p0/global-setup.ts#L135-L165) starts the worker with the reply switch on and uses a deterministic mock LLM; this proves the test path, not a real external provider.
- [Real DeepSeek test](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-ai/src/conversation_reply.rs#L1073-L1100) is ignored by default and requires operator-injected `DEEPSEEK_API_KEY`. Separately, the [2026-11-24 business acceptance report](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/acceptance/v1.0-business/FINAL-REPORT.md) and [project-creation evidence](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/acceptance/v1.0-business/01-project-creation.md#L30-L53) document a historical real full-dev DeepSeek conversation after operator configured the three worker/router switches, Provider and model catalog/policy via product API. This is historical acceptance evidence, not current runtime proof and not default-on behavior.
- [AssistantReadinessBanner](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/components/shell/AssistantReadinessBanner.vue#L1-L55) reads [`/ai-readiness`](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/api/llm.ts#L330-L340) and reports missing Provider, catalog model, team-wide authorization and general policy. Its own source comment explicitly says it cannot observe the deployment worker switch; `ready=true` is not proof that a reply loop is running.
- [AssistantView tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/views/project/assistant/AssistantView.test.ts#L1093-L1116) cover readiness banner states; other tests cover message polling, send failure, retry and response-card writeback.
- [ContextPanel](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/components/shell/ContextPanel.vue#L126-L176) has Context/Sources/Results/Actions plus the V0-8 Graph tab; [ContextPanel tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/components/shell/ContextPanel.test.ts#L158-L275) cover five tabs, History, authoritative Actions and context-item read display. Graph is an explicit V0-8 additive tab, not an accidental fifth tab.
- Backend [context-item routes](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/src/ai_context_items.rs#L30-L50) support POST attach, DELETE detach and PATCH lifecycle. [Application logic](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/crates/pm-application/src/ai_context_items.rs#L720-L825) requires a human for Pending→Active; [backend tests](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/apps/pm-api/tests/context_items.rs#L156-L497) cover attach, lifecycle/human gate, soft remove and cross-owner 404.
- Frontend [contextItems.ts](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/api/contextItems.ts) exposes GET list/interactions/candidates only; no POST/DELETE/PATCH mutation wrappers or UI call sites were found. [AiConversationComposer](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/ai-frontend/src/components/ui/ai-interaction/conversation/AiConversationComposer.vue#L1-L90) explicitly labels its paperclip as a placeholder with no actual upload.

### M0 discovery status

The [M0 Capability Evidence Matrix](M0-capability-evidence-matrix-2026-12-08.md) is an initial consolidated evidence map, not a final acceptance record. It explicitly records:
- exact default-branch SHAs and selected exact-head PR/CI evidence;
- source and test file paths for AI-PM domains and external integration boundaries;
- Draft/branch-only work separately from default-branch implementation;
- unexecuted test sources, absent CI results, and unknown deployment/runtime facts;
- remaining AI Collaboration permission/runtime, Work Item/read-model UI, SMARK-MCP upstream API parity, Runner real-host E2E and independent review gaps.

The discovery Task remains Active. It should not be closed until its acceptance criteria are reviewed against this addendum, the capability matrix and the current PR inventory. No implementation, PR lifecycle, permission, release, deployment, Task status or Milestone status was changed by this addendum.


## 2026-12-08 M0 evidence and risk-disposition refresh

This addendum supplements the 2026-12-06 initial discovery snapshot; it does not rewrite historical observations. The current seven-repository default-branch refs were re-read on 2026-12-08 and still resolve to the SHAs recorded in the [M0 Capability Evidence Matrix](M0-capability-evidence-matrix-2026-12-08.md). The matrix links material claims to exact source files, test sources, PRs and workflow observations. Source-test inspection is not test execution.

### Risk disposition

| Risk | Domain | 2026-12-08 evidence-backed disposition | Owning downstream area / remaining uncertainty |
|---|---|---|---|
| D-01 | PR governance / integration graph | [M0 Baseline Refresh](M0-baseline-refresh-2026-12-08.md) reconciles selected Open/Draft PRs, exact heads, workflow results and review dispositions across seven implementation repositories. Default-branch anchors were rechecked. | M0 baseline is substantially established; full non-PR branch/worktree inventory and final disposition of every open PR remain outside this snapshot. |
| D-02 | PC Markdown-template conflict | AI-PM PR #33 and #34 remain competing/overlapping Draft proposals against an older base, with failed exact-head CI in the baseline refresh. Neither is accepted as main implementation. | M1 / PC governance: reconcile schema migration numbering, template contract and validation path before selecting an implementation. |
| D-03 | CI health | Evidence distinguishes mainline from Draft PR checks: AI-PM PR #48 PA-08 failed; SEM PR #28 exact-head R3 checks passed but remain Draft; Artifact PR #34 exact-head CI passed but remains Draft with COMMENTED-only reviews; Artifact main fmt failed; empty CI queries are not green. | M0 records the evidence. Root-cause remediation and CI portability work belong to owning repository Tasks/Milestones. |
| D-04 | Execution authority / exactly-one-executor | SEM PR #28 R3 review and exact-head CI are positive branch evidence only. Both Runner main branches still lack Data Channel clients and host/daemon wiring. AI-PM → SEM → Runner → Harness → receipt/reconciliation E2E remains unproven. | M2/M3/M4. The AI-PM submit/claim race candidate remains a separate deterministic test/reconciliation item; do not certify exactly-one-executor yet. |
| D-05 | MCP authorization / human-only approval | AI-PM master registers 26 tools. The current cpk_ channel requires PM_MCP_READ plus 12 mapped per-tool permissions; human JWT uses activation/membership checks. Two MCP confirm/veto tools remain human-only exposure defects; direct document write is not propose-first. | M1/M6: review eight mutating tools without extra cpk_ per-tool mappings; exclude confirm/veto and direct write from SMARK-MCP; prove audit attribution and result return. |
| D-06 | Delegated execution grant | AI-PM Artifact signer currently performs RS256 signing without a durable issuance/revocation ledger binding delegation ID to JTI/expiry. DEV-TASK-020 owns the design gap; no production ledger is claimed. | M5/M8: design, authorize and implement persistent issuance/revocation only under a separately approved Task. |
| D-07 | Delivery / provenance | Artifact Service main has immutable version and API/worker foundations; AI-PM has Artifact adapters and Delivery/Review read models. Artifact readiness, Task delivery, review verdict and human acceptance are separate facts; the complete business chain is not proven. | M5: non-Git delivery, delegation lifecycle, artifact-to-delivery provenance and human acceptance E2E remain. |
| D-08 | Planner / AI Collaboration | The reply producer is wired in ai-pm-worker and intentionally default-off. Automated P0 E2E starts it with a mock LLM; a 2026-11-24 business acceptance report documents a historical full-dev DeepSeek run after operator enabled worker flags and configured Provider/model policy. Current deployed worker flag/provider state remains Unknown. The readiness banner checks four DB model conditions but cannot observe the worker flag. Context panel tests cover tabs/History/Actions, but context-item mutation UI is absent (D-14). | M1/M8: preserve default-off cost gate; expose worker-loop readiness honestly, verify current deployment only under authorized runtime evidence, and complete context attach/detach/lifecycle UI and permissions. |
| D-09 | Runtime / deployment | Source configuration references do not prove deployed images or services. AI-PM full-dev Compose allows internal HTTP for JWKS/File Service when ARTIFACT_ALLOW_INTERNAL_HTTP=true; this is not TLS. | M8: registry image presence, target-host deployment, TLS/network posture, migrations and live user journeys remain Unknown pending authorized runtime evidence. |
| D-10 | LMMS version alignment | LMMS v1.9.0 source tag/changelog and AI-PM internal Kellnr lock resolution are evidenced. Current AI-PM manifest/lock/config resolves Digua 1.9.0 from internal Kellnr, while adjacent Cargo.toml/PA08-01 prose still claims public crates.io 1.7.0 and no Kellnr. | M5/M8: reconcile stale build documentation; GitHub Release v1.9.0 object, actual registry availability and deployed image/runtime version remain unverified. |
| D-11 | Cognition / retrieval authority | KB, PC and ProjC are distinct; core project-scoped lifecycle paths exist. Unified retrieval is partial, KB retrieval path is incomplete in the audited V1 path, vector/embedding remains gated, and Runner-origin evidence ingestion is not implemented. | M7: complete evidence ingestion and retrieval integration only through domain authority and human publication gates. |
| D-12 | UI scenario coverage / readiness handoff | S01–S05 routes/views and selected tests are mapped. The A–F Execution Readiness page reads the real readiness endpoint and renders six checks, but AI recommendations are explicitly unavailable and its handoff card reports unavailable; no S04 handoff write API is wired. The separate PlanningView has a real human-gated mark-ready action, which is not the S04 handoff. | M1/M5: implement/accept readiness remediation and S04→S05 handoff separately from mark-ready; complete provider-enabled AI Collaboration and scenario-level E2E. |
| D-13 | Task dependency removal contract | Backend DELETE requires a non-empty `?reason=` and records an audit reason. The shared frontend `removeTaskDependency` API and both UI call sites omit the reason, so the current backlog and task-detail removal actions receive HTTP 400. Backend DB tests include `?reason=test-cleanup`; frontend tests do not cover dependency add/remove. | M1 candidate fix: collect a human reason in both removal flows, pass it through the API client, add UI regression tests and retain backend audit/authorization checks. No code was changed by this discovery. |
| D-14 | AI Collaboration context management | Backend exposes context-item attach/remove/lifecycle APIs and tests; frontend `contextItems.ts` implements only GET list/interactions/candidates, ContextPanel only renders current/attached/available read views, and no frontend call site for candidate selection or mutation was found. Composer paperclip is explicitly a placeholder with no upload/action. Pending→Active is correctly human-gated server-side. | M1 candidate: decide and implement Add Context selection, attach/detach and lifecycle controls with UI tests, or explicitly scope V1 to read-only context. Do not mistake backend API tests for a complete UI capability. |
| D-15 | Artifact Service readiness reporting | `main.rs` obtains `(storage, storage_mode)` from `storage_from_config`, but passes only `storage` to `app_state_with_storage`; that constructor hardcodes `storage_mode="file_service_adapter"`. `/v1/ready` reports `state.storage_mode`. Therefore missing File Service configuration or adapter-construction failure correctly installs `ProtocolBlockedStorage` (Version writes remain 503) but readiness falsely reports `file_service_adapter`. Startup log uses the local correct `storage_mode`, so log and readiness can disagree. | M1 candidate P1: pass the computed storage mode into AppState and add readiness tests for configured adapter, missing config (`protocol_blocked_p0`) and invalid adapter config (`protocol_blocked_config_invalid`). Do not treat `/v1/ready` as evidence that File Service is connected until fixed. |

### Artifact Service / Grant / version source trace

- Artifact main inspected at `972fd726c57ce314221af6f554cd957a37169ef0`. The API obtains tenant scope from the verified delegation token and project scope from `X-Project-Id`; the SQL repository predicates artifact/version/job reads and writes on tenant + project. Integration tests cover cross-project and cross-tenant denial / non-disclosure (`tests/tests/artifact_flow.rs`, `delegation_security.rs`, `generation_api.rs`).
- All nine Artifact write operations call `enforce_write_binding` after `Delegation::require` and before side effects. The service recomputes the v1 fingerprint from method + instantiated path + caller + parsed original body. `artifact_id` is checked when present; `operation_id` is only checked for the contract-frozen generation cancel grammar. The source explicitly preserves D1 (other operation-id grammars unresolved) and D4 (missing artifact_id claim is not rejected). See [operation binding](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/crates/artifact-application/src/service/operation_binding.rs) and [route/idempotency matrix](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/docs/security/WP-LMMS-DELEGATION-04/ROUTE-IDEMPOTENCY-MATRIX.md).
- Artifact creation has three distinct retry modes: `artifact_key` durable identity, `Idempotency-Key` + request hash replay, or unkeyed/no-key direct insert (explicitly non-idempotent and can create duplicates on retry). Generation Job creation resolves by scoped `caller_request_id` and optional idempotency key. Version-session creation is not shown as an idempotent create; duplicate commit returns 409 because READY is terminal. Do not flatten these into one universal retry guarantee.
- Version commit checks the pending session's declared SHA-256 against a fresh object inspection, rejects empty objects, calls `copy_or_finalize_object`, then commits output metadata and Pending→Ready in a DB transaction. The current LMMS adapter's finalize is documented as a no-op because File Service has no finalize protocol. Integration tests cover full upload→commit→set-current, hash mismatch, duplicate commit and storage-unavailable behavior. A full distributed transaction / orphan-compensation guarantee across object storage and PostgreSQL is not established.
- Revocation is intentionally a separate V11 / DEV-TASK-020 blocker, not silently solved by V10. The Artifact source defines a fail-closed revocation port but WP-LMMS-DELEGATION-04 explicitly excludes wiring it; do not claim online jti revocation is active. The production verifier can be configured to trust AI-PM JWKS, while default empty issuer configuration remains deny-all.
- **D-15 readiness mismatch:** `main.rs` computes the real storage mode, but `app_state_with_storage` discards it and hardcodes `file_service_adapter`; `/v1/ready` returns that AppState value. The storage adapter itself remains correctly fail-closed when missing/invalid configuration, but readiness can lie. See [main.rs](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/apps/artifact-api/src/main.rs#L44-L49), [state.rs](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/apps/artifact-api/src/state.rs#L75-L150) and [ready route](https://github.com/luqizheng/smark-artifact-service/blob/972fd726c57ce314221af6f554cd957a37169ef0/apps/artifact-api/src/routes/mod.rs#L75-L94).

### Work Item / dependency / readiness source trace

- Project dependency graph is a read-only projection from `GET /v1/pm/projects/{project_id}/dependency-graph`; the graph view loads, validates and navigates but does not itself add/remove edges.
- Per-task dependency CRUD is wired in Task Backlog and Task Detail. Backend routes require project visibility, write audit actor records, and application tests cover cycle, cross-project, ready-task and idempotent-delete constraints. The DELETE reason mismatch in D-13 is a concrete frontend/backend contract defect.
- A–F Execution Readiness uses `GET /v1/pm/projects/{project_id}/execution-readiness`; frontend tests assert all six sections and blocked/ready rendering. The current view does not submit a handoff and explicitly renders handoff-unavailable. The separate Collaboration PlanningView calls the human-gated `POST /v1/pm/projects/{project_id}/tasks/mark-ready` endpoint and has a frontend test for that action.
- The dependency-removal UI is not considered accepted merely because backend integration tests pass; frontend request construction and interaction tests must cover the required reason.

### M0 discovery status

The [M0 Capability Evidence Matrix](M0-capability-evidence-matrix-2026-12-08.md) and follow-up DEV-TASK-004/005/006 reports now contain the source-level maps and risk dispositions above. DEV-TASK-001 remains Active until a focused evidence-completeness review reconciles all risk rows with source/PR/test evidence and identifies the downstream owner for D-13. No implementation, Task status or Milestone status was changed by this addendum.
