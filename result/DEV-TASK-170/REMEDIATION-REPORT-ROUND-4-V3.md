# DEV-TASK-170 — Remediation Round 4 V3 Report (R4-01 Provenance, Candidate-Time Validation and Evidence-Ordering Semantics)

> **[SUPERSEDED 2026-12-27 — HISTORICAL RECORD]** This V3 report is superseded by [REMEDIATION-REPORT-ROUND-4-V4.md](REMEDIATION-REPORT-ROUND-4-V4.md). The V3 candidate `d08b4479c44…` (correct SHA `d08b4479cb9e7ff66afe29e217bf502977ec81fb`) was evidence-verified (SHA-256 27/27, commit `fddf2e71…`) and remains fully preserved, but is superseded as a review target by the V4 design remediation of independent-review findings F-01…F-04. Content below preserved exactly as frozen in V3 candidate `d08b4479cb9e7ff66afe29e217bf502977ec81fb`.

**Status:** POST_FREEZE_HANDOFF_VERIFICATION_PENDING — this frozen snapshot does not self-declare `READY_FOR_INDEPENDENT_REVIEW` and does not claim that its Issue #60 handoff comment has been published or verified. The handoff is published only after this snapshot is frozen and verified from Git objects; it is then retrieved and verified; the final declaration (if every check passes) is recorded in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md`, a separate post-handoff commit created strictly after the handoff and never part of this snapshot.
**Review branch:** `docs/dev-task-170-auth-session-r4-v3`
**Candidate parent commit:** `c447f770f609461b497523755a4de3dae13eca5c` (tip of the preserved V2 evidence chain on `docs/dev-task-170-auth-session-r4-recandidate`; the V2 candidate `d8014644c44c4cf2cb947378c5bf987941a426dc` and all its commits remain immutable historical records)
**Candidate commit SHA:** recorded post-freeze only (a frozen snapshot structurally cannot contain its own commit SHA) — in the candidate snapshot-verification results identified in the Issue #60 handoff, and in the post-handoff attestation
**Historical V0.5 content candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559`
**Withdrawn Round 4 V1 candidate:** `a6f63c56648c867dfab0094a0d792157c32f6d9f` (parent `d18d7f916359153f7a5481c3771ea9573d6e9f0a`)
**Superseded Round 4 V2 candidate:** `d8014644c44c4cf2cb947378c5bf987941a426dc`
**Boundary:** documentation/evidence only; V0.5 architecture preserved; design not accepted.
**Date:** 2026-12-27

## 1. Defect corrected in this round: V2 evidence-ordering error

| Dispatch defect | Evidence |
|---|---|
| The frozen V2 R4-03 report claimed the current Issue #60 handoff was "verified" although the handoff did not exist at candidate-freeze time | V2 R4-03 §2 last row (blob `f6076b26a3496bb14ff4451435e6fe28f855b322`): "Issue #60 handoff … PASS (verified after delivery)". Timestamps: V2 candidate commit 2026-12-27 01:51:07 UTC; V2 attestation commit 01:52:29 UTC; V2 handoff comment `8109122546` created 01:53:08 UTC. The claim could not have been verified at freeze time, and the attestation predates the handoff it implicitly relied on |
| Required correction | V3 semantics: candidate-time status `POST_FREEZE_HANDOFF_VERIFICATION_PENDING` for the future handoff; forward-looking identification permitted; completed-verification claims forbidden inside the snapshot; publication → retrieval → verification → post-handoff attestation executed in strict order (see [R4-03-VERSION-HISTORY-VERIFICATION.md](R4-03-VERSION-HISTORY-VERIFICATION.md) §2.1) |

The V1 defects (placeholder snapshot values) remain corrected as documented in [Mapping V0.7 §13](REMEDIATION-MAPPING-V0.7.md) and the withdrawn banners on the V1 report/manifest.

## 2. R4-01 — Candidate provenance and snapshot integrity (V3)

### 2.1 Provenance chain

`8ef4fd71…` (V0.1) → `9da30898…` (V0.2, rejected) → `90c4fec9…` (V0.3) → `aaf7a5f8…` (V0.4) → `387637bd…` (historical V0.5 candidate) → `99086fed…` (handoff child) → V1 candidate `a6f63c56…` (withdrawn) → `f45545c5…` (historical remediation-branch tip) → V2 candidate `d8014644…` (superseded) → V2 attestation `c447f770…` (V2 chain tip) → **this V3 candidate** (parent `c447f770…`, branch `docs/dev-task-170-auth-session-r4-v3`). No historical commit was rewritten; full lineage verification is in [R4-03-VERSION-HISTORY-VERIFICATION.md](R4-03-VERSION-HISTORY-VERIFICATION.md).

### 2.2 Manifest structure (snapshot-consistent by construction)

[REMEDIATION-MANIFEST-ROUND-4-V3.md](REMEDIATION-MANIFEST-ROUND-4-V3.md) records:

- **Section A — full review-relevant inventory:** every file in `result/DEV-TASK-170/` plus the repository root `README.md`, each with its Git Blob SHA-1 and file-content SHA-256.
- **Section B — exact diff scope:** the paths changed by this V3 candidate relative to its parent `c447f770…`.
- The manifest excludes itself (structural self-reference impossibility) and states this as a structural fact — not as a pending value.
- The candidate commit SHA is recorded **only** post-freeze. The post-handoff attestation file is identified by name as a **future** artifact created after the handoff — the candidate contains no post-handoff attestation and does not claim one exists.
- Git Blob SHA-1 (Git object identifier of the stored blob) and file-content SHA-256 (digest of the exact stored file bytes) are different algorithms and values and are never interchanged.

### 2.3 Hash computation discipline

All manifest hash values were computed from the exact staged repository content frozen by the candidate commit (`git hash-object` / `git cat-file blob` over repository blob bytes, independent of working-tree line-ending configuration). The post-freeze verification re-reads the frozen commit's Git objects and recomputes every value; its results are identified in the Issue #60 handoff and reconfirmed in the post-handoff attestation. If any candidate document required a change after snapshot verification, this candidate would be discarded as a review target and the entire procedure repeated on a fresh immutable candidate.

## 3. V2 findings reused vs checks repeated against V3

| Item | Disposition in V3 |
|---|---|
| V1 withdrawal defect evidence (blobs `b0430079…` / `270e709b…`, placeholder strings) | REUSED — historical facts, unchanged commits; re-cited in R4-03 §1 item 6 and Mapping V0.7 §13 |
| Commit lineage relations (45f0ff→387637 = 2 commits; 99086 = 1-commit child; a6f63c56 parent = d18d7f91; d8014644 parent = f45545c5) | REUSED — immutable Git facts; re-verified by direct `git rev-parse` in this round's R4-03 pass |
| Historical artifact blob identities (Design V0.1–V0.4, Mapping V0.3–V0.5, Round 3 report + correction) | REUSED + RE-VERIFIED — blob comparisons re-run against the V3 working content (identical results) |
| V2 manifest 23/23 hash verification result | REUSED as a historical finding about the V2 snapshot (`d8014644…`); NOT reused as a claim about V3 — the V3 manifest is rebuilt and independently re-verified |
| R4-02 terminology judgments | REUSED (unchanged verdicts); line citations REGENERATED against V3 content (see the matrix header note) |
| R4-03 version-history content | REPEATED/EXTENDED — rewritten for V3 with the evidence-ordering correction (§2.1) and the V2 supersession |
| Link resolution | REPEATED — full re-extraction against V3 content |
| Status/placeholder sweeps | REPEATED — V3 content |
| Diff scope | REPEATED — V3 diff vs `c447f770…` |

## 4. R4-02 — Pilot terminology and gate consistency (V3)

Regenerated line-by-line verification: [R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md](R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md). Verdict unchanged: no operative single-tab Pilot category; G-04/G-05/G-07 mandatory Production Pilot prerequisites regardless of tab mode; G-01/G-02/G-03 still block persistent/multi-tab modes; client mechanisms nowhere presented as substitutes for server-side fencing. Result: **PASS**.

## 5. R4-03 — Version history and evidence ordering (V3)

[R4-03-VERSION-HISTORY-VERIFICATION.md](R4-03-VERSION-HISTORY-VERIFICATION.md): all seven dispatch-required history items plus the V3 item distinguished; `387637bd…` vs `45f0ff50…` correctly labeled everywhere; historical artifacts blob-identical; the V2 ordering defect recorded with exact timestamps; candidate-time handoff semantics correct (`POST_FREEZE_HANDOFF_VERIFICATION_PENDING`, no completed-verification claims). Result: **PASS**.

## 6. Candidate-time validation record

### 6.1 Checks completed before the freeze (this snapshot)

| Check | Result |
|---|---|
| V2 evidence-ordering defect corrected in all current documents (no completed-verification claim about the future handoff remains) | PASS — sweep of every current document; the only remaining mentions are historical-defect records and forward-looking identification |
| Historical V0.5 lineage and predecessor/handoff relationships | PASS — verified via `git rev-list`/`git rev-parse` |
| Historical artifacts preserved (Design V0.1–V0.4, Mapping V0.3–V0.6, Round 3 report + correction, V1 and V2 report/manifest/attestation files) | PASS — blob-identity verified |
| R4-02 line-by-line terminology matrix (regenerated) | PASS — [matrix](R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md) complete over V3 content |
| R4-03 version history + evidence ordering | PASS — [report](R4-03-VERSION-HISTORY-VERIFICATION.md) complete |
| Cross-document link resolution and consistency | PASS — [CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md](CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md), executed against the final V3 content |
| Manifest completeness (no pending values describing this candidate except the explicitly documented `POST_FREEZE_HANDOFF_VERIFICATION_PENDING` handoff status; branch + parent pinned; per-file Blob SHA-1 + SHA-256 present) | PASS — by construction from the staged content; see §2.2 |
| Diff scope | PASS — `result/DEV-TASK-170/*.md` + root `README.md` only; no application code, tests, schema, dependency, configuration or deployment files |
| Governance | PASS — B-01…B-08 OPEN; OD-AUTH-01…05 PENDING; Connected Authentication BLOCKED; no merge/release/deploy/acceptance |

### 6.2 Post-freeze and post-handoff checks (performed in strict order AFTER this commit exists)

| Step | Where recorded |
|---|---|
| 1. Snapshot verification: recompute every manifest Blob SHA-1 and SHA-256 from the frozen commit's Git objects; verify paths exist; verify no required document omitted | Candidate snapshot-verification results, identified in the Issue #60 handoff; reconfirmed in the post-handoff attestation |
| 2. Handoff publication: Issue #60 comment identifying candidate SHA/branch/parent/manifest, candidate-time verification report, R4-01/02/03 results, explicit pending post-handoff attestation status — **without** `READY_FOR_INDEPENDENT_REVIEW` | The comment itself; exact ID/URL/timestamp retrieved afterwards |
| 3. Handoff retrieval/verification: retrieve the actual published comment from GitHub; verify its ID, URL, creation timestamp and contents against the frozen candidate | Post-handoff attestation |
| 4. Post-handoff attestation commit: strict descendant of the candidate; modifies no candidate file; records the ordering audit and, if all checks pass, the final review-readiness declaration | `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md` |

## 7. Governance attestation

- B-01…B-08 remain **OPEN**; OD-AUTH-01…05 remain **PENDING**; Connected Authentication remains **BLOCKED**.
- No React frontend, IAM backend, database schema/migration, dependency, runtime configuration or deployment code was modified; no implementation started; no merge, release or deployment; no design acceptance or self-approval.

**Final status of this snapshot: `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`.** The `READY_FOR_INDEPENDENT_REVIEW` declaration for this candidate can be issued only by the post-handoff attestation (if all §6.2 checks pass) after the handoff comment exists and has been retrieved and verified — this is a pending-independent-review handoff, not design acceptance.
