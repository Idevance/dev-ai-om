# HCI-01 Goal-chat 独立领域模型 V0.1

- 日期：2026-12-20
- 状态：**PROPOSED — MINIMAL DOMAIN MODEL**
- 设计决策：Goal-chat 独立建模，不采用 AI-PM 既有 Conversation 业务实现作为基础。
- 范围：定义 Goal-chat 自身的核心领域对象、关系和最小行为约束；不定义数据库 schema、API、消息传输、模型供应商、运行时 Agent 或部署方案。

> 本文以 Owner 已确认的独立建模决策为前提。本文定义领域语义，不意味着实现已获授权。

## 1. 设计原则

1. Goal-chat 拥有自己的领域模型、聚合边界、身份、生命周期和持久化契约。
2. 不继承既有 AI-PM Conversation 的业务模型、schema、API、Runtime、History Loader 或上下文假设。
3. 可以独立评估通用数据库、模型供应商 API、消息传输库等基础技术；不得因为旧系统已经采用某种业务结构，就把它作为 Goal-chat 的领域前提。
4. 先定义最小领域语义；只有领域行为确实需要时才增加对象或字段。
5. 原始消息只保存一份。Subject 派生通过引用和可见性规则实现，不复制消息正文。
6. Goal-chat 的归属、工作范围和访问授权是不同概念，不得互相替代。

## 2. 核心对象

第一阶段只定义四个核心对象：

| 对象 | 定位 | 所属关系 |
|---|---|---|
| GoalChat | 整个讨论工作空间，领域聚合根 | 独立身份 |
| MainConversation | Goal-chat 唯一的主要消息流 | 一个 GoalChat 恰好一个 |
| Message | MainConversation 中的一条原始消息 | 属于一个 MainConversation，产生时归属一个 Subject |
| Subject | 讨论主题与上下文边界 | 属于一个 GoalChat，可通过父子关系派生 |

Goal 是 GoalChat 内部管理的目标对象；Current Subject 是 GoalChat 的当前讨论焦点。它们不构成额外的 Conversation，也不改变上述四个核心对象的边界。

## 3. GoalChat

GoalChat 是聚合根，负责维护一次持续讨论的身份、归属、生命周期，以及其内部 Goal、Subject 和 MainConversation 的一致性。

### 3.1 最小属性

- GoalChatId：全局唯一身份。
- OwnerScope：讨论归属，取值为 Product 或 Project。
- OwnerId：对应外部 Product 或 Project 的稳定身份引用。
- Status：Active / Completed / Cancelled。
- CurrentSubjectId：当前讨论焦点，必须引用本 GoalChat 中一个 Active Subject。GoalChat 开始接收讨论消息前，必须已有至少一个初始 Root Subject；其名称和描述由 LLM 根据用户自然语言逐步整理，不要求用户填写。

OwnerScope 表达“这次讨论主要属于哪里”，不表达讨论涉及哪些 Project，也不授予对其他 Project 资源的访问权。

### 3.2 归属规则

- 默认归属 Product。
- 只有主要目标明确属于一个具体 Project 时，才归属该 Project。
- 不确定唯一主要 Project 时，归属 Product，不强行猜测。
- 一个 GoalChat 只有一个 OwnerScope，不因跨 Project 协作而变成多重归属。
- Work Scope 单独表达讨论涉及的 Project、Repository 或业务对象；它不改变 OwnerScope。
- Product / Project 身份和访问授权由对应外部领域提供。依赖尚未就绪时，不伪造身份，也不静默降级到其他归属。

### 3.3 生命周期

GoalChat 只有三个状态：

- Active：可以继续讨论。
- Completed：用户主动确认讨论完成。
- Cancelled：用户主动取消讨论。

只有用户可以确认 Completed 或 Cancelled。LLM 可以提出建议，但不能自行终止 GoalChat。

Completed 与 Cancelled 都是终态，不重新打开。用户需要继续探索时，创建新的 GoalChat，并可选择性引用旧 GoalChat 的成果或历史；新 GoalChat 拥有独立身份和上下文。

GoalChat 终止与是否产生 Goal、CUT 或其他正式成果相互独立。Cancelled 不整理最终成果、不生成 CUT；Completed 后也只有在用户选择成果并逐条确认 CUT 草稿后，才进入既有 Cognition 流程。

## 4. MainConversation

MainConversation 是 GoalChat 唯一的主要消息流，也是用户与 LLM 团队实际讨论的载体。

### 4.1 约束

- 一个 GoalChat 恰好拥有一个 MainConversation。
- MainConversation 不拥有独立于 GoalChat 的产品归属和生命周期。
- 所有讨论消息都进入该消息流；不为每个 Subject 或 Goal 新建 Conversation。
- MainConversation 保存唯一的原始消息记录；Subject 只定义哪些消息对当前讨论上下文可见。
- Goal、Subject、Current Subject 和团队角色都不能创建第二条平行的主要消息流。

### 4.2 消息顺序

MainConversation 必须提供可靠、单调且可验证的消息追加顺序。该顺序用于确定消息先后、Fork 边界和历史读取。

具体采用数据库序列、逻辑序号或其他实现方式留待技术设计；但不能仅依赖时间戳或随机 ID 推断因果顺序。

## 5. Message

Message 是 MainConversation 中不可混淆的原始讨论记录。

### 5.1 最小语义

每条 Message 至少具有：

- MessageId：全局唯一身份。
- MainConversationId：所属消息流。
- Sequence：在 MainConversation 中可靠、单调的追加顺序。
- SubjectId：消息产生时所属的 Subject。
- Author：消息来源身份，例如 User、Team（可附专业角色标识）或 System。
- Content：原始消息内容。
- CreatedAt：产生时间。

具体内容格式、附件、工具调用结果、模型元数据和多模态载荷属于后续交互执行契约，不在本阶段扩展。

### 5.2 不可变归属

- Message 一经追加，其 MessageId、Sequence、MainConversationId 和 SubjectId 不得因切换 Current Subject 而改变。
- 新消息归属于追加时的 Current Subject。
- 切换 Subject 只影响后续讨论的上下文焦点，不重写历史消息归属。
- 同一条原始消息不能复制到多个 Subject。
- 跨 Subject 引用使用来源 MessageId / SubjectId 建立引用关系，不复制原始消息正文。

## 6. Subject

Subject 是讨论主题和 LLM 上下文边界，不是任务、独立 Conversation，也不是独立 Branch 实体。

### 6.1 最小属性

- SubjectId：唯一身份。
- GoalChatId：所属 GoalChat。
- Title：主题名称。
- Description：主题说明。
- Status：Active / Inactive。
- ParentSubjectId：父 Subject，可为空。
- ForkMessageId：派生边界消息，可为空。

根 Subject 的 ParentSubjectId 和 ForkMessageId 均为空。派生 Subject 必须同时具有 ParentSubjectId 和 ForkMessageId；两者不能只设置其中一个。

### 6.2 派生语义

- Subject 派生通过 ParentSubjectId 表达，不建立独立 Branch 实体。
- ForkMessageId 指向 Parent Subject 当前可见历史中的一条消息，且该消息属于同一个 MainConversation。
- 子 Subject 继承 Parent 在 ForkMessageId（含）之前的可见历史。
- 子 Subject 只能看到自己的派生消息，以及按每层 Fork 边界递归继承的祖先历史。
- 子 Subject 不可见 Parent 在 ForkMessageId 之后产生的消息。
- 派生后 Parent 与 Child 独立演进；任何一方的新消息都不会自动进入另一方的上下文。
- 一个 Subject 可以派生多个 Subject；允许嵌套派生。
- 派生不复制消息正文，原始消息始终只有一个权威记录。

### 6.3 消息可见性

对任意 Subject，服务端必须根据其自身消息和完整 Parent / Fork lineage 计算唯一、可解释的可见消息集合。

所有读取和推理入口必须使用同一规则，包括消息列表、历史分页、LLM 上下文构建、待处理回复恢复及工具执行上下文。不能只在 UI 层过滤消息。

派生时必须验证 ForkMessageId 确实属于 Parent 当时可见的历史，而不只是验证该 MessageId 存在。

## 7. Current Subject

CurrentSubjectId 是 GoalChat 当前讨论的上下文焦点，不是 Subject 的状态，也不是独立实体。

- 同一时刻一个 GoalChat 只有一个 Current Subject。
- Current Subject 必须属于该 GoalChat，且 Status 为 Active。
- 切换 Current Subject 不自动改变任何 Subject 的 Active / Inactive 状态。
- Inactive Subject 不删除、不归档，也不妨碍按需引用其历史。
- 切换后，LLM 必须真正切换上下文：以当前 Subject 的可见消息集合为基础，不自动携带其他 Subject 的派生后消息。
- 其他 Subject 的内容只有在当前讨论确实需要时才按需引用，并明确来源。
- 已经开始处理的用户消息，其 Subject 身份必须固定；后台回复必须使用该消息对应的 Subject 上下文，不能在执行时读取一个后来变化的 CurrentSubjectId。

## 8. Goal

Goal 是 GoalChat 内部逐步识别和整理的目标，不等同于 GoalChat，也不等同于正式 Product Goal / Project Goal。

### 8.1 最小属性

第一阶段固定五个字段，允许尚未整理的字段为空：

1. Title：目标名称。
2. Description：希望实现什么。
3. Background：为什么需要这个目标。
4. Expected Outcome：希望得到什么结果。
5. Status：Pending / Confirmed。

### 8.2 行为

- 一个 GoalChat 可以没有 Goal，也可以逐步形成多个 Goal。
- LLM 可以识别和更新 Goal 候选，但不能替用户确认。
- 用户明确确认后，Goal 才成为 Confirmed。
- 用户修改已确认 Goal 后，状态回到 Pending。
- Goal 与 Subject 是独立维度：一个 Goal 可以跨多个 Subject，一个 Subject 也可能帮助澄清多个 Goal。
- Goal 确认不代表 GoalChat 完成，不触发 CUT，也不自动创建开发任务。
- 不在 Goal 对象中加入 Scope、Acceptance Criteria、Requirements 或 Tasks。

## 9. 聚合关系与一致性

逻辑关系如下：

```text
GoalChat (Aggregate Root)
├── MainConversation (exactly one)
│   └── Message (many, one canonical record each)
├── Subject (many)
│   └── Subject lineage via ParentSubjectId / ForkMessageId
├── Goal (zero or many)
└── CurrentSubjectId (one active Subject reference while Active)
```

GoalChat 负责保证以下不变量：

1. MainConversation 唯一且属于该 GoalChat。
2. Goal、Subject 和 MainConversation 均属于同一个 GoalChat。
3. 每条 Message 属于该 MainConversation，且其 SubjectId 指向同一 GoalChat 中的 Subject。
4. 每条 Message 的 SubjectId 是产生时归属，不随 Current Subject 变化。
5. 根 Subject 无父节点和 ForkMessageId；派生 Subject 的父节点和 ForkMessageId 必须同时存在且有效。
6. Subject lineage 不允许循环。
7. ForkMessageId 必须处于 Parent 的可见历史中，并有可靠顺序依据。
8. GoalChat 接收讨论消息时至少有一个 Active Subject；CurrentSubjectId 必须引用本 GoalChat 的 Active Subject。
9. GoalChat 进入 Completed 或 Cancelled 后，不再接受新的讨论消息或 Subject / Goal 编辑；历史仍可读取。
10. 终止状态不能通过重新打开原 GoalChat 撤销；继续讨论应创建新 GoalChat。

## 10. 与外部领域的边界

### 10.1 Product / Project

GoalChat 只保存 OwnerScope 与稳定 OwnerId 引用，不重新定义 Product、Project 的身份、生命周期和权限模型。

Work Scope 可以引用多个 Project / Repository；每个引用仍需遵守其所属领域的授权规则。Product 归属不意味着自动获得所有 Project 的访问权限。

### 10.2 Cognition 变更候选材料与 CUT

- GoalChat 只负责讨论、整理成果，并在 Completed 后由用户选择拟采用的最终成果，形成交接给 AI-PM 的认知变更候选材料及来源关系。
- Goal-chat / LLM 可以协助整理符合 Cognition 所定义 CUT DTO 的候选内容；此时它只是内容材料，不是 CUT 对象，也不具有 CUT 身份或生命周期。
- AI-PM 接收候选材料后，负责创建具有正式身份的 CUT 草案，并拥有 CUT 对象、用户逐条 Review / 确认的权威记录、内容冻结与 digest、生命周期及分发调度。
- Cognition 定义 CUT DTO 的结构和语义；KB、PC、ProjC 分别消费 AI-PM 调度的 CUT，并独立判断是否接受及如何更新自身权威认知。
- 用户确认界面可以由 Goal-chat 呈现，但确认动作及权威记录必须属于 AI-PM 的 CUT workflow；界面位置不改变对象所有权。
- GoalChat 不创建或拥有 CUT，不保存 CUT 状态副本，不负责冻结、分发或跟踪消费结果。

### 10.3 团队角色与交互执行

固定八个团队角色是职责契约，不要求八个独立运行时 Agent。角色调度、模型调用、工具权限、响应结构和执行恢复属于后续交互执行设计，不改变本领域模型。

## 11. 本阶段明确不设计的内容

为避免过早复杂化，本阶段不定义：

- 数据库表、索引、字段类型、迁移或 ORM；
- HTTP / RPC API、事件总线、队列和订阅机制；
- LLM Provider、Prompt 文件组织、Agent Runtime 或多 Agent 调度；
- 多人类协作 ACL、团队成员邀请和共享权限；V1 访问主体及授权依赖另行确认；
- 完整附件 / 多模态内容存储；
- Goal 与正式 Product Goal / Project Goal 的自动同步；
- CUT 的 wire-level API、分发状态和回调；
- 跨 Subject 引用的完整持久化 schema；
- 并发控制的具体锁、事务或乐观版本实现。

这些内容可以在领域模型稳定后按需设计，不得反向改变已确认的核心语义。

## 12. 待后续解决的最小问题

以下事项不阻止当前领域模型成立，但在工程契约设计前必须解决：

1. Product 身份和 OwnerScope 授权接口何时可用，以及未就绪时如何安全阻止创建 Product-scoped GoalChat。
2. Message 追加、Subject 派生和 Current Subject 切换之间的并发一致性。
3. 已排队的模型回复如何固定 Message / Subject 上下文，并在恢复执行时保持一致。
4. Subject 跨域引用何时只作为临时上下文，何时需要持久化正式引用关系。
5. GoalChat 完成后，用户选择最终成果及生成 CUT 草稿的交互契约。

## 13. 设计结论

第一阶段采用最小独立模型：

- 一个 GoalChat 聚合根；
- 一个且仅一个 MainConversation；
- 一份唯一、追加式的 Message 历史；
- 多个 Subject，通过 ParentSubjectId / ForkMessageId 派生；
- 零个或多个 Goal；
- 一个 CurrentSubjectId 作为当前上下文焦点。

不创建独立 Branch 实体，不为 Subject 创建独立 Conversation，不复制派生历史，也不把 GoalChat 建立在 AI-PM 旧 Conversation 业务实现之上。

本文是领域设计基线，不是 schema / API 规格，也不是实施授权。下一阶段应先审查本模型的完整性与不变量，再定义独立的消息追加、Subject 可见性和上下文执行契约。
