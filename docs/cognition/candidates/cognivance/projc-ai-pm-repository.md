# ProjC Candidate — AI-PM Project Repository

- Status: **Draft candidate — awaiting source-boundary review**
- Domain: Project Cognition (ProjC)
- Product: **Cognivance**
- Project: **AI-PM** (one of five Cognivance Projects)
- Object type: `repository` (existing canonical ProjC type)
- Repository: [luqizheng/ai-pm](https://github.com/luqizheng/ai-pm)
- Default branch: `master`
- Observed commit: [`c966f7ca421691e0676ccd965f38b81b46a35fa5`](https://github.com/luqizheng/ai-pm/commit/c966f7ca421691e0676ccd965f38b81b46a35fa5)
- Last verified: 2026-12-08

> This is a repository cognition candidate for the AI-PM Project, not a formal ProjC object. No UUID or published version is asserted. The GitHub repository is not the Cognivance Product itself.

## 1. Product and Project placement

Cognivance is the Product. AI-PM is one of its five Projects, alongside SEM, Artifact, Runner and LMMS. This candidate describes only the AI-PM Project's technical repository.

The `ai-pm` repository is the primary implementation repository for the AI-PM Project. Its source code, migrations, API behavior, automated tests and CI are authoritative for AI-PM implementation facts.

The repository was formerly named `smark-pm`; its GitHub repository identity and history were retained while internal product branding moved to Cognivance. Do not treat the rebrand or repository split as the beginning of the platform's history.

## 2. Scope and non-goals

### In scope

- Rust Cargo workspace and core domain/application/infrastructure services.
- PostgreSQL schema and migrations.
- HTTP API and embedded AI-PM MCP control surface.
- AI-PM background workers and Run control-plane services.
- Frontend application and product-facing workflows.
- Integration adapters for SEM, Artifact Service and LMMS.
- Legacy standalone `apps/ai-pm-runner` client/distribution surfaces that remain present on the observed default branch.

### Out of scope

- Cognivance product-wide PC semantics; those belong to the Product-level PC candidate.
- SEM's execution orchestration service and Runner Data Channel implementation.
- Linux and Windows Runner host/process supervision implementations.
- Artifact Service's own API, worker and artifact lifecycle.
- LMMS identity and File Service implementation.
- SMARK-MCP gateway implementation; it is a separate repository and product boundary.

These Projects retain their own source authority. An AI-PM SDK dependency or adapter does not transfer ownership of an external service implementation.

## 3. Observed technology and repository structure

| Claim | Evidence | Verification scope | Qualification |
|---|---|---|---|
| Rust workspace | Root `Cargo.toml`, workspace resolver 2, wildcard members `crates/*` and `apps/*` | Source inspected at exact commit | Workspace membership is broader than the small list below; do not infer all modules from this summary |
| Rust 2021 | `[workspace.package]` in root `Cargo.toml` | Source present | Applies to workspace packages |
| Async/API stack | Workspace dependencies include Tokio and Axum 0.8 | Manifest inspected | Dependency declaration does not prove every crate uses each dependency |
| Persistence | SQLx 0.8 with PostgreSQL support; migrations under `migrations/` | Manifest and migration paths inspected | Runtime database configuration/deployment not independently verified here |
| MCP SDK | `rmcp` 3.8 with server/transport features | Manifest inspected | AI-PM embedded MCP is not the separate SMARK-MCP gateway |
| Internal service SDKs | SEM SDK/protocol 0.1, Artifact client 0.1 and LMMS 1.9.0 packages are declared from the internal Kellnr registry | Root manifest and lockfile inspected | Package resolution is not proof of full bilateral E2E or deployed service compatibility |

### Candidate module inventory — requires finer review

The workspace search identifies core crates including `pm-domain`, `pm-application`, `pm-infrastructure`, `pm-ai` and `pm-mcp`, plus application packages including `pm-api`, `pm-worker`, `ai-pm-worker` and `ai-pm-runner`.

These names are discovery evidence only. Before creating separate `repository_module` objects, inspect each module's public entry points, owned data, source paths, contracts, dependencies, tests and lifecycle responsibility. Do not create a ProjC module merely because a crate or directory exists.

## 4. Architecture and integration boundaries

- AI-PM owns project/product management workflows, requirements and design governance, Task planning, AI coordination, Run control-plane state, business approvals and delivery/review/acceptance governance.
- AI-PM exposes its current embedded MCP surface at `/mcp`; the inspected audit identifies 26 registered tools and separate human JWT / Runner Client Registry credential channels.
- AI-PM consumes SEM SDK/protocol for Platform-side submit/sync/release integration. This does not establish the SEM Runner Data Channel or a complete real Runner execution path.
- AI-PM consumes Artifact Service client functionality and exposes the publisher/JWKS integration path. The inspected baseline records a missing persisted delegation issuance/revocation ledger as a production-hardening gap.
- AI-PM consumes LMMS JWT/File Service SDK capabilities. Internal package resolution does not by itself prove public GitHub Release publication or deployed service compatibility.
- The old worker-local process executor is retired, but the standalone `apps/ai-pm-runner` application and distribution surfaces remain on the inspected default branch. Do not claim that the legacy Runner application has been fully removed.
- SMARK-MCP remains a separate gateway repository. Its Draft shell is not a usable replacement for AI-PM's embedded `/mcp` path.

## 5. Verification and known limitations

- Source baseline is the exact default-branch commit stated above.
- The current AI-PM Actions query returned no workflow runs for this SHA; no CI pass is claimed.
- The six audit reports in `dev-ai-om/docs/capabilities/audits/` provide route/service/migration/test and cross-repository evidence, with explicit unverified areas.
- No live database, browser E2E, deployed runtime, host Runner execution or release acceptance was performed as part of this candidate preparation.
- ProjC formalization has repository/tech-stack/repository-module object types and a human-governed proposal/publication chain. Relationship authoring's production entry and the recorded revision immutability asymmetry remain open qualifications.

## 6. Candidate relationships

| Relation | Candidate target | Status |
|---|---|---|
| Product membership | Cognivance Product | Confirmed product structure; formal PC/ProjC relationship requires supported domain representation |
| `depends_on` | Other ProjC repository/module objects | Do not create until module boundaries and endpoints are verified |
| `implements` | PC `feature_module` | Registered relationship type, but no production relationship-authoring entry is fully wired; keep as proposal |
| References KB | Relevant published technical knowledge revisions | Use exact KB revision references only after publication and supported relationship validation |

## 7. Provenance and maintenance

- Product: Cognivance
- Project: AI-PM
- Repository: `luqizheng/ai-pm`
- Branch / commit: `master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`
- Inspected files: root `README.md`, `AGENTS.md`, `Cargo.toml`, `migrations/0025_projc_domain_bootstrap.sql`, `migrations/0026_projc_formal_chain.sql`, and the cited architecture/audit records.
- Next review trigger: default-branch movement, workspace/module boundary changes, SDK/protocol changes, Runner migration, or a new formal ProjC publication.

No ProjC object or relationship has been created or published by this document.
