# IVP-PROJC-SERVICE-001 — AI-PM ↔ ProjC 服务只读读取线路契约

- 状态：**修订草案（Draft 0.1.1）** — 在 Draft 0.1.0（原文保留于 [IVP-PROJC-SERVICE-001.md](IVP-PROJC-SERVICE-001.md)，**未改动**）基础上，按 DEV-TASK-185 评审/审计结论逐项修订；**未经独立复核与 Owner 批准，不构成批准，亦不构成实现授权，不改变任何现有行为**
- 版本：`0.1.1`（修订草案；取代 0.1.0 作为当前待审文本，0.1.0 保留作审计对照）
- 创建/更新日期：`2026-12-31` 起草（0.1.0） / `2027-01-01` 修订（0.1.1）
- 修订依据：DEV-TASK-185 评审/审计结论 P0-01…P0-06、P1-01…P1-05（原文归档见 [DEV-REVIEW-169 独立评审报告](../result/DEV-TASK-185/DEV-REVIEW-169-独立评审报告-2027-01-01.md)）；逐项证据见 [PROTOCOL-AUDIT-EVIDENCE-0.1.1](../result/DEV-TASK-186/PROTOCOL-AUDIT-EVIDENCE-0.1.1.md)
- 任务：[DEV-TASK-186](../docs/开发/任务/DEV-TASK-186-认知只读线路协议0.1.1修订与审计证据.md)
- 提供方负责人：ProjC 服务 = `Idevance/congition`（`crates/projc-service`）
- 消费方负责人：AI-PM = `Idevance/ai-pm`（Goal-chat 上下文供给层 / Cognition Explorer BFF）；具体责任人 TBD
- 协议类型：API（HTTP/GET 只读请求/响应）
- 传输方式/绑定：HTTP/1.1（及以上），JSON（UTF-8）；无流式、无推送
- 参与程序：`Idevance/congition` 的 `projc-service`；`Idevance/ai-pm`（读取调用方）
- 规范机器可读模式：TBD
- 相关决策/需求/任务：[DEV-决策-037](../docs/开发/决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md)；`IV-ACCESS-001` 修订 1；[IVP-PC-SERVICE-001 0.1.1](IVP-PC-SERVICE-001-0.1.1.md)（基线形状，本记录复用其 §2、§3、§6–§12 的通用条款并按本节更正覆盖）；`IVP-AI-PM-PROJC-CUT-001`（写侧）
- 来源基线（逐行实读）：`Idevance/congition` main `f2172a77c42bfe469c47617b61c996899475805c`：`crates/projc-service/src/read.rs`（559 行）、`auth.rs`（377 行）、`identity.rs`、`topo/layout.rs`、`object/document.rs`、`server.rs`；`crates/cognition-fs/src/{list.rs,cursor.rs,revision.rs}`；`Idevance/dev-ai-om` main `5bd335ee`

> **登记性质与更正声明。** 本记录是对**已存在于代码中的只读面**做协议登记与更正（协议注册表强制规则 1–4）。凡标注「现状」者为基线提交源码取证事实，并附源码位置；「TBD / Q-n」为未定案。
>
> 本版（0.1.1）更正：`AUTHORIZATION_DENIED` 统一（P0-01）、`unreadable` 透传（P0-05）、执行顺序阶段表（P0-06）、授权四层边界（P1-01）、游标绑定（P1-02）、`revision` 语义（P1-03）、搜索/缓存边界（P1-04/P1-05）；并更正 X-1…X-6（§0.2）。0.1.0 中「`AUTHORIZATION_FAILED`」「`unreadable` 恒为空」「列表不承诺稳定排序」等表述作废。

## 0. 本版修订摘要

### 0.1 P0 / P1 处置

| 编号 | 主题 | 本版处置 | 落点 |
|---|---|---|---|
| P0-01 | 授权失败错误码 | 统一为源码实际值 `AUTHORIZATION_DENIED`（403）；`AUTHENTICATION_FAILED`（401）与 403 分列；删除 `AUTHORIZATION_FAILED` | §5.5、§7 |
| P0-05 | `unreadable` 恒为空 | 更正为透传 `cognition-fs` `ListPage.unreadable`，**不承诺为空**；仅 `projects/<id>/objects/` 目录不存在时合成 `[]` | §5.2 |
| P0-06 | 执行顺序描述不准 | 阶段表 S0–S7 + 可达组合示例；撤回笼统「先认证、再 tenant、再路由」表述 | §5.5、§12 |
| P1-01 | 授权边界 | 四层边界；ProjC 不执行 Product 级/用户级授权，只校验 Service JWT + 允许名单 + 可选 tenant；Project Scope 由 AI-PM 执行 | §6 |
| P1-02 | 分页与游标 | 游标绑定 Project Workspace 实例、`list`+`objects`、`limit`；失效与边界行为写明 | §5.4 |
| P1-03 | Revision 语义 | `revision` 为不透明服务端数据修订标识（`rkfs1-…`），不得解释为 Git Commit SHA；`evidence_commit` 为独立 front matter 字段 | §5.3 |
| P1-04 | 搜索能力 | 只有 list + detail；无全文检索、无按 `type`/关键词过滤；协议不预留搜索行为 | §1、§13 |
| P1-05 | 缓存 | 不定义缓存协议、不承诺一致性 | §8 |

### 0.2 审计中额外更正的次级登记误差（X 项）

| 编号 | 0.1.0 表述 | 源码事实 | 本版落点 |
|---|---|---|---|
| X-1 | 0.1.0 未写明对象列表排序 | 目录项名 UTF-8 字节序升序（`cognition-fs/src/list.rs` L166-L167）；项目列表按 `project_id` 排序（`read.rs` L158） | §5.2、§9 |
| X-2 | `object_id`「须为合法 ProjC ULID」 | 精确规则：恰好 26 字符、Crockford Base32（无 `I`,`L`,`O`,`U`）、**整体全大写或整体全小写**，混用大小写拒绝（`identity.rs` L61-90）；寻址时规范化为小写磁盘名，响应 `id` 取 front matter | §5.1、§5.3 |
| X-3 | `project_id`「大写/不安全 → 400」 | 精确规则：非空、≤128 字节、仅 `[a-z0-9._-]`，且复用 `cognition-fs` `ProjectId` 组件规则（拒绝 Windows 设备名、尾随点、穿越片段）；`ProjectDirName::parse`（`topo/layout.rs` L49-70） | §5.1 |
| X-4 | 未说明 `allowed_tenants` 为空 | 空名单 = 不校验 tenant（`auth.rs` L171-179） | §6 |
| X-5 | 未说明非只读前缀路由 404 形态 | 非 `/v1/projc/` 的未知路由由总路由返回 404 `NOT_FOUND`，体**不含 `retryable`**（`server.rs` L269-272）；只读面内错误恒含 `retryable:false` | §7.3 |
| X-6 | 未说明响应可空字段 | 详情/摘要的 front matter 字段（`title`、`summary`、`created_at`、`updated_at`、`evidence_commit`、`project_id`）缺失时输出 `null`（`field()`，`read.rs` L319-323、L400-404）；`type` 为必填对象类型 | §5.2 |

## 1. 目的与边界

- **解决的问题：** AI-PM 以服务间通道只读 ProjC 的 Project 技术认知对象。
- **范围内（三个 GET 操作）：** 项目列举、对象列举（分页）、对象详情。
- **范围外（明确的能力缺失或未定义，不得表述为已实现）：**
  - 写入/CUT（`IVP-AI-PM-PROJC-CUT-001`）；
  - **关系图与关系读取（现状未实现）**：`read.rs` 模块头明示 "Relations are not part of this slice"（Q-7）；不提供 `relationships/` 读取端点；
  - **检索 / 过滤（现状未实现）**：无全文搜索、无按 `type`/关键词过滤、无跨 Project 聚合（Q-2）；
  - **代码仓库文件读取端点（现状未实现）**：R1-3 所需，Q-4；
  - 修订历史列举（现状未实现）；
  - 用户级授权（在 AI-PM 侧，见 §6）。
- **领域对象负责人：** ProjC 内容（对象、修订、来源证据）= ProjC 服务；线路语义 = ProjC 服务提供方。
- **权威事实来源：** `Idevance/congition` 基线提交代码现状 + 本记录。

## 2. 参与方与信任边界

同 [IVP-PC-SERVICE-001 0.1.1](IVP-PC-SERVICE-001-0.1.1.md) §2 的通用条款。ProjC 差异：

- **作用域单位是 Project（不是 Product 锚点）。** 读取按 `project_id` 作用域；`project_id` 取平台 Project 身份的小写磁盘形式（O-2）；大写或不安全 id 显式拒绝（400），不静默映射；格式合法但 Project 目录不存在 → 404 `PROJECT_NOT_FOUND`（读取永不创建目录；`read.rs` L362-395）。
- **`project_id` 是选择器不是授权**；AI-PM 必须先按 Product–Project association（`IV-ACCESS-001` 修订 1 R1-1）过滤后调用。
- **授权责任在 AI-PM（R1-7）。** ProjC 服务只校验 Service JWT + 调用方允许名单 + 可选 `tenant_id` 范围（§6.1）；不执行用户级或 Product 级授权。
- **无 Product 级锚点概念**；`tenant_id` 不参与 Project 存在性判断，也不过滤列表结果。

## 3. 交互生命周期

同 [IVP-PC-SERVICE-001 0.1.1](IVP-PC-SERVICE-001-0.1.1.md) §3（同步 GET、无状态、幂等、无副作用）。

## 4. 传输方式与端点

| 操作 | 方法与路由 | 允许的查询参数（严格白名单） | 源码 |
|---|---|---|---|
| 项目列举 | `GET /v1/projc/projects` | `tenant_id` | `read.rs` L113-118 |
| 对象列举 | `GET /v1/projc/projects/{project_id}/objects` | `limit`（默认 50，上限 200）、`cursor`、`tenant_id` | `read.rs` L119-137 |
| 对象详情 | `GET /v1/projc/projects/{project_id}/objects/{object_id}` | `tenant_id` | `read.rs` L138-148 |

- 非 GET → 405 `METHOD_NOT_ALLOWED`（且早于认证；`read.rs` L69-75）；`/v1/projc/` 前缀下未知路由 → 404 `NOT_FOUND`（L149）；未知查询参数 → 400 `VALIDATION_FAILED`。
- 仅前缀 `/v1/projc/` 属于本协议；`/health`、`/metrics` 与 CUT 路由不属于本协议。
- 路径段与查询参数共用百分号解码（`%XX`；`+` → 空格），非法转义/非 UTF-8 → 400（`read.rs` L470-506）。

## 5. 线路契约

### 5.1 请求参数（现状）

| 参数 | 位置 | 类型 | 必填 | 约束 / 语义（源码） |
|---|---|---|---|---|
| `Authorization` | Header | string | 是 | `Bearer <Service JWT>`；同 PC §6.1；失败 401 `AUTHENTICATION_FAILED`（`auth.rs` L86-169） |
| `tenant_id` | Query | string | 否 | 出现时在路由判定前做允许范围校验，不在范围 → 403 `AUTHORIZATION_DENIED`（`read.rs` L97-105） |
| `limit` | Query | integer | 否 | 默认 50，1..=200；非法/越界 → 400 `VALIDATION_FAILED`（`read.rs` L455-468） |
| `cursor` | Query | string | 否 | 上一页 `next_cursor` 原文（编码后回传）；语义见 §5.4 |
| `project_id` | Path | string | 是 | 非空、≤128 字节、仅 `[a-z0-9._-]`，并通过 `cognition-fs` `ProjectId` 组件规则；大写/不安全/穿越 → 400 `VALIDATION_FAILED`，不静默规范化（`topo/layout.rs` L49-70；`read.rs` L366-367） |
| `object_id` | Path | string | 是 | 恰好 26 字符、Crockford Base32（字母表无 `I,L,O,U`）、整体全大写或整体全小写；混用/其他 → 400 `VALIDATION_FAILED`（`identity.rs` L61-90；`read.rs` L268-278） |

查询语法约束同 PC §5.1（缺 `=`、空键、重复键、非法转义/非 UTF-8 → 400，且发生在认证之前；`read.rs` L419-442）。

### 5.2 响应模式（现状）

**项目列举 `200`**（`read.rs` L153-170）：

| 字段 | 类型 | 语义 |
|---|---|---|
| `projects` | array | 元素 `{ project_id: string }`；`projects/` 下的目录名，按 `project_id` UTF-8 字节序排序（`read.rs` L158），并过滤掉不满足 `ProjectDirName::parse` 的目录名（L161） |

**对象列举 `200`**（`read.rs` L172-261）：

| 字段 | 类型 | 语义 |
|---|---|---|
| `project_id` | string | 回显（小写形式） |
| `objects` | array | 摘要：`id, type, title, summary, created_at, updated_at, revision`；缺失的 front matter 字段输出 `null`（X-6） |
| `next_cursor` | string \| null | 下一页游标；无更多页为 `null` |
| `unreadable` | string[] | **透传** `cognition-fs` `ListPage.unreadable`（`read.rs` L244-248），**不承诺为空**（P0-05）。仅 `projects/<project_id>/objects/` 目录不存在时走空页分支，合成 `objects: []`、`next_cursor: null`、`unreadable: []`（`read.rs` L186-199） |

- 列举内遇到非 `.md` 条目 / 读取失败 / front matter 解析失败 → 整页 500 `INTERNAL_ERROR`（fail-closed；`read.rs` L212-238）。
- 游标非法/失效 → 400 `VALIDATION_FAILED`（`read.rs` L200-202）；`limit`/输入非法 → 400 `VALIDATION_FAILED`（`InvalidInput`，L203-205）。

**对象详情 `200`**（`read.rs` L263-357）：

| 字段 | 类型 | 语义 |
|---|---|---|
| `project_id` | string | 回显（规范化小写名） |
| `object` | object | `id, type, project_id, title, summary, created_at, updated_at, evidence_commit (string\|null), path, revision, spec (JSON), body_markdown`（`read.rs` L324-346） |

- `type` 为 ProjC 对象类型（`doc.object_type`）；`spec` 为对象结构块（JSON）；`path` 为仓库相对路径 `projects/<project_id>/objects/<lowercase-id>.md`（`repo_rel_path`）。
- 缺失字段输出 `null`（`field()`）；`title`/`summary` 等缺失不导致 500，但 `id`/`type`/front matter 结构本身非法会导致解析失败 → 500。
- 对象不存在 → 404 `OBJECT_NOT_FOUND`；对象过大 → 413 `PAYLOAD_TOO_LARGE`；读取/解析失败 → 500 `INTERNAL_ERROR`（`read.rs` L281-317）。

### 5.3 标识符、修订与时间戳

- `project_id`：见 §5.1（X-3）。
- `object_id`：26 字符 Crockford Base32 ULID；规范化为大写用于逻辑身份，磁盘文件名为小写形式（`identity.rs` L94-96；`object/document.rs` `object_path` L408-411）。大小写一致性要求见 §5.1（X-2）。
- `revision`（P1-03）：cognition-fs 生成的**不透明服务端数据修订标识**（`rkfs1-…`），绑定路径/对象类型/内容哈希/代际计数/进程本地会话随机数与 HMAC 密钥（`cognition-fs/src/revision.rs` L1-L52、L63）。**不得解释为 Git Commit SHA**；与 Git 提交无已定义映射（Q-3）；仅可原样存储与回显，跨进程/重启不保证可比。
- `evidence_commit`：front matter 可选字段，原样回显（缺失为 `null`），当前只读面不做格式或存在性校验；与 `revision` 无推导关系。
- `created_at` / `updated_at`：front matter 字段原样返回（缺失为 `null`）；非服务端读取时间，格式由 ProjC 内容模型定义。

### 5.4 分页与游标（P1-02）

- **形态：** `next_cursor` 为不透明字符串；调用方须编码后原样回传，不得构造或修改。
- **绑定范围（源码）：** 每个 Project 一个按需打开并缓存的独立 `cognition-fs` Workspace（`read.rs` L39-48、L378-394）；游标记封绑定①该 Workspace 实例的进程本地密钥与随机数、②操作与目录（`list` + `objects`）、③**生成时的 `limit`**（`cognition-fs/src/list.rs` L116-121）。因此只有「同一进程 + 同一 Project Workspace + 同一路由 + 相同 `limit`」可回放。
- **失效表现：** 篡改、跨 Project（另一 Workspace）、跨进程/重启/多副本、或更换 `limit` → `FsError::InvalidCursor` → 400 `VALIDATION_FAILED`，`message` 以 `invalid cursor:` 开头（`read.rs` L200-202）。
- **边界行为：** 当 `projects/<project_id>/objects/` 目录不存在时，列表直接返回 200 空页，**不校验、不消费游标**（`read.rs` L184-199）——这是实现现状，不是推荐用法。
- **不承诺：** 跨请求持久化、跨副本共享、全局分页、total 计数；`limit` 在页链中必须保持不变。

### 5.5 执行顺序与错误优先级（P0-06）

**入口分派：** 路径以 `/v1/projc/` 开头 → 本只读面；否则服务总路由（`/health`、`/metrics`、CUT 路由；其余 404）。

| 阶段 | 动作 | 失败结果（源码） |
|---|---|---|
| S0 | 前缀判定 `/v1/projc/` | 非该前缀 → 本协议不适用（`read.rs` L66-68） |
| S1 | 方法判定 GET | 非 GET → **405 `METHOD_NOT_ALLOWED`**（早于认证；L69-75） |
| S2 | 查询语法解析 | 400 `VALIDATION_FAILED`（早于认证；L88-91） |
| S3 | JWT 校验；`sub` 允许名单 | 401 `AUTHENTICATION_FAILED`；403 `AUTHORIZATION_DENIED`（L92-95；`auth.rs` L150-169） |
| S4 | `tenant_id` 存在则校验范围 | 403 `AUTHORIZATION_DENIED`（L97-105） |
| S5 | 路径百分号解码 | 400 `VALIDATION_FAILED`（L107-110） |
| S6 | 路由匹配 → 查询白名单 → `limit` 解析 | 未知路由 404 `NOT_FOUND`；未知参数/非法 `limit` 400 `VALIDATION_FAILED`（L112-150） |
| S7 | 处理器：Project 解析（格式 / 列目录 / 存在性 / 打开缓存）→ `object_id` 校验 → 对象路径 → 读取/解析 或 游标解封 | 400（非法 `project_id`/`object_id`/游标）；500（列目录/打开失败、非 `.md`、读取/解析失败）；404 `PROJECT_NOT_FOUND`；404 `OBJECT_NOT_FOUND`；413 `PAYLOAD_TOO_LARGE`（L178-181、L264-317、L362-395） |

**典型可达组合（已由测试验证，见证据文档 §6）：**

| 请求 | 凭证 | 结果 |
|---|---|---|
| `POST /v1/projc/projects` | 无 | 405 `METHOD_NOT_ALLOWED` |
| `GET /v1/projc/projects?broken` | 无 | 400 `VALIDATION_FAILED`（S2） |
| `GET /v1/projc/projects?tenant_id=tenant-other` | 无 / `ai-pm` | 401 / 403 `AUTHORIZATION_DENIED` |
| `GET /v1/projc/projects?tenant_id=tenant-alpha` | `ai-pm` | 200（项目列举接受 `tenant_id`） |
| `GET /v1/projc/projects?foo=1` | 无 / `ai-pm` | 401 / 400（白名单在认证之后） |
| `GET /v1/projc/nope` | 无 / 非名单 / `ai-pm` | 401 / 403 / 404 |
| `GET /v1/projc/projects/PROJ-ALPHA/objects` | `ai-pm` | 400 `VALIDATION_FAILED`（大写不静默映射） |
| `GET /v1/projc/projects/proj-gamma/objects` | `ai-pm` | 404 `PROJECT_NOT_FOUND` |
| `GET …/objects/not-a-ulid`、混合大小写 ULID、含 `I` 的 26 字符 | `ai-pm` | 400 `VALIDATION_FAILED` |
| `GET …/objects/<26 位合法但不存在>` | `ai-pm` | 404 `OBJECT_NOT_FOUND` |

### 5.6 示例（现状）

```json
// GET /v1/projc/projects
{ "projects": [ { "project_id": "proj-alpha" }, { "project_id": "proj-beta" } ] }

// GET /v1/projc/projects/proj-alpha/objects?limit=2
{ "project_id": "proj-alpha",
  "objects": [ { "id": "01JF0000000000000000000001", "type": "repository", "title": "仓库一",
                 "summary": "仓库一 摘要", "created_at": "2026-12-24T00:00:00.000Z",
                 "updated_at": "2026-12-24T00:00:00.000Z", "revision": "rkfs1-…" } ],
  "next_cursor": "…", "unreadable": [] }

// GET /v1/projc/projects/proj-alpha/objects/01JF0000000000000000000001
{ "project_id": "proj-alpha",
  "object": { "id": "01JF0000000000000000000001", "type": "repository", "project_id": "proj-alpha",
              "title": "仓库一", "summary": "仓库一 摘要", "created_at": "…", "updated_at": "…",
              "evidence_commit": null,
              "path": "projects/proj-alpha/objects/01jf0000000000000000000001.md",
              "revision": "rkfs1-…", "spec": { "repo_key": "congition" }, "body_markdown": "…" } }
```

## 6. 身份、权威性与权限

### 6.1 四层边界（P1-01）

| 层 | 作用 | 源码 / 判定 | ProjC 服务是否执行 |
|---|---|---|---|
| ① Service JWT | 调用方服务身份：HS256 验签、`exp`（unix 秒）、`aud` 精确匹配（字符串或单元素数组） | `auth.rs` L86-135 | 是（401 `AUTHENTICATION_FAILED`） |
| ② Service Allowlist | `sub` ∈ `allowed_callers` | `auth.rs` L160-164 | 是（403 `AUTHORIZATION_DENIED`） |
| ③ Tenant Scope | 请求携带 `tenant_id` 时须 ∈ `allowed_tenants`；**空名单 = 不校验** | `auth.rs` L171-179 | 是（可选，403）；不据此过滤任何列表 |
| ④ Product / Project Scope（业务授权） | Product membership、Product–Project 关联、结果裁剪 | 在 **AI-PM** 侧按 `IV-ACCESS-001` 修订 1 执行 | **否** |

- **现状声明：** ProjC 服务当前只提供①–③的服务级身份校验与协议定义的读取能力，**不独立承担、也未实现 AI-PM 的 Product 级或用户级授权**。消费端必须在读取结果进入业务上下文之前执行相应的 Product / Project 访问范围校验与过滤并写入 Context Manifest（R1-7）。不得因 AI-PM 已执行 Product 级授权而声称 ProjC 服务执行了该授权。
- 作用范围 = 单个 Project 目录；无 Product 级锚点概念；`project_id` 是选择器不是授权；跨 Project 聚合必须由 AI-PM 在调用前按 R1-1 判定。
- **权威性与所有权：** ProjC 服务拥有对象与修订；AI-PM 只持有引用与 Manifest。
- **委派语义：** 无。**审计：** 现状无独立审计通道（Q-8）。

## 7. 错误与拒绝行为

### 7.1 封装

只读面错误体：`{"error":{"code":"…","message":"…","retryable":false}}`；`READ_ERROR_RETRYABLE=false`（`read.rs` L35、L525-535）；认证错误体同形（`auth.rs` `AuthError::to_body` L55-61）。

### 7.2 错误码表（现状，全量）

| 错误码 | HTTP | 触发条件（源码） | 可重试 |
|---|---:|---|---:|
| `AUTHENTICATION_FAILED` | 401 | 缺 `Bearer `、令牌格式/`alg`/签名、缺 `sub`、`exp` 缺失或已到期、`aud` 不符（`auth.rs` L86-135、L156-158） | 否 |
| `AUTHORIZATION_DENIED` | 403 | ①`sub` 不在允许名单；②`tenant_id` 不在允许范围（非空名单时）（`auth.rs` L160-179） | 否 |
| `VALIDATION_FAILED` | 400 | 查询语法；路径解码；未知查询参数；`limit` 非法；非法 `project_id`；非法 `object_id`（非 26 位/非 Crockford/混合大小写）；非法或失效游标；非法列表输入（`read.rs` L88-150、L200-205、L268-278、L366-367） | 否 |
| `NOT_FOUND` | 404 | `/v1/projc/` 前缀下不匹配只读路由（`read.rs` L149） | 否 |
| `PROJECT_NOT_FOUND` | 404 | `project_id` 格式合法但 `projects/` 下不存在该目录（读取不创建目录；`read.rs` L371-377） | 否 |
| `OBJECT_NOT_FOUND` | 404 | Project 存在、`object_id` 合法但对象文件不存在（`read.rs` L283-289） | 否 |
| `PAYLOAD_TOO_LARGE` | 413 | 对象详情读取超过大小上限（`read.rs` L297-303）；传输层请求体超限（`server.rs`） | 否 |
| `METHOD_NOT_ALLOWED` | 405 | `/v1/projc/` 前缀下非 GET（`read.rs` L69-75） | 否 |
| `INTERNAL_ERROR` | 500 | 列目录失败、Project Workspace 打开失败、`objects/` 出现非 `.md` 条目、读取/解析失败、列表其它存储错误（`read.rs` L206-238、L304-317、L368-391） | 否 |

- `AUTHORIZATION_FAILED`（0.1.0 曾继承自 PC 0.1.0）不存在于源码，本版已更正为 `AUTHORIZATION_DENIED`（P0-01）。

### 7.3 只读面外的 404（X-5）

非 `/v1/projc/` 且不匹配其他路由的请求，由 `server.rs` 总路由返回 404 `{"error":{"code":"NOT_FOUND","message":"unknown route"}}`（**不含 `retryable`**，L269-272）。

## 8. 截止时间、重试与幂等性

- **超时：** 传输层读取请求设 10 秒超时（`server.rs` 请求读取段）；处理器执行与响应写出未定义服务端截止时间；调用方应设自身超时。
- **重试：** 读取幂等；仅传输层瞬时故障可重试，业务错误不重试。
- **缓存（P1-05）：** 不定义缓存协议，无 `ETag`/`If-None-Match`/`Cache-Control` 契约，不承诺跨请求一致性；每次调用读取当前 Workspace 状态（Project Workspace 缓存在进程内，仅复用句柄与游标密钥，不缓存响应）。

## 9. 顺序与状态机

- 无状态机、无会话、无租约。
- **现状排序（X-1）：** 项目列表按 `project_id` 字节序升序（`read.rs` L158）；对象列表按目录项名 UTF-8 字节序升序（`cognition-fs/src/list.rs` 排序段 L166-L167）。
- 不承诺快照一致性：两次分页之间并发的写入可增删条目；游标为键集游标（严格大于上一页最后条目名），不提供快照。

## 10. 版本与兼容性

同 [IVP-PC-SERVICE-001 0.1.1](IVP-PC-SERVICE-001-0.1.1.md) §10（`/v1` 前缀；破坏性变更需新版本或迁移；弃用窗口 TBD）。0.1.0 文本保留于 `IVP-PROJC-SERVICE-001.md`，不得作为实现依据。

## 11. 与其它协议的关系

| 协议 | 关系 |
|---|---|
| `IVP-AI-PM-PROJC-CUT-001` | 写侧 CUT 线路；本记录仅读侧 |
| `IVP-PC-SERVICE-001`（0.1.0 / 0.1.1） | 基线形状；本记录复用其通用条款并按 §5–§7 覆盖 |
| `IVP-KB-SERVICE-001`（0.1.0 / 0.1.1） | 同形只读线路 |

## 12. 守卫与不变量

1. GET-only（非 GET → 405，早于认证）。
2. 只读面不返回写入、批准、发布、CUT 或关系图能力。
3. 未知查询参数 400；`project_id` 大写/不安全 → 400，不静默规范化；读取永不创建 Project 目录。
4. `object_id` 必须满足 26 位 Crockford 大小写统一规则；路径不来自未校验输入。
5. **执行顺序以 §5.5 阶段表 S0–S7 为准**（不使用笼统「先认证、再 tenant、再路由」表述）。
6. 服务级校验不代表 Product/用户级授权；业务授权由 AI-PM 执行（§6）。

## 13. 未决问题与能力缺失

| 编号 | 问题 / 缺失 | 处置建议 | 阻塞批准？ |
|---|---|---|---:|
| Q-1 | 用户级委托/on-behalf-of（同 PC Q-1） | 另立协议修订 | 否 |
| Q-2 | **无检索/过滤**（无全文搜索、无按 `type`/关键词过滤）— 现状未实现 | 首期 list + detail；provider 补能力另立任务 | 否 |
| Q-3 | `revision` 与 Git commit 映射未定义（`revision` 不是 commit） | 提供方补充；调用方原样记录 | 否 |
| Q-4 | **无代码仓库文件读取端点**（R1-3 需要）— 现状未实现 | 归 DEV-决策-037 OD-3 归属裁决 | 否 |
| Q-5 | 游标进程内密封且绑定 `limit`（§5.4） | 调用方保持单进程、同 `limit` 页链；跨副本分页另立修订 | 否 |
| Q-6 | 排序键未冻结为长期承诺（现状字节序） | 提供方如需冻结另声明 | 否 |
| Q-7 | **关系图读取未实现**（"Relations are not part of this slice"） | 另立任务/协议增量；当前消费方必须视其为不可用 | 否 |
| Q-8 | 审计通道未定义 | 以 AI-PM Context Manifest 为准 | 否 |

**能力缺失清单（消费方必须视为不可用）：** 关系图/关系读取（Q-7）、代码文件读取（Q-4）、检索与过滤（Q-2）、跨 Project 聚合（无端点）、修订历史与 revision↔commit 映射（Q-3）、服务端用户级授权（§6）。

## 14. 状态与批准记录

| 日期 | 事件 | 说明 |
|---|---|---|
| 2026-12-31 | 起草（Draft 0.1.0） | 按 `congition` main `f2172a7` 实读登记；未评审、未批准；文本保留于 `IVP-PROJC-SERVICE-001.md` |
| 2027-01-01 | 修订（Draft 0.1.1，本文件） | 按 DEV-TASK-185 评审/审计结论修订 P0-01/05/06、P1-01…05 及 X-1…X-6；分支 `docs/dev-task-186-protocol-audit-0.1.1`；**未经独立复核、未经 Owner 批准，不构成批准或实现授权** |
