# PC CUT 线路集成契约——设计说明 V0.1

- 设计 ID：`PC-CUT-WIRE-DESIGN-NOTE-2026-12-23`
- 状态：**草稿（Draft）——DEV-TASK-128 交付物；随协议草案 [IVP-AI-PM-PC-CUT-001](../../protocol/IVP-AI-PM-PC-CUT-001.md) 一并提交独立评审（DEV-REVIEW-128）；未经 Owner 批准不冻结任何线路语义，不构成实现授权**
- 父级任务：[DEV-TASK-128 — PC CUT 线路集成契约设计](../开发/任务/DEV-TASK-128-PC-CUT-线路集成契约设计.md)
- 配套协议记录：[IVP-AI-PM-PC-CUT-001](../../protocol/IVP-AI-PM-PC-CUT-001.md)（Draft 0.1.0，提交 `6d8f874c`；目录登记提交 `b0ecd713`）
- 编制日期：2026-12-23
- 硬约束：CUT V1 §2–§11 已确认行为不可被本设计改变；PC 候选 §8/§10/§14.5/§14.6 为对照基准；未知字段标 TBD；需要改 CUT 基线正文的点以修订提案列出；只设计 PC 边界；凭证与环境 URL 不入正文（D15-4，全文占位符）；本设计不授权实现

## 1. 依据与来源披露（实读记录）

以下为起草时逐份实读的精确版本（`Idevance/dev-ai-om` main，开工 HEAD `f19786c5`；blob 以 `git rev-parse HEAD:<path>` 取得）：

| 来源 | 状态 | blob（实读版本） | 用途 |
|---|---|---|---|
| [DEV-TASK-128 任务契约](../开发/任务/DEV-TASK-128-PC-CUT-线路集成契约设计.md) | Ready·Authorized | `d7d4537f` | 任务目标/范围/交付物/验收 |
| [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)（`IVP-AI-PM-COGNITION-CUT-001`） | Proposed（行为 Owner 已确认） | `8ad09c7e` | 行为父协议；§14 12 项 TBD 为核心输入 |
| [PC V1 服务设计候选](../认知/PC-V1-服务-设计-候选-2026-12-17.md) | **已批准**（DEV-REVIEW-067 + DEV-决策-015/016/017） | `fbc9efd1` | §8 十步流程、§10 不变量、§14.5/§14.6/§14.8 对照基准 |
| [IV-COG-REWRITE-001](../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) | Owner 已确认 | `91fae077` | §5 CUT 集成、§16 三仓库拓扑（含 P-3 锚点修订注记）、§16.1 cognition-fs 边界 |
| [DEV-决策-017](../开发/决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md) | Owner CONFIRMED | `6e77d367` | D17-10/P-10（本任务为 PC 实现前置硬门）、P-3 锚点拓扑、P-9 运行存储不选型 |
| [DEV-决策-015](../开发/决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) | Owner CONFIRMED | `8122b405` | D15-4（禁环境绝对 URL） |
| [KB/PC/ProjC 使用文档 V1](../认知/KB-PC-PROJC-使用-文档-V1.md) | Draft | `0a2e80c6` | CUT 全链路行为叙述（已确认行为的重组） |
| [IVP-AI-PM-MCP-001](../../protocol/IVP-AI-PM-MCP-001.md) | Draft | `bf364162` | 参照（非约束）：协议记录结构、通道/权限建模、「选择器非授权」纪律 |
| [IVP-AI-PM-CANDIDATE-INTAKE-001](../../protocol/IVP-AI-PM-CANDIDATE-INTAKE-001.md) | Draft 0.2.7 | `c114f2a4` | 参照（非约束）：请求身份/幂等/持久受理语义先例 |
| [PROTOCOL-AUTHORING-STANDARD](../../protocol/PROTOCOL-AUTHORING-STANDARD.md) | 提议中的强制标准 | `55601c52` | 协议编写强制内容清单 |
| [PROTOCOL-TEMPLATE](../../protocol/PROTOCOL-TEMPLATE.md) | 模板 | `e078b9a3` | 记录结构 |
| [技术决策基线登记册 TB-002/TB-004](../治理/技术-决策-基线-登记册.md) | 已生效 | `1de58f38` | 服务间认证链、平台 Bootstrap/grant 真相源 |
| `Idevance/congition` main | 参照 | `4cfb019dc68e16a24d22d857da4e26b599bd5d46` | PC 候选已批准的源基线（未构建/未运行/未改动） |

认知加载披露：三个领域索引已加载（docs/认知/README.md blob `ac49f31d`、加载-策略 blob `9849bb92`）。本任务无代码，验证 = 独立评审 + TBD 闭合率核对。

## 2. CUT V1 §14 TBD 逐项处置表

CUT V1 §14 列出 12 项「实现前必须解决」的线路绑定。逐项处置如下——**定案**（本契约给出 PC 边界的规范答案，含协议记录章节引用）或**显式开放**（+理由与责任方）。无静默缺口。

| # | CUT V1 §14 条目 | 处置 | 定案/开放内容与理由 | 承接物 |
|---|---|---|---|---|
| 1 | 传输与端点定义（预留/提交/回调/Task 创建） | **定案（PC 边界）** | HTTP/1.1+ JSON（UTF-8）请求/响应；四路由：`POST <PC_SERVICE_BASE_URL>/v1/cut/reservations`、`POST <PC_SERVICE_BASE_URL>/v1/cut/submissions`、`POST <AI_PM_BASE_URL>/v1/cut/callbacks/pc`、`POST <AI_PM_BASE_URL>/v1/cut/task-requests/pc`。理由：CUT 流为低频、请求/响应形态，持久化先后语义（persist-then-ACK/persist-then-callback）在同步请求/响应下最简洁可验证；平台标准鉴权（TB-002）与既有服务面（ai-pm、SEM 系协议）均为 HTTP 系；congition V1 Git-only（P-8）无引入消息总线的必要。回调/Task 路由按服务分侧命名（`/pc` 后缀），有意不为三服务发明共享端点。基址与 URL 一律占位符（D15-4）。**刻意不定义**进度/状态查询端点（CUT V1 §7：AI-PM 不需要 processing 状态；防诱导轮询；ACK 丢失恢复靠幂等重交）。 | 协议 §3/§4 |
| 2 | 服务认证、调用方身份与授权范围 | **定案（PC 边界）** | TB-002 双向链：调用方持 Bootstrap Token → token-service 换短时 Service JWT（`sub=<owner>`，`aud=<目标>`）；签发侧校验 owner→audience grant（TB-004：grant 由平台 Bootstrap 幂等 ensure 插入，双方不得自declared）；接收侧校验签名/有效期/精确 aud。授权：请求 UUID 是选择器非授权；预留/提交 = AI-PM 服务主体 + 租户许可范围；回调/Task = PC 服务主体 + AI-PM 侧调用方允许清单；Task 创建不需人类批准门（CUT V1 §11 的机器登记动作）。owner/audience 字面量值开放（协议 Q-1，部署身份决策）。 | 协议 §2/§6 |
| 3 | 精确请求/响应/回调 schema、必填性、可空性与错误封装 | **定案（PC 边界信封；payload 内部开放）** | 四操作全字段表 + 必填/可空/约束（协议 §5.1–§5.4）；错误封装 `{error:{code,message,retryable}}` + 14 码错误表（协议 §7）。请求信封未知字段拒绝、响应未知字段容忍。**CUT payload 内部结构不在本契约定义**——它是三服务共享的内容模型，属跨边界议题，上报修订提案 AMP-1（§6）；协议只约束 payload 为可规范化 JSON 对象、≤ 1 MiB、摘要可验证。 | 协议 §5/§7；AMP-1 |
| 4 | CUT payload 规范化序列化与 SHA-256 摘要输入 | **定案** | **二选一：选「直接复用 CUT 冻结 payload 摘要」方案（方案 B）**。规范化 = RFC 8785 JCS（输入约束对齐 PC 候选 §14.2 纪律：有效 JSON 数据模型、拒重复键/非有限数/未配对 surrogate、标识符时间戳用字符串、不做 NFC 转换、无 BOM/末尾空白）；摘要 = `sha256:` + 小写 hex，**无域分离前缀**。理由（任务 §2.2 要求的三条）：① CUT V1 §6.2 明文「AI-PM 计算一个 SHA-256 摘要并对三服务提交相同字节/内容」——服务族前缀（PC-CUT 前缀方案 A）会让同一 payload 在三个边界产生三个不同摘要，与已确认行为直接冲突；② 域分离防混淆目的在此不成立：摘要只出现在本协议类型化的 `payload_digest` 字段中，从不与 PC 域内 `PC-PROPOSAL`/`PC-MANIFEST` 前缀哈希比较互换；③ 单一摘要保留跨服务诊断能力（同 CUT 三侧比对）。算法/profile 由 `contract_version` 绑定；golden vectors 为实现任务交付物（对齐 P-11 纪律，协议 §5.6 列最低向量集）。**评审 F-2 修订（协议 0.1.1）**：「标识符与时间戳一律字符串」为建模规则，其强制时点 = AMP-1 冻结并挂接后随版本升档生效——本版本 PC 接收侧不按此条拒绝 payload（解析级约束照常强制）；字符串化反例向量亦以 AMP-1 冻结为前提。 | 协议 §5.6 |
| 5 | UUID 线路格式、预留时效与预留恢复语义 | **定案（PC 边界）** | UUIDv4 小写连字符形（PC 签发；无中央协调需求；PC 对象 ULID 规则 P-2 不适用于请求 UUID——CUT V1 明文「服务生成的请求 UUID」）。预留响应必带绝对 `expires_at`（RFC 3339 UTC）；时效 = PC 配置，默认 15 分钟、区间 [1 min, 24 h]。**预留恢复语义（CUT V1 §12 行 1 的定案）**：预留请求新增 AI-PM 供给的 `reservation_key`（UUIDv4，首次尝试前持久化；每 (CUT, 目标服务) 独立，绝不跨服务复用）——PC 对同 key 幂等返回同一 UUID/同一 expires_at，绝不铸造第二个 UUID；预留过期未用 → 新 key 新 UUID，旧 UUID 弃用；仅「未使用且过期」可清理，已提交请求的身份与记录永不清理（CUT V1 §5）。该新增字段依据 §12 行 1「Retry reservation only if the reservation operation itself has a defined idempotency/recovery contract」的授权，属 TBD 解决而非基线修订。 | 协议 §5.1/§8.1 |
| 6 | 提交与回调确认 schema | **定案** | 提交 ACK = `{contract_version, request_uuid, state, payload_digest, received_at, terminal?}`：先持久化后返回（CUT V1 §6.1 顺序规范进协议 §5.2）；`state` 携带当前状态，终态重放时附 `terminal` 摘要对象（落实 CUT V1 §6.2「完成后重交返回既有终态结果/状态」）。回调 ACK = `{contract_version, request_uuid, callback_state:"recorded"}`，仅在 AI-PM 幂等记录后返回。 | 协议 §5.2/§5.3 |
| 7 | 回调重试/退避、投递保留与运维告警 | **定案（规范默认）** | 先持久化终态（含 accepted 的 Git commit SHA + anchor + changed_paths 定位证据）再投递；重试：初始 60 s ±20% 抖动、×2、封顶 30 min、**无次数上限**（CUT V1 §9 规则 5：仅 ACK 能停）；`CALLBACK_CONFLICT`/`CALLBACK_UNKNOWN_REQUEST` 例外停发转诊断（CUT V1 §9 拒收条款——无限重发无法修复身份冲突）；进程重启从持久投递记录恢复（outbox 语义行为要求）；投递记录 ACK 后保留 ≥ 30 天；告警阈值 24 h 未 ACK / >20 次。数值为规范默认，Owner 评审可调（协议 Q-7）。 | 协议 §5.3/§8.3/§11 |
| 8 | 负载大小、速率/并发限制与网络操作超时预算 | **定案（规范默认）** | payload 规范化字节 ≤ 1 MiB（对齐 cognition-fs 单文件上限 §16.1.5——CUT payload 是 PC 生成 Markdown 的唯一内容来源，超限内容无法落进 PC 语料约束）；提交体 ≤ 1.25 MiB；其余 ≤ 64 KiB。超时：连接 5 s；整体 = 预留 15 s / 提交 60 s / 回调投递 30 s / Task 30 s；服务端无法在预算内持久化时必须在持久化**前** 503（杜绝悬挂与半持久化）。限额：预留 ≤ 60/min/主体；每租户存续 `submitted` ≤ 200 条；429 + Retry-After。理由：CUT 为人类逐条确认低频项，限额仅滥用防护。数值可调（Q-7）。 | 协议 §4/§8.5 |
| 9 | 服务本地持久请求/outbox/inbox 实现与保留策略 | **部分定案（行为层）；技术开放** | 行为层定案：PC 必须持久记录（a）预留（key→UUID+过期）、（b）请求工作项（身份+payload+摘要+状态）、（c）回调投递 outbox（含重试状态）、（d）Task 请求意图（source_request_id）；持久化顺序规范（ACK/回调先持久化）；重启恢复义务；保留期限规范默认（请求记录 ≥ 180 天、投递记录 ≥ ACK+30 天、预留清理仅未使用过期）。**技术层显式开放**：存储选型（数据库 vs Git 派生重建）按 P-9/D17-9 留给 PC 实现任务经 Owner 批准——本契约只冻结「必须持久化什么/顺序/保留」，不选型。 | 协议 §8/§14 Q-4 |
| 10 | 服务本地 `todo.md` 布局与修复程序 | **定案（PC 边界，显式服务本地）** | CUT V1 §11.2 明文「确切路径/条目格式/对账调度是服务本地决策，不得强加为跨域存储 schema」。PC 边界处置：`todo.md` 为 PC 服务本地文件，置于 PC 服务运行数据根（部署配置路径，占位符）；条目最低记录 AI-PM `task_ref`、来源 `source_cut_id`（可空）、原因/上下文、完成状态；修复程序 = 幂等重发 Task 请求取回同一 `task_ref` 后修复文件（CUT V1 §11.2 / 协议 §8.4）；文件丢失从持久 Task 请求记录 + AI-PM Task 状态重建，绝不因此重复建 Task。PC 的每锚点仓库拓扑（P-3）不承载 todo.md——它是服务运维文件，不是锚点认知内容。 | 协议 §5.4/§8.4 |
| 11 | 一致性场景与提供方/消费方契约测试 | **定案（清单）；执行开放** | C-1…C-25 场景清单（协议 §12 评审 F-4 增补后：正路径/幂等重放/冲突/ACK 丢失/回调重发/诊断拒绝/重启恢复/长期 pending 具体模拟阈值/临时失败不终态/Task 幂等与冲突/鉴权负路径/授权负路径/限额/未知字段/版本不匹配/负载上限/提交租户不一致/golden vectors）。执行与测试实现随两侧实现任务（须单独授权）；本 Draft 无任何已执行证据。 | 协议 §12 |
| 12 | 各域现行实现/存储基线与 Markdown/Git 权威的对账（含 `accepted` 前置迁移） | **定案（PC 边界）：无迁移缺口** | PC 无遗留实现可移植：遗留 `pcprod.*`（PR #64）已明确不移植（PC 候选 §11）；V1 从 Git-only 起步（P-8）；congition 现仅 cognition-fs + pc-catalog（无服务本体、无 PC 存储存量）——PC 以 Git 原生起步，`accepted` 前提 = PC 候选 §14.9 的发布提交协议（冻结/决策/发布三 commit 事实链）。实现前置：每锚点仓库须由 Owner 建仓（D17-3）；无锚仓库期间 PC 不得对任何 CUT 报 `accepted`。对照之下该 TBD 对 **ProjC** 边界仍是真实迁移缺口（使用文档 V1 §5.3）——属跨边界事实，仅披露，不在本契约处置。 | 协议 §13；跨边界披露 §7 |

处置统计：定案 10 项（其中 2 项含规范默认数值待 Owner 评审确认）、部分定案（技术开放）1 项（#9）、PC 边界定案但跨边界披露 1 项（#12）；另有 1 项由 #3 衍生为修订提案 AMP-1。**无静默缺口**。

## 3. PC 候选 §8 十步流程 → 线路语义逐条映射

PC 候选 §8（已批准）候选处理流程十步，逐条映射到协议线路（「域内」= 本契约不进入、由 PC 实现任务承接的内部行为）：

| 步 | PC 候选 §8 原文要义 | 线路映射（协议章节） | 说明 |
|---|---|---|---|
| 1 | 持久接收服务生成的请求身份和幂等键 | 预留（§5.1，PC 签发 UUID）+ 提交持久化（§5.2：先校验后持久化再 ACK）；幂等键 = `request_uuid`（PC 侧）+ `reservation_key`（预留重放） | 接收即持久是 CUT V1 §6.1 顺序的线路化 |
| 2 | 通过受治理的集成契约加载 CUT 内容和来源溯源 | 提交 payload 逐字节交付 + 摘要校验（§5.2/§5.6）；溯源内容在 payload 内部 | payload 内容结构 = AMP-1（开放）；线路保证的是完整性（摘要），不是内容模型 |
| 3 | 独立判断 CUT 是否含有用 Product 认知信息 | 域内决策；线路**零参与** | 协议无任何分类/价值字段——CUT V1 §4 禁止预分类；AI-PM 不给 PC 任何倾向输入 |
| 4 | 无关/无价值 → `discarded` 为正常完成结果 | 终态回调 `outcome=discarded`（§5.3；`reason` 必填 ≤500 字符；无 Git 义务） | `discarded` 是正常决策：错误表中不存在任何把它当失败的路径 |
| 5 | 依据 PC 规则准备候选 Markdown/提案变更 | 域内（cognition-fs 文件操作 + Worker；P-10 边界） | 线路无涉；permit ≠ 业务授权边界经 D17-10 确认，协议不触碰 |
| 6 | 需受保护决策/发布时等待人类决策；CUT 确认非批准 | **长期非终态规范块（§9.3）**：`submitted` 无时限；AI-PM 不得超时转 `failed`；AI-PM 回调端点接受任意时刻到达的回调；PC 本地待处理跟进队列 | 这是 PC 候选 §14.5「若 CUT V1 回调/ACK 不支持长时间非终态等待，须先在集成契约解决」的解决处 |
| 7 | 按 PC Product 范围和实际 Git diff 校验变更路径/元数据 | 线路供给 `tenant_id`（§5.1/§5.2，租户锚）；anchor 解析（`product:<id>`/`platform:<tenant>`）为 PC 域内规则（P-3） | diff 校验、路径纪律（§14.2）全在域内；回调 `changed_paths` 仅按该纪律产出 |
| 8 | 将已接受变更提交到 PC 仓库 | 域内 Git（PC 候选 §14.9 发布提交协议；IV-COG-REWRITE-001 §16.1.6 Worker 纪律） | 线路无涉；协议唯一关联 = 回调证据中的 commit SHA 必须指向该权威历史 |
| 9 | 回调前持久记录精确 commit SHA/定位与最终结果 | 终态持久化（含 §5.3 证据字段）**先于**回调投递（§8.3 顺序规范 + outbox 行为要求） | CUT V1 §8.1「durably records the final result before sending the callback」的线路化 |
| 10 | 按 CUT V1 语义报告 `accepted`/`discarded`/终态 `failed` | 回调（§5.3）+ 幂等重发（§8.3）+ AI-PM 幂等接收仲裁（§7 CALLBACK_*） | `failed` 仅域内终局判定；传输层临时失败永不产生（§7 规范规则） |

映射完整性：十步全部有着落——线路承载 1/2/4/6/7(租户供给)/9/10，域内承接 3/5/7(校验)/8；无一步被线路改变语义。

## 4. PC 候选 §10 运行/故障不变量 → 线路对照

| PC 候选 §10 不变量 | 线路对照结论 | 协议依据 |
|---|---|---|
| 本地 Writer/FIFO 串行化规范 PC 变更；只读并发 | 域内。协议**明确不提供跨请求顺序保证**（§3：无状态请求/响应、无排序键），PC 内部串行消费不受线路干扰；`submitted` 集合天然允许乱序到达 | §3/§9 |
| 暂存/Commit/Push 在 PC 仓库边界内串行 | 域内；线路无 Git 语义。协议明确 **push 不是 `accepted` 前提**（每分钟定时 push，失败不改已记录终态）——复述 IV-COG-REWRITE-001 §16，防止把「已 push」误读为回调前置 | §5.3 注 |
| 预期 revision/版本过期拒绝；无强制覆盖 | 域内（提案/发布 CAS）。线路无对应语义、也不引入覆盖通道；同 UUID 异 payload 拒绝（§5.2）与该不变量同构——原请求永不覆盖 | §7 IDEMPOTENCY_CONFLICT |
| 提交后 Proposal 成员集合与人类决策不可变 | 域内。线路侧对应物 = 终态不可重开（§9.1/§9.3）、回调冲突拒收（§7） | §9 |
| 相同操作身份重试 → 返回先前持久结果或从保留状态恢复；不得重复发布 | 线路直接支撑：提交幂等（§8.2）/回调重发幂等接收（§8.3）/Task 幂等（§8.4）均为「同身份 → 既有结果」；重复发布防护在域内由 §14.9 恢复扫描承接，线路保证重复触发不产生重复逻辑请求 | §8 |
| Commit 失败保留已修改文件供恢复；不静默回滚无关工作树 | 域内。线路影响 = 该期间请求停留 `submitted`（长期非终态块 §9.3），**不得**因内部失败报 `failed` | §7/§9.3 |
| Push 失败保留本地 commits；绝不 force-push/reset；远端分叉暂停 | 域内。线路不依赖 push 成败（§5.3 注）；分叉处理不影响已回调的 `accepted` | §5.3 注 |
| 投影失败不使已提交规范变更失效；触发协调/重建 | 域内（V1 Git-only 下投影本就后置，P-8）。线路无投影概念 | — |
| 数据库故障不得使 DB 投影比 Git 更权威 | 域内 + P-9 开放。协议把 PC 持久记录定位为「运行记录」，**非认知内容权威**（§6.4 审计/运行记录；§14 Q-4 选型约束） | §6.4/§14 Q-4 |
| 跨服务故障不回滚另一认知服务的独立结果 | 本契约只定义 PC 单边界，**结构上不存在**跨服务线路构造（无全局状态/无协调端点/无三服务聚合语义）——CUT V1 §10 独立事务的边界保障 | 全文；§1.2 |

## 5. 错误与恢复矩阵

每行：故障 → 检测点 → 线路表现 → 对 CUT 状态的影响 → 恢复动作。标 ★ 的行对应 CUT V1 §12 恢复表的行。

| 故障 | 检测点 | 线路表现 | CUT 状态影响 | 恢复 |
|---|---|---|---|---|
| ★ 预留响应丢失/超时 | AI-PM | 无响应/超时 | 无（未提交） | AI-PM 同 `reservation_key` 重发 → PC 返回同一 UUID（协议 §8.1；CUT V1 §12 行 1 定案） |
| ★ 预留过期后才提交 | PC | 410 `RESERVATION_EXPIRED` | 无 | AI-PM 新 key 新 UUID（旧 UUID 永久弃用） |
| 预留 key 被复用于不同上下文 | PC | 409 `RESERVATION_KEY_CONFLICT` | 无 | 停用该 key；AI-PM 侧 key 管理诊断 |
| ★ 提交 ACK 丢失/超时（PC 已持久化） | 双方 | AI-PM 视角 = 结果未知 | PC 侧已 `submitted`；AI-PM 侧待确认 | AI-PM 同 UUID 同 payload 重交 → 返回既有 ACK（§8.2）；「是否已提交」唯一判定手段 |
| ★ 同 UUID 异 payload | PC | 409 `IDEMPOTENCY_CONFLICT` | 原请求保留不变 | AI-PM 内部流程处置；绝不换摘要重交 |
| 摘要不匹配（传输损坏/内容变更） | PC | 400 `PAYLOAD_DIGEST_MISMATCH` | 不持久化 | 停止重交；AI-PM 侧排查冻结完整性 |
| payload 超限 | PC | 413 `PAYLOAD_TOO_LARGE` | 不持久化 | AI-PM 侧内容策略处理；不得拆分伪造多 CUT 规避（拆分 = AI-PM 业务决策，非线路手段） |
| ★ PC 进程重启于处理中 | PC（启动恢复） | 线路无表现 | 请求保持 `submitted` | PC 从持久工作项记录恢复处理；不得重复 ACK 语义、不得超时转 `failed` |
| ★ 临时 Git/依赖失败 | PC 域内 | 线路无表现 | `submitted` 不变 | PC 内部重试恢复（CUT V1 §12 行 6）；**禁止**过早 `failed`（协议 §7 规范规则） |
| 终局性无法完成 | PC 域内判定 | 持久化 `failed` 后回调（`reason` 必填） | 终态 `failed`，不可重开 | 后续工作 = 新 Task /（需要新认知候选时）新 CUT |
| ★ 终态已持久化、回调丢失/ACK 丢失 | 双方 | PC 视角 = 投递未确认 | 终态已定，仅投递未闭环 | PC 同 UUID 同终态重发（退避 §8.3），重启后从 outbox 恢复 |
| ★ 重复回调（同 UUID 同终态） | AI-PM | 200 `recorded`（幂等） | 无变化 | 无害；PC 侧正常停发 |
| ★ 回调终态与已记录结果冲突 | AI-PM | 409 `CALLBACK_CONFLICT` | AI-PM 既有记录保留 | PC 停发 + 诊断告警（CUT V1 §9 拒收条款） |
| 回调 UUID 未知 | AI-PM | 404 `CALLBACK_UNKNOWN_REQUEST` | 无 | PC 停发 + 诊断告警 |
| ★ Task 请求响应丢失 | 双方 | 结果未知 | 无（独立于 CUT 终态） | PC 同 `(source, source_request_id)` 同内容重试 → 原 `task_ref`（§8.4） |
| ★ Task 建成但 `todo.md` 未记录 | PC | 无 | 无 | 幂等重发取回同一 `task_ref` 后修复文件；文件丢失从持久记录重建，绝不重复建 Task |
| 鉴权失败（任一方向） | 接收侧 | 401 | 无 | 换新 Service JWT（SJA-03 一次性恢复）；不得反复原凭据重试 |
| 授权/租户不许可 | 接收侧 | 403 | 无 | 配置修正；fail-closed |
| 限流 | 接收侧 | 429 + Retry-After | 无 | 按头退避 |
| 接收侧过载/维护（未持久化） | 接收侧 | 503 | 无 | 按 §8.5 退避重试；PC 提交场景必须持久化前返回 |
| 未知错误码 | 双方 | 按不可重试处理 | 无 | 原样记录上报 |

矩阵覆盖任务 §6 coverage matrix 全部要求行：正常路径（C-1/C-9/C-16）、错误路径（冲突/丢失/临时失败/长期 pending）、边界（预留过期/同 UUID 异 payload/终态不重开）、状态转换（§9.1 状态机）、权限/安全（鉴权负路径 C-18/C-19 + §6）、并发（同 CUT 重交 C-5/C-6/C-7）。

## 6. 修订提案清单（不改 CUT 基线正文）

### AMP-1（唯一正式修订提案）：CUT 基线增加「CUT payload 内容模型附录」（跨边界）

- **缺口：** CUT V1 对 payload 内部结构零定义（§14 项 3 的 schema TBD 在各边界绑定中只能覆盖信封）。但三侧域内处理都依赖 payload 携带最低限度公共字段：PC 侧需要 `cut_id`（IV-COG-REWRITE-001 §16.1.6 commit message 含完整 CUT ID、P-7 证据字段覆盖 CUT ID、协议 Task 请求 `source_cut_id` 取自它）；三侧都需要租户上下文的承载约定与来源溯源字段；KB/ProjC 读取契约同样引用 CUT ID。
- **提案：** 在 CUT 基线（`IVP-AI-PM-COGNITION-CUT-001`）增加 payload 内容模型附录（或以独立 TBD 解决轮次），最低定义：`cut_id`（CUT 唯一身份，线路格式）、租户上下文字段约定（与信封 `tenant_id` 的一致性关系）、正文内容结构、来源溯源字段（Requirement 关联、来源对话/任务引用）、payload 版本字段。**若某字段最终定在信封而非 payload（例如租户），须同步修订本契约对应字段表。**
- **负责方：** CUT 基线负责人 + Owner（协议流程：修订提案 → 评审 → 批准）。KB/ProjC 边界设计任务是共同受益方。
- **阻塞性：** 不阻塞本契约的评审与批准（线路面自洽）；**阻塞 PC 服务实现任务**（域内校验/证据/commit message 依赖该模型）。
- **依据留痕：** 本提案只新增附录、不改 §2–§11 已确认行为，符合「修订提案列出、不改基线正文」的任务硬约束。

### 边界说明（非修订提案，防评审误判）

1. **`reservation_key` 新增字段：** 依据 CUT V1 §12 行 1 的明文授权（「Retry reservation only if … defined idempotency/recovery contract」），属 §14 项 5 的 TBD 解决，不是基线变更。
2. **提交 ACK 携带当前状态（含终态重放）：** 落实 CUT V1 §6.2「duplicate submission after completion returns the existing terminal result/state」，非新增行为。
3. **`source` 枚举：** CUT V1 §11.1 已定义来源服务身份（KB/PC/ProjC）；本契约只固定 PC 字面量 `"pc"` 与 PC 边界路由，未改变基线。
4. **路由按服务分侧（`/callbacks/pc`）：** 传输绑定选择；若未来 Owner 决定统一三服务回调路由，属本契约自身的破坏性变更（升主版本），不涉及 CUT 基线。

## 7. 跨边界统一点上报（只披露，不私定）

按任务硬约束「只设计 PC 边界；KB/ProjC 边界与跨边界统一点以修订提案上报」：

1. **CUT payload 内容模型** → AMP-1（§6）；这是唯一需要 CUT 基线正文动作的点。
2. **KB/ProjC 线路绑定复用形状：** 本契约的四操作形状、幂等语义、错误封装、长期 pending 规范块可被 KB/ProjC 绑定复用；是否抽共享附录或各自绑定，归 KB/ProjC 边界任务 + Owner 决定。本契约不预设共享端点、不预设 `service` 枚举路由。
3. **ProjC 存储迁移缺口（CUT V1 §14 项 12 对 ProjC 为真）：** 如 §2 #12 披露——ProjC 遗留 `projc.document_revision.content` 在 PostgreSQL，`accepted` 契约要求 Markdown+Git；须其自身设计/迁移任务解决，与本契约无关。
4. **AI-PM 侧消费实现：** 回调接收端点、Task 请求接收、分发编排属 ai-pm 仓库任务（须独立授权）；本契约是其在 PC 边界的对接规范。

## 8. 关键设计取舍记录（评审重点）

1. **摘要方案二选一（B 胜出）：** 理由见 §2 #4 与协议 §5.6。若评审推翻为方案 A（服务族域分离），影响面 = CUT V1 §6.2 需同步修订（升为 AMP）、`payload_digest` 语义、golden vectors 集合——请评审显式核对该连锁。
2. **不定义进度/状态查询端点：** 依据 CUT V1 §7（AI-PM 不需要 processing 状态、进度属服务内部）。代价 = AI-PM 侧对长时间 `submitted` 只有「等待回调」一个手段（这是基线原意）；若评审认为运维需要只读查询，须论证其不与 §7 冲突并以修订提案处理。
3. **路由按服务分侧：** PC 边界自治最大化；代价 = 三服务三组路由，AI-PM 侧接收面需按服务分路由配置（其实现任务的配置模型 Q-5 承接）。
4. **Task 同步持久创建 vs F-06「请求成功不等于 Task 已创建」：** CUT V1 §11.1 已确认行为（首次请求创建并返回 Task ID）优先于候选稿措辞；本契约按「先持久创建后响应、200 必带 `task_ref`、无受理中态」执行，并把 F-06 句子解释为「无 `task_ref` 的成功不存在 + Task 生命周期权威在 AI-PM」（协议 §5.4 注）。此为解释性调和，评审可推翻；若 Owner 认定 F-06 原意是「受理后异步创建 + 回执」，则须为 Task 增加回调通道（本契约届时升版）。
5. **`submitted` 无时限 + 回调随时可被接受：** PC 候选 §14.5 的线路级使能；代价 = AI-PM 侧跟踪记录无自然过期（其保留策略随 AI-PM 实现任务）。
6. **规范默认数值（预留 15 min、退避 60s×2 封顶 30 min、保留 180/30 天、限额 60/min 与 200 条）：** 全部标注为「规范默认，Owner 评审可调」；无一处声称已冻结为永久值。

## 9. 残余开放项与责任方

| 开放项 | 责任方 | 阻塞面 |
|---|---|---|
| AMP-1 payload 内容模型（含 `cut_id`） | CUT 基线负责人 + Owner | PC 实现任务 |
| 服务 owner/audience 字面量（Q-1） | 部署方 + 平台 | PC 实现部署 |
| TLS/传输保护细节（Q-2） | 部署方 | 跨机部署 |
| PC 运行存储选型与回执落点（Q-4，P-9 约束） | PC 实现任务 + Owner | PC 实现 |
| AI-PM 侧接收端点与允许清单配置模型（Q-5） | AI-PM 消费实现任务 | AI-PM 侧实现 |
| 告警通道/阈值/分布式追踪（Q-6） | 部署 + 两侧实现 | 运维上线 |
| 保留期限/预留时效终值确认（Q-7） | Owner（评审关口） | 批准环节 |
| C-1…C-22 执行与 golden vectors 生产 | 两侧实现任务 | 实现验收 |
| KB/ProjC 绑定与形状统一 | 后续边界任务 + Owner | 三边界全通 |

本设计说明与协议草案为同一交付的两个面：协议记录承载规范语义，本说明承载处置理由与对照矩阵。两者冲突时以评审结论为准；评审通过前均不得作为实现依据。

## 10. 评审修订注记（2026-12-23，DEV-REVIEW-128 PASS WITH FOLLOW-UP）

独立评审（评审对象：协议 blob `eb4feeec`/设计说明 blob `33e59ed3`）结论 = PASS WITH FOLLOW-UP（F-1 MAJOR + F-2…F-8 MINOR），全部为文档级修复、不改已评审语义。控制会话按评审者处方执行 F-1…F-8（协议升 0.1.1：版本门控显式化/解析级与建模级约束拆分/错误表补 TASK_REQUEST_CONFLICT/C-23…C-25/措辞修正/ACK 未决期防双请求规范/paths_truncated 标记），并在 TBD-4/TBD-11 行同步；待同一评审者定向复核 + Owner 批准后协议方可升级状态。评审报告全文见 [DEV-REVIEW-128 复核结果](../评审/DEV-REVIEW-128-PC-CUT-线路集成契约-独立-评审-结果-2026-12-23.md)。
