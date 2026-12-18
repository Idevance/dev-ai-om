# RoomKit 认知服务集成契约——候选稿 V0.1

- 设计 ID：ROOMKIT-COGNITION-INTEGRATION-CONTRACT-CANDIDATE-V0.1
- 状态：草稿/设计候选稿——需要独立评审和 Owner 决策
- 父级 Task：DEV-TASK-068
- 编制日期：2026-12-17
- 具有约束力的架构：IV-COG-REWRITE-001
- 协调决策：IV-COG-REWRITE-002
- CUT 协议：IVP-AI-PM-COGNITION-CUT-001 v1.0（Proposed；线路级细节 TBD）
- 实现目标：Idevance/congition
- 源码基线：congition/main@ade66d5584856921bcddedcc451f46615bea211a
- 仅供遗留对比：ai-pm/master@991dec5d7e061f9b6b3e0c14d07c24738582cd1c

> 本文提出一个领域中立的集成接缝。不批准服务 API、线路协议、数据库、运行时拓扑或实现。所有接口草图都只是概念性、非规范性内容，直到经过独立评审并获得明确接受。

## 1. 执行摘要

RoomKit 文件系统层是一个有界文件操作组件，不是认知服务运行时。集成应在 cognition-fs 之上放置轻量、由服务所有的适配器和 Worker，并使用服务本地 Writer 调度和独立的服务本地 Git 适配器。

建议的职责分离：

1. cognition-fs 在一个可信 Workspace 内拥有安全操作，并返回不可变变更证据。
2. 每个认知服务拥有认证/授权、CUT 接入、Workspace 推导、Writer 调度、自身领域决策、持久运行恢复和 Git 历史。
3. AI-PM 拥有 CUT 创建/确认/分发跟踪和 Task 生命周期；它不决定哪个服务应吸收某个 CUT。
4. 仓库范围的 Git Coordinator 仅在一个服务仓库内串行化 staging、Commit 和 Push，不是全局协调器。
5. KB、PC 和 ProjC 只共享基础设施接口，不共享领域状态机或确认权。

根据当前证据，不需要新增文件系统 API。第一层集成应消费现有公开 cognition-fs API，而不是扩展它。

## 2. 已验证的实现基线

在 congition main HEAD `ade66d5584856921bcddedcc451f46615bea211a` 上：

- cognition-fs crate 固定使用经过审计的上游 commit `ad391b9e3bc5e54d919dd893a35ffa53def73f82` 中的 RoomKit Tools core 和 fs。
- 公开类型包括 Workspace、TrustedRoot、WorkspaceKind、ProjectId、ReadPermit、MutationPermit、Revision、Relpath、FsError 和 MutationAuditEvent。
- 公开工具接口包括 read、list、glob、grep、write、edit、diff、move_file 和 delete。
- Workspace 绑定一个可信根目录，并在该 Workspace 内串行化变更。Read permits 可以共享；Mutation permits 是独占的，并绑定到签发它们的 Workspace 实例。外部 permit 在产生副作用前失败。
- 路径是 Workspace 相对路径，并经过校验；文件系统层不会向 LLM 输入暴露任意根目录选择。
- 变更操作返回不可变 MutationAuditEvent 值。事件携带操作、服务标签、Workspace ID、附加时的 CUT ID、附加时的 Writer/run ID、规范化路径、move 时的关联路径、时间戳、前 revision 和后 revision/删除结果。
- 审计事件返回给可信调用方；crate 本身没有 Worker、持久审计存储、Git Coordinator、数据库或 CUT 生命周期。
- Workspace 审计上下文由可信服务代码提供。每个 Workspace 一个 Writer 的不变量很重要：同一 Workspace 上多个 Writer 并发切换上下文可能导致操作归因错误，必须禁止引入此行为。

相关源码证据：
- crates/cognition-fs/Cargo.toml
- crates/cognition-fs/src/lib.rs
- crates/cognition-fs/src/workspace.rs
- crates/cognition-fs/src/audit.rs

Task 05 已合并到 main。任何实现 Task 开始前，都必须再次刷新精确源码基线。

## 3. 固定拓扑与职责边界

### 3.1 三个独立内容仓库

KB、PC 和 ProjC 各自拥有独立的认知内容 Git 仓库、工作树、Git 历史、Remote、凭证、Commit 操作和 Push 计划。

ProjC 使用一个包含所有 Project 目录的仓库，不会为每个 Project 创建一个 Git 仓库或 Git 分支。

共享 Rust monorepo 和共享文件系统 crate 不会合并三个内容仓库或认知权威。

### 3.2 Workspace 与 Writer 拓扑

| 服务 | Workspace 拓扑 | Writer 拓扑 | Git 串行化 |
|---|---|---|---|
| KB | 一个以 KB 仓库为根目录、稳定且由服务所有的 Workspace | 一个服务本地 FIFO 队列；最多一个活动 Writer | 一个 KB 仓库锁 |
| PC | 一个以 PC 仓库为根目录、稳定且由服务所有的 Workspace | 一个服务本地 FIFO 队列；最多一个活动 Writer | 一个 PC 仓库锁 |
| ProjC | 单一 ProjC 仓库中每个 Project 目录一个稳定 Workspace | 一个逻辑 FIFO 队列；每个 Project 最多一个活动 Writer；不同 Projects 可并发变更 | 一个仓库级 ProjC Git 锁 |

Workspace 是文件操作和授权上下文，不是 Git Worktree。

对于 ProjC，Project 级 Writer 隔离与仓库级 Git 串行化属于不同范围。Project A 和 Project B 可以并发修改自己的目录，但 staging/Commit/Push 必须在单一 ProjC 仓库范围内串行执行。

### 3.3 组件职责矩阵

| 组件 | 拥有 | 不得拥有 |
|---|---|---|
| cognition-fs | 安全有界文件操作、路径/revision 检查、每个 Workspace 的变更串行化、不可变变更证据 | 认证、CUT 决策、队列、Git、持久化、审批、发布 |
| 服务适配器 | 校验可信执行上下文、推导服务/Project Workspace、附加可信 CUT/Writer 审计上下文、暴露有界服务工具 | 调用方任意选择根目录、跨服务路由、领域决策 |
| 服务 Worker | 消费本服务的一个 CUT 请求，调用领域决策逻辑，协调文件变更和恢复 | 其他服务的领域事实、AI-PM Task 生命周期、全局认知决策 |
| 服务 Writer 队列 | 强制服务专属 FIFO 和单活动 Writer 约束 | 其他服务的 Git 仓库级串行化 |
| 服务 Git 适配器 | 验证实际 diff、暂存精确 CUT 变更、Commit、记录 commit 证据、定时 Push | 文件路径安全、面向 LLM 的文件工具、其他服务仓库 |
| 运行恢复台账 | 持久请求/操作状态和协调元数据 | 规范认知内容或竞争性的领域权威 |
| AI-PM | CUT 身份/内容/确认、分发和每服务请求跟踪、Task 生命周期 | 领域相关性分类、认知 Markdown 编辑、服务接受决策 |

## 4. 可信执行上下文与 Workspace 推导

### 4.1 信任规则

Workspace 根目录必须由可信服务代码根据经过认证的服务和领域上下文推导。LLM 可以获得有界工具句柄，但不能提交根路径、选择其他服务或切换 Project 范围。

拟议的逻辑上下文包含：
- 服务身份：KB、PC 或 ProjC；
- 经过认证的主体/服务身份和授权决策引用；
- 领域范围：KB/PC 的服务范围，ProjC 的明确 Project ID；
- CUT ID 和服务生成的请求 ID；
- Writer/run 身份；
- correlation/trace 身份。

精确身份提供方、token claims、传输和认证机制仍是开放事项，本文不定义。

### 4.2 Workspace 解析

服务适配器执行以下顺序：

1. 使用服务批准的信任机制认证调用方。
2. 对请求的服务操作和精确领域范围授权。
3. 根据服务端配置和可信领域标识符推导 Workspace key。
4. 从服务所有的注册表中解析或打开现有 Workspace。
5. 分发 LLM 工作前绑定 CUT 和 Writer 上下文。
6. 仅将绑定上下文的工具接口传递给 LLM。

KB 和 PC 各解析一个服务所有的 Workspace。ProjC 要求提供明确且已授权的 Project ID，并且只解析该 Project 的固定目录。不允许隐式选择第一个 Project、扇出或跨 Project 路径。

缺失或未授权的范围必须 fail-closed。服务不得根据调用方提供的任意路径创建 Workspace。

### 4.3 Workspace 注册表生命周期

注册表可以缓存 Workspace 句柄，但不得成为替代授权来源。每次请求/分发都要重新评估授权；缓存句柄不会保留过期授权。Writer 停止后，ProjC Project 目录仍然持久存在。注册表可以为已授权 Project 惰性打开 Workspace，并释放空闲运行资源，但不得删除目录。

## 5. 候选适配器接口

适配器只应暴露现有有界操作：

| 操作 | 适配器职责 |
|---|---|
| read | 每次一个文件；结果有界 |
| list | 有界、分页的目录条目 |
| glob | 有界、分页的匹配 |
| grep | 有界、分页的搜索 |
| write | 创建或使用 expected revision 有意替换整个文件 |
| edit | 使用 expected revision 进行局部精确文本编辑 |
| diff | 仅预览；不变更 |
| move | 明确提供源 revision；目标必须不存在 |
| delete | 明确目标、有效 revision 和已授权 Workspace |

不得暴露 shell/进程执行、Git、patch、copy 或 trash。不得削弱当前 revision 检查、路径检查、文件大小上限、禁止跟随链接行为、原子写入行为或 permit 所有权检查。

服务适配器不应重复实现文件系统校验。它应将可信服务上下文转换为现有 cognition-fs 类型，并将类型化 FsError 转换为服务所有的错误，同时保留安全语义差异。

## 6. 变更证据与持久审计

### 6.1 现有证据

MutationAuditEvent 已携带：
- 操作；
- 服务标签和 Workspace ID；
- 可信上下文附加时的 CUT ID 和 Writer/run ID；
- 规范化路径及可选的关联源路径；
- 时间戳；
- 前 revision；
- 修订后的后 revision 或明确的 deleted 结果。

这是有用的事件接缝，但不是持久台账；当前事件本身也不能证明 Git Commit 精确包含预期的 CUT 变更。

### 6.2 拟议的 Worker 侧清单

对于一个服务请求，Worker 应根据成功操作返回的事件组装不可变 Mutation Manifest。该清单是运行关联记录，不是规范认知内容。

候选字段：
- 服务请求 ID 和 CUT ID；
- 服务和 Workspace 身份；
- 适用时的 Project ID；
- Writer/run 身份；
- 有序变更事件引用或序列化事件值；
- 唯一规范化的变更路径集合；
- 操作类型和 move 源/目标映射；
- 前 revision 和后 revision/删除结果；
- 操作完成/失败状态；
- 后续 Git diff 结果、commit SHA 和 commit 时间戳。

不要假设可以从不透明 Revision token 派生内容哈希。如果需要加密内容摘要，Git 适配器必须从实际字节或 Git blobs 计算。

### 6.3 必需协调

报告 accepted 之前：

1. 从已完成清单冻结请求预期的变更路径集合。
2. 在服务仓库 Git 锁下，检查相对于已接受基线的实际工作树/index diff。
3. 证明归属于该 CUT 的暂存变更位于清单允许路径集合内，且没有将无关暂存变更一起提交。
4. 根据实际 Git status 和 diff 验证 move/delete/create/modify 结果。
5. 将完整 CUT 变更作为一个完整的服务本地 Commit 提交，消息/trailer 中包含完整 CUT ID。
6. 在持久运行状态中记录 commit SHA 和变更路径。
7. 只有在最终结果持久化后，服务才能发送终态回调。

Git diff 是仓库实际变更内容的权威。Mutation Manifest 是预期操作证据。二者不匹配意味着失败，需要诊断/恢复，而不是静默扩大清单范围。

### 6.4 开放的持久性决策

文件变更后、事件/清单持久化前可能发生崩溃。设计必须比较：
- 规范内容树之外的服务本地只追加操作 journal；
- 可重建的运行数据库/台账；
- 仓库本地恢复记录，并严格排除在认知内容和 Git staging 之外。

V0.1 不选择任何方案。选择必须保留 KB 无需 PostgreSQL 也能运行的能力，并且不能使运行元数据成为第二内容权威。恢复设计还必须防止未提交恢复记录被误认为规范知识。

## 7. Writer 队列与并发

### 7.1 服务队列契约

每个服务接收一个已持久提交的请求，并按自身队列策略调度。本文不选择队列实现技术。

- KB：一个 FIFO 队列，KB 仓库最多一个活动 Writer。
- PC：一个 FIFO 队列，PC 仓库最多一个活动 Writer。
- ProjC：一个逻辑 FIFO 队列，按 Project 保序，每个 Project 最多一个活动 Writer。独立 Projects 可以并发执行文件变更。

服务不得在 KB、PC 和 ProjC 之间共享全局队列或 Writer。

### 7.2 Workspace 变更串行化

cognition-fs Workspace 变更锁仍是该 Workspace 内操作的最终进程内串行化边界。队列策略不能替代锁；锁也不能替代持久队列所有权或重启恢复。

当前审计上下文 API 假定每个 Workspace 只有一个活动 Writer。不得允许两个独立 CUT Writers 在同一 Workspace 上并发设置/清除审计上下文。V1 中服务必须强制每个 Workspace 一个 Writer 的不变量。

### 7.3 ProjC 跨 Project 行为

ProjC 可以并发执行 Project A 和 Project B 的文件变更，因为它们具有不同的 Workspace/根目录及每个 Workspace 独立的锁。Git 操作仍在单一 ProjC 仓库边界内串行。不得引入每个 Project 一个 Git Worktree 或 Git 分支。

## 8. Git 适配器与 Push 行为

Git 位于 cognition-fs 之外，LLM 不可使用。

每个服务拥有自己的 Git 适配器和仓库锁。该锁仅保护本仓库的 staging、Commit 和 Push。不引入全局 Git Coordinator 或跨服务 Commit/Push 事务。

Git 适配器必须：
- 从可信服务配置识别服务仓库，绝不接受 LLM 输入；
- 仅暂存当前 CUT 已验证的路径；
- 拒绝或安全隔离不属于该 CUT 的预先暂存/未跟踪变更；
- 将实际 Git diff 与 Mutation Manifest 比较；
- 为已接受变更创建一个完整 Commit，包含完整 CUT ID；
- Push 失败后保留本地变更和历史；
- 绝不 force-push、reset 或丢弃无关工作；
- 按服务配置计划尝试 Push（架构基线：每分钟一次）；
- 远端分叉时停止盲目重试，并暴露可诊断状态。

对于 ProjC，由于所有 Project 共用一个 Git 仓库，仓库锁由所有 Project Writers 共享。Project Writer 的目录边界不会缩小 Git index/Commit 的串行化范围。

## 9. CUT 生命周期映射

服务本地生命周期必须与 CUT Protocol V1 一致，不得创建全局认知生命周期。

| CUT/服务条件 | 服务行为 |
|---|---|
| 创建 Reservation | 服务生成自己的请求 UUID；reservation 过期策略由服务拥有 |
| 接受 Submission | 校验不可变载荷/摘要，持久化请求，然后 ACK |
| 相同请求 ID 和相同载荷 | 返回现有状态；不创建重复处理 |
| 相同请求 ID 和不同载荷 | 拒绝幂等性冲突 |
| Processing | 服务内部状态；AI-PM 可以继续观察为 submitted |
| 领域决定没有有用变更 | 返回 discarded，作为正常终态 |
| 领域更新和 Git Commit 成功 | 持久化最终证据，然后返回 accepted |
| 不可恢复的服务故障 | 返回 failed，并给出可诊断原因 |
| 网络超时/ACK 或回调丢失 | 使用相同服务请求身份重试/协调；仅超时不构成领域失败 |

三个服务独立评估每个已确认 CUT。不引入全局去重、部分接受状态、跨服务投票、全局 commit 或回滚。

领域专属决策保持独立：
- KB 的 LLM 自主整理或丢弃 Documents；CUT 确认后不增加第二个通用人工确认关口。
- PC 的受保护审批/发布仍仅限人类。CUT 不等于自动发布批准。
- ProjC 保留 Project 范围技术事实，并拥有 ProjC 所有关系（包括 implements 断言）的独立权威。

## 10. 错误与恢复模型

服务适配器至少应保留以下类型化失败类别：
- 认证/授权拒绝；
- Workspace 范围无效或不可用；
- 路径无效或文件系统对象不受支持；
- revision 过期/缺失；
- foreign permit / 串行化误用；
- 有界输入/大小/分页违规；
- 变更操作失败；
- Mutation Manifest 不匹配；
- Git staging/Commit 失败；
- Commit 结果有歧义；
- 持久台账/journal 不可用；
- Push 失败或远端分叉。

传输超时不得被解释为 CUT 终态失败。Commit 结果有歧义时，必须通过搜索 Git 历史中的精确 CUT ID，并验证清单/路径/内容证据来协调，然后才能重试。不能仅因客户端没有收到首次 Commit 响应，就创建第二个逻辑 Commit。

恢复必须保留未提交的规范 Markdown 变更。不得 reset 工作树或丢弃无关变更。精确 journal/台账权威、保留策略和协调状态机仍是开放事项。

## 11. 契约替代方案

### 选项 A — 直接在 cognition-fs 上构建服务专属包装器

每个服务拥有小型适配器和 Worker，三个服务都消费相同 cognition-fs 公开 API 和共享中立类型草图。

优点：
- 共享抽象最少；
- 保留服务自治；
- 易于按服务测试；
- 不存在共享领域生命周期。

风险：
- 少量适配器逻辑重复；
- 跨服务一致性依赖一致性测试。

### 选项 B — 共享 cognition-runtime crate

引入可复用 crate，包含可信上下文、Workspace 注册表、队列抽象、Mutation Manifest 和 Git 适配器接口。

优点：
- 减少重复基础设施代码；
- 集中公共契约。

风险：
- 共享基础设施变成隐藏第四权威的风险较高；
- 尽管领域语义不同，却鼓励通用 Worker 生命周期和队列策略；
- ProjC 按 Project 并发和仓库级 Git 锁可能被模糊；
- 在服务设计尚未成熟前增加耦合。

### 建议

第一阶段集成优先选择选项 A。只有在契约被接受后，才共享小型领域中立值类型和一致性测试。V1 不创建通用 cognition-runtime crate 或通用 cognition Worker。如果重复代码变得显著，未来可通过单独设计决策提取范围狭窄的 crate。

## 12. 开放决策与未解决协议绑定

以下事项仍明确未解决：
1. AI-PM → 每个认知服务的可信服务身份来源和认证机制。
2. CUT V1 精确的 reservation、submission、status 和 callback 传输绑定。
3. 规范载荷字节序列化和摘要表示。
4. 持久运行台账/journal 技术及崩溃一致性边界。
5. 精确 Mutation Manifest 序列化，以及操作 ID 应由 cognition-fs 还是 Worker 生成。
6. 共享一个 worktree/index 的并发 ProjC Project Writers 的 Git staging 策略。
7. 服务本地 Push 计划由每个服务进程实现，还是由外部调度器实现。
8. 错误码命名空间及其到传输响应的映射。
9. Workspace 注册表缓存失效和空闲句柄生命周期。
10. 精确审计保留和隐私策略。

本候选稿不会静默决定这些事项。任何协议级事项都必须依照协议编写规范，在跨仓库实现前写入规范协议注册表。

## 13. 必需的独立评审重点

评审者应质疑：
- 适配器是否能在不信任 LLM/调用方路径的情况下推导 Workspace 根目录；
- 并发 CUT 下审计上下文是否可能错误归因；
- Manifest 证据是否足以协调实际 Git diff；
- 文件变更后、持久事件记录前发生崩溃时能否恢复；
- ProjC 并发 Project 变更能否在不发生跨 CUT 污染的情况下暂存/Commit；
- KB 是否可以不依赖 PostgreSQL 运行；
- Git Commit/Push 锁是否为仓库本地并且服务隔离；
- 共享抽象是否意外转移领域权威或创建全局生命周期；
- 提案是否不当地假设应沿用遗留 ai-pm Worker/Queue/Git 设计。

## 14. 源码证据与来源信息

查阅的中央设计来源：
- IV-COG-REWRITE-001，blob 8667edc6b681e5f0ddc73bb0b9fd8b973f03251e。
- IV-COG-REWRITE-002，blob 35db4058bc81e487ad68c423fac8dbb10705bc29。
- CUT Protocol V1，blob 8ad09c7ef54455652bf5aab6e584f4e1d362e4e4。
- KB V1 服务设计基线，blob 1437323ab3e65de83f909e5884354bdd852da9f0。
- PC V1 服务设计候选稿，blob b410a56df6d757593c3da24461b26c9cdcab0c91（DRAFT）。
- ProjC 数据模型与治理基线 V1，blob fe8e33f05f3ddbe544545d7e3c5c1265fab43bac。
- 认知加载索引：KB blob c76324058b58e1adb2fda21b9ebe487b79e4dc9b；PC blob 9fd965619e9c0a8fb46a932c270a9876622acccf；ProjC blob 7443eeccb4acfce8663c327e9cfd34180245733。

实现源码证据：
- congition main HEAD ade66d5584856921bcddedcc451f46615bea211a。
- cognition-fs Cargo manifest blob bfd4b9db41fefd5c0a854f2bbf9a6c3d468bfb1d。
- cognition-fs 公开接口 blob 3a34d708c68cd6944c51c968575080590e4e2147。
- Workspace 实现 blob 895d74ffced66d73d9935c5c6a36c25170f7e375。
- Mutation audit 实现 blob a471bc7107ea5c48ccd3e4127edf5193d55e90a。
- congition README blob bacf054f1ebd611d4caf968aab8274a18d832843，AGENTS blob cecfaf9868a0f58012589dfaf5d7beb0d233ded4。

遗留证据：
- ai-pm master HEAD 991dec5d7e061f9b6b3e0c14d07c24738582cd1c。遗留 Worker/Queue/Git 代码仅作为历史证据，不是目标架构或移植指令。

## 15. 状态

草稿/设计候选稿 V0.1。本候选稿尚未通过独立评审，其存在本身也不表示 §12 中的任何 Owner 决策已获批准。它不授权实现、数据库选型、API 设计冻结或协议状态升级。
