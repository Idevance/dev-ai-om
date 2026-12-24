# DEV-REVIEW-140 — Product-owned WorkPackage 领域与持久化独立评审报告 V0.1

- Review ID: `DEV-REVIEW-140`
- 评审对象: [Product-owned WorkPackage 领域与持久化修订候选 V0.2](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.2.md)（blob `cd4d012fcca753d50e989a0c7198424580a84822`）
- 评审请求: [DEV-REVIEW-140 评审请求](DEV-REVIEW-140-Product-owned-WorkPackage领域与持久化独立评审请求.md)
- Parent Task: [DEV-TASK-140](../任务/DEV-TASK-140-Product-owned-WorkPackage领域与持久化兼容设计.md)
- Status: **REVIEW COMPLETE — PASS WITH CONDITIONS（本报告为候选结论，不构成 Owner Acceptance，不构成实现授权）**
- 评审日期: 2026-12-24
- 评审者: 独立技术评审（外部智能体执行，非候选文档作者；评审方式为对源码/migration/测试/治理文档的直接读取核验）
- 结论刻度: 本报告采用工单四值刻度 PASS / PASS WITH CONDITIONS / NEEDS REVISION / REJECT；评审请求 §3 的 "CHANGES REQUIRED" 与 NEEDS REVISION 等价，本次未触发。

## 1. 评审范围与版本基线

| 项 | 值 | 核验方式 |
|---|---|---|
| dev-ai-om 评审时 main | `622eb4c9`（2026-12-24 fetch 后与 origin/main 同步） | `git fetch` + `git status`（无 ahead/behind） |
| V0.2 候选文档 blob | `cd4d012fcca753d50e989a0c7198424580a84822`（最近变更提交 `24154f97`） | `git rev-parse HEAD:<path>` |
| ai-pm 评审基线 | `277ff0b1922eb575d683e40dbe50e9477ebc1f26`（2026-12-23T06:57:37Z，`docs: define Product membership access to associated Projects`，仅改 `AGENTS.md`） | 本地 clone `git fetch origin master` 后读取；`a4d975df`/`81c7dc29` 均为其祖先 |
| 评审请求/任务/result README blob | 见各文件引用（评审请求与任务文档由本报告更新前的 main HEAD 直接读取） | `git rev-parse` |
| 治理文档 | DEV-决策-003 blob `1c4e6b0d78f551ed6bd72fba112a96b7a5b47afd`；DEV-PLAN-002 V1.1（APPROVED）；DEV-PLAN-004 V0.4（PROPOSED，18-table）；DEV-PLAN-005 V0.5（Owner-approved under DEV-决策-003 §28）；IV-ACCESS-001（Approved，2026-12-23） | 直接读取 |

ai-pm 源码逐 blob 独立核验（`git rev-parse 277ff0b1:<path>`，与任务文档 §8/§14/§15 记录全部一致）:

| 源文件 | blob |
|---|---|
| `migrations/0068_work_package_domain.sql` | `3366d72c485e7e1bf4960cff69f20b70c35a2d63` |
| `migrations/0069_wp_doc_type.sql` | `821b631246df8609d28712fc77db1a89e691e9db` |
| `migrations/0070_work_package_evidence_evaluation.sql` | `452286a06d59cbc639045ee091ee1d271114e8c1` |
| `migrations/0071_work_package_milestone_acceptance.sql` | `04f4fe2e4b8ed236c87c22f0d81df71895b55d11` |
| `migrations/0072_work_package_traceability.sql` | `d93b0c772e53353dd8fa8dc9f4bbfc7df7a1b529` |
| `migrations/0038_org_model_phase1.sql` | `2c02b885dcaa2437b038c453e1dc238985e31837` |
| `migrations/0044_run_start_gates.sql` | `690683073a052c362ed4a1bc4e8d7c26d1e0cda6` |
| `migrations/0047_product_link_withdraw.sql` | `0307fc96b553151bdeb91098cd2f03927f988121` |
| `migrations/0073_defect_triage.sql` / `0074_milestone_acceptance_signing.sql` | 见 §R1（本评审新核验） |
| `crates/pm-application/src/work_package.rs` | `143f7e13620d4843dfa0f279854f0b9f61182e5d` |
| `crates/pm-application/src/work_package_projection.rs` | `8ab7ff30667577b3ebc78c00f9cbbb5fca2590e1` |
| `crates/pm-application/src/work_package_evaluation.rs` | `573cb83e601387375599c96c53e6f86696daa7c9` |
| `crates/pm-application/src/task_products.rs` | `53fd8e692b68f4ad82268a93c37f976ce55e1eed` |
| `apps/pm-api/src/pm_work_packages.rs` | `d16cbfac4ac1c204dbcc9e11b6ac47bc40ebe638` |
| `apps/pm-api/src/task_products.rs` | `31f8a5dba9ee795b29ed3c631ea685fe5cf38328` |
| `apps/pm-api/src/products.rs` / `apps/pm-api/src/support.rs` / `crates/pm-application/src/authz.rs` / `crates/pm-application/src/product.rs` / `crates/pm-application/src/task_plan.rs` | 见 §R4/§R7（本评审新核验，均按 `277ff0b1` 版本读取；本地 checkout 在其他分支，涉引用文件已逐 blob 比对一致后采信） |

评审方法：直接读取 SQL migration、Rust 服务/API/测试源码与治理文档原文；对 V0.2 的每一条事实性断言独立复核；对关键约束寻找反例；未采信任何摘要性转述。评审为只读，未修改 ai-pm 源码、SQL、migration、API 或测试。

## 2. 总体结论：PASS WITH CONDITIONS

V0.2 的领域方向（Product-owned WorkPackage、Task 保留 Project execution context、跨 Project 组织、单一全局 Primary、`task_product` 独立受益关系、no-guess 迁移、expand/contract）与已批准基线（DEV-决策-003 §17/§18、DEV-PLAN-002 V1.1 §4.8、DEV-PLAN-005 V0.5、IV-ACCESS-001）一致，未发现根本性模型错误。V0.2 对现状缺口的自我披露（21 vs 18 张表、anchor 缺失、0069 局限、evidence 契约漂移、时间区间缺失）经逐项核验**全部属实**。

条件（均为后续阶段落实项，非 V0.2 重写前提；其中 C-1/C-2 建议以小版本补遗回写 V0.2，但不由评审者代改）:

- **C-1（对应 R1-F01/F02/F03）:** 后继 DDL 蓝图（DEV-PLAN-004 V0.5 或后继版）的表清单必须在 21 张之外补充核验出的第 22 张 WorkPackage 引用表 `delivery.defect_ref`（migration 0073）的归属处理，并按 0071+0074 的现形（非裸 0071）描述 Milestone acceptance 表；同时逐张点名全部 21 张表（V0.2 §8 的分类未显式列出 `wp_criterion_decomposition_ref`）与应用层消费面（`task_plan.rs`、`work_package_traceability.rs`、`defect_triage.rs`）。
- **C-2（对应 R7-F01）:** 后继设计必须给出 Product-owned WorkPackage 路由的**具体授权谓词**（IV-ACCESS-001：Product 有效成员 + 有效 Product–Project 关联；Project-scoped 路径维持原契约），并明确与现行 Team-wide `TrustedHuman` 可见性的叠加/取舍关系、404 不泄露语义与 tenant 隔离。pinned HEAD 上该谓词**未实现**（WorkPackage 路由仅 `require_project_visible`；IV-ACCESS-001 在 ai-pm 侧尚为 AGENTS.md 规则文本，PR #84 已关闭未合并）。
- **C-3（对应 R3-F03/R5-F01）:** 后继蓝图必须成文 assignment 与 link-withdrawal 的一致锁序与事务边界，并给出 expand/contract 的精确展开次序（WP 根 → assignment → evidence/evaluation/traceability）、幂等回填与回滚校验。
- **C-4（对应 R8-F01）:** Product-scope schema 冻结前必须完成 evidence 身份契约调和（0070 现形 vs DEV-PLAN-004 V0.4 opaque key + adapter receipt），历史 evidence 行在任一走向下保持可读。
- **C-5（对应 R6-F01）:** Product Git document projection 的 owner-scope 具体方案（共享容器泛化 vs 独立 Product namespace；`ai.project_document`/`ai.knowledge_write_operation`/写锁三处均为 project-keyed）必须由后继设计作出并评审；历史 Project document 保持不可变。

无 Critical 发现；不阻断 Owner Acceptance 的条件已全部成文（§12）。

## 3. 八项评审逐项结论

### R1 — 21 张表完整性：PASS WITH CONDITIONS

**计数核验（逐张枚举自 SQL，非复述数字）。** 在 `277ff0b1` 的 `migrations/` 全量扫描（`git ls-tree` + 逐文件 grep `work_package|milestone_acceptance`）确认：

- **0068 = 9 张**（blob `3366d72c…`）: `delivery.work_package`、`work_package_revision`、`work_package_outcome_criterion`、`work_package_requirement`、`work_package_decomposition`、`work_package_milestone`、`work_package_task`、`requirement_responsibility`、`work_package_responsibility`。全部 tenant+project 双列覆盖；根表 code 唯一 = `(tenant_id, project_id, code)`；修订/关系不可变 + `valid_from/valid_to` 历史；聚合游标 CAS 复合 FK 防跨包选修订。
- **0070 = 5 张**（blob `452286a0…`）: `work_package_evidence`、`work_package_evidence_invalidation`、`work_package_outcome_evaluation`、`work_package_outcome_evaluation_criterion`、`work_package_outcome_evaluation_evidence`；append-only；聚合指针 `current_outcome_evaluation_id` 复合 FK。
- **0071 = 4 张**（blob `04f4fe2e…`）: `milestone_acceptance_revision`、`milestone_acceptance_criterion`、`milestone_acceptance`、`milestone_acceptance_evidence`；tenant/project/milestone 三列定位；同里程碑+同验收修订唯一成功验收。
- **0072 = 3 张**（blob `d93b0c77…`）: `wp_criterion_upstream_ref`、`wp_criterion_decomposition_ref`、`task_criterion_delivery_ref`；另 ALTER `task_acceptance_criterion` 增加 `supportive`/`supportive_reason`（非新表）。
- 合计 **21 张**，V0.2 §2.1/§8 的 18→21 差异结论**属实**；DEV-PLAN-004 V0.4 文头自述 "18 TABLES"，差异确凿。
- 无任何 view/materialized view/trigger 引用 WorkPackage 表（全 migration `CREATE VIEW|TRIGGER` 扫描命中均为其他域）。

**新发现（V0.2 未覆盖）：**

| ID | Severity | 发现 |
|---|---|---|
| R1-F01 | **Major** | `delivery.defect_ref`（migration **0073**，DEV-TASK-077）带可空 `work_package_id`/`work_package_revision_id` 并以复合 FK 指向 `delivery.work_package` 与 `delivery.work_package_revision`（`ref_kind='outcome_criterion'` 时强制非空）。这是**第 22 张**引用 WorkPackage 聚合的持久化表，V0.2 的 21 表清单与 §8 归属处理均未提及。Product-owned 目标设计中，该表的 WP 引用端必须决定归属（外部引用表：保留 Project scope + 携带 WP Product owner scope 的类型化引用，或明确排除并说明理由），否则出现与 §2.1 批评 18 表清单完全同构的遗漏。证据：`migrations/0073_defect_triage.sql`（`fk_defect_ref_work_package`、`ck_defect_ref_oc_revision`、`uq_defect_ref_target UNIQUE NULLS NOT DISTINCT`）。影响：V0.5 蓝图表清单不完整 → 迁移/双读面遗漏。建议修正：C-1。阻断 Owner Acceptance：否。阻断后续实现：是（冻结 V0.5 前）。 |
| R1-F02 | Minor | V0.2 §8 的分类段落未显式点名 `wp_criterion_decomposition_ref`：Product-owned 侧"root, revisions, criteria, decomposition…"只有把"decomposition"同时读作 0068 包级分解与 0072 判据级分解两表时总数才闭合；跨 scope 侧列举不含它。同一文档自己要求"必须显式包含全部 21 张"，其 §8 应逐张点名。建议修正：V0.2 补遗或 V0.5 逐张表。阻断：均否（条件 C-1 承接）。 |
| R1-F03 | Observation | V0.2 §2.2 的实现边界盘点未列入**应用层 WorkPackage 消费面**：`crates/pm-application/src/task_plan.rs`（`PlanCriterionDelivery` 携带 `work_package_revision_id`+`outcome_criterion_id`，提交/物化校验查询为 `(tenant_id, project_id, …)` scope；计划级 TR3 `tr2_block_for_plan`）、`work_package_traceability.rs`（0072 三表服务）、`defect_triage.rs`（0073）。三者均为 Project-scoped，Product ownership 改造时全部受影响，属于"Task producers and atomic assignment"门（V0.2 §10）的具体对象，应在后继蓝图的对象清单中点名。阻断：否。 |

**其余遗漏检查：** migration 0074 对 `milestone_acceptance_evidence`/`milestone_acceptance` 增加 `criterion_key`/`command_payload_hash` 列（R5-F02）；0075（team_device_credential）不涉及 WP。除上述外未发现其他 WP 关联表/视图/触发器。

### R2 — Primary WorkPackage 与 Task 关系：PASS WITH CONDITIONS

**全局唯一 Primary 是否正确 —— 结论：正确，与已批准基线一致，无矛盾。**

- DEV-决策-003 §17.4（blob `1c4e6b0d…`）: "every newly created delivery Task must have exactly one Primary WorkPackage. Existing/legacy Tasks and administrative Tasks may remain unassigned"；§18 第 5 条要求 "unique task-side constraint" 强制至多一个 Primary。DEV-PLAN-002 V1.1 §4.8 规定 `PRIMARY KEY (tenant_id, project_id, task_id)`（或等效唯一键）保证每 Task 至多一个 Primary。
- 现 DDL 0068 `work_package_task` PK = `(tenant_id, project_id, task_id)`；`delivery.task` PK=`(id)` + `UNIQUE (project_id, id)`（`task_project_id_id_key`）+ `UNIQUE (tenant_id, id)`（`uq_task_tenant_id`），Task 唯一属一个 Project，故该 PK 等价于 **(tenant, task) 全局唯一**。V0.2 的"全局一个、非每 Product 一个"是同一不变式在 Product-owned 形态下的忠实保持，不是新不变式。
- 服务/API 层核验：`assign_primary_task`（`work_package.rs` blob `143f7e13…`）同包幂等、异包 Conflict；REST `assign_task`（`pm_work_packages.rs` blob `d16cbfac…`）先比 Task `project_id` 与 WP project，mismatch 返回 NotFound；DB 侧另有 `fk_wpt_task (project_id, task_id) → delivery.task (project_id, id)` 兜底。三层一致。

**反例/测试场景（工单要求的具体场景）：**

1. **跨 Project 主归属（密码修改场景）**：WP 归属 Product P（WP 所在 Project A 与 P 有效关联），Task 在 Project B（B 与 P 有效关联且 `task_product(Task→P)` 活跃）→ 目标设计必须**允许**赋主；任一链接缺失或已撤回 → 拒绝。现实现三层（REST 比对/服务键/复合 FK）全部拒绝该场景 —— 与 V0.2 §2 的 blocker 判断一致。
2. **跨 Product 重复主归属**：Task 已主归属 P1 的 WP-A；再赋 P2 的 WP-B → 必须全局 Conflict（目标形态下唯一键变为 `(tenant_id, task_project_id, task_id)`）。现测试 `primary_task_unique_conflict_and_idempotent` 只覆盖同 Project 冲突/幂等。
3. **关联撤回后新赋主**：P–B 关联撤回后，对 B 中该 Task 的新赋主必须拒绝；既有赋主与历史保留（与 0047 软撤回语义一致）。
4. **撤回/赋主并发竞争**：赋主事务持锁复检两链接活跃性；并行走 C-3 锁序测试（现无任何实现，属目标行为测试）。

**多 beneficiary 与 Primary 的关系 —— 清晰。** `task_product` 独立存在（0044 blob `69068307…`：独立端点 FK + `uq_task_product_active (task_id, product_id) WHERE withdrawn_at IS NULL` 软撤回）；服务语义注释明确"该 Task 服务哪些 Product 的业务受益归属"（`task_products.rs` blob `53fd8e69…`）。V0.2 §3.1 规定 Primary WP 的 Product 必须是该 Task 的活跃 `task_product` 受益方，且 §4 要求**两条关系独立校验**——核验确认必要：`add_task_product` 只校验 Task 存在（tenant 内）+ Product `normal` 活跃态（`assert_product_active`），**不校验 Product–Project 关联**，故 beneficiary 链接本身不能证明 Task 的 Project 属于该 Product。

**重复计入 Product outcome 的风险 —— 受控。** 结果评估仅消费 WP 判据证据（`run_evaluation` 全程不读 Task/Task 状态，见 R4-F02）；多 beneficiary 只影响 Product 执行页**展示**集合（V0.2 §3.2 三分类处理），不产生 outcome 双计。风险残留在展示层"同一 Task 同时出现在 Primary delivery 与 beneficiary 两个分类"——这是有意设计，但 API/UI 契约必须标明分类语义（C-1/C-5 同级条件，随 V0.5 交付）。

**旧模型兼容期 —— 需要，V0.2 §9 已含。** expand/contract + 双读 + 不改写历史行；现实现无 unassign/reassign API（见 R2-F02），迁移期"不改写、不静默重派"在现网可执行。

| ID | Severity | 发现 |
|---|---|---|
| R2-F01 | Minor | V0.2 §3.2 "WorkPackage outcome evaluation consumes its own Primary Tasks and criterion evidence" 措辞与实现机制不符：现评估只消费判据证据（`work_package_evidence` 非空即通过必需判据），**Primary Task 不是评估输入**；DEV-计划-006/DEV-决策-003 明确 Task completion、WP outcome、Milestone acceptance 三者分离。建议改为"评估消费其自身判据证据；Primary Task 归属是组织性关系，不是评估输入"，防止后继设计误推出 Task 完成推导 WP 完成。阻断：否。 |
| R2-F02 | Observation | 现实现**没有**主归属解除/改派 API（router 仅 create/get/revisions/realizes/assign/evidence/evaluations/reopen；服务层无 delete/reassign）。V0.2 §4 的 "explicitly authorized re-home" 路径在目标形态下必须作为新 API 设计（含授权、审计、幂等），不能假设已有能力。阻断：否（进入实现设计前必须补齐）。 |
| R2-F03 | Minor | "administrative/未分配 Task 的显式分类与原因"所依赖的 Task 分类字段**当前 schema 不存在**（`delivery.task` 仅 `task_type text` 自由文本；DEV-决策-003 §18/§19 的 classification + administrative reason 属分阶段目标，尚未实现）。V0.2 §3.2 第三分类（unassigned legacy/admin）在该字段落地前无法机读区分。建议：V0.5 蓝图把 Task classification 列为前置 schema 增量或明确降级为人工运营口径。阻断：否。 |

### R3 — Product/Project 跨作用域关系：PASS WITH CONDITIONS

**已核验事实：**

- Product–Project N:M + 软撤回：0038 `core.product_project_link`（PK `id`；初始 `UNIQUE (product_id, project_id)`；product 侧 FK `ON DELETE CASCADE`）；0047 改为 `withdrawn_by/at` + `uq_product_project_link_active … WHERE withdrawn_at IS NULL`，撤回后可新行重建。**无完整 effective-from/to 区间模型**（每行仅 `created_at`/`withdrawn_at`）——V0.2 §4/§5.2 的披露属实。
- `delivery.task_product`（0044）：独立 Task→Product 受益关系，软撤回同款；端点 FK 为单列（`task_id → delivery.task(id)`、`product_id → core.product(id)`）。
- Task execution context：`delivery.task.project_id` 不可变由现网写入路径保证（所有写路径带 project_id；赋主校验同 Project）。
- Requirement/Milestone 仍 Project-owned：`fk_wpr_requirement (project_id, requirement_id) → delivery.requirement (project_id, id)`、`fk_wpm_milestone` 同型；0071 四表全 Project/milestone scope。V0.2 §5.1 的"不静默转 Product 归属、跨 scope 引用携带双侧 scope"与现约束兼容。

**关键缺口核验（V0.2 §5.2 自我披露逐条属实）：**

- `delivery.task` / `delivery.requirement` / `delivery.milestone` **均无** `(tenant_id, project_id, id)` 三列唯一锚（各自只有 `(project_id,id)`、`(tenant_id,id)` 与 PK(id)；`uq_issue_tenant_project_id` 是 0073 为 issue 补的同类锚，说明仓库内有此惯例可循）。因此 V0.2 §5 提出的目标 FK 形态（如 assignment 的 `(tenant_id, task_project_id, task_id) → delivery.task(tenant_id, project_id, id)`）在现网**不可直接声明**，必须由后继 migration 先补锚。V0.2 已如实标注"required target anchors, not claims that all referenced unique anchors already exist"。
- `core.product_project_link` 与 `delivery.task_product` 均无 tenant 复合锚（V0.2 §5.2 所列 `core.product_project_link(tenant_id,id,product_id,project_id)`、`delivery.task_product(tenant_id,id,task_id,product_id)` 均不存在）。

| ID | Severity | 发现 |
|---|---|---|
| R3-F01 | Observation（缺口确认） | 上述锚缺失清单经独立核验属实；非新问题，登记为 V0.5 必办项（C-3/C-1 承接）：补锚 migration 需带 NOT VALID/并发建索引等在线安全方案与回滚。阻断 Owner Acceptance：否；阻断实现：是（DDL 冻结前）。 |
| R3-F02 | Minor | 现存跨聚合 FK 多为端点键、不含 tenant 绑定（`fk_wpr_requirement`、`fk_wpup_requirement`、`fk_tcdr_task`、`fk_defect_ref_requirement/task` 等 `(project_id, id)` 型；`fk_woee_evidence` 甚至单列 `evidence_id → delivery.work_package_evidence(id)`）。UUID 全局唯一 + 服务层 tenant 过滤使其风险为理论性，但 DB 层不结构性防跨 tenant 误链。建议：V0.5 明确"现存端点型 FK 保持原状（legacy）还是随 expand 收紧"，不得静默继承。阻断：否。 |
| R3-F03 | **Major** | 撤回/赋主竞争窗口的防护协议未成文。V0.2 §5.2 要求"Re-check the two link rows under a consistent lock order"，但未给出具体锁序、隔离级别与失败语义。赋主必须原子完成：锁 WorkPackage 聚合行 → `FOR SHARE`（或同序 `FOR UPDATE`）两链接行 → 复检活跃 → 插 assignment；withdrawal 侧以同序取锁。缺失时存在 TOCTOU：赋主预检通过后链接被并发撤回、assignment 仍落库。建议：C-3 成文 + 两组并发回归测试（赋主 vs 撤回、赋主 vs 关联重建）。阻断 Owner Acceptance：否；阻断实现：是。 |

**撤回后果语义**：V0.2 §4（阻止新赋主、既有赋主与历史保留、不级联删除、不自动重派、WP 转为 blocked/needs-resolution 可见、已完成历史可按 provenance 读取）与 0047 软撤回 schema 及"不改写历史"纪律一致，**采纳**；注意"blocked/needs-resolution"是新的 WP 可见状态语义，需在后继契约中定义其与现有 `status` CHECK（draft/planned/in_progress/outcome_achieved/cancelled/superseded）的关系——不得新增 status 值破坏现网 CHECK，建议以派生读模型而非新枚举值实现（登记为 V0.5 决策点）。

### R4 — Product Task Read Set：PASS WITH CONDITIONS

**集合定义核验与现状对照：**

- V0.2 §3.2 三分类（Primary delivery / Other beneficiary / Unassigned legacy-admin）在领域上自洽，且与 DEV-决策-003 §17.4（legacy/admin 不猜不回填）一致。
- **现网该读面尚不存在对应实现**：`GET /v1/pm/products/{product_id}/tasks`（`products.rs` blob 核验 @ `277ff0b1`）= 活跃 `task_product` 链接 join task（`WHERE tp.product_id=$1 AND tp.withdrawn_at IS NULL`），授权为 Product **owning Team** 的有效人类成员（`core.team_member` join；TrustedHuman-only），无 Primary/beneficiary 分类、无 admin/legacy 面。即：三分类是**新读模型**，不是现面改造注记。
- Product beneficiary ≠ WorkPackage assignment：R2 已核（`add_task_product` 不校验关联、不触碰 `work_package_task`）。
- **Task 完成不得直接推导 WP 完成**：核验支持——`run_evaluation` 的通过判据是"必需判据存在未失效支撑证据"（`work_package_evaluation.rs` blob `573cb83e…`），全程不读 Task 表；骨架协议注释明示确定性判定、无模型判断。V0.2 §3.2 的意图（评估集 ≠ Product 读集）成立，仅需修正 §3.2 措辞（R2-F01）。

| ID | Severity | 发现 |
|---|---|---|
| R4-F01 | Minor | 三分类读集缺两块前置：① 分类字段（R2-F03）——无它则第三类只能人工运营；② 读面 API 契约（哪个端点承载分类、分页/排序、每类的可见授权差异——如 beneficiary 类是否要求第二 Product 的可见权）必须在 V0.5 定义。现 `products.rs` 读面授权基座是 owning-Team 成员而非 `core.product_member`，与 IV-ACCESS-001 的"Product membership"用词不是同一谓词（见 R7-F01），后继不得静默沿用其一。阻断：否。 |
| R4-F02 | Observation | 评估与 Task 完成的分离已由实现证实，登记为正向事实：后继设计若引入"Primary Task 全完成 → WP outcome"推导，将违反 DEV-计划-006 §分离原则与现实现，须单独 Owner 决策，不得作为默认行为。阻断：否。 |

### R5 — 历史数据迁移：PASS WITH CONDITIONS

V0.2 §9 的 no-guess 三段 Cohort A/B/C、保留 ID/revision/Git ref/evidence/audit、additive expand/contract、无级联/无改写/无静默重派——与 schema 事实（软撤回链接、无完整时间区间、N:M 关联）匹配，**方向采纳**。特别核验："不能因 Project 现关联某 Product 而推断历史 WP 属于该 Product"由两处 schema 事实支撑：① 关联可撤回重建（0047），现活跃行不证明历史连续；② `task_product` 与关联是两条独立关系。V0.2 的 Cohort B（多关联/无权威证明 → 人工确认）与 Cohort C（无关联/已撤回 → 留守 Project scope）正确覆盖。

| ID | Severity | 发现 |
|---|---|---|
| R5-F01 | **Major** | 展开次序与回滚可重复性未成文。目标 assignment 行携带 `product_id`，因此 **WP 根表的 Product 归属回填必须先于（或与）`work_package_task` 回填同批原子完成**；evidence/evaluation/traceability 各表的目标键改造依赖 WP 根的 product_id。V0.2 §9 定义了 Cohort 但未给出跨表展开顺序、每步的 dual-read 校验、幂等键（backfill checksum / batch operation_id）与失败回滚点。建议 C-3：V0.5 给出精确次序（建议：①补唯一锚 → ②WP 根加 product_id + 双写 → ③assignment → ④evidence/evaluation → ⑤traceability/defect_ref 引用端 → ⑥切换读 → ⑦contract），每步可独立回滚。阻断 Owner Acceptance：否；阻断实现：是。 |
| R5-F02 | Observation | 现网 Milestone acceptance 表现形 = **0071 + 0074**（`milestone_acceptance_evidence.criterion_key`、`milestone_acceptance.command_payload_hash`）。V0.2/DEV-PLAN-004 的 0071 描述未含 0074 增列；V0.5 蓝图必须按现形描述，避免迁移脚本按裸 0071 生成。阻断：否（C-1 承接）。 |
| R5-F03 | Observation | 历史证据可追溯性核验：`work_package_evidence` 行携带源身份（domain/type/id/revision/uri/hash/authority 快照），WP 改属 Product 不需要改写 evidence 行本身——evidence 的归属 FK 跟随 WP 聚合改造（expand 加列，旧行保留旧键）；失效/评估历史同理 append-only 保留。V0.2 §9 "No evidence/evaluation rewrite" 在现 schema 上可执行。阻断：否。 |

### R6 — Product Git Document Projection：PASS WITH CONDITIONS

**现状核验（均按 `277ff0b1` blob）：**

- `doc_key = wp-{work_package_id}`（`work_package_projection.rs` blob `8ab7ff30…`）；文档身份落 `ai.project_document (project_id, doc_key, doc_type)`，唯一锚含 `document_tenant_id_project_id_id_key (tenant_id, project_id, id)`（0001 baseline）；路径由 `knowledge::canonical_path(project_code, DOC_TYPE, doc_key)` 派生（Project code 进路径）。
- 写协调 = `knowledge_write_coordinator::acquire(pool, project_id, …)`——**Project-scoped 锁**；幂等账本 `ai.knowledge_write_operation (tenant_id, project_id, operation_id, command…)`（0001 建表，0069 仅扩 command CHECK 白名单加 `bind_work_package_projection`）——**Project-keyed 账本**。Git 先行 → 单事务（claim → document/revision 行 → wp_revision 插入 → 聚合 CAS → complete）——幂等可恢复结构在位。
- **0069 只做类型/命令白名单扩展，无 Product 语义** —— V0.2 §7 判断属实（blob `821b6312…`）。

**判断：** Product-owned WP 需要独立 Product namespace 或共享容器的 owner-scope 泛化，V0.2 §7 的六项要求（身份、锁、账本、幂等、历史不可变、修订钉址）方向正确且与现状缺口一一对应。

| ID | Severity | 发现 |
|---|---|---|
| R6-F01 | **Major** | owner-scope 具体方案未决且**三处基础设施同改**：`ai.project_document`（project-keyed 唯一锚 + project_code 路径）、`ai.knowledge_write_operation`（project-keyed 账本 + 唯一性）、`knowledge_write_coordinator::acquire`（project 参数锁）。任选其一（泛化 owner-scope 列 / Product 独立 namespace 表 / 双轨并存）都牵动 Requirement 等既有 doc_type 使用方，必须由 V0.5 成文并独立评审；历史 Project document 行与 Git 路径保持不可变（V0.2 已承诺）。建议：把"双轨并存、新 WP 文档落 Product namespace、旧文档只读"作为候选方案输入 V0.5 评审。阻断 Owner Acceptance：否；阻断实现：是。 |
| R6-F02 | Observation | 锁与聚合 CAS 的层级差异值得在后继设计明示：现锁是 Project 级粗粒度（同 Project 串行），Product 级锁会扩大串行域；若改为 Product 级锁 + 聚合行锁，需论证死锁序（锁序：聚合行 → 文档锁）。阻断：否。 |

### R7 — Evidence 与权限边界：PASS WITH CONDITIONS

**四层权限区分核验（能看到 WP / 能看到 Task / 能读 Evidence source / 能执行 Evidence evaluation）：**

- 能看到 WP：现实现 = `require_project_visible`（pinned `support.rs`/`authz.rs`：interactive 人类 = owning-Team 有效成员 Team-wide；凭据通道 = 显式 `core.project_member` 行；404 不泄露）。
- 能看到 Task：Task 端点同口径（`require_task_project`）。
- 能读 Evidence source：证据行只存类型化源引用（domain/type/id/revision/uri/content_hash/authority 快照），不复制正文；源读取授权在源域适配器，WP 不持有源授权 —— V0.2 §6 与现 schema/服务一致（`record_evidence` 只落引用与哈希）。
- 能执行 evaluation：`run_evaluation` 为普通 project-visible 操作（模块头注释引 DEV-决策-003 §25/§26：确定性转换无新增审批闸）。

| ID | Severity | 发现 |
|---|---|---|
| R7-F01 | **Major** | **IV-ACCESS-001 谓词在 pinned HEAD 未实现**：WorkPackage 全部路由仅 `require_project_visible`；`authz.rs` 无任何 product membership/association 分支；ai-pm `277ff0b1` 本身只是把该规则写入 `AGENTS.md`（docs-only，1 file changed），PR #84 已关闭未合并（IV-ACCESS-001 §4 明录）。由此产生双向偏差：① 拥有 Product membership 但非 owning-Team/Project 成员者按现谓词**不可见** WP（违反 IV-ACCESS-001 的 delivery reads 授权）；② 反向，owning-Team 人类成员可见**任意**关联/未关联 Project 的 WP（广于 IV-ACCESS-001 的 Product 上下文边界，但属既有 Team-wide 契约，不由本候选单方收窄）。建议 C-2：V0.5/实现设计必须定义 Product-owned WP 路由的双通道谓词（Project-scoped 原契约 OR Product member + 有效关联的 Product-context 通道）、tenant 配对、404 语义，并列出每条路由的授权矩阵。阻断 Owner Acceptance：否；阻断实现：是。 |
| R7-F02 | Observation | 评估执行权在 Product 上下文中的归属未决：Product-context 成员（非 Project 成员）能否 `run_evaluation`/`record_evidence`/create revision，属授权矩阵决策点，应随 C-2 一并裁决；现注释口径（确定性转换、无新增闸）只覆盖 Project 成员场景。阻断：否。 |
| R7-F03 | Observation | `record_evidence` 的 `authority_status` 为客户端透传字符串（服务注释自认"骨架版为透传"），与 DEV-PLAN-004 V0.4 "Receipt payloads are internal trusted values, never accepted from client JSON"（V0.4 行 639）冲突——并入 R8-F01 处理。阻断：否。 |

**撤回后历史 evidence**：证据行与失效/评估历史 append-only 保留（R5-F03），关联撤回不删除、不改写；"仍可追溯但不获得新访问权"与 IV-ACCESS-001 §2.5/§2.6 一致——采纳。

### R8 — Migration 0070 与 DEV-PLAN-004 V0.4 契约一致性：PASS WITH CONDITIONS

**逐字段对照（真实 SQL vs V0.4 文本，行号可追溯）：**

| 维度 | 0070 现形（blob `452286a0…`） | DEV-PLAN-004 V0.4（PROPOSED） | 判定 |
|---|---|---|---|
| 源身份 | `evidence_id text NOT NULL`、`evidence_revision_id text NULL`、`evidence_uri text NULL` | `source_object_key, source_revision_key varchar(512) NOT NULL; canonical opaque keys, never UUID-coerced`（V0.4 行 180/435；行 1136 "no UUID-only polymorphic target"） | **漂移**：字段名/可空性/语义均不同；revision 键现网可空 |
| 信任模型 | `record_evidence` 接受客户端 JSON，`authority_status` 透传（`work_package_evaluation.rs` 注释"骨架版为透传字符串"） | 事务外 adapter receipt，"Receipt payloads are internal trusted values, never accepted from client JSON"（行 639/1162/1170） | **漂移（实质）**：intake 信任根不同，非改名可调和 |
| 幂等/唯一 | `uq_wpe_source (tenant, project, criterion, domain, type, id, revision)` | opaque key + receipt hash + freshness policy（行 1170） | 语义重叠，键形不同 |
| Milestone evidence | 0071/0074 现形同 0070 风格 | 行 1142：typed opaque keys、不复用 WP evaluation 行 | 漂移同源 |

| ID | Severity | 发现 |
|---|---|---|
| R8-F01 | **Major** | 漂移**属实且实质**（身份键形 + intake 信任模型两层），V0.2 §6 的"冻结前调和"要求正确且必要。裁决建议（供 V0.5/Owner 抉择，评审不代决）：短期以 **expand** 方式在 evidence 表新增 opaque-key 列并双写（旧行/旧列保留为 legacy 形态，历史 evidence 行永不清空、永不可读性降级），intake 信任模型切换作为独立评审的适配器增量；**不做 in-place 改写**。阻断 Owner Acceptance：否；阻断实现（schema 冻结）：是。 |

**是否存在契约冲突导致迁移破坏历史 evidence —— 不存在必然破坏**：evidence/invalidation/evaluation 各表 append-only 且行内自洽（哈希、快照、operation_id 幂等），任何调和都可在不动历史行的前提下 additive 展开；阻断仅存在于"若直接按 V0.4 形态重声明 evidence 表"这一错误路径上。

## 4. 发现列表汇总

| ID | 严重级 | 一句话 | 阻断 Owner Acceptance | 阻断后续实现 |
|---|---|---|---|---|
| R1-F01 | Major | defect_ref（0073）为第 22 张 WP 引用表，清单遗漏 | 否 | 是（V0.5 冻结前） |
| R1-F02 | Minor | §8 分类未显式点名 wp_criterion_decomposition_ref | 否 | 否（C-1 承接） |
| R1-F03 | Observation | 应用层 WP 消费面（task_plan/traceability/defect_triage）未盘点 | 否 | 否（C-1 承接） |
| R2-F01 | Minor | 评估"消费 Primary Tasks"措辞与实现不符 | 否 | 否 |
| R2-F02 | Observation | 无主归属解除/改派 API；re-home 须新建契约 | 否 | 实现设计前补齐 |
| R2-F03 | Minor | Task 分类字段现网不存在，第三读集分类无数据支撑 | 否 | 否 |
| R3-F01 | Observation | 三列唯一锚缺失清单核验属实（task/requirement/milestone + 两链接表） | 否 | 是（DDL 冻结前） |
| R3-F02 | Minor | 存量跨聚合 FK 端点型无 tenant 绑定（含 fk_woee_evidence 单列） | 否 | 否（V0.5 表态） |
| R3-F03 | Major | 撤回/赋主锁序协议未成文，TOCTOU 窗口 | 否 | 是 |
| R4-F01 | Minor | 三分类读集 = 新读模型；分类字段与 API 契约前置缺失 | 否 | 否 |
| R4-F02 | Observation | 评估不消费 Task 完成（正向事实，须保持） | 否 | 否 |
| R5-F01 | Major | 跨表 expand 次序/幂等回滚/双读校验未成文 | 否 | 是 |
| R5-F02 | Observation | Milestone acceptance 现形 = 0071+0074 | 否 | 否（C-1 承接） |
| R5-F03 | Observation | evidence/评估历史可随聚合 additive 改造，无需改写（正向事实） | 否 | 否 |
| R6-F01 | Major | Product 文档投影 owner-scope 方案未决（容器/账本/锁三处 project-keyed） | 否 | 是 |
| R6-F02 | Observation | 锁粒度由 Project 级改 Product 级的串行域/死锁序需论证 | 否 | 否 |
| R7-F01 | Major | IV-ACCESS-001 谓词 pinned HEAD 未实现；授权矩阵未定义 | 否 | 是 |
| R7-F02 | Observation | Product-context 成员的评估/证据写权限未决 | 否 | 否 |
| R7-F03 | Observation | authority_status 客户端透传 vs V0.4 receipt（并入 R8-F01） | 否 | 否 |
| R8-F01 | Major | evidence 身份+信任模型双层契约漂移确认，冻结前须调和 | 否 | 是（schema 冻结） |

Critical：无。Major 共 6 项（R1-F01、R3-F03、R5-F01、R6-F01、R7-F01、R8-F01），全部为"必须在后继蓝图/实现设计阶段落实的条件"，不动摇 V0.2 的领域模型方向，故整体判 PASS WITH CONDITIONS 而非 NEEDS REVISION。建议随 V0.2 小版本补遗回写的两条：R2-F01 措辞、R1-F02 逐张点名（不由评审者代改 V0.2）。

## 5. 21 张表完整核验清单（含目标归属建议）

| # | 表 | 创建 | 现行 scope 锚 | V0.2 §8 归属 | 评审备注 |
|---|---|---|---|---|---|
| 1 | delivery.work_package | 0068 | tenant+project 复合 FK→core.project；uq (t,p,code) | Product-owned 根 | 目标 PK 锚 `(tenant_id, product_id, id)` 需新增 |
| 2 | delivery.work_package_revision | 0068 | 复合 FK→根；revision_no 唯一 | Product-owned | 不可变；Git 钉址保留 |
| 3 | delivery.work_package_outcome_criterion | 0068 | 复合 FK→根/修订；修订内 key 唯一 | Product-owned | OD-02 键跨修订稳定 |
| 4 | delivery.work_package_requirement | 0068 | 复合 FK→根；端点 FK→requirement | 跨 scope 关系 | 需携 product_id + requirement_project_id（V0.2 §5.1）；现 FK 无 tenant 列（R3-F02） |
| 5 | delivery.work_package_decomposition | 0068 | 双端复合 FK→根 | Product-owned | DAG 同 Product 内双端同 scope |
| 6 | delivery.work_package_milestone | 0068 | 复合 FK→根；端点 FK→milestone | 跨 scope 关系 | contributes_to 不验收 |
| 7 | delivery.work_package_task | 0068 | PK (t,project,task)；双端 FK | 跨 scope 关系 | 全局唯一主归属锚；目标形态见 V0.2 §5 |
| 8 | delivery.requirement_responsibility | 0068 | FK→requirement；principal→core.principal | Project-owned 支撑 | 留守 Requirement Project；主体资格写服务校验 |
| 9 | delivery.work_package_responsibility | 0068 | 复合 FK→根；uq 当前 accountable | Product-owned | 角色非 ACL |
| 10 | delivery.work_package_evidence | 0070 | 全链复合 FK；uq_wpe_source | Product-owned | R8-F01 契约漂移主体 |
| 11 | delivery.work_package_evidence_invalidation | 0070 | 六列复合 FK→evidence；幂等双唯一 | Product-owned | append-only |
| 12 | delivery.work_package_outcome_evaluation | 0070 | 复合 FK；evaluation_no/operation_id 唯一 | Product-owned | 两段式：preflight 事务外 |
| 13 | delivery.work_package_outcome_evaluation_criterion | 0070 | 复合 FK→evaluation/判据 | Product-owned | |
| 14 | delivery.work_package_outcome_evaluation_evidence | 0070 | 复合 FK；**fk_woee_evidence 单列** | Product-owned | R3-F02 |
| 15 | delivery.milestone_acceptance_revision | 0071 | (t,project,milestone,id) | Project-owned 支撑 | 现形含 0074 增列于 #17/#19 |
| 16 | delivery.milestone_acceptance_criterion | 0071 | 复合 FK→验收修订 | Project-owned 支撑 | |
| 17 | delivery.milestone_acceptance | 0071 | 唯一成功验收；0074+command_payload_hash | Project-owned 支撑 | SignAcceptance 人类红线 |
| 18 | delivery.milestone_acceptance_evidence | 0071 | FK→acceptance；0074+criterion_key | Project-owned 支撑 | |
| 19 | delivery.wp_criterion_upstream_ref | 0072 | 复合 FK→判据；端点 FK→requirement/修订 | 跨 scope 关系 | 钉确切 AC 修订 |
| 20 | delivery.wp_criterion_decomposition_ref | 0072 | 双端复合 FK→判据；活边配对唯一 | Product-owned（判据级分解） | V0.2 §8 未显式点名（R1-F02） |
| 21 | delivery.task_criterion_delivery_ref | 0072 | 端点 FK→task/判据；复合 FK→WP 判据 | 跨 scope 关系 | 目标需携 source project provenance |
| 附 | delivery.defect_ref | **0073** | 复合 FK→WP 根/修订（可空） | **V0.2 未归类（R1-F01）** | 外部引用表，须在 V0.5 归类 |

另有非表增量：0068 聚合游标复合 FK；0070 `current_outcome_evaluation_id`；0071 `current_acceptance_revision_id`；0072 `task_acceptance_criterion.supportive(+_reason)`；0073 `uq_issue_tenant_project_id`；0069 `ai.project_document` doc_type 与 `ai.knowledge_write_operation` command 白名单。无 view/trigger 关联。

## 6. Primary WorkPackage 策略结论

**采纳 V0.2 §3.1 候选策略**（评审确认为技术建议、非新 Owner 决策）：delivery Task 全局至多一个 Primary WorkPackage；Primary 所属 Product 必须为该 Task 活跃 `task_product` 受益方；额外 beneficiary 链接不产生额外 Primary；行政/未分配 Task 走显式分类与原因；1.0 Alpha 不引入 shared-execution 关系。与 DEV-决策-003 §17.4/§18、DEV-PLAN-002 V1.1 §4.8、DEV-PLAN-005 V0.5 无矛盾（§3）。代价（同物理 Task 双 Product 追踪需复制 Task + 依赖链接）已由 V0.2 显式声明为 1.0 Alpha 有意限制；若未来需要共享执行关系，须重新走 Owner 决策。附带条件：R2-F01/R2-F02/R2-F03 与 R3-F03。

## 7. 跨作用域关系与授权结论

- 跨 scope 关系（WP→Requirement/Milestone/Task/判据引用/defect_ref）目标形态 = Product owner scope + 源 Project provenance + 类型化复合引用；现网端点型 FK 无 tenant 列的 legacy 面须在 V0.5 表态（收紧或保留并说明）（R3-F02）。
- 数据库层 tenant 一致性：WP 域内 FK 已复合绑 tenant；跨聚合 FK 与三列锚缺口见 R3-F01；纯 DB 约束无法表达"链接活跃性"，必须由服务层事务 + 一致锁序承担（R3-F03），并配并发回归测试。
- IV-ACCESS-001 原则在 V0.2 中作为读路径目标正确引用；实现缺口与授权矩阵条件见 R7-F01/R7-F02。Product membership 不因 WorkPackage 或 evidence 获得对未关联 Project/KB/PC/ProjC 的访问权——V0.2 §6 表述与决策 §2.5/§2.6 一致，采纳。

## 8. 历史迁移建议（在 V0.2 §9 基础上的增量）

1. **可自动映射**：仅 Cohort A（存在权威历史 Product 归属证明的 WP）；证明形态须由 Owner 批准的迁移规则定义（如创建期审计事件中的显式 product 指定记录），现 schema 无此字段时一律降级人工。
2. **必须人工确认**：Cohort B（Project 多 Product 关联或证明不足）与所有 `work_package_task` 既有行的归属落位（其 product_id 依赖 WP 根先落位）。
3. **无法映射**：Cohort C 留守 legacy Project scope，可读不可改派；不孤儿化、不伪造。
4. **展开次序（C-3 建议）**：补唯一锚（R3-F01 清单，NOT VALID + 并发索引）→ WP 根 + 双写 → assignment → evidence/evaluation → traceability 三表 + defect_ref 引用端 → 读切换 → contract。每步独立迁移号、幂等 operation 键、行数/校验和 dual-read 比对、可独立回滚。
5. **保留性**：原始 ID、revision_no、Git commit/path/hash、evidence/evaluation/acceptance/audit 全保留；Git 历史不重写、旧 document 指针只读。
6. **可重复执行**：全部回填以 (tenant, 对象, batch) 幂等键可重放；失败回滚 = 反向 contract 迁移 + 旧读路径存活窗口期。

## 9. 测试覆盖缺口

现有覆盖（核验 @ `277ff0b1`）：应用层 `tests/work_package.rs` 6 用例（创建/零必需判据拒绝/键延续/realizes 重钉与未批准拒绝/同 Project 赋主冲突+幂等）；`tests/work_package_evaluation.rs` 5 用例（全必需证据通过达成/缺证据失败不改状态/失效只影响未来评估/reopen 保历史/operation_id 重放）；`tests/work_package_traceability.rs` 8+ 用例（upstream 保存与未批准拒绝/三态交付/TR1-TR2 报告/分解需活边/TR3 ready 闸与支撑标注/TR2 阻断计划提交/影响清单）；API `tests/pm_work_packages.rs` 2 用例（创建→证据→评估→达成 e2e；名不副实的 cross_project 用例）。

缺口（目标行为，进入实现前必须补）：

1. 跨 Project Task 赋主拒绝分支无直接测试（REST handler 分支存在；`cross_project_work_package_is_404` 实际断言 200，名字误导——任务文档 §15 判断核验属实）。
2. 赋主 vs 关联撤回并发竞争（R3-F03）无实现无测试。
3. Product-owned 目标行为全家：跨 Project 赋主成功/两链接缺失拒绝/全局跨 Product 唯一/三分类读集/IV-ACCESS-001 Product-context 授权矩阵/撤回后 blocked 语义/defect_ref 引用端改造后行为。
4. Product Git projection：Product namespace 身份/锁/幂等崩溃恢复（R6-F01 方案定后）。
5. Evidence opaque-key 契约切换的兼容测试（R8-F01 方案定后）：旧形态行可读、新 intake 拒绝客户端直供 receipt。

## 10. 总体评审结论

**PASS WITH CONDITIONS。** V0.2 候选的领域模型、跨 scope 完整性策略、no-guess 迁移纪律、Git projection 要求与 evidence 授权边界全部通过独立源码核验；其自我披露的缺口（21 表、anchor 缺失、0069 局限、契约漂移、时间区间缺失）逐条属实。评审新增发现以清单完备性（defect_ref、应用层消费面、锁序协议、展开次序、授权谓词）为主，均已转化为 C-1…C-5 条件，无一动摇模型方向。本结论不构成 Owner Acceptance，不构成实现授权。

## 11. Owner Acceptance 前置条件

Owner Acceptance V0.2 时建议同时确认/授权：

1. 接受 C-1…C-5 为后继 DEV-PLAN-004 V0.5（或后继版）的强制输入；
2. 裁决 R8-F01 的调和走向（expand 双轨 vs 其他）与 R7-F02 的 Product-context 写权限归属；
3. 确认 R2-F01 措辞修正与 R1-F02 逐张点名以 V0.2 补遗或 V0.5 承接；
4. 明确本候选通过 ≠ 任何 migration 编号预留、DDL 执行、代码合入授权（与候选 §10 一致）。

## 12. 后续实现阶段的禁止与允许

**禁止（直至独立实现任务获 Owner 激活）：** 修改 ai-pm 源码/SQL/migration/API/测试；执行任何数据库 DDL/回填；预留 migration 编号；修改 V0.2 为"已接受"版本；把本评审结论表述为 Owner Acceptance；改写既有 audit/evidence/evaluation 历史；静默推断历史 Product 归属。

**允许（治理仓库内）：** 依据 C-1…C-5 起草 DEV-PLAN-004 V0.5 候选（仍须独立评审）；以补遗形式修订 V0.2 措辞（保留版本历史）；登记本报告结论与条件；准备实现任务的派发材料（含本报告 §9 测试清单与 §3 场景）。

## 13. 未决事项与移交

- 全部发现与条件已在此成文；无 UNVERIFIED 项（评审涉及的所有文件均按 pinned blob 直接读取）。
- 本地工作副本说明：ai-pm 本地 checkout 位于 goal-chat 修复分支（非 master）；本评审对每个引用文件先做 blob 比对（`git hash-object` vs `git rev-parse 277ff0b1:<path>`），8 个核心文件字节一致，`support.rs`/`authz.rs` 两文件按 pinned 版本重读后采信。
- 后继评审提示：DEV-PLAN-004 V0.5 交付后应做 targeted re-review（范围：C-1…C-5 落实情况 + §9 缺口测试计划）。
