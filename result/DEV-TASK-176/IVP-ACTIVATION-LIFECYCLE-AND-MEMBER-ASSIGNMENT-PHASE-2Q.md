# DEV-TASK-176 — IVP Goal-chat Activation Lifecycle & Member Assignment Semantics — Phase 2Q

- Task: DEV-TASK-176 — HCI-01 V0.4 Goal-chat Backend
- Status: `SOURCE EXTRACTION COMPLETE — IMPLEMENTATION DISCREPANCY OPEN`
- Provider baseline: `Idevance/ai-pm@05cbe10f7d5f5ba563361345653bb682d8cdc5db`
- Scope: read-only source/contract reconciliation; no Backend, schema, migration, database, frontend or central protocol changes.

## 1. Purpose and evidence baseline

Phase 2Q closes two remaining Goal-chat-specific extraction items:
1. reconcile Domain Object activation/deactivation with the accepted GoalChat terminal-write guard;
2. extract member-team Assignment write/read semantics and distinguish internal Worker state from REST API surface.

Pinned authoritative inputs:
- Accepted provider-owned HTTP contract: `Idevance/dev-ai-om/result/DEV-TASK-174/HTTP-API-CONTRACT-CANDIDATE.md`, blob `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf`.
- Task contract: `docs/开发/任务/DEV-TASK-176-HCI-01-V0.4-Goal-chat-Backend实现.md`, blob `404af1c35afe1610641ee2d6eec68d3cc2bfc606`.
- Provider files at the pinned HEAD:
  - `crates/pm-application/src/goal_chat/activation.rs` — `c6991552fcc2a2890a05c74248412956849126de`
  - `crates/pm-application/src/goal_chat/member.rs` — `e2acf01974e375d0f7fab253abc073feaae8f581`
  - `crates/pm-application/src/goal_chat/ops.rs` — `fe40a540efca4544bab71e6df904c426122c5ac5`
  - `apps/pm-api/src/pm_goal_chat.rs` — `7c58d8caa647868274a1624c0dc352f38dbc77f5`
  - `crates/pm-application/tests/goal_chat_domain_context.rs` — `f1c28ecf793e55978556f98fbdbe6e2b8030922c`

## 2. Domain Object Activation — confirmed lifecycle discrepancy

### 2.1 Accepted contract

The accepted HTTP contract §210 states the unified terminal guard: when GoalChat is `completed` or `cancelled`, **all user writes** return `409 goal_chat_not_active`; reads remain allowed. The contract also lists Workspace/Domain Context as retained API surface (§22) and preserves explicit activate/deactivate behavior. This guard is independent of U-6: Domain Object activation is a GoalChat-side working-context record, not deletion/removal of a Context Reference.

### 2.2 Actual implementation

At the pinned provider HEAD:
- `activate_domain_object()` validates the reference, calls `load_goal_chat()`, checks Subject membership, then calls a standalone `upsert_activation(..., "active")`.
- `deactivate_domain_object()` follows the same sequence and calls standalone `upsert_activation(..., "inactive")`.
- Neither path checks `goal_chat.status = 'active'`, locks the GoalChat row, nor places an active-status predicate in the upsert.
- `load_goal_chat()` supplies tenant/OwnerScope authorization, not the terminal-write guard.
- API routes expose POST activate and POST deactivate. Existing tests verify idempotency, explicit inactive-row retention, snapshot reads and cross-tenant 404; they do not cover completed/cancelled GoalChat writes.

### 2.3 Finding

<badge color="danger">CONFIRMED SOURCE-LEVEL CONTRACT GAP</badge>

Both activation and deactivation can currently proceed after GoalChat terminalization, subject to normal OwnerScope and Subject membership checks. A race is also possible between terminalization and the standalone upsert because the activation path does not serialize on the GoalChat row. This is a static source finding; it has **not** been reproduced against a running PostgreSQL instance.

Required remediation direction for a later implementation step:
- preserve the accepted universal lock order with GoalChat as the first lock;
- atomically require GoalChat active for both activate and deactivate;
- return the accepted `409 goal_chat_not_active` on terminal GoalChat;
- retain idempotent upsert and explicit inactive history for active GoalChat;
- add real PostgreSQL tests for completed and cancelled states and a terminalization-vs-activation race.

No code change is made in Phase 2Q. The Task authorizes bounded Backend implementation, but this phase was explicitly scoped as source extraction and evidence recording; remediation should be a separately tracked implementation increment with tests and exact-head evidence.

## 3. Member Assignment — internal Worker contract

### 3.1 REST boundary

The Goal-chat API exposes:
- `GET /v1/pm/goal-chats/{goal_chat_id}/executions/{execution_id}/assignments` — read-only participation view.
- No REST create/update/delete/member-management endpoint for member assignments. The accepted HTTP contract explicitly preserves member_team as GoalChat-level orchestration and does not add member-management REST APIs.

The list route first authorizes through `load_goal_chat()`, then reads assignments scoped by tenant + GoalChat + Execution, ordered by `seq_no ASC`. Missing assignments naturally return an empty list; no mutation is performed.

The response is a deliberately reduced disclosure projection:
- id, seq_no, member_key, display_name, status, summary, failure_code;
- no instruction, full result payload, or raw plan text;
- summary is emitted only for completed/failed/skipped rows, truncated to 240 Unicode characters with an ellipsis; pending/running/cancelled rows have no summary;
- missing member catalog display name falls back to member_key.

### 3.2 Plan validation and limits

The Worker validates model-produced plan data before persistence:
- `need_members=true` requires a non-empty assignments list; false requires an empty list.
- Maximum 4 assignments per Execution.
- Member keys must exist in the catalog, be enabled and be unique within the plan.
- Instruction must be non-empty and at most 2,000 Unicode characters.
- Dependencies must point only to earlier sequence numbers; duplicates are rejected rather than normalized.
- Context is exactly `history` or `history+upstream`; the latter requires at least one dependency.
- Sequence numbers are assigned in plan order (1-based).

### 3.3 Persistence, fencing and state transitions

All Assignment writes are subordinate to the parent Execution fence. Every write predicate requires:
- parent Execution status = running;
- matching claim_generation;
- matching lease_token_hash;
- unexpired lease;
- deadline absent or not elapsed.

A zero-row fenced update is treated as stale claim; old Workers cannot write after losing the parent lease.

Observed state transitions:
- initial plan inserts pending rows; insertion is idempotent per Execution (existing rows cause a no-op replay);
- pending → running increments attempt_count;
- running retry increments attempt_count without changing running state;
- running → completed stores findings/payload/provider/model/usage/latency and finished_at;
- pending/running → failed stores failure code/detail and finished_at;
- pending rows whose dependencies failed/skipped become skipped; call-budget exhaustion can skip all remaining pending rows;
- Worker reclaim returns running rows to pending without increasing attempt_count, then fails rows whose attempt budget is already exhausted;
- maximum member attempts = 2; ready members run with concurrency cap = 2;
- parent Execution terminalization/cancellation uses GoalChat → Execution → member_assignment lock order and cancels nonterminal assignments in the same transaction.

No exactly-once provider invocation guarantee is inferred from database fencing. Fencing prevents stale database writes, not a duplicate external provider call after uncertain network outcomes.

### 3.4 Cross-layer distinction

`member_team` is an existing GoalChat-level orchestration mode (DEV-TASK-168), not a GoalDiscussion permission model. The V0.4 rule that Discussion has no member_team field does not remove or redefine this existing GoalChat Worker behavior. Assignment rows are internal orchestration records; the REST route is a safe participation read projection only.

## 4. Contract matrix additions

| Surface | Current source behavior | Accepted contract / rule | Result |
|---|---|---|---|
| Domain Object activate | OwnerScope + Subject membership; standalone active upsert | All user writes require active GoalChat | **Mismatch — confirmed** |
| Domain Object deactivate | OwnerScope + Subject membership; standalone inactive upsert | All user writes require active GoalChat | **Mismatch — confirmed** |
| Activation snapshot/list | OwnerScope + Subject membership; reads active and inactive records | Terminal reads allowed | Consistent |
| Assignment list | OwnerScope; tenant/GoalChat/Execution scoped; safe projection | Existing read-only participation route | Consistent |
| Assignment create/update/delete | Worker-only internal operations; no REST mutation routes | No member-management REST | Consistent |
| Assignment Worker writes | Parent Execution generation/token/lease/deadline fenced | Existing member_team behavior preserved | Source-level consistent; runtime not verified |
| Assignment cancellation | GoalChat → Execution → assignment; transactionally terminalizes rows | Parent terminalization fences Worker writes | Source-level consistent; runtime not verified |

## 5. Verification and limitations

Verified by source inspection at the pinned provider HEAD:
- activation and deactivation application functions and their API routes;
- activation test coverage scope;
- assignment plan validation, persistence/fencing transitions and limits;
- assignment REST route, authorization and response projection;
- accepted HTTP terminal-write guard and GoalChat-level member_team boundary.

Not performed:
- no Backend code change;
- no schema or migration change;
- no PostgreSQL connection or runtime reproduction;
- no unit/integration/concurrency test execution;
- no OpenAPI generation, route probe, CI, deployment or production operation;
- no central IVP edit or approval of the delta proposal.

## 6. Next work

1. Implement the activation terminal guard and serialization in the authorized Goal-chat Backend scope, with regression and real PostgreSQL concurrency tests.
2. Continue remaining route/service contract matrix extraction and reconcile all findings with the accepted provider contract.
3. Only after implementation evidence is available, prepare the central IVP integration proposal for separate Project Control governance. Central protocol remains unchanged; the delta proposal remains PROPOSAL / DRAFT.

**Phase 2Q result:** `SOURCE EXTRACTION COMPLETE — IMPLEMENTATION DISCREPANCY OPEN`.
