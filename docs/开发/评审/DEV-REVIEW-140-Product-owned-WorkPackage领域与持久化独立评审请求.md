# DEV-REVIEW-140 — Product-owned WorkPackage 领域与持久化修订候选独立评审请求

- Review ID: `DEV-REVIEW-140`
- Parent Task: [DEV-TASK-140](../任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Candidate: [Product-owned WorkPackage 领域与持久化修订候选 V0.2](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.1.md)
- Status: **Requested — reviewer not assigned**
- Review type: Independent domain / persistence / authorization / migration compatibility review
- Scope: Design candidate and exact source evidence only. No implementation review is implied.

## 1. Review objective

Independently assess whether the candidate correctly translates the Owner-confirmed Product ownership and cross-Project Task principles into a coherent, compatible domain and persistence design, without silently rewriting approved historical baselines or authorizing implementation.

## 2. Required review questions

1. Does Product own WorkPackage while Task retains Project execution context?
2. Are Product–Project association cardinality, removal and multi-Product edge cases correctly handled?
3. Are WorkPackage–Task, Requirement, Milestone and evidence relations scoped and integrity-protected?
4. Is `task_product` kept distinct from WorkPackage ownership and Product–Project association?
5. Are all project-scoped tables, FKs, indexes, code uniqueness rules, REST routes and authorization checks inventoried against exact ai-pm HEAD?
6. Does the migration plan preserve IDs, revisions, evidence, evaluation/acceptance history, audit and document provenance?
7. Does the no-guess backfill rule prevent arbitrary Product assignment for ambiguous legacy WorkPackages?
8. Are authorization and cross-tenant/cross-project evidence leakage risks addressed?
9. Are the password-change multi-Project scenario and its completion evidence modeled correctly?
10. Are unresolved Owner decisions explicit, and are no API/DDL/source changes accidentally authorized?

## 3. Required output

- Verdict: PASS / PASS WITH CONDITIONS / CHANGES REQUIRED.
- Findings classified BLOCKER / MAJOR / MINOR / NOTE with exact evidence.
- Exact source commit and paths independently inspected.
- Explicitly identify any unverified assumptions.
- Targeted re-review after remediation when required.

## 4. Non-goals

No source writes, DDL, migration, database backfill, API/wire changes, Figma edits, implementation activation, merge, release or deployment.


## 5. V0.2-specific mandatory review findings

1. **21-table inventory discrepancy:** migrations 0068/0070/0071 create 18 tables, while migration 0072 adds three persistent traceability tables (`wp_criterion_upstream_ref`, `wp_criterion_decomposition_ref`, `task_criterion_delivery_ref`). Verify the complete table inventory and ensure the revised blueprint does not omit these three tables.
2. **Primary Task policy:** assess the V0.2 recommendation to preserve one globally unique Primary WorkPackage per delivery Task; allow additional `task_product` beneficiary links without additional Primary assignments; do not add a shared-execution relation in 1.0 Alpha. Identify any contradiction with DEV-DECISION-003 / DEV-PLAN-005.
3. **Cross-scope FK design:** validate Product-owned WorkPackage references to Project-owned Requirement/Milestone/Task/source records, including both owner scope and source Project provenance, effective Product–Project association, temporal history and composite FK feasibility.
4. **Task Product read set:** assess the distinction among Product Primary delivery Tasks, other beneficiary Tasks, and explicitly classified historical/admin Tasks. Ensure Task acceptance is not conflated with WorkPackage outcome.
5. **Product–Project temporal gap:** current link rows preserve withdrawal but do not prove all historical effective intervals. Verify migration cohorts and reject inference from current links.
6. **Product document projection:** review the proposed Product-scoped identity/locking and compatibility with the existing `ai.project_document` Project-scoped ledger and migration 0069.
7. **Evidence source authorization:** ensure Product membership under IV-ACCESS-001 is not treated as blanket permission to read unrelated Project data or KB/PC/ProjC sources.
8. **Migration-0070 design drift:** compare existing evidence columns (`evidence_id`, `evidence_revision_id`, URI) with DEV-PLAN-004 V0.4 opaque source-key contract and identify required compatibility treatment.

Review the candidate as a design proposal, not as approved DDL. Any issue that requires a new Owner business decision must be returned as an explicit decision request rather than silently resolved by the reviewer.
