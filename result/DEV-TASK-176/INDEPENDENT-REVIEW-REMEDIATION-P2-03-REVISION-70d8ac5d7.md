# DEV-TASK-176 × DEV-TASK-187 — 第三轮审查 P2-03（revision 长度边界）修复报告（`70d8ac5d7`）

- **Status: `READY FOR FOURTH INDEPENDENT REVIEW`**（等待第四轮独立审查；不得视为 `APPROVED` 或 `MERGE READY`；未合并、未推送 `master`、未部署）
- **Date:** 2027-01-02
- **Third review finding (authority):** 第三轮独立审查对 `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75` 的结论——`ReadOutcome.revision` 可能来自 Cognition provider 且无长度限制，`enforce_result_char_limit` 处理完 `result` 与 `reason` 后 Outcome 仍可能超过有效字符预算
- **Implementation repository:** `Idevance/ai-pm`（远程 `origin`）
- **Remediation branch:** `fix/dev-task-176-187-independent-review-remediation`（与前两轮同一修复分支）
- **Previous HEAD (third-review target):** `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75`
- **Exact remediation HEAD:** `70d8ac5d7a026acf658d8cd7e453d6930f0ae996`（单一修复提交 `fix(goal-chat): close third-round P2-03 — bound provider-sourced revision`）
- **Scope discipline:** 仅修改 `crates/pm-application/src/goal_chat/context_provider.rs` 与 `crates/pm-application/tests/goal_chat_context_provider.rs` 两个文件（+275/−32）；不改预算定义与数值（`MIN_READ_RESULT_MAX_CHARS=512` / 硬上限 3,000 / 字符口径不变）、不改数据库迁移/任务契约、不重构 Context Provider、不处理 P2-05 / P3-02 / P3-03；未创建/合并 PR、未推 `master`、未部署。

---

## 1. 结论先行

| 项 | 结果 |
|---|---|
| P2-03（第三轮：provider `revision` 无长度上限） | ✅ 已修复：应用边界规范化 + finalizer 级联收口 + `truncated` 披露；每项子要求有对应回归测试 |
| 前两轮已关闭的 P1-01 / P2-01…P2-06 / P3-01 修复面 | 未触碰（diff 不含其代码路径；既有回归全部保持通过） |
| P2-05（product/project 失败注入缺口）/ P3-02 / P3-03 | 🟡 本轮未处理（按指令禁止范围排除） |
| 本地测试（8 个 goal_chat 二进制） | ✅ **119 passed / 0 failed**（`goal_chat_context_provider` 31→**33**、`goal_chat_member_team` 22、`goal_chat_cognition_refresh` 20、`goal_chat_domain_context` 14、`goal_chat_execution` 12、`goal_chat_v04_workspace_race` 10、`goal_chat_v04_subject_idempotency` 7、`goal_chat_v04_migration` 1） |
| `cargo check --workspace --all-targets` | ✅ 通过（改动文件无 warning） |
| Clippy（`cargo clippy --workspace --all-targets --locked`，与 CI PA-08 同命令） | ✅ 无 error |
| rustfmt（改动 2 文件，CI 同口径 `--config skip_children=true,reorder_modules=false`） | ✅ 通过 |
| 精确修复 HEAD 的 CI | ✅ `CI Tiered` run **[`53267209458`](https://github.com/Idevance/ai-pm/actions/runs/53267209458)**（`workflow_dispatch`, ref `fix/dev-task-176-187-independent-review-remediation`, head SHA `70d8ac5d7a026acf658d8cd7e453d6930f0ae996`）**completed / success**（Tier 2 全绿；3 个 affected-closure job 按工作流分流 skipped，skipped ≠ passed） |
| 本地测试数据库 | ✅ 实际可用（本机 `aipm-dev-postgres` @ `127.0.0.1:16433`）；全部 PostgreSQL 回归真实执行 |
| 当前状态标记 | **`READY FOR FOURTH INDEPENDENT REVIEW`**（不自标 `APPROVED` / `MERGE READY`） |

---

## 2. 问题 → 代码修复映射

> 行号为 `70d8ac5d7` 上的位置；测试文件 `crates/pm-application/tests/goal_chat_context_provider.rs`（下称 `ctx_tests`）。

### 2.1 为 provider 返回的 revision 定义明确长度上限（要求 1）

- `context_provider.rs:51-57` 新增 `pub const MAX_REVISION_CHARS: usize = 64`：revision 是不透明短标签（git-ish revision / 版本号），provider 侧无隐含长度约定可依赖；取值与最小预算信封推导（[`MIN_READ_RESULT_MAX_CHARS`]，回归断言采用同长 revision=64）一致。预算定义与数值未改动。

### 2.2 应用边界规范化，不依赖 provider 遵守隐含约定（要求 2）

- `ReadOutcome.revision` 进入应用结果的唯一 provider 入口是 kb_doc read（`execute_cognition_object`，`context_provider.rs:1434-1457`）：`body.get("revision")` 在构造 Outcome 前即规范化——超长按字符（Unicode scalar）截断到 `MAX_REVISION_CHARS`，保留前缀（溯源可用性）；不依赖 provider 行为，超长原文不进入任何 Outcome 或 Manifest。
- **截断披露（要求 6）：** 截断发生时 `ok_outcome` 收到 `truncated=true`（既有 `truncated` 语义；该标志为逐 Outcome 的内容裁剪披露，V8 `status + truncated` 组合语义不变）——`oversized_provider_revision_is_normalized_and_disclosed` 断言 `truncated=true` 与 `status="ok"` 并存。

### 2.3 其他 provider 来源 Outcome 字段盘点（要求 3）

| 字段 | 来源 | 边界 |
|---|---|---|
| `result` | provider 响应体（kb/pc/projc/code） | finalizer 第一层收缩为前缀预览（第二轮）✅ |
| `reason` | provider 错误体 `code` 回显（provider 可控） | finalizer 第二层截断（第二轮，Test C 覆盖）✅ |
| `revision` | provider 响应体（仅 kb read） | **本轮：应用边界规范化 + finalizer 第三层兜底** ✅ |
| `commit_sha` | 本地 `git rev-parse --verify` 输出 trim（git 契约 40 hex，有界） | finalizer 级联兜底覆盖（非 provider 来源）✅ |
| `authorization` | 服务端 `AuthorizedScope::predicate()` 静态字符串 | 有界 ✅ |
| `kind`/`op` | 请求回显 | 白名单 + 解析期限长（第二轮）✅ |
| `status`/`index`/`truncated`/`observed_at` | 服务端常量/计数/时钟 | 有界 ✅ |

- 附带核查（不在本 finding 范围、未修改）：`ResolvedDomainObject.authority_version`（解析器，`context_provider.rs:2341/2466` 附近）同样读取 provider `revision`，但它属于自动上下文包（分区 2/3）数据面，受 pack 预算与分区截断约束，不经过 `enforce_result_char_limit`——保留原状并在此记录。

### 2.4 finalize_read_outcome 输出必不超预算（要求 4）

- `enforce_result_char_limit`（`context_provider.rs:1254-1330`）级联扩展为 **result 收缩/丢弃 → reason → revision → commit_sha**：逐级截断非必需长字段（截断由 `truncated=true` 披露），直至必需信封下界。必需字段信封（含边界上限内的 revision=64 / commit_sha=40）< `MIN_READ_RESULT_MAX_CHARS` ≤ 生效预算（`min_result_budget_envelope_preserves_mandatory_v8_fields` 断言）——**级联必然收敛，本函数返回后序列化 Outcome 必然不超过生效预算**；不存在「静默超限」返回路径。
- **不规避（要求 7）：** 未扩大任何预算、未改变预算定义（口径仍为序列化 JSON 的 Unicode scalar 数）。

### 2.5 语义不变（要求 5）

- 既有授权、404、rejected、unavailable 状态语义零改动：本轮 diff 仅触及 kb read 的 revision 规范化与 finalizer 级联，状态机与授权路径未触碰；V8 必需字段不删除（revision 截断 ≠ 删除，且以 `truncated` 披露）。

---

## 3. 新增回归测试与执行结果

| # | 测试（`ctx_tests`） | 覆盖 | 关键断言 | 结果 |
|---|---|---|---|---|
| R-1 | `oversized_provider_revision_is_normalized_and_disclosed`（真实 PostgreSQL） | 4,000 字符 ASCII revision | `status="ok"` 且 `truncated=true`（明确截断披露）；revision 规范化到 `MAX_REVISION_CHARS`（64 字符）且保留前缀；最终序列化 ≤ 3,000；Manifest 不含超长原文、含 `observed_at`；V8 必需字段（kind/op/authorization.predicate/observed_at）完整；**正常 revision（`rev-7c9f2a`）完整保留且不误标 `truncated`** | ✅ PASS |
| R-2 | `oversized_unicode_revision_truncates_on_char_boundaries`（真实 PostgreSQL） | 4,000 个多字节字符 revision（𠮷 4B ×1,000 + 修 3B ×3,000） | 按字符截断到 64（非字节）；无 U+FFFD 损坏字符；截断落在完整字符边界（前缀为完整 Unicode scalar）；默认预算与最小有效预算（512）两档下最终序列化均不超预算；Manifest 无超长原文 | ✅ PASS |

**夹具扩展：** `StubPort` 新增 `kb_revision` 字段与 `with_kb_revision` 构造器，`kb_get` 仅在设置时向响应体注入 `revision`（既有测试行为不变）。

**执行结果（本机 `aipm-dev-postgres` @ `127.0.0.1:16433`，全部真实执行）：**
- `goal_chat_context_provider`：**33 passed / 0 failed**（31 + 新增 2）。
- 其余 7 个 goal_chat 二进制：**86 passed / 0 failed**（合计 **119 / 119**）。
- `cargo check --workspace --all-targets`：通过（改动文件无 warning）。
- `cargo clippy --workspace --all-targets --locked`：无 error。
- `rustfmt --edition 2021 --check --config skip_children=true,reorder_modules=false`（改动 2 文件）：通过。

---

## 4. 修改文件与 diff 统计（`aa70d5560..70d8ac5d7`）

| 文件 | +/− |
|---|---|
| `crates/pm-application/src/goal_chat/context_provider.rs` | +64 / −24 |
| `crates/pm-application/tests/goal_chat_context_provider.rs` | +211 / −8 |
| **合计（2 文件）** | **+275 / −32** |

生产代码改动：新增 `MAX_REVISION_CHARS` 常量、kb read revision 边界规范化、finalizer 级联扩展（reason → revision → commit_sha）及文档注释更新。未改动 orchestration / execution / 授权路径 / 迁移 / 契约文档。

---

## 5. 精确 HEAD CI

- **Run:** [`CI Tiered #53267209458`](https://github.com/Idevance/ai-pm/actions/runs/53267209458)，触发方式 `workflow_dispatch`（与前两轮相同），ref `fix/dev-task-176-187-independent-review-remediation`，head SHA `70d8ac5d7a026acf658d8cd7e453d6930f0ae996`。
- **结论:** completed / **success**（Tier 2：public-registry-build 含 workspace Clippy 与 changed-file 格式检查、Linux workspace doctests、windows-mirror-lock、linux-test-archive、Linux full tests 4 shards 全绿；3 个 affected-closure job 按工作流分流 skipped——skipped ≠ passed，也非失败）。
- 未以旧 HEAD（`aa70d5560` / `b38053d6c`）的 CI 结果替代本 HEAD 验证。

---

## 6. 状态与后续

- **当前状态：`READY FOR FOURTH INDEPENDENT REVIEW`。**
- 修复分支 `fix/dev-task-176-187-independent-review-remediation` @ `70d8ac5d7a026acf658d8cd7e453d6930f0ae996` 已推送 origin；未创建/合并 PR、未修改 `master`、未部署。
- 第四轮独立审查建议对象 = `aa70d5560..70d8ac5d7` 单提交 diff，并复核本报告 §2 的映射与 §3 的测试证据；Owner 接受仍为最终门禁。
- P2-05 补充注入测试缺口、P3-02 / P3-03、`authority_version` pack 侧观察项保持独立跟踪，不随本轮关闭。
