# DEV-TASK-040 — Project Goal 测试人工决策通道适配

- Task ID: `DEV-TASK-040`
- Type: `ANALYSIS + DESIGN + IMPLEMENTATION + VALIDATION + REVIEW`
- Status: **In Review**
- Authorization: **Authorized** — test-fixture correction was executed by the implementation owner; no production authorization changes were authorized or made
- Last Updated: `2026-12-09`
- Priority: P1 (PR CI blocker; fixture/contract mismatch, not a production defect)
- Execution Links:
  - PR: [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55)
  - Exact reviewed HEAD: `413d2fffcf568a8e51d43f077c7b198f08b134cc`
  - Fix commit: `413d2fffcf568a8e51d43f077c7b198f08b134cc`
  - Original failure baseline: `d8f5c474f506e845737ef4f3dc9a1fc2da26fc4b`

## Objective

Align existing Project Goal integration-test callers with the protected human-decision channel introduced by DEV-TASK-038-SECURITY-04/05, without weakening production authorization or changing the intended Agent-proposal / human-confirmation workflow.

## Design decision and rationale

The four PA-08 failures were caused by two existing test files constructing a `HumanActor` with `auth_mode="api_key"` and then using that caller for protected confirmation. SECURITY-05 correctly rejects machine channels before the domain operation; the tests therefore failed at the new channel gate before reaching their intended archive or stale-base assertions.

The selected correction preserves the original scenario semantics:

1. `test_caller` remains the proposal caller with `auth_mode="api_key"`, preserving the machine/Agent-side proposal path.
2. A separate `human_caller` uses `auth_mode="interactive"` for formal confirmation.
3. `seed_human_team_member` creates the owning-Team membership required by the TrustedHuman visibility contract; it does not bypass or mock authorization.
4. Archive tests use a valid interactive caller and then assert the archive guard, preserving the intended guard-order semantics. They do not redefine channel rejection as an archive conflict.
5. Existing stale-base assertions remain unchanged and are reached through a valid human confirmation step.

This is a test-contract correction, not a production behavior change.

## Implemented scope

Only these files changed in `413d2fff`:

- `apps/pm-api/tests/project_goal.rs`
- `apps/pm-api/tests/project_goal_archive.rs`

No production code, REST/MCP gate, migration, permission mapping, or other repository was changed.

## Validation evidence

Implementer-reported local validation:

- `project_goal`: 3/3
- `project_goal_archive`: 5/5
- Full `pm-api`: 569 passed / 3 known GitLab-network environment failures, reported as baseline-consistent
- `pm-mcp`: 37/37
- rustfmt, Clippy and workspace check clean

Exact-head GitHub CI independently refreshed:

- PA-07 Blast Radius Regression: SUCCESS
- PA-08 Registry Portability: SUCCESS
  - Linux full-test shards 1–4: all SUCCESS
  - Linux workspace doctests, Windows mirror lock, public-registry build and linux-test-archive: SUCCESS
- Frontend CI: QUEUED (runner infrastructure issue; not a success and not a failure attributable to these test-only changes)

## Independent review

Independent review at exact HEAD `413d2fffcf568a8e51d43f077c7b198f08b134cc`:

- Confirmed `413d2fff` changes only the two Goal test files.
- Confirmed proposal callers remain `api_key` and protected confirmation uses `interactive`.
- Confirmed Team membership is seeded through the ordinary `core.team_member` relation.
- Confirmed archive and stale-base assertions remain in place.
- Confirmed no production gate was weakened and no test-only production bypass was introduced.
- Result: **PASS; no blocking finding for this Task**.

Non-blocking observation: the fixture's `HumanActor` principal originates from `boot.human_id`, even when its auth mode is `api_key`; comments describing this as an Agent proposal are therefore shorthand for the machine-channel scenario, not a distinct Agent principal. Existing independent CPK write/channel tests cover machine-channel behavior. Do not expand this Task to refactor principal kinds.

## Acceptance

- [x] Root cause established as test fixture / channel-contract mismatch.
- [x] Design choice recorded before this retrospective acceptance record.
- [x] Test-only correction applied; no production authorization changes.
- [x] Goal and archive assertions preserved.
- [x] PA-08 Linux shards 1–4 green at exact HEAD.
- [x] Independent exact-head review PASS.
- [ ] Owner acceptance of this Task record.

## Authorization boundaries

No additional Fix is authorized or required by this record. Do not alter production gates, REST/MCP authorization, migrations, or permission mappings under this Task. PR #55 merge remains a separate Owner decision.

## Status log

- 2026-12-09: Initial issue was recorded under a conflicting DEV-TASK-039 identifier; corrected to DEV-TASK-040 because DEV-TASK-039 is already the canonical Task Lifecycle Normalization record.
- 2026-12-09: Recorded the selected fixture design, implementation evidence at `413d2fff`, exact-head CI and independent review PASS. Awaiting Owner Task acceptance; PR #55 remains open and unmerged.
