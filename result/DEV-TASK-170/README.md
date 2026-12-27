# DEV-TASK-170 — Result Archive

**Status:** **READY_FOR_INDEPENDENT_REVIEW** — Round 3 V0.5 is the sole current review candidate; design not accepted; no gate closed, no implementation authorized, no Owner decision made
**Task:** [DEV-TASK-170](../../docs/开发/任务/) · [Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Working branch:** `docs/dev-task-170-auth-session-remediation` (revision) · Previous branch: `docs/dev-task-170-auth-session-design` · **Round 3 base candidate:** `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808`
**Previous rejected candidate / review target:** `9da30898ec9946d84fc336c4f40c6615e099edaf` on `docs/dev-task-170-auth-session-design` (review outcome: REJECTED — REWORK AND RESUBMIT)
**Date:** 2026-12-27

## Scope

Design execution for DEV-TASK-170: authoritative IAM backend evidence verification, Authentication & Session Security Design revision (V0.1 → V0.2 → V0.3 → V0.4 → **V0.5 remediation**), IAM API Contract Evidence Matrix, Security Risks and Decisions Register, React Authentication Implementation Plan, Independent Targeted Review Brief, and this revision's item-by-item Remediation Mapping.

Authorized actions performed in the revision task: read-only inspection of pinned source repositories, published SDK tarball verification, read-only black-box HTTP runtime observation on `10.1.1.20`, and documentation/evidence artifacts in this directory only. Prohibited actions (source changes in `Idevance/frontend`, `Idevance/ai-pm-frontend`, `Idevance/infra`, `Idevance/deploy`; IAM backend/DB/schema/deploy changes; auth implementation branch/PR; merge/publish/deploy; self-approval/gate closure; deciding OD-AUTH-01…05) were not performed.

## Deliverables

| Artifact | Purpose | Status |
|---|---|---|
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md) | Original design candidate (historical baseline) | Historical, unchanged |
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md) | Prior design candidate submitted to first review | Historical, unchanged (rejected candidate `9da30898…`) |
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.3.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.3.md) | Historical remediation candidate | Historical, unchanged |
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.4.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.4.md) | Round 2 candidate | Historical, unchanged |
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md) | Round 3 candidate addressing R3-01…R3-04 | **Current sole review candidate** |
| [IAM-API-CONTRACT-EVIDENCE-MATRIX.md](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) | Verified API/session/security behavior, V-02/V-09/V-11 re-checks, runtime black-box §6, config vs runtime §7, refresh mechanics §8, forgot/reset scope §9, UNKNOWN list §10 | **Delivered — V1.2** |
| [SECURITY-RISKS-AND-DECISIONS-REGISTER.md](SECURITY-RISKS-AND-DECISIONS-REGISTER.md) | Risks with owner/closure condition/verification evidence, gates B-01…B-08 (all OPEN), candidate decisions, Owner decisions OD-AUTH-01…05 (all PENDING) | **Delivered — V1.2** |
| [REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md](REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md) | Post-acceptance React plan split current-capable vs backend-dependent; work packages WP-00…WP-12 | **Delivered — V1.2 (not authorized)** |
| [INDEPENDENT-TARGETED-REVIEW-BRIEF.md](INDEPENDENT-TARGETED-REVIEW-BRIEF.md) | Re-review instructions for V0.5, mandatory R3/REV/V checks, finding format, verdict options | **Delivered — V3.0; current review brief** |
| [REMEDIATION-MAPPING-V0.5.md](REMEDIATION-MAPPING-V0.5.md) | Item-by-item mapping of REV-170-01…04 and R3-01…04, evidence, cross-document consistency matrix, gate/Owner attestations | **Current Mapping V0.5** |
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

**READY_FOR_INDEPENDENT_REVIEW.** Design acceptance is pending. **Connected Authentication remains BLOCKED** by gates B-01…B-08 (all OPEN):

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
- Revision branch: `docs/dev-task-170-auth-session-remediation`
- Round 3 parent/base candidate: `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808`
- **Round 3 candidate documents commit (immutable content target, sole review target): `45f0ff509c692da945561233a5968e575fc99393`**
- Handoff/index commit: child commit pinning the candidate SHA in the Brief, Mapping and READMEs; docs-only metadata update

Current candidate blob manifest at `45f0ff509c692da945561233a5968e575fc99393`:

| Artifact | Blob SHA |
|---|---|
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md | `4bde692bb279d43223441a2b0e50535cfa766bcb` |
| IAM-API-CONTRACT-EVIDENCE-MATRIX.md | `656a4043c83fde17ee06f2f3fc8e8438accbb14f` |
| SECURITY-RISKS-AND-DECISIONS-REGISTER.md | `32ad34e8c6a78d33a2235cf6b5583204d359aab0` |
| REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md | `4aba38a47f8cae3bfacc56d74a915a1053672248` |
| REMEDIATION-MAPPING-V0.5.md | `27192ce83f8ac3770a6292a6557975cae22c2a1a` |
| INDEPENDENT-TARGETED-REVIEW-BRIEF.md | `25d5d059bba3746b036d634c9c8c821d34151533` |
| README.md (task index at candidate commit) | `f449a700b78a0df7768e4eb3251abd6eadf7151b` |
| REMEDIATION-REPORT-ROUND-3.md | `bb991d8c317143aa1f36c44db114abd7dee72ba1` |
| README.md (repository root) | `6d10b4c797dacf4ce24cf1d3530b3340c11fa4ff` |

Historical V0.3 candidate blob manifest at `90c4fec96478fa9bb07cfe1118ad8889ff54379c` is preserved in prior Issue #60 handoff evidence. The candidate content is frozen; corrections belong to a new documented revision, not silent edits.

Reviewer must verify the exact current blob SHAs at the candidate commit and reopen all source pins independently. The candidate commit content is frozen; corrections belong to a new documented revision, not silent edits.

## Verification status

- Verified from SOURCE/TEST/CONFIG: API-01…API-13, V-02 (cookie/CORS/Origin/CSRF absent in IAM+gateway), V-09 (tarball SHA-1/SHA-512 match registry; docs conflict C-01; provenance UNKNOWN), V-11 (IAM tenant model incl. **per-tenant username uniqueness correction**, ai-pm 1:1 `tid` → `core.tenant` UUID mapping, tenant-scoped Product/Project memberships).
- Verified from RUNTIME black-box (separate from CONFIG): plain HTTP nginx 8092 serving Vue/Pinia build with no security headers; gateway 3000 reachable directly; OPTIONS 405 no `Access-Control-*`; refresh JSON-only (`{}` → 422 missing `refresh_token`; cookie ignored); `/iam/users/me` 401 advertises `?token=`; login text/plain → 415.
- Deployment config vs runtime discrepancies recorded (frontend image references `520c7f7` vs `9211a61`; IAM/gateway `f7343c5` vs `2f5057a`); container env/SMTP/public base URL/image digests/exact deployed commits are **UNKNOWN** (SSH to 10.1.1.20 denied).
- Explicitly UNKNOWN: U-01…U-10 in Matrix §10 (container runtime, external ingress/TLS, exact deployed commits, host SMTP/base URL, SDK 1.10.1 build commit, valid-token runtime E2E, Owner decisions, backend future capabilities, React CI registry access, refresh cleanup/limits).
- Owner decisions requested (PENDING): `OD-AUTH-01` (refresh credential storage), `OD-AUTH-02` (logout semantics/unconfirmed wording), `OD-AUTH-03` (single default tenant in V1), `OD-AUTH-04` (V1 exclusions), `OD-AUTH-05` (Forgot page while B-04 OPEN).
- Independent targeted re-review: **requested, not yet performed**. Design executor does not approve this candidate and does not announce ACCEPT / ACCEPT WITH CONDITIONS.

[End of file.]

## Round 3 remediation report

See [REMEDIATION-REPORT-ROUND-3.md](REMEDIATION-REPORT-ROUND-3.md) for the R3-01…R3-04 file/section mapping and validation record.
