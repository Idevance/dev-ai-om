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

## Owner clarification: Harness Bootstrap Prompt and Session lifecycle (2026-12-15)

This section clarifies the Runner-to-Harness startup handoff. It does not change SEM wire fields, AI-PM authorization, MCP business semantics, or the prohibition on Runner-mediated Task delivery.

**Runner is a Harness launcher and local process supervisor. It is not the business Task/Prompt delivery entry point.** A narrow, explicit exception exists for a Runner-authored **Bootstrap Prompt**: a control instruction that tells the Harness how to retrieve its Task through `idevance-mcp`. This is not the Task's business Prompt or Task body.

### Required flow

```text
AI-PM creates/authorizes Task and exposes it through idevance-mcp
        |
SEM dispatches infrastructure execution to Runner
        |
Runner checks whether the selected Harness runtime/server is available
        |  start it only if unavailable
        v
Runner requests a NEW Harness Session for this Task
        |
Runner submits a Bootstrap Prompt to that new Session
        |  taskId + fixed retrieval/execution instruction
        v
Harness Session calls idevance-mcp with taskId
        |  retrieves Task + authorized context directly
        v
Harness performs work and uses MCP for progress/results
        |
MCP / AI-PM own business-facing submission and Task/Delivery lifecycle

Runner remains responsible only for local process/session-launch infrastructure
observation and Harness process supervision; it does not join the business workflow.
```

### Mandatory rules

1. **Bootstrap Prompt is permitted and narrowly defined.** Runner MUST construct and submit a Bootstrap Prompt to the newly created Harness Session. It may contain the `taskId`, a fixed instruction to retrieve that Task through `idevance-mcp`, and only minimum approved non-secret Harness startup metadata. It is not restricted to a bare `taskId` token or a taskId-only message.
2. **Bootstrap Prompt is not business Task content.** Runner MUST NOT fetch, read, interpret, summarize, rewrite, plan from, or forward the Task body, business Prompt, Task context, acceptance criteria, business instructions, or result payload. It MUST NOT turn SEM's opaque delivery body into a Bootstrap Prompt or treat it as the business Prompt.
3. **Harness process and Harness Session are distinct.** If the Harness runtime/server is already available, Runner reuses that runtime and requests a NEW Session for each Task. If it is unavailable, Runner starts it, verifies readiness, and then requests a NEW Session. An already-running Harness process or server is not a reason to reuse an earlier Task Session. Never inject a new Task into an unrelated or pre-existing session.
4. **MCP is the only Task access path.** The Harness MUST retrieve the Task and authorized context itself through `idevance-mcp` using `taskId`. It continues to use MCP for applicable progress reporting, tool capabilities and result submission.
5. **Runner exits the business workflow after bootstrap submission.** Runner does not fetch Task details, interpret Task content, reason, plan, orchestrate tools, make business retry decisions, report business progress, inspect business output, or submit results. It supervises local Harness process lifecycle and reports infrastructure/process facts only. A successful Session creation or Bootstrap Prompt queue acknowledgement is not Task completion or result acceptance.
6. **No hidden prompt relay.** Do not route the Task body through Runner argv, stdin, environment variables, temporary files, DPAPI inboxes, local journals, logs or another Runner-managed side channel as a substitute for Harness-to-MCP retrieval. The Bootstrap Prompt itself may be submitted through the Harness's supported Session API/CLI input surface; this narrow control-plane operation does not authorize relaying business Task content.
7. **Protocol fields must be explicit.** The source and semantics of `taskId` in the SEM-to-Runner delivery remain governed by the approved SEM/Runner protocol. The current SEM delivery `prompt.content_type/body` does not, by itself, define that mapping. Do not silently reinterpret its body, invent a field, or change provider-owned semantics. A coordinated protocol amendment is required before implementation relies on a new wire field or mapping.
8. **No execution authority transfer.** A taskId is a selector, not authorization. MCP/AI-PM must independently authenticate and authorize the Harness caller for the requested Task and context. Runner's SEM identity must not be reused as the Harness business identity.
9. **Harness-neutral Runner model.** OpenCode is the first Harness target, considering CLI and desktop. Its private Session IDs, server internals, or API shapes belong inside a replaceable Harness adapter; they must not become Runner business-domain concepts.

### Runner ↔ Harness protocol registration

The logical Runner-to-Harness control-plane handoff is tracked as [IVP-RUNNER-HARNESS-BOOTSTRAP-001](../../protocol/IVP-RUNNER-HARNESS-BOOTSTRAP-001.md), Status Draft 0.1.0. It is not approved for implementation. The SEM-to-Runner taskId source mapping remains separately governed by IVP-SEM-RUNNER-DATA-001 and is still TBD.

### Consequence for existing Windows Runner work

The previously implemented DPAPI opaque PromptBody inbox and protected-envelope-to-Supervisor handoff are not the target architecture for business Task execution. They MUST NOT be extended into a PromptBody consumer or used to relay Task content. Retain/remove decisions for that legacy mechanics require a separately reviewed bounded change.

The next implementation gates are: (a) define the SEM-to-Runner Task reference mapping through the owning protocol, (b) validate the Harness Bootstrap Prompt/Session adapter against the selected Harness version, and (c) prove Harness-to-`idevance-mcp` Task retrieval and caller authorization. This clarification does not authorize a SEM wire change or production rollout.
