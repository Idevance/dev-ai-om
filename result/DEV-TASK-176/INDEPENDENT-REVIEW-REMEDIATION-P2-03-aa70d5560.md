# DEV-TASK-176 × DEV-TASK-187 — 第二轮审查 P2-03 修复报告（`aa70d5560`）

- **Status: `READY FOR THIRD INDEPENDENT REVIEW`**（等待第三轮独立审查；不得视为 `APPROVED` 或 `MERGE READY`；未合并、未推送 `master`、未部署）
- **Date:** 2027-01-02
- **Second review record (authority for findings):** `result/DEV-TASK-176/SECOND-INDEPENDENT-REVIEW-RECORD-b38053d6c.md`（dev-ai-om PR #82，分支 `review/dev-task-176-187-second-independent-review-b38053d6c` @ `8dfec3ce`）——审查对象 `b38053d6c34e3240002de18ed7c030709bb5da91`，结论 **`REQUEST CHANGES`**，唯一开放 finding **`P2-03`**
- **Implementation repository:** `Idevance/ai-pm`（远程 `origin`）
- **Remediation branch:** `fix/dev-task-176-187-independent-review-remediation`（与第一轮同一修复分支）
- **Previous HEAD (second-review target):** `b38053d6c34e3240002de18ed7c030709bb5da91`
- **Exact remediation HEAD:** `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75`（单一修复提交 `fix(goal-chat): close P2-03 — unified outcome finalization and minimum result budget`；前一轮修复提交 `b38053d6c` 保持不变）
- **Scope discipline:** 仅修改关闭 P2-03 所需的生产代码与测试（2 文件，+638/−30）；未改 P1-01 / P2-01 / P2-02 / P2-04 / P2-05 / P2-06 的修复面，未改 DEV-TASK-176/187 设计契约，未改数据库 schema / migration，未重构 Context Provider 整体架构，未顺手处理 P3-02 / P3-03；未合并任何 PR、未推 `master`、未部署、未连接生产/Alpha 数据库。

---

## 1. 结论先行

| 项 | 结果 |
|---|---|
| P2-03（本轮唯一开放 finding） | ✅ 已修复：统一 Outcome finalization + 请求字段限长 + 最小有效结果预算；每项子要求有对应回归测试 |
| P1-01 / P2-01 / P2-02 / P2-04 / P2-05 / P2-06 / P3-01 | 未触碰（diff 不含其修复面；既有回归全部保持通过） |
| P3-02（间歇 workspace race 观察） | 🟡 本轮未处理、未宣称解决（10 项 race 测试本轮本地通过） |
| P3-03（分区顺序） | 🟡 本轮未触碰（维持设计与 Owner 确认路径） |
| 本地测试（8 个 goal_chat 二进制） | ✅ **117 passed / 0 failed**（`goal_chat_context_provider` 25→**31**、`goal_chat_member_team` 22、`goal_chat_cognition_refresh` 20、`goal_chat_domain_context` 14、`goal_chat_execution` 12、`goal_chat_v04_workspace_race` 10、`goal_chat_v04_subject_idempotency` 7、`goal_chat_v04_migration` 1） |
| `cargo check --workspace --all-targets` | ✅ 通过（仅基线既有 warning，无新增；改动文件无 warning） |
| Clippy（`cargo clippy --workspace --all-targets --locked`，与 CI PA-08 同命令） | ✅ 无 error |
| rustfmt（改动 2 文件，CI 同口径 `--config skip_children=true,reorder_modules=false`） | ✅ 通过 |
| 精确修复 HEAD 的 CI | ✅ `CI Tiered` run **[`53264302512`](https://github.com/Idevance/ai-pm/actions/runs/53264302512)**（`workflow_dispatch`, ref `fix/dev-task-176-187-independent-review-remediation`, head SHA `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75`）**completed / success**（Tier 2 全绿；3 个 affected-closure job 按工作流分流 skipped，skipped ≠ passed） |
| 本地测试数据库 | ✅ 实际可用（本机 `aipm-dev-postgres` 容器 @ `127.0.0.1:16433`）；全部 PostgreSQL 回归均真实执行，无「因 DB 不可用而未执行」的测试 |
| 当前状态标记 | **`READY FOR THIRD INDEPENDENT REVIEW`**（不自标 `APPROVED` / `MERGE READY`） |

**是否具备第三轮独立审查条件：是。** 第二轮审查 §4「Required closure」各项均已在精确 HEAD `aa70d5560` 落实（见 §2 映射）。第三轮独立审查与 Owner 接受仍必须由独立方 / Owner 完成；本报告不构成通过结论。

---

## 2. P2-03 问题 → 代码修复映射（Finding → 代码 → 测试）

> 路径相对 `Idevance/ai-pm`；行号为 `aa70d5560` 上的位置。测试文件：`crates/pm-application/tests/goal_chat_context_provider.rs`（下称 `ctx_tests`）。

### 2.1 提前返回绕过统一限制器（审查 §4 源证据 1–5）

- **根因（审查确认）：** `ContextReadRequest.kind` / `op` 为无长度约束 String；`execute_one` 对非法 kind/op 在 `kind_allows` 检查处提前返回 `ReadOutcome::rejected`，该返回点在 `enforce_result_char_limit` 调用之前，未限制的请求字段随后随 outcome 序列化进 Context Read Manifest。
- **修复（两层）：**
  1. **请求字段限长（源头）：** `context_provider.rs:1002-1007` 新增 `MAX_REQUEST_FIELD_CHARS = 64`（合法 kind/op 白名单最长 15/9 字符；该取值同时保证 `execute_one` 对未知 kind/op 的 rejected 回显加上 V8 必需字段信封仍低于最小有效预算，最坏情形不击穿单结果预算）。`parse_context_reads`（`context_provider.rs:1071-1090`）对超长 kind/op 按同一既有 reason 码 `invalid_context_read_request` 拒绝为 V9 占位——**保留清晰 rejected 语义、不把非法请求变成成功、不触发 provider 调用，超长原文不进入任何 Outcome 或 Manifest**。
  2. **统一 finalization（出口）：** `execute_one` 不再自带限流调用（`context_provider.rs:1198-1206` 删除原内联调用并注明缘由）；`execute_context_reads` 在唯一出口对**每一条** Outcome 执行 `finalize_read_outcome`（`context_provider.rs:1105-1113` 与 `1181-1186`）——覆盖轮截断占位、非法请求占位（解析期 `Err`）与 `execute_one` 全部返回路径（含非法 kind/op 提前返回与授权失败 `not_found_outcome` 提前返回）。**任何成功/失败结果都经过同一字符预算处理后才会进入结果集与 Manifest；不存在绕过 finalization 的提前 return。**
- **测试：** Test A / B / C（见 §3）。

### 2.2 最小预算与 V8 必需字段冲突（审查 §4「Additional minimum-budget edge」）

- **根因（审查确认）：** `read_result_max_chars` 原下界为 1；`enforce_result_char_limit` 在极端小预算下丢弃 `result` 后不再验证序列化结果是否回到预算内——「被接受的配置」可能在实际输出时静默超限。
- **修复：**
  1. **V8 必需字段信封最小预算：** `context_provider.rs:52-59` 新增 `MIN_READ_RESULT_MAX_CHARS = 512`（文档注明推导依据）；`clamp_to_hard_ceilings`（`context_provider.rs:131-146`）与 `effective_read_result_max_chars`（`context_provider.rs:153-159`）把低于最小值的配置**规范化提升**到最小有效值（与既有硬上限夹取同一机制，`from_env` 亦经 `clamp_to_hard_ceilings` 生效；直接赋值/旧调用方来源经 `effective_*` 使用点夹取）。字符口径保持为**序列化 JSON 的 Unicode scalar 数**（`chars().count()`），实现与测试一致，不与字节数混用。
  2. **必需字段完整性：** 最坏情形必需字段信封（`index/kind/op/status/reason/authorization/truncated/revision/commit_sha/observed_at`，`result` 缺席；最长合法 kind/op、最长谓词、满长 revision(64)/commit_sha(40)、`index = usize::MAX`）由回归测试断言严格小于 512——**任何被接受的配置下必需字段不被截断或删除**。
  3. **兜底截断披露：** `enforce_result_char_limit`（`context_provider.rs:1213-1275`）在 `result` 丢弃后仍超预算时（如 provider 错误码回显过长把 envelope 字段 `reason` 撑破预算），逐级截断 `reason` 直至满足预算；截断由 `truncated=true` 披露。必需字段信封 ≤ 最小预算（测试断言）保证该循环必然在清空 reason 前收敛，不存在「静默违反字符上限」的返回路径。
- **测试：** Test D 两例 + Test E + 既有两处测试就地扩展（见 §3）。

### 2.3 明确不在本轮范围（审查未列为 P2-03 closure，仅记录）

- **观察（未修改）：** kb/pc/projc HTTP 读客户端（`pm-infrastructure`）将 provider 错误体 `{"error":{"code":…}}` 的 `code` 透传为 `ProviderError.code`，最终回显进 outcome `reason`；provider 返回的 `revision`（kb read）亦为 provider 可控字符串且属 V8 必需字段（不可截断）。pm-application 侧 finalization 已对 `reason` 兜底截断，但 provider 侧字段的源头限长属 provider 契约（congition 侧）问题，不在本轮修复范围——**仅记录，不改代码**。
- 第二轮审查 §5 提到的 product_context/project_context 失败注入测试缺口、P3-02、P3-03：维持原状，未在本轮处理。

---

## 3. 新增回归测试与执行结果（Test A–E）

| # | 测试（`ctx_tests`） | 覆盖 | 关键断言 | 结果 |
|---|---|---|---|---|
| A | `oversized_invalid_kind_is_rejected_bounded_and_skips_provider` | 超长非法 kind（4,000 字符） | 解析阶段按 `invalid_context_read_request` 拒绝；outcome 仍 `rejected` 且序列化 ≤ 生效预算；`kind="_invalid"`，超长原文不进入 Manifest；`kb_calls`/`pc_calls` = 0（不触发 provider） | ✅ PASS |
| B | `oversized_invalid_op_is_rejected_bounded_and_skips_provider` | 超长非法 op（4,000 字符） | 同 Test A 口径（`op="_invalid"`） | ✅ PASS |
| C | `all_failure_paths_share_unified_budget_finalization` | rejected / unavailable / 授权失败统一限长 | unavailable 路径以 4,000 字符 provider 错误码回显构造超预算 envelope：outcome 仍 `unavailable`、`truncated=true` 披露、序列化 ≤ 3,000、reason 保留 `provider_unauthorized:` 前缀；同轮 rejected（非法请求占位）与授权失败（撤销关联 → `not_found`）均 ≤ 预算；Manifest 序列化受同一预算约束 | ✅ PASS |
| D-1 | `min_result_budget_envelope_preserves_mandatory_v8_fields`（纯函数） | 最小有效预算定义 | `clamp_to_hard_ceilings` 与 `effective_*` 把 1 字符配置提升到 512；最坏情形 V8 必需字段信封 < 512 | ✅ PASS |
| D-2 | `minimum_budget_round_preserves_mandatory_fields_and_discloses_truncation`（真实 PostgreSQL） | 最小预算下真实读取轮 | 配置 1 字符 → 生效预算 512；超限成功读取：`kind/op/authorization.predicate/observed_at` 完整保留、result 截断为前缀预览并以 `…` 披露、输出 ≤ 512；未超限失败读取（404）不误标截断、reason 完整 | ✅ PASS |
| E | `unicode_results_truncate_on_char_boundaries_within_budget`（真实 PostgreSQL） | Unicode 边界 | 𠮷(4B)/漢(3B) 混合内容：预算按字符数计量（保留 >2,000 个多字节字符，按字节截断只能 <1,000，区分两种口径）；无 U+FFFD 损坏字符；`…` 标记在 3,000 与 512 两档预算下均不使最终序列化超预算 | ✅ PASS |

**既有测试就地扩展（不新建近似测试）：**
- `provider_config_effective_values_are_clamped_to_protocol_hard_ceilings`：0/极小值收敛段中 `read_result_max_chars` 的下界断言由 `1` 改为 `MIN_READ_RESULT_MAX_CHARS`。
- `from_env_cannot_raise_protocol_hard_ceilings`：新增阶段 3——环境变量 `AI_PM_GOAL_CHAT_CTX_RESULT_MAX_CHARS=1` → `from_env` 规范化提升到最小有效预算。

**执行结果（本机 `aipm-dev-postgres` @ `127.0.0.1:16433`，全部真实执行）：**
- `goal_chat_context_provider`：**31 passed / 0 failed**（25 + 新增 6；含上述 A–E 与全部既有 P1/P2 回归）。
- `goal_chat_member_team`：**22 passed / 0 failed**；`goal_chat_cognition_refresh` **20**；`goal_chat_domain_context` **14**；`goal_chat_execution` **12**；`goal_chat_v04_workspace_race` **10**；`goal_chat_v04_subject_idempotency` **7**；`goal_chat_v04_migration` **1** —— 8 个二进制合计 **117 passed / 0 failed**。
- `cargo check --workspace --all-targets`：通过；改动文件无 warning（基线既有 warning 不在本轮范围）。
- `cargo clippy --workspace --all-targets --locked`：无 error。
- `rustfmt --edition 2021 --check --config skip_children=true,reorder_modules=false`（改动 2 文件）：通过。

---

## 4. 修改文件与 diff 统计（`b38053d6c..aa70d5560`）

| 文件 | +/− |
|---|---|
| `crates/pm-application/src/goal_chat/context_provider.rs` | +91 / −27 |
| `crates/pm-application/tests/goal_chat_context_provider.rs` | +547 / −3 |
| **合计（2 文件）** | **+638 / −30** |

生产代码改动集中在 `context_provider.rs`：新增 2 个常量（`MIN_READ_RESULT_MAX_CHARS`、`MAX_REQUEST_FIELD_CHARS`）、`parse_context_reads` 字段限长、`execute_context_reads` 统一 finalization（新增 `finalize_read_outcome` 出口函数）、`execute_one` 移除内联限流、`enforce_result_char_limit` 兜底截断 `reason`、配置规范化下界提升。未改动 orchestration / execution / 迁移 / 契约文档。

---

## 5. 精确 HEAD CI

- **Run:** [`CI Tiered #53264302512`](https://github.com/Idevance/ai-pm/actions/runs/53264302512)，触发方式 `workflow_dispatch`（与第一轮相同），ref `fix/dev-task-176-187-independent-review-remediation`，head SHA `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75`。
- **结论:** completed / **success**（Tier 2：public-registry-build 含 workspace Clippy 与 changed-file 格式检查、Linux workspace doctests、windows-mirror-lock、linux-test-archive、Linux full tests 4 shards 全绿；3 个 affected-closure job 按工作流分流 skipped——skipped ≠ passed，也非失败）。
- 未以旧 HEAD（`b38053d6c` / `4c5ef123a`）的 CI 结果替代本 HEAD 验证。

---

## 6. 状态与后续

- **当前状态：`READY FOR THIRD INDEPENDENT REVIEW`。**
- 修复分支 `fix/dev-task-176-187-independent-review-remediation` @ `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75` 已推送 origin；未创建/合并 PR、未修改 `master`、未部署。
- 待第三轮独立审查（建议审查对象 = `b38053d6c..aa70d5560` 单提交 diff，并复核本报告 §2 的映射与 §3 的测试证据）；Owner 接受仍为最终门禁。
- §2.3 的 provider 侧观察项与 P3-02 / P3-03 保持独立跟踪，不随本轮关闭。
