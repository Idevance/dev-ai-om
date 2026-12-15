# SMARK-MCP Phase 2 Gateway Shell — Independent Implementation Review

**Date:** 2026-12-15  
**Repository:** `Idevance/mcp`  
**Reviewed branch:** `feat/phase-2-gateway-shell`  
**Pull request:** [#10 — feat: bootstrap Phase 2 Gateway Shell](https://github.com/Idevance/mcp/pull/10)  
**Review type:** Read-only source and contract review; no checkout/build/test execution  
**Disposition:** Bootstrap implementation verified; Phase 2 remains paused; not Harness-ready

## 1. Executive conclusion

The implementation branch is real and contains a valid initial Rust workspace and HTTP health shell. It is not merely documentation. However, the branch currently implements **only process startup, health/readiness HTTP endpoints, and isolated bounded-error data types**. It does not yet implement an MCP transport endpoint, MCP initialize/tools/list behavior, authentication, Host validation, capability discovery, AI-PM adapters, or agent-client interoperability.

The presence of `rmcp = 3.8.0` with the Streamable HTTP feature in Cargo.toml is a dependency declaration, not evidence that the transport is wired or running. The server source imports Axum and serves only `/healthz` and `/readyz`.

No P0 defect in an exposed business capability was identified because no business capability is exposed. The security controls are **not yet implemented**, so the correct result is not a security pass: Phase 2 security acceptance remains NOT MET / BLOCKED. This is consistent with the owner pause record.

## 2. Source baseline and branch topology

The GitHub compare of `main...feat/phase-2-gateway-shell` reports:

- `status=diverged`
- `ahead_by=19`
- `behind_by=5`
- merge base: `4343c87d5008f749d8bb6e38d16f67862f226a40`
- current main comparison base: `a3ef42460b5b179008b4232148fcbc26681ab0d7`

The compare lists 16 changed paths, including the Rust workspace, CI, server shell, and pause record. The pause record's original snapshot (16 ahead / 0 behind on 2026-12-07) is historical; the current branch has since diverged. This does not authorize a merge/rebase. The pause record itself requires a fresh comparison when Phase 2 is explicitly resumed.

PR #10 is open and Draft. No branch movement, merge, PR state change, or code edit was made during this review.

## 3. Verified implementation inventory

| Area | Verified implementation | Review result |
|---|---|---|
| Workspace | Cargo workspace with `protocol`, `contracts`, `app`, `server` | Present |
| Toolchain | Rust 2024 / rust-version 1.85; `rust-toolchain.toml` present | Present |
| HTTP shell | Axum listener; configurable `SMARK_MCP_BIND`; graceful Ctrl-C shutdown | Present |
| Health | `GET /healthz` returns `{status: "ok"}` | Present |
| Readiness | `GET /readyz` returns `{status: "ready"}` unconditionally | Bootstrap-only; no dependency checks yet |
| MCP SDK | rmcp pinned to 3.8.0 with server/macros/Streamable HTTP features | Dependency only; not wired |
| Error model | Bounded `ErrorCode` and two-field `ErrorEnvelope`, gateway-owned static messages | Type + unit tests only; not connected to HTTP/MCP handlers |
| Contracts | Crate exists with policy comments, no DTOs yet | Empty scaffold |
| App layer | Crate exists with architecture comments, no ports/use cases | Empty scaffold |
| CI | GitHub Actions runs fmt, clippy with warnings denied, and workspace tests | Workflow present; this review did not independently execute it |
| Tests in inspected source | Two health/readiness status tests; two bounded-error serialization tests | No MCP/auth/Host/body/capability/client tests |

## 4. Findings

### F-IMPL-01 — No MCP transport endpoint is implemented

**Severity:** P1 — Phase 2 acceptance blocker  
**Evidence:** `crates/server/src/main.rs` registers only `/healthz` and `/readyz`. No rmcp service/router/handler is instantiated.  
**Impact:** OpenCode/Codex cannot initialize against this server or list/call tools. Cargo feature activation alone does not provide a working MCP endpoint.  
**Required before Phase 2 acceptance:** implement stateless Streamable HTTP JSON transport and prove initialize, tools/list, protocol errors, and cancellation/timeout behavior against supported clients.

### F-IMPL-02 — Authentication and P2 pass-through are absent

**Severity:** P1 — Security acceptance blocker  
**Evidence:** no auth middleware, bearer parser, request principal, or upstream HTTP client exists in the inspected server/app/contracts crates.  
**Impact:** the approved threat model's every-protected-request authentication rule and per-request credential pass-through are not implemented. No protected business tool may be exposed before this gate passes.  
**Required:** enforce exactly one syntactically valid Bearer credential before JSON/MCP parsing on protected routes; forward the exact caller credential only to the fixed HTTPS AI-PM origin; never log or persist it; fail closed.

### F-IMPL-03 — Host/authority trust boundary is absent

**Severity:** P1 — Security acceptance blocker  
**Evidence:** no configured ingress mode, non-empty public-authority allow-list, trusted-proxy peer check, canonical authority parser, or duplicate/conflicting Host rejection exists in the server shell.  
**Impact:** the threat model's DNS-rebinding/Host validation protections are not implemented.  
**Required:** implement the single configured ingress mode and exact normalized authority checks before MCP/JSON dispatch, with hostile-input negative tests. Do not infer trust from forwarding headers.

### F-IMPL-04 — Body and protocol resource limits are absent

**Severity:** P1 — Security/availability acceptance blocker  
**Evidence:** the Axum router has no body-limit layer, streaming cap, request timeout, header limits, JSON depth/token limits, or in-flight concurrency guard.  
**Impact:** the threat model's 256 KiB request cap and bounded admission requirements are not enforced.  
**Required:** enforce declared and streamed body caps, timeouts, bounded concurrency, protocol JSON limits, and negative tests before dispatch.

### F-IMPL-05 — Capability registry and `smark://capabilities` are absent

**Severity:** P1 — Protocol acceptance blocker  
**Evidence:** no registry, resource, tools, prompts, or capability route exists.  
**Impact:** agents cannot discover the gateway contract; the required F-5 stub route is not satisfied.  
**Required:** add the versioned registry/resource and acceptance tests without exposing unapproved business capabilities.

### F-IMPL-06 — Bounded error envelope is not integrated

**Severity:** P2 — Cross-cutting acceptance gap  
**Evidence:** `ErrorEnvelope` has bounded static messages and unit tests, but no HTTP/MCP handler uses it.  
**Impact:** the current tests prove serialization of a type, not uniform errors across real HTTP/MCP paths; F-6 remains open.  
**Required:** route all protocol/auth/validation/upstream failures through the bounded gateway-owned mapping and assert no parser details, credentials, or payloads leak.

### F-IMPL-07 — App and upstream contracts are scaffolds only

**Severity:** P2 — Not yet a business-capability implementation  
**Evidence:** `contracts/src/lib.rs` and `app/src/lib.rs` contain module-level boundary comments only. No DTOs, ports, use cases, HTTP client, or AI-PM adapter exist.  
**Impact:** no Task read, claim, run-context, progress, result, knowledge, or project-context capability is currently executable.  
**Required:** keep Phase 3 business adapters blocked until AI-PM G-1/G-2 contracts and the relevant upstream API changes are delivered. Do not bridge to legacy AI-PM /mcp or access upstream databases.

### F-IMPL-08 — Readiness is intentionally unconditional at bootstrap

**Severity:** P3 — Operational follow-up  
**Evidence:** `readiness()` always returns `ready`; source comment explicitly defers dependency-aware readiness until the authenticated AI-PM adapter exists.  
**Impact:** acceptable for an isolated shell, but must change before deployment/readiness is used to assert upstream serviceability.  
**Required:** define readiness semantics at deployment gate; distinguish process liveness from dependency readiness and fail readiness when required dependencies/configuration are unavailable.

### F-IMPL-09 — Branch has diverged from current main

**Severity:** P2 — Resume prerequisite  
**Evidence:** current GitHub compare is 19 ahead / 5 behind with status `diverged`; pause record's 16/0 values are the 2026-12-07 snapshot.  
**Impact:** blindly continuing without a renewed comparison risks missing later mainline contract/security changes.  
**Required:** upon explicit Phase 2 resumption, review the five behind commits and resolve synchronization on the existing implementation branch, preserving its single-branch policy and without force-pushing or merging until the owner-approved plan is clear.

## 5. Security and contract gate matrix

| Gate | Required control | Current result |
|---|---|---|
| F-2 | Host/authority validation and hostile-input tests | NOT IMPLEMENTED |
| F-3 | Auth-before-JSON parsing and negative tests | NOT IMPLEMENTED |
| F-4 | Body-size/streaming limits | NOT IMPLEMENTED |
| F-5 | Capabilities stub route | NOT IMPLEMENTED |
| F-6 | Uniform bounded errors on actual HTTP/MCP paths | TYPE EXISTS ONLY; NOT INTEGRATED |
| MCP protocol | Stateless initialize/tools/list | NOT IMPLEMENTED |
| Real clients | OpenCode + Codex acceptance | NOT RUN / NOT POSSIBLE YET |
| AI-PM G-1/G-2 | Run lifecycle REST faces and pass-through acceptance | Upstream dependency; Phase 3 blocker |
| Agent credentials G-6 | Per-agent-install revocable credentials | Open; interactive human-credential V1 only, unattended rollout blocked |

## 6. Alignment with owner architecture

The branch's root `AGENTS.md` correctly preserves the boundaries:

- smark-mcp is an MCP gateway, not an Agent Runtime or scheduler.
- AI-PM remains authoritative for Task/Run lifecycle, approval, acceptance, and result archival.
- Tasks are multi-domain, not code-only.
- Delivery receipt is not business acceptance or knowledge publication.
- Contracts remain vendor-neutral.
- Credentials and protected context must not leak.

This is compatible with the SEM/Runner/Harness boundary: Runner only launches/supervises; Harness obtains Task/context and reports through idevance-mcp. No Runner integration is implemented here, which is correct for this repository.

## 7. Decision and next gate

**Review verdict: IMPLEMENTATION BASELINE VERIFIED; PHASE 2 ACCEPTANCE NOT MET; WORK REMAINS PAUSED.**

This is a source review, not a runtime security certification. No claim is made that the Rust workspace currently builds or that CI is green at the current branch head; CI configuration was inspected, but no workflow run was independently queried or executed in this review.

Next authorized work after the owner explicitly resumes Phase 2:
1. Reconcile the 5-commit mainline divergence on the existing branch under the single-branch rule.
2. Implement MCP transport and the security edge in the approved order.
3. Close F-2/F-3 with negative tests, then F-4/F-5/F-6 acceptance.
4. Run real OpenCode and Codex acceptance through the HTTPS edge.
5. Keep business adapters out of Phase 2; Phase 3 remains blocked on AI-PM G-1/G-2.

Until that explicit resume, do not change implementation code, issue credentials, deploy, or alter PR #10.

## 8. Evidence reviewed

- `README.md` on `feat/phase-2-gateway-shell`
- `AGENTS.md` on `feat/phase-2-gateway-shell`
- `Cargo.toml`, `crates/*/Cargo.toml`
- `crates/server/src/main.rs`
- `crates/protocol/src/lib.rs`
- `crates/contracts/src/lib.rs`
- `crates/app/src/lib.rs`
- `.github/workflows/ci.yml`
- `docs/implementation/PHASE-2-PAUSE-AND-BASELINE.md`
- `docs/architecture/smark-mcp-v1-open-decisions.md`
- `docs/implementation/smark-mcp-v1-implementation-roadmap.md`
- `docs/security/smark-mcp-remote-authz-threat-model-v1.md`
- GitHub compare `main...feat/phase-2-gateway-shell` (19 ahead / 5 behind)
- PR #10 state (open, Draft)
