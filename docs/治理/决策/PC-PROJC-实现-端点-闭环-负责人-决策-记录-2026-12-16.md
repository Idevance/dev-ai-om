# PC↔ProjC `implements` Endpoint Closure — Owner Decision Record

- Date: 2026-12-16
- Status: **OWNER-APPROVED — all five design decisions approved on 2026-12-16**
- Scope: design decisions only
- Parent proposal: [PC↔ProjC implements Endpoint Closure Contract V1 — Proposal](../../designs/PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-CONTRACT-V1-PROPOSAL.md)
- Triggering review: [PC-PROD-13 implements cross-domain closure review](../reviews/PC-PROD-13-IMPLEMENTS-CROSS-DOMAIN-CLOSURE-REVIEW-2026-12-16.md)

> Owner approval was explicitly received on 2026-12-16 for all five recommendations in this record. D-1 through D-5 are adopted as design decisions. This approval does not authorize implementation, API changes, schema changes, migrations, historical data migration, backfill, cutover or deployment.

## Decision summary

| ID | Question | Recommended disposition | Current decision status |
|---|---|---|---|
| D-1 | May a relationship pin an exact historical Product PC revision? | **Yes**, if and only if that exact revision was formally published. Draft/unpublished revisions remain ineligible. | APPROVED |
| D-2 | What is the formal assertion time? | Successful ProjC relationship publication/confirmation transaction time. Revalidate the association at that point. | APPROVED |
| D-3 | How is association withdrawal serialized against relationship publication? | Both operations lock the same active Product–Project association row and follow one documented global lock order; exact SQL and isolation details remain implementation design. | APPROVED |
| D-4 | How is current implementation coverage represented? | Derive coverage from immutable assertion history and current endpoint/association facts; do not rewrite published relationship history. | APPROVED |
| D-5 | When does a target become superseded for current coverage? | Mark the pinned target `target_superseded` when a newer Product PC revision becomes the current published revision for that same target object. Preserve the exact historical target; do not retarget the assertion. | APPROVED |

## Rationale and boundaries

### D-1 — Exact historical published revision

Recommended: **Yes**. A formal implementation assertion may intentionally describe the capability revision against which the Project implemented. The target must be an exact revision belonging to the exact Product PC feature module and Product, and must have been formally published. Draft, proposal-only, rejected, withdrawn-before-publication and otherwise unpublished candidates are not eligible. Later revisions never silently rewrite the pinned reference.

### D-2 — Assertion time

Recommended: use the successful ProjC relationship publication/confirmation transaction time. Draft creation is not a formal implementation claim. The Product–Project association and both endpoint eligibility conditions must be revalidated at publication.

### D-3 — Association concurrency barrier

Recommended: serialize publication and link withdrawal on the same association lifecycle row, with association-first global lock ordering. The final implementation must prove that actual constraints, indexes and transaction isolation support the intended outcome. This is a logical design recommendation, not approval of a particular SQL statement or physical schema.

### D-4 — Derived coverage projection

Recommended: keep immutable relationship assertion history separate from current coverage. Coverage is a read-model projection that can report association inactivity, target supersession, target unavailability and unresolved legacy references without rewriting historical assertions.

### D-5 — Supersession semantics

Recommended: when a newer revision becomes the current published revision of the same Product PC object, the old pinned target is immediately classified as `target_superseded` for current-coverage purposes. The old assertion remains historically valid and remains pinned to its original revision. Supersession does not imply withdrawal, invalidity of historical evidence, or automatic migration to the newer revision. If Product lifecycle semantics distinguish “new current revision” from formal deprecation, the read model may expose both facts, but must not hide that the assertion is no longer against the current revision.

## Non-decisions / preserved constraints

- Product PC remains Product-owned; ProjC remains Project-owned.
- `implements` relationship authority remains ProjC; target object and revision authority remains Product PC.
- **Subsequent Owner clarification (2026-12-16; supersedes the preceding access-boundary sentence only):** every Project with an active Product–Project association inherits read access to that Product's Product PC read surface for callers who independently pass the existing Project visibility policy. No separate Product Team membership is required for this read. The association alone does not authorize a caller who cannot access the Project, and it does not grant Product administration, approval or publication authority. Human-only approval/publication gates remain unchanged.
- Endpoint authorization remains independent on both sides.
- AI/service principals cannot cross a protected formal human approval gate.
- No Project-ID to Product-ID substitution; no fan-out across linked Products.
- PC-01A §6.7 historical migration prohibition remains effective absent a separate explicit Owner approval.
- No code, API, database schema, migration, test or deployment work is authorized by this record.

## Approval

**Approval recorded (2026-12-16):** The Owner explicitly approved all five recommendations (D-1, D-2, D-3, D-4 and D-5) in the project conversation. No exceptions or modifications were specified. All five decisions are therefore **APPROVED** and adopted for the logical design contract. This is design approval only; implementation and physical/API/schema/migration work require separate authorization.

## Verification boundary

This record is a documentation artifact derived from the central proposal and PC-PROD-13 static review. No tests, runtime checks or database operations were performed for this record.
