# Idevance Cross-Repository Domain Sharing Analysis

- Audit: `IDEVANCE-DOMAIN-AUDIT-01` / `DEV-TASK-027`
- Observation date: 2026-12-08
- Status: **Preliminary recommendation — no extraction authorized**
- Inputs: [Domain Object Inventory](IDEVANCE-DOMAIN-OBJECT-INVENTORY-2026-12-08.md)

## 1. Decision summary

**Do not create a universal `idevance-domain-sdk` now.**

The repositories implement different bounded contexts:
- AI-PM owns product/project management, requirements, design governance, cognition, tasks, runs, review, acceptance and delivery coordination.
- SEM owns computer/Runner identity, enrollment, authentication, key lifecycle, process observations and execution protocol.
- Artifact owns artifact containers, immutable versions, generation jobs/attempts, generator capabilities, output and external references.

Similar IDs, statuses, references, events or revision mechanisms do not establish shared business meaning. Public sharing should be driven by a concrete consumer contract, not by code-shape similarity.

## 2. Sharing tiers

| Tier | Candidate | Recommendation | Reason |
|---|---|---|---|
| 0 — language/technical primitives | UUID, timestamps, hash bytes, canonical JSON helpers | Use ecosystem libraries or tiny technical utilities where duplication is material; do not create business-domain coupling | Stable technical semantics; often already standardized by Rust ecosystem |
| 1 — transport primitives | Request IDs, trace/correlation IDs, generic pagination/error envelope | Share only where two or more services have an actual wire-level compatibility requirement | Versioned protocol contract is preferable to a business SDK |
| 2 — cross-domain references | AI-PM `DomainRef`, Artifact `ArtifactReference`, SEM Platform ID references | Keep owned by the consuming/producing bounded context; build explicit adapters/mappers | Reference meaning, revision pinning, authorization and resolution responsibility differ |
| 3 — business entities and state machines | Task, Requirement, PC/ProjC cognition object, Runner, Artifact, GenerationJob | Do not share across these repositories | Each has independent lifecycle, authority, persistence and release cadence |
| 4 — application/persistence/transport models | SQL rows, DB errors, API DTOs, MCP tool inputs, repository ports | Keep inside owning application/adapter or its dedicated protocol crate | Changes for DB/UI/transport should not force unrelated consumers to upgrade |

## 3. Existing candidates and decisions

### 3.1 AI-PM `pm-domain`

**Keep internal to AI-PM for now.**

It contains useful domain rules, but the scope is Platform-specific and it is not yet a clean public boundary. The manifest includes a SQLx dependency and `pm-domain/src/error.rs` exposes `sqlx::Error` through `CommandError::Db`. Before any external publication, separate pure domain errors from persistence errors, Platform-owned types from API/read models, and stable public contracts from internal workflow implementation details.

Do not split it merely to make the crate look more modular while AI-PM is its only consumer.

### 3.2 AI-PM `kb-pc-contracts`

**Keep as an AI-PM internal cross-service contract crate.**

It already carries a deliberately governed service boundary: DomainRef, domain registry, event catalogue, envelope, KB/PC ports and retrieval contracts. Its semantics are tied to AI-PM's KB/PC/ProjC/Platform ownership model. It is a more credible contract boundary than a hypothetical universal Domain SDK, but it is not automatically suitable for SEM or Artifact.

If a later service split requires distributing these contracts, publish/version this bounded contract surface independently and preserve additive-only wire compatibility. Do not move every business entity into it.

### 3.3 PC and ProjC duplicated mechanisms

**Share implementation mechanics only after a targeted refactor analysis; keep domain types and authority separate.**

Evidence shows structurally similar object draft upsert inputs/receipts and formalization flows in `pc/*` and `projc/*`. However, they have separate schemas, object dictionaries, relationship registries, sources/evidence/proposals/versions, confirmation authority and domain vocabularies. PC means Product Cognition; ProjC means Project Cognition.

Potential future extraction: private `pm-application` helpers for deterministic content hashing, append-only revision allocation, idempotent receipts or common transaction scaffolding. Such helpers must accept domain-specific policies/ports and must not choose the owning domain, dictionary, approval authority, content authority or lifecycle. This is an optimization candidate, not a new shared domain object.

### 3.4 SEM

**Keep SEM domain and protocol packages independent.**

SEM's source states Platform Project/Task/Run/Lease/Generation/HIR entities do not live in SEM. `ComputerId`, `RunnerId`, `KeyVersion`, `RunnerStatus` and identity facts are SEM-owned. The Platform↔SEM protocol SDK should remain a wire-contract package, not become a home for Platform business entities.

### 3.4.1 SEM SDK contract boundary

The inspected SEM rename PR exports a canonical wire protocol crate and a client/signing crate. Its types are execution request/release envelopes, Runner requirements, response snapshots and cryptographic transport helpers. The protocol source itself marks the inspected baseline DRAFT. These are not candidates for a shared business Domain SDK; AI-PM remains the owner of Task/Run business semantics and adapts them to the SEM protocol.

### 3.5 Artifact

**Keep Artifact domain and API contract independent.**

Artifact domain is intentionally pure and independent of database/HTTP/AI-PM crates. `ArtifactReference` is an opaque external owner reference; AI-PM validates the referenced business entity and its permissions. Do not import AI-PM Requirement/Task/Design types into Artifact. Use an explicit mapping at the AI-PM↔Artifact adapter boundary.

The current Artifact `OwnerType` vocabulary and AI-PM `DomainRef` vocabulary should be reconciled by the integration adapter if needed; they should not be forced into one enum.

### 3.6 Development Milestone / Project Milestone / Work Item semantics

Do not use these names interchangeably:
- dev-ai-om M0–M8 are Goal-level development milestones.
- AI-PM `delivery.milestone` is a project-scoped business object used by project Tasks.
- AI-PM `core.work_item` is a registry/relationship/activity layer for independent domain objects, not a parent Task container. The dev-ai-om `DEV-WI-*` files are planning references and do not themselves create runtime Work Item records.

For the current audit, use Goal → M0 → DEV-TASK-027. Do not create a DEV-WI unless multiple independently managed objects create a real typed relationship/activity aggregation need. This avoids adding a redundant planning layer.

## 3.7 Branch-only Product Function proposal

AI-PM PR #36 (DM-01) proposes Product Function as a stable Product capability object, distinct from Goal, Requirement, Milestone, Work Item and Task. Its proposal distinguishes catalog Grouping from business Decomposition (shared-child DAG), and explicitly says the object does not yet have a database/API/UI implementation contract.

This proposal is not on current `master`; it is based on an old commit and diverges substantially from current master. Treat it as a design candidate requiring rebase/current-baseline reconciliation, not as an implemented object or a reason to create a generic Domain SDK. If adopted, Product Function remains an AI-PM/Product-domain object. Its relationship to PC Product Cognition and Work Item registration requires explicit design; do not infer that it is a PC CognitionObject or automatically a Work Item target.

### 3.5.1 Artifact client contract boundary

The inspected Artifact rename PR exports an Artifact API client, Artifact contract DTOs/errors, delegation Grant/Action/claims and signing helpers. Its crate documentation explicitly excludes AI-PM internal dependencies. This is a clean service-client boundary; it does not justify exporting AI-PM domain entities through the Artifact client.

## 4. Recommended target structure

```text
Idevance/
├── ai-pm/
│   ├── pm-domain/             # Platform-owned domain model and invariants
│   ├── kb-pc-contracts/       # AI-PM internal cross-service contracts
│   ├── pm-application/        # use cases, lifecycle orchestration, DB-backed services
│   ├── pm-ai/                 # AI orchestration models
│   └── pm-infrastructure/     # persistence and external adapters
├── sem/
│   ├── sem-domain/            # Computer / Runner / identity / process domain
│   ├── sem-protocol/          # SEM wire contracts
│   └── sem SDKs               # versioned transport clients/contracts
└── artifact-service/
    ├── artifact-domain/       # Artifact / Version / Job / Attempt domain
    ├── artifact-contract/     # Artifact API DTOs
    ├── artifact-application/
    └── artifact-infrastructure/
```

Only add a cross-repository package when a concrete protocol or technical contract has at least two independent consumers and a named owner/versioning policy. Prefer narrowly named packages such as `*-protocol`, `*-contracts` or a small technical utility over a catch-all `domain-sdk`.

## 5. SDK split implications

The ongoing SEM SDK and Artifact SDK/client work can proceed independently. This audit does not require either SDK to depend on a new shared domain crate.

- SEM SDK: expose SEM protocol and client operations; do not export AI-PM business entities.
- Artifact client: expose Artifact API/client and delegation contracts; do not export AI-PM Requirement/Task/PC/ProjC entities.
- AI-PM: own the adapter/mapping from its business references into SEM/Artifact request contracts.

The SDK package names/renames currently in progress are outside this audit's write scope.

## 6. Risks if a universal Domain SDK is created prematurely

1. Authority leakage: a shared type can accidentally imply that one service owns another service's state or approval.
2. Lifecycle coupling: changing a Task, Runner or Artifact state machine forces unrelated consumers to upgrade.
3. Wire incompatibility: Rust struct reuse can freeze field names/serialization that were never designed as a public protocol.
4. Persistence leakage: SQLx/DB row types and transaction errors cross application boundaries.
5. False equivalence: similarly named Finding, Reference, Status, Version and Evidence types carry different semantics.
6. Release coupling: SDK publication becomes a prerequisite for otherwise independent domain evolution.
7. Security boundary drift: an opaque reference can be mistaken for proof of existence, visibility or authorization.

## 7. Follow-up work before a final extraction decision

1. Complete the migration-to-object inventory for all current AI-PM schemas and 62 migrations.
2. Enumerate public types in AI-PM application/API/MCP and compare serialized shapes with SDK/protocol DTOs.
3. Inspect SEM and Artifact open PRs/SDK branches that may change the default-branch baseline.
4. Add a table-level ownership/lifecycle/authority matrix for PC, ProjC, KB, Requirements, Design, Discovery, Delivery and Analysis.
5. Independently review this audit and verify whether any duplicated technical mechanism justifies a small internal helper or a versioned protocol contract.

Until these steps are complete, the correct decision is **no new shared Domain SDK; continue the existing SDK splits with explicit adapters and keep domain ownership local**.

## 3.8 WorkPackage versus WorkObjectEntry (targeted 2026-12-08 audit)

The product-level WorkPackage concept must not be confused with PA-05's existing `core.work_item` registry. The latter is conceptually **WorkObjectEntry**: it indexes independently owned domain objects for normalized cross-domain status, relations, Activity and per-user read state. Its unique identity is `(tenant_id, target_type, target_id)`; current target types are Task, Requirement, ADR, Issue, Risk and Blocker.

Recommendation:
- Add WorkPackage as a distinct AI-PM Delivery aggregate if the product needs an outcome-oriented coordination object.
- Keep WorkObjectEntry as the optional common registration/Activity projection for WorkPackage, without duplicating authoritative aggregate fields.
- Keep typed WorkPackage relationships in Delivery-owned tables/contracts. PA-05 generic relation edges can remain useful for generic navigation but should not become the only source of truth for decomposition, requirement realization or milestone contribution.
- Do not rename the physical `core.work_item` table as part of this conceptual clarification.
## 3.9 Open design proposals that affect the future boundary

- Product Function PR #36 proposes an independent Product-domain capability catalog. It is not a WorkPackage: Function describes what a Product provides; WorkPackage describes a specific outcome-oriented body of work; Requirement describes conditions/constraints; Task is executable work. The PR currently calls the PA-05 registry “Work Item”; align to WorkObjectEntry before merging.
- PDO-01 PR #23 proposes Planner + TaskPlan revisions + existing delivery Tasks and explicitly avoids a second Task/TaskExecution/Task DAG. WorkPackage should be a durable outcome/coordination aggregate above execution, while TaskPlan remains a versioned plan proposal/plan state and Task remains the dispatchable execution unit. Do not put all planner revisions or run data inside WorkPackage.
- External Agent orchestration PR #29 separates Task, Run, Harness Session and project Conversation. WorkPackage does not replace any of these execution/session concepts.
- Keep the Product Function proposal and WorkPackage model distinct. A WorkPackage may be associated with multiple Product Functions if a use case requires it, but this is a typed domain relationship requiring its own authority/cardinality decision, not an implied parent-child relation.