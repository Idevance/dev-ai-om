# Project: LMMS

- Product: Idevance
- Project key: `lmms`
- Repository: [Idevance/infra](https://github.com/Idevance/infra)
- Default branch: `main`
- Reviewed source pin carried forward: `5bfb5ada154feba07b3cd55aba4e191e56e7e508`

## Purpose

LMMS owns model-management and shared platform services used across Idevance, including token/JWT, IAM, notification, audit and file-service capabilities.

## Integration boundaries

- AI-PM and other Projects consume published SDK/API contracts; they do not silently copy LMMS service implementations.
- Token/JWT service owns its service identity/key publication contract; it does not replace AI-PM business authorization.
- File Service owns file-byte storage and access; Artifact owns artifact metadata and immutable artifact semantics.
- Repository HEAD, SDK registry availability and deployed service versions are separate evidence dimensions.

## Current status

The current main pin is the latest source baseline carried forward from the prior LMMS review. That review identified a Rust microservices workspace with API Gateway, Token, IAM, Notification, Audit and File Service capabilities, plus shared JWT/Consul/database/authz/telemetry crates. File Service supports local and S3-compatible backends. Four workflows associated with the audited source pin were successful.

This 2026-12-08 consolidation revalidated repository mapping (`Idevance/infra`) and default branch but did not repeat the full LMMS source/CI/deployment audit. The repository-facing name remains `infra`; this is a Project/repository identity alignment item, not evidence of a service defect.

## Follow-up

- Revalidate deployed service versions against AI-PM and Artifact consumers.
- Verify Kellnr SDK availability, Cargo.lock resolution and published compatibility.
- Review File Service and token-service/JWKS integration end to end.
- Decide whether/when to align the repository name and README identity with the LMMS Project.
