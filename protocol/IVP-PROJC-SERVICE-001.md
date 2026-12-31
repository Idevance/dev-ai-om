# IVP-PROJC-SERVICE-001 — AI-PM ↔ ProjC 服务只读读取线路契约

- 状态：**草稿（Draft 0.1.0）** — 登记 `Idevance/congition` `projc-service` 现有只读面（Cognition Explorer V0.2 候选 ProjC 竖切片）的线路事实；**未经独立评审，不构成批准、不构成实现授权，不改变任何现有行为**
- 版本：`0.1.0`
- 创建/更新日期：`2026-12-31`
- 提供方负责人：ProjC 服务 = `Idevance/congition`（`crates/projc-service`）
- 消费方负责人：AI-PM = `Idevance/ai-pm`（Goal-chat 上下文供给层 / Cognition Explorer BFF）；具体责任人 TBD
- 协议类型：API（HTTP/GET 只读请求/响应）
- 传输方式/绑定：HTTP/1.1（及以上），JSON（UTF-8）；无流式、无推送
- 参与程序：`Idevance/congition` 的 `projc-service`；`Idevance/ai-pm`（读取调用方）
- 规范机器可读模式：TBD
- 相关决策/需求/任务：[DEV-决策-037](../docs/开发/决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md)；`IV-ACCESS-001` 修订 1；[IVP-PC-SERVICE-001](IVP-PC-SERVICE-001.md)（基线形状，本记录复用其 §2、§3、§6–§12 的通用条款）；`IVP-AI-PM-PROJC-CUT-001`（写侧）
- 来源基线（起草时实读）：`Idevance/congition` main `f2172a7`，`crates/projc-service/src/read.rs`（559 行）、`auth.rs`、`topo/`、`identity`

## 1. 目的与边界

- **解决的问题：** AI-PM 以服务间通道只读 ProjC 的 Project 技术认知对象。
- **范围内（三个 GET 操作）：** 项目列举、对象列举（分页）、对象详情。
- **范围外：** 写入/CUT（`IVP-AI-PM-PROJC-CUT-001`）；关系图与关系读取（**现状未实现**，`read.rs` 模块头明示 Relations 不在本切片）；代码仓库文件读取（**现状未实现**，Q-4）；跨 Project 聚合；用户级授权（在 AI-PM 侧，见 §6）。
- **领域对象负责人：** ProjC 内容（对象、修订、来源证据）= ProjC 服务；线路语义 = ProjC 服务提供方。
- **权威事实来源：** `Idevance/congition` 代码现状 + 本记录。

## 2. 参与方与信任边界

同 `IVP-PC-SERVICE-001` §2 的通用条款。ProjC 差异：

- **作用域单位是 Project（不是 Product 锚点）。** 读取按 `project_id` 作用域；`project_id` 取平台 Project 身份的小写磁盘形式（O-2）；**大写或不安全 id 显式拒绝（400），不静默映射**；格式合法但不存在的 Project → 404 `PROJECT_NOT_FOUND`（读取永不创建目录）。
- 授权责任仍在 AI-PM（`IV-ACCESS-001` 修订 1 R1-7）；ProjC 服务只校验 Service JWT + 可选 `tenant_id` 范围。
- `project_id` 是选择器不是授权；AI-PM 必须先按 Product–Project association 过滤后调用。

## 3. 交互生命周期

同 `IVP-PC-SERVICE-001` §3（同步 GET、无状态、幂等、无副作用）。

## 4. 传输方式与端点

| 操作 | 方法与路由 | 查询参数 |
|---|---|---|
| 项目列举 | `GET /v1/projc/projects` | 仅 `tenant_id` |
| 对象列举 | `GET /v1/projc/projects/{project_id}/objects` | `limit`（默认 50，上限 200）、`cursor`、`tenant_id` |
| 对象详情 | `GET /v1/projc/projects/{project_id}/objects/{object_id}` | 仅 `tenant_id` |

- 非 GET → 405 `METHOD_NOT_ALLOWED`；未知查询参数 → 400。
- `object_id` 须为合法 ProjC ULID（`identity::normalize_object_id`），否则 400。

## 5. 线路契约

### 5.1 响应模式（现状）

**项目列举 `200`：**

| 字段 | 类型 | 语义 |
|---|---|---|
| `projects` | array | 元素 `{ project_id: string }`（磁盘上存在的 Project 目录名） |

**对象列举 `200`：**

| 字段 | 类型 | 语义 |
|---|---|---|
| `project_id` | string | 回显（小写形式） |
| `objects` | array | 摘要：`id, type, title, summary, created_at, updated_at, revision` |
| `next_cursor` | string \| null | 下一页游标（进程内密封，Q-5） |
| `unreadable` | string[] | 现状恒为空（遇非 `.md` 或解析失败直接 500） |

**对象详情 `200`：**

| 字段 | 类型 | 语义 |
|---|---|---|
| `project_id` | string | 回显 |
| `object` | object | `id, type, project_id, title, summary, created_at, updated_at, evidence_commit (string\|null), path, revision, spec, body_markdown` |

- `type` 为 ProjC 对象类型（`doc.object_type`）；`spec` 为对象结构字段（JSON）；`path` 为仓库相对路径；`revision` 为文件内容修订标识（非 commit）。

### 5.2 标识符与时间戳

- `project_id`：小写 Project 身份；大写/不安全 → 400。
- `object_id`：ProjC ULID。
- `evidence_commit`：对象声明的来源 commit（可空）；`revision` 为 cognition-fs 修订（Q-3 同 PC）。
- 时间语义同 `IVP-PC-SERVICE-001` §5.3。

### 5.3 示例

```json
// GET /v1/projc/projects
{ "projects": [ { "project_id": "proj-1" } ] }

// GET /v1/projc/projects/proj-1/objects/01JABC...
{ "project_id": "proj-1",
  "object": { "id": "01JABC…", "type": "…", "project_id": "proj-1", "title": "…",
              "summary": "…", "created_at": "…", "updated_at": "…",
              "evidence_commit": "…", "path": "projects/proj-1/objects/….md",
              "revision": "r-…", "spec": {}, "body_markdown": "…" } }
```

## 6. 身份、权威性与权限

同 `IVP-PC-SERVICE-001` §6（Service JWT 允许名单 + 精确 `aud` + 可选 `tenant_id`；无用户级授权）。ProjC 特有：

- 作用范围 = 单个 Project 目录；无 Product 级锚点概念。
- 跨 Project 授权必须由 AI-PM 在调用前按 `IV-ACCESS-001` 修订 1 R1-1 判定。

## 7. 错误与拒绝行为

同 `IVP-PC-SERVICE-001` §7，另加：

| 错误码 | 传输状态 | 含义 | 可重试 |
|---|---|---|---:|
| `PROJECT_NOT_FOUND` | 404 | 格式合法但 Project 目录不存在 | 否 |
| `OBJECT_NOT_FOUND` | 404 | 对象不存在 | 否 |
| `NOT_FOUND` | 404 | 未知路由 | 否 |
| `VALIDATION_FAILED` | 400 | 非法 `project_id`（大写/不安全）、非法 ULID、未知参数 | 否 |

错误封装：`{"error":{"code","message","retryable":false}}`。

## 8. 截止时间、重试与幂等性

同 `IVP-PC-SERVICE-001` §8。游标按 Project Workspace 进程内密封，跨副本/重启不可复用。

## 9. 顺序与状态机

无状态。列表顺序由存储层决定，不承诺稳定排序（Q-6）。

## 10. 版本与兼容性

同 `IVP-PC-SERVICE-001` §10（`/v1` 前缀）。

## 11. 与其它协议的关系

| 协议 | 关系 |
|---|---|
| `IVP-AI-PM-PROJC-CUT-001` | 写侧 CUT 线路；本记录仅读侧 |
| `IVP-PC-SERVICE-001` | 基线形状；本记录复用其通用条款 |
| `IVP-KB-SERVICE-001` | 同形只读线路 |

## 12. 守卫与不变量

1. GET-only；非 GET → 405。
2. 只读面不返回写入/批准/发布/CUT 能力。
3. 未知查询参数 → 400；`project_id` 大写或含路径段 → 400，不静默规范化。
4. 读取永不创建 Project 目录（不存在 → 404）。
5. 先认证、再 tenant、再路由。

## 13. 未决问题

| 编号 | 问题 | 处置建议 | 阻塞批准？ |
|---|---|---|---:|
| Q-1 | 用户级委托/on-behalf-of（同 PC Q-1） | 另立协议修订 | 否 |
| Q-2 | 无检索/过滤（无按 `type`/关键词搜索） | 首期 list + detail；provider 补能力另立任务 | 否 |
| Q-3 | `revision` 与 Git commit 映射（同 PC Q-3） | 提供方补充说明 | 否 |
| Q-4 | 无代码仓库文件读取端点（R1-3 需要） | 归 DEV-决策-037 OD-3 归属裁决（ProjC 证据契约是候选权威） | 否 |
| Q-5 | 游标进程内密封 | 调用方单次调用消费完分页 | 否 |
| Q-6 | 排序稳定性未承诺 | 提供方定义排序键 | 否 |
| Q-7 | 关系图读取不在切片内 | 另立任务/协议增量 | 否 |
| Q-8 | 审计通道未定义 | 以 AI-PM Context Manifest 为准 | 否 |

## 14. 状态与批准记录

| 日期 | 事件 | 说明 |
|---|---|---|
| 2026-12-31 | 起草（Draft 0.1.0） | 按 `congition` main `f2172a7` 实读登记；未评审、未批准 |
