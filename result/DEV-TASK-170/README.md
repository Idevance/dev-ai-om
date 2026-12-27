# DEV-TASK-170 — Result Archive

**Status:** In Review — design candidate V0.2 submitted for independent targeted review; **no security gate closed, no implementation authorized**
**Task:** [DEV-TASK-170](../../docs/开发/任务/) · [Issue #60](https://github.com/Idevance/dev-ai-om/issues/60)
**Working branch:** `docs/dev-task-170-auth-session-design` · **Base:** `8ef4fd71e690bb6157f9d3315bb9d76a6260f7b6`
**Date:** 2026-12-27

## Scope

Design execution for DEV-TASK-170: authoritative IAM backend evidence verification, correction of the Authentication & Session Security Design (V0.1 → V0.2), token-storage/refresh/session-lifecycle decisions, React integration planning compatible with the current React App Shell state, and preparation for independent targeted review.

Authorized actions performed: read-only inspection of pinned source repositories and published SDK artifact; documentation/evidence artifacts in this directory only. Prohibited actions (source changes in `Idevance/frontend`, `Idevance/ai-pm-frontend`, `Idevance/infra`, `Idevance/deploy`; auth implementation branch/PR; merge/publish/deploy; self-approval/gate closure) were not performed.

## Deliverables

| Artifact | Purpose | Status | Review target blob |
|---|---|---|---|
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md) | Original design candidate (historical baseline) | Superseded by V0.2 | `2e7896e5dc20ce1053581b0ba9db610117ec155b` |
| [REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md](REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md) | Revised Authentication & Session Security Design based on verified backend evidence | Delivered — V0.2 candidate | `cbaa543ac945a73d967c970d13c53c10eeee2842` |
| [IAM-API-CONTRACT-EVIDENCE-MATRIX.md](IAM-API-CONTRACT-EVIDENCE-MATRIX.md) | Verified API/session/security behavior matrix, conflict register, UNKNOWN list, pinned source index | Delivered — V1.0 | `391c6c5e1c2093ec47300c37392988b1f6ade269` |
| [SECURITY-RISKS-AND-DECISIONS-REGISTER.md](SECURITY-RISKS-AND-DECISIONS-REGISTER.md) | Decisions D-01…D-15, risks R-01…R-27, blocking gates B-01…B-08, Owner decisions OD-AUTH-01…05 | Delivered — V1.0 candidate | `a27fd4cfc9e64c69ab7be070212dc1149abdc469` |
| [REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md](REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md) | Post-acceptance React implementation plan, module layout, contracts, state machine, tests, slices | Delivered — V1.0 (not authorized) | `275b6c176721f00bc37058758bd8d245ace64694` |
| [INDEPENDENT-TARGETED-REVIEW-BRIEF.md](INDEPENDENT-TARGETED-REVIEW-BRIEF.md) | Reviewer instructions, verification tasks, questions, finding format, verdict firewall | Delivered — V1.0; review not yet run | `a361825cefff54ab9e1b0435bea9c754e5c28590` |
| README.md (this file) | Index, provenance and review target pin | Index commit | see below |

## Evidence inputs (source baseline, all re-verifiable)

| Source | Exact revision | Use |
|---|---|---|
| `Idevance/infra` | `2f5057a6304d24be6f190429f03da6c644a07299` | Authoritative IAM/gateway/libs/SDK source (deployed image `iam-service:git-2f5057a` per deploy record) |
| `Idevance/ai-pm-frontend` | `0d314bfbf97491f30b6f740fa915785c638d4109` | Vue reference client evidence only |
| `Idevance/ai-pm` | `05cbe10f7d5f5ba563361345653bb682d8cdc5db` | Tenant mirroring / project tenant scope evidence |
| `Idevance/deploy` | `751a5bfc9d2b7274fd7ddc1b4d21248dd7cc518f` | Documented single-node deployment topology (not live probe) |
| `Idevance/frontend` | `1943af3de255cc8d052484d6cfa2ec4a38880a7e` | React target repo bootstrap (README only) |
| Published SDK | `iam-services@1.10.1` tarball SHA-1 `25378378547c38ae7c61c560f00e4e72e8dc98bd` | Inspected README/types/dist; refresh-rotation doc conflict C-01 |

No runtime/live-probe evidence is claimed (UNKNOWN U-01…U-10 in the Matrix). Building the docs required only read-only clone/inspection in a temporary directory outside the project folders; nothing in the evidence repositories was modified.

## Current gate

**In Review.** Candidate V0.2 and companions are complete for independent review. **Connected Authentication remains BLOCKED** by gates B-01…B-08:

- **B-01** HttpOnly refresh cookie / CSRF / Origin / CORS backend capability or Owner `OD-AUTH-01` interim storage decision
- **B-02** TLS + browser security headers
- **B-03** rotation-aware refresh concurrency protocol acceptance + two-tab proof
- **B-04** Forgot Password enumeration/mail hardening
- **B-05** React App Shell contract + SDK correction/vendoring
- **B-06** Dependency registry integrity/provenance
- **B-07** Staging runtime conformance verification
- **B-08** Owner product-semantics decisions

No gate is closed by this archive. Independent review is requested via the [review brief](INDEPENDENT-TARGETED-REVIEW-BRIEF.md).

## Review target pin

- Repository: `Idevance/dev-ai-om`
- Branch: `docs/dev-task-170-auth-session-design`
- Base commit: `8ef4fd71e690bb6157f9d3315bb9d76a6260f7b6`
- **Candidate documents commit (immutable content target): `9da30898ec9946d84fc336c4f40c6615e099edaf`**
- Handoff index commit: the commit in which this README is added (child of `9da30898…`, docs-only, no content change to candidate documents)

Exact blob SHAs at candidate commit `9da30898ec9946d84fc336c4f40c6615e099edaf`:

| Artifact | Blob SHA |
|---|---|
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md | `cbaa543ac945a73d967c970d13c53c10eeee2842` |
| IAM-API-CONTRACT-EVIDENCE-MATRIX.md | `391c6c5e1c2093ec47300c37392988b1f6ade269` |
| SECURITY-RISKS-AND-DECISIONS-REGISTER.md | `a27fd4cfc9e64c69ab7be070212dc1149abdc469` |
| REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md | `275b6c176721f00bc37058758bd8d245ace64694` |
| INDEPENDENT-TARGETED-REVIEW-BRIEF.md | `a361825cefff54ab9e1b0435bea9c754e5c28590` |
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md (historical) | `2e7896e5dc20ce1053581b0ba9db610117ec155b` |

Reviewer must verify these blobs at the candidate commit and reopen all source pins independently. The candidate commit content is frozen; corrections belong to a new documented revision, not silent edits.

## Verification status

- Verified from source/tests/config: API-01…API-13, SEC-Q01…SEC-Q28 (see Matrix). Test gaps: forgot/reset self-service flows have no automated integration test in the infra snapshot (R-21); logout lacks dedicated HTTP test.
- Explicitly UNKNOWN: live runtime parity, external ingress/headers, host SMTP status, Owner storage acceptance, backend cookie roadmap, React CI registry access, multi-tenant UX requirement, refresh row cleanup/limits, exact logout 401 body (U-01…U-10).
- Owner decisions requested: `OD-AUTH-01` (refresh credential storage), `OD-AUTH-02` (all-device logout semantics), `OD-AUTH-03` (single tenant in V1), `OD-AUTH-04` (V1 exclusions), `OD-AUTH-05` (Forgot Password gate UX).
- Independent targeted review: **requested, not yet performed**. Design executor does not approve this candidate.