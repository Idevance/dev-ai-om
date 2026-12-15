# IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL

- Date: 2026-12-15
- Status: **Working design baseline — provider-owner ratification required; not approved for implementation**
- Applies to: IVP-SEM-PLATFORM-001, IVP-SEM-RUNNER-DATA-001, IVP-RUNNER-HARNESS-BOOTSTRAP-001, IVP-MCP-AGENT-001 and AI-PM authorization APIs
- Decision basis: project owner authorized this direction for protocol drafting on 2026-12-15; this is not a substitute for AI-PM, SEM, MCP and Runner provider-owner approval.
- Supersedes: the literal Task-ID-in-Runner-bootstrap assumption and the assumption that one generic credential-pass-through model covers unattended Harness execution.
- Related AI-PM capability audit: [AI-PM Harness Delegated Authorization Audit](../docs/capabilities/audits/AI-PM-HARNESS-DELEGATED-AUTHORIZATION-AUDIT-2026-12-15.md) (Bootstrap Reference and Delegated Execution Grant are absent in current AI-PM source; reusable primitives and required additions are recorded there)
- Related evidence: [cross-repository RH-01/RH-05 audit](SEM-TASKID-AND-HARNESS-DELEGATION-AUDIT-2026-12-15.md); [HDA-03 SEM→Runner Bootstrap Payload Impact Audit](../docs/capabilities/audits/HDA-03-SEM-RUNNER-BOOTSTRAP-PAYLOAD-CROSS-REPOSITORY-IMPACT-AUDIT-2026-12-15.md); [SEM execution identity contract](https://github.com/Idevance/sem/blob/main/docs/protocol/EXECUTION-IDENTITY-LIFECYCLE-FENCING-DELIVERY-CONTRACT-DRAFT.md).

## 1. Decision summary

The working design baseline is:

1. SEM must not store, derive, expose or interpret AI-PM Task IDs or business Task/Run state.
2. AI-PM issues an opaque `bootstrap_reference` that identifies exactly one authorized execution attempt. SEM transports it as uninterpreted opaque data. Runner forwards it unchanged to the fresh Harness Session in the fixed Bootstrap Prompt.
3. `bootstrap_reference` is a selector/reference only. It is not a bearer credential and grants no access by itself.
4. AI-PM separately issues a short-lived, per-execution **Delegated Execution Grant** for the non-human Harness executor. The grant is bound to the exact Task/Run/attempt/execution, authorization generation, Runner identity/key binding and operation allow-list.
5. The grant is obtained through the two-stage Runner-bound bootstrap-ticket redemption flow in the SEM execution identity draft. It is never placed in the Bootstrap Prompt, SEM prompt body, argv, workspace, environment dump or ordinary logs.
6. MCP Gateway forwards the authenticated Harness grant to AI-PM. AI-PM is the sole authority that validates the grant and authorizes every business operation.
7. Human-attended interactive MCP clients may continue using their own user credentials under pass-through. This does not apply to unattended Harness execution. The caller classes are explicitly separate.

No provider-owned wire contract or implementation is approved by this proposal.

## 2. Identity and object model

| Item | Issuer / authority | Purpose | May SEM store/transport? |
|---|---|---|---|
| `execution_id` | AI-PM creates; SEM tracks infrastructure lifecycle | Opaque execution-attempt correlation | Yes |
| `bootstrap_reference` | AI-PM | Opaque selector resolving to one Task/Run/attempt/execution tuple | Yes, only as opaque bytes/value; no interpretation |
| `bootstrap_ticket` | AI-PM | One-time proof allowing the registered Runner to redeem a grant | Yes, encrypted/opaque relay only; never redeem or log |
| Delegated Execution Grant | AI-PM | Short-lived authorization for one Harness execution | No plaintext storage; SEM never receives the resulting MCP credential |
| Runner identity/key | SEM registration plus Runner key; independently trusted by AI-PM for redemption | Infrastructure host and cryptographic binding | SEM owns registration; AI-PM verifies trust independently |
| Harness executor identity | AI-PM identity model | Non-human execution principal | No; SEM does not create or impersonate it |
| Delegating actor | AI-PM | Attribution of the human/authorized actor who authorized the attempt | No need to disclose to SEM |

A Task ID may appear inside AI-PM's grant record and the AI-PM-side bootstrap-reference mapping. It must not appear in SEM persistence, SEM delivery metadata, Runner logs, or Runner business logic.

## 3. Bootstrap reference lifecycle

### 3.1 Issuance

When AI-PM authorizes a Run/attempt for SEM dispatch, AI-PM creates a cryptographically random opaque reference with sufficient entropy (minimum 256 random bits recommended), and persists only a protected representation/hash where feasible.

The server-side record binds:
- tenant_id and project_id;
- task_id;
- run_id and attempt identity;
- immutable execution_id;
- authorization_generation;
- intended Runner binding policy (unbound until SEM claim/binding is established);
- created_at, expires_at, revoked_at and status.

The reference is not self-authorizing. Possession without a valid Delegated Execution Grant MUST return forbidden/not-found without revealing whether the reference exists.

### 3.2 SEM transport

AI-PM sends the reference to SEM as a dedicated opaque bootstrap field or opaque payload component, subject to provider-owned schema review.

SEM may:
- validate envelope shape/size and retention policy;
- persist and deliver the reference unchanged;
- bind its delivery to execution_id and binding_epoch as infrastructure metadata.

SEM MUST NOT:
- decode, hash for business meaning, resolve or look up the reference;
- infer task_id, run_id, project_id or business status from it;
- use it as authorization for SEM operations;
- expose it through general Runner telemetry or logs.

The existing `correlation_id` remains trace-only. It must not carry Task ID or replace the bootstrap reference.

### 3.3 Runner forwarding

Runner receives the dedicated opaque reference and forwards it unchanged into the Runner-authored Bootstrap Prompt for the fresh Harness Session, alongside a fixed static instruction to use `idevance-mcp` to retrieve the assigned Task and execute it.

Runner may validate that the reference field is present and bounded. It must not resolve it, fetch Task content, inspect business meaning, or construct business instructions from it.

The existing SEM `prompt.body` business Task title/description path must be removed from the Runner-facing dispatch. No Task title, description, body, acceptance criteria or business prompt may cross SEM→Runner.

### 3.4 Redemption by MCP

The Harness invokes a proposed MCP read capability:

```json
{
  "name": "smark_get_task",
  "arguments": {
    "bootstrap_reference": "<opaque-reference>"
  }
}
```

MCP Gateway forwards the authenticated Harness grant and request to AI-PM. AI-PM:
1. validates the Delegated Execution Grant signature, issuer, audience, expiry, revocation and current authorization_generation;
2. resolves the reference to its server-side tuple;
3. verifies the reference tuple exactly matches the grant's tenant/project/task/run/attempt/execution/generation claims;
4. verifies the grant's Runner binding and Harness executor identity remain current;
5. checks that `task.read` is in the grant's operation allow-list;
6. returns only the Task and context authorized for that exact attempt.

The reference may be used for repeated reads while its matching grant remains valid; it is not consumed as a one-time bearer secret. A different reference, Task ID, Run, attempt or execution cannot widen the grant. Unknown, expired, revoked or mismatched references fail closed.

The exact AI-PM endpoint and storage model are provider-owned API design work. Existing `GET /v1/pm/tasks/{task_id}` is not by itself the redemption API because it accepts a raw Task ID and does not establish the new grant/reference tuple.

## 4. Delegated Execution Grant lifecycle

### 4.1 Required claims

At minimum, the AI-PM grant binds:
- issuer and audience (AI-PM MCP/API);
- tenant_id, project_id, task_id;
- run_id, attempt_id and immutable execution_id;
- authorization_generation;
- operation/capability allow-list;
- delegating actor identity (attribution only);
- dedicated non-human Harness executor identity;
- runner_id and Runner public-key thumbprint or equivalent channel binding;
- issued_at, not_before, expires_at, unique jti;
- revocation/consumption state and grant status.

The token must not impersonate the delegating actor. A caller-supplied Task/Run/execution/reference is never proof of authority.

### 4.2 Two-stage Runner-bound exchange

1. **Dispatch:** AI-PM persists the attempt and execution.requested outbox item, including the opaque bootstrap reference. No MCP credential or human API key is included.
2. **SEM binding:** SEM selects and binds a Runner at its claim-time linearization point; it transports only opaque bootstrap data.
3. **Authorize:** AI-PM validates the SEM binding event and independently verifies the Runner key against its own enrollment/trust record. A Runner key supplied only by SEM is insufficient.
4. **Ticket:** AI-PM creates a one-time, short-lived bootstrap_ticket bound to execution_id, binding_epoch, Runner key, authorization_generation and intended Harness executor. SEM relays the ticket opaquely to that exact Runner.
5. **Redeem:** Runner's local credential broker redeems the ticket directly with AI-PM over an authenticated channel, proving possession of the registered Runner key. Ticket is single-use and replay-protected.
6. **Inject:** The local broker injects the resulting short-lived MCP grant into the Harness MCP connection (preferably through a local authenticated broker/proxy). The grant must not enter prompt text, argv, workspace files, environment dumps or ordinary logs.
7. **Use:** MCP forwards the grant to AI-PM; AI-PM checks every call against the active grant, current generation, exact resource tuple and allow-list.
8. **Revoke:** Cancellation, attempt replacement, grant revocation, expiry or generation change invalidates subsequent calls. Process stop/containment remains a separate Runner responsibility.

### 4.3 Capability scope

Initial Harness allow-list candidate:
- `task.read`: retrieve the exact assigned Task and authorized context using bootstrap_reference;
- `run_context.read`: read context for the exact run/attempt;
- `progress.report`: report progress against the exact attempt;
- `result.submit`: submit result/delivery evidence for the exact attempt.

Explicitly excluded:
- Task discovery/listing across a project;
- arbitrary Task/Run selection;
- claim/reclaim of unrelated Tasks;
- Task status setting;
- human review, approval, confirmation, veto or acceptance;
- project administration, membership changes, cross-Task access;
- unrestricted repository/Git credentials or arbitrary external secrets.

The exact capability names and operations require AI-PM/MCP owner review. A delegated grant does not bypass existing human-only gates.

## 5. Separate caller classes

| Caller class | Authentication | Scope |
|---|---|---|
| Human-attended interactive Agent | User's own verified credential; MCP pass-through | Existing user membership/permissions |
| Unattended Harness execution | AI-PM Delegated Execution Grant | One Task/Run/attempt/execution and explicit operation allow-list |
| SEM Runner infrastructure client | SEM Runner session/key | SEM infrastructure endpoints only; never AI-PM MCP |

No generic device CPK, human API key, SEM credential or ACP-07 deadline-recovery authorization may be silently reused as the Harness grant.

## 6. Revocation, fencing and audit

- AI-PM authorization_generation is authoritative and checked on every MCP operation.
- A new attempt/revocation advances or replaces the active generation before a successor grant is issued.
- binding_epoch is SEM-owned and fences infrastructure delivery/process observations; it does not replace authorization_generation.
- Revoking MCP access does not prove Harness process termination. Runner process containment and SEM quarantine/reconciliation remain separate.
- Audit records preserve delegating actor, Harness executor, Runner identity/key, execution_id, attempt, generation, operation, decision and timestamp.
- Never log raw bootstrap_reference, bootstrap_ticket or grant token. Logs may include non-secret record IDs and redacted hashes.

## 7. Required negative conformance tests

1. Reference alone, without a valid grant, cannot retrieve Task.
2. Grant alone without a valid reference cannot select a different Task.
3. Reference A + grant B is rejected.
4. Wrong tenant/project/task/run/attempt/execution/generation is rejected.
5. Expired, revoked, replayed ticket or stale generation is rejected.
6. Wrong Runner key, wrong binding_epoch or wrong Harness executor is rejected.
7. A Harness grant cannot list or read another Task, claim an unrelated Task, or perform human-only approvals.
8. Human pass-through credentials cannot be substituted for the unattended Harness grant.
9. SEM cannot resolve reference, inspect Task ID or use reference as SEM authorization.
10. Runner receives no Task body/title/description/acceptance criteria and cannot access Task through a direct AI-PM bypass.
11. Grant/reference/ticket secrets do not appear in prompt, argv, workspace, environment dumps or ordinary logs.
12. MCP upstream timeout or ambiguous ticket redemption is reconciled idempotently; no duplicate grant or widened scope is issued.

## 8. Owner decisions and approval gates

| Decision | Required owners | Current proposal | Status |
|---|---|---|---|
| SEM no-Task-ID boundary | AI-PM + SEM | Preserve; transport only opaque bootstrap_reference | Working baseline; ratification open |
| Runner bootstrap selector | SEM + Runner + AI-PM | Replace taskId with opaque bootstrap_reference | Working baseline; ratification open |
| Task retrieval MCP input | AI-PM + MCP | `smark_get_task({bootstrap_reference})`, validated against grant | Working baseline; G-1/API design open |
| Harness identity model | AI-PM + SEM + MCP | Per-execution delegated grant; human pass-through remains separate | Working baseline; ratification open |
| Grant issuer and enforcement | AI-PM | AI-PM issuer; every-call application authorization | Working baseline; API/storage design open |
| Runner-bound ticket redemption | AI-PM + SEM + Runner | Two-stage key-bound redemption | Existing SEM draft proposal; trust bootstrap review open |
| Capability allow-list | AI-PM + MCP | Narrow read/progress/result only | Owner review open |
| Non-production acceptance | AI-PM + MCP + Runner | Dedicated test Task, non-production grant and model credential | Not available; BLOCKED |

## 9. Compatibility and implementation gate

HDA-03 confirms that the current AI-PM dispatch still sends Task title/description through SEM prompt_body, and the current SEM Runner Data Channel schema has no dedicated bootstrap_reference field. The amendment therefore requires coordinated provider-owned changes in AI-PM submission, SEM persistence/relay and Runner delivery consumption. The current SEM request-id reservation/claim fence and acceptance binding must be preserved unchanged; see the HDA-03 audit for the source evidence and regression requirements.

This proposal is not wire-compatible with the current literal `taskId` bootstrap draft or current `smark_get_task({task_id})` proposal. A versioned migration is required; no implementation may silently reinterpret `correlation_id`, `prompt.body` or existing CPK credentials.

Before any implementation:
1. AI-PM approves the reference record, delegated-grant schema, issuer, endpoint and per-call enforcement.
2. SEM approves opaque-reference transport and confirms no Task ID persistence/interpretation.
3. Runner approves unchanged reference forwarding and local credential broker boundary.
4. MCP approves the caller-class model, tool contract, forwarding behavior and conformance tests.
5. The provider-owned schemas and central protocol records are updated consistently.
6. G-1 API gaps, non-production test Task, grant and model credentials are available.
7. Separate explicit authorization is issued for MCP Phase 2/3 and Runner adapter implementation.

Until all gates close, RH-01 and RH-05 remain BLOCKED for implementation. This document is a proposed design baseline only.
