# Migration record — 2026-12-07

## Result

Imported the complete `docs/dev/` directory from `luqizheng/ai-pm` into this repository, preserving the original paths, filenames, identifiers and content baseline.

- Source repository: [luqizheng/ai-pm](https://github.com/luqizheng/ai-pm)
- Source branch: `master`
- Source commit: `cfb75f644133ad30f137cf4ea00bd1893d0e25b1`
- Source scope: all 51 tracked files under `docs/dev/`
- Target repository: [luqizheng/dev-ai-om](https://github.com/luqizheng/dev-ai-om)
- Target path: `docs/dev/`
- Migration method: copy source file contents into a dedicated target branch; no source files are deleted or modified by this migration.

## Included

All 51 tracked files under `docs/dev/`, including Goal, Requirements, Work Items, Tasks, Agent Roles, development decisions, managed-project records, reports, evidence/review indexes and the operating model.

The migration preserves document status as found on the source `master` baseline. It does not upgrade Draft/Proposed records into approved decisions.

## Excluded

- Changes present only on unmerged branches or open PRs, including source PR #39 and #40. Those changes remain proposals until reviewed and merged in the source repository.
- `docs/product/`, `docs/architecture/`, implementation code, migrations, tests, CI configuration and deployment materials. Their existing authority remains in `luqizheng/ai-pm` or the relevant implementation repository until separately migrated.
- Untracked/local files and branch-only work.

## Authority after migration

- `dev-ai-om/docs/dev/` becomes the canonical home for AI-PM development-management records.
- `ai-pm` remains the implementation repository and retains the canonical product/formal-architecture documents that have not yet been migrated.
- The two repositories must be linked by exact commits, PRs and validation evidence. Do not maintain duplicate authoritative copies.

## Follow-up required before source cleanup

1. Review and merge this migration PR.
2. Audit all links that point outside `docs/dev/`; replace any broken relative links with canonical links to the still-authoritative source documents.
3. Update `ai-pm/AGENTS.md` and `ai-pm/docs/README.md` to point to this repository as the canonical development-management source.
4. Replace the old `ai-pm/docs/dev/` directory with a short migration notice only after the target PR is merged and link validation passes.
5. Reconcile later source PRs #39/#40 deliberately; do not silently lose their unmerged changes.

No source cleanup, branch deletion, PR closure or merge is performed by this migration commit.
