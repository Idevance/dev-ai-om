# React Frontend Architecture Design V0.2

- Task: DEV-TASK-169 (remediation of DEV-TASK-165)
- Date: 2026-12-26
- Status: **DESIGN CANDIDATE / NEEDS INDEPENDENT TARGETED REVIEW / NOT OWNER-ACCEPTED**
- Owner-confirmed foundation: React + TypeScript; accepted Product IA DEV-决策-020
- Current UX input: DEV-TASK-166 React-native V0.2 (candidate only; independent UX review and Owner acceptance pending)
- Backend baseline: `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7`
- Source evidence and detailed deltas: [Source Baseline](SOURCE-BASELINE-AND-FINDING-RECONCILIATION-V0.1.md)

## 1. Purpose and design status

This V0.2 revision repairs the architecture candidate against the independent review findings. It is a design candidate, not an accepted architecture or implementation authorization.

The architecture retains the sound V0.1 direction:
- React + TypeScript, Vite and React Router;
- feature-oriented modules and dependency direction from presentation to application use cases to API ports/adapters;
- server state separated from local UI state;
- no model-vendor SDK assumed as the source of runtime truth;
- backend authority for identity, permission, approval, audit and domain state;
- no generic tool execution engine in the browser.

The substantive corrections are: Goal-chat's real structured response contract; Product/Project route context; i18n/theme; explicit telemetry; manual API adapter types; Product/Tenant Inbox separation; runtime host lifecycle; and review handoff disposition.

## 2. Application layers

```text
Application Shell / Route Tree
  ├── Global surfaces (Products, Projects, Interventions, Notifications, Personal)
  ├── Product workspace (Overview + 4 zones + Product Settings)
  ├── Project workspace (/project/* + project_id query)
  └── Account / Onboarding / Administration
       ↓
Feature UI (Goal-chat, Inbox, Execution, Resources, Settings)
       ↓
Feature use cases / runtime hosts
       ↓
Typed application ports and query/cache boundaries
       ↓
API adapters / auth-session adapter / telemetry adapter
       ↓
AI-PM HTTP API and other registered service contracts
```

Dependency direction is one-way. UI components do not import raw HTTP clients or backend-generated types directly. Feature adapters own manually authored endpoint DTOs until a verified generated AI-PM DTO contract exists. Each adapter type records the endpoint and source baseline from which it was derived.

## 3. Routing and navigation

The route architecture is defined in [Product / Project Routing Architecture V0.2](PRODUCT-PROJECT-ROUTING-ARCHITECTURE-V0.2.md).

Core invariants:
- Product context is `:productId` in the URL.
- Project context is `?project_id=` in the `/project/*` route family.
- No hidden global current Project, no auto-select-first and no local persistence of current Product/Project context.
- Global Project list follows D25-1: only no-Product or multi-Product Projects; exactly-one-Product Projects are reached via their Product.
- Product list is Product-only.
- Product Harness Inbox, tenant-level Global Interventions and Notifications are separate domains.
- Existing `/project/*` deep links are preserved or explicitly redirected route by route.
- Goal-chat and Output detail use stable ID deep links.
- Route context never grants permission; backend authorization remains authoritative.

DEV-决策-025 and DEV-决策-026 are accepted product decisions. Their original implementation authorizations target the Vue repository; they do not automatically authorize React code changes.

## 4. Product information architecture and Shell conflict

The accepted Product IA remains four Product zones: Goal-chat, Harness Inbox, Execution and Resources, with Product Overview as default and Settings separate. Project remains a filter/grouping/drill-down dimension.

DEV-TASK-166 React-native V0.2 is the current UX candidate, but it is not independently reviewed or Owner-accepted. The Owner-confirmed V1 Shell baseline includes a persistent Project-bound AI Chat area. The candidate V0.2 proposes no permanent Chat rail. The two are in conflict; DEV-决策-020 did not itself decide the Chat rail question.

**OD-03 is DECIDED — A.** The Owner-confirmed V1 Shell remains the accepted product/UI baseline, including the persistent Project-bound AI Chat region. DEV-TASK-166 React-native V0.2 does not supersede V1 and must be revised around this constraint, then independently UX-reviewed and Owner-accepted. The migration target remains the React `Idevance/frontend`; the Vue `Idevance/ai-pm-frontend` is to be fully migrated and retired only after governed migration and acceptance. This Shell decision does not authorize implementation, cutover or retirement.

## 5. Goal-chat runtime and trust

The Goal-chat runtime consumes `message.metadata.goal_chat_envelope`, not the legacy eight-kind `metadata.envelope` contract. See [AI Interaction Runtime V0.2](AI-INTERACTION-RUNTIME-DESIGN-V0.2.md) and [Goal-chat Structured Response Contract V0.2](GOAL-CHAT-STRUCTURED-RESPONSE-CONTRACT-V0.2.md).

- LLM structured output is untrusted; runtime-validate known fields before rendering typed projections.
- Unknown/malformed structured fields never trigger actions.
- Plain `message.content` remains the primary reply.
- Goal, Subject and Output state transitions require explicit user action and verified backend REST calls.
- No token streaming, per-generation cancellation or tool execution progress is implied.
- Human Gate claims apply only to verified endpoints that invoke the backend gate; legacy Envelope interaction writeback is not a Human Gate action.
- Goal-chat audit rows are currently absent; the UI must not claim audit evidence.

OD-01 was decided by the Owner on 2026-12-26: **Option A — accept the REST-first Alpha degradation and use conditional polling of the existing message read endpoint**. The accepted constraints are recorded in the Owner Decision Record; this is a product decision, not implementation or release authorization.

## 5.1 CR-03 — OD-02 security/session design boundary

OD-02=A selects compatibility with the existing Bearer access/refresh token and IAM refresh flow as a **design direction only**. It does not approve localStorage or any other browser credential store. The detailed threat model and session design are explicitly deferred to a separately authorized security/integration task; DEV-TASK-169 does not create that task or implement authentication.

Until that task passes independent security review, Connected Alpha remains blocked. Its minimum evidence package must include:

1. **Threat model and XSS controls:** documented trust boundaries and attack scenarios; safe Markdown/HTML rendering policy; dependency and script-loading review; CSP strategy and report evidence; proof that tokens are not exposed to telemetry, logs, URLs, source maps or diagnostics.
2. **Access/refresh lifecycle:** verified IAM request/response contract, expiry and refresh behavior, rotation/reuse behavior if applicable, concurrent refresh coordination, 401/retry rules, refresh failure and re-authentication behavior. No undocumented token semantics may be assumed.
3. **Logout and tenant switch:** deterministic clearing of in-memory credentials, persisted session material if any, query caches, pending requests and cross-tab state; tests showing no previous-tenant data remains visible or can be replayed.
4. **Cross-app origin/deployment topology:** exact production-like origin/path diagram for React and Vue, cookie/storage boundaries, deep-link handoff behavior and re-authentication behavior. Same-origin paths must not be treated as an automatic security boundary; different origins must not be assumed to share localStorage.
5. **Private SDK and CI access:** reproducible registry authentication for local development and CI, least-privilege secret handling, lockfile/install proof, and evidence that registry credentials never enter build artifacts or logs.
6. **Verification:** automated browser/integration tests for expiry, refresh races, logout, tenant switching, cross-app handoff and XSS-sensitive rendering; a reviewed security checklist and explicit Connected-use sign-off.

Until all evidence is accepted, the architecture may describe only the compatibility target; Connected authentication, cross-app continuity and protected Connected Alpha use are **NOT VERIFIED / BLOCKED**. Do not state that localStorage is approved or that same-origin deployment has been selected.

## 6. Client/server state ownership

- Server state: TanStack Query cache, keyed by tenant + resource identity + Product/Project/GoalChat/Subject scope as applicable.
- Runtime state: GoalChat-keyed host above route-level components, holding local submission correlation and per-Subject coherent snapshots.
- Local UI state: component/page-local filters, open panels, drafts and transient presentation.
- URL state: selected Product, Project context, GoalChat and stable detail identifiers.
- No duplicated business state machine in the browser.

Subject switching stages a complete snapshot (GoalChat, Subject list, visible messages, Workspace, Handoffs) and swaps it atomically only after all required reads succeed. Failed reads retain the previous coherent snapshot. Late replies update the originating Subject cache only.

OD-03=A confirms the persistent V1 Shell Chat region. The runtime host must therefore support Chat continuity across route changes and Shell surfaces; do not assume a route-local-only lifecycle. The exact state/cache library remains an architecture choice for independent review.

## 7. API contracts, errors and protocol-first

- No generated AI-PM DTO package is currently available. Hand-authored feature adapter DTOs are the interim recommendation; each records source endpoint/file/SHA.
- Runtime validation is used at untrusted payload boundaries. TypeScript compile-time types do not validate server JSON.
- Normalize API errors by status and known message mapping; do not assume a universal error envelope. Current sources include business `{message}`, auth `{code,message}` and legacy `{error}` shapes.
- Unknown errors remain generic and are not rendered as raw trusted business semantics.
- Register `Idevance/frontend` as a consumer of IVP-AI-PM-HTTP-001 before its first Connected integration slice. Route-level protocol extraction is still pending; do not claim generated DTOs exist.
- Every new cross-repository interaction must cite a registered protocol/API contract and preserve server-side authorization.

## 8. Human Attention and Resources

### Human Attention

- Product Harness Inbox consumes Product-level Human Attention.
- Global Interventions consumes tenant-level Human Attention (D26-1).
- Notifications remain separate.
- Preserve `generated_at`, `truncated`, cursor pagination, waiting↔interaction merge, deadline derivation, expiry display and 403 behavior for visible-but-not-actionable approval items.
- No deadline is invented for rows without `deadline_at`; 120-second interaction deadline is not applied to approvals or waiting rows.
- During parallel operation, the React global list links to the existing Vue Project intervention reply route; React does not fake a reply form.

### Resources

Current Project Knowledge, Cognition and Project Goal read surfaces are Project-scoped. Product Resources must select an authorized associated Project and display source/coverage. Do not fan out across Projects and claim a complete Product-wide snapshot. No Product-wide resource API is inferred.

## 9. i18n and theme

See [i18n & Theme Architecture Decision V0.1](I18N-THEME-ARCHITECTURE-DECISION-V0.1.md).

Recommendation:
- i18next + react-i18next; en and zh-CN resources, feature namespaces, key parity and hardcoded UI string CI checks.
- Intl APIs for date/number/relative formatting; protocol enums and errors mapped to localized user-facing copy.
- Semantic CSS custom properties with light/dark values and system/light/dark preference.
- User presentation preference may be stored locally; no credentials or authorization context is stored there.
- Contrast and focus states tested in both themes.
- Reuse legacy wording and semantic roles selectively; do not copy Vue layout tokens or its dark-default assumption automatically.

## 10. Telemetry, diagnostics and privacy

Telemetry is opt-in/controlled by deployment policy and must not include message content, prompts, raw Goal-chat metadata, tokens, credentials, attachments, tool arguments/results or sensitive query strings. Allowed fields are bounded operational metadata: app version/build SHA, route template, feature/operation, request correlation ID, HTTP status/error category, duration and retry count.

Standalone mode emits no remote telemetry. Protected source maps are tied to release SHA. Error boundaries and injectable adapters provide deterministic test seams. The telemetry provider itself is not selected or enabled by this design task.

## 11. Shared capabilities

- Vditor is optional; no reuse obligation. If used, distinguish trusted document editing from untrusted LLM Markdown display, and assess sanitization/CSP/asset hosting.
- Reuse of `@idevance/http` / `@idevance/contracts` depends on a verified package distribution channel and CI access; current Vue CI pause due to private Verdaccio is a known supply-chain risk.
- React must not silently reimplement catalog-designated shared capabilities without documenting the catalog lookup and reason.
- No claim is made that React has already been registered as an API protocol consumer.

## 12. Migration and operational constraints

- Vue remains the current running application until React passes Owner acceptance and migration gates.
- React and Vue run in parallel; old deep links remain available.
- React Global Interventions hands off to the Vue Project intervention route until an independently authorized React reply flow exists.
- Cross-app session continuity depends on deployment topology and OD-02; do not assume shared origin or shared localStorage.
- PR #7 is unmerged. Its current flat route model does not yet encode Product URL context; DEV-TASK-169 does not modify PR #7.
- No route cutover, Vue retirement, deployment or implementation is authorized here.

## 13. Owner decision dependencies and open risks

| Decision | Finding | Status | Architecture impact |
|---|---|---|---|
| OD-01 | R-02 | **DECIDED — A (2026-12-26)** | Conditional polling of existing message read endpoint; 2500ms initial interval, pause while hidden, backoff on polling failures; neutral unknown state on failure/refresh; worker enabled before Connected Alpha |
| OD-02 | R-04 | **DECIDED — A (2026-12-26)** | Existing Bearer access/refresh + IAM refresh compatibility direction; security, XSS, lifecycle, logout/tenant clearing, origin topology and private SDK/CI validation remain gates |
| OD-03 | R-05 | **DECIDED — A (2026-12-26)** | V1 Shell retained, including persistent Project-bound AI Chat; V0.2 candidate must be revised; full Vue-to-React migration direction unchanged |
| OD-04 | R-15 | **DECIDED — B (2026-12-26)** | Backend audit model plus queryable/verifiable evidence is a Connected Alpha prerequisite for protected Goal-chat writes; separate backend task required |

OD-01…OD-04 are resolved only by the separate Owner Decision Record. This design reflects all four decisions but does not grant implementation authority. OD-02 detailed security/session verification and OD-04 backend audit capability remain Connected Alpha gates; both require separate authorized work and independent evidence.

## 14. Acceptance checklist

- [ ] R-01 Goal-chat structured response contract corrected and independently reviewed.
- [ ] R-03 Product/Project URL context and route preservation independently reviewed.
- [ ] R-06 i18n/theme strategy independently reviewed.
- [ ] R-07…R-20 dispositions and residual risks reviewed.
- [x] OD-01=A, OD-02=A, OD-03=A and OD-04=B recorded in the Owner Decision Record and reflected here.
- [ ] DEV-TASK-166 UX independent review completed and V1 Shell constraint reflected in the revised candidate.
- [ ] OD-02 security/session evidence package completed and independently accepted by the separately authorized security/integration task.
- [ ] OD-04 backend audit inventory, model and query evidence completed and independently accepted before any relevant protected write is enabled.
- [ ] Exact source baselines re-pinned before acceptance.
- [ ] No implementation, PR merge, deployment or Vue retirement is inferred. OD-04 audit prerequisite and OD-02 security gates remain unmet until independently evidenced.

**Not Owner-accepted. Not implementation-authorized.**
