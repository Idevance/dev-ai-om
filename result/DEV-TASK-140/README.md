# result/DEV-TASK-140 — Product-owned WorkPackage 领域与持久化兼容设计

- Task: [DEV-TASK-140](../../docs/开发/任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Governance issue: [dev-ai-om#52](https://github.com/Idevance/dev-ai-om/issues/52)
- Status: **Design candidate V0.1 registered; independent review requested**
- Source branch: `docs/dev-task-139-product-centric-frontend-ia`
- Parent coordination: DEV-TASK-139 (documentation maintained directly on `main`; accidental PR #51 closed unmerged).

## Artifacts

| Artifact | Purpose | Status |
|---|---|---|
| [Product-owned WorkPackage design candidate V0.1](../../docs/设计/Product-owned-WorkPackage领域与持久化修订候选-V0.1.md) | Product ownership, cross-Project Task model, persistence/migration questions and password-change scenario | DRAFT |
| [DEV-REVIEW-140](../../docs/开发/评审/DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md) | Independent design review request | Requested; reviewer pending |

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
