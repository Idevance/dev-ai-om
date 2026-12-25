# DEV-TASK-140 — Alpha 复杂度收敛审查（2026-12-25）

## 1. 结论

**建议：停止扩大 C-1 全仓普查，转入有边界的 Alpha 设计收敛。**

此前审查把“未来完整兼容设计所需的全部证据”与“Alpha 首次可交付所需的最小正确性”混在了一起，导致 C-1…C-5、Evidence Contract Drift、O-02 看起来都必须在实现前彻底关闭。这个门槛过宽，不符合 Alpha 的交付目标。

本审查不是 Owner Acceptance，也不批准实现。它提出一份待 Owner 确认的 Alpha 范围基线。

## 2. Alpha 要实现的最小用户价值

Product 可以创建并管理一个 WorkPackage，把来自不同 Project 的 Tasks 组织为同一个 Product outcome；Task 仍有唯一业务 Owner，Project 只表示执行上下文。Product 成员可在 Product 边界管理 WorkPackage；执行仍受各自 Project 的既有授权约束。

## 3. Alpha 必须保留的规则（不可删减）

| 必须项 | Alpha 最小规则 | 原因 |
|---|---|---|
| 业务归属 | Task 的 `owner_project_id` / `owner_product_id` 恰好一个非空；`project_id` 是可空执行上下文 | 防止 Owner 与执行位置混淆 |
| WorkPackage 归属 | WorkPackage 归属一个 Product；可组织多个 Project 的 Task | 本次需求本身 |
| Task 归属不随加入 WP 改变 | 加入/移出 WorkPackage 不改变 Task Owner 或 Project | 防止隐式转移权限和责任 |
| Product / Project 权限分离 | Product Membership 只授予 Product 范围权限；不能自动获得 Project、Repository、Run 或源 Evidence 权限 | 防止跨 Project 越权 |
| 执行绑定门槛 | Product-native Task 未绑定有效 Product–Project link 前，不进入 Ready/Run；绑定后仍按该 Project 的权限执行 | 避免无执行上下文的 Task 进入执行系统 |
| 受益关系分离 | `task_product` 继续表示 Task 服务哪个 Product，不替代 Task Owner，也不替代 WP membership | 保留现有业务语义 |
| 验收身份与版本 | 正式 Product Acceptance 由真实 Product Member 作出，绑定当时的精确 Task Revision；旧 Revision 验收不满足新 Revision | 这是 Owner 已明确批准的 Option A，不在本次收敛中重开 |
| 历史保护 | 既有 Project-owned WorkPackage 与历史记录保留原语义；不根据 Project→Product 关系自动推断历史 Owner | Project–Product 是 N:M，自动归属会产生歧义 |

## 4. 可以明确推迟的事项

| 条件 / 议题 | Alpha 处理 | 重新打开的触发条件 |
|---|---|---|
| C-1 全仓 425 Rust 文件、全部动态 SQL/所有内部调用者的穷尽 census | **推迟**。改为只审计被 Alpha 改动直接触及的表、写路径、读路径、REST 路由和后台消费者；对未触及 Project execution surfaces 保持原样 | 某调用路径必须接受 Product-native Task，或会读写被改造的数据 |
| C-2 全系统授权矩阵与全量负向测试 | **收敛**为 Product WP、Task Owner、Project execution、Acceptance 四个边界的最小矩阵和正/负向测试 | 新增跨域读写、委托或共享执行 |
| C-3 全系统锁序 census | **收敛**为受影响写事务的锁顺序与竞争测试：Task Revision / Acceptance / Completed；WP membership 与 WP lifecycle | 新锁对象、跨聚合事务或实际死锁证据 |
| C-4 全量 expand/contract、全历史 backfill、完整回滚演练 | **推迟全量回填**。Alpha 采用新增字段/关系的兼容迁移；旧记录保持 legacy Project scope，不猜测 Product；实现前仍须有可执行的前向迁移和失败安全方案 | 要迁移历史数据、移除旧列/FK，或切换默认读写路径 |
| C-5 完整 Product Git projection 重构 | **暂缓独立重构**。Alpha 必须先确定 Product 文档的稳定身份/路径和并发写保护；可复用现有 projection adapter 时优先复用，不要求先重建整个文档系统 | 现有 adapter 无法安全表达 Product-owned 文档或发生跨租户冲突 |
| Evidence Contract Drift 全量统一 | **推迟全平台 Evidence 契约统一**。Alpha 只实现 WP 必需的来源身份、来源 Project、读取授权和不可变快照/校验信息；不把 Evidence 扩展成通用插件/receipt 平台 | 接入新的 Evidence provider、需要跨租户来源、或现有字段无法证明来源与授权 |
| O-02 全面兼容/切换方案 | **收敛**为“旧记录原样保留，新记录按 Product owner 写入；不自动回填”的 Alpha 兼容策略。旧 API/路由在过渡期保留 | 计划删除旧 API、旧列或迁移历史 WorkPackage |
| 全量 MCP/worker/admin/import census | **推迟**。只验证 Alpha 新建/修改的实体不会被现有 worker 误消费；未支持 Product-native Task 的执行入口明确拒绝，而不是猜测 Project | 任何后台/工具路径开始处理 Product-native Task |

## 5. Alpha 明确不做

- 不把 Requirement、Milestone、Issue、Repository、Run、Task Dependency 改造成 Product-owned 领域对象。
- 不允许跨 Project Task Dependency；Alpha 仍限制同一执行 Project。
- 不允许 Product Membership 自动继承所有关联 Project 的权限。
- 不实现通用 shared-execution graph、通用跨租户 Evidence broker 或全局身份映射平台。
- 不对历史 WorkPackage / Task / Acceptance 做推断式 Owner 回填。
- 不为“理论上可能的未来调用方”改造未受影响的 API、MCP、worker 或表。
- 不以完成全仓普查作为 Alpha 设计冻结的前置条件。

## 6. 实现前仍需交付的最小证据包

1. **变更面清单**：只列 Alpha 会改变的表、FK/索引、REST 路由、应用服务、projection、worker 和测试；每项标明当前行为、目标行为与兼容策略。
2. **四边界授权测试**：Product WP 管理、Task Owner 管理、Project 执行、Product Acceptance；覆盖拒绝跨 Product、跨 Tenant、无 Project 访问和非人类验收。
3. **关键并发测试**：Acceptance 与 Revision advancement / Completed；WP membership 与 WP 更新；锁序文档只覆盖这些事务。
4. **迁移方案**：新数据路径、旧数据只读/原样保留、失败回滚策略；不要求 Alpha 自动回填历史。
5. **Product 文档身份方案**：稳定 Product/WP key、存储位置、并发锁与冲突检测。
6. **Evidence 最小契约**：source identity、source Project/tenant、授权检查、snapshot/hash、失效语义；不扩展成全平台统一框架。

以上证据包可由实现任务按实际触及范围逐项完成；不得把“推迟”误写成“已解决”。

## 7. 对现有条件的重新分级

- **Alpha 设计冻结阻断**：Owner 对本收敛范围的确认；变更面清单；Product/Project 授权边界；Product 文档身份方案；Evidence 最小契约；兼容迁移策略。
- **Alpha 实现阶段门禁**：受影响调用链核验、四边界授权测试、Acceptance exact-Revision 与 Task-first lock、WP 事务并发测试、迁移验证。
- **后续增强 / 暂缓**：全仓 425 Rust 文件穷尽 census、全量 MCP/后台调用矩阵、全平台 Evidence 统一、历史数据回填、全系统锁序证明、完整旧 API 删除计划。

## 8. 风险说明

收敛不等于降低数据安全要求。所有被 Alpha 改动触及的写入与读取仍须 tenant-safe、授权明确、历史可追溯。任何未知调用方都不能被假定安全；区别在于先证明受影响范围闭环，而不是无边界扫描整个仓库。

本结论以现有 V0.13 候选和 ai-pm 历史基线 `277ff0b1922eb575d683e40dbe50e9477ebc1f26` 为输入；它不是对当前实现 HEAD 的重新核验。实现激活前必须重查当前 HEAD 和受影响调用面。

## 9. 授权边界

本报告只作 Alpha 范围分析。没有修改 `Idevance/ai-pm` 源码、SQL/DDL、migration、API、测试或运行数据；没有创建 PR、回填、合并、发布或部署。V0.13 仍是未获 Owner Acceptance 的设计候选；本报告不授予实现授权。


## 10. Owner clarification — historical business data is not retained for Alpha (2026-12-25)

The earlier recommendations in §§3–6 to preserve historical Project-owned business rows, retain legacy Acceptance cohorts, keep old records readable, and use additive compatibility-first migration are superseded for Alpha by the Owner clarification: **historical application business data need not be retained**. V0.15 may use fresh bootstrap or a controlled destructive reset/cutover. It must still define exact data-loss boundary, preconditions, operator confirmation, operational recovery, deployment sequencing and post-cutover validation; already-applied migration history and governance evidence must not be rewritten or erased. The semantic rules for newly created/current data remain mandatory. This clarification does not itself approve V0.15 or authorize implementation.
