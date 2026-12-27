# DEV-TASK-172 — Owner Decision Record

- Date: 2026-12-27
- Authority: Owner responses in the current HCI-01 OQ-01…OQ-06 review conversation.
- Task: [DEV-TASK-172](../../docs/开发/任务/DEV-TASK-172-HCI-01-OQ裁决收敛与V0.3设计修订.md) · [Issue #62](https://github.com/Idevance/dev-ai-om/issues/62)
- Status: **Owner decisions recorded; V0.3 candidate delivered (commit `236a6153`, blob `fb33b4fd`) — pending non-author independent review and Owner acceptance.**
- This record supplements, and does not rewrite, the immutable DEV-TASK-171 Owner Decision Record Supplement or V0.2 acceptance record.

## 1. OQ decisions

### OQ-01 — Original ODC-01: Discussion entity model

**ACCEPT — CLOSED**

- Adopt first-class Discussion entities.
- GoalChat ↔ GoalDiscussion is one-to-one.
- Subject ↔ SubjectDiscussion is one-to-one.
- Each Message belongs to exactly one Discussion.
- Root Subject is not reused as the Goal-level Discussion anchor.

### OQ-02 — Original ODC-05: GoalDiscussion history inheritance

**ACCEPT — CLOSED**

- A newly created Subject does not automatically inherit GoalDiscussion history.
- Explicitly selected/referenced GoalDiscussion messages may be included as context.
- Referenced messages remain owned by GoalDiscussion; they are not copied or transferred.
- UI and model context distinguish Subject-owned messages from external references.
- Subject creation or derivation does not silently expand the context scope.

### OQ-03 — Original ODC-10: Name ownership

**ACCEPT — CLOSED**

- Goal Name and Subject Name are controlled by the user.
- AI may suggest names.
- A formal name may be created or changed only after user confirmation.
- AI may not independently formalize a suggestion or rename an existing Goal/Subject.

### OQ-04 — Original ODC-11: Vue production frontend strategy

**ACCEPT — CLOSED**

- Vue frontend is abandoned.
- React is the sole frontend direction for ongoing Goal-chat evolution.
- There is no Vue freeze/maintenance strategy as an ongoing product direction.
- This decision does not authorize repository deletion, source changes, or deployment actions.

### OQ-05 — Original ODC-12: Goal-level member_team

**ACCEPT — CLOSED**

- GoalDiscussion does not have `member_team`.
- Team membership belongs to concrete Subject or execution/work objects.
- No GoalDiscussion-level team membership or permission inheritance is implied.

### OQ-06 — Subject branch selection and recovery

**ACCEPTED — design semantics fixed; detailed modeling belongs in V0.3**

- A Subject may have multiple child Branch Subjects.
- The user may select one child branch as the current direction within that parent Subject.
- Other sibling branches are not irreversibly abolished by that selection.
- An unselected sibling branch remains recoverable; the user may resume that same Branch Subject with its existing Discussion and history.
- No new Subject lifecycle state is introduced solely to represent branch selection.
- Branch selection is separate from Subject lifecycle and explicit user abolishment.
- Selection and recovery are user-controlled; AI cannot independently select, abolish, or discard alternatives.
- This decision does not establish automatic cascading to descendants, ancestors, unrelated Subjects, or other branch levels. Such behavior must not be invented; raise any necessary unresolved detail to the Owner.

## 2. Original ODC disposition

| Original ODC | Topic | Decision |
|---|---|---|
| ODC-01 | First-class Discussion vs Root Subject anchor | ACCEPT — CLOSED |
| ODC-05 | GoalDiscussion history inheritance | ACCEPT — CLOSED |
| ODC-10 | Goal/Subject Name ownership | ACCEPT — CLOSED |
| ODC-11 | Vue production strategy | ACCEPT — CLOSED (Vue abandoned; React direction) |
| ODC-12 | Goal-level member_team | ACCEPT — CLOSED (not present) |

Other original ODC dispositions from V0.2 remain unchanged unless separately evidenced. The original identifiers and meanings must not be reused or renumbered.

## 3. Cross-cutting requirements for V0.3

- Branch selection must not be modeled as irreversible abolishment or archive.
- An unselected sibling branch must remain recoverable with its own existing Discussion history.
- Explicit abolishment remains a separate, user-only, second-confirmation, irreversible operation under the already accepted rules.
- Output authoritative ownership remains GoalChat. Subject/Discussion provenance, branch selection/recovery, and abolishment do not transfer Output ownership.
- DEV-TASK-171 independent-review MINOR-2 requires an explicit normative statement and acceptance criterion for Output owner non-transfer.

## 4. Authority boundary

This record captures Owner decisions only. It does not approve design-team assumptions beyond the statements above, does not authorize implementation, and does not change any implementation repository, database, API, protocol, runtime, or deployment.
