# DEV-TASK-169 — React 前端架构独立评审整改

- Task ID: DEV-TASK-169
- Goal: DEV-GOAL-001
- Type: ANALYSIS + DESIGN + REVIEW PREPARATION + DOCUMENTATION
- Status: In Review
- Authorization: Authorized — Owner 2026-12-26 明确授权启动不依赖 OD-01…OD-04 的独立整改 Task；仅限架构设计修订、只读审计、治理文档和结果归档
- Last Updated: 2026-12-26
- Owner: Idevance Frontend Owner；协调角色：项目控制会话
- Execution Links: [Governance Issue #58](https://github.com/Idevance/dev-ai-om/issues/58)；[Parent DEV-TASK-165 / Issue #54](https://github.com/Idevance/dev-ai-om/issues/54)；[Owner Decision Record](../../../result/DEV-TASK-165/OWNER-DECISION-RECORD-V0.1.md)
- Result Directory: result/DEV-TASK-169/
- Related: DEV-TASK-165（父架构设计）；DEV-TASK-166（UX 输入）；DEV-TASK-167（独立 App Shell 实现，仅观察兼容性）
- Source baseline (2026-12-26): dev-ai-om source snapshot eeaa45a0437136f9780fbbae22205421732ccf36; ai-pm master a226774d64a5c0af5de09beeec98c89343aa85c7; ai-pm-frontend main 0d314bfbf97491f30b6f740fa915785c638d4109; frontend main 1943af3de255cc8d052484d6cfa2ec4a38880a7e; frontend PR #7 head 4182394dd457aabf7ac0ce89745a38639c5024da. File-level blob SHAs and evidence are in result/DEV-TASK-169/SOURCE-BASELINE-AND-FINDING-RECONCILIATION-V0.1.md.

## 1. Objective

对 DEV-TASK-165 的独立架构评审报告（NEEDS REVISION）执行有界整改，形成可供独立复核的架构设计修订版。此 Task 只修订设计/治理产物，不触碰任何实现仓库。

## 2. Scope

1. **R-01 — Goal-chat structured response contract**：依据真实 metadata.goal_chat_envelope 与后端当前契约，重写 Goal-chat 结构化响应设计；不得将旧域八类 InteractionEnvelope 混作 Goal-chat 专属协议。
2. **R-03 — Product / Project routing**：补全 Product URL、全局路由层、Product / Project 上下文派生及旧 Vue 路由映射；遵循已批准 DEV-决策-025/026，并核对 DEV-TASK-166 输入。
3. **R-06 — i18n / themes**：补齐国际化与暗/亮主题方案，包括语言资源迁移、协议枚举显示、日期数字格式、语义 theme tokens、系统/用户偏好和验收策略。
4. **R-07–R-20**：建立完整整改追踪矩阵，逐项区分设计修订、证据补充、接受限制、Owner 决策依赖或另立后端任务；保留原始 finding 级别与评审意见。
5. 修订 DEV-TASK-165 候选设计、证据索引和独立复核请求，固定精确 blob/commit。

### Owner decisions — authoritative and already decided

- **OD-01=A / R-02**：REST-first Alpha 与既有消息读端点条件轮询，遵循 Owner Decision Record 中的等待、未知态和 worker-readiness 约束。
- **OD-02=A / R-04**：兼容现有 Bearer access/refresh 与 IAM refresh 作为设计方向；安全、生命周期、登出/租户清理、跨应用拓扑和私有 SDK/CI 验证仍是 Connected gate。
- **OD-03=A / R-05**：保留 V1 Shell，包括持久化 Project-bound AI Chat；DEV-TASK-166 V0.2 必须调整并独立 UX 评审。
- **OD-04=B / R-15**：后端审计模型和可查询/可验证证据是相关受保护 Goal-chat 写操作进入 Connected Alpha 的前置条件；须另立后端任务，但本 Task 不创建或实现该任务。

以上四项已由 Owner 于 2026-12-26 分别裁决：OD-01=A、OD-02=A、OD-03=A、OD-04=B。后续修订必须严格反映 Owner Decision Record；不得把决定扩大为实现授权。

## 3. Non-goals

- 不修改 Idevance/frontend、Idevance/ai-pm-frontend、Idevance/ai-pm、Idevance/congition 的源码、依赖、配置、测试、API、schema、protocol、数据库或部署。
- 不启动业务实现，不创建实现分支/PR，不执行 merge、release 或 deployment。
- 不替 Owner 裁决尚未决定的事项；截至 2026-12-26，OD-01=A、OD-02=A、OD-03=A、OD-04=B 均已由 Owner 正式裁决。
- 不改变 Vue 前端现行生产入口或退役状态。
- 不把架构修订、独立复核或设计接受解释为实现授权。

## 4. Inputs and constraints

- DEV-TASK-165 / Issue #54。
- Independent Architecture Review Report V0.1，提交 634eefdb4ff89b846fabbe7e593900b85b33f2f3，Verdict NEEDS REVISION。
- Owner Decision Record V0.1，当前版本记录 OD-01=A、OD-02=A、OD-03=A、OD-04=B（均为 2026-12-26）。原始创建提交 0ab2665d7867d8fd6e44779be319d8de1bf229ec。
- DEV-TASK-166 / Issue #55 的 React-native UX 输入；OD-03=A 已确认 V1 Shell 继续作为 React 新前端基线；DEV-TASK-166 V0.2 须调整并独立 UX 评审。
- DEV-TASK-167 / Issue #56 仅作为并行实现兼容性观察，不在本 Task 修改范围。
- 后端 API、Goal-chat、Envelope、认证和授权事实以重新核验的源码/协议为准；不得虚构端点或 wire semantics。
- 遵守 dev-ai-om 的 protocol-first、default-deny、server-authority、Human Gate 与任务授权边界。

## 5. Deliverables

1. 修订后的 React Frontend Architecture Design。
2. 修订后的 AI Interaction Runtime / Goal-chat structured response contract。
3. Product / Project route and context model + legacy route mapping。
4. i18n / theme architecture decision。
5. R-07…R-20 remediation & evidence matrix（含 R-15 后端缺口边界）。
6. 更新 DEV-TASK-165 Result Archive、source provenance、decision/evidence links。
7. Independent targeted re-review brief：至少覆盖 R-01、R-03、R-06，并随检 R-07…R-20；R-02/R-04/R-05/R-15 只核查是否被越权裁决。
8. CR-01…CR-04 response matrix，含精确修订位置、来源证据、未关闭事项和责任边界。
9. 将精确候选版本提交独立评审；本 Task 不包含 Owner 最终架构验收。

## 6. Verification baseline

- 先重新固定治理仓库、前后端、DEV-TASK-166 及相关协议/决策的精确 commit/blob；历史 SHA 只作为评审时证据，不自动视为当前 HEAD。
- 对 R-01：逐项映射实际 Goal-chat payload/schema、后端解析/校验/持久化和 UI 消费；区分 Goal-chat envelope 与通用八类展示 Envelope；未知版本 fail-closed/降级行为明确。
- 对 R-03：路由矩阵覆盖旧 Vue 路由族、React Product/Project URL、全局层、深链刷新/直达、上下文派生及授权边界；所有路径均有证据或标注未实现。
- 对 R-06：列出语言资源来源、枚举翻译、locale formatting、HTML lang、语言偏好、硬编码检查、语义 tokens、主题偏好优先级、对比度和测试验收。
- 对 R-07…R-20：每个 finding 记录原始级别、事实、修订/处置、证据、残余风险、责任方、是否需要 Owner 决策/独立后端 Task。
- 设计任务不要求运行实现测试；不得把未运行测试描述为通过。必要时执行只读文档/源码一致性检查并记录方法。
- 独立复核针对固定精确候选版本；任何后续改动必须更新 blob/commit 并重新评审相关范围。

## 7. Acceptance criteria

- [ ] R-01、R-03、R-06 的修订有真实源码/API/已批准决策证据，不引入虚构端点或协议。
- [ ] R-07…R-20 每项都有明确 disposition、依据、剩余风险和责任边界。
- [x] OD-01=A、OD-02=A、OD-03=A、OD-04=B 均已记录；所有候选和评审材料必须与 Owner Decision Record 一致。
- [ ] 设计候选、评审 brief、Result Archive 与 DEV-TASK-165 状态引用一致，精确 commit/blob 可复核。
- [ ] 独立评审未完成前不得标记整改完成；不得自动推进实现。
- [ ] 所有实现仓库保持未修改，Vue 生产入口保持不变。

## 8. Dependencies and risks

- Dependencies: DEV-TASK-165 / Issue #54；DEV-TASK-166 / Issue #55；DEV-TASK-167 / Issue #56（观察性依赖）；Owner Decision Record OD-01…OD-04。
- Risks: 旧基线漂移；DEV-TASK-166 V0.2 尚未按 OD-03=A 修订并独立 UX 评审；Goal-chat payload/action 事实被误读；OD-02 安全证据尚未通过；OD-04 后端审计 inventory/model/query evidence 尚未建立；架构候选与 DEV-TASK-167 App Shell 演进不同步。
- Stop conditions: 发现必须改变 API/wire/认证/授权/审计语义才能完成设计；与已验收 IA/HCI-01 冲突；需要修改实现仓库；或需要对仍待决的 已裁决事项之外的新 Owner 决策时，记录证据并请求 Owner。

## 9. Authorization boundary

- Authorized actions: 对相关仓库和治理材料进行只读审计；在 Idevance/dev-ai-om 内修订 DEV-TASK-165 架构候选、DEV-TASK-169 Task/Result Archive、评审 brief、索引及状态文档。
- Prohibited actions: 实现仓库源码/配置/API/schema/protocol 写入；实现分支/PR；merge/release/deployment；生产路由更改；替 Owner 裁决 OD-02…OD-04 或任何其他未授权事项。
- Authorization source: Owner 2026-12-26 本对话明确回复「授权」，同意启动此前明确列出的独立整改并按 dev-ai-om 流程创建 Task。
- Stop conditions: 见 §8；范围扩张必须另获 Owner 授权。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-26 | 项目控制会话 | 创建 DEV-TASK-169 治理 Issue | [Issue #58](https://github.com/Idevance/dev-ai-om/issues/58) |
| 2026-12-26 | 项目控制会话 | 建立 Task 契约与 Result Archive 索引 | 本文件；[result/DEV-TASK-169/README.md](../../../result/DEV-TASK-169/README.md) |
| 2026-12-26 | 项目控制会话 | 完成第一轮只读源码/决策基线复核 | [Source Baseline & Finding Reconciliation](../../../result/DEV-TASK-169/SOURCE-BASELINE-AND-FINDING-RECONCILIATION-V0.1.md) |
| 2026-12-26 | 项目控制会话 | 交付 R-01 / R-03 / R-06 候选修订与 R-07…R-20 处置矩阵 | [Architecture V0.2](../../../result/DEV-TASK-169/REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.2.md)；[Goal-chat contract V0.2](../../../result/DEV-TASK-169/GOAL-CHAT-STRUCTURED-RESPONSE-CONTRACT-V0.2.md)；[Routing V0.2](../../../result/DEV-TASK-169/PRODUCT-PROJECT-ROUTING-ARCHITECTURE-V0.2.md)；[i18n/theme](../../../result/DEV-TASK-169/I18N-THEME-ARCHITECTURE-DECISION-V0.1.md)；[R-07…R-20 matrix](../../../result/DEV-TASK-169/R-07-R-20-REMEDIATION-MATRIX-V0.1.md)；[Runtime V0.2](../../../result/DEV-TASK-169/AI-INTERACTION-RUNTIME-DESIGN-V0.2.md)；[Review brief](../../../result/DEV-TASK-169/INDEPENDENT-TARGETED-REVIEW-BRIEF-V0.1.md) |

## 11. Status log

- 2026-12-26: Created as **In Progress / Authorized** — Owner 明确授权独立设计整改。
- 2026-12-26: First-pass candidate delivered; coordinator-led review identified CR-01…CR-04.
- 2026-12-26: Owner confirmed all decisions OD-01=A, OD-02=A, OD-03=A, OD-04=B. Current remediation addresses CR-01…CR-04; independent re-review remains pending.

## 12. Completion / closure

只有完成 §7 全部验收标准、固定精确候选版本并通过所需独立复核后，才可提交 DEV-TASK-165 的 Owner 架构验收。DEV-TASK-169 完成不自动授权实现、PR 合并或部署。


## Owner decision update — 2026-12-26

All four Owner decisions are recorded in the authoritative Owner Decision Record: OD-01=A, OD-02=A, OD-03=A, OD-04=B. This does not expand the Task's authorization:

- OD-03=A retains V1 Shell and persistent Project-bound AI Chat while the migration target remains React `Idevance/frontend`; Vue retirement remains gated by separately governed migration and acceptance.
- OD-04=B requires a separate backend task for audit model/query evidence and blocks relevant protected Goal-chat writes from Connected Alpha until independently reviewed and accepted. This Task does not create or implement that backend task.
- OD-02=A is not security approval; the specified verification gates remain open.
- No implementation repository writes, implementation branches/PRs, merge, release, deployment, cutover or Vue retirement are authorized.


- 2026-12-26: Owner completed OD-01…OD-04 decisions (A/A/A/B).
- 2026-12-26: CR-01…CR-04 remediation candidate prepared in a governance-only branch. Subject `create` is explicitly unsupported by the current API; OD-02 detailed security/session design is deferred to a separately authorized task; OD-04 requires the backend audit task to produce and independently validate the complete protected-write inventory. See Result Archive and updated Review Brief for exact candidate pin.