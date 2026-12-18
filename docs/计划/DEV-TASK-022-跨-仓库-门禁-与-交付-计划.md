# DEV-TASK-022 — 跨仓库门禁与交付计划

- 计划 ID： `PLAN-DEV-TASK-022-GATES-01`
- 关联任务： [DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- 关联设计： [Runner 证据 → AI-PM 认知集成设计 V1](RUNNER-EVIDENCE-AI-PM-COGNITION-INTEGRATION-DESIGN-V1.md)
- 状态： **规划基线——仅定义依赖顺序；不构成实施授权**
- 日期： 2026-12-07

## 1. 目的与当前结论

将第二轮独立评审发现转化为可执行、由各仓库负责的门禁序列。本计划明确每个仓库必须先建立哪些契约，后续仓库才能安全依赖。

当前结论仍为：

**仅有条件地接受继续设计；尚未冻结设计，也尚不具备实施条件。**

本计划是依赖关系与验收基线，不是启动源码变更的指令。每个实施批次、Runner 注册、凭据操作、主机执行、PR 创建、合并、部署或发布，都必须另行取得 Owner 的明确授权。

## 2. 依赖关系图

```text
SEM 身份生命周期 + 数据通道契约
                |
                v
SEM R3 独立评审与协议线协议冻结
                |
       +--------+--------+
       |                 |
       v                 v
Linux Runner 客户端   Windows Runner 客户端
       |                 |
       +--------+--------+
                |
                v
跨平台 SEM ↔ Runner 互操作
                |
                v
AI-PM 真实 Run 对账与 Delivery 闭环
                |
        +-------+--------+
        |                |
        v                v
证据传输   PC 可追溯性扩展
(仅在需要时扩展      (only if existing pins are
if required)          insufficient)
        |                |
        +-------+--------+
                |
                v
ProjC 来源接入幂等性与验证
                |
                v
隔离/只读认知接入试点
                |
                v
独立安全评审 + 端到端评审
                |
                v
任何扩大推广均须另行取得 Owner 决策
```

该图表示逻辑依赖顺序。只有在相关契约已经冻结，且工作不依赖任何尚未解决的上游行为时，才允许并行开展。

## 3. 门禁登记表

| 门禁 | 负责仓库/领域 | 所需工作 | 进入条件 | 退出证据 | 阻塞项 |
|---|---|---|---|---|---|
| G0 — 契约权威 | SEM | 解决身份生命周期和数据通道契约决策；发布唯一权威协议版本及测试夹具 | 已刷新当前 SEM PR/评审状态；已记录 Owner 决策 | 已批准的协议规范、带版本的 schema、规范化/签名规则、错误/重试语义、兼容性策略和测试向量 | 所有 Runner 客户端 |
| G1 — SEM R3 | SEM | 完成 Data Channel 加固 PR #28 的独立 R3 评审，并关闭所有阻塞性发现 | 已记录 PR #28 的精确 HEAD 和 CI；已列明 R2 发现项 | R3 处置结论已获接受；所需变更已在 SEM 负责人授权下合并；精确 HEAD 的 CI 已通过 | 线协议冻结及客户端 |
| G2-L — Linux client | smark-linux-runner | 基于已冻结契约实现 SEM 注册、会话和数据通道客户端；保留 Linux 特有的监督行为 | G0/G1 已完成；Linux 平台要求和身份生命周期已获批准 | 精确 HEAD 的 CI；协议测试夹具测试；注册/撤销测试；心跳、分发、回执、进程 started/exited/uncertain 测试；真实 Linux 主机证据 | 互操作和 AI-PM 真实 Run |
| G2-W — Windows client | smark-window-runner | 基于已冻结契约实现 SEM 注册、会话和数据通道客户端；按照获批的传输方式修正文档中过时的 WSS 描述；保留 Windows Job Object 与服务/会话差异 | G0/G1 已完成；Windows 传输和身份决策已获批准 | 精确 HEAD 的 CI；协议测试夹具测试；注册/撤销测试；心跳、分发、回执、进程 started/exited/uncertain 测试；真实 Windows 主机证据；文档与契约一致 | 互操作和 AI-PM 真实 Run |
| G3 — Cross-platform interop | SEM + both Runner owners | 证明两个平台能够基于同一份冻结契约和测试夹具实现互操作 | G2-L 和 G2-W 已在精确提交上获接受 | 跨平台矩阵、重放/序列/围栏测试、重连/离线恢复、重复回执行为和平台专项资格验证 | AI-PM 真实 Run |
| G4 — AI-PM 真实 Run | ai-pm | 将经过认证的 SEM/Runner 事件与服务端持有的 Run/Task/revision 绑定进行对账；验证真实进程生命周期和故障恢复 | G3 已完成；AI-PM 适配器契约和测试环境已获授权 | 真实主机端到端测试（不使用模拟执行器）；覆盖 start/exit/uncertain、重试、迟到/重复事件、围栏、取消/终止、对账和审计证据 | Delivery/Acceptance 验证 |
| G5 — Delivery/Review/Acceptance | ai-pm | 证明执行完成、交付提交、评审和人工验收彼此独立且关联正确 | G4 已获接受 | 端到端记录和测试，证明状态转换彼此独立、证据关联正确、仅允许人工验收，且进程退出不会自动触发验收 | 认知接入 |
| G6-A — 证据传输 extension | SEM + Runner + ai-pm | 仅当产品确实需要传输当前进程观测/回执之外的 Runner 产出内容时，才增加受限的测试/制品证据传输 | G0 线协议已冻结；明确的证据类别、大小限制、存储/获取责任和威胁模型均已获批准 | 带版本的信封、完整性/真实性声明、摘要验证、获取/保留策略、跨平台测试夹具和对抗性测试 | 仅阻塞测试/制品证据接入 |
| G6-B — PC traceability | ai-pm PC | 若验证声明确有需要，则为现有 `test_result` 关联增加不可变的 Run/Delivery/attempt/verifier-definition/environment 引用 | G4/G5 证据模型稳定；已重新审计当前精确 PC schema/API | 迁移/API 契约、修订版固定语义、验证器身份/版本、环境快照身份、负向测试和兼容性策略 | PC 验证关联 |
| G7 — ProjC intake safety | ai-pm ProjC | 为来源注册增加事务性自然键幂等机制，并明确设计 Runner 来源的 source/proposal 契约 | Runner source identity and evidence envelope frozen; G4 已获接受; current ProjC schema re-audited | 唯一/事务性来源接入身份；重试/并发测试；分别修改 source_kind/origin_kind 允许列表；审计/来源链；不得直接发布 | ProjC 试点 |
| G8 — Quarantined pilot | ai-pm + SEM | 将符合条件的证据以受限、只读/隔离的流方式接入 ProjC 候选记录；不得自动发布或修改 PC 正式事实 | G4/G5/G7 已完成；适用时 G6 门禁也已完成；安全评审已通过 | 端到端证据来源链、去重、过期/已撤销身份拒绝、项目范围隔离、脱敏、冲突处理以及操作员回滚/禁用流程 | 扩大推广 |
| G9 — Independent closure | Independent reviewers + Owner | 审查精确部署/发布版本、源码、CI、安全证据和运维控制 | G8 证据包已完成 | 发现项已解决；Owner 已明确决定范围和推广方式 | 任何扩大推广 |

## 4. 当前已知阻塞项

以下阻塞项来自 2026-12-07 第二轮独立评审记录。任何工作批次启动前，都必须依据仓库实时 HEAD 重新核验。

1. **SEM PR #28 仍为草稿，合并前必须完成 R3 独立评审。** SEM PR #24 Data Channel V1 同样为草稿；R1 PR #25 和跨仓库 G1 PR #26 仍受评审门禁约束。
2. **SEM 身份生命周期尚未关闭。** PR #33（撤销/重新注册设计）仍为草稿，并依赖单独的新一轮评审和 Owner 决策。
3. **Data Channel 契约尚未冻结。** 当前 V1 覆盖绑定身份的会话、心跳/资源报告、拉取/长轮询分发、回执、进程观测和释放指令；不定义任意测试/制品传输，也不定义由 Runner 签名的证据信封。
4. **不得夸大传输安全能力。** SEM internal-http 使用明文，不构成传输安全。经过签名的 SEM 回执也不能证明主机观测属实。
5. 在受审计快照中，**两个 Runner 主线均不包含 SEM Data Channel 客户端**。
6. **Windows 传输文档存在不一致。** 其 README 描述 WSS，而较新的 SEM V1 方向是 HTTP/可替换传输。不得依据过时文档选择或实现传输方式；必须以冻结后的 SEM 契约为准进行对齐。
7. **AI-PM 真实 Run 闭环尚未得到证明。** 受审计的 S05 端到端测试使用模拟执行器。真实进程生命周期、重试、迟到事件以及 Delivery/Review/Acceptance 仍需要真实集成证据。
8. **ProjC 来源接入在数据库边界上不具备重试幂等性。** `projc.register_source` 缺少自然键唯一性约束/事务性接入台账；证据标识唯一性无法解决来源注册重复问题。
9. **PC 可追溯性在预期表述上已澄清。** `test_result` 可以附加到 PC 对象修订版，但受审计模型没有专用的 Run/Delivery/attempt/verifier/environment 固定字段。
10. **ProjC 和 PC 必须保持分离。** 仓库/模块事实是 ProjC 候选信息；产品 Feature/Scenario 验证属于 PC 范畴。ProjC 的 `implements` 关系不等于测试验证。

## 5. 实施前必须完成的契约决策

以下事项必须由负责仓库/Owner 决定，并在有版本管理的规范中明确，之后才能开展依赖它们的实施工作：

- Runner 身份生命周期：注册权威、密钥保管、密钥世代、轮换、撤销、重新注册和过期会话失效处理。
- 协议：规范化载荷表示、schema/版本协商、序列与重放行为、世代/围栏语义、确认/回执语义、重试窗口和兼容性保证。
- 信任声明：区分通道认证、Runner 来源完整性/证明（如有增加）和 SEM 回执签名。准确说明每种机制能够证明什么、不能证明什么。
- 证据载荷：定义测试/制品内容是通过 Data Channel 传输，还是通过独立且有界的制品服务传输；明确摘要、大小、内容类型、存储和保留控制。
- 范围授权：由服务端维护 Runner 身份与 project/repository/Run 授权之间的映射；未经服务端绑定，不接受客户端提供的 ID。
- 共享主机隐私：仅允许项目授权的允许列表；不得采集大范围进程列表、环境转储、主目录扫描或跨项目元数据。
- 跨平台语义：统一的线协议契约和测试夹具，以及各平台特有的 supervisor/进程隔离细节。
- AI-PM Run 绑定：不可变的 Run/attempt/task/revision 标识，以及迟到/重复事件对账。
- PC 验证声明：精确的 Feature/Scenario 和对象修订版，并在需要时关联 Run/Delivery/attempt/verifier/environment。
- ProjC 接入：区分 source_kind 和 proposal.origin_kind 语义，实现事务性来源幂等、来源链追踪和仅限人工发布。

## 6. 跨平台验收矩阵

| 关注点 | Linux 验收要求 | Windows 验收要求 | 共享契约断言 |
|---|---|---|---|
| Identity | 注册、密钥轮换/撤销、过期密钥拒绝 | 相同生命周期，并记录 Windows 服务身份/密钥存储约束 | 身份/密钥世代语义一致 |
| Session | 连接、重连、过期和恢复 | 保持一致，并覆盖服务重启/会话边界行为 | 状态机和错误分类一致 |
| Dispatch | 拉取/长轮询、有界授权、取消 | 保持一致，并映射 Job Object 生命周期 | 分发 ID、围栏和授权一致 |
| Process lifecycle | started、exited、uncertain；cgroup/systemd 专属证据 | started、exited、uncertain；Job Object 专属证据 | 规范化事件含义一致，同时保留原生细节 |
| Resource telemetry | SEM 运维报告 | SEM 运维报告 | 不得仅因数据可用就提升为 ProjC 信息 |
| Evidence integrity | 按已批准契约执行摘要和签名/证明行为 | 使用相同契约和测试夹具 | 相同规范化载荷必须得到相同验证结果 |
| Retry/replay | 重复、乱序、重放、过期世代 | Same | 幂等/拒绝语义具有确定性 |
| Failure recovery | Runner 重启/离线缓冲/部分上传 | 服务重启/离线缓冲/部分上传 | 不得静默丢失，也不得跨 Run 重新分配 |
| Privacy | 限定范围的仓库根目录和脱敏 | 限定范围的根目录和脱敏，并处理 Windows 路径/ACL | 默认拒绝；不得发生共享主机跨项目泄露 |

## 7. 明确的执行顺序规则

- 不得基于尚未冻结的 SEM 草案启动任一 Runner 的协议客户端开发。本地脚手架只能在另行授权后开展，且不得宣称具备互操作能力。
- G0/G1 通过后，Linux 和 Windows 可以并行实施，但两者必须使用相同的已发布 schema 和测试夹具版本。
- 不得绕过真实 Run 和 Delivery 闭环，提前启动 AI-PM 认知接入。
- 不得将 SEM 回执当作 Runner 事实证明。
- 不得将主机容量/资源报告视为 ProjC 事实或 PC 验证证据。
- 在事务性幂等机制建立之前，不得启用可重试的来源接入。
- 不得通过滥用 ProjC 关系来创建 PC 验证关系。
- 在跨项目隔离、撤销、重放、摘要替换和脱敏测试通过之前，不得启动认知试点。
- 门禁通过必须绑定精确的仓库提交、CI 运行、环境和证据制品引用。后续 HEAD 不会自动继承此前门禁的通过状态。

## 8. 仓库职责与变更清单

| Repository | 可能的变更范围（仅为提案） | Owner 的证明责任 |
|---|---|---|
| `smark-sem` | 身份生命周期、Data Channel schema/状态机、测试夹具、安全声明、可选证据传输 | 协议权威性、R3 关闭、版本管理和服务端验证 |
| `smark-linux-runner` | 注册/会话客户端、事件映射、本地缓冲/重试、Linux 专属 supervisor 集成 | 真实 Linux 主机证据和测试夹具一致性 |
| `smark-window-runner` | 注册/会话客户端、传输文档对齐、事件映射、本地缓冲/重试、Job Object 集成 | 真实 Windows 主机证据和测试夹具一致性 |
| `ai-pm` | Run 对账、Delivery 证据、可选 PC 可追溯性、ProjC 接入/幂等性 | 项目范围强制执行、事务正确性、治理和审计 |
| `dev-ai-om` | 认知契约、门禁计划、任务跟踪、评审记录和产品决策 | 准确的权威归属图；绝不以文档替代源码证据 |

## 9. 门禁证据记录模板

每个门禁关闭时都必须记录：

- 门禁 ID 和处置结论。
- 仓库和精确提交 SHA。
- 协议/schema/测试夹具版本。
- 对应精确 HEAD 的 CI 工作流运行 ID 和结论。
- 测试环境，以及它属于真实主机、模拟环境还是 mock 环境。
- 测试用例、结果以及证据制品摘要/位置。
- 独立评审者和评审日期。
- 未关闭发现、已接受的限制以及过期/重新验证触发条件。
- 适用时，记录实施/运行时操作的明确 Owner 授权引用。

## 10. 状态与下一步行动

- DEV-TASK-022 仍处于**进行中**状态。
- 设计仍仅有条件地允许继续设计。
- 本计划不会关闭任何上游门禁，也不声称当前已有实施进展。
- 下一项有效工作是明确限定范围，对 SEM/Runner/AI-PM 的实时 PR、默认分支 HEAD 和 CI 证据进行只读刷新，随后建立逐门禁证据台账。任何源码实施都必须等待另行授权。



## 实时证据快照 — 2026-12-07

实时刷新记录在 [DEV-TASK-022 实时跨仓库门禁证据台账](DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md).

与历史审计相比的重要变化：
- Linux 的 `feat/linux-sem-identity-v1` 和 Windows 的 `feat/windows-sem-identity-v1` 现在都包含 SEM Runner Identity 客户端，且精确 HEAD 的 CI 均已成功。这些只是身份功能分支，并非数据通道客户端；在本次快照时，两者均未合并，也没有开放 PR。
- Windows 功能分支上的 SEM 集成文档现已明确以 HTTP 数据通道方向取代 WSS。只有该分支完成集成后，默认分支上的文档问题才算解决。
- SEM PR #28 R2 的精确 HEAD CI 已成功，但仍为草稿，等待 R3 独立评审。
- SEM PR #33 R6 的精确 HEAD 契约验证已成功，但仍为草稿，等待新一轮独立评审和 IDL-OD-08 决策。
- 四个相关默认分支的 HEAD 均与此前审计锚点一致，未发生变化。
- 本次快照没有 AI-PM 当前 master 精确 HEAD 的 CI 通过证据；PR #48 自身 HEAD 上的 PA-08 运行失败，且与 Runner 集成门禁无关。

此快照未将任何实施门禁标记为通过。


## SEM Data Channel R3 评审快照 — 2026-12-07

精确 HEAD 的只读评审记录在 [SEM Data Channel V1 R3 独立源码评审](../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md).

- 目标：SEM PR #28，HEAD `a62e728b2a810165597a652b5e84898d04159b14`, 基线 PR #24 的 HEAD `22a363a923d971adcde70854ae37a0d2041ed050`.
- 精确 HEAD 的 CI： `47538727335` and contract validation `47538727340` 均已成功。
- R3 处置结论：**CHANGES_REQUIRED（需要修改）**。 R3-01 指出领取/释放路径在 execution↔delivery 行锁上的顺序反转可能导致死锁。 R3-02 指出并发资源报告插入/清理竞争可能超过 keep-last-N 保留上限。
- PR #28 仍为开放/草稿/未合并状态。本次评审不构成 GitHub Review 事件或批准。
- §14.2/§14.3 的 Owner 决策和 §14.5 验证器扩展仍未解决；Data Channel V1 仍为 DRAFT / NOT 冻结为线协议。

G0/G1 仍受阻。在两个发现均已修复、精确 HEAD 回归测试和 CI 通过、新一轮评审接受新 HEAD、且所有未解决的 Owner/契约门禁均已处理之前，不得启动 Runner Data Channel 实施、不得标记协议已冻结，也不得将 CI 成功视为验收。


## SEM R3 整改任务登记 — 2026-12-07

已登记 [DEV-TASK-023 — SEM Data Channel R3 Concurrency Remediation](../dev/tasks/DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md) 来源于精确 HEAD 的 R3 评审中的两项发现。

- R3-01: 统一领取/释放路径的 execution↔delivery 行锁顺序，并增加确定性的真实 PostgreSQL 并发回归测试。
- R3-02: 按 Runner 串行化资源报告插入/清理，并增加并发 keep-last-N PostgreSQL 回归测试。
- 所需证明： 新的精确 PR HEAD、针对性 PostgreSQL 测试、完整 CI 和契约验证，随后进行新一轮独立评审。

DEV-TASK-023 已提出，等待 SEM Owner 明确授权/分配实施人员。G0/G1 仍受阻；任务登记不会修改 SEM 源码，也不会授权 Runner Data Channel 集成、协议冻结、PR 合并或部署。


## SEM R3 新一轮独立评审结果 — 2026-12-08

上文此前的 R3 评审快照属于历史记录；对于 R3 并发发现，应以以下文件中的最新精确 HEAD 复审补充记录为准： [SEM Data Channel V1 R3 独立源码评审](../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md).

- SEM PR #28 精确 HEAD： `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`; PR 仍为开放/草稿/未合并状态。
- 精确 HEAD 的 CI 运行 `47859635196`: 成功.
- 精确 HEAD 的 SEM 协议契约验证运行 `47859635294`: 成功.
- R3-01 领取/释放锁顺序发现：**独立评审通过**。
- R3-02 按 Runner 资源保留发现：**独立评审通过**。
- DEV-TASK-023 R3 整改和独立评审工作：**已完成**。

### 门禁状态解释

- 上述 SEM PR #28 精确 HEAD 上的 **R3 技术评审子门禁已满足**。
- **G1 尚未被宣布为全部通过**：PR #28 仍未合并，门禁要求的负责人控制集成/合并，以及完整的精确门禁证据标准仍未满足。
- **G0 仍受阻**：Data Channel V1 仍未冻结为线协议。独立的 §14.2 新鲜度/准入策略、§14.3 会话撤销 CLI 决策和 §14.5 契约验证器覆盖仍未解决；§14.4 uncertain/unreachable 对账按既定约定仍在 V1 范围之外。
- G2-L/G2-W 数据通道客户端实施必须继续受 G0/G1 关闭条件约束。仅包含身份功能的 Runner 分支不是数据通道客户端。
- 本次刷新没有重新审计 Linux Runner、Windows Runner 或 AI-PM 当前的 HEAD/PR。这些仓库在 2026-12-07 台账中的条目仍属于历史快照；重新考虑相关门禁之前，必须先刷新证据。

本次文档更新未执行或授权 PR 合并、协议冻结、Runner/AI-PM 源码变更、注册、主机操作、部署或发布。


## 跨仓库前置条件刷新 — 2026-12-08

这是一次 GitHub 实时元数据/检查运行刷新，不是源码审计或运行时测试。它仅针对明确列出的引用更新 2026-12-07 台账。

| Repository | Default branch head | 当前相关分支/PR 证据 | 门禁影响 |
|---|---|---|---|
| `smark-sem` | `main` `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` | PR #28 head `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`, 开放/草稿; R3 评审通过，且精确 HEAD 的 CI/契约验证成功。 PR #23/#24/#25/#26 仍为开放/草稿状态。 PR #33 R6 head `2bb425f42b3666a771bcd865e03bed9a40f77854`, 开放/草稿; 精确 HEAD 的 `validate-contracts` 检查成功，但新一轮独立评审和 IDL-OD-08 Owner 决策仍未完成。 |
| `smark-linux-runner` | `main` `0e135683adf4744a845b8d80a33857c07287e264` | 没有开放 PR。身份功能分支 `feat/linux-sem-identity-v1` at `f78dca33853ce7876f62606735aacaf55ad51083`; 精确 HEAD 的 Linux 检查成功。 |
| `smark-window-runner` | `main` `1203a07472177485f56e3d086225e2fc8f06b460` | 没有开放 PR。身份功能分支 `feat/windows-sem-identity-v1` at `c287991336beafe836723aff20bd82463b844080`; 精确 HEAD 的 Windows 构建/测试检查成功。 |
| `ai-pm` | `master` `c966f7ca421691e0676ccd965f38b81b46a35fa5` | PR #26（移除 Runner）仍为开放/草稿状态，HEAD 为 `86c0d3b7e70eced314ebe71afd84711f5b5badcb`; PR #48 也处于开放/草稿状态，但属于无关的 MCP 权限工作。 在本次查询的 Checks API 中，当前 master 的这一精确 SHA 没有检查运行记录。 |

### 更新后的门禁评估

- **G0 — 受阻。** R3 已不再是阻塞项，但 SEM Data Channel 契约 PR 序列仍为草稿。SEM 身份生命周期 PR #33 R6 仍需要新一轮独立评审；IDL-OD-08 尚未解决；PR #33 精确 HEAD 的契约检查不能替代源码/安全评审或 Owner 决策。
- **G1 — R3 评审子门禁已通过；完整门禁仍受阻。** PR #28 仍为草稿且尚未合并，上游协议/实现评审 PR 序列（#23/#24/#25/#26）仍为草稿。
- **G2-L/G2-W — 受阻。** 仅身份功能分支的精确 HEAD CI 已成功，但它们不是数据通道客户端，尚未合并，也没有开放 PR。在 G0/G1 关闭前，不得开始数据通道客户端实施。
- **G3+ — 受阻/尚未证实。** 本次元数据刷新没有发现新的跨平台数据通道互操作、AI-PM 真实 Run 对账、Delivery/Review/人工验收或认知接入证据。

上述默认分支 HEAD 与此前审计锚点相比均未变化。本次刷新不声称重新测试了源码树或运行时环境。下一项上游评审工作是完成 SEM PR #33 R6 身份生命周期设计评审并解决 IDL-OD-08；之后，在考虑 Runner Data Channel 实施之前，必须重新刷新 SEM 协议 PR 序列。


## 实时刷新 — 2026-12-09

2026-12-09 的完整刷新记录见 [Ledger §12](DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md) ；逐项发现的对账记录见 [DEV-TASK-022 评审发现对账与 Owner 决策登记册](DEV-TASK-022-REVIEW-RECONCILIATION-AND-OWNER-DECISIONS-2026-12-09.md). 门禁层面的变化：

- 四个默认分支均已刷新（ai-pm `1e85c77d`、sem `73e64369`、linux-runner `59380b34`、window-runner 未变化）；相关仓库已重命名并归入 Idevance 组织。
- **G0** — 仍受阻。身份子领域有所进展（IDL-OD-08 已决策；PR #34 双向密钥轮换已合并；撤销设计 PR #33 R6 和实现 PR #35 仍为草稿，但 CI 已核验通过），但 R6 评审按负责人指示由同一执行者完成，明确不属于独立评审；R3-X-01 和撤销路径静默期降级仍未解决。§18.6/§20.2 的 gate-1 要求现已明确要求独立的身份生命周期安全评审。
- **G1** — 未变化：PR #28 `1e29520` 上的 R3 评审子门禁已通过；完整门禁仍受阻（尚未合并）。
- **G2-L** — 作为数据通道门禁仍受阻；非门禁维度的进展：LNX-07 真实 cgroup 验收已通过 PR #19 合并到 main，议题 #18 仍开放。
- **G2-W** — 受阻状态未变化（main 和身份分支均未变动）。
- **G3–G9** — 受阻/尚未证实状态未变化；ai-pm 真实 Run 仍未得到证明（master `1e85c77d` 上使用 mock executor；DEV-TASK-021 已提出）。
- 新增物流事项（不是门禁）： `idevance-sem-protocol 0.1.0` 发布封装已合并但尚未发布；发布尝试失败；修复分支 `fix/sem-contract-publish-api-guard` @ `e9b3fc68` CI 失败，尚无 PR。

本次计划更新不代表任何门禁已通过。Owner 决策已在对账文件中登记为 ODR-01…ODR-07。
