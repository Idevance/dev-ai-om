# DEV-DECISION-015 — DomainObject 权威归属与 PC/ProjC 跨域引用裁决

- Status: **CONFIRMED BY PROJECT OWNER**（2026-12-23）
- Date: 2026-12-23
- Related designs: [KB / PC / ProjC 独立重构架构基线 V1](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)（Owner 已确认，IV-COG-REWRITE-001）；[PC V1 服务设计候选 2026-12-17](../../认知/PC-V1-服务-设计-候选-2026-12-17.md)（DRAFT，含 F-01…F-07 评审修订与本次 D15 修订）；[ProjC 数据模型与治理基线 V1](../../认知/PROJC-数据-模型-与-治理-基线-V1.md)；[ProjC 技术关系逻辑与读取契约 V0.1](../../认知/ProjC-技术关系逻辑与读取契约-V0.1.md)（DRAFT）；[产品 PC 逻辑模型与领域引用契约 V1（WP-0）](../../设计/产品-PC-逻辑-模型-与-领域引用-契约-V1-2026-12-16.md)（已批准逻辑契约输入）
- Authority source: Owner 于 2026-12-23 针对项目控制会话提交的 PC/ProjC 现状审计与三项设计问题（DomainObject 归属 A/B 方案、公开服务/第三方组件认知、开发原则 TB 提名）答复「确认」——采纳会话推荐选项。

## 1. Decision

| 编号 | 决策 |
|---|---|
| D15-1 | **DomainObject 为单一概念，唯一权威 = ProjC**：DomainObject 指技术 DomainObject，其定义权威唯一归属 ProjC（具体化 [IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) §2.1）。PC 不得定义、复制或重定义 DomainObject；PC 需要表达对 DomainObject 的产品级关联时，仅以类型化引用（DomainRef `target_domain=projc` + canonical ref + 按需精确修订）指向 ProjC 对象。 |
| D15-2 | **PC 候选分类体系处置（A 方案）**：从 [PC V1 服务设计候选](../../认知/PC-V1-服务-设计-候选-2026-12-17.md) §4.1 候选分类体系**移除 `domain_object` 类型**；PC 侧业务/领域语言概念如确需表达，改用不混淆的新类型名（候选 `business_concept`），边界仍为「业务语言，不是持久化 schema、代码 struct 或 ProjC DomainObject」。PC 设计 §12 决策 1 的 `domain_object` 部分就此关闭；`page`、`interaction` 边界仍开放。 |
| D15-3 | **产品级服务/组件依赖认知的三层权威**：PC 记录**产品级使用语义**（哪些产品能力/功能使用哪些公开服务或第三方组件），以类型化引用指向 ProjC 所有的事实对象，不复制服务契约正文。分层：**wire 契约权威 = `Idevance/dev-ai-om /protocol/`**（跨仓库通信强制，AGENTS §1.3；ProjC/PC 引用协议 ID，不重定义线路语义）；**项目技术事实（服务身份、实现证据、第三方组件采用）= ProjC**；**产品使用语义 = PC**。 |
| D15-4 | **认知内容禁止环境相关绝对 URL**：PC/ProjC 认知内容不得记录 `http://gateway/...` 之类的环境绑定地址；应记录路由模式/协议 ID/契约对象引用。环境绑定值属部署配置，不属认知权威内容。 |
| D15-5 | **DomainObject 存储格式 = ProjC 服务专属开放决策**：正式冻结随未来 ProjC V1 服务设计任务。Owner 倾向：**Markdown 正文 + 内嵌 YAML fenced code block**（单一权威文件、可注释、diff 友好；YAML 1.2 与 JSON 兼容，机器校验可派生 JSON Schema）。本倾向不构成冻结。 |
| D15-6 | **两项开发原则提名为技术基线登记册候选强制项**：① 服务之间调用必须注册子服务；② 前端基础页面注册子服务。Owner 确认**提名方向**；精确规范语义（注册机制、注册位置、违例判定）**待 Owner 补充**——登记册先行记入 §5 待补盘点，语义补全并经 Owner 批准后升级为正式 TB 条目。idevance-http-client 原则已是 [TB-001](../../治理/技术-决策-基线-登记册.md)，不重复登记。 |

## 2. 待 Owner 明确的事项

| 事项 | 出处 | 说明 |
|---|---|---|
| D15-6 两项原则的精确规范语义 | D15-6 | 何时注册、注册到哪个机制/文件、违例如何判定；补全后升级 TB-016/017。 |
| D15-5 DomainObject 存储格式正式冻结 | D15-5 | 随 ProjC V1 服务设计任务正式决策（任务尚不存在）。 |
| `business_concept` 类型名与基数/身份规则 | D15-2 | 候选名已定方向；最终命名与语义随 PC 设计复审确认。 |
| ProjC V1 服务设计任务的派发与编号 | §3 | 任务尚未存在；激活需 Owner 另行授权。 |

## 3. Governance

- 本决策确认设计方向与归属裁决；**不授权任何实现、schema/API 冻结或任务派发**。
- PC V1 服务设计候选仍为 DRAFT，本次修订不改变其「待独立复审 + Owner 决策」状态。
- 落地物（同日由控制会话提交）：PC 设计候选 §15 修订、[ProjC V1 服务设计输入候选 2026-12-23](../../认知/ProjC-V1-服务-设计-输入-候选-2026-12-23.md)（新文档，DRAFT）、[技术决策基线登记册](../../治理/技术-决策-基线-登记册.md) §5 两条待补项。
- 在 ProjC 侧服务契约对象类型与关系 kind 注册表冻结之前，D15-3 的 PC 侧依赖引用语义是**消费方向**，不是引用格式冻结。

## 4. 修订记录

- 2026-12-23：首次记录（Owner 会话确认 D15-1…D15-6）。
