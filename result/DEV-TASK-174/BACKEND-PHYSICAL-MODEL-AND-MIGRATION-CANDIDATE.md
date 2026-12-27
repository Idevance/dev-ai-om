# DEV-TASK-174 — Goal-chat V0.4 后端物理数据模型与 Migration 策略候选

- 日期：2026-12-27
- 状态：**DRAFT — DEV-TASK-174 交付候选；待项目控制会话评审与 Owner 设计验收；不构成实现/迁移授权**
- 语义权威：HCI-01 V0.4 accepted candidate（blob `c7a42492…`）+ ODR + [修订候选](V04-REVISION-CANDIDATES.md)
- 实现基线（审计）：`Idevance/ai-pm/master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`（PR #87 已合并）；goal-chat 代码面 = `crates/pm-application/src/goal_chat/*`（服务层裸 SQL，无独立 repo 层）+ `apps/pm-api/src/pm_goal_chat.rs`；迁移 = `migrations/0076/0077/0078/0083`；约 88 个 goal-chat 测试。
- 设计原则：**数据库级保证 V0.4 全部结构性不变量（1:1、恰属一个、直接子级、active 目标）；行为不变量（守卫、清指针、owner 不变）由事务 + 约束共同保证；保持 DEV-TASK-168 已合并成员协作行为零回归。**

## 1. 现状（被替换对象）摘要

审计确认 master@05cbe10f 现行 V1 语义物理层（详细 DDL 见源审计报告 [SOURCE-AUDIT-BASELINES-2026-12-27.md](SOURCE-AUDIT-BASELINES-2026-12-27.md) §3）：

- `goal_chat.goal_chat`：含 `current_subject_id NOT NULL`（deferred FK）+ `revision`；无 WriteEpoch。
- `goal_chat.main_conversation`：GoalChat 一条，`next_sequence` 全局序列。
- `goal_chat.subject`：`parent_subject_id + fork_message_id` 成对（root=双 NULL），`uq_subject_single_root` 部分唯一索引强制恰一根，status ∈ (active, inactive)。
- `goal_chat.message`：`conversation_id + subject_id` 双 NOT NULL；`uq_message_sequence (tenant, conversation, sequence)`；幂等 `client_submission_id` 按 conversation 作用域。
- `goal_chat.execution`：锚 `conversation_id + source_subject_id + source_message_id`；`uq_execution_one_active_per_subject` 部分唯一索引（queued/running）；claim_generation + lease fencing；`deadline_at`（0083）。
- `goal_chat.output`：`source_subject_id NOT NULL`（provenance 只能是 Subject）。
- 可见性：递归 CTE `message_visible_in_subject`（fork lineage + max_seq 截断）。
- 保持不变且本设计兼容：`goal`、`handoff`、`context_manifest`（+0083 用量列）、`subject_domain_object_activation`、`cognition_refresh`、`team_member`、`member_assignment`（0083）。

## 2. 目标物理模型（V0.4）

约定：沿用 `goal_chat` schema；主键 `uuid DEFAULT gen_random_uuid()`；租户作用域锚 `uq_<t>_scope_anchor UNIQUE (tenant_id, goal_chat_id, id)` 模式与现行一致；时间戳 `created_at/updated_at timestamptz NOT NULL DEFAULT now()`；所有跨表 FK 均带 `tenant_id` 复合（同租户完整性，现行模式保留）。仅列关键列与约束，省略现行已确认的通用列。

### PM-1 `goal_chat.goal_discussion`（新表，替代 main_conversation）

```sql
CREATE TABLE goal_chat.goal_discussion (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id    uuid NOT NULL,
    goal_chat_id uuid NOT NULL,
    next_sequence bigint NOT NULL DEFAULT 0,
    created_at   timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_goal_discussion_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
    -- I-01：GoalChat 恰有一个 GoalDiscussion
    CONSTRAINT uq_goal_discussion_one_per_goal_chat UNIQUE (tenant_id, goal_chat_id),
    CONSTRAINT chk_goal_discussion_next_sequence CHECK (next_sequence >= 0),
    CONSTRAINT fk_goal_discussion_goal_chat
        FOREIGN KEY (tenant_id, goal_chat_id) REFERENCES goal_chat.goal_chat (tenant_id, id)
);
```

- 无 status 列：GoalDiscussion 可写性随 GoalChat 生命周期（active 可写；completed/cancelled 后只读）——避免冗余状态双源（守卫统一查 goal_chat.status）。
- **无 member_team / 任何成员列**（OQ-05，I-22）。

### PM-2 `goal_chat.subject_discussion`（新表）

```sql
CREATE TABLE goal_chat.subject_discussion (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id    uuid NOT NULL,
    goal_chat_id uuid NOT NULL,
    subject_id   uuid NOT NULL,
    status       text NOT NULL DEFAULT 'active',
    next_sequence bigint NOT NULL DEFAULT 0,
    archived_at  timestamptz,
    created_at   timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_subject_discussion_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
    -- I-02：Subject 恰有一个 SubjectDiscussion
    CONSTRAINT uq_subject_discussion_one_per_subject UNIQUE (tenant_id, subject_id),
    CONSTRAINT chk_subject_discussion_status CHECK (status IN ('active', 'archived')),
    -- archived 当且仅当 archived_at 非空
    CONSTRAINT chk_subject_discussion_archived_shape
        CHECK ((status = 'archived') = (archived_at IS NOT NULL)),
    CONSTRAINT fk_subject_discussion_goal_chat
        FOREIGN KEY (tenant_id, goal_chat_id) REFERENCES goal_chat.goal_chat (tenant_id, id),
    CONSTRAINT fk_subject_discussion_subject
        FOREIGN KEY (tenant_id, goal_chat_id, subject_id) REFERENCES goal_chat.subject (tenant_id, goal_chat_id, id)
);
```

- 唯一能进入 `archived` 的事件 = 所属 Subject 成功废除（事务见 PM-11）；分支选择/恢复/取消选择不产生状态变化（I-18）。

### PM-3 `goal_chat.subject`（原地改造）

变更（ALTER）：

1. `RENAME parent_subject_id → derived_from_subject_id`（仅来源关系，OQ-11）。
2. `DROP fork_message_id`（含 FK `fk_subject_fork_message_same_goal_chat` 与配对 CHECK）。
3. status CHECK 换为 `CHECK (status IN ('active','abolished'))`（inactive 退役，重建映射见 §4）；新增 `abolished_at timestamptz` + `CHECK ((status='abolished') = (abolished_at IS NOT NULL))`。
4. 新增双指针列（名称为领域概念标识，V0.4 §5.4.3）：

```sql
ALTER TABLE goal_chat.subject
    ADD COLUMN current_direction_child_subject_id  uuid,
    ADD COLUMN final_conclusion_child_subject_id   uuid;
```

5. 新增「直接子级」声明式保证（OQ-08/OQ-10，I-24）——利用复合 FK 把“目标.parent = 本行”编码进引用完整性：

```sql
-- 直接子级可寻址键：derived_from 非空时唯一（NULL 互不相干，顶层 Subject 不会被指针引用）
ALTER TABLE goal_chat.subject
    ADD CONSTRAINT uq_subject_child_addressable
        UNIQUE (tenant_id, goal_chat_id, derived_from_subject_id, id);

-- 指针 FK：引用元组 (tenant, gc, 本行 id, 目标 id) 必须命中
-- (tenant, gc, derived_from_subject_id, id) = (tenant, gc, 本行 id, 目标 id)
-- 即：目标行的 derived_from 恰为本行 id  →  目标必为本 Subject 的直接子分支
ALTER TABLE goal_chat.subject
    ADD CONSTRAINT fk_subject_current_direction_direct_child
        FOREIGN KEY (tenant_id, goal_chat_id, id, current_direction_child_subject_id)
        REFERENCES goal_chat.subject (tenant_id, goal_chat_id, derived_from_subject_id, id);
ALTER TABLE goal_chat.subject
    ADD CONSTRAINT fk_subject_final_conclusion_direct_child
        FOREIGN KEY (tenant_id, goal_chat_id, id, final_conclusion_child_subject_id)
        REFERENCES goal_chat.subject (tenant_id, goal_chat_id, derived_from_subject_id, id);
```

- FK 保证：同 GoalChat、直接子级、存在性。NULL 指针（MATCH SIMPLE）放行——可空语义成立。
- 防自指：`CHECK (derived_from_subject_id IS DISTINCT FROM id)`。
- 环防御：derived_from 只能指向他者且 abolish 不删行；Alpha 不提供删除路径，环不可构造；`uq_subject_single_root` 部分唯一索引**删除**（Root 退役，AC-18）。
- 其余保留：`uq_subject_scope_anchor`、`fk_subject_goal_chat`、`fk_subject_parent_same_goal_chat`（改名列后随改名保持）、title/description/cognition_digest(+version)。

### PM-10 active 目标触发器（OQ-07，ODR §3 MINOR-2 澄清）

FK 无法校验目标 status；由行级触发器补齐（abolished 目标拒绝写入指针）：

```sql
CREATE FUNCTION goal_chat.enforce_pointer_target_active() RETURNS trigger AS $$
BEGIN
    IF NEW.current_direction_child_subject_id IS NOT NULL THEN
        IF NOT EXISTS (SELECT 1 FROM goal_chat.subject s
                       WHERE s.tenant_id = NEW.tenant_id AND s.goal_chat_id = NEW.goal_chat_id
                         AND s.id = NEW.current_direction_child_subject_id
                         AND s.status = 'active') THEN
            RAISE EXCEPTION 'goal_chat_pointer_target_not_active';
        END IF;
    END IF;
    IF NEW.final_conclusion_child_subject_id IS NOT NULL THEN
        IF NOT EXISTS (SELECT 1 FROM goal_chat.subject s
                       WHERE s.tenant_id = NEW.tenant_id AND s.goal_chat_id = NEW.goal_chat_id
                         AND s.id = NEW.final_conclusion_child_subject_id
                         AND s.status = 'active') THEN
            RAISE EXCEPTION 'goal_chat_pointer_target_not_active';
        END IF;
    END IF;
    RETURN NEW;
END $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_subject_pointer_target_active
    BEFORE INSERT OR UPDATE OF current_direction_child_subject_id, final_conclusion_child_subject_id
    ON goal_chat.subject FOR EACH ROW EXECUTE FUNCTION goal_chat.enforce_pointer_target_active();
```

- 应用层（服务）仍须先行校验并映射为 4xx 语义（见 HTTP 契约）；触发器是最后防线，双保险。
- 废除导致的指针清除（置 NULL）不触发拦截（NULL 放行）——清除路径与写入路径分离。

### PM-4 `goal_chat.message`（原地改造：恰属一个 Discussion，I-03）

变更：

1. 新增 `goal_discussion_id uuid` / `subject_discussion_id uuid`（均可空）+ 归属 CHECK + 复合 FK（同租户同 GoalChat 锚）：

```sql
ALTER TABLE goal_chat.message
    ADD COLUMN goal_discussion_id    uuid,
    ADD COLUMN subject_discussion_id uuid,
    ADD CONSTRAINT chk_message_exactly_one_discussion
        CHECK ((goal_discussion_id IS NOT NULL) <> (subject_discussion_id IS NOT NULL)),
    ADD CONSTRAINT fk_message_goal_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT fk_message_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id);
```

2. 删除 `conversation_id`、`subject_id` 列及其 FK/唯一约束/索引（`uq_message_sequence`、`uq_message_source_binding`、`uq_message_client_submission`、`idx_message_subject_sequence`、`fk_message_conversation`、`fk_message_subject`、`fk_message_execution_*`）。
3. 序列唯一性改为按 Discussion 的部分唯一索引（I-03/I-05）：

```sql
CREATE UNIQUE INDEX uq_message_goal_discussion_sequence
    ON goal_chat.message (tenant_id, goal_discussion_id, sequence) WHERE goal_discussion_id IS NOT NULL;
CREATE UNIQUE INDEX uq_message_subject_discussion_sequence
    ON goal_chat.message (tenant_id, subject_discussion_id, sequence) WHERE subject_discussion_id IS NOT NULL;
```

4. 幂等作用域改为 Discussion（网络重试不产生重复消息，2.4）：

```sql
CREATE UNIQUE INDEX uq_message_gd_client_submission ON goal_chat.message (tenant_id, goal_discussion_id, client_submission_id)
    WHERE message_kind = 'user' AND goal_discussion_id IS NOT NULL;
CREATE UNIQUE INDEX uq_message_sd_client_submission ON goal_chat.message (tenant_id, subject_discussion_id, client_submission_id)
    WHERE message_kind = 'user' AND subject_discussion_id IS NOT NULL;
```

5. 保留：speaker/message_kind CHECK 矩阵、`uq_message_one_team_reply_per_execution`（唯一最终回复）、`request_payload_fingerprint`、`metadata/attachments` CHECK、`uq_message_scope_anchor`、执行回复绑定 FK（随 §PM-6 锚改造重建）。
6. 分页游标：`(sequence, id)` 稳定游标按目标 Discussion 查询；引用条目以 context_reference 行进入读面（见 PM-5 与 HTTP 契约），不占用 message 序列。

### PM-5 `goal_chat.context_reference`（新表：显式引用，OQ-02/I-23）

```sql
CREATE TABLE goal_chat.context_reference (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id    uuid NOT NULL,
    goal_chat_id uuid NOT NULL,
    target_goal_discussion_id    uuid,   -- 引用被注入的目标 Discussion（二选一）
    target_subject_discussion_id uuid,
    source_message_id uuid NOT NULL,       -- 来源消息（其归属 Discussion 即来源，经 join 取得，不落冗余列）
    created_by   uuid NOT NULL REFERENCES core.principal(id),
    created_at   timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT chk_context_reference_target_xor
        CHECK ((target_goal_discussion_id IS NOT NULL) <> (target_subject_discussion_id IS NOT NULL)),
    CONSTRAINT uq_context_reference_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
    CONSTRAINT uq_context_reference_unique_pair
        UNIQUE (tenant_id, goal_chat_id,
                COALESCE(target_goal_discussion_id, target_subject_discussion_id),
                source_message_id),          -- 同目标同来源不重复建引用
    CONSTRAINT fk_context_reference_goal_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, target_goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_context_reference_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, target_subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id),
    CONSTRAINT fk_context_reference_source_message
        FOREIGN KEY (tenant_id, goal_chat_id, source_message_id)
        REFERENCES goal_chat.message (tenant_id, goal_chat_id, id)
);
```

- 不复制正文、不转移归属：来源身份=source_message_id（其 discussion_id 为真源）；读面 join 呈现来源标识。
- 同 GoalChat 内引用（FK 作用域锚保证）；跨 GoalChat 不在 Alpha 引用语义内（走既有发现/授权机制）。
- 生命周期：创建后持久存在（U-6：移除/撤销语义未定义，本设计不设 removed_at；Owner 决策后可无破坏增量补充）。
- `uq_context_reference_unique_pair` 注意：UNIQUE 含 COALESCE 表达式需用**唯一表达式索引**实现（`CREATE UNIQUE INDEX ... ON ... (tenant_id, goal_chat_id, COALESCE(target_goal_discussion_id, target_subject_discussion_id), source_message_id)`）；上表约束写法按实现仓库惯例落地为表达式索引（实现细节已明确，不构成歧义）。

### PM-6 `goal_chat.execution`（原地改造：源 Discussion 固定，I-08/V0.4 §6.1）

变更：

1. 新增源 Discussion 锚（XOR），替换 `conversation_id + source_subject_id`：

```sql
ALTER TABLE goal_chat.execution
    ADD COLUMN source_goal_discussion_id    uuid,
    ADD COLUMN source_subject_discussion_id uuid,
    ADD CONSTRAINT chk_execution_source_discussion_xor
        CHECK ((source_goal_discussion_id IS NOT NULL) <> (source_subject_discussion_id IS NOT NULL)),
    ADD CONSTRAINT fk_execution_source_goal_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, source_goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT fk_execution_source_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, source_subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id);
-- 删除 conversation_id / source_subject_id 及其 FK/约束/索引；FK 锚重建为
-- (tenant, gc, source_*_discussion_id, source_message_id[, source_message_kind]) → message 同锚键
```

2. 串行守卫索引改为 per-Discussion（沿用 V1 刻意简化，冲突矩阵 U-2；DEV-TASK-168 成员执行继承同一执行位）：

```sql
CREATE UNIQUE INDEX uq_execution_one_active_per_discussion ON goal_chat.execution (tenant_id, source_goal_discussion_id)
    WHERE status IN ('queued','running') AND source_goal_discussion_id IS NOT NULL;
CREATE UNIQUE INDEX uq_execution_one_active_per_subject_discussion ON goal_chat.execution (tenant_id, source_subject_discussion_id)
    WHERE status IN ('queued','running') AND source_subject_discussion_id IS NOT NULL;
```

3. 保留全部：`uq_execution_one_per_source_message`、claim_generation/lease 四元组 fencing、status CHECK 矩阵、attempt/available_at/failure/deadline_at、`idx_execution_claimable/idx_execution_expired_lease`。
4. 废除守卫查询（PM-11）直接命中：`source_subject_discussion_id = <该 Subject 的 discussion>` AND status IN ('queued','running')。

### PM-7 `goal_chat.context_manifest`（零 DDL 变更）

- 结构保留（含 0083 用量列）；`manifest jsonb` 内容按修订候选 §D 记录：所用消息引用（跨 Discussion 时含来源 Discussion/Message 身份与引用依据）+ 固定上下文边界 + 材料顺序/变换；`fingerprint` 完整性摘要语义不变。

### PM-8 `goal_chat.output`（provenance 扩展，V0.4 §6.2/I-09）

变更：`source_subject_id NOT NULL` → 双向 provenance（GoalDiscussion 来源允许空值规则落定）：

```sql
ALTER TABLE goal_chat.output
    ADD COLUMN provenance_goal_discussion_id    uuid,
    ADD COLUMN provenance_subject_discussion_id uuid,
    ADD CONSTRAINT chk_output_provenance_xor
        CHECK ((provenance_goal_discussion_id IS NOT NULL) <> (provenance_subject_discussion_id IS NOT NULL)),
    ADD CONSTRAINT fk_output_provenance_goal_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, provenance_goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id),
    ADD CONSTRAINT fk_output_provenance_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, provenance_subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id);
-- 删除 source_subject_id 及其 FK（Subject provenance 经 1:1 discussion 可追溯；如读面需要 subject_id 视图列，
-- 以读模型 join 提供，不在权威表落冗余列）
```

- owner 语义不变：output 行归属 `goal_chat_id`（即 GoalChat），任何 Subject 操作/废除均不触碰（I-09/AC-25；废除事务 PM-11 明确不含 output 写）。
- `output_source`（源消息 junction）保留；FK 重建到新 message 锚（同 GoalChat 范围）。

### PM-9 `goal_chat.goal_chat`（GoalChat 行）

变更：

1. `DROP current_subject_id`（含 deferred FK `fk_goal_chat_current_subject`）——U-1 缺省决策：不持久化“当前 Discussion”；客户端显式携带目标，刷新重建由 URL/客户端态承担（Owner 可后补，增量列无破坏）。
2. 新增 WriteEpoch（执行持久化契约 §5.2 栅栏）：

```sql
ALTER TABLE goal_chat.goal_chat
    ADD COLUMN write_epoch bigint NOT NULL DEFAULT 1,
    ADD CONSTRAINT chk_goal_chat_write_epoch CHECK (write_epoch >= 1);
```

- 递增时机：GoalChat → completed/cancelled 的同一事务内 `write_epoch = write_epoch + 1`。
- 校验时机：一切异步 Worker 权威写（最终回复追加、Execution Completed 提交、member 结果落库）提交边界同时验证 `goal_chat.status='active' AND write_epoch = claim 时读得的值`；任一不满足即拒绝（与既有 execution claim fencing 叠加，双层防护；claim 事务读取并固定 write_epoch，T3 已有 claim 内读 collaboration_mode 的同型先例）。
- `revision` 列保留（REST 乐观并发读模语义，与 write_epoch 职责分离）。

### PM-11 废除事务（守卫 + 状态 + 清指针原子完成，OQ-09/I-11/I-27）

单一事务，锁序全局约定：**goal_chat 行 → subject（父先于子，沿 derived_from 链无环）→ subject_discussion（先其 subject）→ goal_discussion/message/execution**；Worker claim 路径锁序为 goal_chat 行 → execution → member_assignment（现行），两者以 goal_chat 行锁为共同串行点，无死锁环。

```text
1. LOCK goal_chat 行 FOR UPDATE            -- 与 claim/append 串行化；验证 status='active'
2. LOCK 目标 subject 行 FOR UPDATE         -- 验证 status='active'
3. LOCK 目标 subject_discussion 行 FOR UPDATE
4. 守卫：EXISTS(execution WHERE source_subject_discussion_id=<目标discussion>
        AND status IN ('queued','running'))  → 任一存在即整体 ROLLBACK，返回 409（不取消、不改状态）
   -- 步骤 1 的 goal_chat 行锁保证守卫与并发 execution 创建互斥（创建必先取 goal_chat 行锁）
5. UPDATE subject SET status='abolished', abolished_at=now()
6. UPDATE subject_discussion SET status='archived', archived_at=now()
7. UPDATE subject <父> SET
       current_direction_child_subject_id = NULLIF(current_direction_child_subject_id, <目标id>),
       final_conclusion_child_subject_id  = NULLIF(final_conclusion_child_subject_id,  <目标id>)
   -- 仅直接父（derived_from 指向关系即唯一直接父）；两指针同指则双清；不自动改选（I-27）
   -- 置 NULL 不触发 PM-10 拦截
8. COMMIT —— 不触碰 message / execution / context_manifest / output / context_reference / team_member（I-14）
```

- 废除后：消息/Execution/Manifest/Output/context_reference 全部保留可读（archived Discussion 只读；读端点按状态放行只读，NIT-4）；Output owner/provenance 不变（AC-14/AC-25）。
- abolished Subject 不可恢复（无路径，I-13）；重探索=新建 Subject。

### PM-12 其他写路径事务要点

| 操作 | 事务要点 |
|---|---|
| 创建 GoalChat | 原子创建 goal_chat 行 + goal_discussion 行（**不创建任何 Subject**，AC-01）；collaboration_mode 缺省 single_lead |
| 创建 Subject / 派生 | 原子创建 subject 行 + subject_discussion 行；零继承（无引用行写入，AC-02/07）；派生仅写 derived_from_subject_id；无锚点参数（OQ-11） |
| 追加消息 | goal_chat 行 FOR UPDATE（status=active）→ discussion 行 FOR UPDATE（next_sequence++）→ INSERT message（seq=旧值）→（需要团队处理时）同事务 INSERT execution（queued，绑定源 Discussion+消息）→ COMMIT；幂等：client_submission_id 命中即重放返回原 Message+Execution |
| 指针设置/改选/清空 | subject 行 UPDATE（单维度，只动指定列）；PM-10 触发器 + FK 兜底；不触碰任何其他行（I-18/I-26） |
| 正式命名 | goal/subject 行 UPDATE + 确认事实记录（created_by 为人类 principal；审计沿用现行 audit 面）；AI/Worker 拒绝在服务层 is_active_human 前置 |
| GoalChat 终态 | 前置：无 queued/running execution（沿用既有规则）；completed 递增 write_epoch 同事务提交；cancelled 同事务取消 queued、标记 running 取消请求并递增 write_epoch |
| 异步最终回复 | Worker 持 claim（execution fencing）→ 提交边界验证 goal_chat.status='active' AND write_epoch 匹配 → INSERT team_reply message（源 Discussion，新 seq）+ UPDATE execution completed + FinalTeamMessageId 同事务（唯一最终回复索引兜底） |

## 3. 与 DEV-TASK-168 已合并行为的兼容边界（零回归声明）

| 已合并行为（master@05cbe10f） | 本设计的处置 |
|---|---|
| member_team 编排（plan→members→synthesis、DAG 依赖、失败隔离、MAX 4 分派/并发 2/重试 2） | 不触碰；member_assignment FK 随 execution 锚改造重建，语义不变 |
| fencing：claim_generation + lease 四元组 + deadline 领取 | 保留全部；write_epoch 为叠加的第二层栅栏（见 PM-9），不改 claim 语义 |
| GoalChat 级 collaboration_mode（单/多成员，任意时刻可切、in-flight 按 claim 值走完） | 保留于 goal_chat 行；与 GoalDiscussion 无 member 维度（OQ-05）正交：collaboration_mode 是 GoalChat 执行编排属性，不是 Discussion 权限继承 |
| usage 记账挂 context_manifest | 保留（PM-7） |
| Execution 级取消（fenced queued/running）、参与视图安全子集、collaboration-mode PATCH | 路由/语义保留（HTTP 契约候选列为既有端点） |
| `uq_execution_one_active_per_subject` → per-Discussion | 语义等价重锚定（同 Discussion 串行）；既有测试用例同步重写（实现 Task 验证基线声明） |

## 4. Migration 策略候选（重建映射，PM-12 迁移版）

- 迁移文件：新增 `migrations/0084_goal_chat_v04_discussion_model.sql`（单一自包含迁移，ai-pm 迁移于启动时顺序执行；迁移编号以 `ls migrations/` 实况顺延，实现 Task 开工时复核取号）。
- **非 goal_chat 表零触碰**（0079/0080/0081/0082 及其余全部域不动，任务契约 §2.4 约束）。
- 前置静止守卫（迁移首段，DO $$ 块）：存在 `execution.status IN ('queued','running')` 或 `cognition_refresh.status IN ('queued','running')` 时 `RAISE EXCEPTION` 中止升级——_alpha 升级须在 worker 停止且队列排空后执行_。
- 确定性重建映射（数据全部为 dev/test/alpha-TEST 数据；V0.4 D-02/D-03 无历史数据迁移需求的声明所针对的“生产历史数据”不存在）：

| 旧对象 | 映射 |
|---|---|
| goal_chat 行 | 保留；`current_subject_id` 弃置删除；`write_epoch=1`；其余列不动 |
| main_conversation 行 | 每行 → 同 goal_chat 的 goal_discussion 行；`next_sequence` 弃用（逐 Discussion 重编号） |
| subject 行（root：derived/fork 双 NULL） | 行保留为**历史记录**：status→'abolished'（abolished_at=updated_at），title/description/cognition 保留；其 SubjectDiscussion 不创建（Root 退役）；其历史消息 → goal_discussion；其 output → provenance=goal_discussion；activation/cognition_refresh 历史行保留（subject 外键仍有效） |
| subject 行（derived） | derived_from=旧 parent；status：active→active、inactive→abolished（abolished_at=updated_at）；创建对应 subject_discussion（status 同步映射；abolished→archived） |
| message 行 | conversation_id+subject_id → 目标 Discussion：subject 为 root 的消息 → goal_discussion；其余 → 该 subject 的 subject_discussion；`sequence` 按旧 conversation sequence 升序在各自新 Discussion 内重编号 1..n；client_submission/fingerprint/execution 绑定列原样保留 |
| execution 行 | source 锚 = 源消息的新 Discussion 键；静止守卫保证无非终态行；claim/lease/attempt/failure 原样 |
| output 行 | provenance：源 subject 为 root → goal_discussion；否则该 subject 的 subject_discussion；output_source 行原样（FK 重建） |
| context_reference | 新表无旧数据（旧模型无显式引用实体；fork 可见性语义随模型退役，不转换——历史可见性差异在 TEST 数据上可接受，见数据处置 Owner 知情点） |
| 双指针 | 全部 NULL 起步（旧 current_subject_id 不映射，U-1） |

- **Owner 知情点（随设计验收确认）**：① alpha/本地库中旧 goal-chat 测试数据经上述映射保留（消息正文/归属/执行/Output 不丢），但旧 fork 可见性语义与旧 Sequence 连续性不保留（重编号）；② 若 Owner 更倾向清空重建（drop 全部 goal_chat 表再建），作为备选 B 提供并可由 Owner 在验收时指定；两案均不触碰非 goal_chat 数据。
- 回滚：迁移前 `pg_dump` goal_chat schema（TEST 环境操作规程由部署 Task 承载，不在本任务执行）；迁移为单事务 DDL+DML，失败自动整体回滚。

## 5. 索引与查询面清单

| 用途 | 索引 |
|---|---|
| Discussion 消息分页 | `uq_message_*_sequence` 两个唯一索引即扫描路径（tenant+discussion+sequence） |
| Subject 树读取 | 现行 `idx_subject_parent` 改名为 `(tenant_id, goal_chat_id, derived_from_subject_id) WHERE derived_from_subject_id IS NOT NULL` |
| 指针直接子级校验 | `uq_subject_child_addressable`（FK 依赖） |
| 废除守卫 | `uq_execution_one_active_per_subject_discussion` 部分索引命中守卫 EXISTS |
| claim 候选 / lease 过期 | 现行两个执行索引保留 |
| 引用读取 | `(tenant_id, goal_chat_id, COALESCE(target gd|sd), created_at)` 普通索引 + 唯一表达式索引（PM-5） |
| Output 列表 | 现行 `idx_output_retained` 保留 |

## 6. 明确不做（边界）

- 不引入事件溯源/新消息容器（执行契约 §2.3 保留）。
- 不做 current_discussion 持久化（U-1 缺省）；不做引用移除（U-6）；不做跨 GoalChat 引用表。
- 不改 `goal`/`handoff`/`team_member`/`member_assignment`/`cognition_*`/`subject_domain_object_activation` 结构（FK 锚重建除外）。
- 不改 OwnerScope 授权模型（`OwnerScope` XOR + `ensure_scope_access` + `is_active_human` + fail-closed 404 全部沿用，见 HTTP 契约候选授权列）。
- 不执行任何迁移/部署（本任务仅设计）。
