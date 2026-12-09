# DEV-TASK-040 — KB Independent Service and Repository Boundary Design

- Task ID: `DEV-TASK-040`
- Goal: `DEV-GOAL-001`
- Type: ANALYSIS + DESIGN + DOCUMENTATION
- Status: **In Review**
- Authorization: **Authorized** — documentation/design only; no repository creation, source changes, schema changes, data movement or deployment
- Last Updated: `2026-12-09`
- Owner: AI-PM coordinator / architecture
- Execution Links: [PR #31](https://github.com/Idevance/dev-ai-om/pull/31), branch `docs/kb-independent-service-boundary-v1`, substantive design commit `e1c30633c6effa355ab9b30b45d348456a9cc2aa`
- Result Directory: `result/DEV-TASK-040/`
- Related Requirements / Work Items / Milestones / WorkPackages: KB independent product boundary; DEV-TASK-035; DEV-PLAN-010
- Source baseline: dev-ai-om main `ab74e25dd49b9293fe4303752f405fa9a1654a4f`; ai-pm inspected source baseline `1e85c77d75cf145838f1068f3c1850fe07261f3d`

## 1. Objective

Produce an architecture baseline and staged execution plan for extracting KB from AI-PM into a dedicated Idevance code repository and independently deployable service, while preserving existing KB authority, ownership, governance, history and consumer contracts.

## 2. Scope

- Reconcile current KB cognition, Team-wide access decision, Markdown/Git storage topology, implementation audits and Memory freshness/source contract.
- Distinguish service source repository from Team-owned canonical content repositories.
- Define KB vs AI-PM ownership, API/event boundaries, persistence isolation, retrieval ownership and security boundaries.
- Define strangler migration stages, cutover gates, rollback requirements and explicit non-authorization.
- Register implementation/validation Tasks as Proposed / Not Authorized.

## 3. Non-goals

- No creation of `Idevance/kb` repository.
- No code extraction, source/API/schema changes or database migration.
- No canonical content copy, Git corpus provisioning or credential issuance.
- No PR merge, package release, deployment or production cutover.
- No selection of Git provider, one-repository-per-Team topology, retention, archive, sharding or vector activation.

## 4. Inputs and constraints

- [KB cognition](../../cognition/kb.md)
- [KB Markdown + Git Storage Topology](../../designs/KB-MARKDOWN-GIT-STORAGE-TOPOLOGY-V1.md)
- [Team-wide access decision](../../decisions/IDEVANCE-DEC-ACCESS-TEAM-WIDE-2026-12-08.md)
- [KB historical reconciliation](../../capabilities/audits/IDEVANCE-KB-HISTORICAL-AND-IMPLEMENTATION-RECONCILIATION-2026-12-09.md)
- [Memory source contract audit](../../capabilities/audits/KB-MEMORY-FRESHNESS-SOURCE-CONTRACT-AUDIT-2026-12-09.md)
- Existing DEV-TASK-035 dependencies remain visible; this Task does not supersede or silently activate DEV-TASK-035.

## 5. Deliverables

1. [KB Independent Service and Repository Boundary V1](../../designs/KB-INDEPENDENT-SERVICE-AND-REPOSITORY-BOUNDARY-V1.md)
2. [DEV-PLAN-010](../plans/DEV-PLAN-010-kb-service-and-repository-separation-v1.md)
3. DEV-TASK-041–047 proposed execution portfolio.

## 6. Acceptance criteria

- [ ] Code repository, runtime service and canonical content storage are explicitly distinguished.
- [ ] KB/AI-PM ownership and public integration boundaries are unambiguous.
- [ ] Team-wide human access and explicit Agent Project isolation are preserved.
- [ ] Markdown/Git remains canonical; PostgreSQL is auxiliary; no dual-primary write path is proposed.
- [ ] Existing implementation gaps and migration risks are accurately represented.
- [ ] Staged migration, rollback/cutover gates and operational readiness are specified.
- [ ] Implementation Tasks are registered as Proposed / Not Authorized.
- [ ] Independent review and Owner acceptance are recorded before closing the design Task.

## 7. Dependencies and risks

- Dependencies: Owner direction on 2026-12-09; reconcile outputs of DEV-TASK-035 and DEV-TASK-031/027/030 before implementation.
- Risks: existing KB design dependencies are not all formally closed; current source baseline may advance; Git content topology/provider remain open.

## 8. Authorization boundary

- Authorized actions: documentation reads/writes in `Idevance/dev-ai-om` for this design and plan; register proposed downstream Tasks.
- Prohibited actions: repository creation; source changes in any implementation repo; DB/schema/data operations; credentials; PR merge; release; deployment; production cutover.
- Authorization source: Owner message “好，同意，推进” responding to the recommendation to document the independent KB service/repository split and break it into DEV-TASKs, 2026-12-09.
- Stop conditions: any need to decide unresolved product policy, create a repository, move data, change source code or alter production state.

## 9. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-09 | Coordinator | Read current KB architecture, Team access decision, implementation audits and Task register | Source baselines listed above |
| 2026-12-09 | Coordinator | Drafted architecture, plan and downstream Task portfolio; opened for review | [PR #31](https://github.com/Idevance/dev-ai-om/pull/31), HEAD `e1c30633c6effa355ab9b30b45d348456a9cc2aa` |

## 10. Status log

- 2026-12-09: Created **In Progress / Authorized** for bounded documentation/design work only.
- 2026-12-09: Transitioned **In Progress → In Review** after opening PR #31. Authorization remains documentation/design only; downstream implementation Tasks remain Proposed / Not Authorized.

## 11. Completion / closure

Do not mark Completed until independent review and Owner acceptance are recorded. Completion of documentation does not authorize any downstream implementation Task.
