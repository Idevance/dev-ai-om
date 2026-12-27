# DEV-TASK-172 — Owner Design Acceptance

- Decision: **ACCEPT WITH CONDITIONS**
- Decision date: 2026-12-27
- Owner: luqizheng
- Task: DEV-TASK-172 — HCI-01 OQ 裁决收敛与 V0.3 设计修订
- GitHub Issue: https://github.com/Idevance/dev-ai-om/issues/62

## 1. Accepted design baseline

The Owner accepts HCI-01 V0.3 as the current design baseline, subject to the conditions and retained findings below.

- Candidate: `docs/设计/HCI-01-Goal-chat-Discussion-领域模型与交互协调设计-V0.3.md`
- Candidate commit: `236a6153203aab8647ac760277f4fdefaad18d23`
- Candidate blob: `fb33b4fd729957eafc29bbabbfd96ce918e5dca6`
- Independent review: **PASS**
- Review report: `result/DEV-TASK-172/INDEPENDENT-DESIGN-REVIEW-REPORT.md`
- Review report blob at acceptance: `879c57b937989071b2e1c322f74f91553d9688d6`
- Review close-out commits: report `ed0b2c73`; close-out `6b449735`.
- Review findings: **0 BLOCKER / 0 MAJOR / 1 MINOR / 2 NIT**.

This acceptance applies to the exact candidate commit/blob above. It does not silently accept a later modified candidate.

## 2. Owner acceptance basis

The Owner accepts the V0.3 design treatment of OQ-01…OQ-06 and the corresponding original ODC dispositions as recorded in the candidate and Owner Decision Record:

- ODC-01: first-class Discussion model and the accepted one-to-one/ownership relationships.
- ODC-05: no automatic GoalDiscussion history inheritance; explicit references preserve original Message ownership.
- ODC-10: formal Goal/Subject naming remains user-controlled and requires confirmation.
- ODC-11: Vue is abandoned; React is the sole ongoing frontend direction.
- ODC-12: GoalDiscussion has no `member_team`.
- OQ-06: branch selection/recovery remains distinct from lifecycle and explicit abolishment; unselected branches remain recoverable and retain their existing Discussion/history.

The Owner also accepts the normative Output ownership invariant and its acceptance coverage resolving DEV-TASK-171 MINOR-2: Output authoritative ownership remains GoalChat and is not transferred by Subject selection, deselection, recovery, branch switching, or abolishment.

## 3. Conditions and retained review findings

### MINOR-1 — mandatory next-version remediation

The independent review identified a clarity inconsistency between the pointer model in §5.4.3 and the normative separation of branch recovery from branch selection in §5.4.1, rule 4, §8.5, and §9.5.

- This finding does not invalidate the Owner-approved branch semantics in V0.3.
- The next design candidate produced after Owner answers OQ-07…OQ-11 must correct this inconsistency.
- The correction must preserve the rule that recovery and selection are independent operations; recovery must not be defined as necessarily setting the current-direction pointer.
- A targeted independent re-review of MINOR-1 is required against the exact new candidate.
- The prior PASS does not automatically transfer to a new candidate.

### NIT findings

- NIT-1: add explicit setup/precondition context to AC-25.
- NIT-2: clarify the pointer description in the OQ-06 traceability row (§15).
- These are retained as follow-up documentation clarifications and must not be represented as already fixed.

## 4. Open Owner questions

OQ-07 through OQ-11 remain **OPEN** and are not resolved by this acceptance:

- OQ-07: whether “only one final conclusion” is explicitly persisted, whether it can change, and how the unselected state is represented.
- OQ-08: persistence representation of a Subject's “current direction”.
- OQ-09: handling of the parent-direction pointer if the currently selected branch is abolished.
- OQ-10: presentation and semantic boundaries of “current direction” in nested branches.
- OQ-11: fork_anchor behavior on recovery or abandonment.

No design assumption or recommendation on these questions is accepted as an Owner decision.

## 5. Authorization boundary

This is **design acceptance only**.

Authorized by this record:
- Treat the exact HCI-01 V0.3 candidate identified above as the current accepted design baseline, subject to the conditions in this record.
- Use it as the normative design reference for subsequent analysis and planning within its stated boundaries.

Not authorized:
- No implementation task creation or dispatch.
- No source-code, test, database schema/migration, API implementation, protocol, prompt, worker, provider, runtime, configuration, build, CI, deployment, or production-data changes.
- No changes to implementation repositories, including `Idevance/ai-pm` or `Idevance/frontend`.
- No PR merge, release, or deployment.
- No automatic closure of OQ-07…OQ-11.

Any implementation requires a separate Task, explicit scope, acceptance criteria, and separate Owner authorization.

## 6. Task disposition

- V0.3 design acceptance: **ACCEPTED WITH CONDITIONS**.
- DEV-TASK-172 design/review/acceptance deliverables: accepted subject to retained findings and open questions above.
- Task may be recorded as **Completed — Design Accepted With Conditions**, provided the task record continues to show that implementation is **NOT AUTHORIZED**.
- This completion does not close or decide OQ-07…OQ-11.

