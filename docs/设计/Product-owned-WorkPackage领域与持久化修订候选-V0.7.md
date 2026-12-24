# Product-owned WorkPackage 领域与持久化修订候选 V0.7

- Date: 2026-12-24
- Status: **DRAFT / NEEDS REVISION — INDEPENDENT REVIEW COMPLETED; NOT OWNER-ACCEPTED**
- Supersedes: V0.6 as current candidate; V0.1–V0.6 remain historical artifacts.
- Parent: [DEV-TASK-140](../开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Remediation: [V0.6 independent review report](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.6.md), verdict NEEDS REVISION.
- Governance baseline before this candidate: dev-ai-om/main `a61d74d29869f1ed66d9925756cb679709f86e1b`.
- Implementation baseline rechecked: Idevance/ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Authorization: documentation-only candidate and read-only source audit. No implementation or executable schema changes are authorized.

## 1. Owner-confirmed principles — unchanged

1. WorkPackage belongs to Product and is a durable Product-level outcome aggregate.
2. One WorkPackage may organize Tasks with different Project execution contexts.
3. A Project may exist independently without Product association; Product–Project remains N:M.
4. Task has exactly one business Owner: Project or Product; this is not User, Assignee or Delivery Owner.
5. Exactly one of `owner_project_id` and `owner_product_id` is non-null.
6. Existing `project_id` is optional Project execution context. Product-owned Task may have no Project context and remains Product-owned after binding.
7. Product-native Task may be created, managed and assigned before Project binding.
8. `task_product` is the explicit Task→Product beneficiary relation, distinct from Task ownership and WorkPackage membership.
9. Keep 1.0 Alpha simple; no generic shared-execution graph and no duplicate Task lifecycle.

Everything below is a technical candidate recommendation, not an additional Owner business decision or approved DDL. If a recommendation changes a business rule, it is returned to Owner for decision.

## 2. V0.5 review disposition

| Finding | V0.6 candidate response |
|---|---|
| M-01 Unbound Task lifecycle remains Project-bound | Define owner-scoped Task application context, transition transaction, owner audit/activity/registry and bind operation; no fabricated Project |
| M-02 Formal Product Acceptance authority | Explicitly preserve human Product Member-only formal decision; Agent evidence is not acceptance |
| M-03 Effective Product set is conceptual | Define one resolver, transaction boundary, deterministic lock order, participant-set revalidation and immutable Run snapshot |
| M-04 Base Task target persistence absent | Add base `delivery.task` target model, XOR/tenant-safe FK/index and execution binding provenance |
| m-01 Direct Task PATCH may bypass acceptance | PATCH cannot transition to Completed; all completion paths route through the one transition boundary |
| m-02 Historical `task_product` semantic conversion | Preserve every legacy row as beneficiary; never infer Task Owner from it |

No finding is declared closed by the candidate author. The reviewer must independently verify the design and source coverage.

## 3. One Task lifecycle, two owner contexts

### 3.1 Application contract

There remains exactly one Task state machine and one authoritative transition application service. Its context is owner-aware:

- `TaskOwnerContext::Project { owner_project_id }`
- `TaskOwnerContext::Product { owner_product_id }`

This is a conceptual application contract, not a requirement to introduce these exact Rust type names.

The transition service resolves the Task by tenant + stable Task ID, loads the owner tuple and optional execution Project, checks the caller against the owner scope, applies the existing domain state-machine validation, executes the applicable gates, updates the Task, appends audit/activity and updates the WorkObject registry in one database transaction.

The Task's owner is authoritative for ordinary CRUD, assignment, transition authorization, audit ownership and Product/Project execution listings. `project_id` is execution context only; it must not be used as a substitute for business Owner.

### 3.2 Transition policy before Project binding

| Operation | Product-owned, unbound Task |
|---|---|
| Create / read / edit title, description, goal, constraints, deliverables | Allowed under owner Product authority |
| Assign / change Assignee | Allowed under owner Product authority and existing Assignee eligibility rules |
| Edit Task contract / acceptance criteria | Allowed through the same Task revision mechanism; criteria storage must support owner scope without requiring Project |
| Draft / planned / in-progress / waiting / blocked transitions | Allowed only where the existing state machine permits; owner-scope transition service required |
| Ready | Prohibited until bound to an Execution Project; typed `execution_project_required` precondition |
| Claim / Run / retry / scheduler dispatch / Project dependency edge | Prohibited until bound |
| Product Acceptance | Allowed, human Product Member-only |
| Completed | Allowed only when the unified completion gate passes; must not require a Project |
| Project-only artifacts (TaskPlan, Project Run, Project repository/baseline) | Prohibited until bound |

This does not invent a second status model. It makes the existing Task state machine operate on an owner-scoped aggregate even when no execution Project exists. If a particular existing transition has a domain precondition that cannot be met without execution context, that transition remains unavailable until binding; it must not be silently weakened.

### 3.3 Single transition transaction

The one authoritative transition transaction is:

1. Resolve tenant and Task by stable Task ID; lock Task row `FOR UPDATE`.
2. Verify exactly one Owner and load optional Execution Project / pinned Product–Project link.
3. Authorize the actor against the Owner scope. Project execution authority is additionally required only for operations touching Project execution context/artifacts.
4. Validate expected Task revision and the existing domain state-machine edge.
5. For `Ready`: require non-null Execution Project, valid binding, existing Project prerequisites and existing TR3 / acceptance-evidence gates.
6. For `Completed`: invoke the canonical Product Acceptance gate (§4) in the same transaction, regardless of whether transition came from command, REST, MCP, internal service or UI.
7. Persist status + revision, audit, owner-scoped WorkObject activity and registry synchronization in the same transaction.
8. Commit once; any gate/audit/activity/registry failure rolls back the transition.

The current command path `apply_task_transition` already gates Completed with `task_products::acceptance_gate`, but it obtains a Project graph lock, selects by `project_id`, and wires Project audit/Work Item activity. The V0.6 design requires replacing that Project assumption with owner-aware context while retaining Project graph serialization for bound Tasks where dependency unlock semantics apply.

### 3.4 Direct PATCH and bypass prevention

The direct Task update endpoint is not a second completion implementation.

- PATCH may edit ordinary fields and perform only transitions explicitly supported by the shared transition application service.
- PATCH requesting `status=Completed` must call the same shared completion boundary or be rejected with a typed instruction to use the transition command. It must never issue a direct status UPDATE to Completed.
- PATCH may not bypass Product Acceptance, expected-revision checks, audit, WorkObject registry or owner authorization.
- All other status-changing entry points (command execution, MCP, REST, intake, scheduler, internal services and tests) must call the same application boundary.
- A source-path census and negative tests are required before C-1 can close.

### 3.5 Binding to an Execution Project

A Product-owned Task remains Product-owned after binding.

- Binding is a dedicated application command, not an arbitrary Task PATCH.
- The target Project must have an active Product–Project association for the Owner Product. Store the exact association row ID as binding provenance.
- Binding requires Owner Product write authority and target Project execution authority.
- Binding must serialize with association withdrawal and recheck the exact association row is active before commit.
- Binding adds execution context; it does not alter Owner, Assignee, WorkPackage membership or historical Product Acceptance.
- Before first Run, correcting a binding is a dedicated audited operation with an explicit compatibility rule. After first Run, rebind is prohibited in Alpha.
- Project-owned Task Alpha rule remains `owner_project_id = project_id`.

## 4. Product Run Gate and formal Product Acceptance

### 4.1 Canonical effective Product set

For Task T, one tenant-scoped resolver returns a deduplicated ordered set of participants with reason:

- Product-owned Task: intrinsic Owner Product (`owner`) plus every active explicit `task_product` beneficiary (`beneficiary`).
- Project-owned Task: active explicit `task_product` beneficiaries only.
- No Product is inferred from `project_id`, Project–Product association, WorkPackage membership or legacy beneficiary rows.
- An explicit beneficiary row duplicating the Owner Product is rejected as redundant.
- Owner Product participation cannot be withdrawn while it remains Task Owner.

All Run Gate, Task Product Acceptance write/read, completion gate and Product execution projections consume this same resolver. No synthetic `task_product` Owner row is created.

### 4.2 Run Gate

At Run claim, every effective Product is locked and checked in deterministic Product-ID order. Product status is read from authoritative `core.product.status`; suspended/archived blocks, other statuses follow the existing policy. The snapshot records participant reason, Product ID, status, decision and checked time for every participant.

- Unbound Product Task: Run denied by typed `execution_project_required`; no Project snapshot is fabricated.
- Bound Product Task: Product Gate plus existing Project prerequisites apply.
- Project-owned Task: existing Project prerequisites plus its explicit beneficiary Product Gate apply.
- Product status snapshot is historical evidence, not a second status authority.

### 4.3 Formal Product Acceptance is human-only

This candidate explicitly preserves the existing formal rule:

- A formal Task Product Acceptance decision must be made by a real human principal who is an effective member of the target Product.
- An Agent, AI-PM, DevAgent or Service may gather evidence, prepare an evaluation, recommend a result or initiate a workflow, but cannot be recorded as the human accepting actor and cannot substitute for the Product Member's decision.
- The persisted `source` value (including any existing `platform_flow` workflow origin) describes how the decision was initiated; it does not weaken the human principal and Product membership guard.
- `accepted_by` must identify the verified human principal. It cannot be supplied as an arbitrary identity by the caller.
- Owner Product acceptance does not require a synthetic `task_product` row. The authorization check resolves Owner Product participation directly.
- Beneficiary Product acceptance requires the explicit active beneficiary relationship.
- Rejected decisions remain immutable history; a later approved decision may satisfy the latest-decision gate.

This preserves current DR-PA-06 / PA-06-05 policy. Any change to human-only authority requires a separate explicit Owner decision.

### 4.4 Acceptance storage and completion

Target acceptance identity is tenant + stable Task ID + Product ID, with optional execution Project provenance. Each record stores decision, participant reason at decision time, verified human actor, source/workflow origin, Task revision reference where available, evidence reference, note and timestamp. Records are append-only.

The Task can become Completed only if every Product in the effective set has a latest approved acceptance. A Task with an empty effective Product set follows the existing no-Product acceptance behavior. The completion gate and status write are one transaction.

Binding does not reset or re-key acceptance. Adding a beneficiary after completion is rejected unless the Task is explicitly reopened; the new beneficiary must then accept before re-completion. Beneficiary withdrawal removes it from the current required set only after its transaction commits; history remains immutable. Withdrawal and completion must serialize.

### 4.5 Locking and concurrency protocol

Candidate lock order for Task/Product operations:

1. If a bound Task operation changes dependency graph state, acquire its Project graph transaction lock first.
2. Lock the Task row.
3. Resolve effective Product participant IDs under the same transaction.
4. Lock all participant Product rows in ascending Product UUID order.
5. Lock/read relevant acceptance rows in stable `(product_id, created_at, id)` order.
6. Write beneficiary/acceptance/status/snapshot/audit/activity rows and commit.

For an unbound Product Task, step 1 is absent; the first lock is the Task row.

Rules:
- Beneficiary add/withdraw locks Task first, then the union of old and proposed participant Product rows in ascending order; it cannot lock Product then Task.
- Acceptance append locks Task, verifies participant membership, locks target Product and then appends the immutable decision.
- Completion locks Task and every effective Product before evaluating latest decisions; participant-set resolution and completion occur in one transaction.
- Run claim retains the existing outer Project → Run → Task ordering, then locks effective Product rows in ascending order. It must not acquire a Project graph lock after Task/Product locks.
- Product lifecycle writes lock Product rows only and must not then acquire Task/Project graph locks.
- Any code path that violates this lock order is prohibited.

This defines the Task/Product participant protocol. Product–Project link withdrawal versus binding and WorkPackage projection locks remain under C-3 until a full repository-wide lock census verifies the global order.

## 5. Base Task persistence target

The following is a logical target contract, not executable DDL.

### 5.1 Task identity and Owner

`delivery.task` retains stable tenant-scoped Task identity and adds:

- `owner_project_id NULL`
- `owner_product_id NULL`
- `project_id NULL` — optional Execution Project
- `execution_product_project_link_id NULL` — exact Product–Project association provenance for a bound Product-owned Task
- existing Task fields, revision, status and immutable Task code

Database constraints:
1. Exactly one of `owner_project_id` / `owner_product_id` is non-null.
2. Both Owner references are tenant-safe composite FKs to their tenant-scoped Project/Product targets.
3. `project_id` is a tenant-safe nullable FK to the Execution Project.
4. Project-owned Alpha Task requires `owner_project_id = project_id`.
5. Product-owned unbound Task requires `project_id IS NULL` and no execution-link provenance.
6. Product-owned bound Task requires `project_id IS NOT NULL`, `execution_product_project_link_id IS NOT NULL`, and that exact association row joins the Owner Product to the Execution Project.
7. A Product-owned Task cannot bind to a Project using a different Product's association.
8. Task Owner is immutable in Alpha; binding never changes Owner.

The exact composite FK and CHECK implementation must account for the existing Product–Project soft-withdrawal model. Historical binding provenance must remain valid after withdrawal; active status is checked at bind time, not encoded as a cascading historical FK condition.

### 5.2 Indexes and Task code

- Task identity remains stable and tenant-scoped.
- Owner-scoped list indexes cover tenant + owner Project/Product + status/update time.
- Execution indexes cover tenant + nullable execution Project + status/queue fields.
- Product binding lookup indexes cover tenant + Owner Product + execution Project + pinned link ID.
- Existing Task code values are immutable and preserved exactly through migration.
- New Product-native Task code uniqueness is scoped by tenant + Owner Product, not by nullable Project.
- Project-owned Task code uniqueness remains tenant + Owner Project.
- A human-readable Product prefix is only a candidate display convention; it is not part of the Owner business rule and requires separate API/UI naming review.
- No Task code is generated by relying on NULL Project uniqueness semantics.

### 5.3 Existing child records

Every Task child table/API that currently assumes Project must be classified:

- **Owner-scoped:** Task contract, acceptance criteria/revisions, Task Product Acceptance, audit, activity, WorkObject registry.
- **Execution-scoped:** TaskPlan membership, dependency edges, Run/claim/dispatch, execution attempts, Project repository/baseline references.
- **Source-provenance scoped:** references to Requirements, Milestones, evidence or Project artifacts created under a Project.

An unbound Task may use owner-scoped records only. Execution-scoped records are unavailable until binding. Source-provenance records must identify their source scope explicitly and authorize that source independently. The exact full table census is still open under C-1; this classification is not a claim that every current child object has been inspected.

## 6. Owner-scoped audit, activity and WorkObject registry

For an unbound Product-owned Task:

- Audit records are tenant + Task + owner Product scoped; `project_id` is nullable provenance, never fabricated.
- Timeline/activity records identify Task and owner Product. The optional Project field remains null until binding.
- WorkObject registry registration is by stable Task identity and owner scope. It must not require a Project merely to register the Task.
- On binding, new events include the Execution Project and pinned association provenance; old events remain unchanged.
- Project execution views may project bound Product-owned Tasks through the explicit Product–Project binding. Product views list all Owner Product Tasks, including unbound and multi-Project Tasks.
- Activity/registry consumers must not infer Owner from a non-null Project or from `task_product`.
- Audit/activity/registry writes are in the same transaction as the state/acceptance change where they represent that change. Failure rolls back the transition.
- Project-owned Task behavior remains Project-scoped.

This is a target contract. Exact audit schema, event payload compatibility, registry keys, all write entry points and read projections require C-1/C-2 evidence.

## 7. WorkPackage Product-root model

V0.5's Product-root WorkPackage aggregate and 22-object mapping are retained as the candidate baseline, subject to independent verification:

- Root key: tenant + Product + stable WorkPackage ID; Product-scoped code uniqueness.
- WorkPackage may contain Tasks from multiple execution Projects.
- Product-owned Task membership requires Task Owner Product = WorkPackage Product; no synthetic beneficiary row.
- Project-owned Task membership requires an explicit active `task_product` beneficiary and active Product–Project association.
- At most one Primary WorkPackage per Task globally.
- Source Project and exact Product–Project link row are provenance, not aggregate ownership.
- Requirement/Milestone remain Project-owned source aggregates.
- Milestone SignAcceptance remains a separate Project-scoped human signing boundary.
- Preserve 22 identified WP-related objects and add `task_product_acceptance` as a separate direct compatibility dependency; preserve migration 0074 changes.
- Product WP API routes authorize the Product aggregate and independently authorize each Project source object. Product membership is not blanket Project artifact access.

The detailed per-object mapping from V0.5 remains proposed, not accepted. C-1, C-2 and C-5 remain open.

## 8. Task dependency Alpha boundary

- Task dependency edges require both Tasks to have the same non-null Execution Project.
- Unbound Product-owned Task cannot have a Task dependency edge.
- Existing Project-local graph lock, cycle detection, dependency reads and Run snapshots remain Project-local.
- WorkPackage membership/decomposition is not a Task dependency and does not imply execution order.
- Cross-Project dependencies require a separate future global graph/locking/snapshot design; not part of Alpha.

## 9. Historical `task_product` conversion

The Owner-confirmed target semantics are beneficiary-only. Existing migration 0044 and application consumers historically use `task_product` as Product service affiliation / Run Gate / acceptance participation. Therefore:

1. Every existing active or withdrawn `task_product` row is preserved as an explicit beneficiary relation with its original Task, Product, Project provenance, withdrawal state and timestamps.
2. No historical `task_product` row is promoted into `owner_product_id`.
3. No Product owner is inferred from current Project–Product association, current Task Project, WorkPackage membership or beneficiary rows.
4. Project-owned Task Owner may be backfilled only from immutable creation provenance proving the Project owner.
5. Product-owned Task Owner is backfilled only from authoritative owner provenance. Ambiguous rows remain unresolved/quarantined pending explicit disposition.
6. Existing Run snapshots and acceptance history remain immutable; new resolver behavior is versioned/cut over only after parity evidence.
7. Historical service-affiliation semantics are not silently discarded. Read models that need historical service context must retain it as beneficiary provenance or an explicit historical event.

This no-guess migration rule is mandatory in the candidate; exact backfill queries and counts remain unapproved.

## 10. API and endpoint contract

Candidate route families:

| Capability | Route family | Owner/authorization rule |
|---|---|---|
| Product Task CRUD/list | `/v1/pm/products/{product_id}/tasks` | Tenant + Owner Product predicate |
| Project Task CRUD/list | Existing Project routes | Tenant + Owner Project predicate |
| Product Task bind | `/v1/pm/tasks/{task_id}/execution-project` | Owner Product write + exact active link + Project execution authority |
| Task transition | Existing transition route/command | Shared owner-aware transition boundary |
| Task Product Acceptance | `/v1/pm/tasks/{task_id}/product-acceptances` | Task owner authority + target Product member authority + human-only actor |
| Product WorkPackage collection | `/v1/pm/products/{product_id}/work-packages` | Product aggregate authority |
| WorkPackage aggregate | `/v1/pm/work-packages/{work_package_id}` | Resolve Product owner then authorize aggregate |
| WorkPackage evidence | Under WorkPackage resource | Product WP authority + source-specific evidence authorization |

Product membership does not automatically authorize unrelated Project repositories, baselines, Project TaskPlan, Project audit or arbitrary Project artifacts. IV-ACCESS-001 is applied only to the associated Product context and only through the resource predicates defined by that policy. Team-wide TrustedHuman remains a separate policy input. Tenant isolation, fail-closed behavior and non-disclosing semantics are mandatory.

## 11. Expand/contract blueprint — still not approved

Before implementation, a separate physical migration plan must include:

1. Full Task create/update/transition/acceptance/run/API/MCP/intake/scheduler path inventory.
2. Additive Owner fields, nullable execution Project and pinned association provenance.
3. Tenant-safe composite FKs, XOR/check constraints and owner/execution indexes.
4. Legacy Task code preservation plus owner-scoped new code allocation.
5. Dual-write/read compatibility with no fabricated Project IDs.
6. Historical Task Owner backfill only from immutable provenance; ambiguous rows quarantined.
7. Historical `task_product` preservation as beneficiary; no Owner inference.
8. Acceptance history migration preserving human actor/source/evidence/time and optional Project provenance.
9. Product-root WorkPackage migration for all identified 22 objects, plus 0045 acceptance dependency and 0074 Milestone acceptance changes.
10. Checksums, parity, idempotency, authorization negative tests, observability, rollback and delayed destructive contraction.

No executable migration order, backfill predicate, DDL or rollout schedule is approved here.

## 12. Inherited conditions — OPEN

- **C-1 Inventory:** all Task creation paths, direct PATCH, command/MCP/intake/scheduler/internal transition paths, child tables, audit/activity/registry and all WP consumers need exhaustive census.
- **C-2 Authorization:** endpoint-specific Product/Project/tenant/IV-ACCESS-001/TrustedHuman/non-disclosing predicates and negative tests remain.
- **C-3 Concurrency:** exact global lock order across Project graph, Task, Product, Product–Project link withdrawal, WorkPackage Primary assignment and Git projection remains to be verified. §4.5 is only the Task/Product candidate protocol.
- **C-4 Expand/contract:** exact migration order, dual-read/write windows, idempotent backfill, checksums, rollback and observability remain unapproved.
- **C-5 Product Git projection:** Product namespace/identity, owner-scope ledger, transaction/lock strategy and historical Project document pointers remain open.
- **Evidence contract drift:** migration 0070 evidence IDs/revision IDs/URI must be reconciled with DEV-PLAN-004 opaque source-key/receipt contract; no resolution is claimed.

## 13. Exact source evidence rechecked

ai-pm default branch `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`:

| Path | Blob SHA | Relevance |
|---|---|---|
| `crates/pm-application/src/command_executor/transition.rs` | `8f425c6a962e60d41fcbcc9695ba250a31e107b6` | Project graph lock, Project-keyed Task lookup, Completed acceptance gate, Project audit/Work Item activity |
| `crates/pm-application/src/pm_write/task.rs` | `d8b5a91117a3b9140b919295e22bb67264d6e17a` | Direct PATCH path; Project-keyed graph lock, Task lookup, criteria/revision/audit; no call to Product acceptance gate in this path |
| `crates/pm-application/src/task_products.rs` | `53fd8e692b68f4ad82268a93c37f976ce55e1eed` | Product Gate reads task_product; formal acceptance human/member check; mandatory Project + active task_product; acceptance gate uses active beneficiaries |
| `crates/pm-application/src/task_dependency.rs` | `c568f1e380d3ab4900252b56bf331a7a70a78e8e` | Project graph lock and same-Project dependency model |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` | task_product and Run Gate snapshots |
| `migrations/0045_task_product_acceptance.sql` | `af81384aafefc535100a2af85184b13d2adba40c` | Project-keyed Product acceptance history |
| `migrations/0050_task_code.sql` | `0b48a04a167597990705b2b3cfb630cf484bd013` | Project-partitioned Task code uniqueness |
| `migrations/0068_work_package_domain.sql` | `3366d72c485e7e1bf4960cff69f20b70c35a2d63` | Nine WP domain tables |
| `migrations/0070_work_package_evidence_evaluation.sql` | `452286a06d59cbc639045ee091ee1d271114e8c1` | Evidence/evaluation tables |
| `migrations/0071_work_package_milestone_acceptance.sql` | `04f4fe2e4b8ed236c87c22f0d81df71895b55d11` | Project Milestone acceptance tables |
| `migrations/0072_work_package_traceability.sql` | `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529` | Traceability tables |
| `migrations/0073_defect_triage.sql` | `8ab2b718f787096e1198de2cc6a1433c5944e2d8` | defect_ref and defect_triage |
| `migrations/0074_milestone_acceptance_signing.sql` | `46e2fc05d12160227eb127f5ae5e94fae322db36` | Milestone acceptance evidence/command hash changes |

These pins establish the cited paths only. They do not prove the full Task creation/transition/API/registry census; that remains C-1.

## 14. Targeted independent review request

Reviewer must freshly verify ai-pm HEAD and all cited blobs, then answer:

1. Is the one owner-aware Task transition boundary sufficient to cover every status mutation path? Prove direct PATCH cannot bypass Completed acceptance.
2. Does the human Product Member-only formal acceptance rule preserve DR-PA-06 / PA-06-05, including actor identity, workflow source and owner Product acceptance without synthetic beneficiary row?
3. Is the effective Product resolver consistent across Run Gate, completion, acceptance write/read and Product execution views?
4. Is the proposed lock order safe against Task/Product acceptance, beneficiary add/withdraw, Run claim, Product lifecycle and Project graph transitions? Identify every inversion.
5. Does the base Task persistence contract correctly enforce Owner XOR, tenant-safe FKs, nullable execution context and exact binding provenance?
6. Does the target support Task criteria/revisions, audit/activity and WorkObject registry while unbound without inventing Project scope?
7. Does the historical `task_product` migration preserve all old rows and avoid guessing Owner?
8. Revalidate 22 WP objects, 0045, 0074, all API/application consumers, C-1…C-5 and evidence contract drift.
9. Return any business-rule changes to Owner; do not decide on Owner's behalf.

Required verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT, with Critical/Major/Minor/Observation findings and exact source evidence. V0.6 is not eligible for Owner Acceptance until review passes and the Owner explicitly accepts.

## 15. V0.6 authorization boundary — historical

- V0.6 was a documentation candidate only and was not Owner-accepted.
- No ai-pm source, SQL/DDL/migration/backfill/API/test/Figma changes, merge, release or deployment were authorized by V0.6.
- V0.6 review findings are recorded in §16 and are remediated as a new candidate in §§17–20; no verdict is transferred.


## 16. V0.6 independent review result — 2026-12-24

- Report: [DEV-REVIEW-140 V0.6 independent review](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.6.md).
- Verdict: **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 3 Observation).
- Major M-01: unbound Task essential child-record persistence remains underspecified. Existing `task_revision`, `task_product` and `task_product_acceptance` require Project provenance; the target does not define their unbound shape and constraints.
- Major M-02: existing Task detail/revisions/schedule/update/beneficiary/acceptance routes still require Project visibility; V0.6 lacks route-by-route Owner-scope migration.
- Minor m-01: acceptance application boundary must derive/verify `accepted_by` from the authenticated human actor.
- Human Product Member-only formal acceptance is preserved at policy level. Effective Product resolver and Task/Product lock protocol improved, but C-3 remains open.
- C-1…C-5 and evidence contract drift remain open. V0.6 is not eligible for Owner Acceptance.
- ai-pm baseline rechecked: `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`. No implementation changes were made.


## 17. V0.7 remediation — unbound Task child persistence contract

This section resolves the design-level omission identified by V0.6 review M-01. It is a logical target mapping, not a claim that the exact deployed DDL has been fully inventoried, nor executable migration instructions. C-1 and C-4 remain open until the implementation repository has a complete table/consumer census and a separately approved expand/contract plan.

### 17.1 Scope and identity rules

- Every child record is tenant-scoped and references the stable Task identity, never a Project-scoped surrogate Task identity.
- Owner scope, execution scope and source provenance are separate dimensions. A nullable `project_id` means absent execution/source provenance; it is never filled with a placeholder Project.
- Task revision identity is stable across Project binding. Binding does not create a new Task identity, rewrite historical revisions or re-key acceptance.
- All child tables that are owner-scoped must support an unbound Product-owned Task. Tables that cannot do so remain execution-only and are unavailable until binding.
- Exact column names below are logical field contracts. Existing physical names and compatibility columns must be reconciled against the full C-1 inventory before DDL is proposed.

### 17.2 Required child-record mapping

| Existing record family | Target scope and logical key | Unbound Product Task | Binding behavior / history |
|---|---|---|---|
| `task_revision` | Owner-scoped; tenant + stable Task ID + revision number; unique revision identity independent of Project | Required. Project provenance nullable; revision author and Task revision number remain authoritative | Existing revisions retain their original provenance. New revisions after binding may record execution Project as provenance, but do not change revision identity |
| Task acceptance criteria / contract records (including any criteria rows or revision payloads discovered by C-1) | Owner-scoped; tenant + stable Task ID + criterion ID + revision/version; references a stable Task revision | Required. Create/edit/read without Project; criteria must not depend on a Project-only FK | Binding does not migrate or clone criteria. Criterion history remains attached to the same Task and revision chain |
| `task_product` | Explicit beneficiary relation only; tenant + Task ID + Product ID + relation identity; nullable Project provenance; retain active/withdrawn state and timestamps | Allowed only as an explicit beneficiary. No fabricated Project; owner Product is intrinsic participation and must not receive a synthetic beneficiary row | On binding, do not rewrite old provenance. New beneficiary links may carry the bound Project and exact association provenance where relevant; withdrawal history is append-preserving/soft-withdrawn |
| `task_product_acceptance` | Owner-scoped append-only decision; tenant + Task ID + Product ID + decision identity; optional Project provenance; immutable human actor, source, decision, note/evidence and time | Required for formal Product acceptance. Product membership and effective-participant checks do not depend on Project presence | Binding does not re-key or reset decisions. Historical Project provenance remains nullable/unchanged; future decisions may include the execution Project |
| Task current-revision pointer / revision counter (where stored on Task or a companion row) | Owner-scoped pointer to a revision belonging to the same tenant + Task | Required; must resolve with no Project join | Binding preserves pointer and monotonic revision sequence |
| Task-to-Run / claim / attempt references | Execution-scoped; reference Task plus the Project/Run execution identity and tenant-safe FK anchors | Prohibited before binding; typed `execution_project_required` | Binding enables future Run records only; it does not fabricate retroactive Run/claim/attempt rows |
| Evidence references attached to a Task or acceptance | Separate owner-task reference from source-object provenance; tenant + Task + evidence identity, with explicit source kind/key and source authorization | Task-owned evidence metadata may exist if the evidence source itself is owner-accessible. A Project artifact cannot be referenced as though it were Product-owned | Preserve source identity and source authorization. Binding does not broaden access to prior Project artifacts or convert their owner |
| Project TaskPlan, dependency, repository, baseline and execution artifacts | Execution-scoped; tenant + execution Project + Task/plan/artifact identity | Prohibited while unbound | Created/linked only after valid binding; all existing Project authorization and graph rules remain in force |

**Important distinction:** `task_product.project_id` and `task_product_acceptance.project_id` are provenance fields, not the relation's identity or the Task Owner. For unbound Product Tasks they are NULL. A non-null source Project must be independently authorized and must not be silently treated as the Task execution Project.

### 17.3 Tenant-safe relational and uniqueness requirements

1. Child rows carry `tenant_id` and reference a tenant-scoped Task anchor using a composite FK or an equivalent database-enforced tenant-safe relation.
2. Product beneficiary and acceptance rows reference a tenant-scoped Product anchor. The Task/Product pair is unique for the current beneficiary relation according to the existing active/withdrawn model; immutable acceptance decisions use a separate decision identity and are not overwritten by an upsert.
3. Revision rows have a unique monotonic revision number per tenant + Task. Current-revision pointers must reference a revision of the same Task and tenant.
4. Nullable Project provenance, where retained for compatibility, must use a tenant-safe nullable FK. NULL must mean “no Project provenance”; it must not be interpreted as a default or inferred Project.
5. No FK from an owner-scoped child may require a non-null Project merely to prove Task ownership. No cascade may erase historical revision, beneficiary or acceptance records when a Product–Project link is withdrawn.
6. Acceptance actor identity is derived from the authenticated request principal at the application boundary. If a compatibility API still accepts `accepted_by`, it must reject any value unequal to the authenticated human principal; persistence stores the verified actor, never the untrusted caller-supplied identity.
7. `source` records workflow origin only. It cannot alter actor type, Product membership or human-only authority. Agent/service evidence remains evidence, not a formal acceptance decision.
8. Task Owner XOR and Task tenant anchors are checked at the Task row; child rows cannot independently change or infer Owner.

These are logical constraints. Exact FK target columns, unique indexes, partial-index predicates and soft-withdrawal semantics require the C-1 physical inventory before implementation.

### 17.4 Binding and history transition

Binding is an additive change to Task execution context:

- Before commit, verify Product Owner authority, Project execution authority and the exact active Product–Project association row.
- Serialize binding against association withdrawal and re-read the exact association row under the approved lock protocol.
- Set `project_id` and `execution_product_project_link_id` atomically on the Task. Do not update Owner fields.
- Do not backfill Project IDs into old revision, beneficiary, acceptance, audit or activity rows merely because the Task is now bound.
- Do not rewrite NULL provenance to the newly bound Project. A historical record's provenance describes the context at the time it was created.
- New records may carry the current execution Project only when the operation actually occurs in that Project context.
- Preserve all legacy acceptance actor/source/evidence/time fields. If an old row lacks trustworthy actor provenance, quarantine it for explicit migration disposition; never invent a human actor.
- Unbinding/rebinding after execution begins remains prohibited in Alpha as already stated in §3.5.

### 17.5 Acceptance gate and revision consistency

- Acceptance decisions reference the stable Task and Product participant; they may optionally record the Task revision that was evaluated.
- A decision for an older Task revision remains immutable evidence but does not satisfy the latest-revision completion gate if the Task contract has since changed. The gate must compare the accepted revision with the current required revision according to a single documented rule.
- If existing acceptance data has no Task revision pointer, migration must preserve it as historical evidence and explicitly classify whether it can satisfy the first post-migration gate; it must not silently attach it to a newly invented revision.
- Completion evaluates the current effective Product participant set and the applicable revision requirement in the same transaction as the Completed state change.
- Beneficiary add/withdraw, Task revision change, acceptance append and completion must serialize through the Task-first participant protocol. A full global lock census is still required under C-3.

### 17.6 Evidence and execution references

- A Task may hold owner-scoped evidence metadata before binding only when the evidence itself is readable under Product/Task owner authorization.
- Evidence that points to a Project Requirement, Milestone, repository, baseline, TaskPlan or other Project-owned source retains that source's identity and independent source authorization. Product membership is not blanket access.
- Run snapshots, claims, attempts and dispatch records remain execution-scoped and cannot be synthesized for an unbound Task.
- The DEV-PLAN-004 opaque source-key/receipt contract remains authoritative for the evidence integration decision; this section does not resolve the existing migration-0070 contract drift.

## 18. V0.7 remediation — existing Task API and authorization route inventory

This section resolves the design-level omission identified by V0.6 review M-02. It maps the known existing route families and application entry points from the V0.6 source audit. Exact HTTP method/path enumeration, aliases, MCP tool names and all internal callers still require the C-1 source-path census; no guessed route path is presented as verified.

### 18.1 Existing route-family migration matrix

| Existing surface / handler family | Current Project-bound assumption identified in V0.6 audit | V0.7 target behavior and authorization |
|---|---|---|
| Task detail/read in `apps/pm-api/src/pm_tasks.rs` | `require_task_project` and Project visibility | Resolve tenant + Task Owner first. Project-owned Task: Owner Project predicate. Product-owned Task: Owner Product predicate, whether unbound or bound. Project execution artifacts are separately authorized |
| Task revisions/criteria read and write in `apps/pm-api/src/pm_tasks.rs` | Project lookup/visibility; revision persistence currently requires Project provenance | Owner-scoped read/write for Product-owned Task, including unbound. Revision/criteria mutation uses Task revision concurrency and owner authorization; Project provenance nullable |
| Task schedule read/write in `apps/pm-api/src/pm_tasks.rs` | Project-bound schedule context | Task schedule metadata may be owner-scoped only if it is not a Project execution artifact. Any Project calendar, dependency or resource schedule remains unavailable until binding and requires Project execution authority |
| Manual completion / status operation in `apps/pm-api/src/pm_tasks.rs` | Project visibility and Project-scoped transition path | Route through the one owner-aware transition boundary. Completed invokes canonical Product Acceptance gate; otherwise return typed precondition. No direct status update |
| Task update/PATCH in `apps/pm-api/src/pm_writes.rs` | Project lookup, Project graph lock and Project audit; direct path does not call Product acceptance gate | Resolve Owner; ordinary fields use owner authority. Status changes call shared transition service or are rejected. Completed cannot be written directly. Project graph lock applies only where a bound Project graph is actually mutated |
| Task transition command in `crates/pm-application/src/command_executor/transition.rs` | Project-keyed Task lookup, Project graph lock, Project audit/Work Item activity | Keep one transition service, make Task lookup and audit owner-aware; bound graph mutations retain Project graph serialization. Unbound Product Task has no fabricated Project |
| Task Product add/withdraw and beneficiary reads in `apps/pm-api/src/task_products.rs` / `crates/pm-application/src/task_products.rs` | Project visibility and mandatory Project provenance; current add/withdraw/read paths do not implement the proposed Task-first participant lock protocol | Owner-authorized Task operation plus target Product authorization. `task_product` remains explicit beneficiary only; allow NULL Project provenance for unbound Task; lock Task then sorted participant Products |
| Product Acceptance write/read and completion gate in the same Task Product surface | Project-bound Task and active beneficiary assumptions; actor identity needs application-boundary verification | Resolve intrinsic Owner Product + explicit active beneficiaries. Owner Product needs no synthetic row. Target Product membership required; authenticated human principal is persisted. Product acceptance can be recorded unbound |
| Task dependency APIs / application in `crates/pm-application/src/task_dependency.rs` | Project graph lock and same-Project model | Preserve Alpha rule: both Tasks must share the same non-null execution Project. Unbound or cross-Project dependency requests fail with typed precondition/validation |
| Run claim / dispatch / retry / scheduler paths, including `crates/pm-application/src/run_dispatch/claim.rs` | Project → Run → Task lock and Project-bound execution | Unbound Task is not claimable. Bound Task preserves Project → Run → Task → sorted Product lock order; all scheduler/internal entry points use same guard |
| TaskPlan, Project repository/baseline, AI-role and execution artifacts | Project execution context and Project authorization | Prohibited before binding; after binding require the existing Project resource-specific authorization. Product Owner membership alone does not authorize these artifacts |
| Task traceability / Requirement / Milestone / defect references | Source objects may be Project-owned even when Task Owner is Product | Keep source identity and authorize each source object independently. A Task's Product Owner does not grant access to unrelated Project source data |
| WorkPackage membership and Product WorkPackage APIs | Existing consumers may assume Task Project and Product association | Product-owned Task membership checks Owner Product equality. Project-owned Task requires explicit beneficiary and active Product–Project link. WP aggregate Product authorization and source-object authorization remain separate |

### 18.2 Authorization resolution order

Every Task endpoint and non-HTTP entry point must use the same fail-closed sequence:

1. Resolve authenticated principal and tenant.
2. Resolve Task by stable tenant-scoped identity without exposing whether an inaccessible Task exists.
3. Read exactly one Owner tuple; reject corrupt/missing/XOR-invalid Owner state as an internal integrity failure, not as an authorization fallback.
4. Authorize Project-owned Task against its Owner Project; authorize Product-owned Task against its Owner Product, independent of nullable execution Project.
5. For operations touching Project execution context or Project-owned artifacts, separately authorize the execution Project and the specific resource.
6. For Product Acceptance, additionally require the target Product membership and a real authenticated human actor. Derive `accepted_by` from that principal; reject mismatch if a compatibility field is supplied.
7. Apply IV-ACCESS-001 only to the associated Product context as defined by that policy; Product membership must not grant unrelated Project access. Team-wide TrustedHuman remains a separate policy input.
8. Return non-disclosing not-found behavior for inaccessible resources, while typed preconditions are returned only after the caller is authorized to see the Task.

### 18.3 Non-HTTP and internal path parity

The route migration is incomplete unless the same owner-aware rules apply to:

- REST handlers and route aliases;
- MCP tools and command adapters;
- intake/import and Task creation flows;
- command executor and direct application-service callers;
- scheduler, Run claim, retry and dispatch;
- internal automation and event consumers;
- Task list/search/read projections and Product/Project dashboards;
- tests, fixtures, seeders and administrative repair paths.

No entry point may infer Owner from `project_id`, `task_product`, current Product–Project association or WorkPackage membership. No internal/service principal may impersonate the human Product Member for formal acceptance.

## 19. V0.7 review disposition and remaining open items

| V0.6 finding / inherited item | V0.7 response | Status |
|---|---|---|
| M-01 unbound child-record persistence | §17 maps revisions, criteria, beneficiaries, acceptance, revision pointers, evidence and execution-only records; defines nullable provenance, tenant-safe logical keys and binding history | Candidate response; requires source verification |
| M-02 existing Task API/auth migration | §18 enumerates known existing handlers and all required REST/MCP/intake/scheduler/internal surfaces, with Owner-first authorization | Candidate response; full C-1 census remains open |
| m-01 acceptance actor identity | §17.3 and §18.2 derive/verify actor from authenticated human principal | Candidate response; requires application and route verification |
| C-1 Inventory | Full physical table/route/consumer census still required | OPEN |
| C-2 Authorization | Negative tests and exact IV-ACCESS-001 / TrustedHuman predicates still required | OPEN |
| C-3 Concurrency | Global Project/Task/Product/link/WP/Git lock census still required | OPEN |
| C-4 Expand/contract | Executable migration sequence, dual read/write, backfill, rollback and observability not approved | OPEN |
| C-5 Product Git projection | Namespace, identity, ledger and locking unresolved | OPEN |
| Evidence contract drift | DEV-PLAN-004 opaque source-key/receipt reconciliation unresolved | OPEN |

## 20. V0.7 authorization boundary

- V0.7 is a documentation-only candidate prepared for targeted independent review.
- It is not Owner-accepted and is not approved DDL or an implementation specification ready for execution.
- No ai-pm source, SQL/DDL/migration/backfill/API/test/Figma changes, merge, release or deployment are authorized.
- The Owner-confirmed domain rules in §1 remain unchanged. Any proposed change to those rules must be returned to the Owner.
- Independent review must freshly inspect the current ai-pm default-branch HEAD, exact route definitions, physical child-table constraints and all entry points; do not treat the prior source pins as proof of full coverage.


## 21. V0.7 independent review result — 2026-12-24

- Report: [DEV-REVIEW-140 V0.7 independent review](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.7.md).
- Verdict: **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 2 Observation).
- M-01 remains OPEN: logical child-record mapping improved, but physical Task child-table/consumer inventory and exact tenant/FK/index/history mapping remain incomplete. Existing Project NOT NULL constraints were verified for `delivery.task`, `task_acceptance_criterion`, `task_revision`, `task_product` and `task_product_acceptance`; additional Project-rooted child tables and consumers are not individually dispositioned.
- M-02 remains OPEN: route-family coverage improved, but exact route/method/handler and internal-call inventory remains incomplete. Existing Project-gated Task endpoints include Task detail/revisions/schedule/transitions, Task CRUD, Product links/acceptances, dependencies, repositories, traceability, review findings/verdicts/approvals, delivery and collaboration.
- m-01 remains OPEN: application `record_product_acceptance` verifies a human actor but checks membership against `accepted_by.unwrap_or(actor.principal_id)` and persists the original optional value, so application callers can supply a different member identity.
- O-01: the V0.7 rule that older-revision acceptance becomes stale is not Owner-confirmed and differs from the current acceptance gate, which does not compare `task_revision_id` to the current Task revision. Return this policy choice to Owner.
- O-02: Product-native creation and intrinsic Owner Product acceptance need an explicit legacy compatibility/cutover matrix; current create and acceptance paths remain Project/beneficiary-bound.
- ai-pm source HEAD freshly rechecked: `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`. No implementation changes were made.
- C-1…C-5 and evidence contract drift remain OPEN. V0.7 is not eligible for Owner Acceptance. V0.8 documentation remediation is required; no implementation authorization is implied.
