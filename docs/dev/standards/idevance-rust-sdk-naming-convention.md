# Idevance Rust SDK Naming Convention

- Status: **Approved naming baseline; repository adoption in progress**
- Version: **1.0**
- Owner: Idevance product / architecture owner
- Scope: externally published Rust SDK crates owned by Idevance Projects
- Effective date: 2026-12-08
- Maintained in: `dev-ai-om/docs/dev/standards/`

## 1. Purpose

This standard establishes a predictable public naming scheme for Idevance Rust SDK crates. It makes package ownership visible to downstream consumers and keeps public package/import names aligned across the product family.

This is a cross-project engineering standard. It does not move source-code, API, implementation, CI or release authority out of each Project repository.

## 2. Normative naming rule

Every Rust crate published by Idevance for external consumption MUST use:

```text
idevance-{product}-{domain}
```

Rules:

- `idevance` is the fixed product-family prefix.
- `{product}` is the canonical lowercase kebab-case Project slug.
- `{domain}` identifies the crate's public responsibility, such as `contract`, `client`, `protocol` or `sdk`.
- Use lowercase ASCII and hyphens in Cargo package names.
- Do not publish an unprefixed Idevance-owned SDK crate.
- Do not add the prefix mechanically to private implementation crates that are not published or exposed as SDKs.

Canonical Project slugs:

| Project | Slug | Public crate pattern |
|---|---|---|
| Artifact | `artifact` | `idevance-artifact-{domain}` |
| SEM | `sem` | `idevance-sem-{domain}` |
| Runner | `runner` | `idevance-runner-{domain}` |
| AI-PM | `ai-pm` | `idevance-ai-pm-{domain}` |
| LMMS | `lmms` | `idevance-lmms-{domain}` |

The table defines naming patterns, not an assertion that every Project currently publishes a Rust SDK.

## 3. Current Artifact SDK mapping

| Responsibility | Historical package | Target package | Default Rust import |
|---|---|---|---|
| Contract | `artifact-contract` | `idevance-artifact-contract` | `idevance_artifact_contract` |
| Client | `cognivance-artifact-client` | `idevance-artifact-client` | `idevance_artifact_client` |

Implementation evidence: [Idevance/artifact-service#36](https://github.com/Idevance/artifact-service/pull/36), currently open and not merged. The PR updates package metadata, downstream dependencies/imports, lockfile, release workflow, package checks and integration docs. It reports successful CI for the PR head.

The PR preserves the contract-before-client publication order. A package rename does not itself publish either crate.

## 4. Current SEM SDK mapping

| Responsibility | Historical package | Target package | Default Rust import |
|---|---|---|---|
| Protocol | `cognivance-sem-protocol` | `idevance-sem-protocol` | `idevance_sem_protocol` |
| SDK | `cognivance-sem-sdk` | `idevance-sem-sdk` | `idevance_sem_sdk` |

Implementation evidence: [Idevance/sem#36](https://github.com/Idevance/sem/pull/36), currently open and not merged. The PR updates both public SDK crate directories, Cargo package names, workspace references, consumers, locks, internal publication script and documentation. It reports successful SEM Protocol Contract Validation, SDKs and CI workflows.

Internal SEM workspace crates (`sem-server`, `sem-domain`, `sem-protocol`, `sem-application`, `sem-infrastructure`) are not public SDK packages and remain outside this naming rule.

The TypeScript npm package `@cognivance-sem/ops-client` is not a Rust SDK and was explicitly left unchanged by SEM PR #36. It is a separate branding migration decision.

## 5. Cargo and Rust consistency

For each public SDK crate, the following MUST agree:

- `[package].name` in its `Cargo.toml`;
- workspace dependency declarations and package references;
- downstream dependency declarations;
- Rust imports and crate paths;
- lockfile package entries;
- publication workflow filters, package checks and dependency ordering;
- README, API usage examples, documentation and release notes.

Cargo converts hyphens in a package name to underscores for the default Rust crate identifier. For example, `idevance-artifact-contract` is imported as `idevance_artifact_contract`.

Do not use a dependency alias merely to preserve an obsolete crate identifier after a package rename. Explicit `[lib].name` overrides are discouraged; use them only when a documented compatibility requirement justifies the divergence and the owner approves it.

Internal source directories and module names do not have to mirror the public package name. Rename them only when it improves consistency without creating unnecessary churn.

## 6. Public SDK boundary

This convention applies to crates intentionally published for external use: SDK clients, public contracts, protocol/types crates and other reusable public interfaces.

It does not automatically apply to:
- private workspace-only implementation crates;
- binaries and deployment-only packages not offered as SDKs;
- third-party dependencies;
- TypeScript/npm packages;
- unrelated repositories outside Idevance.

A crate's publication intent must be explicit in its Project/repository documentation. Workspace membership alone does not make a crate a public SDK.

## 7. Rename and migration rules

A Cargo package rename is a new crates.io package identity; it does not rename or erase an already published package.

Before publishing a renamed package:

1. Inspect the old and target names on crates.io.
2. Confirm the target name is available and owned/controlled appropriately.
3. Record the target package's version independently; do not assume it inherits the old package's version history.
4. Update upstream/downstream dependency constraints and publish dependencies in a valid order.
5. Test the consumer path using the intended registry configuration.
6. Decide and document how existing consumers of the old package are informed and migrated.
7. Keep old package history intact. Do not delete or silently repurpose an existing public package.

Do not publish a placeholder, compatibility package or release merely to reserve a name unless separately approved.

## 8. Consumer migration

AI-PM's main branch at the current source pin still references the historical package names. The branch `fix/idevance-sdk-dependencies` is 4 commits ahead of AI-PM `master` and updates the consumer manifests, lockfile, imports and integration docs to `idevance-*` names. It currently uses temporary `[patch.crates-io]` source bridges pinned to source commits until the renamed SDK packages are published.

The consumer branch is not yet an open PR in the captured repository snapshot. Before merging it:

- confirm SEM #36 and Artifact #36 are merged and their new package publication/registry paths are available, or retain the temporary source bridge under explicit review;
- verify all imports and Cargo.lock entries;
- remove temporary `[patch.crates-io]` entries only after the published packages are resolvable;
- run AI-PM workspace CI on the exact proposed consumer commit.

## 9. CI and release requirements

Repository CI for a public SDK SHOULD verify:

- package names match this convention;
- workspace and downstream dependency references resolve;
- package metadata and examples build;
- `cargo package` succeeds for each publishable crate;
- publication checks reference the new package names;
- dependency publication order is valid.

A naming change does not itself authorize a release. Git tags, crates.io publication, container publication and GitHub Releases remain subject to explicit release authorization and each repository's release process.

## 10. Adoption and exceptions

- New Idevance public Rust SDK crates MUST follow this convention from creation.
- Existing public SDKs that do not comply SHOULD be migrated through a separately scoped change with a complete consumer-impact assessment.
- Exceptions require explicit approval from the Idevance product / architecture owner and must document the reason, affected packages and intended duration.
- A repository's local README or workflow MUST NOT define a conflicting public naming rule.

## 11. Change history

- 2026-12-08 — V1.0 adopts `idevance-{product}-{domain}` after the product-family rename. SEM #36 and Artifact #36 are the first implementation migrations; AI-PM consumer migration is tracked separately.
