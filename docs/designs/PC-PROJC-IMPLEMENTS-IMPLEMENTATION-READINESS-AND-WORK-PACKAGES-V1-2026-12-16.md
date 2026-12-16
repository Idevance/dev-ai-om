# PC↔ProjC `implements` — Implementation Readiness and Work Packages V1

- Date: 2026-12-16
- Status: **PLANNING BASELINE — P-1 through P-5 approved; implementation NOT authorized**
- Governing repository: `Idevance/dev-ai-om`
- Source baseline reviewed: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`
- Logical decisions: D-1 through D-5 approved
- Physical/API direction: P-1 through P-5 approved
- Canonical Cognition domains: `pc` = Product Cognition and `projc` = Project Cognition; the former option-α mapping is superseded
- Related records:
  - [Endpoint Closure Contract](PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-CONTRACT-V1-PROPOSAL.md)
  - [Logical Owner Decision Record](../governance/decisions/PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-OWNER-DECISION-RECORD-2026-12-16.md)
  - [Physical/API Owner Decision Record](../governance/decisions/PC-PROJC-PHYSICAL-API-OWNER-DECISION-RECORD-2026-12-16.md)
  - [P4-03 DomainRef Protocol Identifier Owner Decision Record](../governance/decisions/PC-PROJC-P4-03-DOMAINREF-PROTOCOL-IDENTIFIER-OWNER-DECISION-RECORD-2026-12-16.md)
  - [Physical/API Readiness Review](PC-PROJC-IMPLEMENTS-PHYSICAL-API-CONTRACT-DESIGN-REVIEW-V1-2026-12-16.md)
  - [Product-scoped PC Data Model (historical draft input)](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md)
  - [Product PC Physical Schema Design V1 — WP-1](PRODUCT-PC-PHYSICAL-SCHEMA-DESIGN-V1-2026-12-16.md)
  - [Product PC Logical Model and DomainRef Contract V1 — WP-0 design package](PRODUCT-PC-LOGICAL-MODEL-AND-DOMAINREF-CONTRACT-V1-2026-12-16.md)
  - AI-PM P4-03 V1.1 DomainRef three-layer mapping, §2.4

> This document orders the remaining design and implementation work. It is not an implementation specification and does not authorize Rust code, DDL, migrations, tests, data migration, backfill, cutover, deployment or PR merge.

## 1. Current decision state

### Approved

- Logical endpoint closure D-1…D-5.
- Physical/API direction P-1…P-5:
  - Product PC uses a separate physical namespace (provisionally `pcprod.*`); existing `pc.*` is currently Project-scoped implementation and therefore belongs to ProjC; it must not be reinterpreted as Product Cognition.
  - Published-version membership proves exact historical publication; latest published Product version determines current head.
  - `target_product_id` and `product_project_link_id` are server-derived, persisted provenance anchors.
  - Project-scoped relationship list/create/detail routes are added without bypassing ProjC human approval/publication.
  - Association rows are locked first in sorted UUID order; then the existing ProjC lock sequence; assertion time is captured after locks and revalidation inside the transaction.

### Not decided / not complete

1. **WP-0 OWNER-APPROVED (2026-12-16).** Owner accepted O-1…O-8 recommendation directions. The [Product PC Logical Model and DomainRef Contract V1](PRODUCT-PC-LOGICAL-MODEL-AND-DOMAINREF-CONTRACT-V1-2026-12-16.md) is the canonical logical contract. Approval is design-only.
2. **Published Product version semantics need a precise query contract:** total ordering, publication state, archived-version participation, missing object membership, and duplicate membership constraints.
3. **Association DDL details remain to be specified:** candidate key, composite FKs, nullable/type CHECK, partial uniqueness, hash canonicalization and immutable revision trigger behavior.
4. **REST wire schemas remain to be frozen:** request/response envelopes, pagination, filters, conflict categories and non-disclosure behavior.
5. **Transaction protocol needs complete deadlock review:** every transaction path touching both association rows and ProjC aggregates must follow the global lock order.
6. **P4-03 DR-02 implementation mapping remains open.** The canonical two-domain identity and four-field DomainRef proposal is consolidated in WP-0. Exact registry `allowed_scopes` / `default_scope`, identity-creation routing, service ownership and code-level mapping still require WP-2/API design and implementation review.

## 2. Approved DomainRef decision and next design step

**Canonical domain naming is now Owner-directed and supersedes the earlier option-α decision.**

- `pc` identifies Product Cognition, Product-scoped.
- `projc` identifies Project Cognition, Project-scoped.
- There are exactly two Cognition domains; PC-J is not a third family.
- DomainRef's existing four-field structure remains unchanged.
- The current physical `pc.*` implementation is project-scoped and must be treated as ProjC; Product Cognition remains a separate Product-owned model (provisionally `pcprod.*` under P-1).
- See the [PC / ProjC Domain Naming Owner Decision Record](../governance/decisions/PC-PROJC-DOMAIN-NAMING-OWNER-DECISION-RECORD-2026-12-16.md).

**WP-0 is Owner-approved design-only.** WP-1 physical schema design has now been drafted in [Product PC Physical Schema Design V1](PRODUCT-PC-PHYSICAL-SCHEMA-DESIGN-V1-2026-12-16.md). P1-01…P1-10 remain open; do not start DDL or implementation.

## 3. Ordered work packages

| WP | Work package | Depends on | Deliverable / exit criteria |
|---|---|---|---|
| WP-0 | Complete detailed Product PC logical model and reconcile DomainRef/domain boundaries | Approved PC / ProjC domain naming decision; remaining Owner decisions | **OWNER-APPROVED DESIGN ONLY** — O-1…O-8 accepted 2026-12-16; no implementation authorization |
| WP-1 | Product PC physical schema design | WP-0 | **WP-1 PHYSICAL DESIGN PACKAGE COMPLETE; 10/10 decisions closed at design level; Owner review pending.** P1-01…P1-10 are specified. V1 has archive-only Product lifecycle and no physical Product/PC-history purge path; any future legal purge requires a separate Owner-approved policy. PCGIT Git authority and reconciliation follow existing PC-D-02. Product outbox worker/handler adaptation is specified but remains an implementation dependency. No DDL execution or implementation authorization. |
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
8. Pre-release naming/registry consistency verification across Product Cognition and ProjC paths.
9. Full concurrency, authorization, rollback, idempotency and regression tests.

The exact order may be adjusted only after the detailed PC-P physical design exposes its migration dependencies.

## 5. Principal risks and mandatory controls

| Risk | Control / required evidence |
|---|---|
| Legacy `pc.*` accidentally treated as Product authority | Typed `pc` resolver must route only to Product PC namespace; negative test for project-scoped legacy `pc.*` target |
| PC / ProjC reference identity collision | DR-02 decision and registry uniqueness proof |
| Product owner data leakage | Independent Product visibility check; indistinguishable inaccessible/not-found response |
| Caller forges Product or association ID | Derive both server-side from resolved target and exact active link |
| Link withdrawn between draft and publication | Revalidate under association row lock at publication |
| Deadlock from lock inversion | Global association-first order; review every mixed transaction path; race tests both orders |
| Historical assertions rewritten or revived | Immutable revision anchors; old association ID remains; re-link requires a new assertion |
| Published head inferred from mutable draft pointer | Query only published Product version membership |
| AI/service crosses human gate | Preserve ProjC human-only Team-wide confirmation/publication gate; AI/service negative tests |
| Legacy data silently promoted | No migration/backfill/auto-promotion under current approvals |

## 6. Explicit authorization boundary

The approvals D-1…D-5 and P-1…P-5, plus WP-0 Owner approval, authorize logical and physical/API **design only**. WP-1 is a draft proposal and does not freeze the physical contract. They do not authorize:
- Rust/application/API implementation;
- SQL schema or migration changes;
- database operations or runtime mutation;
- tests/CI execution that require code changes;
- legacy inventory, migration, backfill, dual-write or cutover;
- deployment, PR merge or production operation.

A separate explicit Owner instruction is required after the implementation-ready review.

## 7. Verification boundary

This planning document is based on static review of the cited AI-PM commit and central design artifacts. It does not claim tests, runtime queries, database checks or implementation readiness.