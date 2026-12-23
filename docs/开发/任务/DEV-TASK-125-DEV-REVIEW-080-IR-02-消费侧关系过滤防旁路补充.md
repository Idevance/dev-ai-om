# DEV-TASK-125 — DEV-REVIEW-080 IR-02 消费侧关系过滤防旁路补充

- Task ID: `DEV-TASK-125`
- Goal: `DEV-GOAL-001`
- Type: **BOUNDED DESIGN DOCUMENTATION REMEDIATION**
- Status: **DISPATCHED — Owner 2026-12-23 批准派发；执行会话 `sess_4e9d6944-ec06-4060-b4a0-7c98ec054d53`（Idevance 工程，2026-12-23 建立）**
- Authorization: **Owner-authorized, narrowly bounded P1-01 documentation supplement only** (2026-12-23, explicit “go” following the IR-02 targeted-review gap assessment).
- Dispatch record: 2026-12-23 控制会话按 Owner「好」派发至上述执行会话（与 DEV-TASK-124 同会话顺序执行，避免并发编辑重叠文件）；上下文包 = 本契约文件（含执行基线规则）+ 仓库 AGENTS.md 纪律 + Required return 要求。
- Target repository: `Idevance/dev-ai-om`
- Target branch: `main`; follow repository main-only workflow; no branch / PR.
- Pre-task main HEAD (before task-file creation): `7cb41caf279b83ece10aa84921f9fa22d0647155`
- Task-creation commit: `1c4439829f1bbf6226e0967daac61ec477b9ff38`
- Execution baseline rule: after this baseline-correction commit, `main` must be exactly that single direct successor of the task-creation commit, with its only changed path being this DEV-TASK-125 file; Harness must verify the commit parent, changed-path list, and this file's resulting blob before proceeding. Any additional or unrelated commit means STOP.
- P1-01 target blob: `c8fbd4132c62d5e93a8d4f649398676a4634574f`
- P1-02 reference blob (read-only): `aad3865cf686e16ce208663f872fccb8dbf9b1e5`
- DEV-TASK-124 record blob at task creation: `95b30bd6c5dd3d56d6f7b1f4640ce644b4bc1d72`
- DEV-REVIEW-080 request blob at task creation: `6ac9fcafb76af9eca4ad818ae70a9a052725ee1b`

## 1. Objective

Close the remaining clarity gap identified during the NOT INDEPENDENT coordination review of the author-side P1-01 candidate: explicitly make Goal-chat consumer-side membership filtering apply uniformly to all observable relationship query and presentation paths, including pagination boundaries and metadata. This is a narrow supplement to IR-02 only. Do not redo IR-01 or redesign the provider contract.

## 2. Required semantic rule

Preserve the two independent gates:

1. **ProjC provider visibility (P1-02):** ProjC applies its own authorization, endpoint resolution, and visibility predicates. If any endpoint is unauthorized, invisible, missing, retired, unresolved, or visibility-unknown, the relation is not returned to the caller.
2. **Goal-chat consumer membership (P1-01):** Even if ProjC returns a relation, Explorer may render it only if every endpoint belongs to the current Goal-chat's resolved membership set. If any endpoint is outside that set, hide the entire relation.

The second gate is a Goal-chat/Explorer consumer presentation rule, not ProjC ACL. Do not add Goal-chat membership to P1-02 or require ProjC to receive Goal-chat membership.

For a relation hidden by the consumer gate, no observable response or UI path may disclose the relation or its non-member endpoint. Explicitly cover:
- relationship details, node details derived from relationships, counts, filters, search results;
- pagination totals, page boundaries, cursor/continuation behavior, empty-page patterns, ordering/ranking effects;
- relationship metadata, summaries, facets, badges, labels, or any other aggregate/derived output;
- cache keys, cache reuse, and stale cached projections, to the extent they could cause a hidden relation to become observable.

Do not prescribe HTTP/API/DTO/schema, database, cursor, cache implementation, or timing protocol. State only the logical non-disclosure invariant: consumer membership filtering must occur before any externally observable selection, aggregation, ordering, pagination, caching/projection, or presentation result can reveal hidden relationships. If the contract cannot safely make this logical guarantee without freezing implementation details, stop and report rather than inventing them.

Do not add timing side-channel requirements unless directly necessary to state the above observable-result invariant; no new provider obligations are authorized.

## 3. Owner decision boundary

Keep M-09 open. It must continue to state that the conservative whole-relation hiding rule is the candidate default pending explicit Owner confirmation, and that any exception requires prior security/privacy review and explicit Owner acceptance. Do not activate an exception or decide the final membership source (M-07).

## 4. Allowed write set

1. `docs/设计/HCI-01-Goal-chat-统一-Domain-Object-集合成员契约-V0.1.md` — narrow edits to §8 relation row, M-09, and version history only.
2. `docs/开发/评审/DEV-REVIEW-080-P1-01-P1-02-逻辑契约独立评审请求-2026-12-23.md` — update §1 P1-01 exact blob and §6.1 IR-02 review checklist only.
3. `docs/开发/任务/DEV-TASK-124-DEV-REVIEW-080-IR-01-IR-02-有界契约修订.md` — append a truthful STOPPED / superseded-by-DEV-TASK-125 execution note only; do not change original authorization, scope, or historical record.
4. `docs/开发/任务/DEV-TASK-125-DEV-REVIEW-080-IR-02-消费侧关系过滤防旁路补充.md` — append execution status and result links only.
5. `result/DEV-TASK-125/README.md` and `result/DEV-TASK-125/DEV-TASK-125-执行报告.md`.
6. GitHub Issue #47: append a comment only after successful completion; do not edit issue body or prior comments.

No other files or repositories may be modified.

## 5. Execution procedure

1. Verify the task-creation commit `1c4439829f1bbf6226e0967daac61ec477b9ff38` is still the parent of the current `main` tip, and that the only commit after it is the single baseline-correction commit for this DEV-TASK-125 file (one changed path only). Verify the correction commit's resulting task-file blob and exact parent. The current `main` tip must equal that correction commit; if there are zero, multiple, unrelated, or additional commits, stop and report. Then verify P1-01 blob is exactly `c8fbd4132c62d5e93a8d4f649398676a4634574f`, P1-02 blob is exactly `aad3865cf686e16ce208663f872fccb8dbf9b1e5`, and DEV-TASK-124 / review request blobs match the baselines above. Do not rebase or retarget autonomously.
2. Read current `AGENTS.md` and the exact P1-01/P1-02/request/task files. Follow main-only serial write rules; before each write re-fetch main HEAD and target blob.
3. Make the smallest wording-only P1-01 change satisfying §2, limited to §8 relation row, M-09, and version history. Do not alter IR-01 language or P1-02.
4. Update review request §1 to pin the resulting P1-01 blob, and §6.1 to explicitly require review of pagination, ordering, totals/cursors, metadata/aggregates, cache/projection and all other observable consumer paths.
5. Append STOPPED / superseded-by-DEV-TASK-125 to DEV-TASK-124 without implying that DEV-TASK-124 was delivered.
6. Create result README and execution report. Append the truthful task execution state.
7. Only after all checks pass, append an Issue #47 comment preserving the original independent CHANGES REQUIRED result and identifying the new exact target plus review request.
8. Re-fetch every changed file and verify final blob SHAs, commit SHA, changed paths, and exact main tip. No concurrent write may be overwritten.

## 6. Acceptance criteria

| ID | Criterion | Evidence |
|---|---|---|
| A1 | P1-01 clearly preserves the two independent gates; P1-02 remains byte-for-byte unchanged | Exact before/after blob evidence |
| A2 | Whole-relation hiding applies when any endpoint is outside Goal-chat membership, even if ProjC returned it | P1-01 §8 and M-09 |
| A3 | Consumer filtering precedes all externally observable details, counts, filters, search, ordering, pagination, totals/cursors, metadata, aggregates and cache/projection effects | Explicit logical invariant in P1-01 |
| A4 | No implementation-level API/schema/database/cursor/cache protocol is invented | Diff review |
| A5 | M-09 remains Owner-pending; exceptions require security/privacy review and explicit Owner acceptance | M-09 text |
| A6 | Review request pins new P1-01 blob and adds the full IR-02 side-channel checklist | §1 and §6.1 |
| A7 | DEV-TASK-124 is accurately recorded STOPPED and superseded, not Delivered | Task log |
| A8 | Only allowed paths changed; Issue #47 receives append-only comment | Changed paths and comment URL |
| A9 | Report includes exact main HEAD, commit, before/after blobs, diff, A1–A8 matrix and residual risks | Result report |
| A10 | Final state is **Delivered / Pending Targeted Review**, not Accepted; review must be marked NOT INDEPENDENT if performed by the original reviewer | Task/report/request |

## 7. Stop conditions

Stop immediately if:
- any pinned baseline or main HEAD differs;
- a new concurrent author/third-party change affects IR-02;
- closing the gap requires changing P1-02, the accepted Explorer design, API/schema/protocol or implementation;
- the requested non-disclosure guarantee cannot be expressed without inventing implementation details;
- an out-of-scope file or operation is required.

Do not overwrite concurrent work. Preserve local evidence and report the exact stop reason.

## 8. Explicit non-authorization

This task does not accept P1-01/P1-02, close DEV-REVIEW-080, decide M-07/M-09, approve exceptions, freeze an API/protocol/schema, or authorize implementation. The only authorized work is the bounded P1-01 documentation supplement and associated review tracking.

## 9. Required return

Return task/session identity, start/end time, baseline and final main HEAD, each changed path and before/after blob SHA, commit SHA, complete changed-path list, IR-02 semantic diff, A1–A10 matrix, Issue #47 comment URL, targeted-review status, and all residual issues.

## 10. Readiness

- [x] Owner has authorized the narrow IR-02 supplement by “go”.
- [x] P1-01/P1-02/task/request baselines recorded; main baseline explicitly accounts for the task-creation commit and requires the baseline-correction commit to be the sole direct successor.
- [x] The supplement does not require an Owner choice about membership source or exceptions.
- [x] No API/schema/implementation permission is included.
- **Readiness: READY FOR HARNESS EXECUTION.**
- **Execution state: NOT STARTED.**

## 11. Baseline correction history

- 2026-12-23: Corrected the execution baseline procedure because creating this task itself advanced `main` from the pre-task HEAD `7cb41caf` to task-creation commit `1c443982`. The correction commit must be the sole direct child of `1c443982` and may change only this task file. Harness must verify that exact parent/changed-path relationship and use the correction commit as its execution starting tip. This prevents the task's own setup commit from triggering a false stop while preserving strict stop-on-concurrency behavior.

## 12. Execution log

- 2026-12-23 **Started**：执行会话 `sess_4e9d6944-ec06-4060-b4a0-7c98ec054d53`（ZCode harness）按控制会话派发 pickup（派发登记提交 `631cb793`）。逐字加载根 `AGENTS.md`、本契约及全部引用基线；起始 `origin/main@631cb793`。
- 2026-12-23 **基线核验结果与经批准的重新钉定**：§5.1 三项实质钉定逐字节一致（P1-01 `c8fbd413`、P1-02 `aad3865c`、评审请求 `6ac9fcaf`）；但 main tip 未等于基线更正提交 `08e4a56e`——其上已有 32 个提交（含控制会话派发登记 `631cb793` 对本文件与 DEV-TASK-124 记录的编辑，及同名 ID 的另一 DEV-TASK-125 R3 安全修复任务文件的状态记录），加执行前新到提交 `b8ef64c7` 共 33 个，**均未触及上述三项钉定字节**。控制会话（即派发方，2026-12-23 同日）批准按当前 main 重新钉定执行，执行起点 tip `b8ef64c7248ddc7496d0bfd62a33caebadcae283`。同一裁定：DEV-TASK-124 因其 §2 基线漂移（P1-01 已被作者侧提交 `7e360d06` 从 `31c3cb73` 取代为 `c8fbd413`，触发其 §2/§8 停止条件）记 **STOPPED** 并由本任务取代（不宣称 Delivered）；DEV-TASK-122/123 的追加式同步属本任务交付的经授权范围扩展。
- 2026-12-23 **Delivered — Pending Targeted Review**（执行会话交付；非独立复核，非 Owner 接受）：
  - P1-01：`c8fbd413…` → `7a5a9cf63f2ccf8e118b742d9f80e910dc7c4011`，仅 §8 关系行 / M-09 / 版本记录（commit `314449bd0115ba1430ed74524f819cf6ee9325df`）；IR-01 文字未动。
  - 评审请求：`6ac9fcaf…` → `27f7d338feca8479da86bf19efa02449d03b3c35`，仅 §1 blob 钉定与 §6.1 IR-02 复核清单（commit `7cf71fdcd50b0e46a069a76ae35c3fcb857e89f5`）。
  - DEV-TASK-124 记录：`95b30bd6…` → `dc1cce76b5578a0f2c3622bc99f95eed86348374`，STOPPED/superseded 记录（commit `7808f65a4926450cfb2dd966c7203e8ace5b701b`）。
  - 经授权扩展：DEV-TASK-122 `c4550aca…` → `99b4a184bd9487ee7892494dc23eade089e87f85`（commit `ac57aa3d`）；DEV-TASK-123 `5fec529b…` → `4f625027ae4f68109d86948f8f23fe4381ed74d1`（commit `6a0161dc`）。均为纯追加，未改动既有行。
  - P1-02：保持 `aad3865cf686e16ce208663f872fccb8dbf9b1e5` 逐字节未变（A1 核验通过）。
  - Issue #47 追加评论（未改正文与既有评论）：https://github.com/Idevance/dev-ai-om/issues/47#issuecomment-7986803899
  - 结果归档：`result/DEV-TASK-125/`（README 索引与执行报告，含 A1–A10 验收矩阵与 Required return）。
  - 状态：**Delivered / Pending Targeted Review**。定向复核待执行；原评审会话执行复核必须标记 **NOT INDEPENDENT**。原独立评审 CHANGES REQUIRED 结论未被关闭；M-07/M-09 保持 Owner 待决；无 API/DTO/schema/数据库/游标/缓存实现规定，无实现授权。
