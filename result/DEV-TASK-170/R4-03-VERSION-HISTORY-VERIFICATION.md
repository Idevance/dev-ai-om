# DEV-TASK-170 — R4-03 Version-History and Evidence-Ordering Verification Report (V4)

**Scope:** cross-document review of the DEV-TASK-170 version history — Design revision lineage, review/remediation round lineage, the explicit distinction between the historical V0.5 candidate `387637bd7a3523fc6aabfd1d707fa16d53efc559` and the later historical index/status commit `45f0ff509c692da945561233a5968e575fc99393`, and the **verification-time semantics of every Issue #60 handoff claim** — across Design, Review Brief, Mapping, Register, Implementation Plan, remediation reports, README files, candidate manifest and handoff instructions.
**Method:** every lineage claim in the candidate documents was checked against the actual Git object database (`git rev-list`, `git rev-parse`, `git log`, blob identity comparisons); every handoff-related statement was classified as (a) candidate-time verifiable, (b) forward-looking identification of a post-freeze/post-handoff step, or (c) a completed-verification claim. All hashes below were read directly from Git objects of the respective commits.
**Candidate-time status of the Issue #60 handoff:** `POST_FREEZE_HANDOFF_VERIFICATION_PENDING` — the Issue #60 handoff comment for this V4 candidate does not exist at candidate-freeze time; its publication, retrieval and verification are post-freeze steps recorded in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` (a separate post-handoff commit).
**Date:** 2026-12-27

## 1. Verified commit lineage (Git-object facts)

| # | Item | Commit / blob evidence |
|---|---|---|
| 1 | Original design | V0.1 committed at `8ef4fd71e690bb6157f9d3315bb9d76a6260f7b6` on `docs/dev-task-170-auth-session-design`; blob `2e7896e5dc20ce1053581b0ba9db610117ec155b` |
| 2a | First consolidated candidate (V0.2) | `9da30898ec9946d84fc336c4f40c6615e099edaf`; blob `cbaa543ac945a73d967c970d13c53c10eeee2842`; rejected by first independent targeted review — verdict `REJECTED — REWORK AND RESUBMIT` (recorded in Issue #60 comment of 2026-12-27 and Mapping §header) |
| 2b | Remediation candidates superseded in later rounds | V0.3 `90c4fec96478fa9bb07cfe1118ad8889ff54379c` (blob `426ce62f5fea2c05844a5f9aa5d9eff53155becf`); V0.4 `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808` (blob `9289e48b4676354f77c3692e14205b5f46e39631`) — both historical |
| 3 | V0.4 remediation (Round 2 candidate) | `aaf7a5f8…` remediated R2-01 logout semantics, R2-02 B-03 consistency, R2-03 refresh error contract; Design V0.4 file last revised pre-freeze by `04d3baac` |
| 4 | V0.5 candidate (historical) | `387637bd7a3523fc6aabfd1d707fa16d53efc559` (parent `cee951fa8213244363419a1f066ec782565e9135`), remediating R3-01…04; handoff/index child `99086fede7eb60c95936ef097754864d9cfd683f` (exactly 1 commit after) pins metadata only |
| 5 | Round 3 independent review and rejection | The independent review of the Round 3 candidate `387637bd…` rejected it (provenance mislabeling of `45f0ff…`; B-03 single-tab Pilot terminology; incomplete version-history description). Verdict delivered via the task dispatch channel; observable repository evidence: the Round 4 commit series directly follows the Round 3 handoff child and addresses those defect classes |
| 6 | Round 4 remediation attempts (V1) | Round 4 V1 candidate `a6f63c56648c867dfab0094a0d792157c32f6d9f`, parent `d18d7f916359153f7a5481c3771ea9573d6e9f0a`, 9 handoff commits to tip `f45545c573748e7c58336330254d4ff92c7e40d8`. **Withdrawn**: frozen snapshot contained placeholder snapshot values; "final" validation existed only outside the snapshot |
| 7 | Round 4 V2 candidate (superseded) | `d8014644c44c4cf2cb947378c5bf987941a426dc` on `docs/dev-task-170-auth-session-r4-recandidate`, parent `f45545c5…`, attestation child `c447f770f609461b497523755a4de3dae13eca5c`, handoff comment `8109122546`. **Superseded** after the evidence-ordering defect (frozen V2 R4-03 claimed the handoff "PASS (verified after delivery)" although the handoff comment was created 01:53:08Z, after the freeze 01:51:07Z and attestation 01:52:29Z); all V2 commits immutable |
| 8 | Round 4 V3 candidate (evidence-verified, superseded as review target) | `d08b4479cb9e7ff66afe29e217bf502977ec81fb` on `docs/dev-task-170-auth-session-r4-v3`, parent `c447f770…`, post-handoff attestation `d746925af5cc25f7ac309fc87b2c635fe9b77f47`, handoff comment `8109508581` (created 2026-12-27T02:10:50Z, retrieved 02:11:06Z, attestation 02:12:03Z). **Independently SHA-256-verified 27/27** (verification report commit `fddf2e716a8dea303a78e1332696d46ea1b7b3e1` on `docs/dev-task-170-auth-session-r4-sha256-verification`). **Superseded as a review target by the V4 design remediation** (findings F-01…F-04); all V3 commits and records immutable |
| 9 | The newly frozen Round 4 V4 candidate | V4 candidate frozen on branch `docs/dev-task-170-auth-session-r4-v4`, parent `fddf2e716a8dea303a78e1332696d46ea1b7b3e1` (the SHA-256 verification record; parent chain includes the V3 attestation), remediating F-01…F-04 via Design V0.6, Matrix V1.3, Register V1.3, Plan V1.3, Brief V3.3, Mapping V0.8, under the corrected evidence-ordering procedure: candidate freeze → snapshot verification → Issue #60 handoff publication → handoff retrieval/verification → post-handoff attestation. The exact V4 candidate commit SHA is recorded only in the post-freeze snapshot-verification results (identified in the handoff) and in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` — never inside the frozen snapshot |

### 387637bd… vs 45f0ff50… distinction (primary R4-03 requirement)

- `45f0ff509c692da945561233a5968e575fc99393` is an **ancestor of `387637bd7a3523fc6aabfd1d707fa16d53efc559` by exactly two commits** (`git rev-list 45f0ff50..387637bd --count` = 2; intermediate commit `cee951fa` is the direct parent of `387637bd`).
- `45f0ff…` is therefore NOT the V0.5 candidate. The Round 3 report's "Candidate integrity and Git validation" section says "Candidate commit: `45f0ff…`" — this historical misstatement is **corrected, not rewritten**, by [REMEDIATION-REPORT-ROUND-3-CORRECTION.md](REMEDIATION-REPORT-ROUND-3-CORRECTION.md). The historical report and both historical commits remain untouched.
- `99086fede7eb60c95936ef097754864d9cfd683f` is the one-commit handoff/index child after `387637bd…` and is not the V0.5 content candidate either.

## 2. Cross-document consistency of the lineage description (V4 candidate content)

| Document | Lineage claim location | Claim checked | Result |
|---|---|---|---|
| Design V0.6 §0 revision table | §0 | V0.1 original / V0.2 first consolidated + rejected / V0.3 first remediation successor / V0.4 Round 2 remediation, historical / V0.5 historical (superseded by V0.6) / V0.6 current successor (F-01…F-04) | PASS |
| Design V0.6 §0 review/remediation round history | §0 | All seven dispatch-required items plus items 8–9 (V3 evidence-verified + superseded; V4 current) distinguished with full SHAs | PASS |
| Design V0.6 §0 | V0.5/V3 items | `387637bd…` identified as historical V0.5 candidate; `45f0ff50…` explicitly labeled "ancestor by two commits and NOT the V0.5 candidate" | PASS |
| Review Brief V3.3 §11 | §11 | Withdrawn V1, superseded V2, evidence-verified V3 named with their facts; sole target = Round 4 V4 model; do-not-review list covers all historical/superseded SHAs | PASS |
| Review Brief V3.3 header + §12 | header, §12 | Target identification via branch/parent/manifest + post-handoff attestation; final READY declaration only in the post-handoff attestation after handoff verification | PASS |
| Mapping V0.8 header + §§13–15 | header, §15 | Review outcomes list covers all rejections/withdrawals/supersessions incl. V4 F-01…F-04; §15 records each finding, remediation and evidence location | PASS |
| Security Register §6 | §6 | Status anchor: frozen V4 candidate; `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`; final declaration only in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` + handoff; no candidate-SHA claim | PASS |
| Implementation Plan §7 | §7 | Same status model | PASS |
| Task README "Review target pin" | §Review target pin | Parent commit, branch, V4 model, withdrawn V1 + superseded V2/V3 named with facts, historical `387637bd…` / `45f0ff…` / `99086…` correctly labeled, none as review target | PASS |
| Root README DEV-TASK-170 section | DEV-TASK-170 | V4 model with parent SHA; withdrawn V1 + superseded V2/V3 named; historical labeling matches | PASS |
| Issue #60 handoff for this V4 candidate | Issue #60 | **Does not exist at candidate-freeze time.** No candidate document claims it has been published or verified; every reference is forward-looking identification of the post-freeze/post-handoff step recorded in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` | PASS — POST_FREEZE_HANDOFF_VERIFICATION_PENDING |

No document implies a different current candidate: the only "current candidate" references across the candidate documents are the Round 4 V4 branch/parent/manifest + post-handoff-attestation model. All other SHAs appear exclusively as historical/withdrawn/superseded identifiers.

### 2.1 Evidence-ordering defect records (V2 — corrected in V3; V3 residual staleness — corrected in V4)

1. **V2 chain (recorded, corrected in V3):** the V2 candidate froze at 2026-12-27 01:51:07 UTC, its attestation landed at 01:52:29 UTC, and handoff comment `8109122546` was created at 01:53:08 UTC; the frozen V2 R4-03 claimed the handoff "PASS (verified after delivery)" — impossible at freeze time. V3 introduced the corrected ordering semantics.
2. **V3 residual staleness (discovered during V4, corrected here):** the frozen V3 snapshot's Matrix S7 governance pin still named the V2 candidate as current — the pin read "current Round 4 V2 candidate on branch `docs/dev-task-170-auth-session-r4-recandidate`" and pointed at `POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md`. The V3 sweeps did not catch it because the line contained none of the swept strings (`a6f63c56`, `READY_FOR_INDEPENDENT_REVIEW`, `*_PENDING_*`). The V3 snapshot is immutable and is **not** rewritten; this V4 candidate corrects the pin (Matrix V1.3 S7 names the full chain with V3 superseded and V4 current) and discloses the defect here and in [REMEDIATION-REPORT-ROUND-4-V4.md](REMEDIATION-REPORT-ROUND-4-V4.md) §1. V4 verification sweeps therefore additionally check for stale "current" phrasings naming superseded candidates, not only the V3-era strings.
3. **V3/V4 semantics (unchanged rule):** candidate-time status `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`; forward-looking identification permitted; completed-verification claims forbidden inside the snapshot; the post-handoff attestation is created strictly after the handoff comment exists and is retrieved.

## 3. Historical artifacts preserved (blob-identity verified)

| Artifact | Verified against | Result |
|---|---|---|
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md | blob at `8ef4fd71` = `2e7896e5dc20ce1053581b0ba9db610117ec155b` = working blob | IDENTICAL |
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md | blob at `9da30898` = `cbaa543ac945a73d967c970d13c53c10eeee2842` = working blob | IDENTICAL |
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.3.md | blob at `90c4fec9` = `426ce62f5fea2c05844a5f9aa5d9eff53155becf` = working blob | IDENTICAL |
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.4.md | blob at Round 2 candidate `aaf7a5f8` = `9289e48b4676354f77c3692e14205b5f46e39631` = working blob | IDENTICAL |
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md | blob at V3 candidate `d08b4479…` (and at `c447f770…`/`fddf2e71…`) = working blob (V0.5 retained historical, superseded by V0.6) | IDENTICAL |
| REMEDIATION-MAPPING-V0.3.md … V0.7.md | blob-identical to their authoritative snapshots (`f45545c5` era and `d746925a…` era respectively) | IDENTICAL |
| REMEDIATION-REPORT-ROUND-3.md / REMEDIATION-REPORT-ROUND-3-CORRECTION.md | blob-identical to `f45545c5` | IDENTICAL |
| REMEDIATION-REPORT-ROUND-4.md / REMEDIATION-MANIFEST-ROUND-4.md (V1) | withdrawn banners retained; content below unchanged | BANNERED, content preserved |
| V2 report / manifest / attestation files | superseded banners retained; content below unchanged from `c447f770…` | BANNERED, content preserved |
| V3 report / manifest / attestation files | superseded banners prepended in this V4 candidate; content below unchanged from `d08b4479…`; SHA-256 verification report `SHA256-VERIFICATION-REPORT-ROUND-4-V3.md` blob-identical to `fddf2e71…` | BANNERED/UNCHANGED, content preserved |
| Historical commits | none rewritten; `387637bd…`, `45f0ff50…`, `99086fed…`, `a6f63c56…`, `d18d7f91…`, `f45545c5…`, `d8014644…`, `c447f770…`, `d08b4479…`, `d746925a…`, `fddf2e71…` all resolve to their recorded SHAs | PASS |

## 4. Verdict

- The Design V0.6 history section distinguishes all seven required items plus items 8–9 with Git-verifiable identities: **PASS**.
- `387637bd…` is consistently identified as the historical V0.5 candidate and `45f0ff50…` as its two-commit ancestor across all current documents: **PASS**.
- No document describes `45f0ff…` as the V0.5 candidate; the historical Round 3 report is preserved as history with a versioned correction addendum: **PASS**.
- Historical candidates, mappings, reports and the V1/V2/V3 chains and commits are preserved unchanged (verified by blob identity and commit resolution): **PASS**.
- The newly frozen Round 4 V4 candidate is the sole current review target across all documents; the V3 residual stale S7 pin is corrected and disclosed (§2.1 item 2): **PASS**.
- Verification-time semantics are correct: the frozen V4 candidate claims `POST_FREEZE_HANDOFF_VERIFICATION_PENDING` for its Issue #60 handoff and contains no completed-verification claim about any future comment: **PASS**.
