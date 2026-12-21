# HCI-01 Goal-chat 1.0 Alpha 实现准备设计 V0.2

- 日期：2026-12-21
- 关联任务：DEV-TASK-114（In Review — Owner accepted V0.2 with conditions；design/documentation only）
- 状态：**OWNER-ACCEPTED DESIGN V0.2 WITH CONDITIONS — INDEPENDENT RE-REVIEW PASS WITH CONDITIONS; NO SCHEMA/API FREEZE; IMPLEMENTATION NOT AUTHORIZED**
- 适用范围：HCI-01 Goal-chat 1.0 Alpha
- 上位基线：HCI-01 Goal-chat 1.0 Alpha 设计基线 V0.1；DEV-TASK-111 架构设计 V0.1
- 源码基线：Idevance/ai-pm@82529535f1356e0e9e5e7954f738a1336a89ca5c（2026-12-21 当前默认分支最新提交核验）
- 原则：最小垂直切片、复用现有事务/认证/Worker host 机制，不复制旧 Conversation 领域，不引入通用 Job/Workflow 基础设施。

## 1. 结论摘要

本设计将 DEV-TASK-111 留下的 G-3/G-5/G-4/G-6 实现前置项收敛为一个 Alpha 设计候选：

1. **G-3：** Goal-chat 使用独立领域 schema；一个 Goal-chat 只有一个 MainConversation；Subject、Message、Execution、Context Manifest、Output 与 sender-side Handoff 记录由 Goal-chat 持有。所有同域关联优先使用 (tenant_id, goal_chat_id, id) 复合锚和复合外键。OwnerScope 的 Project/Product 二选一关系使用两个 nullable FK + CHECK，避免伪造多态 FK。
2. **G-5：** Output 的来源 Subject 与来源 Message 关系持久化且不可被普通编辑路径改写。数据库负责同租户、同 Goal-chat 的身份完整性；“源 Message 在 Output 来源 Subject 创建时可见”属于应用层 lineage 检查，不能假称由简单 FK 证明。Output 是否 retained 与 Draft/Confirmed 成熟度分离。
3. **G-4：** 继续采用 DEV-TASK-111 决定的 durable background Execution，直接由 Execution 行承担工作队列。使用 SKIP LOCKED claim + 单调递增 claim_generation + 随机 lease token hash；每个 Worker-owned transition 都以 generation、token、状态及有效 lease 作条件。所有终态/取消与最终回复采用统一锁序和事务。
4. **G-6：** Goal-chat 侧持久化稳定 handoff identity 和不可变提交快照；AI-PM 侧使用一个 Receipt aggregate 保存已受理包快照。AI-PM 以 (tenant_id, handoff_id) 唯一约束裁决并发；相同绑定/指纹返回原 Receipt，内容或绑定变化则冲突；Receipt + scope-specific audit 同事务。
5. **G-1/G-2：** 所有入口按可信 principal、auth_mode、tenant 和精确 OwnerScope 重新授权；跨 Goal-chat discovery 在数据库查询层先过滤授权与 retained eligibility，详情读取重新授权。DB/authz 错误 fail-closed，不泄露资源存在性。

**V0.2 Owner disposition（2026-12-21）：ACCEPTED WITH CONDITIONS。** Owner 的本次 “go” 接受 V0.2 设计候选，并接受独立复审报告列明的条件。V0.1 保留为历史审查对象。该接受不构成 Schema/API freeze、实现验收或 AI-PM 代码实现授权；所有实现级 DDL、并发/故障测试及其他复审条件仍须在后续独立实现 Task 中落实与验证。

## 2. 已核验架构约束

- Goal-chat 是 AI-PM 内部独立领域模块，不是独立微服务；不映射为既有 ai.conversation / ai.conversation_message。
- 一个 Goal-chat 聚合、唯一 MainConversation、唯一追加式 Message 历史；多个 Subject 用 ParentSubjectId / ForkMessageId 表达派生，不建立 Branch 实体。
- 每条用户 Message 最多一个 Execution；Execution 固定 SourceSubjectId / SourceMessageId；最终最多一条团队回复。
- 每次实际模型调用有独立、不可变 Context Manifest。
- Discussion Output 的保留与 Goal-chat 生命周期解耦；保留不代表采纳、批准或交接。
- Output 的成熟度 Draft/Confirmed 不是 privacy/visibility；retained Output 才是跨上下文可发现候选；未保留的 Subject working cognition 不进入跨上下文发现。
- Candidate Intake Receipt 与 Goal-chat Output 是不同聚合；AI-PM Core 拥有 Receipt/CUT/Task，Goal-chat 拥有讨论来源与用户选择事实。
- Goal-chat Completed/Cancelled 是终态；Worker 不得在终态后写入讨论历史。

## 3. G-3 — 最小物理持久化模型

### 3.1 Schema 与表清单

建议新建专属 schema（暂名 goal_chat），但不新增 crate 或独立服务。下表是最小候选；物理表名、列类型和索引名称仍需实现前核验并冻结。

| 表 | 核心字段/职责 | 关键约束 |
|---|---|---|
| goal_chat.goal_chat | id、tenant_id、owner_project_id、owner_product_id、status、current_subject_id、created_by、revision、时间戳 | UNIQUE(tenant_id,id)；Project/Product OwnerScope 恰好一个；两个 owner FK 均带 tenant |
| goal_chat.goal | id、tenant_id、goal_chat_id、title、description、background、expected_outcome、status（pending/confirmed）、revision、created_at、updated_at | UNIQUE(tenant_id,goal_chat_id,id)；复合 FK 到 Goal-chat；status CHECK；一个 Goal-chat 可有零到多个 Goal |
| goal_chat.main_conversation | id、tenant_id、goal_chat_id、next_sequence | UNIQUE(tenant_id,id)；UNIQUE(tenant_id,goal_chat_id)，保证一对一 |
| goal_chat.subject | id、tenant_id、goal_chat_id、parent_subject_id、fork_message_id、title、description、status | UNIQUE(tenant_id,goal_chat_id,id)；parent/fork 同时为空或同时非空；parent FK 同 Goal-chat |
| goal_chat.message | id、tenant_id、goal_chat_id、conversation_id、subject_id、sequence、speaker/kind、content、metadata、actor_principal_id、client_submission_id、request_payload_fingerprint、created_at、execution_id? | 同域复合 FK；UNIQUE(tenant_id,conversation_id,sequence)；用户消息 submission ID NOT NULL 且部分唯一；每个 execution 最多一条 team_reply 部分唯一索引 |
| goal_chat.execution | id、tenant_id、goal_chat_id、conversation_id、source_subject_id、source_message_id、status、claim_generation、lease_token_hash、lease_owner、lease_expires_at、attempt_count、failure fields、timestamps | 一条源用户 Message 至多一条 Execution；租约状态 CHECK；同域复合 FK |
| goal_chat.context_manifest | id、tenant_id、goal_chat_id、execution_id、call_no、provider/model identity、manifest JSON、fingerprint、created_at | UNIQUE(tenant_id,execution_id,call_no)；追加式/不可变 |
| goal_chat.output | id、tenant_id、goal_chat_id、source_subject_id、title、content/summary、maturity、retained_at、revision、timestamps | 同 Goal-chat Subject FK；只持久化用户明确保留的 Output |
| goal_chat.output_source | output_id、tenant_id、goal_chat_id、source_message_id、ordinal | 同 Goal-chat Message FK；来源关系创建后不可被普通内容编辑修改 |
| goal_chat.handoff | id、tenant_id、goal_chat_id、handoff_id、actor、exact OwnerScope snapshot、contract_version、fingerprint、immutable package snapshot、state、receipt_id?、timestamps | UNIQUE(tenant_id,handoff_id)；仅 Completed Goal-chat 可创建；重试只能复用原快照 |

不单独建立 Branch、通用 Job、Outbox、CandidatePackage aggregate 或 ModelExecution 通用平台。Goal 是 Goal-chat 内部的轻量子实体，不扩展为正式 Product/Project Goal。Context Manifest 直接记录每次模型调用的不可变输入事实；Handoff 是 Goal-chat 侧提交/恢复记录，AI-PM Receipt 是接收侧权威受理记录。

### 3.2 OwnerScope 物理绑定

Goal-chat 只有一个 OwnerScope，且只允许 Project 或 Product 二选一。推荐：

- owner_project_id UUID NULL
- owner_product_id UUID NULL
- CHECK ((owner_project_id IS NOT NULL) <> (owner_product_id IS NOT NULL))
- FOREIGN KEY (tenant_id, owner_project_id) REFERENCES core.project(tenant_id,id)
- FOREIGN KEY (tenant_id, owner_product_id) REFERENCES core.product(tenant_id,id)

当前 AI-PM 已有 core.project(tenant_id,id) 复合唯一锚，以及 migration 0063 建立的 core.product(tenant_id,id) 复合唯一锚。此设计可以由 DB 拒绝跨租户 OwnerScope 引用，不使用 owner_scope_kind + owner_scope_id 的裸多态引用。

Goal-chat 的 Product/Project 归属不意味着关联 Project 可自动读写；Work Scope 与 OwnerScope 分离。关联 Project 的授权逐个复用权威 Project 可见性规则。

### 3.3 同域 FK 与一致性锚

所有 Goal-chat 子表优先声明 UNIQUE(tenant_id, goal_chat_id, id)，引用时使用完整三元组：

- Goal → Goal-chat：(tenant_id, goal_chat_id)。
- GoalChat.current_subject_id → Subject：复合 FK (tenant_id, id, current_subject_id) REFERENCES Subject(tenant_id, goal_chat_id, id)，禁止跨 tenant/GoalChat 指针。
- Subject → Goal-chat：(tenant_id, goal_chat_id)。
- Subject.ParentSubject → 同 Goal-chat Subject：(tenant_id, goal_chat_id, parent_subject_id)。
- Message → MainConversation / Subject：必须同时匹配 tenant 与 Goal-chat。
- Execution → SourceSubject / SourceMessage / MainConversation：必须同时匹配 tenant 与 Goal-chat。
- Output → SourceSubject；OutputSource → SourceMessage：必须同时匹配 tenant 与 Goal-chat。
- ContextManifest → Execution：必须同时匹配 tenant 与 Goal-chat。

GoalChat.current_subject_id 在 GoalChat 创建事务中允许暂时为空，但必须在事务提交前指向同域 Root Subject；因此该列可空仅用于事务内初始化阶段，提交后的业务约束为非空。若使用 DEFERRABLE FK，必须确认目标 PostgreSQL 约束定义支持该提交时检查；否则在插入 Root Subject 后立即更新指针。

ForkMessage 的 FK 可以保证 Message 属于同一 Goal-chat，但不能单靠 FK 证明它处于 ParentSubject 当时可见的祖先 lineage；创建 Subject 时必须在事务中按服务端 lineage 规则验证 ForkMessage 可见。不要使用会错误限制 ForkMessage 只能来自 ParentSubject 直接发言的过窄 FK。

### 3.4 Message 顺序、提交幂等与原子接受

每个客户端提交必须携带稳定的 client_submission_id（UUID）；同一次逻辑提交的网络重试必须复用该 ID。对用户消息，client_submission_id、actor_principal_id 与 request_payload_fingerprint 均为 NOT NULL；非用户消息不携带 client_submission_id。数据库建立部分唯一索引 UNIQUE(tenant_id, conversation_id, client_submission_id) WHERE message_kind='user'。request_payload_fingerprint 是对规范化提交语义计算的稳定摘要，至少绑定 message content、subject_id、message kind、客户端提交的所有影响执行语义的 metadata/attachment references，以及请求契约版本；actor_principal_id 作为独立绑定字段比较，不由 fingerprint 代替。算法/序列化库留待实现级确定。

事务流程：

1. API 先按当前可信 principal 与 Goal-chat OwnerScope 重新授权，然后开始事务，按 §3.7 锁定 Goal-chat → MainConversation。
2. 在分配 sequence 前，按 tenant + conversation + client_submission_id 查找已有用户 Message。
3. 若已存在且 actor_principal_id、subject_id、message kind、request_payload_fingerprint 完全一致，返回该 Message 及其唯一 Execution；不得递增 sequence 或重复写入。
4. 若已存在但任何绑定/内容不同，返回 Conflict；不得覆盖原记录或泄露未授权对象详情。
5. 若不存在，对 next_sequence 原子递增，插入 user Message 与唯一 queued Execution，并绑定相同 source IDs。
6. 同事务提交；任一步失败全部回滚。提交结果未知时客户端必须使用原 client_submission_id 和完全相同请求重试。

UNIQUE(tenant_id, conversation_id, sequence) 与用户消息的 submission ID 部分唯一索引是数据库最终防线。每个 source user Message 通过 UNIQUE(tenant_id, goal_chat_id, source_message_id) 最多创建一个 Execution。由于所有提交先锁定同一 GoalChat/MainConversation 后再检查幂等键，应用层串行化与唯一约束共同处理并发重试；唯一约束冲突时回滚并在新事务中读取胜者、比较完整绑定，不得仅靠先查后插。若 replay 时已存在 Message 却缺少对应 Execution，视为持久化完整性故障并 fail closed，不得自动创建第二条 Message 或猜测补建 Execution。

### 3.5 Execution 与最终回复唯一性

Execution 状态只使用基线既定五态：queued / running / completed / failed / cancelled。

推荐关键字段：

- claim_generation BIGINT NOT NULL DEFAULT 0 CHECK (claim_generation >= 0)
- lease_token_hash TEXT NULL（只存随机 token 的 SHA-256；明文不落库/日志）
- lease_owner TEXT NULL（诊断归因，不是凭证）
- lease_expires_at TIMESTAMPTZ NULL
- attempt_count INTEGER NOT NULL DEFAULT 0
- failure_code TEXT NULL、failure_detail TEXT NULL

CHECK 至少要求 running 必须持有 token hash 与 lease expiry；非 running 终态不得保留有效租约字段。claim generation 每次成功领取/重领递增。完成消息通过 message.execution_id 反向关联 Execution，并建部分唯一索引：对 execution_id 非空且 message_kind='team_reply' 的行建立 UNIQUE(execution_id)。另对 Execution 的 source_message 建唯一约束，避免同一用户 Message 被创建两个 Execution。Completed 必须与最终 team_reply 插入同一事务提交；DB 唯一约束负责“至多一条”，应用事务负责“Completed 必须有最终回复”。Alpha 不需要为此引入第二个 job entity。

### 3.6 Context Manifest 与 Output provenance

- 每次实际 provider 调用新增一条 Context Manifest，记录 provider/model、call_no、输入消息/Output 引用及顺序、转换/裁剪摘要、fingerprint 和时间。
- Manifest 写入后不可被 UPDATE 覆盖；重试产生新的 call_no/manifest，不伪装成同一次模型调用。
- Output 只在用户明确要求保留/确认后持久化；retained_at 表示保留事实。Draft/Confirmed 是成熟度字段，不表示权限级别。
- Output 的 source_subject_id 固定 Output 的来源上下文；output_source 保存相关源 Message 引用。内容编辑只更新内容与 revision，不更新来源 Subject/Message 关系。
- 若形成实质不同的新综合成果，用户明确要求保留时创建新 Output 并记录引用来源；不覆盖旧 Output。
- Output provenance source rows 建议由应用写路径禁止 UPDATE/DELETE；若后续证明需要更强数据库守卫，再单独选择触发器，不把所有 Output 内容编辑都变成全表不可变。
- 创建 Output 时必须验证每条 source Message 属于同一 Goal-chat，且在 source Subject 的可见 lineage 内；数据库复合 FK 只能保证同 Goal-chat，lineage 可见性必须由应用层执行。

### 3.7 事务锁序与初始化完整性

为避免 Goal-chat 生命周期与 Worker 终态写入竞态，Alpha 固定单一锁序：

**GoalChat row → MainConversation row（需要时）→ Execution row → Output/Handoff child rows。**

- 创建 Goal-chat：一个事务内插入 GoalChat（current_subject_id 暂空，仅事务内中间态）、唯一 MainConversation、唯一 Root Subject，最后更新 current_subject_id；复合 FK 为 DEFERRABLE INITIALLY DEFERRED 或在 Root Subject 插入后更新指针，事务提交时必须通过 FK。创建事务提交前必须存在且仅存在一个 MainConversation 和一个 Root Subject。Root Subject 使用 partial unique index 保证每个 GoalChat 至多一个 root；“至少一个 MainConversation + Root Subject”由唯一创建事务保证，不能声称由普通 FK 单独保证。
- GoalChat.current_subject_id 使用复合 FK (tenant_id, id, current_subject_id) → Subject(tenant_id, goal_chat_id, id)，禁止跨 tenant/GoalChat 指针。
- 接受用户 Message + Execution：锁 GoalChat → MainConversation → 幂等查找/序号分配/插入。
- Worker heartbeat/finalize/fail：锁 GoalChat → Execution；任何路径不得先持有 Execution 行锁再请求 GoalChat 行锁。
- 用户 Completed/Cancelled：锁 GoalChat → 对 queued/running Execution 按稳定 ID 顺序逐行锁定并终态化/清租约；不得反向先锁 Execution 再锁 GoalChat。
- Worker finalize 先锁 GoalChat 并确认 Active，再锁 Execution 并验证 claim generation/token/state/lease；同事务追加 team reply + Completed。
- Cancel/Complete 与 Worker finalize 因相同锁序线性化：先成功提交的一方决定结果；终态后迟到 Worker 影响零行。

### 3.8 Goal 持久化与更新语义

Goal 是 Goal-chat 内部子实体，字段严格对应 HCI-01 基线：Title、Description、Background、Expected Outcome、Status；前四项允许为空，Status 仅 Pending / Confirmed。每个 Goal 属于且只属于一个 GoalChat；一个 GoalChat 可有零到多个 Goal。Goal 由用户明确确认后变为 Confirmed；LLM 只能提出或修改建议。用户修改任何已确认 Goal 字段时，同一事务将 Status 重置为 Pending 并递增 revision；普通对话认可不触发确认。Goal 不增加 Scope、Acceptance Criteria、Requirement 或 Task 字段。排序不作为 Alpha 语义要求，列表可按 created_at/id 稳定排序。

## 4. G-5 — Output provenance 与可见性

### 4.1 物理与逻辑边界

| 规则 | 数据库保证 | 应用层保证 |
|---|---|---|
| Output 与 Goal-chat 同租户 | 复合 FK | — |
| Output 来源 Subject 属于同一 Goal-chat | 复合 FK | — |
| Source Message 属于同一 Goal-chat | 复合 FK | — |
| Source Message 当时对 source Subject 可见 | 无法由普通 FK 完整表达 | 创建时执行 lineage/fork visibility predicate |
| 编辑 Output 不改 provenance | provenance 关系独立存储；无普通更新 API | update command 不接受 source fields；revision 只改内容字段 |
| retained eligibility | retained_at IS NOT NULL | 未保留的临时 cognition 不可跨上下文发现 |
| maturity | draft/confirmed CHECK | 不将成熟度解释为 privacy/authorization |

### 4.2 可见性规则

- Subject Workspace 默认列出当前 Subject 自身形成的 retained Outputs；其他 Subject 的 Output 只有经明确引用/提供后才进入当前 Subject 的可用范围。
- 跨 Subject 默认按既定 Public Output 规则发现；跨 Goal-chat 还必须检查 source OwnerScope 权限。
- discovery 查询必须先应用 tenant + exact OwnerScope authorization + retained eligibility，再返回最小 metadata；不得全局检索后由 LLM 过滤。
- 用户只说“找一下”时只返回匹配必要的标题/摘要/来源；详情读取必须再次授权。
- Draft/Confirmed 不构成隐私等级；Alpha 不增加 Output visibility enum、ACL 或全局知识库。
- 不可见、已删除、tenant 不匹配、unsupported channel、授权/DB 错误均 fail-closed；对外统一不泄露受限对象是否存在。

## 5. G-4 — Durable Execution 实现前置契约

### 5.1 状态转换候选

| From | Event | To | 条件 |
|---|---|---|---|
| queued | claim | running | 原子 claim；generation + 1；签发新 token hash 与 lease |
| running | heartbeat | running | 当前 generation/token 有效且 lease 尚未过期；延长 lease |
| running | success | completed | 当前 claim 有效；Goal-chat Active；final reply + Completed 同事务 |
| running | retryable failure | queued | 当前 claim 有效；按分类退避；清租约 |
| running | terminal failure | failed | 当前 claim 有效；记录稳定 failure code；清租约 |
| queued/running | user cancel / Goal-chat terminal | cancelled | Goal-chat 生命周期事务；递增 generation 或清除 token，使旧 worker fencing |
| expired running | reclaim | running | 新 claim generation + 新 token；旧 Worker 从此不可写 |

不提供 Completed/Failed/Cancelled 回到 queued 的状态边；用户需要继续探索时创建新 Goal-chat。是否允许对 Failed 进行人工显式 retry，需遵守 HCI-01 lifecycle 与 Execution 语义；Alpha 可先提供独立 retry command，但必须创建新 attempt/claim generation 并保留原失败记录，不得静默复活旧 token。

### 5.2 Claim 与 fencing

- **不得先锁 Execution 再锁 GoalChat。** Worker 先执行不持锁的候选 ID 预扫描（只读取 queued / lease expired running 的 ID，按稳定顺序限量）；候选预扫描不构成 claim。
- 对每个候选 ID 开启独立事务：先 SELECT 对应 GoalChat FOR UPDATE；若不存在或非 Active 则跳过；再 SELECT 该 Execution（限定 id + tenant_id + goal_chat_id）FOR UPDATE SKIP LOCKED；重新检查状态仍为 queued 或 lease_expires_at <= database clock、GoalChat 仍 Active。
- 只有复验成功才更新 status=running、claim_generation=claim_generation+1、写入新 token hash/owner/expiry/attempt_count。事务提交后才把明文 token 交给 Worker。复验失败、SKIP LOCKED 未取得或条件更新零行均回滚/跳过，不得把预扫描结果当作已领取。
- 预扫描可返回同一 GoalChat 的多个候选；GoalChat 行锁会自然串行化同一聚合的 claim。claim transaction 不得跨候选持有多个 GoalChat 锁。
- 每个 worker-owned UPDATE 均须在持有 GoalChat → Execution 行锁后，再包含 id + status='running' + claim_generation + lease_token_hash + lease_expires_at > database clock；完成还需确认 Goal-chat 仍 Active。所有时间判断使用数据库时钟，不使用 Worker 本地时钟。
- Worker ID/lease_owner 只用于日志和归因，不作为授权凭证。
- heartbeat 只延长 lease，不代表业务进展；必须验证当前 lease 未过期，防止旧 worker 在 lease 过期后复活。
- generation 和随机 token 双重校验；token 明文仅在 claim 返回时交给当前 worker，禁止写日志或数据库。
- 现有 integration.job 的 claim 是原子 claim/reclaim 样板，但 complete/fail 只按 Job ID 更新，不具备 owner/generation fencing；禁止照搬其完成/失败路径。
- 现有 delivery.task_run 的 generation + token hash + expiry 校验是更合适的 fencing 参考，但其 Task/Run 业务状态、执行端协议与锁序不复用。

### 5.3 Timeout、lease 与 provider 调用

- OpenAI-compatible adapter 的 whole-request timeout 由调用者提供；provider timeout 不是一个可无条件假定的固定常量。
- Goal-chat 在解析出实际 provider/model 后读取有效 timeout，设计时确定 lease_duration / heartbeat cadence；必须证明 timeout + safety margin 小于 lease，或启用 fenced heartbeat。
- 推荐固定周期 fenced heartbeat，周期明显小于 lease；若 heartbeat 失败/lease 已过期，当前 Worker 必须停止所有数据库写入，不能续活旧 claim。
- 模型调用属于外部副作用。provider 已成功但 DB final transaction 前 Worker 崩溃时，恢复可能再次调用 provider。Alpha 只承诺 **at-most-one persisted final team reply**，不承诺 exactly-once provider invocation 或 billing。
- 持久化 call attempt / provider / model / timeout / outcome category / manifest identity；不要记录 secret 或完整敏感凭据。

### 5.4 Retry 与失败分类

| 类别 | 例子 | 处理 |
|---|---|---|
| Pre-call transient | DB 暂时不可用、provider endpoint 未发出请求前连接失败 | 可退避重试 |
| Provider definitive rejection | 明确 4xx / 配置错误 / 无授权模型 | terminal Failed 或人工修复后显式 retry；不做盲目指数重试 |
| Provider transient response | 明确 timeout/5xx | 根据 adapter 结果分类；可能已产生费用，重试会再次调用 |
| Post-provider uncertain | provider 可能已成功，但 Worker 在 final DB commit 前崩溃/断连 | 标记/推导 outcome unknown；不宣称 exactly-once；允许受控重新调用，但最终回复仍唯一 |
| Stale claim | generation/token 不匹配或 lease expired | 旧 Worker 零行更新；不得重试旧写操作 |
| Cancellation | Goal-chat Completed/Cancelled 或用户取消 | 清除/递增 fencing；不保证远端 provider 已停止或不计费 |

### 5.5 Worker 激活与取消

- 在现有 ai-pm-worker 内增加专属 Goal-chat loop；不创建新 binary、broker、generic job framework 或 outbox。
- 新增专属显式配置开关，例如 AI_PM_GOAL_CHAT_EXECUTION=off|on，缺省、空值、拼写错误均视为 off；日志清楚记录解析结果。
- Worker loop 即使进程启动也不得在开关 off 时 claim 或调用模型。
- Goal-chat Completed/Cancelled 时在 GoalChat 锁保护下终态化 queued/running Execution，并使 claim generation/token 失效。
- provider 远端取消/费用停止不作保证；系统只保证取消后的 DB 写入 fencing 和讨论历史不被迟到回复污染。

### 5.6 Model role

- 复用现有 Team LLM catalog 的严格解析路径（Project override → Team role policy → Team general fallback）；不静默回退 Fake。
- Goal-chat 定义专属 orchestration role key；不得复用 general 或把既有 analysis role 直接当作 Team Lead orchestration role。
- Product-scoped Goal-chat 的模型解析必须明确其 Team/tenant context；若当前 resolver 仅支持 Project 参数，则设计一个最小的 Team-scoped resolver 调用/上下文映射，不伪造 Project ID。
- model role key、Product scope resolver 适配、provider timeout 读取方式在实现前需与现有 catalog 源码再做针对性 review。

## 6. G-6 — Candidate Handoff / Receipt 契约

### 6.1 权威与聚合

- Goal-chat 持有：用户选择事实、稳定 handoff_id、来源 Goal-chat/Subject/Output/Message provenance、sender-side immutable package snapshot、提交结果状态。
- AI-PM Candidate Intake 持有：durable Receipt、不可变受理 package snapshot、受理 actor/scope/tenant/fingerprint/audit。
- AI-PM Core 持有正式 CUT 身份、生命周期、用户确认、冻结、分发及 Task 创建权威。
- Alpha 的 AI-PM 侧只建立一个 Receipt aggregate；不把 CandidatePackage 和 Receipt 拆成两个独立生命周期对象。

### 6.2 AI-PM Receipt 最小字段

按 DEV-TASK-104 / Protocol Draft 0.2.7，语义字段：

- receipt_id（AI-PM 生成）
- tenant_id
- handoff_id（Goal-chat 生成、首次发送前持久化）
- source_goal_chat_id
- owner_scope_kind + exact owner_scope_id（Project 或 Product）
- actor_principal_id（服务端认证上下文解析）
- submit_operation
- contract_version
- content_fingerprint
- package_payload（不可变、已接受材料包快照，含 selected outcomes / candidate materials / provenance / selection evidence reference）
- accepted_at

AI-PM 侧推荐一个记录承载 aggregate 和 JSONB package payload；如因包大小/数据库约束拆分，拆分部分仍同聚合、同事务，不形成独立生命周期。

### 6.3 幂等与冲突

- DB 唯一约束：UNIQUE(tenant_id,handoff_id)；这是并发首次提交的最终仲裁，不可用应用层先查后写代替。
- 相同 handoff_id + 完全相同的 tenant/source Goal-chat/actor/exact OwnerScope/submit_operation/contract_version/fingerprint：返回原 receipt_id 和 accepted_at，不更新原包、不重复审计“新受理”。
- 同一 tenant + handoff_id 但任何绑定/指纹变化：Conflict；原记录不可覆盖、不可重新绑定。
- 并发首次提交由唯一约束决定胜者；失败方重新读取胜者并比较完整绑定；读取不到胜者或事务结果未知时返回 retryable/outcome-unknown，不能伪报成功。
- 跨 tenant 相同 handoff_id 不可互相读取或复用。
- Goal-chat 侧重试必须复用已持久化的 handoff_id 与完全相同的 immutable package snapshot；任何用户内容变化创建新 handoff_id。
- 已有 Receipt 的重放读取也要重新检查当前权限，幂等不能成为访问授权 token。

### 6.4 原子受理与审计

一次 AI-PM Receipt acceptance transaction 包含：

1. 从认证适配器取得可信 actor/auth_mode；执行 require_human_decision_context（interactive/off 且 DB principal kind=human）。
2. 解析 exact Project 或 Product OwnerScope、tenant、owning Team；重新验证 active human owning-Team membership 和资源生命周期状态。
3. 锁定 scope / membership / principal 的必要行或采用等效并发隔离策略，避免资格撤销与受理之间出现 TOCTOU。
4. 计算/验证 canonical fingerprint，检查 tenant-scoped handoff unique identity。
5. 插入 Receipt aggregate + immutable package snapshot。
6. 写 scope-specific audit。
7. commit 成功后才返回 Receipt。

审计路径不可混用：

- Project：governance.audit_log / pm_write::append_audit，必须在同一事务中。
- Product：governance.tenant_audit_log / Product module audit helper，必须在同一事务中。
- 不得为 Product 伪造 Project anchor；审计仅存必要身份/范围/fingerprint，不复制完整候选包。

### 6.5 Sender / receiver recovery

Goal-chat sender-side handoff record 建议保存 prepared / outcome_unknown / accepted 状态：

- 首次发送前先持久化 handoff_id、完整 immutable package snapshot 与 fingerprint。
- 发出请求后无成功回执：保持 outcome_unknown。
- 收到已提交 Receipt：写入 receipt_id，转 accepted。
- 重试只使用同一 handoff_id + 同一 snapshot；任何用户内容变化创建新 handoff。
- 不增加单独状态查询 API 作为 Alpha 前置条件；相同请求重试即可恢复 Receipt。

## 7. G-1/G-2 — 授权与验收矩阵

### 7.1 每个入口的授权规则

| 入口/操作 | 必须验证 |
|---|---|
| Goal-chat list/detail | tenant + trusted human auth_mode + exact OwnerScope owning-Team active human membership；不可见统一不泄露 |
| Goal-chat create | trusted human + exact Project/Product scope 存在、同 tenant、可读/可创建；Product/Project 状态允许 |
| Subject list/create/fork/switch | Goal-chat OwnerScope 当前授权；fork message 属于 parent 当时可见 lineage |
| Message append | trusted human + Goal-chat Active + 当前 Subject 属于 Goal-chat；Message 与 Execution 原子提交 |
| Execution status/detail | 当前仍有权读取该 Goal-chat；不因持有 execution_id 而自动授权 |
| Goal/Subject decisions | 只有用户可信交互入口能确认/取消/切换等重要决策；LLM proposal 不等于用户决定 |
| Output create/edit/retain | 当前 Goal-chat/Subject 授权；retention 是明确用户动作；编辑不得更换 provenance |
| Cross-Goal-chat discover | 先按 source OwnerScope 授权和 retained eligibility 过滤，再做 metadata match |
| Cross-Goal-chat detail | 详情读取时重新授权；reference 不是 authorization token |
| Candidate Handoff | Goal-chat Completed + 用户明确选材/授权；AI-PM 再独立检查 actor + exact OwnerScope + tenant + fingerprint |
| Worker transition | 不使用 UI 当前 Subject；只按持久化 source IDs；每个 worker write 检查当前 generation/token/lease/state |

用户请求只授权本次发现/读取目的，不产生未来 blanket access。机器/服务通道不得仅因 token 解析到 human principal 而继承 TrustedHuman；auth_mode 是服务端事实源。

### 7.2 安全验收场景（实现 Task 必须覆盖）

| ID | 场景 | 预期 |
|---|---|---|
| AUTH-01 | TrustedHuman、active owning-Team human member、同 tenant | 按 exact OwnerScope 允许 |
| AUTH-02 | API key/client credential/service/unknown channel | 不继承 Team-wide TrustedHuman；无显式授权则拒绝 |
| AUTH-03 | principal kind 非 human 或 is_active=false | 拒绝 |
| AUTH-04 | Team membership 不存在/已撤销 | 拒绝；不泄露资源存在性 |
| AUTH-05 | Project/Product tenant 不匹配 | DB FK 拒绝写入；读面统一不可见 |
| AUTH-06 | Project deleted / Product 非可用生命周期状态 | fail closed |
| AUTH-07 | authz query / DB 发生错误 | 不返回部分结果、不回退开放访问 |
| OUT-01 | 非 retained Output 被跨 Goal-chat discover | 不出现 |
| OUT-02 | retained Output 来源 scope 当前无权访问 | 不出现标题/摘要/存在性 |
| OUT-03 | discover 通过后 OwnerScope membership 被撤销，再读详情 | detail recheck 拒绝 |
| OUT-04 | 只请求“找一下” | 仅返回最小 metadata，不读取完整正文 |
| OUT-05 | 跨 Subject Output 的来源 Message 不在 source Subject lineage | Output 创建拒绝 |
| OUT-06 | Output 编辑尝试改 source Subject/source Message | 拒绝；provenance 保持不变 |
| AUTH-08 | Handoff receipt replay，但 actor 当前资格已撤销 | 不泄露 package/receipt 内容；新 acceptance 不允许 |
| AUTH-09 | Product OwnerScope 使用 Project audit helper 或伪造 Project ID | 设计/测试禁止；必须走 Product tenant audit |
| AUTH-10 | tenant / deleted resource / unsupported channel / DB error 的多种失败 | 外部响应不区分受限资源是否存在 |

## 8. 实现垂直切片与依赖顺序

1. **G-3 schema + aggregate transaction foundation**：GoalChat/Conversation/Subject/Message 的 tenant-composite identity、sequence、fork lineage。完成后再开放 Message API。
2. **G-4 Execution**：Execution row claim/fencing/heartbeat/retry/final append；worker gate 保持 off；先完成测试与 preflight，再由单独授权决定是否激活。
3. **Goal/Workspace/Outputs**：按 HCI baseline 增量完成 Goal、Subject Workspace、Output retention 与 provenance。
4. **G-1/G-2 authorization enforcement**：每个 query/command 的 owner scope 授权与 fail-closed tests 必须先于跨 Goal-chat discovery。
5. **Cross-context discovery**：只对 retained Outputs，查询先授权、详情重验。
6. **G-6 Candidate Intake**：Goal-chat sender handoff + AI-PM single Receipt aggregate + scope-specific audit；需与 Candidate Intake Protocol Draft 0.2.7 一起做物理绑定/事务审查。
7. CUT/Task 生命周期继续留在 AI-PM Core，不在 Goal-chat 里复制。

## 9. 未决项与实施前必须再确认的内容

1. schema 名、精确表/列名、UUID/sequence 类型、索引命名及 migration 编号。
2. main_conversation.next_sequence 与 GoalChat lifecycle 锁的实际 SQL / 锁顺序、API idempotency key 的精确格式。
3. OwnerScope Product/Project 生命周期状态与读取/创建资格在所有入口的具体 predicate。
4. Execution provider timeout、lease duration、heartbeat cadence、max attempts/backoff 和失败码枚举。
5. Goal-chat role key 及 Product-scoped Team LLM resolver 的最小映射。
6. Context Manifest 的 canonical serialization / fingerprint / payload size。
7. Output source rows 的 immutability guard 形式；Output retention 与数据删除/审计保留策略。
8. Candidate Intake canonical fingerprint algorithm、max package size、retention、事务 isolation/locking、error envelope。
9. Project/Product audit helper 在真实调用路径中参与传入 transaction 的具体绑定和并发资格锁。
10. 是否允许 Failed Execution 的用户显式 retry，以及是否复用原 Execution 或创建独立 retry identity；不得静默重开终态。

以上是实现设计细节，不构成对 Owner 已接受语义的变更。若实现发现必须改变 OwnerScope、Public Output、CUT/Task 权威或 Goal-chat lifecycle，停止并请求 Owner 决策。

## 10. 源码事实与设计建议的区分

- **已验证事实：** 当前 AI-PM 默认分支最新提交与 DEV-TASK-111 源码观察提交一致；Project 与 Product tenant composite anchors 已存在；Team membership 与 Project/Product 授权规则已存在；integration.job completion/fail 缺 claim fencing；delivery.task_run 有 generation/token hash/lease validation pattern；现有 AI-PM 没有 Candidate Intake receipt/package implementation；旧 intake tables 已退役；Team LLM catalog 与现有 worker loop 可作为宿主/解析模式参考。
- **本设计建议：** 新 goal_chat schema/table layout、GoalChat row lock order、Goal-chat Execution claim SQL、sender-side handoff row、AI-PM Receipt physical mapping、manifest/output provenance immutable write rules。
- **未验证/未冻结：** 所有新 Goal-chat schema/API/DTO/migration、Goal-chat runtime behavior、Candidate Intake receipt implementation、canonical fingerprint、完整事务/并发实现和 tests。

## 11. 授权边界

本设计仅用于 DEV-TASK-114 的只读源码核验与 dev-ai-om 文档工作。它不授权：

- 修改 Idevance/ai-pm 源码、migration、schema、API/DTO、测试、配置或运行时；
- 创建或应用数据库 migration，操作共享/生产数据库；
- 启动 Goal-chat worker、调用 LLM/provider 或产生计费；
- 创建代码分支/PR、merge、release、deployment；
- 将本候选视为 Owner acceptance、schema/API freeze 或实现 Task 授权。

后续实现必须另立实现 Task，并取得明确 Owner 授权。

## 12. 版本记录

| 日期 | 版本 | 变更 |
|---|---|---|
| 2026-12-21 | V0.1 | 首次形成 G-3/G-5/G-4/G-6 实现准备设计候选；补充 G-1/G-2 实现验收矩阵；基于 AI-PM 当前源码只读核验。 |


## 12. Review status correction — 2026-12-21

Owner acceptance with conditions was recorded in DEV-TASK-114. The independent adversarial review is recorded at `result/DEV-TASK-114/独立对抗性审查-2026-12-21.md` and returned **FAIL WITH CONDITIONS** (3 P1, 2 P2). This V0.1 remains unchanged as the historical review target; remediation is to be made in a new V0.2 candidate. No implementation is authorized.


## 12. V0.2 修订记录

- F-114-01：新增 goal_chat.goal 最小持久化表与五字段、Pending/Confirmed 更新语义。
- F-114-02：Message 增加稳定 client_submission_id 与 request_payload_fingerprint；定义唯一约束、同 payload replay、不同 payload conflict、未知 commit 恢复和序号分配顺序。
- F-114-03：Worker claim 改为无锁候选预扫描，再按 GoalChat → Execution 顺序加锁并重新验证；明确取消/终态路径锁定顺序及数据库时钟条件。
- F-114-04：current_subject_id 增加同 tenant/GoalChat 复合 FK；GoalChat 创建事务原子创建 MainConversation 与 Root Subject，并说明数据库至多一个与事务保证至少一个的边界。
- F-114-05：V0.2 文件状态不再沿用 V0.1 的审批措辞；明确 V0.1 Owner acceptance 不自动扩展为 V0.2 acceptance，且复审前无 schema/API freeze 或实现授权。

**本版本仍是待复审设计候选。** 修订文字解决的是设计表达缺口，不等于数据库 DDL、并发测试或运行时证据。复审必须逐项验证上述约束是否完整、可实现且不与现有 migration/事务惯例冲突。### 3.4 Message 顺序、提交幂等与原子接受

每个客户端提交必须携带稳定的 client_submission_id（UUID）；同一次逻辑提交的网络重试必须复用该 ID。Message 增加 client_submission_id 与 request_payload_fingerprint。数据库建立 UNIQUE(tenant_id, conversation_id, client_submission_id)，并对 fingerprint、subject_id、speaker/kind 等参与语义绑定的字段执行一致性比较。

事务流程：

1. API 开始事务，按 §3.7 锁定 Goal-chat → MainConversation。
2. 在分配 sequence 前，按 tenant + conversation + client_submission_id 查找已有 Message。
3. 若已存在且 subject、speaker/kind、规范化 payload fingerprint 完全一致，返回该 Message 及其唯一 Execution；不得递增 sequence 或重复写入。
4. 若已存在但任何绑定/内容不同，返回 Conflict；不得覆盖原记录。
5. 若不存在，对 next_sequence 原子递增，插入 Message 与唯一 queued Execution，并绑定相同 source IDs。
6. 同事务提交；任一步失败全部回滚。

UNIQUE(tenant_id, conversation_id, sequence) 与 UNIQUE(tenant_id, conversation_id, client_submission_id) 是数据库最终防线；sequence 不依赖时间戳或随机 ID。每个 source user Message 通过 UNIQUE(tenant_id, goal_chat_id, source_message_id) 最多创建一个 Execution。由于所有提交先锁定同一 GoalChat/MainConversation 后再检查幂等键，应用层串行化与唯一约束共同处理并发重试；唯一约束冲突时回滚并在新事务中读取胜者、比较完整绑定，不得仅靠先查后插。

### 3.5 Execution 与最终回复唯一性

Execution 状态只使用基线既定五态：queued / running / completed / failed / cancelled。

推荐关键字段：

- claim_generation BIGINT NOT NULL DEFAULT 0 CHECK (claim_generation >= 0)
- lease_token_hash TEXT NULL（只存随机 token 的 SHA-256；明文不落库/日志）
- lease_owner TEXT NULL（诊断归因，不是凭证）
- lease_expires_at TIMESTAMPTZ NULL
- attempt_count INTEGER NOT NULL DEFAULT 0
- failure_code TEXT NULL、failure_detail TEXT NULL

CHECK 至少要求 running 必须持有 token hash 与 lease expiry；非 running 终态不得保留有效租约字段。claim generation 每次成功领取/重领递增。完成消息通过 message.execution_id 反向关联 Execution，并建部分唯一索引：对 execution_id 非空且 message_kind='team_reply' 的行建立 UNIQUE(execution_id)。另对 Execution 的 source_message 建唯一约束，避免同一用户 Message 被创建两个 Execution。Completed 必须与最终 team_reply 插入同一事务提交；DB 唯一约束负责“至多一条”，应用事务负责“Completed 必须有最终回复”。Alpha 不需要为此引入第二个 job entity。

### 3.6 Context Manifest 与 Output provenance

- 每次实际 provider 调用新增一条 Context Manifest，记录 provider/model、call_no、输入消息/Output 引用及顺序、转换/裁剪摘要、fingerprint 和时间。
- Manifest 写入后不可被 UPDATE 覆盖；重试产生新的 call_no/manifest，不伪装成同一次模型调用。
- Output 只在用户明确要求保留/确认后持久化；retained_at 表示保留事实。Draft/Confirmed 是成熟度字段，不表示权限级别。
- Output 的 source_subject_id 固定 Output 的来源上下文；output_source 保存相关源 Message 引用。内容编辑只更新内容与 revision，不更新来源 Subject/Message 关系。
- 若形成实质不同的新综合成果，用户明确要求保留时创建新 Output 并记录引用来源；不覆盖旧 Output。
- Output provenance source rows 建议由应用写路径禁止 UPDATE/DELETE；若后续证明需要更强数据库守卫，再单独选择触发器，不把所有 Output 内容编辑都变成全表不可变。
- 创建 Output 时必须验证每条 source Message 属于同一 Goal-chat，且在 source Subject 的可见 lineage 内；数据库复合 FK 只能保证同 Goal-chat，lineage 可见性必须由应用层执行。

### 3.7 事务锁序与初始化完整性

为避免 Goal-chat 生命周期与 Worker 终态写入竞态，Alpha 固定单一锁序：

**GoalChat row → MainConversation row（需要时）→ Execution row → Output/Handoff child rows。**

- 创建 Goal-chat：一个事务内插入 GoalChat（current_subject_id 暂空，仅事务内中间态）、唯一 MainConversation、唯一 Root Subject，最后更新 current_subject_id；复合 FK 为 DEFERRABLE INITIALLY DEFERRED 或在 Root Subject 插入后更新指针，事务提交时必须通过 FK。创建事务提交前必须存在且仅存在一个 MainConversation 和一个 Root Subject。Root Subject 使用 partial unique index 保证每个 GoalChat 至多一个 root；“至少一个 MainConversation + Root Subject”由唯一创建事务保证，不能声称由普通 FK 单独保证。
- GoalChat.current_subject_id 使用复合 FK (tenant_id, id, current_subject_id) → Subject(tenant_id, goal_chat_id, id)，禁止跨 tenant/GoalChat 指针。
- 接受用户 Message + Execution：锁 GoalChat → MainConversation → 幂等查找/序号分配/插入。
- Worker heartbeat/finalize/fail：锁 GoalChat → Execution；任何路径不得先持有 Execution 行锁再请求 GoalChat 行锁。
- 用户 Completed/Cancelled：锁 GoalChat → 对 queued/running Execution 按稳定 ID 顺序逐行锁定并终态化/清租约；不得反向先锁 Execution 再锁 GoalChat。
- Worker finalize 先锁 GoalChat 并确认 Active，再锁 Execution 并验证 claim generation/token/state/lease；同事务追加 team reply + Completed。
- Cancel/Complete 与 Worker finalize 因相同锁序线性化：先成功提交的一方决定结果；终态后迟到 Worker 影响零行。

### 3.8 Goal 持久化与更新语义

Goal 是 Goal-chat 内部子实体，字段严格对应 HCI-01 基线：Title、Description、Background、Expected Outcome、Status；前四项允许为空，Status 仅 Pending / Confirmed。每个 Goal 属于且只属于一个 GoalChat；一个 GoalChat 可有零到多个 Goal。Goal 由用户明确确认后变为 Confirmed；LLM 只能提出或修改建议。用户修改任何已确认 Goal 字段时，同一事务将 Status 重置为 Pending 并递增 revision；普通对话认可不触发确认。Goal 不增加 Scope、Acceptance Criteria、Requirement 或 Task 字段。排序不作为 Alpha 语义要求，列表可按 created_at/id 稳定排序。

## 4. G-5 — Output provenance 与可见性

### 4.1 物理与逻辑边界

| 规则 | 数据库保证 | 应用层保证 |
|---|---|---|
| Output 与 Goal-chat 同租户 | 复合 FK | — |
| Output 来源 Subject 属于同一 Goal-chat | 复合 FK | — |
| Source Message 属于同一 Goal-chat | 复合 FK | — |
| Source Message 当时对 source Subject 可见 | 无法由普通 FK 完整表达 | 创建时执行 lineage/fork visibility predicate |
| 编辑 Output 不改 provenance | provenance 关系独立存储；无普通更新 API | update command 不接受 source fields；revision 只改内容字段 |
| retained eligibility | retained_at IS NOT NULL | 未保留的临时 cognition 不可跨上下文发现 |
| maturity | draft/confirmed CHECK | 不将成熟度解释为 privacy/authorization |

### 4.2 可见性规则

- Subject Workspace 默认列出当前 Subject 自身形成的 retained Outputs；其他 Subject 的 Output 只有经明确引用/提供后才进入当前 Subject 的可用范围。
- 跨 Subject 默认按既定 Public Output 规则发现；跨 Goal-chat 还必须检查 source OwnerScope 权限。
- discovery 查询必须先应用 tenant + exact OwnerScope authorization + retained eligibility，再返回最小 metadata；不得全局检索后由 LLM 过滤。
- 用户只说“找一下”时只返回匹配必要的标题/摘要/来源；详情读取必须再次授权。
- Draft/Confirmed 不构成隐私等级；Alpha 不增加 Output visibility enum、ACL 或全局知识库。
- 不可见、已删除、tenant 不匹配、unsupported channel、授权/DB 错误均 fail-closed；对外统一不泄露受限对象是否存在。

## 5. G-4 — Durable Execution 实现前置契约

### 5.1 状态转换候选

| From | Event | To | 条件 |
|---|---|---|---|
| queued | claim | running | 原子 claim；generation + 1；签发新 token hash 与 lease |
| running | heartbeat | running | 当前 generation/token 有效且 lease 尚未过期；延长 lease |
| running | success | completed | 当前 claim 有效；Goal-chat Active；final reply + Completed 同事务 |
| running | retryable failure | queued | 当前 claim 有效；按分类退避；清租约 |
| running | terminal failure | failed | 当前 claim 有效；记录稳定 failure code；清租约 |
| queued/running | user cancel / Goal-chat terminal | cancelled | Goal-chat 生命周期事务；递增 generation 或清除 token，使旧 worker fencing |
| expired running | reclaim | running | 新 claim generation + 新 token；旧 Worker 从此不可写 |

不提供 Completed/Failed/Cancelled 回到 queued 的状态边；用户需要继续探索时创建新 Goal-chat。是否允许对 Failed 进行人工显式 retry，需遵守 HCI-01 lifecycle 与 Execution 语义；Alpha 可先提供独立 retry command，但必须创建新 attempt/claim generation 并保留原失败记录，不得静默复活旧 token。

### 5.2 Claim 与 fencing

- **不得先锁 Execution 再锁 GoalChat。** Worker 先执行不持锁的候选 ID 预扫描（只读取 queued / lease expired running 的 ID，按稳定顺序限量）；候选预扫描不构成 claim。
- 对每个候选 ID 开启独立事务：先 SELECT 对应 GoalChat FOR UPDATE；若不存在或非 Active 则跳过；再 SELECT 该 Execution（限定 id + tenant_id + goal_chat_id）FOR UPDATE SKIP LOCKED；重新检查状态仍为 queued 或 lease_expires_at <= database clock、GoalChat 仍 Active。
- 只有复验成功才更新 status=running、claim_generation=claim_generation+1、写入新 token hash/owner/expiry/attempt_count。事务提交后才把明文 token 交给 Worker。复验失败、SKIP LOCKED 未取得或条件更新零行均回滚/跳过，不得把预扫描结果当作已领取。
- 预扫描可返回同一 GoalChat 的多个候选；GoalChat 行锁会自然串行化同一聚合的 claim。claim transaction 不得跨候选持有多个 GoalChat 锁。
- 每个 worker-owned UPDATE 均须在持有 GoalChat → Execution 行锁后，再包含 id + status='running' + claim_generation + lease_token_hash + lease_expires_at > database clock；完成还需确认 Goal-chat 仍 Active。所有时间判断使用数据库时钟，不使用 Worker 本地时钟。
- Worker ID/lease_owner 只用于日志和归因，不作为授权凭证。
- heartbeat 只延长 lease，不代表业务进展；必须验证当前 lease 未过期，防止旧 worker 在 lease 过期后复活。
- generation 和随机 token 双重校验；token 明文仅在 claim 返回时交给当前 worker，禁止写日志或数据库。
- 现有 integration.job 的 claim 是原子 claim/reclaim 样板，但 complete/fail 只按 Job ID 更新，不具备 owner/generation fencing；禁止照搬其完成/失败路径。
- 现有 delivery.task_run 的 generation + token hash + expiry 校验是更合适的 fencing 参考，但其 Task/Run 业务状态、执行端协议与锁序不复用。

### 5.3 Timeout、lease 与 provider 调用

- OpenAI-compatible adapter 的 whole-request timeout 由调用者提供；provider timeout 不是一个可无条件假定的固定常量。
- Goal-chat 在解析出实际 provider/model 后读取有效 timeout，设计时确定 lease_duration / heartbeat cadence；必须证明 timeout + safety margin 小于 lease，或启用 fenced heartbeat。
- 推荐固定周期 fenced heartbeat，周期明显小于 lease；若 heartbeat 失败/lease 已过期，当前 Worker 必须停止所有数据库写入，不能续活旧 claim。
- 模型调用属于外部副作用。provider 已成功但 DB final transaction 前 Worker 崩溃时，恢复可能再次调用 provider。Alpha 只承诺 **at-most-one persisted final team reply**，不承诺 exactly-once provider invocation 或 billing。
- 持久化 call attempt / provider / model / timeout / outcome category / manifest identity；不要记录 secret 或完整敏感凭据。

### 5.4 Retry 与失败分类

| 类别 | 例子 | 处理 |
|---|---|---|
| Pre-call transient | DB 暂时不可用、provider endpoint 未发出请求前连接失败 | 可退避重试 |
| Provider definitive rejection | 明确 4xx / 配置错误 / 无授权模型 | terminal Failed 或人工修复后显式 retry；不做盲目指数重试 |
| Provider transient response | 明确 timeout/5xx | 根据 adapter 结果分类；可能已产生费用，重试会再次调用 |
| Post-provider uncertain | provider 可能已成功，但 Worker 在 final DB commit 前崩溃/断连 | 标记/推导 outcome unknown；不宣称 exactly-once；允许受控重新调用，但最终回复仍唯一 |
| Stale claim | generation/token 不匹配或 lease expired | 旧 Worker 零行更新；不得重试旧写操作 |
| Cancellation | Goal-chat Completed/Cancelled 或用户取消 | 清除/递增 fencing；不保证远端 provider 已停止或不计费 |

### 5.5 Worker 激活与取消

- 在现有 ai-pm-worker 内增加专属 Goal-chat loop；不创建新 binary、broker、generic job framework 或 outbox。
- 新增专属显式配置开关，例如 AI_PM_GOAL_CHAT_EXECUTION=off|on，缺省、空值、拼写错误均视为 off；日志清楚记录解析结果。
- Worker loop 即使进程启动也不得在开关 off 时 claim 或调用模型。
- Goal-chat Completed/Cancelled 时在 GoalChat 锁保护下终态化 queued/running Execution，并使 claim generation/token 失效。
- provider 远端取消/费用停止不作保证；系统只保证取消后的 DB 写入 fencing 和讨论历史不被迟到回复污染。

### 5.6 Model role

- 复用现有 Team LLM catalog 的严格解析路径（Project override → Team role policy → Team general fallback）；不静默回退 Fake。
- Goal-chat 定义专属 orchestration role key；不得复用 general 或把既有 analysis role 直接当作 Team Lead orchestration role。
- Product-scoped Goal-chat 的模型解析必须明确其 Team/tenant context；若当前 resolver 仅支持 Project 参数，则设计一个最小的 Team-scoped resolver 调用/上下文映射，不伪造 Project ID。
- model role key、Product scope resolver 适配、provider timeout 读取方式在实现前需与现有 catalog 源码再做针对性 review。

## 6. G-6 — Candidate Handoff / Receipt 契约

### 6.1 权威与聚合

- Goal-chat 持有：用户选择事实、稳定 handoff_id、来源 Goal-chat/Subject/Output/Message provenance、sender-side immutable package snapshot、提交结果状态。
- AI-PM Candidate Intake 持有：durable Receipt、不可变受理 package snapshot、受理 actor/scope/tenant/fingerprint/audit。
- AI-PM Core 持有正式 CUT 身份、生命周期、用户确认、冻结、分发及 Task 创建权威。
- Alpha 的 AI-PM 侧只建立一个 Receipt aggregate；不把 CandidatePackage 和 Receipt 拆成两个独立生命周期对象。

### 6.2 AI-PM Receipt 最小字段

按 DEV-TASK-104 / Protocol Draft 0.2.7，语义字段：

- receipt_id（AI-PM 生成）
- tenant_id
- handoff_id（Goal-chat 生成、首次发送前持久化）
- source_goal_chat_id
- owner_scope_kind + exact owner_scope_id（Project 或 Product）
- actor_principal_id（服务端认证上下文解析）
- submit_operation
- contract_version
- content_fingerprint
- package_payload（不可变、已接受材料包快照，含 selected outcomes / candidate materials / provenance / selection evidence reference）
- accepted_at

AI-PM 侧推荐一个记录承载 aggregate 和 JSONB package payload；如因包大小/数据库约束拆分，拆分部分仍同聚合、同事务，不形成独立生命周期。

### 6.3 幂等与冲突

- DB 唯一约束：UNIQUE(tenant_id,handoff_id)；这是并发首次提交的最终仲裁，不可用应用层先查后写代替。
- 相同 handoff_id + 完全相同的 tenant/source Goal-chat/actor/exact OwnerScope/submit_operation/contract_version/fingerprint：返回原 receipt_id 和 accepted_at，不更新原包、不重复审计“新受理”。
- 同一 tenant + handoff_id 但任何绑定/指纹变化：Conflict；原记录不可覆盖、不可重新绑定。
- 并发首次提交由唯一约束决定胜者；失败方重新读取胜者并比较完整绑定；读取不到胜者或事务结果未知时返回 retryable/outcome-unknown，不能伪报成功。
- 跨 tenant 相同 handoff_id 不可互相读取或复用。
- Goal-chat 侧重试必须复用已持久化的 handoff_id 与完全相同的 immutable package snapshot；任何用户内容变化创建新 handoff_id。
- 已有 Receipt 的重放读取也要重新检查当前权限，幂等不能成为访问授权 token。

### 6.4 原子受理与审计

一次 AI-PM Receipt acceptance transaction 包含：

1. 从认证适配器取得可信 actor/auth_mode；执行 require_human_decision_context（interactive/off 且 DB principal kind=human）。
2. 解析 exact Project 或 Product OwnerScope、tenant、owning Team；重新验证 active human owning-Team membership 和资源生命周期状态。
3. 锁定 scope / membership / principal 的必要行或采用等效并发隔离策略，避免资格撤销与受理之间出现 TOCTOU。
4. 计算/验证 canonical fingerprint，检查 tenant-scoped handoff unique identity。
5. 插入 Receipt aggregate + immutable package snapshot。
6. 写 scope-specific audit。
7. commit 成功后才返回 Receipt。

审计路径不可混用：

- Project：governance.audit_log / pm_write::append_audit，必须在同一事务中。
- Product：governance.tenant_audit_log / Product module audit helper，必须在同一事务中。
- 不得为 Product 伪造 Project anchor；审计仅存必要身份/范围/fingerprint，不复制完整候选包。

### 6.5 Sender / receiver recovery

Goal-chat sender-side handoff record 建议保存 prepared / outcome_unknown / accepted 状态：

- 首次发送前先持久化 handoff_id、完整 immutable package snapshot 与 fingerprint。
- 发出请求后无成功回执：保持 outcome_unknown。
- 收到已提交 Receipt：写入 receipt_id，转 accepted。
- 重试只使用同一 handoff_id + 同一 snapshot；任何用户内容变化创建新 handoff。
- 不增加单独状态查询 API 作为 Alpha 前置条件；相同请求重试即可恢复 Receipt。

## 7. G-1/G-2 — 授权与验收矩阵

### 7.1 每个入口的授权规则

| 入口/操作 | 必须验证 |
|---|---|
| Goal-chat list/detail | tenant + trusted human auth_mode + exact OwnerScope owning-Team active human membership；不可见统一不泄露 |
| Goal-chat create | trusted human + exact Project/Product scope 存在、同 tenant、可读/可创建；Product/Project 状态允许 |
| Subject list/create/fork/switch | Goal-chat OwnerScope 当前授权；fork message 属于 parent 当时可见 lineage |
| Message append | trusted human + Goal-chat Active + 当前 Subject 属于 Goal-chat；Message 与 Execution 原子提交 |
| Execution status/detail | 当前仍有权读取该 Goal-chat；不因持有 execution_id 而自动授权 |
| Goal/Subject decisions | 只有用户可信交互入口能确认/取消/切换等重要决策；LLM proposal 不等于用户决定 |
| Output create/edit/retain | 当前 Goal-chat/Subject 授权；retention 是明确用户动作；编辑不得更换 provenance |
| Cross-Goal-chat discover | 先按 source OwnerScope 授权和 retained eligibility 过滤，再做 metadata match |
| Cross-Goal-chat detail | 详情读取时重新授权；reference 不是 authorization token |
| Candidate Handoff | Goal-chat Completed + 用户明确选材/授权；AI-PM 再独立检查 actor + exact OwnerScope + tenant + fingerprint |
| Worker transition | 不使用 UI 当前 Subject；只按持久化 source IDs；每个 worker write 检查当前 generation/token/lease/state |

用户请求只授权本次发现/读取目的，不产生未来 blanket access。机器/服务通道不得仅因 token 解析到 human principal 而继承 TrustedHuman；auth_mode 是服务端事实源。

### 7.2 安全验收场景（实现 Task 必须覆盖）

| ID | 场景 | 预期 |
|---|---|---|
| AUTH-01 | TrustedHuman、active owning-Team human member、同 tenant | 按 exact OwnerScope 允许 |
| AUTH-02 | API key/client credential/service/unknown channel | 不继承 Team-wide TrustedHuman；无显式授权则拒绝 |
| AUTH-03 | principal kind 非 human 或 is_active=false | 拒绝 |
| AUTH-04 | Team membership 不存在/已撤销 | 拒绝；不泄露资源存在性 |
| AUTH-05 | Project/Product tenant 不匹配 | DB FK 拒绝写入；读面统一不可见 |
| AUTH-06 | Project deleted / Product 非可用生命周期状态 | fail closed |
| AUTH-07 | authz query / DB 发生错误 | 不返回部分结果、不回退开放访问 |
| OUT-01 | 非 retained Output 被跨 Goal-chat discover | 不出现 |
| OUT-02 | retained Output 来源 scope 当前无权访问 | 不出现标题/摘要/存在性 |
| OUT-03 | discover 通过后 OwnerScope membership 被撤销，再读详情 | detail recheck 拒绝 |
| OUT-04 | 只请求“找一下” | 仅返回最小 metadata，不读取完整正文 |
| OUT-05 | 跨 Subject Output 的来源 Message 不在 source Subject lineage | Output 创建拒绝 |
| OUT-06 | Output 编辑尝试改 source Subject/source Message | 拒绝；provenance 保持不变 |
| AUTH-08 | Handoff receipt replay，但 actor 当前资格已撤销 | 不泄露 package/receipt 内容；新 acceptance 不允许 |
| AUTH-09 | Product OwnerScope 使用 Project audit helper 或伪造 Project ID | 设计/测试禁止；必须走 Product tenant audit |
| AUTH-10 | tenant / deleted resource / unsupported channel / DB error 的多种失败 | 外部响应不区分受限资源是否存在 |

## 8. 实现垂直切片与依赖顺序

1. **G-3 schema + aggregate transaction foundation**：GoalChat/Conversation/Subject/Message 的 tenant-composite identity、sequence、fork lineage。完成后再开放 Message API。
2. **G-4 Execution**：Execution row claim/fencing/heartbeat/retry/final append；worker gate 保持 off；先完成测试与 preflight，再由单独授权决定是否激活。
3. **Goal/Workspace/Outputs**：按 HCI baseline 增量完成 Goal、Subject Workspace、Output retention 与 provenance。
4. **G-1/G-2 authorization enforcement**：每个 query/command 的 owner scope 授权与 fail-closed tests 必须先于跨 Goal-chat discovery。
5. **Cross-context discovery**：只对 retained Outputs，查询先授权、详情重验。
6. **G-6 Candidate Intake**：Goal-chat sender handoff + AI-PM single Receipt aggregate + scope-specific audit；需与 Candidate Intake Protocol Draft 0.2.7 一起做物理绑定/事务审查。
7. CUT/Task 生命周期继续留在 AI-PM Core，不在 Goal-chat 里复制。

## 9. 未决项与实施前必须再确认的内容

1. schema 名、精确表/列名、UUID/sequence 类型、索引命名及 migration 编号。
2. main_conversation.next_sequence 与 GoalChat lifecycle 锁的实际 SQL / 锁顺序、API idempotency key 的精确格式。
3. OwnerScope Product/Project 生命周期状态与读取/创建资格在所有入口的具体 predicate。
4. Execution provider timeout、lease duration、heartbeat cadence、max attempts/backoff 和失败码枚举。
5. Goal-chat role key 及 Product-scoped Team LLM resolver 的最小映射。
6. Context Manifest 的 canonical serialization / fingerprint / payload size。
7. Output source rows 的 immutability guard 形式；Output retention 与数据删除/审计保留策略。
8. Candidate Intake canonical fingerprint algorithm、max package size、retention、事务 isolation/locking、error envelope。
9. Project/Product audit helper 在真实调用路径中参与传入 transaction 的具体绑定和并发资格锁。
10. 是否允许 Failed Execution 的用户显式 retry，以及是否复用原 Execution 或创建独立 retry identity；不得静默重开终态。

以上是实现设计细节，不构成对 Owner 已接受语义的变更。若实现发现必须改变 OwnerScope、Public Output、CUT/Task 权威或 Goal-chat lifecycle，停止并请求 Owner 决策。

## 10. 源码事实与设计建议的区分

- **已验证事实：** 当前 AI-PM 默认分支最新提交与 DEV-TASK-111 源码观察提交一致；Project 与 Product tenant composite anchors 已存在；Team membership 与 Project/Product 授权规则已存在；integration.job completion/fail 缺 claim fencing；delivery.task_run 有 generation/token hash/lease validation pattern；现有 AI-PM 没有 Candidate Intake receipt/package implementation；旧 intake tables 已退役；Team LLM catalog 与现有 worker loop 可作为宿主/解析模式参考。
- **本设计建议：** 新 goal_chat schema/table layout、GoalChat row lock order、Goal-chat Execution claim SQL、sender-side handoff row、AI-PM Receipt physical mapping、manifest/output provenance immutable write rules。
- **未验证/未冻结：** 所有新 Goal-chat schema/API/DTO/migration、Goal-chat runtime behavior、Candidate Intake receipt implementation、canonical fingerprint、完整事务/并发实现和 tests。

## 11. 授权边界

本设计仅用于 DEV-TASK-114 的只读源码核验与 dev-ai-om 文档工作。它不授权：

- 修改 Idevance/ai-pm 源码、migration、schema、API/DTO、测试、配置或运行时；
- 创建或应用数据库 migration，操作共享/生产数据库；
- 启动 Goal-chat worker、调用 LLM/provider 或产生计费；
- 创建代码分支/PR、merge、release、deployment；
- 将本候选视为 Owner acceptance、schema/API freeze 或实现 Task 授权。

后续实现必须另立实现 Task，并取得明确 Owner 授权。

## 12. 版本记录

| 日期 | 版本 | 变更 |
|---|---|---|
| 2026-12-21 | V0.1 | 首次形成 G-3/G-5/G-4/G-6 实现准备设计候选；补充 G-1/G-2 实现验收矩阵；基于 AI-PM 当前源码只读核验。 |


## 12. Review status correction — 2026-12-21

Owner acceptance with conditions was recorded in DEV-TASK-114. The independent adversarial review is recorded at `result/DEV-TASK-114/独立对抗性审查-2026-12-21.md` and returned **FAIL WITH CONDITIONS** (3 P1, 2 P2). This V0.1 remains unchanged as the historical review target; remediation is to be made in a new V0.2 candidate. No implementation is authorized.


## 12. V0.2 修订记录

- F-114-01：新增 goal_chat.goal 最小持久化表与五字段、Pending/Confirmed 更新语义。
- F-114-02：Message 增加稳定 client_submission_id 与 request_payload_fingerprint；定义唯一约束、同 payload replay、不同 payload conflict、未知 commit 恢复和序号分配顺序。
- F-114-03：Worker claim 改为无锁候选预扫描，再按 GoalChat → Execution 顺序加锁并重新验证；明确取消/终态路径锁定顺序及数据库时钟条件。
- F-114-04：current_subject_id 增加同 tenant/GoalChat 复合 FK；GoalChat 创建事务原子创建 MainConversation 与 Root Subject，并说明数据库至多一个与事务保证至少一个的边界。
- F-114-05：V0.2 文件状态不再沿用 V0.1 的审批措辞；明确 V0.1 Owner acceptance 不自动扩展为 V0.2 acceptance，且复审前无 schema/API freeze 或实现授权。

**本版本仍是待复审设计候选。** 修订文字解决的是设计表达缺口，不等于数据库 DDL、并发测试或运行时证据。复审必须逐项验证上述约束是否完整、可实现且不与现有 migration/事务惯例冲突。
