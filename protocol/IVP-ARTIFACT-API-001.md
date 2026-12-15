# IVP-ARTIFACT-API-001 — Artifact Service HTTP API

- Status: Approved machine-readable V1 contract; implementation partially available and explicitly P0-gated
- Contract version: 1.0.0-art03b
- Provider: Artifact Service (Idevance/artifact-service)
- Consumers: AI-PM and explicitly authorized platform clients
- Local development base URL: http://127.0.0.1:8110
- Canonical OpenAPI 3.1: https://github.com/Idevance/artifact-service/blob/main/openapi/openapi.yaml
- Implementation status: https://github.com/Idevance/artifact-service/tree/main/docs/implementation/artifact-service

## 1. Responsibility boundary

Artifact Service owns Artifact metadata, immutable Version metadata/state, external business references and GenerationJob metadata/lifecycle. File bytes are owned by the platform File Service/object-storage plane; Artifact Service does not hold long-lived object-storage credentials.

AI-PM remains authoritative for business Task/Run/approval/acceptance. An Artifact reference is not proof that a business delivery has been accepted.

## 2. Service and base URL

- Local development server: http://127.0.0.1:8110.
- Health/readiness: GET /v1/health and GET /v1/ready.
- Business routes are under /v1.
- JSON bodies follow the OpenAPI schemas.
- The local URL is not a production endpoint; production service discovery is deployment configuration.

## 3. Authentication and scope

Business endpoints require Authorization: Bearer with a short-lived Project/action-scoped delegated credential. The credential must authorize the requested Project and action. Permission is never inferred from a caller-supplied Project or Artifact ID.

Global Generator registry read requires generation:read and no Project header. Project-scoped Artifact operations require matching Project delegation. Missing/invalid credentials return 401; insufficient action/scope returns 403.

Current README/OpenAPI report the production verifier fail-closed while P0 authorization work remains blocked. Do not treat documented business endpoints as usable until the P0 gate closes.

## 4. Operation inventory

| Method | Path | Operation | Semantics |
|---|---|---|---|
| GET | /v1/health | getHealth | Process liveness; no dependency probe |
| GET | /v1/ready | getReady | Dependency readiness; reports storage protocol blockage |
| GET | /v1/generators | listGenerators | Global Generator registry, action-scoped |
| POST | /v1/artifacts | createArtifact | Create logical Artifact; Idempotency-Key supported |
| GET | /v1/artifacts | listArtifacts | Project-scoped cursor pagination |
| GET | /v1/artifacts/{artifact_id} | getArtifact | Read metadata/current-version pointer |
| PATCH | /v1/artifacts/{artifact_id} | patchArtifact | Update non-version metadata with If-Match |
| POST | /v1/artifacts/{artifact_id}/versions | createVersionSession | Create pending Version after File Service object upload |
| GET | /v1/artifacts/{artifact_id}/versions | listVersions | List versions, newest version_number first |
| GET | /v1/artifacts/{artifact_id}/versions/{version_id} | getVersion | Read Version |
| POST | /v1/artifacts/{artifact_id}/versions/{version_id}/commit | commitVersion | Verify object fingerprint and commit Version |
| PUT | /v1/artifacts/{artifact_id}/current-version | setCurrentVersion | Move pointer only to READY Version, optimistic concurrency |
| POST | /v1/artifacts/{artifact_id}/references | createReference | Create external business reference; duplicate returns existing record |
| GET | /v1/artifacts/{artifact_id}/references | listReferences | List active references |
| DELETE | /v1/artifacts/{artifact_id}/references/{reference_id} | removeReference | Soft-delete reference |
| POST | /v1/artifacts/{artifact_id}/generation-jobs | requestGeneration | Request generation; currently unavailable until Generator Adapter exists |
| GET | /v1/generation-jobs/by-caller-request/{caller_request_id} | getGenerationJobByCallerRequest | Resolve Job by caller-generated request ID |
| GET | /v1/generation-jobs/{job_id} | getJob | Read Job status |
| POST | /v1/generation-jobs/{job_id}/cancel | cancelJob | Best-effort cancellation; terminal Job returned unchanged |

## 5. Version and concurrency semantics

- Artifact metadata uses ETag such as "r3"; updates send If-Match.
- ETag mismatch returns 409 VERSION_CONFLICT.
- Version creation is a pending session, not a committed Version.
- Version commit verifies object identity/fingerprint (including SHA-256) against the File Service object before state becomes ready.
- Current-version pointer may target only a READY Version and is updated optimistically.
- Artifact creation and generation requests support Idempotency-Key; exact key scope and conflict semantics are in OpenAPI.
- Pagination uses cursor and limit; exact bounds/defaults are in OpenAPI.

## 6. Payload and errors

OpenAPI defines a unified structured error envelope and stable ART-01 error codes. Documented cases include 401/403 auth failures, 404 absence/visibility, 409 optimistic-concurrency or idempotency conflicts, 413 payload too large (256 KiB for generation request), 503 storage unavailable / generator unavailable and internal errors. Branch on stable error code, not message text.

## 7. Implementation status

README/OpenAPI report:
- Implemented: health, readiness, Generator registry read, Artifact metadata CRUD, References, GenerationJob query/cancel.
- P0 blocked: Version upload-session/commit depends on File Service upload/finalize contract.
- Not implemented: GenerationJob creation; currently returns 503 GENERATOR_UNAVAILABLE.
- Production business authorization verifier is fail-closed while P0 remains open.

Therefore this API document is the approved wire contract, but not every operation is usable. Keep per-operation implementation status explicit.

## 8. Conformance

Artifact OpenAPI contract tests, SDK consumer contract tests and real-service integration tests are authoritative evidence. Consumers use the independently published idevance-artifact-client and contract crate rather than recreating DTOs/signatures. On SDK upgrade, rerun consumer contract suite described in service README.

## 9. Source-change rule

OpenAPI is the unique API description source in Artifact Service. Any route, field, error code, auth scope, ETag, idempotency or state-transition change updates OpenAPI and contract tests in the same change set, then updates this central record if semantics/status changed.
