# PR #55 Merge Plan — TEAM-COLLAB Greenfield

- Date: 2026-12-13
- Status: **Prepared; merge not authorized by this document**
- Implementation PR: [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55)
- Implementation repository: `Idevance/ai-pm`
- Frontend repository: `Idevance/ai-pm-frontend`
- Documentation authority: `Idevance/dev-ai-om`

## 1. Snapshot (re-check before every integration action)

| Item | Observed value |
|---|---|
| PR #55 head | `70a99dc199956cbec60ce1b8de673ec7f414fd06` |
| PR #55 base SHA | `1e85c77d75cf145838f1068f3c1850fe07261f3d` |
| Current `ai-pm/master` | `20262a91111a89c6c7c2f8f6662885944a0fedfa` |
| PR head commits / changed files | 67 / 349 |
| PR state | Open, ready for review |
| GitHub mergeability | `dirty` / not mergeable |
| Review submissions visible at snapshot | 0 |
| Check runs / commit statuses at current head | 0 / 0 (no green CI claim) |

The PR base is behind current `master`. Do not use the old base SHA as the integration baseline. The exact-head independent review and PA-07/PA-08 evidence must be refreshed for the final PR head after integration changes.

## 2. Frontend migration boundary

The PR file API reports **43 changed paths under `ai-frontend/`**. The current `ai-pm/master` tree contains **zero** `ai-frontend/` paths: the frontend source has already been removed from the backend repository and lives in `Idevance/ai-pm-frontend`.

Therefore the backend integration must preserve the current master deletion state. For all 43 PR paths below, resolve modify/delete conflicts by **keeping the deletion**. Do not restore, re-add, or copy any of these files into `ai-pm`.

### Exact 43-path exclusion list

```text
ai-frontend/build/release-guard.ts
ai-frontend/locales/en/s01/project-create.yaml
ai-frontend/locales/en/settings.yaml
ai-frontend/locales/en/team/products.yaml
ai-frontend/locales/zh-CN/s01/project-create.yaml
ai-frontend/locales/zh-CN/settings.yaml
ai-frontend/locales/zh-CN/team/products.yaml
ai-frontend/src/api/designs.ts
ai-frontend/src/api/products.ts
ai-frontend/src/api/projects.ts
ai-frontend/src/components/shell/TopBar.test.ts
ai-frontend/src/components/ui/date-picker/DatePicker.test.ts
ai-frontend/src/components/ui/date-picker/DatePicker.vue
ai-frontend/src/lib/shortcut.ts
ai-frontend/src/stores/auth.ts
ai-frontend/src/styles/fonts.css
ai-frontend/src/views/design/settings/SettingsProjectGeneralView.vue
ai-frontend/src/views/project/assistant/AssistantView.test.ts
ai-frontend/src/views/project/assistant/AssistantView.vue
ai-frontend/src/views/project/command-center/real-data.ts
ai-frontend/src/views/project/create/ProjectCreateView.test.ts
ai-frontend/src/views/project/create/ProjectCreateView.vue
ai-frontend/src/views/project/design/adrs/AdrDetailView.test.ts
ai-frontend/src/views/project/design/adrs/AdrDetailView.vue
ai-frontend/src/views/project/design/adrs/AdrView.test.ts
ai-frontend/src/views/project/design/adrs/AdrView.vue
ai-frontend/src/views/project/design/designs/TechnicalDesignDetailView.test.ts
ai-frontend/src/views/project/design/designs/TechnicalDesignDetailView.vue
ai-frontend/src/views/project/design/designs/TechnicalDesignsView.test.ts
ai-frontend/src/views/project/design/designs/TechnicalDesignsView.vue
ai-frontend/src/views/project/discovery/DiscoveryView.test.ts
ai-frontend/src/views/project/discovery/DiscoveryView.vue
ai-frontend/src/views/project/environments/domain.ts
ai-frontend/src/views/project/list/ProjectListView.vue
ai-frontend/src/views/project/settings/SettingsProjectGeneralView.vue
ai-frontend/src/views/project/settings/SettingsProjectMembersView.vue
ai-frontend/src/views/project/tasks/overview/TasksOverviewView.vue
ai-frontend/src/views/settings/SettingsTeamAiView.test.ts
ai-frontend/src/views/settings/TeamModelCatalog.vue
ai-frontend/src/views/settings/team/products/ProductCreateView.test.ts
ai-frontend/src/views/settings/team/products/ProductCreateView.vue
ai-frontend/src/views/settings/team/products/ProductsListView.test.ts
ai-frontend/src/views/settings/team/products/ProductsListView.vue
```

This exclusion is a repository-boundary decision, not a decision to discard the work. The frontend port is tracked separately in [ai-pm-frontend issue — TEAM-COLLAB frontend contract port](https://github.com/Idevance/ai-pm-frontend/issues/5).

## 3. Backend content that must survive integration

### Migrations

The PR head contains these four migration files:

| File | Required result |
|---|---|
| `migrations/0063_team_project_ownership.sql` | Present, byte-identical to reviewed PR head |
| `migrations/0064_drop_approver_grant.sql` | Present, byte-identical to reviewed PR head |
| `migrations/0065_system_team_fixture_anchor.sql` | Present, byte-identical to reviewed PR head |
| `migrations/0066_fixture_team_lockdown.sql` | Present, byte-identical to reviewed PR head |

The PR-head `docs/reference/ai-pm-migration-ledger.md` contains entries for 0063–0066, each marked implemented/applied. Preserve those entries. The current master ledger does not yet contain the TEAM-COLLAB entries because these migrations are not merged; do not mistake that expected pre-merge state for a reason to renumber them.

### Backend implementation

Preserve the backend changes for:
- `core.project.team_id NOT NULL` and same-tenant composite constraints;
- `CallerScope::{TrustedHuman, ExplicitGrant}` and the Team-wide human visibility model;
- required `team_id` on Project bootstrap;
- Product create/list and Product–Project Link semantics;
- governance authorization and lifecycle guard changes;
- machine-channel isolation and DEV-TASK-050 / DEV-TASK-030 security closure;
- backend regression tests and supporting implementation documentation.

Do not restore the old Approver Grant API or introduce compatibility/fallback behavior.

## 4. Integration procedure (only after review gates pass)

1. Re-fetch PR #55, current `master`, PR reviews, review threads, commit statuses and check runs. Record exact SHAs.
2. Require an independent full-scope review of the exact final head with no unresolved P0/P1 findings.
3. Require PA-07 and PA-08 success for the exact final head. Do not infer success from an earlier commit or from an empty checks response.
4. Update the PR branch against the latest `master` using a merge-based integration (do not force-push or rewrite the reviewed history without a separately recorded reason).
5. Resolve all `ai-frontend/` modify/delete conflicts by retaining the deletion state from current `master`. Do not selectively restore any of the 43 paths.
6. Re-run exact-head review and PA-07/PA-08 after conflict resolution. Any changed backend file invalidates earlier exact-head evidence.
7. Confirm the resulting PR diff contains no `ai-frontend/` paths and no frontend workflow/source reintroduction.
8. Confirm all four migration files and their blob contents match the reviewed PR head; confirm the migration ledger records 0063–0066.
9. Run a fresh empty-database migration replay from the current master baseline through 0066, plus the required backend regression suites.
10. Only then request/execute the separately authorized PR merge.

## 5. Post-merge verification

After merge, record the merge commit and verify:
- `master` contains 0063, 0064, 0065 and 0066 exactly once;
- migration ledger entries 0063–0066 match the files and report applied;
- a fresh database replays the complete migration chain successfully;
- the backend tree still has no `ai-frontend/` source tree;
- the PR merge commit has the expected parents and no unintended frontend restoration.

No production/shared database access, DDL/DML, reset, deployment, release, or credential changes are authorized by this plan.

## 6. Frontend compatibility gate

PR #55 changes the Project bootstrap contract: `team_id` is required. The current frontend `createProject` request type and Project Create view omit it. The frontend repository must therefore remain marked **not TEAM-COLLAB compatible** until its separate port issue is completed.

The frontend issue covers the 17 missing TEAM-COLLAB files and behavior, with Vitest evidence. It is not a condition for merging the backend PR, but it is a condition for declaring the combined product flow compatible or release-ready.

## 7. Stop conditions

Stop without merging if:
- the exact-head independent review is absent, stale, or has unresolved P0/P1 findings;
- PA-07 or PA-08 is not successful for the final head;
- any 0063–0066 migration or ledger entry is missing or changed unexpectedly;
- any `ai-frontend/` path remains in the integrated PR diff;
- fresh migration replay or required backend regression fails;
- PR head or master moves during the procedure and the snapshot has not been refreshed.


## 8. Live status refresh — 2026-12-13

This addendum supersedes the PR-head/check snapshot in Section 1 for any action taken after this refresh.

| Item | Refreshed value |
|---|---|
| PR #55 head | `3b77345739ae92ae43459f151d8026ccc079e078` |
| PR #55 base | `1e85c77d75cf145838f1068f3c1850fe07261f3d` |
| Current `master` | `20262a91111a89c6c7c2f8f6662885944a0fedfa` |
| Commits ahead / behind master | 68 / 15 |
| Changed files | 349 |
| `ai-frontend/` changed paths | 43 |
| PR mergeability | `dirty` |
| Independent review records | 0 |
| Review comments | 0 |

The latest head adds one commit after the earlier snapshot: a documentation-only correction to the 0066 migration-ledger date. The four migrations 0063–0066 remain present in the PR diff, and the migration ledger remains modified.

### Latest-head checks

| Check | Result at refresh |
|---|---|
| windows-mirror-lock | success |
| Linux workspace doctests | success |
| public-registry-build | success |
| linux-test-archive | success |
| Linux full tests shard 1–4 | in progress |

Commit status API reports pending with no legacy status entries. Do not describe the full test suite as green until all four shards complete successfully.

### Required next actions

1. Wait for all four Linux full-test shards to finish.
2. Obtain independent full-scope review of exact head `3b77345739ae92ae43459f151d8026ccc079e078`.
3. Revalidate PA-07 and PA-08 against that exact head.
4. Only after those gates pass, update against current `master`, resolve the 43 frontend modify/delete paths by retaining deletion, and rerun all invalidated checks/review gates.
5. Re-fetch current head and base immediately before integration. Stop if either moved.

No merge, base retarget, branch rewrite, or conflict resolution is authorized by this status refresh.
