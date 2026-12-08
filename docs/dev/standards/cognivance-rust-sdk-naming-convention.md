# Cognivance Rust SDK Naming Convention

- Status: **Approved naming baseline**
- Version: **1.0**
- Owner: Cognivance product / architecture owner
- Scope: all Cognivance products and repositories that publish Rust crates for external consumption
- Effective date: 2026-12-08
- Maintained in: `dev-ai-om/docs/dev/standards/`

## 1. Purpose

This standard establishes one predictable public naming scheme for Cognivance Rust SDK crates. It prevents product SDKs from acquiring unrelated package names and makes ownership clear to downstream consumers.

This is a cross-repository engineering and development standard. It does not move source-code, API, implementation, CI or release authority out of each product repository, and it does not replace detailed product architecture documents.

## 2. Normative naming rule

Every Rust crate published by Cognivance for external consumption MUST use:

```text
cognivance-{product}-{domain}
```

Rules:

- `cognivance` is the fixed ecosystem prefix.
- `{product}` is the canonical, lowercase, kebab-case product slug.
- `{domain}` identifies the crate's public responsibility, such as `contract`, `client`, `types` or `protocol`.
- Use lowercase ASCII and hyphens in Cargo package names.
- Do not publish an unprefixed Cognivance SDK crate.
- Do not add the prefix mechanically to private implementation crates that are not published or exposed as SDKs.

Canonical product slugs:

| Product | Product slug | Public crate name pattern |
|---|---|---|
| Artifact | `artifact` | `cognivance-artifact-{domain}` |
| SEM | `sem` | `cognivance-sem-{domain}` |
| Runner | `runner` | `cognivance-runner-{domain}` |
| AI-PM | `ai-pm` | `cognivance-ai-pm-{domain}` |
| LMMS | `lmms` | `cognivance-lmms-{domain}` |

The table defines naming patterns, not an assertion that every listed product currently publishes a crate.

## 3. Artifact SDK baseline

The approved public Artifact SDK package names are:

| Responsibility | Cargo package name | Rust crate identifier (default) |
|---|---|---|
| Contract | `cognivance-artifact-contract` | `cognivance_artifact_contract` |
| Client | `cognivance-artifact-client` | `cognivance_artifact_client` |

The former unprefixed name `artifact-contract` is not an approved future publication name. The client package already follows the convention and remains unchanged.

## 4. SEM SDK baseline

All externally published SEM SDK crates MUST use the `cognivance-sem-{domain}` pattern.

The exact SEM package inventory and old-to-new mapping MUST be derived from the SEM repository's current manifests and crates.io publication state. Do not invent crate names or assume that every workspace member is public.

For each identified public crate:
1. Preserve its domain responsibility in the suffix.
2. Rename the Cargo package to the compliant name.
3. Update every in-scope consumer and publication reference.
4. Record the old package name, new package name, version and crates.io status in the migration report.

## 5. Cargo and Rust consistency

For each public SDK crate, the following MUST agree:

- `[package].name` in its `Cargo.toml`;
- workspace dependency declarations and package references;
- downstream dependency declarations;
- Rust imports and crate paths;
- lockfile package entries;
- publication workflow filters, package checks and dependency ordering;
- README, API usage examples, documentation and release notes.

By default, Cargo converts hyphens in a package name to underscores for the Rust crate identifier. For example, `cognivance-artifact-contract` is imported as `cognivance_artifact_contract`.

Do not use a dependency alias merely to preserve an obsolete crate identifier after a package rename. Explicit `[lib].name` overrides are also discouraged; use them only when a documented compatibility requirement justifies the divergence and the owner approves it.

Internal source directories and module names do not have to mirror the public package name. Rename them only when it improves consistency without creating unnecessary churn.

## 6. Public SDK boundary

This convention applies to crates that Cognivance intentionally publishes for external use, including SDK clients, public contracts, public protocol/types crates and other reusable public interfaces.

It does not automatically apply to:
- private workspace-only implementation crates;
- binaries and deployment-only packages not offered as SDKs;
- third-party dependencies;
- unrelated repositories or products outside Cognivance.

A crate's publication intent must be explicit in its product/repository documentation. Workspace membership alone does not make a crate a public SDK.

## 7. Rename and migration rules

A Cargo package rename is a new crates.io package identity; it does not rename or erase an already published package.

Before publishing a renamed package:

1. Inspect the old and target names on crates.io.
2. Confirm the target name is available and owned/controlled appropriately.
3. Record the target package's version independently; do not assume it inherits the old package's version history.
4. Update upstream/downstream dependency constraints and publish dependencies in a valid order.
5. Test the consumer path using the intended registry configuration.
6. Decide and document how existing consumers of the old package are informed and migrated.
7. Keep old package history intact. Do not attempt to delete or silently repurpose an existing public package.

Do not publish a placeholder, compatibility package or release merely to reserve a name unless separately approved.

## 8. CI and release requirements

Repository CI for a public SDK SHOULD verify:

- package names match this convention;
- workspace and downstream dependency references resolve;
- package metadata and examples build;
- `cargo package` succeeds for each publishable crate;
- publication checks reference the new package names;
- dependency publication order is valid.

A naming change does not itself authorize a release. Git tags, crates.io publication, container publication and GitHub Releases remain subject to the product's explicit release authorization and repository-specific release process.

## 9. Adoption and exceptions

- New Cognivance public Rust SDK crates MUST follow this convention from creation.
- Existing public SDKs that do not comply SHOULD be migrated through a separately scoped change with a complete consumer-impact assessment.
- Exceptions require explicit approval from the Cognivance product / architecture owner and must document the reason, affected packages and intended duration.
- A repository's local README or workflow MUST NOT define a conflicting public naming rule.

## 10. Change history

- 2026-12-08 — V1.0 established the ecosystem-wide `cognivance-{product}-{domain}` naming convention; Artifact and SEM SDKs are included in the initial adoption scope.
