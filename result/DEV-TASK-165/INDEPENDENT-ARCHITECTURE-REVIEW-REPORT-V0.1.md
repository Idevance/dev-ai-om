# DEV-TASK-165 — Idevance React 前端架构候选 V0.1 独立架构评审报告

- Review type: **INDEPENDENT ARCHITECTURE REVIEW**
- Report version: V0.1（2026-12-26；同日就地修订：新增 R-20，收窄 §6.3 / §7.1 / §8 的 Human Gate 表述，闭环 congition 与 PR #7 两项披露。修订由控制会话的完整性抽查触发，评估由评审人独立完成，见 §2）
- 评审对象: `result/DEV-TASK-165/` 下五份候选文档（blob SHA 见 §4）
- 评审基线: `Idevance/dev-ai-om` main @ `ec9a90e380a14d560095233791598e9c96121892`
- 评审模式: 只读静态评审（设计文档 + 跨仓库源码取证）。未修改任何仓库文件；未运行任何构建、测试或项目代码。
- 结论: **NEEDS REVISION**（0 BLOCKER / 6 MAJOR / 9 MINOR / 5 NOTE）

本报告是候选结果的评审证据，不是 Owner 验收，也不构成任何实现授权。

---

## 0. 已读权威与证据来源（精确版本）

下表列出本评审人**亲自打开**的来源。卷宗（E1/E2）只作为索引使用；每条 finding 引用的证据均由本评审人重新读取原文确认。

为节省篇幅，后文使用以下固定 permalink 前缀（均为完整 SHA）：

| 缩写 | 永久链接前缀 |
|---|---|
| `[OM]` | `https://github.com/Idevance/dev-ai-om/blob/ec9a90e380a14d560095233791598e9c96121892` |
| `[PM]` | `https://github.com/Idevance/ai-pm/blob/a226774d64a5c0af5de09beeec98c89343aa85c7` |
| `[VUE]` | `https://github.com/Idevance/ai-pm-frontend/blob/0d314bfbf97491f30b6f740fa915785c638d4109` |
| `[PR7]` | `https://github.com/Idevance/frontend/blob/4182394dd457aabf7ac0ce89745a38639c5024da`（Draft PR #7 分支 `feat/dev-task-167-app-shell-release-candidate`，未合并） |
| `[PCP]` | `https://github.com/Idevance/pc-platform/blob/5c623372496fa97e7eebe88aea4297ef202d4ab3` |

### 0.1 Idevance/dev-ai-om @ `ec9a90e380a14d560095233791598e9c96121892`

| 路径 | 读取范围 | 用途 |
|---|---|---|
| `result/DEV-TASK-165/REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md` | 全文 | 评审对象 |
| `result/DEV-TASK-165/REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md` | 全文 | 评审对象 |
| `result/DEV-TASK-165/AI-INTERACTION-RUNTIME-DESIGN-V0.1.md` | 全文 | 评审对象 |
| `result/DEV-TASK-165/OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md` | 全文 | 评审对象 |
| `result/DEV-TASK-165/INCREMENTAL-MIGRATION-PLAN-V0.1.md` | 全文 | 评审对象 |
| `result/DEV-TASK-165/INDEPENDENT-ARCHITECTURE-REVIEW-BRIEF-V0.1.md` | 全文 | 评审范围与 blob 表 |
| `result/DEV-TASK-165/DISPATCH-PROMPT.md`、`README.md` | 全文 | 作者简报与作者自述（按主张对待） |
| `docs/开发/任务/DEV-TASK-165-React前端架构与迁移设计.md` | 全文 | 任务契约（AC-164-01…13、§2、§4、§5） |
| `docs/开发/任务/DEV-TASK-166-React前端交互设计.md` | L1-60、L134-146 | V0.2 的授权与状态日志 |
| `docs/开发/决策/DEV-决策-019-HCI-01前端线与立项裁决.md` | 全文 | D19-1、D19-2 |
| `docs/开发/决策/DEV-决策-020-…四区IA裁决-2026-12-25.md` | 全文 | D20-1…D20-6 |
| `docs/开发/决策/DEV-决策-023-聚合读契约确认与实现授权-2026-12-25.md` | 全文 | D23-1…D23-6 |
| `docs/开发/决策/DEV-决策-024-GoalChat入口方向与前端合并序列-2026-12-25.md` | 全文 | D24-1…D24-4 |
| `docs/开发/决策/DEV-决策-025-全局项目列表过滤与产品列表口径-2026-12-25.md` | 全文 | D25-1…D25-4、§3 不变量 |
| `docs/开发/决策/DEV-决策-026-全局介入收件箱与双上下文菜单主从-2026-12-25.md` | 全文 | D26-1…D26-3、授权范围 |
| `docs/设计/Product-centric前端信息架构-设计候选-V0.2.md` | 全文 | 已验收 IA（含 §3.1 全局层、§3.3、§4.1） |
| `docs/设计/React前端原生交互模型与体验方向-V0.2.md` | 全文 | DEV-TASK-166 交互候选（状态、§3、§15、§16、§17） |
| `docs/设计/AI-协作-工作区-交互-基线-V1.md` | L1-40、L118-126 | Owner 已确认的旧 Shell 基线（DR-C8） |
| `docs/设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md` | L1-8、L25-80、L110-166、L198-209、L543-546 | Goal-chat 双区域、Subject 规则、Execution 归属 |
| `docs/设计/Product-wide人工介入聚合读契约-设计候选-V0.3.md` | L1-6、L231-236、L300-306、L384-402 | 客户端呈现职责、deadline、403 缝隙 |
| `docs/开发/评审/DEV-REVIEW-144-Product-centric前端信息架构设计-独立评审报告-2026-12-24.md` | 全文 | 既往评审轨迹 |
| `docs/开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md` | 大纲 + L83-128 | 既往评审轨迹（MINOR-1 移交项） |
| `result/DEV-TASK-166/API-CAPABILITY-MAP-V0.1.md` | L143、L148 | Shell 冲突须提交 Owner 的声明 |
| `docs/认知/README.md`、`docs/认知/加载-策略.md` | L1-45、L1-50 | 术语（PC = Product Cognition）、加载与冲突报告规则 |
| `docs/治理/技术-决策-基线-登记册.md` | L1-8、L114-139、L144 | TB-015、TB-016、§4 例外、§5 缺口 3 |
| `protocol/catalog/README.md`、`protocol/IVP-AI-PM-HTTP-001.md` | 目录 L1-8/L25-30/L58-61；HTTP-001 L1-35 | 协议状态、登记的消费者 |
| `AGENTS.md` | blob `4b0eefd8…`，章节标题与 §1.1-1.5 | 仓库规则 |

### 0.2 Idevance/ai-pm @ `a226774d64a5c0af5de09beeec98c89343aa85c7`（master）

| 路径 | 读取范围 | 用途 |
|---|---|---|
| `apps/pm-api/src/pm_goal_chat.rs` | L1-140、L475-659 | Goal-chat 路由全表、消息提交处理器 |
| `crates/pm-application/src/goal_chat/mod.rs` | L128-237、L237-300、L326-465、L466-737、L740-1043 | DTO、授权、创建、fork/select、可见性、提交事务 |
| `crates/pm-application/src/goal_chat/orchestration.rs` | L1-135、L125-209、L440-489 | `TeamEnvelope`、模型 JSON schema、落库形态、失败分类 |
| `crates/pm-application/src/goal_chat/execution.rs` | L500-589 | 失败处理、生命周期终态化 |
| `crates/pm-application/src/ai_interaction_envelope.rs` | L1-125、L150-180 | 八类 `InteractionEnvelope` 定义与必填字段 |
| `crates/pm-application/src/conversation_router.rs` | L728-757 | 八类信封唯一生产点 |
| `apps/pm-api/src/ai_conversations.rs` | L1-60、L120-244 | 旧对话路由；八类信封唯一写回端点及其门控（修订轮新增） |
| `crates/pm-application/src/ai_interactions.rs` | L1-305 | 写回服务的效果与校验（修订轮新增） |
| `crates/pm-application/src/approver.rs` | L1-40 | 治理确认闸口径（修订轮新增） |
| `crates/pm-application/src/ai_context_items.rs`、`apps/pm-api/src/ai_context_items.rs` | L1280-1300；L40-50、L236-248 | 交互记录的读取面（修订轮新增） |
| `apps/pm-api/src/support.rs` | L1-155 | 错误体形状、Goal-chat 错误映射、人工决策通道门 |
| `apps/pm-api/src/auth.rs` | L1-30、L130-153、L342-401、L742-781、L820-832 | Bearer 模型、`auth_mode` 映射、主体解析（修订轮）、SSE 查询参数回退、401/403 错误体 |
| `apps/pm-api/src/routes.rs` | L4-32、L409 | 旧版 `{error}` 错误体、审计 SSE 路由 |
| `apps/pm-api/src/human_attention.rs` | L1-70 | 两个只读端点、无回复端点、TrustedHuman 门 |
| `apps/pm-api/src/documents.rs`、`pm_cognition.rs`、`products.rs` | grep 取证 | Resources 读面的 Project 作用域、Product 路由清单 |
| `migrations/0001_baseline.sql` | L2503-2512 | `governance.audit_log.project_id NOT NULL` |
| 全仓 grep | — | `ai_interaction_envelope`/`goal_chat_envelope`/`goal_chat.execution`/`text/event-stream`/`INSERT INTO goal_chat.message` 引用点；`require_human_decision_context` 调用点清单、`conversation_interaction` 与 `envelope.status` 的消费点（修订轮） |

### 0.3 Idevance/ai-pm-frontend @ `0d314bfbf97491f30b6f740fa915785c638d4109`（main）

| 路径 | 读取范围 | 用途 |
|---|---|---|
| `package.json` | 全文（blob `88015a8a…`） | 依赖、私有 SDK、脚本 |
| `README.md` | L31、L64、L66 | 私有 registry 与 CI 暂停原因 |
| `src/api/base/token-storage.ts`、`session.ts`、`iam.ts` | 全文 | 现有浏览器会话模型 |
| `packages/http/src/client.ts` | grep（L1-190 关键行） | token 注入、单飞刷新、错误码翻译 |
| `src/views/goalchat/GoalChatWorkbenchView.vue` | L128-197 + grep | 既有轮询、完成判定、原子刷新、Goal Header 触发 |
| `src/api/goalchat.ts` | 导出函数清单 | 既有 API 面 |
| `src/router/navigation.ts`、`src/router/index.ts` | grep | as-built 路由族（全局层 / `/products/:productId/*` / `/project/*`） |
| `docs/architecture/FSR-phase1-current-state-audit.md` | L11-19、L35 | FSR 现状结论 |
| `scripts/sync-vditor-assets.js` | L1-40 | Vditor 运行时资源加载方式 |
| blob 解析 | `ls-tree` | ADR-FE-001 `b24113a0…`、FSR 审计 `a99a27be…`、FSR 规范 `0f428ed4…` |
| `packages/contracts/` | 文件清单 + README L1-12 | 生成契约包的实际内容 |

### 0.4 Idevance/frontend

| 快照 | 读取内容 | 用途 |
|---|---|---|
| main @ `1943af3de255cc8d052484d6cfa2ec4a38880a7e` | `git ls-files`（仅 `README.md`） | 确认 main 仍为 README-only |
| Draft PR #7 @ `4182394dd457aabf7ac0ce89745a38639c5024da` | 文件清单、`package.json`、`package-lock.json`、`src/app/router.tsx`、`src/app/navigation.ts`、`.github/workflows/ci.yml`、`index.html` | 版本核对、路由结构、CI、i18n 现状 |
| PR #7 的 GitHub 状态（`gh api repos/Idevance/frontend/pulls/7`，只读查询；修订轮） | `{"base":"main","draft":true,"head":"4182394dd457aabf7ac0ce89745a38639c5024da","state":"open","title":"feat: establish React product workspace shell"}` | 确认 open、Draft、base `main`，head 与钉定 SHA 一致 |

### 0.5 Idevance/pc-platform @ `5c623372496fa97e7eebe88aea4297ef202d4ab3`

`INDEX.md` L1-30（15 条条目）；`objects/cap-e0729d5b.md`、`objects/cap-6d5f41aa.md`、`objects/cap-90d6c534.md` 全文。其余 12 个 object 文件未逐一打开。

### 0.5a Idevance/congition @ `f8b748b2f7d07122db90796da9021b016a9e2cf8`（main；修订轮新增快照）

| 路径 | 读取范围 | 用途 |
|---|---|---|
| `Cargo.toml`、各 `crates/*/Cargo.toml` | workspace members 与依赖注释 | 仓库组成；是否存在 HTTP 线路 |
| `crates/pc-service/src/server.rs`、`crates/pc-service/src/http.rs` | server.rs L1-40、路由分派 L162-192；http.rs L1-30 | 唯一 HTTP 监听器所服务的端点 |
| `crates/projc-service/` | 文件清单与 `Cargo.toml` L8-16 | 确认无 HTTP 线路 |
| `README.md` | L1-25 | 仓库定位 |

### 0.6 联网核验（2026-12-26）

`https://registry.npmjs.org/<package>/latest` 共 13 个包（见 §9 版本表）；`https://reactrouter.com/changelog`；`https://vite.dev/releases`；`gh api repos/Idevance/frontend/pulls/7`（只读查询，输出见 §0.4；修订轮）。

### 0.7 未能核验的事项（如实披露）

1. **React Aria Components 1.23.0 的发布日期**（候选称 2026-12-02）：registry 完整文档被截断、GitHub release 页 `ECONNRESET`、官方 releases 页为客户端渲染，均未取得日期。版本号本身已核实。
2. **`Idevance/congition` main @ `f8b748b2f7d07122db90796da9021b016a9e2cf8`**：初版未在钉定快照内；**修订轮已闭环**。快照到位后核验，候选 §2 的一句描述「Cognition rewrite context; not a current browser API」**属实**——workspace 为 `cognition-fs`、`pc-catalog`、`pc-service`、`projc-service`；唯一的 HTTP 监听器在 `pc-service`，只服务 CUT 线路的 `POST /v1/cut/reservations`、`POST /v1/cut/submissions` 与 `GET /health`、`GET /metrics`（`server.rs` L1-3、L162-192），属服务间线路；`projc-service` 的 `Cargo.toml` L12-14 明言「the V1 service face has no HTTP line」。不存在面向浏览器的读取 API。核验只到「是否存在浏览器可达 API」这一层。
3. **PR #7 的 Draft 状态**：**修订轮已闭环**。`gh api repos/Idevance/frontend/pulls/7` 返回 `state: open`、`draft: true`、`base: main`、head `4182394dd457aabf7ac0ce89745a38639c5024da`，与钉定 SHA 一致。**CI 运行号**（`51928096855`、`51928100367`）及其通过状态仍仅依据 dev-ai-om 任务文档陈述，未核验。
4. `@vitejs/plugin-react` 6.4.0 三个额外 peer 的可选标记：仅由 lockfile `peerDependenciesMeta.optional: true` 佐证，未查 registry。
5. 各依赖的「维护健康度」仅以 latest 版本号与发布说明为依据，未做 issue/发布频率分析。
6. `[VUE]/.npmrc` 未读取（可能含 registry 凭据）。
7. 未运行任何测试、构建或应用；所有结论均为静态取证。

---

## 1. 执行摘要

**结论：NEEDS REVISION。** 0 BLOCKER / 6 MAJOR / 9 MINOR / 5 NOTE。

候选的**总体方向成立**，本评审未发现需要推翻重来的根本性错误：分层与依赖方向（presentation → use cases → ports → adapters）清晰；「服务端状态不是客户端状态」与状态分类正确；明确不引入 AI SDK 与全局 store 的理由充分；正确识别出 Goal-chat 没有生成流/单代取消、审计 SSE 不是替代品、Human Attention 可见不等于可回复；对 TB-016 的处理合规；13 个依赖版本全部与 npm latest 一致；引用的 blob SHA 全部可解析。这些内容不需要重做。

阻止当前版本直接提交 Owner 验收的原因是六处关键设计缺口，均已对照源码确认：

1. **R-01（MAJOR）Goal-chat 结构化响应契约错配。** 运行时按八类 `InteractionEnvelope`（旧 `ai.conversation_message.metadata.envelope`）设计 Goal-chat 渲染器，而 Goal-chat 的 team_reply 实际携带 `metadata.goal_chat_envelope`（`goal_proposals`、`subject_suggestions`、`output_drafts` 等）。候选五份文档对后者零提及。
2. **R-02（MAJOR）REST-first 运行时缺少显式的 Alpha 降级设计。** 未定义回复完成检测（既有 Vue 实现已在轮询同一消息端点），失败在消息面不可见，同 Subject 串行导致的 409 与幂等冲突同码，刷新后无法得知在途执行。
3. **R-03（MAJOR）路由与页面边界不完整。** 路由表没有 Product 标识（as-built 与已验收 IA 均为 `/products/:productId/...`），没有全局层与 `/project/*` 路由族，未反映也未标记已批准的 DEV-决策-025/026。
4. **R-04（MAJOR）认证/会话与令牌模型自相矛盾。** pm-api 只接受 Bearer JWT，现有会话把 access/refresh token 存在 localStorage，候选却规定「绝不把凭据持久化到浏览器存储」，同时声称并行期沿用同一会话模型。
5. **R-05（MAJOR）把未验收的 DEV-TASK-166 V0.2 当作已接受约束**，并宣称 Owner 已确认的 V1 Shell 基线「已被取代」，未按 AGENTS.md §1.2 披露冲突。
6. **R-06（MAJOR）i18n 与主题策略缺失**（任务契约 §2.5 明确要求，选型矩阵未覆盖，PR #7 已硬编码英文）。

另有两项需提请 Owner 注意的事实：Owner 已确认的 DEV-决策-019 D19-2 所要求的 execution 读端点至今不存在于 master；Root Subject 确认（Goal Header 触发）没有任何 REST 持久化入口。

修订轮（同日）新增 **R-20（MINOR）**：八类 `InteractionEnvelope` 的唯一写回端点未受统一人工决策门保护，候选把该写回描述为后端会评估人类角色的 Human Gate 动作，表述过宽；本报告初版 §6.3、§7.1、§8 的对应表述已同步收窄。该项不改变结论。

---

## 2. Reviewer 独立性声明

- 本评审由一个**全新的独立 LLM 代理上下文**完成。本评审人**没有参与**撰写五份候选文档、任务文档、评审简报、DISPATCH-PROMPT 或任何协调方预检。
- 本评审人**没有编制** E1/E2 卷宗。据派发说明，两名独立证据收集者在**未阅读候选文档**的条件下仅编制事实卷宗、不发表意见。本评审人无法独立证明其工作过程；为控制这一风险，本评审人**只把卷宗当作索引**，每条 finding 引用的证据都由本评审人重新打开原文确认，并在卷宗未覆盖处自行检索（例如 DEV-决策-019、现有 Vue 路由结构、`iam-services` 依赖、`GoalChatWorkbenchView.vue` 的轮询实现均为本评审人自行发现）。
- 本评审人**没有采纳**作者在 README 中的任何结论；README 的「Critical findings」按主张对待并逐条核对。
- 本评审人没有因为 DEV-TASK-167 App Shell 已在实施而放宽标准。
- 据派发说明，控制会话只负责钉定基线、归档与发布，不改动 findings。
- **修订轮透明度声明**：本报告 V0.1 初版完成后，控制会话进行了一次**完整性抽查**（结构、8 字段格式、计数一致性，以及对 R-01…R-19 证据的抽样比对），未改动任何 finding，并向本评审人提出一项其自行发现的安全面：八类 Envelope 写回端点未调用统一人工决策门。**该问题由控制会话提出；它是否构成 finding、严重度如何、以及本报告原表述应如何修订，均由本评审人重新打开源码独立裁定**（结果见 R-20 及 §6.2、§6.3、§7.1、§8 的修订）。控制会话同时提供了 congition 的钉定快照，并建议以只读 `gh api` 核验 PR #7 状态；这两项核验由本评审人自行执行并记录。
- 关于模型身份，本会话系统上下文给出的标识为 `account:bigmodel-start-plan/GLM-5.4`（ZCode CLI 子代理）；除此之外不作任何身份推断。
- 既往评审轨迹：已阅读 DEV-REVIEW-144（PASS WITH CONDITIONS → 条件闭环）与 DEV-REVIEW-145（PASS WITH CONDITIONS → 定向复核 PASS → V0.3 delta PASS）。**经检索确认，此前不存在任何针对 DEV-TASK-165 的架构评审**（`git ls-files` 与 `docs/开发/评审` 全文检索均无命中），本报告是该对象的第一次独立架构评审。

---

## 3. GitHub 源码基线与 SHA

### 3.1 Step 0 — 重新固定评审对象

执行命令（只读）与输出：

```
$ git ls-remote git@github.com:Idevance/dev-ai-om.git refs/heads/main
ec9a90e380a14d560095233791598e9c96121892	refs/heads/main

$ git -C D:/projects/tmp-review-165/dev-ai-om rev-parse HEAD
ec9a90e380a14d560095233791598e9c96121892

$ git -C D:/projects/tmp-review-165/dev-ai-om ls-tree -r HEAD -- result/DEV-TASK-165/
100644 blob feb45f6bdebdd987c1c7a5870a1f158759f27550	result/DEV-TASK-165/AI-INTERACTION-RUNTIME-DESIGN-V0.1.md
100644 blob 5fb283bad24189d3d5634d505a3d2565e5b547e1	result/DEV-TASK-165/DISPATCH-PROMPT.md
100644 blob e9eb356da9ed72ec7f5d9c01603b562dc599be49	result/DEV-TASK-165/INCREMENTAL-MIGRATION-PLAN-V0.1.md
100644 blob a489fae3577db5a9d1d3488d364c70fed66f9be8	result/DEV-TASK-165/INDEPENDENT-ARCHITECTURE-REVIEW-BRIEF-V0.1.md
100644 blob 7c33640e19e9ad8c2cc1346452438952e072b7b7	result/DEV-TASK-165/OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md
100644 blob e9bb51b2ce26727a2d6fc57986b77338750d72f5	result/DEV-TASK-165/REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md
100644 blob 5662ed4d4e9615373531df71ec9faa7ce0f5ec36	result/DEV-TASK-165/REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md
100644 blob 0617dc04344f5553b679d3b742f77bb4d4cfea44	result/DEV-TASK-165/README.md
```

五个候选 blob 与简报 §2 表格**逐项一致**，远端 main 未移动。**评审对象未被判定为陈旧基线，评审继续。**

### 3.2 依赖的仓库与 SHA

| 仓库 | 分支 | SHA | 备注 |
|---|---|---|---|
| Idevance/dev-ai-om | main | `ec9a90e380a14d560095233791598e9c96121892` | 与远端一致 |
| Idevance/ai-pm | master | `a226774d64a5c0af5de09beeec98c89343aa85c7` | 候选写作基线为 `0c4157df…`，见 §3.3 |
| Idevance/ai-pm-frontend | main | `0d314bfbf97491f30b6f740fa915785c638d4109` | 与候选一致 |
| Idevance/frontend | main | `1943af3de255cc8d052484d6cfa2ec4a38880a7e` | README-only，与候选一致 |
| Idevance/frontend | Draft PR #7 head | `4182394dd457aabf7ac0ce89745a38639c5024da` | 未合并；快照历史较浅 |
| Idevance/pc-platform | main | `5c623372496fa97e7eebe88aea4297ef202d4ab3` | 与候选一致 |
| Idevance/congition | main | `f8b748b2f7d07122db90796da9021b016a9e2cf8` | 修订轮新增快照；仅用于核验候选 §2 的一句描述，见 §0.5a |

### 3.3 新鲜度声明

**ai-pm delta `0c4157df → a226774d`**：`git diff --stat` 为 5 个文件（`apps/pm-api/tests/team_device_credential.rs`、`crates/pm-application/src/run_context.rs`、`run_dispatch/claim.rs`、`run_dispatch/sem_dispatch.rs`、`tests/sem_harness_claim.rs`），全部属于 run-dispatch / SEM harness 认领链与测试。本评审核对的候选论断所依赖的文件（`pm_goal_chat.rs`、`goal_chat/mod.rs`、`orchestration.rs`、`execution.rs`、`ai_interaction_envelope.rs`、`support.rs`、`auth.rs`、`human_attention.rs`）在两个 SHA 上的 blob 相同（例如 `pm_goal_chat.rs` 在两处均为 `5fb714c5…`）。**没有任何候选论断依赖发生变化的文件。**

**dev-ai-om**：候选 Architecture §2 记录的基线是 `main@0fdc6393`，评审简报记录的是 `main@8850ee02`，本评审 HEAD 为 `ec9a90e3`。`0fdc6393..HEAD` 的非 result 变更仅涉及 DEV-TASK-165/167 任务文档、任务索引、状态看板、DEV-决策-029、`frontend-react.md`、`IVP-AI-PM-MCP-001.md`。**DEV-决策-019/020/023/024/025/026、IA V0.2、React V0.2、HCI-01 UI 规范、TB 登记册、协议目录均未变化**，候选结论不受影响。

**dev-ai-om 内引用了三个不同 SHA**（见 R-13）：属记录一致性问题，不影响本次评审对象。

---

## 4. 五份候选文档的精确 SHA

| 文档 | 路径（`result/DEV-TASK-165/`） | 实际评审的 blob SHA |
|---|---|---|
| Architecture | `REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md` | `5662ed4d4e9615373531df71ec9faa7ce0f5ec36` |
| Ecosystem matrix | `REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md` | `e9bb51b2ce26727a2d6fc57986b77338750d72f5` |
| Interaction Runtime | `AI-INTERACTION-RUNTIME-DESIGN-V0.1.md` | `feb45f6bdebdd987c1c7a5870a1f158759f27550` |
| Mapping | `OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md` | `7c33640e19e9ad8c2cc1346452438952e072b7b7` |
| Migration plan | `INCREMENTAL-MIGRATION-PLAN-V0.1.md` | `e9eb356da9ed72ec7f5d9c01603b562dc599be49` |

评审范围文件（非评审对象）：Brief `a489fae3577db5a9d1d3488d364c70fed66f9be8`、DISPATCH-PROMPT `5fb283bad24189d3d5634d505a3d2565e5b547e1`、README `0617dc04344f5553b679d3b742f77bb4d4cfea44`。

---

## 5. 产品与 UX 一致性检查

| 检查问题 | 结论 | 依据与说明 |
|---|---|---|
| 四个产品一级区是否正确 | **正确** | D20-2：四区 Goal-chat / Harness Inbox / Execution / Resources，Product Overview 为默认入口，管理能力下沉 Settings。候选 Architecture §1 性质 1、§3.3、§3.4 一致。但全局层（D25/D26）未承接，见 R-03。 |
| 是否错误引入全局常驻 AI Chat rail | **未引入，方向正确** | Architecture §3.3「Do not add a global Chat rail or permanent Context Panel」。但「不引入」所依据的 DEV-TASK-166 V0.2 仍是候选，且与 Owner 已确认的 V1 基线冲突未披露，见 R-05。 |
| Goal-chat 是否保持 Conversation + Subject Workspace 双区域 | **保持** | Architecture §3.3 末两条、Mapping §5.1 末条；与 HCI-01 UI 规范 §2.1-2.2、DEV-决策-019 D19-1 一致。 |
| Root/Child Subject、Fork 隔离、MainConversation、SourceSubjectId 是否正确 | **领域语义正确，契约承接不足** | 源码确认：fork 不复制正文、不自动切换（`mod.rs` L479-483）；可见性为递归 lineage（L619-652、L699-737）；`select_subject` 不受在途执行阻止（L565-609），执行绑定 `source_subject_id`（L1004-1008）。两点补充：`ExecutionView`/`MessageView` 不暴露 `source_subject_id`（L133-155），客户端须以提交消息的 `subject_id` 绑定；承载「LLM 提议创建 Subject」的 `subject_suggestions` 契约缺失（R-01），Root 确认无 REST 入口（R-08）。 |
| Subject 创建与切换是否遵循用户确认规则 | **规则表述正确** | Mapping §5.1：「Subject creation requires explicit user confirmation; successful creation then asks whether to switch」；与 HCI-01 §5.3-5.4 及后端 fork/select 行为一致。 |
| 深链 | **不足** | 路由无 Product 标识、无 Inbox item / Task / Run detail 路由形态定义（R-03）。 |
| 移动端 | **原则性表述，方向正确** | Architecture §3.3「single-column experience with drawer/tab/page navigation」与 React V0.2 §3 响应式一致。 |
| 可访问性 | **原则性表述，方向正确** | Architecture §7 末条、选型矩阵 React Aria 理由。 |
| 状态 | **原则性表述，方向正确** | Runtime §10 错误表、Migration Phase 3 状态清单。 |
| i18n / 主题 | **缺失** | 见 R-06。 |

---

## 6. API 和领域模型正确性检查

以下六个问题全部**从 ai-pm 源码**回答（而非从设计文档）。

### 6.1 六个重点确认问题

**Q1. 是否存在 Goal-chat 专用的 SSE/WebSocket 生成订阅？——不存在。**
`pm_goal_chat.rs` `router()`（L558-659）共 26 条路由，路径中无 `stream` / `subscribe` / `events`。`apps/pm-api/src` 全目录 `text/event-stream` / `Sse` / `KeepAlive` 仅出现在 `audit_stream.rs`；`WebSocketUpgrade` 零命中。唯一的 SSE 路由是 `routes.rs` L409 的 `/v1/pm/events/stream`。候选 Runtime §2 第 5 条的陈述正确。

**Q2. 是否存在单代取消 API？——不存在。**
路由表中与取消相关的只有 `POST /v1/pm/goal-chats/{goal_chat_id}/cancel`（L638-641）；不存在任何 `.../executions/...` 路径；`grep "goal_chat\.execution" apps/pm-api/src` 零命中；`ExecutionView.id` 只在提交响应中返回，没有任何端点以它为输入。候选 Runtime §9 的陈述正确。

**Q3. 是否把 GoalChat 生命周期取消等同于生成取消？——候选没有混淆，区分正确。**
`execution.rs` L570-588 `terminalize_for_goal_chat` 把该 Goal-chat **全部** `queued`/`running` 的 execution 置为 `cancelled`，这是聚合级操作。候选 A-02 与 Runtime §9 明确「GoalChat lifecycle cancel is a separate domain action」「Do not label it Stop generating」。

**Q4. 是否把全局审计 SSE 误当 Goal-chat 实时流？——候选没有混淆。**
Architecture §6：「The audit SSE endpoint is a separate audit feed, not a substitute」；Runtime §2 第 6 条同。需补充的是该端点以 `?access_token=` 查询参数接受令牌（`auth.rs` L746-756，仅此路径），见 R-17。

**Q5. 是否把 Human Attention 可见性误当回复权限？——候选没有混淆。**
`human_attention.rs` L11-17：回复链复用 `POST /v1/pm/interactions/{id}/responses`，「本模块不提供任何回复端点」，`needs_approval` 卡片「可见 ≠ 该 caller 可回复」（治理级门 403）。`HumanAttentionItem` 没有任何 `can_*` 能力标志。候选 Architecture §3.4 Inbox 行、Mapping §5.2 的表述正确。但 V0.3 契约与 DEV-REVIEW-145 MINOR-1 移交给前端的呈现职责未承接，见 R-09。

**Q6. Task / Run / waiting / delivery / acceptance 状态是否保持区分？——是。**
候选 Mapping §5.2：「Task status, Run status, waiting, Agent state, delivery state and acceptance are distinct」「delivery_state=delivered is not equivalent to Task accepted/completed」。与 IA V0.2 §4.3、React V0.2 §7 一致，未发现合并为单一状态之处。需注意 Goal-chat 自己还有一个独立的 `goal_chat.execution.status`（`queued`/`running`/`completed`/`failed`/`cancelled`），候选 Runtime 的 `RuntimePhase` 没有把它类型化，见 R-02、R-13。

### 6.2 八类 Response Envelope

| 核对点 | 结果 |
|---|---|
| 八类白名单与必填字段 | 候选 Runtime §6 表与 `ai_interaction_envelope.rs` L36-45、L153-179 **逐项一致**。 |
| 载体与作用域 | 候选称「Envelope is stored in message metadata under envelope; it is message-scoped」。源码 L5-6：「信封落在 `ai.conversation_message.metadata` 的 `envelope` 键下」——属**旧 `ai_conversations` 域**。 |
| 生产点 | 非测试引用仅 `ai_interactions.rs` L223、`conversation_router.rs` L737（一张固定的 `informational` 交接通知卡）、`lib.rs` L8 与定义模块本身。`goal_chat/*` 与 `pm_goal_chat.rs` **零引用**。 |
| Goal-chat 实际结构 | `orchestration.rs` L460-462：`content: envelope.reply`，`metadata: {"goal_chat_envelope": envelope.structured}`。键为 `goal_proposals`、`subject_suggestions`、`output_drafts`、`discovery_query`（L41-50；`retain_action` 与 `workspace_digest` 在 L147-150 被剥离，分别落 Output 与 cognition digest）。 |
| 写回端点的门控（修订轮） | 唯一作用于八类信封的端点 `POST /v1/pm/projects/{project_id}/conversations/{conversation_id}/messages/{message_id}/interaction`（`ai_conversations.rs` L128-131、L207-236）只调用 `require_project_visible`，其所在文件不在 `require_human_decision_context` 的调用点清单内；服务层校验为会话属主匹配（`ai_interactions.rs` L195-215），无人类身份校验。详见 R-20。 |

**结论**：八类信封的映射本身准确，但被放进了错误的适用域，Goal-chat 真正的结构化契约整体缺失（R-01）；其写回端点的实际门控也弱于候选所述（R-20）。

### 6.3 身份、OwnerScope、权限、审计

- pm-api 只接受 Bearer JWT（`auth.rs` L1-6、L767-778），没有 cookie/session 处理。租户来自 token 的 `tid`。
- Goal-chat 所有入口先过 `is_active_human`（`mod.rs` L214-226，403 `goal_chat_requires_active_human_principal`），再按 OwnerScope 精确授权：Project → `require_project_member`；Product → 仅交互人类 + Product 成员（L237-299）。不可访问统一 404。
- 正式人工决策统一通道门 `require_human_decision_context`（`support.rs` L106-133）：`auth_mode` 须为 `interactive`/`off`，且 `core.principal.kind = 'human'`。**凡调用该门的端点**，AI 主体无法通过；Goal-chat 各入口另经 `is_active_human`（`mod.rs` L214-226、L237-247、L303-324）。候选 §5、Runtime §7 的原则与这些端点相符。
- **上一条不普适（修订轮收窄）**：统一通道门的调用点清单不含 `ai_conversations.rs`。八类 Envelope 的唯一写回端点只过 Project 可见性与会话属主匹配，不校验人类身份；`auth_mode = "api_key"` 的主体（`auth.rs` L130-153）可经 `resolve_principal`（L342-401，只拒绝 service 与跨租户令牌）到达。该写回「不做业务生效（recorded ≠ 生效）」（`ai_interactions.rs` L12-17），不改动业务对象；但记录会经 `GET .../interactions` 作为 Actions / History 的「权威读源」展示（`apps/pm-api/src/ai_context_items.rs` L240-242）。见 R-20。
- 统一通道门调用点清单（`grep -rln require_human_decision_context apps/pm-api/src`，15 个文件）：`documents.rs`、`human_consultations.rs`、`issue_risk.rs`、`pm_cognition.rs`、`pm_designs.rs`、`pm_external_commits.rs`、`pm_interactions.rs`、`pm_plans.rs`、`pm_requirements.rs`、`pm_reviews.rs`、`pm_runs.rs`、`pm_writes.rs`、`viz_handlers.rs`，以及装配与定义点 `routes.rs`、`support.rs`。本评审只核实了信封写回端点；清单之外的其他写端点是否属于「正式人工决策」未逐一评估。
- 审计：`governance.audit_log.project_id uuid NOT NULL`（`0001_baseline.sql` L2505）；`goal_chat` 模块与 `pm_goal_chat.rs` 中 `audit` 零命中。Goal-chat 的受保护写操作（Goal 确认、Output retain、Domain Object activate、handoff）当前**不产生审计行**（R-15）。

### 6.4 当前 Project Knowledge / Cognition / Project Goal 与未来 KB/PC/ProjC

候选区分正确。当前读面全部是 ai-pm 内嵌模块且**全部按 `project_id` 收口**：`GET /v1/pm/documents?project_id=`、`GET /v1/pm/projects/{project_id}/cognition`、`GET /v1/pm/projects/{project_id}/goal`；全仓无任何 `products/{product_id}/documents|cognition|knowledge|goal` 路由。协议目录明确「三个认知服务本体与任何服务端点均尚未实现」。候选未把前者说成后者。不足之处是未说明 Product 区域内如何选择 Project（R-12）。术语使用合规，未出现以 PC 指代项目认知。

---

## 7. Interaction Runtime 检查

### 7.1 逐项评估

| 主题 | 评估 | 依据 |
|---|---|---|
| 消息生命周期 | 服务端事实清楚：用户消息与 `queued` execution 同事务落库（`mod.rs` L976-1019）；team_reply 在完成时一次 INSERT（`execution.rs` L432）。消息种类只有 `user` 与 `team_reply`。候选 Runtime §3 的「Server facts / Client facts / Unknown facts」三分正确。 | 已核实 |
| 幂等提交 | 候选 §4.1 九步与源码一致：`client_submission_id` 为幂等键，同绑定重放 200，绑定不一致 409，超时只能以同键同载荷重试。 | 已核实，正确 |
| 超时与未知结果 | 候选规定「Outcome may be unknown; retry only with same idempotency key」。正确。 | 正确 |
| 重试与消息恢复 | 候选 §4.3 只规定「route entry / browser resume 时重载」，**没有定义回复完成检测**。见 7.2。 | 不足（R-02） |
| 顺序 | 候选：「Message ordering is based on backend sequence, not client arrival time」。源码 `sequence` 只由持锁事务分配。 | 正确 |
| Subject 隔离 | 候选：「Client must not load sibling Subject messages and filter them locally」。源码可见性由服务端 lineage 解析。 | 正确 |
| Fork 历史隔离 | 同上。 | 正确 |
| Execution 归属（SourceSubjectId） | 候选：「Execution keeps the original SourceSubjectId/context even if the user switches Subject」。源码允许在执行期间切换 Subject，执行绑定 `source_subject_id`。 | 正确；DTO 未暴露该字段，见 §5 |
| 迟到响应 | 候选 §4.2 第 4 条、§8 末条：迟到结果只更新原 Subject 缓存，不替换当前选中 Subject。 | 正确 |
| 重连 | 候选：不重放非幂等写、不轮询「发明的」端点。前半正确；后半措辞掩盖了既有读端点可轮询的事实。 | 不足（R-02） |
| Envelope 渲染 | 八类 fail-closed 规则正确，但适用域错、真实契约缺失。 | 不足（R-01） |
| Tool Calling | 后端不存在任何 tool call 读面。候选「viewer of server-owned tool activity」「UI must never execute a tool because a message body contains tool-call-like text」正确且保守。 | 正确 |
| Human Gate | 原则完整：服务端权威、不乐观显示成功、失败/未知写结果保持 pending。未落到 Goal-chat 具体流程（Goal 确认、Output retain）。另：候选把八类 Envelope 的 accept / reject / defer / decision 当作后端会评估人类角色的受保护动作，而其唯一写回端点并不做此评估（修订轮补充）。 | 原则正确，落地不足（R-01）；对八类信封写回的表述过宽（R-20） |
| 未知版本/畸形载荷 fail-closed | 候选 Runtime §6、§10 的规则正确。 | 正确 |

### 7.2 REST-first 对 1.0 Alpha 是否充分

**判断：作为传输选择是可行且与后端现实一致的，但候选没有把它做成一个可实施的 Alpha 设计。**

后端事实决定了 Alpha 本来就不存在流：`orchestration.rs` L4-5「单一团队回复 = 单次 LLM 调用」，模型端口 `TeamReplyModel::complete` 返回一个完整的 `String`（L61-67）。因此「不做 token streaming」不是降级，而是如实。

真正的问题在于候选对以下四件事保持沉默或措辞失当，而它们直接决定用户看到什么：

1. **回复何时出现。** 既有 Vue 实现（`GoalChatWorkbenchView.vue` L155-177）已经给出 REST-first 的答案：有在途提交时每 2500ms 重读既有读端点，并以「服务端消息集出现本次提交之后的 `team_reply`」作为完成事实。候选既未采纳也未否决这一做法，只写了「do not poll an invented endpoint」并轮询列为「待后端提供」。消息游标端点是既有端点，不是发明的端点。按候选字面实现，用户发完消息后**必须刷新或重新进入**才能看到回复。
2. **失败不可见。** 执行失败只更新 execution 行（`execution.rs` L539-547），不写任何消息行（全仓 `INSERT INTO goal_chat.message` 仅两处）。只读消息面的客户端**永远无法区分「仍在等待」与「已失败」**。
3. **同 Subject 串行。** 源码 L950-963：该 Subject 已有 `queued`/`running` 执行时，新提交返回 `Conflict("goal_chat_conflict")`；而幂等绑定不一致（L936）与指纹规范化失败（L876）返回**同一个**错误，且错误体只有 `{message}`。候选 §4.1 第 7 步把它一律当作「idempotency conflict」处理，§11 第 7 条还把「执行期间能否追加消息」列为待澄清——源码已明确回答为不能。
4. **刷新后的在途状态。** 执行状态只在提交响应中返回；`MessageView` 无状态字段。刷新后客户端无法得知当前 Subject 是否仍有活动执行，用户再次发送会得到上述 409。

**Alpha 必须显式降级的体验（具体表述）：**

- **发送后**：用户消息立即出现，界面显示中性「已提交 / 等待回复」；无流式、无进度、无工具活动。
- **回复出现**：取决于是否对消息游标做条件轮询。采纳则回复在完成后的一个轮询周期内出现；不采纳则需手动刷新。
- **执行失败**：用户看到的是「等待回复」长期不结束，没有任何失败提示；恢复路径只能由用户再次尝试，而是否被 409 拒绝本身就是「是否仍在执行」的唯一信号。
- **刷新 / 重连**：历史可从服务端完整重建；在途提交的本地状态丢失；对「最后一条是用户消息且其后没有 team_reply」的情形只能显示中性未知态，不得推断完成或失败。
- **同 Subject**：执行期间不能发送第二条消息；可以切换 Subject，回复仍归属原 Subject。
- **部署前提**：worker 的 Goal-chat 执行循环缺省关闭（`AI_PM_GOAL_CHAT_EXECUTION` 未配置即 off），此时所有提交永远停在 `queued`。部署值无法从源码得知，候选应把该前提登记为上线依赖。

**结论**：REST-first 足以支撑 Alpha 的**传输**，前提是候选补齐 R-02 所列的五项内容，并把上述降级体验作为需 Owner 接受的 Alpha 约束显式呈报。

---

## 8. 安全与权限检查

| 检查点 | 结论 | 说明 |
|---|---|---|
| default deny | **成立** | Architecture §5：「Unknown write operations, unknown event types and malformed Envelope payloads fail closed」。 |
| 服务端权威 | **成立** | 「UI visibility/disabled state is not a security boundary」。与后端门结构一致。 |
| AI 不得批准自己的受保护提议 | **成立；对八类 Envelope 写回不成立（修订轮收窄）** | 候选的前端原则正确。在调用统一人工决策门的端点与 Goal-chat 入口上，后端（`interactive` + `kind='human'`）使 AI 主体无法通过。八类 Envelope 的写回端点不在其列：只校验 Project 可见性与会话属主，API Key 主体可对自有会话的信封记录 accept / decision；该记录不做业务生效，却会作为权威交互记录展示。见 R-20。 |
| Human Gate 不可绕过 | **对受统一通道门保护的端点成立；并非对所有写端点成立（修订轮收窄）** | 候选要求受保护动作调用精确后端端点、以服务端结果为准、不乐观显示。统一通道门覆盖 `support.rs` L85-90 所列的正式人工决策入口；八类 Envelope 写回不在其中。候选不得把该写回描述为经后端人类角色评估的 Human Gate 动作。见 R-20。 |
| 令牌与敏感数据存储 | **不成立（自相矛盾）** | 候选三处规定「绝不把凭据持久化到浏览器存储」，而 pm-api 只接受 Bearer、现有唯一会话模型把 access/refresh token 存在 localStorage。见 R-04。 |
| 多 Project / 多 OwnerScope 缓存隔离 | **部分成立** | 候选要求缓存键含 tenant 与领域标识、按 GoalChat + Subject 划分运行时实例、登出/切租户清缓存。但 Product 标识不在路由中，跨 Product 切换时的键与状态清理无法从设计推出。见 R-03。 |
| 不可信 Envelope / Tool Call 内容 | **原则成立，契约缺失** | 「Tool-call text does not authorize a tool invocation」正确。Goal-chat 实际到达客户端的是**未经 schema 校验、原样入 metadata 的 LLM JSON**（`orchestration.rs` L114），候选未识别该不可信输入面。见 R-01。 |
| Standalone 与 Connected 隔离 | **成立** | 状态表单列「Explicit simulation namespace … never mixed with Connected cache」；迁移计划 Phase 2 明确不先建通用模拟引擎。 |
| 操作审计 | **原则成立，事实缺口** | 候选称审计归后端。Goal-chat 写面当前不产生审计行。见 R-15。 |

---

## 9. 技术选型评估

### 9.1 逐项独立评估

| 技术 | 评估 | 与候选的差异 |
|---|---|---|
| React + TypeScript | Owner 已定。`react` 19.3.1、`typescript` 7.1.2 均为当前 latest；PR #7 lockfile 单份 react，无重复副本。 | 无 |
| Vite | 认同。应用是已登录的工作台，无 SEO/SSR 诉求；SSR 会引入服务端部署与鉴权复杂度。`vite` engines `^20.19.0 \|\| >=22.12.0` 与 PR #7 声明的 `^22.12.0 \|\| >=24.0.0` 相容。 | 无 |
| React Router | 认同继续使用。`react-router` 8.5.5 peer `react >=19.2.7` 满足。候选关于 TanStack Router「typed search 更强但不值得现在切换」的权衡合理。**但路由模型本身有缺口**（R-03），这是设计问题而非库选型问题。 | 库选型无异议 |
| TanStack Query | 认同在首个 API 切片时引入。peer `react ^18 \|\| ^19` 满足。候选对键设计与登出清缓存的要求正确。 | 无 |
| React Aria Components | 认同作为单一原语层。`react-aria-components` 1.23.0 peer 覆盖 React 19。「use selectively、不引入整套设计系统」合理。 | 无 |
| Vditor | 有条件认同，但候选对义务与用途的表述需修正（R-16）。该条目为 `optional`（DEV-决策-018 D18-5），无复用强制。运行时以 `<script src>` 动态加载解析引擎、默认 CDN 指向 unpkg，依赖资产同步脚本——候选把复用条件设为「资产/CSP/XSS 验证通过」是对的。 | 表述需修正 |
| Vitest + Testing Library | 认同。`vitest` 5.1.2 peer `vite ^8` 满足；`@testing-library/react` 16.3.3 peer React 19。 | 无 |
| Playwright | 认同在首个真实工作流时添加。`@playwright/test` 1.66.1，engines `node >=20`。 | 无 |
| Zod | 认同「仅用于不可信边界的运行时校验、不充当第二 DTO 权威」。需注意后端目前**不存在**可生成的 AI-PM DTO 契约（见 9.3）。 | 无实质差异 |
| 是否需要全局状态管理器 | **不需要**，候选理由成立。但「无跨 feature 客户端状态需求」这一前提依赖 Shell 结论（R-05）与运行时宿主（R-14）。 | 前提需补 |
| 是否需要 AI SDK | **不需要**，候选理由成立。后端没有可被 SDK 假定的传输；运行时应自有规范化事件模型。 | 无 |

### 9.2 版本核验表

「live」列为 2026-12-26 通过 `https://registry.npmjs.org/<package>/latest` 观测到的 `latest`。

| 包 | 候选声明 | PR #7 lockfile | live（今日观测） | 来源 | 备注 |
|---|---|---|---|---|---|
| `react` | 19.3.1 | 19.3.1 | 19.3.1 | registry `/latest` | 一致 |
| `typescript` | 7.1.2 | 7.1.2 | 7.1.2 | registry `/latest` | 一致 |
| `vite` | 8.4.6 | 8.4.6 | 8.4.6 | registry `/latest`；`vite.dev/releases` | 一致；发布页写明「Regular patches are released for vite@8.4」 |
| `@vitejs/plugin-react` | 6.4.0 | 6.4.0 | 6.4.0 | registry `/latest` | 一致；peer `vite ^8.0.0` 满足 |
| `react-router` | 8.5.5 | 8.5.5 | 8.5.5 | registry `/latest`；`reactrouter.com/changelog` | 一致；changelog 记 8.5.5 日期 2026-12-16 |
| `@tanstack/react-query` | 5.108.10 | 未引入 | 5.108.10 | registry `/latest` | 一致 |
| `react-aria-components` | 1.23.0 | 未引入 | 1.23.0 | registry `/latest` | 版本一致；**发布日期 2026-12-02 未能核验** |
| `zod` | 4.6.7 | 未引入 | 4.6.7 | registry `/latest` | 一致 |
| `vditor` | 4.0.1 | 未引入 | 4.0.1 | registry `/latest` | 一致 |
| `vitest` | 5.1.2 | 5.1.2 | 5.1.2 | registry `/latest` | 一致 |
| `@testing-library/react` | 16.3.3 | 16.3.3 | 16.3.3 | registry `/latest` | 一致 |
| `@playwright/test` | 1.66.1 | 未引入 | 1.66.1 | registry `/latest` | 一致 |
| `@biomejs/biome` | 2.6.12 | 2.6.12 | 2.6.12 | registry `/latest` | 一致 |

13 项版本号全部核实一致。除 React Aria 的日期外，候选关于维护状态的两条陈述（React Router 更新日期、Vite 8.4 补丁支持）也已核实。

### 9.3 契约生成的现实

候选 Architecture §4「The API adapter maps to backend-owned generated contracts」与 §3.2「`shared/contracts/` generated/backend-owned artifacts only」预设了可生成的 AI-PM DTO 契约。实际情况：`@idevance/contracts` 只包含 `ErrorCode`、`PermissionCode` 的生成产物与 audit/config/file 三个平台 SDK 客户端，**没有任何 AI-PM DTO 类型**；`IVP-AI-PM-HTTP-001` 状态为「full route-level extraction pending」。在生成管线建立之前，React 适配层只能依据源码手写类型，这些类型的归属与校验方式需要候选明确（R-10）。

---

## 10. 共享能力复用检查

| 条目 | 目录状态（已亲自核实） | 候选处理 | 评估 |
|---|---|---|---|
| TB-015 详情独立寻址 | 登记册 L114-121，Approved | Architecture §3.3 引用；迁移计划 Phase 2、Phase 6 引用 | 原则正确。但 Product 标识不在 URL，TB-015 的判定方法「同事拿到 URL 能否直接到达该详情并理解上下文」无法满足（R-03）。 |
| TB-016 先查目录再实现 | 登记册 L123-130，Approved | 选型矩阵 §5 列出 11 条相关条目 | 11 条的约束级别与状态引用准确。 |
| `cap-e0729d5b` user-label | `prefer_reuse` / `available`，条目明言「必须复用」；实现为 Vue SFC，入参为 pm `principal_id` | 不另造解析器；向能力所有者申请跨框架复用路径；无权威姓名提示时不编造 | **合规**。与 TB-016 及 D18-4 处置一致。 |
| `cap-6d5f41aa` Vditor | `optional` / `available`；「不附复用强制」 | 「Reuse optional capability」「Reuse it lazily」；不适用时「seek the catalog/Owner-approved alternative」 | 方向可行，措辞超出 optional 条目的义务（R-16）。 |
| `cap-90d6c534` protocol-first | `mandatory` / `available`（TB-006） | Architecture §4 引用 | 原则正确。具体动作缺失：`IVP-AI-PM-HTTP-001` 登记的消费者只有 `Idevance/ai-pm-frontend`，`Idevance/frontend` 作为新消费者尚未登记（R-11）。 |

**Vditor 复用的可靠性**：Vue 仓库只在 `MarkdownEditor.vue` 与 `MarkdownViewer.vue` 两处使用，服务于**可信文档**的编辑与呈现。React 侧的主要需求是 Goal-chat 中**不可信 LLM 输出**的只读渲染，这是不同用途，XSS 面与权重考量都不同。

**重复构建风险**：Vditor 的资产同步脚本是 Vue 仓库的构建步骤；React 若复用需复制一份或抽成共享包。`@idevance/http` / `@idevance/contracts` 目前是 Vue monorepo 的 workspace 包，React 获取它们的渠道（发布到私有 registry / 抽取到独立仓库）候选未决。这两项都不阻塞架构接受，但应在 Phase 2 前决断（R-16、R-11）。

---

## 11. 渐进迁移检查

| 检查点 | 评估 |
|---|---|
| Vue / React 并行策略 | **成立**。迁移计划 §1：并行、按切片、不整体替换、不共享可变状态、不提前切流。 |
| 路由切换边界 | **不成立**。没有旧→新路由清单或映射。as-built Vue 有 `/project/*`（路由 58 条）、`/products/*`（9 条）、`/settings`、`/onboarding`、`/admin`、`/goal-chat`、`/feeds` 等路由族；React 候选只有 6 条无 Product 段的路由。Phase 7「deep links and external links are mapped」与退役条件「every production-used route has a React replacement」缺少可对照的清单（R-03、R-19）。 |
| API 兼容 | **成立**。两端消费同一后端。错误体形状异构需在适配层处理（R-10）。 |
| 用户数据与会话连续性 | **不成立**。候选一边禁止浏览器存储凭据，一边声称沿用同一会话模型；并行部署形态（同源不同路径 / 不同源）对会话的影响未分析（R-04）。 |
| 回滚 | **成立**。只读切片撤路由即可；写切片先停写、以幂等键与权威读对账；不双写；回滚不等于回滚后端状态或绕过 Human Gate。 |
| 生产监控 | **不成立**。候选把「telemetry and support/runbooks are ready」「monitoring shows stable operation」列为切换与退役条件，却没有任何遥测/诊断设计（R-07）。 |
| Vue 退役条件 | **表述成立**，但依赖缺失的路由清单。 |
| 过早切换生产入口的风险 | **未发现**。候选与 PR #7 均明确不合并、不部署、不改生产路由。PR #7 的 CI 在 `feat/**` push 上运行属正常分支 CI。 |

---

## 12. 第一条垂直切片评估

**独立判断：以只读 Human Attention Inbox 作为第一条真实 API 切片是一个合理且低风险的「连接基础」证明，但候选高估了它的自足性，并低估了两项前置依赖。**

**为什么合适**

- 端点已存在且已独立评审通过：`GET /v1/pm/products/{product_id}/human-attention` 与 `GET /v1/pm/human-attention`，纯派生只读、零副作用。
- 状态密度高：键集游标分页、`truncated`、`generated_at`、可空的 `deadline_at`、三种 `item_type`、六种 `reason_class`、非 TrustedHuman 通道 404、非法枚举 400。足以检验错误映射与诚实状态。
- 不触碰 Goal-chat 缺失的传输契约，不触发任何外部副作用或 Human Gate 写操作。

**它能证明的架构能力**：API 适配层边界、服务端状态缓存与键隔离、URL 筛选/游标状态、按 HTTP 状态与 message 的错误映射、诚实空态/失败态。

**它不能证明的风险**：写路径与幂等、Human Gate、Goal-chat 运行时、结构化响应渲染、Subject 隔离、迟到响应、令牌刷新与会话失效的端到端行为。候选自己的表述（「without inventing the missing Goal-chat streaming protocol or triggering external side effects」）是诚实的，没有夸大。

**候选低估的两项前置依赖**

1. **Product 上下文与全局层。** Product 级端点需要 `product_id`；用户如何到达某个 Product（产品清单、Product 标识在 URL 中）在架构中未定义（R-03）。
2. **认证/会话。** 这是 Connected 模式的真正阻塞点，且牵涉私有 `iam-services` SDK 与 CI 的 registry 现实（R-04）。

**候选遗漏的承接项**：V0.3 契约把多项呈现职责明确交给前端（卡片归并、倒计时派生、过期判定、`needs_approval` 的 403 容错），D20-6 把「120s 介入 deadline 为 Inbox 一级元素」定为设计约束。Phase 3 的描述没有逐条承接（R-09）。

**是否存在更好的替代切片**

- 只读 Execution 或只读 Goal-chat 历史都能证明类似的连接基础，但状态密度不如 Inbox，且 Goal-chat 会过早引入 R-01/R-02 的未决问题。**不构成更优替代。**
- 值得考虑的调整是把「连接基础证明」与「最小写路径证明」分开排期：Inbox 只读切片之后、Goal-chat 之前，安排一个带幂等键与角色门（403）的最小写切片，以证明 Human Gate 与幂等设计，而不是把这两项一直推迟到 Phase 5。

**结论**：切片选择可保留，但应在架构中写明上述依赖与承接项，并明确它是「连接基础证明」而非「用户价值交付」——Vue 侧该读面与回复链路已上线，React 只读 Inbox 在并行期是只看不做的死胡同（R-19）。

---

## 13. 跨文档一致性检查

| 核对项 | 结果 |
|---|---|
| 路由 | Architecture §3.3、迁移计划 Phase 1/3、PR #7 三处一致（均为 6 条扁平路由），但一致地缺失 Product 标识与全局层（R-03）。 |
| 状态所有权 | Architecture §3.5 与选型矩阵 §3.3、§3.5 一致。运行时状态的宿主未定义（R-14）。 |
| 术语 | PC / ProjC 使用合规。 |
| 阶段 / 切片顺序 | Architecture §8 与迁移计划 Phase 0-7、§5 序列表一致（「Protected actions」在 Phase 5 内，在序列表中单列为第 6 步，属粒度差异，不矛盾）。 |
| 版本 | 选型矩阵与 PR #7 一致，见 §9.2。 |
| PR 编号 | **不一致**：Mapping §8 写「PR #6」，其余文档写「PR #7」（R-13）。 |
| 对任务契约 | AC-164-01…09 的主体内容有对应；交付物 6（Implementation Task Breakdown）、7（事实/推荐/假设/未知/待决分离）、§2.6 的仓库基线建议不完整（R-11）。 |
| 对 DEV-决策-020/023/024 | 四区、Overview 默认、Resources 只读、聚合读契约、Goal-chat 入口上下文派生均已承接。 |
| 对 DEV-决策-025/026 | **既未反映也未标记**。五份文档对「介入收件箱 / Interventions / DEV-决策-025 / DEV-决策-026 / 全局层 / `/projects` / `/products`」零命中（R-03）。 |
| 对 DEV-决策-019 | **未引用**。D19-1、D19-2 与本候选直接相关（R-08）。 |
| 对 Owner 已确认 V1 Shell 基线 | 被宣称「superseded」，无决策依据（R-05）。 |
| 引用 provenance | 候选 Architecture §11 列出的 ai-pm 三个 blob、ai-pm-frontend 三个 blob、`package.json` blob **全部解析到同名文件**。注意「execution read blob `9362a362…`」实为 `apps/pm-api/src/pm_execution.rs`（Task/Run 执行域路由），不是 Goal-chat 执行读面（R-13）。 |
| dev-ai-om 基线 | 候选记 `0fdc6393`、简报记 `8850ee02`、实际评审 `ec9a90e3`；三者之间相关文档未变化（R-13）。 |

---

## 14. Findings 明细

证据路径使用 §0 定义的 permalink 前缀缩写；候选文档行号对应 §4 所列 blob。中文路径在 URL 中需按需百分号编码。

R-20 为修订轮新增的 finding。按「不重新编号 R-01…R-19」的约束，它追加在清单末尾，严重度为 MINOR，因而不按严重度顺序排列。

### R-01 — MAJOR — Goal-chat 结构化响应契约错配：按八类 `InteractionEnvelope` 设计，实际载荷是 `goal_chat_envelope`

1. **Finding ID**：R-01
2. **Severity**：MAJOR
3. **涉及文件和具体章节**：
   - [AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) §6 L122-144（「Envelope is stored in message metadata under envelope」、八类渲染表）、§1 L17
   - [REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §6 L137、§10 验收标准 5
   - [OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md](OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md) §5.1 L83-89
4. **权威证据及其 SHA/路径**（`Idevance/ai-pm` @ `a226774d64a5c0af5de09beeec98c89343aa85c7`）：
   - `crates/pm-application/src/goal_chat/orchestration.rs` L460-462：`content: envelope.reply,` / `metadata: serde_json::json!({ "goal_chat_envelope": envelope.structured }),`
   - 同文件 L9-10：「模型按固定 JSON schema 返回 reply + 结构化提案（Goal/Subject 建议、Output 草稿、retain_action、workspace_digest）」；L41-50 定义键 `goal_proposals`、`subject_suggestions`、`output_drafts`、`retain_action`、`discovery_query`、`workspace_digest`；L114：「除 reply 外的原始结构（提案/建议/草稿原样进 metadata，供 UI 呈现）」；L123-124：解析失败「fail-open」为纯文本
   - `crates/pm-application/src/ai_interaction_envelope.rs` L5：「信封落在 `ai.conversation_message.metadata` 的 `envelope` 键下」；L36-45 八类白名单
   - `crates/pm-application/src/conversation_router.rs` L737-739：唯一生产点，`kind: "informational"`
   - 全仓 grep：`ai_interaction_envelope|InteractionEnvelope|validate_metadata_envelope` 非测试引用仅 `ai_interactions.rs:223`、`conversation_router.rs:737`、`lib.rs:8` 与定义模块；`goal_chat/*` 与 `pm_goal_chat.rs` 零命中
   - 候选五份文档 grep `goal_chat_envelope|TeamEnvelope|retain_action|cognition_digest|structured`：零命中
   - 任务契约 §2.3 第 5 项要求覆盖「Proposal、Question、Decision、Artifact、Action Request、Execution Result 等结构化结果」
5. **问题原因**：候选把任务契约所称「兼容输入」的八类信封直接当成了 Goal-chat 的结构化响应契约，未核对 Goal-chat 模块实际持久化的 metadata 键。八类信封属于任务明令不得复用语义的旧 `ai_conversations` 域。
6. **对产品或实现的实际影响**：按候选实现，Goal-chat 的 Envelope 渲染器永远不会被触发（Goal-chat 消息没有 `metadata.envelope`）；而真正到达客户端的三类提案没有任何渲染与确认流程设计——`goal_proposals`（→ Goal 创建与确认，Goal Header 的触发事实）、`subject_suggestions`（→ HCI-01 的「LLM 提议、用户确认创建、再询问是否切换」流程）、`output_drafts`。这些是 Alpha Goal-chat 的核心交互，缺失将直接导致 Phase 4 返工。该 JSON 是未经 schema 校验的 LLM 输出，属于未被识别的不可信输入面。
7. **必须采取的修复措施**：
   - 在 Runtime §6 与 Architecture §6 区分两个契约：八类 `InteractionEnvelope` 标明其所属域与在 React 范围内是否消费（若 React 不承载旧 AI Conversation，则移出 Goal-chat 运行时，作为兼容输入附录保留）；新增 Goal-chat 实际契约 `metadata.goal_chat_envelope`。
   - 为 `goal_chat_envelope` 定义版本化的应用侧解析与投影：`reply`、`goal_proposals`、`subject_suggestions`、`output_drafts`、`discovery_query`，逐项给出渲染方式、fail-closed 校验（非 JSON / 缺键 / 类型错误 → 仅纯文本）与对应的人类确认动作及服务端端点（Goal：`POST /goals`、`POST /goals/{id}/confirm`；Subject：`POST /subjects`、`POST /subjects/{id}/select`；Output：`POST /outputs`、`POST /outputs/{id}/retain`），全部遵守 Human Gate 规则。
   - 说明 `retain_action` 与 `workspace_digest` 不在消息 metadata 中（服务端已剥离），Workspace 经 `GET .../workspace` 与 `GET .../cognition` 读取。
   - 把「LLM 产出的 JSON 为不可信输入，仅作展示，任何动作须显式用户操作」写入 Architecture §5。
8. **是否影响架构接受**：是。修订后需独立复核。

### R-02 — MAJOR — REST-first 运行时缺少显式 Alpha 设计：完成检测未定义、失败不可见、409 一码多义、刷新后在途状态丢失

1. **Finding ID**：R-02
2. **Severity**：MAJOR
3. **涉及文件和具体章节**：
   - [AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) §4.1 第 7 步 L86、§4.3 L99-108（L106「do not poll an invented endpoint」）、§11 L194-200（第 1、2、7 项）、§3 L46-67
   - [REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §9 A-01、A-02
4. **权威证据及其 SHA/路径**：
   - `Idevance/ai-pm` @ `a226774d…` `crates/pm-application/src/goal_chat/mod.rs` L815-816：「非 replay 提交时该 Subject 已有 queued/running Execution → Conflict（同 Subject 串行交互）」；L950-963 返回 `GoalChatError::Conflict("goal_chat_conflict")`；L936（幂等绑定不一致）与 L876（指纹规范化失败）返回同一错误
   - 同仓库 `apps/pm-api/src/support.rs` L3：「错误体刻意只带 `{message}` 不带 code」
   - 同仓库 `crates/pm-application/src/goal_chat/execution.rs` L539-547：终态失败只更新 execution 行；全仓 `INSERT INTO goal_chat.message` 仅 `mod.rs:980` 与 `execution.rs:432`
   - 同仓库 `crates/pm-application/src/goal_chat/mod.rs` L133-155：`MessageView` 无状态字段，`ExecutionView` 只在提交响应中返回；`grep "goal_chat\.execution" apps/pm-api/src` 零命中
   - 同仓库 `crates/pm-application/src/goal_chat/orchestration.rs` L4-5：「单一团队回复 = 单次 LLM 调用」
   - `Idevance/ai-pm-frontend` @ `0d314bfbf97491f30b6f740fa915785c638d4109` `src/views/goalchat/GoalChatWorkbenchView.vue` L155-177：「服务端消息集出现本次提交之后的 team_reply → 执行/等待状态终结（事实判定）」；`setInterval(..., 2500)` 仅在有在途提交时重读
   - `Idevance/dev-ai-om` @ `ec9a90e3…` `docs/开发/决策/DEV-决策-019-HCI-01前端线与立项裁决.md` D19-2：「`GET /goal-chats/{id}/executions/{eid}` 在 116 R3…前由后端任务补齐…前端在此前保持中性「等待回复」兜底」
5. **问题原因**：候选正确识别了「没有执行读端点、没有流」这一缺口，但停在了「不要做什么」，没有给出「在现有读面上怎么做」。既有 Vue 实现已经示范了 REST-first 的完成检测方式，候选未参考；§11 第 7 项列为待澄清的问题源码已有明确答案。
6. **对产品或实现的实际影响**：见 §7.2 所列的具体降级体验。最直接的三点：按候选字面实现，回复需要用户手动刷新才出现；执行失败对用户永久不可见；执行期间再次发送得到的 409 会被按「幂等冲突」错误解释。这三项都会在 Phase 4 实现时被迫由实现者自行发明行为。
7. **必须采取的修复措施**：
   - 新增「Alpha 传输与完成检测」一节：明确是否对既有 `GET /v1/pm/goal-chats/{id}/subjects/{sid}/messages?after_sequence=` 做条件轮询（触发条件、间隔与退避、页面隐藏时暂停、轮询失败独立呈现为「刷新失败 / 重试」）；把「do not poll an invented endpoint」改写为「仅轮询已存在的读端点」。若否决轮询，须给出等价的用户可见行为。
   - 写明同 Subject 串行：执行期间禁用发送；给出 409 `goal_chat_conflict` 三类成因的客户端判别规则与用户文案；删除 §11 第 7 项。
   - 定义失败不可见时「等待回复」中性态的退出条件，禁止推断完成或失败。
   - 定义刷新/重连后的重建规则（§7.2）。
   - 把 A-01、A-02 锚定到 DEV-决策-019 D19-2 的 GAP-API-01，登记为 Goal-chat 上线前的硬后端依赖；披露 worker 执行循环缺省关闭的部署前提。
   - 把上述降级体验作为需 Owner 接受的 Alpha 约束呈报。
8. **是否影响架构接受**：是。修订后需独立复核。

### R-03 — MAJOR — 路由与页面边界不完整：无 Product 标识、无全局层与 `/project/*` 路由族，未反映或标记 DEV-决策-025/026

1. **Finding ID**：R-03
2. **Severity**：MAJOR
3. **涉及文件和具体章节**：
   - [REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §3.3 L82-88（L83 路由清单；L84「Product selection/context is resolved by trusted application context」）、§3.2 L78、§10 验收标准 1、7
   - [INCREMENTAL-MIGRATION-PLAN-V0.1.md](INCREMENTAL-MIGRATION-PLAN-V0.1.md) Phase 7 L117-125、§6 L172-178
   - [REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md](REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md) §3.3 L54
4. **权威证据及其 SHA/路径**：
   - `Idevance/ai-pm-frontend` @ `0d314bfb…` `src/router/navigation.ts` L223-290：Product 工作区组路径 `/products/${PRODUCT_ID_PARAM}`、`.../goal-chat`、`.../inbox`、`.../execution`、`.../resources`、`.../settings`；L127-173 全局组 `/personal`、`/notifications`、`/projects`、`/products`、`/goal-chat`；L300-387 `/project/command-center` … `/project/review-center`。`src/router/index.ts` 路径根计数：`/project` 58、`/products` 9、`/settings` 8、`/onboarding` 4、`/admin` 3 等
   - `Idevance/frontend` Draft PR #7 @ `4182394dd457aabf7ac0ce89745a38639c5024da` `src/app/router.tsx` L11-16：`index`、`goal-chat`、`inbox`、`execution`、`resources`、`settings`，无 Product 段
   - `Idevance/dev-ai-om` @ `ec9a90e3…` `docs/设计/Product-centric前端信息架构-设计候选-V0.2.md` §3.1 L79-84（全局层：Products / Projects / Personal / Notifications / Administration）、L109「现有页面和深链保留」、§4.1 L125（Project-scoped Goal-chat 入口）
   - 同仓库 `docs/开发/决策/DEV-决策-025-…md` D25-1、D25-2、D25-3（「`currentProjectId` = 路由 `?project_id=` 派生…不本地持久化」）、§3「保留式迁移不变：全部 `/project/*` 路由与深链保留」
   - 同仓库 `docs/开发/决策/DEV-决策-026-…md` D26-1「新增全局一级导航项「介入收件箱」…回复深链跳既有 per-project 介入 UI」、D26-2 双上下文菜单
   - 同仓库 `docs/治理/技术-决策-基线-登记册.md` L116：「同事拿到 URL 能否直接到达该详情并理解上下文——不能即违反本条」
   - 同仓库 `docs/设计/React前端原生交互模型与体验方向-V0.2.md` L292-293（跨 Product 切换须清理非本 Product 状态；各详情「均应有稳定可寻址路由」）
   - 候选五份文档 grep `介入收件箱|Interventions|DEV-决策-025|DEV-决策-026` 与 `/projects|/products|全局层`：零命中
5. **问题原因**：候选的路由设计照搬了 DEV-TASK-166 V0.2 的 Shell 示意与 PR #7 的现状，没有对照 as-built 的已验收 IA 实现，也没有检索 2026-12-25 新批准的两项导航决策。
6. **对产品或实现的实际影响**：Product 不在 URL 中，深链无法表达 Product 上下文，跨 Product 切换时缓存键与筛选状态清理无据可依；旧版 `/products/<id>/inbox` 一类深链无法映射到新路由；全局介入收件箱与全局项目清单没有落脚点；Phase 7 的路由映射与退役判定没有对照清单。PR #7 的扁平路由若按 Architecture §3.2「Keep current Phase-1 shell files where they are」保留，后续必然重构。
7. **必须采取的修复措施**：
   - 给出显式分层路由：全局层（`/products`、`/projects`、全局介入收件箱、`/notifications`、`/personal`、登录与引导）、Product 工作区（与 as-built 一致的 `/products/:productId/...`）、Project 工作区（`/project/*`）、Settings / Administration；并附旧→新路由映射表，或明确声明 Alpha 范围与暂留 Vue 的路由族。
   - 明确 Product / Project 上下文由 URL 派生（对齐 D25-3 与 TB-015），不以本地持久化的「当前 Product」为权威；缓存键包含 tenant 与 productId。
   - 登记 D25 / D26：在架构中承接，或按 AGENTS.md §1.2 显式标记「其实现授权仅限 ai-pm-frontend，React 是否继承需 Owner 裁决」。
   - 对 PR #7 已落地的扁平路由给出明确处置预期。
   - 逐类给出 Inbox item、Goal-chat Subject、Task / Run detail 的深链形态。
8. **是否影响架构接受**：是。修订后需独立复核。

### R-04 — MAJOR — 认证/会话与令牌模型自相矛盾且未决：与现有会话模型、Bearer-only 后端、并行部署和私有 SDK/CI 现实冲突

1. **Finding ID**：R-04
2. **Severity**：MAJOR
3. **涉及文件和具体章节**：
   - [REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §3.5 L109「no token/secret persistence」、§5 L131「never persist credentials or sensitive authorization context in browser storage」、§9 A-05
   - [AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) §3 L74
   - [OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md](OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md) §4 L62
   - [INCREMENTAL-MIGRATION-PLAN-V0.1.md](INCREMENTAL-MIGRATION-PLAN-V0.1.md) §3 L130-138（L132、L136、L138）
4. **权威证据及其 SHA/路径**：
   - `Idevance/ai-pm` @ `a226774d…` `apps/pm-api/src/auth.rs` L1-6：「tokens are RS256 JWTs issued by the lmms token-service」；L767-778 `bearer_token`；L746-756 查询参数回退仅限 SSE 路径；无 cookie/session 处理
   - `Idevance/ai-pm-frontend` @ `0d314bfb…` `src/api/base/token-storage.ts` L7-12（`prism_access_token`、`prism_refresh_token`、`prism_expires_at`、`prism_user`）、L16 `window.localStorage.getItem(key)`、L76-84 `saveTokens`
   - 同仓库 `src/api/base/session.ts` L63-85：`POST ${BASE_URL}/v1/iam/auth/refresh`，单飞刷新；`src/api/base/iam.ts` L1、L6-8：`import { createIamServices } from "iam-services"`，「从私有 registry…安装」；`package.json` L46-56：`iam-services` 等六个私有 SDK `1.10.1`
   - 同仓库 `README.md` L64：CI「remains paused because the current dependency installation uses private packages from the internal Verdaccio registry」
   - `Idevance/frontend` Draft PR #7 `.github/workflows/ci.yml`：`runs-on: ubuntu-latest`，`npm ci --ignore-scripts`
   - 任务契约 §8 Risks：「新仓库依赖/CI 方案与私有 registry/self-hosted runner 的现实不兼容」
5. **问题原因**：A-05 把认证/会话整体推迟为「待核实」，但 Architecture §5、§3.5 与迁移计划 §3 已经分别写下了彼此不相容的断言，而没有对照 pm-api 鉴权层与现有前端的会话实现。
6. **对产品或实现的实际影响**：Connected 模式（Phase 2 起）被阻塞。刷新页面后在内存中的 Bearer 令牌即丢失，若禁止任何浏览器存储，则没有后端变更就无法维持会话；并行期若 React 部署在不同源，localStorage 不共享，用户需分别登录且登出不联动；若沿用 `iam-services`，GitHub-hosted CI 的安装步骤面临与 Vue CI 被暂停相同的问题。
7. **必须采取的修复措施**：
   - 以源码事实重写 A-05。
   - 在三种方案中做出并记录决策，需 Owner / 安全口径的项显式呈报：(a) 沿用现有模型并把「never persist credentials」收窄为「除会话令牌外不得持久化敏感授权上下文」；(b) 更严格的存储加静默续期，须证明 IAM 支持且不改后端；(c) httpOnly Cookie / BFF，属后端或网关变更，超出本 Task 非目标，须单独立项。
   - 明确并行期部署形态对会话的影响（同源不同路径 / 不同源）并给出推荐。
   - 评估私有 registry SDK 在 `Idevance/frontend` 的获取方式及其对 CI 的影响，登记为风险与前置。
   - 写明登出与租户切换时令牌与缓存的清理行为。
8. **是否影响架构接受**：是。修订后需独立复核；涉及安全口径的部分需 Owner 裁决。

### R-05 — MAJOR — 把未验收的 DEV-TASK-166 V0.2 当作已接受约束，并宣称 Owner 已确认的 V1 Shell 基线已被取代

1. **Finding ID**：R-05
2. **Severity**：MAJOR
3. **涉及文件和具体章节**：
   - [OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md](OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md) §7 L115「(superseded by React-native V0.2)」
   - [REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §1 L18、§3.3 L86、§3.5 L112、§10 验收标准 1-2
4. **权威证据及其 SHA/路径**（`Idevance/dev-ai-om` @ `ec9a90e3…`）：
   - `docs/设计/React前端原生交互模型与体验方向-V0.2.md` L4：「DESIGN CANDIDATE / OWNER 授权下的主设计方向 / 待独立 UX 评审与 Owner 验收」；L26「不采用永久占据屏幕宽度的 AI Chat 侧栏」
   - `docs/设计/AI-协作-工作区-交互-基线-V1.md` L3：「状态：由 Owner 确认的产品/UI 决策基线」；L20-30：四个持久区域，含「AI Chat | 446px | 持久化且绑定 Project 的 AI 对话」；L124「DR-C1 至 DR-C8 均已明确确认」
   - `docs/开发/任务/DEV-TASK-166-React前端交互设计.md` L142：「Owner delegated interaction design decisions…Independent UX review must use V0.2 as its primary subject」
   - `result/DEV-TASK-166/API-CAPABILITY-MAP-V0.1.md` L148：「如与 Owner 已接受决策冲突，必须提交 Owner 裁决，不能由设计团队静默覆盖」
   - `docs/设计/Product-centric前端信息架构-设计候选-V0.2.md`：全文无「侧栏 / 常驻 / Chat rail / Context Panel」
   - `AGENTS.md` §1.2：「候选文档或历史文档不等于已批准需求」
5. **问题原因**：候选把 DEV-TASK-166 V0.2 与已验收 IA 并列为「accepted」，并以 V0.2 为据宣布 V1 基线被取代。V0.2 是待评审候选；V1 基线没有任何被取代的决策记录；已验收的 IA V0.2 对 Chat rail 未作任何表述。
6. **对产品或实现的实际影响**：Architecture §10 的验收标准 1、2 依赖于一个尚未成立的 UX 结论；「不引入全局 store」的前提（无跨 feature 客户端状态需求）也以此为据。若 Owner 在 UX 评审后要求保留跨区域常驻 Goal-chat 面板，运行时状态需要跨路由托管，状态所有权结论随之变化。更重要的是，这是对 Owner 已确认决策的静默覆盖，违反仓库规则。
7. **必须采取的修复措施**：
   - 将 Shell 结论标注为依赖 DEV-TASK-166 独立 UX 评审与 Owner 验收的设计输入，改写验收标准 1。
   - 披露与 V1 基线的冲突，在「待 Owner 决策」清单中列出「V1 Shell 基线是否由 DEV-决策-020 加 V0.2 正式取代」。
   - 删除「superseded by React-native V0.2」，改为「冲突待 Owner 裁决」。
   - 说明架构对两种结论的兼容方式及对「无全局 store」结论的影响。
8. **是否影响架构接受**：是。修订后需独立复核；冲突本身需 Owner 裁决。

### R-06 — MAJOR — i18n 与主题策略缺失

1. **Finding ID**：R-06
2. **Severity**：MAJOR
3. **涉及文件和具体章节**：
   - [REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md](REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md) §2 表 L19-36（无 i18n 与主题行）、§3.4 L60（仅提及 React Aria「built-in internationalization」）
   - [REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §3.2 L71（仅 `design-tokens/` 目录名）、§7 L147
   - [OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md](OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md) §2 L27（仅「Reuse after source audit」）
4. **权威证据及其 SHA/路径**：
   - `Idevance/dev-ai-om` @ `ec9a90e3…` `docs/开发/任务/DEV-TASK-165-…md` §2.5 L92：「明确…以及暗色/亮色主题和 i18n 方案」
   - 同仓库 `docs/设计/React前端原生交互模型与体验方向-V0.2.md` L262「中英文术语一致性」、L307「内部协议枚举映射为用户语言，不直接把原始 reason_class 或错误码作为主文案」
   - `Idevance/ai-pm-frontend` @ `0d314bfb…` `package.json` L21 `check:i18n` 脚本、L60 `"vue-i18n": "^11.4.5"`、L65 `@intlify/unplugin-vue-i18n`
   - `Idevance/frontend` Draft PR #7 `index.html` L1 `lang="en"`；`src/app/navigation.ts` L3-9 标签为硬编码英文
   - 候选五份文档 grep `theme|dark|暗色|深色`：零命中；`i18n|locale|多语言`：仅选型矩阵 L29 一处
5. **问题原因**：任务契约 §2.5 明确要求主题与 i18n 方案，选型矩阵作为依赖决策载体遗漏了这两个关注点。
6. **对产品或实现的实际影响**：产品要求中英文与亮/暗主题。若不在首个真实切片前确定字符串外置、枚举到用户语言的映射、文案资产复用与主题 token 分层，Phase 2-3 写出的每个组件都要返工；`reason_class` 与错误 `message` 的翻译依赖 i18n 方案，与 R-10 的错误映射直接耦合。PR #7 已在硬编码英文的基础上推进。
7. **必须采取的修复措施**：
   - 选型矩阵新增 i18n 与主题两行（候选 / 推荐 / 替代 / 理由 / 版本 / 成本）；评估旧 `locales/{en,zh-CN}/*.yaml` 文案资产的复用方式。
   - 明确字符串外置、协议枚举到用户语言的映射、日期与数字格式、`lang` 属性与语言偏好承载方式，以及是否需要硬编码检查类守卫。
   - 主题：语义 token 与亮/暗主题的分层、系统偏好与用户偏好的关系、对比度验收。
   - 声明在 Phase 2 之前落地，并对 PR #7 现有硬编码英文给出处置建议。
8. **是否影响架构接受**：是。修订后需独立复核。

### R-07 — MINOR — telemetry / diagnostics 未设计，却被用作切换与退役的前置条件

1. **Finding ID**：R-07
2. **Severity**：MINOR
3. **涉及文件和具体章节**：[REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §3.2 L75（仅 `observability/` 目录名）；[INCREMENTAL-MIGRATION-PLAN-V0.1.md](INCREMENTAL-MIGRATION-PLAN-V0.1.md) Phase 7 L121、§6 L176
4. **权威证据及其 SHA/路径**：`Idevance/dev-ai-om` @ `ec9a90e3…` `docs/开发/任务/DEV-TASK-165-…md` §2.2 L57「telemetry / diagnostics / test seams」；候选 grep `telemetry|diagnostic|observab|监控|monitor` 仅命中目录名与两条前置条件。
5. **问题原因**：任务契约列为必须设计的边界，候选仅保留了一个目录名。
6. **对产品或实现的实际影响**：迁移计划以「telemetry 就绪」「monitoring 稳定」为生产切换与 Vue 退役条件，在没有任何设计的情况下这两个条件不可验证。对话内容属敏感数据，日志边界缺失本身也是风险。
7. **必须采取的修复措施**：新增一节，定义错误边界与上报、请求关联标识传播、**禁止记录的内容**（消息正文、令牌、Envelope 原文）、source map 与版本标记、Standalone 模式下的遥测关闭规则，以及测试 seam。建议在 Phase 2 之前落地。
8. **是否影响架构接受**：否（不阻止架构接受，但应在 Connected foundation 之前补齐）。

### R-08 — MINOR — Root Subject 确认无 REST 持久化入口；未引用 Owner 已确认的 DEV-决策-019

1. **Finding ID**：R-08
2. **Severity**：MINOR
3. **涉及文件和具体章节**：[OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md](OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md) §5.1 L89；[AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) §11
4. **权威证据及其 SHA/路径**：
   - `Idevance/ai-pm` @ `a226774d…` `crates/pm-application/src/goal_chat/mod.rs` L328-331 `CreateGoalChatRequest { owner_scope }`；L373-376 Root Subject 插入时无 title / description；`apps/pm-api/src/pm_goal_chat.rs` L566-573：Subject 仅有 list / fork / select
   - `Idevance/ai-pm-frontend` @ `0d314bfb…` `src/views/goalchat/GoalChatWorkbenchView.vue` L465-466 `confirmedGoal = workspace.value?.goals.find(g => g.status === "confirmed")`；L560 `<template v-if="confirmedGoal">`
   - `Idevance/dev-ai-om` @ `ec9a90e3…` `docs/设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md` §5.2 L131-141：「用户确认后…显示 Goal Header。显示 Subject Workspace」
   - 同仓库 `docs/开发/决策/DEV-决策-019-…md` D19-1、D19-2；候选五份文档对 DEV-决策-019 零引用
5. **问题原因**：候选把「Root confirmation reveals Goal Header + Workspace」写成可实现的不变量，但后端没有保存 Root Subject 标题/描述确认的端点；既有实现实际以「存在已确认 Goal」作为触发事实，候选未核对。
6. **对产品或实现的实际影响**：实现者可能为 Root 确认发明客户端本地状态，刷新后丢失；或与 as-built 的触发事实不一致。D19-2 所要求的 execution 读端点至今未落地，候选的 A-01 / A-02 与之重复却未关联到既有决策与后端任务。
7. **必须采取的修复措施**：在「Required backend/API follow-up」中登记 Root Subject 确认的持久化缺口；写明 Goal Header 的服务端触发事实；引用 D19-1、D19-2 并把 A-01、A-02 对应到 GAP-API-01。
8. **是否影响架构接受**：否。

### R-09 — MINOR — 第一条切片未承接聚合读契约移交给前端的呈现职责，且未区分 Product 级与租户级端点

1. **Finding ID**：R-09
2. **Severity**：MINOR
3. **涉及文件和具体章节**：[INCREMENTAL-MIGRATION-PLAN-V0.1.md](INCREMENTAL-MIGRATION-PLAN-V0.1.md) Phase 3 L58-76（L61「Product-wide or tenant」、L64「no invented countdown」）；[REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §8 L151-157
4. **权威证据及其 SHA/路径**（`Idevance/dev-ai-om` @ `ec9a90e3…`）：
   - `docs/设计/Product-wide人工介入聚合读契约-设计候选-V0.3.md` L233「卡片归并属前端 UI 职责」；L304「客户端以 `generated_at` 标示数据时点，不得假设跨页全序」；L390「needs_approval 卡片的操作控件需容错 403…具体呈现设计留给前端任务」；L400「客户端以 `deadline_at − generated_at`…渲染倒计时」；L401「过期判定规则…由客户端按规则呈现」
   - `docs/开发/决策/DEV-决策-023-…md` D23-4「`ui/pagination` 分页 + waiting↔interaction 卡片归并」；`docs/开发/决策/DEV-决策-026-…md` D26-1「呈现纪律复用 142 阶段 2 既有件」；`docs/开发/决策/DEV-决策-020-…md` D20-6「120s 介入 deadline 为 Inbox 一级元素…设计约束」
   - `docs/开发/评审/DEV-REVIEW-145-…独立评审报告-2026-12-25.md` MINOR-1
5. **问题原因**：切片描述只列了筛选、游标与通用状态，没有把已验收契约中属于客户端的职责逐条落入架构。
6. **对产品或实现的实际影响**：deadline 一级元素是 D20-6 的设计约束，「no invented countdown」的笼统表述可能被实现为完全不显示倒计时；`needs_approval` 卡片的 403 容错若无设计，会重现为「可见但提供无效操作控件」；租户级端点对应的是 D26 的全局介入收件箱，不属于 Product 的 Harness Inbox。
7. **必须采取的修复措施**：在 Phase 3 逐条列出承接项（waiting↔interaction 归并、deadline 派生与过期判定、`generated_at` / `truncated` 标示、`needs_approval` 容错）；明确 Product 工作区使用 Product 级端点、租户级端点的归属按 D26 处置；把「no invented countdown」改写为「仅为无 `deadline_at` 的项不显示倒计时」。
8. **是否影响架构接受**：否。

### R-10 — MINOR — 错误与契约边界未落实：业务错误无 code、成功包络多样、生成 DTO 契约不存在

1. **Finding ID**：R-10
2. **Severity**：MINOR
3. **涉及文件和具体章节**：[REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §3.2 L72、§4 L116-121；[AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) §4.1 第 9 步 L88
4. **权威证据及其 SHA/路径**：
   - `Idevance/ai-pm` @ `a226774d…` `apps/pm-api/src/support.rs` L3-5、L27-46（`{message}`）、L71-83（交互错误为运行时动态文本）；`apps/pm-api/src/auth.rs` L823-830（`{"code", "message"}`）；`apps/pm-api/src/routes.rs` L6-31（旧版 `{error: ...}`）
   - `Idevance/ai-pm-frontend` @ `0d314bfb…` `packages/http/src/client.ts` L75-77：`const code = body.code; const message = code ? (translateError?.(code) ?? rawMessage) : rawMessage;`；`packages/contracts/src/` 仅 `error-codes.ts`、`permissions.ts` 与三个平台 SDK，无 AI-PM DTO
   - `Idevance/dev-ai-om` @ `ec9a90e3…` `docs/治理/技术-决策-基线-登记册.md` L144：「统一响应包络…跨仓库适用性未裁决」
5. **问题原因**：候选在原则层（适配层归一化、不建竞争性错误码表）正确，但没有记录实际的错误体形状与映射依据。
6. **对产品或实现的实际影响**：`/v1/pm/*` 业务错误只能按 HTTP 状态加 `message` 字符串映射，这些字符串是没有协议文档保障的隐式契约；旧 HTTP 客户端的错误码翻译行为对无 code 的错误体不生效；「映射到后端生成的契约」在当前没有可生成的 DTO。
7. **必须采取的修复措施**：记录四类错误体形状与适配层的 `(status, message)` 映射策略；说明在生成管线建立前手写类型的归属与校验方式；把 IVP-AI-PM-HTTP-001 路由级提取登记为 Phase 2 前置（A-04 已有，补充 DTO 生成缺口）。
8. **是否影响架构接受**：否。

### R-11 — MINOR — 任务契约交付物与仓库基线建议不完整；新仓库未登记为协议消费者

1. **Finding ID**：R-11
2. **Severity**：MINOR
3. **涉及文件和具体章节**：五份文档整体；[INCREMENTAL-MIGRATION-PLAN-V0.1.md](INCREMENTAL-MIGRATION-PLAN-V0.1.md) §2、§5
4. **权威证据及其 SHA/路径**：
   - `Idevance/dev-ai-om` @ `ec9a90e3…` `docs/开发/任务/DEV-TASK-165-…md` §5 交付物 6、7、8；§2.6 L104「新仓库所需 README / AGENTS.md / CI / local dev / test / build / security baseline 的建议」；AC-164-11
   - 同仓库 `AGENTS.md` §1.3：「每个独立实现仓库都必须在根目录维护 `AGENTS.md`，并在 README 中链接中心协议注册表；标明自身提供/消费的协议 ID」
   - 同仓库 `protocol/IVP-AI-PM-HTTP-001.md` L6：消费者为「AI-PM Frontend (Idevance/ai-pm-frontend), MCP Gateway…」，未含 `Idevance/frontend`
   - `Idevance/frontend` Draft PR #7 文件清单（29 个）无 `AGENTS.md`；候选 grep `AGENTS.md` 零命中
5. **问题原因**：迁移计划以阶段叙述代替切片表，没有把「已验证事实 / 推荐 / 假设 / 未知 / 待 Owner 决策」分离呈现，也没有给出新仓库的基线建议。
6. **对产品或实现的实际影响**：后续实现 Task 缺少可引用的切片边界与验收；新仓库违反仓库规则的风险；protocol-first 的具体动作（登记消费者）被遗漏。
7. **必须采取的修复措施**：补切片表（目标 / 边界 / 验收 / 依赖 / 副作用画像）；以独立小节分离事实、推荐、假设、未知与待 Owner 决策项；给出新仓库 `AGENTS.md`（含消费的协议 ID）、README 与协议注册表链接、CI、security baseline 的建议；把「`Idevance/frontend` 登记为 IVP-AI-PM-HTTP-001 消费者」列为 Phase 2 前置。
8. **是否影响架构接受**：否。

### R-12 — MINOR — Resources 读面全部 Project-scoped，候选未说明 Product 区域内如何选取 Project；Project-scoped Goal-chat 入口未覆盖

1. **Finding ID**：R-12
2. **Severity**：MINOR
3. **涉及文件和具体章节**：[REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §3.4 L98；[OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md](OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md) §5 L78
4. **权威证据及其 SHA/路径**：
   - `Idevance/ai-pm` @ `a226774d…` `apps/pm-api/src/documents.rs` L3-6（`?project_id=`）、L67（`GET /v1/pm/projects/{project_id}/goal`）；`apps/pm-api/src/pm_cognition.rs` L255（`/v1/pm/projects/{project_id}/cognition`）；全仓无 `products/{product_id}/documents|cognition|knowledge|goal` 路由
   - `Idevance/dev-ai-om` @ `ec9a90e3…` `docs/设计/Product-centric前端信息架构-设计候选-V0.2.md` §4.1 L125：「若用户从 Project 页面明确发起 Project-scoped Goal-chat，仍可使用 Project OwnerScope」
5. **问题原因**：候选对 Execution 正确指出了 Project 作用域问题，对 Resources 与 Goal-chat 的 Project 入口没有做同样的说明。
6. **对产品或实现的实际影响**：Product 的 Resources 区域没有 Product 级读面，需要明确按关联 Project 下钻，否则实现者可能做客户端扇出并声称「Product 资源全量」；Project 页面的 Goal-chat 入口若未设计会丢失已验收 IA 允许的路径。
7. **必须采取的修复措施**：写明三类读面的 Project 作用域与 Product→Project 下钻方式，禁止客户端扇出后声称全量；补充 Project-scoped Goal-chat 入口与 OwnerScope 显式可见的要求。
8. **是否影响架构接受**：否。

### R-13 — MINOR — 跨文档记录不一致

1. **Finding ID**：R-13
2. **Severity**：MINOR
3. **涉及文件和具体章节**：[OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md](OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md) §8 L125；[AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) §3 L55-67；[REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §2 L28、L33、§11 L189
4. **权威证据及其 SHA/路径**：
   - Mapping L125「The React PR #6 is a Draft implementation candidate」，Architecture L30 与任务契约均为 Draft PR #7（head `4182394d…`）
   - `Idevance/ai-pm` @ `a226774d…` `crates/pm-application/src/goal_chat/mod.rs` L749-761：请求只有 `client_submission_id` 一个键；候选 `SubmissionRef` 同时含 `clientRequestId` 与 `idempotencyKey`
   - `RuntimeNotice` 的 `execution-snapshot; snapshot: unknown` 未类型化，而 `goal_chat.execution.status` 为确定枚举（`queued` / `running` / `completed` / `failed` / `cancelled`）
   - 候选 §11「execution read blob `9362a362…`」经 `ls-tree` 解析为 `apps/pm-api/src/pm_execution.rs`（Task/Run 执行域路由），非 Goal-chat 执行读面
   - dev-ai-om 基线：候选 `0fdc6393`、简报 `8850ee02`、本次评审 `ec9a90e3`；congition `f8b748b2…` 初版未在评审快照内（修订轮已补入并核验，其描述属实，见 §0.5a）
5. **问题原因**：文档间与文档内的记录漂移。
6. **对产品或实现的实际影响**：误导读者对当前实现状态与证据对象的判断；不影响设计结论。
7. **必须采取的修复措施**：统一为 PR #7；以线路字段名 `client_submission_id` 重述提交标识；类型化执行状态或说明为何保持 unknown；更正 blob 标签；统一 dev-ai-om 基线（congition 引用已于修订轮核验属实，无需移除）。
8. **是否影响架构接受**：否。

### R-14 — MINOR — Goal-chat 会话运行时状态的宿主与生命周期未定义；Subject 切换原子性未写入

1. **Finding ID**：R-14
2. **Severity**：MINOR
3. **涉及文件和具体章节**：[REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §3.5 L108；[AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) §4.2 L94、§8 L164
4. **权威证据及其 SHA/路径**：
   - `Idevance/ai-pm-frontend` @ `0d314bfb…` `src/views/goalchat/GoalChatWorkbenchView.vue` L132-153：「五项…在同一次刷新中取得、全部成功后一次性写入…禁止出现「仅路由跳转」或半刷新的中间态」
   - `Idevance/dev-ai-om` @ `ec9a90e3…` `docs/设计/HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md` L545「不得残留上一个 Subject 的信息」
5. **问题原因**：候选规定「A route switch changes the selected view context, not the identity of in-flight work」，但没有说明会话状态由谁托管、路由切换与刷新后如何存活或重建；Subject 隔离只写了缓存键维度，没写切换时的原子替换。
6. **对产品或实现的实际影响**：路由组件卸载即丢失在途提交状态，与候选自己的迟到响应规则冲突；切换 Subject 时可能出现新 Subject 消息配旧 Workspace 的半刷新态，违反 HCI-01。
7. **必须采取的修复措施**：指定运行时状态的宿主（例如按 goalChatId 键控、位于路由树之上的会话存储）及其在路由切换、刷新、登出时的生命周期；写入 Subject 切换的原子替换规则（全部成功才整体替换，失败保留旧态并提示）。
8. **是否影响架构接受**：否。

### R-15 — NOTE — Goal-chat 受保护写操作当前不产生审计行

1. **Finding ID**：R-15
2. **Severity**：NOTE
3. **涉及文件和具体章节**：[REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §5；[AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) §7
4. **权威证据及其 SHA/路径**：`Idevance/ai-pm` @ `a226774d…` `migrations/0001_baseline.sql` L2503-2505 `governance.audit_log` 的 `project_id uuid NOT NULL`；`crates/pm-application/src/goal_chat/` 与 `apps/pm-api/src/pm_goal_chat.rs` 中 `audit` 零命中。
5. **问题原因**：候选在原则层把审计归后端，未核对 Goal-chat 的审计事实。
6. **对产品或实现的实际影响**：前端不得声称 Goal 确认、Output retain、Domain Object activate、handoff 等操作已被审计；Product-scoped Goal-chat 在现行表结构下没有审计表示路径。
7. **必须采取的修复措施**：在候选的后端待办清单登记该缺口；前端对齐「不显示未经服务端证实的审计状态」。
8. **是否影响架构接受**：否。

### R-16 — NOTE — Vditor 复用的义务与用途表述需修正；重复构建步骤待决

1. **Finding ID**：R-16
2. **Severity**：NOTE
3. **涉及文件和具体章节**：[REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md](REACT-ECOSYSTEM-SELECTION-MATRIX-V0.1.md) §2 L32、§3.7 L74；[OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md](OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md) §2 L25
4. **权威证据及其 SHA/路径**：`Idevance/pc-platform` @ `5c623372…` `objects/cap-6d5f41aa.md`：「Owner 已于 2026-12-23 裁决维持 optional…不附复用强制」；`Idevance/dev-ai-om` @ `ec9a90e3…` `docs/治理/技术-决策-基线-登记册.md` L125（新建仅需「写明所查到的条目与新建理由」）；`Idevance/ai-pm-frontend` @ `0d314bfb…` `scripts/sync-vditor-assets.js` L5-10（运行时动态加载、默认 unpkg）；`MarkdownEditor.vue` L4、`MarkdownViewer.vue` L3 为仅有的两个使用点。
5. **问题原因**：候选把 optional 条目按接近强制的口径处理（「seek the catalog/Owner-approved alternative」），且未区分可信文档编辑与不可信 LLM 输出只读渲染。
6. **对产品或实现的实际影响**：流程成本被高估；用途差异可能带来不当的 XSS 面或过重的依赖；资产同步脚本面临复制。
7. **必须采取的修复措施**：更正为「optional；不复用时写明所查条目与理由即可」；按用途分别评估；明确资产同步与 `@idevance/http`、`@idevance/contracts` 的分发渠道。
8. **是否影响架构接受**：否。

### R-17 — NOTE — 审计 SSE 以查询参数接受令牌

1. **Finding ID**：R-17
2. **Severity**：NOTE
3. **涉及文件和具体章节**：[AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) §2 L37
4. **权威证据及其 SHA/路径**：`Idevance/ai-pm` @ `a226774d…` `apps/pm-api/src/auth.rs` L746-756（`?access_token=` 仅限 SSE 路径）；`Idevance/dev-ai-om` @ `ec9a90e3…` `docs/设计/React前端原生交互模型与体验方向-V0.2.md` L294（URL 不放 access token）。
5. **问题原因**：候选正确地不消费该端点，但未记录其鉴权方式。
6. **对产品或实现的实际影响**：当前无影响；若未来消费须在两条规则间权衡。
7. **必须采取的修复措施**：在 Runtime §2 补一句记录。
8. **是否影响架构接受**：否。

### R-18 — NOTE — 既往评审遗留项未承接

1. **Finding ID**：R-18
2. **Severity**：NOTE
3. **涉及文件和具体章节**：[OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md](OLD-TO-NEW-ARCHITECTURE-MAPPING-V0.1.md) §5
4. **权威证据及其 SHA/路径**：`Idevance/dev-ai-om` @ `ec9a90e3…` `docs/开发/评审/DEV-REVIEW-144-…独立评审报告-2026-12-24.md` NOTE-3（L126-128：Product-scoped 读面 Team-member 谓词与 Product member 预期需对账）、NOTE-4（L130-133：固定前 100 项偏差）；`docs/开发/评审/DEV-REVIEW-145-…md` MINOR-1（见 R-09）。
5. **问题原因**：候选未引用既往评审的移交项。
6. **对产品或实现的实际影响**：Execution 切片可能重现固定条数后声称全量；权限谓词差异若由前端自行处理会违反 IA V0.2 §6。
7. **必须采取的修复措施**：在迁移计划或映射文档中登记这两项承接。
8. **是否影响架构接受**：否。

### R-19 — NOTE — 并行期跨应用回复路径未定义

1. **Finding ID**：R-19
2. **Severity**：NOTE
3. **涉及文件和具体章节**：[INCREMENTAL-MIGRATION-PLAN-V0.1.md](INCREMENTAL-MIGRATION-PLAN-V0.1.md) §3 L128-138；[REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §8 L157
4. **权威证据及其 SHA/路径**：`Idevance/dev-ai-om` @ `ec9a90e3…` `docs/开发/决策/DEV-决策-026-…md` D26-1「回复深链跳既有 per-project 介入 UI」；`Idevance/ai-pm-frontend` @ `0d314bfb…` `src/router/navigation.ts` L344（`/project/execution`）。
5. **问题原因**：React 只读 Inbox 没有回复页，也没有到 Vue 回复页的跨应用链接设计。
6. **对产品或实现的实际影响**：并行期用户在 React 看到事项后无路可走，或需手工切回 Vue。
7. **必须采取的修复措施**：在迁移计划中定义并行期的跨应用交接（深链目标、返回来源、会话是否连续），或明确标注该限制。
8. **是否影响架构接受**：否。

### R-20 — MINOR — 八类 Envelope 的唯一写回端点未受统一人工决策门保护；候选的 Human Gate 表述对该端点过宽

1. **Finding ID**：R-20
2. **Severity**：MINOR
3. **涉及文件和具体章节**：[AI-INTERACTION-RUNTIME-DESIGN-V0.1.md](AI-INTERACTION-RUNTIME-DESIGN-V0.1.md) §6 L137-144、§7 L148-156（「The backend evaluates current role, OwnerScope, tenant and object state」「AI cannot approve its own protected proposal」）；[REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md](REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.1.md) §5 L128-129、§6 L137
4. **权威证据及其 SHA/路径**（`Idevance/ai-pm` @ `a226774d64a5c0af5de09beeec98c89343aa85c7`）：
   - `apps/pm-api/src/ai_conversations.rs` L207-236 `submit_interaction_handler`：仅调用 `require_project_visible`（L213）；`grep -rln require_human_decision_context apps/pm-api/src` 的 15 个文件不含该文件（文件内计数 0）；同文件 L134-152 的建会话端点同样只过可见性门，会话属主即调用方
   - `apps/pm-api/src/support.rs` L85-90：统一通道门声明的覆盖范围为「需求确认/裁决、设计治理、计划取代、ACP-03 回复、认知条目确认、验收裁决、审批裁决、监督否决/冻结、consultation 决策、external commit 采纳、REST 建任务、visualization 写面等」，不含信封写回
   - `crates/pm-application/src/ai_interactions.rs` L12-17：「不做业务生效（`recorded ≠ 生效`：接受一张推荐卡不改任何业务对象…）」「不做 AI 冒充（decided_by 恒 = 会话属主，属主校验在端点层）」；L195-215 目标校验为 `c.principal_id = $5` 的属主匹配，无 `kind = 'human'` 判定；L153-165 `decision` 的「本人确认」只是请求体中的 `answer.confirmed` 标志
   - `apps/pm-api/src/auth.rs` L130-153（`api_key` / `auth_code` → `auth_mode = "api_key"`）、L342-401（`resolve_principal` 只拒绝 service 与跨租户令牌）
   - `crates/pm-application/src/approver.rs` L6-10：「一名有效人类成员确认即可；作者本人确认允许；无额外审批人、无授权行、无 quorum」——该口径以「可信交互人类会话 + `principal.kind='human'`」为前提，适用于治理确认，不适用于信封写回
   - `apps/pm-api/src/ai_context_items.rs` L240-242：`GET .../interactions` 为「交互/审批记录的**权威**读源（CX3 终裁——Actions / History 不再用客户端推断充当权威数据）」，带 `decided_by_name`（`crates/pm-application/src/ai_context_items.rs` L1286-1299）
   - 非测试代码中，`envelope.status` / `envelope.result` 除定义模块与写回模块外没有其他消费点
5. **问题原因**：候选把八类 Envelope 的 accept / reject / defer / decision 写回，与介入回复、审批裁决等正式人工决策一并描述为后端会评估人类角色的 Human Gate 动作，未核对该写回端点的实际门控。本报告初版 §6.3、§8 沿用了同一过宽表述。
6. **对产品或实现的实际影响**：若 React 实现八类信封的动作按钮并依赖「后端会校验人类角色」，一个持有显式 Project 成员资格的 API Key 主体可在其自建会话上记录 accept / decision，并以 `decided_by_name` 出现在 Actions / History 的权威读源中。由于写回不做业务生效，这不构成对业务对象的越权审批；实际风险是「被记录为人类决定的交互」可由非人类主体产生，以及候选对后端保障的失实陈述。按 R-01 修订后该端点将移出 Goal-chat 运行时，React 范围内预计不会调用它，故影响有限。
7. **必须采取的修复措施**：
   - Architecture §5 与 Runtime §7 把 Human Gate 的后端保障限定到「调用统一人工决策门的端点」与 Goal-chat 入口，并逐类列明 React 将调用的受保护动作及其后端门。
   - 对八类 Envelope 写回明确：它不是 Human Gate 动作，不经人类角色校验，`recorded ≠ 生效`；React 若渲染其动作，不得把记录状态呈现为人类审批或业务状态（Runtime §6 末两条已有此意，需与 §7 对齐）。
   - 在候选的后端待办清单登记该写回端点未纳入统一通道门的事实，由 Owner 决定是否属需修复的后端缺口。
8. **是否影响架构接受**：否。

---

## 15. BLOCKER / MAJOR / MINOR / NOTE 统计

| Severity | 数量 | Finding |
|---|---:|---|
| BLOCKER | 0 | — |
| MAJOR | 6 | R-01、R-02、R-03、R-04、R-05、R-06 |
| MINOR | 9 | R-07、R-08、R-09、R-10、R-11、R-12、R-13、R-14、R-20 |
| NOTE | 5 | R-15、R-16、R-17、R-18、R-19 |

---

## 16. 最终独立评审结论

### 16.1 结论

**NEEDS REVISION**

依据评审口径：存在 MAJOR，结论为 NEEDS REVISION；无 BLOCKER，架构不需要重做。

### 16.2 修复清单（全部 BLOCKER / MAJOR）

| ID | 必须完成的修复 | 复核方式 |
|---|---|---|
| R-01 | 区分八类 `InteractionEnvelope` 与 `goal_chat_envelope`；为后者建立解析、渲染、fail-closed 与人类确认动作的完整契约；登记为不可信输入 | 独立复核 |
| R-02 | 补 Alpha 传输与完成检测；写明同 Subject 串行与 409 判别；定义失败不可见与刷新后的行为；锚定 DEV-决策-019 D19-2；呈报降级体验 | 独立复核 |
| R-03 | 分层路由设计含 Product 标识、全局层与 `/project/*`；旧→新路由映射；URL 派生上下文；登记或标记 D25 / D26；对 PR #7 路由给出处置预期 | 独立复核 |
| R-04 | 以源码事实重写 A-05；在令牌存储方案中做出决策；分析并行期会话连续性；评估私有 SDK 与 CI | 独立复核；安全口径部分需 Owner 裁决 |
| R-05 | 标注 V0.2 为待验收输入；披露与 V1 基线冲突；删除「superseded」；说明兼容性 | 独立复核；冲突需 Owner 裁决 |
| R-06 | 选型矩阵新增 i18n 与主题；明确枚举到用户语言的映射与 token 分层；Phase 2 前落地 | 独立复核 |

### 16.3 MINOR / NOTE 逐项建议（不代替 Owner 作接受决定）

| ID | 建议 |
|---|---|
| R-07 | **fix**：Phase 2 之前补遥测/诊断一节。 |
| R-08 | **fix**：登记 Root 确认持久化缺口与 Goal Header 触发事实；引用 D19。 |
| R-09 | **fix**：Phase 3 逐条承接呈现职责；区分两级端点。 |
| R-10 | **fix**：记录错误体形状与映射策略；说明 DTO 归属。 |
| R-11 | **fix**：补切片表、事实/假设分离、仓库基线建议与消费者登记。 |
| R-12 | **fix**：写明 Resources 的 Project 作用域与 Project-scoped Goal-chat 入口。 |
| R-13 | **fix**：文档修订时一并更正。 |
| R-14 | **fix**：指定运行时状态宿主与 Subject 切换原子性。 |
| R-15 | **risk-accept / fix**：属后端缺口；建议在候选中登记并由 Owner 决定是否单独立项。 |
| R-16 | **fix**：更正 optional 条目的义务表述；分发渠道可在 Phase 2 前决断。 |
| R-17 | **accept / fix**：补一句记录即可。 |
| R-18 | **fix**：登记承接。 |
| R-19 | **fix / risk-accept**：定义跨应用交接，或由 Owner 接受并行期限制。 |
| R-20 | **fix**：把 Human Gate 的后端保障限定到调用统一通道门的端点与 Goal-chat 入口；明确八类 Envelope 写回不是 Human Gate 动作且 `recorded ≠ 生效`；登记后端缺口，由 Owner 决定是否立项修复。 |

### 16.4 是否需要修复后的独立复审

**需要。** 评审简报 §6 规定 BLOCKER / MAJOR 必须整改并独立复核；六项 MAJOR 均涉及候选核心章节的实质修订（运行时契约、路由模型、认证边界、选型矩阵），其中 R-04、R-05、R-02 还包含需 Owner 裁决的事项。建议由未参与整改的独立评审人对六项 MAJOR 做定向复核，并对 R-01 与 R-02 修订后的运行时文档做整体一致性检查。R-20 的文档修订可随 R-01 的复核一并检查。

### 16.5 是否建议现在提交 Owner 验收

**不建议现在提交。** 应在六项 MAJOR 整改并独立复核关闭之后，且与 DEV-TASK-166 独立 UX 评审结论完成联合一致性检查之后（React V0.2 §17 第 2 项），再提交 Owner 验收。

### 16.6 本评审不覆盖的范围

- 不是 DEV-TASK-166 的独立 UX 评审；对 React V0.2 交互模型的可用性、信息层级与视觉方向不作结论。
- 不是 Owner 验收；本报告不构成对架构基线的接受。
- 不是实现授权；不授权对 `Idevance/frontend` 或任何仓库的修改、合并、部署。
- 不是对 Draft PR #7 的代码评审；仅在版本核对与路由结构上把它作为证据使用。
- 不包含安全渗透、性能、可访问性实测；所有结论均为静态取证。
- 不覆盖任务完成性事项（AC-164-12、AC-164-13 的登记一致性）与 Task Register / Status Board 的状态核对。
- 未运行任何测试或构建。对 `Idevance/congition` 只核验到「是否存在浏览器可达 API」这一层（见 §0.5a），未评审其设计或代码质量；对统一通道门清单之外的写端点，未逐一评估其是否属于正式人工决策（见 §6.3）。
