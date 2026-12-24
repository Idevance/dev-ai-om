# DEV-REVIEW-140 — Product-owned WorkPackage 领域与持久化修订候选独立评审请求

- Review ID: `DEV-REVIEW-140`
- Parent Task: [DEV-TASK-140](../任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Candidate: [Product-owned WorkPackage 领域与持久化修订候选 V0.1](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.1.md)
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
