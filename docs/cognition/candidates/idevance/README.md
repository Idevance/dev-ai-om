# Idevance Cognition Candidates

- Status: **Documentation candidates — not formal PC / ProjC / KB records**
- Prepared: 2026-12-08
- Product: **Idevance**
- Projects: **AI-PM, SEM, Runner, Artifact, LMMS**
- Documentation authority: [Idevance/dev-ai-om](https://github.com/Idevance/dev-ai-om)

This register replaces the former Cognivance-branded candidate hierarchy. It is a documentation proposal for review; it does not create database objects, IDs, formal relationships, published revisions or Memories.

## Product and Project hierarchy

| Level | Name | Cognition domain | Candidate |
|---|---|---|---|
| Product | **Idevance** | PC | [Product Profile and Vision](pc-product-profile-and-vision.md) |
| Project | **AI-PM** | ProjC | [AI-PM repository](projc-ai-pm-repository.md) |
| Project | **SEM** | ProjC | [SEM repository](projc-sem-repository.md) |
| Project | **Runner** | ProjC | [Windows and Linux repositories](projc-runner-repositories.md) |
| Project | **Artifact** | ProjC | [Artifact repository](projc-artifact-repository.md) |
| Project | **LMMS** | ProjC | [LMMS repository](projc-lmms-repository.md) |

`dev-ai-om` is the documentation/governance repository, not a sixth Project. `mcp` is a supporting communication integration, not a separate Project.

## Knowledge candidate

- [Idevance Project and Execution Boundaries](kb-orchestration-boundary.md) — reusable cross-Project ownership and execution-boundary knowledge candidate. It is not a published KB Document Revision or Memory.

## Candidate coverage and evidence status

| Domain | Candidate scope | Current status |
|---|---|---|
| PC | Idevance Product Profile, Product Vision and capability map | Proposed documentation candidate; current AI-PM PC implementation has no first-class Product identity/`product_id` |
| ProjC | AI-PM | Source pin `c966f7ca421691e0676ccd965f38b81b46a35fa5`; detailed candidate included |
| ProjC | SEM | Source pin `4c4bce7038d1d67b49fdea13e74bf94ce85810a9`; detailed candidate included |
| ProjC | Runner | Windows and Linux source pins in the candidate; fresh source audit recorded |
| ProjC | Artifact | Source pin `7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`; detailed candidate included |
| ProjC | LMMS | Source pin `5bfb5ada154feba07b3cd55aba4e191e56e7e508`; detailed candidate included |
| KB | Product-wide architecture and responsibility knowledge | Proposed shared scope; current KB Document/Memory implementation is project-bound in the inspected AI-PM source baseline |

Additional evidence:
- [Five-Project repository/PR/CI status — 2026-12-08](../../../audits/2026-12-08-five-project-repository-status.md)
- [Runner source audit — 2026-12-08](../../../audits/2026-12-08-runner-source-audit.md)

## Formal ingestion constraints

1. Idevance is the Product; do not model it as an ordinary AI-PM Project merely to fit current implementation.
2. PC means Product Cognition. ProjC means Project Cognition. Their object identities and lifecycles remain separate.
3. The inspected AI-PM implementation has no first-class Product entity and no `product_id` on PC cognition objects. Product-level PC is therefore not formally ingestible under the current project-scoped schema without a separately designed Product ownership/authorization/publication capability.
4. The inspected KB Document and Memory paths require a single `project_id`; product-wide/shared KB ownership and access semantics remain unresolved.
5. Project/repository facts must be pinned to exact source commits and evidence. Unknowns must remain UNKNOWN.
6. Human confirmation and the existing domain publication paths remain mandatory. Documentation candidates do not bypass approval.

## Next source-bound authoring and architecture work

- Independently review the five ProjC candidates and validate each repository/module boundary.
- Resolve Product-level PC ownership and publication before attempting formal Product cognition ingestion.
- Resolve product-wide KB ownership, visibility, references and authorization before attempting shared KB ingestion.
- Add typed PC capability ↔ ProjC module `implements` relationships only through the approved authoring/evidence/publication path.
- Keep KB references tied to exact revisions; do not treat KB publication as automatic PC/ProjC publication.

No formal PC, ProjC or KB record has been created or published by this candidate set.
