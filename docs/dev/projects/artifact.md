# Project: Artifact

- Product: Idevance
- Project key: `artifact`
- Repository: [Idevance/artifact-service](https://github.com/Idevance/artifact-service)
- Default branch: `main`
- Reviewed source pin carried forward: `7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`

## Purpose

Artifact owns artifact metadata, immutable versions, content identity, delegation and artifact lifecycle. It provides storage infrastructure for AI-PM deliveries and other product capabilities.

## Integration boundaries

- Artifact records do not replace AI-PM Task, Run, Delivery, Review or Acceptance business records.
- Artifact version/content identity must remain explicit and immutable.
- File bytes and metadata have separate ownership and must be reconciled through the published service contract.
- A stored artifact does not itself mean a Delivery was accepted.

## Current status

The source pin above is the current main commit identified during the 2026-12-08 repository inventory. The previously completed Artifact review recorded PostgreSQL metadata/immutable versions, File Service-backed bytes, generation-job coordination/recovery and optional SeeCode worker execution. Public distribution migration to crates.io/GHCR was merged in PR #34.

The current update has not repeated the full Artifact source/PR/CI review. In particular, previously identified readiness-reporting and delegation/issuance concerns must be rechecked against current main and open PR state before marking the Project fully audited or release-ready.

## Follow-up

- Revalidate Grant/API authorization, idempotency/version behavior and readiness reporting.
- Verify Artifact → AI-PM Delivery → Review → Acceptance evidence path.
- Reconcile crate names and consumer lockfiles with the Idevance SDK naming standard.
- Verify release workflow/tag behavior and published package/image provenance.
