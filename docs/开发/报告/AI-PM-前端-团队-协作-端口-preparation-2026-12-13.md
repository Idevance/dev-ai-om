# Idevance/ai-pm-frontend TEAM-COLLAB 移植 — 只读准备报告（2026-12-13）

- Status: **Preparation evidence report（只读准备）** — 非实现授权、非契约冻结
- 观察时间: 2026-12-13
- 触发: [ai-pm-frontend Issue #5](https://github.com/Idevance/ai-pm-frontend/issues/5) 执行简报（TEAM-COLLAB 前端移植）首要约束检查 — 后端依赖未就绪，按简报 §2 进入只读准备模式
- 关联: Backend [Idevance/ai-pm PR #55](https://github.com/Idevance/ai-pm/pull/55)（未合并）；Merge Plan [Idevance/dev-ai-om PR #33](https://github.com/Idevance/dev-ai-om/pull/33) / #34（0067 重编号；其复审 P1 已登记「FE 仓库 17 个 TEAM-COLLAB 核心文件缺失、createProject 无 team_id 并后必败」）

## 1. 观察基线与信息来源

| 仓库 / 对象 | 基线 | 状态 |
|---|---|---|
| `Idevance/ai-pm` PR #55（`feat/team-wide-collaboration-greenfield`） | HEAD `3b77345739ae92ae43459f151d8026ccc079e078` | **OPEN，未合并**（`mergedAt: null`，2026-12-13 实测） |
| `Idevance/ai-pm-frontend` | `origin/main` = `6fccd56be681adbe5b63442adf475a9711846598` | 与执行简报声明的基线一致 |
| 前端迁移源 | PR #55 HEAD `3b77345739ae92ae43459f151d8026ccc079e078:ai-frontend/` 完整目录 | **全量迁移源**：递归 Git tree 共 1,230 个文件；与 `ai-pm-frontend/main@6fccd56` 比较，1,190 个 blob 完全相同、40 个同路径内容不同、0 个源路径缺失，目标另有 40 个独有文件。详见[全量迁移盘点](https://github.com/Idevance/dev-ai-om/blob/main/docs/dev/reports/ai-frontend-to-ai-pm-frontend-full-tree-inventory-2026-12-13.md) |

信息来源（全部按 `3b773457` 精确核对）：`apps/pm-api/src/pm_lists.rs`（create_project_handler）、`apps/pm-api/src/products.rs`、`apps/pm-api/src/team_llm_guard.rs`、`crates/pm-application/src/product.rs`、`crates/pm-application/src/authz.rs`、`crates/pm-application/src/bootstrap.rs`、`crates/pm-application/src/rows.rs`、`crates/pm-infrastructure/src/repo_lists.rs`、`crates/pm-infrastructure/src/repo_platform_ops.rs`、`apps/pm-api/src/principals.rs`（me_handler）、`apps/pm-api/src/project_info.rs`（diff）、`migrations/0063_team_project_ownership.sql`。前端按 `6fccd56` 逐文件读取。

覆盖限制：仅静态源码核对；未运行后端、未发起任何 API 请求；PR #55 合并前契约仍可能变化。

**事实 / 推断区分**：本文标注「✓ 已核对」的均为源码事实；涉及行为推断处已显式标注。

## 2. 字段级 API 契约映射（后端 @ `3b773457`）

### 2.1 `POST /v1/pm/projects`（pm_lists.rs:129 + bootstrap.rs:289-320）

| 字段 | 类型 | 必填 | 前端 @ `6fccd56` 现状 | 判定 |
|---|---|---|---|---|
| `team_id` | Uuid | **必填**（serde 无 default） | `createProject`（`src/api/projects.ts:5-12`）不提交 | **不兼容·致命**：缺字段走 axum Json 提取器拒绝（400/422，非 JSON body）；与 PR #34 复审 P1 结论一致 |
| `code` / `name` | String | 必填（trim 非空） | 一致 | 兼容 |
| `description` | String(default "") | 可选 | 一致 | 兼容 |
| `customer_id` | Option\<Uuid\> | 可选（须调用者可见） | 一致 | 兼容 |

- 服务端事实源：tenant 取自认证上下文，不信任客户端 tenant/team 配对；校验 team 存在于本租户**且**调用者为该 Team active 人类成员（`kind='human' AND is_active`，bootstrap.rs:289-320）。
- 成功响应 `201` = `ProjectRow`（rows.rs:36）：`{id, team_id, customer_id, customer_name, customer_status, code, name, description, status, revision, created_at, updated_at}`。
- 错误契约（裸 `{"message"}`）：400 `project code and name are required`；400 `customer \`{id}\` not found or archived`；400 `team \`{team_id}\` not found or caller is not an active member of it`；409 `project code \`{code}\` already exists`；403 机器/委托通道（`ExplicitGrantDenied`）。

### 2.2 项目可见性与列表（authz.rs:59、repo_lists.rs:76）

- `ProjectRow` 含 `team_id`；前端 `Project`（`src/api/types.ts:37`）与 `ProjectInfo`（`projects.ts:21`）**均缺 `team_id`**。
- 可见性谓词：交互人类（TrustedHuman）= owning Team `team_member` 行 + active human + 项目未软删（**Team-wide，无需 project_member 行**）；Agent/凭据通道（ExplicitGrant）= 显式 `project_member` 行。
- 推断（已核对谓词方向）：用户可见项目的 `team_id` 必然命中其 memberships → 前端无需新增 API 即可解析 Team 名。

### 2.3 `POST /v1/pm/teams/{team_id}/products`（products.rs:142 + product.rs:211）

| 项 | 后端 | 前端 @ `6fccd56` 现状 | 判定 |
|---|---|---|---|
| body | `{name, description?}`；name trim 非空、≤120 chars → 400 `invalid product name` | `CreateProductBody = {name, description?, first_owner_principal_id}`（`products.ts:55-59`），视图提交该字段（`ProductCreateView.vue:109`） | **不兼容**：serde 默认忽略未知字段（不致 500），但违反契约且掩盖创建者语义，必须删除 |
| 首位 Owner | **创建者即首位 Product Owner**（服务端写 `product_member role='owner'`，注释明确「责任/生命周期记录；非读取 ACL」） | 三步向导第 2 步选择 First Owner | **不兼容**：整段 First Owner 选择流程移除 |
| 授权 | `guard_team`（跨租户 → 404 `team not found`）+ TrustedHuman（403 `trusted_human_required`）+ active 人类成员（403 `team member required`） | 仅 Team Owner 可进入（`isOwner` 门控，`ProductCreateView.vue:123`） | **不兼容**：Owner-only 前端限制移除 |
| 响应 | `201` = `ProductProfile {id, team_id, key, name, description, status, updated_at}` | 前端 `ProductProfile` 类型一致 | 兼容；注意响应**无 owner 字段** |

### 2.4 Team Product 读面（product.rs:342/377/414）

- `GET /v1/pm/teams/{team_id}/products`（`{"items": [...]}`，无分页）、`GET /v1/pm/products/{id}`、产品成员表统一口径：**owning Team active 人类成员全量可读**（列表为 Team 全量，不再「Owner 全量 / Member 过滤」）；非成员/机器通道一律 **404**（非 403）。
- 前端 `listProducts` 注释口径过时；`ProductsListView.vue:116` 的 403→受限态映射失效。

### 2.5 Team 选择数据源：`GET /v1/pm/me`（principals.rs:29）

- 返回 `memberships: [{team_id, team_name, role, status:"active"}]`（active `team_member` + active human principal）+ `team` + `onboarding_required`。
- 前端 `teamStore.memberships`（`stores/team.ts:31`，`TeamMembership` 类型）已就位，可直接复用。

### 2.6 其他受影响面（diff 核对）

- `PATCH /v1/pm/projects/{id}`：守卫从 lifecycle_manager（Product Owner）改为 project_visible（= owning Team 成员即可改 name/description）；close/reopen/delete 守卫不变。前端 `updateProjectInfo` 请求/响应形状不变。
- 项目级 `owner-transfer` 端点仍存在（project_members.rs:46）——`SettingsProjectMembersView` 现有功能保留（Project Owner 责任转移 ≠ Team transfer；Team transfer V1 无 API）。
- Stop condition 检查：**未发现与执行简报描述不一致的后端 API**（team_id 必填 / 无 first_owner_principal_id / Team-wide 授权均与简报 §3 吻合）。

## 3. 17 文件不兼容清单（前端 @ `6fccd56`）

| 文件 | 不兼容点 |
|---|---|
| `src/api/projects.ts` | `createProject` 缺必填 `team_id`；`ProjectInfo`/`Project` 缺 `team_id`；守卫注释过时 |
| `src/api/products.ts` | `CreateProductBody.first_owner_principal_id` 须删；`listProducts`/`fetchProduct` 注释过时；错误码表缺 `team_member_required` |
| `src/views/project/create/ProjectCreateView.vue` | 无 Team 选择器；提交无 `team_id`；V1 契约注释需更新 |
| `src/views/project/create/ProjectCreateView.test.ts` | 4 例不覆盖 Team 分支；成功用例将因缺 team_id 失败 |
| `locales/{en,zh-CN}/s01/project-create.yaml` | 缺单团队/多团队/零团队/选择必填键 |
| `src/views/settings/team/products/ProductCreateView.vue` | `isOwner` 重定向门控；第 2 步 First Owner 整段；提交废弃字段 |
| `src/views/settings/team/products/ProductCreateView.test.ts` | 含「submits {name, first_owner_principal_id}」「redirects plain team members」——须反向重写 |
| `src/views/settings/team/products/ProductsListView.vue` | 创建入口 `v-if="isOwner"`（:166）；`authority: isOwner`（:237）；403→受限态失效；成员表「—」回退成死路径 |
| `src/views/settings/team/products/ProductsListView.test.ts` | 「hides Create Product for plain team members」语义反转；「restricted state (PX)」403 前提失效 |
| `locales/{en,zh-CN}/team/products.yaml` | stepOwner/ownerMandatory/onlyFirstOwner 等键需替换为「创建者即 Owner」语义 |
| `src/views/project/list/ProjectListView.vue` | 不展示 owning Team |
| `src/views/project/settings/SettingsProjectGeneralView.vue` | 仅 Customer，缺 Team 归属行 |
| `src/views/project/settings/SettingsProjectMembersView.vue` | **无契约冲突**（责任关系保留；owner-transfer 仍在）；仅需文案澄清 |
| `locales/{en,zh-CN}/settings.yaml` | `project.general` 区缺 teamLabel/teamHelp |

## 4. 实施计划（PR #55 合并后执行；分支 `feat/team-collab-frontend-port`）

1. **前置**：记录后端实际 merge commit SHA 作为契约锚；从最新 `origin/main` 建分支；确认工作树干净。
2. **API 层先行**：`createProject` 增必填 `team_id`；`Project`/`ProjectInfo` 增 `team_id`；`CreateProductBody` 删 `first_owner_principal_id`；更新契约注释（错误码表、404 口径、Team-wide 授权）。
3. **ProjectCreateView**：`teamStore.load()` 后按 memberships 渲染——0 团队 → 禁用提交 + 说明 Alert（不发请求）；1 团队 → 自动选定（展示不可改）；多团队 → 必选 Select + 校验错态；提交恒带所选 `team_id`；后端 400/409/403 按 `errorMessage` 精确展示，无 fallback/静默重试；i18n en+zh。
4. **ProductCreateView**：移除 `isOwner` 重定向与第 2 步；两步化（基本信息 → Review）；Review 显示「创建者将成为初始 Product Owner」；跳转以响应 `id` 为准；i18n en+zh。
5. **ProductsListView**：创建入口放宽至所有 active 成员；404 错误路径处理；`authority` 展示语义修正；清理死路径回退。
6. **Project views**：列表/General 增加 owning Team（名称从 `teamStore.memberships` 解析，缺失回退显示 id）；MembersView 仅补文案。
7. **测试**（简报 §5 十二项全覆盖）：#1-#6 → ProjectCreateView + projects API 层（含「零团队不发请求」spy 断言零调用）；#7-#11 → Product/Products 视图（含「请求体不含 `first_owner_principal_id`」负断言）；#12 → en/zh 逐 key 覆盖。所有 Owner 门控反转的旧用例重写。
8. **验收**：`pnpm typecheck` / `test:unit` / `lint` / `build`（`install --frozen-lockfile` 仅按需），逐条记录退出码与计数；lint 存量 CRLF 伪缺陷如实报告，不关规则、不动无关文件。
9. **收尾**：有意义 commits → 推送 `feat/team-collab-frontend-port` → Draft PR（引 Issue #5 + Backend PR #55），不自行合并；不得宣布 Release Ready。

## 5. 风险清单

1. **契约漂移（最高）**：PR #55 未合并且独立复审为 CHANGES_REQUIRED（后端 A-F 全 PASS；合并冻结待 Owner 裁决前端处置与 P2-2 口径）。实施必须以 merge commit 为锚；发现偏差按 Stop condition 停对应部分。
2. **`team_role` 语义漂移**（复审 P2-2）：`/v1/pm/me` 的 `team_role` 实为租户角色口径已在复审登记。本移植将产品创建门控从 `teamRole==="owner"` 改为「active 成员即放行」，降低对该字段依赖；`ProductsListView` 身份标签仍用它，实施时不得新增依赖。
3. **404 vs 403 口径**：Team-wide 面非成员一律 404（含跨租户 404 不泄露存在性）；前端受限态当前绑 403，须重映射，避免把「不可见」渲染成「受限」。
4. **零团队边界**：正常流程 onboarding 门保证登录用户 ≥1 membership，但仍需显式零团队防御分支（后端 400 TeamNotFound 兜底）。
5. **ProductProfile 无 owner 字段**：「创建者信息以服务端响应为准」的证据只能通过「跳转用响应 id + 详情/成员表服务端数据」落实，测试断言需相应设计。
6. **列表页计数行为变化**：产品成员表全 Team 可读后，「—」回退与对应用例变死路径，须清理而非保留假覆盖。
7. **基线漂移**：FE main 与 PR #55 双向都在动；实施日重新 fetch，从当时 main 建分支并全套重跑。
8. **lint 环境伪缺陷**：本机 `autocrlf=true` 检出致 CRLF lint exit 1（无 .gitattributes；blob 本身 LF）——如实报告，勿误判为代码缺陷。
9. **全量源树迁移，不做目录覆盖**：PR #55 HEAD 中 `ai-frontend/` 是 1,230 文件的完整迁移源，不是仅供语义参考的历史样本。当前 `ai-pm-frontend/main` 已有全部 1,230 个对应路径（1,190 个 blob 相同、40 个 blob 不同），并有 40 个目标独有文件。后续逐项审查 40 个差异并保留目标独有内容；不得把旧目录整体覆盖到目标仓库。完整盘点见 [迁移 inventory](https://github.com/Idevance/dev-ai-om/blob/main/docs/dev/reports/ai-frontend-to-ai-pm-frontend-full-tree-inventory-2026-12-13.md)。

## 6. 未知项

- PR #55 最终合并形态（含 43 个历史 ai-frontend diff 的 Merge Plan 处置结果）。
- P2-2（`team_role` 口径）在合并前的修复方案对 `/v1/pm/me` 响应形状的影响（当前映射按 `3b773457` 实测形状记录）。
- 前端实施日 `origin/main` 的实际 HEAD（FSR 系列工作流活跃）。


## 7. 2026-12-13 全量源树盘点更正

此前 §1/§5 将 PR #55 中的 `ai-frontend/` 描述为仅供语义参考的历史树，这一定位不正确，现予更正：它是需要迁移到独立仓库 `Idevance/ai-pm-frontend` 的完整前端源树。

按源 commit `3b77345739ae92ae43459f151d8026ccc079e078` 与目标 `main@6fccd56be681adbe5b63442adf475a9711846598` 的递归 Git tree / blob SHA 比较：
- 源文件 1,230；
- 同路径且 blob 相同 1,190；
- 同路径但内容不同 40；
- 目标缺失源路径 0；
- 目标独有文件 40。

因此，路径层面的全量迁移已完成；剩余工作是 40 个差异文件的逐项审查、保留目标仓库独有的 FSR/独立化改造，以及 TEAM-COLLAB 最终 API 契约收敛。此前“17 个核心文件”只表示 TEAM-COLLAB 契约移植清单，不表示整个前端迁移范围或缺失路径数量。

详细文件清单与后续执行规则见：[ai-frontend → ai-pm-frontend 全量迁移盘点](https://github.com/Idevance/dev-ai-om/blob/main/docs/dev/reports/ai-frontend-to-ai-pm-frontend-full-tree-inventory-2026-12-13.md)。


## 8. 最终执行拆分与验收门槛（本节优先于早期单一实施计划）

本报告原有 §4 是 **TEAM-COLLAB 契约适配计划**，不是全量前端迁移计划。现将整体工作明确拆为两个可分别跟踪、最终共同验收的工作流。

### Workstream A — 全量前端迁移核对（不依赖 PR #55 合并）

**目标**：确认旧 `ai-frontend/` 的有效应用能力已由独立仓库承载，且迁移没有静默丢失或覆盖目标仓库新增能力。

- 历史源锚：`Idevance/ai-pm@3b77345739ae92ae43459f151d8026ccc079e078:ai-frontend/`。
- 已知路径事实：1,230 个源文件路径全部存在于目标基线；1,190 个 blob 相同；40 个同路径 blob 不同；目标另有 40 个独有文件。
- 不得整体覆盖或重新复制 1,230 个文件；路径存在不等于功能等价，blob 不同也不自动意味着目标实现错误。
- 对 40 个差异文件逐项记录处置：`Port`（源端有效行为迁入）、`Adapt`（适配独立仓库架构）、`Retain`（保留目标实现）、`Replace`（由目标侧等价实现替代）、`Drop`（有证据说明不再需要）。
- 每个 `Drop` 必须记录理由和受影响行为；不得因旧目录在后端仓库被删除、PR diff 未显示或文件路径已存在而默认丢弃。
- 保护全部 40 个目标独有文件；特别核对 FSR Standalone/Connected 隔离、task-core/runtime、独立仓库边界、Docker/build、E2E、CI 暂停保护。
- 对完整应用面做覆盖确认：routes、stores、components、styles、locales、assets、scripts、build/release、unit tests、E2E。无需逐字节复制，但每项有效能力必须能映射到目标实现或有明确 Drop 理由。

**Workstream A 验收**：
1. 40/40 差异文件都有逐文件 disposition、理由和证据链接。
2. 40/40 目标独有文件仍存在；相关独立化功能与测试未回归。
3. 全量应用能力清单无未解释缺口；未知项显式登记，不可标记完成。
4. 在目标仓库当前 HEAD 执行并记录 typecheck、unit tests（文件/用例数量）、lint、build，以及相关前端 Playwright；任何未执行项标记为 Not Run，不得计为通过。
5. 真实后端 E2E 单列，记录环境和精确 backend SHA；未执行不得声称端到端通过。

### Workstream B — TEAM-COLLAB 后端契约适配（依赖 PR #55 合并）

**目标**：完成原 §2/§3/§4 的字段级契约适配与 17 个文件范围的改造。

- PR #55 合并前不实施依赖最终 API 形状的代码改动；可以进行 Workstream A 的只读差异审查。
- 合并后重新 fetch 后端与前端；记录 backend merge commit SHA 和 frontend implementation base SHA。
- 以实际 merge commit 重新核对 Project create/list、Team membership、Product create/read、错误码、权限谓词；不得仅凭 PR head 假定最终契约未变。
- 若合并后的实现与本报告字段映射有任何差异，先更新契约映射和测试，再实施对应代码；触发 stop condition 时停止受影响的契约改动。
- 维持 §3 的 Project Team 选择、Team Product 创建者即首位 Owner、Team-wide 读取等业务要求，但最终以合并后源码为契约事实源。

**权限语义硬约束**：
- 不得将 Tenant Owner 角色当成 owning Team 的 Team Owner 或 active Team membership。
- 不得将 `team_role` 字段名当作真实 Team membership/Team role 证据；必须追踪其服务端来源和语义。
- Product 创建放行条件以服务端 TrustedHuman + owning Team active human membership 为准；前端不得用 Tenant Owner 角色代替。
- Product Owner / Project Member 是责任记录，不是 Team-wide 人类读取授权来源。
- 非成员/跨租户资源不可见的 404 语义必须与最终后端一致；不得把 404 误映射成普通 403 权限受限态。

**Workstream B 验收**：
1. Project 创建始终提交用户明确选择或唯一可用 Team 的 `team_id`；零 Team 不发请求，多 Team 不静默猜选。
2. Product 创建不再提交 `first_owner_principal_id`，active Team 人类成员不受 Owner-only UI 门控。
3. Project / Product 类型、列表、详情、错误处理与最终 backend merge SHA 一致。
4. en / zh-CN 文案与测试覆盖所有新状态和权限边界。
5. 原 §3 的文件改造和 §4 的 12 项测试证据逐项关闭；必要时按实际 diff 扩展，不得机械限定在 17 个文件。

### 联合完成定义

- Workstream A 与 B 分别报告状态，不得互相代替。
- 可以出现 `Migration Audit Complete` 但 `TEAM-COLLAB Compatible` 未完成的中间状态。
- 只有 A、B 均通过，且完整前端验证证据齐全，才可声明前端迁移与 TEAM-COLLAB 适配完成。
- Draft PR 的创建/合并权限仍按 Owner 指令执行；本报告本身不构成实现授权或合并授权。

### 对早期段落的解释

§3 的“17 文件”是 TEAM-COLLAB 契约差异清单，不是完整迁移文件清单；§4 的九步是 Workstream B 的实施计划。此前“43 个 ai-frontend diff 文件仅供语义参考”的描述已被 §1、§5、§7 的全量源树事实取代，不得再据此把完整源树降格为仅参考材料。
