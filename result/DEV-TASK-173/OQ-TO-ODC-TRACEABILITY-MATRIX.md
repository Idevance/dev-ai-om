# DEV-TASK-173 — OQ-07…OQ-11 → V0.4 Traceability Matrix

- Date: 2026-12-27
- Baseline: HCI-01 V0.3 accepted candidate commit `236a6153203aab8647ac760277f4fdefaad18d23`, blob `fb33b4fd729957eafc29bbabbfd96ce918e5dca6`
- Owner Decision Record: [OWNER-DECISION-RECORD.md](OWNER-DECISION-RECORD.md)
- Prior OQ-01…OQ-06 traceability remains in [DEV-TASK-172 matrix](../DEV-TASK-172/OQ-TO-ODC-TRACEABILITY-MATRIX.md); this document extends it for OQ-07…OQ-11 and records the V0.4 correction evidence.

## 1. OQ-07…OQ-11 mapping

| Owner decision | Exact decision | V0.4 normative clauses | Interaction / UI | Data contract | Invariants | Acceptance |
|---|---|---|---|---|---|---|
| OQ-06 trace correction | Original OQ-06 decision is unchanged; only the overly broad §15 pointer is removed | §5.4.1–§5.4.4, §7.7 | §8.5, §9.4–§9.5 | §11.1–§11.2 | I-18–I-20 | AC-19–AC-22 |
| OQ-07 Final conclusion | User-explicit, persisted, changeable, may be unset; max one per parent Subject; target must be an active direct child; abolished historical records are not selectable | §5.2, §5.4.3–§5.4.4, §14.2 | §8.5, §9.4 | §11.1 Final conclusion; §11.2 active-target validation | I-24, I-26, I-27 | AC-08, AC-09, AC-27, AC-30 |
| OQ-08 Current direction | Independently persisted per Subject; active direct child only; user can switch or clear; independent from final conclusion | §5.4.2–§5.4.4, §7.7, §14.2 | §8.5, §9.4 | §11.1 Current direction; §11.2 active-target validation | I-24, I-26 | AC-19, AC-20, AC-27 |
| OQ-09 Abolished target | Clear only pointer(s) that reference the abolished direct child; no automatic replacement | §5.4.4, §7.4, §7.7, §9.3, §14.2 | §5.4.4, §9.3 (abolishment sequence explicitly includes pointer cleanup) | §7.4, §11.2 | I-27 | AC-25, AC-30 |
| OQ-10 Nested branches | Per-Subject independent pointers, direct-child scope, coexist across levels; no inferred/cascaded state; recovery preserves internal pointers | §5.4.3–§5.4.4, §7.7, §14.2 | §8.5, §9.4–§9.5 | §11.1, §11.2 | I-24–I-27 | AC-28–AC-31 |
| OQ-11 fork_anchor | Abandon; derivation expresses source Subject only; message context via explicit reference | §5.1, §11.1, §14.2 | §9.6 | §11.1 Subject derivation / anchor | I-28 | AC-32 |

## 2. DEV-TASK-172 review findings

| Finding | Required correction | V0.4 evidence |
|---|---|---|
| MINOR-1 | Restore and selection must be semantically independent; restore must not alter current direction or final conclusion; direction/final conclusion changes require separate explicit user operation | §5.4.1 recovery definition; §5.4.2 rule 4; §5.4.3 independent pointers; §5.4.4; §9.4–§9.5; §11.2; I-25/I-26; AC-21/AC-27/AC-29 |
| NIT-1 | Add setup preconditions to AC-25 | AC-25 explicitly specifies P, S, T, current direction, Output provenance, and absence of queued/running Execution |
| NIT-2 | Narrow OQ-06 trace references; do not cite broad §15 wording as the branch-selection rule | OQ-06 row is limited to §5.4.1–§5.4.4, §7.7, §9.4–§9.5, §8.5, §11.1–§11.2, I-18–I-20, and AC-19–AC-22 |

### DEV-TASK-173 direct-review findings

| Finding | Required correction | V0.4 evidence |
|---|---|---|
| MINOR-2 | Define “still exists” as a selectable target and reject non-active/abolished Subject targets for both pointers | §5.4.3 active-target definition; §11.2 active-state validation; AC-09 active direct-child criterion |
| MINOR-3 | Make AC-25 post-abolition pointer expectations unambiguous: final conclusion to S clears; current direction to T remains | AC-25 explicit expected terminal state |
| MINOR-4 | Include direct-parent pointer cleanup in the abolition domain operation and sequence; correct OQ-09 interaction trace | §7.4 domain operation; §9.3 successful sequence; OQ-09 row updated to §5.4.4/§9.3 |

## 3. Traceability discipline

- The OQ-01…OQ-06 decisions and their historical mapping are unchanged; see the DEV-TASK-172 matrix.
- No original ODC identifier or meaning is reused or renumbered.
- The five OQ decisions above are Owner decisions, not design-team recommendations.
- The matrix does not authorize implementation.
