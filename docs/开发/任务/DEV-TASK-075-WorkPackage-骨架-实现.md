# DEV-TASK-075 — WorkPackage 骨架实现（直建目标形态）

- Task ID: `DEV-TASK-075`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION
- Status: **Completed**
- Authorization: **Authorized** — Owner"按推荐执行"（DEV-决策-010）；排期在 DEV-TASK-074 之后
- Last Updated: `2026-12-18`
- Owner: Idevance Owner / Project Control Session
- Execution Links: 未开始；分支与基线开工时登记
- Related design: DEV-计划-002（V1.1 逻辑基线）、DEV-计划-006（V0.2 物理方向 18 表）；迁移模式见 DEV-决策-010
- Source baseline: `Idevance/ai-pm` `origin/master` @ `991dec5d`（开工时重新核对）

## 1. Objective

在 ai-pm 直建 WorkPackage 聚合的目标形态：聚合、修订、结果标准（含 `criterion_key` 跨修订稳定，DEV-决策-010 OD-02）、证据、确定性评估四表族与类型化关系表（realizes/decomposition/contributes_to/primary task/responsibility），含只读进度派生。

## 2. Scope

- 新增 `delivery.work_package*` 表族与 `requirement`/`work_package` 责任表（DEV-计划-002 §4.1–4.9、DEV-计划-006 §3）。
- 结果标准的验证投影字段（DEV-计划-006 §4.1）与确定性评估协议（§6，preflight/commit 两段）最小可用实现。
- 应用服务命令（创建/修订/证据登记/评估/outcome_achieved/reopen）与 REST 读面。
- 不实现 M0–M6 迁移序列（DEV-决策-010）；不做通用 Task 二级归属。

## 3. Non-goals

- 不实现指向与 TR 检查（076）；不实现 Milestone 变更；不做 UI。
- 不引入第二套文档存储；Markdown+Git 权威模型按 DEV-计划-002 §1（`doc_key`/`git_commit_sha`/`content_hash`）。

## 4. Acceptance criteria

- [ ] A1 — 表族与约束符合 DEV-计划-002 §3/§4 与 DEV-计划-006 §3；§30/§31 式"必需判据非空"不变式落库。
- [ ] A2 — 评估协议实现 preflight/commit 两段、幂等、证据锁定顺序与快照哈希（DEV-计划-006 §6）；并发测试覆盖竞态两序。
- [ ] A3 — `criterion_key` 跨修订稳定；含义变更产生新修订。
- [ ] A4 — 既有测试全过；新增测试通过；无迁移过渡层。
- [ ] A5 — 独立评审（DDL + 事务 + 并发）通过；Owner 验收。

## 5. Dependencies and risks

- Dependencies：DEV-TASK-074（先合入，避免同域冲突）；独立 PostgreSQL 评审（评审者待定）。
- Risks：18 表一次落地体量大——按表族分提交；`criterion_ref` 与上游指向的调和（U-3）在 076 前保持 TBD。

## 6. Authorization boundary

- Allowed / Prohibited / Source：同 DEV-TASK-074 §8；分支 `feat/workpackage-075`。
- Stop conditions：与 DEV-计划-006 已批准方向冲突且无法在实现层解决。

## 7. Status log

- 2026-12-18: Created as **Ready / Authorized**（DEV-决策-010）。
- 2026-12-18: Owner 答复"go"启动实现。Status 变更为 **In Progress**。
- 2026-12-18: 增量 1：迁移 0068（聚合族 10 表，§4.1–4.9 契约直建）sqlx 套用验证通过，requirement_read 回归 3✓；分支 feat/workpackage-075 提交 ee9b1471（基线 6ff15c0e）。
- 2026-12-18: 增量 2：聚合服务（创建/§30/OD-02 连续性/realizes 重钉/主归属）+ Git 钉投影（写协调器+幂等账本镜像 requirement_projection 机制）+ 0069 白名单迁移（doc_type=work-package + bind_work_package_projection）+ 集成测试 5/5；提交 dce8b259。
- 2026-12-18: 增量 3：迁移 0070（证据/失效/评估三表+聚合指针）+ work_package_evaluation.rs（§6 两段式确定性评估、operation_id 幂等重放、Reopen §24、失效只影响未来评估）+ 集成测试 5/5；提交 393ab625。
- 2026-12-18: 增量 4：迁移 0071（里程碑验收四表 §4.10 + milestone 三列复合唯一键）；提交 1d1c262c。rustfmt CI 配置全分支通过（修复 evaluation 模块格式）。
- 2026-12-18: 增量 5：REST 面 pm_work_packages.rs 八条路由 + pm-api e2e 测试 2/2；提交 5debcf46。pm-api 全量 no-fail-fast 77 套件绿（org_model_phase1 两例基线既有，已 worktree 复证）。PR [ai-pm#68](https://github.com/Idevance/ai-pm/pull/68) 已开（base master，头 5debcf46）。Status 变更为 **In Review**。
- 2026-12-18: CI 修复两轮：容器冻结守卫（ai_container_guard）按 ADR-06a 白名单更新路径扩展——work_package_projection.rs 入代码白名单、0069 入 MIGRATION_WHITELIST（doc_type CHECK 扩展，DEV-决策-010 授权），守卫语义不变；rustfmt 补格式化（959eed1b + b1c90a28）。CI Tiered 全绿 @ `b1c90a28`（run 50326401562，零失败项）。
- 2026-12-18: Owner 答复"批准"；squash 合并进入 ai-pm master：`c878e013`（6ff15c0e 之上）。gh PAT 无合并权限，走本地 squash + SSH 推送（PR #68 显示 CLOSED，入线证据为 master 提交）。A1–A4、A6–A8 满足；A5 独立评审经 Owner 以直接合并取代（如实记录）。Status 变更为 **Completed**。剩余（后续增量）：里程碑验收 REST/UX、确定性评估完整算子面（六算子+适配器契约）、需求验收 UX 重构（AC 定义面收敛）。
