# PC / ProjC Canonical Domain Naming — Cross-Repository Audit

- Date: 2026-12-16
- Status: **READ-ONLY AUDIT — AI-PM blockers confirmed; other repositories partially scoped**
- Governing decision: [PC / ProjC Domain Naming Owner Decision Record](../decisions/PC-PROJC-DOMAIN-NAMING-OWNER-DECISION-RECORD-2026-12-16.md)
- Governing repository: `Idevance/dev-ai-om`
- Audit type: default-branch source/document inspection; no code, schema, migration, test or runtime changes.

## 1. Canonical target

Exactly two Cognition domains:

| Domain | DomainRef wire value | Owner anchor | Physical direction |
|---|---|---|---|
| Product Cognition (PC) | `pc` | `(tenant_id, product_id)` | Separate Product-owned namespace, provisionally `pcprod.*` under approved P-1 |
| Project Cognition (ProjC) | `projc` | `(tenant_id, project_id)` | Project-owned ProjC model, currently `projc.*` |

There is no third PC-J domain. The four-field DomainRef wire shape remains `target_domain`, `target_type`, `target_id`, `target_revision_id` (the actual field name in `kb-pc-contracts`; not `revision_context`).

Important orthogonality:
- `DomainRef.target_domain` identifies the referenced object domain.
- `relationship_type.owner_domain` identifies the authority that confirms/publishes that relationship. In current ProjC migration 0026, `owner_domain='project_cognition'` means ProjC relationship authority. Do not mechanically rename this value as though it were a DomainRef target.
- `source_kind='product_cognition'` in `projc.source` means the source points to a Product Cognition object; it is not itself a DomainRef target-domain value. Its resolver target must be changed to the Product PC read port, but the source-kind label need not be renamed merely because DomainRef changes.
- Legacy `ai.cognition_item` is a distinct legacy project-cognition object path; do not silently equate it with the canonical ProjC aggregate.

## 2. Repository baselines and evidence limits

| Repository | Default branch baseline | Audit coverage |
|---|---|---|
| `Idevance/dev-ai-om` | `main@cefa0689b08ff0584d1ccbed7d4fac39225a8071` before this report | Central decisions/designs/register reviewed |
| `Idevance/ai-pm` | `master@f040e94126f29132b48e8d1fde293a328c12ec42` | Code, migrations, API handlers, tests/docs search and targeted source reads |
| `Idevance/ai-pm-frontend` | `main@e1fd14785a2d745d8ce3148ace152257813edd3b` | Repository tree, AGENTS/README and targeted API client reads |
| `Idevance/mcp` | `main@232543fb6aa7d640284eaa7d94b255d287cfbe5a` | Full small repository tree, AGENTS/README and cognition-related upstream contract/capability docs |
| `Idevance/sem` | `main@147950fc7f217a43a7940d46640c080ba0d0e332` | AGENTS/README and repository path inventory |
| `Idevance/window-runner` | `main@21e1e745429c01a54050de9d6d5cbbc8e10bf69d` | AGENTS/README and repository path inventory |
| `Idevance/linux-runner` | `main@3fe611573d1a5fd9c02578652e0cf93ed73b2e35` | AGENTS/README and repository path inventory |

GitHub code-search indexing was available for AI-PM and dev-ai-om but unavailable for frontend, MCP, SEM and both Runner repositories. For those unindexed repositories, absence of search results is **not** treated as proof of absence. Their visible documentation and repository path inventories were inspected to scope responsibility; a full content scan of all code files remains outstanding where relevant.

## 3. Confirmed AI-PM implementation blockers

### 3.1 DomainRef registry wire value

Source: [registry.rs](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/crates/kb-pc-contracts/src/registry.rs), blob `fc7e1a43b49aaccde610bf0a85d34f466c7cc68e`.

- `TargetDomain::ProductCognition.as_str() == "pc"` — this wire value matches the new canonical PC identity.
- `TargetDomain::ProjectCognition.as_str() == "project_cognition"` — this must become `"projc"` in the canonical registry.
- ProductCognition is routed to `OwningService::Pc`; ProjCognition is currently Platform-owned. This service ownership split can remain subject to the central service-boundary design.
- ProjCognition channel is `ReadOnly`; changing this state is not automatically implied by renaming and must be assessed against current ProjC write/read API contracts.

### 3.2 DomainRef physical resolver is semantically wrong for both domains

Source: [reference_targets.rs](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/crates/pm-application/src/reference_targets.rs), blob `3881df669926543ffcab0cbba0e3fd382fc91ed9`.

Current mapping:
- `ProductCognition` → `pc.cognition_object`.
- `ProjectCognition` + `cognition_item` → `ai.cognition_item`.
- Other `ProjectCognition` types → `pc.cognition_object`.

This violates the new canonical owner mapping:
- Product PC must resolve through the Product-owned read port (provisionally `pcprod.*`), not current project-scoped `pc.*`.
- ProjC must resolve to `projc.*`; the legacy `ai.cognition_item` path, if retained, must be explicit and type-restricted, never a fallback for arbitrary ProjC types.

### 3.3 Current `pc.*` implementation is project-scoped end-to-end

Representative source evidence:
- [pc/object.rs](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/crates/pm-application/src/pc/object.rs): object, document, revision creation and lookups use `project_id`; INSERT into `pc.cognition_object` writes `(tenant_id, project_id, ...)`.
- [pc/proposal.rs](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/crates/pm-application/src/pc/proposal.rs): proposal, object membership, source, current version and formal authorization are project-keyed.
- [pc/publish.rs](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/crates/pm-application/src/pc/publish.rs): publication, version members and write-operation idempotency use `project_id`.
- [retrieval/channels.rs](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/crates/pm-application/src/retrieval/channels.rs): PC retrieval queries filter `pc.cognition_object` by `tenant_id + project_id`.
- [identity.rs](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/crates/pm-application/src/identity.rs): identity synthesis creates/reads Product Profile/Vision-shaped PC objects through Project-keyed functions and tables.
- [discovery_context.rs](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/crates/pm-ai/src/discovery_context.rs): the `product_cognition` context section reads `pc.*` with `project_id`; test/seed setup also inserts into Project-scoped `pc.*`.
- [knowledge_services.rs](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/apps/pm-api/src/knowledge_services.rs): `/v1/pc/*` handlers require `project_id` and `require_project_visible`; `pc_ref` and `projc_ref` currently construct ProductCognition and ProjectCognition refs respectively.

This is not a one-string rename. The Product PC aggregate, write lifecycle, approval/publication, retrieval, identity synthesis, AI context, API authorization/context and tests must be designed against `product_id`. Existing `projc.*` remains the Project-owned aggregate and is already separately implemented.

### 3.4 ProjC physical model exists, but generic references do not route to it

- [0025_projc_domain_bootstrap.sql](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/migrations/0025_projc_domain_bootstrap.sql): creates `projc.cognition_object` and related tables, all Project-keyed by `project_id`.
- [0026_projc_formal_chain.sql](https://github.com/Idevance/ai-pm/blob/f040e94126f29132b48e8d1fde293a328c12ec42/migrations/0026_projc_formal_chain.sql): adds ProjC relationship authority; `owner_domain='project_cognition'` is a separate confirmation-authority field, not DomainRef target identity.
- ProjC application modules already read/write `projc.cognition_object`, so the canonical `projc` resolver should target this aggregate instead of falling back to `pc.*`.

### 3.5 Distinguish labels that must not be mechanically renamed

- `projc.source.source_kind='product_cognition'` intentionally labels a source that points from ProjC to a Product Cognition object. Its physical resolver currently returns `pc.cognition_object`; this destination must move to the Product PC read port. The `source_kind` itself is a source classification, not DomainRef `target_domain`.
- `projc.relationship_type.owner_domain='project_cognition'` records ProjC as relationship confirmation authority. It is not the target object domain. Preserve its semantics unless a separate owner decision explicitly changes the authority vocabulary.
- `ai.cognition_item` and `/v1/pm/projects/{id}/cognition* ` are a legacy Project cognition workflow. Determine whether to retire, rehome or retain it as an explicitly legacy read path; do not alias it to Product PC.

## 4. Frontend findings

Repository: `Idevance/ai-pm-frontend@e1fd14785a2d745d8ce3148ace152257813edd3b`.

- [src/api/knowledge.ts](https://github.com/Idevance/ai-pm-frontend/blob/e1fd14785a2d745d8ce3148ace152257813edd3b/src/api/knowledge.ts): `/v1/pc/objects` and `/v1/pc/proposals` are called with `project_id`; `/v1/projc/objects` is also Project-keyed. After canonicalization, Product PC UI context and authorization must be Product-keyed, while ProjC remains Project-keyed.
- [src/api/cognition.ts](https://github.com/Idevance/ai-pm-frontend/blob/e1fd14785a2d745d8ce3148ace152257813edd3b/src/api/cognition.ts): separate legacy `/v1/pm/projects/{id}/cognition` overview/run/decision/knowledge API. It must be explicitly classified as legacy project cognition or retired/replaced; it must not be relabeled as Product PC.
- [src/api/products.ts](https://github.com/Idevance/ai-pm-frontend/blob/e1fd14785a2d745d8ce3148ace152257813edd3b/src/api/products.ts) already exposes Product and Product–Project association fields, providing a possible Product-context entry point; its precise API behavior still needs coordinated review.

## 5. MCP findings

Repository: `Idevance/mcp@232543fb6aa7d640284eaa7d94b255d287cfbe5a`.

- [smark-mcp-upstream-contracts-v1.md](https://github.com/Idevance/mcp/blob/232543fb6aa7d640284eaa7d94b255d287cfbe5a/docs/architecture/smark-mcp-upstream-contracts-v1.md) explicitly models `PC` and `PC-J`, and labels them product cognition / project cognition. Its §5.4 tables and G-5 gap must be rewritten to the canonical two-domain model before it is reused as an active integration design.
- [smark-mcp-agent-capability-catalog-v1.md](https://github.com/Idevance/mcp/blob/232543fb6aa7d640284eaa7d94b255d287cfbe5a/docs/api/smark-mcp-agent-capability-catalog-v1.md) consumes retrieval and knowledge APIs, but does not create a third Cognition domain. Recheck its context-layer wording and any product/project context assembly when the upstream API contract is revised.
- MCP `AGENTS.md` and README already place KB/PC/ProjC knowledge authority in AI-PM and require central documentation/protocol authority. No MCP code change is indicated by this audit alone.

## 6. SEM and Runner findings

Repositories: `Idevance/sem@147950fc7f217a43a7940d46640c080ba0d0e332`, `Idevance/window-runner@21e1e745429c01a54050de9d6d5cbbc8e10bf69d`, `Idevance/linux-runner@3fe611573d1a5fd9c02578652e0cf93ed73b2e35`.

- Their inspected AGENTS/README files describe classification/archival as AI-PM responsibility and do not define PC/ProjC storage, DomainRef or resolver behavior.
- SEM and Runner must remain consumers of AI-PM task/execution contracts, not owners of Cognition domain semantics.
- Their code-search indexes were unavailable; no claim is made that a full source-code string scan found zero legacy labels. Revisit only if repository-wide code scan or a concrete protocol dependency shows a Cognition identifier crossing those boundaries.

## 7. Priority work packages (design/audit only)

| Priority | Work package | Required closure |
|---|---|---|
| P0 | DomainRef/Registry and resolver contract | `pc` → Product PC read port; `projc` → ProjC read port; explicit legacy `ai.cognition_item` policy; no cross-domain fallback; correct four-field wire name |
| P0 | Product PC aggregate and physical model | Define Product-keyed object/revision/version/proposal/approval/relationship/source/evidence/write ledger; reconcile approved P-1 namespace and logical names |
| P0 | API and authorization | Product PC APIs use Product context/visibility; ProjC APIs stay Project-scoped; product-project association is not an access grant |
| P1 | AI context, identity synthesis and retrieval | Separate Product PC from ProjC in discovery context, identity synthesis, retrieval channels, result provenance and tests |
| P1 | Frontend | Product-context PC browsing/proposals and Product selection; keep ProjC project-context; classify legacy cognition endpoints |
| P1 | MCP contract/document migration | Replace PC-J split with PC/ProjC two-domain mapping; update context assembly and capability descriptions; centralize behavioral contract |
| P2 | Remaining repositories and source inventory | Repeat full code scan after code-search indexing is available; inventory all AI-PM local docs and generated schemas; distinguish history from active instructions |

## 8. Non-actions and implementation gate

- No code, API schema, migration, database, tests, runtime, deployment or PR was changed in this audit.
- No data migration or runtime compatibility layer is required solely to preserve the superseded pre-release naming. The AI-PM repository's Greenfield rules explicitly prohibit unnecessary legacy compatibility for the unpublished/no-history system.
- This audit does not authorize implementation. Product PC detailed model and physical/API contracts remain design work; implementation stays **BLOCKED** pending design closure and separate Owner authorization.
- Historical source documents containing PC-P/PC-J are evidence of earlier design thinking. Preserve them as history, but do not use them as active target semantics. Migrate or supersede them document-by-document under the central documentation authority policy.
