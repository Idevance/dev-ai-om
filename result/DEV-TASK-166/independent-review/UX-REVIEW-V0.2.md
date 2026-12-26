# DEV-TASK-166 — Independent UX Review V0.2

- Review date: 2026-12-26
- Repository: `Idevance/dev-ai-om`
- Review target: DEV-TASK-166 V0.2 design candidate
- Verdict: **BLOCK**
- Review mode: static document / source-contract review; no browser, assistive-technology, runtime or API integration test was performed.

## 1. Reviewer identity and independence

Reviewer: **ChatGPT (OpenAI), GPT-6**, acting as a simulated Principal UX Architect / Product Interaction Reviewer for this review.

I did not author or edit the DEV-TASK-166 candidate, the Owner Decision Record, the V1 Shell baseline, the Product-centric IA, HCI-01, the API Capability Map, or the DEV-TASK-165 architecture candidate. I did not participate in their design, implementation or remediation within the reviewed work.

**Independence limitation:** this is an independent analytical pass in this conversation, not a genuine third-party human review, accredited accessibility audit, or externally accountable reviewer attestation. It must not be represented as such. No candidate or application files were modified during the review.

## 2. Exact source pins and retrieval record

The review brief was read first at:

- `dev-ai-om@7e394f049d4294154d1d6aca87065888c83a2986`
- Path: `result/DEV-TASK-166/INDEPENDENT-UX-REVIEW-BRIEF-V0.2.md`
- Retrieved blob SHA: `c7221f15714fe2ba1cadddac15d19cd64e1b68c7`

The following exact blob SHAs from the brief were fetched and inspected. No newer revision was substituted.

| Source | Exact pin from brief | Retrieval / review result |
|---|---|---|
| React-native interaction model V0.2 | `a29d676144fa2e0b31b2b69062777059fe9f444e` | Retrieved; inspected sections 1–9 and interaction rules |
| Core page wireframes V0.2 | `b2a33375ba934b52e9ad07b37d9ab2024110612f` | Retrieved; all 13 sections/headings inspected |
| Interaction state matrix V0.1 | `fdf7d3b30a78476c28e558090448942dcb7e9569` | Retrieved; all 10 sections inspected |
| API Capability Map V0.1 | `24f7133c32e7b5b364c9349f5765790bd7ba852e` | Retrieved; all major capability and gap sections inspected |
| Owner Decision Record V0.1 | `955ef718f39ad1948c2c5f94865f8598e2aaed74` | Retrieved; OD-01…OD-04 inspected |
| Owner-confirmed V1 Shell | `daf726de368803e78968a49a985f36575af54237` | Retrieved; four-region, Focus Mode, Context Panel and safety rules inspected |
| Accepted Product-centric IA V0.2 | `23bbce150cb7617e16231e6ca7d8d9883fb1bf9a` | Retrieved; IA, Project role, Resources and capability-gap sections inspected |
| HCI-01 Goal-chat UI V1.0 | `c56d8ede2666d95c8efbadb3ddf113c2fd09b99d` | Retrieved; full interaction specification and journeys inspected |
| OwnerScope reconciliation proposal | `2771d550e9d76216b89da29efe325847df7692c4` | **Could not retrieve this exact blob** (GitHub blob fetch returned NOT_FOUND). The V0.2 interaction model and brief describe the proposal's mapping, but this proposal itself is not claimed as inspected. |
| DEV-TASK-165 architecture candidate V0.1 | `5662ed4d4e9615373531df71ec9faa7ce0f5ec36` | Retrieved; inspected, including explicit no-rail statement |
| DEV-TASK-165 archive README | `a05ecf5814e04334f2bec53a90e1ab0aec391b9e` | Retrieved; inspected, including cross-task consistency/status |
| Backend OwnerScope source | `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7` | Re-fetched exact commit and `apps/pm-api/src/pm_goal_chat.rs`; file blob `5fb714c51b4a559aa7e5278d955b15c645934888`. Confirms parsing of mutually exclusive `project` / `product` OwnerScope and exact-scope service authorization. |

**Pin integrity limitation:** the OwnerScope proposal blob was not available through the exact pinned retrieval. That gap reduces confidence in the proposal-specific assessment and is recorded rather than silently replaced. The other sources above were read at the exact pins specified in the brief.

## 3. Executive judgment

**BLOCK — do not submit this candidate package for Owner acceptance yet.**

The DEV-TASK-166 V0.2 interaction model and wireframes have made a material correction: they explicitly restore the four-region V1 Shell and preserve a persistent Project-bound AI Chat region. Their proposed separation of Product-owned Goal-chat in Main Area from Project-owned Goal-chat in the persistent Chat region is conceptually coherent with the backend's mutually exclusive OwnerScope model.

However, the overall DEV-TASK-165 / DEV-TASK-166 package is not governance-coherent:

1. The exact DEV-TASK-165 architecture candidate and its archive README still explicitly reject the global persistent Chat rail. This directly contradicts binding OD-03=A and the V1 Shell. The architecture candidate is unaccepted and cannot override the Owner Decision Record.
2. OD-04=B makes backend audit capability a Connected Alpha prerequisite for protected Goal-chat writes. The UX candidate presents/defines protected actions (including Goal confirmation, Output retention and Domain Object activation) without making that hard release gate and its disabled/unavailable interaction state explicit.
3. The brief's OwnerScope reconciliation proposal could not be independently inspected at its exact blob pin. Its mapping is visible in the UX candidate, but proposal-specific assumptions cannot be validated.
4. Responsive and accessibility requirements are stated as intentions, not demonstrated outcomes. The review has no rendered implementation or hands-on assistive-technology evidence.

The UX candidate itself is substantially improved and is **not rejected for removing the Chat rail**; it no longer does so. The block is driven by the unresolved joint architecture contradiction, the binding audit gate, and missing verification evidence.

## 4. Findings

### F-166-01 — DEV-TASK-165 architecture still removes a binding Shell region

- **Severity:** BLOCKER
- **Exact documents / sections:**
  - DEV-TASK-165 Architecture Design V0.1, §1 Executive recommendation.
  - DEV-TASK-165 archive README, §3 Architecture input reconciliation.
  - Binding Owner Decision Record V0.1, §5 OD-03.
  - Owner-confirmed V1 Shell, §2 Global layout.
- **Evidence:**
  - DEV-TASK-165 §1: “No global persistent Chat rail.”
  - Archive README §3 repeats: “No global persistent Chat rail”.
  - OD-03=A says the confirmed V1 Shell continues to include the persistent Project-bound AI Chat region and DEV-TASK-166 V0.2 does not replace it.
- **User impact:** Users would receive conflicting product structures depending on which design document an implementation team follows. Project-bound conversations could be omitted, hidden behind navigation, or incorrectly folded into Product Goal-chat.
- **Product / architecture impact:** App Shell region ownership, cross-route state ownership, and the mapping of Project-owned Goal-chat have incompatible architectural premises. A UI-only interpretation cannot repair an architecture that explicitly excludes the required region.
- **Required remediation:** Architecture owner must revise the DEV-TASK-165 candidate and archive README to adopt the four-region V1 Shell: Navigation, Main Area, persistent Project-bound AI Chat, Context Panel. Preserve Focus Mode state restoration. Re-run architecture consistency review against the revised exact pins.
- **Owner adjudication required:** No new adjudication is needed to retain the rail; OD-03=A is binding. Owner acceptance of the corrected architecture candidate remains required.
- **Status:** Contradictory.

### F-166-02 — OD-04=B protected-write audit gate is not operationalized in the UX candidate

- **Severity:** BLOCKER
- **Exact documents / sections:**
  - Owner Decision Record V0.1, §6 OD-04.
  - React-native interaction model V0.2, §§5.1, 5.2 and 5.3.
  - Core page wireframes V0.2, §§3, 5 and 6.
  - API Capability Map V0.1, §§2 and 8.
- **Evidence:**
  - OD-04=B: audit capability is a Connected Alpha prerequisite; protected Goal-chat writes are blocked until the backend audit model and queryable, verifiable audit evidence pass independent review/acceptance.
  - UX candidate describes explicit Goal confirmation, Output retain and Domain Object activation flows, but does not define a common audit-readiness gate, blocked state, or user feedback for these protected writes.
  - API Capability Map records Goal-chat APIs and actions, but the existence of a write route does not establish that the required audit capability exists.
- **User impact:** A user may be offered an action that appears available even though governance prohibits opening that protected write in Connected Alpha. A successful API response could also be mistaken for an audited action.
- **Product / architecture impact:** UI capability visibility may diverge from release authorization. This is a governance failure, not merely missing helper text.
- **Required remediation:** Add an explicit capability/release gate for each affected protected write. Until backend audit evidence is verified, the UI must not expose an actionable control or claim audit completion; it should show a truthful unavailable/blocked explanation. Map each operation to its server-provided audit evidence without inventing client-side audit records. Reconcile the gate with backend audit contract and acceptance evidence.
- **Owner adjudication required:** No; OD-04=B is binding. Backend design/implementation and separate authorization are still required.
- **Status:** Missing / documented prerequisite not evidenced as implemented.

### F-166-03 — OwnerScope reconciliation proposal exact pin was not inspectable

- **Severity:** MAJOR
- **Exact documents / sections:**
  - Review brief V0.2, §2 and §4.
  - React-native interaction model V0.2, §3 “OwnerScope 与 Shell 区域映射”.
  - State matrix V0.1, §0.
  - OwnerScope reconciliation proposal, exact blob `2771d550e9d76216b89da29efe325847df7692c4`.
- **Evidence:**
  - The brief says the proposal maps Project-owned Goal-chat to the persistent Project-bound Chat and Product-owned Goal-chat to Product Goal-chat in Main Area, with separate aggregates.
  - The interaction model repeats this mapping and says no Project↔Product ownership inference, transfer, merge or copy.
  - The exact proposal blob fetch returned NOT_FOUND; it was not silently replaced.
- **User impact:** The intended mental model appears clear in the UX candidate, but any additional proposal-specific routing, scope-switching or identity assumptions have not been independently verified.
- **Product / architecture impact:** The most important cross-scope reconciliation artifact is absent from the evidence set actually reviewed. This prevents a complete three-way comparison between proposal, UX and backend contract.
- **Required remediation:** Restore or identify the exact proposal blob/path and re-run the narrow comparison. Do not substitute a newer proposal without recording a new review baseline.
- **Owner adjudication required:** Only if the recovered proposal or backend semantics introduce a product decision not already covered by OD-03 and the binding scope rules.
- **Status:** Missing evidence; proposal-specific claims unverified.

### F-166-04 — Product / Project Goal-chat distinction is structurally sound but needs persistent scope cues

- **Severity:** MAJOR
- **Exact documents / sections:**
  - Interaction model V0.2, §3 “OwnerScope 与 Shell 区域映射” and §5 Goal-chat.
  - Core page wireframes V0.2, §§0–4.
  - State matrix V0.1, §0.
  - Backend `pm_goal_chat.rs` at the exact commit pin.
- **Evidence:**
  - UX candidate places Project-owned Goal-chat only in persistent Project-bound AI Chat and Product-owned Goal-chat in Main Area.
  - State matrix requires two independent scopes and forbids shared Subjects, messages, Execution, Outputs, Context or History.
  - Backend `parse_owner_scope` maps `project` to `OwnerScope::Project(id)` and `product` to `OwnerScope::Product(id)`; route comments state exact-scope service authorization and 404 for inaccessible scopes.
- **User impact:** If a user navigates rapidly between Product and Project, a subtle or transient scope label can still cause a wrong-context message or mistaken belief that the two chats are the same discussion.
- **Product / architecture impact:** Scope isolation is a server invariant, but the UI must make the active owner visible at the point of reading and sending. A shared visual component must not imply shared aggregate identity.
- **Required remediation:** Keep an always-visible, text-labelled scope identity adjacent to the conversation title and composer (e.g. “Product Goal-chat · [Product]” vs “Project AI Chat · [Project]”). On scope switch, use a clear transition and rebind all dependent data atomically. Confirm deep links encode scope identity without treating route parameters as authorization. Add negative tests for stale cache and cross-scope leakage.
- **Owner adjudication required:** No, provided the mutually exclusive OwnerScope contract remains unchanged.
- **Status:** Documented but unverified in a rendered UI.

### F-166-05 — Goal-chat REST-first recovery needs precise unknown-outcome and idempotency UX

- **Severity:** MAJOR
- **Exact documents / sections:**
  - Owner Decision Record V0.1, §3 OD-01.
  - Interaction model V0.2, §§5.2–5.3.
  - State matrix V0.1, §§1–2.
  - Core page wireframes V0.2, §§2–6.
- **Evidence:**
  - OD-01=A requires existing-message-read polling at 2500ms initial interval, pause while page hidden, backoff on failure, no streaming/progress/cancel claims, one in-flight submission per Subject, and neutral “unknown / waiting for reply” after uncertain refresh/reconnect.
  - State matrix says retry must reuse the same idempotency key, preserve draft on network failure, and not infer execution state.
  - The API map says the Goal-chat router has no independent SSE/WebSocket generation stream and no per-generation cancel endpoint.
- **User impact:** After a lost response to POST, a user needs to know whether retry is safe. If the UI generates a new idempotency key after refresh or labels an uncertain request as failed, it can create duplicate or misleading interactions.
- **Product / architecture impact:** The state model is directionally correct but does not fully specify durable recovery of the idempotency key and submission identity across refresh, browser restart or multiple tabs. “Unknown” must be a stable state, not an indefinite spinner.
- **Required remediation:** Specify where the original submission key and client correlation identity survive refresh; define the exact lookup/reconciliation sequence before retry; preserve the original key for a replay of the same logical submission; provide an explicit “still waiting / check again / safely retry only when confirmed not accepted” path. Do not add an unsupported execution endpoint. Apply OD-01 wording exactly, including worker-enabled deployment prerequisite.
- **Owner adjudication required:** No, OD-01=A is binding. Any request to add API or relax the limitation requires separate authorization.
- **Status:** Partially documented; recovery details unverified.

### F-166-06 — Inbox deadline semantics are correct in principle but the 120-second rule needs an explicit contract-gap path

- **Severity:** MAJOR
- **Exact documents / sections:**
  - Interaction model V0.2, §6 Harness Inbox.
  - State matrix V0.1, §5.
  - API Capability Map V0.1, §3.
- **Evidence:**
  - UX says show deadline only when `deadline_at` exists; approval deadline may be null; waiting-since is not a deadline.
  - API map states the accepted default human-intervention timeout is 120 seconds where applicable, while Human Attention DTO `deadline_at` is nullable and approval has no deadline column.
  - API map explicitly says if an applicable `interaction_required` item lacks `deadline_at`, record a read-model/accepted-rule contract gap; do not synthesize a deadline in the client.
- **User impact:** Users may miss a time-sensitive request if the applicable server deadline is absent; inventing a countdown would be equally harmful.
- **Product / architecture impact:** The UI must expose the discrepancy as a backend contract gap, not conceal it as ordinary “no deadline”. Approval and waiting must remain distinct.
- **Required remediation:** Distinguish “no deadline applies” from “deadline expected but not returned” using server-provided interaction type/rule metadata. If the server cannot identify applicability, show no countdown and record the limitation for backend resolution. Do not apply 120 seconds to approvals or waiting items.
- **Owner adjudication required:** No, the design must follow the accepted rule and current server facts; a change to the timeout policy would require Owner decision.
- **Status:** Documented but capability-dependent.

### F-166-07 — Resources semantics correctly avoid fake providers, but mapping and completeness remain unverified

- **Severity:** MAJOR
- **Exact documents / sections:**
  - Interaction model V0.2, §8 Resources.
  - Core page wireframes V0.2, §9.
  - State matrix V0.1, §7.
  - Product-centric IA V0.2, §§4.4 and 10.
  - API Capability Map V0.1, §§7 and 10.
- **Evidence:**
  - Product IA's accepted target categories are KB / PC / ProjC.
  - API map says current verified AI-PM read surfaces are Project Knowledge, Cognition and Project Goal; no current old independent KB / PC / ProjC provider read routes were found.
  - API map prohibits renaming Project Knowledge/Cognition to KB/PC/ProjC without central architecture mapping, and prohibits write controls in Resources.
- **User impact:** Users can mistake a current Project Knowledge/Cognition surface for the promised formal resource providers, or interpret “empty” as “not configured”.
- **Product / architecture impact:** Resources currently spans accepted product target taxonomy and a different verified implementation taxonomy. The UX candidate correctly records this gap but cannot claim the target providers are available.
- **Required remediation:** Maintain separate labels for target provider category and currently available implementation surface; show “mapping pending / not connected / unavailable / no access / empty” as distinct states. Do not show fake KB/PC/ProjC lists. Publish a completeness and pagination/freshness contract before describing the view as a full inventory.
- **Owner adjudication required:** Only if central architecture proposes changing the accepted D20-3 target taxonomy or mapping.
- **Status:** Documented but unverified / capability incomplete.

### F-166-08 — Responsive and accessibility claims are not backed by interaction evidence

- **Severity:** MAJOR
- **Exact documents / sections:**
  - Interaction model V0.2, §3 Responsive.
  - Core page wireframes V0.2, §§0, 3, 4 and 11.
  - State matrix V0.1, §§0 and 9.
- **Evidence:**
  - Candidate specifies 1440px reference, 1280px compression, 1024px Context Panel collapse, and mobile conversion of persistent regions into drawers/tabs/pages.
  - It states no horizontal overflow and state preservation, but does not provide actual rendered viewport measurements, keyboard traversal, focus restoration, screen-reader names/roles/states, touch-target evidence or reduced-motion behavior.
- **User impact:** On narrow screens, four persistent regions plus nested Subject Workspace can create hidden navigation, focus loss, or ambiguous back/restore behavior. Screen-reader users may not know which owner scope or Subject is active.
- **Product / architecture impact:** “Four-region semantics retained” is not enough to define mobile behavior. The product needs an explicit precedence and restoration model for multiple drawers, route changes and Focus Mode.
- **Required remediation:** Add concrete responsive interaction specs for 1440/1280/1024 and representative narrow widths (e.g. 390px and 320px): region order, which surface overlays which, one-open-drawer policy, close/back behavior, scroll ownership, state persistence, and no horizontal overflow. Define landmarks, labelled navigation, heading hierarchy, live-region announcements for submission/status, keyboard-only operation, visible focus, focus trap/return for dialogs/drawers, screen-reader scope labels, 44×44 CSS px target guidance, and reduced-motion behavior. Then validate with rendered implementation and at least keyboard + screen-reader smoke tests; do not claim conformance before that.
- **Owner adjudication required:** No, unless these changes alter the accepted four-region Shell semantics.
- **Status:** Proposed only; not tested.

### F-166-09 — Human Gate semantics need explicit action-state separation

- **Severity:** MAJOR
- **Exact documents / sections:**
  - Interaction model V0.2, §6 Harness Inbox and §5.2 structured responses.
  - State matrix V0.1, §5 and §8.
  - V1 Shell baseline, §4.
- **Evidence:**
  - Candidate correctly states visibility does not imply reply/approval permission and requires server confirmation.
  - V1 Shell requires Default Deny, permission intersection and mandatory human approval for protected formal actions.
  - State matrix includes 403, 409, network failure and draft retention, but the wireframe does not fully specify role-denied detail, approval expiry, waiting/interaction-required distinctions or post-submit unknown state presentation.
- **User impact:** A user may confuse “I can see this request” with “I can approve it”, or believe an approval was applied when the request timed out or conflicted.
- **Product / architecture impact:** Human Gate is a server-side authorization and transaction boundary, not a visual badge. Each action must have a server-confirmed permission and result state.
- **Required remediation:** For each action, define read permission, reply permission, approval role, submitting, confirmed, forbidden, conflict, expired, unknown and retry-safe states. Preserve draft and do not auto-replay side effects. Show nullable deadlines only when authoritative. Explicitly separate “waiting since” from expiry.
- **Owner adjudication required:** No, unless product proposes weakening the existing Default Deny / mandatory human approval policy.
- **Status:** Partially documented; some states missing from page-level wireframes.

### F-166-10 — Execution boundaries are sound but Product-wide completeness must remain visibly qualified

- **Severity:** MINOR
- **Exact documents / sections:**
  - Interaction model V0.2, §7 Execution.
  - State matrix V0.1, §6.
  - Product-centric IA V0.2, §§2.3, 4.3 and 6.
- **Evidence:**
  - Candidate separates Product-owned Task / Product-rooted WorkPackage from Project-scoped events and explicitly rejects stitching unrelated Project timelines.
  - API map warns that Product Task read surfaces and Project-scoped Run/event read surfaces have different authority and consistency boundaries.
- **User impact:** Without clear coverage labels, users may interpret a partial Product Task list as a complete view of all execution activity.
- **Product / architecture impact:** Product Task, WorkPackage, Task and Run are distinct aggregates/read models; Product-wide timeline completeness is not established by enumerating Projects.
- **Required remediation:** Display source scope, coverage, freshness and pagination where supplied; use explicit “partial / project-scoped detail” labels where Product aggregation is incomplete. Do not synthesize a global timeline.
- **Owner adjudication required:** No.
- **Status:** Documented; implementation coverage unverified.

### F-166-11 — Envelope fail-closed rule is appropriate but Artifact and malformed-payload behavior need a visible fallback specification

- **Severity:** MINOR
- **Exact documents / sections:**
  - Interaction model V0.2, §5.2.
  - State matrix V0.1, §8.
  - V1 Shell baseline, §5.
- **Evidence:**
  - Candidate defines eight types including `artifact`, says unknown/invalid payloads fail closed and must not expose unknown write operations.
  - V1 Shell says Artifacts are embedded business outputs rather than a new major card type; the frontend must use the unified response rendering contract and not expand the allow-list independently.
- **User impact:** If an Artifact is malformed or its version is unsupported, users need to distinguish “content unavailable” from “no result”, without being shown broken or executable controls.
- **Product / architecture impact:** Rendering must remain contract-driven; the candidate does not yet give a concrete fallback for each malformed/unknown version and partially present Artifact metadata.
- **Required remediation:** Specify safe plain-text fallback, provenance/version omission behavior, unavailable detail state, and prohibition on rendering action controls from malformed payloads. Confirm renderer schema against backend-owned contract.
- **Owner adjudication required:** No.
- **Status:** Partially documented.

### F-166-12 — Focus Mode and Project switching restoration are specified but not testable from the supplied wireframes

- **Severity:** MINOR
- **Exact documents / sections:**
  - V1 Shell baseline, §§2–3.
  - Interaction model V0.2, §3 Responsive.
  - Core page wireframes V0.2, §0.
  - State matrix V0.1, §0.
- **Evidence:**
  - V1 and V0.2 require Focus Mode to temporarily expand Main Area and restore the four-region layout without losing Project, Conversation, Context or unsaved work.
  - Wireframes state the requirement but do not define restoration behavior after navigation, refresh, a changed viewport, or a changed Project while Focus Mode is active.
- **User impact:** A user may exit Focus Mode into the wrong Project/Conversation or lose a draft/context selection.
- **Product / architecture impact:** The Shell needs a clear state owner for layout mode and selected Project Chat, separate from route state and server state.
- **Required remediation:** Define a restoration snapshot and invalidation rules: preserve selected Project, Conversation, Context tab, drawer/collapse state and draft; if the Project becomes inaccessible, restore safely to selector/forbidden state rather than stale content. Define whether Focus Mode survives route navigation or refresh.
- **Owner adjudication required:** No.
- **Status:** Documented intention; behavior unverified.

## 5. Twelve-area assessment matrix

| # | Required area | Assessment | Evidence / conclusion |
|---:|---|---|---|
| 1 | Product information architecture | **PASS WITH CONDITIONS** | Product Overview default; Goal-chat, Harness Inbox, Execution, Resources as four product areas; Settings separate; Project as filter/group/drill-down. Keep Product and Project context visibly distinct. |
| 2 | V1 four-region Shell consistency | **BLOCK** | DEV-TASK-166 V0.2 and wireframes restore all four regions; DEV-TASK-165 architecture candidate and README still say no global persistent Chat rail, contradicting OD-03=A. |
| 3 | Product/Project Goal-chat OwnerScope separation | **PASS WITH CONDITIONS** | Separate Main Area Product Goal-chat and Project-bound Chat; backend exact scope model supports mutually exclusive Product/Project. Proposal blob unavailable; visible scope cues and cache-isolation validation required. |
| 4 | HCI-01 Conversation and Subject Workspace | **PASS WITH CONDITIONS** | Conversation-only initial state; Root confirmation; Goal Header; Overview/Domain Context/Outputs; Subject synchronization and fork isolation align with HCI-01. API/UX recovery and accessibility remain unverified. |
| 5 | Goal-chat states and structured responses | **PASS WITH CONDITIONS** | Eight Envelope types named; unknown payload fail-closed; REST-first/no streaming/no per-generation cancel recognized. Refresh-safe idempotency and OD-04 audit gate are not operationalized. |
| 6 | Human Gate and Harness Inbox | **PASS WITH CONDITIONS** | Visibility ≠ permission, role-gated approval, nullable deadlines, waiting-since distinction and idempotency recognized. Need complete expiry/unknown/forbidden states and applicable 120-second contract-gap handling. |
| 7 | Execution information architecture | **PASS WITH CONDITIONS** | Product-owned Task / Product-rooted WorkPackage and Task vs Run separation; no false Product-wide timeline. Coverage/pagination/freshness still need explicit labels. |
| 8 | Resources capability boundaries | **PASS WITH CONDITIONS** | No fake providers; read-only boundary respected. Current Project Knowledge/Cognition/Project Goal must not be equated with KB/PC/ProjC; mapping and inventory completeness remain unresolved. |
| 9 | Responsive behavior and accessibility | **NOT VERIFIED** | Breakpoint intentions exist; no rendered viewport, keyboard, screen-reader, focus, touch-target or reduced-motion evidence. |
| 10 | Complete user journeys and cross-area navigation | **PASS WITH CONDITIONS** | Main flows are represented in model/wireframes/state matrix. Not all required failure/expiry/permission/refresh paths have page-level wireframes or tested transitions. |
| 11 | DEV-TASK-165 / DEV-TASK-166 architecture consistency | **BLOCK** | Explicit “No global persistent Chat rail” contradiction remains in the unaccepted architecture candidate and archive README. |
| 12 | Governance boundaries and unsupported capability claims | **BLOCK** | Candidate avoids several unsupported streaming/provider claims, but does not operationalize binding OD-04=B protected-write audit prerequisite. Proposal pin also unavailable; no acceptance/implementation authority inferred. |

## 6. Page and state coverage

| Supplied wireframe / matrix group | Coverage | Review note |
|---|---|---|
| Shell / four regions | Covered | Correctly restores Navigation, Main Area, Project Chat, Context Panel; Focus Mode restoration lacks detailed snapshot rules. |
| Product Overview | Covered | Summary blocks and empty/unavailable/degraded states; Product switching and cross-area deep-link behavior not fully specified. |
| Goal-chat initial state | Covered | Conversation-only, no premature Goal/Workspace. |
| Root Subject confirmed | Covered | Goal Header and three-tab Workspace; audit gate for protected writes missing. |
| Child Subject | Covered | Direct Parent link, fork boundary and source Execution ownership represented. |
| Subject create confirmation | Covered | Explicit confirmation and post-create switch/stay choice. |
| Subject Workspace | Covered | Overview, Domain Context, Outputs; refresh/compare depends on actual backend contract. |
| Harness Inbox list/detail | Partial | Role gates and deadlines discussed; explicit expired, permission-denied, unknown-outcome and deadline-contract-gap screen states need detail. |
| Execution list/detail | Covered with conditions | Task and Run separate; no false cross-Project timeline; completeness labels required. |
| Resources | Covered with conditions | Read-only and unavailable states; target provider mapping remains pending. |
| Global error/status section | Partial | State matrix is broad, but some states are not mapped to concrete page-level recovery and copy. |
| Mobile behavior | Partial | Responsive transformations stated; no concrete layout/interaction evidence or accessibility verification. |
| State matrix §0 Shell / OwnerScope | Covered | Good separation model; exact proposal pin unavailable. |
| State matrix §1 global data states | Covered | Initial/loading/empty/unavailable/not-connected/mapping-pending/degraded/stale/forbidden/conflict/unknown. |
| State matrix §2 Goal-chat/message | Partial | Good state distinctions; durable idempotency recovery and OD-01 waiting semantics need sharper operational detail. |
| State matrix §3 Goal/Subject | Covered | Confirmation, fork, parent, late execution reply boundaries. |
| State matrix §4 Workspace | Covered with conditions | Capability-gated refresh/retain/adopt; audit prerequisite omitted. |
| State matrix §5 Inbox | Partial | 403/409/draft/idempotency present; expired and 120s missing-deadline contract-gap behavior not fully specified. |
| State matrix §6 Execution | Covered with conditions | Authority boundaries sound; completeness/freshness display remains required. |
| State matrix §7 Resources | Covered with conditions | Correct taxonomy separation; no provider mapping acceptance. |
| State matrix §8 Envelope | Covered with conditions | Eight types and fail-closed; malformed Artifact fallback details absent. |
| State matrix §9 review checklist | Covered | Checklist is useful but not evidence of actual tests. |

## 7. User journey coverage

| Scenario | Result | Main risk / required condition |
|---|---|---|
| Switch Products | Partial | Product context is a top-level selector; specify preservation/reload of current route, drafts and Project Chat independently. |
| Switch Projects in persistent AI Chat | Partial | State matrix forbids cross-Project mixing; require atomic rebinding and stale-cache negative tests. |
| Switch Project-bound AI Chat context | Partial | Explicit selection is correct; persistent scope identity and Context Panel binding need visible treatment. |
| Open Product-owned Goal-chat | Pass with conditions | Correctly opens in Main Area; never attach a Project by inference. |
| Create Root Subject | Pass with conditions | HCI-01 sequence represented; Root initialization vs visible confirmation should remain distinct. |
| Create/navigate Child Subjects | Pass with conditions | Direct Parent navigation and explicit switch/stay choice represented. |
| Fork without contaminating original | Pass with conditions | Fork boundary and sibling isolation documented; server enforcement required, not client-only filtering. |
| Unknown submission outcome + refresh | Partial | Neutral unknown state documented; durable idempotency key/reconciliation behavior needs specification. |
| Approval / waiting / interaction-required | Partial | Visibility and role gates recognized; explicit expiry, null deadline and applicable 120-second gap states need completion. |
| Permission failure | Partial | 403/404 distinctions present in matrix; page-level safe return and no-data-leak behavior not fully shown. |
| Expired deadlines | Partial | Not fully represented as a dedicated detail/list state; waiting-since must never become deadline. |
| Enter / exit Focus Mode | Partial | Preserve-state intention exists; restoration snapshot and invalidation behavior missing. |
| Narrow-screen use | Not verified | Drawer/tab transformation only; no tested layouts or interaction sequences. |
| Keyboard / screen-reader use | Not verified | No semantic, focus, announcement or assistive-technology evidence. |
| Resources with unavailable provider/capability | Pass with conditions | Not connected / mapping pending / unavailable are recognized; target-vs-current implementation mapping must remain explicit. |

## 8. Responsive and accessibility assessment

The candidate gives useful responsive intent:
- 1440px as reference.
- 1280px compression.
- 1024px Context Panel collapse.
- Narrow screens convert persistent regions and Subject Workspace to drawers, tabs or separate pages.
- Focus Mode expands Main Area and is expected to restore state.

This is **documented but unverified**. There is no rendered candidate available in the supplied review evidence, and no hands-on viewport or assistive-technology testing was performed. No claim of WCAG conformance is made.

Minimum evidence still required:
1. Concrete layouts at 1440, 1280, 1024, 390 and 320 CSS px, including no horizontal overflow.
2. Defined overlay/drawer precedence, back/close behavior, scroll ownership and focus restoration.
3. Keyboard-only traversal for Shell navigation, Project selector, Chat composer, Subject tree, Workspace tabs, Inbox actions and dialogs.
4. Screen-reader labels for Product/Project OwnerScope, current Subject, selected tab, status changes, errors and asynchronous submission outcomes.
5. Focus trap and return behavior for modal/dialog surfaces; visible focus indication.
6. Reduced-motion behavior and touch-target sizing.
7. Manual smoke evidence with at least one keyboard-only pass and one screen-reader pass on the actual rendered application.

## 9. DEV-TASK-165 cross-task consistency

The two tasks are **not currently reconcilable as written**, although they can be reconciled without changing the Owner's decision.

The binding authority is OD-03=A and the Owner-confirmed V1 Shell. The DEV-TASK-165 architecture candidate is explicitly unaccepted and therefore cannot supersede that authority. Its “No global persistent Chat rail” statement is a candidate defect, not a reason to reopen OD-03.

A coherent target mapping is possible:
- Project-owned Goal-chat → the persistent V1 Project-bound AI Chat region.
- Product-owned Goal-chat → Product Goal-chat in Main Area.
- Context Panel remains the V1 persistent region associated with the Project-bound Chat, with Context / Sources / Results / Actions and History Drawer.
- HCI-01 Conversation + Subject Workspace remains an internal Product Goal-chat interaction model; it is not the global Shell.
- Product and Project Goal-chat are separate Goal-chat aggregates with mutually exclusive OwnerScope, independent Subject/history/context/permissions. No inferred Product↔Project ownership, transfer, merge or cross-scope data mixing.

The pinned backend source supports the key scope distinction: `OwnerScope::Project` and `OwnerScope::Product` are distinct variants; the router parses explicit scope kind and ID; service calls authorize against the exact scope. It does not establish any Product-to-Project ownership relation.

**Required architecture reconciliation:** update the DEV-TASK-165 architecture candidate and archive README to preserve the four-region Shell, explicitly assign state ownership for the persistent Project Chat and its Context Panel, and distinguish it from Product-owned Goal-chat in Main Area. Then re-run the joint architecture/UX consistency check. No Owner decision change is required for this correction.

Remaining contradiction consequences:
- If “no global persistent Chat rail” survives, the architecture can omit a binding V1 region and misplace Project-owned Goal-chat.
- If Project and Product Goal-chat are rendered as one generic Goal-chat without a persistent scope identity, users can mistake one aggregate for the other.
- If the Context Panel is attached to whichever Main Area route happens to be active, it may display Product Goal-chat data as if it belonged to the selected Project Chat.
- If the internal HCI-01 Workspace is treated as the global Context Panel, the design conflates two different scopes and interaction contracts.

## 10. Questions requiring Owner decisions

No new Owner decision is required to resolve the explicit Chat-rail contradiction: OD-03=A already decides it.

The following questions should be returned to the Owner only if the responsible design/backend teams cannot resolve them within the binding decisions:
1. Should Connected Alpha be withheld entirely until all Goal-chat protected writes are audit-ready, or can a narrower read-only / non-protected subset be exposed? OD-04=B already blocks relevant protected writes; any narrower release interpretation must not weaken that gate.
2. If a relevant `interaction_required` item lacks `deadline_at`, should Connected Alpha be blocked for that interaction class, or should it be shown without countdown with an explicit contract-gap warning? The client must not synthesize the deadline.
3. Does the Owner want a defined narrow-screen navigation priority among Navigation, Project Chat and Context Panel, provided all four V1 region identities remain preserved?
4. If Product/Project scope identity is made persistent in the visual treatment, does the Owner prefer particular product language? The separation itself is already binding and should not be reopened.

## 11. Prioritized remediation and residual risks

### P0 — before Owner acceptance submission
1. Resolve F-166-01: correct DEV-TASK-165 architecture candidate and archive README to retain V1 four-region Shell.
2. Resolve F-166-02: operationalize OD-04=B audit gating for protected Goal-chat writes; do not claim audit evidence without backend proof.
3. Recover the exact OwnerScope proposal blob and complete the pinned three-way comparison (F-166-03).

### P1 — before design acceptance / implementation-ready UX
4. Specify persistent scope labels and atomic Project/Product context switching (F-166-04).
5. Specify refresh-safe idempotency and unknown-outcome recovery consistent with OD-01=A (F-166-05).
6. Complete deadline applicability and Inbox expiry/permission state behavior (F-166-06, F-166-09).
7. Specify responsive/keyboard/screen-reader/reduced-motion interactions and validate them on a rendered implementation (F-166-08, F-166-12).
8. Publish Resources mapping/completeness limits and Product Execution coverage/freshness rules (F-166-07, F-166-10).
9. Specify malformed Artifact / unknown Envelope fallback behavior (F-166-11).

### Residual risks and limitations
- No browser rendering, responsive viewport test, keyboard test, screen-reader test, usability session or end-to-end integration test was performed.
- No backend runtime was exercised. API claims are limited to the pinned API Capability Map and exact backend source inspection.
- OwnerScope proposal blob was not retrieved; proposal-specific assertions remain unverified.
- Backend route existence does not prove deployment, availability, permission for a given user, or Connected Alpha readiness.
- Goal-chat audit prerequisite is binding but its completion is not evidenced by this review.
- DEV-TASK-165 architecture candidate remains unaccepted and contradictory at the reviewed pin.
- This report does not accept the design, authorize implementation, modify the Owner Decision Record, or authorize PR merge/deployment.

## 12. Final conclusion

DEV-TASK-166 V0.2 is materially more consistent with OD-03=A than its prior V0.1: it restores the persistent Project-bound AI Chat and keeps Product-owned Goal-chat in Main Area. The OwnerScope split is conceptually compatible with the exact backend contract and HCI-01 is correctly treated as an internal Goal-chat workspace, not the global Shell.

Nevertheless, the joint design package is **BLOCKED** by the uncorrected DEV-TASK-165 no-rail architecture statement and the missing operationalization of the binding OD-04=B audit gate. The exact OwnerScope proposal pin also remains unverified, and accessibility/responsive claims are not demonstrated.

This is an independent analytical review, not a genuine third-party human review. A review PASS, if obtained after remediation, would not itself equal Owner acceptance or implementation authorization.
