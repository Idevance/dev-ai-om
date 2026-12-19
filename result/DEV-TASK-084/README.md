# result/DEV-TASK-084 — Harness 接入 `/mcp` 与团队级凭据

- 任务：[DEV-TASK-084](../../docs/开发/任务/DEV-TASK-084-Harness-接入-MCP-与团队级凭据.md)（In Progress，增量 2 已交付：[ai-pm PR #79](https://github.com/Idevance/ai-pm/pull/79) OPEN 待评审与批准）
- 目录维护：项目控制会话（协调会话管理）
- 当前状态：**增量 2 已完成合并（Owner 批准）：ai-pm master `81c7dc29`**（PR #79 squash；合并前 DEV-REVIEW-077 PASS + 单点确认全 CLOSED + CI tier-2 全绿 @ `626bdece`）；**增量 3（接入实测 C-1/C-2/C-8）未授权**，且依赖 W1 部署完成

## 材料清单

| 材料 | 用途 | 创建日期 | 来源 | 验证状态 |
|---|---|---|---|---|
| [DEV-REVIEW-075-独立-设计-评审-结果-2026-12-19.md](DEV-REVIEW-075-独立-设计-评审-结果-2026-12-19.md) | 设计稿的第一轮对抗性独立评审原样报告：结论 PASS WITH CONDITIONS（P2 一条 F-01——鉴权链必改点遗漏 `resolve_principal`；P3 五条 F-02 至 F-06，无 P1）；含 A1–H2 逐条回答、52 条出处核对表、`owner_principal_id` 全消费者清单；评审者关闭候选稿自认未核实的 U-05，并建议 OD 裁决收敛到 OD-02/03/07 | 2026-12-19 | 全新上下文只读评审代理（DEV-REVIEW-075-IND），目标 blob `74b9b83d`；评审请求 `docs/开发/评审/DEV-REVIEW-075-…-2026-12-19.md` | 评审者自报只读、未推送；关键引文（`resolve_principal` 链路、`require_human_conn`）经协调会话在快照实核属实 |
| [DEV-REVIEW-075-定向-复核-结果-2026-12-19.md](DEV-REVIEW-075-定向-复核-结果-2026-12-19.md) | 同评审者对修订后 blob `985c4d7d` 的定向复核：F-01 至 F-06 全部 CLOSED，总体判定 **PASS**；新发现 NEW-1（正文评审编号系统性笔误 074→075）、NEW-2（状态行陈旧），均 P3，已处置 | 2026-12-19 | 同一评审代理（DEV-REVIEW-075-IND） | 评审者自报只读、未推送；NEW-1/NEW-2 的处置由协调会话应用并记录于设计稿 §10 |
| 设计稿《[团队级 Harness 凭据设计 V1](../../docs/设计/团队级-Harness-凭据-设计-V1-2026-12-19.md)》 | 被评审对象；权威位置在 `docs/设计/`，本目录不重复存放 | 2026-12-19 | 项目控制会话委派的起草智能体；协调会话核验 | 第一轮 blob `74b9b83d`；最终 PASS @ blob `985c4d7d`；Owner 确认 @ blob `767518bc` |
| [ai-pm PR #79](https://github.com/Idevance/ai-pm/pull/79)（分支 `feat/dev-task-084-team-credential`） | 增量 2 实现：迁移 0075 + 服务层/鉴权通道/`/mcp` 工具层/REST/onboarding + 验收套件 24 例 + 迁移测试 6 例 + 变更集内 Client Registry Q-B 补记（`b3c58a86`） | 2026-12-19 | 控制会话执行智能体（Owner「含增量」授权增量 2 后由控制会话在专用检出 `D:\projects\ai-pm-084` 分派；基线 master `a4d975df`；6 提交 `f74181c0`→`9f2f014d` + 补记 `b3c58a86`） | 执行者报告：§4.10 清单全过（24/24 + 6/6）、G-1 既有套件全绿、四包全量回归 0 失败、OD-05 已报备、台账已回填、template1 已刷新；协调会话核验分支/PR/提交一致；**CI tier-2 全绿（含全部 4 个 shard）**；独立实现评审 DEV-REVIEW-077 **PASS**（处置中） |
| [DEV-REVIEW-077-独立-实现-评审-结果-2026-12-19.md](DEV-REVIEW-077-独立-实现-评审-结果-2026-12-19.md) | 增量 2 实现的对抗性独立评审原样报告：结论 **PASS**（无 P1、无 P2；P3 六条 F-01…F-06）；对抗重点全部通过（`resolve_or_provision` 对团队凭据结构性不可达、段级路径检查、撤销即时复跑 401、无 NULL 踩空）；含 A1–E1 逐条回答、14 项抽查测试断言明细、15+ 处 PR 出处核验（全部属实）；评审者自行复跑 24/24 + 6/6 + 5 套件全绿 | 2026-12-19 | 全新上下文只读评审代理（DEV-REVIEW-077-IND），目标 PR #79 @ `b3c58a86`；评审请求 `docs/开发/评审/DEV-REVIEW-077-…-2026-12-19.md` | 评审者自报只读、未推送；协调会话对照 PR 内容核过一致性 |
| P3 处置 | F-01/F-02（协议记录更新）：IVP-AI-PM-MCP-001 §13 设备 REST 变更更新为已交付、Q-12/TBD-D2 登记团队通道实质生效（dev-ai-om `596d1938`）；F-03…F-06（测试小项）：执行智能体提交 `626bdece`（纯测试 +158/−7：C6-2 审计计数、C3-6 租约收敛 generation==2、starts_with 精度、明文形状入夹具、c3_8 登记守卫负路径 404+零落库；25/25） | 2026-12-19 | 项目控制会话 / 执行智能体 | **同评审者单点确认全部 CLOSED，PASS 结论不变，独立复跑 25/25**（[DEV-REVIEW-077-单点-确认-结果-2026-12-19.md](DEV-REVIEW-077-单点-确认-结果-2026-12-19.md)）；评审闭环 |

## 边界与提醒

- 评审结论不等于 Owner 验收，不构成实现授权；增量 2（实现）、增量 3（接入实测）仍为 Not Authorized。
- Owner 的裁决面：设计确认 + **OD-02**（授权定性）、**OD-03**（签发/撤销权限）、**OD-07**（存量个人 `cpk_` 处置）；其余 OD 评审者建议工程默认（OD-05 建议实现时报备）。

## 合并记录

| 日期 | 事件 | 证据 |
|---|---|---|
| 2026-12-19 | Owner「批准」合并 PR #79；gh mergePullRequest/REST 均 403（本地 fine-grained PAT 缺权限），按 Owner 预批准在专用检出 `D:\projects\ai-pm-084` 手动 squash + SSH push | **ai-pm master `81c7dc29`**（ssh ls-remote 核验）；提交标题 `feat(mcp): 084——团队级 Harness 凭据：迁移 0075 + 服务/鉴权/工具/REST 全栈与验收套件（DEV-TASK-084）(#79)`；PR #79 已关闭（附合并说明）；远端分支已删除；合并前 CI tier-2 全绿 @ `626bdece`、DEV-REVIEW-077 PASS + 单点确认全 CLOSED |
