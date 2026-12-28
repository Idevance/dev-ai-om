# IVP-AI-PM-KB-CUT-001 — AI-PM ↔ KB 服务 CUT 线路集成契约（KB 边界传输绑定）

- 状态：**已批准（Approved，2026-12-28 Owner 批准；[DEV-决策-033](../docs/开发/决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md) D33-1）**——经独立评审 DEV-REVIEW-149（APPROVE WITH CHANGES）+ 修订轮 1（0.1.1）+ DEV-REVIEW-150 定向复核（APPROVE，首轮发现全部 CLOSED）后升入本状态；**Active 仍待 §13 ②–④**（KB 服务实现、双边符合性验证、Owner 验收）；**不构成实现授权**（实现须另授权任务）；不得据本记录的 TBD 或示例臆造未定义的线路行为
- 版本：`0.1.1`
- 创建/更新日期：`2026-12-28`
- 提供方负责人：KB 服务 = `Idevance/congition`（`kb-service` 尚未建立；预留/提交两侧）; AI-PM = `Idevance/ai-pm`（回调接收/Task 请求接收两侧）；具体责任人 TBD
- 消费方负责人：AI-PM（作为 KB 预留/提交的调用方）；KB 服务（作为回调与 Task 请求的调用方）
- 协议类型：API（HTTP/REST 请求/响应 + Webhook 式终态回调）
- 传输方式/绑定：HTTP/1.1（及以上），JSON（UTF-8）；无消息总线、无流式通道
- 参与程序：`Idevance/congition` 中的 KB 服务（未来，`kb-service` 不存在）；`Idevance/ai-pm`（CUT 分发与回调接收面）；二者部署边界分离
- 规范机器可读模式：TBD（本版本只冻结行为与字段语义；JSON Schema 制品随实现任务建立）
- 相关决策/需求/任务：[CUT 协议基线 V1](CUT-PROTOCOL-BASELINE-V1.md)（`IVP-AI-PM-COGNITION-CUT-001`，行为父协议）；[IVP-AI-PM-PC-CUT-001](IVP-AI-PM-PC-CUT-001.md)（Approved 0.1.1——**形状判例**，本记录复用其形状、不改其状态与内容）；[IVP-AI-PM-PROJC-CUT-001](IVP-AI-PM-PROJC-CUT-001.md)（Approved 0.1.0——同族形状判例）；[KB V1 服务设计基线](../docs/认知/KB-V1-设计-基线.md)（Owner 已确认设计方向；实现契约待确定）；[KB / PC / ProjC 独立重构架构基线 V1](../docs/认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)；[DEV-TASK-180](../docs/开发/任务/DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md)（Issue [#73](https://github.com/Idevance/dev-ai-om/issues/73)）；[DEV-REVIEW-149 独立评审报告](../result/DEV-TASK-180/DEV-REVIEW-149-独立评审报告-2026-12-28.md)（修订轮 1 依据）；[DEV-REVIEW-150 独立评审复核报告](../result/DEV-TASK-180/DEV-REVIEW-150-独立评审复核报告-2026-12-28.md)（定向复核 APPROVE 依据）；[DEV-决策-033](../docs/开发/决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md)（D33-1 Owner 批准）；TB-002（服务间认证）、TB-004（平台 Bootstrap）、[DEV-决策-015](../docs/开发/决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md)（D15-4 禁环境绝对 URL）
- 来源基线（起草时实读，`Idevance/dev-ai-om` main `e48f5358`）：CUT 基线 blob 实读于 `e48f5358`；PC CUT 0.1.1 与 ProjC CUT 0.1.0 实读于 `e48f5358`；`Idevance/congition/main@f8b748b2f7d07122db90796da9021b016a9e2cf8`（只读参照：4 crate，无 `kb-service`，无 CUT SDK）；`Idevance/ai-pm/master@a47db0d5`（只读参照：无 CUT 代码；与 `05cbe10f` 间仅 PR #88 的 `team_llm_catalog` 两个文件变化）
- 起草者：DEV-TASK-180 WP-A 执行会话（设计候选稿）

**本记录与父协议及同族记录的关系。** [CUT Protocol Baseline V1](CUT-PROTOCOL-BASELINE-V1.md) 是 Owner 已确认的**行为基线**，本记录不得改变。本记录只解决 CUT 基线 §14 的线路级 TBD 中**适用于 KB 边界的部分**：传输形态、端点、鉴权链、请求/payload 摘要规范化、幂等线路、回调线路与重试、错误模型、长期非终态支持、Task 请求线路与凭证管理面。**PC 记录（0.1.1，Approved）与 ProjC 记录（0.1.0，Approved）不被修改、不被引用条款替代**：本记录按同族纪律——另立记录、复用形状、不改其状态/内容。

## 1. 目的与边界

### 1.1 解决的问题

AI-PM 把一条经用户确认的 CUT 分发给 KB（知识库）时，双方需要一条可独立实现、可独立验收的线路：预留请求身份 → 提交冻结 payload（先持久化后 ACK）→ KB 独立决策 → 终态回调（先持久化后回调、幂等重发）→ KB 按需请求 AI-PM 创建 Task。本记录把这条线路的传输、端点、鉴权、schema、幂等、错误、超时与一致性核对项登记为协议记录。

### 1.2 范围

- **范围内（KB 边界四个操作）：**
  1. 预留（Reserve）：AI-PM → KB；
  2. 提交（Submit）：AI-PM → KB；
  3. 终态回调（Callback）：KB → AI-PM；
  4. KB 发起 Task 请求（Task Request）：KB → AI-PM。
- **范围外：**
  - CUT 行为语义（确认/冻结/三服务独立决策/终态含义）——归 CUT 基线 §2–§13；
  - PC 边界（`IVP-AI-PM-PC-CUT-001` 管辖）与 ProjC 边界（`IVP-AI-PM-PROJC-CUT-001` 管辖）；
  - KB 读取侧（查询/检索读取）——归未来 `IVP-KB-SERVICE-001`（目录 §3 位置预留），与本记录无关；
  - KB 领域内部处理（KB Writer 与 FIFO 队列、RoomKit 文件工具、Markdown 语料、TOC/INDEX 维护、Git commit 与每分钟 push、CUT 整理决策）——归 [KB V1 服务设计基线](../docs/认知/KB-V1-设计-基线.md) 与实现任务；
  - 运行存储技术选型（本记录只规定**必须持久化什么与持久化顺序**，不选型；KB V1 明确不要求 PostgreSQL）；
  - AI-PM 内部分发编排（三服务扇出、逐服务跟踪的内部实现）。
- **领域对象负责人：** CUT 身份/内容生命周期、用户确认记录、分发跟踪、Task 身份与生命周期 = AI-PM；KB 知识 Document 及其 Markdown/Git 历史、KB 整理决策、KB 处理生命周期与运行记录 = KB 服务；本协议的线路语义（路由、字段、错误形态、重试参数）由各侧提供方拥有（KB 侧语义随 KB 服务实现评审冻结）。
- **权威事实来源：** 行为语义 = CUT 基线（`Idevance/dev-ai-om`）；KB 域内不变量 = KB V1 服务设计基线（Owner 已确认设计方向）；线路语义 = 本记录。规范描述与将来实现不一致时，以双方共同评审后的协议修订为准，不得悄悄把代码当作已批准协议（AGENTS §1.3）。

## 2. 参与方与信任边界

| 参与方 | 角色 | 仓库 | 进程/部署 | 所有权 |
|---|---|---|---|---|
| AI-PM | 预留/提交调用方；回调与 Task 请求的接收提供方 | `Idevance/ai-pm` | AI-PM 服务部署边界 | CUT 身份/冻结/摘要、分发跟踪状态、Task 创建权威与生命周期、回调接收与幂等仲裁 |
| KB 服务 | 预留/提交提供方；回调与 Task 请求调用方 | `Idevance/congition`（`kb-service` 尚未建立，DEV-TASK-180 WP-D） | KB 服务部署边界（与 AI-PM 分离） | 请求 UUID 签发、提交持久化与 ACK、KB 领域决策（是否吸收为可复用知识）、KB Markdown/Git 事实、终态记录与回调投递、Task 请求意图 |

信任边界要点：

- **请求 UUID 是选择器，不是授权。** 持有某个 `request_uuid` 不授予任何权限；每侧操作的许可完全由服务端对调用方凭据的独立验证决定（§6）。未知/不属于该调用方上下文的资源一律按「不存在」拒绝，不得泄露存在性差异（防探测；对齐 IVP-AI-PM-MCP-001 §2 同款纪律）。
- **每个方向独立认证。** AI-PM 调 KB 时，KB 校验 AI-PM 的 Service JWT（`aud=<KB 服务受众>`）；KB 调 AI-PM 时，AI-PM 校验 KB 的 Service JWT（`aud=<AI-PM 受众>`）。凭据获取走平台 token-service（TB-002），双方不自建铸造/续期。
- **租户上下文以 AI-PM 供给的线路字段为权威传输上下文**（§5.1/§5.2 的 `tenant_id`），KB 服务端必须校验其与预留记录及自身服务租户配置的一致性；**KB V1 设计基线未定义租户语义**——KB 侧租户模型与许可租户配置属 KB 服务设计议题（§14 Q-2），本记录只按同族形状承载 AI-PM 权威的不透明 `tenant_id`，不私定 KB 域内租户语义。
- **CUT 确认不迁移人类权限。** 本协议是服务间机器通道：任何一方不得借线路字段冒充人类决策主体。按 CUT 基线 §8.1，CUT 确认即用户对认知服务评估与独立处理的授权；**KB 不得在提交关口另加通用人工确认关口**；KB 的自治整理（创建/更新/拆分/丢弃/请求 Task）完全在 KB 域内执行（KB V1 §6）。
- 未知项：TLS 终止位置与证书要求、部署拓扑（单机/跨机）——TBD（§14 Q-6 同族口径，随部署任务核定）。

## 3. 交互生命周期

- **发起方：** 预留与提交由 AI-PM 发起；回调与 Task 请求由 KB 发起。无服务端主动推送通道（回调是 KB 对 AI-PM 的显式 HTTP 调用，不是订阅/推送）。
- **交互类型：** 四个操作均为 HTTP 请求/响应命令；单个请求同步返回。
- **接收/完成语义：**
  - 预留：响应即完成（UUID 已持久分配）。
  - 提交：**先持久化后 ACK**（CUT 基线 §6.1）；ACK 表示 KB 已持久接管请求（AI-PM 跟踪态 = `submitted`），不表示 KB 已决定吸收或处理完成。KB 对同一 UUID 的重交按 §8.2 幂等仲裁，ACK 响应携带请求**当前**状态（含终态重放，见 §5.2）。
  - 回调：**先持久化终态后回调**（CUT 基线 §9 规则 1）；AI-PM ACK 表示已幂等记录该终态；KB 收到 ACK 前按 §8.3 重发。
  - Task 请求：AI-PM **先持久创建 Task 后响应**（对齐 CUT 基线 §11.1「首次请求创建一个 Task 并返回其 Task ID」）；响应携带 `task_ref` 才算成功。
- **操作身份：** `request_uuid`（KB 签发，标识一次 KB 侧逻辑消费请求）；`reservation_key`（AI-PM 签发，仅用于预留操作的幂等重放，见 §8.1，不是请求身份）；`source_request_id`（KB 签发，标识一次逻辑 Task 创建请求）；`callback` 无独立身份，以 `request_uuid` + 终态值二元组仲裁。
- **异步性：** 提交后的 KB 域内处理时长不受本协议约束（可长期停留 `submitted`，§9.3）；AI-PM 不查询处理进度——本协议**刻意不定义**进度/状态查询端点（依据 CUT 基线 §7「AI-PM 不需要 processing 状态」，避免诱导 AI-PM 管理服务内部进度；丢失 ACK 的恢复手段是幂等重交，不是查询）。
- **取消：** 本协议无取消语义。CUT 是一次性不可变工作项（CUT 基线 §3.3）；已提交请求不可撤销，终态不可重开。预留未使用即自然过期（§8.1）。

## 4. 传输方式与端点

- **服务发现/基础地址（占位符；环境绑定值属部署配置，不入协议正文——D15-4）：**
  - KB 侧基址：`<KB_SERVICE_BASE_URL>`（部署配置；KB 服务上线前不存在）。
  - AI-PM 侧基址：`<AI_PM_BASE_URL>`（部署配置）。
  - 基址不含版本段；版本承载于请求体 `contract_version` 字段（§10）。
- **方法/路由（KB 边界；路由按服务分侧命名 `/kb` 后缀）：**

| 操作 | 方向 | 方法与路由 |
|---|---|---|
| 预留 | AI-PM → KB | `POST <KB_SERVICE_BASE_URL>/v1/cut/reservations` |
| 提交 | AI-PM → KB | `POST <KB_SERVICE_BASE_URL>/v1/cut/submissions` |
| 终态回调 | KB → AI-PM | `POST <AI_PM_BASE_URL>/v1/cut/callbacks/kb` |
| Task 请求 | KB → AI-PM | `POST <AI_PM_BASE_URL>/v1/cut/task-requests/kb` |

  路由与 PC 边界（`/v1/cut/callbacks/pc`、`/v1/cut/task-requests/pc`）及 ProjC 边界（`/projc` 后缀）**互不复用**：AI-PM 侧按 `/kb` 后缀路由到 KB 边界的处理面。
- **内容类型/序列化/编码：** `application/json; charset=utf-8`；请求/响应体均为单个 JSON 对象；字段名区分大小写。
- **连接与分帧：** 每请求独立、无连接状态；无心跳、无流式分帧。
- **负载限制：**
  - CUT payload 规范化字节（§5.6）≤ **1 MiB**（1,048,576 字节；对齐 KB V1 §11.1 单文件硬上限——CUT 派生的 Markdown 内容受同一 1 MiB 上限约束，超限 payload 无法落入 KB 语料约束）。
  - 提交请求体整体 ≤ 1.25 MiB（payload 上限 + 信封余量）；超限 413 `PAYLOAD_TOO_LARGE`。
  - 预留/回调/Task 请求/全部响应体 ≤ 64 KiB。
- **环境特定配置：** 双向基址、token-service 地址、受众字面量、预留时效、告警通道——均为部署配置值，本记录只出现占位符。
- **TLS/服务身份：** 跨机部署必须 TLS；单机部署的最小传输保护、证书与服务身份预期——TBD（随部署任务）。
- **网络故障/连接重置：** 无状态请求/响应；调用方按 §8 判定可重试性，不得凭 5xx/超时推断写操作已生效或未生效；「是否已提交」的唯一判定手段是同 UUID 同 payload 幂等重交（§8.2）。

## 5. 线路契约

所有请求体必含 `contract_version` 字段（当前 `"1.0"`，string，必填；JSON 对象无序，不要求其为物理首字段）。请求信封中的**未知字段一律拒绝**（`VALIDATION_FAILED`，400）——信封完全由本记录定义，从严利于互操作调试；`payload` 对象内部对 KB 不透明，其内部字段不受本规则约束（由 §5.6 规范化与摘要完整性约束）。响应 MAY 携带本记录未列出的附加字段，消费方必须容忍未知响应字段。

### 5.1 预留（AI-PM → KB）

请求：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `reservation_key` | string | 是 | 否 | AI-PM 生成的 UUIDv4（小写连字符形），**在首次尝试前持久化**；幂等重放键（§8.1）；AI-PM 必须为每个 (CUT, 目标服务) 组合生成独立 key，绝不跨服务复用 |
| `tenant_id` | string | 是 | 否 | 租户标识（AI-PM 权威上下文；格式 = AI-PM 租户标识线路形态，本记录按不透明 string 承载；KB 域内租户语义见 §2/§14 Q-2） |

响应（200）：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `request_uuid` | string | 是 | 否 | **KB 生成的 UUIDv4**（小写连字符形），本次 KB 侧消费请求的唯一身份；幂等重放时返回**同一** UUID |
| `service` | string | 是 | 否 | 恒 `"kb"`（自标识，防错路由） |
| `expires_at` | string | 是 | 否 | 预留绝对过期时刻，RFC 3339 UTC（`YYYY-MM-DDTHH:mm:ss.sssZ`）；过期后服务拒绝向该 UUID 提交（CUT 基线 §5） |

- 预留时效：KB 服务配置项，默认 **15 分钟**，许可区间 [1 分钟, 24 小时]；绝对时刻随响应下发，调用方不得自行推算。
- 未使用且已过期的预留可被 KB 清理；一旦请求被持久提交，其身份与请求记录**永不被预留清理删除**（CUT 基线 §5）。

### 5.2 提交（AI-PM → KB）

请求：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `request_uuid` | string | 是 | 否 | 预留返回的 UUID |
| `tenant_id` | string | 是 | 否 | 必须与该 UUID 预留时的 `tenant_id` 一致，否则 `VALIDATION_FAILED` |
| `payload_digest` | string | 是 | 否 | `sha256:` + 64 位小写十六进制；对 `payload` 规范化字节（§5.6）的 SHA-256；AI-PM 在确认冻结时计算一次（CUT 基线 §3.2 步骤 6）并对三服务提交同一值 |
| `payload` | object | 是 | 否 | 完整冻结 CUT payload（JSON 对象）；KB 按域内规则解释其内容；其内部结构归 CUT payload 内容模型（跨边界议题 AMP-1），本记录只约束：可解析为 JSON 对象、可按 §5.6 规范化、规范化字节 ≤ 1 MiB |

响应（200，先持久化后返回）：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `request_uuid` | string | 是 | 否 | 与请求一致 |
| `state` | string | 是 | 否 | 请求当前状态：`submitted` / `accepted` / `discarded` / `failed`（终态重放场景，CUT 基线 §6.2） |
| `payload_digest` | string | 是 | 否 | 回显已持久化的摘要 |
| `received_at` | string | 是 | 否 | 首次持久接收时刻，RFC 3339 UTC（重放返回原值，不刷新） |
| `terminal` | object | 终态时 | 是 | `state` 为终态时必填：`{outcome, decided_at, evidence}`，语义与 §5.3 回调一致（摘要级重放；完整证据已随回调交付） |

处理顺序（规范，CUT 基线 §6.1）：① 校验 UUID 是有效未过期预留（且租户一致）→ ② 校验请求与 payload 摘要（§5.6 重算比对）→ ③ 持久化请求身份 + payload + 摘要 → ④ 返回 ACK。任何一步失败不得持久化、不得 ACK。

### 5.3 终态回调（KB → AI-PM）

请求：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `service` | string | 是 | 否 | 恒 `"kb"` |
| `request_uuid` | string | 是 | 否 | 原提交 UUID |
| `outcome` | string | 是 | 否 | `accepted` / `discarded` / `failed`（CUT 基线 §8 语义；线路不新增状态） |
| `decided_at` | string | 是 | 否 | KB 持久化终态的时刻，RFC 3339 UTC |
| `git_commit_sha` | string | `accepted` 必填，否则禁止 | 是 | 算法标记的完整 commit OID（`sha1:` 或 `sha256:` 前缀 + 十六进制）；指向 KB 权威仓库中包含该 CUT 更新的提交（KB V1 §6.2/§11：每个 CUT 至多一个知识 commit，commit message 含完整 CUT ID——属 KB 域内约束，线路只承载 sha） |
| `changed_paths` | array[string] | `accepted` 必填 | 是 | **诊断性定位清单（KB 仓库相对路径）**；`git_commit_sha` 为权威定位证据。KB 输出约定：`/` 分隔、相对、无 `.`/`..`/反斜杠/NUL；建议 1–200 项，超 200 项时填字典序前 200 项并置 `paths_truncated=true`。**AI-PM 接收规则（DEV-REVIEW-149 KB-MAJOR-1 修订）**：清单条目仅作诊断——对不符合路径语法、非常规字符、大小写近似或超长的条目，AI-PM 做净化/截断/丢弃并记录告警，**不得以路径语法拒绝整个 `accepted` 回调**；清单为空亦不构成拒绝（缺失 `changed_paths` 字段仍按 C-26 拒绝） |
| `paths_truncated` | boolean | `accepted` 必填 | 是 | `true` = `changed_paths` 因上限截断、非完整清单；完整变更集恒以 `git_commit_sha` 指向的提交为准；非 `accepted` 回调缺省 |
| `reason` | string | `discarded`/`failed` 必填 | 是 | 简明结论（≤ 500 字符；`failed` 的 reason 必须是终局性判定的可诊断描述；临时性失败永不产生本回调） |

**KB 边界无锚点/Project 维度（与 PC / ProjC 的差异，显式定案）：** KB V1 使用**单一独立 KB Git 仓库**（KB V1 §3），没有按 Product 或 Project 划分的锚点拓扑；因此本回调**不定义** `anchor_kind`/`anchor_id`（PC 边界字段）或 `project_id`（ProjC 边界字段）。`accepted` 的定位证据仅为 `git_commit_sha`（权威）+ `changed_paths`（诊断性）；任何其他字段（包括误带的 `anchor_*`/`project_id`）因信封未知字段规则被 400 `VALIDATION_FAILED` 拒绝（与 §5 前言一致）。KB 语料没有 PC 候选 §14.2 / ProjC 候选 §5.2 等价的线路路径语法权威（KB V1 只规定语料布局与 INDEX），因此本边界不把复制来的路径纪律作为 `accepted` 的拒绝条件（上表 `changed_paths` 行）。

响应（200 = AI-PM 已幂等记录）：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `request_uuid` | string | 是 | 否 | 与请求一致 |
| `callback_state` | string | 是 | 否 | 恒 `recorded` |

- `accepted` 的完整前提在 KB 域内（KB V1 §6.2/§11）：预期权威 Markdown 变更（含受影响的 `INDEX.md` 更新）已完成、提交进 KB 权威 Git 历史、记录 commit SHA 与定位、**终态持久化先于回调**；push 不是前提（KB 每分钟定时 push，push 失败不改变已记录的 `accepted`）。
- 回调仅在终态发生时发出，每请求至多一个逻辑终态；同 UUID 同终态重发无害（§8.3）。

### 5.4 KB 发起 Task 请求（KB → AI-PM）

请求：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `source` | string | 是 | 否 | 恒 `"kb"`（CUT 基线 §11.1 的来源服务身份；`(source, source_request_id)` 中 `source` 天然隔离三服务命名空间） |
| `source_request_id` | string | 是 | 否 | KB 生成的 UUIDv4，**首次发送前持久化**；AI-PM 以 `(source, source_request_id)` 幂等去重 |
| `tenant_id` | string | 是 | 否 | 租户上下文（AI-PM 校验其在 KB 服务许可范围内，§6.3） |
| `source_cut_id` | string | 否 | 是 | 来源 CUT 标识（CUT 基线 §11.1「optional source CUT ID」；KB 从冻结 payload 的 `cut_id` 取用——该字段的存在性与定义归 AMP-1，未冻结前本字段置空或以域内已知值填充） |
| `purpose` | string | 是 | 否 | 请求目的（≤ 200 字符） |
| `title` | string | 是 | 否 | Task 标题（≤ 200 字符） |
| `description` | string | 是 | 否 | Task 描述（≤ 4000 字符） |
| `related_refs` | array | 否 | 是 | 关联引用（0–20 项，每项 `{ref_kind, ref_value}`；**V1 KB 边界 `ref_kind` 枚举 = `cut` / `kb_document`**；`kb_document` 的 `ref_value` **canonical 形态 = KB Document id（稳定身份，KB V1 §5）**，仓库相对路径仅可作诊断展示、不得作为唯一关联键（DEV-REVIEW-149 KB-MINOR-2）；不沿用 PC 的 `proposal`/`pc_object` 或 ProjC 的 `projc_object`/`projc_relationship`） |

- KB 边界不定义 `product_id`/`project_id` 字段（无锚点/Project 维度，同 §5.3 说明）；KB Task 请求的适用范围由 `tenant_id` 承载（其 KB 域内解读见 §14 Q-2）。

响应（200 = AI-PM 已持久创建或已存在既有 Task）：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `source` / `source_request_id` | string | 是 | 否 | 与请求一致 |
| `task_ref` | string | 是 | 否 | AI-PM 分配的 Task 引用（不透明 string；AI-PM 是 Task 身份权威） |
| `task_created` | boolean | 是 | 否 | `true` = 本次请求首次创建；`false` = 幂等重放既有 Task（供 KB 恢复/对账诊断） |

- 语义对齐：CUT 基线 §11.1（同键同内容 → 原 Task ID；同键异内容 → 拒绝不覆盖；超时/丢响应 → 同键同内容重试）+ KB V1 §6.1（KB 只记录返回的外部 Task 引用，不复制 Task 状态为 KB 事实；`todo.md` 仅本地工作跟踪辅助）。
- AI-PM 只有在**持久创建完成后**才返回 200 + `task_ref`；不存在「已受理待创建」中间态；KB 不得把任何不带 `task_ref` 的响应当作创建成功。

### 5.5 标识符与时间戳

- `request_uuid` / `reservation_key` / `source_request_id`：UUIDv4，小写连字符形（8-4-4-4-12）；各自作用域唯一（UUID 空间碰撞即错误，KB/AI-PM 侧以唯一约束兜底）。
- `task_ref`：AI-PM 权威分配，本记录按不透明 string 承载（KB 不得解析依赖）。
- 全部时间戳：RFC 3339 UTC 固定形式 `YYYY-MM-DDTHH:mm:ss.sssZ`。
- 关联 ID：请求头 `X-Correlation-Id`（可选，UUID 字符串）：调用方生成、接收方原样记入日志与审计并在响应头回显；缺失时接收方自行生成。

### 5.6 CUT payload 规范化与摘要（与 PC 0.1.1 §5.6 同一 profile）

- **规范化算法：RFC 8785 JSON Canonicalization Scheme（JCS）。** 输入必须是有效 JSON 数据模型。**解析级可执行约束（KB 接收侧在本版本强制）**：拒绝重复对象键、非有限数值、未配对 surrogate、不可按 RFC 8785 规范化的输入、规范化字节 > 1 MiB。**建模级约束的强制时点 = AMP-1 冻结后**（与 PC 记录 §5.6 同一口径）。不做隐式 NFC/NFD Unicode 转换。
- **摘要输入：** JCS 输出的 UTF-8 字节，无 BOM、无附加空白、无末尾换行；**无域分离前缀**（与 PC 0.1.1 §5.6 同一决策与理由）。
- **摘要值：** `sha256:` + 小写十六进制 SHA-256。
- **计算责任：** AI-PM 在用户确认冻结 payload 时计算一次（CUT 基线 §3.2 步骤 6 / §6.2），对 KB/PC/ProjC 三服务提交**同一**摘要值；KB 在提交校验时对接收 payload **重算并比对**，不一致即拒绝（`PAYLOAD_DIGEST_MISMATCH`，400，不可重试）。
- **规范化版本绑定：** `contract_version` 隐式绑定规范化 profile（`"1.0"` ⇒ RFC 8785 JCS、无前缀、上述输入约束）；算法或输入约束变更必须升版本。
- **golden vectors 义务：** 与 PC 0.1.1 §5.6 同一向量集并跨语言逐字节一致（空对象、键排序、Unicode、数值边界、重复键拒绝、非有限数拒绝、1 MiB 边界、digest 比对正反例）。

### 5.7 完整示例（逻辑示意；凭据与地址一律占位符）

预留：

```json
POST <KB_SERVICE_BASE_URL>/v1/cut/reservations
Authorization: Bearer <AI_PM_SERVICE_JWT>
X-Correlation-Id: <CORRELATION_UUID>

{ "contract_version": "1.0",
  "reservation_key": "018f3d2a-7c91-4b6e-9f21-3a5c8d90e1b4",
  "tenant_id": "<TENANT_ID>" }
```

```json
200 OK
{ "contract_version": "1.0",
  "request_uuid": "6c2d4a10-8f3b-4f5e-a1d2-7b9c0e1f2a3b",
  "service": "kb",
  "expires_at": "2026-12-28T10:30:00.000Z" }
```

提交（payload 为占位对象）：

```json
POST <KB_SERVICE_BASE_URL>/v1/cut/submissions
{ "contract_version": "1.0",
  "request_uuid": "6c2d4a10-8f3b-4f5e-a1d2-7b9c0e1f2a3b",
  "tenant_id": "<TENANT_ID>",
  "payload_digest": "sha256:3f5a...（64 位十六进制）",
  "payload": { "…": "冻结 CUT payload（结构归 AMP-1）" } }
```

```json
200 OK
{ "contract_version": "1.0",
  "request_uuid": "6c2d4a10-8f3b-4f5e-a1d2-7b9c0e1f2a3b",
  "state": "submitted",
  "payload_digest": "sha256:3f5a...（64 位十六进制）",
  "received_at": "2026-12-28T10:17:12.345Z" }
```

回调（accepted；KB 边界无 anchor/project 字段）：

```json
POST <AI_PM_BASE_URL>/v1/cut/callbacks/kb
Authorization: Bearer <KB_SERVICE_JWT>
{ "contract_version": "1.0",
  "service": "kb",
  "request_uuid": "6c2d4a10-8f3b-4f5e-a1d2-7b9c0e1f2a3b",
  "outcome": "accepted",
  "decided_at": "2026-12-28T11:02:40.000Z",
  "git_commit_sha": "sha1:b89f4c1d...（完整 OID）",
  "changed_paths": ["documents/architecture/cut-cognition.md", "INDEX.md"],
  "paths_truncated": false }
```

```json
200 OK
{ "contract_version": "1.0",
  "request_uuid": "6c2d4a10-8f3b-4f5e-a1d2-7b9c0e1f2a3b",
  "callback_state": "recorded" }
```

无效示例：同 `request_uuid` 重交但 `payload_digest` 不同 → `409 IDEMPOTENCY_CONFLICT`，响应体 `{"error":{"code":"IDEMPOTENCY_CONFLICT","message":"…","retryable":false}}`；原请求与原摘要保留，绝不覆盖（CUT 基线 §6.2）。

## 6. 身份、权威性与权限

### 6.1 鉴权链（TB-002）

两个方向均为：调用方持平台签发的 **Bootstrap Token** 向 token-service 换取短时 **Service JWT**（`sub=<调用方服务 owner>`，`aud=<目标服务受众>`）；签发侧校验 owner→audience grant（TB-004：grant 由平台 Bootstrap/幂等 ensure 插入，**不由 AI-PM 或 KB 自行声明**）；接收侧校验签名、有效期与**精确 aud**。接入实现统一使用平台 common-jwt，不自建铸造/续期；401 后的一次性恢复对齐 SJA-03。

- AI-PM → KB（预留/提交）：`sub=ai-pm`，`aud=<KB 服务受众>`；KB 验签后校验 `sub` 为 AI-PM 的服务 owner 身份。
- KB → AI-PM（回调/Task 请求）：`sub=<KB 服务 owner>`，`aud=<AI-PM 受众>`；AI-PM 验签后校验 `sub` 在其认知服务调用方配置内（§6.3）。
- 服务 owner 与受众的字面量值是部署身份决策——TBD（§14 Q-1）；本记录只冻结机制。

### 6.2 授权语义

- 预留/提交：AI-PM 以服务身份调用；授权 = KB 确认调用方为已配置的 AI-PM 服务主体且 `tenant_id` 在 KB 服务许可租户范围内；未许可租户 → 403 `AUTHORIZATION_DENIED`。CUT 的**内容授权**（用户确认）已在 AI-PM 侧完成（CUT 基线 §3.2），不在本协议重复验证——按 CUT 基线 §8.1，KB 不得在提交关口添加第二通用人工确认。
- 回调：授权 = AI-PM 确认调用方为已配置的 KB 服务主体；`request_uuid` 必须命中 AI-PM 分发跟踪记录，且该记录的目标服务 = `kb`。
- Task 请求：授权 = 同回调 + AI-PM 侧服务调用方允许清单（按服务 × 租户粒度配置）；Task 创建是 AI-PM 权威内的登记动作，**不需要人类批准门**（CUT 基线 §11）。更细粒度 RBAC——TBD（§14 Q-5）。

### 6.3 租户与范围

- 全部请求携带 `tenant_id`；KB 侧以「预留时记录的租户」为该请求的终身租户锚：提交租户不一致 → 拒绝；回调无租户字段（靠 UUID 归属原请求）；Task 请求显式携带 `tenant_id`（§5.4）。
- 跨租户访问、未知租户、身份无法解析：一律 fail-closed 拒绝（401/403/404 按错误表）。
- **KB 域内租户模型（知识库是否按租户分区、许可租户配置）尚待 KB 服务设计核定（§14 Q-2）。** 本记录不私自引入 Product/Project 级 ACL 语义。
- **V1 最小口径建议（DEV-REVIEW-149 KB-MINOR-3；不阻塞协议文字批准，但为 WP-D 硬前置）**：单 KB 权威仓库配合部署级「许可租户 allowlist」配置（配置来源随部署/KB 服务设计任务）；在该配置存在前，KB 接收侧对任何 `tenant_id` 一律 fail-closed（403 `AUTHORIZATION_DENIED`），不得「未配置即放行」。

### 6.4 凭证管理面（TB-004 / D15-4）

- **签发与轮换：** KB 服务的 Bootstrap Token 由部署配置注入（占位符 `<KB_BOOTSTRAP_TOKEN>`）；token-service `SYSTEM_GRANTS` 是 owner→audience grant 的单一真相源，上线时由平台 Bootstrap 幂等补插：(`ai-pm`, aud=`<KB 服务受众>`) 与 (`<KB 服务 owner>`, aud=`<AI-PM 受众>`）。Bootstrap Token 轮换后，SJA-02 后台续期自动取得新 Service JWT；接收侧对 401 的一次性恢复见 §6.1。
- **禁止事项（规范）：** 凭证、Bootstrap Token、Remote URL、环境绝对地址不得进入：认知 Markdown、CUT payload、本协议任何示例（KB V1 §11 + D15-4 + 协议编写标准 §3.2）；审计与日志只记主体与摘要级事实，不记令牌。
- **审计：** 每次成功/被拒的预留、提交、回调、Task 请求记录：调用方服务身份、`tenant_id`、`request_uuid`（或 key/`source_request_id`）、操作、结果（含幂等重放/冲突区分）、`X-Correlation-Id`、时间。KB 侧记录归入其运行记录（落点随实现任务）；AI-PM 侧归入其治理审计通道。

## 7. 错误与拒绝行为

规范错误封装：`{"error": {"code": string, "message": string, "retryable": boolean}}`。未知错误码按不可重试处理并原样记录。**规范规则：传输/基础设施层面的任何临时性失败，不得映射为 CUT 终态 `failed`**（CUT 基线 §7/§8.3）——`failed` 只能由 KB 对「不可恢复、无法继续完成」的领域判定产生，且必须先持久化再回调；下表错误均**不产生**任何 CUT 终态。

| 错误码 | HTTP | 含义 | 可重试 | 可能已生效？ | 调用方操作 |
|---|---|---|---:|---:|---|
| `AUTHENTICATION_FAILED` | 401 | JWT 缺失/验签失败/aud 不符/过期 | 换新凭据后可 | 否 | 重新获取 Service JWT（SJA-03 一次性恢复） |
| `AUTHORIZATION_DENIED` | 403 | 调用方不在允许清单 / 租户不在许可范围 | 否 | 否 | 修正配置或停止调用 |
| `VALIDATION_FAILED` | 400 | 信封字段缺失/类型错/未知字段（含误带的 anchor/project 字段）/租户与预留不一致 | 修正后可 | 否 | 修正请求；**回调收到 400 属确定性拒绝、重发不能修复：KB 停止自动重发转诊断告警（§8.3），修正后由运维显式重投**（KB-MAJOR-1/N-1） |
| `PAYLOAD_TOO_LARGE` | 413 | 请求体或规范化 payload 超 §4 限制 | 否（缩减后新请求） | 否 | 拆分/缩减；如内容确需超大，属 CUT 内容策略问题，回报 AI-PM 侧处理 |
| `PAYLOAD_DIGEST_MISMATCH` | 400 | 重算摘要 ≠ `payload_digest` | 否 | 否 | 内容已变；停止重交同 payload，按 AI-PM 内部流程处理（不得换摘要重交同 UUID） |
| `RESERVATION_NOT_FOUND` | 404 | UUID 无预留记录（含已被清理的未使用预留） | 否 | 否 | 重新预留（新 `reservation_key`）取得新 UUID |
| `RESERVATION_EXPIRED` | 410 | 预留存在但已过期（CUT 基线 §5 强制拒绝） | 否 | 否 | 重新预留取得**新** UUID；旧 UUID 弃用 |
| `RESERVATION_KEY_CONFLICT` | 409 | 同 `reservation_key` 携带不同 `tenant_id`/上下文 | 否 | 否 | 停止复用该 key；诊断 AI-PM 侧 key 管理 |
| `IDEMPOTENCY_CONFLICT` | 409 | 同 UUID 异 payload/摘要（CUT 基线 §6.2） | 否 | 原请求已生效 | 绝不覆盖原请求；按 AI-PM 内部流程处置 |
| `TASK_REQUEST_CONFLICT` | 409（AI-PM 侧） | 同 `(source, source_request_id)` 异内容指纹（CUT 基线 §11.1） | 否 | 原请求已生效（原 Task 不变） | 绝不覆盖原 Task；按 AI-PM 内部流程处置（§8.4） |
| `VERSION_UNSUPPORTED` | 400 | `contract_version` ≠ 本记录支持的版本（当前仅 `"1.0"`） | 否 | 否 | 调用方升级至双方约定的 `contract_version` 后重交；版本协商无自动机制（§10） |
| `RATE_LIMITED` | 429 | 超 §8.5 限额 | 是（按 `Retry-After` 头） | 否 | 退避后重试 |
| `CALLBACK_CONFLICT` | 409（AI-PM 侧） | 同 UUID 但终态与已记录结果冲突（CUT 基线 §9） | 否 | AI-PM 已有记录 | KB 停止重发，转为诊断告警（重发无法修复身份冲突） |
| `CALLBACK_UNKNOWN_REQUEST` | 404（AI-PM 侧） | UUID 不在 AI-PM 跟踪记录（CUT 基线 §9：拒收并暴露诊断） | 否 | 否 | KB 停止重发，转为诊断告警 |
| `INTERNAL_ERROR` | 500 | 接收侧内部错误 | 谨慎（仅幂等操作） | 未定义 | 幂等语义下按 §8 重试；否则上报 |
| `SERVICE_UNAVAILABLE` | 503 | 接收侧过载/维护（未持久化） | 是（§8 退避） | 否 | 退避重试；KB 侧提交场景必须在不持久化的前提下返回 |

## 8. 截止时间、重试与幂等性

### 8.1 预留幂等与恢复（CUT 基线 §12 行 1 的定案）

- AI-PM 为每个 (CUT, 目标服务) 生成并持久化 `reservation_key`；预留请求丢失/超时/响应丢失 → **同 key 重发**；KB 对同 key 返回**同一** `request_uuid` 与同一 `expires_at`（绝不铸造第二个 UUID）。
- 预留过期未用 → AI-PM 生成**新** key 重新预留，取得新 UUID（CUT 基线 §5）；旧 UUID 作废。
- KB 清理策略：仅清理「未使用且过期」的预留；已消费（已提交）预留的身份与请求记录永不清理。清理调度为 KB 本地运维决策（§14 Q-7 的保留数值一并核定）。

### 8.2 提交幂等（CUT 基线 §6.2）

- 同 UUID + 同 payload（重算摘要一致）→ 返回既有 ACK/当前状态（含终态重放），不产生第二个逻辑请求、不重复处理。
- 同 UUID + 异 payload/摘要 → 409 `IDEMPOTENCY_CONFLICT`，原请求保留。
- ACK 丢失/超时 → **同 UUID 同 payload 重交**直至获得可验证 ACK；这是「是否已提交」的唯一判定手段。**AI-PM 侧规范**：提交 ACK 未决（未知成功与否）期间，AI-PM 不得为同一 CUT 发起新预留——同 UUID 同 payload 重交是唯一恢复路径；KB 侧对 CUT ID 的 Git 历史查重（KB V1 §11：Commit message 含完整 CUT ID）只是域内最后防线，不豁免本规则。
- 幂等仲裁的并发兜底：KB 侧对 `request_uuid` 建唯一约束；并发重交由唯一约束 + 既有记录比较仲裁，仅一个逻辑请求存在。
- 幂等记录保留期限：请求记录（身份+payload+摘要+状态）自终态起保留 ≥ 180 天（部署可延长；不可短于）；支撑同窗口内的重交恢复。

### 8.3 回调投递与重试（CUT 基线 §9 规则 1–6）

- 顺序：持久化终态（含证据）→ 投递回调 → 收到 200 `recorded` 才停。
- 重试：首次投递失败或 ACK 丢失 → 同 UUID 同终态同证据重发；退避 = 初始 60 s ± 20% 抖动，×2 递增，封顶 30 min，**无尝试次数上限**（CUT 基线 §9 规则 5：仅 ACK 能停止重试）；`CALLBACK_CONFLICT`（409）/`CALLBACK_UNKNOWN_REQUEST`（404）/回调 400 `VALIDATION_FAILED`（确定性拒绝，含 C-26/C-27 与 `reason` 缺失等；重发无法修复）三者除外——KB 停止自动重发转诊断告警（§7、§9.2），修正后由运维显式重投。路径语法问题不再构成拒绝（`changed_paths` 为诊断字段，§5.3 KB-MAJOR-1 修订），因此不存在「路径问题导致无限重投」的路径。
- 重启恢复：KB 必须从持久投递记录（outbox 语义）恢复未 ACK 的回调投递（CUT 基线 §9 规则 6）；投递记录 ACK 后保留 ≥ 30 天。
- 告警：单条回调未 ACK 持续 > 24 h 或尝试 > 20 次时产生运维告警。
- 投递保证声明：**至少一次投递 + AI-PM 幂等接收 ⇒ 效果上一次记录**；不声明恰好一次。

### 8.4 Task 请求幂等（CUT 基线 §11.1）

- KB 首发前持久化 `source_request_id`；超时/丢响应 → 同键同内容重试；AI-PM 同键同内容（正文规范化指纹比对：JCS 同族规范化后 SHA-256，AI-PM 计算）→ 返回原 `task_ref`；同键异指纹 → 409 `TASK_REQUEST_CONFLICT`（同 `IDEMPOTENCY_CONFLICT` 形态），原请求不覆盖。
- AI-PM 不可用时：KB 持久保留请求意图，按退避重试并告警；`todo.md` 修复走「幂等重取同一 `task_ref`」路径（CUT 基线 §11.2）。
- 并发兜底：AI-PM 对 `(source, source_request_id)` 唯一约束。

### 8.5 截止时间与限额

- 客户端连接超时 5 s；整体请求超时：预留 15 s、提交 60 s、回调投递 30 s、Task 请求 30 s。
- 服务端处理预算：预留/提交/回调/Task 各自在上述整体预算内完成校验+持久化+响应；无法在预算内完成持久化时，必须**在持久化前**返回 503（不得悬挂连接、不得持久化一半）。
- 速率/并发（规范默认，部署可上调）：预留 ≤ 60 次/分钟/调用方主体；每租户未达终态（`submitted` 存续中）请求 ≤ 200 条；超限 429 + `Retry-After`。理由：CUT 为人类逐条确认的低频项，限额仅为滥用防护，不得成为正常分发的实际瓶颈。
- 上述数值为本版本规范默认；Owner/评审可调整，调整须在本记录变更历史留痕并保持两侧同步。

## 9. 顺序与状态机

### 9.1 KB 侧请求工作项状态机（KB 拥有）

| 当前状态 | 输入/事件 | 下一状态 | 负责人 | 重复/过期行为 |
|---|---|---|---|---|
| （无） | 有效预留 | `reserved` | KB | 同 key 重放返回原 UUID |
| `reserved` | 有效提交（校验+持久化完成） | `submitted` | KB | 见提交幂等行 |
| `reserved` | 过期且未被提交 | `expired`（可清理） | KB | 提交一律 410；清理只针对未使用 |
| `submitted` | KB 域内决策完成且终态已持久化 | `accepted` / `discarded` / `failed`（终态，不可重开） | KB | 终态后重交返回既有终态（§5.2 `terminal`） |
| `submitted` | 临时性内部失败（Git 临时失败、依赖故障、进程重启） | `submitted`（不变） | KB | 内部重试/恢复；**禁止**超时转 `failed` |
| `submitted` | 人工/技术终局判定无法完成 | `failed` | KB | 必须先持久化再回调 |

- `submitted → accepted` 的完整前提（KB V1 §6.2/§11）：权威 Markdown 变更完成、提交进 KB Git 历史（每 CUT 至多一个知识 commit、commit message 含完整 CUT ID）、终态（含 commit SHA 与 `changed_paths`）持久化先于回调。
- `submitted → discarded`：KB 评估后决定不吸收（正常终态，无需 commit）；`submitted → failed`：KB 完成自身恢复流程后判定无法完成（KB V1 §6.2）。

### 9.2 回调投递子状态（KB 拥有，独立于工作项状态）

`pending` →（收到 200 `recorded`）`delivered`；`pending` →（409/404/400 `VALIDATION_FAILED` 确定性拒绝）`rejected_diagnostic`（停止重发 + 告警；其中 400 重发不能修复，修正后由运维显式重投）；`pending` 在进程重启后恢复投递。

### 9.3 AI-PM 跟踪状态机（AI-PM 拥有；对齐 CUT 基线 §7）

`reserved` → `submitted`（ACK）→ `accepted` / `discarded` / `failed`（回调）。规范规则：

- **长期非终态支持：** `submitted` 是稳定合法状态，**无最长停留时限**；AI-PM 不得因停留时长、无进展或运维压力把请求置为 `failed`；KB 侧回调端点接受任意时刻到达的回调，不设回调截止。
- 无 `processing` 状态、无进度查询端点（§3）；三服务结果独立、可不同，无全局汇总态（CUT 基线 §7/§10/§13）。
- 回调冲突/未知 UUID：拒收 + 暴露诊断，不改既有记录（CUT 基线 §9）。

## 10. 版本与兼容性

- **版本位置：** 每个请求/响应体必填 `contract_version`（当前 `"1.0"`）；路由无版本段。
- **版本门控：** 接收方收到 `contract_version` ≠ 其支持版本（当前 `"1.0"`）的请求时，必须以 400 `VERSION_UNSUPPORTED` 拒绝——**无自动协商、无降级路径**。
- **向后兼容变更（可升次版本）：** 响应新增可选字段；请求新增**可选**字段（两侧同步发布，旧接收方按「未知请求字段拒绝」规则须先升级接收方再启用）；新增错误码（不可重试语义默认）。
- **破坏性变更（必须升主版本并经双方评审）：** 删除/改义/必填化既有字段；摘要算法、规范化 profile、状态枚举、路由变更；鉴权机制变更；限额/时效参数的语义性收紧。
- **未知字段处理：** 请求信封未知字段拒绝（§5 前言）；响应未知字段必须容忍。
- **弃用窗口：** 未定义——TBD（首个消费实现接入后再定，§14 Q-8）。
- **单版本运行：** V1 无双版本并行。

## 11. 可观测性与运维

- **关联：** `X-Correlation-Id` 传播（§5.5）；两侧日志必须能以 `request_uuid`（预留/提交/回调）或 `(source, source_request_id)`（Task）跨服务定位单条链路。
- **必需日志字段：** 调用方服务身份、操作、`tenant_id`、请求身份、结果（成功/各错误码/幂等重放/冲突）、`X-Correlation-Id`、时间戳。
- **指标（最低集）：** 各操作成功/失败计数；提交幂等重放/冲突计数；回调投递尝试/ACK/诊断拒绝计数；未 ACK 回调存续时长；`submitted` 请求存续分布（仅观测，不得驱动自动终态）。
- **审计：** §6.4 审计字段；审计为追加式，不得由调用方改写。
- **脱敏：** 令牌/凭据零出现；`reason`/`description` 为人工可读文本，入日志前按部署脱敏策略处理。
- **告警/运行手册：** 未 ACK 回调 > 24 h、诊断拒绝发生、预留/提交错误率异常——TBD（通道与阈值随部署配置）。

## 12. 一致性与测试

以下为**待执行的一致性验收清单**（本记录 Approved 状态不代表已通过任何一致性测试；测试证据待 §13 ②–④ 实现与双边符合性验证产生）；实现任务必须以其为验收基线建立提供方/消费方契约测试（CUT 基线 §14 项 11）。C-1…C-25 与 PC 0.1.1 §12 同编号同语义；C-26…C-33 为 KB 边界增量（C-29…C-33 为 DEV-REVIEW-149 修订轮 1 补入）。

| 编号 | 场景 | 预期 |
|---|---|---|
| C-1 | 正路径：预留 → 提交（合法 payload）→ ACK `submitted` | ACK 先于持久化完成不出现；字段齐全 |
| C-2 | 预留幂等重放：同 `reservation_key` 重发 | 返回同一 `request_uuid`/`expires_at`，无第二个 UUID |
| C-3 | 预留过期后提交 | 410 `RESERVATION_EXPIRED`；新 key 预留后可提交 |
| C-4 | 摘要校验：payload 与 `payload_digest` 不一致 | 400 `PAYLOAD_DIGEST_MISMATCH`，不持久化 |
| C-5 | 提交幂等：同 UUID 同 payload 重交 | 返回既有状态/`received_at` 原值；无重复处理 |
| C-6 | 提交冲突：同 UUID 异 payload | 409 `IDEMPOTENCY_CONFLICT`；原请求保留 |
| C-7 | ACK 丢失恢复：重交同 UUID 同 payload | 获得既有 ACK |
| C-8 | 终态后重交 | 返回既有终态 + `terminal` 摘要；状态不变 |
| C-9 | 回调正路径：终态持久化后回调 accepted（含 `git_commit_sha`+`changed_paths`） | AI-PM 200 `recorded`；跟踪态 → `accepted` |
| C-10 | 回调重发：同 UUID 同终态重复投递 | AI-PM 幂等 200；记录不变 |
| C-11 | 回调冲突：同 UUID 异终态 | 409 `CALLBACK_CONFLICT`；既有记录保留；KB 停止重发 |
| C-12 | 未知 UUID 回调 | 404 `CALLBACK_UNKNOWN_REQUEST`；KB 停止重发 |
| C-13 | 回调重启恢复：投递未 ACK 时 KB 重启 | 从持久投递记录恢复重发直至 ACK |
| C-14 | 长期 pending：`submitted` 存续 ≥ 24 小时（模拟阈值） | AI-PM 不转 `failed`；无自动终态；回调随时可被接受 |
| C-15 | 临时失败不终态：KB 内部 Git 临时故障期间提交的请求 | 请求保持 `submitted`；恢复后照常出终态 |
| C-16 | Task 正路径 + 幂等重放 | 同键同内容 → 原 `task_ref`，`task_created=false` |
| C-17 | Task 冲突：同键异内容 | 409 `TASK_REQUEST_CONFLICT`；原 Task 不变 |
| C-18 | 鉴权负路径：缺 JWT/错 aud/过期 JWT | 401 `AUTHENTICATION_FAILED` |
| C-19 | 授权负路径：未配置调用方/未许可租户 | 403 `AUTHORIZATION_DENIED` |
| C-20 | 限额：超预留速率或并发上限 | 429 + `Retry-After` |
| C-21 | 请求信封未知字段 | 400 `VALIDATION_FAILED` |
| C-22 | 规范化 golden vectors（§5.6）跨语言逐字节一致 | 全部一致；含 1 MiB 边界 |
| C-23 | 版本不匹配：`contract_version` = `"2.0"` | 400 `VERSION_UNSUPPORTED`；不持久化；无协商 |
| C-24 | 负载上限：规范化 payload > 1 MiB / 请求体 > 1.25 MiB | 413 `PAYLOAD_TOO_LARGE`；不持久化 |
| C-25 | 提交租户不一致：提交 `tenant_id` ≠ 预留时租户 | 400 `VALIDATION_FAILED`；不持久化 |
| C-26 | KB `accepted` 回调缺失 `git_commit_sha` 或 `changed_paths` | AI-PM 400 `VALIDATION_FAILED`；不记录终态 |
| C-27 | KB 回调误带 `anchor_kind`/`anchor_id`/`project_id`（PC/ProjC 边界字段） | AI-PM 400 `VALIDATION_FAILED`（信封未知字段拒绝） |
| C-28 | KB 权威仓库尚未建立时的服务行为 | KB 服务内守卫：不得产生 `accepted` 终态（不属线路层可测；归实现任务测试） |
| C-29 | KB `accepted` 回调缺失 `paths_truncated` | AI-PM 400 `VALIDATION_FAILED`；不记录终态 |
| C-30 | KB `discarded`/`failed` 回调误带 `git_commit_sha` | AI-PM 400 `VALIDATION_FAILED`；不记录终态 |
| C-31 | `related_refs[].ref_kind = kb_document` 正例（`ref_value` 为 canonical Document id）/ 非法 `ref_kind`（如 `pc_object`、`projc_object`）负例 | 正例接受并持久化；负例 400 `VALIDATION_FAILED` |
| C-32 | `paths_truncated=true` 语义 + 路径纪律净化：`accepted` 回调 `changed_paths` 含空项/超长/非常规字符/大小写近似条目 | AI-PM 不拒绝：净化/截断/丢弃问题条目并记录告警；200 `recorded`；`git_commit_sha` 仍为权威证据；`paths_truncated` 原值保留 |
| C-33 | 回调终态确定性拒绝的重发行为：AI-PM 对 `accepted` 返回 400 `VALIDATION_FAILED`（如 C-29） | KB 进入 `rejected_diagnostic`：停止自动重发 + 告警；不无限重投；修正后运维显式重投 |

## 13. 发布与迁移

- **当前事实：** `kb-service` 不存在、KB 权威仓库未建立、AI-PM 侧 `/kb` 接收端点未实现；`congition` 仅有 4 crate（`cognition-fs` / `pc-catalog` / `pc-service` / `projc-service`），无 `kb-service`、无 CUT SDK。本记录为 **Approved 0.1.1**（2026-12-28 Owner 批准，DEV-决策-033 D33-1；Active 待 §13 ②–④；批准不构成实现授权）。
- **实现顺序：** ① ~~独立评审 → 修复 → 定向复核 → Owner 批准（Draft → Approved）~~ **已完成 2026-12-28**（DEV-REVIEW-149 修订轮 1 + DEV-REVIEW-150 定向复核 APPROVE + Owner 批准）→ ② KB 服务设计与实现任务（DEV-TASK-180 WP-D 是否承接实现由 Owner 决定）+ AI-PM 侧 `/kb` 接收端点各自实现并跑 C-1…C-33 → ③ 双边符合性验证 → ④ Owner 验收后升 Active。AI-PM 侧消费实现属另一任务（DEV-TASK-181），须单独授权。
- **前置条件：** KB 权威仓库已建（Owner GitHub 动作）——**KB 权威仓库建立前，不得对任何 CUT 报告 `accepted`**（对齐 PC 0.1.1 §13 前置条件与 ProjC 0.1.0 §13 守卫）；golden vectors 已产出并跨语言验证（§5.6）；**CUT payload 内容模型（AMP-1）**在域内处理前须冻结（§14 Q-3）。
- **回滚：** 功能开关/回滚方案随实现任务设计；协议层无独立回滚面。
- **迁移：** 无数据迁移（KB 无遗留 CUT 存量；旧 `kb` schema 已由 ai-pm 迁移 0067 退役，不得复活）。

## 14. 未决问题与决策

| ID | 问题 | 负责人 | 是否阻塞 | 解决方案/证据 |
|---|---|---|---:|---|
| Q-1 | 服务 owner 与受众的字面量命名（`<KB 服务 owner>`/`<KB 服务受众>` 等） | 部署方 + 平台 | 实现前是 | 随 KB 服务实现/部署任务核定（TB-004 Bootstrap 记录） |
| Q-2 | **KB 域内租户模型**：KB V1 设计基线未定义租户语义（单库还是按租户分区、许可租户配置） | KB 服务设计 + Owner | KB 实现前是（不阻塞协议文字批准；建议列为 WP-D 硬前置） | 本记录只承载 AI-PM 权威的不透明 `tenant_id`；**V1 最小口径建议**：部署级许可租户 allowlist + 未配置即 fail-closed（§6.3）；KB 域内解读随 KB 服务设计（DEV-TASK-180 WP-D）定案 |
| Q-3 | **CUT payload 内容模型（跨边界）**：payload 必备字段（至少 `cut_id`、租户上下文约定、正文结构、来源溯源字段）未在任何权威文档定义 | CUT 基线负责人 + Owner | KB 域内处理前是（线路面不阻塞） | 修订提案 AMP-1（DEV-TASK-181 WP-A 设计候选随附候选文本）；按协议流程走 CUT 基线修订 |
| Q-4 | KB 侧运行记录/回执落点（KB V1 不要求 PostgreSQL） | KB 实现任务 + Owner | 实现前是 | 本记录只规定必须持久化什么/顺序，选型随实现任务 |
| Q-5 | AI-PM 侧认知服务调用方允许清单的配置模型与细粒度 RBAC | AI-PM 侧实现任务 | AI-PM 侧实现前是 | 随 DEV-TASK-181 设计定案 |
| Q-6 | 告警通道、阈值、TLS/部署拓扑、分布式追踪传播 | 部署方 + 两侧实现任务 | 跨机部署前是 | 运维设计随实现/部署任务 |
| Q-7 | 保留期限终值（请求记录 180 天、投递记录 30 天、预留清理宽限）与预留默认时效确认 | Owner（评审时可调整） | 否 | 本记录 §8 数值为规范默认，评审/批准时定案 |
| Q-8 | 弃用窗口与首个消费实现接入后的版本策略 | 两侧负责人 | 否 | 首次接入后补 |
| Q-9 | KB 读取侧协议（`IVP-KB-SERVICE-001`）独立建立 | 另立任务 | 否 | 与本记录无关（目录 §3 位置预留） |
| Q-10 | KB 边界与 PC/ProjC 是否统一为共享回调端点 | 后续跨边界修订提案 | 否 | 本记录沿用按服务分侧路由（`/kb`）；统一属跨边界议题，不由本记录私定 |
| Q-11 | KB `changed_paths` 是否强制包含 `INDEX.md`（KB V1 §6.2 提及更新索引） | KB 服务设计 + 评审 | 否（评审可裁） | **DEV-REVIEW-149 建议（修订轮 1 采纳方向）**：线路层不把 `INDEX.md` 设为必填路径、不以路径集合做拒绝校验（`changed_paths` 仅诊断，§5.3）；「accepted 提交须更新 INDEX」保留为 KB 域内不变量（KB V1 §6.2），随 KB 服务设计定案 |

## 15. 变更历史

| 版本 | 日期 | 变更 | 兼容性 | 批准人/证据 |
|---|---|---|---|---|
| 0.1.0 | 2026-12-28 | 初始草稿（DEV-TASK-180 WP-A 设计候选）：按 PC 0.1.1 形状复用立 KB 边界四操作线路；KB 差异定案——`service:"kb"`、`/kb` 路由、无 anchor/project 维度（accepted 证据 = `git_commit_sha`+`changed_paths`+`paths_truncated`）、Task `ref_kind` = `cut`/`kb_document`、CUT 基线 §8.1 无第二人工确认关口、KB 权威仓库未建前不得 `accepted` 守卫；C-1…C-28 | 未启用；Draft，不构成实现授权 | DEV-TASK-180 WP-A 执行会话候选稿；经独立评审 DEV-REVIEW-149（2026-12-28，APPROVE WITH CHANGES，1 MAJOR + 4 MINOR） |
| 0.1.1 | 2026-12-28 | 按 DEV-REVIEW-149 修订轮 1：① KB-MAJOR-1——`changed_paths` 明确为诊断字段，AI-PM 对不合路径约定条目净化/截断/丢弃并告警、不得据此拒绝 `accepted`（`git_commit_sha` 仍权威），补 §5.3 规则与 §8.3 说明；② 补 KB-MINOR-1：新增 C-29（`paths_truncated` 必填）、C-30（非 accepted 不得带 `git_commit_sha`）、C-31（`kb_document` 正/负例）、C-32（`paths_truncated` 语义 + 路径净化）、C-33（回调 400 确定性拒绝→KB `rejected_diagnostic` 停止自动重发）；③ KB-MINOR-2——`kb_document.ref_value` canonical 为 Document id，路径仅诊断；④ KB-MINOR-3——Q-2 增 V1 最小口径建议（部署级 allowlist + 未配置 fail-closed）并列为 WP-D 硬前置；⑤ Q-11 采纳「INDEX 非线路必填路径」建议；⑥ 回调 400 `VALIDATION_FAILED` 归入停止重发集合（§7/§8.3/§9.2）；⑦ 状态与关联引用更新（引 DEV-REVIEW-149 报告） | 未启用；仍为 Draft；无已批准行为变更（前版未批准） | DEV-TASK-180 WP-A 执行会话修订轮 1；经 DEV-REVIEW-150 定向复核 APPROVE（2026-12-28，首轮发现全部 CLOSED） |
| — | 2026-12-28 | **Owner 批准状态转正：Draft → Approved**（DEV-REVIEW-149 修订轮 1 + DEV-REVIEW-150 定向复核 APPROVE；Active 待 §13 ②–④） | 版本不变（0.1.1）；状态升级非线路变更 | Owner 2026-12-28「1. 是的」（会话记录）；[DEV-决策-033](../docs/开发/决策/DEV-决策-033-KB-CUT-001批准-SDK设计接受与认知角色源码分析裁决-2026-12-28.md) D33-1 |