# Incremental Migration Plan V0.1

- Task: DEV-TASK-165
- Status: **DESIGN CANDIDATE / INTERNAL COORDINATOR DRAFT**
- Independent review: NOT RUN
- Owner acceptance: PENDING
- Date: 2026-12-26

## 1. Migration strategy

Run the React and Vue applications side by side. Deliver React in independently deployable vertical slices. Do not replace the Vue application wholesale, do not share mutable frontend state between the applications, and do not switch production traffic until a separate Owner-approved cutover plan is complete.

The migration is **feature/route based**, not file based. Contracts and domain rules are reused; UI components and client state are rebuilt natively.

## 2. Phases

### Phase 0 — Architecture acceptance

- Complete DEV-TASK-165 candidate documents.
- Independent architecture review and remediation.
- Owner acceptance of the architecture baseline.
- Resolve blocking items for the next selected slice (API contract, auth/session, shared capability constraints).
- Do not treat DEV-TASK-167 App Shell implementation as proof that the architecture is accepted.

Exit: accepted architecture decision and a slice-specific implementation authorization.

### Phase 1 — React App Shell (DEV-TASK-167)

Scope already separately authorized:
- React + TypeScript + Vite bootstrap;
- Product Overview default route;
- four primary areas and Settings route;
- Goal-chat initial Conversation-only state;
- disconnected/empty/unavailable honest states;
- responsive navigation and CI foundation.

Acceptance gates:
- exact lockfile and frozen install;
- lint, typecheck, unit/component tests and production build;
- keyboard, focus, reduced-motion and responsive checks;
- independent code review and Owner acceptance.

No backend API, AI SDK, streaming, tool calling, approval write or production cutover in this phase.

### Phase 2 — Shared connected foundation

After Phase 0 acceptance:
- verify auth/session, tenant switching and logout semantics;
- choose API contract consumption strategy from backend-owned sources;
- add TanStack Query as the server-state cache;
- implement one typed API adapter and backend error mapping;
- define URL/filter/deep-link conventions per TB-015;
- add accessibility primitives and design tokens;
- establish provider composition and explicit Connected/Degraded semantics.

Do not build a generic FSR simulation engine before a concrete slice requires it. Start with connected API read flows; add Standalone Mock Provider only for a named test/demo requirement.

### Phase 3 — First vertical slice: Human Attention read-only Inbox

Recommended first connected slice:
- load Product-wide or tenant Human Attention using the verified read endpoint and current authenticated principal;
- filter by supported query fields and cursor;
- render loading, empty, forbidden, unavailable, truncated and stale states;
- preserve server-provided deadline only; no invented countdown;
- show item type/reason and source context without implying reply permission;
- no reply/approval writes in the initial slice.

Tests:
- API adapter contract fixtures;
- query key isolation across tenant/Product;
- pagination and filter URL state;
- 403/404/unavailable/conflict presentation;
- keyboard and mobile interaction;
- no fake server success.

Exit: the Inbox read slice is accepted and can be enabled on the React deployment without changing Vue.

### Phase 4 — Goal-chat REST foundation

Prerequisites:
- exact backend contract for execution read/recovery;
- verified message pagination and idempotency fixtures;
- auth/OwnerScope adapter;
- Envelope parser and renderer conformance tests;
- user-label cross-framework resolution for any name-dependent surface.

Implement:
- GoalChat list/create/detail;
- Subject list/fork/select;
- message history with server cursor;
- message submit with idempotency;
- Goal/Subject confirmation and Workspace read surfaces as supported;
- eight Envelope renderers with safe fallback.

Do not implement token streaming, per-generation cancel or tool execution until the backend protocol exists and is approved.

### Phase 5 — Goal-chat live runtime and protected actions

Only after backend contracts:
- event stream or polling/recovery protocol;
- event ordering, deduplication and replay;
- per-generation cancel semantics;
- trusted tool activity display;
- protected human decisions and action results;
- race and late-event tests.

### Phase 6 — Execution and Resources

- Execution uses exact Product Task/WorkPackage and Project Task/Run read contracts.
- Do not aggregate multiple Project-scoped Run events into a false global snapshot.
- Resources remains read-only; map actual Project Knowledge/Cognition/Project Goal reads separately from future KB/PC/ProjC service goals.
- Details meeting TB-015 criteria become stable deep-link routes.

### Phase 7 — Production cutover and Vue retirement

Cutover only after:
- all four areas meet agreed feature and user acceptance criteria;
- auth/session, permissions, Human Gate and audit behavior are parity-verified;
- deep links and external links are mapped;
- performance, accessibility, browser compatibility and security reviews pass;
- telemetry and support/runbooks are ready;
- rollback has been rehearsed;
- Owner explicitly authorizes production route switch.

Vue retirement requires a separate decision and verified rollback window. Until then, Vue remains the active production frontend.

## 3. Parallel deployment and routing

Recommended deployment shape:
- Vue remains on its current production origin/path.
- React is deployed to a separate non-production or preview origin/path.
- Both consume the same backend APIs under the same approved auth/session model.
- Environment-specific API base URLs are injected by deployment configuration; never hardcode service URLs.
- During parallel validation, users/testers enter React explicitly. Do not silently route selected production users to React without an approved experiment/cutover decision.
- At cutover, use a reversible gateway/edge route mapping only after confirming cookie scope, CORS, CSRF, deep links, static asset paths and cache behavior.
- Avoid shared localStorage namespaces and avoid concurrent dual writes for the same user action.

Exact hostnames, gateway route and deployment platform are intentionally TBD; they require deployment evidence and a separate operational authorization.

## 4. Rollback

- Keep Vue artifacts, route and data compatibility intact during parallel operation.
- React slice failures can be rolled back by removing its preview route/feature flag; no database rollback should be required for frontend-only read slices.
- For write-enabled slices, first stop new React writes, reconcile unknown outcomes using idempotency/authoritative reads, then return traffic to Vue.
- Do not dual-submit commands from both frontends.
- Preserve deep-link redirects only after the target route and identity semantics are verified.
- A rollback is not permission to revert backend state or bypass a Human Gate.

## 5. Migration sequence and dependencies

| Sequence | Slice | Depends on | Side-effect profile |
|---|---|---|---|
| 1 | App Shell | DEV-TASK-167 acceptance | Local UI only |
| 2 | Connected foundation | Architecture acceptance, auth/session and backend contract | Read-only setup |
| 3 | Inbox read-only | Human Attention endpoint, auth, query cache | Read-only |
| 4 | Goal-chat REST history/submit | Goal-chat route contract, idempotency, OwnerScope | User message write |
| 5 | Goal-chat live runtime | Execution read + event/stream contract | Server execution visibility |
| 6 | Protected actions | Exact endpoint/role/idempotency and Human Gate tests | Human-authorized write |
| 7 | Execution/Resources | Exact read models and route contracts | Primarily read-only |
| 8 | Cutover | Full parity + Owner authorization | Operational change |

## 6. Completion and decommission criteria

A feature slice is migrated only when:
- it has an accepted design and implementation PR;
- tests cover success, empty, loading, unavailable, forbidden, conflict and retry as applicable;
- route/deep-link behavior is verified;
- backend authorization remains authoritative;
- no false success or cross-scope data leakage is possible;
- rollback path is documented.

The Vue application is eligible for retirement only when:
- every production-used route has a React replacement or an explicitly approved removal;
- data and auth/session compatibility is verified;
- users and operators have completed acceptance;
- monitoring shows stable operation over an Owner-defined observation window;
- no unresolved critical/high security or data-integrity findings remain;
- the Owner approves final route switch and later retirement separately.

---
This plan is a candidate, not an implementation authorization or production cutover approval.
