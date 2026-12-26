# DEV-TASK-168 — 独立设计评审简报 V0.1

- 状态：**DISPATCHED（2026-12-26，独立评审子代理执行；评审者与设计作者非同一上下文）**
- 评审对象：`docs/设计/HCI-01-Goal-chat-多LLM成员协作架构与交互设计-V0.1.md`，候选 blob `6b48fe2c1f12caa8df632a9dd2a1e51d37de55a0`（dev-ai-om main `862b59d5`）
- 评审者要求：全新代理；不得与设计作者共享设计推理；只依据下列材料与可抽查源码事实下结论

## 1. 必读材料

1. 评审对象设计候选（blob 见上）。
2. 证据包 A/B/C（`result/DEV-TASK-168/EVIDENCE-*.md`）——设计全部现状断言的依据；抽查方式见 §3。
3. [Issue #57](https://github.com/Idevance/dev-ai-om/issues/57)（任务契约、验收条件）。
4. 上位约束抽查（dev-ai-om 工作树只读）：`docs/设计/HCI-01-决策登记册-V0.3.md`（CM-03/09/10/11、HCI-D24、GCH-36…39）、`docs/设计/HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md`、`docs/设计/HCI-01-Goal-chat-软件团队定义-V0.1.md`、`docs/开发/决策/DEV-决策-019-*.md`（D19-2）、`docs/治理/决策/IV-ACCESS-001-*.md`、`docs/治理/技术-决策-基线-登记册.md`（TB-006/014/015/001）、`protocol/catalog/README.md`。
5. 源码抽查（ai-pm 工作树只读，HEAD 应为 `a226774d`）：`crates/pm-application/src/goal_chat/orchestration.rs`、`execution.rs`、`mod.rs`、`crates/pm-application/src/team_llm_catalog.rs`、`migrations/0018_team_llm_catalog.sql`、`migrations/0076_goal_chat.sql`、`apps/ai-pm-worker/src/main.rs`、`apps/pm-api/src/pm_goal_chat.rs`。

## 2. 评审问题（A–F）

- **A. 契约符合性**：设计是否覆盖 Issue #57 §设计范围 1–8 与 §必须交付全部项？是否有未声明的能力缺口？
- **B. 围栏保持**：单条 team_reply、内部步骤不入 MainConversation、每调用不可变 Manifest、Subject 可见性唯一 resolver、Human Gate、不创建 CUT/Task、Agent Registry 不接入、不引入通用框架——逐条判定设计是否保持或有 Owner 决策把门（OD 表）。
- **C. 内部一致性**：DDL（§8）↔ 状态机（§7.3/§10）↔ API/DTO（§11）↔ 提示词（附录 A）↔ 上限（§7.2/§10.4）↔ 前端（§12）↔ 测试矩阵（§14.1）互洽？字段/枚举/错误码逐一可对上？state CHECK 与迁移规则一一对应？
- **D. 现状断言真实性**：抽查设计引用的 ≥8 处关键现状断言（P0-1…P0-7、envelope 7 键、fencing 谓词、解析链、审计缺失、role_key CHECK），对照源码逐字核验；任何不符 = MAJOR 起。
- **E. 可实施性（零设计决策）**：以「拿到规格即可写代码、无需再做任何设计选择」为标准审 T0–T6 每包；标注仍需设计决策的残留点。
- **F. 威胁模型充分性**：§15 是否覆盖 prompt 注入、越权读取、成本失控、stale write、幂等、失败隔离、并发模式切换；遗漏项列出。

## 3. 证据纪律

- 每条发现给 `R-xx` 编号 + severity（BLOCKER/MAJOR/MINOR/NOTE）+ 设计文档节号 + 证据（文件:行 或 blob）+ 修复建议。
- 现状断言抽查必须真实打开源码文件核对，不得凭证据包文本转述下结论。
- 不重设计：发现问题时给出方向性修复建议，不重写设计。

## 4. 判定格式

- Executive verdict：`PASS / PASS WITH CONDITIONS / NEEDS REVISION / FAIL`（BLOCKER 或未关闭 MAJOR ⇒ 非 PASS）。
- 报告写入 `D:/projects/tmp-review-168/REVIEW-REPORT-DRAFT.md`（作者后续归档至 `result/DEV-TASK-168/DEV-REVIEW-168-独立评审-2026-12-26.md`）。
- 报告须含：已读材料清单（含 blob/commit）、逐问题组结论、发现全表、验收条件 AC-168-01…09 对照、残余风险。
