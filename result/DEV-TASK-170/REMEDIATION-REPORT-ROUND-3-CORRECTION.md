# DEV-TASK-170 — Round 3 Provenance Correction Addendum

**Type:** Versioned historical correction; does not replace or rewrite `REMEDIATION-REPORT-ROUND-3.md`.
**Historical V0.5 candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559`
**Incorrect predecessor reference:** `45f0ff509c692da945561233a5968e575fc99393`
**Handoff/index child:** `99086fede7eb60c95936ef097754864d9cfd683f`

## 1. Provenance correction

The immutable historical V0.5 candidate is **`387637bd7a3523fc6aabfd1d707fa16d53efc559`**. It is not `45f0ff509c692da945561233a5968e575fc99393`.

GitHub commit comparison establishes:

- `45f0ff509c692da945561233a5968e575fc99393` is an ancestor of `387637bd7a3523fc6aabfd1d707fa16d53efc559`; the latter is **two commits ahead**. The earlier commit is a predecessor, not the V0.5 candidate.
- `99086fede7eb60c95936ef097754864d9cfd683f` is **one commit after** the V0.5 candidate. It is a handoff/index child that pins the candidate in the Brief, Mapping and READMEs. It is not the V0.5 content candidate.
- The handoff child also changed the Round 3 report's target header to `387637...` but retained an integrity paragraph/table originally describing `45f0ff...`. That produced mixed-snapshot provenance. This addendum corrects that interpretation without changing either historical commit or overwriting the Round 3 report.

The Round 3 report remains historical evidence. Its original statements and the later handoff-only metadata correction remain inspectable at their respective immutable commits. The authoritative correction is this addendum and the Round 4 report.

## 2. Historical V0.5 snapshot manifest

Every entry below was fetched at the exact V0.5 candidate commit `387637bd7a3523fc6aabfd1d707fa16d53efc559`. Git Blob SHA-1 is the Git object identifier; file-content SHA-256 is the digest of the exact UTF-8 file bytes. They are different algorithms and different values.

| Exact repository path at V0.5 snapshot | Git Blob SHA-1 | File-content SHA-256 |
|---|---|---|
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` | `b48cf9ba63a5cf436e248c3cda93d2c9052b3795` | `a9d74094802bb3af0c0f01df68acaa0b0ba1c67df1ca9d90f0803ea53bd857e0` |
| `result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md` | `656a4043c83fde17ee06f2f3fc8e8438accbb14f` | `a61666cdf5b48af7b29e665674f16fa4d08d9e65f339aa9f2802ca20e41bf607` |
| `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` | `86e3ea3000711fb18e80f3189984cfbc937a79b2` | `d5dbb2909535b625f490b3fd9f0c15824a391ed9d3f1be274ed581597f65eb1a` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` | `5d1bc02812c80755ed7dc56f593383af00edcf50` | `dae96aeb1daf90dada094e741d0f3191986ab6c813775e6067fc4b8ef051a1c5` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.5.md` | `9c84f35584e01c99714e66dd4b8fcac4e6fac5c1` | `baefa137884cabba70e17326e4ae6e548b800d9591beb6e2af6433a5a26cf106` |
| `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` | `846fbdc63df5e66af0ccb8f74322adc1882fde16` | `824fed96c47ee8e1ad00d08cc1961c2d874fe8110e459c451b294e8aeef034df` |
| `result/DEV-TASK-170/README.md` | `16b27652f77b094bdd684fef7c462477c9782e3a` | `0784ca28a51f9e9d90e459b308ae6e7e542e60e94648e41428d79fc67870bce4` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3.md` | `648bc15ae12bf52c9d9fa92a01ed675a4ba846f2` | `748f26d765fd7a08aa479df721df2f8e1ecbcb5cac419aae3c7dc4c4b2bb714b` |
| `README.md` | `347692d20728fab5cf7d108896261cace771beaf` | `40f5e2ce97fa40a2c48fbf5c4cd4b27da3e3590d5705e021a15dcdc50dfc1cdc` |

All nine values were recomputed/retrieved from the exact `387637...` snapshot. No value from `45f0ff...` or `99086...` is mixed into this table.

## 3. Correction disposition

- [x] Historical V0.5 candidate identified as `387637...`.
- [x] `45f0ff...` classified as its two-commit ancestor, not candidate.
- [x] `99086...` classified as a one-commit handoff/index child, not candidate.
- [x] Exact-snapshot Git Blob SHA-1 values and raw file-content SHA-256 values recorded separately.
- [x] Original Round 3 report and historical commits preserved; correction is additive and versioned.
- [x] Round 4 creates a separate candidate manifest and report; no historical manifest is overwritten.

This addendum corrects provenance only. It does not change design acceptance, security gate status, Owner decisions or implementation authorization.
