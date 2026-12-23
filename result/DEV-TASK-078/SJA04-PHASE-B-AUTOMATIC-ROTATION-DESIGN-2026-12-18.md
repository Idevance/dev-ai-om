# SJA-04 Phase B — Automatic Bootstrap Credential Rotation Design Candidate

- Task: [DEV-TASK-078](../../docs/开发/任务/DEV-TASK-078-sja-04-bootstrap-credential-rotation-audit.md)
- Status: **Design candidate / Owner decision required**
- Date: 2026-12-18
- Owner direction: Option A — automatic Bootstrap credential rotation; Phase B design authorized
- Source baseline: `Idevance/infra main@9289d3dae5a3fca2de4674c4a4985e920da37e10`
- Protocol baseline: [IVP-LMMS-TOKEN-001](../../protocol/IVP-LMMS-TOKEN-001.md)
- Phase A evidence: [SJA04-PHASE-A-AUDIT-2026-12-18](SJA04-PHASE-A-AUDIT-2026-12-18.md)

## 1. Purpose and non-goals

Design an automatic recovery path for the two currently evidenced in-repository SJA-02 consumers (`iam-service` and `notification-service`) when their Bootstrap credential is rejected. A consumer must obtain and adopt a replacement without authenticating the recovery operation with the rejected credential.

This document is a design candidate, not an approved protocol or implementation specification. It does not authorize source changes, new endpoints, new grants, secret-manager integration, credential operations, deployment changes, or migration of external consumers.

Out of scope: SJA-05 JWT Provider abstraction, SJA-06 HTTP Client integration, SJA-07 external/per-tenant consumer migration, changes to JWT claims/audience/grants/TTL, and changes to Service-JWT mint semantics.

## 2. Verified baseline and hard constraints

1. Token Service already has a privileged Bootstrap Token rotate operation. It returns new plaintext once, stores a digest, records an audit event, and optionally keeps the old digest valid for a grace interval.
2. The rotate management route requires a caller Service JWT for `aud=token-service` and a subject in the independent `TOKEN_SERVICE_BOOTSTRAP_TOKEN_ADMINS` allowlist. The allowlist is fail-closed when empty.
3. The two in-repository consumers load `SERVICE_BOOTSTRAP_TOKEN` at process startup into `ServiceJwtConfig.bootstrap_token: String`. SJA-03 re-mints Service JWT using that same configured value; it cannot replace it.
4. The seed JSON is insert-if-absent. Editing it does not rotate an existing owner's database credential.
5. No inspected evidence establishes an LMMS/infra platform workload identity, external secret manager, secret synchronization agent, live reload facility, or automatic distribution channel. Their existence and operational ownership remain **unverified**. An adjacent Idevance/ai-pm code-facts audit (2026-11-06, repository baseline `master@db466ab`) explicitly records **no KMS/Vault** and an environment-derived `AI_PM_SECRET_KEY`; that is evidence the AI-PM implementation does not currently provide a reusable KMS/Vault capability, not proof about every Idevance deployment.
6. The existing rotate operation has no evidenced idempotency key / durable operation-result contract. A lost response after a successful rotation is therefore a critical ambiguity: a blind retry may rotate again, while the one-time plaintext from the first operation cannot be recovered from the digest.

Security invariants:

- Never use the rejected consumer Bootstrap credential to authorize its own recovery.
- Never grant a consumer authority to rotate its own credential merely because it received 401.
- Keep rotation authority separate from ordinary Service-JWT grants and from the existing bootstrap-admin allowlist.
- Never log, persist in plaintext audit, or emit in telemetry/test output any Bootstrap token, Authorization header, JWT body, or secret-manager payload.
- Fail closed if the independent authority, secret destination, or consumer adoption cannot be verified.
- A successful Token Service rotation is not considered complete until the replacement is durably available to the intended consumer and the consumer has demonstrated successful minting with it.

## 3. Candidate authority and distribution models

| Model | Recovery authority | Secret distribution / adoption | Advantages | Main risks / gaps | Assessment |
|---|---|---|---|---|---|
| M1 — Operator-driven rotation | Human administrator using the existing user-JWT management path or an already-authorized admin service | Operator writes deployment secret and restarts/reloads consumers | Uses existing administrative authority; simple recovery path; no consumer self-privilege | Requires human action; not automatic; manual copy errors | Safe fallback / break-glass, but does not meet Option A target |
| M2 — Independent control-plane rotator + secret manager | Dedicated control-plane workload identity, independent of target consumer credentials; narrowly scoped authority for named owners | Rotator coordinates Token Service rotation and secret-manager versioning; consumers read through an approved secret provider or mounted-file reload | Separates authority from failed consumer; centralized audit; can automate delivery and adoption | No evidence the required workload identity / secret manager exists; current rotate API lacks evidenced idempotent result handling; requires ownership and protocol decisions | **Preferred target candidate, conditional on platform capability proof and protocol design** |
| M3 — Token Service self-service recovery endpoint | Consumer presents a second independent credential or workload identity to a dedicated recovery API | Token Service returns/places a replacement in a trusted secret destination | Potentially direct and fast | Without a second trust root it recreates the circular-authentication defect; new endpoint and protocol; broad risk of accidental self-rotation privilege | Do not pursue unless an independent workload identity already exists and is explicitly approved |
| M4 — Consumer retries existing rotate API | Consumer uses its current Bootstrap credential / Service JWT | Consumer attempts to rotate itself | Superficially small implementation | Impossible after the credential is rejected; same credential cannot mint the Service JWT needed by the admin route | Rejected |

### Recommended direction

Continue designing **M2**, not as an approved implementation choice but as the leading candidate. It is the only candidate that naturally separates the failed consumer from the authority capable of replacing its credential while retaining a centralized secret source.

M2 is viable only if Phase B can prove or obtain explicit Owner approval for all of the following:

- An independently authenticated control-plane identity (not derived from the target consumer Bootstrap token).
- A narrowly scoped authorization mapping from that identity to the exact Bootstrap owner(s) it may rotate.
- An approved secret manager / delivery channel with access controls, versioning, audit and recovery semantics.
- A consumer-side adoption mechanism that can update the in-memory credential without logging it or requiring an unsafe restart.
- An idempotent rotation operation or equivalent durable operation protocol.

If any of these capabilities do not already exist, do not invent or silently introduce them. Record the missing platform capability and return to the Owner for a separate decision. M1 remains the documented break-glass fallback; it must not be represented as automatic rotation.

## 4. Proposed end-to-end flow (M2 candidate)

1. **Detect:** Consumer receives exact HTTP 401 for Service-JWT mint using its current Bootstrap credential. Preserve SJA-02 error visibility and avoid a tight retry loop. Do not treat 403, 429, 5xx or transport errors as proof that the Bootstrap credential is rejected.
2. **Request recovery:** Consumer reports only its stable owner/service identity and a non-secret failure correlation ID to the approved control plane. It does not submit the rejected token.
3. **Authorize:** Control plane authenticates using its independent workload identity and checks an explicit owner allowlist/policy. The consumer cannot choose an arbitrary owner or grant itself rotation rights.
4. **Coordinate rotation:** Control plane initiates a durable, idempotent rotation operation at Token Service. Existing rotate behavior may be reused only if the idempotency and secret-result problem is resolved without weakening authorization. A plain blind retry of the current one-shot rotate endpoint is unsafe.
5. **Publish secret:** The replacement is committed to an approved secret-manager version under the exact owner key. The old credential remains valid only for the Owner-approved overlap window. The secret value is never written to ordinary logs, audit events or task artifacts.
6. **Adopt:** Consumer obtains the new version through the approved provider/channel and atomically swaps its in-memory Bootstrap credential. In-flight mint calls may finish with the old value; new mint attempts use the new value. The cache must not expose the plaintext through Debug, tracing or error formatting.
7. **Prove recovery:** Consumer performs a Service-JWT mint with the new credential. Only after success does the control plane mark the rotation operation complete and schedule/recommend retirement of the old credential according to the approved grace policy.
8. **Reconcile:** On ambiguous timeout or process restart, controller resumes by operation ID and queries operation state; it must not generate a second unrelated credential. If the secret was published but consumer adoption is not confirmed, retain the overlap only within a bounded policy and alert.
9. **Fallback:** If independent auth, secret publication, adoption or mint verification fails, stop automatic rotation, preserve fail-closed behavior, emit a secret-free actionable alert, and require M1 operator recovery. Do not loop rotate operations.

## 5. Critical protocol and lifecycle decisions

### 5.1 Idempotency and one-time plaintext

The current one-time plaintext response is not sufficient for a reliable controller across network timeouts. The design must choose one of these patterns before implementation:

- **Operation resource:** caller supplies an idempotency/operation ID; Token Service durably records the result state; authorized caller can retrieve the same result for a bounded period. If plaintext must be retrievable after a lost response, it must be protected at rest (e.g. envelope encryption with a separately managed key) and deleted after successful handoff/expiry.
- **Caller-generated secret:** an independently authorized controller generates a high-entropy replacement, writes it to the secret manager, and asks Token Service to atomically activate its digest under an idempotent operation ID. This requires a new/changed provider contract and careful proof that the secret is durably stored before activation.
- **No automatic retry:** unsafe for unattended automation and not recommended.

No option is selected here. The current API must not be assumed idempotent.

### 5.2 Authority model

Preferred candidate: a dedicated control-plane principal with an independent workload identity, plus an explicit owner-scoped permission. Do not reuse the consumer's principal; do not broaden `TOKEN_SERVICE_BOOTSTRAP_TOKEN_ADMINS` to all service identities. Whether this can be represented through the existing Service-JWT admin route or requires a distinct permission/endpoint is unresolved and must be checked against the actual grant model and central protocol.

A break-glass human administrator remains available for recovery of the control plane itself. The root of trust must be documented; no credential system is self-healing without an independent trust anchor.

### 5.3 Secret source of truth and delivery

Candidate source of truth: versioned external secret manager; Token Service remains authoritative for whether a digest is active, while the secret manager is authoritative for the consumer-readable plaintext version. These two systems cannot share a database transaction. The controller therefore needs explicit ordered steps, reconciliation and bounded compensation.

Mounted-file delivery is a possible adapter only if the platform proves atomic file replacement, permission isolation, version visibility and reliable consumer reload. Environment variables alone are startup-bound and do not satisfy hot adoption.

### 5.4 Overlap, revocation and rollback

- Use the existing grace capability only with a bounded Owner-approved duration; do not invent a numeric duration in this design.
- Do not revoke the old token before the replacement is durably published and the consumer has successfully minted with the new one.
- Do not keep the old token indefinitely after adoption.
- Rollback is not “reactivate the old plaintext” unless the Token Service explicitly supports and securely stores that operation. If the old credential is already revoked or expired, use a fresh controlled rotation or M1 recovery.
- A partial failure must be observable by operation state without exposing secret material.

### 5.5 Retry and backoff

- Exact 401 from Bootstrap-authenticated mint is the only automatic-rotation trigger.
- 403 is authorization/configuration failure, not permission to rotate.
- 429, 5xx and transport errors follow bounded transient retry behavior and do not rotate.
- One in-flight rotation per owner should be coordinated by the control plane; use durable operation identity rather than adding unnecessary consumer-side distributed locking.
- Persistent failures stop automatic attempts after a bounded policy and alert. Exact backoff, attempt ceiling and cooldown remain Owner decisions.

## 6. Scope proposal

Phase C, if separately authorized, should initially cover only the two evidenced in-repository consumers that already use SJA-02 background renewal:

- `iam-service`
- `notification-service`

It should not include `ai-pm`, `artifact-service`, other owners, per-tenant consumers or external repositories. Those remain out of scope / unknown and belong to a separately authorized SJA-07 migration.

## 7. Phase C acceptance criteria proposal

Before implementation is authorized, the Owner must accept a detailed design that proves:

- Independent root of trust and owner-scoped rotation authorization.
- Idempotent rotation semantics under success, timeout, retry and controller restart.
- Secret-manager ownership, access isolation, versioning, audit, retention and recovery.
- Consumer credential reload/adoption and no-plaintext logging guarantees.
- Old/new overlap, retirement, failure and rollback semantics.
- Exact 401 trigger matrix and bounded retry/backoff behavior.
- A mandatory Phase C automated test suite covering concurrency, duplicate operation IDs, lost response, partial publish, consumer restart, stale secret version, rejected new credential, overlap/retirement and break-glass recovery.
- Stateful Fake Token Service tests must prove operation-ID replay, rotation count, response-loss recovery, concurrent requests and controller restart behavior; a success-only in-memory Mock is not sufficient.
- Where idempotency relies on durable database state/transactions, an ephemeral-database integration test is required; an in-memory Fake alone cannot establish persistence guarantees.
- Phase C tests must run in CI and pass before review/implementation acceptance; test definitions or mocked success responses are not evidence of execution.
- Real-environment integration checks (workload identity, secret-manager permissions/delivery, actual Token Service integration, process-level consumer adoption/reload and successful mint) may be deferred until after test-server deployment, but are mandatory before automatic-rotation activation.
- Explicit protocol updates / registration if any cross-process contract changes.
- A rollout plan restricted to the two in-repository consumers, with no release/deployment performed until separately authorized.

## 8. Open Owner decisions / blockers

### 8.1 Ecosystem capability evidence

A read-only Idevance organization search found no concrete workload-identity/SPIFFE implementation matching this use case. The adjacent AI-PM security audit states that its current implementation has no KMS/Vault and derives its AES-GCM key from `AI_PM_SECRET_KEY` in the environment. Therefore, the preferred M2 design must not be described as immediately implementable using an existing Idevance-wide secret manager. The exact LMMS deployment host/orchestrator and any externally operated secret store remain unverified. A targeted authorized deployment/platform capability audit is required before M2 can advance beyond a candidate.


1. **Independent identity:** Does an existing platform workload identity/control-plane principal exist and may it be authorized to rotate only the two named Bootstrap owners? If not, should a new identity be introduced as a separately approved platform capability?
2. **Secret manager:** Which existing system, if any, is the approved source/distribution channel? No such system was evidenced in Phase A.
3. **Idempotency pattern:** Should Token Service own an operation resource with encrypted bounded result retrieval, or should the control plane generate the replacement and ask Token Service to activate its digest?
4. **Protocol boundary:** Is a new protocol/API contract acceptable if required? Any such contract must be registered and reviewed under IVP-LMMS-TOKEN-001 before implementation.
5. **Overlap / retry policy:** What grace window and bounded retry/cooldown policy should apply?
6. **Phase C scope:** Confirm only `iam-service` and `notification-service` initially.

Until these decisions and platform capability evidence are resolved, Phase B remains a design candidate and Phase C is blocked.



## 10. Owner-approved staged testing and test-server rollout policy (2026-12-18)

The Owner agreed that real-environment SJA-04 rotation verification may be deferred until after test-server deployment. This does **not** defer Phase C automated tests that can be reliably exercised with Mock/Fake components.

### Phase C — implementation, deterministic tests, review and CI

The following tests are mandatory in Phase C and required CI:

1. Trigger classification: exact Bootstrap-mint 401 may trigger rotation; 403, 429, 5xx and transport errors must not.
2. Concurrency and idempotency: concurrent requests for one owner and duplicate operation IDs converge on one durable operation.
3. Lost response: Token Service commits rotation but response is lost; retry and controller restart recover the same operation result, without a second rotation.
4. Partial publication: rotation succeeds but secret-manager publication fails; state/reconciliation remains observable and fail-closed.
5. Consumer adoption: Fake secret provider/version source proves the consumer switches versions, remints successfully, and does not keep using stale credentials.
6. Rejected replacement: a rejected new credential stops bounded automation and alerts; no infinite rotate loop.
7. Consumer/controller restart at intermediate states, overlap/retirement, and break-glass recovery.

**Test-double requirements:** use a stateful Fake Token Service that records operation IDs, state, rotation count and credential versions, and can inject concurrency, response loss and restarts. A Mock that simply returns success is insufficient to prove idempotency. Where correctness depends on durable database state or transaction semantics, add an integration test using an ephemeral test database; do not infer persistence correctness from an in-memory Fake.

All Phase C tests must actually execute and pass in CI. No test may be marked passed merely because its scenario is specified or its dependencies are mocked. No live credentials or production services are needed for this automated test layer.

### Phase D — test-server deployment with rotation disabled

- Complete implementation, code review and required CI first.
- Deploy to the test server with automatic rotation disabled by default / fail-closed.
- Verify basic startup/health, configuration loading and disabled-by-default behavior.
- Use test-only identities and credentials. No production credential, production service or production deployment is in scope.

### Phase E — deferred real-environment integration verification

These checks may be deferred until after Phase D, but are mandatory before automatic rotation is enabled:

- Real control-plane/workload identity authentication and owner-scoped authorization.
- Real secret-manager permissions, version publication, access isolation, audit and delivery.
- Real Token Service rotation integration and durable idempotent operation-result behavior.
- Actual consumer process adoption/reload of the published credential and successful Service-JWT mint using the replacement.
- Operational reconciliation, alerting and break-glass recovery in the test environment.

Mock/Fake tests cannot prove the real identity provider, secret-manager IAM, deployment wiring, or actual process-level credential delivery/reload. Phase E items must be recorded as **NOT RUN / DEFERRED** until executed; Phase C mocks do not satisfy them.

### Phase F — separately approved test-server activation

Enable automatic rotation on the test server only after Phase C CI and Phase E real-environment verification pass, and the Owner separately approves activation. Deployment alone is not permission to rotate credentials.

Production deployment and production activation each require separate authorization.

### Updated phase sequence

- Phase B: design candidate and Owner decisions.
- Phase C: implementation + mandatory Mock/Fake and ephemeral-database tests + code review/CI; automatic rotation remains disabled by default.
- Phase D: test-server deployment with automatic rotation disabled.
- Phase E: deferred real-environment integration verification, mandatory before activation.
- Phase F: test-server activation only after Phase C and Phase E pass and the Owner explicitly approves.
- Production rollout remains a separate authorization gate.

### Execution log

- 2026-12-18: Owner approved the distinction between mandatory Phase C Mock/Fake automated testing and deferred Phase E real-environment integration verification; documentation update only. No implementation, test execution, credential operation or deployment was authorized.


## 11. Phase B capability evidence recheck (2026-12-18)

A bounded read-only recheck was performed against `Idevance/infra main@9289d3dae5a3fca2de4674c4a4985e920da37e10`, the current Token Service OpenAPI contract, the central protocol record, and indexed Idevance repository evidence.

### Verified contract facts

- `POST /admin/bootstrap-tokens/{owner}/rotate` requires Bearer authentication. Its only declared parameter is optional `grace_period_sec`; it declares no request body, idempotency key, operation ID, or operation-result lookup. The response returns the replacement plaintext once.
- The route documents 401 for a missing/invalid Service JWT and 403 when the caller is not in `TOKEN_SERVICE_BOOTSTRAP_TOKEN_ADMINS`.
- Central protocol `IVP-LMMS-TOKEN-001` records the route but remains an existing OpenAPI contract with central behavior review pending. No durable idempotency contract is defined there.
- Therefore, the existing API contract cannot make a lost successful response safely retryable. A new/changed provider contract and durable state semantics are required for unattended automation.

### Capability search and evidence limits

A targeted GitHub code-search recheck searched Idevance repositories for workload identity/SPIFFE, Vault/External Secrets/secret-manager adapters, operation-ID rotation, and runtime secret watch/reload. No indexed matches were returned. Importantly, the same search integration returned no results for broad `bootstrap` and `secret` queries in `Idevance/infra`; absence of search results is consequently a tooling/index-coverage limitation and **must not be represented as proof of platform nonexistence**.

The adjacent `Idevance/ai-pm` indexed source/configuration references show `AI_PM_SECRET_KEY` supplied through environment configuration and used to derive an application encryption key. This is not evidence of a reusable platform Secret Manager or workload identity, and says nothing definitive about separately operated test-server infrastructure.

### Capability verdict

| Required capability | Evidence status | Design impact |
|---|---|---|
| Independent control-plane/workload identity | **UNVERIFIED** | M2 authority is not implementation-ready. |
| Owner-scoped authority for only the two target owners | **NOT ESTABLISHED** by current rotate contract | Do not broaden consumer privileges or the bootstrap-admin allowlist. |
| Approved Secret Manager and delivery channel | **UNVERIFIED** | Cannot approve secret publication or runtime adoption. |
| Durable idempotent rotation result | **NOT PRESENT** in current OpenAPI contract | Provider contract/design change required before unattended retry. |
| Consumer hot reload/adoption | **UNVERIFIED** by available deployment evidence | Actual process-level adoption remains a real-environment gate. |

M2 remains the leading **conditional candidate**, not an accepted implementation design. M1 operator-driven break-glass remains a fallback and does not meet the selected automatic-rotation objective.

### Idempotency candidate for Owner decision

A promising design to evaluate is: the independent controller generates a high-entropy replacement, writes it to the versioned secret destination, then asks Token Service to atomically activate the digest under a durable operation ID. This avoids requiring Token Service to retain/replay one-time plaintext after a lost response. It still requires a new/changed provider contract, a proven Secret Manager, and explicit handling of orphaned unpublished/unused versions. It is not selected or approved by this recheck.

### Required inputs before Phase C

1. Test-server orchestrator/host and the independent control-plane principal, including issuer, trust root, subject mapping and credential lifecycle.
2. Approved Secret Manager, owner-scoped access policy, versioning/audit, delivery path and consumer reload mechanism.
3. Owner decision on the idempotent provider contract (controller-generated secret + digest activation, or another fully specified durable operation-result design).
4. Owner approval of the exact initial owner scope (`iam-service`, `notification-service`), grace duration, retry ceiling and cooldown.
5. Protocol registration/review for any new cross-process contract under `IVP-LMMS-TOKEN-001`.

**Disposition:** Phase C remains blocked pending the evidence and Owner decisions above. This recheck is documentation-only; no live host, secret store, credential or production environment was accessed, and no implementation was authorized.


## 12. Test-server deployment capability audit (2026-12-18)

A bounded read-only audit inspected the current Idevance/infra main@9289d3dae5a3fca2de4674c4a4985e920da37e10 deployment tree and related runbooks. It did not connect to a host, use SSH, inspect GitLab variable values, read secrets, or contact a running service.

### Evidence from the checked-in deployment model

- docs-site/runbooks/secret-rotation.md explicitly says there is currently no automatic secret-rotation mechanism; Vault integration and rotation automation are future roadmap items. The runbook itself is draft / pending review.
- The Compose deployment example injects IAM_DEV_BT and NOTIFICATION_DEV_BT into the consumers as SERVICE_BOOTSTRAP_TOKEN; token-service seed JSON is mounted read-only. The deployment README instructs operators to distribute the one-time rotation plaintext into consumer deployment configuration manually.
- No Secret Manager publisher, workload-identity rotator, secret-sync agent, or consumer hot-reload mechanism was evidenced in the inspected deployment files. This is a bounded repository finding, not proof about externally managed infrastructure.
- .gitlab-ci.yml contains staging host/base-URL defaults, but the current pipeline workflow is disabled unless LMMS_CI_ENABLED=true; the declared stages are cleanup / test / build / e2e / perf, with no deploy stage/job. The separate deployment manual describes SSH deployment, so documentation and current pipeline state are not fully aligned.
- The repository labels its configured endpoint as staging but does not establish that it is the exact test server intended for SJA-04 Phase D. No live host configuration or runtime state was accessed.

### Capability assessment

| Capability | Evidence status |
|---|---|
| Actual Phase D test-server topology | UNCONFIRMED |
| Independent control-plane/workload identity | NOT EVIDENCED in repository deployment files; external provider UNVERIFIED |
| Approved Secret Manager and owner-scoped policy | NOT EVIDENCED in repository deployment files; external provider UNVERIFIED |
| Secret delivery | Manual environment/configuration distribution is documented in the example; automated publishing NOT EVIDENCED |
| Consumer hot reload/adoption | NOT EVIDENCED; example uses startup environment configuration |
| CI deployment path | Current .gitlab-ci.yml has no deploy stage/job; deployment manual is inconsistent with current pipeline |

### Required clarification

Confirm whether the intended SJA-04 test server is the repository-configured staging environment (STAGING_HOST / STAGING_BASE_URL) or another environment. If another environment, identify only its environment name and the non-secret repository/configuration location. Do not share credentials or secret values.

Disposition: M2 remains blocked and is not implementation-ready. Repository-level examples do not establish the independent authority, approved Secret Manager, automatic secret delivery, or process-level adoption needed for automatic rotation. No live host or secret material was accessed; no implementation, deployment, or credential operation was performed.


## 13. Owner execution direction (2026-12-18)

Owner authorized continued progress toward implementation and automated testing, with the requested order:

1. Complete design and implementation in reviewable PRs.
2. Run Mock/Fake automation and durable database integration tests in CI; fix failures and complete independent review.
3. Merge the completed work to main only after checks/review pass.
4. Deploy after merge, then perform real test-server verification.
5. Keep automatic rotation disabled by default until real-environment checks pass and activation is separately authorized.

Owner permits deletion/recreation of historical data and databases because there are currently no users. This is recorded as permission to rebuild disposable test/development databases and test data when needed. It does not authorize deleting production data or an unidentified live database. Before any destructive database operation, the target must be positively identified as non-production and the exact reset scope reviewed.

The lack of historical-data preservation requirements simplifies test-database setup, but durable idempotency still requires a real database integration test and migrations must remain correct.

### Remaining trust-root decision

The checked-in deployment audit has not evidenced an external workload identity or approved Secret Manager. Phase C cannot safely invent either. The implementation design must explicitly establish a rotator identity independent of the two target consumers, its bootstrap/trust-root lifecycle, and the restricted owner scope before code is written. No credential or secret values are to be requested or recorded in project documentation.


## 14. Owner direction — one-command first-boot secret initialization (2026-12-18)

The Owner clarified that the deployment should have one normal entry point: `docker compose up -d`. First-time generation of infrastructure secrets should happen automatically as part of Compose startup, not through a separate operator-run generator command.

### Repository evidence recheck

Against `Idevance/infra main@9289d3dae5a3fca2de4674c4a4985e920da37e10`:

- `examples/docker-deploy-full/config/token-service/README.md` says a missing `service-bootstrap.json` is generated exclusively by Token Service, with random secrets and Unix 0600 permissions.
- However, `examples/docker-deploy-full/start.sh` and `start.ps1` currently fail before Compose starts if that file is absent and instruct operators to copy the example and manually fill tokens. This makes the launcher behavior inconsistent with the Token Service first-boot capability.
- `examples/docker-deploy-full/.env.example` has no generated `AI_PM_SECRET_KEY`; it remains an operator placeholder.
- The AI-PM deployment currently injects `AI_PM_SECRET_KEY` into both `pm-api` and `ai-pm-worker` as an environment variable. No file-based key contract was found in the inspected AI-PM source.
- The Token Service seed JSON and AI-PM encryption key have different consumers and lifecycle requirements. They must not be conflated into one undifferentiated secret.

### Architectural consequence: Compose interpolation ordering

Docker Compose resolves project interpolation and host `.env` values before starting services. A bootstrap container cannot create a host `.env` file early enough for that same `docker compose up -d` invocation to use it. Thus a one-shot init service plus the existing environment-variable-only consumers is not sufficient.

To meet the Owner's one-command requirement, use a persistent, permission-restricted secret volume and file-based consumer contracts:

1. A one-shot Compose initializer creates missing files atomically and with restrictive permissions.
2. It creates the per-owner Bootstrap Token set and the Token Service seed JSON; each consumer receives only its own token file.
3. It creates one stable AI-PM encryption key file, mounted read-only into both `pm-api` and `ai-pm-worker`.
4. Consumers explicitly support file-based configuration (candidate names: `SERVICE_BOOTSTRAP_TOKEN_FILE`, `AI_PM_SECRET_KEY_FILE`) with fail-closed parsing and no secret-value logging.
5. Token Service reads the seed JSON from the same persistent secret volume. Its JWT signing-key keystore remains independently persisted and is not regenerated when an application database is reset.
6. Ordinary restarts/recreates preserve all generated values. Existing values are never overwritten. Incomplete or inconsistent state stops startup with a recovery message; it must not silently mint a replacement encryption key that would strand ciphertext.
7. Database credentials are a separate concern. They must not be regenerated as a side effect of resetting application data or rotating Bootstrap Tokens. Auto-generating them requires a separate connection-string/file-delivery design for every dependent service.

This architecture avoids host `.env` generation and makes `docker compose up -d` the single normal command. A wrapper script may remain as a convenience for image build/overlay selection, but it must not be required for secret correctness.

### Required tests and safety invariants

- Empty secret volume: all required files generated exactly once; all owner tokens are unique; generated seed schema is valid.
- Restart/recreate: byte-for-byte stable secrets; initializer does not overwrite.
- Concurrent Compose initialization: atomic exclusive creation; no duplicate or partially written files.
- Partial/inconsistent state: fail closed; never regenerate an existing AI-PM encryption key or silently mismatch a consumer token with the seed.
- File permissions/ownership and read-only consumer mounts.
- Secret values absent from stdout/stderr, logs, health output, error messages, test snapshots and generated artifacts.
- AI-PM key file is identical for `pm-api` and `ai-pm-worker`; a key change must be an explicit migration/rotation operation, not an initialization side effect.
- Service consumers read their owner-specific token file and can mint Service JWTs.
- Token Service signing-key persistence is unaffected by application DB reset.
- Disposable database reset tests must target an explicitly identified non-production database.

### SJA-04 relationship

This is deployment-foundation work, not the runtime automatic-rotation mechanism itself. It supplies the initial trust material for the rotator and consumers. Runtime rotation must later update the same managed secret-file/version interface through a separately authorized, auditable operation. Automatic rotation remains disabled by default until Phase E real-environment checks pass and the Owner separately authorizes activation.

### Authorization and execution boundary

The Owner's "go" authorizes continuing the design/implementation work toward this Compose bootstrap objective in reviewable changes. It does not authorize live secret access, live host access, production changes, database deletion outside a positively identified disposable test database, or automatic-rotation activation. This repository recheck changed no source code and performed no deployment.
