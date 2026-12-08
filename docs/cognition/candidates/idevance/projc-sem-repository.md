# ProjC Candidate — SEM Project Repository

- Status: **Draft candidate — source-pinned; formal review pending**
- Domain: Project Cognition (ProjC)
- Product: **Idevance**
- Project: **SEM**
- Repository: [Idevance/sem](https://github.com/Idevance/sem)
- Default branch: `main`
- Observed commit: [`4c4bce7038d1d67b49fdea13e74bf94ce85810a9`](https://github.com/Idevance/sem/commit/4c4bce7038d1d67b49fdea13e74bf94ce85810a9)
- Last verified: 2026-12-08

> This is a technical repository candidate for the SEM Project, not a formal ProjC object. No canonical object ID or published revision is asserted.

## 1. Product and Project placement

Idevance is the Product. SEM is one of its five Projects. This candidate describes the SEM service and its independently versioned Rust SDK workspace.

## 2. Repository structure

The root Cargo workspace contains:

- `apps/sem-server` — SEM HTTP service.
- `crates/sem-domain` — execution-infrastructure domain model and invariants.
- `crates/sem-protocol` — Platform/Runner protocol contracts.
- `crates/sem-application` — application orchestration.
- `crates/sem-infrastructure` — persistence, transport and cryptographic adapters.
- `sdks/rust` — separate Rust SDK workspace with its own MSRV/lockfile and publication pipeline; it is excluded from the root workspace.

Evidence: [root Cargo.toml at audited commit](https://github.com/Idevance/sem/blob/4c4bce7038d1d67b49fdea13e74bf94ce85810a9/Cargo.toml), [README at audited commit](https://github.com/Idevance/sem/blob/4c4bce7038d1d67b49fdea13e74bf94ce85810a9/README.md).

## 3. Responsibility boundary

SEM owns Runner enrollment/connection/authentication at its edge, Runner control protocol and transport, infrastructure-only execution dispatch/resource admission, runtime-control coordination, authenticated Runner process observations, SEM-local persistence/recovery and Platform–SEM integration contracts.

SEM does not own AI-PM Project, Task, Run, business approvals, business results or final acceptance. It must not share AI-PM's business database or interpret opaque prompt content as business authority.

## 4. Implemented source facts at the observed commit

The previously inspected mainline includes signed Platform↔SEM HTTP execution APIs:

- `POST /internal/sem/v1/executions`
- `GET /internal/sem/v1/executions/{id}`
- `POST /internal/sem/v1/executions/{id}/release`

The inspected implementation also includes inbox idempotency, ETag reads, signed responses and Runner identity/enrollment components. These APIs and local tests do not prove the live Runner Data Channel client or cross-platform E2E.

## 5. Open implementation boundaries

At the 2026-12-08 PR snapshot:

- [SEM PR #36](https://github.com/Idevance/sem/pull/36) is open and non-Draft; it renames the public SDK crates to `idevance-sem-protocol` and `idevance-sem-sdk`. Its three relevant CI workflows succeeded. It is not merged or published.
- Runner Data Channel V1 and its hardening/review work remain Draft PRs (#23–#28).
- Runner revoke/re-enrollment work remains Draft (#33/#35).
- Single execution per Computer policy remains Draft (#9).
- Windows/Linux Runner clients are not proven by this repository's mainline alone.

The current main source still contains historical `cognivance-sem-sdk` / `cognivance-sem-protocol` package names. PR #36 is the migration proposal.

## 6. ProjC facts vs. PC semantics

SEM technical modules and protocol entities belong to ProjC. Product capabilities such as “execution orchestration” belong to Idevance Product Cognition (PC). A PC capability ↔ SEM module `implements` relation requires explicit typed evidence and the formal relationship-authoring/publication path; repository presence does not create it automatically.

## 7. Provenance and maintenance

- Product: Idevance
- Project: SEM
- Repository: `Idevance/sem`
- Source pin: `main @ 4c4bce7038d1d67b49fdea13e74bf94ce85810a9`
- Source facts: root README, root Cargo workspace, protocol/API implementation and current PR/CI snapshot.
- Next review trigger: SEM protocol/SDK changes, Runner Data Channel ratification, identity lifecycle changes or default-branch movement.

No ProjC object or relationship has been created or published by this document.
