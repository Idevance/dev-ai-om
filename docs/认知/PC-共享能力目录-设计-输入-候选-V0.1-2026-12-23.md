# PC 共享能力目录——设计输入候选 V0.1

- 文档 ID：`PC-SHARED-CAPABILITY-CATALOG-INPUT-2026-12-23`
- 状态：**设计输入已获 Owner 决策闭环（2026-12-23，DEV-决策-018 SC-01…08 + DEV-决策-017 P-3 锚点拓扑）；字段集随 D18-1 冻结为 pc-catalog 已实现 schema。目录内容正式写入与 /mcp 读取落地分别属 DEV-TASK-129（前置：建 platform 锚仓库）与读取契约任务；本文不授权实现。**
- 日期：2026-12-23
- 编制：项目控制会话
- 决策依据：[DEV-决策-015](../开发/决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) §5（Owner 需求陈述）、D15-7（「优先复用」成为强制规则，已登记 [TB-016](../治理/技术-决策-基线-登记册.md)）、D15-8（落位方向确认并授权编写本候选）、D15-3/D15-4（分层权威；认知内容禁环境绝对 URL）
- 上位基线：[IV-COG-REWRITE-001](./KB-PC-PROJC-独立-重构-架构-基线-V1.md)（Owner 已确认）；[PC V1 服务设计候选](./PC-V1-服务-设计-候选-2026-12-17.md)（DRAFT）；[ProjC V1 服务设计输入候选](./ProjC-V1-服务-设计-输入-候选-2026-12-23.md)（DRAFT）；[认知加载策略](./加载-策略.md)
- 关联协议（本候选只引用、不修改）：[IVP-AI-PM-MCP-001](../../protocol/IVP-AI-PM-MCP-001.md)（草稿 V0.1）；[协议目录](../../protocol/catalog/README.md) 中的预留位 `IVP-PC-SERVICE-001` / `IVP-PROJC-SERVICE-001`
- 实现目标：`Idevance/congition`（PC 服务本体尚未开始，main `3cb4b9b` 仅含 `cognition-fs`）

## 1. 目的

把 Owner 提出的一项尚未设计的需求——「有一处产品级信息源，登记各 Project 公开的能力与做事方法，使任务执行方在动手前能发现并优先复用」——整理成可评审的设计输入：现状对照、候选落位、读取路径、首批条目与开放决策。本文不是设计定稿；所有「候选」内容在经独立评审和 Owner 决策前不得作为实现依据。

## 2. 需求

Owner 原意见 [DEV-决策-015 §5](../开发/决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md)，此处只列要点：

1. 保存四类信息：各 Project 提供什么服务及如何调用（有 SDK 还是需要自写客户端）；完成某类功能应遵守的方法；采用的第三方工具、包、库；本系统已部署的服务。
2. Project 公开的功能描述归 Product（PC）所有。
3. 两个读取时机：Harness 经 `/mcp` 领取任务之后；需求讨论阶段。
4. 期望效果：跨 Project 的任务在实现前读取该信息源，优先采用既有能力与决策，而不是另行实现。

## 3. 现状对照

| 状态 | 内容 | 证据 |
|---|---|---|
| 已设计并生效 | 强制做法索引（TB-001…TB-016）及「设计/实施/评审前先查册」义务 | [技术决策基线登记册](../治理/技术-决策-基线-登记册.md)；AGENTS.md §1.4 |
| 已设计并生效 | 跨仓库线路契约登记及「协议优先」义务 | [协议目录](../../protocol/catalog/README.md)；AGENTS.md §1.3；TB-006 |
| 已设计并生效 | 功能开发前加载 PC/ProjC/KB 索引，并检查「该能力是否已存在」「是否重复现有能力或模块」 | [认知加载策略](./加载-策略.md) |
| 已设计，多数已实现 | `/mcp` 执行契约携带任务锚定的知识引用 `knowledge_refs`（另有默认关闭的章节注入 `knowledge_sections`） | IVP-AI-PM-MCP-001 §6.3 `pm_get_run_context`；ai-pm `crates/pm-application/src/run_context.rs`（本地检出 `7aa72993` 实读） |
| 已设计，未实现 | CUT：AI-PM 把用户确认后的认知更新分发给 PC/ProjC，由各服务自行决定吸收 | [CUT 协议基线 V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)（拟议） |
| 有原则、无方法 | 没有可查询的「共享能力」目录对象；加载策略里的检查项无法落地为一次查询 | 本候选 §4 |
| 有原则、无方法 | `knowledge_refs` 是人工按任务锚定：派发方必须先知道某能力存在才会锚定它 | ai-pm `delivery.task_knowledge_ref` |
| 未实现 | PC/ProjC 权威源未接通：Domain Context 对 `pc`/`projc` 引用返回 `authoritative_source_not_connected` | [Domain Context 契约 V0.1](../设计/HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md) §2.2 |
| 未实现 | PC/ProjC 服务本体 | congition main `3cb4b9b` |

**顺带发现的过时表述（登记待修，不在本候选内改动）**：[协议目录](../../protocol/catalog/README.md) §3 仍写「KB、PC 和 ProjC 目前仍在 AI-PM 仓库内部实现」「产品认知/项目认知当前位于 AI-PM 内」。按[认知 README](./README.md)，ai-pm 中的旧实现仅为历史参考，重写归宿为 congition 且尚未开始实现。见 §9 SC-09。

## 4. 候选落位

### 4.1 分层权威

目录只做**索引与产品使用语义**，不成为任何一层事实的第二权威：

| 事实 | 权威 | 目录条目的职责 |
|---|---|---|
| 强制做法（必须怎么做） | [技术决策基线登记册](../治理/技术-决策-基线-登记册.md) | 指向 TB 编号；不改写规则语义 |
| 跨程序线路契约（怎么调） | `protocol/`（协议 ID + 版本） | 引用协议 ID；不复制线路语义 |
| 提供方实现事实（服务身份、SDK、版本、commit 证据、组件实现） | ProjC（提供方 Project 范围） | 以 DomainRef 引用（`target_domain=projc`，按需精确修订） |
| 已部署实例（部署了什么） | deploy 仓库 compose 清单（运行时/宿主证据） | 引用仓库路径与提交 |
| 产品使用语义（产品公开哪些能力供复用、功能应如何使用它们） | **PC——即本目录** | 条目正文：名称、类别、怎么用的摘要、约束级别、状态 |

该分层沿用 DEV-决策-015 D15-3。

### 4.2 PC 新增对象类型（候选名 `shared_capability`）

| 字段 | 含义 | 说明 |
|---|---|---|
| `id` | 稳定对象 ID | 遵循 PC 设计候选 §4.2：不透明，不由名称派生 |
| `name` / `summary` | 名称与一句话用途 | 进入索引摘要 |
| `category` | 类别 | 见下表 |
| `provider` | 提供方 | 指向 ProjC 对象的 DomainRef；`infrastructure` 指向 deploy 清单；`method` 指向 TB 条目 |
| `how_to_use` | 怎么用 | SDK/包名与版本约束、文档引用、协议 ID、组件名与属性。**不得含环境绑定地址**（D15-4） |
| `constraint` | 约束级别 | `mandatory` / `prefer_reuse` / `optional`，见下 |
| `status` | 状态 | `available` / `designated` / `deprecated`，见下 |
| `evidence` | 证据 | 仓库、提交、路径、验证范围、核验日期 |
| `replaced_by` | 替代条目 | 仅 `deprecated` 使用 |

类别：

| 类别 | 含义 | 例（取自 §7 已核实事实） |
|---|---|---|
| `service` | 可被调用的服务 | notification-service、iam-service、api-gateway |
| `sdk` | 客户端库 | `idevance_notification_sdk`、`idevance_http_client` |
| `component` | 前端/界面复用组件 | user-label（已指定未落地） |
| `package` | 第三方包或库的采用 | vditor |
| `infrastructure` | 已部署的中间件或基础服务 | PostgreSQL、Redis、RabbitMQ |
| `method` | 做事方法/约定 | 服务间调用用 Service JWT（TB-002） |

约束级别：

- `mandatory`：无条件采用。**必须指向一条已登记的 TB 条目**——强制做法的唯一权威是登记册。
- `prefer_reuse`：默认级别。需求被覆盖时必须复用（TB-016）。
- `optional`：列出供了解，不采用无需说明理由。用于「事实存在、是否强制尚未裁决」的条目（如 Redis、vditor）。

状态：

- `available`：可用，有证据。TB-016 的「必须复用」只对这一状态生效。
- `designated`：已指定、未落地。处置见 §6。
- `deprecated`：已弃用，指向替代条目；不得用于新实现。

`method` 类条目与 TB 条目一一对应，只做指针与场景化说明（「做 X 时适用本条」），使执行方在一个地方就能查到全部能力。

### 4.3 与 `business_capability` 的区别

PC 候选分类体系已有 `business_capability`（产品为用户提供的业务能力，属业务结构）。本目录条目描述的是产品的各 Project 向彼此公开、供实现复用的能力，面向实现而不是面向业务语义。两者可互相引用，不合并。对象类型的最终命名随 PC 设计复审确定（SC-01）。

### 4.4 PC 索引分区

PC 仓库 `INDEX.md`（布局见 PC 设计候选 §5.2，未冻结）单设「共享能力」分区，每条一行：名称、类别、一句话、约束级别、状态、对象 ID。这样[加载策略](./加载-策略.md)要求的「先加载全部索引」这一步即可发现全部能力，无需检索。

### 4.5 ProjC 侧需补的对象类型

目录条目的 `provider` 需要引用提供方事实。ProjC 现有候选输入已覆盖「公开服务/API 契约对象类型」（其 O-02）；SDK、共享组件、已部署基础设施三类提供方事实的表达已补入 [ProjC V1 服务设计输入候选](./ProjC-V1-服务-设计-输入-候选-2026-12-23.md)。

## 5. 读取路径（候选，未冻结）

### 5.1 任务执行（`/mcp`）

现有通道是 `pm_get_run_context.knowledge_refs`：每条是一个知识文档引用（`document_id`、`doc_key`、`doc_type`、`canonical_path`、`revision_no`、`is_required`），来自 `delivery.task_knowledge_ref`，由人工锚定到任务。让目录条目到达执行方有三个候选：

| 方案 | 做法 | 优点 | 代价 |
|---|---|---|---|
| A 索引摘要随执行契约下发 | Run 执行契约携带「共享能力」索引分区（每条一行） | 执行方总能看到全部能力，不依赖派发方预判；与加载策略「先加载全部索引」一致；条目为数十条量级时开销小 | 需修订 IVP-AI-PM-MCP-001（新增字段，向后兼容）；依赖 PC 读侧接通 |
| B 派发时锚定 | 编写任务契约/派发时按 TB-016 检索目录，把命中条目锚定为必读知识引用 | 零新机制，走现有通道 | 依赖派发方先知道能力存在——这正是当前痛点；漏锚即漏能力 |
| C 独立检索工具 | 新增 `/mcp` 只读工具按需检索 | 目录很大时可用 | 依赖执行方主动想到去查；扩大协议与权限面 |

**候选建议**：以 A 为主，B 作补充（把本任务确定要用的条目锚定为必读，保证正文必达）；C 待目录规模超出摘要可承载时再评估。条目正文的读取需要 PC 读侧协议，`IVP-PC-SERVICE-001` 目前只是预留位。取舍见 SC-03。

### 5.2 讨论阶段（Goal-chat / Domain Context）

Domain Context 的 authority 注册表已含 `pc`/`projc`，当前返回不可用。congition 读侧接通后，`pc/shared_capability/<id>` 可按既有解析器替换点接入，不需要新机制；但需要读侧协议，并需决定该类型是否进入 Domain Object 集合成员（SC-06）。

### 5.3 人工与控制会话

加载策略与 TB-016 已要求派发前查目录；派发材料中的上下文包须包含命中的目录条目引用。

### 5.4 协议影响

实施前必须：① 在同一变更集中修订 IVP-AI-PM-MCP-001（AGENTS.md §1.3）；② 建立并批准 PC 读侧协议（`IVP-PC-SERVICE-001`，TB-006）；③ Domain Context 契约升版。本候选不构成这些协议变更的授权。

## 6. 「已指定未落地」条目的处置（候选，待 Owner 确认）

执行方遇到 `designated` 条目覆盖需求时，不得绕开它另建一套同类能力。候选动作：

1. 该能力的落地属于本任务范围：随本任务创建，交付时经 CUT 把条目更新为 `available`。
2. 不属于本任务范围：向 AI-PM 提交澄清或申请后续 Task，说明本任务受此影响的部分；在得到结论前，本任务不得自行实现替代品。
3. 临时替代：只能依据澄清结论中明确给出的回退方案，并在交付说明中登记。

**候选建议**：默认动作是 2；等待不得自动转为自行回退。待 Owner 确认（SC-04）。

## 7. 首批条目清单（种子，DRAFT）

本表只是线索，逐条以来源为准；正式写入目录前须逐条复核。`method` 类条目与 TB-001…TB-016 一一对应，不在此重复规则语义。

| 候选条目 | 类别 | 提供方 | 怎么用（线索） | 约束级别 | 状态 |
|---|---|---|---|---|---|
| 出站 HTTP 共享传输 | `sdk` | infra `sdk/rust/idevance-http-client` | `idevance_http_client` 1.10.0 | `mandatory`（TB-001） | `available` |
| 文件传输客户端 | `sdk` | infra `sdk/rust/file-service-sdk` | `idevance_file_sdk` 1.9.0 | `mandatory`（TB-009，ai-pm 内） | `available` |
| 通知发送 | `service` | infra `services/notification-service` | `idevance_notification_sdk` 1.9.0；IVP-LMMS-NOTIFICATION-001（字段审查待完成） | `prefer_reuse` | `available` |
| 文件服务 | `service` | infra `services/file-service` | `idevance_file_sdk`；IVP-LMMS-FILE-001 | `prefer_reuse` | `available` |
| 用户与身份（IAM） | `service` | infra `services/iam-service` | `idevance_iam_sdk` 1.9.0；IVP-LMMS-IAM-001 | `prefer_reuse` | `available` |
| 令牌服务 | `service` | infra `services/token-service` | `idevance_token_sdk` 1.9.0；IVP-LMMS-TOKEN-001 | `prefer_reuse` | `available` |
| 审计服务 | `service` | infra `services/audit-service` | `idevance_audit_sdk` 1.9.0；IVP-LMMS-AUDIT-001 | `prefer_reuse` | `available` |
| API 网关 | `service` | infra `services/api-gateway` | IVP-LMMS-GATEWAY-001（路由级模式不完整） | `prefer_reuse` | `available`（契约不完整） |
| 用户显示名组件 | `component` | 前端（未建） | `<user-label :user-id>`（Owner 举例的形态）；后端取显示名的路由**未核实** | `prefer_reuse`（落地后） | **`designated`** |
| Markdown 呈现 | `package` | vditor（上游 b3log.org/vditor） | `vditor ^4.0.1`；ai-pm-frontend 已在用 | `optional`（「统一采用」未裁决，SC-05） | `available` |
| PostgreSQL | `infrastructure` | deploy `docker-compose.lmms.yml` 服务 `postgres` | 已部署；选型未在 TB 登记 | `optional`（SC-05） | `available` |
| Redis | `infrastructure` | deploy `docker-compose.lmms.yml` 服务 `redis`；infra `libs/common-cache` | 已部署；选型未在 TB 登记 | `optional`（SC-05） | `available` |
| RabbitMQ | `infrastructure` | deploy `docker-compose.lmms-extra.yml` 服务 `rabbitmq`；infra `libs/common-event` | 已部署；事件经 RabbitMQ 发布 | `mandatory`（TB-014，原则级；方法待设计） | `available` |

关于「用户显示名组件」的核实结果：ai-pm-frontend 工作树中不存在 `user-label`/`UserLabel` 组件，检索 `display_name|displayName` 命中 66 个文件（显示名散落获取）；IAM OpenAPI 含 `display_name` 字段；infra `services/api-gateway/openapi.yaml` 中检索 `users` 无匹配。即：Owner 期望的统一组件与其后端路由目前都不存在，是目录要登记的「已指定未落地」条目。

deploy `single-node-all-in-one` 的 compose 服务键（deploy main `dd3f8fe` 实读）：`postgres`、`redis`、`token-service`、`iam-service`、`api-gateway`、`rabbitmq`、`file-service`、`notification-service`、`notification-outbox-publisher`、`audit-service`、`pm-api`、`pm-worker`、`ai-pm-worker`、`ai-pm-frontend`、`sem-server`。清单中没有 `consul` 服务键；Consul 在该拓扑中的提供方式未核验（TB-005 已登记的缺口）。

## 8. 条目的写入与保鲜

- **初始内容**：按 §7 种子清单，由一项内容任务逐条核对来源后写入，每条带证据与核验日期（SC-08）。本候选不等于已写入。
- **持续更新**：走既有 CUT 通道；新能力交付（SDK 新版本、新组件落地）应在交付说明中包含目录更新线索。
- **保鲜**：条目带 `evidence`（仓库与提交）和核验日期；提供方仓库前进后条目标记待复核。条目过期或缺失时，执行方必须回退到权威来源核对，不得据过期条目推断（与加载策略的失败关闭行为一致）。
- **治理**：目录条目属 PC 内容，随 PC 治理（所属 Team 活跃人类成员一次确认；AI 可起草）。

## 9. 开放决策——**已全部处置（2026-12-23，DEV-决策-018「全按推荐」）**

| ID | 事项 | 处置 |
|---|---|---|
| SC-01 | 对象类型最终命名，及其与 `business_capability` 关系的表述 | **已决**：终名 `shared_capability`；字段集按 pc-catalog 已实现 schema 冻结（关闭 DEV-REVIEW-067 §6 caveat）；与 `business_capability` 互相引用不合并 |
| SC-02 | 服务与其官方 SDK 合并或分列 | **已决**：分列；service 的 `how_to_use` 指向其官方 SDK 条目 |
| SC-03 | 读取路径 A/B/C 取舍 | **已决（方向）**：A 为主（INDEX 分区摘要随 `/mcp` Run 执行契约下发）+ B 辅（派发锚定必读）；C 待规模；线路落地属读取契约/实现任务 |
| SC-04 | `designated` 命中时的默认动作 | **已决**：提澄清/申请后续 Task 并阻断；等待不得自动转自行实现；临时替代仅凭澄清结论中的明确回退方案并登记 |
| SC-05 | Redis、vditor、PostgreSQL 是否升为强制 | **已决**：维持 optional；强制化由 Owner 声明 + TB 登记随时升级 |
| SC-06 | 是否进入 Domain Object Explorer 成员集合 | **已决**：暂不进；主通道 = TB-016 加载 + SC-03 /mcp 摘要；保留 re-evaluate 钩子 |
| SC-07 | 跨 Product 引用授权模型 | **维持延后**（D15-8 既定） |
| SC-08 | 首批内容写入任务 | **已登记**：[DEV-TASK-129](../开发/任务/DEV-TASK-129-PC-共享能力目录-内容写入.md)（Ready；执行前置 = Owner 建 platform 锚仓库，建议名 `idevance/pc-platform`） |
| SC-09 | 协议目录 §3 过时表述修订 | **已完成**（2026-12-23，dev-ai-om `6d1d83dc`） |

裁决记录：[DEV-决策-018](../开发/决策/DEV-决策-018-共享能力目录裁决包-SC01-08.md)。

## 10. 非目标与授权边界

本文不冻结、不授权：对象分类与字段；`/mcp` 或任何协议的线路变更；Domain Context 契约变更；congition、ai-pm 及任何仓库的代码、schema、迁移；目录内容的正式写入；任务的设立与派发。本文不复活任何遗留 PC 物理模型，不成为 TB 册、`protocol/` 或提供方仓库的第二权威，不处理跨 Product 引用。

## 11. 来源基线与证据限制

- `Idevance/dev-ai-om` main `964cafaf`（2026-12-23 实读）：DEV-决策-015、技术决策基线登记册 §3/§5、protocol/catalog/README.md、IVP-AI-PM-MCP-001、认知加载策略、Domain Context 契约 V0.1、PC 设计候选、ProjC 输入候选、认知 README。
- `Idevance/ai-pm` 本地检出 `7aa72993`：`crates/pm-application/src/run_context.rs`（`knowledge_refs`/`knowledge_sections` 结构与来源表）。未运行测试，未核对远端分支位置。
- `Idevance/infra` origin/main `172feb92`：`sdk/rust/*/Cargo.toml`（名称与版本）、`services/` 目录、`libs/` 目录、`services/iam-service/openapi.yaml`、`services/api-gateway/openapi.yaml`。本地工作树在分支 `e60c2012`，已核对 `sdk/rust/` 与 origin/main 无差异；其余路径按工作树实读。
- `Idevance/deploy` main `dd3f8fe`：`scenarios/single-node-all-in-one/docker-compose.*.yml` 服务键。
- `Idevance/ai-pm-frontend`：origin/main `12cd413` 的 `package.json`（`vditor ^4.0.1`，与本地分支 `95e46e9` 无差异）；组件检索在本地工作树进行。
- `Idevance/congition` main `3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5`。
- 未访问运行时环境、数据库或部署实例；§7 的「已部署」指 compose 清单声明，不是运行时观测。

## 12. 版本记录

- 2026-12-23 V0.1：依据 DEV-决策-015 §5/D15-7/D15-8 首次形成；现状对照、分层权威、候选对象类型、读取路径候选、`designated` 处置候选、首批条目清单、开放决策 SC-01…SC-09。
- 2026-12-23 V0.1（决策闭环修订）：DEV-决策-018「全按推荐」关闭 SC-01…SC-08（字段集冻结为 pc-catalog 已实现 schema、读取路径 A 主 B 辅、designated 提澄清并阻断、optional 维持、暂不进 Explorer、SC-08 登记 DEV-TASK-129）；SC-09 已完成（6d1d83dc）；拓扑随 DEV-决策-017 P-3 锚点模型（目录住 platform 锚仓库）。状态由 DRAFT 升为决策闭环。
