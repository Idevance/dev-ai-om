# Idevance Domain Object Inventory — AI-PM, SEM and Artifact

- Audit: `IDEVANCE-DOMAIN-AUDIT-01` / `DEV-TASK-027`
- Observation date: 2026-12-08
- Status: **First-pass source inventory — further schema/API reconciliation pending**
- No implementation changes made.
- No tests or CI jobs executed as part of this audit.

## 1. Source baselines and method

| Repository | Default branch | Exact inspected HEAD |
|---|---|---|
| [Idevance/ai-pm](https://github.com/Idevance/ai-pm) | `master` | [`3354921c992171343e7c285043942ee856327588`](https://github.com/Idevance/ai-pm/commit/3354921c992171343e7c285043942ee856327588) |
| [Idevance/sem](https://github.com/Idevance/sem) | `main` | [`4c4bce7038d1d67b49fdea13e74bf94ce85810a9`](https://github.com/Idevance/sem/commit/4c4bce7038d1d67b49fdea13e74bf94ce85810a9) |
| [Idevance/artifact-service](https://github.com/Idevance/artifact-service) | `main` | [`7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`](https://github.com/Idevance/artifact-service/commit/7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4) |

Method: inspect recursive repository trees, crate manifests, representative domain/application/contract source files, existing cognition and four-domain architecture documents, and selected database migrations. This is not yet a symbol-by-symbol enumeration of every public type, nor a full table/API/test reconciliation.

AI-PM tree contains 4,258 entries and 62 migration files at this baseline. Migration `0001_baseline.sql` alone declares 128 tables in 10 schemas; later migrations add further schemas/tables (including `design` and `projc`). The 128/10 figures describe the baseline migration only, not the current final database inventory.

## 2. Executive conclusion

AI-PM already contains a substantial domain model. It is distributed across several layers rather than concentrated in `pm-domain`:

- `pm-domain`: reusable in-process domain types and pure lifecycle rules for a subset of Platform concepts.
- `pm-application`: the majority of implemented business-domain services, write models, lifecycle orchestration, DB-backed domain logic and read models.
- `kb-pc-contracts`: deliberately shared KB/PC service contracts, references, event catalogue and retrieval contracts.
- `pm-ai`: AI orchestration/context/analysis data models, not a general business-domain layer.
- `pm-infrastructure`: persistence, workers, adapters and integration implementations.
- `apps/pm-api` and `crates/pm-mcp`: transport-facing request/response and tool models.

Consequently, “move all domain objects to a shared SDK” would be a category error. A type's location does not establish that it is portable, stable, domain-neutral or suitable for an external wire contract.

## 3. AI-PM inventory

### 3.1 `pm-domain` — explicit domain crate

Manifest: `crates/pm-domain/Cargo.toml`; module registry: `crates/pm-domain/src/lib.rs`.

| Module | Existing model families / responsibilities | Initial classification |
|---|---|---|
| `ids` | Typed IDs used by Platform task/command concepts | Value Objects; Platform-owned |
| `task`, `task_transition` | Task lifecycle, legacy status mapping, transition validation | State machine / domain rules |
| `task_run` | Run outcome, failure category/record, retry policy/counters | Value Objects / lifecycle policy |
| `plan` | Task Plan aggregate status and planning rules | Aggregate rules |
| `command` | ProjectCommand variants and reversibility | Command contract; Platform-specific |
| `proposal` | AI Proposal, Finding, AnalysisResult, Confidence, RiskLevel | Analysis output models; not the same as Discovery Finding |
| `design` | DesignRevisionState, AdrStatus, AdrRevisionState and transition rules | State machines |
| `team`, `project_member` | TeamRole, ProjectMemberRole | Authorization/domain vocabulary; Platform-specific |
| `repo_access` | Repository access level | Platform policy value |
| `waiting` | WaitingReason and WaitingContext | Task workflow value objects |
| `import` | DocumentDraft, EvidenceKind, AssigneeRole and import payloads | Import command/value models |
| `docproc` | ProcessingType and document-processing rules | Document-processing domain values |
| `ai_role` | AI role category and seed/catalog constants | AI-PM product vocabulary |
| `policy` | PolicyDecision | Platform authorization/execution policy |
| `visualization/*` | VizSpec/VizView, Nature, Budget, SourceRef, relation registry and validation | Visualization domain contract; product-specific |

Important qualification: `pm-domain` is not a clean, dependency-free public domain SDK today. Its manifest declares `sqlx`; code search found a persistence error coupling in `pm-domain/src/error.rs` (`CommandError::Db(sqlx::Error)`). This is limited coupling in the inspected evidence, not proof that every module depends on SQLx. The crate also depends on serde/serde_json, UUID, chrono, sha2 and thiserror.

### 3.2 `pm-application` — extensive business domains

The application crate is database-backed and imports `PgPool`/SQLx. Many of its public structs are command inputs, query views, receipts or DB projections, not pure entities. They must be classified individually before extraction.

| Domain / module family | Existing object families evidenced in source | Ownership / caution |
|---|---|---|
| KB: `kb_service/*` | Source, Document, DocumentRevision, Memory, MemoryRevision, MemoryReference, proposal/review/current-version views, indexing state | KB authority; revision and human review lifecycle must remain KB-owned |
| PC: `pc/*` | CognitionObject, CognitionRevision, Document/DocumentRevision, Proposal/ProposalMember, Approval, Version/VersionMember, Source, Evidence, Relationship, write-operation receipt | Product Cognition; formal decision/publication is human-governed |
| ProjC: `projc/*` | CognitionObject, CognitionRevision, Document/DocumentRevision, Proposal/ProposalMember, Approval, Version/VersionMember, Source, Evidence, Relationship, Conflict | Project Cognition; separate schema, dictionary and authority from PC |
| Requirements: `requirement*` | Requirement, revisions, acceptance criteria, confirmation, traceability and read projections | Requirement domain; formal confirmation and CAS semantics are not generic |
| Design / ADR: `design/*` | Design, DesignRevision, ADR, ADRRevision, Approval, Readiness, Implementation Baseline, ReviewFinding | Separate design/decision lifecycles; do not flatten into PC |
| Discovery: `discovery/*` | DiscoverySession, DiscoveryFinding, evidence, questions, proposals, messages, rounds and slots | Discovery evidence and human verification; distinct from generic `pm_domain::Finding` |
| Analysis / intake | AnalysisReport, AnalysisRun integration, Intake, Signal, RepoImport and proposal flows | Analysis is distributed across `ai`, `integration`, `discovery` and `delivery`; not one self-contained crate |
| Delivery / execution | Task, TaskRevision, TaskDependency, TaskRun, RunEvent, WorkObjectEntry (`core.work_item`), DeliveryManifest, Review, Acceptance, TaskProduct and repository binding | Platform owns work orchestration and acceptance; external execution is not the same domain |
| Project / organization | ProjectGoal, Project, Product, Team, ProjectMember, repository, repository access, identity and governance | Platform/product/project-scoped models; scope and authorization are material |
| AI collaboration | Conversation, Interaction, ContextAnchor/ContextItem, ResponseEnvelope, AI Role, Team LLM policy/catalog | Application workflow and transport/read models; not portable by default |
| Runtime / integration | DeviceCredential, DevEnvBinding, OutboxEvent, ArtifactGateway, SEM dispatch, external commit adoption | Infrastructure/application boundary; exclude from general domain SDK |
| Visualization | VisualizationArtifact, graph projections, registry and conformance reports | Derived projections are not authoritative business entities |

Representative source paths:
- `crates/pm-application/src/pc/{object,proposal,publish,relationship,evidence}.rs`
- `crates/pm-application/src/projc/{object,proposal,publish,relationship,evidence,conflict}.rs`
- `crates/pm-application/src/requirement.rs`, `requirement_acceptance.rs`, `requirement_traceability.rs`
- `crates/pm-application/src/design/{adr,approval,baseline,finding,readiness,technical}.rs`
- `crates/pm-application/src/discovery/{session,finding,question,proposal,orchestrator_round}.rs`
- `crates/pm-application/src/kb_service/{document,memory,source,indexer,retrieval}.rs`
- `crates/pm-application/src/delivery/*`, `run_dispatch/*`, `review/*`, `task_*.rs`, `work_item.rs`

### 3.2.1 Representative concrete Rust types from application modules

The following names were confirmed by reading the corresponding source files. They are intentionally classified by role; many are request/view/receipt DTOs, not persistent entities.

| Domain | Source module | Concrete type examples | Classification note |
|---|---|---|---|
| Requirements | `requirement.rs`, `requirement_acceptance.rs`, `requirement_traceability.rs` | `RequirementEntry`, `RevisionView`, `ConfirmationView`, `CreateRequirementRequest`, `DraftRevisionRequest`, `CriterionView`, `SourceInputEntry`, `MaterializeBasisOutcome` | Mix of read models, command DTOs and traceability outcomes; authoritative lifecycle is backed by `delivery.requirement*` tables |
| Discovery | `discovery/session.rs`, `finding.rs`, `proposal.rs`, `question.rs` | `DiscoverySessionView`, `DiscoveryFindingView`, `NewFinding`, `EvidenceInput`, `DiscoveryProposalView`, `DiscoveryQuestionView`, `DiscoveryAnswerView` | Session/finding/proposal/question/answer workflow views and inputs; not interchangeable with `pm_domain::Finding` |
| Design | `design/adr.rs`, `approval.rs`, `baseline.rs`, `readiness.rs` | `AdrDetail`, `ApprovalDecisionRow`, `GateCondition`, `GateReport` | Application-facing views and readiness reports over Design/ADR/approval/baseline domain tables |
| PC | `pc/object.rs`, `proposal.rs`, `publish.rs`, `relationship.rs`, `evidence.rs` | `UpsertObjectDraft`, `ObjectUpsertReceipt`, `CreateProposalInput`, `ProposalReceipt`, `DecisionInput`, `PublishVersionInput`, `PublishReceipt`, `PcEndpoint`, `EvidenceInput` | PC-owned write DTOs, receipts, endpoint/evidence inputs; not generic cross-domain entities |
| ProjC | `projc/object.rs`, `proposal.rs`, `publish.rs`, `relationship.rs`, `evidence.rs`, `conflict.rs` | `UpsertObjectDraft`, `ObjectUpsertReceipt`, `CreateProposalInput`, `DecisionInput`, `PublishVersionInput`, `ProjcEndpoint`, `ConflictInput`, `ResolveInput` | Similar shape to PC but distinct ProjC authority, registry and schema |
| KB | `kb_service/document.rs`, `memory.rs`, `source.rs` | `KbDocumentRow`, `KbRevisionRow`, `KbDocumentDetail`, `MemoryContent`, `ProposalReceipt`, `ReviewOutcome`, `MemoryDetail`, `RegisterSourceRequest`, `RegisteredSource` | DB rows/views and governed write/review DTOs; KB owns formal revision/publication semantics |
| Task planning | `task_plan.rs` | `TaskPlanEntry`, `TaskPlanRevisionView`, `PlanTaskDraft`, `PlanDetail`, `MaterializedTask`, `CreatePlanRequest`, `HandoffRequest`, `PlanProgress` | Plan aggregate/revision plus transport and read models; approved plans materialize independent `delivery.task` records |
| Delivery risk / issue | `issue_risk.rs` | `IssueRow`, `RiskRow`, `BlockerRow` | Persistence/read row representations over independent Issue/Risk/Blocker objects |
| Project Goal | `project_goal.rs` | `OfficialGoal` | Read snapshot of the latest published `ai.project_document` with `doc_key='project-goal'`; not a separate Goal table |
| Delivery manifest | `delivery/manifest.rs` | `DeliveryManifest`, `ManifestEntry`, `ManifestRow`, `TaskDeliveryRollup` | Delivery evidence/manifest and read aggregation; not a generic artifact entity |

The source tree contains 232 Rust files under `pm-application/src`; the table above covers the major domain-bearing module families, not every helper/private row type in all 232 files.

### 3.2.2 `pm-domain` public model surface (module-level enumeration)

The inspected crate exposes these principal families:
- IDs: `ProjectId`, `TaskId`, `MilestoneId`, `RequirementId`, `RevisionId`, `PrincipalId`, `EventId`, `RunId`, `ProposalId`, `AuditId` (all currently UUID aliases, not distinct Rust newtypes).
- Task / Run: `TaskStatus`, `LegacyMapping`, `RunOutcome`, `FailureCategory`, `FailureRecord`, `RetryPolicy`, `OutcomeVerdict`, `RetryCounters`, transition input/error types.
- Planning / commands: `TaskPlanStatus`, `TaskPlanRevisionState`, `ProjectCommand`, `Reversibility`.
- Governance / organization: `TeamRole`, `ProjectMemberRole`, `RepoAccess`, `PolicyDecision`, `WaitingReason`, `WaitingContext`.
- Proposal / analysis: `Confidence`, `RiskLevel`, `Proposal`, `Finding`, `AnalysisResult`.
- Import contracts: `EvidenceKind`, `AssigneeRole`, `Evidence`, `DraftProfile`, `MilestoneDraft`, `RequirementDraft`, `TaskDraft`, `DocumentDraft`, `RiskDraft`, `UnknownDraft`, `RepoCoverage`, `DraftCoverage`, `ProjectDraft`, `OrgChart`.
- Design / document processing: `DesignRevisionState`, `AdrStatus`, `AdrRevisionState`, `ProcessingType`, `JobStatus`, `ArtifactType`, `MappingType`.
- Visualization: `VizView`, `VizLens`, `VizNode`, `VizEdge`, `VizMeta`, `Provenance`, `VizSpec`, `SpecLimits`, `Nature`, `SourceRef`, `DerivedTrace`, `RelationDefinition`, `NodeKindDefinition`, `RelationRegistry`, validation codes/errors.

This confirms `pm-domain` is a meaningful Platform-owned model crate, but the UUID aliases and import/request/output types do not by themselves form a stable external Domain SDK. The `MilestoneId` alias and `MilestoneDraft` refer to AI-PM project milestone operations, not dev-ai-om M0–M8.

### 3.3 `kb-pc-contracts` — existing cross-service contract surface

Manifest and source modules: `crates/kb-pc-contracts`.

| Module | Contract surface | Assessment |
|---|---|---|
| `domain_ref` | Four-part `DomainRef`: target domain/type/id/revision | Existing cross-service reference contract; AI-PM cognition/Platform domain registry semantics |
| `registry` | Domain names, owning service and channel state | Governance/ownership registry; not a generic global domain registry |
| `envelope` | Event envelope | Cross-service wire contract |
| `events` | Event type/version/producer/consumer/payload catalogue | Strong contract candidate, but KB/PC/ProjC event semantics remain domain-owned |
| `ports` | KB and PC service ports | Service boundary interfaces |
| `retrieval` | Retrieval caller, plan, channel, validation, evidence, traversal and port contracts | AI-PM retrieval contract; includes authorization facts and domain-specific channel vocabulary |

This crate is already the correct place for the existing KB/PC service boundary. It should not be renamed or generalized into a universal Domain SDK without a separate architecture decision.

### 3.3.1 REST, MCP and AI orchestration models

These are additional model-bearing surfaces, but they should not be conflated with domain entities:

| Surface | Observed source footprint | Representative models / modules | Classification |
|---|---|---|---|
| REST API | 69 Rust source modules under `apps/pm-api/src` | Task transition, discovery session/finding/question/answer, cognition decision, retrieval query, Issue/Risk/Blocker request bodies; many endpoints reuse `pm-application` request/view types | Transport adapters and endpoint DTOs |
| MCP | 4 Rust modules under `crates/pm-mcp/src` | Tool argument types such as `SubmitTechnicalDesignArgs`, `TaskContextArgs`, `SubmitResultArgs`, `DiscoveryFindingInput`, `DiscoveryQuestionInput`, `DiscoveryAnswerInput`, `ReportProgressArgs` | Tool schemas / transport inputs; not domain aggregates |
| AI orchestration | 30 Rust source files under `crates/pm-ai/src` | Conversation, chat context, discovery context/orchestrator, analysis, repository, snapshot, retrieval planner, plan decomposition and writeback models | AI orchestration/context models; authoritative business writes still route through owning application domains |
| KB/PC contracts | 7 Rust source modules under `crates/kb-pc-contracts/src` | `DomainRef`, `EventEnvelope`, `EventContract`, `KbServicePort`, `PcServicePort`, `RetrievalPlan`, `RetrievalEvidence` | Existing explicit cross-service contracts, scoped to AI-PM cognition/service boundaries |

This is a module-level and representative-type inspection, not yet a complete serialized-schema comparison of every REST route, MCP tool, event payload and SDK DTO. That compatibility analysis remains open.

### 3.4 Other AI-PM layers

- `pm-ai`: model, context, conversation, discovery orchestration, retrieval planning and writeback models. These are AI application/orchestration contracts, not the authoritative domain model.
- `pm-infrastructure`: SQL-backed repositories, outbox handlers/workers, SEM adapters and Artifact gateway/publisher. These are adapters/infrastructure, not domain objects.
- `pm-api` / `pm-mcp`: REST and MCP request/response/tool schemas. These are transport contracts and must not be mistaken for domain entities.

## 4. Database and architecture evidence

- AI-PM has 62 migration files at the inspected tree baseline.
- `migrations/0001_baseline.sql` declares 128 tables across 10 initial schemas: `ai`, `core`, `delivery`, `devenv`, `discovery`, `governance`, `integration`, `kb`, `pc`, `source`.
- `migrations/0010_design_domain.sql` introduces the Design domain.
- `migrations/0025_projc_domain_bootstrap.sql` establishes the independent `projc.*` domain; its comments explicitly say PC mechanisms are reused but PC business tables/authority are not.
- `migrations/0026_projc_formal_chain.sql` adds ProjC relationship, conflict and formal-chain structures.
- `migrations/0037_projc_foreign_keys.sql` adds ProjC referential integrity constraints.
- The historical object/relationship/lifecycle registries under `docs/architecture/four-domain/` are valuable design/audit evidence, but their headers identify a 2026-11-15 baseline. They are not a substitute for current migration reconciliation.

## 4.1 Existing cognition-document baseline freshness

The current `docs/cognition/README.md`, `kb.md`, `project-cognition.md` and `product-cognition.md` still cite AI-PM source baseline `c966f7ca421691e0676ccd965f38b81b46a35fa5` (2026-12-07). The inspected `ai-pm/master` HEAD is now `3354921c992171343e7c285043942ee856327588` (2026-12-08). This makes the source anchors stale; it does not by itself prove the documented domain boundaries are wrong. Refresh those documents only after the remaining migration/lifecycle reconciliation confirms which claims still hold.

## 4.1 Migration-chain reconciliation (static source review)

All 62 migration files present at the audited AI-PM HEAD (`0001`–`0062`) were enumerated and inspected for schema creation, table creation and major table alterations. This is a static migration review; no live PostgreSQL catalog was queried.

- `0001_baseline.sql` declares 128 tables across 10 initial schemas: `ai`, `core`, `delivery`, `devenv`, `discovery`, `governance`, `integration`, `kb`, `pc`, `source`.
- Later migrations add six schemas: `design` (0010), `plan` (0011), `platform` (0012), `docproc` (0016), `viz` (0020), and `projc` (0025). The resulting static schema vocabulary is 16 schemas; this is not a live-catalog count.
- Domain-bearing additions include:
  - Design/ADR/approval/baseline: `design.*` (0010).
  - Task Plan and immutable revisions: `plan.task_plan`, `plan.task_plan_revision` (0011).
  - Document processing: `docproc.document`, `document_version`, `processing_job`, `artifact`, `source_mapping` (0016).
  - Visualization artifact/approval/render/slot: `viz.*` (0020), with Artifact Service reference integration extended in 0061.
  - Project Cognition formal domain: `projc.*` (0025–0037), including objects, documents/revisions, proposals, approvals, sources, evidence, relationships, conflicts and write operations.
  - Organization/product/team membership and AI agent registry: `core.*` (0038–0041).
  - Task revisions, dependency conditions, run-start snapshots/gates and product acceptance: `delivery.*` (0042–0045).
  - Human consultation: `governance.human_consultation` (0046).
  - Work Item registry/relations/activity/read state: `core.work_item*` (0051); Issue/Risk/Blocker entities (0052).
  - Workspace reclamation and cleanup ledgers: `delivery.workspace_reclamation*` and cleanup fencing (0054–0057).
  - External commit adoption and clarification: `integration.external_commit*` (0058).
  - SEM dispatch fields on Run and visualization Artifact Service reference (0060–0061).
  - Project lifecycle deletion state (0062).

The scan establishes the migration lineage and major table families. It does **not** yet provide a complete per-column, CHECK/trigger, FK, Rust-type and write-entry-point reconciliation for every table. The existing four-domain registry covers the older 0001–0024 baseline and is dated 2026-11-15; it must be refreshed against the current chain rather than treated as a current exhaustive register.

## 4.2 Development Milestones vs Project Milestones vs Work Items

These are three distinct concepts and must not be conflated:

1. **dev-ai-om Goal Milestone (M0–M8):** a project-development planning outcome under `DEV-GOAL-001`, documented in `docs/dev/milestones/`. M0 is a candidate milestone and remains Proposed.
2. **AI-PM Project Milestone:** a business entity in `delivery.milestone` (created in the 0001 baseline), scoped to a project and carrying `name`, `planned_at`, `status` and `revision`. `pm-domain::MilestoneId` is currently a UUID type alias; `MilestoneDraft` is an import/command payload. It is not the same object as dev-ai-om M0.
3. **AI-PM Work Item registry:** migration 0051 defines `core.work_item`, `core.work_item_relation`, `core.work_item_activity` and `core.work_item_read_state`. The registry attaches independent domain objects; it does not replace their tables or lifecycles. Migration 0052 expands supported targets to Issue/Risk/Blocker. `pm-application/src/work_item.rs` registers Task, Requirement, ADR, Issue, Risk and Blocker, maps their statuses explicitly, and keeps Timeline append-only. It is not a Task-parent/container model.

The dev-ai-om `DEV-WI-*` Markdown records are development-management references, not proof of persisted runtime Work Item rows. A DEV-WI should not be created merely to make a Goal/Milestone/Task diagram look hierarchical. For this audit, Goal → M0 → DEV-TASK-027 is sufficient; no DEV-WI is warranted unless a real cross-Task relationship/activity aggregation need emerges.

## 4.3 Relevant open-PR overlay — not part of default-branch implementation

The default-branch inventory above is intentionally separated from branch-only proposals. A targeted check of current open PRs found:

| Repository / PR | Branch HEAD | Proposed change | Audit treatment |
|---|---|---|---|
| ai-pm #36 — DM-01 Product Function | `c35191165a7923ceacaf8c2b5bff1d20437e74e2` | Documents Product Function as a long-lived Product capability object, with distinct Grouping and DAG Decomposition semantics | Design proposal only; not present on master. PR base is `07f8197b`, and comparison with current master is diverged (5 commits ahead / 97 behind). Record Product Function as a proposed/decision-track object, not implemented code. |
| ai-pm #33 — PC Markdown templates | `f1e01847962b34a195535ef2c46fede0010a81ae` | PC template assets/registry, identity prompt alignment and migration `0063_pc_markdown_templates.sql` | Branch-only proposal; no main-branch implementation evidence. Base `07f8197b`, diverged (16 ahead / 97 behind). |
| ai-pm #34 — PC template minimum implementation | `d45f88c73a358136730a2b92b559304bf47161e2` | PC templates, validation and migration `0063_pc_doc_template_keys.sql` | Separate branch-only proposal; base `07f8197b`, diverged (2 ahead / 97 behind). It overlaps #33 but uses a different migration filename and implementation approach; do not assume both are mergeable or cumulative. |
| ai-pm #52 — ADR-IDE-001 approval record | `db73533c1da7ac7ec6bb954ff347239a9033dc29` | Records approval of SDK repository boundaries and authorization limited to DEV-TASK-024/025 | Governance/SDK boundary proposal, not a new domain model; open at inspection time. |
| ai-pm #49 — SDK dependency switch | `0ee2de57cdd7f7316ba1e9534e97ab6f54a52770` | Switches AI-PM consumers to public Idevance SDK package names | SDK integration branch; does not justify shared business Domain SDK. |
| sem #36 / artifact-service #36 | SEM `2708cf7bfc09503f381e795d5b768ddf32cab98d`; Artifact `4adc89dab33e5b460d36ba7c3ea416008b4aabd2` | Rename public SDK packages to `idevance-sem-*` and `idevance-artifact-*` | Package identity changes; PR descriptions state API/runtime semantics are unchanged. Keep these tracks independent from domain extraction. |

The open PR list is a moving snapshot as of 2026-12-08. PR titles/bodies are not implementation evidence. Branches based on old baselines must be rebased/reconciled and reviewed before their proposed semantics are treated as current. In particular, DM-01's Product Function is a distinct proposed business object; it must not be silently conflated with Product, Requirement, Goal, Project Milestone or Work Item.

### 3.4.1 AI-PM integration adapters — explicit mapping, not shared domain ownership

The current `pm-infrastructure` source confirms the intended adapter pattern:

- `sem_sdk_adapter.rs` implements the application `SemExecutionPort` using the SEM SDK. It performs wire DTO conversion and SDK error classification; retry decisions remain with the AI-PM dispatch/outbox caller.
- `artifact_gateway.rs` assembles the Artifact client and signing material. Its module comment explicitly leaves business authorization to the application layer.
- `artifact_publisher.rs` implements the Visualization `ArtifactPublisher` port, constructs Artifact `Grant` values from verified AI-PM context, converts DTOs and maps errors. Artifact protocol/delegation details remain in the client SDK.

At the audited AI-PM master SHA, these adapters still import historical `cognivance-*` SDK crate names. The in-flight AI-PM #49 and SEM/Artifact #36 PRs update the public package names; that package migration does not require moving AI-PM domain types into the SDKs.

## 5. SEM inventory

Inspected SEM default branch `main` at `4c4bce7...`.

| Layer | Model families | Ownership |
|---|---|---|
| `sem-domain` | ComputerId, RunnerId, ConnectionId, DispatchOperationId, KeyVersion, ComputerStatus, RunnerStatus, KeyStatus, ChallengePurpose, EnrollmentFact, ChallengeFact, SupervisionMode, ProcessObservationKind | SEM-owned computer/Runner/session/process identity and lifecycle |
| `sem-protocol` | CanonicalAuthority, Runner request/enrollment/authentication/key-rotation DTOs, identity assertions and signed transcript fields | SEM Runner HTTP protocol |
| `sem-protocol` SDK package | PlatformRequestEnvelope, ExecutionRequest, Prompt, RunnerRequirements, release/binding/acceptance/snapshot/event/error wire types | Platform↔SEM wire contract; SDK re-exports protocol types |

SEM explicitly documents that Platform business entities such as Project, Task, Run, Lease, Generation and HIR do not live in `sem-domain`; SEM stores Platform IDs as references and owns execution-side concepts. Do not move AI-PM Task/Run or Project entities into SEM, and do not merge SEM Runner identity with Platform user/device/project identity.

## 5.1 SEM SDK public surface — protocol/client, not Platform domain

The current SEM SDK rename PR #36 branch was inspected at `2708cf7bfc09503f381e795d5b768ddf32cab98d`:
- `idevance-sem-protocol` contains canonical wire models such as `PlatformRequestEnvelope`, `ExecutionRequest`, `Prompt`, `RunnerRequirements`, release request variants, binding fences and acceptance/response envelopes.
- `idevance-sem-sdk` exposes `SemClient`, request/config/error types, protocol re-exports and signing/verifying helpers.
- The protocol crate states that these are wire-level Platform↔SEM models and that the inspected protocol baseline is still DRAFT / not ratified.
- No AI-PM Task, Requirement, Project, Product, Goal or cognition business entity is exported as a SEM-owned domain object.

This supports keeping SEM SDK as a transport/client contract. The SDK rename changes package identity, not the bounded-context ownership model.

## 6. Artifact inventory

Inspected Artifact default branch `main` at `7bcbf0c...`.

| Layer | Model families | Ownership |
|---|---|---|
| `artifact-domain` | Artifact, ArtifactType, LifecycleState, ArtifactVersion, VersionState, GenerationJob, JobState, GenerationJobAttempt, AttemptState, GeneratorDescriptor/Status, ArtifactReference, OwnerType, RelationType, Actor/ActorType, TenantScope, Action/Delegation, AuditEvent/Outcome | Artifact Service owns artifact/version/job/attempt/generator/reference lifecycle |
| `artifact-contract` | Create/update/list Artifact DTOs, version/output/reference/job request and response DTOs, readiness/generator DTOs | Artifact API contract, distinct from domain entities |
| `artifact-application` | Ports and application services for creation, worker, delegation, idempotency and operation binding | Application services, not shared domain |
| `artifact-infrastructure` | PostgreSQL/storage/delegation adapters | Infrastructure |

Artifact domain crate documentation explicitly states it contains pure domain rules and does not depend on database, HTTP or AI-PM business crates. Its `ArtifactReference` deliberately stores owner type/id as an external business reference; Artifact does not resolve the referenced AI-PM entity or infer access rights from it. AI-PM remains responsible for validating the business meaning.

### 6.1 Artifact SDK public surface — API contract/client/delegation, not AI-PM domain

The Artifact SDK rename PR #36 branch was inspected at `4adc89dab33e5b460d36ba7c3ea416008b4aabd2`:
- `idevance-artifact-client` exposes `ArtifactClient`, `DelegatingClient`, request/response and write-binding types, delegation Grant/Action/claims, signer/JWK helpers and an explicit re-export of `idevance-artifact-contract`.
- The contract crate provides API DTOs and the error envelope aligned with Artifact's OpenAPI contract.
- The client documentation explicitly states it does not depend on AI-PM or Artifact Service internal crates; it depends on the Artifact contract and public libraries.
- Artifact business-owner references remain opaque Artifact-side references; no AI-PM Requirement/Task/PC/ProjC type is imported into the client.

This is the intended boundary: the client transmits Artifact-owned contracts and delegation semantics; AI-PM retains business authorization and maps its own references at the adapter boundary.

## 7. Naming collisions that are not semantic equivalence

- `pm_domain::Finding` is a generic AI skill analysis observation; `discovery::DiscoveryFindingView` has a verification/evidence/human-decision lifecycle. Same noun, different domain contract.
- PC and ProjC each define `UpsertObjectDraft` and `ObjectUpsertReceipt` in separate modules. The shapes/mechanism are similar, but their owning domains, dictionaries, schemas, sources and confirmation authority remain separate.
- Platform `TaskStatus`, SEM `RunnerStatus`, Artifact `JobState` and Artifact `LifecycleState` are unrelated state machines.
- Artifact `OwnerType::Knowledge` and AI-PM `DomainRef`'s `knowledge_base` domain are not interchangeable: one is an Artifact-side owner category, the other is a typed cross-domain reference contract.

## 8. Evidence limits and next audit tranche

This first pass has not yet:
1. Enumerated every public struct/enum/trait across all AI-PM modules.
2. Mapped every current migration table/column/check/trigger to its Rust type and lifecycle.
3. Reconciled all REST/MCP DTOs and event payloads against the three repositories' SDK contracts.
4. Compared open PR branches against default-branch domain types.
5. Executed tests, CI or database catalog queries.

The audit must not claim final object counts or a fully complete type registry until those steps are complete. See the companion [Cross-Repository Domain Sharing Analysis](IDEVANCE-DOMAIN-OBJECT-SHARING-ANALYSIS-2026-12-08.md).

## 8. Focused audit — WorkPackage, WorkObjectEntry, Requirement and Milestone

This section was added after a targeted source read at the current AI-PM default-branch HEAD `3354921c992171343e7c285043942ee856327588` (2026-12-08). It supplements the first-pass inventory; no AI-PM source was modified and no tests were run.

### 8.1 WorkObjectEntry evidence (legacy physical table: `core.work_item`)

- `migrations/0051_pa05_work_item.sql`: registry row has `id`, `tenant_id`, `target_type`, `target_id`, optional `project_id`, `title`, normalized `status`, creator/timestamps; unique key is `(tenant_id, target_type, target_id)`.
- `migrations/0052_issue_risk_blocker.sql` expands the allowed target types from Task/Requirement/ADR to include Issue/Risk/Blocker.
- `core.work_item_relation` references registry IDs, enforces no self-edge and a unique source/target/type tuple. Allowed relation types are six generic semantics; no explicit decomposition or Milestone-contribution type exists.
- `core.work_item_activity` is append-oriented Timeline; `core.work_item_read_state` is per-principal read/notified state. Execution logs remain elsewhere.
- `crates/pm-application/src/work_item.rs` explicitly describes the registry boundary and maps independent domain statuses to cross-domain status. `ensure_work_item` is idempotent by target key; status is synchronized by domain-specific write paths.
- The registry is therefore a cross-domain registration/Activity projection, not a parent container or aggregate root.

### 8.2 Milestone evidence

- Baseline DDL: `delivery.milestone` has only identity/project/name/planned date/status/revision/tenant. The current UI read contract `ai-frontend/src/api/workspace-view.ts::Milestone` exposes id/project/name/planned_at/status/revision.
- `delivery.task.milestone_id` is nullable and references `delivery.milestone(project_id,id)`; current cardinality is zero-or-one Milestone per Task.
- `ProjectCommand::SignAcceptance` is a Milestone-level command with expected revision. `PgCommandExecutor::sign_acceptance` uses row lock + revision guard, writes `accepted` and audit atomically. It has no structured evidence payload.
- The AI orchestrator validates that the target Milestone belongs to the active project. Policy routes the acceptance command through pre-confirmation; the executor rejects non-human red-line actors. The inspected acceptance path is a protected human sign-off, not a generic Task/WorkPackage status transition.
- No complete all-consumer sweep is claimed yet; additional API/MCP/UI consumers and migration constraints remain in the overall task.

### 8.3 Requirement ownership and acceptance evidence

- Baseline Requirement row includes `created_by`/`updated_by`, not a dedicated accountable owner.
- `RequirementEntry` and `CreateRequirementRequest` do not expose an owner field. Requirement confirmation rows store `human_principal_id`; this records a specific confirmation act, not durable ownership.
- `ensure_governance_authorized` allows project Lead or an active explicit Approver grant to confirm/govern requirements. Neither role automatically becomes the Requirement Owner.
- `delivery.requirement_acceptance_criterion` already stores structured statements, verification kind, params and verdict metadata. Requirement acceptance criteria therefore have a native owner domain and should be referenced by revision rather than copied.

### 8.4 Proposed ownership split

| Concern | Authoritative owner |
|---|---|
| Requirement meaning, baseline and accountable owner | Requirement domain |
| Task execution contract, assignee, run and execution evidence | Task/Delivery execution domain |
| WorkPackage outcome, work graph and delivery coordination | WorkPackage aggregate |
| Milestone checkpoint and formal acceptance decision | Milestone domain + authorized human acceptance |
| Cross-domain registration, normalized status projection, Activity/read state | WorkObjectEntry / PA-05 |
| Detailed tool/process logs | Task Run / Execution Logs |

### 8.5 Source evidence index

- `migrations/0051_pa05_work_item.sql`, `migrations/0052_issue_risk_blocker.sql`
- `docs/architecture/smark-pm-architecture-decisions/PA-05-work-item-and-activity-feed.md`
- `crates/pm-application/src/work_item.rs`
- `migrations/0001_baseline.sql` (Requirement, RequirementAcceptanceCriterion, RequirementConfirmation, Milestone, Task)
- `crates/pm-application/src/requirement.rs`
- `crates/pm-application/src/approver.rs`
- `crates/pm-application/src/command_executor/executor.rs` (`sign_acceptance`)
- `crates/pm-domain/src/command.rs`, `crates/pm-ai/src/orchestrator.rs`
### 8.6 Open pull-request impact sweep (2026-12-08)

Open PRs were enumerated in AI-PM, SEM and Artifact Service. The following AI-PM PRs are directly relevant to the eventual WorkPackage/domain design and must be reconciled before implementation:

- [AI-PM PR #36 — Product Function as a domain object](https://github.com/Idevance/ai-pm/pull/36): branch-only domain decision, not present on master. It correctly distinguishes Product Function from Requirement, Goal, Milestone, Task and the PA-05 registry, but uses the legacy label “Work Item” for the registry concept. Before merge, align that wording to WorkObjectEntry and assess Product Function ↔ WorkPackage relationships without treating Function as a WorkPackage.
- [AI-PM PR #23 — PDO-01 continuous Planner and task-level Agent collaboration](https://github.com/Idevance/ai-pm/pull/23): proposes reusing `delivery.task`, `task_run`, `task_run_event`, `task_dependency` and `plan.task_plan(_revision)`; it explicitly rejects a duplicate Task/TaskExecution/Task DAG/Work Session model. WorkPackage must complement this plan/execution architecture, not duplicate Task or TaskPlan. The PR remains Draft and requires reconciliation against current master before adoption.
- [AI-PM PR #29 — external AI agent orchestration architecture](https://github.com/Idevance/ai-pm/pull/29): reinforces the distinction between Task, Run, Harness Session and project Conversation and rejects a duplicate Work Session store. This is compatible with WorkPackage as an outcome aggregate, provided Task/Run remain execution anchors.
- [AI-PM PR #48 — trusted-human and explicit MCP tool permissions](https://github.com/Idevance/ai-pm/pull/48): authorization changes are adjacent to Requirement Owner/Approver semantics; no WorkPackage schema decision should bypass its human-principal and tool-permission gates.

Other open AI-PM PRs #49, #52 and #53 concern public SDK naming, repository boundaries and SDK workspace consolidation; no WorkPackage entity or schema change was observed in the inspected diffs. SEM PR #36 and Artifact Service PR #36 concern public client SDK naming/contracts, not Platform business entities. The open SEM/Artifact PR inventory therefore does not currently imply shared WorkPackage domain types.

This was a title/diff-level impact sweep of open PRs, not a full independent review of every PR. Recheck branch heads and diffs immediately before any future implementation or merge.
### 8.7 REST / MCP surface evidence

Current route and tool registration was inspected at the same AI-PM master HEAD:

- WorkObjectEntry / PA-05: `apps/pm-api/src/feeds.rs` exposes `GET /v1/pm/work-items/{item_id}` (registry detail + relations + Activity) and `GET /v1/pm/work-items/{item_id}/execution-logs`, alongside My/Project/Product Feed and read-state routes. No WorkObjectEntry create/update route was found; registration is an internal side effect of domain-object write paths.
- Milestone: `apps/pm-api/src/pm_lists.rs` exposes `GET /v1/pm/milestones` as a read/list surface. Creation is available through the `CreateMilestones` project command used by import/AI proposal flows; schedule adjustment and acceptance use project commands. No dedicated Milestone resource CRUD route was observed in the inspected route module.
- Requirement: `apps/pm-api/src/pm_requirements.rs` exposes project-scoped create/list, detail, revision draft/update/submit/confirm/reject, lifecycle, source/finding traceability and acceptance-criterion routes. The create request and read entry still do not expose an accountable Requirement Owner.
- MCP: `crates/pm-mcp/src/server.rs` registers task execution, task context, discovery, evidence, document and run/lease tools. No WorkPackage or WorkObjectEntry tool is registered. `pm_get_task_context` returns Task fields plus latest linked Requirement revision and Milestone; its read query joins `delivery.task_requirement` and `delivery.milestone`, but has no WorkPackage context.
- Therefore, current external execution clients are Task-centric. A future WorkPackage should be managed by AI-PM's native application/domain command path. Consider exposing a minimal read-only WorkPackage summary in Task context where needed; do not expose WorkPackage mutation to Harness/MCP by default. That would require a separate permission and contract decision.
- Preserve `/v1/pm/work-items/{item_id}` as a compatibility route if the physical registry remains; a future clearer alias can be considered separately. Do not let the legacy route name dictate the new aggregate name.
### 8.8 Relationship and responsibility audit (source-backed, 2026-12-08)

**Requirement ↔ Task:** `delivery.task_requirement` is a revision-pinned join. `pm_write::link_task_requirement` validates same-project ownership and requires the target revision state to be `approved`; it inserts idempotently on `(task_id, revision_id)`. The current physical PK `(task_id, revision_id)` differs from the documented S02 target `(task_id, requirement_id)`; the implementation comment explicitly records this as deferred S02-I4 work. The relation is therefore strong execution-basis provenance, but is not a WorkPackage-level coverage model.

**Task dependency:** `delivery.task_dependency` is a separate directed execution graph. It enforces same-project endpoints with composite FKs, forbids self-edges, detects cycles, and serializes graph mutations/terminal transitions with a project-scoped advisory lock. It has explicit dependency conditions (`completed`, `accepted`, `deliverable_approved`) and drives downstream Task readiness. Do not reuse this edge table for WorkPackage decomposition or Milestone contribution.

**Task acceptance:** `delivery.task_acceptance_criterion` is Task-scoped and consumed by Task review. **Requirement acceptance:** `delivery.requirement_acceptance_criterion` is Requirement-scoped, with verdict and verification-kind fields; existing design notes explicitly reject repurposing Task acceptance criteria for Requirement acceptance. These are already distinct acceptance layers.

**Milestone:** `delivery.task.milestone_id` is nullable, same-project FK and at most one Milestone per Task. The current Milestone sign-off only changes `status` to `accepted` under row lock + expected-revision guard and writes audit before/after status/revision. It does not receive a structured acceptance-evidence payload. A future WorkPackage↔Milestone M:N contribution model must therefore be additive and keep the old Task field as a compatibility projection until a migration plan is approved.

**PA-05 relation table:** `core.work_item_relation` is generic, references WorkObjectEntry IDs and offers `implements`, `supports`, `affects`, `blocks`, `derived_from`, `references`. It has no revision-pinned Requirement realization, WorkPackage decomposition DAG, Task primary membership or Milestone contribution contract. It remains a discovery/navigation layer only.

**Requirement Owner search:** repository code search for `requirement_owner`, `accountable_owner`, `responsibility_assignment`, `owner_id requirement` and related terms found no first-class Requirement accountable-owner contract. Search results include Artifact Service's generic `artifact_reference.owner_type/owner_id`, but that is an external artifact association and is not Requirement responsibility. Existing Requirement creator/updater, revision confirmer, Project Owner/Lead and Approver remain distinct facts/roles. The search was repository code-search based; a final schema-wide scan of every ownership/assignment table and API contract remains required before declaring the absence exhaustive.

**Recommended V1 cardinality and semantics:**

| Relationship | Cardinality | Direction / rule |
|---|---:|---|
| WorkPackage → Requirement | M:N | WorkPackage `realizes` Requirement, pinned to an approved Requirement revision; explicit re-baseline only |
| WorkPackage → WorkPackage | M:N directed | `decomposes_into` DAG; multiple parents allowed provisionally; no cycles |
| WorkPackage → Milestone | M:N | `contributes_to`; Milestone aggregates checkpoint contributions; acceptance remains separate |
| WorkPackage → Task | 1:N primary | Each Task has at most one primary WorkPackage; legacy/unassigned Tasks remain valid |
| Task → Task | M:N directed | Existing `task_dependency` only; execution dependency graph |
| Task → Requirement | M:N revision-pinned | Existing `task_requirement` remains execution-basis traceability; not package-level coverage |

These are design recommendations, not current schema facts or migration instructions.
### 8.9 Serialized contract and execution-context evidence

- `crates/pm-domain/src/command.rs`: `ProjectCommand` is Serde tagged as `{kind, data}`. Existing Task/Requirement/Milestone commands do not include WorkPackage operations. `SignAcceptance` is explicitly red-line/irreversible.
- `crates/pm-application/src/read.rs::TaskContextRow`: serialized Task context fields are `task_id`, `title`, `status`, `revision`, optional `requirement`, optional `milestone`. Query selects one most-recent linked Requirement revision and joins the legacy `task.milestone_id`; no WorkPackage field or WorkPackage list is present.
- Important nuance: `delivery.task_requirement` permits multiple pinned revision rows per Task (physical PK `(task_id, revision_id)`), while the Task context query chooses only the latest linked revision by created_at/version. This can hide additional explicit execution-basis links. New WorkPackage context must not repeat this lossy projection; expose explicit pinned identities/revisions or a deterministic, documented singular baseline.
- `crates/pm-application/src/work_item.rs::WorkItemDetailRow` serializes the WorkObjectEntry registry fields (`id`, `tenant_id`, `target_type`, `target_id`, `title`, `status`, `project_id`, timestamps), plus `RelationViewRow` and Activity. This confirms the old REST resource is a registry contract, not a WorkPackage aggregate DTO.
- `ProjectCommand` changes, TaskContext additions and REST response additions are public serialized-contract changes even when additive. They require serde compatibility tests, API snapshot/contract tests, MCP tool schema tests and a consumer sweep. No WorkPackage event contract exists in the inspected source; do not use `task_run_event` or PA-05 Activity as a substitute for domain events.
### 8.10 Outbox and event catalog evidence

- `crates/pm-application/src/outbox.rs` defines `OutboxAppend`; events are inserted within the caller's transaction and de-duplicated by `(tenant_id, idempotency_key)`. Delivery is at-least-once, so consumers must be idempotent.
- The same module owns the runtime `CATALOG` with `event_type`, `event_version`, `has_handler`, `enabled_by_default` and producer. Unregistered events fail closed; registered events without handlers cannot be produced.
- Requirement events (`RequirementCreated`, `RequirementRevisionSubmitted`, `RequirementConfirmed`, `RequirementRevisionRejected`, `RequirementSuperseded`, `RequirementWithdrawn`, `RequirementArchived`, `RequirementBasisChanged`) are present in the catalog but disabled because no real handlers exist. This is a useful precedent for staged contract registration, not evidence that those events currently flow.
- No WorkPackage event type is registered in the current catalog. Future events must be appended transactionally with aggregate revision and idempotency key, and must not be confused with PA-05 Activity or TaskRun telemetry.

### 8.11 Outbox producer/consumer registration trace (2026-12-08)

The current master runtime catalog at `3354921c992171343e7c285043942ee856327588` contains **36 event types: 21 handled and 15 deliberately disabled**.

| Runtime family | Registered types | Current handling / producer boundary |
|---|---:|---|
| Platform Task/Delivery/Run | 5 catalog entries including 2 disabled | Active: `TaskReady`, `DeliverySubmitted`, `RunCompleted`; disabled: `ReviewCompleted`, `KnowledgeBaseWriteRequested`. Producers are guarded Task transitions/dependency unlock, delivery submission and Run completion; review emission checks `event_is_enabled`. |
| Document Processing | 2 | `DocprocJobCompleted` / `DocprocJobFailed`; both settle through `DocprocSettleHandler`. |
| Requirement | 8 | All registered with `has_handler=false`, `enabled_by_default=false`; no active producer/consumer flow. |
| Design / ADR / Baseline | 5 | All registered with `has_handler=false`, `enabled_by_default=false`; no active producer/consumer flow. |
| KB / PC / ProjC / Intake / processing | 16 | All 16 have handlers and version-1 wire contracts in `kb-pc-contracts::events::CATALOG`; includes IntakeReceived, KB analysis/signal/memory/document events, PC analysis/decision/proposal/conflict/evidence/publish events, ProjC proposal/publish events and ProcessingFailed. |

**Producer source families inspected:**
- Task readiness and dependency unlock: `command_executor` guarded state transition and `task_dependency` unlock path → `TaskReady`.
- Delivery and execution: `delivery/mod.rs` → `DeliverySubmitted`; `run_executor.rs` → `RunCompleted`.
- Document Processing: `docproc_worker.rs` → completion/failure settlement.
- Intake and routing: `intake/mod.rs` → `INTAKE_RECEIVED`; `intake/task.rs` selects the dispatch event by task type; `intake/signal.rs` → `PC_ANALYZE_REQUESTED`.
- Cognition: `pc/proposal.rs` / `pc/publish.rs`; `projc/proposal.rs` / `projc/publish.rs`; KB `memory.rs` / `document.rs`; `kb_pc_analysis.rs` and related handlers produce analysis result/signal/failure events.

**Consumer registration:** `outbox_handlers::register_all_handlers` installs TaskReady, DeliverySubmitted, RunCompleted and both Docproc handlers, then delegates to `register_kb_pc_handlers` for the 16 KB/PC/ProjC/Intake/processing handlers. Both `pm-worker` and `ai-pm-worker` use this same assembly and call `assert_catalog_consistent()`; startup fails if the actual registration set differs from all catalog entries marked handled. The shared table must not be consumed by a worker with an incomplete handler set.

**Contract and delivery mechanics:**
- Cross-service wire contract and payload-field declarations: `crates/kb-pc-contracts/src/events.rs` (16 contracts, version 1).
- Runtime production/handler enablement: `crates/pm-application/src/outbox.rs` (36 entries; unregistered or unhandled types cannot be produced).
- Append occurs in the business transaction; idempotency is tenant-scoped; delivery is at-least-once; worker retries and dead-letters; handlers must be idempotent.
- No WorkPackage event family exists. The Requirement event names are placeholders only; neither their registration nor the presence of the Requirement domain means they are flowing.

This pass enumerates producer families and the full runtime handler registration set. It does not yet complete field-by-field payload compatibility, replay and integration-test review for every event; those remain pre-implementation gates.

### 8.12 Requirement Owner — expanded code/API search result

A second repository-wide indexed search covered `requirement_owner`, `accountable_owner`, `responsibility_assignment`, `owner_principal_id`, `owner_id` and Requirement/Owner combinations. No Requirement-specific accountable-owner field, typed assignment relation or REST/MCP DTO contract was returned. Concrete `owner_principal_id` hits belong to Product, Device and Project/initialization ownership. Artifact Service `owner_type/owner_id` belongs to generic Artifact references and is not Requirement responsibility.

The inspected Requirement application/API paths continue to distinguish creator/updater and revision confirmer from Project Owner/Lead and Approver. PR #48 adds a `project_owner` red-line for Requirement revision approval, but this is confirmation authority, not Requirement accountability.

**Qualification:** indexed code search plus inspected application/API paths are not yet a literal exhaustive scan of every migration, table, trigger and assignment-like relation. Record the finding as “no first-class Requirement Owner contract found in inspected paths”; retain the schema-wide verification task before making an absolute absence claim or finalizing storage.

### 8.13 Relevant open PR branch reconciliation

Compared against current AI-PM master `3354921c992171343e7c285043942ee856327588`:

| PR | Head | Ahead / behind | Scope and current consequence |
|---|---|---:|---|
| [#23 Planner](https://github.com/Idevance/ai-pm/pull/23) | `df81405646b060a7a17acbb95d14537317e0a7a9` | 21 / 103 | Documentation only; candidate Planner architecture, substantially behind master; rebase/reconcile before merge. |
| [#29 Agent orchestration](https://github.com/Idevance/ai-pm/pull/29) | `85197ccecbc3360702590412ab6ef2f33af27c14` | 23 / 99 | Documentation only; candidate execution/session boundary, substantially behind master. |
| [#36 Product Function](https://github.com/Idevance/ai-pm/pull/36) | `c35191165a7923ceacaf8c2b5bff1d20437e74e2` | 5 / 97 | Documentation only; proposal only; update PA-05 terminology to WorkObjectEntry before merge. |
| [#48 trusted-human/MCP](https://github.com/Idevance/ai-pm/pull/48) | `312618729a42d47b5115846f6b236496263b6050` | 39 / 1 | Code/tests/docs; adds interactive-human auth gates for KB confirm/veto and red-lines Requirement approval as `project_owner`; does not implement Requirement Owner. |

PR #48 latest observed workflow run fails: Linux tests/doctests and Windows mirror-lock cannot reach the private Kellnr registry at `192.168.2.12:16444` to resolve `cognivance-artifact-client`; public-registry verification separately fails the Digua crates.io lockfile check. The logs do not isolate the specific Digua crate entry. Treat this as a dependency/registry CI blocker; do not describe PR #48 as green or merge-ready.

All four PRs remain unmerged in the observed metadata. No branch was rebased or modified in this audit.


### 8.14 Complete migration-chain scan — Requirement ownership conclusion

Current master is pinned at `3354921c992171343e7c285043942ee856327588`. Its recursive tree contains 4,258 entries and 62 SQL migrations. All 62 migrations were retrieved and searched for ownership/responsibility/assignment and Requirement/Milestone/Task structures; the baseline table definitions, relevant FK/unique constraints, and current Requirement request/read DTOs were inspected.

**Result: no first-class Requirement Owner exists in the complete current migration chain or inspected current Requirement API/application contracts.**

| Table / contract | Ownership-like fields | Meaning |
|---|---|---|
| `delivery.requirement` | `created_by`, `updated_by` | Authorship / last updater only |
| `delivery.requirement_revision` | `created_by`, legacy `approved_by` | Revision author / legacy approval attribution |
| `delivery.requirement_confirmation` | `human_principal_id`, `action`, `confirmed_at` | Human revision confirmer/rejecter |
| `delivery.requirement_acceptance_criterion` | `created_by`, `verdict_by`, `verdict_at` | Criterion author and verdict actor |
| `CreateRequirementRequest` | no owner field | Create contract has code/title/description/type/priority/markdown/basis finding IDs |
| `RequirementEntry` | no owner field | Read DTO has lifecycle/revision/timestamps, no responsibility |

The migration chain has no `requirement_responsibility`, `accountable_owner`, or generic responsibility-assignment table. Existing owner-like models are Project membership role `owner`, revocable project Approver grants, Team/Product membership role `owner` (both allow multiple owners), Device `owner_principal_id`, Task `assignee_id`, revision confirmer and PC relationship `owner_domain`. Each has different semantics and must not be repurposed as Requirement accountability.

### 8.15 Delivery model constraints confirmed by schema scan

- `delivery.milestone`: only `id/project_id/name/planned_at/status/revision/tenant_id`; no milestone acceptance criteria/evidence relation exists in the migration chain.
- `delivery.task.milestone_id`: nullable, composite same-project FK to `delivery.milestone(project_id,id)`; one Task can reference at most one Milestone.
- `delivery.task.assignee_id`: nullable execution assignee, not package owner.
- `delivery.task_requirement`: PK `(task_id,revision_id)`, composite project FKs and revision FK; execution-basis traceability, not WorkPackage coverage.
- `delivery.task_dependency`: separate Task execution graph; do not reuse for WorkPackage decomposition.
- `core.work_item` and `core.work_item_relation`: generic PA-05 registry/Activity projection; not a Delivery aggregate or typed graph with WorkPackage invariants.

The confirmed V1.0 rule that new delivery Tasks require one Primary WorkPackage cannot be enforced as an immediate non-null column because legacy rows and current Task create contracts have no package ID. Roll out additively: nullable typed relation first; deploy WorkPackage creation and all AI-PM/REST/MCP/internal producers; classify administrative tasks; then enforce the new-delivery hard gate and DB uniqueness. Historical and administrative Tasks remain unassigned.

### 8.16 Design-to-implementation constraints

1. New Delivery-owned WorkPackage aggregate and typed relation/assignment tables; never overload `core.work_item`.
2. Tenant/project composite FK anchors and auditable revisions/actors/reasons.
3. Transactionally enforced one current Accountable Owner per Requirement/WorkPackage; multi Contributor/Reviewer history retained.
4. Project-scoped serialization/locking for WorkPackage DAG cycle prevention; stable-identity deduplication for progress aggregation.
5. At most one Primary WorkPackage per Task; new delivery Task hard gate only after all producers are upgraded; historical/admin exceptions remain explicit.
6. Milestone gets revisioned acceptance criteria/evidence; preserve protected human `SignAcceptance`.
7. Derived progress read model; no manual percentage authority.

This completes the migration-chain evidence for the Requirement Owner gap. It does not authorize implementation. Remaining work is producer inventory, exact index/constraint design, Outbox replay/payload contract validation and sequenced rollout/rollback/test planning.


### 8.17 Outbox wire contract: producer coverage and payload drift

The 16-event wire catalog and 21 runtime handlers were checked against producer/consumer source. A registered handler does not guarantee a real producer:

- `PC_DECISION_SUBMITTED`: Intake producer exists; consumer is `PcDecisionSubmittedStub` and creates a placeholder proposal ref.
- `PC_CONFLICT_DETECTED` and `PC_EVIDENCE_REQUESTED`: handlers/contracts exist; no first-party business producer was found in inspected references; runtime catalog labels producer as PC stub.
- Runtime producer metadata is stale for KB Analysis Completed, KB Cognition Signal Emitted, KB Memory Approved and PC Change Proposed; current producer code is in `kb_pc_analysis.rs`, `kb_service/memory.rs`, and `pc/proposal.rs` (plus the PC Decision stub).

**Concrete wire-schema defect:** `task_id_of(event)` in the consumer layer requires `task_ref.target_id` for `kb.analysis.completed`, `pc.analysis.completed`, `pc.change_proposed`, `projc.change_proposed` and `pc.conflict.detected`. The inspected producer payloads include `task_ref`, but the corresponding `kb-pc-contracts::events::CATALOG` payload field lists omit it. Update the wire declarations before generated/external consumers rely on them.

**Generic append limitation:** `PgOutboxAppend` inserts into `integration.outbox_event` in the caller's transaction and deduplicates by tenant/idempotency key. It does not validate the payload schema or call `event_is_enabled`; producer call sites own those gates. DomainRef validation is invoked explicitly by selected KB producers, not by every append. `OutboxEvent` has no version field; DB `schema_version` defaults to 1, consistent with all current v1 contracts but not sufficient for a future versioned rollout without code changes.

Tests cover catalog size/version syntax, DomainRef validation and selected intake/KB/PC flows. A full producer payload vs declared field matrix, consumer required-field contract tests, unknown-version behavior and replay coverage remain open. WorkPackage event rollout must include those gates and must not enable a contract before both real producer and consumer exist.


## 8.18 Refreshed AI-PM source and PR comparison (2026-12-08)

This section supersedes the earlier PR ahead/behind figures in §8.13, which were calculated against the older AI-PM master `3354921c992171343e7c285043942ee856327588`.

- Refreshed AI-PM `master`: `1e85c77d75cf145838f1068f3c1850fe07261f3d`.
- PR #23: head `df81405646b060a7a17acbb95d14537317e0a7a9`, 21 ahead / 104 behind; 10 documentation-only files.
- PR #29: head `85197ccecbc3360702590412ab6ef2f33af27c14`, 23 ahead / 100 behind; 4 documentation-only files.
- PR #36: head `c35191165a7923ceacaf8c2b5bff1d20437e74e2`, 5 ahead / 98 behind; 2 documentation-only files.
- PR #48: head `312618729a42d47b5115846f6b236496263b6050`, 39 ahead / 2 behind; 9 files spanning code, tests and S03 documentation. Its latest observed check-runs have four failures and one skipped job; keep open and do not merge until registry/lockfile issues are repaired and CI is green.

All four PRs remain open and Draft. No branch was rebased or modified. See the dedicated [Outbox Contract and Delivery Readiness Audit](IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md) for the current Outbox field matrix, contract drift, handler/producer distinctions and staged WorkPackage implementation plan.
