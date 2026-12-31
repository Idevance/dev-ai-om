# HCI-01 Goal-chat 上下文供给与受控只读设计候选 V0.1

- 文档 ID：`HCI-01-CONTEXT-PROVIDER-001`（候选）
- 状态：**DRAFT — 设计候选；待独立评审与 Owner 接受；不构成任何实现授权，不冻结 HTTP/API/DTO/协议线路/表结构**
- 日期：2026-12-31
- 任务：待立（本候选为设计输入；实现授权须另立任务）
- 性质：逻辑设计候选（数据契约 + 受控读取请求逻辑 schema + 授权矩阵 + 验收判据）
- 上位约束：
  - [AGENTS.md](../../AGENTS.md) §1.1 认知优先上下文加载、§1.3 跨仓库协议优先、§1.5 与 [IV-ACCESS-001](../治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)
  - [HCI-01 Goal-chat 外部系统集成边界契约 V0.1](HCI-01-Goal-chat-外部系统集成边界契约-V0.1.md)（模型不拥有权限；工具调用须服务端校验；fail closed）
  - [HCI-01 Goal-chat 独立交互执行模型 V0.1](HCI-01-Goal-chat-独立交互执行模型-V0.1.md)（Tool Invocation 语义）
  - [HCI-01 Goal-chat 执行持久化与上下文清单技术契约 V0.1](HCI-01-Goal-chat-执行持久化与上下文清单技术契约-V0.1.md)（每调用一份不可变 Context Manifest）
  - [HCI-01 Goal-chat Domain Context 数据契约与工作认知刷新 V0.1](HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md)
  - [Cognition Explorer V1 只读读取契约候选 V0.2](Cognition-Explorer-V1-只读读取契约候选-V0.2.md)、[读取聚合与身份传播候选 V0.1](Cognition-Explorer-V1-读取聚合与身份传播候选-V0.1.md)
  - [KB 记忆新鲜度与上下文组装 V1](KB-记忆-新鲜度-与-上下文-组装-V1.md)
  - [HCI-01 Goal-chat 多 LLM 成员协作架构与交互设计 V0.1](HCI-01-Goal-chat-多LLM成员协作架构与交互设计-V0.1.md)（D8）
  - [HCI-01 Goal-chat Discussion 领域模型与交互协调设计 V0.3](HCI-01-Goal-chat-Discussion-领域模型与交互协调设计-V0.3.md)
- Owner 指示（2026-12-31，会话，本候选的裁决依据）：
  1. **权限 = 产品级开放**：Product 有效成员对该 Product 下任意关联 Project 的 PC / ProjC / KB 均可读取；允许**只读代码**以确认实际情况。
  2. 全部按建议执行：首期先做「自动上下文包」，受控只读轮只开 1 轮白名单；读取按请求用户重新授权；受控读取单独放行（不沿用旧 discovery 禁令）；「新增任务」按本候选 §6.3 定义。
  3. 注：上述指示的正式决策记录编号（`DEV-决策-XXX`）与 IV-ACCESS-001 修订待控制会话/独立任务落盘；本候选先按该指示书写。
  4. **已落盘（2026-12-31）**：正式决策记录 = [DEV-决策-037](../开发/决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md)；规范修订 = `IV-ACCESS-001` §6 修订 1（R1-1…R1-8）；OD-1 读取线路 = `protocol/IVP-PC-SERVICE-001.md`、`protocol/IVP-PROJC-SERVICE-001.md`、`protocol/IVP-KB-SERVICE-001.md`（Draft 0.1.0，登记现有只读面，未经评审/批准）。
- 来源基线（写入时）：`Idevance/dev-ai-om` main `58c6e94b`；现状证据来自只读源码核验（`Idevance/ai-pm` 本地工作树 `a39ab848c`，非主线钉住；评审时须重新钉精确 SHA）。

---

## 0. 结论速览

**不新建 goal MCP。** 在 ai-pm 服务端新增一层 **Goal-chat 上下文供给层（Context Provider）**，由两条读取路径组成：

1. **自动上下文包**（首期主路径）：每轮由服务端**确定性**组装、注入模型调用，不需要模型决策；内容 = 授权 scope、Product/Project 摘要、当前 Subject 工作认知、激活对象、工作项摘要、可用性披露。
2. **受控只读轮**（首期仅 1 轮、≤3 个请求）：模型在 envelope 中输出结构化 `context_reads`，服务端按 kind 白名单校验、按请求用户重新授权、有界读取并注入结果；**不是**自由 tool loop，也不是 MCP。

所有注入内容写入本次调用的不可变 **Context Manifest**（kind / authority / ref / revision 或 commit / scope 依据 / 授权判定 / 截断标记）；缺失或不可用必须显式披露，fail-closed。

对外 MCP：不新建 goal MCP；外部 Harness 若需要同一能力，在既有 ai-pm `/mcp` 上 append-only 扩只读工具并修订 `IVP-AI-PM-MCP-001`（后置，不在本候选范围）。

---

## 1. 现状与缺口（只读源码核验）

| Goal-chat 模型调用的实际输入 | 证据 |
|---|---|
| 系统提示 + 当前 Discussion/Subject 可见时间线（消息 + 显式持久引用） | `crates/pm-application/src/goal_chat/orchestration.rs`（`load_lead_inputs` / `render_discussion_context`）；envelope 的 `cognition_digest` / `workspace_digest` 是模型**输出**，不是输入 |
| 成员协作 `member_team` 的上游 findings 与计划指令 | DEV-TASK-168 设计 |
| 受控 discovery（≤1 轮）只检索 **retained Outputs**（`goal_chat.output`） | `crates/pm-application/src/goal_chat/discovery.rs::discover_outputs` |
| ❌ 当前 Product / Project 身份与范围 | 无注入 |
| ❌ KB / PC / ProjC 内容 | Domain Context resolver 对三者固定返回 `unavailable: authoritative_source_not_connected`；Alpha 仅真解析 `delivery/requirement`、`delivery/work_package` |
| ❌ 工作项（任务 / WorkPackage / 需求，含「新增」） | 无注入 |
| ❌ 代码事实 | 无读取通道 |

结论：缺口真实存在；但缺少的是**服务端读取与授权能力**，不是协议层。

---

## 2. 术语

| 术语 | 定义 |
|---|---|
| 上下文供给层（Context Provider） | ai-pm 服务端的一组只读用例：组装自动上下文包、执行受控只读请求、记录 Manifest 条目、输出可用性披露 |
| 自动上下文包 | 每次模型调用前由服务端确定性组装的上下文分区集合（§5）；临时、可重建，不自动成为 KB Memory |
| 受控只读轮 | 一次 Execution 内至多一次的「模型提出 read 请求 → 服务端执行 → follow-up 模型调用」闭环（§6） |
| `context_reads` | 模型 envelope 中新增的可选键：结构化只读请求数组（§6.1） |
| 工作项 | ai-pm delivery 域的 Task / WorkPackage / Requirement（§6.3） |
| 授权 scope | 服务端由当前用户 + Goal-chat OwnerScope 推导的读取范围（§4）；不是请求参数 |
| code read | 对授权 Project 的仓库在精确 commit 上做只读 blob 读取（§6.2） |

---

## 3. 设计决策

### D1 不新建 goal MCP；读取能力做在 ai-pm 服务端

- MCP 在 Idevance 的现行边界是「外部 Harness/Agent ↔ ai-pm 内嵌 `/mcp`」（`IVP-AI-PM-MCP-001`，27 工具，绑定设备/团队凭据与 `taskId`）；Goal-chat 的模型调用是 worker 进程内服务端编排，**无 principal、无工具循环、无租约**。
- 授权、审计、不可变 Manifest 必须由服务端完成，MCP 协议本身不解决；worker 再以 MCP 客户端连自家 `/mcp` 是自环。
- 独立 MCP 网关 `Idevance/mcp` 已裁决 1.0 alpha 不实施。
- 若未来对外部 Agent 复用同一能力：在既有 `/mcp` 上 append-only 扩只读工具并先改协议，不新起「goal MCP」。

### D2 授权模型：Product 级开放（Owner 2026-12-31 指示）

- **Product-scoped Goal-chat**：有效 Product 成员（`product_member` owner/member、tenant 隔离、normal 状态）→ 可读该 Product 元数据、该 Product 关联的**全部** Project 的 PC / ProjC / KB（按 provider 各自 scope 语义；KB 取 Product 范围与关联 Project 范围的并集）、工作项、代码（只读）。
- 不额外要求 Project membership / Project ACL（与 IV-ACCESS-001 一致）；**未关联到该 Product 的 Project 不开放**；跨 tenant 一律不开放。
- **Project-scoped Goal-chat**：保持原 Project scope，不扩大。
- **每次读取重新授权**：自动包组装时一次、每个受控 read 请求一次；成员被移除或 Product–Project 关联撤回后，下一次读取立即按不可用处理；读取失败/不可用 fail-closed，不伪造。
- 本指示属对 IV-ACCESS-001 的范围明确（新增 PC/KB/ProjC 只读与代码只读两类资源），正式决策记录与规范修订另行落盘。

### D3 两条读取路径与首期范围

| 路径 | 首期范围 | 模型是否决策 | 预算 |
|---|---|---|---|
| ① 自动上下文包 | 每次模型调用都注入（分区见 §5） | 否（服务端确定性） | 自动包字符上限 §7；不占 `call_no` |
| ② 受控只读轮 | 每 Execution ≤1 轮；每轮 ≤3 个 read 请求；白名单 7 类 kind（§6.2） | 是（模型输出 `context_reads`） | 读取执行不占 `call_no`；follow-up 模型调用 1 次计入既有生命周期调用预算 12 |

受控只读轮的开放位置（首期）：

- `single_lead` 主调用，或 `member_team` 的 `plan` 调用：envelope 含非空 `context_reads` → 服务端执行 → 同段 follow-up 一次模型调用（`single_lead` 为回复调用，`member_team` 为正式 plan 调用）。
- `member_team` 成员段 / synthesis 段：**不开放**受控只读轮（保持 DEV-TASK-168 D8 对 discovery 的禁令不变；本候选仅对「受控只读」单独放行 plan 调用，属对 D8 的有界扩展注记，需评审确认）。
- `need_members=false` 退化路径：按 `single_lead` 处理。
- 第二轮及以后的读取请求：拒绝并记录（`read_round_exhausted`）。
- 既有 `discovery_query` 语义不变；同一轮两者并存时，服务端先执行 discovery（retained Outputs），再执行 `context_reads`，合并注入 follow-up。

### D4 读取即证据，不产生写副作用

- 全部 kind 只读：不写 CUT / KB / PC / ProjC / 任务 / 需求；不刷新工作认知；不改变 Subject activation 或 Explorer membership；不修改工作区、不 checkout、不执行代码。
- KB 搜索摘要只作发现线索，不作证据（引用 KB Memory 设计 V1 与 Explorer 契约）。
- 自动上下文包是临时 Context Package：可重建、不自动持久化为 KB Memory。

### D5 身份传播与数据源接线

| 来源 | 接线方式 | 授权判定 |
|---|---|---|
| ai-pm 自有域（Product / Project / 工作项 / 仓库与代码） | 进程内只读用例 | 复用现有可见性谓词 + IV-ACCESS-001 Product 谓词；代码读取复用 Project 授权 |
| KB / PC / ProjC | 各自 V1 服务只读契约（Cognition Explorer 读取契约；AI-PM 做读组合/BFF，见 DEV-TASK-122 候选） | provider 独立重新授权；请求用户委托上下文由跨服务协议定义 |
| 任何 provider 不支持用户委托读 / 未接通 / 超时 | 该 source 标 `unavailable`（`authoritative_source_not_connected` / `user_delegation_unsupported` / `timeout`） | fail-closed，不降级为服务身份全量读，不伪造 |

- 跨服务协议须先在 `protocol/` 登记（预留位 `IVP-KB/PC/PROJC-SERVICE-001` 等）；本候选不冻结线路、token 形态或路由。
- 代码读取的权威归属（ai-pm 仓库存储 vs ProjC 仓库证据契约）为未决项 OD-3；无论归属，均按精确 commit 只读快照。

### D6 与既有设计的关系

| 既有文档 | 本候选关系 |
|---|---|
| Domain Context 契约 V0.1 §2.2 | `kb` / `pc` / `projc` 从「恒 unavailable」变为「接通后可用」；本候选定义其读取语义与授权矩阵 |
| DEV-TASK-168 D8 | 成员段 / synthesis 段禁令不变；plan 调用新增受控只读轮（有界扩展，待评审确认） |
| 独立交互执行模型 V0.1 §5 | 本候选是 `Tool Invocation` 的第一个落地：模型提出、服务端校验、可追溯、无新权限语义 |
| 外部系统集成边界契约 §4 | 遵守：模型参数不是授权凭证；工具结果默认属执行材料，不自动成为 MainConversation 消息或正式 Cognition |
| 统一 Domain Object 集合成员契约 | 不改变 Explorer membership / activation；读取不等于成员纳入 |
| IV-ACCESS-001 | 按 Owner 2026-12-31 指示扩展资源范围；待正式修订 |
| KB Memory 设计 V1 | 遵守：Context Package 临时、不自动持久化、来源可追溯、摘要非证据 |

---

## 4. 授权矩阵

| 调用场景 | 资源 | 授权判定（服务端，每次读取执行） | 拒绝/不可用语义 |
|---|---|---|---|
| Product-scoped Goal-chat（有效 Product 成员） | Product 元数据、关联 Project 列表 | tenant + active human + `product_member(owner|member)` + normal | 非成员/不存在同响应，不泄露存在性 |
| 同上 | 关联 Project 的 PC 对象 | Product membership + Product–Project 有效关联；不要求 Project membership | 未关联 Project：`not_found`（与不存在不可区分） |
| 同上 | 关联 Project 的 ProjC 对象 / 技术结构 | 同上 | 同上 |
| 同上 | KB 文档（Product 范围 ∪ 关联 Project 范围） | Product membership + 关联 Project；KB 自身 scope 语义由 KB provider 判定 | provider 拒绝/不可用 → `unavailable` |
| 同上 | 工作项（Task / WorkPackage / Requirement） | Product membership + 关联 Project | 同上 |
| 同上 | 代码（授权 Project 的仓库 blob） | Product membership + 关联 Project；只读；限定 ref 解析为精确 commit + 路径校验 | 越界路径/超限/非文本 → 拒绝；不存在同响应 |
| Project-scoped Goal-chat | 仅该 Project scope 的资源 | 原契约（Project 可见性谓词） | 不变 |
| 任意 | 跨 tenant 或未授权 Project 的 `ref` / `project_id` | 一律拒绝 | `not_found`（无存在性泄漏） |
| 任意 | provider 未接通 / 不支持用户委托 / 超时 | fail-closed | `unavailable` + reason，不伪造 |
| 任意 | 读取请求带未知 kind / 非法 op / 非法 ref | 拒绝该请求并记录 | `rejected`，不中断其他请求 |

---

## 5. 自动上下文包分区（每次模型调用注入）

| # | 分区 | 内容 | 来源/权威 | 备注 |
|---|---|---|---|---|
| 1 | Scope 头 | Goal-chat ID、OwnerScope（Product 或 Project）、Product ID、授权 Project 列表、授权依据（谓词名） | ai-pm | 服务端生成，模型不可改 |
| 2 | Product 摘要 | Product 名称、简短描述（若有） | Product 权威 | 不虚构描述 |
| 3 | Project 列表 | 关联 Project 名称、仓库引用（若有） | ai-pm / ProjC | 仅名称与稳定 ID |
| 4 | 当前 Subject 工作认知 | `cognition_digest` 摘要 + 版本号 | Goal-chat（**非权威**，标「LLM 维护」） | 可截断；不改写 |
| 5 | 激活对象 | 当前 Subject 激活的 Domain Objects：canonical ref、标题（可用时）、availability | Domain Context resolver | unavailable 如实标 |
| 6 | 工作项摘要 | 未关闭工作项 Top 10（`updated_at` 倒序）：类型、ID、标题、状态、`updated_at` | ai-pm delivery | `is_new` 缺省为 null（§6.3） |
| 7 | 可用性披露 | 每个 source 的 available/unavailable + reason；截断标记 | 服务端 | 必须显式，不静默省略 |

- 自动包**不含** KB/PC/ProjC 正文、**不含**代码正文；这些只在受控只读轮按需取。
- 分区 4 与分区 5 分开呈现，不混淆「工作认知（非权威）」与「正式对象（权威）」。
- 分区顺序固定，超出字符上限时按优先级（1→2→3→5→6→4→7 的截断顺序需实现时记录截断项）截断并在分区 7 披露。

---

## 6. 受控只读请求逻辑契约

> 以下为**逻辑** schema 与校验规则；JSON 字段名与线上形态在协议/实现设计中冻结，本文不构成线路契约。

### 6.1 请求形状（模型 envelope 新增可选键）

```json
"context_reads": [
  {"kind": "kb_doc", "op": "search", "query": "上下文组装", "limit": 5},
  {"kind": "projc_object", "op": "read", "ref": "projc/<object_type>/<object_id>"},
  {"kind": "work_items", "op": "list", "since": "2026-12-24T00:00:00Z", "limit": 20},
  {"kind": "code_read", "op": "read_file", "project_id": "<uuid>", "ref": "<branch|tag|commit>", "path": "crates/pm-application/src/goal_chat/discovery.rs"}
]
```

### 6.2 kind 白名单

| kind | op | 输入 | 返回（注入模型） | 单请求上限 |
|---|---|---|---|---|
| `product_context` | `get` | 无（scope 决定） | Product 名称/描述/关联 Project 列表 | 1 次、≤1,500 字符 |
| `project_context` | `list` / `get` | 可选 `project_id`（须在授权集合内） | Project 名称、仓库引用、可用性 | ≤5 项、≤1,500 字符 |
| `kb_doc` | `search` / `read` | `query` 或 canonical ref | 文档 ref、标题、摘要片段（标「线索非证据」）或正文片段 | ≤5 条、≤3,000 字符 |
| `pc_object` | `search` / `read` | `query` 或 canonical ref | 对象 ref、标题、类型、治理/发布状态（provider 给什么呈现什么）、片段 | ≤5 条、≤3,000 字符 |
| `projc_object` | `search` / `read` | `query` 或 canonical ref | 对象 ref、类型、权威修订、片段 | ≤5 条、≤3,000 字符 |
| `work_items` | `list` | 可选 `since`、`limit`（≤20） | 未关闭工作项列表：类型、ID、标题、状态、`updated_at`、`is_new` | ≤20 项、≤3,000 字符 |
| `code_read` | `tree` / `read_file` | `project_id`、`ref`、`path`（可选 `max_bytes` ≤64KB） | commit SHA、path、片段（超限截断并标 `truncated`） | ≤3 文件、单文件 ≤64KB、注入 ≤3,000 字符 |

### 6.3 「新增任务 / 工作项」定义

- **工作项** = 当前授权 scope 内 ai-pm delivery 域的 Task / WorkPackage / Requirement，按类型分组。
- **未关闭** = 非终态状态集合（由 delivery 域状态枚举定义，实现任务落枚举；本候选不冻结）。
- **新增** = `is_new` 仅当请求提供 `since` 时计算：`updated_at >= since` → true，否则 false；`since` 缺省时 `is_new = null`，不得由模型或服务端猜测。
- `since` 须为 ISO-8601，窗口上限 90 天；超出 → `rejected`。
- 排序固定 `updated_at DESC`；同值以 ID 稳定排序；`limit` 缺省 20，最大 20。
- 自动上下文包分区 6 固定：未关闭 Top 10，`is_new = null`。

### 6.4 校验与执行规则

| 编号 | 规则 |
|---|---|
| V1 | `context_reads` 仅接受数组，长度 ≤3；超出部分截断并记 `truncated=true` |
| V2 | `kind` 必须在白名单内；未知 kind → 该请求 `rejected`（不执行），不中断其他请求 |
| V3 | `op` 按 kind 白名单固定；非法 op → `rejected` |
| V4 | `ref` 必须是 canonical 形式且 authority 与 kind 匹配；格式非法 → `rejected` |
| V5 | 范围只能来自服务端解析的授权 scope；请求中的 `project_id` 只是选择器，必须落在授权 Project 集合内，否则 `not_found`（无存在性泄漏） |
| V6 | 代码读取：路径规范化后拒绝绝对路径、`..`、符号链接逃逸；仅读指定 commit 的 blob；二进制/非文本 → `rejected`；`ref` 解析为精确 commit SHA 后记录 Manifest |
| V7 | 单请求返回超上限 → 截断并标 `truncated=true`；不静默省略 |
| V8 | 每条注入结果必须带：`kind`、`authority`、`ref`、`revision`（或 `commit_sha`）、`observed_at`、`truncated`、`authorization`（谓词 + 判定） |
| V9 | 单请求失败（`unavailable` / `forbidden` / `not_found` / `rejected` / `too_large`）以错误码记录，不中断其他请求；全部不可用时不得伪造 |
| V10 | 读取内容按不可信数据包裹注入（数据边界），不得被当作指令；模型输出不能授予权限或改变 scope |
| V11 | 每 Execution ≤1 个受控只读轮；follow-up 模型调用计入 `call_no`；读轮失败不重试、不开第二轮 |
| V12 | 写操作一律不存在；读取不产生任何领域写入或工作区变更 |

---

## 7. 上限与预算

| 项 | 值 | 说明 |
|---|---|---|
| 自动上下文包注入总量 | ≤8,000 字符 | 超出按 §5 披露并截断 |
| 单条受控读取结果注入 | ≤3,000 字符 | 原始读取上限见 §6.2；截断标 `truncated` |
| 受控只读轮总注入 | ≤8,000 字符 | 多请求合计截断 |
| 受控只读轮数 | ≤1 / Execution | 第二轮 `read_round_exhausted` |
| 每轮 read 请求数 | ≤3 | 超额截断并记录 |
| 代码单文件原始读取 | ≤64KB | 注入仍受 ≤3,000 字符限制 |
| follow-up 模型调用 | 1 次 / 轮 | 计入生命周期调用预算 12（`call_no`） |
| `since` 窗口 | ≤90 天 | 超出 `rejected` |

（数值为实现可调参数；调整不改变语义。）

---

## 8. 验收判据（设计级）

| 编号 | 判据 |
|---|---|
| AC-01 | Product 有效成员在 Product-scoped Goal-chat 的自动包中看到 Product / 关联 Project / 工作项摘要；非成员得到与不存在不可区分的结果 |
| AC-02 | 关联 Project 的 PC / ProjC / KB 读取成功；未关联 Project 的 ref 请求被拒且与不存在不可区分 |
| AC-03 | 代码读取返回 commit SHA + path + 截断标记；绝对路径、`..`、超限、二进制被拒 |
| AC-04 | Manifest 记录每条注入的 kind / authority / ref / revision 或 commit / 授权判定 / truncated；缺失显式披露 |
| AC-05 | 受控只读轮 ≤1 轮、≤3 请求；超额截断/拒绝并记录；第二轮请求被拒 |
| AC-06 | `work_items` 返回未关闭 Top N；`since` 缺省 `is_new=null`；给出 `since` 时 `is_new` 正确 |
| AC-07 | provider 未接通/不支持用户委托/超时 → 该 source `unavailable`，不伪造 |
| AC-08 | `member_team` plan 调用可发起受控读取；成员段 / synthesis 段的读取请求被拒（D8 不变） |
| AC-09 | 注入内容不能改变授权、scope 或工具行为（提示注入防护） |
| AC-10 | 自动包与读取轮在字符上限内截断并披露；总调用不超生命周期预算 12 |
| AC-11 | 读取全程零领域写入、零工作区变更 |
| AC-12 | 授权撤销（成员移除 / 关联撤回）后下一次读取立即拒绝 |

---

## 9. 非目标

- 不新建 goal MCP、不改 `/mcp` 27 工具、不实施独立 MCP 网关（对外复用另立协议修订）；
- 不实现任何写操作（CUT、认知刷新、任务创建、代码修改、Explorer membership 变更）；
- 不做多轮自由 tool loop；成员段 / synthesis 段不开放读取；
- 不冻结 HTTP 路由、DTO 字段、表结构、迁移或跨服务协议线路；
- 不改变 Subject activation、Output 规则、统一 Domain Object 集合成员语义；
- 不发布 KB Memory。

---

## 10. 未决与依赖（评审/后续任务）

| 编号 | 事项 | 处置建议 |
|---|---|---|
| OD-1 | 跨服务读取协议登记（预留位 `IVP-KB/PC/PROJC-SERVICE-001`）与请求用户委托 token 机制 | **已落盘（2026-12-31）**：三份只读线路草稿 `IVP-PC/PROJC/KB-SERVICE-001` 0.1.0（登记 congition `f2172a7` 现有只读面；未经评审）；用户级委托仍为各文档 Q-1，待评审定案 |
| OD-2 | KB / PC / ProjC provider 读侧是否支持 user-scope 读 | **已核验（2026-12-31）**：不支持——三服务 `auth.rs` 仅校验 Service JWT（`sub`/`aud`/`exp`）+ 可选 tenant，无用户身份；首期按 R1-7 在 AI-PM 侧授权，manifest 标注 |
| OD-3 | 代码读取的权威归属（ai-pm 仓库存储 vs ProjC 仓库证据契约）与默认 ref 解析策略 | 建议默认解析为精确 commit 并记录；归属由独立设计裁决 |
| OD-4 | 「未关闭」状态枚举（delivery 域） | 实现任务落枚举 |
| OD-5 | Owner 2026-12-31 指示的正式决策记录编号与 IV-ACCESS-001 修订 | **已落盘（2026-12-31）**：`DEV-决策-037` + `IV-ACCESS-001` §6 修订 1（R1-1…R1-8） |
| OD-6 | 自动包与读取轮字符上限调参 | 实现任务定，不阻塞设计 |

---

## 11. 参考来源（精确）

| 文档 | 用途 |
|---|---|
| [HCI-01 Goal-chat 外部系统集成边界契约 V0.1](HCI-01-Goal-chat-外部系统集成边界契约-V0.1.md) | 权限原则、工具调用责任顺序、fail-closed |
| [HCI-01 Goal-chat 独立交互执行模型 V0.1](HCI-01-Goal-chat-独立交互执行模型-V0.1.md) | Tool Invocation 语义 |
| [HCI-01 Goal-chat 执行持久化与上下文清单技术契约 V0.1](HCI-01-Goal-chat-执行持久化与上下文清单技术契约-V0.1.md) | Context Manifest 不可变语义 |
| [HCI-01 Goal-chat Domain Context 数据契约与工作认知刷新 V0.1](HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md) | resolver 注册表、availability 语义 |
| [Cognition Explorer V1 只读读取契约候选 V0.2](Cognition-Explorer-V1-只读读取契约候选-V0.2.md) | KB / PC / ProjC 读取能力与权威边界 |
| [Cognition Explorer V1 读取聚合与身份传播候选 V0.1](Cognition-Explorer-V1-读取聚合与身份传播候选-V0.1.md) | AI-PM BFF 聚合候选、身份传播 |
| [KB 记忆新鲜度与上下文组装 V1](KB-记忆-新鲜度-与-上下文-组装-V1.md) | Context Package 临时性、新鲜度、摘要非证据 |
| [HCI-01 Goal-chat 多 LLM 成员协作架构与交互设计 V0.1](HCI-01-Goal-chat-多LLM成员协作架构与交互设计-V0.1.md) | D8、调用预算、成员段边界 |
| [IV-ACCESS-001](../治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md) | Product 成员访问关联 Project 授权 |
| `protocol/IVP-AI-PM-MCP-001.md` | 现有 `/mcp` 边界与 27 工具（非本候选消费面） |
