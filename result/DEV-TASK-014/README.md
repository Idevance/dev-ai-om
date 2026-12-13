# DEV-TASK-014 Result Archive

- Date: 2026-12-12
- Task status: In Review
- Authorization: design/documentation only
- Inputs: DEV-TASK-012 discovery; DEV-TASK-013 lifecycle proposal
- Original design: [V1](../../docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.md)
- Revised design: [V1.1](../../docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.1.md)
- Independent review: [DEV-REVIEW-017](../../docs/dev/reviews/DEV-REVIEW-017-dev-task-014-cleanup-authorization-design-review.md)
- V1.1 design commit: `3d5f08e277f063678284538e1182edabaa47c539`
- DEV-REVIEW-017 commit: `16beda181c19a5798e12f0fc062f444724abc808`
- V1.1 Task update commit: `a1be8ed34c7745212c2da6fc407c5aa0729f566f`
- Status Board V1.1 update commit: `7bf838c552c2437542d8f12595dfdef184c38c66`
- Task Register V1.1 update commit: `9b39e6f105595f35e28774b185be371a0fddd8e3`

## Delivered

V1.1 materially responds to DEV-REVIEW-017 findings F-1 through F-6, but the second-pass review DEV-REVIEW-018 returned CHANGES_REQUIRED. It remains a proposal, not a frozen protocol or approved implementation contract.

## Remediation summary

1. **F-1 — Atomic consume/revoke ordering:** AI-PM's authorization authority is the single linearization point. Runner persists a generation-bound Prepared journal before online atomic consume. A successful consume yields a bounded exact-resource permit; later holds do not retroactively revoke it. Crash recovery is bound to the same Runner/Computer, authorization and Prepared digest. Uncertain state fails closed.
2. **F-2 — Content preservation:** both Worktree and execution directory require complete descendant inventories with explicit content disposition. Unknown, inaccessible, unclassified or changing content blocks whole-resource deletion. Link/mount/hard-link boundaries cannot be traversed.
3. **F-3 — Already absent:** success requires a durable CleaningIntent/tombstone for the same authorization and resource generation. Unexpected absence is a reconciliation/refusal outcome.
4. **F-4 — Quarantine:** logical non-reusable/non-cleanable state only. Physical isolation is a separate authorized operation.
5. **F-5 — Human decision boundary:** business holds and preservation decisions can be resolved only through audited owner processes and fresh eligibility evaluation. Process, fencing, identity, filesystem and inventory unknowns remain non-overridable.
6. **F-6 — Concurrency/state:** one live cleanup claim/consumed authorization per resource generation; explicit Prepared/Consumed/Cleaning states and refusal/recovery transitions.
7. Added acceptance scenarios 21–32 for consume/revoke races, duplicate claimants, crash windows, unknown descendants, quarantine and non-overridable safety checks.

## Owner decisions retained

Transport topology, token representation, general human-approval boundary, Git preservation capability levels, emergency admission throttling, additional resource classes and DEV-TASK-013 lifecycle decisions remain open. The V1.1 proposal requires online issuer-authoritative atomic consume regardless of token representation. No unresolved Owner choice is treated as approved.

## Validation and limitations

This is a documentation/design revision only. No target repository code, API, database, wire protocol, tests, host operations or physical cleanup were changed/performed. No protocol freeze, merge, release or deployment occurred. The design is not a security certification. DEV-TASK-013 remains separately In Review; its lifecycle proposals are not ratified runtime contracts.

## Next gate

Second independent review of V1.1 against DEV-REVIEW-017 F-1…F-6. Only after review and Owner disposition of cross-cutting decisions may a separate implementation Task be proposed. Implementation remains unauthorized.


## Second-pass review — DEV-REVIEW-018

- Review report: [DEV-REVIEW-018](../../docs/dev/reviews/DEV-REVIEW-018-dev-task-014-cleanup-authorization-design-v1-1-second-pass-review.md)
- Reviewed V1.1 blob: `603866e8486b5463762c51a106b77b28fda967bc`
- Review commit: `abcd06cde631fc6b691d908dbcc52a59c9375742`
- Verdict: **CHANGES_REQUIRED**
- Independence qualification: same coordinating assistant adversarial second-pass review; not an external/separately staffed independent review.
- Findings: F-7 P1 — descendant tree can mutate after final inventory validation and during deletion; F-8 P1 — hard-link aliases outside the resource boundary lack a verifiable detection/refusal contract; F-9 P2 — one-live-authorization/claim invariant lacks precise issuance reservation and claim lifecycle.
- Prior findings: F-1, F-3, F-4 and F-5 are addressed in the design; F-2 and F-6 are only partially closed due to F-7/F-8 and F-9.
- Next gate: remediate F-7…F-9, add Windows/Linux race and alias fault-injection scenarios, then obtain a genuinely separate independent review.
- No implementation, tests, host operations, protocol freeze, physical cleanup, merge, release or deployment occurred.


## V1.2 remediation delivery — DEV-REVIEW-018

- Design: [Runner Cleanup Authorization and Protocol Design V1.2](https://github.com/Idevance/dev-ai-om/blob/main/docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.2.md)
- Design commit: `3b3ec9d152d53307a80ef225116ab2d50d0a3a71`
- Design blob: `f8c3774ddc33dc2c367e7101404edbd96d34c439`
- Input review: [DEV-REVIEW-018](../../docs/dev/reviews/DEV-REVIEW-018-dev-task-014-cleanup-authorization-design-v1-1-second-pass-review.md), verdict CHANGES_REQUIRED.
- F-7 remediation: require a dedicated per-resource access boundary, close write admission, prove all writers are within the contained execution, revoke execution write capability, freeze and revalidate the full tree; unsupported boundaries refuse.
- F-8 remediation: group entries by stable file identity, compare platform link counts with complete in-resource name counts, and refuse unknown/out-of-boundary aliases or unsupported filesystems.
- F-9 remediation: atomic issuer-side reservation per resource generation, one designated fenced claimant, explicit claim/reservation states and evidence-based release; timeout alone never frees a reservation.
- Added acceptance/fault-injection scenarios 33–46.
- Status: **In Review**; genuinely separate independent review pending. V1.2 is not approved/frozen and does not authorize implementation or physical cleanup.

- V1.2 follow-up hardening commit: `0c77640745d101f7944fb5db61c621cdc207dc1c` (blob `e325052d829ddee58c9e483ccdc9e3cb7d0eaa43`): added explicit prevention/attribution of writable handle or descriptor escape beyond execution containment, plus acceptance scenario 47. This is a design requirement, not evidence of current platform implementation.


## Independent review handoff — DEV-REVIEW-019

- Request/checklist: [DEV-REVIEW-019 — V1.2 Independent Review Request](../../docs/dev/reviews/DEV-REVIEW-019-dev-task-014-v1-2-independent-review-request.md)
- Exact target: V1.2 blob `e325052d829ddee58c9e483ccdc9e3cb7d0eaa43`.
- Review status: **Not pursued per Owner direction**; closed as a separate-review handoff, not completed as independent sign-off. Direct-access coordinating reviews DEV-REVIEW-020/021 were used instead; they are not independent reviews.
- Scope: closure of F-1…F-9, full authorization-to-cleanup lifecycle, Windows/Linux enforcement feasibility, filesystem/link/handle boundaries, crash recovery, and scenarios 1–47.
- This handoff is read-only review preparation. No implementation, tests, host operations, protocol freeze, physical cleanup, merge, release or deployment occurred or is authorized.


## Direct-access review — DEV-REVIEW-020

- Review report: [DEV-REVIEW-020](../../docs/dev/reviews/DEV-REVIEW-020-dev-task-014-v1-2-direct-access-review.md)
- Exact reviewed V1.2 blob: `e325052d829ddee58c9e483ccdc9e3cb7d0eaa43`.
- Verdict: **CHANGES_REQUIRED** — F-10 P2 (post-consume refusal/partial-deletion reconciliation, reservation terminalization and resource-generation transition); F-11 P2 (hard-link link-count evolution and crash-safe per-object unlink accounting).
- Qualification: performed by the coordinating assistant through direct GitHub access at Owner direction; **not an independent review**. No separate reviewer identity was requested or supplied.
- F-1…F-9 closure matrix and Windows/Linux capability assessment are recorded in DEV-REVIEW-020. Platform feasibility remains unproven until implementation-specific capability evidence and exact-head tests exist.
- Next bounded step: remediate F-10/F-11 in a new design revision and add acceptance scenarios 48–51. Protocol freeze, implementation, tests, host operations, physical cleanup, merge, release and deployment remain unauthorized.


## V1.3 remediation — DEV-REVIEW-020 F-10/F-11

- Design: [Runner Cleanup Authorization and Protocol Design V1.3](https://github.com/Idevance/dev-ai-om/blob/main/docs/designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md)
- Commit: `9c8373b64d389e1db5d7d4db5087d7a3620e28c0`
- Exact blob: `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`
- F-10 remediation: distinguish consumed/no-mutation abort from partial destructive mutation; terminalize old reservations; allow same-generation replacement only with durable no-mutation proof, restored boundary, unchanged manifest and fresh eligibility; require a strictly newer resource generation and lineage after partial mutation.
- F-11 remediation: deterministic hard-link unlink order, expected remaining-name/link-count ledger, durable per-entry UnlinkIntent/UnlinkCompleted, and exact crash-recovery rules.
- Added acceptance scenarios 48–55.
- Readback verification: exact blob and sections O/P plus scenario 55 confirmed through GitHub.
- Status: V1.3 is a design proposal awaiting direct-access coordinating review of the updated exact blob. This is not independent sign-off. No implementation, protocol freeze, tests, host operations, physical cleanup, merge, release or deployment occurred or is authorized.


## V1.3 direct-access design verification — DEV-REVIEW-021

- Review report: [DEV-REVIEW-021](../../docs/dev/reviews/DEV-REVIEW-021-dev-task-014-v1-3-direct-access-design-verification.md)
- Exact reviewed blob: `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`.
- Verdict: **PASS — bounded design-text remediation only**. F-10 post-consume abort/partial-mutation generation lifecycle and F-11 hard-link per-unlink count/crash accounting are closed at design-text level; no new P1/P2 finding in scope.
- Qualification: direct-access coordinating review, not independent sign-off.
- Remaining gates: seven Owner decisions; DEV-TASK-013 lifecycle/identity decisions; concrete Windows/Linux capability evidence, platform-specific security review and exact-head fault-injection tests. No protocol freeze, implementation, tests, host operations, physical cleanup, merge, release or deployment occurred or is authorized.


## Consolidated Owner decision package

- [DEV-DECISION-PACKAGE-006 — Workspace Lifecycle and Cleanup Protocol Decisions](../../docs/dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md)
- Consolidates all seven DEV-TASK-014 decisions with six upstream DEV-TASK-013 lifecycle decisions and specifies cross-task consistency rules.
- Status: **Owner Approved 2026-12-12**. All 13 decisions and cross-task consistency rules are accepted as the design baseline. V1.3 records the accepted cleanup baseline; exact-blob consistency review remains in progress. No protocol freeze or implementation is authorized.


## Owner approval record — 2026-12-12

Disposition: **APPROVED**. Scope: D14-1…D14-7, D13-1…D13-6 as upstream dependencies, and all cross-task consistency rules. The normal relay is SEM; AI-PM remains sole business authorization issuer; Runner remains local enforcement; opaque handle + online atomic consume is the V1 default; technical unknowns remain fail-closed; disk pressure never authorizes deletion; cache/mirror pruning remains excluded. DEV-TASK-014 remains In Review pending exact-blob consistency review and platform-specific security/capability gates. No protocol freeze, implementation, tests, host operation, physical cleanup, merge, release or deployment authority is added.


## Owner-approved V1.3 decision alignment — 2026-12-12

- Owner approved all 13 decisions in DEV-DECISION-PACKAGE-006.
- V1.3 decision-alignment commit: `3b50ea968ce241a18e58869d83e320ad85c01c59`; intermediate blob: `9665282cb0d20d16bf1162b7f3ab2c29ea8d7b66`. Decision-resolution commit: `1a234e739f64daae3f68d088e007be73fd4f0562`; current V1.3 blob: `80fdbed52bb9b731f1eb1f079ccf36d9cc4fc9e3`.
- The alignment records SEM as the normal relay; opaque handle with online issuer lookup/atomic consume as the V1 default; AI-PM issuer-side transaction as the global consume point plus Runner durable journal; human approval for business exceptions/protected-work disposition only; conservative Git preservation capability levels; non-destructive disk admission throttling only; and Run Worktrees/Runner execution directories as the V1 resource scope (caches/mirrors excluded).
- DEV-REVIEW-021 reviewed the preceding V1.3 blob `65f27cbb1ac47cf0a1546b60d83f8b22b01fe1e5`, not this post-approval wording-alignment blob. Exact-blob consistency review is therefore still required; DEV-REVIEW-021 remains a bounded design review of the prior blob and is not independent sign-off.
- Task remains In Review. No protocol freeze, code/API/DB change, tests, host operations, physical cleanup, merge, release or deployment is authorized.


## Cross-task consistency review — 2026-12-12

[DEV-REVIEW-022](../../docs/dev/reviews/DEV-REVIEW-022-dev-task-013-014-owner-decision-consistency-review.md) returned **PASS** for exact DEV-TASK-014 V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc`, DEV-TASK-013 design blob `c47dc2b370b54a7f7c8c7ea708217b0a507aed5e`, and decision package blob `438c6f0a5753054a3fe97d01255a298225003c4b`. The review identified and corrected three stale historical-wording inconsistencies before the PASS. Review type: coordinating documentation consistency review, not independent security review, security certification or Windows/Linux capability validation. No protocol freeze or implementation authority is added.


## Windows/Linux capability gap assessment — 2026-12-12

[DEV-TASK-014 Platform Capability Gap Assessment](../../docs/dev/reports/DEV-TASK-014-platform-capability-gap-assessment-2026-12-12.md) records a read-only audit of current Windows Runner main, Windows Runner PR #12, Linux Runner main and AI-PM reclamation source. Neither platform demonstrates the full V1.3 cleanup contract. PR #12 is OPEN/unmerged and partial; Linux cgroup cleanup is process containment only; AI-PM reclamation remains metadata-only with legacy candidate-staging gaps. No source changes, tests or host operations were performed. This assessment does not authorize implementation or protocol freeze.


## Implementation decomposition plan — 2026-12-12

- Plan: [DEV-PLAN-007 — Runner Cleanup Implementation Decomposition](../../docs/dev/plans/DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Commit: `0f6fd3c56b3d6614bcc7ecd93f6ded056de0b1f3`
- Scope: AI-PM issuer/reservation, SEM relay/release evidence, Windows Runner, Linux Runner, content/Git preservation, cross-platform conformance/fault injection and independent security review.
- Disposition: proposed planning artifact only. No implementation Task IDs were allocated or activated; no code, tests, host operations or physical cleanup occurred. Protocol freeze, merge, release and deployment remain unauthorized.


## WS-0 cross-repository contract baseline — 2026-12-12

- Artifact: [WS-0 Cross-Repository Cleanup Contract and Evidence Baseline](../../docs/dev/plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md)
- Commit: `d90e304e1596237c9962f34f72398d3476ddb5d0`
- Disposition: **Mapping complete / ratification blocked**.
- Main finding: AI-PM `sem_released_at` currently records Platform confirmation of a release request to SEM (set after SEM port Ok or NotFound). It is not proof of SEM execution release completion and is not Runner process-empty or filesystem-cleanup evidence. The SEM draft defines separate release-status and unbound-release-applied events.
- Additional unresolved contract items: resource ID/generation issuer; owner-generation/fencing semantics; cleanup claim/attempt identifiers; cleanup message/event transport; exact process-empty evidence; legacy mirror-ledger disposition.
- Scope: read-only cross-repository source/document review. No code, migrations, tests, host operations, filesystem mutation, physical cleanup or protocol freeze.


## WS-0 Owner Resolution Package — 2026-12-12

- Artifact: [WS-0 Owner Resolution Package](../../docs/dev/plans/DEV-PLAN-007-WS0-owner-resolution-package.md)
- Commit: `2f4227a616a75bb78a60a7905d249dcf21a0fa75`
- Contains OR-01..OR-09 proposed resolutions with recommended disposition, authority boundary and acceptance evidence.
- OR-08 reaffirms existing Owner-approved D14-7 scope; it is not a new decision request.
- Status: **Proposed / Not approved**. WS-0 remains ratification blocked. No implementation authorization is implied.
