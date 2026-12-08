# Cognivance Cognition Candidates

- Status: **Draft candidates — not formal PC / ProjC / KB records**
- Prepared: 2026-12-08
- Product: **Cognivance**
- Product projects: **SEM, Artifact, Runner, AI-PM, LMMS**
- Source repository for the AI-PM project: [luqizheng/ai-pm](https://github.com/luqizheng/ai-pm)
- Inspected AI-PM source baseline: `master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`
- Authoring guidance: [Cognition Authoring Standard](../../authoring-standard.md) (currently Proposed)

This candidate set models Cognivance as the product and its five constituent projects as separate Projects. It corrects the earlier working assumption that AI-PM itself was the product.

## Product and project structure

| Level | Name | Domain | Current candidate coverage |
|---|---|---|---|
| Product | **Cognivance** | PC | Product Profile, Product Vision and proposed business-capability map |
| Project | **SEM** | ProjC | Identified as a constituent project; repository-level cognition requires its own source audit |
| Project | **Artifact** | ProjC | Identified as a constituent project; repository-level cognition requires its own source audit |
| Project | **Runner** | ProjC | Identified as a constituent project; repository-level cognition requires its own source audit |
| Project | **AI-PM** | ProjC | Repository candidate included in this set |
| Project | **LMMS** | ProjC | Identified as a constituent project; repository-level cognition requires its own source audit |

The five names and their membership under Cognivance are the confirmed product structure. The responsibility summaries in the product candidate are architectural descriptions; implementation status remains evidence-qualified.

## Candidate set

| Domain | Candidate | Intended object type | Status |
|---|---|---|---|
| PC | [Cognivance product profile and vision](pc-product-profile-and-vision.md) | `product_profile`, `product_vision`; proposed `business_capability` map | Draft candidate |
| ProjC | [AI-PM project repository cognition](projc-ai-pm-repository.md) | `repository`; technology and module candidates | Draft candidate |
| KB | [Cognivance orchestration and execution boundary](kb-orchestration-boundary.md) | `kb.document` with `doc_type=knowledge` | Draft candidate |

This is an initial slice, not a complete cognition inventory for all five projects. Separate ProjC audits and candidates are still required for SEM, Artifact, Runner and LMMS.

## Scope and authority constraints

1. **Cognivance is the Product.** AI-PM, SEM, Artifact, Runner and LMMS are five distinct Projects under that Product.
2. **PC means Product Cognition; ProjC means Project Cognition.** They are different domains and their object types must not be mixed.
3. The inspected AI-PM implementation has no Product business entity and no `product_id` on PC cognition objects. The current `product_profile` and `product_vision` singleton objects are project-scoped. Therefore this Cognivance PC content expresses the confirmed product-level semantics, but cannot yet be ingested as a correctly scoped formal PC object. This is an implementation/architecture gap, not a reason to redefine Cognivance as a Project.
4. ProjC currently models `repository`, `tech_stack` and `repository_module`. Repository facts must cite an exact source commit. A source directory or crate name alone is not sufficient to establish a stable module boundary.
5. KB Document and Memory remain project-bound in the inspected implementation. Document-to-Memory extraction is not wired. This shared Cognivance-level knowledge candidate must not be published as cross-project/shared scope until KB ownership and access semantics support it.
6. PC / ProjC formal publication remains human-governed. Candidate text, a merged documentation PR, a source audit or an agent-generated proposal is not itself a formal cognition decision or published version.
7. The ProjC `implements` relation from `repository_module` to PC `feature_module` is registered, but the production relationship-authoring entry is not fully wired. Candidate links must remain proposals until the supported authoring path and evidence are verified.

## Evidence baseline

- AI-PM repository identity and brand: [README at inspected commit](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/README.md).
- Platform/external-Agent boundary: [AGENTS.md §8](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/AGENTS.md).
- PC object taxonomy and lifecycle: [PC-01B domain model](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/docs/architecture/product-cognition/pc-01b/pc-01b-01-domain-model-and-lifecycle-v1.1.md).
- ProjC object types and formal chain: [migration 0025](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/migrations/0025_projc_domain_bootstrap.sql) and [migration 0026](https://github.com/luqizheng/ai-pm/blob/c966f7ca421691e0676ccd965f38b81b46a35fa5/migrations/0026_projc_formal_chain.sql).
- Current implementation qualifications: [AI-PM capability baseline](../../../capabilities/ai-pm-capability-baseline.md) and [Cognition / Retrieval audit](../../../capabilities/audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md).

## Next actions

- Resolve Product-level PC ownership in the domain model and supported authoring/publication API before formal Cognivance PC ingestion.
- Audit the SEM, Artifact, Runner and LMMS repositories independently and add one ProjC repository candidate per confirmed Project/repository.
- Review AI-PM repository module boundaries from source paths, public interfaces, owned data and tests before creating individual `repository_module` objects.
- Decide KB shared-knowledge ownership and access semantics before formal ingestion.
- Only after human confirmation should the appropriate domain service/API create and publish formal records.
