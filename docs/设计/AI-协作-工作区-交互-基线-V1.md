# AI Collaboration Workspace Interaction Baseline V1

- Status: **Owner-confirmed product/UI decision baseline migrated from AI-PM**
- Date: 2026-12-16
- Source repository: `Idevance/ai-pm`
- Source baseline: `master@a439adda81641dc140eee01c7d8e6cc9c559676e`
- Primary source: `docs/product/ai-pm-ai-collaboration-workspace-v1.md` (blob `571f4b1288aff4f36b1022b80361fb52e4b4c829`)
- Decision source: `docs/ui/ai-collab/smark-pm-aic-95-decision-record-v1.md` (blob `9bec50f7d08398912b9f2373757d9b639682063f`), DR-C1 through DR-C8
- Related architecture: [Idevance AI-PM Product and System Architecture Baseline V1](../architecture/IDEVANCE-AI-PM-PRODUCT-AND-SYSTEM-ARCHITECTURE-BASELINE-V1.md)
- Scope: product/UI interaction baseline only; not a backend API, database or implementation specification.

## 1. Workspace purpose

The AI Collaboration Workspace combines the current Project's business workspace, AI conversation and managed context in one persistent interaction environment. The AI conversation remains bound to a Project. The Context Panel makes the information actually used by AI visible and traceable.

This document migrates the confirmed interaction decisions. It does not claim that the complete UI or backend workflow is implemented.

## 2. Global layout

The V1 desktop workspace uses four persistent regions:

| Region | Width at 1440px | Responsibility |
|---|---:|---|
| Navigation | 188px | Global navigation |
| Main Area | 518px | Current Project business page |
| AI Chat | 446px | Persistent Project-bound AI conversation |
| Context Panel | 288px | Context, Sources, Results and Actions |
| **Total** | **1440px** | |

The 52px TopBar remains above the four-column content area. Do not add a fifth primary region. The Context Panel may collapse; the user may enter Focus Mode to temporarily expand the Main Area and restore the four-column layout afterward without losing Project, Conversation, Context or unsaved work.

The 518px Main Area must not force side-by-side Original/Proposed diff. Use inline/unified diff, single-column switching or a separately expanded comparison view.

Responsive intent: retain four regions at 1440px; compress whitespace at 1280px; allow Context Panel collapse and AI Chat expansion at 1024px; never introduce horizontal overflow.

## 3. Context Panel and History

The Context Panel has exactly four primary tabs:

| Tab | Responsibility |
|---|---|
| Context | Current Project, available objects and attached context |
| Sources | Information sources and versions actually used by AI |
| Results | AI outputs and their lifecycle/status |
| Actions | Pending authorization, execution tasks and action results |

History is not a fifth tab. It opens as a History Drawer and groups Conversation History, AI Action History, Context Change History, Approval History and Execution History. Historical records preserve the state that existed when the event occurred; current Context must not overwrite historical state.

Context uses two orthogonal state dimensions:

- Attachment: `attached` or `detached`. Candidate search results such as Available are not persisted as attached context.
- Lifecycle: `Active`, `Inactive`, `Pending` or `Unavailable`.
- `read_only` is a writability attribute, not a lifecycle state.

AI may use an item only when it is attached and active, the object still exists, its version is valid and current authorization permits access. Pending does not auto-activate. Unavailable must explain why. Disable changes an item to Inactive; Remove removes it from the list and requires confirmation.

## 4. Approval and permission safety (DR-C2)

The confirmed rule is **Default Deny + Permission Intersection + Mandatory Human Approval**.

- No explicit permission policy means DENY.
- Effective permission is the intersection of Team Policy, Project Policy and Action Policy. Any denial results in denial.
- Formal Requirement approval, formal Requirement Revision confirmation, formal Knowledge confirmation, formal Decision approval and other protected formal approval/publication operations require an authorized human.
- The protected human-approval requirement cannot be bypassed by `auto_accept`, retry, resume, alternate UI or a lower-level policy.
- AI cannot approve its own Proposal or turn a non-formal Draft into a formal approved/published object.
- Accepting a suggestion into a non-formal Draft is distinct from formal approval.
- Execution authorization is not formal business approval.
- UI controls do not replace backend authorization and transaction guards.

The UI must distinguish Approval Pending, Human Approval Required, Permission Denied, Approved and Rejected. Approval Pending is a hard blocking state: no formal result may be produced until the required human approval occurs.

The source decision record identified DEF-P0-01 (default-allow policy behavior) and DEF-P0-02 (missing human guard on `confirm_baseline`) as defects requiring server-side fixes and automated tests. Their listing is not evidence that they have been fixed. Current implementation status must be rechecked from source/tests.

## 5. Response Envelope and card mapping (DR-C4)

Keep exactly the existing eight Response Envelope types. UI cards are a presentation mapping, not new backend contract types.

| UI card | Envelope mapping | Rule |
|---|---|---|
| Analysis | informational | Show analysis, conclusion and evidence |
| Proposal | proposal | Show proposed change and comparison |
| Risk | recommendation | Render as Risk only with structured risk fields |
| Question | question | Show question, choices and response |
| Decision | decision | Show decision and alternatives |
| Execution | action-request | Means request only; not authorization |
| Progress | execution-result | Show actual execution state |

Risk rendering requires structured `severity`, `impact`, `likelihood`, `affected_objects`, `mitigation` and `status`. Without these fields, render a normal Recommendation. Progress status must come from actual execution state (Running, Partially Completed, Failed, Completed or Cancelled), never inferred from AI prose. Artifacts are embedded business outputs, not a new primary card type. Frontend must use one response-rendering contract and must not expand the Envelope allowlist independently.

## 6. Project-bound conversations (DR-C6)

V1 does not support a Conversation without a bound Project.

Global AI remains a navigation entry but is only a Project selector:

1. Show Project selection.
2. User selects a Project.
3. Create or restore that Project's Conversation.
4. Enter that Project's AI Workspace.

Switching Project must not transfer or mix Conversation, Context, Sources, Results, Actions or History. Team-level conversations, multi-Project context and cross-Project knowledge search are outside V1 and require separate data-model and permission review.

## 7. Visual direction (DR-C1)

Use the confirmed V2 “Slate & Muted Teal” dark design direction. Dark is the default target; light theme is a variant. Do not introduce purple or gradients. The source design-token file remains the visual token authority in the AI-PM implementation repository until its design-system assets are separately migrated and linked.

## 8. Implementation boundary and acceptance

This baseline defines interaction and product behavior only. It does not establish that backend authorization, Conversation isolation, Context snapshots, response rendering or execution integration are complete.

Acceptance must separately verify:

- Four-column layout and responsive behavior.
- Four primary Context tabs and History Drawer.
- Project-bound Conversation and cross-Project isolation.
- Context attachment/lifecycle behavior and permission revalidation.
- Exact eight-type Response Envelope compatibility.
- Default-deny policy and permission intersection on the server.
- Mandatory human approval enforced by backend guards and automated tests.
- Execution Action Request remains distinct from authorization and business approval.

## 9. Migration disposition

The source UI design was marked “reviewed and approved with conditions”; DR-C1 through DR-C8 were explicitly confirmed. This rewrite carries those decisions forward. Figma prompt packs, page-level interaction specifications, backend DTOs, code facts, acceptance screenshots and the design-token CSS are not copied wholesale; they remain separate migration items and implementation evidence.
