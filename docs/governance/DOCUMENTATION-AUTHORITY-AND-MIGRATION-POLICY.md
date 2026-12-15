# Idevance Documentation Authority and Migration Policy

- Date: 2026-12-16
- Status: **Owner-directed governance baseline**
- Owner direction: Idevance project documentation and architecture authority is centralized in `Idevance/dev-ai-om`.
- Scope: all Idevance repositories, including AI-PM, SEM, Windows Runner, Linux Runner and MCP.
- This policy governs documentation authority and migration. It does not authorize code changes, protocol changes, migrations, releases or deployment.

## 1. Single documentation authority

`Idevance/dev-ai-om` is the single authoritative home for Idevance project-level documentation, including:

- Product and system architecture, cross-repository boundaries and design baselines.
- Owner decisions, ADRs, requirements, plans, work items and Tasks.
- Cross-repository protocols and their behavioral contracts.
- Security models, governance policies, audit findings, reviews and durable project evidence.
- Cross-repository implementation status and capability matrices.

Every project repository MUST declare this authority in its root `AGENTS.md`. Local documents must not establish a competing project-level architecture, policy, decision or protocol authority.

## 2. What remains authoritative in implementation repositories

Central documentation authority does not make implementation repositories non-authoritative for facts they alone can prove.

- Source code is authoritative for what is currently implemented.
- Database migrations and schemas are authoritative for the deployed/schema-as-coded state.
- Tests, CI runs and machine evidence are authoritative for the validations actually performed.
- Local build, development, contribution and platform-operation instructions may remain local when they are implementation-specific and do not redefine project-level architecture or policy.
- Provider-owned machine-readable schemas, generated clients and conformance fixtures remain with the provider implementation, linked to the central Protocol ID and version.

A central design document describes intended/approved behavior; it must never be presented as proof that code implements it.

## 3. Authority conflict rule

When a local document conflicts with a current central document:

1. The central document governs project-level intent and approved architecture.
2. The local document is treated as legacy, stale, or implementation-specific evidence; it is not a competing authority.
3. If the conflict affects an externally observable contract, security boundary, data model, destructive operation or implementation plan, stop the affected change and raise the discrepancy for central resolution.
4. Do not silently edit history, invent a compromise, or implement from a Draft/Proposed central document as if it were approved.
5. Preserve useful historical rationale and evidence through provenance links.

If a relevant central document has not yet been migrated or approved, mark the gap explicitly. Do not treat an arbitrary local copy as a newly approved central decision. Escalate material ambiguity before implementation.

## 4. Document migration method

Migration is incremental and evidence-led. For each candidate document:

1. Read the complete source document and identify its repository, path, branch/commit, owner, date and explicit status.
2. Classify every material statement as decision, requirement, design proposal, protocol contract, implementation fact, test evidence, operational instruction, historical rationale, or unresolved question.
3. Cross-check references, dependencies and conflicts against existing central documents, decisions, protocols, audits and implementation evidence.
4. Rewrite the reusable project-level content into the appropriate central document using the current `dev-ai-om` standards and templates. Do not copy blindly.
5. Preserve the source status. A source marked Draft/Proposed must not become Approved merely by migration.
6. Record provenance, exact source commit, migration disposition, unresolved issues and links in the central document or migration register.
7. Update the relevant central indexes and add a short pointer in the source repository. Keep only implementation-specific instructions and evidence locally.
8. Verify links, references and resulting status. Mark the migration item complete only after this verification.

Do not delete source documents during migration. Do not rewrite historical decisions as if the newer decision had always applied. Use append-only amendments or explicit supersession records.

## 5. Local repository documentation rules

Each implementation repository should retain:

- A concise root `AGENTS.md` that declares central authority and local implementation boundaries.
- A README that explains the repository's purpose, current implementation status, how to build/test, and links to central architecture/protocol documents.
- Local implementation specifications only where required to build, test or operate the code; each must identify its central parent document and must not redefine its semantics.
- Local evidence such as test reports, CI artifacts, code comments and machine-readable provider schemas.

Avoid maintaining full duplicate copies of central decisions, architecture or cross-repository protocol contracts.

## 6. Migration tracking and completion

The central documentation migration register records each candidate source document, its source revision, classification, central destination, conflicts, migration status and verification evidence.

Allowed statuses: `NOT_REVIEWED`, `IN_REVIEW`, `PARTIAL_MIGRATION`, `MIGRATED`, `POINTER_ADDED`, `RETAIN_LOCAL_IMPLEMENTATION`, `CONFLICT_BLOCKED`, `SUPERSEDED`.

Use `PARTIAL_MIGRATION` when reusable decisions have been rewritten centrally but the source document still contains detailed sections, schemas, protocols, implementation plans or evidence that have not yet been individually reviewed. Do not mark a document `MIGRATED` until every material section has a verified central disposition.

A repository-wide migration is not complete merely because its `AGENTS.md` has been updated. Each document must be reviewed and dispositioned individually.

## 7. Non-authorization

This policy does not authorize implementation, schema/API changes, protocol ratification, destructive cleanup, PR merge, release or deployment. Those actions retain their existing approval and Task-specific gates.
