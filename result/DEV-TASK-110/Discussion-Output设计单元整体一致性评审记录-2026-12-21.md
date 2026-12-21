# DEV-TASK-110 — Discussion Output 设计单元整体一致性评审记录

- 日期：2026-12-21
- Repository：`Idevance/dev-ai-om`
- 审查对象：HCI-01 Alpha baseline §§2.10–2.13；DEV-TASK-106–109 的 Task 文档、设计补遗及任务索引。
- 评审方式：AI-led cross-document consistency review；非独立评审。
- 结论：**PASS WITH CONDITIONS**

## 1. 总体结论

DEV-TASK-106–109 可以作为一个完整的 Discussion Output 设计单元。四项设计没有破坏核心模型的实质冲突，不需要重开四个任务，也不需要继续增加独立机制。

核心模型闭合：

1. LLM 在讨论中识别并起草，用户明确要求/确认后才持久保留。
2. Output 归属于一个 Goal-chat；来源 Subject 与 Message 只承担 provenance。
3. Output 生命周期独立于 Subject 状态及 Goal-chat Completed/Cancelled。
4. Workspace 是当前 Subject 的轻量视图；Chat 负责自然语言形成、修改。
5. 跨上下文复用引用原 Output；新综合成果须由用户明确要求保留，成为新的本地 Output。
6. 引用不等于 Explicit Adoption；保留/采纳不等于 Candidate Handoff。
7. 仅在 Completed 用户授权流程交接；AI-PM 管理 Candidate Intake、CUT 和正式 Task。

## 2. 必须保留的三个精确条件

### C-1 — Workspace 的“可用”不等于 Goal-chat 全量可见

DEV-TASK-107 §3.11 / 补遗 §3 规定 Workspace 只呈现当前 Subject 可见/可用的 Outputs；DEV-TASK-108 又明确 Output owner 是 Goal-chat，Source Subject 不是 owner，并规定跨 Subject 使用走引用。

统一解释应为：

- 当前 Subject 自己形成的 retained Outputs 可列出；
- 其他 Subject 的 Output 只有在按授权流程显式引用/提供给当前 Subject 后，才属于当前 Subject 可用范围；
- 不得因为两个 Subject 属于同一 Goal-chat，就自动把所有 Output 列入或注入当前 Subject；
- 引用仍然指向原 Output，不创建副本、不转移 owner。

这是对“可见/可用”的范围澄清，不增加新的实体或状态。

### C-2 — 跨 Subject Public Output 规则与跨 Goal-chat discoverable 范围要对齐

Alpha baseline §2.5 当前规定跨 Subject 默认通过来源 Subject 的 Public Outputs 发现、读取和引用；§2.13 与 DEV-TASK-109 使用“当前用户有权发现的 retained Outputs”表述。

两者应按以下优先关系理解：

- 跨 Subject 默认发现范围受 Public Output 规则约束；
- 跨 Goal-chat 发现范围还必须满足权威权限系统的 discover/read 授权；
- 用户提出请求只限定本次操作目的，不会覆盖 visibility 或权限；
- 不可访问内容及其存在性不得泄露；
- Alpha 不新增 Public/Private 以外的可见性层级，也不设计权限缓存/索引。

建议在统一基线中明确“authorized discoverable”同时受 visibility 与 authoritative access checks 约束，避免将其误读为任何 retained Output 都可被搜索。

### C-3 — “找一下”与“读取全文”严格分离

DEV-TASK-109 已区分发现、查看详情、参考/比较/分析：

- “找一下/有没有”只允许在授权范围内做发现，并展示最小必要匹配信息；
- “查看详情”允许按权限读取详情；
- “参考/使用/比较/分析”允许为本次明确目的读取并引用匹配内容；
- 发现请求不自动授权完整正文读取、采纳或交接；
- 每次发现和读取均由权威服务端校验。

统一基线应保留这条分层，不要把用户一次自然语言请求扩大为持续授权。

## 3. 逐域一致性检查

| 领域 | 结果 | 说明 |
|---|---|---|
| 形成与保留 | PASS | 明确用户意图才持久化；草稿不自动保存 |
| 成熟度与采纳 | PASS | Draft/Confirmed 不等于 adoption |
| Workspace | PASS WITH CONDITION | 需明确当前 Subject 可用范围 |
| Owner / provenance | PASS | Goal-chat owner；Subject/Message source |
| Goal-chat 生命周期 | PASS | Completed/Cancelled 不级联删除 |
| Subject fork | PASS | 继承 Message 可见历史，不复制 Outputs |
| 跨 Subject 复用 | PASS WITH CONDITION | 受 Public Output 和权限边界共同约束 |
| 跨 Goal-chat 发现 | PASS WITH CONDITION | discover/read 授权分层且按请求限定 |
| 新综合成果 | PASS | 用户明确保留后创建新 Output，引用来源 |
| Explicit Adoption | PASS | 只由用户明确确认 |
| Candidate Handoff | PASS | Completed 流程中用户选择并授权 |
| CUT / Task authority | PASS | AI-PM 权威不变 |
| Alpha 复杂度 | PASS | 无需全局库、复杂搜索或额外状态机 |

## 4. 重复与复杂度判断

- DEV-TASK-106 定义 Output 本体及保留语义。
- DEV-TASK-107 定义 Workspace 交互。
- DEV-TASK-108 定义 owner、provenance、lifetime 和 reference。
- DEV-TASK-109 定义跨 Goal-chat discovery/read/reference 的自然语言流程与授权边界。

这些文档对“引用不等于采纳”“不建全局知识库”“AI-PM 保持 CUT 权威”等重复强调，是跨章节安全边界的必要重申，不构成需要删除的冗余。当前没有必要再拆分对象或增加新的 workflow。

## 5. 决策建议

接受四项设计作为一个整体的 Alpha 逻辑基线，结论为 **PASS WITH CONDITIONS**。下一步只需将 C-1～C-3 以简洁文字收敛到一个权威基线/补遗中；不需要新增产品功能，不需要重做 106–109，也不应据此直接启动实现。

实现、API/DTO、schema/index、迁移、测试和部署仍需独立授权。
