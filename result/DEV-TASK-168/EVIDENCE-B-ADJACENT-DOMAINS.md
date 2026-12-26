# EVIDENCE B — Goal-chat 邻接域源码证据包（DEV-TASK-168 设计输入）

## 0. 基线与方法

| 项 | 值 |
|---|---|
| 目标仓库 | `D:/projects/ai-pm`（Rust workspace） |
| 分支 / 固定提交 | `master` / `a226774d64a5c0af5de09beeec98c89343aa85c7` |
| HEAD 核验 | `git rev-parse HEAD` = `a226774d64a5…`（与固定提交一致） |
| 工作区核验 | `git status --porcelain` 仅有 8 个未跟踪的 `.log` / `.workbuddy/…` 临时项，**无任何已跟踪文件被修改**；下文每个引用文件另以 `git diff --quiet a226774d -- <path>` 逐一确认返回 0 |
| 迁移面 | `migrations/0001_baseline.sql` … `0082_team_application.sql`（全仓唯一迁移目录；`find` 未见第二处） |
| 取证方式 | 只读：Read 工具读文件、`rg -n` 检索、`git rev-parse a226774d:<path>` 取 blob SHA。未执行任何写操作、构建、测试或数据库访问 |

**标注约定：**
- **VERIFIED** = 直接读到源码 / SQL 文本。
- **INFERRED** = 由已读文本推导的运行时后果，未经运行验证（本任务禁止跑测试与数据库）。
- **UNKNOWN** = 按所列检索式未找到，见文末「证据边界」。

**范围边界：** Goal-chat 自身内部（`crates/pm-application/src/goal_chat/*`、`goal_chat.*` 表、worker 的 Goal-chat 循环）由 EVIDENCE A 覆盖，本包仅在说明「邻接域如何被 Goal-chat 消费」时引用，不重复展开。本包只陈述现状，不提设计建议。

### 关键文件 blob SHA（全部 VERIFIED，工作区与固定提交逐文件比对一致）

| 文件 | blob SHA |
|---|---|
| `crates/pm-application/src/team_llm_catalog.rs` | `996c14e08926509ebd49fdf5e7e88eb28ddde4e3` |
| `crates/pm-application/src/team_llm.rs` | `33d926104943f8b3672ef46709e5147541d4de6d` |
| `apps/pm-api/src/team_llm_catalog.rs` | `09bce9e4bd2502cdbd8ee0dd7b28798184354a23` |
| `apps/pm-api/src/team_llm.rs` | `cdeae2350cfb1da110dbff959c09c93e16abaadc` |
| `apps/pm-api/src/team_llm_guard.rs` | `488232029c4bf1a3ed27e78dd04d0ffb39405cd8` |
| `migrations/0001_baseline.sql` | `6f1e9e59a4a539a26bf83d1826c48ddaf9fea566` |
| `migrations/0018_team_llm_catalog.sql` | `c510a437a73aed8238e6bbf2b69580cabe739038` |
| `crates/pm-ai/src/analysis_model.rs` | `7e6b03dc0d063a374cdbc5373bb3e124465cf844` |
| `crates/pm-ai/src/call_record.rs` | `972d1a0d8f92dd54d05231d82c5f1ac31ef45287` |
| `crates/pm-ai/src/conversation_model.rs` | `287a0883782008d779b587594aaee370ec72276c` |
| `crates/pm-ai/src/model.rs` | `be927e3cd663f701cbf967d3b5aaf54bd3b14068` |
| `crates/pm-application/src/authz.rs` | `4770017178e6d415388560dfa1a1463f2afc99cf` |
| `crates/pm-application/src/actor.rs` | `9df10bb503f3c850f5d813e17d7c4837de058362` |
| `crates/pm-domain/src/ai_role.rs` | `007d2a9f28731ebaef039c5b9e40606cdee86d85` |
| `crates/pm-application/src/ai_roles.rs` | `80aa8fc4dc50cee4096c61f651ca066e2b26aa6b` |
| `crates/pm-application/src/ai_interaction_envelope.rs` | `416ad8ab9b881b736000b014deb6b8bf6850dc90` |
| `crates/pm-infrastructure/src/outbox_handlers.rs` | `724bf31d8a3fcf991c5aeed32cf9df9bff2bc123` |
| `migrations/0041_agent_registry.sql` | `7b13d0e128acacdf41f4fd06e2ffce251554c05e` |
| `crates/pm-application/src/pm_write/support.rs` | `286c29d72ed94bce5aa0e621fd9397cdfe5d056d` |
| `crates/pm-application/src/pm_write/audit.rs` | `1a8814d8794120979e4cc55899f8bb2081ab6242` |
| `crates/pm-application/src/caller.rs` | `ee4676ec82072511d3a8275dc8657f3ced79bb4b` |
| `crates/pm-application/src/device_credential.rs` | `a2bf0312b28cfb922c3d788f59ad142ac13fc0a0` |
| `crates/pm-application/src/bootstrap.rs` | `7706d264823cb130ed81b3695d224fee161c1c64` |
| `crates/pm-application/src/project_member.rs` | `3016131a460978db86265f60ab66fe0d2c53e1a4` |
| `crates/pm-application/src/approver.rs` | `8b7e9e8272f038e20de018c6e8cda300f45190a3` |
| `crates/pm-application/src/run_context.rs` | `abb48b2c577347e42089a32028d4b7b645147800` |
| `crates/pm-application/src/run_dispatch/mod.rs` | `93767923371d419afe2f9e44d3ef1e3cbedfd86d` |
| `crates/pm-application/src/run_dispatch/claim.rs` | `d825a1b1bc1bc51ca11c1bd4ec8f5ff4ba2ab379` |
| `crates/pm-application/src/run_dispatch/lease.rs` | `946c0dcf351a9f5c1fab3d72ade30caa747e0141` |
| `crates/pm-application/src/recovery.rs` | `ce9ddcffd6dc82cdfa31999a93ff67695383ca8d` |
| `crates/pm-application/src/review/worker.rs` | `91ec3f4e301dec052e2d79ee0417aef9b5de475d` |
| `crates/pm-application/src/run_cleanup.rs` | `b3b7815bbb7907f20312fdcfa6c59b14831f543c` |
| `crates/pm-application/src/workspace_reclamation.rs` | `3eb3d71d0e5d89e1bb164aaaaa6f99d9a039c03d` |
| `crates/pm-application/src/docproc_service.rs` | `b1619a5dfd5726a8f29effaa50a610a24f44d921` |
| `crates/pm-application/src/knowledge_write_coordinator.rs` | `162afc999998473429450d0c788d50f08deaa94b` |
| `crates/pm-application/src/outbox.rs` | `83470b8ca28321f3b2b552a89d49a370c8bd347e` |
| `crates/pm-application/src/goal_chat/mod.rs` | `142533750b448e6cbb3b8e14869c1ba14b9d82b2` |
| `crates/pm-application/src/goal_chat/orchestration.rs` | `7d92b21de74d0e27d759d36ab651e01a44b93f5b` |
| `crates/pm-application/src/goal_chat/execution.rs` | `2c065b752e5906f736069f84772b664ce042416d` |
| `crates/pm-application/src/goal_chat/refresh.rs` | `6b9d52cb8dd9ddd8102a5d4c06e5ecf72b2aa5cf` |
| `crates/pm-application/src/goal_chat/lifecycle.rs` | `90e3b6941925f845929673e1e0f50f630d369e16` |
| `crates/pm-infrastructure/src/outbox.rs` | `b15f9e990ec9eab658734da0bed72ff208954375` |
| `crates/pm-infrastructure/src/outbox_worker.rs` | `7578ec703144cbb16040f72ebf98ed85ff45ee94` |
| `crates/pm-infrastructure/src/job_queue.rs` | `47760472c8bb79c12aac1dd76b0cc95aea25d4bf` |
| `crates/pm-infrastructure/src/repo_cognition.rs` | `4c25f312ad21d3e0d5ddccc9effc360b8f9d164e` |
| `crates/pm-domain/src/task.rs` | `ba37c5f082b99a99ed13d51899b646f44a85f333` |
| `crates/pm-ai/src/openai_adapter.rs` | `3109f3988772a096d3b8af3d2f9f1527eac019f1` |
| `apps/pm-api/src/auth.rs` | `e5fa593f75307236aa72e7f314e931fa5f9bbb62` |
| `apps/pm-api/src/support.rs` | `c37434648639940d4521f07d698525a155bbd835` |
| `apps/pm-api/src/pm_goal_chat.rs` | `5fb714c51b4a559aa7e5278d955b15c645934888` |
| `apps/pm-api/src/pm_cognition.rs` | `5cb53c95e0fa69f2ec2549afd4117f1cf4a7b81d` |
| `apps/pm-api/src/ai_roles.rs` | `470474d31a5ac4984febfd99c1b3cd4a48d26b57` |
| `migrations/0013_task_run_event.sql` | `bec35e8e03f9dc36db3f8484a05fad19f6694ef9` |
| `migrations/0016_docproc_domain.sql` | `5a1691b3f3d52c18c619b8f70e2112f8f3d189a9` |
| `migrations/0038_org_model_phase1.sql` | `2c02b885dcaa2437b038c453e1dc238985e31837` |
| `migrations/0040_product_membership.sql` | `9c35fe4d1f5e99d3e2ac4752e567792c4beadc19` |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` |
| `migrations/0047_product_link_withdraw.sql` | `0307fc96b553151bdeb91098cd2f03927f988121` |
| `migrations/0054_task_run_cleanup_claim_fencing.sql` | `513b809d7624b4cc9ed13ac60db11de428a21238` |
| `migrations/0055_workspace_reclamation_ledger.sql` | `7cebbd0ec7c1633598da9f7c5164a9cc87fd6f51` |
| `migrations/0058_external_commit_adoption.sql` | `c75380201e71d98694c7a4928e2aeae1815a227a` |
| `migrations/0063_team_project_ownership.sql` | `9aa154f7efa2ee980b3b0c63d05494199dc0bb8c` |
| `migrations/0067_retire_kb_pc_projc.sql` | `7be2e92c6b4fdef18117dba79e2cae90d34cead2` |
| `migrations/0075_team_device_credential.sql` | `5efc652094ae6dbf4490b526738de8f06376e801` |
| `migrations/0076_goal_chat.sql` | `bca43e19620469df75e162d127a29d7249237d35` |
| `migrations/0078_goal_chat_domain_context.sql` | `d5c3439ed732447c33674a42688c1a8d1f3cec9c` |
| `migrations/0079_task_owner_execution_context.sql` | `8f8a9432f4c09d15457cad005026cb10477a8f83` |
| `apps/ai-pm-worker/src/main.rs` | `9b249ced014b6f222cfa90b0d910a4e99d9f25b1` |

---

## §1 Project AI Role 目录

### 1.1 分类与预置 key（VERIFIED）

`crates/pm-domain/src/ai_role.rs`（blob `007d2a9f…`）：

- **管理分类 `AiRoleCategory`**（`:15-24`，snake_case 序列化，共 **8 类**）：`management`、`product`、`knowledge`、`architecture`、`design`、`engineering`、`quality`、`governance`。注释 `:12`：「Catalog 八类；V1 首批只播其中四类」。
- **预置 role key `AI_ROLE_TEMPLATE_SEED_KEYS`**（`:59-65`，共 **5 个**）：`project_manager`、`requirement_analyst`、`architect`、`developer`、`tester`。
- **不可禁用 `AI_ROLE_UNDISABLEABLE_KEYS`**（`:69`）：仅 `project_manager`。
- 模块注释 `:4-6` 强调：本分类是「Role 模板的管理分类」，与 `core.project_member.role` 的语义分离，不得混用。

预置模板种子（`migrations/0001_baseline.sql:10140-10144`）：

| role_key | name | category | `capabilities.capabilities` |
|---|---|---|---|
| `project_manager` | AI Project Manager | `management` | `task_scheduling`、`progress_tracking`、`risk_escalation` |
| `requirement_analyst` | Requirement Analyst | `product` | `requirement_extraction`、`acceptance_definition` |
| `architect` | Solution Architect | `architecture` | `architecture_design`、`tech_decision` |
| `developer` | Developer | `engineering` | `code_implementation`、`debugging` |
| `tester` | QA Engineer | `quality` | `test_design`、`failure_judgement` |

### 1.2 表结构（VERIFIED）

三张表全部定义在 `migrations/0001_baseline.sql`（模块注释提到的「迁移 0058」是被压缩进 baseline 的历史编号；全仓 `rg "ai_role_version"` 仅命中 0001 与无关的 0042 注释）。

**`ai.ai_role_template`**（`:644-654`）— 全局模板，**无 tenant_id 列**：
`id`、`role_key text NOT NULL`（`UNIQUE`，`:3545-3546`）、`name`、`category`（CHECK 即上述 8 类，`:653`）、`is_system boolean DEFAULT true`、`default_definition jsonb NOT NULL`、`created_at`、`updated_at`。

**`ai.project_ai_role`**（`:1052-1061`）— 项目启用行：
`id`、`tenant_id`、`project_id`、`role_id`（FK → `ai.ai_role_template.id`，`:7581-7582`）、`enabled boolean DEFAULT true`、`current_version_id`（FK → `ai.ai_role_version.id`，无 `ON DELETE`，`:7477-7478`）、`created_at`、`updated_at`。
约束：PK `id`；`UNIQUE (tenant_id, id)`；`UNIQUE (tenant_id, project_id, role_id)`（`:3817-3818`）；组合 FK `(tenant_id, project_id) → core.project`。

**`ai.ai_role_version`**（`:661-668`）— 版本快照，**共 6 列**：
`id`、`project_role_id uuid NOT NULL`（FK → `ai.project_ai_role.id` **`ON DELETE RESTRICT`**，`:7341-7342`）、`version text NOT NULL`、`definition jsonb NOT NULL`、`created_by uuid`（可空）、`created_at`。
约束：PK `id`；`UNIQUE (project_role_id, version)`（`:3561-3562`）。
**没有 `tenant_id` 列、没有 `updated_at` 列、没有状态列、没有任何模型 / Provider / 外键指向 LLM 目录的列。**

`delivery.task.ai_role_version_id`（FK → `ai.ai_role_version.id`，`:8426-8430`）是任务对版本的外键锚。

### 1.3 一个 Role 版本**包含什么**（VERIFIED，逐字引用）

`definition` 的唯一生产来源是模板 `default_definition` 的逐字拷贝（`ai_roles.rs:241-249`：`INSERT INTO ai.ai_role_version (project_role_id, version, definition) SELECT $1, '1.0', t.default_definition FROM ai.ai_role_template t WHERE t.id = $2`）。

种子 `developer` 的完整 JSON（`0001_baseline.sql:10143`）：

```json
{"contract": {},
 "identity": {"version": "1.0", "role_key": "developer"},
 "execution": {"acceptance_criteria": ["任务范围内的验收标准全部通过", "交付物有对应测试"]},
 "governance": {"risk_level": "medium"},
 "capabilities": {"capabilities": ["code_implementation", "debugging"]},
 "responsibilities": {"constraints": ["不越过任务范围修改无关代码", "不绕过基线直接改主分支"],
                      "responsibilities": ["按任务规格实现代码", "为交付物补充测试"]}}
```

五个种子的顶层键一致：`contract`（**恒为空对象 `{}`**）、`identity`、`execution`、`governance`、`capabilities`、`responsibilities`（`project_manager` 的 `governance` 多一个 `notes`）。

据此，对设计问题的逐项回答（VERIFIED，基于上述列与 JSON）：

| 问题 | 事实 |
|---|---|
| 含指令 / 提示词文本吗？ | **不含系统提示词字段。** 最接近的是 `responsibilities.constraints / responsibilities` 与 `execution.acceptance_criteria`——供人阅读的自然语言短句，代码中未发现任何把它们拼进模型 prompt 的读取点 |
| 含能力声明吗？ | 含，`capabilities.capabilities`，但只是**自由文本能力名**（如 `code_implementation`），不是工具清单；`contract` 为空 |
| 含模型 / Provider 绑定吗？ | **不含。** 列中无此信息，JSON 中也无 `model` / `provider` 键 |
| 含工具允许清单吗？ | **不含。** |

**与模型策略的关系（VERIFIED）：** 执行 Role 词表（`ai_role_template.role_key`，5 值）与模型策略词表（`team_llm_catalog::ROLE_KEYS`，8 值）是两套正交词表，代码注释明确声明正交（`team_llm_catalog.rs:28-29`）。两者**没有映射表、没有映射代码**（例：执行 role `requirement_analyst` 与策略 role `requirement_analysis` 仅名字相近，无关联）。`resolve_role_assignee` 解析出的是一个 **principal**（见 1.5），与模型无关。

### 1.4 版本生命周期（VERIFIED）

- **唯一的生产写入口**：`create_project_role_with_initial_version`（`ai_roles.rs:226-258`）——同事务内：`INSERT ai.project_ai_role (…, enabled = TRUE)` → `INSERT ai.ai_role_version`，版本号是**字面量 `'1.0'`**，`definition` 取模板默认 → `UPDATE … current_version_id` 指向它。
- 调用方只有两处：懒生效启用（`set_project_role_enabled`，`:186-189`）与 bootstrap 播种（`ensure_project_ai_roles`，`:261-288`；由 `bootstrap.rs:403` 调用）。
- **master 上不存在「发布新版本 / 修改 definition / 切换 current_version_id 到非 1.0」的函数或端点**（全仓非测试 Rust 中对 `ai.ai_role_version` 的写语句仅 `ai_roles.rs:242` 这一处 INSERT；`UPDATE` / `DELETE` 零命中）。`list_role_versions`（`:89-119`）只读。
- **INFERRED**：因此生产库中每个项目 Role 的版本历史恒为一行 `'1.0'`，内容等于模板默认。
- **append-only 的强制方式**：**仅靠代码纪律**。全迁移目录中没有针对 `ai_role*` 表的触发器或函数（检索式 `trigger|function` 与 `ai_role` 交集为空）；数据库层只有 `UNIQUE (project_role_id, version)` 与 `ON DELETE RESTRICT`。

### 1.5 启停与承接解析（VERIFIED）

**`set_project_role_enabled(pool, actor, tenant_id, project_id, role_id, enabled)`**（`ai_roles.rs:126-222`）：
1. 项目必须属本租户，否则 `ProjectNotFound`（`:135-142`）。
2. 模板必须存在（`:145-150`）。
3. `enabled = false` 且 role_key ∈ 不可禁用清单 → `Undisableable`（`:151-161`；HTTP 409 `AI_ROLE_NOT_DISABLEABLE`，`apps/pm-api/src/ai_roles.rs:38`）。
4. 项目行已存在 → `UPDATE … SET enabled`（`:176-185`）。
5. 无行且 `enabled = true` → 懒生效建行 + 版本 1.0（`:186-189`）。
6. 无行且 `enabled = false` → 回滚并返回当前视图（幂等 no-op，不建行不审计，`:191-198`）。
7. 审计 `ai_role.enabled` / `ai_role.disabled`（`pm_write::append_audit`，`:201-213`）；模块注释 `:13`：「低频管理动作，不进 outbox」。

HTTP 面（`apps/pm-api/src/ai_roles.rs`，blob `470474d3…`）：`GET /v1/pm/projects/{project_id}/ai-roles`、`PUT …/ai-roles/{role_id}/enabled`、`GET …/ai-roles/{role_id}/versions`（`:51-60`）。写守卫 `guard_role_manager`（`:101-122`）：项目租户不符 404 → 非 `TrustedHuman` 403 → `is_project_manager`。

**`resolve_role_assignee(executor, tenant_id, project_id, role_version_id) -> Result<Option<Uuid>, AiRoleError>`**（`ai_roles.rs:374-425`）——单条 SQL、两个 CTE：

1. **`role` CTE（版本链闸门）**：`ai_role_version v JOIN project_ai_role pr ON pr.id = v.project_role_id JOIN ai_role_template t ON t.id = pr.role_id WHERE v.id = $1 AND pr.tenant_id = $2 AND pr.project_id = $3 AND pr.enabled` → 得到 `(project_id, role_key)`。版本不存在、跨租户、跨项目、Role 未启用，四种情况都在此被滤掉。
2. **`registry` CTE（能力 ∩ 项目授权）**：
   `JOIN ai.ai_executor_capability cap ON cap.tenant_id = $2 AND cap.capability = r.role_key AND cap.revoked_at IS NULL`
   `JOIN core.principal p ON p.id = cap.principal_id AND p.kind = 'dev_agent' AND p.is_active`
   `JOIN ai.project_agent_member am ON am.project_id = r.project_id AND am.principal_id = cap.principal_id`。
   即：**能力词表 = 执行 role_key**（`architect` / `developer` / `tester`）。
3. **选取**：`ORDER BY EXISTS(活跃交付运行) ASC, principal_id ASC LIMIT 1`。「活跃」的定义（`:407-414`）：`delivery.task_run tr JOIN delivery.task tt ON tt.id = tr.task_id WHERE tt.assignee_id = <候选> AND tr.project_id = $3 AND tr.run_kind = 'delivery' AND tr.status IN ('claimed','running')`。优先空闲者，全忙取 `principal_id` 最小者（确定性）。
4. 任一环节无结果 → `Ok(None)`，**不区分原因**（`:383-385` 注释）；调用方落 `no_executor_available` 等待（见 §3）。

**能力行的来源**（`crates/pm-application/src/bootstrap.rs`，blob `7706d264…`）：`ensure_executor_capabilities`（`:512-526`）从 `core.tenant_agent`（`is_enabled`）JOIN `ai.agent_definition` 播种，`capability = d.role_kind`，`source = 'agent_definition'`，`ON CONFLICT DO NOTHING`；已撤销的行不自动复活（`:509-511`）。

### 1.6 遗留表 `ai.project_ai_config`（VERIFIED）

`migrations/0001_baseline.sql:1016-1031`：`project_id`、`ai_principal_id`、`model_provider text`、`model_name text`、`model_config jsonb`、`strategy`（CHECK 仅允许 `single_strong_model`）、`automation_mode`（`ai_lead | controlled`）、`policy_version`、`config_revision`、`enabled`、`tenant_id`。
bootstrap 固定写入 `'fake', 'fake'`（`bootstrap.rs:378-382`）。**其 `model_name` 已不参与模型选择**——`crates/pm-ai/src/context.rs:121-126` 注释说明原实现照抄该列导致记账与实际模型脱钩，现改走 `ai_pm_lead` 角色链；该表目前仍被读取的列是 `model_config`、`policy_version`（`context.rs:113-119`）、`ai_principal_id`（`discovery_writeback.rs:572`、`orchestrator.rs:230`）、`enabled`（job claim 过滤，`job_queue.rs:41`），以及被监管刹车改写的 `automation_mode`（`supervision/freeze.rs:57`）。

---

## §2 Agent Registry / Agent 身份

### 2.1 一句话结论（VERIFIED）

在这个系统里，一个「Agent」**不是可登录的账户，也不携带任何模型配置**。它是：

> **一行 `core.principal`（`kind = 'dev_agent'`，全表仅 5 列）+ 一行 `core.tenant_agent`（把它绑定到「租户 × Agent 定义」）**，再由 `ai.project_agent_member`（项目授权）与 `ai.ai_executor_capability`（租户级能力）两张关系表决定它能在哪些项目、以哪种职能承接任务。

它由服务端在项目 bootstrap 时**自动创建并被派生引用**（作为任务承接人与审计身份），**没有任何以 `dev_agent` 身份认证的通道**。认证永远发生在人类 / 设备 / 团队凭据这一侧。

### 2.2 四层结构（VERIFIED）

| 层 | 表 | 列 | 约束 | 出处 |
|---|---|---|---|---|
| 全局定义 | `ai.agent_definition` | `id`、`code`、`display_name`、`role_kind`、`description`、`created_at` | `UNIQUE(code)`；`role_kind` CHECK ∈ `architect \| developer \| tester` | `0001_baseline.sql:594-602`、`:3497-3498` |
| 身份主体 | `core.principal` | `id`、`kind`、`display_name`、`is_active`、`created_at` | `kind` CHECK ∈ `human \| dev_agent \| ai_pm \| service` | `0001_baseline.sql:1222-1229` |
| 租户实例 | `core.tenant_agent` | `tenant_id`、`agent_definition_id`、`principal_id`、`is_enabled`、`created_at` | PK `(tenant_id, agent_definition_id)`；`UNIQUE(principal_id)`；FK → `core.tenant`（级联）、`ai.agent_definition`、`core.principal` | `0001_baseline.sql:1317-1323`、`:4073-4082`、`:7861-7878` |
| 项目授权 | `ai.project_agent_member` | `tenant_id`、`project_id`、`principal_id`、`role_kind`、`created_at` | PK `(project_id, principal_id)`；`role_kind` CHECK ∈ `ai_pm \| architect \| developer \| tester`；FK → `core.tenant`、`core.project`（级联）、`core.principal` | `migrations/0041_agent_registry.sql:10-29` |
| 租户级能力 | `ai.ai_executor_capability` | `id`、`tenant_id`、`principal_id`、`capability`、`source`、`granted_at`、`revoked_at`、`created_at`、`updated_at` | `UNIQUE (tenant_id, principal_id, capability)`；`source` CHECK ∈ `agent_definition \| manual`；部分索引 `(tenant_id, capability) WHERE revoked_at IS NULL` | `0001_baseline.sql:626-637`、`:3529-3530`、`:5769` |

`0041` 迁移头注（`:1-8`）说明其意图：`ai.project_agent_member` 承接原 `core.project_member` 中 Agent 职能行的两个项目级职责；同时把 `core.project_member.role` CHECK 收敛为人类两值 `{owner, member}`（「职能 ≠ 访问角色」）。

Agent 定义种子只有 3 条（`0001_baseline.sql:10127-10129`）：`architect`（架构 Agent）、`developer`（开发 Agent）、`tester`（测试 Agent）。Rust 代码中**没有** `INSERT INTO ai.agent_definition`。

### 2.3 一个 `dev_agent` 如何被登记（VERIFIED）

- **唯一的创建路径**是项目 bootstrap：`crates/pm-application/src/bootstrap.rs:458-498` `ensure_tenant_agents(tx, tenant_id)`——对 `code ∈ {architect, developer, tester}`，若该租户尚无此定义的实例，则 `insert_principal(tx, "dev_agent", "{code}-{tenant_id}")`（`:482-483`，`insert_principal` 定义 `:438-451`）并 `INSERT INTO core.tenant_agent`（`:484-493`）。
- 全仓非测试 Rust 中 `INSERT INTO core.tenant_agent` **仅 `bootstrap.rs:485` 一处**；`insert_principal` 的三个调用点的 kind 分别是 `"human"`（`:275`）、`"ai_pm"`（`:319`）、`"dev_agent"`（`:483`）。
- 注释 `bootstrap.rs:320-321`：「`dev_agent` 是**租户级**实例（ADR-0001 D3）：同一租户的多个项目复用同一组 Agent」。
- **没有**「登记 Agent」「新建 Agent 定义」「配置 Agent」的 REST 端点或服务函数（`rg "INSERT INTO core\.principal"` 非测试命中仅 `repo_identity.rs:103/213`（kind 恒 `'human'`）与 `bootstrap.rs:444`）。
- 同时 bootstrap 为每个项目创建一个 `kind = 'ai_pm'` 的 principal（`:318-319`），并把 `ai_pm / architect / developer / tester` 四个主体写入 `ai.project_agent_member`（`:360-374`），随后播种能力行（`:326`、`:512-526`）。

### 2.4 认证：谁能登录、以什么凭据（VERIFIED）

认证层在 `apps/pm-api/src/auth.rs`（blob `e5fa593f75307236…`），调用人三层结构在 `crates/pm-application/src/caller.rs`（blob `ee4676ec82072511…`；注意 `crates/pm-mcp/src/caller.rs` 是另一个同名文件，blob `c208f9b5…`）。

**(a) JWT（lmms 签发）**——`auth.rs:211-337` `require_bearer` + `:342-401` `resolve_principal`。令牌类别由签发方 `purpose` 声明决定（`:136-152`）：`user_login → interactive`、`api_key | auth_code → api_key`、`service | resource → service`、其他 → `unknown`。`service` 令牌在业务端点被拒（`:372-377`）。身份映射到 `core.principal`（kind `'human'`，`crates/pm-infrastructure/src/repo_identity.rs:103-104`）。得到的 `AuthedPrincipal`（`auth.rs:168-184`）字段：`principal_id`、`identity_id`、`display_name`、`is_active`、`tenant_id`、`team_role`、`is_admin`、`auth_mode`、`provider`、`claims_tenant_key`、`subject`、`client`。**`is_admin = team_role.is_owner()`**（`:177-178`：「admin 角色已取消」）。

**(b) `cpk_` 设备凭据（个人或团队归属）**——`crates/pm-application/src/device_credential.rs`（blob `a2bf0312…`）：

- 形式：`CREDENTIAL_PREFIX = "cpk_"`（`:30`）+ 64 hex；**落库仅 sha256 小写 hex**，明文只在签发响应返回一次（`:21-22`、`:105-113`）。
- 存储位置：`devenv.device` 的 `credential_key_hash`、`credential_issued_at`、`credential_revoked_at`、`granted_permissions text[]`（`0001_baseline.sql:2285-2288`）。
- **只对 `/mcp` 路径有效**：其他路径一律 401 `IAM_AUTH_1007`（`auth.rs:230-233`）。
- 解析 `resolve(pool, plaintext)`（`device_credential.rs:339-400`）四项校验：① hash 命中 ② `device.status = 'active'` ③ 归属有效 ④ `credential_revoked_at IS NULL`；**无缓存、失败无回退**（`:8-19`）。
- 归属二选一（`CredentialOwner`，`:76-83`；`migrations/0075_team_device_credential.sql:21-43`）：
  - **个人归属** `owner_kind = 'principal'`：注入凭据 **owner（人类）的 `AuthedPrincipal`**，`auth_mode = "client_credential"`（`auth.rs:257-279`）→ 归入 `CallerScope::ExplicitGrant`。
  - **团队归属** `owner_kind = 'team'`（团队级 Harness 凭据，DEV-TASK-084）：**只注入 `TeamCredentialActor { tenant_id, team_id, device_id }`，不注入 `AuthedPrincipal` 也不注入 `HumanActor`**（`auth.rs:280-294`；`caller.rs:138-146`）。项目可见范围 = `core.project.team_id` 等于凭据所属团队（`authz.rs:161-184`）。默认权限 `PM_MCP_READ + PM_MCP_AGENT_REPORT + PM_MCP_DOCUMENT_WRITE`（`device_credential.rs:55-59`）。
- 权限码全集 `KNOWN_PERMISSIONS`（`:41-46`）：`PM_MCP_READ`、`PM_MCP_DOCUMENT_WRITE`、`PM_MCP_AGENT_REPORT`、`PM_MCP_COMMAND`。

**(c) MCP Bearer**——Runner 以 `AI_PM_RUNNER_TOKEN` 作为 `/mcp` 的 Bearer 凭据（`apps/ai-pm-runner/src/main.rs:251`）。

**关键事实：`dev_agent` principal 从不出现在认证结果里。** 它只在服务端被解析出来作为「执行主体 / 审计身份」：`authz::resolve_project_executor(pool, project_id, ExecutorKind::{DevAgent, AiPm})`（`crates/pm-application/src/authz.rs:383-402`，按 `ai.project_agent_member` + `core.principal.kind` 取 `principal_id` 最小者，找不到即 `ExecutorMissing`，不回退真人）与 `ai_roles::resolve_role_assignee`（§1.5）。`caller.rs:22` 的流程图末行即「`resolve_project_executor → AuditActor`（项目级执行审计身份）」。

> 读码附注（事实）：`caller.rs:26-27` 注释写「`dev_agent` 本身就是 `core.project_member` 的一行」，这一表述自 `0041` 把 Agent 行迁到 `ai.project_agent_member` 之后已与 schema 不符（`0041_agent_registry.sql:6-8`、`:31-33`）。

### 2.5 Agent 身份是否携带模型 / Provider 配置

**否（VERIFIED）。** 上表五张表的所有列中没有任何 `model`、`provider`、`llm`、`api_key`、`credential` 列，也没有指向 `ai.team_llm_model` / `ai.team_llm_provider` 的外键。`core.principal` 仅 5 列。全仓**不存在**把 principal、agent、device 或 role 与某个模型行关联的表。

与之最接近的是设备表 `devenv.device` 的 `executor_kind`（默认 `'codex'`）、`executor_version`、`is_runner`（`0001_baseline.sql:2276-2277`、`:2289`）——那是 **Harness 执行器种类**（设备上跑的是哪种执行端），不是 LLM 模型。

AI-PM 内部 LLM 调用的模型选择与 agent principal 完全无关：只按 §4 的 role_key 策略链解析。换言之，**当前 schema 中「多 LLM 成员」没有对应的身份载体**——既没有「成员 = 模型」的行，也没有「agent → 模型」的绑定。

---

## §3 任务派发与正式 Task 执行域

### 3.1 `TaskReadyHandler`（VERIFIED）

文件：`crates/pm-infrastructure/src/outbox_handlers.rs:1-275`（blob `724bf31d8a3fcf991c5aeed32cf9df9bff2bc123`）；注册于 `register_all_handlers`（`:448-461`）。

**触发**
- 它是 outbox 事件 `TaskReady` 的消费者。事件的单一登记面：`EventSpec { event_type: "TaskReady", event_version: 1, has_handler: true, enabled_by_default: true, producer: "task_dependency.rs" }`（`crates/pm-application/src/outbox.rs:107-114`）。
- 产生点：任务状态迁入 `ready`（`crates/pm-application/src/command_executor/guards.rs:9-15`：`"ready" => Some("TaskReady")`，`"submitted" => Some("DeliverySubmitted")`），以及依赖满足后的重发（`crates/pm-application/src/task_dependency.rs:618-626`）。
- 投递是 at-least-once，因此 handler 必须幂等（`crates/pm-infrastructure/src/outbox.rs:1-10`）。

**处理逻辑**（单事务，逐步）
1. 取 `task_id`：`payload.task_id`，回退 `aggregate_id`；缺失 → `Err`（`:45-58`）。
2. 锁 Project 行 `project_gate::lock_project_activity_tx`；项目已关闭 → 提交并 `Ok(())`（**不建 Run**）（`:65-75`）。
3. `SELECT status, assignee_id, ai_role_version_id, tenant_id FROM delivery.task WHERE id = $1 AND project_id = $2 FOR UPDATE`（`:77-85`）；行不存在（过期事件）→ 提交、`Ok(())`。
4. `status <> 'ready'` → 提交、`Ok(())`，记 `task_not_ready`（`:102-106`）。
5. **调度决策**（`:108-224`）：

| 条件 | 动作 | 结果 |
|---|---|---|
| `assignee_id` 已有 | 继续建 Run | — |
| 无 assignee、有 `ai_role_version_id`、`resolve_role_assignee` 命中 | `UPDATE delivery.task SET assignee_id` + 条件插入审计 `task_ready_assignee_resolved` | 继续建 Run |
| 无 assignee、有 `ai_role_version_id`、解析落空 | `INSERT INTO delivery.task_waiting (…reason='no_executor_available'…) ON CONFLICT DO NOTHING` + 审计 `task_ready_skipped`（payload 含 `recovery` 与 `"auto_retry": "none_v1"`） | **提交、`Ok(())`，不建 Run、不进死信** |
| 无 assignee、无 Role 锚 | 记 `no_assignee` | 提交、`Ok(())`，不建 Run |

6. 任务级幂等：`SELECT count(*) FROM delivery.task_run WHERE task_id = $1 AND run_kind = 'delivery' AND status IN ('queued','claimed','running')` > 0 → 提交、`Ok(())`（`:226-244`）。
7. `run_dispatch::insert_task_run(&mut tx, project_id, task_id, Some(event.id))`；遇唯一冲突 `23505`（`uq_task_run_source_event` / `uq_task_run_active`）→ 回滚并按幂等成功返回（`:246-270`）。
8. 提交（`:272`）。

**结果语义**（模块注释 `:3-5`、`:9-14`）：Run 以 `status='queued'` 创建，「只表示待执行，**不**把任务标记为 Running——执行器在 Slice D 领取」；「**无合格执行者 ≠ 失败**——活跃等待行让 claimability 门③（task_waiting）持续 deny；恢复 = 后续 enable 角色 / 新增合格成员后重新触发 TaskReady，或人工介入；**V1 不做自动重试器**」。

**`task_waiting(no_executor_available)`**：表 `delivery.task_waiting`（`0001_baseline.sql:2114-2128`）——`project_id`、`task_id`、`reason`、`questions jsonb`、`requested_from`、`since`、`deadline`、`ended_at`、`ended_by`、`resolution_note`、`tenant_id`；`reason` CHECK ∈ `needs_info | needs_decision | needs_approval | external_dependency | no_executor_available`。

### 3.2 正式 Task 生命周期（VERIFIED）

- 13 态（`crates/pm-domain/src/task.rs:15-29`；DB CHECK `task_status_valid`，`0001_baseline.sql:1705`）：`draft`、`ready`、`claimed`、`running`、`awaiting_decision`、`blocked`、`submitted`、`reviewing`、`completed`、`changes_requested`、`failed`、`cancelled`、`superseded`。终态 4 个（`Completed | Cancelled | Failed | Superseded`，`:33-38`）；迁移合法性由 `pm_domain::task_transition` 执法（`:10-12`）。
- `delivery` schema 下与任务直接相关的表（`rg -o "CREATE TABLE delivery\.[a-z_]+"` 全迁移去重）：`task`、`task_acceptance_criterion`、`task_checkpoint`、`task_criterion_delivery_ref`、`task_dependency`、`task_interaction`、`task_knowledge_ref`、`task_policy_override`、`task_product`、`task_product_acceptance`、`task_repository`、`task_repository_commit`、`task_requirement`、`task_revision`、`task_run`、`task_run_cleanup`、`task_run_dependency_snapshot`、`task_run_event`、`task_run_execution_authorization`、`task_run_failure`、`task_run_repository`、`task_supersession`、`task_waiting`；另有执行侧的 `worker_command`、`continuation`、`interaction_response`、`interaction_response_delivery`。

### 3.3 Task Run 生命周期（VERIFIED）

- 状态（`crates/pm-application/src/run_dispatch/mod.rs:28-36`；DB CHECK `0001_baseline.sql:1959`）：`queued`、`claimed`、`running`、`succeeded`、`failed`、`timed_out`、`cancelled`。阶段 `dispatch | started`（`:39-42`）。种类 `run_kind ∈ {delivery, review}`（`:56-59`）。
- `:10-11` 逐字：「Run 的 `claimed` 表示『已领取、执行端尚未启动』；Task 的 `claimed` 是 13 态状态机里的独立状态。两者用不同常量表达，不混用字符串字面量。」
- `outcome ∈ {succeeded, failed, timed_out, cancelled}`（`0001:1955`）；`execution_mode ∈ {human, spawn}`（`:1953`）；`scheduling_shield ∈ {none, human_wait, start_wait, timed_out}`（`:1958`）。
- 事件账 `delivery.task_run_event`（`migrations/0013_task_run_event.sql:24-76`）：`event_type ∈ {run_claimed, run_started, run_stage_changed, run_finished, command_issued, command_delivered, command_acked, command_failed}`；幂等键 `UNIQUE (run_id, event_type, lease_generation, dedupe_tag)`；**触发器禁止 UPDATE**（append-only，`:63-76`）。
- 调度模式（`mod.rs:116-144`）：`DispatchMode::{Off, Probe, On}`，读 env `AI_PM_RUN_DISPATCH`，**缺省 `Off`**——「本机执行路径下线后，worker 生产循环不再领取 Run（执行提交走 SEM 派发步）」（`:113-115`）。回收 / 健康检查不受该开关约束。

### 3.4 Task Run 的 claim / lease / generation / fencing（VERIFIED，逐字）

**两阶段锁序**（`run_dispatch/claim.rs:316-329`）：「阶段 A（候选发现）：无锁读出候选 Run 的 `project_id` 集合…阶段 B：对候选 Project 依次 `锁 core.project → 查 archived → 在该 Project 内重新查候选 Run（FOR UPDATE OF r SKIP LOCKED）→ 锁 Task → 重新验证 → claim`」；「所有 claim 分支先锁 Project 再锁 Run 再锁 Task」（锁序 `project → run → task`）。

**候选谓词**（阶段 A，`claim.rs:356-368`）：

```sql
SELECT r.project_id FROM delivery.task_run r
  WHERE r.run_kind = 'delivery'
    AND (r.executor_kind IS NULL OR r.executor_kind <> 'sem')
    AND r.sem_request_id IS NULL
    AND ((r.status = 'queued'  AND r.next_dispatch_at <= now())
      OR (r.status = 'claimed' AND r.lease_expires_at < now()))
    AND NOT EXISTS ( SELECT 1 FROM devenv.device_project_binding b
       JOIN devenv.device d ON d.id = b.device_id AND d.is_runner AND d.status = 'active'
      WHERE b.project_id = r.project_id AND b.unbound_at IS NULL)
  ORDER BY r.next_dispatch_at, r.created_at
  LIMIT $1
```

**领取 UPDATE**（`claim.rs:1025-1043`）：

```sql
UPDATE delivery.task_run
   SET status = CASE WHEN $13::bool THEN 'running' ELSE 'claimed' END,
       stage = CASE WHEN $13::bool THEN 'started' ELSE 'dispatch' END,
       claimed_at = now(),
       lease_owner = $2, heartbeat_at = now(),
       lease_expires_at = now() + make_interval(secs => $3::float8),
       lease_token_hash = $4, client_name = $5, client_version = $6,
       timeout_seconds = $7,
       lease_generation = COALESCE(lease_generation, 0) + 1,
       deadline_at = COALESCE(deadline_at,
           now() + make_interval(secs => COALESCE($7::int, $8::int)::float8)),
       executor_id = COALESCE($9, executor_id),
       execution_mode = $10,
       lease_client_id = $11
 WHERE id = $1 AND project_id = $12
   AND (status = 'queued'
        OR ($13::bool AND status = 'running' AND lease_token_hash IS NULL))
 RETURNING lease_generation
```

**Fencing 校验**（`crates/pm-application/src/run_context.rs:124-157`，`verify_row`）：

```rust
let stored = row.get::<Option<String>, _>("lease_token_hash").ok_or(LeaseError::Forbidden)?;
if stored != hash_lease_token(token) { return Err(LeaseError::Forbidden); }
// 旧 generation 永远不能重新获得授权（租约所有权已递增到下一代）。
if row.get::<i32, _>("lease_generation") != generation { return Err(LeaseError::Forbidden); }
let status: String = row.get("status");
if status != run_status::CLAIMED && status != run_status::RUNNING { return Err(LeaseError::Forbidden); }
if !row.get::<bool, _>("lease_live") { return Err(LeaseError::Expired); }
// 绝对执行截止优先于租约续期——deadline 已过的请求即使 token/generation/租约全部有效也必须拒绝。
if let Some(deadline) = row.get::<Option<DateTime<Utc>>, _>("deadline_at") {
    if deadline <= Utc::now() { return Err(LeaseError::Expired); }
}
```

`lease_live` = `r.lease_expires_at IS NOT NULL AND r.lease_expires_at > now()`（数据库时钟，`:104`）。`lock_lease`（`:180-195`）在同一 SELECT 上追加 `FOR UPDATE OF r`，供提交管线在事务内持行锁重验（注释 `:176-179`）。

**续租**（`run_context.rs:646-684`）：`lock_lease` → `UPDATE delivery.task_run SET lease_expires_at = now() + make_interval(secs => $2), heartbeat_at = now(), last_agent_heartbeat_at = now() WHERE id = $1` → 审计 `renew_run_lease`。

**领取通道**（`claim.rs:993-1004`）：`LeaseOwner::{Worker, Mcp{client_name}, Client{device_id}}` 决定 `execution_mode`——`Worker` / `Client` / 带保留前缀 `runner:` 的 `Mcp` → `spawn`，其余 `Mcp` → `human`。

### 3.5 正式 Task / Task Run / Handoff 与 Goal-chat 的差别（VERIFIED）

| 维度 | 正式 Task / Task Run | Goal-chat |
|---|---|---|
| 归属 | Project 绑定：handler 以 `(id, project_id)` 复合寻址，「unbound Product-owned Task 不得获得 Run」（`outbox_handlers.rs:31-34`） | `OwnerScope` = Project **或** Product 二选一（§5.1） |
| 执行者 | 外部执行体（MCP 工具 `pm_claim_task` 等、Runner、SEM）持有租约 token 并回调 | worker 进程内直接调用模型并写库（`apps/ai-pm-worker/src/main.rs:746-824`） |
| 凭证 | 随机 token（仅 hash 落库）+ `lease_generation` + `deadline_at` + 心跳 | 随机 token（仅 hash 落库）+ `claim_generation`；无 deadline |
| 事件 | `integration.outbox_event`（`TaskReady` 等）+ `delivery.task_run_event` 追加账 | 无 outbox 事件；状态在 `goal_chat.*` 表内 |
| Handoff | **正式 Task 域没有 Handoff 表**。全迁移目录检索 `handoff`（不区分大小写）**只命中 `goal_chat.handoff`**（`0076_goal_chat.sql:373-436`） | `goal_chat.handoff`：仅发送端，「不可变快照 + fingerprint」，`state ∈ {prepared, submitted}`，`UNIQUE (tenant_id, handoff_id)`（`0076:23-25`、`:400-402`；`crates/pm-application/src/goal_chat/lifecycle.rs:6-13`） |
| 无人承接时 | 写 `delivery.task_waiting(no_executor_available)` 等待行 | 不适用（不派发任务） |

**`goal_chat.handoff` 的消费方（VERIFIED）：** 非测试代码中引用 `goal_chat.handoff` 的位置**全部在 `goal_chat` 模块内部**（`lifecycle.rs:227`、`:251`、`:281`、`:304`、`:323`）。模块外没有任何读取者。`lifecycle.rs:10-13` 逐字：「`submitted` 仅表示发送动作已被调用方确认，不代表接收端 Receipt 存在或成功——Candidate Intake receiver 与 CUT 权威完全不在本模块（协议 Draft 0.2.7 未启用，TB-006）」「选择成果不等于采纳，也不替代 AI-PM 中的逐条 CUT 确认（HCI-20）」。

---

## §4 Team LLM Provider / Model Policy

### 4.1 Role 词表 `ROLE_KEYS`（VERIFIED）

`crates/pm-application/src/team_llm_catalog.rs:32-41`（blob `996c14e0…`）：

```rust
pub const ROLE_KEYS: [&str; 8] = [
    "general",
    "ai_pm_lead",
    "requirement_analysis",
    "task_analysis",
    "risk_analysis",
    "architecture_analysis",
    "knowledge_management",
    "goal_chat_team_lead",
];
```

模块注释 `:28-31` 明示：这是「模型策略 Role 词表」，**与项目执行职能词表 `ai_role.rs` 正交**；`goal_chat_team_lead` 是 HCI-01 Goal-chat 的专属编排 role（「不复用 general、不把既有 analysis role 当团队编排 role」）。

各 role 在 master 上的实际消费点（VERIFIED，`rg` 全仓非测试代码）：

| role_key | 代码中的消费点 |
|---|---|
| `general` | 对话路由 `crates/pm-ai/src/conversation_router_model.rs:93`；对话回复 `conversation_reply.rs:254`；仓库导入 `repo_model.rs:244`；并作为所有 role 的末级兜底 |
| `ai_pm_lead` | 主分析链：`crates/pm-ai/src/analysis_model.rs:29` `ANALYSIS_ROLE_AI_PM_LEAD = "ai_pm_lead"`，用于 `:126`、`:332`、`:347` 及 `crates/pm-ai/src/context.rs:131` |
| `knowledge_management` | `crates/pm-ai/src/commit_model.rs:122`、`crates/pm-ai/src/writeback_model.rs:108` |
| `requirement_analysis` / `task_analysis` | 作为 job type / skill 名出现（`crates/pm-application/src/bootstrap.rs:101-102`、`crates/pm-ai/src/skill_router.rs:11-66`）；**未发现任何 `resolve_model_for_role(…, "requirement_analysis" | "task_analysis")` 调用** |
| `risk_analysis` / `architecture_analysis` | **全仓非测试 Rust 代码中仅出现在 `ROLE_KEYS` 常量本身**（`team_llm_catalog.rs:37-38`），无消费点 |
| `goal_chat_team_lead` | Goal-chat 执行与认知刷新：`crates/pm-application/src/goal_chat/orchestration.rs:33` `GOAL_CHAT_ROLE_KEY`，消费于 `apps/ai-pm-worker/src/main.rs:761-774`、`:846-858` |

模型能力词表 `CAPABILITIES`（`:44-51`）：`text_generation`、`reasoning`、`structured_output`、`tool_calling`、`vision`、`long_context`（未知能力拒绝写入，`:261-268`）。

### 4.2 表与列（VERIFIED）

**`ai.team_llm_provider`**（`migrations/0001_baseline.sql:1163-1180`）— Team 级 Provider 实例（DEC-LLM-001：Team ≡ `core.tenant`）：
`id`、`tenant_id`、`name`、`provider_type`、`endpoint`、`configuration jsonb`、`status`、`credential_id`、`timeout_secs`（默认 120，CHECK 1..600）、`revision`、`last_tested_at`、`created_by`、`created_at`、`updated_at`。
`status` CHECK（`:1178`）：`not_configured | configured | connected | failed | enabled | disabled | archived`。

**`ai.team_llm_credential`**（`0001_baseline.sql:1148-1156`）— 凭证，**每 Provider 一行指向**：
`id`、`tenant_id`、`provider_id`、`api_key_ciphertext bytea NOT NULL`、`api_key_hint text NOT NULL`、`created_by`、`created_at`。

**`ai.team_llm_model`**（`migrations/0018_team_llm_catalog.sql:14-53`）— 模型目录：
`id`、`tenant_id`、`provider_id`、`model_id text`、`display_name`、`capabilities text[]`、`context_window integer`（CHECK > 0）、`enabled boolean`（默认 false）、`source`（CHECK `discovered|manual`）、`last_verified_at`、`revision`、`created_by`、`created_at`、`updated_at`。
约束：PK `id`；`UNIQUE (tenant_id, id)`；`UNIQUE (tenant_id, provider_id, model_id)`（`:45-46`）；组合 FK `(tenant_id, provider_id) → ai.team_llm_provider`；`capabilities <@` 六能力词表（`:34-37`）。

**`ai.team_llm_model_authorization`**（`0018:58-81`）— 一模型一授权行：
`id`、`tenant_id`、`model_id`、`state text`（列名是 `state`；JSON 字段仍叫 `authorization`，见 `:62-63`）、`granted_by`、`granted_at`、`revision`、`updated_at`。`state` CHECK（`:69`）：`team_wide | revoked`。`UNIQUE (tenant_id, model_id)`（`:78`）。`enabled`（能力面）与授权（许可面）相互独立（`:56-57`）。

**`ai.team_llm_model_policy`**（`0018:86-104`）— Team 按 Role 默认模型：
`tenant_id`、`role_key`、`model_id`、`updated_by`、`revision`、`updated_at`。PK `(tenant_id, role_key)`（`:101`）。
`role_key` CHECK（`:93-97`）**只列 7 个值**：`general`、`ai_pm_lead`、`requirement_analysis`、`task_analysis`、`risk_analysis`、`architecture_analysis`、`knowledge_management`。

**`ai.project_ai_model_override`**（`0018:109-131`）— 项目 Role 覆盖：
`tenant_id`、`project_id`、`role_key`、`model_id`、`updated_by`、`revision`、`updated_at`。PK `(tenant_id, project_id, role_key)`（`:125`）。
`role_key` CHECK（`:117-121`）**同样只列上述 7 个值**。FK 到 `core.project`（`ON DELETE CASCADE`）与 `ai.team_llm_model`。

**`ai.project_ai_model_policy`**（`0001_baseline.sql:1038-1045`）— 项目 → Provider 约束（单跳）：
`tenant_id`、`project_id`、`provider_id`、`revision`、`updated_by`、`updated_at`。

**`ai.llm_call_record`**（`0001_baseline.sql:993-1009`，+ `0018:134-137`，+ `0004:12-16`）— 调用记账：
`id`、`tenant_id`、`project_id`（可空）、`provider_id`、`model text`、`purpose text`、`status`（CHECK `ok|failed`）、`error_kind`、`error_message`、`prompt_tokens bigint`、`completion_tokens bigint`、`latency_ms bigint`、`analysis_run_id`、`created_at`、`model_ref uuid`（0018，FK 到 `team_llm_model`）、`metadata jsonb`（0004）。

0018 之后**没有任何迁移再改动**上述表（`rg "ai\.(team_llm_…|project_ai_model_…|llm_call_record)" migrations/` 排除 0001/0018 后仅命中 `0004`）。

### 4.3 解析算法（VERIFIED）

**`resolve_model_for_role(pool, project_id, role_key)`** — `team_llm_catalog.rs:955-1029`：

1. `role_key ∉ ROLE_KEYS` → `Configuration { reason: "general_policy_missing", detail: "unknown role_key …" }`（`:960-965`；注意未知 role 复用了 `general_policy_missing` 这个 reason 标签）。
2. 取租户：`SELECT tenant_id FROM core.project WHERE id = $1`（`:966`）；项目不存在 → `Configuration { reason: "no_model_for_role" }`（`:970-973`）。
3. **第 1 级 项目 Role 覆盖**：查 `ai.project_ai_model_override`，谓词 `o.tenant_id = $1 AND o.role_key = $2 AND o.project_id = $3`（`:976-987`）；命中 → 进入严格校验并返回。
4. **第 2 级 Team Role 策略**：查 `ai.team_llm_model_policy`，谓词 `o.tenant_id = $1 AND o.role_key = $2`（`:993-1003`）；命中 → 严格校验并返回。
5. **第 3 级 Team general 兜底**：查 `ai.team_llm_model_policy`，谓词 `o.tenant_id = $1 AND o.role_key = 'general'`（`:1009-1018`）；无行 → `Configuration { reason: "general_policy_missing" }`（`:1019-1027`）。
6. 严格校验 `validate_and_build_resolved`（`:1086-1169`）。

各级共用 JOIN `RESOLVE_JOINS`（`:931-935`）：`team_llm_model m` → `team_llm_provider p` → `LEFT JOIN team_llm_model_authorization a` → `LEFT JOIN team_llm_credential c ON c.id = p.credential_id`。

**`resolve_model_for_role_tenant_scoped(pool, tenant_id, role_key)`** — `:1035-1082`：跳过第 1 级，直接走「第 2 级 Team Role 策略 → 第 3 级 general → `general_policy_missing`」；注释称其供「无 Project 上下文的消费方（Product-scoped Goal-chat 等）」使用（`:1031-1034`）。

**严格校验顺序**（`:1104-1160`，任一失败即返回，不回退下一级）：

| 顺序 | 条件 | 失败 reason |
|---|---|---|
| 1 | `m.enabled` 为真 | `model_disabled` |
| 2 | 授权 `a.state = 'team_wide'` | `authorization_revoked` |
| 3 | `p.status = 'enabled'` | `provider_not_enabled` |
| 4 | 凭证可解密；无凭证行时仅 `openai_compatible` / `ollama` 豁免（空 key） | `credential_missing` |
| 5 | **仅当 `project_id = Some`**：若存在 `ai.project_ai_model_policy` 行，则解析结果的 `provider_id` 必须等于约束的 `provider_id` | `provider_constraint_violation` |

成功返回 `ResolvedProvider { provider_id, endpoint, model, api_key（明文）, timeout_secs, model_ref: Some(m.id) }`（`:1161-1168`；结构定义 `team_llm.rs:1275-1285`）。

### 4.4 回退与失败模式（VERIFIED）

- 模块注释 `:950-954` 逐字：「**命中即严格校验（enabled ∧ team_wide ∧ provider enabled ∧ 凭证可用 ∧ 项目 Provider 约束），任一失败即 Configuration Error，不回退下一级**（DEC-LLM-004 Fail-Fast）」。
- 因此**唯一的「回退」语义是：某 role 未配置（无行）时向下继承到 `general`**。一旦命中某行，该行坏了就是显式配置错误，**不存在「模型 A 不可用自动换模型 B」**。`team_llm.rs:14-15` 同口径：「不自动切换 Provider/Model」。
- 错误类型 `ModelResolutionError`（`:919-928`）仅两支：`Configuration { reason, detail }` 与 `Infrastructure(sqlx::Error)`。reason 词表共 8 个：`general_policy_missing`、`no_model_for_role`、`model_disabled`、`authorization_revoked`、`provider_not_enabled`、`credential_missing`、`provider_constraint_violation`（外加未知 role_key 复用 `general_policy_missing`）。
- 上层包装 `crates/pm-ai/src/analysis_model.rs:85-99` `select_model_for_role` → `ModelSelection::{Provider, ConfigurationFailed, ResolutionFailed}`。
- Goal-chat 的消费方式：`apps/ai-pm-worker/src/main.rs:759-803`——Project scope 走 `resolve_model_for_role`，Product scope 走 `resolve_model_for_role_tenant_scoped`，解析失败即 `fail_execution(…, "model_configuration", …)` 终态失败。认知刷新同链（`:845-872`）。

### 4.5 ⚠ 读码发现：`goal_chat_team_lead` 在数据库层不可配置

- **VERIFIED（Rust）**：`ROLE_KEYS` 含 8 个值（`team_llm_catalog.rs:32-41`）；`set_team_policies` 与 `set_project_overrides` 的应用层校验是 `ROLE_KEYS.contains(&item.role_key)`（`:702`、`:853`）。
- **VERIFIED（SQL）**：`ai.team_llm_model_policy.role_key` 与 `ai.project_ai_model_override.role_key` 的 CHECK 约束（`0018:93-97`、`0018:117-121`）只允许 7 个值，**不含 `goal_chat_team_lead`**；全迁移目录中这两个约束名各只出现一次（即定义处），无 `DROP CONSTRAINT` / 重建；`rg "role_key" migrations/` 排除 0001/0018 后零命中。
- **VERIFIED（测试）**：唯一相关断言 `apps/pm-api/tests/team_llm_catalog.rs:609-613` 只断言 `get_team_policies` **返回** 8 行（Rust 侧按 `ROLE_KEYS` 补齐空行，`:666-683`）；全仓没有测试向策略表**写入** `role_key = 'goal_chat_team_lead'` 的行。
- **INFERRED**：据此，为 `goal_chat_team_lead` 写入 Team 策略行或项目覆盖行会在 INSERT 处触发 CHECK 违例；而解析链第 1、2 级永远查不到该 role 的行，**Goal-chat 在 master 上实际只能落到第 3 级 `general` 模型**——与 `orchestration.rs:6` / `team_llm_catalog.rs:29-31` 注释宣称的「专属 role、不复用 general」不一致。（未运行数据库验证，故标 INFERRED；DDL 文本无歧义。）

### 4.6 凭证存储与保护（VERIFIED）

- 存储位置：`ai.team_llm_credential.api_key_ciphertext`（`bytea`），粒度 = **每个 Provider 实例**；不按模型、不按 agent、不按 role。
- 算法：AES-256-GCM，密文格式 `nonce(12 字节) || ciphertext`（`team_llm.rs:185-197` `encrypt_api_key`；`:199-208` `decrypt_api_key_bytes`，`pub(crate)`）。
- 主密钥：`SHA-256(env AI_PM_SECRET_KEY)`，环境变量未设即 `TeamLlmError::SecretKeyMissing`（`:167-176`）。模块注释 `:9-12`：「API Key 明文永不落库、永不回显……KMS/Vault 挂账」。
- 回显：列表 / 详情行只带 `has_credential` 与 `credential_hint`（末 4 位，`****xxxx`，`:178-183`、`:63-80`）；「Team Owner 也不能回读完整密钥」（`:12`）。
- 轮换：新插一条 credential 行并把 `provider.credential_id` 重指向，旧行留痕；状态回 `configured` 需重新 test → enable（`:485-548`）。
- 解析时解密：`validate_and_build_resolved` 内 `decrypt_api_key_bytes`，失败 → `credential_missing`（`team_llm_catalog.rs:1122-1136`）；明文只在后端内存的 `ResolvedProvider.api_key` 中流转（`team_llm.rs:1273-1274`）。
- 端点 SSRF 防护：仅放行公网 host；`ollama` 类型豁免（`team_llm.rs:215-280`）。

### 4.7 管理权限（VERIFIED）

| 面 | 路由 | 守卫 |
|---|---|---|
| 模型目录 / 授权 / Team Role 策略 | `/v1/pm/teams/{team_id}/llm-models`、`/llm-models/{model_row_id}`、`/llm-model-authorizations`、`/llm-model-policies`（`apps/pm-api/src/team_llm_catalog.rs:34-52`） | `require_admin`（`:56-73`）：`guard_team`（跨 Team / 跨租户一律 404）→ `CallerScope` 必须为 `TrustedHuman`（否则 403「interactive human session required」）→ `caller.is_admin`（否则 403「team owner required」） |
| Provider 实例 / 凭证 / 测试 / 状态 / 删除 | `/v1/pm/teams/{team_id}/llm-providers…`（`apps/pm-api/src/team_llm.rs:42-63`） | HTTP 层每个 handler 检查 `!caller.is_admin`（`:242`、`:275`、`:303`、`:331`、`:358`、`:386`、`:415`）；服务层每个写函数再次要求 `CallerScope::TrustedHuman`（`crates/pm-application/src/team_llm.rs:415`、`:563`、`:666`、`:739`、`:962`、`:1070`），读列表对非 TrustedHuman 返回空集（`:363-366`） |
| 项目 Provider 约束 + 项目 Role 覆盖 | `/v1/pm/projects/{project_id}/ai-model-policies`（`apps/pm-api/src/team_llm.rs:65-68`） | `guard_project_manager`（`:75-110`）：项目租户不符 404 → 非 `TrustedHuman` 403 → `project_member::is_project_manager` 为真，否则 403「project manager required」 |

`is_admin` 的含义见模块注释 `apps/pm-api/src/team_llm.rs:5-7`：「`is_admin` = `tenant_role.is_tenant_admin()`，每请求查库；Project Admin 与 Member 无入口」（派生代码见 §5）。
写路径统一校验 `ensure_model_usable`（`team_llm_catalog.rs:598-635`）：模型 enabled ∧ 授权 `team_wide` ∧ Provider `enabled`，否则拒绝写入任何策略面。审计动作名：`llm_model.created|updated|enabled|disabled`、`llm_model_authorization.changed`、`llm_team_policy.changed`、`llm_provider.project_policy_changed`、`llm_provider.created|updated|credential_rotated|tested|enabled|disabled|archived|deleted`。

### 4.8 是否存在 Product 作用域的模型策略

- **否（VERIFIED）**：在 `crates/pm-application/src/team_llm.rs` 与 `team_llm_catalog.rs` 中检索 `product`（不区分大小写）只命中两处注释（`team_llm_catalog.rs:1034`、`:1139`）。所有策略表的主键只有 `tenant_id` 或 `(tenant_id, project_id)` 两类；没有任何 `product_id` 列。
- Product 作用域的调用方因此只能走 `resolve_model_for_role_tenant_scoped`（Team 级），既无项目覆盖、也不受项目 Provider 约束（`:1139-1140` 注释：「无项目上下文即无约束主体，跳过该检查」）。

### 4.9 Token / 成本 / 配额记账

- 全仓**没有**任何成本、配额、预算、计费表（检索式 `CREATE TABLE [a-z_.]*(token|cost|quota|usage|budget|billing|credit)`，以及列名含 `cost|quota|budget|price|credit` 的 `(bigint|integer|numeric|text|boolean|jsonb)` 列，均零命中）。
- 唯一记账表是 `ai.llm_call_record`；带 token 的列只有 `prompt_tokens`、`completion_tokens`（全迁移目录仅 `0001_baseline.sql:1003-1004` 两处）；**无 `total_tokens` 列**（`crates/pm-ai/src/call_record.rs:6-7` 注释）。
- 写入助手 `crates/pm-ai/src/call_record.rs:84-112` `record_call(…)` / `:118-163` `record_call_with_metadata(…)`：best-effort（插入失败只告警不抛错，`:160-162`）；**签名要求 `project_id: Uuid` 非空，并用子查询 `(SELECT tenant_id FROM core.project WHERE id = $1)` 取租户**（`:141`）——即该助手以 Project 为记账主体。
- usage 仅由 conversation-reply 链填充；analysis / repo 链传 `None`（`call_record.rs:7-11`）。
- `purpose` 取值常量（`:18-37`）：`ai_analysis`、`repo_import`、`conversation_reply`、`conversation_router`、`discovery_orchestration`、`external_commit_analysis`，外加 `connection_test`（`team_llm.rs:59`）。列本身是自由 TEXT、无 CHECK。
- Goal-chat 的模型端口 `GoalChatModelPort`（`apps/ai-pm-worker/src/main.rs:696-741`）直接调用 `pm_ai::conversation_model::complete_raw`，**该函数体内没有任何 `llm_call_record` 写入，也不接收 `provider_id` / `model_ref`**（Goal-chat 调用是否记账的完整结论见 EVIDENCE A §8.4）。

---

## §5 授权模型

### 5.1 四个术语的定义（VERIFIED）

**`CallerScope`** — `crates/pm-application/src/authz.rs:35-52`（blob `47700171…`）：

```rust
pub enum CallerScope {
    /// 可信交互人类会话：owning Team 的有效人类成员即可见/可协作（Team-wide）；
    /// 或 Product 有效成员 + 有效关联（IV-ACCESS-001，见谓词函数文档）。
    TrustedHuman,
    /// 显式授权主体：仅显式 `core.project_member` 行（Agent/Service/设备凭据）。
    ExplicitGrant,
}
```

分流真源 = 鉴权层的 `auth_mode`（`CallerScope::from_auth_mode`，`:46-51`）：`"interactive" | "off"` → `TrustedHuman`；**其余一切**（`api_key`、`client_credential`、`service`、`unknown`、`team_credential` …）→ `ExplicitGrant`。模块注释 `:30-34`：「服务端事实源，不信任任何客户端自称」。

**`TrustedHuman`** / **`ExplicitGrant`** 是上述枚举的两个值，不是独立类型。

**`OwnerScope`** — `crates/pm-application/src/goal_chat/mod.rs:72-101`（blob `142533750b448e6c…`）：

```rust
/// OwnerScope：Project / Product 二选一（XOR 由 DB CHECK 兜底）。
/// 请求形态 `{"kind": "project"|"product", "id": "<uuid>"}`（S0 API 契约 §3.1）。
pub enum OwnerScope { Project(Uuid), Product(Uuid) }
```

它是 **Goal-chat 域内的「聚合归属」概念**（一个 Goal-chat 恰好归属一个 Project 或一个 Product），不是通用授权原语。HTTP 层在 `apps/pm-api/src/pm_goal_chat.rs:141-152`（blob `5fb714c5…`）把 query 参数 `owner_scope_kind` + `owner_scope_id` 解析成它；缺失 / 非法 → 400。

**`ActingPrincipal`**（`goal_chat/mod.rs:63-70`）：`{ tenant_id, principal_id, auth_mode }`，来自 `AuthedPrincipal`，「客户端不可自报」。

### 5.2 项目可见性谓词 `project_visibility_predicate`（VERIFIED，逐字）

`authz.rs:73-115`。非测试代码中 `project_visibility_predicate(` 有 31 处调用、`require_project_member(` 有 9 处。

**`TrustedHuman` 支（两支并集，`:81-104`）：**

```sql
(EXISTS (
     SELECT 1 FROM core.project p_vis
     JOIN core.team_member tm_vis
       ON tm_vis.team_id = p_vis.team_id AND tm_vis.tenant_id = p_vis.tenant_id
     JOIN core.principal pr_vis ON pr_vis.id = tm_vis.principal_id
      AND pr_vis.kind = 'human' AND pr_vis.is_active
     WHERE p_vis.id = {project_ref} AND p_vis.status <> 'deleted'
       AND tm_vis.principal_id = {principal_bind})
 OR EXISTS (
     SELECT 1 FROM core.product_member pm_vis
     JOIN core.product_project_link l_vis
       ON l_vis.product_id = pm_vis.product_id
      AND l_vis.tenant_id = pm_vis.tenant_id
      AND l_vis.withdrawn_at IS NULL
     JOIN core.project pp_vis
       ON pp_vis.id = l_vis.project_id
      AND pp_vis.tenant_id = l_vis.tenant_id
      AND pp_vis.status <> 'deleted'
     JOIN core.principal pm_pr_vis ON pm_pr_vis.id = pm_vis.principal_id
      AND pm_pr_vis.kind = 'human' AND pm_pr_vis.is_active
     WHERE pp_vis.id = {project_ref}
       AND pm_vis.principal_id = {principal_bind}))
```

**`ExplicitGrant` 支（`:105-113`）：**

```sql
EXISTS (
     SELECT 1 FROM core.project_member m_vis
     JOIN core.project p_vis
       ON p_vis.id = m_vis.project_id AND p_vis.tenant_id = m_vis.tenant_id
      WHERE m_vis.project_id = {project_ref}
        AND m_vis.principal_id = {principal_bind}
        AND p_vis.status <> 'deleted')
```

### 5.3 owning-Team 可见性（VERIFIED）

- `core.project.team_id uuid NOT NULL` + 复合外键 `(tenant_id, team_id) → core.team(tenant_id, id)`（`migrations/0063_team_project_ownership.sql:29-31`）：「每个 Project 恰好归属一个 owning Team」。
- `core.team_member(team_id, principal_id, tenant_id, role ∈ {owner, member}, …)`，PK `(team_id, principal_id)`（`migrations/0038_org_model_phase1.sql:19-31`）。
- 即上面 `TrustedHuman` 支的第 ① 支：调用者是项目 owning Team 的**有效人类**成员即可见，不要求 `project_member` 行、不看 `role`（member 即可）。`role = 'owner'` 只在受保护操作中使用（`is_project_team_owner`，`authz.rs:230-257`；`is_scoped_team_owner`，`:195-220`）。
- `0063` 头注 `:16-19`：「Project 普通读取与协作 = owning Team 的有效人类成员；…AI/Agent/Runner/Service 不继承 Team-wide 读取（仍走显式授权行）」。

### 5.4 IV-ACCESS-001 是否已落代码（VERIFIED：**是**）

- 位置即 §5.2 的第 ② 支，`authz.rs:90-103`；文档注释 `authz.rs:59-70` 标注「DEV-TASK-141 GAP-2 / IV-ACCESS-001，2026-12-25」。
- 逐字（`:62-65`）：「调用者是某 Product 的有效人类成员且该 Product 与目标项目存在**有效关联**（`product_project_link.withdrawn_at IS NULL`）。Membership + 有效关联 = 充分授权；**不授权未关联 Project**（链接断开即失权）；不引入任何额外 `project_member` / Project ACL 检查。」
- 事实细节：
  - 「有效成员」的实现 = `core.product_member` 存在行（该表无状态 / 撤回列，`0040_product_membership.sql:8-22`；PK `(product_id, principal_id)`）；未按 `role` 过滤。
  - 「有效关联」= `core.product_project_link.withdrawn_at IS NULL`（`0047_product_link_withdraw.sql:7-13`；部分唯一索引 `uq_product_project_link_active`）。
  - 第 ② 支**不检查 `core.product.status`**（挂起 / 归档的 Product，其成员仍对已关联 Project 保持可见）——这是代码现状陈述，非评价。
  - 该支仅在 `TrustedHuman` 下生效；`ExplicitGrant` 支未变，机器 / 委托通道不继承（`:68-70`）。
- 相关支撑表：`core.product_project_link(id, product_id, project_id, tenant_id, created_by, created_at, withdrawn_by, withdrawn_at)`（`0038:49-60` + `0047:7-13`）；`core.product.status` 值域为 `normal | suspended | resuming | archived`（`0044_run_start_gates.sql:14-17`）。

### 5.5 Goal-chat 在 master 上如何评估访问（VERIFIED）

入口 `ensure_scope_access(pool, acting, scope)` — `crates/pm-application/src/goal_chat/mod.rs:237-299`，被 `load_goal_chat`（`:303-321`）、`create_goal_chat`（`:338`，调用点 `:343`）与 `list_goal_chats`（`:420`，调用点 `:425`）调用；HTTP 层注释「每个端点在服务层按当前 principal + exact OwnerScope 重新授权」（`pm_goal_chat.rs:5`）。

1. **principal 门（两 scope 共用）**：`is_active_human(principal_id)`（`:211-226`，SQL `SELECT EXISTS (SELECT 1 FROM core.principal WHERE id = $1 AND kind = 'human' AND is_active)`）；失败 → `Forbidden("goal_chat_requires_active_human_principal")`（403）。注释 `:212-214`：「不信任 token 声明」。**因此任何 `dev_agent` / `ai_pm` / `service` principal 都进不了 Goal-chat。**
2. **`OwnerScope::Project(project_id)`**（`:249-269`）：直接委托 `authz::require_project_member(pool, principal_id, tenant_id, project_id, CallerScope::from_auth_mode(auth_mode))`；`NotMember` → `NotFound("owner_scope_not_found")`（404）。**即：Project-scoped Goal-chat 已完全继承 §5.2 的两支并集 —— Product 成员 + 有效关联即可访问，无需 Project ACL。**
3. **`OwnerScope::Product(product_id)`**（`:270-297`）：先要求 `TrustedHuman`，否则 `Forbidden("product_goal_chat_requires_interactive_human")`；再执行自有 SQL：

```sql
SELECT EXISTS (
     SELECT 1 FROM core.product p
     JOIN core.product_member pm
       ON pm.product_id = p.id AND pm.tenant_id = p.tenant_id
     JOIN core.principal pr ON pr.id = pm.principal_id
      AND pr.kind = 'human' AND pr.is_active
     WHERE p.id = $1 AND p.tenant_id = $2 AND p.status = 'normal'
       AND pm.principal_id = $3 AND pm.role IN ('owner', 'member'))
```

   失败 → `NotFound("owner_scope_not_found")`。注释 `:232-233`：「仅交互人类通道 + active human + Product Member(owner|member) + `core.product.status='normal'`；**owning Team membership 不构成替代授权**」。

**与通用 Product 检查的差别（事实）：** `authz::require_product_member`（`authz.rs:324-359`，由 `apps/pm-api/src/support.rs:274` 包装）**额外允许** Product 所属 Team 的有效人类成员（`OR EXISTS (core.team_member …)`，`:341-346`）；Goal-chat 的 Product-scope 检查**没有**使用它，而是用上面这条更窄的自有 SQL。

**不参与 Goal-chat 访问判定的检查（VERIFIED）：** `project_member::is_project_manager` 与 `authz::is_project_team_owner` 在非测试代码中的调用点只有 6 处，全部是管理面——`apps/pm-api/src/ai_roles.rs:111`、`ai_team_policies.rs:118`、`team_llm.rs:98`、`project_lifecycle.rs:60/131/191`。它们要求「目标 Project 归属 Team 的 Owner（人类）」（`crates/pm-application/src/project_member.rs:256-279`）。

**过时注释（事实）：** `migrations/0076_goal_chat.sql:13-15` 与 `goal_chat/mod.rs:228-230` 仍把 Project-scoped 描述为「owning-Team / ExplicitGrant 两支」，未提及 IV-ACCESS-001 的 Product 成员支；`apps/pm-api/src/support.rs:225-233` 对 `project_visible` 的文档同样只写了 Team 成员支。谓词实现（`authz.rs`）已包含两支，以上注释落后于实现。

### 5.6 租户隔离如何在查询中体现（VERIFIED）

| 位置 | 谓词 |
|---|---|
| 可见性第 ① 支 | `tm_vis.tenant_id = p_vis.tenant_id`；主体由 `principal_bind` 指定（`core.principal` 无租户列） |
| 可见性第 ② 支 | `l_vis.tenant_id = pm_vis.tenant_id AND pp_vis.tenant_id = l_vis.tenant_id` |
| `ExplicitGrant` 支 | `p_vis.tenant_id = m_vis.tenant_id` |
| 外层查询 | `p.id = $1 AND p.tenant_id = $3 AND p.status <> 'deleted' AND {predicate}`，`$3` 绑定调用者租户（`authz.rs:290-296`；`support.rs:239-246` 同式） |
| Goal-chat 聚合读取 | `FROM goal_chat.goal_chat WHERE tenant_id = $1 AND id = $2`（`goal_chat/mod.rs:308-313`）；表上 `tenant_id uuid NOT NULL` + 到 0063 锚的复合外键（`0076:29-33`） |
| Team 锚守卫 | `SELECT tenant_id FROM core.team WHERE id = $1` 与 `caller.tenant_id` 不等即 404（`apps/pm-api/src/team_llm_guard.rs:19-41`） |
| 模型解析 | `resolve_model_for_role` 先从 `core.project` 取租户，其后所有策略查询均带 `tenant_id = $1`（`team_llm_catalog.rs:966`、`:981`、`:998`、`:1014`） |

跨租户统一「按不存在处理」→ 404（`authz.rs:23`、`:72`、`:262-263`）。数据库层由 `0063` 的同租户复合外键兜底。

**团队凭据通道**（§2.4）走独立判定 `require_project_member_for_team`：`p.id = $1 AND p.tenant_id = $2 AND p.status <> 'deleted' AND p.team_id = $3`（`authz.rs:161-184`），仅 `/mcp` 工具层使用，「不进任何 REST 谓词」（`:155-156`）。

---

## §6 AI Response Envelope

### 6.1 载体与定位（VERIFIED）

文件：`crates/pm-application/src/ai_interaction_envelope.rs`（blob `416ad8ab9b881b736000b014deb6b8bf6850dc90`，416 行，其中 `:230-416` 为测试）。

- 落点：`ai.conversation_message.metadata` 的 `envelope` 键下，**零迁移**；消息级，「一张卡 = 一条 AI 消息」（`:5-6`）。
- 定位：**只管展示**。「交互写回（接受/拒绝/提交的落库与终态）属 Batch 3C，独立端点与独立生命周期表」（`:21-24`）；「服务端只**写入**状态，不在信封层做状态机迁移」（`:28-30`）。
- 校验 fail-closed：「校验失败一律**不落信封**（调用方落纯文本），**不伪造卡片**」（`:14-19`）。

### 6.2 八类响应类型与状态词表（VERIFIED）

```rust
pub const RESPONSE_TYPES: [&str; 8] = [            // :36-45
    "informational", "recommendation", "proposal", "question",
    "decision", "artifact", "action-request", "execution-result",
];
pub const INTERACTION_STATUSES: [&str; 11] = [     // :51-63
    "created", "presented", "in-progress", "submitted", "validating", "processing",
    "accepted", "rejected", "deferred", "resolved", "failed",
];
pub const TERMINAL_STATUSES: [&str; 5] = ["accepted", "rejected", "deferred", "resolved", "failed"];  // :66
```

服务端产卡时只写初始态 `presented`；终态由 Batch 3C 写回链写入（`:47-50`、`:65`）。

### 6.3 结构定义（VERIFIED，逐字）

```rust
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct InteractionEnvelope {          // :86-108
    pub id: String,                        // 消息 id 或独立 uuid
    #[serde(rename = "type")]
    pub kind: String,                      // 8 类之一
    pub status: String,                    // INTERACTION_STATUSES 之一
    pub identity: Value,                   // 产生者身份（AI 名 / 角色）
    pub created_at: String,                // ISO 时间戳
    pub title: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub description: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub conclusion: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub evidence: Option<Value>,
    pub payload: Value,                    // 类型专属载荷
}
```

方法：`to_metadata()` → `{ "envelope": <self> }`（`:112-114`）；`from_metadata(&Value) -> Option<Self>`（`:117-120`）；`validate()`（`:125-139`）；自由函数 `validate_metadata_envelope(&Value)`（`:223-228`）。错误枚举 `EnvelopeError { UnknownType(String), UnknownStatus(String), InvalidPayload { kind, detail }, Malformed(String) }`（`:69-83`）。

### 6.4 Schema 版本化（VERIFIED：**没有**）

`InteractionEnvelope` 没有任何信封级版本字段（无 `version` / `schema_version` / `contract_version`）。名字为 `version` 的必填字段只出现在 `proposal` 与 `artifact` 两类 payload 内部（`:157`、`:160`），是业务修订号而非信封 schema 版本。全模块无迁移、无版本分支逻辑。

### 6.5 各类型 payload 的必填字段（VERIFIED，以**代码**为准）

`required_fields`（`:153-179`）：

| type | 必填字段（代码） | 额外约束 |
|---|---|---|
| `informational` | `contentMarkdown` | — |
| `recommendation` | `summary`、`explanationMarkdown`、`benefits`、`risks` | — |
| `proposal` | `proposalType`、`changes`、`impact`、`related`、`version` | — |
| `question` | `groupTitle`、`questions` | `questions` 必须是非空数组（`:199-207`） |
| `decision` | `background`、`impact`、`options` | `options` 必须是非空数组（`:208-216`） |
| `artifact` | `artifactType`、`contentMarkdown`、`version` | — |
| `action-request` | `action`、`target`、`impact`、`permission`、`riskLevel`、`statement` | — |
| `execution-result` | `agentName`、`taskRef`、`executionState`、`summary`、`changedFiles`、`logs` | — |

- 校验只检查**键是否存在**（`obj.contains_key`，`:189-196`），不检查值类型；除 `questions` / `options` 的非空数组外，没有受控词表校验（例如 `executionState`、`riskLevel`、`artifactType` 的取值不受限）。
- **文档注释落后于代码（事实）**：`:142-152` 的注释写的是较短的清单（如「recommendation: `summary`」「decision: `background` + `options`」「artifact: `artifactType` + `contentMarkdown`」「execution-result: `agentName` + `executionState`」），实际代码要求上表的全集。测试 `:395` 的注释亦承认「精简 fixture 本身不再合法」。

### 6.6 生产与消费点（VERIFIED）

- **唯一的生产构造点**：`crates/pm-application/src/conversation_router.rs:737-754`——切换到需求澄清访谈时附一张 `informational` 卡（`status: "presented"`，`identity: {"name": "AI-PM", "role": "需求澄清"}`），`envelope.validate().is_ok()` 才挂到消息 metadata。即：**8 类中只有 `informational` 在 master 上有服务端生产者**。
- 消费点：`crates/pm-application/src/ai_interactions.rs:215-225` 读取 `metadata.envelope.status`，缺信封 → `NotInteractive`，终态 → `Conflict("interaction_already_terminal")`。
- **Goal-chat 不使用本模块**：非测试代码对 `ai_interaction_envelope` 的引用只有上述两处。Goal-chat 有自己的模型输出信封 `TeamEnvelope { reply, structured, retain_action, cognition_digest, discovery_query }` 与解析函数 `parse_envelope`（`crates/pm-application/src/goal_chat/orchestration.rs:110-135`，**fail-open**：非 JSON / 缺 reply → 整段文本作为 reply）——与本模块的 fail-closed、8 类白名单是两套互不相干的契约（细节见 EVIDENCE A §2.5）。

---

## §7 后台任务 claim / lease / fencing 机制对照

### 7.1 对照表（VERIFIED；每格均读自所列源码）

检索式：`rg -l "SKIP LOCKED"`（非测试 Rust，13 个文件）+ 迁移中 `lease_* | claim_* | *generation* | *fenc* | heartbeat* | locked_* | attempt* | max_attempts` 列。

| # | 机制 | 表 | claim 谓词（要点） | 租约列 | 世代 / fencing 列 | 续租 | 最大尝试 | 陈旧 worker 何时被拒 |
|---|---|---|---|---|---|---|---|---|
| 1 | **Outbox 派发器**<br>`crates/pm-infrastructure/src/outbox.rs`（blob `b15f9e990ec9eab6…`） | `integration.outbox_event`（`0001_baseline.sql:2704-2724`） | `(status='pending' AND next_attempt_at<=now()) OR (status='processing' AND locked_until<now())` … `FOR UPDATE OF event SKIP LOCKED LIMIT 1` → `SET status='processing', attempts=attempts+1, locked_until=now()+lease, lease_owner=$1`（`:137-158`） | `lease_owner text`、`locked_until`（**无独立租约列**，复用 `locked_until`） | **无** | 无（租约 `OUTBOX_LEASE_SECS = 60`，`:17`） | `OUTBOX_MAX_ATTEMPTS = 5`，退避 `5s × 2^attempts` → `dead_letter`（`:13-15`、`:213-246`） | **不拒。** `complete` / `fail` / `dead_letter` 均为 `WHERE id = $1`（`:193-204`、`:220-234`、`:259-264`）——租约过期被他人重领后，旧 worker 仍可把事件标成 delivered |
| 2 | **ai_analysis job 队列**<br>`crates/pm-infrastructure/src/job_queue.rs`（blob `47760472c8bb79c1…`） | `integration.job`（`0001_baseline.sql:2666-2680`） | `JOIN ai.project_ai_config cfg ON cfg.project_id=job.project_id AND cfg.enabled AND cfg.automation_mode='ai_lead' WHERE job.job_type=$1 AND ((status='queued' AND available_at<=now()) OR (status='running' AND lease_until<now())) … FOR UPDATE OF job SKIP LOCKED LIMIT 1` → `SET status='running', lease_owner, lease_until`（`:38-61`） | `lease_owner`、`lease_until` | **无** | 无（worker `LEASE_SECS = 3600`，`apps/ai-pm-worker/src/main.rs:27`；轮询 60ms，`:29`） | `MAX_JOB_ATTEMPTS = 5`、`JOB_BACKOFF_BASE_SECS = 5`（`main.rs:21-22`）；DB 列默认 `max_attempts = 5` | **不拒。** `complete` / `fail` 为 `WHERE id = $1`（`:77-87`、`:106-121`） |
| 3 | **Goal-chat 执行**<br>`crates/pm-application/src/goal_chat/execution.rs`（blob `2c065b752e5906f7…`） | `goal_chat.execution`（`0076_goal_chat.sql:219-291`） | 无锁预扫描（`(status='queued' AND available_at<=now()) OR (status='running' AND lease_expires_at<=now())`，`:95-107`）→ 逐候选独立事务：**GoalChat 行 `FOR UPDATE`** → 确认 Active → **Execution `FOR UPDATE SKIP LOCKED`** → 复验 → `running` + `claim_generation+1` + 新 token hash + `attempt_count+1`（模块注释 `:6-9`） | `lease_owner`、`lease_expires_at`、`lease_token_hash bytea`（CHECK：`running` 时 `octet_length(lease_token_hash) = 32`，`0076:255-262`） | `claim_generation bigint DEFAULT 0` | 有：`LEASE_SECS = 300`、`HEARTBEAT_SECS = 60`（`:27-30`）；worker 批量 8、轮询 1500ms（`main.rs:37-38`） | `attempt_count` 列；退避上限 `BACKOFF_CAP_SECS = 300`（`:32`） | **每次写入都拒。** 谓词 `status='running' AND claim_generation=… AND lease_token_hash=… AND lease_expires_at > now()`，一律用数据库时钟；失败返回 `FencingError::StaleClaim`（`:10-12`、`:38-49`）。DB CHECK 按状态强制租约字段空 / 非空（`0076:251-270`） |
| 4 | **Goal-chat 认知刷新**<br>`crates/pm-application/src/goal_chat/refresh.rs`（blob `6b9d52cb8dd9ddd8…`） | `goal_chat.cognition_refresh`（`0078_goal_chat_domain_context.sql:64-143`） | 与 #3 同构（详见 EVIDENCE A §7.4） | 同 #3 | `claim_generation bigint` | 同 #3 | `attempt_count` | 同 #3（`0078:99-121` 状态 CHECK + `chk_cognition_refresh_claim_generation`） |
| 5 | **正式 Task Run（delivery）**<br>`crates/pm-application/src/run_dispatch/claim.rs`（blob `d825a1b1bc1bc51c…`）、`run_context.rs`（blob `abb48b2c577347e4…`）、`recovery.rs`（blob `ce9ddcffd6dc82cd…`） | `delivery.task_run`（`0001_baseline.sql:1894-1960`） | **两阶段**：A 无锁发现候选 project（`(status='queued' AND next_dispatch_at<=now()) OR (status='claimed' AND lease_expires_at<now())`，`claim.rs:354-396`）；B 逐 project：锁 `core.project` → 重查 run `FOR UPDATE OF r SKIP LOCKED` → 锁 task → 复验 → claim（`:316-329`）。终 UPDATE：`SET status='claimed', stage='dispatch', claimed_at=now(), lease_owner, heartbeat_at=now(), lease_expires_at=now()+lease, lease_token_hash, timeout_seconds, lease_generation=COALESCE(lease_generation,0)+1, deadline_at=COALESCE(deadline_at, now()+…), executor_id, execution_mode, lease_client_id WHERE id=$1 AND project_id=$2 AND status='queued'`（`:1025-1043`） | `lease_owner`、`lease_expires_at`、`heartbeat_at`、`lease_token_hash text`（64 hex）、`lease_client_id`、`deadline_at`、`last_agent_heartbeat_at`、`last_progress_at`、`dispatch_attempts`、`next_dispatch_at` | `lease_generation integer DEFAULT 0` | 有：`renew_lease_by_token`（`run_context.rs:631-684`）先 `lock_lease`（`FOR UPDATE OF r`）再 `UPDATE lease_expires_at, heartbeat_at, last_agent_heartbeat_at` 并审计 `renew_run_lease`；心跳默认 60s（`mod.rs:214-219`） | `max_run_attempts = 3`、`max_infrastructure_attempts = 5`（`mod.rs:179-180`）；租约 300s、超时 1800s、截止默认 3600s、心跳失效 900s、无进展 3600s（`:177-184`） | **每次写入都拒，且五重校验**（`run_context::verify_row`，`:124-157`）：token hash 相等 → generation 相等 → `status ∈ {claimed, running}` → 租约未过期 → `deadline_at` 未过。提交管线复用 `lock_lease` 在事务内持行锁重验（`:176-195`）。离线恢复走 `recovery::reacquire_lease`：`generation+1`、新 token、命令改路由并写回 `reacquired_generation`（`recovery.rs:14-17`） |
| 6 | **Review run**<br>`crates/pm-application/src/review/worker.rs`（blob `91ec3f4e301dec05…`） | `delivery.task_run`（`run_kind='review'`） | `SELECT … WHERE run_kind='review' AND status='queued' ORDER BY created_at LIMIT 1 FOR UPDATE SKIP LOCKED` → 过渡守卫 → `UPDATE … SET status='running', started_at=now(), stage=NULL WHERE id=$1 AND project_id=$2 AND run_kind='review' AND status='queued'`（`:157-191`） | **无**（DB CHECK `chk_review_platform_isolation` 强制 review run 的 `lease_token_hash`、`deadline_at`、`lease_generation = 0` 恒空 / 零，`0001:1950`） | **无** | 无 | `max_attempts = max_run_attempts`（`:51`）；卡死回收预算默认 900s → `timed_out`（`:29`、头注 `:5-6`） | **仅凭状态。** 无 token / generation；陈旧与正确 worker 无法区分 |
| 7 | **Run 进程清理账本**<br>`crates/pm-application/src/run_cleanup.rs`（blob `b3b7815bbb7907f2…`） | `delivery.task_run_cleanup`（`0054_task_run_cleanup_claim_fencing.sql`） | `WHERE status IN ('pending','cleaning') AND next_retry_at<=now() … LIMIT $1 FOR UPDATE SKIP LOCKED` → `SET status='cleaning', claim_token=gen_random_uuid(), next_retry_at=now()+300s`（`:75-100`） | `next_retry_at`（`cleaning` 态即租约到期，`0054:8-10`） | **无世代号，但有随机 `claim_token uuid`**（每次领取换新） | 无（`CLEANUP_CLAIM_LEASE_SECS = 300`，`:70`；批量 64） | 列 `max_attempts`（默认 8）→ `needs_human` | **凭 token 拒。** `complete` / `fail` 为 `WHERE run_id=$1 AND status='cleaning' AND claim_token=$2`（`:111-112`、`:137`） |
| 8 | **工作区回收账本**<br>`crates/pm-application/src/workspace_reclamation.rs`（blob `3eb3d71d0e5d89e1…`） | `delivery.workspace_reclamation`（`0055_workspace_reclamation_ledger.sql:3-30`） | `WHERE resource_kind=$1 AND status IN ('pending','cleaning') AND next_retry_at<=now() … LIMIT $2 FOR UPDATE SKIP LOCKED` → `SET status='cleaning', claim_token=gen_random_uuid()`（`:135-149`） | `next_retry_at` | 随机 `claim_token uuid` | 无（`CLAIM_LEASE_SECS = 300`，`:12`；批量 32） | `max_attempts` 默认 8 → `needs_human` | **凭 token 拒**（`claim_token = $3`，`:181`、`:212`、`:260`） |
| 9 | **Docproc 作业**<br>`crates/pm-application/src/docproc_service.rs`（blob `b1619a5dfd5726a8…`） | `docproc.processing_job`（`0016_docproc_domain.sql:100-125`） | `status='pending' OR (status='processing' AND locked_until<now()) … LIMIT 1 FOR UPDATE SKIP LOCKED` → `SET status='processing', lease_owner, locked_until, attempts=attempts+1`（`:452-465`） | `lease_owner`、`locked_until` | **无** | 无（`DEFAULT_LEASE_SECS = 300`，env `DOCPROC_JOB_LEASE_SECS`，`:87`、`:429-432`；作业超时 120s） | `DEFAULT_MAX_ATTEMPTS = 3`（`:89`、`:499-514`） | **仅凭状态**：`complete_job` / `fail_job` 为 `WHERE id=$1 AND status='processing'`（`:485`、`:510`） |
| 10 | **SEM 派发同步**<br>`crates/pm-application/src/run_dispatch/sem_dispatch.rs`（blob `9ae5781bde9830a2…`） | `delivery.task_run`（`executor_kind='sem'`） | **不是租约式领取**：轮询 `executor_kind='sem' AND status IN ('queued','claimed','running')` 的 run（`:462-474`）并与 SEM 对账；幂等键 `sem_request_id`（`0060_sem_dispatch.sql:4-8`） | — | 无（`binding_epoch` 是 SEM 侧快照字段，不是 ai-pm 的租约世代） | — | — | 不适用 |

> `delivery.worker_command` 也有领取列（`claimed_by`、`claim_expires_at`、`claim_count`、`lease_generation`、`reacquired_generation`，`0001_baseline.sql:2246-2258`），其领取循环在 `apps/ai-pm-runner`；本包未逐行读取该循环的 SQL（见证据边界）。

### 7.2 共享助手（VERIFIED）

- **没有**统一的 lease / fencing 抽象 crate 或 trait。各机制各自写 SQL。
- 唯一被跨模块复用的原语在 `crates/pm-application/src/run_context.rs`：`generate_lease_token()`（`:63-71`，32 字节随机 → 64 hex）与 `hash_lease_token(token)`（`:74-81`，sha256 → 小写 hex **字符串**）；`cpk_` 凭据直接复用这两个函数（`device_credential.rs:103-113`）。该文件还提供 `verify_lease` / `lock_lease` / `renew_lease_by_token`，但**绑定 `delivery.task_run`**（`LEASE_SELECT` 硬编码该表，`:101-106`），不是通用件。
- Goal-chat **刻意另写了一份**：`execution.rs:77-87` `generate_token` / `hash_token`，注释「与 run_context::generate_lease_token 同管线，独立实现以免绑定其错误类型」；其 hash 存为 **`bytea`（32 字节）**，而 `task_run.lease_token_hash` 是 **`text`（hex）**——两处存储类型不同。
- **单飞 / 互斥**方面有三处 advisory lock 用法（无封装助手）：
  - 事务级：`SELECT pg_advisory_xact_lock(hashtextextended($1::text, 0))`，键 = `run_id`，用于 `RunCompletedHandler` 的「检查 + 写入」串行化（`crates/pm-infrastructure/src/outbox_handlers.rs:356-362`）；同式见 `crates/pm-application/src/knowledge_indexer.rs:349`（键 = `(revision, provider)`）。
  - 会话级：`crates/pm-application/src/knowledge_write_coordinator.rs`（blob `162afc9999984734…`）`ProjectWriteGuard`——按 `project_id`（Product 维度为 `ai.product_knowledge_write:{product_id}`）串行化知识写入；持锁连接**不归还连接池**，显式 `pg_advisory_unlock` 后 `detach()`；默认等待上限 `DEFAULT_WRITE_LOCK_TIMEOUT_MS = 10_000`，超时 409 `KNOWLEDGE_PROJECT_BUSY`（`:1-75`）。
- 全仓检索 `single.?flight | leader lock | try_lock | once_guard`（非测试）零命中。

### 7.3 各机制的 fencing 强度分层（事实归纳）

1. **generation + 随机 token hash + 租约 + 状态，且每次写入条件化**：#5 正式 Task Run（语义最全：另有 `deadline_at` 绝对截止、心跳 / 无进展双阈值、离线续领 `reacquire_lease`、提交管线持行锁重验）；#3 / #4 Goal-chat（同款思路的精简版：**无 deadline 列**（`execution.rs` 全文无 `deadline`）；续租 `heartbeat` 是无行锁的条件 UPDATE（`execution.rs:236-261`，零行更新即 `StaleClaim`）；终态提交 `finalize_completed` 则先锁 GoalChat 行、再对 Execution 行 `FOR UPDATE` 复验（`:327-367`））。
2. **随机 claim_token + 状态**（无世代号、无续租）：#7、#8。
3. **仅状态**：#6、#9。
4. **仅租约、完成 / 失败不带任何归属校验**：#1、#2。

---

## §8 CUT（Cognition Update …）域

### 8.1 结论（VERIFIED）

在固定提交 `a226774d` 上，**ai-pm 中不存在 CUT 的任何实现**：没有表、没有状态机、没有创建入口（服务或端点）、没有确认者。

### 8.2 检索证据

| 检索 | 结果 |
|---|---|
| `rg -i "CREATE TABLE [a-z_\.]*(cut\|cognition_update\|update_item\|change_request\|cognition_change)" migrations/` | 仅 3 个**子串误命中**（`ai.ai_executor_capability`、`delivery.task_run_execution_authorization`、`goal_chat.execution`——`exe**cut**ion` / `exe**cut**or`），无真实匹配 |
| `rg -n -w "CUT\|Cut\|cut_id\|CognitionUpdate"`（非测试 Rust） | 仅 2 行注释：`crates/pm-application/src/goal_chat/lifecycle.rs:12`、`:13` |
| `rg -l -w "CUT" docs/`（ai-pm 仓库内文档） | 0 个文件 |
| `rg -i "candidate.?intake\|intake_candidate\|receipt"` in `migrations/` | 无相关命中 |
| 全部 schema 清单（`CREATE SCHEMA` 去重） | `ai`、`core`、`delivery`、`design`、`devenv`、`discovery`、`docproc`、`goal_chat`、`governance`、`integration`、`kb`、`pc`、`plan`、`platform`、`projc`、`source`、`viz`（其中 `kb` / `pc` / `projc` / `platform` 已被 0067 删除，见 8.4） |

`lifecycle.rs:12-13` 逐字：「`submitted` 仅表示发送动作已被调用方确认，不代表接收端 Receipt 存在或成功——**Candidate Intake receiver 与 CUT 权威完全不在本模块（协议 Draft 0.2.7 未启用，TB-006）**」「选择成果不等于采纳，也不替代 AI-PM 中的逐条 CUT 确认（HCI-20）」。`0076_goal_chat.sql:25` 同义：「交接仅 sender-side…Candidate Intake receiver / Receipt 表不在 Alpha」。

### 8.3 Goal-chat 是否创建 CUT 或 Task（VERIFIED：**否**）

- `crates/pm-application/src/goal_chat/*.rs`（11 个文件）中**全部 37 条写语句的目标都是 `goal_chat.<table>`**（`INSERT INTO` / `UPDATE` 共 12 张表；`DELETE FROM` 零条）：`execution`、`cognition_refresh`、`subject`、`output`、`output_source`、`main_conversation`、`goal_chat`、`goal`、`message`、`handoff`、`subject_domain_object_activation`、`context_manifest`。
- 该模块对其他 schema **只读**：`delivery.requirement`（`domain_object.rs:230`、`:242`）与 `delivery.work_package`（`:295`、`:312`）。模块内**没有** `outbox::`、`projc.*`、`ai.cognition*`、`ai.change_proposal`、`ai.knowledge_write_operation` 的任何引用。
- `apps/pm-api/src/pm_goal_chat.rs`（659 行）中 `INSERT INTO|UPDATE|DELETE FROM|outbox|create_task|delivery\.task|pm_write` **零命中**。
- 模块外引用 `goal_chat` 的非测试文件只有 7 个：`apps/ai-pm-worker/src/main.rs`（领取循环与模型解析）、`apps/pm-api/src/lib.rs`、`routes.rs:399`（挂路由）、`support.rs:137-139`（错误映射）、`crates/pm-application/src/lib.rs:36`（`pub mod`）、`team_llm_catalog.rs`（注释）。没有任何任务创建链路经过 Goal-chat。
- `goal_chat.handoff` 的读取与写入全部在 `lifecycle.rs`（`:227`、`:251`、`:281`、`:304`、`:323`）；其状态只有 `prepared → submitted`（`0076:400-402`），**没有接收端**。
- 附带事实：`crates/pm-application/src/goal_chat/*.rs` 与 `apps/pm-api/src/pm_goal_chat.rs` 中检索 `audit` **零命中**——Goal-chat 目前不写 `governance.audit_log`。

### 8.4 架构背景（事实）

`migrations/0067_retire_kb_pc_projc.sql:1-7`（blob `7be2e92c6b4fdef1…`）逐字：「架构裁决（2026-12-17）：PC（Product Cognition）/ KB（Knowledge Base）/ ProjC（Project Cognition）由独立仓库 Idevance/cognition 全新演化；ai-pm 不再拥有这三个领域的业务逻辑、领域模型、持久化实现与领域规则，且不为其保留兼容层。」该迁移 `DROP SCHEMA kb / pc / projc / platform CASCADE`（`:52-55`），并删除 `integration.intake_task`、`integration.intake_record`（`:48-49`）。因此 **`projc.proposal`、`pc.proposal`、`kb.*`、intake 表在固定提交上已不存在**，不能作为可复用机制；非测试 Rust 对 `projc.proposal|write_operation` 的引用为零。

### 8.5 ai-pm 中保留的、形态上最接近的既有机制（**均不是 CUT**）

| 机制 | 表 | 状态 | 谁确认 | 出处 |
|---|---|---|---|---|
| S01-04 项目认知条目 | `ai.cognition_run`、`ai.cognition_item` | Run：`pending → collecting → analyzing → completed \| partially_completed \| failed \| cancelled`；条目：`proposed → confirmed \| rejected \| investigation \| deferred \| superseded` | **仅人类**：`POST /v1/pm/projects/{project_id}/cognition/items/{item_id}/decision`，守卫 `require_project_visible` + `require_human_decision_context`（「AI 无确认入口」）。确认时同事务写 `ai.project_knowledge` 并记 `decided_by / decided_at` | `0001_baseline.sql`（两表定义）；`crates/pm-infrastructure/src/repo_cognition.rs:203-292`（`decide_item`，blob `4c25f312ad21d3e0…`）；`apps/pm-api/src/pm_cognition.rs:12`、`:200-208`、`:253-266`（blob `5cb53c95e0fa69f2…`） |
| 外部 Commit 采纳 | `integration.external_commit`、`integration.external_commit_clarification` | `discovered → analyzed → awaiting_adoption → adopted \| closed \| failed`；采纳决定 `approve \| no_update \| rejected` | **人类**（「AI 不自动批准正式变更」）；知识更新走既有 `document_proposal` 管线 | `migrations/0058_external_commit_adoption.sql:8-22`、`:28`、`:62-64` |
| Goal-chat 认知刷新 | `goal_chat.cognition_refresh` | `queued → running → completed \| failed \| cancelled` | 无确认环节（比较 + CAS 写回，详见 EVIDENCE A） | `0078_goal_chat_domain_context.sql:64-143` |
| Goal-chat Handoff | `goal_chat.handoff` | `prepared → submitted` | 无（仅发送端快照） | `0076_goal_chat.sql:373-410` |

---

## §9 审计、事件、幂等基础设施

### 9.1 审计（VERIFIED）

**两张表**

| 表 | 列 | 出处 |
|---|---|---|
| `governance.audit_log` | `id`、`project_id`（**自 `0079:125` 起可空**：unbound 任务事件以 NULL project + 显式 tenant 落审计）、`actor_id NOT NULL`、`action NOT NULL`、`target_type NOT NULL`、`target_id`、`before_data jsonb`、`after_data jsonb`、`compensation_command jsonb`、`compensated_command_id`、`source_event_id`、`analysis_run_id`、`created_at`、`source_kind`、`source_ref`、`actor_client`、`actor_auth_mode`、`actor_identity_id`、`tenant_id NOT NULL`、`claimed_device_id` | `0001_baseline.sql:2503-2523` |
| `governance.tenant_audit_log` | `id`、`tenant_id NOT NULL`、`actor_id NOT NULL`、`actor_identity_id`、`actor_client`、`actor_auth_mode`、`action NOT NULL`、`target_principal_id`、`before_data`、`after_data`、`created_at`、`claimed_device_id`、`target_type`、`target_id` | `0001_baseline.sql:2574-2589` |

`governance.audit_log` **没有唯一约束**（`outbox_handlers.rs:365` 注释：「靠锁内的条件 INSERT 保证唯一」）。

**操作者结构 `AuditActor`**（`crates/pm-application/src/actor.rs:13-21`，blob `9df10bb5…`）：`principal_id`、`identity_id: Option<Uuid>`、`client: Option<String>`、`auth_mode: Option<String>`、`claimed_device_id: Option<Uuid>`。构造：`principal(id)`（`:25-33`，后台 / 系统动作）、`identified(…)`（`:36-49`，HTTP 路径）、`with_claimed_device(…)`（`:52-55`）、`dispatch()`（`:58-60`，= `run_dispatch::DISPATCH_SERVICE_PRINCIPAL`）。语义（`:3-5`）：`actor_id` 始终是执行主体，其余三列描述「谁的身份、用什么形态的 token」，后台动作三列为 NULL。

**助手函数**（全部在 `crates/pm-application/src/pm_write/audit.rs`，blob `1a8814d879412097…`；均为 `pub(crate)`，经 `pm_write/mod.rs:45` `pub use audit::*` 再导出，**只能在 pm-application crate 内调用**）：

```rust
pub(crate) async fn append_audit(
    tx: &mut sqlx::PgConnection, project_id: Uuid, actor: &AuditActor,
    action: &str, target_type: &str, target_id: Option<Uuid>,
) -> Result<(), sqlx::Error>                                   // :39-46；tenant_id 取自 (SELECT tenant_id FROM core.project WHERE id = $2)

pub(crate) async fn append_audit_with_after(
    tx: &mut sqlx::PgConnection, project_id: Uuid, actor: &AuditActor,
    action: &str, target_type: &str, target_id: Option<Uuid>, after: serde_json::Value,
) -> Result<(), sqlx::Error>                                   // :70-78

pub(crate) async fn append_audit_product(
    tx: &mut sqlx::PgConnection, tenant_id: Uuid, actor: &AuditActor,
    action: &str, target_type: &str, target_id: Option<Uuid>,
) -> Result<(), sqlx::Error>                                   // :104-111；project_id 写 NULL，tenant 显式

pub(crate) async fn append_audit_product_with_after(
    tx: &mut sqlx::PgConnection, tenant_id: Uuid, actor: &AuditActor,
    action: &str, target_type: &str, target_id: Option<Uuid>, after: serde_json::Value,
) -> Result<(), sqlx::Error>                                   // :134-142
```

租户级（写 `governance.tenant_audit_log`）：`crates/pm-application/src/pm_write/support.rs:101-110`

```rust
pub(crate) async fn insert_tenant_audit(
    tx: &mut sqlx::Transaction<'static, sqlx::Postgres>, tenant_id: Uuid, actor: &AuditActor,
    action: &str, target_type: &str, target_id: Uuid,
    before: Option<serde_json::Value>, after: Option<serde_json::Value>,
) -> Result<(), sqlx::Error>
```

另有 Run 审计 `run_dispatch::audit_run` / `audit_run_as`（`crates/pm-application/src/run_dispatch/lease.rs:310`、`:369`）；平台后台主体常量 `DISPATCH_SERVICE_PRINCIPAL = Uuid::from_u128(1)`（`lease.rs:249`）。

**用法示例**（`crates/pm-application/src/ai_roles.rs:201-213`）：`append_audit(&mut tx, project_id, actor, "ai_role.enabled", "ai_project_role", Some(row_id)).await?;`——所有助手都接收连接 / 事务，审计行与业务写入同事务提交或回滚。

**Goal-chat 现状**：`crates/pm-application/src/goal_chat/*.rs` 与 `apps/pm-api/src/pm_goal_chat.rs` 中检索 `audit` 零命中——Goal-chat 不写任何审计表。

### 9.2 领域事件 outbox 模式（VERIFIED）

- **端口**（应用层）：`crates/pm-application/src/outbox.rs:29-35`（blob `83470b8ca28321f3…`）
  `trait OutboxAppend { async fn append(&self, tx: &mut Transaction<'a, Postgres>, event: OutboxEvent<'_>) -> Result<Uuid, sqlx::Error>; }`；
  `OutboxEvent { project_id, event_type, aggregate_type, aggregate_id, payload, idempotency_key }`（`:17-25`）。`append` 只接受事务句柄——「让『状态已变、事件却没写』不可表示」（`:3-5`）。
- **直写适配器** `PgOutboxAppend`（`:38-77`，impl 自 `:41`）：`INSERT … ON CONFLICT (tenant_id, idempotency_key) DO NOTHING RETURNING id`（`:52`），冲突时回查既有行。
- **基础设施层写入口**（`crates/pm-infrastructure/src/outbox.rs`）：`append(tx, NewOutboxEvent)`（`:53-71`，项目级，tenant 取自 project）与 `append_team(tx, NewTeamOutboxEvent)`（`:87-104`，Team 级、`project_id = NULL`；0016 放开了该列 NOT NULL）。
- **表** `integration.outbox_event`（`0001_baseline.sql:2704-2724`）：`id`、`project_id`、`event_type`、`aggregate_type`、`aggregate_id`、`payload jsonb`、`status`（CHECK `pending | processing | delivered | dead_letter`）、`attempts`、`max_attempts`（默认 5）、`next_attempt_at`、`locked_until`、`lease_owner`、`last_error`、`idempotency_key NOT NULL`、`schema_version`（默认 1）、`created_at`、`delivered_at`、`tenant_id`。
- **事件目录（单一真源）**：`EventSpec { event_type, event_version: u32, has_handler: bool, enabled_by_default: bool, producer }`（`pm-application/src/outbox.rs:89-102`）；`CATALOG`（`:107` 起）共 19 项：`TaskReady`、`DeliverySubmitted`、`ReviewCompleted`、`RunCompleted`、`DocprocJobCompleted`、`DocprocJobFailed`、`RequirementCreated`、`RequirementRevisionSubmitted`、`RequirementConfirmed`、`RequirementRevisionRejected`、`RequirementSuperseded`、`RequirementWithdrawn`、`RequirementArchived`、`RequirementBasisChanged`、`DesignRevisionSubmitted`、`DesignApproved`、`AdrAccepted`、`AdrSuperseded`、`BaselineFrozen`。查询函数 `event_spec`（`:253`）、`handled_event_types`（`:258`）、`event_is_enabled`（`:275`，环境变量只能在 `has_handler = true` 的集合内收窄）。
- **Handler 注册**（`crates/pm-infrastructure/src/outbox_worker.rs`，blob `7578ec703144cbb1…`）：
  `trait OutboxHandler { async fn handle(&self, event: &ClaimedOutboxEvent) -> Result<(), String>; }`（`:23-26`）；
  `OutboxWorker::new(pool, worker_id).with_handler(event_type, Arc<dyn OutboxHandler>)`（`:51-71`，同类型后注册者覆盖先注册者）；
  `assert_catalog_consistent()`（`:88-101`）启动时校验「注册表 == 事件目录」，不符即 panic；
  `dispatch_once()`（`:113-148`）：`claim` → 查 handler → `Ok` 则 `complete`，`Err` 则 `fail`（退避 / 死信），无 handler 则直接 `dead_letter`；
  `run()`（`:153-170`）空闲轮询 `OUTBOX_IDLE_POLL_MS = 100`。
- **唯一生产装配入口** `register_all_handlers(worker, pool)`（`outbox_handlers.rs:448-461`）：注册 `TaskReady`、`DeliverySubmitted`、`RunCompleted`、`DocprocJobCompleted`、`DocprocJobFailed` 五个 handler。`pm-worker` 与 `ai-pm-worker` 共用同一张 outbox 表（`:416-427`）。

### 9.3 幂等（VERIFIED）

**没有通用的 HTTP `Idempotency-Key` 头中间件或提取器**（在 `apps/pm-api/src/` 检索 `idempot`，只命中各端点自己的 body 字段与一处错误映射）。现存的做法是逐端点、逐域各自实现：

| 做法 | 出处 |
|---|---|
| 摄入端点 `POST /api/v1/events`：`IngestionError::IdempotencyConflict { existing_event_id }` → 409 `{error: "idempotency_conflict", event_id}`；DB `UNIQUE (project_id, source, idempotency_key)` on `integration.inbound_event` | `apps/pm-api/src/routes.rs:12`、`:713-715`；`0001_baseline.sql:4970` |
| 端点 body 字段 `idempotency_key: String`，应用层先查重放（「同 (interaction, idempotency_key) 返回原行零副作用」） | `apps/pm-api/src/pm_interactions.rs:32-36`、`apps/pm-api/src/pm_imports.rs:171`；`crates/pm-application/src/interaction.rs:974-976`、`:1030-1039` |
| Goal-chat 用户消息：`client_submission_id` + `request_payload_fingerprint bytea(32)`，CHECK 按消息种类约束两者同空 / 同非空 | `0076_goal_chat.sql:171-172`、`:185-194`（详见 EVIDENCE A） |
| Outbox：`idempotency_key` 写入即去重 | §9.2 |
| Handler 内：事务级 advisory lock + `INSERT … WHERE NOT EXISTS` 条件插入（因 `audit_log` 无唯一约束） | `outbox_handlers.rs:356-407` |
| MCP 摄入工具参数 `idempotency_key`：「同键不同 payload」拒绝 | `crates/pm-mcp/src/tools.rs:61`、`:228-239` |

可复用的小助手只有 `pm_write::support::is_unique_violation(&sqlx::Error)`（`support.rs:19-21`，判定 `23505`；`pub(crate)`）。

---

## §10 LLM 客户端基础设施

### 10.1 线协议与 HTTP 客户端（VERIFIED）

- **所有 Provider 类型走同一个 OpenAI 兼容面**：`PROVIDER_TYPES` 有 7 种（`openai`、`gemini`、`deepseek`、`glm`、`minimax`、`ollama`、`openai_compatible`，`crates/pm-application/src/team_llm.rs:42-50`），但 `adapter_available(_provider_type) -> bool` **恒为 `true`**（`:54-56`，注释 `:52`：「OpenAI 兼容 `/chat/completions` 面覆盖所有类型」）。即不存在按 provider 类型分派的适配器。
- 请求形态：`POST {endpoint 去尾斜杠}/chat/completions`，`Authorization: Bearer <api_key>`，body `{ "model", "temperature", "messages": [{"role","content"}] }`（`crates/pm-ai/src/conversation_model.rs:150-163`，blob `287a0883…`）；分析适配器另加 `"response_format": { "type": "json_object" }` 且不设 temperature（`crates/pm-ai/src/openai_adapter.rs:127-144`，blob `3109f398…`）。
- HTTP 客户端：`reqwest 0.12`（features `json`、`native-tls`，根 `Cargo.toml:74`）。两处构造方式都固定 `.no_proxy().timeout(..)`：
  - `conversation_model::complete_raw` **每次调用新建一个 client**（`:145-149`，注释：「no_proxy so a stale OS proxy cannot hijack provider traffic; timeout bounds the whole request (connect + headers + body)」）；
  - `OpenAiCompatibleModel::new(base_url, model, api_key, timeout)` 把 timeout 烘进 client，只建一次（`openai_adapter.rs:65-76`）。
- **没有**连接池复用、并发限流、熔断或统一 Gateway 的实现（`team_llm.rs:9-12`、`call_record.rs:10-11` 注释把「统一 Gateway」记为挂账项）。

### 10.2 超时 / 重试 / 温度旋钮（VERIFIED）

| 旋钮 | 取值与出处 |
|---|---|
| 超时来源 | `ResolvedProvider.timeout_secs`（Provider 行，默认 120，CHECK 1..600；`team_llm.rs:290-298`、`0001_baseline.sql:1172`、`:1179`） |
| Goal-chat | `ModelMeta.timeout = Duration::from_secs(resolved.timeout_secs)`（缺省回退 120；`apps/ai-pm-worker/src/main.rs:809-815`、`:878-884`） |
| 意图分类 | `clamp(1, MAX_CLASSIFIER_TIMEOUT_SECS = 8)`——同步请求路径，不吃 provider 长超时（`crates/pm-ai/src/conversation_router_model.rs:29`、`:108`） |
| 连接测试 | `min(timeout_secs, 30)`，`max_tokens: 16`（`team_llm.rs:862`、`:880-885`） |
| 重试：`complete_raw` | **单发、无重试**（`conversation_model.rs:129-141`） |
| 重试：`complete` | 5xx 与超时**各只重试一次**；4xx、空回复立即失败（`:102-127`；模块注释 `:8-13`：「conversation loop has no job-queue backoff layer to lean on」） |
| 重试：分析适配器 | **无**——「backoff belongs to the job layer」（`openai_adapter.rs:136`）；重试由 `integration.job` 的退避承担（§7 #2：`5s × 2^attempts`，上限 5 次） |
| 温度 | 会话 `TEMPERATURE = 0.3`（`conversation_model.rs:37`）；确定性任务传 `0.0`（`repo_model.rs:222`、`commit_model.rs:244`）；Goal-chat 传 `TEMPERATURE`（`main.rs:723`） |

### 10.3 错误分类与用量结构（VERIFIED）

```rust
// crates/pm-ai/src/model.rs:28-37
pub enum ModelError { Timeout, Unavailable(String), BadOutput(String), Configuration(String) }

// crates/pm-ai/src/conversation_model.rs:61-69
pub struct Usage { pub prompt_tokens: i64, pub completion_tokens: i64, pub total_tokens: i64 }

// crates/pm-ai/src/conversation_model.rs:74-78
pub struct ConversationCompletion { pub content: String, pub usage: Option<Usage> }
```

映射规则（`conversation_model.rs:160-195`）：传输超时 → `Timeout`；连接失败 / 其他传输失败 → `Unavailable`；HTTP 5xx → `Unavailable("upstream returned HTTP …")`；4xx → `BadOutput`；信封解析失败 / 无 choices / 空内容 → `BadOutput`。

Goal-chat 的端口只取 `completion.content`，**丢弃 `usage`**（`apps/ai-pm-worker/src/main.rs:727`）。`Usage` 的持久化仅见于 conversation-reply 链（`crates/pm-ai/src/call_record.rs:7-11`）。

### 10.4 现有模型端口（trait）一览（VERIFIED）

| trait | 位置 | 形状 |
|---|---|---|
| `AnalysisModel` | `crates/pm-ai/src/model.rs:58-65` | `analyze(&AnalysisContext, &[SkillId]) -> Result<AnalysisResult, ModelError>` |
| `TeamReplyModel` | `crates/pm-application/src/goal_chat/orchestration.rs:60-66` | `complete(Vec<ModelTurn>, Duration) -> Result<String, ModelFailure>`；`ModelFailure ∈ {Timeout, Transient, Definitive, Configuration}`（`:76-86`） |
| `IntentClassifier` | `crates/pm-application/src/conversation_router.rs:192` | — |
| `CommitAnalysisModel` | `crates/pm-application/src/external_commit.rs:138` | — |
| `RepoAnalysisModel` | `crates/pm-application/src/repo_facts.rs:516` | — |
| `WriteBackModel` | `crates/pm-ai/src/discovery_writeback.rs:423` | — |

### 10.5 现有实现与调用点（VERIFIED）

- `OpenAiCompatibleModel`（分析适配器，`openai_adapter.rs:46-77`）；`RoutedAnalysisModel`（`crates/pm-ai/src/analysis_model.rs:104-192`：**逐次调用**按 `ai_pm_lead` 走角色链解析，包一层 `RecordingAnalysisModel`（`:198-242`）把每次调用写入 `ai.llm_call_record`，usage 传 `None`）；`FakeModel`（开发 / 测试夹具）；worker 私有的 `GoalChatModelPort`（`apps/ai-pm-worker/src/main.rs:696-741`）。
- 直接调 `complete_raw` 的：`crates/pm-ai/src/commit_model.rs:238`、`repo_model.rs:216`、`apps/ai-pm-worker/src/main.rs:717`。调 `complete`（带一次重试）的：`conversation_reply.rs:259`、`conversation_router_model.rs:111`、`writeback_model.rs:130`、`discovery_orchestrator.rs:1575`。
- **每个适配器各自在调用前解析模型**（`resolve_model_for_role` / `select_model_for_role`），拿到 `ResolvedProvider { provider_id, endpoint, model, api_key, timeout_secs, model_ref }`（`team_llm.rs:1275-1285`）后把 `endpoint / api_key / model / timeout` 逐个传给 HTTP 函数。**不存在**持有 endpoint+key 的共享「LLM 客户端」对象；跨 crate 共享的只有解析结果结构 `ResolvedProvider`、HTTP 函数 `complete` / `complete_raw`、错误枚举 `ModelError` 与用量结构 `Usage`。
- crate 依赖方向：`pm-ai` 的 `[dependencies]` 含 `pm-application`、`pm-infrastructure`、`pm-domain`（`crates/pm-ai/Cargo.toml`）；`pm-application` 的 `[dependencies]`（`crates/pm-application/Cargo.toml:6-28`）只含 `pm-domain`（`:12`），对 `pm-ai` / `pm-infrastructure` 的依赖仅出现在 `[dev-dependencies]`（`:29-36`）。因此 Goal-chat（在 pm-application 内）无法直接使用 pm-ai 的类型，只能在 worker 装配层用私有端口桥接——`orchestration.rs:59` 注释：「编排层模型端口（worker 装配层以 pm-ai 的 chat-completions 端口实现）」。

---

## 证据边界 / UNKNOWN

### A. 方法边界

- 全程只读；**未运行任何构建、测试或数据库语句**。下文 B 类结论均未经运行验证。
- 只覆盖 `D:/projects/ai-pm` 固定提交。**未读**：`Idevance/dev-ai-om` 的设计 / 治理文档（EVIDENCE C 覆盖）、`Idevance/cognition`、lmms 签发侧、Runner 与 Harness 的部署配置、前端。
- 行号以固定提交的工作区文件为准；所有被引用文件均通过 `git diff --quiet a226774d -- <path>` 返回 0。

### B. INFERRED（由已读文本推导，未运行验证）

| 位置 | 推导结论 | 依据 |
|---|---|---|
| §4.5 | 为 `goal_chat_team_lead` 写 Team 策略 / 项目覆盖行会触发 CHECK 违例；Goal-chat 在 master 上恒落 `general` 模型 | `0018:93-97`、`:117-121` 的 CHECK 只列 7 值；无后续迁移放宽；无测试写入该 role |
| §1.4 | 生产库中每个项目 Role 的版本历史恒为一行 `1.0` | 非测试代码仅一处 INSERT，版本号为字面量 |
| §7.3 | fencing 强度分层 | 对各机制 SQL 的归纳 |
| §2.3 | 不存在「登记 Agent」的端点 | `INSERT INTO core.tenant_agent` / `core.principal` 的写入点检索 |

### C. 未逐行阅读 / UNKNOWN

| # | 事项 | 已做到的程度 |
|---|---|---|
| 1 | `delivery.worker_command` 的领取与 fencing SQL | **UNKNOWN**——只读到列定义（`0001_baseline.sql:2236-2259`）与 `recovery.rs` 对 `reacquired_generation` 的引用；领取循环在 `apps/ai-pm-runner/src/runner_loop.rs`，未读 |
| 2 | Task Run 的 claimability 门禁（`claimability_assessment`，门①②③）全文 | 只读了候选发现 SQL 与领取终 UPDATE；门禁细节未读 |
| 3 | 13 态 Task 状态机的合法迁移表 `task_transition::allowed_edges()`（`crates/pm-domain/src/task_transition.rs:32`） | **UNKNOWN**——未枚举 |
| 4 | `integration.external_commit` 的 Rust 实现与澄清子状态机 | 只读迁移 `0058` |
| 5 | `ai.cognition_item` 的创建路径（`start_run`）与条目派生 | 只读 `decide_item`（`repo_cognition.rs:203-292`） |
| 6 | `crates/pm-mcp` 工具层授权（`require_project_member` 在工具层的调用矩阵、`pm_claim_task` 六步） | 未覆盖；仅引用了 `pm-mcp/src/caller.rs` 与 `cpk_` 相关片段 |
| 7 | `EventCatalog` 各项的 `has_handler` / `enabled_by_default` 取值 | 仅列出 19 个事件名，并核实 `TaskReady` 一项 |
| 8 | `knowledge_indexer.rs:349` 的 advisory lock 完整语义 | 仅 grep 命中 |
| 9 | `AI_PM_SECRET_KEY` 的运维注入方式与是否轮换 | **UNKNOWN**——未查部署配置 |
| 10 | `discovery_orchestrator.rs` / `conversation_reply.rs` / `writeback_model.rs` 的模型调用内部（提示词、裁剪、降级） | 仅读模块头注与调用点 |
| 11 | 各部署环境的实际数据库是否曾被手工 `ALTER` 放宽 CHECK | **UNKNOWN**——只能以迁移文件为准 |
| 12 | Goal-chat 内部（表、编排、刷新、Handoff 细节） | 由 EVIDENCE A 覆盖，本包仅引用 |
| 13 | lmms JWT 的签发规则（`purpose` 声明的可信度） | 不在本仓库 |

### D. 「不存在」类结论及其检索依据

| 结论 | 检索式（均零命中或仅注释 / 误命中） |
|---|---|
| ai-pm 中无 CUT 表 / 代码 / 文档 | `CREATE TABLE …(cut\|cognition_update\|update_item\|change_request\|cognition_change)`；`rg -w "CUT\|Cut\|cut_id\|CognitionUpdate"`；`rg -l -w "CUT" docs/` |
| 无成本 / 配额 / 预算 / 计费表或列 | `CREATE TABLE …(token\|cost\|quota\|usage\|budget\|billing\|credit)`；列名含 `cost\|quota\|budget\|price\|credit` |
| 无 Product 作用域的模型策略 | `product` in `team_llm.rs` / `team_llm_catalog.rs`（仅 2 处注释）；策略表主键仅 `tenant_id` / `(tenant_id, project_id)` |
| Agent 身份不携带模型 / Provider 配置 | `core.principal`、`core.tenant_agent`、`ai.agent_definition`、`ai.project_agent_member`、`ai.ai_executor_capability` 的全部列 |
| 无统一 lease / fencing 抽象 crate | `rg -l "SKIP LOCKED"` 的 13 个文件各自写 SQL；`single.?flight\|leader lock\|try_lock\|once_guard` 零命中 |
| 无通用 HTTP `Idempotency-Key` 中间件 | `rg -i "idempot" apps/pm-api/src/` |
| Role 版本不含模型绑定 / 系统提示词 / 工具清单 | `ai.ai_role_version` 6 列 + 5 条种子 JSON |
| Goal-chat 不创建 Task / CUT、不写审计 | Goal-chat 模块 37 条写语句全部指向 `goal_chat.*`；`audit` 在模块与 `pm_goal_chat.rs` 中零命中 |
| Response Envelope 无 schema 版本字段 | `InteractionEnvelope` 结构体 |
| 正式 Task 域无 Handoff | `rg -i "handoff" migrations/` 仅命中 `0076` |
