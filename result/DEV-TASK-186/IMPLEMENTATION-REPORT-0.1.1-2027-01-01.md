# IVP-PC / PROJC / KB-SERVICE-001 0.1.1 实现落实与测试交付报告

- 任务：DEV-TASK-186 后续开发任务 —— 落实 Cognition 只读服务协议 0.1.1
- 日期：2027-01-01
- 协议依据（已批准，唯一契约依据）：`Idevance/dev-ai-om` PR #75 head **`975d159f5de84e257ee7714d0fff37f16fcc6179`**
  - [IVP-PC-SERVICE-001 0.1.1](../../protocol/IVP-PC-SERVICE-001-0.1.1.md)
  - [IVP-PROJC-SERVICE-001 0.1.1](../../protocol/IVP-PROJC-SERVICE-001-0.1.1.md)
  - [IVP-KB-SERVICE-001 0.1.1](../../protocol/IVP-KB-SERVICE-001-0.1.1.md)
  - 审计证据基线：[PROTOCOL-AUDIT-EVIDENCE-0.1.1.md](PROTOCOL-AUDIT-EVIDENCE-0.1.1.md)
- 源码仓库与基线：`Idevance/congition` **`f2172a77c42bfe469c47617b61c996899475805c`**（下称"基线"）
- 实现分支（已推送至 origin）：`feat/dev-task-186-readline-protocol-0.1.1`（远端 `b3d2b2c`；PR：<https://github.com/Idevance/congition/pull/5>；对比：<https://github.com/Idevance/congition/compare/main...feat/dev-task-186-readline-protocol-0.1.1>）
- 实现提交 HEAD：**`b3d2b2c01588f4e1586d84c8dcc646244ebea3f0`**（2 个提交：`6166942` 协议 0.1.1 落实与首批测试；`b3d2b2c` KB 0.1.2 E-1 与跨 Workspace 游标补充合同测试）
- 报告分支（已推送，PR 已创建）：`docs/dev-task-186-implementation-report`（自 `975d159f` 切出；基于 PR #75 head，不修改 main / PR #75 分支）——PR #76：<https://github.com/Idevance/dev-ai-om/pull/76>（stacked on PR #75）
- 声明：本报告是开发与测试交付，不包含协议批准、合并或部署授权；`Idevance/congition` `main` 保持 `f2172a77` 未改动；`Idevance/dev-ai-om` `main` 保持 `5bd335ee` 未改动；协议 0.1.1 文本未做任何修改。

---

## 1. 实现差异清单（基线实现 vs 0.1.1 协议）

逐条对照三份 0.1.1 协议与基线源码（`pc-service/src/read.rs`、`projc-service/src/read.rs`、`kb-service/src/read.rs`、三服务 `auth.rs`、`server.rs`、`cognition-fs/src/{list,glob,walk,cursor,revision}.rs`）后，**实际实现偏差只有 1 处已修正（D-1）、1 处协议文本与实现不一致（D-2）**；D-2 经 Owner 2027-01-01 裁定按 R-2=A 以 KB 协议 0.1.2 勘误草案解决（不动实现）；其余条款基线实现已一致，本次以永久自动化测试固化。

| 编号 | 协议条款 | 协议要求 | 基线实现（`f2172a77`） | 判定 | 处置 |
|---|---|---|---|---|---|
| **D-1** | ProjC §5.2 项目列举 | `projects` 为 `projects/` 下的**目录名**（并过滤不满足 `ProjectDirName::parse` 的名字） | `ProjectRegistry::list_on_disk`（`topo/project.rs` L201-219）列出 `projects/` 下**所有** UTF-8 名称，不区分文件/目录：普通文件会被列为 Project；随后按该名读取时 `ProjectDirectory::open` 失败返回 **500**，而不是 §7.2 的 `PROJECT_NOT_FOUND` 404 | **实现偏差** | **已修正**：`list_on_disk` 仅保留 `file_type().is_dir()` 的条目（非目录/中途消失条目跳过）。新增单测 `list_on_disk_contains_only_directories` 与合同测试 `project_list_contains_only_directories` |
| **D-2** | KB §5.4 边界 | "`documents/` 不存在时直接返回空页，**不校验游标**" | `cognition-fs::glob` 在检查字面前缀存在性**之前**先解封 cursor（`glob.rs` L105-111 → L115-126）。因此 `documents/` 不存在时：不带 cursor → 200 空页（与协议一致）；带无效 cursor → **400 `VALIDATION_FAILED`**（`invalid cursor: cursor prefix not recognized`），并非 200 空页。PC/ProjC 的 `list` 顺序相反（先 `validate_rel` 再解封游标，`list.rs` L94-124），故其"空目录忽略游标"成立 | **协议文本与实现不一致**（实现先验签游标；差异仅限"缺目录 + 带无效 cursor"组合） | **未改实现、未改 0.1.1 协议**。按任务要求上报；Owner 2027-01-01 裁定 **R-2=A**：以 **KB 0.1.2 勘误草案（E-1，§5.4 文本勘误）** 解决，不动实现、不改已批准 0.1.1 原文；草案见 [IVP-KB-SERVICE-001 0.1.2](../../protocol/IVP-KB-SERVICE-001-0.1.2.md)，评审请求 [DEV-REVIEW-170](../../docs/开发/评审/DEV-REVIEW-170-KB只读线路0.1.2勘误草案-定向复核-请求-2027-01-01.md)。实测证据见 §7 R-2 |
| 其余条款 | 三份协议 §4/§5/§6/§7 | 路由与参数白名单、执行顺序 S0–S7、错误码与 HTTP 状态、`unreadable` 透传、KB `document_id` 文法、游标绑定 `limit`/Workspace、`revision` 语义、空 `allowed_tenants`、`scan_truncated`、各 404/400/401/403/405/500 路径 | 逐条对照一致 | 一致 | 不修改代码；新增永久测试固化（见 §4、§5） |

> 说明：`FeError::InvalidCursor`（内部枚举）在三服务均映射为 HTTP 400 `VALIDATION_FAILED`，`message` 以 `invalid cursor:` 开头——这是 0.1.1 协议 §7.2 的规定。任务说明三.5 写作"返回 `INVALID_CURSOR` 400"，与已批准协议的公开错误码不一致，见 §7 R-1。Owner 2027-01-01 裁定 R-1=A：维持协议 `VALIDATION_FAILED`，不新增公开错误码 `INVALID_CURSOR`（仅指内部枚举）。

---

## 2. 实际修改文件清单

仓库 `Idevance/congition`，分支 `feat/dev-task-186-readline-protocol-0.1.1` @ `b3d2b2c01588f4e1586d84c8dcc646244ebea3f0`（相对基线 `f2172a77`，5 个文件，+1096 / −37）：

| 文件 | 性质 | 变更内容 |
|---|---|---|
| `crates/projc-service/src/topo/project.rs` | 实现修正（D-1）+ 单测 | `list_on_disk` 仅返回目录；新增 `list_on_disk_contains_only_directories` |
| `crates/kb-service/src/read.rs` | 单测强化（G-08） | `document_id_grammar_is_strict` 增加 `.lead`/`_lead`/`-lead`、128 通过、129 拒绝断言（无生产代码改动） |
| `crates/pc-service/tests/pc_read_contract.rs` | 测试（+8 集成测试；辅助函数 `make_auth` 委托 `make_auth_with_tenants`、`start_custom`、`http_method`、`pct`、`error_message`、`weird_file_name`） | G-01/02/03/04/06/07/09/10/11/12 + 大小写寻址 |
| `crates/projc-service/tests/projc_read_contract.rs` | 测试（+7 集成测试；辅助函数同上） | G-02/03/04/06/07/11/12 + D-1 |
| `crates/kb-service/tests/kb_read_contract.rs` | 测试（+9 集成测试；辅助函数 `make_auth_with_tenants`、`start_with_auth`、`error_message`、`weird_file_name`） | G-02/03/04/05/06/07/08/11/12 |

- 未改动：三服务 `auth.rs`、`error.rs`、`server.rs`、只读路由/处理器逻辑、`cognition-fs`、CUT/Writer 代码、配置与 Web 层。
- 未做：无关重构、目录调整、重命名、新增依赖、搜索/缓存/并发机制。
- 格式：仅对本次改动文件执行 `rustfmt --edition 2024`（同时顺带折行了原文件中 6 处超长断言行，无逻辑变化）；仓库其余既有 rustfmt 差异未动。

---

## 3. 逐协议符合性说明

### 3.1 IVP-PC-SERVICE-001 0.1.1

| 协议条款 | 实现现状（`f2172a77`） | 验证测试（本次新增标注 ★） | 状态 |
|---|---|---|---|
| §4.1 路由：锚点列举**不接受任何查询参数（含 `tenant_id`）** | `read.rs` L95-100 `query_only_allowed(&query, &[])` | ★ `anchor_list_rejects_every_query_parameter`（`tenant_id=alpha`→400、`foo=1`→400、`limit=1`→400、`tenant_id=other`→403、无凭证→401） | ✅ |
| §4.1 对象列举允许 `limit,cursor,tenant_id`；详情仅 `tenant_id` | L101-124 白名单 | 既有 `unknown_anchor_and_unknown_query_are_rejected`；★ `anchor_list_rejects_every_query_parameter` | ✅ |
| §4.1 非 GET 405（早于认证）；前缀下未知路由 404 | L48-57、L125 | ★ `stage_order_matches_the_protocol`（POST 无凭证 405） | ✅ |
| §5.1 查询语法 400 早于认证 | L70-73 | ★ `stage_order_matches_the_protocol`（`?broken` 无凭证 400） | ✅ |
| §5.1 `anchor_id` 仅 `product:<id>`/`platform:<tenant>`；非法（含 `project:`）400 | `anchor.rs` L31-55；`read.rs` L328-329 | ★ `stage_order_matches_the_protocol`（`project:x`→400）；`unknown_anchor_and_unknown_query_are_rejected` | ✅ |
| §5.1 `object_id` `[A-Za-z0-9_-]{1,128}` | `read.rs` L366-372 | 既有 `get_object_missing_and_unsafe_ids`（`..%2F`→400）；★ `object_ids_address_the_same_object_case_insensitively` | ✅ |
| §5.2 锚点按字节序、`kind` 枚举；不按 tenant 过滤 | `anchor.rs` L160-164 | 既有 `list_anchors_returns_configured_ids_sorted` | ✅ |
| §5.2 对象摘要/分页/`unreadable` 透传（**不承诺为空**） | L149-232（L218-222 透传）；`list.rs` L146-208 | 既有 `list_objects_paginates_and_returns_metadata`；★ `unreadable_entries_from_cognition_fs_are_passed_through`（非 UTF-8 目名 → `unreadable=["objects/<non-utf-8-name>"]`，200） | ✅（G-04 闭合） |
| §5.2 非 `.md` 条目/读取或解析失败 → 整页 500 | L180-210 | ★ `storage_and_parse_failures_fail_closed_with_internal_error`（`notes.txt`→500；坏对象列表→500、详情→500） | ✅（G-12 闭合） |
| §5.3 `object_id` 小写寻址、响应 `id` 取 front matter；`revision` 为 `rkfs1-` 不透明标识 | `content.rs` L216-221；L292-313 | ★ `object_ids_address_the_same_object_case_insensitively`（大小写请求同一对象、`path` 一致、`id` 均为大写 front matter）；既有 `get_object_returns_markdown_and_revision`（`revision` 以 `rkfs1-` 开头、`evidence_commit: null`） | ✅（G-10 闭合） |
| §5.4 游标绑定 Workspace 实例、目录、`limit`；失效 400 `VALIDATION_FAILED` `invalid cursor:` | `list.rs` L116-124、L195-203；`read.rs` L177-179 | ★ `cursor_is_bound_to_limit_and_anchor_workspace`（同 limit 回放 200；换 limit→400 invalid cursor；**跨锚点**→400 invalid cursor） | ✅（G-06 闭合） |
| §5.4/§5.2 仅 `objects/` 目录缺失的空页分支忽略游标（200 空页） | L162-176 | ★ `missing_objects_directory_returns_empty_page_without_cursor_check`（平台锚点无 `objects/` + 无效 cursor → 200 空页、`unreadable: []`） | ✅（G-07 闭合） |
| §5.5 阶段顺序 S0–S7 与可达组合 | L48-127、L323-350 | ★ `stage_order_matches_the_protocol`（S1 405→S2 400→S3 401/名单 403→S4 403→S6 404/400→S7 400/404）、★ `anchor_list_rejects_every_query_parameter` | ✅（G-02/G-03 闭合） |
| §6.1 四层边界：JWT 401、Allowlist 403、Tenant 403（空名单=不校验）、不执行 Product 级授权 | `auth.rs` L144-177；`read.rs` L334-348 | 既有 `read_surface_requires_bearer_token`、`platform_anchor_requires_matching_tenant`；★ `stage_order_matches_the_protocol`（非名单 `unknown-svc`→403）；★ `empty_allowed_tenants_skips_tenant_scope_check`（空名单 → 200；对照非空 → 403） | ✅（G-11 闭合） |
| §7.2 错误码表与 `retryable:false`；`ANCHOR_NOT_FOUND` 404 | `error.rs` L37/L58/L131-138；`read.rs` L333、L257、L480-490 | 既有 `unknown_anchor_and_unknown_query_are_rejected`（`ANCHOR_NOT_FOUND`）、各测试断言 code/status | ✅（P0-03 已存在并验证） |
| §8 不定义缓存协议 | 无 ETag/Cache-Control 逻辑 | —（代码核对） | ✅（无变更） |
| §1/§13 能力边界（无搜索、无代码读取、无用户级授权） | 无对应端点 | —（代码核对：未新增任何端点） | ✅（无变更） |

### 3.2 IVP-PROJC-SERVICE-001 0.1.1

| 协议条款 | 实现现状 | 验证测试 | 状态 |
|---|---|---|---|
| §4 路由：`/projects` 允许 `tenant_id`；`/objects` 允许 `limit,cursor,tenant_id`；详情仅 `tenant_id` | `read.rs` L113-148 | ★ `stage_order_and_project_list_parameters_match_the_protocol`（`tenant_id=alpha`→200、`foo=1`→401/400、详情未知参数） | ✅ |
| §4 非 GET 405（早于认证）；查询语法 400 早于认证；未知路由 404 | L69-91、L149 | ★ `stage_order_and_project_list_parameters_match_the_protocol` | ✅（G-02/G-03 闭合） |
| §5.1 `project_id` 小写 `[a-z0-9._-]` ≤128 + `ProjectId` 规则；`object_id` 26 位 Crockford 统一大小写 | `topo/layout.rs` L49-70；`identity.rs` L61-90 | 既有 `object_detail_is_authoritative_and_refusals_are_explicit`（`PROJ-ALPHA`→400、`not-a-ulid`→400、穿越→400） | ✅ |
| §5.2 项目列举= `projects/` 下**目录名**（D-1） | **已修正**：`project.rs` `list_on_disk` 过滤非目录 | ★ `project_list_contains_only_directories`（`stray.txt` 不列出；按该名读取→404 `PROJECT_NOT_FOUND`）；`topo/project.rs` 单测 `list_on_disk_contains_only_directories` | ✅（D-1 修正） |
| §5.2 对象摘要/分页/可空字段 `null`/`unreadable` 透传 | `read.rs` L172-261、L319-323 | 既有 `object_list_is_sorted_paginated_and_scoped_to_the_project`、`object_detail_...`（`evidence_commit: null`）；★ `unreadable_entries_from_cognition_fs_are_passed_through` | ✅（G-04 闭合） |
| §5.2 非 `.md`/读取/解析失败 → 500；Project 缺失 → 404 `PROJECT_NOT_FOUND` | L212-238、L371-377 | 既有 `projects_are_listed...`/`object_detail_...`；★ `storage_and_parse_failures_fail_closed_with_internal_error` | ✅（G-12 闭合） |
| §5.4 游标绑定 Project Workspace 实例、`list`+`objects`、`limit`；失效 400 `invalid cursor:` | L184-205；`list.rs` L116-124 | ★ `cursor_is_bound_to_limit_and_project_workspace`（`limit` 变更 → 400；**跨 Project**（`proj-beta` 有 `objects/` 空目录）→ 400 invalid cursor）；既有篡改游标 400 | ✅（G-06 闭合） |
| §5.4 `projects/<id>/objects/` 不存在时空页分支忽略游标 | L186-199 | ★ `missing_objects_directory_returns_empty_page_without_cursor_check` | ✅（G-07 闭合） |
| §5.5 顺序 S0–S7 | L66-150、L362-395 | ★ `stage_order_and_project_list_parameters_match_the_protocol` | ✅ |
| §6.1 四层边界；空 `allowed_tenants` 不校验 | `auth.rs` L150-179 | 既有 `health_is_unauthenticated_and_surface_is_fail_closed`；★ `stage_order_...`（`unknown-svc` 403）；★ `empty_allowed_tenants_skips_tenant_scope_check` | ✅（G-11 闭合） |
| §7.2 错误码表（`AUTHENTICATION_FAILED`/`AUTHORIZATION_DENIED`/`VALIDATION_FAILED`/`NOT_FOUND`/`PROJECT_NOT_FOUND`/`OBJECT_NOT_FOUND`/`METHOD_NOT_ALLOWED`/`INTERNAL_ERROR`） | `read.rs` L525-535；`auth.rs` L39-61 | 既有测试 + ★ 新增测试均有 code/status 断言 | ✅ |
| §8/§1/§13 无缓存、无搜索、无关系图、无代码读取 | 无对应端点 | 代码核对（未新增端点） | ✅（能力缺失保持显式缺失） |

### 3.3 IVP-KB-SERVICE-001 0.1.1

| 协议条款 | 实现现状 | 验证测试 | 状态 |
|---|---|---|---|
| §4.1 `document_id` 文法（1..=128 ASCII、首字节 `[A-Za-z0-9]`、其余 `[A-Za-z0-9._-]`、区分大小写、先于任何文件系统解析） | `read.rs` L389-400、L237-243、L328-343 | 单测 `document_id_grammar_is_strict`（扩展）；既有 `document_detail_reads_authoritative_body_and_refusals_are_explicit`；★ `document_id_boundaries_are_enforced_before_filesystem_access`（`.leading`/`_leading`/`-leading`→400；128→404 `DOCUMENT_NOT_FOUND`；129→400） | ✅（G-08 闭合） |
| §4.1 路由白名单：列表 `limit,cursor,tenant_id`；详情仅 `tenant_id` | L121-142 | ★ `stage_order_and_query_parameters_match_the_protocol`（详情 `limit=1` → 无凭证 401 / 有凭证 400） | ✅ |
| §4.1 非 GET 405（早于认证）；查询语法 400 早于认证；未知路由 404 | L75-100、L143 | ★ `stage_order_and_query_parameters_match_the_protocol` | ✅（G-02/G-03 闭合） |
| §5.2 列举摘要/排序/空语料 200 空页/`unreadable` 透传/`scan_truncated` | L168-234 | 既有 `documents_are_discovered_sorted_paginated_and_exclude_root_navigation`、`empty_corpus_is_explicit_and_invalid_documents_fail_closed`；★ `unreadable_entries_from_the_walk_are_passed_through`（非 UTF-8 名 → `["documents/<non-utf-8-name>"]`，合法文档仍可读）；★ `scan_truncated_is_reported_when_the_walk_hits_the_depth_cap`（64 层目录链触达深度上限 → `scan_truncated=true`、`next_cursor=null`、可寻址文档仍列出） | ✅（G-04/G-05 闭合；G-05 仅深度上限分支，见 §6） |
| §5.2 页内任一文档非法 → 列表 500；详情全量扫描 0/1/≥2 | L196-212、L252-317 | 既有 `empty_corpus_is_explicit_and_invalid_documents_fail_closed`（列表 500、重复 id 详情 500）；★ `detail_scan_fails_closed_when_any_document_is_invalid`（无关坏文档使合法文档详情 500） | ✅（G-12 闭合） |
| §5.3 `revision` `rkfs1-` 不透明标识；无 `created_at`/`updated_at` | L300-309 | 既有测试断言 `revision` 非空、路径来自扫描；代码核对摘要/详情不含时间字段 | ✅（能力缺失保持显式缺失） |
| §5.4 游标绑定 Workspace（同 kind + 同规范根）、`glob`+模式、`limit`；失效 400 `invalid cursor:` | L178-189；`glob.rs` L103-111；`cursor.rs` L126-131 | ★ `cursor_is_bound_to_limit`（换 limit → 400 `invalid cursor:`；同 limit 回放 200）；★ `cursor_from_another_kb_workspace_is_refused`（另一 KB 仓库根的 Workspace → 400 `invalid cursor:`） | ✅（G-06 闭合；跨进程/重启残留见 §6） |
| §5.4/§5.2 `documents/` 不存在时的空页分支（0.1.1 原文「不校验游标」— D-2；按 0.1.2 E-1 勘误后） | 实现：先解封 cursor 再检查字面前缀（`glob.rs` L105-126）。`documents/` 缺失：无 cursor / 合法 cursor → 200 空页；无效或不匹配 cursor → 400 `VALIDATION_FAILED`（`invalid cursor:`） | ★ `missing_documents_directory_validates_cursor_before_the_empty_page`（无 cursor → 200 空页；`cursor=not-a-real-cursor` → 400 `invalid cursor:`；同 Workspace 合法 cursor 后删除 `documents/` → 200 空页） | ✅ **已裁 R-2=A**：KB 0.1.2 E-1 勘误对齐文本；KB 自动化测试已补，G-07 闭合（见 §7.1） |
| §5.5 顺序 S0–S7 | L75-144、L237-317 | ★ `stage_order_and_query_parameters_match_the_protocol` | ✅ |
| §6.1 四层边界；空 `allowed_tenants` 不校验；KB 责任声明 | `auth.rs` L150-179 | 既有 `health_is_unauthenticated_and_surface_is_fail_closed`；★ `stage_order_...`（`unknown-svc` 403、空名单）；★ `empty_allowed_tenants_skips_tenant_scope_check` | ✅（G-11 闭合） |
| §7.2 错误码表 | `read.rs` L520-534；`auth.rs` L32-61 | 既有 + ★ 新增测试断言 code/status | ✅ |
| §8/§1/§13 无缓存、无搜索、无归属维度 | 无对应端点 | 代码核对（未新增端点） | ✅ |

---

## 4. 新增 / 修改的测试清单

### 4.1 `crates/pc-service/tests/pc_read_contract.rs`（7 → 15，+8）

| 测试 | 覆盖协议条款 → G 项 |
|---|---|
| `anchor_list_rejects_every_query_parameter` ★ | PC §4.1/§5.1/§5.5 → G-01、G-02、G-03 |
| `stage_order_matches_the_protocol` ★ | PC §5.5 S0–S7、§6.1 → G-02、G-03、G-09 |
| `object_ids_address_the_same_object_case_insensitively` ★ | PC §5.3 → G-10 |
| `cursor_is_bound_to_limit_and_anchor_workspace` ★ | PC §5.4 → G-06 |
| `missing_objects_directory_returns_empty_page_without_cursor_check` ★ | PC §5.4/§5.2 → G-07 |
| `unreadable_entries_from_cognition_fs_are_passed_through` ★ | PC §5.2 → G-04 |
| `storage_and_parse_failures_fail_closed_with_internal_error` ★ | PC §5.2/§7.2 → G-12 |
| `empty_allowed_tenants_skips_tenant_scope_check` ★ | PC §6.1 X-4 → G-11 |

既有 7 项测试未改语义（`read_surface_requires_bearer_token`、`list_anchors_returns_configured_ids_sorted`、`list_objects_paginates_and_returns_metadata`、`get_object_returns_markdown_and_revision`、`get_object_missing_and_unsafe_ids`、`platform_anchor_requires_matching_tenant`、`unknown_anchor_and_unknown_query_are_rejected`）。

### 4.2 `crates/projc-service/tests/projc_read_contract.rs`（4 → 11，+7）

| 测试 | 覆盖协议条款 → G 项 |
|---|---|
| `stage_order_and_project_list_parameters_match_the_protocol` ★ | ProjC §4/§5.5/§6.1 → G-02、G-03 |
| `cursor_is_bound_to_limit_and_project_workspace` ★ | ProjC §5.4 → G-06 |
| `missing_objects_directory_returns_empty_page_without_cursor_check` ★ | ProjC §5.4/§5.2 → G-07 |
| `unreadable_entries_from_cognition_fs_are_passed_through` ★ | ProjC §5.2 → G-04 |
| `project_list_contains_only_directories` ★ | ProjC §5.2 → D-1 修正验证 |
| `storage_and_parse_failures_fail_closed_with_internal_error` ★ | ProjC §5.2/§7.2 → G-12 |
| `empty_allowed_tenants_skips_tenant_scope_check` ★ | ProjC §6.1 X-4 → G-11 |

既有 4 项测试未改语义。

### 4.3 `crates/kb-service/tests/kb_read_contract.rs`（4 → 13，+9）与单元测试

| 测试 | 覆盖协议条款 → G 项 |
|---|---|
| `stage_order_and_query_parameters_match_the_protocol` ★ | KB §4.1/§5.5/§6.1 → G-02、G-03 |
| `cursor_is_bound_to_limit` ★ | KB §5.4 → G-06 |
| `document_id_boundaries_are_enforced_before_filesystem_access` ★ | KB §4.1 P0-02 → G-08 |
| `unreadable_entries_from_the_walk_are_passed_through` ★ | KB §5.2 → G-04 |
| `scan_truncated_is_reported_when_the_walk_hits_the_depth_cap` ★ | KB §5.2 X-2 → G-05 |
| `detail_scan_fails_closed_when_any_document_is_invalid` ★ | KB §5.2 → G-12 |
| `empty_allowed_tenants_skips_tenant_scope_check` ★ | KB §6.1 X-4 → G-11 |
| `missing_documents_directory_validates_cursor_before_the_empty_page` ★ | KB §5.4（0.1.2 E-1）→ G-07 |
| `cursor_from_another_kb_workspace_is_refused` ★ | KB §5.4 → G-06 |
| `kb-service/src/read.rs` `document_id_grammar_is_strict`（扩展） | KB §4.1 → G-08（`.lead`/`_lead`/`-lead`、128 通过、129 拒绝） |
| `projc-service/src/topo/project.rs` `list_on_disk_contains_only_directories` ★ | ProjC §5.2 → D-1 |

**G-04 测试构造方式（可跨平台稳定复现）：** 在 `objects/`（PC/ProjC）或 `documents/`（KB）下创建一个**非法 UTF-8 文件名的普通文件**（Windows 使用 `OsString::from_wide` 创建含未配对代理项 `0xD800` 的名字 `"\u{D800}.md"`；Unix 使用 `0xFF` 字节）；`cognition-fs` 的 `list`/`walk` 将其记入 `unreadable`（`objects/<non-utf-8-name>` / `documents/<non-utf-8-name>`），读面透传到 HTTP 响应。测试不依赖竞态或权限控制，在本机 Windows 与 Linux CI 均可运行。

---

## 5. 测试执行结果

环境：Windows，cargo 1.100.1 / rustc 1.100.1；仓库 `D:/projects/congition`，分支 `feat/dev-task-186-readline-protocol-0.1.1` @ `b3d2b2c`。

| 套件 | 基线 `f2172a77` | 本次 HEAD `b3d2b2c` | 结果 |
|---|---:|---:|---|
| `pc-service` 单元测试（`--lib`） | 81 | 81 | ✅ 81 passed / 0 failed |
| `pc_read_contract` | 7 | **15** | ✅ 15 passed / 0 failed |
| `projc-service` 单元测试（`--lib`） | 153 | **154** | ✅ 154 passed / 0 failed |
| `projc_read_contract` | 4 | **11** | ✅ 11 passed / 0 failed |
| `kb-service` 单元测试（`--lib`） | 83 | 83 | ✅ 83 passed / 0 failed |
| `kb_read_contract` | 4 | **13** | ✅ 13 passed / 0 failed |
| `pc-service` 全量（`cargo test -p pc-service`） | — | all | ✅ 全部套件 passed（lib 81、pc_read_contract 15 及其余 24/3/4/2/7 等既有套件） |
| `projc-service` 全量（`cargo test -p projc-service`） | — | all | ✅ 全部套件 passed（lib 154、projc_read_contract 11、cut_consumption 6、pipeline_e2e 8） |
| `kb-service` 全量（`cargo test -p kb-service`） | — | 部分 | ⚠️ `kb_read_contract` 13 passed；**`kb_cut_consumption` 2 failed 为基线已有失败**：在 `git stash` 回到 `f2172a77` 后同一两条（`accepted_commits_markdown_document_and_emits_callback`、`without_repo_root_request_stays_submitted`）同样失败（CUT 写侧测试环境/git 身份相关，与只读面及本次改动无关） |

运行命令：

```
cargo test -p pc-service --lib --test pc_read_contract
cargo test -p projc-service --lib --test projc_read_contract
cargo test -p kb-service --lib --test kb_read_contract
cargo test -p pc-service
cargo test -p projc-service
cargo test -p kb-service      # 除基线既有 kb_cut_consumption 2 failed 外全部通过
```

---

## 6. G-01 至 G-12 状态更新

| 编号 | 原缺口 | 本次状态 | 证据 / 未解决原因 |
|---|---|---|---|
| G-01 | PC 锚点列举查询参数拒绝 | **CLOSED** | PC `anchor_list_rejects_every_query_parameter` |
| G-02 | 405 早于 401；查询语法 400 早于 401（三服务） | **CLOSED** | 三服务 `stage_order_*` 测试（POST 无凭证 405；`?broken` 无凭证 400） |
| G-03 | 名单 403 早于 404；无凭证未知路由 401；有凭证 404（三服务） | **CLOSED** | 三服务 `stage_order_*` 测试（`/v1/{svc}/nope`：无凭证 401 / `unknown-svc` 403 / `ai-pm` 404） |
| G-04 | 非空 `unreadable` 透传（三服务） | **CLOSED** | PC/ProjC `unreadable_entries_from_cognition_fs_are_passed_through`；KB `unreadable_entries_from_the_walk_are_passed_through`（非 UTF-8 文件名，Windows/Unix 均可运行）。残留：`unreadable` 的其它来源（扫描期消失条目、不可检视目录、目录名超限）未逐一构造，但共享同一透传字段 `page.unreadable`，无分支逻辑 |
| G-05 | KB `scan_truncated = true` | **CLOSED（深度上限分支）** | KB `scan_truncated_is_reported_when_the_walk_hits_the_depth_cap`（64 层目录链触发 `depth_cap_reached` → `scan_truncated=true`、`next_cursor=null`）。未构造：>20,000 条目触发 `ceiling_reached` 分支（该分支会有 `next_cursor`；成本高，未纳入本任务）；两分支共用同一 `scan_truncated = ceiling_reached \|\| depth_cap_reached` 表达式（`glob.rs` L182） |
| G-06 | 游标与 `limit` 绑定、跨 Workspace 拒绝 | **CLOSED（PC/ProjC/KB `limit` 绑定；PC 跨锚点；ProjC 跨 Project；KB 跨仓库根）** | 三服务 `cursor_*` 测试 + KB `cursor_from_another_kb_workspace_is_refused`。跨进程/重启/多副本无法在单进程测试中构造：游标密钥为进程级随机、域为 `kind|规范根`（`cursor.rs` L20、L126-131），跨进程必然 `invalid cursor:`；同一根在同进程内多 Workspace 可互认（同一域）。残留：重启/副本级失效无自动化 |
| G-07 | 空 `objects/` 目录忽略游标 | **CLOSED（PC/ProjC/KB）** | PC/ProjC `missing_objects_directory_returns_empty_page_without_cursor_check` 通过。KB：`documents/` 缺失且带无效 `cursor` 时返回 400（`invalid cursor: cursor prefix not recognized`），按 0.1.2 E-1 已由 `missing_documents_directory_validates_cursor_before_the_empty_page` 永久覆盖（无 cursor / 合法 cursor → 200 空页；无效 cursor → 400 `VALIDATION_FAILED`） |
| G-08 | KB `document_id` 首字符 `.`/`_` 拒绝、128/129 边界 | **CLOSED** | 单测 `document_id_grammar_is_strict` 扩展 + 合同测试 `document_id_boundaries_are_enforced_before_filesystem_access` |
| G-09 | PC 非法锚点格式 400（`project:x`） | **CLOSED** | PC `stage_order_matches_the_protocol`（`project:x` → 400 `VALIDATION_FAILED`） |
| G-10 | PC `object_id` 小写请求命中同一对象 | **CLOSED** | PC `object_ids_address_the_same_object_case_insensitively` |
| G-11 | `allowed_tenants` 为空时不校验 tenant | **CLOSED** | 三服务 `empty_allowed_tenants_skips_tenant_scope_check`（空名单 → 200；对照非空 → 403） |
| G-12 | 500 失败路径（PC/ProjC 缺失，KB 仅部分） | **CLOSED（主要路径）** | PC/ProjC `storage_and_parse_failures_fail_closed_with_internal_error`（非 `.md` 条目列表 500；坏对象列表与详情 500）；KB 既有列表/重复 id 500 + 新增详情扫描 500。未构造：目录不可读/权限拒绝、Workspace 打开失败、PC/ProjC 对象读 IO 错误（需权限/环境故障注入；走同一 `Err(e) => 500 INTERNAL_ERROR` 分支） |

**基线测试缺口汇总：** G-01、G-02、G-03、G-04、G-07、G-08、G-09、G-10、G-11、G-12 已闭合；G-05 深度上限分支闭合（ceiling 分支由 `walk.rs` 单测覆盖，HTTP 级未构造）；G-06 除跨进程/重启外闭合（KB 跨仓库根已补测）。

---

## 7. 已知限制、剩余风险与裁定事项

### 7.1 已裁定事项（Owner 2027-01-01）

| 编号 | 事项 | 裁定 | 落实 / 说明 |
|---|---|---|---|
| **R-1** | 任务说明三.5 "不符合绑定条件时返回 `INVALID_CURSOR` 400" 与已批准协议 §7.2 的公开错误码冲突 | **选 A（协议优先）**：游标失效维持 HTTP 400 `VALIDATION_FAILED`（`message` 前缀 `invalid cursor:`），不新增公开错误码 `INVALID_CURSOR`；`INVALID_CURSOR` 仅指内部枚举 `FsError::InvalidCursor` | 无代码/协议改动；三服务合同测试保持 `VALIDATION_FAILED` 断言；R-1 关闭 |
| **R-2** | KB §5.4 边界文本与实现不一致（D-2） | **选 A（协议勘误，不动实现）**：以 KB 下一版勘误草案（Draft 0.1.2，E-1）修正 §5.4 文本；保留 0.1.1 原文；`cognition-fs` 的 `glob` 顺序调整（选项 B）不在本任务范围 | 已产出 [IVP-KB-SERVICE-001 0.1.2](../../protocol/IVP-KB-SERVICE-001-0.1.2.md)（Draft 0.1.2，仅 E-1）与评审请求 [DEV-REVIEW-170](../../docs/开发/评审/DEV-REVIEW-170-KB只读线路0.1.2勘误草案-定向复核-请求-2027-01-01.md)（**DEV-REVIEW-170 复核结论：APPROVE，2027-01-01**；归档 [独立复核结论](DEV-REVIEW-170-独立复核结论-2027-01-01.md)；待 Owner 批准 0.1.2）；未改实现与 0.1.1；R-2 关闭 |
| **R-3** | 协议未明示的 413 读面路径 | **选 A（接受为已知低风险限制）**：不补 413 读面测试，保留在 §7.2 与测试缺口记录 | 无代码改动；R-3 关闭 |
| **R-4** | PR #5 的 CI `Check formatting` 失败（基线 `crates/kb-service/src/cut/accept.rs` 等文件 rustfmt 漂移；与 `main` CI 运行 #52704631578 一致，非本 PR 引入） | **选 B（保持 PR #5 范围不变）**：本任务不修基线格式；由评审/CI 维护方另立格式修复任务或单独 PR 处理 | 未修改任何无关文件；已在 PR #5 评论中记录（<https://github.com/Idevance/congition/pull/5#issuecomment-8269511627>、<https://github.com/Idevance/congition/pull/5#issuecomment-8269543485>） |

> 0.1.2 勘误草案是**待复核草案**，不构成批准；其复核结果不影响本任务实现与测试结论（R-2=A 的裁定内容已据此落实）。

### 7.1.1 专家独立复核结论（2027-01-01；DEV-REVIEW-170 + 实现验收）

| 项 | 结论 | 说明 / 待办 |
|---|---|---|
| DEV-REVIEW-170（KB 0.1.2 E-1） | **APPROVE** | E-1 与钉定源码一致（`glob` 先解封游标后检查字面前缀；`InvalidCursor` → 400 `VALIDATION_FAILED` + `invalid cursor:`）；范围仅 §0/§0.3/§5.2/§5.4/§10/§14，0.1.1/0.1.0 原文与实现均未改；待 Owner 批准 0.1.2 |
| congition PR #5 实现（HEAD `b3d2b2c`） | **通过（实施验收 PASS）** | 三协议逐项 PASS（认证/授权语义、S0–S7、PC Anchor、ProjC Project 过滤、KB `document_id`、`unreadable` 透传、游标绑定、`revision` 语义、无搜索/缓存/关系图）；未发现必须修改业务代码的协议符合性问题；测试证据 81/15、154/11、83/13、探针 6 项与报告一致 |
| dev-ai-om PR #75（0.1.1） | **READY** | 0.1.1 技术评审通过、建议合并；需 Owner 正式批准与合并（PR 仍 Open 不得记为已合入） |
| dev-ai-om PR #76（报告 + 0.1.2） | **小幅文档同步后合并** | 需同步：① DEV-REVIEW-170 请求文件「G-07 KB 缺口保留」过期说明（本次提交已改）；② PR 描述 KB 测试数 11 → 13（本次已改）；③ PR #75 合并后 base 调整为 `main` 并复核 diff（待 PR #75 合并后）；④ Owner 批准 0.1.2 |
| congition PR #5 CI | **合并门禁待处理** | Check formatting 失败为基线既有（`crates/kb-service/src/cut/accept.rs` 等；PR #5 run 53067742198 vs 基线 main run 52704631578，均在格式步骤中止）；R-4=B 不扩大 PR #5；合并前需独立格式修复 PR 或 Owner 明确豁免 |
| 合并顺序建议 | **PR #75 → PR #76 → PR #5** | PR #5 与 PR #76 可并行准备；须 Owner 明确授权后执行 |

> 时间字段澄清（复核意见）：PC / ProjC 的 `created_at` / `updated_at` 属 front matter 内容字段，不是服务端读取时间；KB 不返回这两个字段。协议描述正确，**不得表述为「三服务均无时间字段」**。


### 7.2 已知限制

1. `scan_truncated` 的 `ceiling_reached`（>20,000 条目）分支未用测试构造；仅以 64 层目录链覆盖 `depth_cap_reached` 分支。
2. `unreadable` 仅以"非 UTF-8 文件名"来源构造；竞态消失条目、不可检视目录未单独构造（共用同一透传字段）。
3. 游标"跨进程/重启/多副本"失效依赖 Workspace 实例随机密钥，无法由单进程合同测试构造；已覆盖"篡改、换 limit、跨 Workspace（PC 跨锚点、ProjC 跨 Project）"。
4. `kb_cut_consumption` 2 项失败为基线 `f2172a77` 既有失败（CUT 写侧测试，已通过 `git stash` 在基线上复现），不在本次只读面改动范围。
5. 未新增任何协议外能力（无搜索、无缓存协议、无关系图、无用户级授权）；三服务 `auth.rs`、`error.rs`、`server.rs` 未改。
6. 本任务已推送分支（`congition` 实现分支与 `dev-ai-om` 报告分支均已推送至 origin 各自仓库的远端分支，见 §8）；报告 PR #76 已创建；`congition` PR #5 已创建。PR #5 的 CI 在 `Check formatting` 步骤失败，差异位于基线既有的 `crates/kb-service/src/cut/accept.rs`（本 PR 未改动该文件；`main` 的 CI 运行 #52704631578 同样停在 `Check formatting`），非本 PR 引入，已在 PR #5 留言说明；未合并 PR、未改 main、未部署。
7. PC/ProjC 详情对象 `TooLarge` → 413 `PAYLOAD_TOO_LARGE` 与三服务传输层 413 的读面路径未新增合同测试（R-3 裁定接受为已知低风险限制）。

---

## 8. 最终 HEAD 与 diff 范围

- 仓库：`Idevance/congition`
- 基线：`main` = `f2172a77c42bfe469c47617b61c996899475805c`（未修改、未推送）
- 实现分支：`feat/dev-task-186-readline-protocol-0.1.1`（已推 origin，基于 `f2172a77`；PR #5：<https://github.com/Idevance/congition/pull/5>）
- HEAD：**`b3d2b2c01588f4e1586d84c8dcc646244ebea3f0`**
- diff 范围（`f2172a77..b3d2b2c`，5 文件，+1096 / −37）：

```
crates/kb-service/src/read.rs                       |  14 +-   （仅单测断言扩展）
crates/kb-service/tests/kb_read_contract.rs         | 362 ++++++（+9 测试、辅助函数）
crates/pc-service/tests/pc_read_contract.rs         | 364 ++++++（+8 测试、辅助函数）
crates/projc-service/src/topo/project.rs            |  22 +-  （D-1 修正 + 单测）
crates/projc-service/tests/projc_read_contract.rs   | 371 ++++++（+7 测试、辅助函数）
```

- 报告仓库：`Idevance/dev-ai-om` 分支 `docs/dev-task-186-implementation-report`（自 `975d159f` 切出；本报告与索引更新单独提交）——已推 origin，PR #76：<https://github.com/Idevance/dev-ai-om/pull/76>（stacked on PR #75）；**未修改 main、未修改 PR #75 分支内容**。

---

## 9. 任务要求对照

| 任务要求 | 落实 |
|---|---|
| 检查仓库/分支/HEAD/工作区状态 | 基线 `f2172a77`、main 工作树干净；新分支 `feat/dev-task-186-readline-protocol-0.1.1` |
| 确认实现与 0.1.1 协议差异 | §1：D-1 已修正；D-2 已裁 R-2=A（KB 0.1.2 勘误，不动实现）；其余一致 |
| 输出简明差异清单后再修改 | §1（先核对后修改） |
| 修改限定在 PC/ProjC/KB 只读服务及必要测试 | §2：仅 1 处只读服务实现（ProjC `list_on_disk`）+ 三服务只读测试 + KB 单测 |
| 优先补可重复运行的自动化测试 | §4：+24 项集成测试 + 2 项单元测试，跨平台可重复 |
| 不做无关架构调整/重构/重命名 | 未做 |
| 不修改已批准协议迁就实现 | 0.1.1 协议文件零改动；D-2 按裁定以 0.1.2 勘误草案处理（不迁就实现、不改 0.1.1 原文） |
| 每项实现/测试可追溯到协议条款 | §3/§4 逐条映射协议条款与 G 编号 |
| 交付报告（文件清单、逐协议实现、测试清单与结果、G 状态、限制与风险、HEAD/diff） | §2–§8 |
| 不合并 PR、不推/改 main、不部署、不超范围 | 全部遵守（仅推送功能分支与报告分支；报告 PR #76、实现 PR #5 已创建；未合并 PR、未推/改 main、未部署） |

---

## 10. 合并结果（2027-01-01 收尾，Owner 确认）

| 顺序 | PR | 仓库 | 合并结果 | 合并提交 |
|---|---|---|---|---|
| 1 | #75 | `Idevance/dev-ai-om` | **MERGED**（0.1.1 三份协议修订 + 审计证据） | `00b6f3e6cc66e421b37d02e00b13c1dfd9b4a656` |
| 2 | #76 | `Idevance/dev-ai-om` | **MERGED**（PR #75 合并后 base 调整为 `main`，复核 diff 后合并；本报告 + KB 0.1.2 + DEV-REVIEW-170） | `9f62b8bc7b1a12b328eedd64370030d9e674d811` |
| 3 | #5 | `Idevance/congition` | **MERGED**（实现 + 测试） | `229b4c6b33988e5784915fd66a0ac03e38c5dd5b` |

- `main` 最新：`Idevance/dev-ai-om` = `9f62b8bc`；`Idevance/congition` = `229b4c6b`。
- 合并后复核：`congition` main 树包含 §8 所列 5 个改动文件及全部新增测试。
- 已知遗留（CI）：`congition` PR #5 合并提交 `229b4c6b` 的 `RoomKit Filesystem Unix CI` 仍报告 failure，原因为基线 rustfmt 漂移（`crates/kb-service/src/cut/accept.rs` 等，合并前已在 PR #5 与基线 main 复现）；按 Owner 裁定 R-4=B 未扩大范围修复。**代码已合并，但不得将该项 CI 检查表述为通过**；应另立独立任务/PR 修复基线格式。
- 状态更新：本报告 §7.1.1 为合并前复核快照，合并完成后以本节为准；KB 0.1.2 已于 2027-01-01 获 Owner 批准为 Approved 0.1.2（DEV-决策-038 D38-1）；基线 rustfmt 独立修复按 D38-2 暂缓立项。
