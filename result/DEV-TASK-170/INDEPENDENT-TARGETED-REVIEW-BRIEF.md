# DEV-TASK-170 — Independent Targeted Review Brief

**Brief version:** V3.3 (Round 4 V4 design remediation; sole review target identification below)
**Task / Issue:** [DEV-TASK-170 / Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Repository:** `Idevance/dev-ai-om`
**Review branch:** `docs/dev-task-170-auth-session-r4-v4` (parent commit `fddf2e716a8dea303a78e1332696d46ea1b7b3e1` = SHA-256 verification record whose parent is the V3 attestation `d746925af5cc25f7ac309fc87b2c635fe9b77f47`; all prior branches remain history)
**Review target:** the single frozen **Round 4 V4 candidate commit** on the review branch above, created after all candidate evidence was completed under the corrected evidence-ordering procedure (candidate freeze → snapshot verification → Issue #60 handoff publication → handoff retrieval/verification → post-handoff attestation). Its exact commit SHA and full verification results are recorded in the candidate snapshot-verification results (identified in the Issue #60 handoff) and in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` (a separate post-handoff commit created strictly after the handoff comment exists); the candidate snapshot itself intentionally does not and cannot contain its own commit SHA. Candidate inventory and per-file hashes: [REMEDIATION-MANIFEST-ROUND-4-V4.md](REMEDIATION-MANIFEST-ROUND-4-V4.md).
**Date:** 2026-12-27
**Reviewer requirement:** independent reviewer who did **not** author the design; must not modify production code or merge; this review is a design/evidence gate, not implementation authorization.
**Current executor status:** **POST_FREEZE_HANDOFF_VERIFICATION_PENDING** inside this snapshot by construction — the Issue #60 handoff comment for this candidate does not exist at freeze time and no document in this snapshot claims it has been published or verified. The final `READY_FOR_INDEPENDENT_REVIEW` declaration, if all post-freeze and post-handoff checks pass, is recorded only in the post-handoff attestation commit, created after the handoff comment is published and retrieved. Design not accepted; B-01…B-08 OPEN; OD-AUTH-01…05 PENDING.

---

## 1. Artifacts under review (at the target commit)

| Artifact | Role |
|---|---|
| [`REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.6.md`](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.6.md) | Current design successor (V4): F-02 G-01 transaction-scope correction (§4.5), F-03 logout combined-failure scenario (§5.3), F-04 Cookie logout four-fact result contract (§6.2), F-01 §10 cross-reference; REV-170-01…04 remediation preserved |
| [`IAM-API-CONTRACT-EVIDENCE-MATRIX.md`](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) | V1.3 evidence matrix incl. V-02/V-09/V-11 re-checks, runtime §6, config parity §7, refresh mechanics §8 with F-02 transaction-scope and F-03 logout-relevant notes, S7 V4-chain pin, reset scope §9, UNKNOWNs §10 |
| [`SECURITY-RISKS-AND-DECISIONS-REGISTER.md`](SECURITY-RISKS-AND-DECISIONS-REGISTER.md) | V1.3 risks with owner/closure/verification evidence (incl. new R-36 F-03 orphan-credential risk), gates B-01…B-08 with F-01 B-07 ordering, candidate decisions, pending Owner decisions |
| [`REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md`](REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md) | V1.3 implementation plan: F-01 WP-12 three-way ordering, F-03 WP-06 regression tests, current-capable vs backend-dependent split |
| [`REMEDIATION-MAPPING-V0.8.md`](REMEDIATION-MAPPING-V0.8.md) | Item-by-item remediation mapping (REV-170-01…04, R2/R3/R4 rounds, V2/V3 procedures historical, V4 F-01…F-04 in §15) |
| [`REMEDIATION-MANIFEST-ROUND-4-V4.md`](REMEDIATION-MANIFEST-ROUND-4-V4.md) | Snapshot-consistent candidate inventory with Git Blob SHA-1 and file-content SHA-256 per file |
| [`REMEDIATION-REPORT-ROUND-4-V4.md`](REMEDIATION-REPORT-ROUND-4-V4.md) | R4-01 provenance/integrity report, F-01…F-04 remediation record, candidate-time validation, V3-reuse ledger |
| [`R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md`](R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md) | Line-by-line Pilot terminology and G-04/G-05/G-07 verification matrix (regenerated against the V4 content) |
| [`R4-03-VERSION-HISTORY-VERIFICATION.md`](R4-03-VERSION-HISTORY-VERIFICATION.md) | Cross-document version-history and evidence-ordering verification report (extended through V4) |
| [`CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md`](CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md) | Link resolution and cross-document consistency report (V4) |
| [`README.md`](README.md) | Document index and candidate pin |

Historical, **not modified by the V4 re-candidate**: `REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md` … `REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` (V0.5 superseded by V0.6), `REMEDIATION-MAPPING-V0.3.md` … `REMEDIATION-MAPPING-V0.7.md`, `REMEDIATION-REPORT-ROUND-3.md`, `REMEDIATION-REPORT-ROUND-3-CORRECTION.md`, `SHA256-VERIFICATION-REPORT-ROUND-4-V3.md`. Withdrawn/superseded historical records (retained with explicit banners, content preserved below the banner): `REMEDIATION-REPORT-ROUND-4.md`, `REMEDIATION-MANIFEST-ROUND-4.md` (V1), `REMEDIATION-REPORT-ROUND-4-V2.md`, `REMEDIATION-MANIFEST-ROUND-4-V2.md`, `POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` (V2 chain), `REMEDIATION-REPORT-ROUND-4-V3.md`, `REMEDIATION-MANIFEST-ROUND-4-V3.md`, `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md` (V3 chain). Withdrawn V1 `a6f63c56648c867dfab0094a0d792157c32f6d9f`, superseded V2 `d8014644c44c4cf2cb947378c5bf987941a426dc` (attestation `c447f770…`, comment `8109122546`), and evidence-verified V3 `d08b4479cb9e7ff66afe29e217bf502977ec81fb` (attestation `d746925a…`, comment `8109508581`, SHA-256 verification `fddf2e71…`) are historical, not review targets.

---

## 2. Authoritative evidence pins the reviewer should check

| Source | Pin / identity | Evidence class |
|---|---|---|
| `Idevance/infra` | `2f5057a6304d24be6f190429f03da6c644a07299` | SOURCE / TEST / CONFIG |
| `Idevance/ai-pm-frontend` | `0d314bfbf97491f30b6f740fa915785c638d4109` | SOURCE (frontend evidence only) |
| `Idevance/ai-pm` | `05cbe10f7d5f5ba563361345653bb682d8cdc5db` | SOURCE / migrations (tenant model) |
| `Idevance/deploy` | `751a5bfc9d2b7274fd7ddc1b4d21248dd7cc518f` | CONFIG (documented deployment) |
| `Idevance/frontend` | `1943af3de255cc8d052484d6cfa2ec4a38880a7e` | SOURCE (README-only bootstrap) |
| Published `iam-services@1.10.1` (Verdaccio `http://10.1.1.12:14873/iam-services`) | Tarball 17,592 bytes; SHA-1 `25378378547c38ae7c61c560f00e4e72e8dc98bd`; SHA-512 `V/mbUuoMpmfbDG60IWH8fP2TNhBLVs7Neb1opsguoOqtLtx0vVXvyzvCOJ6eXA9+SeH6JrRMSEvRxESUYgtivg==`; registry gitHead `c8299d17b5446c0dda675f5a5e909c4e868589ff` (does not match tarball tree) | ARTIFACT |
| Runtime black-box on `10.1.1.20` | observed 2026-12-27 08:31–08:32 CST (00:31–00:32 UTC), ports 8092/3000; SSH denied; container state UNKNOWN | RUNTIME |

Evidence classes must remain separate; any claim not supported by SOURCE/TEST/CONFIG/ARTIFACT/RUNTIME must stay `UNKNOWN`.

---

## 3. Mandatory checks — prior findings

### 3.1 REV-170-01 — Refresh concurrency & failure recovery protocol
Verify the revised design ≥:
1. Uses real backend S1–S9 non-transactional sequence; does not assume transactional refresh, grace, or idempotency.
2. Individually analyzes all nine required scenarios: two-tab simultaneous refresh; duplicated tab sharing initial `sessionStorage`; Web Locks serializes but cannot sync token; refresh timeout; server consumed old token with response lost; failure after consume; 5xx/network/browser close; Web Locks unavailable; logout concurrent with refresh.
3. States which errors allow retry and which states forbid old refresh token reuse (only validated 200 proceeds; proven pre-dispatch offline exception; post-dispatch ambiguity never retries).
4. States whether cross-tab sharing is allowed (baseline NO) and what would enable it; whether re-login is required (yes after terminal/uncertain); whether backend change is required for expected UX (yes, G-01…G-09 list + consequences table); Web Locks capability boundary explicit (secure context, current HTTP lacks it, no token sync/atomicity/recovery).
5. Does not present "use Web Locks"/"serialize refresh" as the solution; no fabricated safety guarantees.

### 3.2 REV-170-02 — Logout credential lifecycle
Verify:
1. Immediate protected UI hiding and public auth/cache clearing on logout start.
2. Server-revocation temp credentials isolated in private one-shot transaction, not destroyed before use, restricted to logout, never in public state/storage/logs, cleaned in all paths.
3. Explicit refresh↔logout mutual exclusion; in-flight refresh result quarantined, never re-installs session; cross-tab behavior defined.
4. Structured result: 204 confirms active refresh-token row revocation only; Access Token invalidation remains `unconfirmed` even after 204 because only the current JTI blacklist is attempted best-effort and other devices' existing Access JWTs may remain valid until expiry. No generic `revoked` state and no all-device immediate sign-out claim.
5. Regression cases: (a) 204 → `logout_response_204` with row operation `completed`, global credential state `unconfirmed`, current Access JWT invalidation `unconfirmed`, and other-device JWT validity `may_remain_valid_until_expiry`; (b) Redis blacklist write failure swallowed while 204 still returned; (c) other device's existing JWT may pass until natural expiry; (d) lost 204 response → refresh revocation `unconfirmed`; (e) no `perm_epoch` stamp or generation invalidation assumed.
5. Covers access expired, refresh present, refresh failure, logout request failure (401/500/network/timeout), lost response, missing tokens.
6. Discloses G-04 race, lack of logout `perm_epoch` stamp, and backend requirements for immediate all-device Access Token invalidation: reliable user-wide invalidation, generation semantics, Redis-failure behavior, and tests rejecting other devices' existing JWTs.

### 3.3 REV-170-03 — JSON vs Cookie refresh contract separation
Verify:
1. Two independent contracts; no shared ambiguous `refresh(refreshToken)`.
2. JSON contract matches real wire (`{refresh_token}` body, new refresh in response, logout Bearer/204, plain-text errors) and states storage/concurrency risks.
3. Cookie contract is clearly FUTURE / NOT AVAILABLE; JS never touches refresh token; defines `credentials`, CSRF token + Origin/Referer validation, cookie attributes (HttpOnly/Secure/SameSite/Path/Max-Age, rotation/clear), CORS if cross-origin, cookie-authenticated logout, and the server capabilities that must be added.
4. No claim that Cookie Refresh exists today.

### 3.4 REV-170-04 — Forgot / Reset scope
Verify:
1. Distinguishes Reset API existence (source yes; runtime valid-token E2E UNKNOWN) from complete recovery usability.
2. States token acquisition only via Forgot email; mail sending not configured in documented deployment (SMTP unset, public base URL localhost) and runtime env UNKNOWN.
3. States Forgot page NOT safe to launch (enumeration 500/502 vs 204); Reset page independently implementable only disabled/unlinked; allowed statuses before B-04 closes.
4. B-04 closure conditions listed (uniform status/body/timing, SMTP+HTTPS public URL, integration tests, deployment smoke).

---

## 4. Mandatory checks — evidence clarifications

| Item | What reviewer must verify |
|---|---|
| **V-02** | Cookie/CORS/Origin/CSRF absence independently re-checked in IAM + gateway with method (rg search + runtime OPTIONS/cookie-only refresh 422). Runtime evidence not conflated with source. |
| **V-09** | Published package tarball hash/ integrity match; contents enumerated; conflict between SDK non-rotation docs and backend rotation/replay clearly flagged; provenance (`gitHead` mismatch) marked UNKNOWN not VERIFIED; lockfile/private HTTP registry risk recorded. |
| **V-11** | IAM tenant model and ai-pm mapping accurate, including **correction that IAM username is unique per tenant `(tenant_id, username)`** and that V1.0's "globally UNIQUE" was wrong; Product/Project scoping and no tenant switch described. |
| **Runtime vs deployment** | SOURCE/TEST/CONFIG/RUNTIME/UNKNOWN explicitly separated; runtime observations (plain HTTP, no security headers, Vue build served, direct 3000, OPTIONS 405, JSON-only, `?token=`) contrasted with deploy docs; doc discrepancies (`520c7f7` vs `9211a61`; `f7343c5` vs `2f5057a`) and container-level UNKNOWN listed, not smoothed over. |

---

## 5. Document consistency, gates, and boundaries

1. **Consistency:** same fact/decision/risk status across Design V0.6, Matrix V1.3, Register V1.3, Plan V1.3, Mapping V0.8, Brief and both READMEs (use Mapping §7 as checklist, spot-check independently).
2. **UNKNOWN integrity:** no UNKNOWN promoted to VERIFIED; U-01…U-10 remain tracked where relevant.
3. **Gates:** B-01…B-08 all OPEN; none silently closed or downgraded. Check closure criteria and required verification evidence columns exist for each risk.
4. **Owner decisions:** OD-AUTH-01…05 remain PENDING; no option chosen by executor; recommendations clearly labeled candidate only.
5. **Plan boundary:** implementation plan distinguishes current-capable frontend work from backend-dependent items; does not implement Cookie mode, persistent cross-tab, refresh recovery, guaranteed logout, Forgot live; no implementation authorization implied; no SDK runtime dependency on broken 1.10.1 without B-05/B-06; no Vue/Pinia migration; no AI Chat/Streaming/Tool Calling/Human Gate mixed in.
6. **Git scope:** review commit diff against baseline confirms only `result/DEV-TASK-170/` docs changed; no changes to implementation repos, no migration/deploy changes, no implementation branch/PR.

---

## 6. Verdict options and required reviewer output

Reviewer must return exactly one verdict for the target candidate:
- `ACCEPTED` — all REV/V checks satisfied, evidence integrity intact; design may proceed to Owner/implementation authorization gates (gates themselves remain governed separately).
- `ACCEPTED WITH CONDITIONS` — only non-blocking follow-ups; list each with owner/closure evidence.
- `REJECTED — REWORK AND RESUBMIT` — any REV requirement unmet or evidence fabricated/conflated.
- `INCOMPLETE` — evidence insufficient to judge.

Required output structure:
1. Target commit SHA reviewed and reviewer identity/independence statement.
2. Verdict.
3. Findings list: ID, severity, requirement/REV ID, file + section/line, what is wrong/missing, required correction.
4. Per-requirement checklist: REV-170-01 (9 scenarios, retry rules, cross-tab, backend gaps, Web Locks), REV-170-02 (lifecycle/mutex/cases/honesty), REV-170-03 (two contracts/cookie requirements), REV-170-04 (API vs recovery/mail/pages/B-04 status), V-02, V-09, V-11, runtime-vs-deploy, consistency, gate/Owner status — each PASS / FAIL / UNKNOWN with evidence citation.
5. Confirmation that reviewer did not modify code/gates/owner decisions and that findings are independent of executor claims.

Reviewer constraints: read-only with respect to source and gates; do not merge; do not announce acceptance on behalf of Owner; do not authorize implementation; do not close B-01…B-08 (may recommend closure evidence only); if external runtime verification is impossible from reviewer environment, mark those checks `UNKNOWN — reviewer could not independently reproduce` rather than failing the evidence silently, and state impact.

---

## 7. R2-02 — B-03 gate consistency

Verify B-03 remains OPEN and lists all six capabilities: G-01 transactional refresh; G-02 idempotency/grace; G-03 session family; G-04 logout/password-change fencing; G-05 refresh-authenticated logout; G-07 distinct refresh error codes. G-04/G-05/G-07 are mandatory Production Pilot prerequisites regardless of whether the frontend uses one tab or multiple tabs. G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. Confirm identical wording in Design V0.5 §10, Register §2, Mapping §8 and this Brief. No gate may be silently waived or closed.

## 8. R2-03 — Refresh error contract accuracy

Verify service-level IAM refresh errors map to 401, while extraction/malformed JSON/missing fields may be rejected before handler (including 422; wrong content type may be 415). Confirm API Matrix API-02 and React adapter requirements preserve this distinction.

## 9. R3-04 — Single-tab feasibility versus production Pilot authorization

Verify Design V0.5 §10.1, Register V1.2 Round 3, Plan V1.2 §0.1 and Matrix V1.2 §12. The following three categories must have identical meanings throughout the candidate:

### Environment categories and Pilot authorization

These categories are distinct and must not be conflated:

1. **Local development/testing** — mocks or isolated non-production IAM only; synthetic accounts/data only; client state-machine implementation and testing. Passing client tests makes no claim of production safety.
2. **Controlled internal evaluation** — isolated non-production infrastructure; synthetic/non-sensitive accounts; explicit written risk acceptance; named operators, manual monitoring and a documented stop procedure; no production tenant/data and no external users. This is **NOT a production Pilot**.
3. **Production Pilot** — prohibited until **all** of the following are satisfied: G-04 server-side fencing is implemented and independently verified; G-05 refresh-authenticated or equivalent expired-access-safe Logout is implemented and independently verified; G-07 distinct refresh error codes are implemented and independently verified; B-02 and all other applicable security gates are satisfied; and explicit Owner authorization is recorded.

G-04/G-05/G-07 are mandatory Production Pilot prerequisites regardless of whether the frontend uses one tab or multiple tabs. Client mutexes, request ordering, auth epochs, aborts and BroadcastChannel can coordinate client state only; they cannot replace server-side fencing or stop already-dispatched backend work. G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. No gate is waived or closed.

G-04 is the cross-device concurrent Refresh/Logout race. G-05 client sequencing does not solve the server-side race: mutexes/epochs/aborts/broadcasts cannot control already-dispatched backend work. G-07 prevents generic 401 from being treated as a typed retryable failure. These conditions remain mandatory for every Production Pilot and must not be downgraded because the client algorithm is single-tab/memory-only.

## 10. R3-03 — Logout result contract

Confirm fields `iamLogoutResponse`, `refreshRowRevocationOperation`, `globalRefreshCredentialState`, `currentAccessJwtInvalidation`, and `otherDeviceAccessJwtValidity` do not overstate guarantees. HTTP 204 is a received response; the row operation completed; a concurrent Refresh may create a successor; Access JWT invalidation remains unconfirmed; other devices' Access JWTs may remain valid until natural expiry. No field, enum or UI copy may claim global credential/session invalidation.


## 11. Round 4 V4 — provenance, snapshot integrity, terminology, version history and evidence ordering

The withdrawn Round 4 V1 candidate `a6f63c56648c867dfab0094a0d792157c32f6d9f` is **not** a review target: its frozen snapshot still contained the placeholder snapshot values `ROUND4_CANDIDATE_SHA_PENDING_HANDOFF` in the report and manifest, a final status of `ROUND4_CANDIDATE_PENDING_FINAL_SNAPSHOT_VALIDATION`, and its "final" validation existed only in later handoff-child commits outside the snapshot. Its `READY_FOR_INDEPENDENT_REVIEW` declaration is withdrawn.

The Round 4 V2 candidate `d8014644c44c4cf2cb947378c5bf987941a426dc` (attestation child `c447f770f609461b497523755a4de3dae13eca5c`, handoff comment `8109122546`) is likewise **not** a review target: superseded after the evidence-ordering defect — the frozen V2 R4-03 report claimed the Issue #60 handoff "PASS (verified after delivery)" although the handoff comment was published after both the candidate freeze and the attestation. The evidence-verified Round 4 V3 candidate `d08b4479cb9e7ff66afe29e217bf502977ec81fb` (attestation `d746925af5cc25f7ac309fc87b2c635fe9b77f47`, handoff comment `8109508581`, SHA-256 verification `fddf2e716a8dea303a78e1332696d46ea1b7b3e1` — 27/27 PASS) is likewise **not** a review target: superseded as a review target by this V4 design remediation of independent-review findings F-01…F-04. All V1/V2/V3 commits and records remain immutable history.

The sole current review target is the frozen **Round 4 V4 candidate commit** identified in this Brief's header, [REMEDIATION-MANIFEST-ROUND-4-V4.md](REMEDIATION-MANIFEST-ROUND-4-V4.md), [REMEDIATION-REPORT-ROUND-4-V4.md](REMEDIATION-REPORT-ROUND-4-V4.md) and the post-handoff attestation. Do not review the historical V0.5-content candidate `387637bd7a3523fc6aabfd1d707fa16d53efc559`, its ancestor `45f0ff509c692da945561233a5968e575fc99393`, the handoff-only child `99086fede7eb60c95936ef097754864d9cfd683f`, the earlier remediation candidates `90c4fec96478fa9bb07cfe1118ad8889ff54379c` / `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808`, the withdrawn V1 candidate `a6f63c56648c867dfab0094a0d792157c32f6d9f`, the superseded V2 candidate `d8014644c44c4cf2cb947378c5bf987941a426dc`, or the superseded V3 candidate `d08b4479cb9e7ff66afe29e217bf502977ec81fb`.

The historical V0.5 content candidate is `387637bd7a3523fc6aabfd1d707fa16d53efc559`. Commit `45f0ff509c692da945561233a5968e575fc99393` is its ancestor by two commits, not the V0.5 candidate. Commit `99086fede7eb60c95936ef097754864d9cfd683f` is a one-commit child of the V0.5 candidate used for handoff/index pinning. The Round 3 report is preserved as historical evidence; see the separately versioned Round 3 provenance correction.

Verify the V4 design remediation itself:
- **F-01** — Plan V1.3 WP-12 states the three-way distinction (execution prerequisites ≠ evidence produced ≠ B-07 closure evidence); B-07 is nowhere a prerequisite for executing WP-12; Register V1.3 B-07 and Design V0.6 §10 carry the same ordering; B-07 remains OPEN.
- **F-02** — Design V0.6 §4.5 G-01 scopes the transaction to consume+persist commit only; response delivery is explicitly non-transactional with post-commit loss as a delivery ambiguity governed by G-02; Matrix V1.3 §8 carries the same note; no client-side coordination is implied to provide server-side transaction guarantees.
- **F-03** — Design V0.6 §5.3 contains the combined-failure row (in-transaction refresh succeeds, Logout fails/lost → newly issued refresh credential may remain valid server-side) with observable client state, server-side uncertainty, recovery limits and no global-revocation claim; Register V1.3 R-36 tracks it; Plan V1.3 WP-06 lists the required regression tests; Matrix V1.3 §8 notes the logout-relevant consequence.
- **F-04** — Design V0.6 §6.2 replaces the single `revoked` cookie-logout result with the four-fact `CookieLogoutResult` (cookie-clearing response received; refresh-credential revocation confirmed; global refresh credential state confirmed; current Access JWT invalidation confirmed), aligned with the JSON-mode §5.2 model.

Also verify: the corrected evidence-ordering procedure (freeze → snapshot verification → handoff publication → handoff retrieval/verification → post-handoff attestation, with `POST_FREEZE_HANDOFF_VERIFICATION_PENDING` as the candidate-time handoff status); that the manifest is snapshot-consistent with no pending placeholders inside the frozen candidate; Git Blob SHA-1 versus file-content SHA-256 distinction; R4-02 canonical environment definitions with the line-by-line verification matrix; and R4-03 version history plus evidence ordering. The same three environment categories and production prerequisites must appear consistently in Design V0.6, Register V1.3, Plan V1.3, Matrix V1.3, this Brief, Mapping V0.8 and both READMEs.

G-04/G-05/G-07 are mandatory for every Production Pilot regardless of tab mode. G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. No client-side mutex, request ordering, auth epoch, abort or BroadcastChannel substitutes for server-side fencing.

---

## 12. Handoff / status

- Current state: the Round 4 V4 candidate is **frozen** on the review branch with candidate-time status `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`. The Issue #60 handoff comment for this candidate is published only after the frozen snapshot has been verified from Git objects; it is then retrieved and verified, and only afterwards is the post-handoff attestation commit created (a strict descendant of the candidate, modifying no candidate file). The final review-readiness declaration (`READY_FOR_INDEPENDENT_REVIEW`), if all checks pass, is recorded in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` — never inside the frozen snapshot itself, and never before the handoff comment exists and has been verified.
- Design is not accepted and all security/Owner gates remain open.
- No implementation until: review verdict + Owner authorization + gate decisions recorded (at minimum B-03/B-05/B-08 and OD-AUTH-01…05 as scoped; B-01/B-02/B-04/B-06/B-07 as applicable to chosen pilot scope).

**Current status attestation:** B-01…B-08 **OPEN**; OD-AUTH-01…05 **PENDING**; Connected Authentication **BLOCKED**. Reviewer must not close gates or substitute an Owner decision.
