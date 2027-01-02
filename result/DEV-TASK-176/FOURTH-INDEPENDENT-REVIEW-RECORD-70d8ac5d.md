# DEV-TASK-176 × DEV-TASK-187 — Fourth Independent Review

- Review date: 2027-01-02
- Implementation repository: `Idevance/ai-pm`
- Repair branch: `fix/dev-task-176-187-independent-review-remediation`
- Target commit: `70d8ac5d7a026acf658d8cd7e453d6930f0ae996`
- Previous reviewed commit: `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75`
- Review result: **P2-03 CLOSED — OWNER DECISION REQUIRED BEFORE MERGE**
- Scope: read-only independent review of the fourth P2-03 remediation, exact target commit.

## 1. Executive conclusion

The fourth remediation closes the remaining P2-03 provider-revision gap identified in the third review.

The KB document read path now normalizes provider-supplied `revision` at the application boundary to `MAX_REVISION_CHARS = 64`, before constructing the `ReadOutcome`. Truncation is disclosed through the existing `truncated` flag. The common finalizer additionally applies a bounded cascade over `reason`, `revision`, and `commit_sha` after dropping an oversized `result`.

The review confirmed:
- all Outcome paths in `execute_context_reads` pass through `finalize_read_outcome` before entering the outcomes collection and Manifest;
- the only `ReadOutcome.revision` assignment sourced from Cognition provider data is the KB document read path, now bounded before `finish`;
- `commit_sha` values in the code-read path originate from local `git rev-parse --verify ...^{commit}`, and are additionally covered by the finalizer cascade;
- the mandatory-envelope regression uses the new 64-character revision ceiling and 40-character commit SHA, and asserts the serialized envelope remains below the 512-character minimum budget;
- the new oversized ASCII and Unicode provider-revision tests are present and passed in exact-HEAD CI.

No new P1/P2 correctness finding was identified in the reviewed two-file diff. P2-03 is **CLOSED**.

This is not an unconditional merge approval for the entire integration stack: the previously recorded P2-05 dedicated failure-injection coverage gap and P3-02/P3-03 observations remain separate owner-level items. No merge or master change was performed.

## 2. Commit identity and scope

Compare:
`aa70d5560bf3d77cd75b9895c876c02d5b3c4b75...70d8ac5d7a026acf658d8cd7e453d6930f0ae996`

- Compare status: ahead by 1, behind by 0; exactly one commit.
- Repair branch exists: `fix/dev-task-176-187-independent-review-remediation`.
- Changed files: exactly 2.

| File | Additions | Deletions |
|---|---:|---:|
| `crates/pm-application/src/goal_chat/context_provider.rs` | 64 | 24 |
| `crates/pm-application/tests/goal_chat_context_provider.rs` | 211 | 8 |
| **Total** | **275** | **32** |

The diff is within the previously authorized file boundary. No migration, task contract, unrelated production module, or other test file changed in this commit.

Target commit: [70d8ac5d](https://github.com/Idevance/ai-pm/commit/70d8ac5d7a026acf658d8cd7e453d6930f0ae996).

## 3. P2-03 source review

### 3.1 Provider revision is normalized before Outcome construction

In the KB document `read` path, `body.revision` is read as an optional provider string, its Unicode scalar count is checked, and the value is collected with `chars().take(MAX_REVISION_CHARS)` before it is passed to `finish`.

Consequences:
- an oversized provider revision cannot enter `ReadOutcome` or `context_read_results` in its original unbounded form;
- truncation is passed into `ok_outcome` and exposed by `truncated = true`;
- the status remains `ok`;
- a normal revision is preserved unchanged and is not falsely marked truncated.

The new regression `oversized_provider_revision_is_normalized_and_disclosed` verifies a 4,000-character revision, the 64-character cap, truncation disclosure, V8 fields, serialized Outcome budget, Manifest exclusion of the original oversized value, and the unaffected normal-revision case.

### 3.2 Unicode boundary

The new `oversized_unicode_revision_truncates_on_char_boundaries` regression uses 4,000 multi-byte Unicode scalar values. It checks the 64-character cap, absence of U+FFFD, and serialized Outcome budget at both the default budget and the 512-character minimum effective budget.

The implementation uses Rust `chars()` rather than byte slicing, so the truncation boundary is a Unicode scalar boundary. This matches the existing character-count budget convention.

### 3.3 Finalizer convergence

`execute_context_reads` finalizes:
- the round-truncation placeholder;
- invalid-request placeholders;
- all `execute_one` outcomes, including early rejected and authorization-failure paths.

The finalizer first attempts a bounded result preview. If that cannot fit, it drops `result` and reduces `reason`, then `revision`, then `commit_sha`, recalculating serialized length after each reduction. The `truncated` flag is set on this fallback path.

The minimum-envelope regression constructs the maximum supported revision (64 chars), a 40-character commit SHA, maximum index, bounded kind/op, authorization predicate, and a representative reason, and asserts the serialized envelope is below `MIN_READ_RESULT_MAX_CHARS = 512`. The effective budget is clamped to at least 512. Given the bounded envelope fields and static status/authorization shape, the cascade has a finite lower envelope within the accepted budget.

### 3.4 Other provider-derived data

The review confirmed that `ReadOutcome.revision` has no other provider assignment path. `ResolvedDomainObject.authority_version` is a separate Domain Context / pack data field, not a `ReadOutcome` field and not serialized into the Context Read Manifest by this code path. It remains a separate pack-side observation and was not modified by this remediation.

The code-read `commit_sha` is obtained from local Git commit resolution, not an arbitrary provider response. The finalizer still defensively includes it in the cascade.

## 4. Exact-HEAD CI verification

- Workflow: CI Tiered
- Run: [53267209458](https://github.com/Idevance/ai-pm/actions/runs/53267209458)
- Trigger: `workflow_dispatch`
- Target SHA: `70d8ac5d7a026acf658d8cd7e453d6930f0ae996`
- Run status: **completed / success**

Successful jobs:
- Change impact triage
- Linux workspace doctests
- public-registry-build (workspace build, Clippy, changed-file formatting)
- Windows mirror/lock
- Linux test archive
- Linux full tests shards 1–4

Skipped by workflow routing, not passed:
- Rust quick checks (affected closure)
- Windows checks (affected closure)
- Rust tests (affected closure)

All four Linux full-test shard logs were inspected:
- shard 1: 569/569 passed
- shard 2: 549/549 passed
- shard 3: 536/536 passed
- shard 4: 553/553 passed

The Goal-chat application test binaries in those logs total **119 PASS**:

| Test binary | PASS |
|---|---:|
| goal_chat_context_provider | 33 |
| goal_chat_member_team | 22 |
| goal_chat_cognition_refresh | 20 |
| goal_chat_domain_context | 14 |
| goal_chat_execution | 12 |
| goal_chat_v04_migration | 1 |
| goal_chat_v04_subject_idempotency | 7 |
| goal_chat_v04_workspace_race | 10 |
| **Total** | **119** |

Both new revision regressions were found in the exact-HEAD logs and passed:
- `oversized_provider_revision_is_normalized_and_disclosed`
- `oversized_unicode_revision_truncates_on_char_boundaries`

## 5. Finding disposition

| Finding | Fourth-review disposition |
|---|---|
| P1-01 soft-deleted Project Requirement leakage | CLOSED in prior review; unchanged |
| P2-01 member-team second plan read marker | CLOSED in prior review; unchanged |
| P2-02 `code_read.max_bytes` | CLOSED in prior review; unchanged |
| **P2-03 per-result / round output budget** | **CLOSED** — provider revision normalized at boundary; finalizer cascade and regression evidence verified |
| P2-04 configurable hard ceilings and exact since window | CLOSED in prior review; unchanged |
| P2-05 work_items DB error masquerading as empty success | Code finding closed in prior review; dedicated Product/Project failure-injection coverage remains a separate test-coverage gap |
| P2-06 mandatory Scope header under low budget | CLOSED in prior review; unchanged |
| P3-01 Clippy warning | CLOSED; exact-HEAD public-registry-build passed |
| P3-02 intermittent workspace race observation | UNRESOLVED OBSERVATION; exact-HEAD workspace-race binary passed 10/10, but that does not establish that the intermittent observation is resolved |
| P3-03 pack section order | PENDING OWNER / DESIGN CONFIRMATION |

## 6. Final status and boundaries

**P2-03 CLOSED — READY FOR OWNER DECISION.**

This review does not authorize merge. The separate P2-05 coverage gap and P3-02/P3-03 items should be explicitly dispositioned by the Owner before deciding the overall integration/merge path.

Read-only boundary respected:
- no `Idevance/ai-pm` source, test, migration, or task-contract changes;
- no PR created or merged in `Idevance/ai-pm`;
- no master update;
- no deployment;
- no production/Alpha environment or database access.

This review record is published on a separate `Idevance/dev-ai-om` review branch.

## 7. Owner decision addendum — Context Pack display order (2027-01-02)

Owner confirmed that the formal Context Pack display order is:

`1 → 2 → 3 → 5 → 6 → 4 → 7`

Accordingly, the display sequence is:
1. Scope header
2. Product summary
3. Project list
4. Activated objects
5. Work items
6. Cognition digest
7. Availability

The existing truncation priority remains unchanged and is not redefined by this display-order decision. This closes the P3-03 Owner-confirmation item for the stated display sequence. It does not by itself resolve P3-02 or the separate P2-05 test-coverage gap, and it does not authorize merge.
