# DEV-TASK-044 — KB Git Canonical Content and Database Projections

- Task ID: `DEV-TASK-044`
- Goal: `DEV-GOAL-001`
- Type: DESIGN + IMPLEMENTATION + VALIDATION
- Status: **Proposed**
- Authorization: **Not Authorized**
- Last Updated: `2026-12-09`
- Owner: KB storage engineering
- Execution Links: None
- Result Directory: `result/DEV-TASK-044/`
- Related: DEV-TASK-041, DEV-TASK-042, DEV-TASK-043, KB-MARKDOWN-GIT-STORAGE-TOPOLOGY-V1
- Source baseline: to be refreshed at activation

## 1. Objective

Implement Markdown + Git as the sole canonical authority for KB Document and Memory content, with PostgreSQL as an auxiliary query/workflow/projection store.

## 2. Scope

- Finalize Front Matter schema and immutable revision locator.
- Define publication manifest/ledger and attributable human approval binding.
- Implement one canonical Git write path and safe content reads.
- Project parsed metadata, hashes, revision lookup, workflow state and section indexes into KB-owned DB.
- Implement idempotent event handling, direct-read freshness checks, reconciliation and full rebuild.
- Add fault-injection tests for Git/DB/event failure and out-of-order delivery.

## 3. Non-goals

- No PG/Git dual-primary writes.
- No vector activation, retention policy or corpus sharding without separate evidence/approval.
- No production content migration or Team corpus provisioning unless separately authorized.

## 4. Inputs and constraints

- DEV-TASK-041–043 accepted.
- Markdown + Git sole content authority is an existing Owner-confirmed direction.
- Database is auxiliary; projection cannot silently override canonical Markdown.
- Team ownership and Project association are separate; Front Matter is not ACL.
- Binary originals remain in Source/Artifact storage.

## 5. Deliverables

1. Front Matter schema and validation.
2. Git revision/publication protocol.
3. DB projection and reconciliation implementation.
4. Fault-injection and rebuild test suite.
5. Operational runbook for projection lag/failure.

## 6. Acceptance criteria

- [ ] No canonical body write exists outside the Git write path.
- [ ] Exact revision resolves to immutable commit/blob and matching content hash.
- [ ] DB projection can be deleted/rebuilt without losing canonical body.
- [ ] Git-success/DB-failure and Git-failure paths are deterministic and tested.
- [ ] Human confirmation is cryptographically/transactionally attributable according to accepted contract.
- [ ] Current/historical/superseded/withdrawn retrieval semantics are preserved.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-041, 042, 043.
- Risk: approval workflow state and Git commit atomicity need a precise design; avoid DB claiming publication before Git succeeds.

## 8. Authorization boundary

- Authorized actions: None until activated.
- Prohibited: production migration, credentials outside task scope, dual-write, deployment or release.

## 9. Execution and evidence

None — not dispatched.

## 10. Status log

- 2026-12-09: Created **Proposed / Not Authorized**.

## 11. Completion / closure

Requires independent review, fault-injection evidence and Owner acceptance.
