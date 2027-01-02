# DEV-TASK-176 × DEV-TASK-187 — Third Independent Review

- Review date: 2027-01-02
- Implementation repository: `Idevance/ai-pm`
- Repair branch: `fix/dev-task-176-187-independent-review-remediation`
- Target commit: `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75`
- Previous reviewed commit: `b38053d6c34e3240002de18ed7c030709bb5da91`
- Review result: **REQUEST CHANGES**
- Scope: read-only independent review of the exact P2-03 remediation commit.

## 1. Executive conclusion

The target commit is one commit ahead of `b38053d6`, with no commits behind and exactly two changed files:

1. `crates/pm-application/src/goal_chat/context_provider.rs` (+91 / -27)
2. `crates/pm-application/tests/goal_chat_context_provider.rs` (+547 / -3)

The remediation correctly closes the previously reported invalid `kind`/`op` bypass and introduces a common outcome-finalization call for the normal, rejected, round-truncated, and authorization-failure paths. The new regression tests cover oversized invalid request fields, large provider error codes, minimum-budget normalization, and Unicode character-boundary truncation.

However, **P2-03 remains open**. The finalizer does not bound the `revision` field, even though the KB read path copies the Cognition provider's `revision` string directly into the Outcome. The minimum-envelope test only uses a fixed 64-character revision. An unexpectedly long provider revision can therefore leave the serialized Outcome above the effective budget after `result` is removed and `reason` is shortened. The finalizer then exits without rechecking or resolving the remaining over-budget field.

Therefore this commit is **not ready for approval or merge**.

## 2. Commit and CI identity

- Compare: `b38053d6c34e3240002de18ed7c030709bb5da91...aa70d5560bf3d77cd75b9895c876c02d5b3c4b75`
- Compare status: ahead by 1, behind by 0; one commit.
- Changed files: exactly 2, matching the reported scope.
- Target commit: [aa70d556](https://github.com/Idevance/ai-pm/commit/aa70d5560bf3d77cd75b9895c876c02d5b3c4b75)
- Exact-HEAD CI: [CI Tiered run 53264302512](https://github.com/Idevance/ai-pm/actions/runs/53264302512)
- Run status: completed / success; workflow_dispatch run retrieved by the exact target SHA.

### CI jobs independently inspected

Successful:
- Change impact triage
- public-registry-build (including workspace Clippy and changed-file formatting)
- Linux workspace doctests
- Windows mirror/lock
- Linux test archive
- Linux full tests shards 1–4

Skipped by workflow routing, not passed:
- Rust tests (affected closure)
- Rust quick checks (affected closure)
- Windows checks (affected closure)

The four Linux shard logs were fetched and inspected. The Goal-chat application test binaries total **117 PASS**:

| Test binary | PASS |
|---|---:|
| goal_chat_context_provider | 31 |
| goal_chat_member_team | 22 |
| goal_chat_cognition_refresh | 20 |
| goal_chat_domain_context | 14 |
| goal_chat_execution | 12 |
| goal_chat_v04_migration | 1 |
| goal_chat_v04_subject_idempotency | 7 |
| goal_chat_v04_workspace_race | 10 |
| **Total** | **117** |

The four complete-workspace shard summaries were 569/569, 548/548, 535/535, and 553/553 passed. One shard log showed a transient Docker registry pull connection reset followed by retry; the job completed successfully and the test shard passed. The CI run is green, but it does not cover the missing oversized-revision regression.

## 3. Finding-by-finding disposition

| Finding | Third-review disposition |
|---|---|
| P1-01 soft-deleted Project Requirement leakage | **CLOSED** in the previous review; not changed by this two-file remediation. |
| P2-01 member-team second plan read marker | **CLOSED** in the previous review; not changed here. |
| P2-02 `code_read.max_bytes` | **CLOSED** in the previous review; not changed here. |
| P2-03 per-result and round output budgets | **OPEN — partial remediation**. The new common finalizer closes the invalid `kind`/`op` bypass, but unbounded provider `revision` can still exceed the per-result budget. |
| P2-04 configurable hard ceilings and exact since window | **CLOSED** in the previous review; not changed here. |
| P2-05 work_items DB error masquerading as empty success | **CLOSED** in the previous review. Dedicated Product/Project context failure-injection coverage remains a separate test-coverage gap. |
| P2-06 mandatory Scope header dropped under low budget | **CLOSED** in the previous review; not changed here. |
| P3-01 Clippy warning | **CLOSED**; exact-HEAD CI public-registry-build passed. |
| P3-02 intermittent workspace race observation | **UNRESOLVED OBSERVATION**; exact-HEAD workspace-race binary passed 10/10, which does not prove the intermittent observation is resolved. |
| P3-03 pack section order | **PENDING OWNER / DESIGN CONFIRMATION**; no change in this commit. |

## 4. Open finding P2-03 — provider revision is not bounded

### Source evidence

1. The KB document read path takes `body.revision` as an arbitrary provider string and passes it to `finish` unchanged (`context_provider.rs:1415-1417`).
2. `finish` assigns `revision` directly to `ReadOutcome.revision` without validation or truncation (`context_provider.rs:1762-1771`).
3. The common finalizer calls `enforce_result_char_limit` (`context_provider.rs:1205-1208`), but the limiter only truncates `result` and then `reason` (`context_provider.rs:1218` onward). It does not constrain `revision` or `commit_sha`.
4. In the fallback path, after dropping `result`, the loop shortens `reason`; if the serialized outcome is still too long and no `reason` remains, it breaks and returns the candidate. A large `revision` therefore remains over budget.
5. The new `min_result_budget_envelope_preserves_mandatory_v8_fields` test constructs a 64-character revision and a 40-character commit SHA. It does not test a provider-supplied oversized revision.

### Impact

The per-result budget is not guaranteed for all values accepted from the provider. For example, a KB response with a revision string longer than the available envelope budget can produce an Outcome that remains above the effective 512-character minimum. The same oversized Outcome is then copied into `context_read_results` in the Manifest. This is a direct gap in the stated per-result budget invariant, regardless of the separate 8,000-character rendered-round cap.

The remediation handoff notes that revision source limiting belongs to the Cognition-side provider contract. That external contract is not enforced by this application boundary: the `CognitionReadPort` interface does not declare a maximum revision length, and this code accepts the returned value without checking it. The application must either validate/cap this field at the boundary or prove and encode a binding contract that makes the maximum a compile-time/runtime invariant here.

### Required closure

- Add an explicit maximum length for provider-controlled `revision` (and validate any other non-result envelope fields that can originate from provider output).
- Ensure the finalizer cannot return an Outcome whose serialized character count exceeds the effective budget; avoid a break path that leaves an over-budget mandatory field unhandled.
- Add a regression using a provider stub returning a multi-thousand-character revision. Assert the final serialized Outcome is within budget, truncation is disclosed, and Manifest contains no unbounded revision.
- Keep the V8 mandatory fields and status semantics intact; document how revision truncation or rejection is represented.

## 5. Other scope observations

- The new request-field bounds (`MAX_REQUEST_FIELD_CHARS = 64`) and the common finalization call in `execute_context_reads` correctly address the two specific bypasses from the second review.
- `render_read_results` includes the untrusted-data header, line separators, and round truncation marker in its budget calculation. The existing round-budget regression passed in exact-HEAD CI.
- No production/Alpha environment or database was accessed.
- No ai-pm source, tests, migrations, or task contracts were modified by this review.

## 6. Final status

**REQUEST CHANGES — P2-03 remains open due to the unbounded provider revision field.**

No ai-pm branch was changed, no ai-pm PR was created or merged, master was not changed, and no deployment was performed. The repair branch should remain unmerged until the revision boundary is bounded and a new exact HEAD receives independent review.
