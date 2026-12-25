# DEV-REVIEW-140 — Product-owned WorkPackage 领域与持久化修订候选独立评审请求

- Review ID: `DEV-REVIEW-140`
- Parent Task: [DEV-TASK-140](../任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Current Candidate: [Product-owned WorkPackage 领域与持久化修订候选 V0.15 Alpha](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.15-Alpha.md)
- Historical Candidate: [V0.2](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.2.md)
- Status: **V0.15 Alpha bounded consistency review completed — PASS WITH CONDITIONS; external independent review pending**
- Review type: Independent domain / persistence / authorization / migration compatibility review
- Scope: Design candidate and exact source evidence only. No implementation review is implied.

## 0. 评审完成登记（2026-12-24）

- **评审人身份：** 独立技术评审（外部智能体执行；非 V0.2 候选作者；直接读取 SQL migration、Rust 源码、测试与治理文档原文核验，未采信摘要转述）。
- **评审时间：** 2026-12-24。
- **评审基线：** dev-ai-om `main @ 622eb4c9`；候选 V0.2 blob `cd4d012fcca753d50e989a0c7198424580a84822`；ai-pm `origin/master @ 277ff0b1922eb575d683e40dbe50e9477ebc1f26`（逐文件按 pinned blob 读取核验）。
- **评审报告：** [DEV-REVIEW-140 独立评审报告 V0.1](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.1.md)。
- **最终结论：PASS WITH CONDITIONS**（按评审工单四值刻度；本请求 §3 的 "CHANGES REQUIRED" 与 NEEDS REVISION 等价，未触发）。
- **发现规模：** Critical 0；Major 6（R1-F01 defect_ref 表遗漏、R3-F03 撤回/赋主锁序、R5-F01 展开次序、R6-F01 Product 文档投影方案、R7-F01 IV-ACCESS-001 谓词未实现、R8-F01 evidence 契约漂移确认）；Minor 5；Observation 9。条件 C-1…C-5 已在报告 §2/§11/§12 成文。
- **未解决事项（移交后续阶段）：** 上述 Major 条件全部留给 DEV-PLAN-004 V0.5 候选与实现设计阶段落实；V0.2 的两条建议补遗（R2-F01 措辞、R1-F02 逐张点名）待 Owner 决定由补遗或 V0.5 承接；V0.5 交付后应做 targeted re-review。**本结论不构成 Owner Acceptance，不构成实现授权。**

## 1. Review objective

Independently assess whether the candidate correctly translates the Owner-confirmed Product ownership and cross-Project Task principles into a coherent, compatible domain and persistence design, without silently rewriting approved historical baselines or authorizing implementation.

## 2. Required review questions

1. Does Product own WorkPackage while Task retains Project execution context?
2. Are Product–Project association cardinality, removal and multi-Product edge cases correctly handled?
3. Are WorkPackage–Task, Requirement, Milestone and evidence relations scoped and integrity-protected?
4. Is `task_product` kept distinct from WorkPackage ownership and Product–Project association?
5. Are all project-scoped tables, FKs, indexes, code uniqueness rules, REST routes and authorization checks inventoried against exact ai-pm HEAD?
6. Does the migration plan preserve IDs, revisions, evidence, evaluation/acceptance history, audit and document provenance?
7. Does the no-guess backfill rule prevent arbitrary Product assignment for ambiguous legacy WorkPackages?
8. Are authorization and cross-tenant/cross-project evidence leakage risks addressed?
9. Are the password-change multi-Project scenario and its completion evidence modeled correctly?
10. Are unresolved Owner decisions explicit, and are no API/DDL/source changes accidentally authorized?

## 3. Required output

- Verdict: PASS / PASS WITH CONDITIONS / CHANGES REQUIRED.
- Findings classified BLOCKER / MAJOR / MINOR / NOTE with exact evidence.
- Exact source commit and paths independently inspected.
- Explicitly identify any unverified assumptions.
- Targeted re-review after remediation when required.

## 4. Non-goals

No source writes, DDL, migration, database backfill, API/wire changes, Figma edits, implementation activation, merge, release or deployment.


## 5. V0.2-specific mandatory review findings

1. **21-table inventory discrepancy:** migrations 0068/0070/0071 create 18 tables, while migration 0072 adds three persistent traceability tables (`wp_criterion_upstream_ref`, `wp_criterion_decomposition_ref`, `task_criterion_delivery_ref`). Verify the complete table inventory and ensure the revised blueprint does not omit these three tables.
2. **Primary Task policy:** assess the V0.2 recommendation to preserve one globally unique Primary WorkPackage per delivery Task; allow additional `task_product` beneficiary links without additional Primary assignments; do not add a shared-execution relation in 1.0 Alpha. Identify any contradiction with DEV-DECISION-003 / DEV-PLAN-005.
3. **Cross-scope FK design:** validate Product-owned WorkPackage references to Project-owned Requirement/Milestone/Task/source records, including both owner scope and source Project provenance, effective Product–Project association, temporal history and composite FK feasibility.
4. **Task Product read set:** assess the distinction among Product Primary delivery Tasks, other beneficiary Tasks, and explicitly classified historical/admin Tasks. Ensure Task acceptance is not conflated with WorkPackage outcome.
5. **Product–Project temporal gap:** current link rows preserve withdrawal but do not prove all historical effective intervals. Verify migration cohorts and reject inference from current links.
6. **Product document projection:** review the proposed Product-scoped identity/locking and compatibility with the existing `ai.project_document` Project-scoped ledger and migration 0069.
7. **Evidence source authorization:** ensure Product membership under IV-ACCESS-001 is not treated as blanket permission to read unrelated Project data or KB/PC/ProjC sources.
8. **Migration-0070 design drift:** compare existing evidence columns (`evidence_id`, `evidence_revision_id`, URI) with DEV-PLAN-004 V0.4 opaque source-key contract and identify required compatibility treatment.

Review the candidate as a design proposal, not as approved DDL. Any issue that requires a new Owner business decision must be returned as an explicit decision request rather than silently resolved by the reviewer.


## 6. V0.3 targeted independent review — requested 2026-12-24

### 6.1 Review baseline and boundary

- Current candidate: V0.3 (newly added after Owner-confirmed Task ownership decisions).
- Historical review: the V0.1 report's **PASS WITH CONDITIONS** verdict applies only to V0.2. It must not be copied forward as the V0.3 verdict.
- Source baseline: `Idevance/ai-pm@277ff0b1922eb575d683e40dbe50e9477ebc1f26`, rechecked as latest commit on 2026-12-24.
- Review type: independent domain, persistence, API/application-consumer, authorization and compatibility review. Read-only only.

### 6.2 Mandatory V0.3 review questions

1. Verify the Owner-confirmed split between unique business ownership and optional execution context:
   - exactly one of `owner_project_id` / `owner_product_id`;
   - existing `project_id` remains execution context and can be null;
   - Product-owned Task without Project context is valid;
   - Product-owned Task with Project context remains Product-owned.
2. Assess the recommended 1.0 Alpha rule for Project-owned Tasks: should `project_id` equal `owner_project_id`, or is a distinct execution Project needed by an evidenced use case?
3. Assess whether a Product-owned Task's non-null execution Project must have an active Product–Project association globally, or only for WorkPackage membership and Product-scoped operations.
4. Reconcile Task owner fields with `task_product` beneficiary semantics. Do not infer beneficiary links from ownership. Explicitly decide whether Product ownership can satisfy the Primary WorkPackage beneficiary predicate or whether a separate active beneficiary row is required.
5. Verify that globally unique Primary WorkPackage assignment remains enforceable when Task `project_id` is nullable and Task identity is no longer Project-dependent.
6. Audit all consumers of Task `project_id`: creation, planning, run gates, runner dispatch, events, acceptance, task-product APIs, WorkPackage traceability and defect triage.
7. Define Product-native Task creation and run/planning behavior before a Project execution context is selected.
8. Review owner-scope authorization for Project-owned and Product-owned Tasks, including tenant isolation, IV-ACCESS-001, Team-wide TrustedHuman visibility, and non-disclosing 404 behavior.
9. Review Task owner transfer / execution-context change lifecycle; distinguish confirmed domain rules from technical recommendations.
10. Carry forward V0.2 review conditions C-1…C-5 and evidence-contract drift. Explicitly enumerate at least the 22 identified WorkPackage-related persistence/reference objects, include migration 0074 changes, and inspect application consumers.
11. Validate migration cohorts without inferring Task owner from current Product–Project association, `task_product`, or current `project_id` absent proof that it historically represented ownership.
12. Identify any new Owner business decision required. Do not decide it on the Owner's behalf.

### 6.3 Required V0.3 output

- Verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT.
- Findings classified Critical / Major / Minor / Observation with exact file/blob/line or schema evidence.
- Exact pinned source and governance baselines.
- Explicit disposition for every V0.2 condition C-1…C-5.
- Explicit statement whether V0.3 is technically coherent for Owner acceptance, and which open questions remain.
- No source writes, SQL/DDL/migration, backfill, API/wire changes, test writes, Figma edits, implementation activation, merge, release or deployment.



## 7. V0.3 targeted review completed — 2026-12-24

- Report: [DEV-REVIEW-140 V0.2](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.2.md).
- Verdict: **NEEDS REVISION** (Critical 0 / Major 5 / Minor 4 / Observation 3).
- The Owner-confirmed Task owner/execution-context decisions are accepted as review inputs and are not challenged.
- V0.3 is not ready for Owner Acceptance. Major findings cover execution/authorization compatibility, WorkPackage–Task persistence, `task_product` nullable Project conflict, Product owner guards, and Project-bound planning/dependency/repository/run contracts.
- V0.2 conditions C-1…C-5 and evidence-contract drift remain open.
- Required next step: prepare V0.4 remediation and request a fresh independent review. No implementation is authorized.


## 8. V0.4 targeted independent review — requested 2026-12-24

### 8.1 Review baseline and boundary

- Current candidate: [V0.4](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.4.md).
- V0.3 targeted review verdict NEEDS REVISION applies to V0.3 only; do not carry its verdict forward.
- The V0.3 source pin 277ff0b1922eb575d683e40dbe50e9477ebc1f26 is historical. Reviewer MUST independently recheck the current ai-pm default-branch HEAD and pin every inspected source blob.
- Review is read-only and covers domain coherence, API/application consumers, persistence, authorization, execution lifecycle and migration compatibility.

### 8.2 Mandatory V0.4 questions

1. Verify the Product-managed/unbound and execution-context-bound Task lifecycle against current status, TaskPlan, run-gate and runner code.
2. Verify whether Product-native Task can be created/edited/assigned and included in Product WorkPackage before Project binding without inventing a Project.
3. Review the proposed binding rule: active Product–Project association, audit, authorization, withdrawal race, and post-run immutability.
4. Review Project-owned Task equality rule (owner_project_id = project_id) and whether any existing supported use case contradicts it.
5. Verify same-Product owner identity as sufficient for WorkPackage Primary membership; assess Project-owned Task beneficiary and Product–Project requirements.
6. Review task_product as additional beneficiary relation, nullable Project provenance for unbound Product-native Tasks, FK anchors, authorization, withdrawal history, and current run-gate/acceptance consumers.
7. Review globally unique Primary assignment independent of nullable project_id and the full WorkPackage persistence inventory (at least 22 identified objects plus migration 0074 changes).
8. Review owner-scope authorization matrix for Project-owned, Product-owned/unbound and Product-owned/bound Tasks; include IV-ACCESS-001, Team-wide TrustedHuman, tenant isolation and non-disclosing behavior.
9. Review Product-native Task planning, cross-Project dependencies, repository/baseline/AI-role binding, Ready/Run gates and typed precondition behavior. If cross-Project dependencies are too broad for Alpha, recommend the smallest safe restriction and state its consequence.
10. Review Task code uniqueness, audit scope, WorkObject registry and Product-native read projections.
11. Reconcile C-1…C-5 and evidence-contract drift; identify exact future blueprint inputs without claiming they are closed.
12. Confirm no Owner-confirmed principle has been weakened and distinguish all technical recommendations from Owner decisions.

### 8.3 Required output

- Verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT.
- Findings: Critical / Major / Minor / Observation with exact path, blob SHA and line/schema evidence.
- Exact current ai-pm HEAD and dev-ai-om candidate commit/blob.
- Explicit disposition for all V0.3 Major findings and inherited V0.2 C-1…C-5/evidence drift.
- State whether V0.4 is coherent for Owner Acceptance; return any new business decision to Owner.
- No implementation repository writes, SQL/DDL/migration, backfill, API/test changes, Figma edits, merge, release or deployment.


## 9. V0.4 review completed — 2026-12-24

- Verdict: **NEEDS REVISION** (0 Critical / 5 Major / 4 Minor / 3 Observation). [Report V0.3](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.3.md).
- Source baseline rechecked: ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- V0.4 is not eligible for Owner Acceptance. Request V0.5 remediation before another review.
- V0.5 must explicitly resolve all M-01…M-05 and m-01…m-04, and retain C-1…C-5/evidence drift as open until evidenced.
- This review did not modify ai-pm implementation repository.


## 10. V0.5 targeted independent review — requested 2026-12-24

- Current candidate: [Product-owned WorkPackage V0.5](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.5.md).
- V0.4 review verdict NEEDS REVISION applies only to V0.4 and must not be carried forward.
- Candidate baseline: dev-ai-om V0.5 blob is recorded in the candidate's commit; governance main at request update time follows the V0.5 candidate commits.
- ai-pm default branch `master` rechecked at `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; candidate lists exact inspected blob SHAs in V0.5 §12. Reviewer MUST independently recheck HEAD and every source blob.
- Review mode: read-only, independent domain/persistence/API/application/authorization/compatibility review.

### 10.1 Mandatory review questions

1. Verify the canonical effective Product set (owner Product + active explicit beneficiaries) is consistent across Run Gate, Task Product Acceptance, completion transition, Product execution read models and withdrawal behavior; confirm no synthetic owner `task_product` row is introduced.
2. Verify Product-native unbound Task status transitions, acceptance evidence, completion atomicity, beneficiary addition/withdrawal and binding history preservation against every completion/transition path.
3. Validate the 22-object Product-root target mapping, `task_product_acceptance`, migration 0074, and all dependent APIs/application services; identify omissions and correct any source inventory count.
4. Assess Product-root FK/index/unique design, source Project provenance, Product–Project link pinning and one-Primary-per-Task global uniqueness feasibility.
5. Verify Product-owned WP API route families and endpoint-specific authorization, including IV-ACCESS-001, Team-wide TrustedHuman, tenant isolation, source evidence authorization and non-disclosing behavior.
6. Verify same-non-null-Project dependency restriction for Alpha against dependency edge schema, project graph lock, cycle detection, read joins and Run dependency snapshots; assess unbound Task behavior.
7. Audit all Task creation paths, immutable legacy Task code preservation, Product-native code generation, audit/activity and WorkObject registry paths.
8. Reconcile C-1…C-5 and evidence contract drift. Keep any condition open unless exact evidence closes it.
9. Return any new Owner business decision as an explicit decision request. Do not decide on Owner's behalf.

### 10.2 Required output

- Verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT.
- Critical / Major / Minor / Observation findings with exact source paths, blob SHAs and line/schema evidence.
- Exact current ai-pm HEAD and dev-ai-om V0.5 candidate blob/commit.
- Explicit M-01…M-05 and m-01…m-04 disposition, plus C-1…C-5/evidence drift disposition.
- State whether V0.5 is coherent for Owner Acceptance.
- No ai-pm source, SQL/DDL/migration/backfill/API/test/Figma changes, merge, release or deployment.


## 11. V0.5 review completed — 2026-12-24

- Verdict: **NEEDS REVISION** (0 Critical / 4 Major / 2 Minor / 3 Observation).
- Report: [DEV-REVIEW-140 report V0.4](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.4.md).
- Findings: M-01 unbound Task lifecycle/application remains Project-bound; M-02 formal Product Acceptance human Product Member-only authority not explicit; M-03 effective Product set consumer/locking contract incomplete; M-04 base Task owner/execution-context persistence target underspecified. Minor m-01 direct Task PATCH gate proof and m-02 historical `task_product` semantic conversion.
- V0.5 is not eligible for Owner Acceptance. V0.6 remediation is required. C-1…C-5 and evidence contract drift remain open.
- ai-pm source baseline remained `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; no implementation changes were made.


## 12. V0.6 targeted independent review request — 2026-12-24

- Candidate: [Product-owned WorkPackage V0.6](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.6.md), candidate commit `2c78610aa718e8a9e32a52177a60fdc2f15571b0`.
- Review V0.5 report V0.4 first; do not carry its verdict forward. V0.6 must be judged independently.
- ai-pm source baseline rechecked at `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; exact pins and line-relevant paths in V0.6 §13.

### Mandatory review questions

1. Verify one owner-aware Task transition application boundary covers every Task status mutation path; direct PATCH cannot bypass Completed Product Acceptance, revision checks, audit/activity or registry.
2. Verify unbound Product-owned Task can create/edit/assign/transition/complete without fabricated Project ID while preserving one domain state machine; enumerate every Task child table and classify owner/execution/source scope.
3. Verify formal Product Acceptance remains human Product Member-only under DR-PA-06 / PA-06-05. Agent/service evidence and `platform_flow` origin must not become an accepting actor. Verify Owner Product acceptance without a synthetic `task_product` row.
4. Verify the canonical effective Product set is consumed consistently by Run Gate, acceptance write/read, Completed gate and Product execution views.
5. Independently analyze lock ordering and races for Run claim, completion, acceptance append, beneficiary add/withdraw, Product lifecycle, Project graph transitions and Product–Project binding/withdrawal. Identify every lock inversion or isolation assumption.
6. Validate base Task Owner XOR, tenant-safe composite FKs, optional execution Project, Project-owner equality and exact Product–Project binding provenance.
7. Verify Task code uniqueness, immutable legacy codes, owner-scope audit/activity/WorkObject registry and all create paths.
8. Revalidate 22 WP-related objects, migration 0045, migration 0074, all WP API/application consumers and Product Git projection strategy.
9. Reconcile C-1…C-5 and evidence contract drift; keep open unless exact evidence closes them.
10. Return any business-rule change as an Owner decision request. Do not decide on Owner's behalf.

Required output: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT; Critical/Major/Minor/Observation counts; exact current source HEAD/blob evidence; explicit V0.5 finding disposition and inherited-condition disposition; state whether V0.6 is coherent for Owner Acceptance. Read-only only; no ai-pm implementation, schema, API, tests, merge, release or deployment.


## 13. V0.6 review disposition — 2026-12-24

- Report: [V0.6 independent review report](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.6.md).
- Verdict: **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 3 Observation).
- M-01: target persistence for unbound Task child records is incomplete (Task Revision, acceptance criteria, task_product and task_product_acceptance still require Project provenance in current schema).
- M-02: existing Task-facing API/auth routes remain Project-bound; route-by-route Product Owner scope conversion is missing.
- m-01: accepted_by must be derived from or equal the authenticated human actor at the application boundary.
- Formal human Product Member-only acceptance is now explicit. Task/Product lock protocol improved, but no inherited condition is closed by assertion.
- C-1…C-5 and evidence contract drift remain OPEN. V0.6 is not Owner-accepted. Next candidate is V0.7 documentation remediation; implementation remains unauthorized.


## 11. V0.7 targeted independent review — requested 2026-12-24

### 11.1 Candidate and review boundary

- Candidate: [Product-owned WorkPackage V0.7](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.7.md), dev-ai-om/main commit `f1285b03a2d18b67df931d059b838a5cc41495f2`.
- V0.6 independent review verdict NEEDS REVISION applies to V0.6 only; it must not be carried forward or pre-judged for V0.7.
- Review mode: independent, read-only review of domain consistency, physical child-record persistence, route/application coverage, authorization, actor identity, binding history and migration compatibility.
- Reviewer MUST freshly recheck ai-pm default-branch HEAD and inspect exact current route definitions, migrations, application methods, internal entry points and tests. Prior V0.6 pins are orientation only, not proof of complete coverage.

### 11.2 Mandatory V0.7 review questions

1. Does §17 provide a coherent unbound persistence target for Task revisions, criteria, beneficiary relations, Product Acceptance, revision pointers, evidence and execution-only Run/claim records? Verify every physical table, NOT NULL, FK, unique index, tenant anchor and consumer.
2. Are the logical identity and nullable Project-provenance rules compatible with existing schema and history? Identify any missing child table or hidden Project dependency.
3. Does binding preserve historical provenance without filling old NULL Project fields, re-keying acceptance, inventing human actors or creating retroactive Run records?
4. Does the Task revision / acceptance rule correctly prevent stale acceptance from satisfying completion after the Task contract changes? Verify against current revision and acceptance behavior; return ambiguity to Owner if it changes policy.
5. Does §18 cover every existing Task HTTP route and alias, REST adapter, MCP tool, command path, intake/import, scheduler, Run claim/retry/dispatch, internal service, projection and administrative path? Add exact method/path/tool identifiers and source evidence.
6. Can all routes resolve Task Owner before requiring Project visibility while preserving tenant isolation, fail-closed behavior, non-disclosing 404 and separate Project artifact authorization?
7. Does formal Product Acceptance derive and persist the authenticated human principal, reject caller-supplied identity mismatch, preserve workflow `source`, and enforce Product membership for Owner and beneficiary Products?
8. Prove direct Task PATCH and all status mutation paths cannot bypass the shared Completed gate, revision checks, audit/activity and registry behavior.
9. Revalidate the Task/Product lock protocol against beneficiary add/withdraw, acceptance, completion, Run claim, Product lifecycle, Product–Project withdrawal/binding, WorkPackage Primary assignment and Git projection.
10. Explicitly disposition V0.6 M-01, M-02 and m-01. Keep C-1…C-5 and evidence contract drift open unless independently evidenced as closed.
11. Return any new Owner business decision explicitly. Do not decide on the Owner's behalf.

### 11.3 Required output

- Verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT.
- Findings classified Critical / Major / Minor / Observation, with exact repository, commit, file path, line/schema and test evidence.
- Exact ai-pm HEAD and candidate blob/commit.
- Route inventory and physical child-table inventory, including omissions and unverified paths.
- Explicit V0.6 finding disposition and C-1…C-5/evidence-drift status.
- State whether V0.7 is technically coherent for Owner Acceptance; do not treat review PASS as Owner Acceptance.
- No implementation repository writes, SQL/DDL/migration/backfill/API/test changes, merge, release or deployment.


## 12. V0.7 independent review result — 2026-12-24

- Report: [DEV-REVIEW-140 V0.7 independent review](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.7.md).
- Candidate: [Product-owned WorkPackage V0.7](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.7.md), current blob `7599d5012116e3572de921ee1e1cf8a21ef55440`.
- ai-pm source baseline freshly rechecked: `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Verdict: **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 2 Observation).
- V0.6 M-01 and M-02 remain OPEN; application acceptance actor identity m-01 remains OPEN. V0.7 review found unconfirmed Task-revision freshness policy and Product-native legacy cutover semantics requiring explicit disposition.
- C-1…C-5 and evidence contract drift remain OPEN. V0.7 is not eligible for Owner Acceptance.
- Next step: V0.8 documentation remediation only. No ai-pm implementation, schema, migration, API, tests, merge, release or deployment were authorized.


## 13. V0.8 targeted independent review — requested 2026-12-24

- Candidate: [Product-owned WorkPackage V0.8](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.8.md), documentation commit `32ab3604a885c80fadd1283adc18b8d7d8532a73`.
- V0.7 verdict NEEDS REVISION applies to V0.7 only; V0.8 requires a fresh independent review.
- Review scope: verify V0.8's physical Task persistence inventory, exact verified route/method/handler matrix, explicit unenumerated surfaces, acceptance actor identity contract, legacy compatibility matrix and unresolved Owner decision O-01.
- Mandatory checks:
  1. Recheck current ai-pm HEAD and every physical table named in V0.8 against migrations/schema; confirm NOT NULL, FK, tenant anchors, indexes, triggers/RLS and all Task-reference tables. Identify omissions rather than assuming the minimum inventory is exhaustive.
  2. Verify each method/path/handler in §4 against route registration at exact HEAD; enumerate remaining aliases, TaskPlan/Run routes and nested resources. Do not promote unverified routes to verified facts.
  3. Search every Task status write, creation, revision, acceptance, beneficiary, audit/activity/registry writer and all REST/MCP/intake/scheduler/event/admin callers.
  4. Verify actor identity is derived from authenticated human principal at the application boundary; identify whether current code still permits accepted_by mismatch.
  5. Verify compatibility matrix preserves all historical Task, beneficiary, acceptance, revision, Run and WP identities without guessed Owner or fabricated provenance.
  6. Do not decide O-01. Confirm both options are accurately stated and the implementation gate blocks any new freshness rule pending Owner decision.
  7. Keep C-1…C-5 and evidence contract drift OPEN unless exact independent evidence proves closure.
- Required output: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT; finding severity counts; exact HEAD and candidate blob; physical table and route inventory; disposition of V0.7 findings; explicit Owner decision dependency.
- Read-only review only. No ai-pm writes, implementation, SQL/DDL/migration/backfill/API/test changes, PR, merge, release or deployment.


## 14. V0.8 targeted independent review completed — 2026-12-24

- Report: [DEV-REVIEW-140 V0.8 independent review](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.8.md).
- Candidate: V0.8 blob `5eef5682942a4a80b3e906d7072401e6c47891c6`; documentation delivery commit `32ab3604a885c80fadd1283adc18b8d7d8532a73`.
- ai-pm source baseline freshly rechecked: `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`.
- Verdict: **NEEDS REVISION** (0 Critical / 2 Major / 1 Minor / 2 Observation).
- M-01: V0.8 names a minimum Task persistence inventory but omits concrete Task-referencing objects including `delivery.continuation`, `delivery.interaction_response`, `delivery.task_checkpoint`, `delivery.task_interaction`, `delivery.worker_command`, `governance.review_approval`, `delivery.blocker.blocked_task_id`, and other named execution/reference records. C-1 remains OPEN.
- M-02: V0.8 route matrix incorrectly records delivery-refs as GET; source registers POST. Task list and policy-override routes are also missing from the matrix. C-1/C-2 remain OPEN.
- m-01: authenticated-human actor persistence rule is clear in the candidate, but current application function still checks membership against `accepted_by.unwrap_or(actor.principal_id)` and persists the caller-supplied optional value.
- O-01 is correctly left for Owner decision; the review does not choose Option A or B. O-02 compatibility matrix remains unproven by row-level parity/cutover evidence.
- C-1…C-5 and evidence contract drift remain OPEN. V0.8 is not Owner-accepted. Recommended next step: V0.9 documentation-only remediation; no implementation authorization.
- No ai-pm source, schema, API, test, migration, PR, merge, release or deployment changes were made.


## 15. V0.9 targeted independent review request — 2026-12-24

- Candidate: [Product-owned WorkPackage V0.9](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.9.md), blob `68046e3fb4d7877b215bd83f4680a4d7705db5f0` (re-fetch before review).
- Remediation input: V0.8 review report, verdict NEEDS REVISION (0 Critical / 2 Major / 1 Minor / 2 Observation).
- Source baseline: ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; recheck current HEAD before review and implementation.
- Review scope:
  1. Verify every newly named Task-reference table against the exact pinned migration and current schema; distinguish direct FK, Task ID without FK, nullable reference and indirect consumer.
  2. Confirm no baseline Task-reference object remains omitted from the V0.9 named inventory; identify any additional references from migrations 0001–0075.
  3. Verify delivery-refs is POST, Task list is GET, and policy-override is PUT/DELETE against exact router registrations.
  4. Verify current Project guards and acceptance actor mismatch remain accurately described as current behavior, not target behavior.
  5. Keep O-01 undecided; keep C-1…C-5 and evidence-contract drift OPEN unless exact evidence proves closure.
- Required verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT, with severity counts, exact candidate blob and source HEAD, table/route omission analysis and V0.8 finding dispositions.
- Read-only independent review only. No ai-pm writes, implementation, SQL/DDL/migration/backfill/API/test changes, PR, merge, release or deployment.


## 16. V0.9 targeted independent review result — 2026-12-24

- Candidate: [Product-owned WorkPackage V0.9](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.9.md), blob `68046e3fb4d7877b215bd83f4680a4d7705db5f0`.
- Fresh source baseline: ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; matches the candidate's pinned baseline.
- Verdict: **NEEDS REVISION** — 0 Critical / 1 Major / 1 Minor / 2 Observation.
- Major M-01 remains: `delivery.task_repository` direct Task FK is absent from the physical inventory; `acceptance_criterion_verdict` schema is known but described as unknown; `review_finding` indirect Task-dependent review record is omitted.
- V0.8 M-02 targeted corrections verified: delivery-refs POST, Task list GET, policy-override PUT/DELETE. Full route/internal caller census remains OPEN.
- m-01 authenticated acceptance actor mismatch remains an implementation conformance gate; O-01 remains undecided; O-02/C-1…C-5/evidence contract drift remain OPEN.
- Full report: [DEV-REVIEW-140 V0.9](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.9.md).
- Read-only source review; only this governance review record/report was written. No ai-pm implementation/schema/API/test changes, PR, merge, release or deployment.


## 17. V0.10 targeted independent review request — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.10](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.10.md), blob `606ff453ac9f92a549e8bf4d1b6ae85a2df6124f`.
- Remediation input: V0.9 report NEEDS REVISION (0 Critical / 1 Major / 1 Minor / 2 Observation).
- Fresh source baseline used for this remediation: ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; baseline migration blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- Review scope:
  1. Verify `delivery.task_repository` exact baseline columns/defaults/CHECK/composite Task FK and delete action.
  2. Verify `delivery.acceptance_criterion_verdict` exact columns, CHECKs, PK/unique constraints and criterion/Run/tenant-Project FKs; ensure it is classified as indirect Task dependency, not direct Task ID.
  3. Verify `delivery.review_finding` exact columns, PK/unique constraints and criterion/Run/tenant-Project FKs.
  4. Check whether V0.10's additions are internally consistent with the prior physical inventory and the explicit C-1 completeness caveat.
  5. Retain O-01 undecided; do not close C-1…C-5 or evidence-contract drift without complete source evidence.
- Required verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT, severity counts, exact candidate blob and source HEAD, per-object evidence and V0.9 finding dispositions.
- Read-only independent review only. No ai-pm writes, implementation, SQL/DDL/migration/backfill/API/test changes, PR, merge, release or deployment.


## 18. V0.10 targeted independent review result — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.10](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.10.md), exact blob `606ff453ac9f92a549e8bf4d1b6ae85a2df6124f`.
- Source HEAD rechecked: ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; baseline migration blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- Verdict: **NEEDS REVISION** — 0 Critical / 1 Major / 0 Minor / 0 Observation.
- M-01: `acceptance_criterion_verdict` also has `decided_by REFERENCES core.principal(id)`, omitted from the candidate's exact FK list; both `acceptance_criterion_verdict` and `review_finding` have immutable-update triggers omitted from their inventory facts.
- V0.9's three named omissions are corrected at the targeted identification/classification level; the exact schema/trigger omissions above prevent PASS.
- C-1…C-5 and evidence-contract drift remain OPEN; O-01 remains undecided; m-01 remains an implementation conformance gate; O-02 remains open.
- Full report: [DEV-REVIEW-140 V0.10](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.10.md).
- Read-only review. No ai-pm source/schema/API/test changes, PR, merge, release or deployment.
- Recommended next step: V0.11 documentation-only correction, then fresh targeted review.


## 19. V0.11 targeted independent review request — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.11](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.11.md), exact blob `a1a828ffb0c182767df1b5a40146477941e886ba`.
- Remediation input: V0.10 independent review NEEDS REVISION (0 Critical / 1 Major / 0 Minor / 0 Observation).
- Source baseline rechecked: ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; migration `migrations/0001_baseline.sql`, blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- Review scope:
  1. Verify nullable `acceptance_criterion_verdict.decided_by → core.principal(id)` FK.
  2. Verify `trg_criterion_verdict_immutable BEFORE UPDATE` and `trg_review_finding_immutable BEFORE UPDATE`, including invocation of `delivery.forbid_row_update()`.
  3. Verify the function body raises an exception with `OLD.id`, `TG_TABLE_SCHEMA`, and `TG_TABLE_NAME`, so the trigger rejects UPDATE.
  4. Confirm the three V0.10 M-01 corrections are reflected in the candidate's exact known schema facts without overstating full inventory completeness.
  5. Keep C-1…C-5 and Evidence Contract Drift OPEN; keep O-01 undecided; do not infer Owner Acceptance or implementation authorization.
- Required verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT, severity counts, exact candidate blob/source HEAD and line-level evidence.
- Read-only independent review only. No ai-pm writes, implementation, SQL/DDL/migration/backfill/API/test changes, PR, merge, release or deployment.


## 20. V0.11 targeted independent review result — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.11](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.11.md), exact blob `a1a828ffb0c182767df1b5a40146477941e886ba`.
- Source HEAD rechecked: ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; baseline migration blob `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566`.
- Verdict: **PASS WITH CONDITIONS** — 0 Critical / 0 Major / 0 Minor / 0 Observation.
- V0.10 M-01 fully closed within targeted scope: nullable `acceptance_criterion_verdict.decided_by → core.principal(id)` FK; immutable-update triggers on `acceptance_criterion_verdict` and `review_finding`; exact `delivery.forbid_row_update()` exception behavior.
- Full report: [DEV-REVIEW-140 V0.11](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.11.md).
- Conditions remain: C-1…C-5 and Evidence Contract Drift OPEN; O-01 undecided; O-02 open; acceptance actor mismatch remains an implementation conformance gate.
- This targeted verdict is not Owner Acceptance or implementation authorization. No ai-pm implementation/schema/API/test changes, PR, merge, release or deployment.


## 21. V0.12 targeted independent review request — O-01 decision incorporated — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.12](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.12.md), exact blob `c214f4e400db74ab8a655b80d8ef28af5a2b1c32`.
- V0.12 records the Owner-approved O-01 Option A: Product Acceptance is bound to the exact Task Revision; older-revision acceptance remains immutable history but does not satisfy the current-revision gate; each required Product must re-accept the current revision through an authenticated human Product Member.
- Review scope: verify internal consistency with the existing acceptance model, revision pointers, completion gate, historical records and O-02 compatibility matrix. Identify exact implementation paths that must enforce revision freshness, but do not modify ai-pm.
- Keep C-1…C-5 and Evidence Contract Drift OPEN absent complete evidence. Do not infer overall Owner Acceptance or implementation authorization.
- Required verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT, severity counts, exact candidate blob and source HEAD, plus explicit disposition of O-01 and V0.11 conditions.
- Read-only independent review only. No ai-pm writes, implementation, SQL/DDL/migration/backfill/API/test changes, PR, merge, release or deployment.


## 22. V0.12 targeted independent review result — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.12](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.12.md), exact blob `c214f4e400db74ab8a655b80d8ef28af5a2b1c32`.
- Source HEAD rechecked: ai-pm `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26`; inspected source blobs: `task_products.rs` `53fd8e692b68f4ad82268a93c37f976ce55e1eed`, migration 0045 `af81384aafefc535100a2af85184b13d2adba40c`, migration 0042 `024ad98e84e77540c31d4a52554d6c9ddf64f228`.
- Verdict: **NEEDS REVISION** — 0 Critical / 1 Major / 2 Minor / 0 Observation.
- M-01: exact-revision acceptance decision is recorded, but the target persistence contract does not require a non-null exact Revision for new acceptance rows or define tenant-safe same-Task Revision FK; current `acceptance_gate` checks latest result only and does not compare `task_revision_id` with `current_task_revision_id`; current write path accepts a nullable Revision.
- m-01: candidate §2/header retain stale O-01 undecided / returned-to-Owner metadata despite §§6 and 15 recording the approved decision.
- m-02: request header still labels V0.11 as current while §21 requests V0.12.
- O-01 business decision: **DECIDED — Option A approved**. M-01 is technical design/conformance work and does not reopen the Owner decision.
- C-1…C-5, Evidence Contract Drift and O-02 remain OPEN; actor identity mismatch remains an implementation conformance gate.
- Full report: [DEV-REVIEW-140 V0.12](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.12.md).
- Read-only source review; no ai-pm writes, implementation, SQL/DDL/migration/backfill/API/test changes, PR, merge, release or deployment.
- Recommended next step: V0.13 documentation-only remediation, then fresh targeted review.


## 23. V0.13 targeted independent review request — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.13](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.13.md), exact blob to be pinned after commit.
- Review focus: V0.12 M-01 exact-revision acceptance target contract; tenant-safe same-Task composite FK; exact current-Revision gate predicate; explicit legacy null/unverifiable Revision exclusion; write-time freshness and Task-first concurrency contract.
- Verify V0.12 m-01/m-02 metadata corrections: current O-01 is decided Option A; V0.13 is current candidate while V0.11/V0.12 remain historical.
- Confirm no target wording falsely claims implementation conformance or closes C-1/C-2/C-3/C-4.
- Inherited C-1…C-5, Evidence Contract Drift and O-02 remain OPEN; actor identity mismatch remains an implementation conformance gate.
- Scope is documentation candidate + pinned source evidence only; no ai-pm implementation, SQL/DDL/migration/backfill/API/test/PR/merge/release/deployment.


## 24. V0.13 targeted independent review result — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.13](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.13.md), exact blob `5e6a53df57ea53155dfa0a1cf488d4b55e689fd3`.
- Source HEAD rechecked: ai-pm `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; migration 0045 `af81384aafefc535100a2af85184b13d2adba40c`; migration 0042 `024ad98e84e77540c31d4a52554d6c9ddf64f228`; `task_products.rs` `53fd8e692b68f4ad82268a93c37f976ce55e1eed`.
- Verdict: **PASS WITH CONDITIONS** — 0 Critical / 0 Major / 0 Minor / 0 Observation.
- V0.12 M-01 closed within targeted design scope: exact non-null Revision for new formal acceptance; tenant-safe same-Task composite FK; current-Revision-only latest-decision gate; explicit legacy-unbound null Revision history excluded from current gate; Task-first write freshness/concurrency contract.
- V0.12 m-01 closed: O-01 Option A metadata is current and consistent.
- V0.12 m-02 closed: V0.13 is the current candidate in this request header; earlier candidate verdicts remain historical.
- O-01 remains DECIDED. Existing ai-pm source still does not conform to the target Revision gate/write contract; this remains an implementation gate.
- C-1…C-5, Evidence Contract Drift and O-02 remain OPEN; actor identity mismatch remains an implementation conformance gate.
- Full report: [DEV-REVIEW-140 V0.13](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.13.md).
- No ai-pm implementation/schema/API/test changes, no PR/merge/release/deployment, no Owner Acceptance or implementation authorization.

## 13. V0.14 Alpha bounded review — completed 2026-12-25

- Candidate: [V0.14 Alpha](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.14-Alpha.md), exact blob `7efd874fae0e0ab6bd9a4e9b24f7db725e8c7679`.
- Report: [V0.14 Alpha bounded independent review](DEV-REVIEW-140-V0.14-Alpha有界独立评审报告-2026-12-25.md).
- Verdict: **NEEDS REVISION** (Critical 0 / Major 1 / Minor 1 / Observation 1).
- Major M-01: V0.14 and the governing task still require historical business-data preservation, contrary to Owner clarification that Alpha need not retain historical business data. Remove legacy-row preservation/read-parity requirements and define a safe destructive reset/cutover; retain operational migration recovery and governance audit trail.
- Minor m-01: define Product–Project link withdrawal behavior after Task binding.
- This bounded review does not close exhaustive C-1…C-5 or Evidence Contract Drift, does not constitute Owner Acceptance and does not authorize implementation. No ai-pm implementation changes.


## 14. V0.15 Alpha bounded re-review request — 2026-12-25

- Candidate: [Product-owned WorkPackage V0.15 Alpha](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.15-Alpha.md), candidate exact blob `d4489ad061da89bac3bccd18d1827322f0705107` (updated with Owner confirmation: no real users; no historical application business-data retention).
- Remediation basis: V0.14 report NEEDS REVISION (M-01 historical business-data retention; m-01 Product–Project link withdrawal semantics).
- Owner clarification to enforce: the product has no real users and remains in development; no historical application business data needs to be retained. A database recreation or controlled destructive reset is permitted; no historical business-data migration, compatibility layer, legacy classification, backfill, dual-read or dual-write is required. No legacy Acceptance classification, historical beneficiary preservation, old Project-owned WorkPackage read parity, historical backfill, dual-read or dual-write requirement. Governance decisions/reports/Git history are not application business data and remain intact.
- Product–Project withdrawal after Task binding: withdrawal blocks future bindings only; existing bound Tasks retain their execution Project; every subsequent Project operation continues to enforce that Project's own authorization.
- Review checks: (1) no residual historical business-data preservation requirement remains in normative Alpha sections; (2) exact-Revision Acceptance remains mandatory for all post-cutover Acceptance rows; (3) cutover boundary, operator confirmation, operational recovery and post-cutover validation are explicit; (4) no already-applied migration history is rewritten; (5) link-withdrawal semantics are consistent across domain, authorization, migration and tests; (6) touched-surface bounded evidence and four authorization boundaries remain intact.
- Verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT, with severity counts and exact candidate blob. Do not treat this review as Owner Acceptance or implementation authorization.
- Documentation and read-only review only. No ai-pm source/schema/API/test/migration/runtime data changes, PR, merge, release or deployment.

## 15. V0.15 Alpha bounded consistency review result — 2026-12-25

- Candidate exact blob: `d4489ad061da89bac3bccd18d1827322f0705107`.
- Report: [V0.15 Alpha bounded review report](DEV-REVIEW-140-V0.15-Alpha有界复审报告-2026-12-25.md).
- Verdict: **PASS WITH CONDITIONS** — Critical 0 / Major 0 / Minor 2 / Observation 2.
- V0.14 M-01 historical business-data retention mismatch is closed in the V0.15 candidate; m-01 Product–Project link withdrawal behavior is defined. Exact-Revision Acceptance, authorization separation and unbound execution restrictions remain coherent at target-contract level.
- Minor conditions: add an explicit four-part link-withdrawal test to the implementation evidence matrix; clarify “full cutover program” as excluding generalized migration work, not the bounded Alpha reset/cutover plan.
- **Review independence limitation:** this report is a same-assistant consistency review, not an independent external review. The independent-review gate remains pending external confirmation.
- ai-pm `master` rechecked at `277ff0b1922eb575d683e40dbe50e9477ebc1f26`, matching the candidate pin; no implementation source audit was performed.
- C-1…C-5 and Evidence Contract Drift remain open/deferred as scoped. V0.15 was subsequently Owner-accepted as the Alpha design baseline with conditions; focused implementation planning is authorized, implementation remains NOT AUTHORIZED. No ai-pm changes, PR, merge, release or deployment.


## 16. Owner Acceptance disposition — 2026-12-25

- [Owner Acceptance decision](../../治理/DEV-DECISION-140-V0.15-Alpha设计基线Owner-Acceptance-2026-12-25.md) records acceptance of exact candidate blob `d4489ad061da89bac3bccd18d1827322f0705107` as the DEV-TASK-140 Alpha design baseline, with conditions.
- Focused implementation planning is authorized. The two Minor findings and §11 deliverables are carried into that planning.
- The bounded review remains honestly labeled same-assistant / NOT INDEPENDENT. Any separately required external review remains a distinct quality gate.
- No implementation, schema, migration, API, test, runtime-data, destructive-reset, deployment or release authorization is granted.
