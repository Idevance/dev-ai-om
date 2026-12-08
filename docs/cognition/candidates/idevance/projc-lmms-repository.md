# ProjC Candidate — LMMS Project Repository

- Status: **Draft candidate — source-pinned; formal review pending**
- Domain: Project Cognition (ProjC)
- Product: **Idevance**
- Project: **LMMS**
- Repository: [Idevance/infra](https://github.com/Idevance/infra)
- Default branch: `main`
- Observed commit: [`5bfb5ada154feba07b3cd55aba4e191e56e7e508`](https://github.com/Idevance/infra/commit/5bfb5ada154feba07b3cd55aba4e191e56e7e508)
- Last verified: 2026-12-08

> The GitHub repository is currently named `infra`; LMMS is the Idevance Project identity used in product and integration documentation. This candidate does not assert that the repository has been renamed.

## 1. Repository structure

The Rust workspace contains shared libraries and services, including:

- API Gateway.
- Token Service.
- IAM Service.
- Notification Service.
- Audit Service.
- File Service.
- Shared JWT, Consul, database, authorization, telemetry, health and cryptographic crates.
- Rust SDK crates for file, token, IAM, audit and notification capabilities.

Evidence: [Cargo.toml at audited commit](https://github.com/Idevance/infra/blob/5bfb5ada154feba07b3cd55aba4e191e56e7e508/Cargo.toml), [README at audited commit](https://github.com/Idevance/infra/blob/5bfb5ada154feba07b3cd55aba4e191e56e7e508/README.md).

## 2. Responsibility boundary

LMMS owns model-management and shared platform capabilities used by Idevance Projects, including service identity/token/JWT and file-service capabilities. Its service APIs and published SDKs are the integration boundary.

- AI-PM retains business authorization and Project/Task/Run governance.
- Token Service provides service identity/token capabilities; it does not replace AI-PM business authorization.
- File Service owns file-byte storage and access.
- Artifact owns artifact metadata, immutable versions and artifact semantics.

The previously audited File Service supports local and S3-compatible storage backends. The current root README remains generic “Coder Micro Services” documentation and does not yet present the LMMS Product identity.

## 3. Integration evidence

The AI-PM source pin declares `digua_common_jwt`, `digua_common_consul` and `digua_file_sdk` version 1.9.0 from the internal Kellnr registry. Manifest/lockfile resolution is not proof that deployed services run the same version.

Four workflows associated with the audited main source pin succeeded:

- OpenAPI Generation Validation.
- Database Dialect Matrix.
- Logic Tests (no infra).
- Core Rust Crate Tests.

## 4. Open gaps

1. Reconcile deployed LMMS service versions with AI-PM and Artifact consumer SDK versions.
2. Verify Kellnr package availability, lockfile resolution and compatibility.
3. Verify File Service and token-service/JWKS integration end to end.
4. Decide whether/when to align the repository name and README with the LMMS Project identity.

## 5. ProjC facts vs. PC semantics

LMMS service and crate boundaries belong to ProjC. Product-level capabilities such as “model management” and “shared file services” belong to Idevance PC. A PC capability ↔ LMMS module `implements` relation requires explicit typed evidence and the formal relationship-authoring/publication path.

## 6. Provenance and maintenance

- Product: Idevance
- Project: LMMS
- Repository: `Idevance/infra`
- Source pin: `main @ 5bfb5ada154feba07b3cd55aba4e191e56e7e508`
- Next review trigger: service/SDK release, deployment changes, File Service or token/JWT contract changes, or repository identity migration.

No ProjC object or relationship has been created or published by this document.
