# DEV-TASK-097 — Candidate Intake 语义协议收敛与设计审查

- 日期：2026-12-21
- Task：DEV-TASK-097
- 结论：**AI-APPROVED WITH CONDITIONS（委托设计审查权限）**
- 一致性：**PASS WITH CONDITIONS**
- 审查性质：同一设计控制会话内的整合/一致性审查；不是独立 reviewer review。
- 范围：语义设计与文档；没有实现、测试源码、API/schema、token/credential 或 runtime 操作。
- 协议：`IVP-AI-PM-CANDIDATE-INTAKE-001` Draft 0.2.0；语义基线已收敛，Owner acceptance pending；未启用、未达到 implementation-ready。

## 1. 审查依据

- HCI-01 Goal-chat 1.0 Alpha Design Baseline V0.1.
- DEV-TASK-094 Candidate Intake discovery and Draft 0.1.0.
- DEV-TASK-095 OwnerScope identity/authorization capability audit.
- DEV-TASK-096 Service Identity and Delegated Authorization design V0.1 and its review report.
- `IVP-AI-PM-COGNITION-CUT-001` CUT Protocol Baseline V1.

## 2. 最终语义决定

### 2.1 Handoff eligibility and selection

- Goal-chat must be user-confirmed Completed before the handoff selection phase; Cancelled never hands off.
- Completed alone does not trigger handoff. User may select zero outcomes; zero selection produces no handoff.
- User explicitly selects the outcomes included in each handoff. LLM may structure and recommend but may not silently add unselected outcomes.
- Selection authorizes submission of the selected candidate material only. It is not CUT confirmation.
- Any pre-submit content/selection change creates a new logical handoff, new handoff_id, new content fingerprint and new grant.

### 2.2 Workload identity and delegated grant

- Goal-chat runtime authenticates as a distinct workload principal, never as the delegating human.
- AI-PM is the resource-side grant authority and Candidate Handoff receiver.
- Human authorization is initiated directly from a human-authenticated session to AI-PM. Human credentials are not passed to Goal-chat runtime.
- One grant authorizes one handoff and binds tenant, delegating human, authenticated workload, Goal-chat instance, exact OwnerScope, handoff_id, content fingerprint and submit operation.
- Grant reference is opaque and is not a bearer credential.
- AI-PM revalidates workload, tenant, grant, delegator eligibility, exact OwnerScope, handoff identity, operation and content fingerprint at submission.
- Grant is finite-lived and revocable; successful durable acceptance atomically consumes it. Exact TTL and full invalidation policy remain TBD.
- LMMS service JWT reuse is conditional on evidence for issuer, dedicated client registration, AI-PM audience, rotation and secure credential delivery; not assumed ready.

### 2.3 OwnerScope

- Product and Project are exact, separate scopes. Product grants do not extend to linked Projects; Project grants do not extend to Product.
- Recommended human eligibility is active human membership in the exact OwnerScope owning Team. Product Member/Owner responsibility roles do not automatically substitute for this predicate.
- This eligibility rule remains an Owner decision, not a claim about currently implemented capability.
- Unresolvable identity, tenant, owning Team, membership, lifecycle or scope must fail closed.
- Product authorization remains fail-closed until a verifiable Product identity/authorization interface is proven.

### 2.4 Selection evidence trust boundary

- Goal-chat UI presents the selected outcomes/package; human-authenticated session directly authorizes AI-PM using handoff_id and package fingerprint.
- AI-PM binds the fingerprint into the one-time grant and verifies it again at submission.
- AI-PM does not read Goal-chat private messages to reinterpret selection and cannot independently prove semantic correspondence between the UI presentation and source messages.
- Fingerprint proves package integrity/consistency, not correctness of UI presentation or semantic correspondence to source messages.
- If stronger independent proof is required, a separate signed selection-attestation design is needed; it is not assumed in Alpha.

### 2.5 Receipt and CUT boundary

- AI-PM returns a receipt only after durable persistence of the package, authorization consumption and handoff acceptance.
- Unknown persistence outcome must not be reported as success; Goal-chat retries the same handoff_id and identical package.
- Same handoff_id + same content returns the original receipt, including after grant consumption; same ID + changed content is rejected and never overwrites the original.
- Corrected/changed content requires a new handoff_id and new grant.
- Receipt means durable Candidate Handoff acceptance only. It is not a CUT, CUT confirmation, freeze, dispatch or cognition-service outcome.
- AI-PM may create zero, one or multiple CUT drafts from one handoff. AI-PM owns CUT identity/lifecycle; user confirms each CUT individually; AI-PM freezes and dispatches only confirmed CUTs according to CUT Protocol V1.
- Goal-chat does not own CUT IDs/states, freeze/dispatch or mirror KB/PC/ProjC consumption states.

## 3. Consistency review

| Area | Result | Notes |
|---|---|---|
| HCI-01 Goal-chat lifecycle and selection | PASS | Completed/Cancelled and explicit selection semantics retained |
| DEV-TASK-096 workload and grant design | PASS WITH CONDITIONS | One-time handoff-bound grant incorporated; issuer readiness and Owner decisions remain |
| Product/Project OwnerScope isolation | PASS WITH CONDITIONS | Exact scope and fail-closed behavior defined; eligibility awaits Owner decision and source capability proof |
| Selection evidence | PASS WITH CONDITIONS | Trust boundary and fingerprint limitation explicitly stated |
| Receipt/idempotency/recovery | PASS | Durable receipt, unknown outcome, replay and changed-content conflict distinguished |
| CUT authority/lifecycle | PASS | No conflation of handoff receipt and CUT confirmation/freeze/dispatch |
| Physical transport/schema | PASS | Deliberately not frozen or invented |

No contradiction was found that prevents the semantic baseline from being recorded as Draft 0.2.0. The conditions below prevent Owner acceptance or implementation-readiness claims.

## 4. Conditions and Owner decisions

1. **D-01** — Confirm whether LMMS service JWT is the workload identity channel; dedicated client registration and AI-PM audience must be evidenced.
2. **D-03** — Confirm exact Product/Project human eligibility predicate (recommended: active human member of exact OwnerScope owning Team).
3. **D-04** — Decide exact grant TTL and operational revocation/retention policy; one grant per handoff remains the design baseline.
4. **D-06** — Confirm the complete grant invalidation/suspension trigger set.
5. **Product authorization** — Prove stable Product OwnerScope identity and verifiable authorization interface; otherwise Product-scoped handoff remains fail-closed.
6. **Selection trust** — Owner should accept the stated Goal-chat workload trust boundary or commission a separate signed selection-attestation design.
7. **Physical binding** — Transport, endpoint, wire schema, JWT claims, serialization/fingerprint algorithm, error envelope, retention, retry budgets and storage transaction implementation remain TBD.
8. **Independent review** — This report is not an independent reviewer assessment.

## 5. Scope and authorization record

Completed:
- Created DEV-TASK-097.
- Consolidated protocol semantic baseline to Draft 0.2.0.
- Created this review report and evidence archive index.
- Updated Task Register and status board.

Not performed:
- No code or test-source changes.
- No API, database, token, credential, runtime or deployment changes.
- No contract-test execution or implementation.
- No branch/PR/merge/release/deployment.
- No claim that the protocol is Owner-accepted, active or implementation-ready.

## 6. Final disposition

**AI-APPROVED WITH CONDITIONS.** The semantic protocol is coherent enough to serve as the consolidated design candidate. It remains **PROPOSED / NOT OWNER-ACCEPTED / NOT ACTIVATED**. Implementation must not start until the Owner decisions and evidence gates above are resolved and a separate implementation Task is explicitly authorized.
