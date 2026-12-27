# DEV-TASK-170 — Round 4 V2 Candidate Manifest

> **[SUPERSEDED 2026-12-27 — HISTORICAL RECORD]** This manifest describes the **superseded** Round 4 V2 candidate `d8014644c44c4cf2cb947378c5bf987941a426dc`. Its 23 hash entries were verified 23/23 against that frozen snapshot (see the V2 attestation); the chain was superseded by the V3 re-candidate after the evidence-ordering defect. Retained as historical evidence; superseded by [REMEDIATION-MANIFEST-ROUND-4-V3.md](REMEDIATION-MANIFEST-ROUND-4-V3.md).

**Candidate branch:** `docs/dev-task-170-auth-session-r4-recandidate`
**Candidate parent commit:** `f45545c573748e7c58336330254d4ff92c7e40d8` (tip of the historical branch `docs/dev-task-170-auth-session-remediation`)
**Historical V0.5 content candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559` (predecessor `45f0ff509c692da945561233a5968e575fc99393` is NOT the V0.5 candidate)
**Withdrawn Round 4 V1 candidate:** `a6f63c56648c867dfab0094a0d792157c32f6d9f`
**Date:** 2026-12-27

## Structural facts (read before interpreting this manifest)

1. **No pending values.** Every hash below was computed from the exact staged repository content frozen by the Round 4 V2 candidate commit (`git hash-object` / `git cat-file blob` over repository blob bytes, independent of working-tree line-ending settings). No pending, placeholder, TBD or speculative value describing this candidate appears anywhere in this manifest or in the candidate evidence set.
2. **Candidate commit SHA.** A frozen snapshot structurally cannot contain its own commit SHA. The exact Round 4 V2 candidate commit SHA is therefore recorded **only** in `POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` — a separate, clearly identified post-freeze attestation commit that is NOT part of this snapshot — and in the Issue #60 handoff comment. The branch name and parent commit above are pinned pre-freeze and are verifiable immediately.
3. **Self-exclusion.** This manifest excludes itself from Section A (a manifest cannot contain its own Blob SHA without self-reference). Its own blob is verifiable from the frozen tree directly.
4. **Attestation binding.** Stage B verification reads this exact frozen commit from the Git object database, recomputes every Blob SHA-1 and file-content SHA-256 below, and records the comparison results in the attestation. If any candidate document required a change after snapshot verification, this candidate would be discarded as a review target and the entire procedure repeated.
5. **Hash semantics.** Git Blob SHA-1 is the Git object identifier of the stored blob. File-content SHA-256 is the digest of the exact stored file bytes. They are different algorithms and different values and must not be interchanged.

## Section A — full review-relevant candidate inventory

Every file of the DEV-TASK-170 document set at the candidate snapshot plus the repository root `README.md`. The candidate commit tree additionally contains the inherited repository baseline outside this scope, unchanged from the parent commit and verifiable by tree comparison.

| Exact repository path | Git Blob SHA-1 | File-content SHA-256 |
|---|---|---|
| `README.md` | `b818e261ee596aba134659b9841ddd94e17f63a8` | `b705699a6ea468b5858f4e335550999e61ea0b528ac996ea16b9ffdced8090c5` |
| `result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md` | `8500cd92ba8406a6e26eab41ed6ac605eb6bd806` | `65c918de36c69cbd3fc674bcfbdc5e1aca4011beac169e952cfda2c1baabbc9f` |
| `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` | `6e744e34e36f860bed83bf08a4112eae0c08cc11` | `71aa2ec15fc0044841edd76bf955cf05ec7753b36df3d7752c9b7ffc2312099f` |
| `result/DEV-TASK-170/R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md` | `56f84328254a083c967ff9d2e3d7edfd10d8a29d` | `e330f22f37e46aa6cd6bcb86f726103390d6860eb806a01e73e35501b5aadd4e` |
| `result/DEV-TASK-170/R4-03-VERSION-HISTORY-VERIFICATION.md` | `f6076b26a3496bb14ff4451435e6fe28f855b322` | `8cef4ca805898161134690f19f4451f3923f80414c85464eed0e13fa087839f5` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` | `48ef88081e776c779dc752e12b73ae19de8dec6b` | `64abdf7c4a66ca97317ae3ea65f44e8ea4cd386de5a8bb0a6a89b558b6557b36` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md` | `2e7896e5dc20ce1053581b0ba9db610117ec155b` | `810907847c62af7af1bccc84fab8ee914246315607e4348d5924450be7e49dbf` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md` | `cbaa543ac945a73d967c970d13c53c10eeee2842` | `a99487333bfcf9c3a0150c31abca71557d72cbdb2f71ddf66042c23d735e7ac2` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.3.md` | `426ce62f5fea2c05844a5f9aa5d9eff53155becf` | `6296959e8c2bf177a9c44a6a8a86376b5fb6ba15a7cf05a8a6ef571c22096efd` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.4.md` | `9289e48b4676354f77c3692e14205b5f46e39631` | `d39b3aadf54b2603d24d526c4591d4fc7bbef348b2cdd9c1f7d1718fa231d4ab` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` | `7db24a3ca67f8bc7cd9d4d1b4f68305092596a66` | `199e31a7fa7a31046ff126bb488e3e45c96660d4f82207bccbeec7cfa5c2fd19` |
| `result/DEV-TASK-170/README.md` | `67de695dab65c6ac0fba6c1edf2bed7c47e9e84e` | `200b2475d9b122a4caea939368449d0d135629fb6690a3c10b315459beddc407` |
| `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4.md` | `0b10b7ef21b918fa913a9256080a172ceb7650be` | `3eda9fb203c0d4e61d736f7166ac3e390ca87282dbe3e1cc74ea6b609ad3f23b` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.3.md` | `dc63f614453c498c6b36a6e9ea355656f9c0a7ee` | `fb12d02dd12d3f0302c329c2bf426ba07bb72d8fd81e8f51b2234d9907a0e619` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.4.md` | `ea174fa9a14e8b974c3280583bd47744fe178452` | `44a462f9dc7d4b0ba426d610cc362ecbb9566f5db21c2ed7df31c02c37d55356` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.5.md` | `c6f1427a34c0f4341ac88dc84b1d8e135d1e6933` | `5fdb5655e711f4ba025b12650d48b1581fec6b85a2a929cb39ff65d0431a1b24` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.6.md` | `1c8005f1f4d9c18a0651b21e9a884c67c8692e1b` | `1d42ccda6b69e1705a69069e81cb140fe82b732573ea56a6646c20386734e9ef` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3-CORRECTION.md` | `cb81e597147cac7f709388f8203d4f1d1e9d0f51` | `93670ae43fc09b0c4eae2143513966c166aaea9c0f9952cb02be62627ea10d1a` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3.md` | `e0ac67b92626d4528354fb2b7afd48b1074fe435` | `7887e9bd29314e37170e2e2cbff54640157e4a0c75c65a19a9b69f6e3571a04e` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V2.md` | `05ad988220e27d1e59ba9951d2f6c9c17a396d19` | `1c77b702ee44e81c36d984ae392c699c8c62157dfae4c7680f098b09cd58b209` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4.md` | `398ef8eb8a2738a7e3a79ce404c4566e26127dfa` | `801a5a2b4883ffdeea05d93ff35d742b41b86e56c9d11488732423d71abfe3a7` |
| `result/DEV-TASK-170/CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md` | `dd826408b0c7ab36f93241b87926c1c78a836973` | `0a1aac830e238e11e9fd85d6af1220154234b7d9c27a20c8ffc08b00fc7fa5af` |
| `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` | `fcefad4be6fdb2d4bbe0bcc9adffdfda8ace8800` | `3ca098915498997dd1a17daa828644439246e42af90b2cc9cccab1096c055545` |

## Section B — exact diff scope of this candidate vs its parent

| Change | Exact repository path |
|---|---|
| M | `README.md` |
| A | `result/DEV-TASK-170/CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md` |
| M | `result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md` |
| M | `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` |
| A | `result/DEV-TASK-170/R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md` |
| A | `result/DEV-TASK-170/R4-03-VERSION-HISTORY-VERIFICATION.md` |
| M | `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` |
| M | `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` |
| M | `result/DEV-TASK-170/README.md` |
| M | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4.md` |
| A | `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.6.md` |
| A | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V2.md` |
| M | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4.md` |
| M | `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` |
| A | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V2.md` |

The Round 3 report path and historical mappings do not appear in Section B because this candidate does not modify them; they remain byte-identical to the parent commit (see Section A hashes and the R4-03 verification report).
