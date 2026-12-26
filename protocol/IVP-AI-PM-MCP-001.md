# IVP-AI-PM-MCP-001 — 外部 Harness/Agent ↔ ai-pm 内嵌 `/mcp` 通信边界

- 状态：**草稿（Draft）**——未经评审、未经批准、不构成任何实现授权；不得据本记录的 TBD 或示例臆造线路行为
- 版本：`0.2.1`
- 创建/更新日期：`2026-12-26`
- 提供方负责人：Idevance/ai-pm（pm-api 鉴权层 + pm-mcp 工具层；具体责任人 TBD）
- 消费方负责人：TBD（首个消费方为 OpenCode 等 Harness 的接入实现，派发前待定）
- 协议类型：MCP
- 传输方式/绑定：MCP Streamable HTTP（**无状态 JSON 模式**），作为路由挂在 ai-pm pm-api HTTP 服务的 `/mcp`
- 参与程序：`Idevance/ai-pm`（`apps/pm-api`、`crates/pm-mcp`）；外部 Harness/Agent 客户端（目标 Harness：OpenCode CLI 与桌面端）
- 规范机器可读模式：TBD——各工具入参 JSON Schema 由服务端在 `tools/list` 动态返回（由 `schemars` 从参数结构派生，`crates/pm-mcp/src/tools.rs` 各 `Args` 结构）；无静态机器可读制品
- 相关决策/需求/任务：[DEV-决策-014](../docs/开发/决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md)（D14-2 团队凭据设计确认；D14-6 采纳「为内嵌 `/mcp` 新建草案协议记录」（OD-10）——本记录即其产物；D14-12 增量 2 未授权）；DEV-REQ-004（1.0 alpha 自举）；DEV-计划-011（D2、D6）；DEV-TASK-084（Harness 接入 `/mcp` 与团队级凭据）；[DEV-决策-028](../docs/开发/决策/DEV-决策-028-断点D裁决-MCP执行解析工具-2026-12-26.md)（D28-1/D28-2：26→27 additive，`pm_resolve_execution`）；DEV-TASK-157（实现）；[执行边界：SEM、Runner、Harness 与 MCP](../docs/认知/执行-边界-SEM-运行器-执行框架-MCP.md) 2026-12-19 附记
- 来源基线：`Idevance/ai-pm` master `ccd0fba89e61ec8222ea45d4e51db6f68f174dc4`（只读导出快照；本记录只读源码，未构建、未运行、未探测任何主机）；`Idevance/dev-ai-om` main `7e81fe3556eedbec0f41f768f13a15c19e36171b`（起草开工时 HEAD）
- 起草者：项目控制会话委派的起草智能体（候选稿）

**证据标注约定。** 不加仓库前缀的 `路径:行号`（如 `crates/pm-mcp/src/server.rs:630`）均指 ai-pm 只读快照 `ccd0fba8` 中的文件；`dev-ai-om:` 前缀指本仓库。本记录没有把任何读到的东西写成已运行或已验证的行为；未读到的内容一律标 TBD（见 §14）。

## 1. 目的与边界

### 1.1 解决的问题

1.0 alpha 的外部 Harness（首个目标 OpenCode）不经过独立 MCP 网关，直接以 MCP 客户端身份访问 ai-pm 内嵌的 `/mcp` 接口获取任务上下文并提交结果。本记录把这一通信边界的传输形态、调用通道、工具清单、任务执行生命周期线路、错误模型、幂等与一致性测试登记为可独立实现与验收的协议记录。

### 1.2 `idevance-mcp` 的现阶段所指与两份 MCP 记录的关系

- 负责人决定（2026-12-19，[执行边界 2026-12-19 附记](../docs/认知/执行-边界-SEM-运行器-执行框架-MCP.md)）：在独立 MCP 网关（`Idevance/mcp`）实现并启用之前，执行边界文件中的 `idevance-mcp` 指 **ai-pm 内嵌的 `/mcp` 接口**，即本记录的提供方。1.0 alpha 不实施独立 MCP 网关。
- 本记录与 [IVP-MCP-AGENT-001](IVP-MCP-AGENT-001.md) **不是同一契约的两份副本**：IVP-MCP-AGENT-001 的提供方是独立网关（`Idevance/mcp` 仓库），其 `smark_*` 工具目录、凭据透传（P2）模型与错误词表只约束将来的网关实现，状态保持 Proposed、网关保持暂停（负责人 2026-12-19 决定）；本记录的提供方是 ai-pm 自身，工具名（`pm_*`）、通道模型、权限码与租约语义均以 ai-pm 实现为准。两者不得互相替代或混读：Harness 消费方实现以**本记录**为规范来源；将来网关启用时须另立或修订记录，不得悄悄沿用本记录的语义。
- 与 [IVP-AI-PM-HTTP-001](IVP-AI-PM-HTTP-001.md) 的分工：该记录是 ai-pm 后端 HTTP API 的清单位置（状态「full route-level extraction pending」），覆盖 REST 面；`/mcp` 是挂在同一 pm-api 进程内的独立路由面（`apps/pm-api/src/routes.rs:459`），其路由级协议由本记录承载，不在 IVP-AI-PM-HTTP-001 的展开范围内重复登记。设备凭据签发/撤销等 REST 管理路由（`apps/pm-api/src/pm_devices.rs:34-54`）属于 REST 面，归属 IVP-AI-PM-HTTP-001 或其后续扩写（见 DEV-TASK-084 设计 §4.12 第 1 条的 OD-10 归属讨论）。

### 1.3 范围

- 范围内：`/mcp` 路由的传输与端点语义；三类调用通道及其授权语义；27 个工具的清单、语义与权限；任务执行生命周期线路（领取/租约/续租/进度/提交）；HTTP 层与工具层错误模型；幂等与租约参数；一致性测试项。
- 范围外：ai-pm REST 业务与管理路由（归 IVP-AI-PM-HTTP-001）；Runner ↔ SEM 通道（归 IVP-SEM-RUNNER-* 系列）；Runner → Harness 的 taskId 引导启动契约（归将来的引导协议，见执行边界 2026-12-15 重申 §「协议字段必须明确」）；独立网关（归 IVP-MCP-AGENT-001，保持 Proposed）；Harness 产品本身的配置与运行。
- 领域对象负责人：Task、Run、Delivery、项目成员与审计记录由 AI-PM 拥有（[执行边界](../docs/认知/执行-边界-SEM-运行器-执行框架-MCP.md)职责表）；本协议的线路语义（工具名、参数、错误形态、租约签发）由提供方 ai-pm 拥有。
- 权威事实来源：本记录 §3-§11 的线路事实来自 ai-pm 快照 `ccd0fba8` 的实读，附 `路径:行号`；规范描述与代码不一致时，以双方共同评审后的协议修订为准，不得悄悄把代码当作已批准协议（`AGENTS.md` §1.3）。

## 2. 参与方与信任边界

| 参与方 | 角色 | 仓库/程序 | 进程/部署 | 所有权 |
|---|---|---|---|---|
| ai-pm pm-api + pm-mcp | 提供方（MCP 服务器） | `Idevance/ai-pm` | 单进程 HTTP 服务，`/mcp` 为内嵌路由 | 任务/Run/Delivery 业务权威；鉴权与授权判定；工具语义 |
| 外部 Harness/Agent | 消费方（MCP 客户端） | OpenCode 等（目标，非 Idevance 仓库） | 开发机/执行机上由人或 Runner 启动的进程 | 本地执行；通过 MCP 获取任务并提交结果 |
| Runner | 非本协议参与方 | `Idevance/runner-windows` 等 | 本地进程监督者 | 只启动/监督 Harness；**不得**持有或中转本协议的任何凭据、任务正文或业务载荷（执行边界强制规则 1、3、4；审计 F-05 处置意见，`dev-ai-om:protocol/SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15.md:98`） |

信任边界要点：

- **`taskId` 是选择器，不是授权。** 调用方提供的任何 Project/Task/Run 标识只用于定位；可见性与操作权由服务端按调用通道独立判定（§6）。工具层不可见一律返回 `NotFound`（「不可见即不存在」防 ID 探测，`crates/pm-mcp/src/caller.rs:12`、`:75-81`）。
- **认证在 HTTP 中间件层完成，工具层不重新认证。** 工具层只读取鉴权层注入的调用人上下文（`crates/pm-mcp/src/caller.rs:31-55`，无 IO）；设备声明的唯一校验点在 pm-api 的 `attach_device_claim`（`apps/pm-api/src/routes.rs:270-276`）。
- 租户/团队范围：所有授权谓词带租户配对，跨租户一律按不存在处理（`crates/pm-application/src/authz.rs:23-26`；数据库另有复合外键兜底）。
- 未知项：消费方进程的服务身份/指纹、TLS 终止位置——TBD（§14 Q-9）。

## 3. 交互生命周期

- **发起方：** 全部请求由消费方（MCP 客户端）发起；提供方不推送（无 SSE 通知、无服务端发起帧，`crates/pm-mcp/src/server.rs:10-15`）。
- **交互类型：** MCP JSON-RPC 2.0 方法（`initialize`、`tools/list`、`tools/call` 等）经 HTTP POST 同步请求/响应；每个 POST 得到一个普通 JSON 响应（`json_response(true)`，`crates/pm-mcp/src/server.rs:630-633`）。
- **同步/异步行为：** 单个 MCP 调用同步返回。业务上的长时间执行不在 MCP 会话内等待——领取任务后由消费方持有一次性租约异步执行，经 `pm_report_progress` 续租心跳，最后经 `pm_submit_result` 提交（§9）。
- **接收/完成语义：** 每个响应节点，请求已处理完毕（无「已接收待处理」中间态）。写类工具要么完成落库并返回结果，要么返回工具错误；不存在「受理后异步回调」。
- **操作身份：** 事件类写入返回 `event_id`；任务执行线路返回 `run_id` + `lease_token` + `lease_generation`（§9.2）。
- **取消：** 本协议层无取消机制。消费方不再续租即让租约过期，Run 回到可重领状态（`crates/pm-application/src/run_dispatch/claim.rs:351`、`:370`、`:451`）；命令面的 terminate 命令是平台 → 执行端的干预路径（§9.5），不是通用取消语义。其余取消行为 TBD。

## 4. 传输方式与端点

- **服务发现/基础地址：** ai-pm pm-api 基址（部署值，记 `<AI_PM_PUBLIC_BASE_URL>`；接入指引由该环境变量推导，`crates/pm-application/src/onboarding/mod.rs:33`、`:222`）。MCP 端点 = 基址 + `/mcp`（`apps/pm-api/src/routes.rs:459` `.nest("/mcp", mcp_router)`）。路径无版本段；版本语义见 §10。
- **方法/路由：** MCP Streamable HTTP 绑定在 `/mcp` 上，由 rmcp 3.8 的 `StreamableHttpService` 承载（`crates/pm-mcp/src/server.rs:622-635`）。配置为 `legacy_session_mode(false)` + `json_response(true)`：无状态 JSON 模式，不开会话、不存会话、不发 SSE 通知、不做 MCP OAuth（`crates/pm-mcp/src/server.rs:10-15`、`:630-633`）。rmcp 对 `GET /mcp`（SSE 打开）与 `DELETE /mcp`（会话终止）在该模式下的确切响应行为未核实——TBD（§14 Q-1）。
- **内容类型/序列化/编码：** JSON-RPC 2.0 over JSON（UTF-8）。请求头要求 `Authorization: Bearer <凭据>`（§6）；Host 头须命中白名单（下文）。MCP Streamable HTTP 规范层面的 `Accept` 头要求由 rmcp 执行，服务器侧的确切校验矩阵 TBD（§14 Q-1）。
- **连接与分帧：** 每请求独立、无连接状态；无心跳帧、无流式分帧。跨机访问不需要长连接。
- **负载限制：** 请求体上限 256 KiB（`MCP_BODY_LIMIT = 256 * 1024`，`apps/pm-api/src/auth.rs:594`）；超限返回 HTTP 413、错误码 `IAM_REQUEST_TOO_LARGE`（`apps/pm-api/src/auth.rs:647-660`）。该限制在 MCP 权限门内对 POST 生效（`off` 模式跳过该门——见 §6.1）。响应无对应限制值记录——TBD。
- **Host 白名单（DNS-rebinding 防护）：**
  - 默认恒放行回环：`localhost`、`127.0.0.1`、`::1`，不限端口（`crates/pm-mcp/src/server.rs:638-639`）。
  - 部署方经环境变量 `AI_PM_MCP_ALLOWED_HOSTS`（逗号分隔）追加额外 Host，与默认值**合并**（只增不减，永不替换/清空；`crates/pm-mcp/src/server.rs:611-621`、`:644-657`；`apps/pm-api/src/mcp_hosts.rs:7-13`）。
  - 条目语义沿用 rmcp：只写 `host` 表示不限端口；写 `host:port` 则端口须精确匹配（`apps/pm-api/src/mcp_hosts.rs:9`、`:71-74`）。
  - 空串/纯分隔符/空白项解析为 `None` = 只有回环默认，**不是**「放行全部」；解析结果永不为空（空名单在 rmcp 中等于放行全部 Host，本仓不开放这条路；`apps/pm-api/src/mcp_hosts.rs:33-48`；`crates/pm-mcp/src/server.rs:617-621`、`:640-656`）。
  - 不在名单内的 Host 请求被 rmcp 的 Host 校验拒绝；具体状态码由 rmcp 决定，本快照未核实——TBD（§14 Q-2；DEV-TASK-084 设计 §4.11 同样标注）。
- **跨机访问条件：** 部署须 (a) 把开发机请求实际携带的 Host 写入 `AI_PM_MCP_ALLOWED_HOSTS`；(b) 鉴权模式为 `jwks`（`off` 模式无凭据通道且仅限 dev/test 信任域，`apps/pm-api/src/main.rs:44-55`、`apps/pm-api/src/auth.rs:413-439`、`:444-489`）。生产取值取决于部署拓扑，本记录未探测 10.1.1.20——TBD（§14 Q-3）。
- **TLS/服务身份：** 本快照未见应用层 TLS 配置；部署入口的 TLS 终止与证书要求 TBD（§14 Q-9）。
- **网络故障/连接重置：** 无状态请求/响应，消费方按 HTTP 客户端常规重连；写操作的可重试性按 §8 判定，不得凭 5xx/超时推断。

## 5. 线路契约

### 5.1 请求帧（JSON-RPC 2.0）

MCP 方法帧为 JSON-RPC 2.0；本记录只固定以下服务端可观察行为，其余字段遵循 MCP 规范与 rmcp 实现：

| 字段 | 线路类型 | 必填 | 约束/语义 | 证据 |
|---|---|---:|---|---|
| `jsonrpc` | string | 是 | 恒 `"2.0"` | MCP 规范；rmcp 解析 |
| `id` | number/string | 是（请求帧） | 请求关联 ID；响应原样回带 | MCP 规范 |
| `method` | string | 是 | `initialize` / `notifications/initialized` / `tools/list` / `tools/call` / `ping` 等由 rmcp 支持的集合 | `crates/pm-mcp/src/server.rs:604-605`（ServerHandler 委托 rmcp 默认实现） |
| `params.name` | string | `tools/call` 必填 | 工具名，须在 §6.3 的 27 个工具内 | `apps/pm-api/src/auth.rs:675-685`（权限门解析此字段） |

未知字段处理：JSON-RPC 帧的未知字段由 rmcp/MCP 规则处理，本快照未逐一核实——TBD。

### 5.2 响应帧

| 字段 | 线路类型 | 必填 | 约束/语义 | 证据 |
|---|---|---:|---|---|
| `result.content` | 数组 | 工具结果必备 | `pm_*` 工具结果以结构化内容返回：服务端把工具返回的 JSON 值序列化为 structured content（`CallToolResult::structured`） | `crates/pm-mcp/src/server.rs:61-63` |
| `result.isError` | boolean | 失败时 | 工具函数返回 `ToolError` 时，服务器回 HTTP 200 + `isError: true` 的工具结果，错误文本在 content 中（前缀见 §7.2） | `crates/pm-mcp/src/server.rs:64-70` |
| HTTP 状态 | — | — | 工具层错误一律 HTTP 200 + `isError`；只有 HTTP 中间件层失败才产生 4xx（§7.1） | `crates/pm-mcp/src/server.rs:64-70`；`apps/pm-api/src/auth.rs:764-771` |

工具入参 JSON Schema：每个工具的精确入参模式由 `tools/list` 返回（`schemars` 从 `Args` 结构派生，如 `ClaimTaskArgs` `crates/pm-mcp/src/tools.rs:580-591`）。本记录不在 §5.1/5.2 展开全部 27 个工具的字段表（以 `tools/list` 实际返回为准）；执行生命周期四工具的关键字段在 §9 固定。

### 5.3 标识符与时间戳

- `project_id`/`task_id`/`run_id`/`event_id`/`document_id` 等：UUID（`Uuid` 类型参数，如 `crates/pm-mcp/src/tools.rs:584-586`）。`pm_submit_technical_design` 的 `task_ref` 是 UUID 字符串（非 UUID 即 `invalid request:` 错误，`crates/pm-mcp/src/tools.rs:175-179`）。
- `lease_token`：服务端生成的一次性明文令牌，仅在 `pm_claim_task` 响应中出现一次，库内只存 sha256 小写 hex（`crates/pm-application/src/run_dispatch/claim.rs:148`；`crates/pm-application/src/run_context.rs:63-75`）。
- `lease_generation`：执行权世代整数（i32）；token 与 generation 双验证，旧 generation 永不重新获得授权（`crates/pm-application/src/run_context.rs:129-142`）。
- 时间戳：`lease_expires_at` 等由 `chrono::DateTime<Utc>` 序列化（`crates/pm-application/src/run_dispatch/claim.rs:78`）；传输格式以 `tools/list`/响应实际 JSON 为准（RFC 3339 UTC 为基准口径）。
- 关联 ID：MCP `id` 仅在单请求内关联；跨服务请求关联/追踪传播——TBD（§14 Q-6）。

### 5.4 完整示例

以下示例按 MCP 通用形态与代码描述构造，**仅为示例，字段与取值以实现为准**；凭据一律占位符。

`initialize` 请求：

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "initialize",
  "params": {
    "protocolVersion": "<rmcp 3.8 协商值，以实现为准>",
    "capabilities": { "roots": {}, "sampling": {} },
    "clientInfo": { "name": "<HARNESS_NAME>", "version": "<VERSION>" }
  }
}
```

`initialize` 响应（服务器名/版本来自 `crates/pm-mcp/src/server.rs:604` `name = "ai-pm-mcp", version = "0.1.0"`；其余字段由 rmcp 生成）：

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "protocolVersion": "<rmcp 3.8 协商值，以实现为准>",
    "capabilities": { "tools": {} },
    "serverInfo": { "name": "ai-pm-mcp", "version": "0.1.0" }
  }
}
```

`tools/list` 请求/响应（示例截取两个工具；完整清单 §6.3）：

```json
{
  "jsonrpc": "2.0",
  "id": 2,
  "method": "tools/list"
}
```

```json
{
  "jsonrpc": "2.0",
  "id": 2,
  "result": {
    "tools": [
      {
        "name": "pm_claim_task",
        "description": "Claim the run of one specific task as an executor (Model A). ...",
        "inputSchema": { "type": "object", "properties": { "...": "以实现为准" } }
      },
      {
        "name": "pm_submit_result",
        "description": "Submit the delivery of one run: ...",
        "inputSchema": { "type": "object", "properties": { "...": "以实现为准" } }
      }
    ]
  }
}
```

验证失败示例（cpk_ 凭据打到非 `/mcp` 路由，HTTP 层 401）：

```json
HTTP/1.1 401 Unauthorized
Content-Type: application/json

{ "code": "IAM_AUTH_1007", "message": "client credentials are only valid on /mcp" }
```

（错误封装结构 `{ "code", "message" }` 来自 `apps/pm-api/src/auth.rs:764-771`。）

无效示例：`tools/call` 携带不存在的工具名——服务端行为（rmcp 未知工具响应形态）TBD（§14 Q-4）。

## 6. 身份、权威性与权限

### 6.1 鉴权链与中间件层序

鉴权开启（`AI_PM_AUTH_MODE=jwks`，默认 fail-closed，`apps/pm-api/src/main.rs:44-55`）时的中间件顺序（外→内）：`require_bearer` → `resolve_principal` → `require_active` → 路由；`/mcp` 内层再套 `require_mcp_permission` → `attach_device_claim` → rmcp 服务（`apps/pm-api/src/routes.rs:519-520`、`:600-635`、`:277-288`、`:459`）。`off` 模式只在 `AI_PM_ENV` 为 `dev`/`test` 时允许启动，注入固定 `dev-off` Owner 主体（`auth_mode="off"`），且 `/mcp` 权限门被跳过（`apps/pm-api/src/auth.rs:413-439`、`:444-489`；`apps/pm-api/src/routes.rs:284-288`）。**`off` 模式不构成生产形态，也不用于本协议的一致性验收**（团队凭据/CPK 规则全部依赖鉴权开启形态）。

凭据提取：`Authorization: Bearer <token>` 头优先；query 参数 `access_token` 回退**仅**适用于 SSE 端点 `/v1/pm/events/stream`，不适用于 `/mcp`（`apps/pm-api/src/auth.rs:687-706`）。

公开路径（免鉴权）：`/health`、`/.well-known/jwks.json`、`/install`、`/install/*`、`/v1/pm/setup/status`（`apps/pm-api/src/auth.rs:387-393`）。`/install` 系列提供执行端接入指引（只含配置片段与 `<API_KEY>` 占位符，无凭据，`apps/pm-api/src/auth.rs:378-386`）。

### 6.2 调用通道矩阵

| 通道 | 凭据形态 | `auth_mode` | 可见性口径 | `/mcp` 权限码门 | 人工决策门 | 状态 |
|---|---|---|---|---|---|---|
| ① lmms 人类 JWT | lmms token-service 签发的 RS256 JWT，本地 JWKS 验签，强制 `tid` claim | 由 `purpose` claim 权威判定（见下） | `interactive` → `TrustedHuman`（owning Team 有效人类成员即可见）；`api_key`/`unknown` → `ExplicitGrant`（仅显式 `core.project_member` 行） | **不做权限码校验**（lmms 1.9.0 起 JWT 不携带 `PM_*`，权限门对非 `client-registry` 通道直接放行） | `interactive` 放行 | 已实现 |
| ② `cpk_` 设备凭据（个人归属） | `cpk_` 前缀 Client 凭据（设备单列，库内只有 sha256） | `"client_credential"` | `ExplicitGrant`（owner 个人须有显式 `project_member` 行） | `PM_MCP_READ` 必备；写类工具按表加码（§6.3）；缺码 403 `IAM_PERM_3001` | 拒绝（工具层 `Forbidden`） | 已实现 |
| ③ `team_credential`（团队归属） | 同 `cpk_` 前缀与解析入口，归属锚点为团队（`owner_kind='team'`） | 新值 `"team_credential"`（设计值） | 所属团队的项目（`core.project.team_id` 配对；新团队谓词，仅 `/mcp` 工具层生效） | 同 ② 权限码门（沿用 `granted_permissions`） | 结构性拒绝（不产生人类主体，确认/否决工具所需的 `caller.human.principal_id` 不存在） | **designed/pending**：设计 V1 经 DEV-REVIEW-075 闭环并由 Owner 确认（D14-2，`dev-ai-om:docs/开发/决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md`），但增量 2 实现**未授权、未实现**（D14-12）；快照 `ccd0fba8` 中不存在该通道的任何线路行为 |

通道①的 `purpose` 差异（`apps/pm-api/src/auth.rs:99-103`、`:136-152`）：

| `purpose` claim | `auth_mode` 判定 | 效果 |
|---|---|---|
| `user_login` | `interactive` | `TrustedHuman` 可见性；通过人工决策门 |
| `api_key` / `auth_code` | `api_key` | `ExplicitGrant`；不过人工决策门 |
| `service` / `resource` | `service` | `resolve_principal` 直接 403 `IAM_PERM_3003`（service 令牌不接受于业务端点，`apps/pm-api/src/auth.rs:329-334`） |
| 枚举外任意值（含非字符串） | `unknown` | fail-closed，按 `ExplicitGrant` 口径（`crates/pm-application/src/authz.rs:47-53`） |
| 缺失（存量旧令牌） | 旧推断：有 `aud` → `interactive`；无 `aud` 有 `client_id` → `api_key`；都没有 → `unknown` | 同上各自效果 |

`purpose` 由签发方（lmms token-service）权威声明，客户端不可自报；未知枚举值一律 `unknown` 不放行（`apps/pm-api/src/auth.rs:99-103`、`:130-135`）。

通道②的强制方式（实读）：

- `cpk_` 前缀令牌先做路径检查：不以 `/mcp` 开头一律 401 `IAM_AUTH_1007`（`apps/pm-api/src/auth.rs:225-229`；检查先于凭据解析）。**现状是前缀匹配**（`path.starts_with("/mcp")`）；DEV-TASK-084 设计 §4.5（DEV-REVIEW-075 F-05）将其列为规范性约束：实现团队凭据时保持或收紧为段级匹配（`path == "/mcp" || path.starts_with("/mcp/")`），任何以 `/mcp` 开头的新路由须在本记录与 C-7 测试中复评。
- 解析失败（哈希不命中、设备非 active、owner 不活跃、已撤销、未知归属）一律 401 `IAM_AUTH_1008`，**绝不回退真人 JWT 路径**（`apps/pm-api/src/auth.rs:230-280`；`crates/pm-application/src/device_credential.rs:279-315`，F-14 转引自 DEV-TASK-084 设计 §3.2）。
- 解析成功注入：`AuthenticatedIdentity{provider: "client-registry", permissions: granted_permissions, client_id: "cpk"}`（权限真源 = 数据库 `devenv.device.granted_permissions`，`apps/pm-api/src/auth.rs:232-247`）、`AuthedPrincipal{principal_id: owner_principal_id, auth_mode: "client_credential", ...}`（`:248-261`）、`HumanActor`、`ClientChannel{device_id}`（`:262-270`）、`DeviceClaim::valid(device_id)`（`:271-276`）。
- 每请求直查库、无缓存（约束 C）：撤销写入 `credential_revoked_at` 后下一个请求即 401（约束 C 原文 `crates/pm-application/src/device_credential.rs:13-14`）。
- 已知权限码四个：`PM_MCP_READ`、`PM_MCP_DOCUMENT_WRITE`、`PM_MCP_AGENT_REPORT`、`PM_MCP_COMMAND`（`crates/pm-application/src/device_credential.rs:25`、`:29-34`）。

通道③（designed/pending，不得当作已可用）：授权定性为「以团队归属行为授权记录、以该团队项目为范围的显式授权」（DEV-决策-014 裁决，`dev-ai-om:docs/开发/决策/DEV-决策-014-*.md`；DEV-TASK-084 设计 §4.4）；签发/撤销由所属 Team Owner 经既有设备凭据 REST 形态执行；默认权限码 `PM_MCP_READ`、`PM_MCP_AGENT_REPORT`、`PM_MCP_DOCUMENT_WRITE`，`PM_MCP_COMMAND` 默认不授（设计 §4.3 OD-05）。其全部线路行为以增量 2 实现并在本记录升级状态后为准。

### 6.3 工具清单（27 个）与权限归类

注册于 `crates/pm-mcp/src/server.rs:73-601`；`tools/list` 清单恒为 27 个、无跨项目枚举类工具（DEV-TASK-084 设计 F-34；`pm_resolve_execution` 为单 execution_id 精确定位，非枚举类）。HTTP 权限门表共 12 项（`apps/pm-api/src/auth.rs:606-619`），仅对通道②生效（`pm_resolve_execution` 不在权限门表中——通道② fallback 仅 `PM_MCP_READ`，0.2.0 登记时实态）；其余 15 个工具在通道②只需 `PM_MCP_READ`，在通道①不做权限码校验。「工具层授权入口」列实读自 `crates/pm-mcp/src/tools.rs`（`ensure_member` 16 处、`authorize` 11 处，每工具恰一处）。「人工决策门」指 `ensure_human_decision_channel`（`crates/pm-mcp/src/caller.rs:105-112`：仅 `interactive`/`off` 放行，其余一律 `Forbidden`；调用点仅确认/否决两处，位于任何写入之前，`crates/pm-mcp/src/tools.rs:533`、`:559`）。

**A. 需 `PM_MCP_DOCUMENT_WRITE`（5 个）**

| 工具 | 一句话语义 | 工具层授权入口 | 人工决策门 |
|---|---|---|---|
| `pm_submit_technical_design` | 为单个任务提交技术设计：落幂等 `technical_design_submitted` 事件并排队 AI 分析，答 `{event_id, processing_status}`；同 `(project_id, idempotency_key, payload)` 重放返回原事件 | `authorize(DevAgent)`（`tools.rs:192`） | 否 |
| `pm_submit_document` | 创建一个 Git 支撑知识文档（Markdown 正文 + commit + revision 行）；同一 `doc_key` 不可创建两次 | `authorize(AiPm)`（`tools.rs:427`；权限由 pm-api 中间件执行，`tools.rs:419-420`） | 否 |
| `pm_propose_document` | 经知识质量门提交 Markdown 提案：干净提案自动入 Git；红线提案挂起待人工确认且不写 Git | `authorize(AiPm)`（`tools.rs:496`） | 否 |
| `pm_confirm_document_proposal` | 红线知识提案的人工确认：入 Git 并记录 `redline_confirmed_by`；要求交互式人类会话（机器通道一律拒绝） | `ensure_member`（`tools.rs:529`） | **是**（`tools.rs:533`） |
| `pm_veto_document_revision` | 在否决窗口内否决已发布知识修订：Git revert + revision `rolled_back` + 指针回退 + 索引重跟随 + 审计 | `ensure_member`（`tools.rs:557`） | **是**（`tools.rs:559`） |

**B. 需 `PM_MCP_AGENT_REPORT`（3 个）**——执行端运行事件上报（Agent 侧事实，永无人类确认语义，`apps/pm-api/src/auth.rs:600-605`）

| 工具 | 一句话语义 | 工具层授权入口 | 人工决策门 |
|---|---|---|---|
| `pm_report_interaction` | 代表本地代理上报 `interaction.required`（ACP Model B）：持久化干预、任务转 `awaiting_decision`、屏蔽自动调度并在同一事务内下发 terminate 命令；要求租约令牌；**不是**人工批准入口 | `authorize(DevAgent)` + `verify_lease`（`tools.rs:1538`、`:1542-1548`） | 否 |
| `pm_report_consumption` | 提交人工回复的消费回执（`interaction.consumed`）；要求证据 kinds `initial_input_injected` 与 `process_alive`，证据不足即拒绝（回执不可伪造） | `authorize(DevAgent)` + `verify_lease`（`tools.rs:1676`、`:1680-1686`） | 否 |
| `pm_report_checkpoint` | 注册检查点元数据（ACP-06）：检查点正文在 Workspace，平台只存注册元数据；按 `(run, content_hash)` 幂等；检查点缺席从不阻塞干预 | `authorize(DevAgent)`（`tools.rs:1824`） | 否 |

**C. 需 `PM_MCP_COMMAND`（4 个）**——命令通道收发与恢复面

| 工具 | 一句话语义 | 工具层授权入口 | 人工决策门 |
|---|---|---|---|
| `pm_poll_commands` | 为一个 worker 身份领取平台命令（terminate/continue）；有界 claim 租约，同命令 id 崩溃恢复后可对同 worker 重投；命令面身份无需租约令牌（`worker_id` = 领取时的 `lease_owner` 快照） | `ensure_member`（`tools.rs:1590`） | 否 |
| `pm_ack_command` | 以回执确认或失败一个已领取命令；从严判据：terminate 需 `exit_outcome`，continue 需 `session_created` 且 `input_injected`；failed terminate 冻结新会话启动 | `ensure_member`（`tools.rs:1628`） | 否 |
| `pm_discover_runs` | 发现**本凭据通道**拥有的等待恢复的 Run（shield=`start_wait` 且有可交付 continue 命令）；只读、分页、无副作用，只回摘要 | 要求 `ClientChannel`（`tools.rs:1737-1741`）+ `ensure_member`（`:1742`） | 否 |
| `pm_reacquire_lease` | 同 owner 租约重领（R-16）：同 Run 重签租约（generation+1、新 token、deadline 不变）并原子重路由非终态命令；不创建会话 | 要求 `ClientChannel`（`tools.rs:1773-1777`）+ `authorize(DevAgent)`（`:1778`） | 否 |

**D. 仅 `PM_MCP_READ`（15 个）**

| 工具 | 一句话语义 | 工具层授权入口 | 人工决策门 |
|---|---|---|---|
| `pm_get_submission_status` | 读一个已提交事件的处理状态：事件状态、其分析运行产出的提案（按 `proposal_seq` 排序）与最新分析运行状态 | `ensure_member`（`tools.rs:268`） | 否 |
| `pm_get_task_context` | 读项目内单个任务的上下文快照：任务字段、最新关联需求修订与里程碑；跨项目任务读作 not found | `ensure_member`（`tools.rs:315`） | 否 |
| `pm_list_tasks` | 列出一个项目的就绪任务（只读）：按优先级与创建时间排序，每行带最新排队 Run 的 id（无可领取 Run 时为 null） | `ensure_member`（`tools.rs:357`） | 否 |
| `pm_discovery_get` | 读一个发现会话（findings/questions/proposals）；省略 `session_id` 解析项目活跃会话；项目无会话时返回 not found | `ensure_member`（`tools.rs:1118`） | 否 |
| `pm_discovery_get_context` | 收集 `/pm-learn` 工作上下文：发现会话摘要、已有知识文档、关联仓库与等待澄清的开放问题 | `ensure_member`（`tools.rs:1133`） | 否 |
| `pm_discovery_submit_findings` | 提交 AI 分析发现（observed/user_confirmed/speculation/contradicted）与证据及可选仓库链接；仅采集，不写正式知识库 | `ensure_member`（`tools.rs:1189`） | 否 |
| `pm_submit_evidence` | 为已有发现附加一条证据记录；code/test_result/commit 证据必须带 `import_id`/`repository_id`/`commit_sha`/`attempt_no` | `ensure_member`（`tools.rs:1228`） | 否 |
| `pm_discovery_submit_answers` | 提交 AI 澄清问题和/或转达用户答案进发现会话；仅采集，最终知识仍走提案 | `ensure_member`（`tools.rs:1258`） | 否 |
| `pm_discovery_submit_proposal` | 从发现会话提交知识库变更提案：走既有 `propose_document` 链（质量门、红线挂起、`base_revision_id` 乐观并发）并镜像到 `discovery_proposal` | `authorize(AiPm)`（`tools.rs:1319`） | 否 |
| `pm_discovery_complete` | 把一轮发现标记为 `COMPLETED` 或 `REVIEW_REQUIRED`；只关闭采集轮，提案仍由人在 Web 控制台批准 | `ensure_member`（`tools.rs:1450`） | 否 |
| `pm_claim_task` | 以执行者身份领取指定任务的 Run（Model A）：签发一次性租约明文并锁定各仓库基线；与 `AI_PM_RUN_DISPATCH` 开关无关（该开关只门控无人值守 worker）。**0.2.1 候选语义扩展（D29-1/D29-4）**：SEM 已受理 Run（`executor_kind='sem'`）在 MCP 层可认领——三形态：queued；sync 映射的无租约 claimed（B3-1 归一化重领）；sync 映射的无租约 running（running 事实直附租约，租约三字段全 NULL 且 generation=0 为前提）；可见性仍为调用方既有谓词；签发真租约后进入统一租约生命周期；ai-pm 自有通道（worker 扫描/dispatch 重派）对 SEM Run 排除不变；SEM Run 首报 started 后 `executor_kind` 保持 `'sem'`（sync/释放 sweep 持续覆盖）。证据 ai-pm `a226774d` | `authorize(DevAgent)`（`tools.rs:701`） | 否 |
| `pm_get_run_context` | 读所持 Run 的完整执行契约：目标、约束、验收标准、交付物、各仓基线、知识引用、git 分支与策略快照；要求租约令牌；**不续租** | `ensure_member` + `verify_lease`（`tools.rs:750`、`:751-759`） | 否 |
| `pm_report_progress` | 所持 Run 的心跳与进度上报：续租（严格向前）；首个 `stage='started'` 经受守状态机把任务推进到 running；`blocked=true` 记 `run_blocked` 审计不改任务状态 | `authorize(DevAgent)`（`tools.rs:770`） | 否 |
| `pm_submit_result` | 提交一次 Run 的交付：各仓提交、变更文件数与测试证据；平台对每个申报提交对照实际 git 工作区校验（须等于工作区 HEAD 且从锁定基线下行），记录交付清单并把任务推进到 `submitted`；业务驳回以 `outcome='rejected'` + 机器可读码回答，不是工具失败 | `authorize(DevAgent)`（`tools.rs:831`） | 否 |
| `pm_resolve_execution`（0.2.0 新增，DEV-决策-028/D28-1） | 解析执行引用：入参 `execution_id`（UUID，= bootstrap_reference = task_run 主键），在 caller 可见性谓词下返回授权的 `(project_id, task_id, run_id, attempt)` 元组 + 任务工作上下文（`task.title`/`task.description`、`project_name`）；不可见/不存在一律同一错误体 `not found: execution <id> not found (or not visible)`（无存在性泄漏；selector never an authorization，D27-2）——Harness 据此由 execution_id 取得 project_id 与工作指令（断点 D 闭合）；只读、无审计写行（同 `pm_get_task_context` 家族） | `ensure_member`（通道③ owning-team 谓词复用，零新权限语义，D28-3） | 否 |

**发现的两处权限核对事项（评审重点）：**

1. **TBD-D2（权限缺口嫌疑）：** `pm_discovery_submit_proposal` 的工具描述写明 "Requires PM_MCP_DOCUMENT_WRITE"（`crates/pm-mcp/src/server.rs:350`），但它**不在** HTTP 权限门表 `MCP_TOOL_PERMISSIONS`（`apps/pm-api/src/auth.rs:606-619`）中，工具层也没有权限码校验（`crates/pm-mcp/src/tools.rs:1311-1374` 只有 `authorize(AiPm)` 成员校验）。按快照实现，仅持 `PM_MCP_READ` 的 `cpk_` 调用方可以调用它。这是描述与执行的不一致：本记录如实登记现状，定性（补门或改描述）待评审裁决。**更新（2026-12-19，DEV-REVIEW-077 F-02）：团队通道（通道③）按 OD-05 默认授予 `PM_MCP_DOCUMENT_WRITE`，使本缺口对团队凭据实质生效——持默认权限码的团队凭据即可调用 `pm_discovery_submit_proposal`。按设计 §4.5「行为面预告」，发现结论属「AI 可提案」边界，此行为本身合规；但描述与执行的不一致仍须在 ai-pm 侧定性（补门或改描述），建议经 073 缺陷分流线处理；裁决前本记录按「通道③可调用、语义为发现提案提交」如实描述。**
2. `pm_submit_document` 的 `PM_MCP_DOCUMENT_WRITE` 执行点明确在 pm-api 中间件（`crates/pm-mcp/src/tools.rs:419-420` 注释），工具层不重复校验——形态与上一条不同，属有意分层。

### 6.4 工具层可见性谓词与执行主体

- `CallerScope` 只有两个变体：`interactive`/`off` → `TrustedHuman`；其余（含 `client_credential`、`api_key`、`unknown`）→ `ExplicitGrant`（`crates/pm-application/src/authz.rs:40-58`）。`TrustedHuman` 谓词 = 项目归属 Team 的有效人类成员（查库核验 `kind='human' AND is_active`）且项目未软删；`ExplicitGrant` 谓词 = 显式 `core.project_member` 行且项目未软删（`crates/pm-application/src/authz.rs:68-97`）。
- 通道③落地后，团队凭据将走「所属团队项目」新谓词（仅 `/mcp` 工具层；DEV-TASK-084 设计 §4.4）——designed/pending，见 §6.2。
- `authorize` 在可见性之后解析项目的执行主体（`ai.project_agent_member` 中 `kind='dev_agent'` 或 `'ai_pm'` 的行，`crates/pm-application/src/authz.rs:209-232`），缺失即报错不回退真人（`crates/pm-mcp/src/caller.rs:139-148`）。审计身份构造：`actor_id` = 执行主体，认证身份列来自调用人（`crates/pm-mcp/src/caller.rs:150-156`；§11）。
- 通道②（`cpk_`）领取：`lease_owner = client:{device_id}`、`lease_client_id = device_id`、`execution_mode = 'spawn'`（`crates/pm-application/src/run_dispatch/claim.rs:177-209`、`:895-970`，DEV-TASK-084 设计 F-53）；人类 JWT 领取：`lease_owner = mcp:{client_name}:{token8}` 形态（`crates/pm-mcp/src/tools.rs:703-729`；`crates/pm-application/src/run_dispatch/claim.rs:24-28`、`:249`）。
- **提交验证模式差异（对 Harness 有直接线路影响）：** `lease_owner` 以 `client:` 开头（即凭据通道领取的 Run）时，平台对该 Run 的 `pm_submit_result` 改走**远端只读验证**：申报 `commit_sha` 必须已作为某个远端分支 head 可见（`ls-remote --heads`），并经临时 bare clone 校验 `base` 全部可达于 `sha`；仅存在于本地、从未 push 的申报被驳回（`crates/pm-application/src/delivery/mod.rs:451-461`；`crates/pm-application/src/delivery/git_verify.rs:202-212`）。即：凭据通道的 Harness 必须先 push 再提交。
- 委派语义：`CPK` 解析出的授权主体是凭据 owner（个人归属），Owner 授权的机器凭据 ≠ Owner 本人；普通读写到此为止，不得越过人工决策边界（`crates/pm-mcp/src/caller.rs:96-104` 头注）。

## 7. 错误与拒绝行为

### 7.1 HTTP 中间件层（错误封装 `{ "code", "message" }`，`apps/pm-api/src/auth.rs:764-771`）

| 错误码 | HTTP 状态 | 含义 | 可重试 | 可能已生效？ | 调用方操作 |
|---|---|---|---:|---:|---|
| `IAM_AUTH_1004` | 401 | JWT 验签失败/缺 `tid`/缺 `sub`（`apps/pm-api/src/auth.rs:289-305`） | 否（换新令牌后可重试） | 否 | 重新获取令牌 |
| `IAM_AUTH_1005` | 401 | 缺 Bearer 令牌（`apps/pm-api/src/auth.rs:286-288`、`:632-635`、`:374`） | 否 | 否 | 携带凭据 |
| `IAM_AUTH_1006` | 500 | 身份解析内部失败（`apps/pm-api/src/auth.rs:346-357`） | 谨慎（幂等写才可重试） | 读否/写视具体操作 | 上报部署方 |
| `IAM_AUTH_1007` | 401 | `cpk_` 凭据出现在非 `/mcp` 路径（`apps/pm-api/src/auth.rs:225-229`） | 否（改路径） | 否 | 只打 `/mcp` |
| `IAM_AUTH_1008` | 401 | `cpk_` 凭据解析失败（无效/撤销/设备非 active/owner 不活跃；`apps/pm-api/src/auth.rs:279`） | 否 | 否 | 联系凭据管理者；不回退其他通道 |
| `IAM_PERM_3001` | 403 | `cpk_` 通道缺 `PM_MCP_READ` 或该工具所需权限码（`apps/pm-api/src/auth.rs:640-668`） | 否 | 否 | 申请权限码或不调用该工具 |
| `IAM_PERM_3002` | 403 | 主体未激活（`apps/pm-api/src/auth.rs:370-376`） | 否 | 否 | 走激活流程 |
| `IAM_PERM_3003` | 403 | service 令牌不接受于业务端点（`apps/pm-api/src/auth.rs:329-334`） | 否 | 否 | 不用 service 令牌 |
| `IAM_PERM_3004` | 403 | 跨租户令牌（`ct`）不接受（`apps/pm-api/src/auth.rs:335-337`） | 否 | 否 | 换正确租户令牌 |
| `IAM_REQUEST_TOO_LARGE` | 413 | MCP 请求体超 256 KiB（`apps/pm-api/src/auth.rs:647-660`） | 否（缩减负载后可重试） | 否 | 拆分/缩减提交内容 |

Host 白名单拒绝由 rmcp 执行，状态码/响应体未核实——TBD（§14 Q-2）。

### 7.2 工具层（HTTP 200 + `isError: true`，文本前缀即错误分类）

工具错误渲染为 `isError` 工具结果、消息文本由客户端渲染，绝不 panic（`crates/pm-mcp/src/server.rs:58-71`）。`ToolError` 词表与文本前缀（`crates/pm-mcp/src/tools.rs:154-173`）：

| 前缀 | 变体 | 典型来源 | 可重试 | 调用方操作 |
|---|---|---|---:|---|
| `not found: ` | `NotFound` | 项目/任务/Run 不可见（与不存在同形，防 ID 探测）；任务无可领取 Run（`crates/pm-mcp/src/tools.rs:665-668`） | 视场景 | 核对标识与可见性；领取场景等待 TaskReady |
| `invalid request: ` | `InvalidRequest` | 参数格式错（如 `task_ref` 非 UUID，`tools.rs:175-179`）；项目缺执行主体（`crates/pm-mcp/src/caller.rs:142-147`）；授权 DB 失败包装 | 否（修正后可重试） | 修正参数 |
| `conflict: ` | `Conflict` | 任务非 ready（带当前状态，`tools.rs:669-671`）；已有活跃 Run（`tools.rs:672-674`）；`submit_conflict` 指纹不一致；状态迁移冲突；知识文档/修订冲突 | 重读后再试 | 先 `tools/list`/读类工具刷新状态再重试 |
| `forbidden: ` | `Forbidden` | 人工决策通道拒绝（`crates/pm-mcp/src/caller.rs:108-111`）；租约凭据被拒（token/generation/状态不符，`crates/pm-application/src/run_context.rs:130-141`；`tools.rs:685`）；知识域 Forbidden | 否 | 机器通道不得调人工决策工具；租约被拒不重试同 token |
| `lease expired: ` | `LeaseExpired` | 租约过期或绝对截止已过（即使 token/generation 正确；`crates/pm-application/src/run_context.rs:143-155`） | 否（须重领） | 重新 `pm_claim_task`（若允许）或走恢复工具（需 `PM_MCP_COMMAND`） |
| `unsupported: ` | `Unsupported` | D4 前占位动作 | 否 | 不调用 |
| `database error: ` | `Db` | sqlx 错误透传 | 谨慎 | 上报部署方 |

**HTTP 200 vs 403 的区分（验收口径，DEV-TASK-084 设计 §4.5）：** 持有 `PM_MCP_DOCUMENT_WRITE` 的凭据调用 `pm_confirm_document_proposal`/`pm_veto_document_revision` 时，拒绝发生在工具层通道门——表现是 HTTP 200 + `isError: true`、文本以 `forbidden:` 开头（`crates/pm-mcp/src/server.rs:61-71`、`crates/pm-mcp/src/tools.rs:163-164`），且不写入确认审计行；**未持有**该权限码时，拒绝发生在 HTTP 权限门——HTTP 403 `IAM_PERM_3001`（`apps/pm-api/src/auth.rs:661-668`）。一致性测试须分别断言这两种形态（§12 C-6-1/C-6-3）。

**业务驳回不是错误：** `pm_submit_result` 的业务驳回作为正常结果返回（HTTP 200、`isError` 不置位），载荷为 `{"outcome": "rejected", "code", "message", "submitted_repository_count", "knowledge_proposal_count"}`（`crates/pm-mcp/src/tools.rs:799-808`、`:876-884`；`crates/pm-application/src/delivery/mod.rs:203-237`、`:919-945`）。机器可读驳回码词表：`readonly_repo_commit` / `baseline_mismatch` / `commit_not_descendant` / `repo_not_in_contract` / `submit_conflict` / `integration_status_invalid`（`crates/pm-application/src/delivery/mod.rs:61-76`、`:92-99`）。「工具成功 ≠ 业务接受 ≠ 人工验收」（执行边界「三种不同的完成事实」）。

### 7.3 未知错误的处理

本协议未枚举的错误：HTTP 层未知 `code` 一律按不可重试处理并原样记录；工具层 `isError` 文本不以已知前缀开头时按不可重试处理。调用方不得凭 5xx/超时推断写操作是否已生效；判定「是否已提交」的唯一方式是用只读工具重新查询对应对象。

## 8. 截止时间、重试与幂等性

- **连接/读取/整体超时（客户端）：** 本协议不规定客户端超时值；消费方自行设定。服务端处理截止：MCP 请求处理无显式超时记录——TBD（§14 Q-7）。
- **租约参数（服务端，执行生命周期）：** 租约时长默认 300 秒（`AI_PM_RUN_LEASE_SECS`，`crates/pm-application/src/run_dispatch/mod.rs:175`）；心跳间隔默认 60 秒（`AI_PM_RUN_HEARTBEAT_SECS`，`:211-216`）；Run 超时默认 1800 秒（`AI_PM_RUN_TIMEOUT_SECS`，`:179`）；绝对执行截止兜底默认 3600 秒（`AI_PM_RUN_DEADLINE_DEFAULT_SECS`，`:180`；`deadline_at` 优先于租约续期，`crates/pm-application/src/run_context.rs:148-155`）；Agent 心跳失效阈值默认 900 秒（`:181`）；无进展阈值默认 3600 秒（`:182`）。
- **可重试条件：** 见 §7 各表。幂等回放路径可安全重试（下条）；其余 5xx/超时不推断可重试。
- **幂等键与机制（逐工具实读）：**
  - `pm_submit_technical_design`：幂等键 `(project_id, source, idempotency_key)`；同键同 payload 重放返回 `processing_status: "duplicate"`；同键异 payload 得 `conflict:`（含既有 `event_id`）（`crates/pm-mcp/src/tools.rs:211-247`）。
  - `pm_submit_result`：以规范化提交清单的 sha256 指纹（`integration_status` + 各仓 `repository_id`/`base_commit`/`commit_sha`/`changed_files`）作幂等（`crates/pm-application/src/delivery/mod.rs:248-266`）；重复提交先于租约 fencing 判定：同指纹 → 以既有清单回放 `outcome: "accepted"`；异指纹 → `submit_conflict`（409 语义 `conflict:`）（`crates/pm-application/src/delivery/mod.rs:407-430`）。注意指纹只覆盖仓库申报，不含 `summary`/`knowledge_proposals` 内容——TBD（§14 Q-8）。
  - `pm_veto_document_revision` / `pm_discovery_submit_proposal`：`operation_id` 幂等键（`crates/pm-mcp/src/tools.rs:147-149`；`server.rs:345-351`）。
  - `pm_report_checkpoint`：按 `(run, content_hash)` 幂等（`crates/pm-mcp/src/server.rs:441-444`）。
  - `pm_propose_document`：`base_revision_id` 乐观并发控制（`crates/pm-mcp/src/server.rs:345-351`）。
  - `pm_poll_commands`：同 worker 可重领自己的活跃 claim（崩溃恢复幂等）；存在未回执 terminate 时 continue 不予下发（`crates/pm-mcp/src/tools.rs:1582-1585`、`:1587-1600`）。
  - `pm_report_progress`：天然幂等（续租为「严格向前」的时间推进 + 审计；重复调用只再次续租，`crates/pm-application/src/run_context.rs:746-771`）。首次 `started` 的状态推进有守卫（§9.4）。
  - `pm_claim_task`：**非幂等**——重复领取命中 `RunAlreadyClaimed` → `conflict:`（除非原租约已过期，此时重领会签发**新** token/generation；`crates/pm-application/src/run_dispatch/claim.rs:145-153`、`:351`）。
- **退避/抖动/最大尝试次数：** 本协议未定义客户端重试策略——TBD（消费方实现时自行定义并写入其任务契约）。服务端无人值守派发的重试上限（`AI_PM_MAX_RUN_ATTEMPTS` 默认 3 等，`crates/pm-application/src/run_dispatch/mod.rs:177-178`）属 Model B 派发面，不是本协议的消费方重试语义。
- **重复/乱序/取消：** 无消息队列语义（请求/响应模型）；乱序不适用。取消语义见 §3。
- **投递保证：** 请求/响应、至多一次效果（无服务端自动重投）；`pm_poll_commands` 的命令重投是对同 worker 的显式恢复语义，不是至少一次投递保证。

## 9. 顺序与状态机

### 9.1 典型执行序列（凭据通道，C-8 闭环）

```
Harness → /mcp initialize → tools/list
Harness → pm_claim_task(project_id, task_id, client_name, client_version?)
          ← { run_id, task_id, attempt_no, lease_token, lease_generation,
              lease_expires_at, git_branch, stage, lease_owner }
Harness → pm_get_run_context(project_id, run_id, lease_token, lease_generation)   # 只读执行契约
Harness → pm_report_progress(..., stage, note?, blocked?)                          # 心跳=续租，≥60s 间隔
   （执行工作；首个 stage='started' 推进 claimed→running；push 提交到远端）
Harness → pm_submit_result(..., integration_status?, repositories[], summary, knowledge_proposals[])
          ← { outcome: "accepted" | "rejected", ... }
```

### 9.2 领取响应与租约凭据包（实读字段）

`pm_claim_task` 响应字段：`run_id`、`task_id`、`attempt_no`、`lease_token`（明文仅此一次）、`lease_generation`、`lease_expires_at`、`git_branch`、`stage`、`lease_owner`（命令路由身份快照，poll/ack 须原样回带）（`crates/pm-mcp/src/tools.rs:730-741`）。`lease_owner` 不是凭证，仅用于展示与 fencing 辅助归因（`crates/pm-application/src/run_dispatch/claim.rs:33-34`）。

领取前置条件与错误映射（`crates/pm-application/src/run_dispatch/claim.rs:145-153`；`crates/pm-mcp/src/tools.rs:662-679`）：任务不存在/跨项目 → `not found:`（TaskNotFound）；无可领取 Run（TaskReadyHandler 尚未建 Run）→ `not found:`（NoRunnableRun，提示等待 TaskReady 事件）；已有活跃 Run → `conflict:`（RunAlreadyClaimed）；任务非 `ready` → `conflict:`（TaskNotReady，带当前状态）。**过期的 claimed Run 可被重新领取**（候选 SQL 含 `OR (r.status = 'claimed' AND r.lease_expires_at < now())`，`crates/pm-application/src/run_dispatch/claim.rs:351`、`:370`、`:451`）。Model A 领取不受 `AI_PM_RUN_DISPATCH` 开关门控（`claim.rs:146-147`、`:198`）。

### 9.3 租约验证语义（`pm_get_run_context`/`pm_report_progress`/`pm_submit_result` 共用）

服务端验证链（`crates/pm-application/src/run_context.rs:119-155`）：① `lease_token` sha256 哈希与库内 `lease_token_hash` 相等（NULL 恒拒）；② `lease_generation` 与库内相等（**旧 generation 永不重新获得授权**）；③ Run 状态 ∈ {`claimed`, `running`}；④ `lease_expires_at > now()`；⑤ 绝对截止 `deadline_at` 已过则即使 ①-④ 全过也拒。失败映射：token/generation/状态不符 → `forbidden:`（绝不回显存储哈希）；过期/超截止 → `lease expired:`（`crates/pm-mcp/src/tools.rs:681-690`）。`pm_get_run_context` 只读校验、不续租、不加行锁（`crates/pm-application/src/run_context.rs:157-159`）。

### 9.4 进度/续租语义

`pm_report_progress` 单事务完成：续租 `lease_expires_at = now() + lease_secs`（严格向前）、刷新 `heartbeat_at` 与 `last_agent_heartbeat_at`；仅 stage 变化才刷 `last_progress_at`（心跳不自动视为进展）；首个 `stage='started'` 且 Run 仍为 `claimed` 且平台未写入启动意图（`executor_session` 为空，即非 Model B spawn）时，经唯一受守通道把 Run 推进到 `running` 并推进任务状态（`crates/pm-application/src/run_context.rs:700-820` 及头注 693-699）。跳过上报即租约过期、Run 可被重领（`crates/pm-mcp/src/server.rs:559-564` 描述）。

### 9.5 提交语义与命令面

- `pm_submit_result` 事务顺序：幂等指纹判定（事务外+事务内 ⓪）→ 租约 fencing（事务内行锁 + 重验 token/generation/状态/过期）→ 锁 Task（顺序 run → task）→ 契约仓全集展开 → 上报仓 ∈ 契约集合 → base_commit 比对 → 逐仓 git 校验 → `changed_files` 以 git 现算为准（不一致即拒）→ 落库推进 `submitted`（`crates/pm-application/src/delivery/mod.rs:407-647`）。可写仓漏报不驳回（`submitted` ≠ 交付完整，视图显示 `partial`）；只读仓 HEAD 变化即整单驳回（`crates/pm-application/src/delivery/mod.rs:493-501`、`:590-600`）。凭据通道（`client:` lease_owner）的 Run 走远端只读验证（§6.4 末条）。
- 命令面（`pm_poll_commands`/`pm_ack_command`）是平台 → 执行端的干预路径：`worker_id` = 领取时 `lease_owner` 快照，`pm_reacquire_lease` 可在崩溃后重签租约并重路由命令（`crates/pm-mcp/src/tools.rs:1567-1580`、`:1767-1810`）。命令面的完整状态机（issued/delivered/acked/failed 等）本记录未逐一展开——TBD（§14 Q-10）。

### 9.6 状态归属

Run/Task 状态由 AI-PM 拥有并通过守卫状态机推进；消费方不得假设其它转换路径。Task 侧观察到的状态：`ready`（可领取）→ `running`（首个 started）→ `submitted`（交付接受）；其余 Task/Run 终态与 `changes_requested` 等评审态属于 AI-PM 业务生命周期，不在本协议工具的线路上直接表达——TBD（§14 Q-11）。

## 10. 版本与兼容性

- **版本位置：** MCP 协议版本在 `initialize` 握手中协商；服务器名/版本 `ai-pm-mcp` / `0.1.0` 经 `ServerHandler` 暴露（`crates/pm-mcp/src/server.rs:604`）。HTTP 路径无版本段。
- **实现依赖：** rmcp `3.8`（workspace pin `rmcp = { version = "3.8", features = ["server", "transport-io"] }`，仓库根 `Cargo.toml:74`；pm-mcp 追加 `transport-streamable-http-server` feature，`crates/pm-mcp/Cargo.toml:12`）。rmcp 支持的具体 MCP protocolVersion 集合本快照未核实——TBD（§14 Q-5）；协商形态按 MCP 规范由 rmcp 默认实现处理。
- **向后兼容的变更（本协议预期）：** 新增工具（`tools/list` 结果追加）；新增可选入参字段（`schemars` 模式追加）；新增权限码到既有工具映射（仅影响通道②，且新增映射须在本记录同一变更集中登记）。消费方对未知工具名/未知字段必须容忍。
- **破坏性变更：** 移除/更名工具；既有工具入参字段改义或删除；租约响应字段删除；错误前缀词表变更；通道矩阵收紧。此类变更须新主版本或明确迁移策略并经双方评审。
- **弃用窗口：** 未定义——TBD（首个消费方接入后再定）。
- **通道③兼容性影响与发布/回滚（引 DEV-TASK-084 设计 §4.12）：** 新增 `team_credential` 归属种类是纯增量：存量个人 `cpk_` 解析链与行为不变（存量行全部落个人归属）；迁移回滚 = 还原提交并删除新增列，已签发的团队凭据随之失效；对外可观察变更还包括设备 REST 字段（`owner_principal_id` 可空、新增 `owner_kind`/`owner_team_id`）。**更新（2026-12-19，DEV-REVIEW-077 F-01）：上述设备 REST 变更已随 [ai-pm PR #79](https://github.com/Idevance/ai-pm/pull/79)（迁移 0075 + REST/onboarding 实现，基线 `a4d975df`）交付，合并后生效；本记录的设备 REST 字段登记自合并起即为现行行为的规范描述；`IVP-MCP-AGENT-001` §2 的日期注记已入档（dev-ai-om `9c1ca073`）；Q-13 的记录修订（通道③状态升级、§6.2/§12 校订）在 PR 合并 + 增量 3 接入实测后执行。**

## 11. 可观测性与运维

- **审计事件（服务端强制，AI-PM 拥有）：** 工具层写操作的 `AuditActor` 五字段：`principal_id`（= 项目执行主体 dev_agent/ai_pm，不是调用人）、`identity_id`、`client`、`auth_mode`、`claimed_device_id`（`crates/pm-application/src/actor.rs:1-21`，转引 DEV-TASK-084 设计 F-61；`crates/pm-mcp/src/caller.rs:150-156`）。审计行落 `governance.audit_log`（身份列 `actor_id`/`actor_client`/`actor_auth_mode`/`actor_identity_id`/`claimed_device_id`，`migrations/0001_baseline.sql:2503-2524`，转引设计 F-07）。Run 级动作（续租等）有 `renew_run_lease` 等审计事件（`crates/pm-application/src/run_context.rs:664-668`）。
- **通道②审计归属：** `actor_id` = 执行主体；`actor_client = 'cpk'`；`actor_auth_mode = 'client_credential'`；`claimed_device_id` = 设备。通道③落地后 `actor_auth_mode = 'team_credential'`（设计 §4.7）。
- **服务端日志：** 工具失败记 `tracing::warn!`（`crates/pm-mcp/src/server.rs:65`）；JWT 验签失败记具体变体（`apps/pm-api/src/auth.rs:300-305`）。必需结构化日志字段、指标、追踪传播——TBD（§14 Q-6）。
- **脱敏：** 租约令牌库内只存 sha256；审计只记哈希前 12 位（`crates/pm-application/src/device_credential.rs:142-153`，转引设计 F-12）；租约校验失败绝不回显存储哈希或正确 owner（`crates/pm-mcp/src/tools.rs:162-163`）。本记录与示例不携带任何真实凭据。
- **支持追踪：** 跨服务单请求追踪路径未建立——TBD。

## 12. 一致性与测试

以下核对项在鉴权开启（`jwks`）形态下执行（`off` 模式没有凭据通道，不能验证通道规则；DEV-TASK-084 设计 §4.10 同款口径）。全部为**待执行的验收清单**，不是已通过的测试证据。

| 编号 | 核对项 | 预期 |
|---|---|---|
| T-1 | 通道矩阵正路径：interactive JWT 与 `cpk_` 各完成 `initialize` + `tools/list` | 两者都能列出 26 个工具（列工具只需读权限） |
| T-2 | 通道矩阵负路径：`cpk_` 打 `GET /v1/pm/projects` 等非 `/mcp` 路由 | 401 `IAM_AUTH_1007` |
| T-3 | 通道矩阵负路径：撤销后的 `cpk_` 调 `/mcp` | 401 `IAM_AUTH_1008` |
| T-4 | 通道矩阵负路径：缺 `PM_MCP_READ` 的凭据调任意工具 | 403 `IAM_PERM_3001` |
| T-5 | 权限码矩阵：12 项映射表逐项正/负（如持 READ 的凭据调 `pm_submit_document` → 403；持 DOCUMENT_WRITE 调 `pm_poll_commands` → 403） | 与 `MCP_TOOL_PERMISSIONS` 一致 |
| T-6 | 人工决策门形态 A：持 `PM_MCP_DOCUMENT_WRITE` 的凭据调 `pm_confirm_document_proposal`/`pm_veto_document_revision` | HTTP 200 + `isError: true` + `forbidden:` 前缀；无确认审计行 |
| T-7 | 人工决策门形态 B：未持该码的凭据调同一工具 | HTTP 403 `IAM_PERM_3001` |
| T-8 | service 令牌打 `/mcp` | 403 `IAM_PERM_3003`（在 `resolve_principal` 层拒绝） |
| T-9 | Host 白名单：名单外 Host 请求 `/mcp` | rmcp Host 校验拒绝（记录实际状态码，补 TBD Q-2） |
| T-10 | Host 白名单：`AI_PM_MCP_ALLOWED_HOSTS` 追加 host 与 host:port 语义；空值=仅回环 | 按 §4 条目语义生效；回环默认恒在 |
| T-11 | 请求体上限：>256 KiB 的 `tools/call` | 413 `IAM_REQUEST_TOO_LARGE` |
| T-12 | 工具清单数：`tools/list` 恰 26 个，无跨项目枚举类工具 | 与 §6.3 清单逐名一致 |
| T-13 | 领取四态：不存在任务/无可领取 Run/已有活跃 Run/非 ready 任务 | 分别 `not found:`（TaskNotFound）、`not found:`（NoRunnableRun）、`conflict:`（RunAlreadyClaimed）、`conflict:`（TaskNotReady+状态值） |
| T-14 | 租约验证：错误 token、错误 generation、过期租约、过 deadline | 分别 `forbidden:`、`forbidden:`、`lease expired:`、`lease expired:`；不回显哈希 |
| T-15 | 过期重领：租约过期后对同一任务 `pm_claim_task` | 成功，新 `lease_token` + `lease_generation`（+1） |
| T-16 | 续租语义：`pm_report_progress` 后 `lease_expires_at` 严格向前；stage 不变时 `last_progress_at` 不动 | 符合 §9.4 |
| T-17 | 提交幂等：同指纹重放 | `outcome: "accepted"` 回放既有清单；异指纹 → `conflict:`（`submit_conflict`） |
| T-18 | 提交校验：凭据通道 Run 未 push 即提交 | 驳回（`commit_not_descendant` 类 `outcome: "rejected"`），HTTP 200 |
| T-19 | 通道①可见性：interactive 读本 Team 项目成功；`api_key` JWT 无显式成员行读同一项目 | 后者 `not found:`（`ExplicitGrant` 口径） |
| T-20 | 通道②可见性：owner 无 `project_member` 行的项目 | `not found:`（与不存在同形） |
| T-21 | （通道③落地后）团队凭据全套 C3/C4/C5/C6/C7 用例 | 按 DEV-TASK-084 设计 §4.10 清单执行；本记录届时修订 |
| T-22 | 版本协商：`initialize` 以 rmcp 支持的版本完成；服务器名/版本 = `ai-pm-mcp`/`0.1.0` | 补记实际 protocolVersion 值（Q-5） |

## 13. 发布与迁移

- **当前状态（快照 `ccd0fba8`）：** 通道①②已实现并可用（本记录 Draft 状态不改变这一实现事实，只表示契约未经双方评审冻结）。通道③ designed/pending——设计已评审闭环并经 Owner 确认（D14-2），但实现（DEV-TASK-084 增量 2）与接入实测（增量 3）**未获授权**（D14-12）；在其实现之前，本记录 §6.2/§6.3/§12 中关于 `team_credential` 的行是设计预告，不是可用能力。
- **提供方/消费方顺序：** 提供方（ai-pm）先行冻结本契约（评审通过、状态升级），消费方（Harness 接入实现）再依此实现； Harness 侧配置样例按 DEV-TASK-084 设计 §4.11（Codex TOML `mcp_servers` 形状已核实；OpenCode/Z-Code/DeepSeek harness 的配置文件位置与字段名在仓库清单中 `verified: false`，`crates/pm-application/src/onboarding/catalog.rs:47-101`，接入前须对照所装版本文档核实并记录版本号）：
  - 端点：`<AI_PM_PUBLIC_BASE_URL>/mcp`；传输 `streamable-http`（`crates/pm-application/src/onboarding/mod.rs:222`、`:252`）。
  - 请求头：`Authorization: Bearer <TEAM_CREDENTIAL_OR_CPK>`、`Host: <HOST_HEADER>`（Host 由部署地址推导）。
  - 凭据不得经 Runner 的 argv、环境变量、任务正文或普通文件中转（审计 F-05 处置意见）。
- **功能开关：** 无。`AI_PM_RUN_DISPATCH` 只门控无人值守 worker 派发，与本协议的 Model A 领取无关（§9.2）。
- **双版本运行：** 无；单一 `/mcp` 面。
- **回滚：** 通道③回滚 = 还原迁移并删除新增列（§10）；已签发团队凭据随之失效。通道①②无独立回滚面（随 ai-pm 版本）。

## 14. 未决问题与决策

| ID | 问题 | 负责人 | 是否阻塞 | 解决方案/证据 |
|---|---|---|---:|---|
| Q-1 | rmcp 3.8 在无状态 JSON 模式下对 `GET /mcp`、`DELETE /mcp`、`Accept` 头、会话头（`Mcp-Session-Id`）的确切响应矩阵 | 提供方 | 否（首个消费方接入前建议补） | 读 rmcp 3.8 源码或实测；补入 §4/§5 |
| Q-2 | Host 白名单拒绝的 HTTP 状态码/响应体 | 提供方 | 否 | 实测记录（§12 T-9） |
| Q-3 | 生产部署的 `AI_PM_MCP_ALLOWED_HOSTS` 取值与部署拓扑（10.1.1.20） | 部署方（DEV-TASK-082） | 通道③接入实测前是 | 设计 §4.11 已标 TBD；本记录未探测该主机 |
| Q-4 | 未知工具名/无效参数的 rmcp 响应形态（JSON-RPC error 对象 vs 工具结果） | 提供方 | 否 | 实测记录 |
| Q-5 | rmcp 3.8 支持的 MCP protocolVersion 集合 | 提供方 | 否 | 读 rmcp 源码；补 §10 |
| Q-6 | 关联/追踪 ID 传播、必需结构化日志字段、指标 | 提供方 | 否 | 后续版本补 §11 |
| Q-7 | 服务端 MCP 请求处理截止时间（是否存在、取值） | 提供方 | 否 | 读 rmcp/axum 层配置 |
| Q-8 | `pm_submit_result` 幂等指纹不含 `summary`/`knowledge_proposals` 内容是否为有意设计 | 提供方 | 否 | 评审确认；必要时修订指纹定义（破坏性变更走 §10 规则） |
| Q-9 | TLS 终止、消费方服务身份预期 | 部署方 | 生产接入前是 | 部署方案（DEV-TASK-082） |
| Q-10 | 命令面完整状态机（issued/delivered/acked/failed、bounded claim lease 参数） | 提供方 | 否 | 读 `crates/pm-application/src/worker_command*` 后扩写 §9.5 |
| Q-11 | Task/Run 全量状态机与终态映射（accepted 后续、changes_requested、attempt 上限与 Model A 的关系） | 提供方 | 否 | 结合执行边界「三种完成事实」扩写 §9.6 |
| Q-12 | TBD-D2：`pm_discovery_submit_proposal` 描述要求 `PM_MCP_DOCUMENT_WRITE` 但无执行点（§6.3） | 提供方 | 通道②发放该码前建议裁决 | 补 HTTP 门映射或改工具描述；本记录随动 |
| Q-13 | 通道③（`team_credential`）落地后本记录的状态升级与 §6.2/§12 修订 | 提供方 + 消费方 | 通道③启用前是 | DEV-TASK-084 增量 2/3 完成后修订本记录 |
| Q-14 | 本协议的提供方/消费方具体负责人 | 架构治理 | 评审前是 | 项目控制会话指定 |

## 15. 变更历史

| 版本 | 日期 | 变更 | 兼容性 | 批准人/证据 |
|---|---|---|---|---|
| 0.1.0 | 2026-12-19 | 初始草稿：登记 ai-pm 内嵌 `/mcp` 的传输、通道矩阵（①②已实现、③designed/pending）、26 工具清单与权限归类、执行生命周期线路、错误模型、幂等与一致性清单 | 未启用；Draft，不构成实现授权 | 起草智能体候选稿；来源基线 ai-pm `ccd0fba8` + dev-ai-om main `7e81fe35`；待 DEV-REVIEW 与 Owner 评审 |
| 0.2.0 | 2026-12-26 | **additive（26→27）**：新增 D 类只读工具 `pm_resolve_execution`（执行引用解析，断点 D 候选 b 落地）——§6.3 D 表新增行、计数 14→15（`ensure_member` 16 处）；入参 `execution_id: UUID`，输出 `(project_id, task_id, run_id, attempt)` + task title/description + project_name；三通道可用（①interactive、②仅 `PM_MCP_READ`、③owning-team 谓词，C5-6 真实团队凭据 HTTP 链实证）；错误体同模板无存在性泄漏；既有 26 工具/12 项权限门/会话模型零改动 | 向后兼容（§10 预期 additive：`tools/list` 追加）；Draft 状态不变 | 依据 [DEV-决策-028](../docs/开发/决策/DEV-决策-028-断点D裁决-MCP执行解析工具-2026-12-26.md)（Owner「按照你推荐」批准候选 b）；实现 ai-pm master `0c4157df`（DEV-TASK-157）；[DEV-REVIEW-157](../../result/DEV-TASK-157/DEV-REVIEW-157-独立评审-2026-12-26.md) PASS（2022 passed/0 failed 门禁亲跑）；中心登记由控制会话按 §6 评审要素整合 |
| 0.2.1 | 2026-12-26 | **additive（语义注记）**：`pm_claim_task` 候选扩展——SEM 已受理 Run 三形态可认领（queued / sync-claimed-no-lease / sync-running-no-lease，租约纪律不变），+ SEM Run executor_kind 翻转守卫。断点 H 修复（DEV-决策-029 D29-1/D29-4） | 向后兼容（候选集扩；既有非 SEM 认领零变化；权限矩阵零变化）；Draft 状态不变 | 依据 DEV-决策-029（Owner「继续」批复 D29-1 + D29-4 实现扩展附记）；实现 ai-pm master `a226774d`（DEV-TASK-163）；[DEV-REVIEW-163](../../result/DEV-TASK-163/DEV-REVIEW-163-独立评审-2026-12-26.md) PASS WITH CONDITIONS（2031/0 一次全绿；C-1 D29-4 附记已整合） |
