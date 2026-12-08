# DEV-TASK-028 — Implement Project Cognition Bootstrap Read Model and Intake Recovery

- Task ID: `DEV-TASK-028`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Work Item: [DEV-WI-003](../work-items/DEV-WI-003-project-cognition-knowledge-bootstrap.md)
- Type: **DESIGN + IMPLEMENTATION + VALIDATION**
- Status: **Active — Owner approved 2026-12-08; phased execution**
- Priority: P1
- Created: 2026-12-08
- Owning repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Documentation authority: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om)
- Prerequisite design: [DEV-TASK-027 Design-01](../../designs/PROJECT-COGNITION-KNOWLEDGE-BOOTSTRAP-DESIGN-01.md)
- Prerequisite validation: [DEV-TASK-027 Validation-01](../../designs/PROJECT-COGNITION-KNOWLEDGE-BOOTSTRAP-VALIDATION-01.md)
- Independent review: [DEV-TASK-027 REVIEW-01](../reports/DEV-TASK-027-REVIEW-01-independent-design-review-2026-12-08.md)
- Current-source re-audit and implementation plan: [DEV-TASK-028 source re-audit](../reports/DEV-TASK-028-current-source-reaudit-and-implementation-plan-2026-12-08.md)

## 1. Objective

Under the Owner-activated DEV-TASK-028, make Project Cognition bootstrap state observable through an additive Command Center summary and provide a safe, explicit recovery path for Repository snapshot-intake submission failures that occur before an intake is accepted.

This Task extends existing Project / PC / ProjC / KB capabilities. It does not create a second cognition model, automatically populate cognition, or redefine Project initialization completion.

## 2. Scope

### A. Command Center read-model observability

1. Re-audit the exact AI-PM default branch, migrations, frontend callers and current Command Center contracts at Task activation time. Initial re-audit completed at source baseline `3354921c992171343e7c285043942ee856327588`; see the linked report. Repeat against the actual implementation checkout before source edits.
2. Extend the existing read-only Command Center projection with optional/additive indicators for:
   - PC Profile/Vision identity baseline (skeleton presence versus published content maturity);
   - ProjC technical cognition per Repository, anchored to the effective selected/confirmed commit;
   - KB source-backed Document/Revision and Memory lifecycle, only where a meaningful source/curation state exists.
3. Preserve all eight existing InitItem keys and meanings:
   - `project_basics`
   - `project_goal`
   - `repository_access`
   - `code_analysis`
   - `project_cognition` (Discovery, not PC/ProjC)
   - `baseline`
   - `dev_environment`
   - `human_actions`
4. Preserve the existing three required items, seven-state vocabulary (including `waiting_for_human`), and `completion = not_determinable` behavior.
5. New cognition indicators must be optional and additive; expose detailed PC / per-Repository ProjC / KB state through a separate independently degradable `cognition_knowledge_summary` block while preserving the existing six blocks and InitItem contract. No new generic initialization table or universal `initialized` flag.
6. Use existing `human_action_summary` and `risk_summary` blocks for actionable links and risk detail. Do not claim current InitItem has source IDs or action links unless a backward-compatible API/frontend contract is explicitly added.
7. Keep the read model pure: no writes, queue submissions, Verify, Analyze, proposal creation, publication or repair side effects.
8. Do not infer an Owner decision that a Project has no Repository requirement from an empty Repository binding list. Until a durable scope source exists, preserve `not_started` / `undetermined`.
9. Treat observed remote HEAD and selected/confirmed analysis commit separately. A newly observed, unadopted commit is a human action (`waiting_for_human`), not an accepted analysis anchor.
10. Keep Legacy cognition outside PC/ProjC/KB completion. Do not add Legacy dual-write or migration.

### B. Repository snapshot-intake submission recovery

1. Trace current verify, version-confirmation and manual-analysis paths, including existing `repo_verify`, `repo_confirm` and `repo_analyze` idempotency key families.
2. Identify the exact failure window where verification is committed but intake submission fails before an `intake_record` / task is accepted.
3. Inspect existing durable operation, audit, outbox and intake mechanisms before proposing persistence. Initial re-audit found `governance.audit_log.after_data` as a candidate no-migration failure locator; validate schema/trigger/write behavior before implementation.
4. Provide an explicit same-Repository/same-commit retry operation. Re-running Verify at the same HEAD is not sufficient under the current same-HEAD guard.
5. Preserve the failed commit anchor and distinguish it from a newer observed HEAD or selected/confirmed commit.
6. Retry must reuse the logical identity for the failed pre-acceptance submission; deliberate manual re-analysis remains a separate trigger with existing semantics.
7. Ensure retry is tenant/project/repository scoped, authorized and auditable; it must not bypass the open-report guard, human commit-adoption decision or ProjC publication gate.
8. Initial recommendation: record the exact failed commit and `repo_verify` key in append-only `governance.audit_log.after_data`, then retry through an explicit route using the same key. This is a design candidate, not yet implemented or fully validated. If audit persistence cannot meet the required guarantees, produce a focused schema/operation design and stop for Owner approval before applying a new migration. Do not silently invent a new ledger/table.
9. Correct misleading retry documentation/comments as part of implementation if behavior changes.

## 3. Non-goals

- No automatic binding of a Repository to any Project, including R10AUD.
- No automatic creation of ProjC objects without a verified and accepted commit anchor.
- No automatic KB Document, Revision or Memory placeholders.
- No bulk copying of Requirements, Tasks, ADRs or other authoritative records into KB.
- No change to PC project-scoped ownership or product-wide PC semantics.
- No change to Team-shared KB ownership semantics.
- No Legacy cognition dual-write, migration, deletion or route retirement.
- No broad redesign of S01 Command Center layout or unrelated navigation.
- No changes to existing Project creation transaction unless a demonstrated defect is separately approved.
- No production data backfill, deployment, release or package publication.

## 4. Inputs and constraints

- DEV-TASK-027 Design-01 / Validation-01 / REVIEW-01 are revised drafts; overall design acceptance and documentation-base integration remain gates before source implementation.
- PR #28 and stacked PR #29 must be merged in the correct order before implementation begins, or their final approved content must otherwise be present on the documentation base.
- Re-audit AI-PM `master` and applied migrations at activation time; AUDIT-00 runtime commit `7fc02cc7` / migration 0059 is environment evidence, not the current source baseline.
- Existing Command Center is a six-block read model; preserve block-level availability semantics and tenant predicates.
- Existing InitItem is a derived read model, not a domain entity.
- All source facts and ProjC freshness are scoped per Repository.
- Use the effective selected/confirmed analysis anchor; do not equate observed remote HEAD with user-approved baseline.
- Human approval/publication hard gates remain unchanged.

## 5. Deliverables

1. Current-source and frontend caller re-audit with exact commit/migration baseline — first pass recorded in the linked DEV-TASK-028 re-audit report.
2. Command Center API/read-model mapping for PC, per-Repository ProjC and source-backed KB indicators.
3. Frontend presentation and i18n changes, if needed, without breaking existing InitItem consumers.
4. Durable intake-submission failure/retry design; initial no-migration audit-log approach recorded in the linked report; if validation shows existing persistence is insufficient, a separate migration proposal for Owner approval.
5. Explicit same-commit retry command/service and audit trail, if approved.
6. Unit, integration, API authorization, migration (if any), frontend and E2E tests.
7. Updated capability documentation and exact-head validation report.

## 6. Acceptance criteria

### Read model

- Existing eight InitItem keys, three required keys, seven states and `not_determinable` completion semantics remain compatible.
- PC identity skeleton presence is not represented as populated or published PC cognition.
- ProjC status is independently derived per Repository and references the accepted analysis anchor.
- Pending ProjC Proposal is `waiting_for_human`; it is not reported as completed.
- Unadopted observed HEAD is a human decision, not silently analyzed/published.
- Existing `project_cognition` remains Discovery and `code_analysis` remains repo_import semantics.
- No Repository/KB source is a valid state; no placeholder objects are created.
- Read-model requests are side-effect-free and enforce tenant/project isolation.
- New optional items do not alter required-item completion behavior.

### Intake recovery

- A pre-acceptance submission failure is durably observable after process restart.
- The failed Repository ID and exact commit SHA can be located without relying on logs.
- Explicit retry can re-submit the same failed commit even when Verify sees the same HEAD.
- Repeated retry is idempotent and does not create duplicate accepted intakes.
- A newer observed HEAD cannot replace the failed commit anchor.
- A deliberate manual analysis remains distinguishable from retrying a failed verify-triggered submission.
- Retry cannot bypass authorization, report-open guard, commit adoption or publication governance.
- If new persistence is required, migration design is Owner-approved before migration implementation.

### Verification evidence

- Map Validation-01 scenarios to exact tests.
- Run Rust format/check/test/Clippy as applicable and frontend typecheck/unit/E2E as applicable.
- Record exact branch/head SHA, CI run IDs and test outcomes.
- No claim of success without exact-head evidence.

## 7. Owner decisions and execution gates

The Owner explicitly confirmed the following decisions on 2026-12-08. These are binding constraints for this Task:

| Decision | Recommended handling in this Task |
|---|---|
| Product-wide PC ownership | **Confirmed:** defer; preserve current project-scoped PC |
| R10AUD Repository binding | **Confirmed:** no automatic binding; outside this Task |
| Requirements/Tasks as KB sources | **Confirmed:** no bulk copying; curate only through separate explicit action |
| Legacy cognition write path | **Confirmed:** preserve existing route and reads; no new dual-write; deprecation decision separate |
| Team-shared KB ownership | **Confirmed:** defer as separate architecture work |
| Durable intake failure persistence | **Confirmed:** reuse existing mechanisms if they genuinely cover pre-acceptance failure; otherwise submit migration design for Owner approval before applying it |

All six Owner decisions are resolved for this Task. D-06 remains a hard implementation gate: a new persistence schema/migration requires a separate Owner approval before implementation.

### Phased execution gate

- Task activation is effective immediately for exact-source re-audit, implementation planning, and work that does not depend on changing the documentation base.
- PR #28 and stacked PR #29 remain subject to their own merge order and authorization. Before source implementation begins, the approved design/validation/review content must be present on the documentation base (by merging the PRs in order or an equivalent Owner-approved integration).
- The current AUDIT-00 runtime snapshot is not a substitute for re-auditing the live AI-PM default branch and applied migrations.

## 8. Authorization

**This Task is Active as of 2026-12-08 by explicit Owner confirmation.** The approved scope authorizes work within the Task contract, subject to the phased execution gate in §7.

Activation does not authorize:
- production data backfill or bulk data mutation;
- Repository verification/analysis against user projects or production data;
- PC/ProjC/KB object creation or publication outside isolated tests;
- a new database migration or persistence schema without separate Owner approval;
- merging PR #28 / #29, deployment, release or package publication.

Read-model and recovery implementation must remain tenant/project scoped, auditable, idempotent and backward-compatible. Any scope expansion requires a new explicit Owner decision.
