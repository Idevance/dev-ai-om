# 认知只读线路协议 0.1.1 — 审计证据与 P0/P1 处置

- 任务：[DEV-TASK-186](../docs/开发/任务/DEV-TASK-186-认知只读线路协议0.1.1修订与审计证据.md)
- 日期：2027-01-01
- 输入：DEV-TASK-185 评审/审计结论（[原文归档](../result/DEV-TASK-185/DEV-REVIEW-169-独立评审报告-2027-01-01.md)）
- 审计基线（固定不变）：`Idevance/dev-ai-om` main **`5bd335ee`**；`Idevance/congition` **`f2172a77c42bfe469c47617b61c996899475805c`**（下称"源码基线"）
- 修订分支：`docs/dev-task-186-protocol-audit-0.1.1`（自 `5bd335ee` 切出；**未修改 main，未合并，未推送合并**）
- 交付协议（Draft 0.1.1，均保留 0.1.0 原文不动）：
  - [IVP-PC-SERVICE-001-0.1.1.md](../protocol/IVP-PC-SERVICE-001-0.1.1.md)
  - [IVP-PROJC-SERVICE-001-0.1.1.md](../protocol/IVP-PROJC-SERVICE-001-0.1.1.md)
  - [IVP-KB-SERVICE-001-0.1.1.md](../protocol/IVP-KB-SERVICE-001-0.1.1.md)
- 探针测试源码（未写入 congition 仓库）：[probe-tests/](probe-tests/)

> **判定口径。** P0 的 **PASS** = 0.1.1 已按源码基线更正，且具备①确切源码位置（文件 + 行号）与②可复现测试证据（congition 既有测试，或本交付随附并在源码基线工作树上运行通过的探针测试）。测试证据不完整者在「测试证据」列显式标注缺口 `G-xx`（§5），不掩盖。
>
> **声明。** 本文件与三份 0.1.1 均不构成协议批准、实现授权或 Owner 验收；批准权归 Owner。

## 1. P0 逐项判定（PASS / FAIL）

| 编号 | 判定 | 修订内容（0.1.0 → 0.1.1） | 源码位置（`congition@f2172a77`） | 测试证据 |
|---|---|---|---|---|
| **P0-01** | **PASS** | 三份协议所有授权失败码由 `AUTHORIZATION_FAILED` 更正为 `AUTHORIZATION_DENIED`（403）；示例同步更正；401/403 触发条件分列 | PC `crates/pc-service/src/error.rs` L37（`AuthorizationDenied → "AUTHORIZATION_DENIED"`）、L58（403）；PC `read.rs` L157-160、L170-174、L341-345；ProjC `auth.rs` L47-53、L160-176；KB `auth.rs` L47-53、L160-177 | 已有集成测试：PC `platform_anchor_requires_matching_tenant`（断言 403 + `AUTHORIZATION_DENIED`）；ProjC `health_is_unauthenticated_and_surface_is_fail_closed`；KB `health_is_unauthenticated_and_surface_is_fail_closed`；单元测试 `auth::tests::inbound_gate_is_fail_closed`（三服务）均通过 |
| **P0-02** | **PASS** | KB `document_id` 文法更正为：1..=128 ASCII 字节；首字节 `[A-Za-z0-9]`；其余 `[A-Za-z0-9._-]`；区分大小写精确匹配；front matter `id` 同文法；400 发生在任何文件系统解析之前 | KB `read.rs` `is_safe_document_id` L389-400；L237-243（路径参数校验）；L328-343（front matter `id` 校验） | 已有单元测试 `read::tests::document_id_grammar_is_strict`；已有集成测试 `document_detail_reads_authoritative_body_and_refusals_are_explicit`（`-leading`、`bad%20id`、`..%2F`、`%E6%96%87%E6%A1%A3` → 400；大写 id → 404）；探针 `probe_kb_document_id_grammar_and_cursor_binding`（`.leading`/`_leading` → 400；`a.b_c` → 404；128 → 404；129 → 400）通过 |
| **P0-03** | **PASS** | PC 错误表补入 `ANCHOR_NOT_FOUND`（404）：`anchor_id` 格式合法但不在服务配置的锚点注册表；并写明其在执行顺序中的位置（S7，位于认证/tenant/路由之后） | PC `read.rs` L330-333（`registry.get(...).ok_or_else(404 ANCHOR_NOT_FOUND)`）；L328-329（格式错先得 400） | 已有集成测试 `unknown_anchor_and_unknown_query_are_rejected`（404 + `ANCHOR_NOT_FOUND`）；探针 `probe_pc_ids_anchor_and_cursor_binding`（无 token → 401；`ai-pm` → 404；非法格式 `project:x` → 400；platform 锚点缺 tenant → 403）通过 |
| **P0-04** | **PASS**（仓库内既有测试缺口 G-01，由探针补齐） | PC 锚点列举更正为**不接受任何查询参数（含 `tenant_id`）**；并写明：带越权 `tenant_id` 先得 403（S4），带在范围内 `tenant_id` 在 S6 得 400 未知参数；锚点列举不按 tenant 过滤 | PC `read.rs` L95-100（`query_only_allowed(&query, &[])`，空白名单）；L79-87（tenant 先校验）；L129-147（`list_anchors` 不使用 tenant） | 探针 `probe_pc_stage_order`（`anchors?tenant_id=tenant-alpha` → 400；`anchors?tenant_id=tenant-other` → 403；`anchors?foo=1` 无凭证 → 401 / 有凭证 → 400）与 `probe_pc_ids_anchor_and_cursor_binding` 通过。**G-01：** congition 仓库内无任何测试断言锚点列举拒绝查询参数 |
| **P0-05** | **PASS**（测试证据缺口 G-04） | PC / ProjC / KB 的 `unreadable` 均更正为**透传**上游页对象的 `unreadable`，**不承诺为空**；写明来源（非 UTF-8 名、消失条目、扫描期不可检视目录）与空页分支才合成 `[]` | PC `read.rs` L218-222（透传）、L164-176（空页 `[]`）；ProjC `read.rs` L244-248（透传）、L186-199（空页 `[]`）；KB `read.rs` L220-224（透传）；`cognition-fs/src/list.rs` L146-L208；`cognition-fs/src/glob.rs` `GlobPage.unreadable` 字段文档 | 已有测试仅在常规语料断言 `unreadable: []`（ProjC `object_list_is_sorted_paginated_and_scoped_to_the_project` L257；KB `documents_are_discovered_sorted_paginated_and_exclude_root_navigation` L250）；探针 `probe_projc_ids_and_cursor_scope` / `probe_kb_document_id_grammar_and_cursor_binding` 断言字段为数组。**G-04：非空 `unreadable` 透传无自动化测试**（需非 UTF-8 文件名 / 不可读目录 / 竞态，测试环境未能稳定构造） |
| **P0-06** | **PASS**（仓库内既有测试缺口 G-02/G-03/G-08，由探针补齐） | 三份协议新增阶段表 S0–S7 与可达组合表，如实登记：方法检查（405）与查询语法解析（400）在认证之前；认证（401）/允许名单（403）在 tenant 校验（403）之前；tenant 在路由匹配（404）与白名单（400）之前；锚点/Project/对象级校验在路由之后；撤回「先认证、再 tenant、再路由」的笼统安全承诺式表述 | PC `read.rs` L48-57、L70-87、L89-126、L156-159、L323-350；ProjC `read.rs` L66-75、L88-110、L112-150、L362-395；KB `read.rs` L75-84、L97-119、L120-144、L237-317；三服务 `auth.rs` `authenticate`/`check_tenant` | 探针 `probe_pc_stage_order`、`probe_projc_stage_order`、`probe_kb_stage_order` 共 50+ 断言全部通过（405→认证前、400 语法→认证前、401→tenant 前、401→路由前、403 名单→404 前、403 tenant→400 参数前、404 路由→认证后、锚点/对象/游标校验顺序）。**G-02/G-03/G-08：** 仓库内既有测试不覆盖上述交叉顺序 |

**汇总：P0-01…P0-06 判定均为 PASS。** 其中 P0-04、P0-06 的「仓库内既有测试」缺口已由随附探针测试给出运行结果；P0-05 的非空 `unreadable` 透传仍为**未闭合的测试缺口 G-04**（协议修订本身有源码与文档证据）。若审批要求"provider 仓库内永久测试先行"，P0-05 严格口径下应视为**待补测试（未闭合）**，请 Owner/评审方按需裁定。

## 2. P1 逐项处置

| 编号 | 处置 | 落点（三份 0.1.1） | 明确接受的限制 / 说明 |
|---|---|---|---|
| P1-01 | **已修订**：在 PC、ProjC、KB 三份协议中均新增「四层边界」表（① Service JWT、② Service Allowlist、③ Tenant Scope、④ Product/Project Scope 由 AI-PM 执行）；KB 写入评审建议的责任声明原文；PC/ProjC 同样声明「不独立承担、未实现 Product 级或用户级授权」 | 各 §2、§6.1、§12 | 现状 `allowed_tenants` 为空 = 不校验 tenant（X-4）；三服务均不按 tenant 过滤结果；首期用户级授权只在 AI-PM 侧成立（R1-7） |
| P1-02 | **已修订**：明确游标有效范围、绑定对象、跨实例行为、失效错误（`FsError::InvalidCursor` → 400 `VALIDATION_FAILED`，`invalid cursor:`）、绑定 `limit`、空目录分支不校验游标；不引入全局分页 | 各 §5.4 | 首期不提供跨副本/持久化分页与 total；`limit` 必须在页链中保持不变（Q-5） |
| P1-03 | **已修订**：三份协议 §5.3 均写明 `revision` 为 cognition-fs 不透明服务端数据修订标识（`rkfs1-…`，进程本地），**除非协议明确保证，不得解释为 Git Commit SHA**；`evidence_commit` 为独立可选字段且未校验 | 各 §5.3 | `revision` ↔ Git 提交映射仍为 Q-3；调用方只原样存储/回显 |
| P1-04 | **已修订**：三份协议 §1/§13 明确现状仅 list + detail，无全文检索、无过滤；**不预留**未实现搜索行为作为现有能力 | 各 §1、§13 | Q-2 保留为「provider 补能力另立任务」 |
| P1-05 | **已修订**：三份协议 §8 明确本版不定义缓存协议、无 ETag/If-None-Match/Cache-Control 契约、不承诺缓存一致性 | 各 §8 | 等真实使用出现性能问题再另立设计 |

## 3. 审计证据（按评审要求的八项范围）

### 3.1 API 路由

| 服务 | 方法与路径 | 允许查询参数 | 路由/参数校验位置 |
|---|---|---|---|
| PC | `GET /v1/pc/anchors` | 无（空白名单） | `read.rs` L95-100 |
| PC | `GET /v1/pc/anchors/{anchor_id}/objects` | `limit`,`cursor`,`tenant_id` | L101-116 |
| PC | `GET /v1/pc/anchors/{anchor_id}/objects/{object_id}` | `tenant_id` | L117-124 |
| ProjC | `GET /v1/projc/projects` | `tenant_id` | `read.rs` L113-118 |
| ProjC | `GET /v1/projc/projects/{project_id}/objects` | `limit`,`cursor`,`tenant_id` | L119-137 |
| ProjC | `GET /v1/projc/projects/{project_id}/objects/{object_id}` | `tenant_id` | L138-148 |
| KB | `GET /v1/kb/documents` | `limit`,`cursor`,`tenant_id` | `read.rs` L121-134 |
| KB | `GET /v1/kb/documents/{document_id}` | `tenant_id` | L135-142 |

- 三服务只读面前缀分别为 `/v1/pc/`、`/v1/projc/`、`/v1/kb/`；非该前缀交服务总路由（`/health` 等）。非 GET → 405（在认证前）。`/v1/{pc,projc}/` 未知路由由只读面返回 404 `NOT_FOUND`；非前缀未知路由由总路由返回 404（PC/ProjC 体不含 `retryable`：PC `server.rs` L235-238、ProjC `server.rs` L269-272；KB 体含 `retryable:false`：`server.rs` L82-89）。
- 参数角色规则：`anchor_id` `product:<id>`/`platform:<tenant>`（PC `anchor.rs` L31-55）；`object_id` PC `[A-Za-z0-9_-]{1,128}`（`read.rs` L366-372）；`project_id` `[a-z0-9._-]{1,128}` + `cognition-fs` `ProjectId` 规则（`topo/layout.rs` L49-70）；`document_id` KB 文法（`read.rs` L389-400）；`limit` 默认 50 上限 200（三服务各自 `query_limit`）。

### 3.2 身份验证

| 项 | 事实（三服务 `auth.rs` 同构） | 位置 |
|---|---|---|
| 令牌形式 | `Authorization: Bearer <Service JWT>`，必须带 `Bearer ` 前缀 | PC L150-154；ProjC/KB L156-158 |
| 算法 | 仅 `HS256`（`header.alg` 精确等于 `"HS256"`）；共享密钥环境变量，长度 <32 拒绝启动（PC `build_verifier` L182-204；ProjC/KB `build_verifier`） | PC L77-82 |
| 签名 | HMAC-SHA256（手写实现），常量时间比较 | L86-94 |
| `sub` | 必须为非空字符串（JSON 字符串）；随后与允许名单比对 | L95-99；L156-161 |
| `aud` | 字符串或**单元素**数组；必须与配置受众逐字节相等，否则 401 | L100-107、L122-127 |
| 过期 | `exp` 必须为整数（unix 秒）；`exp_ms = exp * 1000`；`now_ms >= exp_ms` → 401 | L108-121 |
| 未检查项 | 无 `nbf`/`iat`/`jti` 校验；无令牌撤销列表；无用户级声明 | — |

### 3.3 授权

- **Layer ①** Service JWT（401 `AUTHENTICATION_FAILED`）。
- **Layer ②** Service Allowlist：`sub ∈ allowed_callers`，否则 403 `AUTHORIZATION_DENIED`（PC L156-161；ProjC/KB L160-164）。
- **Layer ③** Tenant Scope：仅当请求带 `tenant_id`；`allowed_tenants` 非空时要求成员，空名单跳过不校验（PC L168-177；ProjC/KB L171-179）。不按 tenant 过滤任何列表结果。
- **PC 平台锚点附加约束**：`platform:<tenant>` 要求请求 `tenant_id` 与该锚点后缀相等并再过 `check_tenant`，否则 403（`read.rs` L334-348）。
- **Layer ④** Product / Project Scope：三服务均**未实现**；由 AI-PM 按 `IV-ACCESS-001` 修订 1 执行（R1-1、R1-7）。`project_id` / `anchor_id` / `document_id` 均为选择器，不是授权。
- **结论**：不得声称任一 provider 已执行 Product 级授权；KB 协议已写明责任声明原文。

### 3.4 错误处理

| 错误码 | HTTP | PC | ProjC | KB | 主要触发（详见各 0.1.1 §7.2） |
|---|---:|---|---|---|---|
| `AUTHENTICATION_FAILED` | 401 | ✓ | ✓ | ✓ | 缺令牌/格式/算法/签名/`exp`/`aud` |
| `AUTHORIZATION_DENIED` | 403 | ✓ | ✓ | ✓ | 不在允许名单；tenant 越界；PC 平台锚点 tenant 不匹配 |
| `VALIDATION_FAILED` | 400 | ✓ | ✓ | ✓ | 查询语法、路径解码、未知参数、`limit`、标识符、游标、路径非法 |
| `NOT_FOUND` | 404 | ✓ | ✓ | ✓ | `/v1/{svc}/` 前缀下未知路由 |
| `ANCHOR_NOT_FOUND` | 404 | ✓ | — | — | 锚点未配置（PC `read.rs` L330-333） |
| `PROJECT_NOT_FOUND` | 404 | — | ✓ | — | Project 目录不存在（ProjC L371-377） |
| `OBJECT_NOT_FOUND` | 404 | ✓ | ✓ | — | 对象不存在 |
| `DOCUMENT_NOT_FOUND` | 404 | — | — | ✓ | front matter `id` 无精确匹配 |
| `PAYLOAD_TOO_LARGE` | 413 | ✓ | ✓ | ✓ | PC/ProjC 对象读取超限；KB 传输层请求体 >64 KiB |
| `METHOD_NOT_ALLOWED` | 405 | ✓ | ✓ | ✓ | 前缀下非 GET |
| `INTERNAL_ERROR` | 500 | ✓ | ✓ | ✓ | 读取/解析失败、非 `.md` 条目（PC/ProjC）、重复 `id`（KB）、工作区打开失败等 |

- 只读面所有错误 `retryable:false`；错误封装 `{"error":{"code","message","retryable"}}`。
- 各服务错误代理：PC `read.rs` `error()` L480-490 + `error.rs` `to_body`；ProjC `read.rs` L521-535 + `auth.rs` `AuthError`；KB `read.rs` L520-534 + `auth.rs` `AuthError`。
- 非前缀未知路由：PC/ProjC 总路由 404 体**无** `retryable`；KB 有 `retryable:false`（X-5，已写入 §7.3）。

### 3.5 数据读取

| 行为 | PC | ProjC | KB |
|---|---|---|---|
| List | 锚点列表（无参）；`objects/` 目录列举 | 项目列表；`objects/` 目录列举 | `documents/**/*.md` glob |
| Detail | `objects/<lower id>.md` 单文件读取 + front matter | 同左（本 Project Workspace） | 扫描**整个语料**按 front matter `id` 精确匹配 |
| 分页 | `limit` 1..=200 默认 50；`next_cursor`（键集游标） | 同左 | 同左 |
| 过滤 | 无任何字段过滤 | 无任何过滤 | 无任何过滤；无 Product/Project 维度 |
| `unreadable` | 透传 `ListPage.unreadable` | 透传 `ListPage.unreadable` | 透传 `GlobPage.unreadable`；另有 `scan_truncated` |
| 排序 | 锚点按 `anchor_id` 字节序；对象按目录项名字节序 | 项目按 `project_id` 字节序；对象按名字字节序 | 匹配路径按 UTF-8 字节序 |
| 空目录/缺目录 | `objects/` 缺失 → 200 空页（不校验游标） | `projects/<id>/objects/` 缺失 → 200 空页（不校验游标）；Project 缺失 → 404 | `documents/` 缺失 → 200 空页 |
| 失败策略 | 非 `.md`/读/解析失败 → 500 | 同左 | 任一文档解析失败 → 整次 list/详情扫描 500；重复 id → 详情 500 |
| 正文 | 详情含 `body_markdown` | 详情含 `body_markdown` + `spec` | 详情含 `body_markdown` |

- 无搜索、无 `sort`/`offset`、无总数、无缓存响应头。

### 3.6 数据标识

| 标识 | 定义（源码基线） | 位置 |
|---|---|---|
| `anchor_id` (PC) | `product:<id>` / `platform:<tenant>`；`[A-Za-z0-9_-]+` | PC `anchor.rs` L31-55 |
| `object_id` (PC) | `[A-Za-z0-9_-]{1,128}`；磁盘寻址小写化 `objects/<lower>.md`；响应 `id` 取 front matter | PC `read.rs` L366-372；`content.rs` L216-221 |
| `project_id` (ProjC) | 非空、≤128、`[a-z0-9._-]` + cognition-fs `ProjectId` 规则；读写不静默规范化 | `topo/layout.rs` L49-70 |
| `object_id` (ProjC) | 26 字符 Crockford Base32（无 `I,L,O,U`），整体全大写或全小写；规范化大写为身份、磁盘小写 | `identity.rs` L61-96；`object/document.rs` L408-411 |
| `document_id` (KB) | 1..=128 ASCII；首字节字母数字；其余 `[A-Za-z0-9._-]`；区分大小写精确匹配 front matter `id` | KB `read.rs` L389-400、L328-343 |
| `revision` | 不透明服务端数据修订标识 `rkfs1-…`（路径/类型/内容/代际/会话随机数 + HMAC）；**不是 Git SHA**，无 Git 映射定义 | `cognition-fs/src/revision.rs` L1-52、L63 |
| `evidence_commit` | front matter 可选字符串，原样回显，未校验（ProjC 缺失输出 `null`） | PC `read.rs` L300-306；ProjC `read.rs` L335 |
| `cursor` | 进程本地密钥密封的不透明串；绑定 Workspace 实例、操作/作用域、`limit` | `cognition-fs/src/{cursor.rs,list.rs,glob.rs}`；各 `read.rs` |
| 时间字段 | PC/ProjC 原样回显 front matter 字符串（ProjC 缺失为 `null`）；KB **无** `created_at`/`updated_at` | KB `read.rs` L300-309（缺失即能力缺口 Q-4） |

### 3.7 测试覆盖

**运行环境与命令**（工作树 `congition@f2172a77`，2027-01-01，Windows，cargo 1.100.1）：

```
cargo test -p pc-service --lib -p projc-service --lib -p kb-service --lib
cargo test -p pc-service --test pc_read_contract -p projc-service --test projc_read_contract -p kb-service --test kb_read_contract
# 探针（源码基线临时 detach 工作树，文件见 result/DEV-TASK-186/probe-tests/）
cargo test -p pc-service --test audit_probe_pc -p projc-service --test audit_probe_projc -p kb-service --test audit_probe_kb
```

**结果：**

| 套件 | 结果 |
|---|---|
| `pc-service` 单元测试 | **81 passed / 0 failed**（含 `read::tests::object_id_validation_is_path_safe`、`read::tests::query_rejects_duplicates_and_unknown_limits`、`read::tests::percent_decode_handles_escapes_and_plus`、`auth::tests::inbound_gate_is_fail_closed`、`anchor::tests::anchor_id_parse_and_forms`） |
| `projc-service` 单元测试 | **153 passed / 0 failed**（含 `identity::tests::mixed_case_and_bad_chars_are_refused`、`identity::tests::lowercase_form_is_accepted_and_normalizes`、`topo::layout::tests::project_dir_names_refuse_uppercase_and_unsafe_names`、`auth::tests::inbound_gate_is_fail_closed`） |
| `kb-service` 单元测试 | **83 passed / 0 failed**（含 `read::tests::document_id_grammar_is_strict`、`read::tests::parses_minimal_and_full_documents`、`auth::tests::inbound_gate_is_fail_closed`） |
| `pc_read_contract` | **7 passed / 0 failed**：`read_surface_requires_bearer_token`、`list_anchors_returns_configured_ids_sorted`、`list_objects_paginates_and_returns_metadata`、`get_object_returns_markdown_and_revision`、`get_object_missing_and_unsafe_ids`、`platform_anchor_requires_matching_tenant`、`unknown_anchor_and_unknown_query_are_rejected` |
| `projc_read_contract` | **4 passed / 0 failed**：`health_is_unauthenticated_and_surface_is_fail_closed`、`projects_are_listed_from_the_repository_directory`、`object_list_is_sorted_paginated_and_scoped_to_the_project`、`object_detail_is_authoritative_and_refusals_are_explicit` |
| `kb_read_contract` | **4 passed / 0 failed**：`health_is_unauthenticated_and_surface_is_fail_closed`、`documents_are_discovered_sorted_paginated_and_exclude_root_navigation`、`document_detail_reads_authoritative_body_and_refusals_are_explicit`、`empty_corpus_is_explicit_and_invalid_documents_fail_closed` |
| 探针 `audit_probe_pc` | **2 passed**：`probe_pc_stage_order`、`probe_pc_ids_anchor_and_cursor_binding` |
| 探针 `audit_probe_projc` | **2 passed**：`probe_projc_stage_order`、`probe_projc_ids_and_cursor_scope` |
| 探针 `audit_probe_kb` | **2 passed**：`probe_kb_stage_order`、`probe_kb_document_id_grammar_and_cursor_binding` |

**未覆盖行为（测试缺口）见 §5。** 探针只覆盖 P0/P1 更正所需的交叉顺序与边界；删除/进程重启/多副本类游标失效因需跨进程环境未做自动化（源码依据见 §3.6）。

### 3.8 能力缺失 / 未定义（不得包装为已实现）

| 能力 | 现状 | 归属 / 处置 |
|---|---|---|
| ProjC 关系图 / 关系读取 | **未实现**（`read.rs` 模块头："Relations are not part of this slice"） | 协议 §1/§13 标为缺失；Q-7 另立任务 |
| KB `created_at` / `updated_at` | **未定义 / 不返回** | 协议 §5.3/§13 标为缺失；Q-4 |
| 全文检索 / 字段过滤（三服务） | **未实现** | 协议 §1/§13 标为缺失；Q-2 |
| 代码仓库文件读取（R1-3） | **无端点** | Q-4 / DEV-决策-037 OD-3 |
| `revision` ↔ Git 提交映射 | **未定义** | Q-3 |
| 用户级 / Product 级授权（provider 侧） | **未实现**（仅 AI-PM 侧） | §6；R1-7 |
| 缓存 / ETag | **未定义** | P1-05；Q-8（PC） |

## 4. 审计中额外更正的次级登记误差（X 项，非 P0/P1 清单项）

| 编号 | 0.1.0 不准确之处 | 源码事实 | 已写入 0.1.1 |
|---|---|---|---|
| X-1 | PC 锚点「按配置顺序稳定排序」 | 按 `anchor_id` UTF-8 字节序（`anchor.rs` `anchor_ids_sorted` L160-164）；测试夹具配置 product→platform，实际返回 platform→product | PC §5.2、§9 |
| X-2 | PC 未写 `object_id` 大小写寻址 | 寻址小写化 `objects/<lower>.md`（`content.rs` L216-221），大小写变体命中同一对象 | PC §5.3 |
| X-3 | 三服务未写对象/文档列表实际排序 | 目录项名字节序（`cognition-fs/src/list.rs` L166-167）；glob 路径字节序 | PC/ProjC/KB §9 |
| X-4 | 未写 `allowed_tenants` 为空行为 | 空名单 = 不校验 tenant（`auth.rs` L168-177 / L171-179） | 三份 §6.1 |
| X-5 | 未写非前缀 404 形态差异 | PC/ProjC 总路由 404 体无 `retryable`；KB 有 `retryable:false` | 三份 §7.3 |
| X-6 | ProjC 未写可空字段；KB 未写重复 id 可观测性；PC/ProjC 未写 `object_id` 规则细节 | ProjC `field()` 缺字段输出 `null`（L319-323、L400-404）；KB 列表不去重、详情 ≥2 命中 500（L292-317）；ProjC ULID 整体大小写统一（`identity.rs` L61-90）；`project_id` 规则（`topo/layout.rs` L49-70） | ProjC §0.2、§5.1-5.2；KB §0.2 |

## 5. 测试缺口（未覆盖行为）与建议

| 编号 | 未覆盖行为 | 现有证据 | 建议 |
|---|---|---|---|
| G-01 | PC `GET /v1/pc/anchors` 带任何查询参数（含 `tenant_id`）的拒绝 | 仅本交付探针 | provider 在 `pc_read_contract.rs` 增加锚点列举参数拒绝断言 |
| G-02 | 405（无凭证 POST）早于 401；查询语法 400 早于 401 | 仅探针 | provider 补顺序断言（三服务） |
| G-03 | 非允许名单 403 早于未知路由 404；无凭证未知路由 401；有凭证未知路由 404 | 仅探针 | 同上 |
| G-04 | `unreadable` 非空透传（三服务） | 仅源码与文档；测试只断言常规空数组 | provider 在 Linux CI 用非 UTF-8 文件名或不可读目录构造；或给读面加可注入页结果接缝做单元测试 |
| G-05 | KB `scan_truncated = true` | 无 | provider 构造超过 20,000 条目的语料或提供接缝 |
| G-06 | 游标与 `limit` 绑定、跨 Workspace（跨 Project）拒绝、PC 跨锚点拒绝 | 探针（PC/ProjC/KB `limit` 绑定；ProjC 跨 Project）；PC 跨锚点未验证（仅一个含对象的锚点） | provider 补跨 Workspace 与跨 limit 的集成断言 |
| G-07 | 空 `objects/` 目录分支忽略游标（200 空页） | 无（既有测试仅覆盖"无 objects 目录"空页） | provider 补断言或收紧实现 |
| G-08 | KB `document_id` 首字符 `.`/`_` 拒绝、128/129 长度边界 | 探针；单元测试覆盖 129 拒绝但未覆盖 `.`/`_` 开头 | provider 补单元断言 |
| G-09 | PC 非法锚点格式 400（`project:x`） | 探针；仓库仅测未知锚点 404 | provider 补断言 |
| G-10 | PC `object_id` 小写请求命中同一对象（大小写变体） | 探针 | provider 明确是否为承诺并补测试 |
| G-11 | `allowed_tenants` 为空时不校验 tenant | 无 | provider 补测试或在配置层禁止空名单 |
| G-12 | PC/ProjC 列表 500 失败路径（非 `.md` 条目、解析失败）；KB 仅测了坏 front matter 列表 500 | 部分（KB 有，PC/ProjC 无） | provider 补 500 路径断言 |

## 6. 复现与基线保护

- **congition 侧**：本次仅在 `git worktree`（`--detach f2172a77…`）中临时放入三份 `audit_probe_*.rs` 运行测试，工作树已移除；`D:/projects/congition` 的 `main` 仍为 `f2172a77c42bfe469c47617b61c996899475805c`，`git status` 干净，**未提交、未推送任何变更**。
- **探针复现：** 从本仓库 `result/DEV-TASK-186/probe-tests/` 取对应文件，放入 `congition` `f2172a77` 工作树的 `crates/{pc,projc,kb}-service/tests/`，运行上表第三条命令即可（探针文件不进入 congition 仓库，只是交付内证据）。
- **dev-ai-om 侧**：工作分支 `docs/dev-task-186-protocol-audit-0.1.1`，基线 `5bd335ee`；不修改 main，不合并；0.1.0 原文三份文件未改动。

## 7. 结论与请求裁定

1. P0-01…P0-06 协议修订全部完成（PASS）；P1-01…P1-05 全部按建议修订或写明边界。
2. 需 Owner / 评审方裁定的两点：
   - **G-04**（非空 `unreadable` 自动化测试）是否要求 provider 先补永久测试再批准 0.1.1；
   - 三份 0.1.1 是否进入下一轮定向复核（对照基线 blob 与本证据文档逐项核对）。
3. 本交付不构成批准、不构成实现授权；后续批准与合并由 Owner 决定。
