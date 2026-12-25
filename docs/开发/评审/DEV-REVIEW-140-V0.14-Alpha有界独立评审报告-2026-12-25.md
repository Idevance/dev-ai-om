# DEV-REVIEW-140 — V0.14 Alpha 有界独立评审报告（2026-12-25）

- Review ID: `DEV-REVIEW-140`
- Candidate: [Product-owned WorkPackage V0.14 Alpha](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.14-Alpha.md)
- Candidate blob: `7efd874fae0e0ab6bd9a4e9b24f7db725e8c7679`
- Candidate commit: `b95d19e21c251e716172a2e92a54c197694ee903`
- Governance repository: `Idevance/dev-ai-om`
- Review baseline: V0.14 candidate + Alpha complexity-reduction report + DEV-TASK-140 current task record + V0.13 targeted review report.
- Source implementation baseline referenced by candidate: `Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26` (historical pin; not revalidated as current HEAD in this bounded review).
- Review mode: bounded independent design review; no implementation source inspection beyond already recorded evidence, no source writes.
- Owner clarification applied: **Alpha does not need to retain historical business data.**

## 1. Verdict

**NEEDS REVISION** — Critical 0 / Major 1 / Minor 1 / Observation 1.

V0.14 substantially narrows the Alpha scope and preserves the important domain boundaries. However, its migration/compatibility sections still require preservation and continued readability of historical Project-scoped business records. That is incompatible with the Owner's explicit clarification that historical business data need not be retained. This is a substantive design-baseline mismatch, not merely wording.

The verdict applies only to the exact V0.14 candidate blob above. It does not revoke earlier V0.13 review results, grant Owner Acceptance, or authorize implementation.

## 2. Findings

### M-01 — Historical business-data preservation remains a normative Alpha requirement

**Severity: MAJOR**

Evidence in V0.14:

- §2.4 says historical `task_product` beneficiary rows retain their existing meaning.
- §4 says unverifiable historical Acceptance rows remain legacy/unbound.
- §5.5 requires preserving existing Project-owned WorkPackage/history behavior during transition.
- §5.6 requires legacy Acceptance rows to remain historical and excluded from the current gate.
- §9.4 requires existing Project-owned records to remain readable and semantically unchanged.
- §9.4 and §9.5 additionally require legacy Acceptance exclusion and evidence tests against the retained source history.

The task's governing requirements also still require history preservation:
- DEV-TASK-140 §3 item 8 says preserve existing history and compatibility.
- §4 explicitly requires preserving WorkPackage IDs, revisions, evidence, evaluation snapshots, acceptance records, audit history and document provenance, and prohibits destructive migration.
- §6 AC-06 requires a history-preserving migration/backfill strategy.
- The Alpha complexity-reduction report §3 and §4 still describe preserving historical Project-owned semantics/records and legacy compatibility.

**Why this is a defect:** the candidate is carrying forward a data-retention constraint the Owner has now explicitly removed. It creates unnecessary legacy classification, compatibility reads, migration cohorts and parity work. It also makes the proposed Alpha smaller on paper while retaining the very historical-data burden the Owner says is not needed.

**Required correction:**
1. State explicitly that Alpha has no requirement to preserve existing business rows or historical business-data semantics during the cutover.
2. Remove the requirement for legacy/unbound Acceptance classification solely to preserve old rows; the new formal Acceptance model still requires non-null exact Task Revision, same-tenant/same-Task referential integrity, authenticated human Product Member and current-Revision gate semantics.
3. Remove historical `task_product` row preservation as an Alpha requirement. Keep the relation's *meaning* for new/current data: beneficiary relation remains distinct from ownership and WorkPackage membership.
4. Remove old Project-owned WorkPackage data read-parity and historical record preservation requirements. Existing Project-owned workflow behavior may remain supported for newly created/current records if that is still a product requirement; this is distinct from retaining old rows.
5. Define the cutover choice explicitly: fresh database/bootstrap or a controlled destructive data reset/cutover. Do not silently rewrite already-applied migration history. If an upgrade migration is used, document the exact data-loss boundary, preconditions, operator confirmation, backup/restore expectations (even if backup is only for operational recovery), failure recovery and post-cutover validation.
6. Keep schema/deployment rollback and failure recovery. “No historical business-data retention” does not mean “no safe migration procedure”.

### m-01 — Product–Project link withdrawal semantics after Task binding are underspecified

**Severity: MINOR**

V0.14 §2.2 requires an active Product–Project link when a Product-owned Task is bound to an execution Project. §3 requires Product authority and Project-side authority for the binding operation. It does not state what happens if that link is later withdrawn after the Task has already been bound.

The design should specify whether withdrawal:
- blocks only future bindings while existing bound Tasks continue under ordinary Project authorization; or
- suspends/requires re-binding for existing Product-owned Tasks; or
- is prohibited while bound Tasks remain active.

Do not infer that Product Membership grants Project access. Whichever policy is selected, Task execution and Project-resource access must continue to use the Project's existing authorization boundary. If the choice changes business behavior beyond the Owner-approved N:M relationship, return it to the Owner rather than deciding silently.

### O-01 — Scope reduction is directionally sound; “all actually touched surfaces” remains the right closure rule

**Severity: OBSERVATION**

Stopping the 425-file exhaustive census is reasonable for Alpha. The touched-surface matrix and four authorization boundaries are useful bounded controls. The implementation author must still enumerate every table, REST route, application service, projection, worker and test actually changed or newly made reachable by Product-native Tasks. Deferring untouched caller families must not become permission to omit a caller that the implementation changes or activates.

## 3. Confirmed coherent parts

The following V0.14 rules are internally coherent within this bounded review and should be retained:

1. Task has exactly one business Owner: `owner_project_id` XOR `owner_product_id`; `project_id` remains optional execution context.
2. Product–Project is N:M; an independent Project remains valid.
3. Product-owned unbound Tasks may be created/managed but cannot enter Ready/Run or Project execution surfaces before valid binding.
4. WorkPackage belongs to one Product and may organize Tasks from multiple Projects; membership does not rewrite Task Owner or execution Project.
5. Product Membership does not grant Project, Repository, Run or source-Evidence access.
6. `task_product` remains a beneficiary relation, not Owner or WorkPackage membership; no synthetic beneficiary row is created for Product ownership.
7. O-01 Option A remains Owner-decided: formal Product Acceptance is bound to the exact Task Revision; older Revision approvals do not satisfy the current gate.
8. New Acceptance writes require an authenticated human Product Member and Task-first locking/current-Revision freshness validation.
9. Evidence and Product document/projection work remains bounded to the Alpha flow; broad platform-wide redesign stays deferred.

## 4. Deferred items and review boundary

- C-1 exhaustive whole-repository caller census remains deferred; the actual Alpha touched-surface matrix remains mandatory.
- Full C-2 authorization inventory remains deferred; the four Alpha boundaries and negative tests remain mandatory.
- Full C-3 global lock census remains deferred; affected transaction concurrency tests remain mandatory.
- C-4 historical backfill/parity/legacy-preservation work should be re-scoped after M-01. Migration correctness, safe cutover, recoverability and post-cutover validation remain mandatory.
- C-5 Product Git projection and Evidence Contract Drift remain bounded design inputs: stable Product/WP identity, tenant isolation, concurrency, source provenance and source authorization must be demonstrated where Alpha uses them.
- The ai-pm source pin in V0.14 is historical. This review did not claim it is the current default-branch HEAD. Before implementation design or activation, refresh source HEAD and inspect exact affected blobs.

## 5. Required remediation before re-review

Revise V0.14 and the governing DEV-TASK-140 record to:
1. Replace historical-data-preserving compatibility with an explicit no-historical-business-data-retention cutover policy.
2. Distinguish retention of governance documents/migration audit trail from retention of application business rows.
3. Remove legacy Acceptance and old beneficiary-row preservation requirements where their only purpose is historical retention; keep all invariants for new data.
4. Define the destructive reset/cutover and operational recovery boundary without rewriting applied migration history.
5. Specify Product–Project link withdrawal behavior after Task binding, or return the business choice to Owner if it is not already covered by an approved rule.
6. Reconcile the Alpha complexity report, task acceptance criteria, review request and result index so they no longer state conflicting data-retention requirements.

No ai-pm source, SQL/DDL, migration, API, test, runtime data, PR, merge, release or deployment was changed or initiated by this review. V0.14 remains not Owner-accepted; implementation remains unauthorized.
