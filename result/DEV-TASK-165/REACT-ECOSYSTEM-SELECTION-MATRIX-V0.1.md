# React Ecosystem Selection Matrix V0.1

- Task: DEV-TASK-165
- Status: **DESIGN CANDIDATE / INTERNAL COORDINATOR DRAFT**
- Version check date: 2026-12-26
- Review: Independent architecture review NOT RUN; Owner acceptance PENDING.

## 1. Selection principles

- React + TypeScript are Owner-fixed.
- Continue Phase-1 choices already present in DEV-TASK-167 where sound; do not churn a working App Shell merely to reopen selection.
- Add only dependencies that solve a concrete requirement in a connected vertical slice.
- Separate server cache, local UI state, URL state and Goal-chat runtime state.
- Avoid a vendor-specific AI SDK until backend transport semantics exist.
- Check TB-016 shared capabilities before introducing replacements.

## 2. Recommended baseline

| Concern | Recommendation | Current evidence / candidate version | Alternative considered | Decision |
|---|---|---|---|---|
| UI framework | React | react@19.3.1, react-dom@19.3.1 in DEV-TASK-167 PR candidate | Vue 3 | Owner-fixed; new repository is greenfield |
| Language | TypeScript | 7.1.2 in PR candidate | JavaScript | Owner-fixed TypeScript |
| Build | Vite | 8.4.6 + @vitejs/plugin-react@6.4.0 | Next.js / Rspack | Continue Vite; no SSR requirement established; avoid framework/server deployment complexity |
| Router | React Router | 8.5.5 in PR candidate | TanStack Router | Continue current route implementation; deep links and route-level details are required. Re-evaluate only if typed route search requirements materially exceed React Router |
| Server state | TanStack Query | Recommend @tanstack/react-query@5.108.10 (npm latest observed 2026-12-26) | RTK Query; Router loaders alone | Add when first API slice begins; strong query cache, invalidation, cursor pagination, cancellation and polling without coupling to router |
| Client/global state | No global store initially | React local state + URL + scoped reducers | Zustand / Redux Toolkit / Jotai | No cross-feature client-owned state requirement currently justifies another store |
| State machine | Explicit reducers and typed transitions | Native TypeScript discriminated unions | XState 5 | Avoid XState until measured workflow complexity requires visual/statechart tooling; runtime remains explicit and testable |
| AI SDK | None in V1 foundation | No verified Goal-chat stream endpoint | Vercel AI SDK, LangChain, provider SDKs | Do not adopt an SDK that assumes unsupported transport or introduces provider-specific message state; add a narrow adapter only after backend contract exists |
| UI primitives | React Aria Components | Recommend react-aria-components@1.23.0 | Radix Primitives; full design system such as MUI/Ant | React Aria offers accessible, adaptive, styleable components and built-in internationalization; use selectively, retain product visual tokens |
| Styling | CSS custom properties + CSS Modules or feature-scoped CSS | Existing Phase-1 CSS variables/single stylesheet | Tailwind; CSS-in-JS | Continue current minimal approach; extract tokens and modules only when shared patterns emerge |
| Forms | Native form semantics + Zod at untrusted boundaries | Recommend zod@4.6.7 where runtime validation is needed | React Hook Form + Yup; Valibot | Avoid a form framework until complex forms appear. Do not use Zod as a competing source for backend DTOs; prefer backend-generated schemas |
| Markdown | Vditor, lazy-loaded behind an adapter | TB-016 optional available capability cap-6d5f41aa; upstream vditor@4.0.1 | react-markdown + remark plugins | Reuse the existing cross-framework JS capability for Markdown editing/rendering after React wrapper and asset/CSP/XSS verification; do not create a second renderer without reason |
| Unit/component tests | Vitest + Testing Library | vitest@5.1.2, @testing-library/react@16.3.3 in PR candidate | Jest + Enzyme | Continue; same Vite toolchain, modern React testing semantics |
| Browser E2E | Playwright | Recommend @playwright/test@1.66.1 when first real workflow lands | Cypress | Add for deep links, responsive and cross-browser workflows; do not make backend-dependent E2E a prerequisite for Standalone tests |
| Lint/format | Biome | @biomejs/biome@2.6.12 in PR candidate | ESLint + Prettier | Continue one tool for current TS/JSX baseline; reassess only if a required plugin rule is unavailable |
| CI | GitHub Actions | Existing PR workflow candidate | External CI | Continue; frozen lockfile, lint, typecheck, tests, build; add separate browser E2E job |

## 3. Rationale and trade-offs

### 3.1 Vite over an SSR framework

The application is an authenticated AI-PM workspace whose first requirements are deep links, responsive client interaction and API-backed state. No public SEO, server rendering, server actions or server-side data authority has been established. Vite keeps deployment and runtime simple. Reconsider SSR only with a documented product/performance requirement.

Vite 8 is stable and the Vite release page documents active 8.4 patch support. DEV-TASK-167 pins 8.4.6. Sources: [Vite 8 release](https://vite.dev/blog/announcing-vite8.html), [Vite release policy](https://vite.dev/releases).

### 3.2 React Router over TanStack Router

React Router 8.5.5 is already selected in the App Shell candidate and has active release notes dated 2026-12-16. It is adequate for route-level deep links and nested layouts. TanStack Router has stronger integrated typed search-state ergonomics, but switching now would add churn without an identified blocker. Do not use both.

Sources: [React Router 8.5.5 npm](https://www.npmjs.com/package/react-router), [React Router changelog](https://reactrouter.com/changelog), [TanStack Router npm](https://www.npmjs.com/package/@tanstack/react-router).

### 3.3 TanStack Query for server state

React Router owns navigation and route identity; TanStack Query owns server cache lifecycle, refetch/invalidation, cursor pages and background refresh. Do not also put server data in a global client store. Query keys must include the relevant tenant and domain identity; clear caches on logout or tenant switch. Mutations must reconcile with authoritative server responses and preserve idempotency/conflict semantics.

Observed latest version on 2026-12-26: 5.108.10. The package describes transport-agnostic caching, pagination, cancellation and polling. Sources: [npm package](https://www.npmjs.com/package/@tanstack/react-query), [React docs](https://tanstack.com/query/latest/docs/framework/react).

### 3.4 React Aria over Radix

React Aria Components is the recommended single primitive layer because the product requires keyboard/screen-reader support, adaptive desktop/mobile interactions, localization and custom visual styling. Use only the components needed. Radix is a credible alternative with unstyled WAI-ARIA primitives and focus management, but do not install both as parallel systems.

Observed React Aria release v1.23.0 dated 2026-12-02. Sources: [React Aria releases](https://react-aria.adobe.com/releases/), [npm package](https://www.npmjs.com/package/react-aria-components), [Radix accessibility and primitives](https://www.radix-ui.com/primitives/docs/overview/introduction).

### 3.5 State and orchestration

The current shell has no server data and no cross-feature state. Keep local state and URL state. When Goal-chat becomes real, use a per-session reducer/event journal with explicit event types. Do not introduce XState solely because a workflow has states; add it only if concurrent tool orchestration, recovery or visualization complexity demonstrates a need.

### 3.6 AI SDK boundary

Do not add Vercel AI SDK, LangChain or provider SDK in the shell phase. The AI-PM Goal-chat router currently exposes REST message operations and returns a message plus execution reference. No Goal-chat-specific SSE/WebSocket stream has been verified. An SDK could impose a message/event protocol that the backend does not provide. The runtime should own normalized app events and a replaceable transport adapter.

### 3.7 Markdown and shared capability reuse

TB-016 catalog entry cap-6d5f41aa marks Vditor as optional and available. Reuse it lazily through a React adapter for Markdown editing/rendering if its accessibility, asset handling, CSP and HTML sanitization pass. Do not introduce a second Markdown renderer by default. If Vditor proves unsuitable, record the evidence and seek the catalog/Owner-approved alternative.

### 3.8 User display name is not an ordinary library choice

TB-016 entry cap-e0729d5b is available/prefer_reuse. Its existing implementation is Vue-only and accepts PM principal_id, not IAM user_id. React must not create a competing name lookup/cache. Ask the capability owner for a framework-neutral contract/package or approved React adaptation. Until then, consume a server-provided authoritative name hint where present; otherwise do not fabricate a person name.

## 4. Compatibility and version policy

- Exact-pin direct dependencies and commit the lockfile.
- Use the Node engine already declared by the implementation candidate (^22.12.0 || >=24.0.0); CI should test the chosen supported LTS line.
- Upgrade dependencies in isolated PRs with lockfile diff, audit, typecheck, tests and build.
- Do not copy dependency versions from the Vue repository without React compatibility review.
- No dependency selection in this document authorizes changing DEV-TASK-167 code; any implementation change follows its own PR and review.

## 5. Shared-capability register (TB-016)

| Catalog entry | Constraint/status | React decision |
|---|---|---|
| cap-90d6c534 Cross-program protocol first | mandatory / available | Apply TB-006; check exact protocol before every cross-repo integration |
| cap-e0729d5b User display name | prefer_reuse / available | Do not duplicate resolver; request React-compatible reuse path |
| cap-6d5f41aa Vditor Markdown | optional / available | Reuse if React wrapper/security/accessibility checks pass |
| cap-46c5a873 API Gateway | prefer_reuse / available | Use environment-provided gateway route; no hardcoded base URL; exact route protocol still incomplete |
| cap-d4a62b08 IAM identity | prefer_reuse / available | Reuse identity authority/approved browser session path; distinguish IAM user_id from PM principal_id |
| cap-88f0d216 Audit service | prefer_reuse / available | Browser should consume AI-PM-authorized audit/read projections; do not call service directly without protocol/auth design |
| cap-5c1f8a92 Notification service | prefer_reuse / available | Use service only via approved AI-PM/platform consumer contract; no browser direct integration assumed |
| cap-31e97c4a Token service | prefer_reuse / available | Service-to-service only; never put Bootstrap Token / Service JWT exchange in browser code |
| cap-7b3d90ef File service | prefer_reuse / available | Use approved browser-facing upload/download contract; do not invent direct service calls |
| cap-2e84b7c1 File SDK | mandatory / available | Rust service SDK; not a browser package; applicable to server implementation only |
| cap-9f21a3d5 Shared outbound HTTP | mandatory / available | Rust service transport; not a browser fetch client; applicable to server implementation only |

## 6. Evidence and version sources

All npm versions above are observed current tags on 2026-12-26 unless explicitly stated as the current DEV-TASK-167 PR candidate. These are selection evidence, not a lockfile or an instruction to update dependencies.

- [React Router 8.5.5](https://www.npmjs.com/package/react-router)
- [TanStack Query 5.108.10](https://www.npmjs.com/package/@tanstack/react-query)
- [React Aria Components 1.23.0](https://www.npmjs.com/package/react-aria-components)
- [Zod 4.6.7](https://www.npmjs.com/package/zod)
- [Vditor 4.0.1](https://www.npmjs.com/package/vditor)
- [Vitest 5.1.2](https://www.npmjs.com/package/vitest)
- [Playwright 1.66.1](https://www.npmjs.com/package/@playwright/test)
- [Vite release policy](https://vite.dev/releases)

---
Recommendations remain subject to independent architecture review and Owner acceptance.
