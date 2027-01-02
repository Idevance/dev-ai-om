# DEV-TASK-176 × DEV-TASK-187 集成验收记录（2027-01-02）

- **类型**：INTEGRATION ACCEPTANCE VERIFICATION（只读核验，不是独立审查，不授权合并/部署）
- **范围**：核验 `Idevance/ai-pm` 分支 `feat/dev-task-176-v04-greenfield-20261229` @ `4c5ef123a`（DEV-TASK-176 V0.4 greenfield + 已合并的 PR #98 / DEV-TASK-187 Context Provider）在**代码、测试、交付状态**三个维度的组合基线
- **基线**：
  - `ai-pm` PR #95（DEV-TASK-176，base `master`）→ **已 squash 合并** `069c429bb3fdd94ca19753a15ba09acd3f184af5`（2026-12-30T10:23:08Z），squash 树与 176 分支 `f4151997f` 完全一致
  - `ai-pm` PR #98（DEV-TASK-187，base `feat/dev-task-176-v04-greenfield-20261229`）→ **已 merge 合并** `4c5ef123a2051950b898d8b8bd7299c85c412c08`（2027-01-02T04:01:11Z），187 分支 head `809eba223fb453688ae8ff35a354d491f6f55a79`
  - `dev-ai-om` PR #79（187 契约+交付报告）→ 已合并 `73008e63`（2027-01-02T02:54:30Z）
  - `ai-pm` `master` 当前 head：`be1395db2`（在 PR #95 squash 之后又前进 9 个提交）
- **核验用 worktree**：`D:/projects/ai-pm-int-verify`（detached @ `4c5ef123a`），未改动任何仓库内容

## 1. 结论先行

**组合基线（176 + 187）自洽可用：`4c5ef123a` 可编译、goal_chat 测试 101/101 通过；但 187 尚未进入 `master`，且 176 分支已落后 `master` 9 个提交——把 176 分支整体并回 `master` 会产生 4 个文件冲突，不建议作为下一步合并路径。** 另外，176/187 的交付文档仍停留在合并前的旧状态（P1）。

| 维度 | 结论 | 判据 |
|---|---|---|
| 代码组合 | ✅ 可编译 | `cargo check --workspace --all-targets` exit 0（仅基线既有 warning） |
| 测试组合 | ✅ 101/101 PASS | 8 个 goal_chat 测试二进制，0 failed（`goal_chat_context_provider` 16 项） |
| 187 是否在 master | ❌ 否 | `master@be1395db2` 的树等于 176@`f4151997f` 的树，不含 187 的 11 文件 |
| 176 分支与 master 关系 | 🟡 分叉 | 176 分支比 master 多 160 提交（176 全部历史 + 187 5 提交），缺 master 后 9 提交 |
| 直接合并 176 分支 → master | 🟡 不建议 | 干跑合并出现 4 个冲突文件（见 §5） |
| 交付状态文档 | ⚠️ P1 漂移 | 187 报告仍写「等待独立复审 @dcad21a5c / 15 项」；176 契约仍写 `In Progress` / PR #95 `Draft/Unmerged`（实为 2026-12-30 已合并） |
| CI 证据 | ⚠️ 缺口 | PR #98 分支 **无任何 CI check 记录**（`no checks reported`）；PR #95 的 Tier 2 全绿只覆盖 176 侧 `f4151997f` |

## 2. 合并拓扑核验

| 事实 | 证据 |
|---|---|
| PR #95 是 **squash merge**（单父） | `git cat-file -p 069c429bb` 只有一个 parent `b92a14185`；message `DEV-TASK-176 GoalChat V0.4 greenfield implementation (#95)` |
| squash 快照树 == 176 分支 `f4151997f` 树 | `git diff --stat 069c429bb f4151997f` 为空 |
| 因此 `master` 含 176 全部代码，但不含 176 的分支提交历史 | `git merge-base --is-ancestor f4151997f origin/master` → false |
| 187 的 5 提交在 176 分支上、不在 `master` 上 | `git log --oneline f4151997f..4c5ef123a`：`9c922b48c`→`d4f4ff650`→`dcad21a5c`→`6e514c34b`→`809eba223` + merge `4c5ef123a` |
| `master` 在 PR #95 之后前进 9 提交 | `be1395db2`(#97 title)、`9dbcb2a90`、`a39ab848c`、`3cf5fa1cd`、`c6e749ef0`、`8859b0020`、`07d318646`、`f25905b83`、`ee854b1e9` |
| 187 差异规模（相对 `f4151997f`） | 11 文件，+4302 / −132；另含 `6e514c34b` 硬上限修复（`parse_context_reads` 增加 `HARD_MAX_READ_REQUESTS = 3`）与 `809eba223` 格式化 |

新增的 2 个提交（非本会话产出，由实施方在 11:24 / 11:42 推送）：

- `6e514c34b fix(goal-chat): enforce context read request hard limit`：`config.max_read_requests` 只能收紧，不能超过 V1 硬上限 3；新增单测 `context_read_request_limit_cannot_exceed_three_even_when_configured_higher`（`context_provider.rs` +3/−2，测试 +17）。
- `809eba223 style(goal-chat): format context provider limit test`：纯格式化。

## 3. 代码与测试验证（在 `4c5ef123a` 上实跑）

| 命令 | 结果 |
|---|---|
| `cargo check --workspace --all-targets` | 通过（exit 0，1m26s；仅基线既有 warning，无 error） |
| `DATABASE_URL=… cargo test -p pm-application --test goal_chat_context_provider --test goal_chat_cognition_refresh --test goal_chat_domain_context --test goal_chat_execution --test goal_chat_member_team --test goal_chat_v04_migration --test goal_chat_v04_subject_idempotency --test goal_chat_v04_workspace_race` | **101 passed / 0 failed**：context_provider **16**、member_team 21、cognition_refresh 20、domain_context 14、execution 12、v04_workspace_race 10、v04_subject_idempotency 7、v04_migration 1 |
| `cargo clippy -p pm-application --lib --test goal_chat_context_provider --test goal_chat_member_team` | 无 error；既有基线 warning 仍在；**新增 1 条 warning**：`goal_chat_context_provider.rs:424` `field_reassign_with_default`（来自 `6e514c34b` 新增的硬上限单测，P3） |
| `rustfmt --check --edition 2021 <187 触及的 9 个叶子文件>` | 通过（exit 0）。若以 `mod.rs` / `lib.rs` 为入口递归检查，会带出基线既有漂移 `cut_dispatch.rs` / `projc_read_client.rs`（R-4=B 未修，非本次引入） |
| 测试库泄漏检查 | `_sqlx_test_%` 计数 0 |

说明：本核验只覆盖 `pm-application` 的 goal_chat 测试面；`apps/pm-api` / `pm-infrastructure` 的集成测试未在本次复跑（PR #95 的 Tier 2 全绿基于 `f4151997f`，PR #98 无 CI 记录）。

## 4. 交付状态核验（文档漂移，P1）

| 文档 | 现写 | 实际 | 级别 |
|---|---|---|---|
| 187 交付报告（dev-ai-om main） | Status：`等待独立复审`；branch @ `dcad21a5c`；PR #98 等待复审；`goal_chat_context_provider` 15 项；合计 100 项 | PR #98 **已合并**（`4c5ef123a`），187 head `809eba223`，含硬上限修复 + 1 项新测试 → 该二进制 **16 项**，合计 101 项 | P1 |
| 187 任务契约 §8 状态日志 | 停在 P1 修复 `dcad21a5c` | 缺 `6e514c34b` / `809eba223` / PR #98 合并 `4c5ef123a` 记录 | P1 |
| README 任务索引 187 行 | `In Review · Authorized`，等待独立复审 | 已合并进 176 分支（stacked），待 176 基线进入 master | P1 |
| 176 契约 | `Status: In Progress`；Last Updated 2026-12-29；多处写 PR #95 `Draft/Unmerged` | PR #95 于 2026-12-30T10:23:08Z 已 squash 合并为 `069c429bb` | P1 |
| `result/DEV-TASK-176/README.md` | 称 PR #94 为当前 Draft 候选，未提 PR #95 合并 | PR #94 已 CLOSED（被 #89/#95 取代），PR #95 已合并 | P1 |

> 处理状态（同一 docs PR）：187 侧 3 项（交付报告、契约 §8、README 索引行）已在首个提交同步；176 侧 2 项（176 契约、`result/DEV-TASK-176/README.md`）经 Owner 授权后已同步（176 契约 §19 + 头部 Status / Last Updated；README 头部 Status + 新增「Merged state and 176/187 integration」小节；历史叙述行保留为 as-of-date 记录、不作改写）。

## 5. 合并路径风险（干跑，只读）

在临时 worktree 上以 `origin/master@be1395db2` 为 HEAD 执行 `git merge --no-commit --no-ff 4c5ef123a`：

- **冲突文件 4 个**：`apps/pm-api/src/pm_goal_chat.rs`、`apps/pm-api/tests/pm_goal_chat.rs`、`crates/pm-application/src/goal_chat/discussion.rs`、`crates/pm-application/src/goal_chat/orchestration.rs`（其中 `orchestration.rs` 双方改动最大：master 侧有阶段拆分重构 + title 功能，187 侧有受控只读轮 / context pack 注入）。
- 合并结果相对 master 为 13 文件 +4652/−11，**未出现对 master 后续 9 提交的误回退**（`migrations/0090–0093`、`handoff_cut_draft.rs`、`ssh_key.rs` 等均由 master 侧保留）。
- 187 与 master 后续提交的文件交集：`apps/ai-pm-worker/src/main.rs`、`apps/pm-api/src/pm_goal_chat.rs`、`crates/pm-application/src/goal_chat/orchestration.rs`。
- 结论：**不要直接合并 `feat/dev-task-176-v04-greenfield-20261229` 到 master**。建议下一步由 master 切新分支，将 187 的 5 个提交（或以 `f4151997f..4c5ef123a` 为 patch）移植到 master 并解决上述 4 个冲突，再开独立 PR 进入 master。
- 备注：dry-run 结束后已 `git merge --abort`，worktree 已恢复干净；该临时 worktree（`D:/projects/ai-pm-mergecheck`）与 `D:/projects/ai-pm-int-verify` 为本次核验创建，可清理。

## 6. 建议的下一步（按用户给定顺序）

1. **集成验收记录落盘**（本文件）：确认组合状态与证据，不含合并授权。
2. **独立审查**：对 `4c5ef123a`（含 `6e514c34b` 硬上限修复）由非实施者做 exact-HEAD review，补 PR #98 缺失的 CI 证据。
3. **决定 176/187 入 master 的路径**：推荐「master 新分支 + 移植 187 提交 + 解决 4 个冲突 + 新 PR」，而不是合并 176 分支。
4. 同步修正 §4 列出的 5 处交付状态漂移。

## 7. 验收后补充（2027-01-02 更新；不改变 §1–§6 的验收结论）

- **CI 缺口已补（exact HEAD）**：`CI Tiered` 以 `workflow_dispatch` 在 `4c5ef123a` 上运行 [run 53251068782](https://github.com/Idevance/ai-pm/actions/runs/53251068782)（2027-01-02T04:57Z 触发）→ **success**：`Change impact triage`、`public-registry-build`、`Linux workspace doctests`、`windows-mirror-lock`、`linux-test-archive`、`Linux full tests` 4/4 分片全部 success；3 个 affected-closure 作业按 Tier 2 选择器 skipped（skipped ≠ passed）。
- **187 历史 run（参考）**：`53242043586` on `6e514c34b` → failure（`public-registry-build`）；`53243942236` on `809eba223` → success（Tier 2）。二者均早于合并提交 `4c5ef123a`，只作参考。
- **间歇性测试失败记录**：8 个测试二进制并发执行时，`goal_chat_v04_workspace_race::terminal_goal_chat_rejects_active_only_writes` 失败一次（`goal_chat_v04_workspace_race.rs:678` 断言）；单测单独、二进制单独、以及 8 二进制再次并发均通过（101/101），`4c5ef123a` 的 CI full tests 4/4 分片亦通过。该测试属 176 基线既有、未被 187 修改；已列入 handoff 待独立审查判断。
- **独立审查 handoff 已落盘**：`result/DEV-TASK-176/INDEPENDENT-REVIEW-HANDOFF-DEV-TASK-176-187-INTEGRATION.md`（目标 exact HEAD `4c5ef123a`，含 13 项核查清单、CI 证据、残余风险与产出要求；未指定审查者，不含 APPROVE 含义）。
- **176 侧文档漂移已同步**：`DEV-TASK-176` 契约头部 Status/Last Updated + 新增 §19；`result/DEV-TASK-176/README.md` 头部 Status + 新增当前状态小节（历史叙述保留为 as-of-date 记录）。
