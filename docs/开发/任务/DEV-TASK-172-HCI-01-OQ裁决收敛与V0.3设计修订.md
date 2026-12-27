# DEV-TASK-172 — HCI-01 OQ 裁决收敛与 V0.3 设计修订

- Task ID: `DEV-TASK-172`
- Goal: Reconcile the six Owner decisions following DEV-TASK-171 and produce an immutable HCI-01 V0.3 design candidate.
- Type: `ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **Completed — Design Accepted With Conditions**
- GitHub Issue: [#62](https://github.com/Idevance/dev-ai-om/issues/62)
- Authorization: **Owner “go” on 2026-12-27**; scope is limited to this governance repository.
- Design executor: Design team; coordinator maintains task boundary and acceptance evidence.
- Independent reviewer: **Completed — PASS**; non-author review session under Owner dispatch, appointed reviewer Owner luqizheng. Review report: `result/DEV-TASK-172/INDEPENDENT-DESIGN-REVIEW-REPORT.md`.

## 1. Objective

Revise HCI-01 V0.2 into a new immutable V0.3 candidate that incorporates all six Owner decisions recorded after DEV-TASK-171, corrects stale decision/status references, resolves the prior independent-review MINOR-2, and is ready for independent design review and separate Owner acceptance.

V0.1 and V0.2 are historical immutable candidates and must remain byte-for-byte unchanged.

## 2. Pinned inputs

- Governance repository baseline: `Idevance/dev-ai-om/main@41cb0a62d2ae70eee1081e6016045fc51adb511c`.
- HCI-01 V0.2 blob: `89d982c169cf58de893a82864d95787ec4dd2252`.
- DEV-TASK-171 traceability matrix blob: `165af58d00102bac9920388683a2a7dcfd2496d8`.
- DEV-TASK-171 Owner acceptance record is part of the immutable prior task archive; re-fetch exact blob before use.
- DEV-TASK-171 independent review report: final PASS; includes MINOR-2 requiring explicit Output-owner acceptance criteria in the next version.
- Owner decisions in this task contract are the authoritative current decisions for OQ-01…OQ-06. Do not edit the prior DEV-TASK-171 Owner Decision Supplement or its immutable archive.

Executor must re-fetch every input and confirm exact path/blob before starting. If main has advanced, record the actual starting commit and do not overwrite concurrent changes.

## 3. Owner decisions to incorporate

### OQ-01 / original ODC-01 — Discussion model: ACCEPT / CLOSED

- Adopt first-class Discussion entities.
- `GoalChat` and `GoalDiscussion` are one-to-one.
- `Subject` and `SubjectDiscussion` are one-to-one.
- Every Message belongs to exactly one Discussion.
- Do not reuse Root Subject as the Goal-level Discussion anchor.

### OQ-02 / original ODC-05 — GoalDiscussion history inheritance: ACCEPT / CLOSED

- A newly created Subject does not automatically inherit GoalDiscussion messages.
- Explicitly selected/referenced GoalDiscussion messages may be supplied as context.
- Referenced messages remain owned by GoalDiscussion; do not copy or transfer ownership.
- UI and model context must distinguish Subject-owned messages from external references.
- Subject creation/derivation does not silently expand context scope.

### OQ-03 / original ODC-10 — Name ownership: ACCEPT / CLOSED

- Goal Name and Subject Name are user-controlled.
- AI may suggest names.
- Creating or changing a formal Goal/Subject name requires explicit user confirmation.
- AI may not silently turn a suggestion into a formal name or rename an existing object.

### OQ-04 / original ODC-11 — Vue production strategy: ACCEPT / CLOSED

- Vue frontend is abandoned.
- React is the sole frontend direction for ongoing Goal-chat evolution.
- Do not describe Vue as a production frontend to freeze, maintain, or evolve.
- This is a product-direction decision, not authorization to delete repositories or perform code/deployment work.

### OQ-05 / original ODC-12 — Goal-level `member_team`: ACCEPT / CLOSED

- `GoalDiscussion` does not have `member_team`.
- Team membership is managed by concrete Subject or execution/work objects.
- Do not infer a GoalDiscussion-level team-membership or permission inheritance model.

### OQ-06 — Subject branch selection and recovery: ACCEPTED

- A Subject may have multiple child Branch Subjects.
- The user may select a child branch as the currently selected direction within that parent Subject.
- Other sibling branches are not irreversibly abolished by that selection.
- An unselected sibling branch remains recoverable; the user can resume discussion on the same Branch Subject with its existing Discussion/history.
- Do not introduce a new Subject lifecycle state solely to represent branch selection.
- Branch selection is separate from Subject lifecycle and explicit user abolishment.
- Selecting or restoring a branch is a user decision; AI must not autonomously select, abolish, or discard alternatives.
- Do not infer automatic cascading to descendants, ancestors, unrelated Subjects, or other branch levels. If a precise behavior is required but not established above, record it as an open question for Owner rather than inventing it.

## 4. Mandatory remediation from DEV-TASK-171 review

Resolve MINOR-2 by stating the Output ownership invariant explicitly in normative design text and acceptance criteria:

- Output's authoritative owner remains GoalChat.
- A Subject's selection, deselection, recovery, or abolishment does not transfer Output ownership.
- Discussion/Subject references are provenance only and do not change the owner.
- Add at least one explicit acceptance scenario proving this invariant.

## 5. Scope

1. Re-read and pin V0.2, prior review findings, prior Owner acceptance, and relevant HCI-01 design/UI/Output authority documents.
2. Create a new Owner decision record for OQ-01…OQ-06, preserving exact decision semantics and distinguishing decisions from any remaining open details.
3. Create a new immutable HCI-01 V0.3 design candidate; do not edit V0.1 or V0.2.
4. Update the traceability matrix so each OQ decision maps to the exact V0.3 sections, diagrams, state machines, sequence flows, API/data-contract descriptions, and acceptance scenarios.
5. Update all affected domain relationships, Discussion history/context boundaries, naming/confirmation flows, frontend direction references, member-team boundaries, branch selection/recovery flows, and lifecycle descriptions.
6. Resolve stale ODC/OQ status statements. Preserve original ODC identifiers and meanings; mark ODC-01/05/10/11/12 closed only with the exact Owner decisions above.
7. Ensure branch selection/recovery does not conflict with explicit irreversible Subject abolishment. The two operations must remain distinct.
8. Produce a review request pinned to exact V0.3 commit/blob; obtain independent non-author review and targeted re-review if required.
9. Archive candidate, decision record, matrix, review request/report, and provenance in `result/DEV-TASK-172/`.
10. Update task register, status board, design index, and root README as appropriate. Do not mark Completed before Owner acceptance.

## 6. Non-goals and prohibitions

- No edits to `Idevance/ai-pm`, `Idevance/ai-pm-frontend`, `Idevance/frontend`, or any implementation repository.
- No source code, tests, database schema/migrations, API implementation, event protocol, prompts, providers, workers, runtime, configuration, build, CI, or deployment changes.
- No implementation Task creation or dispatch.
- No PR merge, release, deployment, or production/shared database mutation.
- Do not edit HCI-01 V0.1, V0.2, DEV-TASK-171 artifacts, or the prior Owner Decision Record Supplement.
- Do not treat design recommendations or assumptions as Owner decisions.
- Do not interpret branch selection as `abolished`, `archived`, deletion, or permanent invalidation.
- Do not introduce a new lifecycle state or automatic branch-cascade behavior without Owner approval.
- Do not change Output owner.
- Do not self-review the V0.3 candidate.

## 7. Deliverables

1. `docs/设计/HCI-01-Goal-chat-Discussion-领域模型与交互协调设计-V0.3.md`
2. `result/DEV-TASK-172/OWNER-DECISION-RECORD.md`
3. `result/DEV-TASK-172/OQ-TO-ODC-TRACEABILITY-MATRIX.md`
4. `result/DEV-TASK-172/INDEPENDENT-DESIGN-REVIEW-REQUEST.md`
5. `result/DEV-TASK-172/INDEPENDENT-DESIGN-REVIEW-REPORT.md`
6. `result/DEV-TASK-172/README.md` artifact index and provenance
7. Updated Task record, task register, status board, design index, and root README.
8. Separate Owner design-acceptance record after independent review.

## 8. Acceptance criteria

- [ ] Every OQ decision is represented accurately and traced to V0.3.
- [ ] Original ODC-01, ODC-05, ODC-10, ODC-11, ODC-12 are closed only with the exact accepted semantics.
- [ ] No original ODC identifier is reused, renumbered, or semantically altered.
- [ ] GoalDiscussion history is not automatically inherited by new Subjects; explicit references preserve original Message ownership.
- [ ] Formal Goal/Subject naming requires user confirmation.
- [ ] Vue is recorded as abandoned; React is the sole ongoing frontend direction.
- [ ] GoalDiscussion has no `member_team`.
- [ ] Branch selection and recovery preserve the unselected branch and its existing Discussion history; no irreversible abolishment or new lifecycle state is introduced.
- [ ] Explicit Subject abolishment remains user-only, confirmed, irreversible, and separate from branch selection.
- [ ] Output owner remains GoalChat; explicit acceptance scenario covers selection/recovery/abolishment without owner transfer.
- [ ] Diagrams, state machines, sequences, UI flows, data/API descriptions, and acceptance scenarios agree.
- [ ] V0.1 and V0.2 are unchanged.
- [ ] No implementation repository or runtime artifact is modified.
- [ ] Independent review is performed by a non-author; no unresolved BLOCKER/MAJOR remains.
- [ ] Owner acceptance is separately recorded. Task cannot be Completed before that record.
- [ ] Design acceptance does not authorize implementation.

## 9. Verification

- Design-only verification: decision traceability, semantic consistency, diagram/state/sequence consistency, lifecycle boundary checks, Output ownership invariant, historical candidate immutability, and scope audit.
- Source/API/schema implementation tests and CI: N/A; implementation changes are prohibited.
- Exact commit/blob hashes and changed-path list must be recorded for every deliverable.
- Any source baseline drift, conflicting Owner instruction, or missing product decision is a stop condition.

## 10. Authorization and stop conditions

- Authorization source: Owner “go” on 2026-12-27, following the recommendation to consolidate OQ-01…OQ-06 and revise V0.2 into V0.3 with independent review.
- Authorized: design/documentation/review/archival work in `Idevance/dev-ai-om` only.
- Not authorized: any implementation work, changes to implementation repositories, schema/API/runtime changes, merge, release, or deployment.
- Stop and return to Owner if a new product decision is required, branch behavior cannot be represented without inventing semantics, source documents conflict, or the work would cross the stated boundary.

## 11. Status log

- 2026-12-27: Created as **Ready — Authorized (design/documentation/review only)** after Owner “go”. Issue #62 registered. Implementation remains unauthorized.
- 2026-12-27: Design-execution session delivered immutable V0.3 candidate (commit `236a6153203aab8647ac760277f4fdefaad18d23`, blob `fb33b4fd729957eafc29bbabbfd96ce918e5dca6`) incorporating OQ-01…OQ-06 and resolving DEV-TASK-171 MINOR-2; OQ-to-ODC matrix and exact-candidate review request delivered; OQ-07…OQ-11 remain open.\n- 2026-12-27: Non-author independent review completed **PASS** (0 BLOCKER / 0 MAJOR / 1 MINOR / 2 NIT), report commit `ed0b2c73`, close-out `6b449735`. MINOR-1 is retained for mandatory correction in the next candidate after OQ-07…OQ-11; NIT-1/NIT-2 remain follow-up clarifications.\n- 2026-12-27: Owner accepted the exact V0.3 candidate **ACCEPT WITH CONDITIONS**, recorded in `result/DEV-TASK-172/OWNER-DESIGN-ACCEPTANCE.md` (commit `17291bb6651d0e47bea65a86f7168f7753f69aff`). Task status: **Completed — Design Accepted With Conditions**. OQ-07…OQ-11 remain OPEN; implementation NOT authorized.
