# Idevance AI 知识与访问基线 V1

- 状态：**Owner 方向已接受；目标架构基线**
- 版本：V1.2
- 日期：2026-12-09（V1.1 → V1.2：将 Greenfield 实施记录并入 §10）
- 文档权威来源：`Idevance/dev-ai-om`
- 实现权威来源：`Idevance/ai-pm`

## 1. Owner 产品需求

Idevance 必须允许用户向 LLM 提出自然语言问题，并获得有依据的回答，以满足以下三类需求：

1. **当前产品、项目和业务状态。** 了解 Products 和 Projects 及其状态、进度、风险和下一步行动；了解合同、发票等业务记录，以及这些记录之间的关系。
2. **决策依据。** 还原某项架构或产品决策在当时为何作出，包括当时的上下文、备选方案、约束、理由、后果，以及后来取代该决策的决定。
3. **低摩擦协作。** 对小团队而言，权限应在实际可行范围内尽可能宽松、简单。避免复杂的对象级授权和持续的人工授权操作。

这些是目标产品结果，并非对当前实现状态的声明。

## 2. 统一的 AI 理解能力

LLM 必须跨权威领域组装答案，而不是将每个领域视为彼此孤立的搜索孤岛。

| 信息 | 规范权威来源 | AI 回答职责 |
|---|---|---|
| Product 身份与生命周期 | Core Product | Product 身份、生命周期及关联 Projects |
| Product 含义与能力 | Product Cognition (PC) | 愿景、领域、能力、功能、规则和产品决策 |
| Project 执行状态 | AI-PM Project / Goal / Requirement / Task / Run / Delivery | 进度、未完成工作、风险、阻塞项和交付状态 |
| Project/仓库技术事实 | Project Cognition (ProjC) 和源代码仓库 | 仓库、架构、模块、技术及实现证据 |
| 文档与证据 | KB 和源文档仓库 | 合同文本、发票文件、规范、报告及佐证材料 |
| 业务关系 | 业务记录所属领域 | 合同 ↔ 发票、发票 ↔ 付款，以及类型化业务关系 |
| 决策依据 | ADR / 决策记录及关联证据 | 决策原因、被否决的备选方案、约束和后果 |

### 2.1 合同与发票

合同和发票不能仅作为互不关联的文件存在。目标系统必须支持类型化业务记录及明确的关系，例如：

- 一份合同包含若干发票；一张发票依据某份合同开具。
- 一张发票覆盖一个或多个合同里程碑或交付物。
- 一张发票由一笔或多笔付款支付。
- 一份合同或一张发票可以关联某个 Product、Project、客户或供应商。

每种关系都必须保留其来源/证据以及相关时间/状态。如果尚不存在结构化记录，AI 可以从 KB 文档中提取候选事实，但在所属业务工作流确认之前，必须将其标记为已提取/未确认。AI 不得仅凭相似措辞推断出确定的关系。

### 2.2 ADR 与决策历史

ADR 不只是最终答案。它应保留足够的同期上下文，以回答以下问题：

- 是什么问题触发了这项决策？
- 当时存在哪些约束和假设？
- 考虑过哪些备选方案？
- 为什么优先选择该方案，又为什么否决其他方案？
- 接受了哪些后果、权衡和后续行动？
- 后来哪项决策取代或修订了它？

AI 必须区分记录在案的决策理由与事后解释。如果缺少原始理由，就必须如实说明，而不是根据今天的架构反向编造一个看似合理的解释。

### 2.3 回答质量

对于重要事实性回答，AI 应识别相关记录；引用来源文档、记录、修订版本或事件；区分当前状态与历史状态；区分已确认事实、提取出的候选事实和推断；说明证据缺失或冲突之处；并注明相关的“截至”时间/版本。

## 3. 协作与授权：默认保持简单

### 3.1 默认访问模型

V1 推荐方向：**默认采用 Team 范围内协作（Team-wide collaboration by default）**。在此架构中，Team 是常规协作边界；Tenant 仍是硬性安全/隔离边界。

- Team 的有效人类成员可以发现并读取该 Team 拥有的所有 Products、Projects 和普通协作知识。
- 同一成员可以参与这些 Products 和 Projects 中的普通协作工作，无需单独授予 Product 成员资格、Project 成员资格或文档级授权。Team Owner 和 Team Member 享有相同的普通协作权利。
- Product/Project 成员记录仍可用于责任归属、任务分派、报告和聚合生命周期语义，但不授予或限制普通 Team 成员的访问权限。Product Owner 可以保留 Product 生命周期职责；这并不意味着其拥有一般知识访问角色。
- Product–Project 链接表达业务关联和实现贡献；它们不是读取权限。
- 在目标模型中，每个 Project 必须有一个明确的所属 Team。检查过的源代码目前没有存储 Project.team_id，因此在实施之前，Team 范围的 Project 访问策略需要进行归属模型变更。不得根据 Product–Project 链接推断 Project 归属。
- 任何有效的人类 Team Member 都可以在选定的 Team 中创建 Project 或 Product。创建者成为初始责任/生命周期负责人；这不构成访问授权。
- 只要两个聚合对象属于同一个 Team 和 Tenant，任何有效的人类 Team Member 都可以创建或撤销 Product–Project 关联。V1 不支持跨 Team 链接；链接本身不授予访问权限。
- V1 不应引入逐文档、逐认知对象、逐关系或逐仓库的授权。
- 用户提问时不应需要理解 PC、ProjC 或 KB 的边界。

### 3.2 少量受保护操作

对有实际意义的边界保留明确授权，例如 Team 成员资格/管理、Team 或 Tenant 所有权转移、Tenant 删除、凭据/集成/安全配置、破坏性或不可逆操作，以及对外共享。Team Owner 负责 Team 管理和受保护的 Team 操作，包括 Project 关闭/删除及 Project 所有权转移；Product Owner 负责 Product 生命周期转换。任何 Team Member 都可以执行普通 Project 元数据编辑，以及普通的同 Team Product–Project 关联变更。

对于普通 Product/Project 知识变更，应优先采用简单的人类责任归属和可审计历史，而不是复杂的角色矩阵。正式的 AI 生成提案必须保留可追溯归属；AI/服务主体不得冒充人类作出决策。

目标授权对象是所属 Team 中的任何有效人类 Team Member。对于普通 PC/ProjC/KB 正式化操作，一次人类确认即足够，包括由提案作者本人确认的情况。无需 Product-member 门槛、Project Lead 门槛、逐 Product 审批者授权、委派评审者授权或多人法定人数。Product/Project 特定生命周期转换以及破坏性/安全敏感操作仍遵循各自聚合对象的规则。AI/服务主体可以准备草稿和提案，但不能执行人类确认。

### 3.3 不可妥协的安全边界

广泛协作不等于不受限制的全局访问：

- Tenant 隔离是强制要求。
- Team 当前没有独立的 active/suspended 生命周期标记；成员资格由当前的 core.team_member 行和有效人类主体共同决定。删除成员记录即可撤销普通 Team 访问权限。
- Team 隔离是默认协作边界：Team Member 可以查看本 Team 拥有的 Products 和 Projects，不能仅因共享同一个 Tenant 就查看其他 Team 的数据。
- 复合数据库约束必须防止 Team、Product、Project 和 Product–Project link 行混用不同 Tenant 的身份。检查过的源代码中存在一些独立的单列外键，需要进行完整性审查并增加复合约束。
- 身份认证必须可信，并由服务端检查。
- AI 检索和工具不得使用服务身份扩大人类用户所属 Team 或 Tenant 的可见范围。
- 对外共享、密钥、凭据和受保护的集成设置仍须单独控制。
- 破坏性操作和正式操作必须可审计。

### 3.4 避免权限复杂化

除非存在具体风险确有必要，否则 V1 不应增加对象级 ACL、逐文档共享授权、逐边/引用权限、Product 到 Project 的继承角色矩阵、常规认知工作所需的委派评审者授权，或审批法定人数/多阶段审批。

## 4. 上下文与引用行为

- 绑定 Project 的 AI 会话保留其 Project 上下文。
- Product 上下文是独立的可选维度。Product PC 操作必须携带明确的 Product 身份，服务端应验证调用者是该 Product 所属 Team 的有效人类成员；不要求具备 Product 成员资格。
- 如果上下文中明确只有一个 Product，UI 可以预选该 Product。如果涉及多个 Product，则应询问用户或清楚说明所选范围；绝不能悄悄合并无关 Product 的事实。
- 跨领域引用应解析到其真正所属领域：Product Cognition 属于 PC，Project Cognition 属于 ProjC，文档/证据属于 KB 或其来源领域。
- Product–Project 关联有助于发现相关上下文，但它不代表所有权、实现证明或 Team/Tenant 访问授权。
- 错误的 Team 或 Tenant 引用，以及未知领域/类型组合，必须采用默认拒绝（fail closed）。

## 5. 实现原则

1. 复用现有领域权威来源；不得创建重复的 Product 或 Project 身份存储。
2. PC 保持 Product 范围，ProjC 保持 Project 范围，KB 保持独立。
3. 业务记录（合同、发票、付款、客户/供应商）应留在其所属领域；KB 存储文档/证据，不能替代结构化业务关系。
4. 构建统一检索/上下文能力，通过类型化引用进行遍历，同时保留来源信息和时间状态。
5. 使回答可解释：来源、修订版本、关系和决策历史都必须可检查。
6. 相比细粒度 RBAC，优先采用 Team 范围协作和少量受保护操作。
7. 实施前检查当前 Team 成员模型、Project 所有权关系和授权检查；不得假设目标策略已经实现。

## 6. 验收场景

架构最终应支持以下问题：

- “这个 Product 当前处于什么状态？哪些 Projects 正在实现它？”
- “这个 Project 已完成哪些工作？有哪些阻塞项或风险？”
- “这份合同要求什么？关联了哪些发票？哪些已经付款？”
- “这张发票对应哪份合同和哪个里程碑？证据是什么？”
- “为什么选择了这个架构方案？当时考虑过哪些备选方案？”
- “这项决策后来是否发生变化？谁在何时、出于什么原因进行了修改？”

回答必须以来源记录为依据，并在证据不完整时明确展示不确定性。

## 7. 范围与限制

本文档仅确立目标产品和架构方向。它不声称结构化合同/发票记录、统一检索、Team 范围授权或 ADR 决策理由检索已经实现。特别是，在检查过的源基线中不存在 Project-to-Team 所有权关系；在实现 Team 范围的 Project 可见性之前，必须先完成该关系的设计。Product 列表/档案、Product 创建、Project 可见性、Project 生命周期以及 Product–Project 链接操作也都需要与此目标保持一致。本文档不授权数据库变更、迁移、权限代码变更、发布或部署。这些工作必须基于新近完成的源代码审计，通过实施任务另行授权。

> **2026-12-25 增注（实现状态更正，只加不改）**：本文 §3.1/§7/§8/§10 的『无 team_id / 分支未合并』实现状态句相对 ai-pm master 已陈旧（TEAM-COLLAB 已于 2026-12-13 经 PR #55 / 提交 `44bd2be6` 合入 master：迁移 0063 `core.project.team_id NOT NULL` + `authz.rs` TrustedHuman owning-Team 可见性支实存，经 [DEV-REVIEW-145](../开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md) 核验）；本文作为**目标架构基线**的授权定位不变，原句按原文保留，实现事实以上述核验为准（ai-pm `origin/master@277ff0b1`）。移交与定性详见 [DEV-决策-020 增注](../开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md)。

## 8. Owner 方向更新——Team 范围协作

2026-12-08，Owner 将详细架构和权限选择委托给推荐设计，并再次强调：对于小团队，权限应在实际可行范围内尽可能宽松、低摩擦。本节是 PC、ProjC、KB 和普通 Project 协作的约束性目标策略，并取代范围更窄的“仅 Product 成员”或“仅 Project 成员”访问提案。

- **访问边界：** 在所属 Team 中具备有效人类成员资格（当前存在一条 core.team_member 记录，且主体是有效人类），即足以普通访问该 Team 拥有的 Products、Projects、PC、ProjC、KB 及相关协作记录。
- **Project 所有权前提：** V1 中每个 Project 恰好属于一个 Team。当前 core.project 表缺少 team_id；目标模型应增加该字段，并保证同 Tenant 完整性。Product–Project 链接仍是语义关联，不决定访问权限。
- **创建与普通协作：** 任何有效的人类 Team Member 都可以在明确的 Team 上下文中创建 Product 或 Project；创建者成为初始 Product/Project 责任负责人。任何 Team Member 都可以维护同 Team 的 Product–Project 链接。日常读取或协作不要求 Product/Project Member 记录。
- **不设置逐 Product/逐 Project 读取授权：** 普通读取或普通协作访问不要求 Product Member 和 Project Member 记录。这些记录仍可用于责任归属、任务分派和所有权语义。
- **普通协作权利平等：** Team Owner 和 Team Member 享有相同的普通知识协作及确认权。Team Owner 保留 Team 管理、Project 关闭/删除和受保护所有权转移权限。Product Owner 保留 Product 生命周期权限。所有 Team Member 均可编辑普通 Project 元数据。
- **人类确认：** 任何有效的人类 Team Member 都可以确认/发布普通 PC、ProjC 和 KB 知识变更。一次确认即足够。同一个人可以同时编写和确认提案；V1 不要求第二人参与确认仪式。
- **AI 边界：** AI 和服务主体可以在其执行范围内准备草稿/提案，但不能冒充人类，也不能执行正式的人类确认/发布。
- **Project 上下文：** 人类 Team Member 无需 Project Member 授权即可访问其 Team 拥有的 Projects。Agent/Runner 执行仍限定于明确的 Project 分配/绑定，不得利用人类的 Team 范围可见性扩大自身访问权限。
  **补记（2026-12-19，[DEV-决策-014](../开发/决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-3）**：经 Owner 裁决（OD-02），团队级 Harness 凭据在 `/mcp` 工具层将本条的「明确的 Project 分配/绑定」放宽为「所属团队的归属」（DEV-REQ-004 C-5，Owner 确认的有意放宽）；`CallerScope` 枚举与 REST 可见性谓词不变，正式人工决策与跨团队/跨租户禁止不变。权威表述见[团队级 Harness 凭据设计 V1](团队级-Harness-凭据-设计-V1-2026-12-19.md) §4.4；实现未授权。
- **安全：** Tenant 隔离、Team 隔离、同 Tenant 复合外键完整性、身份认证检查、凭据保护、可审计性和受保护操作控制仍是强制要求。
- **实现事实：** 这是目标策略，不是当前行为。当前 AI-PM handlers 仍包含 Project Member 和 Product Member 门槛；必须先完成清单盘点，再通过单独的实施计划修改。

### 取代关系

本策略作为目标策略，取代早期的 PC-PROD-14A–14C“仅 Product Member 可审批”规则，以及 PC-PROD-15B“仅 Product Member 可读取”规则。它们的历史审批记录仍保留在决策日志中以追溯来源，但不得再被视为当前目标访问模型。

## 9. 纳入目标的来源调查发现

来源审计核实了以下前提和缺口：

- `core.project` 已有 `UNIQUE(tenant_id,id)`；`core.team` 和 `core.product` 尚无对应的复合唯一锚点。
- `core.product` 和 `core.team_member` 当前使用独立的 Team/Tenant 外键。`core.product_project_link` 使用独立的 Product/Project/Tenant 外键。完成只读完整性报告后，必须增加同 Tenant 复合约束。
- Product 列表/档案当前要求普通 Team Member 具备 Product Member 资格；Product 创建当前仅限 Team Owner。这两点都与 Team 范围目标冲突。
- Project 创建当前没有 Team 上下文；Project 可见性要求 Project Member。Project 关闭/删除和基本信息更新当前使用关联 Product Owner 作为生命周期管理者。目标中 Project 关闭/删除权限转由所属 Team Owner 掌握；Product–Project 关联不是权力关系边。
- 现有 Product–Project 链接通过 `withdrawn_at` 保留历史。只有有效链接才是拟议 Project 所有权的证据；历史行仍必须保留并保持 Tenant 一致性。

所有权和完整性 SQL 报告已准备在 `result/审计/` 中，但尚未执行。本基线未授权任何实时数据库盘点、迁移或源代码实现。

## 10. Greenfield 实施记录——Team 范围协作（2026-12-09）

Owner 任务书 TEAM-COLLAB-GREENFIELD-001 按 Greenfield 原则直接实施 §8 的目标策略
（`Idevance/ai-pm` 分支 `feat/team-wide-collaboration-greenfield`，基于
`master@1e85c77d`；**尚未合并**）。实施原则与结果：

- **直接重构，不做兼容**：没有历史生产数据——不做归属推断/回填/双写/旧权限兼容层/
  过渡开关。`core.project.team_id NOT NULL` 直接落地（迁移 0063），Team/Product
  复合锚与全链同 Tenant 复合外键同步建立；旧 `core.approver_grant` 授权面删表退役
  （迁移 0064）。
- **统一服务端执法点**：可见性 = `CallerScope`（`interactive`/`off` 交互人类 →
  owning Team 有效成员；`api_key`/`client_credential`/`service` → 显式
  `project_member` 行）。全站列表/详情/知识/检索/AI 调用面共用同一 SQL 谓词。
- **正式确认降门槛**：`ensure_governance_authorized` 统一为 owning Team 有效
  人类成员；一名确认、作者自认允许；AI/服务/设备凭据主体与 API Key 通道恒拒。
- **受保护面保持窄**：Team 行政、Project close/delete/reopen（owning Team
  Owner）、Product 生命周期（Product Owner）、凭据/集成配置、成员管理。
- **AI 边界不变**：Agent/Runner/Service 不继承 Team-wide 可见性；MCP 工具层与
  检索验证器按调用通道分流；设备绑定/显式 Project 指派原样保留。
  **补记（2026-12-19，[DEV-决策-014](../开发/决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-3）**：「不继承 Team-wide 可见性」对团队级 Harness 凭据在 `/mcp` 工具层按 OD-02 定性为「以团队归属行为授权记录、以所属团队项目为范围的显式授权」（DEV-REQ-004 C-5）；MCP 工具层与检索验证器按通道分流的机制不变，REST 谓词不变。详见[团队级 Harness 凭据设计 V1](团队级-Harness-凭据-设计-V1-2026-12-19.md) §4.4；实现未授权。
- **遗留**（详见实施报告 §9）：Project Team 转移 API 未实现（预留）；KB
  Team 化存储迁移与 PC Product-scoped 落库为独立后续迁移（可见性/确认已先按
  owning Team 放开）；三个既有租户级守卫缺口（update_task / audit SSE /
  docproc 读取）登记待独立安全收口。

状态词汇：本节所列为 **IMPLEMENTED（分支级，未合并）**；测试证据见
[TEAM-COLLAB Greenfield 实施报告 2026-12-09](../评审/团队-协作-GREENFIELD-实施-报告-2026-12-09.md) §7。
