# Idevance Protocol Registry

- Status: **Proposed repository-wide protocol governance baseline**
- Owner: Idevance architecture governance
- Last updated: 2026-12-15

## Purpose

This directory is the discoverable, canonical registry for communication contracts between independent Idevance repositories, services, processes, agents, runners and other independently deployed programs.

Every independently running program that communicates with another program must have its communication contract documented here before the integration is treated as implementation-ready. The protocol is not merely an endpoint list: it must be detailed enough for two teams to implement independently, test interoperability and diagnose production behavior without relying on undocumented assumptions or source-code archaeology.

## Detailed protocol records

- [CUT Protocol Baseline V1](CUT-PROTOCOL-BASELINE-V1.md) — AI-PM dispatch of immutable user-confirmed cognition-update work items to KB, PC and ProjC, including service-generated request UUIDs, durable ACKs, idempotent callbacks and service-initiated Tasks. KB does not add a second general human-confirmation gate; PC/ProjC retain their own protected domain decisions. Owner-confirmed behavioral baseline; transport bindings remain TBD.

- [IVP-AI-PM-HTTP-001](IVP-AI-PM-HTTP-001.md) — AI-PM backend HTTP API and frontend consumer inventory.
- [IVP-SEM-PLATFORM-001](IVP-SEM-PLATFORM-001.md) — AI-PM ↔ SEM execution message contract.
- [IVP-SEM-RUNNER-IDENTITY-001](IVP-SEM-RUNNER-IDENTITY-001.md) — Runner enrollment, proof-of-possession and key rotation; full behavioral contract from SEM implementation.
- [IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md) — Runner session/heartbeat/resource/delivery/observation channel; HTTP long-poll V1 (owner Scheme A ratified).
- [SEM-RUNNER-SURVEY-2026-12-15](SEM-RUNNER-SURVEY-2026-12-15.md) — three-repo current-state survey with exact-commit evidence.
- [SEM-RUNNER-TRANSPORT-DECISION-2026-12-15](SEM-RUNNER-TRANSPORT-DECISION-2026-12-15.md) — HTTP long-poll vs WSS decision record (ratifies owner Scheme A, 2026-12-05).
- [SEM-RUNNER-STATE-MACHINES](SEM-RUNNER-STATE-MACHINES.md) — identity/session/delivery/execution state machines and SEM ↔ AI-PM state mapping.
- [Execution Boundary: SEM, Runner, Harness and MCP](../docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md) — owner-confirmed taskId-only bootstrap; Runner launches/supervises, Harness retrieves Task through idevance-mcp; OpenCode is first target.
- [SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15](SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15.md) — read-only audit of standalone Idevance/mcp design status, legacy AI-PM /mcp Task/Run tools, taskId/project scope and Harness identity gaps.
- [SEM-RUNNER-ERROR-CODES](SEM-RUNNER-ERROR-CODES.md) — consolidated error-code table for both Runner channels.
- [SEM-RUNNER-CONFORMANCE-TESTS](SEM-RUNNER-CONFORMANCE-TESTS.md) — 32-scenario cross-platform conformance specification.
- [SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001](SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001.md) — Windows HTTP V1 identity/data client and Supervisor integration task; owner-authorized implementation in progress ([progress report](SEM-RUNNER-WINDOWS-IMPLEMENTATION-PROGRESS-2026-12-15.md)).
- [SEM-RUNNER-LINUX-IMPLEMENTATION-TASK-001](SEM-RUNNER-LINUX-IMPLEMENTATION-TASK-001.md) — Proposed Linux HTTP V1 identity/data client and systemd/cgroup integration task; implementation not authorized.
- [fixtures/runner-identity-samples.json](fixtures/runner-identity-samples.json) and [fixtures/runner-data-samples.json](fixtures/runner-data-samples.json) — shared shape-fixture message samples (signatures are placeholders, not vectors).
- [IVP-MCP-AGENT-001](IVP-MCP-AGENT-001.md) — external Agent ↔ MCP gateway capabilities and identity boundary.
- [IVP-ARTIFACT-API-001](IVP-ARTIFACT-API-001.md) — Artifact Service REST API and operation status.
- [IVP-LMMS-SERVICE-APIS-001](IVP-LMMS-SERVICE-APIS-001.md) — LMMS service API inventory.
- [IVP-LMMS-GATEWAY-001](IVP-LMMS-GATEWAY-001.md) — API Gateway public entrypoint; route contract incomplete.
- [IVP-LMMS-IAM-001](IVP-LMMS-IAM-001.md) — IAM API.
- [IVP-LMMS-TOKEN-001](IVP-LMMS-TOKEN-001.md) — Token Service API.
- [IVP-LMMS-FILE-001](IVP-LMMS-FILE-001.md) — File Service API.
- [IVP-LMMS-AUDIT-001](IVP-LMMS-AUDIT-001.md) — Audit Service API.
- [IVP-LMMS-NOTIFICATION-001](IVP-LMMS-NOTIFICATION-001.md) — Notification Service API.

## Progress tracking

- [Protocol Extraction and Repository Adoption Register](PROTOCOL-EXTRACTION-REGISTER.md) — checked inventory of protocol records, repository rule adoption and remaining field-level/conformance work.

## Navigation

- [Protocol authoring standard](PROTOCOL-AUTHORING-STANDARD.md) — mandatory content and lifecycle for every protocol.
- [Protocol specification template](PROTOCOL-TEMPLATE.md) — copy for each new protocol.
- [Protocol catalog](catalog/README.md) — systems, communication relationships, canonical protocol documents and status.

## Mandatory rules

1. All cross-program communication contracts are registered in this directory.
2. Each protocol has a stable identifier, owner, status, version and compatibility policy.
3. A protocol document defines both sides of the interaction: producer/client and consumer/server.
4. HTTP, RPC, message-bus, webhook, filesystem handoff, process invocation, MCP/tool calls and streaming interfaces all count as communication protocols when they cross an independently maintained or independently running boundary.
5. No implementation may invent undocumented fields, state transitions, retry behavior, identity semantics or error handling.
6. A code change that changes externally observable communication behavior must update the protocol document in the same change set or explicitly demonstrate that the protocol remains unchanged.
7. Each participating repository must link to this registry from its own `AGENTS.md` and repository README.
8. Each protocol must include executable or reproducible conformance examples/tests appropriate to its transport.
9. Draft/TBD protocols are visible planning records, not permission to implement against guessed semantics.
10. The protocol owner controls the contract. Consumers may propose changes but cannot silently redefine producer-owned semantics.

## What belongs here

- Service-to-service APIs.
- Event/message schemas and delivery semantics.
- SEM ↔ Runner contracts.
- AI-PM/application ↔ KB, PC and ProjC contracts.
- Requirement ↔ orchestration/execution contracts.
- MCP server/client and tool invocation contracts when independently versioned.
- Agent-to-agent or program-to-program handoff contracts.
- Shared identity, correlation, tracing, error and versioning conventions.

Internal function calls inside one process and one repository do not need a standalone protocol document unless they are deliberately exposed as a stable extension/plugin boundary.

## Change rule

Protocol changes are contract changes. Every change must identify compatibility impact, rollout order, consumer migration, deprecation window and rollback behavior. Breaking changes require an explicit new major protocol version or a separately approved migration strategy.
