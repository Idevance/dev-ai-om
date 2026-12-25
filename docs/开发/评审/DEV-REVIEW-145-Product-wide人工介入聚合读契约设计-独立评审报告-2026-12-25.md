# DEV-REVIEW-145 — Product-wide 人工介入聚合读契约设计候选 V0.1 独立评审报告

- Review: DEV-REVIEW-145（委托来源：控制会话评审委托 2026-12-25，九项核验点随委托下达；委托补登见[评审请求](DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-评审-请求.md) blob `d1534268082b4cd7987b9367623f2ff1ff8057ae`，提交 `b1469115`——补登发生在本评审运行中，内容与随委托下达的九项一致）
- Date: 2026-12-25
- Reviewer: 独立评审会话（fresh session，与候选作者会话、DEV-REVIEW-144 评审会话、控制会话均无关；本报告全部核验为独立重做，未把候选或登记文字当作已核实事实）
- Candidate: [Product-wide 人工介入聚合读契约设计候选 V0.1](../../设计/Product-wide人工介入聚合读契约-设计候选-V0.1.md)
- Candidate blob: `26044f22205a985b6921a35a1c13455dff0c834f`（交付提交 `2934b431`；评审全程在本会话拉取后 main 上未变化，逐次复核）
- Task contract: [DEV-TASK-141](../../开发/任务/DEV-TASK-141-Product-wide人工介入聚合读契约设计.md) blob `7703465606cd57c470a64656fa930a5241c74e41`（评审全程未变）
- Review mode: read-only design + cross-repository contract review。全部源码论断在本会话独立重新取证；未写入任何实现仓库；不代 Owner 决 OD-1…6；本报告不授权任何实现。

## 1. Verdict

**PASS WITH CONDITIONS**

| Severity | Count |
|---|---:|
| BLOCKER | 0 |
| MAJOR | 0 |
| MINOR | 2 |
| NOTE | 3 |

候选 V0.1 的零第二权威对象模型、可见性谓词复用机制、IV-ACCESS-001 合规、deadline 事实契约与实现授权边界均经独立源码核验成立；候选 §1.4 的重大现状发现（TEAM-COLLAB Greenfield 已合入 master）**独立证实为真**。MINOR-1 为 §4「卡片可见 ⇒ 回复授权」构造性命题的一处可证伪的普适表述（needs_approval 交互卡片的治理级回复门），MINOR-2 为上游文档陈旧陈述的移交项；两者均不推翻「回复链零改造复用」的设计结论。候选保持 DRAFT；Owner 对 OD-1…6 的确认仍是设计基线接受的前置条件。

## 2. Baseline verification（候选 §源基线 blob 钉值逐条核验）

### 2.1 Backend `Idevance/ai-pm`

本会话 `git fetch origin` 后 `origin/master` 仍为 `277ff0b1922eb575d683e40dbe50e9477ebc1f26`（与候选钉值一致，2026-12-25 复核）；本地检出 HEAD `7aa72993`（fix 分支，已分叉）未采用为基线——与候选源基线声明一致。候选全部 18 个后端钉值经 `git ls-tree origin/master` 逐一比对，**全部精确一致**：

| 文件 | 候选钉值 | origin/master 现值 | 结论 |
|---|---|---|---|
| `apps/pm-api/src/pm_execution.rs` | `107152b3` | 同 | 一致 |
| `apps/pm-api/src/pm_delivery.rs` | `d6da48f8` | 同 | 一致 |
| `apps/pm-api/src/pm_interactions.rs` | `0d4e7ac2` | 同 | 一致 |
| `apps/pm-api/src/support.rs` | `e37d4d83` | 同 | 一致 |
| `apps/pm-api/src/products.rs` | `e753e621` | 同 | 一致 |
| `apps/pm-api/src/feeds.rs` | `7c22ac35` | 同 | 一致 |
| `apps/pm-api/src/routes.rs` | `99cbf06c` | 同 | 一致 |
| `crates/pm-application/src/execution_read.rs` | `a929d605` | 同 | 一致 |
| `crates/pm-application/src/authz.rs` | `db90d685` | 同 | 一致 |
| `crates/pm-application/src/product.rs` | `a52a749c` | 同 | 一致 |
| `crates/pm-application/src/interaction.rs` | `baec9949` | 同 | 一致 |
| `apps/ai-pm-worker/src/main.rs` | `dddde6f0` | 同 | 一致 |
| `migrations/0001_baseline.sql` | `6f1e9e59` | 同 | 一致 |
| `migrations/0010_design_domain.sql` | `6345eb36` | 同 | 一致 |
| `migrations/0038_org_model_phase1.sql` | `2c02b885` | 同 | 一致 |
| `migrations/0040_product_membership.sql` | `9c35fe4d` | 同 | 一致 |
| `migrations/0047_product_link_withdraw.sql` | `0307fc96` | 同 | 一致 |
| `migrations/0063_team_project_ownership.sql` | `9aa154f7` | 同 | 一致 |

（§1.3 行内引用的迁移 0075 blob `5efc652094ae6dbf4490b526738de8f06376e801` 亦经 ls-tree 验证实存。）

### 2.2 Frontend `Idevance/ai-pm-frontend`

`origin/main` 仍为 `9ce399b05291d66b3281a7ecc4f4c9f8fff66037`（与候选钉值一致）；本地检出 `ce72b5bb` 未采用为基线。候选全部 4 个前端钉值经 ls-tree 比对**精确一致**：`execution-plans.ts` `70b547a1`、`ExecutionCenterView.vue` `f8b8b181`、`HumanInterventionView.vue` `e459dccb`、`navigation.ts` `eb1f4fdd`。

### 2.3 dev-ai-om 与其他基线（评审期间并发推进披露）

- 候选 blob `26044f22`、DEV-TASK-141 blob `77034656` 在评审全程（本会话拉取后 main `a6fc4412` → 评审后期 `9906dee4`）未变化。
- **评审期间并发推进（如实披露）**：本评审执行期间 dev-ai-om main 被其他会话推进——`17068ff8`/`694c5e92`/`2f2a7958`/`1d8f968e`（DEV-TASK-140 C-1 证据预检随迁）、`b1469115`（本评审请求补登）、`9906dee4`（DEV-TASK-142 DRAFT 拟稿）。上述提交均未触碰本评审对象文件与 DEV-TASK-141 线文件。
- 上游设计基线 V0.2：候选引用**验收时内容 blob** `dfef1739e25a9e61fff2cab5f0d73d30b1f2d035`（D20-1 验收对象，交付提交 `ab1aec00`）；当前文件 blob `23ec8582`（提交 `ebf59314` 验收状态随迁）。本评审 diff 两 blob：仅 +3/-1 行——新增 §9 裁决注记（D20-2/3/4/5 状态登记）；§13.3 设计内容零变化。候选按验收内容钉值引用，处理正确。
- IV-ACCESS-001 blob `0dc743ba`（Approved，2026-12-23）；Team 全域基线 blob `2bcf7f1b`（V1.2，Owner 方向已接受；目标架构基线）；IVP-AI-PM-MCP-001 blob（当前 HEAD 实读）：状态 Draft 0.1.0——与候选引用一致。
- DEV-TASK-140 任务文档当前态（评审复核时点）：blob `d34ee9e6`，Status「In Progress — V0.11 targeted review PASS WITH CONDITIONS; C-1…C-5 / Evidence Contract Drift and Owner decision O-01 remain open; Owner acceptance pending」。候选对其引用为钉时 + 委托表述（见 §5-9）。

## 3. 已独立核验的源码论断清单

以下候选论断逐条在本会话重新取证（ai-pm `origin/master@277ff0b1` / ai-pm-frontend `origin/main@9ce399b0`），全部成立：

1. **§1.1 读面全部按 Project 收口**：`pm_execution.rs` waiting handler 门 `require_project_visible(&state.pool, project_id, &caller)` 在 L70（行 60-75 实读）；`products.rs` 路由 `/v1/pm/products/{product_id}/tasks` 在 L75-76；`routes.rs` merge 注册 products L318 / task_products L356 / feeds L358。`git grep` 全 master 树无任何 Product-wide waiting / queue / attention / inbox 路由（唯一命中为 feeds 的 `attention` 视图参数与 `pm_interactions.rs` 的 WP-5 Inbox 注释，均非路由）✓。
2. **§1.2 三腿投影**：`execution_read.rs::project_waiting`（L90-150 实读）——waiting 腿 `delivery.task_waiting WHERE ended_at IS NULL ORDER BY w.since`；interactions 腿 `delivery.task_interaction WHERE status='pending' ORDER BY i.created_at`；approvals 腿 `governance.review_approval UNION ALL design.design_approval WHERE status='pending' ORDER BY created_at`；**三腿均无 LIMIT/OFFSET**（GAP-3 成立）；`HumanAttentionQueue` 结构名先例 ✓。行结构：`WaitingRow.deadline: Option<DateTime>`（可空）、`InteractionRow.deadline_at: DateTime<Utc>`（非空）+ `run_id: Uuid`（非空）、`PendingApprovalRow.task_id: Option<Uuid>` + `source: review|design` ✓。
3. **§1.2/§3.1 DDL**：`task_interaction`（0001 blob L1770 起）`project_id/task_id/run_id NOT NULL`、`deadline_at NOT NULL`、`chain_open boolean DEFAULT true`、`retry_of uuid`、reason CHECK 四值、status CHECK 五值（pending/responded/consumed/timed_out/cancelled）；`uq_task_interaction_open_chain` 唯一索引（0001 L6319-6322，`(task_id) WHERE chain_open`）；`task_waiting`（L2114 起）reason CHECK 五值（含 no_executor_available）、`deadline` 可空、`ended_at/ended_by/resolution_note`；`governance.review_approval`（L2550 起）`task_id NOT NULL`、kind CHECK（auto_accept_gate/manual_review/review_degraded）、无 deadline 列；`design.design_approval`（0010 L259 起）无 task 列（design_id/adr_id/baseline_id + `target_id NOT NULL` + `target_hash NOT NULL`）、kind CHECK（design_revision/adr_acceptance/baseline_freeze）、无 deadline 列 ✓。
4. **§1.3 可见性原语形态（核验点 2 关键）**：`project_visibility_predicate` 是 **pm-application 导出函数**（authz.rs L59-83，`pub fn (scope, project_ref: &str, principal_bind: &str) -> String`），返回参数化的 EXISTS SQL 片段文本；TrustedHuman 支 = `core.project p_vis JOIN core.team_member tm_vis ON tm_vis.team_id = p_vis.team_id AND tm_vis.tenant_id = p_vis.tenant_id JOIN core.principal pr_vis … kind='human' AND is_active … p_vis.status <> 'deleted'`（**依赖 `p_vis.team_id`**）；ExplicitGrant 支 = 显式 `core.project_member` 行 + 未软删。`support.rs::project_visible`（L220-238）以 `format!` 把该函数返回文本组装进 `SELECT EXISTS (… AND {predicate})`（`project_visibility_predicate(scope, "p.id", "$3")`），`require_project_visible`（L240-249）不可见一律 404 NotFound。`CallerScope::from_auth_mode`（authz.rs L43-47）`interactive|off → TrustedHuman`，其余 → `ExplicitGrant` ✓。
5. **§1.4 重大发现核验（核验点 3 关键）——发现为真**：`git cat-file -p 44bd2be6` 实存，subject `feat(team-collab): Greenfield Project-Team Ownership & Team-wide Collaboration (TEAM-COLLAB-GREENFIELD-001) (#55)`，author date **2026-12-13 19:13:59 +0800**，committer GitHub（PR merge）；`git branch -r --contains 44bd2be6` 含 `origin/master`（合入事实成立）。迁移 0063（blob `9aa154f7`）内容逐行核验：`ALTER TABLE core.project ADD COLUMN team_id uuid NOT NULL` + `fk_project_team_tenant` 同租户复合外键 + Team/Product 复合唯一锚 + `product_project_link` 双端同租户配对 + `idx_project_team_status`——与候选 §1.4 逐项一致 ✓。
6. **§1.4 漂移陈述属实**：Team 全域基线 V1.2（blob `2bcf7f1b`）——§7（L135）「在检查过的源基线中不存在 Project-to-Team 所有权关系；在实现 Team 范围的 Project 可见性之前，必须先完成该关系的设计」、§8（L143）「当前 core.project 表缺少 team_id」、§10（L173-174）「基于 `master@1e85c77d`；**尚未合并**」、（L195）「IMPLEMENTED（分支级，未合并）」——四处实现状态陈述相对 master（PR #55 已合入）**均已陈旧**。另 §3.1（L71）亦有「检查过的源代码目前没有存储 Project.team_id」一处（候选 §1.4 未列此节，属遗漏列举而非误述）。已验收基线 V0.2 §13.3-3 注记「Team-scoped Project 可见性未实现」同属陈旧（见 MINOR-2）。
7. **§1.5 谓词缺口与关联数据基础**：authz.rs 谓词两支均无 `core.product_member` 分支（全文实读）——GAP-2 成立；`product_project_link`（0038 L49-62）`UNIQUE (product_id, project_id)`（`ck_product_project_link_pair`）；0047 `ADD COLUMN withdrawn_at` + `uq_product_project_link_active … WHERE withdrawn_at IS NULL`；0040 `product_member` PK `(product_id, principal_id)` + role CHECK owner|member；IV-ACCESS-001 规则编号核对——候选引用的规则 4「不得额外要求 Project membership」、规则 5「未关联不授权」、规则 7「非 Product 上下文遵循自身契约」与决策文规范规则 4/5/7 逐条对上 ✓。
8. **§1.6 回复端点门链**：`pm_interactions.rs` L58-60 = `interaction_project` → `require_project_visible` → `require_human_decision_context`；`require_human_decision_context`（support.rs L106-132）`interactive|off` 放行 + **查库** `principal.kind='human'`，机器通道 403；应用服务 `submit_interaction_response`（interaction.rs L945 注释「§8.3 全部六项 fail-closed 二次断言」；检查① L995、检查③ L1015、检查④ L1053、检查⑤ L1058、检查⑥ L1063）✓（门链结构成立；检查③的语义影响见 MINOR-1）。
9. **§1.7 deadline 事实链**：`human_intervention_timeout_secs()`（L36-41）读 `AI_PM_HUMAN_INTERVENTION_TIMEOUT_SECS` 缺省 120；`report_interaction` ④ 同事务写 `deadline_at = Utc::now() + Duration::seconds(N)`（L221-246）、⑦ 同事务建活跃 waiting 行且 `deadline` 同值、`questions` jsonb `[0].interaction_id` 承载 interaction_id（L300-322）——候选 §3.1「backed_by_interaction_id 派生字段」的数据基础逐字成立；sweep（L615-648）`UPDATE … SET status='timed_out' WHERE status='pending' AND deadline_at < now()` + 调度保护 `human_wait → timed_out` + 审计 `interaction.timed_out`，**不触碰 task_waiting、不关链**；`resolve_waiting`（L903-920，UPDATE 在 L908-909）按 `task_id AND ended_at IS NULL` 结行；`retry_interaction`（L768 起）仅对 `timed_out | cancelled` 前驱、旧行让出 `chain_open`、新行「deadline 重置」（L810 注释）——「持久化不重算不顺延」「sweep 不结 waiting」「重试 = 新行新 deadline」三条全部与实态一致；worker `main.rs` blob `dddde6f0` L243 调 `interaction_timeout_sweep` ✓。
10. **§1.8 前端回复链**：`execution-plans.ts` `getHumanAttentionQueue(projectId)` → `GET /v1/pm/projects/${projectId}/waiting`（L331-334）、`SubmitInteractionResponseResult` 含 `replayed` / `continue_command_id`（L336-345）、`submitInteractionResponse(interactionId, …)` 仅需 interactionId（L347 起）；`HumanInterventionView.vue` `useDesignProject()`（L22/L38）、按 projectId 加载（L68）、`submitInteractionResponse(item.id, …)`（**L149**，与候选引用逐字一致）✓。
11. **§2.3-4/§3.2 先例**：`list_product_tasks`（product.rs L1285 起）非 TrustedHuman → `NotFound`；TrustedHuman 判定 = owning Team 有效人类成员 EXISTS；`list_products`/`product_profile` 同口径（L343/L377 起）——候选端点授权锚与 404 口径的先例引用成立 ✓。
12. **GAP-6**：IVP-AI-PM-MCP-001 头部「Draft / 0.1.0」；其 L230 明文「tools/list 清单恒为 26 个、无跨项目枚举类工具（DEV-TASK-084 设计 F-34）」——候选 GAP-6 表述与协议实文一致 ✓。
13. **§0 摘要核心数字**：三类 item_type、四个权威来源表（task_interaction / task_waiting / review_approval / design_approval）、单一谓词原语、零新状态存储、零新 ACL——与下述 §5-1/§5-5 核验结果一致 ✓。

## 4. Findings

无 BLOCKER、无 MAJOR。MINOR-1 为候选论证精度问题（V0.2 必须修订），MINOR-2 为上游文档陈旧陈述的移交项（不阻塞候选）。

### MINOR-1 — §4「必然通过其门链」普适命题可证伪：needs_approval 交互卡片存在可见但回复被拒的既定缝隙

- **位置**：候选 §0 摘要「回复动作零改造复用……『卡片可见 ⇒ 回复授权』按构造闭合」；§4 命题「对聚合数据集 Q(caller, P) 中的**任何** interaction_required 卡片，caller 调 POST /v1/pm/interactions/{interaction_id}/responses **必然通过其门链**，无需任何改造」。
- **证据**：`submit_interaction_response` 检查③（interaction.rs blob `baec9949` L1015-1026）：`reason == "needs_approval"` 时强制 `ensure_governance_authorized`（Project Lead 或已授权 Approver），否则 `Forbidden("this interaction requires Project Lead or an authorized Approver")`。而 `needs_approval` 是 `task_interaction.reason` 的四值之一（0001 blob CHECK），此类卡片 `required_response` 恒真、`options/required_response` 非空（§3.3 会展示操作控件）——即存在**数据集内可见、但回复被既有门 403 拒绝**的卡片子集。另有瞬态缝：检查⑤（L1058-1062）对已过 deadline 但尚未被 sweep 的 pending 行返回 Conflict（清扫间隙竞态兜底，L1057 注释自认）。
- **影响评估（陈述性 over-claim，非设计性错误）**：两条缝隙均为现行 per-project 面的**既有行为**（Project 页同样向无治理角色的可见成员展示 needs_approval 卡片并可能在回复时 403），聚合设计未引入新风险面；候选 §4 第 4 条「应用服务六项检查：与读取路径无关，照常执行」是诚实的，但未与顶部普适命题调和——按字面读，命题为假。R-ACP-10 的治理分级本身是既裁行为，本评审不质疑其正当性。真正的整改点是**命题精度与 UI 披露**：V0.2 §4.2「只有存在有效响应契约的事项才展示操作控件」在 needs_approval 子集上不足以防止无效操作控件（有响应契约 ≠ 该 caller 可提交）。
- **要求**：V0.2 修订——① §4 命题收窄为「可见性门（require_project_visible）与人工决策通道门（require_human_decision_context）按构造必然通过」；② 明确披露检查③治理级回复门为**继承的、不随本契约改变**的 reason 级授权（needs_approval 卡片可能 403），检查⑤清扫间隙 Conflict 为瞬态既有行为；③ 建议在 §3.3 或 §4 为 Inbox UI 登记该呈现含义（needs_approval 卡片的操作控件需容错 403 或按 reason/角色预判），具体呈现设计留给前端任务，不属本契约。

### MINOR-2 — 上游文档实现状态陈述陈旧（移交控制会话/Owner；候选边界处理已核验恰当）

- **位置与证据**：Team 全域基线 V1.2 blob `2bcf7f1b` §7（L135）/§8（L143）/§10（L173-174、L195）——「无 team_id」「尚未合并」「分支级 IMPLEMENTED 未合并」（另 §3.1 L71 一处）；已验收基线 V0.2 §13.3-3 注记「Team-scoped Project 可见性未实现」。上述均为**陈述性陈旧**：与 master 实态（PR #55 / `44bd2be6`，2026-12-13；迁移 0063 blob `9aa154f7`；authz.rs TrustedHuman 支依赖 `p_vis.team_id`）不符。值得注意：PR #55 合入（2026-12-13）**早于** V0.2 落笔与 DEV-REVIEW-144 评审（2026-12-24）——144 核验了 `list_product_tasks` 的 owning-Team 谓词存在（其 §3-7）但未把它与 Project 级可见性实态连通，其 MINOR-3 要求 V0.2 标注的「未实现」注记因此固化了陈旧陈述。
- **影响分级**：① 陈述性陈旧（本文所列全部实态句）——须订正，不推翻任何决策；② **无设计性错误传播**：V0.2 §13.3-3 的设计约束本体（并集口径是目标态输入、不得当现行授权来源、不得引入额外 Project ACL）与 D20-4 在授权决策层仍然有效——「现行授权仅 IV-ACCESS-001」在**治理决策层**为真（IV-ACCESS-001 是唯一经 Owner 批准的 Product→Project 访问决策；master 的 Team-wide 实现溯源 ai-pm TEAM-COLLAB 设计与迁移注释，不是 dev-ai-om 治理决策），候选 §2.1 的三层区分（授权决策层 / 实现谓词层 / 目标态）是正确调和，本评审确认其成立。
- **候选边界处理核验：恰当**。§1.4 明确「如实登记，本文不代改」，保留 V1.2「目标架构基线」标注、把实现事实以钉值独立陈述；§2.5 保持「目标态输入，非现行授权文书」；DEV-TASK-141 任务 §7 日志同步登记。候选未越权修改已验收基线或基线文档。
- **处置建议（移交，不阻塞候选）**：Team 全域基线 V1.2 与 V0.2 §13.3-3 注记宜在各自下一次触碰时由 Owner/文档维护者订正实现状态句（建议句式：「Team-wide 人类可见性已于 2026-12-13 经 PR #55 落地 master（迁移 0063）；『未实现』表述陈旧」）；如 Owner 认为需单独登记一条现状更正记录，由控制会话定。本评审不代改。

### NOTE-1 — §3.2 limit 约束的先例数值与候选提案不同（风格引用成立，数值系候选自选）

候选称 clamp 1..200、默认 50「沿 project_run_events clamp 风格（blob `a929d605`）」——实态为 `limit.clamp(1, 500)`（execution_read.rs L327 实读，默认值在 handler 侧）。风格先例真实存在；1..200/50 是候选自选参数。V0.2 宜把「沿用的是 clamp 风格而非具体数值」写明，避免读者把 200/50 误读为现有口径。

### NOTE-2 — 键集游标对可空首键的编码未定义（实现期细节，OD-2 覆盖排序风格、未覆盖编码）

§3.4 排序键 `deadline_at ASC NULLS LAST` 首键可空，cursor 编码须区分 NULL 行（否则 NULLS LAST 段的续页定位不唯一）；三元组 `(deadline_at, created_at, item_id)` 中 `item_id` 为源表 uuid（gen_random_uuid），跨类型唯一，全序成立。契约层自洽；编码属实现细节，建议 V0.2 加一句「cursor 编码含 NULL 标记语义」或留给实现任务规格。

### NOTE-3 — TrustedHuman（auth_mode 推导）与 require_human_decision_context（查库 kind）的理论分化点

聚合端点入口按 §2.3-4 仅判 `CallerScope::TrustedHuman`（auth_mode ∈ {interactive, off}）；回复门第三道另查库 `principal.kind='human'`。现行鉴权下 interactive/off 仅人类会话持有，两者不分化；但若未来出现非 human 主体持 interactive 会话，聚合面可见而回复 403 的分化将出现。MINOR-1 修订收窄命题后此点自然并入「门链≠可见性」的一般表述；实现任务如愿意可在聚合入口复用同一查库校验以对齐，非必需。

## 5. 必答核验点逐项结论（九项）

1. **零第二权威：成立**。三类 item_type 四条腿全部纯派生：`interaction_required` = `delivery.task_interaction WHERE status='pending'`（与现行队列同谓词）；`waiting` = `delivery.task_waiting WHERE ended_at IS NULL`；`approval` = `governance.review_approval` / `design.design_approval WHERE status='pending'`（§3 全部源表 DDL 与 execution_read.rs 三腿实读核对，见 §3-2/3）。派生字段 `backed_by_interaction_id`（questions[0].interaction_id 提取——interaction.rs ⑦ L300-322 实证）、`reason_class`、`project_name` 均为读时计算；§3.1 规则 1 明文不合并、不 Materialize、不派生新状态。「派生投影」语义与 ai-pm 现有读面实现模式一致（project_waiting 即读时三腿投影、无物化）。唯一注意点：reason/kind 原值透传 + `reason_class` 派生枚举并存，契约已声明「不翻译、不归并」，权威归属未动。
2. **可见性谓词复用主张：现实可行**。`project_visibility_predicate` 是 pm-application 的导出**函数**（返回参数化 SQL 片段），不是调用点内联逻辑；`require_project_visible`/`project_visible` 本身就以 `format!` 组装该片段（support.rs L225-238）。聚合 SQL 以 EXISTS 内嵌同一函数产物（候选 §2.3-3 所述「同 require_project_visible 的组装方式」）在服务端完全可行——`project_ref` 形参即为此设计（`p.id` / `r.project_id` 等外层表达式均可传入）。「同一判定点逐字复用」不依赖两处文本巧合，机制成立。
3. **§1.4 重大现状发现：为真**（详见 §3-5/6 与 MINOR-2）。PR #55 / `44bd2be6`（2026-12-13 19:13:59 +0800）在 origin/master；迁移 0063 内容逐行核对一致；TrustedHuman 谓词依赖 `team_id`。对 D20-4 的影响：授权决策层表述仍真、实现实态层须按候选三层区分阅读（陈述性陈旧 vs 设计性错误已分级，见 MINOR-2）；候选对「授权标注不变」的边界处理**恰当**（不代改上游、保留目标态标注、实现事实以钉值陈述）。
4. **回复授权闭合：主体成立，普适命题须收窄**。可见性门闭合论证（同一谓词原语、同一判定点）经 §3-4 机制核验**成立**；`require_human_decision_context` 对 TrustedHuman 通道必然放行（现行 auth_mode 分配下）成立；waiting/approval 卡片无响应契约、不提供回复控件（§3.3/§4-7），design approval 的裁决走既有审批端点且其可见性同门控——衔接登记恰当。**缝隙**：needs_approval 交互卡片受检查③治理级角色门约束、可能 403（MINOR-1）；sweep 间隙检查⑤瞬态 Conflict；均系继承行为，不改「零改造复用」结论。
5. **IV-ACCESS-001 合规：成立**。数据集 = `Links(P) ∩ Visible(caller)`：无新增 Project ACL 门；未关联 Project 被 Links 边界排除（规则 5）；§2.4 并集支明确「不在本候选授权实现」、唯一改点为共享原语、私加 JOIN 被明文禁止（反证排除写入 §4-2 推论）；现行谓词对 Product-only 成员的拒绝方向如实登记为 GAP-2 而非绕过（IV-ACCESS-001 与现行实现的唯一方向性缺口定性准确）。
6. **deadline/分页契约：与实态一致、口径自洽**。120s 事实链四要素（env 缺省 120、创建事务一次性持久化不重算不顺延、worker sweep `pending AND deadline_at < now()`、链保持开放 + waiting 行留存过期形态）逐条对上 interaction.rs/worker main.rs 实态（§3-9）；payload 承诺（`deadline_at`/`status`/`interaction.retry_of`/`generated_at`、不下发剩余时长、不新增 derived expired 字段）与「持久化不重算」哲学一致。排序 NULLS LAST + 键集游标 + total/truncated 口径自洽（NULL 编码细节见 NOTE-2）；「翻页间不保证快照稳定」「读己之写无窗口」（回复事务同事务结 waiting，blob `baec9949`）表述准确。
7. **OD/GAP：如实**。OD-1…6 全部以「建议 + 待 Owner」措辞登记，无一被候选代决（含 §2.4 的推荐但显式标注取舍待 Owner 的 OD-3）；GAP-1…6 逐条与 master 实态核对成立（GAP-1 无路由 ✓、GAP-2 谓词无 product_member 支 ✓、GAP-3 三腿无分页 ✓、GAP-4 sweep 不结 waiting ✓、GAP-5 design approval 无 task 列 ✓、GAP-6 MCP Draft 0.1.0 / 26 工具无跨项目枚举 ✓）。候选 §8 评审要求七项与本评审执行范围一致。
8. **实现授权无泄漏：通过**。头部「不构成实现授权、API 冻结或协议变更」；§2.4「需独立实现任务 + Owner 授权」；§3.5 租户级「登记为演进项（OD-1）」；GAP 表「另行授权」列齐备；§4 结论「不需要也不得为聚合卡片引入任何新回复端点或新授权分支」；§6/§7 保持待授权措辞。本报告亦不授权任何实现。
9. **活跃引用卫生：通过**。候选对 DEV-TASK-140 仅出现于源基线表：钉时（main `3d599a35`，2026-12-25 09:14）+「高频推进中……一律用『钉时 + 委托其任务文档』表述」——句式正确；正文无对 DEV-TASK-140 进度状态的实质断言，无被并发推进打脸的引用。评审复核时点该线实态（blob `d34ee9e6`：V0.11 评审 PASS WITH CONDITIONS、C-1 预检随迁、O-01 未决）与候选无依赖冲突。

## 6. OD/GAP 复核（评审员不代决）

维持候选 §6/§7 登记原状，全部等待 Owner：OD-1（租户级读面立项）、OD-2（分页风格 + NOTE-2 编码细节）、OD-3（GAP-2 谓词支与聚合端点交付排序）、OD-4（design approval 是否随 v1 入队）、OD-5（waiting↔interaction 归并层）、OD-6（端点命名）。本评审对 OD-3 的候选推荐（同任务落地）不做背书也不做否定——该取舍取决于排期与授权安排，属 Owner 权。

## 7. 实现授权无泄漏检查

**通过。**（详见 §5-8。）本评审确认候选全文无任何可被读作端点已可用、API 已冻结、谓词扩展已授权或实现已派发的表述；评审请求 §4 非目标与任务契约 §6 授权门（Not authorized：实现仓库写操作、API/DDL/协议修订、实现派发、merge/release/deploy）一致。

## 8. V0.2 修订条件（PASS WITH CONDITIONS 的具体内容）

1. **修 MINOR-1**：按其「要求」三点收窄 §4 命题与 §0 摘要句、披露检查③/⑤两条继承性回复拒绝路径、登记 Inbox UI 呈现含义（呈现设计本身留前端任务）。
2. NOTE-1/2/3 建议随 V0.2 顺带落实（一句话级：clamp 数值归属澄清、cursor NULL 编码声明、TrustedHuman/kind 分化点并入收窄后的门链表述），非强制条件。
3. MINOR-2 不阻塞候选修订：由控制会话/Owner 在 Team 全域基线 V1.2 与 V0.2 基线文档下次触碰时订正实现状态句（或另立现状更正登记）。

以上均为文档精度修订；完成并经作者自查后，本评审无需整轮重审，做定向复验即可。

## 9. 本评审实读材料与精确版本

**dev-ai-om（本会话拉取后 main `a6fc4412` → 评审后期 `9906dee4`，候选/任务 blob 全程未变）**
- 候选 V0.1 blob `26044f22`（交付提交 `2934b431`）；DEV-TASK-141 blob `77034656`；评审请求 blob `d1534268`（提交 `b1469115`）
- DEV-决策-020（D20-1…D20-6 实读）；DEV-TASK-139 基线 V0.2：验收内容 blob `dfef1739` ↔ 当前文件 blob `23ec8582`（diff +3/-1 仅 §9 裁决注记）；result/DEV-TASK-141/README.md blob `a7f5a34c`
- IV-ACCESS-001 blob `0dc743ba`；Team 全域基线 V1.2 blob `2bcf7f1b`（§3.1/§7/§8/§10 陈旧句定位）；IVP-AI-PM-MCP-001（Draft 0.1.0，L230 F-34 句）；protocol/catalog/README.md MCP 行
- DEV-REVIEW-144 报告全文（风格与 §1.4 关联句核对：其 §3-7、MINOR-3、NOTE-3）；DEV-TASK-140 任务文档当前态 blob `d34ee9e6`（引用卫生复核）；DEV-TASK-141 任务 §7 既有两条日志
- docs/认知/README.md 与 docs/认知/加载-策略.md（AGENTS.md §1.1 上下文加载）；AGENTS.md §1.5（IV-ACCESS-001 登记规则）

**ai-pm（`git fetch` 后 origin/master `277ff0b1`；本地检出 `7aa72993` 已分叉，未采用为基线）**
- §源基线全部 18 个后端 blob 逐一 ls-tree 比对（见 §2.1 表）；迁移 0075 blob `5efc6520` 存在性
- 实读片段：authz.rs L25-90（CallerScope/谓词函数全文）；support.rs L95-135（require_human_decision_context）、L200-275（project_visible/require_project_visible/require_task_project）；execution_read.rs L36-150（三腿 SQL 与行结构）、L313-330（run_events clamp）；product.rs L225-265/L330-390/L1278-1345（list_products/product_profile/list_product_tasks 谓词）；pm_interactions.rs L39-70（门链）；interaction.rs L30-50（超时配置）、L215-345（report_interaction ④⑤⑥⑦⑧）、L610-650（sweep）、L760-835（retry）、L895-925（resolve_waiting）、L945-1080（六项检查①③④⑤⑥）；worker main.rs L238-248（sweep 调度）；migrations 0001（L1251/1287/1770/2114/2550 DDL + L6319 索引）、0010（L250-290 design_approval）、0038（L49-62）、0040、0047、0063 全文
- `git grep` origin/master：无 Product-wide 队列路由（apps/pm-api/src 全树）；`git cat-file -p 44bd2be6` / `git log -1 --format=%ai` / `git branch -r --contains`（PR #55 合入三重取证）

**ai-pm-frontend（origin/main `9ce399b0`；本地检出 `ce72b5bb` 未采用为基线）**
- 4 个钉值 blob ls-tree 比对；`execution-plans.ts` L330-356、`HumanInterventionView.vue` L145-152 + 关键 import/加载行实读

核验方法：`git pull --rebase`（dev-ai-om）、`git fetch origin`（两实现仓库）后以远端默认分支为准做 `git ls-tree` / `git cat-file -p` / `git cat-file -e` / `git grep` / `git branch -r --contains` / `git diff` 逐 blob 取证；MSYS 环境未使用 `git show <rev>:<path>`。未写入任何实现仓库；未触碰候选原文与 DEV-TASK-139/140 线文件；未代 Owner 决任何开放决策。本报告不授权任何实现。

## 10. 定向复核（V0.2）——PASS

- Date: 2026-12-25
- Reviewer: V0.2 定向复核会话（fresh session，与候选作者会话、本报告 §1-9 的 V0.1 评审会话、V0.2 整改执行会话均无关；按本报告 §8/§9 做窄范围定向复验，非整轮重审）
- 复核对象：候选 [V0.2](../../设计/Product-wide人工介入聚合读契约-设计候选-V0.2.md) blob `21fb756fadd2788c71a41b93ea7b9c81a57987e1`（提交 `3c29ab02`）+ MINOR-2 移交增注提交 `423b57ef`（3 files，+9/-0）+ 杂散文件事故闭环提交 `9a79cfe7`/`0462d3ca`
- 方法：V0.1 blob `26044f22` ↔ V0.2 blob `21fb756f` 全量 diff（44+/15-）逐 hunk 核对；`git cat-file -p baec9949`（D:/projects/ai-pm）抽查行号；增注三文件 `git diff 423b57ef^ 423b57ef` 逐行核对；事故两提交逐个 `git diff-tree` 核验；全部 blob 钉值 `git hash-object` / `git cat-file -e` 实算比对。

### 10.1 MINOR-1 收窄保真——CLOSED

1. **命题如实收窄**：V0.2 §4 命题改为「可见性门（`require_project_visible`）与人工决策通道门（`require_human_decision_context`）按构造必然通过」，并明文撤销 V0.1 普适命题（「V0.1 的『必然通过其门链』普适命题不成立」）；§0.2 摘要句同步收窄；全文 grep 无残留普适门链主张。
2. **两条拒绝路径披露与源码一致**：检查③——ai-pm `git cat-file -p baec9949` 实读 L1015 = 「检查③（R-ACP-10 已裁 a 分级）：needs_approval → 治理级（Lead/Approver）」注释，L1016 起为 `reason == "needs_approval"` → `ensure_governance_authorized` → `Forbidden("this interaction requires Project Lead or an authorized Approver")`，与 V0.2 披露及本报告 §4-MINOR-1 证据逐字一致（V0.2 引 L1015-1026 与本报告原引一致）；检查⑤——L1059 = 「检查⑤：deadline（belt-and-braces，§8.2 清扫间隙竞态兜底）」注释、L1060-1064 `Conflict("human intervention deadline has passed")`，V0.2 引 L1059-1064 精确命中（本报告原引 L1058-1062 为同块近似区间，V0.2 引用更精确，非漂移）。
3. **「零改造复用既有 REST」结论保留未削弱**：§4 结论「回复链零改造复用既有 REST 成立（AC-03）」保留，并补强论证（两条路径系继承行为、非本契约引入）。
4. **diff 范围合规**：44+/15- 全部落在整改范围——头部标题/状态/评审依据行、§0 重构（0.1 变更摘要逐条对应评审 + 0.2 收窄结论）、§4 收窄+披露+Inbox UI 呈现含义登记、NOTE-1（§3.2 limit 行）、NOTE-2（§3.4 + OD-2 指针）、NOTE-3（§4-3）、§8-4 已知答案注记、变更历史，以及 MINOR-2 移交落地交叉引用（§1.4/§2.5 各一句）与源基线「V0.2 落笔注记」（钉值未复检未改动的如实披露）；**零新增字段、零新增端点、零新增授权分支**（逐 hunk 核对确认，结论句含「含绕过检查③治理门的任何分支」的明文禁止）。
5. **R-ACP-10「不质疑不改变」边界如实**：披露①明文「R-ACP-10 的治理分级本身是既裁行为，本契约不质疑其正当性，也不改变它」；结论句「本契约不改变也不绕过它们」。

### 10.2 MINOR-2 三处增注——CLOSED（只加不改 + 引用真实）

- `423b57ef` 实测 diff = 3 files、+9/-0，全部为纯追加行，无任何原句删改：
  1. DEV-决策-020 文末「## 增注（2026-12-25，事实底座更新）」（+6 行）：TEAM-COLLAB 迁移 0063 + TrustedHuman 支经 PR #55（`44bd2be6`）2026-12-13 合入 master、D20-4「现行授权仅 IV-ACCESS-001」为登记时教义口径陈述、六项裁决内容不变——事实陈述与本报告 §3-5 核验一致；本复核在 ai-pm 独立重证：`git cat-file -p 44bd2be6`（committer GitHub，author/committer date 2026-12-13 19:13:59 +0800）、`git branch -r --contains 44bd2be6` 含 `origin/master`、迁移 0063 blob `9aa154f7` 在 `277ff0b1` 树实存且含 `team_id NOT NULL`。
  2. 已验收基线 V0.2 §13.3-3 第 3 条下新增日期子弹（+1 行）：「Team-scoped Project 可见性未实现」陈述性陈旧订正、设计约束本体不变声明、链接本报告与 DEV-决策-020 增注；原条目文字未动。
  3. Team 全域基线 V1.2 §7 段后新增日期引用块（+2 行）：§3.1/§7/§8/§10「无 team_id / 分支未合并」陈旧句披露、目标架构基线定位不变、原句按原文保留；原句未动。
- 边界：三处增注均为带日期、带依据链接的事实订正，未改任何裁决/基线正文，符合本报告 §4-MINOR-2「下次触碰时订正」移交处置建议。

### 10.3 杂散文件事故闭环——CLOSED

- `9a79cfe7` 文件清单实核（`git diff-tree`）：3 个申报任务文件（DEV-TASK-141 任务 §7、`docs/设计/README.md`、`result/DEV-TASK-141/README.md`）+ 1 个杂散 `A .gitignore`——该杂散文件即事故本身（`0462d3ca` 提交信息已如实申报原因与处置），除它之外无其他误入文件。
- `0462d3ca` 实核：仅 `D .gitignore`；被删内容实读 = 单行 `tmp`（`git cat-file -p 9a79cfe7:.gitignore`）。
- 当前仓库：`git ls-tree HEAD` 根目录无 `.gitignore`；`git ls-files` 无 tracked 根级 `.gitignore`；本地 `D:/projects/dev-ai-om/.gitignore` 存在且为未跟踪态（`git status` 列于 Untracked）。
- 累计效果（`9a79cfe7` + `0462d3ca`）= 恰好 3 个申报任务文件；事故闭环。

### 10.4 状态一致性——CLOSED

- V0.2 blob 钉值三方一致：DEV-TASK-141 任务 §7 日志（`21fb756fadd2788c71a41b93ea7b9c81a57987e1`，提交 `3c29ab02`）、`result/DEV-TASK-141/README.md`（V0.2 行同 pin）、`docs/设计/README.md`（`21fb756f` + `3c29ab02`），与 `git hash-object` 实算值逐一相符；候选头部状态行 = 「DRAFT — V0.1 评审条件整改版；待定向复核与 Owner 确认（OD-1…6）；不构成实现授权、API 冻结或协议变更」。
- V0.1 历史标注到位：`docs/设计/README.md` 与 result 索引均标注「历史候选（blob `26044f22` 未改动）……由 V0.2 取代」；V0.1 blob 实存未动（`git cat-file -e` 实证）。
- 本报告文件在复核起点实算 blob `32c5c381`（与候选 §0.1 引用一致）。

### 10.5 定向复总结论

**PASS —— MINOR-1 强制条件闭环（命题如实收窄、两条继承性拒绝路径披露与源码一致、零改造结论保留、diff 范围合规、R-ACP-10 边界如实）；MINOR-2 移交项三处增注落地合规（只加不改、带日期与依据、引用真实）；杂散文件事故闭环；状态一致。候选 V0.2（blob `21fb756f`）可呈 Owner 裁决 OD-1…6。本节为窄范围定向复验，不推翻本报告 §1-9 其余结论，亦不授权任何实现；Owner 对 OD-1…6 的确认仍是设计基线接受的前置条件（AC-06）。**

（定向复核证据基线：dev-ai-om main `f2ea2405` 起复核、追加于 `0462d3ca` 之后；ai-pm 本地 `7aa72993` 检出仅作 `git cat-file` 对象取证（blob `baec9949` / `44bd2be6` / `9aa154f7`），基线仍以 `origin/master@277ff0b1` 为准。未写入任何实现仓库；未代 Owner 决任何开放决策。）

## 11. V0.3 delta 定向核验——PASS

- Date: 2026-12-25
- Reviewer: V0.3 delta 定向核验会话（fresh session，与候选作者会话、本报告 §1-9 评审会话、§10 复核会话及各整改/更新执行会话均无关）
- 核验对象与范围：候选 [V0.3](../../设计/Product-wide人工介入聚合读契约-设计候选-V0.3.md) blob `12ad69cf9910834825c5181e8a589791ccce8ef8`（提交 `5d94ad20`）相对 [V0.2](../../设计/Product-wide人工介入聚合读契约-设计候选-V0.2.md) blob `21fb756f` 的 delta = 租户级设计节（§3.5 扩写）+ §7 OD 裁决标注 + §8-8（及 §0.1 变更表声明的同步注记与编辑性重排）；MINOR-1 条件已由本报告 §10 定向复核 PASS 闭环，本节不重验。
- 方法：`21fb756f` ↔ `12ad69cf` 两 blob 全量 diff（113+/23-）逐 hunk 核对；[DEV-决策-021](../决策/DEV-决策-021-DEV-TASK-141聚合读契约OD裁决-2026-12-25.md)/[DEV-决策-022](../决策/DEV-决策-022-DEV-TASK-141聚合读契约OD裁决二-2026-12-25.md) 全文实读逐行映射；V0.3 全文授权表述清点；三方登记 blob 实算比对；ai-pm `git fetch origin` 后对 `origin/master`（= `277ff0b1`，与候选钉值一致、未漂移）`git ls-tree` / `git cat-file -p` 抽验派生来源（MSYS 未用 `git show rev:path`）。

### 11.1 租户级节忠实性——CLOSED

1. **diff 范围合规**：23 行删除全部为「原句保留 + 追加注记」式替换或编辑性重排（头部标题/状态/评审依据/审计方法行、§0 重排为 0.1/0.2/0.3、§2.4 OD-3 段、§3.1 规则 1/2、§3.2 命名行与租户段与 `project_id` 参数行、§3.5 节标题与结句、§4 命题尾句、GAP-1/2/5 行、§7 节标题、变更历史 V0.2 行），逐 hunk 与 §0.1 变更表 6 项一一对应；§1、§2.1-2.3、§2.5、§3.3、§3.4 原有内容、§5、§6 其余行、§7 OD 表、§8-1…7 零改动。
2. **D21-1 要点逐项落位、无发明新机制**：数据集 `T(caller) = Visible(caller)` 全集（§3.5.2）；同一 `project_visibility_predicate` 判定点逐字复用并引本报告 §5-2「现实可行」（谓词为 pm-application 导出函数、返回参数化 SQL 片段、`project_ref` 形参支持任意外层表达式——与 §5-2 原文论断逐字对应，§3.5.2）；同四表投影零新状态（§3.5.3）；同键集三元组分页 + 游标 NULL 编码实现期定义项（§3.5.4）；payload 与 Product 级一致 + Product 归属派生字段（§3.5.5）；回复同 REST 零改造（§3.5.6）；授权面差异如实列载（§3.5.7：数据集 ⊇ Product 级、含未关联 Product 的可见 Project 卡片、IV-ACCESS-001 不构成边界来源）；交付排期随实现授权任务确定（§3.5.8）——与 DEV-决策-021 D21-1 原文逐项一致。新增内容仅限 D21-1 明示的「数据集/排序/授权面差异按候选 §3.5 已列要点展开」与纯派生归属字段（`product_id`/`product_name`，与 §3.3 `project_name` 同模式、非新状态）；无任何第二权威、新状态存储、新授权分支或新回复端点。
3. **派生字段来源抽验（ai-pm `origin/master@277ff0b1`）**：`migrations/0038_org_model_phase1.sql` blob `2c02b885`（与候选钉值一致）L35 `CREATE TABLE core.product`、L49 `CREATE TABLE core.product_project_link`；`migrations/0047_product_link_withdraw.sql` blob `0307fc96`（与候选钉值一致）`ADD COLUMN withdrawn_at` + 部分唯一索引 `uq_product_project_link_active … WHERE withdrawn_at IS NULL`——§3.5.5 数据来源引用真实；该索引按 `(product_id, project_id)` 配对唯一，一个 Project 对多个 Product 的多条有效关联是 schema 允许的真实现象，§3.5.5 将「无关联 → null、多关联口径 → 实现期定义项」如实登记，与实态相符。

### 11.2 §7 标注映射——CLOSED

六行逐一对决策原文核验，无映射错位、无超裁表述：

| OD | V0.3 标注 | 决策原文核验 |
|---|---|---|
| OD-1 → D21-1 | 立项、否决「本期不交付」建议、实现交付排期随实现授权任务确定 | 与 DEV-决策-021 §1 D21-1 逐点一致（含「不构成实现授权」） |
| OD-2 → D21-2 | 分页 UI 优先复用 `src/components/ui/pagination`、reka-ui ^2.11.0 已在依赖、仓内即已满足、缺项用 shadcn 兼容开源组件、前端实现约束非 API 契约变更、键集推荐案与「实现期复核成本后终定」继续有效 | 与 D21-2 原文一致 |
| OD-3 → D22-1 | 确认候选推荐：GAP-2 与聚合端点同任务落地；谓词扩展先期独立授权时首发用现行谓词亦合规 | 与 DEV-决策-022 §1 D22-1 逐字一致 |
| OD-4 → D22-2 | design approval 入队（`item_type='approval'`，`task_id=null` 按 GAP-5 如实披露） | 与 D22-2 一致 |
| OD-5 → D22-3 | 服务端只给 `backed_by_interaction_id` 链接字段、不做语义去重、卡片归并归前端 UI 设计 | 与 D22-3 一致（D22-3 原文「（阶段 2 Inbox 接线时处理）」时序括注未逐字携带——GAP-1「前端 Inbox 接线；实现任务另行授权」已覆盖该含义，无语义分歧，记录为观察非缺陷） |
| OD-6 → D22-4 | 端点命名 `human-attention`（沿 HumanAttentionQueue 语义） | 与 D22-4 一致 |

正文落点四注记与决策内容一致：§3.2 命名「已裁决（D22-4）：`human-attention` 确认采用」；§3.4 D21-2 前端分页组件口径注记（明示「前端实现约束，非 API 契约变更」）；§2.4 OD-3 段 D22-1 注记（并保留「谓词扩展本身仍需独立实现任务 + Owner 授权」边界句）；§3.1 规则 1 D22-2 / 规则 2 D22-3 注记。

### 11.3 实现授权无泄漏——CLOSED

- 授权免责声明落点清点：头部状态行（「不构成实现授权、API 冻结或协议变更」）、§0.1 行 1、§0.3 增补句、§3.5 裁决依据、§3.5.8、GAP-1 行、§7 标注块尾注（「标注块不得被读为实现授权」）、§8-8（「§7 裁决标注块与 §3.5 均不得被读为实现授权」）。
- 交付排期表述统一为「实现交付排期随实现授权任务确定」（§0.1 行 1、§0.3、§3.2 租户段、§3.5 裁决依据、§3.5.8、GAP-1、§7 OD-1 行，共 7 处）；全文无「端点已可用 / API 已冻结 / 实现已派发」类表述；§1「已实现」标注全部限于既有现状事实（带 blob 钉值），租户级节无一处把目标行为写成已实现。
- **并发事实如实登记（不影响本项结论）**：本核验进行期间 dev-ai-om main 并发落入 `9bf495a6`（[DEV-决策-023](../决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md)，Owner「授权」：D23-1 候选整体确认 + D23-2 后端实现授权 + D23-3/4 前端阶段）——实现授权由**独立决策记录**承载；V0.3 文本自身「不构成实现授权」的自我定位表述仍如实（文档不等于授权），且 D23-1 明示本 delta 核验在途、其结论须被实现吸纳。本节只核验 V0.3 文本属性，不改变 D23 任何裁决，亦不代 Owner 决任何事项。

### 11.4 pin 与历史一致——CLOSED

- `git hash-object` 实算：V0.1 `26044f22205a985b6921a35a1c13455dff0c834f` / V0.2 `21fb756fadd2788c71a41b93ea7b9c81a57987e1` / V0.3 `12ad69cf9910834825c5181e8a589791ccce8ef8`，与 [result/DEV-TASK-141/README.md](../../result/DEV-TASK-141/README.md)（V0.3/V0.2/V0.1 三行）、DEV-TASK-141 任务 §7 日志（V0.1/V0.2/V0.3 三条）、[docs/设计/README.md](../../docs/设计/README.md)（三行）三方登记逐字相符（含交付提交 `2934b431` / `3c29ab02` / `5d94ad20`）。
- V0.2 文件未被改动：blob `21fb756f` 自引入提交 `3c29ab02` 起经 `5d94ad20`/`660e75b1`/`0ede6527`/`e866b3a9`/`9bf495a6` 全部后继提交 `git ls-tree` 逐点不变；工作区实算值 = HEAD 树内 blob。
- 本报告 §10 为纯追加（`bc4d55fe` diff 0 删除行），§1-9 未动；报告现 blob `108d8faa`。观察（非缺陷）：候选头部行 7 所钉「报告 blob `32c5c381`」为 V0.1 评审时点的报告快照 pin，与 §10.4「复核起点实算 blob `32c5c381`」的登记对应一致，非 pin 漂移。

### 11.5 delta 核验总结论

**PASS——四项全部 CLOSED**：① 租户级节忠实（diff 范围合规、D21-1 逐项落位、派生来源抽验真实）；② §7 六行映射与四处正文注记均与 DEV-决策-021/022 原文一致；③ 实现授权无泄漏（免责声明齐备、排期表述合规）；④ blob 三方 pin 一致、V0.2 未动、报告 §10 纯追加。V0.3（blob `12ad69cf`）租户级 delta 核验闭环；按 D23-1 登记口径，本结论可作为实现吸纳依据。本节为窄范围定向核验，不推翻本报告 §1-10 其余结论，本身不授权任何实现。

（delta 核验证据基线：dev-ai-om main `9bf495a6`（核验起点 `e866b3a9`，期间并发落入 DEV-决策-023 随迁提交，候选/报告/请求文件 blob 未受影响）；ai-pm `git fetch` 后 `origin/master` = `277ff0b1` 与候选钉值一致。未写入任何实现仓库；未代 Owner 决任何事项。）
