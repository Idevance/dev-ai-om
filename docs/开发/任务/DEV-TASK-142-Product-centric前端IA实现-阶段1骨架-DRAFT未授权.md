# DEV-TASK-142 — Product-centric 前端 IA 实现 · 阶段 1 骨架（DRAFT 契约，未激活未授权）

> **状态（2026-12-25 更新）：已激活——Owner「授权」+ [DEV-决策-023](../决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md) D23-3。阶段 2（Harness Inbox 真实数据面）按 D23-4 在后端端点合入后派发。以下原始拟稿警示保留为历史。**
> 依据链：设计基线 = [DEV-TASK-139 V0.2](../../设计/Product-centric前端信息架构-设计候选-V0.2.md)（Owner 已验收，[DEV-决策-020](../决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-1）；裁决 = D20-2（四区主导航 + Product Overview 默认工作区 + Settings 下沉）、D20-3（Resources 初期只读）。
> 拟稿：控制会话，2026-12-25（Owner「推进」指示下的派发材料准备；design ACCEPT 可备派发材料 ≠ 实现授权，同 DEV-决策-014 先例）。

- Task ID（拟）: `DEV-TASK-142`
- Type: **FRONTEND IMPLEMENTATION**（`Idevance/ai-pm-frontend`）
- Status: **Authorized · Activated（[DEV-决策-023](../决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md) D23-3，Owner 2026-12-25「授权」）**
- 拟授权范围（激活后生效）: 仅 `ai-pm-frontend` 阶段 1 范围；不改 `ai-pm` 后端、不改 API/DDL/协议。

## 1. Objective（拟）

按已验收基线 V0.2（§3 建议的信息架构、§4 四区域交互约束）实现 Product-centric IA **骨架阶段**：用户进入 Product 即见四区主导航与默认工作区；Project 降级为聚合卡片上的筛选器/下钻（数据面仍全部复用现有 per-project 端点——阶段 1 不依赖任何新后端）。

## 2. 拟 Scope（阶段 1）

1. **导航重构**：Global 组 `/products` 提升；Product 工作区四区主导航（Goal-chat / Harness Inbox / Execution / Resources）按基线 §3/§4；Goal-chat 入口默认 OwnerScope=Product（不改既有 Goal-chat 不可变 OwnerScope——基线 §2.3）。
2. **Product Overview 默认工作区**：四区摘要入口；Members / Projects / Repositories / SSH Keys / Lifecycle 下沉 Settings/管理入口（D20-2）。
3. **Execution 区（观察面）**：复用现有 per-project 端点在前端做 Product 关联 Project 的聚合展示（基线 §7 约束：标识所属 Project、分页/截断/覆盖范围显式、区分空/无权限/未实现/失败状态）；**不伪造 Product-wide 后端能力**。
4. **Resources 区（只读壳）**：按 D20-3 只读清单 + 状态区分（Available / Not configured / Unavailable / No access / Loading / Error）；KB/PC/ProjC 展示能力不超出现有 provider read 契约（基线 §4.4；DEV-TASK-122/127/136/137 现状按当前 HEAD 重新核实后接线，未接通的用显式缺口态）。
5. **Harness Inbox 区（占位态）**：阶段 1 只交付**诚实的占位/过渡态**（复用现有 per-project waiting 入口聚合跳转或显式"依赖后端契约"缺口态）；真实聚合数据面 = 阶段 2，依赖 DEV-TASK-141。
6. **迁移与深链**：现有 Project 入口/深链全部保留（基线 §12 评审要求 + AC-09）；不覆盖既有 Goal-chat 画板对应实现。

## 3. 拟 Non-goals

- 不改后端/任何仓库除 `ai-pm-frontend` 外的代码；不新增后端端点。
- 不实现 Product-wide 聚合数据面（阶段 2，DEV-TASK-141 闭环后另行授权）。
- 不重新设计 Goal-chat（HCI-01 Alpha 交付物不动）。
- 不做 Project-centric 页面删除式重构（保留式迁移）。

## 4. 拟 Acceptance（概要，激活时细化）

- 四区导航 + Product Overview 默认工作区 + Settings 下沉可用（D20-2 逐项）。
- Execution/Resources 展示不超出现有契约；不可用/空/无权限/未实现四态可区分（D20-3 + 基线 §7）。
- Harness Inbox 占位态诚实标注依赖，不伪造聚合能力。
- 既有 Project 路由/深链回归通过；Goal-chat 行为回归通过。
- Figma 基线（DEV-TASK-139 §8 交付建议）对齐；缺失能力以设计注释标注依赖。

## 5. Gates（激活时生效）

- 实现仓库流程：`ai-pm-frontend` 按其 PR 工作流（Owner 合并）；dev-ai-om 侧交付记录直接 main。
- 独立评审：阶段 1 交付后独立验证 + Owner 验收；本契约激活本身即 Owner 授权行为。
- 证据：路由变更清单、四态展示截图/测试、深链回归记录、精确 commit。

## Status log

- 2026-12-25: Owner「授权」激活本任务（[DEV-决策-023](../决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md) D23-3）；按 §2 阶段 1 范围执行。Actor：控制会话。
