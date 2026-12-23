# DEV-DECISION-016 — PC V1 设计 N-01 处置：manifest 决策绑定采用 decision_id + freeze-commit OID

- Status: **CONFIRMED BY PROJECT OWNER**（2026-12-23）
- Date: 2026-12-23
- Parent Task: [DEV-TASK-067 — 产品认知 V1 服务设计](../任务/DEV-TASK-067-产品-认知-v1-服务-设计.md)
- 触发来源: [DEV-REVIEW-067 正式独立评审](../评审/DEV-REVIEW-067-PC-v1-服务-设计-候选-独立-评审-结果-2026-12-23.md)（PASS WITH FOLLOW-UP）发现 **N-01（MAJOR）**：候选 §14.2 manifest preimage 引用 `decision_hash`，但候选从未定义 decision 记录的哈希 preimage、域分离前缀、字段集与 golden vectors——manifest 的批准绑定字段不可跨语言复现；评审者明确「Owner 冻结 §14.2 profile 前必须处置，不得在实现期静默解决」。
- Authority source: Owner 于 2026-12-23 针对控制会话提交的两选项裁决问题（① 定义 `PC-DECISION` preimage；② 改用已定义绑定）答复「**按你推荐**」——采纳控制会话推荐选项 **②**。

## 1. Decision

| 编号 | 决策 |
|---|---|
| D16-1 | **manifest 的决策绑定 = `decision_id` + 决策 freeze-commit OID 引用**（按候选 §14.9.3 的 Decision commit 语义），**不定义 `PC-DECISION` 哈希 preimage**。manifest preimage 中的「精确 decision_id/decision_hash」字段修订为「精确 decision_id + 决策 freeze-commit OID」。decision 记录本身是不可变 Git 工件：其身份由 `decision_id` 定位、内容完整性由所在 freeze commit 的 blob OID/tree 校验，manifest 成员校验已按 blob_oid 对 publication commit tree 闭合，无需第三套哈希 profile。 |
| D16-2 | **§14.9.6 回执字段同步**：持久记录中的「decision ID/hash」改为「decision ID + 决策 freeze-commit OID」。§14.2 golden-vector 义务维持两条（PC-PROPOSAL、PC-MANIFEST），不新增 PC-DECISION 向量。 |
| D16-3 | **本裁决关闭 N-01**；§14.2 canonicalization profile 的其余字段集与 golden vectors 仍属 [DEV-REVIEW-067 结果](../评审/DEV-REVIEW-067-PC-v1-服务-设计-候选-独立-评审-结果-2026-12-23.md) §3 所列 Owner 开放项，随候选 §12/§14.8 决策包一并裁决。本裁决**不构成**候选整体 ACCEPT、不授权 PC 服务实现、数据库选型、schema、API、迁移或部署。 |

## 2. 待 Owner 明确的事项

- 无新增。候选 §12 第 2–10 项及 §14.8 各项维持开放（含 §14.2 profile 的字段终集与 golden vectors 终版）。

## 3. Governance

- 落地物（同日，控制会话）：候选 §14.2/§14.9 修订（含修订记录标注 D16）、[DEV-REVIEW-067 结果](../评审/DEV-REVIEW-067-PC-v1-服务-设计-候选-独立-评审-结果-2026-12-23.md) 与请求 §11 的 N-01 处置注记。
- 文档职责修订；不修改 congition/ai-pm 任何源代码。

## 4. 修订记录

- 2026-12-23：首次记录（Owner 会话答复「按你推荐」，采纳选项②）。
