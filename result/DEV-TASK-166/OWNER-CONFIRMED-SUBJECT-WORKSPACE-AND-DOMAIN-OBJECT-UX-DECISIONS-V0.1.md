# DEV-TASK-166 — Owner-confirmed Subject Workspace & Domain Object UX Decisions V0.1

- Date: 2026-12-27
- Task: DEV-TASK-166 / Issue #55
- Status: **OWNER-CONFIRMED INTERACTION DECISIONS / DESIGN INPUT — NOT FINAL UX ACCEPTANCE**
- Scope: React frontend interaction design only
- Authorization basis: Owner-confirmed decisions recorded in the 2026-12-27 product-design conversation
- Related baselines: Owner Decision Record OD-03=A; HCI-01 Goal-chat UI specification; DEV-TASK-166 V0.2 interaction model and wireframes
- This document records incremental decisions. It does not replace the existing design candidate, amend the Owner Decision Record, or authorize implementation.

## 1. Purpose and boundary

This addendum captures the Owner's clarified interaction model for Subject navigation, Subject Workspace, and Domain Object visualization. It exists to prevent these decisions from being lost while the broader DEV-TASK-166 candidate is revised.

The following boundaries are mandatory:

- The V1 Shell decision remains authoritative. This document does not redefine the four persistent regions or change OD-03.
- Context Panel, Subject Workspace, and Goal-chat are distinct concepts and must not be collapsed into one panel.
- This is a frontend UX record. Subject Output publication, cross-Subject notification, conflict-check scheduling, shared user-attention records, task dispatch/recovery, persistence, and backend contracts are not specified here. They are reserved for a separate backend-focused discussion.
- No API, schema, backend, frontend source, dependency, configuration, deployment, or production behavior is changed or authorized by this document.
- These decisions are design inputs, not final UX acceptance. The DEV-TASK-166 independent review and Owner acceptance gates remain in force.

## 2. Context Panel — Subject navigation list

Context Panel is a persistent Subject navigation area. It is not the Subject detail view and is not a place to display the selected Subject's private working content.

### 2.1 List behavior

- Display a list of Subjects continuously; do not require the user to open a picker before seeing the list.
- The user selects a Subject directly from this list to switch the active Subject.
- Each item displays:
  - Subject name;
  - Subject lifecycle status;
  - whether user attention is required;
  - selected/current Subject indication.
- Order ordinary, non-solidified Subjects by **last activity event**, newest first.
- Solidified Subjects are placed at the bottom of the list, in their own visual group or equivalent clearly separated lower section.
- When a Subject is unsolidified, it returns to the ordinary list and is ordered by its last activity event.

### 2.2 Switching and scroll behavior

- Switching Subjects does not restore the previous Workspace page position or scroll position.
- Discussion content defaults to the bottom, showing the latest discussion.
- When new discussion content arrives and the user is at or near the bottom, follow the latest content automatically.
- When the user scrolls upward to inspect earlier discussion, pause automatic following.
- When the user returns to the bottom, resume automatic following.
- Do not force-scroll the user away from history they are actively reading.

## 3. Subject certainty — user-controlled solidification

A Subject has a certainty/solidification state that represents the user's own current understanding. It is independent of the Subject lifecycle state (for example, active, closed, or voided).

### 3.1 Meaning and scope

- **Uncertain / not solidified:** the user considers the current Public Output open to further change or challenge.
- **Solidified:** the user considers the current Public Output settled/definite in their current understanding.
- Solidification applies only to the Subject's **current Public Output**. It does not freeze the Subject Workspace, internal discussion, detailed records, or all Domain Objects.
- Solidification does not mean the Goal-chat is closed and does not make the Output technically immutable.

### 3.2 User authority

- Only an explicit user action can solidify or unsolidify a Subject.
- LLM may recommend solidification or explain a reason to reconsider it, but must not perform the state change.
- The UI must explain the meaning of solidification before/at confirmation; the action should be explicit but should not become a complex approval workflow.
- A detected contradiction or challenge from another Subject must not automatically unsolidify or relocate the Subject.
- A solidified Subject remains in the bottom section while a challenge/attention marker is displayed.
- The user may inspect the challenge and explicitly choose to keep it solidified or unsolidify it.

### 3.3 Public Output changes

- Solidification is tied to the current Public Output state, not permanently to the Subject identity.
- If the Public Output changes, the UI must prompt the user to reconfirm whether solidification still applies.
- Until the user explicitly changes the certainty state, the system must not silently decide that the new Output is confirmed or silently remove the user's solidification setting.
- The UI must distinguish “solidified, reconfirmation needed” from “unsolidified” if the prior solidification has not yet been explicitly changed by the user.

## 4. Subject Workspace

Subject Workspace is the actual detailed workspace for the currently selected Subject. It is separate from Context Panel.

The Workspace contains the following areas:

1. **Discussion** — complete discussion history for the current Subject, with the ability for the user to continue the discussion.
2. **Domain Objects** — a UML-style visualization of relevant Domain Objects and their relationships.
3. **Records** — detailed records belonging to the Subject.
4. **Outputs** — the Subject's current Output/public state and its related view/edit/review affordances as supported by the accepted domain contract.

### 4.1 Discussion

- Show the complete discussion history of the current Subject, not only a summary or selected highlights.
- The user can continue the discussion from this area.
- Do not mix private discussions from other Subjects into this Subject's discussion.
- Apply the automatic-follow behavior in §2.2.

### 4.2 Workspace navigation

- The Workspace is the selected Subject's detail area; selecting a different Subject in Context Panel changes which Subject Workspace is shown.
- Do not preserve each Subject's previous tab/scroll position as a switching requirement. On switching, show the default Workspace view and latest discussion position.

## 5. Domain Objects — graph visualization

Domain Objects are not presented only as a flat list. The primary interaction is a dynamic relationship graph using UML-style notation.

### 5.1 Nodes and relationships

- Display Domain Object names.
- Display relationships between Domain Objects.
- Display relationship multiplicities/cardinalities, including forms such as `1`, `*`, `1..*`, and the corresponding one-to-one, one-to-many, and many-to-many meanings.
- The graph communicates domain concepts and their relationships; it is not merely a database table/schema browser.

### 5.2 Relevance to the current Subject

- Domain Objects relevant to the current Subject are displayed normally and concentrated around the center of the graph.
- Domain Objects not relevant to the current Subject (not activated/associated for this Subject) are, by default, displayed with reduced opacity.
- Unrelated/translucent objects are automatically distributed toward the outer area, leaving the center for the current Subject's relevant objects.
- The user may choose to hide unrelated objects entirely.
- “Unrelated to this Subject” must not be represented as “does not exist in the domain model.”

### 5.3 State-driven animation

Animation is driven by meaningful state/layout changes, not by continuous decoration.

- With no change, the graph remains visually stable.
- When an object becomes relevant/activated, it smoothly moves toward the central focus area.
- When an object becomes unrelated/deactivated, it fades and moves toward the periphery.
- Relationship creation or change is animated through the relationship line.
- Hiding an object causes the remaining layout to adjust smoothly.
- Do not use continuous floating, blinking, or other motion that distracts from reading the model.

## 6. Domain Object detail modal — read-only

- Clicking a Domain Object node opens a modal window showing its details.
- The modal is for viewing; it is not a direct editing surface.
- Closing the modal returns the user to the same graph context and layout state.
- Opening or closing the modal does not change the Domain Object's activation/relevance state.

The modal's information architecture includes:

1. **Properties** — attributes, types, descriptions and applicable change annotations.
2. **Relationships** — related Domain Objects and their multiplicities.
3. **Allowed Rules** — business behaviors/conditions that are allowed.
4. **Forbidden Rules** — business behaviors/conditions that are explicitly prohibited.

## 7. Domain Object proposals from Subject discussion

A Subject discussion may produce proposed changes to a Domain Object. LLM may formulate a proposal, but the proposal is not automatically applied to the shared/authoritative Domain Object.

- A proposal from an open Goal-chat must remain distinguishable from the currently authoritative Domain Object.
- A proposal made in Subject A must not silently mutate the Domain Object state used by Subject B or another Project context.
- The read-only modal should make the proposed change, its originating Subject, and its change status understandable.
- Property change status includes:
  - **Added** — a property is proposed to be added;
  - **Modified** — an existing property's definition changes;
  - **Deleted** — a property is proposed to be removed.
- “Modified” is semantic, not merely structural. A property may keep the same name and type while its description, business meaning, constraints, or behavior changes; this still counts as a modification.
- Example: property `owner` may remain the same property while its description/meaning changes from “contract owner” to “the contract's principal owner, replaceable only with the agreement of both parties.” The property definition has changed even if its identifier and type have not.

## 8. Business Rules are first-class Domain Object elements

Business Rules are not merely free-text notes attached to a Property. They are a formal part of the Domain Object model, alongside Properties and Relationships.

### 8.1 Rule categories

- **Allowed Rule** — expresses an action/behavior that is permitted, including its conditions.
- **Forbidden Rule** — expresses an action/behavior that is not permitted.

Absence of an Allowed Rule does not automatically mean the action is forbidden. Absence of a Forbidden Rule does not automatically mean the action is allowed. If the model does not establish a rule, the LLM/UI must not invent a rule or claim a definitive violation; it should indicate that the rule basis is unspecified.

### 8.2 Rule relationships

- Allowed Rules and Forbidden Rules may be explicitly related when they constrain the same behavior from complementary directions.
- Such relationships are optional; a rule does not require a one-to-one counterpart.
- The model may support one rule related to multiple other rules; do not impose a one-to-one pairing constraint.

### 8.3 Example

For Domain Object **合同**:

- Property: `owner` — 合同主要负责人.
- Allowed Rule: when both parties agree, the contract owner may be changed.
- Forbidden Rule: neither party may unilaterally change the contract owner without the other party's agreement.
- The Allowed and Forbidden Rules may be linked as complementary constraints.

LLM may compare a proposed change/behavior against these rules and report a possible rule violation. This is an aid to user review, not an omniscient guarantee or an authoritative adjudication. LLM must not autonomously modify or waive a Domain Object rule.

## 9. Confirmed decisions vs. open design questions

### Confirmed in this addendum

- Context Panel is a persistent Subject list.
- List order uses last activity event; solidified Subjects are placed at the bottom.
- Subject lifecycle status, user-attention indicator, and selected state are visible in the list.
- Subject switching does not restore previous Workspace position; discussion follows latest content unless the user is browsing history.
- Solidification is user-controlled and applies only to current Public Output.
- Solidification challenges do not automatically change the user's certainty state or list placement.
- Subject Workspace contains complete Discussion, Domain Objects, Records, and Outputs.
- Domain Objects use a UML-style relationship graph, relevance-based visual emphasis, peripheral layout for unrelated objects, optional hiding, and state-driven animation.
- Domain Object detail is opened in a read-only modal.
- Domain Object model includes Properties, Relationships, Allowed Rules, and Forbidden Rules.
- Property modifications include semantic/behavioral changes, not only name/type/structure changes.
- Allowed and Forbidden Rules may be linked, but need not be paired one-to-one.

### Still open — do not infer a decision

- Exact visual presentation of rule-level Added / Modified / Deleted statuses and rule provenance.
- Whether the Domain Object modal uses tabs, sections, or another layout for its four information categories.
- Detailed UML notation/edge rendering, graph layout algorithm, zoom/pan controls, and responsive behavior.
- Exact representation of a solidified Output that has changed and awaits user reconfirmation.
- Backend contracts and lifecycle for Output publication, notifications, cross-Subject conflict checks, user-attention records, and follow-up tasks. These are explicitly outside this frontend addendum and require separate discussion.
- Whether and how Domain Object activation/deactivation changes notify other Subjects. No such notification behavior is decided here.

## 10. Non-authorization statement

This addendum records Owner-confirmed product interaction decisions only. It does not:
- amend OD-01 through OD-04 or any Owner Decision Record;
- accept the DEV-TASK-166 V0.2 candidate or clear its BLOCK review findings;
- authorize implementation in `Idevance/frontend` or any other source repository;
- authorize backend changes, API/schema/protocol changes, PR merge, release, deployment, cutover, or Vue retirement.

The document must be reconciled into the next DEV-TASK-166 design candidate and independently reviewed under the existing governance gates.
