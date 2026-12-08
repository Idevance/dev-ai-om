# Idevance Five-Project Repository Status — 2026-12-08

- Status: **Repository/PR/CI inventory snapshot**
- Product: Idevance
- Documentation authority: `Idevance/dev-ai-om`
- Captured: 2026-12-08
- Limitation: this is not a deployment, security or end-to-end acceptance report.

## 1. Product and repository map

| Project | Repository | Default branch | Current source pin |
|---|---|---|---|
| AI-PM | [Idevance/ai-pm](https://github.com/Idevance/ai-pm) | `master` | `c966f7ca421691e0676ccd965f38b81b46a35fa5` |
| SEM | [Idevance/sem](https://github.com/Idevance/sem) | `main` | `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` |
| Runner / Windows | [Idevance/window-runner](https://github.com/Idevance/window-runner) | `main` | `1203a07472177485f56e3d086225e2fc8f06b460` |
| Runner / Linux | [Idevance/linux-runner](https://github.com/Idevance/linux-runner) | `main` | `59380b34a1fdeb2d187099718250fb8d8927a37e` |
| Artifact | [Idevance/artifact-service](https://github.com/Idevance/artifact-service) | `main` | `7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4` |
| LMMS | [Idevance/infra](https://github.com/Idevance/infra) | `main` | `5bfb5ada154feba07b3cd55aba4e191e56e7e508` |

Supporting repository: [Idevance/mcp](https://github.com/Idevance/mcp) is an integration/communication component, not a sixth Project. [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om) is the documentation/governance repository, also not a Project.

## 2. Open PR and CI snapshot

| Project / repo | Open PR | Scope / state | CI evidence observed |
|---|---|---|---|
| AI-PM | No open PR returned | Branch `fix/idevance-sdk-dependencies` exists; compare reports 4 commits ahead of `master`, 0 behind. It changes Cargo dependencies/lockfile and consumers to `idevance-*` packages, with temporary `[patch.crates-io]` source bridges until the SDKs are published. No PR has been opened for this branch in the current snapshot. | No CI run verified for this unsubmitted branch. |
| SEM | [#36](https://github.com/Idevance/sem/pull/36) | Open, non-Draft; renames public Rust SDK crates to `idevance-sem-protocol` and `idevance-sem-sdk`. Other Runner Data Channel and identity PRs remain Draft (#9, #20, #22–#26, #28, #33, #35). | PR #36: SEM Protocol Contract Validation, SDKs and CI workflows all completed successfully. Main source pin also has two successful CI runs. |
| Artifact | [#36](https://github.com/Idevance/artifact-service/pull/36) | Open, non-Draft; renames public SDK crates to `idevance-artifact-contract` and `idevance-artifact-client`. [#35](https://github.com/Idevance/artifact-service/pull/35) is open, non-Draft, correcting readiness reporting of actual storage mode. PR #34's public distribution migration is merged. | PR #36: svg browser differential and CI workflows completed successfully. PR #35: one CI run succeeded and one was cancelled; do not describe all runs as green. Main source pin has a successful CI run. |
| Runner / Windows | No open PR returned | REWRITE-01 local Desktop Agent/Supervisor implementation is reported complete; SEM and AI-PM integration gates remain. | No latest-HEAD CI run/status was returned in this snapshot; 232 tests are reported by the repository implementation disposition, not newly verified as latest-HEAD CI. |
| Runner / Linux | No open PR returned | LNX-07 launch-before-exec and cgroup v2 containment implementation has real-kernel acceptance evidence; systemd service-level acceptance and SEM integration remain open. | One successful Linux process core workflow on audited main SHA; report records four real-kernel cgroup v2 acceptance tests passing. |
| LMMS | No open PR returned | Repository identity remains `Idevance/infra`; Project-facing LMMS identity alignment remains a documentation/repository naming item. | Four workflows on the audited main SHA succeeded: OpenAPI Generation Validation, Database Dialect Matrix, Logic Tests (no infra), Core Rust Crate Tests. |

This is a point-in-time snapshot from the connected GitHub repository/PR/workflow data. PR states and CI outcomes can change after capture.

## 3. SDK rename migration

The product rename has moved the public Rust SDK target prefix from the historical `cognivance-` namespace to `idevance-`.

| Project | Historical package names | Target package names | Current implementation state |
|---|---|---|---|
| SEM | `cognivance-sem-protocol`, `cognivance-sem-sdk` | `idevance-sem-protocol`, `idevance-sem-sdk` | SEM PR #36 open; CI successful |
| Artifact | `artifact-contract`, `cognivance-artifact-client` | `idevance-artifact-contract`, `idevance-artifact-client` | Artifact PR #36 open; CI successful |
| AI-PM consumers | Old SEM/Artifact imports and dependency names | `idevance-sem-*`, `idevance-artifact-client` | Branch `fix/idevance-sdk-dependencies` is 4 commits ahead / 0 behind; not yet a PR |

These are independent repository changes. Do not merge consumers ahead of the corresponding package changes without the temporary source patch/registry plan. Do not publish crates or create releases merely because rename PR CI is green. The npm package `@cognivance-sem/ops-client` is not a Rust SDK and remains outside the current Rust crate rename scope documented by SEM PR #36.

## 4. AI-PM CI blocker — LMMS Digua registry policy

At AI-PM PR #49 head `3fb3d979c174d454055cb62e4051a435fc12fee2`, both PA-07 and PA-08 completed with failure:

- PA-07: [run 48007560993](https://github.com/Idevance/ai-pm/actions/runs/48007560993)
- PA-08: [run 48007560906](https://github.com/Idevance/ai-pm/actions/runs/48007560906)

The failures are not caused by the Idevance SDK package rename itself:

1. Cargo on GitHub-hosted Linux and Windows runners cannot reach the private Kellnr endpoint `192.168.2.12:16444`; `digua_common_jwt` resolution fails before compilation/tests can run.
2. PA-08 also has a deterministic policy mismatch: `pa08-registry-portability.yml` asserts that `digua_common_jwt`, `digua_common_consul`, `digua_file_sdk` and `digua_http_client` resolve from crates.io, while the current workspace manifest and `.cargo/config.toml` explicitly configure the 1.9.0 Digua dependencies to use the private `kellnr` registry.
3. The PA-07 workflow comment says PA08-01 migrated Digua dependencies to public crates.io, but the current manifests and lockfile do not reflect that migration.

The same PA-08 failure is present on earlier `master` push runs (including commits `cfb75f6` and `8e8e22a`); PA-07 also has earlier failed push runs. This is a pre-existing CI/registry-policy problem, not introduced by PR #49.

### Separate owner decision required

Two valid directions exist:

- **Keep Digua private on Kellnr (recommended for now):** preserve LMMS package visibility and update the CI contract so registry-dependent builds run on a network-capable self-hosted runner; public-registry validation should cover only the public Idevance SDK packages.
- **Publish Digua 1.9.x publicly:** coordinate LMMS package publication, consumer manifests/lockfiles, release ownership and compatibility first; then update PA-07/PA-08 acceptance to match. This is a separate public package release decision, not a branding migration.

Do not silently publish Digua crates or claim PR #49 CI is green. AI-PM #49 remains blocked on this registry-policy decision and the pre-existing CI infrastructure mismatch.

## 5. Public brand-alignment PRs

The public-facing README updates are isolated from internal technical identifiers and are proposed through separate PRs:

| Repository | PR | Change |
|---|---|---|
| AI-PM | [#49](https://github.com/Idevance/ai-pm/pull/49) | Public Idevance identity, five-Project hierarchy and SDK consumer dependency switch |
| SEM | [#36](https://github.com/Idevance/sem/pull/36) | Idevance SEM public README identity, included with Rust SDK rename |
| Artifact | [#36](https://github.com/Idevance/artifact-service/pull/36) | Idevance Artifact Service public README identity, included with Rust SDK rename |
| Runner / Windows | [#11](https://github.com/Idevance/window-runner/pull/11) | Windows Runner public README identity |
| Runner / Linux | [#20](https://github.com/Idevance/linux-runner/pull/20) | Linux Runner public README identity |
| LMMS | [#72](https://github.com/Idevance/infra/pull/72) | LMMS Project public README identity |
| MCP integration | [#11](https://github.com/Idevance/mcp/pull/11) | Idevance MCP supporting-integration identity; not a sixth Project |

These PRs do not rename internal package scopes, Compose project names, service IDs, namespaces, database objects, deployment resources or historical document paths. README-only changes are not a release or deployment.

## 6. Brand migration residuals

The Organization/repository mapping is now Idevance, and the SDK migration PRs use the `idevance-` prefix. Product-facing source documentation is not yet fully aligned:

| Repository | Current default-branch evidence | Residual |
|---|---|---|
| AI-PM | README heading and product description still say Cognivance; main Cargo dependencies still use historical `cognivance-sem-*` and `cognivance-artifact-client` names | AI-PM consumer migration exists on `fix/idevance-sdk-dependencies`, 4 commits ahead / 0 behind, not yet a PR |
| SEM | README still uses Cognivance brand and former personal-account repository paths; main workspace still references historical SDK crate names | PR #36 renames SDK crates, but its scope explicitly leaves brand prose and the TypeScript package `@cognivance-sem/ops-client` unchanged |
| Artifact | README still uses Cognivance brand/former repository paths; main Cargo repository metadata and SDK names remain historical | PR #36 updates SDK package/import/repository metadata; it intentionally leaves compose project name, OpenAPI title and historical docs for a separate branding pass |
| Runner / Windows | README title remains `smark-window-runner` | Product-facing repository documentation needs Idevance identity alignment |
| Runner / Linux | README title remains `smark-linux-runner` and refers to the Cognivance ecosystem | Product-facing repository documentation needs Idevance identity alignment |
| LMMS | Repository is `infra`; README still describes generic “Coder Micro Services” | Project identity and README alignment remain open |

These are observed documentation/metadata facts, not a statement that every internal identifier must be renamed.

### Recommended migration boundary

- **Align now:** public README/product descriptions, organization/repository links, published Rust SDK package names/imports, external integration documentation and release-facing package metadata.
- **Preserve unless separately approved:** internal service IDs, database schemas/table names, Docker Compose project names, private workspace crate names, historical migration IDs, npm package scopes and deployment resource names where renaming creates compatibility or operational risk.
- **Require an explicit impact review:** any identifier used by deployed consumers, persistent data, automation, DNS, package registries or operator runbooks.

This boundary is a recommendation, not a completed architecture decision. The product owner must confirm whether the Idevance rebrand is documentation/public SDK only or also includes internal technical identifiers.

## 7. Important distinctions

- A source pin identifies what was inspected; it is not a release version.
- An open PR is not merged implementation, even when its CI is green.
- A successful workflow proves only the checks that workflow ran.
- A local/manual acceptance report is not a deployed service or cross-project E2E.
- The current source pins do not establish that the deployed service versions match the repositories.
- Product-level PC and product-wide KB ownership remain architecture gaps in the inspected AI-PM implementation.

## 8. Next work

1. Complete independent review and merge decisions for SEM #36 and Artifact #36; then publish the new package identities under the separately approved release process.
2. Open/review the AI-PM consumer dependency branch after confirming both SDK publication/registry readiness and the temporary `[patch.crates-io]` removal plan.
3. Revalidate Artifact #35 and its readiness behavior before claiming the readiness report gap is closed.
4. Continue SEM Runner Data Channel/identity contract reviews, then implement and test Windows/Linux clients against the ratified contracts.
5. Complete Linux systemd `Delegate=yes` service acceptance and Windows real-machine operator click-through evidence.
6. Refresh LMMS source/deployment compatibility and the remaining ProjC candidate evidence.
