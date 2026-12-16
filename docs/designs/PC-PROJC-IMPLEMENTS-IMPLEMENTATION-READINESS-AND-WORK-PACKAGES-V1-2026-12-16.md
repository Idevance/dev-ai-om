# PC↔ProjC `implements` — Implementation Readiness and Work Packages V1

- Date: 2026-12-16
- Status: **PLANNING BASELINE — P-1 through P-5 approved; implementation NOT authorized**
- Governing repository: `Idevance/dev-ai-om`
- Source baseline reviewed: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`
- Logical decisions: D-1 through D-5 approved
- Physical/API direction: P-1 through P-5 approved
- Related records:
  - [Endpoint Closure Contract](PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-CONTRACT-V1-PROPOSAL.md)
  - [Logical Owner Decision Record](../governance/decisions/PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-OWNER-DECISION-RECORD-2026-12-16.md)
  - [Physical/API Owner Decision Record](../governance/decisions/PC-PROJC-PHYSICAL-API-OWNER-DECISION-RECORD-2026-12-16.md)
  - [Physical/API Readiness Review](PC-PROJC-IMPLEMENTS-PHYSICAL-API-CONTRACT-DESIGN-REVIEW-V1-2026-12-16.md)
  - [Product-scoped PC Data Model](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md)
  - AI-PM P4-03 V1.1 DomainRef three-layer mapping, §2.4

> This document orders the remaining design and implementation work. It is not an implementation specification and does not authorize Rust code, DDL, migrations, tests, data migration, backfill, cutover, deployment or PR merge.

## 1. Current decision state

### Approved

- Logical endpoint closure D-1…D-5.
- Physical/API direction P-1…P-5:
  - Product PC uses a separate physical namespace (provisionally `pcprod.*`); existing `pc.*` remains Project-scoped PC-J/legacy.
  - Published-version membership proves exact historical publication; latest published Product version determines current head.
  - `target_product_id` and `product_project_link_id` are server-derived, persisted provenance anchors.
  - Project-scoped relationship list/create/detail routes are added without bypassing ProjC human approval/publication.
  - Association rows are locked first in sorted UUID order; then the existing ProjC lock sequence; assertion time is captured after locks and revalidation inside the transaction.

### Not decided / not complete

1. **P4-03 DR-02 DomainRef protocol identifier (α vs β).** P-1 selects physical separation, but does not choose the L2 protocol representation. P4-03 §2.4 keeps this as a separate decision:
   - α (document's preferred proposal): add a distinct protocol value such as `pc_product`; existing `pc` resolves to PC-J.
   - β: retain one `pc` protocol value and add an explicit scope discriminator to the reference/registry resolution contract.
   - Required acceptance: global identity uniqueness, unambiguous resolver routing, authorization scope recoverability, registry registration, and pinned-reference non-confusion.
2. **Product PC detailed logical model is not Owner-approved.** The central Product-scoped PC model still marks its detailed model as proposed. Exact aggregates, publication membership, lifecycle, authorization, indexes and physical keys must be completed and approved before executable resolver SQL or DDL.
3. **Published Product version semantics need a precise query contract:** total ordering, publication state, archived-version participation, missing object membership, and duplicate membership constraints.
4. **Association DDL details remain to be specified:** candidate key, composite FKs, nullable/type CHECK, partial uniqueness, hash canonicalization and immutable revision trigger behavior.
5. **REST wire schemas remain to be frozen:** request/response envelopes, pagination, filters, conflict categories and non-disclosure behavior.
6. **Transaction protocol needs complete deadlock review:** every transaction path touching both association rows and ProjC aggregates must follow the global lock order.

## 2. Recommended next Owner decision

**Recommendation: choose P4-03 DR-02 option α** — introduce a distinct Product PC protocol identifier (for example `pc_product`) while retaining `pc` for PC-J.

Reasoning:
- P-1 has approved separate Product and Project physical namespaces.
- P4-03 already describes α as its preferred proposal.
- A distinct protocol identifier makes target scope explicit in persisted references and registry routing, avoiding a hidden scope discriminator and reducing ambiguity in resolver and authorization code.
- It satisfies the L1/L2/L3 separation: PC-P and PC-J remain one business domain, have distinct protocol identifiers, and use separate physical storage.
- The identifier spelling and registry compatibility policy must still be frozen in the DR-02 decision; `pc_product` is illustrative, not yet approved.

No assumption is made that P-1 automatically approves α.

## 3. Ordered work packages

| WP | Work package | Depends on | Deliverable / exit criteria |
|---|---|---|---|
| WP-0 | Close P4-03 DR-02 and detailed Product PC logical model | Owner decision | Approved L1/L2/L3 mapping; complete PC-P logical model; PC-J compatibility boundary |
| WP-1 | Product PC physical schema design | WP-0 | Exact tables, owner FKs, candidate keys, indexes, publication/version membership, lifecycle and immutability contract; no DDL execution |
| WP-2 | Typed Product PC resolver/read-port contract | WP-0, WP-1 | Resolve exact object + exact revision + Product owner; historical-published eligibility; latest-published head; non-disclosure and error mapping |
| WP-3 | ProjC association provenance physical contract | Approved P-3, WP-1 | Exact columns, composite candidate key/FKs, CHECKs, implements uniqueness, hash fields and immutable revision protections |
| WP-4 | ProjC REST wire contract | Approved P-4, WP-2, WP-3 | Exact create/list/detail schemas, pagination, errors, authorization and lifecycle integration |
| WP-5 | Publication/withdrawal transaction contract | Approved P-5, WP-2, WP-3 | SQL lock sequence, sorted multi-link locking, proposal-set revalidation, timestamp point, deadlock matrix |
| WP-6 | Cross-domain acceptance and test design | WP-2…WP-5 | Executable test specification covering the acceptance matrix, negative authorization, race ordering, re-link and historical coverage |
| WP-7 | Independent implementation-readiness review | WP-1…WP-6 | All blockers closed; implementation task list with explicit code/schema/test scopes; separate Owner implementation authorization |

## 4. Implementation sequencing after readiness approval

Only after WP-7 passes and the Owner separately authorizes implementation:

1. Product PC schema and migration foundation.
2. Product PC publication/version read port and registry routing.
3. ProjC relationship provenance columns, constraints and immutability.
4. Typed endpoint resolver and draft-time validation.
5. Publication-time association lock and endpoint revalidation.
6. REST list/create/detail surface.
7. Derived coverage read model and audit/outbox integration.
8. Migration-free compatibility verification against existing PC-J and ProjC paths.
9. Full concurrency, authorization, rollback, idempotency and regression tests.

The exact order may be adjusted only after the detailed PC-P physical design exposes its migration dependencies.

## 5. Principal risks and mandatory controls

| Risk | Control / required evidence |
|---|---|
| Legacy `pc.*` accidentally treated as Product authority | Typed PC-P resolver must route only to Product namespace; negative test for Project-scoped PC target |
| PC-P/PC-J reference collision | DR-02 decision and registry uniqueness proof |
| Product owner data leakage | Independent Product visibility check; indistinguishable inaccessible/not-found response |
| Caller forges Product or association ID | Derive both server-side from resolved target and exact active link |
| Link withdrawn between draft and publication | Revalidate under association row lock at publication |
| Deadlock from lock inversion | Global association-first order; review every mixed transaction path; race tests both orders |
| Historical assertions rewritten or revived | Immutable revision anchors; old association ID remains; re-link requires a new assertion |
| Published head inferred from mutable draft pointer | Query only published Product version membership |
| AI/service crosses human gate | Preserve existing ProjC human/A3 approval chain; negative tests |
| Legacy data silently promoted | No migration/backfill/auto-promotion under current approvals |

## 6. Explicit authorization boundary

The approvals D-1…D-5 and P-1…P-5 authorize logical and physical/API **design direction only**. They do not authorize:
- Rust/application/API implementation;
- SQL schema or migration changes;
- database operations or runtime mutation;
- tests/CI execution that require code changes;
- legacy inventory, migration, backfill, dual-write or cutover;
- deployment, PR merge or production operation.

A separate explicit Owner instruction is required after the implementation-ready review.

## 7. Verification boundary

This planning document is based on static review of the cited AI-PM commit and central design artifacts. It does not claim tests, runtime queries, database checks or implementation readiness.