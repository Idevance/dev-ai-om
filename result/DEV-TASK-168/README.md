# DEV-TASK-168 — Result Archive（Goal-chat 多 LLM 成员协作架构与交互设计）

- Status: **Completed（后台 T0–T4+T6）— Owner 实现验收（Issue #57）+ PR #87 合并（Idevance/ai-pm `master@05cbe10f`，2026-12-27）**；设计已 Owner 验收（DEV-决策-030）；实现残余（T4-b + G-01…G-11）转入 DEV-TASK-179；未部署、未启用 worker
- Owner: Product Owner；执行：设计会话（2026-12-26，glm-5.3-flash 直执开发）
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

## 3b. Implementation-phase artifacts（D30 授权后；已合并 ai-pm `master@05cbe10f`）

| Artifact | 用途 | 创建日期 | 来源 / 验证状态 |
|---|---|---|---|
| [DISPATCH-T0-T1-PROMPT.md](DISPATCH-T0-T1-PROMPT.md) | 首批 T0+T1 派发提示词（基线 ai-pm master `a226774d`） | 2026-12-26 | 本会话产出；后因 Owner 改派 glm-5.3-flash 直执未走此路径 |
| [INDEPENDENT-DESIGN-REVIEW-BRIEF-V0.1.md](INDEPENDENT-DESIGN-REVIEW-BRIEF-V0.1.md) | 设计独立评审简报 | 2026-12-26 | 本会话产出 |
| [DEV-REVIEW-168-独立评审-2026-12-26.md](DEV-REVIEW-168-独立评审-2026-12-26.md) | 设计候选 V0.1 独立评审 = NEEDS REVISION（0/4/6/7） | 2026-12-26 | 独立评审子代理；修订轮闭环 |
| [DEV-REVIEW-168-定向复核-2026-12-26.md](DEV-REVIEW-168-定向复核-2026-12-26.md) | 设计修订轮 1 定向复核（2 MINOR + 2 NOTE） | 2026-12-26 | 独立评审子代理；修订轮 2 收口 |
| [DEV-REVIEW-168-T0T1-独立评审-2026-12-26.md](DEV-REVIEW-168-T0T1-独立评审-2026-12-26.md) | T0 `26878dbc`+T1 `f4b990cc` 评审 = PASS（0/0/0/5），37/37 实跑绿 | 2026-12-26 | 独立评审子代理亲跑 |
| [DEV-REVIEW-168-T0T1-评审-临时归档-2026-12-26.md](DEV-REVIEW-168-T0T1-评审-临时归档-2026-12-26.md) | T0T1 评审临时归档（被上条正式版取代） | 2026-12-26 | superseded，保留留痕 |
| [DEV-REVIEW-168-T2-独立评审-2026-12-26.md](DEV-REVIEW-168-T2-独立评审-2026-12-26.md) | T2 `9d3bf109` 评审 = NEEDS REVISION → 修复 `62993f05`+复核整改 `65c109fd` 全 CLOSED | 2026-12-26 | 独立评审子代理亲跑 |
| [DEV-REVIEW-168-T2-独立评审报告-评审对象-9d3bf109.md](DEV-REVIEW-168-T2-独立评审报告-评审对象-9d3bf109.md) | T2 首轮评审报告（评审对象钉版 `9d3bf109`） | 2026-12-26 | 同上，钉版存档 |
| [DEV-REVIEW-168-T2-定向复核-2026-12-26.md](DEV-REVIEW-168-T2-定向复核-2026-12-26.md) | T2 定向复核（RC-01 孤儿分派收敛 CLOSED；RC-03 预检缺口移交 T3） | 2026-12-26 | 独立复核子代理 |
| [DEV-REVIEW-168-T3T4-独立评审-2026-12-26.md](DEV-REVIEW-168-T3T4-独立评审-2026-12-26.md) | T3/T4（`b4184d4f`+`d94c356b`+`4bc43f73`）评审 = NEEDS REVISION（0/4/6/4）：R-01…R-04 | 2026-12-26 | 独立评审子代理亲跑 82/0 |
| [DEV-REVIEW-168-T3T4-修复轮定向复核-2026-12-27.md](DEV-REVIEW-168-T3T4-修复轮定向复核-2026-12-27.md) | 修复轮 `2b75139c`+`bcc337e1` 定向复核 = **PASS WITH CONDITIONS**：4 MAJOR+RC-03+TOCTOU 全 CLOSED；附条件 N-01/N-02（fix round 3 处置）+ N-04 申报留痕 + N-05 残差 | 2026-12-27 | 独立复核子代理亲跑 86/0 @ `bcc337e1` |
| [DEV-REVIEW-168-修复轮3-闭环复核-2026-12-27.md](DEV-REVIEW-168-修复轮3-闭环复核-2026-12-27.md) | 修复轮 3 `7f55136f` 闭环复核 = **PASS**：N-01/N-02/N-03 全 CLOSED（占位符逐一对位 + FOR UPDATE 串行化唯一约束不可达论证）；告警收敛至既有 4 条；15+6 用例亲跑绿。**T2–T4 全链评审就此闭环** | 2026-12-27 | 独立复核子代理亲跑 @ `7f55136f` |

## 4. Key findings（设计直接依据）

1. 现状 = 单 `goal_chat_team_lead` role key + 单 `TeamReplyModel::complete` + 至多一轮受控 discovery；无任何成员级结构（代码/schema 双确认）。
2. **P0 缺陷七项**（P0-1 `goal_chat_team_lead` 不在 DB CHECK → 实际恒落 `general`；P0-2 历史截取最早 40 条；P0-3 无重试上限；P0-4 `fail_execution` 谓词缺租约时效；P0-5 heartbeat task 泄漏；P0-6 usage 丢弃/无记账；P0-7 worker 无并发上限）——证据包 A §2.9/§5.5/§8.4 + B §4.5，设计会话已亲核（`git grep` 复核 2026-12-26）。
3. CM-09/CM-10（User-confirmed）已确认 Execution Group/Graph 语义，列明「仍待设计」项正是本任务填补对象。
4. 协议缺口：ai-pm→LLM provider 无注册协议；Goal-chat 路由未登记 IVP-AI-PM-HTTP-001（D19-2 批准的 execution 读端点也未登记）。
5. 「展开团队内部协作过程」属新增用户可观察行为 → Owner 决策点（开发交付要求 §6）。

## 5. Review and acceptance state

- [x] 设计候选 V0.1（docs/设计/）撰写
- [x] 独立评审（评审简报 + 评审报告，BLOCKER/MAJOR 闭环）
- [x] Owner 设计验收（DEV-决策-030，2026-12-26；验收≠实现授权）
- [x] 实现任务派发（Owner 逐包授权；T0–T4+T6 后台范围；T5 前端包撤销）
- [x] Owner 实现验收 + [PR #87](https://github.com/Idevance/ai-pm/pull/87) 合并（2026-12-27；ai-pm `master@05cbe10f`；T4-b 残差与实现残余转入 DEV-TASK-179）

## 6. Next step

后台实现 T0–T4+T6 已验收合并；残余收口与启用见 DEV-TASK-179（Proposed：G-01 成员 role_key 进 Rust `ROLE_KEYS`、真实 provider 最小 E2E、T4-b 契约测试、前端参与视图与角色词表、目录驱动 plan 提示词等）。部署、worker 启用（`AI_PM_GOAL_CHAT_EXECUTION`）与真实 provider 调用另需 Owner 授权。
