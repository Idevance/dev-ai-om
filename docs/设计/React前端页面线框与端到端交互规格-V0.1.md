# React 前端页面线框与端到端交互规格 V0.1

- 日期：2026-12-26
- 状态：**DESIGN CANDIDATE / DRAFT / 未经独立 UX 评审 / 未经 Owner 接受**
- 任务：[DEV-TASK-166](../开发/任务/DEV-TASK-166-React前端交互设计.md)
- 关联：[交互候选 V0.1](React前端交互设计候选-V0.1.md)、[API Capability Map](../../result/DEV-TASK-166/API-CAPABILITY-MAP-V0.1.md)
- 适用仓库：[Idevance/frontend](https://github.com/Idevance/frontend)

> 本文细化页面结构、状态和用户旅程，不冻结技术选型、组件、像素尺寸或 API schema，也不授权实现。

## 1. 工作区结构

Product 是工作区上下文；Overview 是默认入口；四个一级区域是 Goal-chat、Harness Inbox、Execution、Resources。Project 仅用于筛选、分组、来源和下钻。

四区 IA 与 Shell 空间布局是不同维度。AI Chat 不成为第五个一级区域：Goal-chat 中它是主工作区，其他区域可从常驻入口打开辅助协作面板。Context / Sources / Results / Actions 是上下文辅助视图，不创建第二套对话身份或权限模型。

桌面逻辑结构（示意，不代表固定尺寸）：

```text
┌─────────────────────────────────────────────────────────────────┐
│ Global bar: Idevance | Product selector | breadcrumb | user     │
├──────────────┬──────────────────────────────────┬───────────────┤
│ Product nav  │ Main work area                   │ Context       │
│ Overview     │ page-specific content            │ inspector     │
│ Goal-chat    │                                  │ (optional)    │
│ Inbox        │                                  │               │
│ Execution    │                                  │               │
│ Resources    │                                  │               │
│ Settings     │                                  │               │
├──────────────┴──────────────────────────────────┴───────────────┤
│ AI collaboration entry / compact auxiliary panel               │
└─────────────────────────────────────────────────────────────────┘
```

Context Inspector 按当前实体显示并可折叠，不适用时不占位。窄屏时导航、Context 和 AI 辅助面板改为抽屉/独立面板。旧 Vue 四栏尺寸不是 React 固定尺寸。

## 2. Product Overview

```text
┌─────────────────────────────────────────────────────────────────┐
│ Product name / description / status                  Settings   │
├─────────────────────────────────────────────────────────────────┤
│ Needs your attention                                             │
│ [reason] [source] [deadline only if returned]          Open →    │
├─────────────────────────────────────────────────────────────────┤
│ Continue working: [Open Goal-chat] / recent Subject              │
├─────────────────────────────────────────────────────────────────┤
│ Active Product Tasks: Task | Task state | Project | updated      │
├─────────────────────────────────────────────────────────────────┤
│ Recent outcomes                         Resources availability   │
└─────────────────────────────────────────────────────────────────┘
```

信息顺序：Product 身份 → Human Attention → Goal-chat 入口 → Product-owned Tasks / WorkPackages → Recent outcomes → Resources 状态。

各模块独立呈现 loading、empty、unavailable、stale；接口失败不能伪装成空数据。不得把不同来源拼成虚假的统一快照或未经后端定义的总进度百分比。Human Attention 只显示服务端提供的 deadline_at；为空时不显示倒计时。

## 3. Goal-chat

```text
┌──────────────────┬─────────────────────────────────┬─────────────┐
│ Subject list     │ Current Subject                 │ Context     │
│ + New discussion │ Product / Subject title         │ Goal        │
│ Subject A        │ User message                     │ Outputs     │
│ Subject B        │ Assistant Envelope               │ Activated   │
│ Subject C        │ Tool / execution status          │ DomainObjs  │
│                  │ Artifact / execution result      │ Task refs   │
│                  ├─────────────────────────────────┤             │
│                  │ Message composer        [Send]   │             │
└──────────────────┴─────────────────────────────────┴─────────────┘
```

- Subject 列表由当前 Product OwnerScope 派生；用户不输入 OwnerScope ID。
- 创建 Subject、fork、select 均为服务端领域动作，不由前端生成正式身份。
- 消息历史按服务端 sequence 游标分页。
- 发送状态：Draft → Submitting → Accepted / Rejected / Conflict / Failed。只有服务端接受后才显示“已记录”。
- Message 接受后返回 message + execution 引用；当前核验未发现独立 SSE/WebSocket 订阅端点。DEV-TASK-165 核实真实传输/恢复契约前，不承诺 token 级实时流。
- GoalChat complete/cancel 是会话级生命周期，不等于取消单次模型生成；未核实单次生成取消能力前不显示该按钮。
- Context Inspector 只显示真实关联且有权读取的 Goal、Output、显式 activation DomainObject、Task/Execution 和引用资源；文本提及不自动形成关联。

### Response Envelope 八类映射

| 类型 | 呈现 | 语义边界 |
|---|---|---|
| informational | Markdown 正文 | 不暗示动作 |
| recommendation | 摘要、理由、收益、风险 | 仅建议 |
| proposal | 变更、影响、关联、版本 | AI 不可自批 |
| question | 问题组/问题 | 只提交用户输入 |
| decision | 背景、影响、选项 | 模型文字不等于 Owner 批准 |
| artifact | 类型、版本、内容/引用 | 保留来源 |
| action-request | 动作、目标、影响、权限、风险 | 展示不等于授权 |
| execution-result | Agent、Task、状态、摘要、文件、日志 | 成功须有服务端事实 |

未知类型或无效 payload 按 fail-closed 语义降级为普通文本，不生成伪卡片、不暴露未知写操作。Envelope status 不取代 Task、Run、Approval 等领域状态。

## 4. Harness Inbox

```text
┌─────────────────────────────────────────────────────────────────┐
│ Harness Inbox                 [Reason] [Type] [Project]         │
├───────────────────────────────┬─────────────────────────────────┤
│ Queue                         │ Detail / response               │
│ needs_info / source / status  │ Why you are needed               │
│ approval / role gate          │ Full request + history           │
│ waiting / since               │ Product / Project / source        │
│                               │ Permission + allowed action       │
│                               │ [Respond / Approve / Reject]      │
└───────────────────────────────┴─────────────────────────────────┘
```

- 来源为 Product/tenant Human Attention 只读聚合投影，不在前端拼源表或推导状态。
- 可见、可回复、已提交、已处理是不同事实；卡片可见不代表用户有权回复。
- needs_approval 的 Project Lead / 授权 Approver 角色门必须服从服务端。
- deadline_at 非空才显示截止时间；NULL 不倒计时。waiting 的 since/created_at 是等待起点，不是 deadline。
- 打开详情后重新读取当前状态；提交回复复用既有 response endpoint 和 idempotency key。
- 成功显示服务端回执；403 显示“可查看，当前账号不可处理”；冲突刷新服务端事实并保留草稿；网络失败不得显示成功。
- 第一版不做批量审批，不由前端模拟权限或以倒计时归零推导终态。

## 5. Execution

Product Task 列表消费 Product-owned Task 读面，不枚举关联 Project 后拼接。WorkPackage 以 Product 为根锚，Task 保留 Project 执行上下文。

```text
┌─────────────────────────────────────────────────────────────────┐
│ Execution                 [Task state] [Project]                │
│ Task | Task state | Project | updated                           │
├─────────────────────────────────────────────────────────────────┤
│ Task detail / Product + Project relations                       │
│ Task facts       │ Runs / Agent / events       │ Outputs/Review  │
└─────────────────────────────────────────────────────────────────┘
```

Task state、Run state、waiting、Agent state、delivery_state、review/acceptance 分开呈现。Run 附属事实按 Run ID 读取；Project-scoped events 不冒充 Product-wide 一致性 Timeline。delivered 不等于 Task 已验收。取消/重试仅在后端契约支持时出现，动作请求与最终事实分开。

## 6. Resources：安全的 V1 入口

### 已核实的服务边界

- KB、PC、ProjC 是三个独立认知权威，不是一个统一 Resources domain。
- `pc-platform` 是 PC platform anchor 的共享能力目录，不是 Product PC 内容服务 API。
- `Idevance/congition` README 声明架构基线已建立、实现尚未开始；其 PC service 有 CUT consumption line，ProjC manifest 明确 V1 service face 无 HTTP line，reading endpoints 属于后续 read implementation task。
- 当前 workspace 没有 KB service crate，不能推断 KB retrieval API 已上线。
- 旧 `ai-pm` 中的 KB/PC/ProjC 代码是历史证据，不是 clean rewrite 的可调用契约。

因此 React V1 不得显示假资源列表。当前线框：

```text
┌─────────────────────────────────────────────────────────────────┐
│ Resources                                           Read-only    │
│                                                                 │
│ Knowledge Base (KB)       Not connected to this workspace       │
│ Product Cognition (PC)    Not connected to this workspace       │
│ Project Cognition (ProjC) Not connected to this workspace       │
│                                                                 │
│ Browsing becomes available when each service's read contract    │
│ and authorized access path are implemented.                    │
└─────────────────────────────────────────────────────────────────┘
```

不得把 pc-platform 共享能力目录当作 Product PC 资源，不得把 pc-catalog 当在线 API，不得从旧数据库或缓存冒充新服务数据，不得将“尚未接入”写成“没有资源”。

每个服务分别解锁浏览能力前，须具备并审查：认证/授权与 scope、列表/搜索/详情 API、分页语义、Markdown/DomainObject 读取形态、来源与 revision/freshness、forbidden/not-found/unavailable/degraded 区分、深链接规则。KB/PC/ProjC 分别解锁，不合并为统一认知模型。

## 7. 端到端旅程

### A. Goal-chat 目标协作
Overview → Goal-chat → 选择/创建 Subject → 发送消息 → 服务端接受 → 读取 execution 状态 → 类型化呈现 Envelope → 必要时转 Human Gate → Task/Artifact 可追溯 → 返回原 Subject。

### B. 人工介入处理
Overview/Inbox → 打开事项 → 重新验证状态与权限 → 阅读来源/上下文/deadline → 提交回复/审批 → 服务端回执 → 成功/403/冲突/失败分别呈现 → 下钻 Task/Goal-chat/Review。

### C. 执行追溯
Execution → Product-owned Task → Task 详情 → 选择 Run → 读取 Run 附属事实 → 查看 Artifact/Delivery/Review → 返回来源。

### D. Resources 未接入时
Resources → 查看 KB/PC/ProjC 独立状态 → 明确“尚未接入此工作区” → 不显示伪空列表、不提供假搜索；各服务的读取契约上线并经审查后独立启用。

## 8. 状态文案

| 服务端/运行时事实 | 用户文案 | 禁止误导 |
|---|---|---|
| message accepted | 已提交/已记录 | 已完成 |
| execution reference | 等待执行状态更新 | 实时生成（未证实） |
| deadline_at absent | 未设置截止时间 | 即将超时 |
| visible but unauthorized | 可查看，当前账号不可处理 | 待你审批 |
| delivery_state=delivered | 已交付 | 已验收 |
| approval pending | 等待有权人员审批 | AI 已批准 |
| partial failure | 部分信息暂不可用 | 没有数据 |
| provider read API absent | 尚未接入此工作区 | 暂无资源 |

## 9. 可访问性与待评审项

键盘可完成导航、筛选、打开详情、发送消息和确认；Dialog/Drawer 管理焦点；颜色不是状态唯一编码；表格有语义标题；屏幕阅读器不播报每个 token；窄屏有等价的列表/详情路径。

待 DEV-TASK-165 确认运行时传输、恢复与取消能力；待补齐 Product Overview 字段与一致性语义；待现行 Design System V1.0 资产核验；本规格须独立 UX 评审并关闭 BLOCKER/MAJOR 后交 Owner 接受。

**本规格不构成 React 源码实现授权。**
