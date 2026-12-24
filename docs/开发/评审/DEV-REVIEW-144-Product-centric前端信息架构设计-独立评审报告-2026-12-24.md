# DEV-REVIEW-144 — Product-centric 前端信息架构设计候选 V0.1 独立评审报告

- Review: DEV-REVIEW-144（Product-centric 前端信息架构；**原编号 DEV-REVIEW-139，2026-12-24 控制会话改号——MINOR-4 撞号结案，处置记录见[评审请求](DEV-REVIEW-144-Product-centric前端信息架构设计-评审-请求.md)**）
- Date: 2026-12-24
- Reviewer: 独立评审会话（与候选作者、§13 登记会话均不同会话；本报告全部核验为独立重做，未把登记文字当作已核实事实）
- Candidate: [Product-centric 前端信息架构设计候选 V0.1](../../设计/Product-centric前端信息架构-设计候选-V0.1.md)
- Candidate blob: `98ae20684ef2c66c412ad5064a48f77e8ad4a42e`（dev-ai-om main `4c1cbfa083fffc1fa7119d325ce324dd3c2241db`；§13 于 `a3b88088a598680bd97a19914fe92f0e0c13871c` 增补）
- Review request blob: `f4b871c7f23a1131e75e553f5da68eef451cae56`
- Task contract: [DEV-TASK-139](../../开发/任务/DEV-TASK-139-Product-centric前端信息架构与人机协作入口设计.md) blob `91f344e6b608d6df04e7e1944fa10a888f244bbd`
- Review mode: read-only design + cross-repository contract review。全部源码论断在本会话独立重新取证；未写入任何实现仓库。

## 1. Verdict

**PASS WITH CONDITIONS**

| Severity | Count |
|---|---:|
| BLOCKER | 0 |
| MAJOR | 0 |
| MINOR | 4 |
| NOTE | 4 |

候选 V0.1（含 §13 Owner 方向输入）的领域语义、授权边界、能力缺口登记和实现授权边界均经独立源码核验成立；未发现安全或权威性误述。条件项为 V0.2 修订前必须完成的四处精度修正（见 §6），另有一项治理登记问题移交控制会话（MINOR-4）。候选保持 DRAFT；Owner 对 §9 开放决策的确认仍是设计基线接受的前置条件，本评审不代 Owner 决策。

## 2. Baseline verification（候选 §10 / §13 blob 钉值逐条核验）

### 2.1 Frontend `Idevance/ai-pm-frontend`（候选钉值为 origin/main 基线）

远端默认分支 `main` 当前 tip = `9ce399b0`（2026-12-24，DEV-TASK-134 manifest 生成器）；本地检出 HEAD = `ce72b5bb`，与 origin/main **已分叉**（本地 8 个未推送提交、origin 3 个本地缺失提交；merge-base `a8982289`）。候选 §10 钉值逐条对照 origin/main：

| 文件 | 候选钉值 | origin/main 现值 | 结论 |
|---|---|---|---|
| `src/router/navigation.ts` | `eb1f4fdda6758a512998cf529699df7919291596` | 同 | 一致 |
| `src/router/index.ts` | `89be21955b833ccb0124ab6a0ef468b13f34a5b1` | 同 | 一致 |
| `src/views/products/ProductTabs.vue` | `30eeab497a945290364a13cfb621887539c11d97` | 同 | 一致 |
| `src/views/products/ProductOverviewView.vue` | `d59fbfc91d096b178212c917637104a0cbe2cab1` | `8155ca3baa364749495c563f8598e18b4dd07850` | **漂移**：仅 `@digua/http`→`@idevance/http` import 包迁移（commit `9ce399b0`）；论断不受影响（NOTE-1） |
| `src/views/goalchat/GoalChatListView.vue` | `bc86b0c6842929129b879c31434356387c22ba4b` | 同 | 一致 |
| `src/views/project/execution/ExecutionCenterView.vue` | `f8b8b1814c0004f93429bb85880bceb085980a5f` | 同 | 一致 |
| `src/views/project/tasks/overview/TasksOverviewView.vue` | `1bdc73533cc700da751b25a8365a5d1a72b1ad58` | 同 | 一致 |
| `src/api/products.ts` | `6fc826416f6c292df15bf66f019493b2ee2b00ef` | 同 | 一致 |
| `src/api/execution-plans.ts` | `70b547a13ca5388b7e71433798269f84e99288d5` | 同 | 一致 |
| `src/api/pm.ts` | `a73ca57210b5a0e1c3703a4bc1ae9a63135e6d27` | 同 | 一致 |

钉值基线实为 `ea81507`（产品域全局化 IA 裁决落地提交）至 `9ce399b0` 之间；全部 10 个钉值 blob 均存在于对象库（`git cat-file -e` 通过）。

### 2.2 Backend `Idevance/ai-pm`

远端默认分支 `master` 当前 tip = `277ff0b1922eb575d683e40dbe50e9477ebc1f26`（IV-ACCESS-001 AGENTS.md 登记）；本地检出 HEAD = `7aa72993ac798d7c192071ba1686f50d5dce4267`，与 origin/master **已分叉**（本地 25 个未推送提交——goal-chat 分支栈 + DEV-TASK-124/125 修复；origin 1 个本地缺失提交即 `277ff0b1` 本身）。候选钉值对照：

| 文件 | 候选钉值 | origin/master 现值 | 本地 HEAD 现值 | 结论 |
|---|---|---|---|---|
| `apps/pm-api/src/products.rs` | `e753e621533439f924fd00594b0cca0cf7f0323d` | 同 | 同 | 一致 |
| `crates/pm-application/src/product.rs` | `a52a749c68914810737f39af366c625cf2eab757` | 同 | 同 | 一致 |
| `apps/pm-api/src/pm_execution.rs` | `107152b3d249f06875881165867e7a67ce7718e5` | 同 | 同 | 一致 |
| `crates/pm-application/src/execution_read.rs` | `a929d605e872b042646d4f9333603431a80b984e` | 同 | 同 | 一致 |
| `apps/pm-api/src/pm_interactions.rs`（§13） | `0d4e7ac2b405b45e01f83997b822398db9bdf312` | 同 | 同 | 一致 |
| `crates/pm-application/src/interaction.rs`（§13） | `baec99495d5b52a94489a5103b3117cd6618b1bb` | 同 | 同 | 一致；与 DEV-TASK-027 审计钉值（`docs/开发/任务/DEV-TASK-027-领域-对象-审计.md` 行 1153）交叉一致 ✓ |
| `apps/ai-pm-worker/src/main.rs`（§13） | `fc679dd80336b28590115113f4d51bd91df02c7b` | `dddde6f067455766bbc69ca8d871ad19ea56afa7` | 同钉值 | **仅本地 HEAD 匹配**；origin/master 版本少 287 行，但 `interaction_timeout_sweep` 调用两侧均在（origin 行 243 / 钉值行 247），论断两侧成立（NOTE-2；§13.4 已披露 provenance） |

### 2.3 其他基线（本评审日实读）

- `Idevance/congition` HEAD = `25671d4`（DEV-TASK-136 fix round；pc-service 实现已合入 main）。workspace = cognition-fs / pc-catalog / pc-service 三 crate。
- `Idevance/dev-ai-om` 评审读基线 = `4c1cbfa0`；IV-ACCESS-001 blob `0dc743bab24f6e5354bc99bc00ff058b3c62519b`（Approved）；Team 全域基线当前为 **V1.2** blob `2bcf7f1b18365a16f79378cc171456d71a09ade6`（Owner 方向已接受；目标架构基线）；IVP-AI-PM-MCP-001 blob `bf364162a8a9844c0fa631f61df883874007b5e2`（Draft 0.1.0）。
- **评审期间并发推进（须披露）**：本评审执行期间 dev-ai-om main 被其他会话推进（`80955aca`/`0cb79ba7` 2026-12-24 22:36，至 `689d6a8c`；本报告提交为 `61a2d913`）。DEV-TASK-140 任务文档随之从候选基线态（`4c1cbfa0` 时 blob `4cbf7a1e`：「V0.6 candidate delivered; targeted independent review pending」）推进到当前态（blob `d575078eda2b25003ca5a369d4c666cb4cf72bbe`）：**V0.6 定向评审已完成，结论 NEEDS REVISION（0 Critical / 5 Major / 4 Minor / 3 Observation）；V0.7 整改轮待执行；Owner acceptance pending**。候选与被引 dev-ai-om 文档的其余 blob 在当前 HEAD 均未变化（已逐个复核）；MINOR-1 的证据按当前态表述。

## 3. 已独立核验的源码论断清单

以下候选论断逐条在本会话重新取证，全部成立：

1. **§2.1 导航现状**：钉值 `navigation.ts` Global 组含 `/personal /notifications /projects /products`（产品列表与项目同级，注释标注 Owner 2026-12-24 IA 裁决）；Goal-chat `/goal-chat` 位于 administrationGroup ✓。
2. **§2.1 ProductTabs**：5 个已实现页签（Overview/Members/Projects/Repositories/SSH Keys）+ 3 个 planned 禁用页签（Requirements/Knowledge/Activity）✓。
3. **§2.1 Product Overview**：profile/members/associations/feed 内容在钉值 blob 与现 blob 均成立 ✓。
4. **§2.2 Goal-chat 列表**：`scopeKind` ref 默认 `"project"`、手工输入 scopeId、进入页面 `useCurrentProject()` 取当前 Project；OwnerScope 归属创建后不可变更（Alpha 无生命周期）注释 ✓。
5. **§2.3 Execution Project-scoped**：`ExecutionCenterView` 经 `getHumanAttentionQueue(projectId)`、`listTaskRuns({project_id,page:1,size:100})`、`listProjectRunEvents(projectId,50)` 加载；Task 状态/Run 状态/attempt 视觉可辨设计不变量、waiting reason 五值（needs_info/needs_decision/needs_approval/external_dependency/no_executor_available）✓。
6. **§2.3/§13.3-2 读面收口**：`execution-plans.ts` 与后端 `pm_execution.rs` 均确认 `GET /v1/pm/projects/{project_id}/waiting`、`/execution-overview`、`/run-events`、`/agents`；后端另有 `/v1/pm/projects/{project_id}/delivery`（`pm_delivery.rs`）✓。**全 master 无任何 Product-wide waiting/queue/inbox 路由**（仅 profile/members/lifecycle/links/tasks/feed）✓。
7. **§2.4 Product Task 读面**：后端 `products.rs` 路由 `GET /v1/pm/products/{product_id}/tasks`；`product.rs::list_product_tasks` 谓词 = `CallerScope::TrustedHuman` + owning Team 活跃人类成员（`core.team_member` JOIN `principal.kind='human' AND is_active`），查询 `delivery.task_product` 活跃关联（`withdrawn_at IS NULL`），返回 project_id/status/priority 等 ✓。前端注释「Product Member 可读」与后端 Team-member 谓词的不一致真实存在，§6 登记准确 ✓。
8. **§2.4 Task 创建契约**：`pm.ts::createTask` 要求 `project_id` ✓。
9. **§2.5 / §4.2 队列构成**：`execution_read.rs::project_waiting` 按 `tenant_id + project_id` 查 `delivery.task_waiting`（活跃）、`delivery.task_interaction`（pending）、approval 行 ✓。
10. **§5/§13.4 数据归属**：`delivery.task_interaction` 含 `project_id uuid NOT NULL`（migrations/0001_baseline.sql）✓。
11. **§13.2 回复端点门**：`pm_interactions.rs` POST `/v1/pm/interactions/{interaction_id}/responses` = 交互所属 Project 的 tenant 解析 → `require_project_visible`（可见性门）→ `require_human_decision_context`（统一人工决策通道门，机器通道 Default Deny；六项检查在应用服务 fail-closed 二次断言）✓。不要求调用方处于任何 Project UI 上下文的表述成立 ✓。
12. **§13.2 上报链**：IVP-AI-PM-MCP-001 为 Draft 0.1.0，`pm_report_interaction` 在工具清单 **B 组**（`PM_MCP_AGENT_REPORT`，租约令牌，非人工批准入口）✓；协议已在 `protocol/catalog/README.md` 登记为草稿 ✓。
13. **§13.3-4 120s deadline**：`interaction.rs` `human_intervention_timeout_secs()` 读 `AI_PM_HUMAN_INTERVENTION_TIMEOUT_SECS` 默认 120；`deadline_at` 持久化、不重算不顺延（行 36–41、222–246）；sweep `WHERE status='pending' AND deadline_at < now()` 位于 `interaction.rs`，由 ai-pm worker main.rs 调度 ✓。
14. **§3.4/§6/§13.2 IV-ACCESS-001**：决策文 Approved（2026-12-23），Product membership + 有效关联 = 充分授权、禁止额外 Project ACL、不授权未关联 Project、非 Product 上下文遵循自身契约——候选表述逐条一致 ✓。
15. **§4.4/§6 Resources 现状**：congition 当前 pc-catalog（library）与 pc-service（服务实现）为不同 crate；无 KB 服务、无 ProjC 服务 crate；DEV-TASK-122（读取契约）In Progress、DEV-TASK-131/137 ProjC 设计侧、DEV-TASK-126 Activated、DEV-TASK-138 Completed——候选「不把 catalog/service/provider contract/运行可用性混同」的现状定位准确 ✓。
16. **§3.3/迁移**：`router/index.ts` 中 delivery/waiting/intervention/review 等页面全部位于 `/project/*` 路径；旧路径转发存在；候选「现有页面和深链保留」具备事实基础 ✓。

## 4. Findings

无 BLOCKER、无 MAJOR。以下 MINOR 均为精度/披露问题，不推翻任何设计结论。

### MINOR-1 — §11 对 DEV-TASK-140 的引用已陈旧（应被发现的陈旧引用）

- **位置**：候选 §11「其候选 V0.1 尚待源码审计、独立评审和 Owner 接受」。
- **证据**：DEV-TASK-140 在候选基线（`4c1cbfa0`，任务 blob `4cbf7a1e`）时为「V0.6 候选已交付、定向独立评审待执行」；截至本报告提交（`61a2d913`，任务 blob `d575078e`，任务 §20 + result 索引）：候选 **V0.6**（`2c78610a`）定向评审**已完成**，结论 **NEEDS REVISION（0 Critical / 5 Major / 4 Minor / 3 Observation）**，V0.7 整改轮待执行；此前已有多轮源码审计（V0.5/V0.6 §13 记录精确源钉，ai-pm 基线重查 `277ff0b1`）与 V0.1–V0.4 评审报告；「Owner 接受」仍未发生。候选 §11 所引「V0.1」对象本身也已演进五代。三个子断言中「尚待源码审计」不成立、「尚待独立评审」不成立、「尚待 Owner 接受」成立。
- **影响**：不改变 DEV-TASK-139 自身的依赖逻辑（§5.1/§9-1「待 DEV-TASK-140 结论」仍准确），但在「SOURCE-AUDITED」候选中误述兄弟任务状态，违反 AGENTS.md §1.2 精确修订记录要求。
- **要求**：V0.2 修订 §11 为当前事实（V0.6 候选、定向评审待完成、未 Owner 接受），或改为不带进度断言的中性引用。

### MINOR-2 — Goal-chat Product OwnerScope 的后端 provenance 未披露

- **位置**：候选 §6 能力表「API OwnerScope 支持 Product」（§2.2 上下文）。
- **证据**：ai-pm `origin/master@277ff0b1` 全树 **不存在** `/v1/pm/goal-chats` 后端代码（`git grep` 仅 AGENTS.md 命中）；该能力位于未合入 master 的 goal-chat 分支栈（`origin/feat/goal-chat-alpha-*` 等）与本地 HEAD `7aa72993`（`apps/pm-api/src/pm_goal_chat.rs` 行 152 `OwnerScope::Product(id)`，引入提交 `a5ec989c`）。前端侧成立：frontend main `goalchat.ts`（blob `b8f3fdb0`）与钉值 `GoalChatListView.vue` 均支持 Product scope。
- **影响**：§2 标题限定「前端 main 当前源码」，前端论断无问题；但 §6 以「API」为主语的后端能力断言未注明其 merged-to-master 状态为否，读者可能据「现状核验」误以为后端 master 已具备。设计方向本身不受影响（HCI-01/DEV-TASK-126 治理该栈的合入与一致性）。
- **要求**：V0.2 在 §6 该行注明后端能力位于 goal-chat 分支栈（本地 HEAD `7aa72993` / 分支 `feat/goal-chat-alpha-*`），master 合入前属「已实现未合入默认分支」。

### MINOR-3 — §13.2/§13.3-3 引用 Team 全域基线未标注其「目标架构、未实现」状态与版本

- **位置**：候选 §13.2 第二点、§13.3-3 并集口径。
- **证据**：Team 全域基线当前文件为 **V1.2**（blob `2bcf7f1b`），状态「Owner 方向已接受；目标架构基线」；其 §7 明确声明 Team 范围 Project 可见性**未实现**（源码无 `project.team_id`，实施前需归属模型变更）。§13.2「与已批准访问基线同向」对 IV-ACCESS-001（Approved，已核验）成立；对 Team 全域基线则是「与 Owner 方向同向」，并非现行强制授权规则。§13.3-3 把「Team 全域基线」列为聚合队列范围谓词并集的一支，如不注明状态，可能被读作现行授权来源。
- **影响**：§13 本身已登记为方向输入而非决策，风险受控；但按 AGENTS.md 记录纪律，方向输入引用目标基线时应标注其状态，避免后续读契约设计把目标态当现状授权实现。
- **要求**：V0.2 在 §13.2/§13.3-3 引用处标注「V1.2，Owner 方向已接受；目标架构基线，Team-scoped Project 可见性未实现」，并把 §13.3-3 的并集口径明确为「目标态设计输入」，实际谓词以后续读契约审计时的现行授权为准。

### MINOR-4 — Review ID `DEV-REVIEW-139` 撞号（治理登记问题，移交控制会话）

- **证据**：同目录存在两份使用 Review ID `DEV-REVIEW-139` 的请求：`DEV-REVIEW-139-PC-服务实现-独立评审-请求-2026-12-24.md`（DEV-TASK-136，提交 `5dd03276`，2026-12-24 15:31，评审已执行 ACCEPT WITH CHANGES）与本评审 `DEV-REVIEW-139-Product-centric前端信息架构设计-评审-请求.md`（提交 `faf22352`，19:42）。
- **影响**：仓库内「DEV-REVIEW-139」引用存在二义性，损害可追溯性。本报告文件名带 Product-centric 全称以自消歧。
- **处置建议**：由控制会话/Owner 为后建者另配编号（或在两份请求中互加撞号说明）。本评审不代为改号。

### NOTE-1 — ProductOverviewView.vue 钉值漂移（无实质影响）

钉值 `d59fbfc9` → origin/main 现值 `8155ca3b`，唯一差异为 `@digua/http`→`@idevance/http` import（commit `9ce399b0` 包迁移）。候选 §10 若在 V0.2 刷新基线可顺带更新该 blob。

### NOTE-2 — §13.3-4 worker sweep 钉值仅本地 HEAD 匹配

`fc679dd8`（本地 `7aa72993`）与 origin/master blob `dddde6f0` 不同（前者多 287 行），但 `interaction_timeout_sweep` 调度调用两侧均在；§13.4 已如实披露钉自本地 HEAD。论断在两 ref 上均成立。

### NOTE-3 — Team-predicate 模式同样适用于 Product Feed

`GET /v1/pm/feeds/products/{product_id}`（`feeds.rs`）采用与 `list_product_tasks` 相同的 TrustedHuman owning-Team 谓词模式。§6 的「Product member 读取 Product Task」对账行在后续执行时应一般化为「Product-scoped 读面（tasks/feeds 等）」统一对账，避免只修 tasks 漏 feed。

### NOTE-4 — 前端现状佐证 §4.3 约束的必要性

现 `ExecutionCenterView` 以固定 `page:1,size:100` 拉 Run 列表；候选 §4.3「不得仅加载固定前 100/200 项后声称全部任务」约束针对真实现存模式，V0.2/实现规划时应同步登记为前端现有行为偏差。

## 5. §13 一致性检查（评审请求 §2.7 / 候选 §12 最后一项）

按「§13 是方向输入、不是已批准决策」的前提独立核验：

1. **全局可见性 = 现行授权模型的 UI 推论**：**部分成立**。IV-ACCESS-001 侧表述经核验准确（Approved、充分授权、禁止额外 ACL）；Team 全域基线侧需按 MINOR-3 补状态标注。候选未把全局可见性表述为新 ACL，方向正确。
2. **两大参与方式 ↔ 四区前两区**：§13.2-3 的「一一对应、次序一致」与候选 §1 区域次序（Goal-chat、Harness Inbox、Execution、Resources）核验一致 ✓。
3. **聚合能力如实登记为缺口**：成立 ✓。§13.3-2「聚合读面是唯一硬缺口」与 §2.5/§6/§9-2 一致，且经源码核验 master 上确无 Product-wide 队列/聚合读端点；「回复动作走既有 REST、无需改造」经 `pm_interactions.rs` 门结构核验成立。
4. **deadline 显性化**：成立 ✓。当前契约 `deadline_at NOT NULL` 必有值，§13.3-4 将其升为 Harness Inbox 卡片一级元素（并入 §8 第 3 项 Figma 约束）与 §4.2 的「若契约提供」相比是加强而非冲突，方向一致。
5. **Project 降级为筛选器/下钻**：与 §3.4、§7（不要求用户理解内部 ID）一致 ✓。
6. **§13 未替 Owner 决定 §9**：核验通过。§13 开头与 §13.4 边界明确「不改变 DRAFT、不构成决策与授权」；§9 决策 2 仍标注「本决策仍待正式确认」✓。

## 6. 必答问题逐项结论（评审请求 §2）

1. **Product/WorkPackage/Project/Task 语义**：成立。候选准确区分 WorkPackage Product ownership（Owner 已确认、实现待修订）、`task_product` 显式关联、Task `project_id` 执行上下文、WorkPackage–Task primary assignment（§1/§2.4/§5/§5.1）；明确不以「关联 Project × 全部 Task」推导 Product Execution 集合（§2.4 末条、§4.3 默认集合、§5.1 末条），且 §5 明示不声称跨 Project WorkPackage 已实现 ✓。
2. **授权**：成立。§3.4 与 §6 逐字遵循 IV-ACCESS-001（不叠加 Project ACL、未关联不可推导）；Product membership 与 owning-Team membership 未混淆，且 §6 把 `list_product_tasks` 的 Team-member 谓词如实登记为「权限谓词与 UI 预期需专项对账」的契约/授权差异（另见 NOTE-3 的 feed 推广）✓。
3. **Goal-chat / CUT 边界**：成立。§4.1 Product 默认 OwnerScope + 既有 Goal-chat OwnerScope 不可静默变更（与前端「归属创建后不可变更」实现注释一致）；完成→Candidate Handoff→Receipt→CUT→正式 Task 权威边界完整保留（§2.2/§4.1，CUT/Task 归 AI-PM 权威）✓。
4. **Harness Inbox / Execution**：成立。§2.5 明确 DEV-TASK-138 机器准备/运维面 ≠ 执行期人工介入队列；未把 Project-scoped waiting/Run 端点表述为 Product-wide（且经核验不存在 Product-wide 端点）；响应/续跑/审批操作锚定既有契约（responses 端点 + continuation）；Task/Run/Agent/Delivery/Review/人工验收状态分离（§4.3 + 前端三态分离不变量）✓。
5. **Resources**：成立。§4.4/§6 经 congition `25671d4` 核验：pc-catalog ≠ pc-service、协议 Draft ≠ 已部署 API、ProjC 设计候选 ≠ 服务可用；Available/Not configured/Unavailable/No access/Loading/Error 状态分离，并禁止在 provider read contract 核实前填充虚构列表 ✓。
6. **WorkPackage 依赖**：成立（含 MINOR-1 的引用陈旧修正）。§5.1/§11 正确依赖 DEV-TASK-140，未暗示跨 Project WorkPackage 已实现 ✓。
7. **迁移与 Figma 范围**：成立。§3.3 现有页面/深链保留（前端 `/project/*` 路径与旧路径转发核验）；§8 只新增 Product-centric 页面、不新建文件、不改已交付 Goal-chat 画板；Product 导航四区 + Settings 下沉方案连贯且最小 ✓。

## 7. 仍开放的 Owner 决策（评审员不代决）

以下全部维持候选 §9 登记原状，等待 Owner：

1. **Product Task 的规范集合**——待 DEV-TASK-140 审计结论；Product-owned WorkPackages、primary Tasks、`task_product` 显式关联、历史/administrative Tasks 的关系不得混同。
2. **Product-wide aggregation 后续任务**——是否建立 Product-scoped read model/API（§13 方向输入强化了服务端聚合推荐，但仍待正式确认）。
3. **Product 首页与主导航**——Product Overview 默认落地 + 四区主导航 + Members/Projects/Repositories/SSH Keys/Lifecycle 下沉 Settings。
4. **Resources 初期范围**——Alpha 仅只读清单与状态，不加入资源写入/治理操作。

另移交控制会话（非 Owner 设计决策）：MINOR-4 的 Review ID 撞号处置。

## 8. 实现授权无泄漏检查

**通过。** 候选头部「本候选不构成实现授权、API 冻结或协议变更」；§11「DEV-TASK-139 不修改 DEV-PLAN-002、ai-pm API 或数据库，也不授权 WorkPackage 实现」；§13.4「不授权任何前端/后端实现、API 冻结或协议变更」；§13.3 全部缺口均指向「后续读契约设计」而非本次实现。评审请求 §4 非目标与任务契约 §7 授权门（Not authorized：实现仓库写操作、API/wire/DDL/协议修订、merge/release/deployment）一致。本评审未发现任何条文构成对 API、DDL、协议或授权策略的变更授权；本报告亦不授权任何实现。

## 9. V0.2 修订条件（PASS WITH CONDITIONS 的具体内容）

1. 修 MINOR-1：更新 §11 的 DEV-TASK-140 状态引用。
2. 修 MINOR-2：在 §6 Goal-chat 行披露后端 OwnerScope 能力的分支栈 provenance。
3. 修 MINOR-3：在 §13.2/§13.3-3 标注 Team 全域基线 V1.2 的「目标架构、未实现」状态（或以 DEV-决策形式由 Owner 确认后再引用）。
4. MINOR-4 由控制会话另案处置，不阻塞候选修订。

以上均为文档精度修订；完成并经作者自查后，本评审无需整轮重审，做定向复验即可。

## 10. 本评审实读材料与精确版本

**dev-ai-om（评审读基线 `4c1cbfa083fffc1fa7119d325ce324dd3c2241db`；评审期间并发推进至 `689d6a8c`，本报告提交 `61a2d913`）**
- 候选 V0.1 blob `98ae2068`（§13 增补提交 `a3b88088`；在当前 HEAD 不变）
- 评审请求 blob `f4b871c7`；任务契约 blob `91f344e6`（在当前 HEAD 不变）
- DEV-TASK-140 任务文档：候选基线时 blob `4cbf7a1e`，评审期间经 `80955aca`/`0cb79ba7` 推进至 `d575078e`（V0.6 评审 NEEDS REVISION；V0.7 待整改）；DEV-REVIEW-140 报告 V0.1–V0.4（V0.5 结论 NEEDS REVISION；风格参照）
- IV-ACCESS-001 blob `0dc743ba`；Team 全域基线 V1.2 blob `2bcf7f1b`；IVP-AI-PM-MCP-001 blob `bf364162`（+ catalog 登记）
- DEV-TASK-027 审计 blob（行 1153 交叉验证 `baec9949`）；DEV-TASK-122/126/138 状态行；DEV-REVIEW-139（PC 服务实现）请求 `5dd03276`

**ai-pm-frontend（origin/main `9ce399b0`；本地检出 `ce72b5bb` 已分叉，未采用为基线）**
- §10 全部 10 个钉值 blob（见 §2.1 表）；`src/api/goalchat.ts` origin blob `b8f3fdb0`

**ai-pm（origin/master `277ff0b1`；本地检出 `7aa72993` 已分叉，仅用于 §13 provenance 记录）**
- §10 全部 4 个钉值 blob、§13 三个钉值 blob（见 §2.2 表）；`migrations/0001_baseline.sql`（task_interaction 表）；`apps/pm-api/src/feeds.rs`；goal-chat 分支栈存在性核查

**congition（HEAD `25671d4`）**
- workspace 结构（cognition-fs / pc-catalog / pc-service）；pc-service src 清单

核验方法：`git fetch origin` 后以远端默认分支为准做 `git ls-tree` / `git cat-file -e` / `git cat-file -p` / `git grep` 逐 blob 比对；MSYS 环境下未使用 `git show <rev>:<path>`。未修改任何实现仓库。

## 11. 定向复核（V0.2）——NEEDS REVISION

- 日期：2026-12-24。复核会话：独立定向复核会话（fresh session，与候选作者、本报告 V0.1 评审、整改执行会话均无关）。
- 复核范围：仅本报告 §9 三项修订条件的闭环核验 + 无越界改动核验 + 状态一致性核验；非整轮重审。
- 复核基线：dev-ai-om main `286bee1a`（复核会话 `git pull --rebase` 拉取 `1f049d57..286bee1a`，其中含 DEV-TASK-140 会话新落的 V0.8 评审登记五提交 `4ae12a04`/`e3e780aa`/`0e68737e`/`d9ab0c70`/`286bee1a`）。候选 V0.2 blob 经 `git ls-tree HEAD` 实测为 `2a47136a151f39e40d49fe429147a691885352e3`（与任务文档 §8、result 索引 pin 一致），交付提交 `49808c78`。
- 核验方法：`git fetch` 后 `git ls-tree` / `git cat-file -p <blob>` / `git diff <blob> <blob>` / `git log --follow`；MSYS 环境未使用 `git show <rev>:<path>`。

### 11.1 逐条结论

1. **MINOR-1（§11 DEV-TASK-140 实态引用）——NOT CLOSED（单句陈旧；其余子项闭环）**
   - 已闭环子项：§11 三个链接（DEV-TASK-140 任务文档、[V0.7 评审报告](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.7.md)、[V0.8 候选](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.8.md)）均指向当前 main 实存文件；V0.7 结论「NEEDS REVISION（0 Critical / 2 Major / 1 Minor / 2 Observation）」与 V0.7 报告头部逐字一致；V0.8 交付提交 `32ab3604` 与 V0.8 报告头部「Candidate delivery commit」一致；「已有多轮源码审计 / V0.1–V0.7 多轮定向独立评审」「Owner 接受尚未发生」与任务文档当前内容一致。
   - 未闭环子项：§11「其当前候选 V0.8（V0.7 整改轮，文档提交 `32ab3604`）已交付、**定向独立评审待执行**」已被并发推进超越——按拉取后实态，DEV-TASK-140 任务文档（当前 blob `9f974357`，`0e68737e` 更新）Status 为「**V0.8 reviewed NEEDS REVISION; V0.9 documentation remediation required; Owner decision O-01 pending; Owner acceptance pending**」，§23 已登记 V0.8 targeted independent review result（[V0.8 评审报告](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审报告-V0.8.md) verdict NEEDS REVISION，0 Critical / 2 Major / 1 Minor / 2 Observation），报告提交 `4ae12a04` 已落 main。即 V0.8 的定向独立评审**已执行**，V0.9 文档整改待执行。
   - 溯源（如实记录）：V0.8 报告头部记「Governance repository baseline before report: main@320d0d00」——V0.8 评审在 V0.2 整改交付（`49808c78` 23:07）之后启动（`4ae12a04` 23:09），整改会话当时的描述并非失实，且 §11 已带「整改时核实的 main 实态」时间钉与「最新状态以其任务文档为准」委托句。但按本定向复核判定基线（以拉取后实态为准），该进度断言与任务文档当前内容不一致，构成与本报告 MINOR-1 同类的陈旧状态引用（读者会据 §11 误以为 V0.8 评审尚未发生）。
   - 修法（单句级）：V0.2 增补版 §11 将「已交付、定向独立评审待执行」更新为「已交付并经定向独立评审，结论 NEEDS REVISION（0 Critical / 2 Major / 1 Minor / 2 Observation；V0.8 评审报告）；V0.9 文档整改待执行」，其余不动；并同步刷新 blob pin（任务文档 §8、result/DEV-TASK-139/README.md、docs/设计/README.md——result 索引 V0.2 行「当前候选 V0.8 待定向评审」括注同步陈旧，宜随该修法一并更新）。本复核不代改候选与索引。

2. **MINOR-2（§6 Goal-chat OwnerScope 后端 provenance 披露）——CLOSED**
   - V0.2 §6「Product-scoped Goal-chat」行已按要求披露：后端能力位于未合入 master 的 goal-chat 分支栈（ai-pm 本地 HEAD `7aa72993` / 分支栈 `feat/goal-chat-alpha-*`）、`origin/master@277ff0b1` 全树无 `/v1/pm/goal-chats` 后端代码、master 合入前属「已实现未合入默认分支」。
   - 独立实测（`D:/projects/ai-pm` fetch 后）：origin/master 仍为 `277ff0b1`（与报告基线相同）；`git ls-tree origin/master -- apps/pm-api/src/pm_goal_chat.rs` 零输出（不存在）；`git grep "pm/goal-chats" origin/master` 零命中；ai-pm 本地 HEAD 实测 `7aa72993ac798d7c192071ba1686f50d5dce4267`，该 rev 下 `apps/pm-api/src/pm_goal_chat.rs` 存在（blob `5fb714c5`）且含 `OwnerScope::Product(id)` 解析（约行 152），引入提交 `a5ec989c` 实存，`feat/goal-chat-alpha-*` 分支栈本地与 origin 均在。披露属实。

3. **MINOR-3（§13.2/§13.3-3 Team 全域基线目标态标注）——CLOSED**
   - V0.2 §13.2 已在 [Team 全域基线](../../设计/Idevance-AI-知识-与-访问-基线-V1.md)引用处标注「版本状态标注（MINOR-3）：V1.2，Owner 方向已接受；目标架构基线——Team-scoped Project 可见性未实现」，并区分现行授权（IV-ACCESS-001）与「与 Owner 方向同向」；§13.3-3 已将聚合队列范围谓词并集口径明确为「目标态设计输入（MINOR-3 标注）」，写明 Team 全域基线不得被当作现行授权来源、现行授权仅 IV-ACCESS-001。
   - 文件实态核对：`docs/设计/Idevance-AI-知识-与-访问-基线-V1.md` 当前 blob `2bcf7f1b`（与本报告 §10 钉值一致），头部「版本：V1.2」「状态：Owner 方向已接受；目标架构基线」，其 §7 明示源码无 `project.team_id`、Team 范围 Project 访问策略实施前需归属模型变更——与 §13.2/§13.3-3 标注逐项一致。

### 11.2 无越界改动核验——通过

- 整改会话三提交足迹（`git show --name-only`）：`49808c78`（仅新建候选 V0.2 文件）、`320d0d00`（仅 DEV-TASK-139 任务文档）、`1f049d57`（仅 `result/DEV-TASK-139/README.md` + `docs/设计/README.md`）。
- 受保护文件 last-touch（`git log --follow -1`）：V0.1 原文件 `69ac267d`；DEV-REVIEW-144 请求/报告 `ec9f45d9`（改号随迁）；DEV-REVIEW-139-PC 服务实现请求 `69ac267d`；DEV-TASK-140 线文件（V0.8 候选 `32ab3604`；任务文档在整改窗口起点前的 last-touch 为 `2eeb05ee`，其后更新均来自 DEV-TASK-140 会话自身提交）——全部早于整改窗口起点 `49808c78`（23:07），未被整改触碰。
- V0.1↔V0.2 blob diff（`d1dbb93d`→`2a47136a`，17 insertions / 8 deletions）：仅六处差异——头部标题/更新/状态三行、新增 §0 变更摘要、§6 MINOR-2 披露、§11 MINOR-1 改写、§13.2 与 §13.3-3 MINOR-3 标注，另文件末尾一个空行删除（纯空白差异，无内容影响）。无越界内容改动。

### 11.3 状态一致性核验——通过（一处措辞陈旧记为发现）

- DEV-TASK-139 任务文档头部 Design candidate 行指向 V0.2（V0.1 标注为历史）；§8 状态日志整改交付条目含候选 blob `2a47136a151f39e40d49fe429147a691885352e3` + 交付提交 `49808c78`——与实测 blob/提交一致。
- `result/DEV-TASK-139/README.md` V0.2 行 pin（blob/提交/状态）一致；`docs/设计/README.md` V0.2 条目一致（拉取带入的 `286bee1a` 仅改 DEV-TASK-140 行，未触碰本线条目）。
- 发现（如实记录，本复核不代改）：DEV-TASK-139 任务文档头部「Independent review」行仍写「V0.2 修订条件待整改」（整改前措辞；§8 状态日志已记整改交付，以后者为准），宜在下次触碰该文件时随迁改写。

### 11.4 定向复核结论

**NEEDS REVISION（定向）**：MINOR-2 / MINOR-3 闭环；MINOR-1 未闭环——§11「定向独立评审待执行」单句已被 DEV-TASK-140 并发推进超越（V0.8 评审已执行且 NEEDS REVISION、V0.9 文档整改待执行），与拉取后（main `286bee1a`）任务文档当前内容不一致。修法为 §11 单句更新 + blob pin 随迁；该单句修订完成并核验后，MINOR-1 即可闭环，无需扩大复核范围。
