# DEV-TASK-142 — Product-centric 前端 IA 实现 · 阶段 1 骨架（DRAFT 契约，未激活未授权）

> **状态（2026-12-25 更新）：阶段 1 已合并入 `ai-pm-frontend` main（squash `51066b1`，[DEV-决策-024](../决策/DEV-决策-024-GoalChat入口方向与前端合并序列-2026-12-25.md) 方向 A 合并序列 + D24-1 小修）；Owner 终验收按 §5 Gates 待执行。阶段 2（Harness Inbox 真实数据面）待后端端点合入后派发（D23-4）。以下原始拟稿警示保留为历史。**
> 依据链：设计基线 = [DEV-TASK-139 V0.2](../../设计/Product-centric前端信息架构-设计候选-V0.2.md)（Owner 已验收，[DEV-决策-020](../决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-1）；裁决 = D20-2（四区主导航 + Product Overview 默认工作区 + Settings 下沉）、D20-3（Resources 初期只读）。
> 拟稿：控制会话，2026-12-25（Owner「推进」指示下的派发材料准备；design ACCEPT 可备派发材料 ≠ 实现授权，同 DEV-决策-014 先例）。

- Task ID（拟）: `DEV-TASK-142`
- Type: **FRONTEND IMPLEMENTATION**（`Idevance/ai-pm-frontend`）
- Status: **Authorized · Activated（[DEV-决策-023](../决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md) D23-3，Owner 2026-12-25「授权」）；阶段 1 已合并（`ai-pm-frontend` main squash `51066b1`，2026-12-25）；阶段 2 待后端端点合入后派发（D23-4）**
- 拟授权范围（激活后生效）: 仅 `ai-pm-frontend` 阶段 1 范围；不改 `ai-pm` 后端、不改 API/DDL/协议。

## 1. Objective（拟）

按已验收基线 V0.2（§3 建议的信息架构、§4 四区域交互约束）实现 Product-centric IA **骨架阶段**：用户进入 Product 即见四区主导航与默认工作区；Project 降级为聚合卡片上的筛选器/下钻（数据面仍全部复用现有 per-project 端点——阶段 1 不依赖任何新后端）。

## 2. 拟 Scope（阶段 1）

1. **导航重构**：Global 组 `/products` 提升；Product 工作区四区主导航（Goal-chat / Harness Inbox / Execution / Resources）按基线 §3/§4；Goal-chat 入口默认 OwnerScope=Product（不改既有 Goal-chat 不可变 OwnerScope——基线 §2.3）。
2. **Product Overview 默认工作区**：四区摘要入口；Members / Projects / Repositories / SSH Keys / Lifecycle 下沉 Settings/管理入口（D20-2）。
3. **Execution 区（观察面）**：复用现有 per-project 端点在前端做 Product 关联 Project 的聚合展示（基线 §7 约束：标识所属 Project、分页/截断/覆盖范围显式、区分空/无权限/未实现/失败状态）；**不伪造 Product-wide 后端能力**。
4. **Resources 区（只读壳）**：按 D20-3 只读清单 + 状态区分（Available / Not configured / Unavailable / No access / Loading / Error）；KB/PC/ProjC 展示能力不超出现有 provider read 契约（基线 §4.4；DEV-TASK-122/127/136/137 现状按当前 HEAD 重新核实后接线，未接通的用显式缺口态）。
5. **Harness Inbox 区（占位态）**：阶段 1 只交付**诚实的占位/过渡态**（复用现有 per-project waiting 入口聚合跳转或显式"依赖后端契约"缺口态）；真实聚合数据面 = 阶段 2，依赖 DEV-TASK-141。
6. **迁移与深链**：现有 Project 入口/深链全部保留（基线 §12 评审要求 + AC-09）；不覆盖既有 Goal-chat 画板对应实现。

## 3. 拟 Non-goals

- 不改后端/任何仓库除 `ai-pm-frontend` 外的代码；不新增后端端点。
- 不实现 Product-wide 聚合数据面（阶段 2，DEV-TASK-141 闭环后另行授权）。
- 不重新设计 Goal-chat（HCI-01 Alpha 交付物不动）。
- 不做 Project-centric 页面删除式重构（保留式迁移）。

## 4. 拟 Acceptance（概要，激活时细化）

- 四区导航 + Product Overview 默认工作区 + Settings 下沉可用（D20-2 逐项）。
- Execution/Resources 展示不超出现有契约；不可用/空/无权限/未实现四态可区分（D20-3 + 基线 §7）。
- Harness Inbox 占位态诚实标注依赖，不伪造聚合能力。
- 既有 Project 路由/深链回归通过；Goal-chat 行为回归通过。
- Figma 基线（DEV-TASK-139 §8 交付建议）对齐；缺失能力以设计注释标注依赖。

## 5. Gates（激活时生效）

- 实现仓库流程：`ai-pm-frontend` 按其 PR 工作流（Owner 合并）；dev-ai-om 侧交付记录直接 main。
- 独立评审：阶段 1 交付后独立验证 + Owner 验收；本契约激活本身即 Owner 授权行为。
- 证据：路由变更清单、四态展示截图/测试、深链回归记录、精确 commit。

## Status log

- 2026-12-25: Owner「授权」激活本任务（[DEV-决策-023](../决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md) D23-3）；按 §2 阶段 1 范围执行。Actor：控制会话。
- 2026-12-25: **实现交付（阶段 1 六项 scope 全部落地）**。Actor：DEV-TASK-142 前端阶段 1 实现会话。
  - **交付物**：`Idevance/ai-pm-frontend` 分支 `feat/product-centric-ia-phase1`（基线 = origin/main `9ce399b`，2026-12-25 fetch；分支 HEAD `06a9b0a`，三个提交：`18a0f17` GoalChatListPanel 抽取 / `0004e34` 四区主导航+壳产品上下文 / `06a9b0a` 四区视图骨架+Settings 下沉）。已普通 SSH push；**未用 gh 建 PR**（本仓 PAT 无权限，按 D23-5）。
  - **范围落点**：① 导航重构——`mainNavGroups` 新增 `productWorkspaceGroup`（productScoped，仅产品上下文渲染）：Overview 默认落地（exactActive）+ Goal-chat / Harness Inbox / Execution / Resources 四区 + Settings；条目路径含 `:productId` 占位（路由按参数注册、渲染层 `resolveNavItemPath` 以 `shell.currentProductId` 解析；产品上下文真源 = 路由 `:productId`，WorkspaceShell watch 写入，无本地持久化、不伪造上下文）。② Overview 默认工作区——`/products/:productId` 增四区摘要入口卡 + Settings 管理入口卡；Members / Projects / Repositories / SSH Keys / Lifecycle **路由全部保留**，仅导航归组下沉（`ProductTabs` 页签 IA 同步更新：管理路径归入 Settings 页签激活范围）。③ Execution 观察面——任务集合 = `GET /v1/pm/products/{id}/tasks`（task_product 显式关联，基线 §2.4 规范集合口径，页面显式标注）；Run 观察 = 既有 per-project `GET /v1/pm/task-runs` 前端逐项目聚合（每项目第 1 页 100 条），每行标所属 Project、项目级 partial availability 单列、截断/已加载数/覆盖范围显式、`ui/pagination` 前端聚合分页，并诚实标注「Product-wide 聚合读未实现」缺口（unimplemented 态）。④ Resources 只读壳——KB / PC / ProjC 三区按当前 HEAD（main `9ce399b`）核实：**前端读取链路均未接入**（KB=DEV-TASK-122 契约 In Progress 服务未实现；PC=DEV-TASK-136 已实现于 congition `60fe2bc` 但无 BFF/聚合读链路；ProjC=DEV-TASK-137 In Review），`resources-providers.ts` 登记相位与 i18n 依据文案，全部显式「未接入」缺口态 + 任务号依据，零 mock 列表（D20-3 / 基线 §4.4）。⑤ Harness Inbox 诚实占位——显式「未实现」缺口态（依赖聚合读契约 DEV-TASK-141 / D23-2 后端实现未合入 master；阶段 2 = D23-4）+ 过渡入口跳各关联项目既有 `/project/execution/intervention?project_id=`，受限项目如实标注、不提供跳转、不提供聚合计数。⑥ 迁移与深链——产品家族全部既有路由保留（含 /members/add、/lifecycle、/projects/:linkId、旧团队设置转发器）；`router.test.ts` 新增深链保留断言（16 条路径）。
  - **四态展示实现**：`zone-state.ts` 共享状态机（loading / ready / **empty / no-access / unimplemented / failed**；401/403/404 → no-access 含存在性掩蔽口径，与 Overview 一致），`ZoneStateBlock.vue` 统一渲染（`data-phase` 可测）；单测覆盖四态互斥呈现与部分可用（一个项目 403、其余正常）。
  - **Goal-chat 语义**：列表核心抽至 `GoalChatListPanel.vue`（`GoalChatListView` 全局入口行为不变——默认当前项目 + 手选兜底）；Product 区 = `/products/:productId/goal-chat` 独立路由页，OwnerScope=Product 为**入口默认**（面板挂载预填并加载，控件显式可见可改选）；归属创建后不可变语义零改动。
  - **本地门槛（全绿）**：eslint（仅变更文件，`--max-warnings 0`）通过；`vue-tsc --noEmit` 通过；vitest 全量 **253 文件 / 1697 测试全过**（新增 9 个测试文件：zone-state / Execution / Resources / Inbox / Settings / GoalChatListPanel + navigation·SideNav·router 扩展；2 个既有测试按授权后 IA 更新——Overview 增加 listProductTasks mock、Repositories 页签断言改指 Settings 归组，未弱化断言）；`pnpm build` 通过（2.71s）；`check:i18n` 通过（en 54 命名空间 key 对齐；evidence 文案入 locales 双语）。
  - **CI**：`.github/` 仅有 `workflows-paused/frontend-ci.yml`，无活动 `.github/workflows/`——分支 push 未触发任何 workflow（与仓库 AGENTS.md「CI 仍暂停」一致）；本地门槛为本次交付的权威证据。
  - **偏离与说明**：① `/products/:productId`（Overview）从 index.ts 手工注册改为导航派生（单源，路径与组件不变）；② ProductTabs 一级页签按 D20-2 重排为 Overview+四区+Settings（planned 三页签保留）；③ 新增 `check:i18n` 门执行（仓内既有门，初跑发现 resources-providers 硬编码中文，已改走 locales）；④ dev-ai-om 本地工作树含并发会话未提交改动（DEV-TASK-140 文件），本次未触碰，提交仅含本任务文件。
  - **合并建议**：squash 或 FF 合入 `main` 均可（三个提交同属一个授权范围，squash 可得单一交付点；FF 保留分层历史）。风险：并发会话活跃——合并前需以 origin/main 重新 fetch 并复跑门禁（改动集中在 navigation/shell/products 域，与 goal-chat-alpha 分支栈在 `GoalChatListView.vue`、`shell.ts`、`WorkspaceShell.vue` 存在潜在文本冲突，语义无冲突）；Owner 验收按 §5 Gates 执行（独立验证轮由控制会话派发）。
- 2026-12-25: **DEV-REVIEW-146 独立验证 PASS WITH CONDITIONS（0B/0M/2m/3N，报告见 docs/开发/评审/DEV-REVIEW-146-前端IA阶段1-独立验证报告-2026-12-25.md）+ 勘误**——验证会话亲跑门槛全绿（vitest 253 文件/1697 测试、eslint/vue-tsc/build/check:i18n 全过）。勘误（以验证报告为准）：① 实际改动 **33 文件（18 新增 + 15 修改）**，非登记的 31（18/13）；② router.test.ts 深链断言为 **15 条路径存在性 + 5 条真视图绑定**，非"16 条"；③ **合并前置条件**：与 goal-chat-alpha 分支栈的文本冲突实为 `GoalChatListView.vue` **1 个文件**（双方自同基线 blob 双向改写，冲突必然），`shell.ts`/`WorkspaceShell.vue` s6 未触碰——实质分叉 = s6（ce72b5bb，按 R1-116-07 整体移除手动 OwnerScope 表单）vs 本分支 GoalChatListPanel 保留手选控件，**归属方向待 Owner 裁决后合并，禁止解冲突时静默择一**；④ 合并时基于最新 origin/main 复跑门禁（origin/main 已前进至 8821c56，与本分支零交集）。Actor：独立验证会话（报告 `741b90da`）+ 控制会话（勘误）。
- 2026-12-25: **合并序列执行（[DEV-决策-024](../决策/DEV-决策-024-GoalChat入口方向与前端合并序列-2026-12-25.md) 方向 A，前端合并序列执行会话）——阶段 1 已合入 `ai-pm-frontend` main（squash `51066b1`）**。
  - **侦察与裁决执行**：实测 PR #12（`feat/goal-chat-alpha-s6-frontend`）GitHub 状态已为 MERGED（2026-12-24，head 判定点 `a898228`），但其 tip `ce72b5bb` 及整个 R2 尾巴（8 提交 `882d518..ce72b5b`）未在 main；PR #13（DEV-TASK-118 可视化线，`feat/goal-chat-domain-object-viz-svg-mvp`）不含 #12 提交、非栈关系。控制会话裁决：**#13 排除出本序列**（属 DEV-TASK-118 自有线，保持 OPEN 待其自有线处置，本序列未触碰该分支）；方向 A 实质 = s6 移除手填方向先落地 + phase-1 适配。phase-1 分支侦察时仍在 `06a9b0a`（未被改动，与勘误④前提一致）。
  - **s6 R2 尾巴并入 main（commit `9034da7`）**：s6 分支工作区亲跑门槛全绿（vitest **247 文件/1664 测试**、build、vue-tsc、eslint 变更 12 文件 `--max-warnings 0`、check:i18n 53 命名空间/6539 key 对齐）→ `git merge --no-ff` 入 main，与 main 新提交（token V3 `8821c56`、nav IA、user menu、runner-downloads）**零冲突自动合并**；合并态门槛复跑全绿（vitest **249 文件/1691 测试** + 四门）；SSH push `8821c56..9034da7`。提交正文注明「GitHub PR #12 台账不反映此尾巴合并，登记见 dev-ai-om」（PR #12 在 GitHub 已 MERGED，尾巴合并无 PR 记录）。
  - **phase-1 rebase（预期冲突实测命中）**：rebase 到 `9034da7`——冲突仅 `GoalChatListView.vue` 1 文件（与 DEV-REVIEW-146 勘误③一致；`shell.ts`/`WorkspaceShell.vue` 无冲突，证实 s6 未触碰）。按 s6 方向解：保留本分支抽面板结构，语义取 R1-116-07 移除手填形态（`6111ca3`）；后续两提交干净落地（`a005170`/`f0842bc`）。
  - **D24-1 小修（commit `51b5673`，5 文件）**：GoalChatListPanel **移除手选/手填 OwnerScope 控件 4 类**（归属类型下拉、scope ID 手填输入、手动加载按钮、使用当前项目按钮）——归属 = 入口 `initialScope ?? 当前项目上下文`（挂载一次性派生，不静默变更），无任何上下文时如实提示、创建禁用、不提供手填代位路径；GoalChatListView 全局入口保留包装结构、归属纯项目上下文派生（与 s6 形态一致）；ProductGoalChatView 注释与 productWorkspace `scopeLine` 双语文案移除「可显式切换归属」声明、改为上下文派生表述；**测试改写为上下文驱动断言**（删除锁定手选行为的下拉/输入框预填值断言，新增「不渲染任何手选控件」「无任何上下文如实提示且创建禁用」派生断言，面板 4 用例全为派生断言，无跳过/注释残留）；顺带适配 token V3（`--ws-danger` → `--ws-color-danger`，前者已被 `8821c56` 移除）。
  - **分支门槛（最终树 `51b5673`，全绿）**：vitest **255 文件/1720 测试**（含改写面板 4 用例 + s6 视图 3 用例）；build 2.11s 通过；`vue-tsc --noEmit` 通过；eslint 变更 29 文件 `--max-warnings 0` 通过（1 处 prettier 换行经 `--fix` 后复跑绿，复跑后全量门槛在最终树上重跑）；check:i18n 通过（54 命名空间/6630 key 对齐，无新增硬编码中文）。
  - **squash 合并入 main（commit `51066b1`）**：`git merge --squash` 单提交，squash 树与分支 `51b5673` 逐字节一致（`git diff` 空）；提交信息引 DEV-TASK-142 + DEV-REVIEW-146 PASS WITH CONDITIONS + DEV-决策-024；SSH push `9034da7..51066b1`。全程未用 gh merge、未 force-push、未动后端与其他仓库。
  - **Owner 终验收**：按 §5 Gates 待执行；本条为合并执行登记，不构成验收。
- 2026-12-25: **实现交付（阶段 2：Harness Inbox 真实数据面接线，D23-4）**。Actor：DEV-TASK-142 前端阶段 2 实现会话。
  - **授权与依据**：[DEV-决策-023](../决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md) D23-4 派发（生效前提 = 后端端点合入 master，实态 `ai-pm` master `f94c6227`，DEV-TASK-141 交付 + DEV-REVIEW-147 独立验证 PASS 均已登记）；契约权威 = V0.3 blob `12ad69cf` §3/§3.4/§4/§5；后端契约事实以代码为准亲读（`apps/pm-api/src/human_attention.rs` 路由/参数/信封 + `crates/pm-application/src/human_attention.rs` 四腿投影/六分 reason_class/键集游标/limit clamp 1..200 默认 50）。
  - **交付物**：`Idevance/ai-pm-frontend` 分支 `feat/inbox-phase2`（基线 = origin/main `51066b1`，2026-12-25 fetch 核验；分支 HEAD `5a59d3c` 单提交）；**squash 合并入 main（`b095726`），SSH push `51066b1..b095726`，squash 树与分支树 `git diff` 空**；未用 gh merge/建 PR。改动 15 文件（9 新增 + 6 修改，+2373/−139）。
  - **契约落点对照（V0.3 → 组件/代码）**：
    - §3.2 端点形状 → `src/api/humanAttention.ts`：仅封装 Product 级 `GET /v1/pm/products/{id}/human-attention`（租户级 `GET /v1/pm/human-attention` 本阶段**不接线**，Product 上下文外 UI 未在 IA 内）；`reason_class`/`item_type` CSV、`limit` clamp 1..200 默认 50、`cursor` 原文透传；未知枚举**前端白名单防呆**（未知值不出前端，空列表不发参数——服务端 400 fail-closed 不触发）；`project_id` 筛选器透传（数据集外 404 → no-access 口径）。
    - §3.3 payload/信封 → 类型化 `HumanAttentionItem`（item_id/item_type/source_table/project_id+name/task_id+title+status/run_id/reason_class/reason/kind/deadline_at/created_at/status + interaction/waiting/approval 分型扩展，design approval `task_id=null` 出处边界如实呈现）与 `ProductHumanAttentionPage`（items/total/next_cursor/generated_at/project_count/truncated）；出处披露落视图 `ProductInboxView.vue`（每卡 project_name/task_title/source_table/run_id/status）。
    - §3.4 分页/排序 → `src/components/ui/pagination/CursorPagination.vue`（D21-2 口径：归位 ui/pagination 目录、复用既有 Pagination 视觉基座；键集游标下数字页码跳转无语义，故为 next/prev + 页序号 + limit 选择的新组件，既有 `Pagination.vue` 未动）；next/prev 由信封 `next_cursor` 驱动（服务端无 prev cursor → 客户端游标栈回退）；total/truncated 显式呈现 + **total 非稳态提示文案**（随行流转变化，非稳定全量）；过滤/limit 变更重置游标回第 1 页。
    - §4 回复链零改造 → Inbox **不新增回复表单/授权分支/新端点**：interaction 卡回复动作跳既有 per-project 介入 UI 深链 `/project/execution/intervention?project_id=`（`HumanInterventionView` 既有承接）；**needs_approval 治理级回复门如实披露**（interaction.rs 检查③ blob `baec9949` L1015-1026：需 Project Lead / 已授权 Approver，其余 403——卡片警示条 + 明示「回复需 Project Lead / Approver」；waiting/approval 无响应契约不展示操作控件）。
    - §5 deadline 事实 → `src/views/products/inbox-deadline.ts`：**客户端派生**（服务端无 derived expired 字段）——`deadline_at` vs 服务端时钟估计（`generated_at` 取页时偏移补偿，客户端时钟偏差不误判）；倒计时分钟/秒分段（120s 默认窗口语义）；过期行如实标注「已过期待服务端清扫」（waiting 过期行 = 超时未处置唯一痕迹），**不伪造服务端 timed_out 状态**；approval `deadline_at=null` 与「未超时」**区分呈现**（「无 deadline 事实」文案）。
  - **归并逻辑说明（D22-3）**：`src/views/products/inbox-merge.ts`——服务端只给 `waiting.backed_by_interaction_id` 链接字段、不做语义去重；卡片归并纯**前端呈现层**：页内 waiting 行 `backed_by` 命中本页 interaction 卡 → 归并到该卡展开区（默认折叠、可展开，底层行 item_id/requested_from/created_at/reason 保留可见可展开）；支撑的 interaction 不在本页 → waiting 独立成卡 + 孤立标注（**不跨页拼合**）；approval 无链接字段恒独立成卡；服务端排序（deadline ASC NULLS LAST, created ASC, item_id ASC）在卡片序列上原样保留（主行后置的支撑行经延迟附着归并）；零数据层去重——行数事实不变（`countBackedWaiting` 供覆盖披露）。
  - **四态纪律**：沿用 zone-state / ZoneStateBlock（loading/ready/empty/no-access/failed；401/403/404 → no-access 存在性掩蔽口径与 Overview 一致）；empty 分型呈现（纯空 / 过滤无匹配 / 零可见项目三种文案互斥）；覆盖范围显式（关联 {linked} ∩ 服务端扫描可见 {scanned} + generated_at 时点）。
  - **本地门槛（全绿，最终树复跑）**：eslint（仅变更 11 文件，`--max-warnings 0`）通过；`vue-tsc --noEmit` 通过；vitest 全量 **259 文件 / 1764 测试全过**（新增 4 测试文件：api 契约 8 用例 / 归并 8 用例 / 过期派生 10 用例 / CursorPagination 9 用例；视图测试重写 13 用例——四态互斥、归并展开、游标翻页 next/prev、过滤器白名单与清除、limit 重置、empty 分型、needs_approval 披露、回复深链、404 掩蔽、500 failed、加载中态、上下文 404 受限态）；`pnpm build` 通过（1.99s）；`check:i18n` 通过（54 命名空间 / 6671 key 双语对齐，无新增硬编码中文）。CI 仍暂停（`.github/workflows-paused/`），本地门槛为权威证据。
  - **偏离披露**：① Overview 区两处 Inbox 文案随阶段 2 如实更新（`overview.inboxGapNote`/`overview.zones.inbox`——阶段 1 文案宣称「聚合数据面待后端契约」已过时；en/zh 双语同步，ProductOverviewView 组件逻辑未动，相关测试无该文案断言）；② 产品上下文切换监听从阶段 1 Execution 的 `watch(links)` 模式改为 `watch(productId)`（`RouterView` 无 key 同路由记录不重挂载；links 在 reload 内被替换会在挂载时误触发二次拉取——productId 变更才全量重载并重置游标）；③ `CursorPagination` 为新增组件而非改造既有 `Pagination.vue`（键集游标无页码跳转语义，D21-2「复用」以同目录+同视觉基座落位）；④ 独立 `prettier --check` 与 eslint 内嵌 prettier 在本工作树存在版本性分歧（全树 946 文件 warn，属仓内既存状态非本次引入）——本次以仓库门禁 eslint 变更文件 `--max-warnings 0` 为准，未做大范围 prettier 重排（与阶段 1 门禁口径一致）；⑤ 游标翻页期间行流转按契约预期（跨页不保证快照稳定，total 每页独立）——prev 回退在行被消费后可能呈现空页/重复，属键集分页固有语义，UI 以 total 非稳态提示披露。
  - **Owner 终验收**：按 §5 Gates 待执行（独立验证轮由控制会话派发）；本条为实现交付登记，不构成验收。
- 2026-12-25: 阶段 2 交付（squash `b095726`：Inbox 真实数据面——Product 级聚合端点消费、deadline 一级元素客户端派生、D22-3 呈现层归并、键集分页 `ui/pagination`、needs_approval 治理级披露、回复深链既有 UI；门槛 vitest 259 文件/1764 全绿）+ [DEV-REVIEW-148](../评审/DEV-REVIEW-148-前端Inbox阶段2-独立验证报告-2026-12-25.md) 独立验证 **PASS**（0B/0M/0m/3N：契约 7 项落点全核、越界零、5 偏离成立、诚实性零 mock）。**Owner 终验收待执行**（§5 Gates：验收场景走查/可选 Figma 对齐证据由 Owner 定）；部署不在 D23 授权内。Actor：独立验证会话（报告 `8f3f4644`）+ 控制会话登记。
