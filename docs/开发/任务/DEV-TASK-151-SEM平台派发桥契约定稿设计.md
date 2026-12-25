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
