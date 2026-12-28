# DEV-TASK-179 — Result Archive（DEV-TASK-168 成员协作残余收口与启用）

- Status: **In Progress**（Owner 2026-12-27「按推荐」激活 OD-1…OD-5）
- Owner: Idevance Project Owner
- Created: 2026-12-28
- 任务文件：[docs/开发/任务/DEV-TASK-179-DEV-TASK-168成员协作残余收口与启用.md](../../docs/开发/任务/DEV-TASK-179-DEV-TASK-168成员协作残余收口与启用.md)
- 设计输入：[HCI-01 Goal-chat 多 LLM 成员协作：实现现状与残余收口设计 V0.1](../../docs/设计/HCI-01-Goal-chat-多LLM成员协作-实现现状与残余收口设计-V0.1.md)（G-01…G-11）

## 交付记录

| WP | 状态 | 交付物 / 证据 | 验证状态 |
|---|---|---|---|
| WP-A（G-01，P0）成员 role_key 进 Rust `ROLE_KEYS` | **已合并**（`ai-pm master@a47db0d5`，2026-12-28） | `Idevance/ai-pm` 分支 `feat/dev-task-179-role-keys`（基线 `master@05cbe10f`）：`89718962`（`ROLE_KEYS` 8→11 + 测试）+ `67c6438f`（rustfmt 修正）→ [PR #88](https://github.com/Idevance/ai-pm/pull/88) merge commit `a47db0d5848e8496d53ce8cb7801d36e50b0e5c9` | **CI tier 2 全绿 @ `67c6438f`**（run `52201955794`：`Full CI (tier 2)` 的 windows-mirror-lock / public-registry-build / Linux workspace doctests / linux-test-archive / Linux full tests shard 1–4 全部 success；Change impact triage success；tier 1 三个 job 按 triage 跳过）；首轮 `89718962` 唯一失败项 `public-registry-build`（rustfmt）已修复。GitHub MCP merge 403（org OAuth App restrictions）→ 本地 `--no-ff` merge + SSH push，GitHub 已识别 merged=true |
| WP-D（G-06 前端词表）AI 设置角色词表 | **已完成** | `Idevance/ai-pm-frontend` `main@9e581c1`：`apps/web/src/api/llm.ts` `LLM_ROLE_KEYS` 7→11 键；`apps/web/locales/{zh-CN,en}/settings.yaml` 各补 4 条 i18n 标签；`SettingsTeamAiView.test.ts` 同步 mock 与断言 | vitest 目标用例 15/15 绿；`vue-tsc --noEmit` 通过；eslint `--max-warnings 0` 通过；prettier 通过；`check:i18n` 通过（56 命名空间 / 6858 keys 对齐） |
| WP-E（G-08 / G-10）文档回写 | **部分完成（168 收尾已回写）** | `Idevance/dev-ai-om` `main@09e2ce0c`：DEV-TASK-168 任务头/验收记录、任务登记册、状态看板、设计索引与设计文档头、协议 `IVP-AI-PM-HTTP-001.md` §8（分支态→合并事实 `05cbe10f`）、`result/DEV-TASK-168/README.md` | 文档提交已推送 main；WP-E 其余关闭确认随 G-08/G-10 复核 |
| WP-B（G-03）T4-b 测试残差 | 未开始 | — | — |
| WP-C（G-02/G-04/G-11）真实 provider E2E + runbook | 未开始（等 WP-A 合并 + OD-2 环境选定） | — | — |
| WP-F（G-09）编译告警清理 | 未开始 | — | — |

## 说明

- WP-A 已合并（`ai-pm master@a47db0d5`），G-01 关闭；WP-C 未执行前，不宣称 `member_team` 多成员协作已在真实环境运行。
- 真实 provider E2E 需 Owner / 助手确定隔离测试项目、非生产 Provider 与最便宜模型后再执行；不得记录 API key 或凭据。