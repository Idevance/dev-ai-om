# DEV-TASK-187 — 交付报告：Goal-chat 上下文供给层（Context Provider）实现

- Task ID: `DEV-TASK-187`
- Status: **已实现并合并入 DEV-TASK-176 基线分支 `4c5ef123a`；独立审查 `REQUEST CHANGES` 的 P1-01 / P2-01…P2-06 / P3-01 已修复于 `b38053d6c`；第二轮独立审查（dev-ai-om PR #82）关闭上述全部 finding、唯一开放 P2-03 已修复于 `aa70d5560`；第三轮审查发现的残留边缘（provider 回传 `revision` 无长度上限）已修复于 `70d8ac5d7`（`READY FOR FOURTH INDEPENDENT REVIEW`，等待第四轮独立审查后进入 master）**（未进 main、未部署；实现完成不视为审查通过）
- Implementation repo: `Idevance/ai-pm`（推送远程 `origin`；`github` 别名误指 `Idevance/infra.git`，属配置问题而非正确远程，见 §7 纠偏）
- Implementation branch: `feat/dev-task-187-context-provider` @ `809eba223`（PR #98 合并前 head；合并提交 `4c5ef123a`）
- Implementation PR: https://github.com/Idevance/ai-pm/pull/98（base `feat/dev-task-176-v04-greenfield-20261229`，**已合并** 2027-01-02T04:01:11Z，merge commit `4c5ef123a`）
- 基线 SHA（Step 0 钉定）: `f4151997fe7cb7cfaf2ded744d990b30f5473b90`
  （`origin/feat/dev-task-176-v04-greenfield-20261229`，Owner 裁定 D1=B / D2=A / D3=B）
- 设计基线: `HCI-01-CONTEXT-PROVIDER-001`（设计候选 V0.1）+ `DEV-决策-037` + `IVP-{PC,PROJC,KB}-SERVICE-001` 0.1.1 / KB 0.1.2 E-1
- Last Updated: 2027-01-02

## 1. 结论先行

Goal-chat 已具备服务端确定性自动上下文包、受控只读轮、Context Manifest 与 kb/pc/projc 真实读面接通；**不再使用恒 `unavailable` 的 alpha 占位 resolver**。2027-01-02 独立审查发现的 P1 授权时效问题已修复：受控只读轮改为**逐请求重新授权**（不再复用整轮开始的 `AuthorizedScope`），并新增同一轮中途撤销的回归测试。`goal_chat_context_provider` 16 项 + 其余 7 个 goal_chat 测试二进制 85 项，合计 101 项本地测试通过（集成基线 `4c5ef123a` 实测）；GitHub Actions CI 尚待验证；`cargo check --workspace --all-targets` 与相关 clippy 通过。**当前状态：已并入 176 基线分支；第三轮审查发现的 P2-03 残留边缘（provider `revision` 无上限）已修复于 `70d8ac5d7`，等待第四轮独立审查后进入 master**（实现完成不视为审查通过；见 §9.6）。

## 2. 修改文件清单（ai-pm，11 文件）

| 文件 | 变更 |
|---|---|
| `crates/pm-application/src/goal_chat/context_provider.rs` | **新增**：授权 scope（Product 成员 + tenant + normal + 有效关联）、7 分区自动包（≤8,000 字符 + 截断披露）、`context_reads` 解析与 V1–V12 执行、7 类 kind（含 `code_read`）、Manifest 与不可信数据渲染、`CognitionReadPort` 端口、工作项查询 |
| `crates/pm-infrastructure/src/goal_chat_context_port.rs` | **新增**：`HttpCognitionReadPort` + `http_context_runtime()`，复用既有 `kb/pc/projc_read_client`，统一错误码映射与 fail-closed |
| `crates/pm-infrastructure/src/lib.rs` | 注册 `pub mod goal_chat_context_port` |
| `crates/pm-application/src/goal_chat/domain_object.rs` | `ResolverRegistry::with_port` / `with_marker` 替换恒 `unavailable` 的 `alpha_default` |
| `crates/pm-application/src/goal_chat/orchestration.rs` | envelope 解析 `context_reads`；④b 受控只读轮（与 discovery 合并 follow-up，≤1 轮）；第二轮 `read_round_exhausted`；Manifest 顶层展开 `context_read_results`；member_team plan 段受控读取；系统/计划提示补充只读契约 |
| `crates/pm-application/src/goal_chat/member.rs` | `PlanWire` 新增 `context_reads` |
| `crates/pm-application/src/goal_chat/mod.rs` | 注册 `pub mod context_provider` |
| `apps/pm-api/src/pm_goal_chat.rs` | 解析器注册表改由 HTTP 读端口装配 |
| `apps/ai-pm-worker/src/main.rs` | worker 装配 `ContextRuntime`，注入 `run_execution_with_context` / `run_member_execution` |
| `crates/pm-application/tests/goal_chat_context_provider.rs` | **新增**：16 项 AC 自动化测试（桩端口 + 真实 Postgres/授权/校验/预算/披露路径；含 P1 同轮中途撤销回归与 V1 硬上限单测 `context_read_request_limit_cannot_exceed_three_even_when_configured_higher`） |
| `crates/pm-application/tests/goal_chat_member_team.rs` | `run_member_execution` 调用补 `ctx` 参数（`None` / `Some(&ctx)`）；新增 AC-08 独立用例 `member_and_synthesis_read_requests_are_ignored_even_when_provider_enabled` |

## 3. AC 逐项验收（设计候选 §8）

| AC | 结论 | 证据 |
|---|---|---|
| AC-01 Product 成员自动包可见性、非成员不可区分 | ✅ | `pack_includes_scope_product_projects_and_work_items`；非成员沿用 `load_goal_chat` → `NotFound("owner_scope_not_found")` |
| AC-02 关联 Project PC/ProjC/KB 可读、未关联不可区分 | ✅ | `unassociated_project_selector_is_indistinguishable_from_missing`（`not_found` 且无对象字段）、`pc_object_requires_product_scope`、`invalid_kind_rejected_valid_read_executed_in_same_round`（KB 读） |
| AC-03 `code_read` 精确 commit/SHA/路径/截断与不安全路径拒绝 | ✅ | `code_read_rejects_unsafe_paths_and_unauthorized_projects`；实现含 `validate_repo_path`、二进制拒绝、64KB 上限、`commit_sha` 记录 |
| AC-04 Manifest 完整、缺失显式披露 | ✅ | `single_lead_read_round_executes_and_injects_results`（`context_pack` + `context_read_results` + `authorization`）；`provider_unavailable_is_disclosed_not_fabricated` |
| AC-05 轮数 ≤1 / 请求 ≤3、`read_round_exhausted` | ✅ | `invalid_kind_rejected_valid_read_executed_in_same_round`（V1 截断 + 轮级拒绝）；`second_round_read_requests_are_rejected_read_round_exhausted` |
| AC-06 `work_items` 未关闭 Top N、`is_new` 仅 `since` | ✅ | `work_items_is_new_only_computed_when_since_provided`（缺省 `null` / 合法 `true` / >90 天 `rejected`） |
| AC-07 provider 不可用/未配置 `unavailable` 不伪造 | ✅ | `provider_unavailable_is_disclosed_not_fabricated` + `HttpCognitionReadPort` 缺配置 fail-closed |
| AC-08 member_team plan 可读、成员段/synthesis 段拒读（D8） | ✅ | `member_and_synthesis_read_requests_are_ignored_even_when_provider_enabled`（ctx 已注入、两个输出含 `context_reads`，读端口调用 0 次，Manifest `extra.context_reads_ignored=true`）；`goal_chat_member_team` 21 项全绿 |
| AC-09 注入内容不可信数据包裹、不改变授权/scope | ✅ | `read_results_are_wrapped_as_untrusted_data` + `render_read_results` 统一数据边界声明 + V5 服务端强制 scope |
| AC-10 自动包字符上限截断披露、调用预算不超 | ✅ | `pack_truncates_and_discloses_over_budget`（分区 7 显式「截断披露」且不超限） |
| AC-11 零领域写入、零工作区变更 | ✅ | `single_lead_read_round_executes_and_injects_results`（`delivery.task` 计数 0），只读路径无写操作 |
| AC-12 授权撤销后下一次读取立即拒绝 | ✅ | `revoking_link_denies_next_read`（轮间撤销）+ `revoking_link_denies_later_read_in_same_context_read_round`（同轮中途撤销，P1 新增） |

## 4. 偏离设计候选 V0.1 之处（逐项说明）

| # | 偏离 | 理由 |
|---|---|---|
| 1 | `CognitionReadPort` 定义在 `pm-application`，HTTP 适配器放 `pm-infrastructure` | 依赖方向为 `pm-infrastructure → pm-application`（端口倒置）；不引入循环依赖，且复用既有三个 read client |
| 2 | 受控只读轮与 discovery 合并为同一 follow-up（先 discovery 再 reads） | 两者均为「每 Execution ≤1 轮」，合并避免突破 12 次生命周期调用预算；不变 D8 |
| 3 | Manifest 顶层展开 `context_read_results` 为数组并保留 `round_truncated` | 避免把 `execute_context_reads` 的 manifest 对象整体嵌套进 `context_read_results` |
| 4 | 自动包分区 7 的截断披露在裁剪后追加，且分区 7 永不截断 | 确保 §5「不可静默省略」在极小预算下仍成立 |
| 5 | `code_read` 的 ref/op/path 校验先于仓库与缓存查询 | 否则（`repo_cache_not_ready`）会掩盖不安全路径的 `rejected` |
| 6 | Product scope 工作项同时覆盖 `owner_product_id` 与有效关联 Project 的 `owner_project_id` | 0079 的 Task Owner XOR 约束下，两类任务均在授权范围内（OD-4 未关闭全集） |

## 5. 验证结果（P1 修复时点 `dcad21a5c`，2027-01-02）

- 新增回归：`revoking_link_denies_later_read_in_same_context_read_round` → **1 passed**
- `cargo test -p pm-application --test goal_chat_context_provider`：**15 passed / 0 failed**（含 `revoking_link_denies_next_read`）
- 其余 7 个 goal_chat 测试二进制：**85 passed / 0 failed**（`goal_chat_cognition_refresh` 20、`goal_chat_domain_context` 14、`goal_chat_execution` 12、`goal_chat_member_team` 21、`goal_chat_v04_migration` 1、`goal_chat_v04_subject_idempotency` 7、`goal_chat_v04_workspace_race` 10）
- `cargo check --workspace --all-targets`：通过
- `cargo clippy -p pm-application --lib --test goal_chat_context_provider`：无错误；本次改动文件无新增警告（仅基线既有警告）
- `rustfmt --check --edition 2021`（改动 3 文件）：通过
- 全量 `cargo test -p pm-api -p pm-application -p pm-infrastructure -p pm-mcp -- --skip q10` 因多包 DB 竞争 >11min 未完成，按 `AGENTS.md` §6 停止；未作为通过依据

## 6. 未实现能力、风险与后续

1. **congition 真实 HTTP 联调未做**：本机无 congition 服务实例与 Service JWT；测试以桩端口验证授权/校验/预算/披露，provider 端 0.1.1 错误语义由已合并协议合同测试（PR #5）保障。上线前需配置 `KB_READ_BASE_URL` / `PC_READ_BASE_URL` / `PROJC_READ_BASE_URL` 及 Service JWT 并做真实联调。
2. **`code_read` 真实仓库缓存未端到端测试**：部署侧需预热 `repo_facts::repo_cache_dir(repository_id)` 的 bare clone，否则 fail-closed 返回 `repo_cache_not_ready`。
3. **AC-08 已闭环（2027-01-02）**：新增独立用例断言成员段/synthesis 段输出 `context_reads` 被忽略且读端口零调用，Manifest 显式记录 `context_reads_ignored=true`。
4. **stacked 基线**：本分支基于 DEV-TASK-176 的 `f4151997f`，实现 PR #98 已开（base = 176 分支）；若 176 先合并入 main，需 rebase `feat/dev-task-187-context-provider` 并调整 PR #98 base。
5. **首期非目标保持不变**：成员段/synthesis 段读取、自由 tool loop、任何写操作、KB Memory 发布、`/mcp` 27 工具扩展均未实现；OD-2 用户委托读与 OD-3 代码归属仍待裁决。

## 7. PR 与后续

- Owner 2027-01-02 授权「按照建议执行」：已开 https://github.com/Idevance/ai-pm/pull/98（base = `feat/dev-task-176-v04-greenfield-20261229`）。
- 176 合并后需 rebase 调 base；本任务不自行合并、不推 main、不部署，由 Owner 审查合并。
- 纠偏记录：实现分支曾误推至 `github` 别名（`Idevance/infra.git`），已补推至正确远程 `origin`（`Idevance/ai-pm.git`）并删除 `infra.git` 上残留同名分支（2027-01-02 P2）。
- **P1 修复后状态（2027-01-02）**：`feat/dev-task-187-context-provider` @ `dcad21a5c` 已推送，PR #98 等待独立复审；不自行合并。

## 8. P1 修复：逐请求重新授权（2027-01-02）

来源：PR #98 独立审查发现 P1 — `execute_context_reads` 接收 `acting` 但 `let _ = acting`，整轮只调用一次 `authorize_for_execution` 并将同一 `AuthorizedScope` 用于最多 3 条请求；首条读取后若 Product membership 或 Product–Project link 被撤销，后续请求仍沿用旧 scope。

### 8.1 修复前问题的根因

- 授权状态在**轮开始时**解析一次（`authorize_for_execution` → `AuthorizedScope { owner, product_id, project_ids }`），该快照被传入 `execute_context_reads`，再原样传给 `execute_one` 及所有 `execute_*`。
- `AuthorizedScope.project_ids` 是静态 `Vec<Uuid>`；`execute_cognition_object`（ProjC V5 校验）、`execute_code_read`（V5）、`execute_project_context`、`execute_work_items` 全部以这份快照判定，未观察轮内数据库变化。
- `acting` 只在 `authorize_for_execution` 中使用（经 `source_message_id` 解析 actor 并过 `load_goal_chat`），进入执行阶段后被 `let _ = acting` 丢弃。
- 既有测试 `revoking_link_denies_next_read` 在两次独立 `execute_context_reads` 调用之间撤销 link，只覆盖「轮间撤销」，未覆盖「同轮多请求中途撤销」。

### 8.2 修复后的逐请求授权流程

1. `execute_context_reads` 不再接收 `AuthorizedScope`，签名改为 `(pool, tenant_id, goal_chat_id, acting, ctx, requests, round_truncated)`：移除过期 scope 的入参通道。
2. 每条请求进入 `execute_one` 后：先做 V2/V3 `kind_allows` 校验 → 调 `reauthorize_for_read(pool, tenant_id, goal_chat_id, acting)` → 失败则返回 `not_found_outcome`（fail-closed，与未授权不可区分） → 成功则用**本次新解析的 `AuthorizedScope`** 分派到 `work_items` / `product_context` / `project_context` / `kb_doc|pc_object|projc_object` / `code_read`。
3. `reauthorize_for_read`：校验 `acting.tenant_id == tenant_id`（租户隔离）→ `super::load_goal_chat(pool, acting, goal_chat_id)`（内部 `ensure_scope_access`：active human + Project 成员 / Product 成员 + product `normal` 状态；并确认 GoalChat 当前 `owner_scope`）→ `AuthorizedScope::resolve(pool, tenant_id, record.owner_scope())`（重新 JOIN `core.product_project_link` 且 `withdrawn_at IS NULL`、Project 未软删）。
4. 效果：Product membership 撤销 → `load_goal_chat` 失败 → 后续请求 `not_found`；Product–Project link 撤回 → `AuthorizedScope::resolve` 返回的 `project_ids` 不再包含该 Project → ProjC/code_read/project_context 的 V5 校验拒绝（`not_found`），不会调用 provider/git。
5. 轮起点仍保留 `authorize_for_execution` 作为 envelope 解析前的准入闸门；其返回值中 scope 在编排层不再用于请求执行（标记 `_scope`），避免再次误用。

### 8.3 `acting` 如何参与授权

- `acting = ActingPrincipal { tenant_id, principal_id, auth_mode }`（由 `authorize_for_execution` 从 `source_message_id` 的 `actor_principal_id` 解析）。
- 每条请求的 `reauthorize_for_read` 都以 `acting` 调用 `load_goal_chat` → `ensure_scope_access(pool, acting, owner_scope)`：校验 `acting.principal_id` 是 active human、在 Project 场景通过 `require_project_member`、在 Product 场景满足 `core.product_member` + `product.status='normal'` + `CallerScope::TrustedHuman`；同时校验 `acting.tenant_id` 与执行租户一致。
- 因此 `acting` 不是仅为消警告保留：身份变化/失效（成员被移除、principal 失活）会在下一条请求立即生效。

### 8.4 新增回归测试如何复现并阻止原问题

`crates/pm-application/tests/goal_chat_context_provider.rs`：
`revoking_link_denies_later_read_in_same_context_read_round`

- 夹具：`product_fixture("CTX-REVOKE-ROUND")` 创建有效 Goal Chat、Product membership 与 Product–Project link（断言初始 `scope.allows_project(project_id)`）。
- 测试端口 `RevokeBetweenReadsPort`（测试桩，无生产测试开关）：第一条 `pc_object` 读取的 `pc_get` 返回前执行 `UPDATE core.product_project_link SET withdrawn_at = now()`（模拟两条请求之间撤销关联），随后才返回第一条结果。
- 同一轮两条请求：`[pc_object read, projc_object read]`。
- 旧实现行为：`execute_context_reads` 只授权一次，第二条 `projc_object` 仍用轮初 `project_ids`（含该 Project）→ `projc_get` 被调用并返回 `ok`（含 `ProjC 受保护对象`），断言 `not_found` / `projc_calls == 0` / 无泄露内容将失败。
- 新实现行为：第二条请求进入 `execute_one` 前重新授权 → `project_ids` 为空 → `not_found`，`projc_get` 调用次数 0。
- 断言：第一条 `status=ok` 且结果 `PC 对象一` 不受影响；`port.revoked == true`；第二条 `status=not_found`、`reason=not_in_authorized_scope`、`result=None`、序列化结果不含 `ProjC 受保护对象`/`01JABCDEF`；Manifest 两条结果分别为 ok / not_found。

### 8.5 TOCTOU 剩余风险

- **已缩小**：授权判定从「每轮一次」变为「每条请求执行前一次」，轮内跨请求过期授权窗口被消除；撤销对下一条请求立即生效。
- **仍存在（已记录并接受）**：`reauthorize_for_read` 的授权查询与随后的读取动作（provider HTTP 调用、git 子进程、`work_items`/`project_context` 等 SQL 查询）分属独立语句/外部调用，之间在 READ COMMITTED 下仍有毫秒级窗口；撤销无法中止已通过授权检查并已发出的单次 provider 请求。选择不在外部调用期间持有数据库事务或分布式锁（避免长事务/锁与 HTTP 超时耦合，符合本任务最小范围要求）。
- **边界**：该窗口只影响「正在进行中的单条请求」；任何尚未开始执行的请求都会重新授权。若未来要求单条请求内的绝对线性一致，需要在 provider 侧支持撤销传播/版本令牌或引入短事务快照，属设计变更，不在本 P1 范围。

### 8.6 修改文件与 commit

| 文件 | 变更 |
|---|---|
| `crates/pm-application/src/goal_chat/context_provider.rs` | 新增 `reauthorize_for_read`；移除 `let _ = acting`；`execute_context_reads` 改收 `goal_chat_id` + `acting` 并移除 `scope` 入参；`execute_one` 每条请求重新授权后分派（覆盖 `execute_cognition_object` / `execute_code_read` / `work_items` / `product_context` / `project_context`） |
| `crates/pm-application/src/goal_chat/orchestration.rs` | 两处 `execute_context_reads` 调用改传 `claimed.goal_chat_id`（单 lead 受控只读轮与 member_team plan 段） |
| `crates/pm-application/tests/goal_chat_context_provider.rs` | 适配新签名（13 处调用）；新增 `RevokeBetweenReadsPort` 与回归测试 `revoking_link_denies_later_read_in_same_context_read_round` |

- Commit: `dcad21a5cb4dfe36fe7445dc386306a8013bd1ec`（`fix(goal-chat): re-authorize every context read request per request (DEV-TASK-187)`）

### 8.7 验证命令与结果（实跑）

- `DATABASE_URL='postgres://aipm:aipm@127.0.0.1:16433/aipm' cargo test -p pm-application --test goal_chat_context_provider revoking_link_denies_later_read_in_same_context_read_round -- --nocapture` → `1 passed; 0 failed`
- 同二进制全量（含 `revoking_link_denies_next_read`）→ `15 passed; 0 failed`
- 其余 7 个 `goal_chat_*` 测试二进制 → `85 passed; 0 failed`（20/14/12/21/1/7/10）
- `cargo check --workspace --all-targets` → 通过（exit 0）
- `cargo clippy -p pm-application --lib --test goal_chat_context_provider` → 无 error；改动文件无新增警告
- `rustfmt --check --edition 2021 crates/pm-application/src/goal_chat/context_provider.rs crates/pm-application/src/goal_chat/orchestration.rs crates/pm-application/tests/goal_chat_context_provider.rs` → 通过

### 8.8 PR #98 新 HEAD 与状态（历史记录，2027-01-02 合并前）

- 分支：`feat/dev-task-187-context-provider` @ `dcad21a5cb4dfe36fe7445dc386306a8013bd1ec`
- PR：https://github.com/Idevance/ai-pm/pull/98（base `feat/dev-task-176-v04-greenfield-20261229` 不变，stacked 结构未改）
- 当时状态：已推送，等待独立复审；**后续已于 2027-01-02T04:01:11Z 合并**，见 §9。

## 9. 合入 DEV-TASK-176 基线分支与集成验收（2027-01-02）

### 9.1 PR #98 合并与新增提交

- 合并：PR #98 **已合并** 至 `feat/dev-task-176-v04-greenfield-20261229`，merge commit `4c5ef123a2051950b898d8b8bd7299c85c412c08`（2027-01-02T04:01:11Z，merged by `luqizheng`），合并前 187 分支 head `809eba223fb453688ae8ff35a354d491f6f55a79`。
- 合并前新增 2 个提交（本会话之外由实施方推送）：
  - `6e514c34b fix(goal-chat): enforce context read request hard limit`：`parse_context_reads` 增加 `HARD_MAX_READ_REQUESTS = 3`，部署配置 `max_read_requests` 只能收紧不能突破 V1 硬上限；新增单测 `context_read_request_limit_cannot_exceed_three_even_when_configured_higher`。
  - `809eba223 style(goal-chat): format context provider limit test`：纯格式化。
- 187 相对基线 `f4151997f` 的净差异：11 文件，+4302 / −132（`f4151997f..4c5ef123a`）。

### 9.2 集成基线复核（`4c5ef123a`，2027-01-02 实跑）

| 检查 | 结果 |
|---|---|
| `cargo check --workspace --all-targets` | 通过（exit 0） |
| 8 个 goal_chat 测试二进制 | **101 passed / 0 failed**：`goal_chat_context_provider` **16**、`goal_chat_member_team` 21、`goal_chat_cognition_refresh` 20、`goal_chat_domain_context` 14、`goal_chat_execution` 12、`goal_chat_v04_workspace_race` 10、`goal_chat_v04_subject_idempotency` 7、`goal_chat_v04_migration` 1 |
| `cargo clippy -p pm-application --lib --test goal_chat_context_provider --test goal_chat_member_team` | 无 error；新增 1 条 warning：`goal_chat_context_provider.rs:424` `field_reassign_with_default`（来自 `6e514c34b` 的硬上限单测，P3）；其余为基线既有 warning |
| `rustfmt --check --edition 2021`（187 触及 9 个叶子文件） | 通过；以 `mod.rs`/`lib.rs` 递归会带出基线漂移 `cut_dispatch.rs` / `projc_read_client.rs`（R-4=B 既有，非本次引入） |
| 测试库泄漏 | `_sqlx_test_%` 计数 0 |
| CI 证据 | PR #98 分支无任何 CI check 记录（`no checks reported`）；PR #95 的 Tier 2 全绿仅覆盖 176 侧 `f4151997f` |

完整验收记录见 `result/DEV-TASK-176/INTEGRATION-ACCEPTANCE-WITH-187-2027-01-02.md`（含 master 拓扑、文档漂移与合并路径风险）。

### 9.3 当前状态与剩余门禁

- 状态：**187 已在 176 基线分支内；未进入 `master`**（`master@be1395db2` 的树为 176@`f4151997f` 的树；master 后续 9 提交不含 187）。
- 待办：① 对 `4c5ef123a` 做独立审查（覆盖 `6e514c34b`）并补 CI 证据；② 决定进 `master` 的路径——推荐从 `master` 切新分支移植 187 的 5 个提交（干跑合并 176 分支→master 有 4 个冲突文件：`apps/pm-api/src/pm_goal_chat.rs`、`apps/pm-api/tests/pm_goal_chat.rs`、`goal_chat/discussion.rs`、`goal_chat/orchestration.rs`）；③ 176 文档状态收口由 176 owner 处理。

### 9.4 独立审查结论与修复（2027-01-02，状态 `READY FOR SECOND INDEPENDENT REVIEW`）

- **独立审查：** dev-ai-om PR #81（分支 `review/dev-task-176-187-independent-review-4c5ef123a`，记录 `result/DEV-TASK-176/INDEPENDENT-REVIEW-RECORD-4c5ef123a.md`）对 `4c5ef123a` 的结论为 **`REQUEST CHANGES`**：确认原 P1 逐请求重新授权已关闭、TOCTOU 披露充分、V1 硬上限与 exact-HEAD CI 绿；发现 **P1-01**（Product `work_items` 的 Requirement 查询只检查 `product_project_link.withdrawn_at IS NULL`，未限定 `AuthorizedScope.project_ids`，Project 软删但 link 未撤回时 Requirement 泄漏，`context_provider.rs:821-831`）、**P2-01…P2-06**（member-team 第二轮 plan `context_reads` 缺 `read_round_exhausted` 标记；`code_read.max_bytes` 未生效；单结果 3,000 字符上限仅 code_read 生效且整轮预算未计 header/分隔符/截断标记；环境配置可突破 8,000/3,000/90 天/64KB 硬上限且 `since` 用 `num_days()` 截断小数天；`work_items` 数据库错误被 `unwrap_or_default()` 伪装为成功空列表；低 pack 预算可删除必须保留的 Scope 头）、**P3-01**（测试 `field_reassign_with_default`）、**P3-02**（间歇 workspace race 观察）、**P3-03**（pack 分区输出顺序 1→2→3→5→6→4→7 与设计编号顺序不一致，待确认）。
- **修复分支与精确 HEAD：** ai-pm `fix/dev-task-176-187-independent-review-remediation`，base `4c5ef123a2051950b898d8b8bd7299c85c412c08`，修复提交 `b38053d6c34e3240002de18ed7c030709bb5da91`（4 文件，+1556/−128；仅生产代码 + 测试，不改 176 基线/契约/设计/迁移，不合并、不推 master、不部署）。
- **修复摘要：** P1-01 Requirement 查询改为 `r.project_id = ANY(scope.project_ids)`（`AuthorizedScope::resolve` 已排除软删 Project）；P2-01 第二轮 plan 读取被拒绝并在该次 plan manifest 记 `read_round_exhausted=true`；P2-02 `max_bytes` 校验（0 或 >64KB → `invalid_max_bytes`）并生效为 `min(请求值, 配置生效上限)`；P2-03 `execute_one` 对所有 kind 统一执行单结果字符上限（超限保留 JSON 前缀预览、`truncated=true`、V8 必需字段），`render_read_results` 按最终文本（含头、换行、截断标记）计整轮预算；P2-04 新增协议硬上限常量、`clamp_to_hard_ceilings` 与 `effective_*` 系列并在所有使用点夹取，`from_env` 末尾夹取，`since` 改精确时间差比较；P2-05 `work_items`（及同类的 `product_context` / `project_context`）数据库错误显式 `unavailable`（`*_query_failed`）不再伪装成功；P2-06 pack 截断重写：强制分区（Scope 头 + 可用性/截断披露）永不被丢弃，配置预算不足时向上规范化并在 manifest 记 `budget.{configured,effective,normalized}`；P3-01 改为结构体更新初始化并消除该 Clippy 警告。
- **回归测试：** 每个 P1/P2 finding 均有对应测试（`goal_chat_context_provider` 新增 9 项 → 25 项；`goal_chat_member_team` 新增 1 项 → 22 项；含真实 PostgreSQL 测试：P1-01、P2-01、P2-02（真实 git 仓库 + bare clone 缓存）、P2-03、P2-04（since 边界）、P2-05（注入查询失败）、P2-06）。8 个 goal_chat 测试二进制合计 **111 passed / 0 failed**。
- **验证与 CI：** `cargo check --workspace --all-targets` 通过；`cargo clippy -p pm-application --all-targets` 无 error，改动文件无新增 warning（P3-01 警告已消除；其余为基线既有）；改动 4 文件 `rustfmt --edition 2021 --check` 通过；exact HEAD `b38053d6c` 上手动 dispatch `CI Tiered` run `53259691726` **success**（Tier 2 全绿，3 个 affected-closure job skipped 属工作流分流）。补验：`_sqlx_test_%` 泄漏库计数 0（顺序跑与并发跑后各查一次，经本机 `aipm-dev-postgres` 容器查询）；8 个 goal_chat 二进制并发同起再次 111/111 通过。
- **保留的未决项：** P3-02 间歇 workspace race 顺序与并发重跑均未重现（`goal_chat_v04_workspace_race` 10/10 两次），保留为未分类 flake 观察、不宣称已解决；P3-03 已核对设计候选 §5（第 164 行）：设计明确规定分区顺序固定为 `1→2→3→5→6→4→7`，实现一致，非缺陷（无需改动）；单条结果上限在配置被压到低于 V8 必需字段最小信封长度时无法再压缩（必须保留必需字段），仅属极端误配；`product_context` / `project_context` 的错误映射未单独注入故障测试。
- **当前状态：** **`READY FOR SECOND INDEPENDENT REVIEW`**（不得自标 APPROVED / MERGE READY；第二轮独立审查、Owner 接受与进 `master` 的移植路径由 Owner 决定）。完整报告见 `result/DEV-TASK-176/INDEPENDENT-REVIEW-REMEDIATION-b38053d6c.md`。

### 9.5 第二轮独立审查与 P2-03 修复（2027-01-02，状态 `READY FOR THIRD INDEPENDENT REVIEW`）

- **第二轮审查：** dev-ai-om PR #82（`review/dev-task-176-187-second-independent-review-b38053d6c` @ `8dfec3ce`，记录 `result/DEV-TASK-176/SECOND-INDEPENDENT-REVIEW-RECORD-b38053d6c.md`）对 `b38053d6c` 的结论 **`REQUEST CHANGES`**：P1-01、P2-01、P2-02、P2-04、P2-05、P2-06、P3-01 全部 **CLOSED**；唯一开放 finding **P2-03**——`execute_one` 对非法 kind/op 的提前返回绕过 `enforce_result_char_limit`，未限制的请求字段可随 rejected outcome 进入 Context Read Manifest；且 `read_result_max_chars` 允许配置到低于 V8 必需字段信封的值（第一轮 §9.4 已披露的「极端误配」边缘在此被正式立案）。
- **修复分支与精确 HEAD：** ai-pm `fix/dev-task-176-187-independent-review-remediation`（与第一轮同分支），前序 HEAD `b38053d6c34e3240002de18ed7c030709bb5da91`，修复提交 `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75`（2 文件，+638/−30；仅 `context_provider.rs` + `goal_chat_context_provider.rs`，不改 176 基线/契约/设计/迁移，不动已关闭 finding 修复面，不合并、不推 master、不部署）。
- **修复摘要（P2-03 → 代码映射）：**
  - **统一 Outcome finalization：** `execute_one` 不再自带限流；`execute_context_reads` 以唯一出口 `finalize_read_outcome` 对每条 Outcome（轮截断占位、非法请求占位、`execute_one` 全部返回路径含非法 kind/op 与授权失败的提前返回）执行同一字符预算，随后才进入结果集与 Manifest——不存在绕过 finalization 的提前 return。
  - **请求字段限长：** `parse_context_reads` 对超长 kind/op（`MAX_REQUEST_FIELD_CHARS = 64`，远高于白名单最长 15/9 字符）按同一既有 reason 码 `invalid_context_read_request` 拒绝为 V9 占位——保留清晰 rejected 语义、不把非法请求变成成功、不触发 provider 调用，超长原文不进入任何 Outcome/Manifest（非仅在 Manifest 序列化阶段截断）。
  - **最小有效结果预算：** 新增 `MIN_READ_RESULT_MAX_CHARS = 512`（最坏情形 V8 必需字段信封 < 512 由回归断言）；`clamp_to_hard_ceilings` 与 `effective_read_result_max_chars` 把低于最小值的配置规范化提升（含 `from_env` 与直接赋值来源），不再出现「接受 1 字符配置却静默输出超限」；必需字段不被截断或删除，非必需 `result` 可截断且以 `truncated=true` 披露。字符口径 = 序列化 JSON 的 Unicode scalar 数（`chars().count()`），实现与测试一致。
  - **兜底披露：** `result` 丢弃后仍超预算时（如 provider 错误码回显过长），finalizer 逐级截断 `reason` 直至满足预算（必需字段信封 ≤ 最小预算保证收敛）。
- **回归测试（Test A–E，全部真实执行）：** 超长非法 kind（A）、超长非法 op（B）、rejected/unavailable/授权失败路径统一限长（C，含 4,000 字符 provider 错误码回显的 unavailable envelope）、最小预算规范化 + V8 必需字段完整保留（D 纯函数 + 真实 PostgreSQL 两例）、多字节 Unicode 字符边界截断（E，含字节数/字符数口径区分与最小预算档）。既有 `provider_config_effective_values_*` 与 `from_env_cannot_raise_*` 就地扩展（下界断言改 `MIN_READ_RESULT_MAX_CHARS`、新增环境低于最小值的提升断言），未新建近似测试。`goal_chat_context_provider` 25→**31** 项；8 个 goal_chat 二进制合计 **117 passed / 0 failed**（真实 PostgreSQL：本机 `aipm-dev-postgres` @ `127.0.0.1:16433`）。
- **验证与 CI：** `cargo check --workspace --all-targets` 通过（改动文件无 warning）；`cargo clippy --workspace --all-targets --locked` 无 error；改动 2 文件 `rustfmt --edition 2021 --check --config skip_children=true,reorder_modules=false`（CI 同口径）通过；exact HEAD `aa70d5560` 上手动 dispatch `CI Tiered` run [`53264302512`](https://github.com/Idevance/ai-pm/actions/runs/53264302512) **success**（Tier 2 全绿，3 个 affected-closure job skipped 属工作流分流）；未以旧 HEAD CI 结果替代。
- **记录不修改（超出 P2-03 范围的观察）：** kb/pc/projc HTTP 读客户端将 provider 错误体 `code` 透传为 `ProviderError.code` 回显进 outcome `reason`（pm-application 侧已兜底截断），kb read 的 `revision` 为 provider 可控字符串且属 V8 必需字段（不可截断）——provider 侧字段源头限长属 provider 契约问题（congition 侧），仅记录；`product_context` / `project_context` 失败注入测试缺口、P3-02、P3-03 维持原状。
- **当前状态：** **`READY FOR THIRD INDEPENDENT REVIEW`**（不得自标 APPROVED / MERGE READY；第三轮独立审查、Owner 接受与进 `master` 的移植路径由 Owner 决定）。完整报告见 `result/DEV-TASK-176/INDEPENDENT-REVIEW-REMEDIATION-P2-03-aa70d5560.md`。

### 9.6 第三轮审查与 P2-03 revision 边界修复（2027-01-02，状态 `READY FOR FOURTH INDEPENDENT REVIEW`）

- **第三轮 finding：** `ReadOutcome.revision`（kb_doc read 从 provider 响应体提取）无长度限制——`enforce_result_char_limit` 处理完 `result` 与 `reason` 后，超长 revision 仍可使序列化 Outcome 超过有效字符预算（§9.4 早已把 revision 列为 V8 必需字段不截断，该字段因此成为唯一未被收口的 provider 可控 envelope 字段）。
- **修复分支与精确 HEAD：** ai-pm `fix/dev-task-176-187-independent-review-remediation`（同一修复分支），前序 HEAD `aa70d5560bf3d77cd75b9895c876c02d5b3c4b75`，修复提交 `70d8ac5d7a026acf658d8cd7e453d6930f0ae996`（2 文件，+275/−32；仅 `context_provider.rs` + 其测试文件；不扩大/不改预算定义，不改迁移/契约，不处理 P2-05 / P3-02 / P3-03，不合并、不推 master、不部署）。
- **修复摘要：**
  - **明确上限（要求 1）：** 新增 `MAX_REVISION_CHARS = 64`，与 `MIN_READ_RESULT_MAX_CHARS` 信封推导取值一致（回归断言同长 revision）。
  - **应用边界规范化（要求 2）：** ReadOutcome 的唯一 provider revision 入口（kb read）在构造前按字符截断规范化——不依赖 provider 遵守隐含长度约定；超长原文不进入任何 Outcome/Manifest。
  - **截断披露（要求 6）：** 截断经既有 `truncated` 语义披露（`truncated=true` 与 `status="ok"` 并存）；状态/授权/404/rejected/unavailable 语义零改动，V8 必需字段不删除（要求 5）。
  - **不变量收口（要求 4）：** `enforce_result_char_limit` 级联扩展为 result → reason → revision → commit_sha，必需信封（含边界上限内的 revision/commit_sha）< 最小预算（既有回归断言）——`finalize_read_outcome` 返回的序列化 Outcome 必然不超过生效预算。
  - **其他 provider 字段盘点（要求 3）：** `result`（可收缩）、`reason`（第二轮级联）、`revision`（本轮收口）、`commit_sha`（本地 git rev-parse 有界，级联兜底）、`authorization`（服务端静态谓词）均已受边界约束；`ResolvedDomainObject.authority_version` 属自动包数据面、受 pack 预算约束（已核查，不在本 finding 范围，未修改）。
- **回归测试（R-1/R-2，全部真实执行）：** 4,000 字符 ASCII revision（规范化到 64 + `truncated=true` 披露 + 预算满足 + Manifest 无超长原文 + V8 必需字段完整 + 正常 revision 完整保留且不误标截断）；4,000 个多字节字符 revision（按字符边界截断、无 U+FFFD、默认预算与最小预算 512 两档均不超预算）。夹具：`StubPort` 新增 `kb_revision` 注入。`goal_chat_context_provider` 31→**33** 项；8 个 goal_chat 二进制合计 **119 passed / 0 failed**（真实 PostgreSQL：本机 `aipm-dev-postgres` @ `127.0.0.1:16433`）。
- **验证与 CI：** `cargo check --workspace --all-targets` 通过（改动文件无 warning）；`cargo clippy --workspace --all-targets --locked` 无 error；改动 2 文件 rustfmt（CI 同口径）通过；exact HEAD `70d8ac5d7` 上手动 dispatch `CI Tiered` run [`53267209458`](https://github.com/Idevance/ai-pm/actions/runs/53267209458) **success**（Tier 2 全绿，3 个 affected-closure job skipped 属工作流分流）；未以旧 HEAD CI 结果替代。
- **当前状态：** **`READY FOR FOURTH INDEPENDENT REVIEW`**（不得自标 APPROVED / MERGE READY；第四轮独立审查、Owner 接受与进 `master` 的移植路径由 Owner 决定）。完整报告见 `result/DEV-TASK-176/INDEPENDENT-REVIEW-REMEDIATION-P2-03-REVISION-70d8ac5d7.md`。
