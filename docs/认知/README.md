# Idevance 认知系统

- 状态：**拟议基线 / 文档整合进行中**
- 负责人：AI-PM 产品治理
- 实现仓库：[Idevance/congition](https://github.com/Idevance/congition)（独立重写；尚未开始实现）
- 遗留实现证据：[Idevance/ai-pm](https://github.com/Idevance/ai-pm)（仅作为新重写工作的历史参考）
- 最近核对基线：`Idevance/ai-pm/master`，提交 `f040e94126f29132b48e8d1fde293a328c12ec42`（2026-12-16 文档权威性对齐；不是代码/运行时验证基线）

本目录定义三个认知领域的产品级含义、边界、事实权威规则和加载工作流。独立重写目标是 `Idevance/congition`；`Idevance/ai-pm` 中的遗留实现细节属于历史证据，不构成新设计的约束。

## 三个领域

| 领域 | 规范简称 | 目的 | 主要权威 |
|---|---|---|---|
| 知识库 | **KB** | 可复用知识 Documents、Markdown 正文、来源溯源与发现/检索 | KB 自有 Markdown/Git 是内容与历史权威；V1 唯一知识对象是 Document，Source/Evidence/Memory/Revision 不另建为 KB 领域对象；索引/投影可重建 |
| 产品认知 | **PC** | 描述产品是什么：愿景、业务领域、能力、模块、功能、参与者、场景、流程、规则和产品决策 | PC 所有的 Markdown/Git 认知事实；数据库保存治理/运行状态及派生投影 |
| 项目认知 | **ProjC** | 描述特定项目/仓库是什么：仓库、技术栈、仓库模块及其证据/关系 | ProjC 所有的 Markdown/Git 认知事实；数据库保存治理/运行状态及派生投影 |

**术语警告：** PC 表示 Product Cognition（产品认知），不表示 Project Cognition（项目认知）。项目认知简称 ProjC。不得合并 PC 和 ProjC，也不得使用含糊的“PC”指代项目。

**历史命名说明（Owner 背景，2026-12-09）：** 在产品历史的早期阶段，该缩写并非始终具有唯一含义。Product Cognition 成为独立概念之前，早期 AI-PM/S01-04 资料曾使用 **PC** 表示 *Project Cognition*。后来引入 Product Cognition，专用的 `pc.*` 实现使用 PC 表示 *Product Cognition*。项目技术认知随后被拆分为 `projc.*`（ProjC）。这种历史重叠解释了为何旧文档、遗留的 `ai.cognition_*` / `ai.project_knowledge` 路径，以及较新的 `pc.*` / `projc.*` 术语可能看起来不一致。

拆分后的规范解释：
- `pc.*` = **Product Cognition（PC，产品认知）**。
- `projc.*` = **Project Cognition（ProjC，项目认知）**。
- 对遗留的 `ai.cognition_*` / `ai.project_knowledge` 引用，必须根据文档/代码日期和上下文判断；不得仅凭缩写机械重命名或迁移。
- 历史文档保留其原始措辞；新文档和 API 必须使用无歧义的 PC 与 ProjC 名称。

## 文档索引

- [KB / PC / ProjC 独立重构架构基线 V1](KB-PC-PROJC-独立-重构-架构-基线-V1.md) — Owner 已确认的 `Idevance/congition` 全新重写方向；涵盖三个独立权威、Markdown/Git 规范内容、CUT 集成和遗留证据边界。仅为设计基线，不授权实现。
- [KB V1 服务读取契约候选 V0.1](KB-V1-服务读取契约候选-V0.1.md) — DEV-TASK-122 下的 KB 服务逻辑读取候选；Document discovery/search/read、正文来源与 Git provenance、授权/完整性边界；DRAFT，待独立评审与 Owner 接受，不冻结 API/DTO。
- [ProjC V1 服务读取契约候选 V0.1](ProjC-V1-服务读取契约候选-V0.1.md) — DEV-TASK-122 下的 ProjC 服务逻辑读取候选；Project/Repository、技术对象、关系与 Git provenance；明确 inventory 不等同 Explorer membership；DRAFT，待独立评审与 Owner 接受，不替代完整 ProjC V1 服务设计任务。
- [Cognition Explorer V1 读取聚合与身份传播候选 V0.1](../设计/Cognition-Explorer-V1-读取聚合与身份传播候选-V0.1.md) — DEV-TASK-122 源码审计与聚合位置分析；推荐 AI-PM backend read composition/BFF，要求 provider 独立授权、保留 partial availability 和精确 provenance；DRAFT，待独立评审与 Owner 决定，不授权实现。

- [CUT 协议基线 V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) — Owner 已确认的 AI-PM → KB / PC / ProjC 认知更新跨领域工作项契约；规定领域独立决策及 Markdown/Git 持久化。属于拟议设计基线；线路级绑定仍待确定。

- [KB / PC / ProjC 使用文档 V1 —— CUT 更新全链路](KB-PC-PROJC-使用-文档-V1.md) — 使用视角的端到端叙述：草稿→逐条确认→冻结→全量分发→各服务独立消费→终态回调，附三服务消费视角、使用红线与 FAQ。仅重组上述已确认基线，不引入新行为；服务本体尚未实现，不构成实现授权。待 Owner 评审。

- [AI-PM 产品与系统架构基线 V1](../架构/Idevance-AI-PM-产品-与-系统-架构-基线-V1.md) — AI-PM 的职责边界，包括 CUT 生命周期、分发和 Task 创建。
- [KB Markdown + Git 存储拓扑 V1](../设计/KB-Markdown-Git-存储-拓扑-V1.md) — KB 规范内容目标，以及 Git/投影迁移依赖，包括 CUT accepted 结果要求。

- [Idevance 五条并行开发轨道架构 V1](../开发/决策/Idevance-五-并行-开发-轨道-架构-V1.md) — 五条并行开发轨道，以及 KB、PC、ProjC 的目标独立性；属于架构提案，不授权实现。

- [KB V1 领域模型提案](KB-V1-领域-模型-提案.md) — 首轮 KB 所有概念、来源溯源、不可变修订、Team 所有权、Memory 边界和检索语义；等待 Owner 评审，尚未批准实现。
- [KB — 知识库](KB.md)
- [认知检索架构基线 V1](../架构/认知-检索-架构-基线-V1.md) — 跨领域检索契约；不合并 KB/PC/ProjC/S02 的所有权。
- [Orca 与 Idevance：Agent 编排、执行边界及可借鉴能力对照研究](研究/ORCA-智能体-编排-对比-2026-12-11.md) — Orca Worker / Worktree / Review / Bot 能力对照；属于 Research / Proposed，不构成架构决策或实现授权。
- [Idevance Attempt → Workspace → Runner 生命周期对照研究](研究/Idevance-尝试-工作区-运行器-生命周期-研究-2026-12-11.md) — 对照 AI-PM Attempt、SEM Execution、Runner Process 与 Workspace 的身份、生命周期、Git 证据及恢复边界；属于 Research / Proposed，不构成架构决策或实现授权。
- [Windows / Linux Runner Workspace 能力差距审计](研究/Idevance-Windows-Linux-运行器-工作区-缺口-审计-2026-12-11.md) — 基于默认分支源码和测试，审计两端 Workspace 实现、清理风险及 Git 能力差距；属于 Research / Proposed，不构成实现授权。
- [KB Markdown + Git 存储拓扑与 Front Matter 设计 V1](../设计/KB-Markdown-Git-存储-拓扑-V1.md) — 拟议存储拓扑、Front Matter、Git/DB 投影及故障恢复设计；尚未批准实现。
- [KB 记忆新鲜度与上下文组装设计 V1](../设计/KB-记忆-新鲜度-与-上下文-组装-V1.md) — 拟议工作记忆新鲜度、来源失效、刷新生命周期和跨领域上下文组装；仅为设计。
- [KB 记忆新鲜度来源契约审计 — 2026-12-09](../能力/审计/KB-记忆-新鲜度-来源-契约-审计-2026-12-09.md) — 源码层版本令牌、精确修订固定、事件覆盖和实现缺口。
- [产品认知 — PC](产品-认知.md)
- [PC V1 服务设计 — 第一性原理候选稿](PC-V1-服务-设计-候选-2026-12-17.md) — DEV-TASK-067 交付；Product 所有的 PC 服务设计，涵盖 Markdown/Git 内容权威、治理、关系和可选辅助持久化。**已批准（2026-12-23）**：正式独立评审 PASS WITH FOLLOW-UP（[DEV-REVIEW-067](../开发/评审/DEV-REVIEW-067-PC-v1-服务-设计-候选-独立-评审-结果-2026-12-23.md)）+ Owner 决策闭环（[DEV-决策-015](../开发/决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md)/[016](../开发/决策/DEV-决策-016-PC-设计-N01-decision绑定与发布锚定裁决.md)/[017](../开发/决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md)——含每锚点一仓拓扑（product/platform）、ULID、结构化修订引用、P-5…P-13 冻结）。实现需独立授权任务；硬前置 = CUT 线路集成契约设计任务（P-10）+ 每锚点建仓。
- [RoomKit 认知服务集成契约设计](../开发/任务/DEV-TASK-068-RoomKit-认知-服务-集成-契约-设计.md) — DEV-TASK-068 WP-0；共享文件系统/服务适配器、可信 Workspace 上下文、变更证据、Writer/队列和 Git 边界设计；仅为设计，不授权实现。
- [RoomKit 认知服务集成契约候选 V0.1](RoomKit-认知-服务-集成-契约-候选-V0.1.md) — DEV-TASK-068 下的 DRAFT；已请求独立评审，尚未批准实现。
- [RoomKit 认知服务集成契约候选 V0.3](RoomKit-认知-服务-集成-契约-候选-V0.3.md) — DEV-TASK-068 下的历史 DRAFT；独立增量评审结论为 PASS WITH CONDITIONS；后续评审已由 V0.4 取代；尚未批准实现。
- [RoomKit 认知服务集成契约候选 V0.4](RoomKit-认知-服务-集成-契约-候选-V0.4.md) — DEV-TASK-068 下的历史 DRAFT；多主机 Writer 协调候选方案，后续评审已由 V0.5 取代；未授权实现。
- [RoomKit 认知服务集成契约候选 V0.5](RoomKit-认知-服务-集成-契约-候选-V0.5.md) — **Owner 已接受的设计基线（2026-12-18）**，属于 DEV-TASK-068；范围为 Single-Product / Single-Directory / Single-Writer V1，采用仅通过 Git 进行跨网络同步、本地 journal/恢复和 fail-closed 完整性策略；R1 使用一个覆盖进程生命周期的 OS 独占锁及有序 drain；R2 保留精确的移动前/后配对；此前的 WriterQuiesced/finalization-guard/generation/watermark 设计已被取代；R1/R2 独立复审在三项 MINOR 修复及同一 Reviewer 定向复核后最终 PASS（评审候选 blob `f99cdfe6b3a3ed2c8f187ee98682c38de2f06d18`；Owner 接受状态更新 blob `c4a42e4dfb5f06e50e78bd5a86b49196a4e48901`）；**尚未授权实现**——实现、数据库/模式、API/MCP、CUT 冻结和部署均需独立 Task 及明确授权。
- [ProjC 数据模型与治理基线 V1](PROJC-数据-模型-与-治理-基线-V1.md) — 项目范围对象分类体系、关系权威、证据、提案/发布、冲突及实现证据。
- [ProjC 技术关系逻辑与读取契约 V0.1](ProjC-技术关系逻辑与读取契约-V0.1.md) — P1-02 候选；关系身份/修订、kind 注册表、端点角色、方向、多重性与 aggregation/composition 语义；DRAFT，未冻结 API/Schema 或授权实现。
- [ProjC V1 服务设计——派发输入候选（2026-12-23）](ProjC-V1-服务-设计-输入-候选-2026-12-23.md) — 为尚不存在的 ProjC V1 服务设计任务预登记 Owner 已确认输入（DomainObject 定义域、存储格式倾向、公开服务/组件对象类型、kind 扩展方向，依据 DEV-决策-015）；DRAFT，不授权实现或任务派发。
- [PC 共享能力目录——设计输入候选 V0.1（2026-12-23）](PC-共享能力目录-设计-输入-候选-V0.1-2026-12-23.md) — 依据 [DEV-决策-015](../开发/决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) §5/D15-7/D15-8：产品级「共享能力」目录（各 Project 公开的服务、SDK、组件、第三方包、已部署基础设施与做事方法，供任务执行前发现并优先复用）的现状对照、分层权威、候选对象类型、读取路径、首批条目清单。**决策已闭环（2026-12-23，[DEV-决策-018](../开发/决策/DEV-决策-018-共享能力目录裁决包-SC01-08.md)「全按推荐」）**：字段集冻结为 pc-catalog 已实现 schema（类型终名 `shared_capability`）、读取路径 A 主 B 辅、designated 提澄清并阻断；目录住 platform 锚仓库（P-3），内容写入 = [DEV-TASK-129](../开发/任务/DEV-TASK-129-PC-共享能力目录-内容写入.md)（前置：Owner 建仓）。配套强制规则 [TB-016](../治理/技术-决策-基线-登记册.md)。
- [Idevance 产品认知架构 V1](../设计/Idevance-产品-认知-架构-V1.md) — 已批准的 PC 产品范围边界；详细数据模型和治理仍在推进。
- [AI-PM KB / PC / ProjC 架构迁移评审](../治理/评审/AI-PM-KB-PC-PROJC-架构-迁移-评审-2026-12-16.md) — 将遗留 KB/PC 服务架构、ProjC 对象注册表、检索设计和历史实现审计，与本目录的核心认知基线进行对照协调。
- [Idevance AI 知识与访问基线 V1.1](../设计/Idevance-AI-知识-与-访问-基线-V1.md) — 具有约束力的 Team 全域人类协作策略；规定 PC/ProjC/KB/业务记录/ADR 的统一 LLM 理解、一次人类确认以及不采用日常对象级 ACL。
- [Team 全域访问缺口审计 V1](../审计/Idevance-团队-全域-访问-缺口-审计-V1.md) — 对当前 PC/ProjC/KB/Project 关口、Team 成员资格和缺失的 Project→Team 所有权关系进行静态源码审计；不改变运行时。
- [Team 全域协作实施计划 V1](../设计/Idevance-团队-全域-协作-实施-计划-V1.md) — 关于 Project→Team 所有权、共享人类授权、PC/ProjC/KB 迁移、检索和 Agent 隔离的分阶段目标计划；仅为设计。
- [Project Team 所有权模型 V1](../设计/项目-团队-归属-模型-V1.md) — 推荐的 Project 单一所属 Team 模型，涵盖同 Tenant 完整性、所有权协调，以及为何 Product–Project 关联不得充当 ACL。
- [Team 全域访问决策](../决策/Idevance-DEC-访问-团队-全域-2026-12-08.md) — Owner 指示的决策，取代普通协作中的 Product/Project 成员资格关口和双所有者关联授权，同时保留 Team/Agent/安全边界。
- [Project Team 所有权 Dry-run SQL](../审计/PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql) — 只读的 Project→Team 候选映射报告；已准备，尚未执行。
- [Team/Product/Project Tenant 完整性 Dry-run SQL](../审计/TEAM-PRODUCT-PROJECT-TENANT-INTEGRITY-DRY-RUN-V1.sql) — 在添加组合约束前，对现有同 Tenant 外键违规进行只读报告；已准备，尚未执行。
- [产品范围限定的 PC 数据模型 V1](../设计/产品-范围限定-PC-数据-模型-V1.md) — Product 所有的 PC 对象、修订、版本、提案、证据和 PC↔ProjC 关系的拟议逻辑数据模型；详细决策仍待确定。
- [产品范围限定的 PC 治理与审批 V1](../设计/PC-生产-治理-与-审批-V1.md) — 历史 PC-PROD-14A–14C 的仅 Product Member 规则已被 Team 全域基线取代：所属 Team 的任何活跃人类 Team Member 均可批准/拒绝/发布普通 PC；一次确认即可，允许作者自行确认。
- [PC-PROD 上下文与引用契约 V1](../设计/PC-生产-上下文-与-引用-契约-V1.md) — PC-PROD-15A–15F 上下文/引用契约；仅 Product Member 访问的假设已被 Team 全域基线取代，但显式 Product 上下文、多 Product 选择、类型化 ProjC 解析、面向 Product 的事件及关联语义仍是目标约束。
- [PC-PROD 遗留迁移计划 V1](../设计/PC-生产-遗留-迁移-计划-V1.md) — 拟议的历史 PC 迁移策略；仅为设计，未授权运行时清点或迁移执行。
- [PC-PROD 静态模式清单 V1](../审计/PC-生产-静态-模式-清单-V1.md) — 仅基于仓库的表/约束清单、所有权影响及模式/分类体系差异；未访问数据库。
- [PC-PROD 数据表迁移映射 V1](../审计/PC-生产-数据表-迁移-映射-V1.md) — 逐表迁移处置、79-FK 依赖图，以及目标约束/触发器要求；仅为设计。
- [PC-PROD 消费方影响清单 V1](../审计/PC-生产-消费者-影响-清单-V1.md) — PC 写入、AI 上下文、检索、索引、可视化、跨领域引用、事件和测试的静态影响清单。
- [项目认知 — ProjC](项目-认知.md)
- [认知内容编写规范](编写-规范.md) — 关于编写、证据、来源溯源、关系和评审的拟议通用规则。
- 模板：
  - [PC 对象模板](模板/PC-对象-模板.md)
  - [ProjC 对象模板](模板/PROJC-对象-模板.md)
  - [KB 文档模板](模板/KB-文档-模板.md)
- [认知加载策略](加载-策略.md)
- [功能开发工作流](../治理/功能-开发-工作流.md)
- [AI-PM 已实现能力基线](../能力/AI-PM-能力-基线.md)
- [PC / ProjC / KB 实施基线（2026-12-09）](../能力/审计/Idevance-PC-PROJC-KB-实施-基线-2026-12-09.md) — 静态源码审计，区分现有实现、目标迁移和剩余缺口。

## 访问策略

Team 全域人类协作是目标默认策略：活跃的人类 Team Member 可以跨其 Team 所属的 Product 和 Project 读取并协作，无需 Product Member 或 Project Member 授权。Agent/Runner 访问仍明确绑定到 Project。Tenant 和 Team 隔离仍是强制要求。参见 [AI 知识与访问基线 V1.1](../设计/Idevance-AI-知识-与-访问-基线-V1.md)。

**补记（2026-12-19，[DEV-决策-014](../开发/决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-3）**：「Agent/Runner 访问仍明确绑定到 Project」经 Owner 裁决（OD-02）在 `/mcp` 工具层对团队级 Harness 凭据有意放宽为「所属团队的项目」（DEV-REQ-004 C-5）；`CallerScope` 与 REST 谓词不变，人工决策与跨团队/跨租户禁止不变。权威表述见[团队级 Harness 凭据设计 V1](../设计/团队级-Harness-凭据-设计-V1-2026-12-19.md) §4.4；实现未授权。

## 跨领域关系

- KB 保存可复用知识和证据，不是结构化产品认知或项目认知的替代品。
- PC 描述产品语义和产品结构。
- ProjC 描述技术/项目环境及仓库事实。
- Requirements、Design、ADR、Tasks 和执行记录仍属于各自业务领域。它们可以链接到 KB、PC 和 ProjC，但不得被静默重新归类为认知对象。
- 统一检索是一种跨领域读取/组装能力，不会合并所有权或正式确认权威。

## 状态术语

所有能力文档均使用以下标签：

- `IMPLEMENTED`：当前默认分支源码和测试为所述行为提供直接证据。
- `PARTIALLY_IMPLEMENTED`：已有有意义的子集；必须明确列出缺失路径或约束。
- `DESIGNED`：存在已批准或稳定的设计，但尚无实现证据。
- `PROPOSED`：等待决策/批准的选项或草稿。
- `UNKNOWN`：尚未充分检查证据。
- `DEPRECATED`：已明确退役；保留来源和替代关系。

文档已合并、存在模式表/路由、PR 描述或单项测试通过，本身都不能证明端到端能力。每项实现声明都必须标明证据和范围。

## 权威性与维护

- `Idevance/dev-ai-om` 拥有项目级认知契约、术语、跨领域边界、CUT 协议和 Owner 决策。
- `Idevance/congition` 将拥有 KB/PC/ProjC 实现代码、服务本地技术文档、测试、构建配置和运行时证据。
- 独立重写期间，`Idevance/ai-pm` 仍是遗留实现/证据来源；其现有代码、数据库迁移和 API 行为不约束新设计。
- 详细的遗留设计记录在单独经过评审的迁移明确移动或重写之前，仍链接到其来源，保留精确 revision 和原始状态。核心 [AI-PM 产品与系统架构基线](../架构/Idevance-AI-PM-产品-与-系统-架构-基线-V1.md) 和 [AI 协作工作区交互基线](../设计/AI-协作-工作区-交互-基线-V1.md) 是首批部分重写；其余 AI-PM 文档在[中央迁移登记册](../治理/跨-仓库-文档-迁移-登记册.md)中跟踪。
- 对正式知识发布、正式认知决策/发布、产品/架构决策，以及相关领域契约所定义的最终验收，仍必须经过人类确认。

- [执行边界：SEM、Runner、Harness 与 MCP](执行-边界-SEM-运行器-执行框架-MCP.md) — Owner 已确认的跨领域执行职责链、MCP Delivery 提交决策边界，以及进程退出、提交被接受和人工验收之间的区别。

## CUT 集成——跨领域工作项契约

[CUT 协议基线 V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) 是认知更新候选内容的规范跨领域契约。

- AI-PM 将每个经用户确认的 CUT 分发给三个独立认知权威：KB、PC 和 ProjC。
- AI-PM/LLM 不选择目标服务，也不判断领域价值。每个所有者服务自行决定 CUT 是否属于其领域，以及是否吸收或丢弃。
- KB、PC 和 ProjC 分别拥有各自领域的决策、规范 Markdown/Git 事实、处理过程和最终结果。不存在跨服务事务、全局接受决策或回滚。
- 每个由服务生成的请求 UUID 标识一个不可变的消费工作项。提交 ACK 表示已持久接收，不代表已接受。
- `accepted` 要求领域所有的 Markdown 更新已提交到权威 Git，并记录 commit SHA；`discarded` 是正常完成的决策；`failed` 仅用于不可恢复的处理结果。
- 服务可以独立请求 AI-PM 为后续问题创建 Task。服务自己的 `todo.md` 跟踪这些 Task ID；Task 身份和生命周期仍由 AI-PM 负责。
- CUT 在用户确认后不可变，且是一次性工作项。后续修正必须创建新的 CUT。

该协议属于**拟议设计基线**，不能证明异步 API、Git 写入路径或迁移到 Git 规范内容已经实现。现有领域治理仍然有效：确认 CUT 本身不会取代领域要求的正式人工审批/发布关口。适用情况下，当前由 PostgreSQL 支撑的内容路径仍被记录为迁移缺口。
