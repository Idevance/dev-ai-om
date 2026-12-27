# DEV-TASK-170 — Round 4 Candidate Manifest

**Snapshot:** `ROUND4_CANDIDATE_SHA_PENDING_HANDOFF`
**Parent:** `d15762ede124b1ab23a7d337c5c4a3b7e9276541`
**Base V0.5 candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559`
**Manifest scope:** all changed documentation paths in the Round 4 candidate diff against the historical V0.5 base, excluding this manifest file itself (a manifest cannot contain its own Blob SHA without a self-reference). Every value below was fetched from the exact pre-manifest tree; this manifest update is the final candidate commit and does not change the listed files.

Git Blob SHA-1 is the Git object identifier. File-content SHA-256 is computed over exact UTF-8 file contents. Do not interchange these values.

| Exact repository path | Git Blob SHA-1 | File-content SHA-256 |
|---|---|---|
| `README.md` | `a66fed132872e27501f934fd3b130b9f34b118c4` | `7e0ffe0d4ff41fe8585f8ce7eff5325e596d7ad2d8b61bcdfd07e464016602ac` |
| `result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md` | `7b9965f9a6d97a4d09e2ca558a70e66b78cdb166` | `904cba24dc191f43675d364967ccfec927e109014977353368195236756f53ed` |
| `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` | `f303e36057410cd4b40f0f71992478486ca0d2da` | `6d8f2f9a2461d9a9dc34ba3f25a6e8b17986c94c737ff4e37bd567e169f1cdd8` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` | `2b883682f5b44609109fada4127f29b79b4ab2cb` | `f92d9b7c4ee6113b7c0dde52873aee330ebd03dd0abc8c9f9e2b03db16cad4b8` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` | `69f58f5ccf5c3ff9d0da203330f2bc8b96422799` | `1a08c652ccdd22bcbf7fbf8bfc005cf2fe343d6214f68a23f2bf4c04d7e9eed8` |
| `result/DEV-TASK-170/README.md` | `b50983cfda1dff9e2e7d603ac0a804352b98ff9e` | `08bd25f4c9dccd1b7570649e7d9b0be291803e8b603d5263c7d6081eae53a289` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.5.md` | `be977e2eb3c2a7031c4f0ed23600b6bfee15ec16` | `2105870b8116e8fdc069c3cf149558b8af027211c33a7df7a8ac593604d9b58d` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3-CORRECTION.md` | `cb81e597147cac7f709388f8203d4f1d1e9d0f51` | `93670ae43fc09b0c4eae2143513966c166aaea9c0f9952cb02be62627ea10d1a` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3.md` | `e0ac67b92626d4528354fb2b7afd48b1074fe435` | `7887e9bd29314e37170e2e2cbff54640157e4a0c75c65a19a9b69f6e3571a04e` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4.md` | `ca832c912d104033851e8064bd03cf7b88ca0302` | `71c3a56c36fbb93e7ff88a847a41a564064f084c1e8c49f9f37c5ba080b68f96` |
| `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` | `4e8a3e2049ccb5917df92cfde20e6c79848ba2d2` | `e7eb19145c61a970b9065a1feec1c113fe73853988b58086ad3a25dd1d44bfe2` |

The Round 3 report file appears in the diff because the branch includes the pre-existing handoff/index child `99086...` after the V0.5 candidate. Round 4 did not edit that report; its provenance/hash inconsistency is addressed additively by `REMEDIATION-REPORT-ROUND-3-CORRECTION.md`.

This manifest describes the Round 4 candidate snapshot. The later handoff/index child may update the Brief, Mapping, READMEs and Round 4 report to pin the candidate SHA; those child-commit versions are not silently substituted into this snapshot manifest.
