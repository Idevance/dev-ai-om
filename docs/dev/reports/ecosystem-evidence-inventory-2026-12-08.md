# DEV-GOAL-001 — Ecosystem Evidence Inventory and Baseline Refresh

- Observation date: 2026-12-08
- Status: **Evidence inventory refreshed; historical reconstruction and independent verification remain open**
- Scope: AI-PM, SMARK-SEM, Artifact Service, Linux Runner, Windows Runner, SMARK-MCP and LMMS
- Related tasks: DEV-TASK-001 through DEV-TASK-006; DEV-TASK-018
- Governance baseline: `dev-ai-om/main @ db85fc8ba2fb74b36978acb4a458892a1c36a5f2`
- Method: GitHub default-branch refs, open PR metadata and exact-head check runs; existing task/report reconciliation. No source, branch, PR, deployment or runtime state was changed.

## 1. Executive result

The prior 2026-12-07 cross-repository audit remains aligned with all seven repositories' current default-branch HEADs observed on 2026-12-08. No default-branch SHA movement was observed in the 2026-12-08 refresh. A final branch-ref recheck at 09:15 +08 on 2026-12-08 again returned the same seven SHAs.

This does **not** mean the ecosystem is unchanged: open Draft PRs have moved or expanded, including AI-PM PR #48, SEM PR #28/#35 and Artifact Service PR #34. Their branch/CI evidence must remain separate from default-branch capability status.

The existing discovery structure is sufficient; do not create duplicate ecosystem discovery Tasks:
- DEV-TASK-001 — AI-PM current state and gaps.
- DEV-TASK-002 — SEM integration.
- DEV-TASK-003 — Windows/Linux Runner integration.
- DEV-TASK-004 — Artifact integration and delivery chain.
- DEV-TASK-005 — LMMS SDK/service integration.
- DEV-TASK-006 — MCP integration, security and result delivery.
- DEV-TASK-018 — AI-PM capability documentation and cross-repository audit tranches.

The major remaining gap is **historical reconstruction**: current default-branch snapshots and existing reports do not yet provide a single, evidence-linked chronology of how the pre-`dev-ai-om` implementation evolved across all seven repositories. This is required before the ecosystem baseline can be called V1.0 complete.

## 2. Current default-branch baseline

| Repository | Default branch | Exact observed HEAD | Main check-runs observed |
|---|---|---|---|
| `luqizheng/ai-pm` | `master` | `c966f7ca421691e0676ccd965f38b81b46a35fa5` | 0 check-runs returned; no CI pass claimed |
| `luqizheng/smark-sem` | `main` | `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` | 2 Rust checks succeeded |
| `luqizheng/smark-artifact-service` | `main` | `972fd726c57ce314221af6f554cd957a37169ef0` | Docker, build/test/clippy succeeded; fmt failed |
| `luqizheng/smark-linux-runner` | `main` | `0e135683adf4744a845b8d80a33857c07287e264` | 1 Linux check succeeded |
| `luqizheng/smark-window-runner` | `main` | `1203a07472177485f56e3d086225e2fc8f06b460` | 0 check-runs returned; no CI pass claimed |
| `luqizheng/smark-mcp` | `main` | `4343c87d5008f749d8bb6e38d16f67862f226a40` | 0 check-runs returned; no CI pass claimed |
| `luqizheng/lmms` | `main` | `5bfb5ada154feba07b3cd55aba4e191e56e7e508` | 10 checks succeeded |

These are exact refs observed from GitHub's branch endpoint. A zero-check result means no check runs were returned for that SHA, not that the repository passed CI. Check conclusions apply only to the named commit and workflow scope.

## 3. Open PR inventory (2026-12-08 observation)

All open PRs returned in this inventory were Draft.

| Repository | Open Draft PRs | Notable current branch evidence |
|---|---:|---|
| AI-PM | 13 | #48 trusted-human/tool-permission fix; head `312618729a` |
| SMARK-SEM | 10 | #28 Data Channel R2 head `1e29520cfd`; #35 revoke/re-enrollment head `f774051066` |
| Artifact Service | 3 | #34 public distribution/release migration head `f87e0eddd1`; #33 worker heartbeat fix head `cbd1738d42` |
| Linux Runner | 0 | No open PR returned |
| Windows Runner | 0 | No open PR returned |
| SMARK-MCP | 1 | #10 Gateway Shell head `b240a2347d` |
| LMMS | 0 | No open PR returned |
| **Total** | **27** | Point-in-time open PR inventory, not an approval or implementation count |

PR titles and heads are recorded as inventory, not as a statement that the PR changes are correct or accepted. The absence of an open PR does not prove the absence of non-PR branches or local work.

## 4. Selected exact-head CI observations

| Repository / PR | Head | Observed result | Interpretation |
|---|---|---|---|
| AI-PM #48 | `312618729a` | 5 checks: 4 failed, 1 skipped; one registry-portability assertion and three Kellnr registry fetch/network failures | Draft PR is not green. Logs show the public-registry check expects crates.io while locked digua_* dependencies resolve from private Kellnr; Windows mirror-lock, Linux doctest metadata and test archive jobs also fail because CI cannot reach 192.168.2.12:16444. These are registry/policy availability failures, not demonstrated assertion failures |
| AI-PM #26 | `86c0d3b7e7` | 7 checks: 6 failed, 1 skipped | Proposed Runner retirement is not green; do not treat the deletion as integrated or accepted |
| SMARK-SEM #28 | `1e29520cfd` | validate-contracts + 2 Rust checks succeeded; R3 independent source review PASS at this exact head | PR remains Draft/unmerged; protocol Owner decisions, wire-freeze and merge gates remain |
| SMARK-SEM #35 | `f774051066` | validate-contracts + 2 Rust checks succeeded | CI success only; PR remains Draft and review/Owner gates remain |
| Artifact Service #33 | `cbd1738d42` | fmt, build/test/clippy and Docker/compose succeeded | CI success for this exact head; does not establish merge or integration |
| Artifact Service #34 | `f87e0eddd1` | 3/3 exact-head checks succeeded: fmt, PostgreSQL 16 build/test/clippy, Docker/Compose (2026-12-08 00:11–00:15Z) | CI green on this Draft head; independent review and external release gates remain open |
| SMARK-MCP #10 | `b240a2347d` | 2 Rust checks succeeded | Shell CI only; no MCP transport, auth, upstream adapter or business-tool acceptance implied |

Do not infer a PR's overall merge readiness from selected successful jobs. Preserve Draft state, independent review and explicit Owner gates.


- **AI-PM PR #48 failure-log sample:** the exact-head workflow run `47831850029` was inspected. `public-registry-build` fails because its script requires the `digua_*` packages to resolve from crates.io while the lockfile uses the internal Kellnr registry. Windows mirror-lock, Linux doctest metadata and Linux test-archive jobs fail after repeated connection/transfer timeouts to `192.168.2.12:16444`. No test assertion failure was established by these sampled logs. This classifies the observed failures as registry portability/configuration and CI network reachability issues; it does not make the PR green or waive the failed checks.


- **AI-PM PR #26 failure-log sample:** the exact-head workflow run `47342814593` / `47342814615` was sampled. Unit, integration and Linux test-archive jobs show repeated inability to fetch `cognivance-artifact-client` from internal Kellnr (`192.168.2.12:16444`); the public-registry job also fails its registry-source assertion. This sample does not establish a code assertion failure, but the full set of six failed checks is still unresolved and PR #26 remains unaccepted.


- **Artifact Service PR #34 follow-up:** the exact head `f87e0eddd1` completed all three checks successfully after the initial inventory query: fmt, PostgreSQL 16 build/test/clippy and Docker/compose. PR #34 remains Open/Draft; CI green does not imply merge, release or deployment acceptance.

## 5. Existing evidence already available

The following reports are present and should be treated as the existing audit corpus, not recreated:

- `docs/capabilities/audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md` — KB, PC, ProjC and Retrieval.
- `docs/capabilities/audits/REQUIREMENTS-DESIGN-PLANNING-CURRENT-STATE-2026-12-07.md` — Requirements, Findings, Design, ADR, Task Plan and Work Items.
- `docs/capabilities/audits/AI-COLLABORATION-RUN-EXECUTION-CURRENT-STATE-2026-12-07.md` — conversation/context, envelopes, Run and execution.
- `docs/capabilities/audits/MCP-SECURITY-AND-SMARK-MCP-STATUS-2026-12-07.md` — embedded MCP security and gateway migration.
- `docs/capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md` — SEM, Artifact, Runner and LMMS integration.
- `docs/capabilities/audits/S01-S05-FRONTEND-E2E-TRACEABILITY-2026-12-07.md` — frontend scenarios and E2E boundaries.
- `docs/dev/reports/linked-projects-integration-landscape-2026-12-07.md` — initial dependency landscape.
- DEV-TASK-001 through DEV-TASK-006 — discovery contracts and execution notes.

Important task-register reconciliation:
- DEV-TASK-004/005/006 now link to their existing domain audit reports and the 2026-12-08 evidence refresh. All three remain Active: Artifact/LMMS require independent review plus authoritative registry/runtime evidence; MCP requires current source-inventory refresh, upstream API gap closure and result-delivery/Acceptance validation.
- DEV-TASK-002/003 retain explicit open protocol, host integration and real E2E gates; their audit reports do not close those gates.
- DEV-TASK-018 remains In progress and its own acceptance criteria require independent review and reproducibility. It is not complete merely because the tranche reports exist.

## 6. Cross-repository implementation baseline

The following is a summary of the existing source-level audit. Status applies only to the named capability slice.

| Area | Current status | Verified slice | Main unresolved boundary |
|---|---|---|---|
| AI-PM management/product core | Mixed: core domains implemented; integrated UX/runtime partial | Requirements, Design/ADR, Task Plan, Work Item, conversation/context and Run control-plane paths exist in source | Feature-flagged reply generation, S04 command wiring, real Runner execution and final acceptance; standalone `apps/ai-pm-runner` still exists on main |
| KB | PARTIALLY_IMPLEMENTED | Human-gated document publication and indexing; Memory lifecycle paths | Document-to-Memory extraction not wired; Document/Memory remain project-bound; retrieval path gaps |
| PC | IMPLEMENTED (core, project-scoped) | Structured objects and governed revision/proposal/approval/publication paths | Product-wide shared authority is not established |
| ProjC | IMPLEMENTED (core, project-scoped) | Repository/tech-stack/module analysis and formalization paths | Relationship authoring path and revision immutability gap recorded; recheck before relying |
| AI-PM ↔ SEM | PARTIALLY_IMPLEMENTED | SDK consumer, submit/sync/release control-plane wiring | SEM Runner Data Channel remains PR-only; no proven real Runner/Harness E2E; legacy `ai-pm-runner` fallback remains on main and its retirement PR #26 is Draft with failed checks |
| SEM service | PARTIALLY_IMPLEMENTED | Signed Platform API, Inbox idempotency, Runner identity service | Data Channel V1 and complete bilateral execution path not merged |
| Windows/Linux Runner | PARTIALLY_IMPLEMENTED | Local process supervision foundations exist on both OSes | Identity/Data Channel client and host/daemon integration are not established on default branches |
| Artifact | PARTIALLY_IMPLEMENTED | API/worker, immutable versions, SDK and AI-PM adapter integration | Durable delegation issuance/revocation ledger and full delivery-review-human acceptance trace |
| LMMS | IMPLEMENTED at SDK/dependency integration slice | AI-PM lockfile resolves LMMS crates 1.9.0 from internal Kellnr; SDK surfaces used | Registry and GitHub release/deployed versions differ in evidence; live service compatibility not proven |
| AI-PM embedded MCP | IMPLEMENTED at embedded server/tool/auth slice | Stateless Streamable HTTP, 26 tools, distinct human JWT and Runner Client Registry channels | Per-tool/human-only approval negative tests and broader security review |
| SMARK-MCP gateway | DESIGNED / PARTIALLY_IMPLEMENTED shell only | Architecture plus PR #10 health/readiness shell proposal | No usable MCP gateway, auth edge, upstream adapter or business tools on main |

The detailed audit reports remain the authority for source paths, migrations, tests and qualification. This table must not be used as a replacement for those references.

## 7. Historical reconstruction gap

The current reports are primarily point-in-time implementation and integration audits. They do not yet provide a complete chronology of the work that predates the creation of `dev-ai-om`.

The next historical pass must:
1. Retrieve commit histories and tags/releases for each of the seven repositories, not only their current default-branch snapshots.
2. Identify the earliest architecture/product baselines and major implementation phases in AI-PM, SEM, Artifact, Runner and LMMS.
3. Reconcile historical plans and decisions against current source without rewriting historical intent.
4. Trace major cross-repository dependencies and version transitions (SDK/protocol versions, registry packages, Runner identity and Data Channel, Artifact/File Service).
5. Preserve merged PR/commit evidence separately from unmerged Draft branches and historical self-reported test results.
6. Record known deployment/preview environments only where there is direct operational evidence; otherwise mark runtime state UNKNOWN.
7. Build a chronology and capability lineage that can be independently reproduced from exact commit, path, PR, tag, release and workflow references.

Do not use the date `dev-ai-om` was created as the start of the product's history. The source repositories and their earlier documents/commits are the primary historical evidence.

### 7.1 Selected historical chronology

The following milestones are based on Git commit history and current repository documentation. They establish a defensible chronology, not a complete audit of every historical change.

#### AI-PM / original smark-pm platform

- **2026-10-29 — original platform workspace:** commit [`daed051c1c058d0537b31e11d284f12904a8e520`](https://github.com/luqizheng/ai-pm/commit/daed051c1c058d0537b31e11d284f12904a8e520) scaffolds the `ai-pm-platform` workspace and core schema migration. The same day's follow-up adds idempotent inbound event ingestion.
- **2026-11-07 — first in-repository Runner client:** [`12341626bf074678cf0f30b1fd658cc28f7c370e`](https://github.com/luqizheng/ai-pm/commit/12341626bf074678cf0f30b1fd658cc28f7c370e) adds `apps/ai-pm-runner` as an MCP self-claiming client and process adapter, with spawn/reap/terminate, heartbeat/lease handling, command polling and result submission through MCP. This is the historical origin of the standalone legacy Runner path, not the later Windows/Linux repositories.
- **2026-11-08 — Runner lifecycle hardening:** [`a978e27ab3325b6398a9348f80779f94071293aa`](https://github.com/luqizheng/ai-pm/commit/a978e27ab3325b6398a9348f80779f94071293aa) adds fail-fast credential checks, lease/heartbeat guards, backoff, generation-aware receipts, process identity, log redaction, profiles and workspace preparation. This demonstrates substantial pre-split Runner implementation existed inside AI-PM.
- **2026-11-22 — recovery/fencing work:** [`fadef0e99871801d2835fa129e90771a4f7623f`](https://github.com/luqizheng/ai-pm/commit/fadef0e99871801d2835fa129e90771a4f7623f) records fencing the old Runner before orphan cleanup and requiring recovery generation. This work is part of the legacy execution history and must be mapped to its successor semantics rather than discarded by repository split.
- **2026-12-03 — packaged Runner distribution:** [`38da0846287a50b92034ec4668de40c727469755`](https://github.com/luqizheng/ai-pm/commit/38da0846287a50b92034ec4668de40c727469755) adds prebuilt Runner distribution, AI-agent install guidance and onboarding UI. These distribution endpoints remain on AI-PM main even though PR #26 proposes removing the in-repo binary build and mounting external Runner artifacts.
- **2026-11-08 — migration consolidation:** [`0e1c2dbd97f8a47151892d0b4e5bc9fff6c96046`](https://github.com/luqizheng/ai-pm/commit/0e1c2dbd97f8a47151892d0b4e5bc9fff6c96046) squashes migrations 0001–0065 into `0001_baseline.sql`. This is an important schema-history boundary: later migration numbers restart and must not be mistaken for the original chronology.
- **2026-11-13 — documentation organization:** [`7996b4c23b`](https://github.com/luqizheng/ai-pm/commit/7996b4c23b) reorganizes `docs/` into topical and scenario structures. The current docs index reports a substantial prior corpus (architecture, audits, product scenarios, acceptance and runbooks); its counts are historical snapshot values, not current inventory.
- **2026-11-20 — PA-07 architecture baseline:** [`ecb1ce2ef74544a02c60bee6f872126a9e4bd7c5`](https://github.com/luqizheng/ai-pm/commit/ecb1ce2ef74544a02c60bee6f872126a9e4bd7c5) records the PA-07 V1.0 architecture baseline and implementation specification, including Task execution orchestration, dependency DAG, review/consultation states and fail-closed human-decision boundaries.
- **2026-11-21–25 — Artifact architecture and split preparation:** the AI-PM architecture decision index records ART-00 audit, ART-01 API/data-model contract and ART-02 verification work during this period. These are pre-`dev-ai-om` source-repository architecture records, not new work created by the development-management repository.
- **2026-11-29 — Cognivance rebrand:** [`fe6bf54e0315bff3213bdbf713da7f33a0cf8d56`](https://github.com/luqizheng/ai-pm/commit/fe6bf54e0315bff3213bdbf713da7f33a0cf8d56) changes the platform's user-visible brand. The current README explicitly says the repository was formerly named `smark-pm` and that repository identity/history/tags were retained. Therefore the old platform history belongs to the current `ai-pm` repository lineage.
- **2026-12-02 — four-repository preview integration:** [`9018b816bcabf01c08ac789f014cffb7e8a29b09`](https://github.com/luqizheng/ai-pm/commit/9018b816bcabf01c08ac789f014cffb7e8a29b09) records SEM and Artifact preview integration, JWKS/output proxy and full-dev Compose wiring.
- **2026-12-02 — LMMS 1.9.0 adoption:** [`0faba2c06b35759408e493399c09678ff9a1908a`](https://github.com/luqizheng/ai-pm/commit/0faba2c06b35759408e493399c09678ff9a1908a) records the integration changes for LMMS 1.9.0 and MCP permission decoupling.
- **2026-12-06–07 — development governance extraction:** the source history records the creation and subsequent move of `docs/dev/` governance to `dev-ai-om`; the source repository then archives legacy development-governance references and points to the new documentation authority. This is a governance-location change, not the start of AI-PM development.

#### LMMS platform services

- LMMS commit history sampled from the current default branch reaches back to at least **2026-07-01**; this predates the current AI-PM and standalone integration repositories.
- **2026-10-30 — server-only framework direction:** [`c846b5ee824a4a8b4b8d6fd765e96a9d126e7c5f`](https://github.com/luqizheng/lmms/commit/c846b5ee824a4a8b4b8d6fd765e96a9d126e7c5f) removes the embedded frontend/CMS-sync direction and consolidates the server-only framework and SDK distribution model.
- **2026-11-09 — Token Service bootstrap:** commit [`8e688213fe`](https://github.com/luqizheng/lmms/commit/8e688213fe) records persisted bootstrap-token and admin Web UI work.
- **2026-11-23 — internal registry distribution:** [`4e03172649`](https://github.com/luqizheng/lmms/commit/4e03172649) switches publish targets to internal registries for v1.8.1.
- **2026-12-02 — 1.9.0 release work:** [`3ea205994bfe2981c15f26433d45dd517faafb6a`](https://github.com/luqizheng/lmms/commit/3ea205994bfe2981c15f26433d45dd517faafb6a) records the v1.9.0 version, changelog and release notes. The GitHub Releases API queried in this refresh still listed v1.8.0 as the latest published Release object. Keep source tag/release notes, package registry publication and GitHub Release object as distinct evidence until reconciled.

#### Standalone execution and artifact services

- **2026-11-24 — Artifact Service repository bootstrap:** [`bf033fdacaa3ea35bfbcc905b53b8c6079ed0344`](https://github.com/luqizheng/smark-artifact-service/commit/bf033fdacaa3ea35bfbcc905b53b8c6079ed0344) records the independent Artifact Service skeleton. Its history then adds API/worker, SeeCode, immutable versions, file-service integration and SDK support.
- **2026-11-29 — Artifact SDK and branding convergence:** [`9678ae29057c919803196d95c6194c1507daf49e`](https://github.com/luqizheng/smark-artifact-service/commit/9678ae29057c919803196d95c6194c1507daf49e) records the DelegatingClient SDK rewrite; [`db30041937a3a65c7c2eb211c5b1c1765f478c4b`](https://github.com/luqizheng/smark-artifact-service/commit/db30041937a3a65c7c2eb211c5b1c1765f478c4b) merges the SDK work and internal publishing script.
- **2026-11-25 — SEM standalone repository bootstrap:** [`fdbc2c33ebf26f06dcdaa0f872f84ab1eb0184c3`](https://github.com/luqizheng/smark-sem/commit/fdbc2c33ebf26f06dcdaa0f872f84ab1eb0184c3) initializes the standalone SEM repository. By 2026-11-29, the repository history records the Rust SDK draft and the Runner identity enrollment V1 work; early December adds trust-anchor, migration-role and protocol hardening. Current main still separates the Platform API/identity slice from the unmerged Runner Data Channel PRs.
- **2026-12-03 — Runner repository split:** Linux Runner bootstrap [`82a15d8da42b6968922bfad332aded63c56dd106`](https://github.com/luqizheng/smark-linux-runner/commit/82a15d8da42b6968922bfad332aded63c56dd106) and Windows Runner bootstrap [`fc3a3aaab3976751ef1a828f7fcdecff97abfe41`](https://github.com/luqizheng/smark-window-runner/commit/fc3a3aaab3976751ef1a828f7fcdecff97abfe41) establish separate OS-specific repositories. Linux work centers on process core, cgroup/launch barriers and a minimal launcher. Windows history records a Rust-to-C#/.NET 10 WPF pivot [`5acd3e96909e9dace3b8f57c2146f1c54561ecc5`](https://github.com/luqizheng/smark-window-runner/commit/5acd3e96909e9dace3b8f57c2146f1c54561ecc5), followed by Supervisor, Job Object, journal and operator UI work. These local process capabilities are distinct from SEM enrollment/Data Channel integration.
- **2026-12-04 — SMARK-MCP repository bootstrap:** [`1c8f25f60ae69282914d91e6aa86309612726b5c`](https://github.com/luqizheng/smark-mcp/commit/1c8f25f60ae69282914d91e6aa86309612726b5c) initializes the dedicated gateway repository. Its V1 architecture set is consolidated, then frozen in [`320bc522d5e42088038a33df2fb4c1295f5aff78`](https://github.com/luqizheng/smark-mcp/commit/320bc522d5e42088038a33df2fb4c1295f5aff78) on 2026-12-05. The current main README says no gateway implementation code is present; PR #10's Draft shell must not be mistaken for a usable MCP gateway.

### 7.2 Legacy AI-PM Runner and retirement boundary

A source search on `ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5` confirms that the standalone `apps/ai-pm-runner` application is still present in the default branch. The current tree also contains its build/package/distribution surfaces, including `scripts/build-runners.sh`, the Windows cross-build stage in `Dockerfile`, and `apps/pm-api/src/runner_package.rs`.

The current `plan.md` explicitly describes the preview fallback:
- `AI_PM_RUN_DISPATCH=off` uses `ai-pm-runner` / MCP for real task execution during the preview.
- `AI_PM_RUN_DISPATCH=on` exercises AI-PM ↔ SEM submit/poll/release, while the plan notes that the then-current SEM service does not yet provide the Runner execution engine.

PR [AI-PM #26](https://github.com/luqizheng/ai-pm/pull/26), head [`86c0d3b7e70eced314ebe71afd84711f5b5badcb`](https://github.com/luqizheng/ai-pm/commit/86c0d3b7e70eced314ebe71afd84711f5b5badcb), proposes deleting the in-repo Runner application and its build/distribution integration after migration to the standalone Windows/Linux repositories. It remains Open/Draft. Its exact-head check run returned six failed checks and one skipped check. Therefore:
- The retirement is **PROPOSED / PR-only**, not a current default-branch fact.
- The claim that the standalone Runner implementation has been fully migrated and can safely be removed is not established by the PR title/body alone.
- The new Windows/Linux repositories have local Supervisor/process foundations, but their SEM identity/Data Channel client and host wiring are not proven on default branches by the current Runner audit.
- Until a separately accepted transition establishes one execution authority, do not assume the legacy AI-PM Runner and the SEM/Runner path are mutually exclusive or that either path has complete production E2E evidence.

This is a critical historical and integration boundary: distinguish the retired worker-local executor, the still-present standalone `ai-pm-runner` client/application, and the later standalone Windows/Linux Runner projects. They are not the same component.

### 7.3 Legacy Runner to standalone Runner successor map

Current repository documentation provides an explicit intended migration path, but the implementation evidence shows that the transition is incomplete:

| Layer | Historical / intended role | Current evidence | Transition status |
|---|---|---|---|
| AI-PM `apps/ai-pm-runner` | MCP self-claiming client, Agent process adapter, workspace prep, lease/heartbeat/recovery and result submission | Still present on AI-PM main; build and install/distribution surfaces remain; plan.md uses it when `AI_PM_RUN_DISPATCH=off` | IMPLEMENTED legacy path; retirement only PROPOSED in PR #26 |
| Linux Runner | Reuse/refactor the existing AI-PM Runner process engine; replace AI-PM self-claim/MCP/CPK control plane with SEM protocol | Linux plan explicitly names AI-PM Runner as the source foundation; process core/profile/cgroup work exists, but SEM identity client is paused and SEM dispatch is blocked on protocol | PARTIALLY_IMPLEMENTED; successor integration not complete |
| Windows Runner | Standalone Windows Desktop Agent and local Supervisor | C#/.NET 10 + WPF, Job Object, journal, workspace and operator UI exist; SEM identity/Data Channel client and host wiring are gated | PARTIALLY_IMPLEMENTED; successor integration not complete |
| SEM | Own Runner identity, dispatch/delivery, infrastructure binding and process observations | Main has Platform HTTP API and Runner identity service; Runner Data Channel V1 work remains in Draft PRs #23/#24/#28 | PARTIALLY_IMPLEMENTED; server/client bilateral channel not merged |
| SMARK-MCP | Dedicated remote MCP gateway for external Agents | Architecture baseline/freeze exists; main README says no gateway implementation; PR #10 is only a Draft health/readiness shell | DESIGNED / shell-only; it does not replace AI-PM embedded `/mcp` today |

Important protocol-version issue:
- Windows Runner's `docs/architecture/SEM-INTEGRATION.md` still describes a WSS client and WSS-based delivery/session responsibilities.
- Current SEM main README says persistent WSS is deferred to SEM 2.0, while the later HTTP Runner Data Channel V1 direction is present only in Draft PR #23/#24/#28.
- Linux plan records that identity HTTP and dispatch are separate gates; its SEM identity client is paused and dispatch is blocked on the separate execution protocol.
- Therefore, neither old WSS documentation nor an unmerged HTTP protocol branch should be treated as the currently ratified, implemented bilateral contract.

The safe interpretation is **process-supervision code was being extracted/reworked while its control plane and delivery protocol were still changing**. This is not a completed one-for-one repository move. The exact reuse matrix, behavior parity, and retirement acceptance must be independently reconciled before PR #26 can remove the old path.

#### Historical interpretation

This chronology shows that the ecosystem was not born as seven independent projects at once:
- AI-PM (originally smark-pm) and LMMS carried earlier platform and service history.
- Artifact Service and SEM were separated into standalone repositories in late November, with AI-PM acting as the business/control-plane integrator.
- Windows/Linux Runner and SMARK-MCP were split into dedicated repositories in early December, each with separate technical authority.
- The four-repository preview integration on 2026-12-02 predates the Runner/MCP repository split and must be treated as a historical integration topology, not as proof that the later seven-repository target is end-to-end complete.

Remaining historical work includes inspecting the actual source documents and migration history behind each milestone, checking merge ancestry rather than relying only on commit subjects, and identifying the older pre-split Runner/SEM/Artifact code paths and their disposition.


### 7.4 Execution-channel, Artifact release and LMMS publication refresh (2026-12-08)

#### SEM identity is not Runner execution delivery

The current SEM main README describes two separate capabilities:
- Platform↔SEM signed HTTP control API and Runner Identity HTTP channel are implemented/tested on main (identity is infrastructure authentication only).
- Runner Data Channel V1 (session, heartbeat/resource, pull/long-poll claim, receipt, observation and release handout) is not merged to main; persistent WSS is deferred to SEM 2.0 and is not the active V1 direction.

Current branch evidence:
- SEM PR #23 (protocol draft) is Open/Draft, base main, head `d7301648cf`.
- SEM PR #24 (initial Data Channel implementation) is Open/Draft, base `docs/runner-data-channel-v1`, head `22a363a923`; exact-head contract + Rust checks succeeded.
- SEM PR #28 (R2 hardening) is Open/Draft, base `feat/runner-data-channel-v1`, current head `1e29520cfd`; exact-head checks are green. DEV-TASK-023 and the 2026-12-08 addendum to the independent source review record **R3-01 PASS and R3-02 PASS** at this exact head; CI run `47859635196` and contract validation run `47859635294` both succeeded. The review was recorded as a documentation-side independent review, not a GitHub review event (the GitHub reviews endpoint remains empty).
- R3 review completion supersedes the earlier CHANGES_REQUIRED result for those two concurrency findings only. PR #28 remains Draft/unmerged and Data Channel V1 remains not wire-frozen: §14.2/§14.3 Owner decisions, §14.5 contract-validator coverage and §14.4 reconciliation boundary remain separate gates. No merge authorization follows from R3 PASS.
- The R2/R3 branch reports 21 Data/Platform integration tests and dual-socket live evidence. The final acceptance report explicitly says these are SEM server-side tests/live sockets; neither Windows nor Linux Runner has a Data Channel consumer. Therefore this is not Runner-to-SEM-to-Harness E2E.
- SEM PR #35 (Runner revoke/re-enrollment implementation) is also Open/Draft at `f774051066`, with three exact-head checks successful. It remains a separate identity lifecycle review, not a Data Channel client.

The accurate status is: **Runner identity service exists on SEM main; Runner Data Channel server exists only in an unmerged review branch; Data Channel clients and host/daemon wiring are absent from both Runner default branches.** The HTTP V1 protocol is the active draft direction; the Windows main WSS integration note is stale draft material, not a competing approved implementation.

#### Artifact Service release transition

Artifact Service main README and release plan still describe the internal distribution path (Kellnr SDK + internal Harbor images) and service status as DEV / CONTROLLED INTEGRATION ONLY. Open Draft PR #34 proposes a public release path:
- manual `workflow_dispatch` only, using an existing reviewed tag and verifying that tag is an ancestor of main;
- publish `artifact-contract` then `cognivance-artifact-client` to crates.io;
- publish fixed version and commit-SHA image tags to GHCR, then create a GitHub Release;
- bind the publish job to the `release-public` Environment;
- check crate ownership and immutable archive checksums before publication.

The PR head `f87e0eddd14f8b7fd09de617b2c14caf67b17e1d` has 3/3 exact-head CI checks successful (fmt, PostgreSQL 16 build/test/clippy, Docker/Compose). It remains Open/Draft and its body says independent review is pending. No crate, image, tag or GitHub Release was published.

Critical external gate: the PR body explicitly says no Environment protection settings, repository permissions or secrets were changed. Its workflow binding to `release-public` does not prove that the Environment exists or has required reviewers / allowed refs configured. The branch's plan correctly lists Environment reviewers, `CRATES` secret, GHCR write permission/package visibility and package/tag protection as external prerequisites. These settings remain UNKNOWN until an authorized settings audit is performed.

#### Artifact integration and internal transport posture

Current AI-PM main's Artifact gateway and publisher source still assemble the SDK with the pure `Rs256Signer`; source comments explicitly say there is no persisted `delegation_id → jti/exp` issuance record and production should inject a persistent `DelegationSigner`. DEV-TASK-020 already owns the durable issuance/revocation ledger design; do not create a duplicate task.

The AI-PM full-dev Compose file explicitly sets `ARTIFACT_ALLOW_INTERNAL_HTTP=true` and configures Artifact API to fetch AI-PM JWKS from `http://pm-api:8090/.well-known/jwks.json`, while also using internal HTTP for LMMS File Service. Artifact Service config rejects remote plaintext JWKS by default but allows it under this explicit opt-in. This is a controlled private-network posture, not TLS protection; it must not be generalized to untrusted networks or production internet traffic.

The same AI-PM Compose file pins image references in `.image.env` (LMMS 1.9.0, SEM 0.2.1, Artifact API 0.1.1, Artifact Worker 0.1.2, and AI-PM service tags). These strings prove repository deployment configuration intent only. They do not prove that images exist in Harbor, that a host pulled them, or that the stack is currently running. AI-PM `plan.md` still has the 192.168.2.145 deployment and five-chain end-to-end acceptance items unchecked. Runtime deployment and end-to-end status remain UNKNOWN in this refresh.

#### LMMS 1.9.0 publication qualification

- LMMS `v1.9.0` annotated Git tag exists and dereferences to the release merge commit `26256dfe9e8fc1020576b057ac2a8f0c5f0a7d6a`; changelog/release notes record the 1.9.0 release line.
- AI-PM `Cargo.lock` resolves `digua_file_sdk` 1.9.0 from the internal Kellnr sparse registry, and the existing integration audit records the same for `digua_common_jwt` and `digua_common_consul`.
- GitHub Releases API returns v1.8.0 as the latest Release object; lookup of a GitHub Release by tag `v1.9.0` returns 404.

Therefore, distinguish **source tag + release notes**, **internal crate publication/consumer resolution**, **GitHub Release object**, **container image publication**, and **deployed service version**. The first two have evidence; the latter three are not established by this refresh.


### 7.5 Pre-split architecture and code-disposition evidence

#### AI-PM execution orchestration preceded the SEM repository

AI-PM's PA-07 implementation acceptance report is dated 2026-11-22 and pins its verification to the then-current source baseline around `6ed0f1a`. It did not claim that every planned item was complete:
- 12 implementation items were VERIFIED;
- 5 were PARTIAL (including Runner main-loop unit coverage, centralized Run guards, lifecycle/E2E scenarios and credential TTL);
- 3 were NOT_IMPLEMENTED (workspace/mirror cleanup, submit transaction shortening and observability);
- the report's new CI workflow was awaiting an internal runner; the workspace test run had 1907 passing and 2 failures separately classified as environment/flaky and individually rerun green.

This establishes that the original platform already had a substantial Task/Run orchestration and legacy Runner execution implementation before the standalone SEM repository was extracted. It also establishes that PA-07's acceptance was APPROVED_WITH_LIMITATIONS, not a claim that every execution/runtime feature was production-complete.

#### Artifact Service began as a boundary audit and contract, not a service move

The original AI-PM repository contains three dated documents on 2026-11-24:
- ART-00 audited the existing Visualization Artifact, Document Processing, SeeCode, File Service and RustFS capabilities and concluded that no independent general-purpose Artifact Web Service yet existed. It recommended a new repository while retaining AI-PM-owned VizSpec, business approval and relation semantics.
- ART-01 defined the independent service/API/data-model/delegation contract; the document explicitly says it is an implementation contract, not proof of service, database, SDK or production IAM implementation.
- ART-02 rechecked the preconditions and identified two blocking gaps: project/action-scoped Artifact delegation was not available as a proven reusable capability, and file-service upload-intent/checksum-attestation/finalize semantics were not established. It advised no production migration or production traffic until these were resolved.

The standalone Artifact repository bootstrap on 2026-11-24 therefore followed an explicit source audit and architecture contract. It was not a mechanical move of all Visualization code; the current boundary keeps business visualization semantics in AI-PM and generic Artifact metadata/generation in the separate service.

#### SEM repository extraction initially moved documents, not runtime ownership code

The current SEM repository's `docs/migration/REPOSITORY-MIGRATION.md` records:
- source repository `ai-pm`, destination `smark-sem`, and a controlled repository-boundary extraction;
- the first pass copied 23 SEM architecture documents and 6 SEM-01 deployment-audit documents from AI-PM;
- at that extraction point, **no independent SEM runtime implementation was identified to move as-is**;
- Platform Worker, Run executor, MCP claim/reacquire/command paths, Platform database access and Platform migrations remained in AI-PM because they contained Platform authority;
- the migration record explicitly prohibited mechanically moving `apps/ai-pm-worker`, `crates/pm-application`, `crates/pm-infrastructure` or Platform migrations into SEM.

Later SEM service code was built in the new repository, but the initial split was a documentation/ownership boundary migration, not proof that the old AI-PM runtime had already been replaced. This distinction explains why the legacy Runner and Platform dispatch paths must be tracked separately through the subsequent transition.

#### Historical conclusion

The evidence-backed lineage is now clearer:
1. AI-PM first established business Task/Run and legacy Runner execution, with PA-07 accepted under explicit limitations.
2. Artifact Service was split only after a dated audit and API/delegation contract identified the need for independent metadata/generation infrastructure and reuse of LMMS File Service.
3. SEM was extracted first as a documented ownership boundary; no old Platform runtime code was moved wholesale.
4. The independent SEM and Artifact implementations were built afterward and integrated back through SDK/API contracts.
5. Windows/Linux Runner repositories were split later, while the SEM Data Channel client/host wiring remained incomplete.

This chronology must be preserved in the eventual Ecosystem Baseline V1.0; otherwise the baseline would incorrectly imply that repository creation dates are capability start dates or that repository separation equals runtime migration.


### 7.6 Embedded MCP to remote SMARK-MCP gateway lineage

AI-PM's embedded MCP is an earlier platform capability, not code that originated in the new gateway repository:
- The SMARK-MCP source inventory inspected AI-PM at `43c83d0771f799df4e433d074bfcb9f5b7f22678` on 2026-12-05 and classified 26 registered tools.
- The inventory records that `pm-mcp` is not a portable gateway crate: its function layer holds AI-PM `PgPool`, performs direct SQL against platform schemas and calls `pm-application` services. Moving it verbatim would move business logic and database authority.
- Ten tools in the legacy inventory belong to Run execution / Runner ACP lifecycle and had no REST/service API face at that pinned source baseline. SMARK-MCP Phase 3 therefore depends on upstream AI-PM API work; copying tool handlers into the gateway is explicitly not an acceptable shortcut.
- The current AI-PM capability audit at `c966f7ca` is newer than the SMARK-MCP inventory pin. The one documented MCP-scope diff between the inventory pin and its inspection tree was only a four-line error-mapping arm, but the full inventory must still be refreshed against the current source before any Phase 3 migration decision.
- SMARK-MCP main contains the V1 architecture/security design set. Its Phase 2 PR #10 is a Draft health/readiness shell only; it does not yet expose an MCP Streamable HTTP route, auth edge, upstream AI-PM adapter or business tools.
- The coexistence rule is deliberate: AI-PM `/mcp` continues serving desktop Agents and the Runner until a later migration review. Runner ACP is not automatically migrated into SMARK-MCP V1.

This establishes a second independent extraction pattern: the new gateway is not a copy of AI-PM's MCP crate. It is a future remote protocol boundary that requires upstream service contracts and a reviewed capability redesign.

## 8. Next work sequence

1. Continue DEV-TASK-001 and DEV-TASK-018 by reconstructing AI-PM's pre-`dev-ai-om` product and implementation history, then reconcile the current capability map.
2. Continue DEV-TASK-002 and DEV-TASK-003 on the SEM ↔ Runner protocol, identity, host wiring, single-executor and process-exit/recovery gates.
3. Reconcile DEV-TASK-004/005 with the Artifact/LMMS audit reports and refresh registry/release/runtime evidence.
4. Continue DEV-TASK-006 by tracing current AI-PM tool inventory against SMARK-MCP's pinned inventory and verifying all security gates.
5. After the historical and current-state evidence is reconciled, produce **AI-PM Ecosystem Baseline V1.0** and only then propose DEV-GOAL-001 Milestones and a Development Plan.

No implementation, merge, release, deployment, permission change or final acceptance is authorized by this inventory.

## 9. Evidence limitations

- The repository HEADs and PR metadata are point-in-time GitHub observations.
- No local fresh-clone build, source test execution, production DB inspection, host execution or live deployment verification was performed in this refresh.
- No check-runs returned for AI-PM, Windows Runner or SMARK-MCP current default-branch SHAs; this is not a passing CI result.
- Artifact Service main has a failed fmt check; the remaining two observed jobs succeeded.
- AI-PM PR #48 has failed checks; its root causes have not been inspected in this inventory.
- Artifact Service PR #34 exact head `f87e0eddd1` completed all three checks successfully; PR remains Draft.
- Existing 2026-12-07 audit reports remain historical snapshots; this refresh only updates default-branch SHA/PR/check inventory, not every source-level claim.

## 10. Change history

- 2026-12-08 — Refreshed exact default-branch HEADs, open Draft PR inventory and selected exact-head CI. Reconciled existing discovery ownership and identified historical reconstruction as the remaining cross-ecosystem baseline gap.
- 2026-12-08 — Added execution-channel, Artifact public-release and LMMS 1.9.0 publication qualification; corrected Artifact PR #34 exact-head CI interpretation.
- 2026-12-08 — Reconciled DEV-TASK-023 and the R3 independent-review addendum: R3 concurrency review passed at SEM PR #28 head `1e29520cfd`; separate protocol-owner/merge gates remain.
- 2026-12-08 — Reconciled DEV-TASK-006's evidence pointer to the existing MCP security/migration audit and performed a final seven-repository default-branch SHA recheck at 09:15 +08; no branch movement was observed.
