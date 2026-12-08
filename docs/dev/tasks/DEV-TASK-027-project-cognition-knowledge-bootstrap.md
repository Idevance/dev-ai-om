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

Complete the current-state trace and produce a reviewable target contract for Project creation/bootstrap across:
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
9. Update dev-ai-om capability evidence and indexes only after the relevant evidence is verified.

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

Observed implementation baseline: ai-pm commit `3354921c992171343e7c285043942ee856327588`. The exact code paths inspected are linked in the audit report. Product/architecture design records not migrated to dev-ai-om remain authoritative in ai-pm.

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

1. **AUDIT-01 — Project creation call graph:** enumerate REST/UI entry points, bootstrap variants, transaction boundary and initialization side effects.
2. **AUDIT-02 — ProjC path:** repository binding/import/discovery → source/evidence → draft/proposal → human approval/publication.
3. **AUDIT-03 — KB path:** source/document/revision → confirmation/publication → indexing/retrieval; Memory proposal/review and missing extraction path.
4. **AUDIT-04 — Legacy path:** enumerate `ai.project_knowledge` readers/writers and context/UI dependencies.
5. **DESIGN-01 — Target contract:** sequence, ownership, idempotency, failure/retry, authorization and read model.
6. **VALIDATION-01 — Acceptance matrix:** empty project, connected repositories, multiple repositories, retry, cross-project denial, human gates and legacy coexistence.
7. **REVIEW-01 — Independent review:** review exact documentation commit and evidence references; resolve findings before implementation planning.

## 10. Status

Active for discovery, analysis and design. Implementation is explicitly out of scope and requires a separate Task plus explicit Owner activation.
