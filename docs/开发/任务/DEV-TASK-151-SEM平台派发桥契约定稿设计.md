# DEV-TASK-151 — SEM 平台派发桥契约定稿设计（自开发主线 M3）

- Status: **In Review（设计候选 V0.1 + 定稿提案草案已交付，待独立评审；M2 凭据链结论回填 §9 接口待接）**
- Type: **DESIGN + PROTOCOL DRAFT**（dev-ai-om；零实现）
- Authorization: Owner 2026-12-25 主线重定向（「idevance 能够部署，并且实现自己开发自己」）+ 2026-12-24 blanket authorization（控制会话派发设计代理）
- Execution Links: 设计代理（控制会话 2026-12-25 派发）；[SEM平台派发桥-设计候选-V0.1](../../设计/SEM平台派发桥-设计候选-V0.1.md)；[IVP-SEM-PLATFORM-001 定稿提案草案](../../protocol/IVP-SEM-PLATFORM-001-定稿提案草案-2026-12-25.md)
- 相关：[IVP-SEM-PLATFORM-001](../../protocol/IVP-SEM-PLATFORM-001.md)（Proposed，原记录零改动）；INSTALL-001 0.2.1 / DATA-001 v1.1.0 / IDENTITY-001 v1.0.0（Approved，语义不重定义）；TB-007 执行边界；[DEV-TASK-135](DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md)（ticket/凭据链先例）；[DEV-TASK-142](DEV-TASK-142-Product-centric前端IA实现-阶段1骨架-DRAFT未授权.md)（同日 IA 线）

## 1. Objective

把「AI-PM Task → SEM harness 派发 → Runner 启动 opencode → taskId 经 /mcp 自取上下文 → 结果回流」的全链契约从 Proposed/Draft 推进为可评审定稿候选——自开发主线的协议核心缺口。

## 2. 交付（2026-12-25，已推 dev-ai-om `b1b528a3`）

1. **设计候选 V0.1**（294 行，`2c5951f4`）：三态现状核验 + C1 触发模型（P-1 = ai-pm worker 派发循环唯一通道，现状事实条款化）/ C2 bootstrap 载荷（additive `bootstrap{bootstrap_reference, instruction_profile, launch_metadata}`，prompt 收窄 legacy，红线「任务内容只进指针、凭据永不进命令」）/ C3 身份链（D-04 维持，TB-002↔D-04 关系待裁 T-9）/ C4 回流（v1 读回面为主，S-1 last_observation 摘要）/ C5 幂等单槽 / C6 版本兼容回滚。
2. **定稿提案草案**（173 行，`91536570`）：Draft 0.2→0.3 候选文本 R-1…R-9；**原协议记录文件零改动**（Proposed 归评审后控制会话整合）；T-1…T-11 Owner 裁决点随文挂帐。
3. 目录登记行（`b1b528a3`）。

## 3. 关键发现（核验属实）

- **存量冲突**：ai-pm 现网派发 `prompt_body = "# {title}\n\n{description}"`（业务内容进 prompt）+ `executor_kind` 默认硬编码 `"codex"`——与 TB-007 红线冲突的 legacy 形态，定性待迁移（T-4 口径）。
- **Runner 侧核心缺口**：`SemRunnerDeliveryCoordinator` **deliberately 不启动 harness**（类注释明言，待 SEM-INTEGRATION §8.4/§9 的 taskId 映射/监督模式/引导适配器三决策）——执行链激活的实现前提。
- `IVP-RUNNER-HARNESS-BOOTSTRAP-001` 仅存休眠分支（`20c53ed1`），其 bootstrap_reference 方向被采纳为设计输入，状态未升格。

## 4. Owner 裁决点（T-1…T-11）

- **执行链激活硬前置**：T-1（supervision_mode 分配/准入语义）、T-5（harness_profile 选型面，1.0 alpha = opencode）、T-10（执行路径 harness 凭据获取机制——与 M2 结论联动）。
- 随批定稿：T-2（bootstrap_reference 同值 vs 随机 token）、T-3（引导模板单源落点）、T-4（prompt 迁移口径）、T-6（last_observation）、T-9（TB-002↔D-04）。非阻塞：T-7/T-8/T-11、O-C1-a/b、O-C4-a。

## 5. 验收标准

独立评审（含 M2 凭据链结论回填核验）→ 修复/复核 → Owner 对 T-1…T-11 裁决 + 候选验收 → 控制会话整合协议记录（0.3）→ 目录行转正 → 实现另立任务（ai-pm worker bootstrap 填充 + runner 执行启动 + 凭据链）。

## Status log

- 2026-12-25: 设计代理派发（控制会话，Owner 主线重定向授权）。
- 2026-12-25: **交付**：设计候选 V0.1（`2c5951f4`）+ 提案草案 R-1…R-9（`91536570`）+ 目录登记（`b1b528a3`）。Actor：设计代理；记录：控制会话。
- 2026-12-25: **DEV-REVIEW-151 独立评审 PASS WITH CONDITIONS**（报告 blob `d135066e` @ `b3cb1646`：证据基线 20+ blob 全命中、TB-007 红线无违例、三态抽核合格；条件 A=双 URL 条款化、B=G-3 登记+T-10 不变量、C=§9 M2 回填，勘误 D–G）。修订轮派出。Actor：独立评审代理；记录：控制会话。
- 2026-12-25: **修订轮交付**：候选 V0.1→**V0.2**（blob `0343e012` @ `cdf510a6`）+ 提案修订（blob `98312206` @ `119ebb88`）+ 目录微调（`4d28ba5e`）；条件 A–C 逐条落纸 + D–G 勘误；C1–C6 主干零改动；T-9 增第三候选「叠加」、T-10 扩充（G-3 闭账=裁决前置事实）。Actor：设计代理；记录：控制会话。
- 2026-12-25: **定向复核 PASS（A–G 全落纸、主干零改动 diff 审计证实）**，复核入档 `8b7e8983`（MINOR：候选 §1 时点 blob `1dfb38a1` 于 0.3 整合时顺手重钉）；复核留痕：G-3-R1 同族残留（codex/workbuddy + linux 全家族 OPEN）闭账裁决时 Owner 应知悉——已由控制会话在 135 线显式登记推迟。**设计线评审侧收口；任务进入 Owner 裁决阶段（T-1…T-11 打包呈请）**。Actor：独立评审代理；记录：控制会话。
- 2026-12-25: **Owner「按推荐」→ [DEV-决策-027](../决策/DEV-决策-027-派发桥T裁决与实现授权-2026-12-25.md) T-1…T-11 全批 + 实现授权；PLATFORM-001 整合 **Approved 0.3**（blob `67c5081c` @ `fc73fcbf`：R-1…R-9 全应用、已裁决 TBD 条款化钉 D27-1…12、开放项 §11.1 如实、目录转正、提案草案转历史留档、MINOR blob 重钉）。**本任务目标全部达成（契约 Proposed→Approved 0.3），任务 Completed**；实现归 [DEV-TASK-154](DEV-TASK-154-派发桥实现三工包.md)（WP-B SEM 先行）。Actor：整合代理 + Owner；记录：控制会话。
