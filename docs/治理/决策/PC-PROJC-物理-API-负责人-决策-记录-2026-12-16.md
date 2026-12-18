# PC↔ProjC `implements` 物理/API 契约——负责人决策记录

- 日期：2026-12-16
- 状态：**负责人已批准——P-1 至 P-5 均于 2026-12-16 获批**
- 范围：仅限物理模型和 API 设计决策
- 上级分析：[PC↔ProjC implements 物理/API 契约——设计就绪评审 V1](../../designs/PC-PROJC-IMPLEMENTS-PHYSICAL-API-CONTRACT-DESIGN-REVIEW-V1-2026-12-16.md)
- 逻辑决策：[PC↔ProjC implements 端点闭环负责人决策记录](PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-OWNER-DECISION-RECORD-2026-12-16.md)

> 本记录提出完成物理/API 契约所需的五项上游决策。负责人于 2026-12-16 在项目对话中通过指示“go”明确批准了全部五项建议（P-1 至 P-5）。本次批准采纳这些建议，并仅授权完成设计定稿；代码、Schema、迁移、测试、历史数据迁移、回填、切换和部署仍须分别通过授权门禁。

## 决策摘要

| ID | 问题 | 建议 | 当前状态 |
|---|---|---|---|
| P-1 | Product 范围的 PC 在物理层应位于何处？ | 使用独立的 Product PC Schema/命名空间（例如 `pcprod.*`）；现有 Project 范围的 `pc.*` 保留为旧版/过渡数据，不作为 Product 权威来源。将中央逻辑映射与此物理选择对齐。 | APPROVED |
| P-2 | 如何证明 Product PC 版本修订已发布/为当前版本？ | 精确历史版本的资格依据 = 属于至少一个已发布的 Product PC 版本；当前版本头 = 对象在最新已发布 Product PC 版本中的版本修订。绝不能将草稿指针用作已发布版本头。 | APPROVED |
| P-3 | 应如何存储和保护关联来源信息？ | 在 ProjC 关系身份和版本修订中增加由服务端推导的 `target_product_id` 与 `product_project_link_id`；增加 tenant/project/product/link 复合外键完整性；将关联 ID 纳入 implements 身份键和版本修订哈希；在数据库层保护不可变的版本修订/锚点字段。 | APPROVED |
| P-4 | 通过什么 REST 接口创建和读取 ProjC 关系？ | 在 `/v1/projc/relationships` 下增加 Project 范围的关系列表/创建/详情路由，并保留现有 ProjC 提案审批/发布生命周期。 | APPROVED |
| P-5 | 发布/撤回的锁与时间戳协议是什么？ | 首先按 UUID 排序锁定所有精确关联记录，然后遵循现有的 Project advisory → 写操作 → 提案 → 审批顺序；在锁内重新验证端点，并在事务中完成加锁/验证后记录确认时间。 | APPROVED |

## P-1——Product PC 物理命名空间与所有权

### 建议

采用**独立的 Product PC 物理 Schema/命名空间**，暂定命名为 `pcprod.*`，而不是向现有 Project 范围的 `pc.*` 表添加第二个互斥所有者键。

- 现有 `pc.*` 表继续作为 Project 范围的旧版/过渡数据，不得用作 Product PC 权威来源。
- 新 Product PC 对象由 `product_id` 所有，并以 `core.product` 为 tenant 完整性锚点。
- ProjC 仍为 Project 范围，并通过类型化 Product PC 读取端口解析 Product PC。
- Product Cognition 领域注册表必须解析到 Product PC 命名空间；旧的 Project 范围 PC 存储不得继续作为隐式回退目标。
- 修订中央逻辑到物理映射，使 `pc.cognition_object` 等名称表示逻辑聚合，而不是宣称现有 `pc.*` 物理表将被改作他用。
- 不包含对现有 Project 范围 PC 行的自动迁移、提升、合并或复制。PC-01A §6.7 的历史迁移禁令继续有效。

### 理由

当前 `pc.*` 物理模型属于 Project 范围。AI-PM P4-03 曾比较 F1（独立 Product PC Schema）和 F2（在现有 `pc.*` 中使用双所有者锚点），并将 F1 标记为草案首选方案。中央 Product 范围 PC 逻辑模型的详细物理模型尚未获批。独立命名空间可避免混用 Project 与 Product 身份键，也避免将 Project 所有的 PC 数据行视为 Product 语义。

### 获批后的影响

- Product PC 模型、迁移、注册表映射、授权、检索和消费者清单都必须一致地指向新的 Product 命名空间。
- 本决策本身不会重命名或重新利用现有 `pc.*`。
- 精确 Schema 名称、表名、约束和推出计划将在物理设计中定稿，不由本建议提前冻结。

## P-2——已发布版本修订的证明与当前版本头

### Recommendation

使用 Product Cognition 版本成员关系作为权威的发布证明：

1. 如果精确的 Product PC 对象/版本修订对属于同一 Product 至少一个成功发布的 Product PC 版本，则该精确目标版本修订符合条件。
2. 历史已发布版本修订仍可作为精确且不可变的目标（依据已批准的逻辑决策 D-1）。
3. 对象当前已发布版本头，是 Product 全局版本序列中最新已发布且包含该对象的 Product PC 版本所固定的该对象版本修订。
4. 除非已批准的 Product PC Schema 明确保证该语义，否则不得将 `current_revision_id` 等可变草稿指针视为已发布版本头的标识。
5. 更新的当前已发布版本修订会使较旧的固定版本修订在当前覆盖视图中成为 `target_superseded`（依据已批准的逻辑决策 D-5），但不得改写旧 ProjC 断言。

Product PC 物理契约必须定义 Product 版本的排序方式、如何解释缺失的对象成员，以及归档的 Product 版本如何参与“最新已发布版本”的选择。

## P-3——关联实例来源信息与完整性

### Recommendation

仅针对 `implements`，在 `projc.relationship` 和 `projc.relationship_revision` 上存储以下两个由服务端推导的类型化字段：

- `target_product_id`
- `product_project_link_id`

服务端从已解析的 Product PC 对象推导 `target_product_id`，并从与该 Product 和源 Project 精确匹配的有效 `core.product_project_link` 行取得 `product_project_link_id`。

建议的完整性语义：

- 在 `core.product_project_link` 上为 `(tenant_id, project_id, product_id, id)` 增加候选唯一键。
- 从 ProjC 关系身份及关系版本修订快照到精确关联行增加匹配的复合外键。使用 NO ACTION/RESTRICT；绝不级联删除 ProjC 历史。
- 增加 CHECK 语义：`implements` 必须具有 Product/link 两个字段；无关的 ProjC 关系类型将这两个字段留空。
- 将 `product_project_link_id` 纳入 `implements` 有效身份唯一键，使重新建立关联后新的关联实例能够获得新断言，而无需改写旧断言。
- 在关系版本修订的规范哈希中同时包含 Product ID 和关联 ID。
- 关系创建后，将 Product ID、关联 ID 和端点身份字段视为不可变身份锚点。
- 为 `projc.relationship_revision` 增加/验证数据库不可变性保护。当前来源中没有专门针对关系版本修订的不可变触发器；现有 GAP-37 防护覆盖认知版本修订和版本成员，但不覆盖此表。实施时必须包含拒绝 UPDATE/DELETE 的探测测试。
- 不得增加 ON DELETE CASCADE。Product–Project 关联采用软撤回并予以保留；ProjC 断言必须始终可按历史查询。

本建议沿用现有模式：migration 0037 已为 `core.*` 和 ProjC 聚合增加 ProjC 外键关系。这并非要移除 ProjC 现有完整性策略。

## P-4——ProjC 关系 REST 接口

### Recommendation

增加以下 Project 上下文路由，与现有 `/v1/projc/objects` 和 `project_id` 查询约定保持一致：

| 方法 | 路由 | 用途 |
|---|---|---|
| POST | `/v1/projc/relationships?project_id={id}` | 创建关系草稿，包括 `implements` |
| GET | `/v1/projc/relationships?project_id={id}` | 列出关系身份及派生覆盖情况 |
| GET | `/v1/projc/relationships/{relationship_id}?project_id={id}` | 读取关系及不可变版本修订历史 |

`implements` 请求体携带源 Project Cognition 对象/版本修订以及目标 Product Cognition 对象/版本修订。它**不**授权调用方提供 Product ID 或关联 ID；两者均由服务端解析。

- 将端点解析器替换为已批准的类型化 Product PC 读取端口后，草稿创建调用现有应用层关系服务。
- 关系只能通过现有 ProjC 提案 → 人工审批 → ProjC 版本发布链正式确立。
- 不得增加绕过提案审批、版本快照、审计或 outbox 的直接“发布关系”端点。
- 保留现有 `POST /v1/pm/projc/proposals/{proposal_id}/decide` 人工/A3 门禁。
- 错误映射不得泄露调用方无权访问的 Product PC 目标是否存在；关联失效或版本修订过期应返回稳定的冲突/验证类别，详细原因仅限审计使用。

精确 JSON Schema、分页、筛选器和响应封装将在本路由决策获批后，于最终 API 规范中冻结。

## P-5——关联优先的发布锁与断言时间戳

### Recommendation

ProjC 正式发布与 Product–Project 关联撤回共用同一个关联行串行化屏障。

发布协议：

1. 开始 ProjC 发布事务。
2. 预读取已批准提案的不可变关系版本修订集合，仅用于发现需要加锁的关联 ID。
3. 对不同的关联 UUID 排序，并对每条精确的有效 `core.product_project_link` 行执行 `FOR UPDATE` 加锁；验证 tenant、Product、Project 和 `withdrawn_at IS NULL`。
4. 然后获取现有 Project advisory lock，接着按顺序执行现有写操作/幂等性、提案 `FOR UPDATE`、审批 `FOR UPDATE` 和哈希重新验证流程。
5. 在锁内重新计算提案哈希，并证明预检关联集合与已锁定的提案成员完全一致。重新解析源和目标对象/版本修订，并重新验证 Product 发布证明。
6. 应用现有 ProjC 人工/A3 正式门禁，并在同一事务中写入版本成员、审计和 outbox。
7. 在事务内、所有关联锁和最终端点检查完成后、发布写入之前，记录确认决策时间戳。不得在事务开始前或锁等待前记录。
8. 提交事务。只有已提交的 ProjC 版本才会产生正式断言。

Product 关联撤回路径在写入 `withdrawn_at` 前已经会对关联行执行 `FOR UPDATE`；缺失的是发布侧加锁。如果发布先获得锁，则可以提交，之后发生的撤回会将派生覆盖状态改为 `association_inactive`。如果撤回先获得锁，发布将等待，随后失败。重新建立的关联具有新的 ID，不能使旧断言复活。

全局锁顺序：

`association rows (sorted UUID) → Project advisory lock → write-operation/idempotency → proposal → approval → remaining aggregate rows`.

最终实施评审必须检查所有同时触及关联和 ProjC 聚合的事务路径，排查反向加锁和死锁。

某个关系版本修订的断言时间，是最早一个已提交且已发布的 ProjC 版本中，其 `version_member` 固定引用该精确关系版本修订时对应的 `confirmed_at`。草稿时间不是断言时间；失败或回滚的发布不会产生断言。

## 未作出的决策 / 保留的约束

- 逻辑决策 D-1 至 D-5 已由负责人批准，保持不变。
- `owner_domain='project_cognition'` 继续表示 ProjC 关系确认权威，不会重新定义目标端点的所有者。
- **负责人后续澄清（2026-12-16；仅取代前述访问边界句）：** 对于能够独立通过现有 Project 可见性策略的调用方，每个具有有效 Product–Project 关联的 Project 都继承对该 Product 的 Product PC 读取面的读取权限。此类读取不要求额外的 Product Team 成员资格。关联本身不能授权无法访问该 Project 的调用方，也不授予 Product 管理、审批或发布权限。仅限人类的审批/发布门禁保持不变。
- Product PC 与 ProjC 仍是相互独立的所有权领域。
- AI/服务主体不能越过受保护的人类正式确立门禁。
- 不得以 Project ID 替代 Product ID，也不得向多个 Product 扇出。
- 不得迁移、自动提升或回填旧版 Project 范围的 PC 数据。
- 本记录不授权 Rust 代码、DDL、迁移、测试、PR、部署或切换。

## 批准

**已记录负责人批准——2026-12-16。** 负责人通过指示“go”批准了全部五项建议 P-1 至 P-5，未指定任何例外或修改。

本次批准仅授权完成并正式确定物理/API 设计契约。不授权 Rust 代码、API 实施、DDL、Schema 变更、迁移、测试、历史数据迁移、回填、切换、PR 合并、部署或生产操作。这些事项仍须分别通过授权门禁。

## 核验边界

本记录是根据有来源证据支持的物理/API 就绪评审形成的负责人已批准设计决策制品。批准依据为负责人于 2026-12-16 明确给出的“go”指示。本记录未执行任何测试、运行时检查或数据库操作。
