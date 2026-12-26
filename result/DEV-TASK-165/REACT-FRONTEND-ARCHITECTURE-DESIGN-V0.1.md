# Idevance React Frontend Architecture Design V0.1

- Task: DEV-TASK-165
- Status: **DESIGN CANDIDATE / INTERNAL COORDINATOR DRAFT**
- Independent architecture review: **NOT RUN**
- Owner acceptance: **PENDING**
- Date: 2026-12-26
- Scope: React + TypeScript application architecture and Vue-to-React migration; design only.

> This is a candidate for review, not an approved architecture. The App Shell implementation under DEV-TASK-167 is separately authorized and does not make this document accepted.

## 1. Executive recommendation

Build a **modular React application with feature-owned application contracts**, not a translation of the Vue application and not a generalized micro-frontend system.

The architecture has five properties:

1. **Product-centric shell, feature-owned workspaces.** Product Overview is the default route. The four accepted areas remain Goal-chat, Harness Inbox, Execution and Resources; Settings remains separate. No global persistent Chat rail. Goal-chat itself owns the HCI-01 Conversation + Subject Workspace two-region layout after Root Subject confirmation.
2. **Server state is not client state.** API-backed facts are cached as server state; URL state represents durable navigation/filter context; local React state owns ephemeral interaction; Goal-chat runtime state is scoped to one Goal-chat session. Do not add a global store before a concrete cross-feature ownership requirement exists.
3. **Backend contracts remain authoritative.** Feature use cases depend on application-facing ports. Adapters map those ports to backend-owned HTTP contracts. No competing DTO, permission-code or error-code source.
4. **LLM interaction is a transport-neutral runtime.** The UI consumes normalized message/execution/envelope projections, not a vendor SDK internal message model. No AI SDK or streaming claim is justified until the backend provides a verified Goal-chat transport contract.
5. **Incremental migration, not a cutover rewrite.** React and Vue run in parallel. Migrate one bounded vertical slice at a time. Vue remains the production frontend until separate Owner acceptance and cutover authorization.

## 2. Source baselines re-verified

| Repository | Current default ref observed | Design use |
|---|---|---|
| Idevance/dev-ai-om | main@0fdc63939f8dd8f1b9e8de733515eb6d6f1f8224 | Governance, approved decisions, interaction candidate and protocol index |
| Idevance/frontend | main@1943af3de255cc8d052484d6cfa2ec4a38880a7e | Main still contains README only |
| Idevance/frontend implementation candidate | Draft PR #7, head 4182394dd457aabf7ac0ce89745a38639c5024da | Phase-1 App Shell candidate only; not merged; CI runs 51928096855 and 51928100367 passed |
| Idevance/ai-pm-frontend | main@0d314bfbf97491f30b6f740fa915785c638d4109 | Existing Vue implementation and FSR evidence |
| Idevance/ai-pm | master@0c4157dfd75345ffd0945e98ca2953529497b68d | API, authorization and Envelope implementation authority |
| Idevance/congition | main@f8b748b2f7d07122db90796da9021b016a9e2cf8 | Cognition rewrite context; not a current browser API |
| Idevance/pc-platform | main@5c623372496fa97e7eebe88aea4297ef202d4ab3 | TB-016 shared capability catalog |

The DEV-TASK-165 contract earlier recorded dev-ai-om@785e4f39 and an empty frontend repository. Those are historical baselines and must not be reused as current facts. The current frontend main branch remains at the README bootstrap commit; implementation work is in a draft PR, not in main.

## 3. Target architecture

### 3.1 Logical dependency direction

    React App Shell / Router
              |
    Feature Pages + Feature UI
              |
    Feature Application Use Cases
              |
    Feature-owned Ports / Read Models
              |
    Infrastructure Adapters
       |             |             |
    AI-PM REST    Auth/session   Local-only adapter
       |             |             |
    Backend-owned contracts / platform services

Dependencies point inward: presentation calls use cases; use cases depend on ports; adapters implement ports. Feature UI must not import raw HTTP clients, provider SDKs, or backend DTO modules directly.

### 3.2 Suggested source boundaries

    src/
      app/                 shell, navigation, router, composition root
      features/
        overview/
        goal-chat/
        inbox/
        execution/
        resources/
        settings/
      shared/
        ui/
        design-tokens/
        contracts/         generated/backend-owned artifacts only
        http/              transport adapter after compatibility audit
        identity/
        observability/
        testing/

This is a responsibility map, not a mandate to create empty folders. Keep current Phase-1 shell files where they are until a real feature requires extraction. Avoid premature package/workspace splitting.

### 3.3 App Shell and routing

- Keep the light navigation + single main canvas shell already started by DEV-TASK-167.
- Routes: Product Overview, Goal-chat, Harness Inbox, Execution, Resources, Settings.
- Product Overview is the default Product entry; Product selection/context is resolved by trusted application context, not user-entered UUIDs.
- Use stable IDs in deep links. Under TB-015, details with their own table/pagination/actions/scroll semantics require route-level URLs; URL contains identity and safe filter/cursor state only, not full business payloads.
- Do not add a global Chat rail or permanent Context Panel.
- Goal-chat starts Conversation-only. After Root Subject confirmation, Goal Header + Conversation + Subject Workspace appear. Workspace tabs are Overview / Domain Context / Outputs. Subject navigation is lightweight and on demand; it is not a permanent third column.
- Responsive Goal-chat becomes a single-column experience with drawer/tab/page navigation; do not squeeze desktop two regions into narrow columns.

### 3.4 Feature ownership

| Feature | Owns | Must not own |
|---|---|---|
| Overview | Product-level summary composition and entry navigation | Duplicated global task/run state machines |
| Goal-chat | GoalChat, MainConversation, Subject context, messages, Outputs, runtime presentation | Old ai_conversations semantics, independent per-Subject Conversations, formal PC/KB/ProjC authority |
| Inbox | Human Attention read projection, filters, response affordance gated by server authorization | A new approval domain or assumption that visible means reply-authorized |
| Execution | Task/Run/Agent/waiting/delivery facts and trace navigation | A synthesized global snapshot assembled from unrelated Project scopes |
| Resources | Read-only documents, Project Goal and Cognition views according to verified APIs | Knowledge governance writes or future provider claims |
| Settings | Product and account administration | Core collaboration runtime state |

### 3.5 State ownership

| State class | Owner | Recommended mechanism |
|---|---|---|
| Server-owned facts (Product, GoalChat, messages, Human Attention, Task/Run, documents) | Backend | TanStack Query cache once API integration begins |
| Durable navigation/filter state | URL | React Router params/search params |
| Ephemeral UI (open menu, selected tab, draft form text) | Component/feature | useState / useReducer |
| Goal-chat interaction runtime | One Goal-chat session | Explicit reducer/event journal scoped to that session |
| User preferences | Browser-local only where explicitly permitted | Small local adapter; no token/secret persistence |
| Standalone simulation data | Explicit simulation namespace | Future FSR Mock Provider, never mixed with Connected cache |

No global Redux/Zustand/Pinia replacement is recommended now. If later a true cross-feature client-owned state requirement appears, compare a small external store against Context + reducer before adding a dependency.

## 4. API and contract boundary

- AI-PM owns endpoint behavior, DTOs, error codes, idempotency, permissions and business state.
- The frontend may define use-case input/output types that are intentionally not wire DTO copies. The API adapter maps to backend-owned generated contracts.
- IVP-AI-PM-HTTP-001 is currently an existing API inventory with route-level extraction still pending; do not treat it as a fully approved OpenAPI contract.
- Protocol-first is mandatory (TB-006 / catalog entry cap-90d6c534). Any new cross-repository/service communication must first identify or create the exact protocol record.
- Reuse of @idevance/http / @idevance/contracts requires a package-level compatibility audit for the new React repository. Do not copy Vue wrappers or import across repository paths.
- Normalize backend errors at the adapter boundary for presentation. Do not define a competing global error-code registry.

## 5. Security and Human Gate

- Backend authorization is authoritative; UI visibility/disabled state is not a security boundary.
- Product/Project/GoalChat/Subject IDs are selectors, never proof of access. Do not infer OwnerScope from message text or client-side navigation.
- Unknown write operations, unknown event types and malformed Envelope payloads fail closed.
- An Envelope card is a presentation contract, not an execution capability. Tool-call text does not authorize a tool invocation.
- Protected actions require an explicit human interaction and the exact backend endpoint/role gate. AI cannot approve its own protected proposal.
- Standalone simulations must be visibly local and must not claim real approval, audit, Git, Runner, file or external side effects.
- Clear server-state caches on logout/tenant change; never persist credentials or sensitive authorization context in browser storage.

## 6. Runtime and renderer

The detailed runtime is in AI-INTERACTION-RUNTIME-DESIGN-V0.1.md. Its key constraint is that Goal-chat currently has REST message submission and an execution reference, but no verified Goal-chat SSE/WebSocket generation subscription. The audit SSE endpoint is a separate audit feed, not a substitute.

The renderer supports all eight backend Envelope kinds: informational, recommendation, proposal, question, decision, artifact, action-request and execution-result. Unknown/incomplete payloads render as safe plain text or an explicit unsupported notice; never fabricate a card or action.

## 7. Test and quality strategy

- Unit: pure use cases, reducers, parsers and error mapping.
- Component: Testing Library, accessible role/name queries, state and keyboard behavior.
- Browser E2E: Playwright for route/deep-link, responsive and Human Gate journeys when the first connected vertical slice exists.
- Contract: fixture-driven tests derived from backend-owned contracts; do not maintain duplicate DTO authorities.
- Provider: future FSR Mock/API implementations share use-case contracts and deterministic scenario tests.
- CI: frozen lockfile install, lint, typecheck, unit/component tests, production build; browser E2E added as a separate explicit job.
- Accessibility: keyboard-only navigation, focus restoration, reduced motion, screen-reader semantics and mobile touch targets are acceptance checks, not late polish.

## 8. First vertical slice recommendation

After architecture acceptance, use **Harness Inbox read-only Human Attention** as the first connected vertical slice:

- Product/tenant Human Attention GET read surface;
- filters and cursor pagination;
- loading / empty / forbidden / unavailable / truncated states;
- route-level detail only where an underlying detail read endpoint is verified;
- no reply/approval write action in this first slice.

Why: it exercises authentication, server-state caching, URL state, permissions and honest error rendering without inventing the missing Goal-chat streaming protocol or triggering external side effects. It is a recommendation only; it does not create or activate an implementation Task.

## 9. Open gates and risks

| ID | Gate | Impact | Required resolution |
|---|---|---|---|
| A-01 | Goal-chat execution read/recovery contract after message submit | Blocks truthful live execution state and reliable refresh/reconnect | Backend route/DTO and polling/subscription semantics must be documented |
| A-02 | Per-generation cancel semantics | Blocks generation Cancel UI | Do not confuse GoalChat lifecycle cancel with generation cancel |
| A-03 | User-label React reuse | Blocks generic person-name rendering where no authoritative name hint exists | TB-016 clarification/adaptation from capability owner; no duplicate resolver |
| A-04 | HTTP contract canonicalization | Blocks stable API client generation and full contract tests | Complete IVP-AI-PM-HTTP-001 route/schema inventory or backend-owned OpenAPI |
| A-05 | Auth/session integration in React | Blocks Connected mode | Verify supported browser session flow, CSRF/token handling, tenant switch and logout |
| A-06 | KB/PC/ProjC future provider mapping | Blocks claims of connected cognition providers | Respect current AI-PM Project Knowledge/Cognition/Project Goal read surfaces and future service protocol status |

## 10. Candidate acceptance criteria

1. Shell and feature boundaries match accepted IA and DEV-TASK-166 V0.2.
2. Goal-chat internal two-region workspace is preserved; no global Chat rail is introduced.
3. Server state, URL state, local UI state and runtime state have explicit owners.
4. API adapters consume backend-owned contracts and preserve error/idempotency/authorization semantics.
5. All eight Envelope types are accounted for and malformed/unknown payloads fail closed.
6. No unsupported streaming, cancel, tool execution or provider status is represented as available.
7. TB-015 deep-link rules and TB-016 capability reuse decisions are recorded.
8. Vue remains live until separately authorized cutover.
9. Independent architecture review and Owner acceptance are completed before this becomes an implementation baseline.

## 11. Source evidence

- DEV-决策-020: accepted four-area IA and Product Overview default.
- DEV-TASK-166: React-native interaction model V0.2, wireframes V0.2, state matrix V0.1.
- DEV-TASK-166/API-CAPABILITY-MAP-V0.1.md: Goal-chat, Human Attention, Execution, Resources and Envelope source mapping.
- ai-pm master@0c4157df: Goal-chat router blob 5fb714c51b4a559aa7e5278d955b15c645934888; Envelope blob 416ad8ab9b881b736000b014deb6b8bf6850dc90; execution read blob 9362a362492341b16f87d8fe81d67431eea4bf60.
- ai-pm-frontend main@0d314bfb: ADR-FE-001 blob b24113a03e55e24b5b0542902227351abcbcd610; FSR current-state audit blob a99a27be5e1af3ebeef57f568888ef1225cc1795; FSR spec blob 0f428ed47a2d1d79b22a6d8e6cf1cec851d5f038.
- pc-platform main@5c623372: shared-capability catalog; TB-015/TB-016 in dev-ai-om technical baseline register.

---
This candidate has not been independently reviewed and is not an Owner-accepted architecture.
