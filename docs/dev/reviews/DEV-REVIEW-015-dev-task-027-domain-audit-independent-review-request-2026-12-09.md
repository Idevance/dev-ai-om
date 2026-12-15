# DEV-REVIEW-015 — DEV-TASK-027 Domain Object Audit Independent Review Request

- Date prepared: 2026-12-09
- Review type requested: **Independent hostile source / migration / contract evidence review**
- Status: **REQUEST PACKAGE ONLY — NOT A REVIEW RESULT — NOT TASK ACCEPTANCE**
- Target source repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Exact source baseline: [`1e85c77d75cf145838f1068f3c1850fe07261f3d`](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Documentation repository: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om)
- Scope: review the evidence and conclusions of DEV-TASK-027; do not implement or modify source.

## 1. Independence requirement

The reviewer must not be the author of the audited reports and must independently inspect the pinned source baseline. An author-side consistency check, including the existing DEV-REVIEW-005 / DEV-REVIEW-014 analyses, does **not** satisfy this review request.

The reviewer should produce a separate review record with:
- exact source and documentation commit baselines;
- files/queries/commands independently inspected;
- finding ID, severity, exact evidence, impact, and required correction;
- explicit pass/fail/partial verdict for every review criterion below;
- a statement that no source, database, migration, PR, release or deployment was modified.

Do not accept the task merely because the reports are internally consistent or links resolve.

## 2. Documents under review

### 2.1 Main task and baseline evidence

- [DEV-TASK-027 canonical task record](../tasks/DEV-TASK-027-domain-object-audit.md)
- [Domain Object Inventory and Cross-Repository Sharing Analysis](../../capabilities/audits/IDEVANCE-DOMAIN-OBJECT-INVENTORY-2026-12-08.md)
- [Domain Object Sharing Analysis](../../capabilities/audits/IDEVANCE-DOMAIN-OBJECT-SHARING-ANALYSIS-2026-12-08.md)
- [PC / ProjC / KB Implementation Baseline](../../capabilities/audits/IDEVANCE-PC-PROJC-KB-IMPLEMENTATION-BASELINE-2026-12-09.md)
- [WorkPackage Persistence Specification V1.1](../plans/DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md)

### 2.2 New 2026-12-09 source audit tranches

- [Requirement Owner and Milestone Consumer Audit](../../capabilities/audits/DEV-TASK-027-REQUIREMENT-MILESTONE-CONSUMER-AUDIT-2026-12-09.md)
- [Task Producer and Transport Contract Matrix](../../capabilities/audits/DEV-TASK-027-TASK-PRODUCER-AND-TRANSPORT-CONTRACT-MATRIX-2026-12-09.md)
- [Outbox Producer Payload vs Wire Contract Matrix](../../capabilities/audits/DEV-TASK-027-OUTBOX-PRODUCER-PAYLOAD-MATRIX-2026-12-09.md)
- [Core Delivery Schema Integrity and Guard Trace](../../capabilities/audits/DEV-TASK-027-CORE-DELIVERY-SCHEMA-INTEGRITY-2026-12-09.md)
- [KB / PC / ProjC Schema Integrity and Authority Trace](../../capabilities/audits/DEV-TASK-027-KB-PC-PROJC-SCHEMA-AUTHORITY-TRACE-2026-12-09.md)
- [Active Migration Inventory](../../capabilities/audits/DEV-TASK-027-ACTIVE-MIGRATION-INVENTORY-2026-12-09.md)
- [Design / ADR / TaskPlan Schema Integrity and Authority Audit](../../capabilities/audits/DEV-TASK-027-DESIGN-PLAN-SCHEMA-AUTHORITY-AUDIT-2026-12-09.md)
- [Team / Product / Project Ownership and Authorization Boundary Audit](../../capabilities/audits/DEV-TASK-027-TEAM-PRODUCT-PROJECT-AUTHORIZATION-AUDIT-2026-12-09.md)
- [Repository Import / Discovery Domain Integrity and Lifecycle Audit](../../capabilities/audits/DEV-TASK-027-REPO-IMPORT-DISCOVERY-LIFECYCLE-AUDIT-2026-12-09.md)
- [Issue / Risk / Blocker / Task Revision / Goal Schema Audit](../../capabilities/audits/DEV-TASK-027-ISSUE-RISK-BLOCKER-TASK-REVISION-GOAL-SCHEMA-AUDIT-2026-12-09.md)
- [TaskRun / Delivery / Issue-Risk Authorization Audit](../../capabilities/audits/DEV-TASK-027-TASKRUN-DELIVERY-ISSUERISK-AUTHORIZATION-AUDIT-2026-12-09.md)
- [Outbox Contract and Delivery Readiness Audit](../../capabilities/audits/IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md)
- [Outbox runtime evidence report](../reports/DEV-TASK-027-outbox-runtime-evidence-2026-12-09.md)

### 2.3 Existing review records — scope distinction

- DEV-REVIEW-001 is an independent review of WorkPackage Persistence Specification V1.0, not this entire source audit.
- DEV-REVIEW-006 reviews the WorkPackage Application Service Contract, not all current implementation evidence.
- DEV-REVIEW-005 and DEV-REVIEW-014 are explicitly author-side analyses, not independent reviews.
- Other DEV-REVIEW-001…014 records may contain relevant design findings, but do not substitute for this exact DEV-TASK-027 review.

## 3. Required independent checks

### A. Source baseline and reproducibility

1. Verify the exact source commit exists and is the commit cited by every new report.
2. Re-fetch all cited source files at that SHA; do not substitute current `master` or a PR branch.
3. Confirm all relevant migration files from `0001_baseline.sql` through `0062` were considered where a report claims chain-wide absence.
5. Confirm source inspection and runtime evidence are clearly separated.

### B. Requirement Owner and Milestone

1. Independently verify whether any Requirement Owner/responsibility representation exists in all migrations, schema tables, Rust models, REST DTOs, MCP tools and UI.
2. Challenge the distinction between creator/editor/approver/confirmer/Task assignee and Accountable Owner.
3. Verify Milestone's columns, FKs, status handling, Task relation and `SignAcceptance` path.
4. Verify the Task context projection's latest Requirement revision semantics and its limitations.

### C. Task producers and transport contracts

1. Reproduce the four physical Task-row creation implementations and distinguish them from the five upstream business producer paths.
2. Verify REST and Discovery share `pm_write::create_task`; command single/batch and TaskPlan materialization are separate writers.
3. Verify Repository Import emits a proposal/command and does not itself insert Task rows.
4. Verify no MCP Task-create tool exists at the pinned server/tool registry.
5. Verify administrative Task classification is absent and the audit does not infer it from actor/assignee/links.
6. Independently compare backend Rust DTOs, REST routes, ProjectCommand, TaskDraft, PlanTaskDraft, MCP tool args and frontend TypeScript types. Confirm whether frontend omissions are intentional projections or actionable parity gaps.
7. Confirm the absence of a public AI-PM Domain SDK from the pinned Cargo workspace, without confusing SEM/Artifact SDK clients or internal `kb-pc-contracts` with one.

### D. Outbox wire contracts and runtime

1. Compare all 16 `EventContract.payload_fields` entries with actual producer JSON and consumer field reads.
2. Specifically verify the `pc.decision.submitted` mismatch: declared `decision` vs generic Intake producer's `source_ref`.
3. Verify undeclared `task_ref`, `source_ref`, `error_detail`, and optional `request_id` claims against exact producer/consumer source.
4. Verify `pc.conflict.detected` and `pc.evidence_requested` producer absence and registered consumer behavior.
5. Reproduce the 32/32 existing integration test count at the exact source baseline if the report provides sufficient raw logs/commands; otherwise classify it as report-only evidence.
6. Verify disposable database isolation and that the application/runtime development database was not modified.
7. Preserve the negative result: unsupported-version test coverage is absent. Do not convert this into a pass.
8. Verify the two known defects remain present: dispatch does not validate persisted schema_version; claim SQL errors are mapped to Idle.
9. Assess whether replay/idempotency tests actually cover all event families or only selected paths.

### E. Schema, FK, CHECK, trigger and application guard trace

1. Independently verify all schema claims for Requirement, Requirement Revision, Confirmation, Requirement Acceptance Criterion, Milestone, Task, Task Requirement, Task Dependency, Task Revision and Work Item.
2. Independently verify KB/PC/ProjC schema/authority claims, especially the final ProjC state (18 PKs, 19 UNIQUE constraints, 79 FK edges) and the explicitly registered four PC-only D-3 relationship-guard exceptions.
2. Verify whether Requirement Acceptance Criterion has FKs to Requirement and `established_in_revision_id`; verify Task Revision ownership FKs and pointer/run same-Task constraints.
4. Verify whether Task Revision immutability is trigger-enforced or only application no-write-path/test enforced.
4. Verify Task Requirement PK cardinality and whether multiple revisions of one Requirement can be linked to one Task.
5. Verify Task Dependency's DB constraints vs application advisory lock / cycle detection.
6. Verify Work Item relation endpoint tenant validation in both DB and application helper; do not assume caller context proves same-tenant endpoints.
7. Independently verify the 12 Design/Plan tables' lack of DB PK/FK constraints against migrations 0010/0011 and the pinned constraint inventory; distinguish intentional application guards from missing DB identity/referential constraints.
8. Reproduce or refute the TaskPlan baseline-gate bypass: create_plan permits same-project superseded baseline, request_plan_approval does not recheck frozen status, and materialize_plan copies the baseline to Task without revalidation; compare with pm_write::create_task and pm-ai decomposition admission.
9. Assess the split-transaction Plan approval path: apply_plan_decision commits separately before the approval row is finalized; determine whether a failure can leave Plan decided / Approval pending and whether recovery is idempotent.
10. Verify partial TaskPlan materialization semantics: with an approved revision where T002 depends on T001, materialize only T002 before T001 exists. The current source appears to skip the dependency edge when its prerequisite is absent from `key_to_task`, without rejecting the subset. Determine whether this can create a Task graph that differs from the approved Plan and whether `prepare_handoff` can miss the omitted dependency. Test prerequisite-first partial materialization and retry after the prerequisite exists.
11. Confirm the report's bounded scope; it must not be described as a full 16-schema / 200+ table reconciliation.
12. Independently verify accepted DR-PA-04 versus source: migration 0041 retains owner/member, bootstrap seeds owner, Project Members REST API still grants/revokes/transfers, and REST/MCP/retrieval visibility still depends on core.project_member.
13. Verify OPEN-6 remains unresolved and that no implementation may infer Product Member → Project read or KB access. Assess whether the current legacy project_member visibility path violates the accepted fail-closed boundary.
14. Verify Team/Product/Project tenant-composite FK gaps, one-Team-per-Tenant service-only invariant, Owner protections, and ProductProjectLink soft-withdraw/authorization semantics.
15. Verify RepoImport/Discovery composite FK coverage, proposal-only Delivery boundary, multi-repository partial failure behavior, F3 human-direct versus Agent-relayed Finding semantics, and orchestrator session locking.
16. Reproduce or refute the RepoImport cancellation race: cancel_import allows draft_ready/proposed; final draft_ready, propose_import proposed, and advance_import_after_decision applied/rejected updates do not all guard the current cancelled state. Distinguish the existing cancel-before-worker-start test from an in-flight cancellation test.

### F. Overall conclusions and extraction decision

1. Determine which findings are fully supported, partially supported, stale, duplicated or overstated.
2. Identify any source facts that contradict the proposed WorkPackage model or the current extraction plan.
3. State whether DEV-TASK-027 is ready to close. A pass requires all task-defined audit deliverables, not only the new tranches.
4. Do not authorize DEV-TASK-031, implementation, migrations, PR merge, release or deployment. Those are separate gates.

## 4. Mandatory negative/known findings to preserve

- No first-class Requirement Accountable Owner exists at the pinned baseline.
- WorkPackage is not an implemented aggregate in AI-PM at the pinned baseline.
- The 12 Design/Plan tables introduced by migrations 0010/0011 have UUID id columns but no database PK/FK constraints; validate this against the pinned source.
- The TaskPlan public create/approve/materialize path may bypass the frozen-baseline gate enforced by the AI decomposition path; this is a candidate finding awaiting independent reproduction.
- TaskPlan approval state mutation and approval-row finalization occur in separate transactions; assess the failure window.
- RepoImport cancellation is only partially protected: set_stage/fail_import guard cancelled, but later unconditional status writers may resurrect it after an in-flight cancel.
- Accepted DR-PA-04 abolishes Project human owner/member roles, but the pinned source still seeds and authorizes those rows; OPEN-6 remains unresolved.
- No explicit administrative Task producer/classification field exists.
- Task creation is not a single writer funnel.
- MCP is not a Task planning/creation writer at this baseline.
- The 16-event wire catalog does not fully match actual producer/consumer payloads.
- `pc.decision.submitted` currently lacks its declared `decision` field.
- Unsupported Outbox schema-version rejection coverage is absent.
- Two Outbox implementation defects remain unchanged.
- Core schema audit is bounded, not exhaustive.
- DEV-TASK-027 remains In Progress until independent review and all remaining task gates are resolved.



### G. TaskRun / Delivery integrity and Issue-Risk authorization

1. Verify TaskRun's composite tenant/project and project/task FKs, partial unique active-run indexes and attempt-number uniqueness. Do not overstate TaskRun as lacking ownership guards.
2. Verify TaskRunRepository's Run FK and Project/Repository composite FKs; determine whether a row can pair a Run from Project A with a repository snapshot from Project B because `(run_id,project_id)` is not composite-bound.
3. Verify TaskRepositoryCommit's project/run/repository/tenant composite FKs, per-run repository uniqueness and ON DELETE RESTRICT; assess the missing FK to the matching TaskRunRepository snapshot and the compensating `submit_delivery` checks.
4. Verify TaskRunFailure, TaskRunCleanup, TaskRunExecutionAuthorization and TaskRunEvent ownership/reference/immutability boundaries; distinguish deliberate no-FK event-ledger design from accidental omissions.
5. Verify delivery manifest view semantics and API visibility checks on project, task and run read routes.
6. **Priority adversarial check:** Issue/Risk/Blocker ID-scoped transitions appear to omit `require_project_visible`, unlike create/list handlers. Reproduce with two Projects in one Tenant and a human principal who belongs only to Project A attempting to resolve/cancel an Issue, mitigate/close a Risk, and clear a Blocker in Project B. Confirm whether human-principal-only + tenant-scoped object lookup permits mutation.
7. Verify existing tests reject Agent principals but do not cover same-Tenant non-member human mutation; inspect any route-level tests elsewhere before claiming test absence.
8. Give IRBA-01 an explicit severity and required fail-closed correction. Do not implement it as part of this review or DEV-TASK-027.

## 5. Review output template

The independent reviewer should create a new record under `docs/dev/reviews/` with:

1. Review metadata and exact baselines.
2. Independence declaration.
3. Reproduction methodology and files inspected.
4. A table of criteria A–F with PASS / PARTIAL / FAIL / NOT VERIFIED.
5. Findings ordered by severity, each with exact source evidence.
6. Explicit corrections to any inaccurate audit claims.
7. Task closure recommendation: READY / NOT READY.
8. Explicit statement: no implementation/merge/release/deployment authorization is granted.

## 6. Current gate

This document is only a prepared review request. **No independent review has been performed by this document.** DEV-TASK-027 remains In Progress. The independent reviewer must be assigned/selected separately; the task owner retains final acceptance authority.


## 7. Migration inventory clarification

The active migration directory at the pinned source baseline contains 62 files: the squashed 0001_baseline.sql plus 61 numbered incremental migrations 0002–0062. The number is correct; the distinction is that 0001 is a squash of the historical 0001–0065 chain. The independent reviewer must verify this file set and the migration ledger gap (current-directory table lists through 0022, while active files continue to 0062). Do not treat the historical old-chain count as the active file count.


- [TaskRun / Delivery / SEM Terminal Consistency Audit](../../capabilities/audits/DEV-TASK-027-TASKRUN-DELIVERY-SEM-TERMINAL-CONSISTENCY-AUDIT-2026-12-09.md)

## 8. SEM reservation lifecycle and event-ledger review

Review the bounded findings in [DEV-TASK-027 SEM Reservation Cancellation and Run Event Coverage Audit](../../capabilities/audits/DEV-TASK-027-SEM-RESERVATION-CANCELLATION-AND-EVENT-COVERAGE-AUDIT-2026-12-09.md).

Required checks:
- Confirm DEV-TASK-016 PR #42 is merged and its four Model A/B claim fences are present at the pinned DEV-TASK-027 source baseline. Do not report the original claim race as still open.
- Independently trace `sem_request_id IS NOT NULL AND executor_kind IS NULL` through submit failure, REST cancellation, project archival, SEM synchronization and `release_terminal_round`.
- Determine whether a reserved-but-unconfirmed Run can be cancelled and whether an ambiguous accepted SEM execution can be reconciled/released without the acceptance response.
- Verify whether SEM `sync_round` transitions produce the corresponding `run_claimed`, `run_started`, and `run_finished` events, and whether the event-ledger contract intentionally excludes them.
- Separate static lifecycle gaps from a reproduced remote orphan; do not claim the latter without deterministic evidence.
- Verify cancellation propagation into `integration.job`: `cancel_import` marks the Job cancelled, but `job_queue::complete` and `job_queue::fail` appear to update by job ID without checking current status or lease owner. Reproduce cancel-after-claim followed by Worker success and failure; verify neither path resurrects a cancelled Job, and inspect whether stale workers can overwrite a newer lease generation.
- No implementation change, merge, deployment or release is authorized by this review request.


## 9. TaskRun / Delivery / SEM terminal consistency review

Review [DEV-TASK-027 TaskRun / Delivery / SEM Terminal Consistency Audit](../../capabilities/audits/DEV-TASK-027-TASKRUN-DELIVERY-SEM-TERMINAL-CONSISTENCY-AUDIT-2026-12-09.md).

Required independent checks:

1. Enumerate every production writer of `delivery.task_run.status/outcome` at the pinned source baseline. Confirm or refute DLV-SEM-01: no production path terminalizes a successful `run_kind='delivery'` Run after accepted delivery.
2. Verify the scope of every `RunStatus::Succeeded` transition and distinguish Delivery Run from Reviewer Run.
3. Trace the full successful path: SEM submit/acceptance → Run synchronization → MCP `pm_submit_result` → D4 accepted submission → D5 `changes_requested` / `completed` → Run terminal state.
4. On a disposable PostgreSQL database, submit a valid delivery and inspect Run status/outcome, active-run uniqueness eligibility, Run event ledger and Outbox.
5. Drive a Task through D5 `changes_requested`, make it eligible for another execution, and verify whether the active Delivery Run prevents creation of the next attempt.
6. Verify whether a successful SEM execution is released and whether `release_terminal_round` can discover it without a terminal Run status.
7. Reproduce SEM Bound → Running → DeliveryFailed with a deterministic SEM port; compare `task_run_event`, `task_run_failure`, audit and `RunCompleted` Outbox records with the ordinary termination path.
8. Confirm the authoritative success moment from the intended contract (accepted delivery submission vs confirmed execution/process exit vs another Platform-owned event). Do not implement or prescribe a state transition before this semantic check.
9. Re-check the older uncertain-reservation cancellation finding separately; do not reopen DEV-TASK-016's already-fixed Model A/B claim fence.

Required disposition:
- Explicit PASS / PARTIAL / FAIL / NOT VERIFIED for DLV-SEM-01 and DLV-SEM-02.
- No runtime claim without disposable-database evidence.
- No source fix, migration, PR, merge, release or deployment is authorized by this review request.


## 10. Owner-confirmed SEM / Runner / Harness / MCP authority boundary

Apply the Owner-confirmed [Execution Boundary: SEM, Runner, Harness and MCP](../../cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md):

- SEM manages Runner and SEM-side execution lifecycle.
- Runner starts/supervises Harness.
- Harness obtains Task/context and submits results through MCP.
- MCP decides whether a result submission is accepted under the AI-PM Delivery contract.
- AI-PM persists accepted Delivery facts and governs Task lifecycle, review and human acceptance.

Review corrections to §9:

1. Do not attribute Delivery-success judgment to SEM. Trace MCP accepted submission through the AI-PM Delivery service transaction and identify the actual Run terminal writer, if any.
2. DLV-SEM-01 remains a candidate source observation, but its ownership question is MCP → AI-PM persistence, not SEM → AI-PM business judgment.
3. DLV-SEM-02 is not presumed to be a defect. Establish the Run event-ledger contract and classify SEM/Runner telemetry separately from AI-PM business lifecycle events.
4. Keep Harness process exit, MCP-accepted submission and AI-PM review/human acceptance distinct. MCP acceptance is not human acceptance.
5. Report source facts and runtime reproduction separately; no implementation authorization is granted.


## 11. MCP accepted Delivery submission and Delivery Run terminalization

Apply the Owner-confirmed authority boundary in §10. MCP decides whether a Harness result submission is accepted under the AI-PM Delivery contract; SEM manages Runner/execution lifecycle and must not decide Delivery acceptance.

Required independent checks:

1. Trace the real `pm_submit_result` tool through `submit_delivery_with` and all production Run status/outcome writers. Confirm whether MCP's `accepted` result is followed by a successful Delivery Run terminal transition in the same transaction or by a durable, idempotent follow-up.
2. On disposable PostgreSQL, call the actual MCP accepted path and inspect `delivery.task_run.status/outcome/finished_at`, lease fields, `task_run_event`, audit, Outbox and `sem_released_at` immediately after the tool returns `accepted`.
3. Verify that accepted Delivery facts and Run terminal facts cannot split across transactions in a way that leaves Task `submitted` while the Run remains active without a durable recovery path.
4. Drive D5 to `changes_requested`, execute the real rework transition and create the next Delivery Run. Confirm the previous accepted Run is terminal/history and no longer blocks the active Delivery Run unique index.
5. Verify SEM release is requested after AI-PM commits the accepted Delivery/Run facts; inject transient release failure and prove `release_terminal_round` retries it.
6. Replay the same accepted MCP request and verify exactly-once business consequences: no duplicate completion, Run event, Outbox, audit side effect or SEM release.
7. Preserve the existing separation: Review Run failure/retry must not mutate or retry the Delivery Run.
8. Reassess DLV-SEM-02 by distinguishing SEM/Runner telemetry from AI-PM business lifecycle records. Do not require SEM to emit AI-PM business completion events simply because its execution state changes.

Required disposition:
- DLV-SEM-01: PASS / PARTIAL / FAIL / NOT VERIFIED, with static and runtime evidence separately identified.
- DLV-SEM-02: PASS / PARTIAL / FAIL / NOT VERIFIED, based on the actual Run event contract.
- No source fix, migration, PR, merge, release or deployment is authorized by this review request.


### Rework / TaskReady active-Run regression check

The audit now also traces `ChangesRequested → Ready` and `TaskReadyHandler`: the handler intentionally consumes TaskReady without creating a new Delivery Run when an active Delivery Run (`queued/claimed/running`) already exists. Independently reproduce this exact sequence after an MCP-accepted submission:

1. Verify the accepted submission's prior Delivery Run status.
2. Drive D5 to `changes_requested`, then perform the supported transition back to `ready`.
3. Verify TaskReady is emitted and consumed.
4. Verify whether a new Delivery Run is created or skipped due to the previous active Run.
5. If skipped, verify whether a later event/retry can recover without manual SQL intervention.

Do not treat this as runtime-proven from the static source trace.


## 12. SEM failure evidence and Failure Judge retry interaction (DLV-SEM-03)

Independently verify the candidate that SEM terminal failures are pre-recorded in `task_run_failure` and then skipped by the D5 Failure Judge:

1. Drive `DeliveryFailed` and `StartFailed` separately through a deterministic SEM port.
2. Confirm `apply_sem_sync_action::MarkFailed` writes a terminal failed Delivery Run and a `task_run_failure(retryable=true)` row.
3. Run `judge_delivery_failures` and verify whether its existing-failure-row idempotency check skips the candidate before retry/exhaustion logic.
4. Compare against a failed Delivery Run with no pre-existing failure row; confirm the normal retry path creates `attempt_no+1` and links `supersedes_run_id`.
5. Inspect Task status, attempt counters, audit, Run events, Outbox and SEM release state after both paths.
6. Enumerate all production workers/paths that might independently retry SEM failures. Do not infer that release compensation also retries the Task.
7. Report DLV-SEM-03 PASS / PARTIAL / FAIL / NOT VERIFIED, with runtime evidence. No source fix or migration is authorized.

8. Verify the five-second rescan behavior: the judge moves `finished_at` forward before skipping an existing failure row, so determine whether the same Run is repeatedly selected and skipped without retry progress.

## 13. MCP caller attribution and protected human-decision channel

Use DEV-TASK-038-SECURITY-05 as related evidence, not as evidence already present in the pinned DEV-TASK-027 source baseline. The reported branch commit is `d8f5c474f506e845737ef4f3dc9a1fc2da26fc4b` (PR #55, reported unmerged).

Required independent checks:
1. At the exact pinned baseline, trace MCP authentication through principal resolution, request extensions, `caller_from_ctx`, `CallerContext`, tool-level gates and the Delivery submission service.
2. Identify the actor recorded for an accepted `pm_submit_result`/Delivery: authenticated principal, credential owner, explicit actor field, or another value. Verify whether the credential/channel type is retained in durable audit/event data or is only transient request context.
3. Confirm that a CPK resolving to an owner principal is still treated as a machine channel for protected human decisions; caller-supplied `confirmed_by` / `vetoed_by` values must not establish actor identity.
4. Verify the operation boundary: machine callers may perform permitted task/context retrieval and ordinary result/proposal submission; protected confirm/veto operations require a server-derived interactive-human channel.
5. Verify that MCP result acceptance does not itself perform or imply review, human acceptance, confirmation or publication.
6. Compare MCP and REST behavior without assuming the unmerged DEV-TASK-038 branch has landed in the pinned baseline. If reviewing that branch separately, identify its exact HEAD and report its tests as branch-level evidence only.
7. Keep this bounded to business actor attribution and decision authority; do not expand into a general security review.

Required disposition: PASS / PARTIAL / FAIL / NOT VERIFIED for actor attribution and protected-decision channel separation. No source fix, cherry-pick, migration, PR merge, release or deployment is authorized by this review request.

### Delivery actor attribution — exact expected semantics

The author's static trace at the pinned baseline reports that a CPK Delivery audit row persists:
- `actor_id`: Project `dev_agent` execution principal;
- `actor_identity_id`: NULL for CPK (the CPK `HumanActor.identity_id` is NULL);
- `actor_client`: `cpk`;
- `actor_auth_mode`: `client_credential`;
- `claimed_device_id`: validated device ID.

For an interactive JWT, `actor_id` remains the Project execution principal while `actor_identity_id` and `actor_auth_mode` identify the authenticated human identity/channel. The credential owner's principal ID for a CPK is not directly written to this Delivery audit row. The accepted Delivery audit is written in the same transaction as the Delivery facts and Outbox append.

Independently verify these claims against the exact baseline and answer the semantic question: is executor principal + credential channel + stable device ID the intended durable actor-attribution contract, or must the credential owner's principal ID also be preserved historically? If the latter is required, report the missing fact as a bounded finding and identify the correct source of truth; do not prescribe a schema change without evidence. Also verify whether the device ID can be resolved to a stable historical owner rather than only its current owner. Do not treat this as a generic security issue.

### Pinned-baseline MCP confirm/veto channel-gate verification

The audit author's static trace reports that at the pinned baseline `confirm_document_proposal` and `veto_document_revision` call `ensure_member` and pass `caller.human.principal_id` to the application service without checking `auth_mode` or `client_channel`. The CPK auth path sets that principal to `resolved.owner_principal_id` and `auth_mode="client_credential"`. Independently verify this exact path and whether the downstream human-kind check accepts the owner principal. Compare with DEV-TASK-038-SECURITY-05's unmerged branch gate. Distinguish this protected confirm/veto gap from normal machine Delivery submission, which must remain supported.

### Runtime test — SEM-created failure evidence must not suppress retry

At the pinned baseline, independently verify the control-flow interaction between `run_dispatch/sem_dispatch.rs::MarkFailed` and `review/failure.rs::judge_delivery_failures`. Required disposable-PostgreSQL scenario:

- Seed a running Task and an old failed Delivery Run (finished_at older than five seconds), with a non-exhausted attempt count.
- Seed the SEM-shaped failure row (`category='infrastructure', retryable=true`, SEM reason code).
- Run `judge_delivery_failures` and verify whether it creates the next attempt, updates retry counters, or skips because a failure row already exists.
- Re-run after the five-second eligibility window and determine whether the same Run is repeatedly selected without business progress.
- Compare with an otherwise identical failed Run without a pre-existing failure row.

The expected business result is that retryable SEM infrastructure failures participate in the normal retry/exhaustion decision. A SEM observation row must not by itself mean that the Failure Judge has already made that decision. Record actual database state before/after each invocation and identify whether the Task remains running without an active Run. Use only a disposable database; do not touch shared/dev/prod databases.

Disposition must distinguish static trace from runtime reproduction. No implementation is authorized by this review request.

### Runtime test — accepted MCP Delivery must close execution Run, not approve Task

Independently exercise the real MCP `pm_submit_result` path for a valid result against a running SEM-backed Delivery Run. Under the owner-confirmed boundary, MCP acceptance is an execution-result acceptance; AI-PM must persist the accepted Delivery and close the corresponding execution Run, while the Task remains `submitted` and awaits the independent review/human-acceptance lifecycle. Verify Run terminal status/outcome/finished_at, Delivery commit rows, audit and Outbox atomicity, and SEM release compensation. Explicitly verify that this does not mark the Task `completed` or imply review approval.

Then exercise reviewer changes-requested → Task Ready → new Delivery Run creation and confirm the old accepted Run no longer blocks the active-run uniqueness guard. Include a rejected MCP submission control and record its intended state separately. Use only disposable PostgreSQL. Report process exit, MCP acceptance, Run terminalization, and human review as separate facts. No implementation is authorized by this review request.


## 14. RUNTIME-02 author-side evidence — independent verification required

The author has added [DEV-TASK-027 RUNTIME-02](../reports/DEV-TASK-027-RUNTIME-02-mcp-delivery-terminalization-2026-12-09.md), report commit `1364806`, against the exact pinned AI-PM baseline `1e85c77d75cf145838f1068f3c1850fe07261f3d`. It exercised real pm-api/worker processes, disposable PostgreSQL and the real MCP JSON-RPC `pm_submit_result` path. Scenarios A–D are reported REPRODUCED.

**Reported runtime observations requiring independent verification:**

1. Accepted MCP submission persisted Delivery commit facts, Task transition, audit and Outbox, while the MCP-claimed Delivery Run remained `running` with its lease intact and no `run_finished` event.
2. Identical replay was idempotently accepted; a different fingerprint was rejected with `submit_conflict`.
3. Following `changes_requested → ready`, the next attempt was blocked by the stale active Run. After a normal endpoint cancellation of that Run, no new attempt was created because the rework path did not re-emit TaskReady.
4. Rejected submission did not persist accepted Delivery facts and left the execution eligible for retry.

**Mandatory scope limitation:** SEM was not configured in RUNTIME-02; SEM dispatch failed closed. The tested Run was MCP-claimed, not SEM-dispatched. SEM release and SEM-backed terminal convergence are therefore **INCONCLUSIVE**, not reproduced or disproven by this report.

The independent reviewer must:
- Inspect the report and independently verify/reproduce each scenario, recording separate verdicts for DLV-SEM-01 and Rework Dispatch.
- Keep the stale active Run defect and missing TaskReady re-emission defect separate; verify whether each independently blocks attempt creation.
- Search all production Run terminal writers and recovery paths at the pinned baseline.
- Assess whether the contract's authoritative success moment is MCP accepted submission, process exit, or another explicitly owned event. Preserve the Owner-confirmed SEM/Runner/Harness/MCP/AI-PM boundary.
- Verify the distinction among process exit, MCP acceptance, Delivery Run terminalization, SEM release and human review/acceptance.
- Do not promote author-side runtime evidence to independent review, and do not infer SEM-backed behavior from the MCP-claimed test.

This evidence does not authorize source fixes. The proposed follow-up sequence is recorded in the DEV-TASK-027 task record; all newly registered follow-up Tasks remain Proposed / Not Authorized until separately activated.

## 15. Additional evidence tranche — current Delivery schema and Requirement REST surface (2026-12-14)

The audit author added a bounded source refresh against `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3` in DEV-TASK-027. The current migration ledger says historical migrations 0001–0065 were consolidated into `migrations/0001_baseline.sql`; reviewer must use this current baseline dump rather than trying to fetch the historical numbered files as current migrations.

Required independent checks for this tranche:
1. Verify the current baseline table definitions and constraints for `delivery.requirement`, `requirement_revision`, `requirement_confirmation`, `requirement_acceptance_criterion`, `task`, `task_requirement` and `milestone`.
2. Confirm whether `task_requirement` primary key `(task_id,revision_id)` permits multiple revisions of one Requirement per Task, and whether the FK set guarantees revision ownership and same-project Task/Requirement scope.
3. Independently trace `create_tasks()` and `task_context()`; verify the write path pins current revision while the read projection selects only one latest linked revision. Determine whether this is intended multi-version traceability or an unresolved physical/read-model mismatch. Do not prescribe a uniqueness constraint until the Owner semantic is established.
4. Confirm current Task→Milestone cardinality is nullable single FK, and distinguish that current implementation fact from any proposed future many-to-many contribution model. This audit does not authorize Milestone redesign.
5. Verify the REST route list and its shared project visibility / trusted-human decision gates against the actual module. Confirm no Owner field exists in the Requirement DTOs inspected.
6. Independently search the full MCP registration/transport and generated OpenAPI/SDK surfaces before concluding absence; the author's current MCP finding is explicitly bounded to `crates/pm-mcp/src/tools.rs`.
7. Keep static source evidence separate from runtime evidence. No source, migration, API, event or test correction is authorized by this review.

**Author-side finding requiring independent disposition:** Task→Requirement Revision pinning is exact at the row/FK level, but the physical PK permits multiple revision rows per Task/Requirement, the current Task creation writer normally adds one current revision, and the Task context projection returns one latest linked revision. Report PASS / PARTIAL / FAIL / NOT VERIFIED for storage integrity, write behavior and read-contract fidelity separately.

The author has not closed DEV-TASK-027's broad per-table reconciliation, generated contract compatibility, Outbox payload/replay coverage or independent review gates. These remain open.

## 16. Additional evidence tranche — Outbox replay and worker behavior (2026-12-14)

The audit author added a static source/test review against Idevance/ai-pm master @ 44bd2be64838032f409708d817d80c7959c0ded3. Exact source/test blobs are recorded in DEV-TASK-027 under “Outbox replay / worker contract verification”.

Required independent checks:
1. Verify persisted schema_version is returned by claim but ignored by dispatch_once, which routes only by event_type. Confirm the catalog contract version source and whether any dispatch-level version validation exists outside the inspected worker module.
2. Confirm there is no worker-level integration test that persists an event without a registered handler, calls dispatch_once, and asserts dead_letter status/reason. Distinguish catalog assembly panic tests from actual dispatch-path tests.
3. Verify claim converts SQL errors to None via fetch_optional(...).await.ok()?, causing dispatch_once to report Idle rather than an error. Determine whether another observable signal or metric catches this condition.
4. Independently assess selected positive coverage: TaskReady redelivery/same-event replay, RunCompleted sequential/concurrent idempotency and transaction rollback, Outbox replay requeue semantics, REST replay audit and project scoping.
5. Determine which active event families lack replay/concurrency integration tests. Do not generalize the TaskReady and RunCompleted cases to every event.
6. If runtime reproduction is performed, use only a disposable database and record exact test commands, commit, environment and before/after state. No implementation is authorized.

Author-side disposition: Outbox has meaningful at-least-once, retry, replay and selected idempotency behavior, but version enforcement, no-handler dispatch verification, claim-error observability and universal event-family replay coverage remain gaps. The author performed static inspection only in this tranche; no test execution is claimed.



## 17. Additional evidence tranche — relationship integrity (2026-12-14)

The author added a static DDL/application-source reconciliation against `Idevance/ai-pm` `master` @ `44bd2be64838032f409708d817d80c7959c0ded3`. Exact findings are in DEV-TASK-027 under “Relationship integrity verification — Task dependency, Requirement pinning, Milestone and WorkObjectEntry”. The active migration directory is a squashed baseline plus subsequent numbered migrations; use `0001_baseline.sql` for the baseline Delivery tables and `0051_pa05_work_item.sql` for WorkObjectEntry.

Required independent checks:
1. Verify Task dependency primary/unique/self-edge constraints and both same-Project endpoint FKs, plus the Tenant→Project anchor. Confirm the database does not enforce transitive acyclicity.
2. Independently trace `task_dependency.rs` graph-lock acquisition, recursive-CTE cycle check, insertion transaction and terminal/unlock paths. Inspect concurrency tests; do not treat source comments or test names as executed evidence.
3. Verify `task_requirement` PK/FKs and confirm that exact Requirement Revision ownership and same-Project scope are enforced while multiple revisions of one Requirement per Task remain physically possible.
4. Verify the Requirement current-revision composite FK and distinguish pointer ownership from the separate approval/current-state write protocol.
5. Verify Task→Milestone nullable single composite FK and preserve the owner's instruction not to redesign Milestone in this audit.
6. Verify WorkObjectEntry relation DDL: source/target endpoint FKs are by item ID, Tenant FK is independent, and there is no composite constraint proving both endpoints belong to the relation Tenant. Inspect every production writer and API exposure before classifying exploitability.
7. Independently verify `add_relation()` endpoint validation and all callers. The author's bounded search found Task creation wiring as the only production call site and did not reproduce a cross-tenant write; report schema integrity and reachable application exposure separately.
8. Do not impose Task dependency DAG rules on generic WorkObjectEntry relations without per-relation semantic justification. Confirm WorkPackage typed relations remain absent at the pinned baseline.

Author-side disposition: Task dependency cycle safety is application-transaction-enforced; Requirement revision and Milestone ownership are database-enforced; WorkObjectEntry relation Tenant consistency is not database-enforced and the inspected application helper does not compare endpoint tenants. This is a static finding, not a runtime exploit reproduction. No implementation is authorized.


## 18. Additional evidence tranche — complete MCP registration and frontend REST DTOs (2026-12-14)

The author refreshed the contract audit against AI-PM master @ `44bd2be64838032f409708d817d80c7959c0ded3` and frontend main @ `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c`. Exact blobs and findings are recorded in DEV-TASK-027 under “Complete MCP registration and frontend REST contract surface”.

Required independent checks:
1. Enumerate all `#[tool(name=...)]` declarations in `crates/pm-mcp/src/server.rs` and confirm the reported 26-tool set. Verify that no Requirement lifecycle/Owner or WorkPackage mutation tool is registered in that router.
2. Verify `apps/pm-api/src/routes.rs` mounts the Streamable HTTP service at `/mcp` and the authenticated route wrapper covers the nested service.
3. Distinguish the MCP knowledge confirm/veto tools from Requirement revision confirmation; do not treat them as interchangeable authority paths.
4. Compare backend Requirement REST adapter/application DTOs with frontend `src/api/requirements.ts` and `src/api/requirement-read.ts` interfaces, including review queue, derived Requirement baseline and impact read models.
5. Verify `@digua/contracts` exports only generated error/permission vocabularies and is not a generated REST DTO SDK. Confirm the backend/frontend repository search for an AI-PM OpenAPI artifact/generator and preserve the bounded-search limitation.
6. Determine whether the handwritten REST DTO mirror has automated field-level contract tests; distinguish unit tests for frontend adapters from a complete Rust↔TypeScript compatibility matrix.

Author-side disposition: MCP server registration contains 26 tools and no Requirement/WorkPackage lifecycle mutation tools; Requirement REST DTOs are mirrored by handwritten frontend TypeScript; the generated contracts package is limited to error and permission contracts. No OpenAPI-based generated REST DTO SDK was found in the inspected repositories. Treat the latter as bounded evidence and a maintenance risk, not as a reproduced compatibility defect. No implementation is authorized.


## 19. Current-source correction — Issue / Risk / Blocker ID-write authorization (2026-12-14)

The earlier review request's adversarial concern about missing project visibility on ID-scoped Issue/Risk/Blocker transitions is a historical-baseline question, not a current-source finding without refresh. At AI-PM master @ `44bd2be64838032f409708d817d80c7959c0ded3`, the author inspected `apps/pm-api/src/issue_risk.rs` (blob `82d6c45c98d45c173c635feda862521c71a0180e`) and found all five mutation routes use the shared `require_entity_write_context`: tenant-scoped entity→Project resolution, current Project visibility, then trusted-human decision context before state transition. The dedicated `apps/pm-api/tests/security_r4_regression.rs` test `r0403_issue_risk_blocker_id_write_visibility` (blob `e4b4605d029c08079152a8ba1c48f9a50d1b7fbd`) encodes same-Team success, same-Tenant out-of-Team 404/no-state-change, cross-Tenant 404, machine-channel 403, ghost 404 and no Activity side effects. Its own comment limits coverage: the full five-endpoint × four-subject matrix is not exhaustively executed.

Independent reviewer must:
1. Reconcile the original pinned-baseline suspicion with the refreshed 44bd2be source; do not report the defect as still open on current master.
2. Trace the history/PR that introduced R-04-03 and determine whether the original pinned baseline actually lacked the guard.
3. Inspect the five route call sites and the shared guard, including owning-Team visibility after TEAM-COLLAB-GREENFIELD-001.
4. Review the SQLx test source and its explicit matrix limitation. Runtime PASS may only be reported if the test is independently executed and recorded.
5. Preserve separate historical-baseline and current-baseline verdicts.

Author-side disposition: current-source code and regression-test source support that the concern is corrected at 44bd2be; no runtime test was run in this tranche. No implementation is authorized.


## 20. Additional evidence tranche — TaskRun / Delivery relationship integrity (2026-12-14)

Author-side static reconciliation is recorded in DEV-TASK-027 under “TaskRun / Delivery relationship integrity — source and test reconciliation”, against AI-PM master @ `44bd2be64838032f409708d817d80c7959c0ded3`.

Required independent checks:
1. Confirm `task_run` has composite FK `(project_id,task_id) → task(project_id,id)`, unique `(project_id,id)` and `(tenant_id,id)`, and partial unique indexes for active delivery Run, attempt numbering, source event and device active Run. Explicitly correct the earlier preliminary “no Task FK” claim.
2. Confirm migration 0042 only uses single-column FKs for `task.current_task_revision_id`, `task_revision.task_id`, and `task_run.task_revision_id`; determine whether same-Task Revision ownership should be DB-enforced or intentionally delegated to application write paths. Trace all Task Revision and Run creation paths, including recovery and review queue.
3. Verify `task_repository_commit` composite Project+Run, Project+Repository and Tenant+Project FKs.
4. Verify `task_run_repository` only has Run-ID and Project+Repository FKs; inspect whether a composite Project+Run FK and Tenant+Project FK are intentionally omitted. Trace lease snapshot writer and reads before assessing impact.
5. Verify migration 0044 dependency snapshot constraints and `write_run_gate_snapshots`; assess whether Task, predecessor Task and predecessor Revision should be pinned through composite FKs or remain application-owned evidence.
6. Verify `task_run_failure` Tenant+Run FK versus its independent Project ID, and inspect delivery and review failure writers.
7. Verify cleanup claim fencing and event ledger design. Preserve the intentional no-FK event ledger decision and confirm `record_run_event` derives scope fields from the Run row.
8. Inspect adjacent Run references (`task_interaction`, `continuation`, response rows, checkpoint, worker command, execution authorization) for duplicated scope tuple integrity. Compare with stronger composite Project+Run FKs on review finding/verdict/approval.
9. Review the named SQLx test sources and identify explicit negative cross-scope coverage gaps. Do not report test PASS unless independently executed.
10. Keep DB-enforced integrity, application write-path invariants, positive test coverage and untested negative cases as separate evidence classes. No implementation is authorized by this audit.

Author-side disposition: TaskRun→Task is DB-enforced; TaskRun→TaskRevision and several Run snapshot tuples are not fully DB-enforced; task_repository_commit is strongly scoped; task_run_event is deliberately application-derived and append-only. No runtime exploit or test execution was performed.


## 21. Follow-up evidence — TaskRun / Delivery read paths and scope (2026-12-14)

Additional static findings are recorded in DEV-TASK-027 under “TaskRun / Delivery read-path and scope enforcement — follow-up”, on the same AI-PM source baseline.

Independent reviewer must verify:
1. Run list/detail repository queries filter Tenant and selected Project visibility, and rely on the TaskRun composite Project+Task FK for the Task join.
2. The HTTP Run detail route calls visible detail before loading Run repositories; the event route calls `run_visible` before the lower-level `list_run_events` query. The low-level event query itself is Run-ID-only; preserve the route/service sequencing as a security invariant.
3. Run repository reader joins repository by both repository ID and Project ID, but does not join/check the Run's Project; reconcile this with the missing composite Project+Run FK on `task_run_repository`.
4. Project event summaries filter Tenant+Project, while per-Run event timeline relies on the prior Run visibility check.
5. Delivery submission validates lease token/generation/project, locks the associated Task in the same Project, and writes commits through composite Project+Run and Project+Repository FKs.
6. Task traceability reads Revision rows by Task ID but returns the current pointer separately; verify it does not prove the pointer's Revision belongs to the same Task. Snapshot reads by task_id likewise rely on writer correctness.

No test execution or runtime manipulation was performed. Do not infer an externally exploitable route solely from a low-level repository method; assess the full call chain.


## 22. Additional evidence — Task Revision write-path and immutability (2026-12-14)

Author-side findings are recorded in DEV-TASK-027 under “Task Revision write-path and immutability guard — final pinning detail”.

Independent reviewer must verify:
1. `snapshot_and_insert` derives tenant/project/task and contract data from the Task row, inserts a new Revision and advances the pointer in the same transaction; inspect all call sites and Task row-lock preconditions.
2. `insert_task_run` reads the pointer from the Task under the documented Task lock and fails closed when NULL; inspect review Run creation separately.
3. `task_revision.rs::run_pins_revision_and_survives_contract_change` is positive coverage only; check whether any negative test rejects a pointer or Run pin to another Task's Revision.
4. Migration 0042 has no immutable UPDATE/DELETE trigger for `task_revision`; verify there is no later migration or DB privilege policy providing equivalent protection. Do not equate “no current application UPDATE call” with database immutability.
5. Verify that `task_revision.task_id`, `task.current_task_revision_id`, and `task_run.task_revision_id` are single-column relations; assess whether same-Task ownership should be enforced with a composite key or remain an application invariant.
6. Check read models `task_revisions.rs` and `task_traceability.rs` for how a malformed pointer would appear. Distinguish representable DB state from demonstrated production corruption.

Author-side disposition: ordinary app writers and positive tests implement the intended pinning lifecycle, but DB same-Task pointer/pin integrity and immutable-row enforcement are not complete in the inspected schema. No direct SQL mutation or cross-Task reproduction was performed. No implementation is authorized.


## 23. Additional evidence — Outbox event version compatibility and producer coverage (2026-12-14)

Author-side findings are recorded in DEV-TASK-027 under “Outbox event version compatibility and producer/consumer matrix — 2026-12-14”.

Independent reviewer must verify:
1. Compare `kb-pc-contracts::events::CATALOG.event_version`, `pm-application::outbox::EventSpec.event_version`, persisted `integration.outbox_event.schema_version`, and `ClaimedOutboxEvent.schema_version`. Determine whether these are intentionally separate version domains or should be mapped; do not assume equal names imply equal semantics.
2. Verify both Outbox append APIs omit explicit version writes and rely on the DB default; inspect all other direct INSERT writers for the same behavior.
3. Verify `dispatch_once` does not inspect the claimed schema version before dispatch, and determine the actual behavior for a known event type with an unsupported version. The author did not insert such a row or execute a runtime reproduction.
4. Verify whether `EventEnvelope` is used by any production producer/consumer path or is currently only a contract type/test surface.
5. Independently search all producers of `pc.conflict.detected` and `pc.evidence_requested`. The author found no in-repository production call for either; `pc.evidence_requested` appears in an integration test that directly inserts the row. Determine whether an external producer is part of the intended architecture before treating this as a defect.
6. Reconcile intentional stubs: `PcDecisionSubmittedStub` emits a synthetic proposal reference; `DocprocSettleHandler` only logs. Check whether their current semantics are explicitly accepted and accurately represented by runtime catalog flags.
7. Verify the current `KbDocumentRevisionPublishedHandler` invokes `index_published_revision`; reconcile stale runtime catalog comments that describe indexing as future/WP-3 work.
8. Inspect tests for unsupported-version dispatch and producer-presence enforcement. Existing catalog consistency checks prove handler registration coverage, not producer existence or version compatibility.

Author-side limitation: exact-source static inspection and bounded exact-symbol search only. No unsupported-version row was created, no external producer was queried, and no tests were executed. No implementation is authorized by this audit update.


## 24. Additional evidence — ACP intervention-chain relation integrity (2026-12-14)

Author-side findings are recorded in DEV-TASK-027 under “ACP intervention-chain relationship integrity — 2026-12-14”.

Independent reviewer must verify:
1. Reconcile duplicated-scope columns and single-column FKs for `task_interaction`, `interaction_response`, `interaction_response_delivery`, `continuation`, `worker_command`, `task_checkpoint` and `task_run_execution_authorization` against the consolidated baseline migration. In particular, verify the absent FKs for `interaction_response_delivery.continue_command_id/continuation_id` and `worker_command.continuation_id`.
2. Trace the ordinary Interaction creation path and verify it checks Run + Task + Project before writing. Then trace the response transaction through Response, Command, Delivery and Continuation, distinguishing values derived from the locked Interaction from DB-enforced constraints.
3. Verify the public `pm_report_checkpoint` MCP path: `authorize` checks Project membership/visibility, but the tool forwards client-provided Task/Run IDs without `verify_lease` or same-Project resolution; inspect the application writer and its SQL binds.
4. Independently determine whether a mismatched Project/Task/Run Checkpoint row can be persisted, and whether `issue_continue_command` can later select it by Run ID alone. The author did not execute a cross-Project or cross-Tenant reproduction.
5. Inspect checkpoint tests for negative cross-Project cases. Existing positive idempotency and no-checkpoint tests do not establish scope-tuple integrity.
6. Verify the REST execution-authorization route currently resolves the Run's Project and passes no Interaction ID; separately assess the service function's optional Interaction parameter without claiming a public exploit absent a reachable caller.
7. Review the internal writer paths for Response Delivery, Continuation and Worker Command. Do not infer an ordinary-path defect solely from absent composite FKs when their caller composition supplies checked identities.

Author-side disposition: the public Checkpoint registration path is a concrete reachable source-level relation-integrity gap; other ACP child relations are DB defense-in-depth gaps with normal application path checks in the inspected flow. No runtime reproduction or tests were executed. No implementation is authorized by this audit update.


## 25. Additional evidence — Integration cross-Project relationship gaps (2026-12-14)

Author-side findings are recorded in DEV-TASK-027 under “Integration same-tenant cross-Project relationship reconciliation — 2026-12-14”.

Independent reviewer must verify:
1. `repo_import.analysis_run_id` is constrained by `(tenant_id,analysis_run_id)` only, while both `repo_import` and `ai.analysis_run` expose Project-scoped unique keys. Confirm that the current writer derives the Run from the same Project and that no other production writer bypasses this path.
2. `integration.job` uses separate Tenant+Event and Tenant+Project FKs, not a Project+Event FK. Verify all production job writers and the worker behavior when `job.project_id` differs from `inbound_event.project_id`.
3. Reproduce or refute the conditional automation-gate consequence: `job_queue::claim` checks the config for `job.project_id`, whereas the AI analysis orchestrator starts from `job.event_id` and `context::start_run` resolves the effective Project from the inbound event without rechecking enabled/automation mode.
4. Verify the repo-import worker uses `job.project_id` for provider resolution while locating the Import from `job.event_id`; assess the consequence of a mismatched row without assuming such a row is produced normally.
5. Verify migration 0023's separate Tenant/Project/Repository FKs on `repo_analysis_report`, the available composite keys on `project_repository`, and the absence of a later composite repair in the inspected active migrations.
6. Trace `analyze_repository → submit_intake → ensure_for_intake`; verify the normal path derives Project/Repository/Intake consistently and assess the service function's replay behavior when an existing `intake_id` is supplied with a different tuple.
7. Inspect `platform_schema.rs`, `i6b_db_constraints.rs` and `analysis_reports.rs` for negative cross-Project tests. The author found no such case in the inspected test sources.
8. Reconcile current active migration files 0023–0062 with `docs/reference/ai-pm-migration-ledger.md` §0.2 and the exact `sqlx::migrate!` input; do not confuse historical old-chain labels with reused current-chain migration numbers.

Author-side limitation: static DDL/source/test-source inspection only. No mismatched rows were inserted, no runtime gate bypass was reproduced, and no tests were executed. No implementation is authorized by this audit update.


## 26. Additional evidence — RepoImport cancellation and approval convergence (2026-12-14)

Author-side findings are recorded in DEV-TASK-027 under “RepoImport cancellation and approval-state convergence — 2026-12-14”.

Independent reviewer must verify:
1. Reproduce or refute the in-flight Worker race: after `run_import_job` passes its initial status check, cancel the Import while the model is running, then verify whether the final DraftVersion transaction can write `draft_ready` over `cancelled`. The author found an unconditional final status UPDATE after a `FOR UPDATE` read that selects only `draft_revision`.
2. Verify the contrast between guarded `set_stage/fail_import` writes and unguarded successful `draft_ready` finalization.
3. Verify `cancel_import` reads status outside its transaction and later updates `WHERE id=$1` without a status predicate/row lock; assess races against Worker, proposal and decision writers.
4. Verify `propose_import` reads `draft_ready` before its write transaction and later writes `proposed` without checking the current status.
5. Verify `advance_import_after_decision` writes `rejected/applied/partial proposed` without a current Import-state guard.
6. Verify the public `terminate_import(proposed)` path leaves associated Approval Requests pending, and `supervision::decide_approval` can still execute a pending proposal without checking the parent Import status. Reproduce the sequential terminate-then-approve path on disposable PostgreSQL; distinguish it from the concurrency race.
7. Verify `cancel_import` looks up the Job by `inbound_event.idempotency_key = import_id.to_string()`, while `start_import` can store a caller-supplied idempotency key. Reproduce with a client UUID key and confirm the Job status after cancellation.
8. Inspect existing `cancelled_import_is_not_resurrected_by_the_worker`: its order is cancel first, Worker invocation second. Do not treat it as coverage of in-flight cancellation.
9. Propose deterministic barrier/fault-injection tests only as review recommendations; implementation and test changes are outside DEV-TASK-027 authorization.

Author-side disposition: a sequential post-termination approval path is statically reachable, in addition to the in-flight status-overwrite candidates and Job-key mismatch. No runtime reproduction or tests were executed by the author. No implementation is authorized by this audit update.


## 27. Additional evidence — Task Revision and Work Registry writer graph (2026-12-14)

Author-side findings are recorded in DEV-TASK-027 under “Task Revision and Work Registry writer/caller enumeration — 2026-12-14”.

Independent reviewer must verify:
1. Confirm `snapshot_and_insert` is the only production INSERT writer for `delivery.task_revision`; enumerate its Task creation, update, Task Plan materialization and command-executor call sites.
2. Confirm the helper derives tenant/project/contract data from the Task row and inserts the Revision plus current pointer in the same transaction. Verify callers establish the required Task row state/lock before invoking it.
3. Search all production UPDATE/DELETE paths for `task_revision` and all writes to `task.current_task_revision_id`; distinguish tests that seed rows directly from production writers.
4. Reconcile the remaining single-ID FKs for Task current Revision and Run pinned Revision; assess whether any normal writer can produce a cross-Task pointer or pin, and inspect negative tests.
5. Confirm `work_item::add_relation` is the only production relation INSERT point and `pm_write/task.rs` is its only production caller. Verify both endpoints are created/resolved using the same Project-derived Tenant before relation insertion.
6. Verify no production arbitrary relation-create route or `remove_relation` caller exists in the bounded repository scope; inspect any additional callers discovered by full search.
7. Recheck all five Issue/Risk/Blocker ID-level write routes. Verify tenant-anchored entity Project resolution, Project visibility and human-decision gate occur before service mutation.
8. Inspect adversarial tenant/project tests for these routes and execute only in a disposable test database; the author has not located/executed such negative cases.

Author-side disposition: the named production writer/caller graph is bounded and enumerated; helper/DDL gaps remain, but the inspected current production callers supply same-scope endpoints. Issue/Risk/Blocker route guards are present. No implementation is authorized by this audit update.


## 28. Additional evidence — SEM failure convergence and ACP-07 authorization (2026-12-14)

Author-side findings are recorded in DEV-TASK-027 under “SEM terminal failure convergence and ACP-07 writer audit — 2026-12-14”.

Independent reviewer must verify:
1. Reproduce a SEM `DeliveryFailed` and `StartFailed` snapshot through `sync_round`; inspect the resulting Run, Task, Failure, lease credentials, Run event ledger and Outbox.
2. Verify `apply_sem_sync_action::MarkFailed` inserts `task_run_failure(retryable=true)` before `judge_delivery_failures` scans it, and verify the judge's existing-failure-row short-circuit prevents retry creation / Task counter update / Task failed transition.
3. Verify there is no other production consumer of SEM-created `task_run_failure` rows that completes the missing Task progression. Search all worker loops and application consumers before classifying the Task as stuck.
4. Compare SEM MarkFailed with `run_executor::record_termination`: lease credential clearing, `run_finished`, `RunCompleted` Outbox, failure evidence and Task progression. Confirm which effects are required for each SEM infrastructure outcome and whether an already-released SEM execution changes only the release marker.
5. Verify SEM `NotFound` in `sync_round` intentionally remains non-terminal or identify the contract that requires a different disposition. Reproduce a lost SEM execution only in a disposable integration environment.
6. Confirm `release_terminal_round` bound/unbound release, NotFound handling, retry after transient error, and idempotent marker behavior; distinguish a successful request acceptance from actual infrastructure release according to the SEM contract.
7. Enumerate all production writers for `task_run_execution_authorization` and all readers. Verify REST human/role guard, service TrustedHuman guard, grant/revoke tuple scope, Recovery exact tuple gate, and the run_id-only payload lookup in `issue_continue_command`.
8. Reproduce or refute direct service-level cross-Project grant behavior and inspect whether the DDL's independent FKs permit a mismatched Project/Run/Tenant tuple. Confirm the normal REST path derives Project from the Run and is not affected.
9. Inspect ACP-06 checkpoint writer/receipt paths and their duplicated Tenant/Project/Task/Run scope, without conflating them with ACP-07 authorization.
10. Inspect existing `sem_dispatch.rs`, `recovery.rs`, `acp06_07.rs`, `run_events.rs`, and `outbox_events.rs` tests. Author-side search found no SEM failure-convergence or ACP-07 cross-scope negative case in the inspected suites; test sources were not executed.

Author-side limitation: static DDL/source/test-source inspection only. No SEM failure was injected, no mismatched authorization row was inserted, and no tests were run. No implementation is authorized by this audit update.


## 29. Additional evidence — Delivery Run success after SEM migration (2026-12-14)

Author-side findings are recorded in DEV-TASK-027 under “Delivery Run successful terminal path after SEM migration — 2026-12-14”.

Independent reviewer must verify:
1. Inspect the complete current `run_executor.rs` and confirm the local `finish_run` path was removed; identify any alternate Delivery Run success writer in all crates/apps, including dynamically selected or trait-based writers.
2. Trace the actual SEM server success lifecycle and enumerate every possible terminal infrastructure state. Determine whether SEM reports a distinct successful completion state, whether it emits a callback/event outside the polled snapshot, or whether success is intentionally owned by a different command.
3. Compare SEM's authoritative success signal with `classify_sem_state`; verify whether any current state is intentionally mapped to NoOp or `Released`, and whether mapping `Released` to failure is correct for the server contract.
4. Trace `DeliverySubmitted` → Review Run → `changes_requested/completed/approval` and verify whether the associated Delivery Run is terminalized elsewhere. Do not infer that Task completion automatically ends its Delivery Run.
5. On disposable PostgreSQL plus a test SEM adapter/server, reproduce a successful SEM execution through delivery submission and review. Inspect Delivery Run status, lease credentials, Run event, RunCompleted Outbox, active uniqueness and cleanup/release state.
6. Reproduce `changes_requested` followed by the next authorized execution attempt. Verify whether the old Delivery Run remains active and whether a new Run can be created without violating the active-Run unique index.
7. Keep the success-path question separate from the already recorded SEM MarkFailed defect; verify both success and failure convergence independently.
8. Inspect current test suites for success state mapping, Run terminalization and rework/new-Run. The author found no such case in the inspected `sem_dispatch.rs`, `outbox_events.rs`, delivery submission, and review paths; test sources were not executed.

Author-side disposition: source-level search found no Delivery Run success terminal writer in the inspected current repository, while SEM status mapping has no success action. This remains conditional pending verification of the SEM server contract and full writer enumeration. No implementation is authorized by this audit update.


## 30. Additional evidence — partial Task Plan materialization (2026-12-14)

Author-side findings are recorded in DEV-TASK-027 under “Partial Task Plan materialization can omit dependency edges — 2026-12-14”.

Independent reviewer must verify:
1. Confirm `MaterializeRequest.task_keys` intentionally supports selected-subset materialization and that `validate_plan_tasks` validates dependencies against the full revision rather than the selected subset.
2. Trace `key_to_task` population from previously materialized tasks and the selected-task insertion loop. Verify a dependency is inserted only when its upstream key is present in `key_to_task`, and that an absent key is silently skipped.
3. Reproduce a valid approved revision with A then B→A; materialize only B while A is absent. Verify B is created, A→B is absent, and no explicit unresolved dependency record/error is created.
4. Mark B ready using the normal human path and call `prepare_handoff`; verify whether it returns a payload despite A not being materialized/completed.
5. Materialize A afterward and verify the existing-B branch does not backfill A→B. Then verify whether the missing edge can be repaired through the ordinary dependency API after B is no longer draft/blocked.
6. Inspect the existing plan decomposition tests. The author found only `task_keys: None` and no selected-subset case; test sources were not executed.
7. Compare the plan revision dependency graph to persisted `task_dependency` rows and determine the intended contract for partial materialization before recommending a fix.

Author-side evidence is static source and test-source inspection only; no PostgreSQL reproduction or test execution was performed. No implementation is authorized by this audit update.


## 31. Additional evidence — SEM callback ingress and process-exit observation

Author-side findings are recorded in DEV-TASK-027 under “SEM callback ingress and process-exit observation boundary — 2026-12-14”.

Independent reviewer must verify:
1. Enumerate all AI-PM API routers, worker entry points, Inbox/Outbox consumers and application ports for any SEM→Platform callback or Runner process-exit observation handler. The author inspected `routes.rs`, `pm_execution.rs`, `sem_execution.rs`, the SEM adapter and SDK public surface; no callback ingress was found in those bounded paths.
2. Confirm the SEM SDK is client-only and identify the intended owner and implementation status of callback ingress, authentication, durable Inbox, idempotency and ACK-after-commit.
3. Reconcile the SEM README's callback boundary with the architecture README's documentation-only status and the current protocol draft. Establish which exact version, if any, is approved/frozen for implementation.
4. Trace the complete lifecycle from Runner Supervisor process-exit observation → SEM durable event → Platform callback/Inbox → AI-PM Run terminal decision. Do not equate process exit code 0, SEM release, or Task submission with business success.
5. Enumerate all production writers for Delivery Run terminal states across the entire AI-PM repository. Distinguish production code from direct SQL test fixtures. Verify whether the review test's manual succeeded update is compensating for a missing production writer or simply modeling an upstream finalizer outside the inspected path.
6. Verify the exact semantics of Delivery Run terminalization relative to MCP `pm_submit_result`, review enqueue, `changes_requested`, release, and creation of a new business attempt. Reproduce on disposable PostgreSQL and a test SEM callback adapter only after the protocol contract is confirmed.
7. Correct or qualify DEV-TASK-027 §29 if another authoritative production success writer or callback exists. If none exists, record the gap as a contract/implementation mismatch, not as an assumed SEM behavior.

Author-side evidence is bounded source and documentation inspection only. The SEM architecture README explicitly says the active design set is documentation-only and not a production implementation contract. No callback runtime, tests, or database reproduction was performed; no implementation is authorized.


## 32. Task Plan partial-materialization REST reachability

Review the 2026-12-14 addendum in DEV-TASK-027, “Task Plan partial-materialization REST reachability”.

Required independent checks:
1. Inspect the pinned `pm_plans.rs` route and confirm the public materialize endpoint passes `MaterializeRequest.task_keys` through without dependency-closure expansion or validation.
2. Inspect the handoff endpoint and confirm its task-level visibility/plan checks and its use of `prepare_handoff`; distinguish project visibility from dependency-graph correctness.
3. Reproduce the approved A, B→A plan by calling the REST materialize endpoint with only B selected while A is absent. Verify the persisted Task and dependency rows.
4. Mark B ready through the normal human-gated path, call the handoff endpoint, and determine whether the payload is returned despite the missing upstream.
5. Materialize A afterward and verify whether the existing-B idempotency branch backfills the missing dependency edge.
6. Inspect REST and application tests for subset materialization. The author found four `task_keys: None` call sites and no `task_keys: Some(...)` call sites in the inspected plan-decomposition test file; independently search the complete test tree before concluding coverage is absent.
7. Classify the issue as a dependency correctness gap, not an authorization bypass, unless separate evidence establishes an authorization failure.

Runtime reproduction must use a disposable database. Test sources inspected without execution are not runtime evidence. No implementation, migration, API change, merge, release or deployment is authorized by this review request.


## 33. TaskPlan approval transaction boundary and baseline supersession

Independently review the 2026-12-14 addendum in DEV-TASK-027.

Required checks:
1. Trace the full `design::decide_approval` transaction for `kind='task_plan'`, including approval row lock, call to `task_plan::apply_plan_decision`, nested transaction commit, `finalize_approval`, audit write and outer commit.
2. Confirm whether the TaskPlan/Revision state can commit while the approval row remains pending if outer finalization or commit fails. Use a disposable PostgreSQL fault-injection test at the boundary; distinguish a source-proven transaction split from a reproduced failure.
3. Inspect all callers of `apply_plan_decision`; determine whether any caller invokes it without the generic approval transaction and whether direct application calls can leave an approval row unfinalized.
4. Assess lock ordering between approval-row → TaskPlan-row in decision and TaskPlan-row → pending approval insertion in request. Use concurrency tests before claiming deadlock or livelock.
5. Trace baseline supersession and all downstream consumers of `source_baseline_id` / `implementation_baseline_id`. Verify whether an approved TaskPlan can still materialize tasks and hand off tasks after its baseline becomes superseded.
6. Establish intended semantics: immutable frozen snapshot may remain a valid historical authority after supersession, or supersession may block new materialization/handoff. Do not classify as a domain defect until the intended rule is confirmed.
7. Verify tests for baseline supersession after plan approval; the author did not find such a scenario in the inspected plan-decomposition suite. Search the complete test tree.
8. Report source baseline, exact files/blobs, tests executed, fault-injection results, and any limits. No implementation or schema/API changes are authorized by this review request.


## 34. TaskPlan revision-to-materialized-Task traceability

Independently review the 2026-12-14 TaskPlan revision traceability addendum in DEV-TASK-027.

Required checks:
1. Verify that each materialized Task pins the exact approved TaskPlan Revision and that the unique index provides idempotency per revision/key.
2. Reproduce approval of Revision V1, materialize a subset, approve V2 (which supersedes V1), then test handoff for a V1-derived Task. Determine whether current behavior is intentional preservation or violates the intended authorization semantics.
3. Verify whether TaskPlan supersession (aggregate status) differs from revision supersession and how each should affect existing Tasks.
4. Compare `plan_detail.materialized_tasks` with `plan_progress` after multiple revisions have materialized Tasks. Determine whether the different scopes are intentional and whether the API contract explains them.
5. Reproduce partial materialization of downstream B without upstream A, then materialize A in a later request. Verify whether the existing-B branch leaves B→A absent. Inspect the complete test tree for this scenario.
6. Report exact source/migration/test evidence and runtime results. No implementation or schema/API changes are authorized.


## 35. TaskPlan Resplit / Revision Diff semantics

Independently review the 2026-12-14 Resplit addendum in DEV-TASK-027.

Required checks:
1. Verify the actual REST/API behavior and response shape for resplit warnings; confirm whether the add/update/remove diff is only a summary or a persisted structured patch.
2. Verify the draft-only Plan status gate and the supported user path for returning/reopening a Plan before another Revision is created.
3. Reproduce a real resplit with one added, one updated, and one removed key. Materialize both revisions and inspect whether same-key Tasks coexist and whether any replacement/supersession relation is recorded.
4. Test old Task lifecycle states (draft, ready, running, completed) against removed/updated keys. Establish whether any existing task state transition or execution rule implicitly reconciles old Tasks.
5. Verify whether the existing-task prompt context should be scoped to the current Plan; inspect actual prompt and output handling, including preservation of human edits.
6. Reconcile the named `plan_lifecycle_and_resplit_preserves_materialized` test with its actual body. Determine which resplit behaviors it does and does not test; inspect any other test files for real `decompose` invocation and add/update/remove coverage.
7. Report exact source/test evidence and any runtime results. No implementation or schema/API changes are authorized.


## 36. TaskPlan / Requirement Revision provenance and Requirement-first target

Independently review the 2026-12-14 addendum in DEV-TASK-027, “TaskPlan / Requirement Revision provenance and Baseline-to-Requirement transition”. The Owner has confirmed the target direction: Requirement and its human-confirmed Revision are the normative need; a Requirement may exist without a WorkPackage/TaskPlan; planning later selects one or more confirmed Requirement Revisions. An independent ImplementationBaseline is not required as the normative requirement layer or mandatory intermediate. This is a target architecture decision, not a claim that existing source code has already removed Baseline.

Required independent checks:
1. Refresh and pin the current AI-PM default-branch HEAD; re-check the addendum's source blobs if HEAD differs from 44bd2be64838032f409708d817d80c7959c0ded3.
2. Verify that plan.task_plan and plan.task_plan_revision have no direct structured Requirement / Requirement Revision association and that current TaskPlan creation/decomposition is driven by source_baseline_id.
3. Trace design.design_requirement writes: verify same-tenant/project Requirement ownership, exact Requirement Revision ownership, approved-state requirement, and draft-only link mutation. Confirm its missing FK constraints and assess whether the application checks fully cover both endpoints and revision ownership.
4. Verify freeze_baseline snapshots exact Requirement/Revision pairs into JSON and identify which other kinds of context are mixed into that same payload (Design Revisions, ADRs, scope, acceptance, repositories, readiness).
5. Verify TaskPlan decomposition consumes the Baseline snapshot and Design Revision content, and that the TaskPlan Revision itself does not persist normalized Requirement references.
6. Verify materialization writes plan_revision_id, plan_task_key and implementation_baseline_id but does not create delivery.task_requirement rows. Compare with the ordinary Task↔Requirement write path and inspect whether any other materialization writer supplies those links.
7. Confirm the semantics and integrity of delivery.task_requirement: exact Requirement Revision pinning, Requirement/revision ownership, project/tenant constraints, and whether the relation can represent a Task implementing multiple Requirements.
8. Assess the recommended Requirement-first target without assuming one Requirement per Plan or one Requirement per Task. A Plan may span multiple confirmed Requirements; a Task should link only the Requirements it actually contributes to. Do not copy every Plan-level Requirement to every Task without an explicit mapping.
9. Classify existing Baseline fields before proposing removal: normative Requirement references, Design/ADR context, implementation scope, acceptance, repository snapshot and derived readiness metadata. Do not simply rename the Baseline object to Requirement or delete all payload fields as one operation.
10. Check historical pinning: later Requirement revisions must not silently rewrite the Requirement Revision selected by an approved TaskPlan Revision or already materialized Task. Report the required lifecycle behavior and any missing enforcement separately.
11. Inspect tests for Requirement revision changes between planning, approval, materialization and handoff. Clearly distinguish test-source presence from executed tests and runtime reproduction.
12. Report exact source SHA/blob evidence, persistence constraints, API/DTO coverage, tests executed (if authorized), and unresolved domain decisions. No implementation, migration, schema or API changes are authorized by this review request.

This review must assess conformance to the confirmed Requirement-first target, not treat the current Baseline-driven implementation as the target to preserve. No source changes are authorized.


## 37. Task ↔ Requirement Revision write/read path audit

Independently review the 2026-12-14 DEV-TASK-027 addendum “Task ↔ Requirement Revision write/read path audit”. Use the pinned AI-PM source baseline `44bd2be64838032f409708d817d80c7959c0ded3` unless the refreshed default-branch HEAD has changed; record the exact current HEAD and re-fetch all source blobs where necessary.

Required checks:
1. Verify the direct REST Task create route and `CreateTaskRequest` do not accept Requirement ID/Revision references and that the inspected REST routes do not expose `link_task_requirement` as a public operation.
2. Verify `link_task_requirement` checks Task tenant/project, Requirement ownership, exact Revision ownership and `approved` state; confirm transaction boundaries, idempotency and side effects (knowledge anchor, audit, Work Item registration/relation).
3. Verify `discovery_writeback` selects an approved Requirement Revision, creates draft Tasks and links each Task to that exact Revision through the centralized service.
4. Verify `command_executor::create_tasks` accepts only one optional `requirement_key` per TaskDraft, resolves `current_revision_id`, and writes `task_requirement` directly rather than calling the centralized service. Assess the current-pointer invariant and whether the missing local state check is sufficiently guarded elsewhere; do not claim an exploit without evidence.
5. Verify TaskPlan materialization does not write `task_requirement` and that its full-chain test does not assert Requirement links. Check whether any other TaskPlan materialization writer exists.
6. Verify the schema constraints in the 2026-11-15 constraint inventory: PK `(task_id, revision_id)` and composite FKs to Project, Task, Requirement and exact Requirement Revision. Independently locate the authoritative Migration DDL if possible. Assess the deferred target PK `(task_id, requirement_id)` and distinguish duplicate same-Requirement revision bindings from valid multi-Requirement links.
7. Verify Task Detail returns all direct Requirement links and the exact bound Revision state/version; verify Requirement impact marks stale bindings but does not invalidate/rewrite Tasks.
8. Verify `read.rs::task_context` uses a single latest linked Requirement Revision (`LIMIT 1`) and assess whether this is compatible with multi-Requirement Task execution context.
9. Inspect REST, MCP, command and DTO surfaces for Task↔Requirement Revision linkage. Distinguish public API, internal application service, AI writeback and legacy import/batch command. Do not infer MCP absence solely from one file; state the actual inspected scope.
10. Inspect tests: centralized service approved/idempotent behavior, rejection of non-approved/cross-project/mismatched Requirement Revision, batch command current-pointer behavior, TaskPlan mapping, and multiple Requirements per Task. Clearly label test-source coverage versus tests actually executed.
11. Assess Requirement-first design implications without automatically copying every Plan-level Requirement to every Task. Recommend an explicit Plan-Task-to-Requirement-Revision mapping, exact revision pinning, consistent materialization writer, historical preservation and execution-context read semantics.
12. Record all confirmed gaps, unresolved domain cardinality/lifecycle decisions, exact source SHAs and evidence. No code, Migration, API, schema, test or database changes are authorized by this review request.

The review must use the confirmed target: Requirement Revision is the normative need reference; TaskPlan/WorkPackage may reference multiple Requirements; each Task links only the Requirements it actually contributes to. Do not treat Baseline as the target normative intermediary.


## 38. TaskPlan handoff and MCP Requirement context contract

Independently review the 2026-12-14 DEV-TASK-027 addendum “TaskPlan handoff and MCP context contract” against the current AI-PM default-branch HEAD (expected baseline `44bd2be64838032f409708d817d80c7959c0ded3`; refresh and record exact SHA).

Required checks:
1. Verify all `prepare_handoff` gates and its exact returned payload. Confirm whether it queries or returns any `task_requirement` relation or Requirement Revision reference/content.
2. Inspect the full MCP server tool registry and the corresponding tool argument/implementation definitions. Confirm the actual task-context/list/claim tools and whether any tool can attach a Task to a Requirement Revision. Do not infer absence from one helper file.
3. Trace `pm_get_task_context` through `tools.rs` into `read.rs::task_context`; verify its project boundary and singular/latest Requirement semantics, including whether exact Requirement/Revision identifiers accompany the returned content.
4. Assess the combined execution path: TaskPlan handoff payload, MCP context read, RunContext construction and actual execution consumer. Verify whether the executor receives Requirement references from another channel not covered by the two APIs.
5. Compare the behavior for (a) discovery-generated Task with a direct approved `task_requirement` link, (b) TaskPlan-materialized Task with no direct Requirement link, and (c) a Task with multiple Requirement links. Identify what context each path actually receives.
6. Evaluate Requirement-first target implications: exact Revision provenance must survive Plan approval, materialization, handoff and execution; no silent substitution of latest/current Requirement Revision; multi-Requirement handling must be explicit. The body-loading strategy (embed bodies in handoff/RunContract or resolve them by exact IDs) may remain an implementation choice.
7. Inspect tests for handoff payload and MCP context behavior, especially zero/one/multiple linked Requirements and stale Revision bindings. Label test-source coverage separately from executed tests.
8. Record exact source SHAs, unresolved questions and evidence. No code, API, Migration, schema, test or database changes are authorized by this review request.

The target is Requirement-first and Revision-pinned; Baseline JSON is not an acceptable substitute for direct Requirement provenance in the new contract.


## 39. Requirement Revision REST / confirmation / event / DTO contract

Independently review the 2026-12-14 DEV-TASK-027 addendum “Requirement Revision REST / confirmation / event / DTO contract audit” against Idevance/ai-pm master @ 44bd2be64838032f409708d817d80c7959c0ded3 (refresh and record the exact current HEAD before review).

Required checks:
1. Verify the complete active Requirement REST route set in apps/pm-api/src/pm_requirements.rs, including the retirement of the old direct approve route and the draft→submit→confirm/reject lifecycle.
2. Verify CreateRequirementRequest, DraftRevisionRequest, ConfirmRevisionRequest and RejectRevisionRequest field requirements, defaults and serialization behavior. Confirm whether expected_row_revision and expected_current_revision_id are optional in the public JSON contract and whether service logic only checks supplied values.
3. Independently assess the stale-base scenario: create two pending revisions from the same current Requirement Revision, confirm the first, then confirm the second with only expected_content_hash. Determine whether the second can supersede the first without a base/current-pointer conflict. Do not report runtime reproduction unless a test is actually run in an authorized environment.
4. Verify the full authorization stack: REST project visibility, require_human_decision_context channel + DB principal-kind checks, application require_human, owning-Team active human membership. Check the global off-mode startup restriction and distinguish source proof from tests.
5. Verify confirmation transaction atomicity across old approved→superseded, selected Revision→approved, current_revision_id/row_revision update, requirement_confirmation insert and governance.audit_log write. Verify reject semantics and its Confirmation/audit fact.
6. Verify submit's split DB/Git behavior: pending_confirmation + audit transaction commits before Markdown/Git projection binding; verify the unbound-pending resubmission recovery path and identify failure windows without claiming atomicity across PostgreSQL and Git.
7. Inspect outbox.rs Requirement event catalog entries. Confirm all Requirement event specs currently have has_handler=false and enabled_by_default=false, and that Requirement service transitions do not invoke OutboxAppend. Verify whether any other active producer exists before concluding that the events are only placeholders.
8. Distinguish governance.audit_log actions (dot-separated) from Outbox event types (PascalCase). Confirm audit writes are not outbox publication and identify downstream consumers that currently cannot receive a Requirement lifecycle event.
9. Verify ProjectCommand::ApproveRequirementRevision remains in the domain DTO but is explicitly refused by command executor; inspect the MCP tool registry for any Requirement confirmation tool. State whether this is an intentionally retained compatibility DTO or an unresolved cleanup item, without assuming it is executable.
10. Inspect REST integration tests for create/draft/submit/confirm/reject, CAS, replay, team visibility and AI-principal behavior. Specifically check missing-token acceptance, stale expected_current_revision_id, sibling pending revision order, outbox event assertions, and whether AI denial is tested through REST or only directly at the service layer. Clearly label test-source inspection versus tests actually executed.
11. Report exact source SHAs, test evidence, contract gaps and recommendations. No source code, API, Migration, schema, test or database changes are authorized by this review request.

Review against the confirmed Requirement-first direction: Requirement Revision identity is the normative reference to be pinned by TaskPlan and Tasks. The review should clarify whether the confirmation concurrency contract guarantees that the selected Revision was based on the current Requirement state; it must not silently assume that content_hash alone provides that guarantee. Requirement event catalog registration is not active publication while all event specs are disabled and no producer exists.

## 40. Requirement / Task responsibility identity audit

Independently review the 2026-12-14 DEV-TASK-027 addendum “Requirement / Task responsibility identity audit” against Idevance/ai-pm master @ 44bd2be64838032f409708d817d80c7959c0ded3 (refresh and record exact HEAD before review).

Required checks:
1. Verify delivery.requirement.created_by is populated by Requirement creation and distinguish it from any ongoing accountable owner. Verify whether RequirementEntry / list / detail DTOs expose created_by and updated_by.
2. Verify initial and subsequent delivery.requirement_revision.created_by behavior. Confirm whether update_draft preserves the original author and how later editors are represented.
3. Verify confirm/reject facts in delivery.requirement_confirmation, the transitional requirement_revision.approved_by column, and whether the Confirmation record is the authoritative confirmer/rejecter fact.
4. Verify the complete Requirement create route and application service authorization. Determine which principal kinds/auth modes can reach it via require_project_visible; do not infer a human-only gate where none is called. Compare this with the product-level human-originated Requirement semantics, if that remains normative.
5. Verify Task creation attribution: Task row schema/insert, initial task_revision.created_by, audit actor, core.work_item.created_by and Task detail DTO. Establish whether Task creator is available in a stable read contract or only through auxiliary revision/audit/registry records.
6. Verify assignee_id semantics, allowed principal kinds and run-dispatch use. Distinguish execution assignment from Requirement accountability and Task creator.
7. Inspect every relevant Work Item creation call for Requirement and Task. Verify whether actor_type is hardcoded to human while the underlying operation can be initiated by an AI/Agent/service principal. If the source proves this, classify as attribution mislabeling, not an authorization bypass.
8. Search for any dedicated Requirement owner/accountable principal field, relation, or service API beyond the inspected DTO/service paths. Report search scope and avoid treating Project owning-Team or WorkItem.created_by as an individual Requirement owner.
9. Inspect tests for creator/author/confirmer/assignee separation and actor-type classification. Clearly distinguish test-source inspection from tests actually executed.
10. Record exact source SHAs, evidence, open domain decisions and recommendations. No code, API, Migration, schema, test or database changes are authorized by this review request.

Review principle: creator, Revision author, confirmer/rejecter, accountable owner and Task assignee are distinct roles. Do not collapse them. Any new accountable-owner model requires an explicit domain decision; it is not authorized by this audit.

11. Verify the active schema (including later migrations, not only migration 0001) for Requirement.created_by nullability/FK and Task.assignee_id constraints. Confirm whether Requirement creator referential integrity is guaranteed.
12. Verify CreateTaskRequest/UpdateTaskRequest assignment write paths and REST handlers. Determine whether assignee_id is checked for principal existence/activity/kind and project/team membership, or merely relies on the core.principal FK. Distinguish caller visibility from target-assignee authorization.
13. Trace automated Run eligibility separately. Confirm what checks require assignee kind dev_agent and whether project_agent_member / capability membership is validated before a Run can be claimed. Do not infer that a weak assignment write path necessarily enables cross-project execution.
14. Report the valid assignment target policy as an explicit open contract question if no single rule exists (human Team member vs project-authorized dev_agent vs other principal kinds). No implementation is authorized.


## 41. 2026-12-14 API / execution contract reconciliation addendum

Review the new [DEV-TASK-027 API / Execution Contract Reconciliation](../../capabilities/audits/DEV-TASK-027-API-EXECUTION-CONTRACT-AUDIT-2026-12-14.md) independently.

- AI-PM source baseline: `44bd2be64838032f409708d817d80c7959c0ded3`
- Frontend source baseline observed: `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c`
- This addendum is a review request only. It does not change the original source baseline for the earlier sections.

Required independent checks:

1. **F-API-01 — Run Revision read bypass:** independently trace Run creation, Task Revision snapshot creation and every Run-context read path. Reproduce Run R1 pinned to r1, mutate Task to r2, then fetch R1's execution context. Verify whether goal, scope/constraints, deliverables and acceptance criteria are returned from r2 rather than R1.task_revision_id. Inspect MCP/Runner adapters and any alternate execution-context reader. Assign severity and identify the exact fields affected.
2. **F-API-02 — RepoImport cancellation with custom idempotency key:** create an Import with a caller-supplied idempotency key, cancel it, and inspect Import, Attempt, inbound_event and Job. Verify whether the Job remains non-cancelled because cancel_import searches for import_id.to_string() instead of the stored caller key / actual event identity. Repeat with the default key as a control.
3. **F-API-03 — Analysis Run writer/status split:** compare pm-ai lifecycle writers with RepoImport proposal.rs direct insertion. Verify completed/failed vs succeeded, schema guards, idempotent reuse behavior and downstream consumers. Determine whether RepoImport is truly creating an Analysis Run or a distinct proposal-generation record.
4. **F-API-04 — Requirement / ADR dual CAS:** inspect the current request DTOs, REST deserialization, service guards and tests. Verify whether both expected_row_revision and expected_current_revision_id can be omitted while a formal decision still succeeds. Reproduce sibling pending revisions / stale base ordering if possible in a disposable database.
5. **F-API-05 — Work Item status projection:** enumerate every Requirement and ADR state writer and every Work Item status synchronizer. Verify whether Requirement/ADR transitions leave core.work_item.status at its creation-time value, while Task and Issue/Risk/Blocker transitions synchronize it.
6. **F-API-06 — Analysis Report identity/revision:** verify report.intake_id linkage, absence of analysis_run_id, borrowed KB body revision, lack of Report Revision and bare UUID PC/ProjC source references. Determine whether this is an accepted intake-centric architecture or an unresolved cross-domain contract decision.
7. **Positive human gates:** re-check Requirement/ADR REST human decision context, Analysis Report interactive close gate and current MCP tool registry. Do not misclassify Git-backed knowledge document confirmation as Requirement/ADR formal approval.
8. **Frontend parity:** obtain direct source access to ai-pm-frontend @ 26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c. Compare imports, Analysis Report, Task Revision and Run context API types with backend DTOs. The author-side code search did not return indexed files, so this criterion is currently NOT VERIFIED, not a pass.
9. Check whether existing tests cover each claimed behavior. Clearly separate source-level conclusions, test-source presence, tests actually executed and runtime reproduction.
10. Correct any overstatement or missing counter-evidence in the audit report. Do not implement fixes or change Task state.

Expected output:
- An independent review record with exact baseline(s), file paths/line ranges, reproduction evidence, PASS/PARTIAL/FAIL/NOT VERIFIED per finding, severity, and explicit limitations.
- A recommendation on which findings require separate implementation Tasks and which require Owner/domain decisions.
- No implementation, schema, Migration, API, test, PR, merge, release, deployment or Task-state change is authorized by this review addendum.

DEV-TASK-027 remains In Progress pending the full audit and independent review. This addendum does not activate DEV-TASK-031 or DEV-TASK-036.


## 42. Authorization clarification for 2026-12-14 addendum

The current DEV-TASK-027 authorization remains source/documentation read-only. For Section 41:
- The independent reviewer may independently inspect source and test code, challenge the findings, and provide source-level reproduction reasoning.
- Do **not** execute tests, create/use a database, run services, alter local or remote state, create branches/PRs, or perform runtime reproduction under the current authorization.
- If a finding cannot be conclusively reproduced from source, label it **NOT VERIFIED / runtime reproduction required** and specify the exact bounded disposable-environment procedure.
- Any disposable database or runtime validation requires a separate explicit Owner authorization before execution.
- No implementation or Task-state changes are authorized.

This clarification supersedes any broader implication of “reproduce” in Section 41 that could be read as permission to execute tests or runtime operations.


## 43. 2026-12-14 Outbox producer / wire contract refresh — independent review

**Status: COMPLETED.** Independent result: [DEV-REVIEW-015 §43 Outbox Wire Contract Independent Review Result](DEV-REVIEW-015-dev-task-027-outbox-wire-contract-independent-review-result-2026-12-14.md), commit `b2a9e49ad209f496c17ab5a863927d59e949f784`. The result confirms the principal mismatch findings, corrects the WP-3 retrieval-index handler characterization, and records additional validation/enablement and metadata findings. Runtime unknown-version behavior remains NOT VERIFIED. This closes §43 only; DEV-TASK-027 remains In Progress and no implementation authorization is granted.

Review the current-head refresh report independently:

[DEV-TASK-027 Outbox Producer / Wire Contract Refresh — 2026-12-14](../../capabilities/audits/DEV-TASK-027-OUTBOX-PRODUCER-WIRE-CONTRACT-REFRESH-2026-12-14.md)

Pinned AI-PM source baseline:
`44bd2be64838032f409708d817d80c7959c0ded3`

Required independent checks:

1. Read `crates/kb-pc-contracts/src/events.rs` and independently enumerate the wire catalog: event count, event_version, declared producer/consumer, idempotency hint and payload fields.
2. Read `crates/pm-application/src/outbox.rs` and independently count runtime EventSpec entries, has_handler/enabled_by_default distribution, and verify all wire events have runtime registrations.
3. Independently trace actual producer payloads for all 16 wire events. Do not rely on the 2026-12-09 matrix or the 2026-12-14 refresh as evidence. At minimum inspect Intake dispatch, KB analysis/signal, KB Memory/Document publication, PC analysis/proposal/publication, ProjC proposal/publication and processing-failed writers.
4. Independently trace every registered handler's required/optional payload reads. Confirm or refute undeclared `task_ref`, `source_ref`, `error_detail`, and `request_id` claims.
5. Confirm whether `pc.decision.submitted` producer emits the declared `decision` field or only generic Intake `source_ref`, and whether its handler is a real decision/proposal consumer or a stub.
6. Confirm whether `pc.conflict.detected` and `pc.evidence_requested` have first-party business producers; distinguish test fixtures from production writers.
7. Verify `kb.document_revision.published` transactional producer, payload, handler semantics, and whether its handler actually performs retrieval indexing or only notification/trace.
8. Verify whether `validate_payload_references` is a complete event-specific schema validator or only a DomainRef structural validator; trace whether PgOutboxAppend enforces schema/enablement.
9. Verify persisted `schema_version` is compared to the supported event version before handler invocation. Inspect claim materialization, dispatch and worker tests. Runtime unknown-version behavior must be NOT VERIFIED unless separately authorized.
10. Check stale comments and runtime producer metadata against current catalog and handler assembly.
11. Inspect existing test sources and distinguish test presence from tests actually executed. No tests may be executed under this authorization.
12. Correct any wrong event count, field claim, producer/consumer attribution, severity or missing counter-evidence.

Expected result:
- A separate independent review record with exact file paths, line ranges, blob SHAs and PASS/PARTIAL/FAIL/NOT VERIFIED per criterion.
- An explicit 16-row event verdict matrix and runtime catalog counts.
- A disposition of which mismatches are wire-contract defects, which are incomplete business capabilities, and which are merely stale comments/metadata.
- Runtime-only claims must remain NOT VERIFIED with a bounded disposable-environment plan.

Authorization remains strictly read-only:
- Source and documentation inspection only.
- Do not execute tests, start services, create/query databases, or mutate runtime state.
- Do not modify implementation repositories, migrations, schemas, APIs, CI, branches or PRs.
- Do not change DEV-TASK state, merge, release or deploy.
- Documentation result may be committed only to `Idevance/dev-ai-om` after independent review.

This review covers §43 only. It does not independently review all earlier DEV-TASK-027 audit tranches, accept DEV-TASK-027, or activate DEV-TASK-031 / DEV-TASK-036.


## 44. 2026-12-14 TaskPlan current-baseline revalidation — independent adversarial review

**Status: COMPLETED.** Independent result: [DEV-REVIEW-015 §44 TaskPlan Current-Baseline Independent Review Result](DEV-REVIEW-015-dev-task-027-taskplan-current-baseline-independent-review-result-2026-12-14.md) (commit `04cfcff`, result blob `1f56ab1cad82d657bd8c97ee184d507a16f3810c`). All 9 original-report blob pins verified MATCH at `44bd2be6`; TP-CUR-01/02/03/04 independently confirmed at source level (checks 1–4 PASS; full 12-table constraint census added: 0 PK / 0 FK / 10 UNIQUE + 2 partial unique indexes / 31 CHECK / 4 triggers); check 5 PARTIAL — no counterexample coverage confirmed, but the report's "all materialization tests pass `task_keys: None`" is corrected (REST e2e FLOW-09 uses `task_keys: ["t1","t2"]`, a full-subset happy path). Runtime reproduction remains NOT VERIFIED. This closes §44 only; DEV-TASK-027 remains In Progress and no implementation authorization is granted.

Original review request (for provenance):

Review the current-baseline TaskPlan revalidation independently:

[DEV-TASK-027 TaskPlan Current-Baseline Revalidation](../../capabilities/audits/DEV-TASK-027-TASKPLAN-CURRENT-BASELINE-REVALIDATION-2026-12-14.md)

Pinned AI-PM source baseline:
`44bd2be64838032f409708d817d80c7959c0ded3`

Required independent checks:

1. Independently trace the direct REST/application Plan creation path, AI decomposition admission path, approval path and materialization path. Confirm or refute whether a same-project `superseded` / non-`frozen` Implementation Baseline can be attached at creation or materialized after later supersession. Compare with the direct Task creation baseline guard.
2. Independently inspect `MaterializeRequest.task_keys`, subset selection, approved revision dependency validation, existing Task lookup and dependency-edge insertion. Determine whether a selected Task can be materialized without a declared prerequisite that is neither already materialized nor selected. Inspect `prepare_handoff` and progress readers to determine whether they reconstruct omitted dependencies from the approved Plan revision.
3. Trace the full TaskPlan approval transaction boundary. Identify transaction T1/T2, row locks, commits, approval finalization and all failure/retry behavior. Search for any outbox/reconciliation/fault-injection mechanism that mitigates the split-commit window.
4. Independently enumerate the tables created by migrations `0010_design_domain.sql` and `0011_task_plan_domain.sql`. Count PK, FK, UNIQUE, CHECK and trigger declarations. Distinguish absent relational constraints from the constraints that are present.
5. Inspect current tests and identify exact coverage for: superseded baseline through direct Plan create→approve→materialize; partial materialization with a missing prerequisite; approval finalization failure after Plan transaction commit; and DB identity/referential integrity. Do not execute tests.
6. Correct any stale prior finding, source line, blob SHA, count, severity or missing counter-evidence. Distinguish a source-level reachable path from a runtime-reproduced defect.

Expected result:
- A separate independent review record with exact source paths, line ranges and blob SHAs.
- Per-finding PASS / PARTIAL / FAIL / NOT VERIFIED.
- Explicit counter-evidence and test-source coverage matrix.
- Clear distinction between migration DDL evidence and live database catalog evidence.
- Runtime-only claims remain NOT VERIFIED unless separately authorized.

Authorization remains strictly read-only:
- Source, migration, test-source and documentation inspection only.
- Do not execute tests, start services, create/query databases, or mutate runtime state.
- Do not modify implementation repositories, schemas, migrations, APIs, tests, CI, branches or PRs.
- Do not change DEV-TASK state, merge, release or deploy.
- The independent result may be committed only to `Idevance/dev-ai-om` after review.

This review covers §44 only. It does not independently review all earlier DEV-TASK-027 audit tranches, accept DEV-TASK-027, authorize remediation, or activate DEV-TASK-031 / DEV-TASK-036.


## 45. 2026-12-14 TaskPlan materialization / Work Item projection — independent adversarial review

**Status: COMPLETED.** Independent result: [DEV-REVIEW-015 §45 TaskPlan Work Item Materialization Independent Review Result](DEV-REVIEW-015-dev-task-027-taskplan-work-item-materialization-independent-review-result-2026-12-14.md) (commit `d6bc6b5`, result blob `faf95008a954be28d210f0cde86b6a75cd0334b3`). All 6 original-report blob pins verified MATCH at `44bd2be6`; TP-WI-01's three sub-claims independently confirmed at source level (checks 1–4 and 6 PASS; full 49-trigger migration census added — only `tg_task_fill_code` touches `delivery.task`, code-fill only); checks 5 and 7 PARTIAL — registry-row absence is PA-05-designed eventual registration that self-heals at the first `apply_task_transition` (the designed flow's mark-ready step, a semantic no-op since `draft`/`ready` both map to `open`), while the `created` Activity entry and per-Task `task.create` audit are permanently missing with no backfill path. Runtime remains NOT VERIFIED. This closes §45 only; DEV-TASK-027 remains In Progress and no implementation authorization is granted.

Original review request (for provenance):

Review [DEV-TASK-027 TaskPlan Materialization / Work Item Projection Audit](../../capabilities/audits/DEV-TASK-027-TASKPLAN-WORK-ITEM-MATERIALIZATION-AUDIT-2026-12-14.md) independently against Idevance/ai-pm master @ `44bd2be64838032f409708d817d80c7959c0ded3`.

The audit's candidate finding TP-WI-01 is that TaskPlan materialization inserts delivery.task rows directly but does not reproduce the ordinary Task creation path's per-Task governance audit, core.work_item registration, or Work Item created activity.

Required independent checks:

1. Independently trace every write performed by `task_plan::materialize_plan` from its REST entry to transaction commit. Confirm whether it directly inserts Task rows and whether it writes any per-Task `task.create` audit, Work Item registration, or Work Item Activity.
2. Compare the complete ordinary `pm_write::create_task` transaction. Verify whether Task Revision snapshot, `task.create` audit, `ensure_work_item` and `record_activity(activity_type='created')` are all committed atomically.
3. Search all active migrations and database triggers for any Task INSERT trigger or other automatic path that creates `core.work_item` / `core.work_item_activity`. Distinguish the Task-code trigger from registry creation.
4. Search all application writers, workers, outbox handlers and read paths for a fallback that automatically registers Plan-materialized Tasks. In particular inspect `ensure_work_item_for_target`, Task Product linking, Task detail/list reads, Work Item feeds and relations. Do not assume the helper runs merely because it exists.
5. Verify the Work Item target allowlist and the intended registry contract for Task. Establish whether Work Item registration is required at Task creation or intentionally eventual/optional for Plan-created Tasks.
6. Inspect `crates/pm-ai/tests/plan_decomposition.rs` and REST FLOW-09 plus any other relevant tests. Determine whether they assert one Work Item and one created activity per materialized Task, or a per-Task `task.create` audit. Test execution is prohibited.
7. Assess impact narrowly: Work Item discovery/feed/relation visibility and per-Task audit/activity parity. Do not claim that Task lifecycle status projection is broken; the separate Work Item Status Projection Audit already found Task transition synchronization wired.
8. Correct any overstatement, identify counter-evidence, and assign severity based on actual consumers and intended contract. If no required Work Item invariant exists for this path, mark the candidate refuted or not verified rather than assuming parity.
9. Pin exact source blobs and line ranges, distinguish source-level reachability from runtime behavior, and state whether any read-side fallback or production row evidence remains NOT VERIFIED.

Expected result:
- A separate independent review record with exact baseline, file/blob pins, evidence and PASS / PARTIAL / FAIL / NOT VERIFIED per criterion.
- A concise verdict for TP-WI-01 and any corrections to the original report.
- Test-source coverage matrix; no tests executed.

Authorization remains strictly read-only:
- Source, migration, test-source and documentation inspection only.
- Do not execute tests, start services, create/query databases, or mutate runtime state.
- Do not modify implementation repositories, schemas, migrations, APIs, tests, CI, branches or PRs.
- Do not change DEV-TASK state, merge, release or deploy.
- The independent result may be committed only to `Idevance/dev-ai-om` after review.

This review covers §45 only. It does not independently review all earlier DEV-TASK-027 audit tranches, accept DEV-TASK-027, or activate DEV-TASK-031 / DEV-TASK-036.

## 46. 2026-12-14 Document Processing lifecycle / worker concurrency — independent adversarial review

**Status: COMPLETED.** Independent result: [DEV-REVIEW-015 §46 Document Processing Lifecycle Independent Review Result](DEV-REVIEW-015-dev-task-027-docproc-lifecycle-independent-review-result-2026-12-15.md) (commit `5fd46c6`, result blob `57798460516670ed83d2cdc5e9c1e44e351dc07b`). All 9 request-pinned blob pins verified MATCH at `44bd2be6`; DP-LC-01 / DP-LC-02 / DP-LC-03 all CONFIRMED at source level with independent severity **P2** each: parse commits job-terminal status outside the mappings transaction (finish_job via pool at `docproc_worker.rs`:369–378 inside a tx opened at 360 whose inline comment claims single-transaction), and the lost completion event is **unrecoverable through the API** (`uq_job_active_config` blocks re-enqueue while a terminal row exists; `retry_job` accepts only `failed`); cancelled jobs retain parse artifacts/mappings and OCR/compare/export emit `completed` regardless of the discarded `finish_job` result while the `fail_job==false` conflation emits `failed` for cancelled jobs; `ClaimedJob` carries no fencing token and `finish_job`/`fail_job` check only `id + status='processing'` with no heartbeat, diverging from the platform's own `delivery.task_run` fencing precedent (`lease_generation` + owner-predicated `renew_lease`). All four test absences confirmed; log-and-ack DocProc handler is a documented P1 deferral; KB handoff is draft-only with confirmation-time checksum revalidation and has **zero production callers** at this baseline. Runtime timing NOT VERIFIED. 2026-12-15 second-session re-verification re-checked every load-bearing citation at the pinned baseline — all confirmed, no amendment. This closes §46 only; DEV-TASK-027 remains In Progress and no implementation authorization is granted.

Review the source-level findings in [DEV-TASK-027 Document Processing Lifecycle / Worker / KB Handoff Audit](../../capabilities/audits/DEV-TASK-027-DOCUMENT-PROCESSING-LIFECYCLE-AUDIT-2026-12-14.md) against the exact AI-PM baseline `44bd2be64838032f409708d817d80c7959c0ded3`.

Pinned source blobs:
- `migrations/0016_docproc_domain.sql` — `5a1691b3f3d52c18c619b8f70e2112f8f3d189a9`
- `migrations/0017_kb_docproc_source_ref.sql` — `30aaa331e833478550d3990f3a297d6992c7bcbf`
- `crates/pm-application/src/docproc_service.rs` — `246b56ae40d1c9732e18271858dce4424d00bf9b`
- `crates/pm-infrastructure/src/docproc_worker.rs` — `fc66f9c9769ffb05fc37432f08bc6e43786f8eef`
- `crates/pm-infrastructure/src/outbox_handlers.rs` — `d6f5c0b2379d078c3a8b4ab42333cdc21c4a2477`
- `apps/pm-api/src/docproc.rs` — `32987431859bfa57727304549e9f6da35efb50f6`
- `crates/pm-application/src/kb_service/document.rs` — `84ede9d19c370699dc0e0dce7c4e6577cf1468a7`
- `crates/pm-application/tests/docproc_pipeline.rs` — `11e1de4fea1d56882fa79a06703297086deade0e`
- `apps/pm-api/tests/docproc_boundary.rs` — `8297e1a1737353b00301ad6d7d16cc3fbf65ada0`

### Required independent checks

1. **DP-LC-01 — Job/outbox atomicity:** independently trace `finish_job`, parse mappings and `append_team` / `emit_completed` for parse, OCR, compare and export. Determine whether terminal Job status can commit without the corresponding outbox event, and whether rollback leaves mappings/status inconsistent.
2. **DP-LC-02 — In-flight cancellation:** independently trace `cancel_job`, worker completion and error/timeout handling. Check whether a cancelled Job can retain artifacts/mappings or emit `DocprocJobCompleted` / `DocprocJobFailed`. Distinguish the parse branch from OCR/compare/export branches.
3. **DP-LC-03 — Lease fencing:** independently trace claim/reclaim predicates and all finish/fail writes. Determine whether a worker whose lease was reclaimed can still finalize or clear the current worker's lease. Check for lease renewal, owner predicates, fencing tokens or other mitigation.
4. **Test coverage:** inspect source only. Determine whether tests cover outbox failure after terminal status, cancellation after claim, terminal events after cancellation, and stale-worker writes after lease reclaim.
5. **Boundary controls:** verify the DocProc event handler's log-and-ack behavior is explicitly documented as deferred P1 consumption, and verify KB ingestion remains draft-only with confirmation-time artifact checksum revalidation. Do not misclassify intentional deferrals as unrecorded defects.

For each finding provide PASS / PARTIAL / FAIL / NOT VERIFIED, exact source paths and line ranges, blob SHA, counterexamples and any corrections to the audit report. Distinguish source-level reachability from runtime reproduction. Do not assume tests pass.

### Strict boundaries

- Read-only inspection of the pinned AI-PM source and test code only.
- Do **not** execute tests, start services, query or mutate a database, or perform runtime/concurrency reproduction.
- Do not modify AI-PM or any implementation repository.
- Do not change DEV-TASK-027 or any other Task state; do not create implementation tasks, branches or PRs.
- Write the independent result as a new Markdown file in `Idevance/dev-ai-om/docs/dev/reviews/` and commit/push only that review document to `dev-ai-om` main.
- This review covers §46 only. It does not accept DEV-TASK-027 and does not authorize remediation.


## 47. 2026-12-14 Task assignment / executor authorization — independent adversarial review

**Status: COMPLETED.** Independent result: [DEV-REVIEW-015 §47 Task Assignment / Executor Authorization Independent Review Result](DEV-REVIEW-015-dev-task-027-task-assignment-executor-authorization-independent-review-result-2026-12-15.md) (commit `0c699d0`, result blob `359327b176b16000c04f9dc6aa293c6890b85502`). All 12 audit-cited blob pins verified MATCH at `44bd2be6`; TA-01 confirmed at source level with calibration: producer matrix has three distinct predicate sets (REST none / command channel membership-only via `bootstrap.rs:435–448` / auto-resolver strict), TaskReady fast path trusts any preassigned assignee (`outbox_handlers.rs:108–109`), and no production channel binds the executing identity to `task.assignee_id` (MCP lease binds to caller; SEM payload carries no principal at all; Model B `claim_once` unwired; SEM dispatch loop live in `ai-pm-worker/main.rs:209–240`). Assignee-semantics question left PARTIAL as an Owner product decision (three in-repo surfaces treat `assignee_id` as the execution-subject authority). Bounded severity **P2** — eligibility-consistency/identity-attribution gap, not privilege escalation; runtime exploitability NOT VERIFIED. This closes §47 only; DEV-TASK-027 remains In Progress and no implementation authorization is granted.

Candidate finding TA-01: REST Task create/update persist `assignee_id` without checking target principal kind/activity/Project Agent authorization; TaskReady trusts any preassigned non-NULL assignee and bypasses `resolve_role_assignee`; Run claimability checks only `principal.kind='dev_agent'`, whereas the automatic resolver also checks active principal, enabled Project Role, non-revoked capability and `ai.project_agent_member`.

Required independent checks:

1. Re-fetch all source blobs and verify the exact baseline pins. Independently trace REST create/update and every production Task assignment writer, including TaskReady auto-resolution, Discovery, RepoImport, TaskPlan and any command/MCP/internal producer.
2. Determine the intended semantics of `delivery.task.assignee_id`: business assignee, executable Agent identity, or a field serving both roles. Do not assume a human assignee is invalid for business ownership; existing Run policy denies non-`dev_agent` principals as executors.
3. Compare the preassigned TaskReady fast path with `ai_roles::resolve_role_assignee`. Establish whether a preassigned Agent is supposed to be revalidated for active state, Project Agent membership, capability and role eligibility.
4. Trace the full Run claim identity chain: MCP caller authorization, `resolve_project_executor`, REST/client credential route, `claim_core`, Task assignee predicate, Runner/SEM dispatch identity. Determine whether actual executor principal/device is bound to the Task assignee or merely authorized for the Project.
5. Inspect all relevant schema/migrations and triggers. Confirm the actual `assignee_id` FK shape, whether `core.principal` is tenant-scoped, and whether any later migration adds an assignment-target constraint.
6. Inspect tests for human assignee, inactive Agent, Agent absent from `ai.project_agent_member`, Agent authorized only in another Project, revoked capability and mismatch between Task assignee and resolved Project executor. Test execution is prohibited.
7. Assess counter-evidence and distinguish:
   - an intentional business assignee vs executable executor distinction;
   - a missing assignment validation invariant;
   - a claim-time identity-binding gap;
   - a runtime exploitability claim (which must remain NOT VERIFIED absent permitted evidence).
8. Give PASS / PARTIAL / FAIL / NOT VERIFIED per check, exact file/line/blob pins, and a bounded severity only if the product contract and actual identity chain support it. Do not call this a cross-tenant or arbitrary code-execution vulnerability without evidence.
9. Correct the audit report where necessary. If no invariant requires preassigned assignee qualification or equality with the Project executor, explicitly refute the corresponding subclaim.

Expected result: a separate independent review record with exact source pins, intended-contract analysis, producer/claim identity matrix, test-source coverage and a concise final verdict for TA-01.

Authorization remains strictly read-only:
- Source, migration, test-source and documentation inspection only.
- Do not execute tests, start services, create/query databases or mutate runtime state.
- Do not modify implementation repositories, schemas, migrations, APIs, tests, CI, branches or PRs.
- Do not change DEV-TASK status, merge, release or deploy.
- Commit the independent result only to `Idevance/dev-ai-om` after completing the review.

This review covers §47 only. It does not accept DEV-TASK-027, authorize remediation, or activate DEV-TASK-031 / DEV-TASK-036.


## 48. 2026-12-15 ACP-06 Checkpoint cross-scope integrity — independent adversarial review

**Status: COMPLETED.** Independent result: [DEV-REVIEW-015 §48 ACP-06 Checkpoint Cross-Scope Integrity Independent Review Result](DEV-REVIEW-015-dev-task-027-acp06-checkpoint-cross-scope-integrity-independent-review-result-2026-12-15.md) (commit `aad2386`, result blob `a74f1d066d9ad217c2c24fb1676261256b26d8d4`). All 9 request-pinned blobs verified MATCH at `44bd2be6`; the author's Confirmed Checkpoint registration gap is CONFIRMED with no factual error: `authorize` (`caller.rs:117-157`) has no Task/Run parameters at all, `report_checkpoint` (`tools.rs:1819-1844`) performs no `verify_lease` equivalent, `register_checkpoint` (`acp06_07.rs:66-87`) binds caller-supplied Task/Run verbatim under five single-column existence-only FKs, and the live continue-payload reader is an inline `run_id`-only SELECT (`worker_command.rs:130-136`) — the module's own `latest_for_run` is production-dead at this baseline. Calibrations: the row's own tenant/project pair is always self-coherent (`require_project_member` forces own-Tenant Project; cross-Tenant is representable only in the Task/Run references, given known IDs); consumption delivers caller-controlled `file_path`/`content_hash` into the foreign Run's payload, superseding legitimate checkpoints via `created_at DESC`, with `(run_id, content_hash)` idempotency slot-squatting and `checkpoint.registered` audit misattribution as sharpening effects; `grant_execution_authorization`'s optional interaction_id has no reachable public mismatch caller (REST derives project from the tenant-scoped run row and passes `None`, `pm_runs.rs:160`); the weak single-column-FK shape is family-wide across the seven ACP delivery child tables while composite Project+Run FKs exist elsewhere in the same baseline (review/verdict/commit family) — PARTIAL on "isolated vs consistent policy". Bounded severity **P2**; runtime exploitability NOT VERIFIED. This closes §48 only; DEV-TASK-027 remains In Progress and no implementation authorization is granted.

### Review target and source pins

- Consolidated DDL: `migrations/0001_baseline.sql`, blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- MCP caller authorization: `crates/pm-mcp/src/caller.rs`, blob `79aa04ef93e4ee4dfbc4f3548fe1ac40968e1e6d`.
- MCP tool: `crates/pm-mcp/src/tools.rs`, blob `8c819a230c5bc279f2ae15b51df46c2bddffb6f2`.
- Application writer: `crates/pm-application/src/acp06_07.rs`, blob `7a4f11ab1413dfaa64ab97b45302b982898edec8`.
- Normal Interaction writer: `crates/pm-application/src/interaction.rs`, blob `baec99495d5b52a94489a5103b3117cd6618b1bb`.
- Continuation reader/writer: `crates/pm-application/src/worker_command.rs`, blob `453f912927c0bb2fa260358233d426c607d5261a`.
- REST authorization route: `apps/pm-api/src/pm_runs.rs`, blob `351468f869b745f0fc45e71699e07357eb16e1f6`.
- Test sources: `crates/pm-application/tests/acp06_07.rs`, blob `4b828871fb6785a40c145cf129c5d08dfe704115`; `crates/pm-mcp/tests/tools.rs`, blob `73fd6eca82c644631fd2c837d12edbf753f16d1b`.

Re-fetch and verify every source pin at the exact baseline before relying on the author-side trace. If any pin differs, report the mismatch and inspect the actual baseline blob; do not silently substitute a later branch.

### Required independent checks

1. Trace the full public `pm_report_checkpoint` path from MCP registration and caller authorization through `report_checkpoint` into `register_checkpoint`. Identify every caller-supplied field and every server-derived field.
2. Verify whether `authorize(project_id)` establishes only caller membership/visibility and executor resolution, or also binds the supplied `task_id` and `run_id` to that Project. Compare the Checkpoint path with `report_interaction` and its `verify_lease` / Run-context checks.
3. Inspect the exact INSERT SQL and all applicable DDL constraints for `delivery.task_checkpoint`. Determine whether Tenant, Project, Task and Run are tied together by composite constraints or only independently reference existing rows. Distinguish “each referenced row exists” from “the tuple belongs to one Project/Tenant”.
4. Verify whether a caller authorized for Project A can, at source level, submit Task/Run identifiers belonging to Project B and create a Checkpoint row with a mixed scope tuple. State separately whether the source permits same-Tenant cross-Project and cross-Tenant mismatches; do not assume IDs are guessable or claim runtime exploitation.
5. Trace `worker_command::issue_continue_command` and all other Checkpoint readers. Verify whether the latest Checkpoint is selected by `run_id` alone and whether Project/Task/Tenant are revalidated before its file path/hash enters a later command payload.
6. Determine whether a mismatched Checkpoint can affect a Run other than the one the caller intended, and describe the exact data-flow consequence. Separate persistence of a malformed row from downstream consumption of that row.
7. Inspect the normal Interaction → Response → Worker Command → Response Delivery → Continuation transaction. Verify the author-side distinction: normal application composition derives IDs from a locked, Project-scoped Interaction, while the database itself does not enforce every duplicated-scope tuple. Do not generalize the public Checkpoint gap to every ACP child relation.
8. Inspect `grant_execution_authorization` and its public REST callers. Confirm whether the optional Interaction ID can be mismatched through any reachable public path; the author reports the inspected REST route passes `None`. Do not report a service-only parameter as a public exploit without a reachable caller.
9. Inspect both pinned test files for positive Checkpoint registration/idempotency and negative Project/Tenant mismatch cases. Report test-source presence/absence only; do not claim tests pass.
10. Compare the relevant Checkpoint constraints with the stronger composite Project+Task / Project+Run constraints elsewhere in the same schema. Identify whether the gap is isolated to Checkpoint or part of a consistent schema policy.
11. Give PASS / PARTIAL / FAIL / NOT VERIFIED per sub-check, exact paths/line ranges/blob SHAs, counter-evidence, and a bounded severity only where the intended contract and source reachability support it. Explicitly distinguish source-level reachable behavior from runtime exploitability.
12. If the evidence supports a correction to the author-side Task record, specify the exact wording and whether the existing finding should be narrowed or withdrawn. Do not modify the original audit or Task record.

### Authorization and boundaries

- Read-only source, migration and test-source review only.
- **Do not execute tests, start services, create/query databases, insert mismatched rows, or perform runtime reproduction.** Runtime behavior must remain NOT VERIFIED; provide a bounded disposable-environment reproduction plan separately if source inspection cannot settle a question.
- Do not modify AI-PM or any implementation repository, schema, migration, API, tests, CI, branch or PR.
- Do not create remediation Tasks or change DEV-TASK-027 status.
- Commit the independent result only to `Idevance/dev-ai-om/main`, after completing the review.
- This review closes §48 only. It does not accept DEV-TASK-027, authorize remediation, or activate DEV-TASK-031 / DEV-TASK-036.


## 49. 2026-12-15 Delivery Run successful terminal path after SEM migration — independent adversarial source review

**Status: COMPLETED.** Independent result: [DEV-REVIEW-015 §49 Delivery Run Successful Terminal Path Independent Review Result](DEV-REVIEW-015-dev-task-027-s49-delivery-run-success-terminal-path-independent-review-result-2026-12-15.md) (commit `4c5ccd8`, result blob `b703ec48d17be32e4ea02fdea9fdce72e61bec8b`). Both pinned baselines verified (`44bd2be6` present, no drift; SEM `73e64369` inspected exactly at pin although `Idevance/sem` main has since advanced to `0ac63c8`); all 8 author-cited blobs MATCH. The author finding is **CONFIRMED with zero factual errors**: exactly one production `status='succeeded'` writer exists on `delivery.task_run` (`review/worker.rs:252-256`, hard-guarded `run_kind='review'`), the transition guard *permits* Delivery `Claimed/Running→Succeeded` edges that no writer takes, and `uq_task_run_active` plus the TaskReadyHandler L0 silent skip / L2 23505-as-idempotent-success structurally confirm the active-slot-across-rework consequence, with no automatic slot-release path (only human REST cancel / project archival). Check-1 resolves as a definitive negative, stronger than NOT VERIFIED: at the pinned pair SEM has no success signal at any layer — the 16-state wire vocabulary contains none, the pinned server can only produce `accepted`/`release_requested`, and contract text bars inferring business success from process exit or release. Sharpenings: F-1 the producible state set is disjoint from every `classify_sem_state` arm, so `sync_round` is a permanent NoOp against the pinned server and even claimed/running progression cannot occur; F-2 a never-terminalized Run is permanently excluded from the terminal-only `release_terminal_round` scan, leaking both the AI-PM slot and the SEM release; F-3 SEM-channel Runs never receive a lease (`claim.rs` excludes `executor_kind='sem'`; `verify_row` rejects NULL `lease_token_hash` with Forbidden), so the accepted-MCP-submission path — the system's only business-success fact — is independently unreachable on SEM Runs (registered as an owner contract question, not asserted as a defect against an unfrozen contract). Severity **P2** bounded (SEM channel staging-only by the worker's own label; protocol DRAFT/unratified; success side-effect contract itself unfrozen); runtime NOT VERIFIED. This closes §49 only; DEV-TASK-027 remains In Progress and no implementation authorization is granted.

Original request package: independently review the author-side finding recorded in DEV-TASK-027 under “Delivery Run successful terminal path after SEM migration — 2026-12-14”. Determine whether the current source evidence supports the conclusion that a successful SEM execution has no production path to terminalize its AI-PM Delivery Run, and whether this can leave the Task's active-Run uniqueness slot occupied across submit/review/rework.

### Fixed source baselines

- AI-PM: `44bd2be64838032f409708d817d80c7959c0ded3`.
- SEM: `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` (the exact SEM baseline recorded in DEV-TASK-027; do not silently substitute a later main head).
- Re-fetch and verify every cited blob at its exact pinned commit. If a pin differs, report it and inspect only the pinned object unless explicitly identifying later drift as a separate observation.

### Required checks

1. Establish SEM's authoritative successful-execution signal and its lifecycle meaning from the pinned SEM server/domain/protocol source. Distinguish successful delivery/start from successful task execution; do not equate Released, Delivered, or process exit with business success without contract evidence.
2. Trace the SEM → AI-PM status/event/callback path for that success signal, including producer, transport, consumer, mapping, idempotency and retry behavior. Identify any disabled, unregistered, or unconsumed success event.
3. Exhaustively search the pinned AI-PM production source for Delivery Run terminal-success writers and all callers. Include REST/MCP, worker, SEM sync/dispatch, review, delivery submission, Outbox/event handlers and recovery paths. Distinguish Review Run success from Delivery Run success.
4. Trace the complete business lifecycle: SEM execution success → AI-PM Run terminalization → Task submission → review decision (approved / changes_requested) → rework/new Delivery Run. Identify which component owns each transition and whether any existing path can legitimately leave the Delivery Run active.
5. Inspect the active-Run uniqueness predicate and all relevant Run/Task transitions. Determine whether a still-active Delivery Run can block a subsequent Run for the same Task, and whether any normal transition or cleanup path releases that slot.
6. Trace terminal side effects expected by the AI-PM contract: lease/token cleanup, task_run_event, audit, RunCompleted Outbox event, Task counters/state and retry/rework eligibility. Compare any success path found with the ordinary terminalization transaction; do not assume every side effect belongs on every terminal path without contract evidence.
7. Inspect pinned tests for SEM success mapping, Delivery Run terminalization, Task rework and second-Run creation. Report source coverage only; do not execute tests or claim they pass.
8. Search for counter-evidence outside the initially cited modules, including generated/adapter code and cross-repository SEM callbacks. State whether the original audit's “no success writer” conclusion is confirmed, narrowed, or refuted.
9. For each sub-check, provide PASS / PARTIAL / FAIL / NOT VERIFIED, exact paths/line ranges/blob SHAs, supporting and contrary evidence, and a bounded severity only if the intended contract and reachable source path support it.

### Boundaries

- Read-only source, protocol, migration, test-source and documentation inspection only.
- **Do not execute tests, start services, create/query databases, inject SEM states, or reproduce submit → review → rework.** Runtime and end-to-end behavior remain NOT VERIFIED.
- Do not modify AI-PM, SEM or any implementation repository; no schema/API/test/CI/branch/PR changes.
- Do not create remediation Tasks or change DEV-TASK-027 status.
- Commit the independent result only to `Idevance/dev-ai-om/main`.
- This review closes §49 only. It does not accept DEV-TASK-027 or authorize implementation/remediation.


## 50. 2026-12-15 Artifact delegation (LMMS 授权凭证) lifecycle — independent adversarial source review

**Status: COMPLETED.** Independent result: [DEV-REVIEW-015-dev-task-027-s50-artifact-delegation-lifecycle-independent-review-result-2026-12-15.md](DEV-REVIEW-015-dev-task-027-s50-artifact-delegation-lifecycle-independent-review-result-2026-12-15.md) (result blob `90330158`; report committed and corrected on 2026-12-15). Verdict: DELG-01/02 CONFIRMED; DELG-03/04/05 NARROWED; P2/P3 remain Owner-calibration candidates; runtime NOT VERIFIED. Author-side result: [DEV-TASK-027 Artifact Delegation Lifecycle Audit](../../capabilities/audits/DEV-TASK-027-ARTIFACT-DELEGATION-LIFECYCLE-AUDIT-2026-12-15.md) (commit `283445c`).

Domain coverage note: §41–§49 do not touch the delegation contract (verified against the request sections and the task record); this is the first DEV-TASK-027 tranche on the Artifact Delegation domain object — the AI-PM↔artifact-service cross-service authorization contract.

### Fixed source baselines

- AI-PM: `44bd2be64838032f409708d817d80c7959c0ded3` (zero drift at audit time).
- artifact-service: `c83aa1c99b35cfb5490125ad7a2e18524fee8b1c` (zero drift at audit time; the baseline recorded in DEV-TASK-027's 2026-12-09 refresh).
- SEM: `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` — boundary check only (delegation absent from SEM implementation; docs-only hits). Do not substitute a later SEM head.

### Author findings to verify independently

1. **DELG-01 (P2)** — issuance ledger + revocation lifecycle absent on both sides: zero delegation DDL across all 66 ai-pm migration files; zero jti persistence in ai-pm code (single comment hit `artifact_gateway.rs:7`); `publisher.rs::grant()` mints `delegation_id = Uuid::new_v4()` per call while the `Grant` doc claims a `pm_delegation` FK that does not exist; no issuance audit/outbox family; `Delegated<T>` claims returned "供撤销或对账" with zero production consumers; AS `DelegationRevocationChecker` port production-dead (zero `is_revoked` callers outside the port file and its unit test, absent from `AppState`), with the `port/revocation.rs` module doc ("生产装配使用 FailClosedRevocationChecker：写路径保持关闭") **inverted relative to the actual `state.rs` assembly** — a stale-doc contradiction to verify, not runtime behavior.
2. **DELG-02 (P2)** — production wiring (`routes.rs` FromEnv → `from_env()` → `Self::new`) uses the gateway's own DEV-grade pure-signing assembly; the designed production hook `ArtifactGateway::with_shared_signer` has zero callers anywhere; the "签发即写，写入失败即不签发" fail-closed invariant (contract §5.1) is structurally uninstantiable on the live path.
3. **DELG-03 (P3)** — §3.0 issuance verification-chain gate (F-25) unimplemented; `auth.rs:289` still `verify_token(token, jwks, None)` (user-JWT aud unvalidated, P0-02 unchanged); narrowing to verify: claims are structurally caller-proof (private fields, action derived only from the SDK-finalized `WriteBinding`), so the gap is a documented-process violation, not a demonstrated claims-forgery path.
4. **DELG-04 (P3)** — AS route surface (routes/mod.rs full enumeration) has no output download/archive/delete route while `Action::ALL` mints all 15 actions (3 routeless; `output:download` additionally has no client mint path); ai-pm `fetch_output`/`fetch_spec` download bytes via the LMMS `FileServiceStore` outside artifact-service authorization.
5. **DELG-05 (P3)** — `publish_version` = two independent delegations/calls (commit then set-current) executed inside the open local approval transaction; `set_current_version` called with `expected_current_version_id: None` (AS CAS anchor unexercised); residual service-committed/local-draft window is documented in the port module doc but has no reconciliation path.

### Required independent checks

1. Re-fetch and verify every cited blob at `44bd2be6` / `c83aa1c9` / `73e64369`; reproduce the route enumeration, the migration grep (66 files), the `jti`/`is_revoked` caller searches, and the `with_shared_signer` zero-caller proof.
2. Trace the complete production chain end-to-end: viz REST gates → `create_draft`/`decide_approval` → port → `DelegatingArtifactPublisher` → `DelegatingClient::send_write` → claims/signing → AS verifier (kid-strict, aud/purpose constants, time rules) → V10 write binding (W1–W9). Confirm or refute each hop and the "caller cannot supply actions" structural claim.
3. Search for counter-evidence: any production writer of a delegation ledger, any revocation consumer, any issuance audit/outbox event, any MCP/worker/outbox delegation surface, any SEM delegation implementation at the pinned commit.
4. Verify the TTL enforcement layers (client `issuance_window`, `with_ttl`, AS `validate_time_claims`) and the deny-by-default `ClosedDelegationVerifier` assembly semantics.
5. Adjudicate severities against the bounded exposure (≤300s per token, read-token reuse accepted by Q1, deny-by-default default assembly, viz-channel-only consumption) and the stale-doc contradiction on the AS side.
6. Confirm the schema reconciliation (zero delegation DDL; `0061` adds only `viz.artifact` service refs) and the test-coverage inventory (mechanics unit tests exist; ledger/revocation/provenance tests absent on both sides).
7. State CONFIRMED / NARROWED / WITHDRAWN per author finding, with exact paths, line ranges and blob SHAs, and preserve the NOT VERIFIED boundary for all runtime behavior.

### Boundaries

- Read-only source, migration, test-source and documentation inspection only. No tests, services, databases or runtime reproduction.
- No changes to ai-pm, artifact-service, sem or any implementation repository; no schema/API/protocol changes; no remediation tasks; no DEV-TASK-027 status change.
- Commit the independent result only to `Idevance/dev-ai-om/main`.
- This review closes §50 only. It does not accept DEV-TASK-027 or authorize implementation/remediation.

## 51. 2026-12-15 KB / PC / ProjC Schema-to-Rust deep audit (slice 2) — independent adversarial source review

**Status: COMPLETED.** Independent result: [DEV-REVIEW-015 §51 KB / PC / ProjC Schema-to-Rust Independent Review Result](DEV-REVIEW-015-dev-task-027-kb-pc-projc-schema-rust-independent-review-result-2026-12-15.md). All 33 author-cited blob SHAs re-fetched at `44bd2be6` — 33/33 MATCH, zero drift; every spot-checked line citation exact. Verdicts: SR-03/04/05/06 CONFIRMED at P3; **SR-01 and SR-02 NARROWED (P2 → P3)** — the enforcement absence (SR-01) and the probe/mandate incoherence (SR-02) are both confirmed as code facts, but each author-stated consequence chain is closed at this baseline by gates the author report missed: no production caller for PC relationship drafting or relationship-carrying proposals (`create_relationship_draft`/`pc::create_proposal` zero production refs; `propose_from_analysis` drafts object revisions only), the `type_set_allows` exact-match gate blocks every KB/delivery-endpoint draft (seed notation `kb.`/`delivery.` vs runtime `{wire_domain}.{type}`; `parse_domain` rejects `kb`; five of the eight new 0007 types undraftable — new finding IR-C), and SR-02's "revision-id ext_id is the only producible kind" premise is refuted (ext_id is caller-controlled and unvalidated; document-id ext_ids traverse successfully in the test suite; no KB-ext relationship row is producible at all). New author-report corrections: IR-A (§1.3 ProjC tables = 18, not 19 — double-counted relationship family; per-table facts and 0037 79-FK/12-UNIQUE and PC 17-trigger counts all verified exact), IR-B (§0 writer sweep misclassifies kb_pc_analysis.rs:507/695 as cfg(test); they are production writers reached from kb_pc_handlers.rs:124, and kb.document gains an UPDATE writer via ON CONFLICT DO UPDATE — memory family unaffected). Bounded author-report errata E-1…E-4 recommended before use as design input (no re-run needed). All runtime claims NOT VERIFIED. Closes §51 only; DEV-TASK-027 remains In Progress; no remediation authorized; SR-01/SR-02/IR-C disposition, ext_id semantics, and errata execution require Owner adjudication.

Domain coverage note: this tranche completes Slice 1's three open items at the same fixed pin (ProjC 0025/0026/0037 table-by-table constraint matrix; dedicated KB Memory CHECK/trigger↔Rust extraction; full PC/ProjC write-path + composite-scope reconciliation). It deepens, and does not compete with, Slice 1: every overlapping blob SHA is identical between the two reports.

### Fixed source baseline

- AI-PM: `44bd2be64838032f409708d817d80c7959c0ded3` (pinned; read via `git show`; zero drift at audit time).

### Author findings to verify independently

1. **SR-01 (P2)** — migration 0007 rules `owner_domain` as the relationship confirmation-authority domain and requires application-layer enforcement at creation ("创建关系时校验关系类型所属领域……禁双 ext 绕过 owner_domain"). At `44bd2be6` the enforcement does not exist: `pc/relationship.rs` (blob `0214698c`) has zero `owner_domain` references; `load_relationship_type` (pc/mod.rs `bd497558`:245–256) does not SELECT the column; proposal member resolution and the publish lifecycle advance (pc/publish.rs `f82d3f8f`:688–704) are owner_domain-blind. A kb-owned relationship type (`requirement-implemented-by-design`, `design-constrained-by-adr`, `adr-documented-in`, all seeded `active`) can therefore be drafted via the PC relationship service, pinned into a PC proposal, and flipped `lifecycle_status='active'` by PC publish — PC exercising confirmation authority 0007 assigns to KB. No DB backstop (owner_domain appears only in the registry CHECK `IN ('pc','kb')`). Mitigation to verify: no production writer targets kb-owned types today (0007 V1 production-stays-draft; kb_service has no relationship module). Runtime reachability NOT VERIFIED.
2. **SR-02 (P2)** — `pc.endpoint_in_scope` (0007 `4c7cf945`:104–168) probes `kb.document` for knowledge_base endpoints, while the write path (pc/relationship.rs `0214698c`) requires knowledge_base endpoints to be kb.document_revision ids and probes the revision table. Active relationships with KB revision-ext endpoints — the only kind the write path produces — evaluate false in `endpoint_in_scope` and are silently dropped by traversal.rs `5d79e5ff`:55–67. requirement/delivery branches probe revision-id tables and are consistent. Runtime reproduction NOT VERIFIED.
3. **SR-03 (P3)** — KB document reject channel is live (0023 `246a54be`:50–73 relaxed the guard; analysis_report.rs `dc66277c`:1038–1054 writes draft→rejected, audit-only, no outbox) while kb_service/document.rs `84ede9d1`:20–24 still states the reject capability is deferred.
4. **SR-04 (P3)** — KB memory first-proposal dead-end: REJECTED/REVISION_REQUESTED terminalizes revision 1 (trigger finality, `6f1e9e59`:257–262); `propose_change` requires an existing CURRENT (memory.rs `6117583c`:570–574) and `propose_create` always mints a new memory (388–450), so a rejected first proposal leaves the memory permanently `not_adopted` with no re-proposal entry.
5. **SR-05 (P3)** — human-gate auth_mode vocabulary divergence: KB document confirm demands strictly `interactive` (document.rs `84ede9d1`:68–77); PC/ProjC P5 HTTP gate accepts `interactive|off` (support.rs `a6ca2b9a`:109–116; `off` env-gated dev/test-only per auth.rs); `ensure_formal_authorized` (approver.rs `8b7e9e82`) never checks auth_mode and relies on caller pre-verification.
6. **SR-06 (P3)** — calibration quartet: Phase-1 findings KB-DB-01/02/03 + CONTENT-01/SCOPE-01 re-confirmed unchanged at `44bd2be6`; `MERGED` version_status has zero writers; ProjC rust mirrors PC mechanically with only documented deltas; KB document concurrent-ingest 23505 surfaces as raw Db error while memory maps it to Conflict.

### Required independent checks

1. Re-fetch and verify every cited blob at `44bd2be6`; reproduce the writer sweep (`INSERT/UPDATE/DELETE FROM kb.*` over production code), the owner_domain zero-reference proof, and the `endpoint_in_scope` branch-vs-write-path table comparison.
2. Verify the KB Memory deep-check chain: trigger whitelist vs the single-statement approve UPDATE; CHECK↔Rust validation mapping; same-transaction outbox; the first-proposal dead-end state machine.
3. Verify PC/ProjC DDL matrices (18/19 tables, trigger inventories, 0034 transition allowlist, 0037 FK set) and the mechanical-mirror claim via unified diff of the three pc/projc file pairs.
4. Search for counter-evidence: any owner_domain consumer outside migrations/tests; any KB relationship confirmation service; any production writer of kb-owned relationship instances; any traversal path that bypasses `endpoint_in_scope`.
5. Adjudicate severities (SR-01/SR-02 as P2 candidates) against the mitigations recorded in the author report, and state CONFIRMED / NARROWED / WITHDRAWN per finding with exact paths, line ranges and blob SHAs.

### Boundaries

- Read-only source, migration, test-source and documentation inspection only. No tests, services, databases or runtime reproduction; all runtime behavior stays NOT VERIFIED.
- No changes to ai-pm, artifact-service, sem or any implementation repository; no schema/API/protocol changes; no remediation tasks; no DEV-TASK-027 status change.
- Commit the independent result only to `Idevance/dev-ai-om/main`.
- This review closes §51 only. It does not accept DEV-TASK-027, does not authorize SR-01/SR-02 remediation (Owner decision on remediation boundary required), and does not weaken Slice 1 or the 2026-12-09 authority trace.
