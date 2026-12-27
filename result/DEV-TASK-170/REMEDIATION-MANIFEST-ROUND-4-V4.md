# DEV-TASK-170 — Round 4 V4 Candidate Manifest

**Candidate branch:** `docs/dev-task-170-auth-session-r4-v4`
**Candidate parent commit:** `fddf2e716a8dea303a78e1332696d46ea1b7b3e1` (the independent SHA-256 verification record; parent chain: V3 attestation `d746925af5cc25f7ac309fc87b2c635fe9b77f47` ← V3 candidate `d08b4479cb9e7ff66afe29e217bf502977ec81fb` ← V2 chain tip `c447f770f609461b497523755a4de3dae13eca5c`)
**Historical V0.5 content candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559` (predecessor `45f0ff509c692da945561233a5968e575fc99393` is NOT the V0.5 candidate)
**Withdrawn V1 candidate:** `a6f63c56648c867dfab0094a0d792157c32f6d9f`
**Superseded V2 candidate:** `d8014644c44c4cf2cb947378c5bf987941a426dc`
**Superseded V3 candidate (evidence-verified):** `d08b4479cb9e7ff66afe29e217bf502977ec81fb`
**Date:** 2026-12-27

## Structural facts (read before interpreting this manifest)

1. **No pending values describing this candidate.** Every hash below was computed from the exact staged repository content frozen by the Round 4 V4 candidate commit (`git hash-object` / `git cat-file blob` over repository blob bytes, independent of working-tree line-ending settings). No pending, placeholder, TBD or speculative value describing this candidate appears anywhere in this manifest or in the candidate evidence set. The one explicitly documented pending status is `POST_FREEZE_HANDOFF_VERIFICATION_PENDING`: the Issue #60 handoff comment for this candidate does not exist at freeze time and is not claimed as published or verified anywhere in the snapshot.
2. **Candidate commit SHA.** A frozen snapshot structurally cannot contain its own commit SHA. The exact Round 4 V4 candidate commit SHA is therefore recorded post-freeze: in the candidate snapshot-verification results (identified in the Issue #60 handoff comment, which is published only after the snapshot is frozen and verified) and in `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md` — a separate post-handoff attestation commit created strictly after the handoff comment exists and is retrieved. Neither is part of this snapshot. The branch name and parent commit above are pinned pre-freeze and are verifiable immediately.
3. **No post-handoff attestation inside the candidate.** This candidate does not contain and does not claim to contain `POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md`; that file is created only by the later post-handoff commit.
4. **Self-exclusion.** This manifest excludes itself from Section A (a manifest cannot contain its own Blob SHA without self-reference). Its own blob is verifiable from the frozen tree directly.
5. **Ordered verification binding.** After the freeze: (a) the frozen commit is verified directly from Git objects (every Blob SHA-1 and SHA-256 below recomputed) without modifying the candidate; (b) the Issue #60 handoff is published; (c) the actual comment is retrieved and verified; (d) the post-handoff attestation records the ordering audit. If any candidate document required a change after snapshot verification, this candidate would be discarded as a review target and the entire procedure repeated.
6. **Hash semantics.** Git Blob SHA-1 is the Git object identifier of the stored blob. File-content SHA-256 is the digest of the exact stored file bytes (raw blob bytes, not the Git `blob <size>` header convention). They are different algorithms and different values and must not be interchanged.

## Section A — full review-relevant candidate inventory

Every file of the DEV-TASK-170 document set at the candidate snapshot plus the repository root `README.md` — 33 rows including the historical `SHA256-VERIFICATION-REPORT-ROUND-4-V3.md` inherited unchanged from the parent commit. The candidate commit tree additionally contains the inherited repository baseline outside this scope, unchanged from the parent commit and verifiable by tree comparison.

| Exact repository path | Git Blob SHA-1 | File-content SHA-256 |
|---|---|---|
| `README.md` | `6d86c302f12e79fe213007becf705e78c536403a` | `c4b64dcd4335b2c6a9af774049cf3777094d2225640735e70399f67e321d06f3` |
| `result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md` | `75dbb8823fe4c578cd44e7b5b6a991617e2b5bf3` | `acb5d579f8c9f061e7c11f8da8e25ce4b2633a4a1f51b0c0aeb2f8c4e936bc18` |
| `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` | `53a258a1178579a21a5e212acab77cc44bdeeead` | `3c0bf1b3af3bdbc7791dcc5b5d9fdb83ed1871940d84349589aed2726d3026ff` |
| `result/DEV-TASK-170/POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` | `3c0a6dc13afe64dfb2868f11477b0a1a9e04717a` | `1a246e306a7c5bfc8ee25787ee90cf14004cab2e7c454eaf84722dbf338628a7` |
| `result/DEV-TASK-170/POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md` | `0f7430a513a574f896547cd559291b00a9050eae` | `aa28d9ce49a652d00f07560fe481792a86535f36f22c62a3b95a01e982116d19` |
| `result/DEV-TASK-170/R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md` | `f2b4dcf93953ab1d1d8fe94dd83eaf1f10e74479` | `2f6e31c6b2bf57ded937215f84b6fb42dc94c998b9651e07b73fd6bfcf4eb24d` |
| `result/DEV-TASK-170/R4-03-VERSION-HISTORY-VERIFICATION.md` | `8e0a3572d351d3fce6957355d1397df07d65b17b` | `36175124c028daf9ff8d7fe1d89a2ccfaa97bf0a8055d15981046df6c48ddaf3` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` | `f26c1b1c2ed18037865b596bda08d3f148b1c3ef` | `d292f9fdba6d1b088fed748124c6b98fa9b86761274ed36a359992f2cfb72806` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md` | `2e7896e5dc20ce1053581b0ba9db610117ec155b` | `810907847c62af7af1bccc84fab8ee914246315607e4348d5924450be7e49dbf` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md` | `cbaa543ac945a73d967c970d13c53c10eeee2842` | `a99487333bfcf9c3a0150c31abca71557d72cbdb2f71ddf66042c23d735e7ac2` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.3.md` | `426ce62f5fea2c05844a5f9aa5d9eff53155becf` | `6296959e8c2bf177a9c44a6a8a86376b5fb6ba15a7cf05a8a6ef571c22096efd` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.4.md` | `9289e48b4676354f77c3692e14205b5f46e39631` | `d39b3aadf54b2603d24d526c4591d4fc7bbef348b2cdd9c1f7d1718fa231d4ab` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` | `58acf328e14a61d1c5cc70d81829268944e0dfdb` | `3485bfce3994edf8f863fcbc3bbda18852fa891916a85bb0b2fccb43d02d1ec0` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.6.md` | `4f56a0466fdbcc721fcd72ca3aa04932d73718ed` | `f9c1780e5b6c714ca055abd3ba597bc48c1eb02ec2036c457cd1237f55892a36` |
| `result/DEV-TASK-170/README.md` | `1890677f6d07446223248011c1c931804abdaab3` | `41253b5f8a6e075790ad1327e6787a400dea6937df7fe9a87341a7741fb7b2d1` |
| `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V2.md` | `972076de6dde0b2def386694036d77fc9893cc76` | `6069d5e8dc90f5d153befb00a80174964e8cf011cc9c42e66ba8e11e70f9d2f3` |
| `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V3.md` | `482cde4b79563ed17bd35a89ad0ddd874a16bd56` | `fd1e05888ddb93f643ff19deb4ce67c9af0a3c51ba072200992b8d8deb7951a7` |
| `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4.md` | `0b10b7ef21b918fa913a9256080a172ceb7650be` | `3eda9fb203c0d4e61d736f7166ac3e390ca87282dbe3e1cc74ea6b609ad3f23b` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.3.md` | `dc63f614453c498c6b36a6e9ea355656f9c0a7ee` | `fb12d02dd12d3f0302c329c2bf426ba07bb72d8fd81e8f51b2234d9907a0e619` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.4.md` | `ea174fa9a14e8b974c3280583bd47744fe178452` | `44a462f9dc7d4b0ba426d610cc362ecbb9566f5db21c2ed7df31c02c37d55356` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.5.md` | `c6f1427a34c0f4341ac88dc84b1d8e135d1e6933` | `5fdb5655e711f4ba025b12650d48b1581fec6b85a2a929cb39ff65d0431a1b24` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.6.md` | `1c8005f1f4d9c18a0651b21e9a884c67c8692e1b` | `1d42ccda6b69e1705a69069e81cb140fe82b732573ea56a6646c20386734e9ef` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.7.md` | `e3e743f6f211fbfc5ec661273be803585e090e83` | `fb2cb99838504db9179478e603372b12e219e80f4420e49b0124d96ff848f49b` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.8.md` | `e4b5342867f01fdbf0791549aa4a5ba5f6e9e9b7` | `bc92b36756cf4496891dc28860193cf9dce509f47b374d424dc1da4594358cb9` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3-CORRECTION.md` | `cb81e597147cac7f709388f8203d4f1d1e9d0f51` | `93670ae43fc09b0c4eae2143513966c166aaea9c0f9952cb02be62627ea10d1a` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3.md` | `e0ac67b92626d4528354fb2b7afd48b1074fe435` | `7887e9bd29314e37170e2e2cbff54640157e4a0c75c65a19a9b69f6e3571a04e` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V2.md` | `9d21bf36a224fde435c6092fa18aeac0518651d2` | `ccb03ab02623aa858ac24811721cd1df18e33c1391d1122abcdf6fac20f5e47f` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V3.md` | `d1f2dd679cee8650237b40823f2120d7964b86a1` | `944259370a565639d01da0f76aac189e88e15d47d97cc9a2ee932f0813a4c47a` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V4.md` | `dd3b3748902d09ae1f07f7b78a97b69061d17fe5` | `a308caea05a75d7d6325dd3b2cf3892bbc49449b68eb45957a055e8255cd5bbf` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4.md` | `398ef8eb8a2738a7e3a79ce404c4566e26127dfa` | `801a5a2b4883ffdeea05d93ff35d742b41b86e56c9d11488732423d71abfe3a7` |
| `result/DEV-TASK-170/CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md` | `c98df96f005f0d89e3e70c75213b50f5540aea37` | `ba6b4291f0d9455d00afafde402fe77e24b95a23557e8e5edc5cc58590056d7a` |
| `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` | `2b8bb5504f2d0a8989fbadb24f320e93997b12ca` | `bf518aba9b0d48e138804aca57590e81d590ef85e41ef5c6015660f7f3ac2d29` |
| `result/DEV-TASK-170/SHA256-VERIFICATION-REPORT-ROUND-4-V3.md` | `ff2f0c046d121eeffef9f9effaaf755a29e84e26` | `1c79a0c2dfdd3c2de58b370be660ad28415b1ef7abe84abd855ae43075e891ea` |

## Section B — exact diff scope of this candidate vs its parent

| Change | Exact repository path |
|---|---|
| M | `README.md` |
| M | `result/DEV-TASK-170/CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md` |
| M | `result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md` |
| M | `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` |
| M | `result/DEV-TASK-170/POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md` |
| M | `result/DEV-TASK-170/R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md` |
| M | `result/DEV-TASK-170/R4-03-VERSION-HISTORY-VERIFICATION.md` |
| M | `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` |
| A | `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.6.md` |
| M | `result/DEV-TASK-170/README.md` |
| M | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V3.md` |
| A | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V4.md` |
| A | `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.8.md` |
| M | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V3.md` |
| A | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V4.md` |
| M | `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` |
| A | `result/DEV-TASK-170/CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md` — regenerated V4 revision (path existed before) |
| A | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V4.md` — this manifest (untracked at diff time, added by this candidate) |

Historical mappings V0.3–V0.7, the design files V0.1–V0.5, the Round 3 report and its correction, and the SHA-256 verification report do not appear in Section B because this candidate does not modify them; they remain byte-identical (see Section A hashes and the R4-03 verification report).
