# IVP-KB-SERVICE-001 — AI-PM ↔ KB 服务只读读取线路契约

- 状态：**草稿（Draft 0.1.0）** — 登记 `Idevance/congition` `kb-service` 现有只读面（Cognition Explorer V0.2 候选 KB 竖切片）的线路事实；**未经独立评审，不构成批准、不构成实现授权，不改变任何现有行为**
- 版本：`0.1.0`
- 创建/更新日期：`2026-12-31`
- 提供方负责人：KB 服务 = `Idevance/congition`（`crates/kb-service`）
- 消费方负责人：AI-PM = `Idevance/ai-pm`（Goal-chat 上下文供给层 / Cognition Explorer BFF）；具体责任人 TBD
- 协议类型：API（HTTP/GET 只读请求/响应）
- 传输方式/绑定：HTTP/1.1（及以上），JSON（UTF-8）；无流式、无推送
- 参与程序：`Idevance/congition` 的 `kb-service`；`Idevance/ai-pm`（读取调用方）
- 规范机器可读模式：TBD
- 相关决策/需求/任务：[DEV-决策-037](../docs/开发/决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md)；`IV-ACCESS-001` 修订 1（R1-1 的 KB 范围为「Product 范围 ∪ 关联 Project 范围」）；[IVP-PC-SERVICE-001](IVP-PC-SERVICE-001.md)（基线形状）；`IVP-AI-PM-KB-CUT-001`（写侧）
- 来源基线（起草时实读）：`Idevance/congition` main `f2172a7`，`crates/kb-service/src/read.rs`（588 行）、`auth.rs`、`frontmatter.rs`

## 1. 目的与边界

- **解决的问题：** AI-PM 以服务间通道只读 KB Document。
- **范围内（两个 GET 操作）：** Document 列举（分页）、Document 详情（含正文）。
- **范围外：** 写入/CUT（`IVP-AI-PM-KB-CUT-001`）；**全文检索/搜索（现状未实现**，`read.rs` 只有 list + get，Q-2）；`INDEX.md` 导航读取（重建产物，不替代正文，不作为接口）；用户级授权（在 AI-PM 侧，见 §6）。
- **领域对象负责人：** KB Document（front matter + Markdown 正文）与修订 = KB 服务；线路语义 = KB 服务提供方。
- **权威事实来源：** `Idevance/congition` 代码现状 + 本记录；KB V1 基线「唯一知识对象是 Document」。

## 2. 参与方与信任边界

同 `IVP-PC-SERVICE-001` §2 的通用条款。KB 差异：

- **KB 是单仓单 Workspace。** 所有 Document 位于同一个 KB 仓库（`documents/**/*.md`）；**没有 Product/Project 级锚点**，因此 `tenant_id` 仅是可选范围校验参数，服务端不做 Product/Project 过滤。
- **KB 范围裁剪必须在 AI-PM 侧完成**（`IV-ACCESS-001` 修订 1 R1-1：Product 范围 ∪ 关联 Project 范围）。KB 服务现状不提供按 Product/Project 归属过滤的能力（Q-1）。
- **Document 身份是 front matter `id`，不是路径。** `{document_id}` 经安全标识符校验后，通过扫描解析 front matter 解析，**从不拼接为文件路径**；重复 id → 500。
- 授权责任在 AI-PM（R1-7）。

## 3. 交互生命周期

同 `IVP-PC-SERVICE-001` §3（同步 GET、无状态、幂等、无副作用）。

## 4. 传输方式与端点

| 操作 | 方法与路由 | 查询参数 |
|---|---|---|
| Document 列举 | `GET /v1/kb/documents` | `limit`（默认 50，上限 200）、`cursor`、`tenant_id` |
| Document 详情 | `GET /v1/kb/documents/{document_id}` | 仅 `tenant_id` |

- 非 GET → 405 `METHOD_NOT_ALLOWED`；未知查询参数 → 400。
- `document_id`：非空、≤128 字节、安全标识符（`[A-Za-z0-9_-]` 类），否则 400。

## 5. 线路契约

### 5.1 响应模式（现状）

**Document 列举 `200`：**

| 字段 | 类型 | 语义 |
|---|---|---|
| `documents` | array | 摘要：`id, title, summary, tags, keywords, path, revision` |
| `next_cursor` | string \| null | 下一页游标（进程内密封，Q-5） |
| `unreadable` | string[] | 现状恒为空 |
| `scan_truncated` | boolean | 扫描被截断标记 |

**Document 详情 `200`：**

| 字段 | 类型 | 语义 |
|---|---|---|
| `document` | object | `id, title, summary, tags, keywords, path, revision, body_markdown` |

- 未找到 → 404 `DOCUMENT_NOT_FOUND`；重复 id → 500 `INTERNAL_ERROR`。
- 正文读取直接来自 Markdown 证据（KB V1：INDEX.md 是可重建导航索引，不替代正文）。

### 5.2 标识符与时间戳

- `document_id`：front matter `id`（稳定标识）；`path` 为仓库内相对路径。
- `revision`：cognition-fs 文件修订标识（非 commit，Q-3）。
- KB Document 现状不返回 `created_at`/`updated_at`（摘要与详情均无）；需要内容时间时以 Git 历史为准（Q-6）。

### 5.3 示例

```json
// GET /v1/kb/documents?limit=2
{ "documents": [ { "id": "kb-doc-001", "title": "…", "summary": "…",
                   "tags": ["…"], "keywords": ["…"], "path": "documents/…/kb-doc-001.md",
                   "revision": "r-…" } ],
  "next_cursor": null, "unreadable": [], "scan_truncated": false }

// GET /v1/kb/documents/kb-doc-001
{ "document": { "id": "kb-doc-001", "title": "…", "summary": "…", "tags": [],
                "keywords": [], "path": "documents/…/kb-doc-001.md",
                "revision": "r-…", "body_markdown": "# …" } }
```

## 6. 身份、权威性与权限

同 `IVP-PC-SERVICE-001` §6（Service JWT 允许名单 + 精确 `aud` + 可选 `tenant_id`；无用户级授权）。KB 特有：

- **无 Product/Project 维度**：服务端无法按 Product–Project 关联过滤；AI-PM 必须自行按 R1-1 裁剪结果集（Q-1）。
- 跨 tenant 一律拒绝（`tenant_id` 不在允许范围 → 403）。

## 7. 错误与拒绝行为

同 `IVP-PC-SERVICE-001` §7，另加：

| 错误码 | 传输状态 | 含义 | 可重试 |
|---|---|---|---:|
| `DOCUMENT_NOT_FOUND` | 404 | Document 不在 KB 仓库 | 否 |
| `NOT_FOUND` | 404 | 未知路由 | 否 |
| `VALIDATION_FAILED` | 400 | 非法 `document_id`、非法游标/limit、未知参数 | 否 |

错误封装：`{"error":{"code","message","retryable":false}}`。

## 8. 截止时间、重试与幂等性

同 `IVP-PC-SERVICE-001` §8。KB Workspace 进程内缓存（单实例）；游标按该 Workspace 密封，跨重启/副本不可复用。

## 9. 顺序与状态机

无状态。列举顺序为 glob 扫描顺序（`documents/**/*.md`），不承诺稳定排序（Q-6）。

## 10. 版本与兼容性

同 `IVP-PC-SERVICE-001` §10（`/v1` 前缀）。

## 11. 与其它协议的关系

| 协议 | 关系 |
|---|---|
| `IVP-AI-PM-KB-CUT-001` | 写侧 CUT 线路；本记录仅读侧 |
| `IVP-PC-SERVICE-001` | 基线形状；本记录复用其通用条款 |
| `IVP-PROJC-SERVICE-001` | 同形只读线路 |

## 12. 守卫与不变量

1. GET-only；非 GET → 405。
2. 只读面不返回写入/批准/发布/CUT 能力。
3. 未知查询参数 → 400；`document_id` 不拼接为路径。
4. 重复 id 视为数据错误（500），不静默择一。
5. 先认证、再 tenant、再路由。

## 13. 未决问题

| 编号 | 问题 | 处置建议 | 阻塞批准？ |
|---|---|---|---:|
| Q-1 | KB 无 Product/Project 归属维度，无法在 provider 侧按 R1-1 裁剪 | 首期由 AI-PM 侧按 manifest 归属过滤；provider 是否补归属字段另立任务（与产品/项目范围并集语义须先定案） | 否（但须记录结论） |
| Q-2 | 无检索/搜索端点（Explorer 逻辑能力 §3.1 要求 Document search） | 首期以列举 + 详情组合；search 另立任务 | 否 |
| Q-3 | `revision` 与 Git commit 映射未定义 | 提供方补充说明 | 否 |
| Q-4 | 无 `created_at`/`updated_at` 字段 | 内容时间以 Git 历史为准；或 provider 补充 | 否 |
| Q-5 | 游标进程内密封 | 调用方单次调用消费完分页 | 否 |
| Q-6 | 排序稳定性未承诺 | 提供方定义排序键 | 否 |
| Q-7 | 用户级委托（同 PC Q-1） | 另立协议修订 | 否 |
| Q-8 | 审计通道未定义 | 以 AI-PM Context Manifest 为准 | 否 |

## 14. 状态与批准记录

| 日期 | 事件 | 说明 |
|---|---|---|
| 2026-12-31 | 起草（Draft 0.1.0） | 按 `congition` main `f2172a7` 实读登记；未评审、未批准 |
