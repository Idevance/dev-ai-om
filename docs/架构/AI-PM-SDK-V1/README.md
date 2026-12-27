# AI-PM SDK Architecture V1 — 规划文档索引

- 状态：**Proposed（待产品负责人接受；含 Owner 2026-12-27 已确认的命名/废弃/Infra npm 包迁移方向）**
- 最终状态：`ARCHITECTURE PLANNING COMPLETE / PENDING PRODUCT OWNER ACCEPTANCE`
- 规划日期：2026-12-27
- 范围：`Idevance/ai-pm-frontend`、`Idevance/ai-pm`、`Idevance/infra`（仅调查与规划；**不迁移代码、不改 API/后端/前端实现**）

## 调查基线

| 仓库 | 分支 / Commit |
|---|---|
| `Idevance/ai-pm-frontend` | `main` @ `70f01f4ecc8886e5177a449f2e7b295be2f65f21` |
| `Idevance/ai-pm` | `origin/master` @ `05cbe10f7d5f5ba563361345653bb682d8cdc5db` |
| `Idevance/infra` | `main` @ `2f5057a6304d24be6f190429f03da6c644a07299` |
| `Idevance/dev-ai-om`（本文档落盘基线） | `main` @ `419c8a9edcb051b6558e6ecc3f22aa56c4f6acb5`（推送前核对 `origin/main` 已前进至 `8614b89c`，含 Vue 3 UI V2.1 接受状态同步；已 rebase 并同步状态） |

## 文档清单（按阅读顺序）

| 文档 | 内容 |
|---|---|
| [TARGET-ARCHITECTURE.md](TARGET-ARCHITECTURE.md) | 最终系统架构、Workspace 结构、Package 职责概要与依赖方向、继承的 AI-PM 领域约束、契约/发布目标 |
| [PACKAGE-BOUNDARIES.md](PACKAGE-BOUNDARIES.md) | 各 Package 的公开/内部接口、禁止依赖、过渡资产处置、依赖矩阵与边界门禁 |
| [SDK-API-DESIGN.md](SDK-API-DESIGN.md) | `ai-pm-sdk` / `ai-pm-vue` / `infra-sdk` API 设计、初始化、认证集成、错误处理、目标使用体验（按后端现实修正） |
| [BACKEND-CAPABILITY-MAPPING.md](BACKEND-CAPABILITY-MAPPING.md) | SDK 能力域与 `ai-pm`/`infra` 真实路由、源码与成熟度映射；Goal Chat/Conversation/Context/Human Gate 差异；契约与版本差距 |
| [MIGRATION-ROADMAP.md](MIGRATION-ROADMAP.md) | Phase 0–7 分阶段条件、范围、不包含项、交付物、测试、验收、回滚与工作量估算 |
| [ARCHITECTURE-DECISIONS.md](ARCHITECTURE-DECISIONS.md) | 14 条架构决策提案（含备选/理由）与 10 个待产品负责人确认的问题 |

## 核心结论速览

- **目标结构**：`apps/web` + `packages/{ai-pm-contracts, ai-pm-sdk, ai-pm-vue, infra-contracts, infra-sdk}`；`apps/web → ai-pm-vue → ai-pm-sdk → ai-pm-contracts`，`apps/web → infra-sdk → infra-contracts`；`infra-sdk` 不依赖 AI-PM；V1 中 `ai-pm-sdk` 不直接依赖 `infra-sdk`。
- **后端能力**：`ai-pm` 有 363 条抽取路由（Goal Chat 30 条）与 83 个迁移，但无提交的机器可读契约源；Goal Chat 正处 V0.4 物理模型重设计窗口：领域语义已 Owner-accepted candidate（2026-12-27，尚未合入 main），Vue 3 UI 交互规范 V2.1 已 Owner-accepted 并合并入 main，DEV-TASK-174 Backend baseline 已接受、DEV-TASK-176 已激活；Owner 已接受修订轮 6 的 HTTP 契约 accepted baseline blob `ba3af590…`（候选文档仍标 DRAFT），中央 `IVP-AI-PM-HTTP-001` 增量仍 PROPOSAL/DRAFT，`dev-ai-om` 中 DEV-TASK-174 未 COMPLETED、DEV-TASK-177 仍 `Proposed / Not Authorized`；当前 `ai-pm` master 仍是 `goal_chat.main_conversation + subject`。
- **Goal Chat 产品约束差异**：已关闭只读只有部分实现（多数写入口 `active` 守卫，409 `goal_chat_not_active`；`retain_output` 仅拒 `cancelled`）；"未产生 KB/PC/ProjC 或 Work Package/Task 使用记录才可写"**未实现/未接线**。
- **Conversation 关系**：Goal Chat 不复用旧项目 Conversation（迁移 0076 注释），`GoalChatView` 无 `conversationId`；SDK 分设 `goalChats` 与 `projectConversations`，不按原示例提供 `conversations.get(goalChat.conversationId)`。
- **Human Gate**：审批决定、交互回复、Goal Chat 入口均有后端 human 校验（静态源码证据）；SDK 只表达操作/状态/错误，不做安全边界。
- **Owner 已确认（2026-12-27）**：契约包按领域前缀命名 `@idevance/ai-pm-contracts` / `@idevance/infra-contracts`（复数 `contracts`）；**废弃 `@idevance/contracts@1.9.0`**，不再向其发布新版本；**Infra npm 包从 `Idevance/infra` 迁入 `Idevance/ai-pm-frontend`**——`@idevance/iam-services`、`audit-services`、`notification-services`、`file-services@1.9.0` 并入 `packages/infra-sdk`，`@idevance/http`（infra 1.9.0 与前端 1.8.1 合并）成为 workspace 内部包，infra 仓库保留服务实现与 `contracts/*.yaml`/OpenAPI 契约真源；private `@idevance/cli` 与 Java/Rust SDK 不在此次迁移。
- **关键阻塞/待决**：AI-PM 契约源缺失；`@idevance/contracts@1.9.0` 废弃方向已定但 registry `npm deprecate` 标记尚未执行（属发布流程）；旧 `@idevance/contracts`/无 scope `*-services@1.10.1` 与 infra `@idevance/*@1.9.0` 的行为基准及旧包名兼容转发策略待确认；`config-services`/`prue-services` 源码归属未明；Goal Chat V0.4 HTTP 契约修订轮 6 baseline 已获 Owner 接受但中央 IVP 增量仍未接受/登记、DEV-TASK-176/177 尚未落地；"使用记录触发冻结"未实现；AI Agent 定位与 human-only 入口冲突；CI 仍暂停（需 Owner 决策）。

## 边界声明

- 本目录仅为规划，**不构成 Phase 1 实施授权**；未创建任何 `apps/`/`packages/` 代码，未改动 `ai-pm-frontend`、`ai-pm`、`infra` 业务实现，未修改 `protocol/**`。
- Owner 已确认的命名/废弃/迁移方向仅记录为架构决策，**未执行源码迁移、npm 发布或 registry deprecated 标记**；这些属于后续授权任务/发布流程。
- 任何对外表述不得声称本架构已获产品负责人批准；待确认问题见 `ARCHITECTURE-DECISIONS.md` §2。

**ARCHITECTURE PLANNING COMPLETE / PENDING PRODUCT OWNER ACCEPTANCE**