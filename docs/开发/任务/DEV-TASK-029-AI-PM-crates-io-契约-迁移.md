# DEV-TASK-029 — Migrate AI-PM Service Contracts to crates.io Registry Dependencies

- Task ID: `DEV-TASK-029`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: **IMPLEMENTATION + VALIDATION + DOCUMENTATION**
- Status: **Blocked**
- Authorization: **Suspended** — paused by Owner on 2026-12-08; resumption requires a new explicit Owner authorization
- Last Updated: `2026-12-09`
- Execution Links: [AI-PM issue #54](https://github.com/Idevance/ai-pm/issues/54); branch `deps/ai-pm-54-registry-contracts` at last recorded commit `c77c4cad86336b70aab8ad51696435ae122bc6f5`
- Created: 2026-12-08
- Owning repository: `Idevance/ai-pm`
- Upstream repositories: `Idevance/sem`, `Idevance/artifact-service`
- AI-PM issue: [#54 — use published service contracts from crates.io](https://github.com/Idevance/ai-pm/issues/54)
- Working branch: [`deps/ai-pm-54-registry-contracts`](https://github.com/Idevance/ai-pm/tree/deps/ai-pm-54-registry-contracts)
- Last recorded branch commit: `c77c4cad86336b70aab8ad51696435ae122bc6f5`

## 1. Objective

Replace temporary Git-based Cargo patch overrides for the service-owned SEM and Artifact contract crates with exact crates.io dependencies, generate a Cargo.lock containing authentic registry source/checksum records, and pass the complete AI-PM Cargo validation gate.

The client SDK crates remain local AI-PM workspace crates:
- `idevance-sem-sdk`
- `idevance-artifact-client`

The contract crates remain owned by their upstream service repositories:
- `idevance-sem-protocol = 0.1.0`
- `idevance-artifact-contract = 0.1.0`

## 2. Current implementation state

The following changes are already committed and pushed on the working branch:

1. Root `Cargo.toml` pins both contracts to exact `=0.1.0` dependencies.
2. The root `[patch.crates-io]` Git override section was removed.
3. The local SEM SDK, Artifact client and PM infrastructure manifests use the workspace dependency declarations.
4. ADR-IDE-001 was updated to describe the intended service-owned contract / locally owned SDK boundary.

Relevant commits:
- `5280d7a5fbe0b57ba38c735a367c09dd17814e80` — root dependency declarations and removal of Git patches.
- `794059306f831a14753e0117dbc85041006f352b` — SEM SDK workspace dependency.
- `56efc5640030f5946eef55f2fc7e4ac88f4be413` — Artifact client workspace dependency.
- `c77c4cad86336b70aab8ad51696435ae122bc6f5` — ADR ownership/boundary update.

Owner-reported local state at pause:
- Repository: `C:\\projects\\ai-pm`
- Branch: `deps/ai-pm-54-registry-contracts`, synchronized with origin.
- HEAD: `c77c4cad`.
- Working tree: clean.
- No Cargo.lock regeneration or validation commit was made.

## 3. Blocking evidence

On 2026-12-08, the Owner attempted:

```powershell
cargo update -p idevance-sem-protocol --precise 0.1.0
```

Cargo exited with code 101 because the crates.io index had no matching package named `idevance-artifact-contract`.

The Owner independently queried both official crates.io API endpoints and sparse index entries. Both crate names returned HTTP 404:
- `idevance-sem-protocol`
- `idevance-artifact-contract`

The two GitHub Actions publication runs were independently inspected:

| Contract | Workflow run | Observed result |
|---|---|---|
| SEM | [Run 48064352956](https://github.com/Idevance/sem/actions/runs/48064352956) | Failed before token verification and publish |
| Artifact | [Run 48064310516](https://github.com/Idevance/artifact-service/actions/runs/48064310516) | Failed before token verification and publish |

Both runs successfully compiled/tested and packaged their contract crate, then failed at the workflow step named **“Refuse an already occupied immutable version”**. The workflow interpreted the crates.io API response as an occupied immutable version and exited non-zero. The subsequent token verification, `cargo publish`, and sparse-index propagation steps were skipped.

This was previously misinterpreted as proof that version 0.1.0 already existed. That interpretation was incorrect. The workflow logs show that no publish command ran. At the time of the Owner's independent API checks, neither crate was visible on official crates.io. There is no verified evidence that either crate was published to a different registry.

## 4. Work not completed

- Cargo.lock has **not** been regenerated from crates.io.
- No authentic crates.io registry checksums have been recorded in AI-PM Cargo.lock.
- `cargo metadata --locked` has not passed for this dependency state.
- Workspace check, test, doc and Clippy gates have not been run against the registry dependency state.
- PA-07 / PA-08 have not been run against a final lockfile-bearing commit.
- No follow-up commit has been made after the blocker was found.

Do not claim any of these validations passed.

## 5. Next steps when explicitly resumed

1. Inspect and repair the publication guard in both upstream workflows. The guard must distinguish a confirmed existing immutable version from API/network/rate-limit/server errors. Log the HTTP status and response body safely; use bounded retries for transient failures. Only a confirmed “crate/version absent” response may proceed to publication.
2. Review the workflow changes in both service repositories before rerunning publication.
3. Run the Contract-only publication workflows for the existing version `0.1.0`; do not bump versions merely to bypass the guard.
4. Confirm both crates are visible from the official crates.io API and sparse index, with version `0.1.0`.
5. Return to the existing AI-PM branch and regenerate Cargo.lock using Cargo. Verify registry source and Cargo-generated checksums for both contracts.
6. Run the full Cargo metadata/check/test/doc/Clippy gate and the applicable PA-07 / PA-08 CI.
7. Report exact commits, checksums, test results and CI evidence before any merge decision.

## 6. Constraints and authorization

- The Owner explicitly paused this work on 2026-12-08.
- **This Task is Blocked / Paused and is not active.** Recording this Task does not authorize resuming work.
- Do not restore Git `[patch.crates-io]` overrides as a workaround.
- Do not invent or manually write Cargo checksums.
- Do not publish a different crate name or bump the version to bypass the issue.
- Do not re-publish an already existing immutable version.
- Do not publish client SDK crates.
- Do not merge AI-PM #54, deploy services, publish containers or perform production rollout without separate authorization.
- Resume only after explicit Owner instruction.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **Blocked** with Authorization **Suspended**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.
