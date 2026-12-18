# Product PC WP-1 / WP-2 Implementation Preparation Review

- Date: 2026-12-16
- Status: **READ-ONLY DESIGN CONSISTENCY REVIEW — implementation not authorized**
- Governing repository: `Idevance/dev-ai-om`
- Reviewed design baseline: `main@04864ed557d807d78a4d1139cd2491de6dfb2789`
- Related implementation baseline: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`

## 1. Executive result

WP-1 Product PC physical design is Owner-approved as a design package. WP-2 typed resolver/read-port design is design-complete. Neither document authorizes code, API, schema, migration, tests, database operations, runtime changes, deployment or merge.

This review found three documentation consistency items and two implementation dependencies that should be carried into the implementation task breakdown. No approved domain decision is changed by this report.

## 2. Findings

### F-01 — Document table names differ between the inventory and the detailed content contract

**Severity: High — resolve before generating DDL.**

WP-1 §3.1 lists:
- `pcprod.object_document`
- `pcprod.object_document_revision`

WP-1 §15.5 instead defines:
- `pcprod.document`
- `pcprod.document_revision`

Section 15.5 further says not to add a second object/document join table unless one cognition object genuinely needs multiple independent documents; V1 defaults to one primary document revision per cognition revision. The detailed PCGIT contract in §15.7 also uses `pcprod.document` and `pcprod.document_revision`.

**Recommendation:** Treat §§15.5/15.7 as the more specific intended contract, then reconcile §3.1 and all FK/key references to the single-document-per-cognition-revision model. Do not create both table pairs. This is a design-document amendment, not permission to create tables.

### F-02 — Authorization must distinguish direct Product context from Project-context inherited PC reads

**Severity: High — preserve the Owner's access-boundary decision.**

WP-1 O-8 and §15.8 describe active human Team membership as the Product collaboration boundary. WP-2 §5.1 separately specifies that a caller who passes the existing Project visibility policy can read Product PC through a Project when that Project has an active association to the explicitly selected Product. It expressly says there is no per-Project Product PC ACL and Product Member roles are not the read ACL.

These rules can coexist only if the entry contexts are explicit:
- **Direct Product context:** apply the Product's owning-Team access policy.
- **Project context:** apply existing Project visibility, then require an active association to the explicitly selected Product; do not additionally require Product Team membership.
- **Multiple active Product associations:** require explicit Product selection; never choose the first Product, fan out or merge contexts.
- **Writes, approvals and publication:** retain Product/ProjC command-specific authorization and human-only protected gates; inherited read access is not write or approval authority.

**Recommendation:** Carry these as separate authorization paths in the WP-1/WP-2 implementation task and tests. Do not collapse them into a single generic Product ACL.

### F-03 — WP-1 §16 contains a stale next-step statement

**Severity: Medium — editorial status drift.**

WP-1 §16 says WP-2 can freeze after WP-1 Owner approval. The current WP-2 document is already marked DESIGN-COMPLETE, and the central readiness tracker records WP-1 approved and WP-2 design-complete.

**Recommendation:** Update the WP-1 next-step paragraph to point to implementation-readiness planning and the separately gated WP-1/WP-2 implementation authorization, not to a future WP-2 design freeze.

### F-04 — P1-09 design closure and runtime implementation dependency need separate status labels

**Severity: Medium — prevent false readiness claims.**

WP-1 §12 labels P1-09 CLOSED at the design-contract level. WP-1 §15.4 correctly says the existing outbox worker cannot yet safely claim/consume projectless Product events: `ClaimedOutboxEvent.project_id` is non-null and the current handler assumes a Project notification path. The section requires an optional Project ID, explicit tenant context and a Product-aware handler before Product PC events are enabled.

**Recommendation:** Keep P1-09 closed as a design decision, but track worker adaptation as a mandatory WP-1 implementation dependency. Do not report Product publication/outbox end-to-end as ready until this is implemented and tested.

### F-05 — PCGIT is a cross-system implementation dependency, not merely a database schema task

**Severity: High — include in implementation scope and acceptance evidence.**

WP-1 §15.7 establishes Git as the authoritative Product PC Markdown body store and PostgreSQL as the authority for identity, immutable revision metadata, version membership and governance. It requires a dedicated PCGIT root, serialized Git writes, operation trailers, a three-state write ledger and reconciliation after partial failure. The existing project-scoped PC PostgreSQL body store is explicitly not the target authority.

**Recommendation:** The WP-1 implementation package must include the PCGIT repository/root, write coordinator, ledger/reconciliation path and failure-injection evidence. A schema-only delivery cannot satisfy WP-1 acceptance.

## 3. Cross-document invariants to preserve

1. `pc` means Product Cognition and routes only to the Product PC typed read port / `pcprod.*`.
2. `projc` means Project Cognition and remains Project-scoped under `projc.*`.
3. Existing Project-scoped `pc.*` and `ai.cognition_item` are legacy; neither is a fallback for Product PC.
4. DomainRef remains its existing four-field wire shape; owner context and caller identity are resolver inputs.
5. Product PC publication history is proven by committed Product-version membership, never by a mutable current-revision pointer.
6. Product–Project association grants Project-context read access only when the caller independently passes Project visibility; it does not grant Product administration, write, approval or publication authority.
7. ProjC remains the sole authority for `implements`; Product PC must not duplicate that relationship.
8. AI/service identities cannot satisfy human approval/publication gates.
9. No automatic migration, promotion, merge, backfill or cutover of legacy Project-scoped PC data.

## 4. Recommended next execution sequence

This is a planning recommendation only; it does not supersede the separate implementation authorization gates recorded in the governing documents.

1. Reconcile the WP-1 document-table inventory and the WP-1 §16/P1-09 status wording.
2. Freeze explicit direct-Product versus Project-context authorization cases in the implementation acceptance matrix.
3. Prepare a WP-1 implementation task package covering relational schema, PCGIT, Product publication/version read port, audit/outbox worker adaptation, and concurrency/failure-injection evidence.
4. Implement WP-2 typed resolver only against the completed Product PC read-port contract; preserve explicit Product selection and legacy isolation.
5. Reconcile and approve the WP-3 D1–D5 physical migration decisions, then implement exact association provenance only after the WP-1/WP-2 prerequisites are present.
6. Apply the remaining WP-5 transaction corrections (RC-1/RC-3), rerun the preserved WP-6 PostgreSQL acceptance suite, then reassess WP-7 readiness.

## 5. Authorization and verification boundary

- This review is read-only and based on the central design documents and their cited pinned source baseline.
- No repository source code, API, schema, migration, tests, database, runtime, PR or deployment was changed.
- No test or database verification was performed by this review.
- WP-1 and WP-2 remain design-only until a separate explicit implementation authorization is recorded.
- WP-3 D1–D5 approval and migration implementation are not inferred from this review or from a general instruction to continue the staged plan.
- PR merge and deployment remain outside scope.

## 6. Source documents

- [WP-1 Product PC Physical Schema Design V1](../designs/PRODUCT-PC-PHYSICAL-SCHEMA-DESIGN-V1-2026-12-16.md)
- [WP-2 Product PC Typed Resolver and Read-Port Contract V1](../designs/PRODUCT-PC-TYPED-RESOLVER-AND-READ-PORT-CONTRACT-V1-2026-12-16.md)
- [WP-3 ProjC Association Provenance Physical Contract V1](../designs/PROJC-IMPLEMENTS-ASSOCIATION-PROVENANCE-PHYSICAL-CONTRACT-WP3-V1-2026-12-16.md)
- [PC / ProjC Implementation Readiness and Work Packages](../designs/PC-PROJC-IMPLEMENTS-IMPLEMENTATION-READINESS-AND-WORK-PACKAGES-V1-2026-12-16.md)
- [PC↔ProjC Physical/API Owner Decision Record](PC-PROJC-PHYSICAL-API-OWNER-DECISION-RECORD-2026-12-16.md)


## 7. Remediation follow-up (2026-12-16)

WP-1 source document was updated in commit 991451b79a05f1062810ff8e50e5c2665e436920:
- F-01: **CLOSED** — §3.1 now uses pcprod.document and pcprod.document_revision, aligned with §§15.5/15.7.
- F-03: **CLOSED** — §16 now records WP-1 design approval, WP-2 design completion and the separately gated implementation task package.
- F-04: **CLARIFIED** — P1-09 remains closed as a design ownership decision, while the Product-aware outbox worker is explicitly mandatory before Product publication events are enabled.
- F-02: **CARRIED FORWARD** — direct Product context and Project-context inherited read remain separate authorization paths and must both be implemented/tested.
- F-05: **CARRIED FORWARD AS REQUIRED IMPLEMENTATION SCOPE** — PCGIT coordinator, ledger, reconciliation and failure-injection evidence are mandatory WP-1 acceptance items.

These edits are documentation-only. They do not authorize implementation.
