# DEV-TASK-027 — Slice 7：前端全仓调用关系与 Issue / Risk / Blocker 功能覆盖审计

- Task: `DEV-TASK-027`（登记册工作单 `FRONTEND-7` = `AUD-FE-7A` + `AUD-FE-7B`；`AUD-FE-7C` 统一矩阵另文交付）
- Status: **COMPLETED (author audit)** — 静态源码审计；runtime NOT VERIFIED；无实施授权
- Date: 2026-12-15
- 前序收口对象：Slice 6 `CF-03`（Requirement 旧导出调用可达性 NOT VERIFIED → 本轮收口）与 `CF-09`（IRB 前端消费覆盖 NOT VERIFIED → 本轮收口）
- 统一缺口总表：[DEV-TASK-027-UNIFIED-FRONTEND-BACKEND-CONTRACT-GAP-MATRIX-2026-12-15.md](DEV-TASK-027-UNIFIED-FRONTEND-BACKEND-CONTRACT-GAP-MATRIX-2026-12-15.md)

## 1. 固定源码基线与核验

| 仓库 | 固定 commit | 核验结果 | 远端 HEAD（审计时点） | 漂移 |
|---|---|---|---|---|
| `Idevance/ai-pm` | `44bd2be64838032f409708d817d80c7959c0ded3` | 可读（`git rev-parse --verify` 通过；2026-12-13 19:13+0800 PR #55 merge） | `origin/master = 44bd2be6` | 无漂移（固定 commit 恰为远端 HEAD） |
| `Idevance/ai-pm-frontend` | `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c` | 可读；本地工作树 HEAD 恰为该 commit 且 `git status` 干净 | `origin/main = 26a0d913` | 无漂移 |

后端源码一律经 `git show 44bd2be6:<path>` 读取（本地 ai-pm 工作树 HEAD 为 `deace023`，属其他分支工作，**不作为证据来源**）。所有引用均给出 `git ls-tree` 返回的 blob SHA 与行号。

## 2. 方法与扫描范围

- 全部扫描基于固定 commit 的完整树（`git grep <pattern> <commit> -- <pathspec>`），非工作树、非 GitHub 搜索。
- 前端扫描范围：`src/**/*.ts|tsx|vue`、`packages/**`（含 `packages/contracts`、`packages/http`）；测试文件（`*.test.ts`、`build/mock-plugin.ts` 消费面）单独归类。
- 六目标符号 + 三模块路径均做：定义定位 → 全仓引用（直接 import / 别名 `@/` 路径 / re-export / barrel / 动态 import / 同名本地函数甄别 / mock 同名实现甄别）→ 上游调用链 → 路由挂载核验。
- IRB 域扫描通道：API URL 模式、标识符（英）、DTO 字段、状态枚举、页面中文文案、i18n key、mock 路由、聚合读模型（command-center / readiness / feeds / workspace-view）、组件层命名。
- 静态纪律：本报告不做运行时、HTTP、DB、测试执行；"恒空/必败"类结论均为**确定性静态推断**（谓词与词表不相交），单独标注。

## 3. 审计任务 A — Requirement 旧 API 全仓调用追踪

### 3.1 符号定义与请求目标（前端 `26a0d913`）

| 符号 | 定义位置（blob） | 请求方法与 URL | 请求体形状 |
|---|---|---|---|
| `createRevision` | `src/api/pm.ts:92`（blob `a73ca57210b5a0e1c3703a4bc1ae9a63135e6d27`） | POST `/v1/pm/requirements/{id}/revisions` | `{ content: { markdown } }` |
| `approveRevision` | `src/api/pm.ts:100`（同上） | POST `/v1/pm/requirements/{id}/revisions/{rid}/approve` | 无 body |
| `createDraftRevision` | `src/api/requirements.ts:220`（blob `9758010b9a21c8bfe6dae179f7ed905ef37b5a52`） | POST `/v1/pm/requirements/{id}/revisions` | `DraftRevisionInput { markdown, summary? }`（`:163`） |
| `submitRevision` | `src/api/requirements.ts:241` | POST `/v1/pm/requirements/{id}/revisions/{rid}/submit` | `{}` |
| `confirmRevision` | `src/api/requirements.ts:248` | POST `/v1/pm/requirements/{id}/revisions/{rid}/confirm` | `ConfirmRevisionInput { expected_content_hash, expected_current_revision_id?, expected_row_revision? }`（`:168`） |
| `rejectRevision` | `src/api/requirements.ts:264` | POST `/v1/pm/requirements/{id}/revisions/{rid}/reject` | `{ reason }` |

### 3.2 全仓引用分类（范围 = src + packages，固定树完整扫描）

| 符号 | 生产引用 | 测试引用 | 分类 |
|---|---|---|---|
| `createRevision` | **零**（无任何 import；`src/api/mock/fixtures.ts:517` 同名函数是 mock 服务**自身实现**，非对 pm.ts 的引用） | 零 | `DEFINITION_ONLY` |
| `approveRevision` | **零**（同上；`fixtures.ts:545` 为 mock 内部实现；`requirements.ts:6` 注释提及退役，非引用） | 零 | `DEFINITION_ONLY` |
| `createDraftRevision` | `requirement-commands.ts:13`（import）、`:47`（upsertDraft 分支）、`:66`（draftAndSubmit） | 4 个测试文件 mock（见 3.4） | `ACTIVE_PRODUCTION_CALL` |
| `submitRevision` | `requirement-commands.ts:14,57,67` | 同上 | `ACTIVE_PRODUCTION_CALL` |
| `confirmRevision` | `RequirementsView.vue:13`（import）、`:312`（调用） | `RequirementsView.test.ts:28` | `ACTIVE_PRODUCTION_CALL` |
| `rejectRevision` | `RequirementsView.vue:19`（import）、`:327`（调用） | 同上 | `ACTIVE_PRODUCTION_CALL` |

同名甄别（防误报）：
- `AdrDetailView.vue:168` 与 `TechnicalDesignDetailView.vue:195` 的本地 `submitRevision` 是**页面内同名本地函数**（模板按钮 `@click` 用，调用 `@/api/designs` 的 `submitAdrRevision`，blob `cb37212b…`），与 `@/api/requirements` 无关。
- `dirty-guard-pages.test.ts`、三个需求视图 `.test.ts` 中的符号均为 `vi.mock('@/api/requirements')` 注入的 mock 本地别名，属 `TEST_ONLY`。
- 无 barrel / re-export / 生产动态 import 命中三个模块（动态 import 命中仅测试的 `importOriginal`）。

### 3.3 生产调用链（新生命周期）

```
路由挂载（均为生产路由）
├─ navigation.ts:193  /project/requirements                → RequirementsView.vue（blob 86ddf40e）
│    ├─ confirmRevision :312 / rejectRevision :327（直连 API）
│    └─ requirement-commands.ts（blob 2ff0074）upsertDraft / submitDraft / draftAndSubmit
├─ router/index.ts:676 /project/requirements/:requirementId → RequirementDetailView.vue（blob 69d0f9c）
│    └─ requirement-commands.ts（:38 import）
└─ router/index.ts:649 /project/requirements/:requirementId/history → RequirementHistoryView.vue（blob 10b2988）
     └─ draftAndSubmit（:23 import）
```

`requirement-commands.ts` 编排语义：最新修订为 draft 则 `updateDraftRevision`（PATCH，`requirements.ts:230`）否则 `createDraftRevision`；提交走 `submitRevision`；`draftAndSubmit` = create+submit 两步。

### 3.4 测试引用清单（TEST_ONLY）

`src/router/dirty-guard-pages.test.ts`（blob `624b3789`）、`RequirementDetailView.test.ts`、`RequirementHistoryView.test.ts`、`RequirementsView.test.ts`（blob `5c9102a4`）——全部 mock 的是**新 API**（`@/api/requirements`）符号；旧符号（create/approveRevision）在测试中零引用。

### 3.5 后端路由对照（`44bd2be6`）

`apps/pm-api/src/pm_requirements.rs`（blob `6665cdd49e1c5870ec30a18995ac0a1c5628e6e6`）router `:510–583`：

| 后端路由 | handler（行） | 前端符号 | 契约比对 |
|---|---|---|---|
| POST `/v1/pm/requirements/{id}/revisions` | `create_draft` `:101` | `createDraftRevision` | **MATCH**：`DraftRevisionRequest { markdown, summary?, basis_finding_ids? }`（`crates/pm-application/src/requirement.rs:145`）↔ 前端 `{markdown, summary?}`（第三字段可选缺省合法） |
| PATCH `…/revisions/{rid}` | `update_draft` `:118` | `updateDraftRevision` | MATCH |
| POST `…/revisions/{rid}/submit` | `submit_revision` `:141` | `submitRevision` | MATCH |
| POST `…/revisions/{rid}/confirm` | `confirm_revision` `:159`（含 `require_human_decision_context` + `criteria_drift_since` 透出） | `confirmRevision` | **MATCH**：`ConfirmRevisionRequest`（requirement.rs:156）↔ 前端 `ConfirmRevisionInput`；`criteria_drift` 响应字段前端已声明（Q-12 注释一致） |
| POST `…/revisions/{rid}/reject` | `reject_revision` `:190` | `rejectRevision` | MATCH（`RejectRevisionRequest` requirement.rs:165） |
| POST `…/withdraw` / `restore` / `archive` | `:216+` | `withdrawRequirement` / `restoreRequirement` / `archiveRequirement`（requirements.ts:282+） | MATCH（本轮顺带核验存在性） |
| GET `/v1/pm/requirements/{id}/revisions` | `pm_lists.rs:45`（blob `25009bfd6664659e581812a7dcfa28e90be40ce3`） | `listRevisions`（pm.ts:84，历史列表） | MATCH |
| `/v1/pm/projects/{pid}/requirement-review-queue` / `requirement-baseline` / `requirements/{id}/impact` | `pm_requirement_read.rs:22–33`（blob `3f105dbddfa7aa2a5a4ef64bd0f584ec61f47478`） | requirement-read.ts 三函数 | MATCH（三消费页：RequirementReviewView / RequirementBaselineView / RequirementImpactView，均路由挂载） |
| **`/approve` 路由** | **全仓不存在**（`routes.rs` blob `8e9acbd505b4319feac18c89639fa7784958e193` 与 pm_requirements.rs 均无 approve） | `approveRevision` 指向 404 | 已退役（S02D-04） |

### 3.6 任务 A 结论与发现

**FA-01（P3，CONFIRMED-STATIC）— pm.ts 旧符号为死导出，其中 `approveRevision` 指向已退役路由。**
`createRevision` / `approveRevision` 在固定树 src+packages 全范围零 import、零测试引用、零 re-export（`DEFINITION_ONLY`）。若未来被误接线：`createRevision` 的 `{content:{markdown}}` 体不匹配后端 `DraftRevisionRequest`（必填 `markdown` 在顶层，缺失将 4xx）；`approveRevision` 直接命中不存在的 `/approve` 路由（404）。当前风险=潜在误用面，非活动缺陷。
→ **收口 Slice 6 CF-03**：CF-03 的开放问题"未证明页面仍调用旧导出（code search 不可用）"现以固定树全量引用扫描证明：**无任何调用方**。CF-03 状态由 `CONFIRMED stale export; reachability NOT VERIFIED` 更新为 `CONFIRMED dead export（reachability = NONE）`。移除/隔离旧导出属实施动作，**不在本轮授权内**。

**FA-02（P3，CONFIRMED-STATIC）— dev mock 服务停留在旧契约。**
`src/api/mock/fixtures.ts`（blob `c797fb912007185e066d586445b10fe39db056f8`）的 `resolveMock`（`:1299` 起）对需求修订域仅注册：POST `/revisions`（`:1308`，读 `payload.content?.markdown` = 旧 `pm.ts` 形状）与 POST `/approve`（`:1324`，旧定稿语义）、GET `/revisions` 历史（`:1922`）。**未注册** submit / confirm / reject / withdraw / restore / archive。后果（静态推断）：mock 模式（`VITE_USE_MOCK=1`，`build/mock-plugin.ts` 未匹配→代理）下，新 API `createDraftRevision` 发 `{markdown}` 无 `content` 包裹 → mock 返回 400 "content.markdown is required"；即使新建成功，submit/confirm/reject 无处理器 → 落代理/404。dev-only 缺陷，不影响真后端路径；视图测试直接 mock API 模块，故未暴露此缺口。

## 4. 审计任务 B — Issue / Risk / Blocker 前后端功能映射

### 4.1 后端能力清单（`44bd2be6`）

来源：`apps/pm-api/src/issue_risk.rs`（blob `82d6c45c98d45c173c635feda862521c71a0180e`）+ `crates/pm-application/src/issue_risk.rs`（PA-05-01 V1 最小集，落 0052 `delivery.*` schema）。

**路由（issue_risk.rs `:44–74`）**

| 业务对象 | 能力 | 路由 | handler（行） | 请求 / 响应 |
|---|---|---|---|---|
| Issue | Create | POST `/v1/pm/projects/{pid}/issues` | `create_issue_handler` `:142` | `IssueBody { title, description?, severity? }` `:103` → 201 `{id}` |
| Issue | Read/List | GET `/v1/pm/projects/{pid}/issues`（`?status=`） | `list_issues_handler` `:165` | → `{items:[IssueRow]}` |
| Issue | Resolve | POST `/v1/pm/issues/{id}/resolve` | `:182` | → 204；迁移 open→resolved |
| Issue | Cancel | POST `/v1/pm/issues/{id}/cancel` | `:208` | `CancelBody { reason }`（必填）→ 204；open→cancelled |
| Risk | Create | POST `/v1/pm/projects/{pid}/risks` | `create_risk_handler` `:235` | `RiskBody { title, description?, impact?, probability? }` → 201 `{id}`；初始态 `identified`（app `:274` 一带） |
| Risk | Read/List | GET `/v1/pm/projects/{pid}/risks`（`?status=`） | `list_risks_handler` `:258` | → `{items:[RiskRow]}`；SELECT 字段 id/project_id/title/description/impact/probability/status/created_at（app `:340–364`） |
| Risk | Mitigate | POST `/v1/pm/risks/{id}/mitigate` | `risk_transition_handler` `:275` | → 204；identified→mitigating |
| Risk | Close | POST `/v1/pm/risks/{id}/close` | 同上（闭包 `to="closed"`） | → 204；identified→closed 或 mitigating→closed |
| Blocker | Create | POST `/v1/pm/projects/{pid}/blockers` | `create_blocker_handler` `:302` | `BlockerBody { title, description?, blocked_task_id? }` → 201 `{id}` |
| Blocker | Read/List | GET `/v1/pm/projects/{pid}/blockers`（`?status=`） | `list_blockers_handler` `:324` | → `{items:[BlockerRow]}` |
| Blocker | Clear | POST `/v1/pm/blockers/{id}/clear` | `clear_blocker_handler` `:341` | → 204；open→cleared（不联动 task 状态，V1 显式不双向联动） |

**状态机（app issue_risk.rs 头注 `:6–10`）**
- Issue：`open → resolved | cancelled`（终态完整性由 DB CHECK 强制）
- Risk：`identified → mitigating → closed`；迁移矩阵 `("identified","mitigating") | ("identified","closed") | ("mitigating","closed")`（app `:313–315`）
- Blocker：`open → cleared`

**权限与门**：create/list 走 `require_project_visible`（owning-Team 可见性，不可见 404 不泄露存在性）+ create 另加 `require_human_decision_context`（机器通道 403）；五个 ID 级写入口统一 `require_entity_write_context`（`:91`）：`GuardQueryRepo` 租户锚定归属解析（跨租户/不存在→404）→ 项目可见性 → 人工决策门，全部先于迁移与审计（DEV-TASK-038-SECURITY-04 R1/R-04-03）。历史疑点 IRBA-01（2026-12-09 曾怀疑 ID 级写入缺可见性门）在当前基线已被该守卫+`apps/pm-api/tests/security_r4_regression.rs` 回归测试**源**覆盖；测试未运行，runtime PASS 不声明（任务文件 2026-12-14 段已登记，本轮复核路由代码一致）。

**持久化与统一注册**：创建即 `core.work_item` 注册（`TARGET_TYPES = ["task","requirement","adr","issue","risk","blocker"]`，`crates/pm-application/src/work_item.rs:39`）+ Timeline `created` 活动；迁移记 `status_changed`（语义映射 `issue/risk/blocker_status_semantic`）。无通用 Update/Edit 路由（V1 只有创建/列表/迁移）。

**MCP 面**：`crates/pm-mcp/src/tools.rs` 零 issue/risk/blocker 工具（全文件 grep 无命中）——issue_risk.rs 头注所述"授权 Agent 自主管理通道归 MCP 工具面（批次 C2）"未实现。

**代码-注释漂移记录**：`transition_risk` doc-comment 称"不可跳跃……V1 严格线性"（app `:285–286`），但迁移矩阵允许 `identified → closed` 跳过 mitigating。属注释与实现不一致的记录项，非缺陷裁决。

### 4.2 前端全仓扫描结果（`26a0d913`）

唯一命中 PA-05 域的生产 API：`src/api/collaboration.ts:241`（blob `8886735952fd8b8215f7a3f2611686f0b5e4d961`）

```ts
export interface RiskRow { id; project_id; title; description; impact; probability; status; created_at }
export async function fetchProjectRisks(projectId) → GET /v1/pm/projects/${projectId}/risks
```

字段级与后端 `RiskRow` SELECT **完全 MATCH**；响应包装 `{items}` MATCH。

消费方（生产路由挂载页，均属协作屏）：
- `CollaborationOverviewView.vue`（blob `623faac8…`，navigation.ts:217 `/project/collaboration` Overview 页签）：`:123` 并行拉取；`:134` `risks.filter(risk => risk.status === "open").slice(0, 3)` 渲染"屏 A 重要风险段"。
- `RecoveryView.vue`（blob `f6b4b019…`，router/index.ts:355）：`:66` 拉取；`:70` 同样 `status === "open"` 过滤；`:93` `pendingDecisionCount = risks.value.length`。

**同名异域防混淆清单**（均非 PA-05 IRB 域，逐一甄别）：

| 命中 | 实际域 | 甄别依据 |
|---|---|---|
| `src/api/initialization.ts:410,426` `…/baseline/proposals/{id}/risks(/decide)` | S01 初始化基线提案风险（人工裁决流） | URL 空间 `/baseline/proposals/`；mock `initialization.ts:1054,1285` 独立实现 |
| `src/api/designs.ts:48,161,550,636` `blockers_implementation` | 设计覆盖度布尔字段 | 结构体字段非对象集合 |
| `src/api/review.ts:20` `severity: "blocker" \| …` | 验收 ReviewFinding 严重度枚举值 | Slice 6 CF-09 已甄别；非 Blocker 对象 |
| `src/views/project/tasks/readiness/execution-readiness-adapter.ts:124` "问题清单" | 任务执行准备度检查失败项聚合 | 数据源=readiness checks，非 delivery.issue |
| `src/api/command-center.ts:161–176` `RiskItem/RiskSummary`、后端 `command_center/risk.rs` | 总控台**派生风险信号**（failed runs / blocked tasks 等） | `command_center/risk.rs`（176 行）零 `delivery.risk/issue/blocker` 引用——与 PA-05 Risk 同名不同物 |
| `src/api/feeds.ts:111` `WorkItemDetail.item.target_type` 扩展 `"issue"\|"risk"\|"blocker"` | 统一工作项注册表只读详情 | 见 4.3 间接只读面 |

i18n（`locales/**` YAML）无 PA-05 IRB 语义 key；组件层无 IssueCard/RiskList 等专用组件。

### 4.3 间接只读面：统一工作项详情

- 后端：`/v1/pm/work-items/{item_id}` 详情（`feeds.rs:71`）按 `core.work_item` 注册行返回任意 target_type（含 issue/risk/blocker）；execution-logs 仅限 task（`feeds.rs:338`）。
- 前端：`WorkItemDetailView.vue`（blob `42138f20…`，路由 `/feeds/work-items/:itemId`，router/index.ts:549）`:95` 徽标直显 `target_type` 原值，可渲染六类详情。
- 但入口受限：feed 列表类型 `FeedTargetType = "task" | "requirement" | "adr"`（feeds.ts:11，blob `bb5af7ef…`），前端 feed 列表层把 issue/risk/blocker 排除在类型外；后端 feed 行透传 target_type 不过滤。→ IRB 对象只能经 work-item 详情页直达 URL 触达，无常规列表入口。类型收窄为前端单侧声明（运行时仍是字符串渲染），记 P3 类型漂移。

### 4.4 功能映射矩阵（逐项按固定源码填写）

| 业务对象 | 后端能力（固定源码） | 前端 API | 页面入口 | 用户操作 | 覆盖结论 |
|---|---|---|---|---|---|
| Issue | Create（POST，人工通道） | 无 | 无 | 无 | `NOT_FOUND`（前端零覆盖） |
| Issue | Read/List（GET，status 过滤） | 无 | 无 | 无 | `NOT_FOUND` |
| Issue | Resolve / Cancel | 无 | 无 | 无 | `NOT_FOUND` |
| Issue | 通用 Update/Edit | **后端无此路由**（V1 设计即无） | — | — | `NOT_APPLICABLE`（非前端缺口） |
| Risk | Create | 无 | 无 | 无 | `NOT_FOUND` |
| Risk | Read/List | `fetchProjectRisks`（collaboration.ts:241） | 屏A Overview + RecoveryView 两页 | 只读展示 | **`PARTIAL`**——API+页面链路存在，但消费谓词失效（FB-01），实际渲染恒空 |
| Risk | Mitigate | 无 | 无 | 无 | `NOT_FOUND` |
| Risk | Close | 无 | 无 | 无 | `NOT_FOUND` |
| Blocker | Create | 无 | 无 | 无 | `NOT_FOUND` |
| Blocker | Read/List | 无 | 无 | 无 | `NOT_FOUND`（仅 work-item 详情可达单对象，无列表） |
| Blocker | Clear | 无 | 无 | 无 | `NOT_FOUND` |

判定说明："前端没有专用模块"与"前端完全没有功能"已区分——Risk 有模块有页面（PARTIAL，失效谓词），Issue/Blocker 连 API 函数都不存在（NOT_FOUND）。间接只读面（work-item 详情）不足以构成列表/操作覆盖。

### 4.5 任务 B 发现

**FB-01（P2，CONFIRMED-STATIC；运行时影响为确定性静态推断）— Risk 状态词表错配，两个生产页风险段恒空。**
前端两页均按 `status === "open"` 过滤（CollaborationOverviewView.vue:134、RecoveryView.vue:70）；后端 Risk 词表为 `identified / mitigating / closed`，初始态 `identified`，不存在 `open`。前端 `RiskRow.status: string` 无枚举约束（Slice 3 §5.3 宽松类型问题的实例），不构成编译期防线。后果（静态推断，确定性）：真后端下两次 fetch 均成功返回，但过滤后恒为零行——屏 A"重要风险段"永远不渲染、RecoveryView 升级卡恒空且 `pendingDecisionCount` 恒 0。页面不报错（fetch 成功），属**静默功能失效**。runtime 未执行，NOT VERIFIED。

**FB-02（P2，CONFIRMED-STATIC）— Issue / Blocker 前端零覆盖；Risk 仅失效只读。**
后端 11 项能力（3 对象 × create/list + 5 迁移）中，前端仅 1 项只读且有缺陷；无任何 API 函数、页面、按钮、i18n 载体对应 create/resolve/cancel/mitigate/close/clear/list。MCP 亦零工具（批次 C2 未实现）。→ IRB 域当前对终端用户不可创建、不可迁移、不可见列表（除 work-item 详情直达）。是否要求前端暴露属产品决策（Slice 6 CF-09 建议项），本审计只提供映射事实。
→ **收口 Slice 6 CF-09**：CF-09 开放问题"不能证明视图层没有通过其它聚合 API/适配器覆盖"现经全通道扫描（URL/DTO/文案/i18n/组件/聚合读模型/mock）证明：**无其他聚合路径覆盖 IRB 写能力**；只读面仅上述两页+work-item 详情。CF-09 由 `PARTIAL; consumer coverage NOT VERIFIED` 更新为 `CONFIRMED coverage gap（RB=PARTIAL 读失效，IB=NOT_FOUND）`。

**FB-03（P3，CONFIRMED-STATIC）— feed 列表类型收窄与 work-item 详情类型扩展不一致。**
`FeedTargetType`（feeds.ts:11）= 三类；`WorkItemDetail.item.target_type`（feeds.ts:111）= 三类+issue/risk/blocker；后端 `TARGET_TYPES` 六类且 feed 行透传。同文件两接口口径不一；feed 行若携带 IRB 活动将落在窄类型之外。

**FB-04（P3，防混淆记录，非缺陷）— command-center `risk_summary` 与 PA-05 Risk 同名不同物。**
后端 risk_summary 块由失败 Run（kind=run_failed）与阻塞 Task（kind=task_blocked）等派生（`command_center/risk.rs`），零 `delivery.risk` 引用；前端 `RiskItem` 契约与之匹配。统一矩阵与后续消费方不得把总控台风险块当作 PA-05 Risk 对象覆盖证据。

**FB-05（P3，CONFIRMED-STATIC，mock-only）— mock 服务零 IRB 路由。**
`fixtures.ts` 无 issues/risks/blockers 任何注册；`fetchProjectRisks` 在两页的 `Promise.all` 中无独立 `.catch`（对比同列表 `listAgents().catch` / `getProjectGoal().catch`）。`VITE_USE_MOCK=1` 下风险 fetch 未命中 mock → 落代理 → 失败即整页 `load()` 错误态（CollaborationOverviewView `:116–122` catch、RecoveryView 同构）。与 FA-02 同根：mock 层未跟上 PA-05 契约。

## 5. Slice 1–6 相关发现的收口与校准声明

| 前序发现 | 本轮结果 |
|---|---|
| CF-03（Slice 6）Requirement 旧导出 reachability NOT VERIFIED | **收口**：全固定树扫描证明零调用（FA-01，DEFINITION_ONLY） |
| CF-09（Slice 6）IRB consumer coverage NOT VERIFIED | **收口**：全通道消费扫描完成（FB-01/02，映射矩阵 4.4） |
| Slice 3 §5.1 "Retired Requirement write helpers remain exported" | **证实并细化**：分类 DEFNITION_ONLY，`approveRevision` 后端路由确证不存在（404 面） |
| Slice 3 §5.3 宽松枚举类型 | **实例化**：`RiskRow.status: string` 使 FB-01 无法在编译期拦截 |
| Slice 5 §9 "Requirement 旧导出 DRIFT（Slice 3 已记录）" | 状态升级为"死导出（无调用方）"，仍 DRIFT 不变 |
| §51 IR-A "ProjC 表数"（18 非 19）等校准 | 统一矩阵按登记册保留，本轮未触碰该域 |

## 6. 未完成事项与边界

- 本轮为静态审计：未执行任何测试/构建/服务/HTTP/DB；FB-01 的"恒空"是谓词-词表不相交的确定性推断，非运行时复现。
- 未审计：`RequirementDetailView.vue` 等三页**内部全部**交互分支（仅追踪到命令编排层）；`requirement-read` 三读模型字段逐一比对（路由级 MATCH，DTO 全字段展开留后续）；Design/Acceptance/Task/Import/Repository/Run/KB/PC/ProjC 域本轮未重扫（沿用 Slice 4/5 结果，见统一矩阵）。
- FB-01 的前端修词与 FA-01 的死导出清理、mock 层补齐（FA-02/FB-05）、IRB 前端能力建设（FB-02，需产品决策）均为**实施动作，未经授权**；须 Owner 处置后另立工作单。

## 7. 证据索引（blob SHA）

**前端 `26a0d913`**：pm.ts `a73ca572`；requirements.ts `9758010b`；requirement-read.ts `a4b4b34e`；requirement-commands.ts `2ff00740`；RequirementsView.vue `86ddf40e`；RequirementDetailView.vue `69d0f9ca`；RequirementHistoryView.vue `10b29886`；RequirementBaselineView.vue `fd0256ca`；RequirementImpactView.vue `47bc0753`；RequirementReviewView.vue `d28c25cf`；AdrDetailView.vue `ac78849c`；TechnicalDesignDetailView.vue `809bfa4b`；collaboration.ts `88867359`；CollaborationOverviewView.vue `623faac8`；RecoveryView.vue `f6b4b019`；feeds.ts `bb5af7ef`；WorkItemDetailView.vue `42138f20`；command-center.ts `0674fdbb`；mock/fixtures.ts `c797fb91`；mock/initialization.ts `8acc0c77`；designs.ts `cb37212b`；initialization.ts `88b9afaa`；router/index.ts `9dd6abe9`；router/navigation.ts `87433220`；execution-readiness-adapter.ts `d4655bb2`；fsr/task-core/api-provider.ts `dccaa2d2`；dirty-guard-pages.test.ts `624b3789`；RequirementsView.test.ts `5c9102a4`。

**后端 `44bd2be6`**：pm_requirements.rs `6665cdd4`；pm_requirement_read.rs `3f105dbd`；pm_lists.rs `25009bfd`；routes.rs `8e9acbd5`；issue_risk.rs（API）`82d6c45c`；issue_risk.rs（app，`crates/pm-application/src/`）见行号引用；work_item.rs `:39 TARGET_TYPES`；requirement.rs（app DTO）`:145/:156/:165`；command_center/risk.rs（176 行，零 delivery.risk 引用）；feeds.rs `:71/:338`。

## 8. 审计结论

1. Requirement 新生命周期前后端契约**全链 MATCH**（五写路由+历史+三读模型），三个生产页面经 `requirement-commands` 活跃接线；旧 API 两符号为**零调用死导出**（`approveRevision` 指向已退役路由），仅剩误用面风险。
2. dev mock 服务在需求域停留在旧契约且未实现新生命周期五端点；在 IRB 域完全缺位（FA-02 / FB-05，mock-only）。
3. IRB 域前后端**严重失配**：后端 11 项能力 + 人工决策门 + work_item 注册完备，前端仅一条失效的只读链（FB-01 P2）+ 零写覆盖（FB-02 P2）；MCP 零工具。该域对终端用户当前不可用。
4. Slice 6 的 CF-03 与 CF-09 两个 NOT VERIFIED 开放点**本轮全部收口**；统一矩阵见另文。
5. 所有修复/清理/能力建设均需 Owner 处置与单独授权；DEV-TASK-027 状态与授权不变。
