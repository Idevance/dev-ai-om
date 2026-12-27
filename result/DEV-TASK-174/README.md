# DEV-TASK-174 Result Archive

- Task: [DEV-TASK-174](../../docs/开发/任务/DEV-TASK-174-HCI-01-V0.4实现就绪设计-物理模型API与UI契约.md)
- Governance issue: [#66](https://github.com/Idevance/dev-ai-om/issues/66)
- Created: 2026-12-27
- Status: **Executor delivery complete → 项目控制会话评审提出 R1–R8 → 修订轮 1 已交付 → 项目控制会话复审 NEEDS REVISION（B1/B2/B3）→ 修订轮 2 已交付（2026-12-27）→ 状态 `REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`；待控制会话第二轮复审与 Owner 设计验收**
- Authority: Owner instruction 2026-12-27; scope restricted to read-only source audit and technical/documentation design（修订轮 1 授权边界同原任务：仅 `result/DEV-TASK-174/**`）.
- Source baseline at handoff preparation: dev-ai-om main `bb81434ad5b7c61b2844c1ce0031cb055464f837`; ai-pm master `05cbe10f7d5f5ba563361345653bb682d8cdc5db`; frontend main `1943af3de255cc8d052484d6cfa2ec4a38880a7e`; React PR #7 `68ee9f13d7ab2f05ce59e9adb5e60d446f71f140`; pc-platform main `5c623372496fa97e7eebe88aea4297ef202d4ab3`.
- Verification: handoff prompt checked against DEV-PLAN-009 active manual handoff template and the DEV-TASK-174 contract. Executor ran 2026-12-27 from dev-ai-om main `27e8b142` — **all pinned baselines re-verified zero drift**（见执行报告 §2）；no source repository modified.
- 修订轮 1 基线（2026-12-27）：dev-ai-om `origin/main=50a449d0`（自 `f44ef2b4` 前进 5 提交：DEV-TASK-175 登记 5 提交 + DEV-TASK-170 R1.1 记录；**result/DEV-TASK-174/** 内容零变化，无基线漂移）；ai-pm 代码证据基线 `05cbe10f`（另以本地 HEAD `a226774d` 全量复核 inactive 写入点，两版结论一致）。修订轮 1 最终提交 `faf20d4388a34e9b60237fcf3d7b7098b852e667`。
- **修订轮 2 基线（2026-12-27）**：主工作区 `C:\projects\idevance\dev-ai-om` 当时被另一会话占用（分支 `docs/dev-task-170-auth-session-remediation`，工作区干净），本轮使用独立 worktree（分支 `main`）操作；实际基线 `origin/main=2bdf78726055d0568fd07983f67e54baabd70cd4`（已确认修订轮 1 最终提交 `faf20d43` 为其祖先；`result/DEV-TASK-174/` 与修订轮 1 交付零漂移）。**本轮实际基线 SHA 记为 `2bdf78726055d0568fd07983f67e54baabd70cd4`。**
- 修订轮 2 提交链与最终 HEAD SHA 见 **[REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md)** §0/§3（交付末端 HEAD 以 `git log -1` 与该报告为准）。

## 修订轮 1（2026-12-27，R1–R8）

按项目控制会话直接评审的六项阻塞问题（R1 恰好一个 / R2 Root Subject 迁移 / R3 锁序 / R4 指针约束覆盖转换 / R5 引用可见性-排序-分页-UI 一致 / R6 inactive 证据化）与两项一般修订（R7 SQL/API 细节 / R8 旧文档全文审计）完成修订；逐项处理结果、证据与遗留风险见 **[REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md)**。全部关联交付物已同步修订（物理模型 PM-13/PM-14/PM-10-B/§4 重写；HTTP 契约统一时间线+命名信任修正；UI 规范 §5/AC-UI-206；修订候选 §A/§B；冲突矩阵 U 矩阵分类化+§5 审计附录；追溯矩阵 §6；任务拆分编号修正 176/177）。本轮不创建/激活任何 Task，不改中央协议、V0.4/ODR/历史候选，不进实现仓库。

## 修订轮 2（2026-12-27，B1–B3）

按项目控制会话直接复审结论 **NEEDS REVISION**（仅三个阻塞：B1 Root Subject 迁移列创建/使用顺序错误；B2 旧 inactive 分诊在旧 `CHECK (status IN ('active','inactive'))` 下不可执行；B3 统一时间线缺少数据库级跨类型序号唯一性）完成修复；**不重新设计系统、不修改 HCI-01 V0.4 已接受语义、不重新打开修订轮 1 已通过项（R1/R3/R4/R7/R8、U-1…U-6 分类原则）**。逐项处理、SQL 摘要、测试设计（全部标注为「已定义、尚未执行」，本轮未连接数据库/未执行迁移）与跨文档一致性核对见 **[REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md)**；完整可执行 SQL 见 **[MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md)**。

- **B1**：正式迁移重排为单一事务 S0–S12（先建列/改名→回填→约束→触发器；先拆旧引用再删 root）；阶段 A 迁移 `0084_goal_chat_inactive_triage_prep.sql` 与阶段 C 正式迁移 `0085_goal_chat_v04_discussion_model.sql`（原任务书所称正式 Migration 0084，因阶段 A 须独立先提交且 sqlx 版本号纯数字而顺延）分离。
- **B2**：阶段 A（0084，additive 分诊台账表/视图/受控函数，不改旧表旧 CHECK）→ 阶段 B（Owner 逐行分诊 `record_subject_legacy_triage`，记录 subject/原状态/outcome/decided_by/decided_at/rationale/批次）→ 阶段 C（0085 G-2 只拒未分诊/快照过期行；`abolished_at=decided_at` 不伪造；`legacy_inactive` 独立只读保留态，SD archived）→ 阶段 D（后核验 SQL）。
- **B3**：新增 `goal_chat.discussion_timeline_entry` 统一登记表（PM-15），`UNIQUE (tenant_id, discussion_kind, discussion_id, sequence)` 数据库级跨类型唯一；Message/ContextReference 通过延迟复合 FK + UNIQUE + CHECK 与登记行 1:1 恰好一个；`next_sequence` 在 Discussion 行锁下递增、回滚不留空洞；`context_reference.target_sequence` 统一更名 `sequence`；HTTP timeline 游标编码/解码、kind 过滤与 `invalid_cursor`、UI §5/AC-UI-221/222、IVP 增量提案同步。
- 同步修正的既有缺陷：PM-3 `chk_subject_legacy_inactive_shape` 逻辑错误（已废止并改为 `(status='abolished') = (abolished_at IS NOT NULL)` + 状态 CHECK）、PM-13 `fk_goal_chat_goal_discussion` FK 列数错误、PM-3 补 `subject.client_request_id` 幂等列。

## Artifacts

| Artifact | Purpose | Provenance / status |
|---|---|---|
| [DISPATCH-PROMPT.md](DISPATCH-PROMPT.md) | Complete manual execution handoff for an Owner-selected external executor | Project Control Session authored 2026-12-27; dispatched to executor session 2026-12-27 |
| [EXECUTION-REPORT-2026-12-27.md](EXECUTION-REPORT-2026-12-27.md) | Full executor execution report（基线核验/认知加载/共享能力/审计发现/交付清单/未决项；§11 为修订轮 1 附记） | Executor 2026-12-27；修订轮 1 同日增补 |
| [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md) | 修订轮 1 报告（R1–R8 逐项处理结果、证据、修改文件、遗留风险、未决事项；历史记录保持不重写） | Executor 2026-12-27 |
| [REVISION-ROUND-2-REPORT.md](REVISION-ROUND-2-REPORT.md) | **修订轮 2 报告（B1/B2/B3 逐项修复、关键 SQL、迁移阶段与事务边界、并发完整性论证、BT-MIG/BT-TL 测试设计及执行分级、跨文档一致性、权限边界；状态 `REVISION_DELIVERED — PENDING PROJECT CONTROL REVIEW`）** | Executor 2026-12-27；本轮新增 |
| [MIGRATION-0084-0085-EXECUTABLE-SQL.md](MIGRATION-0084-0085-EXECUTABLE-SQL.md) | **完整可执行迁移 SQL：阶段 A（0084 准备 DDL）/阶段 B（Owner 分诊 runbook）/阶段 C（0085 S0–S12 单事务 DDL+DML）/阶段 D（后核验 SQL）+ 顺序依赖核对表** | Executor 2026-12-27；本轮新增（未在数据库执行） |
| [SOURCE-AUDIT-BASELINES-2026-12-27.md](SOURCE-AUDIT-BASELINES-2026-12-27.md) | ai-pm/frontend/PR/CI 源码与验证基线审计（零漂移矩阵、27 路由面、能力分级、PR#82 内容包含证明、T4-b 残余登记） | Executor 2026-12-27；只读审计（未因修订轮变更；inactive 代码证据增补见物理模型 §4.1 与修订轮报告） |
| [V04-CONFLICT-MATRIX.md](V04-CONFLICT-MATRIX.md) | V0.4 × 既有权威文档冲突矩阵（13 冲突处置 + 9 兼容 + 未决 U-1…U-6 分类化；§5 七类旧概念 699 文件全文审计附录；§6 修订轮 2 附记 B1/B2/B3 + U-5 分诊更新） | Executor 2026-12-27；修订轮 1/2 更新 |
| [V04-REVISION-CANDIDATES.md](V04-REVISION-CANDIDATES.md) | 消息可见性/执行模型/执行持久化/Output/交付要求/集成验收/设计基线 修订候选（§A–§H；§A/§B 为 R5/B3 统一序列语义、`legacy_inactive` 仅迁移存量只读） | Executor 2026-12-27；修订轮 1/2 更新 |
| [UI-INTERACTION-SPEC-V2.0-CANDIDATE.md](UI-INTERACTION-SPEC-V2.0-CANDIDATE.md) | React UI 交互规范 V2.0 候选（对齐 V0.4；AC-UI-201…222；§5 统一时间线分页/过滤/刷新/并发新增语义、§13 legacy_inactive、AC-UI-221/222） | Executor 2026-12-27；修订轮 1/2 更新 |
| [BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md](BACKEND-PHYSICAL-MODEL-AND-MIGRATION-CANDIDATE.md) | 物理数据模型 + Migration 策略候选（PM-1…PM-15：PM-15 统一时间线登记表、恰一互指 FK、废除侧触发器、全局锁序、root 迁 legacy archive、inactive 分诊台账映射、阶段 A/C 迁移摘要） | Executor 2026-12-27；修订轮 1/2 重大更新 |
| [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) | HTTP API 契约候选（统一 timeline 读面 + 游标编码/解码/kind 过滤/`invalid_cursor`、ReferenceView `sequence`、DTO/错误码/授权/幂等/终态矩阵/命名信任修正） | Executor 2026-12-27；修订轮 1/2 更新 |
| [IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md](IVP-AI-PM-HTTP-001-DELTA-PROPOSAL.md) | `IVP-AI-PM-HTTP-001` §9 精确增量提案（PROPOSAL/Draft；统一时间线 DB 级跨类型唯一、游标语义、`invalid_cursor`、`ReferenceView.sequence`、`legacy_inactive` 只读；含 §8 勘误建议） | Executor 2026-12-27；修订轮 1/2 更新；中央文件由控制会话整合 |
| [TRACEABILITY-MATRIX-OQ-I-AC.md](TRACEABILITY-MATRIX-OQ-I-AC.md) | OQ-01…11 / I-01…28 / AC-01…32 全覆盖追溯矩阵（含 BT/CT/FT 断言落点 + §6 修订轮 1 断言 + §7 修订轮 2 BT-MIG/BT-TL/CT-TL/FT 断言登记；全部已定义未执行） | Executor 2026-12-27；修订轮 1/2 更新 |
| [FOLLOWUP-TASK-DECOMPOSITION.md](FOLLOWUP-TASK-DECOMPOSITION.md) | Backend / React Frontend 后续实现 Task 拆分提案（建议号 176/177 仅为候选不激活；两阶段迁移 0084+0085、Owner 分诊 runbook、BT-MIG/BT-TL 套件、统一时间线 UI 断言、Owner 决策点） | Executor 2026-12-27；修订轮 1/2 更新；未创建/激活任何 Task |

Executor commits（原轮，rebase 到主线 `907b124a` 后最终链）：`e2ffe9a1`（冲突矩阵）→ `2d8bd4bb`（UI V2.0）→ `96420349`（修订候选）→ `18c2e2e8`（物理模型）→ `4e1214cc`（追溯矩阵）→ `b167fa12`（HTTP 契约）→ `e980f9f6`（IVP 增量）→ `eed98b5d`（契约修正+任务拆分）→ `f93c390c`（审计报告）→ `b91e34e6`（README+执行报告）。执行中曾因他会话推进主线 rebase 一次（原链 85961aa4…2b72be06，零冲突）。修订轮 1 提交链见 [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md) §9（基线 `50a449d0`）。
