# DEV-TASK-173 — Independent Design Review Request

> **SUPERSEDED — 2026-12-27:** The Owner waived independent review as a prerequisite and authorized ChatGPT direct design review. This document is retained for historical audit only; its PENDING status and separate-review requirement are not active gates. The current V0.4 candidate is tracked by PR #65. This supersession does not constitute Owner Design Acceptance or implementation authorization.

- Review target: HCI-01 Goal-chat / Discussion domain model and interaction coordination design V0.4
- Candidate file: `docs/设计/HCI-01-Goal-chat-Discussion-领域模型与交互协调设计-V0.4.md`
- Source baseline: accepted V0.3 commit `236a6153203aab8647ac760277f4fdefaad18d23`, blob `fb33b4fd729957eafc29bbabbfd96ce918e5dca6`
- Owner Decision Record: [OWNER-DECISION-RECORD.md](OWNER-DECISION-RECORD.md)
- Traceability Matrix: [OQ-TO-ODC-TRACEABILITY-MATRIX.md](OQ-TO-ODC-TRACEABILITY-MATRIX.md)
- Author: DEV-TASK-173 design revision execution
- Reviewer: Must be a separate execution session that did not author or revise V0.4.
- Candidate commit: `50bd4cf96f6ff3ab35adefaaf0117c19e45cb75d`
- Candidate document blob SHA: `b51f0b18613e5389b76364e426d21333bb1a98dc`
- Historical review status at the time this request was issued: **PENDING** (superseded; not an active review gate).

## 1. Independence requirement

The reviewer must not be the V0.4 author or participate in its drafting. The reviewer must inspect the exact immutable V0.4 candidate commit and document blob SHA, state the independence basis, and not rely on the DEV-TASK-172 PASS as inherited evidence.

## 2. Review scope

1. Verify OQ-07…OQ-11 are accurately and completely implemented from the Owner Decision Record.
2. Verify final conclusion and current direction are independently persisted, separately user-controlled, each direct-child scoped, and may be empty.
3. Verify recovery is not selection: recovery must not change either pointer; selection must be a separate explicit user action.
4. Verify changing/clearing one pointer does not mutate the other.
5. Verify nested Subject levels maintain independent pointers; no inferred or automatic cascading across ancestors, descendants, siblings, or unrelated Subjects.
6. Verify abolishing a direct child clears only the corresponding parent pointer(s), without automatic replacement; no other branch/history is affected.
7. Verify fork_anchor is explicitly abandoned and Subject derivation only expresses source Subject; historical message references use explicit context-reference semantics.
8. Verify DEV-TASK-172 MINOR-1 is genuinely resolved, not merely reworded, across definitions, normative rules, sequence diagrams, UI boundaries, read/write contracts, invariants, and acceptance criteria.
9. Verify NIT-1 AC-25 setup preconditions are explicit and internally sufficient.
10. Verify NIT-2 OQ-06 traceability is narrow and accurately points to normative branch-selection content.
11. Verify all prior accepted V0.3 rules remain intact; no unrelated scope drift or contradictory stale wording remains.
12. Verify V0.1, V0.2, and V0.3 historical candidate files remain unchanged.
13. Verify implementation remains NOT AUTHORIZED and no implementation artifacts were changed.

## 3. Severity and PASS criteria

- BLOCKER: contradiction with Owner decision, recovery implicitly selecting, unauthorized behavior, or material violation of branch identity/history/lifecycle invariants.
- MAJOR: material inconsistency among model, interaction, UI, data contract, or acceptance criteria.
- MINOR: clarity or testability issue that does not change core semantics.
- NIT: editorial issue without material semantic impact.

PASS requires no unresolved BLOCKER/MAJOR, every MINOR to have explicit disposition, and exact candidate commit/blob anchoring.

## 4. Deliverable

Create a review report only after the independent review has actually been performed. The report must list exact candidate commit/blob, reviewer independence, evidence by section and acceptance criterion, all findings, historical immutability checks, authorization-boundary checks, and final conclusion.

The review is design-only. A PASS does not constitute Owner design acceptance or implementation authorization.
