# DEV-TASK-168 — Result Archive（Goal-chat 多 LLM 成员协作架构与交互设计）

- Status: **In Progress / Authorized — design only**（[Issue #57](https://github.com/Idevance/dev-ai-om/issues/57)）
- Owner: Product Owner；执行：设计会话（2026-12-26）；Owner 指示：实现阶段由更低价模型按「实现者零设计决策」规格执行。
- Created: 2026-12-26

## 1. Scope of this archive

只读现状取证证据包 + 设计候选 + 独立评审材料。本归档中所有材料在设计验收前均为 **design candidate**，不构成任何实现授权。

## 2. Source baselines（证据采集时点）

| 仓库 | ref / SHA | 核验方式 |
|---|---|---|
| Idevance/ai-pm | `master@a226774d64a5c0af5de09beeec98c89343aa85c7` | 工作树与钉住提交逐文件 `git diff --quiet` = 0（证据包 A/B）；DEV-TASK-164 审计基线 `0c4157df` 之后仅 DEV-TASK-163 两个提交，Goal-chat 路径零变更 |
| Idevance/dev-ai-om | `main@ec9a90e380a14d560095233791598e9c96121892`（证据包 C 采集时点）→ `eeaa45a0`（登记时点，他人推进 DEV-TASK-154，不涉 HCI-01） | `git rev-parse` + blob SHA |
| Idevance/ai-pm-frontend | `main@0d314bfbf97491f30b6f740fa915785c638d4109` | `git ls-remote` + 本地 `git fetch` |
| Idevance/frontend | `main@1943af3de255cc8d052484d6cfa2ec4a38880a7e`（README-only） | `git ls-remote` |
| pc-platform（TB-016 共享能力目录） | `main@5c62337`（本地 `D:\idevance\pc-platform`） | INDEX.md 共享能力分区 15 条检索 |

## 3. Evidence artifacts

| Artifact | 用途 | 创建日期 | 验证状态 |
|---|---|---|---|
| [EVIDENCE-A-GOAL-CHAT-BACKEND.md](EVIDENCE-A-GOAL-CHAT-BACKEND.md) | Goal-chat 后端源码证据（941 行）：模块地图、orchestration/execution 机制、schema 0076–0078 全表、HTTP 面全集、worker、provider 端口、测试清单、P0 风险点 | 2026-12-26 | VERIFIED（逐行读码）/ INFERRED 已标注 |
| [EVIDENCE-B-ADJACENT-DOMAINS.md](EVIDENCE-B-ADJACENT-DOMAINS.md) | 邻接域证据（1039 行）：Team LLM Catalog 全表+解析链、Role 版本内容、Agent Registry 四层、Task Run fencing 对照（10 机制）、IV-ACCESS-001 谓词、CUT 不存在、记账/无配额 | 2026-12-26 | 同上 |
| [EVIDENCE-C-GOVERNANCE-DIGEST.md](EVIDENCE-C-GOVERNANCE-DIGEST.md) | 治理与设计摘要（981 行）：HCI-01 设计族 39 份状态、决策登记册 V0.3 全量、Owner 决定 B1…B8、协议缺口、TB 适用性、任务编号陷阱、Z1…Z7 冲突清单 | 2026-12-26 | 文档实读 + blob SHA |

## 4. Key findings（设计直接依据）

1. 现状 = 单 `goal_chat_team_lead` role key + 单 `TeamReplyModel::complete` + 至多一轮受控 discovery；无任何成员级结构（代码/schema 双确认）。
2. **P0 缺陷七项**（P0-1 `goal_chat_team_lead` 不在 DB CHECK → 实际恒落 `general`；P0-2 历史截取最早 40 条；P0-3 无重试上限；P0-4 `fail_execution` 谓词缺租约时效；P0-5 heartbeat task 泄漏；P0-6 usage 丢弃/无记账；P0-7 worker 无并发上限）——证据包 A §2.9/§5.5/§8.4 + B §4.5，设计会话已亲核（`git grep` 复核 2026-12-26）。
3. CM-09/CM-10（User-confirmed）已确认 Execution Group/Graph 语义，列明「仍待设计」项正是本任务填补对象。
4. 协议缺口：ai-pm→LLM provider 无注册协议；Goal-chat 路由未登记 IVP-AI-PM-HTTP-001（D19-2 批准的 execution 读端点也未登记）。
5. 「展开团队内部协作过程」属新增用户可观察行为 → Owner 决策点（开发交付要求 §6）。

## 5. Review and acceptance state

- [ ] 设计候选 V0.1（docs/设计/）撰写
- [ ] 独立评审（评审简报 + 评审报告，BLOCKER/MAJOR 闭环）
- [ ] Owner 设计验收（未获得；验收≠实现授权）
- [ ] 实现任务派发（须 Owner 逐包授权；执行方 = Owner 指定的低价模型）

## 6. Next step

设计候选 V0.1 → 独立评审 → Owner 验收 →（另行授权后）实现任务 T0–T6 逐包派发。
