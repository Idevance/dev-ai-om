# DEV-REVIEW-068-V0.2 — Independent Review Request

- Review ID: DEV-REVIEW-068-V0.2
- Parent Task: DEV-TASK-068
- Target: ROOMKIT-COGNITION-INTEGRATION-CONTRACT-CANDIDATE-V0.2
- Candidate path: `docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.2.md`
- Candidate commit: `d108ac44f398333337e8bd5f30fce7514953d1fc` (candidate creation commit; review branch may contain subsequent documentation updates)
- Status: **REQUESTED — independent reviewer not yet assigned**
- Review type: Adversarial architecture, concurrency, Git correctness, crash recovery and service-authority review
- Documentation authority: Idevance/dev-ai-om
- Implementation baseline claimed by candidate: congition/main@ade66d5584856921bcddedcc451f46615bea211a
- Historical prior review: DEV-REVIEW-068 V0.1, verdict REVISE; author self-review, not independent

## 1. Independence requirement

The reviewer must not be the Candidate V0.2 author. The prior V0.1 author self-review does not satisfy this gate. The reviewer must inspect the exact V0.2 blob and independently challenge its assumptions. Do not treat the remediation traceability table as proof that a finding is resolved.

If no genuinely independent reviewer is available, report that the review remains pending. Do not relabel an author self-review as independent.

## 2. Required review questions

1. **Private Git index correctness**
   - Does the proposed per-CUT `GIT_INDEX_FILE` isolate a CUT from concurrent Project mutations in the shared ProjC working tree?
   - Are pathspecs exact and constrained to the authorized Project prefix?
   - Can `git add` observe an in-flight file write or an external/manual edit?
   - Are index initialization, tree verification, commit object creation and compare-and-swap ref advancement sufficient to prevent cross-CUT contamination?
   - Are temporary index files outside the canonical content tree and safely cleaned?

2. **Writer ownership and scheduling**
   - Is the per-Project lane held from before first mutation through durable terminal-state and callback/outbox persistence?
   - Does crash recovery fence an expired Writer generation from continuing side effects?
   - Does oldest-eligible-head scheduling preserve per-Project FIFO while permitting unrelated Projects to progress?
   - Are KB/PC single service-level Writer constraints preserved?

3. **Write-ahead journal and crash consistency**
   - Is the intent record sufficiently complete and durably flushed before every side effect?
   - Can recovery distinguish not-executed, executed-but-unrecorded, and ambiguous operations using exact pre/postconditions?
   - Are move/delete/created-directory/rollback cases covered?
   - Does journal sequence allocation establish a strict total order without relying on timestamps?
   - Does this require a cognition-fs API change that the candidate has failed to disclose?

4. **Idempotency and commit recovery**
   - Are service request UUID, CUT ID and manifest digest sufficient to identify exactly one service-local consumption?
   - Can crashes around commit-object creation/ref advancement be reconciled without duplicate logical commits?
   - Is terminal accepted impossible before durable commit evidence and terminal persistence?

5. **Authority and protocol**
   - Are KB, PC and ProjC authority boundaries unchanged?
   - Is the candidate still transport/database neutral and does it avoid freezing CUT wire semantics?
   - Is KB's no-PostgreSQL constraint preserved?
   - Are legacy ai-pm components still historical evidence only?

## 3. Required reviewer output

- Verdict: PASS / PASS WITH CONDITIONS / REVISE / REJECT.
- Findings with severity, exact section, impact and required disposition.
- Explicit analysis of all V0.1 findings R068-01 through R068-08.
- At least one adversarial concurrent ProjC A/B execution trace.
- At least one crash-point recovery trace covering intent, mutation, completion, commit/ref update and terminal persistence.
- Required conformance/fault-injection tests before implementation.
- Open Owner decisions and implementation prerequisites.
- Explicit confirmation that review does not authorize implementation, database selection, protocol freeze or deployment.

## 4. Scope and constraints

This is a documentation/design review only. No changes to congition source, tests, schema, migrations, API, MCP, runtime, deployment or production data are authorized. CUT Protocol V1 remains Proposed with wire-level bindings TBD. No merge or implementation authorization is implied.

## 5. Historical review record

V0.1 review: [DEV-REVIEW-068 result](DEV-REVIEW-068-roomkit-cognition-service-integration-contract-candidate-review-result-2026-12-17.md), verdict REVISE, explicitly author self-review and not independent. V0.2 is a new review target; do not overwrite the V0.1 record.
