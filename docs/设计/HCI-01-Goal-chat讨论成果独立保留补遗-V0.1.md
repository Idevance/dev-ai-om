# HCI-01 Goal-chat 讨论成果独立保留补遗 V0.1

- 日期：2026-12-21
- 关联任务：DEV-TASK-106
- 状态：**AI-APPROVED WITH CONDITIONS — DESIGN ONLY; IMPLEMENTATION NOT AUTHORIZED**
- 适用范围：Goal-chat 1.0 Alpha

## 1. 决策

**讨论成果（Discussion Outputs）的保留与 Goal-chat 生命周期解耦。**

Goal-chat 的价值不只在于最终是否形成 Goal、是否进入正式工作或是否提交 Candidate Intake。用户与 LLM 在讨论过程中形成的部分认知、原则、发现、假设、问题和否定结论，可能具有独立的长期价值，应允许单独保留和复用。

## 2. 最小语义

- LLM 可以在讨论过程中识别值得保留的内容，并将其整理为简洁的 Discussion Output 草稿；用户可以修改、要求保留或确认。
- 不把每轮对话自动保存成一个 Output。原始 Message 历史继续承担完整讨论记录；Output 是有意形成的、可独立理解和复用的摘要/认知成果。
- Output 至少保留标题、内容/摘要、来源 Subject，以及相关源 Message 的引用关系。Alpha 不冻结物理字段或存储结构。
- Output 可以处于整理中或已确认的成熟度；这不构成正式采纳、决策批准或领域对象变更。
- 讨论中被否定的方案、原因和重要反例也可以成为 Output；保留不代表认可。

## 3. 生命周期边界

| Goal-chat / 用户动作 | Discussion Output 行为 |
|---|---|
| 讨论进行中 | 可以逐步形成、修订和保留 Output |
| Goal-chat Completed | 保留已有 Output；用户可选择零项或多项用于后续交接 |
| Goal-chat Cancelled | 保留此前已明确保留的 Output；不创建最终交接包，不提交 Candidate Intake |
| 用户不创建 Goal | 不影响 Output 保留 |
| 用户不提交 Candidate Intake | Output 仍可留存和复用 |

取消时不要求把所有临时草稿整理成最终成果；只保证此前已经明确保留的 Output 不因 Goal-chat 取消而被一并否决或删除。

## 4. 四种行为必须区分

1. **形成 / 保留**：将有价值的讨论内容整理为独立 Output。
2. **引用 / 复用**：在其他 Subject 或 Goal-chat 中参考 Output，并保留来源。
3. **明确采纳（Explicit Adoption）**：将 Output 作为当前 Subject 的已接受结论或决定；仍需用户明确确认。
4. **交接（Candidate Handoff）**：用户明确选择 Output 并授权本次交接后，才可提交 AI-PM Candidate Intake。

以上行为不自动相互触发。保留不是采纳，引用不是采纳，采纳也不等于授权交接。

## 5. 权威与范围

- Discussion Output 属于 Goal-chat 讨论成果，不是正式 Product/Project Domain Object、Goal、CUT 或 Task。
- Output 不能覆盖或修改其来源 Message；来源关系应可追溯。
- 跨 Subject / Goal-chat 的发现和引用仍受既有可见性及授权规则约束。
- AI-PM Candidate Intake、CUT、Task 权威边界不变。
- Alpha 不新增通用知识库、复杂审批、版本管理或自动分类系统。

## 6. 验收场景

### AC-14 — 讨论中逐步形成成果

Given Goal-chat 仍处于 Active，When 用户与 LLM 识别并整理一项有价值的认知，Then 可以形成独立 Discussion Output，不必等待 Goal-chat Completed。

### AC-15 — 取消不否决已保留成果

Given Active Goal-chat 已有用户明确保留的 Discussion Outputs，When 用户取消 Goal-chat，Then Goal-chat 进入 Cancelled 且不触发 Candidate Intake，但此前保留的 Outputs 继续存在并可在授权范围内引用。

### AC-16 — 保留与采纳分离

Given 当前 Subject 引用一个 Discussion Output，When 用户尚未明确采纳，Then 该 Output 不得被表述或写入为当前 Subject 的已接受决定。

### AC-17 — 完成但不交接

Given Goal-chat Completed 且存在多个 Discussion Outputs，When 用户选择不交接任何 Output，Then Outputs 仍然保留，且不创建 CUT 或正式认知变更。

## 7. 实施边界

本补遗只确定逻辑语义，不确定物理 schema、API、UI 细节、存储介质、保留期限或清理策略。上述内容需要单独设计和授权。本补遗不授权实现。
