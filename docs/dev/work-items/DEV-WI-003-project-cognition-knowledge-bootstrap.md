# DEV-WI-003 — Project Cognition and Knowledge Bootstrap

- Work Item ID: `DEV-WI-003`
- Goal: `DEV-GOAL-001`
- Status: **Active — discovery/design work authorized; implementation not authorized**
- Created: 2026-12-08
- Related domains: Project / PC / ProjC / KB / Analysis / Retrieval
- Owning implementation repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Development authority: this repository, `docs/dev/`

## Outcome

Define and validate a safe, idempotent Project Bootstrap contract so a newly created AI-PM Project has the correct product cognition baseline, evidence-aware Project Cognition path and project-scoped knowledge capability—without duplicating or conflating PC, ProjC and KB.

## Domain boundaries

- PC (Product Cognition) owns product semantics and product decisions.
- ProjC (Project Cognition) owns project/repository technical facts and their evidence.
- KB owns source-backed documents, revisions, memories and retrieval evidence.
- Project, Goal, Requirement, Design, ADR, Task, Run and Delivery retain their own identity and lifecycle.

## Current known gap

Project bootstrap already creates PC Profile/Vision identity skeletons. It does not currently invoke ProjC or KB initialization. ProjC is populated through repository-analysis workflows; KB has its own Document/Memory lifecycles. Legacy `ai.project_knowledge` remains active and requires explicit reconciliation.

See [Project Cognition Bootstrap Current-State Audit](../../capabilities/audits/PROJECT-COGNITION-BOOTSTRAP-CURRENT-STATE-2026-12-08.md).

## Linked Tasks

- [DEV-TASK-027 — Define Project Cognition and Knowledge Bootstrap Contract](../tasks/DEV-TASK-027-project-cognition-knowledge-bootstrap.md)

## Work Item semantics

This Work Item is a cross-task relationship/activity record. It is not a Task parent container, a new runtime entity, a new database object or an implementation authorization. Follow-on implementation, migration and E2E work must receive their own Task contracts and authorization.
