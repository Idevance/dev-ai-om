# Idevance Cognition Candidates

- Status: **Documentation candidates — not formal PC / ProjC / KB records**
- Prepared: 2026-12-08
- Product: **Idevance**
- Projects: **AI-PM, SEM, Runner, Artifact, LMMS**
- Documentation authority: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om)

This register replaces the former Cognivance-branded candidate hierarchy. It is a documentation proposal for review; it does not create database objects, IDs, formal relationships, published revisions or Memories.

## Product and Project hierarchy

| Level | Name | Cognition domain | Candidate coverage |
|---|---|---|---|
| Product | **Idevance** | PC | Product Profile, Product Vision, business capability map |
| Project | **AI-PM** | ProjC | AI-PM repository and technical module facts |
| Project | **SEM** | ProjC | SEM repository and protocol/service module facts |
| Project | **Runner** | ProjC | Windows and Linux repositories as two implementations of one Project |
| Project | **Artifact** | ProjC | Artifact service repository and artifact lifecycle modules |
| Project | **LMMS** | ProjC | LMMS/platform services repository (currently named `infra`) |

`dev-ai-om` is the documentation/governance repository, not a sixth Project. `mcp` is a supporting communication integration, not a separate Project.

## Candidate coverage and evidence status

| Domain | Candidate scope | Current status |
|---|---|---|
| PC | Idevance Product Profile, Product Vision and capability map | Proposed documentation candidate; current AI-PM PC implementation has no first-class Product identity/`product_id` |
| ProjC | AI-PM repository | Existing candidate; source pin `c966f7ca421691e0676ccd965f38b81b46a35fa5` |
| ProjC | SEM repository | Candidate scope identified; refresh detailed source evidence before authoring object-level facts |
| ProjC | Runner project, Windows + Linux repositories | Source audit completed for this documentation slice; see [Runner source audit](../../../../audits/2026-12-08-runner-source-audit.md) |
| ProjC | Artifact repository | Existing source baseline pin `7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`; detailed refresh still required |
| ProjC | LMMS repository | Existing source baseline pin `5bfb5ada154feba07b3cd55aba4e191e56e7e508`; detailed refresh still required |
| KB | Product-wide architecture and responsibility knowledge | Proposed shared scope; current KB Document/Memory implementation is project-bound in the inspected AI-PM source baseline |

## Formal ingestion constraints

1. Idevance is the Product; do not model it as an ordinary AI-PM Project merely to fit current implementation.
2. PC means Product Cognition. ProjC means Project Cognition. Their object identities and lifecycles remain separate.
3. The inspected AI-PM implementation has no first-class Product entity and no `product_id` on PC cognition objects. Product-level PC is therefore not formally ingestible under the current project-scoped schema without a separately designed Product ownership/authorization/publication capability.
4. The inspected KB Document and Memory paths require a single `project_id`; product-wide/shared KB ownership and access semantics remain unresolved.
5. Project/repository facts must be pinned to exact source commits and evidence. Unknowns must remain UNKNOWN.
6. Human confirmation and the existing domain publication paths remain mandatory. Documentation candidates do not bypass approval.

## Next source-bound authoring

- Refresh the full source audit for SEM and map its formal APIs, identity and Data Channel modules.
- Refresh Artifact's delegation, metadata/version and File Service integration facts.
- Refresh LMMS service, SDK and deployed-version facts.
- Split Runner ProjC facts by Windows and Linux repository while retaining one Project identity.
- Resolve Product-level PC and product-wide KB ownership as architecture decisions before attempting formal ingestion.
