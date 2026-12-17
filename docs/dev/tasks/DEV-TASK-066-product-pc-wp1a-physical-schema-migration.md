# DEV-TASK-066 — Product PC WP1-A Physical Schema and Migration

- Task ID: `DEV-TASK-066`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION`
- Status: **Cancelled**
- Authorization: **Revoked** — Owner decision `IV-COG-REWRITE-002` (2026-12-17); no further Product PC persistence implementation in `Idevance/ai-pm`
- Last Updated: `2026-12-17`
- Owner: Idevance Owner / Project Control Session
- Execution Links: [ai-pm PR #64](https://github.com/Idevance/ai-pm/pull/64) — historical head `711d0aa085b804ebb67f758d4db4df2a9a4908e6`; closed without merge under `IV-COG-REWRITE-002`; branch `feat/product-pc-wp1a-schema` deleted at Owner request on 2026-12-17; PR commits/review history retained
- Result Directory: `result/DEV-TASK-066/` — coordinator archives reviewed reports; executor write access not granted
- Related Requirements / Work Items / Milestones / WorkPackages: Product PC WP-1; WP1-A in [Product PC WP-1/WP-2 Implementation Task Package](../../designs/PRODUCT-PC-WP1-WP2-IMPLEMENTATION-TASK-PACKAGE-V1-2026-12-16.md)
- Source baseline: `Idevance/ai-pm`, branch `feat/product-pc-wp1a-schema`, exact base `f040e94126f29132b48e8d1fde293a328c12ec42` (2026-12-16)

## 1. Historical objective (no longer authorized)

The original task objective was to implement the Product Cognition physical schema foundation in the separate `pcprod.*` namespace as migration `0067_product_pc_schema.sql` (or the next unused migration number after mandatory preflight), with schema-catalog and PostgreSQL 16 acceptance tests. The schema must enforce Product/Tenant ownership, exact revision membership, immutable published history and fail-closed lifecycle/endpoint constraints without changing legacy Project-scoped `pc.*` / `projc.*`.

## 2. Scope

- Reconfirm the exact branch HEAD and inspect `AGENTS.md`, central Product PC physical design, WP1-A task package, migration directory and migration ledger before writing.
- Implement the 19-table WP-1 inventory under `pcprod`:
  - `cognition_object`, `object_revision`, `document`, `document_revision`;
  - `cognition_version`, `version_object_member`, `version_relationship_member`;
  - `cognition_relationship`, `relationship_revision`;
  - `proposal`, `proposal_object_member`, `proposal_relationship_member`;
  - `approval_decision`, `publication_receipt`;
  - `source_reference`, `object_revision_source`, `relationship_revision_source`, `evidence_assessment`;
  - `write_operation`.
- Implement tenant/Product composite ownership FKs to `core.product(tenant_id,id)`, child composite FKs, uniqueness, checks and query-backed indexes from the approved design.
- Preserve the physical naming correction: `pcprod.document` and `pcprod.document_revision`; do not create `object_document` tables.
- Implement immutable-history protections and database-level integrity needed for exact revision pins and same-version relationship endpoint closure.
- Keep Product PC Markdown bodies Git-authoritative: PostgreSQL stores document identity/revision metadata, exact commit/path and content hash, not a second body authority.
- Reuse existing platform audit/outbox facilities; do not create duplicate audit or outbox tables in WP1-A.
- Add PostgreSQL 16 schema-catalog and negative acceptance tests; update the local migration ledger only as an implementation fact, with central design authority unchanged.

## 3. Non-goals

- No application commands, REST/MCP API, PCGIT coordinator/runtime, Git root provisioning, outbox worker adaptation or typed read-port implementation (WP1-B/C/D/E are separate coordinated Tasks).
- No WP-2 resolver/API implementation.
- No WP-3 D1–D5 decisions, association provenance anchors or ProjC migration/corrections.
- No modification or reinterpretation of legacy `pc.*`, `projc.*` or `ai.cognition_item`; no legacy data migration/backfill.
- No production/shared database access, data movement, deployment, release or PR merge.
- Do not enable Product publication events or claim Product publication is operational.

## 4. Inputs and constraints

- [Product PC Physical Schema Design V1](../../designs/PRODUCT-PC-PHYSICAL-SCHEMA-DESIGN-V1-2026-12-16.md), especially §§3–8, 12 and 15.1–15.8.
- [Product PC WP-1/WP-2 Implementation Task Package](../../designs/PRODUCT-PC-WP1-WP2-IMPLEMENTATION-TASK-PACKAGE-V1-2026-12-16.md), especially WP1-A and §4–§6.
- [Product PC WP-1/WP-2 Implementation Preparation Review](../../governance/reviews/PRODUCT-PC-WP1-WP2-IMPLEMENTATION-PREPARATION-REVIEW-2026-12-16.md).
- `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42` is the pinned source baseline. `migrations/0066_fixture_team_lockdown.sql` is the current migration head at that baseline; mandatory preflight must confirm no newer migration has appeared on the task branch.
- Product owner FK target is `core.product(tenant_id,id)`, established by migration 0063. Product lifecycle is `normal/suspended/resuming/archived`; only `normal` may publish. Product PC rows must not require `project_id`.
- Product publication lock order and Team-membership barrier are specified in physical design §15.1; do not invent a different lock order in schema triggers.
- Current database baseline is PostgreSQL 16; prior WP-6 verification used PostgreSQL 16.16 / `postgres:16`, migration head 0066.
- Repository rule: after adding a migration, force recompilation of sqlx migration macros before testing (see `docs/reference/parallel-development-discipline.md` §1.3). Do not trust stale compiled migration lists.
- Q10 tests are run separately per root `AGENTS.md`; do not fold them into the normal parallel full-suite invocation.

## 5. Deliverables

1. One forward-only migration creating the complete `pcprod.*` relational schema and database integrity guards.
2. Targeted PostgreSQL 16 schema-catalog / negative tests covering all acceptance criteria.
3. Updated `docs/reference/ai-pm-migration-ledger.md` entry for the new migration number.
4. A concise execution report mapping each criterion to exact commit, test command, exit code and CI run (if available).

## 6. Verification baseline

- Source: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`; task branch `feat/product-pc-wp1a-schema`; PRs #62 and #63 are separate, open Draft ProjC work and must remain untouched.
- Behavior/contract: Product PC is separate Product-owned cognition in `pcprod.*`; legacy `pc.*` is not a Product PC fallback; every Product-owned table is tenant/Product anchored; published versions are complete immutable snapshots; Git is Markdown body authority; Product history is not cascade-deleted.
- Test/environment baseline: PostgreSQL 16; migrations 0001–0066; SQLx compile-time migration embedding. Relevant existing full-suite/Q10 execution discipline is in root `AGENTS.md` §6 and `docs/reference/parallel-development-discipline.md`.
- Known limitations: WP1-A alone does not make Product PC commands, Git authority runtime, outbox consumption or reads operational. No production database has been queried or modified by this Task.
- Coverage matrix:
  - Normal: clean PostgreSQL 16 migration from pinned baseline; all expected schema objects exist.
  - Error/negative: cross-tenant and cross-Product references rejected; missing exact revisions rejected; invalid lifecycle publication rejected.
  - Boundary: nullable optional origin Project never becomes Product owner; no `project_id` ownership requirement; exact table names.
  - State/immutability: revision, published version and membership UPDATE/DELETE rejected; relationship endpoints must be members of the same Product version; submitted proposal member set freezes.
  - Permissions/security: DB shape cannot represent an AI/service approval as human; any human-actor DB guard must verify authoritative `core.principal` / Team membership facts, not caller-supplied flags.
  - Integration/contract: existing `pc.*`, `projc.*`, audit and outbox objects remain unchanged; SQLx migration discovery includes the new file after forced rebuild.
  - Build/release: migration applies on a clean ephemeral PG16 database; no deployment or merge.
  - Documentation: migration ledger entry agrees with actual filename and checksum; central design/task package remains the semantic authority.
- Required evidence: exact local commands and results; PostgreSQL version; migration head; catalog query output or test assertions; CI run URL/ID; final diff and branch SHA.
- Baseline provenance: GitHub branch HEAD, physical design and task package checked 2026-12-16.

## 7. Acceptance criteria

- [ ] A1. The migration uses the next free migration number and applies cleanly from the pinned baseline on a clean PostgreSQL 16 database.
- [ ] A2. All 19 required `pcprod.*` tables exist; no parallel `object_document` pair is created.
- [ ] A3. Every Product-owned table has a same-tenant Product composite FK to `core.product(tenant_id,id)`; child references include tenant and Product owner keys.
- [ ] A4. Required unique keys, checks and query-backed indexes match the approved physical design; no speculative vector/trigram/GIN index is introduced.
- [ ] A5. Cross-tenant/Product references and invalid exact revision/member tuples are rejected by PostgreSQL.
- [ ] A6. A relationship revision cannot enter a published Product version unless both exact endpoint revisions are members of that same version.
- [ ] A7. Published versions, version members, object/document/relationship revisions, approval decisions and receipts are immutable; submitted proposal member sets cannot be edited.
- [ ] A8. New Product publication is rejected unless Product status is `normal`; archived/suspended history remains readable and is not cascade-deleted.
- [ ] A9. Markdown body bytes are not stored as an authoritative PostgreSQL copy; document revisions pin exact Git commit/path/content hash metadata.
- [ ] A10. No duplicate Product PC audit/outbox tables and no changes to legacy `pc.*` / `projc.*` / `ai.cognition_item`.
- [ ] A11. Targeted migration/catalog/negative tests pass on PostgreSQL 16; existing relevant ProjC regression tests remain green; Q10 tests are run separately.
- [ ] A12. The final diff contains only WP1-A files, the migration ledger entry and scoped tests; no API/runtime/PCGIT/WP1-B/C/D/E/WP2/WP3 changes.
- [ ] A13. Draft PR is opened for review; no merge, release or deployment is performed.
- [ ] A14. Execution report contains exact evidence for every criterion; unrun checks are explicitly NOT RUN, not PASS.

## 8. Dependencies and risks

- Dependencies: WP-1 physical design approved; WP1-A through WP1-E implementation authorization recorded; exact branch and migration baseline pinned.
- Risks / blockers: migration numbering collision; SQLx compile-time migration cache; subtle composite FK/trigger errors; PostgreSQL constraint-trigger timing; physical design details that require Owner decision. If a required semantic choice is not specified by the approved design, stop and report rather than invent it.

## 9. Historical authorization boundary (revoked)

- The 2026-12-16 authorization permitted WP1-A-only changes on `Idevance/ai-pm`; it did not authorize merge, deployment or WP1-B/C/D/E, WP-2 or WP-3.
- Effective 2026-12-17, that implementation authorization is revoked by [IV-COG-REWRITE-002](../../governance/decisions/IV-COG-REWRITE-002-DEV-TASK-066-PR64-RECONCILIATION-2026-12-17.md).
- No further changes to PR #64, its branch, Migration 0068 or ai-pm Product PC persistence are authorized under this Task. The branch and artifacts are retained as historical evidence.
- The original 2026-12-16 authorization record and execution history remain preserved below as historical facts; they do not override the later Owner decision.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-16 | Project Control Session | Task registered Ready / Authorized; implementation not yet dispatched | Owner authorization record in WP-1/WP-2 task package |

## 11. Status log

Append-only.

- 2026-12-16: Created as **Ready / Authorized**. WP1-A scope was covered by explicit Owner authorization.
- 2026-12-17: Owner decision `IV-COG-REWRITE-002` revoked the ai-pm implementation authorization and changed Task status to **Cancelled**. Reason: IV-COG-REWRITE-001 establishes `Idevance/congition` as the independent rewrite implementation repository; ai-pm is a legacy evidence source only. PR #64 is closed without merge; branch, commits and verification history are retained. This cancellation does not discard WP1-A semantic findings as candidate design inputs.

## 12. Completion / closure

Do not mark **Completed** until every acceptance criterion is satisfied, required independent review and Owner Task acceptance are recorded. PR merge and deployment remain separate authorization gates.


## 13. Cancellation disposition

This Task is cancelled as an ai-pm implementation Task, not recorded as a successful implementation acceptance. Its code, tests, migration and ledger changes remain unmerged in PR #64 and are historical artifacts. Any reuse in `Idevance/congition` requires a new design Task, fresh infrastructure/persistence evaluation, independent review and separate Owner implementation authorization. See [IV-COG-REWRITE-002](../../governance/decisions/IV-COG-REWRITE-002-DEV-TASK-066-PR64-RECONCILIATION-2026-12-17.md).
