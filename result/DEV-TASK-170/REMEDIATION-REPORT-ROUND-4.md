# DEV-TASK-170 — Remediation Round 4 Report

**Status:** ROUND4_CANDIDATE_PENDING_FINAL_SNAPSHOT_VALIDATION
**Base candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559` (historical immutable V0.5 candidate)
**Branch:** `docs/dev-task-170-auth-session-remediation`
**Round 4 candidate target:** `ROUND4_CANDIDATE_SHA_PENDING_HANDOFF`
**Candidate parent:** `ROUND4_PARENT_SHA_PENDING_HANDOFF`
**Boundary:** documentation-only; V0.5 architecture preserved; design not accepted.

## R4-01 — Candidate provenance and evidence integrity

1. Historical V0.5 candidate is `387637bd7a3523fc6aabfd1d707fa16d53efc559`, not `45f0ff509c692da945561233a5968e575fc99393`.
2. `45f0ff...` is the ancestor two commits before `387637...`; `99086fede7eb60c95936ef097754864d9cfd683f` is the one-commit handoff/index child after `387637...`.
3. The Round 3 report is retained as historical evidence. The versioned [Round 3 provenance correction](REMEDIATION-REPORT-ROUND-3-CORRECTION.md) records the exact V0.5 snapshot's Blob SHA-1 and file-content SHA-256 values and explains the mixed-snapshot error. No historical commit was rewritten.
4. A separate [Round 4 manifest](REMEDIATION-MANIFEST-ROUND-4.md) records the actual paths and Git Blob SHA-1 values in the Round 4 candidate tree. This report records the corresponding file-content SHA-256 values, computed from the exact candidate snapshot.
5. Git Blob SHA-1 identifies a Git blob object; SHA-256 here is computed over the exact raw UTF-8 file contents. These are not interchangeable.
6. The candidate commit is the snapshot used for every Round 4 hash below. The later handoff/index child is not substituted as the candidate snapshot.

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
| Historical V0.5 commit lineage and predecessor/handoff relationship | Pending final independent verification |
| Historical V0.5 Git Blob SHA-1 + file-content SHA-256 | Recorded in Round 3 correction addendum |
| Round 4 candidate exact parent and immutable SHA | Pending final snapshot |
| Round 4 candidate path/Blob SHA-1 manifest | Pending final snapshot |
| Round 4 exact-content SHA-256 values | Pending final snapshot |
| Cross-document links | Pending |
| Search for legacy `single-tab pilot` wording | Pending |
| G-04/G-05/G-07 mandatory Production Pilot conditions | Documentation revised; validation pending |
| G-01/G-02/G-03 persistent/multi-tab blockers | Documentation revised; validation pending |
| Design revision history | Documentation revised; validation pending |
| Historical evidence preservation | No historical commits rewritten; validation pending |
| Diff scope | Documentation-only expected; final compare pending |

## Governance attestation

- B-01…B-08 remain **OPEN**; no risk is closed or downgraded.
- OD-AUTH-01…OD-AUTH-05 remain **PENDING**; no Owner decision is made.
- Connected Authentication remains **BLOCKED**.
- No React frontend, IAM backend, database schema/migration, dependency, runtime configuration or deployment code was modified.
- No implementation started; no merge, release or deployment; no design acceptance or self-approval.

The final status may be set to `READY_FOR_INDEPENDENT_REVIEW` only after every validation check above passes and the sole candidate SHA is pinned consistently in the Brief, Mapping, this report and both READMEs.
