# DEV-DECISION-019 — HCI-01 前端/集成线裁决与 ProjC V1 设计任务立项

- Status: **CONFIRMED BY PROJECT OWNER**（2026-12-23，答复「按照你的推荐执行」）
- Date: 2026-12-23
- Parent Tasks: [DEV-TASK-116](../任务/DEV-TASK-116-HCI-01-Goal-chat-1.0-Alpha-前端实现.md)、[DEV-TASK-117](../任务/DEV-TASK-117-HCI-01-Goal-chat-1.0-Alpha-Figma-UI设计.md)、[DEV-TASK-129](../任务/DEV-TASK-129-PC-共享能力目录-内容写入.md)、[DEV-TASK-131](../任务/DEV-TASK-131-ProjC-V1-服务领域与持久化设计.md)
- Authority source: Owner 对控制会话裁决清单（8 项）答复「按照你的推荐执行」；并确认 ProjC 后台代码位置 `D:\projects\congition`（Idevance/congition）。

## 1. Decision

| 编号 | 决策 |
|---|---|
| D19-1 | **OD-01 页签集合维持已确认口径**：Workspace 页签 = Overview / Domain Context / Outputs 三页签；Subjects 树在 Overview；Goal 在 Goal Header（Owner-confirmed UI 交互规范 V1.0 §2.2 既有口径，[前端实现准备 V0.2](../../设计/HCI-01-Goal-chat-1.0-Alpha-Figma-前端实现准备-V0.2.md) §OD 已登记）；Figma 画板的四页签表达按 DEV-TASK-117 修正。 |
| D19-2 | **OD-02 / GAP-API-01：后端补路由立项**——`GET /goal-chats/{id}/executions/{eid}` 在 116 R3（真实后端联调）前由后端任务补齐（ai-pm 仓，随 HCI-01 后端线派发；路由面登记 IVP-AI-PM-HTTP-001 随迁）。前端在此前保持中性「等待回复」兜底（已实现）。 |
| D19-3 | **PR 合并时机**：PR #13（Domain Object 可视化 MVP，已获代码层 ACCEPT）先行复核合并；PR #12（候选入口）随 116 契约修订闭环后一并处理。合并由 Owner 网页操作或书面授权控制会话执行。 |
| D19-4 | **IA-06/08/10 顺延**：待后端 PR #81/#82 合并 + 跨 Subject Outputs 引用/采纳的后端 API 面决策后另行立项。 |
| D19-5 | **DEV-TASK-083 分支**：维持现状留观（分支交付制，`fix/dev-task-083-project-create-team-id` @ `ca5c4db`），Owner 后续定采纳/合并/放弃。 |
| D19-6 | **docs 分支（`docs/hci-01-subject-solution-exploration-semantics` @ `d656c3db`）无需合并**：其两文件内容与 main 逐字节一致（经 PR #42 squash 合入 + 后续编辑吸收，git diff 为空）——记录取代关系，分支按仓库清理惯例处置（删除前须再核内容一致性）。 |
| D19-7 | **ProjC V1 服务设计任务立项**：[DEV-TASK-131](../任务/DEV-TASK-131-ProjC-V1-服务领域与持久化设计.md)（Ready；设计/文档，dev-ai-om 内；实现仓 `Idevance/congition` = Owner 确认的 `D:\projects\congition`）。设计完成后经独立评审 + Owner 批准，ProjC 服务实现任务方可立项。 |

## 2. 待 Owner 明确的事项

- DEV-TASK-131 的设计执行派发：Owner 开新会话粘贴派发提示词（已随本登记交付），或指派其他执行方。
- D19-3 的合并操作执行者（Owner 网页操作，或书面授权控制会话代执行）。

## 3. Governance

- 本决策记录裁决与立项；不授权 116 契约修订之外的前端实现、PC/ProjC 服务实现、协议状态变更或建仓动作。
- 各裁决的执行落地（116 修订、117 评审派发、128 转正批准）按各自任务文件与评审文件推进。

## 4. 修订记录

- 2026-12-23：首次记录（D19-1…D19-7，Owner「按照你的推荐执行」）。
