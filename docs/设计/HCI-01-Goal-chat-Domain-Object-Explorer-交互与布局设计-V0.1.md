# HCI-01 Goal-chat Domain Object Explorer 交互与布局设计 V0.1

- 日期：2026-12-23
- 状态：**ACCEPTED WITH CONDITIONS — Owner 有条件接受设计；独立评审及实现前置契约仍待完成**
- 关联任务：[DEV-TASK-123](../开发/任务/DEV-TASK-123-HCI-01-Domain-Object-Explorer交互与布局设计收敛.md)
- 上位技术契约：[Domain Object 可视化技术设计与 View Model 契约 V0.1](HCI-01-Goal-chat-Domain-Object-可视化技术设计与-View-Model-契约-V0.1.md)
- 实现目标仓库（未来）：`Idevance/ai-pm-frontend`
- 原型基线：Domain Object Explorer HTML prototype V0.5（仅讨论原型，不是生产实现或数据契约）

## 1. 目标与原则

定义 Goal-chat Domain Object Explorer 的对象呈现、Subject 激活视角、关系表达、自动布局和手工布局交互。它是可探索的领域对象地图，不是领域对象编辑器。

1. **对象集合稳定，Subject 视角变化**：Goal-chat 具有统一 Domain Object 集合；切换 Subject 不改变对象集合，只改变该 Subject 的激活呈现与布局权重。
2. **权威关系与激活关系分离**：Domain Object 之间的正式关系来自 ProjC；Subject 与 Domain Object 的激活关系属于 Goal-chat 侧独立状态。
3. **当前焦点突出，全局结构保留**：当前 Subject 激活对象靠近中心；未激活对象仍然可见但降低视觉权重。
4. **自动布局可被用户控制**：用户可拖动对象、锁定位置；自动布局只调整未锁定对象。
5. **只读对象，非只读视图**：允许选择、检查、拖动和调整视图；不允许直接修改 Domain Object 权威内容。领域变更继续遵循 AI-PM CUT 流程及 ProjC 自身治理。

## 2. 对象集合与 Subject 激活

### 2.1 Goal-chat 统一对象集合

- Explorer 节点集合属于 Goal-chat，不属于某个 Subject。
- 切换 Root / Child Subject 时，节点集合保持一致；同一个 canonical ref 只对应一个节点。
- 同一对象可被多个 Subject 激活，不复制节点。
- 对象身份使用稳定 ProjC canonical ref：authority 固定为 `PROJC`，canonical 文本形式为小写 `projc/<object_type>/<object_id>`；不使用 SVG element ID 或布局坐标作为领域身份。DEV-TASK-119 的 `delivery/...` 是通用 Domain Context 引用，不属于 Explorer 技术 DomainObject membership。该身份边界已在 P1-01 候选中对齐，但 P1-01 仍待独立评审与 Owner 接受；跨 Project objectId 唯一性仍待 ProjC 提供方证明。
- ProjC 仍是 Domain Object 技术事实、对象内容与正式关系的唯一领域权威；KB、PC 不构成并列对象权威。**领域权威归属与当前 Alpha canonical ref 的可解析状态是两个不同问题**；Explorer 的 identity namespace 固定为 ProjC，但这不意味着 ProjC Alpha 已可解析。通用 Domain Context 的 `delivery/...` 不属于 Explorer membership。
- Goal-chat 对象集合如何形成和读取，必须由服务契约明确；本设计不假设 ProjC 已提供 Goal-chat-scoped API。

### 2.2 Subject Activation

- 激活关系绑定 `(goalChatId, subjectId, DomainObjectRef)`。
- 各 Subject 激活状态独立；父/子/兄弟 Subject 之间不自动传播。
- Subject 切换只切换激活快照，不创建、删除或复制 Domain Object。
- 详情可以显示跨 Subject 激活名单/数量，但只有在服务提供完整 Goal-chat 范围数据时才显示；不完整时不得推断。

### 2.3 视觉状态

| 状态 | 语义 | 视觉建议 |
|---|---|---|
| 当前 Subject Active | 当前 Subject 明确激活 | 正常不透明度、强调描边/激活标识 |
| 当前 Inactive、其他 Subject Active | 当前未激活但被其他 Subject 激活 | 中低不透明度 |
| 当前 Inactive、跨 Subject 摘要 Unknown | 当前状态明确未激活，但其他 Subject 状态未知 | 保留 Inactive 标识；附加“跨 Subject 未知”标识，不套用其他 Subject Active 或全部 Inactive 的视觉样式 |
| 所有 Subject Inactive | 已知没有 Subject 激活 | 更低不透明度 |
| Pending | 激活操作在途 | 保持可辨识，等待标识，位置暂时稳定 |
| Unknown | 无法确定当前 Subject 激活状态 | 独立问号/纹理；不得伪装 Inactive |
| Unavailable | 对象/数据通道不可用 | 按上位契约降级呈现；不伪造数据 |

透明度可从 Active 100%、其他 Subject Active 约 60%、全部未激活约 40% 开始调试；这些是视觉参数，不是领域语义。降低透明度不得使标题、边界或交互目标不可辨认。

**数据约束**：区分「其他 Subject Active」与「所有 Subject Inactive」需要完整的 Goal-chat 激活摘要。只有当前 Subject 快照时，不能推断跨 Subject 状态，应显示 Unknown 或不显示跨 Subject 统计。

**复合降级规则（F-01）**：当当前 Subject activation snapshot 完整、对象当前状态明确为 Inactive，但跨 Subject 摘要缺失、不完整或不可用时，当前状态仍呈现为 Inactive，并独立附加“跨 Subject 未知”标识；不得把它改写成当前 Subject Unknown，也不得呈现为“其他 Subject Active”或“所有 Subject Inactive”。

## 3. UML-inspired 关系表达

### 3.1 关系线

| 权威关系语义 | 视觉编码 | 使用条件 |
|---|---|---|
| Association | 实线 | 权威 kind 明确表示关联 |
| Directed Association | 实线 + 开放箭头 | 权威契约明确给出方向 |
| Dependency | 虚线 + 开放箭头 | 权威 kind 明确表示依赖及方向 |
| Aggregation | 空心菱形 | 权威关系明确表达整体-部分聚合 |
| Composition | 实心菱形 | 权威关系明确表达组合及生命周期语义 |

- 关系名称显示在线旁；密集时可在 hover/selection 时增强，避免标签重叠。
- 不得从对象名称、类型或业务常识推断关系类型、方向、聚合或组合语义。
- 未映射的 kind 使用中性普通连线，并在详情中显示原始权威 kind。
- 关系线表达 ProjC 正式领域关系；Subject activation 不画成 Domain Object 之间的边。

### 3.2 Multiplicity

支持 `1`、`0..1`、`*` / `0..*`、`1..*`、`m..n`。多重性标注在关系端点，描述该端点对应的对端对象数量。例如 `1 —— 1..*` 两端标注各自独立，不能交换。

端点 X 的多重性表示：针对对端的**单个对象实例**，与该单个对端实例相关联的 X 端对象数量下界/上界。两端分别按各自对端实例解释，不能互换。只有 ProjC 权威关系契约实际提供且明确其语义类型的端点多重性时才显示数字。缺失时不补默认值、不从关系类型推断。当前上位技术契约的关系形状尚未明确方向和 multiplicity 字段，属于契约依赖，不得在 fixture 之外宣称为生产事实。

### 3.3 悬空关系与端点可见性

- **默认规则：整条关系隐藏。** 只要任一端点对当前读取主体不可见、无权访问、缺失、已退役、无法解析，或其可见性无法确认，就不得在 Explorer 中返回或呈现该关系。
- 不得在来源节点、节点详情、关系详情、关系计数、筛选结果、搜索结果或其他 UI 状态中显示 unresolved/dangling 提示或任何可推断该关系存在的信息。
- 不得伪造目标节点，也不得以隐藏目标、保留来源端关系线/徽标、显示占位端点或显示“关系不可用”等方式绕过整条关系隐藏规则。
- 只有在完成安全审查且 Owner 明确批准一种不泄露关系/端点存在性的匿名表示后，才可另行定义例外；该例外不得由前端自行推断或启用。
- 隐藏关系不改变对象激活状态；关系缺失不得被解释为对象不存在或未激活。

## 4. Activation-centered 自动布局

### 4.1 布局优先级

1. 当前 Subject Active：最高中心吸引权重。
2. 多个 Subject 共同 Active 且当前 Subject Active：在当前 Active 集合内优先靠近中心；此规则仅在跨 Subject 摘要完整时启用。
3. 仅其他 Subject Active：中低权重，位于激活核心外围；此规则仅在跨 Subject 摘要完整时启用。
4. 所有 Subject Inactive：最低权重，优先位于外圈；此规则仅在跨 Subject 摘要完整时启用。
4a. 当前 Subject Inactive、跨 Subject 摘要 Unknown：保留当前已知 Inactive 状态，但不参与“仅其他 Subject Active / 所有 Subject Inactive / 多 Subject 共同 Active”的分类与权重推断；优先保持已有位置稳定。首次布局时使用中性、非中心吸引的保守位置，不得将其标为“所有 Subject Inactive”。
5. Unknown / Unavailable：不参与激活权重推断，尽量保持位置稳定。
6. Pending：请求完成前避免因短暂状态频繁移动。

共同激活只影响布局优先级，不合并对象、不改变对象身份或正式关系。

### 4.2 算法要求

- Alpha 使用轻量、确定性、可测试的布局算法；不因中心聚合引入重型布局运行时依赖。
- 先按激活优先级分配中心/中间/外围候选区域，再结合正式关系安排位置。
- 相同输入和布局偏好应产生稳定结果，避免随机抖动。
- 节点尺寸和标签长度参与碰撞检测；不能只检测节点中心点。
- 检测节点矩形相交；发生碰撞时确定性地移动/重新分配未锁定节点，达到可读间距或明确报告空间不足。
- 关系线与标签尽量避开节点主体；密集边可用不同曲线路径。
- 视口变化只重新布局未锁定节点；坐标属于视图状态，不写入领域数据。

### 4.3 Subject 切换

- 对象集合不变，激活态与未锁定节点布局权重更新。
- 未锁定节点平滑过渡至新位置；不得突然跳变。
- 动画期间仍可辨识和操作；不得短暂显示旧 Subject 状态为新状态。
- Unknown / Unavailable 不参与中心吸引；用户锁定位置优先于自动布局。

## 5. 手工布局与位置锁定

- 用户可拖动任意节点避开遮挡；拖动只改变视图坐标，不修改对象、关系、激活记录或 ProjC 数据。
- 拖动完成后节点自动锁定位置，防止 Subject 切换或自动布局将其移回。
- 关联线和标签随节点移动；拖动与单击选择必须区分，拖动不得误触发选择。
- 对象详情提供锁定/解除锁定操作；锁定是视图偏好，不是领域属性。
- 锁定节点作为固定障碍物；自动布局只调整未锁定节点。解除锁定后重新参与自动布局。
- 手工位置在当前 Goal-chat Explorer 会话内跨 Subject 保留；跨刷新/设备/用户持久化不在 V0.1 承诺范围。
- 「重置布局」清除本会话全部手工锁定位置并重新计算布局，不改变领域数据或激活记录。
- 锁定节点间发生碰撞时不得静默移动锁定节点；可移动未锁定节点或提示用户处理。

## 6. 交互与详情

- 单击节点：选择并显示只读详情。
- V0.1 Explorer 不提供 Activate / Deactivate 操作入口；激活/取消激活意图由 Goal-chat 的其他已授权交互入口发起。Explorer 仅反映服务提供的权威状态。
- Pending 仅表示 Explorer 从服务/应用状态接收到的外部激活或取消激活操作正在处理中；Explorer 不自行创建该操作，也不因显示 Pending 而推断操作来源或成功结果。
- 拖动节点：手工调整位置并自动锁定。
- Subject 切换：只改变激活视角和未锁定节点布局；对象集合不变。
- 关系详情：显示 kind、label、方向（若权威提供）、两端 canonical ref、多重性（若权威提供）。
- 节点详情：显示 ProjC canonical ref、对象类型、生命周期透传值、当前 Subject 激活态、可用性和正式关系。
- 跨 Subject 激活名单/数量仅在完整 Goal-chat 范围数据可用时展示。
- 不提供标题、类型、生命周期、关系或多重性的编辑器；不在 Explorer 中创建/批准/派发 CUT。

## 7. 视觉通道

| 视觉通道 | 表达内容 |
|---|---|
| 不透明度 | 当前 Subject 关注程度 |
| 填充/徽标 | Active / Pending / Unknown / Unavailable |
| 描边/双环 | 选择与焦点，独立于激活状态 |
| 空间距离 | 与当前 Subject 激活集合的布局关联程度 |
| 线型/箭头/菱形 | ProjC 权威关系语义 |
| 端点文本 | ProjC 权威 multiplicity |
| 锁定标识 | 用户视图偏好，不是领域状态 |

颜色不能作为唯一状态提示；状态还需文字、图标、纹理或可访问性属性冗余表达。

## 8. 数据与架构边界

1. ProjC 是 Domain Object 唯一权威来源；KB、PC 不作为并列领域对象权威。
2. Subject activation 是 Goal-chat 侧关系，不修改 ProjC 对象内容。
3. Renderer 只消费 RenderModel 并上抛意图，不持有权威状态或直接写服务。
4. 布局坐标、锁定位置、选择态属于视图状态，不进入 DomainObjectData / ProjC。
5. 现有技术契约的 `listObjects(subjectId)` 与 Goal-chat 统一对象集合语义存在待核验张力；正式实现前必须明确 Goal-chat scope 的对象集合来源，Subject activation snapshot 则按 subjectId 独立读取。
6. 现有 DEV-TASK-119 契约只列出当前 Subject active refs，未定义跨 Subject 完整对象集合或激活摘要。不得遍历前端已加载 Subject、解析 cognition_digest 或猜测关系来补齐。
7. 现有关系 DTO 尚未明确方向和 multiplicity；前端不得猜测。需要以 ProjC 当前权威模型/服务契约核验；缺失时另立契约设计，不在 UI 中虚构。
8. HTML fixture 的关系类型、方向、多重性和跨 Subject 统计只是示意数据。

## 9. 验收标准

- [ ] 切换 Subject 时统一 Domain Object 节点集合保持一致。
- [ ] 同一对象可被多个 Subject 激活；状态互不传播。
- [ ] Active / 其他 Subject Active / 全部 Inactive / Pending / Unknown / Unavailable 不混淆。
- [ ] 当前 Subject Active 对象总体靠近中心；共同激活对象在当前 Active 集合内更靠近中心。
- [ ] 未激活对象透明度降低但仍可读；关系与身份保持。
- [ ] Unknown / Unavailable 不被误判为 Inactive。
- [ ] Subject 切换时未锁定节点平滑过渡，锁定节点位置保持。
- [ ] 拖动自动锁定；关系随动；拖动不误触发选择。
- [ ] 自动布局不移动锁定节点；能处理未锁定节点碰撞。
- [ ] 可解除锁定；重置只清除本会话视图偏好。
- [ ] UML 关系类型、方向、聚合/组合及 multiplicity 仅按权威数据表达。
- [ ] 多重性按端点显示；缺失数据不推断默认值。
- [ ] 任一端点不可见、缺失、退役、解析失败或可见性未知时，整条关系在图、详情、计数、筛选与搜索中均隐藏，不泄露关系存在性。
- [ ] 不存在默认 unresolved/dangling 提示；匿名表示仅可在安全审查与 Owner 明确批准后另行启用。
- [ ] 详情只读，CUT 边界不变。
- [ ] 布局状态不写入 ProjC 或激活权威记录。

## 10. 未决依赖

| 依赖 | 现状 | 处置 |
|---|---|---|
| Goal-chat 统一对象集合来源 | 现有 Subject active-only 列表不足 | 需定义 Goal-chat-scoped 显式对象成员来源 |
| 跨 Subject 激活摘要 | 未确认完整读取能力 | 缺失时不展示跨 Subject 名单/数量，不推断 |
| ProjC 关系方向、kind、multiplicity | 当前 alpha 契约未提供关系面 | 只读核验；缺失时单独设计服务契约 |
| canonical ref authority 编码与规整 | VM 契约勘误⑧将 Explorer AuthorityDomain 收敛为 `PROJC`；DEV-TASK-119 定义更宽泛的通用引用解析命名空间，Alpha 可解析 `delivery/...`、`projc/...` unavailable | 消费者边界已对齐：Explorer 只接受 `projc/...`；`delivery/...` 仅属通用 Domain Context，不属于 Explorer membership。跨 Project objectId 唯一性仍由 ProjC 提供方证明（P1-01 M-08） |
| ProjC 读侧服务/协议 | congition clean rewrite 尚无服务 API | 依 TB-006 另行设计/批准 |
| 布局偏好持久化 | 不属于 V0.1 | 仅会话内保留 |
| 透明度、间距、动画时长 | 视觉调参项 | 浏览器验收后调整 |

### 10.1 2026-12-23 源契约核验补遗

只读核验发现：

- DEV-TASK-119 Domain Context V0.1 的 Subject domain-object 列表只解析该 Subject 的 active refs；没有 Goal-chat 全局对象集合或跨 Subject 激活摘要。
- DEV-TASK-119 §2.3 / §8 R-5 明确 alpha 不提供 `relations`。
- `Idevance/congition/main@3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5` 是 clean rewrite skeleton；README 声明服务代码、schema、API 尚未建立。旧 ProjC 基线不自动构成新服务契约。
- 因此，当前不能声称生产数据已提供 Association / Dependency / Aggregation / Composition、关系方向或端点 multiplicity；也不能从当前 Subject 快照推断其他 Subject 激活情况。
- `Idevance/ai-pm` PR #83 当前 OPEN / unmerged，head `2a9ea04336b320e1384ebc6ac2ea410faf246a04`；`Idevance/ai-pm-frontend` PR #13 当前 OPEN / Draft / unmerged；本次 2026-12-23 复核 head `3f87415c4b9a4b509778507842c9191bde64750a`。本设计不改变两者状态。

证据详见 [DEV-TASK-123 Source Contract Reconciliation Report](../开发/报告/DEV-TASK-123-Domain-Object-Explorer-源契约核验报告-2026-12-23.md)。本补遗不冻结新 API、不授权代码实现；数据能力须由服务契约另行明确。

### 10.2 作者侧审查补遗（2026-12-23；NOT INDEPENDENT）

本补遗记录作者侧定向审查发现的边界澄清，不替代 DEV-REVIEW-079 要求的独立评审，也不构成 Owner 设计接受。

**P1-01 — Goal-chat 统一对象集合的成员来源**

- 当前 Subject active-only 列表不能作为统一集合的完整来源；「曾经激活过」也不能作为隐式成员资格规则。
- 后续服务契约必须显式定义 Goal-chat-scoped membership：至少明确成员的创建/加入来源、移除/归档语义、授权范围、分页/完整性标识，以及 canonical ref 去重规则。
- 本设计不预设该来源一定是手工加入、CUT 自动加入或全量 ProjC 检索；这些属于待 Owner 决策的产品/服务契约问题。
- 在成员来源契约明确前，Explorer 的统一集合仅是产品设计不变量，不能宣称已有生产 API 可供实现。

**P1-02 — ProjC 关系表达的权威字段**

- 当前 alpha 契约未提供 `relations`；不能将现有旧 ProjC 基线字段直接投射到 congition clean rewrite。
- 未来关系契约至少需明确稳定关系身份、source/target 端点、关系 kind、方向语义、端点 multiplicity（若有）、关系可用性/解析失败语义及版本/来源。
- 只有契约显式提供的字段才可呈现；方向分为明确有向、明确无向、未知/未提供三态。未知方向可以不画箭头，但必须标记“方向未知/未提供”，不得称为无向。缺失 multiplicity 时不显示数字；未知 kind 使用中性线型和原始 kind 文本。
- Aggregation / Composition 不得仅靠 kind 名称猜测；必须有权威语义定义其整体-部分端点及生命周期含义。
- 关系修订须固定引用不可变 kind-definition revision；多重性必须区分关系实例内参与者基数与对象参与关系数量约束。
- 若任一端点对当前调用主体不可见，默认隐藏整条关系，不泄露端点存在性、kind、角色数量或其他关系元数据；匿名悬空呈现须另经安全审查与 Owner 批准。

**P2-01 — Unavailable 分层**

| 情况 | 图/节点呈现 | 不允许的推断 |
|---|---|---|
| 单对象明确 unavailable | 保留该节点身份，标记对象不可用；激活呈现按上位 VM 规则为 unknown | 不推断 inactive 或删除节点 |
| 统一对象集合通道 unavailable | 显示集合级降级状态；不伪造节点 | 不把空结果解释为集合为空 |
| 当前 Subject 激活快照 unavailable/partial | 已知对象仍可显示，激活状态为 unknown | 不推断 inactive 或其他 Subject 状态 |
| 跨 Subject 摘要不可用 | 仅隐藏跨 Subject 名单/计数或标记 unknown | 不推断全部未激活 |

节点级 unavailable 与集合/激活通道失败必须使用不同层级的提示，不能共用一个模糊的「不可用」徽标。

**P2-02 — 确定性布局补充**

- 同优先级节点排序：先 canonical ref 字典序；若需分组，先按权威 objectType，再按 canonical ref。不得使用随机数或不稳定的加载顺序。
- 布局输入应包含节点尺寸、标签包围盒、锁定节点坐标、视口尺寸及稳定的关系端点；相同输入必须产生相同输出。
- 锁定节点作为固定障碍物；未锁定节点按稳定顺序分配最近的可用候选位置，并检测完整节点矩形与安全间距。
- 若在当前视口内无法找到满足间距的可用位置，优先扩展可滚动画布/布局范围；仍无法满足时保留锁定节点并显示布局拥挤提示，不得覆盖或移动锁定节点。
- 关系线/标签避让属于次级优化；不得为了边线美观破坏节点不重叠和用户锁定约束。

**P2-03 — 会话边界补充**

- 「当前 Goal-chat Explorer 会话」定义为同一 Explorer 视图实例从挂载到卸载的生命周期；Subject 切换不结束该会话。
- 视图卸载、页面刷新、重新打开 Goal-chat 或在另一设备/浏览器打开时，不承诺恢复手工位置与锁定状态。
- 同一视图实例内切换 Subject、切换回此前 Subject 或触发自动重新布局，均保留用户锁定位置；「重置布局」显式清除该实例内全部锁定位置。

这些补充仅收敛前端交互语义，不冻结新 API/DTO，不改变 ProjC 权威模型，也不授权实现。

## 11. 授权边界

本文件仅为产品交互与布局设计候选。它不授权：
- 修改 ai-pm-frontend 代码或 PR #13；
- 合并 PR #13、转为 Ready 或开始 Workspace 正式集成；
- 修改 ProjC schema/API、激活持久化或服务端契约；
- 新增/改写 ProjC 权威关系字段；
- 直接编辑 Domain Object；
- 创建、批准、确认或派发 CUT；
- 引入 Three.js 或重型布局依赖。

后续实现须在独立评审及 Owner 接受后另行创建并授权实现任务。

## 12. Owner 设计接受决定（2026-12-23）

**决定：ACCEPT WITH CONDITIONS。**

Owner 接受本文件所定义的产品交互与布局方向，接受范围包括：

- Goal-chat 统一 Domain Object 集合与 Subject 独立激活视角；
- Active-centered 自动布局、状态透明度分层及 Subject 切换过渡；
- 节点拖动自动锁定、手工解锁、重置布局与锁定节点避让；
- UML-inspired 关系呈现规则及权威字段约束；
- ProjC 权威边界、只读详情及 CUT 治理边界。

**接受条件：**

1. DEV-REVIEW-079 必须由非作者评审人基于本次接受的准确设计 blob 独立评审；作者侧审查不得替代该评审。若独立评审提出实质性问题，应先修订并重新提交 Owner 确认。
2. P1-01（Goal-chat 统一对象集合成员来源）必须在实现任务启动前由正式服务契约明确，不能由前端猜测或用 Subject active-only 列表代替。
3. P1-02（ProjC 关系契约）必须在任何生产关系可视化实现前明确权威关系身份、端点、kind、方向、多重性及语义；缺失字段不得推断。
4. 本次接受不授权前端代码实现、API/DTO/schema 修改、ProjC 数据变更、CUT 操作、PR #13 合并或 Workspace 集成。相关工作须另行形成任务并获得明确授权。

本决定接受的是产品设计方向，不代表上述数据能力已存在，也不代表实现条件已满足。

## 13. 版本记录

- 2026-12-23 V0.1：形成统一对象集合、Subject 独立激活、UML-inspired 关系与多重性、激活中心布局、透明度、手工拖动/锁定、碰撞处理及只读边界；同步登记源契约缺口。
- 2026-12-23 Owner 决定：ACCEPTED WITH CONDITIONS；独立评审及 P1-01/P1-02 实现前置契约仍须完成。


### 10.3 作者参与的安全一致性修订（2026-12-23；NOT INDEPENDENT）

依据 DEV-REVIEW-080 第二轮反方审查 F-06，§3.3 已改为端点不可见/不可确认时默认隐藏整条关系；删除来源节点或详情中的默认 unresolved 提示。该规则同时适用于节点/关系详情、计数、筛选与搜索。匿名悬空表示必须经过安全审查并由 Owner 明确批准。此为作者参与修订，不替代非作者独立评审。

### 10.4 DEV-REVIEW-079 有界修订处置（2026-12-23）

本节逐项记录独立评审发现的处置。修订不改变产品方向，不构成 P1 契约接受或实现授权。

| Finding | 级别 | 处置 | 当前状态 |
|---|---|---|---|
| F-01 跨 Subject 摘要不可用时的复合降级映射 | P2 | §2.3 增加“当前 Subject Inactive + 跨 Subject Unknown”独立呈现；§4.1 禁止将该复合态归入其他 Subject Active 或全部 Inactive，并规定位置稳定/中性布局 | 已按设计层修订；待 Owner 确认 |
| F-02 canonical authority / identity 跨契约不一致 | P2 | §2.1 明确领域权威与 canonical ref 前缀不是同一概念；§10 登记 VM 契约与 DEV-TASK-119 的 authority/解析差异。最终 canonical 形式、大小写、作用域与去重规则交由 P1-01 契约统一 | 已登记；**契约层仍未解决**，不得据此冻结身份格式 |
| F-03 PR #13 head 引用过期 | P3 | §10.1 刷新为 2026-12-23 实测 head `3f87415c4b9a4b509778507842c9191bde64750a`；源契约核验报告同步刷新 | 已修订 |
| F-04 multiplicity 端点语义基准不够精确 | P3 | §3.2 明确端点 X 的基数针对对端单个对象实例解释 | 已修订 |
| F-05 Pending 意图来源未定义 | P3 | §6 明确 V0.1 Explorer 不提供 Activate/Deactivate 入口；Pending 仅反映外部已授权入口发起、由服务回报的在途操作 | 已修订 |

F-02 仍是 P1-01 契约工作面中的未决一致性问题。即使本设计文档已登记该问题，也不代表 membership 契约、VM 契约或 DEV-TASK-119 已完成同步。上述文档修订须由 Owner 确认；DEV-REVIEW-080 仍独立进行，两个 P1 契约仍须分别经非作者评审和 Owner 接受。

- 2026-12-23 F-02 修订补充：Explorer identity namespace 固定为 `PROJC` / `projc/...`；DEV-TASK-119 的 `delivery/...` 保持通用 Domain Context 引用用途，不进入 Explorer membership。跨 Project identity 唯一性未被推断，留在 P1-01 M-08 由 ProjC 提供方证明。该修订仍待 DEV-REVIEW-080 独立评审及 Owner 对 P1-01 的正式接受。
