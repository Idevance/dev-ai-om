# SEM taskId Mapping and Harness Delegated Identity — Cross-Repository Audit

- Date: 2026-12-15
- Status: **Read-only source audit; owner decisions required**
- Related protocol: [IVP-RUNNER-HARNESS-BOOTSTRAP-001](../protocol/IVP-RUNNER-HARNESS-BOOTSTRAP-001.md) (Draft 0.1.0)
- Related boundaries: [Execution Boundary](../docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md), [IVP-SEM-RUNNER-DATA-001](../protocol/IVP-SEM-RUNNER-DATA-001.md), [IVP-MCP-AGENT-001](../protocol/IVP-MCP-AGENT-001.md)
- Scope: identify the current source-of-truth for the SEM→Runner task selector and the current state/conflicts in Harness→MCP delegated identity.
- Non-goals: no wire/schema change, no code change, no credential issuance, no MCP Phase 2/3 work, no PR merge, no production test or rollout.

## 1. Executive conclusion

Both blockers remain open.

1. **RH-01 / taskId mapping: no approved mapping exists.** Current AI-PM source has an implementation convention in which `correlation_id = task_id`, but the central SEM↔Runner protocol explicitly defines `correlation_id` as trace-only and forbids inferring Task identity from correlation IDs. The current dispatch path also constructs the opaque prompt body from the Task title and description, then passes it through SEM to the Runner delivery. That is incompatible with the owner-confirmed boundary that Runner must not receive or relay business Task content. Neither the prompt body nor correlation_id is a legal substitute for the missing explicit bootstrap selector contract.

2. **RH-05 / delegated Harness identity: no approved, implemented Harness grant flow exists.** The central MCP Agent proposal currently describes credential pass-through, while the SEM execution identity companion draft proposes a distinct AI-PM-issued, per-execution delegated grant with a two-stage Runner-bound redemption flow. These are materially different identity models and have not been reconciled. AI-PM's current `cpk_` Client Credential path authenticates a registered device/client and resolves it to the device owner's principal; it is not a per-execution Harness identity/grant.

3. **Do not enable the current SEM dispatch-to-Runner path for this new Harness architecture until the payload conflict is resolved.** In the inspected AI-PM source, the dispatch code composes `# {title}\n{description}` as `prompt_body`; the SEM adapter transmits that body, and the Runner Data Channel exposes it as opaque `prompt.body`. Opaque transport does not make business Task content permissible under the newly confirmed Runner boundary.

## 2. RH-01 — taskId source and mapping

### 2.1 Current source-code facts

AI-PM's current SEM dispatch implementation establishes:

- `execution_id = task_run.id` (the Run ID), not the Task ID.
- The dispatch query separately loads `task_id`.
- The prompt body is constructed from the Task title and description.
- The outgoing `SemExecutionRequest` sets `correlation_id = Some(task_id)`.
- The SEM adapter maps `correlation_id` and `prompt_body` directly into the SEM SDK request.

Sources:
- [AI-PM sem_dispatch.rs](https://github.com/Idevance/ai-pm/blob/b27d2cda2fd72e085a1566d9f07e651ef4ae3d88/crates/pm-application/src/run_dispatch/sem_dispatch.rs)
- [AI-PM sem_execution.rs](https://github.com/Idevance/ai-pm/blob/b27d2cda2fd72e085a1566d9f07e651ef4ae3d88/crates/pm-application/src/sem_execution.rs)
- [AI-PM sem_sdk_adapter.rs](https://github.com/Idevance/ai-pm/blob/b27d2cda2fd72e085a1566d9f07e651ef4ae3d88/crates/pm-infrastructure/src/sem_sdk_adapter.rs)

### 2.2 Current SEM→Runner wire facts

The current Draft IVP-SEM-RUNNER-DATA-001 delivery offer contains:

- `delivery_id`
- `execution_id`
- `binding_epoch`
- `harness_profile`
- `prompt: { content_type, body }`
- optional `correlation_id`

It has no explicit `task_id` or `taskId` field. The same protocol defines `correlation_id` as platform-supplied trace correlation, and its normative boundary says SEM must not infer Task identity from prompt contents or correlation IDs.

Source:
- [IVP-SEM-RUNNER-DATA-001 §5.4 and §11](../protocol/IVP-SEM-RUNNER-DATA-001.md)

The SEM companion identity/lifecycle contract adds a stronger constraint: AI-PM owns the Run/attempt-to-execution mapping, and SEM stores only `execution_id` plus transport metadata; SEM **must not store Task IDs or mirror Task/Run state**. The central Platform↔SEM contract likewise defines `execution_id` as an opaque execution-attempt identifier, not a Task ID, and `correlation_id` as trace correlation only:
- [IVP-SEM-PLATFORM-001](../protocol/IVP-SEM-PLATFORM-001.md)

### 2.3 Contract mismatch

The current AI-PM implementation's `correlation_id = task_id` is a code-level convention, not a ratified cross-repository contract. The central protocol's trace-only semantics prohibit Runner from interpreting it as the Bootstrap Prompt's taskId selector. It also means the current implementation is placing a Task ID value into a field whose owner contract says trace-only, while the SEM companion contract says SEM must not store Task IDs. This is a source/contract mismatch, not an approved exception.

Separately, current dispatch builds the business prompt from Task title/description. If this path is consumed by the current Runner Data Channel, those business fields cross the SEM→Runner boundary. The latest owner-confirmed Execution Boundary and IVP-RUNNER-HARNESS-BOOTSTRAP-001 explicitly prohibit Runner from receiving, reading, transforming, storing or relaying Task body/business Prompt/context. The old PromptBody handoff is therefore not an acceptable implementation of the new flow.

### 2.4 Required owner decision

SEM and AI-PM owners must resolve the conflict between the Runner bootstrap draft (which currently requires a literal `taskId`) and the SEM companion contract (which forbids SEM from storing Task IDs) before Runner implementation. A dedicated `task_id` field or repurposing `correlation_id` as Task ID would still expose/store a Task ID at SEM and is therefore **not compliant with the current SEM boundary**.

The boundary-compliant candidate is an AI-PM-issued opaque, short-lived bootstrap reference that SEM can transport without understanding or resolving it, with an MCP redemption/resolution operation that authorizes the exact Task/Run/attempt and returns the Task to Harness. That candidate would require revising the current proposed `smark_get_task({task_id})` input contract (or adding a separate redemption step); it is not currently specified or approved. Alternatively, the owners may explicitly revise the SEM no-Task-ID boundary, but that is a product/security decision, not a Runner implementation detail.

No option is selected by this audit.

Whichever option is chosen, the contract must:
- keep `execution_id` (Run/attempt infrastructure correlation) distinct from `taskId`;
- carry only an approved opaque bootstrap reference (not a raw Task ID if the SEM no-Task-ID rule remains) and minimum approved non-secret startup metadata to Runner;
- remove Task title/description/business Prompt from the Runner-facing payload;
- make clear that taskId/reference is a selector, never authorization;
- bind the Harness's later MCP access to the authorized Task/Run/attempt independently;
- define schema versioning, compatibility, idempotency, redaction and negative conformance tests.

No option is selected by this audit.

## 3. RH-05 — Harness delegated identity

### 3.1 Competing protocol proposals

The current central [IVP-MCP-AGENT-001 §2](../protocol/IVP-MCP-AGENT-001.md) proposes **credential pass-through**: the MCP Gateway forwards the authenticated caller's bearer credential to AI-PM, with AI-PM performing its existing verification and authorization. It also states that per-install credentials and unattended production authentication remain open gaps.

The SEM [Execution Identity, Lifecycle, Fencing and Delivery Contract §2](https://github.com/Idevance/sem/blob/main/docs/protocol/EXECUTION-IDENTITY-LIFECYCLE-FENCING-DELIVERY-CONTRACT-DRAFT.md) proposes a different model: an AI-PM-issued, short-lived, narrowly scoped delegated grant for one Harness execution attempt, with a two-stage Runner-bound bootstrap ticket redemption. Its proposed grant binds tenant/project/task/run/attempt/execution, authorization generation, operation allow-list, delegating actor, Harness executor, Runner identity/key binding, expiry and revocation.

These proposals are not interchangeable. Pass-through preserves an existing caller credential; the delegated-grant proposal creates a separate execution authority bound to one attempt and Runner binding. The protocols must agree before implementation.

### 3.2 Current AI-PM implementation facts

The inspected AI-PM `require_bearer` source supports a `cpk_` Client Credential branch on `/mcp`. It resolves the device credential, derives the owner principal, records a `client:{device_id}` client identity, and uses the credential row's `granted_permissions` as the permission source. This is a device/client credential path, not evidence of a Harness-specific per-execution grant.

Source:
- [AI-PM auth.rs](https://github.com/Idevance/ai-pm/blob/b27d2cda2fd72e085a1566d9f07e651ef4ae3d88/apps/pm-api/src/auth.rs)

AI-PM also has Run lease mechanisms and a `task_run_execution_authorization` record used by the ACP-07 deadline reauthorization/recovery flow. That record is not evidence of the proposed per-execution Harness MCP grant, and must not be repurposed by name or assumption.

Sources:
- [AI-PM ACP-07 authorization/recovery](https://github.com/Idevance/ai-pm/blob/b27d2cda2fd72e085a1566d9f07e651ef4ae3d88/crates/pm-application/src/acp06_07.rs)
- [AI-PM recovery.rs](https://github.com/Idevance/ai-pm/blob/b27d2cda2fd72e085a1566d9f07e651ef4ae3d88/crates/pm-application/src/recovery.rs)

### 3.3 Required owner decision

AI-PM, MCP and SEM owners must jointly select one canonical model:

- **Pass-through model:** specify how a non-human Harness obtains its own caller credential, how that credential is scoped to one Task/Run, how Runner identity is bound (if required), how revocation is immediate, and how audit attribution distinguishes delegating actor from Harness executor. The existing generic device CPK must not be silently reused as Harness authority.
- **Delegated-grant model:** approve the two-stage Runner-bound grant proposal or a revised equivalent; define the grant issuer, claims, redemption endpoint, cryptographic binding, token delivery to the local Harness MCP connection, per-call enforcement, revocation/generation, audit, and negative tests. No credential may be placed in the Bootstrap Prompt, argv, workspace or ordinary logs.

The owners must also explicitly settle whether the Harness is represented by a dedicated non-human executor principal, a client identity, or another typed caller model. It must not be represented by a fabricated human or by reusing SEM Runner credentials.

No identity model is selected by this audit.

## 4. Dependency and stop conditions

- MCP repository remains design-only on its default branch in the inspected baseline; its Phase 2/3 work remains separately gated. This audit does not resume or modify the paused MCP implementation branch.
- The proposed `smark_get_task({task_id})` tool is a catalog/protocol proposal, not a live MCP capability.
- AI-PM's existing Task detail API and legacy `/mcp` surface do not by themselves prove that the new Gateway can retrieve Task/context under an approved Harness delegated identity.
- No approved non-production Harness grant, test Task or complete Gateway path was established by this audit.

Stop conditions remain:
1. Do not interpret `prompt.body` as taskId or business instructions.
2. Do not interpret `correlation_id` as taskId without a provider-owned protocol amendment.
3. Do not forward Task title/description/business Prompt to Runner.
4. Do not reuse SEM Runner identity, generic device CPK, human API keys or ACP-07 deadline authorization as a substitute for a Harness delegated grant.
5. Do not start MCP Phase 2/3, wire changes, adapter implementation, credential issuance or deployment without the corresponding owner authorization and approved contracts.

## 5. Owner decision register

| Decision | Required owners | Required output | Status |
|---|---|---|---|
| RH-01A: task selector mapping | AI-PM + SEM + Runner | Decide whether to preserve SEM's no-Task-ID rule using an opaque MCP-redeemed bootstrap reference, or explicitly revise that boundary; reconcile trace-only correlation_id | **OPEN / BLOCKING** |
| RH-01B: business prompt removal | AI-PM + SEM + Runner | New dispatch payload contains no Task title/description/body; fixed Bootstrap Prompt assembled only by Runner from approved selector + static instruction | **OPEN / BLOCKING** |
| RH-05A: canonical Harness caller model | AI-PM + MCP + SEM | Decision: pass-through vs per-execution delegated grant; no hybrid ambiguity | **OPEN / BLOCKING** |
| RH-05B: grant lifecycle and enforcement | AI-PM + MCP + SEM | Claims/scope/identity binding/redeem/inject/revoke/generation/audit/conformance | **OPEN / BLOCKING** |
| RH-05C: non-production acceptance path | AI-PM + MCP + Runner | Approved test Task, non-production Harness identity/grant, model credential and negative authorization test plan | **OPEN / BLOCKING** |

## 6. Audit disposition

**RH-01: BLOCKED. RH-05: BLOCKED. Overall: BLOCKED.**

This report records source facts and incompatibilities only. It does not amend any provider-owned wire contract, approve a grant design, authorize MCP implementation, or authorize a Runner adapter. Owner decisions must be recorded in the respective provider-owned protocols and then reflected in the central catalog and Runner bootstrap contract.


## 7. Project owner working direction — 2026-12-15 (after source audit)

After this source audit was recorded, the project owner authorized the following **working design direction for protocol drafting**:

- RH-01: preserve SEM's no-Task-ID boundary. AI-PM issues an opaque `bootstrap_reference` bound server-side to one Task/Run/attempt/execution tuple. SEM transports it without interpretation; Runner forwards it unchanged to the Harness Bootstrap Prompt. Harness redeems it through MCP under a separate valid Delegated Execution Grant. The reference is a selector, not authorization.
- RH-05: use an AI-PM-issued per-execution Delegated Execution Grant for unattended Harness execution, delivered through the two-stage Runner-bound bootstrap-ticket redemption flow. Keep human-attended interactive Agent credential pass-through as a separate caller class; do not apply it to unattended Harness.
- The proposed Harness MCP read input becomes `smark_get_task({bootstrap_reference})`, subject to AI-PM/MCP API design and owner approval. Existing `smark_get_task({task_id})` remains, at most, a separate human-attended caller path.
- The SEM `correlation_id` remains trace-only. The existing business Task title/description prompt body must be removed from the Runner-facing dispatch.

This is project-owner authorization to draft a candidate design, **not** provider-owner ratification, a wire-contract amendment, implementation authorization, grant issuance, or permission to resume MCP Phase 2/3 or Runner adapter work.

Updated owner-decision status:
- RH-01A/RH-01B: proposed working baseline selected; AI-PM + SEM + Runner ratification and provider-owned schema updates remain blocking.
- RH-05A/RH-05B: proposed working baseline selected; AI-PM + SEM + MCP ratification and AI-PM issuer/enforcement API design remain blocking.
- RH-05C: remains BLOCKED until a non-production test Task, grant, model credential and acceptance path are approved.

Detailed proposal: [IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL](IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL-2026-12-15.md).

**Disposition remains: RH-01 BLOCKED for implementation; RH-05 BLOCKED for implementation.** The working design is now explicit; upstream owner approval and implementation gates are not closed.
