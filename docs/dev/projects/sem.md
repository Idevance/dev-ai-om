# Project: SEM

- Product: Idevance
- Project key: `sem`
- Repository: [Idevance/sem](https://github.com/Idevance/sem)
- Default branch: `main`
- Reviewed source pin carried forward: `4c4bce7038d1d67b49fdea13e74bf94ce85810a9`

## Purpose

SEM owns execution orchestration and infrastructure-side coordination: Runner identity/session, dispatch/delivery coordination, infrastructure reservation and release protocol.

## Integration boundaries

- AI-PM retains Product/Project, Goal, Requirement, Task, Run, business authorization, Delivery, Review and human Acceptance authority.
- SEM must not create a second AI-PM business Task/Run authority.
- Runner owns host-local process supervision; SEM owns infrastructure dispatch and execution coordination.
- Artifact owns artifact metadata and immutable artifact lifecycle.
- MCP is a communication interface, not an execution runtime.

## Current status

This page carries forward the most recent SEM source review pin. The 2026-12-08 Idevance-wide consolidation has revalidated repository identity and default branch, but has not repeated the full SEM source/PR/CI review. Do not interpret the pin as a new CI or runtime verification.

The previously reviewed baseline established signed Platform↔SEM HTTP APIs, inbox idempotency, ETag reads, signed responses and Runner identity/enrollment work, while the live Runner Data Channel/WSS and Windows/Linux client integration remained incomplete. The next audit must refresh all PR lifecycle and CI evidence against the current default branch.

## Follow-up

- Ratify Runner identity and Data Channel contracts.
- Implement durable Computer identity and single-execution reservation/fencing.
- Complete independent review and merge gates for Runner-related protocol work.
- Prove Windows and Linux clients against shared contract fixtures and real E2E.
- Preserve the distinction between identity protocol and execution dispatch protocol.
