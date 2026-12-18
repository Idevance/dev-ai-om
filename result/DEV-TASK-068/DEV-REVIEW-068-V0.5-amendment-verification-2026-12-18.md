# DEV-REVIEW-068-V0.5 — Candidate Amendment Verification (Conditions C1–C7, C8)

- Date: 2026-12-18
- Parent: DEV-TASK-068; related result: [DEV-REVIEW-068-V0.5-IND](DEV-REVIEW-068-V0.5-independent-review-result-2026-12-18.md)
- Authorization: Owner instruction "授权修复问题" (2026-12-18)
- Amended target: `docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md`
- Blob before: `02c2e0b1aa3477edc25506b851b0a841dbaca43e` (reviewed target)
- Blob after: `0a93f3803bec864a609d535bc8a840ae593cd6af` (+32/−9 lines; full re-read performed)
- Baseline note target: `docs/cognition/KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md` §16 (one clearly-labeled note inserted before §16.1)
- Source baseline unchanged: `Idevance/congition@ade66d5584856921bcddedcc451f46615bea211a`; no congition change.

## Condition checklist

| Condition | Finding | Applied at | Verification |
|---|---|---|---|
| C1 single-Writer ownership token + restart termination gate + stale-process rejection | V5-01 (P1) | §2.1 (two new bullets), §6 ¶1 | ✅ Resource-held token acquired before journal/Workspace use, released only by process death; second process refuses fail-closed; token acquisition doubles as termination proof; stale identity rejected at all four side-effect boundaries |
| C2 one write-capable Workspace per canonical directory per process | V5-02 (P2) | §4 new paragraph | ✅ Exact rule reinstated from V0.4 §6.4; service-owned rationale stated; §12(20) test added |
| C3 per-kind idempotency predicates + per-kind staged verification | V5-03 (P2) | §6 predicate table; §7 step 4 | ✅ Create/replace-edit/delete/move predicates identical to V0.4 §5.2 wording; staged checks per kind (delete absence, move source-absence + destination digest) |
| C4 commit identity binding | V5-04 (P2) | §7 step 6 | ✅ Commit metadata binds service request ID + CUT ID + manifest digest; syntax stays open under §11.7; parent verification tied to base |
| C5 recorded synchronization base + pre-CUT clean-state check | V5-05 (P2) | §7 new paragraph + step 2 | ✅ Base recorded in durable envelope/manifest before first mutation; dirty/untracked/unpushed commits block; all step-2/parent comparisons use the recorded base |
| C6 recovery allowlist + digest-verified pre-image | V5-06 (P2) | §6 new paragraph; §8 | ✅ Four-item allowlist, no unjournaled mutation; compensation pre-image = synchronization-base blob after digest equality with journaled precondition; no checkout/reset |
| C7 duplicate operation integrity rule (folded into C3 table placement) | V5-07 (P3) | §6 after write-ahead sequence | ✅ Duplicate seq/ID = integrity error stopping the Writer |
| Conformance additions | — | §12(19)–(22) | ✅ Duplicate launch refused; second open rejected; allowlist/digest-verified pre-image; identity-bound commit recovery |
| C8 architecture-baseline V1 note | V5-08 (P3) | baseline §16 note | ✅ Single-Product/Single-Directory/Single-Writer named as the V1 operating model; per-Project concurrency marked deferred; link to Owner amendment |

## Independence caveat

This check was performed by the same agent that applied the Owner-authorized amendment (fixer-side verification of mechanical reinstatements whose exact wording was fixed by the independent review report). The review report §12 allows "this reviewer or an equivalent independent check"; per governance, the amendment and this verification remain **candidate results awaiting Owner acceptance** — this record does not itself accept the candidate, authorize implementation, or close DEV-TASK-068.

## Post-amendment status

- No distributed requirement was reintroduced (verified: §2.2 exclusions and §11 open-decision closing paragraph unchanged in substance).
- CUT Protocol V1 remains Proposed; no wire semantics touched.
- V0.5 remains **DRAFT / pending Owner acceptance**.
