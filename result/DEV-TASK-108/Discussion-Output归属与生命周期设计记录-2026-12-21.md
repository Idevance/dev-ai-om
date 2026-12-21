# DEV-TASK-108 — Discussion Output 归属与生命周期设计记录

- 日期：2026-12-21
- 状态：**Completed · AI-approved with conditions**
- 设计一致性：**PASS WITH CONDITIONS**
- 授权：Owner “go”；仅限设计与文档

## 1. 目标

明确 Discussion Output 属于谁、Subject 与其是什么关系、终态后是否继续存在，以及跨 Subject / Goal-chat 如何复用。

## 2. 结论

采用 Goal-chat-scoped ownership：

- Output 归属于一个且仅一个 Goal-chat。
- 来源 Subject 是 provenance/context，不是 owner。
- 已保留 Output 不因 Subject Inactive 或 Goal-chat Completed/Cancelled 而失效。
- 跨 Subject / Goal-chat 复用是受权限约束的引用，不复制或转移原成果。
- 新讨论形成实质不同且用户明确要求保留的综合成果时，创建新的本地 Output，并保留来源 Output 引用。
- Subject fork 不自动复制 Outputs。
- 不增加全局知识库、额外生命周期状态或自动传播机制。

## 3. 依据与边界

该模型延续 DEV-TASK-106 的“成果保留独立于 Goal-chat 最终状态”及 DEV-TASK-107 的“当前 Subject Workspace 只呈现当前 Subject 可见/可用成果”。将 Owner 与 Origin 分离，避免把 Workspace 展示范围误当成数据所有权，也避免 Subject 生命周期影响成果存续。

授权检查、Explicit Adoption、Candidate Handoff 和 AI-PM CUT authority 均不改变。

## 4. 验收

- Goal-chat ownership 与 Subject provenance 清晰分离。
- Subject / Goal-chat 终态不级联失效 Output。
- 跨上下文复用保留原始 owner 和来源。
- 派生新成果创建新 Output，不覆盖来源。
- Subject fork 不复制 Output。
- Alpha 复杂度保持最小。

## 5. 限制

本记录不构成 Owner 对每个语义细节的逐项确认；本任务按“go”执行 bounded design/documentation，AI 评审结论为 PASS WITH CONDITIONS。未执行独立评审。

未修改源代码、API/DTO、数据库 schema/migration、测试或运行时；未创建 PR、未合并、未发布、未部署。
