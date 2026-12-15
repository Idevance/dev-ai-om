# SEM D-1 Cross-Repository Deployment and Runner Integration Audit — 2026-12-15

- Status: **Read-only cross-repository audit completed; production rollout remains blocked.**
- Scope: deployment evidence and bilateral Runner readiness across `Idevance/sem`, `Idevance/ai-pm`, `Idevance/infra`, `Idevance/window-runner`, and `Idevance/linux-runner`.
- Exact default-branch baselines inspected:
  - `Idevance/sem` `main`: `89cb8d0beff937d55977da7e83818dfdd466ee04`
  - `Idevance/window-runner` `main`: `ba4087c5413dbf1558c1add4a741f11dd2a999c0`
  - `Idevance/linux-runner` `main`: `30b7380d89ddc28bcdc37724c89c4e971e387490`
  - `Idevance/ai-pm` `master`: `b27d2cda2fd72e085a1566d9f07e651ef4ae3d88`
  - `Idevance/infra` `main`: `b8e726d774a7cec639ec7e706ba7ffe7e8686f97`
- No production host, cluster, database, secret store, DNS, certificate, or live service was accessed. No repository source/configuration was modified. This report does not authorize migration, deployment, or Runner enablement.

## 1. Executive conclusion

**D-1 is merged into SEM, but no end-to-end production dispatch path is deployable yet.**

There are two separate gaps:

1. **The preview Compose wiring does not enable the Runner channel or allocator.** The checked-in AI-PM Cognivance Compose slice sets up a local preview SEM server, but does not set `SEM_RUNNER_CHANNEL_MODE`; SEM defaults it to `disabled`, and the allocator worker is spawned only when the channel mode is not disabled. The service therefore does not start D-1 allocation under this configuration. This is a preview configuration finding, not proof about an undiscovered production deployment.
2. **Neither Runner main branch contains a SEM identity/data-channel client or daemon integration.** Windows main is the C# desktop supervisor without SEM client code. Linux main is a process-core/supervisor foundation; its plan explicitly pauses SEM identity integration and blocks dispatch integration. Linux has an identity client only on an unmerged feature branch; that is not a deployable mainline client and does not provide the data channel.

The existing Compose slice is explicitly a Cognivance internal-preview deployment, not a production deployment manifest. No authoritative production SEM deployment manifest was found in the inspected repositories/paths.

## 2. Deployment wiring findings

### 2.1 AI-PM Cognivance preview Compose

Inspected `Idevance/ai-pm/infrastructure/full-dev/docker-compose.cognivance.yml` and `docker-compose.ai-pm.yml`.

Observed:
- `sem-server` is built from a sibling checkout of `smark-sem`, exposed only on host loopback as `127.0.0.1:8088:8080`.
- `ai-pm-worker` connects to `http://sem-server:8080` on the shared Docker network and receives the Platform↔SEM signing key material.
- The SEM service environment shown does not set `SEM_RUNNER_CHANNEL_MODE`, `SEM_RUNNER_PUBLIC_AUTHORITY`, `SEM_RUNNER_TRUSTED_INGRESS_TOKEN`, `SEM_SERVICE_KEY_MUST_EXIST`, `SEM_MIGRATE_ON_START`, or `SEM_RUNTIME_ROLE_POLICY`.
- The compose comments identify this as an internal preview slice and refer to `.env.preview` key initialization.
- No Runner service is included in this Compose slice; no Runner client is configured.
- No TLS ingress/reverse-proxy service or Runner-facing public authority is wired in this slice.

Impact:
- With SEM's documented default `SEM_RUNNER_CHANNEL_MODE=disabled`, Runner endpoints remain disabled and D-1 allocator worker is not spawned.
- Loopback-only publication is suitable for local host access, but does not establish a production TLS ingress or Runner connectivity path.
- The preview compose must not be treated as the production rollout manifest or used as evidence that production secrets/roles/migration controls are correctly configured.

### 2.2 Infra and production ingress

Inspected `Idevance/infra` root and observability deployment configuration. The repository contains the shared infrastructure and observability stack, but the inspected tree/configuration does not establish a SEM-specific trusted TLS ingress, SEM canonical public authority, or Runner route. Observability Compose exposes Prometheus/Grafana/Jaeger/OTLP ports; it is not a SEM ingress configuration.

Disposition: production ingress remains **unverified**, not asserted absent from every possible external host configuration.

## 3. Runner bilateral readiness

### 3.1 Windows Runner

Main branch evidence:
- README describes the C#/.NET 10 + WPF desktop supervisor and says SEM enrollment/WSS integration is gated.
- `docs/architecture/SEM-INTEGRATION.md` is explicitly a draft mapping and contains stale WSS wording from 2026-12-03.
- The 2026-12-15 central transport decision explicitly identifies the Windows README/SEM-INTEGRATION WSS claims as stale: V1 is HTTP long-poll, not WSS.
- No SEM HTTP identity client, data-channel client, enrollment implementation, session/heartbeat/poll/receipt/observation implementation, or SEM daemon lifecycle integration is present on Windows main.

Mainline status: **not ready to enroll or receive D-1 deliveries**.

Required work:
- Correct stale WSS documentation to reference `IVP-SEM-RUNNER-IDENTITY-001` and `IVP-SEM-RUNNER-DATA-001` HTTP V1.
- Implement and test identity bootstrap, PoP/session, heartbeat/resource reporting, long-poll, durable receipt, observation and reconnect/reconciliation behavior.
- Wire secure local key persistence, service/desktop startup lifecycle, configuration and operational diagnostics.
- Pass shared protocol fixtures and bilateral SEM contract tests.

### 3.2 Linux Runner

Main branch evidence:
- README states process-core is not production-ready by itself.
- `plan.md` marks LNX-03 identity protocol client paused pending protocol review, LNX-06 dispatch integration blocked on a separate execution protocol, LNX-08 provider E2E not started, and LNX-09 failure injection/operations not started.
- The same plan states systemd `Delegate=yes` service-level acceptance and daemon deployment remain pending; no production cgroup containment is claimed.
- The identity client exists on `feat/linux-sem-identity-r2` at `7d90146a6a59dfe15725462db3d51c875b648891`, but is not on main. It is identity-only, not the full data-channel dispatch client.

Mainline status: **not ready to enroll, run as a production daemon, or receive D-1 deliveries**.

Required work:
- Review/rebase/merge identity client only after current central protocol contract and trust provisioning are accepted.
- Implement data-channel client lifecycle and durable local journal/receipt/observation.
- Complete systemd daemon + delegated cgroup service-level acceptance and startup reconciliation.
- Complete provider E2E, failure-injection and operations work before production dispatch.

## 4. Protocol and configuration alignment

- The central 2026-12-15 transport decision ratifies HTTP long-poll as the only V1 Runner data-channel transport; WSS is not V1.
- SEM source defaults Runner channel mode to `disabled`; `https` requires a trusted TLS ingress gate and does not provide in-process TLS termination.
- SEM service identity trust bootstrap and canonical authority configuration are prerequisites; do not expose `internal-http` on an untrusted network.
- D-1 allocator startup is coupled to Runner channel mode. A healthy SEM HTTP server with channel mode disabled can accept Platform executions while not running the allocator worker.
- D-1's claim-time binding semantics do not remove the need for the Runner data-channel client. No client means no poll/claim, receipt, or execution observations.

## 5. Rollout gates

| Gate | Status | Evidence needed |
|---|---|---|
| SEM D-1 implementation merged | Complete | SEM main merge `89cb8d0` |
| Production deployment manifest | Open | Owner-designated production Compose/Kubernetes/systemd deployment and exact image/config revisions |
| SEM runner channel configuration | Open | Explicit mode, canonical authority, trusted-ingress token injection and startup verification |
| TLS ingress | Open | Actual certificate/route/Host/token behavior tested; no plaintext untrusted path |
| Production role/migration split | Open | Migration owner job, runtime `sem_app`, restricted role policy, service-key persistence and startup verification |
| Windows identity + data client | Open | Mainline implementation and bilateral conformance |
| Linux identity + data client | Open | Mainline implementation, daemon/cgroup service acceptance and bilateral conformance |
| Outbox/allocator observability | Open | Backlog age, retry/dead-letter, worker liveness, reconciliation and alerting |
| Staging end-to-end | Open | Platform acceptance → outbox → allocator → Runner poll/claim → receipt/observation → release, with failure injection |
| Production DB migration rehearsal | Open | Production-like row counts, lock/WAL/replica measurements, backup/PITR and rollback plan |
| Production migration/deployment authorization | Not granted | Separate explicit owner authorization |

## 6. Recommended next work order

1. **Freeze the deployment target**: identify which host/topology is authoritative and produce the production deployment manifest. Do not infer production settings from the preview Compose file.
2. **Close Runner client gap**: prioritize the shared HTTP V1 protocol implementation in both Runner repos; Windows documentation must be corrected so it no longer promises WSS.
3. **Add SEM production runtime configuration**: explicit allocator-enabled mode, trust anchor persistence, canonical authority, trusted TLS ingress and separated migration/runtime roles.
4. **Add observability and staging E2E**: prove worker liveness and the full accept-to-Runner-to-observation lifecycle before production rollout planning.
5. Only after all evidence exists, conduct a production migration rehearsal and request separate migration/deployment authorization.

**Final disposition:** Cross-repository audit completed. D-1 code remains merged, but production rollout and real Runner dispatch are blocked. No production action was taken.
