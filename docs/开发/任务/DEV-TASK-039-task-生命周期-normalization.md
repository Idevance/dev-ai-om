# DEV-TASK-039 — Normalize Task Lifecycle Records and Status Views

- Task ID: `DEV-TASK-039`
- Type: `DOCUMENTATION + VALIDATION`
- Status: **In Review**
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
- Every Task has a Last Updated date, useful Execution Links (or an explicit `None` with reason), and a dated Status log.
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
- 2026-12-09: Transitioned **In Progress → In Review** after metadata/status validation and index reconciliation. Only Owner confirmation of the DEV-TASK-009 / DEV-TASK-015 missing-record exception remains before closure. Authorization remains documentation-only; no additional execution authority is granted.


## 8. Execution log

### 2026-12-09 — Lifecycle metadata normalization

- Added canonical Status / Authorization / Last Updated / Execution Links fields to legacy Task records DEV-TASK-001–008, DEV-TASK-010–014, DEV-TASK-016–022, and DEV-TASK-023–037 where absent or non-canonical.
- DEV-TASK-038 already carried the required lifecycle fields; DEV-TASK-030 already carried them and its stale §11 `In Progress` sentence was explicitly marked as a superseded historical snapshot. Its canonical state remains **Ready / Authorized**.
- Mapped the old `Active` values for DEV-TASK-001–006 to **In Progress / Authorized** because their task records document ongoing discovery and unresolved acceptance work. DEV-TASK-007 was normalized without changing its test-only scope.
- Classified DEV-TASK-008, 016, 017, 019 and 023 as **In Review** where deliverables/evidence exist but the Task's own review or acceptance gate remains open. Task 022 remains **In Progress** because the conditional design findings require further design work.
- Kept inactive portfolio Tasks Proposed / Not Authorized; DEV-TASK-029 is Blocked / Suspended; completed SDK consolidation Tasks 024/025 remain Completed / Authorized.
- Created [TASK-TEMPLATE.md](TASK-TEMPLATE.md), added lifecycle and Authorization transition rules to this README, registered DEV-TASK-022, and reconciled the Task Register.
- Added a dated Status log to every registered Task that lacked one; existing status logs in DEV-TASK-030 and DEV-TASK-038 were retained. DEV-TASK-039's own duplicate status-log heading was consolidated.
- Updated [STATUS-BOARD.md](STATUS-BOARD.md) with a distinct In Review queue. The board remains a concise operational view; individual Task files remain authoritative.
- DEV-TASK-009 and DEV-TASK-015 have references in historical records but no corresponding Task file was found in the current Task register/search results. No placeholder Task was invented. Confirm whether these IDs were intentionally retired or their records are stored elsewhere before further registration.

### 2026-12-09 — Remaining validation

- Field-presence checks were run across every Task linked from the canonical register: Status, Authorization, Last Updated, Execution Links and Status log are present.
- Canonical Status values were normalized to the eight-value enum; Authorization values were normalized to the four-value enum. Inactive Proposed Tasks use `Not Authorized`; the Owner-paused Task 029 uses `Suspended`.
- README Task Register and STATUS-BOARD were reconciled against individual Task records, including a dedicated In Review queue.
- GitHub code search found references to DEV-TASK-009 and DEV-TASK-015 only inside later Task records; no corresponding Task file exists on current main. No placeholders were invented. These IDs remain an Owner-confirmation exception before closure.
