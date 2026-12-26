# DEV-TASK-168 实现派发 — T0（缺陷修复）+ T1（迁移 0083）

> **状态更新（2026-12-26）**：Owner 指示改由 glm-5.3-flash 会话直接执行，本提示词的执行移交已取消；文件保留为 T0+T1 的规格记录。T0-1 在实现中发现一处规格精化（见下文「实现精化」注记），已按精化版落地。
>
> 用法（历史）：把本文件全文粘贴给实现会话（低价模型）。规格零决策——实现者不得做任何设计发挥；遇规格未覆盖的情形**立即停止并在报告中列明**，不得自行决策。授权依据：DEV-决策-030（Owner 2026-12-26「派发」）。

你是实现工程师，在 Windows Git Bash 环境工作。只做 T0 与 T1 两包，每包一个独立 commit。

## 0. 环境与铁律（违反任何一条即失败）

1. 仓库：`D:/projects/ai-pm`（Rust workspace）。**该检出被多个并行会话共享**：
   - 开工前 `git fetch origin && git rev-parse origin/master`，记录基线（派发时基线 = `a226774d64a5c0af5de09beeec98c89343aa85c7`；若 origin/master 已前移，以新 tip 为基线并在报告记录）。
   - 从 origin/master 新建分支：`git checkout -b feat/dev-task-168-t0-t1 origin/master`（开工时一次；之后不切分支、不 pull、不 rebase）。
   - **禁止 `git add -A` / `git add .`**——只 add 你明确新建/修改的文件路径。
   - 禁止 checkout/reset/stash 其他分支；不碰仓库内任何 `.log`、`.workbuddy/` 等未跟踪杂物。
2. 推送：只用 `git push origin feat/dev-task-168-t0-t1`（SSH）。**禁止用 gh 创建/合并 PR，禁止 merge 到 master。**
3. 提交信息：
   - T0：`fix(goal-chat): T0 五项缺陷修复（DEV-TASK-168 D30 授权）`
   - T1：`feat(goal-chat): T1 迁移 0083 成员协作 schema（DEV-TASK-168 D30 授权）`（实际编号按 §2.0 规则）
4. 测试库：本地容器 `aipm-dev-postgres`（127.0.0.1:16433，用户 `aipm` / 口令 `aipm`），开工前 `docker ps | grep aipm-dev-postgres` 确认在跑；未跑则停止并报告，**不得自行启动/新建基础设施**。ai-pm 迁移在应用/测试启动时自动执行；测试命令统一加 `--test-threads 2`。如需 `DATABASE_URL`，格式 `postgres://aipm:aipm@127.0.0.1:16433/<db>`，数据库名以仓内既有测试配置为准（grep 仓内 README/.env*/ci 脚本中的 16433 或 aipm-dev 用法）。
5. 权威参考（只读）：设计文档 `D:/projects/dev-ai-om/docs/设计/HCI-01-Goal-chat-多LLM成员协作架构与交互设计-V0.1.md`（blob `b85067b4…`）§2.3/§8/附录 B。**本提示词与设计文档冲突时，以本提示词为准。**
6. 权限边界：不改前端仓库；不动 `migrations/` 中既有文件；不引入新 crate 依赖；不启用 worker/provider、不发起真实 LLM 调用；不改版本号。

## 1. T0 — 五项缺陷修复（一个 commit；严格逐条，不改其他任何行为）

### T0-1 历史窗口取「最近 40 条」（P0-2）

> **实现精化（2026-12-26，控制会话执行时发现）**：原规格「两种模式统一生效」会破坏 REST 游标分页首屏（`list_subject_messages` 复用同一 resolver，`after_sequence` 游标必须保持「升序、首屏最早」）。精化版：resolver 增加 `latest_window: bool` 参数——`false`（REST）行为不变；`true`（编排）取可见集**最近** N 条升序输出；`run_execution` 传 `true`。设计文档 §2.3 P0-2 行已同步。

- 文件：`crates/pm-application/src/goal_chat/mod.rs`，函数 `visible_history_rows`（SQL 结尾现为 `ORDER BY m.sequence LIMIT $5`——升序取最早，缺陷）。
- 改法（精化版）：保持 WHERE 条件与列集不变，按 `latest_window` 分流——
  - `latest_window = false`：现有 SQL 原样（`ORDER BY m.sequence ASC LIMIT $5`）；
  - `latest_window = true`：把取数包一层倒序内层 + 升序外层：

```sql
SELECT * FROM (
  <现有 SELECT … WHERE …（含递归 CTE 与 ($4) 游标条件）>
  ORDER BY m.sequence DESC LIMIT $5
) t ORDER BY t.sequence ASC
```

- 调用方：`list_subject_messages` 传 `false`；`orchestration.rs` 的 `run_execution` 传 `true`。
- 新增验收测试（放仓内既有 goal_chat 应用层集成测试文件，如 `crates/pm-application/tests/goal_chat_execution.rs`，沿用其建库/造数惯例）：构造 45 条可见消息，断言返回的 sequence 集合 = 6..=45（最近 40 条），不含 1..=5。

### T0-2 执行级尝试上限 5（P0-3）

- 文件：`crates/pm-application/src/goal_chat/execution.rs`。
- 与 `LEASE_SECS` 并列新增：`pub(crate) const MAX_EXECUTION_ATTEMPTS: i32 = 5;`
- `try_claim_one` 复验段：对 `queued` 与 `running（租约已过期）` 两个可领取分支，在确认可领取之后、签发新 token 之前，检查 `attempt_count >= MAX_EXECUTION_ATTEMPTS`：命中则**就地终态化**并放弃领取（不计入返回集）：

```sql
UPDATE goal_chat.execution
   SET status = 'failed', finished_at = now(),
       failure_code = 'attempt_budget_exhausted',
       failure_detail = 'execution attempt budget exhausted; no new lease granted',
       lease_token_hash = NULL, lease_owner = NULL, lease_expires_at = NULL,
       updated_at = now()
 WHERE id = $1 AND tenant_id = $2 AND goal_chat_id = $3
   AND status IN ('queued', 'running');
```

- 新增验收测试：`attempt_count = 5` 的 queued 行经 `claim_next` 后变 `failed`（`failure_code='attempt_budget_exhausted'`）且不被领取；`attempt_count = 4` 的行可正常领取。

### T0-3 `fail_execution` 补租约时效谓词（P0-4）

- 文件：`execution.rs`，函数 `fail_execution` 的两条 UPDATE（retryable 回队分支与 terminal 分支）。
- 两条 WHERE 各追加一个条件：`AND lease_expires_at > now()`。
- 新增验收测试：将某 running 行 `lease_expires_at` 手工置为过去 → `fail_execution` 返回 `FencingError::StaleClaim` 且该行不变。

### T0-4 heartbeat 泄漏修复（P0-5）

- 文件：`crates/pm-application/src/goal_chat/orchestration.rs`，函数 `run_execution`。
- 现状：`hb_task` 在 `:366 / :369 / :448 / :451` 四处 `?` 早退时未 `abort()`，任务泄漏可致 Execution 卡 running。
- 改法（推荐实现，等价实现可接受但必须满足括号内的验收条件）：spawn 后立即构造 drop-guard

```rust
struct HbAbort<'a>(&'a tokio::task::JoinHandle<()>);
impl Drop for HbAbort<'_> { fn drop(&mut self) { self.0.abort(); } }
```

  在 `let mut hb_task = tokio::spawn(...);` 之后创建 `let _hb_guard = HbAbort(&hb_task);`，作用域覆盖函数尾部；移除散落的显式 `hb_task.abort()`（成功路径由 guard 统一兜底；finalize/heartbeat 谓词本身已 fenced，早 abort/晚 abort 均不破坏正确性）。
- 验收条件：所有提前返回路径都执行 abort；现有测试全绿；报告中贴出四处旧早退点对应的行号与修改后代码段（无新增测试要求）。

### T0-5 worker 并发上限（P0-7）

- 文件：`apps/ai-pm-worker/src/main.rs`，Goal-chat 执行循环与 cognition refresh 循环两处。
- 新常量：`const GOAL_CHAT_MAX_CONCURRENCY: usize = 3;`
- 两个循环各自：建 `let sem = std::sync::Arc::new(tokio::sync::Semaphore::new(GOAL_CHAT_MAX_CONCURRENCY));`；每次 `tokio::spawn` 前 `let permit = sem.clone().acquire_owned().await.unwrap();` 并把 `permit` move 进任务体。
- 验收：`cargo check -p ai-pm-worker` 通过；报告中贴出两处循环修改段。

### T0 出包门槛

`cargo test -p pm-application --test goal_chat_execution -- --test-threads 2` 与 `cargo test -p pm-api --test pm_goal_chat_s3 -- --test-threads 2`、`cargo test -p pm-api --test pm_goal_chat_s45 -- --test-threads 2` 全绿（含新增用例）；`cargo fmt --check` 对**你触碰的文件**无 diff（全仓存量漂移不许顺手修）。commit + 报告。

## 2. T1 — 迁移（编号规则见下）+ 成员种子（一个 commit）

### 2.0 文件名编号

`git ls-tree --name-only origin/master migrations/ | sort | tail -3` 取最高编号 N；本迁移文件名 = `migrations/<N+1 补齐 4 位>_goal_chat_member_collaboration.sql`（派发时 N=0082 → 应为 `0083_…`；若已被动过则顺延并在报告记录实际编号）。

### 2.1 DDL（逐字执行；`-- 1)` 到 `-- 5)` 顺序不得打乱）

```sql
-- 1) role_key 词表扩展（修复 P0-1 + 成员键）
ALTER TABLE ai.team_llm_model_policy
  DROP CONSTRAINT team_llm_model_policy_role_key_check;
ALTER TABLE ai.team_llm_model_policy
  ADD CONSTRAINT team_llm_model_policy_role_key_check CHECK (role_key = ANY (ARRAY[
    'general','ai_pm_lead','requirement_analysis','task_analysis','risk_analysis',
    'architecture_analysis','knowledge_management','goal_chat_team_lead',
    'goal_chat_member_pm','goal_chat_member_architect','goal_chat_member_qa']));
ALTER TABLE ai.project_ai_model_override
  DROP CONSTRAINT project_ai_model_override_role_key_check;
ALTER TABLE ai.project_ai_model_override
  ADD CONSTRAINT project_ai_model_override_role_key_check CHECK (role_key = ANY (ARRAY[
    'general','ai_pm_lead','requirement_analysis','task_analysis','risk_analysis',
    'architecture_analysis','knowledge_management','goal_chat_team_lead',
    'goal_chat_member_pm','goal_chat_member_architect','goal_chat_member_qa']));

-- 2) 成员目录 + 种子（role_contract 内容逐字取设计文档附录 B 的三个 JSON；此处以占位注释标示，实现时从附录 B 复制全文）
CREATE TABLE goal_chat.team_member (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    member_key text NOT NULL UNIQUE,
    display_name text NOT NULL,
    display_name_en text NOT NULL,
    role_category text NOT NULL,
    role_contract jsonb NOT NULL CHECK (jsonb_typeof(role_contract) = 'object'),
    participation text NOT NULL DEFAULT 'optional'
        CHECK (participation IN ('optional','required')),
    enabled boolean NOT NULL DEFAULT true,
    revision bigint NOT NULL DEFAULT 1 CHECK (revision >= 1),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
INSERT INTO goal_chat.team_member (member_key, display_name, display_name_en, role_category, role_contract)
VALUES
 ('goal_chat_member_pm', '产品经理', 'Product Manager', 'product', '<附录 B goal_chat_member_pm 的 JSON 全文>'),
 ('goal_chat_member_architect', '软件架构师', 'Software Architect', 'engineering', '<附录 B goal_chat_member_architect 的 JSON 全文>'),
 ('goal_chat_member_qa', '测试工程师', 'QA Engineer', 'quality', '<附录 B goal_chat_member_qa 的 JSON 全文>')
ON CONFLICT (member_key) DO NOTHING;

-- 3) 协作模式与 deadline
ALTER TABLE goal_chat.goal_chat
  ADD COLUMN collaboration_mode text NOT NULL DEFAULT 'single_lead'
    CHECK (collaboration_mode IN ('single_lead','member_team'));
ALTER TABLE goal_chat.execution
  ADD COLUMN deadline_at timestamptz NULL;   -- 仅 member_team claim 时写入

-- 4) 成员任务分派
CREATE TABLE goal_chat.member_assignment (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id uuid NOT NULL,
    goal_chat_id uuid NOT NULL,
    execution_id uuid NOT NULL,
    member_key text NOT NULL,
    seq_no integer NOT NULL CHECK (seq_no >= 1),
    instruction text NOT NULL CHECK (length(btrim(instruction)) BETWEEN 1 AND 2000),
    depends_on integer[] NOT NULL DEFAULT '{}',
    context_spec text NOT NULL DEFAULT 'history'
        CHECK (context_spec IN ('history','history+upstream')),
    status text NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending','running','completed','failed','skipped','cancelled')),
    attempt_count integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
    result_findings text,
    result_payload jsonb CHECK (result_payload IS NULL OR jsonb_typeof(result_payload) = 'object'),
    failure_code text,
    failure_detail text,
    usage_prompt_tokens bigint CHECK (usage_prompt_tokens IS NULL OR usage_prompt_tokens >= 0),
    usage_completion_tokens bigint CHECK (usage_completion_tokens IS NULL OR usage_completion_tokens >= 0),
    latency_ms bigint CHECK (latency_ms IS NULL OR latency_ms >= 0),
    provider_name text,
    model_name text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    finished_at timestamptz,
    CONSTRAINT fk_ma_tenant FOREIGN KEY (tenant_id) REFERENCES core.tenant(id),
    CONSTRAINT fk_ma_execution FOREIGN KEY (tenant_id, goal_chat_id, execution_id)
      REFERENCES goal_chat.execution(tenant_id, goal_chat_id, id),
    CONSTRAINT uq_member_assignment_seq UNIQUE (tenant_id, goal_chat_id, execution_id, seq_no),
    CONSTRAINT uq_member_assignment_anchor UNIQUE (tenant_id, goal_chat_id, id),
    CONSTRAINT chk_ma_terminal_shape CHECK (
      (status IN ('pending','running') AND finished_at IS NULL)
      OR (status IN ('completed','failed','skipped','cancelled') AND finished_at IS NOT NULL)),
    CONSTRAINT chk_ma_completed_shape CHECK (
      status <> 'completed' OR (result_findings IS NOT NULL AND failure_code IS NULL)),
    CONSTRAINT chk_ma_failed_shape CHECK (
      status <> 'failed' OR (failure_code IS NOT NULL AND result_findings IS NULL))
);
CREATE INDEX idx_member_assignment_execution
  ON goal_chat.member_assignment (tenant_id, goal_chat_id, execution_id, seq_no);

-- 5) context_manifest 记账扩列（P0-6）
ALTER TABLE goal_chat.context_manifest
  ADD COLUMN member_key text NULL,
  ADD COLUMN status text NULL CHECK (status IN ('ok','failed')),
  ADD COLUMN usage_prompt_tokens bigint NULL CHECK (usage_prompt_tokens IS NULL OR usage_prompt_tokens >= 0),
  ADD COLUMN usage_completion_tokens bigint NULL CHECK (usage_completion_tokens IS NULL OR usage_completion_tokens >= 0),
  ADD COLUMN latency_ms bigint NULL CHECK (latency_ms IS NULL OR latency_ms >= 0);
```

注意：种子 `role_contract` 必须是**合法 JSON 文本**（从设计文档附录 B 三个 jsonc 块复制，去掉 `//` 注释行；`jsonc` 中的注释不是 JSON 的一部分）。附录 B 的三个块分别以 `// goal_chat_member_pm` 等开头。

### 2.2 T1 验收

- 新增一条集成测试（放 `apps/pm-api/tests/` 或 `crates/pm-application/tests/` 既有 goal-chat 测试文件，沿用其启动惯例——迁移在测试启动时自动执行）：开事务向 `ai.team_llm_model_policy` 插入 `role_key='goal_chat_team_lead'` 的行应成功、随后回滚（证明 P0-1 的 CHECK 扩展生效；旧 7 值行为不变由既有测试保证）。
- 迁移在本地库实际应用成功（跑任一 pm-api 集成测试即触发；报告贴出迁移执行证据）。
- 既有 goal-chat 全部测试套件全绿（`pm_goal_chat*.rs`、`goal_chat_execution.rs` 等，`--test-threads 2`）。

## 3. 完成后必须交回的材料（写入会话最终回复）

1. 基线 SHA（origin/master 开工时点）+ 分支名 + 两个 commit SHA。
2. T0 五项逐项：修改文件:行范围 + 关键 diff 片段 + 对应新增/既有测试名与结果。
3. T1：实际迁移文件名 + 种子三行 member_key 清单 + CHECK 扩展测试结果。
4. 全部测试命令与输出尾部（含通过数）；`cargo fmt --check` 触碰文件结果。
5. **规格外情形清单：必须为空**——任何未覆盖情形都已按铁律停止并如实列出。

## 4. 禁止事项（重申）

不合并 master、不建/不合 PR、不部署、不动前端仓、不改既有迁移、不引入依赖、不启用 worker/provider、不发起真实 LLM 调用、不修改 `result/` 或 dev-ai-om 任何文件。
