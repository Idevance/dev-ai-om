# DEV-TASK-022 独立架构评审 — 2026-12-07

- 评审 ID： REVIEW-DEV-TASK-022-01
- 评审对象： [Runner 证据 → AI-PM Cognition Integration Design V1](../designs/RUNNER-EVIDENCE-AI-PM-COGNITION-INTEGRATION-DESIGN-V1.md)
- 关联任务： [DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- 状态： **有条件通过——存在实质性设计缺口；不得冻结设计或授权实施**
- 源码基线：AI-PM `c966f7ca421691e0676ccd965f38b81b46a35fa5`；SEM/Runner 的 HEAD 记录在 2026-12-07 集成审计中。
- 范围：来源契约一致性、领域归属、证据可信度、PC/ProjC 适配性及依赖顺序。
- 未执行：运行时测试、CI 复现、实时注册、主机执行或部署。

## 1. 执行结论

核心职责划分合理：Runner 是证据生产者；SEM 负责 Runner 身份和面向执行的传输；AI-PM 负责项目/Run 归属及领域工作流；PC/ProjC 的发布仍受治理流程约束。

不过，第一版设计草稿夸大了 Runner 证据直接进入现有认知模型的可行程度。评审发现了两个具体缺口：
1. ProjC 当前对象分类中没有 Runner/主机对象，其提案来源允许列表中也没有 Runner 来源值。
2. ProjC 的跨域 `implements` 关系是一种技术实现映射，不能证明 PC Feature/Scenario 已存在验证证据关联。

还需要完善安全和生命周期设计。设计稿已修正最明显的过度表述。DEV-TASK-022 仍在进行中。

## 2. 发现项

### F-022-01 — 主机清单默认不属于 ProjC 对象
- 严重性：**P1 — 架构边界**
- 证据：当前 ProjC 模型仅在 [Project Cognition](../cognition/project-cognition.md) 中记录相关对象类型。
- 问题：第一版草稿将主机清单归类为 ProjC 候选证据。一台 Runner 主机可能服务多个项目，也可能被重新分配；操作系统构建版本、CPU/RAM、已安装工具和 supervisor 版本属于主机运维事实，并不自动构成仓库事实。
- 处理要求：默认将主机清单和 Runner 能力保留在 SEM/Runner 运维元数据中。只有具备独立证据支持、且明确限定到项目/仓库范围的声明，才可提升至 ProjC。未来如需增加主机对象，必须单独进行对象分类决策。
- 状态：**已在修订版设计中处理**。

### F-022-02 — 现有 ProjC 提案路径没有 Runner 来源契约
- 严重性：**P1 — 来源/API/领域缺口**
- 证据：AI-PM 的 `crates/pm-application/src/projc/proposal.rs` 定义了封闭的 `ORIGIN_KINDS` 允许列表：`ai_agent`、`kb_memory`、`manual_input`、`requirement_change`、`conflict_resolution` 和 `repo_analysis`。ProjC 的 `source_kind` CHECK 约束也单独限定；审计基线记录的值为 `product_cognition` 和 `repo_analysis`。`kb_pc_handlers.rs` 调用 `derive_projc_cognition` 和 `projc::propose_from_analysis`；分析路径使用 `repo_analysis`。
- 问题：复用正式 ProjC 生命周期，并不意味着可以将 Runner 证据传入 `propose_from_analysis`，或将其错误标记为 `repo_analysis`。Runner 证据具有不同的签发方、范围、时效性和来源链。
- 处理要求：设计独立的 Runner 来源 source/evidence/intake 契约，涵盖来源类型、参与者语义、幂等性、证据关联、审计、授权和兼容性。保留现有由人工治理的 ProjC 审批/发布生命周期。
- 状态：**部分处理**；缺口现已明确记录，但精确的 `source_kind`/`origin_kind` 迁移和接入契约仍未解决。

### F-022-03 — ProjC implements 关系不等于 PC 验证证据
- 严重性：**P1 — 领域语义**
- 证据：Project Cognition 将 `implements` 定义为从 `repository_module` 指向 PC `feature_module` 的跨域关系。Product Cognition 则单独定义了 PC 证据和关系记录。
- 问题：实现映射不能证明某个 Feature 或 Scenario 已执行、已测试、已评审或已验收。PC 已支持将类型为 `test_result` 的证据附加到特定 PC 对象修订版，但证据行没有专用的 Run ID、Delivery/attempt ID、验证器定义修订版或环境快照固定字段。虽然已有基础的 Feature 修订版证据附件能力，但尚未建立可强追溯的 Feature/Scenario 到 Run/Delivery 的关联。
- 处理要求：Run/Delivery 继续作为权威执行记录。现有 PC `test_result` 附件仅可在其已支持的范围内使用；不得暗示它已经建立完整的 Run/Delivery 追溯链路。不得将 `implements` 关系用于测试结果。未来扩展应固定精确的 PC 对象/修订版、需求判据、测试定义、提交、Run attempt、Delivery、环境和不可变证据摘要。
- 状态：**已明确记录为模型缺口/待决事项**。

### F-022-04 — 区分传输认证、Runner 证明和 SEM 回执
- 严重性：**P1 — 安全契约**
- 问题：经过认证的 Runner-to-SEM 传输、由 Runner 来源签名的载荷，以及由 SEM 签名的回执，分别证明不同的事实。SEM 回执只能证明 SEM 在特定身份/分发上下文中已接收某个载荷；它不能独立证明主机观测内容属实。如果 Runner 的密钥或采集器遭到攻陷，被攻陷的 Runner 仍可能对虚假观测进行签名。
- 处理要求：明确密钥保管、密钥世代、轮换、撤销、算法敏捷性、规范化字节表示和签名覆盖范围。如果没有受保护的 Runner 密钥/证明根，应称其为经过认证的 supervisor 报告证据，而非硬件支持的证明。高影响声明需要交叉佐证或可复现性支持。
- 状态：**部分处理**；具体密码学配置仍未确定。

### F-022-05 — 验证维度不是线性的置信度阶梯
- 严重性：**P1 — 生命周期语义**
- 问题：`executed`、`test_passed`、`scenario_exercised`、`reviewed` 和 `accepted` 并非严格递进的状态。一项 Scenario 可能已被演练但测试失败；一项 Delivery 可能已完成评审但尚未验收。
- 处理要求：将以下维度建模为相互正交的状态：Run 执行结果、验证结果、场景覆盖情况、Review 决策和人工验收。每种状态仍由其现有领域负责。
- 状态：**已在修订版设计中处理**。

### F-022-06 — 证据幂等性与 ProjC 来源幂等性是两回事
- 严重性：**P1 — 数据完整性**
- 证据：历史 ProjC 注册表审计记录显示，来源注册没有行级自然键去重，而 ProjC 证据标识具有唯一性约束。实施前必须重新核验当前精确 schema。
- 问题：对 SEM 回执或原始证据进行去重，并不会自动使 ProjC 来源注册或提案生成具备幂等性。
- 处理要求：分别为回执、原始证据、规范化声明、ProjC 来源、ProjC 证据和提案生成定义独立的幂等键/约束。同一标识对应的摘要发生变化时，必须隔离处理。
- 状态：**开放——必须在实施前解决**。

### F-022-07 — 真实 Runner 交付是上游硬门禁
- 严重性：**P1 — 依赖关系**
- 证据：2026-12-07 集成审计记录显示，Linux 注册/数据通道集成以及 Windows 注册/WSS/委托授权集成均受门禁约束；在受审计的 HEAD 上，SEM Runner Data Channel V1 仍处于草稿/评审门禁状态；AI-PM S05 端到端测试使用模拟执行器。
- 问题：认知数据接入不得早于可信的真实 Runner → SEM → AI-PM 回执/对账路径。
- 处理要求：在 ProjC 接入之前，Phase 2 的真实注册、有序事件、终态回执、制品完整性和 Run 对账必须作为硬门禁。要求精确 HEAD 的 CI，以及真实 Linux/Windows 端到端测试。
- 状态：**保留为阶段门禁**；实施前必须刷新精确 PR/分支/CI 状态。

### F-022-08 — 采集授权与共享主机隐私需要明确策略规则
- 严重性：**P1 — 安全/隐私**
- 问题：“经项目授权的采集”定义不充分。主机清单可能暴露机器 ID、路径、用户名、IP 和已安装软件。项目授权不得允许采集共享主机上其他租户的工作负载清单。
- 处理要求：将 SEM 运维健康采集与经项目授权的仓库采集分开；定义允许列表、租户/项目授权、数据最小化、保留期限、脱敏和重新分配语义。绝不采集任意环境变量或大范围文件系统清单。
- 状态：**部分处理**；详细策略仍未确定。

## 3. 已应用于 V1 设计的修订

- 主机清单和 Runner 能力默认属于 SEM 运维元数据，而非 ProjC 对象。
- 已记录 ProjC 封闭来源允许列表的约束；必须另行制定 Runner 来源接入契约。
- PC Feature/Scenario 验证关联明确标记为尚未证实；不复用 `implements` 关系。
- 明确区分传输认证、Runner 证明和 SEM 回执签名。
- 执行、验证、场景覆盖、评审和验收属于相互正交的维度。
- 剩余待决事项包括 ProjC Runner 来源接入、PC 验证模型、幂等性、密码学配置和采集策略。

## 4. V1.1 必须完成的工作

1. 事实来源归属矩阵：Runner 清单、仓库事实与每次 Run 快照之间的边界。
2. ProjC Runner 来源契约：来源类型、来源种类、参与者、证据、提案、幂等性和审计。
3. PC 验证关联方案；除非精确源码证据证明现有模型确实存在，否则必须明确标记为新增/尚未证实。
4. 从 SEM 回执到 ProjC 来源/证据/提案的多层幂等性矩阵。
5. 具体的密码学信任配置及攻陷假设。
6. 针对共享主机和重新分配主机的采集授权/隐私策略。
7. 与精确 PR/提交/CI 及真实 Linux/Windows 端到端证据绑定的依赖门禁清单。

## 5. 评审处置结论

**有条件接受架构方向，仅允许继续设计。尚未冻结设计，也未达到可实施状态。**

职责划分合理，但这些缺口会影响领域 schema、安全信任和生命周期语义。DEV-TASK-022 仍在进行中。获得实施授权前，必须提交新的设计修订版并完成第二轮评审。

本次评审未修改或授权修改任何源码、schema、协议、Runner 配置、凭据、主机、测试，也未授权合并 PR、部署或发布。
