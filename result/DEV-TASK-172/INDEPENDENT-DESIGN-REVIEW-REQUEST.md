# DEV-TASK-172 独立设计复审请求

- 目标候选：HCI-01 Goal-chat / Discussion 领域模型与交互协调设计 V0.3
- 候选精确 commit：`236a6153203aab8647ac760277f4fdefaad18d23`
- 候选文档 Blob SHA：`fb33b4fd729957eafc29bbabbfd96ce918e5dca6`
- 源 commit：`3c1ada59`（DEV-TASK-172 任务登记后的 main 基线）
- 源 V0.2 Blob：`89d982c169cf58de893a82864d95787ec4dd2252`（不可变历史候选）
- 源 V0.1 Blob：`940db5e00603741988ac1a478728a66342f6c3c6`（不可变历史候选）
- Owner Decision Record（DEV-TASK-172）：[OWNER-DECISION-RECORD.md](OWNER-DECISION-RECORD.md)（登记提交 `96654dcd5d3e1641b5a0a392e78e9215513e6f0f`）
- 本轮追溯矩阵：[OQ-TO-ODC-TRACEABILITY-MATRIX.md](OQ-TO-ODC-TRACEABILITY-MATRIX.md)（交付提交 `47423589`）
- 前序独立复审：DEV-TASK-171 PASS（0 BLOCKER / 0 MAJOR / 2 MINOR / 4 NIT），MINOR-2 为本候选强制整改项
- 作者：设计执行会话（DEV-TASK-172 设计团队侧，非独立审查者）
- 独立审查者：非作者独立复审执行会话（Owner 于 2026-12-27 经执行提示词指派；指派审查者为 Owner 本人 luqizheng，报告结论为其提交采纳的候选审查结论）
- 复审状态：**PERFORMED — PASS（0 BLOCKER / 0 MAJOR / 1 MINOR / 2 NIT，2026-12-27）**；报告：[INDEPENDENT-DESIGN-REVIEW-REPORT.md](INDEPENDENT-DESIGN-REVIEW-REPORT.md)（commit `ed0b2c73`，blob `879c57b937989071b2e1c322f74f91553d9688d6`）；Owner 设计验收另行执行

## 1. 独立性要求

审查者不得是 V0.3 候选的作者，不得参与其起草；V0.2 作者与 V0.3 作者为同一设计执行会话，因此 V0.2 作者身份同样不能担任本候选的独立审查者。作者自检、作者二次阅读或同一执行者自我评分均不构成独立复审。审查者须在报告中声明未参与候选撰写，并引用候选精确 commit 与文档 Blob SHA。

## 2. 复审范围

1. **OQ-01…OQ-06 落实准确性**：六项 Owner 裁决是否按 [OWNER-DECISION-RECORD.md](OWNER-DECISION-RECORD.md) 的精确语义落实，无扩大解释、无遗漏、无以设计建议冒充裁决。
2. **原始 ODC 处置**：ODC-01/05/10/11/12 是否仅以裁决记录的精确语义关闭；编号与原义是否未被复用、重排或改写；ODC-02/03/04/06/07/08/09 是否维持既有处置。
3. **OQ-06 分支选择建模**：分支选择/取消/恢复是否严格独立于 Subject 生命周期（不新增状态值、不产生状态转换）；未选分支是否完整保留并可恢复沿用原 Subject/Discussion；是否与 abolished 不可逆终态严格区分；是否未推导任何自动级联/自动废除/自动恢复规则；未决细节是否如实登记为 OQ-08…OQ-10 而非擅自建模。
4. **OQ-02 引用语义**：不自动继承 GoalDiscussion 历史；显式引用不复制、不转移所有权；自有消息与外部引用在模型上下文与 UI 语义中区分。
5. **OQ-03 命名确认**：正式名称仅经用户确认建立或变更；AI 建议不自动生效；时序与契约描述一致。
6. **OQ-04 前端方向**：Vue 放弃、React 唯一方向的表述是否准确，且明确不授权仓库删除或代码变更。
7. **OQ-05 member_team**：GoalDiscussion 无 member_team、无层级权限继承的表述是否一致贯穿 §6.1/§11/不变量/验收。
8. **MINOR-2 整改核验**：Output 所有权不变量是否进入规范性条款（I-09）与验收场景（AC-14/AC-25）；覆盖面是否包含选择/取消/恢复/废除全部操作面。
9. **实体、消息归属与讨论边界一致性**：ER 图、实体职责、可见性不变量、时序图、状态机之间是否相互一致（含 NIT-1 修复后 provenance 边与正文一致、NIT-2 推迟条款保持）。
10. **OQ 编号纪律**：Owner OQ-06 与 V0.2 §14 OQ-06 的冲突消解是否清晰（承继为 OQ-07）；OQ-07…OQ-11 是否如实标记为待 Owner 决定。
11. **验收场景覆盖**：AC-01…AC-26 是否覆盖关键不变量，且未把设计候选或假设写成 Owner 决策。
12. **授权边界与历史不变性**：V0.1/V0.2/DEV-TASK-171 归档字节级未变；本任务未触碰实现仓库与运行时工件（以提交面与工件面核实，跨仓库否定性事实按剩余风险记录）。

## 3. 严重程度与结论规则

- **BLOCKER**：与明确 Owner 裁决冲突、破坏身份/消息/分支隔离、越权实现、把设计候选写成 Owner 决策、或关键不可逆守卫缺失。必须修复。
- **MAJOR**：核心实体、状态机、时序、UI 或验收之间存在实质性不一致，或关键决策追溯错误。必须修复。
- **MINOR**：不改变核心语义但影响清晰度/可验证性。记录处理方式与理由。
- **NIT**：文字、格式或非实质问题，可记录不阻塞。

PASS 条件：无未解决 BLOCKER/MAJOR；所有 MINOR 有处置记录；审查报告明确锚定精确候选 SHA。

## 4. 修复与复审规则

任何 BLOCKER/MAJOR 修复必须创建新的不可变候选（新 commit、新 Blob SHA），并由独立审查者对新候选执行定向复审。不得在原候选上原地覆盖后继续沿用旧 SHA。V0.1/V0.2 与 DEV-TASK-171 归档在任何情况下不得修改。

## 5. 交付

审查者需在 `result/DEV-TASK-172/INDEPENDENT-DESIGN-REVIEW-REPORT.md` 交付报告，逐项列出发现、严重程度、证据位置、修复要求/理由、最终结论，并注明是否独立于作者。**报告由审查者填写；在指派完成前本请求保持待处理，不得伪造报告或预填 PASS。**独立复审完成后，Owner 设计验收另行执行；设计接受不构成实现授权。
