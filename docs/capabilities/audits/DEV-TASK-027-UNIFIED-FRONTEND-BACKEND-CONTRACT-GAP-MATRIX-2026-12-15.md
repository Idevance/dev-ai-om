# DEV-TASK-027 — 前后端契约缺口统一总表（Slice 1–7 整合）

- Task: `DEV-TASK-027`（登记册工作单 `AUD-FE-7C`）
- Status: **COMPLETED (author audit consolidation)** — 整合性文档；不复制替代原始报告；无实施授权
- Date: 2026-12-15
- 固定基线：`Idevance/ai-pm @ 44bd2be64838032f409708d817d80c7959c0ded3`（=远端 master，零漂移）；`Idevance/ai-pm-frontend @ 26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c`（=远端 main，零漂移）
- 输入：Slice 1–6 报告（blob 见登记册 §9）+ Slice 7 报告（[DEV-TASK-027-FRONTEND-CALLSITE-AND-ISSUE-RISK-BLOCKER-COVERAGE-SLICE-7-2026-12-15.md](DEV-TASK-027-FRONTEND-CALLSITE-AND-ISSUE-RISK-BLOCKER-COVERAGE-SLICE-7-2026-12-15.md)）+ DEV-TASK-027 任务文件历史 tranche（§41–§51、2026-12-09/12-14 波次）

## 1. 状态词汇（与任务书一致，不得混写）

- `MATCH`：前后端契约一致（证据级：路由+代表字段比对通过）
- `CONFIRMED`：直接源码证据成立
- `PARTIAL`：部分证据成立（明确列出未覆盖面）
- `NOT_FOUND`：指定扫描范围内没有找到
- `NOT_VERIFIED`：目前不能确认（含一切未执行的 runtime 断言）
- 已解决/仍存在/未验证三分法用于发现条目，不用于域级笼统判定。

## 2. Slice 6 CF-01..CF-10 状态更新（本轮唯一变动点已标注）

| ID | 主题 | Slice 6 状态 | 当前状态（2026-12-15） | 依据 |
|---|---|---|---|---|
| CF-01 | Design unlink 204 vs `{removed:boolean}` 声明 | CONFIRMED DRIFT；调用影响 NOT VERIFIED | **仍存在**（本轮未重扫） | Slice 6 §4.1 |
| CF-02 | Import 领域错误 envelope `{error, detail?}` | CONFIRMED envelope divergence；loss 不成立 | **仍存在**（未重扫） | Slice 6 §4.2 |
| CF-03 | Requirement 旧导出可达性 | CONFIRMED stale export；reachability NOT VERIFIED | **已收口 → CONFIRMED dead export（零调用，reachability=NONE）**；DRIFT 本身仍在（导出未移除） | Slice 7 §3.6 FA-01 |
| CF-04 | Retrieval ValidationCheck.reason nullable vs optional | CONFIRMED type drift | **仍存在**（未重扫） | Slice 4 §6.2 |
| CF-05 | Retrieval Evidence/Traversal 投影不完整 | CONFIRMED projection gap | **仍存在**（未重扫） | Slice 4 §6.2 |
| CF-06 | Run DTO 双份声明（execution.ts / execution-plans.ts） | CONFIRMED duplication | **仍存在**（未重扫） | Slice 6 §4.4 |
| CF-07 | PC approve 注释语义漂移 | CONFIRMED documentation drift | **仍存在**（未重扫） | Slice 6 §4 |
| CF-08 | Task/Run 专用错误形状 | CONFIRMED envelope variants | **仍存在**（未重扫） | Slice 2 §3.2 |
| CF-09 | IRB 前端消费覆盖 | PARTIAL；consumer coverage NOT VERIFIED | **已收口 → CONFIRMED coverage gap**（Risk=PARTIAL 读且失效；Issue/Blocker=NOT_FOUND；无其他聚合路径） | Slice 7 §4.5 FB-01/FB-02 |
| CF-10 | Repository delete `{id}` | MATCH | **MATCH 维持** | Slice 6 §3 |

## 3. 十五域统一状态矩阵

判定基础：Slice 1–6 代表性比对 + Slice 7 调用级/覆盖级收口 + 历史 tranche 结论。"域级结论"是该域前后端契约面的汇总态，不代表该域全字段已验尽。

| # | 业务域 | 后端契约（44bd2be6） | 前端契约（26a0d913） | 域级结论 | 主要开放点 |
|---|---|---|---|---|---|
| 1 | Requirement 生命周期 | 五写路由（create_draft/patch/submit/confirm/reject）+ withdraw/restore/archive + 历史列表（pm_lists）+ 三读模型路由；DTO=pm-application::requirement（requirement.rs:145/156/165）；confirm 走人工决策门+criteria_drift 透出 | requirements.ts 全套新 API + requirement-read.ts 三读模型；三生产页经 requirement-commands 接线；MCP 无本域工具（既定） | **MATCH（新生命周期全链）**；旧符号=死导出；mock 层停旧契约 | FA-01（P3 死导出清理）、FA-02（P3 mock 补齐）；DTO 全字段逐项展开未做（Slice 5 即为代表性比对） |
| 2 | Design / ADR | pm_designs.rs（unlink 204 等） | designs.ts（submitAdrRevision 等；blockers_implementation=覆盖布尔，非 IRB） | **PARTIAL**：代表路由 MATCH；CF-01 unlink 类型/wire 漂移仍在 | CF-01 消费点追踪 |
| 3 | Acceptance | acceptance-criteria CRUD + verdict 路由（pm_requirements.rs:572–583）；criteria_drift_since | acceptance.ts + review.ts（ReviewFinding/CriterionVerdict/ReviewApproval） | **PARTIAL**：代表路由 MATCH；聚合子结构未逐字段展开 | 全字段配对未做 |
| 4 | Task / TaskPlan | pm_tasks.rs / pm_plans.rs；TaskPlan 审批事务、部分物化、冻结基线替代等（§44/§45/2026-12-14 tranche） | tasks.ts / task-plans.ts（issues: string[] 字段属计划域，非 IRB） | **PARTIAL**：既有发现（基线门绕过、依赖边遗漏、审批事务边界）维持 | 历史发现须走发现生命周期（登记册 §6）；本轮未重扫 |
| 5 | Import | pm_imports.rs（领域错误 envelope `{error, detail?}`） | imports.ts | **PARTIAL**：请求字段 MATCH；错误 envelope 漂移 | CF-02 UI catch 路径展示确认 |
| 6 | Repository | pm_repositories.rs / task_repositories.rs；delete 返回 `{id}` | repositories.ts | **MATCH+PARTIAL 混合**：CF-10 delete MATCH；错误扩展字段未全配对 | 错误字段面 |
| 7 | Issue / Risk / Blocker | 11 项能力（3 对象×create/list+5 迁移）；三套状态机（open→resolved/cancelled；identified→mitigating→closed；open→cleared）；ID 级写=归属→可见性→人工决策门；work_item 注册+Timeline；MCP 零工具（批次 C2 未实现） | 仅 fetchProjectRisks 只读（collaboration.ts:241）；两生产页按 `status==="open"` 过滤；无 Issue/Blocker 任何载体 | **CONFIRMED 失配**：Risk 读链存在但恒空（FB-01 P2）；Issue/Blocker 零覆盖（FB-02 P2）；间接只读=work-item 详情 | FB-01 修词（需授权）；FB-02 属产品决策+建设项；IRBA-01 已在当前基线静态关闭（见 §5 校准） |
| 8 | Run | pm_runs.rs（授权/commands/continuation/commits）+ §49 succeeded 终态唯一写点 worker.rs:252 等既有结论 | execution.ts / execution-plans.ts 双声明；SSE connectAuditStream 零消费（前端归一审计既录） | **PARTIAL**：路由 MATCH（Slice 4）；CF-06 重复声明仍在 | CF-06 收敛；§49 F-1..3 走发现生命周期 |
| 9 | KB | kb.* 域 + DocProc/worker（§46 DP-LC-01..03 P2 CONFIRMED）+ Slice 1/2 DDL↔Rust（KB 7+2 表） | knowledge.ts + 文档/记忆界面（§46：KB ingest 零生产调用方） | **PARTIAL**：读面 MATCH（Slice 4）；生命周期缺口维持 §46 结论 | DP-LC-01..03 未授权修复；SR-03..06 P3 维持 |
| 10 | PC | pc.* 18 表（§51 IR-A 校准）；Team-wide 门已并入 44bd2be6（PR#55） | pm_cognition 相关前端（cognition.ts 等）；PC approve 注释漂移 | **PARTIAL**：对象/提案读面 MATCH（Slice 4）；SR-01 enforcement 缺位（§51 已 narrow P2→P3） | SR-01/02 P3 联合设计约束（Owner 已裁决）；CF-07 文档修正 |
| 11 | ProjC | projc.* 18 表（§51 IR-A：非 19）；无 FK 的 CHECK/触发器体系；immutability-guard 不对称（历史记录） | cognition.ts ProjC 面 | **PARTIAL**：读面 MATCH（Slice 4）；schema 域由 §51 管辖 | AUD-SCHEMA-ALL 其余域未开 |
| 12 | Cognition（跨域） | 统一检索/装配设计 + 实现基线（2026-12-09）；Team-wide 基线并入 | cognition.ts 代表性读写 | **PARTIAL**：代表 DTO MATCH（Slice 4 §5） | 跨域引用解析部分实现（基线记录） |
| 13 | Retrieval | retrieval.rs；authority/version/aware 装配；vector 门控 | retrieval 前端类型（ValidationCheck.reason 等） | **PARTIAL**：请求 MATCH；CF-04 nullable 漂移 + CF-05 投影缺口 | CF-04/05 统一 DTO 语义（P2 建议） |
| 14 | MCP | crates/pm-mcp 26 工具（server.rs blob 71763a8e）；无 Requirement 生命周期工具、无 WorkPackage 变更工具、**无 IRB 工具**（本轮确证）；SECURITY-05 通道门已并入 | 前端不直连 MCP（零 SEM/MCP 直连，前端归一审计边界 PASS） | **MATCH（边界）/ PARTIAL（工具面）** | Agent 自主管理通道=批次 C2 待实现（issue_risk.rs 头注既定） |
| 15 | SDK / Frontend contracts | 后端无 OpenAPI 产物（有界搜索）；@digua/contracts=错误/权限词表 | features DTO 全部手写镜像；packages/http 统一错误解析（error-body 变体风险 §3 Slice 3 §5.5） | **CONFIRMED 架构态**：无生成 SDK，手维护镜像=契约漂移面 | OpenAPI/代码生成决策未做（Owner 层）；§5.5 error-normalization 消费面未证 |

## 4. 开放发现总表（含 Slice 7 新增；字段按任务书 §五要求）

状态取值：`仍存在` / `已解决（当前基线静态）` / `NOT_VERIFIED 面`。所有条目 runtime NOT VERIFIED（未执行）。

| Finding ID | 域 | 后端契约 | 前端契约 | 差异 | 证据（路径:行号，blob） | 固定 commit | 生产调用链 | 运行时影响 | 状态 | 后续建议 |
|---|---|---|---|---|---|---|---|---|---|---|
| FB-01 | IRB/Risk | 初始态 identified；词表 identified/mitigating/closed（app issue_risk.rs:313–315） | `status === "open"` 过滤 | 谓词-词表不相交→恒空 | CollaborationOverviewView.vue:134（blob 623faac8）；RecoveryView.vue:70,93（f6b4b019）；collaboration.ts:241（88867359）；RiskRow.status:string 无枚举 | 双仓固定 pin | 屏A Overview + RecoveryView 两页（均路由挂载） | **确定性静态推断**：真后端下风险段/升级卡/决策计数恒零，页面不报错 | CONFIRMED（runtime NOT VERIFIED） | P2；修词表或后端加 open 别名语义——须 Owner 处置后另立工作单 |
| FB-02 | IRB | 11 项能力齐备（issue_risk.rs:44–74） | Issue/Blocker 零 API/页面/操作；Risk 无写 | 覆盖缺口 | Slice 7 §4.2/§4.4 全通道扫描；pm-mcp tools.rs 零命中 | 双仓固定 pin | 无（用户不可达） | IRB 域对终端用户不可用 | CONFIRMED | P2；是否暴露=产品决策（CF-09 建议沿用） |
| FA-01 | Requirement | /approve 路由不存在；POST /revisions 契约=顶层 markdown | pm.ts:92/100 旧形状导出 | 死导出+退役路由指向 | pm.ts a73ca572:92–105；全仓零引用扫描（Slice 7 §3.2）；requirements.ts:6 退役注记 | 双仓固定 pin | 无（DEFINITION_ONLY） | 当前无影响；误接线即 404/4xx | CONFIRMED（CF-03 收口） | P3；移除/隔离旧导出须授权 |
| FA-02 | Requirement/mock | 新契约五端点+withdraw 等 | mock 仅注册旧 POST /revisions（content.markdown）+/approve+GET | mock 停旧契约，缺 5+ 端点 | fixtures.ts c797fb91:1308/1324/1922；build/mock-plugin.ts 未命中→代理 | 双仓固定 pin | 仅 VITE_USE_MOCK=1 dev 模式 | mock 模式下新生命周期新建即 400，提交/确认无处理器 | CONFIRMED（mock-only） | P3；dev 层补齐须授权 |
| FB-03 | IRB/feeds | TARGET_TYPES 六类，feed 行透传 | FeedTargetType 三类；WorkItemDetail.item 六类 | 同文件口径不一+后端收窄 | feeds.ts bb5af7ef:11/111；work_item.rs:39；feeds.rs:71/338 | 双仓固定 pin | work-item 详情可达；feed 列表无入口 | IRB 活动行落在窄类型外（类型层） | CONFIRMED | P3 |
| FB-04 | IRB/command-center | risk_summary=派生信号（failed runs/blocked tasks），零 delivery.risk 引用 | RiskItem/RiskSummary 契约 MATCH 派生块 | 同名不同物（防混淆） | command_center/risk.rs（176 行）；command-center.ts 0674fdbb:161–176 | 双仓固定 pin | 总控台页 | 无（命名混淆风险） | CONFIRMED（记录项） | 矩阵消费方勿混引 |
| FB-05 | IRB/mock | 8 路由 | mock 零注册；fetchProjectRisks 无独立 .catch | mock 层缺位+错误处理不对称 | fixtures.ts（零 IRB 注册）；CollaborationOverviewView.vue:116–122；RecoveryView.vue:66 | 双仓固定 pin | VITE_USE_MOCK=1 两协作屏 | mock 模式整页错误态 | CONFIRMED（mock-only） | P3；随 FA-02 一并补齐 |
| CF-01/02/04/05/06/07/08 | 各域 | 见 §2 | 见 §2 | 见 §2 | Slice 2/4/5/6 原报告（blob 见登记册 §9） | 双仓固定 pin | 各域报告注记 | 多数 NOT VERIFIED | **仍存在**（本轮未重扫） | 按 Slice 6 §5 分级处理 |
| SR-01..SR-06 / IR-A / IR-B / IR-C | KB/PC/ProjC | §51 独立审查定稿 | — | schema/Rust 面 | §51 result（e71f4747）+ 深度审计（12f9f849，含 E-1..E-4 errata） | 44bd2be6 | — | NOT VERIFIED | Owner 已裁决（P3/联合设计约束；no fix） | AUD-SCHEMA-ALL 剩余域 |
| DP-LC-01..03 | KB/DocProc | 丢事件不可自愈/取消后矛盾事件/无 fencing | — | 生命周期 | §46 report+review（独立审查 CONFIRMED 各 P2） | 44bd2be6 | — | NOT VERIFIED | 仍存在（未授权修复） | Owner 处置 |
| DELG-01..05 | Artifact 委托 | 台账/撤销双侧缺失等 | — | 跨服务 | §50 report+review+Owner 处置（P2×2/P3×3 accepted） | 44bd2be6 + c83aa1c9 | — | NOT VERIFIED | 仍存在（未授权修复） | Owner 处置 |
| §49 F-1..3 | Run/Delivery | succeeded 唯一写点/无成功信号/lease 缺失 | — | 终态一致性 | §49 review（作者发现全证实 P2） | 44bd2be6 | — | NOT VERIFIED | 仍存在 | Owner 处置 |

## 5. 历史校准保留（不得被后续报告回退）

1. **IRBA-01（2026-12-09 曾报 IRB ID 级写缺可见性门）**：在当前固定基线已由 `require_entity_write_context`（issue_risk.rs:91）+ `security_r4_regression.rs` 测试源覆盖（测试未运行）。**状态=已解决（当前基线静态）**；runtime PASS 不声明。后续报告不得以旧 pin 结论重开此疑点而不做基线重验。
2. **§51 IR-A**：ProjC 表数 18（非深度审计初稿的 19），与 cognition/project-cognition.md 一致；IR-B 清点误判 kb_pc_analysis 写入者；IR-C 0007 记法 5/8 类型不可起草。
3. **SR-01/SR-02**：§51 独立审查由 P2 **narrowed 至 P3**（后果链被未接线面关闭），Owner 已接受为联合设计约束。
4. **Slice 3 §5.1**：被 FA-01 细化（零调用证明），但"旧导出仍在"这一 DRIFT 事实未消除，直至移除前持续成立。
5. **Team-wide 门**：KB/PC/ProjC 确认/发布门已在 44bd2be6 并入（PR#55）；KB 文档/记忆**存储**仍 project-bound（Team-owned storage 迁移未做，不得描述为可用）。

## 6. 已解决 / 仍存在 / 未验证 归纳

- **本轮收口（证据升级）**：CF-03（死导出实锤）、CF-09（覆盖缺口实锤）。两者均由 NOT VERIFIED → CONFIRMED，未产生修复。
- **仍存在（未重扫，维持原状）**：CF-01/02/04/05/06/07/08；DP-LC、DELG、§49、SR 域各开放发现。
- **未验证（持续开放）**：一切 runtime/时序断言；DTO 全字段展开（Req/Acceptance/Task/Run/Interaction/Retrieval 剩余面）；AUD-SCHEMA-ALL 其余域；REV-HIST §15–§40 独立审查批次；§42 登记对账。

## 7. 边界与纪律声明

本总表是整合视图，不替代 Slice 1–7 原报告；域级 MATCH/PARTIAL 代表性判定不等于全字段验收。全部内容为静态源码证据，无测试/构建/运行时执行。不授权任何修复、清理、能力建设或基线变更；DEV-TASK-027 维持 **In Progress / Authorized**（pinned read-only audit + dev-ai-om 文档写入）。发现生命周期按登记册 §6 执行。
