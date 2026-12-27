# DEV-TASK-170 — Round 4 Candidate Manifest

**Snapshot:** `ROUND4_CANDIDATE_SHA_PENDING_HANDOFF`
**Parent:** `612e4f106433671dd51fded9e40f6f7dec8b5dd1`
**Base V0.5 candidate:** `387637bd7a3523fc6aabfd1d707fa16d53efc559`
**Manifest scope:** all changed documentation paths in the Round 4 candidate diff against the historical V0.5 base, excluding this manifest file itself (a manifest cannot contain its own Blob SHA without a self-reference). Every value below was fetched from the exact pre-manifest tree; this manifest update is the final candidate commit and does not change the listed files.

Git Blob SHA-1 is the Git object identifier. File-content SHA-256 is computed over exact UTF-8 file contents. Do not interchange these values.

| Exact repository path | Git Blob SHA-1 | File-content SHA-256 |
|---|---|---|
| `README.md` | `a66fed132872e27501f934fd3b130b9f34b118c4` | `7e0ffe0d4ff41fe8585f8ce7eff5325e596d7ad2d8b61bcdfd07e464016602ac` |
| `result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md` | `7b9965f9a6d97a4d09e2ca558a70e66b78cdb166` | `904cba24dc191f43675d364967ccfec927e109014977353368195236756f53ed` |
| `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` | `1ebefbf457d870bcb4697b7d42b0a605accaf348` | `8fc17e2e866c3c6e084ebefb87fb83d12dbe9f3b4fcf69bdc74d49a5383ec805` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` | `2b883682f5b44609109fada4127f29b79b4ab2cb` | `f92d9b7c4ee6113b7c0dde52873aee330ebd03dd0abc8c9f9e2b03db16cad4b8` |
| `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` | `42664de908612830d472cfaadecb8552d47314e9e` | `fa01e2e7e1a7ae5bb3c341b4486d9a160cd3335150f3df8cec100aec0e3a6db7` |
| `result/DEV-TASK-170/README.md` | `848f2d91a0a3fd2d68baf0f4a6ecedad29ca8e36` | `e5fed517486fbb4064466525ad73b7407dce2f5fc91ebbcafee2617b13760fe5` |
| `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.5.md` | `b4975419bbea14038d34197ed9b26abe2f93f28d` | `32a2cd5064ddc61167faaa8fce44efe2df939c406fe636034ad3f60bc47095be` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3-CORRECTION.md` | `cb81e597147cac7f709388f8203d4f1d1e9d0f51` | `93670ae43fc09b0c4eae2143513966c166aaea9c0f9952cb02be62627ea10d1a` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3.md` | `e0ac67b92626d4528354fb2b7afd48b1074fe435` | `7887e9bd29314e37170e2e2cbff54640157e4a0c75c65a19a9b69f6e3571a04e` |
| `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4.md` | `af4b1f43c9396c571a0621dcdc57cc2ec8ea67b6` | `f01e4c8f6df500c7eebe38769bf223b966caf877179fa9b86edc5f0052260c93` |
| `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` | `be514dbadb92273634f6cc97f5595c159a7ab3eb` | `4069e71f919b7aadf2ea0d3a3009d9475010ceaef6b831524f295d49438c87cf` |

The Round 3 report file appears in the diff because the branch includes the pre-existing handoff/index child `99086...` after the V0.5 candidate. Round 4 did not edit that report; its provenance/hash inconsistency is addressed additively by `REMEDIATION-REPORT-ROUND-3-CORRECTION.md`.

This manifest describes the Round 4 candidate snapshot. The later handoff/index child may update the Brief, Mapping, READMEs and Round 4 report to pin the candidate SHA; those child-commit versions are not silently substituted into this snapshot manifest.
