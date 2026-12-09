# KB Independent Service and Repository Boundary V1

- Status: **Proposed architecture baseline — Owner direction accepted; detailed contracts and implementation gates remain open**
- Date: 2026-12-09
- Owner: Idevance architecture / KB product boundary
- Documentation authority: `Idevance/dev-ai-om`
- Current implementation authority: `Idevance/ai-pm`
- Related: [KB cognition baseline](../cognition/kb.md), [KB Markdown + Git Storage Topology V1](./KB-MARKDOWN-GIT-STORAGE-TOPOLOGY-V1.md), [KB Memory Freshness and Context Assembly V1](./KB-MEMORY-FRESHNESS-AND-CONTEXT-ASSEMBLY-V1.md), [AI Knowledge and Access Baseline V1](./IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md), [KB implementation reconciliation](../capabilities/audits/IDEVANCE-KB-HISTORICAL-AND-IMPLEMENTATION-RECONCILIATION-2026-12-09.md), [Memory source contract audit](../capabilities/audits/KB-MEMORY-FRESHNESS-SOURCE-CONTRACT-AUDIT-2026-12-09.md), [DEV-PLAN-008](../dev/plans/DEV-PLAN-008-kb-service-and-repository-separation-v1.md)
- Source baseline: `Idevance/dev-ai-om` main `ab74e25dd49b9293fe4303752f405fa9a1654a4f`; `Idevance/ai-pm` inspected source baseline `1e85c77d75cf145838f1068f3c1850fe07261f3d`

## 1. Executive decision

The Owner accepted the direction to build KB as an independently owned Idevance product boundary and to target a dedicated code repository, service and deployment lifecycle.

**Target code repository:** `Idevance/kb`.

This does not mean that every Team's knowledge content must live in the `Idevance/kb` source repository. The code repository contains service code, contracts, migrations, deployment assets and tests. Canonical user knowledge content is a separate storage concern; its Git topology is governed by the KB Markdown + Git storage design and remains open pending scale/provider evidence.

The extraction must be staged. The current `ai-pm` implementation remains the operational implementation until an independently deployable KB service has passed migration and consumer cutover gates. No code/schema/data migration is authorized by this design document.

## 2. Why KB is an independent product boundary

KB serves more than AI-PM. Multiple Idevance products and services need to preserve, discover, retrieve and cite shared knowledge without depending on AI-PM's project lifecycle or internal database.

The target boundary follows these established principles:

- KB Source, Document and Memory are Team-owned assets; Projects and Products are association/applicability contexts, not owners.
- KB is not Product Cognition (PC), Project Cognition (ProjC), Requirement, ADR, Task or Delivery. Those domains retain their own authorities.
- Markdown + Git is the sole target authority for canonical KB Document and Memory content. PostgreSQL is auxiliary query/workflow/projection storage.
- Published revisions are immutable and historically addressable. Human confirmation remains the formal publication gate.
- Memory is a concise, freshness-sensitive working-context snapshot, not a second source of truth for current Task/Delivery/PC/ProjC state.
- KB is read-heavy and append-heavy with a large historical corpus; storage partitioning and archive strategy require measured evidence.
- Team is the ordinary human collaboration boundary; Tenant remains the hard isolation boundary. Agent/Runner access remains explicitly Project-bound.

## 3. Three boundaries that must not be conflated

| Boundary | Target | Explicit distinction |
|---|---|---|
| Code repository | Dedicated `Idevance/kb` | Holds KB service implementation and its engineering lifecycle |
| Runtime service | Independently deployable KB service | Owns KB APIs, persistence, governance, indexing and retrieval |
| Canonical content storage | Markdown + Git corpus, with binary originals in approved Source/Artifact storage | Not the same repository as the service source; physical corpus topology remains a separate decision |

A Team-owned logical KB corpus is the stable abstraction. One Git repository per Team is a candidate physical mapping, not a frozen decision. Multiple repositories per Team may become necessary for scale, security or operations. A single global corpus repository is not the default recommendation.

## 4. Target service boundary

### 4.1 KB owns

- Source identity, provenance and source-to-Team ownership.
- Document identity, Front Matter schema validation and immutable Document Revisions.
- Knowledge Extraction process identity, exact input revision pins, outputs and provenance.
- Memory identity, candidate/review/publication lifecycle and immutable Memory Revisions.
- Team-level ownership and Project/Product association metadata for KB assets.
- Human confirmation and publication governance for KB-owned content.
- Canonical Markdown/Git read/write protocol and content hash/revision identity.
- Search/index projection, section navigation, freshness metadata and KB-only retrieval.
- KB citation/evidence resolution and exact-revision access checks.
- KB database schema, migrations, outbox/reconciliation, operational telemetry and service SLOs.

### 4.2 AI-PM owns

- Project, Goal, Requirement, Task, Run, Delivery and execution authorization.
- AI Project Lead, task orchestration and execution lifecycle.
- PC and ProjC domain models and their publication authorities.
- Project-bound AI session context and task execution policy.
- Cross-domain context assembly/orchestration where a query combines Task/Delivery, PC, ProjC and KB.
- The AI-PM-side adapter/client for calling KB APIs.

AI-PM may request KB context, but it must not read or write KB-owned tables directly after the cutover. It must not become the authority for KB content or KB publication state.

### 4.3 Other Idevance consumers

Other products call KB through its public service contract. They do not link KB application internals, share its database, or reproduce its content lifecycle. Each consumer authenticates as a human or service principal with explicit caller context; service identity must not widen the human's Team/Tenant visibility.

## 5. Runtime and deployment shape

**Recommended first deployment: one independently deployable KB service, internally modular. Do not start with microservices.**

The initial service can contain cohesive modules for:
1. Identity/scope and authorization integration.
2. Source and ingestion.
3. Document and revision lifecycle.
4. Extraction orchestration.
5. Memory and human review.
6. Canonical content adapter (Git + binary Source/Artifact references).
7. Metadata/projection store.
8. Indexing and retrieval.
9. Outbox, reconciliation and observability.

The service may use a single deployable process and one KB-owned PostgreSQL database/schema initially. Internal modules can be separated later when operational evidence justifies it. Independence means independent ownership, API, data boundary, deployment and release cadence; it does not require distributed microservices.

The existing `kb.*` schema is a migration source, not a permanent shared database contract. The new service owns its schema and migration history. It may initially use a dedicated database or a separately owned database/schema according to deployment constraints, but consumers must not depend on physical co-location.

## 6. Public API and integration contract

The detailed OpenAPI and event schemas are a deliverable of DEV-TASK-041. The boundary requirements are:

### 6.1 Synchronous API surface

- Source registration and source metadata.
- Document/Memory metadata lookup and exact revision retrieval.
- Candidate creation/update as immutable candidate revisions.
- Human review/confirmation/publication operations, with human identity and expected-version/CAS checks.
- Team-scoped list/search and authorized Project-context filters.
- KB-only retrieval with evidence and exact revision citations.
- Extraction job submission/status/result retrieval.
- Reconciliation/index status and administrative health endpoints, protected from ordinary consumers.

Use versioned HTTP APIs initially. API routes must express domain identity and caller context; never expose raw database IDs as the only stable public contract. Stable public asset IDs and typed references survive repository and database migrations.

### 6.2 Retrieval ownership

KB owns KB-only candidate retrieval, authority filtering, section navigation, evidence extraction and citation resolution.

The current AI-PM RetrievalPort combines PC entity/FTS and KB section channels. Preserve the consumer-facing unified retrieval behavior during migration, but move KB-specific retrieval execution behind the KB API. Cross-domain planning/ranking and context assembly remain in the platform/consumer layer unless a later explicit platform service is designed. Do not make KB depend on PC or ProjC databases.

### 6.3 Events

KB publishes versioned domain events through a durable outbox or equivalent replayable delivery mechanism, such as:
- SourceRegistered / SourceChanged
- DocumentRevisionPublished / DocumentWithdrawn
- MemoryRevisionPublished / MemoryWithdrawn
- ExtractionCompleted / ExtractionFailed
- ProjectionReconciled

Events are notifications, not the correctness mechanism. Consumers must be able to fetch current state and exact revisions through APIs. Events carry stable IDs, exact revision/content hashes, tenant/team scope and event identity; they do not carry permission grants. Event schema compatibility and replay are part of DEV-TASK-041/047.

### 6.4 No shared database contract

After consumer cutover:
- AI-PM must not query `kb.*` tables.
- KB must not query AI-PM internal Project/Task/PC/ProjC tables directly.
- Cross-domain references are typed identifiers resolved through owning-domain APIs/contracts.
- A Project ID in KB metadata is an association/applicability reference, not a join permission or proof of ownership.
- Team/Tenant identity and Project ownership are validated through explicit identity/scope contracts, not inferred from Product–Project links.

## 7. Identity, ownership and authorization

The current target policy is governed by [IDEVANCE-DEC-ACCESS-TEAM-WIDE-2026-12-08](../decisions/IDEVANCE-DEC-ACCESS-TEAM-WIDE-2026-12-08.md) and the AI Knowledge and Access Baseline:

- Active human Team membership permits ordinary read and collaboration across KB assets owned by that Team; no per-document grants are introduced for ordinary collaboration.
- One active human Team Member may confirm/publish ordinary KB knowledge; author self-confirmation is allowed.
- AI/Agent/Service principals can prepare candidates within explicit execution scope but cannot impersonate a human or perform human confirmation.
- Tenant and Team isolation remain mandatory.
- Agent/Runner access is not Team-wide. It remains limited by explicit Project assignment, device binding and execution authorization.
- Project/Product references express association or applicability, not ownership or ACL grants.
- Authorization is checked by KB before returning metadata, headers, bodies, revisions or evidence. Front Matter is not an ACL.

The 2026-12-08 decision is a target policy and does not prove every current handler has been updated. The service extraction must implement and test the policy; it must not copy the old Project-member-only read gates as the new contract.

## 8. Data and content authority

### 8.1 Canonical content

- Markdown Front Matter is the canonical semantic metadata header.
- Markdown body is the canonical Document/Memory content.
- Git history provides immutable content revisions and exact content locators.
- Binary originals remain in approved Source/Artifact storage, with stable IDs and checksums referenced by Markdown.
- PostgreSQL stores parsed metadata, stable lookup keys, hashes, revision locators, approval/workflow projections, audit/outbox state and rebuildable indexes.
- PostgreSQL must not become a second content authority. No PG/Git dual-primary writes.

### 8.2 Publication and projection protocol

The exact Git publication protocol remains a design gate, not an assumed implementation. It must guarantee:
- A candidate is not published until human confirmation succeeds.
- One canonical Git write path per content revision.
- A published revision is immutable and has a stable ID, Git commit/blob locator and content hash.
- A previous Memory revision becomes superseded only in the same successful human publication transition that makes the new revision current.
- Git success followed by DB projection failure leaves canonical content committed and projection explicitly stale/reconcilable; it must not pretend the stale projection is current.
- Git failure cannot promote a DB-only body as published canonical content.
- Full projection rebuild is possible from canonical Markdown/Git plus explicitly classified external governance/audit events.
- Direct source/version reads provide correctness; events accelerate invalidation and reconciliation.

### 8.3 Existing implementation facts

At inspected AI-PM source baseline `1e85c77d75cf145838f1068f3c1850fe07261f3d`:
- `kb.source`, `kb.source_project`, `kb.document`, `kb.document_revision`, `kb.memory`, `kb.memory_revision`, `kb.memory_ref` exist.
- Source has Team/Tenant ownership foundations and Project association; Document and Memory remain required single-Project-bound.
- New `kb.document_revision.content` and Memory content fields are physically stored in PostgreSQL.
- Legacy `ai.project_document` / `ai.document_revision` is Git-backed and coexists with the newer KB stack.
- Section FTS / index state and a RetrievalPort foundation exist; this is not a complete PageIndex or complete KB service.
- Extraction is currently a docproc bridge, not a complete independently identified Knowledge Extraction lifecycle.
- Memory revision human review/CAS/current/superseded behavior is implemented in the inspected path, but the allowed taxonomy does not yet match the Owner-confirmed current-development working-context meaning.
- The current implementation and gaps are documented in the linked audits. These are source snapshots, not live runtime claims.

## 9. Migration strategy: strangler, not big-bang

Migration is additive and staged. The old service remains authoritative until each capability has a verified cutover. Never dual-write canonical content.

| Stage | Outcome | Gate |
|---|---|---|
| 0. Contract closure | Stable API, event, identity, ownership, reference and error contracts | Independent design review; unresolved decisions recorded |
| 1. Repository foundation | Create `Idevance/kb`, CI, crate/package layout, service skeleton and developer docs | Empty service builds/tests; no production dependency |
| 2. Domain extraction | Move KB domain logic behind KB-owned ports/adapters and remove AI-PM internal-only dependencies | Contract tests; no behavioral regression; still non-production |
| 3. Service persistence | KB-owned migrations, database boundary, authorization integration and outbox | Tenant/Team isolation tests; no consumer direct DB access |
| 4. Canonical content | Git-backed Markdown/Front Matter, immutable revision protocol, projection/rebuild/reconciliation | Fault-injection tests for Git/DB/event failures; no dual-write |
| 5. Data migration | Inventory and classify existing records, export PG bodies to canonical Markdown, preserve IDs/revisions/provenance, verify hashes | Owner-approved mapping, dry-run report, count/hash reconciliation, explicit cutover approval |
| 6. Consumer integration | AI-PM switches to KB API; unified retrieval facade calls KB channel remotely | E2E, authorization, history/citation and degraded-mode tests |
| 7. Cutover and retirement | Disable AI-PM direct KB persistence paths; archive legacy paths only after proving no remaining consumer | Owner acceptance, rollback window and data-integrity sign-off |
| 8. Independent operations | KB CI/CD, observability, backup/restore, SLOs and release lifecycle | Operational readiness and explicit deployment authorization |

Legacy `ai.*` records must be classified by owning domain before migration. Requirements, ADRs, decisions and architecture records do not become KB documents merely because they are Markdown or indexed. Preserve their owning-domain authority and reference them from KB when appropriate.

No automatic ownership inference or data backfill is permitted. Team ownership mapping must use validated Project ownership data and explicit exception reports. Do not create a binding table or new relation model merely to simplify repository extraction; first reconcile the existing domain-object target model and the previously deferred association design.

## 10. Repository and workspace layout

Target code repository `Idevance/kb` should be independently buildable and should not depend on the AI-PM monorepo workspace. Candidate top-level areas:

```text
kb/
  crates/
    kb-domain/
    kb-application/
    kb-contracts/
    kb-adapters/
  apps/
    kb-api/
    kb-worker/
  migrations/
  api/
    openapi/
    events/
  deploy/
  docs/
  tests/
    contract/
    integration/
    migration/
```

This is a logical starting point, not a mandate to create a crate per module. Keep the first service modular and avoid premature package fragmentation. Public contracts should be independently versioned where needed; internal modules can evolve together.

The KB service source repository is distinct from any Team content repository. The initial content-repository mapping remains open: evaluate one repository per Team as a candidate, while keeping a Team-level logical corpus and repository locator abstraction so a Team can later span multiple physical repositories.

## 11. Non-functional requirements and scale gates

Do not choose partitioning, archival tiers, retention periods, Git LFS, vector activation or sharding thresholds by intuition. Measure:
- Team count and corpus-size distribution.
- Document and revision counts; body-size median/p95/max.
- Ingestion and publication rates; concurrent writers.
- Hot/current vs historical query mix.
- Retrieval p50/p95 latency and index rebuild duration.
- Git clone/fetch/history operations and provider limits.
- Backup/restore and Team-level export/restore requirements.
- Projection lag, event lag, retry/reconciliation backlog and error rates.

Security, audit, data integrity and exact revision citations are release blockers, not optional optimizations.

## 12. Decisions and open gates

| Item | Direction | Status |
|---|---|---|
| Dedicated KB code repository | `Idevance/kb` | Owner direction accepted |
| Independent deployable KB service | Yes; modular single service first | Recommended target, detailed implementation design required |
| Separate KB-owned persistence boundary | Yes; consumers use APIs, not tables | Target boundary |
| Markdown + Git content authority | Yes; no dual-primary writes | Existing owner-confirmed architecture target |
| Team-owned KB assets | Yes; Project/Product are associations/applicability | Existing owner-confirmed target |
| Team-wide human collaboration | Yes, under 2026-12-08 Team decision | Target policy; implementation gaps remain |
| Agent access | Explicit Project-bound execution scope | Target policy |
| One Git content repository per Team | Candidate only | Not decided |
| Git provider / object storage / LFS | Evidence-driven | Not decided |
| Front Matter schema and publication manifest | Detailed design required | Not decided |
| Git/DB publication transaction and recovery | Detailed design required | Not decided |
| Retention, archival, sharding and vector search | Workload-driven | Not decided |
| Production migration/cutover | Separate explicit authorization | Not authorized |

## 13. Explicit authorization boundary

This V1 is an architecture and planning artifact. It records the Owner's accepted direction to target a dedicated KB code repository and independently deployable service. It does **not** authorize:
- Creating the `Idevance/kb` production repository.
- Moving code or changing AI-PM source.
- Database/schema/migration changes or data backfill.
- Git content repository provisioning or credential issuance.
- Production deployment, DNS/routing changes or release.
- Disabling or deleting legacy `ai.*` or `kb.*` paths.
- Any Task activation beyond the documentation/design scope explicitly granted for this plan.

Those actions require their own Task authorization and, where appropriate, Owner approval.

## 14. Next steps

See [DEV-PLAN-008](../dev/plans/DEV-PLAN-008-kb-service-and-repository-separation-v1.md) for sequencing and the proposed Task portfolio. The first implementation gate is contract and migration design closure, not immediate code movement.
