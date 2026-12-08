# M0 Baseline Refresh — 2026-12-08

- Goal: [DEV-GOAL-001](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Milestone: M0 — Evidence baseline and governance control
- Status: **Draft evidence snapshot; M0 remains Proposed**
- Observation date: 2026-12-08
- PR inventory cutoff: the repository/PR/CI snapshot was captured before this report's PR #13 was created; PR #13 is intentionally not included in its own source inventory.
- Scope: seven implementation repositories plus the `dev-ai-om` governance repository
- Method: GitHub metadata, default-branch commit search, open-PR metadata, exact-head Actions runs/statuses, selected workflow logs and existing task/report records
- Authorization: read-only repository investigation and documentation; no implementation, PR lifecycle mutation, protocol freeze, deployment or release

## 1. Executive summary

The seven implementation-repository default-branch anchors from the 2026-12-08 ecosystem baseline remain unchanged in this observation. The governance repository has advanced: `dev-ai-om/main` is now at `b09dd8c4fbfdfafc5085c931c7caab04edde93c7`, the squash merge for PR #12 (Milestones and Development Plan).

The refreshed evidence confirms that the ecosystem remains integration-incomplete:

- AI-PM master remains at `c966f7c`; the security/tool-permission remediation PR #48 is still Draft and its exact-head PA-08 workflow failed. The run log shows private Kellnr registry fetch timeouts and a public-registry portability assertion failure. No GitHub review is submitted for #48.
- SEM main remains at `4c4bce7`. Data Channel PR #28 and new Runner revocation/re-enrollment PR #35 have successful exact-head CI, but remain Draft/unmerged and have no submitted GitHub reviews. PR #28 remains stacked on PR #24 and still requires protocol-owner decisions, validator/reconciliation closure and wire-freeze.
- Artifact main remains at `972fd72`. PR #34's current exact head `51d4157` has successful CI, but remains Draft; the recorded review disposition is COMMENTED, not APPROVED. No release was performed.
- Linux Runner main has a successful CI run; Windows Runner main has no workflow run observed. Neither default branch has an open PR in the current inventory. The actual Windows repository name is `smark-window-runner`.
- SMARK-MCP main remains a design/readiness baseline. PR #10's exact-head CI succeeds, but the PR remains Draft and its scope is only a health/readiness shell; it is not a complete gateway.
- LMMS main has four successful workflow runs at its current source anchor. This does not establish deployed runtime versions.
- The real AI-PM → SEM → Runner → Harness → receipt/reconciliation → Artifact/Delivery/Review/Human Acceptance path remains unproven.

This refresh updates moving repository/PR/CI observations; it does not close all discovery Tasks. DEV-TASK-001 through DEV-TASK-006 remain Active in the Task Register. M0 therefore remains Proposed pending Owner review and activation.

## 2. Repository source anchors

The following are the current default branches reported by GitHub and the newest commit returned by repository-scoped commit search (committer-date descending) at observation time.

| Repository | Default branch | Observed HEAD | Change vs 2026-12-08 baseline |
|---|---|---|---|
| [ai-pm](https://github.com/luqizheng/ai-pm) | `master` | [`c966f7c`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5) | unchanged |
| [smark-sem](https://github.com/luqizheng/smark-sem) | `main` | [`4c4bce7`](https://github.com/luqizheng/smark-sem/commit/4c4bce7038d1d67b49fdea13e74bf94ce85810a9) | unchanged |
| [smark-artifact-service](https://github.com/luqizheng/smark-artifact-service) | `main` | [`972fd72`](https://github.com/luqizheng/smark-artifact-service/commit/972fd726c57ce314221af6f554cd957a37169ef0) | unchanged |
| [smark-linux-runner](https://github.com/luqizheng/smark-linux-runner) | `main` | [`0e13568`](https://github.com/luqizheng/smark-linux-runner/commit/0e135683adf4744a845b8d80a33857c07287e264) | unchanged |
| [smark-window-runner](https://github.com/luqizheng/smark-window-runner) | `main` | [`1203a07`](https://github.com/luqizheng/smark-window-runner/commit/1203a07472177485f56e3d086225e2fc8f06b460) | unchanged |
| [smark-mcp](https://github.com/luqizheng/smark-mcp) | `main` | [`4343c87`](https://github.com/luqizheng/smark-mcp/commit/4343c87d5008f749d8bb6e38d16f67862f226a40) | unchanged |
| [lmms](https://github.com/luqizheng/lmms) | `main` | [`5bfb5ad`](https://github.com/luqizheng/lmms/commit/5bfb5ada154feba07b3cd55aba4e191e56e7e508) | unchanged |
| [dev-ai-om](https://github.com/luqizheng/dev-ai-om) | `main` | [`b09dd8c`](https://github.com/luqizheng/dev-ai-om/commit/b09dd8c4fbfdfafc5085c931c7caab04edde93c7) | advanced by PR #12 merge |

The repository inventory confirms the Windows repository's canonical name is `smark-window-runner`; `smark-windows-runner` does not resolve in the accessible repository inventory.

## 3. Open PR inventory

All PRs below were returned as Open. The listed PRs were Draft at observation time. This inventory is a point-in-time snapshot taken before this report was submitted as PR #13; later PR activity is not included.

| Repository | Open Draft PRs | Material notes |
|---|---|---|
| dev-ai-om | #8, #6, #5 | #8 authorization/Git discipline proposal is based on old base SHA `9d3addc`; current main is four commits ahead and GitHub reports `mergeable=false`. No workflow run or submitted review was observed for #8. |
| ai-pm | #48, #25, #36, #29, #34, #33, #32, #27, #23, #26, #24, #22, #21 | #48 is the trusted-human/tool-permission remediation. #25 is stacked on the PDO-03B branch. #33 and #34 are competing/overlapping PC Markdown-template proposals based on the older `07f8197` base. #26 proposes legacy Runner retirement; it is not merged. |
| smark-sem | #35, #33, #28, #26, #24, #25, #23, #22, #20, #9 | #28 is stacked on #24. #35 is a new Runner revocation/re-enrollment implementation proposal. #33 is a design PR stacked on a design branch. |
| smark-artifact-service | #34, #33, #30 | #34 is the GitHub-native crates.io/GHCR release workflow proposal; #33 is the heartbeat abort-on-drop fix. |
| smark-linux-runner | none | No open PR returned. |
| smark-window-runner | none | No open PR returned. |
| smark-mcp | #10 | Phase 2 Gateway Shell proposal. |
| lmms | none | No open PR returned. |

### 3.1 Selected exact PR heads and CI

| PR | Exact head | Current exact-head workflow observation | Review / lifecycle |
|---|---|---|---|
| [ai-pm #48](https://github.com/luqizheng/ai-pm/pull/48) | `3126187` | PA-08 run #383 failed. Archive/doctest jobs failed while resolving private Kellnr dependencies; Windows lock job could not reach `192.168.2.12:16444`; public-registry build assertion also failed. | Open/Draft; no submitted GitHub review |
| [ai-pm #25](https://github.com/luqizheng/ai-pm/pull/25) | `a0c3369` | No pull_request workflow run returned for this exact head. | Open/Draft; stacked on PDO-03B branch |
| [ai-pm #34](https://github.com/luqizheng/ai-pm/pull/34) | `d45f88c` | PA-08 failed. | Open/Draft; PC Markdown template proposal |
| [ai-pm #33](https://github.com/luqizheng/ai-pm/pull/33) | `f1e0184` | PA-07 and PA-08 failed. | Open/Draft; overlapping PC Markdown template proposal |
| [ai-pm #26](https://github.com/luqizheng/ai-pm/pull/26) | `86c0d3b` | PA-07 and PA-08 failed. | Open/Draft; legacy Runner retirement proposal |
| [smark-sem #28](https://github.com/luqizheng/smark-sem/pull/28) | `1e29520` | CI and SEM Protocol Contract Validation succeeded (runs #222 and #700). | Open/Draft; no submitted GitHub review. R3 independent review PASS is recorded in dev-ai-om review evidence, not as a GitHub APPROVE. |
| [smark-sem #35](https://github.com/luqizheng/smark-sem/pull/35) | `f774051` | CI and SEM Protocol Contract Validation succeeded. | Open/Draft; no submitted GitHub review |
| [smark-sem #33](https://github.com/luqizheng/smark-sem/pull/33) | `eb4524b` | SEM Protocol Contract Validation succeeded. | Open/Draft; design proposal, no submitted GitHub review |
| [artifact #34](https://github.com/luqizheng/smark-artifact-service/pull/34) | `51d4157` | CI succeeded on this exact head. | Open/Draft; recorded review state COMMENTED, not APPROVED; release gates remain unverified |
| [artifact #33](https://github.com/luqizheng/smark-artifact-service/pull/33) | `cbd1738` | CI succeeded on this exact head. | Open/Draft |
| [smark-mcp #10](https://github.com/luqizheng/smark-mcp/pull/10) | `b240a23` | CI succeeded on this exact head. | Open/Draft; health/readiness shell only |
| [dev-ai-om #8](https://github.com/luqizheng/dev-ai-om/pull/8) | `54f883f` | No pull_request workflow run returned. | Open/Draft; base is four commits behind current main; GitHub reports `mergeable=false`; no submitted review |

A green check on a Draft PR establishes only the checked head and workflow scope. It does not merge the PR, establish default-branch capability, close review gates or prove runtime/E2E behavior.

## 4. Default-branch CI observations

The table reports workflow runs associated with the exact default-branch SHA and the push event query. Empty results mean no matching run/status was returned by the queried endpoints; they do not mean CI passed.

| Repository / exact SHA | Workflow observation |
|---|---|
| dev-ai-om `b09dd8c` | No push workflow run; no commit statuses returned. |
| ai-pm `c966f7c` | No push workflow run; no commit statuses returned. |
| smark-sem `4c4bce7` | Two CI runs completed successfully. |
| Artifact Service `972fd72` | Latest returned push run #356 failed at `cargo fmt --check` due import ordering in `apps/artifact-worker/src/seecode_adapter.rs`; Clippy/build/test and Docker/Compose jobs succeeded. This is a default-branch observation and is distinct from the successful current PR #34 head. |
| Linux Runner `0e13568` | Linux process core workflow completed successfully. |
| Windows Runner `1203a07` | No push workflow run returned. |
| SMARK-MCP `4343c87` | No push workflow run returned. |
| LMMS `5bfb5ad` | Four workflows completed successfully: OpenAPI Generation Validation, Database Dialect Matrix, Logic Tests (no infra), and Core Rust Crate Tests. |

## 5. Cross-repository readiness implications

### M1 — AI-PM control plane and product workflow integrity

- The security remediation in PR #48 is not yet on `master`; its exact-head workflow is red and no independent GitHub review is submitted.
- The PC Markdown-template alternatives #33/#34 remain unmerged, both have failed exact-head checks, and should be reconciled before either is selected.
- Legacy `apps/ai-pm-runner` retirement remains a Draft proposal (#26) with failed checks. Do not claim it is retired.
- Current AI-PM master had no push workflow run/status returned in this refresh. M1 implementation readiness therefore requires current CI evidence, not inference from PR-local test claims.

### M2 — SEM protocol closure

- PR #28's exact-head CI and documented R3 independent review are positive evidence for the R3 remediation only.
- PR #28 remains Draft/unmerged and stacked on PR #24. Protocol-owner decisions, validator coverage, reconciliation boundary, wire-freeze and merge gates remain open.
- PR #35 has green CI but remains an unreviewed Draft implementation proposal. It must be reconciled with the identity lifecycle design/Owner decisions before it is treated as an accepted protocol path.

### M3/M4 — Runner integration and real execution

- Linux and Windows default branches have no open PRs in this inventory. Existing Runner main anchors remain unchanged.
- No current evidence from these default branches establishes bilateral Data Channel clients and host/daemon wiring.
- Real AI-PM → SEM → Runner → Harness execution, receipt correlation, AI-PM Run reconciliation, recovery and exactly-one-executor behavior remain unproven.

### M5 — Artifact and human acceptance

- Artifact PR #34 has green exact-head CI but remains Draft and has only COMMENTED review disposition.
- Its release workflow still requires independent review/merge, approved tag, protected `release-public` Environment, `CRATES` secret and manual GHCR package permission/visibility/write-principal verification. No package, image, tag or GitHub Release was published.
- Artifact main's observed fmt failure remains separate from the successful PR #34 head.

### M6 — SMARK-MCP gateway migration

- SMARK-MCP main remains at the pre-gateway baseline.
- PR #10's green CI covers a health/readiness shell. Its scope does not include MCP route, auth edge, upstream AI-PM adapter or business tools.
- AI-PM embedded `/mcp` remains the current live MCP path. No flag-day migration is justified.

### M7 — Cognition evidence integration

- KB, PC and ProjC remain distinct domains under the current authoring/loading documents.
- Runner-origin evidence ingestion is not established by this refresh.
- No new cognition object was authored or published. Draft/proposed cognition material remains non-authoritative.

## 6. Discovery Task reconciliation

The current Task Register still lists DEV-TASK-001 through DEV-TASK-006 as Active:

- DEV-TASK-001 — current-state discovery: this report refreshes repository/PR/CI anchors, but full product/source/runtime and risk reconciliation remains incomplete.
- DEV-TASK-002 — SEM discovery: R3 review is documented PASS, but protocol Owner decisions, wire-freeze and bilateral integration remain open.
- DEV-TASK-003 — Runner discovery: default-branch anchors and PR inventory are refreshed; host/Data Channel clients and real E2E remain open.
- DEV-TASK-004 — Artifact discovery: PR #34 current head/CI is refreshed; release Environment/secrets/package settings and deployed runtime remain unknown.
- DEV-TASK-005 — LMMS discovery: current source anchor and CI are refreshed; deployed service/image version remains unknown.
- DEV-TASK-006 — MCP discovery: PR #10 current head/CI is refreshed; upstream API/auth/business-tool parity and actual result delivery remain open.

This report does not mark any of these Tasks Completed. Their acceptance criteria require deeper domain-specific evidence and explicit treatment of remaining unknowns.

## 7. M0 disposition and next decisions

**Completed in this refresh:** current default-branch source anchors; accessible open-PR inventory; selected exact PR heads; selected exact-head workflow/review observations; current major cross-repository blockers.

**Still open for M0 exit:** complete reconciliation of DEV-TASK-001–006, remaining PR dependency/alternative analysis, detailed source/test evidence for every material capability claim, and runtime/deployment unknowns. The refresh is not a substitute for those Task deliverables.

Recommended next bounded work, subject to Owner approval/activation:

1. Finish DEV-TASK-001's capability/risk/PR dependency reconciliation and link every material claim to source/test evidence.
2. Reconcile AI-PM #48 registry/CI failure and independent security review; decide the competing PC template branches #33/#34 before implementation selection.
3. Close SEM protocol Owner decisions and wire-freeze prerequisites before starting Runner Data Channel client implementation.
4. Keep Artifact publication, MCP gateway migration and real E2E as separately gated work; do not infer readiness from green Draft PR checks.

No new executable Task is created by this report. No Milestone is activated.

## 8. Limitations and authority

- This is a GitHub-source and documentation snapshot, not a live deployment inspection.
- Workflow queries were scoped to exact commit SHA and event. No returned run/status is recorded as “not observed”, not as success.
- PR descriptions and branch-only code are proposal evidence, not default-branch implementation evidence.
- The reported exact-head CI result applies only to that SHA and workflow.
- No secrets or credential values were read. No repository settings, Actions secrets, Environments, package permissions, production services or deployed images were inspected.
- No code, schema, migration, runtime configuration, permission, PR state, release, tag, package or deployment was changed.
- Goal/Plan/Milestone activation and all formal approvals remain human-owned.


## Artifact Service PR lifecycle refresh — 2026-12-08

Following the initial baseline refresh, Artifact Service PR lifecycle facts changed:

| PR | Current exact head / merge | Exact-head validation | Disposition |
|---|---|---|---|
| [#33 heartbeat lifecycle fix](https://github.com/luqizheng/smark-artifact-service/pull/33) | Merged at d7c5421ba3947a7dc968057ab59a6fb3ca10493a; PR head cbd1738d42675ab59a428660cb071e1710dfa3b3 | [CI 47871439328](https://github.com/luqizheng/smark-artifact-service/actions/runs/47871439328), 3/3 jobs passed | Merged; deployment/runtime not inferred |
| [#30 AS-SIMPLIFY-01](https://github.com/luqizheng/smark-artifact-service/pull/30) | Current head 4a169e249ffcc759e95690929dadfb52da455c2a; synchronized with main d7c5421ba3947a7dc968057ab59a6fb3ca10493a; 16 ahead / 0 behind | Previous head 50e1e5e CI [47639438333](https://github.com/luqizheng/smark-artifact-service/actions/runs/47639438333) passed; no run/status observed for current head | Draft; exact-current-head CI required before Ready/Merge |
| [#34 public distribution migration](https://github.com/luqizheng/smark-artifact-service/pull/34) | Draft at 87bf83d46cb4bb3cfcb2e757416d697fb2b7cb87 | [CI 47981184404](https://github.com/luqizheng/smark-artifact-service/actions/runs/47981184404) passed | Reviews COMMENTED only; no publication performed; release authorization remains separate |

PR #33 is a Worker task-lifecycle fix only; it does not prove a deployed Worker restart/lease-recovery scenario. PR #30 removes only the unused generic IdempotencyStore port/adapter/DI wiring; the dedicated transactional create ports and artifact.idempotency_record table remain. PR #34 is a software-distribution proposal, not an Artifact runtime acceptance or release.

The refreshed state does not close DEV-TASK-004: Grant/API tenant-scoping, cross-service partial-commit/orphan recovery, Delivery/Review/Acceptance provenance and live runtime facts remain open. No secrets, repository Environment settings, package permissions, deployed services or production data were inspected.


## Artifact API / delegation / object-plane evidence addendum — 2026-12-08

A focused source pass against Artifact Service main `d7c5421ba3947a7dc968057ab59a6fb3ca10493a` refined DEV-TASK-004:

- **Tenant/action gate present:** Bearer delegation verification supplies tenant authority; `X-Project-Id` supplies only the project locator for scoped routes; service methods enforce exact tenant/project/action before reads or writes; repository operations are passed the tenant/project tuple. Create-artifact uses DTO project_id but the same signed-scope equality check applies.
- **Write request binding present:** all wired write handlers use method + instantiated path + raw body facts and reject query strings under v1. Application service methods enforce caller_request_id and recomputed request_hash before side effects; artifact_id binding is checked where supplied. operation_id is currently exact-checked only for cancellation.
- **Critical gap — revocation:** a revocation checker port and a fail-closed checker type exist, but neither is injected into AppState/ArtifactService and the configured AI-PM verifier does not query jti revocation. With an issuer configured, write requests are not subject to the documented online revocation check. Empty issuer configuration still denies all business APIs. Deployed issuer posture is Unknown. This must be resolved before production issuer/write enablement.
- **Object-plane limitation:** the LMMS adapter uses caller-preuploaded source objects, then downloads/re-hashes at commit. LMMS has no upload-intent, checksum attestation or finalize; finalize is a no-op. Cross-service atomicity and caller-object orphan recovery are not established.
- **Audit durability limitation:** allowed audit write failures are logged but do not fail the business operation; atomic audit/business commit is not established.
- **Idempotency distinction:** dedicated Artifact/GenerationJob transactional create ports remain authoritative; generic IdempotencyStore removal does not remove the database table or the dedicated transactional mechanisms. Unkeyed Artifact creation without Idempotency-Key remains non-idempotent.

No live issuer configuration, production token, database row, file-service instance or deployed runtime was inspected. No implementation, permission or deployment changes were made.
