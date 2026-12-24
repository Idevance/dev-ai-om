# Product-owned WorkPackage 领域与持久化修订候选 V0.5

- Date: 2026-12-24
- Status: **DRAFT / NEEDS REVISION — independent review completed; NOT OWNER-ACCEPTED**
- Supersedes: V0.4 as the current candidate; V0.1–V0.4 remain historical review artifacts.
- Parent: [DEV-TASK-140](../开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Remediation input: [V0.4 targeted independent review](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.3.md), verdict NEEDS REVISION.
- Governance baseline before this candidate: dev-ai-om/main @ f634093928346f0c9b2685724c4625351cd0d707.
- ai-pm source baseline rechecked: master @ 277ff0b1922eb575d683e40dbe50e9477ebc1f26. This candidate uses the exact pinned evidence listed in §12; it does not claim a repository-wide project_id census.
- Authorization: documentation-only candidate and read-only source audit. No ai-pm source, SQL, DDL, migration, backfill, API, test, Figma, merge, release or deployment work is authorized.

## 1. Owner-confirmed principles — unchanged

1. WorkPackage belongs to Product and is a durable Product-level outcome aggregate.
2. One WorkPackage may organize Tasks with different Project execution contexts.
3. A Project may exist independently without any Product association. Product–Project remains N:M.
4. Task has exactly one business owner: Project or Product; this is not User, Assignee or Delivery Owner.
5. Exactly one of `owner_project_id` and `owner_product_id` is non-null.
6. Existing `project_id` is optional Project execution context. Product-owned Task may have no Project context and remains Product-owned after binding.
7. Product-native Task may be created, managed and assigned before Project binding.
8. `task_product` remains distinct from Task ownership and WorkPackage membership. It represents explicit Task→Product beneficiary relationships; do not infer it from Product–Project association.
9. Keep 1.0 Alpha simple; do not introduce a generic shared-execution graph or duplicate Task lifecycle.

Technical policies below are candidate recommendations only. They are not additional Owner decisions or approved DDL.

## 2. Terms and lifecycle boundary

- **Task Owner**: the unique Product or Project identified by owner fields.
- **Execution Project**: optional `project_id`; determines where Project-scoped planning and Run facilities operate.
- **Product Run Gate participation**: Product status/eligibility checked before a Task Run. It is derived from Task Owner plus explicit active Product beneficiaries; it is not WorkPackage membership.
- **Task Product Acceptance**: append-only Product-specific decision required by Task completion policy. It is not WorkPackage outcome evaluation or Milestone formal acceptance.
- **WorkPackage outcome evaluation**: evaluates the Product WorkPackage's required outcome criteria against its evidence set. Task completion count is not its substitute.
- **Milestone acceptance**: formal acceptance of a Project-owned Milestone under the existing SignAcceptance boundary; it remains distinct.

### 2.1 Product-native Task

Candidate Alpha behavior:

| Situation | Allowed behavior |
|---|---|
| Unbound Product-owned Task (`owner_product_id=P`, `project_id=NULL`) | Create, edit, assign Assignee, assign to a P-owned WorkPackage, record evidence/acceptance, and manage in Product views |
| Unbound Product-owned Task | Cannot enter Ready/Run; cannot create Project execution artifacts |
| Unbound Product-owned Task | May transition to Completed only after all effective Product Acceptance participants have an approved latest acceptance; completion and acceptance gate are atomic |
| Bind to Project | Explicit authorized operation; Project must have an active Product–Project link for the owner Product; pin exact link-row ID; audit transition |
| Bound Product-owned Task | Owner remains Product; Project Run Gate additionally checks the execution Project and existing Project prerequisites |
| Project-owned Task | In Alpha, `owner_project_id = project_id`; existing Project execution behavior remains |
| Rebind after first Run | Prohibited in Alpha |
| Change Task business Owner | Prohibited in Alpha; create replacement Task and preserve traceability if needed |

The unbound Task uses the existing Task lifecycle, not a second state machine. The completion rule above is a proposed compatibility policy; the implementation blueprint must confirm every transition path (REST, command, MCP, intake, tests and internal services) is gated through the same atomic application boundary.

### 2.2 Binding and Product–Project withdrawal

Binding stores the selected active Product–Project association row identity, not only the Product and Project IDs. The bind transaction must serialize with link withdrawal using a documented lock order and recheck that the exact link is still active at commit. Once the first Run exists, the execution Project and binding provenance are immutable in Alpha. Before first Run, correction is a dedicated audited operation, not a silent `project_id` update.

## 3. Run Gate and Task Product Acceptance — authoritative Product set

V0.4 did not resolve how owner Product participates in existing Run Gate and completion acceptance. V0.5 proposes the following single rule.

### 3.1 Effective Product set

For Task T, compute the effective Product set as a deduplicated union:

1. **Owner Product**: `owner_product_id`, if T is Product-owned. This participation is intrinsic to ownership and is not represented by a synthetic `task_product` row.
2. **Explicit beneficiaries**: Product IDs with an active `task_product` row for T (not withdrawn).
3. A Project-owned Task has no intrinsic Product participant; its effective Product set comes only from explicit active `task_product` rows.
4. A Product-owned Task's owner Product cannot be withdrawn as a beneficiary because it is the business Owner. An explicit beneficiary row for the same Product is rejected as redundant.
5. No Product is inferred from `project_id`, current Product–Project links, WorkPackage membership or historical Project context.

The application layer must expose one canonical resolver for this set and use it consistently in Run Gate, Task completion, acceptance read models and Product execution projections. The resolver is tenant-scoped and returns stable participation reasons (`owner` / `beneficiary`).

### 3.2 Run Gate

Before a Task Run, snapshot the status and gate decision for every Product in the effective Product set. For a Product-owned Task, this always includes its owner Product even when no `task_product` row exists. Existing Project execution prerequisites remain separate and mandatory when `project_id` is non-null.

- Unbound Product-owned Task: Run is denied with a typed `execution_project_required` precondition; no Project gate snapshot is fabricated.
- Bound Product-owned Task: require active owner Product–Execution Project link, owner-scope authorization, execution-Project authorization and all existing Project prerequisites; include owner Product and explicit beneficiaries in Product gate snapshot.
- Project-owned Task: preserve existing Project prerequisites and include only explicit active beneficiary Products in Product gate snapshot.
- Product status is checked from the authoritative Product record at Run claim time; the snapshot is historical evidence, not a second authority.

This changes the consumer contract, not the Owner/beneficiary domain semantics.

### 3.3 Task Product Acceptance

The required acceptance participants are the same effective Product set as §3.1. Each participant has its own append-only acceptance history; approval for one Product never implies approval for another.

- A Product-owned unbound Task may record acceptance for its owner Product and explicit beneficiaries without inventing a Project ID.
- A Task may become Completed only when each currently effective Product participant has a latest approved acceptance. The check and status transition must be atomic in the single Task transition application boundary.
- A rejected latest acceptance blocks completion until a later approved acceptance is appended.
- Binding to a Project does not reset, rewrite or re-key existing acceptance history. It adds execution context, not a new Product participant.
- Adding a beneficiary after Task completion is rejected unless the Task is first explicitly reopened; after adding the beneficiary, its acceptance is required again before re-completion.
- Withdrawing a beneficiary removes it from the *current required set* after the withdrawal transaction commits, but all historical acceptance rows remain immutable. Withdrawal and completion must serialize to avoid a race.
- Owner Product participation cannot be withdrawn while the Task remains Product-owned.
- For a Project-owned Task with no Product beneficiaries, no Product Acceptance row is required; ordinary Task completion rules continue.

The target acceptance record is anchored by tenant + stable Task ID + Product ID, with optional execution-project provenance (nullable), not by a mandatory Project ID. It records participant reason at decision time (`owner` or `beneficiary`) and preserves append-only result, actor, source, evidence reference and timestamps. The exact schema and unique/index design belong in the physical blueprint.

### 3.4 Keep three acceptance concepts separate

| Mechanism | Subject | What it decides | Does not decide |
|---|---|---|---|
| Task Product Acceptance | One Task × one effective Product | Whether that Product accepts the Task result | WorkPackage outcome or Milestone acceptance |
| WorkPackage outcome evaluation | Product WorkPackage revision and criteria | Whether required Product outcome criteria are evidenced | Whether each Task is accepted by every beneficiary |
| Milestone SignAcceptance | Project Milestone acceptance revision | Formal Milestone acceptance under human signing gate | Product Task ownership or WP outcome |

## 4. WorkPackage target scope and 22-object mapping

### 4.1 Root and common key model

The target WorkPackage aggregate is anchored by `(tenant_id, product_id, work_package_id)`. `delivery.work_package.project_id` is not the aggregate owner and must not remain a mandatory root FK. Product code uniqueness is tenant + Product + normalized code. All child records carry tenant + Product aggregate identity; Project references are explicit source provenance, not hidden ownership.

Where a child points to an existing Project-owned source object (Requirement, Milestone, Issue, Task execution artifact or evidence), it stores `source_project_id` (nullable only where the source is genuinely not Project-scoped) and, where the relationship depends on Product–Project membership, the exact `product_project_link_id` used at pin time. Source object authorization remains independent. A current association must never be used to rewrite historical provenance.

### 4.2 Per-table target mapping

| Existing object | Alpha target owner / key | Project/source treatment and relationship |
|---|---|---|
| `work_package` | Product aggregate root; tenant + product + WP ID | Replace mandatory owner `project_id` with `product_id`; code unique within Product |
| `work_package_revision` | Same Product + WP identity | Product aggregate FK; retain document revision/hash/commit history; projection identity becomes Product-scoped |
| `work_package_outcome_criterion` | Same Product + WP revision | Product-scoped FK to exact WP revision; criterion identity/revision semantics unchanged |
| `work_package_requirement` | Product WP relation | Keep Requirement as Project-owned source; store source Project and pinned active Product–Project link; preserve Requirement revision and valid interval |
| `work_package_decomposition` | Product WP relation | Both endpoints must belong to the same Product in Alpha; preserve DAG and temporal edge semantics |
| `work_package_milestone` | Product WP relation | Milestone remains Project-owned source; store source Project and pinned Product–Project link; do not move Milestone ownership |
| `work_package_task` | Product WP ↔ stable Task identity; global one-Primary-per-Task invariant | Product-owned Task: owner Product must equal WP Product; Project-owned Task: explicit active task_product beneficiary + active Product–Project link required. Store nullable execution-project-at-assignment provenance and exact link ID where applicable. Enforce one Primary per tenant + Task ID globally |
| `requirement_responsibility` | Remains Requirement/Project-scoped, not a Product WP child | Preserve Project scope; included because it is created by 0068, but do not convert its business owner |
| `work_package_responsibility` | Product WP responsibility | Replace WP owner Project key with Product + WP key; principal/role validity rules remain |
| `work_package_evidence` | Product WP + exact WP revision + criterion | Product-scoped evidence ledger; keep evidence source domain/type/ID/revision/hash/authority; optional source Project provenance and source-specific authorization |
| `work_package_evidence_invalidation` | Product WP evidence identity | Product-scoped append-only invalidation; exact FK to evidence tuple; preserve operation/source-event idempotency |
| `work_package_outcome_evaluation` | Product WP + revision | Product-scoped immutable evaluation snapshot and hashes |
| `work_package_outcome_evaluation_criterion` | Evaluation + exact criterion | Product-scoped FK; preserve deterministic criterion result |
| `work_package_outcome_evaluation_evidence` | Evaluation + exact evidence | Product-scoped FK; preserve frozen evidence mapping |
| `milestone_acceptance_revision` | Remains Project Milestone aggregate | Do not convert to Product WP ownership; preserve tenant + source Project + Milestone identity |
| `milestone_acceptance_criterion` | Remains Project Milestone acceptance revision | Keep Project-scoped, immutable criteria |
| `milestone_acceptance` | Remains Project Milestone decision | Keep Project-scoped SignAcceptance human gate, uniqueness and immutable decision |
| `milestone_acceptance_evidence` | Remains Project Milestone acceptance evidence | Keep Project scope; retain criterion_key and command payload hash added by 0074 |
| `wp_criterion_upstream_ref` | Product WP criterion → Project Requirement revision | Product-scoped owner anchor plus source Project and exact Product–Project link provenance |
| `wp_criterion_decomposition_ref` | Product WP criterion → Product WP criterion | Both WP endpoints same Product; preserve exact revisions and pair uniqueness |
| `task_criterion_delivery_ref` | Product WP criterion ← Task acceptance criterion | Stable Task ID plus optional source execution Project; Product-owned unbound Task may not have Project-local TaskPlan criteria in Alpha, so no row until a supported Task criterion source exists |
| `defect_ref` | Issue/defect reference remains source-scoped; WP target is Product-owned | Preserve Issue Project and optional Task source Project separately from WP Product identity; pin exact WP revision; authorize every source independently |

This table covers the 22 identified WP-related objects: 9 from 0068, 5 from 0070, 4 from 0071, 3 from 0072 and `defect_ref` from 0073. `defect_triage` remains Issue/Project-scoped and is a downstream consumer, not one of the 22 WP reference objects. Migration 0074 alters two Milestone acceptance tables and remains in the impact set.

### 4.3 Task membership rules

- At most one Primary WorkPackage per Task globally, regardless of owner or execution Project.
- Product-owned Task can join only a WorkPackage of its owner Product. No `task_product` row is created merely to repeat ownership.
- Product-owned Task with an Execution Project must have an active owner Product–Project association; membership stores the exact association row used as provenance.
- Project-owned Task can join a Product WorkPackage only when it has an explicit active `task_product` beneficiary row for that Product and its execution Project is actively associated with that Product.
- A Product-native unbound Task may join its owner Product's WorkPackage without any Project link.
- Task completion/acceptance does not automatically mark WorkPackage outcome achieved. WorkPackage evaluation remains criteria/evidence-based.

### 4.4 API and authorization route families

Candidate route contract (exact path names are subject to API naming review; scope and authorization are normative for this candidate):

| API family | Candidate route shape | Authorization |
|---|---|---|
| Product WP collection | `/v1/pm/products/{product_id}/work-packages` | Tenant + Product read/write predicate |
| WP aggregate | `/v1/pm/work-packages/{work_package_id}` | Resolve Product owner first; authorize Product aggregate |
| WP revision / criteria / responsibility | Under WP resource | Product WP write authority; principal role checks |
| WP evidence / invalidation / evaluation | Under WP resource | Product WP authority + independent authorization for each evidence source |
| WP Requirement/Milestone pin | Under WP resource | Product WP authority + source Project visibility + effective Product–Project association; pin exact link row |
| WP Task assignment | Under WP resource | Product WP authority + Task owner authorization + membership predicate in §4.3 |
| Product-native Task CRUD | `/v1/pm/products/{product_id}/tasks` | Product owner-scope predicate; tenant isolation |
| Product Task bind | `/v1/pm/tasks/{task_id}/execution-project` | Product Task owner write authority + active exact Product–Project link + Project execution authority |
| Task Product Acceptance | `/v1/pm/tasks/{task_id}/product-acceptances` | Task owner authority + target Product acceptance authority; acceptance actor/source policy |
| Existing Project Task APIs | Existing Project routes retained | Project owner/Project visibility predicates; no blanket Product access |

Product membership does not automatically authorize Project repositories, baselines, Project TaskPlan, audit, source evidence or unrelated Project artifacts. IV-ACCESS-001 applies only to access to Project context effectively associated with the Product and only for the resources/predicates defined by that policy. Team-wide TrustedHuman remains a separate explicit policy input. All predicates are tenant-scoped, fail closed and preserve non-disclosing behavior where current contracts require it.

## 5. Task dependencies — Alpha restriction

V0.4's cross-Project dependency recommendation is withdrawn.

- Task dependency edges in Alpha require both Tasks to have the same non-null execution `project_id`.
- An unbound Product-native Task cannot have a Task dependency edge in Alpha.
- Existing Project-local graph lock, cycle detection, dependency reads and run snapshot semantics remain Project-local.
- A Task may be organized within a Product WorkPackage before binding, but WorkPackage membership does not imply a Task dependency.
- For Product outcomes spanning Projects, use separate Product-owned Tasks and WorkPackage decomposition/criterion traceability where those concepts accurately represent the relationship. Do not synthesize cross-Project Task dependency edges or imply execution ordering not represented by the existing graph.
- Cross-Project Task dependencies require a separate future design for tenant-global graph serialization, cycle detection, lock ordering, predecessor snapshots, scheduler semantics and unbound predecessor behavior.

This is a technical Alpha recommendation, not a new Owner business decision.

## 6. Task code, audit, activity and registry compatibility

| Concern | Existing contract/evidence | Candidate Alpha compatibility rule |
|---|---|---|
| Task ID | Stable Task UUID used by relations | Never rewrite IDs; all new relations anchor stable Task ID |
| Existing Task code | 0050 backfills and enforces NOT NULL; Project-local `PM-NNN` and `P-XXXXXXXX`; immutable after creation | Preserve every existing code byte-for-byte; no renumbering during owner migration |
| Project-owned new Task code | Project-partitioned trigger/counter | Keep existing Project code path and uniqueness while Project-owned Task remains Project-bound |
| Product-owned unbound Task code | No supported generator today | Add a distinct Product-native prefix (candidate `PD-XXXXXXXX`, derived deterministically from Task ID); expand format constraint and check collisions before enabling; never allocate a fake Project counter |
| Code uniqueness | Current unique `(project_id, lower(code))` | Target uniqueness by owner kind + owner ID + normalized code, while retaining a legacy compatibility index/guard during migration; prove collision-free mapping before cutover |
| Task creation paths | REST, command, MCP, intake, seeds and internal insert paths share DB trigger today | Inventory every insert path; all must populate owner fields and receive deterministic code without bypassing validation |
| Audit | Current Product Task Product operations write Project audit context | Add explicit owner scope (kind + ID) and optional execution Project; no-Project creation/edit/assignment audit must be representable; preserve old rows and IDs |
| Activity | Current activity is frequently Project-keyed | Product activity feed reads owner-scope events; bound execution events additionally retain Project context; do not duplicate one event into two authoritative records |
| WorkObject registry | Reference/index, not Task authority | Add Product owner-scope reference for unbound Tasks; binding adds execution context without changing registry identity; registry remains non-authoritative |
| Product projection | Product-native Task visible before Project binding | Read model queries owner Product directly and classifies Owned / Primary delivery / Beneficiary separately |

The `PD-` format is a proposal, not an accepted code decision. Before blueprint approval, verify format limits, uniqueness, import/export references and compatibility with external documents. Never change existing immutable Task codes.

## 7. Product–Project, task_product and acceptance persistence compatibility

### 7.1 task_product

Keep `task_product` as explicit beneficiary relation only. Do not add an owner row. Its target key must use tenant-safe stable Task and Product references. Project provenance becomes nullable and records the execution Project at link creation when one exists; it is not an authorization grant. Preserve withdrawn rows and history. Enforce active uniqueness by Task + Product. Existing migration 0044's missing tenant-safe composite FK is compatibility debt to close.

### 7.2 task_product_acceptance

Add migration 0045's `delivery.task_product_acceptance` explicitly to the impact inventory even though it is not one of the 22 WP objects. Its target identity is tenant + Task + Product; Project provenance becomes optional. Add participant reason (`owner` / `beneficiary`) and preserve append-only decision/evidence/actor/source history. Existing 0074 does not alter this table; it alters Milestone acceptance evidence and command payload hash, which remain separate.

Acceptance scope is resolved from the canonical effective Product set (§3). No synthetic task_product owner row is introduced. Backfill must not infer an owner Product from a current Project association or beneficiary row.

### 7.3 Product–Project association

Product–Project remains N:M with soft withdrawal. Binding and any WP source pin must store exact association row identity. A withdrawn link does not retroactively erase immutable historical provenance. New execution binding or new source pin requires an active link. Lock order and transaction boundaries remain open until C-3 is closed.

## 8. Expand/contract and legacy migration principles

No executable migration order is approved in V0.5. The next physical blueprint must include, at minimum:

1. **Inventory and preflight:** enumerate all Task insert paths, `project_id` NOT NULL/FK/index/unique constraints, API payloads, events, audit/activity/registry consumers, all 22 WP objects, `task_product`, `task_product_acceptance`, dependency tables/snapshots and source Project references. Produce exact row counts and collision reports.
2. **Additive schema:** add owner fields, Product owner anchors, nullable execution/provenance fields and dual-key indexes without dropping current constraints.
3. **No-guess owner backfill:** infer Project owner only where immutable historical creation provenance proves it. Do not infer Product owner from current Product–Project link, `task_product`, current Task Project, WorkPackage beneficiary or current membership. Ambiguous rows remain explicitly unresolved and require an authorized disposition; no silent default.
4. **Dual write/read:** all new writes populate both compatibility and target representations where meaningful; read old and new forms with explicit precedence and observability. Never fabricate Project IDs for unbound Product-native Tasks.
5. **WP migration:** create Product aggregate roots only from verified ownership evidence; ambiguous legacy Project-rooted WPs remain unmigrated/quarantined, not arbitrarily assigned to a Product. Move child records with immutable source Project provenance and preserve exact revisions, evidence, evaluations, acceptance, audit and Git pointers.
6. **Acceptance migration:** preserve Task Product Acceptance history; map participant role only when provable from historical relation/owner data. Do not backfill owner Product from current beneficiary links.
7. **Cutover:** require dual-read checksums, referential-integrity validation, authorization tests, idempotency tests and read/write parity before changing canonical routes/constraints.
8. **Rollback:** preserve old columns/constraints until verified rollback window closes; specify reverse compatibility behavior, observability and operator procedure before destructive contraction.

The exact migration sequence, dual-write duration, backfill predicates, lock order and rollback plan are not yet specified and remain open review conditions.

## 9. Authorization matrix — minimum endpoint predicates

| Resource/action | Required predicate |
|---|---|
| Product Task list/detail/edit/Assignee | Tenant + owner Product membership/authority |
| Project Task list/detail/edit | Tenant + owner Project visibility/write authority |
| Product Task bind to Project | Owner Product write + exact active Product–Project link + Project execution authority |
| Product WorkPackage CRUD/revision/responsibility | Tenant + owning Product authority |
| WP Task membership | WP Product authority + Task owner authority + membership rule §4.3 |
| Project-owned Task beneficiary link | Task owner Project authority + target Product authority + active Project–Product association |
| Product-owned Task beneficiary link | Owner Product authority + target Product authority; source Project checks when Project artifacts are touched |
| Run Gate | Task owner authority + execution Project authority + canonical effective Product status checks |
| Task Product Acceptance | Task owner authority + acceptance authority for the Product being accepted; append-only actor/source rules |
| WP evidence/evaluation | Product WP authority + source-specific evidence authorization |
| Requirement/Milestone pin | Product WP authority + source Project visibility + active pinned Product–Project association |
| Product execution aggregate | Explicit Owned / Primary delivery / Beneficiary classifications; no OR predicate used as authorization shortcut |

IV-ACCESS-001 and Team-wide TrustedHuman must be translated into concrete endpoint predicates by a separate authorization matrix and tests. This section is a candidate contract, not proof that current code implements it.

## 10. Inherited conditions — remain OPEN

V0.5 does not claim to close any inherited condition:

- **C-1 Complete inventory:** all 22 WP-related objects above, 0074 changes, 0045 Task Product Acceptance, every API/application consumer, all Task `project_id` constraints and every audit/activity/registry path still require exhaustive census and evidence.
- **C-2 Authorization:** endpoint-level Product/Project/tenant/IV-ACCESS-001/TrustedHuman/non-disclosing predicates and negative tests remain to be specified and independently verified.
- **C-3 Concurrency:** binding vs Product–Project withdrawal, beneficiary withdrawal vs completion acceptance, Primary assignment, WP decomposition and any projection writes need one documented lock order and transaction protocol.
- **C-4 Expand/contract:** exact migration order, dual-read/write windows, idempotent backfill, checksums, rollback and observability remain unapproved.
- **C-5 Product Git projection:** Product namespace/identity, owner-scope ledger, transaction and lock strategy, immutable historical Project document pointers remain open.
- **Evidence contract drift:** migration 0070's evidence IDs/revision IDs/URI must be reconciled with DEV-PLAN-004 V0.4 opaque source-key/receipt contract; no resolution is asserted here.

The 22-object mapping is a candidate ownership/provenance target, not evidence that all current source consumers have been audited. The next review must keep these conditions open unless exact evidence closes them.

## 11. V0.4 review finding disposition

| Finding | V0.5 response | Status |
|---|---|---|
| M-01 owner Product missing from Run Gate/acceptance | Canonical effective Product set includes owner Product without synthetic task_product row; Run Gate and acceptance consume same resolver | Remediated in candidate; review required |
| M-02 WP schema/API Project-rooted | Product-root key model, 22-object target mapping and route/auth families specified | Remediated in candidate; exact physical FK/index blueprint still required |
| M-03 unbound Task completion/acceptance | Unbound Product Task may complete only after all effective Product acceptances; acceptance has no mandatory Project provenance | Remediated in candidate; transition-path audit required |
| M-04 cross-Project dependency unsupported | Alpha restricted to same non-null execution Project; unbound Task has no dependency edge | Remediated in candidate |
| M-05 Task code/audit/activity/registry | Legacy code immutable; Product-native code proposal; owner-scope audit/activity/registry matrix | Partially remediated; schema/path census remains open |
| m-01 task_product semantics | Explicit beneficiary-only semantics distinguished from historical current semantics; owner Product derived separately | Remediated in candidate; migration compatibility review required |
| m-02 task_product_acceptance omitted | Explicitly added to compatibility inventory and target policy | Remediated in candidate |
| m-03 TaskPlan/dependency | Product-native Tasks are not TaskPlan-materialized; dependencies restricted as §5 | Remediated in candidate |
| m-04 conceptual authorization | Endpoint family predicates specified; IV-ACCESS-001/TrustedHuman details remain open under C-2 | Partially remediated |

No finding is declared closed by the candidate author; independent reviewer must decide.

## 12. Exact pinned source evidence

ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`:

| Path | Blob SHA | Relevance |
|---|---|---|
| `migrations/0038_org_model_phase1.sql` | `2c02b885dcaa2437b038c453e1dc238985e31837` | Product–Project N:M baseline |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` | task_product, Run Product gate snapshot |
| `migrations/0045_task_product_acceptance.sql` | `af81384aafefc535100a2af85184b13d2adba40c` | Product acceptance table and completion semantics |
| `migrations/0050_task_code.sql` | `0b48a04a167597990705b2b3cfb630cf484bd013` | Project-partitioned immutable Task code |
| `migrations/0068_work_package_domain.sql` | `3366d72c485e7e1bf4960cff69f20b70c35a2d63` | 9 WP-domain tables |
| `migrations/0070_work_package_evidence_evaluation.sql` | `452286a06d59cbc639045ee091ee1d271114e8c1` | 5 evidence/evaluation tables |
| `migrations/0071_work_package_milestone_acceptance.sql` | `04f4fe2e4b8ed236c87c22f0d81df71895b55d11` | 4 Project Milestone acceptance tables |
| `migrations/0072_work_package_traceability.sql` | `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529` | 3 traceability tables |
| `migrations/0073_defect_triage.sql` | `8ab2b718f787096e1198de2cc6a1433c5944e2d8` | defect_ref + defect_triage; defect_ref included in 22 |
| `migrations/0074_milestone_acceptance_signing.sql` | `46e2fc05d12160227eb127f5ae5e94fae322db36` | criterion_key + command_payload_hash changes |
| `crates/pm-application/src/task_products.rs` | `53fd8e692b68f4ad82268a93c37f976ce55e1eed` | Product link, Run Gate, acceptance and Project audit/activity consumers |
| `crates/pm-application/src/task_dependency.rs` | `c568f1e380d3ab4900252b56bf331a7a70a78e8e` | Project graph lock and same-Project dependency policy |
| `crates/pm-application/src/work_package.rs` | `143f7e13620d4843dfa0f279854f0b9f61182e5d` | Project-scoped WP application API |
| `crates/pm-application/src/work_package_evaluation.rs` | `573cb83e601387375599c96c53e6f86696daa7c9` | Project-scoped evidence/evaluation |
| `crates/pm-application/src/task_plan.rs` | `002a4b00c3acf1283bbdfe3f54d3825a84a13726` | Project-scoped TaskPlan |
| `crates/pm-application/src/work_package_traceability.rs` | `8ab7ff30667577b3ebc78c00f9cbbb5fca2590e1` | Project-scoped traceability |
| `crates/pm-application/src/defect_triage.rs` | `573cb83e601387375599c96c53e6f86696daa7c9` | Project-scoped defect triage |
| `apps/pm-api/src/pm_work_packages.rs` | `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638` | Project route, Project visibility, same-Project assignment |
| `apps/pm-api/src/pm_traceability.rs` | `5a07c707007c8dec92f25270f759caec1d4f6980` | Project-scoped traceability routes |
| `apps/pm-api/src/pm_defect_triage.rs` | `b691df2fac1f8f6584677bbc4e28872950b27b1d` | Project-scoped defect triage routes |

The dependency module blob and any additional consumer pins must be fetched and verified by the independent reviewer; placeholders are intentional and must not be treated as source evidence. The source audit remains focused, not exhaustive.

## 13. Review request and exit criteria

Request a fresh targeted independent review of V0.5. The reviewer must:

1. Recheck ai-pm default branch HEAD and every cited source blob, including Task dependency, Task transition/completion, Run Gate, Task Product Acceptance, audit/activity, registry and every Task creation path.
2. Verify the canonical effective Product set is used consistently by Run Gate and Task completion acceptance without a synthetic owner `task_product` row.
3. Verify unbound Task completion and beneficiary add/withdraw races, binding and Project-link withdrawal transaction semantics.
4. Validate all 22 table mappings, 0045 Task Product Acceptance, 0074 changes and all dependent routes/application consumers; identify missing objects rather than relying on this candidate's list.
5. Assess Product-root target FK/index design, cross-Project source provenance and global Primary uniqueness feasibility.
6. Verify same-Project-only dependency restriction matches current graph lock, cycle detection, read and run snapshot behavior.
7. Verify legacy Task code preservation and all creation/audit/activity/registry paths.
8. Reconcile C-1…C-5 and evidence contract drift explicitly; do not mark closed without evidence.
9. Return any new Owner business decision as a decision request. Do not decide on Owner's behalf.

Required verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT, with Critical/Major/Minor/Observation findings and exact source evidence.

## 14. Authorization boundary

- V0.5 is a candidate for independent review, not Owner Acceptance.
- No new business principle is asserted beyond the Owner-confirmed list in §1.
- No ai-pm implementation, SQL/DDL/migration/backfill/API/test/Figma change, merge, release or deployment is authorized by this document.


## 15. V0.5 independent review result — 2026-12-24

- Targeted independent review verdict: **NEEDS REVISION** (0 Critical / 4 Major / 2 Minor / 3 Observation).
- Report: [DEV-REVIEW-140 independent review report V0.4](../开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.4.md).
- The four Major findings concern: (M-01) Project-bound Task transition/application paths prevent the proposed unbound Task lifecycle from being reused as stated; (M-02) formal Product Acceptance's human Product Member-only authority is not explicitly preserved; (M-03) effective Product set consumer/locking/snapshot contract remains conceptual; (M-04) base Task owner/execution-context persistence target is underspecified.
- Two Minor findings: prove direct Task PATCH cannot bypass Product acceptance; explicitly reconcile historical `task_product` service-affiliation rows with the Owner-confirmed beneficiary semantics.
- C-1…C-5 and evidence contract drift remain open. V0.5 is not eligible for Owner Acceptance.
- No ai-pm implementation or schema changes were made.
