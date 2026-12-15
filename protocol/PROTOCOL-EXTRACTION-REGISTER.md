# Idevance Protocol Extraction and Repository Adoption Register

- Date: 2026-12-15
- Status: **First-pass inventory and repository adoption completed; SEM ↔ Runner consumer implementation tasks defined; implementation/conformance remain open**
- Registry: [protocol/README.md](README.md)
- Catalog: [catalog/README.md](catalog/README.md)

## 1. Central protocol governance

- [x] Create central protocol directory and navigation.
- [x] Define detailed authoring standard.
- [x] Add reusable protocol specification template.
- [x] Create catalog of independent programs and communication boundaries.
- [x] Define status distinctions so inventory/draft does not imply Approved or Active.
- [x] Link central registry from five-track architecture and startup plan.

## 2. First-pass protocol records

| Protocol ID | Boundary | Record | First-pass status |
|---|---|---|---|
| IVP-AI-PM-HTTP-001 | AI-PM ↔ Frontend/MCP | [Record](IVP-AI-PM-HTTP-001.md) | [x] Existing route inventory; full route/schema extraction pending |
| IVP-SEM-PLATFORM-001 | AI-PM ↔ SEM | [Record](IVP-SEM-PLATFORM-001.md) | [x] Draft source reconciled; bilateral review pending |
| IVP-SEM-RUNNER-IDENTITY-001 | SEM ↔ Windows/Linux Runner | [Record](IVP-SEM-RUNNER-IDENTITY-001.md) | [x] Full behavioral contract extracted from SEM implementation (2026-12-15 survey); server Existing/Verified; Runner-client conformance pending |
| IVP-SEM-RUNNER-DATA-001 | SEM ↔ Windows/Linux Runner | [Record](IVP-SEM-RUNNER-DATA-001.md) | [x] HTTP long-poll contract; SEM server + D-1 delivery creation implemented/verified; Runner clients remain Proposed |
| IVP-MCP-AGENT-001 | External Agent ↔ MCP | [Record](IVP-MCP-AGENT-001.md) | [x] Proposed V1 catalog and gaps recorded |
| IVP-ARTIFACT-API-001 | Clients ↔ Artifact Service | [Record](IVP-ARTIFACT-API-001.md) | [x] OpenAPI operations and implementation gates recorded |
| IVP-LMMS-SERVICE-APIS-001 | Clients ↔ LMMS | [Record](IVP-LMMS-SERVICE-APIS-001.md) | [x] Service inventory recorded |
| IVP-LMMS-GATEWAY-001 | Clients ↔ API Gateway | [Record](IVP-LMMS-GATEWAY-001.md) | [x] Incomplete route schema explicitly recorded |
| IVP-LMMS-IAM-001 | Clients ↔ IAM | [Record](IVP-LMMS-IAM-001.md) | [x] Operation inventory recorded; field-level review pending |
| IVP-LMMS-TOKEN-001 | Clients ↔ Token Service | [Record](IVP-LMMS-TOKEN-001.md) | [x] Operation inventory recorded; field-level review pending |
| IVP-LMMS-FILE-001 | Clients ↔ File Service | [Record](IVP-LMMS-FILE-001.md) | [x] Operation inventory recorded; field-level review pending |
| IVP-LMMS-AUDIT-001 | Clients ↔ Audit Service | [Record](IVP-LMMS-AUDIT-001.md) | [x] Operation inventory recorded; field-level review pending |
| IVP-LMMS-NOTIFICATION-001 | Clients ↔ Notification Service | [Record](IVP-LMMS-NOTIFICATION-001.md) | [x] Operation inventory recorded; field-level review pending |

The checkmarks above mean a central record and first-pass source inventory exist. They do NOT mean the protocol is Approved, Active, or fully conformance-tested.

## 3. Repository adoption

- [x] Idevance/ai-pm — root AGENTS.md protocol-first rule and README registry link.
- [x] Idevance/sem — root AGENTS.md protocol-first rule and README registry link.
- [x] Idevance/window-runner — root AGENTS.md protocol-first rule and README registry link.
- [x] Idevance/linux-runner — root AGENTS.md protocol-first rule and README registry link.
- [x] Idevance/mcp — root AGENTS.md protocol-first rule and README registry link.
- [x] Idevance/artifact-service — created root AGENTS.md and linked registry from README.
- [x] Idevance/ai-pm-frontend — root AGENTS.md protocol-first rule and README registry link.
- [x] Idevance/infra — root AGENTS.md protocol-first rule and README registry link.
- [x] Idevance/dev-ai-om — root AGENTS.md protocol-first rule and README registry link.

All links were re-fetched from the current default branches and verified present.

## 4. Remaining work — do not mark complete prematurely

- [ ] AI-PM: enumerate every mounted REST route, request/response DTO, auth boundary, error code, pagination, idempotency and concurrency semantics; reconcile frontend generated contract package.
- [ ] SEM ↔ AI-PM: bilateral review of draft 0.2 against current implementation; verify exact OpenAPI/handler parity, signed callback contract and acceptance tests.
- [ ] SEM ↔ Runner: wire-freeze and consumer conformance gate — close remaining owner items DD-2/DD-3 (heartbeat/resource default freeze, revoke-session CLI shape), implement both Runner identity/data clients, and pass the shared conformance suite. D-1 delivery creation is implemented and merged to SEM main (PR #39); production rollout remains separate.
- [x] SEM D-1 design Task charter created: [SEM-D1-DELIVERY-CREATION-DESIGN-TASK-2026-12-15](SEM-D1-DELIVERY-CREATION-DESIGN-TASK-2026-12-15.md) — design/review only; implementation remains unauthorized.
- [x] SEM D-1 second-pass lifecycle review added to [SEM-D1-SOURCE-REVALIDATION-2026-12-15](SEM-D1-SOURCE-REVALIDATION-2026-12-15.md): runner_requirements shape, active Computer↔Runner constraints, claim predicates, release lock order, and the critical pre-claim binding_epoch/Platform event discrepancy. Architecture decision remains open pending owner decisions.
- [x] SEM D-1 architecture recommendation recorded: [SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING](SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING.md) — transactional outbox + asynchronous allocator; queued allocation is provisional; binding occurs only at Runner claim; capability matching deferred per Owner instruction. ADR remains Proposed, implementation not authorized.
- [x] SEM D-1 bounded implementation task completed: [SEM-D1-IMPLEMENTATION-TASK-001](SEM-D1-IMPLEMENTATION-TASK-001.md) — owner-authorized SEM-only implementation, migration 0009, transactional outbox allocator, epoch fencing, idempotency and integration tests; merged to `Idevance/sem` main on 2026-12-15 as squash commit `89cb8d0beff937d55977da7e83818dfdd466ee04`.
- [x] SEM D-1 independent technical review and post-merge verification completed: feature head `5225d9667a88589fa40eab9a06ffb3ab75a0fc88`; real production Runner poll/claim and signed Release concurrency tests cover Claim-first, Reconciliation-first and Release-first lock-winning orders; 212/212 workspace tests, Format, Clippy, push CI `49523934314`, PR CI `49523944722`, and protocol validation `49523944715` passed. PR [#39](https://github.com/Idevance/sem/pull/39) is merged. Progress log: [SEM-D1-IMPLEMENTATION-PROGRESS-2026-12-15](SEM-D1-IMPLEMENTATION-PROGRESS-2026-12-15.md).
- [x] SEM D-1 source-level production rollout readiness audit recorded: [SEM-D1-PRODUCTION-ROLLOUT-READINESS-AUDIT-2026-12-15](SEM-D1-PRODUCTION-ROLLOUT-READINESS-AUDIT-2026-12-15.md). Static migration/worker/runbook review complete; production sizing, lock rehearsal, deployment config, TLS ingress, monitoring and rollout authorization remain unchecked. No migration/deployment performed.
- [x] SEM D-1 cross-repository deployment/Runner readiness audit recorded: [SEM-D1-CROSS-REPOSITORY-DEPLOYMENT-AUDIT-2026-12-15](SEM-D1-CROSS-REPOSITORY-DEPLOYMENT-AUDIT-2026-12-15.md). Confirmed preview Compose leaves Runner channel at disabled default (allocator not spawned); Windows/Linux main lack SEM data-channel clients; production ingress/manifest not evidenced. Production rollout remains blocked.
- [ ] SEM D-1 production rollout remains separate: migration 0009 has not been applied to production and SEM/Runner deployment has not been authorized or performed. Capability and supervision-mode matching remain deferred.
- [x] SEM ↔ Runner transport decision: HTTP long-poll V1 ratified (owner Scheme A 2026-12-05); WSS is not V1. Windows stale WSS documentation correction is explicitly scoped in the Windows Runner task and remains unimplemented.
- [ ] Runner identity: resolve TLS/HTTPS implementation gate and approve the trusted ingress model before real enrollment is treated as active.
- [x] Windows Runner implementation task charter created and owner authorization received 2026-12-15: [SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001](SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001.md). Bounded non-production implementation is In Progress on `Idevance/window-runner` Draft PR #13; [progress report](SEM-RUNNER-WINDOWS-IMPLEMENTATION-PROGRESS-2026-12-15.md) records W0–W2 foundation, W3–W5 partial and all remaining blockers.
- [x] Linux Runner implementation task charter created: [SEM-RUNNER-LINUX-IMPLEMENTATION-TASK-001](SEM-RUNNER-LINUX-IMPLEMENTATION-TASK-001.md) — HTTP V1 identity + data client, root-owned protected store, durable journal, systemd/cgroup supervision and conformance; identity-only candidate branch explicitly requires re-review; Proposed only, no code authorization.
- [ ] Windows Runner implementation/conformance: In Progress, not complete; PR #13 remains Draft, CI and independent review pending, profile-specific DPAPI bootstrap consumer, automatic dispatch, process observation/release integration and shared/real SEM conformance still open.
- [ ] Linux Runner implementation/conformance: not started; Linux task remains Proposed and requires separate owner authorization and supported-host systemd/cgroup evidence.
- [ ] MCP: close upstream G-1..G-7 gaps, verify the actual server implementation and client interoperability, then promote only the implemented capabilities.
- [ ] Artifact Service: close delegated authorization P0 and File Service upload/finalize contract; verify every operation's actual implementation state.
- [ ] LMMS API Gateway: publish actual route mapping, authentication/tenant propagation, timeout/retry and error transformation contract.
- [ ] LMMS IAM/Token/File/Audit/Notification: extract complete request/response schemas, permissions, errors, tenant scope, idempotency and SDK conformance from each OpenAPI and implementation.
- [ ] Future KB/PC/ProjC/Requirement services: create independent protocol specifications only after service/repository ownership and service boundaries are approved. Current KB/PC/ProjC are still within AI-PM; Requirement is not yet a standalone API.

## 5. Change discipline

For every new or changed communication boundary:
1. update the owner-side machine-readable schema and central behavioral record together;
2. update this register and catalog;
3. identify all consumers and their supported version;
4. add provider and consumer contract tests;
5. verify the default branch content and exact commit;
6. keep Draft/Proposed status until the relevant owners approve it.
