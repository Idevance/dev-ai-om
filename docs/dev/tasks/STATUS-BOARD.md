# Task Status Board

- Last Updated: `2026-12-09`
- Purpose: concise operational view of active work, blockers and dispatch readiness.
- Authority: each individual `DEV-TASK-*.md` file is the canonical status record. This board and the Task Register are navigation/read-model documents; when they disagree, reconcile them against the Task file and execution evidence.
- Status and Authorization are independent. A status never grants permission to execute, merge, deploy, release or mutate shared/production data.

## Active execution

| Task | Status | Authorization | Execution / evidence | Next gate |
|---|---|---|---|---|
| [DEV-TASK-027 — Domain Object Inventory and Cross-Repository Sharing Audit](DEV-TASK-027-domain-object-audit.md) | **In Progress** | Authorized (read-only implementation-repo audit; dev-ai-om documentation writes) | WorkPackage Persistence Specification V1.1 approved as design baseline; PC/ProjC/KB implementation baseline recorded at ai-pm master `1e85c77d`; domain inventory review and Outbox/runtime/API evidence remain open | Complete Requirement Owner + Milestone consumer audit; DTO matrix; Outbox replay/unknown-version evidence; independent review |
| [DEV-TASK-038 — TEAM-COLLAB-GREENFIELD-001 Project-Team Ownership](DEV-TASK-038-team-collab-greenfield-implementation.md) | **In Progress** | Authorized (implementation/validation/docs only) | [ai-pm#55](https://github.com/Idevance/ai-pm/pull/55), HEAD `196100922dfbe89a06860218aeec00b6457a0699`, Open/unmerged; HEAD `dd51e4b8e7b52e56f8c297e6e386b820ec143fa3`: nine fixture failures patched; PA-07 unit+integration green; PA-08 Linux doctests+Windows mirror green, public-registry build blocked only by rustfmt; Linux archive running; Frontend queued | Fix exact-head CI failures; complete independent review; Owner acceptance of DEV-TASK-030 and separate merge authorization |
| [DEV-TASK-022 — Runner Evidence to AI-PM Cognition Integration Design](DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md) | **In Progress** | Authorized (design/documentation only) | 2026-12-09 live refresh/reconciliation accepted and archived in `result/DEV-TASK-022/`; V1.2 remains Draft candidate; ODR-01…07 unresolved | Owner disposition of ODR-01…07; upstream SEM/Runner gates per ledger §12.6; later design closure/review |



| [DEV-TASK-040 — KB Independent Service and Repository Boundary Design](DEV-TASK-040-kb-independent-service-repository-design.md) | **In Progress** | Authorized (documentation/design only) | [Boundary V1](../../designs/KB-INDEPENDENT-SERVICE-AND-REPOSITORY-BOUNDARY-V1.md); [DEV-PLAN-010](../plans/DEV-PLAN-010-kb-service-and-repository-separation-v1.md); branch `docs/kb-independent-service-boundary-v1` | Independent review and Owner acceptance; no implementation authority |

## In Review

| Task | Status | Authorization | Review / acceptance gate |
|---|---|---|---|
| [DEV-TASK-008 — Harness Task Dispatch Contract](DEV-TASK-008-harness-task-dispatch-contract.md) | **In Review** | Authorized (documentation only) | Independent review of migrated standard; standard itself remains Proposed until explicit activation |
| [DEV-TASK-016 — SEM Submit / Run Claim Concurrency Fix](DEV-TASK-016-sem-submit-claim-race-fix.md) | **In Review** | Authorized (bounded source fix/validation) | Validation evidence recorded; final Task acceptance pending |
| [DEV-TASK-017 — Harness Dispatch Contract Review Remediation](DEV-TASK-017-harness-task-dispatch-contract-review-remediation.md) | **In Review** | Authorized (documentation only) | Independent review of migrated remediation record |
| [DEV-TASK-019 — S04 Task Plan UI Governance Design](DEV-TASK-019-s04-task-plan-ui-governance-design.md) | **In Review** | Authorized (design only) | Independent design review and closure; no implementation authority |
| [DEV-TASK-023 — SEM Data Channel R3 Concurrency Remediation](DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md) | **In Review** | Authorized (R3 remediation/validation only) | R3 exact-head review passed; protocol/merge gates remain external |
| [DEV-TASK-039 — Task Lifecycle Normalization](DEV-TASK-039-task-lifecycle-normalization.md) | **In Review** | Authorized (dev-ai-om documentation only) | All registered Task records have canonical metadata/status logs; README, template and board reconciled | Owner confirms whether DEV-TASK-009/015 are intentionally absent or require restoration |
| [DEV-TASK-030 — Team Collaboration Security Boundary Closure](DEV-TASK-030-team-collab-security-boundary-closure.md) | **In Review** | Authorized (implementation/validation/docs; PR #57 merge authorized and completed) | [ai-pm#57](https://github.com/Idevance/ai-pm/pull/57) merged into `feat/team-wide-collaboration-greenfield` as `196100922dfbe89a06860218aeec00b6457a0699`; independent exact-head review **PASS** (46/46 targeted tests; no unresolved P0/P1); no GitHub Actions run/status was returned for merge commit | Owner Task acceptance; PR #55 remains separate and unmerged |

## Ready / authorized, not yet executing

| Task | Status | Authorization | Start condition |
|---|---|---|---|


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
| [DEV-TASK-041 — KB Public Contract and Boundary Closure](DEV-TASK-041-kb-public-contract-and-boundary-closure.md) | DEV-TASK-035/031/027/030/036 closure; reconcile upstream decisions |
| [DEV-TASK-042 — KB Repository and Service Foundation](DEV-TASK-042-kb-repository-and-service-foundation.md) | DEV-TASK-041 accepted + explicit repository creation authorization |
| [DEV-TASK-043 — Extract KB Domain from AI-PM](DEV-TASK-043-kb-domain-extraction-from-ai-pm.md) | DEV-TASK-041 + DEV-TASK-042 + fresh source audit |
| [DEV-TASK-044 — KB Git Canonical Content and Database Projections](DEV-TASK-044-kb-git-canonical-content-and-projections.md) | DEV-TASK-041–043 accepted |
| [DEV-TASK-045 — KB Data Migration and Legacy Knowledge Classification](DEV-TASK-045-kb-data-migration-and-legacy-classification.md) | DEV-TASK-044 + validated Team ownership map + explicit cutover approval |
| [DEV-TASK-046 — Integrate AI-PM as a KB Service Consumer](DEV-TASK-046-ai-pm-kb-consumer-integration.md) | DEV-TASK-041–045 accepted or explicitly dispositioned |
| [DEV-TASK-047 — KB Operations, Security and Cutover Validation](DEV-TASK-047-kb-operations-security-and-cutover-validation.md) | DEV-TASK-042–046; separate deployment approval |
| [DEV-TASK-036 — Cross-Repository Integration Contracts](DEV-TASK-036-cross-repository-integration-contracts-design.md) | Refresh DEV-TASK-002/003/004/006 baselines and reconcile Domain Object boundaries |
| [DEV-TASK-037 — AI Collaboration and Task Execution Workflow](DEV-TASK-037-ai-collaboration-task-execution-workflow-design.md) | DEV-TASK-031 + DEV-TASK-032 + DEV-TASK-036 |
| [DEV-TASK-028 — Project Cognition Bootstrap / Intake Recovery](DEV-TASK-028-project-cognition-bootstrap-read-model-and-intake-recovery.md) | Remains inactive until its explicit reactivation gate is met |

## Recently completed

| Task | Status | Evidence |
|---|---|---|
| [DEV-TASK-024 — SEM SDK Workspace Consolidation](DEV-TASK-024-sem-sdk-workspace-consolidation.md) | **Completed** | AI-PM PR #53 and SEM PR #36 merged; PA-07/PA-08 passed |
| [DEV-TASK-025 — Artifact SDK Workspace Consolidation](DEV-TASK-025-artifact-sdk-workspace-consolidation.md) | **Completed** | AI-PM PR #53 and Artifact Service PR #36 merged; PA-07/PA-08 passed |

## Operating rules

1. Every Task must carry explicit `Status`, `Authorization`, `Last Updated`, `Execution Links`, and a dated status log.
2. Status transitions must be recorded in the Task file first, then reflected here and in `README.md`.
3. `In Progress` means authorized work is actually being performed; a created branch or open PR alone does not prove active Task execution.
4. `In Review` means a deliverable is submitted for a defined review/acceptance gate; it is not synonymous with an open PR.
5. `Completed` requires acceptance evidence, not merely merged code or green CI.
6. Never infer an exact SHA from an old snapshot. Refresh the linked PR/branch before any code write.
7. Keep implementation, security remediation and independent review as separately trackable Tasks when they have distinct owners or acceptance gates.
