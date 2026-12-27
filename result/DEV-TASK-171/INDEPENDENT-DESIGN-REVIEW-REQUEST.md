# DEV-TASK-171 独立设计复审请求

- 目标候选：HCI-01 Goal-chat / Discussion 领域模型与交互协调设计 V0.2
- 候选精确 commit：b194de163562ae139f2c080affe9c9a2b95fa2ec
- 候选文档 Blob SHA：89d982c169cf58de893a82864d95787ec4dd2252
- 源 commit：ff23d3a487382a44e794520f223fb2ef1d45101c
- 源 V0.1 Blob：940db5e00603741988ac1a478728a66342f6c3c6
- Owner Decision Supplement Blob：cc798c1fd8e61c13995a6e8895ca3171a90da07f
- 作者：ChatGPT（GPT-6），设计执行负责人
- 独立审查者：Owner（已确认担任；非作者）
- 复审状态：REVIEW PERFORMED — **PASS**（2026-12-27，见 [INDEPENDENT-DESIGN-REVIEW-REPORT.md](INDEPENDENT-DESIGN-REVIEW-REPORT.md)；0 BLOCKER / 0 MAJOR / 2 MINOR / 4 NIT；Owner 设计验收待进行）

## 1. 独立性要求

审查者不得是 V0.2 的作者。作者自检、作者二次阅读或同一执行者自我评分均不构成独立复审。审查者须在报告中声明未参与候选撰写，并引用候选精确 commit 与文档 Blob SHA。

## 2. 复审范围

1. D-01…D-12 到原始 ODC-01…ODC-12 的追溯准确性，特别是编号隔离和 D-01 Option A 映射保留说明。
2. 原始 ODC-05、ODC-10、ODC-11、ODC-12 是否真实保持未决。
3. GoalChat、GoalDiscussion、Subject、SubjectDiscussion、Message、Execution、Output 的实体职责、关系与消息物理归属是否一致。
4. Subject 派生是否仅表达来源关系；多方向探索是否保持独立历史；是否意外引入强制收敛/自动淘汰/自动废除/自动合并/自动关闭。
5. Subject / SubjectDiscussion 生命周期、状态机、在途 Execution 守卫、用户权限、二次确认、不可逆性与历史保留。
6. 时序图是否与状态机和消息归属契约一致。
7. Workspace 固定三区、Subject 详情抽屉/子面板、GoalDiscussion / SubjectDiscussion 上下文边界。
8. API/数据契约描述是否越界进入实现规格或隐含新产品决策。
9. 验收场景是否覆盖关键不变量，且未把建议或假设写成 Owner 决策。
10. 授权边界、V0.1 不变性与实现仓库零改动。

## 3. 严重程度与结论规则

- **BLOCKER**：与明确 Owner 决策冲突、破坏身份/消息隔离、越权实现、或关键安全/不可逆守卫缺失。必须修复。
- **MAJOR**：核心实体、状态机、时序、UI 或验收之间存在实质性不一致，或关键决策追溯错误。必须修复。
- **MINOR**：不改变核心语义但影响清晰度/可验证性。记录处理方式与理由。
- **NIT**：文字、格式或非实质问题，可记录不阻塞。

PASS 条件：无未解决 BLOCKER/MAJOR；所有 MINOR 有处置记录；审查报告明确锚定精确候选 SHA。

## 4. 修复与复审规则

任何 BLOCKER/MAJOR 修复必须创建新的不可变候选（新 commit、新 Blob SHA），并由独立审查者对新候选执行定向复审。不得在原候选上原地覆盖后继续沿用旧 SHA。

## 5. 交付

审查者需在 result/DEV-TASK-171/INDEPENDENT-DESIGN-REVIEW-REPORT.md 交付报告，逐项列出发现、严重程度、证据位置、修复要求/理由、最终结论，并注明是否独立于作者。若尚未指派审查者，本请求保持待处理，不得伪造报告或 PASS 结论。
