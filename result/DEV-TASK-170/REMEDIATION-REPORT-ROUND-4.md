# DEV-TASK-170 — Remediation Round 4 Report

> **[WITHDRAWN 2026-12-27 — HISTORICAL RECORD]** The `READY_FOR_INDEPENDENT_REVIEW` declaration below is **withdrawn** and MUST NOT be reused. The Round 4 candidate `a6f63c56648c867dfab0094a0d792157c32f6d9f` described here was withdrawn as a review target: its frozen snapshot still contained the placeholder snapshot values `ROUND4_CANDIDATE_SHA_PENDING_HANDOFF` / `ROUND4_PARENT_SHA_PENDING_HANDOFF` in this report and in the companion manifest, and a final status of `ROUND4_CANDIDATE_PENDING_FINAL_SNAPSHOT_VALIDATION`; the "final" validation evidence existed only in later handoff-child commits, not inside the candidate snapshot itself. This file is retained below exactly as published at branch tip `f45545c573748e7c58336330254d4ff92c7e40d8` as historical evidence; it is superseded by [REMEDIATION-REPORT-ROUND-4-V2.md](REMEDIATION-REPORT-ROUND-4-V2.md). The content below is the tip revision (post-candidate handoff-child revision) of this report; the frozen-candidate revision is inspectable at commit `a6f63c56648c867dfab0094a0d792157c32f6d9f`.

**Status (withdrawn):** READY_FOR_INDEPENDENT_REVIEW — superseded by the Round 4 V2 re-candidate procedure
**Base candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559` (historical immutable V0.5 candidate)
**Branch:** `docs/dev-task-170-auth-session-remediation`
**Round 4 candidate target:** `a6f63c56648c867dfab0094a0d792157c32f6d9f`
**Candidate parent:** `d18d7f916359153f7a5481c3771ea9573d6e9f0a`
**Boundary:** documentation-only; V0.5 architecture preserved; design not accepted.

## R4-01 — Candidate provenance and evidence integrity

1. Historical V0.5 candidate is `387637bd7a3523fc6aabfd1d707fa16d53efc559`, not `45f0ff509c692da945561233a5968e575fc99393`.
2. `45f0ff...` is the ancestor two commits before `387637...`; `99086fede7eb60c95936ef097754864d9cfd683f` is the one-commit handoff/index child after `387637...`.
3. The Round 3 report is retained as historical evidence. The versioned [Round 3 provenance correction](REMEDIATION-REPORT-ROUND-3-CORRECTION.md) records the exact V0.5 snapshot's Blob SHA-1 and file-content SHA-256 values and explains the mixed-snapshot error. No historical commit was rewritten.
4. A separate [Round 4 manifest](REMEDIATION-MANIFEST-ROUND-4.md) records actual changed paths and Git Blob SHA-1 values in the Round 4 candidate tree. The SHA-256 values below are computed over the exact candidate snapshot's UTF-8 file contents.
5. Git Blob SHA-1 identifies a Git blob object; file-content SHA-256 is the digest of raw file bytes. They are different algorithms and must not be interchanged.
6. The candidate commit is the snapshot used for every Round 4 hash below. Later handoff/index commits are not substituted as the candidate snapshot.

### Round 4 candidate file-content SHA-256

The manifest carries the corresponding Git Blob SHA-1 values. The Round 4 report itself is listed in the manifest; this table avoids a self-referential digest.

| Exact repository path | File-content SHA-256 |
|---|---|
| `README.md` | `7e0ffe0d4ff41fe8585f8ce7eff5325e596d7ad2d8b61bcdfd07e464016602ac` |
| `result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md` | `904cba24dc191f43675d364967ccfec927e109014977353368195236756f53ed` |
| `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` | `8fc17e2e866c3c6e084ebefb87fb83d12dbe9f3b4fcf69bdc74d49a5383ec805` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` | `f92d9b7c4ee6113b7c0dde52873aee330ebd03dd0abc8c9f9e2b03db16cad4b8` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` | `fa01e2e7e1a7ae5bb3c341b4486d9a160cd3335150f3df8cec100aec0e3a6db7` |
| `result/DEV-TASK-170/README.md` | `e5fed517486fbb4064466525ad73b7407dce2f5fc91ebbcafee2617b13760fe5` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.5.md` | `32a2cd5064ddc61167faaa8fce44efe2df939c406fe636034ad3f60bc47095be` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3-CORRECTION.md` | `93670ae43fc09b0c4eae2143513966c166aaea9c0f9952cb02be62627ea10d1a` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3.md` | `7887e9bd29314e37170e2e2cbff54640157e4a0c75c65a19a9b69f6e3571a04e` |
| `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` | `4069e71f919b7aadf2ea0d3a3009d9475010ceaef6b831524f295d49438c87cf` |

## R4-02 — B-03 terminology and Pilot boundary

The following definitions are normative and identical in meaning across Design V0.5, Register V1.2, Plan V1.2, Matrix V1.2, Brief V3.0, Mapping V0.5 and both READMEs:

1. **Local development/testing:** mocks or isolated non-production IAM; synthetic accounts/data only; client state-machine implementation and testing; no claim of production safety.
2. **Controlled internal evaluation:** isolated non-production infrastructure; synthetic/non-sensitive accounts; explicit written risk acceptance; named operators, manual monitoring and a documented stop procedure; no production tenant/data and no external users. This is **NOT a production Pilot**.
3. **Production Pilot:** prohibited until G-04 server-side fencing, G-05 refresh-authenticated or equivalent expired-access-safe Logout, and G-07 distinct refresh error codes are implemented and independently verified; B-02 and all other applicable security gates are satisfied; and explicit Owner authorization is recorded.

G-04/G-05/G-07 are mandatory Production Pilot prerequisites regardless of one-tab or multi-tab frontend mode. G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. Client mutexes, request ordering, auth epochs, aborts and BroadcastChannel do not replace server-side fencing or stop already-dispatched backend work.

## R4-03 — Design version history

Design V0.5 §0 now distinguishes V0.1 original design, V0.2 prior consolidated/rejected candidate, V0.3 first remediation successor, V0.4 subsequent Round 2 remediation and V0.5 current successor. Revision-specific changes are recorded without rewriting historical design files or review outcomes. V0.5 is not described as merely a V0.2 correction.

## Validation record

| Check | Result |
|---|---|
| Historical V0.5 commit lineage and predecessor/handoff relationship | PASS — 45f0ff is two commits before 387637; 99086 is one handoff child after 387637 |
| Historical V0.5 Git Blob SHA-1 + file-content SHA-256 | PASS — 9/9 paths recomputed at exact `387637...` snapshot; see Round 3 correction |
| Round 4 candidate exact parent and immutable SHA | PASS — candidate `a6f63c56648c867dfab0094a0d792157c32f6d9f`; parent `d18d7f916359153f7a5481c3771ea9573d6e9f0a` |
| Round 4 candidate path/Blob SHA-1 manifest | PASS — 11 changed artifact paths; manifest itself explicitly self-excluded |
| Round 4 exact-content SHA-256 values | PASS — all 11 manifest entries re-fetched at exact candidate tree; SHA-1 and SHA-256 values match |
| Cross-document links | PASS — all local file links in the reviewed current documents resolved; the task-directory link points to an existing directory with README |
| Search for legacy `single-tab pilot` wording | PASS — no operative single-tab Pilot category or downgrade remains; the phrase occurs only as a literal search term in the validation checklist |
| G-04/G-05/G-07 mandatory Production Pilot conditions | PASS — mandatory regardless of one-tab/multi-tab frontend mode across all current docs |
| G-01/G-02/G-03 persistent/multi-tab blockers | PASS — remain OPEN and block persistent or multi-tab session modes across all current docs |
| Design revision history | PASS — V0.1–V0.5 roles and changes distinguished; V0.5 not framed as merely a V0.2 correction |
| Historical evidence preservation | PASS — no historical commit rewritten; V0.1–V0.4 files untouched; Round 3 report at base 387 preserved; prior 99086 handoff edit documented |
| Diff scope | PASS — 12 Markdown paths only (3 added, 9 modified), 313 insertions / 76 deletions; no source/code/schema/migration changes |

## Governance attestation

- B-01…B-08 remain **OPEN**; no risk is closed or downgraded.
- OD-AUTH-01…OD-AUTH-05 remain **PENDING**; no Owner decision is made.
- Connected Authentication remains **BLOCKED**.
- No React frontend, IAM backend, database schema/migration, dependency, runtime configuration or deployment code was modified.
- No implementation started; no merge, release or deployment; no design acceptance or self-approval.

**Final status: `READY_FOR_INDEPENDENT_REVIEW`.** All required checks pass. The sole candidate SHA is pinned consistently in the Brief, Mapping, this report and both READMEs. The SHA-1/SHA-256 rows above and in the manifest refer to the exact candidate tree. The Round 4 report version in the candidate tree is the pre-handoff snapshot identified by its manifest row; this later handoff-child revision adds the final target pin and validation results without changing the immutable candidate.
