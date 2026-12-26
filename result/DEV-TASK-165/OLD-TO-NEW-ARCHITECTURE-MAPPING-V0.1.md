# Old-to-New Architecture Mapping V0.1

- Task: DEV-TASK-165
- Status: **DESIGN CANDIDATE / INTERNAL COORDINATOR DRAFT**
- Source: Idevance/ai-pm-frontend main@0d314bfbf97491f30b6f740fa915785c638d4109
- Target: Idevance/frontend
- Independent review: NOT RUN.

## 1. Migration rule

Reuse **verified contracts, domain rules, test scenarios and framework-neutral design principles**. Rebuild React presentation and state composition natively. Do not copy Vue SFCs, Pinia stores, Vue Router configuration or Vue composables into the new repository.

The old Vue application remains operational and is not modified by DEV-TASK-165.

## 2. Reuse classification

| Existing asset | Classification | React treatment |
|---|---|---|
| Product-centric IA and Owner decisions | Reuse as authoritative product input | Keep four areas and Product Overview default |
| HCI-01 Goal-chat semantics | Reuse as domain/interaction constraint | Implement React-native UI; preserve GoalChat/Subject/Output boundaries |
| Backend REST routes and generated contracts | Reuse through backend-owned contract | API adapter; no duplicate wire DTOs |
| Error and permission semantics | Reuse | Map to presentation errors; backend remains authority |
| FSR Provider contracts / Standalone-Connected-Degraded / deterministic scenarios | Reuse principle, redesign implementation | Create React-compatible ports and composition root; do not copy Pinia design |
| FSR release guard and mock-production separation | Reuse principle | Add React-specific build/test guard if/when simulation is introduced |
| Vditor package | Reuse optional capability | Isolated React adapter, lazy load, asset/CSP/security verification |
| User display name component | Mandatory preferred reuse per TB-016 | Vue-only today; request cross-framework adapter/contract. No duplicate resolver |
| CSS design tokens / visual principles | Reuse after source audit | Port values/semantics only after checking current authoritative design system |
| Vue components / SFCs | Do not reuse as source | Rebuild native React components |
| Pinia stores | Do not copy | Reclassify each store state ownership; use Query/local state/session reducer |
| Vue Router routes/guards | Do not copy | Rebuild with React Router and stable deep links |
| Vue composables | Do not copy | Extract framework-neutral rules only where verified |
| Existing Vite Node Mock plugin | Keep in old repo | Not a React browser Mock Provider |
| Old API client wrappers | Conditional reuse | Audit package boundaries and browser compatibility; do not import across repositories |
| Old tests and fixtures | Reuse as behavioral evidence | Translate test intent to React Testing Library/Playwright; fixtures must match backend contract |
| Deployment configuration / production route | Keep old route until cutover | Parallel deploy and separately authorized switch |

## 3. Old FSR findings that matter

ADR-FE-001 is Accepted only within ai-pm-frontend. Its framework-independent principles are valuable:
- UI must not depend directly on Mock or HTTP implementations.
- Mock and API providers implement the same application contract.
- Standalone, Connected and Degraded are explicit modes.
- API failure must not silently become Mock success.
- Backend owns auth, permissions, approvals, audit and business state.
- Scenario execution should be deterministic and resettable.
- CI should verify supported Standalone flows without requiring a live backend.

The old implementation is not a complete FSR runtime. The current-state audit found:
- Vite Mock is a Node-side request interceptor, not a browser application Provider.
- Unmatched mock routes can fall through to proxy middleware.
- Mock fixtures are mutable and have no fully verified deterministic reset/namespace mechanism.
- Some mock auth code is not selected by the default auth gateway.
- Pages and Pinia stores still directly call API facades.
- The six stores mix server data, UI state and feature coordination to different degrees.

Therefore React should adopt the principles, not copy the old implementation and claim FSR is already solved.

## 4. Pinia store reclassification

| Vue store | Existing mixed responsibilities | React target |
|---|---|---|
| auth | Session, profile, remember-account and errors | Approved auth/session adapter + small session context; never put tokens in general client store |
| shell | Layout state + selected Project/Repository + API loading | Component/local shell state for layout; server context via query/use cases |
| assistant | Conversation projection, history, Context, Actions, result tabs | Goal-chat runtime/session model + server message/Output queries; no generic old conversation identity |
| notifications | Server notification list/unread + optimistic local mutations | Server query cache + explicit mutation/reconciliation |
| reviewCenter | Human Attention/approval queues, filters, selection, submission state | Inbox read model in query cache; local filters/selection in URL/component; protected writes through backend use cases |
| team | Team data, members, roles, onboarding | Server query cache; roles shown as information, never client authorization |

This is a semantic mapping, not a file-by-file port.

## 5. API and feature mapping

| Product area | Current backend read/write facts | React architecture treatment |
|---|---|---|
| Goal-chat | Distinct REST GoalChat/Subject/Message/Goal/Output/Workspace/DomainObject/Cognition/Handoff/lifecycle routes; message POST returns message + execution reference | Dedicated Goal-chat API adapter + session runtime; no reuse of ai_conversations; stream/cancel remain gated |
| Harness Inbox | Product-wide and tenant Human Attention read endpoints; response endpoint exists but role checks vary | Read projection first; visibility is not reply permission; approval 403 and idempotency are explicit states |
| Execution | Project-scoped waiting/overview/run-events/agents and TaskRun details; Product-owned Task and WorkPackage reads | Keep Task, Run, waiting, Agent, delivery and acceptance facts separate; do not synthesize cross-Project consistent timeline |
| Resources | Project documents/list/search/body/references/index-state; Project Goal; Cognition overview/knowledge | Read-only UI; distinguish empty vs unavailable; no proposal/redline/veto/reindex or cognition write controls |
| Overview | Product Overview default entry; Product profile/task/work-package and Human Attention read facts require exact field audit | Compose only verified product-scoped read models; do not infer product-wide Run timeline from multiple Projects |

### 5.1 Goal-chat specific migration invariants

- Goal-chat is its own domain; never bind it to legacy ai_conversations semantics.
- One MainConversation is shared by its Subjects; Subject selection is not a new Conversation.
- Fork visibility is enforced by the server. Sibling Subject post-fork messages, cognition and Outputs are not visible by default.
- The Workspace always follows the current Subject.
- Execution preserves its original SourceSubjectId after the user changes the selected Subject.
- Subject creation requires explicit user confirmation; successful creation then asks whether to switch.
- Root confirmation reveals Goal Header + Workspace; initial view remains Conversation-only.

### 5.2 Human Attention / Execution migration invariants

- Human Attention is a read projection, not a new domain state machine.
- Only TrustedHuman access is valid for the human-facing read surface.
- A visible item may still be non-replyable; approval reply can be role-gated.
- deadline_at may be null. Do not invent a countdown for waiting/approval items.
- Task status, Run status, waiting, Agent state, delivery state and acceptance are distinct.
- delivery_state=delivered is not equivalent to Task accepted/completed.
- Project-scoped Run events must not be merged client-side into a fake Product-wide consistent snapshot.

## 6. Identity and shared capability constraints

- PM principal_id and IAM user_id are distinct identity spaces.
- cap-e0729d5b user-label is available/prefer_reuse but current provider is a Vue component; React name rendering without authoritative name hints is blocked pending a compatible reuse path.
- cap-6d5f41aa Vditor is optional/available; reuse through a React adapter if verified.
- cap-90d6c534 cross-program protocol-first is mandatory.
- Platform Token Service and Rust outbound HTTP SDK are service-side capabilities; they must not be moved into browser code.
- API Gateway base URL is environment configuration, never a hardcoded cognition fact.

## 7. What is not portable

- Vue SFCs and Vue-specific composables.
- Pinia store implementation and plugin setup.
- Vue Router route objects/guards.
- Existing shell layout, permanent Chat rail and fixed four-column dimensions (superseded by React-native V0.2).
- Direct page calls to legacy API facades.
- Vite Node Mock middleware as if it were a browser Provider.
- Local mock fixtures as server-authoritative business data.
- Existing FSR directory structure as a mandatory React layout.

## 8. Migration evidence and limits

The old repository was statically inspected at the pinned main HEAD. Its FSR audit explicitly records that it did not run the local project or tests. This mapping therefore uses repository documents and source inspection as evidence; it does not claim fresh test results for the Vue app.

The React PR #6 is a Draft implementation candidate and is not merged to main. Its bounded App Shell choices are implementation evidence, not accepted full architecture.

---
This mapping is a candidate and must be checked by an independent reviewer.
