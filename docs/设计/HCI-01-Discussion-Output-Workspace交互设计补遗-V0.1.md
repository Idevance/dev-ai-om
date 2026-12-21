# HCI-01 Discussion Output Workspace 交互设计补遗 V0.1

- 日期：2026-12-21
- 关联任务：DEV-TASK-107
- 状态：**AI-APPROVED WITH CONDITIONS — DESIGN ONLY; IMPLEMENTATION NOT AUTHORIZED**
- 适用范围：Goal-chat 1.0 Alpha

## 1. 交互目标

Discussion Output 应该让用户轻松保留讨论中有价值的认识，而不是让用户维护一个知识库。

采用现有 **Chat + Subject Workspace** 双区域，不增加独立的知识管理页面或第二条 Conversation：

- Chat：LLM 识别、提出、整理和修改 Output 的主要交互面。
- Subject Workspace：当前 Subject 已保留 Outputs 的轻量索引和按需详情。

## 2. 形成与保留

1. LLM 发现值得保留的内容时，在 Chat 中简要说明价值，并呈现一个可读的 Output 草稿。
2. 用户可以自然语言要求修改、补充、保留、暂不保留或继续讨论。
3. **LLM 提出草稿不等于持久保留。** 只有用户明确要求保留或明确确认后，才形成持久 Discussion Output。
4. 不要求用户填写标题、摘要、来源等字段；LLM 负责整理。用户可以直接修改内容。
5. 未被保留的临时草稿无需成为 Workspace 中的独立条目。

## 3. Workspace 呈现

Workspace 中设置简洁的“讨论成果”区域：

- 列表项只显示标题、简短摘要、来源 Subject 和必要的成熟度提示。
- 用户选择某项后，按需查看完整内容及相关 Message 来源。
- 没有已保留成果时，显示简短、低干扰的空状态说明；不要求用户主动创建成果。
- 只呈现当前 Subject 可见/可用的 Outputs。跨 Subject 或 Goal-chat 的成果沿用现有访问控制和引用机制。
- 不引入文件夹、标签体系、评分、强制分类、复杂筛选、批量管理或独立知识库导航。

## 4. 修改、引用和采纳

- **修改**：用户可以在 Chat 中自然语言要求修改，或在查看 Output 时提出修改；LLM 负责更新整理内容，保留来源关系。Alpha 不要求完整版本历史界面。
- **引用**：用户可以要求 LLM 在当前讨论中参考某个 Output。LLM 应识别来源，并且只使用当前主体有权读取的内容。Workspace 不把所有 Outputs 自动注入每次模型上下文。
- **采纳**：如果用户希望把 Output 作为当前 Subject 已接受的结论或决定，LLM 应明确指出采纳对象和含义；意图不明确时先请求确认。查看、引用、编辑和保留都不代表采纳。

## 5. 完成与交接

- 只有进入用户主动确认的 Goal-chat Completed 流程后，才呈现 Candidate Handoff 的成果选择。
- 用户从已保留 Outputs 中选择零项或多项用于交接；可以不交接。
- 选择交接材料不等于确认 CUT；AI-PM 的 CUT Review 权威边界不变。
- Cancelled Goal-chat 不呈现或触发 Candidate Handoff；已保留 Outputs 仍然存在。
- Alpha 不在 Workspace 常驻一个容易与“保留”混淆的“提交 CUT”按钮。

## 6. 最小交互流程

```mermaid
flowchart TD
    A[用户与 LLM 讨论] --> B{LLM 发现有价值内容?}
    B -- 否 --> A
    B -- 是 --> C[Chat 中提出 Output 草稿及保留理由]
    C --> D{用户决定}
    D -- 修改 --> C
    D -- 暂不保留 / 继续讨论 --> A
    D -- 明确保留 --> E[形成 Discussion Output]
    E --> F[Subject Workspace 轻量展示]
    F --> G{后续使用}
    G -- 查看详情 --> F
    G -- 引用 --> H[当前讨论按权限参考来源]
    G -- 明确采纳 --> I[用户确认采纳含义]
    G -- 交接 --> J[Completed 流程中用户选择]
    J --> K[AI-PM Candidate Intake]
```

## 7. 验收场景

### AC-18 — LLM 建议不自动保存

**Given** LLM 在讨论中识别到有价值内容，**When** LLM 只提出 Output 草稿而用户尚未要求保留，**Then** 不创建持久 Output。

### AC-19 — 自然语言保留

**Given** Chat 中展示了 Output 草稿，**When** 用户说“保留这个”或表达同等明确意图，**Then** LLM 整理并保留 Output，无需用户填写结构化表单。

### AC-20 — Workspace 轻量查看

**Given** 当前 Subject 有已保留 Outputs，**When** 用户查看 Subject Workspace，**Then** 列表展示标题、摘要、来源 Subject 和必要成熟度；完整内容及 Message 来源按需查看。

### AC-21 — 引用不等于采纳

**Given** 用户要求在当前讨论中参考某 Output，**When** LLM 使用该 Output，**Then** 保留来源身份且不将其自动写为当前 Subject 的已接受结论。

### AC-22 — 交接只发生在完成流程

**Given** Goal-chat 仍为 Active 或已 Cancelled，**When** 用户查看 Discussion Outputs，**Then** 不提供或触发正式 Candidate Handoff；只有用户主动完成后才进入成果选择。

## 8. 非目标与限制

- 不定义像素级布局、颜色、动效或组件库。
- 不定义物理数据库 schema、API/DTO、持久化技术、版本历史机制。
- 不建立独立知识库、文件夹/标签/评分/分类或通用审批系统。
- 不自动将 Output 采纳为 Subject 决定、Goal、CUT 或 Task。
- 本补遗不授权实现。
