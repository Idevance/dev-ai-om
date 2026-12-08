# DEV-GOAL-001 — Ecosystem Evidence Inventory and Baseline Refresh

- Observation date: 2026-12-08
- Status: **Evidence inventory refreshed; historical reconstruction and independent verification remain open**
- Scope: AI-PM, SMARK-SEM, Artifact Service, Linux Runner, Windows Runner, SMARK-MCP and LMMS
- Related tasks: DEV-TASK-001 through DEV-TASK-006; DEV-TASK-018
- Governance baseline: `dev-ai-om/main @ db85fc8ba2fb74b36978acb4a458892a1c36a5f2`
- Method: GitHub default-branch refs, open PR metadata and exact-head check runs; existing task/report reconciliation. No source, branch, PR, deployment or runtime state was changed.

## 1. Executive result

The prior 2026-12-07 cross-repository audit remains aligned with all seven repositories' current default-branch HEADs observed on 2026-12-08. No default-branch SHA movement was observed in this refresh.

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
| AI-PM #48 | `312618729a` | 5 checks: 3 failed, 1 skipped, 1 failed archive job (all failed conclusions) | Draft PR is not green; inspect failing job logs/root causes before review or merge |
| SMARK-SEM #28 | `1e29520cfd` | validate-contracts + 2 Rust checks succeeded | CI success only; PR remains Draft and independent review/Owner gates remain |
| SMARK-SEM #35 | `f774051066` | validate-contracts + 2 Rust checks succeeded | CI success only; PR remains Draft and review/Owner gates remain |
| Artifact Service #33 | `cbd1738d42` | fmt, build/test/clippy and Docker/compose succeeded | CI success for this exact head; does not establish merge or integration |
| Artifact Service #34 | `f87e0eddd1` | fmt succeeded; build/test/clippy and Docker/compose were still in progress at observation | Recheck exact head after jobs finish; do not label green yet |
| SMARK-MCP #10 | `b240a2347d` | 2 Rust checks succeeded | Shell CI only; no MCP transport, auth, upstream adapter or business-tool acceptance implied |

Do not infer a PR's overall merge readiness from selected successful jobs. Preserve Draft state, independent review and explicit Owner gates.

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
- DEV-TASK-004/005/006 still contain `Evidence report: pending` in their task headers, while DEV-TASK-018 and the capability audit directory now contain relevant completed audit tranches. Their task metadata and completion criteria have not yet been reconciled with those reports.
- DEV-TASK-002/003 retain explicit open protocol, host integration and real E2E gates; their audit reports do not close those gates.
- DEV-TASK-018 remains In progress and its own acceptance criteria require independent review and reproducibility. It is not complete merely because the tranche reports exist.

## 6. Cross-repository implementation baseline

The following is a summary of the existing source-level audit. Status applies only to the named capability slice.

| Area | Current status | Verified slice | Main unresolved boundary |
|---|---|---|---|
| AI-PM management/product core | Mixed: core domains implemented; integrated UX/runtime partial | Requirements, Design/ADR, Task Plan, Work Item, conversation/context, Run control-plane paths exist in source | Feature-flagged reply generation, S04 command wiring, real Runner execution and final acceptance |
| KB | PARTIALLY_IMPLEMENTED | Human-gated document publication and indexing; Memory lifecycle paths | Document-to-Memory extraction not wired; Document/Memory remain project-bound; retrieval path gaps |
| PC | IMPLEMENTED (core, project-scoped) | Structured objects and governed revision/proposal/approval/publication paths | Product-wide shared authority is not established |
| ProjC | IMPLEMENTED (core, project-scoped) | Repository/tech-stack/module analysis and formalization paths | Relationship authoring path and revision immutability gap recorded; recheck before relying |
| AI-PM ↔ SEM | PARTIALLY_IMPLEMENTED | SDK consumer, submit/sync/release control-plane wiring | SEM Runner Data Channel remains PR-only; no proven real Runner/Harness E2E |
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
- Artifact Service PR #34 checks were still running at observation time.
- Existing 2026-12-07 audit reports remain historical snapshots; this refresh only updates default-branch SHA/PR/check inventory, not every source-level claim.

## 10. Change history

- 2026-12-08 — Refreshed exact default-branch HEADs, open Draft PR inventory and selected exact-head CI. Reconciled existing discovery ownership and identified historical reconstruction as the remaining cross-ecosystem baseline gap.
