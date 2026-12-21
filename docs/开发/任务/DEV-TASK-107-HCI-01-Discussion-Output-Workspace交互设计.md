# DEV-TASK-107 — HCI-01 Discussion Output Workspace 交互设计

- Task ID: `DEV-TASK-107`
- Goal: HCI-01 Goal-chat 1.0 Alpha
- Type: **DESIGN + DOCUMENTATION**
- Status: **Completed · AI-approved with conditions**
- Authorization: **Owner “go”**, 2026-12-21; bounded design/documentation only.
- Last Updated: 2026-12-21
- Owner: AI-PM / Goal-chat Owner；协调角色 Team Lead
- Repository: `Idevance/dev-ai-om`
- Execution Links: design addendum and Alpha baseline update; no code/PR/merge/release/deployment.

## 1. Objective

Define the minimal user-facing interaction for discovering, reviewing, retaining and reusing Discussion Outputs in the Goal-chat Subject Workspace.

## 2. Scope

- Define where Outputs appear and how the user encounters them.
- Define the LLM suggestion → user decision → retained Output interaction.
- Define detail, edit, reference, adoption and handoff boundaries.
- Keep the Alpha experience natural-language-first and avoid a knowledge-management UI.

## 3. Design decisions

1. **One existing workspace, no new destination.** Discussion Outputs appear in the existing Subject Workspace as a dedicated compact section, alongside the current Subject's working cognition and related domain objects. Do not create a separate knowledge-base screen or another conversation.
2. **Chat is the primary creation surface.** When the LLM recognizes a potentially valuable outcome, it explains briefly why it may be worth keeping and presents a concise draft inline in Chat. The user can ask to revise, keep, dismiss or continue discussing in natural language.
3. **No silent durable save.** LLM recognition or draft presentation alone does not create a retained Output. A user instruction or explicit confirmation is required to retain it. Drafts that are not retained need not appear as durable Workspace items.
4. **Workspace is a lightweight index.** The section lists retained Outputs with title, a short summary, source Subject and a simple maturity indicator (e.g. Draft / Confirmed where applicable). Avoid tags, folders, scoring, mandatory categories, bulk operations or complex filters.
5. **Details are on demand.** Selecting an Output shows its full content and source references to relevant Messages / Subject. The list remains compact; the user does not need to inspect provenance unless useful.
6. **Editing stays conversational.** User can ask the LLM to revise an Output in Chat or directly request a correction while viewing it. Changes update the retained synthesis while preserving source provenance; Alpha does not require a full version-history UI.
7. **Reference is natural-language-first.** User may ask the LLM to bring an Output into the current discussion. The LLM identifies the source and uses only material the user is authorized to read. The Workspace does not silently inject all Outputs into every model context.
8. **Adoption requires explicit user intent.** If the user wants an Output treated as an accepted conclusion or decision in the current Subject, the LLM states what is being adopted and asks for clear confirmation when intent is not unambiguous. Merely opening, referencing, editing or retaining an Output is not adoption.
9. **Handoff is separate and later.** Candidate Handoff selection is available only in the Goal-chat completion flow, after the user chooses to complete the Goal-chat. The user chooses which retained Outputs to include; zero is valid. Cancellation never presents a handoff action. Selection does not confirm a CUT.
10. **No forced ceremony.** Do not require the user to create, categorize, name or manage Outputs through a form. LLM handles drafting and organization; only meaningful user decisions are surfaced.
11. **Keep Subject scope clear.** The Workspace section shows Outputs available to the current Subject. Outputs from another Subject/Goal-chat are discovered and referenced through the existing access-controlled cross-Subject/Goal-chat flow; do not imply global visibility.
12. **Empty state is quiet.** If no Output is retained, show a brief explanation that useful outcomes can be kept during discussion. Do not show a blank dashboard or prompt the user to manufacture outputs.

## 4. Acceptance criteria

- [x] Outputs are surfaced in the existing Subject Workspace, not a new product area.
- [x] Chat is the primary creation and editing surface; natural language is sufficient.
- [x] LLM suggestions do not silently create durable Outputs.
- [x] Workspace list is compact and details/provenance are on demand.
- [x] Reference and Explicit Adoption remain distinct.
- [x] Handoff selection occurs only in the Completed flow and remains explicitly user-authorized.
- [x] Cancelled Goal-chat does not initiate handoff.
- [x] Alpha avoids folders, tags, scoring, bulk management and a general knowledge-base experience.
- [x] Design baseline and evidence records updated.
- [x] No implementation, API/schema, tests, runtime, PR, merge, release or deployment performed.

## 5. Review outcome

**Completed · AI-approved with conditions; design consistency PASS WITH CONDITIONS.**

This is a logical interaction baseline, not a pixel-level UI specification or physical schema. Exact responsive layout, component styling, persistence and accessibility implementation details remain for later design/implementation authorization.

Conditions: ensure the inline LLM proposal is clearly distinguishable from a retained Output; never silently persist or adopt it. Keep the Workspace index scoped to outputs available to the current Subject and preserve authorization checks for cross-Subject references.

## 6. Execution log

| Date | Activity | Evidence |
|---|---|---|
| 2026-12-21 | Owner “go”; designed minimal Workspace interaction for Discussion Outputs | Design addendum V0.1; updated HCI-01 Alpha baseline |

## 7. Status log

- 2026-12-21: Created and started under Owner “go”; design/documentation only.
- 2026-12-21: **In Progress → Completed**; consistency PASS WITH CONDITIONS. No independent reviewer review was performed.

## 8. Authorization boundary

Authorized: bounded design/documentation in `Idevance/dev-ai-om`. Not authorized: source code, UI implementation, API/DTO, database schema/migration, tests, runtime probes, PR, merge, release or deployment. Design completion does not grant implementation authority.
