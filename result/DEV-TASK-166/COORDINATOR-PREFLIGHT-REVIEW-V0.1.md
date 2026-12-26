# DEV-TASK-166 协调方设计预检 V0.1

- 日期：2026-12-26
- 状态：**INTERNAL PREFLIGHT ONLY / NOT AN INDEPENDENT UX REVIEW**
- 任务：DEV-TASK-166
- 目的：在外部独立评审前检查设计候选与已接受产品/领域约束的一致性；本报告不能替代独立评审或 Owner 验收。

## 1. 本轮检查基线

| 文档 | 检查版本 |
|---|---|
| React 原生交互模型 V0.2 | commit 2123a44be4048ede1ad81bb7930c9f40d8bf8554 |
| 核心页面线框与交互说明 V0.2 | commit 23924216f9b2655bb3ea459ef33d015e62f6563c |
| 交互状态矩阵 V0.1 | commit c6eed7d468c8b705f9dde61cbd92dda990b433b8 |
| API Capability Map V0.1 | blob 24f7133c32e7b5b364c9349f5765790bd7ba852e |
| HCI-01 Goal-chat UI 规范 V1.0 | blob c56d8ede2666d95c8efbadb3ddf113c2fd09b99d |
| DEV-决策-020 | blob a39c10869a420bd325d0dc3eee11e7f663f04799 |

## 2. 一致性检查

| 检查项 | 结果 | 说明 |
|---|---|---|
| Product-centric IA | PASS | 保留 Product Overview 默认入口与 Goal-chat / Harness Inbox / Execution / Resources 四区；Project 仅作筛选/下钻。 |
| 不复制 Vue | PASS | 采用 React 原生轻导航 + 主画布；不复制旧 Vue Shell/固定列宽/组件实现。 |
| Goal-chat 初始状态 | PASS | 初始 Conversation-only；不要求用户先填写 Goal/Subject。 |
| Root Subject | PASS | 用户确认第一个 Subject 后出现 Goal Header 和 Subject Workspace。 |
| Subject 关系 | PASS | Parent=问题/决策主题；Child=独立解法方向；不是任务分解。 |
| Parent 导航 | PASS | Child 状态显示直接 Parent 入口；多层派生指向直接父级，不重复显示当前 Child 标题。 |
| Subject 创建/切换 | PASS | 创建须明确确认；创建成功后另行询问是否切换；不自动切换。 |
| Subject 隔离 | PASS | Fork lineage、兄弟 Subject 后续消息/Outputs 隔离；Execution 保留 SourceSubjectId。 |
| Workspace | PASS | Overview / Domain Context / Outputs 与当前 Subject 同步；只在 Goal-chat 内部出现，不形成全应用常驻侧栏。 |
| Human Attention | PASS WITH CONTRACT DEPENDENCY | 区分 interaction_required / approval / waiting；显示真实 deadline；D20-6 适用 120 秒规则不得由前端伪造。若适用项缺少 deadline，需后端契约修复。 |
| Execution | PASS WITH SOURCE DEPENDENCY | Task / Run / Agent / Delivery / Review / Acceptance 分开；不拼接跨 Project 假全局时间线。 |
| Resources | PASS WITH MAPPING DEPENDENCY | 保留 D20-3 KB / PC / ProjC 产品目标；当前 Project Knowledge / Cognition / Project Goal 不擅自等同正式 Provider。已将状态标签改为 Status not verified / Mapping pending，避免无证据声称全局未连接。 |
| Response Envelope | PASS | 八类都纳入；未知/不完整 payload fail-closed/普通文本降级；展示不授予权限。 |
| 无实时通道假设 | PASS | 不承诺未经核实的 SSE/WS/token streaming 或 per-generation cancel。 |
| 可访问性/响应式 | PARTIAL | 已给出键盘/焦点/屏幕阅读器/窄屏规则，但需独立评审具体操作路径与可验证标准。 |

## 3. 预检发现

### PF-01 — Resources provider 状态标签

- 严重度：MINOR（已修正）
- 发现：仅凭 AI-PM 当前 Project Knowledge / Cognition / Goal 读面，不能推断 KB / PC / ProjC 在整个系统中均未连接。
- 修正：页面线框与状态矩阵采用 Status not verified / Mapping pending，只有服务端或中央架构证据确认未连接时才显示 Not connected。
- 状态：CLOSED。

### PF-02 — DEV-TASK-165 架构一致性仍未完成

- 严重度：MAJOR GATE / OPEN
- 发现：DEV-TASK-165 Issue #54 当前仍为 Ready / Authorized；结果归档明确说明架构候选尚未交付。交互设计不能单方面决定 Router、数据状态、运行时事件恢复、AI SDK 适配或服务端订阅实现。
- 要求：架构团队必须读取本轮 V0.2 主设计、页面线框和状态矩阵，特别核对 Goal-chat 内部双区域 Workspace 与“无全局常驻 Chat rail”的区别。
- 状态：OPEN，等待 DEV-TASK-165 设计交付。

### PF-03 — 独立 UX 评审未执行

- 严重度：MAJOR GATE / OPEN
- 发现：当前可用工具未提供独立 Harness reviewer 派发能力；项目控制会话自身预检不构成独立评审。
- 要求：将 Independent UX Review Brief 交给未参与设计的独立 Harness/LLM 执行者；由其重新读取当前 HEAD、输出独立 findings，不得由本报告替代。
- 状态：OPEN，待独立执行者。

## 4. 预检结论

**没有发现需要立即推翻当前 V0.2 设计方向的产品约束冲突。** 但这只是协调方自检，不代表 PASS、独立评审通过或 Owner 接受。

DEV-TASK-166 当前仍为 In Progress。最终验收前必须完成：
1. DEV-TASK-165 架构候选与交互模型的联合一致性核对；
2. 未参与设计的独立 UX 评审，关闭 BLOCKER / MAJOR；
3. Owner 对交互设计候选的明确验收。

## 5. 授权边界

本预检仅涉及 dev-ai-om 设计与治理文档。未修改 Idevance/frontend 源码、依赖、配置、API、协议、部署或旧 Vue 生产入口；未创建实现分支/PR；未启动实现。
