# DEV-TASK-123 — Source Contract Reconciliation Report

- 日期：2026-12-23
- 状态：**FACTUAL READ-ONLY FINDINGS — design blockers identified**
- 任务：[DEV-TASK-123](../任务/DEV-TASK-123-HCI-01-Domain-Object-Explorer交互与布局设计收敛.md)
- 设计候选：[Domain Object Explorer 交互与布局设计 V0.1](../../设计/HCI-01-Goal-chat-Domain-Object-Explorer-交互与布局设计-V0.1.md)

## 1. 核验范围与精确基线

| 来源 | 精确基线 | 核验结果 |
|---|---|---|
| `Idevance/dev-ai-om` | `main@872deae647719c2871e3141e936781065b775149` | 读取 DEV-TASK-118/119、Domain Object 技术设计、Domain Context 数据契约及 ProjC 历史领域基线 |
| `Idevance/congition` | `main@3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5` | README 明确当前为 clean rewrite skeleton；无 KB/PC/ProjC 服务端、schema、API 或部署拓扑；递归 tree 69 项，无 ProjC/relationship 实现路径 |
| `Idevance/ai-pm` PR #83 | head `2a9ea04336b320e1384ebc6ac2ea410faf246a04` | OPEN / unmerged / non-Draft / mergeable；DEV-TASK-119 的实现尚不能视为已合并到默认分支或生产可用契约 |
| `Idevance/ai-pm-frontend` PR #13 | head `3f87415c4b9a4b509778507842c9191bde64750a` | OPEN / Draft / unmerged / mergeable；本次设计不改动该 PR |

## 2. 统一对象集合与现有读取契约存在实质差异

DEV-TASK-119 的 Domain Context 数据契约 V0.1 §3/§6 明确：

- 激活记录绑定 `(tenant_id, goal_chat_id, subject_id, ref)`。
- 激活状态包括 `active|inactive`，deactivate 保留显式 inactive 行。
- `GET /goal-chats/{gc}/subjects/{sid}/domain-objects` 的定义是 **active 激活 ref 逐一解析**。
- 当前 Subject 的激活快照按 Subject 读取；该契约没有定义 Goal-chat 全部 Subject 的对象集合查询，也没有定义跨 Subject 激活摘要。
- §2.3 明确 alpha 不提供 `relations` 字段；§8 R-5 将关系面标记为未提供。

因此，Owner 本轮确认的「Goal-chat 统一 Domain Object 集合，Subject 只改变激活视角」**不能直接由现有 DEV-TASK-119 列表端点完整支持**：当前端点只返回该 Subject 的 active refs，会遗漏当前未激活、但仍应留在全局地图中的对象。

需要在后续服务契约中明确一个 Goal-chat-scoped 对象集合来源，并将其与每个 Subject 的 activation snapshot 分离。不得通过遍历前端已加载 Subject、解析 cognition_digest 或猜测对象关系来补齐全局集合。

建议供 Owner 后续裁决的最小模型：

1. Goal-chat object set：一个 Goal-chat 范围内去重的 canonical ProjC refs；成员来源必须是显式、可追溯的绑定/加入事实。
2. Subject activation：仍按 Subject 独立保存 active/inactive。
3. Subject 切换：只读取新的 activation snapshot，不改变 Goal-chat object set。
4. 「从未被任何 Subject 显式绑定的对象是否也属于全局集合」仍需产品/领域决策；当前契约没有此成员来源，不能默认从 ProjC 全库拉取。

这不是前端可以自行解决的纯 UI 问题，属于 Goal-chat 数据契约缺口。

## 3. UML 关系与多重性缺少当前权威数据支撑

证据：

- DEV-TASK-119 Domain Context 数据契约 V0.1 §2.3：alpha 对象响应不提供 `relations`。
- DEV-TASK-119 §8 R-5：关系面未提供。
- `Idevance/congition` main README：clean rewrite skeleton；服务代码、schema、API 尚未建立。
- `Idevance/congition` main tree `3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5`：69 项，无 ProjC/relationship 实现路径。
- `docs/认知/PROJC-数据-模型-与-治理-基线-V1.md` §3/§4 是历史/迁移领域基线，记录旧 ProjC 的 typed relationship / relationship_type 模型与 depends_on、implements 初始类型；文档明确新 congition clean rewrite 优先，旧实现细节不自动约束新实现。

结论：

- 当前不能声称生产数据已提供 Association / Dependency / Aggregation / Composition 语义。
- 当前不能声称生产关系方向或端点 multiplicity（如 `1..*`）已存在。
- HTML fixture 中的关系类型、箭头、多重性仅为原型示意，不是 ProjC 契约。
- V0.1 设计采用 UML-inspired 表达作为 UI 目标，但所有符号必须由未来批准的 ProjC 关系契约明确支持；缺失时不显示或使用中性未分类关系，不得推断。

后续 ProjC 服务专属设计需要定义：relation identity、source/target 方向、relation kind registry、端点 multiplicity、owner domain、revision/provenance、可见性/授权、悬空引用与部分可用语义。该报告不授权建立或修改上述契约。

## 4. 跨 Subject 透明度与共享状态显示的限制

当前 Subject 的 activation snapshot 足以推导当前 Subject 的 active/inactive/unknown，但不足以推导：

- 当前 inactive 对象是否被其他 Subject 激活；
- 某对象被多少个 Subject 共同激活；
- 所有 Subject 是否都未激活某对象。

因此，V0.1 中「其他 Subject Active」与「全部未激活」两种透明度需要 Goal-chat-scoped activation summary 或等价完整读取能力。未有该能力时，必须降级为当前 Subject 状态 + unknown，不得根据已加载的部分 Subject 快照推断全局状态。

## 5. 当前 PR 状态边界

- ai-pm PR #83（DEV-TASK-119）当前 OPEN / unmerged，head `2a9ea04336b320e1384ebc6ac2ea410faf246a04`。其文档/代码交付可作为候选实现证据，但不等同于已合并默认分支、已部署或已获 Owner 产品接受。
- ai-pm-frontend PR #13（DEV-TASK-118）当前 OPEN / Draft / unmerged，head `3f87415c4b9a4b509778507842c9191bde64750a`。本任务不修改该 PR、不改变其 Draft 状态。
- 本次只创建治理文档；未修改任何前端/后端代码、ProjC 数据、API、schema 或 PR 生命周期。

## 6. 对设计候选的影响

V0.1 可以继续作为产品交互候选，但以下内容必须标记为契约阻断依赖，而非实现细节：

1. Goal-chat 全局对象集合成员来源与读取接口。
2. Goal-chat 全局激活摘要（用于区分其他 Subject 激活与全部未激活）。
3. ProjC 关系模型、方向、类型注册表与端点 multiplicity。
4. ProjC 读侧服务/协议与真实对象数据接入。

布局与交互本身（激活中心聚合、透明度、手工拖动/锁定、碰撞处理、Subject 切换过渡）可以先在 fixture/纯前端层实现和验证，但正式 Workspace 集成不得伪装缺失的权威数据能力。

## 7. 结论

**设计方向可继续；生产契约尚未就绪。** 当前最关键的发现不是布局算法，而是 Goal-chat 统一对象集合与现有 Subject-scoped active-only 列表契约不一致。该问题应先在设计层明确，再决定是否需要修订 DEV-TASK-119 / 新建服务契约任务。UML 关系及 multiplicity 同样等待 ProjC 权威关系契约，不应由前端先行假设。

## 8. P1-01 / P1-02 逻辑契约候选交付（2026-12-23）

Owner 后续明确授权逻辑服务契约设计后，已在中央文档仓库提交以下候选：

| 前置项 | 候选契约 | 精确 blob | 状态 |
|---|---|---|---|
| P1-01 统一对象集合成员来源 | [HCI-01 Goal-chat 统一 Domain Object 集合成员契约 V0.1](../../设计/HCI-01-Goal-chat-统一-Domain-Object-集合成员契约-V0.1.md) | `e149c7504a24a8e7acd42245a66ccf0036319a0d` | DRAFT |
| P1-02 ProjC 关系契约 | [ProjC 技术关系逻辑与读取契约 V0.1](../../认知/ProjC-技术关系逻辑与读取契约-V0.1.md) | `30bb66044c72d5609a802f4e2020a38cc5c856cc` | DRAFT |

关键语义：
- P1-01：ProjC 是技术 DomainObject 成员权威；集合按服务端授权 Project scope 解析，与 Subject activation 分离；集合完整性不足时不得将缺失对象解释为不存在或 Inactive。
- P1-02：关系必须具有稳定身份/修订、明确 kind、端点角色、方向、多重性；aggregation/composition 只能由 ProjC 显式定义后表达。历史 `depends_on` / `implements` 不自动成为新重写的已批准 kind。

未决项仍阻塞生产实现：P1-01 M-01…M-06；P1-02 R-01…R-10（另显式标注 O-01/O-02/O-07/O-09 均 DEFERRED）。两个候选均未冻结 API/DTO/schema，未创建服务协议，未修改源代码/数据库，未执行 CUT。独立评审和 Owner 接受仍待完成。


## 9. DEV-REVIEW-079 F-03 事实刷新（2026-12-23）

重新读取 GitHub PR #13：状态 OPEN、Draft、未合并；当前 head 为 `3f87415c4b9a4b509778507842c9191bde64750a`。本报告 §1 与 §5 中此前的旧 head 引用已刷新为该 SHA。该事实刷新不改变 PR 状态，也不构成合并、Ready 或实现授权。


## 10. F-02 canonical identity 边界修订（2026-12-23）

Explorer 技术 DomainObject identity 固定为 `PROJC` / 小写 `projc/<object_type>/<object_id>`。DEV-TASK-119 Domain Context 的通用 authority resolver 仍可包含 `delivery/...`，但该引用命名空间不构成 Explorer membership，不能映射或合并为 ProjC identity。该边界已同步至 P1-01 候选（blob `31c3cb73978a5518adbafc36865b9288584ddc51`）、View Model（blob `9524af68bf1d0c6a4639e40e43a3b929e00723c2`）及 Domain Context（blob `dd0e5d1323d6b763a167e659eb98c9eac949e598`）。跨 Project objectId 唯一性仍未获 ProjC 提供方证明，不能仅凭字符串相同去重；见 P1-01 M-08。
