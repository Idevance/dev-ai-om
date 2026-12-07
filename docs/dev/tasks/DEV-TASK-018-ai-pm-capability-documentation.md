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
