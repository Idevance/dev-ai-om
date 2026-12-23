# HCI-01 Goal-chat Domain Context 数据契约与工作认知刷新 V0.1

- 日期：2026-12-22
- 状态：**DRAFT — 技术设计候选（DEV-TASK-119 D1 交付物）；待 Owner 评审；不构成超出 DEV-TASK-119 授权范围的实施授权**
- 关联任务：[DEV-TASK-119](../开发/任务/DEV-TASK-119-HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新.md)（后端实现）、[DEV-TASK-118](../开发/任务/DEV-TASK-118-HCI-01-Goal-chat-Domain-Object可视化技术预研与实现.md)（前端可视化，本契约闭合其 §10 缺口）
- 上位基线：[HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md)（§7.2、§13）；[HCI-01 Goal-chat Domain Object 可视化技术设计与 View Model 契约 V0.1](HCI-01-Goal-chat-Domain-Object-可视化技术设计与-View-Model-契约-V0.1.md)（§3/§5/§10）；[HCI-01 Goal-chat 独立领域模型 V0.1](HCI-01-Goal-chat-独立领域模型-V0.1.md)
- 实现仓库：`Idevance/ai-pm`
- 文档性质：数据契约与 API 契约设计；实现细节（SQL/代码）属 DEV-TASK-119 D2

## 1. 目标与总原则

为 Goal-chat Workspace 的 Domain Context 提供后端数据契约：**两种数据体系并列展示**——

| 体系 | 权威性 | 来源 | 本契约角色 |
|---|---|---|---|
| Subject 工作认知（cognition_digest） | **非权威**，LLM 维护 | 当前 Subject 的讨论（worker finalize / 刷新） | 可读取（默认摘要/完整内容）、可刷新、版本化、Subject 隔离 |
| 正式领域对象（Domain Objects） | **权威**，由原权威系统维护 | 解析器注册表按 ref 实时解析权威来源 | 只读引用/详情/权威版本；Goal-chat 侧不创建第二份权威定义 |

不变式（源自 UI 规范 §7.2/§13 与 Owner 契约）：

1. 禁止从 cognition_digest 推断正式领域对象或其激活状态；正式对象关联只能来自用户显式绑定（激活记录）或未来经批准的其他显式来源。
2. 不存在正式对象时列表为显式空态；不自动生成、不虚构版本/来源/激活状态。
3. 刷新只更新当前 Subject 的工作认知；失败不覆盖原有有效工作认知；刷新≠正式 Domain Change。
4. 无法读取的对象显式报告缺失/不可用，不伪造成功。

## 2. 正式领域对象契约

### 2.1 对象身份与 canonical 形式

沿用可视化契约 §3.1 的稳定三元组；canonical 字符串统一**小写**（对齐可视化契约 `refToString` 示例 `pc/requirement/<uuid>`；其 TS 枚举 `"KB"|"PC"|"PROJC"` 的大小写由前端规整函数归一，本契约是权威侧规整基准）：

```text
authority ∈ { "kb", "pc", "projc", "delivery", …开放扩展 }
canonical := "<authority>/<object_type>/<object_id>"     例：delivery/requirement/<uuid>
```

- `kb` / `pc` / `projc`：认知域权威（congition，alpha 未接通）。
- `delivery`：ai-pm 自有交付域权威（alpha 唯一真实可解析来源；AGENTS.md 权威性规则下 ai-pm 是交付域事实权威）。

**Explorer 边界说明（HCI-01）**：本节 authority 注册表服务于通用 Goal-chat Domain Context 引用解析，不等同于 HCI-01 Domain Object Explorer 的成员命名空间。Explorer 技术 DomainObject identity 由 ProjC 独占，使用 `PROJC` / `projc/<object_type>/<object_id>`；`delivery/...` 可继续作为通用 Domain Context 引用存在，但不属于 Explorer membership，不能被转换成 ProjC ref 或与其合并。此说明不改变本契约既有 `delivery` 解析行为，也不声称 ProjC Alpha 已接通。
- 同一对象可被多个 Subject 引用；身份三元组不携带 Subject 信息。

### 2.2 解析器注册表与 availability 语义

ai-pm 服务层维护 `DomainObjectResolver` 注册表，按 authority 分派；解析是**每次读取实时发生**的权威读，不落第二份权威数据：

| authority | object_type | alpha 行为 | 权威版本语义 |
|---|---|---|---|
| `delivery` | `requirement` | **真实解析** `delivery.requirement`（title/lifecycle_status/row_revision/updated_at） | `row_revision`（行版本，随正式修订推进） |
| `delivery` | `work_package` | **真实解析** `delivery.work_package`（code/status/revision/updated_at；title=code） | `revision`（聚合根修订号） |
| `kb` / `pc` / `projc` | 任意 | **显式不可用**：`availability=unavailable`，`unavailable_reason=authoritative_source_not_connected` | 不解析、不虚构 |

- 解析失败（含权威源未接通）→ 对象仍以身份出现、`availability=unavailable` 并携带 `unavailable_reason`——保持来源与身份可追溯（UI 规范 §7.2B），由前端按可视化契约 §5.3 判定表呈现 Unknown/Unavailable，不伪造 Inactive。
- 未注册的 authority → REST 返回 404 `unknown_domain_object_authority`（不猜测）。
- **线协议披露（TB-006）**：alpha 解析全部在 ai-pm 进程内完成，不发起任何跨仓库调用；未来接入 congition 读侧必须先按 `protocol/` 纪律定案协议（目录预留位 `IVP-KB/PC/PROJC-SERVICE-001`），再实现对应解析器。

### 2.3 权威数据视图（REST 输出形状）

与可视化契约 §3.2 `DomainObjectData` 对齐（字段名 snake_case 遵循 ai-pm 惯例）：

```json
{
  "ref": { "authority": "delivery", "object_type": "requirement", "object_id": "<uuid>" },
  "title": "…",
  "summary": null,
  "lifecycle_status": { "code": "active", "label": null },
  "authority_version": "7",
  "last_updated_at": "2026-12-22T10:00:00Z",
  "availability": "available",
  "unavailable_reason": null
}
```

- `summary` 允许 null（requirement 无摘要列）；不虚构。
- `relations` 在 alpha 不提供（delivery 域关系面属后续增量；字段缺失≠空伪造）。
- 列表与详情走**同一解析路径**，身份必然一致（验收 3）。

## 3. 激活记录（Subject ↔ 正式对象绑定的唯一来源）

激活记录是 Goal-chat 侧独立事实（可视化契约 §3.3），是「相关领域对象列表」的唯一 alpha 来源；LLM 输出与 cognition_digest 均不得产生或修改它。

- 存储：`goal_chat.subject_domain_object_activation`，唯一键 `(tenant_id, goal_chat_id, subject_id, authority, object_type, object_id)`；state ∈ `active|inactive`。
- activate：upsert 为 `active`（幂等）；deactivate：更新为 `inactive`（**显式保留行**，可视化契约 O-2 提议；激活历史可追溯）。
- 激活是普通交互操作，走 Goal-chat OwnerScope 授权（可视化契约 O-3 提议）；激活不校验对象可解析性——绑定时允许权威源不可用，展示层如实呈现 unavailable。
- 不修改任何正式领域对象；不随 Subject 切换/派生自动传播（Subject 隔离，可视化契约 §6）。

## 4. Subject 工作认知契约（cognition_digest v2 信封）

### 4.1 信封

存储仍是 `goal_chat.subject.cognition_digest jsonb`（0077，每 Subject 一份最新值），新增 `cognition_digest_version` 计数列。信封由**服务端**在写入时包装（LLM 只声明内容，不声明权威性/版本）：

```json
{
  "authority": "non_authoritative_working_cognition",
  "version": 12,
  "updated_at": "2026-12-22T10:00:00Z",
  "source": "chat_finalize",
  "summary": "整体摘要（可选；缺省回退 notes/objects 摘要）",
  "objects": [ { "domain": "…", "key": "…", "title": "…", "summary": "…", "detail": "…",
                 "authoritative": { "kind": "pc", "id": "<uuid>" } | null } ],
  "notes": "…|null",
  "refresh_id": null | "<uuid>"
}
```

- `authority` 由服务端固定写入，读取端对旧裸形状 `{objects,notes}`（0077 时代数据）容错降级并补默认标记——工作认知**明确标识为非权威**（验收 4）。
- 默认摘要读取 = `summary`/`notes`/objects.summary 层；`?include=full` 返回含 detail 的完整内容（验收 Owner 契约 §二.4）。
- 归属唯一 Subject（列在 subject 行上）；不跨 Subject 共享/同步；切换 Subject 即读取目标 Subject 自己的 digest。
- 聊天编排提示词仅增补可选 `summary` 字段说明；`parse_envelope` fail-open 行为不变。

### 4.2 写入路径与并发围栏（验收 14）

两条写入路径，全部**同事务 fenced**：

1. `chat_finalize`（既有）：execution 租约校验内写 digest，`version = version + 1`。
2. `cognition_refresh`（新）：刷新记录租约内写 digest，附加 **CAS**：`UPDATE … SET cognition_digest=$new, cognition_digest_version=cognition_digest_version+1 WHERE … AND cognition_digest_version=$expected`——`$expected` 是刷新开始时读到的版本；期间被 chat_finalize 推进 → 0 行 → 刷新失败 `digest_superseded`，**原 digest 保留**（不旧盖新）。
3. 每 Subject 至多一条在途刷新（`goal_chat.cognition_refresh` 部分唯一索引 queued/running）。

## 5. 工作认知刷新（用户主动触发）

### 5.1 流程（对齐 UI 规范 §7.2C 五步）

1. `POST …/cognition/refresh` 建单（queued）→ 返回刷新记录。
2. worker 认领（fenced，独立 env `AI_PM_GOAL_CHAT_COGNITION_REFRESH`，默认 off；与聊天执行共用 GoalChatModelPort，role 复用 `goal_chat_team_lead`）。
3. 读当前 Subject digest（记录 version）；经注册表解析该 Subject 全部 `active` 激活 ref，记录权威版本/availability，并与该 ref 上一次 completed 刷新记录比较得 change ∈ `first_observation|none|changed|unavailable`。
4. LLM 比较（独立系统提示，声明 JSON：`digest_update{objects[],summary?,notes?}` + `affected[{ref,digest_object_keys,reason}]`）；**解析失败=刷新失败（fail-closed），digest 不动**。
5. CAS 写回 digest（source=`cognition_refresh`，refresh_id 回填）→ completed；记录 compared_objects/result/前后版本。
6. 刷新记录持久化全部状态（queued/running/completed/failed + failure_reason + attempts），可查询、可追踪（验收 11/14）。

### 5.2 结果契约

刷新记录（`GET …/cognition/refresh/{id}`）至少包含（Owner 契约 §四）：SubjectId、刷新前后 digest version、刷新时间、本次比较对象及其权威版本与 change、发现的差异与受影响项（affected）、无法完成比较的原因（unavailable_reason / failure_reason）。刷新不产生任何正式领域对象写操作（验收 6）；Parent/兄弟 Subject 不被触碰（验收 7/8——digest 按行隔离，流程无跨 Subject 路径）。

## 6. REST 契约（pm-api，全部经 `load_goal_chat` + subject 归属校验）

| 方法/路径 | 语义 | 关键响应 |
|---|---|---|
| `GET /v1/pm/goal-chats/{gc}/subjects/{sid}/domain-objects` | 正式对象列表（active 激活 ref 逐一解析） | `{objects: [...], integrity: complete\|partial}` |
| `GET …/domain-objects/{authority}/{object_type}/{object_id}` | 对象详情（同解析路径） | 权威数据视图（§2.3）；未注册 authority→404 |
| `POST …/domain-objects/activate` / `deactivate` | 绑定/解绑（幂等；body=ref 三元组） | 激活记录 |
| `GET …/activations` | 激活快照 | `{subject_id, records, integrity}` |
| `GET …/cognition` | 工作认知读取（`?include=full` 完整内容） | 信封 v2 |
| `POST …/cognition/refresh` | 建刷新单 | 刷新记录（status=queued） |
| `GET …/cognition/refresh` | 刷新历史（LIST_CAP 200） | 记录列表 |
| `GET …/cognition/refresh/{refresh_id}` | 刷新结果（差异/受影响项/失败原因） | 记录详情 |

- 错误沿用 `GoalChatError` 映射：404（不泄露存在性）/400/403/409/500；新错误码：`unknown_domain_object_authority`、`invalid_domain_object_ref`、`refresh_conflict`（在途冲突）、`digest_superseded`（记录内 failure_reason）。
- 权限：tenant + GoalChat OwnerScope（Project/Product 谓词不变）+ Subject ∈ GoalChat；`subject_id` 仅作路由参数，权限不依赖其单独成立（Owner 契约 §七）。

## 7. 数据模型变更摘要（migration 0078）

1. `goal_chat.subject` + `cognition_digest_version bigint NOT NULL DEFAULT 0`。
2. `goal_chat.subject_domain_object_activation`（§3）。
3. `goal_chat.cognition_refresh`：status CHECK、requested_by、fencing（claim_generation/lease_token_hash/lease_owner/lease_expires_at，照 execution 模式）、digest_version_before/after、compared_objects jsonb、result jsonb、failure_reason、attempts、时间戳、每 Subject 在途部分唯一索引。

均不触碰 kb/pc/projc/正式领域对象任何权威结构。

## 8. 开放事项与风险

| # | 事项 | 处置 |
|---|---|---|
| R-1 | congition 真源接入 | 待读侧协议批准（TB-006；目录预留位）；本契约解析器为替换点 |
| R-2 | work_package 详情体富化（document store 摘要） | 未做；resolver v1 只暴露权威表直读字段 |
| R-3 | worker 默认关 | 刷新单在 worker 关闭时保持 queued，状态如实呈现；alpha 管道显式开启 |
| R-4 | 刷新 LLM 输出质量 | fail-closed 解析；affected 仅作提示，不构成权威判定 |
| R-5 | `relations` 关系面 | 未提供；可视化契约允许缺失 |
| R-6 | 与可视化契约 TS 枚举大小写规整 | canonical 小写为本契约基准，前端 `refFromString` 归一；DEV-TASK-118 复核时对齐 |
| R-7 | 未来「其他显式对象来源」 | 激活记录之外新增来源须走本契约修订 + Owner 批准，禁止静默扩展 |

## 9. 版本记录

- 2026-12-22 V0.1：依据 Owner《HCI-01 — Domain Context 数据契约与工作认知刷新》任务契约形成；正式领域对象身份/解析器/availability、激活记录、cognition_digest v2 信封与并发围栏、刷新流程与失败语义、REST 契约、migration 0078 摘要、TB-006 披露与风险登记。
