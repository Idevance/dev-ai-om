# Project: SEM

- Product: Idevance
- Project key: `sem`
- Repository: [Idevance/sem](https://github.com/Idevance/sem)
- Default branch: `main`
- Current main pin: `4c4bce7038d1d67b49fdea13e74bf94ce85810a9`

## Purpose

SEM owns execution orchestration and infrastructure-side coordination: Runner identity/session, dispatch/delivery coordination, infrastructure reservation and release protocol.

## Integration boundaries

- AI-PM retains Product/Project, Goal, Requirement, Task, Run, business authorization, Delivery, Review and human Acceptance authority.
- SEM must not create a second AI-PM business Task/Run authority.
- Runner owns host-local process supervision; SEM owns infrastructure dispatch and execution coordination.
- Artifact owns artifact metadata and immutable artifact lifecycle.
- MCP is a communication interface, not an execution runtime.

## Current status — 2026-12-08

The main branch has signed Platform↔SEM HTTP APIs, inbox idempotency, ETag reads, signed responses and Runner identity/enrollment work. These HTTP APIs do not by themselves establish a live Runner execution channel.

Current Runner-related open PR snapshot:

| PR | State | Scope |
|---|---|---|
| [#36](https://github.com/Idevance/sem/pull/36) | Open, non-Draft; CI successful | Rename public SDK crates to `idevance-sem-protocol` and `idevance-sem-sdk` |
| [#35](https://github.com/Idevance/sem/pull/35) | Draft | Runner identity revocation + same-Computer re-enrollment implementation |
| [#33](https://github.com/Idevance/sem/pull/33) | Draft | Runner identity invalidation design |
| [#28](https://github.com/Idevance/sem/pull/28) | Draft | Runner Data Channel R2 hardening |
| [#25](https://github.com/Idevance/sem/pull/25) | Draft | Runner Data Channel independent source review |
| [#24](https://github.com/Idevance/sem/pull/24) | Draft | Runner Data Channel V1 implementation |
| [#23](https://github.com/Idevance/sem/pull/23) | Draft | Runner Data Channel V1 protocol draft |
| [#9](https://github.com/Idevance/sem/pull/9) | Draft | Single execution per Computer policy |

PR #36's SEM Protocol Contract Validation, SDKs and CI workflows completed successfully on its head commit. It is still open and is not merged or published. The other listed PRs remain proposals/implementation work, not a ratified, end-to-end production Runner channel.

## Follow-up

- Independently review and merge SDK rename #36, then publish under the explicit release process.
- Complete Data Channel and identity protocol reviews, including single-Computer slot and revoke/re-enrollment semantics.
- Implement Windows/Linux clients against ratified schemas and shared fixtures.
- Prove durable delivery, replay, fencing, cancellation, release and uncertainty behavior in real E2E.
- Preserve the distinction between identity protocol and execution dispatch protocol.
