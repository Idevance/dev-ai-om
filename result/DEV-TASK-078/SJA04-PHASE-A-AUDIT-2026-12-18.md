# SJA-04 Phase A — Bootstrap Credential Rotation 现状审计

- Task: [DEV-TASK-078](../../docs/开发/任务/DEV-TASK-078-sja-04-bootstrap-credential-rotation-audit.md)
- Date: 2026-12-18
- Audit type: read-only source / design / deployment-document inspection
- Implementation source: `Idevance/infra` `main@9289d3dae5a3fca2de4674c4a4985e920da37e10`
- Central documentation source: `Idevance/dev-ai-om` `main@6fa605fbef979981a3ca117c281c4287ae266f66`
- Result: **Phase A findings established; Phase B design decisions remain open**
- Execution limitation: no tests, build, CI, deployment, live environment, secret or credential operation was performed.

## 1. Executive summary

SJA-04 is not starting from zero: Token Service already has a privileged Bootstrap Token rotation API. The missing capability is the **consumer-side credential lifecycle**.

Current behavior is:

1. Token Service loads Bootstrap token plaintext from a seed JSON file at startup, stores only a SHA-256 digest in the database, and does not overwrite an existing owner's row on later startup.
2. An operator/admin can rotate an owner token through the existing management API. The new plaintext is returned once; an optional grace period keeps the previous token valid temporarily.
3. In-repository ServiceJwtCache consumers currently receive their Bootstrap token from process environment at startup. The value is copied into `ServiceJwtConfig.bootstrap_token` and reused for every subsequent Service-JWT mint.
4. SJA-03 handles a rejected **Service JWT** by invalidating it and minting another one. The mint still uses the same configured Bootstrap token. It cannot recover if that Bootstrap token itself has been rejected.
5. No inspected source establishes a secure automatic path that distributes a newly rotated Bootstrap token to a running consumer, updates its in-memory configuration, or persists it into a secret manager/deployment system.

Therefore, the existing admin rotate endpoint is an administrative primitive, **not an end-to-end automatic credential rotation workflow**.

## 2. Verified source facts

### 2.1 Token generation, seed and persistence

- `services/token-service/src/models/bootstrap_token.rs` defines `digest_token`; V008-era storage uses the versioned `sha256:<hex>` digest. Authentication hashes the supplied plaintext before lookup, with a compatibility fallback for pre-V008 plaintext rows.
- `seed_bootstrap_tokens()` resolves `SERVICE_BOOTSTRAP_FILE` (or the explicit development fallback) and delegates to `seed_pairs()`.
- `seed_pairs()` checks whether an owner already exists and skips it if present. It inserts only missing owners. Thus editing the JSON seed file does **not** rotate or overwrite an already-seeded owner's database credential.
- The seed design states that a missing configured file is generated with random secrets and restrictive file permissions; the deployment example mounts the file read-only into Token Service.
- Token Service startup invokes `seed_bootstrap_tokens()` before binding the listener, then ensures system grants.

Evidence:
- [bootstrap_token.rs — digest and lookup](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/services/token-service/src/models/bootstrap_token.rs#L86-L225)
- [bootstrap_token.rs — seed entry and insert-if-absent](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/services/token-service/src/models/bootstrap_token.rs#L471-L527)
- [token-service main — startup seed ordering](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/services/token-service/src/main.rs#L66-L90)
- [JSON seed design](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/docs/superpowers/specs/2026-11-29-service-bootstrap-json-seed-design.md)
- [Deployment seed-file instructions](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/examples/docker-deploy/config/token-service/README.md)

### 2.2 Existing administrative rotation

- Token Service exposes Bootstrap Token management routes. The service-to-service management surface requires a valid Service JWT with `aud=token-service` **and** the caller's `sub` to be listed in `TOKEN_SERVICE_BOOTSTRAP_TOKEN_ADMINS`. The allowlist is independent from the Service-JWT grant-admin allowlist and defaults to fail-closed when empty.
- The web management surface uses a separate user-JWT + permission-code path.
- `POST /admin/bootstrap-tokens/{owner}/rotate` (and the web management equivalent) rotates the selected owner row.
- `grace_period_sec=0` immediately invalidates the previous token and clears any previous grace row. A positive grace period moves the previous digest to an `{owner}#old` row with an expiry; the new credential becomes the active owner row.
- Rotation and success audit are committed in the same DB transaction. The audit records the action/owner, not the secret. The new plaintext is returned once in the API response; list/get operations do not return plaintext.

Evidence:
- [Bootstrap Token admin authorization and route semantics](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/services/token-service/src/routes/bootstrap_token_admin.rs#L1-L84)
- [Rotate operation and same-transaction audit](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/services/token-service/src/routes/bootstrap_token_admin.rs#L282-L340)
- [Rotate handler](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/services/token-service/src/routes/bootstrap_token_admin.rs#L618-L646)
- [rotate_tx grace / immediate-revocation behavior](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/services/token-service/src/models/bootstrap_token.rs#L777-L836)
- [Bootstrap admin deployment allowlist](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/services/token-service/AGENTS.md)

### 2.3 Consumer configuration is startup-bound

- `iam-service/src/main.rs` and `notification-service/src/main.rs` read `SERVICE_BOOTSTRAP_TOKEN` from process environment while constructing `ServiceJwtConfig`.
- The Docker deployment example maps `IAM_DEV_BT` and `NOTIFICATION_DEV_BT` into those consumer environment variables. Its documentation requires each value to match the corresponding owner entry in Token Service's seed JSON.
- `ServiceJwtConfig` stores `bootstrap_token: String`. `ServiceJwtCache::mint` uses that field as the Bearer credential on each `POST /tokens/service-jwt`.
- The inspected cache configuration has no credential reload/watch/provider method. Changing the deployment environment alone cannot change the value already held by a running process; a process/config reload mechanism would be needed.

Evidence:
- [IAM ServiceJwtConfig construction](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/services/iam-service/src/main.rs#L60-L90)
- [Notification ServiceJwtConfig construction](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/services/notification-service/src/main.rs#L70-L100)
- [ServiceJwtConfig and mint Bearer use](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/libs/common-jwt/src/service_jwt.rs#L11-L35)
- [Service-JWT mint request](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/libs/common-jwt/src/service_jwt.rs#L420-L446)
- [Deployment environment mapping](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/examples/docker-deploy/docker-compose-services.yml#L143-L220)
- [Deployment seed/consumer synchronization instructions](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/examples/docker-deploy/config/token-service/README.md)

### 2.4 SJA-02 and SJA-03 interaction

- SJA-02 runs background renewal and classifies an HTTP 401 from Token Service as `ServiceJwtError::AuthFailed("bootstrap rejected")`. Its accepted OD-8 policy logs this as an error and retries on the existing background tick; it deliberately deferred Bootstrap credential rotation to SJA-04.
- SJA-03 recovery conditionally invalidates the rejected cached Service JWT, then calls the existing `get()` path/singleflight to mint again. It does not mutate or replace `ServiceJwtConfig.bootstrap_token`.
- Consequently, if the Bootstrap credential is rejected, both background renewal and SJA-03 re-mint will continue using the same rejected Bootstrap credential. SJA-03 solves stale/rejected Service JWTs, not rejected Bootstrap secrets.

Evidence:
- [SJA-02 design — AuthFailed and SJA-04 deferral](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/docs/superpowers/specs/2026-12-18-service-jwt-background-renewal-design.md#L53-L69)
- [SJA-03 merged implementation — cache recovery primitive](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/libs/common-jwt/src/service_jwt.rs)
- [SJA-03 merge commit](https://github.com/Idevance/infra/commit/9289d3dae5a3fca2de4674c4a4985e920da37e10)

### 2.5 Consumer coverage limits

- The SJA-02 central audit and source wiring cover the two in-repository services holding the active background ServiceJwtCache integration: `iam-service` and `notification-service`.
- Deployment seed examples also include `ai-pm` and `artifact-service` owners. The current audit did not inspect those external repositories' live consumer configuration or runtime behavior. Their participation in any automated SJA-04 workflow is therefore **Unknown / not authorized here**; broader service migration remains SJA-07.
- No claim is made that the two in-repository consumers are the only Bootstrap Token consumers in the wider Idevance ecosystem.

Evidence:
- [DEV-TASK-069 SJA-02 audit/scope](../../docs/开发/任务/DEV-TASK-069-sja-02-后台-服务-jwt-续期.md)
- [Deployment seed example](https://github.com/Idevance/infra/blob/9289d3dae5a3fca2de4674c4a4985e920da37e10/examples/docker-deploy/config/token-service/service-bootstrap.json.example)

## 3. Key gap and security implication

**The current rotate endpoint cannot by itself provide self-recovery to a consumer whose own Bootstrap credential has been rejected.**

Reason: the service-to-service rotate management route itself requires a Service JWT for `aud=token-service` and a configured Bootstrap Token admin subject. A consumer whose only credential is the rejected Bootstrap token cannot mint that Service JWT. It therefore cannot use that same route to repair its own rejected Bootstrap credential. A separate already-authorized administrative identity, user-JWT management path, or explicitly designed out-of-band control plane would be required.

Even when an administrator rotates a token successfully, the current API only returns the new plaintext once. The existing deployment example expects operators to synchronize the seed JSON and consumer environment values; the source inspected here does not establish a live secret-distribution channel or hot-reload mechanism.

This is the central SJA-04 design problem. It is not yet a solution decision.

## 4. Decisions required before Phase B design can be accepted

1. **Rotation objective:** Is SJA-04 intended to provide a documented operator-driven recovery procedure (rotate → securely distribute → reload/restart), or automatic in-service credential rotation without operator intervention?
2. **Authority:** Which independent authority is permitted to rotate a Bootstrap credential when its owner can no longer authenticate—human user-JWT admin, a separate platform control identity, deployment/secret manager, or another approved authority?
3. **Secret source of truth:** After rotation, is the authoritative copy the Token Service DB digest plus an external secret manager, deployment secret, mounted file, or another system? The DB digest cannot recover plaintext.
4. **Consumer adoption:** How do running processes receive the new plaintext safely—restart from deployment secret, reloadable provider, file watch, or a new protocol? No option is preselected.
5. **Overlap and rollback:** What grace duration, old-token revocation rule, retry/backoff policy, and rollback behavior are required? Existing API supports a grace interval, but does not decide the operational policy.
6. **Scope:** Does SJA-04 cover only the two in-repository SJA-02 consumers, all Bootstrap Token owners, or selected owners? External consumers must not be silently included.
7. **Protocol boundary:** Can the solution remain within existing `IVP-LMMS-TOKEN-001` management operations and deployment conventions, or does it require a new cross-process secret-delivery protocol? If the latter, stop and register/review that protocol before implementation.
8. **Failure behavior:** What should happen after a persistent Bootstrap 401—alert and pause, operator action, or another bounded behavior? Repeated error logging alone is not a recovery policy.

## 5. Risks and stop conditions

- Never log, persist in audit, or include in test output any Bootstrap plaintext, Authorization header, JWT body, or secret-manager payload.
- Do not attempt to recover a rejected credential by authorizing the consumer to rotate its own token through the same rejected credential.
- Do not weaken the independent Bootstrap Token admin allowlist or reuse the Service-JWT grant-admin allowlist.
- Do not assume a seed-file edit changes an existing database credential.
- Do not implement a hot-reload watcher, secret manager adapter, new management endpoint, cross-service callback, or protocol extension before the Owner selects the authority and distribution model.
- Do not change JWT claims, grants, Service-JWT wire semantics or token TTL as part of a credential rotation design without a separate protocol decision.

## 6. Test baseline identified (not executed)

Existing source tests relevant to a later design include:

- `services/token-service/tests/bootstrap_digest_auth_test.rs`
- `services/token-service/tests/bootstrap_token_admin_test.rs`
- `services/token-service/tests/bootstrap_v008_concurrency_test.rs`
- `services/token-service/tests/bootstrap_fresh_deploy_test.rs`
- `services/token-service/tests/service_jwt_test.rs`
- `services/token-service/tests/sja03_post_401_before_handler_test.rs`
- `libs/common-jwt/tests/service_jwt_test.rs`

This Phase A report did not run these tests or CI. The later design must map new tests to the exact selected credential authority, propagation, adoption, grace, failure and rollback semantics.

## 7. Conclusion

Phase A confirms that the existing system has a secure-ish administrative rotation primitive (one-time plaintext response, digest storage, audit, optional grace) but lacks an evidenced end-to-end mechanism for distributing and adopting the replacement secret in running consumers.

**Recommendation for the next gate:** proceed to Phase B only after the Owner answers the rotation objective and authority questions (items 1–2 above). A design that skips these decisions risks building a self-rotation path that cannot authenticate after the very failure it is meant to recover from.

No implementation, protocol change, branch, PR, secret operation, deployment, release or merge was performed.
