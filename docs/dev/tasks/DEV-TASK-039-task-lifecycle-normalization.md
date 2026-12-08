# DEV-TASK-039 — Normalize Task Lifecycle Records and Status Views

- Task ID: `DEV-TASK-039`
- Type: `DOCUMENTATION + VALIDATION`
- Status: **In Progress**
- Authorization: **Authorized** — documentation-only normalization in `Idevance/dev-ai-om`; no source, database, PR lifecycle, merge, deployment or release actions
- Last Updated: `2026-12-09`
- Execution Links:
  - Canonical Task directory: [docs/dev/tasks](https://github.com/Idevance/dev-ai-om/tree/main/docs/dev/tasks)
  - Task register: [README.md](https://github.com/Idevance/dev-ai-om/blob/main/docs/dev/tasks/README.md)
  - Operational board: [STATUS-BOARD.md](https://github.com/Idevance/dev-ai-om/blob/main/docs/dev/tasks/STATUS-BOARD.md)

## 1. Objective

Normalize existing Task records to the controlled lifecycle model introduced in `docs/dev/tasks/README.md`, remove contradictory current-state claims without erasing history, and make the register/board consistent read models.

## 2. Scope

1. Inventory every existing `DEV-TASK-*.md` record and identify legacy/missing lifecycle fields.
2. Add canonical `Status`, `Authorization`, `Last Updated`, and `Execution Links` fields where missing or normalize legacy field values.
3. Map legacy status labels only where task evidence supports a safe mapping; record unresolved ambiguity rather than guessing.
4. Preserve historical execution notes and status logs. Resolve stale current-state statements by explicitly marking them superseded by the canonical status log.
5. Reconcile the Task Register and STATUS-BOARD against individual Task files.
6. Add a reusable Task template and lightweight validation guidance/checklist for future records, if consistent with the existing task conventions.

## 3. Non-goals

- No changes to `ai-pm` source code, schema, migrations, API, MCP, UI or runtime.
- No changes to implementation PRs, branches, merges, releases or deployments.
- No authorization changes to any Task other than recording the documentation-only scope of this migration Task.
- No mechanical conversion of every legacy `Active` label to `In Progress`.
- No rewriting or deletion of historical evidence.

## 4. Deliverables

- Existing Task files normalized or explicitly listed as exceptions with reasons.
- Task Register and STATUS-BOARD reconciled to canonical per-Task records.
- Task template and lifecycle validation rules.
- Migration report recording mappings, exceptions, and remaining follow-up.

## 5. Acceptance criteria

- Every Task has exactly one canonical lifecycle Status and Authorization value.
- Every Task has a Last Updated date and useful Execution Links (or an explicit `None` with reason).
- `In Progress` is used only when evidence shows active execution and authorization.
- `Completed` is used only with acceptance evidence; merged PR/green CI alone is insufficient.
- Status and Authorization remain independent.
- Historical status statements remain visible but cannot be mistaken for current state.
- README register and STATUS-BOARD agree with individual Task files.
- All changed Markdown links and headings are checked.

## 6. Authorization boundary

Owner instruction “好的，请继续” authorizes this bounded documentation/governance normalization. Changes are limited to `dev-ai-om` Task records, indexes, template and migration report. The authorization does not extend to implementation repositories or any execution/merge/deploy/release action.

## 7. Status log

- 2026-12-09: Created after the Task lifecycle audit identified legacy status values, missing metadata, a stale conflicting state in DEV-TASK-030, and duplicated status views. Documentation-only normalization started.
