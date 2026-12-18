# DEV-TASK-078 — SJA-04 Bootstrap Credential Rotation Discovery & Audit

- Task ID: `DEV-TASK-078`
- Series label: `SJA-04` — Owner's service-JWT follow-up series SJA-01…SJA-07
- Goal: `DEV-GOAL-001` — LMMS shared-platform hardening
- Type: `DISCOVERY + ANALYSIS + DOCUMENTATION`
- Status: **In Progress — Phase B design candidate delivered; Owner decisions pending**
- Authorization: **Phase A read-only audit + Phase B design/documentation only** — Owner selected Option A (automatic rotation) and explicitly authorized continuation on 2026-12-18. No implementation, protocol change, credential operation or deployment is authorized.
- Last Updated: `2026-12-18`
- Owner: Idevance Owner / Project Control Session
- Implementation repository: `Idevance/infra`
- Documentation authority: `Idevance/dev-ai-om`
- Execution Links: Phase A source audit pinned to `Idevance/infra main@9289d3dae5a3fca2de4674c4a4985e920da37e10`; report: [SJA04 Phase A audit](../../../result/DEV-TASK-078/SJA04-PHASE-A-AUDIT-2026-12-18.md)
- Result Directory: `result/DEV-TASK-078/`
- Related records: [DEV-TASK-069 / SJA-02](DEV-TASK-069-sja-02-后台-服务-jwt-续期.md); [DEV-TASK-070 / SJA-03](DEV-TASK-070-sja-03-服务-jwt-401-一次性-恢复.md); [LMMS Project record](../项目/LMMS.md); [IVP-LMMS-TOKEN-001](../../../protocol/IVP-LMMS-TOKEN-001.md)
- Source baseline: `Idevance/infra` `main@9289d3dae5a3fca2de4674c4a4985e920da37e10` (SJA-03 Phase C squash merge); central docs baseline: `Idevance/dev-ai-om main@6fa605fbef979981a3ca117c281c4287ae266f66`

## 1. Objective

Establish an evidence-backed current-state baseline for SJA-04: how Bootstrap credentials are created, seeded, stored, administered/rotated, distributed to consumers, loaded by service processes, and used for Service-JWT minting; identify exactly why SJA-03 recovery cannot recover from a rejected Bootstrap credential; and record the decisions/unknowns that must be resolved before design.

This Task was initially registered for Phase A discovery. By subsequent Owner direction on 2026-12-18, it also tracks the authorized Phase B design candidate and the separately gated future rollout sequence. It still does not authorize implementation or credential operations.

## 2. Scope

- Read-only inspection of `Idevance/infra` at the pinned source baseline.
- Read the prior SJA-01/SJA-02/SJA-03 design and audit trail, relevant service instructions, and the central `IVP-LMMS-TOKEN-001` protocol inventory.
- Trace:
  - token generation, JSON seed file, digest-only database persistence, and startup seed semantics;
  - existing Bootstrap Token admin authorization, rotation API, grace-period behavior, one-time plaintext response, and audit;
  - in-repository consumers' configuration sources and process/cache lifetime;
  - SJA-02 renewal and SJA-03 exact-401 recovery interaction;
  - deployment examples and operator distribution/restart requirements;
  - known external consumers only where existing source/central records provide evidence; do not migrate them.
- Produce an audit report distinguishing verified facts, hypotheses, unknowns, constraints, and proposed design questions.
- Update the central Task register and LMMS project SJA series status to reflect verified SJA-03 completion and SJA-04 audit registration.

## 3. Non-goals

- Phase A made no SJA-04 design decision. Phase B produced a candidate design only; it is not an approved protocol or implementation specification.
- No implementation in the currently authorized phases.
- No source code, tests, OpenAPI, protocol, database schema, migration, or deployment configuration changes in `Idevance/infra`.
- No branch, PR, merge, release, tag, version bump, package publication, or deployment in the implementation repository.
- No live credential read, creation, rotation, revocation, distribution, secret-store access, production/shared environment operation, or restart.
- No external/per-tenant consumer migration (SJA-07).
- No assumption that an existing admin rotate endpoint constitutes automatic credential rotation.

## 4. Inputs and constraints

- SJA series order and scope are Owner-stated in [LMMS Project record](../项目/LMMS.md): SJA-01 → SJA-02 → SJA-03 → SJA-04 → SJA-05 → SJA-06 → SJA-07.
- SJA-02 explicitly deferred Bootstrap credential rotation to SJA-04; its OD-8 policy kept rejected bootstrap credentials as permanent authentication failures logged at `error` and retried on the background tick.
- SJA-03 Phase C is merged in infra commit `9289d3dae5a3fca2de4674c4a4985e920da37e10`; it conditionally invalidates the rejected Service JWT and re-mints through existing `get()` / SJA-01 singleflight. It does not replace `ServiceJwtConfig.bootstrap_token`.
- `IVP-LMMS-TOKEN-001` is the central Token Service protocol record. Any cross-process behavior change must be assessed against it; do not invent an undocumented credential-distribution protocol.
- `Idevance/infra/AGENTS.md` requires source-first inspection, design before code, low-concurrency-first implementation, and no secret material in logs or test output.
- Central cognition indexes and loading policy were read: KB, PC, ProjC; LMMS project record and the Token Service protocol were loaded. No published LMMS-specific PC/KB object or ProjC repository-module object was identified in those indexes; direct source evidence is therefore pinned here rather than represented as a published cognition object.

## 5. Deliverables

1. [SJA04 Phase A audit report](../../../result/DEV-TASK-078/SJA04-PHASE-A-AUDIT-2026-12-18.md), pinned to the exact infra and central documentation baselines.
2. [Result archive index](../../../result/DEV-TASK-078/README.md).
3. A concise list of unresolved design questions and stop conditions; no preferred implementation is pre-approved.

## 6. Verification baseline

- Source baseline: infra `main@9289d3dae5a3fca2de4674c4a4985e920da37e10`; central docs `main@6fa605fbef979981a3ca117c281c4287ae266f66`.
- Behavior baseline: opaque Bootstrap token is supplied to `ServiceJwtCache`; `POST /tokens/service-jwt` uses it as Bearer auth; exact 401 is classified as `AuthFailed`. SJA-03 recovery invalidates/re-mints the Service JWT but uses the same configured Bootstrap credential.
- Existing relevant test sources identified (not executed in this read-only audit): `services/token-service/tests/bootstrap_digest_auth_test.rs`, `bootstrap_token_admin_test.rs`, `bootstrap_v008_concurrency_test.rs`, `bootstrap_fresh_deploy_test.rs`, `service_jwt_test.rs`, `sja03_post_401_before_handler_test.rs`, and `libs/common-jwt/tests/service_jwt_test.rs`.
- Coverage matrix:
  - seed source / first boot / repeat boot no-overwrite: Applicable;
  - token digest persistence / lookup / grace-row authentication: Applicable;
  - rotate authorization / audit / one-time plaintext response: Applicable;
  - consumer startup configuration / runtime credential mutability: Applicable;
  - 401 → SJA-03 recovery → bootstrap mint result: Applicable;
  - live secret manager / deployment orchestration / external consumers: evidence-limited; mark Unknown unless a source proves the behavior;
  - runtime tests, CI, production behavior: N/A for this read-only audit; no commands or live operations are authorized.
- Exit criteria: every claimed behavior has a pinned source path/line or central record; facts are separated from inference; unresolved decisions and external consumer limits are explicit; no secret values are copied into the report.

## 7. Acceptance criteria

- [ ] A1 — Bootstrap credential lifecycle is traced from generation/seed through storage, rotation, consumer configuration and mint use.
- [ ] A2 — Existing rotation authorization, grace semantics, audit and one-time secret handling are evidenced.
- [ ] A3 — SJA-02/SJA-03 failure and recovery interaction is evidenced, including why current SJA-03 cannot recover a rejected Bootstrap credential.
- [ ] A4 — In-repository and externally evidenced consumers are enumerated with explicit coverage limits.
- [ ] A5 — Design questions, risks, unknowns and stop conditions are explicit; no design choice is silently made.
- [ ] A6 — Task and project indexes point to the correct SJA lifecycle state; Phase A report is accepted as the evidence baseline for the separately Owner-authorized Phase B design.

## 8. Dependencies and risks

- Dependencies: DEV-TASK-069 (SJA-02), DEV-TASK-070 (SJA-03), `IVP-LMMS-TOKEN-001`.
- Risks:
  - Existing rotate API returns a new secret once, while consumers currently receive their credential from deployment environment; secure propagation and process adoption are not established by the current source.
  - A grace period can preserve overlap but does not itself update a consumer's configured secret.
  - External consumers exist in seed/deployment examples, but their runtime integration is outside this repository and cannot be inferred from infra source alone.
  - The management API is separately fail-closed behind `TOKEN_SERVICE_BOOTSTRAP_TOKEN_ADMINS`; do not assume a consumer can self-rotate.
  - Any proposal requiring a new cross-process endpoint/protocol, secret manager integration, or deployment automation must stop for explicit protocol/design/authorization review.

## 9. Authorization boundary

- Phase A authorized actions: read-only source/document inspection of `Idevance/infra`; read central docs; create/update the Phase A Task record, audit report, result index and LMMS project/task indexes in `Idevance/dev-ai-om`.
- Phase B authorized actions (Owner selected Option A and explicitly authorized continuation on 2026-12-18): source/document analysis, authority and threat-model comparison, protocol-impact assessment, candidate design, and central design/task documentation.
- Prohibited actions: any write to `Idevance/infra`; implementation branches/PRs there; protocol/OpenAPI/schema changes; new endpoint/grant/identity; secret-manager integration; live secret/credential operations; production/shared environment access; deployment/restart; merge/release/tag/publication; starting SJA-05…SJA-07.
- Phase B stop conditions: any required new wire/protocol contract, secret-distribution authority, privilege/grant, workload identity, secret-manager integration, external consumer migration, or unresolved authority boundary must be presented to the Owner before implementation. Phase C requires a separate explicit authorization.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-18 | Project Control Session | Registered SJA-04 Phase A and pinned the source baseline after SJA-03 merge | infra `main@9289d3dae5a3fca2de4674c4a4985e920da37e10`; central docs `main@6fa605fbef979981a3ca117c281c4287ae266f66` |

## 11. Status log

Append-only.

- 2026-12-18: Created as **In Progress / Authorized (Phase A only)**. Owner instruction “好继续” authorized the explicitly proposed read-only SJA-04 audit and central documentation; no implementation or credential operation is authorized.

## 12. Completion / closure

Do not mark **Completed** until the Owner accepts the final SJA-04 design and its required evidence. Phase B design is authorized by the Owner's 2026-12-18 instruction; Phase C implementation, PR merge, release and deployment require their own explicit gates.


## 13. Owner direction — Phase B objective (2026-12-18)

Owner selected **Option A: automatic Bootstrap credential rotation**.

Target outcome for the next design phase:
- Detect a rejected Bootstrap credential without relying on that rejected credential for recovery.
- Obtain a replacement through an independently authorized control-plane / credential authority.
- Adopt the replacement securely in the consumer process and resume Service-JWT mint/renewal.
- Define concurrency, idempotency, overlap/grace, revocation, audit, retry/backoff, and rollback behavior.
- Preserve fail-closed authorization; no consumer may gain self-rotation authority merely because its credential failed.

This is an objective selection, **not approval of a specific mechanism**. Phase B must compare feasible authority and distribution models, identify protocol/security boundary changes, and present explicit trade-offs. No endpoint, secret manager, watcher, control-plane identity, grant, or wire contract is pre-approved. The Owner subsequently authorized Phase B design on 2026-12-18; implementation remains separately gated.


## 14. Phase B authorization and delivery (2026-12-18)

Owner selected **Option A — automatic Bootstrap credential rotation** and explicitly authorized Phase B design work. The Phase A audit is accepted as the evidence baseline for this design phase; this does not approve a concrete mechanism.

- Design candidate: [SJA-04 Phase B — Automatic Bootstrap Credential Rotation Design Candidate](../../../result/DEV-TASK-078/SJA04-PHASE-B-AUTOMATIC-ROTATION-DESIGN-2026-12-18.md)
- Leading candidate: independent control-plane rotator + approved secret manager (M2), conditional on proving those platform capabilities.
- Critical blocker: the current one-time rotate API has no evidenced idempotent result contract; lost-response recovery must be designed before unattended automation.
- Current consumers proposed for initial scope: `iam-service` and `notification-service` only.
- Status: design candidate delivered; Owner decisions and platform capability evidence pending.

### Authorization boundary for Phase B

Authorized: source/document analysis, candidate-model comparison, threat/authority analysis, protocol-impact assessment, and central design/task documentation.

Not authorized: any `Idevance/infra` source/test/OpenAPI/schema/protocol change; new endpoint/grant/identity; secret-manager integration; live credential creation/rotation/revocation/distribution; production/shared environment access; deployment/restart; SJA-05/06/07 work; implementation, merge, release or publication.

### Execution log

- 2026-12-18: Owner selected automatic rotation (Option A) and authorized Phase B design.
- 2026-12-18: Phase B candidate drafted; no implementation or credential operation performed.


## 15. Owner-approved staged testing and test-server sequencing (2026-12-18)

The Owner agreed that **real-environment SJA-04 rotation verification may be deferred until after test-server deployment**, but this does not defer the automated tests that can and must run during implementation.

### Phase C — implementation tests required before CI/review completion

The implementation must include deterministic Mock/Fake-based automated tests; no real credentials, live Token Service, production service, or external secret manager is required for this test layer.

Required coverage includes:

- Rotation state machine and trigger classification: exact Bootstrap-mint 401 may trigger recovery; 403, 429, 5xx and transport failures must not trigger rotation.
- Concurrency: simultaneous requests for one owner converge on one durable rotation operation; duplicate operation IDs do not create additional rotations.
- Lost-response ambiguity: simulate Token Service committing a rotation while the response is lost; retry/restart must recover the same operation result rather than blindly rotating again.
- Partial publication: rotation succeeds but secret publication fails; reconciliation and fail-closed behavior are deterministic.
- Consumer adoption: a Fake secret provider/version source verifies the consumer switches to the new version, remints successfully, and does not continue using stale credentials.
- Rejected replacement: a newly published credential is rejected; automation stops/backs off and alerts without an unbounded rotation loop.
- Restart/reconciliation: controller and consumer restart at each relevant intermediate state without losing operation identity or exposing secret material.
- Overlap/retirement and break-glass paths, according to the approved policy.

**Idempotency evidence rule:** an in-memory Mock that always returns success is insufficient. Use a stateful Fake Token Service that records operation IDs, operation state, rotation count and credential versions, and injects response loss/restarts/concurrency. Where idempotency depends on database transactions or durable persistence, add an integration test against an ephemeral test database; do not claim persistence guarantees from an in-memory Fake alone.

These tests are part of Phase C acceptance and required CI. They must actually execute and pass; no test may be reported as passed merely because it is specified or mocked.

### Phase D — test-server deployment, automatic rotation disabled

- Implementation code review and required CI must pass first.
- Deploy to the test server with automatic rotation disabled by default / fail-closed.
- Verify basic startup/health, configuration loading, and disabled-by-default behavior.
- Use test-only identities and credentials. No production credentials or production deployment.

### Phase E — deferred real-environment integration verification

The following checks may be deferred until after Phase D, but are mandatory before enabling automatic rotation:

- Real control-plane/workload identity authentication and owner-scoped authorization.
- Real secret-manager permissions, version publication, isolation, audit and delivery.
- Real Token Service rotation integration and durable idempotent operation-result behavior.
- Actual consumer process adoption/reload of the published credential and successful Service-JWT mint using the replacement.
- Operational reconciliation, alerting and break-glass recovery in the test environment.

Mock/Fake tests cannot prove the real identity provider, secret-manager IAM, deployment wiring, or actual process-level delivery/reload. Those remain explicit Phase E evidence items. Phase E items must be recorded as **NOT RUN / DEFERRED** until executed; never infer success from Phase C mocks.

### Phase F — separately approved test-server activation

Automatic rotation may be enabled on the test server only after Phase C CI and Phase E real-environment verification pass, and the Owner separately approves activation. Deployment alone is not permission to rotate credentials.

Production deployment and production activation each require separate authorization.

Updated sequence: Phase C implementation + Mock/Fake and ephemeral-database tests + review/CI → Phase D test-server deployment with rotation disabled → Phase E real-environment integration verification → Phase F test-server activation after passing evidence and explicit approval. This sequencing decision does not authorize Phase C implementation, Phase D deployment, credential rotation, activation, or production rollout by itself.


## 16. Phase B platform-capability and protocol recheck (2026-12-18)

A bounded read-only recheck was performed against the current implementation baseline and central protocol record before proposing any Phase C mechanism.

### Directly verified

- `Idevance/infra main` remains pinned at `9289d3dae5a3fca2de4674c4a4985e920da37e10`.
- The current Token Service OpenAPI contract at that baseline exposes `POST /admin/bootstrap-tokens/{owner}/rotate` with Bearer authentication, optional `grace_period_sec`, and no request body or declared idempotency/operation identifier. It returns the new plaintext credential once. The route documents 401 for missing/invalid Service JWT and 403 when the caller is not in `TOKEN_SERVICE_BOOTSTRAP_TOKEN_ADMINS`. OpenAPI blob SHA: `21286299cef15e57bdaf72b41456c2c5b5cb0aec`.
- The central `IVP-LMMS-TOKEN-001` record remains an existing OpenAPI contract with central behavior review pending; it inventories the rotate operation but does not define a durable operation-result/idempotency contract. Protocol blob SHA at `dev-ai-om main`: `097571fc85d04012e025d92ab29befd00de95c60`.
- The existing management route therefore does not, at the contract level, solve lost-response recovery. A blind retry remains unsafe unless the provider contract and durable operation semantics change.
- A targeted GitHub code-search recheck found no indexed matches for workload identity/SPIFFE, Vault/External Secrets/secret-manager adapters, operation-ID rotation, or runtime secret watch/reload in the searched Idevance repositories. However, the same search integration returned no results even for broad `bootstrap` and `secret` searches in `Idevance/infra`; this is a search-index/coverage limitation, **not proof that those capabilities do not exist**.
- In the adjacent `Idevance/ai-pm` repository, indexed source/configuration references show `AI_PM_SECRET_KEY` supplied through environment configuration and used to derive an application encryption key. This does not establish a reusable platform Secret Manager or workload identity and must not be generalized to every deployment.

### Capability verdicts

| Capability | Current evidence verdict | Consequence |
|---|---|---|
| Independent control-plane/workload identity | **UNVERIFIED** | M2 authority cannot be approved or implemented yet. |
| Owner-scoped authorization for exactly the two target owners | **NOT ESTABLISHED** by the current rotate contract | Do not broaden the existing bootstrap-admin allowlist to consumers or unrelated principals. |
| Approved Secret Manager and delivery channel | **UNVERIFIED** | No secret publication or consumer adoption design can be treated as deployable. |
| Durable idempotent rotation result | **ABSENT from the current OpenAPI contract** | Provider contract/design change is required before unattended retry. |
| Consumer hot reload/adoption | **UNVERIFIED** in deployment/platform evidence | Environment-variable replacement alone is insufficient; real process adoption remains a gate. |

### Phase B disposition

M2 remains the leading **conditional candidate**, not an accepted or implementation-ready design. The current evidence is insufficient to close the independent identity, Secret Manager, or consumer delivery blockers. The existing M1 operator-driven break-glass path remains a safety fallback only; it does not satisfy the selected automatic-rotation objective.

A technically preferable idempotency candidate for further design is: an independently authorized controller generates a high-entropy replacement, writes it to a versioned secret destination, then asks Token Service to atomically activate its digest under a durable operation ID. This avoids requiring Token Service to retain/replay one-time plaintext after a lost response, but requires a new/changed provider contract and a proven secret destination. It is a proposal only, not an Owner-approved choice.

### Required evidence / Owner decisions before Phase C

1. Identify the actual test-server orchestrator/host and the independently authenticated control-plane principal (issuer, trust root, subject mapping, credential lifecycle).
2. Identify the approved Secret Manager, owner-scoped access policy, versioning, audit, delivery mechanism, and consumer reload mechanism.
3. Decide whether to introduce the controller-generated-secret + idempotent digest-activation contract or another explicitly specified durable operation-result design.
4. Approve the exact owner scope (`iam-service`, `notification-service`), grace duration, retry ceiling and cooldown.
5. Register/review any new cross-process contract under `IVP-LMMS-TOKEN-001` before implementation.

**Stop condition:** until these items have evidence and the Owner accepts the resulting design, Phase C remains blocked. This recheck changed documentation only; it did not access a live server, secret store, credential, or production environment and did not authorize implementation.


## 17. Test-server deployment capability audit (2026-12-18)

A bounded repository-only read-only audit was performed against the current Idevance/infra main@9289d3dae5a3fca2de4674c4a4985e920da37e10. No host, SSH session, GitLab variable value, secret store, credential, or running service was accessed.

### Repository evidence

- docs-site/runbooks/secret-rotation.md explicitly states that the platform currently has no automatic secret-rotation mechanism; Vault integration and rotation automation are listed as future roadmap items, not available capabilities. This runbook is marked draft / pending review.
- examples/docker-deploy-full is a Docker Compose deployment unit. Its .env.example carries owner-specific bootstrap-token placeholders, and docker-compose-services.yml injects IAM_DEV_BT / NOTIFICATION_DEV_BT into the respective consumers as SERVICE_BOOTSTRAP_TOKEN. The token-service seed JSON is mounted read-only. This proves the checked-in deployment example uses environment/startup configuration, not a demonstrated live secret watcher or hot-reload channel.
- config/token-service/README.md describes manual distribution of the one-time rotate response to consumer deployment configuration. It does not describe an automated Secret Manager publisher or process reload agent.
- .gitlab-ci.yml declares a staging endpoint/host default (STAGING_BASE_URL / STAGING_HOST) but its current workflow is gated by LMMS_CI_ENABLED=true, and the current stage list is cleanup / test / build / e2e / perf with no deploy stage/job. The separate deployment manual still describes an SSH deployment flow; therefore the checked-in deployment documentation and current pipeline are not fully aligned.
- The checked-in staging defaults identify an environment called staging, but the repository does not establish that this is the specific test server intended for SJA-04 Phase D. No live deployment identity, orchestrator state, secret-manager integration, or actual host configuration was verified.

### Capability verdict

| Capability | Audit result |
|---|---|
| Deployment topology | Docker Compose deployment examples are present; actual SJA-04 test-server topology is UNCONFIRMED. |
| Independent control-plane/workload identity | NOT EVIDENCED in the inspected deployment files; actual external identity provider remains UNVERIFIED. |
| Approved Secret Manager and owner-scoped policy | NOT EVIDENCED in the inspected deployment files; external service remains UNVERIFIED. |
| Consumer secret delivery | Example uses owner-specific environment variables plus a read-only seed file; no automatic publisher is evidenced. |
| Consumer hot reload/adoption | NOT EVIDENCED; current consumer environment configuration is startup-bound. |
| Automated deployment wiring | Pipeline currently has no deploy stage/job; deployment manual and pipeline references are inconsistent. |

These are repository-evidence findings only. “Not evidenced” must not be generalized into proof that an externally operated host or service does not exist.

### Stop condition / required Owner input

Before a host-specific audit can proceed, identify whether the intended SJA-04 test server is the repository's configured staging environment (STAGING_HOST / STAGING_BASE_URL) or a different host/topology. If it is different, provide only its environment name and the relevant non-secret deployment/configuration repository or path. Do not provide passwords, private keys, tokens, or secret values.

Disposition: M2 remains blocked. The repository examples alone do not provide an independent rotator identity, approved Secret Manager, automated secret delivery, or consumer hot-reload proof. No live host was accessed and no deployment or credential operation was performed.


## 18. Owner execution direction (2026-12-18)

Owner directed the work to continue through implementation and automated verification before deployment. The intended sequence is:

1. Complete the SJA-04 design decisions and implementation in reviewable PRs.
2. Run required Mock/Fake tests and persistent-state database integration tests in CI; remediate failures and obtain independent review.
3. Merge the completed SJA-04 changes to the main branch after checks/review are satisfied.
4. Deploy only after the relevant implementation has been merged; then conduct the real test-server integration/operational verification.
5. Keep automatic rotation disabled by default until the real-environment checks pass and activation is separately authorized.

Owner explicitly permits deleting and rebuilding historical data and databases because the system currently has no users. Scope interpretation: this is permission for disposable test/development databases and their test data where required for SJA-04 validation. It is not permission to delete production data, alter an unidentified live database, or perform a destructive operation before the target environment is positively identified and a concrete reset plan is reviewed.

This direction removes historical-data preservation as a design constraint for the test database. It does not remove the need for forward migrations, durable idempotency tests, or evidence that the test target is non-production.

**Still required before Phase C implementation can safely choose its trust root and delivery mechanism:** an explicit design decision for the independent rotator identity and where its own bootstrap credential is held. The current repository audit has not evidenced an external workload identity or approved Secret Manager. No such root credential or external service will be assumed to exist.


## 19. Owner direction — single-command Compose bootstrap (2026-12-18)

Owner approved the deployment UX objective: the normal first-start path should be a single `docker compose up -d` invocation. Operators should not need to copy a JSON template, manually generate Bootstrap Tokens, or separately generate `AI_PM_SECRET_KEY`.

A read-only source check against `Idevance/infra main@9289d3dae5a3fca2de4674c4a4985e920da37e10` and the current `Idevance/ai-pm` deployment sources found:

- `examples/docker-deploy-full/config/token-service/README.md` documents that Token Service can exclusively create a missing `service-bootstrap.json` with random secrets and Unix mode 0600.
- The same deployment's `start.sh` and `start.ps1` currently reject a missing seed file and require operators to copy the example and fill tokens manually. This preflight prevents the documented Token Service first-boot generation path from being used through the normal launcher.
- `examples/docker-deploy-full/.env.example` still requires `AI_PM_SECRET_KEY=__SET_BY_OPS__`; the launcher rejects the placeholder. AI-PM Compose passes the same key to `pm-api` and `ai-pm-worker`.
- AI-PM's current consumers read `AI_PM_SECRET_KEY` as environment configuration; no `AI_PM_SECRET_KEY_FILE` contract was evidenced in the inspected source.

### Design constraint

Compose interpolation is evaluated before containers start. A one-shot init container cannot create a host `.env` file early enough for the same `docker compose up -d` invocation to interpolate it. Therefore a genuine single-command design must use file-based secret delivery from a persistent, access-controlled volume and make every consumer read its own secret file (or an equivalent Docker secret interface). Merely adding a generator container while retaining host `.env` interpolation does not meet the requirement.

### Required target design

- A Compose-managed, one-shot bootstrap initializer runs before dependent services and creates only missing first-install secret material.
- It generates independent high-entropy Bootstrap Tokens for each owner, writes the Token Service seed JSON, and exposes only each consumer's own credential through a restricted file path.
- It generates one stable `AI_PM_SECRET_KEY` and makes the same value available by read-only file mount to `pm-api` and `ai-pm-worker`.
- Token Service signing-key persistence remains its existing independent lifecycle; it must not be regenerated because the application database is reset.
- Existing secret files are never overwritten on ordinary restart/recreate. Missing or inconsistent partial state must fail closed with a recovery instruction rather than silently replacing a possibly data-critical key.
- Consumers must gain explicit file-based configuration support (for example `SERVICE_BOOTSTRAP_TOKEN_FILE` and `AI_PM_SECRET_KEY_FILE`) or an equivalent secure file interface. File permissions, ownership, atomic creation, no-plaintext logs, and restart behavior require tests.
- Database credentials remain a separate lifecycle and are not silently coupled to application encryption keys or Bootstrap Token generation. Any database password auto-generation must be separately designed with all dependent connection-string consumers and reset/recovery behavior.

### Scope and authorization boundary

This direction authorizes design and implementation planning for the single-command Compose bootstrap as part of the SJA-04 deployment foundation. It does not authorize changing production secrets, connecting to a live host, deleting an unidentified database, or enabling automatic rotation. Any disposable test database reset must be positively identified as non-production first.

The implementation must be delivered in reviewable PRs, with first-boot/restart/no-overwrite/partial-state tests and secret-file permission tests. Normal deployment should ultimately be `docker compose up -d`; automatic Bootstrap rotation remains disabled by default and is a separate runtime capability.

### Evidence limitation

This was a repository-source inspection only. No secret values were read, no live environment was contacted, no database was deleted, and no source code or deployment was changed by this audit.
