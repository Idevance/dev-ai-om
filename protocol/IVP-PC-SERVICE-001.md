# IVP-PC-SERVICE-001 — AI-PM ↔ PC 服务只读读取线路契约

- 状态：**草稿（Draft 0.1.0）** — 登记 `Idevance/congition` `pc-service` 现有只读面（Cognition Explorer V0.2 候选 PC 竖切片）的线路事实；**未经独立评审，不构成批准、不构成实现授权，不改变任何现有行为**；本记录亦不冻结新增端点
- 版本：`0.1.0`
- 创建/更新日期：`2026-12-31`
- 提供方负责人：PC 服务 = `Idevance/congition`（`crates/pc-service`）；语义随 PC 服务实现评审冻结
- 消费方负责人：AI-PM = `Idevance/ai-pm`（Goal-chat 上下文供给层 / Cognition Explorer BFF）；具体责任人 TBD
- 协议类型：API（HTTP/GET 只读请求/响应）
- 传输方式/绑定：HTTP/1.1（及以上），JSON（UTF-8）；无流式、无推送、无消息总线
- 参与程序：`Idevance/congition` 的 `pc-service`；`Idevance/ai-pm`（读取调用方）
- 规范机器可读模式：TBD（本版本按实现取证登记行为与字段；JSON Schema 制品随提供方实现任务建立）
- 相关决策/需求/任务：[DEV-决策-037](../docs/开发/决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md)；`IV-ACCESS-001` 修订 1（R1-1…R1-8）；[Cognition Explorer V1 只读读取契约候选 V0.2](../docs/设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md)（逻辑能力，非线路）；[HCI-01 Goal-chat 上下文供给与受控只读设计候选 V0.1](../docs/设计/HCI-01-Goal-chat-上下文供给与受控只读-设计候选-V0.1.md)（消费方动机，OD-1）；`IVP-AI-PM-PC-CUT-001`（写侧，互不覆盖）
- 来源基线（起草时实读）：`Idevance/congition` main `f2172a7`，`crates/pc-service/src/read.rs`（527 行）、`auth.rs`、`anchor.rs`；`Idevance/dev-ai-om` main `002a6657`

> **登记性质说明。** 本记录不是新设计，而是对**已存在于代码中的只读面**做协议登记（协议注册表强制规则 1–4）。凡下文标注「现状」者为代码取证事实；凡标注「TBD / Q-n」者为未定案，不得据其臆造行为。

## 1. 目的与边界

- **解决的问题：** AI-PM（Goal-chat 上下文供给层、Cognition Explorer）需要以服务间通道只读 PC 的 Product 认知内容，且该通道必须可独立实现、可独立测试、可独立诊断。
- **范围内（三个 GET 操作）：** 锚点列举、对象列举（分页）、对象详情读取。
- **范围外：**
  - 任何写入、编辑、提案、决策、批准、发布、CUT 能力（属 `IVP-AI-PM-PC-CUT-001` 及 PC 域内治理）；
  - 关系图/跨域引用解析、检索/全文搜索、修订历史列举（**现状未实现**，见 Q-2、Q-3）；
  - 代码仓库文件读取（**现状未实现**，归 Q-4 / DEV-决策-037 R1-3 的后续归属裁决）；
  - 用户级授权（**现状由 AI-PM 侧执行**，见 §6 与 Q-1）。
- **领域对象负责人：** PC 内容（对象、锚点、发布状态、修订）= PC 服务；读取线路语义（路由、字段、错误形态）= PC 服务提供方；本记录 = 登记。
- **权威事实来源：** 代码现状以 `Idevance/congition` 为准；与代码不一致时以双方评审后的协议修订为准，不得把代码当作已批准协议。

## 2. 参与方与信任边界

| 参与方 | 角色 | 仓库 | 进程/部署 | 所有权 |
|---|---|---|---|---|
| PC 服务 | 读取提供方 | `Idevance/congition`（`crates/pc-service`） | PC 服务部署边界 | 锚点注册表、对象权威内容、修订标识、读取授权门 |
| AI-PM | 读取消费方 | `Idevance/ai-pm` | AI-PM 服务部署边界 | 终端用户身份、Product membership 与 Product–Project association 判定、上下文组装 |

信任边界要点：

- **调用方身份是服务身份，不是用户身份。** 入站只校验平台签发的 Service JWT（`sub` 允许名单 + 精确 `aud` + 有效期，TB-002）与可选 `tenant_id` 范围；PC 服务**不识别终端用户**（现状取证：`auth.rs` `Claims { sub, aud, exp_ms }`）。
- **PC 服务不推断 Product/Project 关联 ACL。** 现状：product 锚点按锚点绑定自身作用域；platform 锚点（`platform:<tenant>`）额外要求请求携带匹配的 `tenant_id` 且在允许的 tenant 范围内；不因 Product–Project 关联推导任何 ACL（`read.rs` 模块头声明）。
- **授权责任在 AI-PM。** 按 `IV-ACCESS-001` 修订 1 R1-7：首期终端用户授权（Product membership + 关联校验）在 AI-PM 服务端执行，结果写入不可变 Context Manifest；PC 服务信任 AI-PM 服务身份。**不得声称 PC 服务已完成用户级授权。**
- **对象身份不是授权。** 持有 `anchor_id` / `object_id` 不授予权限；`object_id` 仅作选择器并须通过安全标识符校验。
- 未知项：TLS 终止位置与证书要求、部署拓扑、平台 JWT 验签算法切换（现状为 HS256 共享密钥 seam，平台通用验签器接入为部署接线）——TBD。

## 3. 交互生命周期

- **发起方：** AI-PM（单次 HTTP GET）。
- **交互类型：** 同步请求/响应；每个请求独立，无会话、无租约、无订阅。
- **完成语义：** 响应即完成。服务端不保留请求状态（除分页游标，见 §8）。
- **幂等性：** 读取天然幂等；无副作用、无服务端写入。
- **取消：** 无显式取消；调用方放弃连接即终止。
- **操作身份：** 无操作 ID；以 `anchor_id` / `object_id` / `document_id` + `revision` 定位内容。

## 4. 传输方式与端点

- **基础地址：** `<PC_SERVICE_BASE_URL>`（部署配置；不入协议正文，D15-4）。
- **路由（现状，GET-only）：**

| 操作 | 方法与路由 | 说明 |
|---|---|---|
| 锚点列举 | `GET /v1/pc/anchors` | 无查询参数（除 `tenant_id` 之外不接受其他参数） |
| 对象列举 | `GET /v1/pc/anchors/{anchor_id}/objects?limit=&cursor=&tenant_id=` | 默认 `limit=50`，上限 `200` |
| 对象详情 | `GET /v1/pc/anchors/{anchor_id}/objects/{object_id}?tenant_id=` | 返回权威正文 `body_markdown` |

- **内容类型：** `application/json; charset=utf-8`（响应）。
- **负载限制：** 单对象过大时 `413 PAYLOAD_TOO_LARGE`（cognition-fs `TooLarge`）。
- **环境特定配置：** `allowed_callers`、`allowed_tenants`、锚点注册表（`product:<id>` / `platform:<tenant>`）由部署配置注入。
- **TLS/服务身份：** 入站 `Authorization: Bearer <Service JWT>`，缺省或非法 → 401。

## 5. 线路契约

### 5.1 请求参数（现状）

| 参数 | 位置 | 类型 | 必填 | 约束/语义 |
|---|---|---|---|---|
| `Authorization` | Header | string | 是 | `Bearer <Service JWT>`；`sub` 须在允许名单，`aud` 精确匹配 PC 受众 |
| `tenant_id` | Query | string | 条件 | platform 锚点必需且须在允许范围；product 锚点可选；出现时先于路由校验 |
| `limit` | Query | integer | 否 | 默认 50，上限 200，越界 → 400 `VALIDATION_FAILED` |
| `cursor` | Query | string | 否 | 上一页 `next_cursor`；进程内密封，不可跨进程/重启复用（Q-5） |
| `anchor_id` | Path | string | 是 | `product:<id>` 或 `platform:<tenant>`；其他形态 → 400 |
| `object_id` | Path | string | 是 | 非空、≤128 字节、`[A-Za-z0-9_-]`；否则 → 400 |

未知查询参数一律 400 `VALIDATION_FAILED`（严格白名单）。

### 5.2 响应模式（现状）

**锚点列举 `200`：**

| 字段 | 类型 | 语义 |
|---|---|---|
| `anchors` | array | 元素 `{ anchor_id: string, kind: "product" \| "platform" }`，按配置顺序稳定排序 |

**对象列举 `200`：**

| 字段 | 类型 | 语义 |
|---|---|---|
| `anchor_id` | string | 回显 |
| `objects` | array | 摘要元素：`id, kind, title, summary, created_at, updated_at, revision` |
| `next_cursor` | string \| null | 下一页游标 |
| `unreadable` | string[] | 读取失败的条目（**现状恒为空数组**；服务端遇非 `.md` 条目或解析失败直接 500） |

**对象详情 `200`：**

| 字段 | 类型 | 语义 |
|---|---|---|
| `anchor_id` | string | 回显 |
| `object` | object | `id, kind, product_id, title, summary, created_at, updated_at, evidence_commit (string\|null), path, revision, body_markdown` |

### 5.3 标识符与时间戳

- `anchor_id`：`product:<id>` / `platform:<tenant>`。
- `object_id`：安全稳定标识符（`[A-Za-z0-9_-]`，≤128）。
- `revision`：cognition-fs 文件内容修订标识（字符串）；**不是 Git commit SHA**（与 `evidence_commit` 区分）；与 Git 提交的映射为 Q-3。
- `created_at` / `updated_at`：对象 front matter 提供的字符串（格式由 PC 内容模型定义，本记录不重新解释）。
- 时间语义：`updated_at` 是内容时间，不是服务端读取时间。

### 5.4 示例

```json
// GET /v1/pc/anchors
{ "anchors": [ { "anchor_id": "product:prod-1", "kind": "product" } ] }

// GET /v1/pc/anchors/product:prod-1/objects?limit=1
{ "anchor_id": "product:prod-1",
  "objects": [ { "id": "01J...", "kind": "business_concept", "title": "…", "summary": "…",
                 "created_at": "…", "updated_at": "…", "revision": "r-…" } ],
  "next_cursor": null, "unreadable": [] }

// 拒绝示例：GET /v1/pc/anchors/platform:t1/objects（缺 tenant_id 或越权）
// → 401/403 {"error":{"code":"AUTHENTICATION_FAILED"|"AUTHORIZATION_FAILED","message":"…","retryable":false}}
```

## 6. 身份、权威性与权限

- **调用方身份：** AI-PM 服务（Service JWT `sub` ∈ 允许名单）。
- **身份认证：** 验签 + 有效期 + 精确 `aud`；失败 401。
- **授权：** 服务级允许名单 + tenant 范围；**无用户级授权**（Q-1）。
- **作用范围：** 锚点绑定决定内容范围；platform 锚点受 `tenant_id` 约束。
- **读取/修改副作用：** 只读，无修改副作用。
- **对象所有权：** PC 服务拥有全部对象内容与修订；AI-PM 只持有引用与 manifest 记录。
- **委派语义：** 无（无委托 token）。终端用户授权由 AI-PM 在调用前完成并留证。
- **审计要求：** 现状无独立审计通道；调用记录以 AI-PM 侧 Context Manifest 为准（Q-8）。

## 7. 错误与拒绝行为

错误封装（现状）：`{"error":{"code":"…","message":"…","retryable":false}}`；读取面 `retryable` 恒为 `false`。

| 错误码 | 传输状态 | 含义 | 可重试 |
|---|---|---|---:|
| `AUTHENTICATION_FAILED` | 401 | 缺 token / 验签失败 / 过期 / 受众不符 | 否 |
| `AUTHORIZATION_FAILED` | 403 | `sub` 不在允许名单 / tenant 越界 | 否 |
| `VALIDATION_FAILED` | 400 | 未知查询参数、非法 `limit`/`cursor`/标识符、非法路径 | 否 |
| `NOT_FOUND` | 404 | 未知 PC 读取路由 | 否 |
| `OBJECT_NOT_FOUND` | 404 | 对象在该锚点不存在 | 否 |
| `PAYLOAD_TOO_LARGE` | 413 | 对象过大 | 否 |
| `METHOD_NOT_ALLOWED` | 405 | 非 GET 访问读取面 | 否 |
| `INTERNAL_ERROR` | 500 | 存储/解析/配置错误 | 否（现状） |

## 8. 截止时间、重试与幂等性

- 超时：现状未定义服务端截止时间；调用方应设自身超时（TBD 建议值）。
- 重试：仅网络层瞬时故障可由调用方重试（幂等安全）；业务错误不重试。
- 分页游标：由进程内 Workspace 密钥密封，**跨进程/重启/多副本不可复用**；调用方不得持久化游标跨请求生命周期使用（Q-5）。
- 投递保证：单请求；无投递语义。

## 9. 顺序与状态机

无状态。列表顺序由存储层决定（文件名/目录序），本记录不承诺跨修订稳定排序（Q-6）。

## 10. 版本与兼容性

- 版本位置：路径前缀 `/v1`；本记录版本 `0.1.0`。
- 向后兼容变更：新增可选字段、新增只读端点。
- 破坏性变更：删除/重命名字段、改变错误码语义、改变授权模型 → 需新版本路径或明确迁移。
- 弃用窗口：TBD。

## 11. 与其它协议的关系

| 协议 | 关系 |
|---|---|
| `IVP-AI-PM-PC-CUT-001` | 写侧 CUT 线路；本记录仅读侧，互不覆盖；读面不得返回任何 CUT 能力 |
| `IVP-PROJC-SERVICE-001`、`IVP-KB-SERVICE-001` | 同形只读线路（同日草稿）；本记录为基线形状 |
| `IVP-AI-PM-HTTP-001` | 前端 ↔ AI-PM；本记录不经过该边界 |
| `IVP-AI-PM-MCP-001` | 外部 Harness ↔ ai-pm `/mcp`；本记录不是 MCP 工具 |

## 12. 守卫与不变量

1. GET-only；非 GET 一律 405。
2. 只读面不返回写入、批准、发布或 CUT 能力。
3. 未知查询参数一律 400（严格白名单）。
4. 路径参数不拼接为文件系统路径；`object_id` 经安全标识符校验后由对象目录解析。
5. 授权失败先于内容读取（先认证、再 tenant 范围、再路由）。

## 13. 未决问题

| 编号 | 问题 | 处置建议 | 阻塞本记录批准？ |
|---|---|---|---:|
| Q-1 | 是否引入用户级委托（user-scope token / on-behalf-of 声明）使 PC 服务可独立执行用户级授权 | 另立协议修订；首期维持 AI-PM 侧授权（R1-7） | 否（但须在批准前记录结论） |
| Q-2 | 检索/过滤能力缺失（无全文搜索、无按 `kind`/`product_id` 过滤） | 受控只读轮首期以 list + detail 组合；provider 是否补 search/filter 另立任务 | 否 |
| Q-3 | `revision` 与 Git commit 的映射语义未定义 | 提供方补充说明；上下文 manifest 记录 `revision` 原文即可 | 否 |
| Q-4 | 代码仓库文件读取端点不存在（R1-3 所需） | 归 DEV-决策-037 OD-3 归属裁决（ProjC 证据契约 vs ai-pm 仓库存储） | 否 |
| Q-5 | 分页游标进程内密封、不可跨副本复用 | 调用方单次调用内消费完分页；或 provider 改无状态游标 | 否 |
| Q-6 | 列表排序稳定性未承诺 | 需要稳定排序时由提供方定义排序键 | 否 |
| Q-7 | 审计/访问日志通道未定义 | 以 AI-PM Context Manifest 为准；provider 侧日志 TBD | 否 |
| Q-8 | 缓存语义（ETag / If-None-Match）未定义 | 首期不做缓存 | 否 |

## 14. 状态与批准记录

| 日期 | 事件 | 说明 |
|---|---|---|
| 2026-12-31 | 起草（Draft 0.1.0） | 按 `congition` main `f2172a7` 实读登记；未评审、未批准 |
