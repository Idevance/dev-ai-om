# Project Cognition and Knowledge Bootstrap Contract — Design-01 (Draft)

- Task: [DEV-TASK-027](../dev/tasks/DEV-TASK-027-project-cognition-knowledge-bootstrap.md)
- Work Item: [DEV-WI-003](../dev/work-items/DEV-WI-003-project-cognition-knowledge-bootstrap.md)
- Status: **Revised design draft; Owner decisions D-01–D-06 confirmed 2026-12-08; overall design approval and implementation remain gated**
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

The current S01 Command Center already exposes eight InitItems: `project_basics`, `project_goal`, `repository_access`, `code_analysis`, `project_cognition`, `baseline`, `dev_environment` and `human_actions`. Preserve these keys and their existing meanings. In particular:

- `project_cognition` currently describes Discovery sessions/findings; it is **not** PC or ProjC.
- `code_analysis` currently derives from `integration.repo_import`; it is **not** the repository-snapshot → KB/ProjC intake chain.
- `repository_access` with zero repositories currently derives to `not_started`; `code_analysis` with zero repositories derives to `not_applicable`. Preserve these established meanings.

Any new cognition observability is additive and optional; it must not change the current three required items (`project_basics`, `project_goal`, `human_actions`) or the `completion = not_determinable` contract. Because per-Repository detail and PC/KB maturity cannot be represented safely by the current `InitItem` shape, expose them through a separate, independently degradable Command Center block, tentatively `cognition_knowledge_summary`. Keep the existing six blocks unchanged; make the new frontend block optional during rollout. Do not add per-Repository records as fake InitItems.

| Proposed optional item / projection | Authoritative source | Derivation rule |
|---|---|---|
| `product_cognition_identity` | PC Profile/Vision singleton identities, revisions and published versions | Both skeletons exist → identity baseline completed, with detail explicitly saying content/release maturity is not implied; missing/partial → blocked or undetermined according to evidence |
| `repository_access` (existing item) | Project-repository bindings and repository status | Preserve current S01 derivation. Zero bindings remains `not_started`, not an inferred no-repository decision |
| `repository_cognition` (new optional per-Repository projection) | Repository observed HEAD, user-selected commit, intake/report, ProjC proposal/publication and evidence | Derive separately per Repository; no Repository is `not_applicable` only when scope is explicitly excluded; otherwise remain undetermined/not-started |
| `kb_source_curation` (optional, only if the product establishes a source-curation intent) | KB source, Document/Revision and Memory lifecycle | No source is not a failure; absent source-intent evidence remains undetermined and creates no placeholder |
| Legacy cognition | Legacy runs/items/knowledge and active route state | Keep outside initialization completion. Surface only as compatibility context or a risk/action when relevant; never count it as PC/ProjC/KB progress |

The S01 status vocabulary is **seven-state**: `not_started`, `in_progress`, `waiting_for_human`, `completed`, `blocked`, `not_applicable`, `undetermined`. The `waiting_for_human` state is essential: a new observed Repository HEAD awaiting the user's adoption decision, or a pending cognition Proposal, must not be flattened into `in_progress` or `blocked`.

Do not infer a durable "no Repository required" decision from an empty binding table. The current implementation does not expose a distinct persisted Repository-scope decision in the audited read model. Until a source for that decision is identified or explicitly designed, empty binding means discovery is not started/undetermined; it does not mean Owner-declared `not_applicable`.

The current `InitItem` wire shape is `key/title/status/required/source_state/detail`. Preserve it unchanged. The new `cognition_knowledge_summary` block carries detailed read-only domain state: PC Profile/Vision identity maturity; per-Repository ProjC observed/selected/analysis anchors and lifecycle; and source-backed KB Document/Revision and Memory lifecycle. Each block retains `status/as_of/error/data` availability semantics and tenant/project-scoped queries. Use existing `human_action_summary` and `risk_summary` blocks for actionable links and risk detail. Do not claim InitItem already carries source IDs, permission metadata or action links.

Important: the overall Project must not receive a misleading binary `initialized` flag. Initialization is a set of domain-specific states with conditional applicability. A project with no code repository may be fully valid.

Status semantics must reuse the existing S01 seven-state vocabulary, including `waiting_for_human`:
- `not_started`: applicable and not yet begun (zero Repository bindings currently use this for `repository_access`);
- `in_progress`: the system is actively processing an authorized workflow;
- `waiting_for_human`: the next required action is genuinely owned by a human (for example, adopting a newly observed Repository commit or deciding a Proposal);
- `completed`: this specific item's outcome is satisfied, not the whole Project or cognition domain;
- `blocked`: an external prerequisite or failure prevents progress and there is no currently actionable human approval to perform;
- `not_applicable`: authoritative scope evidence explicitly excludes the capability;
- `undetermined`: applicability or required source intent has not been established.

Keep the existing S01 three-item `required_items` set and its `not_determinable` overall completion result unless a separately approved Project-type/initialization-requirement contract changes them.

Do not infer `not_applicable` solely from an empty table.

### 3.3 Phase C — Repository onboarding and ProjC

Each Repository is an independent technical-evidence stream.

1. Bind Repository to Project after project-scoped authorization.
2. Verify the remote and capture the exact **observed** HEAD.
3. Preserve the distinction between observed remote HEAD and the user's **selected/confirmed analysis commit** (`selected_commit`). Existing analysis code prefers `selected_commit ?? head_commit_sha`; a newly observed commit is not automatically the accepted project baseline.
4. A newly observed HEAD that requires adoption must surface as `waiting_for_human` and use the existing repository-version confirmation flow. Only analyze against the effective accepted anchor defined by the current Repository contract.
5. **Source mismatch to resolve:** current `verify_repository` also auto-submits an intake when observed HEAD advances, before it consults `selected_commit`. The target contract above requires the accepted/selected anchor. Implementation must reconcile this behavior so an unadopted observed HEAD is not silently analyzed; do not preserve the current auto-submit behavior merely because it exists.
6. Submit the snapshot-intake operation pinned to that exact effective commit, then create source/evidence and candidate KB Document/Revision and ProjC objects through the existing analysis path.
7. Keep generated objects as drafts/candidates.
8. Create a ProjC Proposal through the existing governed path.
9. Publish only after the existing human approval/publication gate succeeds.

Per-Repository state derivation:

| Condition | ProjC state | Required behavior |
|---|---|---|
| No Repository binding | `not_applicable` if scope explicitly excludes repositories; otherwise repository discovery remains undetermined/not_started | Do not create empty technical objects |
| Bound, not verified | `not_started` or `in_progress` according to active verify operation | Do not analyze without a verified commit anchor |
| Verified, no snapshot intake | `blocked` if a durable submission failure exists; otherwise `not_started` / queued | Preserve observed and selected commit separately; expose an explicit retry only when the failed operation is identifiable |
| Snapshot/analysis in progress | `in_progress` | Derive from accepted intake/report state; preserve existing verify/confirm/manual-analysis idempotency key families |
| Draft candidates without a submitted Proposal | `in_progress` only while analysis is still running; otherwise show the actual draft state without claiming publication | A draft is not a formal cognition publication |
| Pending Proposal requiring a human decision | `waiting_for_human` | Do not report formal cognition as published |
| Published against the current selected/confirmed analysis anchor | `completed` for that Repository's accepted analyzed snapshot | Preserve publication and provenance |
| Observed HEAD advances but has not been selected/confirmed | `waiting_for_human` on Repository adoption; keep the prior selected-commit cognition as the current accepted baseline | Do not silently analyze/publish against an unadopted commit |
| Selected/confirmed analysis anchor advances beyond published analysis commit | stale/refresh-needed; `in_progress` only after a refresh is actually accepted | Keep prior publication historical; never silently rewrite it |

A Project with multiple Repositories is complete only at the per-Repository level for the selected scope. One Repository's publication cannot certify another Repository.

### 3.4 Verify-to-intake failure and recovery

Current audit found a recoverability/observability gap: Repository verification may be retained even when snapshot-intake submission fails, with the failure logged. The target contract must make this state visible and safely retryable.

Required contract:

- Verification success and analysis-intake acceptance are distinct facts.
- The exact verified commit SHA must be persisted/retained as the retry anchor.
- An intake submission failure must produce a durable, queryable failure/blocked state. The current implementation only emits a warning after the Repository verification transaction commits. The current-source re-audit identifies the existing append-only `governance.audit_log.after_data` as a candidate failure locator: write a separate failure audit event containing the exact Repository ID, commit SHA, idempotency key and bounded/sanitized error category; on retry acceptance, append a matching resolution event. The Repository-local audit helper currently omits `after_data`, so a payload-bearing helper and schema/trigger/authorization verification are required. This is a reuse candidate, not yet proven implementation.
- The current outbox is downstream of successful intake acceptance; it cannot by itself record a failure that occurs before an intake row/task is accepted.
- The current verify path submits only when observed HEAD differs from the previously stored HEAD. Re-running verify at the same HEAD therefore does **not** reliably retry a failed submission, despite the function comment suggesting it does. A retry must be an explicit operation that can re-submit the same failed Repository/commit.
- Retry identity must preserve existing key semantics rather than assume a new `Repository + commit + mode` key: verify uses `repo_verify:{repository}:{commit}`; confirmation uses `repo_confirm:{repository}:{commit}`; manual analysis uses `repo_analyze:{repository}:{commit}:{trigger_token}`. Mode and incremental anchor are carried in the intake source payload, not currently part of these key formats.
- A retry must reuse the same logical submission identity for the failed pre-acceptance attempt, while a deliberate new manual analysis remains a new trigger. The design must define how a failed attempt is durably located and resumed without duplicating accepted intakes. The proposed retry route resolves the exact failed commit from the unmatched audit event and resubmits with the original `repo_verify:{repository}:{commit}` key. If a matching `repo_confirm` intake already exists, treat the commit as accepted rather than creating a duplicate. If the audit append itself fails (for example, PostgreSQL is unavailable), do not claim durable failure capture; preserve a separately safe retry path for the current selected/confirmed anchor after recovery. Guaranteed capture during database outage would require an external durable mechanism and separate approval.
- Retrying an old commit must not overwrite or masquerade as analysis of a newer verified HEAD.
- A successful retry must transition the read model from blocked to queued/in-progress.
- The retry command must not be implemented as "call verify again" unless the current same-HEAD guard is changed or an explicit retry path bypasses that guard safely.
- Failures must be scoped to the Repository and tenant; no cross-project retry.
- No retry may bypass the existing analysis-open-report guard or formal human publication gate.

Implementation design should first inspect existing outbox, operation-ledger, report, audit and idempotency mechanisms. Prefer reusing an existing durable mechanism if its semantics fit. The audit-log approach above is the current no-migration candidate, but must be verified against the implementation checkout. Add a new persisted operation record only if a documented gap remains and an explicit schema design is approved. Do not choose a table shape in this contract.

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
| Repository verification | Repository ID + observed remote HEAD / verification operation | Retain observed HEAD independently from the user-selected analysis baseline and downstream intake |
| Verify-triggered intake | Existing `repo_verify:{repository}:{commit}` | Same-key replay; proposed failure locator is append-only `governance.audit_log.after_data`; explicit retry replays the exact commit and original key |
| Confirm-triggered intake | Existing `repo_confirm:{repository}:{commit}` | Same-key replay; preserve separate confirmation semantics |
| Manual analysis | Existing `repo_analyze:{repository}:{commit}:{trigger_token}` | Explicit trigger token deduplicates a user retry/double-submit; new trigger is a deliberate new analysis; mode is payload metadata today |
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

## 10. Owner decisions (confirmed 2026-12-08)

The Owner confirmed the following handling for DEV-TASK-028. The design remains a draft overall; these decisions do not by themselves approve every implementation detail.

| ID | Decision | Confirmed handling | Why approval was needed |
|---|---|---|---|
| D-01 | Product-wide PC vs current project-scoped PC | **Confirmed:** keep current project-scoped behavior; defer shared product authority | Changes ownership and cross-project governance |
| D-02 | Whether R10AUD should bind a Repository | **Confirmed:** do not bind automatically; let Project Owner decide | The project may be an audit/management project with no codebase |
| D-03 | Whether Requirements/Tasks should be curated into KB | **Confirmed:** do not bulk-copy; curate only selected durable source material through a separate explicit curation action | Avoid duplicate authority and unclear ownership |
| D-04 | Legacy cognition write route policy | **Confirmed:** preserve compatibility reads/writes; no new dual-write; deprecation remains a separate decision | Route is active although current audited DB has zero Legacy rows |
| D-05 | Whether KB Document/Memory Team-shared ownership gap is in this feature | **Confirmed:** keep out of bootstrap scope; track separately | It is a broader KB ownership model change |
| D-06 | Whether a durable intake operation record is needed | **Confirmed:** first reuse and validate existing persistence (audit log is the current candidate); if insufficient, submit a separate migration design for approval before implementation | Requires migration and recovery semantics |

No additional product decision is implied beyond the six confirmations above. The precise audit-log reuse behavior and any schema fallback remain subject to technical validation and the existing approval gate.

## 11. Implementation gates

Source implementation under the active DEV-TASK-028 may begin only after:

- The revised Design-01 / Validation-01 and independent review content are accepted and present on the documentation base (PR #28 and stacked PR #29 handled in order, or equivalent Owner-approved integration).
- The implementation checkout is re-audited against its exact HEAD and applied migration state.
- The no-migration audit-log retry design is validated against the implementation checkout, including audit schema, trigger/RLS and write authorization; if insufficient, a focused schema/operation proposal receives separate Owner approval before any migration work.
- Read-model derivation is mapped to actual PC/ProjC/KB source records and tested for tenant/project isolation.
- The current Verify auto-intake behavior is reconciled with the human selected/confirmed commit contract.
- Independent review has no unresolved P0/P1 finding.

The six Owner decisions D-01–D-06 are already confirmed and are not reopened by these technical gates. This draft itself does not authorize source edits, migrations or runtime writes.
