# Project Cognition and Knowledge Bootstrap Contract — Design-01 (Draft)

- Task: [DEV-TASK-027](../dev/tasks/DEV-TASK-027-project-cognition-knowledge-bootstrap.md)
- Work Item: [DEV-WI-003](../dev/work-items/DEV-WI-003-project-cognition-knowledge-bootstrap.md)
- Status: **Design draft; not Owner-approved; implementation not authorized**
- Date: 2026-12-08
- Inputs:
  - [Current-state source audit](../capabilities/audits/PROJECT-COGNITION-BOOTSTRAP-CURRENT-STATE-2026-12-08.md)
  - [AUDIT-00 runtime inventory](../dev/reports/DEV-TASK-027-existing-project-inventory-2026-12-08.md)
  - AI-PM source baseline: `3354921c992171343e7c285043942ee856327588`
  - Runtime inventory environment: local Docker `ai-pm-uiux-r1-0`, PostgreSQL 16.16, database `aipm`, runtime commit `7fc02cc7`, migrations through 0059

## 1. Executive decision proposal

Project Bootstrap should establish a valid Project identity and make domain-specific initialization progress observable. It must **not** manufacture product facts, repository facts, documents, memories or published cognition merely to make a Project appear initialized.

The target is a **federated, source-driven bootstrap**:

1. Project creation remains the authoritative Project lifecycle operation.
2. PC Profile/Vision identity skeletons remain part of the existing Project creation transaction.
3. ProjC is derived independently for each bound Repository, only from verified and commit-pinned repository evidence.
4. KB content is created only from real, owned sources through the existing Document/Revision and Memory governance paths.
5. Project initialization status is a read model over authoritative domain state, not a second cognition database or a new generic Workspace entity.
6. Legacy `ai.project_knowledge` remains a separately governed compatibility domain until an explicit transition decision; no silent dual-write or automatic migration.

This is a target contract proposal. It does not authorize source/schema changes, runtime writes, publication, or changes to legacy endpoints.

## 2. Domain authority and non-duplication

| Domain | Owns | Does not own |
|---|---|---|
| Project (`core.project`) | Project identity, tenant/customer/owner, lifecycle | Product semantics, technical repository facts, KB document body |
| PC (`pc.*`) | Product profile, vision, capabilities, features, product rules and product decisions | Repository inventory or project execution state |
| ProjC (`projc.*`) | Repository, technology stack and repository-module cognition with evidence | Product feature semantics or authoritative requirements |
| KB (`kb.*`) | Source provenance, Documents/Revisions, curated Memories and references | Requirements, Tasks, ADRs or PC/ProjC object ownership |
| Requirement / Design / ADR / Task | Their existing business/engineering identity and lifecycle | Duplicate KB copies as a competing authority |
| Legacy cognition (`ai.project_knowledge`) | Existing compatibility/history until transition | New PC/ProjC formal publication authority |

Rules:

- Requirements remain Requirements, with their own human owner and lifecycle. They may be referenced/indexed as sources; they are not automatically copied into KB Documents.
- A KB Document is created only when a durable document body, source identity, owner and revision lifecycle are intentionally established.
- A ProjC `repository_module` is not a PC `feature_module`; connect them only through an explicit typed relation.
- PC's current project-scoped schema must not be described as product-wide shared cognition. Product-wide authority is a separate unresolved architecture decision.
- Current KB Document/Memory project binding must not be described as Team-shared multi-project ownership; that remains an implementation gap against the recorded target.

## 3. Bootstrap lifecycle

### 3.1 Phase A — Project creation (synchronous, transactional)

Keep the current transaction boundary:

1. Validate tenant/customer and caller authorization.
2. Create `core.project`, owner membership and required project configuration.
3. Ensure PC `product_profile` and `product_vision` identity skeletons through the existing idempotent singleton helper.
4. Commit as one transaction.

Invariants:

- A Project must not commit without the two required PC identities if the current product contract continues to require them.
- A failed PC singleton insert rolls back Project creation; no half-created Project.
- Repeated ensure calls do not duplicate identities.
- Skeleton creation does not create revisions, proposals, evidence or published versions.
- Project creation does not create ProjC objects, KB Documents, Memories or a fake Repository.

The existing implementation already follows this pattern at the audited source baseline. Preserve it unless a separate architecture review identifies a concrete defect.

### 3.2 Phase B — Post-create initialization read model

Expose initialization as a derived view assembled from existing authoritative records. Reuse the S01 Command Center / InitItem conventions; do not add a persisted generic `project_initialization` entity solely to store duplicate statuses.

Each item must include at least:

- stable item key and display label;
- current status;
- concise reason / next action;
- source domain and source record references;
- last observed time / relevant source revision or commit;
- whether an action is available and the required permission;
- explicit distinction between `not_applicable`, `not_started`, `blocked` and `undetermined`.

The initial item set should be capability-oriented, not a four-KPI dashboard:

| Init item | Derived from | Initial state after Project create |
|---|---|---|
| PC baseline | PC Profile/Vision identities and published revisions | `completed` for identity baseline when both skeletons exist; content maturity is a separate fact |
| Repository discovery | Project-repository bindings and user intent | `undetermined` until the Project's repository scope is known; `not_started` when connection is intended but not yet done; `not_applicable` only after an explicit no-repository decision |
| ProjC per Repository | Repository verification, analysis anchor, ProjC evidence/revisions/publications | Derived independently per Repository; no Repository means `not_applicable` for technical ProjC generation |
| KB source curation | Source associations, Documents/Revisions and Memory lifecycle | `undetermined` until KB/source need is known; no source is not a failure and must not trigger placeholder creation |
| Legacy cognition | Legacy runs/items/knowledge and active route state | Report separately as legacy compatibility state; do not mix with PC/ProjC completion |

Important: the overall Project must not receive a misleading binary `initialized` flag. Initialization is a set of domain-specific states with conditional applicability. A project with no code repository may be fully valid.

Status semantics must reuse the existing S01 InitItem status vocabulary:
- `not_started`: applicable and not yet begun;
- `in_progress`: an authorized workflow is running;
- `completed`: the specific item’s stated outcome is satisfied, not necessarily the whole domain;
- `blocked`: a required step failed or awaits a specific intervention;
- `not_applicable`: Owner/project scope explicitly excludes the capability;
- `undetermined`: applicability or required source intent has not yet been established.

Do not infer `not_applicable` solely from an empty table.

### 3.3 Phase C — Repository onboarding and ProjC

Each Repository is an independent technical-evidence stream.

1. Bind Repository to Project after project-scoped authorization.
2. Verify the remote and capture the exact observed HEAD.
3. If HEAD advances, create or enqueue a snapshot-intake operation pinned to that commit.
4. Create source/evidence and candidate KB Document/Revision and ProjC objects through the existing analysis path.
5. Keep generated objects as drafts/candidates.
6. Create a ProjC Proposal through the existing governed path.
7. Publish only after the existing human approval/publication gate succeeds.

Per-Repository state derivation:

| Condition | ProjC state | Required behavior |
|---|---|---|
| No Repository binding | `not_applicable` if scope explicitly excludes repositories; otherwise repository discovery remains undetermined/not_started | Do not create empty technical objects |
| Bound, not verified | `not_started` or `in_progress` according to active verify operation | Do not analyze without a verified commit anchor |
| Verified, no snapshot intake | `blocked` if intake failed; otherwise `not_started` / queued | Preserve verified HEAD and expose next action |
| Snapshot/analysis in progress | `in_progress` | Idempotent operation per Repository + commit + mode |
| Draft candidates / pending Proposal | `in_progress` (awaiting human decision) | Do not report formal cognition as published |
| Published against current verified commit | `completed` for that Repository's current analyzed snapshot | Preserve publication and provenance |
| Verified HEAD advances beyond published analysis commit | `blocked` or stale/refresh-needed presentation | Keep prior publication as historical; never silently rewrite it |

A Project with multiple Repositories is complete only at the per-Repository level for the selected scope. One Repository's publication cannot certify another Repository.

### 3.4 Verify-to-intake failure and recovery

Current audit found a recoverability/observability gap: Repository verification may be retained even when snapshot-intake submission fails, with the failure logged. The target contract must make this state visible and safely retryable.

Required contract:

- Verification success and analysis-intake acceptance are distinct facts.
- The exact verified commit SHA must be persisted/retained as the retry anchor.
- An intake failure must produce a durable, queryable failure/blocked state; a log line alone is insufficient.
- Retry must be idempotent for the same Repository, commit SHA and analysis mode.
- Retrying an old commit must not overwrite or masquerade as analysis of a newer verified HEAD.
- A successful retry must transition the read model from blocked to queued/in-progress.
- Failures must be scoped to the Repository and tenant; no cross-project retry.
- No retry may bypass the existing analysis-open-report guard or formal human publication gate.

Implementation design should first inspect existing outbox, operation-ledger, report and idempotency mechanisms. Prefer reusing an existing durable mechanism if its semantics fit. Add a new persisted operation record only if a documented gap remains and an explicit schema design is approved. Do not choose a table shape in this contract.

### 3.5 Phase D — KB source curation

KB is source-driven and optional by Project need.

- Do not create an empty KB root, Document, Revision or Memory as a Project-creation side effect.
- Do not duplicate every Requirement, Task or ADR into KB by default.
- A user may intentionally curate a stable source into a KB Document when body, provenance, owner and revision lifecycle are clear.
- Repository snapshot Documents created by the current analysis pipeline remain tied to their pinned snapshot and governed Document Revision lifecycle.
- Document publication does not imply Memory creation.
- Memory must use its separate proposal/review/confirmation lifecycle and preserve provenance.
- Search indexes, PageIndex, embeddings and retrieval projections are derived and rebuildable; they are not initialization authority.
- Current KB retrieval limitations must not be hidden by marking KB as initialized merely because a Document exists.

## 4. Legacy cognition transition boundary

AUDIT-00 found zero Legacy rows in the one inspected development/acceptance database, but source routes and consumers remain active. Zero data in one environment does not prove zero data elsewhere.

Target contract:

1. No new Project Bootstrap code writes to `ai.project_knowledge`.
2. No automatic dual-write between Legacy and ProjC/PC/KB.
3. No bulk migration or deletion under DEV-TASK-027.
4. Existing Legacy reads remain unchanged until a separately reviewed compatibility plan exists.
5. Any new ProjC authoring uses the ProjC proposal/approval/publication chain; it must not write Legacy records as a shadow copy.
6. Before changing or disabling the Legacy cognition-run route, inventory all deployments and data, define API/UI compatibility, and obtain an explicit Owner decision.
7. Context assembly must not inject the same fact from Legacy and ProjC twice. If a future read-unification layer is designed, it must preserve source domain, authority, freshness and deduplication evidence.

**Owner decision remains open:** should the legacy cognition-run write path be disabled/deprecated after a transition window, or retained as an explicitly separate legacy capability? This design does not choose on the Owner's behalf.

## 5. Idempotency, transaction and retry rules

| Operation | Idempotency identity | Atomicity / retry rule |
|---|---|---|
| Project + PC skeleton creation | Project create idempotency key where supported; singleton uniqueness by Project + object type/key | Same DB transaction; all-or-nothing |
| PC skeleton ensure for an existing Project | Project ID + required singleton key | Existing `ON CONFLICT DO NOTHING` helper; caller must authorize exact Project/tenant |
| Repository bind | Project ID + canonical Repository identity | Unique binding; repeated bind returns existing binding or explicit conflict |
| Repository verification | Repository ID + observed remote HEAD / verification operation | Retain verification result independently from downstream intake |
| Snapshot intake | Repository ID + commit SHA + analysis mode | One accepted logical intake per key; retries return/reuse operation result |
| ProjC candidate generation | Repository ID + commit SHA + analysis run | Candidate generation must not mutate a published revision |
| Proposal / publication | Existing Proposal / Approval / Publication identities and CAS/version rules | Human-gated; duplicate submission must not duplicate publication |
| KB Document revision | Document ID + source revision/content identity | Existing immutable revision and confirmation semantics |
| Memory review | Memory/revision ID + expected version/CAS | Existing review gate and concurrency control |

All application/service operations must verify:
- authenticated principal;
- active tenant membership;
- project access;
- repository-to-project binding;
- domain-specific permission;
- trusted-human context for human-only decisions.

A Project ID supplied by the client is never sufficient authorization.

## 6. Failure semantics

- Project creation transaction failure: no Project and no PC skeletons committed.
- Existing Project missing one/both PC identities: read model reports missing; only a separate authorized repair action may call the idempotent ensure helper.
- Repository verify failure: repository remains unverified/unreachable according to actual result; no analysis.
- Verify succeeds but intake fails: verified HEAD remains visible; analysis item is blocked with durable failure reason and retry action.
- Analysis fails: retain failure evidence and permit safe retry under operation idempotency; do not publish partial candidates.
- Proposal rejected: retain rejection/audit history; do not auto-regenerate or republish without a new governed action.
- KB confirmation/publication rejected: retain draft and review result; do not mark KB published.
- Tenant/project authorization failure: deny without revealing another tenant's resource existence.
- Unknown or contradictory source state: report `undetermined` / `needs_manual_review`; never repair by inference.

## 7. Existing Project reconciliation

AUDIT-00 found one Project in one local development/acceptance database: R10AUD, PC skeleton-only, no Repository, no ProjC, no KB source and no Legacy rows. This is a valid early-stage state, not a repair target.

Portfolio reconciliation policy:

1. Inventory each target runtime independently; never infer runtime Projects from GitHub repositories.
2. Preserve all valid PC/ProjC/KB revisions, proposals, approvals and publications.
3. Missing PC skeletons may be classified for a future project-scoped authorized ensure operation.
4. ProjC refresh is per Repository and only from a verified, commit-pinned snapshot.
5. KB reconciliation is source-driven; no blank placeholders.
6. Legacy data is preserved until an explicit migration/compatibility plan is approved.
7. Produce dry-run output before any writes; apply changes only under a separate implementation/operation Task and explicit Owner authorization.

R10AUD must not be automatically bound to a code Repository or seeded with KB content. Whether it should have a Repository and whether its Requirements/Tasks should become KB sources are business decisions for its Owner.

## 8. Observability and UI contract

Reuse S01 Command Center / InitItem read-model patterns:

- First screen emphasizes items requiring human attention, active work and risks.
- Initialization details are visible while useful, then may collapse when settled.
- Each status explains why it has that value and links to the authoritative source object.
- Per-Repository ProjC status is nested under its Repository, not aggregated into a misleading Project-wide green state.
- A pending human Proposal is an action-required item, not completed cognition.
- A failed verify-to-intake handoff is a visible risk with a retry/resolve action.
- No generic Workspace label or new universal status object is introduced.
- No status tile may claim PC/ProjC/KB complete based only on identity row counts.

## 9. API and application boundary proposal

No route names are mandated by this design. Preserve the current domain service ownership.

| Capability | Boundary |
|---|---|
| Project creation | Existing PM Project create application service; PC skeleton ensure remains inside transaction |
| Initialization overview | Read-only Command Center / project initialization read model composed from Project, PC, Repository, ProjC and KB queries |
| PC missing-skeleton repair | Explicit project-scoped application command; human/admin authorization; no bulk public endpoint by default |
| Repository onboarding | Existing Project Repository bind/verify APIs |
| Intake retry | Explicit repository/commit-scoped retry command with project/tenant authorization and idempotency |
| ProjC approval/publication | Existing ProjC governance services and trusted-human gate |
| KB Document/Memory | Existing KB services and human confirmation/review routes |
| Legacy cognition | Separate compatibility API until Owner-approved transition |

The read model must not mutate data or trigger analysis. Commands must be explicit, permission-checked and auditable.

## 10. Open Owner decisions

| ID | Decision | Recommendation | Why approval is needed |
|---|---|---|---|
| D-01 | Product-wide PC vs current project-scoped PC | Keep current project-scoped behavior for this Task; defer shared product authority | Changes ownership and cross-project governance |
| D-02 | Whether R10AUD should bind a Repository | Do not bind automatically; let Project Owner decide | The project may be an audit/management project with no codebase |
| D-03 | Whether Requirements/Tasks should be curated into KB | Do not bulk-copy; curate only selected durable source material | Avoid duplicate authority and unclear ownership |
| D-04 | Legacy cognition write route policy | No new bootstrap dual-write; separately decide deprecation vs isolated retention | Route is active although current audited DB has zero Legacy rows |
| D-05 | Whether KB Document/Memory Team-shared ownership gap is in this feature | Keep out of bootstrap scope; track separately | It is a broader KB ownership model change |
| D-06 | Whether a durable intake operation record is needed | Reuse existing outbox/operation mechanisms if sufficient; otherwise design separately | Requires migration and recovery semantics |

No decision above is silently approved by this draft.

## 11. Implementation gates

A follow-on implementation Task may be proposed only after:

- Owner accepts the bootstrap contract and resolves or explicitly defers D-01–D-06.
- Current ai-pm default branch and migrations are re-audited; runtime commit/migration drift is not treated as code truth.
- A specific source/schema design exists for durable verify-to-intake failure/retry if existing infrastructure is insufficient.
- Read-model derivation is mapped to actual S01 InitItem sources and tested for tenant isolation.
- Legacy route policy is explicit enough to avoid accidental new data accumulation or dual authority.
- Independent review has no unresolved P0/P1 finding.

Implementation remains unauthorized by this document.
