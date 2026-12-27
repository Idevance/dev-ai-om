# DEV-TASK-170 — Remediation Round 3 Report

**Status:** READY_FOR_INDEPENDENT_REVIEW
**Base candidate:** `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808`
**Branch:** `docs/dev-task-170-auth-session-remediation`
**Candidate target:** `387637bd7a3523fc6aabfd1d707fa16d53efc559`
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

Candidate commit: `45f0ff509c692da945561233a5968e575fc99393` (parent/base `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808`). Git compare reports 9 changed Markdown files only: 3 added and 6 modified; 788 insertions / 102 deletions. No application source, tests, schema, dependencies, config or deployment files changed.

### Candidate blob SHA-1 and recomputed SHA-256

| Candidate artifact | Git blob SHA-1 | Recomputed SHA-256 |
|---|---|---|
| REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md | `b48cf9ba63a5cf436e248c3cda93d2c9052b3795` | `a9d74094802bb3af0c0f01df68acaa0b0ba1c67df1ca9d90f0803ea53bd857e0` |
| IAM-API-CONTRACT-EVIDENCE-MATRIX.md | `656a4043c83fde17ee06f2f3fc8e8438accbb14f` | `a61666cdf5b48af7b29e665674f16fa4d08d9e65f339aa9f2802ca20e41bf607` |
| SECURITY-RISKS-AND-DECISIONS-REGISTER.md | `86e3ea3000711fb18e80f3189984cfbc937a79b2` | `d5dbb2909535b625f490b3fd9f0c15824a391ed9d3f1be274ed581597f65eb1a` |
| REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md | `5d1bc02812c80755ed7dc56f593383af00edcf50` | `dae96aeb1daf90dada094e741d0f3191986ab6c813775e6067fc4b8ef051a1c5` |
| REMEDIATION-MAPPING-V0.5.md | `9c84f35584e01c99714e66dd4b8fcac4e6fac5c1` | `baefa137884cabba70e17326e4ae6e548b800d9591beb6e2af6433a5a26cf106` |
| INDEPENDENT-TARGETED-REVIEW-BRIEF.md | `846fbdc63df5e66af0ccb8f74322adc1882fde16` | `824fed96c47ee8e1ad00d08cc1961c2d874fe8110e459c451b294e8aeef034df` |
| README.md (task index) | `16b27652f77b094bdd684fef7c462477c9782e3a` | `0784ca28a51f9e9d90e459b308ae6e7e542e60e94648e41428d79fc67870bce4` |
| REMEDIATION-REPORT-ROUND-3.md | `648bc15ae12bf52c9d9fa92a01ed675a4ba846f2` | `748f26d765fd7a08aa479df721df2f8e1ecbcb5cac419aae3c7dc4c4b2bb714b` |
| README.md (repository root) | `347692d20728fab5cf7d108896261cace771beaf` | `40f5e2ce97fa40a2c48fbf5c4cd4b27da3e3590d5705e021a15dcdc50dfc1cdc` |

The baseline evidence set contains no file-level SHA-256 digest manifest for external evidence payloads. SHA-256 mentions in the source evidence describe token hashing/storage, not file digests. The published SDK tarball is external to this repository and its pre-existing SHA-1/SHA-512 values are retained as historical artifact evidence; no new SHA-256 for that tarball is asserted. All nine text artifacts in the candidate tree were re-hashed from the fetched candidate contents above.
