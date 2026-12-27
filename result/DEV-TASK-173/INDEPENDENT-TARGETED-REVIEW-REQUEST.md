# DEV-TASK-173 — Independent Targeted Design Review Request

> **SUPERSEDED — 2026-12-27:** The Owner subsequently waived independent review as a prerequisite and authorized ChatGPT direct design review. This request is retained as historical audit evidence only; do not execute it as an outstanding review gate. See the current V0.4 candidate and PR #65 for the active status. This supersession does not constitute Owner Design Acceptance or implementation authorization.

## 1. Review identity — exact candidate

Repository: `Idevance/dev-ai-om`

Revised HCI-01 V0.4 design document:

`docs/设计/HCI-01-Goal-chat-Discussion-领域模型与交互协调设计-V0.4.md`

- Candidate commit: `db46f0d0bfd0e575e77751e246b7ee683615c3f3`
- Candidate document blob: `c40ed5f80fb7029ab7394636bad013eb07cb27de`
- Supporting review artifacts snapshot (Owner Decision Record, traceability matrix, change log, remediation record): PR head commit `98b6d121db1b8a7755185742f42a4c989035deb6` (ancestor of the review branch head).
- Original V0.4 candidate (immutable): `50bd4cf96f6ff3ab35adefaaf0117c19e45cb75d` / `b51f0b18613e5389b76364e426d21333bb1a98dc`

The review must verify that the exact candidate commit contains the exact document blob. If identity cannot be verified, stop with `BLOCKED — CANDIDATE IDENTITY NOT VERIFIED`.

## 2. Independence requirement

The reviewer must be a separate execution session that did not author, edit, or prepare this remediation. Do not present author self-checks as independent review. Do not inherit the prior V0.4 PASS WITH CONDITIONS.

## 3. Required targeted checks

Review the original independent report and verify each remediation directly against the candidate text:

1. **MINOR-1 — stale decision wording**
   - Verify the four original locations: §§0.3, 1.2, 2.2 and 3.1.
   - Confirm no language implies OQ-07…OQ-11 remain undecided.
   - Confirm pointer persistence and no-cascade semantics are linked to the settled normative clauses.

2. **MINOR-2 — pointer target eligibility**
   - Verify both current-direction and final-conclusion pointers can reference only an `active` direct child Subject.
   - Verify “still existing” is unambiguously defined as active, not merely a retained historical record.
   - Verify a non-active target, including `abolished`, is rejected for either pointer.
   - Verify this clarification matches the Owner Decision Record and does not introduce a new lifecycle state or alter OQ decisions.

3. **MINOR-3 — AC-25 terminal state**
   - Follow AC-25 setup and every operation in sequence.
   - Confirm that after abolishing S, the final-conclusion pointer to S clears while the current-direction pointer to T remains unchanged.
   - Confirm no unintended clearing or automatic replacement is implied.

4. **MINOR-4 — abolition pointer cleanup**
   - Verify the domain operation in §7.4 includes Subject abolishment, Discussion archival, and direct-parent pointer cleanup.
   - Verify the successful branch of the §9.3 sequence diagram explicitly includes that cleanup.
   - Verify cleanup affects only the direct parent pointer(s) that target the abolished Subject, clears both if both target it, and never auto-selects a replacement.
   - Verify the OQ-09 traceability row points to the actual corrected interaction evidence.

5. **Regression / scope**
   - Recheck OQ-07…OQ-11 semantics and DEV-TASK-172 MINOR-1 recovery≠selection semantics for accidental changes.
   - Confirm V0.1/V0.2/V0.3 and original V0.4 candidate remain unchanged.
   - Confirm the remediation diff is limited to the four MINOR findings and their direct traceability/change records.
   - Do not expand the review into NIT-1…NIT-5; record any newly discovered blocker separately.

## 4. Required report

Create:

`result/DEV-TASK-173/INDEPENDENT-TARGETED-REVIEW-REPORT.md`

Include:

- exact candidate commit/blob identity evidence;
- independent-session statement;
- a separate PASS / FAIL / BLOCKED result for MINOR-1 through MINOR-4;
- regression check results;
- all new findings with severity, location, evidence and impact;
- final conclusion: `PASS`, `PASS WITH CONDITIONS`, `FAIL`, or `BLOCKED`.

A PASS requires all four MINOR findings to be genuinely resolved, with no new BLOCKER/MAJOR/MINOR findings. NITs may be recorded separately.

## 5. Authority boundary

This request authorizes only independent targeted design review and report delivery.

It does not authorize editing the design, merging PRs, closing Issue #63, creating implementation tasks, or any code/database/API/runtime/deployment work. The review result is not Owner design acceptance. Implementation remains **NOT AUTHORIZED**.
