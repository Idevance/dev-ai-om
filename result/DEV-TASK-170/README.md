# DEV-TASK-170 — Result Archive

**Status:** **POST_FREEZE_HANDOFF_VERIFICATION_PENDING** — Round 4 V4 design-remediation candidate frozen; the Issue #60 handoff comment for this candidate does not exist at freeze time and is not claimed as published or verified anywhere in this archive. The final review-readiness declaration (if all post-freeze and post-handoff checks pass) is recorded only in the post-handoff attestation `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md`, created after the handoff comment exists and is verified. Design (V0.6) not accepted; no gate closed, no implementation authorized, no Owner decision made
**Task:** [DEV-TASK-170](../../docs/开发/任务/) · [Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Review branch:** `docs/dev-task-170-auth-session-r4-v4` (parent `fddf2e716a8dea303a78e1332696d46ea1b7b3e1` = SHA-256 verification record; parent chain: V3 candidate `d08b4479…` ← V3 attestation `d746925a…` ← V2 chain tip `c447f770…`; earlier branches remain history) · **Historical V0.5 content candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559` · **Withdrawn V1:** `a6f63c56648c867dfab0094a0d792157c32f6d9f` · **Superseded V2:** `d8014644c44c4cf2cb947378c5bf987941a426dc` · **Superseded V3 (evidence-verified):** `d08b4479cb9e7ff66afe29e217bf502977ec81fb` (attestation `d746925a…`, comment `8109508581`, SHA-256 verification `fddf2e71…`)
**First rejected candidate / review target:** `9da30898ec9946d84fc336c4f40c6615e099edaf` on `docs/dev-task-170-auth-session-design` (review outcome: REJECTED — REWORK AND RESUBMIT)
**Date:** 2026-12-27

## Scope

Design execution for DEV-TASK-170: authoritative IAM backend evidence verification, Authentication & Session Security Design revision (V0.1 → V0.2 → V0.3 → V0.4 → **V0.5 design successor + Round 4 documentation remediation**), IAM API Contract Evidence Matrix, Security Risks and Decisions Register, React Authentication Implementation Plan, Independent Targeted Review Brief, and this revision's item-by-item Remediation Mapping.

Authorized actions performed in the revision task: read-only inspection of pinned source repositories, published SDK tarball verification, read-only black-box HTTP runtime observation on `10.1.1.20`, and documentation/evidence artifacts in this directory only. Prohibited actions (source changes in `Idevance/frontend`, `Idevance/ai-pm-frontend`, `Idevance/infra`, `Idevance/deploy`; IAM backend/DB/schema/deploy changes; auth implementation branch/PR; merge/publish/deploy; self-approval/gate closure; deciding OD-AUTH-01…05) were not performed.

## Deliverables

| Artifact | Purpose | Status |
|---|---|---|
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md) | Original design candidate (historical baseline) | Historical, unchanged |
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md) | Prior design candidate submitted to first review | Historical, unchanged (rejected candidate `9da30898…`) |
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.3.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.3.md) | Historical remediation candidate | Historical, unchanged |
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.4.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.4.md) | Round 2 candidate | Historical, unchanged |
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md) | V0.5 design successor (V3-era) | Historical, unchanged (superseded by V0.6) |
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.6.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.6.md) | Current design successor (V4): F-02 G-01 transaction-scope correction (§4.5), F-03 logout combined-failure scenario (§5.3), F-04 Cookie logout four-fact result contract (§6.2), F-01 §10 cross-reference | **Sole design artifact under Round 4 V4 review** |
| [IAM-API-CONTRACT-EVIDENCE-MATRIX.md](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) | Verified API/session/security behavior, V-02/V-09/V-11 re-checks, runtime §6, config vs runtime §7, refresh mechanics §8 (F-02/F-03 notes), reset scope §9, UNKNOWN list §10, S7 V4-chain pin | **Delivered — V1.3** |
| [SECURITY-RISKS-AND-DECISIONS-REGISTER.md](SECURITY-RISKS-AND-DECISIONS-REGISTER.md) | Risks with owner/closure condition/verification evidence (incl. R-36 F-03 orphan-credential), gates B-01…B-08 with F-01 B-07 ordering (all OPEN), candidate decisions, Owner decisions OD-AUTH-01…05 (all PENDING) | **Delivered — V1.3** |
| [REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md](REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md) | Post-acceptance React plan: F-01 WP-12 three-way ordering, F-03 WP-06 regression tests, current-capable vs backend-dependent split, WP-00…WP-12 | **Delivered — V1.3 (not authorized)** |
| [INDEPENDENT-TARGETED-REVIEW-BRIEF.md](INDEPENDENT-TARGETED-REVIEW-BRIEF.md) | Re-review instructions for the V4 candidate: F-01…F-04 verification items, mandatory REV/V/R checks, finding format, verdict options | **Delivered — V3.3; current review brief** |
| [REMEDIATION-MAPPING-V0.8.md](REMEDIATION-MAPPING-V0.8.md) | Item-by-item mapping of REV-170-01…04 and R2/R3/R4 rounds, V2/V3 procedures historical (§§13–14), **V4 F-01…F-04 remediation (§15)** | **Current Mapping V0.8** |
| [REMEDIATION-MANIFEST-ROUND-4-V4.md](REMEDIATION-MANIFEST-ROUND-4-V4.md) | Snapshot-consistent candidate inventory: exact paths, Git Blob SHA-1 and file-content SHA-256 per file, no pending values | **New — Round 4 V4** |
| [REMEDIATION-REPORT-ROUND-4-V4.md](REMEDIATION-REPORT-ROUND-4-V4.md) | R4-01 provenance/integrity report, F-01…F-04 remediation record, candidate-time validation, V3-reuse ledger, V3-residual S7 disclosure | **New — Round 4 V4** |
| [R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md](R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md) | Line-by-line Pilot terminology and G-04/G-05/G-07 verification matrix (regenerated against V4 content) | **New — Round 4 V4** |
| [R4-03-VERSION-HISTORY-VERIFICATION.md](R4-03-VERSION-HISTORY-VERIFICATION.md) | Cross-document version-history + evidence-ordering verification, lineage through V4 (§2.1 V2/V3 defect records) | **New — Round 4 V4** |
| [CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md](CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md) | Link resolution and cross-document consistency report (V4) | **New — Round 4 V4** |
| `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` | Post-handoff verification of the frozen candidate and of the actual published Issue #60 handoff (separate commit created strictly after the handoff; NOT part of the frozen snapshot) | **New — post-handoff attestation commit** |
| [REMEDIATION-MAPPING-V0.5.md](REMEDIATION-MAPPING-V0.5.md) | Mapping of the withdrawn Round 4 V1 round (REV-170-01…04, R3-01…04) | Historical, unchanged (superseded by V0.6→V0.7→V0.8) |
| [REMEDIATION-MAPPING-V0.6.md](REMEDIATION-MAPPING-V0.6.md) / [REMEDIATION-MAPPING-V0.7.md](REMEDIATION-MAPPING-V0.7.md) | Mappings of the superseded Round 4 V2/V3 rounds | Historical, unchanged (superseded by V0.8) |
| [REMEDIATION-REPORT-ROUND-4.md](REMEDIATION-REPORT-ROUND-4.md) / [REMEDIATION-MANIFEST-ROUND-4.md](REMEDIATION-MANIFEST-ROUND-4.md) | Round 4 V1 report/manifest of the withdrawn candidate `a6f63c56…` | Historical, retained with withdrawn/superseded banners |
| [REMEDIATION-REPORT-ROUND-4-V2.md](REMEDIATION-REPORT-ROUND-4-V2.md) / [REMEDIATION-MANIFEST-ROUND-4-V2.md](REMEDIATION-MANIFEST-ROUND-4-V2.md) / `POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` | Round 4 V2 report/manifest/attestation of the superseded candidate `d8014644…` | Historical, retained with superseded banners |
| [REMEDIATION-REPORT-ROUND-4-V3.md](REMEDIATION-REPORT-ROUND-4-V3.md) / [REMEDIATION-MANIFEST-ROUND-4-V3.md](REMEDIATION-MANIFEST-ROUND-4-V3.md) / [POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md](POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md) | Round 4 V3 report/manifest/attestation of the evidence-verified candidate `d08b4479…` | Historical, retained with superseded banners |
| `SHA256-VERIFICATION-REPORT-ROUND-4-V3.md` (on branch `docs/dev-task-170-auth-session-r4-sha256-verification`, commit `fddf2e71…`) | Independent SHA-256 closure: 27/27 PASS, dual-implementation (GNU coreutils + .NET) over the V3 frozen blobs | Historical evidence record, unchanged |
| README.md (this file) | Index, provenance and review target pin | Handoff index commit |

## Evidence inputs (source baseline, all re-verifiable)

| Source | Exact revision / artifact | Use |
|---|---|---|
| `Idevance/infra` | `2f5057a6304d24be6f190429f03da6c644a07299` | Authoritative IAM/gateway/libs/SDK source (SOURCE/TEST/CONFIG) |
| `Idevance/ai-pm-frontend` | `0d314bfbf97491f30b6f740fa915785c638d4109` | Vue reference client evidence only (frontend comments not treated as backend fact) |
| `Idevance/ai-pm` | `05cbe10f7d5f5ba563361345653bb682d8cdc5db` | Tenant model mirroring, Product/Project tenant scope |
| `Idevance/deploy` | `751a5bfc9d2b7274fd7ddc1b4d21248dd7cc518f` | Documented single-node deployment config (CONFIG) |
| `Idevance/frontend` | `1943af3de255cc8d052484d6cfa2ec4a38880a7e` | React target repo bootstrap (README only) |
| Published SDK `iam-services@1.10.1` | Verdaccio `http://10.1.1.12:14873/iam-services`; tarball 17,592 bytes; SHA-1 `25378378547c38ae7c61c560f00e4e72e8dc98bd`; SHA-512 integrity `sha512-V/mbUuoMpmfbDG60IWH8fP2TNhBLVs7Neb1opsguoOqtLtx0vVXvyzvCOJ6eXA9+SeH6JrRMSEvRxESUYgtivg==`; registry `gitHead=c8299d17b5446c0dda675f5a5e909c4e868589ff` (does not match tarball tree) | ARTIFACT verification; refresh-rotation doc conflict C-01; build provenance UNKNOWN |
| Runtime black-box | `10.1.1.20` ports 8092 and 3000, observed 2026-12-27 08:31–08:32 CST (00:31–00:32 UTC), read-only/state-free HTTP probes only | RUNTIME evidence: plain HTTP nginx serving Vue/Pinia build, no security headers, OPTIONS 405/no CORS, JSON-only refresh (cookie ignored), gateway direct :3000, `?token=` advertised. Container-level state UNKNOWN (SSH denied) |

Evidence classes (`SOURCE` / `TEST` / `CONFIG` / `ARTIFACT` / `RUNTIME` / `UNKNOWN`) are kept distinct in the Matrix. Building the docs required only read-only clone/inspection in a temporary directory outside the project folders; nothing in the evidence repositories was modified.

## Current gate

**Frozen Round 4 V4 candidate — POST_FREEZE_HANDOFF_VERIFICATION_PENDING**; final review-readiness declaration only in the post-handoff attestation `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` (created after the Issue #60 handoff exists and is verified). F-01…F-04 design remediation pending independent review. Design acceptance is pending. **Connected Authentication remains BLOCKED** by gates B-01…B-08 (all OPEN):

- **B-01** HttpOnly refresh cookie + CSRF/Origin/CORS backend capability or Owner `OD-AUTH-01` interim storage decision
- **B-02** TLS + security headers + exposure hardening
- **B-03** Refresh concurrency/recovery protocol acceptance and backend gaps G-01…G-07 disposition
- **B-04** Forgot/Reset password recovery hardening (uniform response, SMTP, HTTPS public base URL, integration tests, smoke)
- **B-05** React App Shell contract + IAM adapter/SDK correction
- **B-06** Dependency registry integrity/license/provenance
- **B-07** Runtime conformance verification (container images/env, config vs live)
- **B-08** Owner product/security semantics decisions

Owner decisions `OD-AUTH-01…05` remain **PENDING**; none is decided by the executor. No gate is closed by this archive. Independent targeted re-review is requested via the [review brief](INDEPENDENT-TARGETED-REVIEW-BRIEF.md).

## Review target pin

- Repository: `Idevance/dev-ai-om`
- Review branch: `docs/dev-task-170-auth-session-r4-v4`
- Candidate parent commit: `fddf2e716a8dea303a78e1332696d46ea1b7b3e1` (the independent SHA-256 verification record; parent chain: V3 attestation `d746925a…` ← V3 candidate `d08b4479…` ← V2 chain tip `c447f770…`)
- **Sole current review target:** the frozen **Round 4 V4 candidate commit** on the review branch. Its exact commit SHA is structurally absent from this snapshot (a frozen snapshot cannot contain its own commit SHA) and is recorded post-freeze in the candidate snapshot-verification results (identified in the Issue #60 handoff) and in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` — created strictly after the handoff comment exists and is verified.
- Candidate inventory and per-file Git Blob SHA-1 + file-content SHA-256: [Round 4 V4 manifest](REMEDIATION-MANIFEST-ROUND-4-V4.md). Provenance/integrity report, F-01…F-04 remediation record, candidate-time validation and V3-reuse ledger: [Round 4 V4 report](REMEDIATION-REPORT-ROUND-4-V4.md).
- Withdrawn Round 4 V1 candidate: `a6f63c56648c867dfab0094a0d792157c32f6d9f` (parent `d18d7f916359153f7a5481c3771ea9573d6e9f0a`) — NOT a review target; its frozen snapshot contained placeholder snapshot values and a pending-validation final status; see the withdrawn/superseded banners on its [report](REMEDIATION-REPORT-ROUND-4.md) and [manifest](REMEDIATION-MANIFEST-ROUND-4.md).
- Superseded Round 4 V2 candidate: `d8014644c44c4cf2cb947378c5bf987941a426dc` (attestation child `c447f770f609461b497523755a4de3dae13eca5c`, handoff comment `8109122546`) — NOT a review target; superseded after the evidence-ordering defect (frozen V2 R4-03 report claimed the handoff "PASS (verified after delivery)" although the handoff was published after both the freeze and the attestation). All V2 commits and files preserved; see the superseded banners on the [V2 report](REMEDIATION-REPORT-ROUND-4-V2.md), [V2 manifest](REMEDIATION-MANIFEST-ROUND-4-V2.md) and [V2 attestation](POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md).
- Superseded Round 4 V3 candidate (evidence-verified): `d08b4479cb9e7ff66afe29e217bf502977ec81fb` (post-handoff attestation `d746925af5cc25f7ac309fc87b2c635fe9b77f47`, handoff comment `8109508581`, SHA-256 verification 27/27 at `fddf2e716a8dea303a78e1332696d46ea1b7b3e1`) — NOT a review target; superseded as review target by the V4 design remediation of independent-review findings F-01…F-04. All V3 commits and files preserved; see the superseded banners on the [V3 report](REMEDIATION-REPORT-ROUND-4-V3.md), [V3 manifest](REMEDIATION-MANIFEST-ROUND-4-V3.md) and [V3 attestation](POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md). A V3-era residual staleness (frozen V3 Matrix S7 pin still naming the V2 candidate "current") is corrected in the V4 Matrix S7 and disclosed in the R4-03 report §2.1 and the V4 report §1.
- Historical V0.5 content candidate: `387637bd7a3523fc6aabfd1d707fa16d53efc559`. Predecessor `45f0ff509c692da945561233a5968e575fc99393` is an ancestor two commits before the V0.5 candidate; it is not the V0.5 candidate. Handoff/index child `99086fede7eb60c95936ef097754864d9cfd683f` is one commit after the V0.5 candidate and only pins/repairs handoff metadata; it is not the historical V0.5 content candidate. None of these is a review target.
- The Round 3 report is preserved as historical evidence. Its provenance correction is a separate addendum; historical V0.5 snapshot-specific Git Blob SHA-1 and file-content SHA-256 values are recorded in [Round 3 provenance correction](REMEDIATION-REPORT-ROUND-3-CORRECTION.md).

## B-03 environment and Pilot boundary

- **Local development/testing:** mocks or isolated non-production IAM; synthetic accounts/data only; client state-machine implementation and testing; no claim of production safety.
- **Controlled internal evaluation:** isolated non-production infrastructure; synthetic/non-sensitive accounts; explicit written risk acceptance; named operators, manual monitoring and a documented stop procedure; no production tenant/data or external users. This is **NOT a production Pilot**.
- **Production Pilot:** prohibited until G-04 server-side fencing, G-05 refresh-authenticated or equivalent expired-access-safe Logout, and G-07 distinct refresh error codes are implemented and independently verified; B-02 and all other applicable security gates are satisfied; and explicit Owner authorization is recorded.

G-04/G-05/G-07 are mandatory Production Pilot prerequisites regardless of one-tab or multi-tab frontend mode. G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. Client mutexes, request ordering, auth epochs, aborts and BroadcastChannel do not replace server-side fencing.

## Verification status

- Verified from SOURCE/TEST/CONFIG: API-01…API-13, V-02 (cookie/CORS/Origin/CSRF absent in IAM+gateway), V-09 (tarball SHA-1/SHA-512 match registry; docs conflict C-01; provenance UNKNOWN), V-11 (IAM tenant model incl. **per-tenant username uniqueness correction**, ai-pm 1:1 `tid` → `core.tenant` UUID mapping, tenant-scoped Product/Project memberships).
- Verified from RUNTIME black-box (separate from CONFIG): plain HTTP nginx 8092 serving Vue/Pinia build with no security headers; gateway 3000 reachable directly; OPTIONS 405 no `Access-Control-*`; refresh JSON-only (`{}` → 422 missing `refresh_token`; cookie ignored); `/iam/users/me` 401 advertises `?token=`; login text/plain → 415.
- Deployment config vs runtime discrepancies recorded (frontend image references `520c7f7` vs `9211a61`; IAM/gateway `f7343c5` vs `2f5057a`); container env/SMTP/public base URL/image digests/exact deployed commits are **UNKNOWN** (SSH to 10.1.1.20 denied).
- Explicitly UNKNOWN: U-01…U-10 in Matrix §10 (container runtime, external ingress/TLS, exact deployed commits, host SMTP/base URL, SDK 1.10.1 build commit, valid-token runtime E2E, Owner decisions, backend future capabilities, React CI registry access, refresh cleanup/limits).
- Owner decisions requested (PENDING): `OD-AUTH-01` (refresh credential storage), `OD-AUTH-02` (logout semantics/unconfirmed wording), `OD-AUTH-03` (single default tenant in V1), `OD-AUTH-04` (V1 exclusions), `OD-AUTH-05` (Forgot page while B-04 OPEN).
- Independent targeted re-review: **requested once the post-handoff attestation is published** (i.e., after the Issue #60 handoff comment for this candidate exists and has been retrieved and verified). Design executor does not approve this candidate and does not announce ACCEPT / ACCEPT WITH CONDITIONS.

[End of file.]

## Historical evidence and the withdrawn/superseded Round 4 V1, V2 and V3 candidates

[REMEDIATION-REPORT-ROUND-3.md](REMEDIATION-REPORT-ROUND-3.md) is retained as historical evidence and is not overwritten. Its provenance/hash inconsistencies are corrected by the versioned [Round 3 provenance correction](REMEDIATION-REPORT-ROUND-3-CORRECTION.md). The Round 4 V1 report/manifest are retained with withdrawn/superseded banners documenting the placeholder defect of withdrawn candidate `a6f63c56…`. The V2 documentation set (report/manifest/attestation) is retained with superseded banners documenting the evidence-ordering defect of `d8014644…`. The V3 documentation set ([V3 report](REMEDIATION-REPORT-ROUND-4-V3.md), [V3 manifest](REMEDIATION-MANIFEST-ROUND-4-V3.md), [V3 attestation](POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md)) is retained with superseded banners: the evidence-verified candidate `d08b4479…` (SHA-256 closure 27/27, recorded on branch `docs/dev-task-170-auth-session-r4-sha256-verification` at commit `fddf2e71…`) is superseded as a review target by the V4 design remediation; all V1/V2/V3 commits stay immutable. The Round 4 V4 documentation set (Design V0.6, Matrix V1.3, Register V1.3, Plan V1.3, Brief V3.3, Mapping V0.8, regenerated R4-02 matrix and link report, extended R4-03 report, V4 report, manifest V4) supersedes them as the current evidence set; the post-handoff attestation completes the chain after the Issue #60 handoff exists.
