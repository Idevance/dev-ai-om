# HCI-01 Discussion Output 归属与生命周期补遗 V0.1

- 日期：2026-12-21
- 关联任务：DEV-TASK-108
- 状态：**AI-APPROVED WITH CONDITIONS — DESIGN ONLY; IMPLEMENTATION NOT AUTHORIZED**
- 适用范围：Goal-chat 1.0 Alpha

## 1. 核心结论

**Discussion Output 归属于 Goal-chat；来源 Subject 用于记录形成它的讨论上下文，不承担所有权或生命周期管理。**

这一规则同时满足两点：Output 有明确、稳定的来源；Subject 停用或 Goal-chat 结束后，已保留成果仍然存在。

## 2. 归属与来源

- 一个已保留 Output 只属于一个 Goal-chat。
- 每个 Output 记录其来源 Subject，以及相关源 Message 引用。
- Source Subject 是 provenance/context，不是 Output owner。
- 不建立全局独立 Output 所有权，也不把 Output 从来源 Goal-chat 中剥离。
- Subject 的 Active/Inactive、CurrentSubject 切换、派生、拆分或合并，不改变既有 Output 的所有权和来源记录。

## 3. 生命周期

- Goal-chat Completed 或 Cancelled 后，已明确保留的 Outputs 继续存在。
- Subject 变为 Inactive 不删除、不隐藏、不转移其 Outputs；仍按现有权限与可见性规则访问。
- Goal-chat 终态不等于 Output 失效；但 Candidate Handoff 仍只允许在用户主动确认 Completed 的流程中进行。
- Cancelled Goal-chat 不交接候选材料；已保留 Outputs 不受影响。
- Alpha 不新增 Output Archived/Transferred 等状态，也不引入级联删除或额外生命周期工作流。

## 4. 跨 Subject / Goal-chat 复用

- 同一 Goal-chat 内跨 Subject 使用 Output，采用引用，不复制正文、不改变原 Output 的 owner/source。
- 新 Goal-chat 引用旧 Output 时，同样只建立受权限约束的来源引用；原 Output 仍归属于原 Goal-chat。
- 跨 Goal-chat 发现、读取和引用必须沿用现有授权边界；不能因存在引用而推定当前 Goal-chat 自动获得源 Goal-chat 的全部访问权限。
- 引用不是本地保留，不改变原成果成熟度，也不代表当前 Subject 或 Goal-chat 已采纳来源观点。

## 5. 派生与新成果

- Subject fork 继承的是按 ForkMessageId 规则可见的 Message 历史；不自动复制 Outputs。
- 派生 Subject 可以在授权范围内引用来源 Goal-chat 的既有 Output。
- 如果当前讨论形成了实质不同的新认识，且用户明确要求保留，创建一个新的 Output：归当前 Goal-chat、来源归当前 Subject，并记录其来源 Output 引用（如适用）。
- 新 Output 不覆盖、不移动、不改变原 Output。普通引用、解释或讨论不自动产生新 Output。

## 6. 与既有行为的边界

以下行为保持独立：

1. 保留 Output：用户明确要求或确认后形成持久成果。
2. 引用 Output：在当前讨论中参考来源，不代表采纳。
3. Explicit Adoption：用户明确确认后，才作为当前讨论的已接受结论或决定。
4. Candidate Handoff：用户在 Completed 流程中明确选择并授权交接。
5. CUT 确认：仍由 AI-PM 权威流程记录，不由 Goal-chat 或 Output 代替。

## 7. 最小心智模型

| 概念 | 规则 |
|---|---|
| Owner | 一个 Goal-chat |
| Origin | 来源 Subject + 相关源 Message |
| Cross-context reuse | 引用原 Output |
| New synthesis | 当前 Goal-chat/Subject 创建新 Output，并保留来源引用 |
| Lifetime | 不受 Subject 状态或 Goal-chat 终态影响 |
| Handoff | 仅限用户授权的 Completed 流程 |

以上是逻辑设计，不冻结物理 schema、API/DTO 或持久化实现。

## 8. 验收场景

### AC-23 — Subject 停用不影响 Output
**Given** 一个 Subject 有已保留 Output，**When** 该 Subject 变为 Inactive，**Then** Output 仍归原 Goal-chat 所有，来源仍指向该 Subject，且可按权限引用。

### AC-24 — Goal-chat 终态不使 Output 失效
**Given** Goal-chat 有已保留 Outputs，**When** Goal-chat 进入 Completed 或 Cancelled，**Then** Outputs 继续存在；Cancelled 不触发 Candidate Handoff。

### AC-25 — 跨 Goal-chat 引用不转移所有权
**Given** 新 Goal-chat 获准读取旧 Goal-chat 的 Output，**When** 当前讨论引用该 Output，**Then** 原 Output 仍归原 Goal-chat；引用不复制或转移所有权，也不自动授予其他访问权。

### AC-26 — 新综合成果独立保留
**Given** 当前讨论基于来源 Output 形成实质不同的新认识，**When** 用户明确要求保留，**Then** 创建当前 Goal-chat 所有的新 Output，并保留来源 Output 引用；原 Output 不变。

### AC-27 — Subject fork 不复制 Output
**Given** 从 Subject A 派生 Subject B，**When** B 继承 A 的部分 Message 历史，**Then** A 的 Outputs 不被复制；B 可在授权范围内引用来源成果。

## 9. 非目标与限制

- 不建立全局知识库或跨 Goal-chat Output 管理中心。
- 不自动复制、迁移、同步或级联删除 Outputs。
- 不增加 Output 生命周期状态机、转移流程或版本历史系统。
- 不改变 Candidate Intake、CUT、Task 的权威边界。
- 不定义物理 schema、API/DTO、数据库迁移或 UI 像素规格。
- 本补遗不授权实现。
