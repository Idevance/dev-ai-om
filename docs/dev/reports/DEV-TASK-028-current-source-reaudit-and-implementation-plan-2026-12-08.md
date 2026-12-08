# DEV-TASK-028 — Current Source Re-audit and Implementation Plan

- Task: [DEV-TASK-028](../tasks/DEV-TASK-028-project-cognition-bootstrap-read-model-and-intake-recovery.md)
- Work Item: [DEV-WI-003](../work-items/DEV-WI-003-project-cognition-knowledge-bootstrap.md)
- Date: 2026-12-08
- Repository: `Idevance/ai-pm`
- Source baseline: `master` at `3354921c992171343e7c285043942ee856327588`
- Migration baseline: `migrations/0001_baseline.sql`; current audited ProjC schema additions include `0025`–`0028`. Migration numbering follows the post-squash ledger (new chain starts at 0002).
- Method: GitHub source inspection and cross-reference against existing API contracts, migrations, tests and architecture evidence. No checkout, build, test execution, source edit, database access or runtime mutation was performed in this re-audit.

## 1. Result

The source re-audit confirms that DEV-TASK-028 can be implemented largely by extending existing read and audit mechanisms. No new generic initialization entity is needed. A new persistence table is **not yet justified**: `governance.audit_log.after_data` is an existing durable append-only evidence surface that can record a failed pre-acceptance snapshot submission and its exact commit anchor, subject to a small, explicit write helper and failure-handling rules.

The most important semantic correction is that three existing flows must remain distinct:

1. Verify observes remote repository state.
2. Human version confirmation establishes the selected/confirmed commit.
3. Manual Analyze is an intentional analysis trigger with its own `repo_analyze` idempotency family.

A retry must replay a failed operation; it must not silently turn an observed, unadopted HEAD into an accepted analysis anchor.

No implementation has started. Documentation PR #28 / #29 remain unmerged, so the Task's documentation-base gate remains in force.

## 2. Exact source baseline

The latest commit returned by the AI-PM default-branch commit listing at re-audit time is:

`3354921c992171343e7c285043942ee856327588` — 2026-12-08, “docs(architecture): propose AI-PM SDK and frontend repository boundaries”.

Key source anchors:

| Area | Source |
|---|---|
| Project creation + PC singleton transaction | `crates/pm-application/src/bootstrap.rs`, `crates/pm-application/src/pc/object.rs` |
| Command Center aggregation | `crates/pm-application/src/command_center/mod.rs` |
| Initialization projection | `crates/pm-application/src/command_center/project.rs` |
| Risk projection | `crates/pm-application/src/command_center/risk.rs` |
| Frontend response contract | `ai-frontend/src/api/command-center.ts` |
| Repository verify / confirm / analyze | `crates/pm-application/src/repository/repo.rs` |
| Repository API routes | `apps/pm-api/src/pm_repositories.rs` |
| Repository audit helper | `crates/pm-application/src/repository/support.rs` |
| Intake transaction | `crates/pm-application/src/intake/mod.rs` |
| Intake task retry state machine | `crates/pm-application/src/intake/task.rs` |
| Intake aggregate read model | `crates/pm-application/src/intake/read.rs` |
| Intake REST API | `apps/pm-api/src/intakes.rs` |
| Intake integration tests | `crates/pm-infrastructure/tests/intake_flows.rs`, `apps/pm-api/tests/intake.rs` |
| Command Center API tests | `apps/pm-api/tests/command_center.rs`, `apps/pm-api/tests/command_center_acceptance.rs` |
| Migration ledger | `docs/reference/ai-pm-migration-ledger.md` |

This is a source-code baseline, not a statement about any deployed database's applied migration set. The earlier AUDIT-00 runtime snapshot (commit `7fc02cc7`, migrations through 0059) remains environment-specific and must not be conflated with this post-squash source chain.

## 3. Command Center findings

### 3.1 Compatibility contract

The current Command Center is a six-block aggregate, each block independently carrying `ok | unavailable` and `as_of`. Every SQL query in the read model is expected to carry tenant and project predicates.

The initialization projection currently emits eight keys:

- `project_basics`
- `project_goal`
- `repository_access`
- `code_analysis`
- `project_cognition`
- `baseline`
- `dev_environment`
- `human_actions`

The three required keys remain `project_basics`, `project_goal`, and `human_actions`. The seven display states include `waiting_for_human`; completion remains `not_determinable`. `project_cognition` is Discovery sessions/findings, while `code_analysis` is `integration.repo_import`. Neither is the new PC/ProjC bootstrap projection.

The existing `human_action_summary` and `risk_summary` blocks already carry typed source IDs and `ActionLink` values. `InitItem` itself has no source ID, permission or action link. Do not overload it to carry per-Repository detail.

### 3.2 Recommended API shape

Add one independently degradable, additive Command Center block, tentatively named `cognition_knowledge_summary`, rather than adding more keys to InitItem or changing the meaning of existing keys.

Suggested contents:

- PC identity: Profile/Vision singleton presence, revision presence and published-version maturity as separate facts. “Two identity skeletons exist” must never mean “PC content is published”.
- ProjC: a list keyed by Repository ID, each with observed HEAD, selected/confirmed commit, effective analysis anchor, latest accepted intake/report state, candidate/proposal/publication state and freshness.
- KB: source-backed Document/Revision lifecycle and Memory lifecycle as separate counts/lists. Empty source state remains valid; Document publication does not imply Memory creation.
- Source freshness and per-block `as_of`; unknown or unavailable sources must not be rendered as zero.

Make the new frontend block optional at the type boundary during rollout. Preserve the six existing blocks and their availability behavior. Reuse the existing human-action/risk blocks for actionable links; the new summary remains read-only.

### 3.3 Query and test constraints

- Keep every query scoped by `tenant_id` and `project_id`; Repository detail must additionally bind the exact Repository ID.
- Do not infer “no Repository required” from zero bindings.
- Derive ProjC independently per Repository; a successful Repository cannot make another Repository current.
- Compare published ProjC evidence against the selected/confirmed analysis anchor, not merely remote observed HEAD.
- Pending human Proposal means `waiting_for_human`; draft candidate is not publication.
- Preserve independent block failure degradation. Failure in KB/PC/ProjC must not make the whole Command Center unavailable.
- Read path must not call Verify, Analyze, intake submit, object ensure, proposal, publish or any repair/write operation.

## 4. Verify → Intake failure analysis

### 4.1 Confirmed failure window

In `verify_repository`:

1. It reads the previous observed HEAD.
2. It verifies the remote repository.
3. It commits the repository's observed status/HEAD and `repository.verified` audit entry.
4. Only when the new HEAD differs from the previous observed HEAD does it call `submit_repository_snapshot_intake`.
5. Submission errors are logged as warnings; Verify still returns success.

The function comment currently says re-running Verify at the same HEAD can retrigger intake. The actual `previous_head != head` guard contradicts that comment. A repeated Verify at the same HEAD skips submission entirely.

### 4.2 Why existing retry facilities do not solve it

- `submit_intake` creates `intake_record`, `intake_task` rows and outbox events in one PostgreSQL transaction. If that transaction fails before acceptance, rollback leaves no accepted Intake/Task for `retry_task` to operate on.
- `intake::retry_task` only retries existing `FAILED` / `NEEDS_HUMAN_REVIEW` task rows, reusing the row and incrementing `attempt`.
- Manual `analyze_repository` intentionally uses a distinct `repo_analyze:{repo}:{commit}:{trigger}` key and may create a new analysis trigger. It is not a replay of the failed Verify submission.
- Version confirmation uses the separate `repo_confirm` key family.
- Existing `repo_verify`, `repo_confirm`, and `repo_analyze` key families must remain semantically distinct.

### 4.3 Existing durable mechanism assessment

`governance.audit_log` already has `after_data` and is append-only. The Repository-local `append_audit` helper currently writes only the action/target envelope and does not accept `after_data`; other application audit helpers demonstrate payload-bearing audit writes.

Recommended no-migration approach:

1. When Verify's intake submission fails, attempt a separate append-only audit event, e.g. `repository.snapshot_intake_submission_failed`, target `project_repository`, with bounded/sanitized `after_data`: exact repository ID, exact commit SHA, `repo_verify` idempotency key, failure category and retryability. Do not store credentials, remote secrets or unbounded raw error text.
2. If this audit write succeeds, it becomes the durable locator for the failed exact commit and survives process restart.
3. Add an explicit authorized retry operation that resolves the latest unmatched failure record and re-submits the exact commit with the original `repo_verify:{repository}:{commit}` key. It must not use the current HEAD as a substitute for the recorded failed SHA.
4. On success or an idempotent replay, append a corresponding retry-accepted audit event so the failure is no longer actionable.
5. Before retry, validate tenant/project/repository ownership, non-archived state, selected/confirmed commit adoption, and the open-analysis-report guard. If the failed commit is not the selected/confirmed commit, return a human-adoption-required outcome rather than analyzing it.
6. If an equivalent `repo_confirm` intake for the same Repository + commit has already been accepted, treat the work as satisfied; do not create a second intake under the `repo_verify` key.
7. Manual `repo_analyze` remains a deliberate new trigger and is not used as the retry endpoint.

Failure limitation: if PostgreSQL is unavailable or the audit append itself fails, no same-database mechanism can guarantee durable recording of that failure. Log the audit-write failure distinctly and keep a safe explicit retry path for the currently observed/selected commit after the database recovers. Do not claim durable failure evidence when the audit append did not commit. If the Owner requires guaranteed capture even while PostgreSQL is unavailable, that requirement needs a separate external durable queue/store design and approval.

This approach reuses the existing audit schema and does not justify a new table/migration at this stage. The implementation must verify the actual audit schema constraints and write authorization before coding.

## 5. Recommended implementation slices

### Slice A — Read-model query layer

- Add a dedicated application read module for PC/ProjC/KB summary.
- Add a new independently degradable Command Center block.
- Reuse authoritative source tables and current lifecycle states; no data writes.
- Add tenant/project isolation tests and empty/mixed-state fixtures.
- Keep PC skeleton maturity separate from revision/publication maturity.

### Slice B — Intake failure audit and retry service

- Add a payload-bearing Repository audit helper using existing `governance.audit_log.after_data`.
- Add a typed retry service that resolves the exact failed commit from the audit record and preserves the original Verify idempotency key.
- Reuse the existing `submit_repository_snapshot_intake` helper.
- Add a narrow API route with existing project visibility checks and explicit audit.
- Do not change manual Analyze or human version-confirmation key semantics.

### Slice C — Frontend and E2E

- Add an optional typed block to `ai-frontend/src/api/command-center.ts`.
- Render per-Repository freshness and PC/KB maturity without changing the existing InitItem list.
- Add retry action only for a durable, unmatched failure record and only when the caller has permission.
- Add E2E coverage for empty project, two repositories with mixed states, pending Proposal, stale observed HEAD and retry visibility.

### Slice D — Exact-head verification

- Add service tests for audit failure/success, same-key replay, older failed commit after newer observed HEAD, already accepted `repo_confirm`, open report, non-adopted commit and cross-tenant/project denial.
- Run Rust format/check/test/Clippy and frontend typecheck/unit/E2E on the exact implementation head.
- Record CI and exact SHA. No test result is implied by this plan.

## 6. Existing test anchors and gaps

| Test area | Existing anchor | Required addition |
|---|---|---|
| Intake state machine | `crates/pm-infrastructure/tests/intake_flows.rs` | Pre-acceptance failure audit and exact-commit retry tests |
| Intake REST authorization | `apps/pm-api/tests/intake.rs` | Retry route permission/tenant/project isolation |
| Command Center read model | `apps/pm-api/tests/command_center.rs` | New block, tenant predicates, empty/mixed repository states |
| Command Center expansion | `apps/pm-api/tests/command_center_acceptance.rs` | Ensure optional block does not alter expanded/required semantics |
| Repository routes | `apps/pm-api/src/pm_repositories.rs` and repository tests | Same-commit retry, selected-commit gate and open-report guard |
| Frontend contract | `ai-frontend/src/api/command-center.ts` | Optional additive type and rendering fallback |
| S01 E2E | `ai-frontend/e2e/p1-01-init-persistence.spec.ts` plus Command Center specs | Preserve all eight keys and verify new summary independently |

## 7. Risks / unresolved technical checks before source implementation

1. Verify the exact current `governance.audit_log` DDL, RLS/trigger behavior and existing audit action conventions on the implementation checkout.
2. Verify the exact join path from Repository snapshot/report/evidence to ProjC object and proposal, avoiding assumptions from old audit documents.
3. Verify KB Document/Revision/Memory tenant/project scoping and the intended definition of “source-backed” for this summary.
4. Confirm the UI route/action mapping for new `ActionLink.kind` values and permission enforcement.
5. Confirm whether the retry audit event can be written after every relevant submission error class; classify non-retryable validation failures separately from transient/database failures.
6. Resolve the documentation-base gate: PR #28 and stacked PR #29 are still unmerged. No AI-PM source implementation is authorized until approved design/validation/review content is present on the documentation base.

## 8. Authorization and disposition

- This report is source re-audit and implementation planning only.
- No source files, migrations, database rows, Project records, repositories, PC/ProjC/KB objects or publications were changed.
- No build, tests, CI or deployment were run.
- No new migration is proposed at this point.
- The six Owner decisions recorded in DEV-TASK-028 remain binding.
- Source implementation remains gated by the documentation-base condition and the exact implementation checkout re-audit.
