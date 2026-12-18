# DEV-TASK-028 — Project Cognition Bootstrap Read Model and Intake Recovery

- Status: **Proposed**
- Authorization: **Not Authorized** — inactive until Domain Object / WorkPackage model adjustment is accepted and the Owner explicitly reactivates this Task
- Last Updated: `2026-12-09`
- Execution Links: None — implementation has not been activated; linked PRs are historical/proposal provenance only
- Goal: [DEV-GOAL-001](../goals/DEV-GOAL-001-ai-pm-self-development.md)
- Type: DESIGN + IMPLEMENTATION + VALIDATION
- Priority: P1
- Owner: AI-PM development Goal Owner
- Target implementation repository: [Idevance/ai-pm](https://github.com/Idevance/ai-pm)
- Management repository: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om)
- Related Domain adjustment: [DEV-TASK-027 domain-object audit PR #27](https://github.com/Idevance/dev-ai-om/pull/27) — its WorkPackage / WorkObjectEntry / Requirement / Milestone reconciliation must be completed and incorporated into the mainline before this Task is activated.
- Prior design/evidence proposal: [PR #29](https://github.com/Idevance/dev-ai-om/pull/29) — branch-only material; not an approved mainline specification.
- Source evidence baseline inspected: `Idevance/ai-pm` master `3354921c992171343e7c285043942ee856327588` (2026-12-08). Re-audit the exact source HEAD when activated.
- Cognition context loaded: `dev-ai-om/main` — `docs/cognition/README.md`, `loading-policy.md`, `kb.md`, `product-cognition.md`, `project-cognition.md`; source revisions recorded in the execution conversation. These documents are currently Proposed/baseline status and must not be represented as formally approved domain decisions.

## 1. Objective

After the Domain Object / WorkPackage model adjustment is completed and this Task is explicitly reactivated by the Owner, implement an additive, read-only Command Center projection for Product Cognition (PC), Project Cognition (ProjC) and Knowledge Base (KB), and provide a governed recovery path for Verify-to-Intake submission failures.

This Task is registered now for traceability and planning only. **No implementation work is authorized while it remains Proposed/inactive.**

## 2. Domain terminology and authority

- PC means **Product Cognition**.
- ProjC means **Project Cognition**.
- KB remains the reusable knowledge/evidence domain.
- Requirements, Tasks, WorkPackages, WorkObjectEntries and Milestones retain their own domain ownership; they must not be silently reclassified as cognition objects or copied wholesale into KB.
- Respect the Owner-confirmed bootstrap boundaries recorded in the current discussion: PC remains Project-scoped; do not automatically bind a Repository; do not bulk-copy Requirements/Tasks into KB; preserve Legacy cognition compatibility without new dual-write; defer Team-shared KB ownership; inspect existing persistence before proposing any migration.

## 3. Scope after activation

### A. Command Center read model

- Add one independently degradable, additive summary block for PC / ProjC / KB.
- Preserve all existing Command Center blocks, eight InitItem keys, three required keys, seven InitItem states and `not_determinable` completion semantics.
- Keep existing `project_cognition` (Discovery) and `code_analysis` (repo_import) meanings unchanged.
- Report PC identity skeleton presence separately from revision/proposal/publication maturity.
- Report ProjC state per Repository; distinguish observed remote HEAD from selected/confirmed analysis commit.
- Report source-backed KB Document/Revision and Memory lifecycle separately. Empty source state is valid; do not create empty placeholder objects.
- Keep all queries tenant/project scoped and independently degradable. The read path must not invoke writes, repairs, Verify, Analyze, Intake submission, proposal or publication.

### B. Verify-to-Intake failure recovery

- Record pre-acceptance snapshot Intake submission failures using the existing append-only `governance.audit_log.after_data` mechanism if the exact current schema and authorization checks validate this approach.
- Record the exact Repository and commit SHA, original `repo_verify:{repository}:{commit}` idempotency key, bounded failure classification and retryability; never store credentials or unbounded raw errors.
- Add an explicit authorized retry that replays the exact failed commit, not whichever HEAD happens to be current.
- Enforce Repository ownership, tenant/project isolation, non-archived state, selected/confirmed commit adoption and the existing open-report guard.
- Preserve distinct `repo_verify`, `repo_confirm` and `repo_analyze` semantics. An equivalent already-accepted `repo_confirm` for the same commit must not create duplicate work.
- If the database/audit store is unavailable, disclose that durable failure evidence could not be recorded; do not claim guaranteed persistence.
- Prefer existing persistence. Any new table or migration requires a separate design and explicit Owner approval before implementation.

### C. Frontend and validation

- Add an optional, backward-compatible frontend type and display.
- Reuse existing human-action and risk surfaces for actionable links; the cognition summary itself remains read-only.
- Add tests for empty and mixed multi-Repository states, stale observed HEAD, human commit adoption, pending proposal, same-commit retry, idempotency, permissions and tenant isolation.
- Run relevant Rust and frontend checks on the exact implementation HEAD and record commit/CI evidence.

## 4. Non-goals

- No automatic Repository binding.
- No bulk-copy of Requirements, Tasks or other business objects into KB.
- No new generic initialization entity.
- No change to existing InitItem semantics or required keys.
- No Legacy cognition deletion, backfill or new dual-write.
- No Team-shared KB ownership redesign within this Task.
- No production data backfill, deployment, release or publication.
- No schema migration without a separate Owner-approved design.
- No change to the WorkPackage / WorkObjectEntry / Requirement / Milestone domain model; this Task consumes the reconciled model and must not pre-empt it.

## 5. Dependencies and activation gate

This Task remains inactive until all conditions below are satisfied:

1. The Domain Object adjustment Task/decision work (currently tracked through [PR #27](https://github.com/Idevance/dev-ai-om/pull/27)) has completed the WorkPackage, WorkObjectEntry, Requirement ownership and Milestone relationship reconciliation.
2. The reconciled domain model is recorded in `dev-ai-om/main` and relevant formal product/architecture decisions are approved in their canonical authority repository where required.
3. The Owner reviews the final PC / ProjC / KB bootstrap design against that domain baseline and explicitly reactivates this Task.
4. The exact `ai-pm/master` source, migrations, tests and relevant open PRs are re-audited at activation time.

The previous six bootstrap boundary choices remain the working constraints for this Task, but do not override any later Owner-approved Domain decisions. Conflicts must be surfaced before implementation.

## 6. Deliverables

- Approved implementation design and compatibility matrix aligned with the reconciled Domain model.
- Additive Command Center PC / ProjC / KB read model and frontend projection.
- Durable, exact-commit retry evidence and authorized retry operation, reusing existing persistence where valid.
- Unit/integration/API/frontend tests and exact-head CI evidence.
- Updated capability and cognition references after implementation is verified.

## 7. Acceptance criteria

- Existing Command Center clients and InitItem consumers remain backward-compatible.
- PC, ProjC and KB facts are reported independently with explicit maturity/freshness and unknown/unavailable semantics.
- Per-Repository ProjC status cannot be inferred from another Repository.
- A failed pre-acceptance Verify-to-Intake submission can be explicitly retried for the exact commit when durable failure evidence exists.
- Retry cannot bypass human adoption of the selected/confirmed commit or duplicate equivalent accepted work.
- Tenant/project authorization and audit behavior are covered by tests.
- No unapproved migration, production backfill, deployment or release occurs.
- Implementation claims are backed by exact commit and relevant passing CI/test evidence.

## 8. Authorization and current disposition

- Owner authorization in this conversation: **register this work as a Task and defer it until the Domain adjustment is completed**.
- Current status: **Proposed / inactive**.
- Authorized now: documentation registration on `dev-ai-om/main` only.
- Not authorized now: source implementation, migrations, database writes/backfills, PR creation, deployment, release or final acceptance.
- Reactivation requires a separate explicit Owner instruction after the Domain adjustment is incorporated.

## 9. Change history

- 2026-12-08 — Registered on `dev-ai-om/main` by Owner direction. Deferred pending completion of the Domain Object / WorkPackage model adjustment. The repository workflow is mainline-only; no feature branch or pull request is to be created for this repository.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Proposed** with Authorization **Not Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
