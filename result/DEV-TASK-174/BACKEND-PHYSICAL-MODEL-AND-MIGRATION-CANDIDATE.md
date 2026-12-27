# DEV-TASK-174 — Goal-chat V0.4 后端物理数据模型与 Migration 策略候选

- 日期：2026-12-27（修订轮 1：同日按项目控制会话评审 R1–R8 修订，修订记录见 [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md)）
- 状态：**DRAFT — DEV-TASK-174 交付候选（修订轮 1）；待项目控制会话复审与 Owner 设计验收；不构成实现/迁移授权**
- 语义权威：HCI-01 V0.4 accepted candidate（blob `c7a42492…`）+ ODR + [修订候选](V04-REVISION-CANDIDATES.md)
- 实现基线（审计）：`Idevance/ai-pm/master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`（PR #87 已合并）；goal-chat 代码面 = `crates/pm-application/src/goal_chat/*`（服务层裸 SQL，无独立 repo 层）+ `apps/pm-api/src/pm_goal_chat.rs`；迁移 = `migrations/0076/0077/0078/0083`；约 88 个 goal-chat 测试。
- 设计原则：**数据库级保证 V0.4 全部结构性不变量（1:1 恰好一个、恰属一个、直接子级、active 目标、废除不留指针）；行为不变量（守卫、清指针、owner 不变）由事务 + 约束共同保证；保持 DEV-TASK-168 已合并成员协作行为零回归。**
- 修订轮 1 要点：R1 = 1:1 由「UNIQUE 至多一个」升级为「双向 NOT NULL + 互指 FK（DEFERRABLE）恰好一个」（PM-13）；R2 = 旧 Root Subject 整行迁出 `goal_chat.subject` 进入独立 legacy archive（§4.2，不再以 abolished 行形式留在 Subject 表）；R3 = 全局锁序以「goal_chat 行锁为普适首锁」给出可论证的死锁自由性与逐路径锁矩阵（PM-14）；R4 = 废除侧反向触发器补齐指针约束（PM-10-B）；R5 = 引用进入 Discussion 统一序列空间（PM-5 重写）；R6 = inactive 映射改为证据化 fail-closed（§4.1/§4.5）。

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
- `uq_goal_discussion_one_per_goal_chat` 只保证**至多一个**；「恰好一个」由 PM-13 的反向列 `goal_chat.goal_discussion_id NOT NULL` + 双向 DEFERRABLE FK 闭环（本表 FK 同时改为 `DEFERRABLE INITIALLY DEFERRED`，见 PM-13）。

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
        DEFERRABLE INITIALLY DEFERRED
);
```

- `fk_subject_discussion_subject` 必须 DEFERRABLE：与 PM-13 的反向列 `subject.subject_discussion_id NOT NULL` 构成双向互指 FK，聚合创建事务内任意插入顺序均可（提交边界统一校验）。
- 唯一能进入 `archived` 的事件 = 所属 Subject 成功废除（事务见 PM-11）；分支选择/恢复/取消选择不产生状态变化（I-18）。

### PM-3 `goal_chat.subject`（原地改造）

变更（ALTER）：

1. `RENAME parent_subject_id → derived_from_subject_id`（仅来源关系，OQ-11）。
2. `DROP fork_message_id`（含 FK `fk_subject_fork_message_same_goal_chat` 与配对 CHECK）。
3. status CHECK 换为 `CHECK (status IN ('active','abolished','legacy_inactive'))`；新增 `abolished_at timestamptz` + 形状约束。**R6 修订**：`legacy_inactive` 是预留给迁移分诊的第三值——旧 inactive 语义未经证明等价于 abolished（证据与 fail-closed 规则见 §4.1/§4.5），常规写路径（仅 subject 创建写 'active'、废除事务写 'abolished'）永不产生该值；CHECK 形状：
   ```sql
   ALTER TABLE goal_chat.subject
       ADD CONSTRAINT chk_subject_status_v04 CHECK (status IN ('active','abolished','legacy_inactive')),
       ADD COLUMN abolished_at timestamptz,
       ADD CONSTRAINT chk_subject_abolished_shape
           CHECK ((status = 'abolished') = (abolished_at IS NOT NULL)),
       ADD CONSTRAINT chk_subject_legacy_inactive_shape
           CHECK ((status = 'legacy_inactive') = (abolished_at IS NULL AND derived_from_subject_id IS NOT NULL));
   ```
   `legacy_inactive` 行不可被指针引用（PM-10 的 active 校验拒绝）、不可废除（废除前置 status='active' 拒绝）、不可追加消息（SubjectDiscussion 写前置同拒）——只能整体只读保留，处置归 Owner 决策。
4. 新增「恰好一个 SubjectDiscussion」反向列（R1，与 PM-2 互指；DDL 与迁移回填见 PM-13）：
   ```sql
   ALTER TABLE goal_chat.subject
       ADD COLUMN subject_discussion_id uuid;   -- 回填后 SET NOT NULL + UNIQUE + FK（PM-13）
   ```
5. 新增双指针列（名称为领域概念标识，V0.4 §5.4.3）：

```sql
ALTER TABLE goal_chat.subject
    ADD COLUMN current_direction_child_subject_id  uuid,
    ADD COLUMN final_conclusion_child_subject_id   uuid;
```

6. 新增「直接子级」声明式保证（OQ-08/OQ-10，I-24）——利用复合 FK 把“目标.parent = 本行”编码进引用完整性：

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

- FK 保证：同 GoalChat、直接子级、存在性。NULL 指针（MATCH SIMPLE）放行——可空语义成立。指针 FK 保持 **immediate**（默认）：指针写入不创建行，无需延迟；延迟仅用于 PM-13 的双向互指对。
- 防自指：`CHECK (derived_from_subject_id IS DISTINCT FROM id)`。
- 环防御：derived_from 只能指向他者且 abolish 不删行；Alpha 不提供删除路径，环不可构造；`uq_subject_single_root` 部分唯一索引**删除**（Root 退役，AC-18；根行本身按 §4.2 整行迁出本表）。
- 其余保留：`uq_subject_scope_anchor`、`fk_subject_goal_chat`、`fk_subject_parent_same_goal_chat`（改名列后随改名保持）、title/description/cognition_digest(+version)。
- R2 新增来源留痕列（根行迁出后保留「派生自旧根」的 provenance，FK 指向 archive 表）：
  ```sql
  ALTER TABLE goal_chat.subject
      ADD COLUMN legacy_root_subject_id uuid,
      ADD CONSTRAINT fk_subject_legacy_root
          FOREIGN KEY (tenant_id, goal_chat_id, legacy_root_subject_id)
          REFERENCES goal_chat.subject_legacy_root (tenant_id, goal_chat_id, id);
  ```
  迁移时：旧根的**直接子行** `derived_from_subject_id` 置 NULL 并写 `legacy_root_subject_id`（§4.2）；其余行不受影响。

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

### PM-10-B 废除侧反向触发器（R4：约束覆盖状态转换，不只覆盖指针写入）

PM-10 只在**写入指针**时校验目标 active；若某写路径在废除时遗漏清指针，转换本身不会被拦截。补齐反向约束——status 翻转为 abolished 时校验不存在任何指向本行的父指针：

```sql
CREATE FUNCTION goal_chat.enforce_no_pointer_on_abolish() RETURNS trigger AS $$
BEGIN
    IF NEW.status = 'abolished' AND OLD.status <> 'abolished' THEN
        IF EXISTS (
            SELECT 1 FROM goal_chat.subject p
            WHERE p.tenant_id = NEW.tenant_id
              AND p.goal_chat_id = NEW.goal_chat_id
              AND (p.current_direction_child_subject_id = NEW.id
                   OR p.final_conclusion_child_subject_id = NEW.id)
        ) THEN
            RAISE EXCEPTION 'goal_chat_abolish_leaves_pointer';
        END IF;
    END IF;
    RETURN NEW;
END $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_subject_abolish_no_pointer
    BEFORE UPDATE OF status ON goal_chat.subject
    FOR EACH ROW EXECUTE FUNCTION goal_chat.enforce_no_pointer_on_abolish();
```

- 触发器在**行内语句级**求值：废除事务先清指针（同事务内可见）再翻状态即通过；任何先翻状态后不清指针的路径（含未来新增路径、直连 SQL、手工 psql）都会在数据库层被拒绝——「不留下失效指针」由 PM-11 事务序 + 本触发器 + PM-13 互指 FK 三层闭环。
- 触发器查询走 §5 登记的两个指针反查索引（`(tenant_id, goal_chat_id, current_direction_child_subject_id)` / `…_final_conclusion…`），行数规模 = 父级数，成本可忽略。
- 与应用事务的配合：PM-11 废除事务的正确顺序（先锁父行→清指针→翻状态）保证正常路径一次性通过触发器；触发器只拦截**错误顺序/遗漏清指针**的异常路径。并发正确性由 PM-14 锁序承担（触发器不做并发控制，只做不变量断言）。
- 测试落点：BT-ABS-08（先翻状态不清指针 → 必须数据库异常且事务回滚）、BT-ABS-09（同事务先清后翻 → 通过）、BT-PTR-08（并发指针 PUT vs 废除交错 → 无失效指针提交，见 PM-14 §测试矩阵）。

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
6. 分页游标：统一序号 keyset 游标按目标 Discussion 查询（R5：消息与引用条目共用同一序号空间，引用条目在目标 Discussion 的 `next_sequence` 中占号——见 PM-5「统一呈现模型」与 HTTP 契约 §3.1；原稿「不占用 message 序列」表述废止）。

### PM-5 `goal_chat.context_reference`（新表：显式引用，OQ-02/I-23；R5 修订：进入目标 Discussion 统一序列空间）

```sql
CREATE TABLE goal_chat.context_reference (
    id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id    uuid NOT NULL,
    goal_chat_id uuid NOT NULL,
    target_goal_discussion_id    uuid,   -- 引用被注入的目标 Discussion（二选一）
    target_subject_discussion_id uuid,
    -- R5：引用条目在目标 Discussion 的统一序列空间中占一个序号（与消息同一 next_sequence 计数器分配），
    -- 是统一时间线排序与分页游标的唯一键（见本节末「统一呈现模型」）。
    target_sequence bigint NOT NULL CHECK (target_sequence >= 1),
    source_message_id uuid NOT NULL,       -- 来源消息（其归属 Discussion 即来源，经 join 取得，不落冗余列）
    created_by   uuid NOT NULL REFERENCES core.principal(id),
    created_at   timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT chk_context_reference_target_xor
        CHECK ((target_goal_discussion_id IS NOT NULL) <> (target_subject_discussion_id IS NOT NULL)),
    CONSTRAINT uq_context_reference_scope_anchor UNIQUE (tenant_id, goal_chat_id, id),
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

R7-1 修正（原稿把表达式 UNIQUE 误写成表级 UNIQUE constraint）——两个唯一性均以**有效 PostgreSQL 索引语句**表达：

```sql
-- 同目标同来源不重复建引用（COALESCE 表达式必须用表达式唯一索引，不能写进表级 UNIQUE 约束）
CREATE UNIQUE INDEX uq_context_reference_unique_pair
    ON goal_chat.context_reference (tenant_id, goal_chat_id,
        COALESCE(target_goal_discussion_id, target_subject_discussion_id), source_message_id);

-- 统一时间线序号唯一（消息侧已有 uq_message_*_sequence；引用侧在此对偶）
CREATE UNIQUE INDEX uq_context_reference_gd_target_sequence
    ON goal_chat.context_reference (tenant_id, target_goal_discussion_id, target_sequence)
    WHERE target_goal_discussion_id IS NOT NULL;
CREATE UNIQUE INDEX uq_context_reference_sd_target_sequence
    ON goal_chat.context_reference (tenant_id, target_subject_discussion_id, target_sequence)
    WHERE target_subject_discussion_id IS NOT NULL;
```

- 不复制正文、不转移归属：来源身份=source_message_id（其 discussion_id 为真源）；读面 join 呈现来源标识。**呈现取实时读取**（R5 裁定）：消息正文/归属写入后不可变且 Alpha 无消息删除路径，实时读取结果永远稳定，且满足 V0.4 §4.3「不复制消息正文」——任何内容快照/复制都违反该裁决，故不落 content 列、不做快照表。
- 同 GoalChat 内引用（FK 作用域锚保证）；跨 GoalChat 不在 Alpha 引用语义内（走既有发现/授权机制）。
- 生命周期：创建后持久存在（U-6：移除/撤销语义未定义，本设计不设 removed_at；Owner 决策后可无破坏增量补充）。无「失效」态：来源消息不可删除、来源 Discussion 归档/废除后内容仍可读（NIT-4），引用永远可解析。
- 统一呈现模型（R5 结论，HTTP 契约 §3.1/§3.3 与 UI 规范 §5 同步）：
  - Discussion 可见集 = 自有消息 ∪ 引用条目，按**统一 sequence 排序**：消息 sequence 与引用 target_sequence 来自同一 `next_sequence` 计数器（追加消息与创建引用都在目标 Discussion 行锁下 `next_sequence++` 取号），序号在 Discussion 内跨两类条目唯一且严格递增。
  - 排序键 `(sequence ASC, id ASC)`；分页游标 = 该统一序号（keyset，`WHERE sequence > cursor`）。并发新增只会在游标之后出现，已返回页永不重排——满足「并发新增时分页稳定」。
  - Execution 可见集快照（修订候选 §B §7/§D）随之简化：边界 = 执行开始时源 Discussion 的统一 sequence 上界，单一序号同时覆盖自有消息与引用条目。
  - 引用创建事务：`goal_chat 行 FOR UPDATE → 目标 Discussion 行 FOR UPDATE（取号）→ 校验来源 → INSERT context_reference`（锁序符合 PM-14；不触发 Execution 串行守卫——引用不发起执行，但在途 Execution 的快照边界不会包含其后创建的引用，属预期语义）。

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
2. **R1 新增「恰好一个 GoalDiscussion」反向列**（与 PM-1 互指；完整论证、创建事务配方与迁移回填见 PM-13）：
   ```sql
   ALTER TABLE goal_chat.goal_chat
       ADD COLUMN goal_discussion_id uuid;   -- 回填后 SET NOT NULL + UNIQUE + DEFERRABLE FK（PM-13）
   ```
3. 新增 WriteEpoch（执行持久化契约 §5.2 栅栏）：

```sql
ALTER TABLE goal_chat.goal_chat
    ADD COLUMN write_epoch bigint NOT NULL DEFAULT 1,
    ADD CONSTRAINT chk_goal_chat_write_epoch CHECK (write_epoch >= 1);
```

- 递增时机：GoalChat → completed/cancelled 的同一事务内 `write_epoch = write_epoch + 1`。
- 校验时机：一切异步 Worker 权威写（最终回复追加、Execution Completed 提交、member 结果落库）提交边界同时验证 `goal_chat.status='active' AND write_epoch = claim 时读得的值`；任一不满足即拒绝（与既有 execution claim fencing 叠加，双层防护；claim 事务读取并固定 write_epoch，T3 已有 claim 内读 collaboration_mode 的同型先例）。
- `revision` 列保留（REST 乐观并发读模语义，与 write_epoch 职责分离）。

### PM-11 废除事务（守卫 + 状态 + 清指针原子完成，OQ-09/I-11/I-27；R3/R4 修订：显式按 PM-14 全局锁序取锁）

单一事务，锁获取严格按 PM-14 全局锁序（**goal_chat 行 → 直接父 subject → 目标 subject → 目标 subject_discussion → execution 域**）：

```text
1. LOCK goal_chat 行 FOR UPDATE            -- 普适首锁（PM-14）；验证 status='active'
2. LOCK 直接父 subject 行 FOR UPDATE       -- 由目标行 derived_from_subject_id 解析（唯一父）；
                                           -- 父先于子 = 全局锁序；本行后续步骤 6 要写（清指针）
3. LOCK 目标 subject 行 FOR UPDATE         -- 验证 status='active'
4. LOCK 目标 subject_discussion 行 FOR UPDATE
5. 守卫：EXISTS(execution WHERE source_subject_discussion_id=<目标discussion>
        AND status IN ('queued','running'))  → 任一存在即整体 ROLLBACK，返回 409（不取消、不改状态）
   -- 步骤 1 的 goal_chat 行锁保证守卫与并发 execution 创建互斥（创建必先取 goal_chat 行锁，PM-14）
6. UPDATE subject <父> SET
       current_direction_child_subject_id = NULLIF(current_direction_child_subject_id, <目标id>),
       final_conclusion_child_subject_id  = NULLIF(final_conclusion_child_subject_id,  <目标id>)
   -- 仅直接父（derived_from 指向关系即唯一直接父）；两指针同指则双清；不自动改选（I-27）
   -- 置 NULL 不触发 PM-10 拦截
7. UPDATE subject SET status='abolished', abolished_at=now()
   -- PM-10-B 触发器断言：同事务步骤 6 已清指针 → 通过；任何遗漏清指针的路径在此被数据库拒绝
8. UPDATE subject_discussion SET status='archived', archived_at=now()
9. COMMIT —— 不触碰 message / execution / context_manifest / output / context_reference / team_member（I-14）
   -- 提交边界：PM-13 双向 DEFERRABLE FK 校验（本事务未动互指列 → 直通）
```

- 步骤顺序变更说明（R3）：父行锁定从原稿的步骤 7（隐式由 UPDATE 取锁）提前为显式步骤 2，使废除事务与指针写入事务（goal_chat → 父行 → 目标行 KEY SHARE）取锁顺序完全一致，消除「父行锁」环节的顺序反转可能；R4 触发器要求清指针先于翻状态，故步骤 6/7 次序固定。
- 废除后：消息/Execution/Manifest/Output/context_reference 全部保留可读（archived Discussion 只读；读端点按状态放行只读，NIT-4）；Output owner/provenance 不变（AC-14/AC-25）。
- abolished Subject 不可恢复（无路径，I-13）；重探索=新建 Subject。
- 失效指针不可能提交的完整论证：① 正常路径 = 同事务内步骤 6+7 原子提交；② 异常路径（不清指针直接翻状态）= PM-10-B 触发器拒绝；③ 并发交错 = 任何指针写入事务必须先取 goal_chat 行锁（PM-14），与废除事务在首锁串行化，不存在废除提交后另一事务再写入指向已废除目标指针的窗口（该写入会被 PM-10 的 active 校验再次拒绝——双保险）；④ 直连 SQL/手工操作 = ①②同样生效。

### PM-12 其他写路径事务要点

| 操作 | 事务要点 |
|---|---|
| 创建 GoalChat | 原子创建 goal_discussion 行 + goal_chat 行（预生成双 id，PM-13 配方；**不创建任何 Subject**，AC-01）；collaboration_mode 缺省 single_lead |
| 创建 Subject / 派生 | goal_chat 行 FOR UPDATE（status=active）→ 原子创建 subject 行 + subject_discussion 行（预生成双 id，PM-13 配方）；零继承（无引用行写入，AC-02/07）；派生仅写 derived_from_subject_id；无锚点参数（OQ-11）；幂等：新增可选 `client_request_id`（同租户同 GoalChat 作用域唯一部分索引 `uq_subject_client_request`，命中即重放返回原 Subject——R7-5 幂等一致性补齐） |
| 追加消息 | goal_chat 行 FOR UPDATE（status=active）→ discussion 行 FOR UPDATE（next_sequence++）→ INSERT message（seq=旧值）→（需要团队处理时）同事务 INSERT execution（queued，绑定源 Discussion+消息）→ COMMIT；幂等：client_submission_id 命中即重放返回原 Message+Execution |
| 创建引用 | goal_chat 行 FOR UPDATE（status=active）→ 目标 discussion 行 FOR UPDATE（next_sequence++ 取 target_sequence）→ 校验来源（同 GoalChat、来源≠目标）→ INSERT context_reference → COMMIT；同对重复：命中 `uq_context_reference_unique_pair` 幂等返回既有引用（不取新序号） |
| 指针设置/改选/清空 | goal_chat 行 FOR UPDATE → subject 行 UPDATE（单维度，只动指定列；FK 校验对目标行取 FOR KEY SHARE）；PM-10 触发器 + FK 兜底；不触碰任何其他行（I-18/I-26） |
| 正式命名 | goal_chat 行 FOR UPDATE → subject 行 UPDATE（title + `official_name_confirmed_by`=调用者 principal + `official_name_confirmed_at`=now()）；确认事实由**服务端身份上下文**生成（R7-2：active-human 调用专用命名路由即确认动作，不信任客户端布尔标记）；Goal 命名沿用既有 confirm 路由（已有确认语义）；AI/Worker 拒绝在服务层 is_active_human 前置。subject 增列：`ALTER TABLE goal_chat.subject ADD COLUMN official_name_confirmed_by uuid REFERENCES core.principal(id), ADD COLUMN official_name_confirmed_at timestamptz;`（迁移回填：创建者为初始确认人） |
| GoalChat 终态 | 前置：无 queued/running execution（沿用既有规则）；completed 递增 write_epoch 同事务提交；cancelled 同事务取消 queued、标记 running 取消请求并递增 write_epoch |
| 异步最终回复 | Worker 持 claim（execution fencing）→ 提交边界验证 goal_chat.status='active' AND write_epoch 匹配 → INSERT team_reply message（源 Discussion，新 seq）+ UPDATE execution completed + FinalTeamMessageId 同事务（唯一最终回复索引兜底） |

**终态统一行为矩阵（R7-3）**：GoalChat ∈ {completed, cancelled} 时——所有用户写（追加消息、创建 Subject/引用、指针 PUT、命名 PUT、废除 POST、collaboration-mode PATCH）一律 `409 goal_chat_not_active`（ abolish 亦拒：终态无废除意义）；历史读取（消息/引用时间线、Discussion 元数据、Subject 树、Execution/Output/manifest 审计读）全部照常放行；Worker 权威写由 write_epoch 栅栏拒绝（PM-9）。complete/cancel 自身前置不变（无 queued/running execution；cancel 同事务取消 queued、请求取消 running）。

### PM-13 1:1「恰好一个」约束（R1：GoalChat↔GoalDiscussion、Subject↔SubjectDiscussion）

原稿仅 `UNIQUE (tenant_id, goal_chat_id)` / `UNIQUE (tenant_id, subject_id)`，只能保证**至多一个**。R1 升级为**双向互指 + 双 NOT NULL** 的声明式闭环——「至少一个」由反向列 NOT NULL 承担，「至多一个」由正向 UNIQUE 承担，两者在**同一提交边界**由 DEFERRABLE FK 统一校验：

```sql
-- GoalChat 侧（PM-9）：回填后执行
ALTER TABLE goal_chat.goal_chat
    ALTER COLUMN goal_discussion_id SET NOT NULL,
    ADD CONSTRAINT uq_goal_chat_one_goal_discussion UNIQUE (tenant_id, goal_discussion_id),
    ADD CONSTRAINT fk_goal_chat_goal_discussion
        FOREIGN KEY (tenant_id, goal_discussion_id)
        REFERENCES goal_chat.goal_discussion (tenant_id, goal_chat_id, id)
        DEFERRABLE INITIALLY DEFERRED;

-- Subject 侧（PM-3）：回填后执行
ALTER TABLE goal_chat.subject
    ALTER COLUMN subject_discussion_id SET NOT NULL,
    ADD CONSTRAINT uq_subject_one_subject_discussion UNIQUE (tenant_id, subject_discussion_id),
    ADD CONSTRAINT fk_subject_subject_discussion
        FOREIGN KEY (tenant_id, goal_chat_id, subject_discussion_id)
        REFERENCES goal_chat.subject_discussion (tenant_id, goal_chat_id, id)
        DEFERRABLE INITIALLY DEFERRED;

-- 对偶正向 FK 改为可延迟（建表/迁移时声明）：
-- goal_discussion.fk_goal_discussion_goal_chat → DEFERRABLE INITIALLY DEFERRED
-- subject_discussion.fk_subject_discussion_subject → DEFERRABLE INITIALLY DEFERRED（见 PM-2）
```

| 设计问项 | 答案 |
|---|---|
| 为何双向互指 FK 而非延迟约束触发器？ | 触发器方案（AFTER INSERT/UPDATE 校验 EXISTS 子行）可被会话级 `ALTER TABLE … DISABLE TRIGGER` 旁路，且校验时机分散；互指 FK 是声明式的，提交边界**必然**校验，不可被应用代码绕过。触发器保留给 FK 表达不了的规则（PM-10/PM-10-B 的 status 校验）。 |
| NOT NULL 为何不可延迟？ | PostgreSQL 的 NOT NULL 是即时列约束，无 DEFERRABLE 形态；因此创建事务必须**预生成双 id** 并在两行 INSERT 中直接携带对方 id（值非空即可，FK 到提交边界才校验）。 |
| 聚合创建事务执行顺序 | ① 应用层预生成 `chat_id`/`discussion_id`（与 `subject_id`/`sd_id`）→ ② INSERT goal_discussion（携带 chat_id）→ ③ INSERT goal_chat（携带 discussion_id）→ ④ COMMIT（两个 DEFERRABLE FK + 两个 UNIQUE 同时校验）。②③ 可任意交换（延迟 FK 对顺序不敏感）；UNIQUE 为即时索引，并发事务各建各聚合永不冲突。 |
| 并发创建如何防止重复 | 同一 GoalChat 的重复 discussion：`uq_goal_discussion_one_per_goal_chat` 即时拒绝；同一 Subject 的重复 SD：`uq_subject_discussion_one_per_subject` 即时拒绝。跨请求「同聚合建两次」是 API 幂等域（chat 创建沿用现行行为；subject 创建新增 `client_request_id` 幂等键，见 PM-12 表）。 |
| 删除/归档时如何保持 | Alpha 无任何 DELETE 路径（审计证据：goal-chat 域全部写路径为 INSERT/UPDATE 状态列，无行删除，见 PM-14 矩阵来源行）；GoalChat 终态与 Subject 废除均为 status 翻转，不动互指列。**若未来引入删除**：必须在单事务内同删两行（延迟 FK 使行序无关），并先删下游 message/execution/output/reference——在此显式登记为实现任务的设计红线。 |
| 迁移时如何保持 | §4.5 步骤在全部回填完成后统一 `SET NOT NULL + ADD FK`，迁移单事务提交边界一次校验全库；任何回填遗漏（如某 chat 无 discussion）都会使迁移整体失败回滚——约束即迁移自检。 |
| 对应集成测试 | BT-GC-02：聚合创建后双行互指成立，拆对（直连 SQL 删任一行）的事务提交失败（验证 FK 生效）；BT-GC-03：并发 8 事务聚合创建 → 全部成功且互指完整；BT-SJ-03：同 Subject 重复 SD 被唯一索引拒绝；BT-MIG-04：迁移 fixtures 上回填后 NOT NULL/FK 生效。 |

### PM-14 全局锁序与并发交错（R3：以实际 SQL 访问顺序验证，不停留于文档声明）

**全局锁序（所有 goal-chat 写事务统一）**：

```text
goal_chat 行 (FOR UPDATE，普适首锁)
  → 直接父 subject 行 (FOR UPDATE；他人仅引用时为 FOR KEY SHARE)
    → 目标子 subject 行 (FOR UPDATE；FK 校验取 FOR KEY SHARE)
      → subject_discussion 行 (FOR UPDATE)
        → goal_discussion / message / execution / member_assignment / output / context_reference
          （均为按 PM-12 配方的行锁或新行 INSERT；INSERT 的 FK 校验对被引用行取 FOR KEY SHARE）
```

死锁自由论证（三段）：
1. **普适首锁**：每个写事务的第一把锁都是同一聚合的 goal_chat 行 FOR UPDATE（创建新聚合除外——无既有行可锁，锁集为全新行）。任何事务在持有其他域行锁之前先过这道闸 → 同一 GoalChat 内全部写事务在该行完全串行化，域内等待环不可构造。
2. **跨聚合无共享行**：goal-chat 域全部行以 (tenant_id, goal_chat_id) 作用域锚定（FK 均带复合租户锚），不同 GoalChat 的事务锁集不相交；Worker claim/finalize 也以 goal_chat 行为首锁（现行代码事实：claim 预扫 + 逐候选事务 `GoalChat FOR UPDATE → Execution FOR UPDATE SKIP LOCKED`，`finalize_completed` 同序——审计报告 §5）。
3. **FK 隐式锁不破坏序**：INSERT/UPDATE 触发的 FK 校验对被引用行取 FOR KEY SHARE（message INSERT → discussion 行；subject INSERT → goal_chat 行 + 父 subject 行；指针 UPDATE → 目标 subject 行）。KEY SHARE 与 FOR UPDATE 冲突时只会阻塞等待：等待方要么自身尚未取得 goal_chat 首锁（不持有其他域锁，不成环），要么已持首锁（对方不可能同时持首锁反向等待它）。等待图无环。

**逐路径锁获取矩阵**（与 PM-12 一一对应；「隐式」= FK/触发器产生的锁）：

| 写路径 | 显式取锁（顺序） | 隐式锁 | 串行化点 |
|---|---|---|---|
| 创建 GoalChat 聚合 | 无（全新行 INSERT×2，预生成双 id） | goal_chat 行 KEY SHARE（discussion FK）；提交边界延迟 FK 读校验（无锁） | 新聚合，无竞争 |
| 创建 Subject/派生 | goal_chat FOR UPDATE →（新行 INSERT×2） | goal_chat 行 KEY SHARE、父 subject 行 KEY SHARE（derived_from FK） | goal_chat 行 |
| 追加消息 | goal_chat FOR UPDATE → discussion FOR UPDATE → INSERT message → INSERT execution | discussion 行 KEY SHARE×2、message 行 KEY SHARE（execution FK，新行） | goal_chat 行 |
| 创建引用 | goal_chat FOR UPDATE → 目标 discussion FOR UPDATE → INSERT reference | discussion 行 KEY SHARE、source message 行 KEY SHARE | goal_chat 行 |
| 指针 PUT | goal_chat FOR UPDATE → subject（父）行 FOR UPDATE | 目标 subject 行 KEY SHARE（FK 校验）；PM-10 触发器对目标行读（无锁） | goal_chat 行 |
| 废除（PM-11） | goal_chat FOR UPDATE → 父 subject FOR UPDATE → 目标 subject FOR UPDATE → 目标 SD FOR UPDATE | 无额外（守卫 EXISTS 走索引读） | goal_chat 行 |
| 正式命名 | goal_chat FOR UPDATE → subject 行 FOR UPDATE | principal 行 KEY SHARE | goal_chat 行 |
| Execution claim（现行） | goal_chat FOR UPDATE → execution FOR UPDATE SKIP LOCKED | — | goal_chat 行 |
| Worker finalize/最终回复（现行 + write_epoch） | goal_chat FOR UPDATE → execution FOR UPDATE（fenced）→ INSERT team_reply | discussion 行 KEY SHARE | goal_chat 行 |
| GoalChat 终态（complete/cancel） | goal_chat FOR UPDATE → execution 行 UPDATE（cancel queued / 请求取消 running） | member_assignment 行（现行语义） | goal_chat 行 |

**并发交错测试矩阵（BT-CONC 系列；实现任务交付，双会话 + 屏障 + 延迟注入扩大窗口）**：

| 用例 | 交错设计 | 断言 |
|---|---|---|
| BT-CONC-01 | 指针 PUT(T) 与废除(T) 同时起跑 | 恰一成功：废除先提交 → PUT 得 409 `pointer_target_not_active`；PUT 先提交 → 废除正常清指针；终态无指针指向 abolished |
| BT-CONC-02 | PUT(A)、PUT(B) 与废除(B) 三方交错 | 无死锁（统一受害者时客户端按既有 409 重试语义收敛）；最终指针状态与提交序一致 |
| BT-CONC-03 | 废除(S) 与向 S 的 SD 追加消息同时 | 恰一成功；失败侧 409（对应 `subject_execution_in_flight` / `discussion_archived`）；无半提交 |
| BT-CONC-04 | 废除(S) 与为 S 创建 queued Execution 同时 | 恰一成功；废除成功 ⇔ 无在途执行（守卫不可逃逸，AC-12 并发窗口） |
| BT-CONC-05 | 废除(S) 与派生子 Subject（父=S）同时 | 两者皆可完成（派生不依赖 S 存活），无死锁；派生零继承不变 |
| BT-CONC-06 | Worker claim(S 的 execution) 与废除(S) 同时 | claim 先提交 → 废除 409；废除先提交 → claim 按现行 fencing/Superseded 语义收敛 |
| BT-CONC-07 | 双废除(S) 并发 | 恰一 200，另一 409 `subject_not_active`；SD 恰一次 archived |
| BT-CONC-08 | Worker 最终回复提交 vs GoalChat complete 同时 | write_epoch/fencing 二选一生效：回复入库且 execution completed，或回复被拒；无「回复写入终态聚合」 |
| BT-CONC-09 | 引用创建 vs 同 Discussion 追加消息并发 | 统一序号互不重复（next_sequence 取号互斥）；时间线无空洞无重号 |
| BT-CONC-10 | 全用例组合回归 | 任何交错终态满足：无指针→abolished、无孤儿 SD/GD、守卫无逃逸、唯一最终回复不变式 |

证明义务（实现任务验收项）：以上用例以真实并发连接执行（非模拟单线程），每例 ≥50 次交错重复零失败；若出现死锁即设计缺陷、回本任务返工（首锁串行化论证下预期为零）。

## 3. 与 DEV-TASK-168 已合并行为的兼容边界（零回归声明）

| 已合并行为（master@05cbe10f） | 本设计的处置 |
|---|---|
| member_team 编排（plan→members→synthesis、DAG 依赖、失败隔离、MAX 4 分派/并发 2/重试 2） | 不触碰；member_assignment FK 随 execution 锚改造重建，语义不变 |
| fencing：claim_generation + lease 四元组 + deadline 领取 | 保留全部；write_epoch 为叠加的第二层栅栏（见 PM-9），不改 claim 语义 |
| GoalChat 级 collaboration_mode（单/多成员，任意时刻可切、in-flight 按 claim 值走完） | 保留于 goal_chat 行；与 GoalDiscussion 无 member 维度（OQ-05）正交：collaboration_mode 是 GoalChat 执行编排属性，不是 Discussion 权限继承 |
| usage 记账挂 context_manifest | 保留（PM-7） |
| Execution 级取消（fenced queued/running）、参与视图安全子集、collaboration-mode PATCH | 路由/语义保留（HTTP 契约候选列为既有端点） |
| `uq_execution_one_active_per_subject` → per-Discussion | 语义等价重锚定（同 Discussion 串行）；既有测试用例同步重写（实现 Task 验证基线声明） |

## 4. Migration 策略候选（R2/R6 修订版：Root Subject 迁出 + inactive 证据化处置）

### 4.0 迁移身份与边界

- 迁移文件：新增 `migrations/0084_goal_chat_v04_discussion_model.sql`（单一自包含迁移，ai-pm 迁移于启动时顺序执行）。编号依据（复核于 2026-12-27）：ai-pm `migrations/` 实况 = 本地最高 `0082_team_application.sql`（HEAD `a226774d`），`origin/master@05cbe10f` 追加 `0083_goal_chat_member_collaboration.sql` → **下一个编号 = 0084**；实现 Task 开工时以 `ls migrations/` 再次复核取号。
- **非 goal_chat 表零触碰**（0079/0080/0081/0082 及其余全部域不动，任务契约 §2.4 约束）。
- 单一事务 DDL+DML：任一步失败整体回滚，不产生半迁移态。

### 4.1 R6 前置证据：旧 `inactive` 的语义核验结论（fail-closed 依据）

对 `Idevance/ai-pm` 做了定向代码审计（本地 HEAD `a226774d` 全量 grep + `origin/master@05cbe10f` 复核，证据行号两版一致；无 alpha 数据库访问权限，**数据库实际行分布未核验**，如实声明）：

| 证据 | 位置（@05cbe10f / 本地 a226774d） | 结论 |
|---|---|---|
| subject.status 唯一定义 | `migrations/0076_goal_chat.sql:99,104`：`status text DEFAULT 'active' NOT NULL` + `CHECK (status IN ('active','inactive'))` | 旧域仅两值；`inactive` 从未被任何迁移回填 |
| subject.status 全部写入点 | `crates/pm-application/src/goal_chat/mod.rs:373-376`（根创建）、`mod.rs:536-539`（fork 创建）——两处 INSERT 均写 `'active'`；全库仅有的两条 `UPDATE goal_chat.subject`（`cognition.rs:203-208`、`:233-240`）只动 cognition 列 | **`inactive` 无任何代码写入点**；不存在「用户显式废除」「切换连带置 inactive」「历史兼容回填」中的任何一条路径 |
| 切换语义 | `mod.rs:563-564` 注释 + `select_subject`（`:565-609`）：切换只改 `goal_chat.current_subject_id` 指针，明确不改任何 Subject 状态；`:593` 存在防御性 `subject_inactive` 冲突守卫（无任何测试/代码路径可触发） | 「普通切换」不产生 inactive |
| 同名异义（不得混淆） | `0078_goal_chat_domain_context.sql:30-52` `subject_domain_object_activation.state ∈ (active,inactive)`（领域对象绑定行，`activation.rs:133` 写入）；`0019` context-item lifecycle；`core.principal.is_active` | 这三处的 inactive 与 subject.status 无关，**不参与本迁移** |
| 设计语义定位 | `docs/设计/HCI-01-Goal-chat-1.0-Alpha-设计基线-V0.1.md` §6.2 开放问题 5：「Inactive Subject 与当前执行完成、当前 Subject 切换之间的边界体验」——旧模型自己将 inactive 语义列为**未决开放问题** | 旧 `inactive` ≠ 已接受的新 `abolished`（后者 = 用户二次确认、不可逆终态、清直接父指针、守卫拒在途执行）；两者无证明等价性 |

**结论与迁移规则（R6）**：数据中若存在 `inactive` 行，其来源只能是非代码途径（手工 SQL/外部工具/未知历史），语义不可判定 → **不得映射为 abolished**。规则：
1. 迁移内置守卫：`SELECT count(*) FROM goal_chat.subject WHERE status='inactive'` > 0 时 `RAISE EXCEPTION` 整体中止（§4.4 步骤 G-2）——预期值为 0（无写入点）；
2. 中止后的分诊程序（Owner 参与的显式决策，§4.5.3）：逐行盘点 → 若 Owner 确认某批行等价于「用户废除」才可显式改判 abolished；否则迁入 `legacy_inactive` 保留态（CHECK 已预留该值，见 PM-3，只读、不可指针引用、不可废除、不可追加）；
3. 无论走哪条路径，旧 status 原值不入 `abolished_at` 推断链——abolished 的 abolished_at 只能来自废除事务的 now()，**迁移永不伪造废除时间**。

### 4.2 R2 设计：旧 Root Subject 整行迁出 Subject 表（legacy archive 承载）

旧 root（`parent_subject_id IS NULL AND fork_message_id IS NULL`）在新模型中不存在对应物，且 R1 的「恰好一个」约束要求每行 Subject 必有 SubjectDiscussion——root 行**不能**以 abolished 行形式留在 `goal_chat.subject`（原稿方案废除，评审 R2 指出其与新约束冲突）。迁出方案：

```sql
-- 归档表（保留原列语义 + 迁移留痕；主键=原 subject.id，身份可追溯）
CREATE TABLE goal_chat.subject_legacy_root (
    id uuid PRIMARY KEY,                    -- 原 root subject id（原样保留）
    tenant_id uuid NOT NULL,
    goal_chat_id uuid NOT NULL,
    title text,
    description text,
    status_old text NOT NULL,               -- 迁出时旧 status 原值（'active'）
    cognition_digest jsonb,
    cognition_digest_version bigint NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    archived_at timestamptz NOT NULL DEFAULT now(),   -- 迁出时间（非废除时间，语义不同）
    migrated_by text NOT NULL DEFAULT 'migration_0084',
    CONSTRAINT uq_subject_legacy_root_anchor UNIQUE (tenant_id, goal_chat_id, id)
);

-- Root 的 domain-object activation / cognition_refresh 行随行迁出（外键不可悬空，也不得丢历史）
CREATE TABLE goal_chat.subject_domain_object_activation_legacy_root
    (LIKE goal_chat.subject_domain_object_activation INCLUDING ALL);
CREATE TABLE goal_chat.cognition_refresh_legacy_root
    (LIKE goal_chat.cognition_refresh INCLUDING ALL);
```

配套处置（迁移内顺序见 §4.4）：
1. **root 的消息** → 归入 GoalDiscussion（V0.4 §3.3：Goal 级讨论由 GoalDiscussion 承担）；
2. **root 的 Execution/Output** → 经「源消息的新 Discussion 键」重锚定/改写 provenance 为 goal_discussion（owner 恒 GoalChat 不变，I-09）；
3. **root 的 activation / cognition_refresh 行** → 整行复制进对应 legacy 表后从现行表删除（无孤儿、无丢失；读历史用 UNION 视图或显式双表查询——由实现 Task 提供只读 UNION 视图 `goal_chat.subject_domain_object_activation_all` / `cognition_refresh_all`）；
4. **root 的直接子行** → `derived_from_subject_id` 置 NULL，改写 `legacy_root_subject_id`（PM-3 新列，FK → archive 表锚）保留「派生自旧根」的来源事实；
5. **root 行本体** → 复制进 `subject_legacy_root` 后从 `goal_chat.subject` 删除；`uq_subject_single_root` 部分唯一索引随迁移删除（AC-18）；
6. `subject_legacy_root` 永不参与新模型任何读/写路径（Subject 树、指针、可见性、Execution、Output 均不再可达它）；唯一入口 = legacy 审计查询与上述 UNION 视图。

**备选 B（保留 Owner 知情点）**：若 Owner 更倾向清空重建（drop 全部 goal_chat 表再建、不迁数据），作为备选随设计验收指定；两案均不触碰非 goal_chat 数据。

### 4.3 逐表映射矩阵（确定性重建；迁移对象数据全部为 dev/test/alpha-TEST 数据——V0.4 D-02/D-03「无历史数据迁移需求」针对的生产历史数据不存在，但测试数据仍按不丢失、不孤儿、不改 owner 处置）

| 旧对象 | 映射 |
|---|---|
| goal_chat 行 | 保留；`current_subject_id` 列删除（值不映射，U-1）；`write_epoch=1`；新增 `goal_discussion_id` 反向列回填后 NOT NULL（PM-13）；其余列不动 |
| main_conversation 行 | 每行 → 同 goal_chat 的 `goal_discussion` 行，**沿用原 id**（身份连续，便于追溯）；原 `next_sequence` 弃用（统一序列重取号） |
| subject 行（root：parent/fork 双 NULL） | **整行迁出**：复制进 `subject_legacy_root`（含 status_old 原值）；不创建 SubjectDiscussion；其消息 → goal_discussion；其 output provenance → goal_discussion；其 activation/cognition_refresh 行迁入对应 legacy 表；行从 `goal_chat.subject` 删除；`uq_subject_single_root` 索引删除（AC-18） |
| subject 行（derived，active） | 保留；`derived_from_subject_id` = 旧 parent（父为 root → 置 NULL + `legacy_root_subject_id` 留痕）；status 保持 `active`；新建 1:1 `subject_discussion`（active） |
| subject 行（derived，inactive） | **不映射，守卫中止**（§4.1 规则 1，预期 0 行）；分诊程序见 §4.5.3 |
| message 行 | `conversation_id+subject_id` → 目标 Discussion：subject 为 root 的消息 → goal_discussion；其余 → 该 subject 的 subject_discussion；`sequence` 按「旧 conversation sequence 升序，同序号内按旧 subject_id、id 升序」的确定性排序在各新 Discussion 内重编号 1..n；client_submission/fingerprint/execution 绑定列原样保留；旧列待根行删除后统一 DROP |
| execution 行 | source 锚 = 源消息的新 Discussion 键（经 message join 重锚定）；静止守卫保证无非终态行；claim/lease/attempt/failure/deadline 原样；id 不变（member_assignment/handoff 引用无感） |
| output 行 | provenance：源 subject 为 root → `provenance_goal_discussion_id`；否则该 subject 的 subject_discussion；`source_subject_id` 列删除；**owner（goal_chat_id）与全部业务列不变（I-09/AC-25）**；output_source 行原样（message FK 随新锚重建，message id 不变） |
| goal / handoff / context_manifest / output_source / team_member / member_assignment / subject_domain_object_activation（非 root）/ cognition_refresh（非 root） | 行与 id 原样保留；涉及被改列/FK 的仅做锚重建（subject 列改名随迁）；root 的 activation/refresh 行迁 legacy 表（§4.2） |
| context_reference | 新表无旧数据（旧模型无显式引用实体；fork 可见性语义随模型退役，不转换——历史可见性差异在 TEST 数据上可接受，Owner 知情点④） |
| 双指针 | 全部 NULL 起步（旧 current_subject_id 不映射，U-1；不伪造任何「当前方向/最终结论」初值） |
| `official_name_confirmed_by/at` | 旧 subject 无创建者列，**存量行置 NULL**（命名确认人不可追溯，不伪造——Owner 知情点⑤）；新写路径按 PM-12 服务端生成 |

### 4.4 确定性执行顺序（单事务内；每步均为幂等失败点，任一步异常整体回滚）

```text
G-1 静止守卫：execution.status IN ('queued','running') 或 cognition_refresh.status IN ('queued','running')
    任一存在 → RAISE 中止（worker 停止且队列排空后才可执行）
G-2 inactive 守卫：count(subject WHERE status='inactive') ≠ 0 → RAISE 中止（§4.1；分诊见 §4.5.3）
S1  建 new 表：goal_discussion、subject_discussion（FK 按 PM-1/PM-2，对偶 FK DEFERRABLE）、
    context_reference、subject_legacy_root、*_legacy_root 两张 archive 表
S2  goal_discussion ← main_conversation（沿用 id；逐 chat 恰一行，主表 UNIQUE 校验）
S3  subject_discussion ← 每个 active subject（新 id；唯一约束兜底恰一）
S4  Root 归档：root 行+其 activation/refresh 行复制 → legacy 表；root 的直接子行
    derived_from 置 NULL + legacy_root_subject_id 留痕；删 live 表中的 root activation/refresh 行
S5  message 回填双列（root→GD，否则→SD）+ 统一重编号（§4.3 排序键）
S6  execution 源锚回填（join message 新锚）；output provenance 回填
S7  删旧列及其 FK/索引：goal_chat.current_subject_id；message.conversation_id+subject_id；
    execution.conversation_id+source_subject_id；output.source_subject_id
S8  删 root subject 行（至此所有引用它的列/FK 已移除或已改指；FK 完整性校验通过）
S9  subject 改造：parent→derived_from 改名；删 fork 列与配对 CHECK；status CHECK 换
    (active,abolished,legacy_inactive)；加 abolished_at+形状约束；加 subject_discussion_id 回填+
    NOT NULL+UNIQUE+DEFERRABLE FK（PM-13）；加 legacy_root_subject_id FK；加双指针列+
    uq_subject_child_addressable+双指针 FK（immediate）；加 official_name 确认列；
    加 uq_subject_client_request 部分唯一索引
S10 goal_chat 改造：goal_discussion_id 回填+NOT NULL+UNIQUE+DEFERRABLE FK（PM-13）；write_epoch
S11 execution/output FK 重建到新 Discussion 锚；per-Discussion 串行守卫部分唯一索引（PM-6）
S12 context_reference 索引（uq_context_reference_unique_pair 表达式唯一索引 + 两个 target_sequence 唯一索引，PM-5）
S13 触发器：PM-10（active 目标）+ PM-10-B（废除无指针）
S14 DROP TABLE main_conversation
S15 事务内不变量断言（DO 块，§4.5.2 清单）→ COMMIT
```

### 4.5 守卫、验证 SQL 与分诊程序

**4.5.1 迁移前盘点（runbook 只读预检，结果留档）**：

```sql
SELECT 'subjects_total' k, count(*) FROM goal_chat.subject
UNION ALL SELECT 'subjects_root', count(*) FROM goal_chat.subject WHERE parent_subject_id IS NULL AND fork_message_id IS NULL
UNION ALL SELECT 'subjects_inactive', count(*) FROM goal_chat.subject WHERE status = 'inactive'
UNION ALL SELECT 'subjects_derived_active', count(*) FROM goal_chat.subject WHERE parent_subject_id IS NOT NULL AND status = 'active'
UNION ALL SELECT 'messages', count(*) FROM goal_chat.message
UNION ALL SELECT 'executions_nonterminal', count(*) FROM goal_chat.execution WHERE status IN ('queued','running')
UNION ALL SELECT 'refresh_nonterminal', count(*) FROM goal_chat.cognition_refresh WHERE status IN ('queued','running')
UNION ALL SELECT 'outputs', count(*) FROM goal_chat.output
UNION ALL SELECT 'activations', count(*) FROM goal_chat.subject_domain_object_activation;
```

**4.5.2 迁移事务尾不变量断言（S15 DO 块，逐条 RAISE 即整体回滚）**：

```sql
-- 1) 恰一约束：无缺 SD 的 Subject / 无缺 GD 的 GoalChat（PM-13 生效前置）
-- 2) 恰属一个：message 双归属列 XOR 全表成立，且无 NULL
-- 3) Root 清零：subject 中 parent/fork 双 NULL 行数 = 0；subject_legacy_root 行数 = 预检 subjects_root
-- 4) 归档完整：两张 legacy 表行数 = 迁移前 live 表中 root 行数（按预检/事务内计数比对）
-- 5) 序列连续：每个 discussion 的 message/reference 统一序号恰为 1..n 无空洞无重号
-- 6) 双指针全 NULL； abolished/legacy_inactive 行数 = 0（G-2 通过时）
-- 7) message/conversation_id、subject_id 等旧列不存在（信息_schema 断言）
-- 8) main_conversation 不存在；output owner 列值迁移前后逐行一致（事务内比对计数+聚合校验和）
```

**4.5.3 inactive 分诊程序（仅在 G-2 中止后执行；Owner 参与的显式决策，不得静默继续）**：

```sql
SELECT s.id, s.tenant_id, s.goal_chat_id, s.title, s.status, s.created_at, s.updated_at,
       (SELECT count(*) FROM goal_chat.message m WHERE m.subject_id = s.id) AS message_count
FROM goal_chat.subject s WHERE s.status = 'inactive'
ORDER BY s.goal_chat_id, s.created_at;
```
逐批处置选项（写入分诊记录后重跑迁移）：(a) Owner 确认等价于用户废除 → 预置 `status='abolished'` + `abolished_at=updated_at` **并在分诊记录留痕改判依据**（仅此路径允许，属 Owner 显式授权的改判，非迁移自动行为）；(b) 语义不可判定 → 预置 `status='legacy_inactive'`（只读保留；该值已被新 CHECK 接纳，不阻塞后续迁移；后续处置归 Owner）。

**4.5.4 迁移后核验（runbook 只读）**：4.5.1 同型查询复跑（subjects_root=0、inactive=0 或=分诊改判数）+ §4.5.2 断言的只读复验 + 抽样比对（同 chat 消息数/正文校验和迁移前后一致）。

### 4.6 失败恢复、回滚与 fixtures 测试要求

- 回滚：迁移前 `pg_dump` goal_chat schema（TEST 环境操作规程由部署 Task 承载，不在本任务执行）；迁移为单事务 DDL+DML，失败自动整体回滚，重跑前先按 4.5.1 复盘。中断恢复 = 无（事务原子性保证无中间态；不存在需前滚的 journal）。
- fixtures 测试（实现任务 BT-MIG 系列，0076–0083 旧 schema 种子数据上运行 0084）：BT-MIG-01 正常路径确定性（同 dump 重复迁移结果逐表一致）；BT-MIG-02 inactive 种子 → G-2 中止且全库回滚；BT-MIG-03 非终态 execution 种子 → G-1 中止；BT-MIG-04 迁移后 PM-13/PM-10/PM-10-B 约束全部生效（拆对/违例写入被拒）；BT-MIG-05 root 归档完整性（计数+字段抽样）；BT-MIG-06 重编号保序（旧序在新序单调）。

**Owner 知情点（随设计验收确认，修订轮 1 更新）**：① 旧 goal-chat 测试数据经映射保留（消息正文/归属/执行/Output 不丢、Output owner 不变），但旧 fork 可见性语义与旧 Sequence 连续性不保留（统一重编号）；② root 行整行迁出 Subject 表进 `subject_legacy_root`（不在新模型任何读写路径出现，经 legacy 审计查询/UNION 视图可追溯）；③ 备选 B（清空重建）仍可由 Owner 在验收时指定；④ fork 可见性历史不转换（TEST 数据可接受）；⑤ 存量 subject 的 `official_name_confirmed_by` 置 NULL（旧模型无创建者记录，不伪造确认人）；⑥ 若数据库存在 inactive 行（代码路径不可能产生），迁移将中止并触发 §4.5.3 Owner 分诊。

## 5. 索引与查询面清单

| 用途 | 索引 |
|---|---|
| Discussion 统一时间线分页（消息+引用，R5） | `uq_message_*_sequence`（tenant+discussion+sequence）+ `uq_context_reference_*_target_sequence` 两个唯一索引即 keyset 扫描路径 |
| Subject 树读取 | 现行 `idx_subject_parent` 改名为 `(tenant_id, goal_chat_id, derived_from_subject_id) WHERE derived_from_subject_id IS NOT NULL` |
| 指针直接子级校验 | `uq_subject_child_addressable`（FK 依赖） |
| 废除侧指针反查（PM-10-B 触发器） | `idx_subject_pointer_current (tenant_id, goal_chat_id, current_direction_child_subject_id)`；`idx_subject_pointer_final (tenant_id, goal_chat_id, final_conclusion_child_subject_id)` |
| 废除守卫 | `uq_execution_one_active_per_subject_discussion` 部分索引命中守卫 EXISTS |
| claim 候选 / lease 过期 | 现行两个执行索引保留 |
| 引用读取 | `(tenant_id, goal_chat_id, COALESCE(target gd|sd), created_at)` 普通索引 + 唯一表达式索引（PM-5） |
| Output 列表 | 现行 `idx_output_retained` 保留 |

## 6. 明确不做（边界）

- 不引入事件溯源/新消息容器（执行契约 §2.3 保留）。
- 不做 current_discussion 持久化（U-1 缺省）；不做引用移除（U-6）；不做跨 GoalChat 引用表；引用不做内容快照/复制列（实时读取，R5）。
- 不改 `goal`/`handoff`/`team_member`/`member_assignment`/`cognition_*`/`subject_domain_object_activation` 结构（FK 锚重建、root 行迁 legacy 表除外）。
- 不改 OwnerScope 授权模型（`OwnerScope` XOR + `ensure_scope_access` + `is_active_human` + fail-closed 404 全部沿用，见 HTTP 契约候选授权列）。
- 不为存量数据伪造任何事实：不伪造 abolished（inactive 未证明不映射，R6）、不伪造命名确认人（R7-2）、不伪造双指针初值（U-1）、不伪造废除时间（abolished_at 只能来自废除事务）。
- 不执行任何迁移/部署（本任务仅设计）。
