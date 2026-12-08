# PC-PROD Consumer Impact Inventory V1

- Status: **Static source-consumer inventory — design input only**
- Version: V1.0-draft
- Prepared: 2026-12-08
- AI-PM source baseline: \`1e85c77d75cf145838f1068f3c1850fe07261f3d\`
- Parent: [PC-PROD Static Schema Inventory V1](PC-PROD-STATIC-SCHEMA-INVENTORY-V1.md)
- Related: [PC-PROD Table Migration Mapping V1](PC-PROD-TABLE-MIGRATION-MAPPING-V1.md)
- Governance: [Product-scoped PC Governance and Approval V1](../../designs/PC-PROD-GOVERNANCE-AND-APPROVAL-V1.md)

> **Authorization boundary:** This is a pinned-source static search and targeted source review. No database was queried. This document authorizes no runtime inventory, data export, DDL/DML, code change, migration, dual-write, deployment, publication or cutover. The inventory is broad but must be refreshed at the implementation commit and reviewed by each owning module before physical migration approval.

## 1. Executive findings

The Product-scope change affects more than the PC write services. Static search across all 18 PC table names and project-scope predicates identified **50 source/test/script paths** with direct PC references or project-scoped PC context. Targeted review of 22 principal production modules confirms the following high-impact findings.

### 1.1 Product Cognition and Project Cognition share an ambiguous physical target mapping

In \`crates/pm-application/src/reference_targets.rs\`:

- \`TargetDomain::ProjectCognition\` maps \`cognition_item\` to \`ai.cognition_item\`, but maps other target types to \`pc.cognition_object\`.
- \`TargetDomain::ProductCognition\` also maps to \`pc.cognition_object\`.

Therefore, the four-tuple target resolver currently allows the same physical PC table to stand for both Product Cognition and part of Project Cognition. This is a semantic collision that must be removed in the Product-scoped target model. Product PC references must resolve only to Product-owned PC objects; Project Cognition references must resolve to ProjC-owned objects or explicitly retained legacy targets. Do not solve this by merely changing the \`project_id\` predicate.

### 1.2 Project-bound AI context cannot select a Product safely in a many-to-many model

The following services accept only \`project_id\` while loading Product Cognition:

- \`crates/pm-ai/src/capability_projection.rs\`
- \`crates/pm-ai/src/discovery_context.rs\`
- \`crates/pm-ai/src/discovery_writeback.rs\`
- \`crates/pm-application/src/retrieval/channels.rs\`
- \`crates/pm-application/src/retrieval/traversal.rs\`
- \`crates/pm-infrastructure/src/repo_kb_pc_query.rs\`

A Project may be linked to multiple Products. These services must receive an explicit Product context or resolve exactly one Product under a separately approved selection rule. They must never choose the first/only currently observed link, fan out into every linked Product, or leak PC from a sibling Product.

### 1.3 Identity synthesis is still Project-scoped

\`crates/pm-application/src/identity.rs\` synthesizes Product Profile and Product Vision through \`project_id\`, reads PC evidence/revisions/documents under that Project, and uses \`pc.write_operation\` with a Project-scoped idempotency key.

After PC becomes Product-scoped, identity synthesis must bind to an explicit \`product_id\`. It must also preserve the distinction between:
- Product-semantic identity/vision (PC, Product-owned);
- repository and technical facts (ProjC, Project-owned);
- the Project/repository that produced the evidence (origin provenance).

The existing per-Project singleton behavior must not be silently copied into every Product linked to that Project.

### 1.4 Repository analysis pipeline is now ProjC-owned, but still registers a PC source

\`crates/pm-infrastructure/src/kb_pc_analysis.rs\` and \`kb_pc_handlers.rs\` show that repository snapshot analysis now writes repository/tech-stack/repository-module objects and proposals through ProjC. The pipeline still registers a \`pc.source\` row for the separate identity-synthesis channel.

The migration must not reclassify this whole pipeline as Product PC merely because the handler is historically named \`PcAnalyzeRequestedHandler\` or because it registers \`pc.source\`. Keep ProjC repository facts Project-owned; map the PC source registration to an explicit Product only when the identity-synthesis subject is genuinely Product-semantic and a Product has been selected.

### 1.5 Project visibility is not Product visibility

\`crates/pm-application/src/visualization/resolver.rs\` currently resolves PC objects to \`project_id\` and filters visibility through \`core.project_member\`.

A Product-owned cognition object may be relevant to several Projects and Product Members who are not members of every linked Project. The target read/visualization policy must use Product visibility for Product PC and Project visibility for ProjC. A Project link must not automatically grant Product access, and Product membership must not automatically grant Project access.

### 1.6 Indexing, retrieval and outbox require explicit Product scope

- \`crates/pm-application/src/kb_service/indexer.rs\` updates PC document-revision search vectors by Project.
- Retrieval channels and traversal filter PC rows by Project.
- \`repo_kb_pc_query.rs\` joins evidence, revisions, objects, documents and versions under Project.
- PC publication emits \`pc.cognition.version_published\` through the existing outbox/event contract. The current application outbox envelope is Project-oriented, and the event contract does not declare a Product owner field.

The Product migration must define Product-scoped indexing/retrieval and an event envelope that identifies Product ownership while retaining optional Project origin where applicable. Do not make the Product's event appear to belong to an arbitrary linked Project.

## 2. Production source impact matrix

| Source module | Current Project coupling / PC use | Required Product-scope treatment |
|---|---|---|
| \`crates/pm-application/src/pc/object.rs\` | Object upsert, revision, document and singleton lookups use \`tenant_id + project_id\` | Replace owner context with \`tenant_id + product_id\`; Product-wide singleton/object-key uniqueness; preserve origin Project separately |
| \`crates/pm-application/src/pc/relationship.rs\` | PC endpoint resolution and relationship identity are Project-filtered; external ProjC endpoint checks use Project context | Separate Product-local PC endpoints from typed ProjC external endpoints; validate ProjC endpoint in its owning Project |
| \`crates/pm-application/src/pc/evidence.rs\` | Source registration and Evidence attach to PC revisions under Project; external target probing may require Project | Product-owned source/evidence roots with optional origin Project and exact external source provenance |
| \`crates/pm-application/src/pc/proposal.rs\` | Proposal, member set, current version and authorization are Project-scoped | Product proposal/version CAS; Product Member authorization; no Project Lead/Approver inheritance |
| \`crates/pm-application/src/pc/publish.rs\` | Publication, version numbering, write-operation idempotency and outbox event are Project-scoped | Product-wide version sequence and idempotency namespace; Product Member human gate; Product-addressed event |
| \`crates/pm-application/src/pc/mod.rs\` | \`ensure_formal_authorized(project_id)\` delegates to Project Lead / \`core.approver_grant\` | Replace with Product-scoped human + active Product Member gate; Product lifecycle gate |
| \`crates/pm-application/src/identity.rs\` | Product Profile/Vision synthesis, evidence queries and write-operation ledger use Project | Require explicit Product binding; do not auto-copy project identity into all linked Products |
| \`crates/pm-application/src/analysis_report.rs\` | Analysis report is Project/repository-owned; it looks up \`pc.source\` by Project to connect identity synthesis | Keep report Project-owned; source lookup must include an explicit Product mapping and retain report Project as origin |
| \`crates/pm-application/src/reference_targets.rs\` | ProjectCognition and ProductCognition can both resolve to \`pc.cognition_object\` | Split target registries; ProjC must resolve to ProjC tables, PC only to Product-owned PC |
| \`crates/pm-application/src/retrieval/channels.rs\` | PC structured/full-text channels use Project filter; KB channels also use Project | Separate PC Product filter from KB's current ownership contract; explicit Product selection required |
| \`crates/pm-application/src/retrieval/traversal.rs\` | PC relationship graph and endpoint checks are same-Project | Product graph traverses same-Product PC edges; external ProjC hops remain Project-qualified and separately authorized |
| \`crates/pm-application/src/kb_service/indexer.rs\` | PC \`search_tsv\` update/rebuild predicates use Project | Rebuild/update PC search index by Product; retain KB indexer ownership separately |
| \`crates/pm-infrastructure/src/repo_kb_pc_query.rs\` | Cross-domain query reads proposals, evidence, revisions and current cognition by Project | Query Product PC by explicit Product ID and join ProjC facts through explicit implementation/evidence relationships |
| \`crates/pm-infrastructure/src/kb_pc_analysis.rs\` | Repository analysis produces ProjC objects; also registers a PC source for identity synthesis | Keep repository facts in ProjC; require explicit Product selection only for the PC identity-source branch |
| \`crates/pm-infrastructure/src/kb_pc_handlers.rs\` | Handler orchestration starts from Project intake and invokes ProjC analysis | Keep Project intake/ProjC path; do not infer Product from intake Project when multi-Product association exists |
| \`crates/pm-ai/src/capability_projection.rs\` | AI capability context reads PC object/revision summary by Project | Resolve selected Product context; separately project ProjC facts from current Project |
| \`crates/pm-ai/src/discovery_context.rs\` | Product Cognition context section is loaded by Project; source/document lookups use Project | Add explicit Product context and keep Project/ProjC facts distinct |
| \`crates/pm-ai/src/discovery_writeback.rs\` | Discovery writeback carries Project ID and writes/reads PC object context | Product-targeted writeback must require explicit Product selection; no implicit first-linked Product |
| \`crates/pm-application/src/visualization/resolver.rs\` | PC object lookup returns \`project_id\`; visibility is Project Member-based | PC visibility must use Product membership; ProjC visibility remains Project membership |
| \`crates/pm-application/src/outbox.rs\` | PC version-published event uses Project-oriented outbox envelope | Add Product aggregate identity to the event contract/envelope; preserve Project origin as optional metadata |
| \`crates/kb-pc-contracts/src/domain_ref.rs\` | Four-tuple \`DomainRef\` identifies domain/type/id/revision but not Product ownership context | Keep stable reference shape if desired, but resolution/authorization must load Product owner and validate caller Product scope |
| \`crates/kb-pc-contracts/src/events.rs\` | PC event catalog publishes version/proposal refs without explicit Product scope field | Add Product reference/owner identity to Product-scoped PC event contract under versioned additive change |
| \`apps/pm-api/src/knowledge_services.rs\` | KB service endpoints require Project context; creates ProductCognition DomainRefs for cross-domain references | Keep KB APIs Project-scoped where appropriate; do not assume PC DomainRef authorization is covered by Project visibility |

## 3. Test, script and fixture impact

The following 25 paths were returned by static code search for PC table references and/or Project-scoped PC predicates. Each must be classified as a target regression, compatibility, migration or unrelated-domain test during implementation planning.

| Path | Test / role |
|---|---|
| \`apps/pm-api/tests/analysis_reports.rs\` | Analysis report lifecycle and PC source linkage |
| \`apps/pm-api/tests/pc_proposals.rs\` | PC proposal API and human gate |
| \`apps/pm-api/tests/v2_tenant_isolation.rs\` | Tenant isolation and cross-scope reference guards |
| \`crates/pm-ai/src/discovery_orchestrator/tests/dke.rs\` | Discovery context/writeback integration |
| \`crates/pm-application/tests/analysis_ledger_idempotency.rs\` | Analysis idempotency and write ledger |
| \`crates/pm-application/tests/batch5_gates_and_draft.rs\` | Draft/approval gate behavior |
| \`crates/pm-application/tests/gap38b_foreign_keys.rs\` | Composite FK isolation |
| \`crates/pm-application/tests/identity_synthesis.rs\` | Product Profile/Vision identity synthesis |
| \`crates/pm-application/tests/pc_model.rs\` | PC schema/model constraints |
| \`crates/pm-application/tests/pc_proposal.rs\` | Proposal/approval/publication lifecycle |
| \`crates/pm-application/tests/projc_mirror_guards.rs\` | PC↔ProjC authority boundary |
| \`crates/pm-application/tests/projc_model.rs\` | Project Cognition/ProjC model |
| \`crates/pm-application/tests/q10_classify_matrix.rs\` | Scope/classification matrix |
| \`crates/pm-application/tests/q10_r3_snapshot_check.rs\` | Snapshot integrity |
| \`crates/pm-application/tests/q10_race_closure.rs\` | Concurrency and endpoint closure |
| \`crates/pm-application/tests/retrieval_index.rs\` | PC/KB indexing |
| \`crates/pm-application/tests/retrieval_negative_matrix.rs\` | Retrieval isolation/negative cases |
| \`crates/pm-application/tests/retrieval_service.rs\` | Retrieval channels |
| \`crates/pm-application/tests/retrieval_traversal.rs\` | Relationship traversal and endpoint scope |
| \`crates/pm-application/tests/viz_artifact_service.rs\` | Visualization and target visibility |
| \`crates/pm-infrastructure/tests/intake_flows.rs\` | Intake and analysis orchestration |
| \`crates/pm-infrastructure/tests/kb_pc_repo_flows.rs\` | KB/PC/Repo cross-domain flows |
| \`crates/pm-infrastructure/tests/migration_0064.rs\` | PC formal-model DDL assertions |
| \`crates/pm-infrastructure/tests/projc_derive_switch.rs\` | ProjC derivation and authority split |
| \`scripts/checkpoint1-e2e.sh\` | End-to-end acceptance flow |
| \`scripts/reconciliation/write_operation_consistency.sql\` | Write-operation consistency reconciliation |

Additional cross-domain contract files:
- \`crates/kb-pc-contracts/src/domain_ref.rs\`
- \`crates/kb-pc-contracts/src/events.rs\`

The test/script list is a search result, not a guarantee of exhaustive test coverage. A full test inventory must also include module-local unit tests, fixtures and CI workflows.

## 4. Additional ownership and scope decisions exposed by consumers

| ID | Issue | Recommendation | Status |
|---|---|---|---|
| CON-01 | ProductCognition and ProjectCognition share \`pc.cognition_object\` target resolution | Split domain target registries and stop using PC physical table as ProjC target | Blocking design |
| CON-02 | Project-bound AI session may have zero, one or multiple linked Products | Bind an explicit Product context; if zero or multiple, require explicit selection rather than guessing | Blocking design |
| CON-03 | Product PC visibility vs Project visibility | Product PC reads require Product membership; ProjC reads require Project membership; no implicit permission transfer | Blocking governance/read policy |
| CON-04 | Identity synthesis writes Product Profile/Vision using Project context | Move synthesis target to Product; preserve origin Project/repository evidence | Blocking design |
| CON-05 | Repository analysis pipeline currently emits ProjC plus a PC identity-source registration | Preserve the two distinct branches; only PC branch gets a selected Product owner | Required boundary |
| CON-06 | PC version-published outbox event is Project-oriented | Make event aggregate Product-addressed; include origin Project only when relevant | Blocking event contract |
| CON-07 | Four-tuple DomainRef has no Product owner in the reference itself | Keep reference compact but resolve Product ownership/authorization from the target record; test cross-Product denial | Required security contract |
| CON-08 | PCGIT is not wired and document body is PostgreSQL-authoritative | Preserve source content/hash; Product Git authority is a separate future decision | Existing constraint |
| CON-09 | PC source/evidence rows combine Product subject and Project origin in one Project scope | Split canonical owner Product from source/origin Project in target model | Required physical model |
| CON-10 | Analysis reports and Tasks remain Project-owned | Keep their identity and lifecycle Project-scoped; only their Product PC references become explicit Product refs | Required domain boundary |

## 5. Recommended target request/context contract

Every Product PC command or query should receive:

- \`tenant_id\` from authenticated context;
- explicit \`product_id\` from the bound Product context;
- optional \`origin_project_id\` only when the operation is initiated by a Project/repository workflow;
- the target Product's membership/visibility authorization;
- the exact Product lifecycle state gate.

A Project-bound request may resolve Product context only when the caller or workflow has explicitly selected one Product. If a Project is associated with several Products, the system must not silently select or fan out. If a Project has no Product link, Product PC operations are unavailable from that Project context, while ProjC and other Project domains continue to work.

The command context should keep Product and Project as separate identifiers. Do not rename \`project_id\` to \`product_id\` in a shared request structure if that structure also serves KB, ProjC, Analysis, Requirement, Task or Run.

## 6. Readiness and next steps

Static consumer coverage is now broad enough to define the main migration/cutover workstreams, but it is **not yet an exhaustive implementation inventory**.

Before physical DDL or implementation approval:

1. Review the 22 production modules with each owning team and pin a fresh source commit.
2. Resolve CON-01 and CON-02 (domain target split and explicit Product context).
3. Approve Product PC visibility and authorization policy (PC-PROD-14).
4. Define Product-addressed outbox/event envelope and versioning.
5. Define Product source/evidence origin model.
6. Inventory all API routes, MCP tools, external consumers and frontend references against the new Product context.
7. Convert the listed tests into explicit Product-vs-Project isolation cases, including one Project linked to multiple Products.
8. Only then finalize physical DDL, read-only runtime inventory request and a separate migration execution taskbook.

No implementation, runtime database inventory or migration is authorized by this document.
