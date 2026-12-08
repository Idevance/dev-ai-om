# AI-PM Cognition Candidates

- Status: **Draft candidates — not formal PC / ProjC / KB records**
- Prepared: 2026-12-08
- Target project: AI-PM / Cognivance
- Source repository: [luqizheng/ai-pm](https://github.com/luqizheng/ai-pm)
- Inspected source baseline: `master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`
- Authoring guidance: [Cognition Authoring Standard](../../authoring-standard.md) (currently Proposed)

This directory contains evidence-backed candidate content for the AI-PM project. It is a documentation preparation layer only. It does not create database rows, assign canonical object UUIDs, approve product decisions, publish cognition versions, or change any implementation repository.

## Candidate set

| Domain | Candidate | Intended object type | Status |
|---|---|---|---|
| PC | [AI-PM product profile and vision](pc-product-profile-and-vision.md) | `product_profile`, `product_vision`; proposed `business_capability` map | Draft candidate |
| ProjC | [AI-PM repository cognition](projc-repository.md) | `repository`; technology and module candidates | Draft candidate |
| KB | [AI-PM orchestration and execution boundary](kb-orchestration-boundary.md) | `kb.document` with `doc_type=knowledge` | Draft candidate |

## Scope and authority constraints

1. **PC means Product Cognition; ProjC means Project Cognition.** They are different domains and their object types must not be mixed.
2. The inspected implementation has no Product business entity and no `product_id` on PC cognition objects. The `product_profile` and `product_vision` singleton objects are currently project-scoped. Therefore the PC candidates here are scoped to the AI-PM project instance; they do not claim product-wide or cross-project authority.
3. ProjC currently models `repository`, `tech_stack` and `repository_module`. Repository facts must cite an exact source commit. A source directory or crate name alone is not sufficient to establish a stable module boundary.
4. KB Document and Memory remain project-bound in the inspected implementation. Document-to-Memory extraction is not wired. These candidates do not imply Team-wide KB ownership or automatic Memory creation.
5. PC / ProjC formal publication remains human-governed. Candidate text, a merged documentation PR, a source audit or an agent-generated proposal is not itself a formal cognition decision or published version.
6. The ProjC `implements` relation from `repository_module` to PC `feature_module` is registered, but the production relationship-authoring entry is not fully wired. Candidate links must remain proposals until the supported authoring path and evidence are verified.

## Evidence baseline

- AI-PM repository identity and brand: [README at inspected commit](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/README.md).
- Platform/external-Agent boundary: [AGENTS.md §8](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/AGENTS.md).
- PC object taxonomy and lifecycle: [PC-01B domain model](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/architecture/product-cognition/pc-01b/pc-01b-01-domain-model-and-lifecycle-v1.1.md).
- ProjC object types and formal chain: [migration 0025](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/migrations/0025_projc_domain_bootstrap.sql) and [migration 0026](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/migrations/0026_projc_formal_chain.sql).
- Current implementation qualifications: [AI-PM capability baseline](../../../capabilities/ai-pm-capability-baseline.md) and [Cognition / Retrieval audit](../../../capabilities/audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md).

## Review and next actions

- Verify every candidate claim against the linked source and exact commit.
- Resolve the project-scoped versus product-wide PC authority question through the appropriate product/architecture decision; do not silently reinterpret the current schema.
- Use the existing `knowledge` document type; confirm the final document identity and publication path before formal ingestion.
- Review ProjC module boundaries from source paths, public interfaces, owned data and tests before creating individual `repository_module` objects.
- Only after human confirmation should the appropriate domain service/API create and publish formal records.
