# DEV-TASK-097 — HCI-01 Candidate Intake 最终语义协议收敛

- Task ID: `DEV-TASK-097`
- Goal: `DEV-GOAL-001`
- Type: `ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **Completed · AI-approved with conditions under delegated design-review authority**
- Authorization: **Authorized — bounded semantic design and documentation only**, under the Owner's continuing delegation for design/documentation and AI design review; no implementation authority.
- Last Updated: 2026-12-21
- Design disposition: **AI-APPROVED WITH CONDITIONS; semantic protocol Draft 0.2.0; NOT OWNER-ACCEPTED / NOT ACTIVATED / NOT IMPLEMENTATION-READY**
- Owner: Idevance Owner; coordinating role: Team Lead
- Execution Links: HCI-01 Goal-chat 1.0 Alpha baseline; DEV-TASK-094 Candidate Intake discovery; DEV-TASK-095 OwnerScope identity/authorization audit; DEV-TASK-096 Service Identity and Delegated Authorization design; `IVP-AI-PM-CANDIDATE-INTAKE-001`; `IVP-AI-PM-COGNITION-CUT-001`
- Result Directory: [result/DEV-TASK-097/](../../../result/DEV-TASK-097/README.md) — semantic consolidation report and evidence index
- Source baseline: `Idevance/dev-ai-om/main` at task registration; relevant source blobs are recorded in the execution report.

## 1. Goal

Consolidate the final behavioral/semantic contract for Goal-chat → AI-PM Candidate Handoff by integrating the Goal-chat Alpha lifecycle and selection model, the DEV-TASK-096 workload identity and one-time delegated authorization design, OwnerScope boundaries, durable receipt/idempotency semantics, and the existing AI-PM CUT authority boundary.

This Task resolves semantic ambiguity only. It does not claim that the protocol is Owner-accepted, implementable, or active.

## 2. Scope

1. Define the parties, owned facts, authority boundaries and trust assumptions.
2. Define when Goal-chat may initiate a handoff and what the user's selection authorizes.
3. Define one-time grant semantics: issuer, binding, validation, consumption, revocation/expiry and fail-closed behavior.
4. Define Product and Project OwnerScope isolation and human eligibility semantics as a recommended design subject to Owner decisions.
5. Define immutable handoff package, content fingerprint, durable receipt and retry/idempotency semantics.
6. Define the boundary between accepted handoff, AI-PM draft CUT creation, individual user confirmation, freeze and dispatch.
7. Reconcile failure/recovery, audit and conformance scenarios.
8. Record residual Owner decisions and prerequisites without inventing physical bindings.

## 3. Explicit non-goals

- No implementation source, test source, API route, RPC/MCP endpoint, wire schema, JSON Schema, JWT claim, database schema, migration, token/credential or runtime changes.
- No protocol activation, implementation-ready declaration, branch, PR, merge, release or deployment.
- No change to CUT identity, DTO authority, lifecycle or consumption semantics.
- No reuse of the legacy AI-PM Conversation/Discovery workflow or `/conversations` route.
- No AI-PM access to Goal-chat private conversation/Subject history, attachments or external repositories.
- No automatic CUT confirmation, blanket delegation, automatic Product/Project scope expansion or inferred user approval.

## 4. Required semantic baseline

- Goal-chat is independently modeled. User-confirmed Completed state and explicit selection are prerequisites for a handoff; Cancelled never hands off.
- Goal-chat owns source facts, selected-outcome records and handoff package provenance.
- AI-PM owns grant issuance/validation, durable handoff receipt, formal CUT identity/content lifecycle, user confirmation, freeze and dispatch.
- Goal-chat workload is a distinct authenticated service principal; it does not impersonate the human delegator.
- A grant is issued by AI-PM for one exact handoff and binds the authenticated workload, delegating human, tenant, exact OwnerScope, Goal-chat instance, handoff identity, content fingerprint and submit operation.
- Human authentication is used directly for the authorization ceremony; the human credential is not transferred to Goal-chat runtime.
- A successful receipt means durable Candidate Handoff acceptance only. It is not a CUT, CUT confirmation, freeze, dispatch or cognition-service result.
- AI-PM may create zero, one or multiple CUT drafts from a handoff; the mapping is not one-to-one. Each CUT requires its own explicit user confirmation.
- KB, PC and ProjC independently consume only the immutable, user-confirmed CUT according to the CUT protocol.

## 5. Deliverables

1. Updated semantic protocol `protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md` (Draft; semantic baseline only).
2. Design consolidation and review report under `result/DEV-TASK-097/`.
3. Evidence archive README.
4. Updated Task Register and status board entries.

## 6. Acceptance criteria

- [x] All authority and ownership boundaries are explicit and consistent with HCI-01 and CUT Protocol V1.
- [x] Goal-chat completion, selection and handoff eligibility are unambiguous.
- [x] Workload identity and one-time grant semantics incorporate DEV-TASK-096 without claiming unverified LMMS issuer/audience readiness.
- [x] Grant binds exactly one handoff and its immutable content fingerprint; replay and altered-content behavior are defined.
- [x] Product and Project scopes remain separate; unresolved identity/eligibility fails closed.
- [x] Durable receipt and idempotency behavior distinguish not-submitted, unknown outcome and accepted.
- [x] Receipt acceptance is clearly separated from CUT draft creation, user confirmation, freeze and dispatch.
- [x] Selection-evidence trust boundary and its limitation are explicit.
- [x] No transport/schema/JWT/database/API details are frozen or guessed.
- [x] Residual Owner decisions and implementation prerequisites are recorded.
- [x] Design review records its actual provenance and does not claim independent review.

## 7. Dependencies and residual conditions

Depends on DEV-TASK-093…096 and the current CUT Protocol V1 baseline. The following remain Owner decisions / evidence gates, not silently resolved by this Task:

- D-01: whether LMMS service JWT is the Goal-chat workload credential issuer/channel, including dedicated client registration and AI-PM audience readiness.
- D-03: exact Product/Project human delegation eligibility predicate; recommendation is active human membership in the exact OwnerScope owning Team.
- D-04: exact grant expiry duration and operational revocation/retention policy; one-grant-per-handoff cardinality is the design baseline.
- D-06: final list and authority for grant invalidation/suspension triggers.
- Selection-evidence trust boundary: AI-PM relies on the authenticated Goal-chat workload to construct the selected package and its provenance; a content fingerprint proves package integrity, not semantic correspondence between UI presentation and source messages.
- Product OwnerScope identity and verifiable authorization must remain fail-closed until proven available.
- Wire/transport/schema and provider/consumer contract tests require separate subsequent work and explicit authorization.

## 8. Authorization and prohibited actions

Authorized: read existing design/protocol/task documentation; analyze and reconcile semantic contracts; create/update the deliverables listed in §5; perform bounded design consistency review.

Not authorized: source or test implementation, API/DB/schema/token/credential changes, runtime probes, contract-test implementation/execution, infrastructure changes, PR/merge, release or deployment. Any such work requires a separate Task and explicit authorization.

## 9. Status log

| Date | From → To | Reason / evidence | Actor |
|---|---|---|---|
| 2026-12-21 | Proposed → In Progress | Owner instruction “go”; bounded semantic design/documentation Task registered. | Team Lead |
| 2026-12-21 | In Progress → Completed | Protocol Draft 0.2.0 delivered; consistency review PASS WITH CONDITIONS; evidence archived. Five physical/Owner gates remain; no implementation authorized. | Team Lead (delegated design-review authority) |

## 10. Completion and review disposition

- **Completed · AI-approved with conditions** under the Owner's delegated design-review authority.
- Semantic protocol Draft 0.2.0 is consolidated and recorded; this is not Owner acceptance, activation or implementation readiness.
- Review report: [Candidate Intake semantic protocol consolidation and review](../../../result/DEV-TASK-097/Candidate-Intake-语义协议收敛与审查-2026-12-21.md).
- Review provenance: coordinating design session; not independent reviewer review.
- Remaining conditions: D-01, D-03, D-04, D-06; Product authorization evidence; Owner acceptance of selection trust boundary; physical transport/schema bindings. See report §4.
- No implementation, test source, API/schema, token/credential, runtime, PR/merge, release or deployment work was performed or authorized.
