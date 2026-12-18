# dev-ai-om

**AI-PM product definition and development operating model**

This repository is the independent home for AI-PM's product intent, development governance, requirements, plans, task contracts, agent-role boundaries, decisions and supporting evidence. It is deliberately separate from the implementation repository so specifications do not fragment across feature branches.

## Current scope

The initial migration imports the 51-file `result/开发/` baseline from [luqizheng/ai-pm](https://github.com/luqizheng/ai-pm) master and incorporates the five-file documentation change set from source [ai-pm PR #40](https://github.com/luqizheng/ai-pm/pull/40), with Task ID and lifecycle references adapted for this repository.

- Development-management authority: `result/开发/` in this repository.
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
- [Cognition system index](result/认知/README.md) — KB, Product Cognition (PC) and Project Cognition (ProjC).
- [AI-PM capability baseline](result/能力/AI-PM-capability-基线.md) — initial implemented/partial/design inventory with evidence limitations.
- [Cognition loading policy](result/认知/加载-策略.md) — mandatory context loading for new feature work.
- [Feature development workflow](result/治理/feature-开发-workflow.md) — cognition-first discovery through acceptance.

## Start here

- [Development management index](result/开发/README.md)
- [Operating model](result/开发/运行-模型.md)
- [Current Goal](result/开发/目标/DEV-目标-001-AI-PM-自身-开发.md)
- [Managed projects](result/开发/项目/README.md)
- [Task index](result/开发/任务/README.md)
- [Migration record](迁移-2026-12-07.md)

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
