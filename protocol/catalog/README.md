# Protocol Catalog

- Status: **Initial inventory; protocol details not yet ratified**
- Last updated: 2026-12-15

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

## 2. Required protocol specifications

The following are registry slots. Create one detailed specification per independently versioned communication boundary. Do not combine unrelated lifecycles into one vague "platform API" document.

| Protocol ID (provisional) | Boundary | Contract to document | Status |
|---|---|---|---|
| IVP-APP-KB-001 | AI-PM ↔ KB | Knowledge document/revision commands and queries; publication result and evidence references | Draft slot; exact API TBD |
| IVP-APP-PC-001 | AI-PM ↔ PC | Product cognition object/proposal/revision commands and queries | Draft slot; exact API TBD |
| IVP-APP-PROJC-001 | AI-PM ↔ ProjC | Repository/module/evidence commands and queries | Draft slot; exact API TBD |
| IVP-SEM-RUNNER-001 | SEM ↔ Runner | Submit/claim/heartbeat/cancel/result/attempt evidence lifecycle | Draft slot; inspect current implementation before schema |
| IVP-APP-REQUIREMENT-001 | AI-PM ↔ Requirement | Requirement create/read/revise/state transition contract | Draft slot; V1 design required |
| IVP-PC-PROJC-001 | PC ↔ ProjC | Cross-domain Feature/Module relationship proposal and confirmation reference | Draft slot; single relationship owner must be specified |
| IVP-KB-CONTEXT-001 | KB ↔ context/retrieval consumers | Evidence and published-revision retrieval contract | Draft slot; distinguish KB authority from retrieval composition |

IDs are provisional registry identifiers until their individual specifications are created and approved. If source inspection shows multiple distinct contracts on one boundary, split them into separate protocol documents.

## 3. Protocol status meanings

- **Inventory slot**: expected communication boundary identified; exact existing implementation not yet verified.
- **Draft**: protocol shape being authored; not for implementation assumptions.
- **Proposed**: complete candidate awaiting owner/consumer review.
- **Approved**: contract approved, but implementation may not yet be active.
- **Active**: implemented and verified against the approved contract.
- **Deprecated**: replacement exists; old contract remains supported during its stated window.
- **Retired**: no supported consumers remain; historical specification retained.

## 4. Repository discovery requirement

Every participating repository must:
- Link this catalog from its root README and root `AGENTS.md`.
- State the Protocol IDs it implements or consumes.
- Keep local OpenAPI/protobuf/AsyncAPI/JSON Schema or generated client artifacts in the implementation repository, with a link back to the canonical behavioral specification.
- Update its local index when a protocol is added, changed, deprecated or retired.
