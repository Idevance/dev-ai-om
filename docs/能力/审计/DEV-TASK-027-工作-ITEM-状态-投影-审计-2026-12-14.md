# DEV-TASK-027 — Work Item Status Projection Audit

- Date: 2026-12-14
- Audit type: **Read-only source audit**
- AI-PM baseline: `44bd2be64838032f409708d817d80c7959c0ded3`
- Scope: Requirement / ADR / Issue / Risk / Blocker / Task lifecycle-to-`core.work_item.status` projection and Activity Timeline wiring
- Result: **Requirement and ADR transition projection gaps confirmed; Issue, Risk and Blocker transition projection paths confirmed at source level; Task remains wired through its existing single transition hook.**
- Authorization: Existing DEV-TASK-027 read-only source inspection; documentation writes only in `Idevance/dev-ai-om`.
- Runtime / tests: **NOT EXECUTED**. Test source was inspected only.

## 1. Executive result

The six registered Work Item target types do not have a uniform implementation pattern:

| Domain object | Domain state → Work Item semantic mapping | Creation registration | Transition projection | Finding |
|---|---|---|---|---|
| Task | 13-state explicit mapping | Yes | `on_task_transition` | Wired |
| Requirement | `active→open`, `withdrawn→cancelled`, `archived→archived` | Yes | No transition hook found in `transition_lifecycle` | **Gap** |
| ADR | `proposed→open`, `under_review→in_review`, `accepted→done`, `rejected→cancelled`, `superseded/deprecated→archived` | Yes | No projection in submit / approval / supersede / deprecate paths | **Gap** |
| Issue | `open→open`, `resolved→done`, `cancelled→cancelled` | Yes | Shared `semantic_transition` helper | Wired |
| Risk | `identified→open`, `mitigating→in_progress`, `closed→done` | Yes | Shared `semantic_transition` helper | Wired |
| Blocker | `open→blocked`, `cleared→done` | Yes | Shared `semantic_transition` helper | Wired |

The gap is not that the mappings are absent. Requirement and ADR mappings already exist. The gap is that their lifecycle writers do not apply those mappings to the existing Work Item row or append a matching `status_changed` Activity.

## 2. Shared Work Item behavior

At the pinned baseline, `TARGET_TYPES` contains exactly six types: `task`, `requirement`, `adr`, `issue`, `risk`, `blocker`. The application module defines explicit semantic mapping functions for all six.

`ensure_work_item` is deliberately not a status synchronization primitive: on conflict it updates `title` and `updated_at`, but does not update `status`. The Task transition hook and the Issue/Risk/Blocker `semantic_transition` helper therefore perform an explicit status UPDATE after ensuring the registry row exists.

Evidence:
- `crates/pm-application/src/work_item.rs` — blob `659fb3d3feebc468220430ef4e3efb95ecbb2382`; target allowlist and mappings around lines 39–105; `ensure_work_item` around lines 130–175; Task transition hook around lines 420–475.
- PA-05 decision: `docs/architecture/smark-pm-architecture-decisions/PA-05-work-item-and-activity-feed.md` — blob `37748f35ddadafe61912078590fc166bac62bb4d`. Its batch-B wiring list names Task creation + Task transition and Requirement/ADR creation, but does not specify Requirement/ADR lifecycle transition hooks.

## 3. Requirement — transition projection gap

Creation registers a Work Item with `requirement_status_semantic("active")` and appends `created` activity in the same transaction (`requirement.rs:521–545`).

The lifecycle writer `transition_lifecycle` supports:
- `active → withdrawn`
- `withdrawn → active`
- `active|withdrawn → archived`

It updates `delivery.requirement.lifecycle_status`, appends the domain audit record, and commits. It does **not**:
- look up or ensure the corresponding `core.work_item`;
- update `core.work_item.status` using `requirement_status_semantic`;
- append `core.work_item_activity.status_changed`.

The Requirement semantic mapper exists in `work_item.rs`, but at the inspected source baseline its only production call site is the create-time registration path. Revision transitions (draft/submitted/approved/rejected) are a separate revision lifecycle and are not Requirement lifecycle status; they should not be projected as though they were.

Evidence:
- `crates/pm-application/src/requirement.rs` — blob `57cf279321673cc5133e06515795cdd4a616a665`; create wiring lines 521–545; `transition_lifecycle` lines 1008–1068.
- `crates/pm-application/src/work_item.rs` — blob `659fb3d3feebc468220430ef4e3efb95ecbb2382`; `requirement_status_semantic` lines 68–77.
- Search of the pinned source found no `sync_requirement_work_item`, `on_requirement_transition`, or equivalent lifecycle projection hook. This is a source search result, not runtime proof.

**Finding WI-PROJ-01 — High confidence source-level gap:** after a Requirement is withdrawn, restored or archived through the application lifecycle command, its Work Item projection can retain the prior semantic status. No matching status_changed activity is written by that lifecycle path.

## 4. ADR — transition projection gap

ADR creation registers a Work Item using `adr_status_semantic("proposed")` and appends `created` activity (`design/adr.rs:233–260`).

The inspected ADR lifecycle writers include:
- `submit_adr_revision`: first `proposed → under_review` transition (`design/adr.rs:332–409`);
- `decide_approval`: `under_review → accepted|rejected` (`design/approval.rs:545–600`);
- `supersede_adr`: accepted ADR becomes `superseded` (`design/adr.rs`, supersede function);
- `deprecate_adr`: permitted ADR state becomes `deprecated` (`design/adr.rs`, deprecate function).

These paths update the ADR domain row and write the design audit / approval record. None calls `ensure_work_item`, updates `core.work_item.status`, or appends a Work Item `status_changed` activity.

The semantic mapper already defines all six ADR states. The missing behavior is transition-path projection, not vocabulary.

Evidence:
- `crates/pm-application/src/design/adr.rs` — blob `4a43884d2d69302024cf84506ac44bbf041dbf76`; create wiring lines 233–260; submit lines 332–409; supersede and deprecate lifecycle writers in the later portion of the file.
- `crates/pm-application/src/design/approval.rs` — blob `dfaf1aef4828511a90db9dd90a075bf3dfc817e6`; ADR acceptance/rejection update lines 545–600.
- `crates/pm-application/src/work_item.rs` — blob `659fb3d3feebc468220430ef4e3efb95ecbb2382`; `adr_status_semantic` lines 91–104.
- Pinned-source search for `UPDATE design.adr SET status` found the ADR submit path and approval path; both were inspected. The supersede/deprecate writers were inspected in `design/adr.rs`.

**Finding WI-PROJ-02 — High confidence source-level gap:** ADR Work Item status can remain `open` after submission, acceptance, rejection, supersession or deprecation. ADR status changes also do not appear in Work Item Activity Timeline through these paths.

## 5. Issue / Risk / Blocker — transition projection present

The Issue/Risk/Blocker application module has two shared helpers:

- `domain_wiring`: create-time registration + `created` activity.
- `semantic_transition`: ensure the Work Item, explicitly update `core.work_item.status`, and append `status_changed` only when the semantic value changes.

Both are called inside the same transaction as the domain row mutation.

Call paths:
- Issue: `transition_issue` updates `delivery.issue`, then calls `semantic_transition` (`issue_risk.rs:135–195`).
- Risk: `transition_risk` updates `delivery.risk`, then calls `semantic_transition` (`issue_risk.rs:283–338`).
- Blocker: `clear_blocker` updates `delivery.blocker`, then calls `semantic_transition` (`issue_risk.rs:434–478`).
- Shared helper: `issue_risk.rs:501–595`.

Mappings and behavior:
- Issue `resolved→done`; `cancelled→cancelled`.
- Risk `mitigating→in_progress`; `closed→done`.
- Blocker `open→blocked`; `cleared→done`.

The helper updates the projection even when the semantic value does not change, but suppresses a duplicate `status_changed` activity in that case. That matches the PA-05 semantic-change activity rule.

Evidence:
- `crates/pm-application/src/issue_risk.rs` — blob `4af405cc77468d414817e09a3b6cb9582ade0e80`.
- `crates/pm-application/src/work_item.rs` — blob `659fb3d3feebc468220430ef4e3efb95ecbb2382`.

## 6. Task — existing reference implementation

Task creation registers `draft→open` in the same transaction. The single `on_task_transition` hook ensures the row, explicitly updates the semantic status and records `status_changed` only for semantic changes. The source comments identify `apply_task_transition` as the single call site.

Evidence:
- `crates/pm-application/src/pm_write/task.rs` — blob `d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a`; creation wiring in the create-task transaction.
- `crates/pm-application/src/work_item.rs` — blob `659fb3d3feebc468220430ef4e3efb95ecbb2382`; `on_task_transition` implementation.

## 7. Test-source coverage (not executed)

Inspected test sources only:
- `crates/pm-application/tests/work_item.rs` — blob `824eacb25c537f70ef3f6e0f3fce92d2da14e814`. It contains Task create registration, Task transition semantic projection and activity de-duplication cases. The inspected Work Item test file does not provide equivalent Requirement/ADR lifecycle projection cases.
- `crates/pm-application/tests/issue_risk.rs` — blob `fdaacdf630d47bdaafc07e7e43d79c49139ef2e6`. Source tests assert Issue create/resolve/cancel projection, Risk identified/mitigating/closed projection and status_changed counts, and Blocker create/clear projection. These are test-source assertions only.

No test command was run. The existence of assertions is not evidence that they pass on this baseline.

## 8. Reconciled conclusion and boundaries

1. Confirmed projection gaps: Requirement lifecycle and ADR lifecycle do not synchronize their existing Work Item row or write corresponding Work Item status activities.
2. Confirmed working projection paths: Task; Issue; Risk; Blocker.
3. This audit does not recommend treating Requirement Revision state as Requirement lifecycle status. The projection key must remain the parent Requirement's `lifecycle_status`.
4. This audit does not decide whether ADR `rejected` should map to `cancelled` or another unified semantic; it records the existing mapping as implemented.
5. Potential direct SQL writers outside the inspected application lifecycle services (manual SQL, fixtures, operational scripts) are not claimed to be covered. No database trigger was inspected or inferred as a projection mechanism here.
6. No source, schema, migration, API, test, branch, PR or Task status was changed. No tests, services or databases were run.
7. DEV-TASK-027 remains **In Progress / Authorized** for bounded read-only audit and documentation in `dev-ai-om` only. This report is not acceptance and grants no implementation authorization.
