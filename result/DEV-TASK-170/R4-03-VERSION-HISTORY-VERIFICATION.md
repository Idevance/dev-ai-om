# DEV-TASK-170 — R4-03 Version-History and Evidence-Ordering Verification Report (V3)

**Scope:** cross-document review of the DEV-TASK-170 version history — Design revision lineage, review/remediation round lineage, the explicit distinction between the historical V0.5 candidate `387637bd7a3523fc6aabfd1d707fa16d53efc559` and the later historical index/status commit `45f0ff509c692da945561233a5968e575fc99393`, and the **verification-time semantics of every Issue #60 handoff claim** — across Design, Review Brief, Mapping, Register, Implementation Plan, remediation reports, README files, candidate manifest and handoff instructions.
**Method:** every lineage claim in the candidate documents was checked against the actual Git object database (`git rev-list`, `git rev-parse`, `git log`, blob identity comparisons); every handoff-related statement was classified as (a) candidate-time verifiable, (b) forward-looking identification of a post-freeze/post-handoff step, or (c) a completed-verification claim. All hashes below were read directly from Git objects of the respective commits.
**Candidate-time status of the Issue #60 handoff:** `POST_FREEZE_HANDOFF_VERIFICATION_PENDING` — the Issue #60 handoff comment for this V3 candidate does not exist at candidate-freeze time; its publication, retrieval and verification are post-freeze steps recorded in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md` (a separate post-handoff commit).
**Date:** 2026-12-27

## 1. Verified commit lineage (Git-object facts)

| # | Item | Commit / blob evidence |
|---|---|---|
| 1 | Original design | V0.1 committed at `8ef4fd71e690bb6157f9d3315bb9d76a6260f7b6` on `docs/dev-task-170-auth-session-design`; blob `2e7896e5dc20ce1053581b0ba9db610117ec155b` |
| 2a | First consolidated candidate (V0.2) | `9da30898ec9946d84fc336c4f40c6615e099edaf`; blob `cbaa543ac945a73d967c970d13c53c10eeee2842`; rejected by first independent targeted review — verdict `REJECTED — REWORK AND RESUBMIT` (recorded in Issue #60 comment of 2026-12-27 and Mapping §header) |
| 2b | Remediation candidates superseded in later rounds | V0.3 `90c4fec96478fa9bb07cfe1118ad8889ff54379c` (blob `426ce62f5fea2c05844a5f9aa5d9eff53155becf`); V0.4 `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808` (blob `9289e48b4676354f77c3692e14205b5f46e39631`) — both historical |
| 3 | V0.4 remediation (Round 2 candidate) | `aaf7a5f8…` remediated R2-01 logout semantics, R2-02 B-03 consistency, R2-03 refresh error contract; Design V0.4 file last revised pre-freeze by `04d3baac` ("Correct V0.4 refresh error and state wording") |
| 4 | V0.5 candidate (historical) | `387637bd7a3523fc6aabfd1d707fa16d53efc559` (parent `cee951fa8213244363419a1f066ec782565e9135`), remediating R3-01…04; handoff/index child `99086fede7eb60c95936ef097754864d9cfd683f` (exactly 1 commit after; `git rev-list 387637bd..99086fed --count` = 1) pins metadata only |
| 5 | Round 3 independent review and rejection | The independent review of the Round 3 candidate `387637bd…` rejected it (provenance mislabeling of `45f0ff…` inside the Round 3 handoff child; B-03 single-tab Pilot terminology; incomplete version-history description). The verdict was delivered through the task dispatch channel (Issue #60 orchestration); no standalone review-report commit exists in this repository. Observable repository evidence: the Round 4 remediation commit series begins immediately after `99086fed` (34 commits in `99086fed..a6f63c56`) and addresses exactly those defect classes |
| 6 | Round 4 remediation attempts (V1) | Round 4 V1 candidate `a6f63c56648c867dfab0094a0d792157c32f6d9f`, parent `d18d7f916359153f7a5481c3771ea9573d6e9f0a` (verified: `git rev-parse a6f63c56^`), followed by 9 handoff commits to branch tip `f45545c573748e7c58336330254d4ff92c7e40d8` (`git rev-list a6f63c56..f45545c5 --count` = 9). **Withdrawn** by the 2026-12-27 remediation dispatch: frozen snapshot contained placeholder snapshot values and its "final" validation existed only in later handoff-child commits |
| 7 | Round 4 V2 candidate (superseded) | `d8014644c44c4cf2cb947378c5bf987941a426dc` on branch `docs/dev-task-170-auth-session-r4-recandidate`, parent `f45545c5…`, attested by child commit `c447f770f609461b497523755a4de3dae13eca5c` (manifest 23/23 hash match; V2 handoff comment `8109122546` published 2026-12-27). **Superseded** by the V3 re-candidate after the evidence-ordering defect recorded in §2.1 below; all V2 commits preserved unchanged |
| 8 | The newly frozen Round 4 V3 candidate | V3 candidate frozen on branch `docs/dev-task-170-auth-session-r4-v3`, parent `c447f770f609461b497523755a4de3dae13eca5c` (tip of the preserved V2 evidence chain), using the corrected evidence-ordering procedure: candidate freeze → snapshot verification → Issue #60 handoff publication → handoff retrieval/verification → post-handoff attestation. The exact V3 candidate commit SHA is recorded post-freeze (candidate snapshot verification results and the post-handoff attestation + Issue #60 handoff), never inside the frozen snapshot |

### 387637bd… vs 45f0ff50… distinction (primary R4-03 requirement)

- `45f0ff509c692da945561233a5968e575fc99393` is an **ancestor of `387637bd7a3523fc6aabfd1d707fa16d53efc559` by exactly two commits** (`git rev-list 45f0ff50..387637bd --count` = 2; intermediate commit `cee951fa` is the direct parent of `387637bd`).
- `45f0ff…` is therefore NOT the V0.5 candidate. The Round 3 report's "Candidate integrity and Git validation" section (line 41 of the preserved historical report) says "Candidate commit: `45f0ff…`" — this historical misstatement is **corrected, not rewritten**, by [REMEDIATION-REPORT-ROUND-3-CORRECTION.md](REMEDIATION-REPORT-ROUND-3-CORRECTION.md), which labels `45f0ff…` as the two-commit predecessor and `99086…` as the one-commit handoff child. The historical report and both historical commits remain untouched.
- `99086fede7eb60c95936ef097754864d9cfd683f` is the one-commit handoff/index child after `387637bd…` and is not the V0.5 content candidate either.

## 2. Cross-document consistency of the lineage description (V3 candidate content)

| Document | Lineage claim location | Claim checked | Result |
|---|---|---|---|
| Design V0.5 §0 revision table | §0 | V0.1 original / V0.2 first consolidated + rejected / V0.3 first remediation successor / V0.4 Round 2 remediation, historical / V0.5 current successor | PASS |
| Design V0.5 §0 review/remediation round history | §0 | All seven dispatch-required items plus the V3 item distinguished (original design; previously rejected candidates; V0.4 remediation; V0.5 candidate; Round 3 independent review and rejection; Round 4 V1 attempts with withdrawal; V2 candidate superseded with ordering defect; newly frozen V3 candidate) — with full SHAs | PASS |
| Design V0.5 §0 | V2/V3 items | `387637bd…` identified as historical V0.5 candidate; `45f0ff50…` explicitly labeled "ancestor by two commits and NOT the V0.5 candidate" | PASS |
| Review Brief V3.2 §11 | §11 | Withdrawn V1 and superseded V2 named with their defects; sole target = Round 4 V3 model; do-not-review list covers `387637bd…`, `45f0ff50…`, `99086fed…`, `90c4fec9…`, `aaf7a5f8…`, `a6f63c56…`, `d8014644…` | PASS |
| Review Brief V3.2 header + §12 | header, §12 | Target identification via branch/parent/manifest + post-handoff attestation; final READY declaration only in the post-handoff attestation after handoff verification | PASS |
| Mapping V0.7 header + §§13–14 | header, §14 | Review outcomes list covers all rejections/withdrawals incl. the V2 supersession; §14 records the ordering defect and the corrected procedure | PASS |
| Security Register §6 | §6 | Status anchor: frozen V3 candidate; `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`; final declaration only in post-handoff attestation + handoff; no candidate-SHA claim | PASS |
| Implementation Plan §7 | §7 | Same status model | PASS |
| Task README "Review target pin" | §Review target pin | Parent commit, branch, V3 model, withdrawn V1 + superseded V2 named with defects, historical `387637bd…` / `45f0ff…` / `99086…` correctly labeled, none as review target | PASS |
| Root README DEV-TASK-170 section | DEV-TASK-170 | V3 model with parent SHA; withdrawn V1 + superseded V2 named; historical V0.5 candidate + predecessor labeling matches | PASS |
| Issue #60 handoff for this V3 candidate | Issue #60 | **Does not exist at candidate-freeze time.** No candidate document claims it has been published or verified; every reference is forward-looking identification of the post-freeze/post-handoff step recorded in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md` | PASS — POST_FREEZE_HANDOFF_VERIFICATION_PENDING |

No document implies a different current candidate: the only "current candidate" references across the candidate documents are the Round 4 V3 branch/parent/manifest + post-handoff-attestation model. All other SHAs appear exclusively as historical/withdrawn/superseded identifiers.

### 2.1 Evidence-ordering defect of the V2 chain (record, corrected in V3)

The V2 candidate `d8014644…` froze at 2026-12-27 01:51:07 UTC, its attestation commit `c447f770…` landed at 01:52:29 UTC, and the V2 Issue #60 handoff comment `8109122546` was created at 01:53:08 UTC. The frozen V2 `R4-03-VERSION-HISTORY-VERIFICATION.md` (blob `f6076b26a3496bb14ff4451435e6fe28f855b322`, §2 last row) nevertheless recorded "Issue #60 handoff … PASS (verified after delivery)" — a completed-verification claim about a comment that did not exist at candidate-freeze time and could not have been verified by an attestation that predated it. **V3 correction semantics:**

1. The V3 frozen candidate makes no completed-verification claim about any future Issue #60 handoff; its candidate-time status is `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`.
2. Forward-looking identification (naming the future post-handoff attestation file and the Issue #60 handoff as the place where results WILL be recorded) is permitted and used; completed-verification claims are not.
3. The post-handoff attestation is created strictly after the handoff comment exists, retrieves the actual published comment from GitHub (exact ID, URL, creation timestamp), and records the full ordering audit.

## 3. Historical artifacts preserved (blob-identity verified)

| Artifact | Verified against | Result |
|---|---|---|
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md | blob at `8ef4fd71` = `2e7896e5dc20ce1053581b0ba9db610117ec155b` = working blob | IDENTICAL |
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md | blob at `9da30898` = `cbaa543ac945a73d967c970d13c53c10eeee2842` = working blob | IDENTICAL |
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.3.md | blob at `90c4fec9` = `426ce62f5fea2c05844a5f9aa5d9eff53155becf` = working blob | IDENTICAL |
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.4.md | blob at Round 2 candidate `aaf7a5f8` = `9289e48b4676354f77c3692e14205b5f46e39631` = working blob (note: initial commit `5d7b22e4` held `80805e38…`; V0.4 was legitimately revised pre-freeze by `04d3baac` before the Round 2 candidate froze it; unchanged since) | IDENTICAL |
| REMEDIATION-MAPPING-V0.3.md / V0.4.md / V0.5.md | blob-identical to branch tip `f45545c5` | IDENTICAL |
| REMEDIATION-MAPPING-V0.6.md | blob-identical to V2 attestation commit `c447f770…` | IDENTICAL |
| REMEDIATION-REPORT-ROUND-3.md / REMEDIATION-REPORT-ROUND-3-CORRECTION.md | blob-identical to `f45545c5` | IDENTICAL |
| REMEDIATION-REPORT-ROUND-4.md / REMEDIATION-MANIFEST-ROUND-4.md (V1) | withdrawn/superseded banners retained; content below unchanged; frozen-candidate revisions inspectable at `a6f63c56…` | BANNERED, content preserved |
| V2 report / manifest / attestation files | superseded banners prepended in this V3 candidate; content below unchanged from `c447f770…`; V2 chain commits `d8014644…` and `c447f770…` remain immutable and inspectable | BANNERED, content preserved |
| Historical commits | none rewritten; `387637bd…`, `45f0ff50…`, `99086fed…`, `a6f63c56…`, `d18d7f91…`, `f45545c5…`, `d8014644…`, `c447f770…` all resolve to their recorded SHAs | PASS |

## 4. Verdict

- The Design V0.5 history section distinguishes all seven required items plus the V3 item with Git-verifiable identities: **PASS**.
- `387637bd…` is consistently identified as the historical V0.5 candidate and `45f0ff50…` as its two-commit ancestor across all current documents: **PASS**.
- No document describes `45f0ff…` as the V0.5 candidate; the historical Round 3 report is preserved as history with a versioned correction addendum: **PASS**.
- Historical candidates, mappings, reports, the V1 and V2 chains and commits are preserved unchanged (verified by blob identity and commit resolution): **PASS**.
- The newly frozen Round 4 V3 candidate is the sole current review target across all documents: **PASS**.
- Verification-time semantics are correct: the frozen V3 candidate claims `POST_FREEZE_HANDOFF_VERIFICATION_PENDING` for its Issue #60 handoff and contains no completed-verification claim about any future comment: **PASS**.
