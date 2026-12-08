# DEV-TASK-027 — Define Project Cognition and Knowledge Bootstrap Contract

- Task ID: `DEV-TASK-027`
- Goal: `DEV-GOAL-001`
- Work Item: [DEV-WI-003](../work-items/DEV-WI-003-project-cognition-knowledge-bootstrap.md)
- Type: **DISCOVERY + ANALYSIS + DESIGN**
- Status: **Active**
- Priority: P1
- Created: 2026-12-08
- Owner authorization: User instruction to proceed, 2026-12-08
- Implementation repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Documentation authority: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om)
- Source baseline inspected: [ai-pm commit `3354921c992171343e7c285043942ee856327588`](https://github.com/Idevance/ai-pm/commit/3354921c992171343e7c285043942ee856327588)

## 1. Objective

Complete the current-state trace and produce a reviewable target contract for both existing-Project reconciliation and new Project creation/bootstrap across:
- PC — Product Cognition.
- ProjC — Project Cognition.
- KB — Knowledge Base.
- Existing Project initialization/read-model and legacy `ai.project_knowledge` consumers.

The goal is to extend existing domain capabilities correctly, not create duplicate cognition systems.

## 2. Scope

1. Trace production Project creation routes and the exact transaction/initialization call graph.
2. Verify existing PC Profile/Vision identity skeleton behavior and its project-scoped ownership limitation.
3. Trace ProjC initialization/candidate creation from repository binding, import and analysis, including source commit/evidence provenance.
4. Trace KB project association, Document ingestion/publication/indexing and Memory proposal/review separately.
5. Identify whether a KB-space root or initialization object already exists; do not invent one.
6. Inventory active legacy `ai.project_knowledge` readers/writers, UI routes and context-injection paths; define a safe reconciliation boundary.
7. Define idempotency, retry, transaction/failure semantics, tenant/project isolation, human approval and initialization progress/read-model behavior.
8. Produce a target bootstrap sequence, API/application boundaries, lifecycle and E2E acceptance matrix.
9. Design a read-only inventory and dry-run reconciliation plan for existing Projects, including safe use of the existing idempotent PC singleton backfill helper.
10. Update dev-ai-om capability evidence and indexes only after the relevant evidence is verified.

## 3. Non-goals

- No source-code or migration changes in ai-pm.
- No database table/schema additions.
- No ProjC/PC/KB data backfill, dual-write or deletion.
- No automatic publication or human-approval bypass.
- No product-wide PC ownership decision.
- No Team-wide KB Document/Memory ownership change.
- No release, deployment, PR merge or production operation.

## 4. Cognition context required

Follow [Cognition Loading Policy](../../cognition/loading-policy.md) and [Feature Development Workflow](../../governance/feature-development-workflow.md).

Loaded for this task:
- [KB](../../cognition/kb.md)
- [PC](../../cognition/product-cognition.md)
- [ProjC](../../cognition/project-cognition.md)
- [Cognition system index](../../cognition/README.md)
- [Capability baseline](../../capabilities/ai-pm-capability-baseline.md)
- [Cognition / Retrieval audit](../../capabilities/audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md)
- [Project Bootstrap current-state audit](../../capabilities/audits/PROJECT-COGNITION-BOOTSTRAP-CURRENT-STATE-2026-12-08.md)

Observed implementation baseline: ai-pm commit `3354921c992171343e7c285043942ee856327588`. The exact production create route, bootstrap transaction, ProjC repository-analysis consumer and legacy project-knowledge read/write path are now traced in the audit report. Product/architecture design records not migrated to dev-ai-om remain authoritative in ai-pm.

## 5. Deliverables

- Current-state trace matrix: Project create → PC → ProjC → KB → legacy cognition.
- Target Project Bootstrap contract and lifecycle diagram.
- Decision record for empty/no-repository projects, repository-connected projects, KB document seeding and product association.
- Idempotency/retry/failure and tenant/project isolation contract.
- API/application call graph and ownership boundary.
- E2E acceptance matrix with positive and negative cases.
- Follow-on implementation Task proposal, with dependencies and authorization boundary.

## 6. Acceptance criteria

- Every asserted current behavior cites exact source, migration or test evidence and commit.
- PC, ProjC and KB remain separate authority domains; no duplicate schema/object proposal is introduced without a demonstrated gap and approved design.
- Existing Projects can be inventoried without writes; PC skeleton gaps can be identified and safely backfilled only under explicit project-scoped authorization.
- Project creation without repositories has a defined valid state and does not fabricate repository/tech-stack facts.
- Repository connection produces evidence-pinned ProjC candidates only through the governed path.
- KB initialization does not manufacture empty Documents/Memories or bypass confirmation/publication.
- Legacy `ai.project_knowledge` callers are enumerated and the transition plan prevents dual authority or duplicate context injection.
- Idempotency, retries, rollback/partial-state behavior, project isolation and human gates are specified and testable.
- Existing S01 initialization/read-model conventions are reused where appropriate; no new status entity is proposed without justification.
- Independent review finds no unresolved P0/P1 design contradiction before a follow-on implementation Task is proposed.

## 7. Risks and dependencies

- Product-wide PC scope is unresolved; project-scoped singleton behavior must not be misrepresented as shared product cognition.
- KB Document/Memory ownership remains project-bound in current implementation despite a Team-shared target.
- Legacy `ai.project_knowledge` is still live; careless migration or dual-write could break project context and UI.
- ProjC evidence and relationship authoring gaps may affect bootstrap completeness.
- Retrieval KB channel is not fully connected in the audited V1 path; initialization must not imply unified retrieval completeness.

## 8. Authorization and allowed actions

Authorized:
- Read source, migrations, tests, current documentation and GitHub metadata.
- Perform read-only tracing and analysis.
- Create/update documentation in `Idevance/dev-ai-om` for this Task.
- Propose target contracts and a follow-on implementation Task.

Not authorized:
- Modify ai-pm source, migrations, tests or runtime configuration.
- Write to or migrate live databases.
- Create, modify, backfill, dual-write or delete PC/ProjC/KB/legacy cognition records.
- Change product-wide PC or Team-wide KB ownership semantics.
- Merge PRs, release packages, deploy services or perform production operations.
- Treat this discovery/design Task as implementation approval.

## 9. Execution plan

0. **AUDIT-00 — Existing Project inventory:** define read-only inventory fields, classify PC/ProjC/KB/legacy cognition states and produce a dry-run backfill matrix; no live writes.
1. **AUDIT-01 — Project creation call graph:** production REST entry `POST /v1/pm/projects` and both owned bootstrap variants traced; transaction side effects and post-commit description write recorded. Further UI caller verification remains.
2. **AUDIT-02 — ProjC path:** repository create/bind → verify (HEAD advanced) or manual analyze → snapshot intake → KB Document/Revision draft → PC/ProjC source/evidence → ProjC object drafts → `propose_from_analysis` → report-close publication traced. Cold-start Project Import is a separate pipeline and does not imply ProjC population.
3. **AUDIT-03 — KB path:** source/document/revision → confirmation/publication → indexing/retrieval; Memory proposal/review and missing extraction path.
4. **AUDIT-04 — Legacy path:** primary writer (`repo_cognition.rs`), REST decision gate, knowledge read endpoint, CognitionPage and AI context-injection dependency identified. Full reader/writer enumeration and retirement/transition constraints remain.
5. **DESIGN-01 — Target contract:** sequence, ownership, idempotency, failure/retry, authorization and read model.
6. **VALIDATION-01 — Acceptance matrix:** empty project, connected repositories, multiple repositories, retry, cross-project denial, human gates and legacy coexistence.
7. **REVIEW-01 — Independent review:** review exact documentation commit and evidence references; resolve findings before implementation planning.

## 10. Status

Active for discovery, analysis and design. Implementation is explicitly out of scope and requires a separate Task plus explicit Owner activation.


## 11. Progress update — 2026-12-08

Completed evidence:
- Production project-create route `POST /v1/pm/projects` and owned bootstrap call graph.
- Same-transaction PC Profile/Vision identity initialization.
- ProjC repository-analysis derivation, source/evidence registration, proposal creation and formal publication boundary.
- Legacy `ai.cognition_run` / `ai.cognition_item` / `ai.project_knowledge` path, including the current human decision-context gate and its continued REST/UI/context-injection consumers.
- KB Document publication/indexing and separate Memory proposal/review lifecycle, with no automatic document-to-memory extraction established by the audited path.

Still open:
- Verify frontend project-creation and repository-verification callers plus post-create initialization UI/read-model integration.
- Complete retry/failure and multi-repository behavior trace, including verify's retained-success behavior when snapshot intake submission fails.
- Design a read-only inventory and dry-run reconciliation for current Projects; the existing `pc::ensure_product_singletons` helper is idempotent but has no public bulk-backfill API evidenced in this audit.
- Enumerate all legacy cognition reads/writes and establish a non-breaking migration/retirement plan.
- Resolve product-wide PC ownership and Team-wide KB Document/Memory ownership as explicit separate architecture decisions.
- Produce target bootstrap sequence and failure/idempotency/E2E contract, then obtain independent review.

The current PR contains documentation and task registration only. No ai-pm source, schema or runtime changes were made.


### Audit evidence refinement — repository-triggered initialization

The production path is now traced through:
- `POST /v1/pm/projects` → owned bootstrap variants → same-transaction PC Profile/Vision skeletons.
- `POST /v1/pm/projects/{project_id}/repositories` → repository binding only.
- `POST /v1/pm/repositories/{repository_id}/verify` → when verified HEAD advances, submits repository snapshot intake; intake submission failure is logged without rolling back the verification result.
- Manual `POST /v1/pm/repositories/{repository_id}/analyze` → verified repository + commit anchor + idempotency/open-report checks → snapshot intake.
- Snapshot intake → KB Document/Revision draft → ProjC source/evidence/object drafts → pending ProjC proposal → report-close formal publication.
- Cold-start `/imports` is a distinct workflow and must not be conflated with the ProjC snapshot path.

See §10 of the linked audit for source references and precise qualifications.


### Existing-project scope refinement

The Owner's original question concerns the current Project portfolio, not only future Project creation. DEV-TASK-027 therefore includes:
- A read-only inventory of existing Projects and their PC Profile/Vision, ProjC repository/evidence/version, KB Document/Memory and legacy cognition state.
- A dry-run classification of missing, current, stale, conflicting and unknown data.
- A proposed idempotent PC skeleton backfill using the existing `pc::ensure_product_singletons` helper where appropriate.
- Per-repository ProjC refresh only from verified commit-pinned snapshots.
- KB reconciliation only for real source-backed documents; no empty Memory/Document creation.

No live inventory query, backfill write, ProjC re-analysis or KB publication is included in the current authorization.


### Runtime inventory boundary

The `Idevance/dev-ai-om` repository is the development-management/documentation home; its existence does not establish a corresponding AI-PM runtime `core.project`. The inventory must discover runtime Project IDs from the target AI-PM instance and must not infer them from GitHub repository registrations.


## 12. AUDIT-00 completion — runtime inventory (2026-12-08)

**Completed; read-only guarantee verified.** The report is [DEV-TASK-027 Existing Project Inventory](../reports/DEV-TASK-027-existing-project-inventory-2026-12-08.md).

- Target: local Docker stack `ai-pm-uiux-r1-0`, PostgreSQL 16.16, database `aipm`, non-production development/acceptance environment.
- Runtime connection was matched against the running `pm-api` container's `DATABASE_URL`; alternative candidate databases/test containers were excluded.
- Read-only guarantee: session `default_transaction_read_only=on` plus explicit read-only transactions; a CREATE TABLE write probe was rejected. No DML/DDL, Verify, Analyze, publication or other data-changing operation was performed.
- Inventory: one real runtime Project, `R10AUD` (`e66bea60-ca25-4a15-b16d-1b6e1b4b2d2c`).
- PC: two Profile/Vision identity skeletons, zero revisions/versions/proposals/evidence.
- Repository/ProjC: zero Repository bindings and zero ProjC rows; valid `no_repository` state.
- KB: zero Documents/Revisions/Memories/Sources/Indexes; valid `no_source` state.
- Legacy: zero rows in cognition_run/item/project_knowledge, while source routes and consumers remain active.
- Data quality: no observed orphan, duplicate singleton, cross-tenant mismatch or dangling evidence.
- Classification: R10AUD = `partially_initialized` as an inventory label, not a failure or repair target. **Zero Projects require data repair in this inspected environment.**
- Limits: only one local development/acceptance environment and one Project; runtime commit `7fc02cc7` is 161 commits behind the source-audit baseline; do not generalize to other environments.

No reconciliation/backfill Task is warranted from this evidence. R10AUD must not be automatically bound to a Repository or seeded with KB content.

## 13. DESIGN-01 / VALIDATION-01 completion — draft artifacts (2026-12-08)

Drafts created:

- [Project Cognition and Knowledge Bootstrap Contract — Design-01](../../designs/PROJECT-COGNITION-KNOWLEDGE-BOOTSTRAP-DESIGN-01.md)
- [Project Cognition and Knowledge Bootstrap — Validation-01 Matrix](../../designs/PROJECT-COGNITION-KNOWLEDGE-BOOTSTRAP-VALIDATION-01.md)

Design direction:
- Preserve the existing same-transaction Project + PC Profile/Vision skeleton bootstrap.
- Treat PC skeleton as identity baseline, not populated/published product cognition.
- Derive ProjC independently per Repository from verified, commit-pinned snapshots; no Repository is a valid state.
- Keep KB source-driven; no empty Document/Memory and no automatic duplication of Requirements/Tasks.
- Reuse S01 InitItem/read-model conventions; do not add a duplicate universal initialization entity or a misleading Project-wide initialized flag.
- Make verify-success/intake-failure durably observable and idempotently retryable; first reuse existing operation/outbox mechanisms, and design new persistence only if a proven gap remains.
- No bootstrap dual-write to Legacy; preserve existing reads pending an explicit Owner decision on the active legacy write route.
- Keep product-wide PC and Team-shared KB ownership decisions outside this bootstrap change.

Validation-01 defines positive/negative scenarios for Project creation, no-repository projects, multi-repository analysis, intake retry, ProjC human gates, KB lifecycle, Legacy coexistence, S01 read model and existing-project reconciliation. These are acceptance requirements, **not test results**.

## 14. Remaining work and decision gates

- **REVIEW-01 completed with corrections incorporated.** See [Independent Design Review](../reports/DEV-TASK-027-REVIEW-01-independent-design-review-2026-12-08.md). No unresolved P0/P1 design contradiction remains in the revised draft.
- Review corrections preserve S01's eight existing InitItem keys, three required keys, seven-state vocabulary and `not_determinable` completion semantics; separate existing Discovery cognition from PC/ProjC; distinguish `repo_import` code analysis from repository snapshot cognition; and clarify observed HEAD vs selected/confirmed commit.
- Review also confirmed that current verify-to-intake submission failure is log-only and cannot be reliably retried by repeating verify at the same HEAD; a durable same-commit retry contract remains an implementation prerequisite.
- Exact frontend caller/UI mapping and durable retry storage/operation design remain follow-on implementation discovery items; no source/schema/runtime changes are authorized.
- Re-audit current ai-pm default branch and migrations before any implementation proposal; the runtime inventory's migration 0059 / commit `7fc02cc7` is environment evidence, not the current implementation baseline.
- Owner decisions D-01–D-06 are recorded in Design-01. No decision is implied by the draft.
- No implementation Task is created or activated.


## 15. Follow-on implementation Task proposal — DEV-TASK-028 (2026-12-08)

Created [DEV-TASK-028 — Implement Project Cognition Bootstrap Read Model and Intake Recovery](DEV-TASK-028-project-cognition-bootstrap-read-model-and-intake-recovery.md).

- Status: **Proposed / inactive**; not implementation authorization.
- Scope: additive S01 Command Center observability for PC identity / per-Repository ProjC / source-backed KB, plus explicit durable recovery for verify-to-intake submission failures before intake acceptance.
- Compatibility: preserve existing eight InitItem keys, three required items, seven states, required-item semantics and `not_determinable` completion.
- Safety: no automatic Repository binding, no blank KB/ProjC objects, no Legacy dual-write, no publication bypass.
- Hard gate: if existing durable mechanisms cannot represent pre-acceptance intake failure, submit a focused persistence/migration design for Owner approval before applying a migration.
- Activation dependencies: Owner accepts or explicitly defers D-01–D-06; PR #28 and stacked PR #29 are merged in order; current ai-pm source/migration baseline is re-audited.

DEV-TASK-028 remains inactive. No implementation, source edits, migrations, database writes, Repository analysis or deployment were performed.
