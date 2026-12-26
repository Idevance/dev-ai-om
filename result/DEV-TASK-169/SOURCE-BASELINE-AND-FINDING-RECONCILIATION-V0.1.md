# DEV-TASK-169 — Source Baseline & Finding Reconciliation V0.1

- Date: 2026-12-26
- Status: **SOURCE AUDIT / DESIGN INPUT — not an acceptance report**
- Task: [DEV-TASK-169](../../docs/开发/任务/DEV-TASK-169-React前端架构独立评审整改.md) · [Issue #58](https://github.com/Idevance/dev-ai-om/issues/58)
- Parent review: [DEV-TASK-165 Independent Architecture Review V0.1](../DEV-TASK-165/INDEPENDENT-ARCHITECTURE-REVIEW-REPORT-V0.1.md)
- Owner decisions: [OD-01…OD-04](../DEV-TASK-165/OWNER-DECISION-RECORD-V0.1.md)

## 1. Baseline pinning

| Repository | Branch / ref | Exact commit | Evidence and use |
|---|---|---|---|
| Idevance/dev-ai-om | main | `eeaa45a0437136f9780fbbae22205421732ccf36` (source snapshot before DEV-TASK-169 writes) | Current design decisions, task records, React UX V0.2, API capability map, HCI-01 |
| Idevance/ai-pm | master | `a226774d64a5c0af5de09beeec98c89343aa85c7` | Current Goal-chat API and backend implementation |
| Idevance/ai-pm | blob: `crates/pm-application/src/goal_chat/orchestration.rs` | `7d92b21de74d0e27d759d36ab651e01a44b93f5b` | Model JSON prompt, parser and metadata construction |
| Idevance/ai-pm | blob: `apps/pm-api/src/pm_goal_chat.rs` | Retrieved at master `a226774d...` | Goal-chat route table |
| Idevance/ai-pm | blob: `crates/pm-application/src/goal_chat/execution.rs` | `2c065b752e5906f736069f84772b664ce042416d` | Execution lifecycle and failure model |
| Idevance/ai-pm-frontend | main | `0d314bfbf97491f30b6f740fa915785c638d4109` | Existing Vue app baseline |
| Idevance/ai-pm-frontend | `src/router/index.ts` | `f76f9e4586a4d57588a6105865a398d6addde81f` | As-built route families and legacy deep links |
| Idevance/ai-pm-frontend | `src/router/navigation.ts` | `1eb83ace5e6b5e7193c77d6a25fa87292d28ef12` | Global / Product / Project navigation model |
| Idevance/ai-pm-frontend | `src/router/project-context.ts` | `7c65753bbc50afeff9945e2d84c11a560317160a` | URL-derived `project_id` carry rule |
| Idevance/ai-pm-frontend | `src/views/goalchat/GoalChatWorkbenchView.vue` | `697505bef2f16a7b204330ecc90c0a37bf47c155` | Goal-chat UI consumption and REST polling |
| Idevance/ai-pm-frontend | `src/api/goalchat.ts` | `0cb996ae7452b77f19fd0e5afa6bf9b698bd0c96` | Current client-side Goal-chat types |
| Idevance/ai-pm-frontend | `src/styles/tokens.css` | `a3ac80755f096ce2793d3289e89a566a9578c4ca` | Legacy semantic theme tokens |
| Idevance/ai-pm-frontend | `locales/en/shell.yaml` | Retrieved at main `0d314bfb...` | English locale asset |
| Idevance/ai-pm-frontend | `locales/zh-CN/shell.yaml` | `a541af40cf686cd578c504b0bffc0e69cbc49b67` | Simplified Chinese locale asset |
| Idevance/ai-pm-frontend | `package.json` | `88015a8aa3b397adbdb0ee4442a93df9980337f2` | Vue i18n, scripts and private SDK dependencies |
| Idevance/frontend | main | `1943af3de255cc8d052484d6cfa2ec4a38880a7e` | README-only baseline |
| Idevance/frontend | Draft PR #7 | `4182394dd457aabf7ac0ce89745a38639c5024da` | Existing React App Shell candidate; not merged, not modified here |
| Idevance/pc-platform | main | `5c623372496fa97e7eebe88aea4297ef202d4ab3` | Shared capability catalog |
 
**Freshness rule:** these are the verified snapshots used for this design pass, not a claim that they remain the live branch heads after this report. Before targeted independent review, re-fetch and record current refs; if any cited contract file changed, reconcile the delta before review.

## 2. R-01 source facts

### 2.1 Goal-chat model output and parser

Source: `ai-pm@a226774d...`, `crates/pm-application/src/goal_chat/orchestration.rs` (blob `7d92b21d...`).

The team lead prompt requests one JSON object with:
- `reply`: Markdown string;
- `goal_proposals[]`: title, description, background, expected_outcome (nullable);
- `subject_suggestions[]`: model-output action (`create` or `fork`), title, fork_message_sequence (nullable integer), reason. This vocabulary does not imply both operations exist: the current API supports fork only, while create is non-actionable for an existing Goal-chat.
- `output_drafts[]`: title, content, maturity (`draft` or `confirmed`), source_message_ids;
- `retain_action`: null or an Output retention request;
- `discovery_query`: null or a search query;
- `workspace_digest`: null or working-cognition data.

The parser accepts a JSON object when it contains a string `reply`; it does **not** perform full schema validation of every structured field. It extracts `retain_action` and `workspace_digest` into server-side fields, removes them from the metadata projection, and retains the remaining keys (including `discovery_query`) in `TeamEnvelope.structured`. Non-JSON, missing/non-string reply, or non-object output falls back to the raw text with an empty structured object. A string `reply` may be empty for the controlled discovery path.

Finalization persists:
- message content = `reply`;
- message metadata = `{"goal_chat_envelope": <structured object>}`;
- `retain_action` effects through server-side Output creation/retention;
- `workspace_digest` into Subject cognition state.

The client must therefore not expect `retain_action` or `workspace_digest` to be present in `metadata.goal_chat_envelope`.

### 2.2 Domain separation

The eight-kind `InteractionEnvelope` is a different legacy AI Conversation contract. Its storage key is `ai.conversation_message.metadata.envelope`; the Goal-chat path stores `goal_chat.message.metadata.goal_chat_envelope`. Goal-chat does not call the legacy envelope producer/validator. These types must not share a parser or be presented as one interchangeable wire protocol.

### 2.3 Current client consumption

At `ai-pm-frontend@0d314bfb...`, `GoalChatWorkbenchView.vue` reads the latest `team_reply` and obtains `metadata.goal_chat_envelope`; `goalchat.ts` declares optional arrays for Goal proposals, Subject suggestions and Output drafts. This is an existing consumption shape, not a backend-generated schema guarantee.

## 3. R-03 source facts

### 3.1 Approved decisions

- DEV-决策-025 blob `4b94868a00120ff8fa1204e2d336373e77425c99`:
  - Global `/projects` lists only Projects with no Product association or more than one Product association.
  - A Project associated with exactly one Product is reached through that Product, not the global Project list.
  - Global `/products` is a Product list only.
  - Project context is derived from URL `?project_id=`; no global current Project, no auto-select-first, no local persistence.
  - Preserve all `/project/*` routes and deep links.
- DEV-决策-026 blob `1907517e9dc9f98d5bde51dfeb8f74754272ec51`:
  - Adds a global first-level Intervention Inbox consuming tenant-level `GET /v1/pm/human-attention`; it is distinct from Product Harness Inbox and `/notifications`.
  - Replies deep-link to the existing per-Project intervention UI.
  - Product→Project dual context keeps existing group ordering/flat presentation and adds a Project-name disambiguation label.
  - The decision's implementation authorization is DEV-TASK-150 in the Vue repository; DEV-TASK-150 is currently Paused. This design inherits the approved product semantics but does not reactivate that implementation task or imply the React route is implemented.
- DEV-决策-020 remains the accepted four-zone Product IA. DEV-TASK-166 React V0.2 remains a design candidate pending revision to comply with OD-03=A (V1 Shell retained), independent UX review and Owner acceptance. DEV-TASK-167 PR #7 remains an unmerged implementation candidate. The Vue-to-React full migration direction is unchanged; this does not authorize implementation or retirement.

### 3.2 Vue route evidence

At `ai-pm-frontend@0d314bfb...`:
- `src/router/navigation.ts` defines Global, Product workspace and Project-scoped navigation groups.
- Product workspace paths use `/products/:productId` with Overview and `goal-chat`, `inbox`, `execution`, `resources`, `settings` children.
- Global navigation includes `/products`, `/projects`, `/personal`, `/notifications`, and a global Goal-chat entry.
- Project-scoped routes use the `/project/*` family. `project-context.ts` carries `?project_id=` across internal `/project/*` navigation only; explicit target query wins; leaving `/project/*` releases that context; `/project/create` is excluded.
- Goal-chat rich details use stable ID routes `/goal-chat/:goalChatId` and `/goal-chat/:goalChatId/outputs/:outputId`.
- Other observed route families include `/settings/*`, `/onboarding/*`, `/admin/*`, and `/feeds/*`. The route source contains 58 `/project` path entries in the reviewer's source inventory; preserve or explicitly redirect each live deep link rather than deleting a family wholesale.

## 4. R-06 source facts

At `ai-pm-frontend@0d314bfb...`:
- Locale assets are YAML under `locales/{en,zh-CN}/`, including shell labels and domain/feature namespaces.
- `package.json` uses `vue-i18n` and `@intlify/unplugin-vue-i18n`; scripts include `check:i18n` (namespace parity + hardcoded-string checks).
- The design token source is `src/styles/tokens.css` (blob `a3ac8075...`): semantic `--ws-*` variables, dark default at `:root`, light overrides via `[data-theme="light"]`, `color-scheme`, semantic success/warning/danger/info colors, and explicit contrast requirements. This is evidence of legacy semantics and token governance, not a mandate to copy the CSS file or the legacy Shell layout into React.
- React PR #7's `index.html` has `lang="en"`; navigation labels are hardcoded English in its initial shell. PR #7 is a separate unmerged implementation line. This Task may recommend an adaptation but does not edit it.

## 5. Finding reconciliation snapshot

| Finding | Original severity | Proposed disposition in DEV-TASK-169 | Owner dependency |
|---|---|---|---|
| R-01 | MAJOR | Corrected by Goal-chat-specific contract; separate legacy envelope appendix; strict client projection validation | None |
| R-02 | MAJOR | Owner decided OD-01=A: REST-first Alpha with conditional polling of the existing message read endpoint under explicit unknown-state and worker-readiness constraints | OD-01 |
| R-03 | MAJOR | Corrected by Product/Project URL and route architecture | None |
| R-04 | MAJOR | Owner decided OD-02=A: preserve Bearer/IAM refresh compatibility direction; security, lifecycle, origin topology and private SDK/CI verification remain mandatory gates | OD-02 |
| R-05 | MAJOR | Owner decided OD-03=A: retain V1 Shell including persistent Project-bound AI Chat; revise V0.2 candidate and independently UX-review | OD-03 |
| R-06 | MAJOR | Corrected by i18n/theme architecture decision | None |
| R-07 | MINOR | Corrected by telemetry/diagnostics policy proposal | None |
| R-08 | MINOR | Recorded as backend gap; current Goal Header trigger distinguished from unavailable Root Subject confirmation endpoint | No decision in this Task |
| R-09 | MINOR | Corrected by explicit Human Attention client responsibilities and Product/Tenant separation | None |
| R-10 | MINOR | Corrected by manual adapter DTO and error-body strategy | None |
| R-11 | MINOR | Corrected by protocol-consumer registration recommendation and repo baseline deliverables | Requires protocol registry update in governance; not a runtime implementation |
| R-12 | MINOR | Corrected by Project-scoped Resources and Goal-chat entry model | None |
| R-13 | MINOR | Corrected in revised source/evidence index; PR #7 and submission identifier normalized | None |
| R-14 | MINOR | Corrected by GoalChat-keyed runtime host and atomic Subject snapshot replacement | None |
| R-15 | NOTE | Owner decided OD-04=B: backend audit model and queryable/verifiable evidence are Connected Alpha prerequisites for protected writes; separate backend task required, not authorized by this decision | OD-04 |
| R-16 | NOTE | Corrected: Vditor remains optional; separate trusted editor and untrusted read-only rendering | None |
| R-17 | NOTE | Record audit SSE query-token exception; React must not use it for Goal-chat generation | None |
| R-18 | NOTE | Corrected by carrying forward DEV-REVIEW-144 and DEV-REVIEW-145 handoff findings | None |
| R-19 | NOTE | Corrected by defining cross-app deep-link handoff; availability is a migration limitation, not a React write capability | None |
| R-20 | MINOR | Corrected: legacy envelope interaction writeback is not Human Gate; recorded != business effect | No decision in this Task; keep backend gap visible |

This table records a remediation proposal and evidence plan. It does not change the independent review's severity labels or close findings; only the independent reviewer may confirm closure.


## Owner decision synchronization — 2026-12-26

The Owner Decision Record now contains all four decisions: OD-01=A, OD-02=A, OD-03=A and OD-04=B. This source reconciliation must be read with those decisions, not its original pending-state snapshot. In particular, OD-03 preserves the V1 Shell while the long-term migration target remains React `Idevance/frontend` and the Vue `Idevance/ai-pm-frontend` remains a migration source to be retired only after governed migration and acceptance. OD-04 establishes a backend audit prerequisite for relevant protected Goal-chat writes before Connected Alpha; a separate backend task is required. No implementation authorization is implied.


## CR-02 source reconciliation addendum — Subject suggestions

The model prompt at `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7`, `crates/pm-application/src/goal_chat/orchestration.rs` (blob `7d92b21de74d0e27d759d36ab651e01a44b93f5b`), permits `subject_suggestions[].action` values `create` and `fork`. That is a model-output vocabulary, not proof that both actions have REST support. The API router at `apps/pm-api/src/pm_goal_chat.rs` (blob `5fb714c51b4a559aa7e5278d955b15c645934888`) registers `POST /v1/pm/goal-chats/{goal_chat_id}/subjects` to `fork_subject`. `ForkSubjectRequest` at `crates/pm-application/src/goal_chat/mod.rs` (blob `142533750b448e6cbb3b8e14869c1ba14b9d82b2`) requires `parent_subject_id` and `fork_message_id`. Therefore only a fully resolved `fork` suggestion can invoke this route; `create` is unsupported for an existing Goal-chat and must remain non-actionable. Root Subject initialization is part of Goal-chat creation. This addendum corrects the earlier overly broad statement that user confirmation alone could fulfill either suggestion action.

## CR-04 source-derived mutation inventory

The exact route registration is pinned to `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7`, `apps/pm-api/src/pm_goal_chat.rs` blob `5fb714c51b4a559aa7e5278d955b15c645934888`. The Goal-chat contract lists every mutating route found at that baseline as a provisional inventory. The separate backend audit task must classify each route as protected/non-protected, discover any additions at its own baseline, and independently accept the final inventory before any relevant protected write is enabled in Connected Alpha. No current audit coverage is asserted.
