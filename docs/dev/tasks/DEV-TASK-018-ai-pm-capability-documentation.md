# DEV-TASK-018 — Complete AI-PM Implemented Capability Documentation

- Task ID: `DEV-TASK-018`
- Goal: `DEV-GOAL-001` — AI-PM self-development and product baseline
- Type: `DISCOVERY + DOCUMENTATION`
- Status: **In progress**
- Owner: AI-PM product documentation
- Created: 2026-12-07
- Latest audited source baseline: `ai-pm/master` `c966f7ca421691e0676ccd965f38b81b46a35fa5`

## Objective

Produce a complete, evidence-backed documentation set in `dev-ai-om` for AI-PM capabilities that are actually implemented in the current default branch. The documentation must distinguish implemented behavior from partial implementation, approved design, Draft/PR-only proposals and unknowns.

This task continues the initial baseline in [AI-PM capability inventory](../../capabilities/ai-pm-capability-baseline.md) and uses the mandatory [Cognition Loading Policy](../../cognition/loading-policy.md).

## Progress

### Completed tranche — KB / PC / ProjC / Unified Retrieval

Audit report: [Cognition Domains and Unified Retrieval — Current-State Audit](../../capabilities/audits/COGNITION-RETRIEVAL-CURRENT-STATE-2026-12-07.md).

- Re-verified current `ai-pm/master` HEAD as `c966f7ca421691e0676ccd965f38b81b46a35fa5`.
- Read the current root `AGENTS.md`, `docs/README.md`, four-domain authority matrix, KB document-to-memory flow, PC/ProjC current-state audit and retrieval implementation/design records.
- Traced KB document confirmation route → application service → migration guard/outbox → indexer.
- Traced PC proposal/approval/publication code and lifecycle tests.
- Traced ProjC analysis/formalization code, migrations 0025–0028 and model/formal-chain tests.
- Traced unified retrieval REST → service → channels/traversal → tests.
- Queried Actions for the exact source commit; no workflow runs were returned. No CI pass or test execution is claimed.
- Updated the capability baseline with the observed implementation status and explicit gaps.

Key findings:
- KB document confirmation/publication is implemented with an interactive-human gate and transactional outbox; document-to-Memory extraction remains unwired.
- KB Document and Memory remain project-bound despite the Team-shared target.
- PC and ProjC core formalization paths are implemented but project-scoped.
- ProjC relationship authoring production entry is not wired; `cognition_revision` immutability is asymmetric.
- Unified Retrieval has a real endpoint, validation, PC entity channel, controlled traversal and evidence assembly; KB retrieval remains unavailable in the tested V1 path, and vector/embedding is gated.

### Completed tranche — Requirements / Design / ADR / Planning / Work Items

Audit report: [Requirements, Design, ADR and Planning — Current-State Audit](../../capabilities/audits/REQUIREMENTS-DESIGN-PLANNING-CURRENT-STATE-2026-12-07.md).

- Reconfirmed source baseline `ai-pm/master @ c966f7ca421691e0676ccd965f38b81b46a35fa5`.
- Traced Requirements unified service, REST adapter, project/tenant authorization, human confirmation, content hash and CAS checks, Finding/source traceability and requirement-level Acceptance Criteria.
- Verified a real Requirements frontend workspace and connected API adapter; corrected the stale historical statement that the page was still a Placeholder.
- Traced Design/ADR services, migration 0010, human-only approval/freeze, immutable revision contracts, five-condition Readiness Gate and frozen Implementation Baseline.
- Inspected S03 integration tests SC-01–SC-08 and ADR detail component tests.
- Traced Task Plan service and REST adapter, AI decomposition, plan approval, idempotent materialization into existing Task records and the human-only Task-ready transition.
- Inspected task dependency concurrency tests, Task read-model tests, Work Item registry/activity tests and the backlog UI/API.
- Updated the capability inventory with the second tranche and corrected old status labels.
- Test sources were inspected but not executed; no CI pass or live runtime result is claimed.

Key findings:
- Requirement lifecycle is now unified and protected by human/trusted-context gates, reviewed-content hash and CAS. Historical DEF-01/02/03 findings must not be repeated as current defects without fresh reproduction.
- Requirement acceptance criteria are a separate requirement-level governance model; generic params validation does not mean every criterion has an automatic verifier.
- Design approval, ADR acceptance and Implementation Baseline freeze are distinct actions.
- Task Plan is an aggregate above the existing Task domain, not a parallel Task system. AI decomposition yields drafts; human approval and human ready-transition remain hard gates.
- Work Item is a registry/activity aggregation model, not the authoritative Task/Run/Delivery record.
- Frontend completeness remains uneven: Requirement view-model placeholder fields and lifecycle presentation, Design route/E2E coverage, Task Plan UI and project-level dependency graph need further review.

## Objective and scope

Produce a complete, evidence-backed documentation set in `dev-ai-om` for AI-PM capabilities that are actually implemented in the current default branch. The documentation must distinguish implemented behavior from partial implementation, approved design, Draft/PR-only proposals and unknowns.

Read-only inspection of the current `ai-pm/master` default branch, its migrations, application/API code, frontend, automated tests, CI and canonical product/architecture documents. Cover at minimum:

- KB, PC (Product Cognition), ProjC (Project Cognition), unified retrieval
- Product and project initialization/discovery
- Requirements, findings, design revisions, ADRs and acceptance criteria
- Tasks, Work Items, planning, dependencies and readiness
- AI conversations, context snapshots, response envelopes, proposals and approval
- Runs, dispatch, leases/fencing, supervision, intervention, result delivery and acceptance
- MCP authentication, tool authorization and security boundaries
- Artifact, SEM, Runner and LMMS integrations
- Frontend scenarios, UX flows and release-readiness evidence

## Non-goals

- No source-code, migration, configuration or test changes in `ai-pm` or linked repositories.
- No PR merge/close/rebase, branch mutation, deployment, release or data mutation.
- No approval of proposed product/architecture decisions.
- No claim of complete runtime or release readiness based only on documentation or schema presence.

## Inputs and required context

- Read root `AGENTS.md`.
- Load KB, PC and ProjC indexes and relevant objects/documents.
- Load related approved Requirements, Designs, ADRs, current Goal/Tasks, risk reports and open PR triage.
- Record exact default-branch commit and each source file/migration/test/CI reference.
- Inspect open PRs separately; branch-only evidence must never be described as current default-branch behavior.

## Method

For each capability:
1. Identify the intended behavior from its canonical product/architecture specification.
2. Trace API/route → application/service → persistence/migration → frontend where applicable.
3. Identify automated tests and what they actually prove.
4. Inspect relevant CI results for the exact current commit.
5. Identify gaps, bypasses, untested branches, known defects and integration dependencies.
6. Assign one status: IMPLEMENTED, PARTIALLY_IMPLEMENTED, DESIGNED, PROPOSED, UNKNOWN or DEPRECATED.
7. Record exact evidence links and observation date.

## Deliverables

- Expanded capability map with stable capability IDs.
- Domain/function documents for implemented areas, linked from a central index.
- Requirement / UX scenario / code / test / CI traceability matrix where evidence exists.
- Explicit known-gap and risk register with source links.
- Updated status in `docs/capabilities/ai-pm-capability-baseline.md`.

## Acceptance criteria

- Every capability area listed in scope is assessed or explicitly marked UNKNOWN with reason.
- Every IMPLEMENTED claim is supported by current-default-branch source and relevant test evidence; CI claims cite exact runs.
- Design-only, PR-only and reported-but-unverified content is clearly separated.
- KB, PC and ProjC terminology and ownership boundaries are consistent throughout.
- Human approval and formal publication gates are accurately represented.
- No implementation repository is modified.
- An independent reviewer can reproduce the principal claims from the cited evidence.

## Dependencies and risks

- Depends on current source availability and GitHub CI visibility.
- The current discovery report explicitly leaves several code, UX and live-environment areas unverified.
- Some integration claims require separate repository default-branch evidence.
- Scope is broad; split follow-up tasks only when independently owned and accepted.

## Authorization

User explicitly authorized execution of the documentation and cognition-foundation initiative on 2026-12-07. This Task authorizes read-only discovery and documentation updates in `dev-ai-om` only. It does not authorize source changes, PR merges, deployment, release or final product acceptance.

## Allowed actions

- Read source/docs/migrations/tests/CI and open PR metadata.
- Create/update documentation in `dev-ai-om` on a dedicated branch and submit a Draft PR.
- Record source links, commit SHAs and test/CI evidence.

## Prohibited actions

- Modify implementation repositories.
- Treat an unmerged PR as current implementation.
- Promote drafts/proposals to approved decisions.
- Make destructive, security-sensitive or release actions.
