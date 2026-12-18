# KB V1 服务设计基线

- 基线：KB V1
- 状态：**Owner 已确认设计方向；实现契约仍待确定**
- 日期：2026-12-16
- 中央权威：[KB / PC / ProjC 独立重构架构基线 V1](./KB-PC-PROJC-独立-重构-架构-基线-V1.md)
- 跨服务接入：[CUT 协议基线 V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)

## 1. 目的与权威性

KB 是由 LLM 管理、用于维护可复用知识的自治服务。它不是通用对象注册表、工作记忆服务、Task 管理器，也不是产品认知（PC）或项目认知（ProjC）的权威方。

KB 拥有其可复用知识 Document 及其 Markdown/Git 历史。PC 拥有产品事实；ProjC 拥有项目/仓库技术事实；AI-PM 拥有对话/Task 工作上下文和 Task 生命周期。

## 2. 最小知识模型

V1 中 KB 唯一的知识对象是 **Document**。

V1 明确不引入：
- 独立的 Source 对象或 Source 生命周期；
- 独立的 Evidence 对象或 Evidence 生命周期；
- Memory 对象（Memory 属于 AI-PM）；
- 独立的 Document Revision 领域对象或并行修订状态机；
- 强制要求 PostgreSQL 数据库或由数据库拥有的内容模型。

Document 是单一 KB Git 仓库中的 Markdown 文件。Git commit 历史是权威内容历史。需要精确历史引用时，可以使用 commit SHA 标识历史状态；它不是独立的 KB 领域对象。

### 2.1 Document 元数据

每个 Document 都有由 KB LLM 维护的 Markdown Front Matter。初始元数据词汇如下：

| 字段 | 用途 |
|---|---|
| `id` | 稳定的 Document 身份 |
| `title` | 面向人类的标题 |
| `tags` | 由 LLM 管理的发现标签 |
| `summary` | 用于导航和候选筛选的简短说明 |
| `keywords` | 对检索有帮助的补充词项 |

精确序列化和校验规则可在服务契约设计期间细化。元数据用于导航/检索辅助，不能替代正文，也不是独立权威。

### 2.2 Tags

- Tags 完全由 KB LLM 管理。
- LLM 可以创建、重命名、合并、移除和分配 Tags，无需逐个获得用户批准。
- V1 不要求强制分类体系、固定分类树或父子标签层级。
- Tags 仅用于发现，不赋予权威性或审批状态。

### 2.3 Sources 与证据

来源溯源信息直接记录在 Document Markdown 中。V1 不将 Source 或 Evidence 建模为独立领域对象。

一个 Document 可以记录多个来源/证据引用，同一个外部来源/证据标识符也可以被多个 Document 引用。无需创建独立的 Source/Evidence 生命周期，即可实现所需的多对多可追溯性。

记录应标识来源；在有用时，还应提供精确定位信息，例如 CUT ID、仓库/路径、URL、commit SHA、章节、行范围或引用摘录。应保留足够上下文，以理解哪些内容支持该 Document 的声明。不能仅凭存在某个引用，就认定其内容确实支持某项声明。

## 3. 规范存储与仓库拓扑

- KB 使用**自己的独立 Git 仓库**。PC 和 ProjC 也各自使用独立 Git 仓库；KB 不与其他服务共享仓库、工作树、Git index、Commit 队列或 Remote。
- KB 仓库仅包含 KB 所有的规范 Markdown 内容，以及服务本地仓库指令/配置。
- Git commits 是 KB 内容历史的唯一权威。不允许双主内容写入。
- 即使没有 PostgreSQL，KB 也必须能够读取并操作其知识语料库。
- V1 不要求 PostgreSQL、向量数据库、embeddings 或独立全文搜索服务。

KB 仓库采用以下最小布局：

```text
kb/
├── documents/
│   ├── <document-id>.md
│   └── <topic>/
│       ├── index.md
│       └── <topic-detail>.md
├── INDEX.md
├── README.md
└── AGENTS.md
```

该布局仅供说明，不要求顶层目录必须按领域划分；LLM 可以依据知识结构组织 Documents。

## 4. 导航与检索

仓库级 `INDEX.md` 是由 LLM 维护的轻量导航索引。它应暴露足够信息以定位候选 Documents，包括身份、标题、路径、摘要和 Tags（以及有用时的 Keywords）。

- `INDEX.md` 是派生导航信息，不是知识权威。
- 必须能够通过扫描 Markdown Documents 及其元数据重新生成。
- 如果索引缺失或过期，LLM 应以 Markdown 语料库为事实依据，并修复/重建索引。
- 索引条目本身不足以支持实质性答案；LLM 必须读取相关 Document 正文及周边上下文。
- 只有在观察到的规模或延迟确有需要时，才可在后续考虑 PostgreSQL 和其他搜索基础设施。它们始终是可选、可重建的加速器。

### 4.1 查询回答

对于 KB 查询，LLM 应：
1. 使用 `INDEX.md` 和 Document 元数据定位候选 Markdown 文件；
2. 读取相关 Document 正文，并沿着有用的内部/来源引用继续检索；
3. 检查上下文和支持证据，而不是仅依赖标题、Tags 或摘要；
4. 基于检索到的 Markdown 综合回答；
5. 提供可追溯的 Document 引用（必要时包含精确 Git commit/路径/章节）。

正常查询路径是直接访问 Markdown，而不是查询数据库。若语料库没有足够支持，LLM 可以明确回答证据不足，不得臆造缺失事实。

## 5. Document 大小治理与层级拆分

当 Markdown 文件达到约 **15 KB（15 KiB 阈值是规划约定，不是硬性限制）** 时，KB LLM 应评估是否需要拆分 Document。该阈值是评审信号，不是自动按行数拆分，也不是无条件的大小上限。

LLM 应考虑主题独立性、章节连贯性、能否独立引用/使用、维护边界和检索噪声。如果内容高度连贯，即使文件更大，也可以保持完整。

拆分独立文件时，LLM 首先创建一个以 Document/主题命名的目录，并将 Document 入口文件移动为 `index.md`。然后把内容分配到聚焦的子 Markdown 文件中。

拆分前：

```text
documents/architecture.md
```

首次拆分后：

```text
documents/architecture/
├── index.md
├── architecture-overview.md
├── retrieval-architecture.md
└── cognition-boundaries.md
```

如果某个子文件之后还需要拆分，则以相同方式提升为目录：

```text
documents/architecture/
├── index.md
├── architecture-overview.md
├── cognition-boundaries.md
└── retrieval-architecture/
    ├── index.md
    ├── retrieval-overview.md
    ├── bm25.md
    └── ranking.md
```

规则：
- 目录是组织容器，不是新的领域对象。
- 每个 `index.md` 都是该目录/主题的入口 Document。
- 索引说明范围并导航到子 Documents；详细知识应放在聚焦的文件中。
- 当一个逻辑 Document 通过目录提升而延续时，应保留稳定的 Document 身份；精确 ID/路径迁移机制在实现设计中定义。
- 拆分时保留所有有用内容、来源溯源和证据引用。
- 更新受影响的内部链接及仓库 `INDEX.md`。
- 结构性移动、子文件、链接和导航索引更新应作为一个完整 Git 变更一起提交。
- 拆分必须基于语义；绝不能仅为满足 15 KB 而机械切割内容。

## 6. 自治式 CUT 整理

每个经用户确认的 CUT 都会依据中央 CUT 协议分发给 KB。KB 独立决定哪些内容（如果有）应进入其语料库。

对于每个 CUT，KB 可以：
- 创建一个或多个 Documents；
- 更新一个或多个现有 Documents；
- 不修改内容并丢弃 CUT；
- 将内容整理与单独的 AI-PM Task 请求结合起来，以处理需要调查、澄清或用户决策的问题。

CUT 与 Document 之间不存在一对一映射。CUT 是接入工作请求，不是创建文件的命令。

KB LLM 自主负责：
- 评估可复用知识价值和领域相关性；
- 定位现有相关 Documents 并评估内容重叠；
- 选择创建/更新/丢弃；
- 组织并重写 Markdown；
- 管理 Tags 和元数据；
- 维护来源/证据记录；
- 执行适当的文档拆分、合并、更正或删除；
- 更新 `INDEX.md`；
- 将接受的知识变更提交到 Git。

用户确认 CUT 后，不再增加第二个通用人工确认关口。KB 的自治权不允许它改变 PC 或 ProjC 所有的事实。它可以解释或引用这些事实，同时保留其所有者权威和精确引用。

### 6.1 问题与 AI-PM Tasks

当 KB LLM 遇到信息缺失、未解决矛盾、无法验证的声明，或需要调查/用户判断的问题时，可以独立请求 AI-PM 创建 Task。

- Task 创建与 CUT 结果相互独立。
- KB 可以在同一次消费过程中更新一些 Documents，同时请求创建 Task。
- 如果问题值得后续处理，即使 KB 丢弃 CUT，也可以请求创建 Task。
- 已消费的 CUT 不会重新打开或修改。
- 后续用户讨论可能产生新的 CUT。
- Task 身份和生命周期仍由 AI-PM 负责。
- 遵循中央的 `source + source_request_id` 幂等性契约，并将 KB 服务本地的 `todo.md` 作为工作跟踪辅助，而不是 Task 权威。

### 6.2 终态结果与 Commit 顺序

每个服务针对 CUT 的结果仍为 `accepted`、`discarded` 和 `failed`。

- `accepted`：所有预期的权威 Markdown 变更及对应的 `INDEX.md` 更新均已提交到 KB Git；记录 commit SHA 和更新定位信息，持久化终态结果，然后回调 AI-PM。
- `discarded`：KB 已完成评估并决定不吸收 CUT；不要求内容 commit。
- `failed`：KB 在执行自身恢复流程后，判定无法完成请求。临时 Git/网络/依赖故障不能立即判为失败。

权威 Git commit 和持久化终态结果存在之前，LLM 不得报告 `accepted`。

## 7. 更新、删除与历史

KB LLM 可以自主创建、更新、重组、拆分、合并和删除 Documents，无需第二次用户批准。

删除 Document 会将其从当前语料库和导航索引中移除。正常删除通过 Git commit 完成；此前的 Git 历史仍可用于追溯和恢复。删除一个 Document 不得删除其他 Documents 仍在使用的来源材料或引用。

内容更正通过新的 Git 状态提交。不要创建独立的 Document Revision 对象，也不要重复建模 Git 的历史机制。

## 8. V1 明确的非目标

- 将 PostgreSQL 作为必需的查询或内容依赖。
- 向量数据库、embeddings 或强制 RAG 流水线。
- 独立的 Source 或 Evidence 领域对象。
- KB 所有的 Memory 或工作上下文生命周期。
- 独立的 Document Revision 对象或第二套修订状态机。
- 固定文档分类或层级 Tags 分类体系。
- CUT 确认后对 KB 整理强制进行人工评审/审批。
- 仅依据字节数进行机械拆分。
- CUT 与 Document 一对一约束。
- KB 拥有 PC、ProjC、Requirement 或 Task 的事实/生命周期。

## 9. 开放的设计/实现细节

以下事项尚未由本设计基线授权或明确规定：
- 精确的 Git 写入凭证、commit 身份和受保护分支/写入机制；
- 精确的元数据模式校验和稳定 ID 格式；
- 精确的来源/证据记录语法和定位符规范化；
- 仓库扫描、索引重新生成和完整性检查实现；
- 精确的大小计算约定（UTF-8 字节；15 KB 在最终确定前仍为近似值）；
- 将文件提升为目录时的链接重写及稳定身份/路径处理；
- LLM 执行、工具权限、资源限制和运行保障；
- 除中央 CUT 行为以外的服务 API 和传输细节。

不得从本设计基线推断实现授权。相关契约完成设计并获得明确授权之前，不得创建数据库模式、迁移、API 或生产代码。

## 10. 直接读写目录

KB V1 对查询和 CUT 处理都使用 KB 仓库的规范目录。不存在独立的 Read Worktree 或 Write Worktree。

- KB 查询直接从 KB 所有的目录读取 Markdown。
- KB Writer 直接在 KB 仓库的规范目录中编辑文件。PC 拥有自己的独立仓库和 Writer。
- CUT 处理期间，查询可能观察到尚未提交或部分更新的 Markdown。V1 有意接受这种尽力而为的行为。
- 不要求 Read Worktree 池、定期 Read 同步、临时写入后重命名机制、读锁、快照固定、目录轮换或查询 drain 协调。
- 每个 CUT 处理结束后，KB 服务检查实际 Git diff 是否与记录的变更文件列表一致，并在 KB 仓库中直接提交该 CUT。Git 仍是已提交历史和恢复机制；它不是独立的查询快照机制。

## 11. KB Writer 与仓库本地 Git 操作

- KB 有自己的 Writer 和 FIFO 队列。它不与 PC 或 ProjC 共享 Writer、队列、工作树、Git index、Remote 或 Git 锁。
- LLM 通过有界文件工具直接读取和编辑 Markdown。它不生成或执行 Python/shell 程序来修改文件，也不独立运行 Git 命令。
- CUT 文件操作完成后，KB 服务记录变更文件列表，并将其与实际 Git diff 核对。Git diff 是权威依据；仅有 LLM 提供的列表并不足够。
- KB 服务立即在自己的仓库中提交已完成的 CUT。一个 CUT 最多产生一个知识 commit，且 commit message 包含完整 CUT ID。
- Git staging、Commit 和 Push 仅在 KB 仓库内部串行执行，并使用轻量级仓库本地锁。不需要全局 Commit Coordinator、全局 Git 队列或跨服务 Git 锁。
- KB 通过运行时/部署配置设置并管理自己的 Git Remote URL、凭证和目标分支。不得将凭证或部署专属 Remote URL 存储在 Markdown 或 CUT 内容中。
- KB 每分钟定时执行一次 `git push`。Push 期间，LLM/Writer 可以继续读取和编辑文件；Commit 必须等到 Push 完成。一次成功 Push 可以同步多个本地 CUT commits。
- Push 失败不会回滚本地 commits，也不会改变任何 CUT 的 `accepted` 结果；在下一个一分钟周期重试。绝不 force-push 或 reset 本地历史。如果远端分支发生分叉，应停止盲目重试并报告冲突。
- 如果 Commit 失败，保留失败 CUT 的 Markdown 变更。不要自动回滚或删除。修复原因后，重试前必须检查完整 Git 历史中是否存在精确 CUT ID：匹配一条表示 Commit 已成功，仅剩运行收尾工作；零条允许重试保留的变更；多条则属于完整性错误，需要人工介入。同一 KB 目录中后续 CUT 必须排在失败 CUT 之后等待处理。

### 11.1 V1 RoomKit 文件系统实现与 KB 专属策略

跨服务文件系统契约定义在 [KB / PC / ProjC 独立重构架构基线](./KB-PC-PROJC-独立-重构-架构-基线-V1.md)的第 16.1 节。本节记录该契约在 KB 中的具体应用。

- KB 仅将 [RoomKit Tools](https://github.com/roomkit-live/roomkit-tools) 的 Rust 文件系统组件作为库/组件使用；不采用更广泛的 RoomKit Agent 框架。
- KB 仓库的规范工作目录是唯一 KB Workspace 根目录。KB 有一个服务所有的 Writer/FIFO 队列和一个 RoomKit Workspace 变更作用域。读取可以并发；变更在 KB Workspace 内串行执行。
- KB 查询和 CUT 处理使用同一个真实目录。查询可能观察到未提交或中间状态的变更；V1 不提供快照隔离或独立 Read/Write Worktree。
- LLM 仅获得中央契约定义的有界文件操作：`read`、`list`、`glob`、`grep`、`write`、`edit`、`diff`、受限的 `delete`，以及在文档重组需要时使用的 `move`。不暴露 `trash`、`patch`、`copy`、shell/进程执行和 Git 操作。
- KB 可以在明确选择目标后自主删除 Document。只有在提供当前目录 revision，且目标位于 KB Workspace 之下时，才允许递归删除 Document 目录。KB Workspace/仓库根目录不可删除。删除会改变当前语料库和导航索引，不改变 Git 历史；先前 commits 和 CUT 接入记录仍然可用。
- 对现有文件的每次变更都必须提供先前读取返回的精确 `expected_revision`。目录删除需要表示当前后代集合的 revision。revision 过期时必须 fail-closed；LLM 应重新读取并重新评估，不能强制覆盖或删除。
- 新文件使用 `write`；局部修改使用 `edit`；有意重写整个文档时可使用完整内容的 `write`。写入采用同目录临时文件暂存，然后原子 rename。工具层不创建 Git commits。
- KB 文件内容为 UTF-8 文本，Markdown 是主要格式。拒绝二进制和无效 UTF-8 文件；不自动转换编码。单文件硬限制为 1 MiB（1,048,576 UTF-8 字节）。原有约 15 KB 的语义拆分阈值仍是评审信号，不是硬上限。
- `read` 每次读取一个文件。`list`、`glob` 和 `grep` 有界且分页（默认：每页 200 个条目/路径和 100 个匹配项；grep 响应文本上限为 256 KiB）。截断/续页必须明确标示。
- KB 拒绝符号链接、硬链接、特殊文件系统对象和 Workspace 之外的路径。仅支持普通目录和常规文件。硬链接计数大于 1 的普通文件也会被拒绝。仍要求容器/OS 隔离，因为 RoomKit 路径检查不是安全沙箱。
- 每次成功变更都会生成由 Worker 所有的只追加运行审计事件，其中包含 CUT ID、Workspace/Writer 身份、操作、相对路径、时间、变更前 revision 和变更后 revision（或 deleted 标记）。V1 不逐条审计读取操作。审计是运行证据；Markdown/Git 仍是知识权威。
- KB Worker 核验仓库实际 Git diff 与 CUT 的操作/变更清单，将所有被接受的 Document 和 `INDEX.md` 变更一起提交；每个 CUT 最多一个 Commit，并在 Commit message 中包含完整 CUT ID。LLM 无权修改审计记录或执行 Git 操作。
- KB Worker 保留现有的 commit 失败恢复行为：保留工作树变更，重试前在完整 Git 历史中检查精确 CUT ID，并在恢复安全之前暂停受影响 KB Workspace 中的后续 CUT。

## 12. 变更历史

- 2026-12-16：整合 Owner 已确认讨论中的 KB V1 初始设计决策。
- 2026-12-16：Owner 取代双 Worktree 模型：V1 查询和 Writer 使用同一目录；不设置 Read Worktree，也不做定期同步。
- 2026-12-16：Owner 确认使用 RoomKit Tools Rust 文件系统组件实现 KB V1 文件操作，采用有界工具、共享变更作用域、经 revision 检查的编辑/覆盖，以及同目录临时文件后 rename 写入；Git 仍由 Worker 负责。
- 2026-12-16：Owner 确认三个独立 Git 仓库，由 KB 管理自己的 Remote 并每分钟 Push 一次；LLM 使用有界文件工具编辑 Markdown，KB 在每个 CUT 立即 Commit 前，将变更文件列表与 Git diff 核对。
- 2026-12-16：Owner 确认非破坏性 commit 恢复：保留当前 CUT 的 Markdown 变更，不自动回滚；重试前按精确 CUT ID 检查完整 Git 历史；只暂停失败目录中的后续工作。
- 2026-12-16：Owner 确认通过 KB 文件工具受限删除 Document，包括明确选择目标、经 revision 检查的递归目录删除、Workspace 根目录保护，以及保留 Git 历史。
- 2026-12-16：Owner 确认共享 RoomKit Workspace 是文件操作上下文，不是 Git Worktree；KB 对查询和写入均使用唯一规范仓库目录。
- 2026-12-16：Owner 确认禁止符号链接/硬链接，仅支持普通文件/目录对象，只允许 UTF-8 文本内容，单文件限制 1 MiB，并采用有界单文件读取/分页搜索行为。
- 2026-12-16：Owner 将剩余 RoomKit 文件系统实现默认值的确定工作委托给实施方；KB 的完整 V1 应用记录在第 11.1 节，跨服务契约记录在中央架构基线中。
