# DEV-TASK-170 — Remediation Round 3 Report

**Status:** READY_FOR_INDEPENDENT_REVIEW
**Base candidate:** `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808`
**Branch:** `docs/dev-task-170-auth-session-remediation`
**Candidate target:** `45f0ff509c692da945561233a5968e575fc99393`
**Boundary:** documentation-only; design not accepted.

## R3-01 — Review Brief candidate and version alignment

- Brief V3.0 §§1, 5, 7–11: exact candidate pin, correct filenames/versions, self-contained consistency checklist.
- Current set: Design V0.5, Matrix V1.2, Register V1.2, Implementation Plan V1.2, Mapping V0.5.
- V0.1–V0.4 Design candidates and Mapping V0.3/V0.4 remain historical.
- Candidate SHA is finalized in the later handoff commit, after candidate creation.

## R3-02 — Mapping and README alignment

- New Mapping V0.5 §§1, 7–11; Mapping V0.4 remains unchanged.
- Task README and root README identify one current candidate and distinguish historical candidates.
- This report records the R3-01…R3-04 file/section mapping.

## R3-03 — Logout result semantics

- Design V0.5 §§5.2–5.5; Register V1.2 Round 3; Plan V1.2 WP-06; Matrix V1.2 §12; Brief V3.0 §11.
- Separates HTTP 204 received, refresh-row operation completed, concurrent Refresh successor uncertainty, current Access JWT invalidation unconfirmed, and other-device Access JWT validity until natural expiry.

## R3-04 — B-03 single-tab Pilot boundary

- Design V0.5 §§4.5, 5.5, 10.1; Register V1.2 §§2 and Round 3; Plan V1.2 §§0, 0.1; Matrix V1.2 §12; Brief V3.0 §10.
- G-04 server-side fencing, G-05 refresh-authenticated/expired-access-safe Logout and G-07 distinct refresh errors remain mandatory for production Pilot.
- Client sequencing cannot resolve server-side concurrency. Local testing, controlled internal evaluation and production Pilot have distinct conditions.

## Governance attestation

- B-01…B-08: OPEN. OD-AUTH-01…OD-AUTH-05: PENDING. Connected Authentication: BLOCKED.
- No React authentication implementation, application code, backend, schema, dependency, config or deployment changes.
- No gate closure, Owner decision, merge, release, deployment or design acceptance.

## Candidate integrity and Git validation

Candidate commit: `45f0ff509c692da945561233a5968e575fc99393` (parent/base `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808`). Git compare reports 9 changed Markdown files only: 3 added and 6 modified; 744 insertions / 82 deletions. No application source, tests, schema, dependencies, config or deployment files changed.

### Candidate blob SHA-1 and recomputed SHA-256

| Candidate artifact | Git blob SHA-1 | Recomputed SHA-256 |
|---|---|---|
| result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md | `4bde692bb279d43223441a2b0e50535cfa766bcb` | `29bac83c569264518322c74785706cc42af9fb46710892f179839852545379d0` |
| result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md | `656a4043c83fde17ee06f2f3fc8e8438accbb14f` | `a61666cdf5b48af7b29e665674f16fa4d08d9e65f339aa9f2802ca20e41bf607` |
| result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md | `32ad34e8c6a78d33a2235cf6b5583204d359aab0` | `0e1a6c87cff859d4a53493a923c85aa249fd99d39c72c3958e56f313fead7ab3` |
| result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md | `4aba38a47f8cae3bfacc56d74a915a1053672248` | `16aac6bd3d57705c66308c6292ab200e95fb784364aaaa8022fe22c8fa6a6c86` |
| result/DEV-TASK-170/REMEDIATION-MAPPING-V0.5.md | `27192ce83f8ac3770a6292a6557975cae22c2a1a` | `76203f57b26219f4edf4d3078242214528966d22881cfa676b905f563107be7b` |
| result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md | `25d5d059bba3746b036d634c9c8c821d34151533` | `ebd3c53ffc6bf7ba564cd4edf5974490328100dbe7b793269694c0586e237c84` |
| result/DEV-TASK-170/README.md | `f449a700b78a0df7768e4eb3251abd6eadf7151b` | `23346b13257fb345aecd9c48d6d94a733ee7df00d6b0f49bfa712c97b50f472f` |
| result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3.md | `bb991d8c317143aa1f36c44db114abd7dee72ba1` | `3ae28de870c23cf91dbda9b67493602054d165c6440a93ecc0fa7152a316defe` |
| README.md | `6d10b4c797dacf4ce24cf1d3530b3340c11fa4ff` | `e3878b4ed9ecf6398c4dffa78b6396a508cf40a425f54b634cc29a2b7fb12056` |

The baseline evidence set contains no file-level SHA-256 digest manifest for external evidence payloads. SHA-256 mentions in the source evidence describe token hashing/storage, not file digests. The published SDK tarball is external to this repository and its pre-existing SHA-1/SHA-512 values are retained as historical artifact evidence; no new SHA-256 for that tarball is asserted. All nine text artifacts in the candidate tree were re-hashed from the fetched candidate contents above.
