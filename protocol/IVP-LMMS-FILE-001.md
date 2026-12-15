# IVP-LMMS-FILE-001 — LMMS File Service API

- Status: Existing OpenAPI contract; central behavior review pending
- Provider: Idevance/infra — services/file-service
- OpenAPI: https://github.com/Idevance/infra/blob/main/services/file-service/openapi.yaml
- Consumer SDK: https://github.com/Idevance/infra/tree/main/sdk/file-services

## Purpose and ownership

File Service owns file object upload/download, metadata lookup/listing and presigned URL creation. Artifact Service owns Artifact metadata and Version state but relies on File Service for object bytes. The two APIs are separate protocols; an Artifact Version reference is not an upload protocol.

## Operation inventory

| Method | Path | operationId |
|---|---|---|
| GET | /file/internal/migrations/state | handler |
| GET | /file/list | query_files |
| POST | /file/presign | create_presign |
| POST | /file/upload | upload_file |
| GET | /file/{id} | download_file |
| DELETE | /file/{id} | delete_file |
| GET | /file/{id}/info | get_file_info |

## Wire contract and integration

The linked OpenAPI defines exact multipart/form fields, query parameters, file metadata response, presign request/response, authorization scopes, size limits and error envelope. These field-level details must be taken from the schema, not reconstructed from client code.

Artifact Service's current Version workflow expects the caller to upload the object through File Service first, then create a pending Version session and commit it through Artifact Service after object fingerprint verification. The File Service upload/finalize semantics remain a blocking integration dependency in Artifact Service's P0 status record.

## Consumer rules

- Use the official file-services SDK or the published OpenAPI contract.
- Keep file bytes in File Service/object storage; do not send file bodies to Artifact metadata endpoints.
- Do not store long-lived object-storage credentials in consumers.
- Preserve project/tenant scope and presigned URL expiry/one-time semantics from the exact OpenAPI.
- Never assume upload success means Artifact Version commit or business delivery acceptance.
