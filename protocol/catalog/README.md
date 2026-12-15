# Protocol Catalog

- Status: **Initial inventory; protocol details not yet ratified**
- Last updated: 2026-12-15 (SEM D-1 merged; Runner↔Harness Bootstrap Draft registered; opaque reference/delegated grant working amendment proposed)

This catalog makes communication relationships discoverable across repositories. A relationship listed here is not evidence that an API/event already exists or that its contract is approved.

## 1. Independent programs and expected communication surfaces

| Program / track | Domain responsibility | Expected communication with | Protocol status |
|---|---|---|---|
| KB | Knowledge Base | AI-PM/application, PC, ProjC, retrieval/context assembly consumers | To be inventoried; no wire contract assumed |
| PC | Product Cognition | AI-PM/application, ProjC relationship references, retrieval/context assembly consumers | To be inventoried; no wire contract assumed |
| ProjC | Project Cognition | AI-PM/application, PC relationship references, repository/code evidence producers | To be inventoried; no wire contract assumed |
| SEM | Execution orchestration/state | AI-PM/application, Runner, execution-result consumers | Existing implementation must be inspected before documenting exact contract |
| Runner | Process/execution worker | SEM, execution environment and artifact/evidence services | Existing implementation must be inspected before documenting exact contract |
| Requirement | Requirement lifecycle | AI-PM/application, planning/orchestration and possibly SEM | New V1 contract; design required |
| AI-PM/application | User-facing workflow and orchestration | All relevant domain services | Current integration paths must be inventoried; target contracts TBD |

## 2. Detailed protocol records

| Protocol ID | Boundary | Central detailed record | Current status |
|---|---|---|---|
| IVP-AI-PM-HTTP-001 | AI-PM backend ↔ Frontend/MCP consumers | [AI-PM HTTP API inventory](../IVP-AI-PM-HTTP-001.md) | Existing API; route-level extraction pending |
| IVP-SEM-PLATFORM-001 | AI-PM ↔ SEM | [Platform–SEM execution message protocol](../IVP-SEM-PLATFORM-001.md) | Draft; bilateral review pending |
| IVP-SEM-RUNNER-IDENTITY-001 | SEM ↔ Windows/Linux Runner | [Runner enrollment and identity](../IVP-SEM-RUNNER-IDENTITY-001.md) | Draft; SEM server implemented/verified (`949bbc8`); Runner clients pending; wire-freeze blocked by conformance + owner items |
| IVP-SEM-RUNNER-DATA-001 | SEM ↔ Windows/Linux Runner | [Runner data/execution channel](../IVP-SEM-RUNNER-DATA-001.md) | Draft; HTTP long-poll ratified; SEM endpoints and D-1 delivery creation implemented/verified on main; Windows/Linux Runner clients and bilateral conformance remain Proposed |
| SEM-D1-ADR-001 | SEM internal delivery allocation lifecycle | [D-1 async allocation / claim-time binding ADR](../SEM-D1-ADR-001-ASYNC-ALLOCATION-CLAIM-BINDING.md) | Proposed; transactional outbox; provisional epoch 1; claim-time binding; capability matching deferred |
| SEM-D1-IMPLEMENT-001 | SEM internal delivery allocation implementation | [D-1 implementation task](../SEM-D1-IMPLEMENTATION-TASK-001.md) | Completed and merged to `Idevance/sem` main (`89cb8d0`); production migration/deployment pending separate authorization |
| SEM-D1-ROLLOUT-AUDIT-001 | SEM D-1 production rollout readiness | [Source-level rollout readiness audit](../SEM-D1-PRODUCTION-ROLLOUT-READINESS-AUDIT-2026-12-15.md) | Source review recorded; rollout blocked pending production DB sizing/lock rehearsal, deployment configuration, TLS ingress, monitoring and explicit authorization |
| SEM-D1-CROSS-REPO-AUDIT-001 | SEM D-1 cross-repository deployment and Runner readiness | [Cross-repository deployment audit](../SEM-D1-CROSS-REPOSITORY-DEPLOYMENT-AUDIT-2026-12-15.md) | Read-only audit complete; preview Compose does not start allocator; Windows/Linux main lack SEM data-channel clients; production ingress/manifest and end-to-end staging remain open |
| SMARK-MCP-PHASE2-REVIEW-001 | SMARK-MCP Phase 2 Gateway Shell independent implementation review | [Independent review report](../SMARK-MCP-PHASE-2-GATEWAY-SHELL-INDEPENDENT-REVIEW-2026-12-15.md) | Source review complete: Rust bootstrap exists, MCP transport/auth/Host/body/capability gates are not implemented; current branch diverged 19 ahead / 5 behind; Phase 2 remains paused pending explicit owner resume |
| SEM-RUNNER-WINDOWS-IMPLEMENT-001 | SEM ↔ Windows Runner consumer implementation | [Windows Runner HTTP V1 implementation task](../SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001.md) | In progress on Draft PR #13; Runner launches/supervises only, Harness fetches Task through idevance-mcp. MCP audit includes `feat/phase-2-gateway-shell`: Rust bootstrap exists, but Streamable HTTP/auth/capability registry/business adapters remain incomplete; branch paused at Gateway Bootstrap with PR #10 open/Draft. Prior DPAPI PromptBody consumer path is superseded for business execution; [progress](../SEM-RUNNER-WINDOWS-IMPLEMENTATION-PROGRESS-2026-12-15.md) · [MCP capability audit](../SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15.md) |
| SEM-RUNNER-LINUX-IMPLEMENT-001 | SEM ↔ Linux Runner consumer implementation | [Linux Runner HTTP V1 implementation task](../SEM-RUNNER-LINUX-IMPLEMENTATION-TASK-001.md) | Proposed task charter; identity-only candidate re-review required; implementation not authorized |
| IVP-RUNNER-HARNESS-BOOTSTRAP-001 | Runner → Harness | [Runner/Harness Bootstrap and Session launch](../IVP-RUNNER-HARNESS-BOOTSTRAP-001.md) · [opaque reference + delegated grant amendment proposal](../IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL-2026-12-15.md) | Draft 0.1.0; fresh Session per execution; working direction replaces raw taskId with AI-PM opaque bootstrap_reference and per-execution Harness grant; provider-owner ratification pending |
| IVP-MCP-AGENT-001 | External Agent ↔ MCP Gateway | [MCP Agent protocol](../IVP-MCP-AGENT-001.md) · [Harness delegated-bootstrap amendment proposal](../IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL-2026-12-15.md) | Proposed V1; human pass-through and unattended Harness delegated-grant caller classes separated; provider-owner ratification and implementation gaps remain |
| IVP-ARTIFACT-API-001 | AI-PM/platform clients ↔ Artifact Service | [Artifact Service API](../IVP-ARTIFACT-API-001.md) | Approved OpenAPI; partial implementation/P0 gates |
| IVP-LMMS-SERVICE-APIS-001 | Idevance consumers ↔ LMMS services | [LMMS API inventory](../IVP-LMMS-SERVICE-APIS-001.md) | Existing OpenAPI inventory; child extraction pending |

### LMMS child protocol slots

| Protocol ID | Service | Source schema | Status |
|---|---|---|---|
| IVP-LMMS-GATEWAY-001 | API Gateway | [Central inventory](../IVP-LMMS-GATEWAY-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/api-gateway/openapi.yaml) | Route-level schema incomplete; inventory only |
| IVP-LMMS-IAM-001 | IAM Service | [Central protocol](../IVP-LMMS-IAM-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/iam-service/openapi.yaml) | Existing schema; operation inventory recorded; field review pending |
| IVP-LMMS-TOKEN-001 | Token Service | [Central protocol](../IVP-LMMS-TOKEN-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/token-service/openapi.yaml) | Existing schema; operation inventory recorded; field review pending |
| IVP-LMMS-FILE-001 | File Service | [Central protocol](../IVP-LMMS-FILE-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/file-service/openapi.yaml) | Existing schema; operation inventory recorded; field review pending |
| IVP-LMMS-AUDIT-001 | Audit Service | [Central protocol](../IVP-LMMS-AUDIT-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/audit-service/openapi.yaml) | Existing schema; operation inventory recorded; field review pending |
| IVP-LMMS-NOTIFICATION-001 | Notification Service | [Central protocol](../IVP-LMMS-NOTIFICATION-001.md) · [OpenAPI](https://github.com/Idevance/infra/blob/main/services/notification-service/openapi.yaml) | Existing schema; operation inventory recorded; field review pending |

## 3. Future domain-service protocol slots

The following are **future service-extraction slots**, not evidence of current independent service endpoints. KB, PC and ProjC are currently implemented within the AI-PM repository; their future separate services must receive new provider-owned API/event contracts before code is split. Requirement is a business domain being redesigned, not a confirmed independent service/API today.

| Future Protocol ID | Target boundary | Current fact | Status |
|---|---|---|---|
| IVP-KB-SERVICE-001 | AI-PM consumers ↔ future standalone KB service | KB currently resides within AI-PM; no separate KB repository/service verified | Future slot only |
| IVP-PC-SERVICE-001 | AI-PM consumers ↔ future standalone PC service | Product Cognition currently resides within AI-PM; no separate PC repository/service verified | Future slot only |
| IVP-PROJC-SERVICE-001 | AI-PM consumers ↔ future standalone ProjC service | Project Cognition currently resides within AI-PM; no separate ProjC repository/service verified | Future slot only |
| IVP-REQUIREMENT-SERVICE-001 | AI-PM consumers ↔ future Requirement service | Requirement V1 business design is not yet a separate service contract | Future slot only |

Do not implement these future slots until service boundaries, repository ownership and API/event contracts are separately approved.

## 4. Protocol ID allocation and future discovery

Do not create a broad umbrella protocol when distinct independently versioned interactions exist. Allocate one stable Protocol ID per communication boundary and lifecycle. The detailed records above are the current verified first-pass inventory.

For any newly discovered boundary:
1. identify provider, consumer(s), owner and repository/process boundary;
2. inspect current code and existing schemas before assigning a Protocol ID;
3. create a detailed central specification from the protocol template;
4. link provider-owned machine-readable schemas and conformance tests;
5. mark unknowns explicitly and retain Draft/Inventory status until reviewed.

Future standalone KB, PC, ProjC and Requirement services are tracked separately in §3. Do not treat those future slots as existing APIs. SEM Runner identity and data channel are separate contracts; do not merge them into one generic Runner protocol.

## 5. Protocol status meanings

- **Inventory slot**: expected communication boundary identified; exact existing implementation not yet verified.
- **Draft**: protocol shape being authored; not for implementation assumptions.
- **Proposed**: complete candidate awaiting owner/consumer review.
- **Approved**: contract approved, but implementation may not yet be active.
- **Active**: implemented and verified against the approved contract.
- **Deprecated**: replacement exists; old contract remains supported during its stated window.
- **Retired**: no supported consumers remain; historical specification retained.

## 6. Repository discovery requirement

Every participating repository must:
- Link this catalog from its root README and root `AGENTS.md`.
- State the Protocol IDs it implements or consumes.
- Keep local OpenAPI/protobuf/AsyncAPI/JSON Schema or generated client artifacts in the implementation repository, with a link back to the canonical behavioral specification.
- Update its local index when a protocol is added, changed, deprecated or retired.
