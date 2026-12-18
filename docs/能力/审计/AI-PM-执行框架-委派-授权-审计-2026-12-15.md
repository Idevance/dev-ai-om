# AI-PM Harness Delegated Authorization 专项审计 — 2026-12-15

- Date: 2026-12-15
- Task: AI-PM-HARNESS-DELEGATED-AUTHORIZATION-AUDIT-001
- Type: **READ-ONLY SOURCE / MIGRATION / TEST AUDIT**（补充性审计；不重复 DEV-REVIEW-015 §47 已覆盖工作）
- 目标问题：AI-PM 能否作为 Harness Delegated Execution 的唯一授权根，为 Runner → Harness → idevance-mcp 提供 per-execution 授权
- AI-PM source baseline: `Idevance/ai-pm` `origin/master` = `b27d2cda2fd72e085a1566d9f07e651ef4ae3d88`（2026-12-15 fetch 确认）
- Central audit record: `Idevance/dev-ai-om` `origin/main` = `4c76663`（审计起始）
- Runtime / tests / database: **NOT EXECUTED**。仅源码、migration DDL、测试源码与 GitHub API 查询。
- 边界：未修改 AI-PM 任何代码/migration/凭据；未调用生产接口；未签发真实 Grant；未改变任何协议批准状态；未启动 MCP Phase 2/3。

---

## 1. 审计范围和授权边界

**In scope（AI-PM 只读源码）**：Task/Run/attempt 数据模型与派发调用链；opaque reference / ticket / token 机制存在性；身份与凭据子系统（LMMS JWT、Client Registry `cpk_`、worker、Platform↔SEM service identity）；Run claim/lease/generation；ACP-07 执行授权记录；MCP 26 工具与 REST Task 读取面；dispatch 内容边界（`correlation_id` / `prompt_body`）；相关测试源码与 CI 证据。

**Out of scope / NOT VERIFIED**：SEM 侧 wire 实现（引用既有审计，见 §3）；Runner Data Channel 客户端（不存在，既有审计）；Idevance/mcp gateway 实现（既有审计）；运行时并发复现（未执行）；端到端授权行为（无部署证据）。

**授权来源**：既有 DEV-TASK-027 只读审计授权范畴内的补充审计 + 本任务委托；文档写入仅限 `Idevance/dev-ai-om`。

## 2. AI-PM source baseline

| 项 | 值 |
|---|---|
| `origin/master` HEAD | `b27d2cda2fd72e085a1566d9f07e651ef4ae3d88` |
| 前一代码基线 | `44bd2be64838032f409708d817d80c7959c0ded3`（#55 TEAM-COLLAB merge） |
| `44bd2be6..b27d2cda` 差异 | **仅 `AGENTS.md`（13 行）与 `README.md`（4 行）文档新增；`crates/`、`apps/`、`migrations/` 零变化（`git diff --stat` = 0 文件）** |
| CI 证据 | `b27d2cda` 本身无 workflow run（docs-only 提交，GitHub Actions API 查询为空）；代码内容与 #55 合并基线 `44bd2be6` 逐字节一致，该基线经过 PR CI |
| §47 blob pin 延续性 | §47 引用的关键 blob 在 `b27d2cda` 复验**全部不变**：`claim.rs`=`a6761b5b`、`sem_dispatch.rs`=`3d320513`、`authz.rs`=`c81b9ea3`、`pm-mcp/caller.rs`=`79aa04ef`、`pm-mcp/tools.rs`=`8c819a23`、`pm-api/auth.rs`=`7e9963fa`、`pm-api/support.rs`=`a6ca2b9a`、`acp06_07.rs`=`7a4f11ab`、`recovery.rs`=`ce9ddcff` |

因此 §47（TA-01）在 `44bd2be6` 的全部源码结论在 `b27d2cda` 逐字适用，本报告直接复用并只增补新事实。

## 3. 既有审计复用清单

| 既有审计/协议 | 位置 | 本报告复用内容 |
|---|---|---|
| DEV-REVIEW-015 §47 Task Assignment / Executor Authorization 独立审查 | `docs/dev/reviews/DEV-REVIEW-015-dev-task-027-task-assignment-executor-authorization-independent-review-result-2026-12-15.md` | TA-01 全部结论（三生产者三套谓词、TaskReady preassigned 信任路径、`claimability_assessment` 仅查 `kind='dev_agent'`、SEM payload 无 principal、Model B `claim_once` 无生产调用方、MCP lease 身份=caller/device）；本审计不重复，仅作 Grant 边界输入 |
| SEM taskId Mapping and Harness Delegated Identity Cross-Repository Audit | `protocol/SEM-TASKID-AND-HARNESS-DELEGATION-AUDIT-2026-12-15.md`（**NOT FOUND on main**；仅存在于未合并分支 `docs/runner-bootstrap-prompt-contract-2026-12-15` @ `4d4f477`，本审计从该分支读取） | RH-01/RH-05 源级 BLOCKED 结论、`correlation_id=task_id` 事实、Owner working direction（§7）——本审计是其在 AI-PM 侧的深化，不复述 SEM/MCP 侧 |
| IVP-RUNNER-HARNESS-DELEGATED-BOOTSTRAP-AMENDMENT-PROPOSAL-2026-12-15 | 同上（分支文件；main 上 NOT FOUND） | 被对照的设计基线（§12 逐项对照对象） |
| IVP-RUNNER-HARNESS-BOOTSTRAP-001 v0.2.0-draft.1 | 同上（分支文件） | RH-01–RH-08 开放问题清单 |
| SEM↔Runner↔Harness↔MCP Capability and Authorization Audit | `protocol/SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15.md`（本审计进行期间已按 mainline 工作流落 main @ `4c76663`，内容与分支版本逐字节一致） | F-01..F-06（MCP gateway 状态、TaskId-only REST 面、lease-bound 执行路径、身份缺口）；本审计不重复 MCP 仓库侧 |
| DEV-TASK-006 MCP Tool / REST API Parity | `docs/dev/reports/DEV-TASK-006-mcp-tool-api-parity-2026-12-08.md`（+2026-12-09 refresh） | 26 工具 parity 矩阵、G-1/G-2/G-3/G-6、权限映射、human-only red lines；本审计在 `b27d2cda` 复验其依然成立并增补 DEV-TASK-038-SECURITY-05 通道门事实 |
| linked-projects-integration-landscape-2026-12-07 | `docs/dev/reports/` | X-02 单一执行者不变量、X-03/X-04 MCP 就绪/安全；其 §7.3 SEM submit/claim P1 竞态候选在当前基线**已在源头关闭**（见 §7.1，本审计新增事实） |
| DEV-GOAL-001 current-state discovery / DEV-TASK-002 SEM integration discovery | **实际位于 `Idevance/dev-ai-om` `docs/dev/reports/`，不在任务书所写的 `Idevance/ai-pm`**（`ai-pm/docs/dev/reports/` 仅含 `AGENTS-PROTOCOL-REVIEW-2026-12-07.md`）；内容已读，路径差异如实记录 | 依赖图与 X-01..X-08 风险基线 |
| ai-pm `docs/architecture/server-execution-management/security-model.md` + `protocol-contracts.md` | ai-pm（设计基线） | ADR-SEM-21..26（lease/verifier-hash、service JWT、ticket `jti` 单次消费、idempotency）作为**设计层可复用原语**；文中明确"ratified target design constraints, not current implementation facts" |
| Owner-confirmed Execution Boundary | `docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md` | 三类完成事实不可混淆；MCP 是 submission 接受决策边界 |

## 4. Bootstrap Reference 现状

### 4.1 结论：**FAIL（能力不存在）**

当前 AI-PM 源码中**不存在任何 opaque bootstrap reference / ticket / nonce / 一次性兑换机制**：

- `git grep -i "bootstrap_reference"` 与 `git grep -i "bootstrap_ticket"`（`crates/ apps/ migrations/`）在 `b27d2cda` **零命中**。
- 无 reference→Task/Run 服务端映射表；`migrations/0001..0062` 中无任何 bootstrap/ticket/grant 表。
- 无任何以 reference 为输入的 API（REST 与 MCP 均无，见 §6）。

### 4.2 Task → Run → dispatch 真实调用链（全部为现状事实）

1. **Run 创建**：`TaskReadyHandler`（`crates/pm-infrastructure/src/outbox_handlers.rs`，blob `d6f5c0b2`）在 Task 行锁内：gate `status='ready'`（97–101）→ assignee 三分支（108–119，§47 已覆盖）→ 活跃 Run 存在检查（225–238）→ `insert_task_run`（248）。
2. **`insert_task_run`**（`crates/pm-application/src/run_dispatch/port.rs:13–53`）：`attempt_no = max(attempt_no)+1`（按 `run_kind='delivery'` 分轨，21–27）；**Run 创建即固定 `current_task_revision_id`**（29–37，Revision 指针 NULL 则 fail-closed 拒建）；INSERT `status='queued'`（39–52）。事件级幂等由 `uq_task_run_source_event` / `uq_task_run_active` 唯一约束兜底（outbox_handlers.rs:249–258，23505 冲突降级为幂等确认）。
3. **派发**：worker 第四循环 `dispatch_round`（`sem_dispatch.rs:51–86`，production-wired：`ai-pm-worker/src/main.rs:209–240`，§47 证实）→ `prepare_and_submit`（88–...）：锁序 project→run(`FOR UPDATE OF r SKIP LOCKED`)→task；复核候选态；dependency/product/`claimability_assessment` 门禁；**幂等键 `sem_request_id` 首提生成、事务内持久化、网络提交前 commit**（≈205–213）；**事务外**网络提交；受理后 CAS `UPDATE ... WHERE sem_request_id=$3 AND executor_kind IS NULL` 落账 `executor_kind='sem'`（≈252–266）。
4. **attempt 语义**：**attempt = `delivery.task_run` 行本身**。重试/重派发（B3-2 lease 丢失重试）**新建 task_run 行**（新 run_id、attempt_no+1；`lease.rs` isolate 路径注释与 `port.rs` 计数逻辑），即 **execution_id 天然随 attempt 变化**。`execution_id = task_run.id`（无独立映射列，`migrations/0060_sem_dispatch.sql` 头注释明确）。

### 4.3 可复用的签发/存储原语（PASS：原语存在）

| 原语 | 证据 | 与 Bootstrap Reference 需求的对应 |
|---|---|---|
| 256-bit 随机 token 生成 | `run_context.rs:63–71` `generate_lease_token()`（getrandom 32 字节 → hex） | 满足 amendment §3.1 "minimum 256 random bits" |
| 哈希存储、明文一次性返回 | `run_context.rs:74–81` `hash_lease_token()`（sha256 小写 hex）；lease 签发"明文只在这里返回，库内只存 sha256"（`claim.rs:148` 注释、910–913） | reference 库内可只存 protected representation |
| Client Registry 凭据签发/轮换 | `device_credential.rs:87–155`：`cpk_`+64hex、`FOR UPDATE` 行锁、单活跃凭据（`ActiveCredentialExists`）、`credential_issued_at`、租户审计只记 `key_hash_prefix`（134–145） | ticket/凭据签发台账模式 |
| 派发事务同事务落账 | `sem_dispatch.rs` prepare/commit 时序 + `outbox_handlers.rs` TaskReady 事务 | reference 可与派发决策同事务签发 |
| per-attempt 对象身份 | `port.rs:21–27` + B3-2 新建 Run | "reference 绑定单个执行实例 / 重试产生新 reference"的对象模型已存在 |

### 4.4 未满足项（须新增）

- reference 签发时点/事务（当前派发链无该步骤）；reference 存储表与状态机；SEM 侧 opaque 传输字段（协议变更，跨仓）；MCP 兑换 API（不存在）；并发兑换原子性（无对象可兑换——无机制可评，标 NOT VERIFIED/N-A）。

## 5. Delegated Execution Grant 现状

### 5.1 现有身份凭据清单（逐项，四类不得混淆）

| # | 身份/凭据 | 用途 | 证据 | 能否充当 Harness delegated identity |
|---|---|---|---|---|
| 1 | **LMMS 人类 JWT**（interactive） | 人类交互 MCP/REST 通道 | `auth.rs:211–277` require_bearer JWT 分支（JWKS 验签、`tid`/`sub` 必需、fail-closed）；`resolve_principal:312–360`（service token 拒绝 `IAM_PERM_3003`、跨租户 token 拒绝 `IAM_PERM_3004`、未知主体 provision 为 inactive） | **否**——是真人凭据；无人值守 Harness 不得使用（amendment §5 caller class 边界） |
| 2 | **`cpk_` Client Registry 设备凭据**（V-05-1/0049） | 长期机器客户端凭据（仅 `/mcp`） | `auth.rs:222–262`；`device_credential.rs:279–322` `resolve` 四项验证链（key_hash 命中 → `status='active'` → `credential_revoked_at IS NULL` → owner principal active）+ 租户由 device 行携带；每请求直查库、无缓存、无 fallback（auth.rs:225–228 注释）；权限真源=`granted_permissions` 列 | **否**——长期凭据、解析到 **owner principal**（凭据≠owner 本人，`caller.rs:97–104` 明确）；非 per-execution；无 task/run 绑定；无 expiry/jti；`is_runner` 仅为派发侧载体标志。amendment §5 明确禁止 generic device CPK 静默复用 |
| 3 | **内部 worker**（spawn） | 平台自派发执行 | `claim.rs:895–916` LeaseOwner::Worker；execution_mode=`spawn` | 否——平台内进程，非 Harness MCP caller |
| 4 | **Platform↔SEM service identity** | 平台→SEM 派发通道签名 | `sem_execution.rs` 头注释 + `sem_sdk_adapter.rs`（signing key/peer key/key id 装配，`InternalHttpAllowed`）；设计层 ADR-SEM-22（短时 JWT、5min 上限） | 否——服务间签名凭据，不是业务授权主体 |

**结论：不存在独立的 Harness executor identity，不存在 per-execution delegation。** `core.principal.kind` 值域（`0001_baseline.sql:1222–1229`，§47 证实）无 harness/delegated 种类；无 tenant 列。

### 5.2Grant 所需 claim 维度的现状判定

| Amendment §4.1 要求的 claim | 现状 | 判定 |
|---|---|---|
| issuer/audience | 无任何 MCP 调用级 token（cpk 是 opaque 静态凭据非 JWT） | 缺失 |
| tenant/project/task/run/attempt/execution 绑定 | 无（授权粒度=caller×project 可见性/成员资格；task/run 仅作 selector，见 §6.3） | **缺失（核心缺口）** |
| authorization_generation | 无授权代际概念。`lease_generation` 是 Run lease 代际（claim.rs:938–966 `COALESCE+1`），不是授权代际 | 缺失（lease_generation 可作参考模式） |
| operation allow-list | 仅权限码粗粒度（4 个 `PM_MCP_*`，`device_credential.rs:24–29`） | 缺失（须 operation 级） |
| delegating actor | 无。worker 审计"猜人回退"（`lease.rs:310–330`：project owner → 任意 active human → `DISPATCH_SERVICE_PRINCIPAL`），非显式委托人 | 缺失 |
| 非 human executor principal | 无 | 缺失 |
| runner_id / key 绑定 | MCP Client 通道有 `lease_client_id`（claim.rs:963–966，复合 FK `fk_task_run_client_tenant` 兜底租户一致）+ `devenv.device.is_runner` + `device_project_binding`；**但 SEM 通道 payload 无任何 principal**（§47 结构性证实）；Runner 在 AI-PM 侧无 key thumbprint 注册（注册归 SEM） | 部分（Client 通道）/ 缺失（SEM 通道） |
| issued_at/not_before/expires_at/jti | cpk 凭据有 issued/revoked 时间戳，无 expiry/jti | 缺失 |
| revocation/consumption state | cpk 撤销=即时（无缓存）；lease 撤销=终态+清 hash 原子（`run_executor.rs:103–107` 注释+实现）；ACP-07 授权撤销 CAS（acp06_07.rs:242–255） | 模式存在，对象缺失 |

### 5.3 最接近的既有授权记录：`delivery.task_run_execution_authorization`（ACP-07）

`acp06_07.rs:161–220 grant / 224–270 revoke / 283–find_valid_for_run`：`(tenant_id, project_id, run_id, interaction_id, authorized_by, reason, new_deadline_at, expires_at)` + `revoked_at` CAS 撤销 + 双向审计事件（`run.execution_authorized` / `run.execution_authorization_revoked`）。消费方：`recovery.rs:230`（EXISTS 有效授权检查）、`worker_command.rs:138`、`execution_read.rs:363`（读模型）。

**判定**：这是**schema 形状最接近 grant 记录**的既有机制（per-run、authorized_by、expiry、revocation、审计），但它授权的是 deadline 延期，不是 MCP 操作；不得按名复用（TASKID-audit §3.2 红线）。注意：`find_valid_for_run` 本身当前**零生产调用方**（全库仅定义处命中；recovery/worker_command 直接写 SQL 查表）。

### 5.4 签发凭据机制先例（in-repo 最强参考）

`crates/idevance-artifact-client/src/delegation.rs:14–21`：delegation token 固定 audience（"artifact-service"，编译期常量）、固定 purpose、**TTL 硬上限 300s / 建议 120s**、**单精确动作**（15 个 Action 枚举、无通配、调用方无法指定多余动作）、`caller_request_id`+`biz.request_hash` 指纹绑定、**目标绑定校验在签名之前 fail-closed**。这是仓库内已有的"audience+短时+单动作+绑定校验"签发机制学。（其生命周期台账/撤销双侧缺口由 §50 审计在 artifact 侧另案记录——教训可直接搬用。）

## 6. MCP API 对照表（`b27d2cda` 逐项复验）

26 个 MCP 工具注册于 `crates/pm-mcp/src/server.rs:74–581`，与 DEV-TASK-006 基线一致（tools.rs/server.rs blob 不变）。核心行：

| 能力 | 现状（精确证据） | 对照需求 |
|---|---|---|
| Task retrieval by `bootstrap_reference` | **不存在**。任何 API 均无该输入 | 缺失 |
| Task retrieval by taskId（selector） | MCP `pm_get_task_context` 需 `project_id`+`task_ref`（tools.rs:78–83）；REST `GET /v1/pm/tasks/{task_id}` 服务端解析 project（`pm_tasks.rs:21,40–48`）+ `require_task_project`（support.rs:257–268：tenant+task→project→`require_project_visible`，不可见/跨租户=404） | REST 面是 taskId-only 读取的最强现有基础（capability-audit F-02 复验成立），**但接收原始 Task ID，不是 reference 兑换面** |
| 单独认证的 Delegated Grant | 不存在（§5.1） | 缺失 |
| Grant↔Reference 一致性校验 | 不存在（无对象） | 缺失 |
| 阻止 Harness 换 task_id 读其他 Task | **部分**：授权来自 caller 身份（tenant + project 可见性/成员），不来自 token scope。一个持有效 caller 凭据的进程可遍历其 owner 可见范围内任意 task_id（命中即返回）。无 per-execution 资源绑定 → 无法阻止"同一凭据下换 selector" | **缺口（P1 级设计前提）** |
| 阻止 Harness 调用审批/确认/发布/管理员 | **PASS（现状）**：human-only 工具 `pm_confirm_document_proposal` / `pm_veto_document_revision` 虽仍注册于 MCP 且权限映射到 `PM_MCP_DOCUMENT_WRITE`（auth.rs:610–611），但工具层 **Default Deny 机器凭据**：`ensure_human_decision_channel`（caller.rs:105–112）仅放行 `auth_mode ∈ {interactive, off}`；cpk=`client_credential` → Forbidden（tools.rs:530–533、558–559，DEV-TASK-038-SECURITY-05）。文档确认/veto 的正式人工决策只走可信 REST/UI（auth.rs:602–605 注释红线）。**注意**：权限码映射表不是 human-only 边界的权威模型，新 grant allow-list 设计不得以它为准 |
| 保留人类交互通道与无人值守通道分离 | 现状天然两类（LMMS JWT interactive / cpk machine）；第三类 harness_delegation 不存在，无混淆现状 | 结构可扩展；新增第三类时必须延续 `ensure_human_decision_channel` 的 Default Deny 语义 |
| Claim / lease / progress / result | `pm_claim_task`（Model A，tools.rs:514 注册）、`pm_get_run_context`/`pm_report_progress`/`pm_submit_result` 全部 lease-gated：`verify_row`（run_context.rs:125–160）= token hash 相等（NULL→Forbidden）+ **generation 双验证（T2：旧 generation 永不授权）** + status∈{claimed,running} + lease 未过期 + **deadline 优先（T3）** | 这是"每次业务操作都校验"的现成形态 |
| Submission status | `pm_get_submission_status` 直查 inbound event（DEV-TASK-006 #2，无 REST 面） | 维持 |
| Audit attribution | `governance.audit_log` 五身份列（actor_id/actor_identity_id/actor_client/actor_auth_mode/claimed_device_id，`lease.rs:369–395` audit_run_as）；MCP 路径显式 actor（T-088/T-021a）；worker 路径猜人回退（§5.2） | 显式委托人 attribution 需新增 |

**MCP 传输面补充事实**：`/mcp` 有 DNS-rebinding Host 白名单（`mcp_hosts.rs`，loopback 默认、只增不减、无清空开关）；SSE query-token fallback 仅限 `/v1/pm/events/stream` 单端点（auth.rs:689–706）。

## 7. Grant 生命周期与并发安全

现状无 grant 对象；以下评估**现有最相邻机制的数据库级并发属性**（它们是 grant 实现将继承的工具箱），全部为源码事实：

### 7.1 领取/提交竞态（更新既有结论）

- claim 候选 SQL（`claim.rs:344–357, 364–381, 444–454, 463–...`）**全部含 `r.sem_request_id IS NULL` 排除** + `(executor_kind IS NULL OR executor_kind <> 'sem')` + `FOR UPDATE OF r SKIP LOCKED` + 领取 CAS `WHERE status='queued'`（938–966）。**DEV-TASK-002 §7 的"SEM submit-in-flight vs MCP claim"P1 竞态候选已在源头关闭**（幂等键持久化即从候选集排除），并有确定性测试 `model_a/b_cannot_claim_run_while_sem_submit_is_blocked`（tests/sem_dispatch.rs:627–633，断言于 submit 阻塞期间 Model A/B 均不可领取）。
- 事件级幂等：`uq_task_run_source_event` / `uq_task_run_active`（outbox_handlers.rs:249–258）。
- 重领（B3-1）= 新 token + `lease_generation COALESCE+1` + deadline `COALESCE` 不重置（claim.rs:938–966）；**旧 token/旧 generation 双双 Forbidden 有测试**（c19，见 §9）。
- 失联隔离：`isolate_started_run`（lease.rs:60–103）终态 + **清 `lease_token_hash`** + failure 行 + run event 同事务；终止收尾 `record_termination`（run_executor.rs:107–171）条件 UPDATE 先到先得 + 清 hash = **「撤销凭据」动作原子落库**（103–105 注释明示）。
- 续租：`renew_lease_by_token`（run_context.rs:670–717）单事务、`lock_lease`=`FOR UPDATE OF r`（180–188）、token+generation 双验证、审计同事务。
- 凭据并发：`device_credential.rs` issue 用 `FOR UPDATE` + 单活跃规则（90–118）；revoke 幂等 CAS `credential_revoked_at IS NULL`（186–...）；resolve 无缓存 → 撤销即时全通道生效。
- ACP-07 授权：grant 同事务审计；revoke CAS `revoked_at IS NULL`（242–255）。

### 7.2 对照 amendment §4.2 八阶段可复用性

| 阶段 | AI-PM 侧现状 |
|---|---|
| Dispatch（含 reference 落库） | 事务模板存在（prepare_and_submit / TaskReady），**缺 reference 写入步骤** |
| SEM binding | 跨仓（SEM 侧既有审计管辖）；AI-PM 只能从 SEM 快照读 `binding_epoch/runner_id`（sem_execution.rs `SemExecutionSnapshot`，bind 之后才有值） |
| Authorize（独立验证 Runner key） | **AI-PM 侧无 Runner key 注册**（Runner 注册/信任归 SEM）→ 须新增 AI-PM Runner trust 记录或复用 `devenv.device`（is_runner）+ 新 key thumbprint 列 |
| Ticket（一次性、短时、绑定） | 设计层 ADR-SEM-23 已有完整 ticket/jti 模式；实现不存在 |
| Redeem（Runner 直连 AI-PM、PoP） | 不存在；`/mcp` cpk 通道是唯一机器凭据面 |
| Inject | 不存在（Runner/Harness 侧职责） |
| Use（每调用校验） | **verify_row 形态现成**（token+generation+status+expiry+deadline fail-closed） |
| Revoke | 模式现成（清 hash/终态 CAS/无缓存即时） |

### 7.3 判定

并发安全原语（行锁、SKIP LOCKED、CAS、唯一约束、generation、hash 存储、无缓存解析）**全部存在且经测试**；"仅应用层 if 判断"的反例不存在于这些路径。**但没有任何 grant/reference 生命周期对象可供评估**——amendment §4.2 全部八阶段在 AI-PM 侧的实现状态：Dispatch=部分、Authorize/Ticket/Redeem/Inject/Use=不存在、Revoke=模式存在对象缺失。

## 8. Dispatch 内容边界

**全部为 `b27d2cda` 源码事实（与 TASKID-audit §2.1 一致并按新基线复验，blob `3d320513` 不变）：**

1. `correlation_id` **仍被赋值为 `task_id`**：`sem_dispatch.rs:231` `correlation_id: Some(task_id)`（派发路径）；释放路径 `correlation_id: Some(run_id)`（:614）。
2. **Task title/description 进入 Runner-facing payload**：`sem_dispatch.rs:213–218` `let mut prompt = format!("# {}\n", title); if let Some(description)...push_str(&description)`；经 `SemExecutionRequest.prompt_body`（223–232）→ `sem_sdk_adapter.rs:153–158` 逐字映射为 SEM SDK `Prompt{content_type, body}`。
3. `SemExecutionRequest` 结构（`sem_execution.rs:22–46`）**无 bootstrap reference 字段、无任何 principal 字段**；`runner_capabilities` 恒 `Vec::new()`（sem_dispatch.rs:228）。
4. `execution_id = run_id`（非 Task ID）；`harness_profile="codex"`、`supervision_mode="unattended"`（25–31 常量）。
5. **Runner 是否接触业务内容**：当前 wire 上 Runner 经 `prompt.body` 收到 Task title+description（IVP-SEM-RUNNER-DATA-001 §5.4 传输它；SEM/Runner 侧实现边界由既有审计管辖）。**opaque bootstrap reference 传输路径不存在**（§4.1）。
6. `correlation_id` 不承担授权（授权发生在 AI-PM 门禁层与 MCP caller 层；SEM 202 受理显式声明"不等于 Runner 绑定或 Harness 启动"，sem_execution.rs:6–12）。

**判定**：与 Owner-confirmed boundary（Runner 不得接收/转述业务 Task 内容）**不兼容**——这是 RH-01B 的既证事实，本审计按新基线复核维持 BLOCKED 结论。

## 9. 测试覆盖矩阵（测试源码存在性；执行=NOT EXECUTED；`b27d2cda` 无 CI run）

| amendment §7 负向类 | 现有最相邻测试 | 覆盖判定 |
|---|---|---|
| 1. Reference 无 Grant 不可取 Task | 无对象 | **缺失** |
| 2. Grant 无 Reference 不可选他 Task | 无对象 | 缺失 |
| 3. Reference A + Grant B 拒绝 | 无对象 | 缺失 |
| 4. 错 tenant/project/task/run/attempt/execution/generation | lease 侧等价物存在：`c19_reclaim_invalidates_the_old_token`（run_context.rs:846–918：旧 token Forbidden、**新 token+旧 generation Forbidden**）；`acp466_composite_fk_rejects_cross_tenant_binding`（device_credential.rs:296）；`execution_authorization_cross_tenant_hidden`（apps/pm-api/tests/execution_authorization_channel.rs:416） | **部分（lease/授权记录侧）；grant/reference 侧缺失** |
| 5. 过期/撤销/重放/stale generation | `c5_c6_c7_c17_c28_lease_rejections`（429–585）、`c10_c15_renewal_rejects_wrong_and_expired_tokens`（685–759）、`c80_expired_lease_does_not_land_a_row`（delivery.rs:661–679）、`acp460_issue_once_revoke_then_rotate`（92）、`acp465_resolve_validates_all_four_conditions`（143） | **部分（同上）** |
| 6. 错 Runner key / binding_epoch / executor | 无（AI-PM 无 Runner key 校验） | 缺失 |
| 7. Harness grant 不可列举/读取他 Task、不可 claim 无关 Task、不可人工审批 | **工具层通道门**：confirm/veto Default Deny（tools.rs:530–533,558–559）+ caller_ctx.rs（§47：executor 缺失→error 无 human fallback） | 部分（human-only 门有源码+测试）；grant 级缺失 |
| 8. Human pass-through 不可替代 Harness grant | 无对象 | 缺失 |
| 9. SEM 不可解析 reference | 无对象（且 SEM 不持有 reference） | 缺失 |
| 10. Runner 零 Task 内容 | **反证存在**：`prompt_body=title+description`（§8）——现状违规，非测试缺失 | 现状不满足 |
| 11. 凭据不入 prompt/argv/workspace/env/log | 无 grant 对象；既有红线只在设计文档（security-model §4） | 缺失 |
| 12. 兑换幂等/无重复授权 | `dispatch_round_reuses_request_id_after_submit_failure`（sem_dispatch.rs:209，幂等键复用）；`c23_concurrent_renewals_are_monotonic`（760）；`c16_dual_entry_concurrency_keeps_one_active_run`（816） | 部分（模式）；兑换语义缺失 |

并发专项（§7.1）：`model_a/b_cannot_claim_run_while_sem_submit_is_blocked`（627–633 + 共享断言 476）。

**CI/执行证据边界**：以上均为**测试源码存在**。`b27d2cda`（docs-only）无 workflow run；代码内容与 `44bd2be6`（#55 merge，经 PR CI）逐字节一致。本审计未执行任何测试；不得将测试源码存在描述为测试已通过。

## 10. 风险与缺口清单

| ID | 级别 | 内容 | 证据 |
|---|---|---|---|
| HDA-01 | **P1（实现门槛）** | Bootstrap Reference 全链路不存在：无签发、无存储、无兑换 API、无 SEM 传输字段 | §4 |
| HDA-02 | **P1（实现门槛）** | Delegated Execution Grant 全链路不存在：无 harness executor identity、无 per-execution 授权对象、无 allow-list、无 generation、无 grant 级撤销 | §5 |
| HDA-03 | **P1（boundary）** | 派发 payload 违反已确认边界：`prompt_body=# title\n description` + `correlation_id=task_id`；与新架构不兼容，启用 SEM→Runner 前必须移除 | §8 |
| HDA-04 | P1（跨仓） | AI-PM 侧无 Runner key 信任注册（Runner 注册归 SEM），two-stage 兑换的 PoP 无 AI-PM 侧验证对象 | §7.2 |
| HDA-05 | P2 | caller 级授权 vs execution 级授权缺口：同一有效凭据可遍历 owner 可见范围内任意 task_id（无 per-execution 资源绑定）。这不是新漏洞（所有现有 caller 本就如此），但令 grant 设计成为**必要前提**而非增强 | §6.3 |
| HDA-06 | P2 | worker 审计 actor"猜人回退"（owner→任意 human→service principal）；无人值守派发路径的 delegating actor 归因非显式，不满足 amendment §6 审计要求 | §5.2/§6 |
| HDA-07 | P3 | `MCP_TOOL_PERMISSIONS` 仍把 human-only confirm/veto 映射到 `PM_MCP_DOCUMENT_WRITE`（auth.rs:610–611）——实际门在工具层通道判定；权限码表不是 human-only 边界的权威来源，易误导后续基于权限码的 grant 设计 | §6.5 |
| HDA-08 | P3 | `find_valid_for_run`（acp06_07.rs:283）零生产调用方（recovery/worker_command 直接查表）；死代码会误导复用判断 | §5.3 |
| HDA-09 | 观察 | SEM 释放路径 `correlation_id=run_id`（:614）与派发路径 `=task_id`（:231）语义不一致，迁移 opaque reference 时须统一裁决 | §8 |

**无 P0。** RH-01/RH-05 的阻断性质是"能力不存在 + 边界违规未修"，而非"存在可利用的授权绕过"：现有每条执行通道仍独立校验 caller（§47 P2 结论继续适用，且非本审计升级项）。

## 11. 最小新增 API / Schema / Service 设计建议（不实现；供 Owner/provider-owner 裁决）

原则：**AI-PM 唯一 issuer 与最终校验方；DB-backed opaque token（cpk 同族）优先于 JWT**——AI-PM 本就逐请求查库（cpk 先例），自签自验的 opaque grant 免去密钥分发/audience 配置面，且与 §7 全部并发原语天然契合。

1. **新表 A `delivery.execution_bootstrap_reference`**：`id, tenant_id, project_id, task_id, run_id, attempt_no, authorization_generation, reference_hash(sha256), status(issued/revoked), expires_at, revoked_at, delegating_actor_id, grant_id FK, created_at`。签发事务 = 派发决策事务（`prepare_and_submit` 门禁通过后 / 或 TaskReady），与 `sem_request_id` 同一事务窗口；**每次新 attempt（新 run 行）签发新 reference**——对象模型现成（§4.2）。
2. **新表 B `delivery.execution_grant`**：`id(=jti), reference_id FK, tenant/project/task/run/attempt, authorization_generation, allow_list text[]（operation 级枚举，非 PM_MCP_* 权限码——HDA-07 教训）, delegating_actor_id, harness_executor（新 principal kind 或 client identity 列）, runner_device_id + runner_key_thumbprint, not_before, expires_at, revoked_at, status`。形状参照 `task_run_execution_authorization`（§5.3）但语义独立、不复用其表。
3. **新端点 C（兑换）**：`POST /internal/execution-grants/redeem`（或 MCP 独立面）：入参 one-time `bootstrap_ticket`（hash 存储、`consumed_at` CAS 置位 = 单次）+ Runner key PoP（AI-PM 自有 Runner trust 注册，HDA-04）；原子性直接复用 §7.1 工具箱（`FOR UPDATE` + 唯一约束 + CAS）。ticket 形状参照 ADR-SEM-23 设计与 `delegation.rs` TTL 上限先例。
4. **新端点 D（MCP 兑换读取）**：`smark_get_task({bootstrap_reference})` → 服务端 resolve reference_hash → **grant 五重匹配校验**（tenant/project/task/run/attempt + generation + allow_list + expiry + runner/executor 绑定），校验形态照抄 `verify_row`（token+generation+status+expiry+deadline）扩展为 tuple 匹配；失败一律 NotFound/Forbidden 不泄漏存在性（amendment §3.1）。
5. **每调用强制**：grant 校验挂入 pm-mcp caller 层（现有 `ensure_member`→`authorize` 链之前或并行），第三 `auth_mode="harness_delegation"`；`ensure_human_decision_channel` 现有 Default Deny 天然拒绝新通道调用 confirm/veto（caller.rs:106–107 仅 interactive/off）——该红线自动延续。
6. **审计**：新路径强制显式 `AuditActor`（走 `audit_run_as` 五列路径），**禁用猜人回退**（HDA-06）；记录 delegating actor + harness executor + runner + generation + 操作 + 决策。
7. **Dispatch 修改（E 项修复）**：`SemExecutionRequest` 增加专用 opaque reference 字段；删除 `prompt_body` title/description 构造（sem_dispatch.rs:213–218）与 `correlation_id=Some(task_id)`（:231，与释放路径 :614 一并统一，HDA-09）；协议侧变更走 IVP-SEM-PLATFORM-001 / IVP-SEM-RUNNER-DATA-001 provider-owner 修订。
8. **明确不做**：不复用 ACP-07 表/名字；不改 cpk 语义；不把 `lease_generation` 冒充 `authorization_generation`；不往 Bootstrap Prompt/argv/env 放任何凭据。

## 12. 与 RH-01 / RH-05 提案逐项对照（amendment 基线）

| Amendment 条款 | AI-PM 现状支撑 | 差口 |
|---|---|---|
| §1.1 SEM 不存/不解析 Task ID | AI-PM 是 Task ID 源头；现状把 task_id 放进 `correlation_id`（违规方在 AI-PM） | **须修（HDA-03）** |
| §1.2 opaque bootstrap_reference 签发/绑定 | 签发事务模板+per-attempt 身份+hash 存储原语齐备 | 缺表/缺步骤（HDA-01） |
| §1.3 reference=selector 非授权 | 无 reference 对象；REST task 读取授权=caller 级 | 兑换面+grant 校验（HDA-01/02） |
| §1.4 per-execution Grant 绑定 tuple+generation+Runner+allow-list | verify_row/generation/CAS 模式齐备；task_run_execution_authorization 形状参照 | 缺对象全链（HDA-02） |
| §1.5 two-stage Runner-bound ticket | 一次性凭据模式（cpk/hash/CAS）齐备 | Runner key 信任注册缺失（HDA-04）；端点缺失 |
| §1.6 MCP 转发、AI-PM 每操作授权 | pm-mcp caller 授权链+verify_row 形态现成 | grant 挂接点缺失 |
| §1.7 人类 pass-through 与无人值守分离 | 现有 interactive/client_credential 两类 + human-only 通道 Default Deny | 第三 caller class 新增（低阻力） |
| §3.4 reference 可重复读、非一次性 bearer | 无对象 | 设计落到表 A status 语义 |
| §4.3 allow-list 排除清单（审批/确认/发布等） | 工具层 Default Deny 已阻断机器通道 confirm/veto | allow-list 须 operation 级（勿用权限码表） |
| §6 审计 attribution（delegating actor 等） | audit_log 五列 + 显式/猜人双轨 | worker 路径须强制显式（HDA-06） |
| §7 十二项负向 conformance | §9 矩阵：部分等价物（lease/凭据/授权记录侧） | grant/reference 十项缺失 |
| §9 实现门槛（provider-owner 批准/G-1/非生产验收） | — | 全部未关（维持 RH-01/RH-05 BLOCKED for implementation） |

## 13. 最终结论

| 问题 | 判定 |
|---|---|
| 1. AI-PM 当前是否具备签发 Bootstrap Reference 的能力 | **FAIL**（能力不存在；可复用原语 PASS：256-bit token+hash 存储+事务模板+per-attempt 身份） |
| 2. AI-PM 当前是否具备签发和验证 Delegated Execution Grant 的能力 | **FAIL**（能力不存在；cpk 签发/撤销/四项 resolve、verify_row 每调用校验、授权记录形状等先例 PASS） |
| 3. 可复用机制 | **PASS**：token 生成/哈希、Client Registry 凭据全生命周期、lease verify/claim CAS/generation、execution_authorization 形状、artifact delegation 签发机制学、audit 五列、幂等键模式（§4.3/§5.2/§7） |
| 4. 必须新增 | §11 全部 8 项（表 A/B、端点 C/D、auth_mode、每调用强制、审计显式化、dispatch 修复） |
| 5. 阻止 RH-01/RH-05 进入实现的 P0/P1 | **无 P0；P1×4（HDA-01..04）**，其中 HDA-03 为现状边界违规（启用新架构前必修） |
| Dispatch 内容边界 | **FAIL**（title/description+task_id 仍出 AI-PM 边界） |
| Human-only 隔离现状 | **PASS**（通道 Default Deny；但权限码映射表误导性=HDA-07） |
| 并发安全原语 | **PASS**（行锁/SKIP LOCKED/CAS/唯一约束/generation/hash 存储/无缓存解析，均有测试源码）；grant 对象本身 NOT VERIFIED（不存在） |
| 未验证项汇总 | 一切运行时行为（并发复现、端到端兑换、SEM/Runner/MCP 侧实现）、`b27d2cda` CI（docs-only 无 run）、find_valid_for_run 死代码是否有未来接线计划 |

## 14. 是否允许进入实现阶段

**建议：不允许立即进入实现。** 维持 RH-01/RH-05 **BLOCKED for implementation**（与分支 TASKID-audit §7 处置一致）。

**允许并建议的下一步（按序）**：
1. **Owner 对 amendment 设计基线的 provider-owner 追认**（AI-PM/SEM/Runner/MCP 四方 ratification）——当前仅是 working direction。
2. **AI-PM 侧批准 §11 Schema/端点/服务设计**（provider-owned API 设计稿先行，可建 Draft 协议修订），特别是：opaque grant 选型（DB-backed vs JWT）、Runner trust 注册归属（AI-PM `devenv.device` 扩展 vs 新表）、allow-list 枚举定稿。
3. **HDA-03 修复任务化**（dispatch payload 去 Task 内容化）——它同时是 SEM no-Task-ID 边界的合规前提，可与 reference 字段引入合并为一个跨仓协议修订（IVP-SEM-PLATFORM-001 / IVP-SEM-RUNNER-DATA-001 修订 + amendment §9 门槛核对）。
4. 实现授权须另行显式批准（含 §9 测试矩阵中 grant/reference 十项缺失负向用例的先行为测试设计），且不启动 MCP Phase 2/3。

**需要 Owner 决策的事项**：(a) amendment 四方 ratification 时间表；(b) grant token 形态（推荐 DB-backed opaque，理由 §11）；(c) Runner key 信任注册归属（推荐 AI-PM 自有注册，SEM 注册仅作输入）；(d) allow-list operation 枚举定稿（amendment §4.3 候选）；(e) HDA-03/HDA-09 的协议修订归属（建议合并为单一 SEM payload 修订）；(f) 分支 `docs/runner-bootstrap-prompt-contract-2026-12-15` 上的 amendment / IVP-RUNNER-HARNESS-BOOTSTRAP-001 / SEM-TASKID-AND-HARNESS-DELEGATION-AUDIT 三份文件何时按 mainline-only 工作流落 main（第四份必读文件 SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT 已于本审计期间落 main @ `4c76663`）。

## 边界声明

只读审计：未修改 Idevance/ai-pm、Idevance/sem、任一 Runner、Idevance/mcp 的任何源码/migration/协议/PR/凭据；未执行测试、服务、数据库或生产调用；未签发任何 Grant/reference/ticket；未改变任何文档或协议的批准状态。全部源码引用可在 `b27d2cda` 逐行复核；未验证项均如实标注。
