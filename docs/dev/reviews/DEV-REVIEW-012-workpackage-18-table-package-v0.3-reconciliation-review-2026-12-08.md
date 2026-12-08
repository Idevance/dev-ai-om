# DEV-REVIEW-012 — WorkPackage 18-Table Technical Package V0.3 Reconciliation Review

- Review date: 2026-12-08
- Review type: author-side cross-document reconciliation and consistency check
- Independence: **NOT INDEPENDENT** — performed by the package author; does not satisfy the independent PostgreSQL review gate
- Reviewed:
  - [DEV-PLAN-003 V0.3](../plans/DEV-PLAN-003-workpackage-18-table-technical-implementation-package-v0.3.md)
  - [DEV-PLAN-004 V0.4](../plans/DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.4.md)
  - [DEV-PLAN-005 V0.5](../plans/DEV-PLAN-005-workpackage-application-service-contract-v0.5.md)
  - [DEV-PLAN-006 V0.2](../plans/DEV-PLAN-006-workpackage-evidence-outcome-physical-model-v0.2.md)
  - [DEV-PLAN-003 V0.2 historical package](../plans/DEV-PLAN-003-workpackage-executable-ddl-package-v0.2.md)
- Source baseline: [Idevance/ai-pm @ 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d), rechecked as current default-branch HEAD on 2026-12-08.
- Method: static cross-document checks, inventory count, authority/status/reference review, migration-stage and write-path consistency review. No SQL execution, live DB catalog, staging rehearsal or source modification.

## 1. Conclusion

**PASS AS A RECONCILED 18-TABLE TECHNICAL PACKAGE — NOT READY FOR EXECUTABLE DDL FREEZE.**

The previous 14-table technical package is now explicitly historical. DEV-PLAN-003 V0.3 is the current 18-table technical integration package and points to DEV-PLAN-004 V0.4 as the single physical table contract. The service and semantic dependencies are aligned to Owner-approved DEV-PLAN-005 V0.5 and DEV-PLAN-006 V0.2.

This is a document consistency result only. It does not validate PostgreSQL syntax, trigger correctness, concurrency behavior, live catalog compatibility or runtime grants. The original review identified a semantic blocker: zero required WorkPackage criteria could allow a vacuous passed evaluation. The Owner resolved this in DEV-DECISION-003 §30 on 2026-12-09; the semantic question is closed, while physical trigger implementation and tests remain open.

## 2. Reconciliation checks

| Check | Result | Evidence |
|---|---|---|
| Complete inventory | **PASS** | V0.3 lists 18 tables; V0.4 contains 18 table contracts (§3.1–§3.18) |
| Four additive tables | **PASS** | Invalidation, evaluation header, criterion result and evidence mapping all present |
| Logical authority | **PASS** | DEV-PLAN-006 V0.2 and DEV-DECISION-003 §29 identify the approved 14→18 extension |
| Physical authority | **PASS WITH LIMIT** | V0.4 is the single proposed physical contract; it is not executable DDL |
| Service authority | **PASS** | V0.5 is Owner-approved under DEV-DECISION-003 §28; V0.3/V0.4 reference it |
| Evidence identity | **PASS AT DESIGN LEVEL** | Typed opaque source object/revision keys are used; no generic polymorphic FK |
| Evaluation/invalidation protocol | **PASS AT DESIGN LEVEL** | Root-first lock order, evidence UUID ordering, post-lock invalidation read and two-phase adapter flow are aligned |
| Task producer integration | **PASS AT PACKAGE LEVEL** | REST/Discovery, Planner single/batch, TaskPlan and Repository Import are covered |
| Historical package disposition | **PASS** | V0.2 is marked historical and the plan index points to V0.3 |
| Implementation boundary | **PASS** | No migration number, implementation Task, source change or DB operation authorized |
| Required-criterion cardinality | **CLOSED BY OWNER DECISION §30** | Every immutable Revision requires at least one required criterion; deferred DB enforcement and adversarial tests remain |

## 3. Remaining blockers before executable DDL freeze

### P1 — Required WorkPackage criterion cardinality — semantic decision closed; physical enforcement open

The Owner confirmed DEV-DECISION-003 §30 (2026-12-09): every immutable WorkPackage Revision must contain at least one `required = true` Outcome Criterion. Empty required sets are invalid and cannot be evaluated or pass vacuously; optional criteria remain supported.

DEV-PLAN-004 V0.4 now specifies a proposed two-layer physical contract: BEFORE triggers serialize revision/criterion writes with WorkPackage-root → exact-revision locks; a one-way `criteria_sealed_at` marker prevents post-creation criterion mutation; immutable criterion rows reject UPDATE/DELETE; deferred commit-time guards require a sealed revision with at least one required criterion; and evaluation rechecks the same invariant before writes and at commit. Git/Markdown validation remains an earlier matching gate. This resolves the design-level lock/seal protocol, but does not prove PostgreSQL syntax or behavior. PostgreSQL trigger-order and MVCC nuances are now recorded: the trusted seal function locks root→Revision before UPDATE; its BEFORE UPDATE trigger takes no locks because the target Revision row is already locked; and BEFORE lock/check functions must be VOLATILE with separate SPI commands so the post-wait seal read gets a fresh READ COMMITTED snapshot. V0.4 §6.6.G–I now contains the trigger attachment map, control-flow pseudocode, snapshot requirements and two-session test protocol. Exact runnable PL/pgSQL/DDL, actual event syntax and two-session test execution remain open. The test contract now distinguishes app-role privilege denial from a temporary non-owner INSERT-only trigger-probe role, so trigger behavior can be tested without granting production application roles direct table DML.

### P1 — Exact executable PostgreSQL definition

V0.4 defines the physical contract but does not contain a single reconciled executable DDL set. Required before freeze:
- exact CREATE/ALTER TABLE and deterministic constraint/index names;
- exact runnable PL/pgSQL trigger/function bodies and supported PostgreSQL event syntax (the V0.4 contract is not executable SQL);
- exact lock/immutability trigger implementations and privilege boundaries;
- proof that every writer uses the required transaction/lock protocol;
- successful syntax/application against the target PostgreSQL major version.

### P1 — Independent PostgreSQL review

A reviewer other than the author must inspect V0.4 and the eventual DDL candidate, focusing on composite FK tuples, deferred trigger behavior, root/evidence lock ordering, invalidation/evaluation races, receipt freshness, pointer lifecycle, and Milestone acceptance atomicity. DEV-REVIEW-011 and this review are explicitly author-side and cannot close this gate.

### P1 — Live M0 preflight

Still unavailable:
- deployed catalog, RLS, triggers, grants, ownership and runtime role names;
- applied `_sqlx_migrations` versions/checksums and schema drift;
- duplicate/orphan scans for every proposed composite key;
- table sizes, lock budget, timeout/deployment window;
- complete writer inventory including direct SQL, background and maintenance paths;
- staging migration, failure/retry and backup/restore rehearsal.

### P2 — Adapter and hash conformance

Define source-specific identity, authority, visibility, receipt age/expiry and stable reason codes for every enabled adapter. Add language-neutral canonical-hash fixtures and verify byte-identical output across Rust and any service/worker implementation.

## 4. Corrections applied during reconciliation

1. Created DEV-PLAN-003 V0.3 as the current 18-table technical integration package.
2. Recorded the Owner-confirmed §30 minimum-required-criterion rule and specified deferred database enforcement; the remaining work is physical SQL and tests.
3. Marked DEV-PLAN-003 V0.2 as historical 14-table context.
4. Removed a duplicated opening block from DEV-PLAN-004 V0.4; it now has one ordered 18-table section.
5. Updated DEV-PLAN-004 V0.4, DEV-PLAN-005 V0.5 and DEV-PLAN-006 V0.2 references to the current package/blueprint chain.
6. Updated `docs/dev/plans/README.md` to index V0.3 and describe the remaining independent/live-state gates.

## 5. Non-actions and authority

- No AI-PM source, SQL, migration, API, MCP, UI or Outbox runtime changed.
- No database connection, query, migration or data mutation was performed.
- No migration number was allocated.
- No implementation Task was created or activated.
- No PR, merge, release or deployment was performed.
- This review does not approve executable DDL or implementation.

**Disposition: PASS AS RECONCILED 18-TABLE TECHNICAL PACKAGE; REQUIRED-CRITERION SEMANTICS OWNER-CONFIRMED; PROPOSED SEAL/LOCK/DEFERRED-GUARD CONTRACT DOCUMENTED; EXECUTABLE SQL, CONCURRENCY PROOF AND INDEPENDENT REVIEW REMAIN OPEN / NOT READY FOR EXECUTABLE DDL FREEZE.**
