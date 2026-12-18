# DEV-TASK-048 — Independent Review of Team-wide Authority Remediation

- Task ID: `DEV-TASK-048`
- Parent: DEV-TASK-044
- Type: INDEPENDENT REVIEW + VALIDATION
- Status: **Proposed**
- Authorization: **Not Activated** — explicit activation required
- Priority: P1

## Objective

Independently review the exact remediation HEAD for DEV-TASK-046/047 and verify it implements the Owner-approved DEV-TASK-044 design without broadening unrelated authorization.

## Review checklist

- Verify all handler/service paths in the final inventory carry mandatory server-derived caller scope.
- Verify API-key/service/unknown cannot inherit Team-wide authority through same-human principal resolution.
- Verify interactive Team Member, Team Owner and Product Owner behavior remains as approved.
- Verify Project Member Owner responsibility-only semantics.
- Verify 404/403 ordering and no-side-effect behavior.
- Verify no hidden default-to-TrustedHuman path, client-supplied identity/scope path, migration or unrelated API change.
- Run exact-head focused tests and inspect CI evidence; distinguish queued infrastructure checks from success.
- Report findings with severity and exact file/line evidence.

## Acceptance

- [ ] Exact HEAD and clean/dirty state recorded.
- [ ] Production and test changes independently inspected.
- [ ] Regression evidence independently verified.
- [ ] PASS / PASS WITH CONDITIONS / CHANGES REQUIRED conclusion recorded.

## Dependencies

DEV-TASK-046 and DEV-TASK-047 complete; explicit child activation.

## Execution boundaries

No approval or merge authorization. PR remains open pending Owner acceptance.
