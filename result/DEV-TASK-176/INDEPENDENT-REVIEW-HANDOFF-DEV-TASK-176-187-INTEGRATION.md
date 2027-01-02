# DEV-TASK-176 × DEV-TASK-187 — Independent Review Handoff (Integration Baseline)

- **Review target (exact HEAD):** `4c5ef123a2051950b898d8b8bd7299c85c412c08` — `Merge pull request #98 from Idevance/feat/dev-task-187-context-provider`, branch `feat/dev-task-176-v04-greenfield-20261229`
- **Tree equivalence:** `tree(4c5ef123a) == tree(809eba223fb453688ae8ff35a354d491f6f55a79)`（PR #98 的 head；合并未引入额外树差异）
- **DEV-TASK-176 baseline (accepted/merged):** `f4151997fe7cb7cfaf2ded744d990b30f5473b90`；其树与 `master` 上 PR #95 的 squash 提交 `069c429bb3fdd94ca19753a15ba09acd3f184af5` 完全一致
- **`master` head at handoff:** `be1395db24699bc1e2dcfc93a9a8e5ea29307864`（PR #97）
- **Merge base (`master` × 176 branch):** `b92a14185d41deefed618de17d34a0773fefd4a9`
- **Handoff status:** `READY FOR INDEPENDENT REVIEW — REVIEWER NOT YET RECORDED`
- **PR state at handoff:** PR #98 已 **merge** 入 176 分支（`2027-01-02T04:01:11Z`，merge commit `4c5ef123a`）；176 分支 **尚未**进入 `master`；`ai-pm` 当前无任何 open PR
- **Prior review record on PR #98:** 3 次 `COMMENTED` review（`luqizheng`），目标 HEAD 仅到 `dcad21a5c`；最后一条结论为「P1 代码修复已确认；**暂缓 APPROVED，待 CI 与描述同步**」

## 1. Purpose and independence requirement

本 handoff 用于让**未参与实现、且未出具此前 PR #98 审查意见（含 P1 发现与复审）的独立审查者**，对 `4c5ef123a` 的 176 + 187 组合基线做 exact-HEAD 独立审查，并在合并 176 基线进 `master` 之前给出明确结论。

此前审查、交付报告、验收记录与实施者说明均为**支持性上下文**，不能替代独立审查。审查者应独立阅读 diff 与相关源码、独立核对测试与 CI 证据，并自行记录身份、日期、exact HEAD、范围、发现与处置。

**独立性要求：**

1. 审查者不得是本轮 176/187 的实现者或修复者。
2. 审查者不得直接复用本 handoff 的判断作为结论；本文件只列「需要独立验证的问题清单」。
3. 本 handoff **不是** APPROVE、不是 Owner Acceptance、不是合并授权。

## 2. Target, topology and why this exact HEAD

| 事实 | 证据 |
|---|---|
| DEV-TASK-176 已以 **squash** 形式进入 `master`（PR #95，2026-12-30T10:23:08Z） | merge commit `069c429bb` 单父；`git diff --stat 069c429bb f4151997f` 为空 |
| 187（PR #98）以 **merge** 形式进入 176 分支，未进入 `master` | `4c5ef123a` 双父（`f4151997f` × `809eba223`）；`master@be1395db2` 树不含 187 的 11 文件 |
| `master` 在 PR #95 之后前进 9 个提交（`be1395db2` 起） | 含 goal-chat 阶段拆分重构、CUT 草稿、candidate intake、ssh-keys、title 等 |
| 176 分支相对 `master`：160 独有提交（154 条 176 历史 + 187 的 6 个），落后 10 个提交（PR #95 squash `069c429bb` + 其后 9 个） | `git rev-list --left-right --count origin/master...4c5ef123a` → `10 160`；`merge-base` = `b92a14185` |

**审查对象 = `4c5ef123a`**（不是 `809eba223`，也不是 `master@be1395db2`）。原因：

- 它是 176 + 187 组合后的**实际交付基线**；
- 它包含两个**此前从未被审查**的提交（`6e514c34b`、`809eba223`，见 §4）；
- 187 的既有审查只到 `dcad21a5c`。

## 3. Change scope

相对 176 基线 `f4151997f`，187 引入 11 个文件、+4302 / −132：

| 文件 | 角色 |
|---|---|
| `crates/pm-application/src/goal_chat/context_provider.rs` | 新增（约 2212 行）：自动上下文包、受控只读轮、授权解析、`code_read`、Manifest |
| `crates/pm-application/src/goal_chat/orchestration.rs` | 接入自动包 + 受控只读轮 + 逐请求重新授权 + `read_round_exhausted` + member/synthesis 忽略标记 |
| `crates/pm-application/src/goal_chat/domain_object.rs` | `ResolverRegistry` 接通真实读端口；resolver 字段可见性调整 |
| `crates/pm-application/src/goal_chat/member.rs` | `PlanWire` 增加 `context_reads` |
| `crates/pm-application/src/goal_chat/mod.rs` | 导出 `context_provider` |
| `crates/pm-application/tests/goal_chat_context_provider.rs` | 新增：AC-01…AC-12 + 11 请求硬上限等测试（该文件共 16 项测试） |
| `crates/pm-application/tests/goal_chat_member_team.rs` | 适配 `run_member_execution` 新参数 + AC-08 独立用例（成员段 / synthesis 段忽略 `context_reads`） |
| `crates/pm-infrastructure/src/goal_chat_context_port.rs` | 新增：`CognitionReadPort` 的 HTTP 适配器，复用 `KbReadClient` / `PcReadClient` / `ProjCReadClient` |
| `crates/pm-infrastructure/src/lib.rs` | 导出新模块 |
| `apps/pm-api/src/pm_goal_chat.rs` | Domain Context resolver 由 `alpha_default()` 改为 HTTP 端口装配 |
| `apps/ai-pm-worker/src/main.rs` | 构造 `ContextRuntime` 并传入 execution / member 执行路径 |

不在范围内：`DEV-TASK-176` 基线内容本身（已 merge 至 master 的 176 代码）、数据库迁移、协议 0.1.1 前端、部署与生产库。

## 4. Prior review history and what remains open

PR #98 的 3 条 review（均 `COMMENTED`，作者 `luqizheng`）：

| 时间（UTC+8） | 目标 HEAD | 内容摘要 |
|---|---|---|
| 2027-01-02 10:15 | `d4f4ff650` | **P1**：`execute_context_reads` 忽略 `acting`（`let _ = acting`），整轮复用同一 `AuthorizedScope`；同轮内撤销 Product membership / Product–Project link 后，后续请求仍用旧授权。要求逐请求重新授权 + 同轮中途撤销回归测试 |
| 2027-01-02 10:47 | `dcad21a5c` | 复审：逐请求重新授权（`reauthorize_for_read`）**代码层面确认已修复**；同轮撤销回归测试存在。但**暂缓 APPROVED**：该 HEAD 无 CI；PR 描述仍是旧数字（14/14、97/97） |
| 2027-01-02 10:52 | `dcad21a5c` | 补充核验：`CI Tiered` 自动触发条件为 `pull_request.branches: [master]` + `workflow_dispatch`；stacked base 不会自动触发；建议手动 dispatch 并回填 run |

**审查者需要独立确认的「未闭环项」：**

1. **`6e514c34b` 未被任何 review 覆盖**：`parse_context_reads` 新增 `HARD_MAX_READ_REQUESTS = 3`，使 `config.max_read_requests` 只能收紧不能放宽；另新增单测 `context_read_request_limit_cannot_exceed_three_even_when_configured_higher`（该测试触发 1 条 clippy P3 警告，见 §7）。
2. **`809eba223` 未被 review 覆盖**：纯格式化。
3. **合并提交 `4c5ef123a` 本身未被 review**：需确认 merge 未引入语义差异（树与 `809eba223` 相同，见头部）。
4. **CI 证据此前缺失**：见 §6，本次 handoff 已补 dispatch。
5. **PR #98 描述与交付报告在合并时点的数字一致性**：PR 描述为旧数字；交付报告已同步为 16 项 / 101 项。审查者应以其独立核对的测试计数为准。

## 5. Required independent review checklist

审查者应独立验证（不限于此清单）：

1. **exact diff 与范围**：HEAD == `4c5ef123a`；相对 `f4151997f` 只有 §3 的 11 个文件；无隐藏提交或未声明的行为变更。
2. **逐请求重新授权（原 P1）**：`execute_context_reads` 是否在**每一条**请求执行前经由 `reauthorize_for_read` 重新校验 `acting` 租户一致性、GoalChat 可访问性（`load_goal_chat` → `ensure_scope_access`）与有效 Product–Project 关联（`AuthorizedScope::resolve`）；是否存在任一路径仍复用整轮开始的 `AuthorizedScope`；`acting` 是否真正参与授权而非仅保留签名。
3. **TOCTOU 残余**：授权查询（SQL）与随后读取（provider HTTP / git 子进程 / SQL）之间仍存在 READ COMMITTED 下的窗口。请判断该残余是否已在设计文档与交付报告中**明确披露 + 划定边界**，是否与契约允许的强度一致；不要求引入长事务或锁改造，但若披露不实或不充分，应开 finding。
4. **V1–V12 约束**：
   - V1 每轮 ≤3 请求且为**协议硬上限**（`HARD_MAX_READ_REQUESTS` 来自 `6e514c34b`，需独立确认配置无法突破）；
   - V2/V3 kind 白名单与 op 固定；
   - V4–V8 参数合法性（`work_items` 窗口、`since` 格式等）；
   - V9 单请求失败不中断其他请求；
   - V10 读取结果必须包在「不可信数据」边界内；
   - V11 每 Execution 至多一轮受控读取（第二轮请求应被拒并标记 `read_round_exhausted`）；
   - V12 结果不得越权（不得返回授权范围之外对象）。
5. **授权与 fail-closed**：未关联 Project 与不存在对象应不可区分（`not_found`）；缺配置 / 超时 / 错误映射不得回落示例数据；`product.status='normal'`、`product_member`、`product_project_link` 生效状态均参与判断。
6. **`code_read` 安全边界**：ref → 精确 commit 解析、仓库路径校验、64KB 上限、bare clone 缓存缺失时 fail-closed（不得在读取轮内做网络 clone）。
7. **端口/适配器分层**：`pm-application` 定义 `CognitionReadPort`，`pm-infrastructure` 实现 HTTP 适配器并复用 `KbReadClient` / `PcReadClient` / `ProjCReadClient`；依赖方向是否正确、错误映射是否合理。
8. **自动上下文包**：7 分区确定性组装、≤8,000 字符预算、低优先级分区可丢弃、分区 7 截断披露永不截断、Scope 头保留。
9. **manifest 与零领域写入**：`context_pack` / `context_read_results` / `context_reads_ignored` / `read_round_exhausted` 等字段是否准确记录；受控读取是否不产生任何领域写入。
10. **member_team 边界（AC-08）**：仅 plan 段可注入 `ContextRuntime`；成员段与 synthesis 段即使输出 `context_reads` 也必须 0 次读取调用，并在 manifest 记录 `context_reads_ignored=true`。
11. **测试质量**：
    - `revoking_link_denies_next_read`（跨调用撤销）与 `revoking_link_denies_later_read_in_same_context_read_round`（同轮中途撤销）是否真正经由真实 PostgreSQL 授权路径、断言是否可被无关原因「假通过」；
    - 桩端口是否只桩化外部读面、未桩化授权；
    - 测试注入是否仅为测试侧实现、未污染生产路径（例如是否存在回调用作测试钩子）。
12. **回归面**：`run_execution_with_context` / `run_member_execution` 新参数对既有调用方（API、worker、测试）的影响是否完整覆盖；`ResolverRegistry` 改动是否破坏其他 resolver。
13. **文档一致性**：交付报告 / 契约 / README / 验收记录与 `4c5ef123a` 的实际状态是否一致（16 项 context_provider 测试、8 个二进制合计 101 项、PR #98 已合并 `4c5ef123a`）。

## 6. CI evidence

`CI Tiered` 自动触发条件为 `pull_request.branches: [master]`；PR #98 的 base 是 176 分支，因此**合入前无任何自动 CI 记录**。合入后以 `workflow_dispatch` 在 branch ref 上取数：

| Run | Head SHA | 触发 | 结果 |
|---|---|---|---|
| [53242043586](https://github.com/Idevance/ai-pm/actions/runs/53242043586) | `6e514c34b`（187 中间提交） | `workflow_dispatch` | **failure**：`public-registry-build` 失败（`809eba223` 为格式修复，见下行） |
| [53243942236](https://github.com/Idevance/ai-pm/actions/runs/53243942236) | `809eba223`（187 最终提交，树 == `4c5ef123a`） | `workflow_dispatch` | **success**：Tier 2 全绿（public-registry-build、workspace doctests、windows-mirror-lock、linux-test-archive、Linux full tests 4/4 分片）；3 个 affected-closure 作业按 Tier 2 策略 skipped（skipped ≠ passed） |
| [53251068782](https://github.com/Idevance/ai-pm/actions/runs/53251068782) | `4c5ef123a`（**本审查目标**） | `workflow_dispatch`（2027-01-02T04:57Z，workflow `CI Tiered`） | **success**：`Change impact triage`、`public-registry-build`、`Linux workspace doctests`、`windows-mirror-lock`、`linux-test-archive`、`Linux full tests` 4/4 分片全部 success；3 个 affected-closure 作业按 Tier 2 策略 skipped |

要点：

- 只有 `4c5ef123a` 这次是**合并后 exact-HEAD** 的 CI；前两次是 187 分支提交上的 CI。
- skipped 的 3 个作业属于 Tier 2 选择器设计，不构成失败，但**也不构成 PASS 证据**。
- 审查者应自行打开 run 页面核对 HEAD 关联与失败/成功作业明细，不要仅依赖本表。

## 7. Local verification evidence at `4c5ef123a` (worktree `D:/projects/ai-pm-int-verify`)

| 命令 | 结果 |
|---|---|
| `cargo check --workspace --all-targets` | 通过（exit 0；仅基线既有 warning，0 error） |
| `DATABASE_URL=… cargo test -p pm-application --test goal_chat_context_provider --test goal_chat_cognition_refresh --test goal_chat_domain_context --test goal_chat_execution --test goal_chat_member_team --test goal_chat_v04_migration --test goal_chat_v04_subject_idempotency --test goal_chat_v04_workspace_race` | 两次运行均为 **101 passed / 0 failed**（context_provider 16、member_team 21、cognition_refresh 20、domain_context 14、execution 12、v04_workspace_race 10、v04_subject_idempotency 7、v04_migration 1） |
| `cargo clippy -p pm-application --lib --test goal_chat_context_provider --test goal_chat_member_team` | 0 error；**新增 1 条 warning**：`goal_chat_context_provider.rs:424` `field_reassign_with_default`（来自 `6e514c34b` 新增测试，P3） |
| `rustfmt --check --edition 2021 <187 触及的 9 个叶子文件>` | 通过；以 `mod.rs` / `lib.rs` 递归检查会带出基线既有漂移 `cut_dispatch.rs` / `projc_read_client.rs`（R-4=B，非 187 引入） |
| `_sqlx_test_%` 残留 | 0 |

**已观察到的间歇性失败（须纳入独立判断，不要视为已解决）：** 在 8 个测试二进制**并发**执行时，`goal_chat_v04_workspace_race::terminal_goal_chat_rejects_active_only_writes` 曾失败一次，panic 位置 `goal_chat_v04_workspace_race.rs:678`（断言 5 个并发 Active-only 写入必须都返回 `Conflict("goal_chat_not_active")`）；随后单测单独运行、该二进制单独运行、以及 8 二进制再次并发运行均通过（101/101），且 `4c5ef123a` 的 CI Tier 2 `Linux full tests` 4/4 分片亦为 success。该测试为 **176 基线既有**、未被 187 修改。是否属于测试/环境并发敏感性（而非行为缺陷）需审查者独立判断或要求补证据。

## 8. Merge-path context (informs the post-review decision; not part of the review verdict)

只读干跑（`origin/master@be1395db2` 上 `git merge --no-commit --no-ff 4c5ef123a`）：

- **冲突 4 个文件**：`apps/pm-api/src/pm_goal_chat.rs`、`apps/pm-api/tests/pm_goal_chat.rs`、`crates/pm-application/src/goal_chat/discussion.rs`（add/add）、`crates/pm-application/src/goal_chat/orchestration.rs`（内容冲突；master 侧有阶段拆分重构与 title，187 侧有受控只读轮）。
- 合并结果相对 master 为 13 文件 +4652 / −11，**未回退** master 后续 9 提交。
- 结论：**不建议直接合并 `feat/dev-task-176-v04-greenfield-20261229` → `master`**。推荐路径：从 `master` 切新分支，移植 187 的变更（`f4151997f..4c5ef123a` 的 6 个提交或以 patch 方式），解决上述 4 处冲突，再开独立 PR 进 `master`，并让该 PR 走 `CI Tiered` 自动触发路径。

## 9. Required reviewer output

审查记录应包含：

- 审查者身份与审查日期；
- exact HEAD（`4c5ef123a2051950b898d8b8bd7299c85c412c08`）与基线 SHA；
- 确认审查的文件与范围；
- 方法与证据（读过的 diff / 源码、实跑或核对的测试与 CI run）；
- 按严重度分级的发现（附文件 / 行号）；
- 明确结论：`PASS` / `PASS WITH CONDITIONS` / `REQUEST CHANGES`；
- 残余风险与必须的后续动作（至少覆盖：TOCTOU 残余披露是否充分、`6e514c34b` 硬上限、`809eba223` 格式提交、`terminal_goal_chat_rejects_active_only_writes` 间歇失败、合并路径选择）；
- 声明审查独立于实现与此前 PR #98 的审查意见。

可由审查者以自己的账号提交 GitHub review；不得代他人提交 review，不得伪造第二方审查。

## 10. Governance boundary

- 本 handoff 不授予合并、部署、发布、生产/Alpha 数据库或 `DEV-TASK-177` 授权。
- `ai-pm` 当前无 open PR；176 分支是否、以及如何进入 `master`，须在独立审查结论与 Owner 接受后另行决定（见 §8 推荐路径）。
- 以下事项不在本次审查范围、需 Owner 另行处理：`congition` PR #6 合并与 `chore/baseline-clippy` 建 PR（此前因 token 403 受阻）。
- 历史遗留、仍未闭环项（不属于 187 变更，但影响 176 总体接受）：`DEV-TASK-176` §13 / §18.5 的 Timeline 运行时 ACL 缺口（R-4=B → 另案的基线 rustfmt 漂移）。
