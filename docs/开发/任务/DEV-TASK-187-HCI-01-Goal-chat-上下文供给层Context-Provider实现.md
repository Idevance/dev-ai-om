# DEV-TASK-187 — HCI-01 Goal-chat 上下文供给层（Context Provider）实现

- Task ID: `DEV-TASK-187`
- Type: **BACKEND IMPLEMENTATION + TEST（ai-pm）**
- Status: **已合入 DEV-TASK-176 基线分支 `4c5ef123a` — 等待第四轮独立审查后进入 master**（2027-01-02）；实现 PR https://github.com/Idevance/ai-pm/pull/98 @ 合并前 head `809eba223`，见 [DEV-TASK-187 交付报告](DEV-TASK-187-Goal-chat-上下文供给层Context-Provider交付报告.md)。逐请求重新授权已落实（`execute_context_reads` 每条请求经 `reauthorize_for_read` 重新校验 `acting` / GoalChat / 有效关联），新增同轮中途撤销回归测试；另合入 V1 硬上限（≤3 请求/轮，配置只能收紧）修复与单测；未进 main、未部署，实现完成不视为审查通过。**2027-01-02 独立审查（PR #81，`INDEPENDENT-REVIEW-RECORD-4c5ef123a.md`）结论 `REQUEST CHANGES`：P1-01 与 P2-01…P2-06、P3-01 已全部修复于 `fix/dev-task-176-187-independent-review-remediation` @ `b38053d6c`；第二轮独立审查（PR #82）唯一开放 P2-03（非法 kind/op 提前返回绕过限制器 + 最小预算低于 V8 必需信封）已修复于同分支 @ `aa70d5560`；第三轮审查发现的残留边缘（provider 回传 `revision` 无长度上限）已修复于 @ `70d8ac5d7`，状态 `READY FOR FOURTH INDEPENDENT REVIEW`（等待第四轮独立审查；不得视为 APPROVED / MERGE READY），详见 [P2-03 revision 边界修复报告](../../../result/DEV-TASK-176/INDEPENDENT-REVIEW-REMEDIATION-P2-03-REVISION-70d8ac5d7.md)。**
- Authorization: Owner 2027-01-01 批准契约全文并裁定 D1=B（基线 feat/dev-task-176-v04-greenfield-20261229，stacked）、D2=A（code_read 纳入首期）、D3=B（独立任务 stacked 于 176 分支）
- Implementation repo: `Idevance/ai-pm`
- Governance repository: `Idevance/dev-ai-om`
- Design input: [HCI-01 Goal-chat 上下文供给与受控只读设计候选 V0.1](../../设计/HCI-01-Goal-chat-上下文供给与受控只读-设计候选-V0.1.md)（`HCI-01-CONTEXT-PROVIDER-001`，DRAFT；本任务接受该候选为设计基线，实现中如需偏离须在交付报告中逐项列出并说明理由）
- Related tasks: [DEV-TASK-119](DEV-TASK-119-HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新.md)（Domain Context 占位策略由本任务替换）；[DEV-TASK-168](DEV-TASK-168-Goal-chat-多LLM成员协作架构与交互设计.md)（D8 成员段/synthesis 段禁令不变）；[DEV-TASK-176](DEV-TASK-176-HCI-01-V0.4-Goal-chat-Backend实现.md)（V0.4 Goal-chat 后端 greenfield，基线协调见 §7-D1）；DEV-TASK-186（congition 只读线路 0.1.1 已实现合并）
- Last Updated: 2027-01-02

## 1. Objective（契约要点）

在 ai-pm 服务端实现 Goal-chat 上下文供给层（Context Provider），由两条读取路径组成（设计候选 §0/D3），**不新建 goal MCP**：

1. **自动上下文包**：每次模型调用前由服务端确定性组装注入，分区固定为设计候选 §5 的 7 区（Scope 头、Product 摘要、Project 列表、工作认知、激活对象、工作项摘要 Top 10、可用性披露），总注入 ≤8,000 字符，超限按披露顺序截断并记录。
2. **受控只读轮**：模型 envelope 新增可选键 `context_reads`；每 Execution ≤1 轮、每轮 ≤3 个请求、kind 白名单 7 类（§6.2）；服务端按请求用户重新授权、有界读取、结果注入 follow-up 模型调用（1 次，计入生命周期调用预算 12）。
3. **Context Manifest**：每条注入内容记录 kind / authority / ref / revision 或 commit SHA / scope 依据 / 授权判定 / truncated / observed_at；缺失或不可用必须显式披露（fail-closed，不伪造）。
4. **Domain Context 接通**：`kb` / `pc` / `projc` 三个 resolver 从「恒 `unavailable: authoritative_source_not_connected`」改为接通 congition 只读服务（复用既有 `pm-infrastructure` 的 `kb/pc/projc_read_client`），未接通/超时时维持 `unavailable` 披露。

首期明确不开放（保持设计候选 §9 非目标）：成员段 / synthesis 段读取、自由 tool loop、任何写操作、KB Memory 发布、`/mcp` 27 工具变更。

## 2. 上下文基线（制定本契约时的实际查阅）

| 来源 | 版本/状态 | 用途 |
|---|---|---|
| [设计候选 V0.1](../../设计/HCI-01-Goal-chat-上下文供给与受控只读-设计候选-V0.1.md) | DRAFT（2026-12-31，main） | 权威设计输入：D1–D6、§4 授权矩阵、§5 分区、§6 逻辑契约与 V1–V12、§7 预算、§8 AC |
| [DEV-决策-037](../决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md) | Approved | 授权范围：Product 级只读开放、授权判定在 AI-PM 服务端、provider 仅 Service JWT 的现状事实、§4 实现须另立任务 |
| `IV-ACCESS-001` §6 修订 1 | 生效 | Product 成员可访问资源范围（含 PC/KB/ProjC 只读与只读代码） |
| `protocol/IVP-{PC,PROJC,KB}-SERVICE-001` 0.1.1 | Approved（2027-01-01，PR #75） | congition 只读面唯一契约：错误语义、Anchor、S0–S7、Cursor 绑定、Revision |
| `IVP-KB-SERVICE-001` 0.1.2 | Approved（D38-1） | KB §5.4 勘误（E-1） |
| congition 代码事实 | `main@229b4c6b`（PR #5 已合并） | PC/ProjC/KB 只读服务已实现并通过合同测试 |
| ai-pm 代码事实 | `origin/master@a39ab848c` 实读（2027-01-01） | ① `crates/pm-infrastructure/src/{kb,pc,projc}_read_client.rs` 已存在并被 Explorer BFF（`apps/pm-api/src/pm_explorer.rs`）使用；② `crates/pm-application/src/goal_chat/`（14 文件）**零引用** read client；③ Domain Context resolver 对 kb/pc/projc 固定返回 `unavailable`；④ `goal_chat/cognition.rs` 仅维护 `cognition_digest` |
| [DEV-TASK-176](DEV-TASK-176-HCI-01-V0.4-Goal-chat-Backend实现.md) 状态 | In Progress（Owner Authorized 2026-12-27） | Goal-chat V0.4 后端在 greenfield 分支重建中，基线协调见 §7-D1 |

## 3. 现状分类

- **已设计（权威输入）**：设计候选 V0.1 全部章节；DEV-决策-037 授权模型与执行位置。
- **已实现（可复用）**：congition 三服务只读面（协议 0.1.1）；ai-pm 三个 read client（含 Explorer BFF 接线）；Goal-chat 既有 orchestration / discovery / cognition / domain_object / activation 用例。
- **本任务新建**：自动上下文包组装、`context_reads` 校验与受控只读轮执行、Manifest 条目记录、Product 级授权谓词与范围裁剪、kb/pc/projc resolver 接通、`code_read` 用例（若 §7-D2 裁定纳入）。
- **不在范围**：设计候选 §9 非目标清单。

## 4. 执行要求

1. **Step 0 基线确认（开工前置）**：`git fetch`、checkout 基线分支、`pull --ff-only`、确认工作树干净，再新建独立分支；**钉定精确基线 SHA 写入交付报告**。基线候选与裁定见 §7-D1。
2. **协议符合**：对 congition 的所有调用遵守 `IVP-{PC,PROJC,KB}-SERVICE-001` 0.1.1（含 0.1.2 E-1 对 KB §5.4 的勘误语义）：统一错误码、`unreadable` 透传、Cursor 绑定、Revision 非 Git SHA、S0–S7 顺序不重复实现。
3. **授权语义**：严格按设计候选 §4 授权矩阵实现——Product 级开放只要求 `product_member(owner|member)` + tenant 隔离 + normal 状态 + Product–Project 有效关联，不要求 Project membership；每次读取（自动包组装一次、每个 read 请求一次）服务端重新授权；未关联 Project 的请求返回与不存在不可区分的结果；跨 tenant 一律拒绝。
4. **校验规则**：实现设计候选 §6.4 V1–V12 全部 12 条（含 `rejected` 不中断其他请求、注入内容按不可信数据包裹、读取零写副作用）。
5. **预算参数**：按 §7 上限实现；数值做成配置（不硬编码），默认值取设计候选 §7。
6. **测试**：自动化测试覆盖 §5 验收判据 AC-01…AC-12 逐项；授权拒绝路径必须有真实服务端证据（遵循 DEV-决策-036 口径，不得仅以 mock 宣称隔离）。
7. **交付要求**：交付报告（含基线 SHA、修改文件清单、AC 逐项 PASS/FAIL、偏离设计候选之处、未实现能力与风险）；PR 地址；测试与 CI 结果。PR 由 Owner 审查合并；**不自行合并、不推/改 main、不部署**；开 PR 前先报告等授权。

## 5. 验收判据

直接采用设计候选 V0.1 §8：AC-01（Product 成员自动包可见性、非成员不可区分）、AC-02（关联 Project PC/ProjC/KB 可读、未关联被拒且不可区分）、AC-03（code_read 返回 commit SHA + path + 截断；绝对路径/`..`/超限/二进制被拒）、AC-04（Manifest 完整、缺失显式披露）、AC-05（轮数与请求数上限、`read_round_exhausted`）、AC-06（`work_items` 未关闭 Top N、`is_new` 仅在 `since` 提供时计算）、AC-07（provider 未接通/超时 `unavailable` 不伪造）、AC-08（plan 调用可读、成员段/synthesis 段被拒，D8 不变）、AC-09（注入内容不能改变授权/scope/工具行为）、AC-10（字符上限截断披露、调用预算不超）、AC-11（零领域写入、零工作区变更）、AC-12（授权撤销后下一次读取立即拒绝）。

## 6. 权限边界

- 本任务只读 congition 三服务与 ai-pm 自有域，**不产生任何领域写入**（CUT、任务创建、认知刷新、Explorer membership 均不在范围）。
- provider 首期不支持用户委托读（OD-2 已核验：三服务仅 Service JWT）；授权按 DEV-决策-037 §2 在 AI-PM 侧执行，Manifest 逐条标注 `authorization` 依据。
- 用户级委托 token、`/mcp` 扩展、独立 MCP 网关：均不在本任务范围，另立任务。

## 7. 待裁项（Owner 批准本契约时一并裁定）

| 编号 | 事项 | 选项 | 建议 |
|---|---|---|---|
| D1 | **实现基线** | 已裁 **B**：`feat/dev-task-176-v04-greenfield-20261229`（DEV-TASK-176 V0.4 greenfield，stacked 开发，待 176 合并后调 base）。 | Owner 2027-01-01 裁定 |
| D2 | **`code_read` 是否纳入首期** | 已裁 **A**：纳入（7 类 kind 全开；OD-3 归属未决，按 V6：ref 解析精确 commit、路径校验、记录 SHA）。 | Owner 2027-01-01 裁定 |
| D3 | 本任务与 DEV-TASK-176 的关系 | 已裁 **B**：独立任务、stacked 于 176 分支。 | Owner 2027-01-01 裁定 |

## 8. 状态日志

- 2027-01-01：契约草案创建（本文件）；依据：设计候选 V0.1 + DEV-决策-037 + 0.1.1 协议 + ai-pm `origin/master@a39ab848c` 与 congition `main@229b4c6b` 代码实读。
- 2027-01-01：Owner 批准契约并裁定 D1=B / D2=A / D3=B（「按照推荐执行」）；开工。基线 = `feat/dev-task-176-v04-greenfield-20261229`，Step 0 钉定精确 SHA 于交付报告。
- 2027-01-02：实现完成并推送分支 `feat/dev-task-187-context-provider`@`9c922b48c`（基线 `f4151997f`）；14 项新增 AC 测试 + 83 项既有 goal_chat 测试（97 项）全绿；交付报告已落盘。
- 2027-01-02：Owner 授权「按照建议执行」；已开实现 PR https://github.com/Idevance/ai-pm/pull/98 （base `feat/dev-task-176-v04-greenfield-20261229`，MERGEABLE），回填交付报告。
- 2027-01-02：独立审查发现 P1（整轮只授权一次且 `acting` 被 `let _ = acting` 丢弃）→ 修复为每条读取请求执行前经 `reauthorize_for_read` 重新授权（移除 `scope` 入参、`acting` 参与每条授权），并新增同轮中途撤销回归测试 `revoking_link_denies_later_read_in_same_context_read_round`；推送 `dcad21a5c`，本地测试 100/100 通过（`goal_chat_context_provider` 15 项 + 其余 7 个 goal_chat 二进制 85 项）；GitHub Actions CI 尚待验证；PR #98 标记「等待独立复审」。
- 2027-01-02：实施方在合并前追加 2 提交 — `6e514c34b` 强制 V1 硬上限（`parse_context_reads` 增加 `HARD_MAX_READ_REQUESTS = 3`，配置只能收紧）+ 单测 `context_read_request_limit_cannot_exceed_three_even_when_configured_higher`、`809eba223` 格式化；PR #98 合并入 176 分支（merge commit `4c5ef123a`，2027-01-02T04:01:11Z）。`goal_chat_context_provider` 16 项、goal_chat 合计 101 项本地测试通过；PR #98 无 GitHub CI 记录。集成验收记录见 `result/DEV-TASK-176/INTEGRATION-ACCEPTANCE-WITH-187-2027-01-02.md`；待独立复审后决定进 `master` 路径（推荐 master 新分支移植 187 提交，不直接合并 176 分支）。
- 2027-01-02：独立审查（dev-ai-om PR #81，审查记录 `result/DEV-TASK-176/INDEPENDENT-REVIEW-RECORD-4c5ef123a.md`，对象 `4c5ef123a`）结论 **`REQUEST CHANGES`**：确认原 P1 逐请求重新授权、TOCTOU 披露、V1 硬上限与 exact-HEAD CI 已关闭/通过，但提出 P1-01（Product `work_items` Requirement 查询未限定 `AuthorizedScope.project_ids`，软删 Project 的 Requirement 可泄漏）、P2-01…P2-06、P3-01…P3-03。修复提交 `b38053d6c34e3240002de18ed7c030709bb5da91` 位于 ai-pm 分支 `fix/dev-task-176-187-independent-review-remediation`（base `4c5ef123a`），逐项修复与测试见 [独立审查修复报告](../../../result/DEV-TASK-176/INDEPENDENT-REVIEW-REMEDIATION-b38053d6c.md)；状态 **`READY FOR SECOND INDEPENDENT REVIEW`**（等待第二轮独立审查与 Owner 接受；不得自标 APPROVED / MERGE READY；未合并、未推 `master`、未部署）。补充核验（2027-01-02）：`_sqlx_test_%` 泄漏库计数 0；8 个 goal_chat 二进制并发同起重跑 111/111 通过（P3-02 仍未重现）；P3-03 经设计候选 §5（第 164 行）核对为设计明确顺序 `1→2→3→5→6→4→7`，非缺陷。
