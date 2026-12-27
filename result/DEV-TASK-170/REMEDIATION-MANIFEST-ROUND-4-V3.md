# DEV-TASK-170 — Round 4 V3 Candidate Manifest

> **[SUPERSEDED 2026-12-27 — HISTORICAL RECORD]** This manifest describes the **superseded** Round 4 V3 candidate `d08b4479cb9e7ff66afe29e217bf502977ec81fb`. Its 27 hash entries were verified 27/27 against that frozen snapshot by the independent SHA-256 closure (commit `fddf2e716a8dea303a78e1332696d46ea1b7b3e1` on branch `docs/dev-task-170-auth-session-r4-sha256-verification`); the chain is superseded as a review target by the V4 design remediation. Retained as historical evidence; superseded by [REMEDIATION-MANIFEST-ROUND-4-V4.md](REMEDIATION-MANIFEST-ROUND-4-V4.md).

**Candidate branch:** `docs/dev-task-170-auth-session-r4-v3`
**Candidate parent commit:** `c447f770f609461b497523755a4de3dae13eca5c` (tip of the preserved V2 evidence chain on `docs/dev-task-170-auth-session-r4-recandidate`)
**Historical V0.5 content candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559` (predecessor `45f0ff509c692da945561233a5968e575fc99393` is NOT the V0.5 candidate)
**Withdrawn Round 4 V1 candidate:** `a6f63c56648c867dfab0094a0d792157c32f6d9f`
**Superseded Round 4 V2 candidate:** `d8014644c44c4cf2cb947378c5bf987941a426dc` (attestation child `c447f770f609461b497523755a4de3dae13eca5c`, handoff comment `8109122546`)
**Date:** 2026-12-27

## Structural facts (read before interpreting this manifest)

1. **No pending values describing this candidate.** Every hash below was computed from the exact staged repository content frozen by the Round 4 V3 candidate commit (`git hash-object` / `git cat-file blob` over repository blob bytes, independent of working-tree line-ending settings). No pending, placeholder, TBD or speculative value describing this candidate appears anywhere in this manifest or in the candidate evidence set. The one explicitly documented pending status is `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`: the Issue #60 handoff comment for this candidate does not exist at freeze time and is not claimed as published or verified anywhere in the snapshot.
2. **Candidate commit SHA.** A frozen snapshot structurally cannot contain its own commit SHA. The exact Round 4 V3 candidate commit SHA is therefore recorded post-freeze: in the candidate snapshot-verification results (identified in the Issue #60 handoff comment, which is published only after the snapshot is frozen and verified) and in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md` — a separate post-handoff attestation commit created strictly after the handoff comment exists and is retrieved. Neither is part of this snapshot. The branch name and parent commit above are pinned pre-freeze and are verifiable immediately.
3. **No post-handoff attestation inside the candidate.** This candidate does not contain and does not claim to contain `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md`; that file is created only by the later post-handoff commit.
4. **Self-exclusion.** This manifest excludes itself from Section A (a manifest cannot contain its own Blob SHA without self-reference). Its own blob is verifiable from the frozen tree directly.
5. **Ordered verification binding.** After the freeze: (a) the frozen commit is verified directly from Git objects (every Blob SHA-1 and SHA-256 below recomputed) without modifying the candidate; (b) the Issue #60 handoff is published; (c) the actual comment is retrieved and verified; (d) the post-handoff attestation records the ordering audit. If any candidate document required a change after snapshot verification, this candidate would be discarded as a review target and the entire procedure repeated.
6. **Hash semantics.** Git Blob SHA-1 is the Git object identifier of the stored blob. File-content SHA-256 is the digest of the exact stored file bytes. They are different algorithms and different values and must not be interchanged.

## Section A — full review-relevant candidate inventory

Every file of the DEV-TASK-170 document set at the candidate snapshot plus the repository root `README.md`. The candidate commit tree additionally contains the inherited repository baseline outside this scope, unchanged from the parent commit and verifiable by tree comparison.

| Exact repository path | Git Blob SHA-1 | File-content SHA-256 |
|---|---|---|
| `README.md` | `aee5d9e96a63c04e879923a15154d84966692775` | `7bbb8118ff0820f0e2c53db14d130836ce707ce46cac2c37a0705b78f02da3df` |
| `result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md` | `8500cd92ba8406a6e26eab41ed6ac605eb6bd806` | `65c918de36c69cbd3fc674bcfbdc5e1aca4011beac169e952cfda2c1baabbc9f` |
| `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` | `61dd6c49c8395c47309074eab7301cd0a819b733` | `c47540a5d07ee712eec626d9c9ccf3cfd951ec6e526fb8b6a8c5b01781d487b1` |
| `result/DEV-TASK-170/POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` | `3c0a6dc13afe64dfb2868f11477b0a1a9e04717a` | `1a246e306a7c5bfc8ee25787ee90cf14004cab2e7c454eaf84722dbf338628a7` |
| `result/DEV-TASK-170/R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md` | `b125b6a2f5bd59cad15b74450300f4cc2b1489ae` | `26ed70d0a1791e00f7588116b53806193809af348524bc2ad918ca7667e678bb` |
| `result/DEV-TASK-170/R4-03-VERSION-HISTORY-VERIFICATION.md` | `9dee346ff2809c878e72b0a6c9b2d7e132315734` | `2468bedbd1e674643719c862cefff8fa8f8747afd289a628628619c33d558de4` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` | `6ca264c5dcff30db5c74ede66b9280016d7eb6a0` | `79a721e344ab9d6791da5409003c8a975568ff6d36c3fe96a7ee515268bcb9e1` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md` | `2e7896e5dc20ce1053581b0ba9db610117ec155b` | `810907847c62af7af1bccc84fab8ee914246315607e4348d5924450be7e49dbf` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md` | `cbaa543ac945a73d967c970d13c53c10eeee2842` | `a99487333bfcf9c3a0150c31abca71557d72cbdb2f71ddf66042c23d735e7ac2` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.3.md` | `426ce62f5fea2c05844a5f9aa5d9eff53155becf` | `6296959e8c2bf177a9c44a6a8a86376b5fb6ba15a7cf05a8a6ef571c22096efd` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.4.md` | `9289e48b4676354f77c3692e14205b5f46e39631` | `d39b3aadf54b2603d24d526c4591d4fc7bbef348b2cdd9c1f7d1718fa231d4ab` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` | `58acf328e14a61d1c5cc70d81829268944e0dfdb` | `3485bfce3994edf8f863fcbc3bbda18852fa891916a85bb0b2fccb43d02d1ec0` |
| `result/DEV-TASK-170/README.md` | `99077391c8a4170f7c7ceb64f1116a31b31b2de5` | `450271ef7a4207aa4ae66660e466254eeba6202c3f450ca4d9ff9b0cfb058e31` |
| `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V2.md` | `972076de6dde0b2def386694036d77fc9893cc76` | `6069d5e8dc90f5d153befb00a80174964e8cf011cc9c42e66ba8e11e70f9d2f3` |
| `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4.md` | `0b10b7ef21b918fa913a9256080a172ceb7650be` | `3eda9fb203c0d4e61d736f7166ac3e390ca87282dbe3e1cc74ea6b609ad3f23b` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.3.md` | `dc63f614453c498c6b36a6e9ea355656f9c0a7ee` | `fb12d02dd12d3f0302c329c2bf426ba07bb72d8fd81e8f51b2234d9907a0e619` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.4.md` | `ea174fa9a14e8b974c3280583bd47744fe178452` | `44a462f9dc7d4b0ba426d610cc362ecbb9566f5db21c2ed7df31c02c37d55356` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.5.md` | `c6f1427a34c0f4341ac88dc84b1d8e135d1e6933` | `5fdb5655e711f4ba025b12650d48b1581fec6b85a2a929cb39ff65d0431a1b24` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.6.md` | `1c8005f1f4d9c18a0651b21e9a884c67c8692e1b` | `1d42ccda6b69e1705a69069e81cb140fe82b732573ea56a6646c20386734e9ef` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.7.md` | `e3e743f6f211fbfc5ec661273be803585e090e83` | `fb2cb99838504db9179478e603372b12e219e80f4420e49b0124d96ff848f49b` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3-CORRECTION.md` | `cb81e597147cac7f709388f8203d4f1d1e9d0f51` | `93670ae43fc09b0c4eae2143513966c166aaea9c0f9952cb02be62627ea10d1a` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3.md` | `e0ac67b92626d4528354fb2b7afd48b1074fe435` | `7887e9bd29314e37170e2e2cbff54640157e4a0c75c65a19a9b69f6e3571a04e` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V2.md` | `9d21bf36a224fde435c6092fa18aeac0518651d2` | `ccb03ab02623aa858ac24811721cd1df18e33c1391d1122abcdf6fac20f5e47f` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V3.md` | `f25e04c2e5dc2b611b656cdbbe1ce40c837bf05b` | `3750232fde799e78431e5c9b757c5790344df58e63807fa1b903c6be4a8da0f3` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4.md` | `398ef8eb8a2738a7e3a79ce404c4566e26127dfa` | `801a5a2b4883ffdeea05d93ff35d742b41b86e56c9d11488732423d71abfe3a7` |
| `result/DEV-TASK-170/CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md` | `dd015de58a03510ca3e5a50e185561d9f5c8f14e` | `f598f0977ba355868df59129f6ab7c33a78ceda2b4052031f54002473edc9575` |
| `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` | `84530c5ca45c2fd6dc5d9c6dd6e2d4f1be503936` | `6d709d017b64f1d1d61168a07712918288a6327b1fddb31069f272f786645a6e` |

## Section B — exact diff scope of this candidate vs its parent

| Change | Exact repository path |
|---|---|
| M | `README.md` |
| M | `result/DEV-TASK-170/CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md` |
| M | `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` |
| M | `result/DEV-TASK-170/POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` |
| M | `result/DEV-TASK-170/R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md` |
| M | `result/DEV-TASK-170/R4-03-VERSION-HISTORY-VERIFICATION.md` |
| M | `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` |
| M | `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` |
| M | `result/DEV-TASK-170/README.md` |
| M | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V2.md` |
| A | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V3.md` |
| A | `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.7.md` |
| M | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V2.md` |
| A | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V3.md` |
| M | `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` |
| A | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V3.md` — this manifest (untracked at diff time, added by this candidate) |

Historical mappings V0.3–V0.6, the Round 3 report and its correction do not appear in Section B because this candidate does not modify them; they remain byte-identical (see Section A hashes and the R4-03 verification report).
