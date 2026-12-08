# Project: Artifact

- Product: Idevance
- Project key: `artifact`
- Repository: [Idevance/artifact-service](https://github.com/Idevance/artifact-service)
- Default branch: `main`
- Current main pin: `7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`

## Purpose

Artifact owns artifact metadata, immutable versions, content identity, delegation and artifact lifecycle. It provides storage infrastructure for AI-PM deliveries and other product capabilities.

## Integration boundaries

- Artifact records do not replace AI-PM Task, Run, Delivery, Review or Acceptance business records.
- Artifact version/content identity must remain explicit and immutable.
- File bytes and metadata have separate ownership and must be reconciled through the published service contract.
- A stored artifact does not itself mean a Delivery was accepted.

## Current status — 2026-12-08

The main branch contains PostgreSQL metadata and immutable artifact versions, File Service-backed object bytes, generation-job coordination/recovery and optional SeeCode worker execution. Public distribution migration to crates.io/GHCR was merged in PR #34.

Current open PR snapshot:

| PR | State | Scope |
|---|---|---|
| [#36](https://github.com/Idevance/artifact-service/pull/36) | Open, non-Draft; CI successful | Rename public SDK packages to `idevance-artifact-contract` and `idevance-artifact-client`; update consumers, lockfiles and release workflow |
| [#35](https://github.com/Idevance/artifact-service/pull/35) | Open, non-Draft; one CI success and one cancelled run | Fix readiness endpoint to report the actual configured storage mode |

PR #35 corrects the readiness claim when File Service configuration is missing/invalid. It does not implement or enable the missing File Service capability; fail-closed storage behavior remains.

Neither PR #35 nor #36 is merged in this snapshot. The SDK rename PR reports successful local checks and CI; package publication remains a separate release action.

## Follow-up

- Independently review and merge SDK rename #36, then publish contract before client under the release workflow.
- Revalidate PR #35 and confirm readiness reports the real storage mode without weakening fail-closed behavior.
- Verify Grant/API authorization, idempotency/version behavior and readiness reporting.
- Verify Artifact → AI-PM Delivery → Review → Acceptance evidence path.
- Align downstream AI-PM SDK dependencies after renamed packages are resolvable.
