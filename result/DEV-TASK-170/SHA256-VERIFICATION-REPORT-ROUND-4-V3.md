# DEV-TASK-170 — Independent SHA-256 Verification Report (Round 4 V3 Candidate)

**Document class:** evidence-only independent verification report. Created OUTSIDE the frozen V3 candidate snapshot, on a separate evidence-only branch; it does not modify the candidate, the manifest, the attestation, or any historical evidence.
**Verification timestamp:** 2026-12-27 (performed after the V3 attestation commit `d746925a…`).
**Final result: `27/27 PASS`.**

## 1. Verified identities (read from Git objects)

| Item | Value |
|---|---|
| Candidate commit (exact, detached HEAD during verification) | `d08b4479cb9e7ff66afe29e217bf502977ec81fb` |
| Candidate tree SHA | `1693150c3a0341a875a9499b0ba282dddceb3abe` |
| Manifest path | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V3.md` |
| Manifest blob SHA-1 | `67b8f7d4f890a7f080ab3dbd1e943237bc763eb0` |
| Manifest Section A entries verified | 27 (all rows; Section B diff-scope rows are not hash rows) |
| Branch tip the evidence branch is based on | `d746925af5cc25f7ac309fc87b2c635fe9b77f47` (V3 post-handoff attestation commit — unchanged) |

## 2. Method and reproducibility

**Environment:** Windows 10.0.26300 x64, Git Bash (MSYS); git version 2.56.1.windows.1; GNU coreutils sha256sum 8.32; Windows PowerShell 5.1.26100.10248 (.NET Framework SHA-256 via `Get-FileHash`).

**Hashing convention.** The manifest (Structural fact 6) defines file-content SHA-256 as "the digest of the exact stored file bytes" — i.e. **raw blob bytes**, NOT Git's `blob <size>\0` object-header convention. This was confirmed by a positive control on `README.md`:

- raw-byte digest: `7bbb8118ff0820f0e2c53db14d130836ce707ce46cac2c37a0705b78f02da3df` = manifest expected value ✓
- git-header digest (`sha256("blob 11107\0" + bytes)`): `54d3865b5f324a418dd07247406ed5dfc2deaa162ba9b22d00eab78abb872e64` ≠ manifest value (as expected — the header convention is not what the manifest records)

All 27 files were hashed with the raw-byte convention.

**Procedure (reproducible commands; executed with detached HEAD at the candidate commit, tracked working tree clean):**

1. Detach: `git checkout --detach d08b4479cb9e7ff66afe29e217bf502977ec81fb`; verify `git rev-parse HEAD` = candidate, `git rev-parse HEAD^{tree}` = `1693150c…`.
2. Parse the 27 manifest hash rows from the frozen manifest blob into `path<TAB>expected-blob<TAB>expected-sha256`.
3. Extract exact stored bytes, no normalization: `git cat-file blob d08b4479…:<path> > temp/<path_with_underscores>` (27/27 extracted; byte counts triple-checked: `git cat-file -s <blob>` == `wc -c` of extracted file == .NET `Get-Item` Length — 27/27 equal, proving no truncation, no CRLF conversion, no addition of a trailing newline during extraction).
4. Independent recomputation with TWO unrelated SHA-256 implementations over the same extracted bytes:
   - GNU coreutils: `sha256sum <file>` (8.32)
   - .NET: `Get-FileHash -Algorithm SHA256` (PowerShell 5.1.26100.10248)
5. Reconcile each actual digest against the manifest expected value; additionally re-verify Git blob identity: `git hash-object <extracted file>` == expected blob SHA-1 (27/27 MATCH).

The digest values in the table below were produced directly by the two independent implementations in this run and were NOT copied from the manifest or from any prior report; the expected column is the frozen manifest's value, the actual columns are this run's outputs. The table collapses the two actual columns into the same value per row because GNU and .NET agreed on every file; both were computed for all 27 files before collapsing.

## 3. Per-file verification table (27 files)

| # | Exact repository path | Bytes (git cat-file -s = wc -c = .NET Length) | Expected SHA-256 (manifest) | Actual SHA-256 (GNU coreutils 8.32) | Actual SHA-256 (.NET 5.1 Get-FileHash) | Blob SHA-1 identity | Result |
|---|---|---|---|---|---|---|---|
| 1 | `README.md` | 11107 | `7bbb8118ff0820f0e2c53db14d130836ce707ce46cac2c37a0705b78f02da3df` | `7bbb8118ff0820f0e2c53db14d130836ce707ce46cac2c37a0705b78f02da3df` | `7bbb8118ff0820f0e2c53db14d130836ce707ce46cac2c37a0705b78f02da3df` | `aee5d9e96a63c04e879923a15154d84966692775` MATCH | PASS |
| 2 | `result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md` | 44530 | `65c918de36c69cbd3fc674bcfbdc5e1aca4011beac169e952cfda2c1baabbc9f` | `65c918de36c69cbd3fc674bcfbdc5e1aca4011beac169e952cfda2c1baabbc9f` | `65c918de36c69cbd3fc674bcfbdc5e1aca4011beac169e952cfda2c1baabbc9f` | `8500cd92ba8406a6e26eab41ed6ac605eb6bd806` MATCH | PASS |
| 3 | `result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md` | 23016 | `c47540a5d07ee712eec626d9c9ccf3cfd951ec6e526fb8b6a8c5b01781d487b1` | `c47540a5d07ee712eec626d9c9ccf3cfd951ec6e526fb8b6a8c5b01781d487b1` | `c47540a5d07ee712eec626d9c9ccf3cfd951ec6e526fb8b6a8c5b01781d487b1` | `61dd6c49c8395c47309074eab7301cd0a819b733` MATCH | PASS |
| 4 | `result/DEV-TASK-170/POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md` | 8345 | `1a246e306a7c5bfc8ee25787ee90cf14004cab2e7c454eaf84722dbf338628a7` | `1a246e306a7c5bfc8ee25787ee90cf14004cab2e7c454eaf84722dbf338628a7` | `1a246e306a7c5bfc8ee25787ee90cf14004cab2e7c454eaf84722dbf338628a7` | `3c0a6dc13afe64dfb2868f11477b0a1a9e04717a` MATCH | PASS |
| 5 | `result/DEV-TASK-170/R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md` | 23402 | `26ed70d0a1791e00f7588116b53806193809af348524bc2ad918ca7667e678bb` | `26ed70d0a1791e00f7588116b53806193809af348524bc2ad918ca7667e678bb` | `26ed70d0a1791e00f7588116b53806193809af348524bc2ad918ca7667e678bb` | `b125b6a2f5bd59cad15b74450300f4cc2b1489ae` MATCH | PASS |
| 6 | `result/DEV-TASK-170/R4-03-VERSION-HISTORY-VERIFICATION.md` | 13173 | `2468bedbd1e674643719c862cefff8fa8f8747afd289a628628619c33d558de4` | `2468bedbd1e674643719c862cefff8fa8f8747afd289a628628619c33d558de4` | `2468bedbd1e674643719c862cefff8fa8f8747afd289a628628619c33d558de4` | `9dee346ff2809c878e72b0a6c9b2d7e132315734` MATCH | PASS |
| 7 | `result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md` | 31982 | `79a721e344ab9d6791da5409003c8a975568ff6d36c3fe96a7ee515268bcb9e1` | `79a721e344ab9d6791da5409003c8a975568ff6d36c3fe96a7ee515268bcb9e1` | `79a721e344ab9d6791da5409003c8a975568ff6d36c3fe96a7ee515268bcb9e1` | `6ca264c5dcff30db5c74ede66b9280016d7eb6a0` MATCH | PASS |
| 8 | `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.1.md` | 38395 | `810907847c62af7af1bccc84fab8ee914246315607e4348d5924450be7e49dbf` | `810907847c62af7af1bccc84fab8ee914246315607e4348d5924450be7e49dbf` | `810907847c62af7af1bccc84fab8ee914246315607e4348d5924450be7e49dbf` | `2e7896e5dc20ce1053581b0ba9db610117ec155b` MATCH | PASS |
| 9 | `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.2.md` | 38975 | `a99487333bfcf9c3a0150c31abca71557d72cbdb2f71ddf66042c23d735e7ac2` | `a99487333bfcf9c3a0150c31abca71557d72cbdb2f71ddf66042c23d735e7ac2` | `a99487333bfcf9c3a0150c31abca71557d72cbdb2f71ddf66042c23d735e7ac2` | `cbaa543ac945a73d967c970d13c53c10eeee2842` MATCH | PASS |
| 10 | `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.3.md` | 48729 | `6296959e8c2bf177a9c44a6a8a86376b5fb6ba15a7cf05a8a6ef571c22096efd` | `6296959e8c2bf177a9c44a6a8a86376b5fb6ba15a7cf05a8a6ef571c22096efd` | `6296959e8c2bf177a9c44a6a8a86376b5fb6ba15a7cf05a8a6ef571c22096efd` | `426ce62f5fea2c05844a5f9aa5d9eff53155becf` MATCH | PASS |
| 11 | `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.4.md` | 49760 | `d39b3aadf54b2603d24d526c4591d4fc7bbef348b2cdd9c1f7d1718fa231d4ab` | `d39b3aadf54b2603d24d526c4591d4fc7bbef348b2cdd9c1f7d1718fa231d4ab` | `d39b3aadf54b2603d24d526c4591d4fc7bbef348b2cdd9c1f7d1718fa231d4ab` | `9289e48b4676354f77c3692e14205b5f46e39631` MATCH | PASS |
| 12 | `result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.5.md` | 60208 | `3485bfce3994edf8f863fcbc3bbda18852fa891916a85bb0b2fccb43d02d1ec0` | `3485bfce3994edf8f863fcbc3bbda18852fa891916a85bb0b2fccb43d02d1ec0` | `3485bfce3994edf8f863fcbc3bbda18852fa891916a85bb0b2fccb43d02d1ec0` | `58acf328e14a61d1c5cc70d81829268944e0dfdb` MATCH | PASS |
| 13 | `result/DEV-TASK-170/README.md` | 17527 | `450271ef7a4207aa4ae66660e466254eeba6202c3f450ca4d9ff9b0cfb058e31` | `450271ef7a4207aa4ae66660e466254eeba6202c3f450ca4d9ff9b0cfb058e31` | `450271ef7a4207aa4ae66660e466254eeba6202c3f450ca4d9ff9b0cfb058e31` | `99077391c8a4170f7c7ceb64f1116a31b31b2de5` MATCH | PASS |
| 14 | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V2.md` | 8483 | `6069d5e8dc90f5d153befb00a80174964e8cf011cc9c42e66ba8e11e70f9d2f3` | `6069d5e8dc90f5d153befb00a80174964e8cf011cc9c42e66ba8e11e70f9d2f3` | `6069d5e8dc90f5d153befb00a80174964e8cf011cc9c42e66ba8e11e70f9d2f3` | `972076de6dde0b2def386694036d77fc9893cc76` MATCH | PASS |
| 15 | `result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4.md` | 3894 | `3eda9fb203c0d4e61d736f7166ac3e390ca87282dbe3e1cc74ea6b609ad3f23b` | `3eda9fb203c0d4e61d736f7166ac3e390ca87282dbe3e1cc74ea6b609ad3f23b` | `3eda9fb203c0d4e61d736f7166ac3e390ca87282dbe3e1cc74ea6b609ad3f23b` | `0b10b7ef21b918fa913a9256080a172ceb7650be` MATCH | PASS |
| 16 | `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.3.md` | 20135 | `fb12d02dd12d3f0302c329c2bf426ba07bb72d8fd81e8f51b2234d9907a0e619` | `fb12d02dd12d3f0302c329c2bf426ba07bb72d8fd81e8f51b2234d9907a0e619` | `fb12d02dd12d3f0302c329c2bf426ba07bb72d8fd81e8f51b2234d9907a0e619` | `dc63f614453c498c6b36a6e9ea355656f9c0a7ee` MATCH | PASS |
| 17 | `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.4.md` | 21548 | `44a462f9dc7d4b0ba426d610cc362ecbb9566f5db21c2ed7df31c02c37d55356` | `44a462f9dc7d4b0ba426d610cc362ecbb9566f5db21c2ed7df31c02c37d55356` | `44a462f9dc7d4b0ba426d610cc362ecbb9566f5db21c2ed7df31c02c37d55356` | `ea174fa9a14e8b974c3280583bd47744fe178452` MATCH | PASS |
| 18 | `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.5.md` | 27279 | `5fdb5655e711f4ba025b12650d48b1581fec6b85a2a929cb39ff65d0431a1b24` | `5fdb5655e711f4ba025b12650d48b1581fec6b85a2a929cb39ff65d0431a1b24` | `5fdb5655e711f4ba025b12650d48b1581fec6b85a2a929cb39ff65d0431a1b24` | `c6f1427a34c0f4341ac88dc84b1d8e135d1e6933` MATCH | PASS |
| 19 | `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.6.md` | 33611 | `1d42ccda6b69e1705a69069e81cb140fe82b732573ea56a6646c20386734e9ef` | `1d42ccda6b69e1705a69069e81cb140fe82b732573ea56a6646c20386734e9ef` | `1d42ccda6b69e1705a69069e81cb140fe82b732573ea56a6646c20386734e9ef` | `1c8005f1f4d9c18a0651b21e9a884c67c8692e1b` MATCH | PASS |
| 20 | `result/DEV-TASK-170/REMEDIATION-MAPPING-V0.7.md` | 38008 | `fb2cb99838504db9179478e603372b12e219e80f4420e49b0124d96ff848f49b` | `fb2cb99838504db9179478e603372b12e219e80f4420e49b0124d96ff848f49b` | `fb2cb99838504db9179478e603372b12e219e80f4420e49b0124d96ff848f49b` | `e3e743f6f211fbfc5ec661273be803585e090e83` MATCH | PASS |
| 21 | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3-CORRECTION.md` | 4372 | `93670ae43fc09b0c4eae2143513966c166aaea9c0f9952cb02be62627ea10d1a` | `93670ae43fc09b0c4eae2143513966c166aaea9c0f9952cb02be62627ea10d1a` | `93670ae43fc09b0c4eae2143513966c166aaea9c0f9952cb02be62627ea10d1a` | `cb81e597147cac7f709388f8203d4f1d1e9d0f51` MATCH | PASS |
| 22 | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3.md` | 4537 | `7887e9bd29314e37170e2e2cbff54640157e4a0c75c65a19a9b69f6e3571a04e` | `7887e9bd29314e37170e2e2cbff54640157e4a0c75c65a19a9b69f6e3571a04e` | `7887e9bd29314e37170e2e2cbff54640157e4a0c75c65a19a9b69f6e3571a04e` | `e0ac67b92626d4528354fb2b7afd48b1074fe435` MATCH | PASS |
| 23 | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V2.md` | 11101 | `ccb03ab02623aa858ac24811721cd1df18e33c1391d1122abcdf6fac20f5e47f` | `ccb03ab02623aa858ac24811721cd1df18e33c1391d1122abcdf6fac20f5e47f` | `ccb03ab02623aa858ac24811721cd1df18e33c1391d1122abcdf6fac20f5e47f` | `9d21bf36a224fde435c6092fa18aeac0518651d2` MATCH | PASS |
| 24 | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V3.md` | 11408 | `3750232fde799e78431e5c9b757c5790344df58e63807fa1b903c6be4a8da0f3` | `3750232fde799e78431e5c9b757c5790344df58e63807fa1b903c6be4a8da0f3` | `3750232fde799e78431e5c9b757c5790344df58e63807fa1b903c6be4a8da0f3` | `f25e04c2e5dc2b611b656cdbbe1ce40c837bf05b` MATCH | PASS |
| 25 | `result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4.md` | 8916 | `801a5a2b4883ffdeea05d93ff35d742b41b86e56c9d11488732423d71abfe3a7` | `801a5a2b4883ffdeea05d93ff35d742b41b86e56c9d11488732423d71abfe3a7` | `801a5a2b4883ffdeea05d93ff35d742b41b86e56c9d11488732423d71abfe3a7` | `398ef8eb8a2738a7e3a79ce404c4566e26127dfa` MATCH | PASS |
| 26 | `result/DEV-TASK-170/CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md` | 8308 | `f598f0977ba355868df59129f6ab7c33a78ceda2b4052031f54002473edc9575` | `f598f0977ba355868df59129f6ab7c33a78ceda2b4052031f54002473edc9575` | `f598f0977ba355868df59129f6ab7c33a78ceda2b4052031f54002473edc9575` | `dd015de58a03510ca3e5a50e185561d9f5c8f14e` MATCH | PASS |
| 27 | `result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md` | 38052 | `6d709d017b64f1d1d61168a07712918288a6327b1fddb31069f272f786645a6e` | `6d709d017b64f1d1d61168a07712918288a6327b1fddb31069f272f786645a6e` | `6d709d017b64f1d1d61168a07712918288a6327b1fddb31069f272f786645a6e` | `84530c5ca45c2fd6dc5d9c6dd6e2d4f1be503936` MATCH | PASS |

## 4. Reconciliation and investigation notes

- **Digest reconciliation:** 27/27 expected == actual (GNU) == actual (.NET). No mismatch found.
- **Byte-count:** 27/27 `git cat-file -s` == extracted-file `wc -c` == .NET `(Get-Item).Length`. No size anomaly.
- **Line endings:** hashing used the exact stored blob bytes obtained via `git cat-file blob` (repository storage), never working-tree files; with `core.autocrlf=true` the checkout working tree may carry CRLF, which was deliberately excluded from hashing. No content normalization of any kind was applied to the hashed bytes (triple byte-count equality with `git cat-file -s` proves the extracted bytes are byte-for-byte the stored blob).
- **Encoding ambiguity:** none encountered; all 27 blobs hashed as opaque byte streams.
- **Missing files:** none; all 27 paths resolved in the frozen tree.
- **Tool limitations:** none encountered; two independent implementations produced identical results for every file.
- **Git blob identity:** `git hash-object` over the extracted bytes reproduced the manifest's expected Git Blob SHA-1 for all 27 files (27/27 MATCH), tying the SHA-256 verification to Git's own integrity layer.

## 5. Preservation statement

- The verified work was performed with a **detached HEAD at `d08b4479…`**; the branch refs `docs/dev-task-170-auth-session-r4-v3` (tip `d746925a…`), `docs/dev-task-170-auth-session-r4-recandidate` (tip `c447f770…`) and `docs/dev-task-170-auth-session-remediation` (tip `f45545c5…`) were not checked out, moved, or rewritten during verification.
- This report is committed on a separate evidence-only branch based on `d746925a…`; the commit adding this file touches only this report. The V3 candidate `d08b4479…`, its tree `1693150c…`, the manifest blob `67b8f7d4…`, the attestation `d746925a…`, and all V1/V2 historical evidence remain unchanged.

## 6. Result

**`27/27 PASS`** — every one of the 27 manifest SHA-256 values was independently recomputed from the exact frozen Git blob bytes of candidate `d08b4479cb9e7ff66afe29e217bf502977ec81fb` by two unrelated SHA-256 implementations and matched the manifest. No mismatch, encoding ambiguity, line-ending conversion, missing file, or tool limitation was found.

This closes evidence verification only. It does not constitute independent design acceptance; gate and Owner-decision status is unchanged (B-01…B-08 OPEN; OD-AUTH-01…05 PENDING; Connected Authentication BLOCKED).
