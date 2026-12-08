# dev-ai-om

**Idevance product cognition and development operating model**

This repository is the documentation and governance home for the Idevance product family. It maintains product intent, project boundaries, cognition contracts, development governance, requirements, plans, task contracts, agent-role boundaries, decisions and supporting evidence.

It is **not** a sixth Idevance Project and is not the AI-PM implementation repository.

## Idevance product structure

Idevance is the Product. Its five Projects are:

1. AI-PM — product/project governance, requirements, planning, AI coordination, delivery and cognition governance.
2. SEM — execution orchestration, Runner identity/session coordination, dispatch and infrastructure delivery.
3. Runner — host/process supervision and external Agent process lifecycle evidence (Windows and Linux repositories).
4. Artifact — artifact metadata, immutable versions, delegation and artifact lifecycle.
5. LMMS — shared model-management and platform services, including token/JWT and file-service capabilities.

The `mcp` repository is an integration/communication component, not a sixth Project. MCP is a communication interface, not an execution runtime.

## Authority and repository map

- Product intent, product cognition and development governance: this repository.
- AI-PM implementation, database migrations, APIs, tests and CI: [Idevance/ai-pm](https://github.com/Idevance/ai-pm).
- SEM implementation and protocol: [Idevance/sem](https://github.com/Idevance/sem).
- Runner implementations: [Idevance/window-runner](https://github.com/Idevance/window-runner) and [Idevance/linux-runner](https://github.com/Idevance/linux-runner).
- Artifact implementation: [Idevance/artifact-service](https://github.com/Idevance/artifact-service).
- LMMS/platform implementation: [Idevance/infra](https://github.com/Idevance/infra).
- MCP integration: [Idevance/mcp](https://github.com/Idevance/mcp).

Markdown + Git in this repository are authoritative for product/development knowledge maintained here. Source repositories remain authoritative for implementation facts, migrations, tests, CI and releases. Audit reports pin exact source commits and distinguish implemented behavior from design, proposals and unknowns.

## Development standards

- [Development standards index](docs/dev/standards/README.md) — including the Idevance Rust SDK naming convention and Harness dispatch contract.

## Start here

- [Cognition system index](docs/cognition/README.md) — KB, Product Cognition (PC) and Project Cognition (ProjC).
- [Development management index](docs/dev/README.md)
- [Operating model](docs/dev/operating-model.md)
- [Managed Idevance Projects](docs/dev/projects/README.md)
- [AI-PM capability baseline](docs/capabilities/ai-pm-capability-baseline.md)
- [Feature development workflow](docs/governance/feature-development-workflow.md)
- [Five-Project repository status — 2026-12-08](docs/audits/2026-12-08-five-project-repository-status.md)
- [Runner source audit — 2026-12-08](docs/audits/2026-12-08-runner-source-audit.md)

## Change discipline

1. Read the relevant cognition and existing decisions before proposing a new feature.
2. Keep product intent and development specifications here; keep implementation facts in their source repositories.
3. Pin claims to exact commits, PRs, tests and CI runs.
4. Preserve identifiers and historical provenance; record brand/repository migrations explicitly.
5. A document's presence does not imply approval. Human approval remains mandatory for formal architecture decisions, permission/security boundary changes, destructive or irreversible actions, releases and final acceptance.
