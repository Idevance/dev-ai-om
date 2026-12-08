# DEV-WI-003 — Project Cognition and Knowledge Bootstrap

- Work Item ID: `DEV-WI-003`
- Goal: `DEV-GOAL-001`
- Status: **Active — discovery/design complete; DEV-TASK-028 implementation authorized within its explicit gates**
- Created: 2026-12-08
- Related domains: Project / PC / ProjC / KB / Analysis / Retrieval
- Owning implementation repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Development authority: this repository, `docs/dev/`

## Outcome

Define and validate a safe, idempotent cognition/knowledge initialization contract for both existing and newly created AI-PM Projects: preserve or backfill PC baselines, derive ProjC from verified repository evidence, and reconcile source-backed KB content—without duplicating or conflating PC, ProjC and KB.

## Domain boundaries

- PC (Product Cognition) owns product semantics and product decisions.
- ProjC (Project Cognition) owns project/repository technical facts and their evidence.
- KB owns source-backed documents, revisions, memories and retrieval evidence.
- Project, Goal, Requirement, Design, ADR, Task, Run and Delivery retain their own identity and lifecycle.

## Current known gap

Project bootstrap already creates PC Profile/Vision identity skeletons. Existing Projects have an idempotent PC skeleton backfill helper. ProjC is populated through verified repository-snapshot analysis, not the Project create call. KB has its own Document/Memory lifecycles. Legacy `ai.project_knowledge` remains active and requires explicit reconciliation. Existing-project inventory and dry-run backfill are in scope; live writes are not yet authorized.

See [Project Cognition Bootstrap Current-State Audit](../../capabilities/audits/PROJECT-COGNITION-BOOTSTRAP-CURRENT-STATE-2026-12-08.md).

## Linked Tasks

- [DEV-TASK-027 — Define Project Cognition and Knowledge Bootstrap Contract](../tasks/DEV-TASK-027-project-cognition-knowledge-bootstrap.md) — AUDIT-00 / DESIGN-01 / VALIDATION-01 / REVIEW-01 complete; Owner decisions pending.
- [DEV-TASK-028 — Implement Project Cognition Bootstrap Read Model and Intake Recovery](../tasks/DEV-TASK-028-project-cognition-bootstrap-read-model-and-intake-recovery.md) — Active by Owner confirmation on 2026-12-08; phased execution, with documentation-base and migration approval gates.

## Work Item semantics

This Work Item is a cross-task relationship/activity record. It is not a Task parent container, a new runtime entity, a new database object or an implementation authorization. Follow-on implementation and E2E work must follow the active DEV-TASK-028 contract. New schema/migration work remains separately gated by explicit Owner approval.
