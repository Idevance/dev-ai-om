# ProjC `implements` Cross-Domain Acceptance Test Design V1 (WP-6)

- Date: 2026-12-16
- Status: **OWNER-APPROVED TEST DESIGN ONLY — 2026-12-16; no tests implemented or executed**
- Governing repository: `Idevance/dev-ai-om`
- Source baseline: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`
- Depends on: WP-0…WP-3 design contracts; WP-4 and WP-5 current drafts.

> This is a test specification only. No tests were run or added. No code, DDL, migration, database, deployment or PR changes are authorized.

## 1. Purpose and test philosophy

WP-6 defines evidence required before WP-7 can declare implementation readiness for the Product PC ↔ ProjC `implements` path.

The system must prove:
- typed domain separation (`pc` Product Cognition vs `projc` Project Cognition);
- Project-context authorization and exact active Product–Project association selection;
- exact published Product PC target revision eligibility;
- server-derived association provenance and immutable relationship history;
- human-only ProjC approval/publication;
- stable REST errors and non-disclosure;
- Product→Link→Project publication serialization, Link-only withdrawal serialization;
- re-link, supersession and historical coverage behavior.

A mock-only suite is insufficient. Database constraints, foreign keys, partial unique indexes, immutability triggers and row-lock behavior require integration tests against the actual PostgreSQL major version and extension set used by the project. Unit tests remain useful for pure resolver/serializer logic.

## 2. Evidence levels and environments

| Level | Environment | What it can prove |
|---|---|---|
| L0 static contract | Source/docs/schema review | Contract alignment, route inventory, lock-order inventory, no stale aliases |
| L1 unit | Rust unit tests | Domain dispatch, input validation, UUID normalization, canonical hash vectors, cursor parsing, coverage precedence |
| L2 database integration | Real PostgreSQL, project migrations applied | Composite FK/CHECK/index behavior, immutability guards, exact row locks, transaction rollback |
| L3 API integration | Real API + PostgreSQL + authenticated principals | HTTP routes, authorization order, stable error envelope, caller identity, pagination and lifecycle gates |
| L4 deterministic concurrency | Multiple DB connections with explicit barriers | Both lock-winner outcomes, sorted multi-link lock order, deadlock prevention and retry behavior |
| L5 regression/system | Full relevant project test suite | Existing ProjC workflows, non-`implements` relationships, Product lifecycle and outbox/audit regression |

Record for every result: repository commit SHA, migration head, PostgreSQL version, extension inventory, test command, environment identifier, result, and artifact/log reference. Never report a test as PASS without retained evidence.

## 3. Test fixture model

Use isolated test tenants and principals with stable semantic fixtures:

- Tenant A and Tenant B.
- Project A1 and A2 in Tenant A; Project B1 in Tenant B.
- Product A and Product B in Tenant A; Product C in Tenant B.
- Active link A1↔Product A; optional active link A1↔Product B; withdrawn historical link A1↔Product A-old-link; active link A2↔Product A; cross-tenant Product C↔Project B1.
- Human Project-authorized principal; AI/service Project-authorized principal; principal with no Project visibility; Product Team member without Project visibility; human approver authorized for ProjC publication; unauthorized human and service principal.
- ProjC `repository_module` source object with revision(s).
- Product PC `feature_module` target with: published revision R1, newer published revision R2, draft-only revision R3, and an object/revision belonging to Product B.
- ProjC `implements` draft, submitted proposal, approved proposal and published ProjC version fixtures as needed.

Fixture setup must use the actual approved owner/lifecycle APIs where feasible. Direct SQL fixture insertion is acceptable only for isolated test setup and must not bypass the behavior under test.

## 4. Domain and endpoint resolution matrix

| ID | Scenario | Expected |
|---|---|---|
| DOM-01 | DomainRef `pc` resolves Product PC target | Typed Product PC port only |
| DOM-02 | DomainRef `projc` resolves Project Cognition source | Typed ProjC port only |
| DOM-03 | Legacy project-scoped `pc.*` row is presented as Product PC target | Not found / typed mismatch; no fallback |
| DOM-04 | `ai.cognition_item` legacy object is presented as ProjC target | Rejected unless explicit legacy contract permits; never generic fallback |
| DOM-05 | Wrong DomainRef wire value such as `project_cognition` is supplied | Stable invalid-domain error; no alias fallback |
| DOM-06 | Source type is not `projc.repository_module` | Validation failure |
| DOM-07 | Target type is not `pc.feature_module` | Validation failure |
| DOM-08 | Target object belongs to another Product | Non-disclosing target not found |
| DOM-09 | Source object belongs to another Project | Non-disclosing source not found |
| DOM-10 | Target exact revision belongs to another object | Not found / revision mismatch |
| DOM-11 | Target exact revision is draft-only | `revision_not_published`; no assertion created |
| DOM-12 | Target exact revision is in an older committed published Product version | Eligible as exact historical pin |
| DOM-13 | Target revision R1 is historical and R2 is latest published | R1 remains pinned; coverage `target_superseded`; no auto-retarget |
| DOM-14 | Product current mutable draft pointer references R3 | R3 is not treated as published head |

## 5. Authorization and context matrix

| ID | Scenario | Expected |
|---|---|---|
| AUTH-01 | Authenticated human has Project visibility and one active Product link | Product PC read and `implements` draft resolution allowed |
| AUTH-02 | Authenticated AI/service principal has Project visibility and one active Product link | Product PC read and draft creation allowed under its own identity |
| AUTH-03 | Caller lacks Project visibility but is Product Team member | Project-scoped route returns 404 `project_not_found`; no Product PC access through this Project |
| AUTH-04 | Caller has Project visibility and active Product link but no Product Team membership | Product PC read and draft resolution allowed |
| AUTH-05 | Caller has Project visibility but association is withdrawn | Product target read for this Project context denied where active association required |
| AUTH-06 | Project has two active Product associations and no `product_id` selector | `400 invalid_context`, before target lookup |
| AUTH-07 | Project has two active Product associations and explicit Product A selector | Only Product A association considered |
| AUTH-08 | Explicit Product selector names Product outside the Project/Tenant | Same non-disclosing 404 as inaccessible/nonexistent target |
| AUTH-09 | Product selector supplied for non-`implements` relationship | `400 invalid_request` |
| AUTH-10 | Service principal attempts approval/publication | Denied by existing human-only gate |
| AUTH-11 | AI/service caller supplies a human actor identity | Rejected; audit actor remains authenticated caller |
| AUTH-12 | Cross-tenant Project/Product/link tuple | Denied without revealing foreign resource existence |

Negative authorization tests AUTH-03, AUTH-05, AUTH-08, AUTH-10, AUTH-11 and AUTH-12 must all be retained as explicit regression tests.

## 6. Provenance and database integrity matrix

| ID | Scenario | Expected |
|---|---|---|
| DB-01 | Insert `implements` identity without `target_product_id` | CHECK rejects |
| DB-02 | Insert `implements` identity without `product_project_link_id` | CHECK rejects |
| DB-03 | Populate only one provenance anchor | CHECK rejects |
| DB-04 | Insert non-`implements` relationship with either anchor | CHECK rejects |
| DB-05 | Link tuple references wrong Tenant | Composite FK rejects |
| DB-06 | Link tuple references wrong Project | Composite FK rejects |
| DB-07 | Link tuple references wrong Product | Composite FK rejects |
| DB-08 | Revision provenance differs from relationship identity | Composite FK rejects |
| DB-09 | Delete referenced link/Product/Project | RESTRICT/NO ACTION prevents destructive history loss |
| DB-10 | Duplicate active `implements` endpoints on same association ID | Partial unique index rejects |
| DB-11 | Same endpoints on newly re-created association ID | New identity can be created |
| DB-12 | Non-`implements` duplicate behavior | Existing uniqueness semantics preserved |
| DB-13 | UPDATE any column of relationship_revision | Database guard rejects |
| DB-14 | DELETE relationship_revision | Database guard rejects |
| DB-15 | Change relationship identity Product/link anchors | Database guard rejects |
| DB-16 | Change `implements` external target identity/revision after insert | Database guard rejects |
| DB-17 | Normal lifecycle/current-revision pointer update | Allowed only through existing approved service path |

These cases must run against PostgreSQL with migrations applied; mocks cannot prove DB enforcement.

## 7. Canonical hash test vectors

The canonical relationship revision serializer must have golden vectors covering:

1. Non-`implements` relationship with all three new hash inputs absent.
2. `implements` with target revision R1, Product A, association ID L1.
3. Same endpoints and Product but association ID L2 (re-link) → different hash.
4. Same Product/link and target object but target revision R2 → different hash.
5. UUID uppercase input normalized to canonical lowercase hyphenated representation before hashing.
6. Missing any required `implements` hash input → validation failure, no hash emitted.
7. Properties key ordering normalized according to the canonical serializer; semantic object equality yields deterministic hash.
8. Any mutation of a hashed field yields a different hash.

Expected digest strings must be generated and independently verified during implementation; this design intentionally does not invent them.

## 8. REST contract matrix

| ID | Scenario | Expected |
|---|---|---|
| API-01 | Missing `project_id` | 400 `bad_request` |
| API-02 | Malformed `project_id` | 400 `bad_request` |
| API-03 | Project visibility denied | 404 `project_not_found`, matching `require_project_visible`; no target query |
| API-04 | Create valid `implements` draft | 201; lifecycle remains `draft` |
| API-05 | Body includes `target_product_id` | 400 `invalid_request` |
| API-06 | Body includes `product_project_link_id` | 400 `invalid_request` |
| API-07 | Missing source/target revision pin | 400 `invalid_request` |
| API-08 | Target revision draft-only | 409 `revision_not_published` |
| API-09 | Duplicate active identity | 409 `relationship_conflict` |
| API-10 | Multiple Product context without selector | 400 `invalid_context` |
| API-11 | List returns stable cursor page | Correct `items`, limit and next cursor |
| API-12 | Cursor tampered or reused with different filters | 400 `invalid_cursor` |
| API-13 | Next page repeats Project authorization | Authorization rechecked on every request |
| API-14 | Detail belongs to another Project | 404 `relationship_not_found` |
| API-15 | All error responses | Stable `{error:{code,message,request_id}}` envelope |
| API-16 | No direct publish/approve route added | Formalization remains existing proposal/human approval/version chain |
| API-17 | Response exposes internal association ID | Must not occur in ordinary V1 response |
| API-18 | Historical target R1 has newer R2 | Detail returns pinned R1; derived coverage reports superseded |

API tests must verify both status and stable machine code; matching only status is insufficient.

## 9. Publication lifecycle matrix

| ID | Scenario | Expected |
|---|---|---|
| PUB-01 | AI/service creates draft | Draft allowed; no approval/publication |
| PUB-02 | Human submits proposal with exact relationship revision pin | Proposal member snapshot preserves exact pin |
| PUB-03 | Human approver approves proposal | Existing approval lifecycle; no Product target rewrite |
| PUB-04 | Authorized human publishes approved ProjC version | Version membership pins exact relationship revision |
| PUB-05 | Service principal tries to approve | Denied |
| PUB-06 | Service principal tries to publish | Denied |
| PUB-07 | Exact target revision is not a member of any committed published Product PC version at publication | Publication rejected; a newer published revision does not invalidate an older published member |
| PUB-08 | Exact historical target revision remains a published version member | Publication allowed even if newer head exists |
| PUB-09 | Target Product version membership proof belongs to another Product | Publication rejected |
| PUB-10 | Proposal member hash changes after approval | Publication rejected |
| PUB-11 | Failed/rolled-back publication | No version member, no outbox event, no formal assertion timestamp |
| PUB-12 | Successful publication | `confirmed_at` captured after all locks and final endpoint validation using PostgreSQL `clock_timestamp()`; verify it is not transaction-start `now()` after a forced lock wait |
| PUB-13 | Same-fingerprint replay after a successful publication whose association was later withdrawn | Original committed publication receipt is returned; no new assertion is created and current association activity is not re-required for completed replay |
| PUB-14 | Product is `suspended`, `resuming` or `archived` while a new ProjC `implements` assertion is being published | Owner-approved DEC-1: require Product `normal` for new assertion publication; `suspended`, `resuming` and `archived` reject. Historical assertions remain readable/unchanged after later lifecycle transitions. Product row lock serializes eligibility with lifecycle updates. |

## 10. Concurrency and rollback matrix

Use at least two independent database connections and explicit synchronization barriers. Do not rely on sleeps or probabilistic stress alone.

| ID | Race | Required deterministic assertion |
|---|---|---|
| CON-01 | Publication obtains Product row then Link row locks first | Publication commits; Link withdrawal waits then commits; coverage becomes `association_inactive` |
| CON-02 | Withdrawal obtains Link row lock first | Withdrawal commits; publication waits then fails `association_changed` after acquiring Product row and then Link row |
| CON-03 | Withdrawal transaction rolls back while publication waits on Link | Publication proceeds after Link lock release and successful revalidation |
| CON-04 | Two publications lock Product A+B and Links L1+L2 in reverse member order | Both acquire sorted Product UUID order then sorted Link UUID order; no deadlock |
| CON-05 | Publication Product/Link sets overlap A+B/L1+L2 and B+C/L2+L3 | Shared Product/Link rows serialize; no cyclic lock order |
| CON-06 | Proposal membership changes after preflight | Transaction aborts and restarts from preflight; no late unsorted association lock |
| CON-07 | Link withdrawn then re-created | Old proposal remains tied to old ID and fails; new assertion requires new draft |
| CON-08 | Product PC publishes newer revision during ProjC publication | Exact historical target remains eligible; coverage can become superseded |
| CON-09 | Transaction fails after some association locks | Full rollback releases all locks; no partial writes |
| CON-10 | Forced reverse-order Product/Link or Link/Product/Project lock path | Test/source guard detects violation; implementation readiness blocked |
| CON-13 | Duplicate Product–Project link creation races ProjC publication | Verify actual PostgreSQL blocking behavior at the partial-unique active-link index; Product→Link candidate order must not introduce a reverse wait cycle |
| CON-14 | Product lifecycle transition races ProjC publication | Product row lock serializes the final Product-state eligibility check; no stale-state publication |
| CON-15 | Draft proposal member set is edited to add/remove `implements` while publication preflights | Draft edit preflights Product/Link IDs and acquires Product→Link before proposal row lock; publication detects changed set and retries without late locks |
| CON-11 | Deadlock/serialization error | Whole transaction rolls back; bounded retry follows idempotency rules |
| CON-12 | Concurrent non-`implements` publication | Existing behavior preserved; no unnecessary association locks |

For CON-01/02, test both lock winners as separate deterministic scenarios and retain connection-level timing/lock evidence.

## 11. Derived coverage matrix

| ID | Current facts | Expected coverage | Historical assertion |
|---|---|---|---|
| COV-01 | Active association; target is latest published revision | `covered` | Preserved |
| COV-02 | Association withdrawn | `association_inactive` | Preserved |
| COV-03 | Newer published target revision exists | `target_superseded` | Preserved, no retarget |
| COV-04 | Target cannot currently be resolved in owning Product scope | `target_unavailable` | Preserved |
| COV-05 | Association inactive and target superseded | Primary status follows documented precedence; all reasons returned | Preserved |
| COV-06 | Product link re-created with new ID | Old assertion remains inactive on old link; no auto-migration | Preserved |
| COV-07 | New assertion created on new link | New assertion can be covered independently | Old assertion unchanged |

Coverage status must never be written back into immutable relationship revision fields.

## 12. Audit, outbox and observability

- Successful draft creation records the authenticated caller and exact relationship/revision IDs.
- Successful publication emits the existing ProjC publication event atomically with version membership and audit.
- Failed publication/withdrawal attempts must not emit a successful publication event.
- Link withdrawal audit records the exact association row ID and actor.
- Logs may include internal IDs for operators but must not expose them in public error responses.
- Metrics should distinguish authorization denial, invalid context, target not found, unpublished revision, association changed, proposal changed, lock timeout/deadlock and successful publication.
- Do not log raw request bodies containing sensitive project content.

## 13. Release gates

WP-7 must not declare implementation ready until:
1. all L0 contract checks pass;
2. all L1 unit/golden hash tests pass;
3. all L2 database integrity tests pass on real PostgreSQL;
4. all L3 API/authorization/error-envelope tests pass;
5. both deterministic lock-winner scenarios and multi-link ordering tests pass;
6. the full repository-wide lock-path inventory finds no reverse-order mixed transaction path;
7. relevant existing ProjC, Product, API, audit and outbox regression suites pass;
8. every test result is tied to exact source commit and migration head;
9. no test has been described as passing without evidence.

No numeric performance thresholds are invented here. Latency/throughput SLOs must come from an explicit product/runtime requirement before they become release gates.

## 14. Open dependencies

- WP-4 REST wire contract is Owner-approved design-only.
- WP-5 transaction contract is Owner-approved design-only; its dynamic PostgreSQL evidence gates remain open.
- WP-3 physical design is Owner-approved design-only; its exact-target revision hash extension requires golden-vector validation.
- Product lifecycle eligibility is Owner-approved (DEC-1): `normal` only for new assertions; historical assertions remain readable and unchanged after later suspension/archive.
- Source review found that `create_product_link`, Product lifecycle changes and Product membership changes lock Product first; WP-5 therefore proposes Product→Link→Project advisory→write-operation→proposal→approval, while withdrawal remains Link-only. A deadlock at the partial-unique index is not established by static review; CON-13 must prove or rule it out with PostgreSQL barriers.
- `update_proposal_draft` currently locks proposal before replacing members. Once `implements` members carry Product/Link anchors, this path must preflight and lock Product→Link before locking proposal; CON-15 covers the required ordering.
- WP-7 must inspect every transaction path touching `core.product_project_link`, Product lifecycle rows and ProjC aggregate locks; the focused WP-5 inventory is not exhaustive.
- Test fixture creation and test execution require separate implementation authorization.

## 15. Work boundary

WP-6 is an Owner-approved acceptance/test design artifact only. It contains no executable test implementation and does not assert any runtime behavior has passed. No tests were executed or added.


## 16. Owner decision alignment (2026-12-16)

WP-6 adopts the Owner-approved WP-7 dispositions:

- **DEC-1 / PUB-14:** Product must be `normal` for a new formal assertion; `suspended`, `resuming` and `archived` reject. Historical assertions are not invalidated by later lifecycle transitions.
- **DEC-2 / CON-01…CON-15:** mixed transactions use sorted Product rows → sorted Link rows → Project advisory → write-operation → proposal → approval. Withdrawal remains Link-only. `update_proposal_draft` preflights and locks Product→Link before proposal lock. CON-13 must verify actual PostgreSQL partial-unique-index blocking behavior; static review does not prove a deadlock.
- **DEC-3 / PUB-13:** completed same-fingerprint replay returns the original receipt after later Link withdrawal or Product lifecycle change, without creating a new assertion or rechecking current eligibility.

These are approved policy/design inputs, not evidence that the concurrency contract has passed. All deterministic PostgreSQL barriers and release gates in this document remain mandatory; no test has been run or added by this decision.


## 17. Owner approval (2026-12-16)

The Owner approves WP-6 as the V1 acceptance-test design baseline. Its domain, authorization, provenance, hash, REST, publication, concurrency, coverage, audit/observability and release-gate matrices are the required verification plan for this feature.

Approval authorizes this test specification as the design baseline only. It does not authorize writing or modifying test code, creating fixtures, running tests, accessing or changing a database, applying migrations, changing application code, deploying or merging. Those activities require a separate explicit implementation/test authorization. No test result is implied by this approval.
