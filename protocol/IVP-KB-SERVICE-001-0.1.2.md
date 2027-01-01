# IVP-KB-SERVICE-001 — AI-PM ↔ KB 服务只读读取线路契约

- 状态：**已批准（Approved 0.1.2，2027-01-01 Owner 批准；[DEV-决策-038](../docs/开发/决策/DEV-决策-038-KB只读线路0.1.2批准与基线rustfmt暂缓-2027-01-01.md) D38-1）** — 在 Draft 0.1.1（原文保留于 [IVP-KB-SERVICE-001-0.1.1.md](IVP-KB-SERVICE-001-0.1.1.md)，**未改动**）基础上，按 Owner 2027-01-01 对 DEV-TASK-186 R-2 的裁定（选 A：协议勘误）**仅**修正 §5.4 边界表述（E-1）；E-1 规范正文经 DEV-REVIEW-170 定向复核 **APPROVE**，本批准记录只更新状态头、版本说明与 §14，不改 E-1 文本、不改变任何现有行为
- 版本：`0.1.2`（**Approved**；取代 0.1.1 作为当前有效文本，0.1.0 与 0.1.1 原文保留作对照）
- 创建/更新日期：`2026-12-31` 起草（0.1.0） / `2027-01-01` 修订（0.1.1） / `2027-01-01` 勘误（0.1.2）
- 修订依据：DEV-TASK-185 评审/审计结论 P0-01…P0-06、P1-01…P1-05（原文归档见 [DEV-REVIEW-169 独立评审报告](../result/DEV-TASK-185/DEV-REVIEW-169-独立评审报告-2027-01-01.md)）；逐项证据见 [PROTOCOL-AUDIT-EVIDENCE-0.1.1](../result/DEV-TASK-186/PROTOCOL-AUDIT-EVIDENCE-0.1.1.md)；**0.1.2 勘误依据**：Owner 2027-01-01 对 DEV-TASK-186 交付报告 §7.1 R-2 的裁定（选 A：协议勘误，不动实现）——见 [IMPLEMENTATION-REPORT-0.1.1](../result/DEV-TASK-186/IMPLEMENTATION-REPORT-0.1.1-2027-01-01.md)、[DEV-REVIEW-170](../docs/开发/评审/DEV-REVIEW-170-KB只读线路0.1.2勘误草案-定向复核-请求-2027-01-01.md)
- 任务：[DEV-TASK-186](../docs/开发/任务/DEV-TASK-186-认知只读线路协议0.1.1修订与审计证据.md)
- 提供方负责人：KB 服务 = `Idevance/congition`（`crates/kb-service`）
- 消费方负责人：AI-PM = `Idevance/ai-pm`（Goal-chat 上下文供给层 / Cognition Explorer BFF）；具体责任人 TBD
- 协议类型：API（HTTP/GET 只读请求/响应）
- 传输方式/绑定：HTTP/1.1（及以上），JSON（UTF-8）；无流式、无推送
- 参与程序：`Idevance/congition` 的 `kb-service`；`Idevance/ai-pm`（读取调用方）
- 规范机器可读模式：TBD
- 相关决策/需求/任务：[DEV-决策-037](../docs/开发/决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md)；`IV-ACCESS-001` 修订 1（R1-1 的 KB 范围为「Product 范围 ∪ 关联 Project 范围」）；[IVP-PC-SERVICE-001 0.1.1](IVP-PC-SERVICE-001-0.1.1.md)（基线形状，本记录复用其 §2、§3、§6–§12 通用条款并按本节覆盖）；`IVP-AI-PM-KB-CUT-001`（写侧）
- 来源基线（逐行实读）：`Idevance/congition` main `f2172a77c42bfe469c47617b61c996899475805c`：`crates/kb-service/src/read.rs`（588 行）、`auth.rs`（375 行）、`server.rs`、`frontmatter.rs`；`crates/cognition-fs/src/{glob.rs,walk.rs,cursor.rs,revision.rs}`；`Idevance/dev-ai-om` main `5bd335ee`

> **登记性质与更正声明。** 本记录是对**已存在于代码中的只读面**做协议登记与更正（协议注册表强制规则 1–4）。凡标注「现状」者为基线提交源码取证事实，并附源码位置；「TBD / Q-n」为未定案。
>
> 本版（0.1.1）更正：`AUTHORIZATION_DENIED` 统一（P0-01）、`document_id` 文法（P0-02）、`unreadable` 透传（P0-05）、执行顺序阶段表（P0-06）、授权责任声明（P1-01）、游标绑定（P1-02）、`revision` 语义（P1-03）、搜索/缓存边界（P1-04/P1-05）；并更正 X-1…X-6（§0.2）。0.1.0 中「`AUTHORIZATION_FAILED`」「`document_id` 为 `[A-Za-z0-9_-]` 类」「`unreadable` 恒为空」等表述作废。
>
> 本版（0.1.2）**仅**勘误 E-1：§5.4「`documents/` 不存在时直接返回空页，不校验游标」与实现不符（`cognition-fs::glob` 先解封游标再检查字面前缀存在性；带无效/不匹配游标返回 400 `VALIDATION_FAILED`）——见 §0.3；其余条款与 0.1.1 相同，未改变任何实现要求。0.1.1 中该「不校验游标」表述作废。

## 0. 本版修订摘要

### 0.1 P0 / P1 处置

| 编号 | 主题 | 本版处置 | 落点 |
|---|---|---|---|
| P0-01 | 授权失败错误码 | 统一为源码实际值 `AUTHORIZATION_DENIED`（403）；`AUTHENTICATION_FAILED`（401）分列；删除 `AUTHORIZATION_FAILED` | §5.5、§7 |
| P0-02 | `document_id` 格式约束 | 更正为源码文法：1..=128 ASCII 字节；首字节 ASCII 字母数字；其余 `[A-Za-z0-9._-]`（**允许 `.`**）；区分大小写精确匹配；front matter `id` 亦须满足同一文法 | §4.1、§5.1、§5.3、§7 |
| P0-05 | `unreadable` 恒为空 | 更正为透传 `cognition-fs` `GlobPage.unreadable`，**不承诺为空**；`scan_truncated` 为扫描截断标志（见 §5.2） | §5.2 |
| P0-06 | 执行顺序描述不准 | 阶段表 S0–S7 + 可达组合示例；撤回「先认证、再 tenant、再路由」笼统表述 | §5.5、§12 |
| P1-01 | 授权边界 | 新增 KB 责任声明：KB 服务只提供服务级身份验证与读取能力，**不独立承担 AI-PM Product 级用户授权** | §2、§6 |
| P1-02 | 分页与游标 | 游标绑定单 Workspace 实例、`glob` 模式与 `limit`；失效表现与边界写明 | §5.4 |
| P1-03 | Revision 语义 | `revision` 为不透明服务端数据修订标识（`rkfs1-…`），不得解释为 Git Commit SHA | §5.3 |
| P1-04 | 搜索能力 | 只有 list + detail；无全文检索；协议不预留搜索行为 | §1、§13 |
| P1-05 | 缓存 | 不定义缓存协议、不承诺一致性 | §8 |

### 0.2 审计中额外更正的次级登记误差（X 项）

| 编号 | 0.1.0 表述 | 源码事实 | 本版落点 |
|---|---|---|---|
| X-1 | 列表顺序「不承诺稳定排序」 | 现状为确定性顺序：glob 遍历产出的相对路径按 UTF-8 字节序（`cognition-fs/src/glob.rs` 匹配保序、`walk.rs`）；测试断言字节序 | §5.2、§9 |
| X-2 | 未说明列表扫描截断 | `scan_truncated = ceiling_reached \|\| depth_cap_reached`（单页扫描上限 20,000 条目；深度上限见 cognition-fs）；为 `true` 时截断范围外的文档「可能」存在，继续用 `next_cursor` 翻页 | §5.2 |
| X-3 | 未说明 front matter 解析要求 | `id`/`title` 为必填非空标量；`summary` 可选标量（默认空串）；`tags`/`keywords` 可选列表或空标量；未知键忽略；任一扫描到的文档解析失败 → 整次 list / 该次 detail 扫描返回 500（`read.rs` L326-384） | §5.2、§5.3 |
| X-4 | 未说明 `allowed_tenants` 为空 | 空名单 = 不校验 tenant（`auth.rs` L171-179） | §6 |
| X-5 | 未说明非只读前缀路由 404 形态 | 非 `/v1/kb/` 且非 `/health` 的请求由 `server.rs` 返回 404 `NOT_FOUND`（**含** `retryable:false`，`server.rs` L82-89）；与 PC/ProjC 总路由 404 体不同 | §7.3 |
| X-6 | 未说明重复 `id` 的可观测性 | 列表不对重复 `id` 去重（两篇都会列出）；详情按 `id` 全量扫描后，命中 0 → 404、1 → 200、≥2 → 500（`read.rs` L292-317） | §5.2 |

### 0.3 0.1.2 勘误（E-1）

| 编号 | 0.1.1 表述 | 实际行为（源码） | 本版落点 |
|---|---|---|---|
| E-1 | §5.4「`documents/` 不存在时直接返回空页，不校验游标」 | `cognition-fs::glob`（`crates/cognition-fs/src/glob.rs` `Workspace::glob`）**先解封 cursor**（无效或不匹配 → `FsError::InvalidCursor` → 400 `VALIDATION_FAILED`，`message` 前缀 `invalid cursor:`），**之后**才检查字面前缀 `documents/` 是否存在（不存在 → 空页，非错误）。因此 `documents/` 不存在时：未提供 `cursor` 或 `cursor` 合法（同 Workspace、同模式、同 `limit`）→ 200 空页；`cursor` 无效/不匹配 → 400 `VALIDATION_FAILED`。PC/ProjC 的 `list` 顺序相反（先验证前缀存在性再解封游标，缺目录时忽略游标），与各自协议一致 | §5.4、§5.2 |

## 1. 目的与边界

- **解决的问题：** AI-PM 以服务间通道只读 KB Document。
- **范围内（两个 GET 操作）：** Document 列举（分页）、Document 详情（含正文）。
- **范围外（明确的能力缺失或未定义，不得表述为已实现）：**
  - 写入/CUT（`IVP-AI-PM-KB-CUT-001`）；
  - **全文检索 / 搜索（现状未实现）**：`read.rs` 只有 list + get；本协议不预留搜索端点或搜索参数（Q-2）；
  - `INDEX.md` 导航读取（重建产物，不替代正文，不作为接口）；
  - **`created_at` / `updated_at` 时间字段（现状未定义）**：摘要与详情均不返回（Q-4）；
  - Product / Project 归属过滤（**无该维度**，Q-1）；
  - 用户级授权（在 AI-PM 侧，见 §6）。
- **领域对象负责人：** KB Document（front matter + Markdown 正文）与修订 = KB 服务；线路语义 = KB 服务提供方。
- **权威事实来源：** `Idevance/congition` 基线提交代码 + 本记录；KB V1 基线「唯一知识对象是 Document」。

## 2. 参与方与信任边界

同 [IVP-PC-SERVICE-001 0.1.1](IVP-PC-SERVICE-001-0.1.1.md) §2 的通用条款。KB 差异：

- **KB 是单仓单 Workspace。** 所有 Document 位于同一 KB 仓库（`documents/**/*.md`）；**没有 Product/Project 级锚点或归属字段**，`tenant_id` 仅是可选服务级范围校验参数，服务端不做任何 Product/Project 过滤（Q-1）。
- **KB 范围裁剪必须在 AI-PM 侧完成**（`IV-ACCESS-001` 修订 1 R1-1：Product 范围 ∪ 关联 Project 范围）。KB 服务现状不提供按 Product/Project 归属过滤的能力。
- **Document 身份是 front matter `id`，不是路径。** `{document_id}` 经安全标识符文法校验后，通过扫描解析 front matter 精确匹配；**从不拼接为文件路径**；重复 `id` 在详情读取时为 500（§5.2）。
- **KB 责任声明（P1-01，按评审建议写入）：** KB Service 当前提供服务级身份验证和协议定义的读取能力，不独立承担 AI-PM Product 级用户授权。消费端必须在读取结果进入业务上下文之前，执行相应的 Product / Project 访问范围校验与过滤。
- 授权责任在 AI-PM（R1-7）。

## 3. 交互生命周期

同 [IVP-PC-SERVICE-001 0.1.1](IVP-PC-SERVICE-001-0.1.1.md) §3（同步 GET、无状态、幂等、无副作用）。

## 4. 传输方式与端点

### 4.1 路由与参数（现状，GET-only）

| 操作 | 方法与路由 | 允许的查询参数（严格白名单） | 源码 |
|---|---|---|---|
| Document 列举 | `GET /v1/kb/documents` | `limit`、`cursor`、`tenant_id` | `read.rs` L121-134 |
| Document 详情 | `GET /v1/kb/documents/{document_id}` | `tenant_id` | `read.rs` L135-142 |

- 非 GET → 405 `METHOD_NOT_ALLOWED`（且早于认证；`read.rs` L78-84）；`/v1/kb/` 前缀下未知路由 → 404 `NOT_FOUND`（L143）；未知查询参数 → 400 `VALIDATION_FAILED`；`/v1/kb/` 之外仅 `/health`（200，无认证，不属于本协议）与总路由 404。
- **`document_id` 文法（P0-02，`read.rs` `is_safe_document_id` L389-400）：**
  - 长度 1..=128 **ASCII 字节**；
  - 首字节必须是 ASCII 字母或数字（`[A-Za-z0-9]`）——`-`、`_`、`.` 不能开头；
  - 其余字节为 ASCII 字母数字或 `.`、`_`、`-`（**`.` 允许出现在非首位**）；
  - 精确、**区分大小写**的 front matter `id` 匹配；
  - 违反文法 → 400 `VALIDATION_FAILED`，**发生在任何文件系统解析之前**（`read.rs` L237-243）；合法但不存在/大小写不同 → 404 `DOCUMENT_NOT_FOUND`。
- 路径段与查询参数共用百分号解码（`%XX`；`+` → 空格），非法转义/非 UTF-8 → 400（`read.rs` L479-505）。

### 4.2 传输层限制

- 请求体上限 64 KiB，超出 → 413 `PAYLOAD_TOO_LARGE`（`server.rs` L16-19、L59-68）；请求读取 10 秒超时（`server.rs` L19、L52-56）。
- 响应 `application/json; charset=utf-8`；单响应大小无协议上限（由数据规模决定）。

## 5. 线路契约

### 5.1 请求参数（现状）

| 参数 | 位置 | 类型 | 必填 | 约束 / 语义（源码） |
|---|---|---|---|---|
| `Authorization` | Header | string | 是 | `Bearer <Service JWT>`；HS256 验签、`exp`（unix 秒）、`aud` 精确匹配（字符串或单元素数组）；失败 401 `AUTHENTICATION_FAILED`（`auth.rs` L86-169） |
| `tenant_id` | Query | string | 否 | 出现时在路由判定前做允许范围校验；不在范围 → 403 `AUTHORIZATION_DENIED`（`read.rs` L106-114） |
| `limit` | Query | integer | 否 | 默认 50，1..=200；非法/越界 → 400 `VALIDATION_FAILED`（`read.rs` L454-467） |
| `cursor` | Query | string | 否 | 上一页 `next_cursor` 原文（编码后回传）；语义见 §5.4 |
| `document_id` | Path | string | 是 | 见 §4.1 文法；不拼接路径 |

查询语法约束（缺 `=`、空键、重复键、非法转义/非 UTF-8）→ 400，且发生在认证之前（`read.rs` L418-441）。

### 5.2 响应模式（现状）

**Document 列举 `200`**（`read.rs` L168-234）：

| 字段 | 类型 | 语义 |
|---|---|---|
| `documents` | array | 摘要：`id, title, summary, tags (string[]), keywords (string[]), path, revision`（无正文；无 `created_at`/`updated_at`） |
| `next_cursor` | string \| null | 下一页游标；无更多页为 `null` |
| `unreadable` | string[] | **透传** `cognition-fs` `GlobPage.unreadable`（`read.rs` L220-224），**不承诺为空**（P0-05）。来源：扫描中无法表示或分类的路径（非 UTF-8 名字、扫描期间消失的条目、不可检视的目录），由 `walk.rs` 记录，显式且有界 |
| `scan_truncated` | boolean | 单次扫描被截断标志：`ceiling_reached \|\| depth_cap_reached`（`cognition-fs/src/glob.rs` L140-145 返回体的 `scan_truncated` 字段）。为 `true` 时截断范围外可能仍有文档，调用方应继续按 `next_cursor` 翻页；为 `true` **不表示**本页结果错误 |

- 扫描范围 `documents/**/*.md`；根级 `INDEX.md`/`README.md`/`AGENTS.md` 不在模式内，不是 Document（测试验证）。
- `documents/` 目录不存在 → 空页 `200`（`documents: []`、`next_cursor: null`、`unreadable: []`、`scan_truncated: false`）。此空页结论以未提供 `cursor` 或 `cursor` 合法为前提；提供 `cursor` 时先按游标规则校验，无效/不匹配 → 400 `VALIDATION_FAILED`（见 §5.4，E-1）。
- 扫描页内任一文档读取失败或 front matter 解析失败（含 `id` 不合文法、缺 `title`、类型错）→ 整次列表 500 `INTERNAL_ERROR`（fail-closed，不跳过；`read.rs` L196-212）。
- `unreadable` 非空与 `scan_truncated=true` 的具体形态需靠 provider 数据/环境构造；本版仅登记其来源与语义（测试缺口见证据文档 G-04/G-05）。

**Document 详情 `200`**（`read.rs` L236-318）：

| 字段 | 类型 | 语义 |
|---|---|---|
| `document` | object | `id, title, summary, tags, keywords, path, revision, body_markdown` |

- 解析：对全部 `documents/**/*.md` 逐页 `glob`（每页 200）并逐文件解析，收集 `id == document_id` 的命中（`read.rs` L252-291）：命中 0 → 404 `DOCUMENT_NOT_FOUND`；命中 1 → 200；命中 ≥2 → 500 `INTERNAL_ERROR`（重复 `id`，不静默择一；L292-317）。
- 扫描途中任一文档读取/解析失败 → 该次详情请求 500 `INTERNAL_ERROR`（即使目标文档本身合法）。即**详情可用性依赖整个语料的 front matter 完整性**。
- 现状性能特征（非契约）：每次详情请求全量扫描语料；列表对重复 `id` 不去重（X-6）。
- front matter 解析规则（`read.rs` L326-384；`frontmatter.rs`）：`id`、`title` 必填非空标量（值经 trim）；`summary` 可选标量（缺省空串）；`tags`/`keywords` 可选字符串列表，或空标量视为空列表；标量用于列表字段则解析失败；未知键忽略（向前兼容）。

### 5.3 标识符、修订与时间戳

- `document_id`：§4.1 文法；front matter `id` 经 trim 后必须满足同一文法（`read.rs` L328-343）；精确区分大小写匹配。
- `path`：仓库内相对路径 `documents/…/<file>.md`，来自实际扫描命中，不由 `document_id` 推导。
- `revision`（P1-03）：cognition-fs 生成的**不透明服务端数据修订标识**（`rkfs1-…`），绑定路径/对象类型/内容哈希/代际计数/进程本地会话随机数与 HMAC（`cognition-fs/src/revision.rs` L1-L52、L63）。**不得解释为 Git Commit SHA**；与 Git 提交映射未定义（Q-3）；跨进程/重启不保证可比。
- **时间字段（现状缺失）**：KB Document 摘要与详情均**不返回** `created_at` / `updated_at`（Q-4）。需要内容时间时以 Git 历史为准；本协议不将其表述为已有能力。

### 5.4 分页与游标（P1-02）

- **形态：** `next_cursor` 为不透明字符串（游标密封器输出，可能含需 URL 编码字符）；调用方须编码后原样回传，不得构造或修改。
- **绑定范围（源码）：** KB 只打开并缓存一个 `cognition-fs` Workspace（进程生命周期，惰性打开；`read.rs` L147-166）。游标记封绑定①该 Workspace 实例的进程本地密钥与随机数、②`glob` 操作 + 模式 `documents/**/*.md`、③**生成时的 `limit`**（`cognition-fs/src/glob.rs` 的 `query_fingerprint` 含模式与 `limit`）。因此只有「同一进程 + 同一 KB Workspace + 同一路由 + 相同 `limit`」可回放。
- **失效表现：** 篡改、跨进程/重启/多副本、或更换 `limit` → `FsError::InvalidCursor` → 400 `VALIDATION_FAILED`（`read.rs` L180-182）；`limit`/模式等列表输入非法 → `InvalidInput` → 400 `VALIDATION_FAILED`（L183-189）。
- **边界（0.1.2 勘误 E-1）：** `documents/` 不存在（或不是目录）时：未提供 `cursor` → 直接返回 200 空页（空页分支见 §5.2）；提供 `cursor` → **先校验游标**（`cognition-fs::glob` 先解封游标、后检查字面前缀存在性）：无效/不匹配（篡改、跨 Workspace/进程、更换 `limit`）→ 400 `VALIDATION_FAILED`（`message` 前缀 `invalid cursor:`），不落入空页；合法游标 → 200 空页。与 PC/ProjC 的 `list` 不同（`list` 先验证前缀存在性再解封游标，缺目录时忽略游标）。`scan_truncated=true` 不代表可结束，仍按 `next_cursor` 继续直到 `null`。
- **不承诺：** 跨副本/持久化分页、全局分页、total 计数；`limit` 在页链中必须保持不变。

### 5.5 执行顺序与错误优先级（P0-06）

**入口分派（`server.rs` L72-75）：** 路径以 `/v1/kb/` 开头 → 本只读面；否则 `GET /health` 200，其余 404（`server.rs` L82-89）。

| 阶段 | 动作 | 失败结果（源码） |
|---|---|---|
| S0 | 前缀判定 `/v1/kb/` | 否则交服务总路由（`read.rs` L75-77） |
| S1 | 方法判定 GET | 非 GET → **405 `METHOD_NOT_ALLOWED`**（早于认证；L78-84） |
| S2 | 查询语法解析 | 400 `VALIDATION_FAILED`（早于认证；L97-100） |
| S3 | JWT 校验；`sub` 允许名单 | 401 `AUTHENTICATION_FAILED`；403 `AUTHORIZATION_DENIED`（L101-104；`auth.rs` L150-169） |
| S4 | `tenant_id` 存在则校验范围 | 403 `AUTHORIZATION_DENIED`（L106-114） |
| S5 | 路径百分号解码 | 400 `VALIDATION_FAILED`（L116-119） |
| S6 | 路由匹配 → 查询白名单 → `limit` 解析 | 未知路由 404 `NOT_FOUND`；未知参数/非法 `limit` 400 `VALIDATION_FAILED`（L120-144） |
| S7 | 处理器：`document_id` 文法校验（详情，400）→ 惰性打开 Workspace（500）→ glob/读取/解析（400 游标；500 其它）→ 命中 0/1/多（404 / 200 / 500） | 见 §7.2（L237-317） |

**典型可达组合（已由测试验证，见证据文档 §6）：**

| 请求 | 凭证 | 结果 |
|---|---|---|
| `POST /v1/kb/documents` | 无 | 405 `METHOD_NOT_ALLOWED` |
| `GET /v1/kb/documents?broken` | 无 | 400 `VALIDATION_FAILED`（S2） |
| `GET /v1/kb/documents?tenant_id=tenant-other` | 无 / `ai-pm` | 401 / 403 `AUTHORIZATION_DENIED` |
| `GET /v1/kb/documents?tenant_id=tenant-alpha` | `ai-pm` | 200 |
| `GET /v1/kb/documents?foo=1` | 无 / `ai-pm` | 401 / 400（白名单在认证之后） |
| `GET /v1/kb/documents/kbdoc-order-aggregation?limit=1` | `ai-pm` | 400 `VALIDATION_FAILED`（详情不接受 `limit`） |
| `GET /v1/kb/nope` | 无 / 非名单 / `ai-pm` | 401 / 403 / 404 |
| `GET /v1/kb/documents/.leading`、`_leading` | `ai-pm` | 400 `VALIDATION_FAILED`（首字符须字母数字） |
| `GET /v1/kb/documents/a.b_c`（合法文法不存在） | `ai-pm` | 404 `DOCUMENT_NOT_FOUND` |
| `GET /v1/kb/documents/KBDOC-ORDER-AGGREGATION` | `ai-pm` | 404 `DOCUMENT_NOT_FOUND`（区分大小写） |
| `GET /v1/kb/documents/<128 个 a>` / `<129 个 a>` | `ai-pm` | 404 / 400（长度边界） |

### 5.6 示例（现状）

```json
// GET /v1/kb/documents?limit=2&tenant_id=tenant-alpha
{ "documents": [ { "id": "kbdoc-architecture", "title": "架构总览", "summary": "架构主题入口文档。",
                   "tags": ["架构"], "keywords": [], "path": "documents/architecture/index.md",
                   "revision": "rkfs1-…" } ],
  "next_cursor": "…", "unreadable": [], "scan_truncated": false }

// GET /v1/kb/documents/kbdoc-order-aggregation
{ "document": { "id": "kbdoc-order-aggregation", "title": "订单工单聚合设计说明",
                "summary": "聚合视图的目标、数据边界与 SLA 约束。", "tags": ["架构", "工单", "SLA"],
                "keywords": ["聚合", "工单"], "path": "documents/order-aggregation.md",
                "revision": "rkfs1-…", "body_markdown": "# 订单工单聚合设计说明\n\n正文：…\n" } }
```

## 6. 身份、权威性与权限

### 6.1 四层边界（P1-01）

| 层 | 作用 | 源码 / 判定 | KB 服务是否执行 |
|---|---|---|---|
| ① Service JWT | 调用方服务身份：HS256 验签、`exp`（unix 秒）、`aud` 精确匹配（字符串或单元素数组） | `auth.rs` L86-135 | 是（401 `AUTHENTICATION_FAILED`） |
| ② Service Allowlist | `sub` ∈ `allowed_callers` | `auth.rs` L160-164 | 是（403 `AUTHORIZATION_DENIED`） |
| ③ Tenant Scope | 请求携带 `tenant_id` 时须 ∈ `allowed_tenants`；**空名单 = 不校验** | `auth.rs` L171-179 | 是（可选，403）；不据此过滤任何结果 |
| ④ Product / Project Scope（业务授权） | Product membership、Product–Project 关联、结果裁剪 | 在 **AI-PM** 侧按 `IV-ACCESS-001` 修订 1 执行 | **否** |

- **KB 责任声明（原文写入协议）：** KB Service 当前提供服务级身份验证和协议定义的读取能力，不独立承担 AI-PM Product 级用户授权。消费端必须在读取结果进入业务上下文之前，执行相应的 Product / Project 访问范围校验与过滤。
- KB 服务无 Product/Project 维度：服务端无法按 Product–Project 关联过滤；AI-PM 必须自行按 R1-1 裁剪结果集并写入 Context Manifest（R1-7）。不得因 AI-PM 已执行 Product 级授权而声称 KB 服务执行了该授权。
- 跨 tenant 一律拒绝仅指：请求带有不在允许范围内的 `tenant_id` → 403（`auth.rs` L171-179）；KB 数据本身不按 tenant 分区。
- **委派语义：** 无。**审计：** 现状无独立审计通道（Q-8）。

## 7. 错误与拒绝行为

### 7.1 封装

只读面错误体：`{"error":{"code":"…","message":"…","retryable":false}}`（`read.rs` L524-534；认证错误 `auth.rs` L55-61）；`READ_ERROR_RETRYABLE=false`（L29）。

### 7.2 错误码表（现状，全量）

| 错误码 | HTTP | 触发条件（源码） | 可重试 |
|---|---:|---|---:|
| `AUTHENTICATION_FAILED` | 401 | 缺 `Bearer `、令牌格式/`alg`/签名、缺 `sub`、`exp` 缺失或已到期、`aud` 不符（`auth.rs` L86-135、L156-158） | 否 |
| `AUTHORIZATION_DENIED` | 403 | ①`sub` 不在允许名单；②`tenant_id` 不在允许范围（非空名单时）（`auth.rs` L160-179） | 否 |
| `VALIDATION_FAILED` | 400 | 查询语法；路径解码；未知查询参数；`limit` 非法；`document_id` 文法不符；非法/失效游标；列表输入非法（`read.rs` L97-144、L180-189、L237-243） | 否 |
| `NOT_FOUND` | 404 | `/v1/kb/` 前缀下不匹配只读路由（`read.rs` L143） | 否 |
| `DOCUMENT_NOT_FOUND` | 404 | `document_id` 文法合法但语料中无精确匹配的 front matter `id`（`read.rs` L292-297） | 否 |
| `PAYLOAD_TOO_LARGE` | 413 | 传输层请求体超过 64 KiB（`server.rs` L59-68）。（注意：文档文件读取失败/过大在本服务统一映射为 500，不出现对象级 413） | 否 |
| `METHOD_NOT_ALLOWED` | 405 | `/v1/kb/` 前缀下非 GET（`read.rs` L78-84） | 否 |
| `INTERNAL_ERROR` | 500 | Workspace 打开失败；glob 失败（非游标/输入类）；文档读取失败；front matter 解析失败；重复 `id`（`read.rs` L153-165、L190-212、L262-281、L312-317） | 否 |

- `AUTHORIZATION_FAILED`（0.1.0 曾继承自 PC 0.1.0）不存在于源码，本版已更正为 `AUTHORIZATION_DENIED`（P0-01）。

### 7.3 只读面外的 404（X-5）

非 `/v1/kb/` 且非 `GET /health` 的请求，由 `server.rs` 返回 `404 {"error":{"code":"NOT_FOUND","message":"unknown route","retryable":false}}`（**含** `retryable:false`；L85-88）——与 PC/ProjC 的总路由 404 体（不含 `retryable`）不同。

## 8. 截止时间、重试与幂等性

- **超时：** 传输层请求读取 10 秒超时（`server.rs` L19、L52-56）；处理器执行（详情全量扫描）与响应写出未定义服务端截止时间；调用方应设自身超时。
- **重试：** 读取幂等；仅传输层瞬时故障可重试，业务错误不重试。
- **缓存（P1-05）：** 不定义缓存协议，无 `ETag`/`If-None-Match`/`Cache-Control` 契约，不承诺跨请求一致性。KB Workspace 句柄在进程内缓存（含游标密钥），不缓存响应内容。

## 9. 顺序与状态机

- 无状态机、无会话、无租约。
- **现状排序（X-1）：** `documents/**/*.md` 的匹配路径按 UTF-8 字节序升序（`cognition-fs/src/glob.rs` / `walk.rs`；测试断言 `documents/architecture/index.md` → `documents/architecture/retrieval.md` → `documents/order-aggregation.md`）。
- 不承诺快照一致性：每次列表是独立扫描；游标为键集游标（从上一页最后命中的路径之后继续），不是快照；新写入/删除会影响后续页。

## 10. 版本与兼容性

同 [IVP-PC-SERVICE-001 0.1.1](IVP-PC-SERVICE-001-0.1.1.md) §10（`/v1` 前缀；破坏性变更需新版本或迁移；弃用窗口 TBD）。0.1.0 文本保留于 `IVP-KB-SERVICE-001.md`、0.1.1 文本保留于 `IVP-KB-SERVICE-001-0.1.1.md`，均不得作为实现依据；本 0.1.2 为 0.1.1 之上仅 E-1 的勘误，已由 Owner 批准（Approved 0.1.2，DEV-决策-038 D38-1）。

## 11. 与其它协议的关系

| 协议 | 关系 |
|---|---|
| `IVP-AI-PM-KB-CUT-001` | 写侧 CUT 线路；本记录仅读侧 |
| `IVP-PC-SERVICE-001`（0.1.0 / 0.1.1） | 基线形状；本记录复用通用条款并按 §4–§7 覆盖 |
| `IVP-PROJC-SERVICE-001`（0.1.0 / 0.1.1） | 同形只读线路 |

## 12. 守卫与不变量

1. GET-only（非 GET → 405，早于认证）。
2. 只读面不返回写入/批准/发布/CUT 能力。
3. 未知查询参数 400；`document_id` 不拼接为路径；文法不符在任何文件系统解析之前 400。
4. 重复 `id` 视为数据错误（详情 500），不静默择一；扫描页内非法文档 → 500，不跳过。
5. **执行顺序以 §5.5 阶段表 S0–S7 为准**（不使用笼统「先认证、再 tenant、再路由」表述）。
6. 服务级校验不代表 Product/用户级授权；业务授权由 AI-PM 执行（§6）。

## 13. 未决问题与能力缺失

| 编号 | 问题 / 缺失 | 处置建议 | 阻塞批准？ |
|---|---|---|---:|
| Q-1 | **KB 无 Product/Project 归属维度**，无法在 provider 侧按 R1-1 裁剪 — 现状缺失 | 首期由 AI-PM 侧按 manifest 归属过滤；provider 是否补归属字段另立任务 | 否（须记录结论） |
| Q-2 | **无检索/搜索端点** — 现状未实现 | 首期 list + detail 组合；search 另立任务；协议不预留 | 否 |
| Q-3 | `revision` 与 Git commit 映射未定义（`revision` 不是 commit） | 提供方补充；调用方原样记录 | 否 |
| Q-4 | **无 `created_at`/`updated_at` 字段** — 现状未定义 | 内容时间以 Git 历史为准；或 provider 补充字段 | 否 |
| Q-5 | 游标进程内密封且绑定 `limit`（§5.4） | 调用方保持单进程、同 `limit` 页链；跨副本分页另立修订 | 否 |
| Q-6 | 排序键未冻结为长期承诺（现状字节序） | 提供方如需冻结另声明 | 否 |
| Q-7 | 用户级委托（同 PC Q-1） | 另立协议修订 | 否 |
| Q-8 | 审计通道未定义 | 以 AI-PM Context Manifest 为准 | 否 |

**能力缺失清单（消费方必须视为不可用）：** 检索/搜索（Q-2）、Product/Project 归属与过滤（Q-1）、时间字段（Q-4）、revision↔commit 映射（Q-3）、服务端用户级授权（§6）。

## 14. 状态与批准记录

| 日期 | 事件 | 说明 |
|---|---|---|
| 2026-12-31 | 起草（Draft 0.1.0） | 按 `congition` main `f2172a7` 实读登记；未评审、未批准；文本保留于 `IVP-KB-SERVICE-001.md` |
| 2027-01-01 | 修订（Draft 0.1.1，保留于 `IVP-KB-SERVICE-001-0.1.1.md`） | 按 DEV-TASK-185 评审/审计结论修订 P0-01/02/05/06、P1-01…05 及 X-1…X-6；分支 `docs/dev-task-186-protocol-audit-0.1.1`；**未经独立复核、未经 Owner 批准，不构成批准或实现授权** |
| 2027-01-01 | 勘误（Draft 0.1.2，本文件） | 按 Owner 2027-01-01 对 DEV-TASK-186 R-2 的裁定（选 A：协议勘误）仅修正 §5.4 边界与 §5.2 注记（E-1）；不改实现、不改 0.1.1 原文；**未经独立复核、未经 Owner 批准，不构成批准或实现授权** |
| 2027-01-01 | **Owner 批准（Approved 0.1.2）** | 按 Owner 2027-01-01 最终裁定（[DEV-决策-038](../docs/开发/决策/DEV-决策-038-KB只读线路0.1.2批准与基线rustfmt暂缓-2027-01-01.md) D38-1）：依据 DEV-REVIEW-170 定向复核 APPROVE，由 Draft 批准为 **Approved 0.1.2**；仅更新状态头、版本说明与本记录，E-1 正文未改；0.1.1 与 0.1.0 原文保留 |
