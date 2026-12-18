# DEV-TASK-027 — Run / KB / PC / ProjC / Cognition / Retrieval 前后端契约对照（Slice 4）

- 日期：2026-12-15
- 状态：**PARTIAL — 已完成指定领域的静态路由与代表性字段对照；不是完整 REST/SDK 验收**
- 授权：沿用 DEV-TASK-027 现有授权；实施仓库只读，仅允许在 `dev-ai-om` 写审计文档与进度登记。

## 1. 固定基线

| 仓库 | 固定 ref | commit |
|---|---|---|
| `Idevance/ai-pm` | 固定审计 pin | `44bd2be64838032f409708d817d80c7959c0ded3` |
| `Idevance/ai-pm-frontend` | `main` | `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c` |

前端 `main` 在本轮复核仍指向 `26a0d913`；后端仍使用 DEV-TASK-027 已冻结的 AI-PM pin，不追随远端更新。

## 2. 方法与边界

静态读取前端 API 类型/调用函数、后端路由/handler、应用层序列化结构及检索契约；比较 HTTP method/path、query/body、响应包装、字段名、空值和枚举。

未运行 build、typecheck、tests、CI、HTTP、服务、数据库或 runtime。没有检查所有页面调用点、所有业务接口或真实部署的前后端组合。本报告的 PASS 仅代表本次检查到的源码面相符。

## 3. Run 执行面

### 3.1 路由核验

| 前端调用 | 后端固定 pin | 结果 |
|---|---|---|
| `GET /v1/pm/task-runs` | `pm_runs::router` 注册 GET；列表使用统一 paging response | **MATCH** |
| `GET /v1/pm/task-runs/{run_id}` | `pm_runs::router` 注册 GET；返回 `TaskRunDetail + repositories` | **MATCH** |
| `GET /v1/pm/task-runs/{run_id}/events` | `pm_runs::router` 注册 GET；返回分页 `items/total/page/size` | **MATCH** |
| `GET /v1/pm/projects/{project_id}/waiting` | `pm_execution::router` 注册 GET；返回 `HumanAttentionQueue` | **MATCH** |
| `POST /v1/pm/interactions/{interaction_id}/responses` | `pm_interactions::router` 注册 POST；body 为 `response_payload/idempotency_key` | **MATCH**（请求面） |
| `GET /v1/pm/projects/{project_id}/execution-overview` | `pm_execution::router` 注册 GET；返回 `ExecutionOverview` | **MATCH** |
| `GET /v1/pm/projects/{project_id}/run-events` | `pm_execution::router` 注册 GET；返回 `{items}` | **MATCH** |
| `GET /v1/pm/projects/{project_id}/agents` | `pm_execution::router` 注册 GET；返回 `{items}` | **MATCH** |
| `GET /v1/pm/tasks/{task_id}/collaboration` | `pm_execution::router` 注册 GET；返回协作图对象 | **MATCH** |
| `GET /v1/pm/task-runs/{run_id}/execution-authorization` | `pm_execution::router` 注册 GET；返回 `{items}` | **MATCH** |
| `POST/DELETE /v1/pm/task-runs/{run_id}/execution-authorization` | `pm_runs::router` 注册 POST 授权 / DELETE 撤销 | **MATCH**（写操作） |
| `GET /v1/pm/task-runs/{run_id}/commands`、`/continuation`、`/commits` | `pm_execution::router` 分别注册 GET，均返回 `{items}` | **MATCH** |

**纠正前一轮初步疑点：**执行授权台账 GET 并未缺失。它由 `pm_execution.rs` 提供；`pm_runs.rs` 同路径的 POST/DELETE 是授权写操作。两个 Router 在 `routes.rs` 中均被 merge，不能仅凭 `pm_runs.rs` 的局部路由表判断 GET 不存在。

### 3.2 Run DTO / 分页

- 前端 `execution-plans.ts` 的 `TaskRun`、`TaskRunDetail`、`RunRepository`、`RunEvent`、`WaitingItem`、`InteractionItem`、`PendingApprovalItem`、`ExecutionOverview`、`RunAuthorization` 等字段，与本次核对的应用层结构和 handler 包装基本吻合。
- `ExecutionOverview.waiting_by_reason` 使用 `Array<[string, number]>`；后端 Rust tuple 序列化为 JSON array，类型方向一致。计数使用整数，成功率和平均耗时可为 null，前端也声明为 nullable。
- Run 列表前端将 `{items,total,page,size}` 收窄为 `{items,total}`，忽略分页回执中的 page/size；这是前端归一化，不是响应字段冲突。
- 同一前端仓库另有 `src/api/execution.ts` 再次定义 `TaskRun/TaskRunDetail/listTaskRuns/getTaskRun`，与 `execution-plans.ts` 重复维护。两个列表类型并不完全相同（例如 execution-plans 的列表行声明 `review_verdict`，execution.ts 的列表行没有）。目前没有据此认定运行时不兼容；这是 DTO 单一来源缺失与维护漂移风险。

### 3.3 Interaction response

前端 POST body 的两个字段与后端 `SubmitInteractionResponseRequest` 一致。后端将应用层输出结构直接 Serde 序列化返回；本 slice 未继续展开该输出结构的每个字段，因此前端 `SubmitInteractionResponseResult` 的响应字段级结论为 **PARTIAL**，不把请求匹配扩大为响应全量 PASS。

## 4. KB 文档、PC / ProjC 对象与提案

### 4.1 KB 文档读面

| 字段/行为 | 前端 | 后端 | 结果 |
|---|---|---|---|
| 列表包装 | `{items: KbDocumentRow[]}` | `list_kb_documents` 返回 `{items}` | **MATCH** |
| 行字段 | document_id/doc_key/doc_type/revision_no/status/content_hash/published_at/confirmed_by/updated_at | `KbDocumentRow` 同名字段 | **MATCH** |
| 空文档状态 | `KbDocStatus` 包含 `empty` | 无最新修订时后端显式回落 `status="empty"`、revision_no=0、content_hash="" | **MATCH** |
| 详情包装 | `{document,content,revisions}` | `get_kb_document` 返回同样三个成员 | **MATCH** |
| 修订行 | revision_id/revision_no/status/content_hash/confirmed_by/published_at/created_at | `KbRevisionRow` 同名字段 | **MATCH** |
| 确认发布 | POST confirm + `project_id` query | 后端注册同路径 POST，项目可见性后调用真人确认命令 | **MATCH**（请求路由/范围） |

### 4.2 PC / ProjC 对象读面

- PC 与 ProjC 列表都返回 `{items}`；字段 `object_id/object_type/object_key/display_name/lifecycle_status/revision_no/change_summary/excerpt/updated_at` 与前端 `PcObjectRow` 对应。
- PC 与 ProjC 详情共用 `pc_object_json` 投影：`object_id/object_type/object_key/name/lifecycle_status/latest_revision`；修订子对象包括 `revision_no/summary/content/analysis_mode/versioned`。前端 `PcObjectDetail` 与 `PcRevisionDetail` 的核心字段吻合。
- 后端在对象详情中额外附加 `analysis_sources`；前端类型已声明该字段。列表的 `display_name` 与详情的 `name` 是两个不同投影字段，前后端一致，并非字段命名错误。

结论：对象列表/详情代表性字段 **PASS**。

### 4.3 PC / ProjC 提案

- PC 提案列表的 `proposal_id/title/status/risk_level/confidence/origin_kind/expected_version_no/member_count/submitted_at/created_at` 与后端列表映射同名；包装均为 `{items}`。
- PC 提案详情的主要头字段、members、approvals、content_hash、published_version_no 均有后端对应；后端还附加 `approval_ref/source_ref/created_by/published_version_ref` 等字段。前端未声明所有 additive 字段，属于**前端投影不完整**，不是服务器缺字段。
- PC 与 ProjC 决策 body 的 `action/note?/expected_version_no` 与后端 DecisionBody 一致；后端将 `expected_version_no` 定义成可缺省的 Option，但 handler 明确拒绝缺失值，前端要求必填，语义正确。
- ProjC 决策 URL 与后端路由一致；PC P5 和 ProjC P5 均在服务端执行真人交互门。

**确认的语义文档漂移：**前端 `decidePcProposal` 注释仍写 `approve=批准并发布`；固定后端 PC P5 明确是先记录 approved/rejected 决定，正式版本由报告 close 批量发布。相邻的 ProjC helper 注释已正确写成暂记决定、报告 close 时发布。此差异目前是前端注释/产品语义文案漂移，不是已证明的 URL 或请求体不兼容。

## 5. 认知（Cognition）

前端 `CognitionRun`、`CognitionItem`、`ProjectKnowledge` 与后端应用层 `CognitionRunRow`、`CognitionItemRow`、`KnowledgeRow` 的字段名称和 nullable 字段逐项对应：
- Run：id/scope/item_count/confirmed_count/status/created_at。
- Item：id/domain/content/evidence/confidence/has_conflict/state/decided_by/decided_at/decision_note。
- Project Knowledge：id/domain/content/version/source_item_id/confirmed_by/confirmed_at。

`startCognitionRun` 的响应 `run_id/status/item_count` 与 handler 返回一致；逐项决策的 action 词表 `confirm/reject/defer/investigate` 与后端分支一致，content/note 可选，响应 `id/state/knowledge_id` 与 handler 输出一致。已确认知识列表 `{items}` 也与后端相符。

结论：当前 Cognition 读写面代表性 DTO **PASS**。注意前端 domain/state 类型属于产品层受限联合类型，后端行结构用 String；本 slice 未穷举数据库 CHECK/所有历史行值，故不宣称枚举全集已验证。

## 6. 统一检索（Retrieval）

### 6.1 请求

前端 POST `/v1/retrieval/query`，body `{query}`，query string `project_id`；后端只注册这一 REST 入口，要求 project_id、项目可见性和非空 query。请求路由/字段 **MATCH**。

### 6.2 响应差异

前端声明的 `RetrievalQueryResponse` 能覆盖顶层 `plan_source/degraded/degradation_reason/validation/evidence` 与证据包主要结构，但对后端实际序列化类型有以下差异：

1. **ValidationCheck.reason nullability：DRIFT（窄字段）**。前端声明 `reason?: string`；后端 `Option<String>` 没有 `skip_serializing_if`，Serde 默认会输出 `reason: null`。前端类型允许省略但不允许 null，静态类型不能准确表达 wire 值。
2. **RetrievalEvidence 是不完整投影：PARTIAL**。前端有 evidence_id/source_domain/source_id/revision_id/authority_status/title/content_excerpt/locator/freshness/truncated；后端还序列化 `project_id`、`relevance_score`、`retrieval_channel`、`via_channels`、`relationship_path`、`speculative`。这些字段被前端类型遗漏，若页面不消费则不会自动导致 JSON 解析失败，但前端无法安全访问它们。
3. **TraversalResult 是不完整投影：PARTIAL**。前端只声明 edges/gaps；后端还返回 `nodes/truncated/truncation_reason`。同样属于消费面不完整。
4. `source_domain` 枚举前端 `PC | KB | REQUIREMENT` 与后端 KnowledgeDomain 的 serde wire 名称一致；`traversal_direction` 的 forward/reverse 也与后端序列化枚举一致。
5. 后端 `authority_status` 是五值词表，前端用宽泛 `string`；不会缩窄合法响应，但放弃了编译期约束。

结论：顶层与主要结构 **PARTIAL**；reason 的 nullable 声明是确定的字段级漂移，其余主要是前端字段覆盖不足/类型过宽。

## 7. 汇总矩阵

| 领域 | 路由 / 请求 | 响应字段 | 总体结论 |
|---|---|---|---|
| Run 查询 / 执行监控 | MATCH | 代表性字段匹配；存在重复 DTO 定义 | **PARTIAL** |
| Run 授权 / commands / continuation / commits | MATCH（GET 查询与 POST/DELETE 写入分属两个 Router） | items 包装匹配 | **PASS** |
| Interaction response | 请求 MATCH | 输出结构未逐字段展开 | **PARTIAL** |
| KB 文档 | MATCH | 行、详情、empty 状态均匹配 | **PASS** |
| PC / ProjC 对象 | MATCH | 列表与详情核心字段匹配 | **PASS** |
| PC / ProjC 提案 | MATCH | 详情存在未声明 additive 字段；PC approve 注释语义漂移 | **PARTIAL** |
| Cognition | MATCH | 当前代表性读写 DTO 匹配 | **PASS** |
| Retrieval | MATCH | reason nullability 漂移，证据/遍历字段投影不完整 | **PARTIAL** |

## 8. 证据定位（固定 blob SHA + 行号）

### Frontend（commit `26a0d913`）
- `src/api/execution-plans.ts` — `70b547a13ca5388b7e71433798269f84e99288d5`：Run/Queue DTO L59–205；调用 L303–423。
- `src/api/execution.ts` — `2b26748631ccf23ff32169c01cab10fc5e5003d6`：重复 Run DTO L13–85。
- `src/api/knowledge.ts` — `a4183ab2b8923e90da39ff9329878cb4350e30d8`：KB L14–74；PC/ProjC 对象 L78–152；Retrieval L155–203；PC proposal L207–318；ProjC decision L326–345；PC decision 注释约 L292–318。
- `src/api/cognition.ts` — `7be5aae6dd492184e3cf2287966845d15c26f768`：类型 L10–65；调用 L69–99。

### AI-PM（commit `44bd2be6`）
- `apps/pm-api/src/pm_runs.rs` — `351468f869b745f0fc45e71699e07357eb16e1f6`：Run 列表/详情/events 路由 L36–50；授权 POST/DELETE handler L141–230。
- `apps/pm-api/src/pm_execution.rs` — `107152b3d249f06875881165867e7a67ce7718e5`：读路由 L22–47；Queue/Overview/events/agents/collaboration/授权台账/commands/continuation/commits handlers L65–190。
- `apps/pm-api/src/pm_interactions.rs` — `0d4e7ac2b405b45e01f83997b822398db9bdf312`：请求结构与 POST handler L23–75。
- `crates/pm-application/src/execution_read.rs` — `a929d605e872b042646d4f9333603431a80b984e`：Queue rows L36–80；ExecutionOverview L156–175；RunAuthorizationRow L339–374；RunCommitRow L452–480。
- `apps/pm-api/src/kb_memory_api.rs` — `484bc0ec4ab3f0da2a6154ca53a56c4f26b14025`：KB routes L42–60；文档列表/详情 L231–263。
- `crates/pm-application/src/kb_service/document.rs` — `84ede9d19c370699dc0e0dce7c4e6577cf1468a7`：KbDocumentRow/list_documents L389–445；KbRevisionRow/detail L446–510。
- `apps/pm-api/src/knowledge_services.rs` — `370c77fd10f167a002f44f8929c87960e8282778`：PC P4/P5 L551–653；ProjC P5 L654–699；对象详情/列表/提案列表 L758–914。
- `apps/pm-api/src/pm_cognition.rs` — `9ff6713caeaf1d019c727b305644f6e3293efaf7`：overview L52–83；start_run L237–268；DecisionBody/decide_item L271–315。
- `crates/pm-application/src/repo/cognition.rs` — `fc48f19d5ce9e1566b766292f56e0090fbe54f73`：Run/Item/Knowledge row structs L20–69。
- `apps/pm-api/src/retrieval.rs` — `e3b92a449e12161ce23332751f44ca6260190ab6`：request DTO/handler L37–93。
- `crates/pm-application/src/retrieval/mod.rs` — `ec7ae211a8071e09723dfdabf3a2699d42dcc2dd`：RetrievalResponse L33–48。
- `crates/kb-pc-contracts/src/retrieval.rs` — `8c7b00b993b0b4631894f3a355eeca98a2d4a872`：ValidationCheck L194–205；TraversalResult L530–539；RetrievalEvidence L541–572；EvidenceBundle/BudgetReport L574–594；KnowledgeDomain L449–463。

## 9. 结论与后续边界

本 slice 已消除一个误判：Run 授权台账 GET 确实存在，位于 `pm_execution.rs`，不是缺失路由。

本轮确认的契约维护项：
- Retrieval `ValidationCheck.reason` 的 nullable 类型声明与 Serde wire 行为不一致。
- Retrieval 前端 DTO 未声明后端现有的 evidence / traversal additive 字段。
- PC 提案 approve 注释把暂记决定误写成即时发布；ProjC 注释已体现正确语义。
- Run DTO 在 `execution.ts` 与 `execution-plans.ts` 重复定义，存在逐渐分叉风险。
- Interaction response 输出结构、PC proposal member 子结构以及未审 API 的全字段映射仍需继续核验。

DEV-TASK-027 保持 **In Progress / Authorized**；REST/SDK acceptance 继续 open。本报告不构成修复授权。无实施仓库改动，无测试/build/CI/服务/HTTP/数据库/runtime 执行。
