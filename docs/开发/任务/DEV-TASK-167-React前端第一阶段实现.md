# DEV-TASK-167 — Idevance React 前端第一阶段实现（Bootstrap + App Shell）

- Task ID: `DEV-TASK-167`
- Type: **IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION**
- Status: **Paused — Blocked（Owner 前端线暂停令，[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md)，2026-12-27）**——Phase 1 交付（App Shell）已合并 frontend main（冻结事实 2026-12-27：PR #7 MERGED）；独立评审与 Owner 验收未完成即冻结
- Owner authorization: 2026-12-26，用户明确「授权你可以修改代码，启动实现」；**2026-12-27 该授权随 DEV-决策-031 暂停令转为 Suspended**——恢复须 Owner 明确决定
- Implementation repository: [Idevance/frontend](https://github.com/Idevance/frontend)
- Governance issue: [#56](https://github.com/Idevance/dev-ai-om/issues/56)
- Design baseline: [React-native interaction model V0.2](../../设计/React前端原生交互模型与体验方向-V0.2.md)
- Goal-chat UI baseline: [HCI-01 Goal-chat UI V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md)
- Related architecture task: [DEV-TASK-165](DEV-TASK-165-React前端架构与迁移设计.md), currently Ready / architecture design not yet delivered.
- Related UX task: [DEV-TASK-166](DEV-TASK-166-React前端交互设计.md), design candidate V0.2 delivered; independent UX review pending.

## 1. Objective

建立 Idevance React + TypeScript 新前端的第一阶段可运行工程与产品工作台骨架。React 独立设计和实现，不复制旧 Vue 页面、组件、Pinia stores 或 Vue Router 结构。

## 2. Phase 1 scope

1. React + TypeScript application bootstrap and reproducible package/build scripts.
2. Vite-based local development and production build.
3. Light navigation + single main canvas App Shell.
4. Product Overview as default route.
5. Four accepted product areas and routes: Goal-chat, Harness Inbox, Execution, Resources.
6. Product context selector shell (only honest placeholder until Product API/auth integration is approved).
7. Settings as a separate entry.
8. Goal-chat initial Conversation-only state, consistent with HCI-01; no fabricated Subject or conversation.
9. Responsive desktop/tablet/mobile layout.
10. Keyboard navigation, focus visibility, semantic landmarks and reduced-motion support.
11. Page-level Loading / Empty / Unavailable / Not connected states as appropriate.
12. README, local development guide, CI, lint/typecheck/test/build baseline.

## 3. Technical decisions for this slice

- React + TypeScript: Owner fixed.
- Vite: selected as minimal React build/dev tool; no SSR requirement evidenced for this private authenticated product shell.
- React Router: route-level deep links and browser history are required by TB-015 and V0.2.
- CSS custom properties + CSS Modules (or plain scoped CSS): avoid early component-library and styling-framework lock-in while visual direction stabilizes.
- No global state library in Phase 1; local state and URL own only the state they need. Product/auth/server state waits for API architecture.
- No TanStack Query until real server-state integration is introduced.
- No AI SDK, streaming adapter, event bus or state-machine library until DEV-TASK-165 verifies the actual backend transport and lifecycle contracts.
- Testing uses Vitest + Testing Library for component/route behavior; browser E2E is deferred until a runnable deployment/preview environment exists, but the architecture must not block it.
- Exact package versions and lockfile must be pinned by the implementation, not floating latest ranges.

These are bounded Phase 1 decisions, not a claim that DEV-TASK-165's full architecture selection matrix is complete. Record any deviation with evidence.

## 4. Non-goals / stop boundaries

- No Vue code copy or conversion.
- No real backend API calls, authentication implementation, Goal-chat message POST, SSE/WebSocket, Tool Calling, Human Attention write actions, approvals or execution controls in this phase.
- No mock business records presented as real. If a visual preview fixture is used, label it explicitly as preview data.
- No backend, protocol, database, deployment, production route or old Vue changes.
- No merge, release or deployment authorization. PR merge remains a separate Owner gate.
- Do not claim UX acceptance or architecture acceptance; both reviews remain separate.

## 5. Acceptance criteria

- [ ] Clean checkout can install dependencies from committed lockfile using frozen/CI mode.
- [ ] Development server starts and production build succeeds.
- [ ] TypeScript strict check succeeds.
- [ ] Unit/component tests pass.
- [ ] App loads at Product Overview and all four primary routes are deep-linkable.
- [ ] Navigation uses semantic landmarks, keyboard operation and visible focus.
- [ ] Goal-chat first visit shows Conversation-only initial state and does not invent a Goal/Subject.
- [ ] No permanent AI Chat rail or permanent Context Panel is present.
- [ ] Responsive layout works without compressing desktop columns into unusable mobile columns.
- [ ] Empty / Not connected / Unavailable are distinct and honest; no fabricated API data or fake action success.
- [ ] CI runs install, lint, typecheck, tests and production build.
- [ ] PR documents decisions, screenshots or equivalent visual evidence, test results and known limitations.
- [ ] Independent review has no open Blocker/Major findings before Owner acceptance.

## 6. Execution plan

- P0: create initial repository metadata commit in the otherwise empty repository.
- P1: implement App Shell, routes, Overview and Goal-chat initial state on a feature branch; create draft PR.
- P2: run CI, fix defects, accessibility/responsive checks, independent review.
- P3: submit evidence for Owner acceptance. Do not merge without explicit authorization.

## 7. Authorization

Owner's explicit 2026-12-26 instruction authorizes implementation in `Idevance/frontend` for this Phase 1 scope, including source, dependencies, configuration, tests and CI. It does not authorize modifying any other repository, merging, deploying, publishing, or replacing the Vue application.

## 8. Status log

- 2026-12-26: Activated after explicit Owner implementation authorization. Governance issue #56 created. Initial repository baseline commit `1943af3de255cc8d052484d6cfa2ec4a38880a7e` created on `main` (README only). Current branch `feat/dev-task-167-app-shell-release-candidate` HEAD `4182394dd457aabf7ac0ce89745a38639c5024da`; Draft PR #7: https://github.com/Idevance/frontend/pull/7. The tested dependency graph was locked by CI and committed as `ef027ebb90ea18d0abd16c6e31f4c4654231cfc4` (`package-lock.json`, 83,505 bytes, lockfileVersion 3). Final PR #7 CI runs `51928096855` and `51928100367` both completed success: npm ci, Biome lint, TypeScript strict typecheck, Vitest/Testing Library, production build. Earlier PRs #1–#6 were superseded and closed unmerged after iterative CI remediation. Independent review and Owner acceptance remain pending; no merge/deployment.

## Status log — 2026-12-27（暂停登记）

- **Paused by Owner decision**（[DEV-决策-031](../决策/DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) D31-1）：React 前端线暂停。Status In Progress → **Paused / Blocked**；Authorization（2026-12-26 实现授权）→ **Suspended**；恢复须 Owner 明确决定。
- 冻结事实修正（gh 2026-12-27）：PR #7 实际状态为 **MERGED**；§8 中「Draft PR #7 open, not merged」为冻结前过期记录，如实取代。独立代码评审、视觉跨设备走查与 Owner 验收在暂停前未完成，全部冻结；App Shell 交付保留为证据。
- Actor: 项目控制会话（治理登记；本条不产生实现授权）。
