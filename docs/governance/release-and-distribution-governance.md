# Release & Distribution Governance

- Status: **Proposed operating standard**
- Version: V1.0
- Scope: Software release and distribution across AI-PM and linked implementation repositories.
- Owner: Development governance; product, repository and service owners retain their respective decision authority.
- Approval: This proposal does not become an approved standard until explicitly accepted by the human owner.

## 1. Purpose

Establish a lightweight, auditable lifecycle for turning an identified source revision into distributable software and, where applicable, a deployed and accepted service.

This standard governs software release and distribution. It is distinct from publishing KB documents or formal PC/ProjC cognition revisions. A crate, container image, Git tag or GitHub Release is not a cognition object.

## 2. Core rule: release states are independent facts

Never infer one release fact from another. In particular:

- A Git tag does not prove a GitHub Release exists.
- A GitHub Release does not prove that packages or images were published.
- A package being present in a registry does not prove that it is public or consumable anonymously.
- A public package does not prove that the intended source revision produced it.
- A published artifact does not prove deployment.
- A successful deployment does not prove runtime health, compatibility or business acceptance.
- A CI pass does not itself authorize publication.

Record each applicable state independently, with its own evidence and observation time.

## 3. Release lifecycle

A release moves through the following evidence-bearing stages. A project may omit inapplicable distribution channels, but must state that they are not applicable rather than imply completion.

1. **Release intent** — purpose, scope, release type, compatibility expectations and intended channels are identified.
2. **Source selected** — immutable source commit is recorded; branch and PR context are linked. The source must satisfy the repository's required review and CI gates.
3. **Release candidate prepared** — version, changelog/release notes, manifests, build inputs and reproducibility constraints are checked. Version uniqueness and irreversible registry behavior are considered.
4. **Authorization granted** — an authorized human approves the exact source, version, channels, visibility and publication actions. Approval is scoped; it does not authorize unrelated deployment, permissions changes or follow-on releases.
5. **Artifacts built and verified** — artifact names, versions, digests/checksums, provenance and relevant tests are recorded.
6. **Distribution published** — each registry/channel is published and independently verified, including visibility and consumer access where applicable.
7. **Release record completed** — immutable references, publication outcomes, failures and deviations are recorded.
8. **Deployment and acceptance** — where applicable, target environment, deployed artifact digest/version, runtime checks, rollback result and human acceptance are recorded separately.

A failure at one channel must not be hidden by success at another. For multi-channel releases, document partial publication and the recovery/containment plan.

## 4. Minimum release record

Every non-trivial release record should contain:

| Field | Required evidence |
|---|---|
| Release identity | Product/service, version, release type and record date |
| Source | Repository, exact commit SHA, source PR and approved branch/tag |
| Authorization | Human approver, timestamp, exact scope and authorized channels/actions |
| Build | Workflow/run link, build inputs, toolchain where material |
| Artifacts | Artifact coordinates, versions, digests/checksums and provenance |
| Distribution | Registry/channel, publication reference, visibility and consumer verification |
| Release notes | Changelog, compatibility/deprecation/migration notes |
| Verification | Tests, CI, package/image pull checks and known limitations |
| Deployment | Environment, deployed digest/version and runtime evidence, if applicable |
| Acceptance | Acceptance owner, decision and evidence, if applicable |
| Exceptions | Partial publication, rollback/mitigation, deviations and residual risks |

For small releases, this may be a concise Markdown record in the owning project's release/evidence area. Do not create a database service or new domain object solely to satisfy this V1 document.

## 5. Human authorization and irreversible actions

Human approval is mandatory before external publication or other irreversible release actions. The approval request must identify at least:

- Exact repository and source commit.
- Exact version and artifact coordinates.
- Distribution channels and target visibility.
- Whether the action creates a new public package or makes an existing package public.
- Any one-way or difficult-to-reverse consequences.
- The exact workflow/action to be run and the expected outputs.

Do not treat any of the following as interchangeable authorization: approving API maturity, approving a PR, approving a release plan, approving a registry publication, changing package visibility, deploying to an environment, or accepting a deployed service.

Default to least-privilege credentials, scoped to the required packages and actions. Keep credentials out of source, logs and conversation text. Prefer protected environments and auditable workflow dispatch. Do not broaden permissions to work around a failed gate.

A release workflow must fail closed when required credentials, approvals, source identity, artifact checksums or distribution verification are missing or inconsistent.

## 6. Distribution channel verification

For each channel, record the channel-specific result.

- **Package registries** (for example crates.io): package name, version, owner/publisher identity, publication result, index availability and install/resolve verification.
- **Container registries** (for example GHCR): image name, version tag, immutable digest, package linkage, visibility and anonymous pull verification when public distribution is intended.
- **Git hosting releases**: source tag, GitHub Release object, release notes and attached assets are separate facts.
- **Internal registries**: namespace, version, access policy, index/metadata availability and consumer resolution.
- **Deployment targets**: environment, exact image/package digest or build identity, rollout result, health checks and rollback evidence.

Tags are convenient references, not immutable identity. Prefer digest/checksum pinning for deployed or consumed artifacts. Do not claim tag immutability unless the registry enforces it.

## 7. Failure, partial publication and rollback

Before publication, define the expected response to a failed channel and identify which actions are reversible.

After a partial publication:
- Stop subsequent channels if continuing could create an inconsistent public release.
- Preserve logs, run IDs, digests and registry responses.
- Do not silently overwrite an already published immutable version.
- Use a new version for corrected immutable artifacts where the registry requires it.
- For visibility changes that are irreversible, treat the transition as a one-way decision and verify the target before executing it.
- Record whether rollback means reverting deployment, withdrawing a mutable pointer, disabling a workflow or publishing a corrective version. Registry publication may not be retractable.

A rollback of deployment does not erase the fact that a version was published.

## 8. Ownership boundaries: PC, ProjC, KB and development governance

- **PC (Product Cognition)** owns product meaning, capability intent, supported product/version promises and user-facing compatibility policy.
- **ProjC (Project Cognition)** owns repository and technical implementation facts: build/release workflows, artifact formats, dependency and deployment architecture, and evidence links.
- **KB (Knowledge Base)** may hold reusable operational knowledge, registry behavior, troubleshooting and lessons learned, subject to its own confirmation/publication lifecycle.
- **Development governance** owns the cross-project process: authorization gates, evidence requirements, release records, partial-publication handling and closeout expectations.
- **Source repositories** remain authoritative for code, manifests, workflows, tags and CI runs. Deployment systems remain authoritative for deployed state and runtime observations.

Do not move software release records into PC/ProjC/KB merely because those domains may link to them. Do not treat software package publication as formal cognition publication.

## 9. Closeout and capability reporting

After a release:
- Update the owning project's release/evidence record with exact source and artifact references.
- Update capability inventory only for claims proven by the release and relevant verification; distinguish published, public, deployable and accepted.
- Update PC/ProjC links when product promises or technical facts change.
- Submit reusable lessons to KB through its formal lifecycle; do not auto-publish them.
- Record remaining gaps and failed or unattempted channels explicitly.

A release may be published while the overall capability remains partially implemented or not accepted.

## 10. V1 non-goals

This standard does not introduce:
- A centralized release-management service or database schema.
- A universal semantic versioning policy for every repository.
- Automatic publication triggered solely by a Git tag.
- Automatic deployment or production promotion.
- A new PC, ProjC or KB object type.
- A claim that all linked projects currently implement this lifecycle.

Repositories may add stricter controls. Any exception to this baseline must be explicit, scoped and approved by the appropriate human owner.
