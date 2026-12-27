# DEV-TASK-170 — Remediation Round 4 V4 Report (F-01…F-04 Design Remediation, R4-01 Provenance, Candidate-Time Validation)

**Status:** POST_FREEZE_HANDOFF_VERIFICATION_PENDING — this frozen snapshot does not self-declare `READY_FOR_INDEPENDENT_REVIEW` and does not claim that its Issue #60 handoff comment has been published or verified. The handoff is published only after this snapshot is frozen and verified from Git objects; it is then retrieved and verified; the final declaration (if every check passes) is recorded in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md`, a separate post-handoff commit created strictly after the handoff and never part of this snapshot.
**Review branch:** `docs/dev-task-170-auth-session-r4-v4`
**Candidate parent commit:** `fddf2e716a8dea303a78e1332696d46ea1b7b3e1` (the independent SHA-256 verification record; parent chain: V3 attestation `d746925af5cc25f7ac309fc87b2c635fe9b77f47` ← V3 candidate `d08b4479cb9e7ff66afe29e217bf502977ec81fb` ← V2 chain tip `c447f770f609461b497523755a4de3dae13eca5c`)
**Candidate commit SHA:** recorded post-freeze only (a frozen snapshot structurally cannot contain its own commit SHA) — in the candidate snapshot-verification results identified in the Issue #60 handoff, and in the post-handoff attestation
**Historical V0.5 content candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559`
**Withdrawn V1:** `a6f63c56648c867dfab0094a0d792157c32f6d9f` · **Superseded V2:** `d8014644c44c4cf2cb947378c5bf987941a426dc` · **Superseded V3 (evidence-verified):** `d08b4479cb9e7ff66afe29e217bf502977ec81fb`
**Boundary:** documentation/evidence only; V0.6 preserves the V0.5 architecture and decision status; design not accepted.
**Date:** 2026-12-27

## 1. Defects remediated in this round (independent design review findings F-01…F-04) and the V3 residual disclosure

| Finding | Defect | Remediation delivered |
|---|---|---|
| F-01 WP-12/B-07 dependency | Plan WP-12 was headed "post B-07" with staging E2E "executed only after B-07" — circular, because WP-12's staging E2E is the primary evidence for the B-07 disposition | Plan V1.3 WP-12 rewritten with the three-way distinction (execution prerequisites = staging runtime access + B-02-satisfying deployment + test accounts; evidence produced = staging E2E bundle; B-07 closure evidence = WP-12 bundle + container-level parity + config-vs-deploy reconciliation + reviewer disposition). Register V1.3 B-07 and Design V0.6 §10 carry the identical ordering. Test-classification line (§4) and DoD line updated. B-07 remains OPEN |
| F-02 G-01 atomicity wording | Design §4.5 G-01 claimed "consume old + mint/persist new + return atomically" — the HTTP response is not part of any database transaction | G-01 rewritten in Design V0.6 §4.5: database-transaction scope covers consume+persist commit only; response delivered after commit and can be lost even after a successful commit; post-commit loss is a delivery ambiguity governed by G-02 idempotency/grace; client-side coordination provides no server-side transaction guarantee. Matrix V1.3 §8 carries the same transaction-scope note |
| F-03 Logout combined failure | §5.3 case matrix lacked the scenario: in-transaction refresh succeeds, then Logout fails/times out/loses response | Explicit F-03 row added to Design V0.6 §5.3: observable client state (anonymous, zero stored credentials, protected UI hidden); server-side uncertainty (newly issued refresh credential possibly ACTIVE until ~30-day TTL); recovery limitations (no client-side recovery — requires G-08 cleanup or user-wide revocation; G-05 refresh-authenticated logout unavailable); no global-revocation claim without server-side evidence; required WP-06 tests enumerated. Register V1.3 adds risk R-36; Plan V1.3 WP-06 adds the F-03 regression tests; Matrix V1.3 §8 adds the logout-relevant consequence note |
| F-04 Cookie Logout result semantics | Design §6.2 cookie contract declared `logout(...): Promise<"revoked">` — four independent server-side facts collapsed into one blanket result | Design V0.6 §6.2 replaces it with structured `CookieLogoutResult`: `cookieClearResponseReceived` / `refreshCredentialRevocationConfirmed` / `globalRefreshCredentialState` / `currentAccessJwtInvalidation` — each reported independently, aligned with the JSON-mode §5.2 model; backend-requirement item 3 rewritten; Register V1.3 D-19 checklist updated |
| V3 residual staleness (self-identified during V4, disclosed for transparency) | The frozen V3 snapshot's Matrix S7 governance pin still named the V2 candidate "current"; the frozen V3 R4-02 matrix carried one off-by-2 line citation (Brief §11 mandatory row cited 168, actual V3 content line 166) | Both are corrected in the V4 candidate (Matrix V1.3 S7 names the full chain with V3 superseded; R4-02 matrix V4 citations re-extracted) and disclosed here and in [R4-03-VERSION-HISTORY-VERIFICATION.md](R4-03-VERSION-HISTORY-VERIFICATION.md) §2.1. The V3 snapshot is immutable and is NOT rewritten — these are residual defects of a preserved historical record |

## 2. R4-01 — Candidate provenance and snapshot integrity (V4)

### 2.1 Provenance chain

`8ef4fd71…` (V0.1) → `9da30898…` (V0.2, rejected) → `90c4fec9…` (V0.3) → `aaf7a5f8…` (V0.4) → `387637bd…` (historical V0.5 candidate) → `99086fed…` (handoff child) → V1 `a6f63c56…` (withdrawn) → `f45545c5…` → V2 `d8014644…` (superseded) → `c447f770…` (V2 attestation) → V3 `d08b4479…` (evidence-verified, superseded) → `d746925a…` (V3 attestation) → `fddf2e71…` (SHA-256 verification) → **this V4 candidate** (parent `fddf2e71…`, branch `docs/dev-task-170-auth-session-r4-v4`). No historical commit was rewritten; full lineage verification is in [R4-03-VERSION-HISTORY-VERIFICATION.md](R4-03-VERSION-HISTORY-VERIFICATION.md).

### 2.2 Manifest structure (snapshot-consistent by construction)

[REMEDIATION-MANIFEST-ROUND-4-V4.md](REMEDIATION-MANIFEST-ROUND-4-V4.md) records:

- **Section A — full review-relevant inventory:** every file in `result/DEV-TASK-170/` plus the repository root `README.md`, each with its Git Blob SHA-1 and file-content SHA-256.
- **Section B — exact diff scope:** the paths changed by this V4 candidate relative to its parent `fddf2e71…`.
- The manifest excludes itself (structural self-reference impossibility) and states this as a structural fact — not as a pending value.
- The candidate commit SHA is recorded **only** post-freeze. The post-handoff attestation file is identified by name as a **future** artifact; the candidate contains no post-handoff attestation and does not claim one exists.
- Git Blob SHA-1 and file-content SHA-256 are different algorithms and values and are never interchanged.

### 2.3 Hash computation discipline

All manifest hash values were computed from the exact staged repository content frozen by the candidate commit (`git hash-object` / `git cat-file blob` over repository blob bytes, independent of working-tree line-ending configuration). The post-freeze verification re-reads the frozen commit's Git objects and recomputes every value; its results are identified in the Issue #60 handoff and reconfirmed in the post-handoff attestation. If any candidate document required a change after snapshot verification, this candidate would be discarded as a review target and the entire procedure repeated on a fresh immutable candidate.

## 3. V3 findings reused vs checks repeated against V4

| Item | Disposition in V4 |
|---|---|
| V1 withdrawal + V2 evidence-ordering defect records (blob-level evidence) | REUSED — historical facts; re-cited in R4-03 §1 items 6–7 and Mapping V0.8 §13–§14 |
| Commit lineage relations (all anchors through `fddf2e71…`) | REUSED + re-verified by direct `git rev-parse` in this round's R4-03 pass |
| Historical artifact blob identities (Design V0.1–V0.5, Mapping V0.3–V0.7, Round 3 report + correction, SHA-256 verification report) | REUSED + RE-VERIFIED against the V4 working content |
| V3 SHA-256 closure (27/27) and post-handoff ordering facts (comment `8109508581`, timestamps) | REUSED as historical evidence facts about the V3 chain; NOT reused as claims about V4 — the V4 manifest is rebuilt and independently re-verified post-freeze |
| R4-02 terminology judgments | REUSED (unchanged verdicts); line citations REGENERATED against V4 content; one V3-era off-by-2 citation corrected and disclosed |
| R4-03 version-history content | REPEATED/EXTENDED — lineage through V4, V3 residual S7/citation disclosure added (§2.1) |
| Link resolution | REPEATED — full re-extraction against V4 content |
| Status/placeholder sweeps | REPEATED — V4 content, including a new sweep for stale "current <superseded candidate>" phrasings (the V3 miss) |
| Diff scope | REPEATED — V4 diff vs `fddf2e71…` |

## 4. R4-02 — Pilot terminology and gate consistency (V4)

Regenerated line-by-line verification: [R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md](R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md). Verdict unchanged: no operative single-tab Pilot category; G-04/G-05/G-07 mandatory Production Pilot prerequisites regardless of tab mode; G-01/G-02/G-03 still block persistent/multi-tab modes; client mechanisms nowhere presented as substitutes for server-side fencing; the F-02/F-03/F-04 additions introduce no Pilot-category or gate-downgrade wording. Result: **PASS**.

## 5. R4-03 — Version history and evidence ordering (V4)

[R4-03-VERSION-HISTORY-VERIFICATION.md](R4-03-VERSION-HISTORY-VERIFICATION.md): all seven dispatch-required history items plus items 8–9 distinguished; `387637bd…` vs `45f0ff50…` correctly labeled everywhere; historical artifacts blob-identical; V2 and V3 defect records current; candidate-time handoff semantics correct. Result: **PASS**.

## 6. Candidate-time validation record

### 6.1 Checks completed before the freeze (this snapshot)

| Check | Result |
|---|---|
| F-01…F-04 remediated across Design V0.6 / Matrix V1.3 / Register V1.3 / Plan V1.3 / Brief V3.3 / Mapping V0.8 / READMEs with consistent terminology, gate dependencies, owner decisions and implementation prerequisites | PASS — cross-document sweep; §7 consistency table in Mapping V0.8 |
| V3 residual S7 pin and R4-02 citation drift corrected and disclosed | PASS — Matrix V1.3 S7 + this report §1 + R4-03 §2.1 |
| No completed-verification claim about the future handoff; `POST_FREEZE_HANDOFF_VERIFICATION_PENDING` as candidate-time status | PASS — sweep over all current documents |
| Historical artifacts preserved (Design V0.1–V0.5, Mapping V0.3–V0.7, Round 3 report + correction, V1/V2/V3 evidence files) | PASS — blob-identity verified |
| R4-02 line-by-line terminology matrix (regenerated) | PASS — [matrix](R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md) over V4 content |
| R4-03 version history + evidence ordering | PASS — [report](R4-03-VERSION-HISTORY-VERIFICATION.md) |
| Cross-document link resolution and consistency | PASS — [CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md](CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md), executed against the final V4 content |
| Manifest completeness (no pending values describing this candidate except the explicitly documented `POST_FREEZE_HANDOFF_VERIFICATION_PENDING` handoff status) | PASS — by construction from the staged content; see §2.2 |
| Diff scope | PASS — `result/DEV-TASK-170/*.md` + root `README.md` only |
| Governance | PASS — B-01…B-08 OPEN; OD-AUTH-01…05 PENDING; Connected Authentication BLOCKED |

### 6.2 Post-freeze and post-handoff checks (performed in strict order AFTER this commit exists)

| Step | Where recorded |
|---|---|
| 1. Snapshot verification: recompute every manifest Blob SHA-1 and SHA-256 from the frozen commit's Git objects; verify paths exist; verify diff scope | Candidate snapshot-verification results, identified in the Issue #60 handoff; reconfirmed in the post-handoff attestation |
| 2. Handoff publication: Issue #60 comment identifying candidate SHA/branch/parent/manifest, candidate-time verification report, F-01…F-04 results — **without** `READY_FOR_INDEPENDENT_REVIEW` | The comment itself; exact ID/URL/timestamp retrieved afterwards |
| 3. Handoff retrieval/verification: retrieve the actual published comment from GitHub; verify its ID, URL, creation timestamp and contents against the frozen candidate | Post-handoff attestation |
| 4. Post-handoff attestation commit: strict descendant of the candidate; modifies no candidate file; records the ordering audit and, if all checks pass, the final review-readiness declaration | `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` |

## 7. Governance attestation

- B-01…B-08 remain **OPEN**; OD-AUTH-01…05 remain **PENDING**; Connected Authentication remains **BLOCKED**.
- No React frontend, IAM backend, database schema/migration, dependency, runtime configuration or deployment code was modified; no implementation started; no merge, release or deployment; no design acceptance or self-approval.

**Final status of this snapshot: `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`.** The `READY_FOR_INDEPENDENT_REVIEW` declaration for this candidate can be issued only by the post-handoff attestation (if all §6.2 checks pass) after the handoff comment exists and has been retrieved and verified — this is a pending-independent-review handoff, not design acceptance.
