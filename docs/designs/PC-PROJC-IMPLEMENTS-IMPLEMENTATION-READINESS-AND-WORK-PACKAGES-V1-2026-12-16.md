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
  - [Product PC WP-1/WP-2 Implementation Preparation Review](../governance/reviews/PRODUCT-PC-WP1-WP2-IMPLEMENTATION-PREPARATION-REVIEW-2026-12-16.md)
  - [Product PC WP-1/WP-2 Implementation Task Package](PRODUCT-PC-WP1-WP2-IMPLEMENTATION-TASK-PACKAGE-V1-2026-12-16.md)
  - [Product-scoped PC Data Model (historical draft input)](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md)
  - [Product PC Physical Schema Design V1 — WP-1](PRODUCT-PC-PHYSICAL-SCHEMA-DESIGN-V1-2026-12-16.md)
  - [Product PC Typed Resolver and Read-Port Contract V1 — WP-2](PRODUCT-PC-TYPED-RESOLVER-AND-READ-PORT-CONTRACT-V1-2026-12-16.md)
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

### Remaining design work / not implementation-authorized

1. **WP-0 OWNER-APPROVED (2026-12-16).** O-1…O-8 are accepted. The [Product PC Logical Model and DomainRef Contract V1](PRODUCT-PC-LOGICAL-MODEL-AND-DOMAINREF-CONTRACT-V1-2026-12-16.md) remains the canonical logical contract. Approval is design-only.
2. **WP-1 OWNER-APPROVED DESIGN ONLY (2026-12-16).** P1-01…P1-10 are accepted as design direction in [Product PC Physical Schema Design V1](PRODUCT-PC-PHYSICAL-SCHEMA-DESIGN-V1-2026-12-16.md). This is not implementation authorization.
3. **WP-2 DESIGN-COMPLETE — 2026-12-16 (design only).** [Product PC Typed Resolver and Read-Port Contract V1](PRODUCT-PC-TYPED-RESOLVER-AND-READ-PORT-CONTRACT-V1-2026-12-16.md) freezes typed domain dispatch, owner-context authorization, exact revision/publication policies, legacy isolation and internal resolver errors. R2-01…R2-04 and R2-06…R2-10 are closed at design-contract level. R2-05's public REST error envelope and final HTTP mappings are specified in the Owner-approved WP-4 contract. `InvalidContext` is a distinct internal outcome for an authorized Project with multiple active Product associations and no explicit Product selection; reject before target lookup, with no implicit selection/fan-out/merge. No implementation authorization.
4. **WP-3 OWNER-APPROVED DESIGN ONLY — 2026-12-16.** [ProjC implements Association Provenance Physical Contract V1](PROJC-IMPLEMENTS-ASSOCIATION-PROVENANCE-PHYSICAL-CONTRACT-WP3-V1-2026-12-16.md) freezes exact Product/link anchors, composite Tenant/Project/Product/link FKs, implements-specific CHECKs and re-link-safe uniqueness, hash binding (including exact target revision) and immutable revision protections. No DDL or implementation is authorized.
5. **WP-4 OWNER-APPROVED DESIGN ONLY (2026-12-16).** [ProjC implements REST Wire Contract V1](PROJC-IMPLEMENTS-REST-WIRE-CONTRACT-WP4-V1-2026-12-16.md) defines Project-scoped create/list/detail routes, Product selection, typed DomainRef bodies, cursor pagination, coverage fields, stable error envelope and human-only publication boundary. No API implementation is authorized.
6. **WP-5 OWNER-APPROVED DESIGN ONLY (2026-12-16).** [ProjC implements Publication / Withdrawal Transaction Contract V1](PROJC-IMPLEMENTS-PUBLICATION-WITHDRAWAL-TRANSACTION-CONTRACT-WP5-V1-2026-12-16.md) defines association-first sorted locking, ProjC lock continuation, proposal-set revalidation, endpoint checks, confirmation timestamp and race outcomes. Repository-wide lock-path inventory remains a WP-6/WP-7 prerequisite. No implementation is authorized.
7. **WP-6 OWNER-APPROVED TEST DESIGN ONLY (2026-12-16); dynamic verification EXECUTED 2026-12-16 — result FAIL (defects demonstrated).** [ProjC implements Cross-Domain Acceptance Test Design V1](PROJC-IMPLEMENTS-CROSS-DOMAIN-ACCEPTANCE-TEST-DESIGN-WP6-V1-2026-12-16.md) defines domain, authorization, provenance, hash, API, lifecycle, concurrency, coverage, audit and release-gate evidence. The Owner-authorized test-only execution against `ai-pm@f040e941` produced 7 PASS / 6 FAIL across PUB-12/13, CON-13/14/15; result record: [WP-6 Dynamic PostgreSQL Verification Result](../governance/reviews/PROJC-IMPLEMENTS-WP6-DYNAMIC-POSTGRESQL-VERIFICATION-RESULT-2026-12-16.md); preserved failing tests in [ai-pm Draft PR #62](https://github.com/Idevance/ai-pm/pull/62).
8. **WP-7 DESIGN PACKAGE APPROVED / IMPLEMENTATION READINESS BLOCKED (2026-12-16; dynamic evidence recorded):** [Independent Readiness Review](../governance/reviews/PC-PROJC-IMPLEMENTS-WP7-INDEPENDENT-READINESS-REVIEW-2026-12-16.md) records Owner acceptance of DEC-1 (`normal` only for new assertions), DEC-2 (sorted Product→Link→ProjC lock order; withdrawal Link-only), and DEC-3 (completed replay returns original receipt after later withdrawal/lifecycle change). WP-6 dynamic execution confirmed the WP-5 transaction contract is **not implemented** at `f040e941` (no Product/Link lock phases, no current-eligibility checks, `now()`-before-locks `confirmed_at`, no proposal-edit preflight). Remaining blockers: implement WP-5 and re-pass the WP-6 suite; final source-baseline reconfirmation, full mixed-transaction lock-path inventory and release gates. No readiness pass and no implementation authorization.

## 1A. Cross-review findings (2026-12-16)

The WP-1…WP-6 documents were cross-checked against one another and against the pinned AI-PM source baseline. The following clarifications are now reflected in the individual contracts:

- WP-1: removed stale §15.8 wording that incorrectly reopened P1-04; Git remains the approved Product PC Markdown authority.
- WP-2: status aligned to DESIGN-COMPLETE; R2-05's public HTTP mapping is specified in WP-4 draft, not yet Owner-approved.
- WP-4/WP-6: Project visibility denial preserves the existing `require_project_visible` behavior: `404 project_not_found`, not 403.
- WP-5/WP-6: completed same-fingerprint publication replay returns the original receipt even if its association was withdrawn after the successful publication; PUB-13 covers this.
- WP-5/WP-6: Product lifecycle eligibility is Owner-approved (DEC-1): `normal` only for a new ProjC assertion; `suspended`/`resuming`/`archived` reject. Existing historical assertions remain unchanged/readable.
- WP-5 source gaps: the pinned `projc::publish` captures `confirmed_at` before authorization and transaction locks; implementation must capture it with `clock_timestamp()` after final locks/revalidation. `projc::update_proposal_draft` currently locks proposal before replacing members; any future `implements` membership edit must preflight and acquire Product→Link before proposal lock.
- API source boundary: current `/v1/projc` routes do not expose relationship create/list/detail; WP-4 remains a new approved route contract, not an existing API implementation claim.

These are design/source-review findings only. No business code, schema, migration, tests or runtime were changed. WP-4/5/6 are Owner-approved design-only baselines; WP-7 remains blocked pending deterministic PostgreSQL evidence and implementation-readiness gates.

## 2. Approved DomainRef decision and next design step

**Canonical domain naming is now Owner-directed and supersedes the earlier option-α decision.**

- `pc` identifies Product Cognition, Product-scoped.
- `projc` identifies Project Cognition, Project-scoped.
- There are exactly two Cognition domains; PC-J is not a third family.
- DomainRef's existing four-field structure remains unchanged.
- The current physical `pc.*` implementation is project-scoped and must be treated as ProjC; Product Cognition remains a separate Product-owned model (provisionally `pcprod.*` under P-1).
- See the [PC / ProjC Domain Naming Owner Decision Record](../governance/decisions/PC-PROJC-DOMAIN-NAMING-OWNER-DECISION-RECORD-2026-12-16.md).

**For the ProjC implements workstream, WP-0/WP-1/WP-3 remain design-only and WP-2 is DESIGN-COMPLETE (2026-12-16; design only).** WP-2 R2-01…R2-04 and R2-06…R2-10 are closed at design-contract level; R2-05's public error envelope and final HTTP mapping are specified in the WP-4 draft. WP-4 and WP-5 are design drafts pending Owner review. The separate Product PC WP-1 implementation authorization is recorded in §1F and does not authorize ProjC WP-3 D1–D5 or migration.

## 3. Ordered work packages

| WP | Work package | Depends on | Deliverable / exit criteria |
|---|---|---|---|
| WP-0 | Complete detailed Product PC logical model and reconcile DomainRef/domain boundaries | Approved PC / ProjC domain naming decision; remaining Owner decisions | **OWNER-APPROVED DESIGN ONLY** — O-1…O-8 accepted 2026-12-16; no implementation authorization |
| WP-1 | Product PC physical schema design | WP-0 | **OWNER-APPROVED DESIGN ONLY (2026-12-16).** WP-1 P1-01…P1-10 design package accepted; no DDL execution or implementation authorization. |
| WP-2 | Typed Product PC resolver/read-port contract | WP-0, WP-1 | **DESIGN-COMPLETE (2026-12-16; design only).** Typed `pc`/`projc` dispatch, owner authorization, explicit revision policies, published-version proofs, legacy isolation and safe errors. R2-01…R2-04 and R2-06…R2-10 are closed at design-contract level; R2-05's public envelope and HTTP mappings are specified in the WP-4 draft, pending WP-4 Owner review. |
| WP-3 | ProjC association provenance physical contract | Approved P-3, WP-1 | **OWNER-APPROVED DESIGN ONLY (2026-12-16).** Exact Product/link anchors, composite FKs, CHECKs, re-link-safe uniqueness, exact-target hash binding and immutable revision protections; no DDL authorization. |
| WP-4 | ProjC REST wire contract | Approved P-4, WP-2, WP-3 | **OWNER-APPROVED DESIGN ONLY.** Project-scoped create/list/detail, explicit Product selection, exact revision pins, cursor pagination, coverage and stable errors. |
| WP-5 | Publication/withdrawal transaction contract | Approved P-5, WP-2, WP-3 | **OWNER-APPROVED DESIGN ONLY.** Association-first sorted locks, revalidation, timestamp point, race matrix; full lock-path audit remains open. |
| WP-6 | Cross-domain acceptance and test design | WP-2…WP-5 | **OWNER-APPROVED TEST DESIGN ONLY; DYNAMIC VERIFICATION EXECUTED 2026-12-16 — FAIL (defects demonstrated).** 7 PASS / 6 FAIL across PUB-12/13, CON-13/14/15 at `ai-pm@f040e941`; evidence: [WP-6 Verification Result](../governance/reviews/PROJC-IMPLEMENTS-WP6-DYNAMIC-POSTGRESQL-VERIFICATION-RESULT-2026-12-16.md), [ai-pm Draft PR #62](https://github.com/Idevance/ai-pm/pull/62). |
| WP-7 | Independent implementation-readiness review | WP-1…WP-6 | All blockers closed; implementation task list with explicit code/schema/test scopes; separate Owner implementation authorization. Status: **BLOCKED** — WP-5 contract implementation required to re-pass the WP-6 suite; then source-baseline reconfirmation, lock-path inventory and release gates. |
| WP-8 | Production correction (Owner dispatch 2026-12-16) | WP-6 dynamic result; WP-5 contract | **PARTIALLY EXECUTED — CRITICAL DEPENDENCY GATE TRIGGERED (2026-12-16).** PUB-12 corrected and verified (post-lock `clock_timestamp()`; Draft PR [ai-pm#63](https://github.com/Idevance/ai-pm/pull/63) head `743364d9`, not merged). The remaining five WP-6 failures (PUB-13c, CON-14a/b, CON-13d, CON-15a) require WP-3 physical artifacts absent at baseline `f040e941` — implementation stopped at the gate per dispatch; separate migration proposal produced: [WP-3 Physical Migration Proposal V1 — PROPOSED](PROJC-IMPLEMENTS-WP3-PHYSICAL-MIGRATION-PROPOSAL-V1-PROPOSED-2026-12-16.md) (Owner decisions D1–D5 pending). Lock-path inventory + two-view defect accounting: [result/WP-8](../../result/WP-8-PROJC-IMPLEMENTS-PRODUCTION-CORRECTION/README.md). WP-7 remains **BLOCKED**. |

## 4. Implementation sequencing after readiness approval

The following sequence governs the **ProjC WP-3…WP-7 workstream** only; Product PC WP-1 implementation proceeds under the separate authorization in §1F. Only after WP-7 passes and the Owner separately authorizes the ProjC implementation:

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

This section governs the **ProjC implements WP-3…WP-7 workstream**. The approvals D-1…D-5 and P-1…P-5, plus the WP-0/WP-1/WP-3 design approvals, authorize that workstream's logical and physical/API design only. They do not authorize ProjC implementation. Product PC WP-1 has a separate, bounded implementation authorization recorded in §1F. For the ProjC workstream, the following remain unauthorized:
- Rust/application/API implementation;
- SQL schema or migration changes;
- database operations or runtime mutation;
- tests/CI execution that require code changes;
- legacy inventory, migration, backfill, dual-write or cutover;
- deployment, PR merge or production operation.

A separate explicit Owner instruction is required after the implementation-ready review.

## 7. Verification boundary

This planning document is based on static review of the cited AI-PM commit and central design artifacts. It does not claim tests, runtime queries, database checks or implementation readiness.

## 1B. Owner decision update (2026-12-16)

The Owner accepted the three WP-7 recommendations without modification:

| Decision | Approved policy | Verification status (2026-12-16) |
|---|---|---|
| DEC-1 | New `implements` assertion requires Product `normal`; `suspended`, `resuming`, `archived` reject. Historical assertions remain valid historical evidence and are not auto-invalidated or auto-withdrawn. | CON-14 executed: serialization **FAIL — defect** (publication ignores Product state); historical immutability PASS. |
| DEC-2 | Sorted Product rows → sorted Link rows → Project advisory → write-operation → proposal → approval. Link withdrawal remains Link-only; proposal draft membership edit preflights Product→Link before proposal lock. | CON-01…CON-15 lock/barrier tests executed: publication has no Product/Link barrier and the draft edit has no preflight — **FAIL — defects**; unique-index behavior proven (blocks on uncommitted entries; no reverse cycle on target order); DB member anchoring PASS. |
| DEC-3 | Completed same-fingerprint replay returns original committed receipt after later Link withdrawal or Product lifecycle change; no new assertion and no current eligibility recheck. | PUB-13 executed: replay semantics **PASS**; new-operation eligibility **FAIL — defect** (no check exists). |

Decision approval is design-only. It does not authorize implementation, DDL, migrations, test additions/execution, deployment or merge. WP-7 remains blocked until the required evidence and final design consistency review are complete.


## 1C. WP-4…WP-6 design package approval (2026-12-16)

The Owner approved the complete WP-4 REST wire, WP-5 transaction/publication, and WP-6 acceptance-test design package. These documents are the canonical V1 design baselines in `dev-ai-om`.

This approval is limited to design. WP-7 remains blocked pending deterministic real-PostgreSQL concurrency evidence and final implementation-readiness gates. No Rust/API code, DDL, migrations, test code, test execution, database operation, deployment, PR creation or merge is authorized. Any change to the approved contract requires a documented amendment and Owner review.

## 1D. Product PC WP-1/WP-2 implementation preparation review (2026-12-16)

A read-only consistency review was recorded in [Product PC WP-1/WP-2 Implementation Preparation Review](../governance/reviews/PRODUCT-PC-WP1-WP2-IMPLEMENTATION-PREPARATION-REVIEW-2026-12-16.md). It identifies the WP-1 document-table naming mismatch (§3.1 versus §§15.5/15.7), requires explicit separation of direct Product-context access from Project-context inherited PC reads, and records stale WP-1 next-step wording plus the Product outbox-worker and PCGIT runtime dependencies. The review changes no approved domain decisions and authorizes no implementation. WP-1 and WP-2 remain design-only.

## 1E. WP-1/WP-2 implementation task package (2026-12-16)

The [Product PC WP-1/WP-2 Implementation Task Package](PRODUCT-PC-WP1-WP2-IMPLEMENTATION-TASK-PACKAGE-V1-2026-12-16.md) decomposes WP-1 into physical schema, PCGIT, human-governed commands, audit/outbox, and typed read-port work, then WP-2 into typed resolver and API integration. It records acceptance evidence, authorization-path tests, delivery gates and explicit non-goals. Owner authorization was subsequently recorded in the task package on 2026-12-16 for Product PC WP1-A through WP1-E only. WP-2 and WP-3 D1–D5/migration remain separately gated.


## 1F. Product PC WP-1 implementation authorization (2026-12-16)

The Owner issued "go" twice after the WP-1/WP-2 implementation task package was presented. This is recorded as explicit authorization for **Product PC WP1-A through WP1-E only**, on the pinned AI-PM baseline `f040e94126f29132b48e8d1fde293a328c12ec42`. The authorized delivery sequence is staged implementation on the existing `feat/product-pc-wp1a-schema` branch, Draft PR review, and no merge. WP1-A is first; WP1-B and WP1-C are coordinated; WP1-D is mandatory before Product publication events are enabled; WP1-E must complete before WP-2 resolver integration.

This authorization does **not** include WP2-A/B, WP-3 D1–D5 or its migration, production data operations, deployment, or PR merge. The authorization record and detailed scope are in the [Product PC WP-1/WP-2 Implementation Task Package](PRODUCT-PC-WP1-WP2-IMPLEMENTATION-TASK-PACKAGE-V1-2026-12-16.md). This does not change the separate ProjC WP-3…WP-7 readiness status or authorize the five WP-3-gated ProjC corrections.
