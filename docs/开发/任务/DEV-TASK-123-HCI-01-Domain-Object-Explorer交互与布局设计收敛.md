# DEV-TASK-123 — HCI-01 Domain Object Explorer 交互与布局设计收敛

- Task ID: `DEV-TASK-123`
- Goal: `DEV-GOAL-001` — 持续开发与完善 AI-PM
- Type: **PRODUCT DESIGN + CONTRACT RECONCILIATION + INDEPENDENT REVIEW + DOCUMENTATION**
- Status: **Active — Owner 2026-12-23 授权推进设计收敛**
- Authorization: Owner 2026-12-23 “请推进”，并于 2026-12-23 明确授权 P1-01/P1-02 的逻辑服务契约设计与中央文档交付；不包含 API/DTO/schema 冻结、源代码/数据库/API 实现、CUT 操作或前端实现授权。
- Design target: Goal-chat Domain Object Explorer
- Governance repository: `Idevance/dev-ai-om`
- Future implementation repository: `Idevance/ai-pm-frontend`
- Last Updated: 2026-12-23

## 1. Objective

将 Owner 与助手围绕 Domain Object Explorer HTML prototype V0.1–V0.5 形成的产品决定收敛为正式设计基线。设计必须与现有技术/View Model 契约保持一致；发现语义冲突或缺少权威数据支撑时，明确登记，不得擅自补造 ProjC/Goal-chat 能力。

## 2. Governing decisions

- Goal-chat 使用统一 Domain Object 集合；切换 Subject 不改变节点集合。
- Subject activation 是 Goal-chat 侧独立关系；同一对象可被多个 Subject 激活，各 Subject 状态互不传播。
- ProjC 是 Domain Object 唯一权威来源；KB、PC 不是并列对象权威。
- 当前 Subject 激活对象向中心聚合；共同激活对象在当前激活集合内优先靠近中心。
- 未激活对象保留并降低透明度；Unknown / Unavailable 不伪装为 Inactive。
- 关系线采用 UML-inspired 表达并支持端点 multiplicity（如 `1..*`），但只表达权威契约实际提供的语义。
- 用户可拖动对象避开遮挡；拖动后自动锁定，自动布局只调整未锁定对象；支持解除锁定与重置。
- Subject 切换时未锁定节点平滑重新布局，锁定位置保留。
- 对象详情只读；领域修改继续受 AI-PM CUT 与 ProjC 自身治理约束。
- Alpha 简化优先，不引入重型布局依赖，不扩展为 UML 编辑器。

## 3. Scope

1. 编制 [Domain Object Explorer 交互与布局设计 V0.1](../../设计/HCI-01-Goal-chat-Domain-Object-Explorer-交互与布局设计-V0.1.md)。
2. 对照 DEV-TASK-118 技术契约与 DEV-TASK-119 Domain Context 契约，核验统一对象集合和 Subject 激活读取语义。
3. 只读核验 ProjC 当前关系模型/契约是否明确提供关系方向、kind、端点 multiplicity。
4. 定义自动布局优先级、确定性、碰撞处理、Subject 切换过渡和手工位置锁定行为。
5. 定义视觉状态、只读详情、关系线、多重性与悬空关系验收标准。
6. 形成源契约核验报告并准备独立设计评审。\n7. 在 Owner 后续授权下，形成 P1-01 Goal-chat 统一对象集合成员逻辑契约与 P1-02 ProjC 关系逻辑/读取契约候选；仅限 dev-ai-om 中央文档，不冻结线路契约。

## 4. Non-goals

- 不修改 ai-pm-frontend 代码，不改 PR #13，不合并或转换 PR 状态。
- 不实现 Workspace 正式集成，不启动后端激活 API/持久化实现。
- 不修改 ProjC / PC / KB 权威内容、schema、API 或 Git 数据。
- 不新增/冻结 CUT 协议或执行任何 CUT。
- 不实现 Three.js，不引入 d3-force 等布局运行时依赖。
- 不把 HTML fixture 的关系类型、方向、多重性或跨 Subject 统计当作生产证据。

## 5. Source baselines

- `Idevance/dev-ai-om/main@872deae647719c2871e3141e936781065b775149`（任务启动时）。
- DEV-TASK-118 与 [Domain Object 可视化技术设计/View Model 契约 V0.1](../../设计/HCI-01-Goal-chat-Domain-Object-可视化技术设计与-View-Model-契约-V0.1.md)。
- DEV-TASK-119 与 [Domain Context 数据契约 V0.1](../../设计/HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md)。
- `Idevance/congition/main@3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5`。
- ai-pm PR #83 head `2a9ea04336b320e1384ebc6ac2ea410faf246a04`。
- ai-pm-frontend PR #13 head `8459cdb72183800d80e1f2663a09f3baef0a5ab1`.

## 6. Deliverables

- D1：产品交互与布局设计候选 V0.1。
- D2：统一对象集合 / Subject activation / ProjC relation contract reconciliation 记录。
- D3：布局与手工交互验收矩阵。
- D4：独立设计评审请求包及 Owner 决策摘要。

## 7. Acceptance criteria

- [ ] 切换 Subject 时 Goal-chat 统一 Domain Object 节点集合保持一致。
- [ ] 激活状态按 Subject 独立；多个 Subject 可共享同一对象身份。
- [ ] Active / 其他 Subject Active / 全部 Inactive / Pending / Unknown / Unavailable 语义清楚；数据不完整时不推断跨 Subject 状态。
- [ ] 当前 Subject Active 对象中心聚合；共同激活对象获得更高中心优先级。
- [ ] 未激活对象透明度降低但仍可读；关系与对象身份不因布局改变。
- [ ] Subject 切换时未锁定节点平滑布局，锁定节点位置保持。
- [ ] 手工拖动自动锁定；可解除锁定；重置只清除视图偏好。
- [ ] 碰撞处理不得移动用户锁定节点；不能解决时明确提示。
- [ ] UML relation kind / direction / aggregation / composition / multiplicity 仅按权威数据表达。
- [ ] 多重性按端点呈现；无数据不推断默认值。
- [ ] 悬空关系不伪造目标节点。
- [ ] 详情只读，CUT 边界与 ProjC 唯一权威来源保持不变。
- [ ] 与现有技术契约的矛盾/缺口已明确登记，未静默扩展 DTO/API。\n- [ ] P1-01 统一对象集合成员契约与 P1-02 ProjC 关系逻辑/读取契约候选已交付，且未将候选误称为已批准或已实现。
- [ ] 独立评审结果与 Owner 设计接受状态明确记录。
- [ ] 未发生实现、合并、后端契约冻结或 CUT 操作。

## 8. Current findings

- DEV-TASK-119 Domain Context V0.1 的 Subject domain-object 列表只解析该 Subject 的 active refs；未定义 Goal-chat 全局对象集合或跨 Subject 激活摘要。
- DEV-TASK-119 §2.3 / §8 R-5 明确 alpha 不提供 `relations`。
- `Idevance/congition/main@3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5` 是 clean rewrite skeleton；README 声明服务代码、schema、API 尚未建立。
- 当前不能证明生产关系方向或 endpoint multiplicity 已可读取；旧 ProjC 历史基线不能自动作为新服务契约。
- 详细证据见 [Source Contract Reconciliation Report](../报告/DEV-TASK-123-Domain-Object-Explorer-源契约核验报告-2026-12-23.md)。

## 9. Authorization boundary

Authorized:
- Read-only GitHub inspection of relevant repositories, branches, PRs, docs and model contracts.
- Create/update design, task and review-preparation documentation in `Idevance/dev-ai-om`.
- Prepare independent review request and Owner decision summary.

Not authorized:
- Any frontend/backend source code, test, schema, migration, API or deployment changes.
- Any ProjC/PC/KB authoritative content mutation.
- PR #13 merge, ready-for-review transition, branch changes or Workspace integration.
- CUT creation, confirmation, dispatch or consumption.
- Production/shared database operations.
- Creating/activating a subsequent implementation Task.

## 10. Execution log

- 2026-12-23: Created under Owner “请推进” for bounded product design, read-only contract reconciliation and independent review preparation.
- 2026-12-23: D1 candidate V0.1 prepared.
- 2026-12-23: D2 source reconciliation completed. The unified Goal-chat object set conflicts with the existing Subject-scoped active-only list endpoint; relation fields, direction, multiplicity and cross-Subject activation summary lack current production contract evidence. See the linked source reconciliation report. Service-contract revision and implementation remain unauthorized.
- 2026-12-23: D4 independent review request prepared and corrected after PR #46 mainline merge: [DEV-REVIEW-079](../评审/DEV-REVIEW-079-Domain-Object-Explorer交互与布局设计独立评审请求-2026-12-23.md), pinned to accepted mainline design blob `ee4b8ac20314f8d26736e9b8bf469879b9837a3e`. The stale pre-acceptance target was superseded. Independent review result pending.

- 2026-12-23: Author-side design review completed (NOT INDEPENDENT): no redesign-level defect identified; recorded P1-01 unified Goal-chat membership source and P1-02 ProjC relation contract as implementation prerequisites, and clarified P2-01 availability layers, P2-02 deterministic layout tie-break/collision fallback, and P2-03 Explorer-instance session lifetime. Details are in design §10.2 and the author self-check report. Independent DEV-REVIEW-079 remains pending; Owner design acceptance is now recorded as ACCEPT WITH CONDITIONS in the design document §12; implementation authorization remains not granted.

- 2026-12-23: Owner explicitly authorized P1-01/P1-02 **logical service-contract design only**. Delivered central candidates:
  - [P1-01 — HCI-01 Goal-chat 统一 Domain Object 集合成员契约 V0.1](../../设计/HCI-01-Goal-chat-统一-Domain-Object-集合成员契约-V0.1.md), exact blob `31c3cb73978a5518adbafc36865b9288584ddc51`, status DRAFT.
  - [P1-02 — ProjC 技术关系逻辑与读取契约 V0.1](../../认知/ProjC-技术关系逻辑与读取契约-V0.1.md), exact blob `a351bc59619b4a2a1f6af211e171d3febaa96d9f`, status DRAFT.
  - P1-01 makes ProjC the sole technical DomainObject membership authority and keeps Subject activation separate. P1-02 specifies required relation identity/revision, kind, endpoints/roles, direction, multiplicity and explicit aggregation/composition semantics.
  - Both documents explicitly leave wire/API/schema details TBD and preserve the no-code/no-database/no-CUT boundary. M-01…M-06 and R-01…R-10 remain implementation blockers.
  - DEV-REVIEW-079 remains a separate independent review gate for the accepted product interaction/layout design; it is not replaced by these contract candidates.

  - [DEV-REVIEW-080](../评审/DEV-REVIEW-080-P1-01-P1-02-逻辑契约独立评审请求-2026-12-23.md) prepared for non-author review of the two exact P1 contract blobs; review result pending.



- 2026-12-23: DEV-REVIEW-080 非作者独立评审报告已提交，结论 **CHANGES REQUIRED**（独立性 INDEPENDENT）。IR-03 已由评审中的 P1-01 identity-boundary 增量修订实质解除；IR-01/IR-02 两项 P2 仍开放；IR-04/IR-05/IR-06 为非阻断 P3。报告 blob `e6803d48909ffab7ffe32c96033fff6f5736490f`。
- 2026-12-23: Owner “go”后完成 IR-01/IR-02 作者侧有界文档修订：P1-01 明确 Subject 切换/activation 本身不改变 membership；Subject/CUT 驱动纳入与当前产品不变量冲突，未来改变须同步修订产品设计；新增 M-09，明确可见但非成员端点的关系组合规则，并在 Owner 决定前采用整条关系隐藏的保守候选。P1-01 新 blob `c8fbd4132c62d5e93a8d4f649398676a4634574f`，commit `7e360d062f3221a5278a1681e0774a669b32970a`。
- 2026-12-23: DEV-REVIEW-080 请求已刷新到 P1-01 新 blob；P1-02 目标保持 `aad3865cf686e16ce208663f872fccb8dbf9b1e5`。定向复核待执行；若由原评审会话复核，必须标记 NOT INDEPENDENT。IR-01/IR-02 尚未被标记为已关闭，Owner 接受仍待定。无代码/API/DTO/schema/数据库/CUT/PR 生命周期变更。

## 11. Closure

Close only after D1–D4 are delivered, independent review disposition is recorded, and Owner design acceptance is explicit. P1-01/P1-02 contract candidates additionally require DEV-REVIEW-080 disposition and Owner acceptance before service-contract freeze or implementation. Implementation requires a separate Owner-authorized task.

- 2026-12-23: DEV-REVIEW-080 author-participated review completed and recorded at [DEV-REVIEW-080 作者参与审查报告](../评审/DEV-REVIEW-080-作者参与审查报告-2026-12-23.md), verdict **CHANGES REQUIRED / NOT INDEPENDENT**.
- 2026-12-23: Author-side remediation completed in the two logical candidates and aligned design/task records. P1-01 no longer assumes full Project inventory membership; it separates ProjC object facts from Goal-chat membership policy and leaves the latter to Owner decision, including membership lifecycle and cross-Project deduplication. P1-02 now distinguishes Unknown direction from Explicitly Undirected, separates two multiplicity meanings, binds relationship revisions to immutable kind-definition revisions, and applies default non-disclosure for inaccessible endpoints. Exact target blobs are refreshed in DEV-REVIEW-080. This remains author-side work, not independent review or Owner acceptance; no API/schema/code/CUT implementation authorized.

- 2026-12-23: DEV-REVIEW-080 second author-participated adversarial pass found F-06 (P1) in Explorer dangling-relation presentation and F-07/F-08 (P2) in ProjC endpoint visibility/error-boundary wording. Remediated: Explorer §3.3 now hides the entire relation across graph/details/counts/filters/search whenever any endpoint is not visible or visibility is uncertain; ProjC contract distinguishes internal resolution/authorization diagnostics from uniform caller-visible behavior and records O-02 default hiding as decided, with internal diagnostics/consistency deferred and anonymous representation gated by security review + explicit Owner approval. NOT INDEPENDENT; non-author review remains pending. No API/schema/code/CUT implementation authorized.


- 2026-12-23: DEV-REVIEW-079 bounded finding disposition authorized by Owner “go”. Design §2.1/§2.3/§3.2/§4.1/§6/§10.1/§10.4 updated for F-01 and F-03…F-05; F-02 identity/canonical-authority discrepancy explicitly registered and deferred to P1-01 contract reconciliation (not silently resolved). Source reconciliation report PR #13 head refreshed to live `3f87415c4b9a4b509778507842c9191bde64750a`. Owner confirmation pending. No code/API/DTO/schema/CUT/PR lifecycle change; DEV-REVIEW-080 remains independent and pending.


- 2026-12-23: DEV-REVIEW-079 F-02 follow-up remediation completed across P1-01, View Model, Domain Context and Explorer design. Explorer identity is fixed to `PROJC` / lowercase `projc/...`; generic `delivery/...` refs remain valid only in the broader Domain Context resolver and are excluded from Explorer membership. ProjC cross-Project object ID uniqueness remains unproven and explicitly blocked in P1-01 M-08. New P1-01 blob `31c3cb73978a5518adbafc36865b9288584ddc51`; View Model blob `9524af68bf1d0c6a4639e40e43a3b929e00723c2`; Domain Context blob `dd0e5d1323d6b763a167e659eb98c9eac949e598`; Explorer design blob `e8829534eafcd2ca619ccae3419d949bc54b91bb`. DEV-REVIEW-080 request retargeted to the new exact P1-01 blob; independent review still pending. No API/DTO/schema/code/CUT/PR lifecycle change.

- 2026-12-23: IR-01 / IR-02 作者侧定向复核已完成，**PASS（NOT INDEPENDENT，仅文本一致性检查）**。记录：`docs/开发/评审/DEV-REVIEW-080-IR-01-IR-02-作者侧定向复核记录-2026-12-23.md`，commit `41db89ea0f71efbf87ecacb7607f972c44756081`。确认 P1-01 §1/§3/§3.2/§4/§8 row 1 对 Subject switch、activation 与独立 membership event 一致；P1-01 §8 row 9/M-09 与 P1-02 §5/§10/§11/R-07 的 membership predicate 和 endpoint authority/visibility predicate 可独立并行适用。该结果不替代独立复核，不关闭原报告 CHANGES REQUIRED；另一全新未参与修订的会话独立复核仍待执行。P1-01/P1-02 仍 DRAFT，Owner 接受与实现授权均未发生。
- 2026-12-23: DEV-TASK-124（IR-01/IR-02 有界契约修订）执行会话 pickup 后因 §2 基线漂移记 **STOPPED**：作者侧提交 `7e360d062f3221a5278a1681e0774a669b32970a` 已在任务创建 8 分钟后将 P1-01 从 `31c3cb73` 取代为 `c8fbd413`（IR-01/IR-02 作者侧有界整改 + M-09），触发契约硬停止条件；A1–A12 未达成，不宣称达成。控制会话裁定由 **DEV-TASK-125** 取代。DEV-TASK-125 在 `c8fbd413` 基础上完成 IR-02 消费侧关系过滤防旁路补充（仅 §8 关系行 / M-09 / 版本记录；provider 可见性 × consumer membership 双门槛、不泄露范围扩展到分页/游标/排序/元数据/聚合/缓存投影、membership 过滤为消费侧呈现规则而非 ProjC ACL），P1-01 当前 blob `7a5a9cf63f2ccf8e118b742d9f80e910dc7c4011`（commit `314449bd0115ba1430ed74524f819cf6ee9325df`）；DEV-REVIEW-080 请求已钉定新 blob（blob `27f7d338feca8479da86bf19efa02449d03b3c35`，commit `7cf71fdc`）并在 §6.1 补全旁路复核清单。IR-01 文字未动；P1-02 保持 `aad3865cf686e16ce208663f872fccb8dbf9b1e5` 未变。定向复核待执行（原评审者复核须标记 NOT INDEPENDENT）；原独立评审 CHANGES REQUIRED 结论未被关闭；Owner 接受与实现授权均未发生。
