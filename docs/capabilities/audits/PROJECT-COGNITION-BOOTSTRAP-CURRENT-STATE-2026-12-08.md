# Project Cognition Bootstrap — Current-State Audit

- Observation date: 2026-12-08
- Status: **Discovery complete; target contract not yet approved**
- Implementation repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Inspected source baseline: [`3354921c992171343e7c285043942ee856327588`](https://github.com/Idevance/ai-pm/commit/3354921c992171343e7c285043942ee856327588)
- Documentation repository: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om)
- Scope: Project creation/bootstrap and its existing PC, ProjC and KB initialization behavior
- Method: read-only inspection of current source, migration, service modules, tests and the current dev-ai-om cognition baseline. No source changes, database access, runtime test execution or CI run was performed.

## 1. Executive conclusion

AI-PM already initializes part of Product Cognition during project creation, but does not yet provide a complete, explicit Project Cognition + Knowledge Base bootstrap contract.

| Domain | Current observed behavior | Conclusion |
|---|---|---|
| PC — Product Cognition | Project bootstrap creates `product_profile` and `product_vision` singleton identity skeletons in the same transaction as the project. | Existing behavior; retain and clarify its project-scoped semantics. |
| ProjC — Project Cognition | Independent `projc.*` domain and formal proposal/approval/publication chain exist. The object dictionary contains `repository`, `tech_stack`, `repository_module`. Repository analysis is the evidenced candidate-generation path. | No evidence that project creation itself initializes ProjC objects or a ProjC bootstrap record. |
| KB — Knowledge Base | KB Document / Document Revision / Memory services and publication/review paths exist. Current Document and Memory records are project-bound. | No evidence of a dedicated KB-space root or a project-create hook that initializes KB content. Do not invent empty Documents or Memories. |
| Legacy project knowledge | `ai.project_knowledge` remains an active read/write path for project cognition/context. | Must be reconciled with the ProjC target; do not silently dual-write, bulk-copy or delete it. |

**Recommendation:** extend the existing Project Bootstrap orchestration only after defining the cross-domain contract. Do not create duplicate domain tables or move existing cognition data as part of the bootstrap feature.

## 2. Source evidence

### 2.1 Project bootstrap and PC

Source: [`crates/pm-application/src/bootstrap.rs`](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-application/src/bootstrap.rs)

The `bootstrap_inner` transaction currently:
1. Resolves the customer and inserts `core.project`.
2. Creates project owner/membership and AI project configuration.
3. Binds project skills and AI roles.
4. Calls `pc::ensure_product_singletons_in(...)` before committing the same transaction.

The source comment explicitly identifies these as PC Profile / Vision singleton skeletons in `identity` state, without revisions or version members. This is consistent with the `pc_proposal.rs` integration-test contract, which asserts project creation creates the two singleton identities and that the operation is re-entrant.

Important qualification: these are **project-scoped PC identities**, not proof of a product-wide shared PC catalog. The current cognition documentation records that the audited PC schema requires `project_id` and that product-wide PC authority across multiple projects remains a separate architecture decision.

### 2.2 Project Cognition

Sources:
- [ProjC migration 0025](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/migrations/0025_projc_domain_bootstrap.sql)
- [ProjC application module](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-application/src/projc/mod.rs)
- [ProjC formal-chain integration tests](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-application/tests/projc_formal_chain.rs)

The domain is separate from PC and has its own object, revision, proposal, approval, publication, evidence and relationship mechanisms. Its initial object dictionary is technical: `repository`, `tech_stack`, and `repository_module`. Its formal chain is governed and project-scoped.

The production create route is `POST /v1/pm/projects` in [`apps/pm-api/src/pm_lists.rs`](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/apps/pm-api/src/pm_lists.rs). It calls `bootstrap_project_owned` or `bootstrap_project_for_customer_owned`, which both enter `bootstrap_inner`. That transaction calls the PC singleton initializer but has no ProjC initialization call. The ProjC formal-chain test constructs project fixtures and exercises ProjC services; it is not evidence of ProjC initialization during the production project-create flow.

Do not create fabricated repository or technology objects when no repository has been connected or inspected. The correct bootstrap boundary may be a pending discovery state, with candidate ProjC facts created only after repository evidence exists. This is a design recommendation to validate, not an approved implementation contract.

### 2.3 Knowledge Base

Sources:
- [KB document confirmation service](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-application/src/kb_service/document.rs)
- [KB service API router](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/apps/pm-api/src/kb_memory_api.rs)
- [KB cognition baseline](../../cognition/kb.md)

KB already has a governed Document Revision publication path and a separate Memory proposal/review lifecycle. The prior current-state audit records that Document publication triggers indexing/notification but does not automatically create a Memory proposal. The KB model also records a target/implementation mismatch: Document and Memory still require a single `project_id` despite the Team-shared target.

The inspected project bootstrap does not call KB document or memory services and does not establish a dedicated KB-space root. Therefore:
- Do not create empty Memory records just to make a Project appear initialized.
- Do not treat an index, retrieval projection or blank placeholder as authoritative knowledge.
- Initialize only the project-scoped KB access/association capability that the approved model actually supports.
- Create a Document only when there is a real source/body and a defined owner/revision lifecycle.

### 2.4 Legacy cognition coexistence

The current source audit records `ai.project_knowledge` as still actively read and written by the legacy project-cognition/context flow, including `GET /v1/pm/projects/{project_id}/cognition/knowledge`, the CognitionPage UI and AI context injection. The API decision route currently calls `require_human_decision_context` before a confirm/reject action; the confirmed item is still inserted into `ai.project_knowledge` by `repo_cognition.rs`. This is a human-gated legacy knowledge path, but it does not publish a ProjC cognition version or become PC/ProjC formal authority. The ProjC domain is not a reason to silently remove that path.

The bootstrap work must explicitly determine:
- Which existing user-visible workflows still depend on `ai.project_knowledge`.
- Whether and how legacy records map to ProjC object identities/revisions/evidence.
- Whether the replacement path is already implemented or remains design-only.
- How context retrieval avoids duplicate or contradictory injection during any transition.

No migration, backfill, dual-write or deletion is authorized by this audit.

## 3. Target responsibilities

The following responsibilities are the recommended target, subject to architecture review:

- **PC:** product semantics and product decisions. Preserve the existing Profile/Vision bootstrap behavior unless the product-wide ownership decision changes it.
- **ProjC:** facts about this project's repositories, technology stack and repository modules. Populate from inspected repository evidence, not guesses or project-name inference.
- **KB:** source-backed documents and reusable knowledge with their own revisions and human confirmation. It is not a bucket for PC/ProjC objects or all project-management records.
- **Project / Goal / Requirement / Design / ADR / Task:** remain their own authoritative business domains. Cognition may reference them; it must not absorb their identity or lifecycle.

## 4. Proposed bootstrap contract to validate

1. Project creation remains atomic for core project identity, membership, AI configuration and existing PC Profile/Vision identity skeletons.
2. ProjC bootstrap is evidence-aware and may initially be empty/pending when no repository is connected. It must not fabricate repository facts.
3. KB bootstrap does not manufacture blank documents or memories. It establishes only the project-scoped access/association path supported by the current KB model.
4. Existing project Goal and other source documents are ingested only through explicit source, revision and authority rules; draft/candidate content remains non-authoritative until the relevant human gate.
5. All initialization operations are idempotent and tenant/project isolated.
6. Failure semantics are explicit: either all required core initialization commits atomically, or optional asynchronous cognition discovery is represented as a recoverable initialization item with retry/evidence. Do not leave ambiguous partial state.
7. AI may analyze and prepare candidates; it cannot approve or publish PC, ProjC or KB formal content.
8. Product-wide PC sharing, Team-wide KB Document/Memory ownership and legacy `ai.project_knowledge` retirement remain separate decisions/gaps, not implicit consequences of this feature.

## 5. Open decisions for the design task

- Is ProjC's initial state represented by a bootstrap/session record, or simply by absence of formal objects plus an initialization item in the existing project read model?
- Should repository binding trigger ProjC discovery automatically, and what is the idempotency key / source-commit pin?
- Which exact project-creation inputs become KB Documents (for example, a confirmed Project Goal), and which remain Project/Requirement domain objects linked by reference?
- Does PC Profile/Vision remain project-scoped for now, or is a product-level PC ownership model required before any cross-project linking?
- What is the migration/reconciliation strategy for `ai.project_knowledge` and the existing cognition UI/context injection path?
- Which existing initialization status/read model should display ProjC/KB progress without inventing a new status entity?

## 6. Validation required before implementation

- Trace every production Project create route to the exact bootstrap function and transaction boundary.
- Trace repository binding/import/discovery to ProjC candidate creation and evidence pinning.
- Trace KB document ingestion, revision publication, indexing and Memory proposal/review separately.
- Inspect current main-branch migrations and tests for tenant/project isolation, idempotency, retries and failure rollback.
- Reconcile legacy `ai.project_knowledge` callers and ensure no accidental dual authority.
- Add end-to-end tests for: project without repository; project with one or multiple repositories; retry after partial/async discovery; cross-project access denial; human confirmation/publication; no duplicate initialization.

## 7. Evidence limitations

- This is a read-only source inspection, not a runtime/database audit.
- Source files and tests were inspected at the exact commit linked above. The combined GitHub commit-status query returned no status entries; this report does not claim CI passed.
- No project was created in a live environment during this audit.
- This report does not approve a new schema, migration, product-wide PC model, KB ownership change, legacy data migration or implementation.

## 8. Next step

See [DEV-TASK-027 — Define Project Cognition and Knowledge Bootstrap Contract](../../dev/tasks/DEV-TASK-027-project-cognition-knowledge-bootstrap.md). The task is active for discovery/analysis/design only. A separate implementation Task and explicit authorization will be required after the target contract and open decisions are reviewed.


## 9. Additional production call-graph evidence

The route-level trace was extended after the initial report:

- Project creation: `POST /v1/pm/projects` → `create_project_handler` in `apps/pm-api/src/pm_lists.rs` → `bootstrap_project_owned` / `bootstrap_project_for_customer_owned` → `bootstrap_inner`. The project, owner membership, AI configuration, skill bindings, AI roles and PC Profile/Vision skeletons are created in the bootstrap transaction. The optional project description is written after bootstrap returns; its write result is currently ignored by the handler.
- ProjC production derivation: repository snapshot analysis in `crates/pm-infrastructure/src/kb_pc_analysis.rs` registers a KB-document source in PC and ProjC, upserts evidence-backed `repository` / `tech_stack` / `repository_module` drafts, and the `kb_pc_handlers.rs` consumer calls `projc::propose_from_analysis`. Approved ProjC proposals are published through the analysis-report close path. This is a repository-analysis-triggered path, not a Project-create hook.
- Legacy project cognition: `POST /v1/pm/projects/{project_id}/cognition/runs` creates `ai.cognition_run` / `ai.cognition_item` candidates from structured project/repository facts. The human decision route requires `require_human_decision_context`; confirmation writes `ai.project_knowledge`. The knowledge endpoint, CognitionPage and AI context injection continue to read that legacy store. This path is not a ProjC publish operation.
- KB: document ingest and publication are separate KB service paths. The KB document publication consumer indexes the published revision; the existing audit does not find a document-published → Memory-proposal creation step. A repository-analysis document may serve as evidence input to ProjC, but that does not make the KB document itself a ProjC object.

Additional source references:
- [Project create route](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/apps/pm-api/src/pm_lists.rs)
- [Repository cognition analysis](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-infrastructure/src/kb_pc_analysis.rs)
- [Analysis event handler / ProjC proposal creation](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-infrastructure/src/kb_pc_handlers.rs)
- [Legacy project cognition REST route](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/apps/pm-api/src/pm_cognition.rs)
- [Legacy project cognition repository](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-infrastructure/src/repo_cognition.rs)
- [Legacy knowledge injection tests](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-application/tests/ai_context_injection.rs)

These findings refine, rather than reverse, the initial conclusion: PC is partially bootstrapped; ProjC is derived after repository analysis; KB uses separate source/document/memory lifecycles; and the legacy project-knowledge path remains live with a human decision gate but without ProjC formal publication semantics.


## 10. Repository binding and ProjC trigger clarification

The repository lifecycle adds an important qualification to the bootstrap gap:

- `POST /v1/pm/projects/{project_id}/repositories` creates/binds a repository record; it does not itself create ProjC cognition.
- `POST /v1/pm/repositories/{repository_id}/verify` verifies the remote. When verification succeeds and the observed HEAD has advanced relative to the previous stored HEAD, it submits a full repository-snapshot intake. The verify result is retained even if intake submission fails (the failure is logged); this is a recoverable gap the target workflow must expose.
- `POST /v1/pm/repositories/{repository_id}/analyze` is a manual analysis trigger. It requires a verified repository and a usable selected/observed commit anchor, supports full/incremental mode and idempotency keys, and rejects while an open analysis report exists.
- The snapshot intake is consumed by the KB/PC analysis handlers. For `repository_snapshot`, KB Document/Revision draft content is created from the pinned repository snapshot; a cognition signal then drives ProjC derivation and a pending human-governed proposal. The ProjC facts therefore arise from a real repository snapshot and commit anchor, not from the Project create request.
- The cold-start `POST /v1/pm/projects/{project_id}/imports` flow is a separate workflow. Existing audit evidence says it creates Requirements/Tasks/Milestones and proposals through its own import pipeline; it must not be assumed to populate ProjC.

Source references:
- [Repository routes](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/apps/pm-api/src/pm_repositories.rs)
- [Repository verification and manual analysis services](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-application/src/repository/repo.rs)
- [Cold-start import routes](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/apps/pm-api/src/pm_imports.rs)
- [KB/ProjC analysis handlers](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-infrastructure/src/kb_pc_handlers.rs)

This confirms that a project with no repository can legitimately have no ProjC technical objects yet. The missing product capability is not “create empty ProjC rows”; it is to make the initialization state, repository-evidence trigger, failure/retry and completion/read-model behavior explicit and observable.


## 11. Existing Project reconciliation (important for the current portfolio)

The user request covers existing Projects as well as future Project creation. The implementation has a useful, explicit PC backfill primitive:

- `pc::ensure_product_singletons(pool, project_id, actor)` is documented in `crates/pm-application/src/pc/object.rs` as the independent-transaction entry for **existing-project skeleton backfill**.
- It delegates to the same `ensure_product_singletons_in` used by Project creation, is re-entrant, uses `ON CONFLICT DO NOTHING`, and returns the number of newly created identities.
- This means a missing PC Profile/Vision identity pair can be repaired without creating duplicate identities. It does not fill their content or publish a PC version; those remain governed cognition work.
- The audit did not find evidence of a public bulk-backfill API or a portfolio-wide reconciliation job. Any operational caller must enforce tenant/project visibility and the correct trusted-human/authorization boundary; the service helper itself is not proof of an externally safe endpoint.

Recommended existing-Project reconciliation, subject to design review:

| Existing Project condition | Action |
|---|---|
| PC Profile/Vision skeletons already exist | Preserve; do not recreate or rewrite |
| PC skeleton missing | Use the existing idempotent helper under an explicitly authorized, project-scoped operation |
| Repository bound, verified and already analyzed at current commit | Preserve existing KB/ProjC revisions; verify evidence and proposal/publication state |
| Repository bound but never analyzed / ProjC evidence stale | Verify the repository and trigger snapshot analysis using the current commit anchor; do not synthesize facts from repository metadata alone |
| Repository not verified or no usable commit anchor | Keep ProjC technical cognition pending/unknown; request verification rather than fabricating facts |
| KB Documents exist | Preserve their revisions and publication state; do not duplicate them |
| No source-backed KB content exists | Do not create blank Memory or placeholder Document rows; identify real source documents that should be ingested |
| Legacy `ai.project_knowledge` exists | Preserve reads/history during transition; reconcile mapping and authority before any migration or retirement |

For multiple repositories, reconciliation must operate per repository and pin each snapshot to its own verified commit. Project-level ProjC publication and cross-repository relationship completeness must be checked separately; one repository's analysis does not certify the whole Project.

This audit cannot enumerate the user's live AI-PM Projects or their current database rows because no runtime/database access was performed. The follow-on design/validation must provide a read-only inventory first, then a dry-run reconciliation plan, before any backfill writes are authorized.

Source: [idempotent existing-project PC singleton helper](https://github.com/Idevance/ai-pm/blob/3354921c992171343e7c285043942ee856327588/crates/pm-application/src/pc/object.rs).


## 12. Scope note: documentation repository vs runtime Project

`Idevance/dev-ai-om` is the independent AI-PM product-definition and development-governance repository. Its presence in the development-management registry does not prove that a matching runtime `core.project` exists in an AI-PM deployment. Do not include it in a runtime Project backfill set unless the read-only runtime inventory confirms the corresponding Project identity and repository binding.
