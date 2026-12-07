# Cognition Authoring Standard

- Status: **Proposed — pending Owner review and approval**
- Version: 1.0
- Owner: AI-PM product governance
- Applies to: KB, Product Cognition (PC), and Project Cognition (ProjC) authoring, reconciliation, review and maintenance
- Related policies: [Cognition System](README.md), [Cognition Loading Policy](loading-policy.md), [Feature Development Workflow](../governance/feature-development-workflow.md)

## 1. Purpose

This standard defines how agents and humans discover, draft, evidence, relate, review and maintain cognition content. It establishes a consistent authoring method without changing existing KB, PC or ProjC schemas, object taxonomies, APIs or lifecycle contracts.

This is a documentation and authoring standard. It does not itself authorize schema changes, new object types, formal decisions, publication, implementation, releases or cross-project access.

## 2. Domain boundaries

| Domain | Answers | Owns | Does not own |
|---|---|---|---|
| KB | What reusable knowledge and evidence do we have? | Knowledge documents, revisions, memories, references and retrieval evidence | Product semantics, repository facts as structured project objects, requirements, ADRs or tasks |
| PC (Product Cognition) | What is the product, why does it exist, and what behavior/capabilities does it promise? | Product vision/profile, business domains/capabilities, feature modules/features, actors, scenarios, processes, pages/interactions, domain objects, rules and product decisions, subject to the canonical registry | Repository/module implementation facts, source code truth, execution records |
| ProjC (Project Cognition) | What is this project technically, and how is it implemented across repositories? | Repository identity/facts, technology stack, repository modules and governed technical relationships/evidence | Product feature semantics, product-wide intent, requirements/ADR/task ownership |

Terminology is strict: **PC means Product Cognition; Project Cognition means ProjC.** A ProjC repository_module is not a PC feature_module. Connect them only through an explicit, supported typed relationship.

Requirements, Design Revisions, ADRs, Tasks, Runs, Deliveries and execution records retain their own domain ownership. Cognition may link to them but must not reclassify or duplicate their authoritative content.

## 3. Authoring principles

1. **Evidence before assertion.** Every material factual claim must have traceable evidence or be explicitly marked unknown/unverified.
2. **Separate intent from reality.** PC describes approved product meaning; ProjC describes observed technical/project reality; KB preserves reusable knowledge and evidence.
3. **Separate fact, inference and proposal.** Label each clearly. An inference must identify its supporting facts and reasoning; a proposal is not a decision.
4. **Preserve provenance.** Record source identity, exact revision/commit where available, observation date and verification scope.
5. **No silent promotion.** Discovery output, agent analysis, merged documentation, a schema row, a PR description or an isolated passing test does not by itself establish formal authority or end-to-end implementation.
6. **No silent overwrite.** Preserve prior revisions, decisions and superseded knowledge with their provenance and replacement links.
7. **Use existing taxonomies.** Do not invent object types, relationship types, status values or lifecycle transitions in documentation as if they were supported by implementation.
8. **Least-context retrieval.** Load domain indexes first, then retrieve only relevant objects/documents and evidence.
9. **Respect scope and access.** Project/tenant boundaries and authorization apply to cognition reads and relationships. Cross-project sharing is deny-by-default unless explicitly authorized.
10. **Keep evidence separate from curated cognition.** Audit reports and raw evidence packages are sources; cognition objects are concise, structured, maintained representations that cite those sources.

## 4. Common metadata and claim structure

Use the canonical fields supported by the target domain. Do not add these as database columns or invent a new storage schema merely because they appear in this authoring guidance.

For each authored or materially updated object/document, capture where applicable:

- Stable identity and canonical name.
- Domain and existing object type.
- Definition and purpose.
- Scope, owner/authority and explicit non-goals.
- Lifecycle/revision status.
- Relationships using supported typed relations.
- Source references and exact revision/commit.
- Evidence and verification date.
- Confidence or verification qualification, if supported by the domain.
- Known limitations, contradictions and unresolved questions.
- Supersedes/superseded-by provenance where applicable.

For each material claim, distinguish:

- **Observed fact:** directly present in inspected source, migration, test, CI, runtime record or approved document.
- **Approved intent/decision:** explicitly approved by the authorized human/governance process.
- **Inference:** reasoned conclusion derived from cited facts; explain the reasoning and limits.
- **Proposal:** suggested future behavior or relationship awaiting decision.
- **Unknown:** not inspected, inaccessible, ambiguous, stale or unsupported.
- **Historical claim:** true of a stated earlier revision/time, not necessarily current.

Do not use a single confidence label to blur these distinctions.

## 5. Evidence and provenance

### 5.1 Evidence classes

Use these evidence classes as descriptive categories, not as a simplistic ranking:

| Class | Examples | What it can establish |
|---|---|---|
| E1 — Implementation source | Source code, migrations, schemas, configuration, lockfiles | What is present in the inspected source revision/configuration |
| E2 — Verification | Unit/integration/E2E tests, CI runs, reproducible validation | What the specific test or workflow exercised and passed |
| E3 — Approved specification | Approved architecture/product documents, ADRs, signed-off contracts | Approved intent, constraints and decisions |
| E4 — Change/runtime record | Exact commits, merged PRs, releases, deployment/runtime/operational records | Change history or behavior observed in the stated environment/time |
| E5 — Reported context | Human statements, chat history, draft notes, unverified reports | A lead or historical account requiring qualification/verification |

Evidence class alone does not determine authority. Code can establish implementation presence but not product approval. An approved ADR establishes a decision but not implementation. A merged PR does not prove deployment or end-to-end operation.

### 5.2 Evidence reference

For implementation claims, include as many of the following as are available:

- Repository and exact commit SHA.
- File path, symbol, migration or test name.
- CI workflow/run and result, including the tested head SHA.
- PR state and merge commit, distinguishing merged from open/draft.
- Runtime environment and observation time for operational claims.

Prefer immutable commit/PR/run links. If a link tracks a moving default branch, label it as a moving reference and record the inspected commit separately.

### 5.3 Verification scope

State exactly what was verified. Examples:

- source_present: code exists at the inspected commit.
- unit_tested: named unit tests pass.
- integration_tested: named integration path passes.
- e2e_verified: specified end-to-end flow passes in the stated environment.
- runtime_observed: behavior was observed in a named runtime/environment.
- not_verified: no adequate verification evidence.

These are authoring descriptors, not new lifecycle statuses or claims that every domain stores such a field.

## 6. PC authoring requirements

PC content describes product meaning and intended behavior, not the current code layout.

For each PC object, document as applicable:

1. **Definition:** one unambiguous statement of what the object means.
2. **Purpose/outcome:** why it exists and what user/business outcome it supports.
3. **Scope/non-goals:** included and excluded responsibilities.
4. **Actors and scenarios:** who uses or is affected by it, and under what conditions.
5. **Behavior and rules:** expected behavior, invariants, constraints and failure/exception cases.
6. **Relationships:** parent capability/module, related features, processes, domain objects, rules and decisions, using supported relation types.
7. **Authoritative sources:** approved requirements, designs, ADRs and KB evidence.
8. **Change impact:** affected product areas and downstream objects.
9. **Governance:** proposal, human decision and publication state.

Do not claim a capability is implemented merely because it exists in PC. Record implementation coverage separately with ProjC/code evidence and the capability baseline.

## 7. ProjC authoring requirements

ProjC describes a particular project and its repositories at an observed revision/time. It must be precise enough to support engineering discovery and impact analysis.

### 7.1 Repository

Record, where applicable:

- Canonical repository identity and purpose.
- Owner/organization, visibility and archive state when relevant.
- Default branch and exact inspected commit.
- Main languages, build systems and runtime environments.
- Major architectural responsibilities and boundaries.
- Repository-level dependencies and integrations.
- Entry points, build/test/CI evidence.
- Current operational status and known limitations.
- Observation date and evidence references.

Do not infer repository purpose or status from its name alone.

### 7.2 Technology stack

For each technology claim, distinguish:

- Declared dependency from actually used technology.
- Direct dependency from transitive dependency.
- Pinned/observed version from a broad version range.
- Development/test-only use from production/runtime use.
- Current use from planned, experimental or retired use.

Record the repository, scope, version evidence, exact commit and relevant configuration/lockfile/source path. Do not describe a planned technology as adopted.

### 7.3 Repository module

For each meaningful module, record:

- Responsibility and explicit boundary.
- Source paths and public entry points.
- Owned data/schema/migrations, if any.
- APIs, protocols and externally visible contracts.
- Inputs, outputs and key lifecycle behavior.
- Dependencies and dependents.
- Relevant tests and verification scope.
- Related PC features through supported typed relationships.
- Exact source commit and unresolved boundary questions.

A directory or crate name is only a discovery clue; it is not sufficient evidence of a stable architectural module.

### 7.4 Cross-repository integration

For every material integration, record:

- Source and target repository/module.
- Relationship and ownership direction.
- Interface: API, SDK, protocol, event, package or other contract.
- Data/control flow and responsibility split.
- Authentication/authorization boundary, where relevant.
- Version/compatibility expectations.
- Current status and exact evidence.
- Failure modes, gaps and unverified paths.

A dependency declaration, SDK publication or successful isolated test does not prove a complete integration. Distinguish contract existence, consumer wiring, provider implementation, CI validation and real end-to-end operation.

## 8. KB document authoring requirements

KB documents should preserve reusable knowledge without becoming a duplicate database of PC/ProjC objects.

A substantive knowledge document should normally include:

1. Title, category, scope and intended audience.
2. Problem/background or research question.
3. Sources and investigation method.
4. Observed facts with evidence.
5. Analysis/inferences, explicitly separated from facts.
6. Conclusions and applicability conditions.
7. Limitations, uncertainty and contradictory evidence.
8. Operational or engineering recommendations, labeled as recommendations.
9. Related KB documents and links to relevant PC/ProjC/Requirement/Design/ADR objects.
10. Revision/provenance information.

Use categories consistent with the existing KB taxonomy and implementation. Suggested editorial groupings include architecture knowledge, technical knowledge, engineering experience, decision rationale, operational knowledge and research. These groupings do not create new database object types unless separately approved.

A decision record stored in KB is supporting knowledge; the authoritative ADR/decision remains in its owning domain.

## 9. Cross-domain relationships

- Create a relationship only when its meaning is clear and the target domain supports that relationship type.
- Preserve source and target ownership; a link does not transfer authority.
- PC-to-ProjC links express product-to-implementation mapping, not equivalence.
- KB references support or contextualize claims; they do not automatically publish or approve those claims.
- Requirements, Designs, ADRs, Tasks and execution records remain independently authoritative.
- Do not create speculative links as formal relationships. Keep them in a clearly marked proposal until reviewed.
- Record direction, relation type, evidence and revision context where supported.

## 10. Lifecycle, review and publication

Follow each domain's existing lifecycle and service/API authorization rules. The general authoring workflow is:

1. **Discovery:** collect sources and identify gaps; no formal authority is created.
2. **Draft:** prepare candidate content with provenance and uncertainty labels.
3. **Proposal:** submit a structured change using the domain's supported proposal mechanism.
4. **Human review:** the authorized human reviews meaning, evidence, scope, relationships and conflicts.
5. **Publish:** use the existing authorized domain publication path.
6. **Maintain:** monitor staleness, preserve revisions and propose updates when evidence changes.

This sequence is conceptual guidance, not a replacement lifecycle or permission grant. AI/worker processes must not bypass human confirmation or publish their own proposals.

## 11. Historical reconstruction and reconciliation

When reconstructing prior work:

- Establish a dated baseline for every repository: default branch, exact commit, open/merged PRs and relevant CI.
- Separate historical states from current default-branch reality.
- Preserve superseded decisions and explain what replaced them, when and with what authority.
- Treat chat statements and task summaries as leads until corroborated.
- Record missing repositories, inaccessible history, unavailable CI/runtime evidence and conflicting accounts.
- Do not convert an old implementation claim into a current claim without reinspection.
- Do not erase partial work: distinguish designed, source-present, tested, integrated, deployed and accepted states.
- Keep raw audit reports/evidence packages separate from concise curated cognition objects.

## 12. Quality review checklist

Before proposing a new or changed cognition object/document, verify:

- [ ] Correct domain and existing object type.
- [ ] No duplication of another domain's authoritative object.
- [ ] Definition, purpose, scope and non-goals are clear.
- [ ] Facts, approved decisions, inferences, proposals and unknowns are distinguished.
- [ ] Material claims have traceable sources and exact revisions where available.
- [ ] Evidence supports the precise scope of each claim.
- [ ] Current state is not inferred from stale commits, draft PRs or design documents.
- [ ] Relationships use supported types and preserve domain ownership.
- [ ] Conflicts, gaps, staleness and limitations are visible.
- [ ] Human review/publication requirements are identified.
- [ ] Relevant indexes and backlinks are updated.
- [ ] No schema, API, permission or lifecycle change is implied without separate approval.

## 13. Templates

- [PC object template](templates/pc-object-template.md)
- [ProjC object template](templates/projc-object-template.md)
- [KB document template](templates/kb-document-template.md)

## 14. Authority and change control

Until approved by the Owner, this document is **Proposed guidance**, not an active mandatory governance rule. It does not override existing approved architecture decisions, domain contracts, repository instructions or access controls. Any future change to domain schemas, object taxonomies, relationship registries, APIs, permissions or publication workflows requires its own review and approval.
