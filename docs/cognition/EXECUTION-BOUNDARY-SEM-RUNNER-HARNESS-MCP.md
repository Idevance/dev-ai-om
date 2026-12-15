# Idevance Execution Boundary: SEM, Runner, Harness and MCP

- Status: **Owner-confirmed architecture baseline**
- Confirmed: 2026-12-09
- Domains: KB (reusable architecture knowledge), PC (Idevance product semantics), ProjC (AI-PM project technical architecture)
- Scope: external execution and Task delivery path
- Related audit: [DEV-TASK-027 TaskRun / Delivery / SEM Terminal Consistency Audit](../capabilities/audits/DEV-TASK-027-TASKRUN-DELIVERY-SEM-TERMINAL-CONSISTENCY-AUDIT-2026-12-09.md)

## Confirmed responsibility chain

```text
AI-PM
  └─ creates Task and provides the execution context
       ↓
SEM
  └─ manages Runner and the SEM-side execution lifecycle
       ↓
Runner
  └─ starts and supervises the selected Harness process
       ↓
Harness
  └─ uses MCP to obtain Task/context and submit execution results
       ↓
MCP
  └─ provides the Task fetch / result submission boundary
     and decides whether a submitted result is accepted under
     the AI-PM delivery contract
       ↓
AI-PM delivery / Task / review records
  └─ persist accepted delivery facts and apply the business lifecycle
```

## Responsibility and authority

| Component | Owns / decides | Does not own |
|---|---|---|
| AI-PM | Task identity and business lifecycle; Delivery records; review and human acceptance; persistence of accepted business facts | Runner process supervision or Harness process startup |
| SEM | Runner management, dispatch/control and SEM execution lifecycle | Whether a Harness result satisfies the AI-PM Delivery contract or whether a Task is accepted |
| Runner | Target-side execution host; starts, supervises and reports the Harness process lifecycle | Task business status, Delivery acceptance or product review |
| Harness | Performs the requested work; obtains Task/context and submits results through MCP | Directly changing authoritative AI-PM Task/Delivery state outside the MCP contract |
| MCP | Task retrieval and result-submission interface; evaluates/decides whether a submitted result is accepted by the Delivery submission contract | Runner management, Harness process lifecycle or human review/acceptance |

MCP is therefore not merely a passive transport in this workflow: it is the business-facing decision boundary for accepting a Harness result submission. AI-PM remains the persistence and business-record authority after that decision. The exact implementation must preserve this distinction rather than moving Delivery success judgment into SEM.

## Three distinct completion facts

These events must not be conflated:

1. **Harness process exit:** Runner reports that the local Harness process ended. This is an execution/process fact; it does not prove a result was submitted.
2. **MCP accepted result submission:** MCP accepted the Harness result under the Delivery contract. This is the authoritative submission/Delivery acceptance fact for the execution handoff; it is not automatically human review approval.
3. **Review / human acceptance:** AI-PM review workflow and any required human decision determine whether the submitted work is accepted for the Task's business purpose.

A successful MCP submission must not be inferred from process exit alone. Conversely, a successful process exit is not required to be the only possible source of a valid result if MCP has received and accepted the required submission. The exact Run terminal-state mapping must follow the accepted MCP submission contract and must be explicit in AI-PM.

## State ownership and lifecycle expectations

- SEM owns the Runner-facing execution lifecycle. SEM status synchronization is evidence about dispatch/execution, not the authority for Delivery acceptance.
- Runner owns observation and supervision of the Harness process on the target machine.
- MCP owns the accept/reject decision for a submitted result according to the AI-PM Delivery contract.
- AI-PM persists the accepted Delivery facts, Task transitions, review state, audit and outbox consequences transactionally where the contract requires.
- Human review remains separate from MCP submission acceptance. `changes_requested` and final Task completion must follow the AI-PM review/business lifecycle.
- Cancellation, timeout, process failure, submission rejection and accepted submission are distinct outcomes and require explicit reconciliation paths.

## Domain placement: KB, PC and ProjC

- **KB:** this document is durable, reusable architecture knowledge. It records the responsibility chain, terminology and the distinction between process exit, accepted submission and human acceptance.
- **PC:** the product-level meaning is that Idevance separates project/business control, execution infrastructure and external work tools. SEM manages Runner; Runner starts Harness; MCP is the Task/result decision interface; AI-PM governs Delivery, review and acceptance.
- **ProjC:** the project-level technical fact is the concrete AI-PM integration chain and the ownership of each state transition/API boundary. Project-specific implementation evidence, exact API names, event behavior and source commit references belong in ProjC evidence/revisions.

These are linked representations with different authority, not three competing copies of one document. KB preserves the reusable explanation; PC expresses product semantics; ProjC records the implementation-specific technical reality. Changes to implementation must update ProjC evidence without silently changing the product contract.

## Implications for DEV-TASK-027

The previous DLV-SEM-01 label was too SEM-centric. The absence of a successful Delivery Run terminal writer remains a source-level observation to verify, but it must be investigated at the **MCP accepted-submission → AI-PM Delivery/Run persistence** boundary. SEM is not expected to decide Delivery success.

The DLV-SEM-02 question must also be reframed: determine which SEM-originated execution lifecycle facts belong in the AI-PM Run event ledger and which remain SEM/Runner telemetry. Do not require SEM to emit AI-PM business completion events merely because SEM status changes.

No source fix, migration, PR merge, release or deployment is authorized by this architecture record.

## Owner reaffirmation: TaskId-only Harness bootstrap (2026-12-15)

This section is an explicit owner reaffirmation and clarification of the execution boundary above. It is mandatory for all new design, implementation, review and conformance work.

**Runner is only a Harness launcher and local process supervisor. Runner is not the primary Prompt/Task delivery entry point and is not part of the business execution loop.**

The required flow is:

```text
AI-PM creates/authorizes Task and exposes it through idevance-mcp
        |
SEM dispatches infrastructure execution to Runner
        |
Runner validates local admission and launches the selected Harness
        |  minimal bootstrap: taskId + approved non-secret launch metadata
        v
Harness starts (first target: OpenCode CLI and desktop)
        |
Harness calls idevance-mcp with taskId
        |  retrieves Task + authorized context
        v
Harness performs the work and uses idevance-mcp for progress/results
        |
MCP / AI-PM own business-facing submission and Task/Delivery lifecycle
```

### Mandatory rules

1. **TaskId-only bootstrap:** Runner passes the `taskId` and only the minimum non-secret metadata required to launch/configure the selected Harness. It MUST NOT inject or forward the full Task, business Prompt, Task context, instructions, or result payload as the primary execution input.
2. **MCP is the Task access path:** Once launched, the Harness MUST retrieve the Task and authorized context itself through `idevance-mcp` using `taskId`. The Harness continues to use MCP for applicable progress reporting, tool capabilities and result submission.
3. **Runner exits the business workflow after launch:** Runner does not fetch Task details, interpret Task content, construct prompts, plan or reason, orchestrate tools, make business retry decisions, report business progress, or submit results. It only supervises the local Harness process and reports infrastructure/process facts to SEM.
4. **No hidden prompt relay:** Do not route the Task body through Runner argv, stdin, environment variables, temporary files, DPAPI inboxes, local journals, logs or another Runner-managed side channel as a substitute for Harness-to-MCP retrieval.
5. **OpenCode is the first Harness target:** Initial adapter work targets OpenCode, considering both CLI and desktop forms. The Runner contract remains Harness-neutral and replaceable; do not encode OpenCode session or business-task semantics into Runner's domain model.
6. **Protocol fields must be explicit:** The current SEM delivery contract's `prompt.content_type/body` does not, by itself, define the required `taskId` bootstrap contract. Do not silently reinterpret prompt body as taskId, invent a field, or change provider-owned semantics. A coordinated protocol amendment must define the task reference, authorization binding, bootstrap metadata, compatibility and conformance before implementation relies on it.
7. **No execution authority transfer:** A taskId is a selector, not authorization. MCP/AI-PM must independently authenticate and authorize the Harness caller for the requested Task and context. Runner's SEM identity must not be reused as the Harness business identity.

### Consequence for existing Windows Runner work

The previously implemented DPAPI opaque PromptBody inbox and protected-envelope-to-Supervisor handoff are not the target architecture for business Task execution. They must not be extended into a profile-specific Prompt consumer. Treat that path as superseded for this purpose; retain or remove existing code only through a separately reviewed bounded change. The next design step is to define the SEM-to-Runner task reference and the Runner-to-Harness taskId bootstrap contract, then implement the OpenCode launcher adapter. No protocol wire change is authorized merely by this clarification.