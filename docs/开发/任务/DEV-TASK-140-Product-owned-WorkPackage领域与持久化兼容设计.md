# DEV-TASK-140 — Product-owned WorkPackage 领域与持久化兼容设计

- Task ID: `DEV-TASK-140`
- Goal: `DEV-GOAL-001`
- Type: **SOURCE AUDIT + DOMAIN ANALYSIS + PERSISTENCE DESIGN + COMPATIBILITY DESIGN + DOCUMENTATION + INDEPENDENT REVIEW**
- Status: **In Progress — V0.15 Alpha 设计基线已 Owner Acceptance（WITH CONDITIONS，2026-12-25）；Alpha 实现规划 V0.1 已交付待 Owner 审查；实现未授权**
- Authorization: **Authorized（只读审计与治理仓库设计文档；实现未授权）**
- Owner authorization: Owner 2026-12-24 明确确认：WorkPackage 属于 Product；一个 WorkPackage 允许包含来自多个 Project 的 Tasks；Task 使用 `owner_project_id` / `owner_product_id` 二选一表达唯一业务归属，现有 `project_id` 保留为可空执行上下文，Product-owned Task 可无 Project 执行上下文。
- Governance repository: `Idevance/dev-ai-om`
- Implementation repository: `Idevance/ai-pm`
- Related: DEV-DECISION-003; DEV-PLAN-002 V1.1; DEV-PLAN-003; DEV-PLAN-006; DEV-TASK-075; DEV-TASK-139; Product–Project association / IV-ACCESS-001
- Governance issue: [dev-ai-om#52](https://github.com/Idevance/dev-ai-om/issues/52)
- Last Updated: `2026-12-25`
- Execution Links: branch `docs/dev-task-139-product-centric-frontend-ia`; accidental PR #51 was closed unmerged on 2026-12-24 per Owner authorization; dev-ai-om documentation continues without PR.

## 1. Objective

将 Owner 已确认的 WorkPackage Product 归属原则转化为可审查的领域与持久化修订候选，并查明它与现有批准设计及已合并实现之间的差异，形成兼容与迁移方案。

**领域原则：**
- WorkPackage belongs to Product；Product 是 WorkPackage 的归属主体和业务结果组织边界。
- 一个 WorkPackage 可以组织来自多个 Project 的 Tasks。
- Task 的业务归属与执行上下文分离；Task 通过 `owner_project_id` / `owner_product_id` 二选一表达唯一业务归属，现有 `project_id` 表示可空的 Project execution context；WorkPackage 关联不改变 Task 的业务归属或执行上下文。
- WorkPackage identity、outcome、delivery ownership、revision、criteria、evidence 和生命周期均属于 Product-level aggregate。
- Project 是执行组织/上下文，不再是 WorkPackage 的 owner scope。

典型场景：一次密码修改业务结果横跨 Frontend、User Service、Token Service 三个 Project；对应 Tasks 分别在各自 Project 中执行，但由同一个 Product-owned WorkPackage 统一组织和验收。

## 2. Exact reconciliation required

只读核验并记录精确 commit、文件路径、API 路由、migration 和授权谓词：

1. DEV-DECISION-003 全文，特别是 WorkPackage scope / relation / responsibility / API boundary。
2. DEV-PLAN-002 V1.1 的所有 `project_id` 字段、同项目复合 FK、Project-local code uniqueness、关系约束和迁移阶段。
3. DEV-PLAN-003、DEV-PLAN-006 对 18-table inventory、证据、评估、Milestone acceptance 和关系完整性的约束。
4. DEV-TASK-075 已合并实现及 ai-pm 当前 HEAD：migrations 0068–0072、WorkPackage application service、projection/evaluation/traceability、REST routes、authorization helpers、tests。
5. Product–Project association 的 cardinality/lifecycle/authorization；Project 是否允许关联多个 Product、关联变更如何影响历史 WorkPackages。
6. Task `project_id`、Task–WorkPackage primary assignment、现有 `task_product` link、Product Task API 的语义及授权。
7. Requirement、Milestone、evidence/source references 的归属与跨 Project 关系规则。
8. WorkPackage document Git authority、WorkObjectEntry registry、audit/outbox/event identity 与 read projections。

每条结论分类：已实现 / 已批准设计 / Owner 已确认原则 / 待修订候选 / 未知。不得将候选设计写成已批准事实。

## 3. Required design outputs

1. Product-owned WorkPackage aggregate boundary and invariants.
2. Product / WorkPackage / Project / Task / Requirement / Milestone / Evidence relationship matrix.
3. Cross-Project Task membership, Task primary WorkPackage, administrative/legacy Task exception handling.
4. Authorization matrix for Product members, Project access, WorkPackage reads/writes, Task execution, and cross-project evidence references.
5. Product–Project association cardinality and lifecycle impact analysis.
6. Existing `task_product` relationship reconciliation: retain, derive, replace, or transitional coexistence; no assumption before evidence.
7. Product-scoped WorkPackage identity/code uniqueness and document storage path implications.
8. Versioned persistence/API/application-service amendment candidate; support the required current workflow; Alpha does not require retention of historical application business data.
9. Explicit fresh-bootstrap or controlled destructive cutover strategy; define the data-loss boundary, preconditions, operator confirmation, operational recovery and post-cutover validation. No historical business-data backfill, dual-read or dual-write is required.
10. Product-centric frontend implications for Goal-chat, Harness Inbox, Execution and Resources.
11. Independent review request and result archive.

## 4. Migration safety principles

- Do not rewrite approved DEV-PLAN-002 V1.1 in place as though it had always been Product-scoped.
- Do not rewrite historical DEV-TASK-075 implementation records or claim its project-scoped implementation was Product-scoped.
- Do not infer Product ownership from a Task's Project alone.
- If a Project is associated with multiple Products, do not arbitrarily choose one Product for a WorkPackage.
- Historical application business rows (WorkPackage, Task, Acceptance, beneficiary, Evidence, evaluation and projections) do not need to be retained for Alpha; a fresh bootstrap or controlled destructive reset is permitted after explicit Owner-approved implementation activation.
- Do not rewrite already-applied migration files or erase governance records, Git history, review reports or deployment/audit evidence.
- No historical business-data backfill, legacy-row classification, dual-read or dual-write is required unless a later explicit Owner decision names a dataset to retain.
- The cutover plan must define exact affected schemas/tables, excluded data, preconditions, operator confirmation, backup/restore for operational recovery, failure recovery and post-cutover validation.
- Any source/schema/API/migration implementation requires a separate implementation Task and explicit Owner activation.

## 5. Non-goals and authorization

**Authorized:** read-only source/database-schema/migration/API/test inspection; design analysis; documentation and independent review request/result records in dev-ai-om.

**Not authorized:** ai-pm source or test writes; SQL/DDL/migration changes; database writes/backfill; REST/MCP/wire changes; runtime behavior changes; Figma edits; PR merge; release/deployment.

This Task does not amend the approved DEV-PLAN-002 V1.1 or DEV-DECISION-003 by itself. It produces a versioned amendment candidate for Owner review.

## 6. Acceptance criteria

- AC-01: Product ownership and cross-Project Task support are represented without changing Task's Project execution context.
- AC-02: Every relevant existing project-scoped field, FK, uniqueness rule, route and authorization check is inventoried against exact source.
- AC-03: WorkPackage-to-Task, WorkPackage-to-Requirement, WorkPackage-to-Milestone and evidence relations have explicit cross-scope integrity rules.
- AC-04: Product–Project association changes and multi-Product Project edge cases are addressed.
- AC-05: Existing `task_product` semantics are reconciled rather than silently conflated with WorkPackage membership.
- AC-06: Alpha cutover has an explicit and bounded business-data loss boundary; fresh bootstrap or controlled destructive reset is recoverable operationally and validated after cutover. No historical business-data retention/backfill is required.
- AC-07: Existing DEV-TASK-075 implementation is treated as shipped legacy shape requiring compatibility, not retroactively reclassified.
- AC-08: Independent review closes BLOCKER/MAJOR findings.
- AC-09: Owner accepts the versioned domain/persistence amendment before any implementation Task is proposed for activation.

## 7. Status log

- 2026-12-24: Owner confirmed Product-owned WorkPackage and cross-Project Task membership. Task registered for bounded read-only audit and design. No implementation authorization.
- 2026-12-24: **DEV-REVIEW-140 独立评审完成 — PASS WITH CONDITIONS。** 评审基线：候选 V0.2 blob `cd4d012f`（HEAD 622eb4c9）× ai-pm `origin/master @ 277ff0b1`（逐 blob 直接读取核验，含 V0.2 全部既有 blob 断言复核一致）。报告：[DEV-REVIEW-140 独立评审报告 V0.1](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.1.md)。发现：Critical 0 / Major 6 / Minor 5 / Observation 9；条件 C-1…C-5 成文于报告 §2。要点：① 新核验出第 22 张 WP 引用表 `delivery.defect_ref`（migration 0073）与 Milestone acceptance 现形（0071+0074），V0.5 蓝图必须补齐清单（R1-F01/R5-F02）；② 应用层消费面 `task_plan.rs`/`work_package_traceability.rs`/`defect_triage.rs` 须列入改造对象清单（R1-F03）；③ Primary 全局唯一策略与 DEV-决策-003 §17.4/DEV-PLAN-002 V1.1 §4.8 一致，无矛盾（§6 结论采纳，附 R2-F01 措辞、R2-F02 re-home API、R2-F03 分类字段三项条件）；④ IV-ACCESS-001 Product-context 谓词在 pinned HEAD 未实现（WorkPackage 路由仅 `require_project_visible`），授权矩阵为实现前置（R7-F01）；⑤ 撤回/赋主锁序协议、跨表 expand 次序、Product Git projection owner-scope 方案、evidence 契约调和均为实现阻断条件（R3-F03/R5-F01/R6-F01/R8-F01）。**Owner Acceptance 尚未完成；实现仍然禁止**（候选 §10 与本任务 §5 不变）。


## 8. Initial source evidence (partial; exact baseline)

The following read-only source inspection was performed against `Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26`. This is a partial audit, not a completed compatibility review.

| Source | Blob SHA | Verified fact |
|---|---|---|
| `migrations/0068_work_package_domain.sql` | `3366d72c485e7e1bf4960cff69f20b70c35a2d63` | Aggregate root and core relation tables carry `project_id`; root FK targets `core.project`; code uniqueness is tenant+project+code; WorkPackage–Task assignment FK requires same project. |
| `migrations/0070_work_package_evidence_evaluation.sql` | `452286a06d59cbc639045ee091ee1d271114e8c1` | Evidence, invalidation and evaluation records are tenant/project scoped and reference the WorkPackage through composite project-scoped FKs. |
| `migrations/0071_work_package_milestone_acceptance.sql` | `04f4fe2e4b8ed236c87c22f0d81df71895b55d11` | Milestone acceptance revision/criteria/acceptance/evidence tables are tenant/project/milestone scoped. |
| `migrations/0072_work_package_traceability.sql` | `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529` | WorkPackage criterion upstream/decomposition and Task criterion delivery references carry `project_id`; their FKs preserve project-local scope. |
| `crates/pm-application/src/work_package.rs` | `143f7e13620d4843dfa0f279854f0b9f61182e5d` | Create/revision/assignment/view service APIs pass `project_id`; WorkPackage view exposes `project_id`; primary Task assignment uses project_id in its key and lookup. |
| `crates/pm-application/src/work_package_projection.rs` | `8ab7ff30667577b3ebc78c00f9cbbb5fca2590e1` | Git projection write coordinator and document projection are keyed/locked by project context; doc key is WorkPackage-ID based. |
| `crates/pm-application/src/work_package_evaluation.rs` | `573cb83e601387375599c96c53e6f86696daa7c9` | Evidence registration and deterministic evaluation APIs accept `project_id`; evidence selection/recording is project-scoped. |
| `apps/pm-api/src/pm_work_packages.rs` | `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638` | Create route is `/v1/pm/projects/{project_id}/work-packages`; all operations resolve WorkPackage's project and call `require_project_visible`; Task assignment rejects a Task whose `task.project_id` differs from the WorkPackage project. |

The current evidence directly proves that the shipped DEV-TASK-075 implementation does **not** support one WorkPackage containing Tasks from multiple Projects. The limitation is enforced in both schema composite FKs and the REST/application path, not merely in UI grouping.

Still pending: complete `task_product` and Product–Project association audit; exact DEV-PLAN-003/006 relation reconciliation; 0069 actual path/content; full route table and tests; requirement/milestone/evidence ownership analysis; data inventory/backfill and rollout design.


### Product / Project / Task relation evidence (additional)

| Source | Blob SHA | Verified fact |
|---|---|---|
| `migrations/0038_org_model_phase1.sql` | `2c02b885dcaa2437b038c453e1dc238985e31837` | `core.product_project_link` is a separate association table; no one-to-one ownership restriction is encoded. |
| `migrations/0047_product_link_withdraw.sql` | `0307fc96b553151bdeb91098cd2f03927f988121` | Product–Project links use soft withdrawal and active-pair uniqueness. |
| `docs/architecture/phase4/P4-02-product-project-relationship-design-v1.0.md` | `9bedbccf06f3233af29df5eda5218d057de8d0f9` | Frozen accepted cardinality is N:M: one Project may serve multiple Products; independent Projects are legal. |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` | `delivery.task_product` is an explicit Task→Product business-beneficiary association with scope and withdrawal history; it is not WorkPackage ownership. |
| `crates/pm-application/src/task_products.rs` | `53fd8e692b68f4ad82268a93c37f976ce55e1eed` | Service semantics explicitly describe which Products a Task serves; a Task may have multiple Product links; add/withdraw is independently audited. |
| `apps/pm-api/src/task_products.rs` | `31f8a5dba9ee795b29ed3c631ea685fe5cf38328` | Task Product links are exposed via Task-scoped API; the API first resolves and authorizes the Task's Project. |

Consequences:
- Product–Project N:M is an existing accepted and implemented relationship; a Project may be associated with multiple Products.
- `task_product` is a many-to-many business-beneficiary relation and currently participates in Product acceptance/run gating. It must not be dropped or reinterpreted as WorkPackage–Task.
- A Task may serve multiple Products while the existing WorkPackage direction assigns at most one Primary WorkPackage per Task. The target model must explicitly decide how shared Tasks are represented (one Product-owned primary WorkPackage plus other Product links, or a reviewed shared-execution relation); do not silently violate the existing one-primary invariant.


## 14. Approved-plan reconciliation and Git document adapter audit

The governance plan documents were re-read on 2026-12-24 from `Idevance/dev-ai-om/main`:

| Document | Blob SHA | Authority / relevance |
|---|---|---|
| `DEV-计划-002-工作包-持久化-迁移-规格-v1.md` | `5f852f32cae739a0308ded542534f15ef5927952` | Owner-approved V1.1 persistence baseline; explicitly requires all business rows to be tenant- and project-scoped and same-project composite FKs. This remains the historical approved baseline to amend, not silently rewrite. |
| `DEV-计划-003-工作包-18-数据表-技术-实施-包-v0.3.md` | `7b5f7f37d0e4994a0395cf20044bb98c137e9439` | Proposed 18-table integration package, not executable DDL. Authority order points to DEV-DECISION-003, DEV-PLAN-002, DEV-PLAN-006 and DEV-PLAN-005. It consolidates—not independently approves—a Product scope change. |
| `DEV-计划-006-工作包-证据-结果-物理-模型-v0.2.md` | `c3764e4fecc04f0d1b8b8746b0968d571ae8af9f` | Owner-approved additive evidence/evaluation model (14→18 tables). It explicitly preserves the 14-table WorkPackage foundation and separates Task completion, WorkPackage outcome and Milestone acceptance. Its approval does not authorize DDL or implementation. |
| `DEV-决策-003-需求-工作项-里程碑-模型.md` | `1c4e6b0d78f551ed6bd72fba112a96b7a5b47afd` | Domain authority for WorkPackage, Requirement, Milestone, responsibility and WorkObjectEntry distinctions. Its historical implementation mapping must be version-amended where it still assumes Project scope. |

Additional exact source evidence at `Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26`:

| Source | Blob SHA | Verified fact |
|---|---|---|
| `migrations/0069_wp_doc_type.sql` | `821b631246df8609d28712fc77db1a89e691e9db` | Migration 0069 only adds `work-package` to `ai.project_document.doc_type` and `bind_work_package_projection` to the knowledge-write command whitelist. It does not create Product ownership or change the shared document container's Project context. |
| `apps/pm-api/src/pm_work_packages.rs` | `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638` | Create route is Project-nested; reads/writes resolve WorkPackage Project and require Project visibility; Task assignment rejects a Task from another Project. |
| `apps/pm-api/src/task_products.rs` | `31f8a5dba9ee795b29ed3c631ea685fe5cf38328` | Task→Product links are a separate Task-scoped API resource; it first authorizes the Task's Project. Product acceptance endpoints are also Task-scoped. |
| `crates/pm-application/src/work_package_projection.rs` | `8ab7ff30667577b3ebc78c00f9cbbb5fca2590e1` | Git projection coordinator is keyed/locked with Project context; Product-owned document path/key behavior is not implemented. |

### Reconciled conclusions

1. DEV-PLAN-002 V1.1 and the shipped DEV-TASK-075 shape are Project-scoped. DEV-PLAN-006 V0.2 adds evidence/evaluation history but does not change that scope. DEV-PLAN-003 V0.3 is proposed and cannot be treated as an approval to change it.
2. Migration 0069 is a document-type allowlist extension only. It is not evidence that WorkPackage Markdown is already Product-owned. A future Product-owned adapter must define canonical Product identity, stable document key/path, projection locking, conflict handling and compatibility with existing `ai.project_document` rows.
3. Requirement and Milestone links in the shipped schema are Project-scoped. A Product-owned WorkPackage cannot safely reference arbitrary cross-Project Requirements/Milestones under current composite FKs. The target must either preserve them as explicit scoped references with owner/authorization rules, or separately amend those aggregates. No automatic Product ownership inference is valid.
4. Evidence/evaluation history is immutable and revision-pinned. Cross-Project evidence needs an opaque source identity plus source-Project provenance, source authorization at intake/read, and a stable snapshot/hash; WorkPackage ownership must not confer blanket access to source Project content.
5. Product Task visibility cannot be defined as every Task in every associated Project. Existing `task_product` has independent business-beneficiary and acceptance semantics; WorkPackage Primary Task membership is a distinct relation.
6. This source inspection is against the recorded exact ref above. It does not establish that the same commit is the current ai-pm default-branch HEAD; implementation activation must repeat the audit against the then-current HEAD.

Still open before the independent review request is ready for a final candidate: complete 18-table/foreign-key inventory against the current source head, tests and route inventory, explicit Task-sharing policy, Requirement/Milestone target ownership, evidence authorization matrix, Product document adapter choice, legacy backfill cohorts and rollout/rollback sequence.


### Exact source HEAD check

On 2026-12-24, GitHub recent-commit lookup for `Idevance/ai-pm` returned `277ff0b1922eb575d683e40dbe50e9477ebc1f26` as the newest commit (2026-12-23T06:57:37Z), message `docs: define Product membership access to associated Projects`. This confirms that the audited source ref was the repository's latest commit at the time of this check, rather than merely an arbitrary historical ref. The current-head check should be repeated before any implementation Task is activated.


## 15. Test and route coverage audit (2026-12-24)

Additional exact-head test/source inspection:

| Source | Blob SHA | Finding |
|---|---|---|
| `crates/pm-application/tests/work_package.rs` | `8806737c387afe9d7f96f758d5b82b081ba222c2` | Tests same-Project Primary assignment, idempotent repeat assignment, and rejection when assigning the Task to a different WorkPackage. It does not exercise a Task from a different Project. |
| `apps/pm-api/tests/pm_work_packages.rs` | `c646589f933101c81a30c3c3272c23a66c7b8df3` | End-to-end coverage includes create/evidence/evaluation. Test named `cross_project_work_package_is_404` creates two Projects but ultimately asserts `GET /v1/pm/work-packages/{id}` returns `200 OK`; its comments clarify it is not actually asserting cross-Project Task assignment or a 404. Treat the test name as misleading, not proof of cross-Project rejection. |
| `apps/pm-api/src/pm_work_packages.rs` | `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638` | The assignment handler explicitly compares the Task's `project_id` to the WorkPackage's Project and returns NotFound on mismatch before calling the application service. |

The code path enforces same-Project assignment, but the current tests inspected do not directly prove the cross-Project assignment rejection branch. This is a concrete test-coverage gap to carry into the future implementation/review checklist; it does not weaken the schema-level composite-FK evidence.

The broader full 18-table route and test inventory is not yet closed. No claim of complete test coverage is made.


## 16. V0.2 candidate and complete migration inventory reconciliation (2026-12-24)

Created [Product-owned WorkPackage 领域与持久化修订候选 V0.2](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.2.md), superseding V0.1 as the current review candidate while retaining V0.1 as history. V0.2 records the recommended 1.0 Alpha rule: one globally unique Primary WorkPackage per delivery Task; `task_product` remains a separate multi-Product beneficiary relation; no shared-execution relation is introduced. This is a technical recommendation for review, not a new Owner decision.

### Newly closed audit item: 18 vs 21 table count

The current migration set at `Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26` creates:

| Migration | Tables created | Count |
|---|---|---:|
| 0068 | WorkPackage root/revision/criterion, Requirement relation, decomposition, Milestone relation, Primary Task, Requirement responsibility, WorkPackage responsibility | 9 |
| 0070 | Evidence, evidence invalidation, evaluation, evaluation criterion, evaluation evidence | 5 |
| 0071 | Milestone acceptance revision/criterion/acceptance/evidence | 4 |
| 0072 | `wp_criterion_upstream_ref`, `wp_criterion_decomposition_ref`, `task_criterion_delivery_ref` | 3 |
| **Total** |  | **21** |

DEV-PLAN-002 V1.1 and DEV-PLAN-004 V0.4's 18-table inventory do not list the three migration-0072 traceability tables. The V0.2 candidate makes this discrepancy an explicit review blocker and requires a 21-table successor blueprint or a separately reviewed consolidation. No table is silently dropped.

### Further exact-source findings

- `migrations/0038_org_model_phase1.sql` blob `2c02b885dcaa2437b038c453e1dc238985e31837`: `core.product_project_link` is an association table with Product/Project endpoint FKs; pair uniqueness initially existed.
- `migrations/0047_product_link_withdraw.sql` blob `0307fc96b553151bdeb91098cd2f03927f988121`: current pair uniqueness is active-only and withdrawal is soft/historical; the schema does not provide a complete effective-from/effective-to interval suitable for reconstructing all past Product ownership.
- `migrations/0044_run_start_gates.sql` blob `690683073a052c362ed4a1bc4e8d7c26d1e0cda6`: `delivery.task_product` has independent Task/Product endpoints and soft withdrawal. It is not the Product–Project link or WorkPackage Primary assignment.
- `apps/pm-api/src/pm_work_packages.rs` blob `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638`: route registration and handler logic remain Project-oriented; Task assignment explicitly rejects a different Task Project.
- `crates/pm-application/src/work_package.rs` blob `143f7e13620d4843dfa0f279854f0b9f61182e5d`: all key service functions and the WorkPackage view use `project_id`.
- `crates/pm-application/src/work_package_evaluation.rs` blob `573cb83e601387375599c96c53e6f86696daa7c9`: evidence/evaluation paths use Project scope; implemented evidence identity fields differ from the newer DEV-PLAN-004 V0.4 opaque-key design.
- `crates/pm-application/src/work_package_projection.rs` blob `8ab7ff30667577b3ebc78c00f9cbbb5fca2590e1`: document key `wp-{work_package_id}` and write coordination are bound to the Project knowledge/document context.

### Current disposition

- DEV-TASK-140 remains **In Progress / design only**.
- DEV-REVIEW-140 now targets V0.2 and includes the 21-table discrepancy, Primary Task policy, cross-scope FK, Product Task read set, Product–Project temporal history, Git projection and evidence authorization gates.
- ~~Independent reviewer remains unassigned.~~ **Update 2026-12-24: 独立评审已完成，结论 PASS WITH CONDITIONS**（报告：[DEV-REVIEW-140 独立评审报告 V0.1](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.1.md)；详见 §7 Status log 同日条目）。评审报告新增发现（含 `delivery.defect_ref` 表遗漏与 IV-ACCESS-001 实现缺口核验）不改变候选状态；**仍不得将候选描述为 Owner 已接受**；条件 C-1…C-5 为 DEV-PLAN-004 V0.5 的强制输入。
- No source code, SQL, DDL, migration, backfill, API, Figma, merge, release or deployment changes were made or authorized.


### Relational-anchor caveat added to V0.2

The candidate now explicitly marks Product and association composite keys as required target anchors rather than existing facts. Existing `core.product_project_link` and `delivery.task_product` endpoint FKs are not by themselves sufficient for the new tenant-composite WorkPackage graph. A successor DDL blueprint must define stable link-row provenance, validate active links at assignment time under a consistent lock order, and retain withdrawn link identities for history. The existing link schemas do not prove complete historical effective intervals; uncertain backfill remains human-confirmation only.

## 16. Owner-confirmed Task ownership model — V0.3 revision (2026-12-24)

Owner confirmed the following additional domain decisions in this conversation:

1. “Task Owner” means the business ownership scope, **not a User, Assignee or human responsible person**.
2. Task persistence should expose two explicit owner fields:
   - `owner_project_id`
   - `owner_product_id`
3. Exactly one owner field is populated for each Task. This is the unique business owner invariant; it does not restrict the number of assignees or beneficiaries.
4. Existing `project_id` remains the Project execution-context field and is allowed to be null.
5. A Product-owned Task may exist without any Project execution context.
6. A Product-owned Task may also carry a Project execution context without becoming Project-owned.

These decisions supersede V0.2 wording that treated Project execution context as universal for every Task. They do not change the separate meanings of Task Assignee, WorkPackage Delivery Owner or `task_product` beneficiary.

### Current candidate and review boundary

- Current design candidate: [Product-owned WorkPackage V0.3](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.3.md).
- V0.2 remains historical. Its independent review verdict **PASS WITH CONDITIONS** applies only to V0.2 and is not a review or acceptance of V0.3.
- V0.3 retains the V0.2 C-1…C-5 conditions and adds explicit review questions about Project-owned Task execution-context equality, Product-owned Task with Project context, owner/beneficiary overlap, owner transfer and Product-native Task run/planning behavior.
- The current source baseline was rechecked on 2026-12-24: ai-pm latest commit remains `277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Next gate: independent targeted review of V0.3, then explicit Owner acceptance. No implementation authorization is granted.

No ai-pm source, SQL, DDL, migration, API, test, Figma or runtime changes were made.

## 17. V0.3 targeted independent review result — 2026-12-24

- Report: [DEV-REVIEW-140 V0.2 — V0.3 targeted independent review](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.2.md).
- Verdict: **NEEDS REVISION** (Critical 0 / Major 5 / Minor 4 / Observation 3).
- The Owner-confirmed domain principles are retained. V0.3 is not ready for Owner Acceptance.
- Major blockers: nullable Project execution context is not supported across current Task authorization/run paths; WorkPackage–Task persistence remains same-Project; `task_product.project_id` is NOT NULL; Product-owner authorization is not concretely specified; Task planning/dependencies/repository/baseline/role bindings remain Project-bound.
- V0.2 C-1…C-5 and evidence-contract drift remain open.
- Next design gate: V0.4 remediation candidate, then new targeted independent review.
- No ai-pm source, SQL, DDL, migration, API, test, Figma or runtime changes were made. Implementation remains unauthorized.


## 16. V0.4 remediation candidate delivered — 2026-12-24

- Current candidate: [Product-owned WorkPackage V0.4](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.4.md); V0.1–V0.3 remain historical.
- V0.3 targeted review verdict NEEDS REVISION (0 Critical / 5 Major / 4 Minor / 3 Observation) is preserved as historical and does not transfer to V0.4.
- V0.4 proposes a minimal Product-native Task lifecycle: create/manage and assign to same-Product WorkPackage without Project context; bind to an active Product-associated Project before entering existing Project-scoped Ready/Run; binding does not change Task owner.
- V0.4 specifies candidate WorkPackage Primary membership predicate, task_product as additional beneficiary relation with nullable execution-Project provenance, owner/execution authorization matrix, Project TaskPlan compatibility, dependency policy, Ready/Run gates, code namespace, audit and WorkObject registry requirements.
- All technical policies remain candidate recommendations for independent review, not additional Owner-confirmed business decisions. Any new business decision must return to Owner.
- V0.2 C-1…C-5 and evidence-contract drift remain open; no claim of closure. The next review must recheck current ai-pm HEAD and exact source evidence.
- Next gate: targeted independent V0.4 review. Owner Acceptance remains pending; implementation authorization is not granted.
- No ai-pm source, SQL, DDL, migration, backfill, API, tests, Figma, merge, release or deployment changes were made.


## 17. V0.4 targeted independent review — 2026-12-24

- Verdict: **NEEDS REVISION** (0 Critical / 5 Major / 4 Minor / 3 Observation). Report: [DEV-REVIEW-140 V0.3](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.3.md).
- ai-pm current default branch `master` rechecked at `277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Main blockers: (1) owner Product participation in run-gate and Product acceptance is unresolved; (2) complete Product-owned WP schema/API conversion not specified; (3) Product-native unbound Task completion/acceptance lifecycle missing; (4) cross-Project dependencies lack global graph lock/snapshot design; (5) Task code/audit/activity/registry compatibility incomplete.
- Minor: task_product semantics narrowed without resolving migration 0044/0045; task_product_acceptance omitted from impact inventory; TaskPlan/dependency policy incomplete; authorization predicates remain conceptual.
- V0.4 is not eligible for Owner Acceptance. Next: V0.5 documentation remediation, then targeted independent re-review.
- No ai-pm implementation files were changed.


## 18. V0.5 remediation candidate delivered — 2026-12-24

- Current candidate: [Product-owned WorkPackage V0.5](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.5.md); V0.1–V0.4 remain historical.
- V0.4 targeted review verdict **NEEDS REVISION** remains historical and applies only to V0.4.
- V0.5 defines one canonical effective Product set for Run Gate and Task Product Acceptance: intrinsic owner Product plus explicit active `task_product` beneficiaries, without a synthetic owner row.
- Product-native unbound Task may be accepted and completed only after every effective Product participant has approved acceptance; acceptance is Task+Product anchored with optional Project provenance. Binding preserves acceptance history.
- V0.5 maps all 22 identified WP-related objects (9+5+4+3+defect_ref), adds `task_product_acceptance` and migration 0074 impact, proposes Product-rooted WorkPackage schema/API scope, and restricts Task dependencies to the same non-null execution Project in Alpha.
- Task code/audit/activity/registry compatibility is specified as a candidate matrix; the Product-native code prefix remains a proposal.
- Inherited C-1…C-5 and evidence contract drift remain open. V0.5 is not Owner-accepted; no implementation authorization is granted.
- ai-pm HEAD rechecked: `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; exact source pins are in V0.5 §12.
- Next gate: fresh targeted independent review of V0.5. No ai-pm source, SQL, migration, API, tests, Figma, merge, release or deployment changes were made.


## 19. V0.5 independent review result — 2026-12-24

- V0.5 targeted independent review: **NEEDS REVISION** (0 Critical / 4 Major / 2 Minor / 3 Observation).
- Report: [DEV-REVIEW-140 report V0.4](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.4.md).
- Major findings: unbound Task lifecycle remains blocked by Project-bound application/transition/audit paths; formal Product Acceptance human Product Member-only authority is not explicitly preserved; canonical effective Product set consumers/transaction locking are underspecified; base `delivery.task` owner/execution-context persistence target is missing.
- Minor findings: direct Task PATCH acceptance-gate bypass proof; historical `task_product` semantic conversion.
- C-1…C-5 and evidence contract drift remain open. V0.5 is not Owner-accepted and not eligible for Owner Acceptance.
- Next candidate required: V0.6 documentation remediation. Implementation remains unauthorized; no ai-pm source/schema/API/test changes were made.


## 20. V0.6 candidate delivered — 2026-12-24

- Current candidate: [Product-owned WorkPackage V0.6](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.6.md), created at commit `2c78610aa718e8a9e32a52177a60fdc2f15571b0`.
- V0.6 addresses the four V0.5 Major findings and two Minor findings at the design-candidate level:
  - one owner-aware Task lifecycle and transition transaction for Project-owned and Product-owned Tasks;
  - direct PATCH cannot complete Task outside the shared completion gate;
  - formal Product Acceptance remains human Product Member-only; Agent evidence/workflow cannot substitute;
  - one effective Product resolver with candidate transaction/lock order across Run Gate, acceptance and completion;
  - base `delivery.task` Owner XOR, tenant-safe FK, nullable execution context and exact binding provenance target;
  - historical `task_product` rows preserved as beneficiaries, with no Owner inference.
- V0.5's Product-root WorkPackage mapping, 22-object inventory, same-Project-only Alpha dependency restriction and no-guess migration principles are retained.
- ai-pm source baseline rechecked: `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`. Exact newly rechecked source pins are recorded in V0.6 §13.
- C-1…C-5 and evidence contract drift remain open. V0.6 is DRAFT / NOT OWNER-ACCEPTED.
- Targeted independent review requested. No ai-pm implementation/schema/API/test/Figma changes were made; implementation remains unauthorized.


## 21. V0.6 independent review completed — 2026-12-24

- [V0.6 independent review report](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.6.md): **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 3 Observation).
- M-01: unbound Task lifecycle is still incomplete at persistence level. Existing Task Revision, Task Product beneficiary and Product Acceptance tables require Project provenance; V0.6 does not specify their owner-scoped target schema/constraints.
- M-02: existing Task API/auth entry points (detail, revisions, schedule, update, Product links and Product Acceptance) remain Project-bound; route-by-route Owner scope conversion is missing.
- m-01: formal acceptance application boundary should derive/verify accepted_by from authenticated actor.
- V0.6 preserves human Product Member-only formal acceptance and materially improves the Product participant/lock protocol. C-1…C-5 and evidence contract drift remain open.
- V0.6 is not Owner-accepted. Next candidate: V0.7 documentation remediation. Implementation remains unauthorized; no ai-pm source/schema/API/test changes were made.


## V0.7 remediation candidate — 2026-12-24

- Current candidate: [Product-owned WorkPackage V0.7](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.7.md), committed to dev-ai-om/main at `f1285b03a2d18b67df931d059b838a5cc41495f2`.
- V0.7 addresses V0.6 review M-01 with a logical child-record contract for `task_revision`, Task criteria/revisions, `task_product`, `task_product_acceptance`, revision pointers, evidence references and execution-only Run/claim records. It defines tenant-safe logical keys, nullable Project provenance, actor identity derivation and binding/history rules without fabricating Project IDs.
- V0.7 addresses V0.6 review M-02 with an existing Task route-family migration matrix covering Task detail, revisions/criteria, schedule, manual completion, PATCH, transition command, Product beneficiary/acceptance, dependencies, Run/dispatch/scheduler, TaskPlan/repository/baseline, traceability and WorkPackage membership. It also requires REST/MCP/intake/internal path parity and Owner-first authorization.
- V0.6 remains historically NEEDS REVISION; that verdict is not transferred to V0.7. V0.7 is DRAFT and awaits a fresh targeted independent review.
- C-1…C-5 and evidence contract drift remain OPEN. The full physical table/route/consumer census, authorization negative tests, global lock census and expand/contract plan remain required.
- No ai-pm source, SQL/DDL/migration/backfill/API/test/Figma changes were made. No implementation authorization or Owner Acceptance is implied.


## V0.7 independent review result — 2026-12-24

- Report: [DEV-REVIEW-140 V0.7 independent review](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.7.md).
- Verdict: **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 2 Observation).
- V0.6 M-01 remains OPEN: V0.7's logical child-record mapping does not yet enumerate every physical Task child table, constraint, consumer and source-provenance dependency.
- V0.6 M-02 remains OPEN: V0.7's route-family matrix does not provide the complete exact method/path/handler/internal caller inventory or endpoint-specific Owner/Project authorization behavior.
- V0.6 m-01 remains OPEN: application Product Acceptance can still persist an `accepted_by` different from the verified human `actor.principal_id`.
- O-01: Task-revision freshness semantics for Product Acceptance require an explicit Owner decision; current gate does not compare acceptance revision with current Task revision.
- O-02: Product-native creation and Owner Product intrinsic acceptance require a legacy compatibility/cutover matrix.
- C-1…C-5 and evidence contract drift remain OPEN. V0.7 is not Owner-accepted; implementation remains unauthorized. No ai-pm implementation changes were made.


## 22. V0.8 remediation candidate delivered — 2026-12-24

- Current candidate: [Product-owned WorkPackage V0.8](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.8.md), documentation commit `32ab3604a885c80fadd1283adc18b8d7d8532a73`.
- V0.8 responds to V0.7 review with a source-grounded minimum physical Task child inventory, separating verified schema facts from unresolved table details; a verified method/path/handler matrix; an explicit unenumerated route/internal-caller list; an application-level authenticated-actor persistence contract; and a legacy compatibility/cutover matrix.
- O-01 (whether acceptance tied to an older Task revision becomes stale) is explicitly returned to Owner with Option A / Option B. V0.8 does not choose either policy; no new freshness predicate may become normative before Owner decision.
- O-02 receives a compatibility matrix, but C-1/C-4 and parity evidence remain open.
- C-1…C-5 and evidence contract drift remain OPEN. V0.8 is DRAFT / NOT OWNER-ACCEPTED and awaits targeted independent review.
- No ai-pm implementation, SQL/DDL/migration/backfill/API/test/Figma, merge, release or deployment changes were made or authorized.


## 23. V0.8 targeted independent review result — 2026-12-24

- Report: [DEV-REVIEW-140 V0.8 independent review](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.8.md).
- Candidate: [Product-owned WorkPackage V0.8](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.8.md), blob `5eef5682942a4a80b3e906d7072401e6c47891c6`.
- ai-pm source HEAD freshly rechecked: `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Verdict: **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 2 Observation).
- M-01: V0.8's minimum persistence inventory is useful but omits concrete Task-referencing objects and consumers; C-1 remains OPEN.
- M-02: route matrix has a GET/POST error for `delivery-refs`, and omits Task list and policy-override endpoints; C-1/C-2 remain OPEN.
- m-01: candidate's authenticated actor rule is clear, but current application implementation still accepts and persists a caller-supplied `accepted_by` that may differ from the authenticated human actor.
- O-01: accurately returned to Owner; reviewer does not choose Option A/B. O-02 compatibility matrix remains pending source parity and cutover evidence.
- C-1…C-5 and evidence contract drift remain OPEN. V0.8 is not Owner-accepted.
- Recommended next step: V0.9 documentation-only remediation to name/classify all Task-referencing persistence objects, correct/expand the route matrix, and preserve all implementation gaps as open gates. No ai-pm implementation or schema/API/test changes are authorized.


## 24. V0.9 documentation remediation delivered — 2026-12-24

- Current candidate: [Product-owned WorkPackage V0.9](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.9.md), created by documentation commit `c473f7191fae12f039e75b7d7ed0d92634d4a69f`; follow-up refinement commit `7af28ed6a3b37cac23cee2fbf1aa0b2c452e4eae`; finding-disposition commit `2533f8d2a737e7adab575159a9a2e9a987509727`.
- V0.9 responds to the V0.8 independent review by adding named physical Task-reference objects from baseline `0001` and later migrations `0013`, `0042`, `0044`, `0045`, `0052`, `0068`, `0072`, `0073`, with exact blob pins and conservative pre-bind classification.
- Corrected `POST /v1/pm/tasks/{task_id}/criteria/{criterion_id}/delivery-refs`; added `GET /v1/pm/tasks` and `PUT/DELETE /v1/pm/tasks/{task_id}/policy-override`. Current Project guards are explicitly distinguished from target Owner-first authorization.
- The inventory remains an expanded verified subset, not a completed C-1 census. Full schema/consumer inventory, remaining routes and internal callers remain OPEN.
- O-01 remains undecided; neither Option A nor Option B is selected. C-1…C-5 and evidence-contract drift remain OPEN.
- V0.9 targeted independent review has been requested; Owner Acceptance and implementation authorization remain pending.
- No ai-pm source, SQL/DDL/migration/backfill/API/test changes, PR, merge, release or deployment were made.


## 25. V0.9 independent review — NEEDS REVISION — 2026-12-24

- Report: [DEV-REVIEW-140 V0.9](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.9.md).
- Exact candidate blob reviewed: `68046e3fb4d7877b215bd83f4680a4d7705db5f0`.
- Exact implementation source HEAD: `Idevance/ai-pm/master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Verdict: **NEEDS REVISION** — 0 Critical / 1 Major / 1 Minor / 2 Observation.
- M-01 remains Major: add `delivery.task_repository` as a named physical table; correct the exact known DDL/FK facts for `delivery.acceptance_criterion_verdict`; add `delivery.review_finding` as an indirect criterion/Run-dependent review record. C-1 remains OPEN.
- V0.8 M-02 targeted route corrections are verified; full route and non-HTTP caller census remains OPEN.
- Acceptance actor mismatch remains an implementation gate; O-01 remains undecided; O-02 and C-1…C-5/evidence-contract drift remain OPEN.
- Next bounded step: V0.10 documentation-only remediation, followed by fresh independent review. No ai-pm implementation is authorized.


## 26. V0.10 documentation remediation delivered — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.10](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.10.md), blob `606ff453ac9f92a549e8bf4d1b6ae85a2df6124f`.
- Remediation input: V0.9 independent review NEEDS REVISION.
- Added `delivery.task_repository` with its baseline columns/defaults/role CHECK and composite Task FK with ON DELETE CASCADE; classified as Project execution/resource binding and unavailable pre-bind.
- Replaced the inaccurate unknown-schema row for `delivery.acceptance_criterion_verdict` with exact baseline columns, CHECKs, PK/unique constraints and criterion/Run/tenant-Project FKs; classified as indirect Task dependency.
- Added `delivery.review_finding` with exact known columns, PK/unique constraints and criterion/Run/tenant-Project FKs; classified as indirect Task-dependent review record.
- Source rechecked at ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; baseline blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- [V0.10 targeted independent review request](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) is pending.
- This is a targeted correction only; C-1 remains OPEN pending complete schema/consumer census. O-01 remains undecided; C-2…C-5 and evidence-contract drift remain OPEN.
- No ai-pm implementation/schema/API/test changes, PR, merge, release or deployment.


## 27. V0.10 targeted independent review — NEEDS REVISION — 2026-12-25

- Report: [DEV-REVIEW-140 V0.10](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.10.md).
- Exact candidate blob: `606ff453ac9f92a549e8bf4d1b6ae85a2df6124f`.
- Rechecked ai-pm source HEAD: `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; baseline migration blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- Verdict: **NEEDS REVISION** (0 Critical / 1 Major / 0 Minor / 0 Observation).
- M-01: candidate omits `acceptance_criterion_verdict.decided_by → core.principal(id)` FK and omits immutable-update triggers on both `acceptance_criterion_verdict` and `review_finding`. Exact physical constraint inventory remains incomplete.
- The three V0.9 named omissions are corrected at the targeted identification/classification level; C-1 remains OPEN.
- C-1…C-5 and evidence-contract drift remain OPEN; O-01 undecided; m-01 implementation gate and O-02 remain open.
- Recommended next step: V0.11 documentation-only correction and fresh targeted independent review. No Owner Acceptance or implementation authorization.
- No ai-pm source, SQL/DDL/migration, API, test, PR, merge, release or deployment changes.


## 28. V0.11 documentation remediation delivered — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.11](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.11.md), blob `a1a828ffb0c182767df1b5a40146477941e886ba`.
- Remediation input: V0.10 independent review NEEDS REVISION.
- Added the nullable `acceptance_criterion_verdict.decided_by → core.principal(id)` FK to the exact known FK inventory.
- Added `trg_criterion_verdict_immutable BEFORE UPDATE` and `trg_review_finding_immutable BEFORE UPDATE`, both invoking `delivery.forbid_row_update()`.
- Recorded the function body behavior: it raises an exception identifying `OLD.id`, `TG_TABLE_SCHEMA`, and `TG_TABLE_NAME`, rejecting UPDATE.
- Rechecked source baseline: ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; baseline blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- [V0.11 targeted independent review request](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) is pending.
- Targeted corrections only; C-1 remains OPEN pending complete schema/consumer census. C-2…C-5 and Evidence Contract Drift remain OPEN; O-01 undecided.
- No Owner Acceptance or implementation authorization. No ai-pm source/schema/API/test changes, PR, merge, release or deployment.


## 29. V0.11 targeted independent review — PASS WITH CONDITIONS — 2026-12-25

- Report: [DEV-REVIEW-140 V0.11](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.11.md).
- Exact candidate blob: `a1a828ffb0c182767df1b5a40146477941e886ba`.
- Rechecked ai-pm source HEAD: `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; baseline blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- Verdict: **PASS WITH CONDITIONS** (0 Critical / 0 Major / 0 Minor / 0 Observation).
- V0.10 M-01 closed within targeted scope: nullable `decided_by` principal FK, both immutable-update triggers and `delivery.forbid_row_update()` behavior verified.
- C-1…C-5 and Evidence Contract Drift remain OPEN; O-01 undecided; O-02 open; acceptance actor mismatch remains an implementation conformance gate.
- No Owner Acceptance or implementation authorization. No ai-pm source/schema/API/test changes, PR, merge, release or deployment.


## 30. C-1 / Evidence Contract Drift 只读预盘点 — 2026-12-25

- 预盘点报告：[DEV-TASK-140 C-1 与 Evidence Contract Drift 只读预盘点](../评审/DEV-TASK-140-C1与Evidence-Contract-Drift只读预盘点-2026-12-25.md)。这是第一轮 source preflight，不是完整 C-1 census 或独立评审。
- ai-pm 最新 master HEAD 再核验仍为 `277ff0b1922eb575d683e40dbe50e9477ebc1f26`。
- 确认 Task Product beneficiary REST 与应用写路径仍以 Project 为前置，并把 Project provenance 写入 `task_product`；Product Acceptance REST 传当前 principal，但应用服务仍有可传入 `accepted_by` 的接口，需要完整调用方审计。
- 确认 Task repository binding GET/POST/DELETE 仍 Project-scoped；Run APIs 是 Project execution surfaces。Task create handler 的可选 `project_id` 不构成 Product-native 创建已实现的证据，应用服务与其他创建入口仍需追查。
- 确认 migration 0070 `work_package_evidence` 的 `evidence_id/evidence_revision_id/evidence_uri/content_hash/authority_status` 字段形态，与 Owner-approved DEV-PLAN-006 V0.2 / DEV-PLAN-004 V0.4 的 typed opaque source keys、adapter contract 与 validation receipt 契约存在 schema-level drift。
- C-1、C-2 与 Evidence Contract Drift 均保持 OPEN；本报告未证明所有 writer/reader/consumer，也未设计数据转换或回填。
- 未修改 ai-pm；未创建 PR；未执行 migration/backfill/API/test/merge/release/deploy。O-01 未裁决，Owner Acceptance 与实现授权均未发生。


## 31. C-1 第二轮源码盘点与 Evidence Contract Drift 核验 — 2026-12-25

- 报告：[C-1 第二轮源码盘点与 Evidence Contract Drift 核验](../评审/DEV-TASK-140-C1第二轮源码盘点与Evidence-Contract-Drift核验-2026-12-25.md)。ai-pm master 最新 HEAD 重新核验为 `277ff0b1922eb575d683e40dbe50e9477ebc1f26`。
- 当前 Task 根表仍为 Project-rooted：`project_id NOT NULL`；`pm_write::create_task` 拒绝缺省 Project。正式创建至少有 REST/Discovery 共用服务、命令执行器直接 INSERT、TaskPlan materialize 直接 INSERT 三条路径，必须统一 Owner/Project 规则。
- 当前 WorkPackage 领域相关表族在 migrations 0068/0070/0071/0072/0073 共 23 张，均 Project-scoped；0074 只扩展 Milestone Acceptance 两表。0068 `work_package_task` 复合 FK 强制 Task 与 WorkPackage 同 Project，跨 Project membership 当前不可表示。
- 当前 Task REST、WorkPackage API 和 MCP Task execution tools 均以 Project/Run 为授权边界；MCP list/claim 明确需要 project_id，Run Context/Progress/Submit 需要 Run + lease。
- `task_product` 当前还参与 Run Claim Product 状态门禁与 Task Completed Product Acceptance 门禁；其目标转为 beneficiary-only 时，这两种运行语义需显式裁决。
- Product Acceptance service 仍接受独立 `accepted_by` 参数，成员校验和落库使用该值，而审计 actor 来自 `actor`；REST 当前传同一 principal，但内部服务没有强制二者相等。
- Evidence Contract Drift 已从 schema 扩展到运行时：evidence registration 直接信任调用方输入；evaluation 只以未失效证据存在作为骨架支持条件；evaluation-evidence receipt 列未由 writer 填充；Milestone Acceptance evidence 也直接持久化调用方输入且无 receipt 字段。
- C-1、C-2、C-3、C-4、C-5 与 Evidence Contract Drift 仍 OPEN；本轮是已核验子集，尚未完成 0001–0075 全迁移、全部 writer/reader/consumer/route/trigger/RLS 的 exhaustive census。
- 无 ai-pm 写入；无 migration/backfill/API/test/PR/merge/release/deploy。O-01 未裁决；Owner Acceptance 和实现授权未发生。


## 32. O-01 Owner decision — Option A approved — 2026-12-25

- Owner decision: Product Acceptance is bound to the exact Task Revision.
- When a new Task Revision is created, prior acceptance remains immutable history for its original revision and does not satisfy the current-revision acceptance gate.
- Each required Product must re-accept the current revision through an authenticated human Product Member; Agent/service actors cannot substitute.
- Historical records are never silently rebound, deleted, or assigned fabricated revision identities.
- Design candidate: [V0.12](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.12.md). This resolves O-01 as a business decision only; C-1…C-5/Evidence Contract Drift and implementation conformance remain open. Overall Owner Acceptance and implementation authorization are not granted.


## 33. V0.12 targeted independent review — NEEDS REVISION — 2026-12-25

- Report: [DEV-REVIEW-140 V0.12](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.12.md).
- Exact candidate blob: `c214f4e400db74ab8a655b80d8ef28af5a2b1c32`.
- Source HEAD rechecked: ai-pm `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; inspected `task_products.rs` blob `53fd8e692b68f4ad82268a93c37f976ce55e1eed`, migration 0045 blob `af81384aafefc535100a2af85184b13d2adba40c`, migration 0042 blob `024ad98e84e77540c31d4a52554d6c9ddf64f228`.
- Verdict: **NEEDS REVISION** (0 Critical / 1 Major / 2 Minor / 0 Observation).
- M-01: exact-Revision acceptance is an approved business rule, but target persistence does not yet require a non-null exact revision for new acceptance or define tenant-safe same-Task Revision FK; current `acceptance_gate` checks only latest result, not equality with `current_task_revision_id`; writer accepts null revision.
- m-01/m-02: stale O-01 metadata remains in candidate §2/header; review-request header still labels V0.11 current.
- O-01 is DECIDED — Option A approved. This finding does not reopen the Owner decision.
- C-1…C-5, Evidence Contract Drift and O-02 remain OPEN; acceptance actor identity mismatch remains an implementation conformance gate.
- Recommended next step: V0.13 documentation-only remediation and fresh targeted review. No ai-pm implementation, schema, API, migration or test changes; no Owner Acceptance or implementation authorization.


## 34. V0.13 documentation remediation delivered — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.13](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.13.md), blob `ada380922e523c55d7ce8e917bde9109c4819c24`.
- Remediation input: V0.12 targeted independent review NEEDS REVISION (0 Critical / 1 Major / 2 Minor / 0 Observation).
- M-01: specified non-null exact current Revision for every new formal acceptance; tenant-safe same-Task composite Revision FK anchor; current-Revision-only latest-decision gate; legacy null/unverifiable Revision exclusion; Task-first lock/freshness contract for acceptance, revision advancement and completion.
- m-01: corrected current O-01 disposition to Owner-approved Option A; retained prior undecided state only as historical context.
- m-02: review request header now identifies V0.13 as current and V0.13 targeted review as pending; V0.11/V0.12 results remain historical.
- O-01 remains DECIDED. The candidate is documentation-only and does not assert implementation conformance.
- C-1…C-5, Evidence Contract Drift and O-02 remain OPEN; actor identity mismatch remains an implementation conformance gate.
- [V0.13 targeted independent review request](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) submitted.
- No ai-pm source/schema/API/test/migration changes, PR, merge, release or deployment; no Owner Acceptance or implementation authorization.


## 35. V0.13 targeted independent review — PASS WITH CONDITIONS — 2026-12-25

- Report: [DEV-REVIEW-140 V0.13](../评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.13.md).
- Exact candidate blob: `5e6a53df57ea53155dfa0a1cf488d4b55e689fd3`.
- Source HEAD rechecked: ai-pm `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; migration 0045 `af81384aafefc535100a2af85184b13d2adba40c`; migration 0042 `024ad98e84e77540c31d4a52554d6c9ddf64f228`; `task_products.rs` `53fd8e692b68f4ad82268a93c37f976ce55e1eed`.
- Verdict: **PASS WITH CONDITIONS** (0 Critical / 0 Major / 0 Minor / 0 Observation). V0.12 M-01, m-01 and m-02 closed within targeted review scope.
- V0.13 defines non-null exact Revision for new formal acceptance, tenant-safe same-Task composite FK, current-Revision-only gate, legacy-unbound exclusion, and Task-first write freshness/concurrency requirements.
- Existing source remains nonconformant: current gate does not compare against current Revision and current write path accepts nullable Revision; actor identity mismatch also remains an implementation gate.
- C-1…C-5, Evidence Contract Drift and O-02 remain OPEN. This targeted review is not exhaustive and does not close those conditions.
- No ai-pm implementation/schema/API/test changes; no Owner Acceptance or implementation authorization.


## C-1 第三轮源码盘点 — Product Acceptance / Task Revision 读写链 — 2026-12-25

- [第三轮源码盘点报告](../评审/DEV-TASK-140-C1第三轮Product-Acceptance与Task-Revision读写链盘点-2026-12-25.md) 已提交；ai-pm master HEAD 再次核验为 `277ff0b1922eb575d683e40dbe50e9477ebc1f26`。
- 补齐一个纵向证据切片：0042/0045 DDL → REST route/handler → 唯一生产 acceptance INSERT → Completed gate → traceability reader；另盘点 Revision snapshot helper 的正式 callers 与已命中的 Revision consumers。
- 新确认：0045 acceptance Revision 可空、无 Revision FK/tenant+Task+Revision 复合约束、accepted_by 无 principal FK；0042 缺少 tenant+Task+Revision 唯一锚，Task current pointer 仅单列 FK。
- 新确认：REST DTO 允许省略 task_revision_id；service 不锁 Task、不核验 Revision 归属/current pointer；acceptance_gate 忽略 Revision，仅取每 Product 最新 result；traceability 聚合读面未投影 task_revision_id。
- 新确认：service 的 accepted_by membership subject 与 AuditActor 可不相等；NULL accepted_by 会被写成 NULL；platform_flow source 仍强制 human actor，未发现可信 platform caller。当前 REST handler 自身传同一 principal，不等于 REST 已暴露身份伪造。
- C-1 仍 OPEN：本轮只完成 Product Acceptance / Revision 纵向切片，尚未完成 0001–0075 全 migration、全 Task/Project/Run 读写者、全部 REST/MCP routes、RLS/triggers/functions 与测试矩阵 census。Evidence Contract Drift、C-2…C-5、O-02 仍 OPEN；O-01 Option A 保持已决定。
- 无 ai-pm source/schema/migration/API/test 变更；无 PR、merge、backfill、release、deployment；无 Owner Acceptance 或实现授权。


## C-1 第四轮 Migration 全量与领域路由/消费者盘点 — 2026-12-25

- [第四轮盘点报告](../评审/DEV-TASK-140-C1第四轮Migration与领域路由消费者盘点-2026-12-25.md) 已提交。ai-pm pinned HEAD 仍为 `277ff0b1922eb575d683e40dbe50e9477ebc1f26`；Git tree 核验到 75 个 migration SQL 文件，0001–0075 连续且 tree 未截断。
- 核验 Project-scoped Task/Requirement/Milestone 基线、Task/Run 下游表族、0038–0047 Product/Link/Membership/TaskProduct/Acceptance、0042/0045、0050 Task code trigger、0068–0074 WP/Evidence/Evaluation/Milestone Acceptance/Traceability/Defect schema evolution。
- 确认 Task.project_id 当前 NOT NULL，Task code unique 以 Project 为键；多个 Task/Run/Review/Continuation/Repository/Policy/Authorization/Waiting/Outbox consumers 依赖 Project。Product-native Task 不是 nullable 一列就能完成。
- 确认 migration 中无 RLS policy；租户隔离实际依赖 tenant/project columns、复合 FK/唯一锚和应用读写 predicate。触发器主要分布在 Design/Plan/Run Event/Docproc/ProjC/Proposal guards，Task 直接 trigger 是 0050 fill_task_code；0068–0074 未发现新 trigger。
- 盘点主要 REST surfaces：Product、Task Product/Acceptance、WorkPackage、WP Traceability、Requirement、Milestone Acceptance、Issue Defect Triage；当前 WP/Task Product/Acceptance 均要求 Project 可见性，Product Membership 不授予 Project access。MCP 未发现 WP/Product Acceptance 工具路由。
- 本轮覆盖 migration/schema evolution 与主要领域 REST/应用服务，不等于全 425 Rust 文件、全部 SQL 读写者、全部 REST/MCP method/path、动态 SQL 与测试矩阵全量闭环。
- C-1 继续 OPEN；C-2…C-5、Evidence Contract Drift、O-02 继续 OPEN；O-01 Option A 保持 Owner 已决定。无 ai-pm source/schema/API/test/migration 变更，无实现、PR、merge、release、deployment、Owner Acceptance 或实现授权。


## 36. Alpha 复杂度收敛审查 — 2026-12-25

- 报告：[DEV-TASK-140 Alpha 复杂度收敛审查](../评审/DEV-TASK-140-Alpha复杂度收敛审查-2026-12-25.md)。
- 结论：此前把全仓兼容设计所需的穷尽证据与 Alpha 最小交付条件混为一体，导致审查范围持续膨胀。建议停止 Round 5 全仓调用者普查，改为只审计 Alpha 实际变更触及的表、读写路径、REST、projection、worker 与测试。
- 必须保留：Task Owner XOR 与可空执行 Project；Product-owned WP 可跨 Project 组织 Task；Product/Project 权限隔离；Product-native Task 绑定有效 Product–Project link 后才能 Ready/Run；task_product beneficiary 语义独立；正式 Product Acceptance 由真实 Product Member 对 exact Task Revision 验收；历史数据不推断式回填。
- 收敛/推迟：全仓 425 Rust 文件穷尽 census、全量 MCP/后台调用矩阵、全平台 Evidence 契约统一、全历史 backfill、全系统锁序证明与旧 API 删除计划。它们仅在 Alpha 实际触及相应路径或后续需要时重新打开。
- Alpha 设计冻结前的最小证据：变更面清单、四边界授权矩阵、受影响事务并发测试、失败安全迁移方案、Product 文档稳定身份/路径、Evidence 来源身份与授权的最小契约。
- 本报告是待 Owner 确认的范围建议，不改变 O-01 Option A，不构成 V0.13 Owner Acceptance，也不授予 ai-pm 实现授权。
- 本轮只更新 dev-ai-om 治理文档；未修改 ai-pm 源码、SQL/DDL、API、测试或运行数据。


## 37. V0.14 Alpha 收敛候选 — 2026-12-25

- 新候选：[Product-owned WorkPackage V0.14 Alpha](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.14-Alpha.md)。
- V0.14 将 V0.13 的详细候选收敛为 Alpha 实施基线：保留 Task Owner XOR、可空 Project execution context、Product-owned 跨 Project WorkPackage、Product/Project 授权隔离、执行绑定门槛、task_product beneficiary 独立语义、exact-Revision Product Acceptance 和历史兼容。
- 全仓 425 Rust 文件普查、平台级 Evidence 统一、全历史 backfill、全系统锁序证明、全量未触及 MCP/worker/admin/import census 与完整旧 API 删除计划不再作为 Alpha 前置条件；实际触及路径仍须提供安全证据。
- V0.14 明确实现前仍需的有限交付：touched-surface matrix、四边界授权测试、受影响事务并发测试、失败安全迁移、Evidence 最小来源授权契约、Product/WP 稳定文档身份。
- V0.14 为 DRAFT / NOT OWNER-ACCEPTED。该候选不构成实现授权；ai-pm 源码、SQL/DDL、API、测试和运行数据未修改。

## V0.14 Alpha bounded independent review — NEEDS REVISION — 2026-12-25

- [V0.14 Alpha 有界独立评审报告](../评审/DEV-REVIEW-140-V0.14-Alpha有界独立评审报告-2026-12-25.md): **NEEDS REVISION** (Critical 0 / Major 1 / Minor 1 / Observation 1); exact candidate blob `7efd874fae0e0ab6bd9a4e9b24f7db725e8c7679`.
- Owner clarified that Alpha does not need to retain historical business data. M-01: V0.14 §§2.4/4/5/9 and this task's §§3/4/6 still require historical row preservation, legacy Acceptance classification, old-record readability and history-preserving migration. These must be removed/re-scoped; governance documents and migration audit trail remain distinct from application business rows.
- m-01: define behavior when Product–Project link is withdrawn after an already-bound Task exists.
- Core Alpha domain boundaries and exact-Revision Acceptance remain coherent. No ai-pm source/schema/API/test/runtime data changed. Owner Acceptance pending; implementation unauthorized.


## 25. V0.15 Alpha remediation and Owner clarifications — 2026-12-25

- V0.14 independent review result: **NEEDS REVISION** (0 Critical / 1 Major / 1 Minor / 1 Observation); report remains immutable historical evidence for V0.14 blob `7efd874f`.
- V0.15 candidate: [Product-owned WorkPackage V0.15 Alpha](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.15-Alpha.md), created by governance commit `59369055bdfa224355dd04f4e923e503a01703c6`.
- Owner clarification: historical application business data does not need to be retained for Alpha. No old WorkPackage/Task/Acceptance/beneficiary/Evidence rows, legacy-unbound Acceptance cohort, history parity, backfill, dual-read or dual-write requirement is imposed. Governance documents, decisions, review reports and Git/deployment audit history remain governance evidence and are not application business data.
- Cutover must still define fresh bootstrap vs controlled destructive reset, exact data-loss boundary, preconditions, operator confirmation, operational backup/restore and failure recovery, deployment sequencing and post-cutover validation. Do not rewrite already-applied migration history.
- Product–Project link withdrawal after Task binding: blocks future bindings only; already-bound Tasks retain their execution Project. Every Project resource/action continues to require the existing Project authorization; Product membership grants no Project access.
- V0.15 is DRAFT / NOT OWNER-ACCEPTED. Implementation remains unauthorized.


## 26. Owner confirmation — no users / no historical business-data retention — 2026-12-25

Owner explicitly confirms: the product has no users and remains under development. **No historical application business data needs to be retained.** This applies to all designated application business data, not only selected DEV-TASK-140 tables. Alpha may recreate the database or perform a controlled destructive reset; no historical business-data migration, compatibility layer, legacy classification, backfill, dual-read or dual-write is required. This supersedes earlier candidate/task wording that suggested historical business-row preservation or mandatory history compatibility. It does not authorize implementation by itself. Any implementation cutover must still state its exact reset boundary, environment scope, operator confirmation, deployment sequencing, operational recovery and post-reset validation. Already-applied migration history, governance decisions/reports, Git history and required deployment/audit evidence remain intact.

O-01 Option A remains the rule for acceptance decisions on the current post-cutover dataset: every formal acceptance binds to the exact Task Revision and only that revision's approval satisfies its gate. It does not create an obligation to retain pre-cutover Acceptance rows.

## 26. V0.15 Alpha bounded consistency re-review — PASS WITH CONDITIONS — 2026-12-25

- Candidate exact blob: `d4489ad061da89bac3bccd18d1827322f0705107`.
- Source baseline rechecked: ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`, matching the candidate pin; no source implementation audit was performed in this review.
- [V0.15 Alpha 有界复审报告](../评审/DEV-REVIEW-140-V0.15-Alpha有界复审报告-2026-12-25.md): **PASS WITH CONDITIONS** — Critical 0 / Major 0 / Minor 2 / Observation 2.
- V0.14 M-01 historical business-data retention mismatch is closed in V0.15 candidate design; m-01 Product–Project link withdrawal semantics are defined. Exact-Revision Acceptance and four authorization boundaries remain coherent at design-contract level.
- Minor conditions: explicitly test link withdrawal (future binding rejected; existing binding retained; no automatic suspension/unbinding; Project authorization independently enforced); clarify that “full cutover program” out of scope does not waive the bounded Alpha reset/cutover plan.
- This was a same-assistant bounded consistency review, **not an independent external review**. Independent-review gate remains pending external confirmation.
- C-1…C-5 and Evidence Contract Drift remain open/deferred as scoped; §11 design-freeze deliverables remain required.
- V0.15 remains DRAFT / NOT OWNER-ACCEPTED; implementation remains NOT AUTHORIZED. No ai-pm source/schema/API/test/migration/runtime data changes, PR, merge, release or deployment.

## 27. V0.15 Alpha design baseline — Owner ACCEPTED WITH CONDITIONS — 2026-12-25

- Decision: [V0.15 Alpha 设计基线 Owner Acceptance](../治理/DEV-DECISION-140-V0.15-Alpha设计基线Owner-Acceptance-2026-12-25.md).
- Accepted candidate exact blob: `d4489ad061da89bac3bccd18d1827322f0705107`.
- The Product Owner explicitly accepted this exact V0.15 candidate as the DEV-TASK-140 Alpha design baseline and authorized focused implementation planning.
- The candidate file/blob remains unchanged as the exact reviewed artifact; the Owner decision is recorded separately to preserve review-target integrity.
- The two Minor review conditions and V0.15 §11 design-freeze deliverables are carried into the focused implementation design/evidence plan. Same-assistant review is not represented as independent review; any separately required external review remains a distinct quality gate.
- Authorized: implementation planning, touched-surface matrix, bounded reset/cutover plan, test/evidence plan and preparation of an implementation authorization proposal.
- Not authorized: ai-pm source/schema/DDL/migration/API/test/runtime-data changes, destructive reset/bootstrap execution, implementation PR/merge, deployment or release.
- No historical application business data retention is required; governance records, Git history, applied migration history and required operational audit evidence remain protected.

## 39. Alpha 实现规划 V0.1 交付 — 2026-12-25

- 交付物：[DEV-TASK-140 Alpha 实现规划 V0.1](../计划/DEV-TASK-140-Alpha实现规划-V0.1.md)（Proposed，待 Owner 审查与实现授权）。
- 设计基线：V0.15 blob `d4489ad061da89bac3bccd18d1827322f0705107`（HEAD 逐字校验一致）；Owner Acceptance 条件（DEV-DECISION-140 §2）四项全部承接（§0.1 映射表）。
- 源码基线：ai-pm `origin/master @ 277ff0b1922eb575d683e40dbe50e9477ebc1f26`（2026-12-25 SSH fetch 实取；与 V0.15 pin 及 C-1 四轮盘点锚一致，该提交为 docs-only）。有界实盘点（3 路并行，只读 detached worktree）覆盖 Task 四条创建路径/唯一状态入口/Run 门禁/Revision/Acceptance 链、WP 23 表族与 REST/投影/Worker/MCP 面、组织模型/授权谓词/Evidence 链；关键新证据：`delivery.task` 无 owner 列且 code 唯一键为 `(project_id, lower(code))`（0050 触发器）、acceptance writer 不锁 Task 不校验 Revision、`require_product_visible` 不存在、IV-ACCESS-001 未实现、Evidence 登记无来源授权校验。
- 规划要点：Change Surface Matrix（十层）、目标持久化设计（Task Owner XOR + 可空执行上下文 + product code 命名空间、WP 23 表 Product 锚处置矩阵（0071 Milestone 族不动）、exact-Revision Acceptance（Task 根锁 + 复合 FK + current-Revision 门 + accepted_by≡actor）、task_product provenance 可空、Evidence 最小来源授权（登记+使用双点）、`ai.project_document` Product 投影扩展）、四边界授权映射（`require_product_member` 新谓词 + IV-ACCESS-001 读/写分层调和，待 Owner 追认 R-02）、Fresh bootstrap 切换方案（精确丢弃边界 = ai-pm 应用库全部业务 schema；`_sqlx_migrations` 链重放重建；SEM 库不触碰；备份/二次确认/失败恢复/部署顺序/冒烟验证全链）、14 族测试计划（含 m-01 撤回四行为 TC-05）、T-01…T-08 任务拆分与依赖图。
- 复审条件承接：m-01 → TC-05；m-02 → §7.0 显式声明；O-01 → §11 独立评审门禁（本文档与 V0.15 均待独立评审）；O-02 → §3 本轮实盘点。
- **Implementation Authorization: NOT GRANTED。** 未修改 ai-pm 任何源码/SQL/migration/API/测试/运行数据；未执行任何 reset/bootstrap/deployment。

## 40. 独立评审状态核验 — 2026-12-25

- 报告：[DEV-TASK-140 独立评审状态核验报告](../评审/DEV-TASK-140-独立评审状态核验报告-2026-12-25.md)（GitHub 只读核验 + blob 精确锁定 + 治理一致性检查）。
- 结论：**V0.15 外部独立评审 PENDING — EXTERNAL INDEPENDENT REVIEW NOT FOUND**（现存 V0.15 有界复审为 same-assistant，不满足门禁）；**实现规划 V0.1 独立评审 PENDING — INDEPENDENT PLANNING REVIEW NOT FOUND**（目标 blob `7b9d00675867fd2b4386a446e291e25f78b1ccb4` @ `773680e1`，交付以来零评审）。
- 治理一致性：V0.15 blob `d4489ad0…` 与 DEV-DECISION-140 blob `09e3d511…` 未变；2 Minor/O-01 承接未遗漏；规划完成未被误认为实现授权；dev-ai-om `773680e1` 后零新提交 + ai-pm master 仍 `277ff0b1`（T-01…T-08 未启动，双重证明）；历史证据零覆盖。
- Issue #52 状态：OPEN，仅 1 条评论（交付反馈 `issuecomment-8053672972`，2026-12-25T02:40:00Z），无专家响应/接单记录；催促评论草案已写入核验报告 §10.4，**未发布，待 Owner 决定**。
- 实现授权申请前置门禁未闭合（两项独立评审 + 规划 R-02 Owner 追认）。**Implementation Authorization: NOT GRANTED。**

## 41. Alpha 全量实现交付 — 2026-12-25

- **Owner 实现授权（2026-12-25，dispatch 明示）**：不再等待两项独立评审作为启动前置（两项评审仍 PENDING——V0.15 外部独立评审、实现规划 V0.1 独立评审——保持未完成状态，不得伪造结论）；授权至实现 + PR/CI 验证为止，**不含 merge/deployment/release**。
- **交付**：ai-pm **PR #86** <https://github.com/Idevance/ai-pm/pull/86>（`feat/dev-task-140-alpha-product-workpackage`，base master @ `277ff0b1`，推送 tip `57fa240e`，约 20 个实现提交）。
- **T-01…T-08 完成情况**：T-01/T-02/T-03 迁移（0076 owner XOR+可空上下文+PT 段 / 0077 WP 23 表 Product 锚+membership 全局唯一 / 0078 exact-Revision acceptance+beneficiary+Evidence 来源+投影 scope）；T-04 域/服务（unbound 拒绝×4 入口+绑定服务+TaskReadyHandler 防御+audit NULL 变体）；T-05 acceptance 重写（Task 根锁+actor≡accepted_by+current-Revision 门+owner∪beneficiary）；T-06a/b WP 全族 Product 化+Evidence 来源授权+Product 写锁/白名单；T-07 REST/DTO/谓词+IVP-AI-PM-HTTP-001 §7 随迁；T-08 cutover runbook 包（工具就绪，**执行未授权**）。
- **关键决策（ADR 级）**：① 不建 owner 列唯一锚（无消费者）；② PT- 前缀产品 code 段；③ `work_package_task` PK=(tenant,task) 承载每 Task 一 WP；④ Product-scope 文档不写 `ai.document_revision`（Project 键未放宽），修订唯一台账=work_package_revision（V0.15 §7 最小适配器扩展条款）；⑤ Evidence 来源授权 scope 通道化留增量（fail-closed）；⑥ PA-07 product tasks 反查路由语义退役（旧列集运行期破损）；⑦ guard-pm-api-sql.sh 为本地工具非 CI 门禁（分支前既有红灯维持，apps 直写 SQL 沿仓内风格）。
- **偏差/风险**：`POST /v1/pm/projects/{id}/work-packages` 退役（前端需迁移）；`GET /v1/pm/products/{id}/tasks` 语义更换；数据承载环境不可直接应用 0076+（空表前提，runbook §7）；规划 R-02（读面授权分层）仍待 Owner 追认。
- **验证证据（本地）**：迁移冒烟（scratch 库全链重放+XOR/PT 行为）；全量 debug 套件 1883 用例 = 1882 绿 + 1 runner 时序闪失（crate 零改动、隔离复现通过、crate 全量 53/53）；分 crate 全绿（765/588/111/182/37/53）；rustfmt 变更文件门禁绿（117 文件）；既有测试适配 87 文件零删除零 ignore；release 全量套件结果随 CI 评论补录。CI：PR #86 流水线（结果补录）。
- **两项独立评审仍未完成（PENDING，事实登记）**；R-02 追认仍开放。**最终 merge / cutover 执行 / deployment / release：未授权。**
- **合流处置补录（同日）**：master 在 PR 期间并入 Goal-chat 栈（新增迁移 0076/0077/0078_goal_chat_*），与本分支迁移编号碰撞（首轮 CI `integration` 失败 = `_sqlx_migrations` version 76 重复键；干净 postgres:16 复现确认代码无涉）。处置：迁移重编号 **0079/0080/0081**（guard 白名单/cutover runbook 引用随迁）→ rebase origin/master `5be8ccd8`（零冲突，13 提交）→ Goal-chat 合流适配 4 文件（`goal_chat/domain_object.rs` 解析器改 active-link/owner 谓词；goal_chat_domain_context/human_attention app+api 测试种子补 owner 列 + WP Product 夹具 + active link）→ force-push tip **`84aaefca`**。合流后验证：全量 debug **1982/1982 全绿**（含 master 新增 ~100 用例）；rustfmt 门禁 PASS。协议 §7 编号引用以 PR 评论（issuecomment-8058151811）为准。 CI 补录：force-push `84aaefca` 后两条流水线 **conclusion=success**（[Full CI tier-2](https://github.com/Idevance/ai-pm/actions/runs/51737993949) 全 job 绿 + [Blast Radius](https://github.com/Idevance/ai-pm/actions/runs/51737993956) unit/integration 双绿）；确认评论 issuecomment-8058405922。
- **Owner「授权，go」执行（同日）**：PR #86 经 fast-forward 合并 master（`5be8ccd8..84aaefca`，GitHub state=MERGED，mergeCommit=84aaefcac08d）；分支与 worktree 按清理惯例删除（本地分支/远端分支/ai-pm-impl-140 worktree/target 缓存，独立核验全空）。10.1.1.20 目标机路径 B 构建完成：`aipm/pm-api:git-84aaefca`（272MB）/ `aipm/pm-worker:git-84aaefca`（103MB）/ `aipm/ai-pm-worker:git-84aaefca`（224MB）三镜像就绪（github 窗口重试环内通过）；cutover 前置完成——env×2 + coder 全库 pg_dump 备份（sha256 `6a8995cb372f…`）、重置边界定稿（ai-pm 13 schema + public._sqlx_migrations；public 的 iam_*/token_* 与 pgcrypto 保留）、`cutover-dev140.sh` 一段式脚本备妥（CONFIRM 二次确认短语硬门禁）。**cutover 执行（DB 重置+镜像切换）暂未运行，待 Owner 单独确认执行。**
- **Owner「先部署」→ cutover 执行完成（2026-12-25，控制会话登记）**：并发会话已于当日 15:05–15:14 先期执行 cutover 主体（coder 库重置+全量重放+三镜像切换；执行全文落部署机 `/opt/idevance-alpha/idevance/compose/DEPLOY-RECORD-2026-12-25.md`）。控制会话部署代理到场后**未重复执行**，逐项独立核验并收尾：① 备份——既有 pre-cutover dump sha256 复算与 140 线声称逐字一致（782KB，1632 TOC），另新做 coder-post-cutover 现态与 **sem 库首份独立备份**（均 `pg_restore --list` 验证，`~/db-backups-20261225/`）；② 终态核验——三服务 `git-84aaefca`（pm-api healthy、restarts=0）、`_sqlx_migrations` **81/81 success（max=81；v79 owner execution context / v80 work package product anchors / v81 acceptance revision evidence projection，与重编号面一致）**、pm-api 全日志 ERROR=0；③ 前端对齐 ai-pm-frontend main `02a9897`（本机构建一次通过、env 改前备份、healthy、download manifest 逐字节未变）；④ 探针——SPA/login/manifest 200、`:8092/gw/v1/pm/health` 200、products 无令牌 **401 边界保留**、`:3000/health` 200、SEM 心跳 7s fresh + 双向 TCP×2（sem/gateway/iam/token 全程零触碰）；⑤ 回滚预案落纸（env 备份三组 + 双 dump）；⑥ 部署记录 `deploy` 仓 `records/DEPLOY-RECORD-2026-12-25-cutover-84aaefca.md` 本地提交 `2655d98`（**未 push**——deploy 仓无 push 授权惯例，待 Owner）。异常登记：并发会话首轮重置静默失败（docker exec 缺 `-i`，heredoc 未入容器）已自修复并经独立核验终态正确；容器内 busybox `wget localhost` IPv6 假阳性（healthcheck 走 127.0.0.1 每 15s 均绿）。登记态遗留：带令牌运行时走查与 `/api/mcp` 带令牌验证未执行（后续验证项）；旧镜像 ba90129/5be8ccd8 保留作回滚依赖。Actor：并发执行会话 + 控制会话部署代理；记录：控制会话。
