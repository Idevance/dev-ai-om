# DEV-REVIEW-149 — CUT 客户端 SDK / KB-CUT 协议草案 / ai-pm CUT 与认知角色设计候选（WP-A）独立评审请求

- Review ID: `DEV-REVIEW-149`
- Type: **Independent design + protocol draft review（独立设计评审 + 协议草案评审；三份产出同批一次评审）**
- Status: **评审请求已登记（2026-12-28）；等待独立评审方执行；本文档不是评审结论**
- Parent Tasks：
  - [DEV-TASK-180 — CUT 客户端 SDK 与 KB / ProjC CUT 消费实现（congition）](../任务/DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md)（WP-A；Governance Issue [#73](https://github.com/Idevance/dev-ai-om/issues/73)）
  - [DEV-TASK-181 — CUT 创建/分发与认知角色源码分析（ai-pm）](../任务/DEV-TASK-181-CUT创建分发与认知角色源码分析-ai-pm.md)（WP-A；Governance Issue [#74](https://github.com/Idevance/dev-ai-om/issues/74)）
- 评审目标（精确钉定，`Idevance/dev-ai-om` main，自检修订提交 `8321a948`）：
  1. [IVP-AI-PM-KB-CUT-001](../../../protocol/IVP-AI-PM-KB-CUT-001.md) **Draft 0.1.0** — blob **`6da5a317`**（KB 边界 CUT 线路契约草案；DEV-TASK-180）
  2. [CUT 客户端 SDK 设计说明 V0.1](../../设计/CUT-客户端SDK-设计说明-V0.1.md) — blob **`5b90a1d5`**（DEV-TASK-180 WP-A 设计候选）
  3. [CUT 创建/分发与认知角色源码分析 — 设计候选 V0.1](../../设计/CUT-创建分发与认知角色源码分析-设计候选-V0.1.md) — blob **`af04a5d4`**（DEV-TASK-181 WP-A 设计候选，含 AMP-1 payload 内容模型候选文本）
- 评审动因：Owner 2026-12-28「授权」激活两任务的 WP-A 设计前置；三份产出按任务契约须经**独立评审 → 作者修订 → Owner 批准**后才进入实现（WP-B/C/D/E 未授权；KB-CUT 协议 Draft→Approved 归 Owner）。
- 请求评审方：**真正独立的评审方——不得为三份文档的作者（DEV-TASK-180/181 WP-A 执行会话）或其参与者；作者自检不替代独立评审**

## 1. 评审目标

判定三份 WP-A 产出是否达到「可交 Owner 批准为设计基线 / 协议 Approved」的质量：

- **KB-CUT 草案**：符合 `PROTOCOL-AUTHORING-STANDARD`；忠实复用已批准 PC-CUT 0.1.1 形状且 KB 差异**完整、正确、无复制残留**；与 KB V1 设计基线一致；与 CUT 基线行为不冲突；对 KB 尚不存在的实现事实（`kb-service` 未建）诚实标注 TBD。
- **SDK 设计说明**：在 congition 既有依赖纪律（workspace 不新增外部 crate）下形态可落地；三服务差异（service 字面量、路由、回调证据、`ref_kind`、范围字段）在 SDK 类型/校验层表达完整；错误码→行为映射与三份协议逐行一致；幂等/重试/ACK 未决期约束可被 ai-pm 消费侧遵循；无越权威（SDK 不承载 CUT 生命周期权威）。
- **ai-pm CUT 设计候选**：`cognition` schema 的领域对象/状态机与 CUT 基线 §4–§11、PC 0.1.1 / ProjC 0.1.0 / KB 草案逐条对齐（三服务全量分发不预选、确认即冻结不可变、长期 `submitted` 不转 `failed`、回调/Task 幂等与冲突、无跨服务事务）；认知角色源码分析→CUT 草案链路满足「证据可核验、不自动确认、用户逐条确认」；AMP-1 候选文本边界清晰且不擅自生效；不复活已退役 schema/旧快照链。
- 开放问题（KB-CUT Q-1…Q-11、SDK Q-1…Q-9、ai-pm Q-1…Q-10）逐项给出**呈 Owner 的建议与理由**（接受候选推荐 / 调整 / 另裁）。

这是**文档评审 + 只读源码核对**，不改任何实现。

## 2. 强制评审输入（实读并钉住）

1. 三份评审目标（上列 blob）：`6da5a317` / `5b90a1d5` / `af04a5d4`
2. 行为父协议：[CUT-PROTOCOL-BASELINE-V1](../../../protocol/CUT-PROTOCOL-BASELINE-V1.md) blob `8ad09c7e`（`IVP-AI-PM-COGNITION-CUT-001`，Proposed / Owner-confirmed behavioral baseline）
3. 同族形状判例：[IVP-AI-PM-PC-CUT-001](../../../protocol/IVP-AI-PM-PC-CUT-001.md) blob `d3c1ea41`（Approved 0.1.1，含 DEV-REVIEW-128 的 F-1…F-8 修复）；[IVP-AI-PM-PROJC-CUT-001](../../../protocol/IVP-AI-PM-PROJC-CUT-001.md) blob `252b744e`（Approved 0.1.0）
4. 撰写标准：[PROTOCOL-AUTHORING-STANDARD](../../../protocol/PROTOCOL-AUTHORING-STANDARD.md) blob `55601c52`；[PROTOCOL-TEMPLATE](../../../protocol/PROTOCOL-TEMPLATE.md) blob `e078b9a3`；协议目录 [protocol/catalog/README.md](../../../protocol/catalog/README.md)（本批新增 KB-CUT 登记行）
5. 领域设计基线：[KB V1 服务设计基线](../../认知/KB-V1-设计-基线.md) blob `41e75aa3`（Owner 已确认设计方向）；[KB / PC / ProjC 独立重构架构基线 V1](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) blob `91fae077`；[DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) blob `8122b405`（D15-4 禁环境绝对 URL 等）
6. 历史参照：DEV-REVIEW-128（PC-CUT 评审，结论 PASS WITH FOLLOW-UP → 0.1.1 修复闭环，见 PC-CUT §15 变更历史）；DEV-REVIEW-143（ProjC-CUT 评审请求，同族先例）
7. 只读源码核对基线：
   - `Idevance/congition` `main@f8b748b2f7d07122db90796da9021b016a9e2cf8`（4 crate：`cognition-fs` / `pc-catalog` / `pc-service` / `projc-service`；`pc-service/src/cut/*` 已实现 CUT 消费线，`CutDomainHandler` 为 seam；`projc-service` 无 CUT 消费；无 `kb-service`、无 CUT SDK；workspace 依赖纪律：不新增外部 crate、edition 2024、`rust-version = 1.94`、`unsafe_code = "deny"`）
   - `Idevance/ai-pm` `origin/master@a47db0d5`（无 CUT 代码；migrations 至 `0083`：`0082_team_application` / `0083_goal_chat_member_collaboration` 已随 PR #88 合入；`AI_ROLE_TEMPLATE_SEED_KEYS` 为 5 个 role_key；`ai.ai_role_template` 的 `role_key` 无枚举 CHECK、`category` 有 8 枚举 CHECK）
8. 任务契约：[DEV-TASK-180](../任务/DEV-TASK-180-CUT客户端SDK与KB-ProjC-CUT消费实现-congition.md)、[DEV-TASK-181](../任务/DEV-TASK-181-CUT创建分发与认知角色源码分析-ai-pm.md)

## 3. 评审问题

### A. 撰写标准与协议形状保真（KB-CUT，最高优先）
- 逐节对照 AUTHORING-STANDARD / TEMPLATE：身份/权威性、错误、超时、重试、幂等、顺序/状态机、版本兼容、示例、一致性测试是否达到「KB 服务与 AI-PM 可独立实现」细度；TBD 是否显式（不得以猜测填线路语义）。
- 相对 PC 0.1.1 的 KB 差异是否**完整且仅此**：`service="kb"`、`/kb` 路由、无 `anchor_kind`/`anchor_id`/`project_id` 维度（accepted 证据 = `git_commit_sha`+`changed_paths`+`paths_truncated`）、`ref_kind = cut | kb_document`、无 `product_id`/`project_id` 范围字段、无第二人工确认关口、KB 权威仓库未建前不得 `accepted`；有无 PC/ProjC 复制残留、有无 KB 语义不可翻译处。
- C-1…C-25 与 PC 同编号同语义；C-26…C-28 KB 增量是否合理；Q-1…Q-11（尤其 Q-2 KB 租户模型、Q-3 AMP-1、Q-10 统一回调端点、Q-11 `INDEX.md`）的处置建议。
- KB V1 设计基线引用（§3 单一独立 KB Git 仓库、§6 自治整理、§6.2/§11 每 CUT 至多一个知识 commit 且 message 含完整 CUT ID、每分钟 push、1 MiB 单文件上限）是否准确、无夸大。

### B. CUT 客户端 SDK 设计（DEV-TASK-180）
- D-1…D-10 是否自洽且可落地：`cut-sdk` crate 命名与位置；选项 B（协议核心零新外部依赖 + `Transport`/`TokenProvider` 可插拔，不内置 HTTP/TLS 作为唯一形态）是否守住 congition 依赖纪律并支撑 ai-pm 以 git 固定 `rev` 消费；JCS/摘要实现是否只做一次语义（不造第二摘要算法）；`Transport`/`TokenProvider` trait 形态对 tokio 与同步/异步调用方的兼容性。
- 错误模型：16 个规范码 + 传输错 + `MalformedResponse` + `Unknown` 的行为映射（是否自动重试/may_have_effect/调用方动作）是否与 PC 0.1.1 §7、KB 草案 §7 完全一致；`Uncertain` 语义与 PC 0.1.1 §8.2 防新预留规则（F-7）是否一致。
- 差异矩阵（§6）是否覆盖三服务全部差异；`CallbackEvidence` 类型化是否会把协议允许的可选/缺省组合表述错（如非 `accepted` 回调不带证据；`paths_truncated` 语义）。
- 是否有越权：SDK 是否暗中承载分发决策、生命周期状态、持久化（outbox 归服务）；golden vectors 与一致性测试范围（§8）是否足以作为 WP-B 验收基线。

### C. ai-pm CUT 领域对象与生命周期（DEV-TASK-181）
- `cognition` schema 各表字段/约束（`cognition.cut` / `cut_evidence` / `cut_relation` / `cut_requirement` / `cut_dispatch` / `cut_callback_receipt` / `cut_task_request` / `cut_event`）是否覆盖基线要求的持久事实与幂等/冲突仲裁；状态-字段 CHECK 矩阵是否自洽；`confirmed` 后不可变的双重守卫是否可执行、可测试。
- 状态机：`draft → confirmed/abandoned`；`cognition.cut_dispatch` 六态（`pending_reservation` 前置 + 基线 §7 五态）与三协议 §9 的对应；`confirm` 事务（冻结+digest+插入三条 dispatch 行，不预选不过滤）是否与 CUT 基线 §4/§3.2 步骤 6 一致；预留过期重预留、ACK 未决不新预留、长期 `submitted` 不转 `failed`、worker 并发 fencing 是否与 PC 0.1.1 §8/§9.3 一致。
- 回调接收与 Task 请求接收：`/v1/cut/callbacks/{kb|pc|projc}` 与 `/v1/cut/task-requests/{kb|pc|projc}` 的幂等/冲突/未知 UUID 行为；Task 请求「先持久创建 Task 后响应」、同键同指纹回原 `task_ref`、异指纹 409；`cut_task_request` 的 `task_ref` 与现有 Task 表如何衔接（是否缺外键/状态耦合说明）。
- 与既有机制的边界：不复活 `kb`/`pc`/`projc`/`platform` schema 与旧快照分析链；Goal-chat handoff `cut_id` 维持 null；残留 SQL 引用（`crates/pm-ai/src/capability_projection.rs`、`crates/pm-application/src/visualization/resolver.rs`）不在本任务清理；用户/前端 API 草案路由仅作示意。

### D. 认知角色源码分析 → CUT 草案（DEV-TASK-181）
- 角色选型：`project_cognition` 为 MVP 主角色、`product_cognition` 后续、`knowledge_manager` 不承担源码分析——是否与 13 角色目录职责一致；`ai_role_template.category` 归属建议；`role_key` 无枚举 CHECK、`category` 8 枚举 CHECK 的事实是否支持 WP-C 仅靠「种子清单+迁移插入行」接入。
- 执行载体：推荐「项目 AI 团队 Task 执行（人力触发、只读分析、不自动确认）」是否可行（复用现有 Task 执行/AI 团队成员执行链的能力与权限边界是否有缺口）；输入契约/输出契约草案字段是否足够冻结到可评审。
- 证据约束：`repo_id`+`commit_sha`+`path`+`line_start/line_end`+可选 `quote_sha256` 的机械核验是否可实现；`mismatch` 建议阻断确认 vs 仅告警的取舍；「无法核验的主张须标推断」如何落到 schema/payload。
- 确认门：仅人类会话主体可确认（拒绝服务身份/机器 token）；用户编辑后 LLM 复核义务（基线 §3.2 步骤 4）如何记录与强制；草案不自动确认是否在所有入口（导入/手工/后续 Goal-chat）一致。

### E. AMP-1 跨边界 payload 内容模型候选（DEV-TASK-181 §4）
- 候选字段（`cut_id`/`tenant_id`/`title`/`summary`/`statement`/`rationale`/`source`/`evidence`/`relations`/`created_at`/`frozen_at`）是否覆盖 PC/ProjC/KB 三边界已记录的 payload 必需项（至少 `cut_id`、租户上下文约定、正文结构、来源溯源字段）；与 PC 0.1.1 §5.6 的解析级/建模级规则（标识符与时间戳一律字符串）如何挂接；与 PC/ProjC/KB 实际消费需求的映射与缺口。
- 是否有越权：AMP-1 仅为候选文本，未经修订提案流程不得生效；候选是否被三份文档误当作已冻结模型使用（请逐处核查）。

### F. 安全、权威与不变量
- 请求 UUID 仅选择器不是授权；每方向独立 Service JWT（TB-002/TB-004，`sub`/精确 `aud`）；`tenant_id` 作为 AI-PM 权威传输上下文，KB 域内租户语义留白（Q-2）；凭证/环境 URL 零出现（D15-4）；日志/审计字段不泄令牌；JCS 拒绝重复键/非有限数/未配对 surrogate；无跨服务事务/全局回滚。
- 三服务结果独立、可并列展示而不引入全局业务状态；`discarded` 是正常终态，临时失败不得映射 `failed`。

### G. 文档间一致性与事实精度
- 三份文档之间、与 PC 0.1.1 / ProjC 0.1.0 / CUT 基线之间的字段名、路径、错误码、C 编号引用、状态名是否逐处一致（请抽查/全查交叉引用）。
- 对 `congition@f8b748b`、`ai-pm@a47db0d5`、`KB V1 设计基线` 的事实陈述（文件/行号/迁移编号/角色种子）是否准确，无过时或臆测（作者自检已修正：ai-pm 基线更新为 `a47db0d5`，迁移已至 `0083`；请复核是否仍有残留）。

## 4. 输出要求

- 报告写入 `result/DEV-TASK-180/DEV-REVIEW-149-独立评审报告-2026-12-28.md`（中文）：头部**独立性自述** + 输入 blob 清单 + 逐问题结论（A–G）+ 发现表（**BLOCKER / MAJOR / MINOR**，附文档与章节引用、影响、建议处置）+ **Owner 待裁项建议单列**（三份文档 Q 清单逐项：采纳推荐 / 修改 / 另裁 + 理由；KB-CUT 是否达可批准 Approved 建议）+ 总体结论（对三份产出分别给出 **APPROVE / APPROVE WITH CHANGES / CHANGES REQUIRED**）。
- 在 `result/DEV-TASK-180/README.md` 与 `result/DEV-TASK-181/README.md` 各追加本报告一行索引（同一报告跨两任务）。
- 评审报告≠Owner 批准；Review 通过不自动构成 Owner 验收或实现授权。

## 5. 范围与授权边界

- 纯文档评审 + 源码只读核对；**不授权**修改三份候选/协议记录/任何实现仓文件；不授权实现、建分支/PR、合并、部署；dev-ai-om 写入仅限评审报告与本请求/索引行。
- 评审期间若发现与 CUT 基线或已批准协议（PC 0.1.1 / ProjC 0.1.0）语义冲突，按 BLOCKER/MAJOR 记录并给出修订处方，不得由评审方直接改文档。

## 6. 状态日志

- 2026-12-28: 评审请求由 WP-A 执行会话登记（`docs/开发/评审/DEV-REVIEW-149-…`），目标 blob 钉定于自检修订提交 `8321a948`（落在 dev-ai-om main 历史）：KB-CUT `6da5a317`、SDK 设计 `5b90a1d5`、ai-pm CUT 设计 `af04a5d4`；等待独立评审方执行。Actor：WP-A 执行会话。