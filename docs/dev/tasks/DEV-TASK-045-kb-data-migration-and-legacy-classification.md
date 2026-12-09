# DEV-TASK-045 — KB Data Migration and Legacy Knowledge Classification

- Task ID: `DEV-TASK-045`
- Goal: `DEV-GOAL-001`
- Type: DISCOVERY + ANALYSIS + IMPLEMENTATION + VALIDATION
- Status: **Proposed**
- Authorization: **Not Authorized**
- Last Updated: `2026-12-09`
- Owner: KB data migration
- Execution Links: None
- Result Directory: `result/DEV-TASK-045/`
- Related: DEV-TASK-041, DEV-TASK-044, DEV-TASK-035, DEV-TASK-031
- Source baseline: to be refreshed at activation

## 1. Objective

Safely migrate current PostgreSQL-backed KB content to the canonical Git-backed model and classify overlapping legacy AI-PM Git-backed records without changing their owning-domain authority.

## 2. Scope

- Inventory all relevant `kb.*` and legacy `ai.*` records at activation.
- Classify each record as KB-owned Document/Memory, Requirement, ADR/Decision, PC, ProjC, Task/Delivery or another owning domain.
- Produce Team ownership candidates from validated ownership sources and explicit exception lists; never infer from Product–Project associations.
- Design and execute an Owner-approved dry-run migration only after DEV-TASK-044 acceptance.
- Preserve stable IDs, revision history, timestamps, source refs, provenance, publication decisions and content hashes.
- Reconcile source/destination counts and hashes; document rollback/cutover.

## 3. Non-goals

- No automatic conversion of every `ai.project_document` into KB.
- No destructive deletion of source rows or Git history.
- No cutover without explicit Owner approval.
- No change to PC/ProjC/Requirement/ADR ownership.

## 4. Inputs and constraints

- DEV-TASK-044 accepted; fresh DB/source inventory required.
- Team ownership target and Team-wide human policy apply, but historical records may have ambiguous ownership requiring human disposition.
- Preserve all historical revisions and exact citations.
- No PG/Git dual-primary writes.

## 5. Deliverables

1. Record classification matrix and exception report.
2. Team ownership mapping and unresolved-case report.
3. Dry-run migration report with row/revision counts and hash reconciliation.
4. Rollback and cutover procedure.

## 6. Acceptance criteria

- [ ] Every migrated record has an explicit owning-domain classification.
- [ ] No unresolved ownership is silently guessed.
- [ ] All migrated bodies match source hashes.
- [ ] Revision, provenance and publication history are preserved.
- [ ] No source data is deleted during dry-run.
- [ ] Cutover requires separate Owner approval.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-041 and 044; accepted Team ownership/reference contracts.
- Risk: legacy AI-PM documents include domain-owned requirements/ADRs and must not be indiscriminately imported.

## 8. Authorization boundary

- Authorized actions: None until activated.
- Prohibited: destructive changes, production backfill, source deletion, cutover without explicit approval.

## 9. Execution and evidence

None — not dispatched.

## 10. Status log

- 2026-12-09: Created **Proposed / Not Authorized**.

## 11. Completion / closure

Requires migration review, Owner-approved mapping and hash/count evidence.
