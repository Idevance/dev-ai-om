# DEV-TASK-174 — 后续实现 Task 拆分提案（Backend / React Frontend）

- 日期：2026-12-27
- 状态：**DRAFT — 拆分建议；不创建、不激活任何实现 Task；待 DEV-TASK-174 设计验收后由 Owner 决定登记与授权（DEV-PLAN-009：设计验收 ≠ 实现授权）**
- 前置依赖（验收门）：本目录全部设计候选获 Owner 接受；冲突矩阵处置方案（含既有文档新版本落位）经控制会话整合。
- Task 编号：建议号 DEV-TASK-175（Backend）/ DEV-TASK-176（React Frontend）仅为占位建议；**正式编号以登记册开工时实况顺延为准**，避免与其他并行会话冲突。

## 0. 依赖与排序总览

```text
DEV-TASK-174 设计候选 ──Owner 验收──┐
                                    ├─→ [175 Backend 实现]（ai-pm）──→ [协议 §9 随合并落中央文件（控制会话）]
DEV-TASK-165 架构候选修订闭环 ──────┤                                        │
DEV-TASK-167 PR #7 验收合并 ────────┴─→ [176 React Frontend 实现]（frontend）←┘（消费被接受 API 契约）
并行项：PR #82 处置裁决（Owner）；alpha 数据处置知情点（Owner）
```

- **先后依赖**：176 的 API 消费以被接受的 [HTTP-API-CONTRACT-CANDIDATE.md](HTTP-API-CONTRACT-CANDIDATE.md) 为准；175 先行或与 176 的契约无关部分（shell 内交互框架/无 API 部分）并行，集成联调依赖 175 合并。
- **DEV-TASK-165 处置**：其架构候选当前 NEEDS REVISION（0/6/9/5）+ OD-01…04 已决未闭环；176 不得在架构候选被接受前开始技术选型落地；176 的 UI 交互实现不受阻塞，但技术栈结论（状态归属/数据层）必须引用 165 被接受版本。**建议 165 修订闭环作为 176 的开工前置**。
- **DEV-TASK-167 / PR #7 处置**：PR #7（Draft @ `68ee9f13`，CI 绿）是 shell 基础；**176 的前置 = PR #7 获 Owner 验收合并**（或 Owner 明确指示基于 PR #7 分支续作）；不得把 Draft PR 内容当作 main 能力。

## 1. DEV-TASK-175（建议）— Goal-chat V0.4 后端实现

| 项 | 内容 |
|---|---|
| 仓库 | `Idevance/ai-pm`（遵循其自身已批准分支/PR 工作流；非 dev-ai-om 主线规则） |
| 基线（派发时核验） | `master@05cbe10f7d5f5ba563361345653bb682d8cdc5db`（PR #87 已合并；CI run `52017888341` 8/8 绿为最后已知绿基线——不验证新设计） |
| Goal | 实现被接受的物理模型候选 + Migration + HTTP 契约候选；V0.4 全部 I-01…I-28 数据库/事务级保证 |
| 权威输入 | 本目录：物理模型候选（表/约束/触发器/废除事务/锁序）、HTTP 契约候选（路由/DTO/错误码/幂等/授权矩阵）、修订候选 §A–§D（行为契约）、追溯矩阵（BT/CT 断言）、冲突矩阵（退役清单） |
| 文件/模块边界 | `migrations/0084*`（新迁移）；`crates/pm-application/src/goal_chat/*`（归属/可见性/subject/指针/废除/引用重写；execution/orchestration/member 锚重锚定）；`apps/pm-api/src/pm_goal_chat.rs`（路由/DTO）；worker `apps/ai-pm-worker/src/main.rs` 不变或仅锚适配；**不触碰**非 goal-chat 域、`pm-domain`/`pm-infrastructure`、前端仓库 |
| 拆片建议 | T-B1 迁移重建 + schema/触发器/索引（含静止守卫与重建映射测试）；T-B2 Discussion 读面 + 消息追加 + 显式引用；T-B3 Subject/指针/废除/命名路由 + 守卫；T-B4 worker 源锚重锚定 + write_epoch 双层栅栏；T-B5 既有 ~88 测试重锚定 + 新 BT/CT 套件（按追溯矩阵逐断言落名） |
| 测试基线 | 既有命令：`cargo nextest run`（tiered CI：affected closure + PA-08 四分片 + doctests；本地需 DATABASE_URL 可达 Postgres）；已知本地环境事实（多套 dev 库，开工时探针确认在位容器） |
| 验收标准 | ① 追溯矩阵 BT/CT 断言全覆盖且绿；② DEV-TASK-168 既有 member_team/execution/domain_context 测试零回归绿（兼容边界 §3 逐项核对）；③ CI tiered + PA-08 全绿；④ `goal_chat` schema 无 Root/fork/current_subject 残留（BT-DB 系列）；⑤ 迁移在种子化旧数据 fixtures 上确定性重建验证（含静止守卫中止路径）；⑥ 无实现仓库外写入 |
| 风险/回滚 | 迁移风险=最大项：单事务 + 前置守卫 + TEST 环境先行；fork 路由退役需与 176/ai-pm-frontend 消费方协调节奏；write_epoch 引入需证明不与既有 claim fencing 死锁（锁序声明物理模型 PM-11/PM-12） |
| 禁止 | 不改中央协议文件（§9 由控制会话随合并落）；不部署/不触生产库；不碰 PR #82 分支；不代 Owner 处置 PR #82 |
| 交付报告 | DEV-PLAN-009 §7 结构（精确分支/commit/PR、验收矩阵映射、测试命令与结果、迁移演练证据） |

**Owner 决策点（登记时需裁决）**：
1. **PR #82 处置**：GitHub 上 OPEN 的 stacked 分支 `feat/goal-chat-alpha-subject-adjustments`（head `8c22f543`，base `feat/goal-chat-alpha-s1-foundation`）经审计确认其头提交**已通过合并 `4dd73646` 完全进入 master**（内容=测试 A-F 补测 + CI 触发配置，零产品代码差异；`git merge-base 05cbe10f 8c22f543` = `8c22f543` 本身）——PR OPEN 状态为陈旧登记。建议=关闭并留档（contained-in-master），须 Owner 裁决；175 不涉该分支。
2. **alpha 数据处置知情点**：物理模型候选 §4 映射保留方案 vs 清空重建备选 B（Owner 指定其一，随迁移设计定案）。
3. T-B 拆片为一次派发还是逐片派发（DEV-PLAN-009 并行/串行规则）。

## 2. DEV-TASK-176（建议）— Goal-chat React 前端实现

| 项 | 内容 |
|---|---|
| 仓库 | `Idevance/frontend`（React 唯一方向，OQ-04；不修改 ai-pm-frontend Vue 仓库——其退役/处置另行立项） |
| 基线（派发时核验） | `main@1943af3de255cc8d052484d6cfa2ec4a38880a7e`（README-only）+ DEV-TASK-167 PR #7 状态；**开工前置：PR #7 已验收合并或 Owner 明确续作指示** |
| Goal | 按 [UI-INTERACTION-SPEC-V2.0-CANDIDATE.md](UI-INTERACTION-SPEC-V2.0-CANDIDATE.md) 实现 Goal-chat 工作区（双 Discussion 导航 + 固定三区 Context Panel + Subject 详情抽屉 + 分支指针/废除/命名/引用/执行轮询交互） |
| 权威输入 | UI V2.0 候选；HTTP 契约候选（被接受版）；DEV-TASK-165 被接受架构（状态归属/API client/错误边界）；OD-01…04（REST-first 条件轮询 2500ms、Bearer 会话延续、shell 基线、审计缺口边界）；追溯矩阵 FT 断言（AC-UI-201…220） |
| 文件/模块边界 | `src/pages/GoalChatPage.tsx` 及 `src/features/goal-chat/*`（新建）；API client 层（按 165 架构）；shell 侵入最小化（复用 AppShell/router/navigation，不改四区结构）；**不发明** SSE/流式端点；不连后端未提供的能力（缺能力如实标注） |
| 拆片建议 | T-F1 Discussion 导航 + 消息时间线 + 追加（幂等/重放/冲突呈现）；T-F2 Subject 树 + 详情抽屉（Overview/Domain Context/Outputs）；T-F3 指针双控件 + 恢复 + 废除流程（六项确认 + 409 呈现）；T-F4 命名确认 + 引用呈现/创建；T-F5 执行轮询与等待语义（OD-01=A）+ i18n + FT 套件 |
| 测试基线 | `npm test`（Vitest 5.1.2 + RTL，jsdom）；`npm run lint`（Biome）/`typecheck`（tsc -b）/`build`；CI `Frontend CI` 单 job verify；既有 32 用例零回归 |
| 验收标准 | ① AC-UI-201…220 FT 断言全覆盖绿；② 工程四门（lint/typecheck/test/build）绿；③ URL 方案满足 TB-015（discussion/subject 可寻址、刷新重建）；④ 对后端契约的消费与被接受版一致（集成联调随 175 合并进行，冲突以被接受契约为准返工）；⑤ 无对未合并分支能力的依赖声明残留 |
| 风险/回滚 | PR #7 未合并为最大排期风险；165 架构修订未闭环则技术栈悬置（交互层不悬置）； abolished 历史只读与灰显细节需与 NIT-4 断言对齐 |
| 禁止 | 不改 ai-pm 后端/迁移；不自建授权逻辑（后端权威）；不引入 V0.4 之外交互（无移除引用、无自动恢复/改选）；不把 Draft/候选描述为已接受 |
| 交付报告 | 同 DEV-PLAN-009 §7；附截图/录屏关键状态（首次讨论、切换、分支选择、废除确认、命名确认） |

**Owner 决策点（登记时需裁决）**：176 与 175 的串/并行排期（推荐：175 先行 ≥T-B2 合并后 176 集成联调，交互开发可先行）；PR #7 验收时点。

## 3. 两条实现线的共同边界

- 均以**被接受的候选**为唯一实现依据；候选在验收前的任何修订由控制会话整合并记录版本。
- 均不修改 `Idevance/dev-ai-om` 的 docs/设计/、protocol/、任务/治理文件（整合由控制会话执行）。
- 均不做部署/生产操作；alpha 升级（含 0084 迁移执行）另立部署 Task 并单独授权（TB-012 管道）。
- 遗留 Vue（ai-pm-frontend）的 Goal-chat 面不新增投入；其退役时点属 OQ-04 后续治理决策（本任务不裁决）。
