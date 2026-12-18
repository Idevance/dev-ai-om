# PC↔ProjC \`implements\` 物理/API 契约 — 设计就绪审查 V1

- 日期：2026-12-16
- 状态：**Owner 已批准设计方向 — 物理/API 契约定稿进行中；实施仍被阻止**
- 逻辑契约：Owner 已批准 D-1 至 D-5（2026-12-16）
- 源码仓库：\`Idevance/ai-pm\`
- 源码基线：\`master@f040e94126f29132b48e8d1fde293a328c12ec42\`
- 文档权威仓库：\`Idevance/dev-ai-om\`
- 实施权威仓库：\`Idevance/ai-pm\`

> 本文将已批准的逻辑契约推进到物理/API 设计分析阶段。它不是最终 DDL/API 规范，也不授权代码、Schema、迁移、测试、回填、历史迁移、切换或部署。本文记录已核验的源码事实、已批准的设计方向、剩余设计依赖和实施边界。

## 1. 执行摘要

**结果：P-1 至 P-5 已批准；设计方向已接受。但详细物理/API 规范仍有明确的上游模型和协议依赖，因此实施仍被阻止。**

中央逻辑契约本身一致，但当前 AI-PM 物理模型尚未包含 Resolver 可以安全加载的 Product 范围 PC 目标：

1. 在固定的当前 AI-PM 迁移链中，\`pc.cognition_object\`、\`pc.cognition_revision\` 和 \`pc.cognition_version\` 都带有 \`project_id\`，属于 Project 范围；当前 PC Schema 中不存在 Product 范围的 PC 对象表，也不存在 \`product_id\` 所有者锚点。
2. Owner 决策 P-1 现已选择独立 Product PC 物理命名空间方向（F1；暂定为 \`pcprod.*\`），同时将现有 Project 范围的 \`pc.*\` 保留为 PC-J/旧版数据。精确 Schema/表布局和详细 PC-P 模型仍待定稿。P4-03 更广泛的 DR-02 协议领域选择（PC-P 与 PC-J 的 DomainRef 路由）是另一项未解决决策，不能从 P-1 推断。
3. 现有 ProjC \`implements\` 服务会验证 ProjC 源端点，但不会解析 Product PC 目标或有效的 Product–Project 关联。
4. ProjC 关系草稿创建已有应用服务，但当前 ProjC Router 中没有 REST 关系创建/列表/详情路由；已暴露的 ProjC REST 接口只有对象浏览和 proposal 决策。
5. ProjC 发布事务会消费已批准的 proposal 成员，但不会在正式发布时重新解析外部 PC 端点或重新验证 Product–Project 关联。

因此，**不要让新的 Resolver 指向现有的 \`pc.cognition_object\` 表**：在此基线中，该表归 Project 所有。这样做会重新引入已批准逻辑契约所禁止的 Project-ID/Product-ID 替换和多 Product 歧义。

## 2. 已核验的当前源码事实

以下所有源码事实均依据 \`Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42\` 检查；审查期间已确认它是仓库的 \`master\` HEAD。

### 2.1 Product PC 在物理层面尚未归 Product 所有

- \`migrations/0001_baseline.sql\`：\`pc.cognition_object\`、\`pc.cognition_revision\` 和 \`pc.cognition_version\` 都包含 \`project_id\`；\`pc.cognition_object\` 没有 \`product_id\`。
- 仓库此前的 P4-03 代码证据审计记录了完整迁移 grep 结果：现有 \`pc.*\` Schema 中 \`product_id\` 列数量为零，并说明当前 PC 范围仅为 Project。
- 中央文档 [Product 范围 PC 数据模型 V1](PRODUCT-SCOPED-PC-DATA-MODEL-V1.md) 是拟议的逻辑模型。其头部声明：**PC-PROD-01 范围边界已批准；详细模型尚未获得 Owner 批准**。文档明确说明它不是物理 DDL、API 契约、迁移或实施授权。
- AI-PM 的 P4-03 所有权边界设计此前比较了 F1（独立 Product PC Schema，例如 \`pcprod.*\`）和 F2（在现有 \`pc.*\` 表中添加互斥的 \`product_id\` 所有者锚点）；该草案将 F1 标为偏好方向。这不是已批准的物理选择。

**设计影响：**在指定任何可执行 Product 目标查询或 FK 之前，必须定稿 Product PC 物理命名空间和所有者键设计。Resolver 必须依赖类型化 Product PC 读取端口/适配器，不能将旧的 Project 范围 \`pc.*\` 表硬编码为 Product 权威。

### 2.2 Product–Project 关联已经是持久化生命周期行

已核验的当前物理/服务行为：

- \`migrations/0038_org_model_phase1.sql\` 创建 \`core.product_project_link\`，包含稳定的 \`id\`、\`product_id\`、\`project_id\`、\`tenant_id\`、\`created_by\`、\`created_at\`。
- \`migrations/0047_product_link_withdraw.sql\` 增加 \`withdrawn_by\` 和 \`withdrawn_at\`，并将成对唯一约束替换为部分唯一索引 \`uq_product_project_link_active(product_id, project_id) WHERE withdrawn_at IS NULL\`。撤回后重新关联会创建新行/新 ID。
- \`migrations/0063_team_project_ownership.sql\` 为 link 增加指向 \`core.product(tenant_id,id)\` 和 \`core.project(tenant_id,id)\` 的复合 Tenant FK。
- \`product::end_product_link\` 使用 \`FOR UPDATE\` 选择 link 行，检查 trusted-human/Team 权限，更新 \`withdrawn_at/withdrawn_by\`，在一个事务中写入审计并提交。
- \`product::create_product_link\` 锁定 Product 行，要求 Project 属于同一 Tenant/同一 owning Team，要求调用方是 trusted human 且为有效 Team Member，然后插入新 link 行。该 link 被明确规定为非授权凭据。

**设计影响：**link 行的 \`id\` 是关联实例身份。仅有 \`(product_id, project_id)\` 不足以证明历史来源，因为关联可能先撤回，再重新创建。

### 2.3 现有 ProjC 关系持久化与 Resolver

- \`migrations/0026_projc_formal_chain.sql\` 定义 \`projc.relationship\` 和 \`projc.relationship_revision\`。跨领域端点存储为 \`ext_domain/type/id/revision_id\` 文本字段。\`migrations/0037_projc_foreign_keys.sql\` 随后增加 79 条 FK 边，包括 ProjC 到 \`core.*\` 的所有权/主体引用以及 ProjC 内部对象/修订版闭包；它没有为外部 Product PC 端点或 Product–Project 关联增加 FK。
- 已种入的 \`implements\` 关系从 \`repository_module\` 指向 \`pc.feature_module\`，且 \`owner_domain='project_cognition'\`。关系权威和端点所有者是不同概念。
- \`uq_projc_relationship_identity\` 当前按 tenant、Project、类型和源/目标端点身份，为有效身份建立唯一约束；它不包含 Product–Project 关联实例。
- \`projc::create_relationship_draft\` 会解析 ProjC 本地对象和修订版。对于外部目标，它会检查领域通道，并仅对选定领域强制要求修订版；没有 Product PC 分支，也没有 Product–Project link 检查。
- 因此，当前外部 \`pc\` 目标只通过通道/类型层检查；尚未证明它是 Product 所有的对象或已发布 Product 修订版。

### 2.4 正式发布当前不会闭环外部端点

- \`projc::publish_version\` 会将已批准的 ProjC proposal 发布为完整的 Project 范围 cognition version。
- 其当前锁顺序在代码中记录为：Project advisory lock → write-operation/idempotency → proposal \`FOR UPDATE\` → approval \`FOR UPDATE\` 和哈希重验证 → human/A3 门禁 → 成员/快照构建 → version/member 写入 → 闭包检查 → audit/outbox。
- 发布实现读取关系身份/修订版成员 ID，但不会调用 \`resolve_endpoint\`，也没有 \`target_ext_*\` 查询。因此，在正式发布边界不会重新验证 Product PC 目标和关联。
- 当前 \`confirmed_at\` 在授权调用之前、发布事务开始之前就已读取。对于新批准的断言时间规则——锁等待和最终验证必须计入——这不是可靠实现。

### 2.5 当前 REST 接口面

- \`apps/pm-api/src/knowledge_services.rs\` 暴露 \`GET /v1/projc/objects\`、\`GET /v1/projc/objects/{object_id}\` 和 \`POST /v1/pm/projc/proposals/{proposal_id}/decide\`（使用 \`project_id\` 查询上下文）。
- 当前没有 REST 路由创建、列出或读取 ProjC 关系记录。此基线中的应用层 \`create_relationship_draft\` 服务不是公开 HTTP 路由。
- Product link 路由已经存在：\`GET/POST /v1/pm/products/{product_id}/links\` 和 \`POST /v1/pm/product-links/{link_id}/end\`。

## 3. 必需的逻辑到物理映射

以下映射方向已通过 P-1 至 P-5 在边界层面获批。精确表名、约束、Product PC 版本成员 Schema 和协议领域路由仍是设计依赖；不得将这些逻辑端口名称视为已实现符号。

| 逻辑概念 | 物理来源/目标 | 要求 |
|---|---|---|
| ProjC 源端点 | \`projc.cognition_object\` + \`projc.cognition_revision\` | 在 owning Project 中解析；要求 \`repository_module\`；精确修订版属于精确对象和 Project |
| Product PC 目标 | **未来获批的 Product 范围 PC 存储/读取端口** | 必须解析精确 \`feature_module\`；从已加载对象推导 \`product_id\`；绝不接受调用方提供的 Product ID 作为证明 |
| Product 修订版发布 | 未来 Product PC 已发布版本成员关系 | 精确目标修订版必须属于至少一个正式发布的 Product 版本 |
| Product–Project 关联 | \`core.product_project_link\` | 草稿验证和正式发布时都要求有效行；Tenant 和 owning Team 相同 |
| 关联来源信息 | 稳定的 \`core.product_project_link.id\` | 在 ProjC 断言修订版中固定精确关联实例 |
| 正式断言时间 | 首个包含精确关系修订版的已发布 ProjC version | 从最早成功发布的 ProjC version membership 推导；草稿创建时间另行保留 |

Resolver 应表达为面向领域的 Product PC 读取端口，例如：

- \`resolve_product_feature_module(tenant_id, object_id)\` → 服务端推导的 Product owner、对象类型、生命周期和 owning Team。
- \`resolve_published_product_revision(tenant_id, product_id, object_id, revision_id)\` → 精确、绑定对象的 Product 修订版，以及其属于已发布 Product version 的证明。
- \`current_published_product_revision(tenant_id, product_id, object_id)\` → coverage 投影使用的当前已发布 head。

这些是逻辑端口契约，不是已批准的 Rust 名称或当前实现。

## 4. 建议的 ProjC 断言存储变更

### 4.1 固定关联实例，而不只是 Product/Project 配对

建议在 ProjC 关系身份和不可变关系修订版快照上增加可空类型化字段：

- \`product_project_link_id\`（UUID；\`implements\` 必填，其他无关 ProjC 关系类型为空）。

理由：

1. 它标识断言正式发布时处于有效状态的精确关联实例。
2. 撤回后重新关联会产生不同 ID；旧断言仍绑定到已撤回的关联，不会仅因配对再次关联就变为当前状态。
3. 它为发布提供可锁定的具体行 ID，而不是依赖可能绑定到替换 link 的配对查询。
4. 它允许 \`implements\` 的有效关系身份唯一性规则将关联实例纳入其中，因此重新关联后可以创建新断言，而无需重写旧关系的历史修订版。
5. 关系修订版哈希必须包含此关联 ID。当前 ProjC 迁移没有为 \`projc.relationship_revision\` 建立专用不可变触发器（已实施的 GAP-37 guard 保护 \`cognition_revision\` 和 \`version_member\`；关系 guard 工作明确不在该批次范围内）。尽管当前服务路径只插入 revision 1，且没有 update/delete writer，但在实施验收加入明确的数据库不可变 guard 和负向 UPDATE/DELETE 探测之前，不能将新的关联快照视为防篡改。

ProjC 并不是零 FK Schema：迁移 0037 已建立指向 \`core.*\` 和 ProjC 内部聚合的 Tenant 安全 FK 模式。外部 Product PC 端点仍由文本承载，且没有目标 FK。因此，新增指向 \`core.product_project_link\` 的窄范围 FK 是可行物理选项，并非新创的跨 Schema 惯例；最终设计必须决定是否在 link 上增加类似 \`(tenant_id, project_id, product_id, id)\` 的复合候选键，并在 ProjC 断言上增加匹配的复合 FK。任何此类 FK 都必须采用 NO ACTION/RESTRICT（绝不能级联删除历史 ProjC 断言）。无论是否增加 FK，应用 Resolver 都必须一起验证 tenant、Product、Project 和精确 link ID，并在共享行锁下重新验证 \`withdrawn_at IS NULL\`。

### 4.2 重新关联后的身份唯一性

当前 \`uq_projc_relationship_identity\` 不包含关联 ID，并将相同端点的有效 \`implements\` 断言视为相同身份。由于撤回不得重写旧的已发布关系历史，重新关联后需要新的断言身份。

建议的索引语义：

- \`implements\`：有效唯一性键除 tenant、Project、关系类型、源身份和目标 Product PC 身份外，还包含 \`product_project_link_id\`。
- 非 \`implements\` 关系类型保留现有身份语义。
- 旧关系仍可作为历史查询，并继续固定到旧关联 ID。
- 新 link 实例允许创建新断言；它不会重新激活旧断言。

精确的部分索引 DDL、表达式形式和重复项策略仍需 Schema 审查。

## 5. 草稿创建与正式发布协议

### 5.1 草稿创建

1. 认证调用方，并从可信上下文推导 tenant。
2. 解析 owning Project，并要求 Project 可见性/ProjC 写入权限。
3. 解析源 \`repository_module\` 和精确源修订版。
4. 使用获批的 Product PC 读取端口解析目标；要求目标类型为 \`feature_module\`。
5. 从已加载的 PC 对象/Product 聚合推导 Product ID、tenant 和 owning Team。
6. 为推导出的 Product + 源 Project 精确解析一条有效的 \`core.product_project_link\` 行；验证 tenant 和 owning Team。
7. 将 \`product_project_link_id\` 和精确目标 PC 修订版存入 ProjC 关系身份/修订版快照。
8. 不修改 Product PC，也不通过 link 授予可见性。
9. 草稿阶段验证仅用于预先检查：正式发布必须重复所有可变资格检查。

### 5.2 正式 ProjC 发布

已批准的 D-2/D-3 决策要求：在正式发布边界，关联验证和撤回必须串行化。

建议的锁协议：

1. 开始 ProjC 发布事务。
2. 读取已批准 proposal 的不可变成员/修订版集合，以便发现所有 \`implements\` 关联 ID。将此步骤视为预检读取；不得将其作为最终验证。
3. 按确定性顺序排序不同的关联 ID，并对每条精确有效的 \`core.product_project_link\` 行执行 \`FOR UPDATE\` 锁定。要求每行都匹配预期 tenant、Product 和 Project，且 \`withdrawn_at IS NULL\`。缺失、已撤回或不匹配的行都必须 fail closed。
4. 只有在获取关联锁之后，才获取现有 Project advisory lock，然后继续既定的 ProjC write-operation → proposal → approval 锁序列。
5. 在锁定 proposal 后，重新计算其哈希，并验证关系修订版集合及关联 ID 与预检集合完全一致。任何差异都必须中止。
6. 重新解析每个 ProjC 源端点和 Product PC 目标修订版。要求精确对象/修订版所有权和 Product 发布证明。在持有锁期间重新检查关联行。
7. 应用现有 ProjC human/A3 审批门禁，并原子发布 ProjC version、version members、audit 和 outbox。
8. **在所有关联锁和端点验证成功之后、发布写入之前的事务内部**捕获正式决策时间。不得在事务开始前或锁等待前捕获。
9. 提交。只有已提交的 ProjC version 才能建立正式断言。

现有 Product link 撤回路径已在设置 \`withdrawn_at\` 之前对同一个 link 行执行 \`FOR UPDATE\` 锁定。缺失的是 ProjC 发布也先获取同一行锁。

- 发布先获得锁 → 可以在 link 有效时提交；之后的撤回会使当前 coverage 投影变为 association-inactive。
- 撤回先获得锁 → 发布等待后观察到该行已撤回，并失败。
- 重新关联会创建新的关联 ID，不会恢复固定到旧 ID 的断言。

**全局锁顺序：**关联行（按 UUID 排序）→ Project advisory lock → write-operation/idempotency → proposal 行 → approval 行 → 其余聚合行。今后所有同时触及关联和 ProjC 发布聚合的路径都必须遵循此顺序。最终实施必须检查隐藏的反向锁顺序和事务边界违规。

### 5.3 断言时间与 D-2 解释

一个 ProjC version 可以一次发布多个关系修订版。因此，某个关系修订版的正式断言时间定义为：

- 首个成功发布、且其 \`version_member\` 固定该精确关系修订版的 ProjC cognition version 的 \`confirmed_at\`；
- 草稿创建时间不是断言时间；
- 失败/回滚的发布不创建断言；
- 后续 version 再次携带相同修订版，不会改变其原始断言时间。

实施应在事务内部、锁定和最终验证完成后设置 version 的确认时间。如果业务以后要求数据库 commit timestamp，而不是事务内确认决策时间，则需要单独决定时间戳语义；不得把事务前时间戳标记为提交时间。

## 6. 当前 coverage 投影

Coverage 仍然是派生读取模型；不得修改已发布的 ProjC 关系修订版。

对每个已发布的 \`implements\` 关系修订版，推导：

- \`assertion_at\`：包含该修订版的最早已发布 ProjC version 确认时间；
- \`association_status\`：精确固定的 \`product_project_link_id\` 是否仍有效；
- \`target_revision_status\`：精确 Product PC 修订版是否仍已发布/可读；
- \`target_is_current\`：精确修订版是否等于同一 Product PC 对象当前已发布的修订版；
- \`coverage_state\`：\`current\`、\`association_inactive\`、\`target_superseded\`、\`target_unavailable\`、\`historical_only\` 或 \`unresolved_legacy\`；
- \`coverage_reasons[]\`：保留多个同时成立的原因。

对于 D-5，**除非 Product PC 物理模型明确保证 \`current_revision_id\` 只指向已发布修订版，否则不得使用这类可变草稿指针作为当前已发布 head**。优先使用最新已发布 Product version 的对象成员关系，或单独定义的 Product PC 已发布 head 投影。

## 7. 拟议 HTTP 接口面（尚未实施）

保留现有 Project 上下文惯例和端点授权。拟议路由：

| 方法 | 路由 | 用途 |
|---|---|---|
| POST | \`/v1/projc/relationships?project_id={id}\` | 创建 \`implements\` 或其他允许的 ProjC 关系草稿 |
| GET | \`/v1/projc/relationships?project_id={id}\` | 列出 Project 的关系；当前/历史 coverage 字段为派生值 |
| GET | \`/v1/projc/relationships/{relationship_id}?project_id={id}\` | 读取关系身份、修订版历史、精确目标固定值和 coverage 投影 |
| POST | 现有 ProjC proposal/decision 工作流 | 将关系身份 + 精确关系修订版作为 proposal 成员；审批和发布仍由现有 ProjC 人工门禁生命周期负责 |

拟议的 \`implements\` 请求结构（示例逻辑 JSON，不是已冻结的线协议 Schema）：

\`\`\`json
{
  "relationship_type": "implements",
  "source": {
    "domain": "project_cognition",
    "type": "repository_module",
    "id": "source-object-uuid",
    "revision_id": "source-revision-uuid"
  },
  "target": {
    "domain": "product_cognition",
    "type": "feature_module",
    "id": "product-pc-object-uuid",
    "revision_id": "published-product-pc-revision-uuid"
  },
  "properties": {},
  "change_summary": "..."
}
\`\`\`

服务端推导 \`product_id\` 和 \`product_project_link_id\`；两者都不接受为调用方权威值。如果为乐观提示而提供，必须忽略或与服务端推导值比较，绝不能信任。

响应应返回关系 ID、关系修订版 ID、草稿生命周期、精确源/目标固定值和关联来源标识符，且只返回给已授权调用方。只有当修订版存在于已提交的 ProjC 已发布 version 中时，才可以返回正式断言状态/时间。

### API 授权与错误行为

- 独立检查 Project 可见性和 ProjC 关系写入权限。
- 根据 Product owning Team 策略独立检查 Product PC 目标可见性。
- Product–Project link 不是访问授权。
- 只有在现有 ProjC 草稿策略允许时，AI/service 才可以创建草稿；它不能通过正式 human/A3 发布门禁。
- 不得向缺少 Product 可见性的调用方暴露 Product PC 对象是否存在。使用符合现有 API 策略的不泄露信息的 404/403 映射。
- 关联无效、端点/修订版过期、目标未发布和并发撤回应映射到稳定的冲突/验证类别；详细内部原因写入受保护审计。

## 8. 最低物理/API 验收矩阵

| 场景 | 必需结果 |
|---|---|
| 将当前旧版 Project 范围的 \`pc.cognition_object\` 作为 Product PC 目标 | 拒绝；不得进行 Project→Product 替换 |
| 目标 Product PC 对象不存在、类型错误或不归 Product 所有 | 拒绝，且不泄露不可访问对象是否存在 |
| 目标修订版属于其他对象/Product | 拒绝 |
| 目标修订版是草稿/未发布 | 拒绝 |
| 精确历史已发布目标修订版 | 如果关联和授权有效，则接受 |
| Project 关联多个 Product；目标解析到其中一个 Product | 只检查推导出的 Product link；不扇出 |
| 调用方提供的 Product ID 与目标对象所有者不一致 | 忽略/拒绝；以服务端推导的所有者为准 |
| Product 和 Project 的 Tenant 或 owning Team 不同 | 拒绝 |
| 草稿创建前关联已撤回 | 拒绝草稿 |
| 草稿创建后、正式发布前关联被撤回 | 拒绝发布 |
| 发布先获得关联锁 | 发布；之后撤回使 coverage 变为 \`association_inactive\` |
| 撤回先获得关联锁 | 发布等待后失败 |
| 关联撤回后重新创建 | 新关联 ID；旧断言保持 inactive；需要新断言 |
| 新的 Product PC 修订版成为当前已发布 head | 旧固定值保持不可变，当前 coverage 为 \`target_superseded\` |
| Proposal 包含多个 \`implements\` 关系 | 按确定性顺序锁定所有不同关联 ID |
| 重新关联后对相同端点重新断言 | 允许针对新关联 ID 创建新的关系身份 |
| AI/service 尝试正式 ProjC 发布 | 现有 human/A3 门禁拒绝 |
| ProjC 审批者试图编辑或发布 Product PC | 不暴露 Product PC 写入路径 |

## 9. 已批准决策与剩余设计依赖

Owner 决策 P-1 至 P-5 现已批准。剩余工作是将这些决策转化为精确的物理/API 契约，并协调相邻的 PC 架构决策：

1. **PC-P 模型与 Schema 细节（P-1）：**独立 Product PC 命名空间已批准；精确 Schema/表名、Product 所有权 FK、索引、生命周期表和迁移顺序仍需规定。现有 \`pc.*\` 保持 Project 范围 PC-J/旧版，不得静默改作他用。中央 Product 范围 PC 逻辑模型仍需完整且内部一致的物理映射。
2. **DomainRef 协议路由：**P4-03 DR-02 单独区分业务领域、协议领域标识符和物理 Schema。P-1 选择物理隔离方向，但并未决定 PC-P 使用独立协议领域值还是范围判别符。冻结 Resolver/API 线协议之前必须协调。
3. **已发布版本查询细节（P-2）：**规定 Product version 排序、发布状态、成员唯一性、成员缺失语义和归档行为。精确历史资格和当前 head 解析必须使用已发布版本成员关系，绝不能使用草稿指针。
4. **关联来源 DDL 细节（P-3）：**规定 \`core.product_project_link\` 候选键和复合 FK、关系/修订版列、CHECK 与部分唯一索引谓词、规范哈希字段、NO ACTION/RESTRICT 行为和数据库不可变触发器。已批准设计要求对关系修订版执行 UPDATE/DELETE 拒绝探测。
5. **REST 线协议契约（P-4）：**冻结精确请求/响应 Schema、分页、错误类别、信息不披露行为和关系草稿工作流集成。正式化仍由现有 human/A3 门禁的 ProjC proposal/publication 链路负责。
6. **事务实施契约（P-5）：**最终确定 SQL 锁顺序、预检/锁内集合比较、所有多 link 排序和完整死锁分析。时间戳只能在关联锁和端点重新验证之后、发布事务内部捕获。
7. **兼容性协调：**使 Product PC 领域注册表、PC-P/PC-J 术语、检索/读取端口和消费者引用与已批准的独立物理命名空间一致。此批准不允许自动提升或迁移任何旧 Project 范围 PC 行。

## 10. 工作边界与下一安全步骤

本次审查已完成：

- 检查当前源码和迁移；
- 识别物理模型不匹配和缺失的重新验证；
- 识别关联实例来源信息和重新关联后的唯一性影响；
- 提出草稿/发布/API 契约形态；
- 记录验收矩阵和上游 Owner 门禁。

未执行：

- 未修改 Rust 代码；
- 未执行 SQL 迁移或 Schema 变更；
- 未查询数据库或运行时；
- 未运行测试或 CI；
- 未创建或合并 PR；
- 未执行旧数据迁移或回填。

**下一安全步骤：**先依据 P4-03 定稿 PC-P/PC-J 物理模型和 DomainRef 协议映射，然后形成精确的 Product PC 已发布版本读取契约、ProjC 关联 DDL 契约、REST 线协议契约和事务/锁规范。只有在这些文档经过独立审查后，才能将本文升级为实施就绪。P-1 至 P-5 的批准不授权实施。
