# dev-ai-om

**AI-PM product definition and development operating model**

This repository is the independent home for AI-PM's product intent, development governance, requirements, plans, task contracts, agent-role boundaries, decisions and supporting evidence. It is deliberately separate from the implementation repository so specifications do not fragment across feature branches.

## Current scope

The initial migration imports the 51-file `docs/dev/` baseline from [luqizheng/ai-pm](https://github.com/luqizheng/ai-pm) master and incorporates the five-file documentation change set from source [ai-pm PR #40](https://github.com/luqizheng/ai-pm/pull/40), with Task ID and lifecycle references adapted for this repository.

- Development-management authority: `docs/dev/` in this repository.
- Product and formal architecture documents not yet migrated: remain authoritative in [ai-pm](https://github.com/luqizheng/ai-pm) until a separately reviewed migration moves them.
- Implementation authority: source code, migrations, tests and CI in [ai-pm](https://github.com/luqizheng/ai-pm).
- Linked-project implementation authority: each project's own repository and approved release.

The separation is intentional: AI-PM's intended product behavior and development contracts can continue evolving even when the current implementation is incomplete. Code reality is evidence for feasibility and gap analysis, not an automatic limit on product intent.

## Cross-repository communication protocols

- [Protocol Registry](protocol/README.md) — canonical directory for detailed communication contracts across independent Idevance repositories and programs.
- [Protocol Catalog](protocol/catalog/README.md) — discover participating programs, communication boundaries and protocol status.
- [Protocol Authoring Standard](protocol/PROTOCOL-AUTHORING-STANDARD.md) — mandatory contract content, compatibility and conformance requirements.

## Product cognition and feature development

The repository now maintains the AI-PM cognition baseline:
- [Cognition system index](docs/cognition/README.md) — KB, Product Cognition (PC) and Project Cognition (ProjC).
- [AI-PM capability baseline](docs/capabilities/ai-pm-capability-baseline.md) — initial implemented/partial/design inventory with evidence limitations.
- [Cognition loading policy](docs/cognition/loading-policy.md) — mandatory context loading for new feature work.
- [Feature development workflow](docs/governance/feature-development-workflow.md) — cognition-first discovery through acceptance.

## Start here

- [Development management index](docs/dev/README.md)
- [Operating model](docs/dev/operating-model.md)
- [Current Goal](docs/dev/goals/DEV-GOAL-001-ai-pm-self-development.md)
- [Managed projects](docs/dev/projects/README.md)
- [Task index](docs/dev/tasks/README.md)
- [Migration record](MIGRATION-2026-12-07.md)

## Document status

A file's presence does not imply approval. Respect each document's explicit status, owner confirmation, decision gates and authorization boundary. Proposed or Draft content must not be treated as an approved product or architecture contract.

## Repository workflow

This repository is mainline-only: all changes are committed directly and sequentially to `main`. Do not create branches or pull requests here. This rule is specific to `dev-ai-om`; implementation repositories follow their own approved workflows. Direct-to-main commits do not bypass document approval, Task activation or Owner authorization gates.

## Change discipline

1. Update product/development specifications here, not in arbitrary implementation branches.
2. Keep implementation facts and test evidence in the implementation repositories; link to exact commits, PRs and CI runs.
3. Preserve identifiers and provenance. Do not silently rewrite historical decisions or reports.
4. Resolve cross-document links and update indexes when moving or renaming documents.
5. Human approval remains mandatory for formal architecture decisions, permission/security boundary changes, destructive or irreversible actions, releases and final acceptance.
