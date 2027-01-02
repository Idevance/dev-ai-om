# DEV-TASK-176 × DEV-TASK-187 — 独立审查修复报告（`b38053d6c`）

- **Status: `READY FOR SECOND INDEPENDENT REVIEW`**（等待第二轮独立审查；不得视为 `APPROVED` 或 `MERGE READY`；未合并、未推送 `master`、未部署）
- **Date:** 2027-01-02
- **Review record (authority for findings):** `result/DEV-TASK-176/INDEPENDENT-REVIEW-RECORD-4c5ef123a.md`（dev-ai-om PR #81，分支 `review/dev-task-176-187-independent-review-4c5ef123a`）—— 审查对象 `4c5ef123a2051950b898d8b8bd7299c85c412c08`，结论 **`REQUEST CHANGES`**
- **Implementation repository:** `Idevance/ai-pm`（远程 `origin`）
- **Remediation branch:** `fix/dev-task-176-187-independent-review-remediation`
- **Base (exact):** `4c5ef123a2051950b898d8b8bd7299c85c412c08`
- **Exact remediation HEAD:** `b38053d6c34e3240002de18ed7c030709bb5da91`（单一修复提交 `fix(goal-chat): remediate DEV-TASK-176x187 independent review findings`）
- **Scope discipline:** 仅修改解决 findings 所需的生产代码与测试（4 文件，+1556/−128）；未改 176 基线、未改契约/设计、未改迁移/schema、未重构授权系统；未合并任何 PR、未推 `master`、未部署、未连接生产/Alpha 数据库、未执行生产数据操作。

---

## 1. 结论先行

| 项 | 结果 |
|---|---|
| P1-01 + P2-01…P2-06 | ✅ 已修复（生产代码）且每项有对应回归测试 |
| P3-01 | ✅ 已修复（测试改为结构体更新初始化；`field_reassign_with_default` 警告消除） |
| P3-02（间歇 workspace race） | 🟡 本轮未重现；保留为未分类 flake 观察，**未宣称已解决**；未改相关代码 |
| P3-03（分区输出顺序 1→2→3→5→6→4→7） | ✅ 已确认非缺陷：设计候选 §5 明确规定分区顺序固定为 `1→2→3→5→6→4→7`（亦为截断优先级），实现与设计一致，未改代码/设计 |
| 本地测试（8 个 goal_chat 二进制） | ✅ **111 passed / 0 failed**（`goal_chat_context_provider` 25、`goal_chat_member_team` 22、`goal_chat_cognition_refresh` 20、`goal_chat_domain_context` 14、`goal_chat_execution` 12、`goal_chat_v04_workspace_race` 10、`goal_chat_v04_subject_idempotency` 7、`goal_chat_v04_migration` 1） |
| `cargo check --workspace --all-targets` | ✅ 通过（仅基线既有 warning） |
| Clippy（`-p pm-application --all-targets`） | ✅ 无 error；改动文件无新增 warning（P3-01 警告已消除；其余为基线既有） |
| rustfmt（改动 4 文件） | ✅ `rustfmt --edition 2021 --check` 通过（仓库全量 `cargo fmt --all --check` 存在基线漂移，见 §5.4） |
| 精确修复 HEAD 的 CI | ✅ `CI Tiered` run **`53259691726`**（`workflow_dispatch`, ref `fix/dev-task-176-187-independent-review-remediation`, head `b38053d6c34e3240002de18ed7c030709bb5da91`, 2027-01-02T06:23:05Z → 06:35:24Z）**completed / success**；Tier 2 全绿，3 个 affected-closure job 按工作流分流 skipped（skipped ≠ passed，也非失败） |
| 当前状态标记 | **`READY FOR SECOND INDEPENDENT REVIEW`**（不自标 `APPROVED` / `MERGE READY`） |

**是否具备第二轮独立审查条件：是。** 独立审查记录 §6 的修复类条件均已在精确 HEAD `b38053d6c` 上落实：P1-01 修复 + PostgreSQL 回归、P2-01…P2-06 修复 + 聚焦测试、8 个 goal_chat 测试二进制 + 相关 Clippy/rustfmt 重跑、在该精确 HEAD 触发 CI 并成功、race 观察保留并如实记录、187/176 状态文档与 PR #98 历史描述已同步（dev-ai-om PR #80 追加提交与本报告，PR #98 正文追加更正说明）。第二轮独立审查与 Owner 接受仍必须由独立方/ Owner 完成；本报告不构成通过结论。

---

## 2. 逐项 finding 修复说明与追踪（Finding → 代码 → 测试）

> 路径相对 `Idevance/ai-pm` 仓库；行号为 `b38053d6c` 上的位置。测试文件：`crates/pm-application/tests/goal_chat_context_provider.rs`（下称 `ctx_tests`）与 `crates/pm-application/tests/goal_chat_member_team.rs`（下称 `mt_tests`）。

### P1-01 — Product `work_items` 可暴露软删除 Project 的 Requirement

- **根因（审查确认）：** `AuthorizedScope::resolve` 已 JOIN `core.project` 排除 `status = 'deleted'` 的 Project，但 `list_open_work_items` 的 Product 分支只按 `product_project_link.withdrawn_at IS NULL` 查 Requirement，未限定授权集合。
- **修复：** `crates/pm-application/src/goal_chat/context_provider.rs:865-882` —— Product 分支 Requirement 查询改为 `WHERE r.tenant_id = $1 AND r.lifecycle_status = 'active' AND r.project_id = ANY($2)`，绑定 `&scope.project_ids`（即 `AuthorizedScope` 产出的有效且未软删关联 Project 全集）。
- **测试（真实 PostgreSQL）：** `ctx_tests::soft_deleted_project_requirement_not_returned_in_product_work_items`
  - 构造：active Product、两个有效关联 Project（A 经 `product_fixture`，B 经 `bootstrap_project` + `product_project_link`）、各 1 条 active Requirement；`UPDATE core.project SET status = 'deleted'` 软删 A 而**不**撤回 link（断言 `withdrawn_at IS NULL` 计数 = 1）；断言 scope 不含 A、含 B；执行 Product-scoped `work_items` 读取。
  - 断言：B 的 Requirement 仍在返回列表；A 的 Requirement 不出现。

### P2-01 — member-team plan 第二轮 `context_reads` 被静默忽略且缺 `read_round_exhausted` 标记

- **修复：** `crates/pm-application/src/goal_chat/orchestration.rs:1333-1352`、`1424-1428` —— 在 plan manifest 落账前计算 `member_second_round_reads = member_read_round_done && matches!(outcome, Ok(pair) if !pair.0.context_reads.is_empty())`；plan manifest `extra` 新增 `read_round_exhausted`；当第二轮出现读取请求时，在 `break pair` 之前不再执行读取、不再追加模型调用（首轮读取结果 `context_read_results` 保留在第二次 plan manifest，不被覆盖）。
- **测试（真实 PostgreSQL）：** `mt_tests::member_team_second_plan_round_read_requests_are_rejected_and_marked`
  - 构造：两次 plan 响应均携带 1 条 `kb_doc` 读取；lead 第 3 次响应为 synthesis 回复；provider 计数桩 `CountingReadPort`。
  - 断言：provider 调用数 = **1**（第二轮未执行）；lead 调用数 = **3**（2 次 plan + 1 次 synthesis）；两行 plan manifest 的 `extra.read_round_exhausted` 依次为 `false` / `true`；第二次 plan manifest 的 `extra.context_read_results` 非空且首条 `status = ok`；第二轮 plan 仍被接受为分派依据（`accepted = true`）。

### P2-02 — `code_read.max_bytes` 被接受但不生效

- **修复：** `context_provider.rs:1978-2002`、`2106-2116` ——
  - `max_bytes = Some(0)` 或 `> HARD_CODE_MAX_FILE_BYTES (64KB)` → `rejected` / `invalid_max_bytes`（不静默忽略）。
  - 生效上限 `max_file_bytes = min(请求值, config.effective_code_max_file_bytes())`；`None` 时取配置生效上限（默认且硬上限 64KB）。
  - 文件大小判定改用生效上限，`too_large` 原因码为 `file_exceeds_{max_file_bytes}_bytes`。
- **测试（真实 PostgreSQL + 本地真实 git 仓库 + bare clone 缓存）：** `ctx_tests::code_read_max_bytes_is_enforced_and_bounded_by_hard_limit`
  - 覆盖：omit（100B 文件完整返回）；`Some(0)` → rejected `invalid_max_bytes`；`Some(65537)`（>64KB）→ rejected `invalid_max_bytes`；`Some(50)` 对 100B → `too_large` / `file_exceeds_50_bytes`；`Some(65536)`（等于 64KB）为合法值且小文件 ok；`Some(65536)` 对 65,536B 文件 ok（截断到单结果预算）；`Some(65536)` 对 65,546B → `file_exceeds_65536_bytes`；`Some(1000)` 对 65,546B → `file_exceeds_1000_bytes`；配置收紧到 50 后请求 1000 → 生效 50（`file_exceeds_50_bytes`）；配置 10,000,000 被夹回 64KB（`file_exceeds_65536_bytes`）。

### P2-03 — 单条 3,000 字符上限仅 `code_read` 生效；整轮预算未计 header/分隔符/截断标记

- **修复：**
  - `context_provider.rs:1121-1211`：`execute_one` 统一收尾调用 `enforce_result_char_limit(&mut outcome, config.effective_read_result_max_chars())`（对全部 kind 生效）；口径为该条 `ReadOutcome` 的序列化 JSON 字符数 = `render_read_results` 逐行输出的文本。超限时把 `result` 换成原结果 JSON 文本前缀 + `…`（仍为合法 JSON 字符串），置 `truncated = true`，保留 `kind` / `authorization` / `revision` / `commit_sha` / `observed_at` 等 V8 必需字段（并保留原有 `truncated` 语义：未超限结果原样结构化返回）。
  - `context_provider.rs:2168-2208`：`render_read_results` 重写，预算 = `effective_read_round_max_chars()`，按最终渲染文本计：untrusted-data 头、每条 payload、每次换行分隔符、以及预算不足时的截断标记 `{"index": N, "status": "truncated_round_budget"}` 全部计入；头本身超预算时截到预算内并保留语义前缀；标记放不下时不写标记但绝不越界；第二条 payload 不半截注入。
- **测试：**
  - `ctx_tests::large_cognition_results_are_truncated_to_single_result_char_limit`（真实 PostgreSQL）：KB 中等结果（未超限）不截断且保留结构化对象；KB / PC / ProjC 超限结果均 `status = ok`、`truncated = true`、序列化长度 ≤ 3,000、`result` 为保留原结果前缀的字符串预览。
  - `ctx_tests::render_read_results_budget_includes_header_separators_and_truncation_marker`（单元）：精确边界（预算 = 头 + `\n` + 第一条 payload，总长恰等于预算且完整注入）；紧预算（放不下第二条也放不下标记 → 不越界、不出现第二条、无半截 payload）；标记边界（预算 = 头 + 第一条 + `\n` + 标记 → 追加显式标记且总长恰等于预算）；极小预算 20（头截到 20 字符、以 `…` 结尾、无 payload）。
  - 既有 `second_round_read_requests_are_rejected_read_round_exhausted`、`read_results_are_wrapped_as_untrusted_data` 保持通过。

### P2-04 — 环境配置可突破协议硬上限；`since` 用 `num_days()` 截断小数天

- **修复：** `context_provider.rs:42-49`、`88-162`、`1043-1046`、`1856-1867`
  - 新增协议硬上限常量：`HARD_PACK_MAX_CHARS = 8_000`、`HARD_READ_RESULT_MAX_CHARS = 3_000`、`HARD_READ_ROUND_MAX_CHARS = 8_000`、`HARD_MAX_READ_REQUESTS = 3`、`HARD_MAX_SINCE_DAYS = 90`、`HARD_CODE_MAX_FILE_BYTES = 64 * 1024`；`Default` 引用常量。
  - `clamp_to_hard_ceilings()` 规范化全部字段（下界：字符/请求/字节类 ≥1，天数 ≥0）；`from_env()` 末尾夹取（环境变量只能收紧不能放宽）。
  - `effective_*()` 系列在**每个使用点**夹取：`parse_context_reads`、`assemble_context_pack`、`render_read_results`、`execute_one` 的单结果上限、`execute_code_read`、`execute_work_items` 的 since 窗口，防止调用方直接赋值绕过。
  - `since` 改为 `Utc::now().signed_duration_since(ts) > chrono::Duration::days(config.effective_max_since_days())`（不再用整数 `num_days()`）。
- **测试：**
  - `ctx_tests::provider_config_effective_values_are_clamped_to_protocol_hard_ceilings`（单元）：超限配置的 `effective_*` 与 `clamp_to_hard_ceilings()` 均等于硬上限；低于硬上限的收紧值被保留；0 值收敛到协议下界（`max_since_days` = 0）。
  - `ctx_tests::from_env_cannot_raise_protocol_hard_ceilings`（单元）：阶段 1 环境变量设为 999/1,000,000 → `from_env()` 全部夹回硬上限；阶段 2 环境变量收紧（2000/1200/3000/2/30/4096）→ 生效值与环境值一致。
  - `ctx_tests::since_window_uses_exact_duration_and_hard_ceiling`（真实 PostgreSQL）：89 天 23 小时 55 分 → `ok`；90 天 + 5 小时（旧 `num_days()` 会判 90 放行）→ `rejected` / `since_window_exceeded`；配置 `max_since_days = 365` 被夹到 90 → 120 天前 `rejected`。
  - 既有 `context_read_request_limit_cannot_exceed_three_even_when_configured_higher` 保持通过并顺手修 P3-01。

### P2-05 — `work_items` 数据库错误被 `unwrap_or_default()` 伪装成成功空列表

- **修复：** `context_provider.rs:1872-1885` —— `list_open_work_items` 返回 `Err` 时显式 `unavailable_outcome(index, req, "work_items_query_failed")`（`status = unavailable`，`result = None`）；同类加固：`execute_product_context`（`core.product` / link 查询失败 → `unavailable` / `product_context_query_failed`，`1727-1768`）与 `execute_project_context`（`1792-1817` → `project_context_query_failed`）不再 `unwrap_or(None)` / `unwrap_or_default()` 伪装。
- **测试（真实 PostgreSQL）：** `ctx_tests::work_items_query_failure_is_unavailable_and_does_not_block_later_requests`
  - 对照：无工作项时 `work_items` 为 `ok` + 空 `items`；
  - 故障注入：`ALTER TABLE delivery.requirement RENAME TO requirement_query_failure` 使查询失败；同轮第一条 `work_items` → `unavailable` / `work_items_query_failed` / `result = None`；同轮第二条 `kb_doc` 仍 `ok` 且返回内容（V9：单请求失败不阻断后续请求）。

### P2-06 — 低 pack 预算可删除必须保留的 Scope 头

- **修复：** `context_provider.rs:609-695` —— pack 截断重写：
  - 预算口径 = 最终 `join("\n")` 文本字符数（含所有分区与分隔符、截断披露）。
  - `DROP_ORDER = [cognition_digest, work_items, activated_objects, project_list, product_summary]`，**不包含** `scope_header` 与 `availability`（强制分区永不进入丢弃候选）；原有对 `scope_header` 的尾部截断逻辑删除。
  - 强制分区（Scope 头 + 可用性披露 + 截断披露）本身超配置预算时，将有效预算向上规范化到强制分区实际所需（最多 8 轮稳定化），绝不生成缺 Scope 头的包；manifest 记录 `budget: {configured, effective, normalized}`。
- **测试：**
  - `ctx_tests::low_pack_budget_never_drops_scope_header`（真实 PostgreSQL）：默认预算 `normalized = false`；`pack_max_chars = 200` 时断言完整保留 `【上下文包】` 标题、`- GoalChat: <id>`、`OwnerScope: product`、`授权依据: product_member_plus_product_project_link`、`- 授权 Project: 1 项`、`- 可用性：` 与 kb/pc/projc 可用行、`截断披露`；工作项（低优先级）被丢弃；`truncated` 列出全部 5 个可选分区且不含 `scope_header` / `availability`；`budget.configured = 200`、`budget.effective > 200`、`budget.normalized = true`；文本长度 ≤ effective 且等于 manifest `chars`。
  - `ctx_tests::pack_truncates_and_discloses_over_budget`（真实 PostgreSQL，按新语义更新）：先以极小预算测量强制分区所需长度，再用 `forced_len + 10` 预算验证可选分区被丢弃、披露存在、文本不超预算、`normalized = false`。

### P3-01 — Clippy `field_reassign_with_default`

- **修复：** `ctx_tests:context_read_request_limit_cannot_exceed_three_even_when_configured_higher` 改为 `ContextProviderConfig { max_read_requests: 10, ..Default::default() }`。Clippy 复核该警告已消失。

### P3-02 — 间歇性 workspace-race 失败（未重现，保留观察）

- **处置：** 本轮顺序运行 8 个 goal_chat 测试二进制（含 `goal_chat_v04_workspace_race` 10/10）全部通过，未重现该失败；未修改该测试或其涉及的代码。按审查要求保留为未分类 flake/race 观察，**不宣称已解决**；若再次出现，须保存完整失败输出（实际错误值）与 PostgreSQL/session 证据后再定位。

### P3-03 — pack 分区输出顺序 1→2→3→5→6→4→7 与设计编号顺序不一致

- **处置：** 已核对设计依据，**非缺陷，无需改动**。`docs/设计/HCI-01-Goal-chat-上下文供给与受控只读-设计候选-V0.1.md` §5 第 164 行明确：「分区顺序固定，超出字符上限时按优先级（1→2→3→5→6→4→7 的截断顺序需实现时记录截断项）截断并在分区 7 披露。」实现中 `assemble_context_pack` 的输出顺序与 `DROP_ORDER` 均为 `1→2→3→5→6→4→7`（`context_provider.rs:611-629`），与设计一致；`cognition_digest`（分区 4）排在分区 6 之后是有意安排。若日后要将分区 4 调回分区 5 之前，属于设计变更，另行处理。

---

## 3. 修改文件与 diff 统计（`4c5ef123a..b38053d6c`）

| 文件 | + | − | 变更内容 |
|---|---:|---:|---|
| `crates/pm-application/src/goal_chat/context_provider.rs` | 308 | 118 | P1-01、P2-02、P2-03、P2-04、P2-05、P2-06 |
| `crates/pm-application/src/goal_chat/orchestration.rs` | 10 | 0 | P2-01 |
| `crates/pm-application/tests/goal_chat_context_provider.rs` | 1126 | 10 | P1-01、P2-02…P2-06 回归测试 + P3-01 修复 + 既有截断测试按新语义更新 |
| `crates/pm-application/tests/goal_chat_member_team.rs` | 112 | 0 | P2-01 回归测试 |
| **合计（4 文件）** | **1556** | **128** | |

未修改：`migrations/`、`177` 基线文件、契约/设计文档、任何 CI workflow、任何其它 crate。

---

## 4. 本地验证（精确 HEAD `b38053d6c`，worktree `D:/projects/ai-pm-remediation`）

### 4.1 8 个 goal_chat 测试二进制（`DATABASE_URL=postgres://aipm:aipm@127.0.0.1:16433/aipm`，真实 PostgreSQL，逐个目标顺序运行）

| 测试二进制 | 结果 | 通过数 | 备注 |
|---|---|---:|---|
| `goal_chat_context_provider` | ✅ ok | **25** | 16 既有 + 9 新增（P1-01、P2-02、P2-03×2、P2-04×3、P2-05、P2-06） |
| `goal_chat_member_team` | ✅ ok | **22** | 21 既有 + 1 新增（P2-01） |
| `goal_chat_cognition_refresh` | ✅ ok | 20 | — |
| `goal_chat_domain_context` | ✅ ok | 14 | — |
| `goal_chat_execution` | ✅ ok | 12 | — |
| `goal_chat_v04_workspace_race` | ✅ ok | 10 | P3-02 观察项本轮未重现 |
| `goal_chat_v04_subject_idempotency` | ✅ ok | 7 | — |
| `goal_chat_v04_migration` | ✅ ok | 1 | — |
| **合计** | ✅ **111 passed / 0 failed** | **111** | 较基线 101 新增 10 项 |

### 4.2 编译与静态检查

| 命令 | 结果 |
|---|---|
| `cargo check --workspace --all-targets` | ✅ 通过（exit 0；仅基线既有 warning） |
| `cargo clippy -p pm-application --all-targets` | ✅ 无 error；`pm-application` lib / test 目标仅剩基线既有 warning：`orchestration.rs:1251`（`manual implementation of ok`）、`:1368` / `:1430`（`value assigned to member_read_round_manifest is never read`，在本次改动前即存在）、`:1375`（`expect on ctx after is_some`，既有代码）、`tests/common/goal_chat_v04.rs` 未使用导入等。改动 4 文件无新增 warning；P3-01 的 `field_reassign_with_default` 已消除 |
| `rustfmt --edition 2021 --check`（改动 4 文件） | ✅ 通过 |
| 测试库泄漏 | ✅ `_sqlx_test_%` 计数 0（补验：通过本机 Docker 容器 `aipm-dev-postgres` 执行 `psql -U aipm -d aipm -Atc "SELECT count(*) FROM pg_database WHERE datname LIKE '_sqlx_test_%'"`，顺序跑 111 项后与并发跑 111 项后各查一次，均为 0） |
| 并发 8 二进制 | ✅ 补验并发场景：8 个 `cargo test --test <goal_chat 二进制>` 同时启动运行，8 个进程均 exit 0，合计 **111 passed / 0 failed**；其中 `goal_chat_v04_workspace_race` 10/10，P3-02 观察项仍未重现（各二进制日志归档于 `.workbuddy/tmp/remediation-concurrent/`） |

### 4.3 Clippy 日志归档

- 完整日志：`.workbuddy/tmp/clippy-remediation.log`、`.workbuddy/tmp/clippy-remediation2.log`（本机工作区临时目录，非仓库产物）。

---

## 5. 精确修复 HEAD 的 CI（不得由旧 HEAD CI 替代）

| 字段 | 值 |
|---|---|
| Workflow | `CI Tiered`（id `449407882`） |
| 触发方式 | `workflow_dispatch`（PR 不针对 `master`，自动触发不适用） |
| Ref | `fix/dev-task-176-187-independent-review-remediation` |
| Head SHA | **`b38053d6c34e3240002de18ed7c030709bb5da91`**（与本地修复 HEAD 一致） |
| Run ID / URL | `53259691726` — https://github.com/Idevance/ai-pm/actions/runs/53259691726 |
| 时间 | 2027-01-02T06:23:05Z → 06:35:24Z |
| 结论 | **completed / success** |

| Job | 结论 |
|---|---|
| Change impact triage | ✅ success |
| Full CI (tier 2) / public-registry-build（含 workspace build、workspace Clippy、changed-files Rust formatting 等） | ✅ success |
| Full CI (tier 2) / Linux workspace doctests | ✅ success |
| Full CI (tier 2) / windows-mirror-lock | ✅ success |
| Full CI (tier 2) / linux-test-archive | ✅ success |
| Full CI (tier 2) / Linux full tests (shard 1/4) | ✅ success |
| Full CI (tier 2) / Linux full tests (shard 2/4) | ✅ success |
| Full CI (tier 2) / Linux full tests (shard 3/4) | ✅ success |
| Full CI (tier 2) / Linux full tests (shard 4/4) | ✅ success |
| Windows checks (affected closure) | ⏭️ skipped（Tier 2 分流） |
| Rust tests (affected closure) | ⏭️ skipped（Tier 2 分流） |
| Rust quick checks (affected closure) | ⏭️ skipped（Tier 2 分流） |

> 说明：skipped 的行是工作流按变更分级选择不运行，不等于通过，也不是失败。CI 运行在精确修复 HEAD `b38053d6c` 上，而非基线 `4c5ef123a` 的旧 run `53251068782`。

---

## 6. 未解决风险、限制与保留事项

1. **P3-02 间歇性 workspace-race 失败：** 本轮顺序运行与并发运行（8 二进制同起）均未重现（`goal_chat_v04_workspace_race` 10/10 两次）；保持未分类观察，未宣称修复；复现时须保存完整失败输出与 DB/session 证据。
2. **P3-03 分区输出顺序：** 已由设计候选 §5（第 164 行）确认为 `1→2→3→5→6→4→7`，实现与设计一致，非缺陷；未改代码/契约/设计文字。
3. **单条结果上限的极端低配置：** `read_result_max_chars` 可被收紧到 1 字符（硬上限 3,000）；当配置值低于 V8 必需字段（`index/kind/op/status/authorization/observed_at` 等）的最小 JSON 信封长度时，`enforce_result_char_limit` 会保留必需字段并丢弃 `result`，此时单条序列化长度可能仍高于该极端配置值——这是"保留 V8 必需字段"优先于误配预算的取舍；默认与常规收紧值（≥数百字符）下不会触发。
4. **`product_context` / `project_context` 错误映射：** P2-05 同类加固已改代码（`product_context_query_failed` / `project_context_query_failed`），但未分别构造故障注入测试（共享 `core.project` / `core.product` 表被重命名会先破坏重新授权路径，无法隔离注入）；`work_items_query_failed` 有专门的真实 PostgreSQL 测试。
5. **TOCTOU 单请求边界：** 逐请求重新授权与随后 provider HTTP/git/SQL 读取之间仍存在 READ COMMITTED 毫秒级窗口（交付报告 §8.5 已有披露，审查确认不要求加锁改造）；本次未改变该边界。
6. **176 侧遗留：** Timeline runtime ACL / AC-176-02 缺口（176 契约 §13 / §18.5）与基线 rustfmt 漂移（`cut_dispatch.rs` / `projc_read_client.rs`，R-4=B）不在本次 4 文件修复范围内，仍开放。
7. **入 `master` 路径未执行：** 未合并任何分支、未推 `master`、未部署。按审查建议，后续应由 Owner 接受后从当前 `master` 切新分支移植 187 变更集并解 4 文件冲突（`apps/pm-api/src/pm_goal_chat.rs`、`apps/pm-api/tests/pm_goal_chat.rs`、`goal_chat/discussion.rs`、`goal_chat/orchestration.rs`），而非直接合并 176 分支。
8. **PR #98 历史正文 / 状态文档：** 已同步（见 §7）；PR #98 本身已合并，正文以追加更正说明的方式修正历史计数与 CI 引用。

---

## 7. 文档与 PR 状态同步（dev-ai-om PR #80 追加提交）

- 新增本报告：`result/DEV-TASK-176/INDEPENDENT-REVIEW-REMEDIATION-b38053d6c.md`。
- 更新 `docs/开发/任务/DEV-TASK-187-HCI-01-Goal-chat-上下文供给层Context-Provider实现.md`：Status 行与 §8 状态日志追加独立审查 `REQUEST CHANGES` 与修复 `b38053d6c`（`READY FOR SECOND INDEPENDENT REVIEW`）。
- 更新 `docs/开发/任务/DEV-TASK-187-Goal-chat-上下文供给层Context-Provider交付报告.md`：Status 行；新增 §9.4 独立审查结论与修复摘要。
- 更新 `docs/开发/任务/DEV-TASK-176-HCI-01-V0.4-Goal-chat-Backend实现.md`：Status 行与 §19 追加审查/修复状态与报告链接。
- 更新 `result/DEV-TASK-176/README.md`：Status 行与「Merged state and 176/187 integration」小节追加审查/修复状态。
- `Idevance/ai-pm` PR #98 正文追加 post-merge 更正说明：合并提交 `4c5ef123a`、独立审查结论、修复分支/HEAD `b38053d6c` 与状态 `READY FOR SECOND INDEPENDENT REVIEW`（不改写历史正文，只追加说明）。

---

## 8. 治理边界声明

- 本次仅提交并推送 ai-pm 分支 `fix/dev-task-176-187-independent-review-remediation`（HEAD `b38053d6c34e3240002de18ed7c030709bb5da91`）与 dev-ai-om 文档（PR #80 追加提交）；未合并 PR、未推送 `master`、未部署、未连接生产/Alpha 数据库。
- P1-01 与 P2-01…P2-06 均有对应生产代码修复与回归测试；P3-01 已修复；P3-02 保留未分类观察；P3-03 已对照设计确认非缺陷（设计 §5 规定顺序即 1→2→3→5→6→4→7）。
- 状态：**`READY FOR SECOND INDEPENDENT REVIEW`**。本报告不是 `APPROVED`，也不是 `MERGE READY`。完成后停止，等待 Owner 决定下一步（第二轮独立审查 / 进 `master` 的移植路径）。
