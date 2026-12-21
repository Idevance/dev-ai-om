# DEV-TASK-110 — HCI-01 Discussion Output 设计单元整体一致性评审

- Task ID: `DEV-TASK-110`
- Goal: HCI-01 Goal-chat 1.0 Alpha
- Type: **DESIGN REVIEW + DOCUMENTATION**
- Status: **Completed · AI-approved with conditions**
- Authorization: Owner “go”, 2026-12-21; holistic consistency review of DEV-TASK-106–109 only.
- Last Updated: 2026-12-21
- Repository: `Idevance/dev-ai-om`
- Review target: current `main` versions of HCI-01 Alpha baseline and DEV-TASK-106–109 task/design addenda.
- Execution boundary: read-only review plus review record/task-index documentation. No design baseline or prior decision text changed; no implementation authorized.

## 1. Objective

Review DEV-TASK-106–109 as one Discussion Output design unit. Check semantic consistency, duplication, omissions, authority boundaries and unnecessary Alpha complexity.

## 2. Review coverage

- Output formation, explicit retention and maturity.
- Chat / Subject Workspace visibility, details and editing.
- Goal-chat ownership, Subject provenance, lifecycle and Subject fork.
- Cross-Subject and cross-Goal-chat discovery, reading and reference.
- Access authorization, one-request scope and fail-closed behavior.
- Reference versus Explicit Adoption versus Candidate Handoff.
- AI-PM Candidate Intake, CUT and formal Task authority.
- Alpha scope and avoidable UI / workflow / data-model complexity.

## 3. Review result

**PASS WITH CONDITIONS.**

The four tasks form a coherent minimal logical design. No contradiction was found that invalidates the core model or requires reopening the four design tasks. Three wording/contract clarifications should be carried into the next consolidated baseline or implementation-level design:

1. **Workspace availability vs ownership.** “Outputs available to the current Subject” must mean Outputs formed in that Subject plus Outputs explicitly referenced/otherwise made available through the authorized cross-Subject flow. It must not mean every Output owned by the Goal-chat is automatically listed or readable in every Subject. Goal-chat ownership is not equivalent to universal Subject visibility.
2. **Public Output vs authorized discovery.** The baseline §2.5 says cross-Subject discovery/reference defaults to Public Outputs, while §2.13 / DEV-TASK-109 describes authorized discoverable retained Outputs. These are compatible only if “discoverable” is explicitly constrained by the existing visibility class: cross-Subject default discovery is limited to Public Outputs; cross-Goal-chat discovery additionally requires authoritative user permission. A user request scopes the operation but never overrides visibility or authorization. Do not introduce a new visibility taxonomy in Alpha.
3. **Discovery vs full read.** “Find/search” may use only the minimum authorized discovery metadata/summary. Full Output content is read only when the user asks to view details or explicitly asks to reference/use/compare it. Do not interpret “find it” as permission for full-content reading, adoption or handoff. DEV-TASK-109 already states this; the consolidated baseline should preserve the distinction.

These are precision conditions, not a request for new mechanisms. The existing design docs already contain most of the intended behavior; the risk is ambiguous wording when the rules are consumed together.

## 4. Consistency findings

- **Lifecycle:** consistent. Retained Outputs can be created during Active; Completed/Cancelled do not delete them; only Completed user-authorized flow permits Candidate Handoff; Cancelled never hands off.
- **Retention:** consistent. LLM drafts are not durable; user explicit retain/confirmation is required. Unretained transient drafts need not survive. Draft/Confirmed is editorial maturity, not adoption.
- **Ownership/provenance:** consistent. One owning Goal-chat; source Subject and Message references are provenance. Subject status, switching, fork or restructuring does not move/copy/delete Outputs.
- **Workspace:** coherent with one clarification above. Chat remains primary; Workspace is a compact scoped index; detail and provenance are on demand; no separate knowledge-base page.
- **Cross-context reuse:** consistent in principle. Existing Output is referenced, not copied or transferred. Materially new synthesis becomes a new local Output only after explicit user retention, with source provenance.
- **Authorization:** consistent in principle. Discovery and read are server-authoritatively checked; inaccessible content and existence must not leak; same user, Product membership, fork ancestry or prior reference do not grant access.
- **Adoption/handoff:** consistent. Retain, reference, adoption and Candidate Handoff remain distinct. Selection for handoff does not confirm CUT.
- **Authority:** consistent. Goal-chat does not own CUT ID/lifecycle or formal Task creation. AI-PM remains authoritative for Candidate Intake, CUT and formal Task lifecycle.
- **Complexity:** appropriate for Alpha. No need for global Output library, folders/tags/ranking, persistent search, automatic recommendation, extra Output lifecycle states, version-history UI, generalized approval framework or physical index design.

## 5. Non-findings / limits

- No independent reviewer was involved; this is an AI-led consistency review, not independent assurance.
- No physical schema, API/DTO, persistence, permission-cache or search-index contract was reviewed or frozen.
- No source code, tests, runtime, PR, merge, release or deployment was performed.
- No implementation authorization is implied.

## 6. Acceptance criteria

- [x] DEV-TASK-106–109 and their addenda reviewed as one design unit.
- [x] HCI-01 Alpha baseline §§2.10–2.13 checked for alignment.
- [x] Lifecycle, ownership, provenance, workspace, authorization and authority boundaries checked.
- [x] Duplications, contradictions and missing semantic distinctions recorded.
- [x] Review outcome and bounded conditions documented.
- [x] No unnecessary mechanism or new Alpha subsystem introduced.
- [x] No implementation or implementation-level contract authorized.

## 7. Status log

- 2026-12-21: Owner “go”; holistic read-only consistency review started.
- 2026-12-21: **In Progress → Completed**; **PASS WITH CONDITIONS**.

## 8. Next gate

Before implementation design is treated as ready, consolidate the three wording conditions above into one authoritative baseline/addendum. This is a bounded documentation clarification, not a reason to expand the feature. Implementation remains separately gated and unauthorized.
