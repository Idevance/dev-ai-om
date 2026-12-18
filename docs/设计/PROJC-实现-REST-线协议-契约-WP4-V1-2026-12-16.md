# ProjC \`implements\` REST 线协议契约 V1（WP-4）

- 日期：2026-12-16
- 状态：**Owner 已批准设计，仅限设计 — 2026-12-16；尚未授权实施**
- 规范仓库：\`Idevance/dev-ai-om\`
- 源码基线：\`Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42\`
- 依赖：Owner 已批准 D-1…D-5、P-1…P-5；WP-0…WP-3 设计契约。

> 仅限设计。不授权 API 实施、Rust 变更、OpenAPI 生成、网关路由变更、测试、部署或 PR/合并。

## 1. 目的与路由边界

本契约在现有 \`/v1/projc/relationships\` 命名空间下，增加 P-4 批准的 Project 范围 ProjC 关系接口。

| 方法 | 路由 | 用途 |
|---|---|---|
| POST | \`/v1/projc/relationships?project_id={uuid}\` | 创建关系草稿；支持 \`implements\` |
| GET | \`/v1/projc/relationships?project_id={uuid}\` | 列出 Project 关系 |
| GET | \`/v1/projc/relationships/{relationship_id}?project_id={uuid}\` | 读取单条关系及其当前修订版 |

不新增直接发布、批准、拒绝、确认或提交 version 的关系端点。正式化仍沿用现有 ProjC proposal → 人工审批 → ProjC version 发布链路。

## 2. 上下文与授权

### 2.1 必需的 Project 上下文

三个路由都要求 UUID 查询参数 \`project_id\`。缺失或格式错误时返回 \`400 bad_request\`。Handler 必须在读取关系行或解析任何目标之前，先执行现有 \`require_project_visible\` 检查。在固定源码基线中，该 helper 对不可见或不存在的 Project 都刻意返回 \`404 project not found\`；必须保留这种信息不披露行为，不能改为 403。

本契约保留 \`/v1/projc/objects\` 使用的现有 Project 上下文惯例。请求必须保留已认证调用方身份；不允许 TrustedHuman 冒充或服务身份替换。

### 2.2 \`implements\` 的 Product 选择

仅对 \`implements\` 增加可选查询参数 \`product_id={uuid}\`，作为显式 Product 上下文选择器：

- 如果 Project 恰好有一个有效 Product–Project 关联，可以在未提供时解析该唯一关联。
- 如果存在多个有效 Product 关联，则必须提供 \`product_id\`；否则返回 \`400 invalid_context\`。
- 如果提供了 \`product_id\`，它必须精确匹配当前认证 Tenant 下该 Project 的一条有效关联；否则返回与不可访问/不存在目标上下文相同的不披露响应 \`404 target_not_found\`。
- 如果不存在有效关联，返回 \`404 target_not_found\`。
- 服务端解析并持久化精确的 \`product_project_link_id\`；客户端永远不提供 link ID。
- 选择器本身不授予访问权。必须执行现有 Project 可见性检查和精确有效关联检查。
- 对非 \`implements\` 关系类型，\`product_id\` 无效，返回 \`400 invalid_request\`。

这样便能在 REST 边界落实 WP-2 的 \`InvalidContext\` 结果，而不选择第一个 Product 或扇出。

### 2.3 端点授权

源端点必须在已授权 Project 内解析，并属于合格的 Project Cognition 端点/修订版。对于 \`implements\`，目标必须通过 Product PC 类型化读取端口解析为 \`pc/feature_module\`，且修订版必须是精确的历史已发布 Product PC 修订版。Product 所有者和 Tenant 检查独立于 Project 可见性。不得将旧 Project 范围的 \`pc.*\` 查询作为 Product 回退。

如果 AI/service 调用方自身经过认证的 Project 授权允许创建草稿，则可以创建；但不能批准或发布，现有人工审批门禁保持不变。

## 3. 创建草稿请求

### 3.1 查询参数

| 参数 | 必需 | 含义 |
|---|---:|---|
| \`project_id\` | 是 | Project 所有者上下文 |
| \`product_id\` | 条件必需 | 当存在多个有效关联时，为 \`implements\` 显式选择 Product |

### 3.2 JSON body

\`\`\`json
{
  "relationship_type": "implements",
  "source": {
    "target_domain": "projc",
    "target_type": "repository_module",
    "target_id": "00000000-0000-0000-0000-000000000001",
    "target_revision_id": "00000000-0000-0000-0000-000000000002"
  },
  "target": {
    "target_domain": "pc",
    "target_type": "feature_module",
    "target_id": "00000000-0000-0000-0000-000000000003",
    "target_revision_id": "00000000-0000-0000-0000-000000000004"
  },
  "properties": {},
  "change_summary": "Connect repository module to the published product capability."
}
\`\`\`

规则：

- \`relationship_type\` 必填，且必须是有效的 ProjC 关系类型。
- \`source\` 和 \`target\` 是类型化 DomainRef；此 V1 \`implements\` 形式要求四个字段全部提供。
- 源 domain/type 必须是 \`projc/repository_module\`；目标 domain/type 必须是 \`pc/feature_module\`。
- 两个修订版 ID 都是精确固定值，不是“latest”别名。源修订版必须在 Project 的 ProjC 领域中有效；目标修订版必须属于某个已提交的 Product PC 已发布版本。
- \`properties\` 是对象，默认值为 \`{}\`。V1 各关系类型的属性 Schema 校验仍属于独立的字典/Schema 事项；非对象值必须拒绝。
- \`change_summary\` 可选、可为 null，长度限制为 2,000 个 Unicode 字符。
- 拒绝未知顶层字段，防止意外接受客户端所有的来源信息字段。
- body 中绝不接受 \`target_product_id\` 和 \`product_project_link_id\`。如果出现，返回 \`400 invalid_request\`。
- 服务端根据已解析目标和 Project 上下文推导 Product 及精确关联行；绝不信任调用方提供的来源信息。
- 非 \`implements\` 类型使用现有 ProjC 端点语义；禁止 Product 选择器和 Product 来源锚点。

## 4. 创建草稿响应

成功返回 \`201 Created\`：

\`\`\`json
{
  "relationship": {
    "relationship_id": "00000000-0000-0000-0000-000000000010",
    "project_id": "00000000-0000-0000-0000-000000000020",
    "relationship_type": "implements",
    "lifecycle_status": "draft",
    "source": {
      "target_domain": "projc",
      "target_type": "repository_module",
      "target_id": "00000000-0000-0000-0000-000000000001",
      "target_revision_id": "00000000-0000-0000-0000-000000000002"
    },
    "target": {
      "target_domain": "pc",
      "target_type": "feature_module",
      "target_id": "00000000-0000-0000-0000-000000000003",
      "target_revision_id": "00000000-0000-0000-0000-000000000004"
    },
    "revision": {
      "revision_id": "00000000-0000-0000-0000-000000000030",
      "revision_no": 1,
      "content_hash": "sha256:<lowercase-hex>"
    },
    "created_at": "2026-12-16T00:00:00Z"
  }
}
\`\`\`

响应默认不暴露内部关联行 ID。这些 ID 是服务端来源锚点，不是客户端可控制的关系语义。只有在单独批准的策略下，管理/调试视图才可以暴露它们。

## 5. 关系列表

### 5.1 查询参数

| 参数 | 必需 | 默认值/规则 |
|---|---:|---|
| \`project_id\` | 是 | UUID；查询前授权 |
| \`relationship_type\` | 否 | 精确类型键过滤 |
| \`lifecycle_status\` | 否 | 逗号分隔的白名单值：\`identity,draft,active,deprecated,superseded\` |
| \`source_object_id\` | 否 | UUID 过滤 |
| \`target_domain\` | 否 | 规范领域过滤，例如 \`pc\` |
| \`target_type\` | 否 | 精确目标类型过滤 |
| \`target_id\` | 否 | 精确目标对象 ID 过滤 |
| \`limit\` | 否 | 默认 50；最小 1；最大 100 |
| \`cursor\` | 否 | 上一响应返回的不透明 URL-safe cursor |

未知查询参数和格式错误的过滤条件返回 \`400 invalid_request\`。不允许 Product 全局列表；所有读取仍限定在 Project 范围内。

### 5.2 稳定排序与 cursor

按 \`created_at DESC, relationship_id DESC\` 排序。Cursor 绑定最后一条元组、Project ID、规范化过滤条件和 cursor 版本。Cursor 被篡改、过滤条件不匹配或编码无效时返回 \`400 invalid_cursor\`。Cursor 不是授权令牌；每一页都必须重新执行 Project 可见性检查。

### 5.3 响应

\`\`\`json
{
  "items": [
    {
      "relationship_id": "00000000-0000-0000-0000-000000000010",
      "relationship_type": "implements",
      "lifecycle_status": "active",
      "source": {"target_domain": "projc", "target_type": "repository_module", "target_id": "...", "target_revision_id": "..."},
      "target": {"target_domain": "pc", "target_type": "feature_module", "target_id": "...", "target_revision_id": "..."},
      "current_coverage_status": "covered",
      "created_at": "2026-12-16T00:00:00Z",
      "updated_at": "2026-12-16T00:00:00Z"
    }
  ],
  "page": {"limit": 50, "next_cursor": null}
}
\`\`\`

\`current_coverage_status\` 是派生读取模型字段，不是可变关系生命周期状态。V1 对 \`implements\` 的取值：

- \`covered\`：关联有效，且固定的目标修订版是当前已发布修订版；
- \`association_inactive\`：固定的关联行已撤回；
- \`target_superseded\`：同一 Product PC 对象有更新的修订版成为当前已发布修订版；
- \`target_unavailable\`：精确目标当前无法在其 owning Product PC 范围内解析，但不重写历史断言。

如果多个条件同时适用，优先级为 \`association_inactive\` → \`target_unavailable\` → \`target_superseded\` → \`covered\`；同时返回包含全部适用原因的 \`coverage_reasons\` 数组。Coverage 状态不会撤销历史断言的有效性。

## 6. 关系详情

\`GET /v1/projc/relationships/{relationship_id}?project_id={uuid}\` 返回身份行、当前修订版快照、生命周期状态、可用的 proposal/publication 引用，以及派生的当前 coverage。不得静默替换为最新目标修订版。关系缺失、跨 Project 或调用方不可访问时返回 \`404 relationship_not_found\`。

## 7. 稳定错误 envelope

所有非 2xx 响应使用：

\`\`\`json
{
  "error": {
    "code": "invalid_context",
    "message": "Select a Product context for this Project.",
    "request_id": "opaque-request-id"
  }
}
\`\`\`

不得暴露 SQL、表名、跨 Tenant 存在性、不可访问的 Product 名称、内部关联 ID 或 Resolver/存储细节。

| HTTP | Code | 含义 |
|---:|---|---|
| 400 | \`bad_request\` | 缺失/格式错误的 Project ID 或 JSON 格式错误 |
| 400 | \`invalid_request\` | 不支持的字段/过滤条件、端点形态错误、调用方提供来源信息 |
| 400 | \`invalid_context\` | 已授权 Project 有多个有效 Product 关联，但未选择 Product |
| 400 | \`invalid_cursor\` | Cursor 格式错误、被篡改或过滤条件不匹配 |
| 401 | \`unauthenticated\` | 缺失/无效认证 |
| 403 | \`forbidden\` | 资源可见，但操作要求人工专属门禁或其他明确授权拒绝 |
| 404 | \`project_not_found\` | Project 不存在或调用方不可见；保留 \`require_project_visible\` 的信息不披露语义 |
| 404 | \`relationship_not_found\` | 关系不存在或不属于该 Project 范围 |
| 404 | \`target_not_found\` | 目标/Product/关联不存在、不可访问、跨 Tenant，或要求有效 link 时已撤回 |
| 409 | \`revision_not_published\` | 精确 Product PC 修订版不属于任何已发布 Product version |
| 409 | \`source_revision_unavailable\` | 精确 ProjC 源修订版在 Project 范围内无效 |
| 409 | \`relationship_conflict\` | 有效身份重复，或生命周期/CAS 状态不兼容 |
| 409 | \`association_changed\` | 创建草稿时关联发生变化；刷新上下文后重试 |
| 422 | \`validation_failed\` | 请求格式正确，但违反关系类型端点规则 |
| 500 | \`internal_error\` | 意外故障；不返回内部细节 |

\`invalid_context\` 与 \`target_not_found\` 不同：只有在调用方已获准访问 Project，且在目标查询之前，才返回前者。对于不可访问的 Product/目标上下文，保留不披露信息的 404 行为。

## 8. 幂等与并发

- 草稿创建不会隐式幂等。有效身份重复时返回 409 \`relationship_conflict\`。
- 除非明确复用现有 ProjC write-operation 机制并在 WP-5/实施设计中规定其范围，否则不要引入客户端 idempotency key。
- 草稿在关联有效时创建，会记录精确关联 ID。如果关联之后撤回，草稿仍作为历史记录保留，但不能正式发布。
- 撤回后新建的 link 有新 ID；旧草稿/关系不会静默迁移到新 link。
- 草稿创建必须使用短事务，并在提交前重新验证关联。发布时的重新验证和串行化由 WP-5 规定。

## 9. 安全与审计

- 列表/详情/创建的目标解析之前，先执行 Project 可见性授权。
- Product ID 只是上下文选择器；服务端必须验证 Tenant 和有效关联。
- 绝不信任客户端提供的 Product 或 link 来源信息。
- 保留已认证调用方和审计主体。草稿创建记录调用方真实身份。
- AI/service 调用方可以创建草稿；只有现有获授权的人类审批/发布流程可以正式化。
- 不新增 Product 全局读取 API，也不通过这些路由改变 Product PC 读取 ACL。

## 10. 有源码依据的兼容性说明

对固定基线的静态源码审查确认：

- \`apps/pm-api/src/support.rs::require_project_visible\` 对不可见和不存在的 Project 都映射为 \`404 project not found\`；新稳定 envelope 必须将其保留为 \`404 project_not_found\`，而不是 403。
- \`apps/pm-api/src/knowledge_services.rs\` 当前只挂载 \`/v1/projc/objects\` 和详情路由；要求 \`project_id\` 并调用 \`require_project_visible\`。
- 现有 ProjC 错误映射区分 NotFound、Forbidden、Invalid 和 Conflict，但当前返回文本风格错误，而不是本文定义的稳定 envelope。
- 当前列表端点返回不带分页的 \`{items: [...]}\`。Cursor 分页是新契约要求，不代表现有行为。
- 现有 \`/v1/pm/projc/proposals/{proposal_id}/decide\` 仍是独立决策路由；本 WP 不增加替代审批路由。

## 11. 验收清单

1. 所有路由都要求 \`project_id\`；资源查询前执行可见性拒绝。
2. 单个有效 Product 关联可唯一解析；多个关联要求显式 \`product_id\`。
3. 显式 Product 选择器必须针对精确有效的同 Tenant Project link 验证；link ID 始终由服务端推导。
4. 请求尝试提交 \`target_product_id\` 或 \`product_project_link_id\` 时必须拒绝。
5. \`implements\` 源/目标领域和类型必须精确为 \`projc/repository_module\` 与 \`pc/feature_module\`。
6. 目标修订版必须精确且已正式发布；仅有草稿修订版时返回 409。
7. 创建返回 201，且只创建草稿；不能发布或批准。
8. 列表分页排序稳定，cursor 绑定 Project 和过滤条件，且每页都重新授权。
9. 详情/列表不得重定向旧目标修订版；coverage 状态是派生值。
10. 不可访问和不存在的目标/Product 上下文都表现为无法区分的 404。
11. AI/service 草稿创建保留调用方身份；人工审批门禁保持不变。
12. 所有错误使用稳定 envelope 和机器码。

## 12. 工作边界

WP-4 是 Owner 已批准的 REST 线协议设计基线。它不会修改现有路由、实现 cursor 分页、修改错误映射器、增加网关规则或创建测试。所有实施和测试工作仍需单独授权。

## 13. Owner 批准（2026-12-16）

Owner 批准 WP-4 作为 V1 REST 线协议设计基线，包括 Project 可见性检查顺序和信息不披露、显式 Product 上下文选择、服务端推导的 Product–Project link 来源信息、精确端点修订版固定值、cursor 分页、派生 coverage、稳定错误 envelope，以及现有仅限人类的正式化边界。

该批准仅限设计，不授权 API/Rust/OpenAPI/网关变更、测试、部署、PR 创建或合并。若发现与固定源码基线存在实施差异，必须提出协调审查，不得静默修改本契约。
