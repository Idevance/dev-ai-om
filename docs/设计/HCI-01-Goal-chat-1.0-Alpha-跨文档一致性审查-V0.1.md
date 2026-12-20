# HCI-01 Goal-chat 1.0 Alpha 跨文档一致性审查 V0.1

- 日期：2026-12-20
- 状态：**PASS WITH CONDITIONS — AI-APPROVED UNDER DELEGATED DESIGN-REVIEW AUTHORITY**
- 任务：DEV-TASK-093
- 审查对象：[HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1](HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md)
- 审查类型：同一设计控制会话内的跨文档一致性审查；**不是独立评审**，不冒充独立 reviewer provenance
- 授权：仅限设计审查和文档记录；不包含实现或操作授权

## 1. 审查结论

**PASS WITH CONDITIONS。**

当前 Goal-chat 1.0 Alpha 汇总基线与核心领域、消息可见性、Execution、持久化恢复、外部集成、候选材料交接、团队职责和 CUT 权威边界基本一致。审查未发现需要推翻独立领域模型或重建用户交互主路径的结构性矛盾。

本轮识别并修复了三类文档不一致：

1. 旧 AI-PM Conversation 复用建议与 Owner 后续“独立建模，不采用之前的实现”决定冲突。已在兼容性审查、总架构协调文件和决策登记册中明确 HCI-D24，并将旧建议标记为历史/已被取代。
2. 原设计整合基线把 UI 页面布局整体列为非目标，与已确认的 Chat + Subject Workspace 双区域交互方向存在歧义。已增加交互澄清：双区域交互属于 Alpha 方向；详细视觉布局和组件设计仍不在当前范围。
3. 总架构协调文件将 Technical Lead Role Contract 列为开放事项，但当前软件团队定义已经包含完整 §4.7。已关闭该陈旧未决项。

因此，设计基线可以进入后续 Owner acceptance / independent review gate；不能据此宣称整体 HCI-01 已最终批准或可直接实施。

## 2. 审查覆盖

| 审查领域 | 判定 | 主要核对点 |
|---|---|---|
| Goal-chat / Goal / Subject 领域边界 | PASS | 聚合身份、生命周期、五字段 Goal、Subject 状态与 Current Subject 分离 |
| MainConversation / Message | PASS | 单一主要消息流、消息唯一存储、追加时 Subject 归属固定、可靠 Sequence |
| Subject 派生与可见性 | PASS | ParentSubjectId / ForkMessageId、递归 Fork 边界、派生后隔离、服务端统一过滤 |
| Execution 与上下文 | PASS | 一条用户消息触发一轮 Execution、源 Subject 固定、每次模型调用独立 Manifest |
| 持久化与恢复 | PASS | 原子接受、幂等、Worker 恢复、最终回复唯一、WriteEpoch 终态 fencing |
| 团队职责 | PASS | 八个固定角色、Team Lead 统一回复、专业角色按需参与、用户最终决策权 |
| Subject Workspace / DDD 工作认知 | PASS WITH CONDITIONS | 双区域交互和权威边界已纳入；具体持久化/刷新算法未设计 |
| Product / Project / Authorization | PASS WITH CONDITIONS | Owner Scope / Work Scope / Authorization 分离；Product 身份和授权接口是工程依赖 |
| Cross-Subject adoption | PASS WITH CONDITIONS | Public Outputs 为默认协作接口；Explicit Adoption 保留；逐次确认策略仍开放 |
| Candidate Intake / CUT | PASS WITH CONDITIONS | 候选材料与 CUT 区分；AI-PM 拥有 CUT；wire contract / 实现未验证 |
| Alpha scope | PASS | 无旧 Conversation 实现依赖；无第二套 CUT workflow；无通用工作流/规则引擎 |

## 3. 关键一致性判定

### 3.1 独立建模与旧 Conversation

当前规范方向为：Goal-chat 独立拥有领域模型、聚合边界、身份、生命周期、消息/Subject 可见性和执行契约；不采用旧 AI-PM Conversation 业务实现作为领域或运行时基础。

旧兼容性审查中关于扩展旧 Conversation / Message 存储的建议已明确标记为历史建议并被 Owner 决定取代。HCI-D23 的旧通用复用方向由 HCI-D24 收窄：任何低层能力复用必须独立评估，不是 Alpha 前提或预先授权。

**判定：一致。**

### 3.2 Subject Workspace 与 Subject cognition

Chat 是讨论载体；Subject Workspace 是当前 Subject 工作认知的展示与管理界面，不是第二条 Conversation。Subject 不拥有正式 Domain Object；权威对象仍由所属领域维护。用户主动 Refresh 只更新 Subject 工作认知并提示受影响内容，不直接修改权威 Domain Object。

当前领域模型尚未定义 Subject cognition 的物理存储结构。这是后续技术设计事项，不与最小 Goal-chat 聚合模型直接矛盾。

**判定：概念一致，物理设计未覆盖。**

### 3.3 跨 Subject 访问与采用

默认跨 Subject 协作通过 Public Outputs；不默认扫描 Private Cognition。发现、读取、引用均不等于采用；采用来源观点进入当前 Subject 的已接受认知，必须遵守 Explicit Adoption。无需为每次内部查阅建立正式引用；当来源实际影响判断/结论或用户要求保留时，建立可追溯引用。

是否每次跨 Subject 使用前都需用户确认，或是否允许某类预先授权，仍是开放问题。Alpha 基线采用保守策略，不推断存在 blanket approval。

**判定：一致；交互确认粒度保留为 Open。**

### 3.4 Goal-chat 生命周期与异步执行

Goal-chat Completed 要求没有 Queued / Running Execution；Cancelled 取消排队执行并请求停止运行中执行。WriteEpoch 在终态转换时递增；迟到 Worker 不能在终态后追加讨论消息。Completed / Cancelled 不重新打开。

**判定：一致。**

### 3.5 候选材料与 CUT / Task 权威

Goal-chat 仅在 Completed 且用户选定成果后提交候选材料。AI-PM 持久化受理材料后创建正式 CUT 草案并管理确认、冻结、分发和消费结果。Goal-chat 不拥有 CUT ID / 状态，不把成果选择当作 CUT 确认。

CUT 消费过程中独立发现的 Task 仍由 AI-PM 创建和管理；Goal-chat 不能创建正式 Task 或接管其生命周期。

**判定：一致。**

## 4. 条件与剩余风险

| ID | 条件 / 风险 | 对 Alpha 设计的影响 | 解除方式 |
|---|---|---|---|
| C-01 | Product 正式身份与可验证授权接口尚未证明可用 | Product-scoped 路径在依赖未就绪时不得创建或访问；必须 fail closed | Product Domain 提供稳定身份和授权契约；另行验证 |
| C-02 | Goal-chat → AI-PM Candidate Intake wire contract / 实现尚未验证 | 交接语义已定义，但不能声称端到端可用 | 后续独立接口/实现 Task，明确 schema、身份、授权、幂等和 ACK |
| C-03 | 跨 Subject Explicit Adoption 的用户确认粒度未完全裁决 | 不得默认自动采纳或 blanket approval | 后续交互策略裁决；Alpha 先采用保守规则 |
| C-04 | Subject cognition / Workspace 的持久化、刷新和版本差异处理未定义 | 交互方向已确认，物理实现尚不可直接开工 | 后续有界技术设计；不得在本任务中扩展 schema/API |
| C-05 | 当前审查不是独立评审，Owner acceptance 仍待记录 | 不可把本报告当作独立 PASS 或最终 Owner acceptance | 由独立 reviewer 对精确 baseline blob 审查；Owner 记录最终接受 |

## 5. 文档一致性修订证据

| 文档 | 修订内容 | Commit |
|---|---|---|
| AI-PM / Cognition 兼容性审查 | 将旧 Conversation 复用建议标记为历史并新增 Owner 独立建模决定 | `bba6afd82b7c667836da8c34b114081f00145aca` |
| 总架构协调修订 | 删除旧 Conversation 映射开放项，明确独立建模；关闭陈旧 Technical Lead Role Contract 未决项 | `2182b8a45d7d571ea2b41872a8de9883f2300f95`, `71855238cb82abf4d2c87271d7f732300abdc250` |
| 决策登记册 | 新增 HCI-D24，收窄 HCI-D23 的 Goal-chat 适用范围 | `edd2027ef8daff7f77f0ef7264ee8b1c74bba535` |
| Goal-chat 设计整合基线 | 澄清 Chat + Subject Workspace 是已确认交互方向，详细视觉设计仍排除 | `f4570299d88c9de3c13f295596da9b16ac4aa487` |
| Alpha 汇总基线 | 建立 13 个 Alpha 验收场景、优先级和来源证据 | `3dcfef645050ee3b494d0d9dcde2597c2be4318b`, `8a37e9c1cbde0011fb061a470da30729c91ef1ac` |

## 6. 精确审查基线

本次核对的核心源文件 blob SHA：

| 文件 | Blob SHA |
|---|---|
| Alpha 设计基线 V0.1 | `cfb583dc6b5a60532203cce138bd20366272c8c5` |
| 独立领域模型 V0.1 | `e85b448538df0165faaf1039ad592774dc051778` |
| 消息追加与 Subject 可见性契约 V0.1 | `dca93f2879e7c4c0d31c7abe640c548fc8667718` |
| 独立交互执行模型 V0.1 | `80da2cf8ea414e3ff11171f71efd64e072f04940` |
| 执行持久化与上下文清单技术契约 V0.1 | `eaafd8e3c0109858ed2fd208982229d5f5cc4267` |
| 外部系统集成边界契约 V0.1 | `561d517a06132d4ef06f781e92747c1bdb778fe7` |
| AI-PM / Cognition 兼容性审查 V0.1 | `8045983434af148ebed77d75a62f910d37e3a74f` |
| 总架构协调修订 V0.1 | `406de7e2e8122adbce6f2deb1f97e16458cac399` |
| 软件团队定义 V0.1 | `b540c52e2afc0143de701a1c89b924a78cb5f4f7` |
| Goal-chat 设计整合基线 V0.1 | `b7a75fa5b04049338a520f76aa771eb0a4b9ef13` |
| 决策登记册 V0.3 | `13648fc2267ea59172b464dedcc4510462add9eb` |
| 候选材料接收契约 V0.1 | `fad3e335565af9cfd2a8c8c6a2d8787ba75f3656` |
| CUT Protocol Baseline V1 | `8ad09c7ef54455652bf5aab6e584f4e1d362e4e4` |

The Alpha baseline SHA above is the exact blob reviewed. Any subsequent edit invalidates this exact-head review and requires rechecking the changed source.

## 7. 最终处置

**PASS WITH CONDITIONS — accepted as the HCI-01 Goal-chat 1.0 Alpha design baseline under the Owner-delegated AI design-review authority; not implementation-ready.**

本报告确认的是文档之间的设计一致性，不证明 Product、AI-PM Intake、CUT 或 Goal-chat runtime 已实现。本次不是独立 reviewer review；不伪造独立审查来源。DEV-TASK-093 可按本次委托设计审查结果关闭，五项条件保留为后续设计/工程依赖，不阻止 Alpha 领域设计基线成立。任何实现工作必须由独立 Task 和明确授权启动。

## 8. 修订记录

- 2026-12-20：对 HCI-01 Goal-chat 1.0 Alpha 汇总基线及其支持文档执行跨文档一致性审查；记录文档修订、13 个验收场景的覆盖情况和五项条件。结论 PASS WITH CONDITIONS，并在 Owner 委托设计审查权限内接受基线；本次不是独立评审，不授权实现。
