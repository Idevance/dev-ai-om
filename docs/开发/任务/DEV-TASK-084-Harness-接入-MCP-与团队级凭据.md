# DEV-TASK-084 — Harness 接入 `/mcp` 与团队级凭据

- Task ID: `DEV-TASK-084`
- Goal: `DEV-GOAL-001`
- Requirement: [DEV-REQ-004](../需求/DEV-REQ-004-1.0-alpha-自举.md) C-1 至 C-8
- Plan: [DEV-计划-011](../计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md) §3.1 W3；决策 D2、D6、D8
- Type: DESIGN + IMPLEMENTATION + VALIDATION + DOCUMENTATION
- Design: [团队级 Harness 凭据设计 V1](../../设计/团队级-Harness-凭据-设计-V1-2026-12-19.md)（**Owner 已确认 2026-12-19** @ blob `767518bc`；独立评审 DEV-REVIEW-075 闭环 PASS @ blob `985c4d7d`；OD-01 至 OD-11，Owner 裁决 OD-02/03/07，其余 8 项按评审者建议工程默认）
- Status: **In Progress——设计已确认，三项 OD 已裁决；增量 2 已授权，分派材料就绪，待 Owner 指定执行者**（Owner 2026-12-19 ACCEPT 设计 blob `767518bc` + OD-02/03/07 采纳 + 其余 8 项工程默认 +「含增量」授权增量 2，[DEV-决策-014](../决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-12 修订）
- Authorization: **Authorized —— 增量 1–2**（增量 1：设计与独立评审，「ok。同意」；增量 2 实现：「授权」+「含增量」，DEV-决策-014 D14-12 修订）。增量 2 范围限于本契约与设计稿 §4.10（迁移、服务、REST、鉴权通道、`/mcp` 工具层、C-3 至 C-7 测试清单）；OD-02 有日期补记与协议记录 IVP-AI-PM-MCP-001（Draft V0.1）已由控制会话完成。增量 3（接入实测）未授权；PR 合并须 Owner 批准。执行者不得使用并行会话共享的 `D:\projects\ai-pm` 检出，需独立检出
- Last Updated: `2026-12-19`
- Owner: Idevance Owner / Project Control Session
- Agent Assignment: 未分派执行者。增量 1 的候选稿由控制会话委派的起草智能体写出，控制会话核验；独立评审另行派出
- Source baseline: `Idevance/ai-pm` master `ccd0fba89e61ec8222ea45d4e51db6f68f174dc4`（2026-12-19 重新核对；与先前记录的 `8f1201f6` 只差 3 个里程碑验收相关文件，凭据、鉴权与 `/mcp` 路径无变化）；增量 2 分派时重新核对默认分支 HEAD
- Related: [执行边界](../../认知/执行-边界-SEM-运行器-执行框架-MCP.md)（含 2026-12-15 重申与 2026-12-19 附记）；[SEM ↔ Runner ↔ Harness ↔ MCP 能力与授权审计](../../../protocol/SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15.md) F-04、F-05；ai-pm `docs/project-ai-team-v2/ai-pm-v05-client-registry-design-v1.md`、`crates/pm-application/src/device_credential.rs`、`apps/pm-api/src/auth.rs`、`crates/pm-mcp/src/caller.rs`
- Result Directory: `result/DEV-TASK-084/` —— 协调会话管理；执行者未经明确授权不得写入

## 1. Objective

让团队的无人值守 Harness 能经 ai-pm 内嵌的 `/mcp` 读取并执行团队项目的任务，所用的凭据挂在团队名下。满足 DEV-REQ-004 的 C-1 至 C-8。

## 2. Scope（分增量，逐段授权）

- **增量 1，设计**：团队级凭据的设计稿，并经独立评审。至少回答：
  - 凭据如何归属团队；
  - 签发、撤销、轮换由谁执行、经什么接口；
  - 权限码沿用现有四类还是调整；
  - 项目可见范围（DEV-REQ-004 待确认项 2）；
  - 如何保持「不得执行人工决策」与「只能访问 `/mcp`」两道现有约束；
  - 审计如何归属；
  - 现有个人归属的 `cpk_` 设备凭据与旧内嵌 Runner 如何处置。

  沿用 Client Registry 的既有设计，不另起第二套凭据体系。
- **增量 2，实现**：迁移、服务、REST、鉴权通道与测试，覆盖 C-3 至 C-7。
- **增量 3，接入与实测**：`/mcp` 跨机访问配置（`AI_PM_MCP_ALLOWED_HOSTS`）；为 OpenCode、Codex、Z-Code、DeepSeek harness 各写一份 MCP 配置样例，只含服务地址与凭据占位，不含真实密钥；在一台开发机上用至少一种 Harness 完成 C-1、C-2、C-8。

## 3. Non-goals

- 不实现 Harness，不修改任何 Harness 产品的代码。
- 不做独立 MCP 网关。
- 不做 Runner 自动启动 Harness（属 W7）。
- 不新增规划类 MCP 工具（DEV-计划-011 D3）。

## 4. Acceptance criteria

- [ ] 设计稿经独立评审，Owner 确认。
- [ ] C-3 — 团队凭据可签发、撤销、轮换，不依赖个人账号。
- [ ] C-4 — 停用或移除团队成员不影响团队凭据。
- [ ] C-5 — 团队凭据只能访问所属团队的项目。
- [ ] C-6 — 团队凭据不能执行正式人工决策。
- [ ] C-7 — 团队凭据不能调用 REST 管理接口。
- [ ] C-1、C-2、C-8 — 在开发机上用至少一种现成 Harness 实测通过。
- [ ] 既有测试通过，CI 通过。
- [ ] 证据归档到 `result/DEV-TASK-084/`；Owner 验收。

## 5. Dependencies and risks

- **Dependencies**：增量 2 依赖增量 1 的设计确认（设计优先）；增量 3 依赖 W1 部署完成（DEV-TASK-082）。
- **Risks**：
  - 改动鉴权通道，须保持失败关闭：凭据撤销即时生效，没有回退到真人令牌的路径。
  - 审计只归到团队，分不出成员（DEV-REQ-004 待确认项 3）。
  - 各 Harness 的 MCP 配置格式不同，且会随版本变化；配置样例须标明验证时的版本。
  - `pm_claim_task` 要求项目已配置 `dev_agent` 执行者；团队凭据与该执行者的关系在增量 1 定清楚。

## 6. 影响和可逆性

新增迁移与鉴权分支；可通过还原提交与回滚迁移撤销。凭据明文只在签发时返回一次，撤销不可逆。

## 7. 允许的操作与禁止事项

- **允许**（获相应授权后）：在 ai-pm 仓库的功能分支上修改凭据、鉴权、MCP 调用方相关代码与文档并提交 PR；在开发机上配置并运行现成 Harness。
- **禁止**：把真实凭据写入仓库、文档或证据；合并 PR；在未获授权时改动已部署环境。

## 8. Authorization boundary

契约依据 Owner 2026-12-19 的决定建立：团队级凭据、Harness 无人值守、不做 Harness。契约的建立不等于激活；设计、实现、合并各自需 Owner 明确授权。

## 9. Status log

- 2026-12-19: Created as **Proposed / Not Authorized**。来源：DEV-REQ-004 C 组规则。
- 2026-12-19: Owner「ok。同意」——增量 1（设计与独立评审）激活。增量 2、3 未授权。
- 2026-12-19: 增量 1 候选稿建立：[团队级 Harness 凭据设计 V1](../../设计/团队级-Harness-凭据-设计-V1-2026-12-19.md)（Draft）。起草者为控制会话委派的起草智能体，代码基线取 ai-pm master `ccd0fba8`；控制会话核验后关闭基线差异一项，并抽查鉴权路径的出处。候选稿列出 OD-01 至 OD-11 共 11 项待 Owner 决定的问题。下一步：独立评审（DEV-REVIEW-075），再由 Owner 确认设计；确认后才为增量 2 准备分派材料。
- 2026-12-19: 发出独立评审请求 [DEV-REVIEW-075](../评审/DEV-REVIEW-075-团队级-Harness-凭据-设计-独立-评审-请求-2026-12-19.md)（目标为设计稿 blob `74b9b83d`）。**In Progress → In Review**；Authorization 不变（仅增量 1）。
- 2026-12-19: 第一轮评审返回：**PASS WITH CONDITIONS**（P2 一条 F-01 为唯一条件项——鉴权链必改点遗漏 `resolve_principal`；P3 五条；52 条事实全部核对属实；评审者关闭 U-05，建议 OD 裁决收敛到 OD-02/03/07；[报告](../../../result/DEV-TASK-084/DEV-REVIEW-075-独立-设计-评审-结果-2026-12-19.md)）。作者侧已修订 F-01 至 F-06 全部六条（`resolve_principal` 必改点与团队凭据标记放行规定、默认权限码显式落点、`device_claim.rs` 与 onboarding 清单补入、段级匹配规范性约束、团队设备 `is_runner=false` 强制、四条新增测试用例）。
- 2026-12-19: 同评审者定向复核（修订后 blob `985c4d7d`）：F-01 至 F-06 全部 CLOSED，总体判定 **PASS**；新发现两条 P3（正文评审编号系统性笔误、状态行陈旧）已随本次提交处置——设计稿评审闭环（[复核报告](../../../result/DEV-TASK-084/DEV-REVIEW-075-定向-复核-结果-2026-12-19.md)）。**下一步在 Owner**：确认设计并裁决 OD-02（授权定性）、OD-03（签发/撤销权限）、OD-07（存量个人 `cpk_` 处置）；确认后才准备增量 2 分派材料，实现仍需 Owner 授权。- 2026-12-19: **Owner ACCEPT 设计（blob `767518bc`）并裁决三项 OD**：OD-02 授权定性采纳——团队凭据以团队归属行为授权记录、以该团队项目为授权范围、仅在 /mcp 生效，不修改 CallerScope 与 REST 谓词；OD-03 签发与撤销采纳——签发仅限所属 Team Owner，撤销允许租户 Owner 兜底；OD-07 存量个人凭据采纳——保留并冻结现有 `cpk_`，不做破坏性迁移，明确标注不建议用于无人值守 Harness。其余 8 项按评审者建议采用工程默认。**附加要求：OD-05 权限码实现时必须报备；DEV-决策-005 及五份原则文档的补记必须带明确日期；不得因新增团队凭据而扩大现有 REST 授权范围。**执行边界（2026-12-19「含增量」后修订）：增量 2 已获启动授权（[DEV-决策-014](../决策/DEV-决策-014-1.0-alpha-阶段A-设计确认与裁决.md) D14-12）；上文的「不启动增量 2」自本条起解除。**
- 2026-12-19: Owner 答复「含增量」（DEV-决策-014 D14-12 修订）——**增量 2（实现）启动授权成立**。控制会话前置文档已完成：OD-02 有日期补记（DEV-决策-005 及五份原则文档，原文保留）、协议记录 [IVP-AI-PM-MCP-001](../../../protocol/IVP-AI-PM-MCP-001.md)（Draft V0.1，已登记协议目录）。分派材料就绪；**待 Owner 指定执行者及其独立 ai-pm 检出**（不得使用并行会话共享的 `D:\projects\ai-pm` 检出）。实施基线：ai-pm master `a4d975df`（087 已并，无新迁移——候选迁移号 0075，实施时按台账纪律重取并登记）。附加要求继续有效：OD-05 实现时报备、补记带日期、不扩大现有 REST 授权范围。增量 3 未授权；PR 合并须 Owner 批准。
- 2026-12-19: Owner 指示「按照顺序推进」——控制会话创建专用检出 `D:\projects\ai-pm-084`（本地克隆自并行会话检出的对象库，基线 master `a4d975df`；origin=GitHub SSH、localkernel=本地对象库；**未触碰共享检出 `D:\projects\ai-pm`**），并分派执行智能体实施增量 2（阶段推进、勤提交；本地测试库 wp6-pg16 已启动）。分派材料引用设计 blob `767518bc` 与协议记录 IVP-AI-PM-MCP-001 V0.1。交付后流程：协调会话核验 → 评审 → Owner 批准合并。增量 3 未授权。082 增量 2（预检）仍待 Owner 指定 SSH 执行者。
- 2026-12-19: **增量 2 实现交付**：[ai-pm PR #79](https://github.com/Idevance/ai-pm/pull/79)（OPEN，MERGEABLE，base master；分支 HEAD 经协调会话补记后为 `b3c58a86`）。执行智能体交付：迁移 0075（台账回填、template1 刷新）+ 服务层/鉴权通道/`/mcp` 工具层/REST/onboarding + 验收套件 24 例 + 迁移测试 6 例全过，G-1 既有套件全绿，四包全量回归 0 失败；OD-05 已在 PR 正文报备；变更集内文档补记由控制会话补齐（ai-pm 本地 Client Registry Q-B `b3c58a86`；dev-ai-om IVP-MCP-AGENT-001 §2 `9c1ca073`）。CI tier-2 进行中。**In Progress（增量 2 交付，评审门开启）**：独立实现评审 DEV-REVIEW-077 派发中；合并须 CI 绿 + 评审通过 + Owner 批准。增量 3 未授权。
- 2026-12-19: DEV-REVIEW-077 PASS 后的 P3 处置完成：F-01/F-02 由控制会话改协议记录（`596d1938`）；F-03…F-06 由执行智能体补测试断言/用例（分支提交 `626bdece`，纯测试 +158/−7：C6-2 补审计计数断言、C3-6 补租约收敛断言（lease_generation==2）、C5-2/C5-3 断言改前缀精确、明文形状断言入签发夹具、新增 c3_8 登记守卫负路径三身份 404+零落库；25/25 通过）。PR #79 分支 HEAD 现为 `626bdece`（CI 随新提交重启）。单点确认（同评审者）派发中；确认 + CI 绿后向 Owner 提交合并批准请求。
- 2026-12-19: 同评审者单点确认返回：**全部 CLOSED**——F-03/F-04/F-05/F-06 处置在 `626bdece` 逐一属实且断言达到要求（F-04 generation==2 与租约重绑精确断言、F-06 零落库），无既有断言放松，独立复跑 25/25 通过，**PASS 结论不变**（[单点确认](../../../result/DEV-TASK-084/DEV-REVIEW-077-单点-确认-结果-2026-12-19.md)）。DEV-REVIEW-077 评审闭环。剩余合并门：`626bdece` 上的 CI tier-2（重启中，轮询挂起）+ Owner 批准。
- 2026-12-19: **CI tier-2 在最终 HEAD `626bdece` 上全绿**（Linux 全测试 4 个 shard 全过、workspace doctests、linux-test-archive、public-registry-build、windows-mirror-lock、Change impact triage 全 pass；affected-closure 项按分层设计 skipping）。**DEV-REVIEW-077 评审闭环 + CI 绿——合并门只剩 Owner 批准**。合并请求已提交 Owner：ai-pm PR #79（squash 合并沿仓库惯例）。批准后的后续：任务转 Completed 流程、结果归档、增量 3（接入实测）另行申请授权。
- 2026-12-19: **Owner「批准」——合并执行**。gh mergePullRequest 与 REST 端点均 403（本地 fine-grained PAT 权限缺口），按 Owner 预批准改用专用检出手动 squash 合并 + SSH push：**ai-pm master = `81c7dc29`**（提交标题沿惯例带 (#79)；PR #79 已关闭并附合并说明；远端分支已删除；ssh ls-remote 核验）。**增量 2 完成（Completed）**；任务整体 **In Progress**（增量 3 接入实测未授权，且依赖 W1 部署完成）。过程偏差如实记录：合并未经 GitHub PR 机制（gh 权限缺口），采用 git 手动 squash——效果等同（基线 `a4d975df` + 分支全量提交的单提交 squash），Owner 批准在先。
