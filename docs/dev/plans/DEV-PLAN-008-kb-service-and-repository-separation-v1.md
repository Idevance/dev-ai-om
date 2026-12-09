# DEV-PLAN-008 — KB Independent Service and Repository Separation V1

- Status: **Proposed execution plan — Owner direction accepted; implementation Tasks inactive**
- Date: 2026-12-09
- Goal: `DEV-GOAL-001`
- Architecture: [KB Independent Service and Repository Boundary V1](../../designs/KB-INDEPENDENT-SERVICE-AND-REPOSITORY-BOUNDARY-V1.md)
- Related baselines: [KB cognition](../../cognition/kb.md), [KB Markdown + Git topology](../../designs/KB-MARKDOWN-GIT-STORAGE-TOPOLOGY-V1.md), [AI Knowledge and Access Baseline](../../designs/IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md), [KB implementation reconciliation](../../capabilities/audits/IDEVANCE-KB-HISTORICAL-AND-IMPLEMENTATION-RECONCILIATION-2026-12-09.md), [Memory source contract audit](../../capabilities/audits/KB-MEMORY-FRESHNESS-SOURCE-CONTRACT-AUDIT-2026-12-09.md)

## 1. Goal

Establish KB as an independently owned Idevance product boundary with a dedicated code repository (`Idevance/kb`), independently deployable service, KB-owned persistence and public contracts, and AI-PM/other Idevance products acting as consumers.

This is a staged strangler migration. Do not move code or data in one big-bang operation, and do not dual-write canonical content.

## 2. Operating principles

1. `Idevance/kb` is the service source repository; Team knowledge-content repositories are a separate topology decision.
2. Start with one modular, independently deployable service, not a microservice fleet.
3. KB owns Source, Document, Extraction, Memory, revision/publication, KB retrieval and content projection.
4. AI-PM owns project execution, Task/Delivery, PC and ProjC; it consumes KB APIs.
5. Markdown + Git remains the sole target authority for KB canonical content; PostgreSQL is auxiliary and rebuildable for content projections.
6. Team owns KB assets. Project/Product references are associations/applicability, not ownership or access grants.
7. Active human Team membership grants ordinary Team-wide KB collaboration; Agent/Runner scope remains explicit Project assignment.
8. Human confirmation remains mandatory for formal KB publication. AI/service cannot confirm.
9. Preserve exact revisions, IDs, source provenance, historical retrieval and citations.
10. No production data migration, code cutover or deployment without a separately authorized Task.

## 3. Work packages and task sequence

| Sequence | Task | Outcome | Depends on | Dispatch |
|---|---|---|---|---|
| 0 | [DEV-TASK-040](../tasks/DEV-TASK-040-kb-independent-service-repository-design.md) | Architecture, staged plan and Task portfolio | Owner direction (2026-12-09) | **In Review — docs/design only** |
| 1 | [DEV-TASK-041](../tasks/DEV-TASK-041-kb-public-contract-and-boundary-closure.md) | Final API/event/identity/authorization/reference contract; reconcile with DEV-TASK-035 and cross-repo contract work | DEV-TASK-035/031/027/030 closure or explicit reconciled dependency disposition | Proposed / Not Authorized |
| 2 | [DEV-TASK-042](../tasks/DEV-TASK-042-kb-repository-and-service-foundation.md) | Create dedicated code repo and independently buildable service skeleton | DEV-TASK-041 accepted; explicit repo creation/implementation authorization | Proposed / Not Authorized |
| 3 | [DEV-TASK-043](../tasks/DEV-TASK-043-kb-domain-extraction-from-ai-pm.md) | Extract KB domain/application/contracts from ai-pm behind ports/adapters | DEV-TASK-042; fresh source audit; no direct consumer DB coupling | Proposed / Not Authorized |
| 4 | [DEV-TASK-044](../tasks/DEV-TASK-044-kb-git-canonical-content-and-projections.md) | Implement Markdown/Git canonical revisions, Front Matter validation, DB projections and reconciliation | DEV-TASK-041; DEV-TASK-042/043 interfaces | Proposed / Not Authorized |
| 5 | [DEV-TASK-045](../tasks/DEV-TASK-045-kb-data-migration-and-legacy-classification.md) | Classify/migrate current PG-backed KB records and reconcile legacy ai.* content | DEV-TASK-044; ownership map; dry-run and Owner cutover approval | Proposed / Not Authorized |
| 6 | [DEV-TASK-046](../tasks/DEV-TASK-046-ai-pm-kb-consumer-integration.md) | Move AI-PM to KB API and retire direct KB table access | DEV-TASK-041–045; contract/E2E/auth tests | Proposed / Not Authorized |
| 7 | [DEV-TASK-047](../tasks/DEV-TASK-047-kb-operations-security-and-cutover-validation.md) | Independent CI/CD/observability/backup/security/restore and cutover validation | DEV-TASK-042–046; operational readiness and separate deployment approval | Proposed / Not Authorized |

Task status and authorization are independent. Registering this plan does not activate Tasks 041–047.

## 4. Critical-path gates

### Gate A — Contract closure

Before code extraction, settle:
- Public stable IDs and typed KB references.
- Team/Tenant/caller-channel authorization contract.
- Project/Product association semantics without authorization inheritance.
- Document/Memory revision and publication semantics.
- KB-only retrieval and evidence response shape.
- Outbox event versioning, idempotency, replay and reconciliation.
- Error model, pagination, rate limits and API compatibility.

DEV-TASK-035 remains the owner of KB content authority, lifecycle and Team-sharing design. DEV-TASK-041 must consume its accepted outputs and must not bypass unresolved dependencies. Existing PC/ProjC cross-domain reference work and DEV-TASK-031/036 must be reconciled rather than duplicated.

### Gate B — Service foundation

- Repository can build/test without the AI-PM workspace.
- Public API contracts are generated/versioned and contract-tested.
- KB database migrations are independently owned.
- No consumer can reach KB tables through a shared database credential.
- Human and Agent/Runner authorization paths are separately tested.

### Gate C — Content authority

- Front Matter schema is versioned and validated.
- Exact revision IDs map to immutable Git commit/blob locators and hashes.
- Git is the only canonical content write path.
- PostgreSQL projection is rebuildable and has explicit staleness/reconciliation state.
- Fault injection covers Git success/DB projection failure, Git failure, duplicate/out-of-order events and reconciliation replay.

### Gate D — Data migration

- Inventory both current `kb.*` PG-backed content and legacy `ai.*` Git-backed records.
- Classify each record by owning domain. Do not migrate Requirement/ADR/PC/ProjC authority into KB.
- Produce Team ownership candidates and unresolved exception report; do not infer Team ownership from Product links.
- Dry-run exports preserve IDs, revision history, timestamps, source refs and content hashes.
- Reconcile row/revision counts and content hashes; obtain explicit Owner approval before cutover.
- Define rollback without introducing dual-primary writes.

### Gate E — Consumer cutover

- AI-PM retrieves KB via API only.
- Cross-domain retrieval retains PC/ProjC ownership and existing unified query behavior.
- Current/historical citations resolve to exact revisions.
- Team-wide human access works; cross-Team/Tenant access fails closed.
- Agent access cannot expand beyond explicit Project assignment.
- Failure/degraded behavior is documented and tested.

### Gate F — Operations

- Independent build, CI, release and deployment pipelines.
- Secret and Git credential boundaries.
- Backup/restore and Team export/restore.
- Metrics for query latency, indexing lag, projection lag, event backlog, reconciliation and failure rates.
- SLOs and operational runbooks.
- Explicit deployment and cutover approval.

## 5. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Moving before API contracts stabilize | Gate A; contract-first extraction |
| Rewriting legacy Git docs as KB content incorrectly | Per-record owning-domain classification; preserve Requirement/ADR/PC/ProjC authority |
| Losing revisions or citations during PG-to-Git transition | Immutable ID mapping, hash/count reconciliation, historical read tests |
| Team ownership guessed from Project/Product associations | Explicit Team ownership report and human disposition of exceptions |
| Permission regression when replacing Project-scoped gates | Team-wide human tests, Agent Project-scope tests, cross-Team/Tenant denial tests |
| DB and Git become dual authorities | One Git write path; DB projection only; fault injection |
| Event loss/out-of-order events create stale retrieval | Direct source version reads, idempotent projection, replay/reconciliation |
| Premature repo-per-Team content topology | Keep logical Team corpus abstraction; defer physical topology decision to workload/provider evidence |
| Over-fragmented microservices | One modular service initially; split only on measured operational need |

## 6. Definition of done

The separation is complete only when:
- `Idevance/kb` is independently buildable, testable, deployable and versioned.
- KB owns its public API, migrations, canonical content protocol, projections, authorization, events and operations.
- AI-PM and other consumers use APIs/contracts only, not KB tables or internal crates.
- Markdown/Git is the only canonical Document/Memory body authority.
- Historical revisions and exact evidence citations survive migration.
- Team-wide human policy and explicit Agent isolation are enforced end-to-end.
- Legacy duplicate/overlapping paths are retired only after consumer inventory and verified cutover.
- Independent backup/restore, monitoring and rollback procedures are exercised.
- Owner accepts the cutover evidence.

## 7. Explicit non-authorization

Only DEV-TASK-040's documentation/design activity is authorized by the Owner's 2026-12-09 direction. DEV-TASK-041–047 are registered as Proposed / Not Authorized. This plan does not authorize:
- Creating the GitHub repository `Idevance/kb`.
- Creating source branches or changing code in `ai-pm` or a future `kb` repository.
- Database DDL/DML, data backfill, Git content migration or credential provisioning.
- PR creation/merge, package publication, release, deployment, DNS/routing or production cutover.
- Disabling or deleting legacy storage paths.

Each implementation Task requires explicit activation and exact scope authorization. Repository creation is an irreversible organizational action and must be separately authorized.

## 8. Status log

- 2026-12-09: Plan drafted following Owner approval to target an independent KB service/code repository and to prepare a staged Task portfolio. Implementation Tasks remain inactive.
