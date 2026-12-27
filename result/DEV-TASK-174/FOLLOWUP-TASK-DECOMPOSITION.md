# DEV-TASK-174 — 后续实现 Task 拆分提案（Backend / React Frontend）

- 日期：2026-12-27（修订轮 1：同日更新——**编号冲突修正**、R1–R8 修订带来的验收增项、依赖面复核；修订记录见 [REVISION-ROUND-1-REPORT.md](REVISION-ROUND-1-REPORT.md)）
- 状态：**DRAFT — 拆分建议；不创建、不激活任何实现 Task；待 DEV-TASK-174 设计验收后由 Owner 决定登记与授权（DEV-PLAN-009：设计验收 ≠ 实现授权）**
- 前置依赖（验收门）：本目录全部设计候选获 Owner 接受；冲突矩阵处置方案（含既有文档新版本落位）经控制会话整合。
- **Task 编号（修订轮 1 修正）**：原建议号 **DEV-TASK-175 已被占用**——origin/main `50a449d0` 已登记 [DEV-TASK-175 — React 前端统一 Button / IconButton 公共组件实施]（Owner 2026-12-27「go」，Issue #67，frontend 分支已建）；DEV-TASK-176 未被占用。因此本轮建议号调整为：**DEV-TASK-176（Backend）/ DEV-TASK-177（React Frontend）**；正式编号仍以登记册开工时实况顺延为准。原 175（Backend）/176（React）建议号废止，避免与已授权任务撞号。

## 0. 依赖与排序总览

```text
DEV-TASK-174 设计候选 ──Owner 验收──┐
                                    ├─→ [176 Backend 实现]（ai-pm）──→ [协议 §9 随合并落中央文件（控制会话）]
DEV-TASK-165 架构候选修订闭环 ──────┤                                        │
DEV-TASK-167 PR #7 验收合并 ────────┴─→ [177 React Frontend 实现]（frontend）←┘（消费被接受 API 契约）
并行项：PR #82 处置裁决（Owner）；alpha 数据处置知情点（Owner）；
        DEV-TASK-175（Button 公共组件，已授权在途）= frontend 基础设施，与 177 正交（可被 177 复用，非阻塞前置）
```

- **先后依赖**：177 的 API 消费以被接受的 [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) 为准；176 先行或与 177 的契约无关部分（shell 内交互框架/无 API 部分）并行，集成联调依赖 176 合并。
- **DEV-TASK-175（Button 组件，修订轮 1 新登记事实）**：Owner 已授权在途（frontend 分支自 `feat/dev-task-170-auth@7419a4ac` 切出）；属 shell 级公共组件基础设施，与本拆分的 Goal-chat 交互线正交；177 可复用其产物（若已合并），但**不构成 177 的前置**——两侧合并顺序由 Owner 排期裁决。
- **DEV-TASK-165 处置**：其架构候选当前 NEEDS REVISION（0/6/9/5）+ OD-01…04 已决未闭环；177 不得在架构候选被接受前开始技术选型落地；177 的 UI 交互实现不受阻塞，但技术栈结论（状态归属/数据层）必须引用 165 被接受版本。**建议 165 修订闭环作为 177 的开工前置**。
- **DEV-TASK-167 / PR #7 处置**：PR #7（Draft @ `68ee9f13`，CI 绿）是 shell 基础；**177 的前置 = PR #7 获 Owner 验收合并**（或 Owner 明确指示基于 PR #7 分支续作）；不得把 Draft PR 内容当作 main 能力。

## 1. DEV-TASK-176（建议号，修订轮 1 改）— Goal-chat V0.4 后端实现

| 项 | 内容 |
|---|---|
| 仓库 | `Idevance/ai-pm`（遵循其自身已批准分支/PR 工作流；非 dev-ai-om 主线规则） |
| 基线（派发时核验） | `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`（PR #87 已合并；CI run `52017888341` 8/8 绿为最后已知绿基线——不验证新设计） |
| Goal | 实现被接受的物理模型候选（修订轮 1）+ Migration 0084 + HTTP 契约候选（修订轮 1）；V0.4 全部 I-01…I-28 数据库/事务级保证 |
| 权威输入 | 本目录：物理模型候选（表/约束/**PM-13 恰一互指 FK**/**PM-14 全局锁序与交错矩阵**/**PM-10-B 废除侧触发器**/废除事务/迁移 §4 全节）、HTTP 契约候选（统一时间线/DTO/错误码/幂等/授权矩阵/终态矩阵）、修订候选 §A–§D（行为契约）、追溯矩阵（BT/CT 断言 + §6 修订轮新增断言）、冲突矩阵（退役清单 + U 矩阵分类） |
| 文件/模块边界 | `migrations/0084*`（新迁移，含 fail-closed 守卫与 legacy archive 三表）；`crates/pm-application/src/goal_chat/*`（归属/可见性/subject/指针/废除/引用重写；execution/orchestration/member 锚重锚定）；`apps/pm-api/src/pm_goal_chat.rs`（路由/DTO）；worker `apps/ai-pm-worker/src/main.rs` 不变或仅锚适配；**不触碰**非 goal-chat 域、`pm-domain`/`pm-infrastructure`、前端仓库 |
| 拆片建议 | T-B1 迁移重建 + schema/触发器/索引（含 G-1/G-2 fail-closed 守卫、root 迁 legacy 三表、确定性重编号与 BT-MIG-01…06 fixtures 套件）；T-B2 Discussion 读面（统一时间线）+ 消息追加 + 显式引用；T-B3 Subject/指针/废除/命名路由 + 守卫（含 PM-10/PM-10-B 双触发器与废除事务 PM-11 锁序）；T-B4 worker 源锚重锚定 + write_epoch 双层栅栏；T-B5 既有 ~88 测试重锚定 + 新 BT/CT 套件（按追溯矩阵逐断言落名，**含 BT-CONC-01…10 真实并发交错套件与 BT-GC-02/03/BT-SJ-03 恰一断言**） |
| 测试基线 | 既有命令：`cargo nextest run`（tiered CI：affected closure + PA-08 四分片 + doctests；本地需 DATABASE_URL 可达 Postgres）；已知本地环境事实（多套 dev 库，开工时探针确认在位容器）；BT-CONC 套件要求真实并发连接（非模拟） |
| 验收标准 | ① 追溯矩阵 BT/CT 断言全覆盖且绿（含 §6 修订轮新增断言登记全表）；② DEV-TASK-168 既有 member_team/execution/domain_context 测试零回归绿（兼容边界 §3 逐项核对）；③ CI tiered + PA-08 全绿；④ `goal_chat` schema 无 Root/fork/current_subject 残留（BT-DB 系列）+ PM-13 双向 NOT NULL/互指 FK 在位；⑤ 迁移在种子化旧数据 fixtures 上确定性重建验证（含 inactive→G-2 中止、非终态→G-1 中止两条 fail-closed 路径与 root 归档完整性）；⑥ 死锁零发生（BT-CONC 证明义务）；⑦ 无实现仓库外写入 |
| 风险/回滚 | 迁移风险=最大项：单事务 + 双守卫 + legacy archive + TEST 环境先行；fork 路由退役需与 177/ai-pm-frontend 消费方协调节奏；write_epoch + PM-14 锁序需按交错矩阵证明无死锁（首锁串行化论证在案） |
| 禁止 | 不改中央协议文件（§9 由控制会话随合并落）；不部署/不触生产库；不碰 PR #82 分支；不代 Owner 处置 PR #82；迁移分诊（inactive）不得自行执行——触发即上报 Owner |
| 交付报告 | DEV-PLAN-009 §7 结构（精确分支/commit/PR、验收矩阵映射、测试命令与结果、迁移演练证据） |

**Owner 决策点（登记时需裁决）**：
1. **PR #82 处置**：GitHub 上 OPEN 的 stacked 分支 `feat/goal-chat-alpha-subject-adjustments`（head `8c22f543`，base `feat/goal-chat-alpha-s1-foundation`）经审计确认其头提交**已通过合并 `4dd73646` 完全进入 master**（内容=测试 A-F 补测 + CI 触发配置，零产品代码差异；`git merge-base 05cbe10f 8c22f543` = `8c22f543` 本身）——PR OPEN 状态为陈旧登记。建议=关闭并留档（contained-in-master），须 Owner 裁决；176 不涉该分支。
2. **alpha 数据处置知情点**：物理模型候选 §4 映射保留方案 vs 清空重建备选 B（Owner 指定其一，随迁移设计定案）；若迁移 G-2 触发（库中存在 inactive 行），分诊改判（abolished/legacy_inactive）须 Owner 显式授权（§4.5.3）。
3. T-B 拆片为一次派发还是逐片派发（DEV-PLAN-009 并行/串行规则）。

## 2. DEV-TASK-177（建议号，修订轮 1 改）— Goal-chat React 前端实现

| 项 | 内容 |
|---|---|
| 仓库 | `Idevance/frontend`（React 唯一方向，OQ-04；不修改 ai-pm-frontend Vue 仓库——其退役/处置另行立项） |
| 基线（派发时核验） | `main@1943af3de255cc8d052484d6cfa2ec4a38880a7e`（README-only）+ DEV-TASK-167 PR #7 状态；**开工前置：PR #7 已验收合并或 Owner 明确续作指示** |
| Goal | 按 [UI-INTERACTION-SPEC-V2.0-CANDIDATE.md](UI-INTERACTION-SPEC-V2.0-CANDIDATE.md)（修订轮 1）实现 Goal-chat 工作区（双 Discussion 导航 + 固定三区 Context Panel + Subject 详情抽屉 + **统一时间线**/引用呈现/分支指针/废除/命名/执行轮询交互） |
| 权威输入 | UI V2.0 候选（修订轮 1：§5 统一时间线、AC-UI-206 修订）；HTTP 契约候选（被接受版：timeline 读面、`client_request_id` 幂等、命名无客户端确认标记）；DEV-TASK-165 被接受架构（状态归属/API client/错误边界）；OD-01…04（REST-first 条件轮询 2500ms、Bearer 会话延续、shell 基线、审计缺口边界）；追溯矩阵 FT 断言（AC-UI-201…220 修订版 + §6 新增 FT 行） |
| 文件/模块边界 | `src/pages/GoalChatPage.tsx` 及 `src/features/goal-chat/*`（新建）；API client 层（按 165 架构）；shell 侵入最小化（复用 AppShell/router/navigation，不改四区结构；可复用 DEV-TASK-175 Button 公共组件产物，若已合并）；**不发明** SSE/流式端点；不连后端未提供的能力（缺能力如实标注） |
| 拆片建议 | T-F1 Discussion 导航 + 统一时间线（消息+引用混合序列、幂等/重放/冲突呈现）；T-F2 Subject 树 + 详情抽屉（Overview/Domain Context/Outputs）；T-F3 指针双控件 + 恢复 + 废除流程（六项确认 + 409 呈现）；T-F4 命名确认 + 引用呈现/创建（无移除入口，U-6）；T-F5 执行轮询与等待语义（OD-01=A）+ i18n + FT 套件 |
| 测试基线 | `npm test`（Vitest 5.1.2 + RTL，jsdom）；`npm run lint`（Biome）/`typecheck`（tsc -b）/`build`；CI `Frontend CI` 单 job verify；既有 32 用例零回归 |
| 验收标准 | ① AC-UI-201…220 FT 断言全覆盖绿（含 AC-UI-206 修订版：无移除暗示 + 来源状态徽标）；② 工程四门（lint/typecheck/test/build）绿；③ URL 方案满足 TB-015（discussion/subject 可寻址、刷新重建）；④ 对后端契约的消费与被接受版一致（集成联调随 176 合并进行，冲突以被接受契约为准返工）；⑤ 无对未合并分支能力的依赖声明残留 |
| 风险/回滚 | PR #7 未合并为最大排期风险；165 架构修订未闭环则技术栈悬置（交互层不悬置）；abolished 历史只读与灰显细节需与 NIT-4 断言对齐；与 DEV-TASK-175（Button）合并顺序的协调（正交，非阻塞） |
| 禁止 | 不改 ai-pm 后端/迁移；不自建授权逻辑（后端权威）；不引入 V0.4 之外交互（无移除引用、无自动恢复/改选）；不把 Draft/候选描述为已接受 |
| 交付报告 | 同 DEV-PLAN-009 §7；附截图/录屏关键状态（首次讨论、切换、统一时间线引用呈现、分支选择、废除确认、命名确认） |

**Owner 决策点（登记时需裁决）**：177 与 176 的串/并行排期（推荐：176 先行 ≥T-B2 合并后 177 集成联调，交互开发可先行）；PR #7 验收时点；177 与 DEV-TASK-175（Button）的合并顺序。

## 3. 两条实现线的共同边界

- 均以**被接受的候选**为唯一实现依据；候选在验收前的任何修订由控制会话整合并记录版本。
- 均不修改 `Idevance/dev-ai-om` 的 docs/设计/、protocol/、任务/治理文件（整合由控制会话执行）。
- 均不做部署/生产操作；alpha 升级（含 0084 迁移执行）另立部署 Task 并单独授权（TB-012 管道）。
- **文档修订欠账（修订轮 1 R8 新增，独立于两条实现线）**：冲突矩阵 §5.2 登记的旧概念含留文档（决策登记册 V0.3、人机交互架构 V0.3、React 原生交互 V0.2、React 核心线框 V0.2、Figma 交付族、外部集成边界契约、软件团队定义、设计整合基线、总架构协调修订、接收契约等）需在 Owner 设计验收后由控制会话整合落位/另立文档修订任务；DEV-TASK-166（In Progress）需由其责任会话按被接受的 UI 候选重对齐。两条实现线不得以这些文档为依据（一律以被接受的本目录候选为准）。
- 遗留 Vue（ai-pm-frontend）的 Goal-chat 面不新增投入；其退役时点属 OQ-04 后续治理决策（本任务不裁决）。
