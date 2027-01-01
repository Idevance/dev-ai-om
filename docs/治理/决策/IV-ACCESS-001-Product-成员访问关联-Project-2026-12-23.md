# IV-ACCESS-001 — Product 成员访问关联 Project 的授权规则

- **状态：已批准（Approved）；修订 1 已批准（2026-12-31）**
- **负责人：** Idevance 项目 Owner
- **决定日期：** 2026-12-23（修订 1：2026-12-31）
- **适用范围：** Idevance 全平台；首先适用于 AI-PM 的 Product-scoped Goal-chat 与 Domain Context
- **关联事项：** DEV-TASK-125（已取消）；ai-pm PR #84（已关闭、未合并）；ai-pm `AGENTS.md` commit `277ff0b1922eb575d683e40dbe50e9477ebc1f26`；修订 1：[DEV-决策-037](../../开发/决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md)

## 1. 决定

用户只要是某个 Product 的成员，即有权访问该 Product 关联的全部 Project。

**Product membership + Product–Project association 即构成该 Product 上下文中的充分授权。** 不需要再单独检查用户是否为关联 Project 的成员，也不需要为此建立第二层 Project ACL 授权门槛。

## 2. 规范规则

1. 服务端必须验证调用者是目标 Product 的有效成员。
2. 服务端必须验证目标 Project 与该 Product 存在有效关联。
3. 满足以上两项时，允许该成员访问该关联 Project 在该 Product 上下文中可访问的资源，包括 delivery/domain objects 及其必要的详情、比较和刷新读取，以及修订 1（§6 R1-1…R1-3）纳入的 PC / ProjC / KB 只读内容、工作项与只读代码。
4. Product-scoped Goal-chat、domain-object resolution、list/detail、refresh comparison、worker/background processing 等路径必须一致采用此规则；不得额外要求 Project membership。
5. Product membership 不授权访问未关联到该 Product 的 Project。
6. Tenant isolation、资源级业务约束及其他与 Project membership 不同的安全约束仍然有效，不因本决定而取消。
7. 非 Product 上下文的 Project-scoped 访问继续遵循该访问场景自身的有效授权契约。

## 3. 被取代的旧假设

本决定明确取代以下旧假设：

> Product membership 不等于 Project ACL；读取 Product 关联 Project 的资源前，必须独立验证调用者的 Project membership。

Product–Project association 在本决定下不仅是关系约束，同时也是 Product 成员授权范围的边界组成部分。它与调用者的 Product membership 一起构成授权判定。

## 4. 影响与处置

- **DEV-TASK-125：** 取消。其 P1-01 以旧授权假设为前提，不再成立。
- **ai-pm PR #84：** 已由 Owner 关闭，未合并；不得将其作为当前授权规则的实现交付。
- **P1-02 digest 隔离：** 原先与 DEV-TASK-125 捆绑，不通过已取消 PR #84 合并。若仍有必要，应基于本决定重新分析，并另行建立明确任务。
- **PR #83 / PR #81：** 本决定本身不改变其状态，也不构成合并或发布授权。
- **实现仓库 Agent 规则：** ai-pm 根目录 `AGENTS.md` 已记录本决定的执行规则，commit `277ff0b1922eb575d683e40dbe50e9477ebc1f26`。

## 5. 后续一致性要求

后续设计、实施、测试和评审必须以本决定为准。若既有文档、测试或实现仍要求 Product 成员额外通过 Project membership 检查，应将其标记为与本决定冲突并修订；不得将旧规则作为阻断依据。任何改变本规则的工作必须重新取得 Owner 明确决定。

## 6. 修订 1（2026-12-31）— 认知只读资源与只读代码的适用范围

- **依据：** Owner 2026-12-31 指示「权限就是开放产品级别。产品下，任意项目的 pc/kb/projC 都可以访问。甚至可以阅读代码来确认实际情况」；记录见 [DEV-决策-037](../../开发/决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md)。
- **性质：** 对 §2 规则 3「该关联 Project 在该 Product 上下文中可访问的资源」的范围明确；规则 3 原文已同步内联引用本修订（2026-12-31 修订轮，规则语义不变）；§1 与 §2 规则 1、2、4–7 原文继续有效，§3–§5 继续有效。

### 6.1 规范规则（R1-1 … R1-8）

1. **R1-1 认知只读内容纳入可访问资源。** 在满足 §2 规则 1–2（调用者是目标 Product 有效成员、目标 Project 与该 Product 存在有效关联）时，Product 成员可**只读**访问该关联 Project 的 ProjC 内容、该 Product 的 PC 内容，以及 KB 中属于「该 Product 范围 ∪ 该 Product 关联 Project 范围」并集的 Document。不要求调用者是这些 Project 的成员。
2. **R1-2 工作项与需求可读。** 上述成员可只读访问该 Product 及其关联 Project 归属范围内的 delivery 工作项（任务、WorkPackage、需求）及其状态、修订与时间戳。
3. **R1-3 只读代码。** 上述成员可为确认实际情况而**只读**该关联 Project 仓库中的代码：按精确 commit 快照读取，记录所读 ref 解析出的 commit SHA；拒绝绝对路径、`..` 路径段、符号链接逃逸与二进制文件。
4. **R1-4 只读边界。** 本修订不开启任何写入、确认、批准或发布能力。对 KB / PC / ProjC 内容的变更唯一受支持入口仍是 AI-PM CUT 工作流；读取路径不得返回 CUT、写入或治理能力。
5. **R1-5 边界不扩大。** 未关联到该 Product 的 Project、跨 tenant 资源、以及 Product 成员身份本身不覆盖的资源，一律拒绝；本修订不放宽 §2 规则 5–6。
6. **R1-6 每次读取重新授权。** 授权在服务端每次读取时判定，先过滤后返回；调用模型传入的标识（`project_id`、`anchor_id`、`object_id` 等）是选择器，不是授权依据。拒绝语义遵循 [DEV-决策-036](../../开发/决策/DEV-决策-036-内部软件跨租户访问与GoalChat权限验收口径-2026-12-30.md) 的务实隔离口径：必须验证基本允许/拒绝路径并有真实服务端证据，但不强制专用 DB 角色、凭据拆分、全面 RLS 或严格的 403/404 非泄露测试。
7. **R1-7 执行位置与身份传播现状。** 首期授权判定在 AI-PM 服务端执行（有效 Product membership + Product–Project association），结果进入该次调用的不可变 Context Manifest。在 `IVP-{KB,PC,PROJC}-SERVICE-001` 各读取协议批准并实现 user-scope 委托之前，provider 侧只校验 AI-PM 的 Service JWT 与 tenant 范围，不识别终端用户身份；任何一方不得声称 provider 侧已完成用户级授权。
8. **R1-8 适用范围。** 本修订适用于 Product-scoped Goal-chat 上下文供给（自动上下文包与受控只读轮）。Project-scoped 访问场景继续遵循其自身有效授权契约（§2 规则 7）。

### 6.2 生效

本修订自 2026-12-31 起与原文一并生效；与原文表述不一致之处以本修订为准。任何改变本修订的工作必须重新取得 Owner 明确决定。
