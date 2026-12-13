# DEV-TASK-053 — Independent Migration Review

- Review date: 2026-12-12
- Reviewer: ChatGPT (independent review pass against GitHub remote state and archived evidence)
- Task: [DEV-TASK-053](../../docs/dev/tasks/DEV-TASK-053-frontend-repository-extraction.md)
- Review scope: repository state, migration boundary, commit-map sampling, workflow suspension, source preservation, validation evidence and reproducibility
- Verdict: **CHANGES_REQUIRED — technical migration is substantially complete, but acceptance evidence has unresolved reproducibility/runtime gaps**
- This review does not authorize merge of PR #59, source cleanup, CI activation, release or deployment.

## 1. Independently verified

1. Idevance/ai-pm-frontend exists, is Private, and has default branch main. Its current main HEAD is 66425e7a0539f6bc637e80b3459ab78af861d821.
2. Idevance/dev-ai-om remote main HEAD is 36ae3273e4ea09ca87b702c58ec763e0b472c501.
3. Source Idevance/ai-pm master remains at d01825638e0f21520191ca31239a2a37263ba281; the source ai-frontend/ directory is still present. The source ai-frontend/package.json remains at blob 29c2acff270fd6717347decb815b9f8865d08784, including its original ../scripts/* references; the source has not been rewritten by the extraction.
4. The destination root contains the frontend workspace and expected top-level assets: package.json, pnpm-lock.yaml, pnpm-workspace.yaml, src/, build/, locales/, public/, types/, e2e/, packages/, scripts/, docker/, Dockerfile, AGENTS.md and README.
5. The destination has .github/workflows-paused/frontend-ci.yml; .github contains no active workflows/ directory. The paused workflow retains [self-hosted, internal-registry] runner labels and excludes fork PR execution. No Frontend CI activation is evidenced or authorized.
6. The destination .npmrc blob is identical to source ai-frontend/.npmrc (08aa97834b1e5e1721414fb9f3079e1c6be7239e). The four current .env.* blobs also match source values. This is not a substitute for the executor's full-history secret scan, but it confirms the current configuration was copied unchanged.
7. The archived commit-map contains 1,999 source rows, 296 non-zero destination mappings, and 296 unique destination SHAs. Three representative mappings were independently fetched from both repositories; author and committer name/email/date matched exactly, and commit subjects matched:
   - e5b5d1b053118037a7eae3ffe0a139ef9b1c3f4d → bf690eef88182a0652c5a582399d5d47aa295ed2
   - 0e6325712e86275e01ec3c1dbb2ee7a054b783c4 → 1fc942d9407112abaa732f2ea949f08f9d380b48
   - 43c83d0771f799df4e433d074bfcb9f5b7f22678 → b060188d3ee6779b9ed2988cc09d42f883f59435
8. PR Idevance/ai-pm#59 is still OPEN and unmerged. It records ADR-IDE-002 and the Owner-directed frontend/backend split.

## 2. Findings requiring remediation or additional evidence

### F-1 — Docker build toolchain is not pinned as documented

- Severity: **P2 — reproducibility**
- Evidence: Dockerfile says the build stage uses Node 24 + pnpm 11, but only runs corepack enable; it does not declare packageManager in package.json or activate a pnpm 11 version explicitly. Corepack therefore does not have a repository-level exact pnpm selection. The paused workflow separately pins pnpm major 11.
- The migration report also says Docker image build was not verified.
- Required: explicitly pin/activate pnpm 11 in the Docker build stage (prefer an exact version aligned with the approved workflow), or add a packageManager field and make the workflow use the same source of truth. Then build the image in a network-enabled environment and record the exact resulting image-build command and outcome.
- Do not enable or dispatch Frontend CI to perform this check.

### F-2 — Successful local checks used a different runtime/package-manager pair

- Severity: **P2 — validation matrix**
- Evidence: destination .nvmrc is v24.16.0; paused workflow selects Node from .nvmrc and pnpm 11. The report records successful install/typecheck/lint/unit/build using Node v26.13.1 and pnpm 12.21.0.
- The package engines permit both, but the recorded green checks do not validate the runtime pair the repository's documented CI workflow will use.
- Required: rerun pnpm install --frozen-lockfile, pnpm typecheck, pnpm lint, pnpm test:unit and pnpm build under Node v24.16.0 and pnpm 11 (or record an explicit approved change to the repository's supported toolchain). Record exact versions and exact destination HEAD. This remains a local check; do not activate CI.

### F-3 — Mock-only E2E smoke suite was available but not attempted

- Severity: **P3 — test coverage evidence**
- Evidence: migration report §7 states default s02-ui mock mode can run locally on :8848, but later states no E2E suite was executed.
- Required: attempt the default playwright.config.ts mock-mode suite in an environment with the configured browser channel available. If Microsoft Edge is unavailable or another environment prerequisite prevents execution, record the precise blocker and command. Backend-dependent suites may remain unverified until a separate backend test environment is available.

### F-4 — Full history verifier is not independently reproducible from the archive

- Severity: **P2 — evidence reproducibility**
- Evidence: evidence/verify-final.py hardcodes C:\projects\tmp-dev-task-053\ai-pm-source and expects local refs src-master, main, and .git/filter-repo/commit-map. The result archive contains the commit-map and verifier, but not the source clone/object database or the reported local backup bundle. The verifier also checks that encountered parent findings are in its documented allowlist but does not assert that all four expected lineage-collapse cases are present as a complete exact set.
- Independent review sampled three mapped commits successfully and counted 296 unique non-zero mappings, but did not reproduce the entire 296-commit graph comparison.
- Required: make the verifier portable (accept source/destination repository paths and the commit-map path as arguments), assert the exact expected set/count of lineage-collapse cases and their expected/actual parent relationships, and rerun it against a fresh source clone at d0182563 plus destination main at 66425e7a. Archive the portable verifier and full output. A source bundle need not be committed if the verification instructions can recreate the required refs from the two remotes.

## 3. Non-blocking observations

- README.md and AGENTS.md retain historical Cognivance wording and README sections that explicitly identify themselves as obsolete. This does not invalidate the extracted code, but should be cleaned in a separate documentation-only follow-up using the current Idevance / AI-PM naming.
- check:prism-tokens full-scan exit 1 is documented as pre-existing and compared against the pre-restructure source worktree. Keep it visible as a known baseline issue; do not silently mark the full-scan check green.
- The API contract boundary is represented correctly: @digua/contracts is generated output, and its README points back to backend-owned contract sources.
- E2E tests requiring backend binaries, QA PostgreSQL, signing keys and internal GitLab remain legitimately environment-dependent. Do not copy those secrets or backend sources into the frontend repository.

## 4. Review disposition

- Repository separation, source preservation, remote target HEAD, paused workflow location and sampled commit metadata: **PASS**.
- Complete 296-commit graph verification: **PARTIAL — executor evidence present; full independent reproduction pending F-4**.
- Local checks: **PARTIAL — green on Node 26 / pnpm 12, required Node 24 / pnpm 11 pair pending F-2**.
- E2E: **PARTIAL — backend suites legitimately blocked; mock smoke suite pending F-3**.
- Docker: **NOT VERIFIED — F-1**.
- ADR governance: PR #59 remains open/unmerged; the architecture reconciliation gate remains pending.
- Overall: **CHANGES_REQUIRED**. Keep DEV-TASK-053 **In Review**. Do not close the Task, delete source files, activate Frontend CI, merge PR #59, publish or deploy until the findings and governance gates are resolved.


## 5. Second-pass review — F-4 reopened

- Review date: 2026-12-12
- Scope: second-round remediation at frontend `main` `ea4939730d84f3423b9d9652210f0b8ba1698d73`, governance/evidence repository `main` `064e0c3db7b4b4b9e8885522a852e07fdece4e07`.
- F-1: **PASS** — independently inspected the three frontend commits and final Dockerfile/package manifest; packageManager pin and workspace-source copy fix are present. Archived Docker build evidence records successful buildx execution with mirror build args and transparently records that the literal local `docker build --pull` attempt was not successful.
- F-2: **PASS** — archived final validation log records Node v24.16.0 + pnpm 11.29.1, with 234 test files and 1439 unit tests passing, plus typecheck/lint/build/install exit 0.
- F-3: **EXECUTION CONFIRMED; TEST COVERAGE NOT PASSED** — Playwright launched, but all 14 cases are skipped by `test.skip(true)` in the spec. Report this as 14 skipped / 0 passed, not as a passing E2E suite.
- F-4: **CHANGES_REQUIRED** — `orig_ancestor(a, b)` called `git merge-base --is-ancestor a b <source_ref>`. Git accepts exactly two commit arguments for `--is-ancestor`; the extra ref causes a fatal exit. The function treated every nonzero result as `False`, hiding the operational error. This invalidates confidence in the source-ancestry predicate and therefore in the archived full parent-graph verdict.
- Correction committed on `fix/dev-task-053-f4-ancestor-check`: a shared predicate now supplies exactly two commit arguments, maps exit 0 to true and exit 1 to false, and reports other exit codes as verifier errors. Synthetic local Git test confirmed the three expected outcomes (ancestor 0, non-ancestor 1, former three-argument form 128).
- **Current verdict: CHANGES_REQUIRED.** The corrected verifier has not yet been run against the two fresh clones. The old `verify-final-output-second-pass.txt` is historical and must not be represented as corrected-verifier evidence. Required next step: fresh-clone RUN1, remediation-HEAD RUN2, negative-control RUN3, archive full output and environment, then independently inspect the new output. Task remains In Review; no source cleanup, CI activation, PR #59 merge, release or deployment.

## 6. r5 re-verification round — 2026-12-13 (evidence-only; PR #32 branch)

- Context: Owner dispatch 2026-12-13 ("DEV-TASK-053 F-4 第三轮验证") directed a further F-4 verification round on the review branch after aligning it with dev-ai-om main `d3a07778`. Section 5 above remains the historical second-pass record: its "corrected verifier has not yet been run" statement was true when written and was subsequently satisfied on main by the r3/r4 rounds, which the archive records as the basis of the 2026-12-12 ACCEPTED/COMPLETED decision. This round adds evidence only; it does not change any task status or acceptance.
- Evidence generations, explicitly distinguished as required by the dispatch:
  1. First/second-round outputs (`verify-final-output.txt`, `verify-final-output-second-pass.txt`) — produced by the defective pre-fix verifier (three-argument `is_ancestor`). Historical only; not valid F-4 evidence.
  2. r3/r4 outputs (`run1/run2/run3-verify-final-r3.txt`, `...-r4.txt`, corrected blob `0913147a`, reinforced blob `27462574`) — the accepted third-round basis; retained unchanged on main.
  3. r5 outputs (`run1/run2/run3-verify-final-r5.txt`, this round) — the archived r4 reinforced verifier re-run against independent fresh network clones, with frontend main now at `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c` (post-acceptance state).
- Verifier used: the r4 reinforced version (git blob `27462574`, LF sha256 `592bf9ee…`), preserving the F-4 correction: two-argument `git merge-base --is-ancestor`, exit 0→True / 1→False, any other exit code → RuntimeError with exit 2, ancestry call statistics, exit-code contract 0/1/2. The branch's older r3 blob was not executed.
- Inputs: 4 independent network clones over SSH (source `ai-pm` master `44bd2be6…` containing pinned baseline `d0182563…`; three separate `ai-pm-frontend` clones, each HEAD `26a0d913…` and each containing migration tip `66425e7a…`). No old working copies, bundles, local history caches or filter-repo state were used.
- Results:
  - **RUN1 → exit 0, ALL CHECKS PASSED** (fresh-clone baseline: source `d0182563` × migration tip `66425e7a`). The verifier printed the remediation-HEAD discrimination line for the clone's current HEAD `26a0d913` and targeted the migration tip for all history assertions. Ancestry statistics matched r4 exactly (destination 26 calls: 12 True / 14 False; source 4 calls: 3 True / 1 False).
  - **RUN2 → exit 0, ALL CHECKS PASSED** (independent fresh clone; `--destination-ref` still the migration tip `66425e7a`; the actually fetched HEAD `26a0d913` was recorded separately and correctly distinguished from the verified migration tip).
  - **RUN3 → exit 1** (negative control, as required): `--destination-ref` deliberately set to the current remediation HEAD `26a0d913`; 9 structured assertion errors, the first stating the baseline mismatch explicitly (`destination migration tip mismatch: 26a0d913… != 66425e7a…`), plus unregistered commits 328≠305, log tip and migration chain mismatches. Exit code 1 (ordinary assertion failure), NOT exit 2 — the expected failure is not a verifier fault.
- Alignment note: PR #32 branch merged main `d3a07778` (merge `24fecf6`) before the runs; conflict resolution took main's authoritative task file, README and the r4 verifier — the branch's F-4 correction is preserved without regression (main's r4 verifier is a strict superset of the branch's r3 fix), and section 5 of this document is retained. After the merge the branch's diff against main is limited to this review-material section plus the r5 evidence artifacts.
- Boundary: no changes to Idevance/ai-pm or Idevance/ai-pm-frontend (read-only clones); Frontend CI not enabled or triggered; PR #59 not merged by this round; PR #32 not merged; DEV-TASK-053 status untouched (remains ACCEPTED/COMPLETED per the archive).
- Environment and exact commands: `evidence/verification-environment-r5.txt`.
