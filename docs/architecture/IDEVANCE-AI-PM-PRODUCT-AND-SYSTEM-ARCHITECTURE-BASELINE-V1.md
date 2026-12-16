# Idevance Product and System Architecture Baseline — AI-PM Migration V1

- Status: **Consolidated migration baseline; source decisions retain their original approval status**
- Date: 2026-12-16
- Scope: AI-PM product structure, human/Agent collaboration, Task planning/execution architecture and cross-system responsibility boundaries.
- Source repository: `Idevance/ai-pm`
- Source baseline: `master@a439adda81641dc140eee01c7d8e6cc9c559676e` (2026-12-15T16:17:28Z; includes the central-authority AGENTS.md alignment)
- Governing policy: [Documentation Authority and Migration Policy](../governance/DOCUMENTATION-AUTHORITY-AND-MIGRATION-POLICY.md)
- Related central records: [Execution Boundary: SEM, Runner, Harness and MCP](../cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md); [DEV-DECISION-008 — Multi-Task Parallel Execution](../dev/decisions/DEV-DECISION-008-multi-task-parallel-execution.md); [Repository / Task Workspace Lifecycle Design V1](../designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md)

## 1. Migration scope and provenance

This document rewrites the reusable project-level architecture content from the following AI-PM source documents. It is not a blind copy and does not claim that all details from those documents have been migrated.

| Source document | Source blob SHA | Original status / date | Migration treatment |
|---|---|---|---|
| `docs/architecture/smark-pm-architecture-decisions/00-design-principles.md` | `722a01fe5fa50ca1f6b4f11116ace6595289f297` | Confirmed baseline, 2026-11-20 | Core principles and Product/Project boundary rewritten below |
| `docs/architecture/smark-pm-architecture-decisions/PA-06-agent-human-collaboration.md` | `96ff01c612ac07b11413cebd4fd9b9b0ba0b7545` | Confirmed PA-06-01…06, 2026-11-20 | Human/Agent authority boundary rewritten and reconciled with DR-C2 |
| `docs/architecture/ai-pm-five-stage-business-architecture-v1.md` | `46548f8205aa6803423b5788566510c0dd625437` | User-approved V1.0 baseline, 2026-11-08 | S01–S05 structure rewritten |
| `docs/architecture/smark-pm-architecture-decisions/PA-07-task-execution-orchestration-cross-product-collaboration-v1.0.md` | `69058359e8fbadb0040cb1f4eae7114cf70f777a` | Formal architecture baseline, 2026-11-20 | Core Task orchestration, dependency and cross-Product principles summarized; detailed sections remain under review |
| `docs/architecture/smark-pm-architecture-decisions/PA-07-agent-team-and-execution-runtime-v1.0.md` | `c5f67232465e464cec5c504231bed27ef63f97d6` | PA-07 runtime baseline supplement, 2026-11-21 | Logical AI-PM / specialist Agent / Runner / Harness separation summarized and reconciled with central execution boundary |
| `docs/architecture/ai-pm-architecture-principles.md` | `57e46b5f1a32b12ec6cc415fe4d2464e49b5319d` | V2 AI-led architecture principles; 1,847 lines | Not migrated wholesale; historical/proposal content contains trust-model statements that require reconciliation with current Owner decisions and current code |
| `docs/architecture/ai-pm-hybrid-workspace-design.md` | `3c341a69ba9e873d3759771b823d1147dc3bc798` | Hybrid workspace design; 818 lines | Not migrated wholesale; overlaps UI baseline and contains older approval/runtime assumptions |
| `docs/architecture/ai-pm-multi-repo-model-v1.md` | `f122dea8b91ec0e0957754eaaece7141eb8fa5e9` | Multi-repository design | Detailed resource/worktree model deferred to central Workspace Lifecycle Design |
| `docs/architecture/ai-pm-mcp-executor-positioning-v1.md` | `d08555d9e7f3eda528bd7786472179c94b923fd0` | Executor/MCP positioning design | Superseded where it conflicts with the central TaskId-only execution boundary; detailed migration blocked pending full review |

The source HEAD above is the repository revision used for this migration review. The blob SHAs identify the exact files read. Historical source files remain in place and are not deleted.

## 2. Product and collaboration positioning

Idevance is designed to help small, closely collaborating software teams manage product and engineering work with shared context, explicit responsibility boundaries and traceable decisions. It should avoid heavyweight organizational ceremony where a simpler auditable mechanism is sufficient.

Core principles:

- Share context and reusable technical assets where possible; avoid maintaining competing copies of the same authoritative information.
- Separate product/business intent from project/engineering execution context.
- Let AI perform analysis, planning, coordination and execution within an explicitly authorized scope.
- Keep human decisions for business goals, formal requirements, major trade-offs, protected approvals and actions outside the granted authority.
- Route every authoritative state mutation through the owning domain's guarded command/API boundary; a UI action or model response is not itself authorization.
- Keep design intent, implementation facts, tests and acceptance evidence distinct.

## 3. Product and Project boundaries

**Product** is the business-goal and product-evolution boundary. It owns product vision, business requirements, business rules, product scope and product-level decisions.

**Project** is the engineering execution and shared technical-asset boundary. It owns engineering Tasks, technical context, architecture/design information, repository relationships and execution history.

Rules:

- A Product and a Project may have many-to-many associations.
- A Product–Project association expresses semantic collaboration/use; it is not by itself an access grant.
- Shared technical designs should not be copied into each Product merely because multiple Products use the same Project.
- Agent execution remains bound to an explicitly authorized Project context. Human collaboration visibility follows the current Team/Tenant access baseline, not an inference from Product membership.
- Product business authority and Project technical authority must not be collapsed into one undifferentiated object.

## 4. Human and AI authority boundary

The current rule is **AI autonomy within explicit authorization, with default-deny permission evaluation and mandatory human approval for protected formal actions**.

### Human responsibilities

Humans retain authority over:

- Product goals, formal business intent and material scope changes.
- Formal Requirement approval and formal Requirement Revision confirmation.
- Formal Knowledge confirmation/publication and formal Decision approval where the domain contract marks the action protected.
- Major business trade-offs, external commitments, release/sign-off, permission expansion, destructive or otherwise irreversible high-impact actions.
- Final acceptance where the applicable Task/Delivery contract requires human acceptance.

### AI responsibilities

Within the approved goal, constraints and permissions, AI-PM may:

- Analyze requirements and project context.
- Propose designs, ADRs, plans, Tasks and dependencies.
- Organize specialist Agent capabilities and coordinate engineering work.
- Execute authorized technical work, validate evidence and submit results.
- Maintain progress and surface uncertainty, risks and requests for human decisions.

### Mandatory security rules

- Effective permission is the intersection of applicable Team, Project and Action policies; any explicit denial wins.
- No explicit policy decision means DENY.
- A protected action's `require_human_approval=true` requirement cannot be bypassed by `auto_accept`, retry, resume, alternative UI, or a lower-level policy.
- An AI Agent cannot approve its own Proposal or convert its own draft into a formal approved/published object.
- Accepting an AI suggestion into a non-formal Draft is distinct from formal approval/publication.
- Execution authorization is not formal business approval.
- UI state, prompt text, model confidence and Harness process exit are not authorization evidence.

This section is reconciled to the Owner-confirmed AI Collaboration Workspace DR-C2 record (source: `docs/ui/ai-collab/smark-pm-aic-95-decision-record-v1.md`, blob `9bec50f7d08398912b9f2373757d9b639682063f`). It takes precedence over older broad statements that imply formal Requirements or protected objects may be auto-approved.

## 5. Five-stage product/engineering lifecycle

The approved AI-PM business architecture is organized into five connected stages:

| Stage | Name | Responsibility | Main outputs |
|---|---|---|---|
| S01 | Project Initialization | Establish Project identity, goals, repository connections, technical context and initial operating setup | Project baseline, repository context, ProjC facts |
| S02 | Requirement Engineering | Collect, analyze, structure, trace and govern business/functional/non-functional requirements | Formal Requirements and approved revisions |
| S03 | Analysis, Design & Technical Decisions | Analyze requirements and code, create designs and ADRs, review and establish implementation baselines | Approved Design Revisions, ADRs and implementation baseline |
| S04 | Task Management & Planning | Decompose approved work, link Tasks to requirements/designs, manage dependencies, priorities and delivery criteria | Executable Task plan and dependency graph |
| S05 | AI Agent Execution | Dispatch external engineering Agents, coordinate execution, collect tests/commits/evidence, manage failures and review | Execution evidence, delivery submissions and acceptance outcomes |

The stages are connected by traceability and explicit handoff contracts. They are not five independent systems. S04 plans and governs work; S05 executes it. MCP is an interface for authorized business operations, not an execution runtime.

## 6. Task orchestration principles

The PA-07 baseline establishes one logical Project AI-PM as the coordinator for project work. Specialist Agent capabilities are invoked as needed; they do not create a second platform Task/Run lifecycle or a separate authority over the Project.

- Task is the durable business/work identity; Run/Attempt records a particular execution.
- Task dependencies are explicit and deterministically evaluated; the approved V1 dependency model uses AND prerequisites and a DAG, with cycle rejection.
- Run failure is not automatically Task failure. A failed execution may lead to recovery, retry, replanning or human intervention under the Task lifecycle.
- A Task's approved goal, constraints and acceptance criteria cannot be silently rewritten by a Harness.
- Cross-Product work must preserve each Product's business authority while allowing shared Project/technical assets where authorized.
- Orchestrator enforces recorded dependency and admission gates; it does not invent business intent or approve formal business changes.

Detailed PA-07 implementation schemas, endpoint contracts, event payloads and test matrices are not copied here; they require a separate source-by-source migration and code-evidence check.

## 7. Execution architecture boundary

The authoritative cross-system execution boundary is [Execution Boundary: SEM, Runner, Harness and MCP](../cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md). This section is a navigation-level summary:

- **AI-PM** owns Task identity, Task/business lifecycle, formal approvals, delivery acceptance and business completion.
- **SEM** owns infrastructure execution coordination, delivery/release coordination, resource reservations and infrastructure lifecycle facts. It is not a business Task authority.
- **Runner** launches the selected Harness and supervises local process/runtime facts. It is not the primary Task/Prompt content channel and does not participate in the business execution loop after bootstrap.
- **Harness** performs engineering work and retrieves Task content and authorized context itself through `idevance-mcp` using the TaskId bootstrap.
- **MCP** is the business-facing authenticated interface for Task/context reads and progress/result submission. TaskId is a selector, not authorization; MCP independently authenticates and authorizes every operation.

Do not revive older PA-07/Executor descriptions that make Runner the Task-content delivery or business orchestration path.

## 8. Workspace and same-Computer concurrency

Workspace lifecycle and concurrency are governed by:

- [Repository / Task Workspace Lifecycle Design V1](../designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md)
- [DEV-DECISION-008](../dev/decisions/DEV-DECISION-008-multi-task-parallel-execution.md)
- AI-PM's ADR-SEM-26 Owner reaffirmation (source blob `20aaed6eef687c85f33bf7abfbaeaf829afdbdbb` in `docs/architecture/server-execution-management/adr-sem-26-owner-reaffirmation-multi-run-2026-12-16.md`)

The current Owner direction supersedes the older one-active-execution-slot-per-Computer constraint:

- Multiple independent Task/Run executions may run concurrently on one Computer.
- Each Run Attempt has its own Workspace, per-repository Git Worktree and branch, Harness Session, process identity and durable execution journal.
- No two active executions may share a writable Workspace or Worktree.
- SEM performs resource-aware admission and atomic reservations before dispatch. Stale/unknown telemetry blocks new admissions only; it does not terminate active work.
- The default of one active execution instance per Task remains unchanged.
- Resource profile defaults, thresholds, fairness and reservation reconciliation must be calibrated before production enablement. No numeric threshold is invented by this document.

## 9. Design and implementation status

This is a migration of approved architecture direction, not an implementation report.

- The five-stage business architecture, PA-06 and PA-07 source documents carry the approval statuses stated in §1.
- The cross-system execution boundary and D2 concurrency direction are governed by the central documents linked above.
- AI-PM code, migrations, tests, CI and runtime evidence remain authoritative in the implementation repository and must be checked at an exact commit before making implementation claims.
- The legacy V2 architecture principles, hybrid workspace design, multi-repository design, executor positioning and detailed PA-07 implementation specifications remain in the migration register until individually reviewed. They must not be assumed fully migrated by this document.

## 10. Migration disposition

This document is a **partial migration** of the source architecture family. It consolidates only the project-level rules listed above. It does not silently supersede every section of the source PA-07 documents or every historical design. Detailed protocol, database, API, UI and implementation contracts remain separate migration items.

## 14. Cognition Update Task (CUT) — AI-PM responsibility boundary

The [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) is the canonical cross-domain contract for AI-PM cognition-update work items.

### 14.1 AI-PM owns the work-item lifecycle, not cognition facts

AI-PM creates and maintains CUT candidates from conversations, Task execution/completion/acceptance, human intervention, engineering discoveries and important technical/environment changes. The LLM helps formulate and review candidates, including user edits. Every CUT requires individual user confirmation; the LLM cannot confirm on the user's behalf.

A confirmed CUT is frozen and immutable. It is a one-time work item, not a mutable knowledge object. A later correction or new understanding requires a new CUT; consumed CUTs are not reopened or revised. Requirement confirmation and CUT confirmation are separate decisions. Requirement associations are optional and do not make CUT a child of Requirement.

AI-PM owns CUT identity/content, provenance, confirmation record, frozen payload/digest, dispatch tracking and per-service request correlation. AI-PM does **not** own the truth or maintenance of KB, PC or ProjC facts.

### 14.2 Fan-out to all three authorities

Every user-confirmed CUT is dispatched to KB, PC and ProjC. AI-PM and the LLM do not preselect target services or determine domain value. Each service independently decides whether the candidate belongs to its domain and whether to accept or discard it.

Each service generates its own request UUID. AI-PM submits the same frozen CUT payload to each service, records each independent request and tracks the service-generated UUID. Durable submission ACK means that the service has persisted the request and taken responsibility for it; it does not mean the CUT was accepted. Repeated submission with the same UUID and identical content is idempotent; changed content under the same UUID is rejected.

AI-PM tracks each service independently: `reserved`, `submitted`, then one terminal outcome (`accepted`, `discarded` or `failed`). There is no global CUT acceptance state, `processing` state, partial acceptance result, cross-service transaction or rollback. Long processing time is not failure.

### 14.3 Domain-owned persistence and callbacks

KB, PC and ProjC are independent authorities. Each owns its own Markdown/Git facts and performs its own processing, governance, commit and recovery. An `accepted` callback requires the owning service to have completed the Markdown update, committed it to authoritative Git, recorded the commit SHA/update locator and durably persisted the final result. A service sends the callback only after that persistence. Callback retries use the same UUID and identical result; AI-PM handles duplicate callbacks idempotently.

`discarded` is a normal completed domain decision and needs no Git commit. `failed` is terminal only after the service determines it cannot complete the request; temporary failures and restarts are recovered by the service. One service's result never changes or rolls back another service's result.

CUT confirmation does not bypass each domain's existing human approval/publication rules. The CUT protocol does not grant AI/service principals authority to perform protected human decisions.

### 14.4 Service-initiated follow-up Tasks

During CUT consumption, a cognition service may independently request an AI-PM Task for a separate issue. This does not determine or change the CUT outcome. The service supplies a stable source request ID; AI-PM deduplicates by `source + source_request_id` and returns the same Task ID for an identical retry.

Each cognition service maintains its own `todo.md` containing the AI-PM Task ID, source CUT ID where applicable, reason and completion tracking. This file is a service-owned work list, not a Task authority or mirror. AI-PM remains authoritative for Task identity and lifecycle. A lost response is recovered by repeating the same idempotent request; a lost `todo.md` can be rebuilt without creating duplicate Tasks.

### 14.5 Status and implementation boundary

The CUT protocol is a Proposed design baseline with Owner-confirmed behavioral decisions. It does not establish that reservation/submission/callback APIs, durable inbox/outbox delivery, service-generated UUID handling, Task creation idempotency or Git-canonical content migration are implemented. Existing domain implementation/storage deviations remain explicit migration dependencies. No runtime implementation is authorized by this documentation update.
