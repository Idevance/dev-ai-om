# DEV-REVIEW-145 — Product-wide 人工介入聚合读契约设计候选独立评审请求

- Review ID: `DEV-REVIEW-145`
- Parent Task: [DEV-TASK-141](../任务/DEV-TASK-141-Product-wide人工介入聚合读契约设计.md)（授权依据 [DEV-决策-020](../决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-4）
- Review Type: **Independent Design / Cross-Repository Contract Review**
- Status: **已委托执行中（2026-12-25，独立评审会话运行中；本文件为委托补登）；V0.2 定向复核：PASS（2026-12-25）；V0.3 delta 核验：PASS（2026-12-25）**
- Candidate: [Product-wide 人工介入聚合读契约设计候选 V0.1](../../设计/Product-wide人工介入聚合读契约-设计候选-V0.1.md)（blob `26044f22205a985b6921a35a1c13455dff0c834f`，交付提交 `2934b431`）
- Report（落点）: `docs/开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md`
- Review scope: design candidate and its cited frontend/backend source evidence; no implementation review or authorization is implied.

## 1. Review objective

独立评估聚合读契约候选是否：忠实于已验收基线（DEV-TASK-139 V0.2，DEV-决策-020）与 IV-ACCESS-001；"零第二权威 / 纯派生投影 / 谓词同点复用 / 回复链零改造"四项主张在 ai-pm 现实代码上成立；现状发现（含 §1.4 TEAM-COLLAB 已入 master 的重大发现）经独立实证。

## 2. Required review questions（委托时下达的九项）

1. 零第二权威：三类入队事项是否全部纯派生自现有权威表，无新建状态/重复生命周期；
2. 可见性谓词复用主张：同一判定点逐字复用在服务端是否现实可行（函数 vs 调用点内联）；
3. **§1.4 重大发现核验**：TEAM-COLLAB（`core.project.team_id NOT NULL` + TrustedHuman 可见性）经 PR #55（`44bd2be6`）入 master 是否属实；对 DEV-决策-020 D20-4 与已验收基线 V0.2 §13.3-3 表述的影响分级（陈述性陈旧 vs 设计性错误）；「授权标注不变」边界处理是否恰当；
4. 回复授权闭合：「卡片可见 ⇒ 回复授权」构造性论证是否成立，有无数据集内卡片回复被既有门拒绝的缝隙（含 approval/design-approval 类事项的回复语义匹配）；
5. IV-ACCESS-001 合规：无额外 Project ACL；Product membership 不授权未关联 Project；
6. deadline/分页契约：120s 超时事实链进入 payload 的字段语义与 `interaction.rs` 实态一致；deadline 升序 NULLS LAST + 键集分页自洽；
7. OD-1…6 是否确实开放且未代 Owner 决；GAP-1…6 登记是否如实；
8. 实现授权无泄漏；
9. 活跃引用卫生：对 DEV-TASK-140 线的引用用钉时+委托表述（句式正确即可，不要求逐拍一致）。

## 3. Required reviewer output

- Verdict: PASS / PASS WITH CONDITIONS / CHANGES REQUIRED。
- Findings 分级 BLOCKER / MAJOR / MINOR / NOTE，逐条精确章节 + blob/commit 证据。
- 已独立核验的源码论断清单（含 §1.4 发现真伪结论）。
- OD-1…6 维持开放的确认；不得代 Owner 决。
- 实现授权无泄漏检查。

## 4. Non-goals

- No source code changes; no API/DDL/protocol changes; no implementation-task activation; 不修改候选原文（findings 供整改轮使用）。
