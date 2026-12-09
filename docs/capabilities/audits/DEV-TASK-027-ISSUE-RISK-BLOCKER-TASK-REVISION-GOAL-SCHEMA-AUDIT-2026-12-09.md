# DEV-TASK-027 — Issue / Risk / Blocker / Task Revision / Project Goal Schema Audit

- Observed: 2026-12-09
- Source repository: `Idevance/ai-pm`
- Exact source baseline: `1e85c77d75cf145838f1068f3c1850fe07261f3d`
- Scope: migrations 0001, 0042–0046, 0050–0052, 0054–0058, plus selected Rust application writers/readers and API integration tests.
- Method: read-only GitHub source inspection. No runtime test execution in this tranche; no source, schema, database, PR or release changes.
- Status: bounded audit tranche; not a full 16-schema reconciliation.

## 1. Migration-chain cross-check

The active migration inventory at this baseline is 0001 squash baseline plus incremental migrations 0002–0062. Targeted fetch of migrations 0043–0062 found no later ALTER/constraint addition that repairs the Task Revision ownership FKs created in 0042. It also found no later trigger/constraint addition for Work Item relation endpoint tenant equality, nor any later foreign-key addition to Issue/Risk/Blocker tables introduced in 0052.

This statement is deliberately limited to the fetched 0043–0062 migration range and named objects. It is not a substitute for the full migration-ledger/SQLx input reconciliation still open elsewhere.

## 2. Task Revision ownership and immutability

Migration 0042 creates `delivery.task_revision` with:
- simple FK `task_id -> delivery.task(id)`;
- simple FK `tenant_id -> core.tenant(id)`;
- no composite FK binding `(tenant_id, project_id, task_id)` to the owning Task's tenant/project;
- `delivery.task.current_task_revision_id -> task_revision(id)` and `task_run.task_revision_id -> task_revision(id)` as simple ID references, not same-task composite references.

The writer `pm_write::task_revision::snapshot_and_insert` loads the Task's project/tenant/revision and inserts the snapshot using those values, then advances the Task pointer in the same transaction. Run creation captures the current revision pointer. The history read model filters by task and tenant and joins Run to Revision by revision ID.

The module comments state that the table has no UPDATE path. The targeted tree/code scan confirms the inspected writer is INSERT-only and pointer UPDATE is against `delivery.task`, not `task_revision`; however, immutability is not independently enforced by a DB trigger in migration 0042. Direct SQL or a future alternate writer could mutate the snapshot. Likewise, the simple FK design does not make a cross-task pointer impossible at the database layer. No exploit was demonstrated; the normal application path carries the correct owner values.

Classification: database referential-integrity hardening opportunity / application-only invariant, not a demonstrated cross-tenant exploit.

## 3. Issue / Risk / Blocker schema and writer guards

Migration 0052 defines three independent Delivery tables:
- `delivery.issue`: PK, severity/status CHECKs and resolved-complete CHECK; project/status lookup index.
- `delivery.risk`: PK, impact/probability/status CHECKs and closed-complete CHECK; project/status lookup index.
- `delivery.blocker`: PK, status/cleared-complete CHECKs, nullable simple FK `blocked_task_id -> delivery.task(id)`; project/status lookup index.

No composite project/tenant FK is declared on these tables in 0052. Blocker's optional Task reference is also a simple Task-ID FK, so the DB does not itself prove that the referenced Task belongs to the same project/tenant as the Blocker.

Application writer trace:
- Issue/Risk creation accepts tenant and project IDs and inserts them; transition reads the row by object ID + tenant under `FOR UPDATE`; list reads filter tenant + project.
- Blocker creation explicitly checks an optional blocked Task by `id + project_id + tenant_id` before inserting. Blocker transition reads by ID + tenant under `FOR UPDATE`; list filters tenant + project.
- These are application-layer scope checks. The bounded inspection did not establish a hostile direct-SQL path or a cross-tenant API exploit.

The three tables are registered in the Work Item target allowlist by migration 0052. Work Item registry remains a separate polymorphic projection/association; it does not replace the Issue/Risk/Blocker aggregates.

## 4. Work Item relation tenant integrity follow-up

Migration 0051 defines simple endpoint FKs from `work_item_relation.source_item_id/target_item_id` to `core.work_item(id)`, plus a tenant FK to `core.tenant(id)`. There is no composite FK requiring both endpoint Work Items to share the relation's tenant.

The previously inspected `core.work_item_relation.add_relation` helper validates relation type, origin and no-self, but does not independently load both endpoint rows and compare their tenant IDs. This tranche did not complete a repository-wide enumeration of every relation writer/caller, so the finding remains scoped to the DDL and named helper; it must not be promoted to a claim that every application path is exploitable.

## 5. Project Goal authority and storage boundary

The Goal is not a dedicated relational aggregate: `project_goal.rs` maps it to `ai.project_document` with `doc_key='project-goal'`, and reads the latest published `ai.document_revision`. Uniqueness is inherited from the project-document `(project_id, doc_key)` unique key. Bootstrap uses the document proposal/write coordinator; tests assert idempotent creation, Agent proposal does not publish, human confirmation advances the published revision, and stale base proposals conflict.

This is evidence of lifecycle/approval behavior, not evidence that the content-authority target is satisfied: the implementation stores revision body in the AI document persistence path. The broader Markdown + Git authority discrepancy remains an architectural finding already tracked by the KB/PC/ProjC authority audit and must be reconciled for Goal as well.

## 6. Findings and confidence

| ID | Finding | Evidence class | Confidence / limitation |
|---|---|---|---|
| IRB-01 | Task Revision has no DB-enforced composite tenant/project/task ownership binding; current/run pointers are simple revision-ID FKs. | Migration + Rust writer/read model | High for schema; normal writer supplies consistent ownership. No exploit demonstrated. |
| IRB-02 | Task Revision immutability is documented and supported by INSERT-only inspected writer, but not protected by a DB immutability trigger in 0042. | Migration + source comments/writer | High for named path; repository-wide direct SQL writer search still required before saying no alternate writer exists. |
| IRB-03 | Issue/Risk/Blocker tables lack composite project/tenant FKs; Blocker→Task is a simple ID FK. | Migration 0052 + application code | High for DDL; app validates optional Task scope on creation. |
| IRB-04 | Work Item relation endpoint tenant equality is not encoded in DDL; named helper does not independently verify endpoint tenants. | Migration 0051 + named helper | High for named artifacts; all relation callers/writers remain to be enumerated. |
| IRB-05 | Project Goal is represented as an AI project document with published revisions, not an independent Goal table; current implementation body authority requires reconciliation with Markdown + Git target. | Rust implementation + integration tests | High for implementation shape; this tranche did not run tests. |

## 7. Follow-up required

1. Enumerate all direct SQL writers for Task Revision and Work Item relation, including test/support code and dynamic query builders.
2. Inspect full Issue/Risk/Blocker API routes, DTOs, authorization checks and adversarial tenant/project tests.
3. Reconcile all 16 schemas and remaining domain tables, including TaskRun/TaskDelivery/TaskRepositoryCommit, Project Goal/ADR/Finding and integration relations.
4. Complete API-wide frontend parity (69 pm-api modules), runtime producer-schema/replay/unknown-version coverage and independent hostile review.
5. Do not implement any proposed constraint, trigger, schema, writer or API correction under this audit authorization.

## 8. Conclusion

This tranche confirms several application-only ownership and immutability guarantees, but it does not demonstrate a live cross-tenant exploit. It also confirms that the Goal lifecycle is human-gated while its current persistence representation remains an AI document/revision object. DEV-TASK-027 remains **In Progress**; this report is one bounded evidence tranche, not a closeout or independent review.
