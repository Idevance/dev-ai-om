# DEV-TASK-101 — HCI-01 Goal-chat 内部模块部署边界决策与协议修订

- **Task ID:** DEV-TASK-101
- **类型:** DESIGN + REVIEW + DOCUMENTATION
- **Status:** Completed · AI-approved with conditions
- **Authorization:** Owner 明确确认 Goal-chat 作为 AI-PM 内部独立领域模块，不作为独立微服务
- **Date:** 2026-12-21

## 1. 目标

将 Owner 对 Goal-chat 1.0 Alpha 部署边界的决定写入规范性设计与 Candidate Intake Protocol，清除独立微服务假设，同时保留 Goal-chat / AI-PM 的领域职责分离及用户委托语义。

## 2. Owner 决策

**Goal-chat 是 AI-PM System 内部的独立领域模块（in-process domain module），不是独立微服务。**

- 1.0 Alpha 与 AI-PM Core 在同一 AI-PM 系统/部署边界内。
- Goal-chat 保持独立领域模型、生命周期、对话/Subject/Goal/Workspace 职责。
- AI-PM Core 保持 Candidate Intake、CUT、正式 Task 与调度权威。
- 两个领域通过明确的内部应用接口协作，不直接共享或越权修改彼此内部状态。
- 不建立 Goal-chat 独立 service owner、bootstrap credential、service-JWT 或 Goal-chat→AI-PM audience grant。
- 将来若出现独立部署、扩展或团队自治的实际需求，再单独评估拆分；Alpha 不预设微服务化。

## 3. 授权与用户委托边界

进程内调用免除的是 Goal-chat→AI-PM 的服务间 workload authentication，不是用户授权。

- 用户仍须明确选择交接材料并授权本次 handoff。
- AI-PM 仍须验证用户对精确 OwnerScope 的资格，并留下可审计的授权证据。
- 授权证据仍绑定本次 handoff、Goal-chat instance、OwnerScope、内容指纹及允许的操作。
- 具体 grant 是否继续采用持久化 opaque one-time grant，或采用适合进程内调用的等价授权上下文/凭据，由后续最小物理契约设计明确；不得把进程内调用当作用户授权。
- CUT 创建、逐条用户确认、冻结、分发及 Task 权威仍属于 AI-PM。

## 4. 对 DEV-TASK-096/099/100 的处理

- DEV-TASK-096 的 workload service-JWT 方案保留为历史的独立部署候选设计，不再适用于 1.0 Alpha 当前部署模型。
- DEV-TASK-099 的 D-01 Owner semantic decision 曾在独立 workload 假设下接受 LMMS service identity；本次 Owner 新决策将 Alpha 的部署边界确定为 in-process，因此 D-01 对 Alpha 的服务间身份前提不再适用。历史决策不删除、不伪称从未发生；后续协议以本决策为准。
- DEV-TASK-100 的 Infra 核验仍是有效历史证据，说明若未来拆分服务可复用何种基础设施；其 Goal-chat owner/grant provisioning 与 AI-PM narrow inbound boundary 不再是 Alpha 的启用门禁。
- D-02/D-03 等业务委托语义不因部署边界改变而自动取消；实现形式需在物理契约中重新收敛。

## 5. 验收条件

- [x] Owner 决策明确记录为 AI-PM 内部独立领域模块，不是独立微服务。
- [x] 明确领域边界与部署边界分离。
- [x] 明确不创建 Goal-chat service owner/bootstrap credential/service-JWT/audience grant。
- [x] 明确用户授权、OwnerScope 资格、handoff 绑定和审计仍然必须。
- [x] 明确 AI-PM 继续拥有 Candidate Intake / CUT / Task 权威。
- [x] Candidate Intake Protocol 更新部署边界和身份章节。
- [x] 历史 DEV-TASK-096/099/100 保留，不篡改历史结论。
- [x] 未修改代码、测试、API/schema、数据库、配置或部署；未创建 PR/merge/release/deployment。

## 6. 结论

**Completed · AI-approved with conditions.** 本决策是 Goal-chat 1.0 Alpha 的规范性部署边界选择。后续物理契约应按 in-process 模型设计，不能继续要求 Goal-chat service-JWT 或 Goal-chat→AI-PM audience grant。未授权实现。
