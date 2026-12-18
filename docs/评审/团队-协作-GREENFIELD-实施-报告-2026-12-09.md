# TEAM-COLLAB Greenfield 实施报告（2026-12-09）

- Status: **已实施、已本地验证；未合并（PR #55 待 Owner 评审授权）**
- Task: TEAM-COLLAB-GREENFIELD-001 — Project-Team Ownership & Team-wide Collaboration 直接实施
- Implementation authority: `Idevance/ai-pm`（分支 `feat/team-wide-collaboration-greenfield`，基线 `master@1e85c77d75cf145838f1068f3c1850fe07261f3d`）
- Documentation authority: `Idevance/dev-ai-om`（分支 `docs/team-wide-collaboration-greenfield`，基线 `main@2b69ca52ab1e587bbc3ffa5880ba78753de97fa3`）
- Policy baseline: [Idevance AI Knowledge and Access Baseline V1.1](../designs/IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md)
- Ownership model: [Project Team Ownership Model V1](../designs/PROJECT-TEAM-OWNERSHIP-MODEL-V1.md)
- Implementation plan: [Team-wide Collaboration Implementation Plan V1](../designs/IDEVANCE-TEAM-WIDE-COLLABORATION-IMPLEMENTATION-PLAN-V1.md)

## 1. 结论速览

| 目标 | 状态 |
|---|---|
| 每个 Project 归属且只归属一个 Team（`core.project.team_id NOT NULL` + 同租户复合外键） | 已实施（迁移 0063） |
| Team 有效人类成员默认读取/发现/协作 Team 全部 Product/Project/普通知识 | 已实施（统一 `CallerScope` 可见性谓词，服务端执法） |
| Product/Project Member 降级为责任/分工/汇报记录（不再是普通读取门槛） | 已实施 |
| Product–Project Link 仅业务关联（双端同 Team 同租户；不决定归属、不授予访问） | 已实施 |
| AI/Agent/Runner/Service 不继承人类 Team-wide 权限 | 已实施（`ExplicitGrant` 通道保持显式 `project_member` 行口径） |
| Tenant 隔离严格（复合外键 + 服务端租户配对） | 已实施 |
| 不引入对象 ACL/文档授权/关系授权/复杂角色矩阵 | 已遵守（仅 Team Owner/Member 两级 + 少量受保护操作） |
| 正式知识确认 = owning Team 一名有效人类成员（作者自认允许，无 quorum/grant） | 已实施（`ensure_governance_authorized` 统一改写） |
| Project close/delete/reopen = owning Team Owner（受保护） | 已实施 |
| 普通元数据编辑 = owning Team 任意成员 | 已实施 |
| Approver Grant 旧授权面删除（表 + REST + 服务函数） | 已实施（迁移 0064） |
| Project Team 转移（受保护、审计、双 Owner 确认） | **未实现**（V1 预留；见 §9） |
| PC Product-scoped 数据模型迁移（PC-PROD-01 落库） | **未实现**（本任务范围外；见 §9） |
| KB Source/Document/Memory Team 化迁移 | **未实现**（KB 保持项目绑定存储；可见性已按 Project owning Team 放开；见 §9） |

## 2. 数据库结构变更（迁移 0063/0064/0065）

### 0063 `team_project_ownership.sql`

- `core.team` / `core.product` 补 `UNIQUE (tenant_id, id)` 复合锚（Project 已有 `uq_project_tenant_id`，复用不重建）。
- `core.project` 新增 `team_id uuid NOT NULL`（Greenfield 无存量数据，直接 NOT NULL 落地，无回填/双写/兼容层）。
- 同租户复合外键：`project(tenant_id, team_id) → team(tenant_id, id)`、`product(tenant_id, team_id) → team`、`team_member(tenant_id, team_id) → team`、`product_member(tenant_id, product_id) → product`、`product_project_link(tenant_id, product_id|project_id) → product|project`。既有单列 FK（含 CASCADE 语义）保留——复合 FK 只新增同租户配对约束。
- `project_member` 已有复合 FK `fk_project_member_tenant_project`（0001），复用。
- 索引 `idx_project_team_status ON core.project (team_id, status)`。

### 0064 `drop_approver_grant.sql`

- `DROP TABLE core.approver_grant`；旧「Lead OR 显式 Approver」双轨授权废止，历史审计行不受影响。

### 0065 `system_team_fixture_anchor.sql`

- SYSTEM_TENANT（0x10，0019 先例）内幂等播种 dev-off 人类主体 + System Team（`FIXTURE_TEAM = Uuid::from_u128(0x7ea1)`）+ dev-off Owner 成员行。仅供集成测试夹具与本地种子；生产租户从不受影响（上游 tid 1:1 镜像建租户，永不等于 SYSTEM_TENANT）。

## 3. 授权逻辑变更（服务端执法点）

### 3.1 统一可见性原语（`pm-application/src/authz.rs`）

- `CallerScope { TrustedHuman, ExplicitGrant }`：分流真源 = 鉴权层 `auth_mode`。`interactive` / `off`（可信交互人类会话）→ `TrustedHuman`；`api_key` / `client_credential` / `service` / `unknown`（机器/委托凭据）→ `ExplicitGrant`（保守降级，杜绝凭据通道借用 Team 面）。
- `project_visibility_predicate(scope, project_ref, principal_bind)`：统一 SQL EXISTS 谓词。`TrustedHuman` = owning Team 的 `core.team_member` 行 + 主体 `kind='human'` + `is_active` + 项目未软删；`ExplicitGrant` = 显式 `core.project_member` 行（与历史口径逐字一致）。
- `is_active_human_team_member` / `ensure_active_human_team_member` / `is_project_team_owner`：Team 授权原语（普通协作资格 / 受保护操作资格）。

### 3.2 消费面切换（同一谓词，全站一致）

- `pm-api support.rs::project_visible / require_project_visible / require_task_project`：签名改为接收 `&AuthedPrincipal`（约 130 个 handler 调用点脚本化迁移）。
- 列表仓储（`repo_lists` 的 projects/requirements/tasks/milestones/approvals/decisions/audit_logs/requirement_revisions、`repo_runs` 的 runs 三法、`repo_acceptance_read::list_artifacts`、`repo_customer` 客户可见性）：trait 增 `scope` 参数，SQL 内联分通道谓词。
- `product.rs`：Product 列表/档案/名册/Link/任务反查全部改 owning-Team 口径；`list_project_products` 按通道分流。
- `feeds.rs::product_feed_handler`、`project_member.rs::caller_can_see_members`：Team 口径。
- `visualization/resolver.rs::probe_visible_objects`：批量可见性按通道分流。
- `retrieval/validator.rs::collect_validation_inputs`（AI 检索纵深防御第二道）：`RetrievalCaller.auth_mode` 分流——交互人类以自身 Team/Tenant 范围检索；Agent/凭据通道不扩大。
- MCP（`pm-mcp/caller.rs::ensure_member / authorize`）：按 `HumanActor.auth_mode` 分流——人类 JWT 走 Team 口径（人类经 MCP 检索保持自身范围）；cpk 设备凭据保持显式成员行。

### 3.3 治理确认闸统一（`pm-application/src/approver.rs`）

- `ensure_governance_authorized(pool, project_id, principal_id)` 重写为 **owning Team 有效人类成员**（SQL 内核验 `kind='human'` + `is_active` + 成员行；事务内复核语义由各消费域保持）。消费方（requirement 确认/验收、interaction、PC proposal/publish、ProjC proposal/publish/conflict）签名不变，一行换闸全部生效。
- `grant_approver / revoke_approver / list_approvers / is_project_lead` 删除；`apps/pm-api/src/pm_approvers.rs` 路由模块删除。

### 3.4 受保护生命周期（Project）

- `archive.rs::is_project_lifecycle_manager`（关联 Products 的任意有效 Product Owner，DR-PA-05②）**废止**——Link 是业务关联，不是授权边。
- close / delete / reopen 守卫 = `authz::is_project_team_owner`（owning Team Owner）。
- 普通元数据编辑（`project_info.rs` PATCH name/description）= owning Team 任意成员（可见性守卫执法）。

### 3.5 Project 创建（`bootstrap.rs`）

- `BootstrapRequest` 增加 `team_id`（必填）；服务端校验 Team 与租户同租户 + 真实调用者是该 Team 有效人类成员（合成 owner 夹具路径只校验 Team 存在性）。
- `POST /v1/pm/projects` 契约：`team_id` 必填；跨租户 Team → 400（不泄露存在性）；创建者写为 `project_member(owner)` 责任记录。

### 3.6 Product 创建与 Link（`product.rs`）

- `create_product`：Team Owner 独占废止 → 任意有效人类 Team Member 可创建；创建者即首位 Product Owner（责任记录）。`first_owner_principal_id` 请求参数删除。
- `create_product_link / end_product_link`：Team Owner ∪ Product Owner 废止 → owning Team 任意有效成员；Link 双端必须同一 owning Team（服务端校验 + DB 复合外键双保险）。

### 3.7 保留的旧模型（按任务要求）

- Product Owner 生命周期（abandon/suspend/resume）、Product Member 平权管理、Team Owner 恢复性任命：保留（责任/生命周期语义）。
- Project Member 管理（grant/revoke/transfer owner）：保留（责任/分工记录；`is_project_manager` 含 Team Owner 短路）。
- Team 行政面（成员管理/邀请/LLM Provider/目录）：保留 Team Owner 专属（受保护操作清单内）。
- `ensure_trusted_context` / `require_human_decision_context`：保留（正式确认的交互人类上下文门槛，AI/API Key/设备凭据恒 403）。

## 4. PC / ProjC / KB / AI 检索变更

| 领域 | 数据归属（未变） | 人类可见范围（已实施） | 确认门槛（已实施） |
|---|---|---|---|
| PC（`pc.*`，Project-scoped 存储） | Project | Project owning Team（`TrustedHuman` 谓词） | owning Team 一名有效人类成员（`ensure_formal_authorized` → 统一闸） |
| ProjC（`projc.*`） | Project | Project owning Team | 同上 |
| KB（`kb.*`；document/memory 仍带 `project_id NOT NULL`） | Project 绑定存储（Team 化迁移未做） | 关联 Project 的 owning Team | document revision confirm / memory review：交互人类 + owning Team 成员（route 可见性闸已 Team 化；`ensure_project_writable`/CAS/审计保留） |
| 统一检索 | — | 调用者人类身份的 Team/Tenant 范围（validator 分流） | 不适用 |
| Requirement / Task / ADR / Design / Analysis / Delivery / Review | Project | Project owning Team | 治理命令走统一闸；写入保持既有流程 |

未改变（按任务红线）：PC 不改 Product-scoped（存储迁移范围外）；KB 不改 Team-owned 存储；不通过 Product–Project Link 推导归属；ProjC `implements` 确认权威仍在 ProjC/Project。

## 5. API 与前端变更

### API 契约（不保留旧权限参数/兼容行为）

- `POST /v1/pm/projects`：`team_id` 必填；响应体带 `team_id`。
- `GET /v1/pm/projects`、`GET /v1/pm/projects/{id}`：项目行带 `team_id`；列表为 owning-Team 范围。
- `POST /v1/pm/teams/{team_id}/products`：body 去掉 `first_owner_principal_id`；任意 Team Member 可创建。
- `GET /v1/pm/teams/{team_id}/products`：Team 全量（Member 过滤废止）。
- `/v1/pm/projects/{id}/approvers*`：**删除**（Approver Grant 面退役）。
- 错误码新增 `team_member_required`（Product 创建/Link 资格），`team_owner_required`/`product_owner_required` 保留于生命周期面。

### 前端（ai-frontend）

- Project 创建（`ProjectCreateView.vue`）：owning Team 下拉必选（单 Team 自动选中；多 Team 显式选择；无 Team 行阻断提交并提示）；payload 带 `team_id`。
- Product 创建（`ProductCreateView.vue`）：三步向导简化为两步（去掉 First Owner 选择）；Team-Owner-only 准入移除（任意成员可进入）；复核页展示「创建人即初始 Owner」。
- Product 列表（`ProductsListView.vue`）：Create 按钮对全体成员可见；身份脚注改为 Team-wide 协作口径。
- i18n（en/zh-CN）：project-create/team products/settings members 文案与新模型对齐（含 `authNote` 责任记录表述）。
- 契约注释清理：`api/projects.ts`、`api/products.ts`、Project 列表/设置页陈旧「Product Owner 守卫」「Product Member 授权面」表述更新。

## 6. 删除的旧授权逻辑与兼容代码

- `core.approver_grant` 表（迁移 0064 删除）+ `grant/revoke/list_approvers` + `is_project_lead` + `pm_approvers.rs` 路由 + `pm-api lib.rs` 注册。
- `is_project_lifecycle_manager`（DR-PA-05② Product-Owner-延伸守卫）。
- Product 创建 Team-Owner-only + 首位 Owner 指定参数；Link 双 Owner 写权。
- `list_products` 的 Member 过滤分支；`product_profile/members/links/tasks` 的 `product_member` EXISTS 门槛；`feeds` Product Member 门槛。
- 可见性 SQL 的 `core.project_member` 人类读门槛（约 40 处内联 EXISTS 统一替换为分通道谓词）。
- 无任何过渡开关/fallback/兼容分支（Greenfield 规则遵守）。

## 7. 测试证据

环境：一次性本地容器 `aipm-teamwide-test-pg`（postgres:16，端口 16437，调优 max_locks/fsync 与 PA-08 CI 同口径）；与既有运行栈完全隔离，未触碰任何既有数据库。

| 项 | 命令 | 结果 |
|---|---|---|
| pm-api 全部测试目标（除 e2e_flow 网络例） | `cargo test -p pm-api [全部 --test 目标] -- --test-threads 2` | **505 passed / 0 failed（API-EXIT=0）** |
| pm-application 全部测试目标（除 q10_*） | `cargo test -p pm-application [全部 --test 目标] -- --test-threads 2` | 670 passed / 1 failed（traceability 边界例，随后修复并单测 2/2 绿） |
| pm-infrastructure + pm-mcp | `cargo test -p pm-infrastructure -p pm-mcp` | 13 passed / 1 failed（core_schema 计数 22→21 已随 0064 更新并复测绿） |
| `q10_*`（单独跑，AGENTS 规则 6） | `cargo test -p pm-application --test q10_race_closure --test q10_r3_snapshot_check --test q10_classify_matrix -- --test-threads 1` | **18/18 绿**（14+2+2） |
| 专项验收（新增） | `cargo test -p pm-api --test team_project_ownership` | **9/9 绿**（Team 必填/跨租户双层拒绝/Team-wide 可见性/显式通道隔离/治理闸/Owner 落位/同 Team Link/owned bootstrap 资格） |
| 前端类型检查 | `pnpm typecheck` | 绿（exit 0） |
| 前端单测 | `pnpm test:unit` | **1440/1440 绿** |
| 前端 lint | `pnpm lint` | 0 错误（含既有 25 文件格式漂移收口） |
| 前端生产构建 + release guard | `pnpm build` | 绿（mock 门禁通过） |
| 空库初始化 | sqlx::test 每用例独立空库全量重放迁移 0001–0065 | 全链通过（含 0063/0064/0065） |

环境性失败（非本次改动引入，master 基线同环境同样失败）：`e2e_flow` 3 例依赖内网 GitLab（192.168.2.16 SSH 不可达）。

测试迁移过程中的语义修订（均记录于对应提交）：
- 旧「同租户非成员即 404」边界例改写为**跨 Team** 边界（visibility/acceptance/command_center/project_members/pm_cognition/pm_traceability/intake/pa07_reads/run_events/project_delivery）。
- 治理闸例改写为 Team 口径：普通项目成员（owning Team 成员）**可确认**；AI/服务/Team 外真人 403（pc_proposal/projc_formal_chain/pm_requirement/acp_comm_face）。
- 夹具锚收口：0065 `fixture_team_id(tenant)` 惰性锚 + 各 JWT 夹具主体补 fixture-team 成员行；`principal_identity` 计数排除 dev-off 锚；`bootstrap_read` 计数同步；`bootstrap_read` synthetic 路径对新租户惰性回退。

- 专项验收：`apps/pm-api/tests/team_project_ownership.rs`（新建，覆盖任务书阶段 F 矩阵：Team 必填/跨租户拒绝/DB 复合外键/Team-wide 可见性/显式通道隔离/治理确认/Team Member 建 Product/同 Team Link/owned bootstrap 资格）。
- 全量回归：`cargo test -p pm-api -p pm-application -p pm-infrastructure -p pm-mcp --no-fail-fast -- --skip q10`（AGENTS.md 规则 6）。
- `q10_*` 单独执行：`cargo test -p pm-application --test q10_race_closure --test q10_r3_snapshot_check --test q10_classify_matrix`。
- 前端：`pnpm typecheck` / `pnpm test:unit`（1440/1440）/ `pnpm lint` / `pnpm build`（production，release-guard 通过）。
- 空库初始化：sqlx::test 每用例于独立空库全量重放迁移 0001–0065（本批 0063/0064/0065 随全量套件隐式验证）；另以专用一次性容器（端口 16437）承载，未触碰任何既有数据库。

### 7.1 GitHub PR CI（2026-12-10 核验）

核验对象：`Idevance/ai-pm` PR #55，HEAD `dde41297dbf7a2dae4e69a80bdc6e9a910e8d580`。

| 工作流 | GitHub Run | 结果 |
|---|---:|---|
| PA-07 Blast Radius Regression | 349 | **success**（unit、integration 均通过） |
| PA-08 Registry Portability | 415 | **success**（包含 Linux full tests shards 1–4、doctests、public-registry-build、Windows mirror） |
| Frontend CI | 87 | **pending**（frontend job queued；本次核验时尚未执行完毕） |

**CI 状态结论：** PA-07 与 PA-08 已通过；Frontend CI 尚未完成，因此本报告不宣称 PR #55 全部 CI 通过。该 CI 结果仅对应上述精确 HEAD；若 PR head 变化，必须重新核验。

## 8. 与目标模型的偏差登记（以源码为准的最简正确实现）

1. **KB 存储未 Team 化**：`kb.document/kb.memory` 仍为项目绑定。人类可见性已按 Project owning Team 放开；「Team-owned Source/Document/Memory + 可选 Project 关联」维持为后续独立迁移（Phase 5 未实施），本批不静默重解释 `project_id`。
2. **PC 仍为 Project-scoped 存储**：PC-PROD-01 的 Product-scoped 数据模型属独立批准的后续迁移；本批仅完成其授权前置（Team-wide 读/确认）。认知域文档状态标签已相应更新。
3. **`update_task`（pm_writes）租户级守卫未变**：A2 审计发现的既有缺口（tenant-only、无项目可见性检查）为独立安全问题，不在本任务范围；已在本报告 §9 登记待办。
4. **`GET /v1/pm/principals` 补租户过滤**：借本批「Tenant 隔离严格」要求顺带收口（原来跨租户身份可列举——越权披露）；以调用者租户 `tenant_member` 行为界。
5. **API Key 人类通道降级为显式口径**：`CallerScope::from_auth_mode` 把 `api_key` 归入 `ExplicitGrant`（保守处理——人类 API Key 只保留显式项目授权行），比「人类身份即 Team 面」更严格，符合「AI/凭据不继承 Team-wide」的红线精神。

## 9. 尚未解决的问题及影响

| 项 | 影响 | 后续 |
|---|---|---|
| Project Team 转移 API（受保护、审计、源/目标 Team Owner 确认） | 现无转移入口；模型已预留（受保护语义明确、审计纪律不变） | 独立任务：两阶段确认协议 + 审计事件 |
| KB Team 化存储迁移（Source/Document/Memory 脱离单项目绑定） | KB 资产仍随项目；Team 级共享复用未实现 | 独立迁移 + 检索影响设计（Phase 5） |
| PC Product-scoped 落库（PC-PROD-01） | PC 语义仍随项目存储；产品级语义身份未落地 | 独立迁移（表映射/事件/API 设计已在 PC-PROD 系列） |
| `update_task` 租户级守卫缺口 | 同租户他项目成员可经 REST 改任务（既有行为） | 独立安全收口任务 |
| 审计 SSE `/v1/pm/events/stream` 无租户过滤（A2 审计发现） | 任意已认证主体可收全部租户审计帧（既有行为） | 独立安全收口任务 |
| docproc job 读面租户级守卫缺口（A2 审计发现） | 同租户可读任意转换产物（既有行为） | 独立安全收口任务 |
| 系统管理员 == Team Owner 折叠（admin_config） | 平台管理面无独立角色（既有设计，注释已声明收紧时机） | 待 SaaS 化决策 |

## 10. 文档状态声明

- 本报告所述「已实施」= 代码已写入 `feat/team-wide-collaboration-greenfield` 分支并通过本地验证；**未合并**（PR 待 Owner 授权与评审）。
- 「已测试」以 §7 回填的命令与结果为准；未列出的能力一律视为未验证。
- 既有设计文档（Baseline/Ownership Model/Implementation Plan）已按各自状态段更新：目标策略与已实施事实分离，历史回填/候选归属推断流程标注 Greenfield 废止。
