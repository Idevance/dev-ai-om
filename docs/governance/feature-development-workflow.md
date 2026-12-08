# Cognition-First Feature Development Workflow

- Status: **Proposed operating standard**
- Scope: AI-PM product feature discovery through implementation, verification, acceptance and (where authorized) release.

## Workflow

### 0. Intake

Capture the user's requested problem and desired outcome. Preserve explicit constraints and non-goals. Do not turn an exploratory conversation into implementation authorization.

### 1. Load cognition

Follow [Cognition Loading Policy](../cognition/loading-policy.md):
- KB: relevant published knowledge and technical decisions.
- ProjC: target repositories, stack, modules, dependencies and code evidence.
- PC: product vision, capabilities, feature modules, scenarios, rules and decisions.

Also load the relevant Goal, Requirements, Plans, Tasks, Design Revisions, ADRs, risks and open review reports.

### 2. Establish implementation reality

Inspect current default-branch code, migrations, tests and CI in the implementation repository. Record the exact commit baseline. Inspect relevant open PRs and branch-only proposals.

Use these labels:
- Implemented — verified in current default branch and supported by relevant tests/evidence.
- Partially implemented — state the verified subset and missing paths.
- Designed — design exists; code behavior not proven.
- Proposed — not approved.
- Unknown — not investigated.

Never infer implementation from a design document, schema existence, PR body or assistant memory alone.

### 3. Analyze product and architecture impact

Produce:
- User problem and expected behavior.
- PC capability/feature impact.
- ProjC repository/module impact.
- KB knowledge and decision dependencies.
- Requirement/Design/ADR/Task relationships.
- API/data/lifecycle/security/permission impacts.
- Compatibility and migration impacts.
- Open questions, risks and alternatives.

Check whether an existing capability already solves the problem. Prefer extending the authoritative domain rather than creating parallel objects, tables, indexes or terminology.

### 4. Decision and specification

Write a feature proposal with explicit:
- Goal, scope and non-goals.
- Requirements and acceptance criteria.
- Product and technical design.
- Affected domain objects and ownership.
- Authorization and human-approval gates.
- Dependencies and migration plan.
- Rollout/rollback and validation strategy where relevant.

Formal product/architecture/security decisions remain human-owned. A proposed document is not approved merely because it is committed.

### 5. Task decomposition and dispatch

Create stable Work Items/Tasks only where independent ownership, dispatch, acceptance or lifecycle warrants it. Each executable Task must define objective, scope, inputs, constraints, deliverables, acceptance criteria, dependencies, risks, authorization source, allowed actions and evidence requirements.

External Agent dispatch must carry the cognition context packet, exact source references and write boundaries.

### 6. Implementation and verification

Implementation occurs in the appropriate source repository. Validate with relevant unit/integration tests, migrations, CI and runtime evidence. Keep source-code authority in that repository. Update the product capability status only after evidence is observed.

### 7. Delivery review and human acceptance

Keep implementation completion, delivery submission, review outcome and human acceptance distinct. A successful build, merged PR, SEM submission or automated review does not by itself constitute final acceptance. Record the accepted scope, evidence, limitations and residual risks.

### 8. Release and distribution (when applicable and explicitly authorized)

When a deliverable is intended for external or internal distribution, follow [Release & Distribution Governance](release-and-distribution-governance.md). Identify the exact source commit, version, artifacts, channels, visibility, verification and human authorization before publication.

Track Git tags, registry packages, container images, GitHub Release objects and deployed service versions as independent facts. A release is not implied by delivery acceptance, and publication does not imply deployment or business acceptance. Partial publication must be recorded explicitly.

### 9. Closeout and cognition feedback

After accepted delivery and any applicable release:
- Update capability inventory and affected PC/ProjC links using exact implementation and release evidence.
- Add or update KB knowledge only through its formal confirmation lifecycle.
- Record decisions, deviations, release references and evidence.
- Mark incomplete work and residual risks honestly.
- Preserve historical context; do not rewrite prior baselines.

## Required feature context record

Every feature brief must link to the KB, PC and ProjC materials actually loaded, state their revisions/commits, and list missing or conflicting context. This is the audit trail that makes “automatic loading” verifiable.
