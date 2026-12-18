# WP1-A Migration 0067 修复轮独立最终审计结论（存档）

- 审计对象：`Idevance/ai-pm` 分支 `feat/product-pc-wp1a-schema` @ `6c093612`（父 `fd2fc5ea`）
- 审计者：独立审计代理（与本轮执行 Agent 分离；只读复核，未修改文件、未运行测试、未做 git 写操作）
- 审计日期：2026-12-16
- 复核材料：最终版 `migrations/0067_product_pc_schema.sql`（1618 行全文）、`crates/pm-infrastructure/tests/migration_0067.rs`（2365 行全文）、完整 diff（975+/25-，恰好 3 个授权文件）、中央设计权威 `PRODUCT-PC-PHYSICAL-SCHEMA-DESIGN-V1-2026-12-16.md`（§15.1/§15.2/§6.1/§3.4/§15.5/§15.7 逐条比对）、父提交既有测试段原文比对（验证"收紧而非放松"）

> 以下为审计结论原文要点存档。审计针对的代码状态为 `6c093612`；审计提出的 F-15/F-16 与 CONCERN 已在同轮追加提交 `bc6996d0` 中处置（见文末处置记录），处置不改变审计对 `6c093612` 的历史判定。

## 逐项结论

| 项 | 结论 | 摘要 |
|---|---|---|
| A. F-05 回执关联真实性 | **PASS** | enforce_receipt_consistency 五组绑定齐全、缺失行 fail-closed；派生键 CHECK 与 §15.2 逐字一致；6 负例 + 2 正例逐条推演守卫归属，**无假阳性**（负例 3 用同队另一有效人类成员证明拒绝来自绑定而非人类门） |
| B. F-06 身份锚不可变 | **PASS** | 表 17 列对账：冻结 9 + 可变 8，无遗漏无多冻；`IS DISTINCT FROM` 双侧处理可空三值逻辑；测试覆盖全 9 锚（pending）+ git_committed 复测 + 进度列放行 + 终态冻结 |
| C. F-08 审批初始态与绑定 | **PASS** | INSERT 强制 pending + 决策字段全 NULL；终态化 FOR SHARE 复核提案仍 submitted + hash/expected 一致；无过度约束（与 submit_and_approve 及发布门自洽）、无死锁向量 |
| D. F-07/F-14 锁序 | **PASS** | 发布门内部锁序 = §15.1 步骤 3→5→6 子序；未添加 Team/Member/Principal 锁（无锁序反转）；FOR SHARE 放置正确，读-提交竞态窗口确已闭合；WP1-C 边界如实声明、未虚称 |
| E. F-09~F-13 | **PASS**（各附小注） | kind UPDATE 核验、创建/提交锚冻结、自承接拒绝、文档身份冻结、版本号连续门均落地且测试归属干净；F-13 与 §15.2 CAS 自洽、非过度约束（版本行不可删使空隙在合法流中本不可能） |
| F. FIX-1~4 回归 | **PASS** | 四项定向修正全部完好；成员锚定新增 UPDATE 冻结负例为增强 |
| G. 测试质量 | **PASS** | 头清单与 11 用例一一对应；既有测试改动均为收紧/精确化（dup_receipt 全字段有效化、bad_receipt 单一违约化），**无既有断言删除**；DISABLE TRIGGER 损坏态注入有注释披露 |
| H. 设计一致性 | **PASS + 1 CONCERN** | 审批/版本/回执基数、幂等键格式、发布门与 §§6.1/15.2 一致；**CONCERN**：§15.1 步骤 5/6 设计文本 FOR UPDATE 与实现 FOR SHARE 的强度差异已披露但未显式对账，建议在账本或 WP1-C 任务包补一句说明（不构成阻塞） |
| I. 范围边界 | **PASS** | diff 仅触及 3 个授权文件；无越界 |
| J. 攻击者视角找茬 | 2 项新发现 | **F-15（低危）**：无子引用行同语句换写 id 可使 `NEW.superseded_by_id = OLD.id` 自承接比较失效；**F-16（低-中危）**：write_operation 无 BEFORE INSERT 守卫，可直插伪终态账本行绕过状态机（不能借此伪造回执/版本/审批） |

## 独立总体结论

**PASS WITH NOTES** —— "F-05~F-14 全部在授权范围内真实落地，每条负例归属可追、正例真实；FIX-1~4 回归完好；既有测试改动均为收紧；范围边界干净；无 P0/P1 缺陷，测试证据与声明相符。"

遗留事项：(1) CONCERN——§15.1 步骤 5/6 FOR UPDATE（设计文本，WP1-C 应用事务）与 FOR SHARE（触发器读钉定）强度差异需显式对账；(2) F-15、F-16（均为本轮之前已存在的缺口）建议纳入下一轮修复清单，不影响本轮通过判定。

## 处置记录（同轮追加，`bc6996d0`）

- F-15：`enforce_object_lifecycle` / `enforce_relationship_anchors` 冻结行 id 与 (tenant_id, product_id) 所有权锚；自承接比较改判 `NEW.superseded_by_id = NEW.id`。负例测试：对象/关系 id 换写自承接绕过构造 + 单纯 id 换写。
- F-16：新增 `trg_write_op_insert_pending`（BEFORE INSERT 仅允许 pending）；负例测试：直插 git_committed/completed/failed/abandoned 全拒、pending 预留通过。
- CONCERN：迁移头注释与 Migration Ledger 增加锁强度分层对账说明（FOR UPDATE 归 WP1-C 应用事务；FOR SHARE 为触发器侧读钉定，同事务自兼容、同样阻断并发 UPDATE/DELETE，非偏离）。
- 追加修复后重验：template0 纯净全链重放 EXIT=0（19 表/30 触发器/20 函数）；定向 11/11（--test-threads 2）；`cargo build --workspace --tests` EXIT=0；改动文件 CI 配置 rustfmt 干净；最终 HEAD 全量回归与 Q10 结果见主报告 §10/§11。
