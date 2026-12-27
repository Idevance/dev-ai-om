# HCI-01 Goal-chat / Discussion — Owner Decision Record Supplement V0.1

- Date: 2026-12-27
- Repository: `Idevance/dev-ai-om`
- Related design candidate: `docs/设计/HCI-01-Goal-chat-Discussion-领域模型与交互协调设计-V0.1.md`
- Record type: Owner decision supplement
- Status: **OWNER DECISIONS RECORDED — DESIGN RECONCILIATION REQUIRED**
- Authority: Explicit Owner responses in the HCI-01 Owner Review conversation on 2026-12-27.
- Scope: Records the decisions actually made in that review. It does not revise the design candidate, supersede existing Owner Decision Records, or authorize implementation.

## 1. Identifier and precedence clarification

The design candidate §14 already assigns identifiers ODC-01 through ODC-12 to specific questions. During the conversational review, the same ODC labels were informally reused for a partly different sequence of questions. To avoid silently changing the meaning of the established identifiers, this supplement does **not** claim to replace or renumber §14. The decisions below are identified by descriptive headings only.

The design team must reconcile this supplement against §14 and explicitly identify:
- which existing ODC items are answered by these Owner decisions;
- which original ODC items remain open;
- any conflicts requiring a new Owner question.

No original ODC item is considered answered merely because a similarly numbered conversational question was discussed.

## 2. Recorded Owner decisions

### D-01 — Discussion identity model

**Owner selection:** Option A was selected: introduce a first-class Discussion entity; GoalDiscussion and GoalChat have a 1:1 relationship; messages are physically owned by a Discussion.

**Status note:** The Owner selected A in the conversation. The prior assistant described this as provisionally recorded pending confirmation of the option mapping. The design team must preserve the selected A direction and flag any remaining mapping ambiguity rather than silently substitute another model.

### D-02 — Existing data / migration need

The Owner stated that there is no historical data and no migration is needed.

### D-03 — New model only; remove the old Root Subject model

The new model is adopted directly. The old Root Subject model is to be removed entirely:
- no legacy compatibility model;
- no mapping or adapter layer preserving the old Root Subject abstraction;
- no dual-model coexistence path;
- no historical data migration, because there is no historical data.

This is a target-model decision. It is not permission to perform database or implementation changes now.

### D-04 — Preserve Subject derivation

Subject-to-Subject derivation relationships are retained. Derivation expresses provenance/source relationships only; it does not determine Discussion identity or message ownership.

### D-05 — Multiple exploration directions and one final conclusion

The Owner clarified that a derived Subject represents the user's attempt to solve a problem through a different direction, and that ultimately there is only one conclusion.

The review discussion further treated each exploration direction as having its own independent Discussion history. New messages belong to that Subject's own Discussion; derivation does not merge message histories. The design revision must preserve the user's ability to compare directions and arrive at one final conclusion without conflating their histories.

**Qualification:** The exact rule for whether every derived Subject under a Goal must be explicitly resolved into one selected final Subject was not separately answered as a yes/no question. Do not add stronger convergence mechanics beyond the Owner's statement without clarification.

### D-06 — Workspace information architecture

Option A was selected:
- Context Panel remains a fixed three-area structure.
- Subject details are presented through an expandable drawer/subpanel from the Subjects entry.
- Overview, Domain Context, and Outputs remain available as Subject detail content, not as three top-level Workspace tabs.
- Do not add a fourth Context Panel area.
- Do not move these details into the Chat message stream.
- Keep GoalDiscussion context distinct from Subject Discussion context.

### D-07 — Abolish guard for in-flight Execution

A Subject with a `queued` or `running` Execution cannot be abolished.
- Do not automatically cancel an in-flight Execution as a side effect of abolishment.
- If no in-flight Execution exists, abolishment may proceed.
- Preserve historical messages, Executions, and Outputs.
- The corresponding SubjectDiscussion becomes read-only and archived.

### D-08 — Separate Subject and Discussion lifecycle states

Use distinct state semantics:
- Subject `abolished`: the user has abolished that exploration direction.
- SubjectDiscussion `archived`: its discussion is archived and read-only.

Abolishing a Subject archives its Discussion; the two states are not interchangeable.

### D-09 — Abolishment is irreversible

A Subject in `abolished` state cannot be restored.
If the user wants to explore that direction again, create a new Subject. The new Subject may retain a derivation/provenance relationship to the former Subject.

### D-10 — Authority to abolish

Only the user may abolish a Subject.
AI may recommend abolishment and explain its reasoning, but may not execute it autonomously. Automated workflows must not bypass explicit user authority.

### D-11 — Explicit confirmation before abolishment

Abolishment requires a second, explicit confirmation after the system presents the consequences, including:
- the irreversible `abolished` state;
- the associated Discussion becoming archived/read-only;
- retention of historical messages, Executions, and Outputs;
- rejection when a `queued` or `running` Execution exists, without automatic cancellation.

### D-12 — User owns final Subject selection

AI may compare Subjects, explain trade-offs, recommend a direction, and organize findings. The user alone selects the final Subject/conclusion.
- AI must not independently declare a final Subject.
- Selecting a final direction must not automatically abolish other Subjects.

## 3. Items not decided by this supplement

The following are not resolved by this record:
- Original ODC items in the design candidate §14 that were not explicitly answered in the conversation, including its original Name-ownership, Vue production strategy, and Goal-level `member_team` questions.
- Any design detail not stated in §2, including API shape, database constraints, audit schema, UI copy, exact state-transition mechanics, and implementation sequencing.
- Whether and how the design candidate's original ODC-05 (Goal-level Discussion history inheritance) is affected. The conversation's derived-Subject exploration clarification must not be treated as an automatic answer to that distinct question.

## 4. Authority and next steps

This record is a durable record of Owner decisions, not a revised design specification.

Required next steps for the design team:
1. Reconcile the decisions in §2 with the original ODC list in the design candidate §14 without reusing or overwriting identifiers.
2. Update the design candidate in a new revision, preserving the original V0.1 as the historical review target.
3. Explicitly list unresolved questions and contradictions for Owner review.
4. Submit the revised design for independent review.

This supplement authorizes **only the creation and delivery of this decision record**. It does not authorize design-spec edits, implementation tasks, code, migrations, API changes, PR merges, or deployment. Those require separate Owner authorization.
