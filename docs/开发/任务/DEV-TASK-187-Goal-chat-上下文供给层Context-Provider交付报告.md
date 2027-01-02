# DEV-TASK-187 — 交付报告：Goal-chat 上下文供给层（Context Provider）实现

- Task ID: `DEV-TASK-187`
- Status: **Implemented — PR 已开（Owner 授权），待审查合并**（未合并、未推 main、未部署）
- Implementation repo: `Idevance/ai-pm`（远程别名 `github` → `Idevance/infra.git`，与 176 基线同源）
- Implementation branch: `feat/dev-task-187-context-provider` @ `d4f4ff650`
- Implementation PR: https://github.com/Idevance/ai-pm/pull/98（base `feat/dev-task-176-v04-greenfield-20261229`，MERGEABLE，11 文件）
- 基线 SHA（Step 0 钉定）: `f4151997fe7cb7cfaf2ded744d990b30f5473b90`
  （`origin/feat/dev-task-176-v04-greenfield-20261229`，Owner 裁定 D1=B / D2=A / D3=B）
- 设计基线: `HCI-01-CONTEXT-PROVIDER-001`（设计候选 V0.1）+ `DEV-决策-037` + `IVP-{PC,PROJC,KB}-SERVICE-001` 0.1.1 / KB 0.1.2 E-1
- Last Updated: 2027-01-02

## 1. 结论先行

Goal-chat 已具备服务端确定性自动上下文包、受控只读轮、Context Manifest 与 kb/pc/projc 真实读面接通；**不再使用恒 `unavailable` 的 alpha 占位 resolver**。15 项新增 AC 测试 + 既有 83 项 goal_chat 测试共 98 项全绿，`cargo check --workspace --all-targets` 与 clippy 零错误。未自行开 PR，等 Owner 授权。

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
| `crates/pm-application/tests/goal_chat_context_provider.rs` | **新增**：14 项 AC 自动化测试（桩端口 + 真实 Postgres/授权/校验/预算/披露路径） |
| `crates/pm-application/tests/goal_chat_member_team.rs` | `run_member_execution` 调用补 `None` 上下文参数 |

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
| AC-12 授权撤销后下一次读取立即拒绝 | ✅ | `revoking_link_denies_next_read` |

## 4. 偏离设计候选 V0.1 之处（逐项说明）

| # | 偏离 | 理由 |
|---|---|---|
| 1 | `CognitionReadPort` 定义在 `pm-application`，HTTP 适配器放 `pm-infrastructure` | 依赖方向为 `pm-infrastructure → pm-application`（端口倒置）；不引入循环依赖，且复用既有三个 read client |
| 2 | 受控只读轮与 discovery 合并为同一 follow-up（先 discovery 再 reads） | 两者均为「每 Execution ≤1 轮」，合并避免突破 12 次生命周期调用预算；不变 D8 |
| 3 | Manifest 顶层展开 `context_read_results` 为数组并保留 `round_truncated` | 避免把 `execute_context_reads` 的 manifest 对象整体嵌套进 `context_read_results` |
| 4 | 自动包分区 7 的截断披露在裁剪后追加，且分区 7 永不截断 | 确保 §5「不可静默省略」在极小预算下仍成立 |
| 5 | `code_read` 的 ref/op/path 校验先于仓库与缓存查询 | 否则（`repo_cache_not_ready`）会掩盖不安全路径的 `rejected` |
| 6 | Product scope 工作项同时覆盖 `owner_product_id` 与有效关联 Project 的 `owner_project_id` | 0079 的 Task Owner XOR 约束下，两类任务均在授权范围内（OD-4 未关闭全集） |

## 5. 验证结果

- `cargo test -p pm-application --test goal_chat_context_provider`：**14 passed / 0 failed**；`goal_chat_member_team`：**21 passed / 0 failed**
- 7 个 goal_chat 测试二进制合计：**98 passed / 0 failed**
- `cargo check --workspace --all-targets`：通过
- `cargo clippy -p pm-application -p pm-infrastructure -p pm-api -p ai-pm-worker --all-targets`：零错误；新增文件零警告（仅基线既有警告）
- `rustfmt --check`：所有改动文件通过（基线中 `cut_dispatch.rs` / `projc_read_client.rs` 等既有格式差异未改动）
- 全量 `cargo test -p pm-api -p pm-application -p pm-infrastructure -p pm-mcp -- --skip q10` 因多包 DB 竞争 >11min 未完成，按 `AGENTS.md` §6 停止；未作为通过依据

## 6. 未实现能力、风险与后续

1. **congition 真实 HTTP 联调未做**：本机无 congition 服务实例与 Service JWT；测试以桩端口验证授权/校验/预算/披露，provider 端 0.1.1 错误语义由已合并协议合同测试（PR #5）保障。上线前需配置 `KB_READ_BASE_URL` / `PC_READ_BASE_URL` / `PROJC_READ_BASE_URL` 及 Service JWT 并做真实联调。
2. **`code_read` 真实仓库缓存未端到端测试**：部署侧需预热 `repo_facts::repo_cache_dir(repository_id)` 的 bare clone，否则 fail-closed 返回 `repo_cache_not_ready`。
3. **AC-08 已闭环（2027-01-02）**：新增独立用例断言成员段/synthesis 段输出 `context_reads` 被忽略且读端口零调用，Manifest 显式记录 `context_reads_ignored=true`。
4. **stacked 基线**：本分支基于 DEV-TASK-176 的 `f4151997f`；176 合并后需 rebase 调 base 再开正式 PR。
5. **首期非目标保持不变**：成员段/synthesis 段读取、自由 tool loop、任何写操作、KB Memory 发布、`/mcp` 27 工具扩展均未实现；OD-2 用户委托读与 OD-3 代码归属仍待裁决。

## 7. PR 与后续

- Owner 2027-01-02 授权「按照建议执行」：已开 https://github.com/Idevance/ai-pm/pull/98（base = `feat/dev-task-176-v04-greenfield-20261229`）。
- 176 合并后需 rebase 调 base；本任务不自行合并、不推 main、不部署，由 Owner 审查合并。
- 纠偏记录：实现分支曾误推至 `github` 别名（`Idevance/infra.git`），已补推至正确远程 `origin`（`Idevance/ai-pm.git`）；`Idevance/infra.git` 上同名分支为误推残留，未擅自删除。
