# 五条并行开发主线启动计划 V1

- 状态：**Owner-confirmed planning direction；各实施任务 Proposed / Not Authorized**
- 日期：2026-12-15
- 上位架构： [Idevance 五条并行开发主线架构总纲 V1](../decisions/IDEVANCE-FIVE-PARALLEL-DEVELOPMENT-TRACKS-ARCHITECTURE-V1.md)
- 本计划用于确定第一批开发切片；不构成实施仓库代码、数据库、部署或发布授权。

## 1. 推进原则

1. 五条主线并行，不要求一条线全部完成后另一条线才能开始。
2. 每条线先完成一个可演示、可验收的最小业务闭环。
3. KB、PC、ProjC 从第一天起按独立领域边界设计；目标独立仓库/进程，但先验证业务切片，不以仓库搬迁为前置条件。
4. SEM + Runner 以一个端到端执行闭环为首个交付，不扩展成通用执行平台重构。
5. Requirement 作为新一轮业务重新设计；不得默认复用旧 Requirement 流程或自动派生 WorkPackage、Milestone、Task。
6. 审计跟随开发切片，只处理直接影响本次交付的问题；不恢复无边界全仓库审计。
7. 每条主线的正式 Task 必须先固定源代码/文档基线、验证命令、验收条件及权限边界。登记 Task 不等于激活 Task。

## 2. 第一批任务总览

| 主线 | 第一项开发任务 | 首个可交付闭环 | 关键边界 |
|---|---|---|---|
| KB | KB 文档修订与发布闭环 | 创建文档 → 创建不可变修订 → 人工确认发布 → 读取已发布版本 | KB 拥有文档/修订/来源；AI 只能准备候选，不能替代人工发布 |
| PC | PC 产品对象发布闭环 | 创建 Feature 草稿 → 提交 Proposal → 人工决策 → 发布不可变版本 → 查询 | PC 拥有产品语义；不将代码仓库事实写入 PC |
| ProjC | ProjC 仓库模块与证据闭环 | 登记 Repository Module → 关联代码位置/commit 证据 → 查询模块及证据 | ProjC 拥有项目技术事实；不修改 PC Feature |
| SEM + Runner | 单次执行端到端闭环 | Submit → Claim → Runner 执行 → Result/Evidence 回传 → 状态可查询 | SEM 管理执行状态/调度；Runner 执行并回传，不拥有业务需求语义 |
| Requirement | Requirement V1 需求生命周期闭环 | 创建需求 → 澄清/修订 → 状态推进 → 形成可追踪的需求记录 | Requirement 不自动生成 WorkPackage、Milestone 或 Task |

## 3. 各主线首项任务定义

### 3.1 KB — 文档修订与发布闭环

**目标：** 交付一个端到端知识文档生命周期，验证 KB 作为独立知识资产服务的领域边界。

范围：
- 文档创建及稳定身份。
- 创建不可变 Document Revision。
- Draft 与 Published 状态边界。
- 人类确认/发布动作及发布后读取。
- 保留来源与修订关系，确保读取结果能追溯到确切版本。

验收：
- 可创建文档及至少一个修订版本。
- 未经人工确认的修订不会被当作正式发布知识。
- 发布后版本不可被原位改写；修改产生新修订。
- 查询能区分草稿与已发布版本，并返回来源/版本身份。
- 服务边界不依赖 PC/ProjC 内部表。

不在本任务范围：向量检索、复杂 RAG、跨领域图遍历、完整 Git 内容权威迁移、全量仓库拆分。

### 3.2 PC — 产品 Feature 发布闭环

**目标：** 验证 PC 对产品语义对象的独立所有权和正式发布生命周期。

范围：
- 建立一个最小产品 Feature 对象。
- Draft / Proposal / 人工决策 / Published Revision 生命周期。
- 发布版本读取及历史版本追溯。
- 对外提供稳定对象 ID 和最小查询/读取契约。

验收：
- AI/服务可准备 Draft 或 Proposal，但不能自行完成正式发布。
- 正式发布有明确的人类决策记录。
- 已发布修订不可原位覆盖。
- Feature 只表达产品语义，不把 Repository Module/代码事实混入 PC。
- 对象归属与现有 Product/Project scope 差异在任务基线中明确，不擅自变更归属模型。

不在本任务范围：完整产品知识图谱、全部 PC object types、ProjC 实现关系写入、全量 product-scope 迁移。

### 3.3 ProjC — Repository Module 与代码证据闭环

**目标：** 验证 ProjC 对项目/仓库技术事实的独立所有权，并确保事实具有可复核的代码出处。

范围：
- 选择一个真实 Repository。
- 登记一个 Repository Module。
- 关联可定位的代码路径/符号及观察到的 commit。
- 查询模块及其证据出处。
- 定义最小证据过期/重新观察语义；若 V1 暂不实现，必须明确标注。

验收：
- Module 归属于明确 Project/Repository。
- 每条代码证据可追溯到 repository、source location 和 observed commit。
- 代码变更后，不把旧证据伪装成当前观察结果。
- 不修改 PC Feature；跨域关联只使用稳定 ID/正式契约，且关系确认权属于 ProjC。
- 不以 KB 文档作为代码事实的替代权威。

不在本任务范围：完整 CodeGraph、自动全仓库扫描、复杂影响分析、PC/KB 全量关系迁移。

### 3.4 SEM + Runner — 单次执行端到端闭环

**目标：** 以最小真实执行请求证明 SEM 与 Runner 的执行契约能从提交走到结果回传。

范围：
- 一个明确类型的执行请求。
- SEM 接收请求并形成可追踪执行身份。
- Runner 获取/Claim 执行任务并执行受控样例。
- 结果与证据回传 SEM。
- 调用方可查询执行状态与最终结果。

验收：
- 每次执行有稳定 Run/Attempt 身份。
- 执行状态转换和结果关联可追溯。
- 成功、失败两种终态均可被观察。
- 结果能关联到准确的输入请求和执行证据。
- 不引入业务需求语义或认知对象所有权。

不在本任务范围：重做 Runner 生命周期、扩展全部 Harness、平台级并发/安全专项审计、批量调度和复杂分布式编排。若现有基础设施中有直接阻断闭环的已知问题，只处理最小必要范围并单独记录。

### 3.5 Requirement — V1 需求生命周期闭环

**目标：** 从新一轮业务定义出发，交付独立、可追踪的 Requirement 生命周期，不把旧 WorkItem 模型误当成 Requirement 本身。

范围：
- 创建 Requirement，生成稳定 ID。
- 记录提出来源、目标、描述和当前状态。
- 澄清/修订并保留历史。
- 明确状态推进及终止/替代语义。
- 提供按 ID 读取及列表查询。
- 记录与 WorkPackage/Task 等对象的显式关联，但不自动创建这些对象。

验收：
- Requirement 有独立身份和生命周期。
- 修订历史可追溯，不覆盖原始来源。
- 状态变化可解释、可查询。
- Requirement 与 WorkPackage、Milestone、Task 的关系是显式的，不因创建 Requirement 自动派生执行对象。
- Requirement 服务归属及是否独立进程在任务基线中明确；不预先假定一定要先创建新仓库。

不在本任务范围：完整 AI 自动拆解、自动派发、自动验收、复杂依赖图、重建全部 WorkPackage/Task 管理。

## 4. 并行关系与依赖

- 五条线可以并行定义/实现各自的本地闭环。
- KB/PC/ProjC 的本地闭环不互相依赖；跨域集成放到后续独立切片。
- SEM + Runner 的执行闭环可独立推进；调用方可先使用固定样例请求，不等待 Requirement 全部完成。
- Requirement 可先完成需求记录闭环；与 SEM/Runner 的派发集成后续通过正式契约接入。
- AI-PM 当前作为入口/编排方可暂时使用现有集成方式，但新代码不得新增跨领域数据库直连。

## 5. 推荐执行顺序

并行准备，不串行阻塞：
1. 五条线各自完成基线确认与 Task Charter。
2. KB、PC、ProjC 分别确定最小对象、生命周期和 API 契约。
3. SEM + Runner 固定一条可执行样例与端到端验收路径。
4. Requirement 固定 V1 状态模型、修订语义和非自动派生边界。
5. 各线开始垂直切片实施；每条线按自身验收完成，不等待其他线。

## 6. 启动门槛与权限边界

每条线进入实施前，必须在其正式 Task 中记录：
- 仓库、分支、精确 commit SHA 和工作区状态。
- 当前行为/协议基线及相关文档决策。
- 相关测试命令和最近可验证结果。
- 任务范围、非目标、验收标准和回滚/停止条件。
- 明确允许修改的仓库、路径和操作。
- 明确禁止的合并、发布、部署、生产数据变更等操作。

当前五项任务均为**建议任务范围**。本计划获确认只表示采用该批切片作为开发规划，不表示五项实施任务已经激活。每项实施授权应分别明确；未获授权前状态保持 Proposed / Not Authorized。

## 7. 需要后续确认的具体事项

1. KB、PC、ProjC 第一切片是否分别从当前 AI-PM 代码中抽取，还是允许在现有仓库先实现隔离模块后再抽取。
2. Requirement 首切片先在 AI-PM 中独立实现，还是直接建立独立服务骨架。
3. SEM + Runner 首个端到端样例采用哪一种已存在且可安全执行的 Runner 类型。
4. 五条主线各自的最终仓库名及部署目标。

## 8. 本计划完成标准

- 五条主线均有明确的首个交付闭环。
- 每条任务的范围、非目标、验收条件明确。
- 跨线依赖和非依赖明确。
- 实施授权仍按 Task 独立授予，不把规划确认误解为代码修改授权。

## Cross-repository communication contract

All communication across independently maintained repositories, services and processes must be specified in the central [Protocol Registry](../../../protocol/README.md), follow the [Protocol Authoring Standard](../../../protocol/PROTOCOL-AUTHORING-STANDARD.md), and be discoverable in the [Protocol Catalog](../../../protocol/catalog/README.md). Implementations must not invent undocumented wire behavior; each participating repository must link to the canonical Protocol ID from its root `AGENTS.md` and README.
