# HCI-01 决策登记册 V0.3

- 日期：2026-12-20
- 状态：**Working decision register；包含用户已确认原则与待裁决提案**
- 上级设计：[HCI-01 人机交互与目标驱动协作架构 V0.3](HCI-01-人机交互与目标驱动协作架构-V0.3.md)
- 关联上下文分析：[AI-PM 上下文能力映射与差距分析 V0.1](../架构/HCI-01-AI-PM-上下文能力映射与差距分析-V0.1.md)
- 讨论来源：《改进人机交互方式》及 (1)、(2)、(3) 连续讨论串。

本登记册区分 **User-confirmed**、**Proposed** 和 **Open**。用户确认某项方向不等于已经批准其物理实现、API、数据库或实施任务。

## 1. 用户已确认的架构决策

| ID | 决策 | 关键约束 | 状态 |
|---|---|---|---|
| HCI-D01 | Equal Collaborators | 人与 AI 认知/协作平等；最终授权权属于人 | User-confirmed |
| HCI-D02 | User-Initiated Interaction | AI 不得主动 outreach；仅在用户发起的当前交互内主动协作 | User-confirmed |
| HCI-D03 | Capability Request & Authorization | AI 可请求能力；请求不等于授权；人可 grant/deny/narrow/revoke | User-confirmed |
| HCI-D04 | PC/ProjC/KB ordinary read boundary | 当前执行上下文已有权限时，不需要额外 HCI per-read prompt；不产生新权限 | User-confirmed |
| HCI-D05 | Separate capability taxonomy | read、test、shell、write、commit、PR、merge 分离授权 | User-confirmed |
| HCI-D06 | Goal-Centric Multi-Subject Architecture | Conversation → Goal → Multiple Subjects → Deliberation → Goal Assessment | User-confirmed |
| HCI-D07 | Multiple Goals per Conversation | 一个 Conversation 可有多个独立 Goal | User-confirmed |
| HCI-D08 | New Goal default | 明显不同的新想法默认新建 Goal；Goal Expansion 需用户确认 | User-confirmed |
| HCI-D09 | Goal owns scope | Goal 管理范围、成果和验收；Subject 服务于 Goal | User-confirmed |
| HCI-D10 | Dynamic Subject lifecycle | Subject 可创建、拆分、合并、暂停、恢复、废弃、重新审议 | User-confirmed |
| HCI-D11 | Preserve-and-Derive split | 拆分保留原 Subject 并创建派生 Subject | User-confirmed |
| HCI-D12 | Preserve-and-Integrate merge | 合并保留原 Subject 并创建整合 Subject | User-confirmed |
| HCI-D13 | Independent Perspectives + Shared Deliberation | User Perspective、AI Perspective、Shared Deliberation State | User-confirmed |
| HCI-D14 | LLM-maintained cognition | LLM 自动维护，用户可纠正；不要求每条消息产生事件或逐项审批 | User-confirmed |
| HCI-D15 | Orthogonal cognition dimensions | Provenance、Epistemic Status、Endorsement 分开 | User-confirmed |
| HCI-D16 | Automatic Discovery, Explicit Adoption | 自动发现跨 Subject 相关信息；明确采用后才进入当前认知空间 | User-confirmed |
| HCI-D17 | Goal Synthesis & Assessment | Subject Outcomes、Goal Synthesis、Goal Assessment 分层 | User-confirmed |
| HCI-D18 | Assessment ≠ Acceptance | 普通探索 Goal 可 AI 标记 Achieved；正式项目成果需人工验收 | User-confirmed |
| HCI-D19 | Preserve completed history | Goal 完成保留历史；重新打开不覆盖原完成记录 | User-confirmed |
| HCI-D20 | Evidence separation | Evidence 独立对象；Verification、Provenance、Endorsement 分开；Claim 显式关联 Evidence | User-confirmed |
| HCI-D21 | Adaptive Argument Structuring | 重要性驱动结构化；LLM 维护 Argument Graph；不强制每条消息形式化 | User-confirmed |
| HCI-D22 | Clarification direction | 区分必须澄清与可暂时假设/记录不确定性；避免每次不确定都打断用户 | User-confirmed direction |
| HCI-D23 | Reuse existing AI-PM mechanisms | 历史方向：曾建议优先复用 Discovery / Context Builder / Context Items / execution snapshots；对 Goal-chat 的直接实现复用已由 HCI-D24 取代。通用能力仅可在独立评估后复用，不继承旧 Conversation 业务语义 | Superseded for Goal-chat by HCI-D24 |

## 2. 重要不变量

1. **认知变化不等于自动决策变化。** A change in knowledge does not silently change an established conclusion. It creates a review obligation, not an automatic decision.
2. **共享引用，不共享所有权。** Subject/Goal 可引用其他认知项，但保留来源、版本和归属；使用方形成自己的解释。
3. **分歧可持续存在。** 不因追求表面一致而删除用户或 AI 的独立立场。
4. **AI 推断不等于事实。** AI suggestion 不等于 Human Decision。
5. **沉默不是认可或授权。**
6. **焦点切换不改变生命周期。** Active Focus 是导航状态。
7. **证据失效只触发检查。** 不自动证明结论错误。
8. **Assessment 不等于 Human Acceptance。**
9. **UI confirmation 不等于后端授权。** 授权必须由可信后端/执行层在使用时验证。
10. **设计归档不等于设计批准或实施授权。**

## 3. Temporal & Version Model — TM 裁决状态

以下五项已形成推荐设计，但在此前对话中，用户尚未逐项明确确认其完整规范化语义。因此保留为 Proposed，不能标为 User-confirmed。

| ID | 建议 | 当前状态 | 尚需确认的重点 |
|---|---|---|---|
| TM-01 | Event Sourcing：Cognitive Events append-only，不覆盖历史 | Proposed | 事件不可变边界、纠错事件与补偿事件的表达 |
| TM-02 | Bitemporal：区分 Valid Time 与 Recorded Time | Proposed | 不同认知项的有效时间区间、未知有效时间、时间精度 |
| TM-03 | Item Version、Subject Revision、Goal Revision 分层 | Proposed | 修订粒度、聚合边界和并发冲突处理 |
| TM-04 | Assessment/Synthesis 固定引用其评估/综合的精确版本 | Proposed | 是否还固定 Evidence version、Context Manifest 和 policy version |
| TM-05 | 变化触发依赖检查和 Review Required，不自动覆盖既有结论/决定 | Proposed | 依赖传播范围、循环依赖、重新审议优先级与关闭条件 |

补充技术约束建议：
- Recorded Time 由可信服务端生成，LLM 不得伪造。
- 事件顺序不能只依赖时间戳；需要每个聚合的可靠 sequence / expected revision 或等价并发控制。
- Snapshot 可重建，必须标记已应用的事件序列/修订。
- 用户修订历史观点与外部事实变化是不同事件。
- Evidence invalidation 不自动证明 Conclusion 错误。

## 4. Context Orchestration — CM 提案状态

AI-PM 已有上下文能力映射见配套分析文档。以下是 HCI 层的提案，待用户进一步讨论确认：

| ID | 提案 | 状态 |
|---|---|---|
| CM-01 | 保留 Context Anchor / Context Items 既有语义，不将其改造成 Subject cognition | Proposed |
| CM-02 | HCI Orchestration 组合 L1–L5，不创建平行 Context Store | Proposed |
| CM-03 | Context Manifest 固定每次实际 AI Model Execution 的输入；每次调用独立、不可变，历史结果不随当前上下文变化 | User-confirmed |
| CM-04 | Cognitive Snapshot 与 per-execution Context Manifest 分离 | Proposed |
| CM-05 | Active Focus 是导航状态，不是 Goal/Subject lifecycle | Proposed |
| CM-06 | 自动发现跨 Subject 信息，但明确采用并记录来源版本 | User-confirmed principle; implementation semantics Proposed |
| CM-07 | 来源变化触发 Review Required，不自动覆盖使用方认知 | User-confirmed principle |
| CM-08 | 复用 Discovery 问答执行机制；HCI 提供通用询问策略 | User-confirmed direction |\n| CM-09 | 一次用户 Interaction 可组织为一个 Execution Group；其 Execution Graph 支持串行、并行分支和多路汇合 | User-confirmed |\n| CM-10 | Model Execution 与 Tool Execution 区分；每次 Model Execution 有独立 Manifest；Execution Graph 只表达因果/数据依赖，不代表认知认可 | User-confirmed |
| CM-11 | Manifest + Immutable Context Artifacts + Verifiable Final Payload：Manifest 记录执行实际上下文清单；Artifact 保存必要的不可变内容；最终 payload 至少保存 hash 和精确组装记录 | User-confirmed |

### 4.1 Context Manifest 执行粒度 — 已确认

用户已确认：Context Manifest 的基本粒度是每一次实际 AI Model Execution。

- 一个用户消息可以触发多个 Model Execution；每次调用各有独立 Manifest。
- Manifest 固定该次执行实际使用的上下文事实、来源版本及 omission/truncation 信息。
- 不要求复制全部外部正文；使用精确版本/hash 和适当的输入保留策略。
- 共享缓存或共享上下文片段不得导致不同 Execution 共用同一份历史 Manifest。

仍待设计：Execution 父子/因果关系、同一用户消息触发的多次调用如何分组、上下文复用与 Manifest 独立性的边界。

### 4.3 Manifest 内容与持久化边界 — 已确认

用户已确认采用 **Immutable Execution Context Manifest + Immutable Context Artifacts + Verifiable Final Payload**：

- Manifest 至少记录 execution/group identity、Conversation/Goal/Subject 上下文范围、实际解析输入项、来源与精确版本/hash、Included/Referenced/Excluded/Truncated/Failed to Resolve 状态、选择原因、builder/policy 版本、预算与 omission 信息。
- Manifest 还需记录最终实际提交给模型的 payload hash，以及可解释最终输入如何由输入项和提示模板组装的精确记录。
- 每个输入必须引用可定位的不可变历史版本，或不可变 Context Artifact。Hash 只能验证一致性，不能恢复内容。
- Context Artifact 与 Manifest 分离：Artifact 保存必要的实际内容快照或可恢复内容；Manifest 保存执行清单及引用。无法保证长期可访问的外部来源，在审计/复现需要下保存快照；不要求每次复制全部外部正文。
- 最终 payload 原文是否持久化，由数据分类、隐私、安全和保留策略决定；不得仅凭 payload hash 声称可完整复现。
- 审计可验证是基本要求；完整执行复现是有条件能力。历史 Manifest/Artifact/原始结果不可覆盖，后续来源状态和 Review Required 通过追加状态/事件表达。

### 4.2 Execution Group / Execution Graph — 已确认

用户已确认：
- 一次用户发起的 Interaction 可以产生一个 Execution Group，组织该次交互触发的一组执行。
- Execution Group 内使用有向 Execution Graph，支持串行、并行分支和多路汇合，不限于树。
- Model Execution 与 Tool Execution 区分；每次 Model Execution 独立拥有不可变 Context Manifest。
- Execution Graph 表达执行因果与数据依赖，不代表认知认可、立场赞同或结论继承。
- Execution Group 不是 Goal、Subject 或 Conversation 的替代品；一个 Goal 可跨多次 Interaction，一次 Interaction 也可涉及多个 Goal。

仍待设计：节点状态和标识、重试/取消、工具结果消费、跨组恢复/后台执行，以及结果版本引用。

## 5. Clarification & Inquiry — 策略边界

已确认的方向：
- 不是每个未知都要问用户；
- 能安全继续时可采用明确的暂定假设；
- 非阻塞不确定性可以记录；
- 影响目标、权限、重要结论或正式交付的未知需要澄清；
- 复用 AI-PM 已有 Discovery / Interview question execution mechanism；
- 不创建第二套通用 Question/Answer 系统。

待进一步精化：
- 不同风险/影响等级的判定标准；
- 哪些不确定性必须阻塞，哪些允许继续；
- 问题数量、重复抑制和 defer/decline 的通用行为；
- HCI policy 与各业务 Discovery workflow 的接口边界。

## 6. AI-PM 复用与缺口摘要

| 领域 | 已核实存在的基础 | HCI 尚需补足/核验 |
|---|---|---|
| Conversation | Message、router、history | Goal/Subject-aware message selection |
| Context Anchor | Conversation-level Project/Repository locator | 不能替代 Context Manifest |
| Context Items | 对象级引用、版本/hash、生命周期 | cross-Subject adoption/dependency |
| Discovery Context Builder | Discovery 专用只读 prompt projection、预算与 omission | 通用 Goal/Subject orchestrator |
| Analysis Snapshot | Analysis Run 的 context_snapshot | 覆盖所有 AI execution paths 的 manifest audit |
| Task RunContract | Task/Run 级 GoalSnapshot、scope、criteria、policy | 不等同于 HCI Conversation Goal |
| Frontend Context UX | 历史执行上下文保留要求 | Goal/Subject Active Focus 和 cognition views |
| Cognition service | 当前旧 S2/S3 注入路径已退役，源码指向独立 cognition service | 需核实当前接口与真实供给路径 |

## 7. 来源与讨论归档说明

本版本整合以下连续讨论串中的实质决策和设计演进：
1. 《改进人机交互方式》
2. 《改进人机交互方式 (1)》
3. 《改进人机交互方式 (2)》
4. 《改进人机交互方式 (3)》

讨论内容已按架构主题归并，而不是逐条复制聊天记录。具体用户确认与待裁决边界以本登记册表格为准；若后续对话修改决策，应追加版本和决策历史，不覆盖既有决定。

AI-PM 现状核对基线：`82529535f1356e0e9e5e7954f738a1336a89ca5c`。本次是定向只读源码核对，不是完整实现审计。

## 8. 尚未授权事项

- 尚未批准 HCI-01 正式架构基线。
- 尚未批准任何数据库 Schema / migration。
- 尚未批准任何 API / protocol wire contract。
- 尚未批准新增服务、表、Context Store 或权限系统。
- 尚未授权代码实现、测试执行、写文件、commit 到实现仓库、PR、merge、发布或部署。
- 本仓库文档提交遵守 dev-ai-om 仅 main 工作流；提交本身不提升文档状态。

## 9. 修订记录

- 2026-12-20：从四个连续讨论串提取并整合 HCI-D01…D23；记录 TM 和 CM 的确认状态；关联 AI-PM Context Mapping 只读分析。状态为 Working register，非最终批准。\n- 2026-12-20：用户确认 Context Manifest 以每次实际 AI Model Execution 为独立不可变记录；Execution 父子关系与上下文复用策略仍待讨论。\n- 2026-12-20：用户确认一次 Interaction 可组织为 Execution Group，内部采用支持并行与汇合的 Execution Graph；Model/Tool Execution 分型，图关系不代表认知认可。

## 10. Outcome-Centric Retention 决策（已确认原则，细则待定）

**决策：系统优先维护完成 Goal 所需的有效认知状态，不以完整保存和重复加载所有讨论历史为目标。**

用户进一步明确区分：对后续讨论有价值、能够作为下一轮工作的基础的信息，应进入当前有效认知状态；讨论过程中“如何得到这个决定、由谁提出、经过怎样的讨论”等形成过程信息，通常不必进入下一轮上下文，可以归纳到精简记录中，供追溯和按需检索。

| 信息类别 | 默认处理 | 默认进入下一轮上下文 |
|---|---|---|
| 当前有效认知成果 | 维护在 Subject / Goal 当前状态中 | 是，按当前任务相关性选择 |
| 关键证据与来源引用 | 保留可定位的来源、版本和必要证据 | 仅加载当前判断所需部分 |
| 结论形成过程 | 归纳为 Formation Record / Decision Rationale，并链接来源 | 否，按需检索 |
| 历史讨论、临时推演、重复表达 | 不因发生过就自动成为长期认知；按后续保留策略处理 | 否 |
| 历史版本、重要修订与争议 | 保留必要索引和审议线索；具体保留期限待定 | 否，按需检索 |
| 执行 Manifest / Artifact | 记录实际执行输入和来源；内容保留按策略决定 | 不作为后续认知上下文自动加载 |

**关键区分：**
1. 信息是否值得保留；
2. 记录在保留期间是否允许覆盖；
3. 某次模型执行是否需要加载该记录。

三者独立。不可覆盖不等于永久保存；不默认加载不等于删除；可追溯不等于每次都注入完整历史。

**仍待设计，不视为本次确认：**
- Transient、Relevant、Cognitive、Decision、Evidence 等分类的正式定义及转换条件；
- 原始 Message、Cognitive Event、Formation Record、Context Artifact 的保留期限；
- 删除、匿名化、法律保留及用户撤回请求的处理；
- 哪些结论必须保存完整推理链或内容快照，哪些只需引用；- 由 AI 自动提取/更新认知成果的置信门槛和用户纠正机制细节。本决策不改变 Human Decision / Business Approval 必须由有权的人明确作出的原则，也不授权实现或数据迁移。## 11. 认知价值与共识状态分离（已确认）

**决策：对 Goal 有持续价值的认知项，即使存在分歧、尚未解决或没有形成共同结论，也应保留在其来源主体的独立认知视角中。**

- 用户观点保留在 User Perspective，不因 AI 反对而消失。
- AI 观点保留在 AI Perspective，不因用户尚未认可而消失。
- 分歧本身可以是后续讨论的重要认知成果。
- 保留不等于验证、认可或共识。
- Joint Conclusion 仍须双方明确认可；不得由沉默、未反对或单方认可推断。

认知价值与认可关系必须独立建模。是否达成共识，不是判断一项认知内容是否值得保留的唯一标准。

## 12. 持续增量认知维护与否定性成果记录（已确认）

**决策：LLM 在讨论过程中持续、增量地维护有实质价值的认知变化，不以讨论结束时的一次总结作为唯一保存时机。** 认知变化包括观点、事实/证据、假设、论证、分歧、结论、方案评估结果和未解决问题；普通消息不因此逐条转为长期认知项。

**决策：否定性成果必须与正面成果同等对待。** 对 Goal 有持续价值的否定结论、失败验证、被排除方案及未发现结果必须记录，不能只保留成功方案或正面发现。

记录时至少区分：
- **Disconfirmed**：证据否定某项具体主张。
- **Rejected**：评估后决定不采用某方案，不等于证明该方案客观错误。
- **Not Found**：在指定范围和条件下未发现，不等于证明不存在。
- **Failed Validation**：验证未满足预期，须记录验证条件、结果和已知限制。

否定性成果应保留适用范围、条件、不确定性和必要证据。条件或证据变化时重新审议，不静默覆盖。观点来源、认可关系、客观验证状态和人工决策必须分别表达。

## 13. 否定结论的适用边界与重新审议（已确认）

**决策：否定结论必须有适用边界、有依据，并且能够在条件变化时重新审议；不得将其解释为永久、无条件的禁令。**

重要否定结论应记录：
- Scope：得出结论时的环境、版本、配置、约束和适用条件；
- Evidence：测试、观察、证据或推理及来源；
- Boundary：实际否定的内容、覆盖范围和未验证范围；
- Reassessment Trigger：触发重新评估的条件或证据变化。

触发重新评估时，旧结论标记 Review Required，不得静默删除或改写；应在新条件下重新评估，形成新版本并说明与旧结论的关系。新评估可能确认、缩小、推翻或维持旧结论。重新审议不等于自动撤销旧结论。

此规则适用于 Disconfirmed、Rejected、Not Found、Failed Validation 等否定性成果；具体记录内容应符合各自语义，不能把“未发现”泛化为“不存在”，也不能把“不采用”泛化为“客观不可行”。

## 14. 否定结论重新评估触发条件（已确认）

**决策：否定结论的重新评估由适用条件或证据的实质变化触发；触发复核不等于自动推翻旧结论。**

触发类型包括：
1. 环境变化：运行环境、操作系统、部署环境等发生实质变化；
2. 版本变化：软件、依赖、模型或配置版本变化；
3. 约束变化：性能要求、预算、资源限制或验收标准变化；
4. 证据变化：出现新证据或反证，原证据失效或被修订；
5. 方法变化：测试方法、调查范围、验证能力或测量方式发生实质变化；
6. 时间敏感性：认知项达到自身定义的复核时间或有效期。

系统应定位受影响的认知项及其依赖关系，标记 Review Required，并按当前任务影响和紧迫性安排复核。复核完成前，旧结论仍保留，但必须连同其原适用范围和复核状态一起使用。条件变化本身不是旧结论错误的证据，也不授权系统静默撤销或改写旧结论。

时效性应按认知项的实际性质设置有效期或复核周期，不采用适用于所有认知项的统一固定期限。

## 15. 软件开发场景示例驱动设计与测试（用户已确认原则）

**决策：HCI-01 以软件开发协作为主要应用场景；用户与 LLM 的具体例子必须整理、标注并归档。后续领域设计、交互设计、接口/数据设计和测试用例应从这些例子推导，并检查设计对例子的覆盖情况。**

关键规则：
1. 用户提供的例子保留其原意和来源；LLM 补充的例子明确标记 AI-authored / Derived，不得冒充用户经历、真实项目事实或已确认需求。
2. 示例必须区分 Candidate、Reviewed、Accepted、Rejected、Superseded 等状态；AI 生成的假设性示例不能自动成为验收基准。
3. 示例应覆盖正常路径，也要覆盖边界、失败、否定结论、分歧、权限拒绝、恢复和重新评估。
4. 示例需关联认知规则、设计决策、预期系统行为、验收条件和测试用例。
5. 测试用例必须能追溯到已审阅场景和设计规则；测试失败应反馈检查场景、规则和实现假设，不能只为迁就实现而修改测试。
6. 示例库只保留有持续设计/验证价值的场景及必要来源引用，不意味着完整聊天记录默认进入上下文或永久保存。

初始 AI-authored 示例草案已加入架构文档第 16 节：
- SD-EX-01：只读代码评审与能力授权边界；
- SD-EX-02：特定环境下测试失败形成有边界的否定性认知；
- SD-EX-03：跨 Subject 发现证据但必须明确采用；
- SD-EX-04：用户与 LLM 对方案可行性存在分歧。

以上四项是待逐项审阅的 Candidate 示例，不是用户提供的真实案例，也不是已批准的完整验收标准。

建议追溯链：
`Scenario → Cognitive Items / Evidence → Design Rule / Decision → Expected Behavior → Acceptance Criteria → Test Cases`

本决策确认示例驱动设计与测试的方法，不等于批准实现、数据库/API 契约或启动测试执行。

## 16. 修订记录补充

- 2026-12-20：用户确认 HCI-01 应以软件开发为主要场景，将用户与 LLM 的例子完善并归档，作为后续设计和测试用例的验证来源；新增示例状态、来源标注和端到端追溯原则。

## 17. Candidate → Active 认知纳入规则（用户已确认）

**决策：LLM 可以自动将 Candidate 晋升为 Active，但必须明确其目标认知空间、来源主体/视角、晋升依据、认知性质及不确定性。** 晋升只表示纳入对应认知空间的当前有效状态，不代表事实验证、对方认可或双方共识。

规则：
- 用户明确表达且有持续价值的内容进入 User Perspective Active，不需要 AI 批准。
- LLM 独立形成且有持续价值的内容可进入 AI Perspective Active，明确标注 AI 来源、推理依据和不确定性。
- 双方讨论中的问题、证据和分歧可进入 Shared Deliberation State Active，不因此成为 Joint Conclusion。
- 跨 Subject / Goal 内容发现时先保持 Candidate；经当前 Subject 明确采用后，才能作为 Active Reference，保留来源归属和版本。
- External / Repository Evidence 可按相关性纳入 Active Evidence；Verification 独立记录，纳入不等于 Verified。
- Derived 内容必须保留来源链和推导关系。
- Candidate 可作为待核实线索参与讨论，但必须标明候选状态；不得静默作为当前有效认知前提。
- Active 仅表示纳入当前认知状态，Context Builder 仍按当前任务相关性选择，不代表每次执行都加载。

Lifecycle、Epistemic Status、Endorsement、Verification 是不同维度。例如 Active + Assumption + Unendorsed、Active + Fact + Verified、Active + Position + Contested 均为合法组合。

初始验证场景复用 SD-EX-01 至 SD-EX-04，详见架构文档第 17.4 节。状态转换的完整规范、归档/撤回/重新激活规则仍待讨论。

## 18. 修订记录补充

- 2026-12-20：用户确认 Candidate → Active 可由 LLM 自动完成，但须明确目标认知空间、来源归属、依据、认知性质和不确定性；用户观点无需 AI 批准；跨 Subject 内容必须明确采用；Active 不等于验证或共识。

## 19. Active 退出与认知项失效处理（用户已确认）

**决策：认知项退出 Active 时，必须区分生命周期状态与内容有效性。**

- **Archived**：不再属于当前 Active 状态，但仍有历史或参考价值；不表示错误或失效。
- **Superseded**：被明确的新认知项替代；必须保留新旧关系、原适用范围和历史；不表示旧项在所有条件下错误。
- **Invalidated**：不是与 Archived / Superseded 并列的生命周期状态，而是独立的有效性状态。失效依据、边界和影响范围必须记录；失效项可能仍需保持 Active，以提示当前工作不可继续把它当作有效前提。

转换规则：
- Active → Archived：不再需要，但没有明确替代项。
- Active → Superseded：有明确替代项，记录替代关系。
- 发现失效：标记 Invalidated 或 Review Required（依证据是否足以确认），检查受影响的论证、结论、Subject Outcome 和 Goal Synthesis；不自动删除或静默覆盖。
- 归档项重新使用前检查适用范围、证据和版本；恢复有效须记录新复核依据，不抹除旧失效记录。
- 用户修订观点时保留旧版本及修订关系，不静默改写。

软件开发验证场景见架构文档第 18.4 节。具体字段、事件类型、转换守卫和自动化策略仍待后续设计；本决策不构成实现授权。

## 20. 修订记录补充

- 2026-12-20：用户确认 Active 退出与认知项失效处理方向；明确 Archived / Superseded 是生命周期状态，Invalidated 是独立有效性维度。

## 21. Subject DDD 认知与双栏工作区（用户已确认）

| ID | 决策 | 状态 |
|---|---|---|
| DDD-01 | Domain Object 只有一份权威定义；PC 可以引用 ProjC 中的 Domain Object，不产生 PC/ProjC 两份领域对象或双重所有权 | User-confirmed |
| DDD-02 | Subject 不拥有 Domain Object；讨论期间 LLM 持续、增量维护当前 Subject 的领域认知，并保留讨论所需的完整 Domain Object 内容，而不只是 ID/引用 | User-confirmed |
| DDD-03 | Subject 的完整领域工作认知不是第二份权威定义；每次 Model Execution 的实际输入仍由 Context Builder 按任务相关性组装，并由独立 Manifest/Artifact 记录 | User-confirmed principle; implementation details Proposed |
| DDD-04 | 讨论阶段不提前强制把领域认知变化分类为新增/修改/删除；进入开发规划、生成 Development Task / WorkPackage 时，才比较当前权威模型与目标领域认知，确定实际领域或工程变更 | User-confirmed |
| DDD-05 | 讨论 UI 分为左侧 Chat 与右侧独立 Subject Workspace；Chat 用于交流，Subject Workspace 持续展示和管理当前 Subject 的认知状态 | User-confirmed |
| DDD-06 | 右侧 DDD 对象默认显示摘要；单击对象查看完整 Domain Object 详情。默认摘要是 UI 呈现策略，不缩减 Subject 所保留的完整领域认知 | User-confirmed |
| DDD-07 | 用户可主动刷新当前 DDD 设计；刷新后比较权威对象版本与 Subject 工作认知，更新认知并定位受影响认知项进行复核；刷新不等于正式修改权威模型 | User-confirmed direction |
| DDD-08 | 必须区分 Refresh、Cognitive Update、Formal Domain Change；刷新不授权修改权威领域对象，也不自动证明旧认知错误 | User-confirmed principle |

### 21.1 尚待设计，不视为已确认

- 权威 Domain Object 的具体身份、版本、快照与删除语义；
- Subject 完整领域认知的持久化表示，以及与 Context Artifact / Manifest 的精确边界；
- 主动刷新时的并发、失败、部分刷新、权限与来源不可用处理；
- 领域对象变化到 Cognitive Item 的依赖定位和 Review Required 判定细则；
- 右侧 Subject Workspace 的完整 IA、交互细节、响应式布局与可访问性；
- Development Task / WorkPackage 如何承载目标领域认知、变更分析和授权信息；
- 具体 schema、API、事件类型和自动化策略。

本组决策记录的是讨论形成的架构方向，不批准数据库/API 契约、实现、迁移或部署。

### 21.2 修订记录

- 2026-12-20：用户确认单一权威 Domain Object、Subject 持续维护完整领域工作认知、变更分类推迟到开发规划阶段；确认 Chat + Subject 双栏工作区、DDD 摘要列表/单击详情，以及用户主动刷新和认知复核方向。


## 22. Subject Cognitive Boundary 与跨 Subject 影响分析（用户已确认方向）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-01 | Goal Domain Context 只包含完成该 Goal 有关的 Domain Object，不是整个 Domain Model，也不是第二份权威定义 | User-confirmed |
| SUB-02 | Subject 是具有独立认知封装、对外成果接口和独立生命周期的协作单元；采用 Public / Private 类比表达认知边界 | User-confirmed direction |
| SUB-03 | Subject Private Cognition 由 Subject 自己保留；Goal 默认消费 Public Outputs，不要求加载 Subject 全部内部讨论、推理和历史 | User-confirmed direction |
| SUB-04 | Subject Public Outputs 是对 Goal 发布的成果接口，不限于结论；可包括结论、决策建议、约束、开放问题、依赖和 Outcome | User-confirmed direction; output taxonomy Proposed |
| SUB-05 | Public Output 的 Published 不等于 Goal Accepted；Goal 独立进行综合、评估和验收 | User-confirmed |
| SUB-06 | 已发布成果更新、撤回或替代时，Goal 必须重新评估 Goal Synthesis，并分析其他 Subject 是否受影响 | User-confirmed |
| SUB-07 | 跨 Subject 影响分析应以成果级依赖为依据，区分无影响、待复核、Breaking Change、未知影响；不能无差别传播 | User-confirmed direction |
| SUB-08 | Breaking Change 必须告知用户哪些 Subject 受影响、依据是什么、需要继续修复什么；修复由受影响 Subject 继续推进，不能静默改写认知或伪称完成 | User-confirmed |

### 22.1 重要约束

1. Private 不等于永远不可访问；它表示默认不作为 Goal 的常规输入。按需发现或请求时仍须保留来源、版本和采用边界。
2. Public Outputs 是 Subject 的成果接口，不是 Goal 的共同结论。发布不等于认可、接受或验收。
3. Subject 之间的依赖必须尽可能定位到具体 Public Output 及其版本；仅 References 不足以推断实质依赖。
4. 成果变化触发影响分析，不代表所有引用方都受影响。必须检查具体语义依赖。
5. Breaking Change 表示旧成果与新依赖不兼容，需要修复或重新设计；Review Required 表示需要复核，尚不能确定一定要修改。
6. LLM 可提出修复目标、分析受影响成果并在对应 Subject 中继续推进，但不得越过 Subject 认知边界静默修改其他 Subject，也不得把未完成的修复报告为完成。
7. 用户通知发生在当前用户发起的交互内，遵守 User-Initiated Interaction 原则，不授权后台主动 outreach。

### 22.2 尚待设计

- Public Output 的正式类型、字段、身份与版本模型；
- Draft / Published / Updated / Withdrawn / Superseded 状态转换和发布规则；
- Output 依赖关系的完整类型、方向、版本绑定及循环依赖处理；
- 直接/间接影响传播、确定性判定、未知影响处理和复核关闭条件；
- Breaking Change 如何转化为 Subject 内部修复工作、WorkPackage / Development Task，以及修复阻塞和完成判定；
- Goal Synthesis 在多个受影响 Subject 分批修复期间的状态表达；
- 用户通知的具体呈现与优先级策略。

### 22.3 修订记录

- 2026-12-20：用户确认 Goal Domain Context 只涵盖完成 Goal 相关的 Domain Object；确认 Subject Public / Private 成果边界，以及成果更新后需分析其他 Subject 的影响，并向用户报告 Breaking Change 和后续修复要求。

## 23. Conversation 最终处置、CUT 来源与 Subject 生命周期（用户已确认）
| ID | 决策 | 状态 ||---|---|---|
| CONV-01 | Conversation 在 Applied 或 Discarded 前保持 Active；期间 Goal 可重新讨论、修改、拆分、替换或废弃，Subject 可持续创建和调整 | User-confirmed || CONV-02 | Conversation 的最终处置分为 Applied 与 Discarded；两者均保留完整历史 | User-confirmed |
| CONV-03 | Applied 后，Conversation 只作为历史参考；PC / ProjC / KB 中正式应用的内容才是相应范围的权威认知 | User-confirmed || CONV-04 | 不建立 Application Package；Subject 本身足以承载应用成果和追溯来源 | User-confirmed |
| CONV-05 | PC / ProjC / KB 的正式变更由 CUT 发起；CUT 记录本次变更来源 Subject | User-confirmed || CONV-06 | Development Task 与 WorkPackage 直接记录来源 Subject，不需要 Application Package 作为中间来源对象 | User-confirmed |
| CONV-07 | Subject 与 Public Outputs 不建立独立版本库；当前状态持续演进，变化通过 Conversation 历史及必要通知追溯 | User-confirmed |
| CONV-08 | Subject / Conversation 的讨论与成果发布不自动构成正式认知写入或开发执行授权；正式应用仍受相应授权边界约束 | User-confirmed principle |

### 23.1 重要边界

1. Subject 是成果来源和应用输入；CUT 是 PC / ProjC / KB 正式变更的发起机制。
2. CUT、正式变更记录、Development Task、WorkPackage 均可直接记录来源 Subject；通过 Subject 可追溯 Conversation。
3. 不要求每个 Subject / Conversation 都产生领域库变更或开发管理对象。
4. Applied 不表示开发任务已完成或代码已实现。
5. Conversation 历史不可被后续讨论改写；未来可以在新的 Conversation 中重新讨论既有 Goal 或成果。
6. 不建立 Subject / Public Output 独立版本库，不影响 PC / ProjC / KB 正式对象自身的版本与变更记录。

### 23.2 修订记录

- 2026-12-20：用户明确 Conversation 可持续讨论，Goal 可在最终处置前反复改写；最终处置为 Applied 或 Discarded。用户否定 Application Package，确认 Subject 是成果来源；PC / ProjC / KB 正式变更由 CUT 发起并记录来源 Subject，Development Task / WorkPackage 直接记录来源 Subject。确认 Applied 后 Conversation 仅作为历史参考，以及 Subject / Public Outputs 不需要独立版本库。

## 24. Context Manifest 持久化边界

| ID | 决策 | 状态 |
|---|---|---|
| CTX-01 | 每次实际 LLM Model Execution 生成独立、不可变的 Context Manifest；后续执行不回写旧 Manifest | User-confirmed |
| CTX-02 | Manifest 记录该次执行实际使用上下文的来源身份、精确版本/revision 或可用 hash、选择结果及必要摘要 | User-confirmed |
| CTX-03 | 不要求每次执行都持久化完整 Context Package 正文 | User-confirmed |
| CTX-04 | PC、ProjC、KB、Conversation、Goal、Subject 等原有来源继续维护权威认知正文；Manifest 不构成第二套认知存储 | User-confirmed |
| CTX-05 | Manifest 应能说明纳入、引用、排除、截断及解析失败等上下文选择情况；具体字段和存储方式仍待设计 | User-confirmed principle; implementation details Proposed |

### 24.1 仍待设计

- Context Artifact 与 Manifest 的精确职责边界，以及何种执行需要保存完整输入材料；
- 最终模型输入的可验证性、复现要求与外部来源内容的捕获策略；
- Manifest 与 Artifact 的保留期限、删除/匿名化及法律保留规则；
- 具体 schema、索引、存储、权限与访问审计机制。

本决策不批准具体 API、数据库 schema、迁移或实现。

## 25. 上下文分类、选择与预算不足处理

| ID | 决策 | 状态 |
|---|---|---|
| CTX-06 | Context Builder 将候选上下文区分为 Necessary Context、Relevant Context、Discoverable Context | User-confirmed |
| CTX-07 | Necessary Context 是完成当前任务所必需的信息，必须纳入执行上下文；无法完整加载时不得静默裁剪 | User-confirmed |
| CTX-08 | Relevant Context 按相关性、重要性和可用预算选择、排序；摘要或省略须保留选择及转换记录 | User-confirmed |
| CTX-09 | Discoverable Context 可以发现和提示，但发现不等于自动加载或采用；跨 Subject 内容仍须遵守 Explicit Adoption | User-confirmed |
| CTX-10 | 上下文选择优先保证正确性、关键约束和认知边界，再优化 Token 成本；重要否定结论、未解决分歧、Review Required 和 Breaking Change 不得静默丢弃 | User-confirmed |
| CTX-11 | 必要上下文无法完整加载时必须显式报告，并按影响选择记录不确定性、带明确假设继续、请求澄清或暂停受影响步骤 | User-confirmed |

### 25.1 尚待设计

- Necessary / Relevant / Discoverable 的具体判定规则和冲突处理；
- Relevant Context 的相关性排序、摘要、裁剪和 Token 预算分配算法；
- 必要上下文部分不可用时，任务级 Blocked 状态及恢复条件；
- Context Manifest 对发现但未加载、摘要、裁剪和失败解析的具体记录结构。

本决策确认原则，不批准具体算法、schema、API 或实现。

## 26. Subject Public Outputs 作为跨 Subject 默认协作接口

| ID | 决策 | 状态 |
|---|---|---|
| CTX-12 | 当前 Active Subject 的上下文可使用其自身 Private Cognition 与 Public Outputs，并按当前 Execution 任务相关性选择 | User-confirmed |
| CTX-13 | 跨 Subject 默认只通过来源 Subject 的 Public Outputs 发现、读取和引用认知成果；不直接扫描或读取其 Private Cognition | User-confirmed |
| CTX-14 | 只有 Public Output 明确要求进一步调查，或影响分析确实需要深入核查时，才进入显式跨 Subject 深入调查流程；该流程仍受权限、任务范围和来源追溯约束 | User-confirmed |
| CTX-15 | 跨 Subject 的发现、读取、深入调查或引用均不等于当前 Subject 采纳；仍须 Explicit Adoption | User-confirmed |
| CTX-16 | Public Output 的 Published 不等于 Goal Accepted，也不等于其他 Subject 已采纳；Goal 独立评估 | User-confirmed |
| CTX-17 | Context Builder 可基于 Public Outputs 发现依赖、冲突和潜在影响并产生警示，但不得直接修改其他 Subject 的 Private Cognition 或代替其修复 | User-confirmed |

### 26.1 尚待设计

- 可供跨 Subject 使用的 Public Output 生命周期状态及 Draft 暴露规则；
- Public Output 检索、相关性判定、版本选择和过期处理；
- 深入调查的触发条件、请求/授权方式、最小披露范围及审计记录；
- 深入调查结果如何以保留来源和采纳边界的方式返回当前 Subject；
- Public Output 与上下文分类及用途角色的映射规则。

本节确认跨 Subject 的默认协作接口和认知边界，不批准具体算法、schema、API 或实现。

## 27. Public Output 的简化状态与透明影响处理（用户已确认）

**核心决策：Public Output 只保留两个状态：生效（Effective）与失效（Ineffective）。** 不再使用 Published、Withdrawn、Superseded 等多个生命周期状态，也不引入 Revision 或独立版本管理。

| ID | 决策 | 状态 |
|---|---|---|
| CTX-18 | 生效的 Public Output 默认可被其他 Subject 发现和引用；发现或引用不等于采纳、认可或 Goal Accepted | User-confirmed |
| CTX-19 | Public Output 不建立 Revision，也不采用独立版本管理；引用指向稳定的 Output 身份，内容可持续更新 | User-confirmed |
| CTX-20 | Public Output 更新或生效状态改变时，系统检查依赖该 Output 的其他 Subject，判断其认知和成果是否仍适用 | User-confirmed |
| CTX-21 | 影响结果按实际语义影响区分无实质影响、Review Required、Breaking Change、Unknown Impact；不得仅因存在引用就自动认定为 Breaking Change | User-confirmed |
| CTX-22 | Public Output 的历史变化通过所属 Conversation 的历史和必要通知追溯，不另建 Output 版本历史 | User-confirmed |
| CTX-23 | 尚未对外生效的工作内容默认仅在来源 Subject 内可见；如需提前让其他 Subject 参与，可显式定向共享，并清楚说明其尚未生效；共享不等于正式生效或接收方采纳 | User-confirmed |
| CTX-24 | 生效的 Public Output 修改内容后仍保持生效，不要求重新发布或额外审批；系统自动检查依赖并在适用性可能变化或不确定时标记 Review Required | User-confirmed |
| CTX-25 | Public Output 只允许在生效与失效之间切换；不再区分 Published、Withdrawn、Superseded 等多个生命周期状态 | User-confirmed |
| CTX-26 | 失效的 Public Output 不再作为当前有效成果被其他 Subject 自动发现；既有引用保留并参与影响检查，历史仍可追溯；失效不等于删除 | User-confirmed |
| CTX-27 | 状态切换和内容修改的影响必须向用户透明说明：会改变什么、影响哪些 Subject、系统将采取什么动作，以及系统不会自动修改或修复什么 | User-confirmed |

### 27.1 简化状态与行为规则

1. **生效（Effective）**：Output 对外可见，其他 Subject 可以发现和引用；这不表示其他 Subject 已采纳，也不表示 Goal 已接受。
2. **失效（Ineffective）**：Output 不再作为当前有效成果对外自动发现，但保留 Output 本身、历史引用和 Conversation 追溯关系；不删除既有引用。
3. **内容修改**：生效 Output 修改后仍保持生效，不需要重新发布；系统检查依赖影响。
4. **状态切换**：用户可在生效与失效之间切换。失效后可以再次生效；重新生效仍须检查既有依赖和适用性。
5. **尚未生效的工作内容**：默认属于来源 Subject 的内部工作内容，不作为对外生效的 Public Output。若需要提前共享，只向指定 Subject 定向提供，并明确标注“尚未生效/预览”；这是可见性安排，不增加第三种 Output 生命周期状态。
6. **影响检查**：按实际语义判断 No Material Impact、Review Required、Breaking Change 或 Unknown Impact。引用存在本身不代表发生 Breaking Change。
7. **认知边界**：系统不得自动改写其他 Subject 的 Private Cognition，不得替其完成修复，也不得把未完成的修复报告为完成。

### 27.2 操作透明度（用户已确认）

用户执行“生效 / 失效”切换或修改 Output 时，系统不得只改变状态而隐藏后果。应以用户可理解的方式说明：

- **会改变什么**：例如该 Output 是否继续作为当前有效成果供其他 Subject 发现。
- **会影响谁**：列出实际依赖该 Output 的 Subject，并说明依赖关系和影响依据。
- **系统准备做什么**：例如执行影响分析、提示相关 Subject 复核、标记 Review Required，或报告 Breaking Change。
- **系统不会做什么**：不会静默修改其他 Subject 的认知，不会自动替受影响 Subject 修复，也不会把“已提示/待复核”说成“已修复”。

影响分析的结果和后续动作应可见、可解释；不得把内部状态机或自动化行为作为用户必须猜测的黑盒。具体界面形式、影响分级算法、schema、API 和执行策略仍待设计。

本节确认 Public Output 的最小状态模型与操作透明度原则，不批准具体 schema、API、算法或实现。


## 28. Subject 边界管理与跨 Subject 分析的双重确认门槛（用户已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-09 | LLM 必须主动负责判断讨论是否仍属于当前 Subject；对独立新问题提出新建 Subject，对转向已有问题提出切换 Subject | User-confirmed |
| SUB-10 | 新建 Subject 或切换当前 Subject 必须由用户确认；LLM 不得自行执行，也不得从沉默推断同意 | User-confirmed |
| SUB-11 | 当前 Subject 调整期间只以轻量 Tag 提示可能受影响的其他 Subject；该提示不启动跨 Subject 深入分析 | User-confirmed |
| SUB-12 | LLM 判断本 Subject 调整达到可整理状态后，应整理结果并请求用户确认本 Subject 调整完成；LLM 不得自行宣布完成 | User-confirmed |
| SUB-13 | 用户确认本 Subject 调整完成后，仍须由用户明确执行【分析】才授权启动跨 Subject 影响分析；两次确认不可合并或相互推定 | User-confirmed |
| SUB-14 | 跨 Subject 分析依据 Public Outputs 和显式成果依赖关系开展；分析不得静默修改其他 Subject 的 Private Cognition 或代替其修复 | User-confirmed |

### 28.1 确认流程

1. 当前 Subject 调整期间：LLM 主动维护讨论边界；只显示潜在影响 Tag，不执行跨 Subject 深入分析。
2. 达到可整理状态：LLM 整理当前 Subject 的调整结果，请用户确认本 Subject 调整完成。
3. 用户确认完成后：呈现明确的【分析】操作及可能涉及的 Subject。
4. 用户明确执行【分析】：才开始跨 Subject 影响分析，并报告影响对象、依据、分类和后续建议。

用户未确认本 Subject 完成时，继续当前 Subject；用户已确认完成但未执行【分析】时，不启动跨 Subject 分析。该流程确认的是交互与授权边界，不批准具体 UI、事件、schema、API、算法或实现。

### 28.2 Subject 创建与切换的逐项确认

| ID | 决策 | 状态 |
|---|---|---|
| SUB-15 | Subject 创建和切换必须逐项确认；每次只提出一个明确动作，不允许批量确认多个 Subject 动作 | User-confirmed |
| SUB-16 | 每项创建/切换建议须说明唯一目标和理由；用户的确认只授权该项，不延伸授权其他动作 | User-confirmed |
| SUB-17 | 多个 Subject 动作应依次提出；用户拒绝某项时保持当前 Subject，不推断其对其他动作的态度 | User-confirmed |

该规则同时适用于新建 Subject 与切换到已有 Subject。它约束交互确认粒度，不批准具体 UI、事件、schema、API 或实现。

## 29. 跨 Subject 影响分析报告与后续处理

| ID | 决策 | 状态 |
|---|---|---|
| SUB-18 | 跨 Subject 影响分析完成后，必须先向用户呈现完整整体报告，不得直接进入第一个待处理 Subject | User-confirmed |
| SUB-19 | 报告逐项说明受影响 Subject、依赖依据、影响理由、可能失效的成果及建议动作，并区分 No Material Impact、Review Required、Breaking Change、Unknown Impact | User-confirmed |
| SUB-20 | 完整报告呈现后，才组织待 Review、Fix 或进一步调查的 Subject，并可分析依赖关系、建议处理顺序；报告和排序建议不授权切换、修改或执行 Fix | User-confirmed |

后续进入已有 Subject 仍须逐项提出并由用户单独确认切换。本决策确认结果呈现顺序与授权边界，不批准具体 UI、排序算法、schema、API 或实现。

### 29.1 待处理 Subject 的优先级建议与进入方式

| ID | 决策 | 状态 |
|---|---|---|
| SUB-21 | 完整影响报告呈现后，LLM 应结合影响程度、Subject 依赖关系和处理顺序推荐优先处理对象，并说明推荐依据 | User-confirmed |
| SUB-22 | 用户可以接受推荐或自行指定其他待处理 Subject；推荐顺序不是强制顺序 | User-confirmed |
| SUB-23 | 无论接受推荐还是指定其他 Subject，切换进入目标 Subject 前均须单独确认；一次确认不授权后续切换，也不授权自动执行 Fix | User-confirmed |

该决策确认 LLM 的建议责任和用户的选择权，不批准具体优先级算法、UI、schema、API 或实现。


## 30. 待处理 Subject 的上下文恢复与 Fix 讨论（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-24 | 用户确认切换进入待处理 Subject 后，LLM 必须先恢复该 Subject 的工作上下文，再讨论修复；不得直接修改或执行 | User-confirmed |
| SUB-25 | 恢复上下文时说明原目标与问题范围、本次跨 Subject 变化及影响来源，以及需要重新检查的结论、假设或 Public Outputs | User-confirmed |
| SUB-26 | LLM 在恢复上下文并定位影响后提出具体 Fix 目标，与用户继续讨论；Fix 建议不构成修改或执行授权 | User-confirmed |

处理顺序：恢复工作上下文 → 解释本次影响 → 定位待复核成果 → 提出 Fix 目标 → 与用户讨论。任何认知修改或工程执行仍须遵守相应授权边界。本决策不批准具体 UI、schema、API 或实现。

### 30.1 修订记录

- 2026-12-20：用户确认进入待处理 Subject 后，先恢复其工作上下文并解释影响，再定位需要重新检查的内容、提出 Fix 目标；不自动修改或执行。


## 31. Subject 调整期间的持续涟漪影响反馈循环（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-27 | 每次 Subject 实质调整都可能继续影响其他 Subject；LLM 必须持续识别并提醒潜在影响 | User-confirmed |
| SUB-28 | 当前 Subject 调整期间，潜在影响只更新为轻量 Tag，不打断当前讨论、不要求立即切换或处理，也不启动跨 Subject 深入分析 | User-confirmed |
| SUB-29 | 若新发现的潜在影响会实质改变当前 Fix 方案、必要约束或正确性，LLM 必须在当前讨论中明确指出并与用户讨论 | User-confirmed |
| SUB-30 | 其他 Subject 存在潜在影响，不构成阻止当前 Subject 合理演进的理由；不得因此冻结当前 Subject | User-confirmed |
| SUB-31 | 用户确认当前 Subject 调整完成后，应基于最终成果重新整理潜在影响；只有用户明确点击【分析】才启动新一轮跨 Subject 深入分析 | User-confirmed |
| SUB-32 | 新一轮分析发现其他 Subject 需要 Review / Fix 时，仍须先呈现完整报告，再由用户逐项确认切换；处理其他 Subject 后继续执行同一反馈循环 | User-confirmed |

### 31.1 流程边界

- 潜在影响提示是持续的，但在当前 Subject 调整期间保持轻量，不把初步线索包装成最终影响结论。
- Tag 更新不打断当前 Fix 讨论；只有当潜在影响实质关系到当前 Fix 方案本身时，才必须在当前讨论中展开相关问题。
- 当前 Subject 的合理演进不因跨 Subject 影响而被阻止；潜在影响通过提示和后续分析处理。
- 本 Subject 完成确认与【分析】授权仍是两个独立门槛。
- 跨 Subject 分析、完整报告、逐项确认切换、上下文恢复和 Fix 讨论继续遵守既有 SUB-09 至 SUB-26 决策。

本决策确认持续反馈循环及其用户授权边界，不批准具体 UI、Tag schema、算法、事件、API 或实现。

### 31.2 修订记录

- 2026-12-20：用户确认 Subject 调整期间持续识别潜在跨 Subject 影响，以不打断当前 Fix 讨论的轻量 Tag 提示；不因潜在影响阻止当前 Subject 合理演进；本 Subject 完成后重新提供【分析】，由用户明确授权新一轮分析，并继续既定逐项确认处理流程。


## 32. 潜在影响 Tag 的维护与失效（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-33 | 潜在影响 Tag 表示当前仍值得关注的潜在影响，不是永久累积的提醒记录 | User-confirmed |
| SUB-34 | LLM 负责根据讨论和证据变化新增、更新或使潜在影响 Tag 失效，不要求用户逐个确认这些维护动作 | User-confirmed |
| SUB-35 | 只有存在明确依据表明潜在影响已不成立时，才可使 Tag 失效；不能仅因暂时没有新证据或当前未观察到影响就推断其消失 | User-confirmed |
| SUB-36 | 用户明确授权并完成跨 Subject 影响分析后，相关事项转入正式分析报告，不再仅作为潜在 Tag 展示；Tag 维护不替代正式分析或授权 | User-confirmed |

### 32.1 维护规则

- 新发现的潜在影响应新增 Tag；仍成立的影响应保留，并随依据、范围或说明变化而更新。
- 相关变化已撤销、依赖关系不再成立，或后续讨论已解决原问题等明确证据，可作为 Tag 失效依据。
- 证据不足或状态不确定时，保留 Tag，并可更新其不确定性说明。
- Tag 新增、更新和失效均不打断当前 Fix 讨论；若潜在影响实质改变当前 Fix 方案、必要约束或正确性，仍须在当前讨论中提出并处理。
- Tag 的维护不授权切换 Subject、修改其他 Subject 的 Private Cognition 或执行 Fix。

本决策确认 Tag 语义、LLM 维护责任和失效依据，不批准具体 UI、Tag schema、算法、事件、API 或实现。

### 32.2 修订记录

- 2026-12-20：用户确认潜在影响 Tag 由 LLM 持续维护；Tag 不是永久累积的提醒记录；只有存在明确依据表明影响不再成立时才失效，不能以暂时未观察到影响作为失效依据。


## 33. 潜在影响 Tag 按影响事项独立呈现（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-37 | 每个潜在影响事项使用独立 Tag，不将多个彼此独立的影响合并为一个 Tag | User-confirmed |
| SUB-38 | 每个 Tag 明确指出可能受影响的目标 Subject，并附带简短原因，说明当前 Subject 的哪项变化可能影响它 | User-confirmed |
| SUB-39 | 不同影响事项分别维护；一个 Tag 的新增、更新或失效不隐式改变其他 Tag | User-confirmed |
| SUB-40 | 同一目标 Subject 存在多个彼此独立的潜在影响时分别呈现；多个线索实际描述同一影响事项时可整理为一个准确 Tag，避免重复 | User-confirmed |

### 33.1 呈现边界

- Tag 表达潜在影响线索，不代表正式影响结论。
- Tag 的独立呈现不授权切换 Subject、深入分析、修改其他 Subject 的认知或执行 Fix。
- 每个 Tag 继续遵守 SUB-33 至 SUB-36 的维护与失效规则。

本决策确认 Tag 呈现粒度和独立维护原则，不批准具体 UI、Tag schema、算法、事件、API 或实现。

### 33.2 修订记录

- 2026-12-20：用户确认每个潜在影响事项独立呈现，指出目标 Subject 和简短原因；不同影响分别维护，避免将独立影响合并或重复提示。


## 34. 潜在影响 Tag 不显示影响程度（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-41 | 潜在影响 Tag 只提示可能受影响的 Subject 和简短原因，不显示影响程度或正式影响分类 | User-confirmed |
| SUB-42 | No Material Impact、Review Required、Breaking Change、Unknown Impact 等分类仅在用户授权并完成正式跨 Subject 影响分析后用于正式报告，不提前用于潜在 Tag | User-confirmed |

### 34.1 呈现边界

- Tag 阶段尚未进行正式跨 Subject 影响分析，不显示高、中、低等程度，避免造成已完成评估的误解。
- Tag 继续遵守 SUB-37 至 SUB-40 的独立呈现原则。
- 正式影响分类仅用于用户授权后的分析结果。

本决策确认潜在提示与正式影响评估的呈现边界，不批准具体 UI、Tag schema、算法、事件、API 或实现。

### 34.2 修订记录

- 2026-12-20：用户确认潜在影响 Tag 不显示影响程度；正式影响分类仅在用户授权并完成跨 Subject 分析后呈现。


## 35. 潜在影响 Tag 在当前 Subject 讨论界面持续可见（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-43 | 当前 Subject 存在有效潜在影响 Tag 时，在当前 Subject 讨论界面持续显示 | User-confirmed |
| SUB-44 | Tag 持续显示不打断讨论，不自动触发跨 Subject 分析、Subject 切换或 Fix | User-confirmed |

### 35.1 呈现边界

- 用户无需进入 Subject 列表或其他页面才能发现当前 Subject 的有效潜在影响 Tag。
- Tag 失效后不再显示。
- 本决策不规定具体 UI 布局、位置、样式或实现。

### 35.2 修订记录

- 2026-12-20：用户确认当前 Subject 讨论界面持续显示有效潜在影响 Tag，且不打断讨论。


## 36. 潜在影响 Tag 按最近变化时间排序（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-45 | 当前 Subject 的有效潜在影响 Tag 按最近发生变化的时间排序，最近变化的排在最前面 | User-confirmed |
| SUB-46 | Tag 仅在新增或内容发生实质更新时刷新排序时间；无实质变化的重复观察不改变排序 | User-confirmed |

### 36.1 排序边界

- 新增 Tag 以新增时间参与排序。
- Tag 内容实质更新时，以本次更新时间参与排序。
- Tag 失效后从当前有效 Tag 列表中移除。
- 本决策不规定具体时间精度、UI 布局或实现。

### 36.2 修订记录

- 2026-12-20：用户确认有效潜在影响 Tag 按最近变化时间倒序排列。



## 37. Tag 可删除或替代；【分析】建立专用变更分析 Conversation（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-47 | 潜在影响 Tag 可以删除，也可以由新的 Tag 替代；不要求同一影响事项始终保留原 Tag 身份 | User-confirmed |
| SUB-48 | 用户确认当前 Subject 调整完成后点击【分析】，应启动一个新的、专门针对本次 Subject 变更的 Conversation | User-confirmed |
| SUB-49 | 一次变更分析 Conversation 以一次已确认完成的 Subject 变更为单位，不以每个受影响 Subject 为单位 | User-confirmed |
| SUB-50 | 一次变更分析 Conversation 可以覆盖多个受影响 Subject；整体影响报告、处理顺序建议及逐项处理均属于该 Conversation | User-confirmed |
| SUB-51 | 变更分析 Conversation 的上下文围绕本次变更及其必要依赖构建；不无差别加载其他 Subject 的全部历史讨论 | User-confirmed |
| SUB-52 | 进入某个受影响 Subject 时，按既定规则按需恢复该 Subject 的工作上下文；该 Subject 后续调整完成并再次点击【分析】时，针对新的变更启动新一轮独立分析 Conversation | User-confirmed |

### 37.1 行为边界

- Tag 是当前潜在影响的提示，不承担不可变历史身份；LLM 可删除不再适用的 Tag，也可用新的 Tag 替代旧 Tag。
- 【分析】创建的 Conversation 只围绕本次已确认完成的 Subject 变更展开，至少关联变更来源、变更前后相关成果，以及本次分析所需的 Public Outputs 和显式依赖关系。
- 同一轮分析可以涉及多个受影响 Subject，不为每个受影响 Subject 分别创建分析 Conversation。
- 受影响 Subject 的完整工作上下文在用户确认切换进入时按需恢复，不预先将所有 Subject 的全部历史混入分析上下文。
- 后续 Subject 调整产生的新涟漪影响属于新的变更分析轮次；不得混淆不同轮次的原始变更来源。
- 点击【分析】仅授权本次跨 Subject 影响分析，不授权自动切换、修改 Private Cognition、自动 Fix 或工程执行；完整报告和逐项确认规则继续适用。

本节确认 Tag 的可替代性和变更分析 Conversation 的创建粒度、上下文边界，不批准具体 UI、Conversation schema、事件、API、上下文装配算法或实现。

### 37.2 修订记录

- 2026-12-20：用户确认 Tag 可删除或替代；【分析】应启动专门针对本次 Subject 变更的新 Conversation，一次分析可处理多个受影响 Subject，且上下文只围绕本次变更及必要依赖构建。



## 38. MainConversation 专门维护 Goal；Goal 变更回到 MainConversation（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-53 | MainConversation 专门用于讨论、定义和维护所属 Goal，包括目标、范围、约束及 Goal 的调整、拆分、替换或废弃 | User-confirmed |
| SUB-54 | Subject Conversation 负责某个 Subject 的具体领域问题；Change Analysis Conversation 负责一次 Subject 变更引起的专用跨 Subject 影响分析 | User-confirmed |
| SUB-55 | MainConversation、Subject Conversation 和 Change Analysis Conversation 均归属于同一个 Goal；启动 Subject 讨论或变更分析不自动创建新 Goal | User-confirmed |
| SUB-56 | Subject Conversation 或 Change Analysis Conversation 若发现 Goal 的目标、范围、约束或整体方向可能需要改变，必须将议题带回 MainConversation 讨论，不得直接修改 Goal | User-confirmed |
| SUB-57 | MainConversation 中讨论 Goal 变化不构成自动应用授权；Goal 正式调整仍须遵循用户确认及 Conversation 成果处置规则 | User-confirmed |

### 38.1 职责边界

- MainConversation 回答“我们要实现什么 Goal，以及 Goal 是否需要变化”。
- Subject Conversation 回答“为了实现 Goal，需要解决什么具体领域问题”。
- Change Analysis Conversation 回答“某次 Subject 变更对其他 Subject 造成什么影响”。
- 三类 Conversation 共享 Goal 归属，但各自保持明确的工作上下文边界。
- 其他 Conversation 中发现的 Goal 级议题，应回到 MainConversation 讨论；不得越权直接改写 Goal。

本决策确认 Conversation 职责分工、Goal 归属和 Goal 变更入口，不批准具体 UI、Conversation schema、事件、API 或实现。

### 38.2 修订记录

- 2026-12-20：用户确认 MainConversation 专门讨论和维护 Goal；Subject Conversation 与 Change Analysis Conversation 分别处理领域问题和变更影响分析；Goal 级变化必须回到 MainConversation 讨论。



## 39. 每个 Goal 始终只有一个 MainConversation（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-58 | 一个 Goal 始终只有一个 MainConversation；Goal 的讨论与维护历史集中在该 Conversation 中 | User-confirmed |
| SUB-59 | Goal 暂停、恢复或调整时继续使用原 MainConversation，不因此创建第二个 MainConversation | User-confirmed |
| SUB-60 | Goal 的拆分、替换或废弃等生命周期变化，不自动创建第二个 MainConversation；后续 Goal 关系及承接方式遵循相应生命周期规则 | User-confirmed |

### 39.1 行为边界

- 唯一 MainConversation 是该 Goal 的权威讨论入口。
- MainConversation 中的讨论不自动等于已生效决策，仍须遵循用户确认及 Conversation 成果处置规则。
- 本节不定义 Goal 拆分/替换后的关联模型，也不批准具体 UI、Conversation schema 或实现。

### 39.2 修订记录

- 2026-12-20：用户确认每个 Goal 始终只有一个 MainConversation；暂停、恢复或调整不创建第二个 MainConversation。



## 40. Goal 拆分后各新 Goal 建立自己的 MainConversation（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-61 | 一个 Goal 拆分为多个新 Goal 时，每个新 Goal 都建立自己的 MainConversation，并遵循每个 Goal 唯一 MainConversation 的规则 | User-confirmed |
| SUB-62 | 原 Goal 的 MainConversation 保留原 Goal 的拆分讨论、决策及历史，不转移为任一新 Goal 的 MainConversation | User-confirmed |
| SUB-63 | 每个新 Goal 的 MainConversation 应可追溯其来源 Goal 及相关拆分决策；不同新 Goal 的讨论分别保持独立 | User-confirmed |

### 40.1 行为边界

- 新 Goal 的 MainConversation 负责该新 Goal 后续的讨论与维护。
- 原 Goal 的 MainConversation 保留原 Goal 的历史，不因拆分而丢失。
- 本节不定义新旧 Goal 的生命周期状态、领域对象迁移、成果继承或具体实现。

### 40.2 修订记录

- 2026-12-20：用户确认 Goal 拆分后每个新 Goal 分别建立自己的 MainConversation；原 Goal 的 MainConversation 保留拆分决策及历史。



## 41. Goal 被替换时新 Goal 建立自己的 MainConversation（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-64 | 一个 Goal 被新的 Goal 替换时，新 Goal 建立自己的 MainConversation，并遵循每个 Goal 唯一 MainConversation 的规则 | User-confirmed |
| SUB-65 | 原 Goal 的 MainConversation 保留替换讨论、决策及历史，不转移为新 Goal 的 MainConversation | User-confirmed |
| SUB-66 | 新旧 Goal 之间应记录并可追溯替代关系及相关决策 | User-confirmed |
| SUB-67 | Goal 替代关系不意味着新 Goal 自动继承原 Goal 的全部讨论、成果或领域对象；继承与迁移规则另行讨论 | User-confirmed |

### 41.1 行为边界

- 新 Goal 的 MainConversation 负责新 Goal 后续的讨论与维护。
- 原 Goal 的 MainConversation 保留原 Goal 的历史及替换决策。
- 本节不定义 Goal 状态迁移、成果继承、领域对象迁移或具体实现。

### 41.2 修订记录

- 2026-12-20：用户确认 Goal 被替换时，新 Goal 建立自己的 MainConversation；原 Goal 保留 MainConversation 和历史，并记录新旧 Goal 的替代关系。



## 42. Goal 完成后保留 MainConversation；后续工作创建新 Goal（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-68 | Goal 标记为 Completed 后，保留原有 MainConversation 及完整讨论历史，不重新开启该 Goal | User-confirmed |
| SUB-69 | 基于已完成 Goal 的成果继续开展新工作时，应创建新的 Goal，并为新 Goal 建立自己的 MainConversation | User-confirmed |
| SUB-70 | 新 Goal 可以追溯来源 Goal 及所复用成果，但不自动继承原 Goal 的全部讨论、成果或领域对象 | User-confirmed |

### 42.1 行为边界

- 已完成 Goal 的 MainConversation 保留该 Goal 的完整历史。
- 后续工作由新 Goal 承载，不重新打开已完成 Goal。
- 本节不定义 Goal 完成判定、归档策略、成果复用或领域对象迁移规则。

### 42.2 修订记录

- 2026-12-20：用户确认 Goal 完成后保留原 MainConversation；后续工作应创建新 Goal 和新的 MainConversation。



## 43. Goal 只有待确认与已确认两种状态（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-71 | Goal 只有待确认（Pending Confirmation）和已确认（Confirmed）两种状态，不设置 Paused 状态 | User-confirmed |
| SUB-72 | 待确认 Goal 在 MainConversation 中持续通过多轮对话澄清和调整；用户认知变化可以带来 Goal 的目标、范围或约束调整 | User-confirmed |
| SUB-73 | Goal 经用户明确确认后，才可以进入正式产出与执行阶段，包括产生 KB、PC、ProjC 等正式认知，以及安排开发任务 | User-confirmed |
| SUB-74 | LLM 不得因讨论看似成熟而自行将 Goal 从待确认改为已确认 | User-confirmed |

### 43.1 行为边界

- Goal 的讨论与认知调整不等同于暂停或恢复。
- Subject 的工作推进状态不改变 Goal 的两种状态。
- 本节不定义 KB、PC、ProjC 的具体生成/更新规则、Conversation 成果转化机制或开发任务组织方式。

### 43.2 修订记录

- 2026-12-20：用户明确 Goal 只有待确认和已确认两种状态；Goal 确认后才可进入正式认知产出及开发任务安排阶段。


## 44. 已确认 Goal 的调整采用独立调整对话并重新评估认知与开发工作（已确认）

| ID | 决策 | 状态 |
|---|---|---|
| SUB-75 | 已确认 Goal 后续发生调整时，原 Goal 不退回待确认状态；调整讨论不撤销原有确认 | User-confirmed |
| SUB-76 | 每次 Goal 调整都新增一次独立的 Goal 调整对话，围绕用户提出的调整范围开展讨论；该对话归属于原 Goal，并受其唯一 MainConversation 管理，不构成第二个 MainConversation | User-confirmed |
| SUB-77 | Goal 调整对话应像初次 Goal 一样经过多轮澄清和分析，并由用户明确确认调整结果；未经确认的调整方案不得作为新的已确认 Goal 定义 | User-confirmed |
| SUB-78 | 用户确认调整结果后，应重新评估相关 KB、PC、ProjC 等正式认知，决定保留、更新、取消或新增，不默认整体重建或直接沿用 | User-confirmed |
| SUB-79 | 用户确认调整结果后，应检查当前开发进度、已有任务及 WorkPackage，判断取消、新增或调整/重新安排哪些工作 | User-confirmed |
| SUB-80 | Goal 调整应保留原定义、既有认知和开发安排的历史，并追溯本次调整范围、确认结果及重新评估结果 | User-confirmed |

### 44.1 行为边界

- 原 Goal 在调整讨论期间继续保持已确认状态；每次调整作为独立对话处理，不覆盖原有 Goal 讨论历史。
- Goal 调整对话属于原 Goal 的唯一 MainConversation 管理边界，不创建第二个 MainConversation。
- 只有用户明确确认本次调整结果后，才以调整后的 Goal 定义重新开展正式认知产出与开发工作评估。
- 对 KB、PC、ProjC 的处理必须经过逐项影响评估；对开发工作必须结合实际进度评估，不得默认全部取消、全部新增或全部沿用。
- 本节不规定认知对象的具体迁移/更新算法、开发进度核验机制、WorkPackage 的具体变更策略或实现。

### 44.2 修订记录

- 2026-12-20：用户确认已确认 Goal 不因调整而退回待确认；每次调整新增独立 Goal 调整对话，重新走澄清与确认流程；确认后重新评估 KB、PC、ProjC 和当前开发进度，决定认知与 WorkPackage 的保留、更新、取消、新增或重新安排。

## 45. Goal-chat 领域模型更新（AI 设计审查批准；2026-12-20）

本节依据用户授权由助手自动完成后续设计审批的指令形成。状态 **AI-approved under delegated design-review authority**，不冒充逐项 User-confirmed；不代表实现或工程授权。

### 45.1 核心产品模型

| ID | 决策 | 状态 |
|---|---|---|
| GCH-01 | Goal-chat 是用户与软件团队共同探索 Idea、澄清问题并形成共同理解的讨论空间，不是需求录入工具 | AI-approved |
| GCH-02 | 用户可从模糊想法、问题或困惑开始；创建 Goal-chat 不要求预先定义 Goal | AI-approved |
| GCH-03 | Idea 是讨论起点，不新增独立持久化实体；Goal 是讨论中识别出的可选成果 | AI-approved |
| GCH-04 | 一个 Goal-chat 有一个主要讨论方向，但可包含相关探索、多个 Goal；不因话题增多机械拆分 | AI-approved |
| GCH-05 | 自然语言是默认交互入口；LLM 整理结构化信息，用户不承担字段、ID 或数据模型管理 | AI-approved |
| GCH-06 | 自动理解、识别和整理不等于获得创建、确认、切换或正式变更权限 | AI-approved |
| GCH-07 | Goal-chat 管理一次完整讨论；Subject 管理讨论内部主题和上下文边界 | AI-approved |
| GCH-08 | 一个 Goal-chat 可以包含多个 Subject 和多个 Goal；Goal 与 Subject 是独立维度，不要求一对一映射 | AI-approved |
| GCH-09 | Goal-chat 持有一个主要 MainConversation，承载该 Goal-chat 的讨论；不再按每个 Goal 创建 MainConversation | AI-approved |
| GCH-10 | 出现独立 Idea 或确有上下文隔离需要时，Team Lead 可建议新建 Goal-chat；由用户决定 | AI-approved |

Goal-chat 的价值不以是否产生 Goal、需求或开发任务衡量；没有产生 Goal 也可能是成功的探索。

### 45.2 Goal 与 Subject

| ID | 决策 | 状态 |
|---|---|---|
| GCH-11 | Goal 第一阶段字段为 Title、Description、Background、Expected Outcome、Status；前四项可为空 | AI-approved |
| GCH-12 | Goal 状态仅 Pending / Confirmed；只有用户明确确认才进入 Confirmed | AI-approved |
| GCH-13 | 用户修改已确认 Goal 后，当前定义更新并回到 Pending；不另建 Goal 版本系统，讨论历史由 MainConversation 保留 | AI-approved |
| GCH-14 | 普通对话认可不自动视为 Goal 确认；Goal 确认不触发 CUT、开发任务或 Goal-chat 完成 | AI-approved |
| GCH-15 | Subject 字段为 Title、Description、Status；Status 仅 Active / Inactive | AI-approved |
| GCH-16 | Subject 管理是 LLM 主动职责；创建、切换、拆分、合并等重要变更由用户决定 | AI-approved |
| GCH-17 | 一个 Goal-chat 可有多个 Active Subject；MainConversation 同一时刻只有一个 Current Subject | AI-approved |
| GCH-18 | Subject Status 与 Current Subject 正交；切换 Current Subject 不改变 Status；Inactive 不代表删除或禁止引用 | AI-approved |
| GCH-19 | 不因每次话题变化创建 Subject；新主题时 LLM 提出名称、范围和关系建议，用户确认后创建/切换 | AI-approved |
| GCH-20 | 不同 Subject 总数超过 20 时 Team Lead 提出拆分 Goal-chat 建议；20 是提醒阈值，不是硬限制或自动拆分 | AI-approved |

### 45.3 Subject 派生、上下文与引用

| ID | 决策 | 状态 |
|---|---|---|
| GCH-21 | 不建立独立 Branch 实体；使用 ParentSubjectId、ForkMessageId 表达 Subject 派生 | AI-approved |
| GCH-22 | 派生 Subject 从指定 MainConversation 消息节点继承必要共享历史，不复制 Parent 全部历史 | AI-approved |
| GCH-23 | 消息只保存一次；派生后各路径独立演进，原 Subject 不受影响 | AI-approved |
| GCH-24 | 切换 Subject 对 LLM 是实际上下文切换；默认只加载当前 Subject 及派生点前必要历史，不默认加载其他 Subject 全部历史 | AI-approved |
| GCH-25 | 跨 Subject 采用引用而非复制；引用保留来源，不代表目标 Subject 自动接受来源观点 | AI-approved |
| GCH-26 | 自动发现与明确采用分离，沿用 HCI-D16；不得将自动发现视为自动采用 | AI-approved; interaction detail open |
| GCH-27 | 拆分从指定消息节点派生新 Subject；合并不做物理合并，而是用户选择主要 Subject 后，将整理并经用户确认的认识以引用引入 | AI-approved |
| GCH-28 | 已产生消息不直接移动到其他 Subject；必要时引用或从适当历史节点派生 | AI-approved |

HCI-D16 的 Automatic Discovery, Explicit Adoption 继续有效。不得静默采用；是否每次采用都必须单独交互，或可使用用户预先授权的策略，仍为 Open。

### 45.4 Goal-chat 生命周期

| ID | 决策 | 状态 |
|---|---|---|
| GCH-29 | Goal-chat 只有 Active / Completed / Cancelled 三种状态 | AI-approved |
| GCH-30 | Goal-chat 状态由用户决定；LLM 可建议完成或取消，不得自行改变状态 | AI-approved |
| GCH-31 | 暂时停止讨论不改变状态；Completed / Cancelled 不重新打开 | AI-approved |
| GCH-32 | 继续已结束的探索时创建新 Goal-chat，保留来源关系；可选择性继承旧 Subject、派生路径、成果和必要历史 | AI-approved |
| GCH-33 | Completed 后整理成果，由用户选择采用内容；LLM 生成 CUT 草稿，用户逐条 Review / 确认后进入现有流程 | AI-approved |
| GCH-34 | Cancelled 后不整理正式成果、不生成 CUT、不创建后继开发对象；保留讨论历史 | AI-approved |
| GCH-35 | Goal-chat 完成是正式发起 Cognition 变更的必要前提，但不意味着必须修改认知或自动执行 | AI-approved |

### 45.5 固定软件团队与协作

| ID | 决策 | 状态 |
|---|---|---|
| GCH-36 | 第一阶段固定八个角色：Team Lead、Product Manager、Business Analyst、UX Designer、UI / Visual Designer、Software Architect、Technical Lead、QA Engineer | AI-approved |
| GCH-37 | 角色是职责契约，不要求八个独立运行时 Agent；用户面对统一团队界面 | AI-approved |
| GCH-38 | Team Lead 组织沟通、协调角色、管理节奏和 Subject 边界；专业角色按需参与，不强制轮流发言 | AI-approved |
| GCH-39 | 用户可要求专业视角参与，但不需分配 Agent 或管理内部协作 | AI-approved |
| GCH-40 | 团队对专业判断负责，用户对最终方向和取舍负责；指出事实错误、呈现专业分歧，用户知情后仍坚持则尊重 | AI-approved |
| GCH-41 | 团队主动提出有价值的替代方案，并评估 Idea 的真实性、价值、必要性、可行性和机会成本 | AI-approved |
| GCH-42 | 团队可建议继续探索、重新思考或可能不值得实施；建议不是系统状态或探索门槛 | AI-approved |
| GCH-43 | 区分事实、推测、假设、未知、建议和用户决定；关键事实主动验证 | AI-approved |
| GCH-44 | 区分用户纠正、观点变化和新可能性；保留有价值的用户及 LLM 例子、背景和修正原因 | AI-approved |
| GCH-45 | 维护轻量 Open Questions，不作为任务清单或讨论阻塞项 | AI-approved |
| GCH-46 | 事件驱动总结，不每轮或定时总结；重要认识、纠正、分歧、Subject 切换或用户要求时总结 | AI-approved |

### 45.6 Cognition / CUT 边界

| ID | 决策 | 状态 |
|---|---|---|
| GCH-47 | Goal-chat / Subject 承载讨论与历史；PC / ProjC / KB 继续作为正式权威认知来源 | AI-approved |
| GCH-48 | 不新建平行 Fact Registry、Hypothesis Registry 或 Knowledge Store | AI-approved |
| GCH-49 | Cognition 定义 CUT DTO 结构与语义；LLM 生成符合 DTO 的 CUT 内容草稿 | AI-approved |
| GCH-50 | 用户逐条 Review / 确认 CUT 后，复用现有 AI-PM / Cognition 流程 | AI-approved |
| GCH-51 | KB、PC、ProjC 各自判断是否接受 CUT，并维护自身权威认知 | AI-approved |
| GCH-52 | 一个 Subject 可产生多个 CUT；多个 Subject 可共同形成一个 CUT；按可独立 Review 的完整业务认知变更确定粒度 | AI-approved |
| GCH-53 | Goal-chat 不重复实现 CUT 分发、排序、依赖、结果追踪或生命周期，不维护 CUT 执行状态 | AI-approved |

### 45.7 对既有决策的协调与替代

本节是增量修订记录，不删除历史条目。旧条目保留作为历史轨迹；与新 Goal-chat 模型冲突的部分不再作为 Goal-chat 领域现行规则。

| 旧决策 | 处理 |
|---|---|
| HCI-D06 Conversation → Goal → Multiple Subjects | 对 Goal-chat 领域由 GCH-07 至 GCH-10 更新；Conversation 作为技术术语仍需映射 |
| HCI-D07 Multiple Goals per Conversation | 保留“一个讨论容器可涉及多个 Goal”的意图；术语和所有权按 GCH-08 / GCH-09 更新 |
| HCI-D08 New Goal default / Goal Expansion | 按“一个 Goal-chat 一个主要 Idea、多个相关 Goal”重新解释；独立 Goal 不自动等于新 Goal-chat |
| HCI-D09 Goal owns scope | 保留 Goal 描述目标本身的语义；Goal 不再拥有 MainConversation 或 Subject 集合 |
| HCI-D10 至 HCI-D12 | 对 Goal-chat 的 Subject 状态、派生和合并由 GCH-15 至 GCH-28 更新 |
| HCI-D13 / D14 | 保留分歧可并存、LLM 增量理解及用户可纠正原则；不因此新建平行知识库 |
| HCI-D16 | 保留 Automatic Discovery, Explicit Adoption；采用交互细则仍 Open |
| HCI-D17 / D18 | 保留成果综合、评估与人工接受分离原则；不让 LLM 自动完成 Goal-chat |
| HCI-D19 | 保留历史保护原则；结束后通过新建 Goal-chat 继续 |
| SUB-53 至 SUB-67 | “每个 Goal 唯一 MainConversation”及按 Goal 拆分/替换 MainConversation 的规则，对 Goal-chat 领域由 GCH-07 至 GCH-10 更新 |
| SUB-68 至 SUB-70 | 保留完成后历史不覆盖及后续工作使用新讨论空间的意图；容器按 Goal-chat 模型执行 |
| SUB-71 至 SUB-80 | 与 Goal 状态、Goal-chat 生命周期、CUT 前提冲突的部分按 GCH-11 至 GCH-14、GCH-29 至 GCH-35 协调 |

### 45.8 仍需在总架构层协调的事项

| 事项 | 状态 | 说明 |
|---|---|---|
| Goal-chat 与 Conversation 术语映射 | Open | 明确产品概念、技术容器与 MainConversation 的关系 |
| 旧 per-Goal MainConversation 规则的全局替代 | Open | 检查其他文档和上下文装配约束，避免只更新登记册 |
| 跨 Subject Explicit Adoption 的具体交互语义 | Open | 不得静默采用；逐次交互或预先授权策略待定 |
| Technical Lead 完整 Role Contract | Proposed | 角色已纳入固定团队，详细契约统一维护于团队定义文档 |
| Goal 与既有 Goal 生命周期条款的全局协调 | Open | 本节只确定 Goal-chat 领域规则，不静默删除总架构其他业务生命周期语义 |

### 45.9 修订记录

- 2026-12-20：依据用户授权助手自动完成后续设计审批，新增 GCH-01 至 GCH-53；标记为 AI-approved under delegated design-review authority，而非逐项 User-confirmed。明确旧决策保留、更新和待协调关系；未授权实现或工程操作。


## 27. Goal-chat 独立建模与旧 Conversation 实现隔离（Owner 已确认）

| ID | 决策 | 关键约束 | 状态 |
|---|---|---|---|
| HCI-D24 | Independent Goal-chat Domain and Runtime Modeling | Goal-chat 独立定义领域模型、聚合边界、身份、生命周期、消息/Subject 可见性和执行契约；不采用旧 AI-PM Conversation 业务实现作为基础，不继承旧 Conversation Runtime、History Loader、Response Envelope、Context Anchor / Context Item 的业务假设。任何低层通用能力复用必须另行独立评估，不构成默认依赖或预先批准 | User-confirmed |

### 27.1 对既有复用决策的解释

HCI-D23 是较早的通用能力复用方向，不能再被解释为 Goal-chat 必须复用旧 AI-PM Conversation 业务实现或其上下文/交互对象。对 Goal-chat，HCI-D24 优先。

本决策不要求复制所有通用基础设施；它要求 Goal-chat 的领域与运行时契约独立成立。若后续工程希望复用某个低层组件，必须证明其不引入旧 Conversation 的 Project/Principal 作用域、生命周期、消息历史或上下文假设，并通过独立设计与授权。

### 27.2 修订记录

- 2026-12-20：Owner 明确“独立建模，不采用之前的实现”；新增 HCI-D24，限定旧 AI-PM Conversation 实现不得成为 Goal-chat 基础，并澄清 HCI-D23 对 Goal-chat 的适用边界。
