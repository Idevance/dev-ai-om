# DEV-TASK-176 × DEV-TASK-187 — Second Independent Review

- Review date: 2027-01-02
- Implementation repository: `Idevance/ai-pm`
- Repair branch: `fix/dev-task-176-187-independent-review-remediation`
- Target commit: `b38053d6c34e3240002de18ed7c030709bb5da91`
- Baseline: `4c5ef123a2051950b898d8b8bd7299c85c412c08`
- Review result: **REQUEST CHANGES**
- Scope: read-only review of the exact repair commit; no ai-pm source, test, migration, or contract modifications.

## 1. Executive conclusion

The repair commit is a single commit ahead of the specified baseline. The compare result reports 4 changed files, +1,556 / -128:

1. `crates/pm-application/src/goal_chat/context_provider.rs`
2. `crates/pm-application/src/goal_chat/orchestration.rs`
3. `crates/pm-application/tests/goal_chat_context_provider.rs`
4. `crates/pm-application/tests/goal_chat_member_team.rs`

The repair closes P1-01, P2-01, P2-02, P2-04, P2-05 and P2-06 on source inspection and the supplied regression coverage. P3-01 is also addressed. **P2-03 is only partially closed**: the common result limiter is present for the normal execution path, but an early return for invalid `kind`/`op` bypasses it. The request fields are unbounded strings, and the oversized rejected outcome is then copied into the Context Read Manifest. The minimum configurable result budget also permits a value too small to contain the mandatory outcome envelope.

Therefore the commit is **not ready for approval or merge**. The narrow next step is to close the remaining P2-03 paths and add focused regression tests, then request another review of the new exact HEAD.

## 2. Commit and CI identity

- GitHub compare: `4c5ef123a2051950b898d8b8bd7299c85c412c08...b38053d6c34e3240002de18ed7c030709bb5da91`
- Compare status: ahead by 1, behind by 0; one commit.
- The named repair branch exists in the repository.
- Commit object and four-file diff were fetched from GitHub at the exact target SHA.
- Exact-HEAD workflow run: [CI Tiered #53259691726](https://github.com/Idevance/ai-pm/actions/runs/53259691726)
- Trigger: `workflow_dispatch`; head SHA reported as the requested repair commit in the supplied handoff and the run was independently retrieved by exact commit SHA.
- Run conclusion: `completed / success`.

### CI jobs independently checked

Successful:
- Change impact triage
- public-registry-build (including workspace Clippy and changed-file formatting steps)
- Linux workspace doctests
- Windows mirror/lock checks
- Linux test archive
- Linux full tests shards 1–4

Skipped by workflow routing, not failed:
- Windows checks (affected closure)
- Rust tests (affected closure)
- Rust quick checks (affected closure)

The four Linux full-test shard logs were inspected. Goal-chat tests independently counted from the exact-HEAD logs:

| Test binary | PASS |
|---|---:|
| goal_chat_context_provider | 25 |
| goal_chat_member_team | 22 |
| goal_chat_cognition_refresh | 20 |
| goal_chat_domain_context | 14 |
| goal_chat_execution | 12 |
| goal_chat_v04_migration | 1 |
| goal_chat_v04_subject_idempotency | 7 |
| goal_chat_v04_workspace_race | 10 |
| **Total** | **111** |

All 111 were reported PASS in the exact-HEAD CI shard logs. In particular, the new P1-01 soft-delete regression, P2-01 member-team second-round regression, P2-02 max_bytes regression, P2-03 large cognition-result regression, P2-04 configuration/since tests, P2-05 database-failure regression, and P2-06 low-budget regression were observed passing.

This review did not execute a local Cargo test run. The supplied implementation report says `cargo check --workspace --all-targets`, Clippy and changed-file rustfmt passed locally; those local results are treated as reported evidence, not as commands independently rerun by this reviewer. The exact-HEAD CI jobs provide independent CI evidence. The local SQLx test-database leak check was explicitly not run because the implementation environment lacked `psql`; it is not counted as PASS.

## 3. Finding-by-finding disposition

| Finding | Second-review disposition | Evidence |
|---|---|---|
| P1-01 soft-deleted Project Requirement leakage | **CLOSED** | Product Requirement query now uses `r.project_id = ANY($2)` bound to `scope.project_ids`; `AuthorizedScope::resolve` excludes deleted Projects. Real PostgreSQL regression preserves a valid linked Project while soft-deleting another and checks only the valid Project's Requirement is returned. |
| P2-01 member-team second plan read marker | **CLOSED** | Second valid plan with `context_reads` sets `read_round_exhausted=true`; no second provider read is executed. Regression checks provider call count, lead call count, manifest marker and preservation of first-round results. |
| P2-02 `code_read.max_bytes` | **CLOSED** | Zero and values above 64KB are rejected; accepted values are bounded by the configured effective ceiling. Real git/bare-clone cache test covers omitted, smaller, exact 64KB, above 64KB and tightened config. |
| P2-03 per-result and round output budgets | **OPEN — partial remediation** | Normal execution outcomes are passed through `enforce_result_char_limit`, and round rendering counts header/separators/marker. However, the invalid-kind/op early return bypasses the limiter (details in §4). The configuration also permits a one-character result budget, below the mandatory V8 outcome envelope. |
| P2-04 configurable hard ceilings and exact since window | **CLOSED** | Hard ceiling constants and effective accessors clamp values at use sites; `from_env` clamps; since uses exact duration comparison. Regression covers over-cap, tightening and fractional-day boundary. |
| P2-05 work_items DB error masquerading as empty success | **CLOSED** | `execute_work_items` maps query errors to `unavailable/work_items_query_failed`; Product/Project context query errors also map to unavailable. Real PostgreSQL failure injection distinguishes empty success from query failure and confirms a later KB request still executes. Dedicated failure injection for Product/Project context remains a test-coverage gap, not a source-level failure found in this review. |
| P2-06 mandatory Scope header dropped under low budget | **CLOSED** | Scope header and availability are excluded from drop candidates; budget is normalized and recorded in manifest. PostgreSQL regression at a 200-character configured budget verifies Scope, availability and truncation disclosure survive. |
| P3-01 Clippy field reassignment | **CLOSED** | Test uses struct update initialization; exact-HEAD CI public-registry-build job passed. |
| P3-02 intermittent workspace race observation | **UNRESOLVED OBSERVATION** | Exact-HEAD CI workspace-race binary passed 10/10. This does not classify or prove the previously observed intermittent failure resolved. |
| P3-03 pack section order | **PENDING OWNER / DESIGN CONFIRMATION** | Output remains 1→2→3→5→6→4→7; no change in this repair commit. |

## 4. Open finding P2-03 — invalid request fields bypass the single-result limiter

### Source evidence

1. `ContextReadRequest.kind` and `ContextReadRequest.op` are plain `String` fields with no length constraints (`context_provider.rs:961-980`).
2. `parse_context_reads` deserializes the request but does not bound either string (`context_provider.rs:1039-1056`).
3. `execute_one` checks `kind_allows` and immediately returns `ReadOutcome::rejected` on failure (`context_provider.rs:1123-1135`).
4. The call to `enforce_result_char_limit` is later, after the normal dispatch path (`context_provider.rs:1162-1165`), so that early return never reaches it.
5. `execute_context_reads` serializes every outcome into `context_read_results` in the manifest (`context_provider.rs:1089-1120`).

### Consequence

A request with a `kind` or `op` string longer than 3,000 characters is parsed as a `ContextReadRequest`, rejected by the allowlist, and returned with the original unbounded string copied into `ReadOutcome`. That result bypasses the single-result limiter and is serialized into the manifest. The overall rendered read-round text still has its separate 8,000-character ceiling, but that does not satisfy the 3,000-character per-result contract and does not bound the manifest outcome itself.

The current P2-03 regression tests exercise large valid KB/PC/ProjC results and round rendering boundaries; they do not exercise an oversized invalid `kind` or `op`.

### Additional minimum-budget edge

`read_result_max_chars` is clamped to a minimum of 1, and the environment parser accepts any positive value. If the effective limit is smaller than the mandatory V8 outcome envelope, `enforce_result_char_limit` eventually removes `result` but retains the mandatory fields and returns without verifying that the serialized outcome is now within the limit (`context_provider.rs:1172-1211`). The implementation report already discloses this edge, but it means the advertised per-result ceiling is not guaranteed for every accepted configuration.

### Required closure

- Ensure every outcome path, including invalid kind/op and authorization failure, passes through a common bounded-outcome finalizer.
- Bound or normalize request-controlled fields copied into the outcome; do not persist arbitrarily long `kind`/`op` strings in the manifest.
- Define a valid minimum result budget that can contain mandatory V8 fields; reject or normalize lower configuration rather than silently returning an over-budget outcome.
- Add tests for oversized invalid `kind`, oversized invalid `op`, manifest size/outcome size, and the minimum supported result budget.
- Re-run the relevant PostgreSQL and Goal-chat test suites and exact-HEAD CI on the new commit.

## 5. Other observations and scope boundaries

- The per-request authorization change remains present: `execute_one` reauthorizes before dispatch, and Product scope resolution filters withdrawn links and soft-deleted Projects.
- The READ COMMITTED authorization/read TOCTOU window remains documented: a revocation cannot cancel a single provider/git/SQL read already in flight; subsequent requests reauthorize.
- P3-02 remains an unclassified intermittent-test observation despite 10/10 exact-HEAD CI success.
- P3-03 remains a design/Owner confirmation item.
- The implementation report's product_context/project_context error mapping is present in source, but no separate failure-injection regression was identified for those two paths.
- The DEV-TASK-176 Timeline runtime ACL / AC-176-02 gap is outside this repair diff and remains a separate overall 176 acceptance gate.
- No production/Alpha environment or database was accessed.

## 6. Final status

**REQUEST CHANGES — P2-03 remains open.**

No ai-pm source, test, migration, task contract, or design file was modified during this review. No ai-pm branch was pushed or updated; no PR was merged; master was not changed; no deployment was performed.

The repair branch should remain unmerged until P2-03 is closed and a new exact HEAD receives independent review. P3-02 and P3-03 remain separately tracked as described above.
