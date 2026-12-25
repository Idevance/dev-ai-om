# result/DEV-TASK-140 — Product-owned WorkPackage 领域与持久化兼容设计

- Task: [DEV-TASK-140](../../docs/开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Governance issue: [dev-ai-om#52](https://github.com/Idevance/dev-ai-om/issues/52)
- Status: **V0.14 Alpha bounded review NEEDS REVISION; Owner clarified no historical business-data retention; O-01 Option A decided; C-1…C-5 / Evidence Contract Drift remain bounded/open; Owner acceptance pending**
- Source branch: `docs/dev-task-139-product-centric-frontend-ia`
- Parent coordination: DEV-TASK-139 (documentation maintained directly on `main`; accidental PR #51 closed unmerged).

## Artifacts

| Artifact | Purpose | Status |
|---|---|---|
| [Product-owned WorkPackage design candidate V0.1](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.1.md) | Historical initial candidate | Superseded |
| [Product-owned WorkPackage design candidate V0.2](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.2.md) | Prior Product-owned WorkPackage candidate | Historical; independent review PASS WITH CONDITIONS applies only to V0.2 |
| [Product-owned WorkPackage design candidate V0.3](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.3.md) | Revised Task owner fields and optional execution context | DRAFT; targeted independent review pending |
| [V0.5](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.5.md) | Product-root schema/API, Run Gate and Task Product Acceptance remediation candidate | DRAFT / NEEDS REVISION; review report V0.4 |\n| [DEV-REVIEW-140](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) | Independent design review request | V0.5 targeted review requested |

## Verification status

- Owner principle: confirmed in conversation 2026-12-24.
- Existing approved specification and merged implementation: historical project-scoped baseline; compatibility audit required.
- Exact-head source audit: partial at ai-pm `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; confirmed project-scoped WorkPackage tables/API, same-project Task FK and REST assignment rejection; Product–Project N:M and separate Task→Product business-beneficiary `task_product` relation also verified; full migration compatibility audit remains pending.
- Independent review: pending.
- Owner acceptance of technical amendment: pending.
- Implementation authorization: **not granted**.


## Audit extension — 2026-12-24

- Approved-plan reconciliation: DEV-PLAN-002 V1.1 is Project-scoped and remains historical approved baseline; DEV-PLAN-006 V0.2 adds evidence/evaluation tables but does not change aggregate scope; DEV-PLAN-003 V0.3 remains proposed. Exact blob SHAs and implications are recorded in [DEV-TASK-140](../../docs/开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md) §14.
- Migration 0069 blob `821b631246df8609d28712fc77db1a89e691e9db` only extends the shared `ai.project_document` type and knowledge-write command allowlists; it does not establish Product ownership.
- ai-pm HEAD check: `277ff0b1922eb575d683e40dbe50e9477ebc1f26` was the newest commit returned on 2026-12-24.
- Test audit: application test blob `8806737c387afe9d7f96f758d5b82b081ba222c2` covers same-Project primary assignment/idempotency/conflict; API test blob `c646589f933101c81a30c3c3272c23a66c7b8df3` has a misleading `cross_project_work_package_is_404` name but asserts 200 for the WorkPackage GET. The REST handler's cross-Project Task rejection is explicit in source blob `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638`, but the rejection branch lacks a direct test in the inspected tests.
- Remaining: full 18-table FK/index inventory and tests/routes; final shared-Task policy; Requirement/Milestone reference scope; evidence authorization; Product Git document adapter; historical mapping and rollout. Independent review remains pending; no implementation authorization.


## V0.2 candidate and complete inventory audit — 2026-12-24

- Current candidate: [Product-owned WorkPackage V0.2](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.2.md). V0.1 retained as history.
- Independent review request updated: [DEV-REVIEW-140](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md), now targets V0.2. Reviewer not assigned; no independent verdict yet.
- Critical inventory reconciliation: migrations 0068/0070/0071 create 18 tables; migration 0072 creates 3 additional traceability tables. Actual current WorkPackage-related migration inventory is 21 tables. V0.2 requires all 21 in the successor physical blueprint.
- Recommended 1.0 Alpha Primary Task direction: one globally unique Primary WorkPackage per delivery Task; `task_product` may still identify multiple beneficiary Products; no shared-execution relation. This is a recommendation for independent review, not an additional Owner decision.
- Current Product–Project link history preserves soft withdrawal but does not establish full historical effective intervals. Current association cannot prove legacy WorkPackage ownership.
- No ai-pm source, SQL/DDL/migration, backfill, API, Figma or runtime changes were made. Implementation remains unauthorized.


## Independent review delivered — 2026-12-24

- **交付物：** [DEV-REVIEW-140 独立评审报告 V0.1](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.1.md)（新增）。
- **版本基线：** dev-ai-om `main @ 622eb4c9`（V0.2 blob `cd4d012fcca753d50e989a0c7198424580a84822`）；ai-pm `origin/master @ 277ff0b1922eb575d683e40dbe50e9477ebc1f26`（逐文件 pinned blob 直接读取；V0.2 既有 blob 断言全部复核一致）。
- **结论：PASS WITH CONDITIONS**（工单四值刻度）。Critical 0；Major 6：R1-F01（`delivery.defect_ref` @ migration 0073 为 V0.2 清单外的第 22 张 WP 引用表）、R3-F03（撤回/赋主一致锁序未成文，TOCTOU 窗口）、R5-F01（跨表 expand 次序/幂等回滚未成文）、R6-F01（Product Git 文档投影 owner-scope 方案未决：`ai.project_document`/`ai.knowledge_write_operation`/写锁三处均 project-keyed）、R7-F01（IV-ACCESS-001 Product-context 谓词在 pinned HEAD 未实现——ai-pm 277ff0b1 为 docs-only 提交，PR #84 已关闭未合并）、R8-F01（0070 evidence 身份+intake 信任模型与 DEV-PLAN-004 V0.4 opaque key/receipt 契约漂移确认）。Minor 5、Observation 9；条件 C-1…C-5 见报告 §2。
- **核验要点：** 21 张表计数属实（9+5+4+3 逐张枚举）；无 view/trigger 关联；Primary 全局唯一与 DEV-决策-003 §17.4/DEV-PLAN-002 V1.1 §4.8 无矛盾；现实现三层拒绝跨 Project 赋主且无直接测试（误导性用例名核验属实）；`run_evaluation` 不消费 Task 完成（正向事实）；`add_task_product` 不校验 Product–Project 关联（证实两关系须独立校验）；三列唯一锚 `(tenant_id,project_id,id)` 在 task/requirement/milestone 上不存在（V0.2 §5.2 披露属实）。
- **评审请求已更新：** [DEV-REVIEW-140](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) §0 完成登记（评审人、时间、基线、结论、未决事项）。
- **下一步：** Owner Acceptance（尚未完成）；条件 C-1…C-5 作为 DEV-PLAN-004 V0.5 候选的强制输入；V0.2 两条建议补遗（R2-F01 措辞、R1-F02 逐张点名）待 Owner 定承接方式；V0.5 后 targeted re-review。**实现仍未授权；本轮未改动 ai-pm 源码/SQL/migration/API/测试。**


## V0.3 Owner-confirmed Task ownership revision — 2026-12-24

- Current candidate: [V0.3](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.3.md).
- Owner confirmed Task business ownership is not a User/Assignee: `owner_project_id` and `owner_product_id` are mutually exclusive owner fields; exactly one is populated.
- Existing `project_id` remains the optional Project execution context. Product-owned Task may have no Project context, or may execute in a Project without changing its Product ownership.
- `task_product` remains a separate Product-beneficiary relation; no automatic link creation or semantic conflation is assumed.
- V0.2 independent review verdict PASS WITH CONDITIONS remains historical and does not apply to V0.3.
- DEV-REVIEW-140 request now asks for a targeted independent V0.3 review. Owner acceptance remains pending.
- Source baseline rechecked: ai-pm latest commit on 2026-12-24 remains `277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- No ai-pm source, SQL, DDL, migration, API, test, Figma or runtime changes were made. Implementation remains unauthorized.


## V0.3 targeted independent review — 2026-12-24

- Report: [DEV-REVIEW-140 V0.2](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.2.md).
- Verdict: **NEEDS REVISION** (Critical 0 / Major 5 / Minor 4 / Observation 3).
- Owner-confirmed domain principles retained; V0.3 is not ready for Owner Acceptance.
- Major findings: Task execution context nullable compatibility; Product WorkPackage membership across Project contexts; task_product schema currently requires Project; Product-owner authorization; Project-bound planning/dependency/repository/run lifecycle.
- V0.2 C-1…C-5 and evidence-contract drift remain open.
- Next: V0.4 remediation candidate and new independent review.
- No ai-pm source or runtime implementation was changed or authorized.


## V0.4 remediation candidate — 2026-12-24

- Current candidate: [V0.4](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.4.md); V0.1–V0.3 retained as history.
- V0.3 review verdict NEEDS REVISION remains historical and applies only to V0.3.
- V0.4 defines the Product-native Task lifecycle before/after Project execution-context binding; same-Product WorkPackage Primary membership; task_product additional-beneficiary and nullable Project-provenance policy; owner/execution authorization; planning/dependency/Ready-Run boundary; Task code, audit and WorkObject registry scope.
- Technical policies are candidate recommendations, not additional Owner decisions. V0.2 C-1…C-5 and evidence-contract drift remain open.
- [DEV-REVIEW-140](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) now requests targeted independent review of V0.4 against a freshly checked ai-pm HEAD.
- Owner acceptance pending; implementation not authorized. No ai-pm source or runtime changes.


## V0.4 targeted independent review — 2026-12-24

- Verdict: **NEEDS REVISION** (0 Critical / 5 Major / 4 Minor / 3 Observation).
- Report: [DEV-REVIEW-140 V0.3](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.3.md).
- Rechecked ai-pm HEAD: `277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Major blockers: Product owner run-gate/acceptance participation; Product-owned WP schema/API target; unbound Task acceptance lifecycle; cross-Project dependency graph; Task code/audit/activity/registry compatibility.
- V0.4 not Owner-accepted. V0.5 remediation required. No implementation changes.


## V0.5 remediation candidate — 2026-12-24

- Current candidate: [Product-owned WorkPackage V0.5](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.5.md); V0.1–V0.4 retained as historical artifacts.
- V0.4 review remains **NEEDS REVISION** for V0.4 only; no verdict is implied for V0.5.
- V0.5 resolves the candidate design gaps by defining the effective Product participation set for Run Gate and Task Product Acceptance (owner Product + explicit active beneficiaries, without synthetic owner beneficiary rows); unbound Product-native Task acceptance/completion; Product-rooted WorkPackage target mapping for all 22 identified WP-related objects; inclusion of `task_product_acceptance` and migration 0074; same-execution-Project-only Task dependencies for Alpha; and Task code/audit/activity/registry compatibility.
- ai-pm `master` rechecked at `277ff0b1922eb575d683e40dbe50e9477ebc1f26`. Exact source blob pins are in V0.5 §12; reviewer must independently recheck.
- V0.5 is **DRAFT / NOT OWNER-ACCEPTED**. C-1…C-5 and evidence-contract drift remain open. A fresh targeted independent review is requested.
- No ai-pm source, SQL/DDL/migration/backfill/API/tests/Figma/merge/release/deployment changes were made. Implementation remains unauthorized.


## V0.5 targeted independent review — 2026-12-24

- Verdict: **NEEDS REVISION** (0 Critical / 4 Major / 2 Minor / 3 Observation).
- [Independent review report V0.4](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.4.md).
- Four Major findings: Project-bound transition/audit paths prevent the unbound Task lifecycle as proposed; human Product Member-only formal acceptance authority is not explicit; effective Product participant resolver consumers/locking are underspecified; base Task owner/execution-context persistence target is missing.
- Minor findings: direct Task PATCH acceptance-gate proof and historical `task_product` semantic conversion.
- C-1…C-5 and evidence contract drift remain open. V0.5 is not Owner-accepted. V0.6 remediation is required.
- ai-pm source baseline independently rechecked: `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`. No implementation repository writes were made.


## V0.6 candidate — 2026-12-24

- [V0.6 design candidate](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.6.md), commit `2c78610aa718e8a9e32a52177a60fdc2f15571b0`.
- V0.6 responds to V0.5's 4 Major / 2 Minor findings with an owner-aware single Task lifecycle, shared Completed gate, direct PATCH bypass prevention, human Product Member-only acceptance, canonical Product participant resolver and lock protocol, base Task Owner XOR/nullable execution-context target, and historical beneficiary-preserving conversion.
- V0.5 remains NEEDS REVISION as a historical candidate; its verdict is not transferred to V0.6.
- [V0.6 targeted independent review request](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md). C-1…C-5 and evidence contract drift remain open.
- ai-pm baseline: `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`. No implementation changes were made or authorized.


## V0.6 independent review — 2026-12-24

- Verdict: **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 3 Observation).
- [V0.6 independent review report](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.6.md).
- M-01: unbound Task child persistence is incomplete; existing Task Revision, beneficiary and Product Acceptance records require Project provenance, with no full owner-scoped target shape defined.
- M-02: Task detail/revisions/schedule/update/Product link/acceptance APIs still require Project visibility; complete route inventory and Product Owner authorization contract are missing.
- m-01: enforce accepted_by == authenticated human actor at the application boundary.
- V0.6 explicitly preserves human Product Member-only formal acceptance and improves participant locking, but C-1…C-5 and evidence contract drift remain open.
- V0.6 is not Owner-accepted. Next candidate: V0.7 documentation remediation. No ai-pm implementation changes were made or authorized.


## V0.7 remediation candidate — 2026-12-24

- Current candidate: [Product-owned WorkPackage V0.7](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.7.md), commit `f1285b03a2d18b67df931d059b838a5cc41495f2`.
- V0.7 adds logical persistence contracts for unbound Task revisions, criteria, beneficiary links, Product Acceptance, revision pointers, evidence and execution-only records; it defines tenant-safe identity, nullable Project provenance and immutable binding history.
- V0.7 adds the existing Task route-family migration and Owner-first authorization matrix, including detail, revisions, schedule, manual completion, PATCH, transition, Product links/acceptance, dependency, Run/dispatch, TaskPlan, repository/baseline, traceability and WorkPackage surfaces.
- V0.6 verdict remains historical. V0.7 awaits targeted independent review. C-1…C-5 and evidence-contract drift remain OPEN.
- No ai-pm implementation changes or Owner Acceptance; implementation remains unauthorized.


## V0.7 independent review — 2026-12-24

- Report: [DEV-REVIEW-140 V0.7 independent review](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.7.md).
- Verdict: **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 2 Observation).
- M-01: physical Task child-table/consumer mapping remains incomplete.
- M-02: exact Task route/method/handler and internal caller authorization inventory remains incomplete.
- m-01: application Product Acceptance still permits `accepted_by` to differ from the verified human actor.
- O-01: acceptance freshness on Task revision changes requires Owner decision.
- O-02: Product-native Task creation and Owner Product acceptance need an explicit compatibility/cutover matrix.
- V0.6 findings are not transferred as a blanket verdict, but the same three findings remain open after V0.7 review. C-1…C-5 and evidence contract drift remain OPEN.
- Next candidate: V0.8 documentation remediation. No ai-pm implementation was performed or authorized.


## V0.8 remediation candidate — 2026-12-24

- [Product-owned WorkPackage V0.8](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.8.md), committed to dev-ai-om/main at `32ab3604a885c80fadd1283adc18b8d7d8532a73`.
- Adds source-grounded minimum physical Task child inventory (with explicit unknowns), verified method/path/handler route inventory, unenumerated internal caller checklist, application-level human actor identity contract, and legacy compatibility/cutover matrix.
- O-01 is returned to Owner: choose whether acceptance of an older Task revision becomes stale (Option A) or remains effective until superseded (Option B). V0.8 intentionally makes no choice.
- Targeted independent review requested; C-1…C-5 and evidence contract drift remain OPEN. Owner Acceptance and implementation authorization are not granted.
- No ai-pm implementation repository writes were made.


## V0.8 independent review — 2026-12-24

- Report: [DEV-REVIEW-140 V0.8 independent review](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.8.md).
- Verdict: **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 2 Observation).
- M-01: physical inventory still omits concrete Task-reference tables and consumers, including interaction/continuation/checkpoint/worker-command/review-approval and blocker references.
- M-02: route matrix lists delivery-refs as GET although source registers POST; Task list and policy-override routes are omitted.
- m-01: target authenticated-human actor rule is explicit, but current application function still permits `accepted_by` mismatch.
- O-01 remains an Owner decision; reviewer selected neither A nor B. O-02 matrix remains a candidate pending parity/cutover evidence.
- C-1…C-5 and evidence contract drift remain OPEN. V0.8 is not Owner-accepted.
- Next step: V0.9 documentation-only remediation. No ai-pm implementation changes or authorization.


## V0.9 documentation remediation — 2026-12-24

- [Product-owned WorkPackage V0.9](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.9.md) created and refined on dev-ai-om/main.
- Expanded the physical Task-reference inventory with baseline interaction/continuation/checkpoint/worker-command/review-approval/dependency/Run records and later-migration Run event/revision/Product acceptance/blocker/WorkPackage Task/traceability/defect references. Exact migration blob pins are included.
- Corrected delivery-refs to POST; added GET Task list and PUT/DELETE policy-override routes. Current Project guards are disclosed as existing behavior.
- V0.8 review findings M-01/M-02 received documentation remediation; full C-1/C-2 inventory and internal caller census remain OPEN.
- O-01 remains an Owner decision; no Option A/B chosen. C-1…C-5 and evidence-contract drift remain OPEN.
- [V0.9 independent review request](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) is pending.
- No ai-pm implementation changes, PR, merge, release or deployment.


## V0.9 independent review result — 2026-12-24

- [DEV-REVIEW-140 V0.9 report](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.9.md): **NEEDS REVISION** (0 Critical / 1 Major / 1 Minor / 2 Observation).
- Major M-01 remains: physical inventory omits `delivery.task_repository`; known `acceptance_criterion_verdict` schema is incorrectly called unknown; `review_finding` indirect Task-dependent record is omitted.
- V0.8 M-02 targeted corrections verified; full route/caller census remains OPEN.
- O-01 unresolved; O-02 and C-1…C-5/evidence-contract drift remain OPEN.
- Next step is V0.10 documentation-only remediation. No ai-pm implementation changes or implementation authorization.


## V0.10 documentation remediation — 2026-12-25

- [Product-owned WorkPackage V0.10 candidate](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.10.md) — blob `606ff453ac9f92a549e8bf4d1b6ae85a2df6124f`.
- Corrected the three V0.9 M-01 inventory defects: named `delivery.task_repository`; documented exact known DDL/FKs for `delivery.acceptance_criterion_verdict`; added `delivery.review_finding` as an indirect Task-dependent record.
- [V0.10 independent review request](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) is pending.
- C-1 remains OPEN pending full schema and consumer census. O-01 unresolved; C-2…C-5 and evidence-contract drift remain OPEN.
- No ai-pm implementation changes or implementation authorization.


## V0.10 targeted independent review — NEEDS REVISION — 2026-12-25

- [DEV-REVIEW-140 V0.10 report](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.10.md): **NEEDS REVISION** (0 Critical / 1 Major / 0 Minor / 0 Observation).
- Rechecked ai-pm HEAD `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; baseline migration blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- M-01: `acceptance_criterion_verdict.decided_by` principal FK omitted; immutable-update triggers on `acceptance_criterion_verdict` and `review_finding` omitted.
- V0.9's three named omissions corrected at the targeted identification/classification level, but exact schema inventory is not yet complete. C-1…C-5 and evidence-contract drift remain OPEN; O-01 unresolved.
- Next bounded step: V0.11 docs-only correction and fresh targeted review. No ai-pm implementation changes or authorization.


## V0.11 documentation remediation — 2026-12-25

- [Product-owned WorkPackage V0.11 candidate](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.11.md) — blob `a1a828ffb0c182767df1b5a40146477941e886ba`.
- Corrected the V0.10 M-01 omissions: nullable `acceptance_criterion_verdict.decided_by → core.principal(id)` FK; immutable-update triggers on `acceptance_criterion_verdict` and `review_finding`; exact `delivery.forbid_row_update()` exception behavior.
- Source baseline rechecked at ai-pm `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; migration blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- [V0.11 targeted independent review request](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) is pending.
- C-1…C-5 and Evidence Contract Drift remain OPEN; O-01 undecided; Owner Acceptance and implementation authorization not granted.
- No ai-pm implementation changes, PR, merge, release or deployment.


## V0.11 targeted independent review — PASS WITH CONDITIONS — 2026-12-25

- [DEV-REVIEW-140 V0.11 report](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.11.md): **PASS WITH CONDITIONS** (0 Critical / 0 Major / 0 Minor / 0 Observation).
- Candidate blob: `a1a828ffb0c182767df1b5a40146477941e886ba`.
- V0.10 M-01 closed within targeted scope: `decided_by` principal FK; immutable-update triggers on both review tables; trigger function exception behavior.
- C-1…C-5 and Evidence Contract Drift remain OPEN; O-01 undecided; O-02 open. Owner Acceptance and implementation authorization remain pending.
- No ai-pm implementation changes, PR, merge, release or deployment.


## C-1 / Evidence Contract Drift preflight — 2026-12-25

- [只读预盘点报告](../../docs/开发/评审/DEV-TASK-140-C1与Evidence-Contract-Drift只读预盘点-2026-12-25.md) 已提交。ai-pm master 最新 HEAD 复核为 `277ff0b1922eb575d683e40dbe50e9477ebc1f26`。
- 已确认 Task Product beneficiary writer 与 REST 路由仍要求 Project provenance；Task repository binding 与 Run API 为 Project execution surfaces；Task create DTO 的可选 Project 不能证明 Product-native 创建链路存在。
- 已确认 migration 0070 `work_package_evidence` 的直接 evidence ID/URI 字段形态与 DEV-PLAN-006 V0.2 / DEV-PLAN-004 V0.4 的 opaque source key + validation receipt 契约存在 schema-level drift。
- 本轮是预盘点，不是完整 census；C-1/C-2/Evidence Contract Drift 均保持 OPEN。所有实现路径、适配器、intake、reader/writer、消费者及测试仍需逐一核验。
- 无 ai-pm 修改、PR、migration、backfill、API/test、merge、release 或 deployment；O-01 未裁决，Owner Acceptance 与实现授权仍 pending。


## C-1 第二轮源码盘点 — 2026-12-25

- [第二轮源码盘点与 Evidence Contract Drift 核验报告](../../docs/开发/评审/DEV-TASK-140-C1第二轮源码盘点与Evidence-Contract-Drift核验-2026-12-25.md) 已提交；ai-pm master HEAD 复核为 `277ff0b1922eb575d683e40dbe50e9477ebc1f26`。
- 新确认：Task 根表 Project NOT NULL；WorkPackage 相关 23 表均 Project-scoped，`work_package_task` 强制 Task 与 WP 同 Project；正式 Task 创建至少有三条不同写路径。
- 新确认：Task REST/WP REST/MCP execution surfaces 仍以 Project/Run 为边界；`task_product` 参与 Run 和 Completed 门禁；Product Acceptance service 存在 accepted_by 与 actor 不强制相等的内部调用风险。
- Evidence Contract Drift 已确认运行时偏差：Evidence registration pass-through、evaluation existence-only skeleton、evaluation mapping receipt columns 未被 writer 填充、Milestone Acceptance evidence 无 receipt schema/writer。
- C-1 与 Evidence Contract Drift 仍 OPEN；本轮非 exhaustive census。无 ai-pm 修改或实现操作；O-01 和 Owner Acceptance 均未发生。


## O-01 Owner decision — 2026-12-25

- Owner approved **Option A — Product Acceptance is bound to the exact Task Revision**.
- Older-revision acceptance remains immutable historical evidence and cannot satisfy the current-revision gate; each required Product must re-accept the current revision through an authenticated human Product Member.
- No historical acceptance is rebound/deleted and no revision identity is fabricated.
- [V0.12 design candidate](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.12.md) records the decision; [DEV-TASK-140](../../docs/开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md) updated.
- This resolves O-01 only. C-1…C-5 and Evidence Contract Drift remain OPEN; overall Owner Acceptance and implementation authorization remain pending. No ai-pm implementation changes.


## V0.12 targeted independent review — NEEDS REVISION — 2026-12-25

- [DEV-REVIEW-140 V0.12 report](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.12.md): **NEEDS REVISION** (0 Critical / 1 Major / 2 Minor / 0 Observation).
- Candidate blob: `c214f4e400db74ab8a655b80d8ef28af5a2b1c32`; source HEAD: ai-pm `277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- O-01 Option A is approved. M-01 is a remaining technical contract gap: new acceptance must bind a non-null exact Task Revision with tenant-safe same-Task referential integrity; completion gate must compare acceptance Revision to current Task Revision; legacy null-revision history must never be treated as current acceptance.
- m-01/m-02: stale O-01 metadata in V0.12 and stale V0.11 current-candidate header in review request.
- C-1…C-5, Evidence Contract Drift and O-02 remain OPEN; actor identity mismatch remains an implementation conformance gate.
- Next: V0.13 documentation-only remediation and fresh targeted review. No ai-pm implementation or schema changes, no Owner Acceptance or implementation authorization.


## V0.13 documentation remediation — 2026-12-25

- [Product-owned WorkPackage V0.13 candidate](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.13.md) — blob `ada380922e523c55d7ce8e917bde9109c4819c24`.
- V0.12 M-01 target contract clarified: new formal acceptance has non-null exact Task Revision; target composite FK anchors tenant + Task + Revision; gate considers latest decision only within current Revision; null/unverifiable legacy rows never satisfy current gate; write freshness and revision advancement serialize on Task-first lock.
- V0.12 m-01/m-02 corrected in current candidate metadata and review-request header.
- O-01 Option A remains Owner-approved; no implementation conformance claimed.
- [V0.13 targeted independent review request](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) submitted; pending review.
- C-1…C-5, Evidence Contract Drift and O-02 remain OPEN. No ai-pm implementation or schema changes, no Owner Acceptance or implementation authorization.


## V0.13 targeted independent review — PASS WITH CONDITIONS — 2026-12-25

- [DEV-REVIEW-140 V0.13 report](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.13.md): **PASS WITH CONDITIONS** (0 Critical / 0 Major / 0 Minor / 0 Observation).
- Candidate blob: `5e6a53df57ea53155dfa0a1cf488d4b55e689fd3`.
- V0.12 M-01/m-01/m-02 closed within targeted scope. O-01 Option A is approved and recorded.
- Existing ai-pm implementation remains nonconformant with exact current-Revision gate/write freshness; actor identity mismatch remains an implementation gate.
- C-1…C-5, Evidence Contract Drift and O-02 remain OPEN; Owner Acceptance and implementation authorization remain pending.
- No ai-pm implementation/schema/API/test changes, PR, merge, release or deployment.


## C-1 第三轮源码盘点 — 2026-12-25

- [第三轮 Product Acceptance / Task Revision 读写链盘点](../../docs/开发/评审/DEV-TASK-140-C1第三轮Product-Acceptance与Task-Revision读写链盘点-2026-12-25.md) 已提交。
- 精确基线：ai-pm master `277ff0b1922eb575d683e40dbe50e9477ebc1f26`；治理文档提交 `228bc63f1e9e7aaabc908c90a7510dff52b999a8`。
- 证据链覆盖 migration 0042/0045、REST acceptance endpoint、应用层唯一生产 INSERT、Completed gate、traceability reader、Revision snapshot helper/callers/consumers。
- 主要差距：acceptance Revision 可空且无同 Task/tenant FK；writer 不锁 Task/不验证 current Revision；Completed gate 忽略 Revision；accepted_by 与 actor 可不一致；traceability 投影不含 Revision。
- 本轮不关闭 C-1；全 migration / 全路由 / 全消费者 / RLS 与测试盘点仍未完成。C-2…C-5、Evidence Contract Drift、O-02 仍 OPEN；Owner Acceptance 和实现授权未发生。
- 无 ai-pm 修改或实现操作。


## C-1 第四轮 Migration / REST / 应用消费者盘点 — 2026-12-25

- [第四轮报告](../../docs/开发/评审/DEV-TASK-140-C1第四轮Migration与领域路由消费者盘点-2026-12-25.md) 已提交；ai-pm HEAD `277ff0b1922eb575d683e40dbe50e9477ebc1f26`，75 个 migration SQL 文件（0001–0075）。
- 关键发现：Task / Requirement / Milestone / WorkPackage 均有 Project-scoped 持久化边界；Task.project_id NOT NULL、Task code unique 按 Project，多个 Run/Review/Repository/Continuation/Authorization/Waiting/Outbox 下游消费者依赖 Project；Product-native Task 需要系统性 schema/API/consumer 兼容，不能只 nullable 一列。
- 盘点 Product/TaskProduct/Acceptance、WP、WP Traceability、Requirement、Milestone Acceptance、Issue Defect Triage REST surfaces 和主要应用服务；Product Membership 不等于 Project access。migration 无 RLS policy，隔离依赖复合 FK 与应用谓词。
- C-1 仍 OPEN：完整 425 Rust 文件全读写者、动态 SQL、全部 REST/MCP method/path、所有 worker/consumer、负向授权/测试矩阵尚未闭环。C-2…C-5、Evidence Contract Drift、O-02 仍 OPEN；O-01 已决定。
- 无 ai-pm 实现变更、PR、merge、backfill、release、deployment；无 Owner Acceptance 或实现授权。


## Alpha 复杂度收敛审查 — 2026-12-25

- [Alpha 复杂度收敛审查报告](../../docs/开发/评审/DEV-TASK-140-Alpha复杂度收敛审查-2026-12-25.md) 已提交。
- 建议停止 Round 5 全仓调用者普查，改为 Alpha 实际变更面的闭环审查；不再把全仓穷尽 census、全平台 Evidence 统一、全历史 backfill 和全系统锁序证明作为 Alpha 的一揽子前置条件。
- Alpha 必须保留 Task Owner XOR、Product-owned 跨 Project WorkPackage、Product/Project 权限隔离、执行 Project 绑定门槛、task_product beneficiary 独立语义、真实 Product Member 对 exact Task Revision 验收，以及历史记录不推断式回填。
- Alpha 设计冻结前仍需变更面清单、四边界授权矩阵、受影响事务并发测试、失败安全迁移、Product 文档稳定身份和 Evidence 最小来源授权契约。
- 此为待 Owner 确认的范围建议，不代表 Owner Acceptance 或实现授权；ai-pm 未修改。


## V0.14 Alpha 收敛候选 — 2026-12-25

- [V0.14 Alpha 设计候选](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.14-Alpha.md) 已提交。
- 该候选把 Alpha 目标、领域边界、四类授权边界、exact-Revision Acceptance、兼容策略、Evidence 最小契约、Product 文档身份、实现范围与暂缓项集中为一份可确认基线。
- V0.13 保留为详细历史候选及 PASS WITH CONDITIONS 独立评审证据；V0.14 尚未 Owner Acceptance。
- 仅更新治理文档；未修改 ai-pm 实现、SQL/DDL、API、测试或运行数据；实现仍未授权。

## V0.14 Alpha bounded independent review — NEEDS REVISION — 2026-12-25

- [V0.14 Alpha bounded independent review report](../../docs/开发/评审/DEV-REVIEW-140-V0.14-Alpha有界独立评审报告-2026-12-25.md): **NEEDS REVISION** (Critical 0 / Major 1 / Minor 1 / Observation 1), candidate blob `7efd874fae0e0ab6bd9a4e9b24f7db725e8c7679`.
- Owner clarification: Alpha need not retain historical business data. M-01 requires removing legacy business-row preservation/read-parity and legacy Acceptance retention; define controlled destructive cutover/reset with operational recovery. Keep governance documents and migration audit history, not old application business rows.
- m-01: Product–Project link withdrawal semantics after Task binding remain unspecified.
- V0.14 remains not Owner-accepted; implementation remains unauthorized; no ai-pm source/schema/API/test/runtime data changed.


## V0.15 Alpha candidate — 2026-12-25

- [Product-owned WorkPackage V0.15 Alpha](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.15-Alpha.md) — exact blob `d4489ad061da89bac3bccd18d1827322f0705107`; DRAFT / not Owner-accepted. Owner confirms no real users and product remains in development; no historical application business data retention is required; Product–Project link withdrawal blocks future bindings only, with existing bound Tasks retaining their execution Project and Project authorization remaining independent.
- [V0.15 bounded re-review request](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md#14-v015-alpha-bounded-re-review-request--2026-12-25) — pending. V0.14 review remains NEEDS REVISION for its own historical blob; no implementation authorization.

## V0.15 Alpha bounded review — 2026-12-25

- Candidate: `d4489ad061da89bac3bccd18d1827322f0705107`.
- Report: [V0.15 Alpha 有界复审报告](../../docs/开发/评审/DEV-REVIEW-140-V0.15-Alpha有界复审报告-2026-12-25.md).
- Verdict: **PASS WITH CONDITIONS** (0 Critical / 0 Major / 2 Minor / 2 Observation). Same-assistant consistency review only; independent external review remains pending.
- V0.15 remains DRAFT / NOT OWNER-ACCEPTED; implementation NOT AUTHORIZED. No ai-pm implementation changes.


## V0.15 Alpha Owner Acceptance — 2026-12-25

- [Owner Acceptance decision](../../docs/治理/DEV-DECISION-140-V0.15-Alpha设计基线Owner-Acceptance-2026-12-25.md) — exact candidate blob `d4489ad061da89bac3bccd18d1827322f0705107` accepted as Alpha design baseline **WITH CONDITIONS**.
- Focused implementation planning authorized; implementation and destructive reset execution remain unauthorized.
- Same-assistant bounded review is not independent external review. Minor conditions and §11 deliverables remain in the implementation plan.


## Alpha 实现规划 V0.1 交付 — 2026-12-25

- 交付物：[DEV-TASK-140 Alpha 实现规划 V0.1](../../docs/开发/计划/DEV-TASK-140-Alpha实现规划-V0.1.md) — Proposed，待 Owner 审查与实现授权。任务契约侧记录见 [DEV-TASK-140 §39](../../docs/开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)。
- 基线：V0.15 blob `d4489ad0…`（校验一致）× ai-pm `origin/master @ 277ff0b1`（2026-12-25 SSH fetch 实取，docs-only 提交，与既往 pinned 审计锚一致）。盘点方式：3 路并行只读盘点（detached worktree `D:/projects/ai-pm-ref-140`），有界于 V0.15 §8。
- 内容：Change Surface Matrix 十层、目标持久化设计（Owner XOR/可空执行上下文、WP 23 表 Product 锚处置矩阵、exact-Revision Acceptance 锁序与复合 FK、beneficiary 独立、Evidence 最小来源授权、Product 文档投影扩展）、四边界授权映射（含 IV-ACCESS-001 分层调和）、Fresh bootstrap 切换方案、14 族测试计划、T-01…T-08 实施拆分。
- 复审条件承接：m-01→TC-05；m-02→规划 §7.0；O-01→独立评审门禁（规划与 V0.15 均待独立评审）；O-02→本轮实盘点。
- **Implementation Authorization: NOT GRANTED**；ai-pm 零改动；无 reset/bootstrap/deployment 执行。


## 独立评审状态核验 — 2026-12-25

- [核验报告](../../docs/开发/评审/DEV-TASK-140-独立评审状态核验报告-2026-12-25.md) — GitHub 只读核验（Issue #52 OPEN，仅交付反馈评论 8053672972，无专家响应）。
- 结论：V0.15 外部独立评审 **PENDING**（NOT FOUND）；实现规划 V0.1 独立评审 **PENDING**（NOT FOUND，目标 blob `7b9d0067…` @ `773680e1`，@HEAD 未变）。
- 一致性全绿：V0.15 blob `d4489ad0…` / DECISION blob `09e3d511…` 未变；ai-pm master 仍 `277ff0b1`，T-01…T-08 未启动；催促评论草案仅入报告 §10.4 未发布，待 Owner 决定。
- **Implementation Authorization: NOT GRANTED**；本轮零实现动作。


## Alpha 全量实现交付 — 2026-12-25

- Owner 实现授权（同日 dispatch：两项独立评审不再作为启动前置，仍 PENDING 如实保留）；授权至实现+PR/CI，不含 merge/deploy/release。
- 交付：ai-pm **PR #86**（feat/dev-task-140-alpha-product-workpackage @ 57fa240e，base 277ff0b1）：T-01…T-08 全落地——迁移 0076/0077/0078（冒烟通过）、Product-native Task 生命周期+绑定+unbound 全入口拒绝、exact-Revision Acceptance 重写、WP 23 表 Product 化+跨 Project membership+Evidence 来源授权+Product 文档投影、REST Product 面六路由+归属分流闸、cutover runbook 包（执行未授权）。
- 任务契约侧记录：[DEV-TASK-140 §41](../../docs/开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)（含 7 项 ADR 级决策与偏差清单）；协议随迁 [IVP-AI-PM-HTTP-001 §7](../../protocol/IVP-AI-PM-HTTP-001.md)。
- 验证：debug 1883 用例（1882 绿+1 时序闪失隔离通过）；分 crate 全绿（765/588/111/182/37/53）；rustfmt 门禁绿；既有测试适配 87 文件零删除；release 套件与 CI 结果随 PR 评论补录。
- **merge / cutover 执行 / deployment / release：未授权。**
- **合流补录**：master 并入 Goal-chat 栈致迁移编号碰撞 → 重编号 0079/0080/0081、rebase `5be8ccd8`、goal-chat 兼容适配 4 文件、force-push tip `84aaefca`；合流后全量 debug 1982/1982 全绿、rustfmt 门禁 PASS（详见任务记录 §41 补录）。
