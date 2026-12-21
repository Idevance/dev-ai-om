# HCI-01 Goal-chat 内部模块部署边界决策补遗 V0.1

- 日期：2026-12-21
- 关联：DEV-TASK-093、096、099、100、101
- 状态：**OWNER-CONFIRMED ARCHITECTURE DECISION — DESIGN ONLY / IMPLEMENTATION NOT AUTHORIZED**

## 1. Owner 决策

Goal-chat 1.0 Alpha 是 **AI-PM 系统内部的独立领域模块**，不是独立微服务。

这里明确区分：
- **领域边界独立**：Goal-chat 拥有独立领域模型、生命周期、Subject/Goal/Workspace 和交互职责。
- **部署边界共享**：Goal-chat 与 AI-PM Core 在同一 AI-PM 系统/部署单元中，通过内部应用接口协作。

Alpha 不建立独立 Goal-chat service owner、bootstrap credential、service-JWT 或 `goal-chat → ai-pm` audience grant。

## 2. 职责边界

| Goal-chat module | AI-PM Core |
|---|---|
| Goal-chat 生命周期与对话 | Candidate Intake authority |
| MainConversation / Subject / Goal / Workspace | Candidate handoff receipt |
| 讨论整理与候选材料准备 | CUT identity / lifecycle / user confirmation / freeze / dispatch |
| 用户选择交接材料的交互 | Formal Task identity / lifecycle / dispatch |

Goal-chat 通过内部应用接口提交候选材料，不直接创建或管理 CUT/Task。内部接口不意味着共享领域实体的写权限，也不允许绕过 AI-PM 的权威操作。

## 3. 用户授权仍然是独立要求

移除服务间 workload authentication 不等于移除用户授权。

本次交接仍需：
1. 用户明确选择交接成果并授权本次 handoff；
2. AI-PM 以可信的人类认证上下文识别 delegating human；
3. AI-PM 验证该用户对精确 OwnerScope 的当前资格；
4. 授权证据绑定 Goal-chat instance、handoff_id、候选包内容指纹及允许操作；
5. AI-PM 对授权、接收和结果留存可审计记录。

原设计中的持久化 one-time opaque delegation grant 是此前独立服务模型的具体实现建议。对 in-process Alpha，后续物理契约应评估更简单的内部授权上下文/凭据形式；但不得省略用户明确授权、OwnerScope 检查、handoff/content binding、重放防护和审计。若仍使用持久化 one-time grant，应说明其必要性，不得仅因旧设计而保留复杂度。

## 4. 对旧设计和审计的处理

- DEV-TASK-096 的独立 workload identity 方案成为历史候选方案，不再是 Alpha 当前架构。
- DEV-TASK-099 的 D-01 是基于独立 workload 模型作出的历史 Owner decision；本次 Owner 新决策确定 in-process Alpha，因此其服务间身份前提不再适用。其余业务授权决策需按本补遗重新解释，不自动撤销。
- DEV-TASK-100 的 Infra service-JWT 审计仍作为未来可能拆分服务时的有效技术证据；Goal-chat owner provisioning、audience grant 和 AI-PM service-token inbound boundary 不再是 Alpha 的前置条件。
- 不删除历史文档，不改写历史任务当时的状态或证据。

## 5. 后续设计约束

Candidate Intake 最小物理契约应按以下路径设计：

```text
Goal-chat module
    └─ explicit user handoff authorization
         └─ internal application interface
              └─ AI-PM Candidate Intake authority
                   └─ durable receipt / subsequent CUT workflow
```

必须继续保留：
- 内部调用仅允许受控模块调用，不暴露为匿名或任意内部调用；
- 用户授权主体和 OwnerScope 资格校验；
- handoff_id、候选包内容指纹和 operation binding；
- 防重放、幂等接收和可审计 receipt；
- CUT / Task 权威完全属于 AI-PM。

不再要求：
- Goal-chat 独立 workload service principal；
- Goal-chat bootstrap credential；
- Goal-chat→AI-PM service-JWT audience grant；
- 仅为 Goal-chat 内部调用而建立 AI-PM service-token inbound route。

## 6. 范围

本补遗只决定部署边界与后续物理契约的设计方向。不授权代码、测试、schema/API、配置、部署或运行时变更。
