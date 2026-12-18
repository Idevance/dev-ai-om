# Task Status Board

| [DEV-TASK-068 — RoomKit Cognition Service Integration Contract Design (WP-0)](DEV-TASK-068-roomkit-cognition-service-integration-contract-design.md) | **In Review** | Owner Authorized (WP-0 analysis/design/documentation only) | [V0.5 Candidate](../../cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md) amended: C1–C7 applied (blob `0a93f380`), prior R1/R2 revision (blob `7e1c50e0`), and final R1 guard/check-use/quiescence + R2 move two-path recovery follow-up (blob `c6cdd06a`) plus durable `WriterQuiesced` proof and generation-scoped terminality (candidate blob `5f23b805`); Owner scope amendment 2026-12-18; source baseline congition/main@ade66d55; documentation-only | [V0.5 independent review request](../reviews/DEV-REVIEW-068-v0.5-roomkit-cognition-integration-contract-review-request-2026-12-18.md) updated to exact candidate blob `5f23b805` with R1 guard, quiescence-proof and R2 move-pair questions; fixer-side verification archived (not independent); independent re-review not yet assigned; same-product concurrent writing and distributed multi-host coordination explicitly deferred; Git-only cross-network sync, local journal/recovery and fail-closed integrity retained; no implementation authorization |
- Purpose: concise operational view of active work, blockers and dispatch readiness.
- Authority: each individual `DEV-TASK-*.md` file is the canonical status record. This board and the Task Register are navigation/read-model documents; when they disagree, reconcile them against the Task file and execution evidence.
- Status and Authorization are independent. A status never grants permission to execute, merge, deploy, release or mutate shared/production data.

## Active execution

| Task | Status | Authorization | Execution / evidence | Next gate |
|---|---|---|---|---|
| [DEV-TASK-064 — Domain Object ↔ CodeGraph Tag Association Feasibility Audit](DEV-TASK-064-domain-object-codegraph-tag-audit.md) | **In Review** | Owner Authorized (read-only audit only) | Audit delivered 2026-12-13; verdict PASS (investigation complete), feasibility partially feasible/conditional; report archived at `result/DEV-TASK-064/` (mainline `8a4b911`); baselines pinned: ai-pm `44bd2be6`, MCP `ad43bff7`, dev-ai-om `2ea44a61`, CodeGraph `6b9839fe` | Independent/expert review via GitHub transfer; Owner decisions on adoption, tag placement and minimum key policy (report §8); acceptance not claimed |
| [DEV-TASK-065 — SEM Runner Dispatch First-Mile (D-1) Design](../tasks/DEV-TASK-065-sem-runner-dispatch-first-mile-design.md) | **In Review** | Owner Authorized (read-only source analysis/design only) | [D-1 design report](../../../result/DEV-TASK-065/d1-design-and-adversarial-review-2026-12-15.md); source baselines SEM `949bbc8b`, AI-PM `b27d2cda`; no implementation changes | Independent third-party review; Owner decisions D1-OD-01…09; implementation Task remains separate |
| [DEV-TASK-067 — Product Cognition V1 Service Domain and Persistence Design](../tasks/DEV-TASK-067-product-cognition-v1-service-design.md) | **In Progress** | Owner Authorized (PC V1 analysis/design/documentation only) | [PC V1 design candidate](../../cognition/PC-V1-SERVICE-DESIGN-CANDIDATE-2026-12-17.md) @ `e7aa14b2`; source baseline `congition/main@fe8f7001`; no service code/schema/API changes | [DEV-REVIEW-067 request](../reviews/DEV-REVIEW-067-pc-v1-service-design-candidate-review-request-2026-12-17.md) ready; independent review and Owner decisions pending; implementation requires a separate Task/authorization |
| [DEV-TASK-068 — RoomKit Cognition Service Integration Contract Design (WP-0)](DEV-TASK-068-roomkit-cognition-service-integration-contract-design.md) | **In Review** | Owner Authorized (WP-0 analysis/design/documentation only) | [V0.5 Candidate](../../cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md) amended: C1–C7 applied (blob `0a93f380`) + Owner-directed R1/R2 precision revision (blob `7e1c50e0`) + R1 operation-guard/move-pair follow-up (blob `c6cdd06a`) + durable generation-scoped `WriterQuiesced` proof (blob `5f23b805`); Owner scope amendment 2026-12-18; source baseline congition/main@ade66d55; documentation-only | [V0.5 independent review request](../reviews/DEV-REVIEW-068-v0.5-roomkit-cognition-integration-contract-review-request-2026-12-18.md) updated for exact candidate blob `5f23b805`, including durable quiescence-proof and generation-scoped terminality checks; re-reviewer not assigned; fixer-side verification archived (not independent); same-product concurrency/distributed coordination deferred; Git-only cross-network sync and local journal/recovery retained; no implementation authorization |

## In Review

| Task | Status | Authorization | Review / acceptance gate |
|---|---|---|---|
| [DEV-TASK-070 — SJA-03 HTTP 401 One-Time Service JWT Recovery](DEV-TASK-070-sja-03-service-jwt-401-one-time-recovery.md) | **In Review** | Owner Authorized (Phases A–B documentation only) | [Phase A audit](../../result/DEV-TASK-070/SJA03-PHASE-A-AUDIT-2026-12-18.md); infra [Draft PR #77](https://github.com/Idevance/infra/pull/77), exact head `fb8004af`; conditional invalidation + one 401-only replay candidate; OD-1…OD-8 pending; no implementation authority |
| [DEV-TASK-008 — Harness Task Dispatch Contract](DEV-TASK-008-harness-task-dispatch-contract.md) | **In Review** | Authorized (documentation only) | Independent review of migrated standard; standard itself remains Proposed until explicit activation |
| [DEV-TASK-016 — SEM Submit / Run Claim Concurrency Fix](DEV-TASK-016-sem-submit-claim-race-fix.md) | **In Review** | Authorized (bounded source fix/validation) | Validation evidence recorded; final Task acceptance pending |
| [DEV-TASK-017 — Harness Dispatch Contract Review Remediation](DEV-TASK-017-harness-task-dispatch-contract-review-remediation.md) | **In Review** | Authorized (documentation only) | Independent review of migrated remediation record |
| [DEV-TASK-019 — S04 Task Plan UI Governance Design](DEV-TASK-019-s04-task-plan-ui-governance-design.md) | **In Review** | Authorized (design only) | Independent design review and closure; no implementation authority |
| [DEV-TASK-023 — SEM Data Channel R3 Concurrency Remediation](DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md) | **In Review** | Authorized (R3 remediation/validation only) | R3 exact-head review passed; protocol/merge gates remain external |
| [DEV-TASK-039 — Task Lifecycle Normalization](DEV-TASK-039-task-lifecycle-normalization.md) | **In Review** | Authorized (dev-ai-om documentation only) | All registered Task records have canonical metadata/status logs; README, template and board reconciled | Owner confirms whether DEV-TASK-009/015 are intentionally absent or require restoration |
| [DEV-TASK-030 — Team Collaboration Security Boundary Closure](DEV-TASK-030-team-collab-security-boundary-closure.md) | **Completed** | Owner Accepted 2026-12-11 | [ai-pm#57](https://github.com/Idevance/ai-pm/pull/57) merged into PR #55 feature base as `196100922dfbe89a06860218aeec00b6457a0699`; PR #55 subsequently merged to master as `44bd2be64838032f409708d817d80c7959c0ded3`; independent exact-head review PASS (46/46 targeted tests) | Task remains accepted; deployment/release not authorized |
| [DEV-TASK-040 — Project Goal Test Human-Decision Channel Alignment](DEV-TASK-040-project-goal-test-human-channel.md) | **In Review** | Authorized (test-only correction) | ai-pm#55 HEAD `6c2250f1`; earlier isolated test fix independently reviewed; current PR-wide review remains open | Owner Task acceptance |
| [DEV-TASK-046 — Team-wide authority channel fix](DEV-TASK-046-team-authority-channel-fix.md) | **In Review** | Authorized (bounded implementation/validation/docs) | Commit `e8cf431b`; 124/124 local regression checks; PA-07/PA-08 green at final PR head | Owner Task acceptance; DEV-TASK-043 independent review |
| [DEV-TASK-047 — Team-wide authority channel tests](DEV-TASK-047-team-authority-channel-tests.md) | **In Review** | Authorized (bounded test/validation) | Commit `2b2af6dd`; 130 API + 10 service/repository tests pass | Owner Task acceptance; DEV-TASK-043 independent review |
| [DEV-TASK-049 — Project Member Owner authority fix](DEV-TASK-049-project-member-owner-authority-fix.md) | **In Review** | Authorized (bounded implementation/test/docs) | Commit `dde41297`; 154 API + 12 service/repository + 333 workspace tests pass | Owner Task acceptance; DEV-TASK-043 independent review |
| [DEV-TASK-052 — Windows Runner Workspace Path and Rollback Safety](../tasks/DEV-TASK-052-window-runner-workspace-rollback-safety.md) | **In Review** | Owner Authorized (Windows Runner only) | [window-runner PR #12](https://github.com/Idevance/window-runner/pull/12), head `cdc3ced4`; exact-head Windows CI #48735410333 SUCCESS (89 Core + 147 Windows tests in both configurations) | PR review and Owner Task acceptance; merge/release/deploy not authorized |
| [DEV-TASK-055 — Deny ExplicitGrant Access to Soft-Deleted Projects](../tasks/DEV-TASK-055-explicitgrant-deleted-project-visibility.md) | **In Review** | Owner Authorized (bounded predicate + regression tests) | Implementation commits `832afa34` / `e8a9aedc` / `8b4aea80` are in PR #55 final HEAD `9be98170`, merged as `44bd2be6`; prior PA-07 success at `28dd6c97`; final-head test/review mapping and Owner Task acceptance pending | Independent review of the bounded deleted-Project predicate and exact final-head evidence; no Task completion inferred |
| [DEV-TASK-012 — Repository and Workspace Lifecycle Discovery](DEV-TASK-012-workspace-lifecycle-discovery.md) | **In Review** | Owner Authorized (read-only discovery; dev-ai-om documentation only) | [Discovery report](../reports/DEV-TASK-012-workspace-lifecycle-discovery-2026-12-11.md); [result archive](../../../result/DEV-TASK-012/README.md); no target repository modifications | Owner review/acceptance; DEV-TASK-013 consumes report under separate design authorization |
| [DEV-TASK-013 — Repository and Task Workspace Lifecycle Design](../tasks/DEV-TASK-013-workspace-lifecycle-design.md) | **In Review · Owner decisions accepted** | Owner Authorized (design/documentation only) | [Design V1](../../designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md); [DEV-REVIEW-022](../reviews/DEV-REVIEW-022-dev-task-013-014-owner-decision-consistency-review.md) | Six lifecycle decisions approved; DEV-REVIEW-022 PASS for exact cross-task design blobs (coordinating documentation review only); platform/security gates remain; implementation unauthorized |
| [DEV-TASK-014 — Runner Cleanup Authorization and Protocol Design](DEV-TASK-014-runner-cleanup-contract-design.md) | **In Review · V1.3 方向接受，V1.3.1 精确文本已获 Owner 批准** | Owner Authorized (bounded design/documentation only) | [V1.3](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md); [V1.3.1 Owner-approved](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md); [DEV-REVIEW-023](../reviews/DEV-REVIEW-023-dev-task-014-v1-3-independent-design-review.md); [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md) | V1.3.1 exact blob `f9b794eee70b30f8a0b8626cf28002c702072ea7` Owner-approved; current source evidence refreshed across five boundaries; unified logical contract Owner-confirmed 2026-12-13 (V0.2 exact blob with conditions C-1…C-5; the C-4/C-5 textual revision V0.3, exact blob `e16dd376`, confirmed after DEV-REVIEW-026 PASS — baseline reads as V0.2 with conditions as implemented); OR-03 release-completion evidence and R-2 Windows/Linux capability gates remain; no protocol freeze/destructive implementation |

## Ready / authorized, not yet executing

| Task | Status | Authorization | Start condition |
|---|---|---|---|


## Cancelled / superseded

| Task | Status | Authorization | Disposition / evidence |
|---|---|---|---|
| [DEV-TASK-066 — Product PC WP1-A Physical Schema and Migration](../tasks/DEV-TASK-066-product-pc-wp1a-physical-schema-migration.md) | **Cancelled** | **Revoked 2026-12-17** | Superseded by `IV-COG-REWRITE-001/002`; [ai-pm PR #64](https://github.com/Idevance/ai-pm/pull/64) closed without merge; branch `feat/product-pc-wp1a-schema` deleted at Owner request; PR commits/review history and WP1-A evidence retained as historical design input |

## Blocked / paused

| Task | Status | Reason | Resume condition |
|---|---|---|---|
| [DEV-TASK-029 — crates.io Contract Migration](DEV-TASK-029-ai-pm-crates-io-contract-migration.md) | **Blocked** | Paused by Owner; SEM and Artifact crates.io publication workflows failed before release | Fix publication workflows and obtain explicit Owner authorization to resume |

## Proposed / inactive design portfolio

All following Tasks are **Proposed / Not Authorized**. Their registration is not dispatch authorization.

| Task | Dependency / dispatch gate |
|---|---|
| [DEV-TASK-031 — Domain Object Target Model Closure](DEV-TASK-031-domain-object-target-model-closure.md) | Wait for DEV-TASK-027 and DEV-TASK-030 acceptance |
| [DEV-TASK-032 — WorkPackage Implementation Readiness](DEV-TASK-032-workpackage-implementation-readiness-design.md) | DEV-TASK-031 + DEV-TASK-027 |
| [DEV-TASK-033 — Product Cognition Product-Scope Design](DEV-TASK-033-product-cognition-product-scope-design.md) | DEV-TASK-031 |
| [DEV-TASK-034 — Project Cognition Domain and Bootstrap Design](DEV-TASK-034-project-cognition-domain-and-bootstrap-design.md) | DEV-TASK-031 + DEV-TASK-027; does not activate DEV-TASK-028 |
| [DEV-TASK-035 — KB Authority and Team-Sharing Design](DEV-TASK-035-knowledge-base-authority-and-team-sharing-design.md) | DEV-TASK-031 + DEV-TASK-030 + DEV-TASK-027 |
| [DEV-TASK-036 — Cross-Repository Integration Contracts](DEV-TASK-036-cross-repository-integration-contracts-design.md) | Refresh DEV-TASK-002/003/004/006 baselines and reconcile Domain Object boundaries |
| [DEV-TASK-037 — AI Collaboration and Task Execution Workflow](DEV-TASK-037-ai-collaboration-task-execution-workflow-design.md) | DEV-TASK-031 + DEV-TASK-032 + DEV-TASK-036 |
| [DEV-TASK-028 — Project Cognition Bootstrap / Intake Recovery](DEV-TASK-028-project-cognition-bootstrap-read-model-and-intake-recovery.md) | Remains inactive until its explicit reactivation gate is met |


## Recently completed

| Task | Status | Evidence |
|---|---|---|
| [DEV-TASK-024 — SEM SDK Workspace Consolidation](DEV-TASK-024-sem-sdk-workspace-consolidation.md) | **Completed** | AI-PM PR #53 and SEM PR #36 merged; PA-07/PA-08 passed |
| [DEV-TASK-025 — Artifact SDK Workspace Consolidation](DEV-TASK-025-artifact-sdk-workspace-consolidation.md) | **Completed** | AI-PM PR #53 and Artifact Service PR #36 merged; PA-07/PA-08 passed |
| [DEV-TASK-051 — F-1 Run Execution-Authorization Channel-Boundary Remediation](DEV-TASK-051-run-execution-authorization-channel-fix.md) | **Completed** | Owner accepted 2026-12-11 after DEV-REVIEW-016 exact-head PASS at `6f661485`; PA-07/PA-08 exact-head SUCCESS | Implemented in ai-pm PR #55, subsequently merged 2026-12-13 as `44bd2be64838032f409708d817d80c7959c0ded3`; R-F-2/R-F-3 remain non-blocking follow-up candidates | No deployment/release inferred or authorized |
| [DEV-TASK-030 — Team Collaboration Security Boundary Closure](DEV-TASK-030-team-collab-security-boundary-closure.md) | **Completed** | Owner Accepted 2026-12-11 | [ai-pm#57](https://github.com/Idevance/ai-pm/pull/57) merged into PR #55 feature base as `196100922dfbe89a06860218aeec00b6457a0699`; PR #55 subsequently merged to master as `44bd2be64838032f409708d817d80c7959c0ded3`; independent exact-head review PASS (46/46 targeted tests) | Task remains accepted; deployment/release not authorized |
| [DEV-TASK-053 — Extract AI-PM Frontend into an Independent Repository](../tasks/DEV-TASK-053-frontend-repository-extraction.md) | **Completed** | Owner delegated final acceptance decision to ChatGPT on 2026-12-12 | [ai-pm#59](https://github.com/Idevance/ai-pm/pull/59) merged as `af83ff6fb291edd4c8924f75810e68bd79d57b8c`; destination `ai-pm-frontend/main@ea493973`; 296 history mappings verified; F-1/F-2 pass, F-3 14 skipped by retirement guard, F-4 r4 independent review PASS recommended; [result archive](../../../result/DEV-TASK-053/README.md) | Source cleanup completed separately: [ai-pm#60](https://github.com/Idevance/ai-pm/pull/60), merge `515e2d1c`; independent Frontend CI remains paused; release / publication / deployment remain separately gated |
| [DEV-TASK-069 — SJA-02 Background Service JWT Renewal Integration](DEV-TASK-069-sja-02-background-service-jwt-renewal.md) | **Completed** | Owner accepted 2026-12-18; independent exact-head review PASS; F-01/F-02 accepted as non-blocking P3 | [infra PR #76](https://github.com/Idevance/infra/pull/76) squash-merged as `879a267c781fff4a4c4678f64ff36c8047c5b8f1` from `aea10495`; exact-head CI 5/5 SUCCESS; no 2.0.0 release performed |

## Operating rules

1. Every Task must carry explicit `Status`, `Authorization`, `Last Updated`, `Execution Links`, and a dated status log.
2. Status transitions must be recorded in the Task file first, then reflected here and in `README.md`.
3. `In Progress` means authorized work is actually being performed; a created branch or open PR alone does not prove active Task execution.
4. `In Review` means a deliverable is submitted for a defined review/acceptance gate; it is not synonymous with an open PR.
5. `Completed` requires acceptance evidence, not merely merged code or green CI.
6. Never infer an exact SHA from an old snapshot. Refresh the linked PR/branch before any code write.
7. Keep implementation, security remediation and independent review as separately trackable Tasks when they have distinct owners or acceptance gates.



## DEV-TASK-027 Delivery lifecycle follow-up (Proposed / inactive)

The following six Tasks were registered from RUNTIME-02. **All are Proposed / Not Authorized**; this is a dependency plan, not an execution dispatch.

| Task | Status | Dependency / gate |
|---|---|---|
| [DEV-TASK-027-FOLLOWUP-01 — RUNTIME-02 independent review](DEV-TASK-027-FOLLOWUP-01-runtime02-independent-review.md) | Proposed · Authorized (read-only) | Independent reviewer verifies author-side scenarios A–D; distinguish MCP-claimed from SEM-dispatched |
| [DEV-TASK-027-FOLLOWUP-02 — SEM-backed runtime verification](DEV-TASK-027-FOLLOWUP-02-sem-backed-runtime-verification.md) | Proposed · Not Authorized | Real SEM-dispatched Run and release/compensation evidence; no SEM simulation presented as runtime fact |
| [DEV-TASK-027-FOLLOWUP-03 — Delivery lifecycle contract](DEV-TASK-027-FOLLOWUP-03-delivery-run-lifecycle-contract.md) | Proposed · Not Authorized | Depends on independent review and available SEM evidence; Owner approval required |
| [DEV-TASK-027-FOLLOWUP-04 — Accepted Delivery Run terminalization](DEV-TASK-027-FOLLOWUP-04-accepted-delivery-run-terminalization.md) | Proposed · Not Authorized | Implementation only after FOLLOWUP-03 contract approval and separate activation |
| [DEV-TASK-027-FOLLOWUP-05 — Rework TaskReady re-dispatch](DEV-TASK-027-FOLLOWUP-05-rework-taskready-redispatch.md) | Proposed · Not Authorized | Implementation only after FOLLOWUP-03 contract approval and separate activation |
| [DEV-TASK-027-FOLLOWUP-06 — Lifecycle regression and closeout](DEV-TASK-027-FOLLOWUP-06-delivery-lifecycle-regression-and-closeout.md) | Proposed · Not Authorized | Depends on review, approved contract, implementation/review of 04/05 and SEM verification where available |


## DEV-TASK-044 remediation children

| Task | Status | Dependency / gate |
|---|---|---|
| [DEV-TASK-046 — Team-wide authority channel fix](DEV-TASK-046-team-authority-channel-fix.md) | **In Review · Authorized** | Implemented at `e8cf431b`; current PR head `6c2250f1`; 124/124 regression checks; awaiting Task acceptance/review |
| [DEV-TASK-047 — Team-wide authority channel tests](DEV-TASK-047-team-authority-channel-tests.md) | **In Review · Authorized** | Implemented at `2b2af6dd`; 130 API + 10 service/repository tests pass |
| [DEV-TASK-048 — Team-wide authority independent review](DEV-TASK-048-team-authority-independent-review.md) | Proposed · Not Activated | Depends on 046/047; exact-head independent review |

## DEV-TASK-045 remediation child

| Task | Status | Dependency / gate |
|---|---|---|
| [DEV-TASK-049 — Project Member Owner authority fix](DEV-TASK-049-project-member-owner-authority-fix.md) | **In Review · Authorized** | Implemented at `dde41297`; 154 API + 12 service/repository + 333 workspace tests pass |


## Authority remediation status refresh — 2026-12-10

- PR #55 exact HEAD: `611964426b494ec9d560cc19372320f8df14d3ab`; OPEN, unmerged.
- DEV-TASK-046, DEV-TASK-047 and DEV-TASK-049 implementation/test deliverables are submitted In Review.
- PA-07 run `48560397745` and PA-08 run `48560397750` are SUCCESS on the exact head (PA-08 windows-mirror-lock SUCCESS is vacuous: its test no longer exists — DEV-TASK-043 F-2). Frontend CI run `48560397807` is queued; it is explicitly non-blocking by Owner instruction and is not claimed as passed.
- DEV-TASK-043 final independent review was delivered 2026-12-10 at the exact head with verdict **CHANGES_REQUIRED**; DEV-TASK-050's remediation and the `61196442` fixture fix independently passed verification.
- DEV-TASK-048 remains Proposed / Not Activated. No merge, deployment or release authorization is implied.


## Newly registered security follow-up — 2026-12-10

| Task | Status | Authorization | Finding / dispatch gate |
|---|---|---|---|
| [DEV-TASK-050 — Team-wide machine-channel read gaps](DEV-TASK-050-project-member-roster-channel-boundary.md) | **In Review** | Owner Authorized (bounded implementation/test/docs) | Implemented on ai-pm PR #55; final PR HEAD `9be98170` merged as `44bd2be6`; PA-07 `48560397745` / PA-08 `48560397750` passed at implementation HEAD `61196442`; final PR review reports PASS but independent reviewer provenance remains unverified | Owner Task acceptance; exact final-head criterion mapping and independent-review provenance remain open |


## DEV-TASK-014 implementation decomposition — downstream workstreams Proposed / inactive

[DEV-PLAN-007 — Runner Cleanup Implementation Decomposition](../plans/DEV-PLAN-007-runner-cleanup-implementation-decomposition.md) defines WS-0 through WS-7 and the dependency order from contract/evidence baseline, issuer and SEM contracts, content preservation, platform enforcement, conformance/fault injection to independent security review. V1.3 is the accepted design direction; V1.3.1 exact text is Owner-approved as the bounded amendment responding to DEV-REVIEW-023. DEV-TASK-056 is In Review (the unified WS-0 logical contract is Owner-confirmed — V0.2 with conditions C-1…C-5 as implemented by the exact V0.3 blob `e16dd376`, confirmed after DEV-REVIEW-026 PASS); DEV-TASK-057…063 remain non-implementation workstreams unless individually authorized. DEV-TASK-058 and DEV-TASK-061 are In Progress only within bounded documentation/specification scope; DEV-TASK-057 remains bounded Task Contract preparation. No implementation, API/Schema/migration, tests, R-2 platform probes, protocol freeze, host operation, physical cleanup, merge, release or deployment is authorized.


### DEV-TASK-014 WS-0 — Unified contract confirmed (V0.2 with conditions, as implemented by V0.3) / DEV-TASK-056 In Review

[WS-0 Cross-Repository Cleanup Contract and Evidence Baseline](../plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md) records identity ownership, lifecycle separation, event inventory and proof matrix across AI-PM/SEM/Windows Runner/Linux Runner. OR-01…OR-09 are Owner-approved. DEV-REVIEW-024 returned CHANGES_REQUIRED (bounded) on the exact [V0.1 unified logical contract candidate](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md) consolidating OR-01/02/05/06/07 and R-3/R-5/R-6/R-7; the Owner dispositioned ACCEPT WITH CHANGES and the [V0.2 bounded revision](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md) (commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`) incorporates UC-1…UC-12 under a priority/superset clause; V0.2 passed follow-up review (DEV-REVIEW-025, PASS WITH FOLLOW-UP) and is Owner-confirmed with conditions C-1…C-5; it is not a wire freeze. The C-4/C-5 bounded textual revision [V0.3](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) (commit `7277c32`, blob `e16dd37631edfba260c337c097b78c73672a7025`) implements FU-1…FU-6, the C-3 confirmation annotation and the two OR-05/OR-06 textual clarifications; it passed follow-up review ([DEV-REVIEW-026](../reviews/DEV-REVIEW-026-ws0-unified-contract-v0-3-follow-up-review.md), PASS) and is Owner-confirmed 2026-12-13, so the confirmed baseline reads as V0.2 with conditions as implemented by V0.3 (C-5's re-review precondition is satisfied; implementation authorization remains a separate gate). Critical implementation gap remains: AI-PM `sem_released_at` records Platform release-request disposition, not SEM release completion or Runner cleanup safety; OR-03 requires a distinct authoritative projection. DEV-REVIEW-023 R-1 adds stash/reflog/Git-topology preservation; R-2 blocks WS-3/WS-4 destructive enforcement pending platform capability evidence. Five component boundaries are evidence dimensions; the single Owner confirms the unified contract.


WS-0 Owner resolution package is approved: [DEV-PLAN-007 WS-0 Owner Resolution Package](../plans/DEV-PLAN-007-WS0-owner-resolution-package.md). OR-01…OR-09 remain the technical decision baseline. The [V1.3.1 Owner-approved amendments](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md) track R-1…R-16 and scenarios 56–67. One Owner makes the unified confirmation; optional LLM review is advisory. Protocol remains unfrozen.


## DEV-TASK-014 formal implementation task series — Proposed / Not Authorized

The Owner approved the DEV-TASK-013/014 design as the formal implementation design baseline and requested Task registration. Eight workstream Tasks are registered:

| Task | Workstream | Status | Gate |
|---|---|---|---|
| [DEV-TASK-056](DEV-TASK-056-ws0-contract-ratification-closeout.md) | WS-0 component evidence reconciliation / unified Owner confirmation | **In Review · Authorized (bounded documentation/read-only evidence)** | V1.3.1 exact text Owner-approved; targeted OR-01…OR-09 source evidence mapped across five boundaries; V0.1 dispositioned ACCEPT WITH CHANGES; V0.2 (commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef` / blob `b355709406893c0fbb660725bf14de9729b74c3f`) passed follow-up review DEV-REVIEW-025 and is Owner-confirmed with conditions C-1…C-5; the C-4/C-5 textual revision [V0.3](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) (commit `7277c32`, blob `e16dd37631edfba260c337c097b78c73672a7025`) passed follow-up review DEV-REVIEW-026 and is Owner-confirmed as the unified WS-0 logical contract baseline (read as V0.2 with conditions as implemented; C-5 re-review precondition satisfied); next gate: Owner Task acceptance; OR-03 release-completion, R-1 Git preservation and R-2 platform capability gates remain. [Interim report](../reports/DEV-TASK-056-ws0-interim-source-reconciliation-2026-12-12.md) |
| [DEV-TASK-057](DEV-TASK-057-ws1-ai-pm-cleanup-authorization-authority.md) | WS-1 AI-PM authorization authority / reservation ledger | **Proposed · Bounded preparation authorized（Owner 2026-12-13）** | [Task Contract V0.1](DEV-TASK-057-ws1-task-contract-v0.1.md) 已起草（DRAFT / NOT DISPATCHABLE）；N-4 跨主机身份语义 = OWNER_DECISION_REQUIRED；实现/Schema/测试/R-2 探针未授权 |
| [DEV-TASK-058](DEV-TASK-058-ws2-sem-cleanup-relay-release-evidence.md) | WS-2 SEM relay / release-completion evidence | **In Progress · Bounded specification only** | OR-03 V0.6 Proposed（DEV-REVIEW-029 整改版，唯一审查目标）：`StartedAndIncluded` 逐出 F5 成功前提（仅零启动 unbound 可 F5；已启动转 bound F4 或 `release_uncertain`）、Phase A F5 仅满足 gate 2（宿主 gate 3/§J.2/§J.3 独立）、双层序列分区与 ACK 闭环、R-13 恢复单调性、`execution_stream_id` sealed stream、终态不可逆；V0.5 为历史版本；待独立复核与 Owner 确认；callback/Inbox 仅逻辑设计；Phase B 依赖 SEM 2.0；代码/API/Schema/迁移未授权 |
| [DEV-TASK-059](DEV-TASK-059-ws3-windows-runner-cleanup-enforcement.md) | WS-3 Windows Runner enforcement | **Proposed · Not Authorized** | Unified contract + R-2 Windows mutation-exclusion/handle non-escape capability evidence + separate authorization |
| [DEV-TASK-060](DEV-TASK-060-ws4-linux-runner-cleanup-enforcement.md) | WS-4 Linux Runner enforcement | **Proposed · Not Authorized** | Unified contract + R-2 Linux mutation-exclusion/descriptor non-escape capability evidence + separate authorization |
| [DEV-TASK-061](DEV-TASK-061-ws5-content-inventory-git-preservation.md) | WS-5 content inventory / Git preservation | **In Progress · Bounded specification only** | R-1 调查已接受；Git preservation V0.5 Proposed（DEV-REVIEW-029 整改版，唯一审查目标）：S1–S7 严格映射、容器根 `NotApplicable` 绕过已封堵、R-16 Windows/Linux 子项状态矩阵扩充并封堵 `NotApplicable` 绕过、owner_generation 证据契约收紧、验收场景编号勘正、N-4 争议标的更正（仍 Owner 未决）；J.2–J.3 mutation-exclusion 与容器子资源边界保持；V0.4 为历史版本；实现/Schema/测试/平台探针未授权 |
| [DEV-TASK-062](DEV-TASK-062-ws6-cross-platform-conformance-fault-injection.md) | WS-6 integrated conformance / fault injection | **Proposed · Not Authorized** | WS-1…WS-5 exact candidates; isolated environment authorization |
| [DEV-TASK-063](DEV-TASK-063-ws7-independent-security-review-capability-signoff.md) | WS-7 independent security review / capability sign-off | **Proposed · Not Authorized** | WS-6 complete; genuinely independent reviewer |

**Important:** Design baseline approval is not implementation authorization. No code, API/DB schema, test, host, filesystem, physical cleanup, protocol freeze, PR merge, release or deployment action is authorized by these registrations. Current platform evidence still records V1.3 cleanup capability as **NOT DEMONSTRATED**.