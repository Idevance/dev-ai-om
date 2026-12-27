# DEV-TASK-173 — Owner Decision Record

- Date: 2026-12-27
- Authority: Owner decisions in the HCI-01 OQ-07…OQ-11 review conversation; Owner explicitly authorized applying the assistant's recommendation to the remaining OQ items.
- Task: [DEV-TASK-173](../../docs/开发/任务/DEV-TASK-173-HCI-01-V0.4设计修订与独立复审.md) · [Issue #63](https://github.com/Idevance/dev-ai-om/issues/63)
- Baseline: accepted HCI-01 V0.3, commit `236a6153203aab8647ac760277f4fdefaad18d23`, blob `fb33b4fd729957eafc29bbabbfd96ce918e5dca6`
- Status: **OWNER DESIGN ACCEPTANCE: ACCEPT (2026-12-27) — V0.4 accepted; OQ-07…OQ-11 DECIDED; implementation NOT AUTHORIZED.**
- Original V0.4 candidate (historical baseline) commit: `50bd4cf96f6ff3ab35adefaaf0117c19e45cb75d`
- Original V0.4 document blob: `b51f0b18613e5389b76364e426d21333bb1a98dc`
- Current revised V0.4 document blob after final editorial cleanup: `c7a42492b93a0b3c5539c52626ba736a57320341`
- Current candidate commit: the head of PR #65 (`docs/dev-task-173-minor-remediation`); see the PR for the live commit identity.

## 1. OQ decisions

### OQ-07 — Final conclusion

**ACCEPT — CLOSED**

- A final conclusion must be explicitly selected and persisted by the user. It must never be inferred from recent activity, Execution outcomes, or AI judgment.
- The user may change the final conclusion to another `active` direct child Branch Subject. An `abolished` Subject remains historical but is not a selectable target.
- The previous branch remains intact, including its Subject, Discussion, Execution, Output, and history; changing the final conclusion does not abolish or supersede it.
- An unset final conclusion is valid. The system must not force convergence or let AI select automatically.
- At most one direct child Branch Subject may be the final conclusion of a given parent Subject at a time.
- Final conclusion and current direction are separate persisted dimensions.

### OQ-08 — Current direction persistence

**ACCEPT — CLOSED**

- Each Subject independently persists its current direction, which may be empty or point to one of its own direct child Branch Subjects.
- The user may switch or clear the current direction at any time.
- Switching or clearing current direction does not alter final conclusion, branch lifecycle, Discussion, Execution, Output, or history.

### OQ-09 — Current direction target is abolished

**ACCEPT — CLOSED**

- When a user explicitly abolishes a Branch Subject referenced by its parent's current-direction pointer, that pointer is cleared.
- No other branch is automatically selected as a replacement.
- If the abolished branch is also the parent's final-conclusion target, that pointer is cleared as well.
- Other branches and their histories remain unchanged.

### OQ-10 — Nested branch semantics

**ACCEPT — CLOSED**

- Every Subject independently maintains its own current-direction and final-conclusion pointers.
- Each pointer may reference only that Subject's direct child Branch Subject.
- Pointers at multiple nesting levels may coexist simultaneously and do not overwrite one another.
- Changing a parent Subject's direction does not change any child Subject's existing direction or final conclusion.
- Recovering a branch preserves its internal current direction and final conclusion; recovery itself does not alter parent or child pointers.
- No state is inferred across ancestors, descendants, siblings, or unrelated Subjects.
- Abolishment clears only the pointer(s) of the direct parent that reference the abolished Subject; no automatic cascading or replacement selection occurs at other levels.

### OQ-11 — fork_anchor

**ACCEPT — CLOSED — ABANDON; DO NOT RESTORE**

- Subject derivation expresses only the source Subject relationship.
- The model does not record or require a source-message anchor identifying the exact message from which a Subject was forked.
- If a historical message is needed as context, use the existing explicit context-reference mechanism. Message references do not change Subject derivation semantics.

## 2. Cross-cutting requirements

- Recovery is an access/resume operation, not a selection operation.
- Recovering an existing branch must not implicitly change current direction or final conclusion.
- Any change to current direction or final conclusion requires a separate, explicit user operation.
- Current direction and final conclusion are independent: setting, changing, or clearing one does not mutate the other.
- Neither selection dimension is a Subject or SubjectDiscussion lifecycle state.
- AI may compare, explain, and recommend, but may not set, change, clear, recover, or abolish a branch on the user's behalf.

## 3. Remediation clarification authorized by Owner

During the DEV-TASK-173 MINOR remediation, the Owner authorized applying the proposed clarification for MINOR-2: for both current-direction and final-conclusion pointers, a selectable “still existing” direct child means a Subject whose lifecycle state is `active`. A Subject in `abolished` state remains retained and readable as historical data but is not a valid pointer target; requests to select it must be rejected. This clarification narrows the already-decided “existing direct child” rule and does not create a new lifecycle state or alter the Owner's OQ-07…OQ-10 decisions.

## 4. Owner Design Acceptance

**Decision: ACCEPT**  
**Date: 2026-12-27**  
**Accepted candidate:** HCI-01 V0.4, document blob `c7a42492b93a0b3c5539c52626ba736a57320341`, on PR #65 branch `docs/dev-task-173-minor-remediation` (candidate commit is the live PR head).

The Owner accepts the V0.4 design as the authoritative accepted design for DEV-TASK-173. This acceptance applies to the exact candidate identified above; it does not imply acceptance of later, unreviewed changes.

## 5. Authority boundary

This record captures Owner product decisions and the explicit design acceptance above. Design acceptance does not authorize code, database, Migration, API, protocol, UI implementation, runtime, deployment, PR merge, or repository cleanup work. Implementation remains **NOT AUTHORIZED** and requires separate explicit authorization.
