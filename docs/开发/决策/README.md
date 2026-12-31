# Development Decisions

记录 AI-PM 自身开发过程中的执行与管理决策，例如计划排序、任务拆分、资源分配、风险响应和工作流调整。

凡涉及正式产品语义、领域模型、系统架构或跨仓库行为的决策，统一由 `Idevance/dev-ai-om` 治理并记录。本目录可记录 Owner 决策及其执行影响；实现仓库中的旧决策文档按 [Documentation Authority and Migration Policy](../../治理/文档-权威-与-迁移-策略.md) 逐项审阅迁移，不再形成并行权威。

## Owner-confirmed working directions (formal approval pending)

- [Idevance Five Parallel Development Tracks Architecture V1](Idevance-五-并行-开发-轨道-架构-V1.md) — 五条并行主线（KB、PC、ProjC、SEM + Runner、Requirement）；KB/PC/ProjC 目标独立仓库与进程；渐进迁移，不以全面审计作为开发前置条件。
- [Idevance Five Parallel Development Tracks Startup Plan V1](Idevance-五-并行-开发-轨道-启动-计划-V1.md) — 为五条主线定义首个垂直切片、交付闭环、验收边界和独立实施授权要求。

- [DEV-DECISION-001 — Conversation as a Source of Governed Work](DEV-决策-001-对话-至-工作-智能.md) — Conversation 是工作上下文来源，不是 Task；AI-PM 应识别带来源的类型化候选对象。
- [DEV-DECISION-002 — Repository Reuse, Task Worktree Isolation and Authorized Cleanup](DEV-决策-002-仓库-工作区-生命周期.md) — 复用 Repository Clone、Task 独立 Worktree；AI-PM 授权回收，Runner 执行并验证。
- [DEV-DECISION-003 — Requirement, WorkPackage and Milestone Model](DEV-决策-003-需求-工作项-里程碑-模型.md) — Owner-confirmed AI-native work model; distinguishes WorkPackage from WorkObjectEntry. §17 confirms Domain Model V1.0; §23 explicitly confirms exactly one current active-human Accountable Owner from Requirement/WorkPackage creation; §24 confirms immutable outcome history and explicit WorkPackage Reopen semantics; §25 adopts broad active-project-member authorization for Owner changes without a dedicated grant or approval; §30 requires at least one required Outcome Criterion per immutable WorkPackage Revision; §31 separately requires at least one required criterion per formal Milestone Acceptance Revision, preventing vacuous success in both domains.
- [DEV-DECISION-004 — External Harness and Human Specialist Execution Boundary](DEV-决策-004-外部-执行框架-人工-专家-执行.md) — Idevance 不拥有执行 Agent；普通编码不注册/选择 Harness；专业创作能力使用非强制白名单，缺失时转人工 Task；Runner 仅检查并警告。
- [DEV-DECISION-PACKAGE-007 — WS-0 Cross-Repository Cleanup Owner Resolutions](DEV-决策-包-007-ws0-负责人-解析.md) — Owner approved OR-01…OR-09 on 2026-12-12; cross-repository contract-owner ratification, independent security review and implementation authorization remain separate gates.
- [DEV-DECISION-005 — CallerScope / TrustedHuman-ExplicitGrant Authorization Boundary Freeze](DEV-决策-005-调用方范围-授权-冻结.md) — Owner 于 2026-12-10 冻结现有 CallerScope 授权设计：不增加 Bot 用户类型、调用通道由服务端权威判定、机器凭据不继承人类交互权限、Handler/Service 分层授权边界；DEV-TASK-051 按此修复存量通道盲判接口。

- [DEV-DECISION-008 — Multi-Task Parallel Execution on a Computer](DEV-决策-008-多-任务-并行-执行.md) — 同一 Computer 支持多个独立 Task/Run 并行，使用独立 Workspace/Worktree/Session/process containment，并由资源感知与原子预留控制准入；仅批准设计/文档对齐，不授权实现。
- [DEV-DECISION-009 — Requirement 澄清条目与修订内容结构](DEV-决策-009-需求-澄清-条目-与-修订-内容-结构.md) — Owner 于 2026-12-18 采用 DEV-TASK-071 候选稿六项决策的建议选项：澄清条目放在 Requirement 修订之内、收敛条件由系统机械检查、例子须经用户确认、条目标识跨修订稳定、Markdown + Git 权威加类型化投影、候选稿作为 DEV-TASK-011 的先行输入；仅确认设计方向，不授权实现。

- [DEV-DECISION-010 — 标准级追溯设计决策与 WorkPackage 实现迁移模式](DEV-决策-010-标准级追溯-与-实现-迁移-模式.md) — Owner 于 2026-12-18 采用 DEV-TASK-072 七项决策的建议选项（类型化指向记录、编号跨修订稳定、无上游/支撑性登记、TR 检查挂既有动作、查表只出清单不改写状态、以 071 为前提），并裁决 WorkPackage 配套 schema 在 ai-pm 直建目标形态、不实施 DEV-计划-002 §6 的 M0–M6 渐进迁移；同会话批准 DEV-TASK-074 至 077 实现。
- [DEV-DECISION-011 — 缺陷分流设计决策](DEV-决策-011-缺陷分流-设计-决策.md) — Owner 于 2026-12-18 采用 DEV-TASK-073 六项决策的建议选项（既有对象加类型化缺陷引用、机械组装+规划会话判定、任务书缺陷单列、意图对照由人确认、对照证据后关闭、以 071/072 为前提）；独立评审进行中，发现影响决策时按先例提交新决策请求。
- [DEV-DECISION-012 — 071 修订：规则的验收覆盖（072 候选稿 U-1）](DEV-决策-012-071修订-规则-验收-覆盖.md) — **Owner 委托裁决**（2026-12-19 答复“请你决策”），由项目控制会话在受托权限内作出：071 §6 增 C9（每条规则被验收标准覆盖，或标注“不单独验收”并指向依据）；覆盖含 `AC`→`EX`→`R`；不追溯；072 §6 闭包与 073 C1 取交付方使用同一覆盖关系。不是 Owner 的逐条裁决，Owner 可推翻；不授权实现，合并须 Owner 明确批准。
- [DEV-DECISION-013 — 071 修订：“不单独验收”依据种类扩至 R/AC（U1R-05 处置）](DEV-决策-013-071修订-不单独验收-依据种类.md) — **Owner 直接裁决**（2026-12-19 对项目控制会话推荐答复“好，按照你的推进执行”）：依据种类 NG/Q/D + R + AC；R 依据要求所引规则自身满足 C9 覆盖（防互相豁免环）；AC 依据要求存在；不扩 EX（与覆盖定义冗余）。实现见 DEV-TASK-085，合并须 Owner 批准。
- [DEV-DECISION-014 — 1.0 alpha 阶段 A：设计/方案确认与 OD 裁决（082/083/084）](DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) — **Owner 裁决**（2026-12-19 对裁决包答复“授权”；口径与并行入档记录 `3120e4be` 对齐）：三项设计/方案确认；OD-02 授权定性、OD-03 签发限 Team Owner + 租户 Owner 兜底撤销、OD-07 个人 `cpk_` 保留并冻结、其余 8 项 OD 工程默认；部署 §14.3 #1/#2/#5/#11 按建议。**增量 2 均未授权**（D14-12）；「授权」是否含增量启动授权已作为两读分歧向 Owner 提出（§2）。

- [DEV-DECISION-015 — DomainObject 权威归属与 PC/ProjC 跨域引用裁决](DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) — **Owner 裁决**（2026-12-23 对控制会话审计讨论答复「确认」）：DomainObject 单一概念、唯一权威 = ProjC（D15-1）；PC 分类体系移除 `domain_object`、业务语言概念改用 `business_concept`（D15-2）；产品级服务/组件依赖三层权威（协议注册表 / ProjC / PC，D15-3）；认知内容禁环境绝对 URL（D15-4）；DomainObject 存储格式倾向 Markdown+内嵌 YAML、随 ProjC 服务设计冻结（D15-5）；D15-6 初版 TB 提名同日撤销（Owner 澄清为举例）。§5 记录需求**共享能力目录**：D15-7「先查目录再实现」成为强制规则（登记 TB-016；目录落地前按其过渡执行依据）；D15-8 落位方向确认——目录内容归 PC、只做索引，读取走既有 `/mcp` 知识引用与 Domain Context，设计输入候选 V0.1 已形成（DRAFT，未经评审）。不授权实现、协议变更或任务派发。
- [DEV-DECISION-016 — PC V1 设计 N-01 处置：manifest 决策绑定采用 decision_id + freeze-commit OID](DEV-决策-016-PC-设计-N01-decision绑定与发布锚定裁决.md) — **Owner 裁决**（2026-12-23 答复「按你推荐」）：关闭 DEV-REVIEW-067 独立评审 N-01（MAJOR）——不定义 `PC-DECISION` 哈希 preimage；manifest preimage 的决策绑定 = decision_id + 决策 freeze-commit OID（§14.9.3）；§14.9.6 回执字段同步；golden vectors 维持两条。不构成候选整体 ACCEPT，不授权实现。
- [DEV-DECISION-017 — PC V1 设计冻结裁决包（P-1…P-13）与 §16 锚点拓扑修订](DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md) — **Owner 裁决**（2026-12-23 逐项过审：P-1 细化确认、P-2「a」、P-3「b」+ 锚点两要点委托、P-4「按推荐」、P-5「go」、P-6…P-13「后面的按照推进」）：page/interaction 边界 + 美术权威归 PC（文本规范，资产不入语料）；ULID/PC 服务生成；**每锚点一仓（product/platform）修订基线 §16**，无产品项目默认无 PC；结构化 Git 可解析修订引用；proposal snapshot-member + decision 独立记录；顺序整数版本 + manifest=JCS 字节存储；Evidence 内联；V1 Git-only；运行存储仅约束；CUT 集成契约为实现前必做任务；canonicalization 字段集冻结/golden vectors 归实现；保守默认与 fail-closed 冻结。候选升为**已批准**，不授权实现。
- [DEV-DECISION-018 — 共享能力目录裁决包（SC-01…08）](DEV-决策-018-共享能力目录裁决包-SC01-08.md) — **Owner 裁决**（2026-12-23 答复「全按推荐」）：类型终名 `shared_capability` + 字段集按 pc-catalog 已实现 schema 冻结（关闭 DEV-REVIEW-067 §6 caveat）；服务与 SDK 分列；读取路径 A 为主（/mcp 摘要下发）+ B 辅（派发锚定）；designated 命中 = 提澄清并阻断、不得自动转自行实现；Redis/vditor/PostgreSQL 维持 optional；暂不进 Explorer 成员集合；跨 Product 引用维持延后；SC-08 登记 DEV-TASK-129（Ready，前置 = Owner 建 platform 锚仓库，建议名 `idevance/pc-platform`）。

- [DEV-DECISION-019 — HCI-01 前端/集成线裁决与 ProjC V1 设计任务立项](DEV-决策-019-HCI-01前端线与立项裁决.md) — **Owner 裁决**（2026-12-23「按照你的推荐执行」）：OD-01 维持已确认三页签口径（D19-1）；GAP-API-01 后端补路由 R3 前立项（D19-2）；PR #13 先合并、#12 随 116 闭环（D19-3）；IA-06/08/10 顺延（D19-4）；083 分支留观（D19-5）；docs 分支无需合并（内容已在 main，D19-6）；**ProjC V1 服务领域与持久化设计立项 = DEV-TASK-131**（D19-7，Ready）。不授权实现。

- [DEV-决策-031 — React 前端线暂停与 ai-pm-frontend 回归唯一主线](DEV-决策-031-React前端线暂停与ai-pm-frontend回归主线-2026-12-27.md) — Owner 于 2026-12-27 确认：暂停 `Idevance/frontend` React 项目线及其在途任务；`Idevance/ai-pm-frontend`（Vue 3）恢复为唯一主线开发前端；暂停不等于否决或清理，恢复须 Owner 单独决定。
- [DEV-决策-032 — HCI-01 Alpha 数据保留、显式引用持久性与 Vue 3 前端方向](DEV-决策-032-HCI-01-Alpha数据保留与Vue3前端方向-2026-12-27.md) — Owner 于 2026-12-27 裁决：U-5 旧 Alpha 数据映射保留并逐行授权 inactive 分诊；U-6 Alpha 不提供 Context Reference 移除/撤销；HCI-01 设计与实现规划以 Vue 3 为唯一主方向。仅确认决策，不授权迁移、实现或任务激活。

这些记录的状态与权限以各自正文为准；文档登记不自动授权实现或破坏性操作。

- [DEV-决策-033 — IVP-AI-PM-KB-CUT-001 批准、CUT 客户端 SDK 设计基线接受与认知角色执行载体/承接 Project 裁决](DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md) — Owner 于 2026-12-28 裁决：D33-1 KB-CUT 0.1.1 由 Draft 批准为 Approved（Active 待 §13 ②–④；批准 ≠ 实现授权）；D33-2 接受 SDK 设计 V0.2 为设计基线；D33-3 ai-pm Q-3 执行载体采用 worker 侧 `git_access`/`repo_facts` + LLM 分析（不采用 MCP 暴露）；D33-4 ai-pm Q-11 采用 §2.5 选项 a（承接 Project 三级解析、fail-closed 403、默认配置并入 Q-8 配置模型）。AMP-1 未冻结，WP-B/C/D/E 实现未授权。
- [DEV-决策-034 — ai-pm CUT 设计候选 V0.2 批准为设计基线、三服务共用 CUT 通信机制确认、AMP-1 冻结与实施授权](DEV-决策-034-ai-pm-CUT设计候选V0.2批准与三服务共用CUT机制确认-2026-12-28.md) — Owner 于 2026-12-28 裁决：D34-1 确认 KB/PC/ProjC 共用同一套 CUT 通信机制，差异仅在收到 CUT 后的域内处理（与 CUT 基线 §2 一致，不合并三服务权威）；D34-2 正式批准 ai-pm CUT 设计候选 V0.2（最终候选 blob `d3490b00`，DEV-REVIEW-152 APPROVE 确认）为设计基线（DESIGN BASELINE APPROVED）；D34-3 授权一起实施——ai-pm WP-B+WP-C、congition WP-B SDK+WP-C ProjC+WP-E PC，WP-D 仅先做 KB 服务设计；D34-4 AMP-1 按 V0.2 §4 冻结（CUT 基线 §15，AMP-1 V1.0）；D34-5 合入门禁仅实现分支 + Draft PR，不合并、不部署。WP-D 实现与 ProjC 锚仓库创建仍未授权。
- [DEV-决策-035 — GoalChat OwnerScope Product 优先级裁决](DEV-决策-035-GoalChat-OwnerScope-Product优先级-2026-12-30.md) — Owner 于 2026-12-30 明确裁决：只要存在有效 Product 上下文就选择 Product；仅当 Product 上下文不存在时才选择 Project；两者均无则不可创建。该优先级细化 DEV-决策-024 的上下文派生规则，不改变服务端 OwnerScope 精确授权模型。
- [DEV-决策-036 — 内部软件租户隔离强度与 GoalChat 权限验收口径](DEV-决策-036-内部软件跨租户访问与GoalChat权限验收口径-2026-12-30.md) — Owner 于 2026-12-30 澄清：必须实施基本租户隔离，未经业务授权的跨 OwnerScope 读取/写入应被服务端拒绝；不强制专用数据库角色、多套凭据、全面 RLS 或复杂 ACL 架构。
- [DEV-决策-037 — Goal-chat 产品级认知只读访问裁决（PC / ProjC / KB / 工作项 / 只读代码）](DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md) — Owner 于 2026-12-31 指示「权限就是开放产品级别…甚至可以阅读代码来确认实际情况。全部按推荐执行」：Product 有效成员可只读访问该 Product 关联全部 Project 的 PC/ProjC/KB（KB 取并集）、工作项与只读代码；不要求 Project membership；未关联 Project 与跨 tenant 拒绝；只读、每次读取服务端重新授权；授权判定首期在 AI-PM 侧（provider 现状只校验 Service JWT）。同日 `IV-ACCESS-001` 修订 1（R1-1…R1-8）与三份只读线路协议草稿落盘；不构成实现授权或协议批准。

