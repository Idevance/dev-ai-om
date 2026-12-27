# AI-PM SDK Architecture V1 — 规划文档索引

- 状态：**Accepted（Owner 2026-12-27 接受目标架构与 5 包边界；Phase 1+ 实施另行授权）**
- 最终状态：`ARCHITECTURE ACCEPTED (2026-12-27) / PHASE IMPLEMENTATION NOT YET AUTHORIZED`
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
| [ARCHITECTURE-DECISIONS.md](ARCHITECTURE-DECISIONS.md) | 架构决策（含备选/理由）与 Owner Q1–Q10 决策记录 |

## 核心结论速览

- **目标结构**：`apps/web` + `packages/{ai-pm-contracts, ai-pm-sdk, ai-pm-vue, infra-contracts, infra-sdk}`；`apps/web → ai-pm-vue → ai-pm-sdk → ai-pm-contracts`，`apps/web → infra-sdk → infra-contracts`；`infra-sdk` 不依赖 AI-PM；V1 中 `ai-pm-sdk` 不直接依赖 `infra-sdk`。
- **后端能力**：`ai-pm` 有 363 条抽取路由（Goal Chat 30 条）与 83 个迁移，但无提交的机器可读契约源；Goal Chat 正处 V0.4 物理模型重设计窗口：领域语义已 Owner-accepted candidate（2026-12-27，尚未合入 main），Vue 3 UI 交互规范 V2.1 已 Owner-accepted 并合并入 main，DEV-TASK-174 Backend baseline 已接受、DEV-TASK-176 已激活；Owner 已接受修订轮 6 的 HTTP 契约 accepted baseline blob `ba3af590…`（候选文档仍标 DRAFT），中央 `IVP-AI-PM-HTTP-001` 增量仍 PROPOSAL/DRAFT，`dev-ai-om` 中 DEV-TASK-174 未 COMPLETED、DEV-TASK-177 仍 `Proposed / Not Authorized`；当前 `ai-pm` master 仍是 `goal_chat.main_conversation + subject`。
- **Goal Chat 产品约束差异**：已关闭只读只有部分实现（多数写入口 `active` 守卫，409 `goal_chat_not_active`；`retain_output` 仅拒 `cancelled`）；"未产生 KB/PC/ProjC 或 Work Package/Task 使用记录才可写"**未实现/未接线**。
- **Conversation 关系**：Goal Chat 不复用旧项目 Conversation（迁移 0076 注释），`GoalChatView` 无 `conversationId`；SDK 分设 `goalChats` 与 `projectConversations`，不按原示例提供 `conversations.get(goalChat.conversationId)`。
- **Human Gate**：审批决定、交互回复、Goal Chat 入口均有后端 human 校验（静态源码证据）；SDK 只表达操作/状态/错误，不做安全边界。
- **Owner 已确认（2026-12-27）**：接受目标架构与 5 包边界（Q1）；契约包按领域前缀命名 `@idevance/ai-pm-contracts` / `@idevance/infra-contracts`（复数 `contracts`）；**废弃 `@idevance/contracts@1.9.0`**；**Infra 的所有 npm package 从 `Idevance/infra` 迁入 `Idevance/ai-pm-frontend`**（含 private `@idevance/cli` 与 `docs-site`/`token-server`/`e2e` 等 private workspace 包；保持 private 包不发布）；`@idevance/iam-services`、`audit-services`、`notification-services`、`file-services@1.9.0` 并入 `packages/infra-sdk`，`@idevance/http`（infra 1.9.0 与前端 1.8.1 合并）成为 workspace 内部包；infra 仓库保留服务实现与 `contracts/*.yaml`/OpenAPI 契约真源；非 npm 资产（Go/Rust 服务、Java/Rust SDK）不迁移。
- **其余决策（2026-12-27）**：CI 保持暂停、等待重启（Q8）；Q7 按推荐推进——AI-PM 后端产出 provider-owned OpenAPI/等价 schema + 生成脚本、项目控制会话登记协议增量并另立后端任务；Q2/Q3/Q4/Q5/Q9/Q10 均按推荐（详见 `ARCHITECTURE-DECISIONS.md` §2）。Goal Chat SDK 等 V0.4 中央协议增量登记与后端实现落地后再稳定；使用记录冻结另立后端任务；V1 不绕过 human gate；旧服务包不发布兼容转发包；registry deprecated 由发布 owner 执行；先本地打包验证、后续私有 registry、Phase 7 前不发布。
- **尚待实施/未执行事项（非 Owner 未决决策）**：AI-PM provider 契约源任务待创建与启动；Goal Chat V0.4 中央 `IVP-AI-PM-HTTP-001` 增量仍 PROPOSAL/DRAFT、DEV-TASK-176/177 尚未落地；"使用记录触发冻结"未实现；旧 `*-services@1.10.1` 与 infra `@idevance/*@1.9.0` 行为差异待核对；`config-services`/`prue-services` 源码归属待查明；`@idevance/contracts@1.9.0` registry deprecated 未执行；CI 按 Owner 决定保持暂停；上述实施/发布动作均未授权执行。

## 边界声明

- 本目录仅为规划，**不构成 Phase 1 实施授权**；未创建任何 `apps/`/`packages/` 代码，未改动 `ai-pm-frontend`、`ai-pm`、`infra` 业务实现，未修改 `protocol/**`。
- Owner 已确认的命名/废弃/迁移方向仅记录为架构决策，**未执行源码迁移、npm 发布或 registry deprecated 标记**；这些属于后续授权任务/发布流程。
- 架构已由 Owner 接受（2026-12-27，Q1）；**未授权任何 Phase 1+ 代码实施**，实施前需单独授权。决策记录见 `ARCHITECTURE-DECISIONS.md` §2。

**ARCHITECTURE ACCEPTED (2026-12-27) / PHASE IMPLEMENTATION NOT YET AUTHORIZED**