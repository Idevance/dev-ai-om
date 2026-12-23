# IV-ACCESS-001 — Product 成员访问关联 Project 的授权规则

- **状态：已批准（Approved）**
- **负责人：** Idevance 项目 Owner
- **决定日期：** 2026-12-23
- **适用范围：** Idevance 全平台；首先适用于 AI-PM 的 Product-scoped Goal-chat 与 Domain Context
- **关联事项：** DEV-TASK-125（已取消）；ai-pm PR #84（已关闭、未合并）；ai-pm `AGENTS.md` commit `277ff0b1922eb575d683e40dbe50e9477ebc1f26`

## 1. 决定

用户只要是某个 Product 的成员，即有权访问该 Product 关联的全部 Project。

**Product membership + Product–Project association 即构成该 Product 上下文中的充分授权。** 不需要再单独检查用户是否为关联 Project 的成员，也不需要为此建立第二层 Project ACL 授权门槛。

## 2. 规范规则

1. 服务端必须验证调用者是目标 Product 的有效成员。
2. 服务端必须验证目标 Project 与该 Product 存在有效关联。
3. 满足以上两项时，允许该成员访问该关联 Project 在该 Product 上下文中可访问的资源，包括 delivery/domain objects 及其必要的详情、比较和刷新读取。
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
