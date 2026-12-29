# DEV-决策-035 — GoalChat OwnerScope Product 优先级裁决

- 状态：**已批准（Owner 2026-12-30 会话明确裁决）**
- 决策人：Owner
- 适用范围：HCI-01 GoalChat 创建入口及 OwnerScope 上下文派生；DEV-TASK-177 与后续 Vue 3 实现/验收。
- 关联：DEV-决策-024（D24-1/D24-2）；DEV-决策-032；DEV-TASK-177；Vue 3 UI 交互规范 V2.1 §3.1。

## 1. Owner 裁决

**只要存在 Product 上下文，就选择 Product；否则选择 Project。**

OwnerScope 派生规则：

1. 当 `currentProductId` 存在且有效时，选择 `OwnerScope=Product`。
2. 仅当 Product 上下文不存在且 `currentProjectId` 存在且有效时，选择 `OwnerScope=Project`。
3. Product 与 Project 上下文同时存在时，**Product 优先**。
4. 两者均不存在或上下文无效时，不得猜测、回退到用户最近访问对象或构造默认 scope；应保持未选择/不可创建状态，并遵循现有缺少上下文的界面处理。

简化表达：

```text
if valid currentProductId:
    OwnerScope = Product
else if valid currentProjectId:
    OwnerScope = Project
else:
    OwnerScope = unavailable
```

## 2. 与既有决策的关系

- 本决策细化 GoalChat 入口的 OwnerScope 派生优先级，不改变 OwnerScope 的授权模型、API 字段或服务端精确授权校验。
- DEV-决策-024 D24-1/D24-2 关于 Product 区 GoalChat 入口由产品上下文派生 `OwnerScope=Product`、移除手选/手填控件的决定继续有效。
- DEV-决策-032 的 Vue 3 唯一主线方向继续有效。
- 当 Product 与 Project 上下文同时存在时，本决策明确 Product 优先；此前将“显式 Project 上下文存在”解释为 Project 优先的建议不再适用。
- UI V2.1 §3.1 中“仅当主要目标明确属于一个 Project 时归属该 Project”的解释应与本决策协调：产品上下文存在即选 Product；只有缺少 Product 上下文时才从 Project 上下文派生 Project。若规范原文与本决策仍有文字冲突，以本 Owner 决策为准，并在下一次规范修订中同步措辞。

## 3. 不变量与边界

- 本决策只规定前端上下文选择优先级，不扩大用户权限。
- Product/Project 的有效性与可访问性仍由既有服务端 OwnerScope 授权机制验证；前端上下文存在不等于授权成功。
- 不得同时发送 Product 与 Project 两种 OwnerScope；每个 GoalChat 仍固定一个精确 OwnerScope。
- 不改变 DEV-TASK-176 后端、HTTP API 契约、数据库结构或 Timeline ACL。
- 本决策本身不构成合并、发布或部署授权。

## 4. DEV-TASK-177 实施与验收影响

前端实现必须覆盖以下组合测试：

| Product context | Project context | Expected OwnerScope |
|---|---|---|
| present | present | Product |
| present | absent | Product |
| absent | present | Project |
| absent | absent | unavailable / creation blocked |

应移除或修正任何将 Project 优先于 Product 的实现与测试。AC-UI-220 的 OwnerScope 决策项可据此关闭其“待 Owner 决策”部分；但权限、跨租户不泄露和真实后端验证仍须按原验收证据独立判断，不能因此将 AC-UI-220 标记为 PASS。

## 5. 登记说明

本文件记录 Owner 在 2026-12-30 控制会话中的明确裁决。治理登记不自动证明前端实现已完成；实现与测试证据应由 DEV-TASK-177 分支交付并在追溯矩阵中引用本决策。
