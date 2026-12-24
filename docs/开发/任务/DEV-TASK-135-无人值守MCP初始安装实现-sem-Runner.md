# DEV-TASK-135 — 无人值守 MCP 初始安装实现（sem + Runner 双端）

- Task ID: `DEV-TASK-135`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION`
- Status: **Paused（Owner 2026-12-24 暂停）**——Owner 提出功能范围修订（①Harness 盘点：检测本机已装 opencode cli/opencode desktop/z-code/deepseek harness/codex/trae/workbuddy；②检测各 harness 是否已装 idevance MCP 工具；③未装则发起固定引导提示词让 harness 经 LLM 自装，并告知平台地址如 http://10.1.1.20）——须先经 [DEV-TASK-138](DEV-TASK-138-Runner-Harness盘点与安装引导设计.md) 设计修订 + Owner 批准后修订本契约再解除暂停
- Authorization: **Authorized（实现，sem / smark-window-runner / smark-linux-runner 三仓内）**——依据 = Owner 批准的设计候选（blob `b4879653`）+ [IVP-SEM-RUNNER-INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) **Approved 0.1.0**；生产启用单独授权（协议 §13 ⑥）
- Last Updated: `2026-12-24`
- Owner: Idevance 项目 Owner
- Execution Links: None — 尚未派发
- Result Directory: `result/DEV-TASK-135/` — 执行归档时创建
- Related: [设计候选（已批准）](../../认知/无人值守MCP初始安装-设计候选-2026-12-24.md)（blob `b4879653`）· [IVP-SEM-RUNNER-INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md)（Approved 0.1.0）· [IVP-SEM-RUNNER-DATA-001](../../../protocol/IVP-SEM-RUNNER-DATA-001.md)（Approved 1.1.0——会话/门/redaction 先例）· [IVP-SEM-OPS-001](../../../protocol/IVP-SEM-OPS-001.md)（Approved 0.3.0——ops 增量落点）· TB-013/TB-002/TB-004/TB-010（[登记册](../../治理/技术-决策-基线-登记册.md)）· 执行边界 2026-12-24 附记（机器准备面）
- Source baseline: 开工时钉住各仓 HEAD（设计基线：sem `2c9cc27`、window-runner `e18a8bc`、linux-runner `6bfcb6b`）

## 1. Objective

按已批准设计与协议实现 web(ops) → SEM → Runner 的无人值守 MCP 初始安装链：SEM 四端点 + 状态机/单槽/审计/凭据密文存储，Runner 安装事务执行器 + journal 恢复 + 字段化白名单 + 根护栏 + 凭据写 Harness MCP config。完成 = TBD-S1/TBD-C1 交付 + 双平台契约测试绿 + 独立评审闭环 + Owner 验收（生产启用另行授权）。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

开工前实读并钉 blob：①设计候选 blob `b4879653` 全文（八域 + R-133-1…4 + OC-1…OC-5 + O-1…O-9）；②INSTALL-001 **Approved 0.1.0** 全文（四端点/状态机/单槽/redaction/白名单/§5.6 恢复/§13 迁移顺序）；③DATA-001（会话头/门/退避/audit 先例）；④OPS-001 0.3.0（ops 面 + TB-010 errata 模式）；⑤执行边界 2026-12-24 附记；⑥DEV-REVIEW-133 评审 + 定向复核报告（3 条非阻塞残留观察随行）。

### 2.2 实现域

1. **SEM（sem-server）**：`/internal/runner/v1/install` 四端点（poll/receipts/progress/results）+ 安装命令状态机（§5.5）+ 单槽双侧校验 + 审计账（operator=sub/key_id+指纹）+ 凭据密文存储（静态加密选型 = O-3 实现级定案）+ stale 提示位（6h 窗，env 可调）。
2. **Windows Runner**：安装事务执行器（download→verify→install→configure→validate 相位）+ durable journal（凭据脱敏视图 §5.6.1）+ 重启续做/`credential_unavailable` 终态（§5.6.4）+ 白名单/根护栏双侧校验 + 凭据只写 Harness MCP config（用户级目录、OS ACL）+ 失败清理表（设计 §9.3）。
3. **Linux Runner**：同 2（跟随实现；musl 守护进程环境适配）。
4. **协议交付物**：TBD-S1（sem 仓 OpenAPI/JSON Schema + `runner-install-samples.json` fixtures，参照 DATA-001 先例）+ TBD-C1（提供方契约测试 + 双平台消费方契约测试 + redaction 三处扫描断言）。
5. **ops 发起面**：[IVP-SEM-OPS-001](../../../protocol/IVP-SEM-OPS-001.md) **0.4.0 增量提案草案**（发起/撤回/读面端点 + `sem-ops-install` scope，TB-010 errata 模式）——**提案须 Owner 批准后方可实现 ops 端点**；ops 前端交互随 ai-pm-frontend 另线或后续增量。
6. **实现级定案回填**：O-3（SEM 静态加密方案）/O-8（第二命令拒绝 vs 排队细则）/O-9（TLS 门现状披露）；评审残留 3 条（expect_exit_code 值域/reason= 统一）随实现消化。

### 2.3 Documentation

- 三仓实现分支 + 测试；TBD-S1/TBD-C1 交付；OPS-001 0.4.0 提案草案；result/DEV-TASK-135/ 归档；任务/看板回填。

## 3. Non-goals

- 不改 DATA-001/IDENTITY-001 冻结语义；不实现 ops 前端 UI（另线）；不实现 `runner_update` 命令种类（132 线预留）；生产启用/真实凭据注入（另授权）；Harness 运行时本体改造。

## 4. Inputs and constraints

- **TB-016 合规**：已查目录——本任务为 133 已批准设计的实现任务，无重复覆盖。
- 约束：TB-013 逐字红线（cpk_ 值零出现于日志/审计/journal/错误/ops 读面；三处扫描断言为验收门）；协议 Approved 语义不得改（增量须修订提案）；执行边界附记不变量（无 shell 语义/字段化白名单）双侧强制；显式路径 git add。

## 5. Deliverables

1. sem 分支：四端点 + 状态机 + 审计 + 凭据存储 + TBD-S1；2. smark-window-runner 分支：安装执行器 + journal + 测试；3. smark-linux-runner 分支：同款；4. TBD-C1 契约测试 + redaction 断言；5. OPS-001 0.4.0 增量提案草案（Owner 批准门）；6. result 归档 + 任务/看板回填。

## 6. Verification baseline

- 各仓开工 HEAD 钉住；本地 + CI 全绿；TBD-C1 场景清单（协议 §12：全链/hash_mismatch/备份回滚/重启续做/重复 offer/重复 result/跨 Runner 404/白名单违例/redaction 扫描）全过。
- Exit criteria：独立评审（全新代理）完成；BLOCKER/MAJOR 闭环；Owner 验收（生产启用另授权）。

## 7. Acceptance criteria

- [ ] 协议 Approved 语义逐端点/逐状态机迁移符合（TBD-C1 全场景绿）；
- [ ] TB-013 红线扫描断言三处全绿；journal 凭据脱敏视图实测；
- [ ] Windows + Linux 双平台无人值守安装实测（免凭据相位续做 + credential_unavailable 重试链）；
- [ ] OPS-001 0.4.0 提案草案备好（未批准不实现 ops 端点）；
- [ ] 独立评审完成，BLOCKER/MAJOR 闭环并定向复核；
- [ ] result/DEV-TASK-135/ 归档完整；任务/看板状态同步。

## 8. Dependencies and risks

- Dependencies：INSTALL-001（Approved）；DATA-001 会话/门；DIST-001 制品面（harness 制品类目随实现登记）；134 线共享 window-runner 仓的分支协调。
- Risks：凭据面实现级安全（O-3 选型须过安全关注）；无人值守半安装状态恢复；双会话并行改同仓协调。

## 9. Authorization boundary

- Authorized：三仓内源码/测试/ fixtures 分支交付；OPS-001 0.4.0 **提案草案**（文档，dev-ai-om/protocol 草案状态）；dev-ai-om 任务/result 归档。
- Prohibited：协议 Approved 语义变更；DATA-001/IDENTITY-001/OPS-001 已批准部分改动；ops 端点实现（0.4.0 批准前）；生产部署/启用；真实凭据操作。
- Authorization source：Owner 2026-12-24「go」批准 133 设计与协议（实现任务可立项；协议 §13 迁移顺序 ③）。
- Stop conditions：O-3 凭据存储选型无法安全落地；发现协议语义缺口无法以实现消化（上报修订提案）。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-24 | 控制会话 | 任务立项（Ready；设计+协议已批准、实现可派发）；登记索引/看板；派发提示词交 Owner | 本文件；dev-ai-om 提交 |
| 2026-12-24 | **Owner**（记录：控制会话） | **暂停**（未派发）：提出三项功能修订——①Runner 盘点本机 OS 已装 harness（opencode cli/opencode desktop/z-code/deepseek harness/codex/trae/workbuddy 七项）；②检测各 harness 的 idevance MCP 注册；③未装则 Runner 发起固定引导提示词、让 harness 经 LLM 自装并告知平台地址（如 http://10.1.1.20）。属 133 已批准设计的范围修订——设计修订立项 [DEV-TASK-138](DEV-TASK-138-Runner-Harness盘点与安装引导设计.md)；本任务暂停待其批准后修订契约 | 本文件 §11；DEV-TASK-138 |

## 11. Status log

- 2026-12-24: Created as **Ready**（Owner「go」批准设计+协议后立项；派发提示词交 Owner）。Actor：控制会话。
- 2026-12-24: **Ready → Paused**（Owner 暂停，未派发）：三项功能修订（Harness 盘点/idevance MCP 注册检测/引导提示词 LLM 自装+平台地址传递）超出已批准 133 设计范围——设计修订任务 DEV-TASK-138 立项；本任务待修订批准后修订契约再解除暂停。Actor：Owner；记录：控制会话。

## 12. Completion / closure

实现经独立评审闭环 + Owner 验收后标记 Completed；生产启用单独授权（协议 §13 ⑥）。
