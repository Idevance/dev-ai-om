# DEV-TASK-170 — Result Archive

**Status:** **FROZEN_CANDIDATE_AWAITING_POST_FREEZE_ATTESTATION** — Round 4 V2 re-candidate frozen; the final review-readiness declaration (if all post-freeze checks pass) is recorded only in the separate `POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` commit and the Issue #60 handoff. V0.5 design not accepted; no gate closed, no implementation authorized, no Owner decision made
**Task:** [DEV-TASK-170](../../docs/开发/任务/) · [Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Review branch:** `docs/dev-task-170-auth-session-r4-recandidate` (parent `f45545c573748e7c58336330254d4ff92c7e40d8` on the historical branch `docs/dev-task-170-auth-session-remediation`; prior branch: `docs/dev-task-170-auth-session-design`) · **Historical V0.5 content candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559` · **Withdrawn Round 4 V1 candidate:** `a6f63c56648c867dfab0094a0d792157c32f6d9f`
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
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md) | V0.5 design successor; Round 4 V2 re-candidate: header status, §0 review/remediation round history, §11 final status | Sole design artifact under Round 4 V2 review |
| [IAM-API-CONTRACT-EVIDENCE-MATRIX.md](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) | Verified API/session/security behavior, V-02/V-09/V-11 re-checks, runtime black-box §6, config vs runtime §7, refresh mechanics §8, forgot/reset scope §9, UNKNOWN list §10 | **Delivered — V1.2** |
| [SECURITY-RISKS-AND-DECISIONS-REGISTER.md](SECURITY-RISKS-AND-DECISIONS-REGISTER.md) | Risks with owner/closure condition/verification evidence, gates B-01…B-08 (all OPEN), candidate decisions, Owner decisions OD-AUTH-01…05 (all PENDING) | **Delivered — V1.2** |
| [REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md](REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md) | Post-acceptance React plan split current-capable vs backend-dependent; work packages WP-00…WP-12 | **Delivered — V1.2 (not authorized)** |
| [INDEPENDENT-TARGETED-REVIEW-BRIEF.md](INDEPENDENT-TARGETED-REVIEW-BRIEF.md) | Re-review instructions for V0.5, mandatory R3/REV/V checks, finding format, verdict options | **Delivered — V3.1; current review brief** |
| [REMEDIATION-MAPPING-V0.6.md](REMEDIATION-MAPPING-V0.6.md) | Item-by-item mapping of REV-170-01…04 and R2/R3/R4 rounds, evidence, cross-document consistency matrix, gate/Owner attestations, Round 4 V2 procedure (§13) | **Current Mapping V0.6** |
| [REMEDIATION-MANIFEST-ROUND-4-V2.md](REMEDIATION-MANIFEST-ROUND-4-V2.md) | Snapshot-consistent candidate inventory: exact paths, Git Blob SHA-1 and file-content SHA-256 per file, no placeholders | **New — Round 4 V2** |
| [REMEDIATION-REPORT-ROUND-4-V2.md](REMEDIATION-REPORT-ROUND-4-V2.md) | R4-01 provenance/integrity report and pre-freeze validation record for the Round 4 V2 candidate | **New — Round 4 V2** |
| [R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md](R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md) | Line-by-line Pilot terminology and G-04/G-05/G-07 verification matrix | **New — Round 4 V2** |
| [R4-03-VERSION-HISTORY-VERIFICATION.md](R4-03-VERSION-HISTORY-VERIFICATION.md) | Cross-document version-history verification report | **New — Round 4 V2** |
| [CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md](CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md) | Link resolution and cross-document consistency report | **New — Round 4 V2** |
| `POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` | Post-freeze verification of the frozen candidate (separate attestation commit; NOT part of the frozen snapshot) | **New — attestation commit** |
| [REMEDIATION-MAPPING-V0.5.md](REMEDIATION-MAPPING-V0.5.md) | Mapping of the withdrawn Round 4 V1 round (REV-170-01…04, R3-01…04) | Historical, unchanged (superseded by V0.6) |
| [REMEDIATION-REPORT-ROUND-4.md](REMEDIATION-REPORT-ROUND-4.md) / [REMEDIATION-MANIFEST-ROUND-4.md](REMEDIATION-MANIFEST-ROUND-4.md) | Round 4 V1 report/manifest of the withdrawn candidate `a6f63c56…` | Historical, retained with withdrawn/superseded banners |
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

**Frozen Round 4 V2 candidate** — final review-readiness declaration only in the `POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` + Issue #60 handoff. Design acceptance is pending. **Connected Authentication remains BLOCKED** by gates B-01…B-08 (all OPEN):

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
- Review branch: `docs/dev-task-170-auth-session-r4-recandidate`
- Candidate parent commit: `f45545c573748e7c58336330254d4ff92c7e40d8` (tip of the historical branch `docs/dev-task-170-auth-session-remediation`)
- **Sole current review target:** the frozen **Round 4 V2 candidate commit** on the review branch. Its exact commit SHA is structurally absent from this snapshot (a frozen snapshot cannot contain its own commit SHA) and is recorded in `POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` and the Issue #60 handoff comment.
- Candidate inventory and per-file Git Blob SHA-1 + file-content SHA-256: [Round 4 V2 manifest](REMEDIATION-MANIFEST-ROUND-4-V2.md). Provenance/integrity report and pre-freeze validation: [Round 4 V2 report](REMEDIATION-REPORT-ROUND-4-V2.md).
- Withdrawn Round 4 V1 candidate: `a6f63c56648c867dfab0094a0d792157c32f6d9f` (parent `d18d7f916359153f7a5481c3771ea9573d6e9f0a`) — NOT a review target; its frozen snapshot contained placeholder snapshot values and a pending-validation final status; see the withdrawn/superseded banners on its [report](REMEDIATION-REPORT-ROUND-4.md) and [manifest](REMEDIATION-MANIFEST-ROUND-4.md).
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
- Independent targeted re-review: **requested once the post-freeze attestation is published**. Design executor does not approve this candidate and does not announce ACCEPT / ACCEPT WITH CONDITIONS.

[End of file.]

## Historical evidence and the withdrawn Round 4 V1 candidate

[REMEDIATION-REPORT-ROUND-3.md](REMEDIATION-REPORT-ROUND-3.md) is retained as historical evidence and is not overwritten. Its provenance/hash inconsistencies are corrected by the versioned [Round 3 provenance correction](REMEDIATION-REPORT-ROUND-3-CORRECTION.md). The Round 4 V1 report/manifest ([REMEDIATION-REPORT-ROUND-4.md](REMEDIATION-REPORT-ROUND-4.md) / [REMEDIATION-MANIFEST-ROUND-4.md](REMEDIATION-MANIFEST-ROUND-4.md)) are retained with explicit withdrawn/superseded banners documenting the placeholder defect of withdrawn candidate `a6f63c56…`; their content below the banners is unchanged from the tip revision of the historical branch. The Round 4 V2 re-candidate documentation set (manifest, report, R4-02 matrix, R4-03 report, link/consistency report) and the separate post-freeze attestation supersede them as the current evidence set.
