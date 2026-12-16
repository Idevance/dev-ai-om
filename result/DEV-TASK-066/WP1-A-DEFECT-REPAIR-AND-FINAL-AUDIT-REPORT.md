# WP1-A 全量已知缺陷一次性修复与最终复验报告（WP1-A-DEFECT-REPAIR-AND-FINAL-AUDIT-REPORT）

- Task：DEV-TASK-066 / WP1-A（Product PC 物理 Schema Migration 0067）全量缺陷修复与最终复验轮
- 仓库：`Idevance/ai-pm`，分支 `feat/product-pc-wp1a-schema`，PR **#64（始终保持 Draft / Open / 未合并）**
- 执行日期：2026-12-16
- 本轮基线（起点）：`fd2fc5ea`（FIX-1..4 定向修正轮之后的 HEAD）
- 本轮交付（终点）：**`bc6996d0`**（含主修复提交 `6c093612` 与独立审计后同轮追加修复提交 `bc6996d0`）
- 报告状态：执行 Agent 撰写；§14 为独立审计者结论（非执行者自我声明）
- 采信规则：按任务契约§六，本轮正式测试证据全部为本地真实执行；未使用 GitHub CI 作为 PASS/FAIL 依据；所有退出码为原始捕获值

---

## 1. 最终修复范围

授权范围（任务契约§五）内的全部变更：

| 文件 | 变更 | 性质 |
|---|---|---|
| `Idevance/ai-pm:migrations/0067_product_pc_schema.sql` | +246/-… 行原位修订 | F-05/F-06/F-07/F-08/F-09/F-10/F-11/F-12/F-13/F-14 数据库级修复 |
| `Idevance/ai-pm:crates/pm-infrastructure/tests/migration_0067.rs` | 6 用例 → **11 用例**（+752 行净增） | 每项缺陷的数据库级正/反测试 |
| `Idevance/ai-pm:docs/reference/ai-pm-migration-ledger.md` | 0067 条目追加本轮记录 | Ledger 更新 |

修复策略遵守任务契约§四：阶段 A 完整静态审查 → 阶段 B 一次性批量修复 → 阶段 C 集中测试 → 阶段 D 独立审计。未出现"每修一个缺陷重跑全量测试"的情况。

## 2. F-01～F-08 逐项修复说明

执行前对八项已知缺陷在 `fd2fc5ea` 上的实际代码逐条核对（不假设既有修复正确）：

| 缺陷 | 执行前状态（fd2fc5ea 实测） | 本轮处置 |
|---|---|---|
| **F-01** Proposal 成员 DELETE 锚 | ✅ 已修复：`enforce_proposal_member_anchored` DELETE 分支取 OLD（migration 0067:1024 起）；draft 可增/改/删成员，离开 draft 全冻结 | 本轮加固：读提案状态加 `FOR SHARE`（F-14），关闭"读 draft/并行提交/落成员"竞态；新增成员行 UPDATE 冻结负例 |
| **F-02** Approval 终态不可变 | ✅ 已修复：approved/rejected 整行冻结（同状态改 decided_by/decided_at/decision_reason 均拒）；DELETE 拒绝 | 无需再修；既有 6 个断言（含 FIX-2 组）保持并通过 |
| **F-03** 发布授权完整性 | ✅ 已修复：发布门 9 项验证齐全（product normal / 提案归属 / approved / 审批行 approved / hash 链 / expected-version CAS / publisher 人类成员门 / service 拒 / 复合 FK 防拼接） | 本轮加固：proposal/approval 读取加 FOR SHARE（F-07/F-14）；新增 F-13 版本号连续门与 CAS 互证 |
| **F-04** Write Operation 状态机 | ✅ 已修复：pending→git_committed→completed 全 allowlist；三终态整行冻结；直达/回退被拒 | 无需再修；既有全矩阵用例通过 |
| **F-05** Receipt 关联真实性 | ❌ **未实现**：仅有 FK 与 publisher 人类门，回执字段可与任意 Version/Proposal 组合拼接伪造 | **本轮实现**：新增 `enforce_receipt_consistency()` 触发器（0067:1378）+ `ck_receipt_key_derived` CHECK（0067:655） |
| **F-06** Write Operation 身份锚 | ❌ **未实现**：身份锚列（operation_id/command/hash/fingerprint/created_by 等）完全无 UPDATE 保护 | **本轮实现**：新增 `forbid_write_op_identity_mutation()` 触发器（0067:1426） |
| **F-07** 锁序与并发屏障 | ⚠️ 部分：product FOR UPDATE 在位；但触发器内提案/审批状态读取存在 TOCTOU 窗口；WP1-C 边界未成文 | **本轮补全 DB 侧**：触发器内锁序对齐 §15.1 步骤 3→5→6（product FOR UPDATE → proposal FOR SHARE → approval FOR SHARE，0067:1281 起）；**WP1-C 责任边界成文**（迁移头注释 + §13 本报告） |
| **F-08** 审批初始状态与提案一致性 | ⚠️ **部分实现**：INSERT 侧 status/hash/expected 校验在位，但 **decided_by/decided_at/decision_reason 未强制全 NULL**；**终态化时完全不复核提案状态**（可对 withdrawn/expired 提案作出 approved 决定） | **本轮补全**：INSERT 强制决策字段全 NULL；UPDATE 终态化复核提案仍处 submitted 且 hash/expected 锚一致（0067:1159 起） |

## 3. 新发现缺陷及处理情况

阶段 A 全量审查（对照任务契约§三 14 项清单 + 中央设计 §§15.1/15.2/15.5/15.7）新发现并一并修复：

| 编号 | 缺陷 | 修复 | 测试 |
|---|---|---|---|
| **F-09** | `proposer_kind` 仅 INSERT 核验——draft 阶段可将 service 提案人的 kind 改写为 'human' 冒充，提交后冻结为假身份 | `trg_proposal_proposer_kind` 扩展为 BEFORE INSERT OR UPDATE（0067:1555） | 用例 10：draft kind 翻转拒绝 + draft 标题编辑仍合法（正例防过约束） |
| **F-10** | `proposal.created_at`/`submitted_at` 锚可篡改（合法 UPDATE 即可重排提交时点/抹除审计锚；执行前实测可构造） | `forbid_proposal_content_mutation` 增加：created_by/created_at 任意状态不可变；submitted_at 一经写入冻结（0067:1052） | 用例 10：三项篡改全部拒绝 |
| **F-11** | 对象/关系可自我承接（superseded_by_id = 自身 id，NONSENSE 数据路径） | `enforce_object_lifecycle`/`enforce_relationship_anchors` 增加自承接守卫（0067:883/906） | 用例 10：双向自承接拒绝 |
| **F-12** | `document` 稳定文档身份（§15.5）无任何 UPDATE 守卫——doc_key/canonical_path 可改写造成修订引用定位漂移 | 新增 `forbid_document_identity_mutation()` + `trg_document_identity`（0067:945/1508）；删除仍由复合 FK 守护 | 用例 12 段：path/doc_key/id 篡改拒绝；被引用文档删除拒绝；空身份行删除放行（防过约束） |
| **F-13** | `cognition_version.version_no` 无连续性约束——直插可跳号（如 head=0 直发 v2）篡改版本序列 | 发布门增加 `version_no = head + 1` 校验，与 expected-version CAS 互证（0067:1281 起） | 用例 11：跳号拒绝（首版/次版两个跳号点）+ 顺序发布通过 |
| **F-14** | 成员锚定/审批/发布门读提案状态无锁——READ COMMITTED 下"读 submitted/并行 withdraw/提交 approved 决定"窗口可交错胜出 | 三处提案读取加 `FOR SHARE` 钉定至事务提交（0067:1024/1159/1281） | 并发竞态无法在单线程测试中复现；以锁序正确性审查 + 阶段 D 独立审计确认（§14） |

**独立审计发现并同轮追加修复（阶段 D 产出，提交 `bc6996d0`）**：

| 编号 | 缺陷（均为本轮之前已存在） | 修复 | 测试 |
|---|---|---|---|
| **F-15**（低危） | 无子引用的对象/关系行可在同一 UPDATE 中换写行 id + superseded_by_id，使 `NEW.superseded_by_id = OLD.id` 自承接比较失效（换写后二者不等） | `enforce_object_lifecycle` / `enforce_relationship_anchors` 冻结行 id 与 (tenant_id, product_id) 所有权锚；自承接比较改判 `NEW.id` | 用例 10：对象/关系"id 换写 + 自承接"绕过构造拒绝；单纯 id 换写拒绝 |
| **F-16**（低-中危） | `write_operation` 无 BEFORE INSERT 守卫——可直插 `status='completed'/'git_committed'` 伪终态账本行完全绕过 FIX-4 状态机（不能借此伪造回执/版本/审批，各有独立门） | 新增 `trg_write_op_insert_pending`：账本行只能以 pending 预留（与审批行"必须建为 pending"同一处置口径） | 用例 8：直插 4 种伪状态全拒 + pending 预留通过 |

**审计 CONCERN 同轮对账**：中央设计 §15.1 步骤 5/6 的 Proposal/Approval row **FOR UPDATE** 属 WP1-C 应用事务编排；触发器侧对同一行取 **FOR SHARE** 作读钉定（同事务内自兼容；FOR SHARE 同样阻断并发 UPDATE/DELETE，钉定语义成立）——两者分层而非替代，已在迁移头注释与 Migration Ledger 显式说明，非对 §15.1 的偏离。

**审查后判定为非缺陷的疑点**（记录以免重复排查）：
- `created_by` 等对 `core.principal` 的单列 FK 不钉租户：`core.principal` 为**全局身份表**（0001_baseline.sql:1222，无 tenant_id 列），租户约束由 `core.team_member`（租户+队复合键）与审批/发布人类门承担——仓库既定模型，非 0067 缺陷。
- 审批 `expected_version_no` 无独立 CHECK >= 0：经提案侧 CHECK（提交后冻结）+ INSERT 相等校验传递性覆盖。
- `predecessor_version_id` 不校验指向 head 版本：head 权威由 version_no + CAS 定义（§3.2/O-4），predecessor 仅为便利元数据，不构成篡改面。
- `evidence_assessment` 可 UPDATE/DELETE：设计明文（§3.5 复核改判），不在 A7 清单。

## 4. 修改文件清单

1. `migrations/0067_product_pc_schema.sql`（原位修订）
2. `crates/pm-infrastructure/tests/migration_0067.rs`（6→11 用例）
3. `docs/reference/ai-pm-migration-ledger.md`（0067 条目）

未触及：PR #62/#63 相关内容、WP1-B/C/D/E、API/Application Service、Outbox Worker、Retrieval/Read Port、旧 PC 数据迁移、生产数据库。

## 5. 每个缺陷对应的数据库级测试

定向套件 `cargo test -p pm-infrastructure --test migration_0067`，11 用例：

| 用例 | 覆盖 |
|---|---|
| `pcprod_schema_catalog` | A2（恰 19 表名册）/A3（19 复合 FK）/A4（全 B-tree + §15.6 关键索引）/A9（无正文列）/A11（**迁移链 head=0067、67 个迁移全量应用**） |
| `pcprod_ownership_and_revision_negatives` | A5 跨租户/跨 Product/错对象修订拒绝；修订号唯一；creator_kind 一致性；单例槽；生命周期终态；身份锚；append-only |
| `pcprod_version_closure_and_publication_gate` | A6 端点闭合（DEFERRED）；版本成员精确性；**F-05 正例回执 + 每提案一 receipt 唯一**（收紧后由唯一约束拒绝）+ 回执不可变；A7 版本/成员不可变；A8 suspended/archived 拒发布 + 历史可读；O-5 Product 删除不级联 |
| `pcprod_proposal_approval_guards` | proposer_kind 一致性；成员锚定（draft 增/删 + 提交后增/删/**UPDATE 冻结**）；内容锚冻结；状态机；审批门（草稿/哈希漂移/expected 漂移/非 pending 起建/每提案恰一行/pending 预写拒/service 拒/非成员拒/单向/锚列/终态整行冻结×5）；**F-06/F-08 组**：write_operation 状态机 + 幂等键唯一 |
| `pcprod_version_publication_gate_requirements` | **F-03/F-05**：draft/submitted/stalled 提案拒发布；hash 损坏态纵深防御；service publisher 拒；队外人类拒；成员发布过；stale CAS 拒；回执人类门（收紧为派生键 + 字段一致样本，确保拒绝点在人类门） |
| `pcprod_write_operation_state_machine` | FIX-4 全矩阵（合法×6/直达拒/回退拒/三终态冻结） |
| `pcprod_receipt_association_authenticity` | **F-05 全矩阵**：正例（逐字段一致 + 派生键）×2；负例：跨提案拼接 / snapshot 篡改 / published_by 绑定（同队另一有效人类成员，证明是绑定校验非人类门）/ 内容哈希篡改 / 幂等键不自选 / 跨 Product 引用 |
| `pcprod_write_operation_identity_anchors` | **F-06 全矩阵 + F-16**：4 文本锚 + created_by/created_at/id/tenant_id/product_id 篡改（pending 阶段）；git_committed 阶段 fingerprint 篡改；合法进度回填（last_error/retry_count/git_commit_sha/结果指针）+ 状态迁移正例；终态冻结回归；**直插 git_committed/completed/failed/abandoned 全拒 + pending 预留通过** |
| `pcprod_approval_initial_state_and_proposal_binding` | **F-08**：INSERT 带 decided_by/decided_at/decision_reason 三负例；withdrawn 后终态化拒；expired 后终态化拒；submitted 时终态化正例 + 提案推进 approved |
| `pcprod_identity_and_history_anchor_hardening` | **F-09/F-10/F-11/F-12/F-15**：kind 翻转拒 + draft 编辑正例；submitted_at/created_at/created_by 篡改拒；对象/关系自承接拒 + **id 换写自承接绕过拒 + 单纯 id 换写拒**；document path/doc_key/id 篡改拒 + 被引用文档删除拒 + 空身份行删除正例 |
| `pcprod_version_number_continuity` | **F-13**：head=0 发 v2 拒 → v1 过；head=1 发 v3 拒 → v2 过 |

## 6. 完整 Migration 执行证据

环境：本机 docker `wp6-pg16`（postgres:16 镜像），实测 `server_version = 16.16 (Debian 16.16-1.pgdg13+1)`；template1 先 DROP 后 `CREATE DATABASE template1 TEMPLATE template0`（纯净态，0 业务表）；2 个残留 `_sqlx_test_*` 库清除。

- 全链重放：新建 `wp1a_chain_verify`（TEMPLATE template0），按序 `psql -v ON_ERROR_STOP=1` 应用 `migrations/0001…0067` 全部 67 个文件 → **EXIT=0**（无 FAILED AT）。**审计追加修复后（`bc6996d0`）重放复验：再次 EXIT=0**。
- 重放后核对（psql 直查；最终 HEAD 数值）：
  - `pcprod` 表 = **19**（A2 名册精确匹配由用例 1 断言）
  - `pcprod` 触发器 = **30**（含追加的 `trg_write_op_insert_pending`）、函数 = **20**
  - CHECK 约束 = **37**（含新增 `ck_receipt_key_derived` =1）
  - FK = **73**；`uq_%` 唯一索引 = **20**
  - 新守卫在位：`enforce_receipt_consistency` / `forbid_write_op_identity_mutation` / `forbid_document_identity_mutation` / `enforce_write_op_insert_pending` / `assert_active_human_team_member` / `enforce_version_product_normal`；新触发器 `trg_receipt_consistency` / `trg_write_op_anchors` / `trg_write_op_insert_pending` / `trg_document_identity`
- Migration head 核对：用例 1 断言 `_sqlx_migrations` max=67 且 count=67（纯净 template1 下每用例全链重放即证据）；`seed_test_template` 两次重播种均输出"67 个迁移"（5.71s / 5.47s）。

## 7. 格式检查结果

- `rustfmt --edition 2021 --check --config skip_children=true,reorder_modules=false`（CI changed-files 等效配置）作用于唯一改动的 Rust 文件 `tests/migration_0067.rs` → **PASS（exit 0）**。
- `cargo fmt --all -- --check`（全仓记录口径）→ exit 1，**唯一**漂移文件为 `crates/pm-ai/src/lib.rs`——上一轮已记录的**既有漂移**，CI rustfmt 门禁按 changed-files 配置不检查该文件，按仓库规约不得由本任务重排（`git diff fd2fc5ea..6c093612` 未触及该文件）。
- SQL 文件无格式门禁；新 SQL 按既有迁移风格书写。

## 8. 定向测试结果

命令：`cargo test -p pm-infrastructure --test migration_0067 -- --test-threads 2`（DATABASE_URL=postgres://postgres:postgres@127.0.0.1:5432/postgres）

- `6c093612`（主修复轮）：**11 passed; 0 failed**（53.79s，EXIT=0）
- **`bc6996d0`（最终 HEAD，含 F-15/F-16 负例）：11 passed; 0 failed**（3.21s，EXIT=0）。纯净 template1 下每用例全量重放 0001→0067
- 过程中的测试自身缺陷（已修）：F-15 关系负例的种子端点对与既有用例相重，撞 `uq_relationship_identity` 唯一索引（23505）——属测试构造问题而非迁移缺陷，改用独立端点对后通过
- 如实记录：首次以默认并行度运行（未加 --test-threads）时 7 用例因 `out of shared memory (max_locks_per_transaction)` 迁移重放失败（exit 101）——经查为**环境并发过载**（32 核默认并行同时重放 67 迁移超锁表容量），与仓库既有约定（`--test-threads 2`，见 ai-pm `scripts/setup-test-db.sh` 注释与既往轮次）一致，非代码回归；按仓库约定改 `--test-threads 2` 后全绿。全部输出均保留

## 9. Workspace Build 结果

命令：`cargo build --workspace --tests` → **EXIT=0**（`6c093612`：1m26s；`bc6996d0` 最终 HEAD：1m34s）。
唯一警告为 `pm-application` 既有测试的 dead_code 类提示（与本轮改动无关，未触及该 crate）。

## 10. 全量本地回归结果

命令：`cargo nextest run --workspace --test-threads 2 -E 'not test(substring q10)'`（q10 按仓库规定排除、单独执行）

**最终 HEAD `bc6996d0`（本轮正式采信口径）**：

- **2106 run: 2103 passed, 3 failed, 1 skipped**（495s）——EXIT=100（存在失败，如实报告）
- 3 个失败全部为**基线已知的真实远端环境门用例**（`pm-api::e2e_flow flow_01_precondition_real_remotes_reachable` / `flow_01_verify_real_remotes` / `flow_04_cold_start_import_from_real_repo`，需 ssh 192.168.2.16:22，本机不可达）——与上一轮基线运行（2098/2101，3 个同类 FAIL）完全一致，非本轮回归。
- **无任何本轮修复相关失败**。

过程口径（如实记录）：

- 四包口径（`-p pm-api -p pm-application -p pm-infrastructure -p pm-mcp`，`6c093612`）：1684 run: 1681 passed, 3 failed（同上 3 个真实远端用例）。
- 全 workspace（`6c093612`）：2106 run: 2102 passed, 4 failed, 1 skipped——除上述 3 个外，`ai-pm-runner runner_loop::tests::new_lease_generation_reaps_old_agent_before_resume` 偶发失败。**隔离重跑 6/6 PASS**（单次 ~0.041s），且在最终 HEAD 的全量运行中通过——租约回收类时序敏感测试在并行负载下的偶发，与本轮改动零耦合（diff 未触及 ai-pm-runner）。记为环境/时序偶发，不计为代码失败，亦不掩饰。

## 11. Q10 结果

命令（仓库规定写法）：`cargo test -p pm-application --test q10_race_closure --test q10_r3_snapshot_check --test q10_classify_matrix`

- `6c093612`：**18 passed; 0 failed**（14+2+2，约 6.2s）——EXIT=0
- **`bc6996d0`（最终 HEAD）：18 passed; 0 failed**（grep 计数 18，EXIT=0）
- 与仓库记录的 Q10 基线（18/18）一致。

## 12. 最终 Git HEAD 和提交记录

- 分支：`feat/product-pc-wp1a-schema`；本轮两个提交（均已推送 origin，SSH 远端）：
  1. **`6c093612`**（父 `fd2fc5ea`）——主修复轮：`fix(pcprod): WP1-A full defect repair round F-05..F-14 — migration 0067 in-place revision (DEV-TASK-066)`（3 files, +975/−25）
  2. **`bc6996d0`**（父 `6c093612`）——独立审计后同轮追加：`fix(pcprod): WP1-A audit-driven amendments F-15/F-16 + §15.1 lock-mode reconciliation (DEV-TASK-066)`（3 files, +127/−9）
- 最终 HEAD：**`bc6996d0`**
- **PR #64 状态验证：`isDraft=true, state=OPEN`，未合并**
- 上一轮提交：`fd2fc5ea`（FIX-1..4）；初始实现：`8c64978e`

## 13. 未关闭问题及其责任边界

| 事项 | 责任边界 | 状态 |
|---|---|---|
| §15.1 步骤 1–2 并发屏障（Owning Team FOR SHARE；Team Member / Principal FOR SHARE）与步骤 4（write-operation/幂等行）及完整事务锁序编排 | **WP1-C 应用事务编排**（中央设计 §6.2/§15.1 明文）。DB 侧已将触发器内部锁序钉在 §15.1 步骤 3→5→6 子序上，不发明新锁序 | 未实施，边界成文于迁移头注释；**授权写路径之外的裸 SQL 发布在成员撤销/Principal 停用瞬时窗口仍可能读到旧值**——该剩余风险由 WP1-C 事务屏障关闭 |
| 发布幂等键生成（`pcprod-publish:{proposal_id}` 的生成与同键同指纹重放语义） | WP1-C 运行时；DB 侧已以 CHECK 钉定派生关系 + 唯一约束 | 未实施（设计如此） |
| proposal approved→applied 与发布事务的原子编排 | WP1-C | 未实施（设计如此） |
| `request_fingerprint` NOT NULL 化（预留时强制非空） | WP1-C 预留流程落地后可评估；DB 侧已保证"一经写入不可变" | 未实施（避免在 WP1-C 形状冻结前过度约束） |
| `ai-pm-runner` 租约回收测试在全量并行负载下的偶发时序失败 | ai-pm-runner 域（非 WP1-A 范围）；隔离 6/6 稳定 | 记录待观察，不属本任务修复范围 |
| 全仓 fmt 既有漂移 `crates/pm-ai/src/lib.rs` | CI changed-files 配置明确豁免；须由该文件属主任务处理 | 保持原样（仓库规约） |

## 14. 独立审计结论

（本节由独立审计者在只读复核最终 Migration SQL、最终 Rust 测试、完整 git diff、逐缺陷修复证据与本地测试报告后给出，不采信执行 Agent 自我声明；审计代理输出原文见同目录 `independent-audit-verdict-2026-12-16.md`。）

审计对象为提交 `6c093612`（主修复轮）。审计者亲自验证：HEAD 与工作区状态、3 个授权文件的完整 diff、Migration 0067 全文 1618 行、测试全文 2365 行、中央设计 §15.1/§15.2/§6.1/§3.4/§15.5/§15.7 逐条比对、父提交既有测试段原文比对（确认收紧而非放松）。

**独立总体结论：PASS WITH NOTES**

> "F-05~F-14 全部在授权范围内真实落地，每条负例归属可追、正例真实；FIX-1~4 回归完好；既有测试改动均为收紧；范围边界干净；无 P0/P1 缺陷，测试证据与声明相符。"

A~I 逐项全部 PASS；遗留事项三项，处置如下：

| 遗留事项 | 审计定性 | 同轮处置（提交 `bc6996d0`） |
|---|---|---|
| F-15：无子引用行同语句换写 id 绕过自承接比较（低危，本轮之前已存在） | 建议下一轮，不影响本轮判定 | **已同轮修复**：行 id + 所有权锚冻结 + 比较锚改 NEW.id；新增绕过构造负例 |
| F-16：write_operation 无 INSERT 守卫可直插伪终态账本行（低-中危，本轮之前已存在） | 建议下一轮，不影响本轮判定 | **已同轮修复**：`trg_write_op_insert_pending` 预留门；新增直插负例 ×4 + pending 正例 |
| CONCERN：§15.1 步骤 5/6 FOR UPDATE（设计文本/WP1-C）与触发器 FOR SHARE（实现）强度差异未显式对账 | 不构成阻塞 | **已同轮对账**：迁移头注释 + Ledger 显式说明两者分层关系（读钉定 vs 应用事务编排），非偏离 |

追加修复后的重验证据（最终 HEAD `bc6996d0`）：template0 纯净全链重放 EXIT=0（19 表/30 触发器/20 函数，新守卫在位）；定向 11/11（--test-threads 2）；`cargo build --workspace --tests` EXIT=0；改动文件 CI 配置 rustfmt 干净；全量回归与 Q10 重跑结果见 §10/§11。

**本轮最终结论（结合审计判定 + 同轮处置 + 最终 HEAD 重验）：PASS WITH NOTES**——全部授权范围内要求完成；存在明确记录的非阻断事项（§13 责任边界表 + 上述审计遗留的 WP1-C 层事项），无未处置的阻断性缺陷。
