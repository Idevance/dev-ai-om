# IVP-PC-SERVICE-001 — AI-PM ↔ PC 服务只读读取线路契约

- 状态：**修订草案（Draft 0.1.1）** — 在 Draft 0.1.0（原文保留于 [IVP-PC-SERVICE-001.md](IVP-PC-SERVICE-001.md)，**未改动**）基础上，按 DEV-TASK-185 评审/审计结论逐项修订；**未经独立复核与 Owner 批准，不构成批准，亦不构成实现授权，不改变任何现有行为**
- 版本：`0.1.1`（修订草案；取代 0.1.0 作为当前待审文本，0.1.0 保留作审计对照）
- 创建/更新日期：`2026-12-31` 起草（0.1.0） / `2027-01-01` 修订（0.1.1）
- 修订依据：DEV-TASK-185 评审/审计结论 P0-01…P0-06、P1-01…P1-05（原文归档见 [DEV-REVIEW-169 独立评审报告](../result/DEV-TASK-185/DEV-REVIEW-169-独立评审报告-2027-01-01.md)）；逐项证据见 [PROTOCOL-AUDIT-EVIDENCE-0.1.1](../result/DEV-TASK-186/PROTOCOL-AUDIT-EVIDENCE-0.1.1.md)
- 任务：[DEV-TASK-186](../docs/开发/任务/DEV-TASK-186-认知只读线路协议0.1.1修订与审计证据.md)
- 提供方负责人：PC 服务 = `Idevance/congition`（`crates/pc-service`）
- 消费方负责人：AI-PM = `Idevance/ai-pm`（Goal-chat 上下文供给层 / Cognition Explorer BFF）；具体责任人 TBD
- 协议类型：API（HTTP/GET 只读请求/响应）
- 传输方式/绑定：HTTP/1.1（及以上），JSON（UTF-8）；无流式、无推送、无消息总线
- 参与程序：`Idevance/congition` 的 `pc-service`；`Idevance/ai-pm`（读取调用方）
- 规范机器可读模式：TBD
- 相关决策/需求/任务：[DEV-决策-037](../docs/开发/决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md)；`IV-ACCESS-001` 修订 1（R1-1…R1-8）；[Cognition Explorer V1 只读读取契约候选 V0.2](../docs/设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md)（逻辑能力，非线路）；[HCI-01 Goal-chat 上下文供给与受控只读设计候选 V0.1](../docs/设计/HCI-01-Goal-chat-上下文供给与受控只读-设计候选-V0.1.md)（OD-1）；`IVP-AI-PM-PC-CUT-001`（写侧，互不覆盖）
- 来源基线（逐行实读）：`Idevance/congition` main `f2172a77c42bfe469c47617b61c996899475805c`：`crates/pc-service/src/read.rs`（527 行）、`auth.rs`（390 行）、`error.rs`、`anchor.rs`、`server.rs`、`content.rs`；`crates/cognition-fs/src/{list.rs,cursor.rs,revision.rs}`；`Idevance/dev-ai-om` main `5bd335ee`

> **登记性质与更正声明。** 本记录是对**已存在于代码中的只读面**做协议登记与更正（协议注册表强制规则 1–4）。凡标注「现状」者为基线提交源码取证事实，并附源码位置（`文件 L起-L止`）；凡标注「TBD / Q-n」者为未定案，不得据其臆造行为。
>
> **本版（0.1.1）更正了 0.1.0 中与源码不符的 6 处登记**（P0-01…P0-06）与 5 项待明确边界（P1-01…P1-05）；另更正 6 处审计中发现的次级登记误差（X-1…X-6，见 §0.2）。0.1.0 中「`AUTHORIZATION_FAILED`」「锚点列举接受 `tenant_id`」「`unreadable` 恒为空」「按配置顺序排序」等表述均**作废**，以本版为准。

## 0. 本版修订摘要

### 0.1 P0 / P1 处置

| 编号 | 主题 | 本版处置 | 落点 |
|---|---|---|---|
| P0-01 | 授权失败错误码 | 统一为源码实际值 `AUTHORIZATION_DENIED`（403）；`AUTHORIZATION_FAILED` 从本协议全部移除 | §5.5、§7、§6 |
| P0-03 | `ANCHOR_NOT_FOUND` 缺失 | 补入错误表与触发条件（404，锚点未在服务配置中注册） | §5.5 S7、§7 |
| P0-04 | 锚点列举参数描述错误 | 更正为：`GET /v1/pc/anchors` **不接受任何查询参数**（含 `tenant_id`）；带 `tenant_id` 时按 §5.5 阶段顺序得 403 或 400 | §4、§5.1、§5.5、§6 |
| P0-05 | `unreadable` 恒为空 | 更正为透传 `cognition-fs` `ListPage.unreadable`，**不承诺为空**；仅「锚点 `objects/` 目录不存在」的空页分支合成 `[]` | §5.2、§5.4 |
| P0-06 | 执行顺序描述不准 | 以阶段表 S0–S7 + 可达组合示例登记真实顺序；撤回「先认证、再 tenant、再路由」的笼统安全承诺式表述 | §5.5、§12 |
| P1-01 | 授权边界 | 明确四层：Service JWT / Allowlist / Tenant Scope / 业务授权（Product·Project Scope 由 AI-PM 执行，PC 服务不执行、也不得被声称为已执行） | §6 |
| P1-02 | 分页与游标 | 明确游标绑定（Workspace 实例、操作与目录、`limit`）、失效表现、不可跨实例/重启/副本、跨 `limit` 拒绝；空目录分支不校验游标 | §5.4 |
| P1-03 | Revision 语义 | `revision` 是 cognition-fs 定义的不透明服务端数据修订标识（`rkfs1-` 前缀，进程本地），**不得解释为 Git Commit SHA**；`evidence_commit` 为独立可选字段 | §5.3 |
| P1-04 | 搜索能力 | 明确现状只有 list + detail；无全文检索、无过滤；协议不预留也未实现任何搜索行为 | §1、§13 |
| P1-05 | 缓存 | 本版不定义缓存协议、不承诺缓存一致性（无 ETag / If-None-Match / Cache-Control 契约） | §8.4 |

### 0.2 审计中额外更正的次级登记误差（X 项）

| 编号 | 0.1.0 表述 | 源码事实 | 本版落点 |
|---|---|---|---|
| X-1 | 锚点列举「按配置顺序稳定排序」 | 按 `anchor_id` 字符串 UTF-8 字节序升序（`anchor.rs` `anchor_ids_sorted` L160-164：`ids.sort()`）；测试夹具配置顺序为 product→platform，实际返回 platform 在前 | §5.2、§9 |
| X-2 | 未说明 `object_id` 大小写 | 详情读取把 `object_id` 小写化后寻址 `objects/<lower>.md`（`content.rs` `object_path` L216-221），因此 ASCII 大小写不同的合法 id 命中同一对象；响应 `id` 取自 front matter | §5.3 |
| X-3 | 对象/锚点列表顺序「由存储层决定，不承诺稳定」 | 现状为确定性顺序：目录项名 UTF-8 字节序升序（`cognition-fs/src/list.rs` 名字排序段 L166-L167） | §9 |
| X-4 | 未说明 `allowed_tenants` 为空的行为 | `check_tenant` 仅在 `allowed_tenants` 非空时校验；空名单 = **不限制 tenant**（`auth.rs` L168-177） | §6 |
| X-5 | 未说明非只读前缀路由的 404 形态 | 路径不以 `/v1/pc/` 开头的未知路由由服务总路由返回 404 `NOT_FOUND`，其 JSON 体**不含 `retryable` 字段**（`server.rs` L235-238）；只读面内错误一律含 `retryable:false` | §7.3 |
| X-6 | 未说明路径解码细节 | 路径段与查询共用同一百分号解码：`%XX` 解码、`+` 解码为空格，非法转义 / 非 UTF-8 → 400（`read.rs` `percent_decode` L435-461）；尾随 `/` 等不匹配路由形态 → 404 | §4.2 |

## 1. 目的与边界

- **解决的问题：** AI-PM（Goal-chat 上下文供给层、Cognition Explorer）以服务间通道只读 PC 的 Product 认知内容。
- **范围内（三个 GET 操作）：** 锚点列举、对象列举（分页）、对象详情读取。
- **范围外（明确的能力缺失或未定义，不得表述为已实现）：**
  - 任何写入、编辑、提案、决策、批准、发布、CUT 能力（属 `IVP-AI-PM-PC-CUT-001` 及 PC 域内治理）；
  - **检索 / 全文搜索 / 过滤（现状未实现）**：无搜索端点，list 不支持按 `kind`、`product_id` 等任何字段过滤；本协议**不预留**、也不以「将来会有」的措辞描述搜索能力（P1-04；Q-2）；
  - **关系图 / 跨域引用解析（现状未实现）**；
  - 修订历史列举（现状未实现）；
  - **代码仓库文件读取端点（现状未实现）**：`IV-ACCESS-001` 修订 1 R1-3 的只读代码需求无 PC 端点承载，归 DEV-决策-037 OD-3 的归属裁决（Q-4）；
  - 用户级授权（现状由 AI-PM 侧执行，见 §6 与 Q-1）。
- **领域对象负责人：** PC 内容（对象、锚点、发布状态、修订）= PC 服务；读取线路语义（路由、字段、错误形态）= PC 服务提供方；本记录 = 登记。
- **权威事实来源：** 代码现状以 `Idevance/congition` 基线提交为准；与代码不一致时以双方评审后的协议修订为准，不得把代码当作已批准协议。

## 2. 参与方与信任边界

| 参与方 | 角色 | 仓库 | 进程/部署 | 所有权 |
|---|---|---|---|---|
| PC 服务 | 读取提供方 | `Idevance/congition`（`crates/pc-service`） | PC 服务部署边界 | 锚点注册表、对象权威内容、修订标识、服务级身份与租户校验 |
| AI-PM | 读取消费方 | `Idevance/ai-pm` | AI-PM 服务部署边界 | 终端用户身份、Product membership 与 Product–Project association 判定、上下文组装、结果裁剪 |

- **调用方身份是服务身份，不是用户身份。** 入站只校验平台签发的 Service JWT（`sub` 允许名单 + 精确 `aud` + 有效期）与可选 `tenant_id` 范围；PC 服务**不识别终端用户**（`auth.rs` `Claims { sub, aud, exp_ms }` L24-30）。
- **PC 服务不推断 Product/Project 关联 ACL。** product 锚点按锚点绑定自身作用域；platform 锚点（`platform:<tenant>`）额外要求请求携带匹配的 `tenant_id` 且在允许的 tenant 范围内；不因 Product–Project 关联推导任何 ACL（`read.rs` 模块头 L10-13）。
- **授权责任在 AI-PM。** 按 `IV-ACCESS-001` 修订 1 R1-7：首期终端用户授权（Product membership + 关联校验）在 AI-PM 服务端执行并写入不可变 Context Manifest；PC 服务信任 AI-PM 服务身份。**不得声称 PC 服务已完成用户级授权**（见 §6.2）。
- **对象身份不是授权。** 持有 `anchor_id` / `object_id` 不授予权限；`object_id` 仅作选择器并须通过安全标识符校验。
- 未知项（TBD）：TLS 终止位置与证书要求、部署拓扑、平台 JWT 验签算法切换（现状为 HS256 共享密钥 seam，平台通用验签器接入为部署接线）。

## 3. 交互生命周期

- **发起方：** AI-PM（单次 HTTP GET）。
- **交互类型：** 同步请求/响应；每个请求独立，无会话、无租约、无订阅。
- **完成语义：** 响应即完成。服务端不保留请求状态（除进程内游标密钥）。
- **幂等性：** 读取天然幂等；无副作用、无服务端写入。
- **取消：** 无显式取消；调用方放弃连接即终止。
- **操作身份：** 无操作 ID；以 `anchor_id` / `object_id` + `revision` 定位内容。

## 4. 传输方式与端点

### 4.1 路由（现状，GET-only）

- **基础地址：** `<PC_SERVICE_BASE_URL>`（部署配置；不入协议正文，D15-4）。
- **内容类型：** 响应 `application/json; charset=utf-8`。

| 操作 | 方法与路由 | 允许的查询参数（严格白名单） | 源码 |
|---|---|---|---|
| 锚点列举 | `GET /v1/pc/anchors` | **无**（`tenant_id` 亦不接受） | `read.rs` L95-100：`query_only_allowed(&query, &[])` |
| 对象列举 | `GET /v1/pc/anchors/{anchor_id}/objects` | `limit`、`cursor`、`tenant_id` | `read.rs` L101-116 |
| 对象详情 | `GET /v1/pc/anchors/{anchor_id}/objects/{object_id}` | `tenant_id` | `read.rs` L117-124 |

- 允许参数之外的任何查询参数（含锚点列举的 `tenant_id`）→ 400 `VALIDATION_FAILED`（`read.rs` L96-98、L104-106、L120-122）；但该判定发生在认证与 tenant 校验**之后**（§5.5），因此带越权 `tenant_id` 的锚点列举会先得 403。
- 仅前缀 `/v1/pc/` 下的请求进入本只读面；非 GET 一律 405 `METHOD_NOT_ALLOWED`（`read.rs` L48-57）。`/health`、`/metrics` 与 CUT 路由不属于本协议。
- 路径段与查询参数使用同一百分号解码（`%XX`；`+` → 空格）；非法转义或解码后非 UTF-8 → 400 `VALIDATION_FAILED`（`read.rs` L425-461）。路由分段匹配：多/少路径段或尾随 `/` 均不匹配 → 404 `NOT_FOUND`。

### 4.2 环境特定配置

`allowed_callers`、`allowed_tenants`、锚点注册表（`product:<id>` / `platform:<tenant>`）、JWT 秘钥（`JwtConfig::Hs256` 环境变量，长度 <32 拒绝启动）由部署配置注入（`auth.rs` L182-204）。`JwtConfig::Static` 仅测试用，生产拒绝（`auth.rs` L200-202）。

## 5. 线路契约

### 5.1 请求参数（现状）

| 参数 | 位置 | 类型 | 必填 | 约束 / 语义（源码） |
|---|---|---|---|---|
| `Authorization` | Header | string | 是 | `Bearer <Service JWT>`；须满足 §6.1；缺失/格式错/验签失败/`alg`≠HS256/过期/`aud` 不等 → 401 `AUTHENTICATION_FAILED`（`auth.rs` L68-129、L150-155） |
| `tenant_id` | Query | string | 否 | 出现时在任何路由判定之前做允许范围校验（§5.5 S4）；不在允许范围 → 403 `AUTHORIZATION_DENIED`（`read.rs` L79-87；`auth.rs` L168-177）。锚点列举即使带上在范围内的 `tenant_id` 也会在 S6 被白名单拒绝为 400（P0-04） |
| `limit` | Query | integer | 否 | 默认 50；范围 1..=200；`0`、`>200`、非数字、负数 → 400 `VALIDATION_FAILED`（`read.rs` L410-423；L25-26） |
| `cursor` | Query | string | 否 | 上一页 `next_cursor` 原文（入 URL 前需百分号编码）；语义与绑定见 §5.4 |
| `anchor_id` | Path | string | 是 | `product:<id>` 或 `platform:<tenant>`；`<id>`/`<tenant>` 须非空且仅 `[A-Za-z0-9_-]`；其余形态（含 `project:`）→ 400 `VALIDATION_FAILED`（`anchor.rs` L31-55；`read.rs` L328-329） |
| `object_id` | Path | string | 是 | 非空、≤128 字节、仅 `[A-Za-z0-9_-]`（**不含 `.`**）；否则 400 `VALIDATION_FAILED`（`read.rs` L366-372、L244-250） |

**查询语法约束（S2，早于认证）：** 每段须含 `=`；键非空；不得重复键；`%` 转义须合法且解码为 UTF-8；否则 400 `VALIDATION_FAILED`（`read.rs` L374-397）。

### 5.2 响应模式（现状）

**锚点列举 `200`**（`read.rs` L129-147）：

| 字段 | 类型 | 语义 |
|---|---|---|
| `anchors` | array | 元素 `{ anchor_id: string, kind: "product" \| "platform" }`；按 `anchor_id` UTF-8 字节序升序（`anchor.rs` L160-164），**不是配置顺序**（X-1）。**不按 `tenant_id` 过滤**：列出全部已配置锚点 |

**对象列举 `200`**（`read.rs` L149-232）：

| 字段 | 类型 | 语义 |
|---|---|---|
| `anchor_id` | string | 回显请求路径中的 `anchor_id`（解码后原样） |
| `objects` | array | 摘要元素：`id, kind, title, summary, created_at, updated_at, revision`（无正文） |
| `next_cursor` | string \| null | 还有下一页时为游标，否则 `null` |
| `unreadable` | string[] | **透传** `cognition-fs` `ListPage.unreadable`（`read.rs` L218-222），**不承诺为空**（P0-05）。现状可含：条目名非 UTF-8（记录为 `objects/<non-utf-8-name>`）或在列目录与取元数据之间消失的条目（`cognition-fs/src/list.rs` L146-L208）。仅当锚点的 `objects/` 目录不存在时走空页分支，合成 `objects: []`、`next_cursor: null`、`unreadable: []`（`read.rs` L164-176） |

- 列举内若遇到非文件或文件名不以 `.md` 结尾的条目、条目读取失败、或 front matter 解析失败 → 整页 **500 `INTERNAL_ERROR`**（fail-closed，不跳过；`read.rs` L186-210）。

**对象详情 `200`**（`read.rs` L234-321）：

| 字段 | 类型 | 语义 |
|---|---|---|
| `anchor_id` | string | 回显 |
| `object` | object | `id, kind, product_id, title, summary, created_at, updated_at, evidence_commit (string\|null), path, revision, body_markdown`（`read.rs` L292-313） |

- `path` 为锚点 Workspace 内相对路径 `objects/<lowercase-id>.md`。对象不存在 → 404 `OBJECT_NOT_FOUND`；对象文件过大 → 413 `PAYLOAD_TOO_LARGE`；读取/解析失败 → 500 `INTERNAL_ERROR`（`read.rs` L254-290）。

### 5.3 标识符、修订与时间戳

- `anchor_id`：`product:<id>` / `platform:<tenant>`（§5.1）。
- `object_id`：安全标识符 `[A-Za-z0-9_-]{1,128}`（无 `.`）。**寻址时按 ASCII 小写化为文件名**（`content.rs` L216-221），故合法 id 的大小写变体命中同一对象；响应 `object.id` 取自文件 front matter（X-2）。
- `revision`（P1-03）：PC 服务返回的是 cognition-fs 生成的**不透明服务端数据修订标识**，形如 `rkfs1-…`（`cognition-fs/src/revision.rs` L1-L52、L63）。它绑定路径、对象类型、内容哈希、每路径代际计数与进程本地会话随机数，并用进程本地密钥做 HMAC；**不得将其解释为 Git Commit SHA，也不存在已定义的 Git 提交映射**（Q-3）。调用方只可原样存储、原样回显，不得解析其内部结构；跨进程/重启后的可比性不被保证。
- `evidence_commit`：对象 front matter 中的可选字符串，当前只读面**原样回显、不做提交存在性或格式校验**；与 `revision` 是两回事。
- `created_at` / `updated_at`：对象 front matter 提供的字符串，原样返回；本协议不重新解释其格式，也不把它们等同于服务端读取时间；内容时间语义归 PC 内容模型。

### 5.4 分页与游标（P1-02）

- **形态：** `next_cursor` 为不透明字符串，由 `cognition-fs` 游标密封器生成，可能包含需 URL 编码的字符；调用方须原样（编码后）回传，不得构造或修改。
- **绑定范围（源码）：** 游标记封时绑定了①进程本地 Workspace 实例的密钥与随机数（每个锚点一个独立 Workspace；`cognition-fs/src/cursor.rs`）、②操作与作用域（`list` + 目录 `objects`）、③**生成时的 `limit`**（`cognition-fs/src/list.rs` L116-121）。因此游标只在「同一服务进程 + 同一锚点 Workspace + 同一路由 + 相同 `limit`」下有效。
- **失效表现：** 被篡改、跨锚点、跨进程/重启/多副本、或换用不同 `limit` 回放 → `FsError::InvalidCursor` → 400 `VALIDATION_FAILED`，`message` 以 `invalid cursor:` 开头（`read.rs` L177-179）。
- **不承诺：** 跨请求持久化、跨实例共享、全局分页、或「调用方单次调用内必须消费完」以外的任何保证；`limit` 在两页之间必须保持不变。
- **边界行为：** 「游标忽略」仅发生在锚点 `objects/` 目录不存在的空页分支（该分支直接返回 200 空页，不打开游标；`read.rs` L162-176）。这是实现现状，不是推荐的调用方式。
- 无服务端 `sort` / `offset` 参数；不提供总数（total）字段。

### 5.5 执行顺序与错误优先级（P0-06）

**入口分派（`server.rs` L167-170）：** 路径以 `/v1/pc/` 开头 → 交本只读面；否则进入服务总路由（`/health`、`/metrics`、CUT 路由；其余 404）。

| 阶段 | 动作 | 失败结果（源码） |
|---|---|---|
| S0 | 前缀判定 `/v1/pc/` | 非该前缀 → 本协议不适用（`read.rs` L48-50） |
| S1 | 方法判定 GET | 非 GET → **405 `METHOD_NOT_ALLOWED`**（`read.rs` L51-57；**早于认证**） |
| S2 | 查询语法解析（`=`、非空键、唯一键、合法百分号转义、UTF-8） | 400 `VALIDATION_FAILED`（`read.rs` L70-73；**早于认证**） |
| S3 | JWT 校验（签名、`alg`、`exp`、`aud`）；再查 `sub` 允许名单 | 401 `AUTHENTICATION_FAILED`；`sub` 不在名单 → **403 `AUTHORIZATION_DENIED`**（`read.rs` L74-77；`auth.rs` L144-166） |
| S4 | 取 `tenant_id`；存在则做允许范围校验 | 403 `AUTHORIZATION_DENIED`（`auth.rs` L168-177） |
| S5 | 路径百分号解码 | 400 `VALIDATION_FAILED`（`read.rs` L89-92） |
| S6 | 路由匹配 → 每路由查询白名单 → `limit` 解析 | 未知路由 → **404 `NOT_FOUND`**；未知参数/非法 `limit` → 400 `VALIDATION_FAILED`（`read.rs` L94-126） |
| S7 | 处理器：锚点解析 → 锚点登记查找 → platform 锚点 tenant 匹配 → `object_id` 校验 → 存储读取 / 游标解封 → 解析 | 400（非法 `anchor_id` / `object_id` / 游标）；**404 `ANCHOR_NOT_FOUND`**；403 `AUTHORIZATION_DENIED`（platform 锚点缺/错 `tenant_id`）；404 `OBJECT_NOT_FOUND`；413 `PAYLOAD_TOO_LARGE`；500 `INTERNAL_ERROR`（`read.rs` L156-159、L244-290、L323-350） |

**典型可达组合（已由测试验证，见证据文档 §6）：**

| 请求 | 凭证 | 结果 |
|---|---|---|
| `POST /v1/pc/anchors` | 无 | 405 `METHOD_NOT_ALLOWED` |
| `GET /v1/pc/anchors?broken` | 无 | 400 `VALIDATION_FAILED`（S2） |
| `GET /v1/pc/anchors?tenant_id=tenant-other` | 无 | 401 `AUTHENTICATION_FAILED`（S3 早于 S4） |
| `GET /v1/pc/anchors?tenant_id=tenant-other` | `ai-pm` | 403 `AUTHORIZATION_DENIED`（S4 早于 S6） |
| `GET /v1/pc/anchors?tenant_id=tenant-alpha` | `ai-pm` | 400 `VALIDATION_FAILED`（S6：锚点列举白名单为空） |
| `GET /v1/pc/anchors?foo=1` | 无 / `ai-pm` | 401 / 400（白名单判定在认证之后） |
| `GET /v1/pc/nope` | 无 / 非名单 / `ai-pm` | 401 / 403 / 404（路由判定在认证与名单之后） |
| `GET /v1/pc/anchors/product:x/objects` | `ai-pm` | 400 `VALIDATION_FAILED`（锚点格式） |
| `GET /v1/pc/anchors/product:nope/objects` | 无 / `ai-pm` | 401 / 404 `ANCHOR_NOT_FOUND` |
| `GET /v1/pc/anchors/platform:tenant-alpha/objects` | `ai-pm` | 403 `AUTHORIZATION_DENIED`（platform 锚点要求匹配 `tenant_id`，S7） |

> 结论：**不能把「先认证、再 tenant、再路由」当作完整的安全顺序描述**。方法检查与查询语法解析在认证之前；tenant 范围校验在认证之后、路由匹配之前；锚点/对象级校验在路由匹配之后。本协议只登记上表源码事实，不主张更强的安全保证。

### 5.6 示例（现状）

```json
// GET /v1/pc/anchors
{ "anchors": [ { "anchor_id": "platform:tenant-alpha", "kind": "platform" },
               { "anchor_id": "product:prod-alpha", "kind": "product" } ] }

// GET /v1/pc/anchors/product:prod-alpha/objects?limit=1
{ "anchor_id": "product:prod-alpha",
  "objects": [ { "id": "01JF0000000000000000000001", "kind": "feature", "title": "…", "summary": "…",
                 "created_at": "2026-12-28T00:00:00Z", "updated_at": "2026-12-28T00:00:00Z",
                 "revision": "rkfs1-…" } ],
  "next_cursor": null, "unreadable": [] }

// GET /v1/pc/anchors/platform:tenant-alpha/objects（缺 tenant_id）
// → 403 {"error":{"code":"AUTHORIZATION_DENIED","message":"platform anchor requires matching tenant_id","retryable":false}}
```

## 6. 身份、权威性与权限

### 6.1 四层边界（P1-01）

| 层 | 作用 | 源码 / 判定 | PC 服务是否执行 |
|---|---|---|---|
| ① Service JWT | 证明调用方**服务身份**：`Bearer` 令牌、HS256 验签、`exp`（unix 秒，`now_ms >= exp*1000` 即过期）、`aud` 精确匹配（字符串或单元素数组）| `auth.rs` L68-129 | 是（401） |
| ② Service Allowlist | `sub` 必须等于 `allowed_callers` 中某值 | `auth.rs` L156-161 | 是（403 `AUTHORIZATION_DENIED`） |
| ③ Tenant Scope | 可选 `tenant_id` 须在 `allowed_tenants` 内；**空名单 = 不校验**（部署注意） | `auth.rs` L168-177 | 是（仅当请求携带 `tenant_id`，403）；不据此过滤列表结果 |
| ④ Product / Project Scope（业务授权） | 终端用户 Product membership、Product–Project 关联、结果裁剪 | 按 `IV-ACCESS-001` 修订 1 在 **AI-PM** 侧执行 | **否** |

- **现状声明：** PC 服务只提供①–③的服务级校验与协议定义的读取能力；**不独立承担、也未实现 AI-PM 的 Product 级用户授权**。消费端必须在读取结果进入业务上下文之前执行相应的 Product / Project 访问范围校验与过滤，并写入 Context Manifest（`IV-ACCESS-001` 修订 1 R1-7）。不得因 AI-PM 已执行 Product 级授权而声称 PC 服务执行了该授权。
- **锚点语义：** `product:<id>` 锚点只按配置绑定决定可读内容，不校验 `tenant_id` 与 Product 的对应关系；`platform:<tenant>` 锚点要求请求 `tenant_id` 与该锚点后缀逐字节相等（并再经 `check_tenant`），否则 403（`read.rs` L334-348）。`tenant_id` 不对锚点列举做任何过滤。
- **权威性与所有权：** PC 服务拥有全部对象内容与修订；AI-PM 只持有引用与 Manifest 记录。
- **委派语义：** 无（无委托 token）。
- **审计：** PC 服务现状无独立审计通道；调用记录以 AI-PM 侧 Context Manifest 为准（Q-7）。

## 7. 错误与拒绝行为

### 7.1 封装

只读面内错误体：`{"error":{"code":"…","message":"…","retryable":false}}`；读取面所有错误码的 `retryable` 均为 `false`（`read.rs` `READ_ERROR_RETRYABLE` L28、`error()` L480-490；协议错误经 `error.rs` `to_body` L131-138 输出）。

### 7.2 错误码表（现状，全量）

| 错误码 | HTTP | 触发条件（源码） | 可重试 |
|---|---:|---|---:|
| `AUTHENTICATION_FAILED` | 401 | 缺 `Bearer `、令牌非三段、`alg`≠HS256、签名不匹配、缺 `sub`、`exp` 缺失/非整数/已到期、`aud` 缺失/非字符串或单元素数组/不等于配置受众（`auth.rs` L68-129、L150-154） | 否 |
| `AUTHORIZATION_DENIED` | 403 | ①`sub` 不在 `allowed_callers`；②`tenant_id` 不在 `allowed_tenants`（非空名单时）；③platform 锚点缺/不匹配 `tenant_id`；④platform 锚点匹配后再经 `check_tenant` 失败（`auth.rs` L156-176；`read.rs` L334-348） | 否 |
| `VALIDATION_FAILED` | 400 | 查询语法（缺 `=`、空键、重复键、非法转义/编码）；路径解码失败；未知查询参数；`limit` 非法；非法 `anchor_id`；非法 `object_id`；非法/失效游标；对象路径非法（`read.rs` L70-126、L177-179、L244-250、L263-269、L328-329） | 否 |
| `NOT_FOUND` | 404 | `/v1/pc/` 前缀下不匹配任何只读路由（含尾随 `/`、段数不符、未知路径）（`read.rs` L125） | 否 |
| `ANCHOR_NOT_FOUND` | 404 | `anchor_id` 格式合法但未在服务配置的锚点注册表中（`read.rs` L330-333） | 否 |
| `OBJECT_NOT_FOUND` | 404 | 锚点存在且 `object_id` 合法，但对象文件不存在（`read.rs` L254-262） | 否 |
| `PAYLOAD_TOO_LARGE` | 413 | 对象详情读取时对象文件超过 cognition-fs 大小上限（`read.rs` L270-276）；传输层请求体超过服务上限（`server.rs` L146-164） | 否 |
| `METHOD_NOT_ALLOWED` | 405 | `/v1/pc/` 前缀下非 GET 方法（`read.rs` L51-57） | 否 |
| `INTERNAL_ERROR` | 500 | `objects/` 出现非 `.md` 条目；对象读取/解析失败；列表失败（含锚点 `objects/` 目录列举异常）；`TooLarge` 等存储错误（`read.rs` L180-210、L277-290） | 否 |

- 共享错误枚举中的 `RATE_LIMITED` / `SERVICE_UNAVAILABLE` 等**不在只读面抛出**（`error.rs` L55-79 仅注册表；只读面只使用上表）。
- `AUTHORIZATION_FAILED`（0.1.0 曾出现）**不存在于源码**，本版全部更正为 `AUTHORIZATION_DENIED`（P0-01）。

### 7.3 只读面外的 404（X-5）

不以 `/v1/pc/` 开头、也不匹配服务其它路由的请求，由 `server.rs` 总路由返回 `404 {"error":{"code":"NOT_FOUND","message":"unknown route"}}` —— **不含 `retryable` 字段**。调用方若把 404 体当只读面封装解析需容忍该差异。

## 8. 截止时间、重试与幂等性

- **超时：** 传输层对读取请求头/体设 10 秒超时（`server.rs` L147-150）；对处理器执行与响应写出**未定义**服务端截止时间。调用方应设自身客户端超时（建议值 TBD）。
- **重试：** 读取幂等，仅传输层瞬时故障可由调用方重试；业务错误（4xx/500 错误码）不重试。
- **幂等：** 同参数重复调用不改变状态；不保证两次调用之间内容不变（见 §9）。
- **缓存（P1-05）：** 本版**不定义**缓存协议：无 `ETag`、无 `If-None-Match`、无 `Cache-Control` 契约，不承诺任何缓存一致性语义；每次调用读取当前 Workspace 状态。缓存策略待真实使用出现性能需求后另立设计。

## 9. 顺序与状态机

- 无状态机；读取无持久化状态（游标密钥为进程内存）。
- **现状排序（X-1 / X-3）：** 锚点按 `anchor_id` UTF-8 字节序升序；对象按目录项名 UTF-8 字节序升序（`cognition-fs/src/list.rs` 名字排序 L166-L167）。
- **不承诺快照一致性：** 每次调用是一次独立目录/文件读取；并发的写入（另一通道）可能让列表在两次分页之间增删条目。游标为键集游标（严格大于上一页最后条目名），不是快照；新插入到游标之前的条目不会被返回。
- 无会话、无租约、无订阅；无服务端事件顺序语义。

## 10. 版本与兼容性

- 版本位置：路径前缀 `/v1`；本记录版本 `0.1.1`。
- 向后兼容变更（在批准后）：新增可选响应字段、新增只读端点。
- 破坏性变更：删除/重命名字段、改变错误码或 HTTP 状态、改变授权模型、改变游标语义 → 需新版本路径或明确迁移。
- 弃用窗口：TBD。
- **0.1.0 → 0.1.1 是修订草案而非已批准版本；0.1.0 文本保留于 `IVP-PC-SERVICE-001.md`，不得作为实现依据。**

## 11. 与其它协议的关系

| 协议 | 关系 |
|---|---|
| `IVP-AI-PM-PC-CUT-001` | 写侧 CUT 线路；本记录仅读侧，互不覆盖；读面不返回任何 CUT 能力 |
| `IVP-PROJC-SERVICE-001`、`IVP-KB-SERVICE-001` | 同形只读线路（本日各自修订 0.1.1）；本记录为基线形状 |
| `IVP-AI-PM-HTTP-001` | 前端 ↔ AI-PM；本记录不经过该边界 |
| `IVP-AI-PM-MCP-001` | 外部 Harness ↔ ai-pm `/mcp`；本记录不是 MCP 工具 |

## 12. 守卫与不变量

1. GET-only（`/v1/pc/` 前缀下非 GET → 405，且 405 早于认证）。
2. 只读面不返回写入、批准、发布或 CUT 能力。
3. 查询参数严格白名单；锚点列举**不接受任何查询参数**（含 `tenant_id`）。
4. 路径参数不拼接为文件系统路径；`anchor_id`/`object_id` 经校验；`project:` 等其他前缀锚点拒绝。
5. **执行顺序以 §5.5 阶段表 S0–S7 为准**（不再使用「先认证、再 tenant、再路由」的笼统表述）。
6. 服务级校验（JWT、Allowlist、Tenant Scope）不代表用户级/Product 级授权；业务授权由 AI-PM 执行（§6）。

## 13. 未决问题与能力缺失

| 编号 | 问题 / 缺失 | 处置建议 | 阻塞本记录批准？ |
|---|---|---|---:|
| Q-1 | 是否引入用户级委托（user-scope token / on-behalf-of）使 PC 服务可独立执行用户级授权 | 另立协议修订；首期维持 AI-PM 侧授权（R1-7） | 否（须在批准前记录结论） |
| Q-2 | **检索/过滤能力缺失**（无全文搜索，无按 `kind`/`product_id` 过滤）— 现状未实现 | 首期以 list + detail 组合；provider 是否补 search/filter 另立任务；协议不预留 | 否 |
| Q-3 | `revision` 与 Git commit 的映射未定义（`revision` 不是 commit） | 提供方如需要另定；调用方只原样记录 `revision` 原文 | 否 |
| Q-4 | **代码仓库文件读取端点不存在**（R1-3 所需）— 现状未实现 | 归 DEV-决策-037 OD-3 归属裁决（ProjC 证据契约 vs ai-pm 仓库存储） | 否 |
| Q-5 | 游标绑定进程本地 Workspace 与 `limit`（见 §5.4） | 调用方在单进程、单页链内保持 `limit` 不变；provider 若要无状态/跨副本分页须另立修订 | 否 |
| Q-6 | 排序键是否升级为长期承诺 | 现状为字节序；需要冻结时由提供方声明 | 否 |
| Q-7 | 审计/访问日志通道未定义 | 以 AI-PM Context Manifest 为准；provider 侧日志 TBD | 否 |
| Q-8 | 缓存语义未定义（P1-05） | 首期不做缓存；出现性能需求再设计 | 否 |

**能力缺失清单（必须在消费方设计中被当作「不可用」，不得当作「已实现」）：**

- 代码文件读取：无端点（Q-4）。
- 全文搜索 / 字段过滤：无端点、无参数（Q-2）。
- 关系图 / 引用解析：无端点。
- 修订历史列举 / revision ↔ commit 映射：无端点、无定义（Q-3）。
- 服务端用户级授权：无（§6）。

## 14. 状态与批准记录

| 日期 | 事件 | 说明 |
|---|---|---|
| 2026-12-31 | 起草（Draft 0.1.0） | 按 `congition` main `f2172a7` 实读登记；未评审、未批准；文本保留于 `IVP-PC-SERVICE-001.md` |
| 2027-01-01 | 修订（Draft 0.1.1，本文件） | 按 DEV-TASK-185 评审/审计结论修订 P0-01…P0-06、P1-01…P1-05 及 X-1…X-6；分支 `docs/dev-task-186-protocol-audit-0.1.1`；**未经独立复核、未经 Owner 批准，不构成批准或实现授权** |
