# IVP-AI-PM-PROJC-CUT-001 — AI-PM ↔ ProjC 服务 CUT 线路集成契约（ProjC 边界传输绑定）

- 状态：**Approved（已批准 0.1.0，2026-12-25 Owner「143 批准」）**——已批准≠实现授权、≠启用授权：CUT 消费实现须另立任务独立授权；**「ProjC 权威仓库建立前，不得对任何 CUT 报告 `accepted`」守卫（§13）随批准继续有效**；DEV-REVIEW-143 独立评审 M-1…M-6 修复轮已落（修订轮 1），其定向复核结果返回后随登记回填；不得据本记录的 TBD 或示例臆造未定义的线路行为
- 版本：`0.1.0`（已批准）
- 创建/更新日期：`2026-12-24`（批准 2026-12-25）
- 提供方负责人：ProjC 服务 = `Idevance/congition`（预留/提交两侧）；AI-PM = `Idevance/ai-pm`（回调接收/Task 请求接收两侧）；具体责任人 TBD
- 消费方负责人：AI-PM（作为 ProjC 预留/提交的调用方）；ProjC 服务（作为回调与 Task 请求的调用方）
- 协议类型：API（HTTP/REST 请求/响应 + Webhook 式终态回调）
- 传输方式/绑定：HTTP/1.1（及以上），JSON（UTF-8）；无消息总线、无流式通道
- 参与程序：`Idevance/congition` 中的 ProjC 服务（本实现任务 DEV-TASK-137 交付服务本体，CUT 线未接线）；`Idevance/ai-pm`（CUT 分发与回调接收面）；二者部署边界分离
- 规范机器可读模式：TBD（本版本只冻结行为与字段语义；JSON Schema 制品随实现任务建立）
- 相关决策/需求/任务：[CUT 协议基线 V1](CUT-PROTOCOL-BASELINE-V1.md)（`IVP-AI-PM-COGNITION-CUT-001`，行为父协议）；[IVP-AI-PM-PC-CUT-001](IVP-AI-PM-PC-CUT-001.md)（Approved 0.1.1——**形状判例**，本记录复用其形状、不改其状态与内容）；[DEV-决策-017](../docs/开发/决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md)（D17-3 一仓多 Project、D17-10 硬前置门）；[DEV-决策-015](../docs/开发/决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md)（D15-1/D15-4 禁环境绝对 URL）；ProjC V1 服务设计候选 §8（§8.1 绑定条件七项）、§12-O5；[DEV-TASK-137](../docs/开发/任务/DEV-TASK-137-ProjC-V1-服务实现-congition.md)；TB-002（服务间认证）、TB-004（平台 Bootstrap）
- 来源基线（起草时实读，`Idevance/dev-ai-om` main `b37779a8`）：CUT 基线 blob `8ad09c7e`（父协议，未改动）；PC CUT 0.1.1 blob `d3c1ea41`（形状判例，未改动）；ProjC 设计候选 blob `4f38a0c0`（批准落地 2f242ff7 版）；`Idevance/congition` main `f4c0027` + 分支 `feat/projc-service-task-137` `2966af4`（服务本体已实现；CUT 消费未实现，按本记录批准前置门）
- 起草者：DEV-TASK-137 执行会话（候选稿）

**本记录与父协议及 PC 记录的关系。** [CUT Protocol Baseline V1](CUT-PROTOCOL-BASELINE-V1.md) 是 Owner 已确认的**行为基线**，本记录不得改变。本记录只解决 CUT 基线 §14 的线路级 TBD 中**适用于 ProjC 边界的部分**：传输形态、端点、鉴权链、请求/payload 摘要规范化、幂等线路、回调线路与重试、错误模型、长期非终态支持、Task 请求线路与凭证管理面。KB 边界的线路绑定**不在本记录内**，不由本记录私定。**PC 记录（0.1.1，Approved）不被修改、不被引用条款替代**：本记录按设计候选 §8.1 硬约束——另立记录、复用形状、不修改其状态/内容。

## 1. 目的与边界

### 1.1 解决的问题

AI-PM 把一条经用户确认的 CUT 分发给 ProjC（Project Cognition）时，双方需要一条可独立实现、可独立验收的线路：预留请求身份 → 提交冻结 payload（先持久化后 ACK）→ ProjC 独立决策 → 终态回调（先持久化后回调、幂等重发）→ ProjC 按需请求 AI-PM 创建 Task。本记录把这条线路的传输、端点、鉴权、schema、幂等、错误、超时与一致性核对项登记为协议记录。

### 1.2 范围

- **范围内（ProjC 边界四个操作）：**
  1. 预留（Reserve）：AI-PM → ProjC；
  2. 提交（Submit）：AI-PM → ProjC；
  3. 终态回调（Callback）：ProjC → AI-PM；
  4. ProjC 发起 Task 请求（Task Request）：ProjC → AI-PM。
- **范围外：**
  - CUT 行为语义（确认/冻结/三服务独立决策/终态含义）——归 CUT 基线 §2–§13；
  - KB 边界线路绑定；PC 边界（IVP-AI-PM-PC-CUT-001 管辖）；
  - ProjC 读取侧（对象/修订/检索读取）——归未来 `IVP-PROJC-SERVICE-001`（目录 §3 位置预留），与本记录无关；
  - ProjC 领域内部处理（Writer 全仓单 Writer 顺序执行、cognition-fs 文件操作、提案/决策/发布 Git 协议、DomainObject golden 规则、registry）——归 ProjC V1 设计候选 §4/§5/§8.2/§9 与实现任务；
  - 运行存储技术选型（P-9/D17-9：本记录只规定**必须持久化什么与持久化顺序**，不选型）；
  - AI-PM 内部分发编排（三服务扇出、逐服务跟踪的内部实现）。
- **领域对象负责人：** CUT 身份/内容生命周期、用户确认记录、分发跟踪、Task 身份与生命周期 = AI-PM；ProjC 领域决策（Project 技术认知是否吸收）、ProjC Markdown/Git 事实（DomainObject/关系/提案/决策/发布 manifest）、ProjC 处理生命周期与运行记录 = ProjC 服务；本协议的线路语义（路由、字段、错误形态、重试参数）由各侧提供方拥有（ProjC 侧语义随 ProjC 服务实现评审冻结）。
- **权威事实来源：** 行为语义 = CUT 基线（`Idevance/dev-ai-om`）；ProjC 域内不变量 = ProjC V1 设计候选（已批准）；线路语义 = 本记录。规范描述与将来实现不一致时，以双方共同评审后的协议修订为准，不得悄悄把代码当作已批准协议（AGENTS §1.3）。

## 2. 参与方与信任边界

| 参与方 | 角色 | 仓库 | 进程/部署 | 所有权 |
|---|---|---|---|---|
| AI-PM | 预留/提交调用方；回调与 Task 请求的接收提供方 | `Idevance/ai-pm` | AI-PM 服务部署边界 | CUT 身份/冻结/摘要、分发跟踪状态、Task 创建权威与生命周期、回调接收与幂等仲裁 |
| ProjC 服务 | 预留/提交提供方；回调与 Task 请求调用方 | `Idevance/congition`（服务本体已实现于 DEV-TASK-137；CUT 线未接线） | ProjC 服务部署边界（与 AI-PM 分离） | 请求 UUID 签发、提交持久化与 ACK、ProjC 领域决策（Project 技术认知）、终态记录与回调投递、Task 请求意图 |

信任边界要点：

- **请求 UUID 是选择器，不是授权。** 持有某个 `request_uuid` 不授予任何权限；每侧操作的许可完全由服务端对调用方凭据的独立验证决定（§6）。未知/不属于该调用方上下文的资源一律按「不存在」拒绝，不得泄露存在性差异（防探测；对齐 IVP-AI-PM-MCP-001 §2 同款纪律）。
- **每个方向独立认证。** AI-PM 调 ProjC 时，ProjC 校验 AI-PM 的 Service JWT（`aud=<ProjC 服务受众>`）；ProjC 调 AI-PM 时，AI-PM 校验 ProjC 的 Service JWT（`aud=<AI-PM 受众>`）。凭据获取走平台 token-service（TB-002），双方不自建铸造/续期。
- **租户上下文以 AI-PM 供给的线路字段为权威传输上下文**（§5.1/§5.2 的 `tenant_id`），ProjC 服务端必须校验其与预留记录及自身服务租户配置的一致性；payload 内部若携带租户语义，属 CUT payload 内容模型议题（修订提案 AMP-1），本记录不定义、不依赖。
- **CUT 确认不迁移人类权限。** 本协议是服务间机器通道：任何一方不得借线路字段冒充人类决策主体；ProjC 受保护的提案批准/发布人类关口（ProjC 候选 §6/§8.1 长期 pending）完全在 ProjC 域内执行，本协议不携带、不代表、不绕过任何人类决策。
- 未知项：TLS 终止位置与证书要求、部署拓扑（单机/跨机）——TBD（§14 Q-2），随部署任务核定。

## 3. 交互生命周期

- **发起方：** 预留与提交由 AI-PM 发起；回调与 Task 请求由 ProjC 发起。无服务端主动推送通道（回调是 ProjC 对 AI-PM 的显式 HTTP 调用，不是订阅/推送）。
- **交互类型：** 四个操作均为 HTTP 请求/响应命令；单个请求同步返回。
- **接收/完成语义：**
  - 预留：响应即完成（UUID 已持久分配）。
  - 提交：**先持久化后 ACK**（CUT 基线 §6.1）；ACK 表示 ProjC 已持久接管请求（AI-PM 跟踪态 = `submitted`），不表示 ProjC 已决定吸收或处理完成。ProjC 对同一 UUID 的重交按 §8.2 幂等仲裁，ACK 响应携带请求**当前**状态（含终态重放，见 §5.2）。
  - 回调：**先持久化终态后回调**（CUT 基线 §9 规则 1）；AI-PM ACK 表示已幂等记录该终态；ProjC 收到 ACK 前按 §8.3 重发。
  - Task 请求：AI-PM **先持久创建 Task 后响应**（对齐 CUT 基线 §11.1「首次请求创建一个 Task 并返回其 Task ID」）；响应携带 `task_ref` 才算成功。
- **操作身份：** `request_uuid`（ProjC 签发，标识一次 ProjC 侧逻辑消费请求）；`reservation_key`（AI-PM 签发，仅用于预留操作的幂等重放，见 §8.1，不是请求身份）；`source_request_id`（ProjC 签发，标识一次逻辑 Task 创建请求）；`callback` 无独立身份，以 `request_uuid` + 终态值二元组仲裁。
- **异步性：** 提交后的 ProjC 域内处理时长不受本协议约束（可长期停留 `submitted`，§9.3）；AI-PM 不查询处理进度——本协议**刻意不定义**进度/状态查询端点（依据 CUT 基线 §7「AI-PM 不需要 processing 状态」，避免诱导 AI-PM 管理服务内部进度；丢失 ACK 的恢复手段是幂等重交，不是查询）。
- **取消：** 本协议无取消语义。CUT 是一次性不可变工作项（CUT 基线 §3.3）；已提交请求不可撤销，终态不可重开。预留未使用即自然过期（§8.1）。

## 4. 传输方式与端点

- **服务发现/基础地址（占位符；环境绑定值属部署配置，不入协议正文——D15-4）：**
  - ProjC 侧基址：`<PROJC_SERVICE_BASE_URL>`（部署配置；ProjC 服务上线前不存在）。
  - AI-PM 侧基址：`<AI_PM_BASE_URL>`（部署配置）。
  - 基址不含版本段；版本承载于请求体 `contract_version` 字段（§10）。
- **方法/路由（ProjC 边界；路由按服务分侧命名 `/projc` 后缀——设计候选 §8.1 绑定条件）：**

| 操作 | 方向 | 方法与路由 |
|---|---|---|
| 预留 | AI-PM → ProjC | `POST <PROJC_SERVICE_BASE_URL>/v1/cut/reservations` |
| 提交 | AI-PM → ProjC | `POST <PROJC_SERVICE_BASE_URL>/v1/cut/submissions` |
| 终态回调 | ProjC → AI-PM | `POST <AI_PM_BASE_URL>/v1/cut/callbacks/projc` |
| Task 请求 | ProjC → AI-PM | `POST <AI_PM_BASE_URL>/v1/cut/task-requests/projc` |

  路由与 PC 边界（`/v1/cut/callbacks/pc`、`/v1/cut/task-requests/pc`）**互不复用**：AI-PM 侧按 `/projc` 后缀路由到 ProjC 边界的处理面；不为 KB 发明本记录不覆盖的端点（KB 绑定将来可定义各自路由）。
- **内容类型/序列化/编码：** `application/json; charset=utf-8`；请求/响应体均为单个 JSON 对象；字段名区分大小写。
- **连接与分帧：** 每请求独立、无连接状态；无心跳、无流式分帧。
- **负载限制：**
  - CUT payload 规范化字节（§5.6）≤ **1 MiB**（1,048,576 字节；对齐 cognition-fs 单文件上限，IV-COG-REWRITE-001 §16.1.5——CUT 派生的 Markdown 内容受同一 1 MiB 上限约束，超限 payload 无法落入 ProjC 语料约束）。
  - 提交请求体整体 ≤ 1.25 MiB（payload 上限 + 信封余量）；超限 413 `PAYLOAD_TOO_LARGE`。
  - 预留/回调/Task 请求/全部响应体 ≤ 64 KiB。
- **环境特定配置：** 双向基址、token-service 地址、受众字面量、预留时效、告警通道——均为部署配置值，本记录只出现占位符。
- **TLS/服务身份：** 跨机部署必须 TLS；单机部署的最小传输保护、证书与服务身份预期——TBD（§14 Q-2，随部署任务）。
- **网络故障/连接重置：** 无状态请求/响应；调用方按 §8 判定可重试性，不得凭 5xx/超时推断写操作已生效或未生效；「是否已提交」的唯一判定手段是同 UUID 同 payload 幂等重交（§8.2）。

## 5. 线路契约

所有请求体必含 `contract_version` 字段（当前 `"1.0"`，string，必填；JSON 对象无序，不要求其为物理首字段）。请求信封中的**未知字段一律拒绝**（`VALIDATION_FAILED`，400）——信封完全由本记录定义，从严利于互操作调试；`payload` 对象内部对 ProjC 不透明，其内部字段不受本规则约束（由 §5.6 规范化与摘要完整性约束）。响应 MAY 携带本记录未列出的附加字段，消费方必须容忍未知响应字段。

### 5.1 预留（AI-PM → ProjC）

请求：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `reservation_key` | string | 是 | 否 | AI-PM 生成的 UUIDv4（小写连字符形），**在首次尝试前持久化**；幂等重放键（§8.1）；AI-PM 必须为每个 (CUT, 目标服务) 组合生成独立 key，绝不跨服务复用 |
| `tenant_id` | string | 是 | 否 | 租户标识（AI-PM 权威上下文；格式 = AI-PM 租户标识线路形态，本记录按不透明 string 承载） |

响应（200）：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `request_uuid` | string | 是 | 否 | **ProjC 生成的 UUIDv4**（小写连字符形），本次 ProjC 侧消费请求的唯一身份；幂等重放时返回**同一** UUID |
| `service` | string | 是 | 否 | 恒 `"projc"`（自标识，防错路由） |
| `expires_at` | string | 是 | 否 | 预留绝对过期时刻，RFC 3339 UTC（`YYYY-MM-DDTHH:mm:ss.sssZ`）；过期后服务拒绝向该 UUID 提交（CUT 基线 §5） |

- 预留时效：ProjC 服务配置项，默认 **15 分钟**，许可区间 [1 分钟, 24 小时]；绝对时刻随响应下发，调用方不得自行推算。
- 未使用且已过期的预留可被 ProjC 清理；一旦请求被持久提交，其身份与请求记录**永不被预留清理删除**（CUT 基线 §5）。

### 5.2 提交（AI-PM → ProjC）

请求：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `request_uuid` | string | 是 | 否 | 预留返回的 UUID |
| `tenant_id` | string | 是 | 否 | 必须与该 UUID 预留时的 `tenant_id` 一致，否则 `VALIDATION_FAILED` |
| `payload_digest` | string | 是 | 否 | `sha256:` + 64 位小写十六进制；对 `payload` 规范化字节（§5.6）的 SHA-256；AI-PM 在确认冻结时计算一次（CUT 基线 §3.2 步骤 6）并对三服务提交同一值 |
| `payload` | object | 是 | 否 | 完整冻结 CUT payload（JSON 对象）；ProjC 按域内规则解释其内容；其内部结构归 CUT payload 内容模型（跨边界议题 AMP-1），本记录只约束：可解析为 JSON 对象、可按 §5.6 规范化、规范化字节 ≤ 1 MiB |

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

### 5.3 终态回调（ProjC → AI-PM）

请求：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `service` | string | 是 | 否 | 恒 `"projc"`（自标识） |
| `request_uuid` | string | 是 | 否 | 原提交 UUID |
| `outcome` | string | 是 | 否 | `accepted` / `discarded` / `failed`（CUT 基线 §8 语义；线路不新增状态） |
| `decided_at` | string | 是 | 否 | ProjC 持久化终态的时刻，RFC 3339 UTC |
| `git_commit_sha` | string | `accepted` 必填，否则禁止 | 是 | 算法标记的完整 commit OID（`sha1:` 或 `sha256:` 前缀 + 十六进制；对齐 ProjC 候选 §5.4 OID 纪律与 PC 记录 §5.3 同款）；指向 ProjC 权威仓库中包含该 CUT 更新的提交（release/publication commit） |
| `project_id` | string | `accepted` 必填，否则禁止 | 是 | ProjC Project 目录标识（小写目录名，如 `proj-a`；**无 `anchor_kind`/`anchor_id` 维度**——ProjC 是一仓多 Project 目录拓扑，见设计候选 §8.1 绑定条件第 4 项；不透明 string 但形态为 Project 目录名）；形态细则（与 ProjC 实现冻结的 `ProjectDirName::parse` 规则集一致，congition `crates/projc-service/src/topo/layout.rs`）：非空、≤ 128 字节、单路径组件安全——小写 `[a-z0-9._-]`（大写拒绝、不映射，O-2 lowercase-on-disk 纪律），字符集排除路径分隔符（`/`、`\`），无 Windows 设备名（如 `con`/`aux.md`）、无尾点、无遍历片段（`..`） |
| `changed_paths` | array[string] | `accepted` 必填 | 是 | 仓库相对路径清单（1–200 项；`/` 分隔、相对、无 `.`/`..`/反斜杠/NUL/大小写碰撞——对齐 ProjC 候选 §5.2/§16.2 路径纪律）；超 200 项时填字典序前 200 项并置 `paths_truncated=true`——「足以定位更新」（CUT 基线 §8.1）的定位证据以 `git_commit_sha` 为权威，本清单为诊断性定位；路径含 `projects/<project_id>/` 前缀（仓库相对，含 Project 目录段） |
| `paths_truncated` | boolean | `accepted` 必填 | 是 | `true` = `changed_paths` 因上限截断、非完整清单；完整变更集恒以 `git_commit_sha` 指向的提交为准；非 `accepted` 回调缺省 |
| `reason` | string | `discarded`/`failed` 必填 | 是 | 简明结论（≤ 500 字符；`failed` 的 reason 必须是终局性判定的可诊断描述；临时性失败永不产生本回调） |

响应（200 = AI-PM 已幂等记录）：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `request_uuid` | string | 是 | 否 | 与请求一致 |
| `callback_state` | string | 是 | 否 | 恒 `recorded` |

- `accepted` 的完整前提在 ProjC 域内：Project 技术认知 Markdown 更新完成（经 cognition-fs + Writer 顺序执行路径）、提交进 ProjC 权威 Git 历史（**publication commit**——提案→决策→发布的发布协议终态；提案/决策 commit 不构成 `accepted` 定位）、终态（含 commit SHA 与定位）**持久化先于回调**。push 不是前提——ProjC 定时 push，push 失败不改变已记录的 `accepted`（IV-COG-REWRITE-001 §16）。
- 回调仅在终态发生时发出，每请求至多一个逻辑终态；同 UUID 同终态重发无害（§8.3）。
- **无 anchor 维度**（与 PC 记录 §5.3 的字段级差异）：ProjC 回调**不得**携带 `anchor_kind`/`anchor_id` 字段（请求信封未知字段拒绝规则见 §5 前言）；定位由 `project_id` + `git_commit_sha` + `changed_paths` 三元组承担。
- **`project_id` 形态（Q-11）**：本版本按「Project 目录名」（小写 `[a-z0-9._-]`，与 ProjC 仓库 `projects/<project_id>/` 目录一致，O-2 大小写纪律）承载；`changed_paths` 为仓库相对路径并含 `projects/<project_id>/` 前缀（与 PC 记录 `changed_paths` 同为仓库相对路径，但 ProjC 侧必须含 Project 目录段，因单仓多 Project 拓扑下路径本身须可定位到 Project）。评审若要求更严形态（如 ULID `project_id`），须修订本记录并升版本。

### 5.4 ProjC 发起 Task 请求（ProjC → AI-PM）

请求：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `source` | string | 是 | 否 | 恒 `"projc"`（CUT 基线 §11.1 的来源服务身份；**`source="projc"` 命名空间与 `source="pc"` 天然隔离**——`(source, source_request_id)` 中 `source` 字面量即命名空间隔离键） |
| `source_request_id` | string | 是 | 否 | ProjC 生成的 UUIDv4，**首次发送前持久化**；AI-PM 以 `(source, source_request_id)` 幂等去重 |
| `tenant_id` | string | 是 | 否 | 租户上下文（AI-PM 校验其在 ProjC 服务许可范围内，§6.3） |
| `project_id` | string | 否 | 是 | 关联 ProjC Project 标识（一仓多 Project 目录形态；平台级待办可省略）；不透明 string；提供时形态同 §5.3 `project_id`：非空、≤ 128 字节、单路径组件安全（小写 `[a-z0-9._-]`，无设备名/尾点/遍历片段） |
| `source_cut_id` | string | 否 | 是 | 来源 CUT 标识（CUT 基线 §11.1「optional source CUT ID」；ProjC 从冻结 payload 的 `cut_id` 取用——该字段的存在性与定义归 AMP-1，未冻结前本字段置空或以域内已知值填充） |
| `purpose` | string | 是 | 否 | 请求目的（≤ 200 字符） |
| `title` | string | 是 | 否 | Task 标题（≤ 200 字符） |
| `description` | string | 是 | 否 | Task 描述（≤ 4000 字符） |
| `related_refs` | array | 否 | 是 | 关联引用（0–20 项，每项 `{ref_kind, ref_value}`；ProjC 边界 `ref_kind` 枚举 = `cut` / `proposal` / `projc_object` / `projc_relationship`，`ref_value` 为不透明 string——ProjC 内部 proposal/object/relationship 标识语义承载；**该枚举为 ProjC 边界扩展**，依 PC 记录 §5.4 明文「KB/ProjC 绑定可扩展」；`pc_object` 不在 ProjC 边界枚举内） |

响应（200 = AI-PM 已持久创建或已存在既有 Task）：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 |
|---|---|---|---:|---|
| `contract_version` | string | 是 | 否 | 恒 `"1.0"` |
| `source` / `source_request_id` | string | 是 | 否 | 与请求一致 |
| `task_ref` | string | 是 | 否 | AI-PM 分配的 Task 引用（不透明 string；AI-PM 是 Task 身份权威） |
| `task_created` | boolean | 是 | 否 | `true` = 本次请求首次创建；`false` = 幂等重放既有 Task（供 ProjC 恢复/对账诊断） |

- 语义对齐：CUT 基线 §11.1（同键同内容 → 原 Task ID；同键异内容 → 拒绝不覆盖；超时/丢响应 → 同键同内容重试）+ ProjC 候选 §8.3（ProjC 只记录返回的外部 Task 引用，不复制 Task 状态为 ProjC 事实；`todo.md` 仅本地跟进清单/可重建提醒，不是 Task 权威，不与 AI-PM 形成双向生命周期）。
- 与 PC 记录 §5.4 同款调和：ProjC 只有在**持久创建完成后**才返回 200 + `task_ref`；不存在「已受理待创建」中间态；不得把任何不带 `task_ref` 的响应当作创建成功。

### 5.5 标识符与时间戳

- `request_uuid` / `reservation_key` / `source_request_id`：UUIDv4，小写连字符形（8-4-4-4-12）；各自作用域唯一（UUID 空间碰撞即错误，ProjC/AI-PM 侧以唯一约束兜底）。选 UUIDv4 理由：无中央协调、预留生命周期短、无时序需求；ProjC 对象身份的 ULID 规则（P-2/D15-6）**不适用于**请求 UUID——那是对象身份决策，CUT 基线明文要求「服务生成的请求 UUID」。
- `task_ref`：AI-PM 权威分配，本记录按不透明 string 承载（ai-pm 内部为 UUID 形态属其实现事实，ProjC 不得解析依赖）。
- 全部时间戳：RFC 3339 UTC 固定形式 `YYYY-MM-DDTHH:mm:ss.sssZ`。
- 关联 ID：请求头 `X-Correlation-Id`（可选，UUID 字符串）：调用方生成、接收方原样记入日志与审计并在响应头回显；缺失时接收方自行生成。跨服务单请求追踪的完整传播——TBD（§14 Q-6）。

### 5.6 CUT payload 规范化与摘要（与 PC 0.1.1 §5.6 同款；单一摘要复用）

- **规范化算法：RFC 8785 JSON Canonicalization Scheme（JCS）。** 输入必须是有效 JSON 数据模型。**解析级可执行约束（ProjC 接收侧在本版本强制）**：拒绝重复对象键、非有限数值、未配对 surrogate、不可按 RFC 8785 规范化的输入、规范化字节 > 1 MiB。**建模规则（强制时点 = AMP-1 冻结后）**：「标识符与时间戳一律字符串」依赖 CUT payload 内容模型（AMP-1，未冻结），本版本 ProjC 接收侧**不**按此条拒绝 payload——该规则随 AMP-1 冻结并挂接后随版本升档生效，并列入 golden vectors 的建模类反例。解析级与建模级约束的 enforcement 归属以此划分为准。不做隐式 NFC/NFD Unicode 转换。
- **摘要输入：** JCS 输出的 UTF-8 字节，无 BOM、无附加空白、无末尾换行；**无域分离前缀**（见下）。
- **摘要值：** `sha256:` + 小写十六进制 SHA-256。
- **计算责任：** AI-PM 在用户确认冻结 payload 时计算一次（CUT 基线 §3.2 步骤 6 / §6.2），对 KB/PC/ProjC 三服务提交**同一**摘要值；ProjC 在提交校验时对接收 payload **重算并比对**，不一致即拒绝（`PAYLOAD_DIGEST_MISMATCH`，400，不可重试——内容已变，重试无意义）。
- **二选一理由（设计候选 §8.1 绑定条件第 1 项「单一摘要复用」；对 ProjC 的成立链条与 PC 记录 §5.6 相同）：** 在「ProjC 族域分离 SHA-256（`PROJC-PROPOSAL`/`PROJC-MANIFEST` 同族前缀——这些前缀仅用于 ProjC **域内** proposal/manifest 哈希，从不与 `payload_digest` 比较或互换）」与「直接复用 CUT 冻结 payload 摘要」之间选择**后者**：① CUT 基线 §6.2 明文「AI-PM 计算**一个** SHA-256 摘要并对三服务提交**相同**字节/内容」——服务族前缀会使同一 payload 在三个边界产生三个不同摘要，与已确认行为冲突；② 域分离的防混淆目的在此不成立：摘要只出现在本协议类型化的 `payload_digest` 字段中，从不与 ProjC 域内 proposal/manifest 哈希（带 `PROJC-PROPOSAL`/`PROJC-MANIFEST` 前缀）比较或互换；③ 单一摘要使跨服务诊断（同一 CUT 三侧比对）成为可能。不加前缀是 V1 决策；将来若加协议级前缀（三服务一致），属破坏性变更须升主版本（§10）。
- **规范化版本绑定：** `contract_version` 隐式绑定规范化 profile（`"1.0"` ⇒ RFC 8785 JCS、无前缀、上述输入约束）；算法或输入约束变更必须升版本。
- **golden vectors 义务：** 实现任务交付物（对齐 P-11 纪律）——实现前必须存在覆盖至少以下情形的测试向量，且跨语言实现逐字节一致：空对象、单/多键排序、Unicode（含 BMP 外与控制字符）、数值边界（-0、大指数）、重复键拒绝、非有限数拒绝、1 MiB 边界、digest 比对正反例。（ProjC 侧实现可复用现有 `jcs.rs` 手写 JCS 判例的 golden vectors，但必须在本边界独立验证通过。）

### 5.7 完整示例（逻辑示意；凭据与地址一律占位符）

预留：

```json
POST <PROJC_SERVICE_BASE_URL>/v1/cut/reservations
Authorization: Bearer <AI_PM_SERVICE_JWT>
X-Correlation-Id: <CORRELATION_UUID>

{ "contract_version": "1.0",
  "reservation_key": "018f3d2a-7c91-4b6e-9f21-3a5c8d90e1b4",
  "tenant_id": "<TENANT_ID>" }
```

```json
200 OK
{ "contract_version": "1.0",
  "request_uuid": "7d1e5f60-2b3a-4c8d-8e9f-0a1b2c3d4e5f",
  "service": "projc",
  "expires_at": "2026-12-24T10:30:00.000Z" }
```

提交（payload 为占位对象）：

```json
POST <PROJC_SERVICE_BASE_URL>/v1/cut/submissions
{ "contract_version": "1.0",
  "request_uuid": "7d1e5f60-2b3a-4c8d-8e9f-0a1b2c3d4e5f",
  "tenant_id": "<TENANT_ID>",
  "payload_digest": "sha256:3f5a...（64 位十六进制）",
  "payload": { "…": "冻结 CUT payload（结构归 AMP-1）" } }
```

```json
200 OK
{ "contract_version": "1.0",
  "request_uuid": "7d1e5f60-2b3a-4c8d-8e9f-0a1b2c3d4e5f",
  "state": "submitted",
  "payload_digest": "sha256:3f5a...（64 位十六进制）",
  "received_at": "2026-12-24T10:17:12.345Z" }
```

回调（accepted；`project_id` 替代 PC 的 anchor 对）：

```json
POST <AI_PM_BASE_URL>/v1/cut/callbacks/projc
Authorization: Bearer <PROJC_SERVICE_JWT>
{ "contract_version": "1.0",
  "service": "projc",
  "request_uuid": "7d1e5f60-2b3a-4c8d-8e9f-0a1b2c3d4e5f",
  "outcome": "accepted",
  "decided_at": "2026-12-24T11:02:40.000Z",
  "git_commit_sha": "sha1:b89f4c1d...（完整 OID）",
  "project_id": "proj-a",
  "changed_paths": ["projects/proj-a/objects/<ULID>.md", "projects/proj-a/versions/v3.json"],
  "paths_truncated": false }
```

```json
200 OK
{ "contract_version": "1.0",
  "request_uuid": "7d1e5f60-2b3a-4c8d-8e9f-0a1b2c3d4e5f",
  "callback_state": "recorded" }
```

无效示例：同 `request_uuid` 重交但 `payload_digest` 不同 → `409 IDEMPOTENCY_CONFLICT`，响应体 `{"error":{"code":"IDEMPOTENCY_CONFLICT","message":"…","retryable":false}}`；原请求与原摘要保留，绝不覆盖（CUT 基线 §6.2）。同 UUID 同终态重发 → `200 recorded`（幂等）；同 UUID 异终态 → `409 CALLBACK_CONFLICT`；未知 UUID → `404 CALLBACK_UNKNOWN_REQUEST`。

## 6. 身份、权威性与权限

### 6.1 鉴权链（TB-002）

两个方向均为：调用方持平台签发的 **Bootstrap Token** 向 token-service 换取短时 **Service JWT**（`sub=<调用方服务 owner>`，`aud=<目标服务受众>`）；签发侧校验 owner→audience grant（TB-004：grant 由平台 Bootstrap/幂等 ensure 插入，**不由 AI-PM 或 ProjC 自行声明**）；接收侧校验签名、有效期与**精确 aud**。接入实现统一使用平台 common-jwt，不自建铸造/续期；401 后的一次性恢复对齐 SJA-03（TB-001 执行要点：认证失败恢复走集中定义策略，不分叉重试循环）。

- AI-PM → ProjC（预留/提交）：`sub=ai-pm`，`aud=<ProjC 服务受众>`；ProjC 验签后校验 `sub` 为 AI-PM 的服务 owner 身份。
- ProjC → AI-PM（回调/Task 请求）：`sub=<ProjC 服务 owner>`，`aud=<AI-PM 受众>`；AI-PM 验签后校验 `sub` 在其认知服务调用方配置内（§6.3）。
- 服务 owner 与受众的字面量值是部署身份决策——TBD（§14 Q-1）；本记录只冻结机制。

### 6.2 授权语义

- 预留/提交：AI-PM 以服务身份调用；授权 = ProjC 确认调用方为已配置的 AI-PM 服务主体且 `tenant_id` 在 ProjC 服务许可租户范围内；未许可租户 → 403 `AUTHORIZATION_DENIED`。CUT 的**内容授权**（用户确认）已在 AI-PM 侧完成（CUT 基线 §3.2），不在本协议重复验证——ProjC 无人类确认关口可加（CUT 基线 §8.1：KB 不得加第二通用人工确认；ProjC 的受保护决策关口是域内提案/决策/发布关口，不是提交关口）。
- 回调：授权 = AI-PM 确认调用方为已配置的 ProjC 服务主体；`request_uuid` 必须命中 AI-PM 分发跟踪记录，且该记录的目标服务 = `projc`。
- Task 请求：授权 = 同回调 + AI-PM 侧服务调用方允许清单（按服务 × 租户粒度配置）；Task 创建是 AI-PM 权威内的登记动作，**不需要人类批准门**（CUT 基线 §11 赋予服务请求创建的权利；Task 本身是跟踪对象，不是受保护人类决策）。更细粒度 RBAC——TBD（§14 Q-5）。

### 6.3 租户与范围

- 全部请求携带 `tenant_id`；ProjC 侧以「预留时记录的租户」为该请求的终身租户锚：提交租户不一致 → 拒绝；回调无租户字段（靠 UUID 归属原请求）；Task 请求显式携带 `tenant_id`（§5.4）。
- 跨租户访问、未知租户、身份无法解析：一律 fail-closed 拒绝（401/403/404 按错误表）。
- 本协议不引入 Project 级 ACL 语义；ProjC 领域内 (tenant, project) 授权是 ProjC 域内事务（ProjC 候选 §6）。ProjC 的 Project 目录定位属路由/校验字段，不是授权字段（同 PC 记录 §6.3 原则）。

### 6.4 凭证管理面（TB-004 / D15-4）

- **签发与轮换：** ProjC 服务的 Bootstrap Token 由部署配置注入（占位符 `<PROJC_BOOTSTRAP_TOKEN>`；环境变量/秘密管理器形态随部署任务）；token-service `SYSTEM_GRANTS` 是 owner→audience grant 的单一真相源，上线时由平台 Bootstrap 幂等补插：(`ai-pm`, aud=`<ProjC 服务受众>`) 与 (`<ProjC 服务 owner>`, aud=`<AI-PM 受众>`)。Bootstrap Token 轮换后，SJA-02 后台续期自动取得新 Service JWT；接收侧对 401 的一次性恢复见 §6.1。
- **禁止事项（规范）：** 凭证、Bootstrap Token、Remote URL、环境绝对地址不得进入：认知 Markdown、CUT payload、本协议任何示例（IV-COG-REWRITE-001 §16 + D15-4 + 协议编写标准 §3.2）；审计与日志只记主体与摘要级事实，不记令牌。
- **审计：** 每次成功/被拒的预留、提交、回调、Task 请求记录：调用方服务身份、`tenant_id`、`request_uuid`（或 key/`source_request_id`）、操作、结果（含幂等重放/冲突区分）、`X-Correlation-Id`、时间。AI-PM 侧回调与 Task 记录归入其治理审计通道；ProjC 侧记录归入其运行记录（存储落点 = P-9 约束，随实现任务）。

## 7. 错误与拒绝行为

规范错误封装：`{"error": {"code": string, "message": string, "retryable": boolean}}`。未知错误码按不可重试处理并原样记录。**规范规则：传输/基础设施层面的任何临时性失败，不得映射为 CUT 终态 `failed`**（CUT 基线 §7/§8.3）——`failed` 只能由 ProjC 对「不可恢复、无法继续完成」的领域判定产生，且必须先持久化再回调；下表错误均**不产生**任何 CUT 终态。

| 错误码 | HTTP | 含义 | 可重试 | 可能已生效？ | 调用方操作 |
|---|---|---|---:|---:|---|
| `AUTHENTICATION_FAILED` | 401 | JWT 缺失/验签失败/aud 不符/过期 | 换新凭据后可 | 否 | 重新获取 Service JWT（SJA-03 一次性恢复） |
| `AUTHORIZATION_DENIED` | 403 | 调用方不在允许清单 / 租户不在许可范围 | 否 | 否 | 修正配置或停止调用 |
| `VALIDATION_FAILED` | 400 | 信封字段缺失/类型错/未知字段/租户与预留不一致 | 修正后可 | 否 | 修正请求 |
| `PAYLOAD_TOO_LARGE` | 413 | 请求体或规范化 payload 超 §4 限制 | 否（缩减后新请求） | 否 | 拆分/缩减；如内容确需超大，属 CUT 内容策略问题，回报 AI-PM 侧处理 |
| `PAYLOAD_DIGEST_MISMATCH` | 400 | 重算摘要 ≠ `payload_digest` | 否 | 否 | 内容已变；停止重交同 payload，按 AI-PM 内部流程处理（不得换摘要重交同 UUID） |
| `RESERVATION_NOT_FOUND` | 404 | UUID 无预留记录（含已被清理的未使用预留） | 否 | 否 | 重新预留（新 `reservation_key`）取得新 UUID |
| `RESERVATION_EXPIRED` | 410 | 预留存在但已过期（CUT 基线 §5 强制拒绝） | 否 | 否 | 重新预留取得**新** UUID；旧 UUID 弃用 |
| `RESERVATION_KEY_CONFLICT` | 409 | 同 `reservation_key` 携带不同 `tenant_id`/上下文 | 否 | 否 | 停止复用该 key；诊断 AI-PM 侧 key 管理 |
| `IDEMPOTENCY_CONFLICT` | 409 | 同 UUID 异 payload/摘要（CUT 基线 §6.2） | 否 | 原请求已生效 | 绝不覆盖原请求；按 AI-PM 内部流程处置 |
| `TASK_REQUEST_CONFLICT` | 409（AI-PM 侧） | 同 `(source, source_request_id)` 异内容指纹（CUT 基线 §11.1） | 否 | 原请求已生效（原 Task 不变） | 绝不覆盖原 Task；按 AI-PM 内部流程处置（§8.4） |
| `VERSION_UNSUPPORTED` | 400 | `contract_version` ≠ 本记录支持的版本（当前仅 `"1.0"`） | 否 | 否 | 调用方升级至双方约定的 `contract_version` 后重交；版本协商无自动机制（§10/§13） |
| `RATE_LIMITED` | 429 | 超 §8.5 限额 | 是（按 `Retry-After` 头） | 否 | 退避后重试 |
| `CALLBACK_CONFLICT` | 409（AI-PM 侧） | 同 UUID 但终态与已记录结果冲突（CUT 基线 §9） | 否 | AI-PM 已有记录 | ProjC 停止重发，转为诊断告警（重发无法修复身份冲突） |
| `CALLBACK_UNKNOWN_REQUEST` | 404（AI-PM 侧） | UUID 不在 AI-PM 跟踪记录（CUT 基线 §9：拒收并暴露诊断） | 否 | 否 | ProjC 停止重发，转为诊断告警 |
| `INTERNAL_ERROR` | 500 | 接收侧内部错误 | 谨慎（仅幂等操作） | 未定义 | 幂等语义下按 §8 重试；否则上报 |
| `SERVICE_UNAVAILABLE` | 503 | 接收侧过载/维护（未持久化） | 是（§8 退避） | 否 | 退避重试；ProjC 侧提交场景必须在不持久化的前提下返回 |

## 8. 截止时间、重试与幂等性

### 8.1 预留幂等与恢复（CUT 基线 §12 行 1 的定案）

- AI-PM 为每个 (CUT, 目标服务) 生成并持久化 `reservation_key`；预留请求丢失/超时/响应丢失 → **同 key 重发**；ProjC 对同 key 返回**同一** `request_uuid` 与同一 `expires_at`（绝不铸造第二个 UUID）。
- 预留过期未用 → AI-PM 生成**新** key 重新预留，取得新 UUID（CUT 基线 §5）；旧 UUID 作废。
- ProjC 清理策略：仅清理「未使用且过期」的预留；已消费（已提交）预留的身份与请求记录永不清理。清理调度为 ProjC 本地运维决策（TBD §14 Q-7 的保留数值一并核定）。

### 8.2 提交幂等（CUT 基线 §6.2）

- 同 UUID + 同 payload（重算摘要一致）→ 返回既有 ACK/当前状态（含终态重放），不产生第二个逻辑请求、不重复处理。
- 同 UUID + 异 payload/摘要 → 409 `IDEMPOTENCY_CONFLICT`，原请求保留。
- ACK 丢失/超时 → **同 UUID 同 payload 重交**直至获得可验证 ACK；这是「是否已提交」的唯一判定手段（§4）。**AI-PM 侧规范：提交 ACK 未决（未知成功与否）期间，AI-PM 不得为同一 CUT 发起新预留**——同 UUID 同 payload 重交是唯一恢复路径；ProjC 侧对 CUT-ID 的 Git 历史查重（IV-COG-REWRITE-001 §16.1.6）只是域内最后防线，不豁免本规则。
- 幂等仲裁的并发兜底：ProjC 侧对 `request_uuid` 建唯一约束；并发重交由唯一约束 + 既有记录比较仲裁，仅一个逻辑请求存在。
- 幂等记录保留期限：请求记录（身份+payload+摘要+状态）自终态起保留 ≥ 180 天（部署可延长；不可短于）；支撑同窗口内的重交恢复。

### 8.3 回调投递与重试（CUT 基线 §9 规则 1–6）

- 顺序：持久化终态（含证据）→ 投递回调 → 收到 200 `recorded` 才停。
- 重试：首次投递失败或 ACK 丢失 → 同 UUID 同终态同证据重发；退避 = 初始 60 s ± 20% 抖动，×2 递增，封顶 30 min，**无尝试次数上限**（CUT 基线 §9 规则 5：仅 ACK 能停止重试）；`CALLBACK_CONFLICT`/`CALLBACK_UNKNOWN_REQUEST` 除外——二者停止重发转诊断告警（§7）。
- 重启恢复：ProjC 必须从持久投递记录（outbox 语义）恢复未 ACK 的回调投递（CUT 基线 §9 规则 6）；投递记录 ACK 后保留 ≥ 30 天。
- 告警：单条回调未 ACK 持续 > 24 h 或尝试 > 20 次时产生运维告警（通道随部署配置，§14 Q-6）。
- 投递保证声明：**至少一次投递 + AI-PM 幂等接收 ⇒ 效果上一次记录**；不声明恰好一次（协议编写标准 §3.7）。

### 8.4 Task 请求幂等（CUT 基线 §11.1）

- ProjC 首发前持久化 `source_request_id`；超时/丢响应 → 同键同内容重试；AI-PM 同键同内容（正文规范化指纹比对：JCS §5.6 同族规范化后 SHA-256，AI-PM 计算）→ 返回原 `task_ref`；同键异指纹 → 409 `TASK_REQUEST_CONFLICT`（同 `IDEMPOTENCY_CONFLICT` 形态），原请求不覆盖。
- AI-PM 不可用时：ProjC 持久保留请求意图，按退避重试并告警（ProjC 候选 §8.3）；`todo.md` 修复走「幂等重取同一 `task_ref`」路径（CUT 基线 §11.2）。
- 并发兜底：AI-PM 对 `(source, source_request_id)` 唯一约束；命名空间隔离——`source="projc"` 与 `source="pc"` 在唯一约束中天然分离，不互相撞键。

### 8.5 截止时间与限额

- 客户端连接超时 5 s；整体请求超时：预留 15 s、提交 60 s、回调投递 30 s、Task 请求 30 s。
- 服务端处理预算：预留/提交/回调/Task 各自在上述整体预算内完成校验+持久化+响应；无法在预算内完成持久化时，必须**在持久化前**返回 503（不得悬挂连接、不得持久化一半）。
- 速率/并发（规范默认，部署可上调）：预留 ≤ 60 次/分钟/调用方主体；每租户未达终态（`submitted` 存续中）请求 ≤ 200 条；超限 429 + `Retry-After`。理由：CUT 为人类逐条确认的低频项，限额仅为滥用防护，不得成为正常分发的实际瓶颈。
- 上述数值（预留默认时效、退避参数、保留期限、限额）为本版本规范默认；Owner/评审可调整，调整须在本记录变更历史留痕并保持两侧同步。

## 9. 顺序与状态机

### 9.1 ProjC 侧请求工作项状态机（ProjC 拥有）

| 当前状态 | 输入/事件 | 下一状态 | 负责人 | 重复/过期行为 |
|---|---|---|---|---|
| （无） | 有效预留 | `reserved` | ProjC | 同 key 重放返回原 UUID |
| `reserved` | 有效提交（校验+持久化完成） | `submitted` | ProjC | 见提交幂等行 |
| `reserved` | 过期且未被提交 | `expired`（可清理） | ProjC | 提交一律 410；清理只针对未使用 |
| `submitted` | ProjC 域内决策完成且终态已持久化 | `accepted` / `discarded` / `failed`（终态，不可重开） | ProjC | 终态后重交返回既有终态（§5.2 `terminal`） |
| `submitted` | 临时性内部失败 | `submitted`（不变） | ProjC | 内部重试/恢复；**禁止**超时转 `failed` |
| `submitted` | 人工/技术终局判定无法完成 | `failed` | ProjC | 必须先持久化再回调 |

- `submitted → accepted` 的完整前提 = ProjC 候选 §8.2 第 7–10 步 + §5.4 发布协议：提案冻结（freeze commit）→ 人类决策（decision record）→ 发布（publication commit：canonical 写入、manifest 校验、可达性验证）→ 终态持久记录（commit SHA + `project_id` + `changed_paths`）→ 回调。**提案/决策 commit 本身不构成 `accepted`**；受保护决策可等待任意久（§9.3）。
- `submitted → discarded` 允许场景：域内评估不吸收（正常，含 CUT 内容不属于 Project 技术认知、对象类型/kind 关闭、spec_version 不支持无法吸收等），或人类明确拒绝 proposal 且 ProjC 已完成该 CUT 处理（记录拒绝原因，ProjC 候选 §8.2）。
- 一个 CUT 最多产生一个知识 Publication（§16.1.6 固定）；commit 失败/中断的恢复由 ProjC 域内协议处理（发布幂等探测——既有 publication commit 即重建回执），不改变本线路终态语义。**CUT 标识进 commit message（完整 CUT ID）**是域内实现义务（ProjC 候选 §8.2 第 8 步 + §16.1.6 原文），本线路不携带也不校验该字段。

### 9.2 回调投递子状态（ProjC 拥有，独立于工作项状态）

`pending` →（收到 200 `recorded`）`delivered`；`pending` →（409/404 诊断拒绝）`rejected_diagnostic`（停止重发 + 告警）；`pending` 在进程重启后恢复投递。

### 9.3 AI-PM 跟踪状态机（AI-PM 拥有；对齐 CUT 基线 §7）

`reserved` → `submitted`（ACK）→ `accepted` / `discarded` / `failed`（回调）。规范规则：

- **长期非终态支持（设计候选 §8.1 绑定条件第 2 项）：** `submitted` 是稳定合法状态，**无最长停留时限**；AI-PM 不得因停留时长、无进展或运维压力把请求置为 `failed`；ProjC 侧（AI-PM 的回调端点）**接受任意时刻到达的回调**，不设回调截止、不因停留时长拒收——受保护决策可以合法等待任意久（等待人类提案决策/发布批准）。等待期间 ProjC 保存本地待处理关联/跟进队列（ProjC 域内行为，非线路义务；含 `todo.md` 本地跟进清单）；等待、超时无人响应不得自动映射 `failed`，也不得自动批准/拒绝（ProjC 候选 §8.1 原文语义）。
- 无 `processing` 状态、无进度查询端点（§3）；三服务结果独立、可不同，无全局汇总态（CUT 基线 §7/§10/§13）。
- 回调冲突/未知 UUID：拒收 + 暴露诊断，不改既有记录（CUT 基线 §9）。

## 10. 版本与兼容性

- **版本位置：** 每个请求/响应体必填 `contract_version`（当前 `"1.0"`）；路由无版本段。
- **版本门控：** 接收方收到 `contract_version` ≠ 其支持版本（当前 `"1.0"`）的请求时，必须以 400 `VERSION_UNSUPPORTED` 拒绝——**无自动协商、无降级路径**；版本升级按 §13 的两侧同步顺序执行，协商机制属未来设计（TBD，§14）。C-23 为对应一致性场景。
- **版本空间独立性：** 各边界契约版本空间独立；本记录的 `contract_version` 门控仅约束 ProjC 边界，与 PC 记录（`IVP-AI-PM-PC-CUT-001`）及未来 KB 绑定记录的版本号无联动义务，单侧升版不构成对侧门控变化。
- **向后兼容变更（可升次版本）：** 响应新增可选字段；请求新增**可选**字段（两侧同步发布，旧接收方按「未知请求字段拒绝」规则须先升级接收方再启用——发布顺序见 §13）；新增错误码（不可重试语义默认）。
- **破坏性变更（必须升主版本并经双方评审）：** 删除/改义/必填化既有字段；摘要算法、规范化 profile、状态枚举、路由变更；鉴权机制变更；限额/时效参数的语义性收紧。
- **未知字段处理：** 请求信封未知字段拒绝（§5 前言）；响应未知字段必须容忍。
- **弃用窗口：** 未定义——TBD（首个消费实现接入后再定，§14 Q-8）。
- **单版本运行：** V1 无双版本并行；升级 = 两侧按 §13 顺序切换。

## 11. 可观测性与运维

- **关联：** `X-Correlation-Id` 传播（§5.5）；两侧日志必须能以 `request_uuid`（预留/提交/回调）或 `(source, source_request_id)`（Task）跨服务定位单条链路。
- **必需日志字段：** 调用方服务身份、操作、`tenant_id`、请求身份、结果（成功/各错误码/幂等重放/冲突）、`X-Correlation-Id`、时间戳。
- **指标（最低集）：** 各操作成功/失败计数；提交幂等重放/冲突计数；回调投递尝试/ACK/诊断拒绝计数；未 ACK 回调存续时长；`submitted` 请求存续分布（仅观测，不得驱动自动终态）。
- **审计：** §6.4 审计字段；审计为追加式，不得由调用方改写。
- **脱敏：** 令牌/凭据零出现；`reason`/`description` 为人工可读文本，入日志前按部署脱敏策略处理。
- **告警/运行手册：** 未 ACK 回调 > 24 h、诊断拒绝发生、预留/提交错误率异常——TBD（通道与阈值随部署配置，§14 Q-6）。
- **支持追踪流程：** 以 `X-Correlation-Id` + 请求身份人工串联；完整分布式追踪——TBD（Q-6）。

## 12. 一致性与测试

以下为**待执行的一致性验收清单**（本记录 Draft 状态不含任何已通过证据）；实现任务必须以其为验收基线建立提供方/消费方契约测试（CUT 基线 §14 项 11）。**场景内容与 PC 0.1.1 C-1…C-25 同构**（形状复用），本表在 ProjC 边界逐项复现并补充 ProjC 特有场景（C-26 `project_id` 定位、C-27 无 anchor 字段拒绝）。

| 编号 | 场景 | 预期 |
|---|---|---|
| C-1 | 正路径：预留 → 提交（合法 payload）→ ACK `submitted` | ACK 先于持久化完成不出现；字段齐全 |
| C-2 | 预留幂等重放：同 `reservation_key` 重发 | 返回同一 `request_uuid`/`expires_at`，无第二个 UUID |
| C-3 | 预留过期后提交 | 410 `RESERVATION_EXPIRED`；新 key 预留后可提交 |
| C-4 | 摘要校验：payload 与 `payload_digest` 不一致 | 400 `PAYLOAD_DIGEST_MISMATCH`，不持久化 |
| C-5 | 提交幂等：同 UUID 同 payload 重交 | 返回既有状态/`received_at` 原值；无重复处理 |
| C-6 | 提交冲突：同 UUID 异 payload | 409 `IDEMPOTENCY_CONFLICT`；原请求保留 |
| C-7 | ACK 丢失恢复：重交同 UUID 同 payload | 获得既有 ACK（模拟首次持久化成功、响应丢失） |
| C-8 | 终态后重交 | 返回既有终态 + `terminal` 摘要；状态不变 |
| C-9 | 回调正路径：终态持久化后回调 accepted（含 SHA + `project_id` + `changed_paths`） | AI-PM 200 `recorded`；跟踪态 → `accepted` |
| C-10 | 回调重发：同 UUID 同终态重复投递 | AI-PM 幂等 200；记录不变 |
| C-11 | 回调冲突：同 UUID 异终态 | 409 `CALLBACK_CONFLICT`；既有记录保留；ProjC 停止重发 |
| C-12 | 未知 UUID 回调 | 404 `CALLBACK_UNKNOWN_REQUEST`；ProjC 停止重发 |
| C-13 | 回调重启恢复：投递未 ACK 时 ProjC 重启 | 从持久投递记录恢复重发直至 ACK |
| C-14 | 长期 pending：`submitted` 存续 ≥ 24 小时（模拟阈值，经时钟注入/测试配置实现，无须真实等待） | AI-PM 不转 `failed`；无自动终态；回调随时可被接受 |
| C-15 | 临时失败不终态：ProjC 内部 Git 临时故障期间提交的请求 | 请求保持 `submitted`；恢复后照常出终态 |
| C-16 | Task 正路径 + 幂等重放 | 同键同内容 → 原 `task_ref`，`task_created=false`；`source="projc"` |
| C-17 | Task 冲突：同键异内容 | 409 `TASK_REQUEST_CONFLICT`；原 Task 不变 |
| C-18 | 鉴权负路径：缺 JWT/错 aud/过期 JWT | 401 `AUTHENTICATION_FAILED` |
| C-19 | 授权负路径：未配置调用方/未许可租户 | 403 `AUTHORIZATION_DENIED` |
| C-20 | 限额：超预留速率或并发上限 | 429 + `Retry-After` |
| C-21 | 请求信封未知字段 | 400 `VALIDATION_FAILED` |
| C-22 | 规范化 golden vectors：§5.6 向量集跨语言逐字节一致 | 全部一致；含 1 MiB 边界 |
| C-23 | 版本不匹配：`contract_version` = `"2.0"` | 400 `VERSION_UNSUPPORTED`；不持久化；无协商 |
| C-24 | 负载上限：规范化 payload > 1 MiB / 请求体 > 1.25 MiB | 413 `PAYLOAD_TOO_LARGE`；不持久化 |
| C-25 | 提交租户不一致：提交 `tenant_id` ≠ 预留时租户 | 400 `VALIDATION_FAILED`；不持久化 |
| C-26（ProjC 特有） | accepted 回调必含 `project_id`（无 anchor 维度）；`project_id` 缺失/形态非法/非 Project 目录名 | 缺失/非法 → 400 `VALIDATION_FAILED`（信封字段约束）；回调不产生终态 |
| C-27（ProjC 特有） | 回调信封携带 `anchor_kind`/`anchor_id`（PC 侧字段） | 400 `VALIDATION_FAILED`（请求信封未知字段拒绝；ProjC 边界无 anchor 维度） |

## 13. 发布与迁移

- **当前事实：** ProjC 服务本体（锚点拓扑、DomainObject 定义域、发布协议、治理面）已由 DEV-TASK-137 实现并测试；**CUT 消费线路未实现**（本记录批准前不得写任何 CUT 消费代码——硬前置门）；AI-PM 侧 `/projc` 接收端点未实现。本记录为 **Draft**，未经独立评审与 Owner 批准，不构成实现授权。
- **实现顺序（消费方=AI-PM 调用面 / 提供方=ProjC 侧先行冻结）：** ① 本记录经独立评审（MAJOR/MINOR 门）→ 修复 → 定向复核 → **Owner 批准**（Draft → Approved）→ ② ProjC 侧实现（预留/提交/持久化/outbox/回调投递/Task 请求）与 AI-PM 侧 `/projc` 接收端点各自实现并跑 C-1…C-27 → ③ 双边符合性验证 → ④ Owner 验收后升 Active。AI-PM 侧消费实现属另一仓库/任务，须单独授权。
- **前置条件：** ProjC 锚仓库已建（Owner GitHub 动作——单仓建仓不适用于「每锚点一仓」的 PC 模式，按设计候选 §12 随实现任务核定）——ProjC 权威仓库建立前，不得对任何 CUT 报告 `accepted`（PC 记录 §13 同款守卫）；golden vectors 已产出并跨语言验证（§5.6）；**CUT payload 内容模型（AMP-1）**的冻结时点与 PROJC-CUT 冻结时点的先后关系由 Owner 排序（§14 Q-3 / 设计候选 §12-O5）——本记录不阻塞于 AMP-1，但域内处理需 AMP-1 冻结后的 payload 语义（同 PC 记录 Q-3 口径）。
- **回滚：** 功能开关/回滚方案随实现任务设计；协议层无独立回滚面。
- **迁移：** 无数据迁移（ProjC 无遗留 CUT 存量）。

## 14. 未决问题与决策

| ID | 问题 | 负责人 | 是否阻塞 | 解决方案/证据 |
|---|---|---|---:|---|
| Q-1 | 服务 owner 与受众的字面量命名（`<ProjC 服务 owner>`/`<ProjC 服务受众>` 等） | 部署方 + 平台 | 实现前是 | 随 ProjC 服务实现/部署任务核定（TB-004 Bootstrap 记录） |
| Q-2 | TLS 终止、单机部署最小传输保护、证书/服务身份预期 | 部署方 | 跨机部署前是 | 部署任务核定 |
| Q-3 | **CUT payload 内容模型（跨边界）**：payload 必备字段（至少 `cut_id`、租户上下文约定、正文结构、来源溯源字段）未在任何权威文档定义 | CUT 基线负责人 + Owner | ProjC 实现前是（线路面不阻塞，域内处理阻塞） | 修订提案 AMP-1；按协议流程走 CUT 基线修订。**冻结时点与 PROJC-CUT 的先后关系由 Owner 排序**（设计候选 §12-O5；同 PC 记录 Q-3 口径） |
| Q-4 | ProjC 侧运行存储技术选型与回执/记录落点 | ProjC 实现任务 + Owner | 实现前是 | P-9/D17-9：本记录只冻结「必须持久化什么/顺序」，选型随实现任务经 Owner 批准 |
| Q-5 | AI-PM 侧认知服务调用方允许清单的配置模型与细粒度 RBAC | AI-PM 侧实现任务 | AI-PM 侧实现前是 | 随 AI-PM 消费实现任务设计 |
| Q-6 | 告警通道、阈值、完整分布式追踪传播 | 部署方 + 两侧实现任务 | 否 | 运维设计随实现/部署任务 |
| Q-7 | 保留期限终值（请求记录 180 天、投递记录 30 天、预留清理宽限）与预留默认时效确认 | Owner（评审时可调整） | 否 | 本记录 §8 数值为规范默认，评审/批准时定案 |
| Q-8 | 弃用窗口与首个消费实现接入后的版本策略 | 两侧负责人 | 否 | 首次接入后补 |
| Q-9 | ProjC 读取侧协议（`IVP-PROJC-SERVICE-001`）独立建立 | 另立任务 | 否 | 与本记录无关（DEV-TASK-137 非目标；目录位置预留） |
| Q-10 | KB 边界绑定与本记录/PC 记录的复用/统一 | 后续边界任务 | 否 | 不阻塞 ProjC 边界；KB 不适用「project_id 定位」形状时另库定案 |
| Q-11 | **`project_id` 校验形态与回调定位路径前缀** | ProjC 实现任务 + 评审 | 否（评审可裁） | §5.3 采用「Project 目录名（小写）+ `changed_paths` 含 `projects/<project_id>/` 前缀（仓库相对）」；形态细则已按实现现状写全（非空、≤128 字节、单路径组件安全——小写 `[a-z0-9._-]`、无设备名/尾点/遍历片段；congition `layout.rs` `ProjectDirName::parse` 实态），随本记录批准由 Owner 定案（建议见 DEV-REVIEW-143 §9-1）；评审若要求更严形态（如 ULID project_id）须修订本记录 |

## 15. 变更历史

| 版本 | 日期 | 变更 | 兼容性 | 批准人/证据 |
|---|---|---|---|---|
| 0.1.0 | 2026-12-24 | 初始草稿：ProjC 边界四操作（预留/提交/回调/Task 请求）线路定案——复用 PC 0.1.1 形状；路由 `/v1/cut/{reservations,submissions}` + `/v1/cut/callbacks/projc` + `/v1/cut/task-requests/projc`，`service: "projc"`；TB-002/TB-004 鉴权链；JCS 规范化 + 单一 SHA-256 摘要（无前缀，二选一理由 §5.6）；回调定位字段 `git_commit_sha` + `project_id` + `changed_paths`（含 `paths_truncated`，**无 anchor 维度**）；Task 请求 `ref_kind` 枚举扩展 `cut`/`proposal`/`projc_object`/`projc_relationship`；`source="projc"` 命名空间隔离；长期非终态规范块；C-1…C-25 + C-26/C-27；修订提案 AMP-1 上报 | 未启用；Draft，不构成实现授权 | DEV-TASK-137 执行会话候选稿；来源基线见文件头；待独立评审 + Owner 批准 |
| 0.1.0（修订轮 1） | 2026-12-24 | 依据 DEV-REVIEW-143（blob `33a52712`）M-1…M-6 修订：§5.7 accepted 回调示例补 `"paths_truncated": false`（M-1）；§13 前置条件补「ProjC 权威仓库建立前，不得对任何 CUT 报告 `accepted`」规范守卫（M-2，PC 0.1.1 §13 同款）；§5.3/§5.4 `project_id` 行 + Q-11 补线路形态细则——非空、≤128 字节、单路径组件安全（小写 `[a-z0-9._-]`、无设备名/尾点/遍历片段），规则集逐条以 congition `71f60b8` `crates/projc-service/src/topo/layout.rs` `ProjectDirName::parse` 实态为准（M-3，Q-11 保持开放，随批准由 Owner 定案）；§4 1 MiB 限额理由句收窄（M-4，限额数值不变）；§10 补「各边界契约版本空间独立」声明（M-6）；result 归档 README §6 追加登记两项未单列差异 ⑥⑦（M-5） | 零线路语义变更；未启用；维持 Draft 0.1.0，不构成实现授权、不构成批准 | 控制会话修复轮执行代理（Owner 授权直接启动）；依据 DEV-REVIEW-143 blob `33a52712` @ `2550a365`；待定向复核 + Owner 批准 |
| 0.1.0（批准） | 2026-12-25 | Owner「143 批准」——Draft → **Approved**：0.1.0 全文（含修订轮 1 的 M-1…M-6）整体获批；**批准≠实现授权**（CUT 消费实现另立任务独立授权）、≠启用授权；§13「ProjC 权威仓库建立前，不得对任何 CUT 报告 `accepted`」守卫随批准继续有效；Q-11 `project_id` 线路形态细则随批准生效（M-3 所指 congition `71f60b8` 实态规则集）；DEV-REVIEW-143 续轮定向复核返回后随登记回填 | 未启用；Approved；CUT 消费实现待独立授权任务 | Owner；记录：控制会话 |

## 16. 绑定条件对照（设计候选 §8.1 七项 → 本记录落点）

| # | 绑定条件（候选 §8.1） | 本记录落点 |
|---|---|---|
| 1 | 单一摘要复用（三服务同一 `payload_digest`，无服务族前缀） | §5.6 规范块 + 二选一理由第 ③ 条（与 PC 记录 §5.6 同款） |
| 2 | 长期非终态（`submitted` 无时限、回调随时可接受、不自动转 `failed`） | §9.3 规范块 + C-14 |
| 3 | 路由（`/v1/cut/{reservations,submissions}`、`/v1/cut/callbacks/projc`、`/v1/cut/task-requests/projc`、`service: "projc"`） | §4 路由表 + §5 各响应字段 |
| 4 | 回调定位字段（`git_commit_sha` + `project_id` + `changed_paths`，无 `anchor_kind`/`anchor_id`） | §5.3 字段表 + 无 anchor 维度注 + C-26/C-27 |
| 5 | Task 请求 `ref_kind` 枚举扩展（`cut`/`proposal`/`projc_object`/`projc_relationship`） | §5.4 `related_refs` 行 |
| 6 | payload 内容模型挂接 AMP-1（冻结时点先后由 Owner 排序，§12-O5） | §13 前置条件 + §14 Q-3 |
| 7 | `source_request_id`/`reservation_key` 作用域与 PC 独立命名空间（`source="projc"`） | §5.4 `source` 行 + §8.4 并发兜底段 |
