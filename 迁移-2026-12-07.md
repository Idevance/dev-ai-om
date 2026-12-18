# Migration record — 2026-12-07

## Result

Imported the `docs/dev/` development-management baseline from `luqizheng/ai-pm` into this repository, then reconciled the unmerged Harness dispatch documentation from source PR #40. Original paths and stable IDs are preserved except for one documented Task ID collision resolution.

- Source repository: [luqizheng/ai-pm](https://github.com/luqizheng/ai-pm)
- Baseline branch/commit: `master @ cfb75f644133ad30f137cf4ea00bd1893d0e25b1`
- Baseline scope: 51 tracked files under `docs/dev/`
- Additional source: [ai-pm PR #40](https://github.com/luqizheng/ai-pm/pull/40), branch `docs/harness-task-dispatch-contract`, HEAD `30528fe039c7c1414b8a018dd6ad6717bd3b94b8`
- Additional scope: five Markdown files under `docs/dev/` (three additions and two index updates)
- Target repository: [luqizheng/dev-ai-om](https://github.com/luqizheng/dev-ai-om)
- Target path: `docs/dev/`
- Target integration PR: [dev-ai-om#1](https://github.com/luqizheng/dev-ai-om/pull/1)

## Included

- All 51 tracked files under `docs/dev/` from the ai-pm master baseline.
- Harness Task Dispatch Contract standard from ai-pm PR #40.
- DEV-TASK-008 standard-creation record.
- DEV-TASK-010 remediation record from source PR #40, renumbered to DEV-TASK-017 in this repository because current ai-pm master already uses DEV-TASK-010 for Conversation-to-Work Discovery.
- Updated development and Task indexes.
- Independent integration review record for source PR #40.

The Task Register is sorted by numeric Task ID. Historical source PR/branch/commit references are retained. The standard remains Proposed and requires explicit owner activation after target integration.

## Excluded

- Source PR #39 and all other unmerged PR-only content not explicitly listed above.
- `docs/product/`, `docs/architecture/`, implementation code, migrations, tests, CI configuration and deployment materials. Their existing authority remains in `luqizheng/ai-pm` or the relevant implementation repository until separately migrated.
- Untracked/local files and branch-only work other than the explicitly imported PR #40 documentation.

## Authority after migration

- `dev-ai-om/docs/dev/` becomes the canonical home for AI-PM development-management records after this PR is reviewed and merged.
- `ai-pm` remains the implementation repository and retains the canonical product/formal-architecture documents that have not been migrated.
- The two repositories must be linked by exact commits, PRs and validation evidence. Do not maintain duplicate authoritative copies.

## Follow-up required before source cleanup

1. Independently review and merge this migration PR.
2. Update `ai-pm/AGENTS.md` and `ai-pm/docs/README.md` to point to this repository as the canonical development-management source.
3. Replace the old `ai-pm/docs/dev/` directory with a short migration notice only after the target PR is merged and link validation passes.
4. Close source PR #40 as superseded only after this target PR is merged and the imported content is confirmed; preserve source PR #40 as historical provenance.
5. Reconcile source PR #39 separately; its content is not included in this migration.
6. Continue the independent review/approval gate for the Harness standard; merge does not activate it.

No source cleanup, branch deletion, source PR closure or merge is performed by this migration commit.
