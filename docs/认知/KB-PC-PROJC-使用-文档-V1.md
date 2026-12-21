# KB / PC / ProjC 使用文档 V1 —— CUT 更新全链路

- 状态：**草稿（Draft）——待 Owner 评审；本文档不构成实现授权**
- 版本：1.0
- 负责人：AI-PM 产品治理
- 读者：认知服务的使用者、实现者、评审者和接入智能体的作者
- 依据基线（均在 `Idevance/dev-ai-om` main `3c4a0263` 实读）：
  - [CUT 协议基线 V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)（Proposed；行为基线 Owner 已确认，线路级 12 项 TBD）
  - [KB / PC / ProjC 独立重构架构基线 V1](KB-PC-PROJC-独立-重构-架构-基线-V1.md)（Owner 已确认；§5 CUT 集成、§14 KB V1 决策、§16 三仓库 Git 拓扑、§16.1 RoomKit 边界与 Workspace 模型）
  - [Candidate Intake 交接协议](../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md)（Draft 0.2.7，未激活）
  - [ProjC 数据模型与治理基线 V1](PROJC-数据-模型-与-治理-基线-V1.md) §CUT 消费（领域历史证据帧）
  - [PC V1 服务设计候选稿](PC-V1-服务-设计-候选-2026-12-17.md)（DRAFT）
  - `Idevance/congition` main `3cb4b9b` README（实现现状事实来源）

本文档是**使用视角的组织文档**：它把上述 Owner 已确认基线中与"一次认知更新如何发生"相关的行为组装成端到端叙述，不引入任何新状态、新字段或新契约；所有 TBD 仍为 TBD。行为冲突时，一律以上列基线原文为准。

## 1. 当前实现现实（先读）

本文描述的是**目标使用模型**，不是已上线能力。截至 2026-12-21：

- `Idevance/congition` 中 KB / PC / ProjC 三个服务本体**尚未开始实现**；已实现的仅有 cognition-fs 文件系统适配器（RoomKit FS V1 各 Task 已合并）。
- CUT 协议为 **Proposed**：行为决策已由 Owner 确认，但传输端点、鉴权、schema、序列化、预留时效、回调策略、一致性测试等 12 项线路级绑定全部 TBD，协议明确禁止据此实现。
- Goal-chat → AI-PM 的候选材料交接协议为 **Draft 0.2.7，未激活**，物理契约仅为 AI-PM 进程内接口。
- ai-pm 内的旧 PC / KB / ProjC 实现已退役（PR #65，squash `194f2b49`），仅作历史证据。

因此本文中一切"服务如何处理 CUT"的描述均为**目标行为**；"如何调用"类细节在 TBD 解决前不存在。

## 2. 一句话模型

CUT（Cognition Update Task）是 AI-PM 用来把一条**经用户确认的认知更新候选**提交给三个独立认知权威（KB、PC、ProjC）的不可变、一次性工作项。它是对各领域"自行决策"的请求——不是第四个认知系统，不是发布命令，也不对领域事实拥有权威。

用户确认一条 CUT，授权的是**三个服务各自去评估和处理**这份更新；不等于任何一个领域发布了正式事实。

## 3. 参与者与责任

| 参与者 | 在 CUT 更新链路中做什么 | 不做什么 |
|---|---|---|
| 用户 | 在讨论中逐条确认 CUT，对内容有最终决定权 | — |
| LLM | 协助起草和评审 CUT，解释证据、准确性、需求影响和与已知事实的冲突；在服务侧用文件工具直接改 Markdown | 代用户确认；生成脚本或直接运行 Git 改语料库 |
| AI-PM | CUT 身份/内容生命周期、确认记录、冻结与摘要、全量分发、逐服务跟踪、Task 创建权威 | 预分类目标服务、评估知识价值、编辑 KB/PC/ProjC 事实 |
| KB / PC / ProjC | 各自独立决定吸收与否；`accepted` 时把 Markdown 更新提交进自己的权威 Git 历史 | 修改其他两个领域的事实；把确认当作发布批准 |

术语警告：**PC = Product Cognition（产品认知）**；项目认知是 **ProjC**。二者不得合并或混称。

## 4. CUT 更新全链路

```
 阶段 A            阶段 B              阶段 C               阶段 D                    阶段 E
 ┌─────────┐   ┌─────────────┐   ┌──────────────┐   ┌──────────────────┐   ┌──────────────────┐
 │ 讨论产生  │   │ 用户逐条确认  │   │ 冻结 payload  │   │ 全量分发至三服务    │   │ 各服务独立消费      │
 │ 候选草稿  │──▶│ （编辑须复审） │──▶│ + SHA-256 摘要 │──▶│ 预留UUID→提交→ACK │──▶│ LLM改MD→diff核对  │
 │(Goal-chat)│   │             │   │ （不可变起点）  │   │  状态: submitted  │   │ →一个CUT一个commit │
 └─────────┘   └─────────────┘   └──────────────┘   └──────────────────┘   └────────┬─────────┘
                                                                                     ▼
                                                              ┌──────────────────────────────────┐
                                                              │ 终态回调（逐服务独立，互不相同也有效）：│
                                                              │  accepted（含Git SHA+定位证据）      │
                                                              │  discarded（正常决策，无需commit）    │
                                                              │  failed（仅在无法完成时，终态不重开）   │
                                                              └──────────────────────────────────┘
```

### 阶段 A：草稿

AI-PM 可从用户/LLM 对话、Task 执行/验收、人工干预、工程发现、重要技术或环境变更等来源创建草稿 CUT。讨论期间候选保持草稿态；一次对话可产生多条 CUT，也可能一轮讨论毫无确认结果，草稿和上下文保留供后续继续。CUT 与 Requirement 是松散的多对多关联，表达相关性而已——确认 Requirement 不等于确认关联 CUT。

Goal-chat 场景下，用户选定的认知变更候选材料经由 Candidate Intake 交接协议（Draft 0.2.7）进入 AI-PM；候选包与 CUT 不要求一一对应（一个候选包可拆出多条 CUT，多份材料也可合并进一条）。候选材料受理成功不代表 CUT 已创建，更不代表 CUT 已确认。

### 阶段 B：逐条确认与冻结

1. 讨论收尾时，LLM 与用户一起审阅相关 CUT。
2. **每条 CUT 由用户单独确认**；用户对草稿的编辑必须经 LLM 复审，编辑不走免审通道。
3. 确认后 AI-PM 冻结 payload 并计算 SHA-256 内容摘要。**冻结即不可变起点**：此后不再修订、重开或版本演进；之后需要纠正或补充时**新建 CUT**（可用 `related_to` / `depends_on` / `supersedes` / `derived_from` 关联旧 CUT，但旧 CUT 仍不可变）。

确认前 CUT 不可分发。LLM 信心程度、重复陈述或任务完成声明都不产生确认。

### 阶段 C：全量分发

每条确认的 CUT **独立分发给全部三个服务**。AI-PM 和 LLM 不预先分类目标服务、不评估领域价值、不做全局去重或冲突解决——"这条只该给 KB"不是允许的动作。

对每个服务，分发由三步组成（行为已确认，线路细节 TBD）：

1. **预留**：AI-PM 请求服务预留请求身份；服务生成自己的 UUID 返回。三个服务对同一条 CUT 持有互不相同的请求身份。预留过期后必须重新获取新 UUID，服务拒绝向过期预留提交。
2. **提交**：AI-PM 用该 UUID 提交完整冻结 payload；服务校验预留有效性和 payload 摘要后**先持久化再 ACK**。
3. **ACK = submitted**：ACK 只表示服务已持久接管该请求，不表示决定吸收、处理完成或 Markdown/Git 已变化。

提交幂等：同 UUID + 同 payload → 返回既有状态，不重复处理；同 UUID + 不同 payload → 拒绝，绝不覆盖原请求；ACK 丢失 → 用同 UUID 同 payload 重交。

### 阶段 D：各服务独立消费

服务在自己的权威仓库中消化 CUT（三个服务各有一个独立 Git 仓库，独立工作树/历史/Remote/凭证，无跨服务 commit 或 push 协调）：

- **LLM 直接操作规范 Markdown 文件**（文件工具；不生成或执行脚本改语料库，也不运行 Git）。Workspace 是文件操作上下文和授权边界，不是 Git Worktree；V1 运行模型为每产品单顺序 Writer（Single-Product / Single-Directory / Single-Writer）。
- **Git diff 是权威**：Worker 把 LLM 报告的变更文件清单与实际 Git diff 核对，只暂存属于该 CUT 且在授权范围内的变更。
- **一个 CUT 最多产生一个知识 Commit**，commit message 含完整 CUT ID。Commit 失败时保留已修改文件，先查完整历史中有无精确 CUT ID：恰好一条 = commit 已存在只差收尾；零条 = 可重试；多条 = 完整性错误。
- 多文件 CUT 不是原子文件系统事务：中途失败保留工作树状态供恢复，不静默回滚；全部变更校验通过且 CUT Commit 成功之前，Worker 不得报告 `accepted`。
- 每服务每分钟尝试一次 `git push`；push 失败保留本地 commit、**不改变已记录的 `accepted` 结果**，下周期重试。绝不 force-push 或 reset 本地历史；远端分叉时停止盲目重试并报告冲突。
- 处理进度、内部重试与恢复属于服务内部事务；AI-PM 不设 `processing` 状态，请求可以长期停留在 `submitted`。

服务消费中发现值得跟进的独立问题时，可请求 AI-PM 创建 Task（以 `source + source_request_id` 幂等去重），并在自己的 `todo.md` 里跟踪——该文件只是本地工作清单，Task 身份与生命周期权威始终在 AI-PM。建 Task 与 CUT 结果相互独立：接受/丢弃/失败都可以伴随建 Task。

### 阶段 E：终态与回调

每个服务独立选择一个终态，三结果互不相同也完全有效（例如 KB=discarded、PC=accepted、ProjC=submitted 并存；PC 的 commit 不因 KB 丢弃而回滚——**没有分布式事务、跨服务提交屏障或协同回滚**）：

| 终态 | 含义 | 证据要求 |
|---|---|---|
| `accepted` | 决定吸收且已完成权威认知更新 | Markdown 更新完成 + 已提交进该服务权威 Git 历史 + 记录 commit SHA 与定位信息 + 回调前持久化终态。仅本地写文件、未提交的工作树或未核验的 commit 都不算 |
| `discarded` | 完成评估后决定不吸收 | 无需 Git commit；这是**正常的成功决策**，不是分发失败 |
| `failed` | 确定无法继续完成该请求 | 仅终局性失败使用。临时 Git/网络/依赖错误、进程重启一律服务内部重试恢复，不得过早报 `failed`；终态不重开，后续工作走新 Task / 新 CUT |

终态持久化后服务回调 AI-PM（原 UUID + 终态 + 证据）。先持久化再回调；回调丢失则用同 UUID 同结果重发；AI-PM 幂等接收并 ACK；服务收到 ACK 才停。未知 UUID 或与已记录结果冲突的回调被拒收并暴露诊断。

AI-PM 可以把三个结果并列展示给用户，但那只是展示，不构成新的全局业务状态——禁止引入 `partially_accepted`、`needs_clarification` 等全局汇总态。

## 5. 三个服务各自的消费视角

### 5.1 KB（知识库）

- V1 中唯一知识对象是 **Document**（无独立 Source / Evidence / Revision 对象）；Memory/工作上下文属于 AI-PM。
- LLM 自主创建、更新、拆分、合并、重组、删除 Documents，或**丢弃 CUT**；遇到未解决问题可独立请求 AI-PM 建 Task。
- Tags 完全由 LLM 管理；来源溯源直接写在 Document Markdown 里。
- 约 15 KB 是软性拆分评审阈值，拆分采用层级结构（文件升级为同名目录 + `index.md` 入口 + 聚焦子文档）。
- 检索走 `INDEX.md` / 每文档元数据导航 → 读 Markdown 正文作证据 → LLM 综合回答并给可追溯引用。
- **报告 `accepted` 前**，已接受的 CUT 变更与对应导航索引必须一起提交。

### 5.2 PC（产品认知）

- PC 决定 CUT 是否以及如何进入产品认知（产品含义、能力、功能、业务规则、产品决策）。
- CUT 确认**不**授予任何人冒充人类或绕过 PC 受保护治理关口的权力：当操作属于正式产品决策或发布时，PC 继续执行自己的领域专属人类决策要求。确认 CUT ≠ 领域发布批准。
- PC 服务设计本体仍是候选稿（DRAFT），消费细节以其后续批准版本为准。

### 5.3 ProjC（项目认知）

- ProjC 独立决定候选内容是否属于项目认知（仓库、技术栈、模块、技术关系）并是否吸收；结果与 KB、PC 相互独立。
- ProjC 可单独请求 AI-PM 创建后续 Task；消费与后续建 Task 相互独立。
- **权威迁移缺口（如实标注）**：遗留实现证据中 `projc.document_revision.content` 存于 PostgreSQL；CUT V1 的 `accepted` 契约以 Markdown + Git 为规范权威。必须先完成 Git 写入、commit 证据、协调与恢复设计并执行迁移，才能声称 `accepted` 契约已实现——这是目标契约，不是迁移已发生的声明。

## 6. 使用红线（禁止清单）

1. LLM 不得代用户确认 CUT；用户未确认的 CUT 不得分发。
2. 确认后的 CUT 不可变；纠正/补充一律新建 CUT，绝不改旧 CUT。
3. AI-PM 与 LLM 不得预分类、过滤或挑选目标服务；`discarded` 是正常结果，不是分发失败的借口。
4. 确认 CUT 不等同于任何领域的发布批准；受保护治理关口仍由所有者服务执行。
5. 不引入第四认知权威、全局去重/冲突解决器、跨服务验收投票、全局提交或回滚。
6. 不引入 `partially_accepted` / `needs_clarification` 或任何全局 CUT 结果态。
7. 服务不得修改其他领域的事实；PC/ProjC/KB 三个权威不因共享一条 CUT 而合并。
8. 服务不得在持久化前 ACK；不得在变更提交进权威 Git 历史前报 `accepted`。
9. 临时性失败不得报 `failed`；终态 work item 不重开。
10. 凭证与 Git Remote URL 不得写入认知 Markdown 或 CUT 内容。

## 7. 常见问题

**Q：一个服务丢弃了，另两个怎么办？** 互不影响。三服务独立事务，结果可以各不相同；AI-PM 只做逐服务跟踪与展示。

**Q：发现已确认的 CUT 内容有错？** 该 CUT 不改。新建一条 CUT（可标 `supersedes` 等关系）说明纠正；各服务对新 CUT 重新独立决策。

**Q：`submitted` 很久没动，AI-PM 能改成 `failed` 吗？** 不能。慢不是失败；ACK 丢失用同 UUID 重交，回调丢失靠服务重发。只有服务自己判定无法完成并持久化报告后才终态 `failed`。

**Q：服务处理中发现一个无关但值得研究的问题？** 照常给出 CUT 终态，同时独立请求 AI-PM 建 Task（幂等），记入自己的 `todo.md`。建 Task 不改变 CUT 结果，也不是拒绝 CUT 的表达方式。

**Q：push 失败会让 `accepted` 作废吗？** 不会。本地 commit 保留，`accepted` 结果不变，下一分钟周期重试 push；绝不 force-push，远端分叉即停并报告。

## 8. 依据与来源

| 来源 | 版本/提交 | 用途 |
|---|---|---|
| `protocol/CUT-PROTOCOL-BASELINE-V1.md` | dev-ai-om main `3c4a0263` | 全链路行为：确认/冻结/分发/UUID/ACK/幂等/终态/回调/Task/恢复/非目标/TBD 清单 |
| `docs/认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md` | 同上 | §5 CUT 集成、§14 KB V1 决策、§16 三仓库 Git 拓扑、§16.1 RoomKit 边界、Worker/diff 校验/单 commit 规则 |
| `protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md` | 同上（Draft 0.2.7） | 阶段 A 候选材料交接的现状边界 |
| `docs/认知/PROJC-数据-模型-与-治理-基线-V1.md` | 同上 | §CUT 消费与 PostgreSQL→Git 权威迁移缺口 |
| `docs/认知/PC-V1-服务-设计-候选-2026-12-17.md` | 同上（DRAFT） | PC 消费现状框定 |
| `Idevance/congition` README | main `3cb4b9b` | 实现现状（服务本体未开始实现；仅 cognition-fs） |

本文仅重组上述来源的已确认行为；未引入任何新决策。变更本文前必须先核对来源基线是否已更新。
