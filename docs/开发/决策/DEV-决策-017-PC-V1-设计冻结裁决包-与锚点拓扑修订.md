# DEV-DECISION-017 — PC V1 设计冻结裁决包（P-1…P-13）与 §16 锚点拓扑修订

- Status: **CONFIRMED BY PROJECT OWNER**（2026-12-23）
- Date: 2026-12-23
- Parent Task: [DEV-TASK-067 — 产品认知 V1 服务设计](../任务/DEV-TASK-067-产品-认知-v1-服务-设计.md)
- 触发来源: [DEV-REVIEW-067 正式独立评审](../评审/DEV-REVIEW-067-PC-v1-服务-设计-候选-独立-评审-结果-2026-12-23.md)（PASS WITH FOLLOW-UP）确认候选与全部固定决策零矛盾后，控制会话按候选 §12 十项 + §14 三项关口残差整理冻结裁决包（P-1…P-13），呈 Owner 逐项裁决。
- Authority source: Owner 于 2026-12-23 会话逐项答复——P-1 细化边界后确认（美术权威归 PC；类型承载选 a）；P-2 答复「a」（ULID）；P-3 答复「b」并同步警示「未必有 Product，可能只有 Project」（锚点两要点 Owner 委托：「按照你推荐，我无法确认」，控制会话按推荐定案，沿 [DEV-决策-012](DEV-决策-012-071修订-规则-验收-覆盖.md) 委托先例，Owner 可推翻）；P-4 答复「按推荐」；P-5 答复「go」；P-6…P-13 答复「后面的按照推进」（整包按推荐）。

## 1. Decision

| 编号 | 决策 |
|---|---|
| D17-1 | **P-1 page/interaction 边界与美术权威**：两者保留在 PC，边界冻结——PC 拥有页面/交互的产品语义定义 + 产品级美术/视觉权威的**文本规范**（色彩/字体/间距/组件外观语义，含 Figma/资产外部引用；**美术资产文件本体不入认知语料**）；ProjC 拥有具体页面实现事实与按客户端实现清单。类型承载选 a：不新增美术专用类型（视觉约束进 `business_rule`、品牌决定进 `product_decision`、页面视觉要求内嵌 `page` 正文；`design_language` 待内容量评估）。客户端实现→PC 页面语义的关联机制归 ProjC 关系注册表设计（R-02/R-06），不冻结。 |
| D17-2 | **P-2 稳定对象 ID**：ULID，PC 服务本地生成（无中央签发，离线可用）；校验仍接受任何满足"不透明、非派生"的合规 ID（历史导入/手工不排他）；次级 slug 仅导航辅助永不作身份。落在 pc-catalog 已固化字符集内（DEV-REVIEW-067 §6 caveat 收口确认）。 |
| D17-3 | **P-3 仓库拓扑与布局（含基线修订）**：PC 为**每个锚点**运作一个独立 Git 仓库——锚点 = `product:<id>` / `platform:<tenant>`（平台级认知含共享能力目录，D15-8 落点）；仓库根 = 锚点根，稳定 ID 文件名（ULID）永不重命名；无语义类型目录；move 仅限文档重组走受治理修订；PC 每 anchor 一个 Workspace（对称于 ProjC 每 Project 一 Workspace）；**无产品的项目默认只有 ProjC、无 PC 内容，project 锚暂不引入**（不动 PC-PROD-01）；确切子目录清单随实现契约冻结；扇出/跨平台大小写归一预检为实现前置。**本项修订架构基线 [IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) §16**（原文"每认知服务一仓"→"PC 每锚点一仓"；修订注记已加基线 §16）；ProjC 维持一仓多 Project 目录不变。建仓为 Owner 的 GitHub 动作（SC-08 时首建 platform 锚仓库）。 |
| D17-4 | **P-4 修订引用序列化**：结构化 Git 可解析引用（仓库身份 + object_id + commit_oid + path@commit + blob_oid）；V1 不引入派生不透明 token；引用必须携带精确 commit + blob；跨服务 DomainRef `target_revision_id` 同序列化；语法转义细节随实现契约。 |
| D17-5 | **P-5 proposal/decision 表示**：提案冻结 = snapshot-member 文件 + proposal-freeze commit（snapshot path ≠ canonical path，双路径记录验证）；decision = 独立不可变记录引用 proposal_id + proposal_hash + freeze-commit OID（D16-1 口径）+ 服务端推导人类 Actor/Team 证据；提交后不可变、修订走新提案 ID；被拒提案留历史作审计。 |
| D17-6 | **P-6 版本编号与 manifest 序列化**：顺序整数版本（`v1`…，每锚点独立序列，单调不可跳号回退）；manifest 文件 = 其 JCS 规范化 JSON 逐字节存储，`manifest_hash = SHA-256(文件字节)`；manifest 不可原地修改，人类可读摘要由 INDEX.md 承担。 |
| D17-7 | **P-7 Evidence 表示**：内联（front matter `evidence_commit` + 正文精确引用）；V1 无独立 Evidence 对象类型或生命周期。 |
| D17-8 | **P-8 投影策略**：V1 从 Git-only（选项 A）起步；可重建投影（选项 B）待量化需要按候选 §9.2 保护条件再上；选项 C 维持拒绝。 |
| D17-9 | **P-9 运行持久化**：现在不选型；仅冻结约束——任何运行存储（CUT 接收幂等、Writer 租约/队列、发布回执）必须"支持性/可重建、永非内容或发布权威"；技术选型（含是否 PostgreSQL）随 PC 服务实现任务量化并经 Owner 批准。 |
| D17-10 | **P-10 CUT 集成与 cognition-fs 边界**：PC Worker 拥有全部领域决策；cognition-fs 仅文件操作能力（token/permit ≠ 业务授权 ≠ Git OID）；**CUT 线路集成契约（CUT V1 §14 TBD：传输/预留/摘要规范化）为实现前必做设计任务**（设计→独立评审→Owner 批准），未完成前 PC 服务实现不得启动。 |
| D17-11 | **P-11 canonicalization profile**：§14.2 字段集按现文冻结（含 D16-1 decision 绑定修订）；**golden vectors 为实现任务交付物**（实现前必须存在并跨语言逐字节验证）。 |
| D17-12 | **P-12 tombstone/归档/删除/保留**：保守默认冻结——无 tombstone 类型、无物理删除、退出仅经新完整快照省略表达、Git 历史不可改写；归档/删除语义与保留期限/GC 延后单独裁决。 |
| D17-13 | **P-13 Team 变更与成员资格竞态**：严格 fail-closed 姿态冻结为 V1 规则（决策时在线校验 + 发布前复验 + 平台 CAS/租约或强制披露残差窗口）；Team 变更细则与 membership revision/CAS 可用性延后，默认从严（无法证明决策时点资格即停）。 |
| D17-14 | **候选状态**：随本裁决，[PC V1 服务设计候选](../../认知/PC-V1-服务-设计-候选-2026-12-17.md) 全部开放事项已裁决或显式延后，状态升为**已批准（Approved）**（独立评审 PASS WITH FOLLOW-UP + 决策闭环 DEV-决策-015/016/017）。**批准不授权实现**：PC 服务实现需独立授权任务；硬前置 = D17-10 的 CUT 线路集成契约任务 + 每锚点建仓（Owner GitHub 动作）。shared_capability 命名/字段/读取路径与 designated 处置（SC-01…08）另报裁决包。 |

## 2. 待 Owner 明确的事项

- 无新增。显式延后清单见候选 §14.8 处置更新（golden vectors、运行存储选型、Team 变更细则、CUT 线路绑定、SC-01…08、D15-5、协议影响）。

## 3. Governance

- 本决策为文档职责修订与裁决记录：候选正文、基线 §16 修订注记、评审文件同步均由控制会话完成；不修改 congition/ai-pm 任何源代码，不授权实现、建仓、协议变更或任务派发。
- 前置依据：DEV-REVIEW-067 正式独立评审（独立代理，PASS WITH FOLLOW-UP）；候选 blob `c6e0e6f0` 的评审语义在裁决落地修订中保持不变（修订仅关闭开放项，不改变已评审语义）。
- Owner 委托说明：P-3 锚点两要点为 Owner 委托裁决（答复「按照你推荐，我无法确认」），沿 DEV-决策-012 委托先例记录；Owner 可推翻。

## 4. 修订记录

- 2026-12-23：首次记录（P-1…P-13 逐项裁决 + D17-14 候选状态 + §16 基线修订）。
