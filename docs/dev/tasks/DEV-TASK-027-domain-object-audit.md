# DEV-TASK-027 — AI-PM Domain Object Inventory and Cross-Repository Sharing Audit

- Task ID: `DEV-TASK-027`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: `DISCOVERY + ANALYSIS + DOCUMENTATION`
- Status: **In progress**
- Owner: AI-PM architecture / domain governance
- Created: 2026-12-08
- Source baselines:
  - `Idevance/ai-pm` `master` @ `3354921c992171343e7c285043942ee856327588`
  - `Idevance/sem` `main` @ `4c4bce7038d1d67b49fdea13e74bf94ce85810a9`
  - `Idevance/artifact-service` `main` @ `7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`

## Objective

Inventory the Domain Objects already implemented in AI-PM and assess whether any types or mechanisms should be shared across AI-PM, SEM and Artifact. Prevent duplicate domain models and premature creation of a generic Domain SDK.

## Scope

1. Inventory AI-PM domain-bearing layers: `pm-domain`, `pm-application`, `kb-pc-contracts`, `pm-ai`, `pm-infrastructure`, API/MCP adapters and database migrations.
2. Classify objects as Entity/Aggregate, Value Object, State Machine, Cross-Service Contract, Application DTO/Read Model, Persistence Adapter or Derived Projection.
3. Trace domain ownership, lifecycle, revision/version, human approval authority, tenant/project scope and content authority.
4. Compare relevant models in SEM and Artifact.
5. Recommend what remains private, what may be shared as a technical mechanism, and what could become a versioned public contract.
6. Record evidence gaps and follow-up audit work.

## Non-goals

- No business-code, schema or migration changes in AI-PM, SEM or Artifact.
- No SDK renaming, relocation, publication or dependency changes.
- No new generic `idevance-domain-sdk` crate.
- No merging of PC and ProjC domains or their object taxonomies, lifecycle, dictionaries, approval authority or content authority.
- No claim that inspected tests passed; this is a source/document audit unless a named CI/runtime result is separately recorded.

## Cognition context loaded

- `docs/cognition/README.md`
- `docs/cognition/loading-policy.md`
- `docs/cognition/kb.md`
- `docs/cognition/project-cognition.md`
- `docs/cognition/product-cognition.md`
- `docs/cognition/authoring-standard.md`
- `docs/governance/feature-development-workflow.md`

The cognition documents were consulted as existing architecture context. Their cited AI-PM source baseline is `c966f7ca...`, older than the current audit baseline; this audit records that staleness rather than silently treating the older SHA as current.

## Deliverables

- [AI-PM / SEM / Artifact Domain Object Inventory](../../capabilities/audits/IDEVANCE-DOMAIN-OBJECT-INVENTORY-2026-12-08.md)
- [Cross-Repository Domain Sharing Analysis](../../capabilities/audits/IDEVANCE-DOMAIN-OBJECT-SHARING-ANALYSIS-2026-12-08.md)

## Acceptance criteria

- [x] Current default-branch SHAs recorded for all three repositories.
- [x] AI-PM domain-bearing crates and major application domains inventoried at module level.
- [x] Existing KB / PC / ProjC authority boundaries and key lifecycle rules inspected.
- [x] SEM and Artifact domain ownership boundaries and representative model types inspected.
- [x] Preliminary sharing recommendations and explicit no-go boundaries documented.
- [ ] Complete migration/schema-to-object reconciliation for all current migrations.
- [ ] Complete public API / SDK DTO and event-contract duplication analysis.
- [ ] Independent review of the inventory and sharing recommendations.
- [ ] Final extraction/no-extraction decision package.

## Allowed actions

Read repository trees, source files, migrations, architecture documents, tests, current default-branch metadata and relevant PR/CI metadata. Write audit documentation and task records in `dev-ai-om` only.

## Forbidden actions

Do not modify implementation repositories, create or change domain crates, change SDK dependencies, publish packages, change APIs/wire formats, alter database schemas, or merge PRs as part of this task.

## Initial findings

- AI-PM already has a dedicated `pm-domain` crate, a cross-service `kb-pc-contracts` crate, and extensive domain/application models in `pm-application`.
- PC and ProjC deliberately own separate business objects and governance authority even though their technical lifecycle mechanisms are structurally similar.
- SEM owns Runner/computer/session-side identity and execution protocol concepts; Platform business entities remain outside SEM.
- Artifact owns artifact/job/version/reference lifecycle concepts and intentionally does not interpret AI-PM business-owner semantics.
- A generic cross-repository business Domain SDK is not justified by the evidence so far.

## Status discipline

This task is an active audit, not implementation authorization. The first inventory and sharing analysis are written as preliminary evidence-backed findings. Remaining schema reconciliation and independent review must be completed before treating the audit as closed.
