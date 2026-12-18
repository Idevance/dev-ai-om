# Harness Task Contract — DEV-TASK-057: WS-1 AI-PM Cleanup Authorization Authority and Reservation Ledger

- Contract ID: `DEV-TASK-057-CONTRACT-V0.1`
- Status: **DRAFT — prepared under bounded documentation authorization; NOT DISPATCHABLE**
- Governing Task: [DEV-TASK-057](DEV-TASK-057-ws1-ai-pm-cleanup-authorization-authority.md)
- Prepared: 2026-12-14
- Authorization authority: Idevance Owner
- Preparation boundary: Task Contract text only. This document does not activate the Task or authorize implementation, tests, schema/API changes, dispatch, protocol freeze, host operations or cleanup.

## 1. Task Information

| Field | Value |
|---|---|
| Task ID / Type | DEV-TASK-057 / IMPLEMENTATION + VALIDATION + REVIEW (future execution stages remain separately gated) |
| Goal / Requirements / Work Items | DEV-GOAL-001; DEV-REQ-002; DEV-WI-002; DEV-TASK-013; DEV-TASK-014; DEV-PLAN-007 |
| Target repository | `Idevance/ai-pm` |
| Source baseline recorded by governing Task | `master@515e2d1c30dd61e7642d45058529b6fb6e503d34` |
| Relevant source snapshots | `workspace_reclamation.rs@f430ed9e`; `run_cleanup.rs@b3b7815b`; migration `0054@513b809d` |
| Governing design | Owner-approved V1.3.1 exact text blob `f9b794eee70b30f8a0b8626cf28002c702072ea7` |
| Unified logical contract | WS-0 V0.2 with conditions C-1…C-5 as implemented by V0.3 exact blob `e16dd37631edfba260c337c097b78c73672a7025` |
| Related decisions | DEV-DECISION-PACKAGE-006; DEV-DECISION-PACKAGE-007 §§6–8 |
| Related review | DEV-REVIEW-027 exact recorded blob `46288e094c8150f362d77d9f5f003607533b7afc` |
| Branch / expected starting HEAD | `master` / **must be refreshed and pinned before any future dispatch**; the recorded 2026-12-12 baseline is not presumed current |
| Related PR / issue | None established by this contract |
| Assigned Harness / reviewer | Not assigned; no dispatch authorized |
| Current Task status | Proposed · Bounded preparation authorized (Task Contract preparation only) |

## 2. Objective

Prepare a future, independently executable contract for the AI-PM business-authority portion of V1 cleanup. If separately authorized after all gates are met, the implementation work will establish AI-PM as the sole authority for canonical cleanup-resource identity, reservation, opaque authorization issuance/revocation/consume, cleanup fencing, durable reconciliation and audit.

The intended outcome is a fail-closed business authority that cannot be bypassed by legacy bookkeeping, lease expiry, stale ownership, uncertain state, or SEM/Runner assertions outside their authority.

Completion of this contract-preparation stage means only that a bounded draft exists and its unresolved gates are explicit. It does not mean the implementation Task is ready for dispatch.

## 3. Inputs and Context

### 3.1 Authoritative sources

1. `docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md` — Owner-approved exact text blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`.
2. `docs/dev/plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md` — exact Owner-confirmed blob `e16dd37631edfba260c337c097b78c73672a7025`; interpret as V0.2 with conditions C-1…C-5 implemented by V0.3.
3. `docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md`.
4. `docs/dev/decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md`.
5. `docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md`.
6. `docs/dev/reviews/DEV-REVIEW-027-dev-task-056-acceptance-evidence-audit.md`, especially §§7–8 and EA-1 / EA-2.
7. `docs/dev/tasks/DEV-TASK-056-ws0-contract-ratification-closeout.md` and the current DEV-TASK-057 record.
8. Relevant AI-PM source paths and migrations identified in the governing Task; all must be re-pinned to current repository HEAD before any future dispatch.

### 3.2 Verified facts and constraints

- V1 cleanup resource kinds are exactly `run_worktree` and `runner_execution_directory`; repository mirrors and caches are excluded at candidate, authorization and enforcement boundaries.
- AI-PM owns business eligibility, canonical `resource_id/resource_generation`, `owner_generation`, `cleanup_fencing_token`, reservation, authorization issuance/revocation/consume, durable Inbox and audit.
- SEM owns execution, delivery, binding and release sequencing; Runner owns local process and host facts; Repository/Git owns immutable Worktree identity and Git content lineage. These authorities and identifiers are not interchangeable.
- The legacy `workspace_reclamation` ledger is metadata-only candidate inventory. Its row ID and claim fields do not establish V1 resource identity or cleanup authority.
- **EA-1 correction:** both legacy ledgers carry their own claim token and lease: `delivery.task_run_cleanup.claim_token` (migration 0054) and `delivery.workspace_reclamation.claim_token` (migration 0055). Neither is OR-02 `cleanup_fencing_token`, a V1 reservation, or an authorization. This is the factual reading required for this contract; the Owner-confirmed V0.3 blob remains immutable and must not be edited by this Task.
- **EA-2 is a WS-2 runtime prerequisite**, not an AI-PM authority to invent SEM runtime facts. WS-1 must consume only authenticated, correctly scoped release-completion evidence defined by the governing contract; no current SEM callback/bound-runtime capability may be assumed.
- The inspected implementation evidence establishes gaps, not implementation readiness. The recorded source baseline is historical and must be refreshed before future dispatch.

### 3.3 Explicit unresolved Owner decision — N-4

`OWNER_DECISION_REQUIRED`. Do not choose either interpretation in this contract or in implementation:

- V0.3 §3.3 says a cross-host reconstruction is a distinct host-local cleanup resource and receives a fresh `resource_id` plus its initial generation.
- The same §3.3 discrimination rule says re-materialization of the same logical Worktree/execution-directory identity within the same attempt is a new `resource_generation` of the same `resource_id`.

The residual case is the same attempt and same logical Worktree identity reconstructed on another host. The two rules admit conflicting readings for that case. The Owner must decide whether it is a new resource or a new generation of the existing resource. Do not infer continuity from content, branch, path, commit, or matching UUID-like values. Until the Owner records an explicit disposition against the exact question, any affected operation must remain blocked/fail-closed and the contract is not dispatchable.

### 3.4 Assumptions and unknowns

- No current V1 reservation/authorization/consume implementation is established by the cited source evidence.
- Current schema, API, test and migration state after the recorded baseline is unknown to this draft.
- Exact implementation design details not settled by V1.3.1 + WS-0 V0.3 must be raised as proposed design questions, not silently invented by an executor.
- The exact test commands, CI workflows and service fixtures must be refreshed from the target repository before any future dispatch.

## 4. Scope, Non-goals, Risk and Impact

### 4.1 Conditional future implementation scope

Only after separate explicit Owner authorization and all dispatch gates are satisfied, a future WS-1 execution may cover:

1. Canonical `resource_id/resource_generation` registry and uniqueness/integrity rules.
2. Transactional exclusive reservation scoped to the canonical resource generation and required physical-overlap/provisioning interlocks.
3. Opaque online authorization-handle lookup, scope validation, expiry, revocation and atomic consume.
4. Durable reservation/claim lifecycle, cleanup fencing, evidence-driven terminalization and reconciliation.
5. Fail-closed handling of stale, unknown, inaccessible, conflicting and uncertain states.
6. Metadata-only treatment of legacy reclamation inventory; explicit exclusion of repository mirrors/caches from every V1 destructive eligibility boundary.
7. Auditability, idempotency, replay/conflict handling and restart/failure recovery.
8. Tests and evidence for the above, under a separately approved verification baseline.

### 4.2 Explicit non-goals

- No SEM or Runner implementation, except separately approved contract integration points.
- No physical cleanup, production/shared database operation, host access or filesystem mutation.
- No repository cache/mirror cleanup.
- No automatic reservation release based only on lease expiry, transport state, missing evidence or uncertain state.
- No redefinition of V1.3.1 or WS-0 V0.3 authority, identity, event, sequencing or fail-closed semantics.
- No resolution of N-4 by the Harness.
- No editing of immutable Owner-confirmed V0.3, V1.3.1 or decision-package blobs.
- No protocol freeze, merge, release or deployment.

### 4.3 Risk and impact

The future implementation controls destructive eligibility and one-time authority over workspace cleanup. Incorrect identity/generation mapping, non-atomic reservation/consume, stale authorization, incorrect overlap evaluation, or a false terminalization can cause data loss or cross-resource cleanup. The safe failure mode is to retain the resource and mark it Held/NotEligible or unresolved.

This current preparation has no production impact and changes documentation only. A future implementation would affect AI-PM persistence and cleanup authorization and requires its own explicit Owner authorization, schema/API review, exact-head validation and independent review.

### 4.4 Reversibility

This draft is reversible by reverting its documentation commit. No database, runtime, host, filesystem or external side effect is permitted in the current stage.

## 5. Authorization and Safety Boundaries

### 5.1 Allowed now

- Prepare and revise this Task Contract as documentation in `Idevance/dev-ai-om`.
- Read the authoritative design, decisions, review evidence and existing Task records.
- Record exact revisions, unresolved questions, acceptance criteria and future verification requirements.
- Update the DEV-TASK-057 documentation pointer/status log to identify this draft, without changing Task status or authorization.

### 5.2 Prohibited now

- Any source-code, API, DB schema, migration, test or configuration change in AI-PM or any other implementation repository.
- Test execution that mutates filesystems, host operations, platform probes, physical cleanup or production/shared DB operations.
- Agent assignment, Harness dispatch, external notification, PR creation/update/approval/merge, protocol freeze, release or deployment.
- Changing DEV-TASK-057 status, acceptance checkboxes, Owner decisions, WS-0 confirmed blobs, or any other Task status.
- Choosing or implying a resolution for N-4.
- Treating this draft as implementation authorization.

### 5.3 Stop and escalate

Stop without proceeding if:
- the exact Owner-approved V1.3.1 or V0.3 source blob cannot be verified;
- N-4 is implicitly resolved by a source change, assumption or proposed schema;
- EA-1 is represented as though only one legacy ledger carries `claim_token`;
- any legacy claim token is treated as `cleanup_fencing_token` or V1 authorization;
- a mirror/cache can enter V1 destructive eligibility;
- reservation/consume atomicity, physical overlap, provisioning interlock or uncertain-state handling cannot be expressed without changing an approved invariant;
- the current source baseline materially differs from the recorded baseline;
- a proposed step requires authority beyond this documentation-only preparation.

## 6. Execution Plan

**Current authorized stage — contract preparation only:**

1. Verify the governing Task, V1.3.1 exact text blob, V0.3 exact blob, decision packages and DEV-REVIEW-027.
2. Reconcile the contract text with EA-1 and explicitly preserve N-4 as `OWNER_DECISION_REQUIRED`.
3. Define future scope, non-goals, stop conditions, acceptance criteria and evidence requirements without inventing unresolved design decisions.
4. Record the draft link in DEV-TASK-057; keep the Task status Proposed and do not dispatch.
5. Submit the draft for Owner review. Wait for explicit decisions on N-4, EA-1 revision handling and any remaining prerequisite/authorization gates.

**Future stage — not authorized by this contract:**

No implementation execution plan is activated. If the Owner later authorizes implementation, the coordinator must issue a new dispatch-ready revision with refreshed source/test/CI baselines, exact scope and separate authorization evidence. The Harness must not infer this future authorization from this draft.

## 7. Verification Baseline

| Baseline dimension | Current recorded position | Dispatch requirement |
|---|---|---|
| Source | AI-PM `master@515e2d1c30dd61e7642d45058529b6fb6e503d34`; selected file blobs in DEV-TASK-057 | Refresh exact current HEAD and all relevant file/migration blobs; stop on drift |
| Governing contract | V1.3.1 blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`; WS-0 V0.3 blob `e16dd37631edfba260c337c097b78c73672a7025` | Re-fetch exact blobs and verify Owner confirmation remains authoritative |
| Behavior | Legacy ledgers are metadata/claim bookkeeping only; no V1 authority may be inferred | Re-audit current implementation and record observed behavior against each invariant |
| Tests / CI | No current test command, result or CI run is established by this draft | Discover exact relevant tests, required services/fixtures, workflows and last-known CI from refreshed target HEAD; do not claim tests passed |
| Environment | Not pinned | Record OS/toolchain, DB/service versions and safe fixture assumptions before dispatch |
| Design gates | N-4 unresolved; EA-1 correction required as an input; EA-2 belongs to WS-2 prerequisite tracking | Owner disposition and exact prerequisite evidence must be linked |
| Exit criteria | Defined in §8 | Every applicable criterion must have exact evidence; unknown remains blocked |

Coverage categories for any future implementation are all **Applicable**: normal reservation/issuance/consume; failure and rollback; identity/generation boundaries; stale/concurrent claims; permission and authority separation; idempotency/replay/conflict; restart/reconciliation; physical overlap and provisioning interlock; legacy mirror/cache exclusion; audit; migration/schema compatibility; documentation and evidence consistency. Exact commands and fixtures remain to be pinned during authorized pre-dispatch baseline refresh.

## 8. Acceptance Criteria

These criteria describe the future implementation Task and do not grant authority to execute it.

| ID | Criterion | Verification / evidence required |
|---|---|---|
| A1 | WS-0 exact logical contract and V1.3.1 governing design are pinned and confirmed | Exact blobs, Owner decision records and independent source verification |
| A2 | N-4 has an explicit Owner disposition for the cross-host same-attempt reconstruction case | Owner decision linked to exact question; no inference by implementer |
| A3 | Canonical resource identity and generation rules are implemented without conflating resource, owner, binding or cleanup-fencing epochs | Schema/model/source mapping and boundary tests |
| A4 | Duplicate reservations are transactionally prevented for the applicable resource generation and overlap scope | Transaction/concurrency tests and database evidence |
| A5 | Authorization handles are opaque, correctly scoped, revocable/expirable and atomically consumed once | Positive, negative, replay and race tests |
| A6 | Unknown, stale, conflicting and uncertain states fail closed and cannot free reservations automatically | Failure/restart/reconciliation tests and state-transition evidence |
| A7 | Legacy ledgers remain metadata-only; both legacy claim tokens remain distinct from V1 cleanup fencing and authorization | Migration/source audit and regression tests; EA-1 factual correction reflected in future bounded documentation without rewriting confirmed blobs |
| A8 | Repository mirrors/caches are excluded at candidate, authorization and enforcement boundaries | Source-level path audit and negative tests |
| A9 | Audit and evidence correlate exact resource/generation, reservation, authorization, cleanup attempt and terminal disposition | Durable audit records and reconciliation tests |
| A10 | Independent review confirms invariants and exact-head evidence | Reviewer identity, exact reviewed commit set, findings and disposition |
| A11 | All residual limitations and unimplemented cross-system dependencies are explicit | Evidence matrix and final report; no claim that WS-2/Runner gates are satisfied by WS-1 |

## 9. Evidence Requirements

For any future authorized execution, preserve:
- repository, branch, exact base/final HEAD and worktree status;
- exact governing contract/decision blobs and all relevant source/migration/test blobs;
- commands actually executed, exit codes, environment and required services;
- test names/counts/results and exact CI run identifiers, distinguishing local tests from GitHub CI;
- transaction/concurrency evidence for reservation and consume linearization;
- state-transition, replay, restart and reconciliation evidence;
- negative evidence for legacy-token separation and mirror/cache exclusion;
- changed-file list, diff summary, deviations, skipped checks and unresolved risks;
- independent reviewer identity and exact reviewed commit set.

Never include credentials, tokens, private keys, connection-string secrets or personal data in reports.

## 10. Delivery Report

A future Harness report must use the Harness Task Dispatch Contract §2.10 format and include:

- Task ID / title; repository / target; branch / base / final HEAD; worktree and PR state; execution environment.
- Acceptance-criteria result matrix with evidence links.
- Every command/check actually run, whether executed, exit code and result.
- Production, test, schema/migration and documentation file changes.
- Commits, pushes and PR actions (if separately authorized).
- Deviations, blocked/skipped checks, limitations and unresolved Owner decisions.
- Final execution status: `PASS`, `BLOCKED`, `FAILED` or `SCOPE_VIOLATION`.

The Harness reports execution status only; it cannot approve the design, resolve N-4, change authorization or provide Owner acceptance.

## 11. Follow-up Workflow

1. Submit this non-dispatchable draft to the Idevance Owner for review.
2. The Owner must decide N-4 explicitly and determine the handling/scheduling of the EA-1 bounded correction; this contract does not make either decision.
3. Confirm the relevant DEV-TASK-056 closeout/prerequisite state and any WS-2/WS-5 interface dependencies that materially affect WS-1.
4. Only after those gates and separate implementation/schema authorization are recorded may the coordinator refresh the exact source/test/CI baseline and issue a dispatch-ready contract revision.
5. Future execution results require independent review and the applicable Owner acceptance. No merge, release, deployment, protocol freeze or physical cleanup is implied.

## Change History

- 2026-12-14 — V0.1 drafted under DEV-TASK-057's bounded Task-Contract-preparation authorization. Incorporates WS-0 V0.3 exact blob, V1.3.1 exact blob, DEV-REVIEW-027 EA-1 correction and N-4 unresolved status. Not dispatchable; no implementation or test authorization.
