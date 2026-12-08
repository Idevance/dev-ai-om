# ProjC Candidate — Artifact Project Repository

- Status: **Draft candidate — source-pinned; formal review pending**
- Domain: Project Cognition (ProjC)
- Product: **Idevance**
- Project: **Artifact**
- Repository: [Idevance/artifact-service](https://github.com/Idevance/artifact-service)
- Default branch: `main`
- Observed commit: [`7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`](https://github.com/Idevance/artifact-service/commit/7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4)
- Last verified: 2026-12-08

> This is a technical repository candidate for the Artifact Project, not a formal ProjC object or a release-readiness approval.

## 1. Repository structure

The Rust workspace includes:

- `apps/artifact-api` — HTTP API server.
- `apps/artifact-worker` — job coordination and optional generation execution.
- `crates/artifact-domain` — domain model and invariants.
- `crates/artifact-application` — application services and ports.
- `crates/artifact-infrastructure` — PostgreSQL persistence, fail-closed validators and LMMS File Service adapter.
- `crates/artifact-contract` — public DTO/error contract.
- A Rust client SDK (historical package `cognivance-artifact-client` on the observed main pin).
- `migrations/`, OpenAPI source, release scripts and integration tests.

Evidence: [Cargo.toml at audited commit](https://github.com/Idevance/artifact-service/blob/7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4/Cargo.toml), [README at audited commit](https://github.com/Idevance/artifact-service/blob/7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4/README.md).

## 2. Responsibility boundary

Artifact owns artifact metadata, immutable versions, content identity, delegation and artifact lifecycle. File bytes are stored through LMMS File Service/object storage; Artifact metadata does not replace the bytes service.

An Artifact record or version does not itself mean an AI-PM Delivery was submitted, reviewed or accepted. AI-PM remains the business authority for Task/Run/Delivery/Review/Acceptance.

## 3. Implemented source facts at the observed commit

The previously audited mainline includes PostgreSQL metadata and immutable artifact versions, File Service-backed object bytes, generation-job coordination/recovery, optional SeeCode worker execution, config-gated execution and output hash/verification paths. Public distribution migration to crates.io/GHCR was merged in PR #34.

## 4. Open PR snapshot

- [Artifact PR #36](https://github.com/Idevance/artifact-service/pull/36) is open and non-Draft. It targets `idevance-artifact-contract` and `idevance-artifact-client`, updates consumers/locks/release workflow and reports successful CI. It is not merged or published.
- [Artifact PR #35](https://github.com/Idevance/artifact-service/pull/35) is open and non-Draft. It corrects readiness reporting so the API reports the actual configured storage mode. One CI run succeeded and one was cancelled in the captured snapshot. The fix does not implement a missing File Service capability or weaken fail-closed behavior.

The observed main pin still has historical SDK package names and the Cargo `repository` metadata still points to the former personal-account repository URL. PR #36 updates the SDK naming and repository metadata on its branch.

## 5. ProjC facts vs. PC semantics

Artifact's API, persistence, immutable-version and generation modules belong to ProjC. Product capabilities such as “artifact lifecycle” belong to Idevance PC. A PC capability ↔ Artifact module `implements` relation requires explicit typed evidence and the formal relationship-authoring/publication path.

## 6. Provenance and maintenance

- Product: Idevance
- Project: Artifact
- Repository: `Idevance/artifact-service`
- Source pin: `main @ 7bcbf0cfd7fdd477b8a14c6d4b430d19c094ecd4`
- Next review trigger: SDK rename/publication, readiness change, delegation/authentication changes, File Service contract changes or default-branch movement.

No ProjC object or relationship has been created or published by this document.
