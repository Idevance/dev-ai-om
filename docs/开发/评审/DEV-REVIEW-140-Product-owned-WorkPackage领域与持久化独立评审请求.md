# DEV-REVIEW-140 — Product-owned WorkPackage 领域与持久化修订候选独立评审请求

- Review ID: `DEV-REVIEW-140`
- Parent Task: [DEV-TASK-140](../任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Candidate: [Product-owned WorkPackage 领域与持久化修订候选 V0.2](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.2.md)
- Status: **Completed — independent review delivered 2026-12-24**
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
