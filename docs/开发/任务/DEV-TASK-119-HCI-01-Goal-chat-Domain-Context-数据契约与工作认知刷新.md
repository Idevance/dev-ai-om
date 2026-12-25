# DEV-TASK-119 — HCI-01 Goal-chat Domain Context 数据契约与工作认知刷新

- Task ID: `DEV-TASK-119`
- Type: **BACKEND DESIGN + BACKEND IMPLEMENTATION + TEST（ai-pm）**
- Status: **Active — Owner 已下达任务契约（2026-12-22）；按 §4 交付，PR 合并与验收为 Owner 门禁**
- Authorization: Owner 于 2026-12-22 将《HCI-01 — Domain Context 数据契约与工作认知刷新》任务契约直接下达给 HCI-01 开发牵头会话（全文要点登记于 §1/§4，以 Owner 原文为权威任务内容）。契约自带交付物清单（数据模型变更说明、API 契约、实现代码、迁移、自动化测试、CI 结果、PR 地址、未实现能力与风险）。
- Implementation repo: `Idevance/ai-pm`（分支 `feat/goal-chat-domain-context`，基于 S1 栈分支 `feat/goal-chat-alpha-s1-foundation@37fbe0f0`，PR base 为该栈分支）
- Related tasks: [DEV-TASK-118](DEV-TASK-118-HCI-01-Goal-chat-Domain-Object可视化技术预研与实现.md)（前端可视化；其 §10 后端契约缺口由本任务闭合——引用/详情/刷新比较契约与激活持久化一并设计）；[DEV-TASK-116](DEV-TASK-116-HCI-01-Goal-chat-1.0-Alpha-前端实现.md)（前端 S6 候选实现，`WorkspaceView.cognition` 形状保持兼容）
- Governance repository: `Idevance/dev-ai-om`
- Last Updated: 2026-12-22

## 1. Objective（Owner 契约原文要点）

补齐 Goal-chat Workspace 的 Domain Context 后端能力。**必须严格区分两种数据体系**：

1. **Subject 工作认知（`cognition_digest`）**：LLM 根据当前 Subject 的讨论维护的非权威认知。
2. **正式领域对象（Domain Objects）**：来自 KB、PC、ProjC 等正式权威来源的数据。

两者不能混为一谈，也不能通过 LLM 推断建立正式领域对象。**Domain Context 是两种不同数据体系的并列展示，不是把 LLM 工作认知转换成正式领域对象的流程。**

需要覆盖的后端能力（Owner 契约 §七）：

1. Workspace 正式领域对象列表读取；
2. 正式领域对象详情读取；
3. 当前 Subject 工作认知完整内容读取；
4. 当前 Subject 工作认知刷新（用户主动触发）；
5. 刷新差异和受影响项返回。

## 2. 上下文基线（认知加载披露）

制定本契约与配套设计时实际查阅（精确来源）：

| 来源 | 版本/状态 | 用途 |
|---|---|---|
| Owner《HCI-01 — Domain Context 数据契约与工作认知刷新》任务契约 | 2026-12-22 下达 | **权威任务内容**：现状约束、两种数据契约、刷新流程、数据安全约束、Subject 隔离、API 要求、14 条验收测试、交付与完成标准 |
| [HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](../../设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md) | OWNER-CONFIRMED（2026-12-22） | §7.2 Domain Context（工作认知 vs 正式领域对象权威边界、刷新五步、显式空态）、§13 后端依赖边界（正式领域对象引用/详情/刷新比较数据契约尚缺） |
| [HCI-01 Goal-chat Domain Object 可视化技术设计与 View Model 契约 V0.1](../../设计/HCI-01-Goal-chat-Domain-Object-可视化技术设计与-View-Model-契约-V0.1.md) | PROPOSED（`be0b7481`+勘误 `f70df91f`） | §3 对象身份三元组/权威数据内容/激活记录；§10 后端契约缺口登记与建议表名；§10.3 与激活契约一并设计 |
| [HCI-01 Goal-chat 独立领域模型 V0.1](../../设计/HCI-01-Goal-chat-独立领域模型-V0.1.md) | PROPOSED | Subject/派生/可见历史边界语义 |
| [HCI-01 决策登记册 V0.3](../../设计/HCI-01-决策登记册-V0.3.md) §21 | User-confirmed | DDD-01 单一权威定义、DDD-07/DDD-08 刷新≠正式修改、§21.1 未设计事项（本任务闭合其中刷新并发/失败/权限/来源不可用部分） |
| [技术决策基线登记册](../../治理/技术-决策-基线-登记册.md) | 已批准 | TB-001/002（出站 HTTP 与服务间认证——alpha 不触发）、TB-006（协议优先）、TB-015（详情独立寻址，前端适用） |
| ai-pm 代码事实 | S1 分支 `feat/goal-chat-alpha-s1-foundation@37fbe0f0` 实读（subject-adjustments `8c22f543` 仅 CI 触发配置） | `get_workspace`（workspace.rs:508）、cognition_digest（migration 0077、finalize_completed execution.rs:413-427 唯一写入）、Subject/派生模型（0076）、`load_goal_chat` 授权模式、migration 序号至 0077 |
| congition 仓库事实 | `main@d1a5048` 实读（2026-12-22） | 仅 cognition-fs 进程内库；无 KB/PC/ProjC 服务端/API/对象模型 |
| protocol 注册表 | `protocol/catalog/README.md`（main@5cc57185 实读） | KB/PC/ProjC 行「待盘点；不预设线路契约」，读侧协议不存在 → **alpha 不实施任何跨仓库线路调用**（TB-006） |

认知领域披露：本任务的正式领域对象权威来源问题在 alpha 无 KB/PC/ProjC 真实后端（congition 未实现、ai-pm 旧 schema 已由 migration 0067 删除、无读侧协议）。处理策略见 §4 与配套设计文档；KB/ProjC 领域无其他直接约束对象。

## 3. 现状分类

- **已设计（权威）**：UI 规范 §7.2/§13（Owner 确认）；可视化契约 V0.1 §3/§10（对象身份、权威数据内容、激活记录、REST 面建议）；Owner 本任务契约全文。
- **已实现（代码事实）**：ai-pm S1–S5（PR #81，未合并）：Workspace 读取（outputs/cognition/goals）、cognition_digest 存储（0077）与 worker finalize 写入、Subject 派生与可见历史、fenced execution。
- **缺口（本任务闭合）**：①正式领域对象列表/详情读取（含权威来源与版本）；②工作认知刷新（比较/受影响项/围栏/失败语义）；③激活记录持久化与 API；④cognition_digest 信封版本化（并发不旧盖新）。

## 4. Scope 与交付

- **D1 数据契约设计（本仓库）**：[HCI-01 Goal-chat Domain Context 数据契约与工作认知刷新 V0.1](../../设计/HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md)（Draft）。含：领域对象身份/解析器注册表/availability 语义、激活记录持久化、认知摘要信封 v2、刷新流程与围栏/CAS 失败语义、REST 契约、TB-006 披露。
- **D2 后端实现（ai-pm）**：migration 0078；pm-application 领域对象解析器注册表（alpha：`delivery` 权威域真实解析 requirement/work_package；`kb`/`pc`/`projc` 显式 unavailable，reason=`authoritative_source_not_connected`，不伪造）；激活/认知读取/刷新服务；worker 刷新认领分支（独立 env，默认 off）；pm-api REST 端点。
- **D3 自动化测试**：Owner 14 条验收测试逐条映射（§6）。

### 4.1 技术边界（实施全程不可弱化，源自 Owner 契约 §五/§六）

1. 刷新只允许更新当前 Subject 的工作认知；禁止修改 KB/PC/ProjC 正式领域对象及其权威版本；禁止因刷新创建/删除正式对象或修改其他 Subject（含 Parent/兄弟 Child）的工作认知；禁止将工作认知提升为正式领域事实或改变正式对象激活状态。
2. 刷新失败时不得覆盖原有有效工作认知；刷新必须有清晰失败状态与可追踪记录。
3. 不得解析 cognition_digest 造出正式领域对象；不存在正式对象时不自动生成；不虚构对象版本、来源或激活状态。
4. 每个 Subject 独立维护 cognition_digest；Child 派生后独立；Subject 切换不改变已启动 Execution 绑定的 SourceSubjectId 与历史边界。
5. 所有接口验证 GoalChatId、SubjectId、当前用户访问权限、Subject 与 GoalChat 归属关系；不得只依赖前端传入的 SubjectId 作权限依据。
6. 不把 API 返回静态 mock 数据视为完成；不擅自修改 Figma 设计。

### 4.2 Owner 契约未裁定事项的默认处置（可否决）

- **alpha 正式领域对象真实来源**：混合来源策略（delivery 权威域真实解析 + KB/PC/ProjC 显式不可用）——UI 规范 §7.2B 显式空态与验收第 12 条均已覆盖空集场景；congition 真源接入待读协议批准后另行任务。
- **激活/绑定**：本任务内置最小激活记录持久化与 API（对齐可视化契约 §10.1 建议表与 §10.3「一并设计」）；激活按普通交互操作（O-3 提议）；deactivate 落显式 inactive 行（O-2 提议）。

## 5. Non-goals

- 不实现 ai-pm ↔ congition 的任何线路调用（无读侧协议，TB-006）；不为 KB/PC/ProjC 预设或伪造可用性。
- 不实现 CUT 写侧、不修改正式领域对象权威数据结构、不引入新的领域生命周期。
- 不做前端实现（DEV-TASK-118/116 职责）；不修改 `WorkspaceView.cognition.objects[]` 既有展示形状（前端 PR #12 兼容）。
- 不实现 work_package 详情体（document store）富化——resolver v1 只暴露权威表直读字段（code/status/revision），富化列为风险与后续项。
- 不改变聊天编排既有 fail-open 信封行为；刷新比较采用独立 fail-closed 解析。

## 6. Acceptance（Owner 14 条验收 → 测试映射）

| # | Owner 验收场景 | 测试落点 |
|---|---|---|
| 1 | Workspace 能读取真实正式领域对象列表 | API 测试：激活 delivery.requirement 真实种子行 → 列表含真实对象 |
| 2 | 正式对象显示真实权威来源和版本 | 断言 authority=`delivery`、authority_version=真实 row_revision/revision、updated_at 真实 |
| 3 | 详情与列表对象身份一致 | 同一 ref 走同一解析路径，列表项与详情身份字段一致 |
| 4 | 工作认知明确是非权威内容 | 信封 `authority=non_authoritative_working_cognition` 断言（workspace/cognition 读取） |
| 5 | 刷新只更新当前 Subject 工作认知 | 刷新后仅目标 subject digest/version 变化 |
| 6 | 刷新不修改任何正式领域对象 | delivery 种子行 revision/updated_at 刷新前后一致 |
| 7 | 刷新不修改 Parent 工作认知 | Parent digest/version 不变 |
| 8 | 刷新不修改兄弟 Child 工作认知 | 兄弟 digest/version 不变 |
| 9 | 版本无变化时比较结果正确表达 | change=`none`，受影响项按 LLM 结果如实呈现 |
| 10 | 版本变化时识别差异 | 种子 revision 提升 → change=`changed` |
| 11 | 比较失败时原工作认知不破坏 | stub 模型输出非法 → refresh failed，digest/version 不变 |
| 12 | 不存在正式对象时不自动生成 | 空激活列表 → 列表空 + integrity=complete；digest 内容不产生对象 |
| 13 | 无权限不能读取/刷新其他 Subject | 跨租户/跨 GoalChat 请求 → 404（不泄露存在性） |
| 14 | 并发刷新不旧盖新 | 每 Subject 至多一条在途（部分唯一索引）+ CAS：digest version 变化后写回失败=failed/digest_superseded，原 digest 保留 |

- [x] D1 契约文档交付（Draft，Owner 复核待反馈）
- [x] D2 实现完成：迁移、服务、worker、REST、测试全绿，CI tiered 绿
- [x] PR 地址与 CI 结果登记；PR 合并、产品验收为 Owner 门禁
- [x] 「尚未实现能力与风险」清单随交付登记

## 7. Execution log

- 2026-12-22：Owner 下达任务契约；本契约登记（dev-ai-om main@12df205c）；D1 数据契约设计文档同日交付（`a77159ed`，Draft）。
- 2026-12-22（D2 交付）：ai-pm 分支 `feat/goal-chat-domain-context`（base `feat/goal-chat-alpha-s1-foundation@37fbe0f0`，栈式）7 提交推至 origin：`3225daf2`（migration 0078）→ `bf7e241a`（服务层四模块 + finalize/prompt 集成）→ `5a77c225`（workspace 信封 v2）→ `d42efaf5`（REST 8 端点）→ `03dbe2ac`（worker 第十条循环）→ `ae4df43b`（19 用例验收套件）→ `1944621e`（CI 触发配置随迁，零产品代码）。**PR [#83](https://github.com/Idevance/ai-pm/pull/83)**（base=S1 栈分支，依赖 PR #81）。
- 2026-12-22（验证证据）：本地 nextest 全量 pm-application + pm-api + ai-pm-worker **1401/1401 绿**（DATABASE_URL=wp6-pg16，template1 重戳含 0078）；goal-chat 面 35 用例单独复跑全绿；`rustfmt_changed.py` 13 文件复验干净；clippy 三包全 target 新代码零警告（预存警告未触碰）。CI run `50978623588`（CI Tiered，pull_request）**completed success** 全作业绿（tier-2 全路径：public-registry-build / linux-test-archive / windows-mirror-lock / doctests / Linux 全量测试 4 分片）。
- 2026-12-22（尚未实现能力与风险）：congition 真源接入待读侧协议批准（解析器为替换点，TB-006）；work_package 详情体（document store）富化未做；刷新 worker 默认关（`AI_PM_GOAL_CHAT_COGNITION_REFRESH=on` 显式开启，关闭时刷新单如实滞留 queued）；`relations` 关系面未提供；激活确认门（可视化契约 O-3）与 deactivate 显式 inactive 行（O-2）按设计提议落地，Owner 复核可推翻；Alpha 无刷新自动重试（失败终态可追踪，重触发=新单）。PR 合并、产品验收为 Owner 门禁。
- 2026-12-22（R1 修复轮，独立复核两项发现的收敛）：ai-pm 分支追加 2 提交 `f1a5bb2e`（fix）+ `22175dc5`（test），最终 HEAD `22175dc5`，**PR #83 base 与栈式依赖未动**。修复①`try_claim_refresh_one` 非 active 分支终态收敛：同事务（GoalChat 行锁持有）以 `status='queued'` 条件 UPDATE 终结滞留单为 `failed/goal_chat_not_active`，running/终态零行不覆盖；修复②worker refresh 装配 OwnerScope 查询三分类（`classify_refresh_owner_scope`）+ 可追踪终态（`owner_scope_missing`/`owner_scope_query_failed`），替换 `unwrap_or(None)` 静默放弃；**execution 装配路径（PR #81 S3 既有代码）同款缺陷经确认存在但本轮不动**——按任务范围约束（禁止修改 PR #81）登记为 PR #81 范围的后续修复项：其 DB 错误/无记录均静默放弃 → running 单租约到期重领循环，建议 PR #81 修复轮处理。新增 11 个确定性测试（终态收敛 A/B/C×2、事务交错 D-1、双序幂等 D-2/D-3、OwnerScope 三分类 + fail_claimed 终态写回 e2e）。验证：刷新套件 18/18、goal-chat 全量回归 35、本地 nextest 三包全量 **1412/1412**；rustfmt/clippy 触碰文件零告警（无新 migration）。CI run `50984016192`（最终 HEAD）**completed success** 全作业绿。诚实缺口披露：QueryFailed 分类的「分类→fail 写入」组合 e2e 不可构造（DB 故障下 fail 写入同样不可达——生产语义为日志追踪 + 租约到期重领后重新分类，DB 恢复即收敛）；Missing→真实记录 fail 写入的组合因 FK（cognition_refresh.goal_chat_id）不可达，以分类层 + fail_claimed 写回 e2e 分段证明；真同时刻并行竞争窗口无法在本测试基建确定性调度，并发安全以统一锁序（GoalChat 行 → 刷新行）+ 单条件 UPDATE 论证 + 两个提交后交错用例覆盖。
- 2026-12-22（R1 D-1 并发测试两轮补强，独立复核驱动）：第一轮 `7eeda003`——`yield_now` 不构成锁等待证明，改用 `pg_stat_activity` 观测屏障；第二轮（第三轮复核 P2：屏障未证明被阻塞者就是 T2）`0bb1c881`——T2 专用单连接 PgPool 注入独占 `application_name='dev-task-119-r1-d1-t2-claim'`（随测试关闭不回共享池），屏障完整条件 = datname + application_name + state='active' + wait_event_type='Lock' + t1_pid=ANY(pg_blocking_pids(pid))，命中后二次取证该会话 query 文本为 GoalChat FOR UPDATE；两轮生产代码零改动。CI `50987465183`（@7eeda003）与 `50990546135`（@0bb1c881）均 completed success。
- 2026-12-22（R1 P1 修复轮，OwnerScope Domain Object 越权读取）：ai-pm 追加 2 提交 `5fbb18b6`（fix）+ `dfe05df3`（test），最终 HEAD `dfe05df3`，**PR #83 base 未动、draft=false 未变更**。修复：`DomainObjectScope`（Project|Product）授权上下文 + resolver trait 签名强制携带（漏传即编译失败），列表/详情/刷新比较三路径共享同一 choke point；delivery.requirement/work_package 归属谓词——Project scope 加 `project_id=<scope>`，Product scope 要求对象所属 Project 与 GoalChat Product 存在 `core.product_project_link`（0038，schema 唯一正式 Product↔Project 关系）正式关联，未关联 fail-closed（依据：delivery 模型本身无 Product 归属列；该链接表是唯一正式关系，不发明归属语义；「Product–Project 链接是语义关联不是访问授权」原则约束的是团队全域检索范围，此处是 Product-scoped GoalChat 的工作区对象归属判定，经 load_goal_chat 授权在前）；归属失败与不存在共用 `domain_object_not_found`（统一不泄露——响应与不存在 UUID 全字段不可区分，不返回标题/状态/版本/时间，LLM payload 无权威字段）；刷新路径前置不变量破坏收敛为终态 failed 不孤儿化。五组回归：跨 Project 激活→列表零泄露、详情零泄露、刷新快照与 LLM payload 结构化断言（authority_version=null）、越权与不存在同响应判据、Product 正式关联可解析/未链接 fail-closed。过程中发现并修正测试断言缺陷（版本值子串检查会被 ref UUID 十六进制合法撞车——改为结构化 JSON 断言）。验证：Domain Context 套件 11/11、refresh 套件 19/19、goal-chat 回归 35、本地 nextest 三包全量 **1417/1417**；fmt/clippy 触碰文件零告警；无新 migration。CI run `51000696291`（最终 HEAD）**completed success**。

- 2026-12-22（R2 修复轮，历史快照跨 Project 版本号泄漏）：ai-pm 追加 2 提交 `02ae41bb`（fix）+ `2a9ea043`（test），最终 HEAD `2a9ea043`，**PR #83 base 未动、draft=false 未变更**。修复：`build_compared_objects` 中当前解析不可用（跨 Scope/权威源未接通/通道故障）时，`previous_authority_version` 一律置 null——遗留快照可能生成于越权读取时期，其携带的外部 Project 版本号不得经新快照或 LLM payload 复现（不走旧快照 fallback/任何旁路）；可解析对象的版本比较行为不变（changed/none 判定与输出仅 available 分支参与）。回归测试：注入越权时期的遗留 completed 快照（B authority_version="42"），刷新后断言新快照与 LLM payload（CapturingModel 结构化解析）中 B 的 previous_authority_version 均为 null、payload 无 `"42"` 字符串值；A 正常对象 7→8 changed 比较（previous="7"）不受影响。不可区分性断言补强：跨 Scope 与不存在 UUID 的响应改为序列化后剥除 ref 整体比较（覆盖 lifecycle_status 内部字段，未来新增字段自动纳入判据）。验证：Domain Context 11/11、refresh 20/20、goal-chat 回归全绿、本地 nextest 三包全量 **1418/1418**（no-fail-fast）；fmt/clippy 触碰文件零告警；无新 migration。CI run `51005849516`（最终 HEAD）**completed success**。
- 2026-12-25（栈合并入 ai-pm master，Owner「先合并，一次性验收」指令）：PR #83 以 merge commit `86b72450` 合入 master（随 PR #81 `825e2f32` → #82 `4dd73646` 栈序依序 --no-ff）。栈合成态暴露一处跨 PR 测试契约漂移：#82 新增用例 switch_during_running_execution_and_sibling_isolation 按旧契约断言 cognition_digest 原样落库，本任务 #83（基于 s1，无法改动 #82 文件）已将 finalize 写入改为服务端信封 v2 包装——master 合成态该用例稳定失败（复跑 3 次非抖动）。master 上以 `58954890` 对齐：三处 exact-shape 断言改用 helper assert_envelope_digest（复用 build_envelope 对确定性字段逐一比较，跳过 updated_at、校验 version 存在），Subject 归属与 Parent/兄弟隔离断言原样保留，零产品代码改动。栈合并收尾按 8c22f543 注释约定完成 ci.yml 触发清理（`5be8ccd8`，pull_request 恢复 master 单项）。合并会话验证：template1 重盖 78 迁移（0076/0077/0078 应用通过）；goal-chat+DEV-TASK-119 套件 62/62；最终态 ai-pm 四包全量 nextest --test-threads 2（aipm-dev-postgres 16433）**1584/1584 全绿**（DEV-REVIEW-147 基线 4 例既存失败在本基线未复现）。
