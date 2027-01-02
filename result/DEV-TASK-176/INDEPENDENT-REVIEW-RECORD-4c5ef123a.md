# DEV-TASK-176 × DEV-TASK-187 — Independent Review Record

- Reviewer: ChatGPT GPT-6，独立源码审查者；未参与 DEV-TASK-176 / DEV-TASK-187 实现，未在 PR #98 提交过 review。
- Review date: 2027-01-02
- Repository: Idevance/ai-pm
- Exact review HEAD: 4c5ef123a2051950b898d8b8bd7299c85c412c08
- Comparison baseline: f4151997fe7cb7cfaf2ded744d990b30f5473b90
- Current master observed: be1395db24699bc1e2dcfc93a9a8e5ea29307864
- Conclusion: **REQUEST CHANGES**

## 1. Scope and exact-object verification

GitHub compare for f4151997...4c5ef123a reports 6 commits ahead, 0 behind, and exactly 11 changed files (+4,302 / -132):

1. apps/ai-pm-worker/src/main.rs
2. apps/pm-api/src/pm_goal_chat.rs
3. crates/pm-application/src/goal_chat/context_provider.rs
4. crates/pm-application/src/goal_chat/domain_object.rs
5. crates/pm-application/src/goal_chat/member.rs
6. crates/pm-application/src/goal_chat/mod.rs
7. crates/pm-application/src/goal_chat/orchestration.rs
8. crates/pm-application/tests/goal_chat_context_provider.rs
9. crates/pm-application/tests/goal_chat_member_team.rs
10. crates/pm-infrastructure/src/goal_chat_context_port.rs
11. crates/pm-infrastructure/src/lib.rs

The review also followed the interacting authorization, archive, resolver, worker, and test call paths. The base commit f4151997 and PR #95 squash commit 069c429bb3fdd94ca19753a15ba09acd3f184af5 have the same Git tree (7ce710fb231ce10ee3214cbd5716dacd0a45a0ba).

PR #98 metadata confirms it is closed and merged into the DEV-TASK-176 branch at 4c5ef123a. The merge commit has parents f4151997 and 809eba223. The merge tree is b20a7bb9f193595238627fef9fd2491b28934c2b, identical to the tree of 809eba223. Therefore the merge commit itself introduced no additional tree change.

The comparison 6e514c34...809eba223 contains one commit and one changed file only: goal_chat_context_provider.rs. Its patch changes the formatting of the two assertions in the new hard-limit test; no assertion values or executable behavior changed.

## 2. Evidence and method

### 2.1 Source inspection

Inspected the exact-HEAD source directly from GitHub, including:

- context_provider.rs: AuthorizedScope::resolve, reauthorize_for_read, parse_context_reads, execute_context_reads, execute_one, work_items, code_read, render_read_results, context-pack assembly.
- goal_chat/mod.rs: ensure_scope_access and load_goal_chat.
- orchestration.rs: single-lead read round, member-team plan read round, member execution, synthesis and manifest handling.
- domain_object.rs: ResolverRegistry::with_port and existing DeliveryResolver preservation.
- pm-infrastructure goal_chat_context_port.rs: HTTP adapter, client reuse and fail-closed configuration behavior.
- archive.rs: project soft-delete path.
- goal_chat_context_provider.rs and goal_chat_member_team.rs: PostgreSQL-backed authorization and AC-08 tests.

### 2.2 GitHub CI and PR metadata

PR #98 is merged; its prior review submissions are three COMMENTED records, not APPROVED records. They were treated as historical input only, not as evidence for this conclusion.

CI run evidence was checked against the run metadata's own head_sha:

| Run | Exact head | Event | Result |
|---|---|---|---|
| 53242043586 | 6e514c34bce009983130bf109676f04cbb49eb1a | workflow_dispatch | failure |
| 53243942236 | 809eba223fb453688ae8ff35a354d491f6f55a79 | workflow_dispatch | success |
| 53251068782 | 4c5ef123a2051950b898d8b8bd7299c85c412c08 | workflow_dispatch | success |

Run 53251068782 is the only one of these three runs on the exact review HEAD. Its Change impact triage, public-registry-build, Linux workspace doctests, windows-mirror-lock, linux-test-archive and Linux full-test shards 1/4 through 4/4 all succeeded. The three affected-closure jobs were skipped by Tier 2 selection; skipped is not counted as passed.

I independently counted the Goal-chat test cases in the four shard logs:

| Test binary | PASS |
|---|---:|
| goal_chat_context_provider | 16 |
| goal_chat_member_team | 21 |
| goal_chat_cognition_refresh | 20 |
| goal_chat_domain_context | 14 |
| goal_chat_execution | 12 |
| goal_chat_v04_migration | 1 |
| goal_chat_v04_subject_idempotency | 7 |
| goal_chat_v04_workspace_race | 10 |
| **Total** | **101** |

All 101 appeared as PASS in run 53251068782. This is CI evidence, not a claim that I reran the local Windows worktree commands.

The failed run 53242043586 failed in public-registry-build at the changed-file rustfmt check for the hard-limit test assertions. The only change in 809eba223 relative to 6e514c34 is the formatting-only patch described above. The subsequent run on 809eba223 succeeded, and the exact-HEAD run on 4c5ef123a also succeeded.

The successful Clippy step in run 53251068782 still emitted a new warning at goal_chat_context_provider.rs:423-424: clippy::field_reassign_with_default. This is non-blocking but should be cleaned up.

### 2.3 Local execution boundary

The supplied D:/projects/ai-pm-int-verify worktree and PostgreSQL container are not available in this review environment. I did not claim to run cargo check, local cargo test, local Clippy, or the reported local concurrency reruns. The exact-HEAD GitHub CI logs independently establish that the full workspace test shards and the eight Goal-chat binaries passed in CI. The integration handoff's one-off local race failure remains an unresolved observation; see P3-02.

### 2.4 Context documents

The supplied handoff and integration-acceptance records were read from the open dev-ai-om PR #80 branch (docs/dev-task-176-187-integration-acceptance), not from dev-ai-om/main. PR #80 is still OPEN. Its records are context/evidence claims, not the basis for findings; the source and CI checks above were independently performed.

## 3. Findings

### P1 — P1-01: Product work_items can expose Requirements belonging to a soft-deleted Project

**Evidence**

- context_provider.rs:208-215 builds Product AuthorizedScope.project_ids by joining core.project and excluding p.status = 'deleted'.
- context_provider.rs:821-831 reads Product-scoped delivery.requirement rows using only an active product_project_link (withdrawn_at IS NULL). It does not join core.project to exclude deleted projects and does not constrain r.project_id to scope.project_ids.
- archive.rs:166-171 soft-deletes a Project by setting core.project.status = 'deleted'; this code path does not withdraw its product_project_link.

Consequently, where the link remains unwithdrawn, the Project is excluded from the freshly authorized scope but its active Requirements can still be returned by the Product work_items query. That is an authorization-scope mismatch and a potential cross-scope disclosure.

**Required remediation**

Constrain the Product Requirement query to the exact authorized project_ids produced by AuthorizedScope (preferred), or join core.project and apply the same not-deleted predicate. Add a real PostgreSQL regression: create a Product link and Requirement, soft-delete the linked Project without withdrawing the link, execute Product-scoped work_items, and assert the Requirement is absent. Also assert the other active linked Project's Requirements remain visible.

### P2 — P2-01: A second member-team plan read round is silently ignored without the required exhausted marker

**Evidence**

- orchestration.rs:1357-1361 documents that a second plan read request must be marked read_round_exhausted.
- After the first member-team plan read, member_read_round_done is set true and member_read_round_manifest is set to Some(manifest) at lines 1369-1396.
- On a subsequent plan response containing context_reads, the first branch is skipped because member_read_round_done is true. The fallback at lines 1419-1423 only records read_round_exhausted when member_read_round_manifest.is_none(); that is false after the first read. Execution then breaks at line 1425.

The second request is not executed, but this path does not record read_round_exhausted in the plan result or manifest. The single-lead test second_round_read_requests_are_rejected_read_round_exhausted does not cover this member-team path.

**Required remediation**

When member_read_round_done is already true and the follow-up plan contains context_reads, explicitly record the rejected second round with read_round_exhausted in the member-plan manifest (and the agreed envelope field if required by the contract). Add a member-team PostgreSQL test where the first plan reads once and the follow-up plan asks again; assert zero second-round provider calls and the explicit exhausted marker.

### P2 — P2-02: code_read accepts max_bytes but never applies it

**Evidence**

- ContextReadRequest declares max_bytes at context_provider.rs:933.
- A full-source occurrence check finds no use of max_bytes elsewhere in context_provider.rs.
- execute_code_read checks the file size only against config.code_max_file_bytes at lines 1938-1948.
- The design candidate §6.2 specifies optional max_bytes ≤64KB for code_read.

A request specifying a smaller max_bytes is silently ignored; a value above 64KB is also not rejected as an invalid parameter. The default global limit does not implement the request-level contract.

**Required remediation**

Validate max_bytes as a positive value no greater than 64KB and enforce the effective limit as min(requested max_bytes, configured hard ceiling). Add tests for a smaller requested limit, exactly 64KB, greater than 64KB, and omitted max_bytes.

### P2 — P2-03: The 3,000-character per-read injection limit is not enforced for KB/PC/ProjC results

**Evidence**

- The design candidate §7 sets a single controlled-read result injection ceiling of 3,000 characters.
- read_result_max_chars is used by code_read at context_provider.rs:1969-1970, but KB read returns provider summary/content at lines 1232-1257 without truncation; PC and ProjC read paths similarly serialize provider bodies without applying this limit.
- render_read_results at lines 2001-2019 enforces only a cumulative read_round_max_chars count. It does not enforce a per-result 3,000-character ceiling.
- Its counter starts at zero and counts payload JSON only; it excludes the untrusted-data header and newline separators from the configured round budget.

A single provider result between 3,001 and the round limit can therefore be injected without the per-result truncation required by the design. The actual rendered text can also exceed the round budget by the header and separators.

**Required remediation**

Apply the per-result cap to every kind before rendering. Calculate the round budget against the complete rendered string, including the untrusted-data header, separators and truncation marker. Add tests with oversized KB, PC and ProjC payloads and an exact-boundary round.

### P2 — P2-04: Environment configuration can raise several stated protocol ceilings

**Evidence**

- ContextProviderConfig::from_env accepts any positive integer at context_provider.rs:82-107.
- The values are used directly for pack_max_chars, read_result_max_chars, read_round_max_chars, max_since_days and code_max_file_bytes.
- The design candidate §6.3 and §7 states a 90-day since window, 8,000-character pack and read-round budgets, 3,000-character per-result injection and 64KB raw code-file limit.

Unlike max_read_requests (now clamped by HARD_MAX_READ_REQUESTS), these other values have no corresponding hard ceiling. An environment value can therefore raise the implemented limits above the documented maxima. The design's note that values are tunable does not state that the listed maximums may be exceeded; if upward changes are intended, the contract needs an explicit Owner decision and matching revision.

There is also a boundary issue in since validation: num_days() truncates fractional days. A timestamp older than 90 days but less than 91 days can still report 90 and pass the current > max_since_days comparison at lines 1728-1734.

**Required remediation**

Clamp environment values to the contract ceilings (allowing operational configuration to tighten them), or obtain an explicit contract revision before allowing higher values. Compare the actual timestamp against now minus the allowed duration rather than a truncated integer day count. Add tests for over-ceiling environment values and a timestamp 90 days plus one second old.

### P2 — P2-05: Database errors in work_items are converted into successful empty results

**Evidence**

- execute_work_items at context_provider.rs:1741-1743 calls list_open_work_items(...).await.unwrap_or_default().
- It then constructs and returns ok_outcome at lines 1749-1752.

A database error is indistinguishable from a legitimate empty work-item list. This hides a failed request as successful data and violates the V9 per-request failure reporting principle.

**Required remediation**

Map the query failure to an explicit unavailable/error ReadOutcome, preserving the stable error classification, and continue processing later requests. Add a test that forces the work-item query to fail and asserts the request is unavailable rather than ok with an empty list.

### P2 — P2-06: A low pack budget can remove the mandatory Scope header

**Evidence**

- The code comment at context_provider.rs:557 says sections 1 and 7 are retained.
- The fallback loop at lines 596-619 builds candidates from every section except availability. That candidate list includes scope_header; if the configured budget is smaller than the combined mandatory Scope header and availability section, scope_header is removed at lines 605-609.
- If the availability section alone exceeds the configured budget, the loop eventually breaks without meeting the budget.

The Scope header is a mandatory highest-priority partition under design §5. The implementation does not preserve it for all accepted positive pack_max_chars values.

**Required remediation**

Reject or normalize budgets that cannot fit the mandatory Scope header plus availability disclosure. Never include scope_header in the drop candidates. Add a test using a budget below the combined mandatory-section size and assert either a configuration error or preservation of the complete Scope header and disclosure within a valid enforced budget.

### P3 — P3-01: New Clippy warning in the hard-limit regression test

**Evidence**

- goal_chat_context_provider.rs:423-424 reassigns max_read_requests after ContextProviderConfig::default().
- The exact-HEAD CI public-registry-build log reports clippy::field_reassign_with_default at those lines. The job succeeds; this is not a build blocker.

**Suggested remediation**

Use a struct update initializer: ContextProviderConfig { max_read_requests: 10, ..Default::default() }.

### P3 — P3-02: The reported intermittent workspace-race failure remains unexplained

**Evidence**

- The integration acceptance record on PR #80 reports one failure of goal_chat_v04_workspace_race::terminal_goal_chat_rejects_active_only_writes at goal_chat_v04_workspace_race.rs:678 during concurrent execution of eight test binaries, followed by successful isolated and concurrent reruns.
- The same test passed in exact-HEAD CI run 53251068782 (Linux shard 3/4).
- The handoff does not preserve the failing assertion's actual error value, so the single failure cannot be classified conclusively as resource contention or a behavioral race from the available evidence.

**Suggested remediation**

Keep this as an unresolved flake/race observation, not as a proven DEV-TASK-187 regression. If it recurs, preserve the full failure output and PostgreSQL/session evidence; repeat the exact eight-binary concurrent command. Do not mark it resolved solely because one CI run passed.

### P3 — P3-03: Context-pack output order differs from the numbered design partition order

**Evidence**

- The design candidate §5 numbers the fixed output partitions 1, 2, 3, 4, 5, 6, 7.
- context_provider.rs:558-565 builds the emitted sections in the order scope_header, product_summary, project_list, activated_objects (5), work_items (6), cognition_digest (4), availability (7).

The implemented order follows the truncation priority sequence 1→2→3→5→6→4→7, rather than the table's numbered section order. The design separately calls the section order fixed. Clarify whether this is intentional; if not, emit sections in 1→7 order while retaining the independent truncation priority.

## 4. Questions explicitly checked

### A. Per-request authorization and the former P1

**Confirmed closed at this HEAD.**

- execute_context_reads accepts acting and goal_chat_id, not a precomputed AuthorizedScope.
- execute_one calls reauthorize_for_read before dispatching every valid request.
- reauthorize_for_read checks acting.tenant_id, calls load_goal_chat, and thereby ensure_scope_access; ensure_scope_access checks active human, Project membership or Product membership, interactive/trusted-human mode, and product.status = 'normal'.
- AuthorizedScope::resolve then re-queries active product_project_link rows and excludes projects whose status is deleted.
- No old round-level AuthorizedScope is passed into or reused by execute_one.

The regression revoking_link_denies_later_read_in_same_context_read_round uses a real sqlx::test PostgreSQL database for GoalChat authorization and link resolution. The test-only RevokeBetweenReadsPort updates core.product_project_link.withdrawn_at during the first pc_get before it returns. The second request then re-enters the real authorization path and is denied; the provider is not called for the second request. The injection logic is in the test file only; no production test hook was found. The test directly covers link revocation; membership revocation is covered by the same reauthorization call path but does not have a separate mid-round mutation test.

### B. TOCTOU disclosure

The remaining single-request boundary is explicitly disclosed in the implementation comment and DEV-TASK-187 report §8.5: authorization and the subsequent provider HTTP/git/SQL read are separate operations under READ COMMITTED; revocation prevents later requests but cannot cancel a provider request already issued. The report also explains why it does not introduce a long transaction or distributed lock. This is a transparent implementation limitation, not a reason to demand a lock redesign in this review. The design candidate describes next-read reauthorization but does not separately spell out the in-flight single-request boundary; adding a short note there would improve cross-document precision.

### C. V1–V12, fail-closed, code_read, ports and AC-08

- V1 request count: HARD_MAX_READ_REQUESTS = 3 is correctly applied with min(config, 3); the added regression test passed in exact-HEAD CI.
- V2/V3: kind/op allowlist is fixed in KIND_OPS; invalid requests are rejected before dispatch.
- V4–V8: canonical ref validation, project selectors and since validation exist, but the findings above identify parameter/budget gaps that prevent full acceptance.
- V9: provider errors are represented as per-request outcomes and the loop continues; the work_items database-error swallowing exception is P2-05.
- V10: render_read_results wraps results in an explicit untrusted-data header; the missing size enforcement is P2-03.
- V11: the single-lead second-round path marks read_round_exhausted; the member-team plan second-round path does not, per P2-01.
- V12: the controlled-read path is read-only with respect to domain objects; Context Manifest writes are audit/control-plane writes, not domain-object writes.
- Fail-closed: missing HTTP client configuration returns provider_not_configured; cache-missing code_read returns unavailable and does not perform a network clone in the read round. Unassociated project selectors return not_found without object content.
- code_read: exact ref-to-commit resolution, relative-path validation, symlink rejection, default 64KB check and cache-missing fail-closed behavior are present. max_bytes and environment ceiling gaps are P2-02/P2-04.
- Layering: CognitionReadPort is defined in pm-application; pm-infrastructure implements it by reusing KbReadClient, PcReadClient and ProjCReadClient. ResolverRegistry::with_port preserves DeliveryResolver and replaces only the KB/PC/ProjC unavailable adapters.
- AC-08: run_single_member_task has no ContextRuntime parameter; synthesis clears context_reads and records context_reads_ignored. The PostgreSQL test member_and_synthesis_read_requests_are_ignored_even_when_provider_enabled passes with provider call count 0 and asserts both Manifest markers are true.

## 5. Residual risks and required follow-up

1. Fix P1-01 before treating Product-scoped work_items as authorization-safe.
2. Resolve P2-01 through P2-06 and add the named regression tests before requesting another approval.
3. The 6e514c34 hard request cap is correct and its regression passes; its only identified issue is the P3 Clippy warning.
4. 809eba223 is formatting-only; 4c5ef123a has the same tree as 809eba223. No hidden semantic change was found in those two commits or the merge commit.
5. Exact-HEAD CI run 53251068782 is green, including 101 Goal-chat tests. This does not supersede the code findings above.
6. The one-off workspace-race failure remains unclassified; retain it as a P3 observation until reproduced with diagnostic output.
7. The PR #98 body still reflects the pre-hard-limit counts (15 / 100) and CI run on 809eba223 rather than the exact merge HEAD. The updated task/handoff documents are on open dev-ai-om PR #80, not yet on main. Synchronize the historical PR description or add a durable correction note.
8. Do not merge the entire DEV-TASK-176 branch into current master as a shortcut. GitHub metadata confirms master@be1395db and 4c5ef123a have diverged by 160 ahead / 10 behind, with merge-base b92a14185. PR #95 already put the 176 tree into master as squash 069c429bb; 187 is the additional 11-file change set. After fixes and Owner acceptance, use a fresh branch from current master to port only the 187 change set, resolve integration conflicts, and open a normal PR that receives automatic CI. The handoff's reported four-file merge dry-run conflict list was not re-executed in this environment.
9. DEV-TASK-176's pre-existing Timeline runtime ACL / AC-176-02 gap remains open in its task record. It is outside the 11-file 187 diff, but must be addressed or explicitly accepted by the Owner before overall V0.4 phase acceptance. No deployment or production/Alpha database operation was performed.

## 6. Final decision

**REQUEST CHANGES**

The former P1 per-request reauthorization defect is closed, the V1 hard request cap is correct, 809eba223 is formatting-only, the merge tree is unchanged, and exact-HEAD CI is green. However, P1-01 is a concrete Product-scope disclosure path. The P2 findings also show missing contract enforcement/observability in member-team round exhaustion, request byte limits, result-size budgets, configuration ceilings, work-item database errors and mandatory Scope-header retention.

### Conditions to clear REQUEST CHANGES

- Fix P1-01 and add its PostgreSQL regression test.
- Fix P2-01 through P2-06 and add focused tests for each behavior.
- Re-run the eight Goal-chat test binaries and relevant Clippy/rustfmt checks on the resulting exact HEAD; trigger CI on that exact HEAD.
- Preserve the race-test observation and record a diagnostic result if it reproduces.
- Synchronize DEV-TASK-187/176 status documents and the PR #98 historical description.
- Obtain a new independent review and Owner acceptance before choosing the master integration PR path.

## 7. Independence statement

This conclusion was reached by inspecting the exact Git objects, source files, tests, CI run metadata and CI logs identified above. Handoff documents, integration-acceptance claims, prior PR comments and implementation reports were treated as claims to verify, not as conclusions to adopt. No source, migration, task-contract or design file in Idevance/ai-pm was modified. No GitHub review was submitted on behalf of another person. No PR was merged, no master ref was changed, and no deployment or production/Alpha database access was performed.
