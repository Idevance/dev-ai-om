# DEV-TASK-176 — Gate 0 基线冻结与设计输入核验

- 日期：2026-12-28
- 状态：**GATE 0 PARTIAL — BASELINE IDENTIFIED; IMPLEMENTATION HOLD**
- 任务：DEV-TASK-176 / T-B0…T-B5
- 执行范围：只读 GitHub 源码、迁移、PR 与设计文档核验；本轮没有修改 `Idevance/ai-pm`，没有连接任何数据库，也没有执行 SQL、迁移或测试。

## 1. 当前仓库与 PR 基线

### 1.1 ai-pm 当前默认分支

从 GitHub repository metadata 重新读取：

| 项目 | 核验值 |
|---|---|
| Repository | `Idevance/ai-pm` |
| Default branch | `master`（不是 `main`） |
| Current master HEAD | `601d820522e7efffe94eda345f06b07d75a44882` |
| Historical preflight baseline | `05cbe10f7d5f5ba563361345653bb682d8cdc5db`（仅历史审计基线） |
| PR #89 | OPEN / Draft / Unmerged |
| PR #89 head | `1388778ae50e1bfb07814a708e17380c863cf15a` |
| PR #89 base | `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9` |

PR #89 head 与 Phase 2U exact-HEAD 证据绑定；本轮没有改变 PR 状态或 head。

### 1.2 发现的分支漂移

比较 `master@601d8205` 与 PR #89 head：

- merge-base = PR base `a47db0d5`
- master 相对 PR base：ahead 3 commits
- PR branch 相对 master：ahead 8 commits、behind 3 commits
- 两边已经 diverged；PR branch 尚未包含当前 master 的 3 个提交。

master 的 3 个新增提交涉及：
- `apps/pm-api/tests/pm_goal_chat_member_team_ops.rs`（新增）
- `crates/pm-application/src/goal_chat/member.rs`（修改）
- `crates/pm-application/src/goal_chat/orchestration.rs`（修改）
- `crates/pm-application/tests/goal_chat_member_team.rs`（修改）

**Gate 0 阻断项 G0-BRANCH-01：** 在向 PR #89 继续叠加 T-B0/T-B1 实现之前，必须先把当前 master 的 3 个提交纳入工作基线，并重新验证 PR #89 的 activation guard 与 DEV-TASK-168 member collaboration 之间没有冲突/回归。不要在旧 base 上直接开始新增 migration。PR #89 继续保持 OPEN / Draft / Unmerged；本轮没有执行 rebase/merge/push。

## 2. 当前 Migration inventory

重新读取 `master` 的 `migrations/` 目录：

- 共 **83 个 SQL migration 文件**。
- 最新编号为 **0083**，文件：`0083_goal_chat_member_collaboration.sql`。
- 0083 blob SHA：`ad9e6a6c9d60345464e2398b25b48d6d1fc349c0`。
- 0084、0085 当前均未被占用；可以作为两阶段迁移编号，但写入前仍须在更新后的工作分支再次检查。

当前 Goal-chat 相关迁移（master）：

| Migration | Blob SHA | 作用/关系 |
|---|---|---|
| 0076_goal_chat.sql | `bca43e19620469df75e162d127a29d7249237d35` | Alpha GoalChat / Subject / Message / Execution 等初始模型 |
| 0077_goal_chat_cognition_digest.sql | `ae413d38fc55adbbab484b81fa7df001e3b3fcea` | Subject cognition digest |
| 0078_goal_chat_domain_context.sql | `d5c3439ed732447c33674a42688c1a8d1f3cec9c` | Domain Context、引用/激活相关结构 |
| 0079_task_owner_execution_context.sql | `8f8a9432f4c09d15457cad005026cb10477a8f83` | Task owner/execution context；非 GoalChat 核心迁移，但属于当前迁移链 |
| 0080_work_package_product_anchors.sql | `a3bcee98546595f65b9fbebfb7fd013abfd9d38d` | WorkPackage Product anchors |
| 0081_acceptance_revision_evidence_projection.sql | `b8502e2e0fd589839b0fef5a0379bdbe39e801ba` | Acceptance/revision evidence projection |
| 0082_team_application.sql | `b4ed9d3d02a45214dd260bbb349e6e649055b2d7` | Team application |
| 0083_goal_chat_member_collaboration.sql | `ad9e6a6c9d60345464e2398b25b48d6d1fc349c0` | DEV-TASK-168 GoalChat member collaboration |

0076–0083 的完整 SQL 已重新读取；当前链已包含 0079–0082 等非 GoalChat 迁移，不能把 0083 当作旧审计基线的自然延续而跳过编号检查。0083 还承载 DEV-TASK-168 成员协作结构，后续迁移必须保留其既有行为。

## 3. Accepted design artifacts 与 SHA reconciliation

Owner acceptance record：`result/DEV-TASK-174/OWNER-DESIGN-ACCEPTANCE-2026-12-27.md`，当前 main blob `1e94e0988a1d606cb2c82e170e48c19d070a1b5e`。

### 3.1 记录中的原始接受 blob

| Artifact | 原始 Owner-accepted blob |
|---|---|
| BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md | `3266f171d1db3362c100d635b4e5f3c3180bc4a8` |
| MIGRATION-0084-0085-EXECUTABLE-SQL.md | `92ec3044db09263bb532a92cb43a4d62df786c64` |
| HTTP-API-CONTRACT-CANDIDATE.md | `fae469d80883e2918d9956544ff19435bed97deb` |
| TRACEABILITY-MATRIX-OQ-I-AC.md | `5a384678ea9285a2158aeb7d54075954d40a55f1` |

### 3.2 当前 main 上修订轮 6 blob

| Artifact | Current blob | Reconciliation |
|---|---|---|
| Physical model | `e6c04b17049d5bd620979c04b14909a22a5c80db` | R6 文本同步 DEV-032 的 U-5/U-6；内容涉及 legacy_inactive、引用不可移除、清空重建选项废止、迁移前盘点/备份/恢复验证前置。不是原始 accepted blob。 |
| Migration SQL candidate | `acdee27acf9e4d1ea0ab88f0754f557ec331dec0` | R6 增加迁移前置说明；报告称未改可执行 SQL 语句，但新文件 blob 与原始接受 blob 不同。不得仅凭相同意图声称 blob 相同。 |
| HTTP API contract | `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf` | 已由 Owner acceptance record 的 R6 update 明确接受，替换原 blob；HTTP route/DTO/error/auth/idempotency 语义未变。 |
| Traceability matrix | `e7324000d314de8f21e97a4bd737b48e64b5d97c` | R6 同步 DEV-032 / Vue 3 唯一规划方向、DEV-TASK-176/177 状态；仍明确 BT/CT/FT 需在实现任务执行。不是原始 accepted blob。 |

### 3.3 设计权威判定

1. 原始 Owner-accepted Backend baseline 仍可由 Owner acceptance record 精确追溯。
2. DEV-决策-032 D32-1/D32-2 是后续项目级 Owner 决策：U-5 Option A 数据映射保留、迁移前盘点与可恢复备份/恢复验证、inactive Subject 逐行 Owner 分诊；U-6 引用创建后持久保留，不提供移除/撤销/删除。
3. R6 physical model / migration candidate / traceability matrix 是当前一致性修订文件，但其新 blob 并未在 Owner acceptance record 中被逐一替换为 accepted blob。HTTP contract R6 blob 则已明确接受。
4. Gate 1 实现不得把“文档最新 blob”与“原始接受 blob”混为一谈。实施时应以原始接受设计语义 + DEV-032 后续明确决策为组合权威；对 R6 中任何超出上述决策的差异，先形成逐项差异表并请求 Owner/项目控制确认，不自行扩张语义。
5. R6 报告称 Migration SQL 的可执行语句未修改；本轮确认新旧文件 blob 不同且头部/迁移前置说明有变更。尚未对全部 SQL 语句做完整 token-level 等价证明，因此本报告不声称已证明整份 SQL 完全相同。

## 4. Runtime role / migration execution baseline

当前 `apps/pm-api/src/main.rs`（master blob `f5177f84ae7d831549f083800be89000f2db5268`）显示：

- 进程通过单一 `DATABASE_URL` 建立 PgPool。
- 同一 pool 执行 `sqlx::migrate!("../../migrations").run(&pool)`，随后供业务服务使用。
- `migrations/0066_fixture_team_lockdown.sql`（blob `9448c4a67d23e86d3a0e6f52c9bb2e409549f6d1`）明确记载当前部署形态下 pm-api 以迁移角色运行；迁移角色与应用运行时角色相同，迁移角色亦为函数属主。

这与 DEV-TASK-174 accepted physical model / migration candidate 的角色隔离前置不一致。T-B0 必须解决迁移主体与运行时应用主体分离、专用 triage verifier/authorizer/timeline function 能力边界及 NOLOGIN/NOINHERIT/non-member 约束；不能只创建角色而继续由单一 DATABASE_URL 执行所有操作。

当前 `AGENTS.md` blob `8085ce4f31f6327bca87f2b9625ef4a7b1b744e3` 与 `docs/architecture/engineering-lifecycle-policy.md` blob `557d772f46c7457d25d8bf05a0d392e9caa02e9b` 默认 Greenfield / 不做从未发布行为的数据迁移。DEV-TASK-176 §3.1 已记录 Owner 对本任务 U-5 的窄范围例外：仅映射经盘点确认的 Alpha/local GoalChat 数据；不得推广至其他数据或任务。该例外不授权生产/Alpha DB 操作。

## 5. Current code / route / test surface census

### 5.1 GoalChat application modules (master)

`crates/pm-application/src/goal_chat/` 当前包含：

`activation.rs`, `cognition.rs`, `discovery.rs`, `domain_object.rs`, `execution.rs`, `fingerprint.rs`, `lifecycle.rs`, `member.rs`, `mod.rs`, `ops.rs`, `orchestration.rs`, `refresh.rs`, `workspace.rs`.

这证明已有较完整的 Alpha/legacy application surface，但不等于 V0.4 的独立 GoalDiscussion/SubjectDiscussion、统一 timeline、context-reference 追加写入能力已实现。

### 5.2 Provider route surface

`apps/pm-api/src/pm_goal_chat.rs` 是当前 GoalChat provider route module（master blob `7c58d8caa647868274a1624c0dc352f38dbc77f5`）。中央 IVP 仍为 existing implementation inventory / full route-level extraction pending；DEV-TASK-174 的 HTTP candidate 是 provider-owned contract 候选，不能擅自把 IVP delta proposal 当成已批准中央协议。

### 5.3 Existing tests

master 上已有：
- `crates/pm-application/tests/goal_chat_domain_context.rs`
- `crates/pm-application/tests/goal_chat_execution.rs`
- `crates/pm-application/tests/goal_chat_cognition_refresh.rs`
- `crates/pm-application/tests/goal_chat_member_team.rs`

PR #89 的 `activation.rs` / `goal_chat_domain_context.rs` 变更只证明 Domain Object activation 与 GoalChat terminalization 的并发 guard。它不构成 migration、trusted ODR、Discussion timeline、V0.4 REST API 或 Worker/Output re-anchor 的实现证据。

## 6. Object → route → test delta map (Gate 0 working map)

| V0.4 target | Current source anchor | Gate 0 finding / implementation delta |
|---|---|---|
| GoalChat + GoalDiscussion 1:1 | 0076; application `ops.rs` / `lifecycle.rs`; `pm_goal_chat.rs` | Existing Alpha GoalChat/Conversation-shaped semantics require re-anchor to accepted GoalDiscussion model; inspect exact table/handler references during Gate 1. |
| Subject + SubjectDiscussion 1:1, parent/abolish/pointers | 0076 / 0078; `workspace.rs`, `domain_object.rs`, `activation.rs` | Existing Subject operations exist; accepted composite ownership, direct-child, pointer-clearing and abolished invariants require explicit reconciliation. |
| Unified Discussion timeline / sequence | 0076 / 0078; current message handlers and `goal_chat_domain_context.rs` | No 0084/0085 migration exists; no current accepted V0.4 timeline table/function implementation established by this inventory. |
| Persistent Context Reference | 0078; `domain_object.rs` / context APIs | Existing domain-context references are not proof of V0.4 timeline anchoring, append-only database enforcement, or opaque cursor contract. No removal semantics may be introduced. |
| Trusted ODR + capability roles | 0066 + `main.rs` | Current single-role migration/runtime shape conflicts with target capability separation; T-B0 foundational work. |
| Two-stage inactive triage | 0076 / 0078; no 0084/0085 | No migration 0084/0085 found. Requires snapshot digest, trusted authorization, per-row Owner triage ledger and fail-closed 0085. |
| Execution / Output anchoring | 0076 / 0083; `execution.rs`, `orchestration.rs` | Legacy Worker/execution behavior exists. V0.4 source Discussion anchoring and accepted Output provenance still require explicit mapping and zero-regression proof. |
| Tests | four existing GoalChat integration test files above | Existing tests are legacy baseline evidence, not completion of accepted BT/CT matrix. All new migration, catalog/ACL, role, concurrency and route contract tests remain obligations. |

This is a source-surface map, not a complete table/column/constraint/handler matrix. Before SQL authoring, Gate 1 must produce a full inventory of 0076–0083 GoalChat objects, exact current Rust SQL call sites, route handlers/DTO/auth/error/idempotency and test fixtures.

## 7. Gate 0 result and mandatory next steps

### Completed
- [x] Confirmed current default branch and exact master HEAD.
- [x] Re-read complete migration directory; latest is 0083.
- [x] Re-read 0076–0083 migration files and pinned their blob SHAs.
- [x] Re-fetched current Owner acceptance record and four DEV-TASK-174 design artifacts.
- [x] Identified original accepted blobs vs R6 current blobs and recorded the distinction.
- [x] Re-read current Greenfield policy, migration/runtime role evidence and GoalChat source/test directory census.
- [x] Compared PR #89 with current master and identified three-commit drift.

### Not yet complete / hold points
- [ ] G0-BRANCH-01: bring current master commits into the DEV-TASK-176 implementation work branch, then revalidate PR #89 tests and DEV-TASK-168 member collaboration behavior. No branch update was performed in this Gate 0 pass.
- [ ] Complete line-level reconciliation of current R6 physical model / migration candidate / traceability against original accepted blobs and DEV-032; record any remaining nontrivial semantic delta.
- [ ] Produce the full 0076–0083 table/column/constraint/index/FK inventory and current GoalChat application SQL-call-site map.
- [ ] Produce route-by-route V0.4 HTTP delta map: current method/path/handler/DTO/auth/error/idempotency vs accepted contract.
- [ ] Freeze updated baseline manifest against the synchronized work branch before authoring 0084.

**Gate decision:** Do not start writing 0084/0085 SQL yet. T-B0/T-B1 design-to-executable work may begin only after branch synchronization and completion of the exact schema/route delta inventory. No production/Alpha database access, no migration execution, no merge/deployment, and no DEV-TASK-177 activation are authorized.

## 8. PR #89 branch synchronization completed (2026-12-28)

After the Gate 0 report was first recorded, current `master@601d820522e7efffe94eda345f06b07d75a44882` was merged into `feat/dev-task-176-hci01-v04-backend`.

- Merge commit: `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`.
- Merge commit parents: current master `601d8205...` and former PR head `1388778a...`.
- Merge tree SHA: `ed63d0a0b28ca4fbf048c59393fb43481349bc35`.
- Current PR #89 HEAD: `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`.
- Compare current master → PR head: ahead 9, behind 0; merge base is current master.
- PR #89 remains OPEN / Draft / Unmerged / mergeable.
- Original PR activation and test files were retained exactly as branch blobs when constructing the merge tree; current-master DEV-TASK-179 files were retained from the master tree.
- PR description updated to disclose the new HEAD and stale CI/review boundary.

**Validation boundary:** no workflow run or combined status was returned for the synchronized HEAD at the time of this check. Prior run `52229984362` and Phase 2U review are tied to former HEAD `1388778a...`; they are not new-head CI or full-merge independent review. No CI PASS is claimed for `fc1ec7dd...`.

This completes the branch synchronization item G0-BRANCH-01. The remaining Gate 0 holds (full schema and SQL call-site inventory, route-by-route contract delta, and final design-delta reconciliation) remain open. No migration SQL was authored or executed.

## 9. GoalChat schema inventory (master@601d8205)

### 9.1 Existing GoalChat tables

The current 0076–0083 chain creates/extends the following live GoalChat tables (the list below excludes unrelated delivery/core/ai tables modified by 0079–0082):

| Migration | Live table | Current purpose / important anchors |
|---|---|---|
| 0076 | `goal_chat.goal_chat` | Aggregate root; tenant + Project XOR Product OwnerScope; current_subject_id; active/completed/cancelled lifecycle |
| 0076 | `goal_chat.main_conversation` | One conversation per GoalChat; next_sequence counter |
| 0076 | `goal_chat.subject` | Legacy Root + derived Subject tree; parent_subject_id / fork_message_id; active/inactive |
| 0076 | `goal_chat.goal` | Goal records and pending/confirmed state |
| 0076 | `goal_chat.message` | User/team_reply messages; MainConversation sequence; client submission idempotency; execution linkage |
| 0076 | `goal_chat.execution` | queued/running/completed/failed/cancelled; lease/fencing; source message/subject |
| 0076 | `goal_chat.context_manifest` | Immutable model-call manifest/fingerprint per execution/call_no |
| 0076 | `goal_chat.output` | GoalChat-owned retained output; source Subject; maturity/revision |
| 0076 | `goal_chat.output_source` | Output → source Message provenance with ordinal |
| 0076 | `goal_chat.handoff` | Sender-side immutable package snapshot and prepared/submitted state |
| 0078 | `goal_chat.subject_domain_object_activation` | Subject Domain Object activation state; one row per Subject/ref, active/inactive |
| 0078 | `goal_chat.cognition_refresh` | Subject cognition refresh state machine and lease/fencing |
| 0083 | `goal_chat.team_member` | Seeded member catalog, enabled/role contract/participation |
| 0083 | `goal_chat.member_assignment` | Per-Execution member assignment, dependency/context, status, findings, usage and provider/model |

0077 adds a cognition JSON shape constraint to `subject`. 0083 also alters existing AI model-policy role-key constraints and adds GoalChat collaboration fields to existing tables (including `goal_chat` / `execution`) and manifest fields; the table above is not a complete cross-schema inventory.

### 9.2 Key structural invariants in the existing schema

- GoalChat OwnerScope is exactly Project XOR Product; composite tenant FKs bind the aggregate.
- Legacy Root Subject is identified by both `parent_subject_id` and `fork_message_id` being NULL; derived Subject has both non-NULL. One Root per GoalChat is enforced by a partial unique index.
- Message sequence is unique per MainConversation; message kind/speaker shape separates user and team_reply. User submission fingerprint is 32 bytes.
- Execution source binds tenant/GoalChat/conversation/subject/message/kind through composite FK; one Execution per source message; only one active Execution per Subject.
- Execution lease/fencing shape is enforced by CHECK constraints; context_manifest has unique (tenant, execution, call_no) and 32-byte fingerprint.
- Domain Object activation is unique per Subject/ref and keeps inactive rows rather than deleting them.
- Cognition refresh is a separate lease/fenced state machine with explicit queued/running/completed/failed shape.
- Output provenance currently points to source Subject and source Messages. 0085 candidate re-anchors this provenance to Discussion objects.
- 0083 member_assignment is Execution-scoped; it is not a Discussion timeline model.

### 9.3 Candidate 0084/0085 shape (design input only; not implemented)

Current R6 Migration SQL candidate blob `acdee27acf9e4d1ea0ab88f0754f557ec331dec0` contains:
- 0084 additive prep: six append-only triage/authorization tables (`subject_triage_owner_decision`, `subject_triage_authorization_revocation`, `subject_triage_decision_delegate`, `subject_triage_batch`, `subject_triage_batch_closure`, `subject_legacy_triage`); snapshot/digest verification helpers; five controlled write entry points; effective/pending views; immutable ledger triggers and capability grants.
- 0085 single-transaction migration: seven new tables (`goal_discussion`, `subject_discussion`, `subject_legacy_root`, two legacy-root archive tables, `discussion_timeline_entry`, `context_reference`); re-anchor/backfill of message/execution/output/GoalChat/Subject; deterministic timeline sequence mapping; strict append function; immutability and pointer guards; privilege changes.
- Role preconditions are explicitly external bootstrap prerequisites in the candidate. 0084 does not itself create the deployment roles; the deployment/runtime configuration must create and securely wire them before migration.
- Candidate 0084 requires `READ COMMITTED` at all five controlled write entry points. Current `main.rs` still runs SQLx migrations through the same `DATABASE_URL` pool used by the application. This is an implementation architecture gap, not solved by adding role names in SQL comments.
- No 0084/0085 file exists in current master; this section is design inventory only, not evidence of implementation.

## 10. Current application SQL call-site inventory

Source-pinned table-name scan of current GoalChat application modules (master):

| Module | Directly referenced GoalChat objects |
|---|---|
| `activation.rs` | `subject_domain_object_activation` |
| `domain_object.rs` | `goal_chat`, `subject`, `subject_domain_object_activation` |
| `lifecycle.rs` | `goal`, `goal_chat`, `handoff`, `output`, `output_source` |
| `ops.rs` | `execution`, `goal_chat`, `member_assignment`, `team_member` |
| `workspace.rs` | `goal`, `goal_chat`, `message`, `output`, `output_source`, `subject` |
| `execution.rs` | `context_manifest`, `execution`, `goal_chat`, `main_conversation`, `member_assignment`, `message` |
| `orchestration.rs` | `execution`, `goal_chat`, `member_assignment`, `message` |
| `refresh.rs` | `cognition_refresh`, `goal_chat`, `subject`, `subject_domain_object_activation` |
| `cognition.rs` | `subject` |
| `member.rs` | `context_manifest`, `execution`, `goal_chat`, `member_assignment`, `team_member` |
| `discovery.rs` | `goal_chat`, `output`, `subject` |

The source modules above were fetched from current master. This is a bounded table-name scan, not a complete query-by-query SQL inventory: dynamically composed SQL, unqualified references, cross-schema joins, shared service helpers and migration/test-only SQL require a deeper pass. Before implementing 0085, each query must be mapped to changed columns, changed FKs, Discussion identity and transaction/lock order; in particular message append, execution claim/finalization, Output source reads/writes, cognition refresh and member-team orchestration.

## 11. Current route vs accepted V0.4 provider contract

Current provider router is `apps/pm-api/src/pm_goal_chat.rs` (master blob `7c58d8caa647868274a1624c0dc352f38dbc77f5`). Current registrations include:
- GoalChat create/list/detail.
- Subject list + `POST /subjects` currently mapped to legacy `fork_subject`; Subject select route.
- Goal list/create/update/confirm.
- Output create/get/update/retain and cross-GoalChat Output discovery.
- Subject Workspace, Domain Object list/detail/activate/deactivate, activation list.
- Cognition read/refresh/list/detail.
- Execution detail/assignments/cancel and collaboration-mode PATCH (DEV-TASK-168).
- GoalChat complete/cancel, handoff create/list/mark-submitted.
- Legacy message reads at `GET /goal-chats/{gcid}/subjects/{sid}/messages`; message append at `POST /goal-chats/{gcid}/messages`.

Accepted provider-owned V0.4 HTTP contract (R6 blob `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf`) states existing GoalChat/Goal/Output/Workspace/Domain Context/cognition/refresh/handoff/lifecycle/Execution/member-team surfaces remain, while the following are V0.4 deltas:

| V0.4 contract surface | Current provider router | Required delta |
|---|---|---|
| `GET /goal-chats/{gcid}/discussions` | absent | Add GoalDiscussion + SubjectDiscussion listing |
| `GET /goal-chats/{gcid}/discussions/{did}` | absent | Add Discussion metadata and writable/read-only projection |
| `GET /goal-chats/{gcid}/discussions/{did}/timeline` | absent | Add unified message + context-reference keyset pagination |
| `GET /goal-chats/{gcid}/discussions/{did}/context-references` | absent | Add read-only reference projection |
| `POST /goal-chats/{gcid}/discussions/{did}/messages` | legacy GoalChat-level append | Re-anchor append to a writable Discussion; strict timeline append + idempotency |
| `POST /goal-chats/{gcid}/discussions/{did}/context-references` | absent | Create persistent timeline reference; no remove/delete API |
| `POST /goal-chats/{gcid}/subjects` | currently legacy fork_subject | Change request semantics to create derived Subject with idempotency key; do not treat legacy fork route as already conformant |
| `PUT /subjects/{sid}/current-direction` and `/final-conclusion` | absent | Add two pointer write endpoints + active-target/clear/abolish guards |
| `PUT /subjects/{sid}/name` | absent | Add formal naming confirmation |
| `GET /subjects/{sid}/abolish-preview`, `POST /subjects/{sid}/abolish` | absent | Add preview + confirmed abolish; clear direct-parent pointers and preserve history |
| Subject list | existing `GET /subjects` | Expand to full tree with archived/abolished history and new status projection |
| GoalChat/Subject message paths | legacy Conversation/Subject paths | Keep legacy paths only per explicit compatibility/disposition; new canonical message API is Discussion-scoped |

Existing DEV-TASK-168 four member-team routes are present and must be preserved; they are not V0.4 Discussion/timeline implementation. No central IVP contract file is edited by this Gate 0 work.

## 12. Gate 0 status after branch sync and inventory pass

- [x] Current master baseline pinned; PR branch synchronized at `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`.
- [x] Current 0076–0083 GoalChat live-table inventory recorded.
- [x] Existing application module → table-name surface recorded.
- [x] Current provider route surface compared with accepted V0.4 route deltas.
- [x] Candidate 0084/0085 object and capability shape recorded as design-only.
- [ ] Full query-by-query SQL / lock-order map remains open.
- [ ] Full route handler/DTO/auth/error/idempotency matrix remains open.
- [ ] Complete original accepted blob vs R6 candidate semantic diff remains open.
- [ ] Fresh exact-HEAD CI on synchronized PR head remains required before relying on PR branch tests.
- [ ] Confirm runtime/migration-role deployment wiring plan and safe isolated fixture before implementing T-B0/T-B1.

**Gate 0 decision remains PARTIAL.** Branch drift is resolved, and the main object/route delta is now explicit. However, the remaining query-level, role-wiring and acceptance-artifact reconciliation work is material to the safety of 0084/0085. Do not author or execute those migrations yet.

### 12.1 Exact-HEAD CI triggered after synchronization

GitHub Actions automatically triggered Tiered CI Run `52247176011` for synchronized PR HEAD `fc1ec7dd1b2970739e7f140dce8102bd31d875b9` (event: `pull_request`; workflow `CI Tiered`). At the latest observation:
- Change impact triage: SUCCESS.
- Tier 2 jobs: Linux test archive, public registry build/Clippy, Windows mirror-lock and Linux doctests were IN_PROGRESS.
- Three Tier 1 affected-closure jobs: SKIPPED by selector; not PASS.
- No final run conclusion was available yet.

Run URL: https://github.com/Idevance/ai-pm/actions/runs/52247176011

This run is correctly bound to the synchronized exact HEAD. Until completion, no new-head CI PASS is claimed.

### 12.2 Exact source-blob identity after synchronization

The two files changed by PR #89 relative to current master were fetched at both former reviewed HEAD `1388778ae50e1bfb07814a708e17380c863cf15a` and synchronized HEAD `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`. Their Git blob SHAs are identical:

| File | Blob SHA at former HEAD | Blob SHA at synchronized HEAD |
|---|---|---|
| `crates/pm-application/src/goal_chat/activation.rs` | `700f0ca4759f9c2333909efac7038e7cd4500c5c` | same |
| `crates/pm-application/tests/goal_chat_domain_context.rs` | `70e8c8b72d39bea22c38aca54b34375745ac5022` | same |

GitHub compare `master...feat/dev-task-176-hci01-v04-backend` reports exactly these two files as the branch delta; the three master-side DEV-TASK-179 changes are now in the common base. This establishes source-blob identity for the previously reviewed activation/test patch, but it is **not** a new independent review of the merge commit and does not replace exact-HEAD CI. Run `52247176011` remains in progress.


## 13. DDL declaration census and exact-HEAD CI refresh (2026-12-28)

### 13.1 Migration DDL census

The current master files 0076–0083 were fetched individually and scanned for explicit CREATE TABLE, ALTER TABLE, named CONSTRAINT, and CREATE INDEX declarations. This is a declaration census, not a substitute for a full catalog snapshot or a parsed column-by-column schema manifest.

| Migration | CREATE TABLE | ALTER TABLE targets | Named constraints (distinct) | Index declarations |
|---|---:|---:|---:|---:|
| 0076 | 10 | 3 | 60 | 12 |
| 0077 | 0 | 1 | 1 | 0 |
| 0078 | 2 | 1 | 16 | 5 |
| 0079 | 0 | 4 | 6 | 1 |
| 0080 | 0 | 17 | 61 | 8 |
| 0081 | 0 | 5 | 10 | 0 |
| 0082 | 1 | 0 | 4 | 3 |
| 0083 | 2 | 5 | 8 | 1 |

Exact source blobs remain those recorded in §2. 0079–0081 materially alter non-GoalChat schemas and must remain in the complete migration-chain baseline, even though 0084/0085 are GoalChat-focused. 0083 alters ai.team_llm_model_policy, ai.project_ai_model_override, goal_chat.goal_chat, goal_chat.execution, and goal_chat.context_manifest, and creates goal_chat.team_member and goal_chat.member_assignment. The later implementation must explicitly preserve these DEV-TASK-168 fields, role keys, assignment constraints, and runtime behavior.

### 13.2 Exact synchronized-head CI refresh

A fresh read of GitHub Actions Run [52247176011](https://github.com/Idevance/ai-pm/actions/runs/52247176011) and its 12 jobs confirms it is bound to exact HEAD fc1ec7dd1b2970739e7f140dce8102bd31d875b9.

At this observation:
- SUCCESS (5): change impact triage; Linux test archive; public-registry build/Clippy; Windows mirror-lock; Linux workspace doctests.
- SKIPPED (3): Windows affected-closure checks; Rust quick checks; Rust affected-closure tests. Skipped is not PASS.
- IN_PROGRESS (4): Linux full-workspace test shards 1/4, 2/4, 3/4 and 4/4. Each had entered the complete-workspace test partition step; none had a final conclusion at this observation.
- No final workflow conclusion was available. Do not record exact-HEAD CI as PASS until all four shards finish and the run conclusion is terminal.

### 13.3 Gate 0 remaining work

This DDL census improves the migration-chain map but does not close the remaining Gate 0 obligations:
1. Full column-by-column and constraint/FK/index semantics manifest for the 0076–0083 GoalChat tables, including cross-migration alterations.
2. Query-by-query SQL call-site and transaction/lock-order map across activation, lifecycle, workspace, execution, orchestration, member, refresh, cognition and discovery.
3. Route-by-route current-vs-contract DTO, status, authorization, error and idempotency extraction, including explicit legacy-route disposition and preservation of DEV-TASK-168 member routes.
4. A line-level semantic reconciliation of the original Owner-accepted physical/migration/traceability blobs with their R6 current blobs and DEV-032. HTTP R6 blob ba3af590b0fd0c6b932596a990e39b6d38d1c0bf is separately accepted by the appended Owner acceptance update; do not generalize that acceptance to the other three artifacts.
5. Runtime/migration principal separation and deployment wiring design, plus an isolated PostgreSQL fixture/rehearsal plan. No live/Alpha/production database is to be accessed.

**Decision remains GATE 0 PARTIAL — IMPLEMENTATION HOLD.** The synchronized branch and current migration numbering are verified. Do not start authoring 0084/0085 until the above query/schema/route and acceptance-input reconciliations are complete.


## 14. Route, SQL-call-site and transaction-lock inventory (2026-12-28)

### 14.1 Source-pinned application modules

Current master source blobs fetched for this inventory:

| Module | Blob SHA | SQL/query markers | Referenced relations observed by source scan |
|---|---|---:|---|
| activation.rs | c6991552fcc2a2890a05c74248412956849126de | 2 | goal_chat.subject_domain_object_activation |
| domain_object.rs | b1bc73c1235ad80c4f4d12ecb9690b0b7bfd9e3e | 7 | goal_chat.goal_chat, delivery.requirement, core.product_project_link, delivery.work_package, goal_chat.subject, goal_chat.subject_domain_object_activation |
| lifecycle.rs | 90e3b6941925f845929673e1e0f50f630d369e16 | 11 | goal_chat.goal_chat, goal_chat.output, goal_chat.output_source, goal_chat.goal, goal_chat.handoff |
| ops.rs | fe40a540efca4544bab71e6df904c426122c5ac5 | 6 | goal_chat.execution, goal_chat.goal_chat, goal_chat.member_assignment, goal_chat.team_member |
| workspace.rs | 4074e95bd4992f1eedb49cf0c24c99db35031ce8 | 22 | goal_chat.goal, goal_chat.goal_chat, goal_chat.subject, goal_chat.message, goal_chat.output, goal_chat.output_source |
| execution.rs | cfcc105f7461bf75596c2ea35f977e5c4b6b8426 | 22 | goal_chat.execution, goal_chat.goal_chat, goal_chat.context_manifest, goal_chat.main_conversation, goal_chat.message, goal_chat.member_assignment |
| orchestration.rs | b6b4a73d337c72e940ad9c20e28b00b602d8ad96 | 2 | goal_chat.message, goal_chat.member_assignment, goal_chat.execution |
| member.rs | e02c2690509b8c64941d4cee45da8b8d8539db9c | 16 | goal_chat.member_assignment, goal_chat.execution, goal_chat.team_member, goal_chat.goal_chat, goal_chat.context_manifest |
| refresh.rs | f4dcc0792bb9ab28aa075f1977beaab25b05b230 | 16 | goal_chat.cognition_refresh, goal_chat.goal_chat, goal_chat.subject, goal_chat.subject_domain_object_activation |
| cognition.rs | d71601eacadafaaadad3de40b71776d00d258276 | 3 | goal_chat.subject |
| discovery.rs | 8b3b49ef10631af59d7cf1b157efb7dea147b108 | 1 | goal_chat.output, goal_chat.subject, goal_chat.goal_chat, core.product, core.product_member, core.principal |

Counts are lexical source markers, not an assertion that each marker is a unique SQL statement or that dynamic SQL is fully captured. The relation scan is likewise bounded to explicit SQL relation tokens.

### 14.2 Transaction and lock-order observations

- lifecycle.rs: terminalization flows begin transactions and lock the GoalChat aggregate row first (observed at source lines 51–53 and 156–157 in the fetched master blob); handoff state write uses conflict-safe insert semantics.
- ops.rs: Execution cancellation begins a transaction and locks GoalChat before continuing (around source lines 150–154).
- workspace.rs: four transaction paths observed locking GoalChat first (around source lines 108–109, 147–148, 375–376 and 399–400).
- execution.rs: documented and implemented claim order is GoalChat row first, then Execution row with FOR UPDATE SKIP LOCKED, followed by state/lease revalidation. Other execution write paths lock Execution and/or GoalChat and need a complete cross-function order graph before migration changes.
- refresh.rs: documented claim order is GoalChat first, then cognition_refresh with FOR UPDATE SKIP LOCKED; refresh writes also lock GoalChat in observed transaction paths.
- orchestration.rs: multiple transactions exist for assignment and execution/member orchestration writes; this pass located transaction starts but did not establish every lock acquisition or cross-module ordering.
- activation.rs: activation upsert is conflict-safe; its PR #89 lifecycle guard serializes through GoalChat-first locking. It must be rechecked against the complete execution/refresh/orchestration lock graph after schema re-anchoring.

This is an initial lock-order map, not a complete deadlock proof. Before implementing 0085, enumerate each transaction by public function, all row locks in acquisition order, transaction isolation assumptions, external calls inside/outside transaction, and retry/error behavior. Preserve existing GoalChat-first ordering where applicable and prove no inversion is introduced by Discussion/Subject locks.

### 14.3 Current provider route inventory

Source: apps/pm-api/src/pm_goal_chat.rs, master blob 7c58d8caa647868274a1624c0dc352f38dbc77f5. The current provider registers:

| Current method/path suffix | Handler | V0.4 status |
|---|---|---|
| POST/GET /goal-chats | create_goal_chat / list_goal_chats | Existing surface retained |
| GET /goal-chats/{goal_chat_id} | get_goal_chat | Existing surface retained |
| GET/POST /goal-chats/{goal_chat_id}/subjects | list_subjects / fork_subject | POST semantics must change to accepted Subject creation; legacy fork behavior cannot be presumed conformant |
| POST /goal-chats/{goal_chat_id}/subjects/{subject_id}/select | select_subject | Existing surface; reconcile current pointer behavior with V0.4 pointer model |
| GET/POST /goal-chats/{goal_chat_id}/goals | list_goals / create_goal | Existing surface retained |
| PUT /goal-chats/{goal_chat_id}/goals/{goal_id} | update_goal | Existing surface retained |
| POST /goal-chats/{goal_chat_id}/goals/{goal_id}/confirm | confirm_goal | Existing surface retained |
| POST /goal-chats/{goal_chat_id}/outputs | create_output | Existing surface retained; provenance re-anchor required |
| GET/PUT /goal-chats/{goal_chat_id}/outputs/{output_id} | get_output / update_output | Existing surface retained; provenance re-anchor required |
| POST /goal-chats/{goal_chat_id}/outputs/{output_id}/retain | retain_output | Existing surface retained |
| GET /goal-chats/{goal_chat_id}/subjects/{subject_id}/workspace | get_workspace | Existing surface retained; Discussion references may alter projection |
| GET /goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects | list_domain_objects | Existing surface retained |
| GET /goal-chats/{goal_chat_id}/subjects/{subject_id}/domain-objects/{authority}/{object_type}/{object_id} | get_domain_object | Existing surface retained |
| POST .../domain-objects/activate, POST .../domain-objects/deactivate | activation handlers | Existing surface retained; lifecycle guard must survive |
| GET .../subjects/{subject_id}/activations | list_activations | Existing surface retained |
| GET .../subjects/{subject_id}/cognition | get_subject_cognition | Existing surface retained |
| POST/GET .../subjects/{subject_id}/cognition/refresh | request_cognition_refresh / list_cognition_refreshes | Existing surface retained |
| GET .../subjects/{subject_id}/cognition/refresh/{refresh_id} | get_cognition_refresh | Existing surface retained |
| GET .../executions/{execution_id} | get_execution | DEV-TASK-168 surface; preserve |
| GET .../executions/{execution_id}/assignments | list_assignments | DEV-TASK-168 surface; preserve |
| POST .../executions/{execution_id}/cancel | cancel_execution | DEV-TASK-168 surface; preserve |
| PATCH .../collaboration-mode | patch_collaboration_mode | DEV-TASK-168 surface; preserve |
| POST .../complete, POST .../cancel | lifecycle handlers | Existing surface retained |
| POST/GET .../handoffs | create_handoff / list_handoffs | Existing surface retained |
| POST .../handoffs/{handoff_id}/mark-submitted | mark_handoff_submitted | Existing surface retained |
| GET /goal-chat-outputs/discover | discover_outputs | Existing surface retained |
| GET .../subjects/{subject_id}/messages | list_subject_messages | Legacy path; explicit compatibility disposition required |
| POST .../messages | append_message | Legacy GoalChat-level append; V0.4 canonical append is Discussion-scoped |

The following accepted V0.4 routes are absent from the current router: GET discussions; GET discussion detail; GET discussion timeline; GET discussion context-references; POST discussion messages; POST discussion context-references; PUT Subject current-direction; PUT Subject final-conclusion; PUT Subject name; GET abolish-preview; POST abolish. Subject creation route remains path-compatible but its body/idempotency/semantics require rework. Full DTO/auth/error/idempotency comparison is not yet complete; no central IVP change is made by this inventory.

### 14.4 Gate 0 status

The source and route inventories now identify concrete modules and route gaps, but they do not yet close Gate 0. Outstanding: parse complete DDL column and FK semantics; enumerate every SQL query and transaction lock graph (not only relation tokens and transaction starts); compare every route DTO/status/auth/error/idempotency field against the accepted HTTP contract; and finish semantic line-by-line reconciliation of physical model, executable migration candidate and traceability matrix against the originally accepted blobs plus DEV-032. No 0084/0085 SQL has been authored or executed.


## 15. Accepted-design blob reconciliation and terminal CI refresh (2026-12-28)

### 15.1 Owner-accepted design inputs — exact blob comparison

Re-fetched the Owner acceptance record and all four design artifacts from current `main`, then fetched the three originally accepted artifacts at the recorded acceptance commit `131bfa038cc04aa8ceaa8ffb50666e9dd434a2c1`.

| Artifact | Original Owner-accepted blob | Current main blob | Gate 0 disposition |
|---|---|---|---|
| Backend physical model | `3266f171d1db3362c100d635b4e5f3c3180bc4a8` | `e6c04b17049d5bd620979c04b14909a22a5c80db` | Changed in R6; current blob explicitly says pending control/Owner recheck. Not treated as accepted. |
| Executable migration 0084/0085 candidate | `92ec3044db09263bb532a92cb43a4d62df786c64` | `acdee27acf9e4d1ea0ab88f0754f557ec331dec0` | R6 says only precondition wording changed and executable SQL statements unchanged; nevertheless new blob is not the exact accepted blob and has not been separately re-accepted. Treat as pending reconciliation, not silently accepted. |
| Provider-owned HTTP contract | `fae469d80883e2918d9956544ff19435bed97deb` | `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf` | **ACCEPTED replacement** by the appended Owner acceptance update in `OWNER-DESIGN-ACCEPTANCE-2026-12-27.md`. HTTP route/DTO/error/auth/idempotency semantics unchanged; document remains provider-owned DRAFT and does not amend central IVP. |
| OQ/I/AC traceability matrix | `5a384678ea9285a2158aeb7d54075954d40a55f1` | `e7324000d314de8f21e97a4bd737b48e64b5d97c` | Changed in R6; current blob says pending control/Owner recheck. Not treated as accepted. |

The current Owner acceptance record blob is `1e94e0988a1d606cb2c82e170e48c19d070a1b5e`. It expressly accepts the R6 HTTP replacement blob only. It does not extend acceptance to the R6 physical model, migration candidate or traceability matrix. The original accepted baseline remains the authority for those three artifacts unless and until a separate exact-blob Owner decision is recorded.

### 15.2 Migration location and current route source

- Confirmed migration 0083 is at repository-root `migrations/0083_goal_chat_member_collaboration.sql`, blob `ad9e6a6c9d60345464e2398b25b48d6d1fc349c0`. The previously guessed `crates/pm-db/migrations` and `crates/pm-infrastructure/migrations` paths are not the repository location.
- Re-fetched current provider router `apps/pm-api/src/pm_goal_chat.rs` from `master`. Handler code consistently extracts `AuthedPrincipal`, derives `ActingPrincipal` server-side, and delegates authorization to application services. Examples observed: create/list/detail, Subject list/fork/select, message list/append, Goal/Output operations, Domain Object activation, cognition/refresh, lifecycle and execution/member-team handlers.
- The handler-level review confirms status patterns already inventoried (201 create, 200 idempotent message replay, 202 cognition refresh). It does not yet establish a complete route-by-route DTO/auth/error/idempotency comparison against the accepted HTTP contract. That remains open; no route code was changed.

### 15.3 Exact synchronized-head CI — terminal result

GitHub Actions Run [52247176011](https://github.com/Idevance/ai-pm/actions/runs/52247176011) is now `completed / success`, bound to PR #89 synchronized HEAD `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`.

| Job group | Final result |
|---|---:|
| Change impact triage | SUCCESS |
| Linux test archive | SUCCESS |
| Public-registry build / Clippy / migration-version uniqueness / formatting | SUCCESS |
| Windows mirror-lock checks | SUCCESS |
| Linux workspace doctests | SUCCESS |
| Linux full-workspace test shards 1/4, 2/4, 3/4, 4/4 | 4 × SUCCESS |
| Windows affected-closure checks | SKIPPED |
| Rust quick checks | SKIPPED |
| Rust affected-closure tests | SKIPPED |

Total: **9 successful jobs, 3 skipped jobs, 0 failed jobs**. The workflow conclusion is success. The three skipped jobs remain skipped, not PASS; the four Linux shards executed the complete-workspace test partitions. This CI result is exact-head evidence for the synchronized PR branch, not evidence that unimplemented V0.4 acceptance criteria or 0084/0085 migration tests have passed.

### 15.4 Gate 0 decision

Gate 0 remains **PARTIAL — IMPLEMENTATION HOLD**. The original accepted artifacts are now pinned against current blobs, and the one accepted R6 replacement (HTTP contract) is distinguished from the three unaccepted R6 revisions. CI is terminal and successful with the three explicit skips above.

Still required before authoring 0084/0085:
1. Complete semantic reconciliation of current R6 physical model, migration candidate and traceability matrix against their original accepted blobs; obtain/record Owner disposition for each changed artifact before treating it as implementation authority.
2. Complete column/constraint/FK/index and relevant policy/trigger/function semantics for 0076–0083; the existing declaration census is not a complete schema manifest.
3. Complete query-by-query transaction and lock-order graph across all affected application modules.
4. Complete route-by-route DTO, status, authorization, error and idempotency matrix against the accepted HTTP blob `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf`, including explicit legacy route disposition and DEV-TASK-168 route preservation.
5. Specify migration/runtime principal separation, isolated PostgreSQL fixture and backup/restore rehearsal evidence plan.

No 0084/0085 SQL has been authored or executed. No Alpha/production database was accessed. PR #89 remains OPEN / Draft / Unmerged. No merge, deployment, release or DEV-TASK-177 activation is authorized.


## 16. Migration 0076–0083 GoalChat schema semantic manifest — first pass

All eight migration files were re-fetched from `Idevance/ai-pm/master` at `601d820522e7efffe94eda345f06b07d75a44882`. The following is a source-derived manifest of the GoalChat-specific declarations and adjacent cross-domain changes. It is a first-pass DDL extraction, not a live PostgreSQL catalog dump.

### 16.1 Exact migration blobs

| Migration | File | Blob SHA | Direct GoalChat impact |
|---|---|---|---|
| 0076 | `migrations/0076_goal_chat.sql` | `bca43e19620469df75e162d127a29d7249237d35` | Creates core GoalChat schema and 10 tables |
| 0077 | `migrations/0077_goal_chat_cognition_digest.sql` | `ae413d38fc55adbbab484b81fa7df001e3b3fcea` | Adds Subject cognition digest + version |
| 0078 | `migrations/0078_goal_chat_domain_context.sql` | `d5c3439ed732447c33674a42688c1a8d1f3cec9c` | Creates activation and cognition-refresh tables |
| 0079 | `migrations/0079_task_owner_execution_context.sql` | `8f8a9432f4c09d15457cad005026cb10477a8f83` | No direct GoalChat DDL; changes Task owner/execution-context model |
| 0080 | `migrations/0080_work_package_product_anchors.sql` | `a3bcee98546595f65b9fbebfb7fd013abfd9d38d` | No direct GoalChat DDL; extensive WorkPackage anchor/FK/index exchange |
| 0081 | `migrations/0081_acceptance_revision_evidence_projection.sql` | `b8502e2e0fd589839b0fef5a0379bdbe39e801ba` | No direct GoalChat DDL; changes Task acceptance, evidence, AI projection |
| 0082 | `migrations/0082_team_application.sql` | `b4ed9d3d02a45214dd260bbb349e6e649055b2d7` | No direct GoalChat DDL; creates core.team_application |
| 0083 | `migrations/0083_goal_chat_member_collaboration.sql` | `ad9e6a6c9d60345464e2398b25b48d6d1fc349c0` | Adds collaboration mode, member directory, assignment DAG and usage fields |

### 16.2 GoalChat table inventory

| Table | Origin | Key columns / role | Database invariants observed |
|---|---|---|---|
| `goal_chat.goal_chat` | 0076 + 0083 | tenant, Project/Product owner XOR, current Subject, lifecycle status/revision, collaboration_mode | tenant/id anchor; owner-binding unique anchors; status/finished_at shape; XOR; same-tenant owner FKs; deferred current-Subject composite FK; collaboration_mode ∈ single_lead/member_team |
| `goal_chat.main_conversation` | 0076 | one conversation per GoalChat; next_sequence | unique tenant+GoalChat; sequence nonnegative; same-tenant GoalChat FK |
| `goal_chat.subject` | 0076 + 0077 | parent/fork pair, title/description/status, cognition_digest/version | same-GoalChat parent FK; parent/fork null-pair; one root partial unique index; status active/inactive; cognition JSON object and nonnegative version |
| `goal_chat.goal` | 0076 | lightweight Goal fields/status/revision | revision >= 1; status pending/confirmed; same-tenant GoalChat FK |
| `goal_chat.message` | 0076 | conversation/subject/sequence, speaker/kind/content, metadata/attachments, actor, submission ID/fingerprint, execution | unique conversation sequence; strict user/user vs assistant/team_reply shape; JSON object/array checks; partial unique user submission; one team reply per execution; same-tenant conversation/subject/execution composite FKs |
| `goal_chat.execution` | 0076 + 0083 | source message/subject, status, lease fencing triple, retry counters, deadline_at | state/lease/finished_at matrix; generation/attempt nonnegative; source kind=user; unique source message; one queued/running per Subject partial unique; source message composite FK; deadline_at nullable |
| `goal_chat.context_manifest` | 0076 + 0083 | immutable call manifest/fingerprint/provider/model; optional member/status/usage/latency | call_no >= 1; fingerprint 32 bytes; manifest object; unique execution+call_no; member/status/usage fields added nullable |
| `goal_chat.output` | 0076 | source Subject, title/content, maturity/retained_at/revision | maturity draft/confirmed; revision >= 1; same-tenant Subject FK |
| `goal_chat.output_source` | 0076 | Output ↔ source Message with ordinal | composite PK; ordinal >= 0; unique source message per Output; composite FKs to Output/Message |
| `goal_chat.handoff` | 0076 | immutable snapshot, fingerprint, sender principal, OwnerScope and state | 32-byte fingerprint; JSON object snapshot; OwnerScope XOR; state check; tenant/GoalChat and Project/Product owner-binding composite FKs |
| `goal_chat.subject_domain_object_activation` | 0078 | Subject + external object reference + authority/type/id + active/inactive | unique object ref per Subject scope; shape regex checks; state check; same-tenant GoalChat and Subject FKs |
| `goal_chat.cognition_refresh` | 0078 | Subject refresh lifecycle, lease fencing, attempts, digest versions, compared/result JSON | lifecycle/lease state check; generation/attempt nonnegative; one queued/running per Subject partial unique; same-tenant GoalChat/Subject FKs |
| `goal_chat.team_member` | 0083 | global member_key, display names, role contract, participation/enabled/revision | unique member_key; role_contract object; participation enum; revision >= 1; seeded 3 members with ON CONFLICT DO NOTHING |
| `goal_chat.member_assignment` | 0083 | Execution/member/seq, instruction, dependency array, context, lifecycle/result/usage | seq >= 1; instruction trimmed length 1–2000; context/status enum; nonnegative counters; result payload object; composite Execution FK; unique seq and scoped ID; terminal/completed/failed shape checks |

This inventory contains **14 GoalChat tables** across 0076, 0078 and 0083. 0077 and 0083 extend existing tables. It does not infer runtime authorization from FKs: role membership, Subject lineage visibility, append-only guarantees, message idempotency fingerprint computation, Output provenance completeness and worker fencing remain partly or wholly application/service/test responsibilities.

### 16.3 Important cross-migration semantics

- 0076 establishes tenant-scoped composite anchors and FKs; GoalChat history is designed for retention, with no explicit cascade deletion path in the GoalChat tables.
- 0076 creates the deferred `goal_chat.goal_chat.current_subject_id` FK to permit aggregate/root-Subject insertion order within one transaction.
- 0076's Message and Execution constraints encode a strict user submission / team reply model. The partial indexes enforce one active Execution per Subject and one team reply per Execution, while the full completion invariant (completed Execution must have reply) is not established by a simple CHECK.
- 0078 adds Domain Object activation and cognition refresh as distinct records; refresh is a leased worker lifecycle, not the authoritative Domain Object itself.
- 0083 adds global team-member catalogue (no tenant_id), three seeded roles, per-GoalChat collaboration mode defaulting to `single_lead`, member assignments tied to parent Execution, and nullable usage fields on context_manifest. The member_assignment schema does not itself establish a FK from member_key to team_member.member_key or enforce DAG acyclicity; these require application validation/tests.
- 0079–0081 alter non-GoalChat Task/WorkPackage/Evidence/AI projection models. They are not GoalChat tables, but remain part of the complete database baseline and cannot be omitted from whole-chain migration rehearsal or schema checksum.
- 0082 adds `core.team_application` with status check and partial unique pending-application index; it is not part of GoalChat but is present in the same migration chain.

### 16.4 DDL surface not found in 0076–0083 source scan

The source-level declaration scan found no GoalChat-specific RLS policy, trigger or stored procedure/function declaration in these eight migration files. This is a statement about these migration sources only, not proof that the live database has no policies/triggers/functions from earlier migrations or out-of-band provisioning. No live catalog was queried.

### 16.5 Remaining schema proof obligations

Before 0084/0085 authoring, continue with:
1. Expand every GoalChat CHECK/FK/unique/index into a complete definition including referenced key, partial predicate, deferrability and delete action; validate no relevant earlier migration or baseline role grants are missing.
2. Inspect the actual runtime query set against this schema, especially all writes touching GoalChat, Subject, Message, Execution, cognition_refresh, activation, context_manifest and member_assignment.
3. Establish whether append-only / immutable / capability isolation requirements are absent from current DDL and must be introduced by 0084/0085, rather than assumed from service conventions.
4. Reconcile 0083 DEV-TASK-168 member-team semantics with V0.4 re-anchoring without weakening assignment, lease, role-key or execution invariants.

This §16 is a first-pass semantic manifest. It does not close Gate 0 and does not authorize migration implementation.


## 17. GoalChat SQL callsite and transaction-lock graph — first pass

The 11 GoalChat application modules were re-fetched from `Idevance/ai-pm/master@601d820522e7efffe94eda345f06b07d75a44882`. Blob pins:

| Module | Blob SHA | SQL / transaction callsite markers (lexical count) |
|---|---|---:|
| activation.rs | `c6991552fcc2a2890a05c74248412956849126de` | 2 |
| domain_object.rs | `b1bc73c1235ad80c4f4d12ecb9690b0b7bfd9e3e` | 7 |
| lifecycle.rs | `90e3b6941925f845929673e1e0f50f630d369e16` | 16 |
| ops.rs | `fe40a540efca4544bab71e6df904c426122c5ac5` | 11 |
| workspace.rs | `4074e95bd4992f1eedb49cf0c24c99db35031ce8` | 31 |
| execution.rs | `cfcc105f7461bf75596c2ea35f977e5c4b6b8426` | 41 |
| orchestration.rs | `b6b4a73d337c72e940ad9c20e28b00b602d8ad96` | 12 |
| member.rs | `e02c2690509b8c64941d4cee45da8b8d8539db9c` | 26 |
| refresh.rs | `f4dcc0792bb9ab28aa075f1977beaab25b05b230` | 22 |
| cognition.rs | `d71601eacadafaaadad3de40b71776d00d258276` | 4 |
| discovery.rs | `8b3b49ef10631af59d7cf1b157efb7dea147b108` | 1 |

Counts are source markers, not counts of unique SQL statements or public transactions.

### 17.1 Established lock sequences

| Public/transaction path | Observed lock sequence | Implication |
|---|---|---|
| GoalChat complete/cancel lifecycle (`lifecycle.rs`) | GoalChat `FOR UPDATE` first; subsequent lifecycle/handoff reads and writes are in that transaction | GoalChat is the serialization root for terminalization |
| Execution claim (`execution.rs::try_claim_one`) | GoalChat `FOR UPDATE` → Execution `FOR UPDATE SKIP LOCKED` → state/deadline revalidation → Execution update | Explicit GoalChat-first worker claim order |
| Execution finalize (`execution.rs::finalize_completed`) | GoalChat `FOR UPDATE` → Execution `FOR UPDATE` with generation/token/lease fence → Conversation sequence update → Output create/retain → reply/finalization writes | Finalize is serialized against GoalChat terminalization and Execution claim |
| Context manifest gated append (`execution.rs::append_context_manifest_gated`) | Execution `FOR UPDATE` with fencing → context_manifest insert | Execution is the serialization row for same-execution call_no allocation; no GoalChat lock in this path |
| Cognition refresh claim (`refresh.rs::try_claim_refresh_one`) | GoalChat `FOR UPDATE` → cognition_refresh `FOR UPDATE SKIP LOCKED` → Subject digest version read → refresh update | GoalChat-first order aligns with Execution claim |
| Workspace Subject/Goal mutations (`workspace.rs`) | Four observed transaction entry points lock GoalChat first; mutation follows | GoalChat-first is established for those four paths |
| Execution cancellation (`ops.rs`) | GoalChat `FOR UPDATE` → Execution state mutation/cancellation effects | Aligns with lifecycle/worker lock root |
| Member assignment fenced writes (`member.rs`) | Most operations are guarded by parent Execution fencing predicates; `resume_assignments_tx` explicitly updates Execution before assignment rows | Execution → assignment ordering is visible, but not all orchestration call chains have been enumerated |

### 17.2 Important uncovered transaction shapes

- `execution.rs` contains paths that lock Execution without first locking GoalChat (e.g. gated context-manifest append). These are not automatically unsafe, but they must be included in the global lock graph, especially where later code in the same transaction may touch GoalChat/Conversation/Subject.
- `orchestration.rs` contains multiple transaction starts and calls into member assignment helpers. A transaction-start/SQL-marker scan is insufficient to prove which row is first locked. Each public orchestration path must be traced through helper calls and actual SQL lock behavior.
- `member.rs` often relies on `EXISTS` fencing predicates against Execution rather than explicit `FOR UPDATE`; PostgreSQL UPDATE row-lock acquisition and concurrent parent-Execution updates still need to be considered. The helper-level SQL does not by itself prove a consistent order for every concurrent path.
- `workspace.rs` has transaction helpers that accept an existing connection/transaction. The four GoalChat-first entry points do not prove every caller follows that order; all callers must be traced.
- `domain_object.rs`, `activation.rs`, `cognition.rs` and `discovery.rs` include read/write callsites whose transaction boundaries and lock behavior require function-level expansion. In particular, the Phase 2U activation fix must be checked against the current synchronized PR tree, not assumed from master source alone.

### 17.3 Gate 0 lock-graph closure criteria

The global graph is not yet proven. Before 0084/0085 authoring, enumerate every public transaction entry point in the 11 modules and record (a) all explicit `FOR UPDATE/SHARE` locks, (b) row locks implicitly acquired by UPDATE/INSERT/FK checks, (c) lock order across GoalChat, Subject, Conversation, Message, Execution, cognition_refresh, activation, context_manifest, Output and member_assignment, (d) external/model calls inside versus outside transactions, (e) retry and error behavior, and (f) isolation assumptions. Then check for cycles and define the allowed order for new Discussion/Timeline/Subject rows.

No deadlock-freedom claim is made by this first-pass map. Gate 0 remains PARTIAL; no 0084/0085 SQL was authored or executed.


## 18. Provider HTTP route-to-contract delta — source-pinned first pass

### 18.1 Exact source pins

| Source | Ref / blob |
|---|---|
| Current provider router | Idevance/ai-pm/apps/pm-api/src/pm_goal_chat.rs @ master 601d820522e7efffe94eda345f06b07d75a44882; blob 7c58d8caa647868274a1624c0dc352f38dbc77f5 |
| Original Owner-accepted HTTP baseline | fae469d80883e2918d9956544ff19435bed97deb |
| Current R6 provider-owned HTTP candidate | Idevance/dev-ai-om/result/DEV-TASK-174/HTTP-API-CONTRACT-CANDIDATE.md; blob ba3af590b0fd0c6b932596a990e39b6d38d1c0bf |
| Owner acceptance record | 1e94e0988a1d606cb2c82e170e48c19d070a1b5e |

The current R6 HTTP blob is the only R6 replacement explicitly accepted by the Owner acceptance record. It is used here as the HTTP semantic baseline; this does not mean the central IVP was amended. Central protocol/IVP-AI-PM-HTTP-001.md remains unchanged.

### 18.2 Current route registration vs V0.4

| Current route | Current handler / behavior | V0.4 disposition |
|---|---|---|
| POST /goal-chats; GET /goal-chats; GET /goal-chats/{gcid} | create/list/detail; create returns 201; list uses exact OwnerScope | Retain; detail drops current_subject_id and adds Discussion summary / GoalDiscussion ID |
| GET /goal-chats/{gcid}/subjects | list_subjects | Retain; response must align to full Subject tree and V0.4 states |
| POST /goal-chats/{gcid}/subjects | fork_subject; ForkSubjectRequest; 201 | Keep path, replace semantics: create Subject + 1:1 SubjectDiscussion; no fork-message anchor/history inheritance; optional client_request_id replay |
| POST /goal-chats/{gcid}/subjects/{sid}/select | select_subject | Retire; current-subject selection removed |
| GET /goal-chats/{gcid}/subjects/{sid}/messages | list_subject_messages; sequence cursor | Retire; replace with Discussion timeline |
| POST /goal-chats/{gcid}/messages | append_message; GoalChat-level request | Retire; replace with Discussion-scoped append |
| GET/POST /goal-chats/{gcid}/goals; PUT /goals/{goal_id}; POST /goals/{goal_id}/confirm | Goal list/create/update/confirm | Retain; no new Goal endpoint |
| POST /outputs; GET/PUT /outputs/{output_id}; POST /outputs/{output_id}/retain | Output create/read/update/retain | Retain; add Discussion provenance; caller cannot reassign owner/provenance |
| GET /subjects/{sid}/workspace | get_workspace | Retain as compatible projection only; reconcile Discussion visibility/state |
| GET /subjects/{sid}/domain-objects and detail; POST activate/deactivate; GET activations | Domain Object and activation surface | Retain; do not confuse Domain Object deactivation with Context Reference removal |
| GET /subjects/{sid}/cognition; POST/GET cognition/refresh; GET refresh/{rid} | cognition and refresh | Retain; preserve read-only history and terminal guards |
| GET /executions/{eid}; GET assignments; POST execution cancel | DEV-TASK-168 Execution/member-team | Retain; preserve security-safe projection and fencing |
| PATCH /collaboration-mode | patch_collaboration_mode | Retain unchanged |
| POST /complete; POST /cancel | GoalChat lifecycle | Retain; preserve terminalization/write-epoch fencing |
| POST/GET /handoffs; POST mark-submitted; GET /goal-chat-outputs/discover | sender-side handoff and retained Output discovery | Retain |

### 18.3 V0.4 routes absent from current provider router

| Required method/path | Contract behavior | Current status |
|---|---|---|
| GET /goal-chats/{gcid}/discussions | GoalDiscussion + SubjectDiscussion list | ABSENT |
| GET /goal-chats/{gcid}/discussions/{did} | Discussion metadata / writable state | ABSENT |
| GET /goal-chats/{gcid}/discussions/{did}/timeline | Unified message + Context Reference keyset timeline; opaque cursor {v,g,d,s,k} | ABSENT |
| GET /goal-chats/{gcid}/discussions/{did}/context-references | Timeline-derived reference projection | ABSENT |
| POST /goal-chats/{gcid}/discussions/{did}/messages | Discussion-scoped append + idempotent replay | ABSENT |
| POST /goal-chats/{gcid}/discussions/{did}/context-references | Persistent reference creation; no removal endpoint | ABSENT |
| PUT /goal-chats/{gcid}/subjects/{sid}/current-direction | Direct active-child pointer | ABSENT |
| PUT /goal-chats/{gcid}/subjects/{sid}/final-conclusion | Independent final-conclusion pointer | ABSENT |
| PUT /goal-chats/{gcid}/subjects/{sid}/name | Active-human naming and server-generated confirmation provenance | ABSENT |
| GET /goal-chats/{gcid}/subjects/{sid}/abolish-preview | Read-only pointer/in-flight execution preview | ABSENT |
| POST /goal-chats/{gcid}/subjects/{sid}/abolish | Guarded abolition, archive and pointer clearing | ABSENT |

### 18.4 Cross-cutting contract gaps

1. Discussion identity and timeline: current provider is MainConversation/Subject oriented; GoalDiscussion/SubjectDiscussion, unified timeline, cursor contract and Context Reference projection are absent.
2. Subject creation: current path is compatible but fork semantics are not. V0.4 requires zero history inheritance and zero automatic reference, with optional idempotency key.
3. Message append/read: current GoalChat-level append and Subject-scoped list must be replaced by Discussion-scoped paths. Target idempotency is Discussion-scoped and cursor binds GoalChat + Discussion + kind.
4. Lifecycle/pointers/name: current select route is not equivalent to two independent direct-child pointers. Pointer updates, naming confirmation and abolition guards are absent.
5. Authorization: handlers derive ActingPrincipal from server-side AuthedPrincipal. This alone does not prove each application service enforces active-human-only writes and OwnerScope fail-closed 404; service-level evidence remains to be traced.
6. Errors/status/idempotency: wrappers show 201 create, 202 cognition refresh and 200 message replay. V0.4 route-specific errors (invalid_cursor, discussion_archived, goal_chat_not_active, discussion_execution_conflict) and all replay/409 shapes are not implemented or contract-tested.
7. Execution/Output: preserve DEV-TASK-168 fencing; re-anchor internal Execution and Output provenance to Discussion without exposing lease secrets or allowing caller-controlled provenance.
8. Context Reference permanence: no delete/remove/revoke endpoint is allowed. Domain Object deactivate is a separate feature and must not be repurposed.

### 18.5 Conclusion and closure criteria

The pinned provider router is a legacy Alpha/S1+later-slice surface, not a V0.4-compliant route surface. The Discussion and Subject lifecycle routes above are absent; existing paths require explicit retain/change/retire dispositions. This is a registration + contract semantic first pass, not a full handler/service proof. Gate 0 closure still requires exact DTO fields, status codes, ApiError mapping, service authorization predicates, transaction boundaries, idempotency replay shapes and regression tests for every retained/changed/retired route. No central IVP file was modified. No 0084/0085 SQL was authored or executed. Gate 0 remains PARTIAL / IMPLEMENTATION HOLD.


## 19. 0076–0083 DDL constraint/index semantics — second-pass source census

All eight migration files were re-fetched at master 601d820522e7efffe94eda345f06b07d75a44882. Blob pins remain those recorded in §2/§16. This section expands the first-pass manifest by checking actual declaration sites; it is still a source census, not a live PostgreSQL catalog dump.

### 19.1 GoalChat core (0076–0078)

| Table | Important enforced constraints | Index / deletion semantics |
|---|---|---|
| goal_chat.goal_chat | PK id; tenant/id unique; owner Project XOR Product; revision >=1; active vs completed/cancelled + finished_at shape; composite tenant OwnerScope FKs | owner-scope binding unique anchors; no explicit ON DELETE action on GoalChat FKs (PostgreSQL default NO ACTION) |
| main_conversation | PK; one per GoalChat; tenant/id and scope anchors; next_sequence >=0 | unique tenant+GoalChat and scope anchor; FK default NO ACTION |
| subject | PK; scope anchor; status active/inactive; parent/fork pair nullness; same-GoalChat parent FK; same-GoalChat fork-message FK | partial unique one root per GoalChat; parent lookup partial index; current_subject FK is DEFERRABLE INITIALLY DEFERRED; FKs default NO ACTION |
| goal | PK; scope anchor; revision >=1; pending/confirmed status | GoalChat FK default NO ACTION |
| message | PK; scope anchor; source-binding composite unique; conversation sequence unique; user/user vs assistant/team_reply field matrix; metadata object; attachments array; conversation/subject FKs | partial unique user client_submission_id; partial unique one team_reply per Execution; subject/sequence lookup; FKs default NO ACTION |
| execution | PK; scope/reply anchors; one per source message; status/lease/finalization matrix; generation/attempt nonnegative; source kind=user; composite conversation/subject/source-message bindings | partial unique one queued/running per Subject; claimable and expired-lease indexes; FKs default NO ACTION |
| context_manifest | PK; call_no>=1; fingerprint 32 bytes; manifest object; scope anchor; unique execution+call_no | Execution FK default NO ACTION |
| output | PK; scope anchor; revision>=1; maturity draft/confirmed; source Subject FK | retained-output index; FK default NO ACTION |
| output_source | composite PK output+ordinal; ordinal>=0; unique output+source message; scoped FKs to Output and Message | FK default NO ACTION |
| handoff | PK; scope and tenant identity anchors; 32-byte fingerprint; OwnerScope XOR; state and snapshot-object checks; GoalChat + owner-binding composite FKs | created-time lookup; FKs default NO ACTION |

0077 adds subject.cognition_digest JSON-object shape and 0078 adds nonnegative cognition_digest_version. 0078 adds activation rows with unique (tenant, GoalChat, Subject, authority, object_type, object_id), constrained identifier shapes and active/inactive state; its Subject/GoalChat FKs default NO ACTION. cognition_refresh has explicit queued/running/completed/failed lease/state shape, nonnegative generation/attempt counters, one active refresh per Subject partial unique index, and claimable/expired/history indexes. Activation and refresh are distinct records and neither is a Context Reference table.

### 19.2 DEV-TASK-168 extension (0083)

- team_member: global catalogue with unique member_key; role_contract must be JSON object; participation optional/required; revision >=1; three idempotently seeded members.
- goal_chat.collaboration_mode is NOT NULL default single_lead and constrained to single_lead/member_team; execution.deadline_at is nullable.
- member_assignment: Execution-scoped composite FK; unique sequence per Execution; unique scoped anchor; seq_no>=1; instruction trimmed length 1..2000; context_spec/status vocabularies; nonnegative attempt/usage/latency; terminal-shape, completed-shape and failed-shape checks; Execution lookup index.
- member_assignment.member_key is not a FK to team_member; dependency array acyclicity is not a database constraint. Catalog membership, dependency graph validity and runtime transition rules therefore require application validation and tests.
- context_manifest gains nullable member_key/status/usage/latency fields with status and nonnegative numeric checks; no FK from member_key to team_member is declared.
- 0083 does not declare RLS policies, triggers or stored functions in this migration. This is a file-level statement only, not a claim about live catalog state or objects created elsewhere.

### 19.3 Adjacent migrations 0079–0082 are part of the same baseline

0079 changes Task owner scope (Project XOR Product), task code uniqueness/indexing and tenant/task revision anchors; 0080 re-anchors WorkPackage and its children/references from Project to Product with numerous explicit ON DELETE RESTRICT constraints and drops legacy project_id columns; 0081 adds revision-bound acceptance, Evidence source and Product-document projection constraints; 0082 creates core.team_application with status check, principal/team FKs, explicit ON DELETE CASCADE only for team deletion, and a partial unique pending-application index. These are not GoalChat tables, but they are in the migration chain and must not be omitted from migration numbering, role/privilege or regression analysis.

### 19.4 Delete-action and database-enforcement findings

1. The 0076–0078 and 0083 GoalChat foreign keys generally omit ON DELETE, so PostgreSQL default NO ACTION applies; the migrations do not provide a general hard-delete cascade for GoalChat history.
2. Explicit ON DELETE RESTRICT is common in 0079–0081 adjacent delivery/Product anchors; 0082 explicitly uses CASCADE only on team_application.team_id → core.team.
3. Key semantic invariants remain application/transaction obligations: at least one Root (DDL enforces at most one), fork lineage visibility, completed Execution requiring a team_reply, member_key catalogue membership, assignment DAG acyclicity, and complete worker/assignment state-machine rules.
4. No source declaration in 0076–0083 establishes the V0.4 strict Discussion timeline append function, append-only trigger set, trusted ODR capability roles or two-stage inactive triage system. Those are target 0084/0085 candidate mechanisms, not existing implementation.
5. The source-level scan is not a proof of the live database catalog. No database connection, catalog query, migration execution or fixture rehearsal occurred.

### 19.5 Remaining Gate 0 schema closure

Before SQL authoring, still required: full column/type/null/default manifest for all GoalChat tables; exact unique-index predicates and query consumers; source-to-target mapping against the current R6 physical-model candidate and original Owner-accepted blob; exact 0083 member_team preservation tests; and isolated catalog/ACL/role/backup-restore rehearsal design. Gate 0 remains PARTIAL / IMPLEMENTATION HOLD.


## 20. R6 physical-model / migration-candidate exact-blob reconciliation

### 20.1 Exact accepted and current blob comparison

| Artifact | Original Owner-accepted blob | Current R6 blob | Static comparison result |
|---|---|---|---|
| BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md | 3266f171d1db3362c100d635b4e5f3c3180bc4a8 | e6c04b17049d5bd620979c04b14909a22a5c80db | Body from first substantive section onward is byte-identical; only frontmatter/revision and decision wording changed (one additional header line). |
| MIGRATION-0084-0085-EXECUTABLE-SQL.md | 92ec3044db09263bb532a92cb43a4d62df786c64 | acdee27acf9e4d1ea0ab88f0754f557ec331dec0 | All four fenced SQL blocks are byte-identical. Non-SQL prose has one substantive addition in §0 before the role preconditions; no SQL block changed. |
| TRACEABILITY-MATRIX-OQ-I-AC.md | 5a384678ea9285a2158aeb7d54075954d40a55f1 | e7324000d314de8f21e97a4bd737b48e64b5d97c | Textual R6 changes synchronize DEV-032/Vue 3 status and task status; all BT/CT/FT assertions remain defined but unexecuted. No evidence of a changed executable test assertion was found in the reviewed diff. |

### 20.2 Physical-model delta classification

The physical-model R6 changes are limited to revision/status/authority wording and the following DEV-032 alignments: (a) U-5 Option A mapping/retention is the sole migration direction and clear/rebuild is retired; (b) migration requires inventory plus recoverable backup and restore verification; (c) legacy_inactive remains read-only and cannot be inferred as abolished or assigned a fabricated abolished_at; (d) U-6 means Context References persist with no removal/revocation/deletion endpoint, state or implicit cleanup. The substantive model sections are unchanged from the accepted blob. These changes are consistent with the later project-level DEV-032 decisions, but the new physical-model blob itself has not been separately recorded as an Owner-accepted replacement. Do not relabel its current DRAFT status as a new formal acceptance.

### 20.3 Executable migration delta classification

The original accepted migration candidate and R6 candidate contain four fenced SQL blocks; each block compares byte-identically. R6 adds a prose precondition before role prerequisites: inventory the old GoalChat/Subject/Discussion/Message/Execution/Output scope, produce a recoverable backup, verify restore in an isolated environment, and do not execute 0085 until evidence is archived; clear/rebuild is prohibited. This is consistent with DEV-032 D32-1. The candidate file blob changed, so the full artifact is not byte-identical, but the SQL payload blocks are unchanged. The comparison is static text comparison only: no PostgreSQL parser, database catalog, fixture execution, transaction rehearsal or migration test was run.

### 20.4 Traceability status

R6 traceability text aligns the frontend direction to Vue 3 and supersedes historical React statements; records U-5/U-6 as decided by DEV-032; and corrects task activation status. Its test assertions remain obligations, not results. It is not a replacement for test evidence, nor does it authorize DEV-TASK-177.

### 20.5 Gate 0 conclusion after reconciliation

The design artifact discrepancy is now narrowed: physical-model substantive body unchanged; executable SQL blocks unchanged; R6 additions are frontmatter/prose synchronization to later Owner decisions. However, the physical-model and migration candidate new blobs remain unaccepted as replacement artifacts in the Owner acceptance record. This is a governance/version-pinning gap rather than a discovered DDL/DML semantic delta. The existing Owner acceptance record already makes DEV-032 decisions authoritative; implementation must follow those decisions and the accepted original backend semantics, and must not claim R6 blob replacement acceptance without an explicit Owner record. Gate 0 remains PARTIAL / IMPLEMENTATION HOLD because the complete transaction/lock graph, full route/service authorization and DTO/error/idempotency proof, and exact current PR HEAD validation remain outstanding. No 0084/0085 SQL authored or executed.


## 21. GoalChat application transaction / lock graph — expanded static pass

### 21.1 Source pins and method

All eleven modules below were re-fetched from Idevance/ai-pm master@601d820522e7efffe94eda345f06b07d75a44882. Blob pins are listed in §14. This pass enumerates explicit transaction starts, SELECT row locks, SKIP LOCKED, and SQL UPDATE/INSERT paths; it does not infer a complete PostgreSQL lock graph from lexical counts. Ordinary SELECTs in EXISTS/FK checks are distinguished from explicit row locks. Implicit UPDATE target-row locks and FK key-share locks still require runtime/engine-level confirmation where they interact.

### 21.2 Explicit transaction lock sequences established

| Public/internal path | Explicit order / writes | Assessment |
|---|---|---|
| lifecycle complete/cancel (`lifecycle.rs`) | GoalChat `FOR UPDATE` → `terminalize_for_goal_chat`: UPDATE queued/running Execution rows → UPDATE pending/running member_assignment rows → GoalChat terminal UPDATE | GoalChat-first aggregate serialization; assignment bulk update follows Execution. |
| execution claim (`execution.rs::try_claim_one`) | GoalChat `FOR UPDATE` → Execution `FOR UPDATE SKIP LOCKED` → fenced Execution UPDATE | Explicit order documented in code; non-active GoalChat abandons claim. |
| execution finalize (`execution.rs::finalize_completed`) | GoalChat `FOR UPDATE` → Execution `FOR UPDATE` + lease fence → UPDATE main_conversation.next_sequence → optional Output INSERT/retain + output_source INSERT → Message INSERT → Execution completion UPDATE | GoalChat-first; Conversation counter before Output/Message; full helper SQL still needs inspection for implicit locks. |
| context manifest budget append (`execution.rs::append_context_manifest_gated`) | Execution `FOR UPDATE` + lease fence → context_manifest INSERT | Execution-only lock; no GoalChat row lock in this path. |
| refresh claim (`refresh.rs::try_claim_refresh_one`) | GoalChat `FOR UPDATE` → cognition_refresh `FOR UPDATE SKIP LOCKED` → refresh UPDATE; Subject cognition version is read by subquery, not explicitly row-locked | GoalChat-first. |
| refresh finalize (`refresh.rs` digest completion path) | GoalChat `FOR UPDATE` → `write_digest_cas_tx` Subject digest CAS UPDATE → cognition_refresh fenced completion UPDATE | GoalChat-first; Subject-before-refresh target update order. Need inspect helper for any additional lock or audit write. |
| Goal update/confirm (`workspace.rs`) | GoalChat `FOR UPDATE` → Goal UPDATE | GoalChat-first. |
| Output create/retain (`workspace.rs`) | GoalChat `FOR UPDATE` → Output INSERT/retained_at UPDATE; Output source rows inserted by helper | GoalChat-first. |
| GoalChat execution cancel (`ops.rs`) | begin tx → owner context read via pool (separate connection) → GoalChat `FOR UPDATE` → Execution UPDATE → member_assignment UPDATE → audit append | GoalChat-first for row writes; separate-pool read is outside transaction and should be considered in service consistency review. |
| Member plan insert (`orchestration.rs` → `member.rs::insert_plan_assignments_tx`) | transaction → member_assignment INSERTs with `EXISTS` Execution fence; no explicit `FOR UPDATE` on Execution | INSERT/FK and predicate locking effects are not equivalent to explicit Execution row lock; needs catalog/runtime test. |
| Member resume (`member.rs::resume_assignments_tx`) | Execution fenced UPDATE → member_assignment UPDATE running→pending → member_assignment UPDATE pending→failed | Execution-first within this helper. |
| Member start/complete/fail/skip (`member.rs`) | UPDATE member_assignment with `EXISTS` Execution fence; most use pool autocommit or caller transaction; no explicit `FOR UPDATE` on Execution | Assignment target row is updated; Execution is read by EXISTS predicate. Do not label as Execution row lock without PostgreSQL proof. |

### 21.3 Non-transactional and mixed paths requiring explicit treatment

- `workspace.rs::update_output` issues a direct Output UPDATE after an earlier GoalChat status read, without a transaction/GoalChat row lock. The read-to-write race against GoalChat terminalization needs a V0.4 disposition and regression test; do not assume all writes are serialized by the GoalChat aggregate lock.
- `member.rs` direct pool UPDATE paths (start, bump, complete, heartbeat/failure-related writes) rely on lease-generation/token/deadline predicates and Execution EXISTS checks; these are fencing predicates, not uniform explicit parent row locks. Concurrent GoalChat terminalization updates Execution then assignments, so exact target-row and FK lock behavior needs real PostgreSQL concurrency tests.
- `activation.rs` current master uses conflict-safe upsert; PR #89 contains the lifecycle guard change. The synchronized PR HEAD must be inspected independently; do not project PR behavior back onto master or rely on the Phase 2U old-HEAD review.
- `domain_object.rs`, `cognition.rs`, `discovery.rs` contain reads and/or single-statement writes but no explicit transaction start / `FOR UPDATE` marker in the pinned module scan. Their SQL helpers and constraints can still acquire implicit locks; classify individually before adding new locks.
- `orchestration.rs` has several transaction scopes whose explicit locks are delegated to `member.rs` helpers; most use fenced UPDATE predicates. External model/provider calls occur between separate short DB transactions, not while the shown plan/resume/failure transactions remain open. This reduces, but does not prove absence of, cross-path lock cycles.

### 21.4 Preliminary lock-order graph and unresolved edges

Observed explicit graph: `GoalChat → Execution → Conversation → Output/Message` for finalize; `GoalChat → Execution → MemberAssignment` for terminalization; `GoalChat → CognitionRefresh` for claim; `GoalChat → Subject → CognitionRefresh` for refresh finalize; `Execution → ContextManifest` for manifest append; `Execution → MemberAssignment` for resume. No explicit inverse pair is established from the inspected snippets, but the graph is not proven acyclic because (a) member_assignment UPDATEs with Execution EXISTS predicates have implicit row/FK effects; (b) `write_digest_cas_tx`, `create_output_tx`, `retain_output_tx`, `audit_member_tx`, `append_audit*` and other helpers need full expansion; (c) orchestration paths are not all reduced to public entry-point → helper chains; and (d) DDL FK lock interactions are not catalog/runtime verified.

### 21.5 Implications for V0.4 migration and implementation

1. Preserve GoalChat-first ordering for lifecycle and worker claim/finalize/refresh paths unless a fully reviewed global graph proves a safe alternative.
2. New Discussion timeline append locks a GoalDiscussion or SubjectDiscussion row and then inserts a timeline entry. Every new route/worker path must avoid acquiring a Discussion lock and later attempting to acquire GoalChat/Subject/Execution in an inverse order. The current candidate's discussion-level append order must be reconciled against all service call chains.
3. 0085 must quiesce queued/running Execution, cognition_refresh and member_assignment before structural re-anchor; the candidate G-1 check is not a substitute for application-level worker shutdown and real session tests.
4. Explicitly test concurrent GoalChat terminalization vs execution claim/finalize, refresh claim/finalize, member assignment writes, Output update/retain, Subject pointer/abolish operations, and Discussion timeline append. Include independent PostgreSQL sessions and deadlock/serialization retry evidence.
5. No deadlock-freedom claim is made. This section is a source-level partial graph only; Gate 0 remains PARTIAL / IMPLEMENTATION HOLD.


## 22. PR #89 synchronized HEAD — current status and unchanged-patch verification

Re-fetched live GitHub PR metadata and checks on 2026-12-28.

| Item | Verified result |
|---|---|
| PR | #89, OPEN / Draft / Unmerged; mergeable=true; mergeable_state=clean |
| Base | master@601d820522e7efffe94eda345f06b07d75a44882 |
| Head | fc1ec7dd1b2970739e7f140dce8102bd31d875b9 |
| Compare | ahead 9 / behind 0; merge base = current master |
| Changed files relative to current master | activation.rs and goal_chat_domain_context.rs only |
| CI checks at exact HEAD | 12 total: 9 success, 3 skipped, 0 failed |
| Skipped checks | Rust tests (affected closure), Rust quick checks (affected closure), Windows checks (affected closure) |
| GitHub formal Reviews API | empty array; no formal APPROVE / CHANGES_REQUESTED review |

### 22.1 Exact patch blob verification

The two PR patch files were fetched at former Phase 2U reviewed HEAD `1388778ae50e1bfb07814a708e17380c863cf15a` and current synchronized HEAD `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`:

| File | Former HEAD blob | Current HEAD blob | Result |
|---|---|---|---|
| crates/pm-application/src/goal_chat/activation.rs | 700f0ca4759f9c2333909efac7038e7cd4500c5c | 700f0ca4759f9c2333909efac7038e7cd4500c5c | byte-identical |
| crates/pm-application/tests/goal_chat_domain_context.rs | 70e8c8b72d39bea22c38aca54b34375745ac5022 | 70e8c8b72d39bea22c38aca54b34375745ac5022 | byte-identical |

This confirms the previously reviewed Phase 2U patch files did not change during base synchronization. It does not constitute a fresh independent review of the synchronized merge tree or of all master-side changes. The 3 skipped checks are not PASS; the exact-head CI result is not a full Tier 1 validation. The previous Phase 2U technical review remains scoped to its bounded activation/test patch.

### 22.2 Control boundary

PR #89 remains OPEN / Draft / Unmerged. Overall Owner Acceptance remains deferred. No merge, deployment, production/Alpha DB operation or DEV-TASK-177 activation is authorized. The PR patch is not expanded by this Gate 0 work.


## 23. Helper call-chain and implicit-lock expansion（2026-12-28）

本节基于 `Idevance/ai-pm@master` 当前源码逐文件复核；它扩展 §21 的静态锁图，不代表 PostgreSQL runtime 锁轨迹。源码 blob pins：

| Module | Blob SHA | 本轮检查重点 |
|---|---|---|
| `goal_chat/workspace.rs` | `4074e95bd4992f1eedb49cf0c24c99db35031ce8` | Output create/retain/update helper |
| `goal_chat/member.rs` | `e02c2690509b8c64941d4cee45da8b8d8539db9c` | Assignment plan/resume/start/complete/fail/skip |
| `goal_chat/refresh.rs` | `f4dcc0792bb9ab28aa075f1977beaab25b05b230` | Refresh claim/finalize and digest CAS call |
| `goal_chat/ops.rs` | `fe40a540efca4544bab71e6df904c426122c5ac5` | Execution cancel and collaboration mode |
| `goal_chat/lifecycle.rs` | `90e3b6941925f845929673e1e0f50f630d369e16` | GoalChat terminal transition |
| `goal_chat/orchestration.rs` | `b6b4a73d337c72e940ad9c20e28b00b602d8ad96` | Member audit helper and Worker finalize/orchestration |

### 23.1 Output helpers — explicit parent-lock contract is caller-dependent

- `create_output_tx` does not acquire GoalChat or Output locks itself. It validates Subject and Message existence/visibility, then INSERTs Output and ordered OutputSource rows. Its documented precondition is that the caller already holds the GoalChat lock.
- Public `create_output` and `retain_output` acquire GoalChat `FOR UPDATE` before calling the helper. Worker `finalize_completed` also holds GoalChat then Execution before invoking create/retain helpers.
- `retain_output_tx` performs a conditional UPDATE on Output (therefore locks the target Output row), followed by an existence SELECT if no row was updated. It relies on caller transaction/authorization and does not acquire GoalChat itself.
- Public `update_output` is confirmed as an exception: it performs `load_goal_chat` status read and then a standalone Output UPDATE on the pool, with no transaction and no GoalChat `FOR UPDATE`. This leaves a terminalization race between the active-state read and Output mutation. The previous §21 warning is confirmed. This is a concrete existing-code issue to disposition before adopting a new aggregate-wide write/abolish lock contract; no code fix is included in this Gate 0 audit.

### 23.2 Member assignment helpers — fencing predicates are not parent row locks

- `insert_plan_assignments_tx` performs an existence read and then INSERT…SELECT guarded by an Execution lease/generation/deadline EXISTS predicate. It does not explicitly lock the Execution row. INSERTs acquire their normal target/index/FK locks; the EXISTS read is not a serialization lock.
- `resume_assignments_tx` first UPDATEs the parent Execution row under the lease fence, then UPDATEs its running/pending MemberAssignment rows. The parent UPDATE is an explicit target-row lock and establishes Execution → MemberAssignment order.
- `start_assignment`, `bump_assignment_attempt`, `complete_assignment`, and the corresponding fail/skip paths UPDATE the MemberAssignment target row with an Execution EXISTS fence. The predicate validates current lease state but does not itself establish a stable parent Execution lock before the assignment row lock. These paths therefore have assignment-row-first write locking with a parent Execution predicate read, unlike resume.
- GoalChat terminalization/cancel paths lock GoalChat first, then UPDATE Execution rows, then MemberAssignment rows. A concurrent assignment operation can therefore contend in a different physical order (MemberAssignment target vs Execution update). Whether PostgreSQL EvalPlanQual/recheck and FK locks produce a deadlock or only a clean zero-row fence outcome must be established by independent-session tests; static source inspection cannot settle it.
- The current plan INSERT's idempotency existence read is not a uniqueness/serialization primitive by itself; rely on exact 0083 constraints and transaction outcomes, not this read as a lock.

### 23.3 Refresh and digest helper chain

- Refresh claim explicitly locks GoalChat first, then the cognition_refresh row with `FOR UPDATE SKIP LOCKED`, then updates that refresh row. It reads Subject cognition version in the refresh UPDATE expression but does not explicitly lock Subject at claim time.
- Refresh finalize explicitly locks GoalChat, calls `write_digest_cas_tx` for Subject digest CAS, then updates the cognition_refresh row under lease fence in the same transaction. The exact Subject UPDATE and refresh UPDATE ordering is therefore GoalChat → Subject → cognition_refresh on successful finalize.
- Failure/heartbeat paths update cognition_refresh directly under lease/generation predicates and do not lock GoalChat first. These are single-row fenced writes; they may serialize against claim/finalize on the refresh row but do not demonstrate a multi-row parent lock order.
- `finish_refresh` is a standalone fenced UPDATE of cognition_refresh. It does not lock GoalChat. The non-active finalize branch drops the GoalChat transaction before calling finish_refresh, avoiding holding GoalChat while acquiring refresh in that fallback.
- `write_digest_cas_tx` must be treated as a Subject-row write lock (UPDATE target) even though it is a CAS predicate rather than a preceding SELECT FOR UPDATE. It is invoked only after the caller's GoalChat lock in the successful refresh finalize path.

### 23.4 Member audit helper and audit append

- `audit_member_tx` derives `AuditActor::principal(owner.created_by)` and calls Project/Product audit append variants on the caller's transaction. It does not itself acquire GoalChat, Execution, MemberAssignment or owner rows.
- In execution cancellation, owner context is fetched using the pool while a transaction is already open but before GoalChat FOR UPDATE; then the transaction locks GoalChat → UPDATE Execution → UPDATE MemberAssignment → append audit. Audit-table/index locks occur after those domain writes, subject to the called audit helper implementation.
- In member orchestration, audit helper calls are transaction-local and occur after the relevant member state changes; exact lock effects of the shared `pm_write::append_audit*` implementations and their FK/index dependencies remain unexpanded. No claim is made that audit append is lock-free.

### 23.5 Consolidated lock-order implications

| Path | Explicit / target-row write order | Remaining concern |
|---|---|---|
| GoalChat complete/cancel | GoalChat FOR UPDATE → Execution UPDATE → MemberAssignment UPDATE | Baseline aggregate order |
| Worker finalize | GoalChat FOR UPDATE → Execution FOR UPDATE → Conversation UPDATE → Output INSERT/UPDATE → Subject digest UPDATE (if present) → Message INSERT → Execution UPDATE | Helper FK/index locks; exact Subject/Output interactions |
| Output create | GoalChat FOR UPDATE → Output INSERT → OutputSource INSERT(s) | Helper caller precondition |
| Output retain | GoalChat FOR UPDATE → Output UPDATE | Output row serialization |
| Output update | Output UPDATE only after earlier GoalChat status read | Confirmed terminalization race |
| Assignment resume | Execution UPDATE → MemberAssignment UPDATE(s) | Execution-first |
| Assignment start/complete/fail/skip | MemberAssignment UPDATE with Execution EXISTS fence | Assignment-first target write vs terminalization Execution-first |
| Refresh claim | GoalChat FOR UPDATE → cognition_refresh FOR UPDATE SKIP LOCKED → cognition_refresh UPDATE | Subject version read not explicitly locked |
| Refresh successful finalize | GoalChat FOR UPDATE → Subject digest CAS UPDATE → cognition_refresh UPDATE | Subject-before-refresh |
| Refresh heartbeat/finish | cognition_refresh UPDATE under fence | No GoalChat parent lock |
| Execution cancel + audit | GoalChat FOR UPDATE → Execution UPDATE → MemberAssignment UPDATE → audit append | owner context read is outside transaction snapshot/lock; audit helper lock effects open |

### 23.6 Gate 0 disposition

The helper expansion confirms that “lease EXISTS predicate” and “parent row locked” must not be conflated. At least three lock-order families coexist: GoalChat-first aggregate transitions, Execution-first assignment resume, and MemberAssignment-first individual assignment writes. Output update is not serialized by the GoalChat lock. These are not automatically defects, but they are mandatory cases for the 0084/0085 lock-order design and independent-session PostgreSQL tests.

Open source-level work remains:
1. Expand `write_digest_cas_tx` and `write_digest_bump_tx` exact SQL and all callers, including cognition write entry points.
2. Expand `pm_write::append_audit*` implementations and their FK/index lock dependencies.
3. Complete public entry-point inventory for all modules, including `activation.rs`, `domain_object.rs`, `cognition.rs`, `discovery.rs` and `execution.rs`.
4. Reconcile these legacy lock families with the candidate 0084/0085 Discussion/Subject/triage lock protocol and prove races in PostgreSQL using independent sessions.

**Gate 0 remains PARTIAL — IMPLEMENTATION HOLD.** No 0084/0085 SQL was authored or executed in this pass. No PR #89 mutation, merge, deployment, or database access was performed.


## 24. Cognition digest and shared audit helper expansion（2026-12-28）

继续检查 `Idevance/ai-pm@master` 的共享 helper：

| Module | Blob SHA | 关注点 |
|---|---|---|
| `goal_chat/cognition.rs` | `d71601eacadafaaadad3de40b71776d00d258276` | `write_digest_bump_tx` / `write_digest_cas_tx` |
| `pm_write/audit.rs` | `1a8814d8794120979e4cc55899f8bb2081ab6242` | Project/Product audit append variants |

### 24.1 Subject cognition digest

- `write_digest_bump_tx` 是单条 `UPDATE goal_chat.subject`：按 tenant/GoalChat/Subject 主键谓词写 envelope 并递增 cognition_digest_version。它不先 SELECT/FOR UPDATE；UPDATE 本身取得 Subject 目标行写锁。
- `write_digest_cas_tx` 同样以单条 Subject UPDATE 实现 CAS：附加 `cognition_digest_version = expected_version` 条件，成功递增版本，零行映射 `digest_superseded`。它也不先 SELECT/FOR UPDATE。
- Refresh successful finalize 的调用顺序是持有 GoalChat 行锁后执行 Subject CAS UPDATE，再更新 cognition_refresh；因此显式/目标写锁顺序为 GoalChat → Subject → cognition_refresh。
- Worker `finalize_completed` 在已持有 GoalChat → Execution 锁后调用 bump helper，形成 GoalChat → Execution → Subject → Message/Execution-finalize 的事务内写序（Output retain/create 若有则在 Subject bump 之前）。
- 这两个 helper 的注释把 GoalChat 锁责任交给调用方；不能把 helper 自身当作已封装完整聚合锁策略。其他直接调用方必须逐一核验是否持有正确父锁。

### 24.2 Shared audit append variants

- Project audit append 通过 INSERT 写 `governance.audit_log`，tenant_id 从 `core.project` 子查询取得；Product audit append 显式写 tenant_id 且 project_id=NULL。
- `*_with_after` 变体只是额外写入 after_data，未发现它们先 SELECT/FOR UPDATE GoalChat、Execution、MemberAssignment 或 owner rows。
- 因此审计 helper 本身不是业务聚合锁；它会取得 audit_log 的 INSERT/index/FK 所需锁，并在 Project 变体中读取 Project tenant_id。确切 FK/index 锁细节仍取决于迁移定义和 PostgreSQL 执行计划，静态 helper 源码不足以断言其完整锁集合。
- GoalChat member orchestration 与 execution cancellation 将审计追加放在业务状态 UPDATE 之后、同一事务 commit 之前。后续 0084/0085 若添加 Discussion/triage audit linkage，不应假定 audit append 能替代任何 domain row lock，也不应反转已确立的业务锁序。

### 24.3 Revised lock graph additions

| Path | Refined write-lock order |
|---|---|
| Worker finalize with digest | GoalChat FOR UPDATE → Execution FOR UPDATE → Conversation UPDATE → optional Output/OutputSource writes → Subject digest UPDATE → Message INSERT → Execution UPDATE |
| Refresh successful finalize | GoalChat FOR UPDATE → Subject digest CAS UPDATE → cognition_refresh UPDATE |
| Project/Product audit append | Existing caller-held domain locks → audit_log INSERT; helper adds no explicit domain row lock |

**Gate 0 remains PARTIAL — IMPLEMENTATION HOLD.** 本节仅完成 helper SQL 源码展开；尚未完成所有 helper caller 盘点、审计表 FK/index catalog 全量核验或 PostgreSQL 独立会话锁测试。没有修改 ai-pm 源码，没有写入/执行 0084/0085，没有访问任何数据库。

## 25. Remaining module inventory and 0085 governance TOCTOU finding（2026-12-28）

本节对照当前 `Idevance/ai-pm@master` 的剩余模块与 DEV-TASK-174 当前 R6 迁移候选。候选文件 blob：`acdee27acf9e4d1ea0ab88f0754f557ec331dec0`；物理模型 blob：`e6c04b17049d5bd620979c04b14909a22a5c80db`。两者均为 R6 修订后的候选 blob，不应误称为对这些新 blob 的独立 Owner 接受。

### 25.1 Remaining module write/read surface

| Module | Current master blob | Static finding |
|---|---|---|
| `activation.rs` | `c6991552fcc2a2890a05c74248412956849126de` | Current master implementation validates GoalChat/Subject using separate reads, then performs activation upsert on pool. PR #89 patch changes this path to a transaction and GoalChat-first serialization; do not project PR behavior back onto master. |
| `domain_object.rs` | `b1bc73c1235ad80c4f4d12ecb9690b0b7bfd9e3e` | Primarily owner-scope / resolver / domain-object read paths; no new GoalChat lifecycle lock family identified in inspected public functions. |
| `cognition.rs` | `d71601eacadafaaadad3de40b71776d00d258276` | Read paths plus the Subject digest UPDATE helpers expanded in §24. |
| `discovery.rs` | `8b3b49ef10631af59d7cf1b157efb7dea147b108` | `discover_outputs` is read-only query path; it checks active human and project/product visibility, but does not establish a write lock. |
| `execution.rs` | `cfcc105f7461bf75596c2ea35f977e5c4b6b8426` | Claim is GoalChat FOR UPDATE → Execution FOR UPDATE SKIP LOCKED → fenced UPDATE. Finalize is GoalChat FOR UPDATE → Execution FOR UPDATE → Conversation sequence UPDATE → optional Output writes → Subject digest UPDATE → Message INSERT → Execution UPDATE. Context manifest gated append locks Execution before insert. Terminalization updates queued/running Execution and member assignments after aggregate lock in the lifecycle caller. |

This pass is an entry-point inventory, not a complete line-by-line API contract review. Exact service auth predicates, DTOs, error mappings and idempotency replay shapes remain open.

### 25.2 Candidate triage lock order and timeline lock order

The R6 SQL candidate defines two related but distinct lock families:

- Owner triage write functions: `subject_triage_batch FOR SHARE → subject_triage_owner_decision FOR SHARE → GoalChat FOR UPDATE → Subject FOR UPDATE`. Revocation takes Decision FOR UPDATE only; batch close takes Batch FOR UPDATE only; opening a batch takes Decision FOR SHARE. These are documented as governance serialization locks followed by PM-14 domain locks.
- `append_discussion_timeline_entry`: GoalChat FOR UPDATE → target Subject FOR UPDATE (Subject Discussion only) → target SubjectDiscussion FOR UPDATE; Goal Discussion path locks GoalDiscussion after GoalChat. It increments `next_sequence` and inserts the timeline registry row in the same transaction. Application then inserts the corresponding Message/ContextReference child in that same transaction under deferred FK constraints.

The timeline function's GoalChat-first order is compatible with the existing GoalChat-first lifecycle/finalize paths at the domain aggregate boundary. However, this does not establish compatibility with every existing legacy write path; Output update and MemberAssignment lock-order exceptions remain open from §23.

### 25.3 Blocking finding — 0085 G-2 authorization TOCTOU

**Finding G0-TOCTOU-01 — BLOCKER / candidate design not ready for implementation.**

At SQL candidate lines 845–934 (S0 G-0/G-1/G-2), the migration:
1. checks no queued/running Execution, cognition_refresh or pending/running MemberAssignment;
2. locks all GoalChat rows containing inactive Subjects in `(tenant_id, goal_chat_id)` order;
3. locks all inactive Subject rows by id;
4. reads `subject_legacy_triage_effective`, `subject_triage_owner_decision_effective` and `subject_triage_authorization_revocation` to validate decision presence, revocation absence, scope and full snapshot.

The G-2 block does **not** lock the relevant `subject_triage_batch` or `subject_triage_owner_decision` rows, and no migration-wide exclusion of triage governance writes is established in the inspected SQL. In contrast, `revoke_owner_decision` locks the decision row and appends a revocation event without acquiring GoalChat; `close_triage_batch` locks the batch row and appends a closure event without acquiring GoalChat.

This creates a real static TOCTOU interleaving:
- Migration G-2 reads an effective, non-revoked authorization and passes.
- A concurrent revoke transaction acquires/updates the decision governance state and commits after the G-2 check.
- Migration continues through S1–S12 and may commit using an authorization that was revoked before migration commit.

The GoalChat/Subject row locks do not serialize against revocation or batch closure because those governance functions do not take those domain locks. The existing triage function's `batch → decision → GoalChat → Subject` lock order also means a naive fix that adds governance locks after S0 has already locked GoalChat/Subject could introduce an inversion.

**Required disposition before implementation:**
- Define a migration-wide governance write freeze / maintenance gate that is enforced by the database (not merely a runbook statement), or acquire all relevant batch/decision governance locks in a deterministic order **before** GoalChat and Subject locks, consistent with the triage function's governance-before-domain order.
- The mechanism must serialize with `open_triage_batch`, `record_subject_legacy_triage`, `revoke_owner_decision`, and `close_triage_batch`, and must prevent new authorization/triage writes from entering while 0085 validates and commits.
- Specify how concurrent stage-A verifier/authorizer operations are excluded as well.
- Add independent-session PostgreSQL tests for revoke-first, migration-first, close-first, and batch-open/triage races. Assert that migration either sees the committed governance event and fails closed, or obtains the serialization point first and prevents governance mutation until migration commit. No stale-authority success is acceptable.

This is a source/design review finding, not a claim that the race has been reproduced in a live database. No SQL was changed to address it in this pass.

### 25.4 PR #89 current metadata refresh

A fresh GitHub fetch reports PR #89 still OPEN / Draft / Unmerged at head `fc1ec7dd1b2970739e7f140dce8102bd31d875b9`, base branch `master`, with 12 commits and 6 changed files in the synchronized PR view. The returned metadata currently reports `mergeable=false`; the PR body records exact-head CI run `52247176011` as 9 SUCCESS / 3 SKIPPED / 0 failed. The earlier Phase 2U independent technical review was tied to former HEAD `1388778ae...` and is not a fresh review of the synchronized merge tree. No formal GitHub review or overall Owner Acceptance is inferred from the body text. The current base SHA in the PR metadata is `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9`; it must be reconciled with current master `601d8205...` before any later PR acceptance/merge decision.

### 25.5 Gate 0 decision

The candidate's core domain lock order is understandable, but the G-2 governance TOCTOU is a blocking design gap. Do not begin 0084/0085 implementation or migration execution until this is resolved in the candidate artifacts and proven by deterministic PostgreSQL concurrency tests.

**Gate 0 remains PARTIAL — IMPLEMENTATION HOLD.** No implementation or candidate SQL was changed; no database was accessed; no migration/test was executed; PR #89 was not modified, merged or deployed.
## 26. 0085 G-1 quiescence TOCTOU and runtime writer entry points（2026-12-28）

继续对照当前 `ai-pm/master` 的公开写入口与 0085 S0 顺序，发现第二个独立的迁移静止性问题。

Source pin: `crates/pm-application/src/goal_chat/mod.rs`（current master blob `6ae242b71e0ddd7b4b956d977de44cf728f15e28`；本次读取内容来自 master `601d820522e7efffe94eda345f06b07d75a44882`）。

### 26.1 Existing writer serialization

`append_user_message` 在预检后开启事务，锁定 GoalChat `FOR UPDATE`，再锁 MainConversation `FOR UPDATE`，然后在同一事务内进行幂等检查、分配 sequence、插入 user Message 和 queued Execution。该路径的 aggregate write order 是 GoalChat → MainConversation → Message/Execution。

`execution::try_claim_one` 以 GoalChat `FOR UPDATE` 为首锁，再锁 Execution `FOR UPDATE SKIP LOCKED` 并更新 queued/running 状态。`finalize_completed` 同样先锁 GoalChat，再锁 Execution，随后写 Conversation/Output/Subject digest/Message 并完成 Execution。

`create_goal_chat` 则通过 INSERT 新建 GoalChat 根行及其 MainConversation/Subject，没有可先锁定的既有 GoalChat 行；因此仅锁住当前已存在的 GoalChat 行不能阻止并发创建新聚合。

### 26.2 Blocking finding — G-1 quiescence check is before aggregate locks

**Finding G0-TOCTOU-02 — BLOCKER / quiescence is checked before the migration's serialization point.**

0085 S0 当前顺序是先用普通 EXISTS 查询检查 queued/running Execution、cognition_refresh、pending/running MemberAssignment，再逐个锁定含 inactive Subject 的 GoalChat 行，最后锁 inactive Subject 行。G-1 的状态检查发生在获取 GoalChat 行锁之前，而且锁后没有重新执行 quiescence 检查。

可构造的静态交错：
- S0 G-1 查询到当前没有 queued/running Execution。
- 在 S0 锁定目标 GoalChat 之前，用户请求进入 `append_user_message` 并先取得 GoalChat 行锁，插入 Message + queued Execution 后提交；或者 Worker 领取 queued Execution 并提交 running 状态。
- 迁移随后取得 GoalChat 行锁，但不重新检查 Execution 状态，继续 S1–S12。于是迁移可能在有 queued/running Execution 时继续。

反向交错也需要覆盖：若迁移先锁住现有 GoalChat，既有消息追加/Worker claim 会等待；但新建 GoalChat 不受这些既有行锁保护。还需考虑 cognition_refresh、MemberAssignment 和其他写入口是否通过同一 GoalChat 首锁或独立锁进入。

**Required disposition before implementation:**
- 将 G-1 静止性检查移到确定的全局写入静止点之后；锁定/排除所有相关 writer 后再检查，并在迁移提交前保持该排除机制有效。
- 仅把 `SELECT ... FOR UPDATE` 用于现存 GoalChat 行不足以阻止新 GoalChat INSERT。需要数据库级维护 gate / 全局 advisory lock / 表级锁等明确机制，并证明所有会创建/改变相关 GoalChat、Execution、cognition_refresh、MemberAssignment、Message、Output、Discussion/Triage 数据的应用入口都参与同一 gate 或被数据库锁覆盖。
- 重新核验 G-1 所有检查项与其 writer 的入口锁序，尤其 Worker claim/finalize、用户消息提交、refresh claim/finalize、成员 Assignment 更新、GoalChat 创建和 triage governance 写入。
- 在独立 PostgreSQL sessions 中测试 writer-first / migration-first 两种交错；断言迁移只能在全部 writer 完成且重新确认 quiescent 后继续，或在 writer 存在时 fail-closed。不能仅靠迁移开始前一次快照证明静止。

本 finding 与 G0-TOCTOU-01 相互独立：前者是 Owner authorization/batch governance event 的串行化；本 finding 是运行时业务 writer 与迁移 G-1 quiescence 的串行化。一个全局数据库级 maintenance gate 可以成为两者的共同机制，但必须覆盖不同角色和写入口，且明确其获取顺序。

### 26.3 Gate 0 disposition

当前 0085 G-1/G-2 不能证明 migration transaction 在其整个执行期间保持 runtime quiescent，也不能证明授权在整个执行期间保持有效。两个 TOCTOU 均为 implementation blockers。不要修改 SQL 来做局部补丁；先设计统一、数据库强制的 migration maintenance gate，并完成 writer inventory / lock-order proof / PostgreSQL two-session tests。

**Gate 0 remains PARTIAL — IMPLEMENTATION HOLD.** No candidate SQL, ai-pm source, PR #89 or database was modified. No migration/test was executed.
## 27. Candidate remediation shape — database-enforced maintenance gate（设计建议；尚未写入规范/SQL）

To address G0-TOCTOU-01 and G0-TOCTOU-02 with one serialization mechanism, a database-enforced singleton maintenance gate is a stronger candidate than relying only on application convention or a runbook:

1. Migration 0084 creates one protected gate row (for example, a singleton `goal_chat.schema_write_gate` with a stable key and `mode = 'open'`). App/triage roles receive no direct UPDATE/DELETE privilege on this row.
2. A narrowly-owned SECURITY DEFINER guard function takes `SELECT ... FOR SHARE` on the singleton row before checking its mode. Attach BEFORE DML triggers to every relevant legacy writer table (GoalChat, MainConversation, Subject, Message, Execution, Output/OutputSource, cognition_refresh, MemberAssignment, activation rows, and all stage-A triage authorization/batch/ledger tables). Cover INSERT/UPDATE/DELETE and explicitly revoke TRUNCATE from runtime roles or add statement-level TRUNCATE protection.
3. Every writer therefore holds the shared gate-row lock for its transaction. This includes writes that do not otherwise lock GoalChat, such as GoalChat creation and governance-only revoke/close operations. The table trigger, not an application-only advisory-lock convention, is the enforcement point.
4. 0085's first transactional operation obtains `FOR UPDATE` on the gate row, before G-1/G-2 and before GoalChat/Subject locks. It waits for in-flight writers to finish and prevents new guarded writes from passing while the migration transaction is active. It then performs quiescence and authorization checks against the serialized state.
5. The gate needs a durable maintenance mode as well as a lock. Within the 0085 transaction, set `mode = 'maintenance'` while holding the exclusive row lock. After commit, app/triage DML triggers reject writes until the compatible backend is deployed and an explicitly authorized release procedure reopens the gate. The migration session needs a narrowly-scoped, non-spoofable bypass (for example, a separately verified `session_user` migration role); do not use a caller-set GUC as the trust boundary.
6. The stage-A functions must all participate: `record_owner_decision_verification`, `revoke_owner_decision`, `open_triage_batch`, `close_triage_batch`, and `record_subject_legacy_triage`. This makes the gate order `maintenance gate → batch/decision governance locks → GoalChat → Subject → Discussion` for normal triage writes, while 0085 takes `maintenance gate exclusive → GoalChat → Subject` and then reads the frozen governance state.

**Important design caveats to prove, not assume:** trigger coverage must be exhaustive; all runtime roles and alternate write paths must be unable to bypass triggers; migration role identity must be protected; the gate row itself must be protected from deletion/replacement; stage-A migration and rollback behavior must leave a safe gate state; deployment sequencing must keep the gate closed between schema migration and compatible backend activation; and trigger-induced lock order must be checked against every existing transaction path.

Required tests include: writer-first waits/commits before migration obtains exclusive gate; migration-first blocks all writer classes; concurrent revoke/close/batch-open/triage are serialized; new GoalChat creation is blocked; maintenance mode persists after migration commit and rejects old app writes; rollback restores the prior gate state; runtime roles cannot update/delete/truncate the gate or disable/drop guard triggers; and a deliberate uncovered writer test proves the inventory is complete.

This is a proposed remediation shape for the Gate 0 report only. It is not yet an accepted design decision, does not amend the R6 physical model or migration candidate, and does not authorize implementation. The project should review the gate design before any candidate SQL changes.
## 28. Provider route inventory against V0.4 HTTP candidate（2026-12-28）

Source pin: `apps/pm-api/src/pm_goal_chat.rs` blob `7c58d8caa647868274a1624c0dc352f38dbc77f5` at `ai-pm/master@601d820522e7efffe94eda345f06b07d75a44882`. Provider HTTP candidate pin: `HTTP-API-CONTRACT-CANDIDATE.md` blob `ba3af590b0fd0c6b932596a990e39b6d38d1c0bf` (R6 DRAFT; its current blob is not independently Owner-accepted).

### 28.1 Current provider route surface

| Current route family | Handler / service | Current behavior evidence | V0.4 disposition |
|---|---|---|---|
| `POST/GET /v1/pm/goal-chats` | create/list | create returns 201; list parses exact OwnerScope query | Retain create/list; create must create GoalDiscussion 1:1 and no Root Subject; list/detail response contract changes as specified |
| `GET /goal-chats/{gcid}` | get detail | loads current GoalChat view | Retain; remove `current_subject_id`, add Discussion summaries |
| `GET/POST /goal-chats/{gcid}/subjects` | list/fork | POST accepts `ForkSubjectRequest` | GET retained with SubjectView changes; POST changes to V0.4 derived-only Subject create with no fork message anchor/history inheritance |
| `POST /goal-chats/{gcid}/subjects/{sid}/select` | select_subject | updates aggregate current Subject | Retire; V0.4 has no GoalChat current-subject pointer |
| `GET /goal-chats/{gcid}/subjects/{sid}/messages` | list_subject_messages | legacy visible-lineage sequence pagination | Retire; replace with Discussion timeline keyset cursor |
| `POST /goal-chats/{gcid}/messages` | append_message | body includes Subject ID; GoalChat/MainConversation sequence; 201 new / 200 replay | Replace with Discussion-scoped path `/discussions/{did}/messages`; body only content + client_submission_id; unified timeline sequence and Discussion-scoped idempotency |
| `GET /goal-chats/{gcid}/subjects/{sid}/workspace` | get_workspace | Output/Cognition/Goal bundle | Retain with Subject/Discussion anchoring and provenance response alignment |
| Goal / Output routes | workspace handlers | existing create/update/confirm/read/retain | Retain with V0.4 provenance alignment; review `update_output` lock gap from §23 |
| Domain Object / activation routes | domain_object + activation | current Subject activation/deactivation and reads | Retain but re-anchor to V0.4 Subject; activation master-vs-PR #89 distinction remains |
| Cognition / refresh routes | cognition + refresh | current digest read and async refresh | Retain with new Subject/Discussion model and writer gate integration |
| Execution / assignments / collaboration-mode | ops + execution | current worker execution surface | Retain; re-anchor Execution to Discussion; preserve lease/member fencing |
| GoalChat complete/cancel; handoffs; output discovery | lifecycle/discovery | current lifecycle and retained Output discovery | Retain subject to new Discussion provenance and migration maintenance gate |

### 28.2 V0.4 routes absent from current provider router

The following routes are not registered in current `pm_goal_chat::router()` and require new handler/service/DTO/error mapping work:

- `GET /goal-chats/{gcid}/discussions`
- `GET /goal-chats/{gcid}/discussions/{did}`
- `GET /goal-chats/{gcid}/discussions/{did}/timeline`
- `GET /goal-chats/{gcid}/discussions/{did}/context-references`
- `POST /goal-chats/{gcid}/discussions/{did}/messages`
- `POST /goal-chats/{gcid}/discussions/{did}/context-references`
- `PUT /goal-chats/{gcid}/subjects/{sid}/current-direction`
- `PUT /goal-chats/{gcid}/subjects/{sid}/final-conclusion`
- `PUT /goal-chats/{gcid}/subjects/{sid}/name`
- `GET /goal-chats/{gcid}/subjects/{sid}/abolish-preview`
- `POST /goal-chats/{gcid}/subjects/{sid}/abolish`

Owner triage REST routes are intentionally absent from the V0.4 Alpha HTTP candidate; triage is a trusted capability-role workflow and must not be exposed as ordinary app endpoints.

### 28.3 DTO/status/error/idempotency obligations extracted from HTTP candidate

- Discussion list/detail/timeline/context-reference projections are new DTOs. Timeline requires `limit` 1..100 (default 50), opaque cursor bound to GoalChat/Discussion/kind, `sequence ASC` only, and `400 invalid_cursor` / `400 invalid_limit` / `404 discussion_not_found` semantics.
- Discussion message append body is `{content, client_submission_id}`; new append returns 201, exact idempotent replay 200 with replay marker and no new sequence, same key/different fingerprint 409 `idempotency_conflict`; not writable/terminal discussion errors include 409 `discussion_archived` / `goal_chat_not_active` and same-Discussion queued/running conflict 409 `discussion_execution_conflict`.
- Context-reference create body is `{source_message_id}`; new create 201, duplicate same pair 200 with existing marker; invalid/self-reference 400 `invalid_context_reference`, missing/cross-GoalChat source 404 `message_not_found`; no removal/revoke/delete endpoint or hidden cleanup is allowed (D32-2).
- Subject create body permits `derived_from_subject_id`, optional title/description and `client_request_id`; it creates Subject + 1:1 SubjectDiscussion, zero inherited messages/references; 201 new / replay contract as specified by candidate.
- Current-direction/final-conclusion are separate PUTs with `{child_subject_id: uuid|null}`; direct-child/active checks and precise 400/404/409/403 errors are required. Name PUT body `{title}` and server derives confirmation actor/time from active-human auth; no client boolean trust.
- Abolish preview and abolish command are new routes. Abolish requires explicit confirmation, active human and no queued/running Execution; 409 `subject_execution_in_flight` must not cancel or mutate the Execution; success archives SubjectDiscussion, clears only direct-parent pointers, and preserves history.

### 28.4 Route-level evidence still missing

The route inventory now establishes current paths, handlers and broad V0.4 deltas, but it does not yet close the full contract matrix. Still required: exact request/response Rust DTO definitions, `ApiError` mapping for every domain error, service-level owner/active-human predicates for every retained and new route, idempotency replay data shapes, transaction boundaries and maintenance-gate participation for every write handler. The current provider HTTP candidate remains DRAFT; do not treat its statuses as an accepted implementation contract without reconciling its acceptance record and central IVP state.

**Gate 0 remains PARTIAL — IMPLEMENTATION HOLD.** No `ai-pm` source, candidate SQL or PR was changed; no database access, migration or tests were performed.

## Owner greenfield correction 2026-12-29

Owner clarified that the system has no users and no historical data. The legacy inactive-Subject migration/triage track described in this report is withdrawn for DEV-TASK-176. G0-TOCTOU-01/02, the proposed global writer freeze and broad migration lock set are not blockers for the greenfield migration; they addressed only the now-cancelled historical triage workflow. Do not implement the triage preparation schema, ODR verification/authorization ledger, per-row decision process, backup/restore package, root archival/mapping, or related lock tests. Migration 0087 is the single formal V0.4 greenfield schema migration; 0086 remains untouched. Keep ordinary runtime row-level serialization, execution fencing and transaction safety. This addendum supersedes this report's migration-lock conclusions; the historical source observations remain evidence only.
