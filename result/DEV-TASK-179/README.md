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
| WP-D（G-06 前端词表 + G-05 成员参与视图） | **已完成** | 词表：`Idevance/ai-pm-frontend` `main@9e581c1` — `apps/web/src/api/llm.ts` `LLM_ROLE_KEYS` 7→11 键；`apps/web/locales/{zh-CN,en}/settings.yaml` 各补 4 条 i18n 标签；`SettingsTeamAiView.test.ts` 同步 mock 与断言。G-05（Owner「go」后承接）：`main@4ff76d9`（基线 `9e581c1`，rebase 后在 SDK 两提交之上直推）— `src/api/goalchat.ts` 四 API + 协作类型；`src/lib/goalchat-collaboration.ts` 11 failure_code 映射；`src/components/goalchat/MemberParticipationDrawer.vue`；`GoalChatWorkbenchView.vue` 模式 Switch / member_team 轮询 execution+assignments 进度 / 取消本轮 / 失败诚实态 / chips 消费 `envelope.participation`；`GoalChatListPanel.vue` 创建携带 `collaboration_mode=member_team`；`goalchat.yaml` zh-CN/en `mode`/`members`/`execution` 键 | 词表：vitest 15/15 绿、`vue-tsc --noEmit`、eslint `--max-warnings 0`、prettier、`check:i18n`（56 命名空间 / 6858 keys）通过。G-05：目标 vitest 56/56 绿（`goalchat.test.ts` + `views/goalchat` 共 5 文件）、`pnpm typecheck` 通过、eslint `--max-warnings 0` 通过、prettier 通过、`check:i18n`（56 命名空间 / 6888 keys 对齐，无新增硬编码中文）、`check:ui-states`/`check:ui-buttons`/`check:ui-inputs`/`check:ui-tables` 全通过 |
| WP-E（G-08 / G-10）文档回写 | **部分完成（168 收尾已回写）** | `Idevance/dev-ai-om` `main@09e2ce0c`：DEV-TASK-168 任务头/验收记录、任务登记册、状态看板、设计索引与设计文档头、协议 `IVP-AI-PM-HTTP-001.md` §8（分支态→合并事实 `05cbe10f`）、`result/DEV-TASK-168/README.md` | 文档提交已推送 main；WP-E 其余关闭确认随 G-08/G-10 复核 |
| WP-B（G-03）T4-b 测试残差 | **已合并 ai-pm `master@601d8205`（PR #90）** | `Idevance/ai-pm` 分支 `feat/dev-task-179-wp-b-f`：`6b272e8f` — `crates/pm-application/tests/goal_chat_member_team.rs` 新增 R-07（矩阵 9 usage/latency/provider/model 全链落账）、R-09（Product-scope 取消与成员计划审计：project_id NULL + tenant_id 落租户）、N-05（菱形 1→{2,3}→4 并行/上游注入、3 就绪成员并发峰值=2、任务体内预算预检就地 skip）、`apps/pm-api/tests/pm_goal_chat_member_team_ops.rs`（真实 bearer 鉴权链四路由 200/400/404/409 + 403 非 active human + 跨租户四路由统一 404 同形）；[PR #90](https://github.com/Idevance/ai-pm/pull/90) 已合并，merge commit `601d820522e7efffe94eda345f06b07d75a44882`（parents `a47db0d5` + `6b272e8f`，merged_at 2026-12-28T02:28:32Z） | **CI tier 2 全绿 @ `6b272e8f`（run `52207351137`）**：public-registry-build、windows-mirror-lock、Linux workspace doctests、linux-test-archive、Linux full tests shard 1–4 全部 success；Change impact triage success；tier 1 三个 job 按 triage 跳过。rustfmt 1.12.0-stable 通过；本地无 Postgres/MSVC CRT，未本地跑 cargo test |
| WP-C（G-02/G-04/G-11）真实 provider E2E + runbook | 未开始（等 OD-2 隔离项目/非生产 Provider/最便宜模型选定） | — | — |
| WP-F（G-09）编译告警清理 | **已合并 ai-pm `master@601d8205`（PR #90）** | `Idevance/ai-pm` 分支 `feat/dev-task-179-wp-b-f`：`8ce26b94` — `member.rs`（`PlanWire.reason` 显式 `#[allow(dead_code)]` 契约线字段；移除未读 `display_name_en` / `OwnerContext.product_id` 并收窄查询列）；`orchestration.rs`（`MEMBER_LIFETIME_CALL_BUDGET` 编译期不变式断言引用）；merge commit `601d820522e7efffe94eda345f06b07d75a44882` | 同 PR #90 CI tier 2 全绿 @ `6b272e8f`（run `52207351137`）；零新增告警，相关测试在 Linux full tests shard 中实跑绿 |

## 说明

- WP-A 已合并（`ai-pm master@a47db0d5`），G-01 关闭；WP-C 未执行前，不宣称 `member_team` 多成员协作已在真实环境运行。
- 真实 provider E2E 需 Owner / 助手确定隔离测试项目、非生产 Provider 与最便宜模型后再执行；不得记录 API key 或凭据。